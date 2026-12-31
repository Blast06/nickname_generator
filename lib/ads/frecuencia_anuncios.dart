import 'package:shared_preferences/shared_preferences.dart';

import 'anuncios_config.dart';

/// Decide si hoy toca mostrar un anuncio.
///
/// Se cuentan los DÍAS EN QUE SE USA la app (no los días del calendario).
/// Si alguien la abre el lunes y luego el jueves, el jueves es su día 2.
///
///   día de uso:  1    2    3    4    5    6 ...
///   anuncio:     no   sí   no   sí   no   sí
///
/// En un día que toca, sale como máximo un anuncio (en la primera apertura o
/// regreso a la app en que haya uno listo). Por qué así:
/// * Google recomienda no mostrar App Open hasta que la persona haya usado la
///   app varias veces; el día 1 queda limpio para que conozca la app.
/// * Es la misma regla de las otras apps de Julio. El banner de la pantalla de
///   crear va aparte (lib/ads/banner_crear.dart).
class FrecuenciaAnuncios {
  FrecuenciaAnuncios(
    this._prefs, {
    DateTime Function()? reloj,
    this.forzar = false,
    this.primerDia = AnunciosConfig.primerDiaConAnuncio,
    this.cadaDias = AnunciosConfig.cadaCuantosDias,
  }) : _reloj = reloj ?? DateTime.now;

  final SharedPreferences _prefs;
  final DateTime Function() _reloj;

  /// Solo en desarrollo: anuncio en cada apertura.
  final bool forzar;
  final int primerDia;
  final int cadaDias;

  static const _kDiasDeUso = 'anuncios_dias_de_uso';
  static const _kUltimoDiaContado = 'anuncios_ultimo_dia_contado';
  static const _kUltimoDiaMostrado = 'anuncios_ultimo_dia_mostrado';

  /// Lo escribe la compra "Sin anuncios" (lib/compras/).
  static const kSinAnuncios = 'sin_anuncios_activo';

  String get _hoy {
    final d = _reloj();
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }

  int get diasDeUso => _prefs.getInt(_kDiasDeUso) ?? 0;

  /// Se llama en cada arranque y en cada regreso a la app. Solo suma la
  /// primera vez de cada día, así que llamarla de más no cambia nada.
  Future<void> registrarUso() async {
    final hoy = _hoy;
    if (_prefs.getString(_kUltimoDiaContado) == hoy) return;
    await _prefs.setInt(_kDiasDeUso, diasDeUso + 1);
    await _prefs.setString(_kUltimoDiaContado, hoy);
  }

  bool get esDiaDeAnuncio {
    final n = diasDeUso;
    return n >= primerDia && (n - primerDia) % cadaDias == 0;
  }

  bool get yaSeMostroHoy => _prefs.getString(_kUltimoDiaMostrado) == _hoy;

  /// La persona compró "Sin anuncios": no se muestra ninguno, nunca.
  bool get sinAnuncios => _prefs.getBool(kSinAnuncios) ?? false;

  /// Hoy es un día con anuncio: ya salió uno o todavía puede salir. Con la
  /// compra "Sin anuncios" nunca lo es. Lo usa la reseña para no caer el
  /// mismo día que un anuncio (lib/resenas/).
  bool get diaConAnuncio => !sinAnuncios && (esDiaDeAnuncio || yaSeMostroHoy);

  /// ¿Hace falta un anuncio ahora mismo?
  bool get tocaAnuncio =>
      !sinAnuncios && (forzar || (esDiaDeAnuncio && !yaSeMostroHoy));

  /// Se marca cuando el anuncio realmente apareció en pantalla (impresión),
  /// no cuando se pidió: si la carga falla, el día no se "gasta".
  Future<void> marcarMostrado() => _prefs.setString(_kUltimoDiaMostrado, _hoy);
}
