/// Počasí a vítr slovy: světové strany, síla větru, popis podle kódu.
library;

/// Světová strana, odkud vítr fouká (S, SV, V, …).
String svetovaStrana(double stupne) {
  const strany = ['S', 'SV', 'V', 'JV', 'J', 'JZ', 'Z', 'SZ'];
  return strany[((stupne % 360) / 45).round() % 8];
}

/// Pod touto rychlostí (m/s) je bezvětří a směr větru nic neříká.
const bezvetri = 0.3;

/// Slovní síla větru podle Beaufortovy stupnice (rychlost v m/s).
String silaVetru(double ms) => switch (ms) {
  _ when ms.isNaN => 'Vítr neznámý',
  < bezvetri => 'Bezvětří',
  < 1.6 => 'Vánek',
  < 3.4 => 'Slabý vítr',
  < 5.5 => 'Mírný vítr',
  < 8.0 => 'Dosti čerstvý vítr',
  < 10.8 => 'Čerstvý vítr',
  < 13.9 => 'Silný vítr',
  < 17.2 => 'Prudký vítr',
  < 20.8 => 'Bouřlivý vítr',
  < 24.5 => 'Vichřice',
  < 28.5 => 'Silná vichřice',
  < 32.7 => 'Mohutná vichřice',
  _ => 'Orkán',
};

int _osmina(double stupne) => ((stupne % 360) / 45).round() % 8;

/// Odkud vítr fouká, slovy.
String odkudFouka(double stupne) => const [
  'od severu',
  'od severovýchodu',
  'od východu',
  'od jihovýchodu',
  'od jihu',
  'od jihozápadu',
  'od západu',
  'od severozápadu',
][_osmina(stupne)];

/// Odkud vítr fouká, za slovem vítr: „vítr z jihozápadu“.
String zeStrany(double stupne) => const [
  'ze severu',
  'ze severovýchodu',
  'z východu',
  'z jihovýchodu',
  'z jihu',
  'z jihozápadu',
  'ze západu',
  'ze severozápadu',
][_osmina(stupne)];

/// Totéž zkratkou: „z JZ“, „ze S“.
String zeStranyZkratkou(double stupne) {
  final strana = svetovaStrana(stupne);
  return '${strana.startsWith('S') || strana == 'Z' ? 'ze' : 'z'} $strana';
}

/// Směr, který má smysl ukázat šipkou. Při bezvětří nebo neznámém směru null.
double? smerSipky(double vitr, double? smer) => vitr < bezvetri || vitr.isNaN ? null : smer;

/// Kam vítr nese pach, slovy (opačně, než odkud fouká).
String kamNesePach(double stupne) => const [
  'na jih',
  'na jihozápad',
  'na západ',
  'na severozápad',
  'na sever',
  'na severovýchod',
  'na východ',
  'na jihovýchod',
][_osmina(stupne)];

/// Popis počasí podle WMO kódu.
String popisPocasi(int? kod) => switch (kod) {
  0 => 'Jasno',
  1 => 'Skoro jasno',
  2 => 'Polojasno',
  3 => 'Zataženo',
  45 || 48 => 'Mlha',
  51 || 53 || 55 => 'Mrholení',
  56 || 57 => 'Mrznoucí mrholení',
  61 => 'Slabý déšť',
  63 => 'Déšť',
  65 => 'Silný déšť',
  66 || 67 => 'Mrznoucí déšť',
  71 => 'Slabé sněžení',
  73 => 'Sněžení',
  75 => 'Silné sněžení',
  77 => 'Sněhová zrna',
  80 || 81 => 'Přeháňky',
  82 => 'Silné přeháňky',
  85 || 86 => 'Sněhové přeháňky',
  95 => 'Bouřka',
  96 || 99 => 'Bouřka s kroupami',
  _ => '–',
};
