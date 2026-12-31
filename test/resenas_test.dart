import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:nickname_generator/ads/frecuencia_anuncios.dart';
import 'package:nickname_generator/resenas/servicio_resenas.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Tienda implements InAppReview {
  int pedidos = 0;
  bool disponible = true;
  String? ficha;

  @override
  Future<bool> isAvailable() async => disponible;

  @override
  Future<void> requestReview() async => pedidos++;

  @override
  Future<void> openStoreListing({
    String? appStoreId,
    String? microsoftStoreId,
  }) async => ficha = appStoreId;
}

void main() {
  late DateTime ahora;
  late _Tienda tienda;
  late FrecuenciaAnuncios frecuencia;
  late ServicioResenas resenas;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    ahora = DateTime(2027, 1, 1, 9);
    tienda = _Tienda();
    frecuencia = FrecuenciaAnuncios(prefs, reloj: () => ahora);
    resenas = ServicioResenas(
      prefs,
      frecuencia: frecuencia,
      tienda: tienda,
      reloj: () => ahora,
    );
  });

  test(
    'se pide al tercer nombre copiado y no vuelve a salir enseguida',
    () async {
      for (var copias = 1; copias <= 6; copias++) {
        await resenas.alCopiar(copias);
        expect(tienda.pedidos, copias < 3 ? 0 : 1);
      }
      ahora = ahora.add(const Duration(days: 120));
      await resenas.alCopiar(7);
      expect(tienda.pedidos, 2);
    },
  );

  test('justo después de un anuncio espera, y luego sí la pide', () async {
    await frecuencia.marcarMostrado();
    await resenas.alCopiar(3);
    expect(tienda.pedidos, 0);
    ahora = ahora.add(const Duration(seconds: 40));
    await resenas.alCopiar(4);
    expect(tienda.pedidos, 1);
  });

  test('si la tienda no está disponible, no se gasta el intento', () async {
    tienda.disponible = false;
    await resenas.alCopiar(3);
    expect(resenas.pedidas, isEmpty);
  });

  test('el botón de Ajustes abre la ficha de esta app', () async {
    await resenas.abrirFicha();
    expect(tienda.ficha, '1564200000');
  });
}
