import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../domain/adornos.dart';
import '../domain/estilos.dart';
import '../domain/largo.dart';

/// El nombre que se está armando: texto + letras + adorno.
class CrearController extends GetxController {
  final campo = TextEditingController();
  final texto = ''.obs;
  final estilo = 0.obs;
  final adorno = 0.obs;
  final soloLosQueCaben = true.obs;

  @override
  void onInit() {
    super.onInit();
    campo.addListener(() => texto.value = campo.text);
  }

  @override
  void onClose() {
    campo.dispose();
    super.onClose();
  }

  String conEstilo(int i) => estilos[i](texto.value);

  String conAdorno(int i) => adornos[i].aplicar(conEstilo(estilo.value));

  /// Un estilo de la lista, con el adorno ya elegido.
  String vistaEstilo(int i) => adornos[adorno.value].aplicar(conEstilo(i));

  String get resultado => conAdorno(adorno.value);

  bool get vacio => texto.value.trim().isEmpty;
  bool get tieneEspacios => texto.value.contains(' ');

  bool _mostrar(String nick) => !soloLosQueCaben.value || Largo.cabe(nick);

  List<int> get estilosVisibles => [
    for (var i = 0; i < estilos.length; i++)
      if (_mostrar(vistaEstilo(i))) i,
  ];

  List<int> adornosVisibles(TemaAdorno tema) => [
    for (var i = 0; i < adornos.length; i++)
      if ((i == 0 || adornos[i].tema == tema) && _mostrar(conAdorno(i))) i,
  ];

  /// Pone [signo] donde está el cursor (o al final).
  void insertar(String signo) {
    final t = campo.text;
    final s = campo.selection;
    final a = s.isValid ? s.start : t.length;
    final b = s.isValid ? s.end : t.length;
    campo.value = TextEditingValue(
      text: t.replaceRange(a, b, signo),
      selection: TextSelection.collapsed(offset: a + signo.length),
    );
  }

  void cambiarEspacios() => usar(campo.text.replaceAll(' ', espacioInvisible));

  void usar(String base) => campo.value = TextEditingValue(
    text: base,
    selection: TextSelection.collapsed(offset: base.length),
  );

  /// Trae un nombre de Ideas para seguir editándolo, sin adornos.
  void empezarCon(String base) {
    estilo.value = 0;
    adorno.value = 0;
    usar(base);
  }
}
