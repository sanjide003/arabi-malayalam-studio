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
  salaam: 'സലാം',
  assalamu: 'അസ്സലാമു',
  assalam: 'അസ്സലാം',
  alaikum: 'അലൈക്കും',
  alaykum: 'അലൈക്കും',
  warahmathullahi: 'വറഹ്മത്തുല്ലാഹി',
  warahmatullahi: 'വറഹ്മത്തുല്ലാഹി',
  wabarakathuhu: 'വബറകാതുഹു',
  wabarakatuhu: 'വബറകാതുഹു',
  madrasa: 'മദ്രസ',
  usthad: 'ഉസ്താദ്',
  ustad: 'ഉസ്താദ്',
  ambalam: 'അമ്പലം',
  kitab: 'കിതാബ്',
  bismillah: 'ബിസ്മില്ലാഹ്',
  bismi: 'ബിസ്മി',
  alhamdulillah: 'അൽഹംദുലില്ലാഹ്',
  walhamdulillah: 'വൽഹംദുലില്ലാഹ്',
  lillahi: 'ലില്ലാഹി',
  mashallah: 'മാഷാഅല്ലാഹ്',
  inshallah: 'ഇൻഷാഅല്ലാഹ്',
  subhanallah: 'സുബ്ഹാനല്ലാഹ്',
  astaghfirullah: 'അസ്തഗ്ഫിറുല്ലാഹ്',
  jazakallah: 'ജസാക്കല്ലാഹ്',
  khairan: 'ഖൈറൻ',
  khair: 'ഖൈർ',
  ameen: 'ആമീൻ',
  amin: 'ആമീൻ',
  shukran: 'ശുക്രൻ',
  marhaban: 'മർഹബൻ',
  marhaba: 'മർഹബ',
  ahlan: 'അഹ്ലൻ',
  allahu: 'അല്ലാഹു',
  allah: 'അല്ലാഹ്',
  akbar: 'അക്ബർ',
  rasool: 'റസൂൽ',
  rasul: 'റസൂൽ',
  nabi: 'നബി',
  dua: 'ദുആ',
  quran: 'ഖുർആൻ',
  islam: 'ഇസ്ലാം',
  iman: 'ഈമാൻ',
  eeman: 'ഈമാൻ',
  masjid: 'മസ്ജിദ്',
  makkah: 'മക്ക',
  madina: 'മദീന',
  madinah: 'മദീന',
  ramadan: 'റമദാൻ',
  ramzan: 'റംസാൻ',
  eid: 'ഈദ്',
  mubarak: 'മുബാറക്',
  zakat: 'സകാത്ത്',
  zakah: 'സകാത്ത്',
  salat: 'സ്വലാത്ത്',
  swalat: 'സ്വലാത്ത്',
  hajj: 'ഹജ്ജ്',
  umrah: 'ഉംറ',
  hadith: 'ഹദീസ്',
  hadees: 'ഹദീസ്',
  sunnah: 'സുന്നത്ത്',
  halal: 'ഹലാൽ',
  haram: 'ഹറാം',
  taqwa: 'തഖ്വ',
  ihsan: 'ഇഹ്സാൻ',
  rahmath: 'റഹ്മത്ത്',
  rahmat: 'റഹ്മത്ത്',
  barakah: 'ബറക്കത്ത്',
  barakath: 'ബറക്കത്ത്',
  hidayah: 'ഹിദായത്ത്',
  hidayath: 'ഹിദായത്ത്',
  maghfirah: 'മഗ്ഫിറത്ത്',
  jannah: 'ജന്നത്ത്',
  ilm: 'ഇൽമ്',
  haqq: 'ഹഖ്',
  shukr: 'ശുക്ർ',
  sabr: 'സ്വബ്ർ',
  tawfiq: 'തൗഫീഖ്',
  taufeeq: 'തൗഫീഖ്',
  // Common Arabic & Muslim Names
  muhammad: 'മുഹമ്മദ്',
  mohammed: 'മുഹമ്മദ്',
  muhammed: 'മുഹമ്മദ്',
  ahmad: 'അഹ്മദ്',
  ahmed: 'അഹ്മദ്',
  abdullah: 'അബ്ദുല്ല',
  abdul: 'അബ്ദുൽ',
  abdurrahman: 'അബ്ദുറഹ്മാൻ',
  rahman: 'റഹ്മാൻ',
  raheem: 'റഹീം',
  rahim: 'റഹീം',
  kareem: 'കരീം',
  karim: 'കരീം',
  hakeem: 'ഹകീം',
  hakim: 'ഹകീം',
  razak: 'റസാഖ്',
  razzaq: 'റസാഖ്',
  ibrahim: 'ഇബ്രാഹീം',
  ismail: 'ഇസ്മായീൽ',
  ishaq: 'ഇസ്ഹാഖ്',
  yaqoob: 'യാഖൂബ്',
  yakoob: 'യാഖൂബ്',
  yusuf: 'യൂസുഫ്',
  yousuf: 'യൂസുഫ്',
  musa: 'മൂസ',
  moosa: 'മൂസ',
  isa: 'ഈസ',
  eesa: 'ഈസ',
  dawood: 'ദാവൂദ്',
  daud: 'ദാവൂദ്',
  sulaiman: 'സുലൈമാൻ',
  suleman: 'സുലൈമാൻ',
  nuh: 'നൂഹ്',
  nooh: 'നൂഹ്',
  adam: 'ആദം',
  ali: 'അലി',
  umar: 'ഉമർ',
  omar: 'ഉമർ',
  uthman: 'ഉസ്മാൻ',
  usman: 'ഉസ്മാൻ',
  abubakr: 'അബൂബക്കർ',
  abubakar: 'അബൂബക്കർ',
  hasan: 'ഹസൻ',
  hassan: 'ഹസൻ',
  hussain: 'ഹുസൈൻ',
  hussein: 'ഹുസൈൻ',
  bilal: 'ബിലാൽ',
  salman: 'സൽമാൻ',
  zaid: 'സൈദ്',
  zayd: 'സൈദ്',
  hamza: 'ഹംസ',
  khalid: 'ഖാലിദ്',
  tariq: 'ത്വാരിഖ്',
  ameer: 'അമീർ',
  amir: 'അമീർ',
  anwar: 'അൻവർ',
  arshad: 'അർഷദ്',
  ashraf: 'അഷ്റഫ്',
  azeez: 'അസീസ്',
  aziz: 'അസീസ്',
  fahad: 'ഫഹദ്',
  faisal: 'ഫൈസൽ',
  farooq: 'ഫാറൂഖ്',
  imran: 'ഇമ്രാൻ',
  irfan: 'ഇർഫാൻ',
  jamal: 'ജമാൽ',
  junaid: 'ജുനൈദ്',
  mansoor: 'മൻസൂർ',
  nasir: 'നാസിർ',
  nasser: 'നാസർ',
  noushad: 'നൗഷാദ്',
  naushad: 'നൗഷാദ്',
  rashid: 'റാഷിദ്',
  saeed: 'സഈദ്',
  said: 'സഈദ്',
  shafi: 'ഷാഫി',
  siddiq: 'സിദ്ദീഖ്',
  sidheeq: 'സിദ്ദീഖ്',
  yasir: 'യാസിർ',
  yasser: 'യാസിർ',
  yaseen: 'യാസീൻ',
  yasin: 'യാസീൻ',
  zubair: 'സുബൈർ',
  zakariya: 'സക്കരിയ',
  fathima: 'ഫാത്തിമ',
  fatima: 'ഫാത്തിമ',
  ayesha: 'ആയിഷ',
  aisha: 'ആയിഷ',
  ayisha: 'ആയിഷ',
  khadija: 'ഖദീജ',
  khadeeja: 'ഖദീജ',
  mariyam: 'മറിയം',
  maryam: 'മറിയം',
  zainab: 'സൈനബ്',
  sainab: 'സൈനബ്',
  amina: 'ആമിന',
  aamina: 'ആമിന',
  haleema: 'ഹലീമ',
  halima: 'ഹലീമ',
  hafsa: 'ഹഫ്സ',
  asma: 'അസ്മ',
  asmaa: 'അസ്മ',
  ruqayya: 'റുഖിയ',
  ruqaiya: 'റുഖിയ',
  safiya: 'സഫിയ',
  sumayya: 'സുമയ്യ',
  hawa: 'ഹവ്വ',
  hawwa: 'ഹവ്വ',
  salma: 'സൽമ',
  noor: 'നൂർ',
  sara: 'സാറ',
  sarah: 'സാറ',
  // Common Malayalam words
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
