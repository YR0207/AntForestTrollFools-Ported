//
//  AntForestModule.m
//

#import "AntForestModule.h"

@implementation AntForestModule

+ (instancetype)moduleWithId:(NSString *)moduleId displayName:(NSString *)displayName {
    AntForestModule *m = [[self alloc] init];
    m.moduleId = moduleId;
    m.displayName = displayName;
    m.logBuffer = [NSMutableArray array];
    m.cooldown = 300; // default 5 min
    return m;
}

- (void)run {
    self.status = AFModuleStatusRunning;
}

- (void)stop {
    self.status = AFModuleStatusPaused;
}

- (NSString *)drainLog {
    @synchronized (self.logBuffer) {
        NSString *all = [self.logBuffer componentsJoinedByString:@"\n"];
        [self.logBuffer removeAllObjects];
        return all;
    }
}

- (BOOL)cooldownPassed:(NSTimeInterval)now {
    return (now - self.lastRunTime) >= self.cooldown;
}

- (void)markRun:(NSTimeInterval)now {
    self.lastRunTime = now;
}

@end
