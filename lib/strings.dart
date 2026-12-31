/// Localized UI copy for Keyless Kurdish Sorani (`ckb`, default RTL) and English (`en`, LTR).
class Strings {
  const Strings(this.lang);

  final String lang;
  bool get ckb => lang != 'en';

  String get appName => ckb ? 'Keyless کوردی' : 'Keyless Kurdish';
  String get settings => ckb ? 'ڕێکخستنەکان' : 'Settings';

  // Setup
  String get setupTitle => ckb ? 'قسە بکە لە\nبری نووسین.' : 'Speak instead\nof typing.';
  String get setupIntro => ckb
      ? 'Keyless کوردی دوگمەی مایک دەخاتە سەر کیبۆردەکەت لە هەموو ئەپەکاندا (تێلیگرام، واتساپ، فەیسبووک و هەمووان). دەنگەکەت بە شێوەی ئۆفلاین دەکرێت بە کوردی و هەرگیز ناچێتە سەر ئینتەرنێت.'
      : 'Keyless Kurdish adds a mic button above your keyboard in every app. Your speech is turned into Kurdish text offline on this phone and never sent anywhere.';
  String get startButton => ckb ? 'دەستپێکردن بە Keyless کوردی' : 'Start using Keyless Kurdish';
  String get micTitle => ckb ? 'مایکرۆفۆن' : 'Microphone';
  String get micBody => ckb
      ? 'تەنها کاتێک بەکاردێت کە دەست لە دوگمەی مایک دەدەیت تا تەواو دەبیت.'
      : 'Used only between your tap on the button and your tap on done.';
  String get allow => ckb ? 'ڕێگەپێدان' : 'Allow';
  String get accessTitle => ckb ? 'ئەکسیسێبیلیتی (Accessibility)' : 'Accessibility';
  String get accessBody => ckb
      ? 'ڕێگە دەدات دوگمەی مایک لەسەر هەموو کیبۆردەکان پیشان بدرێت و دەقەکە بۆت بنووسێت. شاشەکەت ناخوێنێتەوە و لە وشەی نهێنی دوور دەکەوێتەوە.'
      : 'Lets Keyless notice your keyboard opening, show its button, and type for you. It does not read your screen and stays away from passwords.';
  String get accessStuck => ckb
      ? 'چالاکە، بەڵام ئەندرۆید ڕایگرتووە. بیسڕەوە و دووبارە چالاکی بکەرەوە.'
      : 'It is switched on, but Android has stopped it. Switch Keyless off and on again.';
  String get openSettings => ckb ? 'کردنەوەی ڕێکخستن' : 'Open settings';
  String get batteryTitle => ckb ? 'بەکارهێنانی بەردەوام (ئارەزوومەندانە)' : 'Keep it running (optional)';
  String get batteryBody => ckb
      ? 'هەندێک مۆبایل ئەپەکان دەکوژێننەوە بۆ پاراستنی باتری. ئەمە وای لێدەکات بەردەوام بمێنێتەوە.'
      : 'Some phones stop apps to save battery. This asks yours to leave Keyless on.';
  String get done => ckb ? 'تەواو' : 'Done';
  String get cantSwitchOn => ckb ? 'ناتوانیت چالاکی بکەیت؟' : 'Can\'t switch it on?';
  String get restrictedTitle => ckb ? 'ئەگەر ئەندرۆید گوتی "Restricted setting"' : 'If Android says "Restricted setting"';
  String get restrictedBody => ckb
      ? 'ئەندرۆید ئەمە دەکات بۆ ئەو ئەپانەی لە فرۆشگاوە دانەگیراون.\n\n'
          '١. جارێک هەوڵبدە Keyless کوردی چالاک بکەیت تا پەیامەکەی ئەندرۆید دەردەکەوێت.\n'
          '٢. بە دوگمەی خوارەوە زانیاریی ئەپەکە بکەرەوە.\n'
          '٣. دەست لە سێ خاڵەکەی سەرەوە بدە و "Allow restricted settings" هەڵبژێرە.\n'
          '٤. بگەڕێوە و چالاکی بکەرەوە.'
      : 'Android does this to apps that were not installed from a store.\n\n'
          '1. Try to switch Keyless Kurdish on once, so that Android shows its message.\n'
          '2. Open app info with the button below.\n'
          '3. Tap the three dots at the top right, then "Allow restricted settings".\n'
          '4. Come back and switch it on.';
  String get openAppInfo => ckb ? 'کردنەوەی زانیاریی ئەپ' : 'Open app info';

