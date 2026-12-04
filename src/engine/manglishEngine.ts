const WORD_OVERRIDES: Record<string, string> = {
  malayalam: 'മലയാളം',
  arabimalayalam: 'അറബിമലയാളം',
  keralam: 'കേരളം',
  kerala: 'കേരള',
  palli: 'പള്ളി',
  vellam: 'വെള്ളം',
  veedu: 'വീട്',
  naadu: 'നാട്',
  kaadu: 'കാട്',
  ente: 'എന്റെ',
  avante: 'അവന്റെ',
  ninte: 'നിന്റെ',
  njangal: 'ഞങ്ങൾ',
  ningal: 'നിങ്ങൾ',
  koottukaar: 'കൂട്ടുകാർ',
  koottukar: 'കൂട്ടുകാർ',
  kuttikal: 'കുട്ടികൾ',
  dukkham: 'ദുഃഖം',
  duHkham: 'ദുഃഖം',
  duHkhAm: 'ദുഃഖം',
  namaskaram: 'നമസ്കാരം',
  salam: 'സലാം',
  assalamu: 'അസ്സലാമു',
  alaikum: 'അലൈക്കും',
  warahmathullahi: 'വറഹ്മത്തുല്ലാഹി',
  wabarakathuhu: 'വബറകാതുഹു',
  madrasa: 'മദ്രസ',
  usthad: 'ഉസ്താദ്',
  ambalam: 'അമ്പലം',
  kitab: 'കിതാബ്',
  bismillah: 'ബിസ്മില്ലാഹ്',
  alhamdulillah: 'അൽഹംദുലില്ലാഹ്',
  mashallah: 'മാഷാ അല്ലാഹ്',
  inshallah: 'ഇൻഷാ അല്ലാഹ്',
  subhanallah: 'സുബ്ഹാനല്ലാഹ്',
  allahu: 'അല്ലാഹു',
  akbar: 'അക്ബർ',
  rasool: 'റസൂൽ',
  nabi: 'നബി',
  dua: 'ദുആ',
  sukham: 'സുഖം',
  sukhamaano: 'സുഖമാണോ',
  nanni: 'നന്ദി',
  vidyalayam: 'വിദ്യാലയം',
  pusthakam: 'പുസ്തകം',
  amma: 'അമ്മ',
  uppa: 'ഉപ്പ',
  umma: 'ഉമ്മ',
  mazha: 'മഴ',
  aksharam: 'അക്ഷരം',
  bhasha: 'ഭാഷ',
  bhakthi: 'ഭക്തി',
  phalam: 'ഫലം',
  buddhi: 'ബുദ്ധി',
  khadim: 'ഖാദിം',
  santhosham: 'സന്തോഷം',
  kudumbam: 'കുടുംബം',
  jeevitham: 'ജീവിതം',
  samayam: 'സമയം',
  divasam: 'ദിവസം',
  raathri: 'രാത്രി',
  ravile: 'രാവിലെ',
  nalla: 'നല്ല',
  valiya: 'വലിയ',
  cheriya: 'ചെറിയ',
  ellavarum: 'എല്ലാവരും',
  innu: 'ഇന്ന്',
  naale: 'നാളെ',
  innale: 'ഇന്നലെ',
  evide: 'എവിടെ',
  enthu: 'എന്ത്',
  aaranu: 'ആരാണ്',
  varoo: 'വരൂ',
  pokam: 'പോകാം',
  padikkam: 'പഠിക്കാം',
  ezhutham: 'എഴുതാം',
  vayikkam: 'വായിക്കാം',
};

