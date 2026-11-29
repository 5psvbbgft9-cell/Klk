#import "WAProVisuals.h"
#import "WAProConfig.h"
#import <AVFoundation/AVFoundation.h>
#import <QuartzCore/QuartzCore.h>
#import <ImageIO/ImageIO.h>
#import <CoreImage/CoreImage.h>
#import <objc/runtime.h>

static void WAProVisualSwizzle(Class cls, SEL origSel, SEL swizSel) {
    if (!cls) return;
    Method orig = class_getInstanceMethod(cls, origSel);
    Method swiz = class_getInstanceMethod(cls, swizSel);
    if (!orig || !swiz) return;
    if (class_addMethod(cls, origSel, method_getImplementation(swiz), method_getTypeEncoding(swiz))) {
        class_replaceMethod(cls, swizSel, method_getImplementation(orig), method_getTypeEncoding(orig));
    } else {
        method_exchangeImplementations(orig, swiz);
    }
}

// --- Animated RGB Border Overlay ---
@interface WAProRGBOverlayView : UIView
@property (nonatomic, strong) CAGradientLayer *rgbGradient;
@property (nonatomic, strong) CAShapeLayer *borderMask;
@end

@implementation WAProRGBOverlayView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.userInteractionEnabled = NO;
        self.backgroundColor = [UIColor clearColor];
        self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

        _rgbGradient = [CAGradientLayer layer];
        _rgbGradient.colors = @[
            (id)[UIColor colorWithRed:1.0 green:0.1 blue:0.4 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.2 green:0.8 blue:1.0 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.2 green:1.0 blue:0.5 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.7 green:0.2 blue:1.0 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:1.0 green:0.1 blue:0.4 alpha:1.0].CGColor
        ];
        _rgbGradient.startPoint = CGPointMake(0, 0);
        _rgbGradient.endPoint = CGPointMake(1, 1);

        _borderMask = [CAShapeLayer layer];
        _borderMask.fillColor = [UIColor clearColor].CGColor;
        _borderMask.strokeColor = [UIColor whiteColor].CGColor;
        _borderMask.lineWidth = 4.0;
        _rgbGradient.mask = _borderMask;

        [self.layer addSublayer:_rgbGradient];
        [self startAnimating];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    _rgbGradient.frame = self.bounds;
    CGRect inset = CGRectInset(self.bounds, 2, 2);
    UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:inset cornerRadius:42.0];
    _borderMask.path = path.CGPath;
}

- (void)startAnimating {
    CABasicAnimation *anim = [CABasicAnimation animationWithKeyPath:@"colors"];
    anim.fromValue = _rgbGradient.colors;
    anim.toValue = @[
        (id)[UIColor colorWithRed:0.2 green:1.0 blue:0.5 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.7 green:0.2 blue:1.0 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:1.0 green:0.1 blue:0.4 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.2 green:0.8 blue:1.0 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.2 green:1.0 blue:0.5 alpha:1.0].CGColor
    ];
    anim.duration = 2.6;
    anim.autoreverses = YES;
    anim.repeatCount = HUGE_VALF;
    anim.removedOnCompletion = NO;
    [_rgbGradient addAnimation:anim forKey:@"rgbPulse"];
}

@end

// --- Background Container View ---
@interface WAProBackgroundView : UIView
@property (nonatomic, strong) UIImageView *imageView;
@property (nonatomic, strong) CAGradientLayer *gradientLayer;
@property (nonatomic, strong) AVQueuePlayer *videoPlayer;
@property (nonatomic, strong) AVPlayerLooper *videoLooper;
@property (nonatomic, strong) AVPlayerLayer *videoLayer;
@property (nonatomic, strong) UIVisualEffectView *blurView;
@property (nonatomic, strong) CAGradientLayer *vignetteLayer;
@property (nonatomic, strong) UIView *darkenView;
@property (nonatomic, strong) UIView *filterView;
@end

