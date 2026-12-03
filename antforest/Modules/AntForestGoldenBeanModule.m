//
//  AntForestGoldenBeanModule.m
//

#import "AntForestGoldenBeanModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kGoldenURL = @"https://66666674.h5app.alipay.com/www/index.html";

@implementation AntForestGoldenBeanModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"goldenbean";
        self.displayName = @"金豆";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self goldenBeanSign];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_golden_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"goldenbean"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kGoldenURL];
    }
}

- (void)goldenBeanSign {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.goldenbean.sign" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"金豆: 签到"];
}

- (void)goldenBeanTrigger {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.goldenbean.trigger" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"金豆: 触发任务"];
}

- (void)queryGoldenBeanIndex {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.goldenbean.queryIndex" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"金豆: 查询索引"];
}

@end
