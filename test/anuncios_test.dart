import 'package:flutter_test/flutter_test.dart';
import 'package:nickname_generator/ads/anuncios_config.dart';

void main() {
  const real = 'ca-app-pub-4473546092325949/';
  const prueba = 'ca-app-pub-3940256099942544/';

  test('los bloques reales solo salen en release sin ANUNCIOS_PRUEBA', () {
    final vistos = <String>{};
    for (final b in [AnunciosConfig.appOpen, AnunciosConfig.nativo]) {
      for (final ios in [true, false]) {
        String id({required bool release, bool pr = false}) =>
            b.elegir(esIos: ios, esRelease: release, anunciosPrueba: pr);
        // El nativo de Android aún no existe en AdMob.
        if (b == AnunciosConfig.appOpen ||
            ios ||
            id(release: true).isNotEmpty) {
          expect(id(release: true), startsWith(real));
          vistos.add(id(release: true));
        }
        expect(id(release: false), startsWith(prueba));
        expect(id(release: true, pr: true), startsWith(prueba));
        vistos.add(id(release: false));
      }
    }
    final reales = [
      for (final b in [AnunciosConfig.appOpen, AnunciosConfig.nativo])
        for (final id in [b.android, b.ios])
          if (id.isNotEmpty) id,
    ];
    expect(vistos.length, 4 + reales.length, reason: 'ningún ID repetido');
  });
}