@implementation WAProBackgroundView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.userInteractionEnabled = NO;
        self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        self.backgroundColor = [UIColor blackColor];

        _gradientLayer = [CAGradientLayer layer];
        _gradientLayer.startPoint = CGPointMake(0, 0);
        _gradientLayer.endPoint = CGPointMake(1, 1);
        [self.layer addSublayer:_gradientLayer];

        _imageView = [[UIImageView alloc] initWithFrame:self.bounds];
        _imageView.contentMode = UIViewContentModeScaleAspectFill;
        _imageView.clipsToBounds = YES;
        _imageView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [self addSubview:_imageView];

        _blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleDark]];
        _blurView.frame = self.bounds;
        _blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [self addSubview:_blurView];

        _vignetteLayer = [CAGradientLayer layer];
        _vignetteLayer.type = kCAGradientLayerRadial;
        _vignetteLayer.colors = @[
            (id)[UIColor clearColor].CGColor,
            (id)[UIColor colorWithWhite:0 alpha:0.9].CGColor
        ];
        _vignetteLayer.startPoint = CGPointMake(0.5, 0.5);
        _vignetteLayer.endPoint = CGPointMake(1.1, 1.1);
        [self.layer addSublayer:_vignetteLayer];

        _darkenView = [[UIView alloc] initWithFrame:self.bounds];
        _darkenView.backgroundColor = [UIColor blackColor];
        _darkenView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [self addSubview:_darkenView];

        _filterView = [[UIView alloc] initWithFrame:self.bounds];
        _filterView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [self addSubview:_filterView];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    _gradientLayer.frame = self.bounds;
    _videoLayer.frame = self.bounds;
    _vignetteLayer.frame = self.bounds;
}

- (void)stopVideo {
    [_videoPlayer pause];
    [_videoLayer removeFromSuperlayer];
    _videoLooper = nil;
    _videoPlayer = nil;
    _videoLayer = nil;
}

@end

// --- UIKit Swizzle Categories ---
@implementation UIWindow (WAProVisuals)

- (void)wapro_makeKeyAndVisible {
    [self wapro_makeKeyAndVisible];
    if ([[WAProConfig shared] boolForKey:kWAForcedDarkMode]) {
        self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    }
    self.tintColor = [[WAProConfig shared] accentColor];
}

@end

@implementation UITableView (WAProVisuals)

- (void)wapro_didMoveToWindow {
    [self wapro_didMoveToWindow];
    if (!self.window) return;
    WAProConfig *cfg = [WAProConfig shared];
    if (![[cfg stringForKey:kWABGType] isEqualToString:@"none"] && [cfg boolForKey:kWALiquidGlass]) {
        // Keep internal WAPro menu tables untouched
        if (self.tag != 99881) {
            self.backgroundColor = [UIColor clearColor];
            self.backgroundView = nil;
        }
    }
}

@end

@implementation UITableViewCell (WAProVisuals)

- (void)wapro_layoutSubviews {
    [self wapro_layoutSubviews];
    WAProConfig *cfg = [WAProConfig shared];
    if (![[cfg stringForKey:kWABGType] isEqualToString:@"none"] && [cfg boolForKey:kWALiquidGlass]) {
        if (self.tag != 99882) {
            self.backgroundColor = [UIColor colorWithWhite:0.06 alpha:MAX(0.0, [cfg floatForKey:kWAOpacityMessages] * 0.28)];
        }
    }
}

@end

@implementation UITabBar (WAProVisuals)

- (void)wapro_layoutSubviews {
    [self wapro_layoutSubviews];
    WAProConfig *cfg = [WAProConfig shared];
    if ([cfg boolForKey:kWALiquidGlass]) {
        self.translucent = YES;
        self.backgroundImage = [[UIImage alloc] init];
        self.shadowImage = [[UIImage alloc] init];
        self.backgroundColor = [UIColor colorWithWhite:0.08 alpha:[cfg floatForKey:kWAOpacityBars]];
        self.tintColor = [cfg accentColor];
    }
}

@end

@implementation UINavigationBar (WAProVisuals)

