#import "WAProMenu.h"
#import "WAProConfig.h"
#import "WAProVisuals.h"
#import "WAProPatches.h"
#import <PhotosUI/PhotosUI.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import <QuartzCore/QuartzCore.h>

// Helper for glass modal background
static void WAProApplyGlassBG(UIViewController *vc) {
    vc.view.backgroundColor = [UIColor colorWithRed:0.06 green:0.06 blue:0.08 alpha:0.94];
    UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark];
    UIVisualEffectView *bv = [[UIVisualEffectView alloc] initWithEffect:blur];
    bv.frame = vc.view.bounds;
    bv.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [vc.view insertSubview:bv atIndex:0];
}

// =========================================================================
// MARK: - Submenu: Galería Local (Fotos / Videos / GIFs guardados)
// =========================================================================
@interface WAProGalleryVC : UITableViewController
@property (nonatomic, strong) NSArray<NSString *> *files;
@end

@implementation WAProGalleryVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Galería";
    self.tableView.tag = 99881;
    self.tableView.backgroundColor = [UIColor colorWithWhite:0.05 alpha:1.0];
    self.files = [[WAProConfig shared] savedMediaFiles];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return MAX(1, self.files.count);
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.tag = 99882;
    cell.backgroundColor = [UIColor colorWithWhite:0.11 alpha:1.0];
    cell.textLabel.textColor = [UIColor whiteColor];
    cell.detailTextLabel.textColor = [UIColor lightGrayColor];
    if (self.files.count == 0) {
        cell.textLabel.text = @"Sin archivos aún";
        cell.detailTextLabel.text = @"Usa 'Poner foto o video' para agregar a tu galería";
        return cell;
    }
    NSString *name = self.files[indexPath.row];
    NSString *ext = name.pathExtension.lowercaseString;
    NSString *icon = ([ext isEqualToString:@"mp4"] || [ext isEqualToString:@"mov"]) ? @"🎬" : ([ext isEqualToString:@"gif"] ? @"🎞" : @"🖼");
    cell.textLabel.text = [NSString stringWithFormat:@"%@  %@", icon, name];
    NSString *full = [[[WAProConfig shared] mediaDirectoryPath] stringByAppendingPathComponent:name];
    NSDictionary *attr = [[NSFileManager defaultManager] attributesOfItemAtPath:full error:nil];
    unsigned long long kb = [attr fileSize] / 1024;
    cell.detailTextLabel.text = [NSString stringWithFormat:@"%@ • %llu KB", ext.uppercaseString, kb];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (self.files.count == 0) return;
    NSString *name = self.files[indexPath.row];
    NSString *ext = name.pathExtension.lowercaseString;
    NSString *type = @"photo";
    if ([ext isEqualToString:@"mp4"] || [ext isEqualToString:@"mov"]) type = @"video";
    else if ([ext isEqualToString:@"gif"]) type = @"gif";

    [[WAProConfig shared] setString:name forKey:kWABGFilePath];
    [[WAProConfig shared] setString:type forKey:kWABGType];
    [WAProConfig showToast:[NSString stringWithFormat:@"✅ Fondo aplicado: %@", name]];
    [self.navigationController popViewControllerAnimated:YES];
}

@end

// =========================================================================
// MARK: - Submenu: Galería de Degradados
// =========================================================================
@interface WAProGradientsVC : UITableViewController
@end

@implementation WAProGradientsVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Galería de degradados";
    self.tableView.tag = 99881;
    self.tableView.backgroundColor = [UIColor colorWithWhite:0.05 alpha:1.0];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [[WAProVisuals shared] gradientPresetNames].count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.tag = 99882;
    cell.backgroundColor = [UIColor colorWithWhite:0.11 alpha:1.0];
    cell.textLabel.textColor = [UIColor whiteColor];
    cell.textLabel.text = [[WAProVisuals shared] gradientPresetNames][indexPath.row];
    NSInteger current = [[WAProConfig shared] integerForKey:kWABGGradientIndex];
    BOOL isGrad = [[[WAProConfig shared] stringForKey:kWABGType] isEqualToString:@"gradient"];
    cell.accessoryType = (isGrad && current == indexPath.row) ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [[WAProConfig shared] setInteger:indexPath.row forKey:kWABGGradientIndex];
    [[WAProConfig shared] setString:@"gradient" forKey:kWABGType];
    [tableView reloadData];
    [WAProConfig showToast:@"🎨 Degradado aplicado"];
}

