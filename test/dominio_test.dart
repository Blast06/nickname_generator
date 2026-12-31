import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:nickname_generator/domain/adornos.dart';
import 'package:nickname_generator/domain/estilos.dart';
import 'package:nickname_generator/domain/ideas.dart';
import 'package:nickname_generator/domain/largo.dart';
import 'package:nickname_generator/domain/resenas.dart';
import 'package:nickname_generator/domain/simbolos.dart';

void main() {
  group('Largo', () {
    test('acepta de 3 a 12', () {
      expect(Largo.cabe('ab'), isFalse);
      expect(Largo.cabe('abc'), isTrue);
      expect(Largo.cabe('a' * 12), isTrue);
      expect(Largo.cabe('a' * 13), isFalse);
    });

    test('las letras de adorno y los emojis cuentan 2', () {
      expect(Largo.de('𝓙𝓾𝓵𝓲𝓸'), 10);
      expect(Largo.de('Julio🔥'), 7);
      expect(Largo.de('ᴊᴜʟɪᴏ'), 5);
    });
  });

  group('Estilos', () {
    test('hay al menos 40 y el primero no cambia nada', () {
      expect(estilos.length, greaterThanOrEqualTo(40));
      expect(estilos.first('Julio 06 🔥'), 'Julio 06 🔥');
    });

    test('todos cambian el nombre y ninguno se repite', () {
      final salidas = {for (final e in estilos) e('Guerrero')};
      expect(salidas.length, estilos.length);
    });

    test('los huecos de Unicode están cubiertos', () {
      const abc = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
      // Letras reservadas (sin dibujo) del bloque matemático.
      const sinDibujo = {
        0x1D455, 0x1D49D, 0x1D4A0, 0x1D4A1, 0x1D4A3, 0x1D4A4, 0x1D4A7, //
        0x1D4A8, 0x1D4AD, 0x1D4BA, 0x1D4BC, 0x1D4C4, 0x1D506, 0x1D50B,
        0x1D50C, 0x1D515, 0x1D51D, 0x1D53A, 0x1D53F, 0x1D545, 0x1D547,
        0x1D548, 0x1D549, 0x1D551,
      };
      for (final e in estilos) {
        final r = e(abc);
        expect(r.runes.toSet().intersection(sinDibujo), isEmpty, reason: r);
      }
    });

    test('las tildes usan la letra base y lo demás queda igual', () {
      final manuscrita = estilos[1];
      expect(manuscrita('Ñandú'), manuscrita('Nandu'));
      expect(manuscrita('ツ🔥'), 'ツ🔥');
    });
  });

  test(
    'adornos: los clásicos de la 1.1 siguen y no hay repetidos por tema',
    () {
      expect(adornos.first.vacio, isTrue);
      expect(
        adornos.where((a) => a.tema == TemaAdorno.clasicos).length,
        greaterThanOrEqualTo(69),
      );
      final vistos = <(String, String, TemaAdorno?)>{};
      for (final a in adornos) {
        expect(vistos.add((a.antes, a.despues, a.tema)), isTrue);
      }
      // Cada tema nuevo tiene de sobra para un nombre de 5 letras.
      for (final t in TemaAdorno.values.where(
        (t) => t != TemaAdorno.clasicos,
      )) {
        final caben = adornos.where(
          (a) => a.tema == t && Largo.cabe(a.aplicar('Julio')),
        );
        expect(caben.length, greaterThanOrEqualTo(12), reason: t.name);
      }
    },
  );

  test('símbolos: sin vacíos ni repetidos', () {
    for (final MapEntry(:key, :value) in simbolos.entries) {
      expect(value, isNotEmpty);
      expect(value.toSet().length, value.length, reason: key);
      expect(value.any((s) => s.trim().isEmpty), isFalse, reason: key);
    }
  });

  group('Ideas', () {
    test('todas caben, en los tres idiomas y todos los temas', () {
      for (var semilla = 0; semilla < 30; semilla++) {
        final g = GeneradorIdeas(azar: Random(semilla));
        for (final idioma in ['es', 'en', 'pt']) {
          for (final tema in TemaIdea.values) {
            final ideas = g.crear(tema, idioma);
            expect(ideas.length, 12);
            for (final i in ideas) {
              expect(Largo.cabe(i.nick), isTrue, reason: i.nick);
            }
          }
        }
      }
    });
  });

  group('Reseñas', () {
    final hoy = DateTime(2027, 1, 10);
    bool pedir({
      int copias = 3,
      bool anuncio = false,
      List<DateTime> pedidas = const [],
    }) => ReglasResenas.pedir(
      copias: copias,
      anuncioReciente: anuncio,
      pedidas: pedidas,
      hoy: hoy,
    );
    DateTime hace(int dias) => hoy.subtract(Duration(days: dias));

    test('desde el tercer nombre copiado y nunca con anuncio', () {
      expect(pedir(copias: 2), isFalse);
      expect(pedir(), isTrue);
      expect(pedir(anuncio: true), isFalse);
    });

    test('separadas 120 días y máximo 3 al año', () {
      expect(pedir(pedidas: [hace(119)]), isFalse);
      expect(pedir(pedidas: [hace(120)]), isTrue);
      expect(pedir(pedidas: [hace(130), hace(250), hace(364)]), isFalse);
      expect(pedir(pedidas: [hace(130), hace(250), hace(365)]), isTrue);
    });
  });
}
