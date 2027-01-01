// Láminas de la App Store, desde build/capturas (tool/capturas_test.dart):
//   FLUTTER_ROOT=... node tool/tienda/generar.js   → build/tienda/
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const raiz = path.resolve(__dirname, '../..');
const textos = {
  es: [['Tu nombre,|con estilo', 'Más de 40 estilos de letra'], ['¿Cabe en FF?|Míralo aquí', 'Cuenta los 12 caracteres por ti'],
    ['Símbolos para|cada nick', 'Estrellas, corazones, caritas y más'], ['Ideas listas|para copiar', 'Guerrero, chica, terror, gracioso y dúo'],
    ['Guarda tus|favoritos', 'Y vuelve a los que ya copiaste']],
  en: [['Your name,|with style', '40+ letter styles'], ['Fits in FF?|See it here', 'It counts the 12 characters for you'],
    ['Symbols for|every nickname', 'Stars, hearts, faces and more'], ['Ideas ready|to copy', 'Warrior, girl, horror, funny and duo'],
    ['Save your|favorites', 'And go back to names you copied']],
  pt: [['Seu nome,|com estilo', 'Mais de 40 estilos de letra'], ['Cabe no FF?|Veja aqui', 'Conta os 12 caracteres para você'],
    ['Símbolos para|cada nick', 'Estrelas, corações, carinhas e mais'], ['Ideias prontas|para copiar', 'Guerreiro, garota, terror e mais'],
    ['Salve seus|favoritos', 'E volte aos que você já copiou']],
};
const archivos = ['1_letras', '2_adornos', '3_simbolos', '4_ideas', '5_guardados'];
const tamanos = { 'iphone_6.9': [440, 956, 3, 'telefono'], 'iphone_6.3': [402, 874, 3, 'telefono'], ipad_13: [1032, 1376, 2, 'ipad'] };
(async () => {
  for (const g of ['Black', 'Medium']) fs.copyFileSync(
    `${process.env.FLUTTER_ROOT}/bin/cache/artifacts/material_fonts/Roboto-${g}.ttf`, `${raiz}/build/${g}.ttf`);
  fs.copyFileSync(`${__dirname}/lamina.html`, `${raiz}/build/lamina.html`);
  const nav = await chromium.launch();
  for (const [t, [width, height, deviceScaleFactor, origen]] of Object.entries(tamanos)) {
    const pag = await nav.newPage({ viewport: { width, height }, deviceScaleFactor });
    for (const [idioma, lista] of Object.entries(textos)) for (const [n, [h, s]] of lista.entries()) {
      const q = new URLSearchParams({ h, s, img: `capturas/${origen}/${idioma}/${archivos[n]}.png`, ipad: origen === 'ipad' ? '1' : '' });
      await pag.goto(`file://${raiz}/build/lamina.html?${q}`);
      await pag.evaluate(() => Promise.all([document.fonts.ready, document.getElementById('i').decode()]));
      const dir = `${raiz}/build/tienda/${idioma}/${t}`;
      fs.mkdirSync(dir, { recursive: true });
      await pag.screenshot({ path: `${dir}/${archivos[n]}.png` });
    }
    await pag.close();
  }
  await nav.close();
})();
