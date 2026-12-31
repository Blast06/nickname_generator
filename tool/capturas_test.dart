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
import 'package:shared_preferences/shared_preferences.dart';

/// Capturas de las pantallas reales en build/capturas/, para revisarlas a ojo:
///   FLUTTER_ROOT=... FUENTES=a.ttf:b.ttc IDIOMA=es \
///     flutter test tool/capturas_test.dart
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
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 177, bottom: 102);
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
        final img = await b.toImage(pixelRatio: 2);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        File('build/capturas/$nombre.png')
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
    final c = Get.find<CrearController>()..usar('Lobo');
    c.adorno.value = 2;
    c.estilo.value = 2;
    await foto('1_letras');
    await tester.tap(find.text('adornos'.tr));
    await foto('2_adornos');
    await tester.tap(find.text('simbolos'.tr));
    await foto('3_simbolos');
    await tester.tap(find.text('ideas'.tr));
    await foto('4_ideas');
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byTooltip('favorito'.tr).first);
      await tester.pump();
    }
    await tester.tap(find.text('guardados'.tr));
    await foto('5_guardados');
    await tester.tap(find.text('ajustes'.tr).last);
    await foto('6_ajustes');
  });
}
