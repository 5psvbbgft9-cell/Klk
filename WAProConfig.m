#import "WAProConfig.h"

NSNotificationName const kWAProConfigDidChangeNotification     = @"WAProConfigDidChangeNotification";
NSNotificationName const kWAProBackgroundDidChangeNotification = @"WAProBackgroundDidChangeNotification";

NSString *const kWAForcedDarkMode       = @"wapro_forced_dark";
NSString *const kWALiquidGlass          = @"wapro_liquid_glass";
NSString *const kWASelectedTheme        = @"wapro_selected_theme";

NSString *const kWABGType               = @"wapro_bg_type";
NSString *const kWABGFilePath           = @"wapro_bg_filepath";
NSString *const kWABGGradientIndex      = @"wapro_bg_gradient_idx";
NSString *const kWABGAutoTheme          = @"wapro_bg_auto_theme";
NSString *const kWABGAutoContrast       = @"wapro_bg_auto_contrast";
NSString *const kWABGBlurAmount         = @"wapro_bg_blur";
NSString *const kWABGVignetteAmount     = @"wapro_bg_vignette";
NSString *const kWABGDarkenAmount       = @"wapro_bg_darken";
NSString *const kWABGVideoSound         = @"wapro_bg_video_sound";
NSString *const kWABGScreenFilter       = @"wapro_bg_screen_filter";

NSString *const kWAMsgBubbleColorHex    = @"wapro_msg_bubble_hex";
NSString *const kWAMsgTextColorHex      = @"wapro_msg_text_hex";
NSString *const kWAMsgTimeColorHex      = @"wapro_msg_time_hex";
NSString *const kWAMsgShowCustomTicks   = @"wapro_msg_custom_ticks";
NSString *const kWAOpacityMessages      = @"wapro_opacity_msgs";
NSString *const kWAOpacityBars          = @"wapro_opacity_bars";
NSString *const kWARGBBorderScreen      = @"wapro_rgb_screen";
NSString *const kWARGBBorderFloating    = @"wapro_rgb_floating";
NSString *const kWARGBBorderBubbles     = @"wapro_rgb_bubbles";
NSString *const kWABarColorHex          = @"wapro_bar_color_hex";
NSString *const kWADarkKeyboard         = @"wapro_dark_keyboard";
NSString *const kWAAccentColorHex       = @"wapro_accent_hex";
NSString *const kWAFontStyleIndex       = @"wapro_font_style";
NSString *const kWACustomProfileName    = @"wapro_custom_profile_name";
NSString *const kWATranslateEnabled     = @"wapro_translate_enabled";
NSString *const kWATranslateTargetLang  = @"wapro_translate_lang";

NSString *const kWATextBoomCount        = @"wapro_textboom_count";
NSString *const kWATextBoomDelayMs      = @"wapro_textboom_delay_ms";

