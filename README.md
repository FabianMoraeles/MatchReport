# Gastos Pareja

App móvil (Flutter + Firebase) para que dos personas registren y comparen sus
gastos individuales en tiempo real. Se distribuye como APK directo, sin Play Store.

## Stack
- **Flutter** (Android)
- **Firebase Firestore** (base de datos en tiempo real, plan Spark gratuito)
- `firebase_core`, `cloud_firestore`, `intl`, `google_fonts`, `fl_chart`

## Estructura
```
lib/
  main.dart                   # Entry point + tema + BottomNavigationBar
  models/gasto.dart           # Modelo Gasto (fromMap / toMap)
  services/firestore_service.dart  # CRUD y queries por rango de fecha
  screens/
    home_screen.dart          # Resumen del mes + últimos gastos
    nuevo_gasto_screen.dart   # Formulario (bottom sheet)
    reporte_screen.dart       # Tabla comparativa por rango
    historial_screen.dart     # Lista completa con filtros y borrado
  widgets/
    categoria_chip.dart
    resumen_card.dart
    gasto_tile.dart
  constants/
    categorias.dart           # Catálogo de categorías (ícono + color)
    personas.dart             # Las dos personas (¡editar nombres!)
```

## Antes de compilar

### 1. Configurar Firebase  ⚠️ obligatorio
La app **no compilará** sin esto, porque el plugin `com.google.gms.google-services`
necesita el archivo de configuración.

1. Crea un proyecto en [Firebase Console](https://console.firebase.google.com/): `gastos-pareja`.
2. Agrega una app **Android** con package name: `com.pareja.gastos`.
3. Descarga `google-services.json` y colócalo en **`android/app/google-services.json`**.
4. En Firestore, crea la base de datos y publica las reglas de [`firestore.rules`](firestore.rules)
   (acceso libre, modo simple sin auth — suficiente para uso privado entre dos personas).

### 2. Perfiles (ya no se editan en código)
Los nombres **no** están hardcodeados. La primera vez que se abre la app en cada
teléfono, una pantalla de bienvenida pide *"¿Quién eres?"*: cada persona crea su
propio perfil (nombre + color) o reclama uno ya existente. Los dos perfiles se
guardan en Firestore (`config/perfiles`) y se comparten entre ambos dispositivos
en tiempo real; el nombre propio se puede cambiar luego desde **Mi perfil**
(ícono de persona en Inicio). Cada teléfono recuerda localmente quién es.

## Compilar el APK
```bash
flutter pub get
flutter build apk --release
# APK resultante:
# build/app/outputs/flutter-apk/app-release.apk
```
Transfiere el APK a cada teléfono (cable, WhatsApp, Drive) y habilita
"Instalar apps de fuentes desconocidas".

## Notas
- Sin autenticación, por simplicidad. Las reglas abiertas bastan para una app
  privada con APK no publicado.
- Los datos persisten en la nube: si desinstalan la app, no se pierden.
- Para agregar personas o categorías, edita los archivos en `lib/constants/`.
