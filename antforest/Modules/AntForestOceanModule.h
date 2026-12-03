//
//  AntForestOceanModule.h — 海洋任务扩展（移植自 Sesame-GR AntOcean）
//

#import "AntForestModule.h"

NS_ASSUME_NONNULL_BEGIN

@interface AntForestOceanModule : AntForestModule

- (void)queryOceanTaskList;
- (void)finishOceanTask:(NSString *)taskId;
- (void)claimOceanAward:(NSString *)taskId;
- (void)queryOceanFriendList;

@end

NS_ASSUME_NONNULL_END
