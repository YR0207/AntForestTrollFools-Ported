//
//  AntForestInsuranceModule.h — 蚂蚁保障（移植自 Sesame-GR AntInsurance）
//

#import "AntForestModule.h"

NS_ASSUME_NONNULL_BEGIN

@interface AntForestInsuranceModule : AntForestModule

- (void)queryInsuranceTasks;
- (void)claimInsuranceAward:(NSString *)taskId;

@end

NS_ASSUME_NONNULL_END