const CONSONANTS: ReadonlyArray<[string, string]> = [
  ['ksh', 'ക്ഷ'],
  ['chh', 'ഛ'],
  ['nth', 'ന്ത'],
  ['ndh', 'ന്ധ'],
  ['ntr', 'ന്റ'],
  ['kh', 'ഖ'],
  ['gh', 'ഘ'],
  ['ng', 'ങ'],
  ['ch', 'ച'],
  ['jh', 'ഝ'],
  ['nj', 'ഞ'],
  ['Th', 'ഠ'],
  ['Dh', 'ഢ'],
  ['th', 'ത'],
  ['dh', 'ധ'],
  ['ph', 'ഫ'],
  ['bh', 'ഭ'],
  ['sh', 'ശ'],
  ['Sh', 'ഷ'],
  ['zh', 'ഴ'],
  ['nt', 'ന്റ'],
  ['tt', 'റ്റ'],
  ['rr', 'റ്റ'],
  ['k', 'ക'],
  ['g', 'ഗ'],
  ['c', 'ച'],
  ['j', 'ജ'],
  ['T', 'ട'],
  ['D', 'ഡ'],
  ['N', 'ണ'],
  ['t', 'ത'],
  ['d', 'ദ'],
  ['n', 'ന'],
  ['p', 'പ'],
  ['f', 'ഫ'],
  ['b', 'ബ'],
  ['m', 'മ'],
  ['y', 'യ'],
  ['r', 'ര'],
  ['l', 'ല'],
  ['v', 'വ'],
  ['w', 'വ'],
  ['S', 'ഷ'],
  ['s', 'സ'],
  ['h', 'ഹ'],
  ['L', 'ള'],
  ['R', 'റ'],
  ['z', 'ഴ'],
  ['x', 'ക്ഷ'],
];

const VOWELS: ReadonlyArray<[string, string, string]> = [
  ['aa', 'ആ', 'ാ'],
  ['ee', 'ഈ', 'ീ'],
  ['ii', 'ഈ', 'ീ'],
  ['oo', 'ഊ', 'ൂ'],
  ['uu', 'ഊ', 'ൂ'],
  ['ai', 'ഐ', 'ൈ'],
  ['au', 'ഔ', 'ൗ'],
  ['ou', 'ഔ', 'ൗ'],
  ['ae', 'ഏ', 'േ'],
  ['A', 'ആ', 'ാ'],
  ['I', 'ഈ', 'ീ'],
  ['U', 'ഊ', 'ൂ'],
  ['E', 'ഏ', 'േ'],
  ['O', 'ഓ', 'ോ'],
  ['a', 'അ', ''],
  ['i', 'ഇ', 'ി'],
  ['u', 'ഉ', 'ു'],
  ['e', 'എ', 'െ'],
  ['o', 'ഒ', 'ൊ'],
];

const FINAL_CHILLU: Record<string, string> = {
  ന: 'ൻ',
  ണ: 'ൺ',
  ര: 'ർ',
  ല: 'ൽ',
  ള: 'ൾ',
  മ: 'ം',
};

function convertWord(word: string): string {
  if (!word) return '';
  if (WORD_OVERRIDES[word]) return WORD_OVERRIDES[word];
  const lower = word.toLowerCase();
  if (WORD_OVERRIDES[lower]) return WORD_OVERRIDES[lower];

  let out = '';
  let i = 0;
  const len = word.length;

  const matchCons = (pos: number) =>
    CONSONANTS.find(([roman]) => word.startsWith(roman, pos));
  const matchVowel = (pos: number) =>
    VOWELS.find(([roman]) => word.startsWith(roman, pos));

  while (i < len) {
    const ch = word[i];
    if (ch === 'H') {
      out += 'ഃ';
      i++;
      continue;
    }

    if (
      i + 1 < len &&
      word[i] === word[i + 1] &&
      !'aeiouAEIOUtr'.includes(ch)
    ) {
      const cMatch = matchCons(i);
      if (cMatch && cMatch[0].length === 1) {
        out += cMatch[1] + '്';
        i += 1;
        continue;
      }
    }

    const cMatch = matchCons(i);
    if (cMatch) {
      const mlCons = cMatch[1];
      i += cMatch[0].length;

      const vMatch = matchVowel(i);
      if (vMatch) {
        out += mlCons + vMatch[2];
        i += vMatch[0].length;
      } else {
        const isEnd = i >= len;
        if (isEnd && FINAL_CHILLU[mlCons] && !out.endsWith('്')) {
          out += FINAL_CHILLU[mlCons];
        } else if (
          mlCons === 'മ' &&
          i < len &&
          'pbfm'.includes(word[i].toLowerCase())
        ) {
          out += 'ം';
        } else {
          out += mlCons + '്';
        }
      }
      continue;
    }

    const vMatch = matchVowel(i);
    if (vMatch) {
      out += vMatch[1];
      i += vMatch[0].length;
      continue;
    }

    out += ch;
    i++;
  }

  return out;
}

export function manglishToMalayalam(input: string): string {
  if (!input) return '';
  return input.replace(/[a-zA-Z]+/g, (word) => convertWord(word));
}
