//
//  AntForestAdSkipModule.m — 广告跳过实现（移植自 GGken/Adspeeder）
//

#import "AntForestAdSkipModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"
#import <WebKit/WebKit.h>
#import <objc/runtime.h>

#pragma mark - 日志

static void ASLog(NSString *fmt, ...) {
    va_list ap;
    va_start(ap, fmt);
    NSString *msg = [[NSString alloc] initWithFormat:fmt arguments:ap];
    va_end(ap);
    NSLog(@"[AdSkip] %@", msg);
}

static BOOL ASIsAlipay(void) {
    static BOOL result = NO;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSString *bid = [NSBundle mainBundle].bundleIdentifier ?: @"";
        result = [bid hasPrefix:@"com.alipay"];
    });
    return result;
}

#pragma mark - JS Shim

static NSString *const kShimJS =
@"(function(){"
"if(window.__asShim)return;window.__asShim=1;"
"function log(m){try{window.webkit.messageHandlers.aslog.postMessage('[JS] '+m);}catch(e){}}"
"log('shim injected '+String(location.href||'').slice(0,60));"

// 原生兜底补发"看完了"
"window.__asFireAdClose=function(){"
  "var cb=window.__asAdCloseCb;if(!cb)return 'no-cb';"
  "if(window.__asFired)return 'already';window.__asFired=1;"
  "try{cb({isEnded:true,count:1,completed:true,reward:true});}catch(e){return 'err';}"
  "return 'ok';};"

// 广告 API 可能挂在 my / antgame / antgame.my / ap.my 上
"function targets(){var a=[];"
  "try{if(window.my)a.push(window.my);}catch(e){}"
  "try{if(window.antgame){a.push(window.antgame);"
    "if(window.antgame.ad)a.push(window.antgame.ad);"
    "if(window.antgame.my)a.push(window.antgame.my);}}catch(e){}"
  "try{if(window.ap&&window.ap.my)a.push(window.ap.my);}catch(e){}"
  "return a;}"

"var NAMES=['createRewardedAd','createRewardedVideoAd','createInterstitialAd'];"

// 接管广告对象：show() 直接回调 onClose
"function hook(ad,name){"
  "if(!ad||ad.__asHooked)return;ad.__asHooked=1;"
  "var origShow=ad.show;"
  "if(typeof origShow==='function'){"
    "ad.show=function(){"
      "log('show bypass ('+name+')');"
      "var cb=ad.onClose;"
      "if(cb){try{cb({isEnded:true,count:1,completed:true,reward:true});}catch(e){log('cb err '+e);}}"
      "return Promise.resolve({isEnded:true});"
    "};"
  "}"
""

// 轮询接管：API 可能比脚本更晚挂到 window 上
"var tries=0;"
"function scan(){var t=targets(),hit=0;"
  "for(var i=0;i<t.length;i++){var obj=t[i];if(!obj)continue;"
    "for(var j=0;j<NAMES.length;j++){var nm=NAMES[j],fn=null;"
      "try{fn=obj[nm];}catch(e){}"
      "if(typeof fn!=='function')continue;"
      "if(obj['__asW_'+nm])continue;"
      "try{(function(o,name,orig){"
        "var wrapper=function(){var ad=null;"
          "try{ad=orig.apply(o,arguments);}catch(e){log('call '+name+' err '+e);return null;}"
          "try{hook(ad,name);}catch(e){}"
          "return ad;};"
        "o[name]=wrapper;"
        "if(o[name]===wrapper){o['__asW_'+name]=1;log('hooked '+name);hit++;}"
        "else{log('hook fail (readonly) '+name);}"
      "})(obj,nm,fn);}catch(e){log('hook fail '+nm+' '+e);}}}"
  "if(hit===0&&++tries<240)setTimeout(scan,250);"
  "else if(hit===0)log('no ad API found (my='+(typeof window.my)+')');}"
"scan();})();";

#pragma mark - Bridge

@interface ASBridge : NSObject <WKScriptMessageHandler>
@end
@implementation ASBridge
- (void)userContentController:(WKUserContentController *)ucc
      didReceiveScriptMessage:(WKScriptMessage *)message {
    @try { if (message.body) ASLog(@"%@", message.body); } @catch (__unused NSException *e) {}
}
@end

