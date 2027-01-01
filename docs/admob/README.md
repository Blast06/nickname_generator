# Anuncios (AdMob)

## Cuándo salen

- **App Open:** al abrir la app, encima de la pantalla de carga, y con 4 horas
  de descanso entre uno y otro. Si no llega en 4 segundos, se entra sin anuncio
  y queda listo para cuando la persona vuelva del juego. No sale al volver de la
  tienda ni de la política de privacidad.
- **Banner:** uno fijo de 320x50 en Crear. Se esconde con el teclado abierto.
- Debug, profile y las builds de PR usan siempre los anuncios de prueba.

Las reglas están en `lib/ads/anuncios_config.dart` y se prueban en
`test/anuncios_service_test.dart` y `test/frecuencia_anuncios_test.dart`.

## Falta hacer en las consolas

1. **App Store Connect**, *URL de marketing*: `https://blast06.github.io`. Ahí
   está `app-ads.txt`, y AdMob lo busca en el sitio que aparece en la ficha.
2. **AdMob → Privacidad y mensajería**, para esta app y con la política en
   `https://blast06.github.io/nickname_generator/privacidad/`:
   - Reglamentos europeos: Consentir, No consentir y Administrar opciones.
   - Reglamentos de estados de EE. UU.
   - Mensaje explicativo de IDFA (iOS). Es el que muestra el permiso de rastreo.

Para probar el consentimiento:
`flutter run --profile --dart-define=UMP_DEBUG_EEA=true`.
