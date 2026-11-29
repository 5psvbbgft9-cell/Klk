#import "WAProPatches.h"
#import "WAProConfig.h"
#import <AVFoundation/AVFoundation.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import <objc/message.h>

static void WAProPatchSwizzle(Class cls, SEL origSel, SEL swizSel) {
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

static BOOL gIsTextBoomReplaying = NO;

// --- CoreText / Traba Sanitizer ---
static NSString *WAProSanitizeText(NSString *input) {
    if (!input || input.length == 0) return input;
    WAProConfig *cfg = [WAProConfig shared];
    BOOL immuneV1   = [cfg boolForKey:kPatchInmuneV1TrabaBot];
    BOOL immuneByte = [cfg boolForKey:kPatchImuneByteCartND];
    BOOL immuneDoc  = [cfg boolForKey:kPatchImmuneDocument];
    BOOL immuneQ    = [cfg boolForKey:kPatchImuneAQuoted];
    BOOL immuneCat  = [cfg boolForKey:kPatchImuneCatalogoV2];
    BOOL immuneCt   = [cfg boolForKey:kPatchContactosInmune];
    BOOL antiStatus = [cfg boolForKey:kPatchAnticrashEstado];
    BOOL suspLink   = [cfg boolForKey:kPatch77SuspiciousLink];

    if (!immuneV1 && !immuneByte && !immuneDoc && !immuneQ && !immuneCat && !immuneCt && !antiStatus && !suspLink) {
        return input;
    }

    NSString *result = input;

    // 1. Suspicious link guard (77 Suspicious Link)
    if (suspLink && ([result containsString:@"http://"] || [result containsString:@"https://"] || [result containsString:@"wa.me/settings"])) {
        if ([result containsString:@"wa.me/settings"] || result.length > 600) {
            result = @"⚠️ [Link sospechoso bloqueado por WAPro 77]";
            return result;
        }
    }

    // 2. Strip zero-width, bidi override bombs & excessive combining marks
    if (immuneV1 || immuneByte || immuneCt || immuneQ || antiStatus || immuneCat || immuneDoc) {
        NSUInteger maxLen = immuneByte ? 1200 : 2500;
        BOOL needsSanitize = (result.length > maxLen);

        if (!needsSanitize) {
            NSUInteger badCount = 0;
            NSUInteger len = result.length;
            for (NSUInteger i = 0; i < len; i++) {
                unichar c = [result characterAtIndex:i];
                if ((c >= 0x200B && c <= 0x200F) ||
                    (c >= 0x202A && c <= 0x202E) ||
                    (c >= 0x2060 && c <= 0x206F) ||
                    (c >= 0x0300 && c <= 0x036F) ||
                    c == 0xFEFF) {
                    badCount++;
                    if (badCount > 12) { needsSanitize = YES; break; }
                }
            }
        }

        if (needsSanitize) {
            NSMutableString *clean = [NSMutableString stringWithCapacity:MIN(result.length, maxLen)];
            NSUInteger combiningRun = 0;
            NSUInteger len = MIN(result.length, maxLen);
            for (NSUInteger i = 0; i < len; i++) {
                unichar c = [result characterAtIndex:i];
                if ((c >= 0x200B && c <= 0x200F) ||
                    (c >= 0x202A && c <= 0x202E) ||
                    (c >= 0x2060 && c <= 0x206F) ||
                    c == 0xFEFF) {
                    continue;
                }
                if (c >= 0x0300 && c <= 0x036F) {
                    combiningRun++;
                    if (combiningRun > 2) continue;
                } else {
                    combiningRun = 0;
                }
                [clean appendFormat:@"%C", c];
            }
            if (result.length > maxLen) {
                [clean appendString:@"… [🛡 Inmune]"];
            }
            result = clean;
        }
    }
    return result;
}

// --- 1. 120 FPS Hook ---
@implementation CADisplayLink (WAProFPS)

- (void)wapro_setPreferredFramesPerSecond:(NSInteger)fps {
    if ([[WAProConfig shared] boolForKey:kPatch120FPS]) {
        if (@available(iOS 15.0, *)) {
            self.preferredFrameRateRange = CAFrameRateRangeMake(80, 120, 120);
        }
        [self wapro_setPreferredFramesPerSecond:120];
        return;
    }
    [self wapro_setPreferredFramesPerSecond:fps];
}

@end

// --- 2. Screenshot / View Once Bypass Hooks ---
@implementation UIScreen (WAProScreenshot)

- (BOOL)wapro_isCaptured {
    WAProConfig *cfg = [WAProConfig shared];
    if ([cfg boolForKey:kPatchScreenshotFoto1Vez] || [cfg boolForKey:kPatchPrintarVisuUnica]) {
        return NO;
    }
    return [self wapro_isCaptured];
}

@end

@implementation NSNotificationCenter (WAProScreenshot)

- (void)wapro_postNotificationName:(NSNotificationName)aName object:(id)anObject userInfo:(NSDictionary *)aUserInfo {
    WAProConfig *cfg = [WAProConfig shared];
    if (([cfg boolForKey:kPatchScreenshotFoto1Vez] || [cfg boolForKey:kPatchPrintarVisuUnica]) &&
        ([aName isEqualToString:UIApplicationUserDidTakeScreenshotNotification] ||
         [aName isEqualToString:UIScreenCapturedDidChangeNotification])) {
        [[WAProPatches shared] appendSignalLog:[NSString stringWithFormat:@"Blocked screenshot notification: %@", aName]];
        return;
    }
    [self wapro_postNotificationName:aName object:anObject userInfo:aUserInfo];
}

@end

@implementation UITextField (WAProViewOnce)

- (void)wapro_setSecureTextEntry:(BOOL)secure {
    WAProConfig *cfg = [WAProConfig shared];
    // WhatsApp protects View-Once media using a hidden non-editable secureTextEntry UITextField container
    if (([cfg boolForKey:kPatchScreenshotFoto1Vez] || [cfg boolForKey:kPatchPrintarVisuUnica]) &&
        secure && !self.isFirstResponder && self.text.length == 0 && self.placeholder.length == 0) {
        [self wapro_setSecureTextEntry:NO];
        return;
    }
    [self wapro_setSecureTextEntry:secure];
}

@end

// --- 3. Anti-Crash, Visual Badges, Fake Chats & Translate Hooks on UILabel ---
static char kWAProFakeLongPressKey;

@implementation UILabel (WAProPatches)

- (void)wapro_setText:(NSString *)text {
    NSString *processed = WAProSanitizeText(text);
    WAProConfig *cfg = [WAProConfig shared];

    // Visual Verification / Admin / Grupo Suspend Badges
    if (processed.length > 0 && processed.length < 48 && self.tag != 99883) {
        NSString *clsName = NSStringFromClass([self.superview class]);
        BOOL looksLikeHeader = ([clsName containsString:@"Header"] || [clsName containsString:@"Title"] || [clsName containsString:@"Nav"]);
        if (looksLikeHeader) {
            if ([cfg boolForKey:kPatchVerificacionVisual] && ![processed containsString:@"✓"]) {
                processed = [processed stringByAppendingString:@" ✓"];
            }
            if ([cfg boolForKey:kPatchAdminVisual] && ![processed containsString:@"Admin"]) {
                processed = [processed stringByAppendingString:@" • Admin"];
            }
            if ([cfg boolForKey:kPatchGrupoSuspendVisual] && ![processed containsString:@"Suspendido"]) {
                processed = [processed stringByAppendingString:@" [Suspendido]"];
            }
        }
    }

    [self wapro_setText:processed];
    [self wapro_attachInteractiveGesturesIfNeeded];
}

- (void)wapro_setAttributedText:(NSAttributedString *)attributedText {
    if (attributedText.string.length > 0) {
        NSString *sanitized = WAProSanitizeText(attributedText.string);
        if (![sanitized isEqualToString:attributedText.string]) {
            NSMutableAttributedString *mut = [[NSMutableAttributedString alloc] initWithString:sanitized];
            [self wapro_setAttributedText:mut];
            return;
        }
    }
    [self wapro_setAttributedText:attributedText];
}

- (void)wapro_attachInteractiveGesturesIfNeeded {
    WAProConfig *cfg = [WAProConfig shared];
    if (![cfg boolForKey:kPatchFakeChats] && ![cfg boolForKey:kWATranslateEnabled]) return;
    if (objc_getAssociatedObject(self, &kWAProFakeLongPressKey)) return;
    if (self.tag == 99883) return;

    self.userInteractionEnabled = YES;
    UILongPressGestureRecognizer *lp = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(wapro_handleLabelLongPress:)];
    lp.minimumPressDuration = 0.65;
    lp.cancelsTouchesInView = NO;
    [self addGestureRecognizer:lp];
    objc_setAssociatedObject(self, &kWAProFakeLongPressKey, lp, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (void)wapro_handleLabelLongPress:(UILongPressGestureRecognizer *)gr {
    if (gr.state != UIGestureRecognizerStateBegan) return;
    WAProConfig *cfg = [WAProConfig shared];
    if (!self.text || self.text.length == 0) return;

    UIViewController *topVC = [WAProConfig topViewController];
    if (!topVC) return;

    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"WAPro Acción Rápida"
                                                                   message:self.text
                                                            preferredStyle:UIAlertControllerStyleActionSheet];
    if ([cfg boolForKey:kWATranslateEnabled]) {
        [sheet addAction:[UIAlertAction actionWithTitle:@"Traducir mensaje" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [[WAProPatches shared] translateText:self.text completion:^(NSString *translated) {
                [WAProConfig showToast:[NSString stringWithFormat:@"🌐 %@", translated]];
            }];
        }]];
    }
    if ([cfg boolForKey:kPatchFakeChats]) {
        [sheet addAction:[UIAlertAction actionWithTitle:@"Editar texto (Fake Chat)" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            UIAlertController *edit = [UIAlertController alertControllerWithTitle:@"Fake Chat"
                                                                          message:@"Edita el texto visible localmente:"
                                                                   preferredStyle:UIAlertControllerStyleAlert];
            [edit addTextFieldWithConfigurationHandler:^(UITextField * _Nonnull tf) {
                tf.text = self.text;
            }];
            [edit addAction:[UIAlertAction actionWithTitle:@"Guardar" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull a) {
                self.text = edit.textFields.firstObject.text;
            }]];
            [edit addAction:[UIAlertAction actionWithTitle:@"Cancelar" style:UIAlertActionStyleCancel handler:nil]];
            [topVC presentViewController:edit animated:YES completion:nil];
        }]];
    }
    if ([cfg boolForKey:kPatchClonarGP]) {
        [sheet addAction:[UIAlertAction actionWithTitle:@"Copiar texto (Clonar GP)" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [UIPasteboard generalPasteboard].string = self.text;
            [WAProConfig showToast:@"📋 Copiado para clonar grupo"];
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Cancelar" style:UIAlertActionStyleCancel handler:nil]];
    [topVC presentViewController:sheet animated:YES completion:nil];
}

@end

// --- 4. Immune Video Crash Guard ---
@implementation AVPlayerItem (WAProVideoGuard)

- (CMTime)wapro_duration {
    CMTime d = [self wapro_duration];
    if ([[WAProConfig shared] boolForKey:kPatchImmuneVideoCrash]) {
        if (CMTIME_IS_INVALID(d) || CMTIME_IS_INDEFINITE(d) || CMTimeGetSeconds(d) > 86400.0 || CMTimeGetSeconds(d) < 0) {
            return CMTimeMake(1, 1);
        }
    }
    return d;
}

@end

// --- 5. Text Boom & Mensajes Fantasma Interceptor on UIControl ---
static UITextView *WAProFindActiveChatTextView(UIView *root) {
    if (!root) return nil;
    if ([root isKindOfClass:[UITextView class]]) {
        UITextView *tv = (UITextView *)root;
        if (tv.isEditable && !tv.hidden && tv.text.length > 0) return tv;
    }
    for (UIView *sub in root.subviews) {
        UITextView *found = WAProFindActiveChatTextView(sub);
        if (found) return found;
    }
    return nil;
}

static void WAProInjectGhostMessageBubble(NSString *messageText) {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *win = [WAProConfig keyWindow];
        if (!win || messageText.length == 0) return;

        UIView *bubble = [[UIView alloc] init];
        bubble.backgroundColor = [UIColor colorWithWhite:0.14 alpha:0.86];
        bubble.layer.cornerRadius = 16;
        bubble.layer.borderWidth = 0.8;
        bubble.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.2].CGColor;
        bubble.tag = 99889;

        UILabel *lbl = [[UILabel alloc] init];
        lbl.tag = 99883;
        lbl.text = messageText;
        lbl.textColor = [UIColor whiteColor];
        lbl.font = [UIFont systemFontOfSize:16 weight:UIFontWeightRegular];
        lbl.numberOfLines = 0;

        CGFloat maxW = win.bounds.size.width * 0.68;
        CGSize sz = [lbl sizeThatFits:CGSizeMake(maxW - 24, 400)];
        CGFloat bw = MAX(70, sz.width + 26);
        CGFloat bh = MAX(38, sz.height + 16);

        // Stack above any existing ghost bubbles
        CGFloat yOffset = win.bounds.size.height - 390;
        for (UIView *v in win.subviews) {
            if (v.tag == 99889) {
                yOffset = MIN(yOffset, v.frame.origin.y - bh - 8);
            }
        }
        bubble.frame = CGRectMake(14, MAX(110, yOffset), bw, bh);
        lbl.frame = CGRectMake(13, 8, bw - 26, bh - 16);
        [bubble addSubview:lbl];

        // Tap to dismiss ghost bubble
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:bubble action:@selector(removeFromSuperview)];
        [bubble addGestureRecognizer:tap];

        bubble.alpha = 0;
        bubble.transform = CGAffineTransformMakeScale(0.9, 0.9);
        [win addSubview:bubble];
        [UIView animateWithDuration:0.2 animations:^{
            bubble.alpha = 1.0;
            bubble.transform = CGAffineTransformIdentity;
        }];
    });
}

