//
//  AntForestSportsModule.m
//

#import "AntForestSportsModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kSportsURL = @"https://render.alipay.com/p/yuyan/180020010001279274/lotteryMachine.html?caprMode=sync&sceneCode=ANTFOREST_ACTIVITY_DRAW&source=task_entry";

@implementation AntForestSportsModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"antsports";
        self.displayName = @"运动任务";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self querySportsTaskList];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_sports_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"antsports"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kSportsURL];
    }
}

- (void)querySportsTaskList {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\",\"version\":\"20250821\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antieptask.listTaskopengreen" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"运动: 请求任务列表"];
}

- (void)finishSportsTask:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", taskId];
    NSString *msg = [self buildRPC:@"com.alipay.antiep.finishTask" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"运动: 完成任务 %@", taskId]];
}

- (void)claimSportsTaskAward:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", taskId];
    NSString *msg = [self buildRPC:@"com.alipay.antiep.receiveTaskAward" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"运动: 领取奖励 %@", taskId]];
}

- (void)querySportsRank {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"alipay.mobile.logisticsinteraction.account.queryPointAccount" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"运动: 查询积分"];
}

@end
