import 'package:characters/characters.dart';

/// Cambia las letras de un texto. Lo que no conoce (símbolos, emojis) lo deja
/// igual.
typedef Estilo = String Function(String texto);

const _mayus = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
const _minus = 'abcdefghijklmnopqrstuvwxyz';
const _digitos = '0123456789';

/// Unicode no tiene letras de adorno con tilde: se usa la letra base.
const _sinTilde = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', //
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
  'ñ': 'n', 'ç': 'c',
};

String _base(String letra) {
  final simple = _sinTilde[letra.toLowerCase()];
  if (simple == null) return letra;
  return letra == letra.toLowerCase() ? simple : simple.toUpperCase();
}

Estilo _mapa(Map<String, String> mapa) =>
    (texto) => texto.characters.map((c) => mapa[_base(c)] ?? c).join();

/// Alfabetos seguidos en Unicode: el código de la A, de la a y del 0.
/// [huecos] son las letras que Unicode puso en otro lugar.
Estilo _corrido(int? may, int? min, {int? cero, String huecos = ''}) {
  final mapa = <String, String>{};
  void llenar(String letras, int? desde) {
    if (desde == null) return;
    for (var i = 0; i < letras.length; i++) {
      mapa[letras[i]] = String.fromCharCode(desde + i);
    }
  }

  llenar(_mayus, may);
  llenar(_minus, min);
  llenar(_digitos, cero);
  final h = huecos.characters.toList();
  for (var i = 0; i + 1 < h.length; i += 2) {
    mapa[h[i]] = h[i + 1];
  }
  return _mapa(mapa);
}

/// Alfabeto escrito a mano: 26 signos, y los 10 números si cambian. Sin
/// [may], las mayúsculas usan los mismos signos.
Estilo _tabla(String min, {String? may, String? numeros}) {
  final a = min.characters.toList();
  final b = (may ?? min).characters.toList();
  final n = (numeros ?? _digitos).characters.toList();
  assert(a.length == 26 && b.length == 26 && n.length == 10, min);
  return _mapa({
    for (var i = 0; i < 26; i++) ...{_minus[i]: a[i], _mayus[i]: b[i]},
    for (var i = 0; i < 10; i++) _digitos[i]: n[i],
  });
}

/// Pone una marca encima o debajo de cada letra.
Estilo _marca(String marca) =>
    (t) => t.characters.map((c) => c.trim().isEmpty ? c : '$c$marca').join();

Estilo _entre(String signo) =>
    (t) => t.characters.join(signo);

final _alReves = _tabla(
  'ɐqɔpǝɟƃɥᴉɾʞlɯuodbɹsʇnʌʍxʎz',
  may: '∀ꓭƆꓷƎℲ⅁HIſꓘ⅂WNOԀΌꓤS⊥∩ΛMX⅄Z',
  numeros: '0ƖᄅƐㄣϛ9ㄥ86',
);

String _alternado(String t) {
  var i = 0;
  return t.characters.map((c) {
    if (c.toLowerCase() == c.toUpperCase()) return c;
    return (i++).isEven ? c.toLowerCase() : c.toUpperCase();
  }).join();
}

