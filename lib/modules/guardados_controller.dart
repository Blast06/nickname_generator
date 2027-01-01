import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../data/guardados_repository.dart';

class GuardadosController extends GetxController {
  GuardadosController(this._repo)
    : favoritos = _repo.favoritos.toList().obs,
      historial = _repo.historial.toList().obs;

  final GuardadosRepository _repo;
  final RxList<String> favoritos;
  final RxList<String> historial;

  int get copias => _repo.copias;

  bool esFavorito(String nick) => favoritos.contains(nick);

  Future<void> alternarFavorito(String nick) {
    if (!favoritos.remove(nick)) favoritos.insert(0, nick);
    return _repo.guardarFavoritos(favoritos);
  }

  /// Copia al portapapeles y lo deja de primero en el historial.
  Future<void> copiar(String nick) async {
    await Clipboard.setData(ClipboardData(text: nick));
    historial
      ..remove(nick)
      ..insert(0, nick);
    if (historial.length > GuardadosRepository.maxHistorial) {
      historial.removeLast();
    }
    await _repo.guardarHistorial(historial);
    await _repo.contarCopia();
  }

  Future<void> borrarHistorial() {
    historial.clear();
    return _repo.guardarHistorial(const []);
  }
}
