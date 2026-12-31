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

  /// Simula abrir la app ese día; si toca, simula que el anuncio se mostró.
  Future<bool> abrirDia(DateTime dia) async {
    ahora = dia;
    await frecuencia.registrarUso();
    final toca = frecuencia.tocaAnuncio;
    if (toca) await frecuencia.marcarMostrado();
    return toca;
  }

  test('el día 1 de uso no hay anuncio', () async {
    expect(await abrirDia(DateTime(2026, 11, 1)), isFalse);
    expect(frecuencia.diasDeUso, 1);
  });

  test('anuncio en los días de uso 2, 4 y 6', () async {
    final resultados = <bool>[];
    for (var d = 1; d <= 6; d++) {
      resultados.add(await abrirDia(DateTime(2026, 11, d)));
    }
    expect(resultados, [false, true, false, true, false, true]);
  });

  test('cuenta días de uso, no días del calendario', () async {
    expect(await abrirDia(DateTime(2026, 11, 1)), isFalse);
    // Vuelve una semana después: es su día de uso 2.
    expect(await abrirDia(DateTime(2026, 11, 8)), isTrue);
  });

  test('como máximo un anuncio por día', () async {
    await abrirDia(DateTime(2026, 11, 1));
    expect(await abrirDia(DateTime(2026, 11, 2, 8)), isTrue);
    // Segunda y tercera apertura del mismo día.
    expect(await abrirDia(DateTime(2026, 11, 2, 13)), isFalse);
    expect(await abrirDia(DateTime(2026, 11, 2, 21)), isFalse);
    expect(frecuencia.diasDeUso, 2);
  });

  test('si el anuncio no se mostró, el día no se gasta', () async {
    await abrirDia(DateTime(2026, 11, 1));
    ahora = DateTime(2026, 11, 2, 8);
    await frecuencia.registrarUso();
    expect(frecuencia.tocaAnuncio, isTrue);
    // No hubo impresión (falló la carga). En el siguiente regreso sigue tocando.
    ahora = DateTime(2026, 11, 2, 12);
    await frecuencia.registrarUso();
    expect(frecuencia.tocaAnuncio, isTrue);
  });

  test('forzar muestra anuncio siempre (solo desarrollo)', () async {
    final forzada = FrecuenciaAnuncios(prefs, reloj: () => ahora, forzar: true);
    await forzada.registrarUso();
    expect(forzada.tocaAnuncio, isTrue);
  });

  test('con la compra "Sin anuncios" no hay anuncios, ni forzados', () async {
    await prefs.setBool(FrecuenciaAnuncios.kSinAnuncios, true);
    expect(await abrirDia(DateTime(2026, 11, 1)), isFalse);
    expect(await abrirDia(DateTime(2026, 11, 2)), isFalse);
    final forzada = FrecuenciaAnuncios(prefs, reloj: () => ahora, forzar: true);
    expect(forzada.tocaAnuncio, isFalse);
  });
}