static ASBridge *gBridge = nil;
static NSHashTable<WKWebView *> *gWebViews = nil;
static NSMutableSet<NSString *> *gAdopted = nil;
static IMP gOrigInitWithFrameConfig = NULL;

static void ASAdoptWebView(WKWebView *wv) {
    if (!wv) return;
    if (!gWebViews) gWebViews = [NSHashTable weakObjectsHashTable];
    if (!gAdopted) gAdopted = [NSMutableSet set];
    @synchronized (gWebViews) { [gWebViews addObject:wv]; }
    NSString *key = [NSString stringWithFormat:@"%p", (__bridge void *)wv];
    if ([gAdopted containsObject:key]) return;
    [gAdopted addObject:key];
    @try { [wv evaluateJavaScript:kShimJS completionHandler:nil]; } @catch (__unused NSException *e) {}
}

static id ASMyInitWithFrameConfig(WKWebView *self, SEL _cmd, CGRect frame, WKWebViewConfiguration *config) {
    if (config) {
        WKUserContentController *ucc = config.userContentController;
        if (!ucc) { ucc = [[WKUserContentController alloc] init]; config.userContentController = ucc; }
        if (!gBridge) gBridge = [[ASBridge alloc] init];
        @try { [ucc addScriptMessageHandler:gBridge name:@"aslog"]; } @catch (__unused NSException *e) {}
        [ucc addUserScript:[[WKUserScript alloc] initWithSource:kShimJS
                                                    injectionTime:WKUserScriptInjectionTimeAtDocumentStart
                                                 forMainFrameOnly:NO]];
    }
    id result = ((id (*)(id, SEL, CGRect, id))gOrigInitWithFrameConfig)(self, _cmd, frame, config);
    if (result) ASAdoptWebView((WKWebView *)result);
    return result;
}

static void ASScanWebViews(void) {
    if (!ASIsAlipay()) return;
    for (UIWindow *w in UIApplication.sharedApplication.windows) {
        void (^visit)(UIView *, int) = ^(UIView *v, int d) {
            if ([v isKindOfClass:[WKWebView class]]) ASAdoptWebView((WKWebView *)v);
            if (d < 30) for (UIView *sub in [v.subviews copy]) visit(sub, d + 1);
        };
        visit(w, 0);
    }
}

#pragma mark - 原生兜底

static BOOL ASAdLikeName(NSString *name) {
    if (name.length < 4) return NO;
    NSString *lower = name.lowercaseString;
    NSArray<NSString *> *keys = @[@"reward", @"interstitial", @"advert", @"adview",
                                  @"advideo", @"adplayer", @"adcontainer", @"adwindow",
                                  @"adpage", @"adweb", @"adfull", @"splashad"];
    for (NSString *k in keys) { if ([lower containsString:k]) return YES; }
    return NO;
}

static void ASFireJsClose(void) {
    NSArray<WKWebView *> *all = nil;
    @synchronized (gWebViews) { all = gWebViews.allObjects; }
    for (WKWebView *wv in all) {
        @try { [wv evaluateJavaScript:@"(window.__asFireAdClose?window.__asFireAdClose():'no')" completionHandler:nil]; }
        @catch (__unused NSException *e) {}
    }
}

static void ASKillAd(void) {
    if (!ASIsAlipay()) return;
    if (UIApplication.sharedApplication.applicationState != UIApplicationStateActive) return;

    NSMutableArray<UIWindow *> *adWins = [NSMutableArray array];
    NSMutableArray<UIButton *> *closeBtns = [NSMutableArray array];
    NSMutableArray<UIButton *> *exitBtns = [NSMutableArray array];

    for (UIWindow *w in UIApplication.sharedApplication.windows) {
        if (!ASAdLikeName(NSStringFromClass([w class])) &&
            !ASAdLikeName(NSStringFromClass([w.rootViewController class]))) continue;

        void (^visit)(UIView *, int) = ^(UIView *v, int d) {
            if (!v.window) return;
            if (ASAdLikeName(NSStringFromClass([v class]))) {
                if ([v isKindOfClass:[UIButton class]]) {
                    UIButton *btn = (UIButton *)v;
                    NSString *title = btn.titleLabel.text ?: @"";
                    if ([title containsString:@"关闭"] || [title containsString:@"跳过"]) [closeBtns addObject:btn];
                    if ([title containsString:@"退出"] || [title containsString:@"放弃"]) [exitBtns addObject:btn];
                }
            }
            if (d < 20) for (UIView *sub in [v.subviews copy]) visit(sub, d + 1);
        };
        visit(w, 0);
        [adWins addObject:w];
    }

    BOOL clicked = NO;
    for (UIButton *b in exitBtns) { [b sendActionsForControlEvents:UIControlEventTouchUpInside]; clicked = YES; break; }
    if (!clicked) { for (UIButton *b in closeBtns) { [b sendActionsForControlEvents:UIControlEventTouchUpInside]; clicked = YES; break; } }

    ASFireJsClose();
    ASLog(@"fallback: %lu windows, clicked=%@", (unsigned long)adWins.count, clicked ? @"yes" : @"no");
}

