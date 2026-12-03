//
//  AntForestGreenFinanceModule.h — 绿色金融（移植自 Sesame-GR GreenFinance）
//

#import "AntForestModule.h"

NS_ASSUME_NONNULL_BEGIN

@interface AntForestGreenFinanceModule : AntForestModule

- (void)queryStudentLotteryIndex;
- (void)multiDrawsLottery:(NSInteger)count;
- (void)queryGreenFinanceTasks;

@end

NS_ASSUME_NONNULL_END
