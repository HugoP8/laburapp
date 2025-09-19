# laburapp

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


  🚀 Para Ejecutar la Aplicación

  # Instalar dependencias
  flutter pub get

  # Ejecutar en web
  flutter run -d chrome

  # Ejecutar en dispositivo/emulador
  flutter run


*/  ----------------------------------------------------------------/*
 📱 COMPATIBILIDAD MÓVIL

  ✅ FUNCIONA EN:

  - 🤖 Android: Versión 5.0+ (API 21+)
  - 🍎 iOS: Versión 11.0+
  - 🌐 Web: Todos los navegadores modernos
  - 🖥️ Desktop : Windows, macOS, Linux (con Flutter Desktop)

  📱 RESPONSIVE DESIGN:

  - Adaptación automática a diferentes tamaños de pantalla
  - Grid dinámico: 2 columnas en móvil, más en tablets
  - Botones optimizados para touch
  - Texto escalable según preferencias del sistema
  - Navegación intuitiva con bottom navigation

  ---
  🚀 PASOS PARA PROBAR EN EMULADORES MÓVILES

● 🤖 CONFIGURACIÓN EMULADOR ANDROID

  Paso 1: Instalar Android Studio

  # Descargar desde: https://developer.android.com/studio
  # Instalar con todas las opciones por defecto

  Paso 2: Configurar Android SDK

  1. Abrir Android Studio
  2. Ir a Tools → SDK Manager
  3. Instalar:
    - ✅ Android SDK Platform 34 (API Level 34)
    - ✅ Android SDK Build-Tools 34.0.0
    - ✅ Android Emulator
    - ✅ Android SDK Platform-Tools

  Paso 3: Crear Emulador Android

  1. En Android Studio: Tools → AVD Manager
  2. Create Virtual Device
  3. Seleccionar Phone → Pixel 7 (recomendado)
  4. Seleccionar System Image: API 34 (Android 14)
  5. Configurar AVD:
    - Name: LaburApp_Test
    - RAM: 4GB (mínimo)
    - Storage: 8GB
  6. Finish

  Paso 4: Configurar Flutter

  # Configurar Android SDK path
  flutter config --android-sdk "C:\Users\TU_USUARIO\AppData\Local\Android\Sdk"

  # Verificar configuración
  flutter doctor

  Paso 5: Ejecutar en Android

  # Listar dispositivos disponibles
  flutter devices

  # Ejecutar en emulador Android
  flutter run

  # O especificar dispositivo
  flutter run -d emulator-5554

  ---
  🍎 CONFIGURACIÓN EMULADOR iOS (Solo en macOS)

  Paso 1: Instalar Xcode

  # Desde Mac App Store o developer.apple.com
  # Requiere macOS 13.0+ para Xcode 15

  Paso 2: Instalar iOS Simulator

  # Abrir Xcode
  # Xcode → Preferences → Components
  # Instalar iOS Simulators deseados

  Paso 3: Configurar Flutter para iOS

  # Instalar herramientas iOS
  sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
  sudo xcodebuild -runFirstLaunch

  # Aceptar licencias
  sudo xcodebuild -license accept

  # Instalar CocoaPods
  sudo gem install cocoapods

  Paso 4: Ejecutar en iOS

  # Abrir simulador iOS
  open -a Simulator

  # Ejecutar app
  flutter run

  # O especificar dispositivo iOS
  flutter run -d ios

  ---
  📋 COMANDOS ESPECÍFICOS PARA PROBAR

  Ver dispositivos disponibles:

  flutter devices

  Ejecutar en dispositivo específico:

  # Android
  flutter run -d android

  # iOS (solo macOS)
  flutter run -d ios

  # Web
  flutter run -d chrome

  # Windows (solo Windows)
  flutter run -d windows

  Modo debug con hot reload:

  flutter run --debug

  Modo release (optimizado):

  flutter run --release

  Instalar en dispositivo físico:

  # Habilitar USB Debugging en Android
  # Conectar dispositivo USB
  flutter run

  ---
  🛠️ SOLUCIÓN DE PROBLEMAS COMUNES

  Android no detectado:

  # Verificar ADB
  adb devices

  # Reiniciar ADB si es necesario
  adb kill-server
  adb start-server

  Dependencias faltantes:

  # Instalar dependencias
  flutter pub get

  # Limpiar caché
  flutter clean
  flutter pub get

  Problemas de compilación:

  # Flutter doctor para diagnosticar
  flutter doctor -v

  # Actualizar Flutter
  flutter upgrade

  ---
  🎯 CASOS DE USO DETALLADOS

  👷 COMO TRABAJADOR:

  1. Registro/Login
    - Crear cuenta como "Trabajador" o "Ambos"
    - Completar perfil con foto y experiencia
  2. Buscar Trabajos
    - Navegar por categorías
    - Filtrar por ubicación cercana
    - Ver trabajos urgentes destacados
  3. Aplicar a Trabajos
    - Escribir mensaje personalizado
    - Proponer salario si es negociable
    - Seguir estado de aplicación
  4. Gestionar Perfil
    - Actualizar información y foto
    - Ver estadísticas de trabajos

  🏢 COMO EMPLEADOR:

  1. Registro/Login
    - Crear cuenta como "Empleador" o "Ambos"
    - Completar perfil empresarial
  2. Publicar Trabajos
    - Crear trabajo con detalles completos
    - Subir fotos del trabajo/lugar
    - Usar GPS para ubicación exacta
  3. Gestionar Aplicaciones
    - Ver quién aplicó a cada trabajo
    - Aceptar/rechazar aplicaciones
    - Comunicarse con aplicantes
  4. Seguimiento
    - Ver estadísticas de trabajos
    - Gestionar trabajos activos