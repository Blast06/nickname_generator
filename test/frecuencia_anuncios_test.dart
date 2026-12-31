import 'package:flutter_test/flutter_test.dart';
import 'package:nickname_generator/ads/frecuencia_anuncios.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late DateTime ahora;
  late FrecuenciaAnuncios frecuencia;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    ahora = DateTime(2026, 11, 1, 9);
    frecuencia = FrecuenciaAnuncios(prefs, reloj: () => ahora);
  });

  /// Simula abrir la app; si toca, simula que el anuncio se mostró.
  Future<bool> abrir(DateTime cuando) async {
    ahora = cuando;
    await frecuencia.registrarApertura();
    final toca = frecuencia.tocaAnuncio;
    if (toca) await frecuencia.marcarMostrado();
    return toca;
  }

  test('la primera vez no hay anuncio; la segunda sí, aunque sea el mismo '
      'día', () async {
    expect(await abrir(DateTime(2026, 11, 1, 9)), isFalse);
    expect(await abrir(DateTime(2026, 11, 1, 10)), isTrue);
  });

  test('como máximo un anuncio por día, y vuelve al día siguiente', () async {
    await abrir(DateTime(2026, 11, 1));
    expect(await abrir(DateTime(2026, 11, 2, 8)), isTrue);
    expect(await abrir(DateTime(2026, 11, 2, 21)), isFalse);
    expect(await abrir(DateTime(2026, 11, 3, 8)), isTrue);
  });

  test('ir al juego y volver no cuenta como abrir; otro día sí', () async {
    await abrir(DateTime(2026, 11, 1, 9));
    ahora = DateTime(2026, 11, 1, 9, 5);
    await frecuencia.registrarRegreso();
    expect(frecuencia.tocaAnuncio, isFalse);
    ahora = DateTime(2026, 11, 2, 9);
    await frecuencia.registrarRegreso();
    expect(frecuencia.tocaAnuncio, isTrue);
  });

  test('si el anuncio no se mostró, sigue tocando', () async {
    await abrir(DateTime(2026, 11, 1));
    ahora = DateTime(2026, 11, 2, 8);
    await frecuencia.registrarApertura();
    expect(frecuencia.tocaAnuncio, isTrue);
    ahora = DateTime(2026, 11, 2, 12);
    await frecuencia.registrarRegreso();
    expect(frecuencia.tocaAnuncio, isTrue);
  });

  test('la reseña espera 10 minutos después del anuncio', () async {
    expect(frecuencia.anuncioReciente, isFalse);
    await abrir(DateTime(2026, 11, 1, 9));
    await abrir(DateTime(2026, 11, 1, 10));
    ahora = DateTime(2026, 11, 1, 10, 9);
    expect(frecuencia.anuncioReciente, isTrue);
    ahora = DateTime(2026, 11, 1, 10, 10);
    expect(frecuencia.anuncioReciente, isFalse);
  });

  test('forzar muestra anuncio siempre (solo desarrollo)', () async {
    final forzada = FrecuenciaAnuncios(prefs, reloj: () => ahora, forzar: true);
    await forzada.registrarApertura();
    expect(forzada.tocaAnuncio, isTrue);
  });
}
