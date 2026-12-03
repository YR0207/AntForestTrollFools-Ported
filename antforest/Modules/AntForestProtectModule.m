//
//  AntForestProtectModule.m
//

#import "AntForestProtectModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kProtectURL = @"https://66666674.h5app.alipay.com/www/index.html";

@implementation AntForestProtectModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"protectecology";
        self.displayName = @"保护地";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self queryMonopolyEntryInfo];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_protect_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"protectecology"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kProtectURL];
    }
}

- (void)queryMonopolyEntryInfo {
    NSString *body = @"{\"source\":\"ANTFOREST\",\"sceneCode\":\"ANTFOREST_MONOPOLY_TASK\"}";
    NSString *msg = [self buildRPC:@"alipay.antisle.monopoly.h5.queryMonopolyEntryInfo" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"保护地: 查询入口信息"];
}

- (void)rollMonopolyDice {
    NSString *body = @"{\"source\":\"ANTFOREST\",\"sceneCode\":\"ANTFOREST_MONOPOLY_TASK\"}";
    NSString *msg = [self buildRPC:@"alipay.antisle.monopoly.h5.rollMonopolyDice" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"保护地: 掷骰子"];
}

- (void)switchMonopolyMap:(NSString *)mapId {
    NSString *body = [NSString stringWithFormat:@"{\"mapId\":\"%@\",\"source\":\"ANTFOREST\"}", mapId];
    NSString *msg = [self buildRPC:@"alipay.antisle.monopoly.h5.switchMonopolyMap" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"保护地: 切换地图"];
}

- (void)queryPatrolTasks {
    NSString *body = @"{\"source\":\"ANTFOREST\"}";
    NSString *msg = [self buildRPC:@"alipay.antforest.forest.h5.queryUserPatrol" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"保护地: 查询巡护任务"];
}

- (void)patrolGo {
    NSString *body = @"{\"source\":\"ANTFOREST\"}";
    NSString *msg = [self buildRPC:@"alipay.antforest.forest.h5.patrolGo" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"保护地: 巡护"];
}

- (void)queryDessertBattleRank {
    NSString *body = @"{\"source\":\"ANTFOREST\"}";
    NSString *msg = [self buildRPC:@"alipay.antisle.monopoly.h5.queryDessertBattleRankInfo" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"保护地: 查询甜品战斗排行"];
}

@end
