# Reporte de fallos (Firebase Crashlytics)

Solo en builds release. Sin ID de usuario, sin claves propias y sin Google
Analytics. Usa el proyecto de Firebase `nicknames-generator` (se ve como
«VariasApps2»), el mismo de la 1.x.

| Archivo | Qué hace |
|---|---|
| `lib/fallos/reporte_fallos.dart` | Conecta los errores de Flutter y de Dart. |
| `lib/fallos/servicio_fallos.dart` | Inicia Crashlytics. Si falla, la app abre igual. |
| `lib/fallos/opciones_firebase.dart` | Configuración de cada plataforma. |
| `android/app/google-services.json` | Android; activa la subida del mapeo de R8. |
| `ios/Runner/GoogleService-Info.plist` | Lo usa `subir_tiendas.yml` para subir los dSYM. |

En App Store Connect, privacidad: agrega el uso «Funcionalidad de la app» a
Datos de fallos, Datos de rendimiento e ID del dispositivo. En Google Play,
Seguridad de los datos: Registros de fallos y Diagnóstico.
