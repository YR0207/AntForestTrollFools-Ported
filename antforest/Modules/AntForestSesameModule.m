//
//  AntForestSesameModule.m — 芝麻信用/会员中心实现
//

#import "AntForestSesameModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kSesameURL = @"https://render.alipay.com/p/yuyan/180020010001290531/index.html?caprMode=sync&source=ANT_OCEAN";

@implementation AntForestSesameModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"sesame";
        self.displayName = @"芝麻信用";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self querySesameTaskList];
    [self alchemy];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_sesame_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"sesame"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kSesameURL];
    }
}

- (void)querySesameTaskList {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.antgroup.zmxy.zmmemberop.biz.rpc.PointHomeRpcManager.queryTreasureBox" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"芝麻: 请求任务列表"];
}

- (void)alchemy {
    NSString *body = @"{\"outerNewHand\":false,\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.antgroup.zmxy.zmmemberop.biz.rpc.AlchemyRpcManager.alchemy" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"芝麻: 炼金"];
}

- (void)claimAlchemyAward {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.antgroup.zmxy.zmmemberop.biz.rpc.AlchemyRpcManager.claimAward" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"芝麻: 领取炼金奖励"];
}

- (void)queryTreasureBox {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.antgroup.zmxy.zmmemberop.biz.rpc.PointHomeRpcManager.queryTreasureBox" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"芝麻: 请求宝箱"];
}

- (void)openTreasureBox {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.antgroup.zmxy.zmmemberop.biz.rpc.PointHomeRpcManager.openTreasureBox" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"芝麻: 打开宝箱"];
}

- (void)goldenBeanSign {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.goldenbean.sign" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"金豆: 签到"];
}

- (void)youthPrivilegeDaily {
    NSString *body = @"{\"source\":\"chInfo_ch_appcenter__chsub_9patch\"}";
    NSString *msg = [self buildRPC:@"com.alipay.goldenbean.trigger" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"青春特权: 每日领取"];
}

@end
