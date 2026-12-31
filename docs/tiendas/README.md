# Mandar a TestFlight y Google Play

La app ya existe en App Store Connect con el ID `com.nickname.generatorff`
(Apple ID 1564200000). La 2.0 sale como actualización de la 1.1: no se crea una
app nueva, para conservar las calificaciones.

## Antes de enviar a revisión

- [ ] Publicar `docs/privacidad/politica.md` en
      https://blast06.github.io/nickname_generator/privacidad/
- [ ] Crear en App Store Connect la compra no consumible `sin_anuncios`. Sin
      ella la app funciona, pero no muestra la opción de quitar anuncios.
- [ ] En AdMob, *Privacidad y mensajería*, publicar los mensajes de Europa y de
      IDFA para esta app.
- [ ] Revisar las respuestas de privacidad: Crashlytics y anuncios.
- [ ] Probar en Free Fire, en un teléfono, que varios nombres se peguen.

## iOS desde GitHub

En el repo, *Settings → Secrets and variables → Actions*, crea los tres secrets.
Sirve la misma API key de Plantilla de ahorro y Connect Fruits:

| Secret | Qué es |
|---|---|
| `ASC_KEY_ID` | Key ID de la API key |
| `ASC_ISSUER_ID` | Issuer ID, arriba de la lista de claves |
| `ASC_KEY_P8` | Contenido completo del archivo `.p8` |

Cada cambio en `master` sube una build con anuncios reales. Las de PR (etiqueta
`probar`) llevan anuncios de prueba.

## iOS desde la Mac

Sirve sin secrets:

```sh
flutter pub get
flutter build ipa --release --export-options-plist=ios/ExportOptions.plist
```

El comando compila y sube a TestFlight con la cuenta que tenga Xcode. Si falla la
firma, abre `ios/Runner.xcworkspace` en Xcode, elige *Product →
Archive* y luego *Distribute App*. Para otra subida de la misma versión, agrega
`--build-number=2` (3, 4…).

## Android

1. Crea los secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
   `ANDROID_KEY_ALIAS` y `ANDROID_KEY_PASSWORD`.
2. Crea la app en Play Console con el package `com.nickname.generatorff`.
3. Corre *Compilar .aab (descarga)* en Actions y sube ese archivo a mano a la
   prueba interna: Google exige que la primera vez sea desde la consola.
4. Para que las siguientes suban solas, crea `PLAY_SERVICE_ACCOUNT_JSON`.
   Mientras la app no esté publicada, crea también la variable
   `PLAY_ESTADO_INTERNA` = `draft`.

## Workflows

| Archivo | Cuándo corre | Qué hace |
|---|---|---|
| `ci.yml` | cada PR y cada cambio en `master` | Análisis, pruebas y APK |
| `tiendas.yml` | cambio en `master`, o a mano | TestFlight y prueba interna de Play |
| `prueba_pr.yml` | PR con la etiqueta `probar` | Lo mismo, con el código del PR |
| `aab_manual.yml` | a mano | `.aab` firmado para descargar |

La plataforma sin secrets se salta sin fallar. Todavía no hay workflow de
producción. Nunca se suben llaves al repo ni se pegan en un chat.