- (void)wapro_layoutSubviews {
    [self wapro_layoutSubviews];
    WAProConfig *cfg = [WAProConfig shared];
    if ([cfg boolForKey:kWALiquidGlass]) {
        self.translucent = YES;
        [self setBackgroundImage:[[UIImage alloc] init] forBarMetrics:UIBarMetricsDefault];
        self.shadowImage = [[UIImage alloc] init];
        self.backgroundColor = [UIColor colorWithWhite:0.06 alpha:[cfg floatForKey:kWAOpacityBars]];
        self.tintColor = [cfg accentColor];
    }
}

@end

@implementation UITextView (WAProKeyboard)

- (UIKeyboardAppearance)wapro_keyboardAppearance {
    if ([[WAProConfig shared] boolForKey:kWADarkKeyboard]) {
        return UIKeyboardAppearanceDark;
    }
    return [self wapro_keyboardAppearance];
}

@end

// --- Visual Manager ---
@interface WAProVisuals ()
@property (nonatomic, strong) WAProBackgroundView *bgView;
@property (nonatomic, strong) WAProRGBOverlayView *rgbOverlay;
@property (nonatomic, strong) UIImage *lastPreviewImage;
@end

@implementation WAProVisuals

+ (instancetype)shared {
    static WAProVisuals *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[WAProVisuals alloc] init];
    });
    return inst;
}

- (void)installVisualHooks {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        WAProVisualSwizzle([UIWindow class], @selector(makeKeyAndVisible), @selector(wapro_makeKeyAndVisible));
        WAProVisualSwizzle([UITableView class], @selector(didMoveToWindow), @selector(wapro_didMoveToWindow));
        WAProVisualSwizzle([UITableViewCell class], @selector(layoutSubviews), @selector(wapro_layoutSubviews));
        WAProVisualSwizzle([UITabBar class], @selector(layoutSubviews), @selector(wapro_layoutSubviews));
        WAProVisualSwizzle([UINavigationBar class], @selector(layoutSubviews), @selector(wapro_layoutSubviews));
        WAProVisualSwizzle([UITextView class], @selector(keyboardAppearance), @selector(wapro_keyboardAppearance));

        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(refreshAllVisuals)
                                                     name:kWAProConfigDidChangeNotification
                                                   object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(reloadBackground)
                                                     name:kWAProBackgroundDidChangeNotification
                                                   object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(appDidBecomeActive)
                                                     name:UIApplicationDidBecomeActiveNotification
                                                   object:nil];
    });
}

- (void)appDidBecomeActive {
    if (self.bgView.videoPlayer) {
        [self.bgView.videoPlayer play];
    }
    [self refreshAllVisuals];
}

- (NSArray<NSString *> *)gradientPresetNames {
    return @[
        @"Obsidian Midnight",
        @"Cyberpunk Neon",
        @"Aurora Cyan",
        @"Crimson Eclipse",
        @"Emerald Void",
        @"Royal Amethyst"
    ];
}

- (NSArray<UIColor *> *)colorsForGradientIndex:(NSInteger)idx {
    switch (idx) {
        case 1: return @[[UIColor colorWithRed:0.15 green:0.02 blue:0.22 alpha:1], [UIColor colorWithRed:0.04 green:0.12 blue:0.28 alpha:1], [UIColor colorWithRed:0.30 green:0.02 blue:0.18 alpha:1]];
        case 2: return @[[UIColor colorWithRed:0.02 green:0.12 blue:0.18 alpha:1], [UIColor colorWithRed:0.03 green:0.24 blue:0.24 alpha:1], [UIColor colorWithRed:0.05 green:0.06 blue:0.14 alpha:1]];
        case 3: return @[[UIColor colorWithRed:0.22 green:0.02 blue:0.05 alpha:1], [UIColor colorWithRed:0.08 green:0.02 blue:0.04 alpha:1], [UIColor colorWithRed:0.02 green:0.02 blue:0.03 alpha:1]];
        case 4: return @[[UIColor colorWithRed:0.02 green:0.18 blue:0.10 alpha:1], [UIColor colorWithRed:0.02 green:0.08 blue:0.06 alpha:1], [UIColor colorWithRed:0.01 green:0.03 blue:0.04 alpha:1]];
        case 5: return @[[UIColor colorWithRed:0.14 green:0.05 blue:0.26 alpha:1], [UIColor colorWithRed:0.05 green:0.03 blue:0.12 alpha:1], [UIColor colorWithRed:0.02 green:0.02 blue:0.05 alpha:1]];
        default: return @[[UIColor colorWithRed:0.05 green:0.07 blue:0.11 alpha:1], [UIColor colorWithRed:0.08 green:0.04 blue:0.12 alpha:1], [UIColor colorWithRed:0.02 green:0.03 blue:0.05 alpha:1]];
    }
}

