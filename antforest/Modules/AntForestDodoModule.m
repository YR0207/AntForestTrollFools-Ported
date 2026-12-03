//
//  AntForestDodoModule.m
//

#import "AntForestDodoModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kDodoURL = @"https://render.alipay.com/p/yuyan/180020010001293606/index.html?caprMode=sync";

@implementation AntForestDodoModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"dodo";
        self.displayName = @"DODO";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self queryDodoTaskList];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_dodo_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"dodo"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kDodoURL];
    }
}

- (void)queryDodoTaskList {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antdodo.task.list" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"DODO: 请求任务列表"];
}

- (void)finishDodoTask:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", taskId];
    NSString *msg = [self buildRPC:@"com.alipay.antdodo.task.finish" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"DODO: 完成任务 %@", taskId]];
}

- (void)claimDodoTaskAward:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", taskId];
    NSString *msg = [self buildRPC:@"com.alipay.antdodo.task.award" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"DODO: 领取奖励 %@", taskId]];
}

@end
