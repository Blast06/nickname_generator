import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import '../ads/anuncios_service.dart';
import '../compras/compra_sin_anuncios.dart';
import '../data/guardados_repository.dart';
import '../modules/carga/pantalla_carga.dart';
import '../modules/crear_controller.dart';
import '../modules/guardados_controller.dart';
import '../resenas/servicio_resenas.dart';
import 'textos.dart';
import 'theme.dart';

class NicknamesApp extends StatelessWidget {
  const NicknamesApp({
    super.key,
    required this.guardados,
    this.anuncios,
    this.compras,
    this.resenas,
    this.idioma,
  });

  final GuardadosRepository guardados;

  /// Null en las pruebas: la app funciona igual sin ellos.
  final AnunciosService? anuncios;
  final CompraSinAnuncios? compras;
  final ServicioResenas? resenas;

  /// Null = el idioma del teléfono.
  final Locale? idioma;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      onGenerateTitle: (_) => 'app'.tr,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.tema,
      translations: Textos(),
      locale: idioma ?? Get.deviceLocale,
      fallbackLocale: const Locale('en'),
      supportedLocales: [for (final i in Textos.idiomas.keys) Locale(i)],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialBinding: BindingsBuilder(() {
        Get
          ..put(CrearController(), permanent: true)
          ..put(GuardadosController(guardados), permanent: true);
        if (anuncios case final a?) Get.put(a, permanent: true);
        if (compras case final c?) Get.put(c, permanent: true);
        if (resenas case final r?) Get.put(r, permanent: true);
      }),
      home: PantallaCarga(anuncios: anuncios),
    );
  }
}

/// Servicio opcional: null si la app se armó sin él (pruebas).
T? opcional<T>() => Get.isRegistered<T>() ? Get.find<T>() : null;

/// Idioma de las listas de palabras: es, en o pt.
String get idiomaActual {
  final i = Get.locale?.languageCode;
  return Textos.idiomas.containsKey(i) ? i! : 'en';
}
