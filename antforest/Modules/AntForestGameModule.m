//
//  AntForestGameModule.m
//

#import "AntForestGameModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kGameURL = @"https://render.alipay.com/p/yuyan/180020010001293606/index.html?caprMode=sync";

@implementation AntForestGameModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"gamecenter";
        self.displayName = @"游戏中心";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self queryGameTaskList];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_game_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"gamecenter"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kGameURL];
    }
}

- (void)queryGameTaskList {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\",\"version\":\"20250821\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antieptask.listTaskopengreen" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"游戏: 请求任务列表"];
}

- (void)finishGameTask:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", taskId];
    NSString *msg = [self buildRPC:@"com.alipay.antiep.finishTask" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"游戏: 完成任务 %@", taskId]];
}

- (void)claimGameTaskAward:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", taskId];
    NSString *msg = [self buildRPC:@"com.alipay.antiep.receiveTaskAward" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"游戏: 领取奖励 %@", taskId]];
}

- (void)drawAntOrchard:(NSString *)activityId {
    NSString *body = [NSString stringWithFormat:@"{\"activityId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", activityId];
    NSString *msg = [self buildRPC:@"com.alipay.antiepdrawprod.drawantorchard" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"游戏: 抽奖"];
}

- (void)batchDrawAntOrchard:(NSString *)activityId count:(NSInteger)count {
    NSString *body = [NSString stringWithFormat:@"{\"activityId\":\"%@\",\"count\":%ld,\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", activityId, (long)count];
    NSString *msg = [self buildRPC:@"com.alipay.antiepdrawprod.batchDrawantorchard" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"游戏: 批量抽奖"];
}

@end
