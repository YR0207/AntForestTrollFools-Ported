//
//  AntForestModuleRegistry.m
//

#import "AntForestModuleRegistry.h"

@interface AntForestModuleRegistry ()
@property (nonatomic, strong) NSMutableDictionary<NSString *, AntForestModule *> *modules;
@property (nonatomic, strong) NSMutableDictionary<NSString *, id> *bridges;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSString *> *urlPatterns; // moduleId -> URL pattern
@end

@implementation AntForestModuleRegistry

+ (instancetype)shared {
    static AntForestModuleRegistry *instance;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        instance = [[self alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _modules = [NSMutableDictionary dictionary];
        _bridges = [NSMutableDictionary dictionary];
        _urlPatterns = [NSMutableDictionary dictionary];
        [self registerBuiltInModules];
    }
    return self;
}

- (void)registerBuiltInModules {
    // 新村集市
    AntForestModule *stall = [AntForestModule moduleWithId:@"antstall" displayName:@"新村集市"];
    stall.cooldown = 600;
    [self registerModule:stall];

    // 庄园果园
    AntForestModule *orchard = [AntForestModule moduleWithId:@"antorchard" displayName:@"庄园果园"];
    orchard.cooldown = 900;
    [self registerModule:orchard];

    // 会员/芝麻
    AntForestModule *sesame = [AntForestModule moduleWithId:@"sesame" displayName:@"芝麻信用"];
    sesame.cooldown = 600;
    [self registerModule:sesame];

    // 金豆
    AntForestModule *goldenbean = [AntForestModule moduleWithId:@"goldenbean" displayName:@"金豆"];
    goldenbean.cooldown = 600;
    [self registerModule:goldenbean];

    // 图书阅读
    AntForestModule *bookread = [AntForestModule moduleWithId:@"antbookread" displayName:@"图书阅读"];
    bookread.cooldown = 600;
    [self registerModule:bookread];

    // 运动
    AntForestModule *sports = [AntForestModule moduleWithId:@"antsports" displayName:@"运动任务"];
    sports.cooldown = 600;
    [self registerModule:sports];

    // 游戏中心
    AntForestModule *game = [AntForestModule moduleWithId:@"gamecenter" displayName:@"游戏中心"];
    game.cooldown = 1200;
    [self registerModule:game];

    // 海洋任务
    AntForestModule *ocean = [AntForestModule moduleWithId:@"antocean" displayName:@"海洋任务"];
    ocean.cooldown = 600;
    [self registerModule:ocean];

    // 保护地
    AntForestModule *protect = [AntForestModule moduleWithId:@"protectecology" displayName:@"保护地"];
    protect.cooldown = 900;
    [self registerModule:protect];

    // 绿色金融
    AntForestModule *greenfinance = [AntForestModule moduleWithId:@"greenfinance" displayName:@"绿色金融"];
    greenfinance.cooldown = 600;
    [self registerModule:greenfinance];

    // DODO
    AntForestModule *dodo = [AntForestModule moduleWithId:@"dodo" displayName:@"DODO"];
    dodo.cooldown = 600;
    [self registerModule:dodo];

    // 锦鲤小镇
    AntForestModule *omegakoi = [AntForestModule moduleWithId:@"omegakoi" displayName:@"锦鲤小镇"];
    omegakoi.cooldown = 600;
    [self registerModule:omegakoi];

    // 青春特权
    AntForestModule *youth = [AntForestModule moduleWithId:@"youthprivilege" displayName:@"青春特权"];
    youth.cooldown = 600;
    [self registerModule:youth];

    // 蚂蚁保障
    AntForestModule *insurance = [AntForestModule moduleWithId:@"antinsurance" displayName:@"蚂蚁保障"];
    insurance.cooldown = 600;
    [self registerModule:insurance];

    // 包裹游历
    AntForestModule *parcel = [AntForestModule moduleWithId:@"parceljourney" displayName:@"包裹游历"];
    parcel.cooldown = 600;
    [self registerModule:parcel];

    // 公益游戏
    AntForestModule *charity = [AntForestModule moduleWithId:@"charitygame" displayName:@"公益游戏"];
    charity.cooldown = 600;
    [self registerModule:charity];

    // 古树保护
    AntForestModule *ancient = [AntForestModule moduleWithId:@"ancienttree" displayName:@"古树保护"];
    ancient.cooldown = 900;
    [self registerModule:ancient];

    // 消耗金豆
    AntForestModule *consumegold = [AntForestModule moduleWithId:@"consumegold" displayName:@"消耗金豆"];
    consumegold.cooldown = 600;
    [self registerModule:consumegold];

    // 商家服务
    AntForestModule *merchant = [AntForestModule moduleWithId:@"merchantservice" displayName:@"商家服务"];
    merchant.cooldown = 600;
    [self registerModule:merchant];

    // 广告跳过
    AntForestModule *adskip = [AntForestModule moduleWithId:@"adskip" displayName:@"广告跳过"];
    adskip.cooldown = 9999;
    [self registerModule:adskip];
}

- (void)registerModule:(AntForestModule *)module {
    self.modules[module.moduleId] = module;
}

- (void)unregisterModule:(NSString *)moduleId {
    [self.modules removeObjectForKey:moduleId];
    [self.bridges removeObjectForKey:moduleId];
    [self.urlPatterns removeObjectForKey:moduleId];
}

- (AntForestModule *)moduleForId:(NSString *)moduleId {
    return self.modules[moduleId];
}

- (NSArray<AntForestModule *> *)allModules {
    return [self.modules allValues];
}

- (NSArray<AntForestModule *> *)enabledModules {
    NSMutableArray *result = [NSMutableArray array];
    for (AntForestModule *m in [self.modules allValues]) {
        if (m.enabled) [result addObject:m];
    }
    return result;
}

- (AntForestModule *)moduleForURL:(NSString *)url {
    for (NSString *moduleId in self.urlPatterns) {
        NSString *pattern = self.urlPatterns[moduleId];
        if ([url containsString:pattern]) {
            return self.modules[moduleId];
        }
    }
    return nil;
}

- (void)runModule:(NSString *)moduleId {
    AntForestModule *m = self.modules[moduleId];
    if (m && m.enabled) {
        [m run];
    }
}

- (void)runAllEnabled {
    for (AntForestModule *m in [self enabledModules]) {
        [m run];
    }
}

- (void)registerBridge:(id)bridge url:(NSString *)url moduleId:(NSString *)moduleId {
    self.bridges[moduleId] = bridge;
    if (url) self.urlPatterns[moduleId] = url;
}

- (void)unregisterBridge:(NSString *)moduleId {
    [self.bridges removeObjectForKey:moduleId];
}

- (id)bridgeForModule:(NSString *)moduleId {
    return self.bridges[moduleId];
}

@end
