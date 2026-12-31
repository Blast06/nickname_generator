import 'dart:async';

import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ads/frecuencia_anuncios.dart';

/// Compra única (no consumible) para quitar los anuncios.
///
/// El precio NO está en el código: se define en App Store Connect y en Play
/// Console con el ID [idProducto], y la tienda lo muestra ya convertido a la
/// moneda de cada país.
///
/// La compra se recuerda en el teléfono ([FrecuenciaAnuncios.kSinAnuncios]).
/// Si alguien cambia de teléfono o reinstala, usa "Restaurar compra": la
/// tienda la devuelve gratis con la misma cuenta de Apple o Google.
class CompraSinAnuncios {
  CompraSinAnuncios(this._prefs, {InAppPurchase? tienda})
    : _tienda = tienda ?? InAppPurchase.instance;

  /// ID del producto en las dos tiendas. Debe crearse igual en ambas.
  static const idProducto = 'sin_anuncios';

  final SharedPreferences _prefs;
  final InAppPurchase _tienda;
  StreamSubscription<List<PurchaseDetails>>? _suscripcion;

  /// Ya se compró.
  final RxBool activo = false.obs;

  /// Producto con el precio de la tienda. Null si la tienda no responde.
  final Rxn<ProductDetails> producto = Rxn<ProductDetails>();

  /// Hay una compra o restauración en curso.
  final RxBool procesando = false.obs;

  /// Clave de lib/app/textos.dart con el mensaje al terminar una compra o restauración.
  final RxnString mensaje = RxnString();

  Future<void> iniciar() async {
    activo.value = _prefs.getBool(FrecuenciaAnuncios.kSinAnuncios) ?? false;
    _suscripcion = _tienda.purchaseStream.listen(
      _alActualizar,
      onError: (_) {
        procesando.value = false;
        mensaje.value = 'compra_error';
      },
    );
    await cargarProducto();
  }

  /// Pide a la tienda el producto con su precio.
  ///
  /// Se llama al abrir la app y otra vez al entrar a Ajustes: si la primera
  /// vez no había internet o la tienda no respondió, el botón no se queda en
  /// "No disponible por ahora" hasta reabrir la app (un revisor de Apple que
  /// no encuentra la compra rechaza la app). Si ya hay producto, ya se
  /// compró o hay una consulta en curso, no hace nada.
  Future<void> cargarProducto() {
    if (producto.value != null || activo.value) return Future.value();
    return _consulta ??= _consultarProducto().whenComplete(
      () => _consulta = null,
    );
  }

  Future<void>? _consulta;

  Future<void> _consultarProducto() async {
    try {
      if (!await _tienda.isAvailable()) return;
      final respuesta = await _tienda.queryProductDetails({idProducto});
      if (respuesta.productDetails.isNotEmpty) {
        producto.value = respuesta.productDetails.first;
      }
    } catch (_) {
      // Sin tienda (simulador, sin Google Play) o sin red: la sección no
      // ofrece compra por ahora y se vuelve a intentar al entrar a Ajustes.
    }
  }

  Future<void> comprar() async {
    final p = producto.value;
    if (p == null || procesando.value) return;
    procesando.value = true;
    try {
      await _tienda.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: p),
      );
    } catch (_) {
      procesando.value = false;
      mensaje.value = 'compra_error';
    }
  }

  Future<void> restaurar() async {
    if (procesando.value) return;
    procesando.value = true;
    try {
      await _tienda.restorePurchases();
      // Si no hay nada que restaurar, la tienda no avisa: se espera un poco.
      await Future<void>.delayed(const Duration(seconds: 4));
      if (procesando.value) {
        procesando.value = false;
        if (!activo.value) {
          mensaje.value = 'compra_nada';
        }
      }
    } catch (_) {
      procesando.value = false;
      mensaje.value = 'compra_error';
    }
  }

  Future<void> _alActualizar(List<PurchaseDetails> compras) async {
    for (final compra in compras) {
      if (compra.productID == idProducto) {
        switch (compra.status) {
          case PurchaseStatus.purchased:
          case PurchaseStatus.restored:
            final nueva = !activo.value;
            await activar();
            if (nueva) {
              mensaje.value = compra.status == PurchaseStatus.restored
                  ? 'compra_restaurada'
                  : 'compra_gracias';
            }
            procesando.value = false;
          case PurchaseStatus.error:
            procesando.value = false;
            mensaje.value = 'compra_error';
          case PurchaseStatus.canceled:
            procesando.value = false;
          case PurchaseStatus.pending:
            // Pago pendiente (por ejemplo, en efectivo): se espera.
            break;
        }
      }
      // Toda compra entregada debe cerrarse, o Google la reembolsa.
      if (compra.pendingCompletePurchase) {
        await _tienda.completePurchase(compra);
      }
    }
  }

  /// Guarda la compra en el teléfono. Desde ese momento no hay anuncios.
  Future<void> activar() async {
    await _prefs.setBool(FrecuenciaAnuncios.kSinAnuncios, true);
    activo.value = true;
  }

  void dispose() => _suscripcion?.cancel();
}
