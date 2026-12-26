// Převede Noto Sans na písma pro MapLibre (popisky v mapě bez internetu).
// Rozsahy: latinka s češtinou, řečtina, azbuka a typografické znaky.
const fs = require('fs');
const path = require('path');
const fontnik = require('fontnik');

const koren = path.resolve(__dirname, '../..');
const rozsahy = [0, 256, 512, 768, 1024, 7680, 8192];

for (const rez of ['Regular', 'Bold']) {
  const font = fs.readFileSync(path.join(koren, `assets/fonts/NotoSans-${rez}.ttf`));
  // Bez mezer v názvu složky, Flutter by je v balíčku zakódoval a mapa by písmo nenašla.
  const slozka = path.join(koren, `assets/mapy/pisma/NotoSans-${rez}`);
  fs.mkdirSync(slozka, { recursive: true });
  for (const start of rozsahy) {
    fontnik.range({ font, start, end: start + 255 }, (chyba, data) => {
      if (chyba) throw chyba;
      fs.writeFileSync(path.join(slozka, `${start}-${start + 255}.pbf`), data);
    });
  }
}
