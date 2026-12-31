import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:nickname_generator/app/app.dart';
import 'package:nickname_generator/app/textos.dart';
import 'package:nickname_generator/data/guardados_repository.dart';
import 'package:nickname_generator/domain/largo.dart';
import 'package:nickname_generator/modules/crear_controller.dart';
import 'package:nickname_generator/modules/guardados_controller.dart';
import 'package:nickname_generator/widgets/fila_nick.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  String? portapapeles;

  Future<void> abrir(WidgetTester tester, {String idioma = 'es'}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (m) async {
        if (m.method == 'Clipboard.setData') {
          portapapeles = (m.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await tester.pumpWidget(
      NicknamesApp(
        guardados: GuardadosRepository(prefs),
        idioma: Locale(idioma),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('los tres idiomas tienen las mismas claves', () {
    final claves = Textos.idiomas['es']!.keys.toSet();
    for (final t in Textos.idiomas.values) {
      expect(t.keys.toSet(), claves);
      expect(t.values.any((v) => v.trim().isEmpty), isFalse);
    }
  });

  testWidgets('escribir, elegir letras y copiar', (tester) async {
    await abrir(tester);
    expect(find.text('Escribe tu nombre'), findsWidgets);
    await tester.enterText(find.byType(TextField), 'Lobo');
    await tester.pumpAndSettle();

    await tester.tap(find.text('𝓛𝓸𝓫𝓸'));
    await tester.pumpAndSettle();
    expect(Get.find<CrearController>().resultado, '𝓛𝓸𝓫𝓸');
    expect(find.text('Cabe en FF'), findsOneWidget);

    await tester.tap(find.text('Copiar'));
    await tester.pumpAndSettle();
    expect(portapapeles, '𝓛𝓸𝓫𝓸');
    expect(find.textContaining('¡Copiado!'), findsOneWidget);
    expect(Get.find<GuardadosController>().historial, ['𝓛𝓸𝓫𝓸']);
  });

  testWidgets('el filtro solo deja los que caben y se puede apagar', (
    tester,
  ) async {
    await abrir(tester);
    final c = Get.find<CrearController>();
    await tester.enterText(find.byType(TextField), 'Guerrero');
    await tester.pumpAndSettle();
    expect(c.estilosVisibles.map(c.vistaEstilo).every(Largo.cabe), isTrue);
    final antes = c.estilosVisibles.length;

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(c.estilosVisibles.length, greaterThan(antes));

    await tester.tap(find.byType(Switch));
    await tester.enterText(find.byType(TextField), 'NombreDemasiadoLargo');
    await tester.pumpAndSettle();
    expect(find.text('Muy largo para FF'), findsOneWidget);
    expect(find.textContaining('Ninguno cabe'), findsOneWidget);
  });

  testWidgets('símbolos en el cursor y espacios invisibles', (tester) async {
    await abrir(tester);
    final c = Get.find<CrearController>();
    await tester.enterText(find.byType(TextField), 'El Rey');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Usar invisibles'));
    await tester.pumpAndSettle();
    expect(c.texto.value, 'El${espacioInvisible}Rey');

    await tester.tap(find.text('Símbolos'));
    await tester.pumpAndSettle();
    c.campo.selection = const TextSelection.collapsed(offset: 0);
    await tester.tap(find.text('亗'));
    await tester.pumpAndSettle();
    expect(c.texto.value, '亗El${espacioInvisible}Rey');
  });

  testWidgets('ideas: editar lleva a Crear; favoritos se guardan', (
    tester,
  ) async {
    await abrir(tester);
    await tester.tap(find.text('Ideas'));
    await tester.pumpAndSettle();
    final fila = tester.widget<FilaNick>(find.byType(FilaNick).first);
    await tester.tap(find.byTooltip('Guardar en favoritos').first);
    await tester.pumpAndSettle();
    expect(Get.find<GuardadosController>().favoritos, [fila.nick]);

    await tester.tap(find.byTooltip('Editar').first);
    await tester.pumpAndSettle();
    expect(find.text('Copiar'), findsOneWidget);
    expect(Get.find<CrearController>().vacio, isFalse);
  });

  testWidgets('cabe en un teléfono chico con letra grande, en portugués', (
    tester,
  ) async {
    await abrir(tester, idioma: 'pt');
    tester.view.physicalSize = const Size(640, 1136);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.enterText(find.byType(TextField), 'NomeLongoDemais');
    await tester.pumpAndSettle();
    for (final t in ['Enfeites', 'Símbolos', 'Ideias', 'Salvos', 'Ajustes']) {
      await tester.tap(find.text(t).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: t);
    }
  });

  test('el historial guarda 50 y pone el último de primero', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final repo = GuardadosRepository(await SharedPreferences.getInstance());
    final c = GuardadosController(repo);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
    for (var i = 0; i < 60; i++) {
      await c.copiar('nick$i');
    }
    await c.copiar('nick30');
    expect(repo.historial.length, 50);
    expect(repo.historial.take(2), ['nick30', 'nick59']);
    expect(repo.copias, 61);
  });
}