  // Home
  String get needsHelp => ckb ? 'Keyless کوردی پێویستی بە ڕێگەپێدانە.' : 'Keyless Kurdish needs your help to work.';
  String get micOn => ckb ? 'دوگمەی مایک چالاکە' : 'The mic button is on';
  String get micOff => ckb ? 'دوگمەی مایک ناچالاکە' : 'The mic button is off';
  String get micOnSub => ckb ? 'هەرکاتێک کیبۆرد بکرێتەوە دەردەکەوێت.' : 'It shows whenever your keyboard is open.';
  String get micOffSub => ckb ? 'چالاکی بکە بۆ نووسین بە دەنگ.' : 'Switch it on to dictate.';
  String get dialectHeading => ckb ? 'شێوەزاری کوردی (ئۆفلاین)' : 'Kurdish dialect (offline)';
  String get dialectSorani => ckb ? 'سۆرانی' : 'Sorani';
  String get dialectKurmanji => 'Kurmancî';
  String get dialectAuto => ckb ? 'هەردووکیان' : 'Auto';
  String get dialectHint => ckb
      ? 'سۆرانی و کورمانجی هەردووکیان لە ناو ئەپەکەدان و بێ ئینتەرنێت کاردەکەن.'
      : 'Both Sorani and Kurmanji are built in and work offline with zero download.';
  String get tryIt => ckb ? 'تاقی بکەرەوە' : 'Try it';
  String get tryHint => ckb
      ? 'دەست لێرە بدە، پاشان دەست لە دوگمەی مایک بدە لەسەر کیبۆرد و بە کوردی قسە بکە.'
      : 'Tap here, then tap the mic button above your keyboard and talk.';
  String get tryTip => ckb
      ? 'دەتوانیت دوگمەکە ڕابگریت لە کاتی قسەکردندا، یان ڕایبکێشیت بۆ شوێنێکی تر.'
      : 'You can also hold the button while you talk, or drag it out of the way.';
  String get clear => ckb ? 'سڕینەوە' : 'Clear';
  String get recent => ckb ? 'دوایین دەقەکان' : 'Recent';
  String get recentEmpty => ckb
      ? 'ئەوەی بە دەنگ دەینووسیت لێرە دەردەکەوێت بۆ ئەوەی بتوانیت دووبارە کۆپی بکەیت.'
      : 'What you dictate shows up here, so you can copy it again.';
  String get recentOff => ckb ? 'هەڵگرتنی دوایین دەقەکان کوژاوەتەوە.' : 'Keeping recent dictations is switched off.';
  String get clearTitle => ckb ? 'دوایین دەقەکان بسڕیتەوە؟' : 'Clear recent dictations?';
  String get clearBody => ckb
      ? 'ئەمانە تەنها لەسەر ئەم مۆبایلەن، ناتوانرێت بگەڕێندرێنەوە.'
      : 'They are only on this phone, so this can\'t be undone.';
  String get cancel => ckb ? 'پاشگەزبوونەوە' : 'Cancel';
  String get copy => ckb ? 'کۆپی' : 'Copy';
  String get copied => ckb ? 'کۆپی کرا' : 'Copied';
  String get yesterday => ckb ? 'دوێنێ' : 'Yesterday';

