# Estado del proyecto

Actualizado: 26 de diciembre de 2026. Rama `main`.

## Qué hace la app

| Área | Estado |
| --- | --- |
| Inicio (patrimonio, cuentas, movimientos recientes) | Funciona |
| Movimientos: alta, edición, borrado con "Deshacer", filtros por cuenta y mes | Funciona |
| Cuentas y categorías (alta, edición) | Funciona |
| Estadísticas por mes | Funciona |
| IA por texto libre | Funciona, tarda ~25 s |
| IA por imagen (varios movimientos, pantalla de revisión) | Funciona |
| Ajustes: moneda, clave de Gemini, política de privacidad, términos | Funciona |
| Exportar / importar respaldo | Con pruebas automáticas; sin probar en dispositivo |
| Escaneo con cámara | Sin probar (no se puede simular la foto por adb) |

## Verificación

- `flutter analyze`: sin avisos. `flutter test`: 49 pruebas.
- Probado en un Redmi Note 8 Pro (1080x2340): flujos principales, 360dp con
  letra al 1.6x, 600dp de ancho y orientación horizontal.
- Cobertura automática: saldos de cuentas, formato de moneda, respaldos,
  notificaciones, interpretación de la respuesta de la IA, datos demo y el
  notifier de movimientos (borrar, restaurar, actualizar, importar lote).

## Decisiones de diseño

- Monocromo (gris 900 / blanco); el color queda para ingresos, gastos y categorías.
- Texto del sistema limitado a 1.3x y contenido a 720dp de ancho.
- Las etiquetas de la barra inferior no escalan con la letra del sistema.
- El movimiento no muestra su ID: es interno y no sirve al usuario.

## Limitaciones conocidas

- En horizontal la barra inferior ocupa casi la mitad de la altura; la pantalla
  de edición se puede desplazar pero no es cómoda.
- La IA devuelve solo la fecha; la app completa la hora actual (sin pasar de "ahora").
- `Deshacer` solo está disponible mientras el aviso está en pantalla (5 s).

## Pendiente para publicar en Play Store

1. Cambiar `applicationId` (hoy `com.example.ordo_finance`; Play no acepta `com.example.*`).
   Cambiarlo instala la app como una nueva.
2. Firmar el release con un keystore propio (hoy usa la firma de debug,
   `android/app/build.gradle.kts`).
3. Publicar la política de privacidad en una URL pública (Play la exige). El
   texto está en `assets/legal/privacy.md` y el contacto es el del autor.
4. Ficha de la tienda: capturas, ícono y declaración de seguridad de datos
   (datos solo en el dispositivo; imágenes a Gemini solo si el usuario lo usa).
5. Probar escaneo con cámara y respaldos en un dispositivo.
