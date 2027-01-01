import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ads/frecuencia_anuncios.dart';
import '../app/enlaces.dart';
import '../domain/resenas.dart';

/// Diálogo de reseña de la tienda. Reglas en domain/resenas.dart.
class ServicioResenas {
  ServicioResenas(
    this._prefs, {
    required this.frecuencia,
    InAppReview? tienda,
    DateTime Function()? reloj,
  }) : _tienda = tienda ?? InAppReview.instance,
       _reloj = reloj ?? DateTime.now;

  final SharedPreferences _prefs;
  final FrecuenciaAnuncios frecuencia;
  final InAppReview _tienda;
  final DateTime Function() _reloj;

  static const _kPedidas = 'resenas_pedidas';

  List<DateTime> get pedidas => (_prefs.getStringList(_kPedidas) ?? const [])
      .map(DateTime.tryParse)
      .whereType<DateTime>()
      .toList();

  Future<void> alCopiar(int copias) async {
    final hoy = _reloj();
    final anteriores = pedidas;
    if (!ReglasResenas.pedir(
      copias: copias,
      anuncioReciente: frecuencia.anuncioReciente,
      pedidas: anteriores,
      hoy: hoy,
    )) {
      return;
    }
    try {
      if (!await _tienda.isAvailable()) return;
      // Se anota antes: la tienda no avisa si mostró el diálogo.
      await _prefs.setStringList(_kPedidas, [
        for (final p in [...anteriores, hoy])
          if (hoy.difference(p).inDays < 365) p.toIso8601String(),
      ]);
      await _tienda.requestReview();
    } catch (e) {
      debugPrint('No se pudo pedir la reseña: $e');
    }
  }

  bool get puedeAbrirFicha =>
      !kIsWeb && (!Platform.isIOS || Enlaces.appStoreId.isNotEmpty);

  Future<void> abrirFicha() async {
    try {
      await _tienda.openStoreListing(
        appStoreId: Enlaces.appStoreId.isEmpty ? null : Enlaces.appStoreId,
      );
    } catch (e) {
      debugPrint('No se pudo abrir la tienda: $e');
    }
  }
}
