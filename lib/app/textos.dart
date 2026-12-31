import 'package:get/get.dart';

/// Textos de la app. Las tres listas llevan las mismas claves (hay prueba).
class Textos extends Translations {
  static const idiomas = {'es': _es, 'en': _en, 'pt': _pt};

  @override
  Map<String, Map<String, String>> get keys => idiomas;
}

const _es = {
  'app': 'Nombres FF',
  'crear': 'Crear',
  'ideas': 'Ideas',
  'guardados': 'Guardados',
  'ajustes': 'Ajustes',
  'escribe': 'Escribe tu nombre',
  'ejemplo': 'Tu nick',
  'letras': 'Letras',
  'adornos': 'Adornos',
  'simbolos': 'Símbolos',
  'solo_caben': 'Solo los que caben en FF',
  'cabe': 'Cabe en FF',
  'muy_largo': 'Muy largo para FF',
  'muy_corto': 'Muy corto para FF',
  'copiar': 'Copiar',
  'copiado': '¡Copiado! Pégalo en el juego.',
  'favorito': 'Guardar en favoritos',
  'quitar_favorito': 'Quitar de favoritos',
  'nada_cabe':
      'Ninguno cabe con este nombre. Prueba uno más corto, quita el '
      'adorno o apaga «Solo los que caben en FF».',
  'espacios': 'El juego puede rechazar los espacios normales.',
  'cambiar_espacios': 'Usar invisibles',
  'espacio_invisible': 'Espacio invisible',
  'tema_guerrero': 'Guerrero',
  'tema_amor': 'Amor',
  'tema_estrellas': 'Estrellas',
  'tema_clan': 'Clan',
  'tema_clasicos': 'Clásicos',
  'tema_chica': 'Chica',
  'tema_terror': 'Terror',
  'tema_gracioso': 'Gracioso',
  'tema_duo': 'Dúo',
  'g_populares': 'Populares',
  'g_corazones': 'Corazones',
  'g_estrellas': 'Estrellas',
  'g_caritas': 'Caritas',
  'g_marcos': 'Marcos',
  'g_circulos': 'Círculos',
  'g_figuras': 'Figuras',
  'g_griego': 'Griego',
  'g_matematicas': 'Matemáticas',
  'g_emojis': 'Emojis',
  'mas_ideas': 'Más ideas',
  'editar': 'Editar',
  'favoritos': 'Favoritos',
  'historial': 'Historial',
  'sin_favoritos': 'Toca el corazón de un nombre para guardarlo aquí.',
  'sin_historial': 'Aquí aparecen los nombres que copies.',
  'borrar_historial': 'Borrar historial',
  'quitar_anuncios': 'Quitar los anuncios',
  'quitar_detalle':
      'Un solo pago, para siempre. Todas las letras y símbolos '
      'ya son gratis.',
  'quitar_por': 'Quitar anuncios por @precio',
  'un_momento': 'Un momento…',
  'restaurar': 'Restaurar compra',
  'sin_anuncios': 'Sin anuncios activado. ¡Gracias!',
  'compra_error': 'No se pudo completar la compra. Intenta más tarde.',
  'compra_nada': 'No encontramos una compra anterior con esta cuenta.',
  'compra_restaurada': 'Compra restaurada. Ya no verás anuncios.',
  'compra_gracias': '¡Gracias! Ya no verás anuncios.',
  'calificar': 'Calificar la app',
  'privacidad': 'Política de privacidad',
  'privacidad_anuncios': 'Privacidad de anuncios',
  'sin_enlace': 'No se pudo abrir el enlace',
  'como_pegar': 'Cómo poner el nombre en el juego',
  'como_pegar_pasos':
      '1. Copia el nombre.\n2. En el juego, abre tu perfil y '
      'toca el botón de cambiar nombre.\n3. Mantén el dedo en el campo y toca '
      'Pegar.\n\nSi el juego no lo acepta, prueba con menos adornos: cada '
      'versión del juego puede bloquear símbolos distintos.',
  'aviso_largo':
      'FF acepta de 3 a 12 caracteres. Algunas letras y emojis '
      'cuentan como 2, y la app ya lo tiene en cuenta. Es una estimación.',
  'aviso_marca': 'App independiente. No está afiliada a Garena ni a Free Fire.',
};

