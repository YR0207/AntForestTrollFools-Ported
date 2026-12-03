//
//  AntForestProtectModule.h — 保护地扩展（移植自 Sesame-GR ProtectEcology）
//

#import "AntForestModule.h"

NS_ASSUME_NONNULL_BEGIN

@interface AntForestProtectModule : AntForestModule

- (void)queryMonopolyEntryInfo;
- (void)rollMonopolyDice;
- (void)switchMonopolyMap:(NSString *)mapId;
- (void)queryPatrolTasks;
- (void)patrolGo;
- (void)queryDessertBattleRank;

@end

NS_ASSUME_NONNULL_END
