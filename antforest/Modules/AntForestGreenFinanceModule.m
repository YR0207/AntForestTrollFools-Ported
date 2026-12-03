//
//  AntForestGreenFinanceModule.m
//

#import "AntForestGreenFinanceModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kGreenURL = @"https://render.alipay.com/p/yuyan/180020010001290531/index.html?caprMode=sync&source=ANT_OCEAN";

@implementation AntForestGreenFinanceModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"greenfinance";
        self.displayName = @"绿色金融";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self queryGreenFinanceTasks];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_green_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"greenfinance"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kGreenURL];
    }
}

- (void)queryGreenFinanceTasks {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"alipay.membertangram.biz.rpc.student.queryLotteryIndex" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"绿色金融: 请求任务列表"];
}

- (void)queryStudentLotteryIndex {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"alipay.membertangram.biz.rpc.student.queryLotteryIndex" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"绿色金融: 查询抽奖索引"];
}

- (void)multiDrawsLottery:(NSInteger)count {
    NSString *body = [NSString stringWithFormat:@"{\"count\":%ld,\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", (long)count];
    NSString *msg = [self buildRPC:@"alipay.membertangram.biz.rpc.student.multiDrawsLottery" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"绿色金融: 抽奖"];
}

@end