- (void)ensureAttachedToWindow:(UIWindow *)win {
    if (!win) return;
    if (!self.bgView) {
        self.bgView = [[WAProBackgroundView alloc] initWithFrame:win.bounds];
    }
    if (self.bgView.superview != win) {
        self.bgView.frame = win.bounds;
        [win insertSubview:self.bgView atIndex:0];
    }
    if (!self.rgbOverlay) {
        self.rgbOverlay = [[WAProRGBOverlayView alloc] initWithFrame:win.bounds];
    }
    if (self.rgbOverlay.superview != win) {
        self.rgbOverlay.frame = win.bounds;
        [win addSubview:self.rgbOverlay];
    }
    [win bringSubviewToFront:self.rgbOverlay];
}

- (void)refreshAllVisuals {
    dispatch_async(dispatch_get_main_queue(), ^{
        WAProConfig *cfg = [WAProConfig shared];
        UIWindow *win = [WAProConfig keyWindow];
        if (!win) return;

        [self ensureAttachedToWindow:win];

        // Forced Dark Mode across all windows
        UIUserInterfaceStyle targetStyle = [cfg boolForKey:kWAForcedDarkMode] ? UIUserInterfaceStyleDark : UIUserInterfaceStyleUnspecified;
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if ([scene isKindOfClass:[UIWindowScene class]]) {
                for (UIWindow *w in ((UIWindowScene *)scene).windows) {
                    w.overrideUserInterfaceStyle = targetStyle;
                    w.tintColor = [cfg accentColor];
                }
            }
        }

        // RGB Screen Border
        self.rgbOverlay.hidden = ![cfg boolForKey:kWARGBBorderScreen];

        // Adjust background effects
        self.bgView.blurView.alpha = [cfg floatForKey:kWABGBlurAmount];
        self.bgView.vignetteLayer.opacity = [cfg floatForKey:kWABGVignetteAmount];
        self.bgView.darkenView.alpha = [cfg floatForKey:kWABGDarkenAmount];

        if (self.bgView.videoPlayer) {
            self.bgView.videoPlayer.muted = ![cfg boolForKey:kWABGVideoSound];
        }

        // Screen filter tint
        NSInteger filterIdx = [cfg integerForKey:kWABGScreenFilter];
        switch (filterIdx) {
            case 1: self.bgView.filterView.backgroundColor = [UIColor colorWithRed:1.0 green:0.55 blue:0.1 alpha:0.14]; break; // Cálido
            case 2: self.bgView.filterView.backgroundColor = [UIColor colorWithRed:0.1 green:0.55 blue:1.0 alpha:0.14]; break; // Frío
            case 3: self.bgView.filterView.backgroundColor = [UIColor colorWithRed:0.1 green:0.9 blue:0.35 alpha:0.14]; break; // Verde
            case 4: self.bgView.filterView.backgroundColor = [UIColor colorWithRed:1.0 green:0.1 blue:0.6 alpha:0.14]; break;  // Neón Rosa
            case 5: self.bgView.filterView.backgroundColor = [UIColor colorWithRed:0.45 green:0.25 blue:0.8 alpha:0.16]; break; // Cine Violeta
            default: self.bgView.filterView.backgroundColor = [UIColor clearColor]; break;
        }

        // Make root view slightly clear when background is active
        BOOL hasBG = ![[cfg stringForKey:kWABGType] isEqualToString:@"none"];
        self.bgView.hidden = !hasBG;
        if (hasBG && [cfg boolForKey:kWALiquidGlass]) {
            win.backgroundColor = [UIColor clearColor];
            if (win.rootViewController.view) {
                win.rootViewController.view.backgroundColor = [UIColor clearColor];
            }
        }
    });
}

