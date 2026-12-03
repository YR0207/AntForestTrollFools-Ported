//
//  AntForestModule.h
//  移植自 Sesame-GR 的模块化架构
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@class AntForestManager;

NS_ASSUME_NONNULL_BEGIN

@class AntForestManager;

typedef NS_ENUM(NSInteger, AFModuleStatus) {
    AFModuleStatusIdle = 0,
    AFModuleStatusRunning,
    AFModuleStatusPaused,
    AFModuleStatusError,
};

@interface AntForestModule : NSObject

@property (nonatomic, weak, nullable) AntForestManager *manager;
@property (nonatomic, copy) NSString *moduleId;
@property (nonatomic, copy) NSString *displayName;
@property (nonatomic, assign) BOOL enabled;
@property (nonatomic, assign) AFModuleStatus status;
@property (nonatomic, strong) NSMutableArray<NSString *> *logBuffer;
@property (nonatomic, assign) NSTimeInterval lastRunTime;
@property (nonatomic, assign) NSTimeInterval cooldown;

+ (instancetype)moduleWithId:(NSString *)moduleId displayName:(NSString *)displayName;
- (void)run;
- (void)stop;
- (NSString *)drainLog;
- (BOOL)cooldownPassed:(NSTimeInterval)now;
- (void)markRun:(NSTimeInterval)now;

@end

NS_ASSUME_NONNULL_END
