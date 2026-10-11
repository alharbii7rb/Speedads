#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <objc/runtime.h>

#define SPEED_MULTIPLIER 29.0

@implementation AVPlayer (SpeedAdHook)
+ (void)load {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        Method originalMethod = class_getInstanceMethod([self class], @selector(play));
        Method swizzledMethod = class_getInstanceMethod([self class], @selector(custom_play));
        method_exchangeImplementations(originalMethod, swizzledMethod);
    });
}
- (void)custom_play {
    [self custom_play];
    self.rate = SPEED_MULTIPLIER;
}
@end

@implementation NSTimer (SpeedAdHook)
+ (void)load {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        Method originalMethod = class_getClassMethod(object_getClass((id)self), @selector(scheduledTimerWithTimeInterval:target:selector:userInfo:repeats:));
        Method swizzledMethod = class_getClassMethod(object_getClass((id)self), @selector(custom_scheduledTimerWithTimeInterval:target:selector:userInfo:repeats:));
        method_exchangeImplementations(originalMethod, swizzledMethod);
    });
}
+ (NSTimer *)custom_scheduledTimerWithTimeInterval:(NSTimeInterval)interval
                                            target:(id)target
                                          selector:(SEL)selector
                                          userInfo:(id)userInfo
                                           repeats:(BOOL)repeats {
    return [self custom_scheduledTimerWithTimeInterval:(interval / SPEED_MULTIPLIER)
                                                target:target
                                              selector:selector
                                              userInfo:userInfo
                                               repeats:repeats];
}
@end

__attribute__((constructor))
static void initializer(void) {
    NSLog(@"[SpeedAd] 29x Loaded Successfully");
}
