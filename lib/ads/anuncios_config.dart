import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

import 'admob_ids.dart';

/// Los bloques de un formato: los reales y los de prueba de Google.
class Bloques {
  const Bloques({
    required this.android,
    required this.ios,
    required this.pruebaAndroid,
    required this.pruebaIos,
  });

  final String android;
  final String ios;
  final String pruebaAndroid;
  final String pruebaIos;

  String elegir({
    required bool esIos,
    required bool esRelease,
    required bool anunciosPrueba,
  }) {
    if (esRelease && !anunciosPrueba) return esIos ? ios : android;
    return esIos ? pruebaIos : pruebaAndroid;
  }
}

/// Configuración central de los anuncios.
///
/// En debug y profile SIEMPRE se usan los bloques de prueba de Google: AdMob
/// suspende cuentas que ven anuncios reales durante el desarrollo. También en
/// las builds de PR, que se compilan con ANUNCIOS_PRUEBA=true.
abstract final class AnunciosConfig {
  static const appOpen = Bloques(
    android: AdmobIds.appOpenAndroid,
    ios: AdmobIds.appOpenIos,
    pruebaAndroid: 'ca-app-pub-3940256099942544/9257395921',
    pruebaIos: 'ca-app-pub-3940256099942544/5575463023',
  );

  static const nativo = Bloques(
    android: AdmobIds.nativoAndroid,
    ios: AdmobIds.nativoIos,
    pruebaAndroid: 'ca-app-pub-3940256099942544/2247696110',
    pruebaIos: 'ca-app-pub-3940256099942544/3986624511',
  );

  /// Release con anuncios de prueba.  --dart-define=ANUNCIOS_PRUEBA=true
  static const anunciosPrueba = bool.fromEnvironment('ANUNCIOS_PRUEBA');

  static String get appOpenAdUnitId => _actual(appOpen);
  static String get nativoAdUnitId => _actual(nativo);

  static String _actual(Bloques b) => b.elegir(
    esIos: Platform.isIOS,
    esRelease: kReleaseMode,
    anunciosPrueba: anunciosPrueba,
  );

  /// Teléfonos de prueba.  --dart-define=ADMOB_TEST_DEVICES=ID1,ID2
  static List<String> get dispositivosDePrueba => const String.fromEnvironment(
    'ADMOB_TEST_DEVICES',
  ).split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

  /// Anuncio en cada apertura, para probar.  --dart-define=ADS_FORZAR=true
  static bool get forzarCadaApertura =>
      !kReleaseMode && const bool.fromEnvironment('ADS_FORZAR');

  /// Simula estar en Europa.  --dart-define=UMP_DEBUG_EEA=true
  static bool get consentimientoComoEuropa =>
      !kReleaseMode && const bool.fromEnvironment('UMP_DEBUG_EEA');

  /// Tiempo mínimo entre dos anuncios de apertura.
  static const descansoAppOpen = Duration(hours: 4);

  /// Tiempo sin pedir reseña después de un anuncio de apertura. Es corto
  /// porque la sesión promedio dura 1 min 20 s.
  static const margenResena = Duration(seconds: 30);

  /// Cuánto dura una salida a la tienda o a una página web sin que el regreso
  /// cuente como volver a abrir la app.
  static const margenSalida = Duration(minutes: 10);

  /// Google: un App Open cargado vence a las 4 horas.
  static const vigenciaAnuncio = Duration(hours: 4);

  /// Un nativo cargado se cambia por otro al volver a la app después de esto.
  static const vigenciaNativo = Duration(hours: 1);

  /// El nativo va en la lista de Crear después de este número de nombres.
  static const nombresAntesDelNativo = 5;

  /// Lo máximo que la pantalla de carga espera por el anuncio.
  static const esperaMaximaArranque = Duration(seconds: 4);

  /// Reintentos por sesión, con espera de 15, 30 y 60 s.
  static const maxReintentos = 3;
}
