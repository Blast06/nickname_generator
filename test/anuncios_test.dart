import 'package:flutter_test/flutter_test.dart';
import 'package:nickname_generator/ads/anuncios_config.dart';

void main() {
  const real = 'ca-app-pub-4473546092325949/';
  const prueba = 'ca-app-pub-3940256099942544/';

  test('los bloques reales solo salen en release sin ANUNCIOS_PRUEBA', () {
    final vistos = <String>{};
    for (final b in [AnunciosConfig.appOpen, AnunciosConfig.banner]) {
      for (final ios in [true, false]) {
        String id({required bool release, bool pr = false}) =>
            b.elegir(esIos: ios, esRelease: release, anunciosPrueba: pr);
        expect(id(release: true), startsWith(real));
        expect(id(release: false), startsWith(prueba));
        expect(id(release: true, pr: true), startsWith(prueba));
        vistos
          ..add(id(release: true))
          ..add(id(release: false));
      }
    }
    expect(vistos.length, 8, reason: 'ningún ID repetido');
  });
}