@implementation UIControl (WAProChatHooks)

- (void)wapro_sendAction:(SEL)action to:(id)target forEvent:(UIEvent *)event {
    WAProConfig *cfg = [WAProConfig shared];
    NSString *selStr = NSStringFromSelector(action) ?: @"";
    NSString *accStr = [self.accessibilityLabel lowercaseString] ?: @"";
    NSString *accId  = [self.accessibilityIdentifier lowercaseString] ?: @"";

    BOOL looksLikeSendButton =
        ([selStr.lowercaseString containsString:@"send"] ||
         [accStr containsString:@"enviar"] ||
         [accStr containsString:@"send"] ||
         [accId containsString:@"send"]);

    if (looksLikeSendButton && !gIsTextBoomReplaying) {
        UIWindow *win = self.window ?: [WAProConfig keyWindow];
        UITextView *inputTV = WAProFindActiveChatTextView(win);
        NSString *capturedText = [inputTV.text copy];

        // 1. Mensajes Fantasma: inject incoming local bubble without sending
        if ([cfg boolForKey:kPatchMensajesFantasma] && capturedText.length > 0) {
            inputTV.text = @"";
            WAProInjectGhostMessageBubble(capturedText);
            [[WAProPatches shared] appendSignalLog:[NSString stringWithFormat:@"Ghost msg injected: %@", capturedText]];
            return;
        }

        // 2. Text Boom: fire message in rapid burst
        if ([cfg boolForKey:kPatchTextBoom] && capturedText.length > 0) {
            NSInteger count = MAX(2, [cfg integerForKey:kWATextBoomCount]);
            NSInteger delayMs = [cfg integerForKey:kWATextBoomDelayMs];
            if ([cfg boolForKey:kPatchRajadaMinus05s]) delayMs = 35;
            else if ([cfg boolForKey:kPatchRajadaFast]) delayMs = 55;

            gIsTextBoomReplaying = YES;
            [self wapro_sendAction:action to:target forEvent:event];

            for (NSInteger i = 1; i < count; i++) {
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(i * delayMs * NSEC_PER_MSEC)), dispatch_get_main_queue(), ^{
                    if (inputTV) {
                        inputTV.text = capturedText;
                        if ([inputTV.delegate respondsToSelector:@selector(textViewDidChange:)]) {
                            [inputTV.delegate textViewDidChange:inputTV];
                        }
                    }
                    [self wapro_sendAction:action to:target forEvent:event];
                    if (i == count - 1) {
                        gIsTextBoomReplaying = NO;
                    }
                });
            }
            return;
        }
    }

    // Creation Grupo Off guard
    if ([cfg boolForKey:kPatchCreationGrupoOff] &&
        ([selStr.lowercaseString containsString:@"creategroup"] || [accStr containsString:@"nuevo grupo"])) {
        [WAProConfig showToast:@"🛡 Creación de grupo bloqueada"];
        return;
    }

    [self wapro_sendAction:action to:target forEvent:event];
}

