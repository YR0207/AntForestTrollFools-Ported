//
//  AntForestBookReadModule.m
//

#import "AntForestBookReadModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kBookURL = @"https://render.alipay.com/p/yuyan/180020010001279274/lotteryMachine.html?caprMode=sync";

@implementation AntForestBookReadModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"antbookread";
        self.displayName = @"图书阅读";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self queryBookTaskList];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_book_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"antbookread"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kBookURL];
    }
}

- (void)queryBookTaskList {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antbookpromo.taskcenter.queryTreasureBox" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"图书: 请求任务列表"];
}

- (void)finishBookTask:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", taskId];
    NSString *msg = [self buildRPC:@"com.alipay.antbookpromo.taskcenter.taskFinish" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"图书: 完成任务 %@", taskId]];
}

- (void)claimBookTaskAward:(NSString *)taskId {
    NSString *body = [NSString stringWithFormat:@"{\"taskId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", taskId];
    NSString *msg = [self buildRPC:@"com.alipay.antbookpromo.taskcenter.collectTaskPrize" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"图书: 领取奖励 %@", taskId]];
}

- (void)queryBookTreasureBox {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antbookpromo.taskcenter.queryTreasureBox" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"图书: 请求宝箱"];
}

- (void)openBookTreasureBox {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antbookpromo.taskcenter.openTreasureBox" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"图书: 打开宝箱"];
}

@end
