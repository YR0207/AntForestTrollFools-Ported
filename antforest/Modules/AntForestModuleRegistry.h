//
//  AntForestModuleRegistry.h
//  模块注册表（移植自 Sesame-GR 的 ModelTask 体系）
//

#import <Foundation/Foundation.h>
#import "AntForestModule.h"

NS_ASSUME_NONNULL_BEGIN

@interface AntForestModuleRegistry : NSObject

+ (instancetype)shared;
- (void)registerModule:(AntForestModule *)module;
- (void)unregisterModule:(NSString *)moduleId;
- (AntForestModule *)moduleForId:(NSString *)moduleId;
- (NSArray<AntForestModule *> *)allModules;
- (NSArray<AntForestModule *> *)enabledModules;
- (AntForestModule *)moduleForURL:(NSString *)url;
- (void)runModule:(NSString *)moduleId;
- (void)runAllEnabled;
- (void)registerBridge:(id)bridge url:(NSString *)url moduleId:(NSString *)moduleId;
- (void)unregisterBridge:(NSString *)moduleId;
- (id)bridgeForModule:(NSString *)moduleId;

@end

NS_ASSUME_NONNULL_END