- (UIImage *)animatedGIFWithData:(NSData *)data {
    if (!data) return nil;
    CGImageSourceRef source = CGImageSourceCreateWithData((__bridge CFDataRef)data, NULL);
    if (!source) return nil;
    size_t count = CGImageSourceGetCount(source);
    NSMutableArray<UIImage *> *images = [NSMutableArray array];
    NSTimeInterval duration = 0;
    for (size_t i = 0; i < count; i++) {
        CGImageRef imgRef = CGImageSourceCreateImageAtIndex(source, i, NULL);
        if (!imgRef) continue;
        NSTimeInterval frameDuration = 0.08;
        CFDictionaryRef props = CGImageSourceCopyPropertiesAtIndex(source, i, NULL);
        if (props) {
            NSDictionary *gifDict = ((__bridge NSDictionary *)props)[(NSString *)kCGImagePropertyGIFDictionary];
            NSNumber *delay = gifDict[(NSString *)kCGImagePropertyGIFUnclampedDelayTime] ?: gifDict[(NSString *)kCGImagePropertyGIFDelayTime];
            if (delay && delay.doubleValue > 0.01) frameDuration = delay.doubleValue;
            CFRelease(props);
        }
        duration += frameDuration;
        [images addObject:[UIImage imageWithCGImage:imgRef]];
        CGImageRelease(imgRef);
    }
    CFRelease(source);
    if (images.count == 0) return nil;
    return [UIImage animatedImageWithImages:images duration:(duration > 0 ? duration : 1.0)];
}

