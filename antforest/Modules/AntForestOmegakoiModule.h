//
//  AntForestOmegakoiModule.h — 锦鲤小镇（移植自 Sesame-GR OmegakoiTown）
//

#import "AntForestModule.h"

NS_ASSUME_NONNULL_BEGIN

@interface AntForestOmegakoiModule : AntForestModule

- (void)queryOmegakoiTaskList;
- (void)finishOmegakoiTask:(NSString *)taskId;
- (void)claimOmegakoiAward:(NSString *)taskId;

@end

NS_ASSUME_NONNULL_END
