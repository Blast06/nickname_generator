/// IDs reales de AdMob de esta app. Los de App Open vienen de la versión 1.0.
///
/// Solo se usan en release (ver AnunciosConfig). Los ID de app (los que llevan
/// "~") están en android/app/build.gradle.kts e ios/Flutter/Release.xcconfig.
abstract final class AdmobIds {
  static const appOpenAndroid = 'ca-app-pub-4473546092325949/7596747129';
  static const appOpenIos = 'ca-app-pub-4473546092325949/3067270360';

  /// Nativo de Crear. Vacío = no existe en AdMob todavía: no se pide ninguno.
  static const nativoAndroid = '';
  static const nativoIos = 'ca-app-pub-4473546092325949/6054804542';
}