@end

// --- 6. Anti-Version InfoDictionary Hook ---
@implementation NSBundle (WAProVersion)

- (id)wapro_objectForInfoDictionaryKey:(NSString *)key {
    WAProConfig *cfg = [WAProConfig shared];
    if ([cfg boolForKey:kPatchAntiVersion1] && [key isEqualToString:@"CFBundleShortVersionString"]) {
        id orig = [self wapro_objectForInfoDictionaryKey:key];
        return orig ?: @"2.26.99";
    }
    return [self wapro_objectForInfoDictionaryKey:key];
}

@end

// --- Dynamic WhatsApp Obj-C Selector Hooks (Safe, Zero-Crash) ---
static void WAProTryBlockSelector(const char *className, const char *selName, NSString *patchKey) {
    Class cls = objc_getClass(className);
    if (!cls) return;
    SEL sel = sel_registerName(selName);
    Method m = class_getInstanceMethod(cls, sel);
    if (!m) return;

    IMP origImp = method_getImplementation(m);
    IMP newImp = imp_implementationWithBlock(^(id _self, id arg1) {
        if ([[WAProConfig shared] boolForKey:patchKey]) {
            [[WAProPatches shared] appendSignalLog:[NSString stringWithFormat:@"Intercepted -[%s %s]", className, selName]];
            return;
        }
        ((void (*)(id, SEL, id))origImp)(_self, sel, arg1);
    });
    method_setImplementation(m, newImp);
}