@end

// =========================================================================
// MARK: - Submenu: Fondo (Exacto al video)
// =========================================================================
@interface WAProFondoVC : UITableViewController <PHPickerViewControllerDelegate>
@end

@implementation WAProFondoVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Fondo";
    self.tableView.tag = 99881;
    self.tableView.backgroundColor = [UIColor colorWithWhite:0.05 alpha:1.0];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 2; }

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return section == 0 ? @"IMAGEN" : @"AJUSTES DEL FONDO";
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return section == 0 ? 4 : 7;
}

- (UITableViewCell *)makeSwitchCell:(NSString *)title key:(NSString *)key {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.tag = 99882;
    cell.backgroundColor = [UIColor colorWithWhite:0.11 alpha:1.0];
    cell.textLabel.text = title;
    cell.textLabel.textColor = [UIColor whiteColor];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    UISwitch *sw = [[UISwitch alloc] init];
    sw.on = [[WAProConfig shared] boolForKey:key];
    sw.onTintColor = [[WAProConfig shared] accentColor];
    sw.accessibilityIdentifier = key;
    [sw addTarget:self action:@selector(onSwitch:) forControlEvents:UIControlEventValueChanged];
    cell.accessoryView = sw;
    return cell;
}

- (UITableViewCell *)makeSliderCell:(NSString *)title key:(NSString *)key {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.tag = 99882;
    cell.backgroundColor = [UIColor colorWithWhite:0.11 alpha:1.0];
    cell.textLabel.text = title;
    cell.textLabel.textColor = [UIColor whiteColor];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    UISlider *sl = [[UISlider alloc] initWithFrame:CGRectMake(0, 0, 145, 30)];
    sl.minimumValue = 0.0;
    sl.maximumValue = 1.0;
    sl.value = [[WAProConfig shared] floatForKey:key];
    sl.minimumTrackTintColor = [[WAProConfig shared] accentColor];
    sl.accessibilityIdentifier = key;
    [sl addTarget:self action:@selector(onSlider:) forControlEvents:UIControlEventValueChanged];
    cell.accessoryView = sl;
    return cell;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    WAProConfig *cfg = [WAProConfig shared];
    if (indexPath.section == 0) {
        UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
        cell.tag = 99882;
        cell.backgroundColor = [UIColor colorWithWhite:0.11 alpha:1.0];
        cell.textLabel.textColor = [UIColor whiteColor];
        cell.detailTextLabel.textColor = [UIColor lightGrayColor];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Poner foto o video";
            cell.detailTextLabel.text = [[cfg stringForKey:kWABGType] capitalizedString];
        } else if (indexPath.row == 1) {
            cell.textLabel.text = @"Galería";
            cell.detailTextLabel.text = [NSString stringWithFormat:@"%lu archivos", (unsigned long)[cfg savedMediaFiles].count];
        } else if (indexPath.row == 2) {
            cell.textLabel.text = @"Galería de degradados";
        } else {
            cell.textLabel.text = @"Quitar fondo";
            cell.textLabel.textColor = [UIColor systemRedColor];
            cell.accessoryType = UITableViewCellAccessoryNone;
        }
        return cell;
    } else {
        switch (indexPath.row) {
            case 0: return [self makeSwitchCell:@"Tema automático según la foto" key:kWABGAutoTheme];
            case 1: return [self makeSwitchCell:@"Contraste automático de letras" key:kWABGAutoContrast];
            case 2: return [self makeSliderCell:@"Desenfoque" key:kWABGBlurAmount];
            case 3: return [self makeSliderCell:@"Difuminado de pantalla" key:kWABGVignetteAmount];
            case 4: return [self makeSliderCell:@"Oscurecer" key:kWABGDarkenAmount];
            case 5: return [self makeSwitchCell:@"Sonido del video" key:kWABGVideoSound];
            default: {
                UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
                c.tag = 99882;
                c.backgroundColor = [UIColor colorWithWhite:0.11 alpha:1.0];
                c.textLabel.text = @"Filtro de pantalla";
                c.textLabel.textColor = [UIColor whiteColor];
                NSArray *names = @[@"Ninguno", @"Cálido", @"Frío", @"Verde", @"Neón Rosa", @"Cine"];
                NSInteger idx = [cfg integerForKey:kWABGScreenFilter];
                c.detailTextLabel.text = (idx >= 0 && idx < names.count) ? names[idx] : @"Ninguno";
                c.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
                return c;
            }
        }
    }
}

