import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app.dart';
import '../../domain/ideas.dart';
import '../../widgets/fila_nick.dart';

/// Nicks al azar por tema. Tocar uno lo copia; el lápiz lo lleva a Crear.
class IdeasPage extends StatefulWidget {
  const IdeasPage({super.key, required this.alEditar});

  final ValueChanged<String> alEditar;

  @override
  State<IdeasPage> createState() => _IdeasPageState();
}

class _IdeasPageState extends State<IdeasPage> {
  final _generador = GeneradorIdeas();
  TemaIdea _tema = TemaIdea.guerrero;
  late List<Idea> _ideas = _nuevas();

  List<Idea> _nuevas() => _generador.crear(_tema, idiomaActual);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('ideas'.tr)),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => setState(() => _ideas = _nuevas()),
      icon: const Icon(Icons.casino),
      label: Text('mas_ideas'.tr),
    ),
    body: Column(
      children: [
        Chips(
          opciones: TemaIdea.values,
          elegida: _tema,
          texto: (t) => 'tema_${t.name}'.tr,
          alElegir: (t) => setState(() {
            _tema = t;
            _ideas = _nuevas();
          }),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: _ideas.length,
            itemBuilder: (_, i) => FilaNick(
              _ideas[i].nick,
              extra: IconButton(
                tooltip: 'editar'.tr,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => widget.alEditar(_ideas[i].base),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
