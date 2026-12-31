import 'package:flutter/material.dart';

/// Aviso corto abajo de la pantalla. Con [accion] y [alPulsar] muestra un
/// botón (por ejemplo, "Deshacer") y dura más, para dar tiempo de tocarlo.
void mostrarAviso(
  BuildContext context,
  String mensaje, {
  String? accion,
  VoidCallback? alPulsar,
}) {
  final conAccion = accion != null && alPulsar != null;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(mensaje),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: conAccion ? 4 : 2),
        action: conAccion
            ? SnackBarAction(label: accion, onPressed: alPulsar)
            : null,
      ),
    );
}
