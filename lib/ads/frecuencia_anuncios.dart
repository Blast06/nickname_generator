import 'package:shared_preferences/shared_preferences.dart';

import 'anuncios_config.dart';

/// Decide si toca mostrar el anuncio de apertura: desde la primera vez que se
/// abre la app, con un descanso de [AnunciosConfig.descansoAppOpen].
///
/// Es distinto de las otras apps de Julio (días 2, 4, 6...) por los datos de
/// AdMob del 2026-12-31: este anuncio es cerca del 90 % del ingreso y la gente
/// abre la app 1.35 veces por semana, así que esperar a la segunda apertura
/// dejaría sin anuncio a la mayoría. El descanso evita que salga otro al
/// copiar un nombre, ir al juego y volver.
class FrecuenciaAnuncios {
  FrecuenciaAnuncios(
    this._prefs, {
    DateTime Function()? reloj,
    this.forzar = false,
  }) : _reloj = reloj ?? DateTime.now;

  final SharedPreferences _prefs;
  final DateTime Function() _reloj;

  /// Solo en desarrollo: anuncio en cada apertura.
  final bool forzar;

  static const _kUltimoMostrado = 'anuncios_ultimo_mostrado';

  bool get tocaAnuncio =>
      forzar || !_salioHaceMenosDe(AnunciosConfig.descansoAppOpen);

  /// Acaba de salir un anuncio. Lo usa la reseña para no pedirla justo
  /// después (lib/resenas/).
  bool get anuncioReciente => _salioHaceMenosDe(AnunciosConfig.margenResena);

  /// Se marca cuando el anuncio realmente apareció en pantalla (impresión),
  /// no cuando se pidió: si la carga falla, sigue tocando.
  Future<void> marcarMostrado() =>
      _prefs.setString(_kUltimoMostrado, _reloj().toIso8601String());

  bool _salioHaceMenosDe(Duration margen) {
    final ultimo = DateTime.tryParse(_prefs.getString(_kUltimoMostrado) ?? '');
    // abs(): si alguien atrasa el reloj, no se queda sin anuncios para siempre.
    return ultimo != null && _reloj().difference(ultimo).abs() < margen;
  }
}