// --- WAProPatches Manager ---
@interface WAProPatches ()
@property (nonatomic, strong) NSMutableArray<NSString *> *logs;
@end

@implementation WAProPatches

+ (instancetype)shared {
    static WAProPatches *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[WAProPatches alloc] init];
        inst.logs = [NSMutableArray array];
    });
    return inst;
}

- (void)installAllPatchHooks {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        WAProPatchSwizzle([CADisplayLink class], @selector(setPreferredFramesPerSecond:), @selector(wapro_setPreferredFramesPerSecond:));
        WAProPatchSwizzle([UIScreen class], @selector(isCaptured), @selector(wapro_isCaptured));
        WAProPatchSwizzle([NSNotificationCenter class], @selector(postNotificationName:object:userInfo:), @selector(wapro_postNotificationName:object:userInfo:));
        WAProPatchSwizzle([UITextField class], @selector(setSecureTextEntry:), @selector(wapro_setSecureTextEntry:));
        WAProPatchSwizzle([UILabel class], @selector(setText:), @selector(wapro_setText:));
        WAProPatchSwizzle([UILabel class], @selector(setAttributedText:), @selector(wapro_setAttributedText:));
        WAProPatchSwizzle([AVPlayerItem class], @selector(duration), @selector(wapro_duration));
        WAProPatchSwizzle([UIControl class], @selector(sendAction:to:forEvent:), @selector(wapro_sendAction:to:forEvent:));
        WAProPatchSwizzle([NSBundle class], @selector(objectForInfoDictionaryKey:), @selector(wapro_objectForInfoDictionaryKey:));

        // Safe dynamic hooks for known WhatsApp Obj-C classes (if present in the IPA)
        WAProTryBlockSelector("WAChatStorage", "revokeIncomingMessage:", kPatchAntiMensajesGhost);
        WAProTryBlockSelector("WAMessageHandler", "handleRevokeStanza:", kPatchAntiMensajesGhost);
        WAProTryBlockSelector("WAReportManager", "submitReport:", kPatchAntiReported);
        WAProTryBlockSelector("WAGroupCreationController", "createGroup:", kPatchCreationGrupoOff);

        [self appendSignalLog:@"WAPro runtime hooks initialized (ESign arm64 standalone)"];
    });
}

