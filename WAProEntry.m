#import <UIKit/UIKit.h>
#import "WAProConfig.h"
#import "WAProVisuals.h"
#import "WAProPatches.h"
#import "WAProMenu.h"

__attribute__((constructor))
static void WAProTweakEntry(void) {
    @autoreleasepool {
        // Install runtime hooks early (zero Substrate dependency — ESign / iOS 27.2 ready)
        [[WAProConfig shared] registerDefaults];
        [[WAProVisuals shared] installVisualHooks];
        [[WAProPatches shared] installAllPatchHooks];

        // Attach background & floating button once the app UI window finishes launching
        [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidBecomeActiveNotification
                                                          object:nil
                                                           queue:[NSOperationQueue mainQueue]
                                                      usingBlock:^(NSNotification * _Nonnull note) {
            static dispatch_once_t onceToken;
            dispatch_once(&onceToken, ^{
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [[WAProVisuals shared] reloadBackground];
                    [[WAProMenu shared] attachFloatingButton];
                });
            });
        }];
    }
}
