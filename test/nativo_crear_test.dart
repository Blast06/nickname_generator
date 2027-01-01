import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:nickname_generator/ads/nativo_crear.dart';
import 'package:nickname_generator/app/textos.dart';
import 'package:nickname_generator/data/guardados_repository.dart';
import 'package:nickname_generator/modules/crear/crear_page.dart';
import 'package:nickname_generator/modules/crear_controller.dart';
import 'package:nickname_generator/modules/guardados_controller.dart';
import 'package:nickname_generator/widgets/fila_nick.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NativoFalso extends GetxService implements NativoCrear {
  final cargado = false.obs;

  @override
  void iniciar() {}

  @override
  Widget? get vista => cargado.value ? const Placeholder() : null;
}

void main() {
  late _NativoFalso nativo;

  Future<void> abrir(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1179, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    nativo = _NativoFalso();
    Get
      ..put<NativoCrear>(nativo)
      ..put(GuardadosController(GuardadosRepository(prefs)))
      ..put(CrearController());
    await tester.pumpWidget(
      GetMaterialApp(
        translations: Textos(),
        locale: const Locale('es'),
        home: const Scaffold(body: CrearPage()),
      ),
    );
  }

  Future<void> escribir(WidgetTester tester, String texto) async {
    await tester.enterText(find.byType(TextField), texto);
    await tester.pumpAndSettle();
  }

  final tarjeta = find.byType(TarjetaAnuncio);

  testWidgets('sale después del quinto nombre, separado y con etiqueta', (
    tester,
  ) async {
    await abrir(tester);
    nativo.cargado.value = true;
    await escribir(tester, 'Lobo');
    expect(find.text('Anuncio'), findsOneWidget);

    final caja = tester.getRect(find.byType(Placeholder));
    final filas = [
      for (final e in find.byType(FilaNick).evaluate())
        tester.getRect(find.byWidget(e.widget)),
    ];
    expect(filas.where((f) => f.bottom <= caja.top).length, 5);
    final sexta = filas.firstWhere((f) => f.top >= caja.bottom);
    expect(caja.top - filas[4].bottom, greaterThanOrEqualTo(16));
    expect(sexta.top - caja.bottom, greaterThanOrEqualTo(16));

    // Ningún nombre se pierde por el anuncio.
    final c = Get.find<CrearController>();
    final sexto = c.vistaEstilo(c.estilosVisibles[5]);
    expect(tester.widget<FilaNick>(find.byType(FilaNick).at(5)).nick, sexto);
  });

  testWidgets('si carga tarde no mueve la lista; espera al cambio de sección', (
    tester,
  ) async {
    await abrir(tester);
    await escribir(tester, 'Lobo');
    nativo.cargado.value = true;
    await tester.pumpAndSettle();
    expect(tarjeta, findsNothing);
    await escribir(tester, 'Lobos');
    expect(tarjeta, findsNothing);

    await tester.tap(find.text('Adornos'));
    await tester.pumpAndSettle();
    expect(tarjeta, findsOneWidget);

    // Venció: sale de la lista.
    nativo.cargado.value = false;
    await tester.pumpAndSettle();
    expect(tarjeta, findsNothing);

    // El que lo reemplaza tampoco entra de golpe.
    nativo.cargado.value = true;
    await tester.pumpAndSettle();
    expect(tarjeta, findsNothing);
  });

  testWidgets('no sale con la lista vacía ni con pocos nombres', (
    tester,
  ) async {
    await abrir(tester);
    nativo.cargado.value = true;
    await tester.pumpAndSettle();
    expect(tarjeta, findsNothing);
    await escribir(tester, 'NombreDemasiadoLargo');
    expect(tarjeta, findsNothing);
  });
}
