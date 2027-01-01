import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../app/theme.dart';
import 'anuncios_config.dart';
import 'anuncios_service.dart';

/// El anuncio nativo que va dentro de la lista de Crear.
///
/// Reemplaza al banner que estaba pegado a la barra de navegación: Google pide
/// no poner anuncios junto al menú de la app, por los clics accidentales.
/// Excepción a la regla "solo App Open" de las otras apps.
class NativoCrear extends GetxService {
  NativoCrear(this._anuncios);

  final AnunciosService _anuncios;
  final _listo = Rxn<NativeAd>();
  bool _pidiendo = false;
  DateTime? _cargadoEn;
  AppLifecycleListener? _ciclo;

  /// El anuncio, o null si no hay uno cargado.
  Widget? get vista {
    final ad = _listo.value;
    return ad == null ? null : AdWidget(key: ObjectKey(ad), ad: ad);
  }

  /// Empieza a cargar. Si no carga, se intenta al volver a la app y no en un
  /// ciclo: pedir mucho y mostrar poco baja lo que paga AdMob.
  void iniciar() {
    if (_ciclo != null) return;
    _ciclo = AppLifecycleListener(onRestart: _alVolver);
    _cargar();
  }

  void _alVolver() {
    final desde = _cargadoEn;
    if (desde != null &&
        DateTime.now().difference(desde) > AnunciosConfig.vigenciaNativo) {
      final viejo = _listo.value;
      _listo.value = null;
      _cargadoEn = null;
      // Después de que la lista lo quite de la pantalla.
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => viejo?.dispose())
        ..scheduleFrame();
    }
    _cargar();
  }

  Future<void> _cargar() async {
    final id = AnunciosConfig.nativoAdUnitId;
    if (id.isEmpty || _pidiendo || _listo.value != null) return;
    _pidiendo = true;
    try {
      if (!await _anuncios.prepararNativo()) {
        _pidiendo = false;
        return;
      }
      await NativeAd(
        adUnitId: id,
        request: const AdRequest(),
        // Gris y no naranja, para que no se confunda con los botones de la app.
        nativeTemplateStyle: NativeTemplateStyle(
          templateType: TemplateType.small,
          mainBackgroundColor: AppColors.borde,
          cornerRadius: 8,
          callToActionTextStyle: NativeTemplateTextStyle(
            textColor: AppColors.fondo,
            backgroundColor: AppColors.suave,
            size: 14,
          ),
          primaryTextStyle: NativeTemplateTextStyle(textColor: AppColors.texto),
          secondaryTextStyle: NativeTemplateTextStyle(
            textColor: AppColors.suave,
          ),
          tertiaryTextStyle: NativeTemplateTextStyle(
            textColor: AppColors.suave,
          ),
        ),
        listener: NativeAdListener(
          onAdLoaded: (ad) {
            _pidiendo = false;
            _cargadoEn = DateTime.now();
            _listo.value = ad as NativeAd;
          },
          onAdFailedToLoad: (ad, error) {
            _pidiendo = false;
            debugPrint('Nativo no cargó: ${error.code} ${error.message}');
            ad.dispose();
          },
        ),
      ).load();
    } catch (e) {
      _pidiendo = false;
      debugPrint('Nativo no disponible: $e');
    }
  }

  @override
  void onClose() {
    _ciclo?.dispose();
    _listo.value?.dispose();
    super.onClose();
  }
}

/// El anuncio en la lista: con su etiqueta, otro color y espacio alrededor,
/// porque las filas de arriba y de abajo se tocan.
class TarjetaAnuncio extends StatelessWidget {
  const TarjetaAnuncio(this.anuncio, {super.key});

  final Widget anuncio;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'anuncio'.tr,
          style: const TextStyle(fontSize: 12, color: AppColors.suave),
        ),
        const SizedBox(height: 6),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SizedBox(height: 101, child: anuncio),
          ),
        ),
      ],
    ),
  );
}
