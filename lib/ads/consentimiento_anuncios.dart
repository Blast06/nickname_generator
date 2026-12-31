import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'anuncios_config.dart';

/// Consentimiento de privacidad con el UMP SDK de Google (viene incluido en
/// google_mobile_ads).
///
/// Por qué es obligatorio: AdMob exige pedir consentimiento a usuarios del
/// EEE, Reino Unido y Suiza antes de pedir anuncios, y en iOS el mismo flujo
/// puede mostrar el permiso de rastreo (ATT). Pedir anuncios sin esto es una
/// de las causas típicas de limitación o suspensión de la cuenta.
///
/// En República Dominicana el formulario normalmente no aparece: el SDK solo
/// lo muestra donde la ley lo requiere, según lo que configures en AdMob →
/// Privacidad y mensajería.
class ConsentimientoAnuncios {
  Future<bool>? _enCurso;

  /// Actualiza el estado de consentimiento (Google pide hacerlo en CADA
  /// arranque), muestra el formulario si hace falta y devuelve si ya se
  /// pueden pedir anuncios.
  ///
  /// Se guarda el Future en curso para que, si dos partes de la app lo piden
  /// a la vez, solo haya una llamada al SDK.
  Future<bool> reunir() {
    return _enCurso ??= _reunir().then((puede) {
      // Si falló (por ejemplo, sin internet), se permite reintentar después.
      if (!puede) _enCurso = null;
      return puede;
    });
  }

  Future<bool> _reunir() {
    final listo = Completer<bool>();
    final debug = AnunciosConfig.consentimientoComoEuropa
        ? ConsentDebugSettings(
            debugGeography: DebugGeography.debugGeographyEea,
            testIdentifiers: AnunciosConfig.dispositivosDePrueba,
          )
        : null;

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(consentDebugSettings: debug),
      () {
        ConsentForm.loadAndShowConsentFormIfRequired((FormError? error) async {
          if (error != null) {
            debugPrint('Consentimiento: ${error.errorCode} ${error.message}');
          }
          listo.complete(await ConsentInformation.instance.canRequestAds());
        });
      },
      (FormError error) async {
        // Si no se pudo actualizar, el SDK usa el consentimiento de la sesión
        // anterior; canRequestAds() dice si con eso alcanza.
        debugPrint('Consentimiento: ${error.errorCode} ${error.message}');
        listo.complete(await ConsentInformation.instance.canRequestAds());
      },
    );
    return listo.future;
  }

  /// Algunas regulaciones exigen que la persona pueda cambiar su decisión
  /// después. Si esto devuelve true, Ajustes muestra el botón de privacidad.
  Future<bool> requiereOpcionesDePrivacidad() async =>
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  Future<void> mostrarOpcionesDePrivacidad() {
    final listo = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((FormError? error) {
      if (error != null) {
        debugPrint('Privacidad: ${error.errorCode} ${error.message}');
      }
      listo.complete();
    });
    return listo.future;
  }
}
