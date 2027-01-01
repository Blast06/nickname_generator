import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Abre un enlace en el navegador del teléfono y devuelve si se pudo.
///
/// Es una variable para que las pruebas puedan reemplazarla sin abrir nada.
@visibleForTesting
Future<bool> Function(Uri enlace) abridorDeEnlaces = _abrirEnNavegador;

Future<bool> abrirEnlace(Uri enlace) => abridorDeEnlaces(enlace);

Future<bool> _abrirEnNavegador(Uri enlace) async {
  try {
    return await launchUrl(enlace, mode: LaunchMode.externalApplication);
  } catch (e) {
    debugPrint('No se pudo abrir $enlace: $e');
    return false;
  }
}
