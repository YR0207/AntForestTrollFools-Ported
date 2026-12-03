//
//  AntForestInsuranceModule.m
//

#import "AntForestInsuranceModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kInsuranceURL = @"https://render.alipay.com/p/yuyan/180020010001279274/lotteryMachine.html?caprMode=sync";

@implementation AntForestInsuranceModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"antinsurance";
        self.displayName = @"蚂蚁保障";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self queryInsuranceTasks];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_ins_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"antinsurance"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kInsuranceURL];
    }
}

- (void)queryInsuranceTasks {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antinsurance.task.list" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"保障: 请求任务列表"];
}

- (void)claimInsuranceAward:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", taskId];
    NSString *msg = [self buildRPC:@"com.alipay.antinsurance.task.award" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"保障: 领取奖励 %@", taskId]];
}

@end
