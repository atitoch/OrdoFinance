# APK demo para portafolio

## Estado

- Hecho: datos demo (`lib/core/storage/demo_seeder.dart`, con pruebas) e
  `applicationId` propio (`.demo`) para no reemplazar la app real.
- Pendiente: compilar el APK y entregarlo. Aún no hay una compilación exitosa.

## Compilar

```bash
flutter build apk --release --dart-define=ORDO_DEMO=true -P demo=true
```

## Notas para una sesión en la nube

- El contenedor no conserva las herramientas. Hay que instalar Flutter **3.38.x**
  y el SDK de Android (`dl.google.com` ya está permitido en el entorno Default).
- Flutter 3.50 no sirve sin migrar el proyecto: exige Gradle 9.3.1 (hay 8.14).
- Si Maven Central responde 429, usar el espejo
  `https://maven-central.storage-download.googleapis.com/maven2/` mediante un
  script en `~/.gradle/init.d/`, sin reemplazar `gradlePluginPortal()`.
- Si Flutter reescribe `analysis_options.yaml` o `android/gradle.properties`
  por su cuenta, no subir esos cambios.
