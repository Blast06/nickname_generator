import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Configuración de Firebase (solo para Crashlytics).
///
/// Es el proyecto de Firebase de esta app desde la versión 1.0. Los valores
/// salen de `google-services.json` y `GoogleService-Info.plist`.
///
/// Estos valores no son secretos: identifican el proyecto, no dan acceso.
class OpcionesFirebase {
  OpcionesFirebase._();

  static const proyecto = 'nicknames-generator';
  static const remitente = '359439722905';
  static const bucket = 'nicknames-generator.appspot.com';

  static const android = FirebaseOptions(
    apiKey: 'AIzaSyDcMG-uN0rx_SZeYv9_7V0pj4s0u92qp0c',
    appId: '1:359439722905:android:1afebe1b622479987ccb08',
    messagingSenderId: remitente,
    projectId: proyecto,
    storageBucket: bucket,
  );

  static const ios = FirebaseOptions(
    apiKey: 'AIzaSyAMgq_fVcRTy0pjzlXSlhlqUODP-Uash-I',
    appId: '1:359439722905:ios:ea16f76c30c5f5507ccb08',
    messagingSenderId: remitente,
    projectId: proyecto,
    storageBucket: bucket,
    iosBundleId: 'com.nickname.generatorff',
  );

  /// Opciones para la plataforma actual, o null si no hay.
  static FirebaseOptions? get actual => paraPlataforma(defaultTargetPlatform);

  @visibleForTesting
  static FirebaseOptions? paraPlataforma(TargetPlatform plataforma) {
    if (kIsWeb) return null;
    final opciones = switch (plataforma) {
      TargetPlatform.android => android,
      TargetPlatform.iOS => ios,
      _ => null,
    };
    return (opciones != null && estaConfigurada(opciones)) ? opciones : null;
  }

  @visibleForTesting
  static bool estaConfigurada(FirebaseOptions opciones) =>
      opciones.apiKey.isNotEmpty &&
      opciones.appId.isNotEmpty &&
      opciones.projectId.isNotEmpty &&
      opciones.messagingSenderId.isNotEmpty;
}