// Patches
NSString *const kPatchTextBoom               = @"patch_text_boom";
NSString *const kPatchQuotedWaking           = @"patch_quoted_waking";
NSString *const kPatchCreationGrupoOff       = @"patch_creation_grupo_off";
NSString *const kPatchGrupoSuspendVisual     = @"patch_grupo_suspend_visual";
NSString *const kPatchAnticrashEstado        = @"patch_anticrash_estado";
NSString *const kPatchAntiMensajesGhost      = @"patch_anti_mensajes_ghost";
NSString *const kPatchInmuneV1TrabaBot       = @"patch_inmune_v1";
NSString *const kPatchAntiVersion1           = @"patch_anti_version_1";
NSString *const kPatchAntiVersion2           = @"patch_anti_version_2";
NSString *const kPatchMensajesFantasma       = @"patch_mensajes_fantasma";
NSString *const kPatchImmuneDocument         = @"patch_immune_document";
NSString *const kPatch77SuspiciousLink       = @"patch_77_suspicious_link";
NSString *const kPatchScreenshotFoto1Vez     = @"patch_screenshot_1vez";
NSString *const kPatchImmuneVideoCrash       = @"patch_immune_video_crash";
NSString *const kPatchAntiReported           = @"patch_anti_reported";
NSString *const kPatchEliminarTdsMensajes    = @"patch_eliminar_tds_mensajes";
NSString *const kPatchImuneByteCartND        = @"patch_imune_byte_cart";
NSString *const kPatchImuneAQuoted           = @"patch_imune_a_quoted";
NSString *const kPatchPrintarVisuUnica       = @"patch_printar_visu_unica";
NSString *const kPatchImuneCatalogoV2        = @"patch_imune_catalogo_v2";
NSString *const kPatchContactosInmune        = @"patch_contactos_inmune";
NSString *const kPatchMapeamentoJornalSignal = @"patch_mapeamento_signal";
NSString *const kPatchMetodoLupinha          = @"patch_metodo_lupinha";
NSString *const kPatchMarcaGeralBeta         = @"patch_marca_geral_beta";
NSString *const kPatchVerificacionVisual     = @"patch_verificacion_visual";
NSString *const kPatchRajadaFast             = @"patch_rajada_fast";
NSString *const kPatchFakeChats              = @"patch_fake_chats";
NSString *const kPatchClonarGP               = @"patch_clonar_gp";
NSString *const kPatchProbarEnBussine        = @"patch_probar_bussine";
NSString *const kPatchRajadaMinus05s         = @"patch_rajada_minus_05s";
NSString *const kPatchAdminVisual            = @"patch_admin_visual";
NSString *const kPatch120FPS                 = @"patch_120fps";

@implementation WAProPatchItem
+ (instancetype)itemWithKey:(NSString *)key title:(NSString *)title subtitle:(NSString *)subtitle {
    WAProPatchItem *item = [[WAProPatchItem alloc] init];
    item.key = key;
    item.title = title;
    item.subtitle = subtitle;
    return item;
}
@end

@implementation WAProConfig

+ (instancetype)shared {
    static WAProConfig *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[WAProConfig alloc] init];
        [instance registerDefaults];
    });
    return instance;
}

- (void)registerDefaults {
    NSDictionary *defaults = @{
        kWAForcedDarkMode: @(YES),
        kWALiquidGlass: @(YES),
        kWASelectedTheme: @"Liquid Obsidian",
        kWABGType: @"gradient",
        kWABGFilePath: @"",
        kWABGGradientIndex: @(0),
        kWABGAutoTheme: @(YES),
        kWABGAutoContrast: @(YES),
        kWABGBlurAmount: @(0.12f),
        kWABGVignetteAmount: @(0.35f),
        kWABGDarkenAmount: @(0.30f),
        kWABGVideoSound: @(NO),
        kWABGScreenFilter: @(0),
        kWAMsgBubbleColorHex: @"#1F2C34",
        kWAMsgTextColorHex: @"#FFFFFF",
        kWAMsgTimeColorHex: @"#A0B2BC",
        kWAMsgShowCustomTicks: @(NO),
        kWAOpacityMessages: @(0.88f),
        kWAOpacityBars: @(0.35f),
        kWARGBBorderScreen: @(NO),
        kWARGBBorderFloating: @(YES),
        kWARGBBorderBubbles: @(NO),
        kWABarColorHex: @"#0B141A",
        kWADarkKeyboard: @(YES),
        kWAAccentColorHex: @"#25D366",
        kWAFontStyleIndex: @(0),
        kWACustomProfileName: @"",
        kWATranslateEnabled: @(YES),
        kWATranslateTargetLang: @"es",
        kWATextBoomCount: @(6),
        kWATextBoomDelayMs: @(90),
        kPatchAntiVersion1: @(YES),
        kPatchAntiVersion2: @(YES),
        kPatch120FPS: @(YES),
        kPatchScreenshotFoto1Vez: @(YES),
        kPatchPrintarVisuUnica: @(YES)
    };
    [[NSUserDefaults standardUserDefaults] registerDefaults:defaults];
    [[NSFileManager defaultManager] createDirectoryAtPath:[self mediaDirectoryPath]
                              withIntermediateDirectories:YES
                                               attributes:nil
                                                    error:nil];
}

