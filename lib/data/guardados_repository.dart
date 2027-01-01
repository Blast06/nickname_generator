import 'package:shared_preferences/shared_preferences.dart';

/// Favoritos, historial y cuántos nombres se han copiado. Todo en el teléfono.
class GuardadosRepository {
  GuardadosRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _kFavoritos = 'favoritos';
  static const _kHistorial = 'historial';
  static const _kCopias = 'nombres_copiados';
  static const maxHistorial = 50;

  List<String> get favoritos => _prefs.getStringList(_kFavoritos) ?? const [];
  List<String> get historial => _prefs.getStringList(_kHistorial) ?? const [];
  int get copias => _prefs.getInt(_kCopias) ?? 0;

  Future<void> guardarFavoritos(List<String> lista) =>
      _prefs.setStringList(_kFavoritos, lista);

  Future<void> guardarHistorial(List<String> lista) =>
      _prefs.setStringList(_kHistorial, lista.take(maxHistorial).toList());

  Future<void> contarCopia() => _prefs.setInt(_kCopias, copias + 1);
}
