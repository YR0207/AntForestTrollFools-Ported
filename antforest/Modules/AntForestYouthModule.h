//
//  AntForestYouthModule.h — 青春特权（移植自 Sesame-GR YouthPrivilege）
//

#import "AntForestModule.h"

NS_ASSUME_NONNULL_BEGIN

@interface AntForestYouthModule : AntForestModule

- (void)youthPrivilegeDaily;
- (void)queryYouthPrivilegeIndex;
- (void)claimYouthPrivilegeAward:(NSString *)awardId;

@end

NS_ASSUME_NONNULL_END