- (void)resetAll {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    for (NSString *key in ud.dictionaryRepresentation.allKeys) {
        if ([key hasPrefix:@"wapro_"] || [key hasPrefix:@"patch_"]) {
            [ud removeObjectForKey:key];
        }
    }
    [ud synchronize];
    [self registerDefaults];
    [[NSNotificationCenter defaultCenter] postNotificationName:kWAProConfigDidChangeNotification object:nil];
    [[NSNotificationCenter defaultCenter] postNotificationName:kWAProBackgroundDidChangeNotification object:nil];
}

- (BOOL)boolForKey:(NSString *)key {
    return [[NSUserDefaults standardUserDefaults] boolForKey:key];
}

- (void)setBool:(BOOL)value forKey:(NSString *)key {
    [[NSUserDefaults standardUserDefaults] setBool:value forKey:key];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:kWAProConfigDidChangeNotification object:key];
    if ([key hasPrefix:@"wapro_bg_"]) {
        [[NSNotificationCenter defaultCenter] postNotificationName:kWAProBackgroundDidChangeNotification object:key];
    }
}

- (float)floatForKey:(NSString *)key {
    return [[NSUserDefaults standardUserDefaults] floatForKey:key];
}

- (void)setFloat:(float)value forKey:(NSString *)key {
    [[NSUserDefaults standardUserDefaults] setFloat:value forKey:key];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:kWAProConfigDidChangeNotification object:key];
    if ([key hasPrefix:@"wapro_bg_"]) {
        [[NSNotificationCenter defaultCenter] postNotificationName:kWAProBackgroundDidChangeNotification object:key];
    }
}

- (NSInteger)integerForKey:(NSString *)key {
    return [[NSUserDefaults standardUserDefaults] integerForKey:key];
}

- (void)setInteger:(NSInteger)value forKey:(NSString *)key {
    [[NSUserDefaults standardUserDefaults] setInteger:value forKey:key];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:kWAProConfigDidChangeNotification object:key];
    if ([key hasPrefix:@"wapro_bg_"]) {
        [[NSNotificationCenter defaultCenter] postNotificationName:kWAProBackgroundDidChangeNotification object:key];
    }
}

- (NSString *)stringForKey:(NSString *)key {
    NSString *val = [[NSUserDefaults standardUserDefaults] stringForKey:key];
    return val ?: @"";
}

- (void)setString:(NSString *)value forKey:(NSString *)key {
    [[NSUserDefaults standardUserDefaults] setObject:(value ?: @"") forKey:key];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:kWAProConfigDidChangeNotification object:key];
    if ([key hasPrefix:@"wapro_bg_"]) {
        [[NSNotificationCenter defaultCenter] postNotificationName:kWAProBackgroundDidChangeNotification object:key];
    }
}

- (UIColor *)colorFromHex:(NSString *)hex fallback:(UIColor *)fallback {
    if (!hex || hex.length < 6) return fallback;
    NSString *clean = [[hex stringByReplacingOccurrencesOfString:@"#" withString:@""] uppercaseString];
    unsigned int rgbValue = 0;
    NSScanner *scanner = [NSScanner scannerWithString:clean];
    if (![scanner scanHexInt:&rgbValue]) return fallback;
    return [UIColor colorWithRed:((rgbValue & 0xFF0000) >> 16) / 255.0
                           green:((rgbValue & 0x00FF00) >> 8) / 255.0
                            blue:(rgbValue & 0x0000FF) / 255.0
                           alpha:1.0];
}

- (NSString *)hexFromColor:(UIColor *)color {
    CGFloat r = 0, g = 0, b = 0, a = 0;
    [color getRed:&r green:&g blue:&b alpha:&a];
    return [NSString stringWithFormat:@"#%02X%02X%02X", (int)(r * 255), (int)(g * 255), (int)(b * 255)];
}

- (UIColor *)accentColor {
    return [self colorFromHex:[self stringForKey:kWAAccentColorHex] fallback:[UIColor systemGreenColor]];
}

