import 'dart:math';

import 'adornos.dart';
import 'estilos.dart';
import 'largo.dart';

enum TemaIdea { guerrero, chica, terror, gracioso, duo }

/// Un nick ya armado. [base] es el nombre sin decorar, para poder editarlo.
class Idea {
  const Idea(this.base, this.nick);

  final String base;
  final String nick;
}

/// Inventa nicks al azar. Todos caben en el juego.
class GeneradorIdeas {
  GeneradorIdeas({Random? azar}) : _azar = azar ?? Random();

  final Random _azar;

  /// Estilos y adornos que ocupan poco: los primeros de la lista son los más
  /// vistosos y siempre queda la opción de dejarlo sin cambio.
  static final _cortos = [
    for (final a in adornos)
      if (a.antes.length + a.despues.length <= 6 &&
          a.tema != TemaAdorno.clasicos)
        a,
  ];

  /// [cuantas] nicks de [tema]; en `duo` salen de a dos, con el mismo adorno.
  List<Idea> crear(TemaIdea tema, String idioma, {int cuantas = 12}) {
    final lista = <Idea>[];
    final usados = <String>{};
    if (tema == TemaIdea.duo) {
      final parejas = [...duos[idioma] ?? duos['en']!]..shuffle(_azar);
      for (final (a, b) in parejas.take(cuantas ~/ 2)) {
        final decorar = _decorado([a, b]);
        lista
          ..add(Idea(a, decorar(a)))
          ..add(Idea(b, decorar(b)));
      }
      return lista;
    }
    final banco = palabras[idioma] ?? palabras['en']!;
    final opciones = banco[tema]!;
    while (lista.length < cuantas) {
      final base = _base(opciones);
      if (!usados.add(base)) continue;
      lista.add(Idea(base, _decorado([base])(base)));
    }
    return lista;
  }

  T _uno<T>(List<T> l) => l[_azar.nextInt(l.length)];

  String _base(List<String> opciones) {
    final a = _uno(opciones);
    switch (_azar.nextInt(4)) {
      case 0:
        final b = _uno(opciones);
        if (a != b && a.length + b.length <= 10) return '$a$b';
      case 1:
        return '$a${_azar.nextInt(90) + 10}';
    }
    return a;
  }

  /// Busca un estilo y un adorno con los que quepan todos los [nombres].
  String Function(String) _decorado(List<String> nombres) {
    for (var i = 0; i < 40; i++) {
      final estilo = _uno(estilos);
      final adorno = _uno(_cortos);
      String armar(String n) => adorno.aplicar(estilo(n));
      if (nombres.every((n) => Largo.cabe(armar(n)))) return armar;
    }
    return (n) => n;
  }
}

