//
//  AntForestGameModule.h — 游戏中心（移植自 Sesame-GR AntGame）
//

#import "AntForestModule.h"

NS_ASSUME_NONNULL_BEGIN

@interface AntForestGameModule : AntForestModule

- (void)queryGameTaskList;
- (void)finishGameTask:(NSString *)taskId;
- (void)claimGameTaskAward:(NSString *)taskId;
- (void)drawAntOrchard:(NSString *)activityId;
- (void)batchDrawAntOrchard:(NSString *)activityId count:(NSInteger)count;

@end

NS_ASSUME_NONNULL_END