- (NSString *)mediaDirectoryPath {
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    return [docs stringByAppendingPathComponent:@"WAProMedia"];
}

- (NSArray<NSString *> *)savedMediaFiles {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSArray<NSString *> *contents = [fm contentsOfDirectoryAtPath:[self mediaDirectoryPath] error:nil];
    if (!contents) return @[];
    return [contents sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
}

- (void)applyThemePreset:(NSString *)themeName {
    [self setString:themeName forKey:kWASelectedTheme];
    if ([themeName isEqualToString:@"Liquid Obsidian"]) {
        [self setBool:YES forKey:kWAForcedDarkMode];
        [self setBool:YES forKey:kWALiquidGlass];
        [self setString:@"gradient" forKey:kWABGType];
        [self setInteger:0 forKey:kWABGGradientIndex];
        [self setString:@"#25D366" forKey:kWAAccentColorHex];
        [self setBool:NO forKey:kWARGBBorderScreen];
    } else if ([themeName isEqualToString:@"Cyberpunk RGB"]) {
        [self setBool:YES forKey:kWAForcedDarkMode];
        [self setBool:YES forKey:kWALiquidGlass];
        [self setString:@"gradient" forKey:kWABGType];
        [self setInteger:1 forKey:kWABGGradientIndex];
        [self setString:@"#FF2A85" forKey:kWAAccentColorHex];
        [self setBool:YES forKey:kWARGBBorderScreen];
        [self setBool:YES forKey:kWARGBBorderFloating];
    } else if ([themeName isEqualToString:@"Aurora Glass"]) {
        [self setBool:YES forKey:kWAForcedDarkMode];
        [self setBool:YES forKey:kWALiquidGlass];
        [self setString:@"gradient" forKey:kWABGType];
        [self setInteger:2 forKey:kWABGGradientIndex];
        [self setString:@"#00E5FF" forKey:kWAAccentColorHex];
        [self setBool:NO forKey:kWARGBBorderScreen];
    } else if ([themeName isEqualToString:@"Crimson Dark"]) {
        [self setBool:YES forKey:kWAForcedDarkMode];
        [self setBool:YES forKey:kWALiquidGlass];
        [self setString:@"gradient" forKey:kWABGType];
        [self setInteger:3 forKey:kWABGGradientIndex];
        [self setString:@"#FF3B30" forKey:kWAAccentColorHex];
        [self setBool:NO forKey:kWARGBBorderScreen];
    } else if ([themeName isEqualToString:@"Pure OLED"]) {
        [self setBool:YES forKey:kWAForcedDarkMode];
        [self setBool:NO forKey:kWALiquidGlass];
        [self setString:@"none" forKey:kWABGType];
        [self setString:@"#30D158" forKey:kWAAccentColorHex];
        [self setBool:NO forKey:kWARGBBorderScreen];
    }
    [[NSNotificationCenter defaultCenter] postNotificationName:kWAProBackgroundDidChangeNotification object:nil];
}

- (NSArray<WAProPatchItem *> *)allPatches {
    return @[
        [WAProPatchItem itemWithKey:kPatchTextBoom               title:@"• TEXT BOOM"                 subtitle:@"Envía el mensaje repetido en ráfaga automática"],
        [WAProPatchItem itemWithKey:kPatchQuotedWaking           title:@"• QUOTED WAKING"             subtitle:@"Protección y reactivación de mensajes citados"],
        [WAProPatchItem itemWithKey:kPatchCreationGrupoOff       title:@"• CREATION GRUPO OFF"        subtitle:@"Bloquea acciones de creación de grupo"],
        [WAProPatchItem itemWithKey:kPatchGrupoSuspendVisual     title:@"• GRUPO SUSPEND (VISUAL)"    subtitle:@"Muestra aviso visual de grupo suspendido"],
        [WAProPatchItem itemWithKey:kPatchAnticrashEstado        title:@"• ANTICRASH ESTADO"          subtitle:@"Filtra textos/cargas maliciosas en Estados"],
        [WAProPatchItem itemWithKey:kPatchAntiMensajesGhost      title:@"• ANTI-MENSAJES (GHOST)"     subtitle:@"Impide borrado local de mensajes revocados"],
        [WAProPatchItem itemWithKey:kPatchInmuneV1TrabaBot       title:@"• INMUNE V1 (TRABA BOT)"     subtitle:@"Sanitiza trabas Unicode/RTL y textos gigantes"],
        [WAProPatchItem itemWithKey:kPatchAntiVersion1           title:@"• ANTI-VERSION 1 (ACTIVAR)"  subtitle:@"Protección de versión de cliente (capa 1)"],
        [WAProPatchItem itemWithKey:kPatchAntiVersion2           title:@"• ANTI-VERSION 2 (ACTIVAR)"  subtitle:@"Protección de versión de cliente (capa 2)"],
        [WAProPatchItem itemWithKey:kPatchMensajesFantasma       title:@"• MENSAJES FANTASMA"         subtitle:@"Inyecta mensaje local entrante sin enviar"],
        [WAProPatchItem itemWithKey:kPatchImmuneDocument         title:@"• IMMUNE DOCUMENT"           subtitle:@"Sanitiza nombres y payloads en documentos"],
        [WAProPatchItem itemWithKey:kPatch77SuspiciousLink       title:@"• 77 SUPICIOUS LINK"         subtitle:@"Neutraliza enlaces sospechosos y bombas URL"],
        [WAProPatchItem itemWithKey:kPatchScreenshotFoto1Vez     title:@"• SCREENSHOT FOTO (1VEZ)"    subtitle:@"Permite captura en fotos de visualización única"],
        [WAProPatchItem itemWithKey:kPatchImmuneVideoCrash       title:@"• IMMUNE VIDEO CRASH"        subtitle:@"Protege reproductor AVFoundation contra crash"],
        [WAProPatchItem itemWithKey:kPatchAntiReported           title:@"• ANTI-REPORTED"             subtitle:@"Bloquea telemetría/reporte en runtime Obj-C"],
        [WAProPatchItem itemWithKey:kPatchEliminarTdsMensajes    title:@"• ELIMINAR TDS MENSAJES"     subtitle:@"Desbloquea opción extendida de borrado local"],
        [WAProPatchItem itemWithKey:kPatchImuneByteCartND        title:@"• IMUNE BYTE + CART N&D"     subtitle:@"Recorta payloads UTF-8 extremos antes de CoreText"],
        [WAProPatchItem itemWithKey:kPatchImuneAQuoted           title:@"• IMUNE A QUOTED"            subtitle:@"Protege burbujas citadas contra trabas"],
        [WAProPatchItem itemWithKey:kPatchPrintarVisuUnica       title:@"• PRINTAR VISU UNICA"        subtitle:@"Desactiva pantalla negra en captura/grabación"],
        [WAProPatchItem itemWithKey:kPatchImuneCatalogoV2        title:@"• IMUNE CATALOGO V2"         subtitle:@"Filtra cargas pesadas en catálogos Business"],
        [WAProPatchItem itemWithKey:kPatchContactosInmune        title:@"• CONTACTOS INMUNE"          subtitle:@"Sanitiza vCards y nombres con caracteres ocultos"],
        [WAProPatchItem itemWithKey:kPatchMapeamentoJornalSignal title:@"• (mapeamento jornal signal)" subtitle:@"Monitor de eventos Signal en Perfil > Inspector"],
        [WAProPatchItem itemWithKey:kPatchMetodoLupinha          title:@"• MÉTODO LUPINHA"            subtitle:@"Filtro rápido flotante sobre textos visibles"],
        [WAProPatchItem itemWithKey:kPatchMarcaGeralBeta         title:@"• marca geral (beta)"        subtitle:@"Asistente de mención múltiple en grupos"],
        [WAProPatchItem itemWithKey:kPatchVerificacionVisual     title:@"• VERIFICACION (VISUAL)"     subtitle:@"Añade insignia verificada visual en encabezados"],
        [WAProPatchItem itemWithKey:kPatchRajadaFast             title:@"• RAJADA FAST"               subtitle:@"Acelera cadencia de envío y animaciones de chat"],
        [WAProPatchItem itemWithKey:kPatchFakeChats              title:@"• FAKE CHATS"                subtitle:@"Mantén pulsado cualquier texto para editarlo"],
        [WAProPatchItem itemWithKey:kPatchClonarGP               title:@"• CLONAR GP (WARNING)"       subtitle:@"Copia título y metadatos visibles del grupo"],
        [WAProPatchItem itemWithKey:kPatchProbarEnBussine        title:@"• PROBAR EN BUSSINE"         subtitle:@"Compatibilidad extendida para WhatsApp Business"],
        [WAProPatchItem itemWithKey:kPatchRajadaMinus05s         title:@"• RAJADA -0.5S"              subtitle:@"Reduce retardo entre disparos de Text Boom"],
        [WAProPatchItem itemWithKey:kPatchAdminVisual            title:@"• Admin ( visual )"          subtitle:@"Muestra insignia visual de Admin en grupos"],
        [WAProPatchItem itemWithKey:kPatch120FPS                 title:@"• 120FPS (DESBLOQUEADO)"     subtitle:@"Fuerza ProMotion 120Hz en CADisplayLink"]
    ];
}

- (NSInteger)activePatchesCount {
    NSInteger count = 0;
    for (WAProPatchItem *item in [self allPatches]) {
        if ([self boolForKey:item.key]) count++;
    }
    return count;
}

+ (UIWindow *)keyWindow {
    UIWindow *found = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (scene.activationState == UISceneActivationStateForegroundActive &&
            [scene isKindOfClass:[UIWindowScene class]]) {
            UIWindowScene *ws = (UIWindowScene *)scene;
            for (UIWindow *w in ws.windows) {
                if (w.isKeyWindow) { found = w; break; }
            }
            if (!found) found = ws.windows.firstObject;
        }
        if (found) break;
    }
    return found;
}

