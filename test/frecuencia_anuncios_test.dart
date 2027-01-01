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

  test('sale desde la primera apertura', () {
    expect(frecuencia.tocaAnuncio, isTrue);
  });

  test('después de uno, descansa 4 horas', () async {
    await frecuencia.marcarMostrado();
    ahora = DateTime(2026, 11, 1, 12, 59);
    expect(frecuencia.tocaAnuncio, isFalse);
    ahora = DateTime(2026, 11, 1, 13);
    expect(frecuencia.tocaAnuncio, isTrue);
  });

  test('atrasar el reloj no deja la app sin anuncios', () async {
    await frecuencia.marcarMostrado();
    ahora = DateTime(2025);
    expect(frecuencia.tocaAnuncio, isTrue);
  });

  test('la reseña espera 30 segundos después del anuncio', () async {
    expect(frecuencia.anuncioReciente, isFalse);
    await frecuencia.marcarMostrado();
    ahora = DateTime(2026, 11, 1, 9, 0, 29);
    expect(frecuencia.anuncioReciente, isTrue);
    ahora = DateTime(2026, 11, 1, 9, 0, 30);
    expect(frecuencia.anuncioReciente, isFalse);
  });

  test('forzar muestra anuncio siempre (solo desarrollo)', () async {
    final forzada = FrecuenciaAnuncios(prefs, reloj: () => ahora, forzar: true);
    await forzada.marcarMostrado();
    expect(forzada.tocaAnuncio, isTrue);
  });
}