- (void)extractAutoThemeFromImage:(UIImage *)image {
    if (!image || ![[WAProConfig shared] boolForKey:kWABGAutoTheme]) return;
    CIImage *ci = [[CIImage alloc] initWithImage:image];
    if (!ci) return;
    CIVector *extent = [CIVector vectorWithX:ci.extent.origin.x Y:ci.extent.origin.y Z:ci.extent.size.width W:ci.extent.size.height];
    CIFilter *filter = [CIFilter filterWithName:@"CIAreaAverage" withInputParameters:@{kCIInputImageKey: ci, kCIInputExtentKey: extent}];
    CIImage *output = filter.outputImage;
    if (!output) return;

    uint8_t bitmap[4] = {0};
    CIContext *ctx = [CIContext contextWithOptions:@{kCIContextWorkingColorSpace: [NSNull null]}];
    [ctx render:output toBitmap:bitmap rowBytes:4 bounds:CGRectMake(0, 0, 1, 1) format:kCIFormatRGBA8 colorSpace:nil];

    CGFloat r = bitmap[0] / 255.0;
    CGFloat g = bitmap[1] / 255.0;
    CGFloat b = bitmap[2] / 255.0;
    // Boost vibrancy so accent stays legible in dark mode
    CGFloat maxC = MAX(r, MAX(g, b));
    if (maxC < 0.45) {
        CGFloat boost = 0.65 / MAX(maxC, 0.1);
        r = MIN(1.0, r * boost);
        g = MIN(1.0, g * boost);
        b = MIN(1.0, b * boost);
    }
    UIColor *accent = [UIColor colorWithRed:r green:g blue:b alpha:1.0];
    NSString *hex = [[WAProConfig shared] hexFromColor:accent];
    [[NSUserDefaults standardUserDefaults] setObject:hex forKey:kWAAccentColorHex];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)reloadBackground {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *win = [WAProConfig keyWindow];
        if (!win) return;
        [self ensureAttachedToWindow:win];

        WAProConfig *cfg = [WAProConfig shared];
        NSString *type = [cfg stringForKey:kWABGType];
        NSString *fileName = [cfg stringForKey:kWABGFilePath];
        NSString *fullPath = [[cfg mediaDirectoryPath] stringByAppendingPathComponent:fileName];

        [self.bgView stopVideo];
        self.bgView.imageView.image = nil;
        self.bgView.gradientLayer.hidden = YES;

        if ([type isEqualToString:@"none"]) {
            self.bgView.hidden = YES;
            self.lastPreviewImage = nil;
            return;
        }

        self.bgView.hidden = NO;

        if ([type isEqualToString:@"gradient"]) {
            self.bgView.gradientLayer.hidden = NO;
            NSArray<UIColor *> *cols = [self colorsForGradientIndex:[cfg integerForKey:kWABGGradientIndex]];
            NSMutableArray *cgCols = [NSMutableArray array];
            for (UIColor *c in cols) [cgCols addObject:(id)c.CGColor];
            self.bgView.gradientLayer.colors = cgCols;
            self.lastPreviewImage = nil;
        } else if ([type isEqualToString:@"photo"] && fileName.length > 0 && [[NSFileManager defaultManager] fileExistsAtPath:fullPath]) {
            UIImage *img = [UIImage imageWithContentsOfFile:fullPath];
            self.bgView.imageView.image = img;
            self.lastPreviewImage = img;
            [self extractAutoThemeFromImage:img];
        } else if ([type isEqualToString:@"gif"] && fileName.length > 0 && [[NSFileManager defaultManager] fileExistsAtPath:fullPath]) {
            NSData *data = [NSData dataWithContentsOfFile:fullPath];
            UIImage *gif = [self animatedGIFWithData:data];
            self.bgView.imageView.image = gif;
            self.lastPreviewImage = gif.images.firstObject ?: gif;
            [self extractAutoThemeFromImage:self.lastPreviewImage];
        } else if ([type isEqualToString:@"video"] && fileName.length > 0 && [[NSFileManager defaultManager] fileExistsAtPath:fullPath]) {
            NSURL *url = [NSURL fileURLWithPath:fullPath];
            [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryAmbient
                                             withOptions:AVAudioSessionCategoryOptionMixWithOthers
                                                   error:nil];
            AVPlayerItem *item = [AVPlayerItem playerItemWithURL:url];
            AVQueuePlayer *player = [AVQueuePlayer queuePlayerWithItems:@[item]];
            player.muted = ![cfg boolForKey:kWABGVideoSound];
            player.actionAtItemEnd = AVPlayerActionAtItemEndNone;

            self.bgView.videoLooper = [AVPlayerLooper playerLooperWithPlayer:player templateItem:item];
            self.bgView.videoPlayer = player;
            self.bgView.videoLayer = [AVPlayerLayer playerLayerWithPlayer:player];
            self.bgView.videoLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
            self.bgView.videoLayer.frame = self.bgView.bounds;
            [self.bgView.layer insertSublayer:self.bgView.videoLayer atIndex:1];
            [player play];

            // Thumbnail for preview & auto-theme
            AVAssetImageGenerator *gen = [AVAssetImageGenerator assetImageGeneratorWithAsset:item.asset];
            gen.appliesPreferredTrackTransform = YES;
            CGImageRef cgImg = [gen copyCGImageAtTime:CMTimeMake(1, 2) actualTime:NULL error:nil];
            if (cgImg) {
                UIImage *thumb = [UIImage imageWithCGImage:cgImg];
                CGImageRelease(cgImg);
                self.lastPreviewImage = thumb;
                [self extractAutoThemeFromImage:thumb];
            }
        }

        [self refreshAllVisuals];
    });
}

- (UIImage *)currentBackgroundPreviewImage {
    return self.lastPreviewImage;
}

@end