- (void)appendSignalLog:(NSString *)entry {
    if (!entry) return;
    @synchronized (self.logs) {
        NSDateFormatter *df = [[NSDateFormatter alloc] init];
        df.dateFormat = @"HH:mm:ss";
        NSString *line = [NSString stringWithFormat:@"[%@] %@", [df stringFromDate:[NSDate date]], entry];
        [self.logs insertObject:line atIndex:0];
        if (self.logs.count > 80) [self.logs removeLastObject];
    }
}

- (NSArray<NSString *> *)recentSignalLogs {
    @synchronized (self.logs) {
        return [self.logs copy];
    }
}

- (NSArray<NSString *> *)scanWhatsAppRuntimeClasses:(NSString *)filter {
    int numClasses = objc_getClassList(NULL, 0);
    if (numClasses <= 0) return @[];
    Class *classes = (Class *)malloc(sizeof(Class) * (size_t)numClasses);
    numClasses = objc_getClassList(classes, numClasses);
    NSMutableArray<NSString *> *matches = [NSMutableArray array];
    NSString *q = filter.length > 0 ? filter.lowercaseString : @"wa";
    for (int i = 0; i < numClasses; i++) {
        const char *name = class_getName(classes[i]);
        if (!name) continue;
        NSString *nsName = [NSString stringWithUTF8String:name];
        if ([nsName.lowercaseString containsString:q]) {
            [matches addObject:nsName];
            if (matches.count >= 250) break;
        }
    }
    free(classes);
    return [matches sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
}

- (void)translateText:(NSString *)text completion:(void (^)(NSString *))completion {
    if (!text || text.length == 0) return;
    NSString *target = [[WAProConfig shared] stringForKey:kWATranslateTargetLang];
    if (target.length == 0) target = @"es";
    NSString *encoded = [text stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    NSString *urlStr = [NSString stringWithFormat:@"https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=%@&dt=t&q=%@", target, encoded];
    NSURL *url = [NSURL URLWithString:urlStr];
    if (!url) return;

    [[[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
        NSString *result = @"Error al traducir";
        if (data && !err) {
            id json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            if ([json isKindOfClass:[NSArray class]] && [json count] > 0) {
                NSArray *segments = json[0];
                NSMutableString *out = [NSMutableString string];
                if ([segments isKindOfClass:[NSArray class]]) {
                    for (id seg in segments) {
                        if ([seg isKindOfClass:[NSArray class]] && [seg count] > 0 && [seg[0] isKindOfClass:[NSString class]]) {
                            [out appendString:seg[0]];
                        }
                    }
                }
                if (out.length > 0) result = out;
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) completion(result);
        });
    }] resume];
}

@end
