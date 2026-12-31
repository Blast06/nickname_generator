import 'package:flutter/foundation.dart';

/// Lo que la app necesita de un servicio de reporte de fallos (Crashlytics u
/// otro). Así la conexión de los manejadores se prueba sin Firebase.
abstract class ReceptorFallos {
  /// Error de Dart que nadie atrapó (código asíncrono, plugins, etc.).
  Future<void> registrar(Object error, StackTrace pila, {required bool fatal});

  /// Error que reporta el propio framework de Flutter (build, layout, pintado).
  Future<void> registrarFlutter(
    FlutterErrorDetails detalles, {
    required bool fatal,
  });
}

/// Conecta los manejadores globales de errores de Flutter y de Dart con un
/// [ReceptorFallos].
///
/// No cambia lo que ya hacía la app: el manejador anterior de
/// [FlutterError.onError] se sigue llamando (en debug imprime el error en la
/// consola como siempre).
class ReporteFallos {
  ReporteFallos._();

  /// Instala los manejadores y devuelve una función que deja todo como
  /// estaba (la usan las pruebas).
  static VoidCallback instalar(
    ReceptorFallos receptor, {
    @visibleForTesting PlatformDispatcher? plataforma,
  }) {
    final despachador = plataforma ?? PlatformDispatcher.instance;
    final flutterAnterior = FlutterError.onError;
    final plataformaAnterior = despachador.onError;

    FlutterError.onError = (detalles) {
      receptor.registrarFlutter(detalles, fatal: true);
      flutterAnterior?.call(detalles);
    };
    despachador.onError = (error, pila) {
      receptor.registrar(error, pila, fatal: true);
      // true = error manejado: el motor no lo vuelve a reportar.
      return true;
    };

    return () {
      FlutterError.onError = flutterAnterior;
      despachador.onError = plataformaAnterior;
    };
  }
}
