//
//  AntForestParcelModule.m
//

#import "AntForestParcelModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kParcelURL = @"https://2021003115672468.h5app.alipay.com/www/index.html";

@implementation AntForestParcelModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"parceljourney";
        self.displayName = @"包裹游历";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self queryParcelMap];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_parcel_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"parceljourney"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kParcelURL];
    }
}

- (void)queryParcelMap {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"alipay.mobile.logisticsinteraction.game.parcelMap" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"包裹: 请求包裹地图"];
}

- (void)queryParcelPointAccount {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"alipay.mobile.logisticsinteraction.account.queryPointAccount" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"包裹: 查询积分"];
}

@end