/// Todos los estilos. El primero es el texto tal cual. Van mezclados a
/// propósito: arriba, los más vistosos y los que ocupan 1 por letra.
final List<Estilo> estilos = List.unmodifiable(<Estilo>[
  (t) => t,
  _corrido(0x1D4D0, 0x1D4EA), // 𝓐𝓑𝓒
  _tabla('ᴀʙᴄᴅᴇꜰɢʜɪᴊᴋʟᴍɴᴏᴘǫʀꜱᴛᴜᴠᴡxʏᴢ'),
  _corrido(0x1D56C, 0x1D586), // 𝕬𝕭𝕮
  _tabla('卂乃匚ᗪ乇千Ꮆ卄丨ﾌҜㄥ爪几ㄖ卩Ɋ尺丂ㄒㄩᐯ山乂ㄚ乙'),
  _tabla('₳฿₵ĐɆ₣₲ⱧłJ₭Ⱡ₥₦Ø₱QⱤ₴₮ɄV₩ӾɎⱫ'),
  _corrido(0x1D538, 0x1D552, cero: 0x1D7D8, huecos: 'CℂHℍNℕPℙQℚRℝZℤ'),
  _tabla('ΛBCDΣFGΉIJKLMПΘPQЯSƬUVЩXΥZ'),
  _corrido(0x24B6, 0x24D0, huecos: '0⓪1①2②3③4④5⑤6⑥7⑦8⑧9⑨'),
  _tabla('αв¢∂єƒgнιנкℓмησρqяѕтυνωχуz'),
  _corrido(0xFF21, 0xFF41, cero: 0xFF10), // ＡＢＣ
  _tabla('ąცƈɖɛʄɠɧıʝƙƖɱŋơ℘զཞʂɬų۷ῳҳყʑ'),
  _corrido(0x1D400, 0x1D41A, cero: 0x1D7CE), // 𝐀𝐁𝐂
  _tabla('ᗩᗷᑕᗪEᖴGᕼIᒍKᒪᗰᑎOᑭᑫᖇᔕTᑌᐯᗯ᙭Yᘔ'),
  _corrido(0x1F150, 0x1F150), // 🅐🅑🅒
  _tabla('ДБCDЄFGHЇJКLМИФPQЯSГЦVЩЖУZ'),
  _corrido(0x1F130, 0x1F130), // 🄰🄱🄲
  _tabla('ค๒ς๔єŦɠђเןкɭ๓ภ๏קợгรՇยשฬאץչ'),
  _corrido(0x1D504, 0x1D51E, huecos: 'CℭHℌIℑRℜZℨ'), // 𝔄𝔅
  _tabla('ÄBÇDËFGHÏJKLMÑÖPQRŠTÜVWXŸŽ'),
  _corrido(0x1F170, 0x1F170), // 🅰🅱
  _tabla('48CD3F6H1JKLMN0PQR57UVWXY2'),
  _corrido(0x1D468, 0x1D482), // 𝑨𝑩𝑪
  _tabla('ᵃᵇᶜᵈᵉᶠᵍʰⁱʲᵏˡᵐⁿᵒᵖᵠʳˢᵗᵘᵛʷˣʸᶻ', numeros: '⁰¹²³⁴⁵⁶⁷⁸⁹'),
  _corrido(0x1D5D4, 0x1D5EE, cero: 0x1D7EC), // 𝗔𝗕𝗖
  _tabla('ĂβČĎĔŦĞĤĨĴĶĹМŃŐРQŔŚŤÚVŴЖŶŹ'),
  _corrido(0x1D63C, 0x1D656), // 𝘼𝘽𝘾
  _tabla('ꍏꌃꏳꀷꏂꎇꁅꀍꀤ꒻ꀘ꒒ꎭꈤꂦᖘꆰꋪꌚ꓄ꀎᐯꅏꊼꌩꁴ'),
  _corrido(0x1D670, 0x1D68A, cero: 0x1D7F6), // 𝙰𝙱𝙲
  _tabla('ꪖ᥇ᥴᦔꫀᠻᧁꫝ꠸᧒ᛕꪶꪑꪀꪮρꪇ᥅ᦓꪻꪊꪜ᭙᥊ꪗɀ'),
  _corrido(0x1D49C, 0x1D4B6, huecos: 'BℬEℰFℱHℋIℐLℒMℳRℛeℯgℊoℴ'), // 𝒜ℬ𝒞
  _tabla('ልጌርዕቿቻኗዘጎጋጕረጠክዐየዒዪነፕሁሀሠሸሃጊ'),
  _corrido(0x1D608, 0x1D622), // 𝘈𝘉𝘊
  _corrido(0x1D434, 0x1D44E, huecos: 'hℎ'), // 𝐴𝐵𝐶
  _corrido(0x1D5A0, 0x1D5BA, cero: 0x1D7E2), // 𝖠𝖡𝖢
  _corrido(0x249C, 0x249C), // ⒜⒝⒞
  _alternado,
  (t) => _alReves(t).characters.toList().reversed.join(),
  _marca('\u0336'), // tachado
  _marca('\u0332'), // subrayado
  _marca('\u0333'), // subrayado doble
  _marca('\u0337'), // barra
  _marca('\u0305'), // línea encima
  _marca('\u0308'), // puntos encima
  _entre('·'),
  _entre('♥'),
  _entre('★'),
]);