+ (UIViewController *)topViewController {
    UIViewController *vc = [self keyWindow].rootViewController;
    while (vc) {
        if (vc.presentedViewController) {
            vc = vc.presentedViewController;
        } else if ([vc isKindOfClass:[UINavigationController class]]) {
            vc = ((UINavigationController *)vc).visibleViewController;
        } else if ([vc isKindOfClass:[UITabBarController class]]) {
            vc = ((UITabBarController *)vc).selectedViewController;
        } else {
            break;
        }
    }
    return vc;
}

+ (void)showToast:(NSString *)message {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *win = [self keyWindow];
        if (!win) return;
        UILabel *toast = [[UILabel alloc] init];
        toast.text = message;
        toast.textColor = [UIColor whiteColor];
        toast.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
        toast.textAlignment = NSTextAlignmentCenter;
        toast.numberOfLines = 0;
        toast.backgroundColor = [UIColor colorWithWhite:0.08 alpha:0.88];
        toast.layer.cornerRadius = 14;
        toast.layer.masksToBounds = YES;
        toast.layer.borderWidth = 1.0;
        toast.layer.borderColor = [[WAProConfig shared] accentColor].CGColor;
        CGFloat maxW = win.bounds.size.width - 48;
        CGSize sz = [toast sizeThatFits:CGSizeMake(maxW - 24, 120)];
        CGFloat w = MIN(maxW, sz.width + 28);
        CGFloat h = MAX(36, sz.height + 16);
        toast.frame = CGRectMake((win.bounds.size.width - w) / 2.0, win.safeAreaInsets.top + 16, w, h);
        toast.alpha = 0;
        [win addSubview:toast];
        [UIView animateWithDuration:0.22 animations:^{
            toast.alpha = 1.0;
        } completion:^(BOOL finished) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [UIView animateWithDuration:0.25 animations:^{
                    toast.alpha = 0;
                } completion:^(BOOL done) {
                    [toast removeFromSuperview];
                }];
            });
        }];
    });
}

@end
