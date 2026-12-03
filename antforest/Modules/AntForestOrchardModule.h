//
//  AntForestOrchardModule.h — 庄园果园（移植自 Sesame-GR AntOrchard）
//

#import "AntForestModule.h"

NS_ASSUME_NONNULL_BEGIN

@interface AntForestOrchardModule : AntForestModule

- (void)orchardIndex;
- (void)orchardSign;
- (void)orchardListTask;
- (void)feedAnimal:(NSString *)animalType farmId:(NSString *)farmId;
- (void)enterKitchen;
- (void)makeSnack;
- (void)orchardSpreadManure;
- (void)syncAnimalStatus:(NSString *)farmId;
- (void)drawLottery;
- (void)claimSupportAgriReward;

@end

NS_ASSUME_NONNULL_END
