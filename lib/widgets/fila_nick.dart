import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/app.dart';
import '../app/theme.dart';
import '../domain/largo.dart';
import '../modules/guardados_controller.dart';
import '../resenas/servicio_resenas.dart';
import '../utils/avisos.dart';

/// Copia, avisa y, si toca, pide la reseña.
Future<void> copiarNick(BuildContext context, String nick) async {
  final guardados = Get.find<GuardadosController>();
  await guardados.copiar(nick);
  if (context.mounted) mostrarAviso(context, 'copiado'.tr);
  await opcional<ServicioResenas>()?.alCopiar(guardados.copias);
}

/// "9/12", en verde si cabe en el juego.
class ContadorLargo extends StatelessWidget {
  const ContadorLargo(this.nick, {super.key});

  final String nick;

  @override
  Widget build(BuildContext context) => Text(
    '${Largo.de(nick)}/${Largo.maximo}',
    style: TextStyle(
      color: Largo.cabe(nick) ? AppColors.cabe : AppColors.noCabe,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );
}

class BotonFavorito extends StatelessWidget {
  const BotonFavorito(this.nick, {super.key});

  final String nick;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<GuardadosController>();
    return Obx(() {
      final si = c.esFavorito(nick);
      return IconButton(
        tooltip: (si ? 'quitar_favorito' : 'favorito').tr,
        icon: Icon(si ? Icons.favorite : Icons.favorite_border),
        color: si ? AppColors.naranja : AppColors.suave,
        onPressed: () => c.alternarFavorito(nick),
      );
    });
  }
}

/// Un nick en una lista: su largo, favorito y copiar.
class FilaNick extends StatelessWidget {
  const FilaNick(
    this.nick, {
    super.key,
    this.elegido = false,
    this.favorito = true,
    this.alTocar,
    this.extra,
  });

  final String nick;
  final bool elegido;
  final bool favorito;

  /// Por defecto, copia.
  final VoidCallback? alTocar;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: elegido ? AppColors.naranja : Colors.transparent,
            width: 2,
          ),
        ),
        child: InkWell(
          onTap: alTocar ?? () => copiarNick(context, nick),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        nick,
                        maxLines: 1,
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ContadorLargo(nick),
                ?extra,
                if (favorito) BotonFavorito(nick),
                IconButton(
                  tooltip: 'copiar'.tr,
                  icon: const Icon(Icons.copy_rounded),
                  onPressed: () => copiarNick(context, nick),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Fila horizontal de opciones.
class Chips<T> extends StatelessWidget {
  const Chips({
    super.key,
    required this.opciones,
    required this.elegida,
    required this.texto,
    required this.alElegir,
  });

  final List<T> opciones;
  final T elegida;
  final String Function(T) texto;
  final ValueChanged<T> alElegir;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: opciones.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (_, i) => Center(
        child: ChoiceChip(
          label: Text(texto(opciones[i])),
          selected: opciones[i] == elegida,
          onSelected: (_) => alElegir(opciones[i]),
        ),
      ),
    ),
  );
}

class Vacio extends StatelessWidget {
  const Vacio(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(
        texto,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.suave, fontSize: 16),
      ),
    ),
  );
}
