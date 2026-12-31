# Nicknames FF

Crea nombres con letras y símbolos que caben en Free Fire. Flutter, para iOS y
Android, en español, inglés y portugués. Publicada en la App Store desde 2021
como *Nicknames For Free Fire*.

## Qué hace

- **Crear:** más de 40 estilos de letra, adornos por tema y símbolos. Cuenta
  cuánto ocupa el nombre y puede mostrar solo los que caben.
- **Ideas:** nicks al azar por tema, y parejas para dúo.
- **Guardados:** favoritos y los últimos 50 copiados.

## Cómo se cuenta el largo

FF acepta de 3 a 12. Se cuentan unidades UTF-16: las letras como 𝓐 y los emojis
ocupan 2. Es una estimación prudente (`lib/domain/largo.dart`); el juego puede
además rechazar símbolos por su cuenta.

## Código

| Carpeta | Qué hay |
|---|---|
| `lib/domain/` | Estilos, adornos, símbolos, ideas y reglas, sin Flutter |
| `lib/modules/` | Pantallas y controladores (GetX) |
| `lib/ads/` | App Open, banner de Crear, consentimiento y frecuencia |
| `lib/compras/` | Compra única `sin_anuncios` |
| `lib/app/textos.dart` | Textos en los tres idiomas |

```sh
flutter pub get
flutter test
flutter run
```

Publicar: [docs/tiendas/README.md](docs/tiendas/README.md).
