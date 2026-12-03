//
//  AntForestOmegakoiModule.m
//

#import "AntForestOmegakoiModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kOmegakoiURL = @"https://render.alipay.com/p/yuyan/180020010001279274/lotteryMachine.html?caprMode=sync";

@implementation AntForestOmegakoiModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"omegakoi";
        self.displayName = @"锦鲤小镇";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self queryOmegakoiTaskList];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_omega_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"omegakoi"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kOmegakoiURL];
    }
}

- (void)queryOmegakoiTaskList {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.omegakoi.task.list" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"锦鲤: 请求任务列表"];
}

- (void)finishOmegakoiTask:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", taskId];
    NSString *msg = [self buildRPC:@"com.alipay.omegakoi.task.finish" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"锦鲤: 完成任务 %@", taskId]];
}

- (void)claimOmegakoiAward:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", taskId];
    NSString *msg = [self buildRPC:@"com.alipay.omegakoi.task.award" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"锦鲤: 领取奖励 %@", taskId]];
}

@end
