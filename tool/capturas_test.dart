import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:nickname_generator/app/app.dart';
import 'package:nickname_generator/app/theme.dart';
import 'package:nickname_generator/data/guardados_repository.dart';
import 'package:nickname_generator/modules/crear_controller.dart';
import 'package:nickname_generator/widgets/fila_nick.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Capturas de las pantallas reales en build/capturas/, para revisarlas a ojo:
///   FLUTTER_ROOT=... FUENTES=a.ttf:b.ttc IDIOMA=es \
///     flutter test tool/capturas_test.dart
/// PANTALLA: teléfono (por defecto) o ipad. CUBIERTOS: archivo con los códigos
/// Unicode (hex) que tienen esas fuentes; con él se repiten las ideas hasta que
/// ninguna salga con un cuadro vacío.
/// FUENTES: archivos con los símbolos (Noto, Symbola). En el teléfono los pone
/// el sistema y pueden verse un poco distintos.
void main() {
  testWidgets('capturas', (tester) async {
    final e = Platform.environment;
    final material = '${e['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    Future<ByteData> leer(String ruta) async =>
        ByteData.sublistView(await File(ruta).readAsBytes());
    await tester.runAsync(() async {
      final roboto = FontLoader('Roboto');
      for (final p in ['Regular', 'Medium', 'Bold', 'Black']) {
        roboto.addFont(leer('$material/Roboto-$p.ttf'));
      }
      await roboto.load();
      await (FontLoader(
        'MaterialIcons',
      )..addFont(leer('$material/MaterialIcons-Regular.otf'))).load();
      final otras = <String>['Roboto'];
      for (final ruta in (e['FUENTES'] ?? '').split(':')) {
        if (ruta.isEmpty) continue;
        final nombre = 'f${otras.length}';
        await (FontLoader(nombre)..addFont(leer(ruta))).load();
        otras.add(nombre);
      }
      // ignore: invalid_use_of_visible_for_testing_member
      AppTheme.fuentes = otras;
    });
    final ipad = e['PANTALLA'] == 'ipad';
    tester.view
      ..physicalSize = ipad ? const Size(2064, 2752) : const Size(1320, 2868)
      ..devicePixelRatio = ipad ? 2 : 3
      ..padding = ipad
          ? const FakeViewPadding(top: 48, bottom: 40)
          : const FakeViewPadding(top: 186, bottom: 102);
    final cubiertos = e['CUBIERTOS'] == null
        ? null
        : File(e['CUBIERTOS']!)
              .readAsStringSync()
              .split(RegExp(r'\s+'))
              .where((h) => h.isNotEmpty)
              .map((h) => int.parse(h, radix: 16))
              .toSet();
    addTearDown(tester.view.reset);
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final clave = GlobalKey();
    Future<void> foto(String nombre) async {
      await tester.pumpAndSettle();
      final b =
          clave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final img = await b.toImage(pixelRatio: ipad ? 2 : 3);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        File(
            'build/capturas/${e['PANTALLA'] ?? 'telefono'}/'
            '${e['IDIOMA'] ?? 'es'}/$nombre.png',
          )
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    await tester.pumpWidget(
      RepaintBoundary(
        key: clave,
        child: NicknamesApp(
          guardados: GuardadosRepository(prefs),
          idioma: Locale(e['IDIOMA'] ?? 'es'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final c = Get.find<CrearController>()
      ..usar(e['IDIOMA'] == 'en' ? 'Wolf' : 'Lobo');
    c.adorno.value = 2;
    c.estilo.value = 2;
    await foto('1_letras');
    await tester.tap(find.text('adornos'.tr));
    await foto('2_adornos');
    await tester.tap(find.text('simbolos'.tr));
    await tester.pumpAndSettle();
    await tester.tap(find.text('g_estrellas'.tr));
    await foto('3_simbolos');
    await tester.tap(find.text('ideas'.tr));
    await tester.pumpAndSettle();
    bool incompletas() => tester
        .widgetList<FilaNick>(find.byType(FilaNick))
        .any((f) => f.nick.runes.any((r) => !cubiertos!.contains(r)));
    for (var i = 0; cubiertos != null && i < 300 && incompletas(); i++) {
      await tester.tap(find.text('mas_ideas'.tr));
      await tester.pump();
    }
    await foto('4_ideas');
    for (var i = 0; i < 8; i++) {
      await tester.tap(find.byTooltip('favorito'.tr).first);
      await tester.pump();
    }
    await tester.tap(find.text('guardados'.tr));
    await foto('5_guardados');
    await tester.tap(find.text('ajustes'.tr).last);
    await foto('6_ajustes');
  });
}
