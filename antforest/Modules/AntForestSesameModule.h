//
//  AntForestSesameModule.h — 芝麻信用/会员中心（移植自 Sesame-GR AntMember）
//

#import "AntForestModule.h"

NS_ASSUME_NONNULL_BEGIN

@interface AntForestSesameModule : AntForestModule

- (void)querySesameTaskList;
- (void)alchemy;
- (void)claimAlchemyAward;
- (void)queryTreasureBox;
- (void)openTreasureBox;
- (void)goldenBeanSign;
- (void)youthPrivilegeDaily;

@end

NS_ASSUME_NONNULL_END
