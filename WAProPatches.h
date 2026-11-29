#import <UIKit/UIKit.h>

@interface WAProPatches : NSObject

+ (instancetype)shared;
- (void)installAllPatchHooks;
- (NSArray<NSString *> *)scanWhatsAppRuntimeClasses:(NSString *)filter;
- (NSArray<NSString *> *)recentSignalLogs;
- (void)appendSignalLog:(NSString *)entry;
- (void)translateText:(NSString *)text completion:(void(^)(NSString *translated))completion;

@end
