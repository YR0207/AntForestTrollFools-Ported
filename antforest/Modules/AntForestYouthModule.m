//
//  AntForestYouthModule.m
//

#import "AntForestYouthModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kYouthURL = @"https://render.alipay.com/p/yuyan/180020010001290531/index.html?caprMode=sync&source=ANT_OCEAN";

@implementation AntForestYouthModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"youthprivilege";
        self.displayName = @"青春特权";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self youthPrivilegeDaily];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_youth_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"youthprivilege"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kYouthURL];
    }
}

- (void)youthPrivilegeDaily {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.goldenbean.trigger" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"青春特权: 每日领取"];
}

- (void)queryYouthPrivilegeIndex {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"alipay.membertangram.biz.rpc.student.queryLotteryIndex" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"青春特权: 查询索引"];
}

- (void)claimYouthPrivilegeAward:(NSString *)awardId {
    NSString *body = [NSString stringWithFormat:@"{\"awardId\":\"%@\",\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}", awardId];
    NSString *msg = [self buildRPC:@"com.alipay.goldenbean.trigger" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"青春特权: 领取奖励 %@", awardId]];
}

@end