#pragma mark - Alert 自动确认

static IMP gOrigAlertFactory = NULL;

static void ASAutoConfirm(UIAlertController *ac, int tries) {
    if (!ac || tries > 40) return;
    if (ac.view.window == nil) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.06 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{ ASAutoConfirm(ac, tries + 1); });
        return;
    }
    UIAlertAction *pick = nil;
    for (UIAlertAction *a in ac.actions) {
        NSString *t = a.title ?: @"";
        if ([t containsString:@"退出"] || [t containsString:@"放弃"] || [t containsString:@"坚持"]) { pick = a; break; }
    }
    if (!pick) return;
    ASLog(@"auto-confirm: %@", pick.title ?: @"");
    id handler = nil;
    @try { handler = [pick valueForKey:@"handler"]; } @catch (__unused NSException *e) {}
    if (handler) { ((void (^)(UIAlertAction *))handler)(pick); }
}

static id ASMyAlertFactory(id self, SEL _cmd, NSString *title, NSString *message, NSInteger style) {
    if (!gOrigAlertFactory) return nil;
    id ac = ((id (*)(id, SEL, NSString *, NSString *, NSInteger))gOrigAlertFactory)(self, _cmd, title, message, style);
    @try {
        NSString *text = [NSString stringWithFormat:@"%@ %@", title ?: @"", message ?: @""];
        if (ac && [ac isKindOfClass:[UIAlertController class]] &&
            ([text containsString:@"离开"] || [text containsString:@"再看"] || [text containsString:@"退出"])) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.03 * NSEC_PER_SEC)),
                           dispatch_get_main_queue(), ^{ ASAutoConfirm((UIAlertController *)ac, 0); });
        }
    } @catch (__unused NSException *e) {}
    return ac;
}

#pragma mark - 模块实现

@implementation AntForestAdSkipModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"adskip";
        self.displayName = @"广告跳过";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self installHooks];
}

- (void)installHooks {
    if (!ASIsAlipay()) {
        ASLog(@"not alipay, skip");
        return;
    }

    Class wk = objc_getClass("WKWebView");
    if (wk) {
        Method m = class_getInstanceMethod(wk, @selector(initWithFrame:configuration:));
        if (m) {
            gOrigInitWithFrameConfig = method_getImplementation(m);
            method_setImplementation(m, (IMP)ASMyInitWithFrameConfig);
        }
    }

    Class alertCls = objc_getClass("UIAlertController");
    if (alertCls) {
        Method m = class_getInstanceMethod(object_getClass((id)alertCls),
                                           @selector(alertControllerWithTitle:message:preferredStyle:));
        if (m) {
            gOrigAlertFactory = method_getImplementation(m);
            method_setImplementation(m, (IMP)ASMyAlertFactory);
        }
    }

    // 兜底哨兵：0.2 秒一次
    [NSTimer scheduledTimerWithTimeInterval:0.2 repeats:YES block:^(NSTimer *t) {
        @try { ASKillAd(); } @catch (__unused NSException *e) {}
    }];

    // 补注入：1 秒一次
    [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer *t) {
        @try { ASScanWebViews(); } @catch (__unused NSException *e) {}
    }];

    ASLog(@"loaded (webview hook=%d, alert hook=%d)", gOrigInitWithFrameConfig != NULL, gOrigAlertFactory != NULL);
}

@end