- (void)onSwitch:(UISwitch *)sw {
    [[WAProConfig shared] setBool:sw.isOn forKey:sw.accessibilityIdentifier];
}

- (void)onSlider:(UISlider *)sl {
    [[WAProConfig shared] setFloat:sl.value forKey:sl.accessibilityIdentifier];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == 0) {
        if (indexPath.row == 0) {
            PHPickerConfiguration *config = [[PHPickerConfiguration alloc] init];
            config.selectionLimit = 1;
            config.filter = [PHPickerFilter anyFilterMatchingSubfilters:@[[PHPickerFilter imagesFilter], [PHPickerFilter videosFilter]]];
            PHPickerViewController *picker = [[PHPickerViewController alloc] initWithConfiguration:config];
            picker.delegate = self;
            [self presentViewController:picker animated:YES completion:nil];
        } else if (indexPath.row == 1) {
            [self.navigationController pushViewController:[[WAProGalleryVC alloc] initWithStyle:UITableViewStyleInsetGrouped] animated:YES];
        } else if (indexPath.row == 2) {
            [self.navigationController pushViewController:[[WAProGradientsVC alloc] initWithStyle:UITableViewStyleInsetGrouped] animated:YES];
        } else {
            [[WAProConfig shared] setString:@"none" forKey:kWABGType];
            [self.tableView reloadData];
        }
    } else if (indexPath.section == 1 && indexPath.row == 6) {
        NSArray *names = @[@"Ninguno", @"Cálido", @"Frío", @"Verde", @"Neón Rosa", @"Cine"];
        UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Filtro de pantalla" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
        for (NSInteger i = 0; i < names.count; i++) {
            [ac addAction:[UIAlertAction actionWithTitle:names[i] style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                [[WAProConfig shared] setInteger:i forKey:kWABGScreenFilter];
                [self.tableView reloadData];
            }]];
        }
        [ac addAction:[UIAlertAction actionWithTitle:@"Cancelar" style:UIAlertActionStyleCancel handler:nil]];
        [self presentViewController:ac animated:YES completion:nil];
    }
}

- (void)picker:(PHPickerViewController *)picker didFinishPicking:(NSArray<PHPickerResult *> *)results {
    [picker dismissViewControllerAnimated:YES completion:nil];
    PHPickerResult *res = results.firstObject;
    if (!res) return;
    NSItemProvider *provider = res.itemProvider;

    NSString *mediaDir = [[WAProConfig shared] mediaDirectoryPath];
    NSString *stamp = [NSString stringWithFormat:@"%ld", (long)[[NSDate date] timeIntervalSince1970]];

    if ([provider hasItemConformingToTypeIdentifier:UTTypeMovie.identifier]) {
        [provider loadFileRepresentationForTypeIdentifier:UTTypeMovie.identifier completionHandler:^(NSURL *url, NSError *error) {
            if (!url) return;
            NSString *fileName = [NSString stringWithFormat:@"FONDO_VIDEO_%@.mp4", stamp];
            NSString *dest = [mediaDir stringByAppendingPathComponent:fileName];
            [[NSFileManager defaultManager] copyItemAtURL:url toURL:[NSURL fileURLWithPath:dest] error:nil];
            dispatch_async(dispatch_get_main_queue(), ^{
                [[WAProConfig shared] setString:fileName forKey:kWABGFilePath];
                [[WAProConfig shared] setString:@"video" forKey:kWABGType];
                [self.tableView reloadData];
                [WAProConfig showToast:@"🎬 Video de fondo aplicado"];
            });
        }];
    } else if ([provider hasItemConformingToTypeIdentifier:UTTypeGIF.identifier]) {
        [provider loadFileRepresentationForTypeIdentifier:UTTypeGIF.identifier completionHandler:^(NSURL *url, NSError *error) {
            if (!url) return;
            NSString *fileName = [NSString stringWithFormat:@"FONDO_GIF_%@.gif", stamp];
            NSString *dest = [mediaDir stringByAppendingPathComponent:fileName];
            [[NSFileManager defaultManager] copyItemAtURL:url toURL:[NSURL fileURLWithPath:dest] error:nil];
            dispatch_async(dispatch_get_main_queue(), ^{
                [[WAProConfig shared] setString:fileName forKey:kWABGFilePath];
                [[WAProConfig shared] setString:@"gif" forKey:kWABGType];
                [self.tableView reloadData];
                [WAProConfig showToast:@"🎞 GIF de fondo aplicado"];
            });
        }];
    } else if ([provider canLoadObjectOfClass:[UIImage class]]) {
        [provider loadObjectOfClass:[UIImage class] completionHandler:^(id<NSItemProviderReading> obj, NSError *error) {
            UIImage *img = (UIImage *)obj;
            if (!img) return;
            NSString *fileName = [NSString stringWithFormat:@"BACKGROUND_FOTO_%@.jpg", stamp];
            NSString *dest = [mediaDir stringByAppendingPathComponent:fileName];
            [UIImageJPEGRepresentation(img, 0.92) writeToFile:dest atomically:YES];
            dispatch_async(dispatch_get_main_queue(), ^{
                [[WAProConfig shared] setString:fileName forKey:kWABGFilePath];
                [[WAProConfig shared] setString:@"photo" forKey:kWABGType];
                [self.tableView reloadData];
                [WAProConfig showToast:@"🖼 Foto de fondo aplicada"];
            });
        }];
    }
}

