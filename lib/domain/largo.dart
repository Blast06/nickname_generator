/// Cuánto ocupa un nombre en Free Fire.
///
/// El juego acepta de 3 a 12. Las letras de adorno (𝓐, 𝕬…) y la mayoría de los
/// emojis ocupan 2, igual que en `String.length` (unidades UTF-16). Es una
/// estimación prudente, no una regla publicada por Garena: el juego además
/// puede rechazar algún símbolo por su cuenta.
abstract final class Largo {
  static const minimo = 3;
  static const maximo = 12;

  static int de(String nombre) => nombre.length;

  static bool cabe(String nombre) {
    final n = de(nombre);
    return n >= minimo && n <= maximo;
  }
}

/// Hangul Filler: se ve vacío y no cuenta como espacio normal.
const espacioInvisible = '\u3164';
