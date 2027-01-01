import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme.dart';
import '../../domain/adornos.dart';
import '../../domain/largo.dart';
import '../../domain/simbolos.dart';
import '../../widgets/fila_nick.dart';
import '../crear_controller.dart';

enum _Seccion { letras, adornos, simbolos }

class CrearPage extends StatefulWidget {
  const CrearPage({super.key});

  @override
  State<CrearPage> createState() => _CrearPageState();
}

class _CrearPageState extends State<CrearPage> {
  final c = Get.find<CrearController>();
  _Seccion _seccion = _Seccion.letras;
  TemaAdorno _tema = TemaAdorno.guerrero;
  String _grupo = simbolos.keys.first;

  /// El resultado queda fijo arriba; lo demás se desplaza junto, para que con
  /// el teclado abierto (o en un teléfono chico) se sigan viendo opciones.
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: _Resultado(c),
          ),
          Expanded(
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(child: _controles()),
                switch (_seccion) {
                  _Seccion.letras => _letras(),
                  _Seccion.adornos => _adornos(),
                  _Seccion.simbolos => _simbolos(),
                },
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _controles() => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: Column(
          children: [
            _campo(),
            Obx(
              () =>
                  c.tieneEspacios ? _avisoEspacios() : const SizedBox.shrink(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<_Seccion>(
                showSelectedIcon: false,
                segments: [
                  for (final s in _Seccion.values)
                    ButtonSegment(
                      value: s,
                      label: FittedBox(child: Text(s.name.tr)),
                    ),
                ],
                selected: {_seccion},
                onSelectionChanged: (s) => setState(() => _seccion = s.first),
              ),
            ),
          ],
        ),
      ),
      if (_seccion != _Seccion.simbolos) _filtro(),
      if (_seccion == _Seccion.adornos)
        Chips(
          opciones: TemaAdorno.values,
          elegida: _tema,
          texto: (t) => 'tema_${t.name}'.tr,
          alElegir: (t) => setState(() => _tema = t),
        ),
      if (_seccion == _Seccion.simbolos) ...[
        Chips(
          opciones: simbolos.keys.toList(),
          elegida: _grupo,
          texto: (g) => 'g_$g'.tr,
          alElegir: (g) => setState(() => _grupo = g),
        ),
        TextButton.icon(
          icon: const Icon(Icons.space_bar),
          label: Text('espacio_invisible'.tr),
          onPressed: () => c.insertar(espacioInvisible),
        ),
      ],
    ],
  );

  Widget _campo() => TextField(
    controller: c.campo,
    maxLength: 30,
    autocorrect: false,
    enableSuggestions: false,
    textInputAction: TextInputAction.done,
    decoration: InputDecoration(
      hintText: 'escribe'.tr,
      counterText: '',
      suffixIcon: Obx(
        () => c.texto.value.isEmpty
            ? const SizedBox.shrink()
            : IconButton(
                icon: const Icon(Icons.close),
                tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                onPressed: c.campo.clear,
              ),
      ),
    ),
  );

  Widget _avisoEspacios() => Row(
    children: [
      Expanded(
        child: Text(
          'espacios'.tr,
          style: const TextStyle(color: AppColors.suave),
        ),
      ),
      TextButton(
        onPressed: c.cambiarEspacios,
        child: Text('cambiar_espacios'.tr),
      ),
    ],
  );

  Widget _filtro() => Obx(
    () => SwitchListTile(
      dense: true,
      title: Text('solo_caben'.tr, style: const TextStyle(fontSize: 15)),
      value: c.soloLosQueCaben.value,
      onChanged: (v) => c.soloLosQueCaben.value = v,
    ),
  );

  Widget _letras() => Obx(() {
    if (c.vacio) return SliverToBoxAdapter(child: Vacio('escribe'.tr));
    return _lista(
      c.estilosVisibles,
      elegido: c.estilo.value,
      nick: c.vistaEstilo,
      alElegir: (i) => c.estilo.value = i,
    );
  });

  Widget _adornos() => Obx(() {
    if (c.vacio) return SliverToBoxAdapter(child: Vacio('escribe'.tr));
    return _lista(
      c.adornosVisibles(_tema),
      elegido: c.adorno.value,
      nick: c.conAdorno,
      alElegir: (i) => c.adorno.value = i,
    );
  });

  Widget _lista(
    List<int> indices, {
    required int elegido,
    required String Function(int) nick,
    required ValueChanged<int> alElegir,
  }) {
    if (indices.isEmpty) {
      return SliverToBoxAdapter(child: Vacio('nada_cabe'.tr));
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      sliver: SliverList.builder(
        itemCount: indices.length,
        itemBuilder: (_, i) => FilaNick(
          nick(indices[i]),
          elegido: indices[i] == elegido,
          favorito: false,
          alTocar: () => alElegir(indices[i]),
        ),
      ),
    );
  }

  Widget _simbolos() {
    final lista = simbolos[_grupo]!;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: _grupo == 'caritas' ? 150 : 64,
          mainAxisExtent: 52,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: lista.length,
        itemBuilder: (_, i) => Card(
          child: InkWell(
            onTap: () => c.insertar(lista[i]),
            child: Center(
              child: FittedBox(
                child: Text(lista[i], style: const TextStyle(fontSize: 20)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// El nombre terminado, en grande, con su largo y los botones.
class _Resultado extends StatelessWidget {
  const _Resultado(this.c);

  final CrearController c;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
      child: Obx(() {
        final nick = c.resultado;
        final n = Largo.de(nick);
        final estado = Largo.cabe(nick)
            ? 'cabe'
            : n > Largo.maximo
            ? 'muy_largo'
            : 'muy_corto';
        return Column(
          children: [
            SizedBox(
              height: 46,
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  c.vacio ? 'ejemplo'.tr : nick,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 36,
                    color: c.vacio ? AppColors.suave : AppColors.texto,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (!c.vacio)
              Row(
                children: [
                  Icon(
                    Largo.cabe(nick) ? Icons.check_circle : Icons.error_outline,
                    size: 20,
                    color: Largo.cabe(nick) ? AppColors.cabe : AppColors.noCabe,
                  ),
                  const SizedBox(width: 6),
                  Flexible(child: Text(estado.tr)),
                  const SizedBox(width: 8),
                  ContadorLargo(nick),
                ],
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: c.vacio ? null : () => copiarNick(context, nick),
                    icon: const Icon(Icons.copy_rounded),
                    label: Text('copiar'.tr),
                  ),
                ),
                c.vacio ? const SizedBox(width: 8) : BotonFavorito(nick),
              ],
            ),
          ],
        );
      }),
    ),
  );
}
