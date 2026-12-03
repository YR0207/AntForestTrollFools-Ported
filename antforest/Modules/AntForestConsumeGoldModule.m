//
//  AntForestConsumeGoldModule.m
//

#import "AntForestConsumeGoldModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kConsumeURL = @"https://render.alipay.com/p/yuyan/180020010001279274/lotteryMachine.html?caprMode=sync";

@implementation AntForestConsumeGoldModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"consumegold";
        self.displayName = @"消耗金豆";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self queryConsumeGoldTasks];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_cgold_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"consumegold"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kConsumeURL];
    }
}

- (void)queryConsumeGoldTasks {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antgoldenbean.consume.queryTaskList" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"消耗金豆: 请求任务列表"];
}

- (void)finishConsumeGoldTask:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", taskId];
    NSString *msg = [self buildRPC:@"com.alipay.antgoldenbean.consume.finishTask" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"消耗金豆: 完成任务 %@", taskId]];
}

- (void)claimConsumeGoldAward:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", taskId];
    NSString *msg = [self buildRPC:@"com.alipay.antgoldenbean.consume.receiveTaskAward" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"消耗金豆: 领取奖励 %@", taskId]];
}

- (void)queryGoldExchangeIndex {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antgoldenbean.queryExchangeIndex" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"消耗金豆: 查询兑换索引"];
}

@end