@end

// =========================================================================
// MARK: - Generic Personalization Submenu (Temas, Mensajes, Opacidad, RGB, Barras, Letras, Traducir)
// =========================================================================
@interface WAProSubConfigVC : UITableViewController
@property (nonatomic, copy) NSString *sectionMode;
@end

@implementation WAProSubConfigVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.tableView.tag = 99881;
    self.tableView.backgroundColor = [UIColor colorWithWhite:0.05 alpha:1.0];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if ([self.sectionMode isEqualToString:@"temas"]) return 5;
    if ([self.sectionMode isEqualToString:@"opacidad"]) return 2;
    if ([self.sectionMode isEqualToString:@"rgb"]) return 3;
    if ([self.sectionMode isEqualToString:@"barras"]) return 2;
    if ([self.sectionMode isEqualToString:@"letras"]) return 5;
    if ([self.sectionMode isEqualToString:@"traducir"]) return 2;
    if ([self.sectionMode isEqualToString:@"mensajes"]) return 3;
    return 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    WAProConfig *cfg = [WAProConfig shared];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
    cell.tag = 99882;
    cell.backgroundColor = [UIColor colorWithWhite:0.11 alpha:1.0];
    cell.textLabel.textColor = [UIColor whiteColor];
    cell.detailTextLabel.textColor = [UIColor lightGrayColor];

    if ([self.sectionMode isEqualToString:@"temas"]) {
        NSArray *themes = @[@"Liquid Obsidian", @"Cyberpunk RGB", @"Aurora Glass", @"Crimson Dark", @"Pure OLED"];
        cell.textLabel.text = themes[indexPath.row];
        cell.accessoryType = [[cfg stringForKey:kWASelectedTheme] isEqualToString:themes[indexPath.row]] ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    } else if ([self.sectionMode isEqualToString:@"opacidad"]) {
        NSString *key = indexPath.row == 0 ? kWAOpacityMessages : kWAOpacityBars;
        cell.textLabel.text = indexPath.row == 0 ? @"Opacidad mensajes" : @"Opacidad barras";
        UISlider *sl = [[UISlider alloc] initWithFrame:CGRectMake(0, 0, 150, 30)];
        sl.minimumValue = 0.05; sl.maximumValue = 1.0;
        sl.value = [cfg floatForKey:key];
        sl.accessibilityIdentifier = key;
        [sl addTarget:self action:@selector(sliderChanged:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sl;
    } else if ([self.sectionMode isEqualToString:@"rgb"]) {
        NSArray *titles = @[@"Borde RGB en pantalla", @"Borde RGB en botón flotante", @"Borde RGB en burbujas"];
        NSArray *keys   = @[kWARGBBorderScreen, kWARGBBorderFloating, kWARGBBorderBubbles];
        cell.textLabel.text = titles[indexPath.row];
        UISwitch *sw = [[UISwitch alloc] init];
        sw.on = [cfg boolForKey:keys[indexPath.row]];
        sw.onTintColor = [cfg accentColor];
        sw.accessibilityIdentifier = keys[indexPath.row];
        [sw addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw;
    } else if ([self.sectionMode isEqualToString:@"barras"]) {
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Teclado oscuro forzado";
            UISwitch *sw = [[UISwitch alloc] init];
            sw.on = [cfg boolForKey:kWADarkKeyboard];
            sw.accessibilityIdentifier = kWADarkKeyboard;
            [sw addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = sw;
        } else {
            cell.textLabel.text = @"Modo cristal en barras";
            UISwitch *sw = [[UISwitch alloc] init];
            sw.on = [cfg boolForKey:kWALiquidGlass];
            sw.accessibilityIdentifier = kWALiquidGlass;
            [sw addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = sw;
        }
    } else if ([self.sectionMode isEqualToString:@"letras"]) {
        NSArray *colors = @[@"#25D366", @"#00E5FF", @"#FF2A85", @"#BF5AF2", @"#FF9F0A"];
        NSArray *names  = @[@"Acento Verde WA", @"Acento Cyan Neón", @"Acento Rosa Cyber", @"Acento Violeta", @"Acento Ámbar"];
        cell.textLabel.text = names[indexPath.row];
        cell.accessoryType = [[cfg stringForKey:kWAAccentColorHex] isEqualToString:colors[indexPath.row]] ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    } else if ([self.sectionMode isEqualToString:@"traducir"]) {
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Traducir al mantener pulsado";
            UISwitch *sw = [[UISwitch alloc] init];
            sw.on = [cfg boolForKey:kWATranslateEnabled];
            sw.accessibilityIdentifier = kWATranslateEnabled;
            [sw addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = sw;
        } else {
            cell.textLabel.text = @"Idioma destino";
            cell.detailTextLabel.text = [[cfg stringForKey:kWATranslateTargetLang] uppercaseString];
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        }
    } else if ([self.sectionMode isEqualToString:@"mensajes"]) {
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Text Boom: Repeticiones";
            cell.detailTextLabel.text = [NSString stringWithFormat:@"%ldx", (long)[cfg integerForKey:kWATextBoomCount]];
        } else if (indexPath.row == 1) {
            cell.textLabel.text = @"Text Boom: Retardo (ms)";
            cell.detailTextLabel.text = [NSString stringWithFormat:@"%ld ms", (long)[cfg integerForKey:kWATextBoomDelayMs]];
        } else {
            cell.textLabel.text = @"Ticks personalizados";
            UISwitch *sw = [[UISwitch alloc] init];
            sw.on = [cfg boolForKey:kWAMsgShowCustomTicks];
            sw.accessibilityIdentifier = kWAMsgShowCustomTicks;
            [sw addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = sw;
        }
    }
    return cell;
}

- (void)switchChanged:(UISwitch *)sw { [[WAProConfig shared] setBool:sw.isOn forKey:sw.accessibilityIdentifier]; }
- (void)sliderChanged:(UISlider *)sl { [[WAProConfig shared] setFloat:sl.value forKey:sl.accessibilityIdentifier]; }

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    WAProConfig *cfg = [WAProConfig shared];
    if ([self.sectionMode isEqualToString:@"temas"]) {
        NSArray *themes = @[@"Liquid Obsidian", @"Cyberpunk RGB", @"Aurora Glass", @"Crimson Dark", @"Pure OLED"];
        [cfg applyThemePreset:themes[indexPath.row]];
        [tableView reloadData];
        [WAProConfig showToast:[NSString stringWithFormat:@"✨ Tema aplicado: %@", themes[indexPath.row]]];
    } else if ([self.sectionMode isEqualToString:@"letras"]) {
        NSArray *colors = @[@"#25D366", @"#00E5FF", @"#FF2A85", @"#BF5AF2", @"#FF9F0A"];
        [cfg setString:colors[indexPath.row] forKey:kWAAccentColorHex];
        [tableView reloadData];
    } else if ([self.sectionMode isEqualToString:@"traducir"] && indexPath.row == 1) {
        NSArray *langs = @[@"es", @"en", @"pt", @"vi", @"fr"];
        NSInteger cur = [langs indexOfObject:[cfg stringForKey:kWATranslateTargetLang]];
        NSString *next = langs[(cur == NSNotFound ? 0 : (cur + 1) % langs.count)];
        [cfg setString:next forKey:kWATranslateTargetLang];
        [tableView reloadData];
    } else if ([self.sectionMode isEqualToString:@"mensajes"] && indexPath.row == 0) {
        NSInteger cur = [cfg integerForKey:kWATextBoomCount];
        NSInteger next = (cur >= 20) ? 3 : cur + 3;
        [cfg setInteger:next forKey:kWATextBoomCount];
        [tableView reloadData];
    } else if ([self.sectionMode isEqualToString:@"mensajes"] && indexPath.row == 1) {
        NSInteger cur = [cfg integerForKey:kWATextBoomDelayMs];
        NSInteger next = (cur >= 250) ? 50 : cur + 50;
        [cfg setInteger:next forKey:kWATextBoomDelayMs];
        [tableView reloadData];
    }
}

@end

// =========================================================================
// MARK: - Tab 1: Patches (Todos los 32 parches exactos del video)
// =========================================================================
@interface WAProPatchesTabVC : UITableViewController
@property (nonatomic, strong) NSArray<WAProPatchItem *> *patches;
@end

@implementation WAProPatchesTabVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Patches";
    self.navigationController.navigationBar.prefersLargeTitles = YES;
    self.tableView.tag = 99881;
    self.tableView.backgroundColor = [UIColor colorWithWhite:0.05 alpha:1.0];
    self.patches = [[WAProConfig shared] allPatches];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"OK" style:UIBarButtonItemStyleDone target:self action:@selector(dismissSelf)];
}

