import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../ads/anuncios_service.dart';
import '../../app/app.dart';
import '../../app/enlaces.dart';
import '../../app/theme.dart';
import '../../resenas/servicio_resenas.dart';
import '../../utils/avisos.dart';
import '../../utils/enlaces.dart';

class AjustesPage extends StatefulWidget {
  const AjustesPage({super.key});

  @override
  State<AjustesPage> createState() => _AjustesPageState();
}

class _AjustesPageState extends State<AjustesPage> {
  final _anuncios = opcional<AnunciosService>();
  final _resenas = opcional<ServicioResenas>();
  bool _privacidadAnuncios = false;

  @override
  void initState() {
    super.initState();
    _anuncios?.requiereOpcionesDePrivacidad().then((si) {
      if (mounted) setState(() => _privacidadAnuncios = si);
    }, onError: (Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('ajustes'.tr)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 16),
                expandedAlignment: Alignment.centerLeft,
                shape: const Border(),
                leading: const Icon(Icons.help_outline),
                title: Text('como_pegar'.tr),
                children: [Text('como_pegar_pasos'.tr)],
              ),
              if (_resenas?.puedeAbrirFicha ?? false)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.star_outline),
                  title: Text('calificar'.tr),
                  onTap: () {
                    _anuncios?.ignorarProximoRegreso();
                    _resenas!.abrirFicha();
                  },
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.lock_outline),
                title: Text('privacidad'.tr),
                onTap: () async {
                  _anuncios?.ignorarProximoRegreso();
                  final ok = await abrirEnlace(Enlaces.politicaPrivacidad);
                  if (!ok && context.mounted) {
                    mostrarAviso(context, 'sin_enlace'.tr);
                  }
                },
              ),
              if (_privacidadAnuncios)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.tune),
                  title: Text('privacidad_anuncios'.tr),
                  onTap: _anuncios!.mostrarOpcionesDePrivacidad,
                ),
              const SizedBox(height: 16),
              for (final t in ['aviso_largo', 'aviso_marca'])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    t.tr,
                    style: const TextStyle(color: AppColors.suave),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
