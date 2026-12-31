import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../widgets/fila_nick.dart';
import '../guardados_controller.dart';

class GuardadosPage extends StatelessWidget {
  const GuardadosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<GuardadosController>();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('guardados'.tr),
          bottom: TabBar(
            tabs: [
              Tab(text: 'favoritos'.tr),
              Tab(text: 'historial'.tr),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Obx(() => _lista(c.favoritos.toList(), 'sin_favoritos')),
            Obx(
              () => _lista(
                c.historial.toList(),
                'sin_historial',
                pie: TextButton(
                  onPressed: c.borrarHistorial,
                  child: Text('borrar_historial'.tr),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lista(List<String> nicks, String vacio, {Widget? pie}) {
    if (nicks.isEmpty) return Vacio(vacio.tr);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final n in nicks) FilaNick(n, key: ValueKey(n)),
        ?pie,
      ],
    );
  }
}