- (void)dismissSelf { [self dismissViewControllerAnimated:YES completion:nil]; }

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.patches.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cid = @"PatchCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cid];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cid];
        cell.tag = 99882;
        cell.backgroundColor = [UIColor colorWithWhite:0.10 alpha:1.0];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    WAProPatchItem *item = self.patches[indexPath.row];
    cell.textLabel.text = [NSString stringWithFormat:@"🧩 %@", item.title];
    cell.textLabel.textColor = [UIColor whiteColor];
    cell.textLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightBold];
    cell.detailTextLabel.text = item.subtitle;
    cell.detailTextLabel.textColor = [UIColor colorWithWhite:0.65 alpha:1.0];
    cell.detailTextLabel.font = [UIFont systemFontOfSize:11];

    UISwitch *sw = [[UISwitch alloc] init];
    sw.on = [[WAProConfig shared] boolForKey:item.key];
    sw.onTintColor = [UIColor systemGreenColor];
    sw.accessibilityIdentifier = item.key;
    [sw addTarget:self action:@selector(patchToggled:) forControlEvents:UIControlEventValueChanged];
    cell.accessoryView = sw;
    return cell;
}

- (void)patchToggled:(UISwitch *)sw {
    [[WAProConfig shared] setBool:sw.isOn forKey:sw.accessibilityIdentifier];
}

