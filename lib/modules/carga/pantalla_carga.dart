import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../ads/anuncios_service.dart';
import '../inicio_page.dart';

/// Pantalla de carga del arranque en frío. Es lo que queda DEBAJO del anuncio
/// App Open, como pide Google. Si hoy no toca anuncio, se pasa de una vez.
class PantallaCarga extends StatefulWidget {
  const PantallaCarga({super.key, this.anuncios});

  final AnunciosService? anuncios;

  @override
  State<PantallaCarga> createState() => _PantallaCargaState();
}

class _PantallaCargaState extends State<PantallaCarga> {
  late bool _listo = widget.anuncios == null;

  @override
  void initState() {
    super.initState();
    _arrancar();
  }

  Future<void> _arrancar() async {
    try {
      await widget.anuncios?.alArrancar();
    } catch (e) {
      // Un problema con los anuncios nunca debe impedir abrir la app.
      debugPrint('Anuncios: $e');
    }
    if (mounted && !_listo) setState(() => _listo = true);
  }

  @override
  Widget build(BuildContext context) =>
      _listo ? const InicioPage() : const _Marca();
}

class _Marca extends StatelessWidget {
  const _Marca();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset('assets/icono.png', width: 104),
          ),
          const SizedBox(height: 20),
          Text(
            'app'.tr,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    ),
  );
}
