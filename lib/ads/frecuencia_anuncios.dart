import 'package:shared_preferences/shared_preferences.dart';

import 'anuncios_config.dart';

/// Decide si toca mostrar el anuncio de apertura.
///
/// * La primera vez que alguien abre la app no sale, para que la conozca.
///   Google también recomienda esperar.
/// * Desde la segunda apertura sale uno, como máximo uno al día.
///
/// Es más frecuente que en las otras apps de Julio (días 2, 4, 6...): esta se
/// abre pocas veces y no tiene compra. El banner de Crear va aparte
/// (lib/ads/banner_crear.dart).
class FrecuenciaAnuncios {
  FrecuenciaAnuncios(
    this._prefs, {
    DateTime Function()? reloj,
    this.forzar = false,
    this.primeraApertura = AnunciosConfig.primeraAperturaConAnuncio,
  }) : _reloj = reloj ?? DateTime.now;

  final SharedPreferences _prefs;
  final DateTime Function() _reloj;

  /// Solo en desarrollo: anuncio en cada apertura.
  final bool forzar;
  final int primeraApertura;

  static const _kAperturas = 'anuncios_aperturas';
  static const _kUltimaApertura = 'anuncios_ultima_apertura';
  static const _kUltimoMostrado = 'anuncios_ultimo_mostrado';

  int get aperturas => _prefs.getInt(_kAperturas) ?? 0;

  /// Arranque en frío: siempre cuenta.
  Future<void> registrarApertura() async {
    await _prefs.setInt(_kAperturas, aperturas + 1);
    await _prefs.setString(_kUltimaApertura, _reloj().toIso8601String());
  }

  /// Regreso a la app: solo cuenta si es otro día, para que copiar un nombre,
  /// ir al juego y volver no sume.
  Future<void> registrarRegreso() async {
    if (!_esHoy(_kUltimaApertura)) await registrarApertura();
  }

  bool get yaSeMostroHoy => _esHoy(_kUltimoMostrado);

  bool get tocaAnuncio =>
      forzar || (aperturas >= primeraApertura && !yaSeMostroHoy);

  /// Acaba de salir un anuncio. Lo usa la reseña para no pedirla justo
  /// después (lib/resenas/).
  bool get anuncioReciente {
    final ultimo = _fecha(_kUltimoMostrado);
    return ultimo != null &&
        _reloj().difference(ultimo).abs() < AnunciosConfig.margenResena;
  }

  /// Se marca cuando el anuncio realmente apareció en pantalla (impresión),
  /// no cuando se pidió: si la carga falla, el día no se "gasta".
  Future<void> marcarMostrado() =>
      _prefs.setString(_kUltimoMostrado, _reloj().toIso8601String());

  DateTime? _fecha(String clave) =>
      DateTime.tryParse(_prefs.getString(clave) ?? '');

  bool _esHoy(String clave) {
    final f = _fecha(clave);
    final hoy = _reloj();
    return f != null &&
        f.year == hoy.year &&
        f.month == hoy.month &&
        f.day == hoy.day;
  }
}
