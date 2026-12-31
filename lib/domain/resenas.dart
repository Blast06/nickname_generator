/// Cuándo pedir la reseña de la tienda (lógica pura, con pruebas).
/// 1. Solo justo después de copiar un nombre: la persona ya tiene lo que vino
///    a buscar.
/// 2. Desde el nombre copiado número [minCopias]. Sirve ya el primer día: esta
///    app se abre pocas veces.
/// 3. Nunca justo después de un anuncio de apertura.
/// 4. Máximo [maxPorAno] veces en 365 días, separadas [diasEntrePedidos] días.
abstract final class ReglasResenas {
  static const minCopias = 3;
  static const maxPorAno = 3;
  static const diasEntrePedidos = 120;

  static bool pedir({
    required int copias,
    required bool anuncioReciente,
    required List<DateTime> pedidas,
    required DateTime hoy,
  }) {
    if (copias < minCopias || anuncioReciente) return false;
    final dias = [for (final p in pedidas) hoy.difference(p).inDays];
    if (dias.where((d) => d < 365).length >= maxPorAno) return false;
    return dias.every((d) => d >= diasEntrePedidos);
  }
}
