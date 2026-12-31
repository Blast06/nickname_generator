import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'anuncios_config.dart';
import 'app_open_ad_manager.dart';
import 'consentimiento_anuncios.dart';
import 'frecuencia_anuncios.dart';

/// Coordina consentimiento, frecuencia y el anuncio App Open.
///
/// CUÁNDO APARECE EL ANUNCIO (reglas de AdMob para App Open):
/// * Solo al abrir la app o al volver a ella. Nunca en medio de su uso.
/// * Arranque en frío: el anuncio se muestra ENCIMA de la pantalla de carga,
///   antes de que se vea el contenido. Si no llega en
///   [AnunciosConfig.esperaMaximaArranque], se entra sin anuncio y NO se
///   muestra después sobre el contenido: eso lo convertiría en un
///   intersticial no solicitado, que AdMob prohíbe.
/// * Regreso a la app (arranque en caliente): si hay un anuncio listo y
///   toca, se muestra al volver. Si no hay, se pide uno para el próximo
///   regreso.
/// * Nunca un anuncio justo después de otro.
class AnunciosService {
  AnunciosService({
    required this.frecuencia,
    ConsentimientoAnuncios? consentimiento,
    AppOpenAdManager? manager,
  }) : consentimiento = consentimiento ?? ConsentimientoAnuncios() {
    this.manager =
        manager ??
        AppOpenAdManager(
          adUnitId: AnunciosConfig.appOpenAdUnitId,
          necesitaAnuncio: () => frecuencia.tocaAnuncio,
        );
  }

  final FrecuenciaAnuncios frecuencia;
  final ConsentimientoAnuncios consentimiento;
  late final AppOpenAdManager manager;

  bool _sdkIniciado = false;
  bool _arranqueTerminado = false;
  DateTime? _ultimoCierre;
  StreamSubscription<AppState>? _suscripcion;

  /// Arranque en frío. Lo llama la pantalla de carga; cuando termina, la app
  /// muestra su contenido.
  Future<void> alArrancar() async {
    // El consentimiento se actualiza en cada arranque, aunque no toque
    // anuncio (Google lo pide así). Si no toca, no se espera: la app
    // abre al instante y el formulario, si hiciera falta, aparece encima.
    final preparacion = _preparar();

    if (frecuencia.tocaAnuncio) {
      final limite = DateTime.now().add(AnunciosConfig.esperaMaximaArranque);
      final puede = await preparacion.timeout(
        AnunciosConfig.esperaMaximaArranque,
        onTimeout: () => false,
      );
      if (puede) {
        _cargarAnuncio();
        final restante = limite.difference(DateTime.now());
        if (restante > Duration.zero && await manager.esperarCarga(restante)) {
          await _mostrar();
        }
      }
    }

    // No salió a tiempo (sin red, o la primera vez, con los permisos en
    // pantalla): queda uno listo para cuando la persona vuelva del juego.
    if (frecuencia.tocaAnuncio) {
      unawaited(
        preparacion.then((puede) {
          if (puede && frecuencia.tocaAnuncio) _cargarAnuncio();
        }),
      );
    }

    _arranqueTerminado = true;
    _escucharRegresos();
  }

  /// Consentimiento (una llamada al SDK por sesión si sale bien).
  Future<bool> _preparar() => consentimiento.reunir();

  /// El SDK se inicia solo cuando de verdad se va a pedir un anuncio.
  void _cargarAnuncio() {
    _iniciarSdk();
    manager.cargar();
  }

  /// Para el banner: true si ya hay consentimiento y el SDK está en marcha.
  Future<bool> prepararBanner() async {
    if (!await _preparar()) return false;
    _iniciarSdk();
    return true;
  }

  void _iniciarSdk() {
    if (_sdkIniciado) return;
    _sdkIniciado = true;
    final pruebas = AnunciosConfig.dispositivosDePrueba;
    if (pruebas.isNotEmpty) {
      MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(testDeviceIds: pruebas),
      );
    }
    // No se espera: según la documentación, si se pide un anuncio antes de
    // que termine la inicialización, el SDK la espera solo. Así la carga del
    // anuncio arranca lo antes posible y la pantalla de carga dura menos.
    unawaited(MobileAds.instance.initialize());
  }

  void _escucharRegresos() {
    if (_suscripcion != null) return;
    AppStateEventNotifier.startListening();
    _suscripcion = AppStateEventNotifier.appStateStream.listen(
      _alCambiarEstado,
    );
  }

  Future<void> _alCambiarEstado(AppState estado) async {
    if (estado != AppState.foreground || !_arranqueTerminado) return;
    if (manager.mostrando) return;
    // Margen tras cerrar un anuncio, para no encadenar otro (por ejemplo, si
    // el sistema reporta un "regreso" al cerrar el anuncio).
    final cierre = _ultimoCierre;
    if (cierre != null &&
        DateTime.now().difference(cierre) < const Duration(seconds: 30)) {
      return;
    }

    if (!frecuencia.tocaAnuncio) return;

    if (manager.disponible) {
      await _mostrar();
    } else if (await _preparar()) {
      _cargarAnuncio(); // Listo para el próximo regreso.
    }
  }

  Future<void> _mostrar() async {
    await manager.mostrar(alMostrarse: frecuencia.marcarMostrado);
    _ultimoCierre = DateTime.now();
  }

  // Privacidad (para Ajustes).
  Future<bool> requiereOpcionesDePrivacidad() =>
      consentimiento.requiereOpcionesDePrivacidad();

  Future<void> mostrarOpcionesDePrivacidad() =>
      consentimiento.mostrarOpcionesDePrivacidad();

  @visibleForTesting
  bool get arranqueTerminado => _arranqueTerminado;

  void dispose() {
    _suscripcion?.cancel();
    manager.dispose();
  }
}
