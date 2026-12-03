//
//  AntForestStallModule.h — 新村集市（移植自 Sesame-GR AntStall）
//

#import "AntForestModule.h"

NS_ASSUME_NONNULL_BEGIN

@interface AntForestStallModule : AntForestModule

- (void)queryTaskList;
- (void)finishTask:(NSString *)taskId;
- (void)claimTaskAward:(NSString *)taskId;
- (void)collectManure;

@end

NS_ASSUME_NONNULL_END