@end

// =========================================================================
// MARK: - Tab 2: Configuraciones (Exacto al video)
// =========================================================================
@interface WAProConfigTabVC : UITableViewController
@end

@implementation WAProConfigTabVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Configuraciones";
    self.navigationController.navigationBar.prefersLargeTitles = YES;
    self.tableView.tag = 99881;
    self.tableView.backgroundColor = [UIColor colorWithWhite:0.05 alpha:1.0];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"OK" style:UIBarButtonItemStyleDone target:self action:@selector(dismissSelf)];
}

- (void)dismissSelf { [self dismissViewControllerAnimated:YES completion:nil]; }

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 2; }
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return section == 0 ? @"" : @"PERSONALIZAR";
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return section == 0 ? 2 : 8;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    WAProConfig *cfg = [WAProConfig shared];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.tag = 99882;
    cell.backgroundColor = [UIColor colorWithWhite:0.11 alpha:1.0];
    cell.textLabel.textColor = [UIColor whiteColor];
    cell.detailTextLabel.textColor = [UIColor lightGrayColor];

    if (indexPath.section == 0) {
        NSString *key = indexPath.row == 0 ? kWAForcedDarkMode : kWALiquidGlass;
        cell.textLabel.text = indexPath.row == 0 ? @"🌙  Modo oscuro forzado" : @"✨  Liquid Glass";
        cell.detailTextLabel.text = indexPath.row == 0 ? @"Tema oscuro en toda la app" : @"Barras transparentes, botones flotantes...";
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        UISwitch *sw = [[UISwitch alloc] init];
        sw.on = [cfg boolForKey:key];
        sw.onTintColor = [UIColor systemGreenColor];
        sw.accessibilityIdentifier = key;
        [sw addTarget:self action:@selector(toggleTop:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw;
    } else {
        NSArray *rows = @[
            @[@"🎨  Temas", @"Incluidos, tuyos y personalizados"],
            @[@"🖼  Fondo", @"Foto, video, GIF o degradado"],
            @[@"💬  Mensajes", @"Burbujas, Text Boom, texto y ticks"],
            @[@"💧  Opacidad", @"Transparencia de mensajes y barras"],
            @[@"🌈  Bordes RGB", @"Mensajes, botón flotante y pantalla"],
            @[@"⌨️  Barras y teclado", @"Color de barras, separadores, teclado"],
            @[@"🅰️  Letra y colores", @"Color de acento y estilo"],
            @[@"🌐  Traducir mensajes", @"Traduce al mantener pulsado cualquier texto"]
        ];
        cell.textLabel.text = rows[indexPath.row][0];
        cell.detailTextLabel.text = rows[indexPath.row][1];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }
    return cell;
}

- (void)toggleTop:(UISwitch *)sw {
    [[WAProConfig shared] setBool:sw.isOn forKey:sw.accessibilityIdentifier];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section != 1) return;
    if (indexPath.row == 1) {
        [self.navigationController pushViewController:[[WAProFondoVC alloc] initWithStyle:UITableViewStyleInsetGrouped] animated:YES];
        return;
    }
    NSArray *modes  = @[@"temas", @"", @"mensajes", @"opacidad", @"rgb", @"barras", @"letras", @"traducir"];
    NSArray *titles = @[@"Temas", @"Fondo", @"Mensajes", @"Opacidad", @"Bordes RGB", @"Barras y teclado", @"Letra y colores", @"Traducir mensajes"];
    WAProSubConfigVC *vc = [[WAProSubConfigVC alloc] initWithStyle:UITableViewStyleInsetGrouped];
    vc.sectionMode = modes[indexPath.row];
    vc.title = titles[indexPath.row];
    [self.navigationController pushViewController:vc animated:YES];
}

