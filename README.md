# Ordo Finance

App móvil (Flutter, Android) de finanzas personales en español. Todos los datos
viven en el teléfono (Hive); no hay cuenta ni servidor propio.

- Cuentas, movimientos (gasto, ingreso, transferencia), categorías y presupuestos.
- Estadísticas por mes.
- Captura asistida por IA (texto o imagen) con la clave de Gemini del propio usuario.
- Exportar e importar respaldos.

## Desarrollo

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Flutter reescribe `analysis_options.yaml` y a veces `android/gradle.properties`;
no subir esos cambios.

## Más documentación

- [Estado actual y pendientes](docs/ESTADO.md)
- [APK de demostración](docs/apk-demo.md)
- Textos legales: `assets/legal/privacy.md` y `assets/legal/terms.md`
