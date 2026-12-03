//
//  AntForestAncientTreeModule.m
//

#import "AntForestAncientTreeModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kAncientURL = @"https://render.alipay.com/p/yuyan/180020010001279274/lotteryMachine.html?caprMode=sync";

@implementation AntForestAncientTreeModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"ancienttree";
        self.displayName = @"古树保护";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self queryAncientTreeTasks];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_tree_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"ancienttree"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kAncientURL];
    }
}

- (void)queryAncientTreeTasks {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"alipay.bizfmcg.greenlife.retrieveCurrentActivity" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"古树: 请求任务列表"];
}

- (void)claimAncientTreeReward {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"alipay.bizfmcg.greenlife.retrieveCurrentActivity" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"古树: 领取奖励"];
}

@end