@end

// =========================================================================
// MARK: - Tab 3: Perfil + Inspector de Clases en Vivo (para ESign iOS 27.2)
// =========================================================================
@interface WAProPerfilTabVC : UITableViewController
@end

@implementation WAProPerfilTabVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Perfil";
    self.navigationController.navigationBar.prefersLargeTitles = YES;
    self.tableView.tag = 99881;
    self.tableView.backgroundColor = [UIColor colorWithWhite:0.05 alpha:1.0];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"OK" style:UIBarButtonItemStyleDone target:self action:@selector(dismissSelf)];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.tableView reloadData];
}

- (void)dismissSelf { [self dismissViewControllerAnimated:YES completion:nil]; }

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return 5; }

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
    cell.tag = 99882;
    cell.backgroundColor = [UIColor colorWithWhite:0.11 alpha:1.0];
    cell.textLabel.textColor = [UIColor whiteColor];
    cell.detailTextLabel.textColor = [UIColor lightGrayColor];

    if (indexPath.row == 0) {
        cell.textLabel.text = @"Sistema";
        cell.detailTextLabel.text = [NSString stringWithFormat:@"iOS %@ (ESign Standalone)", [UIDevice currentDevice].systemVersion];
    } else if (indexPath.row == 1) {
        cell.textLabel.text = @"App / Bundle";
        cell.detailTextLabel.text = [NSBundle mainBundle].bundleIdentifier;
    } else if (indexPath.row == 2) {
        cell.textLabel.text = @"Parches activos";
        cell.detailTextLabel.text = [NSString stringWithFormat:@"%ld / 32", (long)[[WAProConfig shared] activePatchesCount]];
    } else if (indexPath.row == 3) {
        cell.textLabel.text = @"🔍 Inspector de Clases / Signal Logs";
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    } else {
        cell.textLabel.text = @"Restablecer toda la configuración";
        cell.textLabel.textColor = [UIColor systemRedColor];
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.row == 3) {
        NSArray *logs = [[WAProPatches shared] recentSignalLogs];
        NSArray *classes = [[WAProPatches shared] scanWhatsAppRuntimeClasses:@"WAChat"];
        NSString *msg = [NSString stringWithFormat:@"Logs:\n%@\n\nClases WAChat encontradas (%lu):\n%@",
                         [logs componentsJoinedByString:@"\n"],
                         (unsigned long)classes.count,
                         [[classes subarrayWithRange:NSMakeRange(0, MIN(12, classes.count))] componentsJoinedByString:@"\n"]];
        UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Inspector Runtime" message:msg preferredStyle:UIAlertControllerStyleAlert];
        [ac addAction:[UIAlertAction actionWithTitle:@"Copiar lista" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull a) {
            [UIPasteboard generalPasteboard].string = [classes componentsJoinedByString:@"\n"];
            [WAProConfig showToast:@"📋 Clases copiadas"];
        }]];
        [ac addAction:[UIAlertAction actionWithTitle:@"Cerrar" style:UIAlertActionStyleCancel handler:nil]];
        [self presentViewController:ac animated:YES completion:nil];
    } else if (indexPath.row == 4) {
        [[WAProConfig shared] resetAll];
        [self.tableView reloadData];
        [WAProConfig showToast:@"♻️ Configuración restablecida"];
    }
}

