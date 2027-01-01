import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ads/anuncios_config.dart';
import 'ads/anuncios_service.dart';
import 'ads/frecuencia_anuncios.dart';
import 'app/app.dart';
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

  runApp(
    NicknamesApp(
      guardados: GuardadosRepository(prefs),
      anuncios: AnunciosService(frecuencia: frecuencia),
      resenas: ServicioResenas(prefs, frecuencia: frecuencia),
    ),
  );
}
