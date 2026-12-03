//
//  AntForestCharityModule.m
//

#import "AntForestCharityModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kCharityURL = @"https://render.alipay.com/p/yuyan/180020010001279274/lotteryMachine.html?caprMode=sync";

@implementation AntForestCharityModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"charitygame";
        self.displayName = @"公益游戏";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self queryCharityTasks];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_charity_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"charitygame"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kCharityURL];
    }
}

- (void)queryCharityTasks {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.charitygamecenter.queryOptionalPlay" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"公益: 请求任务列表"];
}

- (void)queryOptionalPlay {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.charitygamecenter.queryOptionalPlay" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"公益: 查询可选游戏"];
}

@end
