import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../ads/banner_crear.dart';
import 'ajustes/ajustes_page.dart';
import 'crear/crear_page.dart';
import 'crear_controller.dart';
import 'guardados/guardados_page.dart';
import 'ideas/ideas_page.dart';

/// Las cuatro pestañas. El banner solo sale en la de crear.
class InicioPage extends StatefulWidget {
  const InicioPage({super.key});

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  int _pestana = 0;

  void _ir(int i) {
    FocusScope.of(context).unfocus();
    setState(() => _pestana = i);
  }

  void _editar(String base) {
    Get.find<CrearController>().empezarCon(base);
    _ir(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _pestana,
        children: [
          const Column(
            children: [
              Expanded(child: CrearPage()),
              BannerCrear(),
            ],
          ),
          IdeasPage(alEditar: _editar),
          const GuardadosPage(),
          const AjustesPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pestana,
        onDestinationSelected: _ir,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.edit_outlined),
            selectedIcon: const Icon(Icons.edit),
            label: 'crear'.tr,
          ),
          NavigationDestination(
            icon: const Icon(Icons.casino_outlined),
            selectedIcon: const Icon(Icons.casino),
            label: 'ideas'.tr,
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_border),
            selectedIcon: const Icon(Icons.favorite),
            label: 'guardados'.tr,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: 'ajustes'.tr,
          ),
        ],
      ),
    );
  }
}
