//
//  AntForestOceanModule.m
//

#import "AntForestOceanModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kOceanURL = @"https://render.alipay.com/p/yuyan/180020010001290531/index.html?caprMode=sync&source=ANT_OCEAN";

@implementation AntForestOceanModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"antocean";
        self.displayName = @"海洋任务";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self queryOceanTaskList];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_ocean_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"antocean"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kOceanURL];
    }
}

- (void)queryOceanTaskList {
    NSString *body = @"{\"source\":\"ANT_FOREST\",\"uniqueId\":\"ocean_task\"}";
    NSString *msg = [self buildRPC:@"alipay.antocean.ocean.h5.queryTaskList" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"海洋: 请求任务列表"];
}

- (void)finishOceanTask:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"ANT_FOREST\"}", taskId];
    NSString *msg = [self buildRPC:@"alipay.antocean.ocean.h5.finishTask" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"海洋: 完成任务 %@", taskId]];
}

- (void)claimOceanAward:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"ANT_FOREST\"}", taskId];
    NSString *msg = [self buildRPC:@"alipay.antocean.ocean.h5.receiveTaskAward" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"海洋: 领取奖励 %@", taskId]];
}

- (void)queryOceanFriendList {
    NSString *body = @"{\"source\":\"ANT_FOREST\",\"uniqueId\":\"ocean_friend\"}";
    NSString *msg = [self buildRPC:@"alipay.antocean.ocean.h5.queryFriendList" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"海洋: 查询好友列表"];
}

@end
