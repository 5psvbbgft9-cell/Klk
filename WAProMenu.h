#import <UIKit/UIKit.h>

@interface WAProMenu : NSObject

+ (instancetype)shared;
- (void)attachFloatingButton;
- (void)presentMenu;

@end