const _en = {
  'app': 'Nicknames FF',
  'crear': 'Create',
  'ideas': 'Ideas',
  'guardados': 'Saved',
  'ajustes': 'Settings',
  'escribe': 'Type your name',
  'ejemplo': 'Your nick',
  'letras': 'Fonts',
  'adornos': 'Frames',
  'simbolos': 'Symbols',
  'solo_caben': 'Only names that fit in FF',
  'cabe': 'Fits in FF',
  'muy_largo': 'Too long for FF',
  'muy_corto': 'Too short for FF',
  'copiar': 'Copy',
  'copiado': 'Copied! Paste it in the game.',
  'favorito': 'Add to favorites',
  'quitar_favorito': 'Remove from favorites',
  'nada_cabe':
      'Nothing fits with this name. Try a shorter one, remove the '
      'frame or turn off “Only names that fit in FF”.',
  'espacios': 'The game may reject regular spaces.',
  'cambiar_espacios': 'Use invisible ones',
  'espacio_invisible': 'Invisible space',
  'tema_guerrero': 'Warrior',
  'tema_amor': 'Love',
  'tema_estrellas': 'Stars',
  'tema_clan': 'Clan',
  'tema_clasicos': 'Classic',
  'tema_chica': 'Girl',
  'tema_terror': 'Horror',
  'tema_gracioso': 'Funny',
  'tema_duo': 'Duo',
  'g_populares': 'Popular',
  'g_corazones': 'Hearts',
  'g_estrellas': 'Stars',
  'g_caritas': 'Faces',
  'g_marcos': 'Brackets',
  'g_circulos': 'Circles',
  'g_figuras': 'Shapes',
  'g_griego': 'Greek',
  'g_matematicas': 'Math',
  'g_emojis': 'Emojis',
  'mas_ideas': 'More ideas',
  'editar': 'Edit',
  'favoritos': 'Favorites',
  'historial': 'History',
  'sin_favoritos': 'Tap the heart on a name to save it here.',
  'sin_historial': 'Names you copy show up here.',
  'borrar_historial': 'Clear history',
  'quitar_anuncios': 'Remove ads',
  'quitar_detalle':
      'One payment, forever. Every font and symbol is already '
      'free.',
  'quitar_por': 'Remove ads for @precio',
  'un_momento': 'One moment…',
  'restaurar': 'Restore purchase',
  'sin_anuncios': 'Ads removed. Thank you!',
  'compra_error': 'The purchase could not be completed. Try again later.',
  'compra_nada': 'We found no previous purchase on this account.',
  'compra_restaurada': 'Purchase restored. No more ads.',
  'compra_gracias': 'Thank you! No more ads.',
  'calificar': 'Rate the app',
  'privacidad': 'Privacy policy',
  'privacidad_anuncios': 'Ad privacy',
  'sin_enlace': 'Could not open the link',
  'como_pegar': 'How to use the name in the game',
  'como_pegar_pasos':
      '1. Copy the name.\n2. In the game, open your profile '
      'and tap the change name button.\n3. Hold the field and tap Paste.\n\n'
      'If the game rejects it, try fewer symbols: each game version can block '
      'different ones.',
  'aviso_largo':
      'FF accepts 3 to 12 characters. Some letters and emojis count '
      'as 2, and the app already accounts for that. It is an estimate.',
  'aviso_marca': 'Independent app. Not affiliated with Garena or Free Fire.',
};

const _pt = {
  'app': 'Nomes FF',
  'crear': 'Criar',
  'ideas': 'Ideias',
  'guardados': 'Salvos',
  'ajustes': 'Ajustes',
  'escribe': 'Digite seu nome',
  'ejemplo': 'Seu nick',
  'letras': 'Letras',
  'adornos': 'Enfeites',
  'simbolos': 'Símbolos',
  'solo_caben': 'Só os que cabem no FF',
  'cabe': 'Cabe no FF',
  'muy_largo': 'Longo demais para o FF',
  'muy_corto': 'Curto demais para o FF',
  'copiar': 'Copiar',
  'copiado': 'Copiado! Cole no jogo.',
  'favorito': 'Salvar nos favoritos',
  'quitar_favorito': 'Tirar dos favoritos',
  'nada_cabe':
      'Nenhum cabe com este nome. Tente um mais curto, tire o enfeite '
      'ou desligue «Só os que cabem no FF».',
  'espacios': 'O jogo pode recusar espaços normais.',
  'cambiar_espacios': 'Usar invisíveis',
  'espacio_invisible': 'Espaço invisível',
  'tema_guerrero': 'Guerreiro',
  'tema_amor': 'Amor',
  'tema_estrellas': 'Estrelas',
  'tema_clan': 'Clã',
  'tema_clasicos': 'Clássicos',
  'tema_chica': 'Garota',
  'tema_terror': 'Terror',
  'tema_gracioso': 'Engraçado',
  'tema_duo': 'Dupla',
  'g_populares': 'Populares',
  'g_corazones': 'Corações',
  'g_estrellas': 'Estrelas',
  'g_caritas': 'Carinhas',
  'g_marcos': 'Molduras',
  'g_circulos': 'Círculos',
  'g_figuras': 'Figuras',
  'g_griego': 'Grego',
  'g_matematicas': 'Matemática',
  'g_emojis': 'Emojis',
  'mas_ideas': 'Mais ideias',
  'editar': 'Editar',
  'favoritos': 'Favoritos',
  'historial': 'Histórico',
  'sin_favoritos': 'Toque no coração de um nome para salvar aqui.',
  'sin_historial': 'Os nomes que você copiar aparecem aqui.',
  'borrar_historial': 'Limpar histórico',
  'quitar_anuncios': 'Remover anúncios',
  'quitar_detalle':
      'Um único pagamento, para sempre. Todas as letras e '
      'símbolos já são grátis.',
  'quitar_por': 'Remover anúncios por @precio',
  'un_momento': 'Um momento…',
  'restaurar': 'Restaurar compra',
  'sin_anuncios': 'Anúncios removidos. Obrigado!',
  'compra_error': 'Não foi possível concluir a compra. Tente mais tarde.',
  'compra_nada': 'Não encontramos uma compra anterior nesta conta.',
  'compra_restaurada': 'Compra restaurada. Chega de anúncios.',
  'compra_gracias': 'Obrigado! Chega de anúncios.',
  'calificar': 'Avaliar o app',
  'privacidad': 'Política de privacidade',
  'privacidad_anuncios': 'Privacidade dos anúncios',
  'sin_enlace': 'Não foi possível abrir o link',
  'como_pegar': 'Como colocar o nome no jogo',
  'como_pegar_pasos':
      '1. Copie o nome.\n2. No jogo, abra seu perfil e toque '
      'no botão de mudar o nome.\n3. Segure o campo e toque em Colar.\n\nSe o '
      'jogo não aceitar, tente com menos símbolos: cada versão do jogo pode '
      'bloquear símbolos diferentes.',
  'aviso_largo':
      'O FF aceita de 3 a 12 caracteres. Algumas letras e emojis '
      'contam como 2, e o app já considera isso. É uma estimativa.',
  'aviso_marca':
      'App independente. Não tem vínculo com a Garena nem com o Free Fire.',
};
