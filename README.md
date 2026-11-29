# WAProTweak (.dylib Standalone para ESign / iOS 27.2)

Tweak compilable directamente en **GitHub Actions** sin necesidad de Mac ni Theos, sin dependencia de `CydiaSubstrate` / `ElleKit` (usa *Method Swizzling* puro de `objc/runtime.h` y `clang` oficial de Xcode).

## Cómo compilar tu `.dylib` en GitHub
1. Crea un repositorio nuevo en GitHub (público o privado).
2. Sube la carpeta `.github/` y la carpeta `src/` manteniendo exactamente la misma estructura.
3. Ve a la pestaña **Actions** → selecciona **Build WAProTweak Dylib (ESign / iOS arm64)** → pulsa **Run workflow** (o haz cualquier push).
4. Al terminar (~30 segundos), baja al final y descarga el artifact **`WAProTweak-ESign-arm64`** que contiene `WAProTweak.dylib`.

## Cómo inyectarlo en ESign (iOS 27.2)
1. Importa tu `.ipa` descifrado de WhatsApp (o WhatsApp Business) y `WAProTweak.dylib` en **ESign**.
2. Toca el `.ipa` → **Firmar (Signature)** → **Más configuraciones (More settings)** → **Agregar librería (Add library)**.
3. Selecciona `WAProTweak.dylib`, asegúrate de dejar marcado tu certificado válido y firma la app.
4. Instala y abre WhatsApp: aparecerá el botón flotante `✦` (arrastrable) con las 3 pestañas (`Patches`, `Configuraciones`, `Perfil`).
