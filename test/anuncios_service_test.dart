import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:nickname_generator/ads/anuncios_service.dart';
import 'package:nickname_generator/ads/app_open_ad_manager.dart';
import 'package:nickname_generator/ads/consentimiento_anuncios.dart';
import 'package:nickname_generator/ads/frecuencia_anuncios.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Consentimiento extends ConsentimientoAnuncios {
  Completer<bool> respuesta = Completer()..complete(true);

  @override
  Future<bool> reunir() => respuesta.future;
}

class _Manager extends AppOpenAdManager {
  _Manager() : super(adUnitId: 'prueba', necesitaAnuncio: () => true);

  int cargas = 0;
  int mostrados = 0;
  bool listo = false;
  bool cargaBien = true;

  @override
  bool get disponible => listo;

  @override
  void cargar() {
    if (listo) return;
    cargas++;
    listo = cargaBien;
  }

  @override
  Future<bool> esperarCarga(Duration maximo) async => listo;

  @override
  Future<bool> mostrar({void Function()? alMostrarse}) async {
    listo = false;
    mostrados++;
    alMostrarse?.call();
    return true;
  }
}

void main() {
  late DateTime ahora;
  late _Consentimiento consentimiento;
  late _Manager manager;
  late StreamController<AppState> estados;
  late AnunciosService servicio;
  late int iniciosSdk;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    ahora = DateTime(2027, 1, 1, 9);
    consentimiento = _Consentimiento();
    manager = _Manager();
    estados = StreamController();
    iniciosSdk = 0;
    servicio = AnunciosService(
      frecuencia: FrecuenciaAnuncios(
        await SharedPreferences.getInstance(),
        reloj: () => ahora,
      ),
      consentimiento: consentimiento,
      manager: manager,
      iniciarSdk: () async => iniciosSdk++,
      estados: estados.stream,
      reloj: () => ahora,
    );
  });

  tearDown(() {
    servicio.dispose();
    estados.close();
  });

  Future<void> volverTras(Duration tiempo) async {
    ahora = ahora.add(tiempo);
    estados
      ..add(AppState.background)
      ..add(AppState.foreground);
    await pumpEventQueue();
  }

  test('sale al abrir y no se repite al volver del juego', () async {
    await servicio.alArrancar();
    expect(manager.mostrados, 1);
    await volverTras(const Duration(minutes: 5));
    expect(manager.mostrados, 1);
    expect(manager.cargas, 1, reason: 'no se pide un anuncio que no toca');
    expect(iniciosSdk, 1);
  });

  test('sin permiso para anuncios no se toca el SDK', () async {
    consentimiento.respuesta = Completer()..complete(false);
    await servicio.alArrancar();
    await volverTras(const Duration(minutes: 5));
    expect(await servicio.prepararNativo(), isFalse);
    expect(manager.cargas, 0);
    expect(iniciosSdk, 0);
  });

  testWidgets('si los permisos tardan, entra sin anuncio y sale al volver', (
    tester,
  ) async {
    consentimiento.respuesta = Completer();
    var entro = false;
    unawaited(servicio.alArrancar().then((_) => entro = true));
    await tester.pump(const Duration(seconds: 5));
    expect(entro, isTrue);
    expect(manager.mostrados, 0);

    consentimiento.respuesta.complete(true);
    await tester.pump();
    expect(manager.cargas, 1);
    expect(manager.mostrados, 0, reason: 'nunca encima del contenido');

    estados.add(AppState.foreground);
    await tester.pump();
    expect(manager.mostrados, 1);
  });

  test('al volver de la tienda o de la política no sale anuncio', () async {
    manager.cargaBien = false;
    await servicio.alArrancar();
    manager
      ..cargaBien = true
      ..listo = true;
    servicio.ignorarProximoRegreso();
    await volverTras(const Duration(minutes: 2));
    expect(manager.mostrados, 0);
    // Solo ese regreso.
    await volverTras(const Duration(minutes: 2));
    expect(manager.mostrados, 1);
  });
}
