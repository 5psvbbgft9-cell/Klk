#import <UIKit/UIKit.h>

extern NSNotificationName const kWAProConfigDidChangeNotification;
extern NSNotificationName const kWAProBackgroundDidChangeNotification;

// --- Configuraciones Keys ---
extern NSString *const kWAForcedDarkMode;
extern NSString *const kWALiquidGlass;
extern NSString *const kWASelectedTheme;

// Fondo
extern NSString *const kWABGType;             // @"none", @"photo", @"video", @"gif", @"gradient"
extern NSString *const kWABGFilePath;         // filename inside Documents/WAProMedia/
extern NSString *const kWABGGradientIndex;    // integer index
extern NSString *const kWABGAutoTheme;        // bool
extern NSString *const kWABGAutoContrast;     // bool
extern NSString *const kWABGBlurAmount;       // float 0..1
extern NSString *const kWABGVignetteAmount;   // float 0..1
extern NSString *const kWABGDarkenAmount;     // float 0..1
extern NSString *const kWABGVideoSound;       // bool
extern NSString *const kWABGScreenFilter;     // integer 0..5

// Personalizar extras
extern NSString *const kWAMsgBubbleColorHex;
extern NSString *const kWAMsgTextColorHex;
extern NSString *const kWAMsgTimeColorHex;
extern NSString *const kWAMsgShowCustomTicks;
extern NSString *const kWAOpacityMessages;    // float 0.1..1.0
extern NSString *const kWAOpacityBars;        // float 0.0..1.0
extern NSString *const kWARGBBorderScreen;    // bool
extern NSString *const kWARGBBorderFloating;  // bool
extern NSString *const kWARGBBorderBubbles;   // bool
extern NSString *const kWABarColorHex;
extern NSString *const kWADarkKeyboard;       // bool
extern NSString *const kWAAccentColorHex;
extern NSString *const kWAFontStyleIndex;     // 0=System, 1=Rounded, 2=Mono, 3=Serif
extern NSString *const kWACustomProfileName;
extern NSString *const kWATranslateEnabled;   // bool
extern NSString *const kWATranslateTargetLang;// @"es", @"en", @"pt", @"vi"

// Text Boom config
extern NSString *const kWATextBoomCount;      // integer 2..30
extern NSString *const kWATextBoomDelayMs;    // integer 50..500

// --- All 32 Patch Keys ---
extern NSString *const kPatchTextBoom;
extern NSString *const kPatchQuotedWaking;
extern NSString *const kPatchCreationGrupoOff;
extern NSString *const kPatchGrupoSuspendVisual;
extern NSString *const kPatchAnticrashEstado;
extern NSString *const kPatchAntiMensajesGhost;
extern NSString *const kPatchInmuneV1TrabaBot;
extern NSString *const kPatchAntiVersion1;
extern NSString *const kPatchAntiVersion2;
extern NSString *const kPatchMensajesFantasma;
extern NSString *const kPatchImmuneDocument;
extern NSString *const kPatch77SuspiciousLink;
extern NSString *const kPatchScreenshotFoto1Vez;
extern NSString *const kPatchImmuneVideoCrash;
extern NSString *const kPatchAntiReported;
extern NSString *const kPatchEliminarTdsMensajes;
extern NSString *const kPatchImuneByteCartND;
extern NSString *const kPatchImuneAQuoted;
extern NSString *const kPatchPrintarVisuUnica;
extern NSString *const kPatchImuneCatalogoV2;
extern NSString *const kPatchContactosInmune;
extern NSString *const kPatchMapeamentoJornalSignal;
extern NSString *const kPatchMetodoLupinha;
extern NSString *const kPatchMarcaGeralBeta;
extern NSString *const kPatchVerificacionVisual;
extern NSString *const kPatchRajadaFast;
extern NSString *const kPatchFakeChats;
extern NSString *const kPatchClonarGP;
extern NSString *const kPatchProbarEnBussine;
extern NSString *const kPatchRajadaMinus05s;
extern NSString *const kPatchAdminVisual;
extern NSString *const kPatch120FPS;

@interface WAProPatchItem : NSObject
@property (nonatomic, copy) NSString *key;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *subtitle;
+ (instancetype)itemWithKey:(NSString *)key title:(NSString *)title subtitle:(NSString *)subtitle;
@end

@interface WAProConfig : NSObject

+ (instancetype)shared;
- (void)registerDefaults;
- (void)resetAll;

- (BOOL)boolForKey:(NSString *)key;
- (void)setBool:(BOOL)value forKey:(NSString *)key;

- (float)floatForKey:(NSString *)key;
- (void)setFloat:(float)value forKey:(NSString *)key;

- (NSInteger)integerForKey:(NSString *)key;
- (void)setInteger:(NSInteger)value forKey:(NSString *)key;

- (NSString *)stringForKey:(NSString *)key;
- (void)setString:(NSString *)value forKey:(NSString *)key;

- (UIColor *)colorFromHex:(NSString *)hex fallback:(UIColor *)fallback;
- (NSString *)hexFromColor:(UIColor *)color;
- (UIColor *)accentColor;

- (NSString *)mediaDirectoryPath;
- (NSArray<NSString *> *)savedMediaFiles;
- (NSArray<WAProPatchItem *> *)allPatches;
- (NSInteger)activePatchesCount;

- (void)applyThemePreset:(NSString *)themeName;

// Runtime helper
+ (UIWindow *)keyWindow;
+ (UIViewController *)topViewController;
+ (void)showToast:(NSString *)message;

@end
