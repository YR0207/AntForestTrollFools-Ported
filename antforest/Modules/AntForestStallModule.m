//
//  AntForestStallModule.m — 新村集市实现
//

#import "AntForestStallModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kStallURL = @"https://66666674.h5app.alipay.com/www/index.html";

@implementation AntForestStallModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"antstall";
        self.displayName = @"新村集市";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self queryTaskList];
}

#pragma mark - RPC

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_stall_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"antstall"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kStallURL];
    }
}

#pragma mark - Tasks

- (void)queryTaskList {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\",\"version\":\"0.1.2411251623.29\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antstall.task.list" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"新村集市: 请求任务列表"];
}

- (void)finishTask:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", taskId];
    NSString *msg = [self buildRPC:@"com.alipay.antstall.task.finish" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"新村集市: 完成任务 %@", taskId]];
}

- (void)claimTaskAward:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", taskId];
    NSString *msg = [self buildRPC:@"com.alipay.antstall.task.award" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"新村集市: 领取奖励 %@", taskId]];
}

- (void)collectManure {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antstall.manure.collectManure" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"新村集市: 收取肥料"];
}

@end
