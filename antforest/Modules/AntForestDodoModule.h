//
//  AntForestDodoModule.h — DODO（移植自 Sesame-GR AntDodo）
//

#import "AntForestModule.h"

NS_ASSUME_NONNULL_BEGIN

@interface AntForestDodoModule : AntForestModule

- (void)queryDodoTaskList;
- (void)finishDodoTask:(NSString *)taskId;
- (void)claimDodoTaskAward:(NSString *)taskId;

@end

NS_ASSUME_NONNULL_END
