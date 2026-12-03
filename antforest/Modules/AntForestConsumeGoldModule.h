//
//  AntForestConsumeGoldModule.h — 消耗金豆（移植自 Sesame-GR ConsumeGold）
//

#import "AntForestModule.h"

NS_ASSUME_NONNULL_BEGIN

@interface AntForestConsumeGoldModule : AntForestModule

- (void)queryConsumeGoldTasks;
- (void)finishConsumeGoldTask:(NSString *)taskId;
- (void)claimConsumeGoldAward:(NSString *)taskId;
- (void)queryGoldExchangeIndex;

@end

NS_ASSUME_NONNULL_END