  // Settings
  String get speechHeading => ckb ? 'قسەکردن' : 'Speech';
  String get languages => ckb ? 'زمانەکان' : 'Languages';
  String get yourWords => ckb ? 'وشەکانی تۆ' : 'Your words';
  String get yourWordsSub => ckb ? 'ناو و وشە تایبەتە کوردییەکان' : 'Names and terms Keyless should know';
  String get normalizeTitle => ckb ? 'چاککردنی پیتە کوردییەکان' : 'Normalize Kurdish letters';
  String get normalizeSub => ckb ? 'گۆڕینی ي/ى بۆ ی، ك بۆ ک، و نیشانەی خاڵبەندی' : 'Converts Arabic ي/ى→ی, ك→ک, and Kurdish ،؟';
  String get fillersTitle => ckb ? 'لابردنی "um" و "uh"' : 'Remove "um" and "uh"';
  String get fillersSub => ckb ? 'تەنها لە ئینگلیزیدا' : 'In English';
  String get buttonHeading => ckb ? 'دوگمەی مایک' : 'Mic button';
  String get size => ckb ? 'قەبارە' : 'Size';
  String get livePreviewTitle => ckb ? 'پیشاندانی وشە لە کاتی قسەکردندا' : 'Show words as you speak';
  String get livePreviewSub => ckb ? 'ئارەزوومەندانە؛ خێرایی کەم دەکاتەوە و باتری زیاتر دەبات' : 'Optional; slower on phone CPUs and uses more battery';
  String get hapticsTitle => ckb ? 'لەرزین لە کاتی دەستلێدان' : 'Vibrate on tap';
  String get appHeading => ckb ? 'ئەپ' : 'App';
  String get uiLangTitle => ckb ? 'زمانی ڕووکار' : 'App language';
  String get privacyHeading => ckb ? 'پاراستنی نهێنی' : 'Privacy';
  String get historyTitle => ckb ? 'هەڵگرتنی دوایین دەقەکان' : 'Keep recent dictations';
  String get historySub => ckb ? 'دوایین ٣٠٠ دانە، تەنها لەسەر ئەم مۆبایلە' : 'The last 300, only on this phone';
  String get aboutHeading => ckb ? 'دەربارە' : 'About';
  String get aboutSub => ckb ? 'مۆڵەتەکان، مۆدێلی TinyASRی کوردی' : 'Licences, and Kurdish speech recognition by TinyASR';

  // Languages
  String get languagesMulti => ckb
      ? 'Keyless کوردی چەند چرکەیەک گوێ دەگرێت و دەزانێت کام زمانە قسە دەکەیت. هەتا کەمتر بن هەڵە کەمتر دەبێت.'
      : 'Keyless listens for a moment and works out which of these you are speaking. Fewer languages means fewer wrong guesses.';
  String get languagesOne => ckb
      ? 'ئەو زمانە هەڵبژێرە کە قسەی پێدەکەیت. کوردیی سۆرانی و کورمانجی هەمیشە ئامادەن.'
      : 'Choose what you speak. Kurdish Sorani and Kurmanji are built in and always offline.';
  String get findLanguage => ckb ? 'گەڕان بۆ زمانێک' : 'Find a language';
  String get yours => ckb ? 'زمانەکانی تۆ' : 'Yours';
  String get allLanguages => ckb ? 'هەموو زمانەکان' : 'All languages';
  String get keepOneLang => ckb ? 'لانیکەم یەک زمان بهێڵەوە.' : 'Keep at least one language.';
  String get unusedPacks => ckb ? 'داگیراون بەڵام بەکارنەهاتوون' : 'Downloaded but not used';
  String get builtInOffline => ckb ? 'ئۆفلاین · لە ناو ئەپەکەدایە' : 'Offline · built in';
  String get notOnPhone => ckb ? 'هێشتا دانەگیراوە' : 'Not on this phone yet';
  String get stop => ckb ? 'ڕاگرتن' : 'Stop';
  String get delete => ckb ? 'سڕینەوە' : 'Delete';
  String downloading(int pct) => ckb ? 'دادەگیرێت، $pct%' : 'Downloading, $pct%';
  String downloadSize(String sz) => ckb ? 'داگرتن $sz' : 'Download $sz';
  String noLanguage(String q) => ckb ? 'هیچ زمانێک نییە بە ناوی "$q".' : 'No language called "$q".';

  // Words
  String wordsIntro(int max) => ckb
      ? 'ناو و وشە تایبەتەکان زیاد بکە بەو شێوەیەی دەتەوێت بنووسرێن (بۆ نموونە: هەولێر، سلێمانی، دهۆک). تا $max وشە.'
      : 'Add names and unusual words, spelled the way you want them (e.g. Hewlêr, هەولێر, سلێمانی). Up to $max.';
  String get wordHint => ckb ? 'ناوێک یان وشەیەک' : 'A name or a word';
  String get add => ckb ? 'زیادکردن' : 'Add';
  String removeWord(String w) => ckb ? 'سڕینەوەی $w' : 'Remove $w';
}
