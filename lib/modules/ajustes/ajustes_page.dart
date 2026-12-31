import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../ads/anuncios_service.dart';
import '../../app/app.dart';
import '../../app/enlaces.dart';
import '../../app/theme.dart';
import '../../compras/compra_sin_anuncios.dart';
import '../../resenas/servicio_resenas.dart';
import '../../utils/avisos.dart';
import '../../utils/enlaces.dart';

class AjustesPage extends StatefulWidget {
  const AjustesPage({super.key});

  @override
  State<AjustesPage> createState() => _AjustesPageState();
}

class _AjustesPageState extends State<AjustesPage> {
  final _compra = opcional<CompraSinAnuncios>();
  final _anuncios = opcional<AnunciosService>();
  final _resenas = opcional<ServicioResenas>();
  Worker? _mensajes;
  bool _privacidadAnuncios = false;

  @override
  void initState() {
    super.initState();
    final compra = _compra;
    if (compra != null) {
      // Si al abrir la app no había internet, se vuelve a consultar aquí.
      compra.cargarProducto();
      _mensajes = ever(compra.mensaje, (m) {
        if (m == null || !mounted) return;
        mostrarAviso(context, m.tr);
        compra.mensaje.value = null;
      });
    }
    _anuncios?.requiereOpcionesDePrivacidad().then((si) {
      if (mounted) setState(() => _privacidadAnuncios = si);
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    _mensajes?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compra = _compra;
    return Scaffold(
      appBar: AppBar(title: Text('ajustes'.tr)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              if (compra != null) ...[
                _SeccionCompra(compra),
                const SizedBox(height: 24),
              ],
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
                  onTap: _resenas!.abrirFicha,
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.lock_outline),
                title: Text('privacidad'.tr),
                onTap: () async {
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

class _SeccionCompra extends StatelessWidget {
  const _SeccionCompra(this.compra);

  final CompraSinAnuncios compra;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (compra.activo.value) {
        return Card(
          child: ListTile(
            leading: const Icon(Icons.check_circle, color: AppColors.cabe),
            title: Text('sin_anuncios'.tr),
          ),
        );
      }
      // Sin producto en la tienda (o sin internet) no se ofrece nada: un botón
      // que no funciona es motivo de rechazo.
      final producto = compra.producto.value;
      if (producto == null) return const SizedBox.shrink();
      final ocupado = compra.procesando.value;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'quitar_anuncios'.tr,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text('quitar_detalle'.tr),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: ocupado ? null : compra.comprar,
                child: Text(
                  ocupado
                      ? 'un_momento'.tr
                      : 'quitar_por'.trParams({'precio': producto.price}),
                ),
              ),
              TextButton(
                onPressed: ocupado ? null : compra.restaurar,
                child: Text('restaurar'.tr),
              ),
            ],
          ),
        ),
      );
    });
  }
}
