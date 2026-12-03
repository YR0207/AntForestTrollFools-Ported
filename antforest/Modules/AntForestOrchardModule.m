//
//  AntForestOrchardModule.m — 庄园果园实现
//

#import "AntForestOrchardModule.h"
#import "AntForestManager.h"
#import "AntForestModuleRegistry.h"

static NSString * const kOrchardURL = @"https://render.alipay.com/p/yuyan/180020010001263018/game.html?caprMode=sync";

@implementation AntForestOrchardModule

- (instancetype)init {
    self = [super init];
    if (self) {
        self.moduleId = @"antorchard";
        self.displayName = @"庄园果园";
        self.enabled = NO;
    }
    return self;
}

- (void)run {
    [super run];
    [self orchardIndex];
    [self orchardSign];
    [self orchardListTask];
}

- (NSString *)buildRPC:(NSString *)operationType requestData:(NSString *)requestData {
    NSString *timeStamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970] * 1000];
    NSString *randNum = [AntForestManager getNumberRandom:15];
    NSString *callbackId = [NSString stringWithFormat:@"rpc_orchard_%@.%@", timeStamp, randNum];
    return [NSString stringWithFormat:@"[{\"handlerName\":\"rpc\",\"data\":{\"operationType\":\"%@\",\"showError\":false,\"showLoading\":false,\"requestData\":[%@],\"getResponse\":true},\"callbackId\":\"%@\"}]",
            operationType, requestData, callbackId];
}

- (void)safeFlush:(NSString *)msg {
    id bridge = [[AntForestModuleRegistry shared] bridgeForModule:@"antorchard"];
    if (bridge && [bridge respondsToSelector:@selector(_doFlushMessageQueue:url:)]) {
        [self.manager safeFlushBridge:bridge message:msg url:kOrchardURL];
    }
}

- (void)orchardIndex {
    NSString *body = @"{\"source\":\"ANTFARM\",\"version\":\"20250821\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antfarm.orchardIndex" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"果园: 请求果园首页"];
}

- (void)orchardSign {
    NSString *body = @"{\"source\":\"ANTFARM\",\"bizType\":\"ANTFOREST\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antfarm.orchardSign" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"果园: 签到"];
}

- (void)orchardListTask {
    NSString *body = @"{\"source\":\"ANTFARM\",\"version\":\"20250821\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antfarm.orchardListTask" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"果园: 请求任务列表"];
}

- (void)feedAnimal:(NSString *)animalType farmId:(NSString *)farmId {
    NSString *body = [NSString stringWithFormat:@"{\"animalType\":\"%@\",\"farmId\":\"%@\",\"source\":\"ANTFARM\"}", animalType, farmId];
    NSString *msg = [self buildRPC:@"com.alipay.antfarm.feedAnimal" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:[NSString stringWithFormat:@"果园: 喂动物 %@", animalType]];
}

- (void)enterKitchen {
    NSString *body = @"{\"source\":\"ANTFARM\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antfarm.enterKitchen" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"果园: 进入厨房"];
}

- (void)makeSnack {
    NSString *body = @"{\"source\":\"ANTFARM\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antfarm.makeSnack" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"果园: 制作零食"];
}

- (void)orchardSpreadManure {
    NSString *body = @"{\"source\":\"ANTFARM\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antfarm.orchardSpreadManure" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"果园: 施肥"];
}

- (void)syncAnimalStatus:(NSString *)farmId {
    NSString *body = [NSString stringWithFormat:@"{\"farmId\":\"%@\",\"source\":\"ANTFARM\"}", farmId];
    NSString *msg = [self buildRPC:@"com.alipay.antfarm.syncAnimalStatus" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"果园: 同步动物状态"];
}

- (void)drawLottery {
    NSString *body = @"{\"source\":\"ANTFARM\",\"bizType\":\"ANTFOREST\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antorchard.drawLottery" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"果园: 抽奖"];
}

- (void)claimSupportAgriReward {
    NSString *body = @"{\"source\":\"ANTFARM\",\"bizType\":\"ANTFOREST\"}";
    NSString *msg = [self buildRPC:@"com.alipay.antorchard.claimSupportAgriReward" requestData:body];
    [self safeFlush:msg];
    [self.logBuffer addObject:@"果园: 领取助农奖励"];
}

@end