/// Palabras de 3 a 8 letras.
const palabras = <String, Map<TemaIdea, List<String>>>{
  'es': {
    TemaIdea.guerrero: [
      'Titan', 'Furia', 'Lobo', 'Trueno', 'Rayo', 'Halcon', 'Bestia', //
      'Rey', 'Lince', 'Acero', 'Fuego', 'Cazador', 'Tigre', 'Sombra',
      'Coloso', 'Rebelde', 'Letal', 'Vikingo', 'Samurai', 'Cobra', 'Jefe',
      'Imparable', 'Leyenda', 'Pro', 'Alfa', 'Toro', 'Capitan', 'Ninja',
    ],
    TemaIdea.chica: [
      'Reina', 'Luna', 'Estrella', 'Diosa', 'Miel', 'Gatita', 'Rosa', //
      'Dulce', 'Princesa', 'Brisa', 'Nube', 'Perla', 'Fresa', 'Cereza',
      'Hada', 'Sirena', 'Kiara', 'Leona', 'Mariposa', 'Coqueta', 'Bella',
      'Violeta', 'Jade', 'Nena', 'Lluvia', 'Aurora', 'Guerrera',
    ],
    TemaIdea.terror: [
      'Muerte', 'Calavera', 'Fantasma', 'Demonio', 'Oscuro', 'Tumba', //
      'Cuervo', 'Noche', 'Vampiro', 'Zombi', 'Niebla', 'Espectro', 'Abismo',
      'Sangre', 'Parca', 'Cripta', 'Maldito', 'Caos', 'Infierno', 'Hueso',
      'Miedo', 'Eclipse', 'Veneno', 'Brujo', 'Sinalma',
    ],
    TemaIdea.gracioso: [
      'Papita', 'Taco', 'Pollito', 'Manco', 'Gato', 'Panda', 'Queso', //
      'Lagarto', 'Tostada', 'Chancla', 'Pepino', 'Aguacate', 'Nugget',
      'Churro', 'Pinguino', 'Calcetin', 'Mango', 'Sinwifi', 'Patito',
      'Burrito', 'Coco', 'Lentito', 'Croqueta', 'Empanada',
    ],
  },
  'pt': {
    TemaIdea.guerrero: [
      'Tita', 'Furia', 'Lobo', 'Trovao', 'Raio', 'Falcao', 'Fera', //
      'Rei', 'Lince', 'Fogo', 'Cacador', 'Tigre', 'Sombra', 'Letal',
      'Rebelde', 'Viking', 'Samurai', 'Cobra', 'Chefe', 'Lenda', 'Pro',
      'Alfa', 'Touro', 'Capitao', 'Ninja', 'Brabo', 'Imortal', 'Tropa',
    ],
    TemaIdea.chica: [
      'Rainha', 'Lua', 'Estrela', 'Deusa', 'Mel', 'Gatinha', 'Rosa', //
      'Doce', 'Princesa', 'Brisa', 'Nuvem', 'Perola', 'Morango', 'Cereja',
      'Fada', 'Sereia', 'Leoa', 'Linda', 'Violeta', 'Jade', 'Bela',
      'Aurora', 'Flor', 'Chuva', 'Anjinha', 'Braba',
    ],
    TemaIdea.terror: [
      'Morte', 'Caveira', 'Fantasma', 'Demonio', 'Sombrio', 'Tumba', //
      'Corvo', 'Noite', 'Vampiro', 'Zumbi', 'Nevoa', 'Espectro', 'Abismo',
      'Sangue', 'Cripta', 'Maldito', 'Caos', 'Inferno', 'Osso', 'Medo',
      'Eclipse', 'Veneno', 'Bruxo', 'Semalma',
    ],
    TemaIdea.gracioso: [
      'Batata', 'Coxinha', 'Pintinho', 'Pamonha', 'Panda', 'Queijo', //
      'Lagarto', 'Chinelo', 'Pepino', 'Abacate', 'Nugget', 'Churros',
      'Pinguim', 'Meia', 'Manga', 'Semwifi', 'Patinho', 'Coco', 'Pastel',
      'Lentinho', 'Pipoca', 'Bolinho', 'Farofa', 'Pacoca',
    ],
  },
  'en': {
    TemaIdea.guerrero: [
      'Titan', 'Fury', 'Wolf', 'Thunder', 'Falcon', 'Beast', 'King', //
      'Steel', 'Blaze', 'Hunter', 'Tiger', 'Shadow', 'Rebel', 'Lethal',
      'Viking', 'Samurai', 'Cobra', 'Boss', 'Legend', 'Pro', 'Alpha',
      'Raptor', 'Captain', 'Ninja', 'Storm', 'Sniper', 'Savage', 'Ace',
    ],
    TemaIdea.chica: [
      'Queen', 'Luna', 'Star', 'Goddess', 'Honey', 'Kitty', 'Rose', //
      'Sweet', 'Princess', 'Breeze', 'Cloud', 'Pearl', 'Berry', 'Cherry',
      'Fairy', 'Mermaid', 'Lioness', 'Bella', 'Violet', 'Jade', 'Angel',
      'Aurora', 'Lily', 'Rain', 'Diva', 'Ivy',
    ],
    TemaIdea.terror: [
      'Death', 'Skull', 'Ghost', 'Demon', 'Dark', 'Tomb', 'Raven', //
      'Night', 'Vampire', 'Zombie', 'Mist', 'Specter', 'Abyss', 'Blood',
      'Reaper', 'Crypt', 'Cursed', 'Chaos', 'Inferno', 'Bones', 'Fear',
      'Eclipse', 'Venom', 'Warlock', 'Soulless',
    ],
    TemaIdea.gracioso: [
      'Potato', 'Taco', 'Chicken', 'Noob', 'Panda', 'Cheese', 'Lizard', //
      'Toast', 'Pickle', 'Avocado', 'Nugget', 'Donut', 'Penguin', 'Sock',
      'Mango', 'NoWifi', 'Ducky', 'Burrito', 'Coconut', 'Waffle', 'Muffin',
      'Sloth', 'Noodle', 'Pancake',
    ],
  },
};

const duos = <String, List<(String, String)>>{
  'es': [
    ('Rey', 'Reina'), ('Sol', 'Luna'), ('Fuego', 'Hielo'), //
    ('Angel', 'Demonio'), ('Dia', 'Noche'), ('Cielo', 'Tierra'),
    ('Rayo', 'Trueno'), ('Lobo', 'Loba'), ('Luz', 'Sombra'),
    ('Principe', 'Princesa'), ('Romeo', 'Julieta'), ('Yin', 'Yang'),
  ],
  'pt': [
    ('Rei', 'Rainha'), ('Sol', 'Lua'), ('Fogo', 'Gelo'), //
    ('Anjo', 'Demonio'), ('Dia', 'Noite'), ('Ceu', 'Terra'),
    ('Raio', 'Trovao'), ('Lobo', 'Loba'), ('Luz', 'Sombra'),
    ('Principe', 'Princesa'), ('Romeu', 'Julieta'), ('Yin', 'Yang'),
  ],
  'en': [
    ('King', 'Queen'), ('Sun', 'Moon'), ('Fire', 'Ice'), //
    ('Angel', 'Demon'), ('Day', 'Night'), ('Sky', 'Earth'),
    ('Storm', 'Thunder'), ('Prince', 'Princess'), ('Light', 'Shadow'),
    ('Romeo', 'Juliet'), ('Yin', 'Yang'), ('Black', 'White'),
  ],
};
