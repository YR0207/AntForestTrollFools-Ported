//
//  AntForestSportsModule.h — 运动任务（移植自 Sesame-GR AntSports）
//

#import "AntForestModule.h"

NS_ASSUME_NONNULL_BEGIN

@interface AntForestSportsModule : AntForestModule

- (void)querySportsTaskList;
- (void)finishSportsTask:(NSString *)taskId;
- (void)claimSportsTaskAward:(NSString *)taskId;
- (void)querySportsRank;

@end

NS_ASSUME_NONNULL_END
