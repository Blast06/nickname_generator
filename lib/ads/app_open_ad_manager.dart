import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'anuncios_config.dart';

/// Carga, guarda y muestra UN anuncio App Open, siguiendo la guía oficial de
/// AdMob para Flutter, con estos ajustes para no sobrecargar el SDK:
///
/// 1. Una sola petición a la vez. Si ya hay una carga en curso o un anuncio
///    válido guardado, [cargar] no hace nada. Pedir anuncios repetidos baja
///    la tasa de visualización (show rate) y AdMob termina sirviendo
///    anuncios peores a apps que piden mucho y muestran poco.
///
/// 2. Caché con vencimiento. El anuncio cargado se guarda y se reutiliza
///    hasta que se muestre. Google indica que vence a las 4 horas: antes de
///    mostrarlo se revisa la hora de carga y, si venció, se descarta.
///
/// 3. Reintento con espera creciente. Si la carga falla (sin red, sin
///    inventario), se reintenta a los 15 s, 30 s y 60 s, y solo si todavía
///    hace falta un anuncio. Nunca en un ciclo inmediato.
///
/// 4. Sin precarga automática después de mostrar. La guía oficial vuelve a
///    cargar al cerrar el anuncio, pero aquí el siguiente anuncio no hace
///    falta hasta otro día de uso, y uno cargado ahora vencería en 4 horas sin
///    usarse. Esa petición desperdiciada solo bajaría el show rate. Quien usa
///    el manager decide cuándo hace falta otro (ver [necesitaAnuncio]).
class AppOpenAdManager {
  AppOpenAdManager({
    required this.adUnitId,
    required this.necesitaAnuncio,
    this.vigencia = AnunciosConfig.vigenciaAnuncio,
    DateTime Function()? reloj,
  }) : _reloj = reloj ?? DateTime.now;

  final String adUnitId;

  /// Se consulta antes de cada reintento: si ya no hace falta un anuncio
  /// (por ejemplo, ya se mostró el de hoy), no se vuelve a pedir.
  final bool Function() necesitaAnuncio;
  final Duration vigencia;
  final DateTime Function() _reloj;

  AppOpenAd? _anuncio;
  DateTime? _cargadoEn;
  bool _cargando = false;
  bool _mostrando = false;
  int _fallos = 0;
  Timer? _reintento;
  Completer<bool>? _esperandoCarga;

  bool get mostrando => _mostrando;

  /// Hay un anuncio cargado y todavía vigente.
  bool get disponible =>
      _anuncio != null &&
      _cargadoEn != null &&
      _reloj().difference(_cargadoEn!) < vigencia;

  void cargar() {
    _descartarSiVencio();
    if (_cargando || _anuncio != null) return;
    _cargando = true;
    _reintento?.cancel();

    AppOpenAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _anuncio = ad;
          _cargadoEn = _reloj();
          _cargando = false;
          _fallos = 0;
          _terminarEspera(true);
        },
        onAdFailedToLoad: (error) {
          debugPrint('App Open no cargó: ${error.code} ${error.message}');
          _cargando = false;
          _fallos++;
          _terminarEspera(false);
          _programarReintento();
        },
      ),
    );
  }

  /// Espera a que termine la carga en curso, como máximo [maximo].
  /// Devuelve true si al final hay un anuncio listo.
  Future<bool> esperarCarga(Duration maximo) async {
    if (disponible) return true;
    if (!_cargando) return false;
    final espera = _esperandoCarga ??= Completer<bool>();
    return espera.future.timeout(maximo, onTimeout: () => false);
  }

  /// Muestra el anuncio si hay uno vigente. El Future termina cuando la
  /// persona lo cierra (true) o si no se pudo mostrar (false).
  /// [alMostrarse] se llama en la impresión real.
  Future<bool> mostrar({VoidCallback? alMostrarse}) {
    if (_mostrando) return Future.value(false);
    _descartarSiVencio();
    final anuncio = _anuncio;
    if (anuncio == null) return Future.value(false);

    // El anuncio se saca de la caché antes de mostrarlo: un App Open se
    // muestra una sola vez.
    _anuncio = null;
    _cargadoEn = null;
    _mostrando = true;

    final cerrado = Completer<bool>();
    anuncio.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) => alMostrarse?.call(),
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('App Open no se mostró: ${error.code} ${error.message}');
        _mostrando = false;
        ad.dispose();
        if (!cerrado.isCompleted) cerrado.complete(false);
      },
      onAdDismissedFullScreenContent: (ad) {
        _mostrando = false;
        ad.dispose();
        if (!cerrado.isCompleted) cerrado.complete(true);
      },
    );
    anuncio.show();
    return cerrado.future;
  }

  void _descartarSiVencio() {
    if (_anuncio != null && !disponible) {
      _anuncio!.dispose();
      _anuncio = null;
      _cargadoEn = null;
    }
  }

  void _programarReintento() {
    if (_fallos > AnunciosConfig.maxReintentos) return;
    final espera = Duration(seconds: 15 * (1 << (_fallos - 1)));
    _reintento?.cancel();
    _reintento = Timer(espera, () {
      if (necesitaAnuncio()) cargar();
    });
  }

  void _terminarEspera(bool listo) {
    final espera = _esperandoCarga;
    _esperandoCarga = null;
    if (espera != null && !espera.isCompleted) espera.complete(listo);
  }

  void dispose() {
    _reintento?.cancel();
    _anuncio?.dispose();
    _anuncio = null;
  }
}