@end

// =========================================================================
// MARK: - Floating Button + Main TabBar Menu
// =========================================================================
@interface WAProMenu ()
@property (nonatomic, strong) UIButton *fab;
@end

@implementation WAProMenu

+ (instancetype)shared {
    static WAProMenu *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[WAProMenu alloc] init];
    });
    return inst;
}

- (void)attachFloatingButton {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *win = [WAProConfig keyWindow];
        if (!win) return;
        if (!self.fab) {
            self.fab = [UIButton buttonWithType:UIButtonTypeCustom];
            self.fab.frame = CGRectMake(win.bounds.size.width - 62, 240, 48, 48);
            self.fab.backgroundColor = [UIColor colorWithWhite:0.08 alpha:0.78];
            self.fab.layer.cornerRadius = 24;
            self.fab.layer.borderWidth = 1.6;
            self.fab.layer.borderColor = [[WAProConfig shared] accentColor].CGColor;
            self.fab.layer.shadowColor = [UIColor blackColor].CGColor;
            self.fab.layer.shadowOpacity = 0.5;
            self.fab.layer.shadowRadius = 8;
            [self.fab setTitle:@"✦" forState:UIControlStateNormal];
            self.fab.titleLabel.font = [UIFont systemFontOfSize:22 weight:UIFontWeightBold];
            [self.fab setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            [self.fab addTarget:self action:@selector(presentMenu) forControlEvents:UIControlEventTouchUpInside];

            UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
            [self.fab addGestureRecognizer:pan];
        }
        if (self.fab.superview != win) {
            [win addSubview:self.fab];
        }
        [win bringSubviewToFront:self.fab];
    });
}

- (void)handlePan:(UIPanGestureRecognizer *)gr {
    UIWindow *win = self.fab.window;
    if (!win) return;
    CGPoint pt = [gr locationInView:win];
    CGFloat x = MAX(28, MIN(win.bounds.size.width - 28, pt.x));
    CGFloat y = MAX(win.safeAreaInsets.top + 30, MIN(win.bounds.size.height - win.safeAreaInsets.bottom - 30, pt.y));
    self.fab.center = CGPointMake(x, y);
}

- (void)presentMenu {
    UIViewController *topVC = [WAProConfig topViewController];
    if (!topVC) return;

    UITabBarController *tabs = [[UITabBarController alloc] init];
    tabs.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;

    UINavigationController *navPatches = [[UINavigationController alloc] initWithRootViewController:[[WAProPatchesTabVC alloc] initWithStyle:UITableViewStyleInsetGrouped]];
    navPatches.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Patches" image:[UIImage systemImageNamed:@"wrench.and.screwdriver"] tag:0];

    UINavigationController *navConfig = [[UINavigationController alloc] initWithRootViewController:[[WAProConfigTabVC alloc] initWithStyle:UITableViewStyleInsetGrouped]];
    navConfig.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Configuraciones" image:[UIImage systemImageNamed:@"gearshape.fill"] tag:1];

    UINavigationController *navPerfil = [[UINavigationController alloc] initWithRootViewController:[[WAProPerfilTabVC alloc] initWithStyle:UITableViewStyleInsetGrouped]];
    navPerfil.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Perfil" image:[UIImage systemImageNamed:@"person.crop.circle"] tag:2];

    tabs.viewControllers = @[navPatches, navConfig, navPerfil];
    tabs.selectedIndex = 1; // Abre en Configuraciones por defecto
    tabs.modalPresentationStyle = UIModalPresentationPageSheet;
    [topVC presentViewController:tabs animated:YES completion:nil];
}

@end
