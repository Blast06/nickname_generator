import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'opciones_firebase.dart';
import 'reporte_fallos.dart';

/// [ReceptorFallos] que manda los fallos a Firebase Crashlytics.
class ReceptorCrashlytics implements ReceptorFallos {
  ReceptorCrashlytics(this._crashlytics);

  final FirebaseCrashlytics _crashlytics;

  @override
  Future<void> registrar(
    Object error,
    StackTrace pila, {
    required bool fatal,
  }) => _crashlytics.recordError(error, pila, fatal: fatal);

  @override
  Future<void> registrarFlutter(
    FlutterErrorDetails detalles, {
    required bool fatal,
  }) => fatal
      ? _crashlytics.recordFlutterFatalError(detalles)
      : _crashlytics.recordFlutterError(detalles);
}

/// Arranca Firebase y Crashlytics antes de `runApp`.
///
/// * Solo reporta en builds release (tienda, TestFlight y prueba interna).
///   En debug y profile queda apagado para no llenar la consola de fallos
///   de desarrollo.
/// * Si el proyecto de Firebase no está configurado o algo falla, la app
///   abre igual: el reporte de fallos nunca debe impedir que arranque.
/// * No se manda nada que identifique a la persona: sin ID de usuario, sin
///   claves personalizadas y sin Google Analytics.
Future<void> iniciarReporteFallos() async {
  final opciones = OpcionesFirebase.actual;
  if (opciones == null) return;
  try {
    await Firebase.initializeApp(options: opciones);
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(kReleaseMode);
    if (kReleaseMode) ReporteFallos.instalar(ReceptorCrashlytics(crashlytics));
  } catch (error) {
    debugPrint('Reporte de fallos no disponible: $error');
  }
}
