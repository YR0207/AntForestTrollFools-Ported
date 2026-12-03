//
//  AntForestMerchantModule.h — 商家服务（移植自 Sesame-GR MerchantService）
//

#import "AntForestModule.h"

NS_ASSUME_NONNULL_BEGIN

@interface AntForestMerchantModule : AntForestModule

- (void)queryMerchantTasks;
- (void)finishMerchantTask:(NSString *)taskId;
- (void)claimMerchantAward:(NSString *)taskId;

@end

NS_ASSUME_NONNULL_END
