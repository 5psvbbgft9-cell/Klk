#import <UIKit/UIKit.h>

@interface WAProVisuals : NSObject

+ (instancetype)shared;
- (void)installVisualHooks;
- (void)refreshAllVisuals;
- (void)reloadBackground;
- (UIImage *)currentBackgroundPreviewImage;
- (NSArray<NSString *> *)gradientPresetNames;
- (NSArray<UIColor *> *)colorsForGradientIndex:(NSInteger)idx;

@end
