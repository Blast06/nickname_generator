import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../app/app.dart';
import 'anuncios_config.dart';
import 'anuncios_service.dart';

/// Banner fijo de la pantalla de crear, encima de la barra de navegación.
///
/// Excepción a la regla "solo App Open" de las otras apps, decidida por Julio
/// el 2026-12-31: esta app ya ganaba con banners y mucha gente la abre pocas
/// veces. Se esconde con el teclado abierto, para que nadie lo toque sin
/// querer, y no ocupa espacio hasta que carga.
class BannerCrear extends StatefulWidget {
  const BannerCrear({super.key});

  @override
  State<BannerCrear> createState() => _BannerCrearState();
}

class _BannerCrearState extends State<BannerCrear> {
  final _anuncios = opcional<AnunciosService>();
  BannerAd? _banner;
  bool _cargado = false;
  bool _pidiendo = false;
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    _cargar();
    // Si no cargó (sin internet, sin anuncios), se intenta al volver a la app
    // y no en un ciclo: pedir mucho y mostrar poco baja lo que paga AdMob.
    _ciclo = AppLifecycleListener(onRestart: _cargar);
  }

  Future<void> _cargar() async {
    if (_pidiendo || _banner != null) return;
    _pidiendo = true;
    try {
      if (!(await _anuncios?.prepararBanner() ?? false) || !mounted) return;
      _banner = BannerAd(
        adUnitId: AnunciosConfig.bannerAdUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) {
            if (mounted) setState(() => _cargado = true);
          },
          onAdFailedToLoad: (ad, error) {
            debugPrint('Banner no cargó: ${error.code} ${error.message}');
            ad.dispose();
            _banner = null;
          },
        ),
      );
      await _banner!.load();
    } catch (e) {
      debugPrint('Banner no disponible: $e');
    } finally {
      _pidiendo = false;
    }
  }

  @override
  void dispose() {
    _ciclo.dispose();
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banner = _banner;
    if (banner == null || !_cargado) return const SizedBox.shrink();
    // View y no MediaQuery: el Scaffold ya consumió el alto del teclado.
    if (View.of(context).viewInsets.bottom > 0) return const SizedBox.shrink();
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(vertical: 6),
      height: banner.size.height + 12,
      child: SizedBox(
        width: banner.size.width.toDouble(),
        child: AdWidget(ad: banner),
      ),
    );
  }
}
