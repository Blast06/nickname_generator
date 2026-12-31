import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ads/anuncios_config.dart';
import 'ads/anuncios_service.dart';
import 'ads/frecuencia_anuncios.dart';
import 'app/app.dart';
import 'compras/compra_sin_anuncios.dart';
import 'data/guardados_repository.dart';
import 'fallos/servicio_fallos.dart';
import 'resenas/servicio_resenas.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Primero el reporte de fallos, para que cubra también el arranque.
  await iniciarReporteFallos();
  final prefs = await SharedPreferences.getInstance();

  final frecuencia = FrecuenciaAnuncios(
    prefs,
    forzar: AnunciosConfig.forzarCadaApertura,
  );
  // La tienda se consulta en segundo plano; lo ya comprado se lee al instante.
  final compras = CompraSinAnuncios(prefs);
  unawaited(compras.iniciar());

  runApp(
    NicknamesApp(
      guardados: GuardadosRepository(prefs),
      anuncios: AnunciosService(frecuencia: frecuencia),
      compras: compras,
      resenas: ServicioResenas(prefs, frecuencia: frecuencia),
    ),
  );
}
