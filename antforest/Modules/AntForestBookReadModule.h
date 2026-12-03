//
//  AntForestBookReadModule.h — 图书阅读（移植自 Sesame-GR AntBookRead）
//

#import "AntForestModule.h"

NS_ASSUME_NONNULL_BEGIN

@interface AntForestBookReadModule : AntForestModule

- (void)queryBookTaskList;
- (void)finishBookTask:(NSString *)taskId;
- (void)claimBookTaskAward:(NSString *)taskId;
- (void)queryBookTreasureBox;
- (void)openBookTreasureBox;

@end

NS_ASSUME_NONNULL_END
