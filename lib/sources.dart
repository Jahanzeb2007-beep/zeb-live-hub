// Fixed (built-in) playlist links. All come from the public iptv-org project.
class Source {
  final String title; // Urdu title
  final String subtitle; // English name
  final List<String> urls; // one or more playlists, merged together
  final String leading; // emoji
  final List<String> onlyGroups; // if not empty, keep only these categories

  const Source(this.title, this.subtitle, this.urls, this.leading,
      {this.onlyGroups = const []});

  String get key => urls.join('|');
}

const String _base = 'https://iptv-org.github.io/iptv';

String _flag(String code) => String.fromCharCodes(
    code.toUpperCase().codeUnits.map((c) => 0x1F1E6 + c - 0x41));

String _c(String code) => '$_base/countries/$code.m3u';
String _l(String id) => '$_base/languages/$id.m3u';

Source _country(String code, String en, String ur) =>
    Source(ur, en, [_c(code)], _flag(code));

Source _cat(String id, String ur, String en, String emoji) =>
    Source(ur, en, ['$_base/categories/$id.m3u'], emoji);

Source _lang(String id, String ur, String en) =>
    Source(ur, en, [_l(id)], '🗣');

final List<Source> allSources = [
  Source('تمام چینلز', 'All channels', ['$_base/index.m3u'], '🌍'),
];

// "Special" tab: merged lists for Pakistani / Indian content and more.
final List<Source> special = [
  Source('پاکستانی چینلز', 'Pakistan + Urdu channels', [_c('pk'), _l('urd')], '🇵🇰'),
  Source('بھارتی چینلز', 'India + Hindi channels', [_c('in'), _l('hin')], '🇮🇳'),
  Source(
    'پاک و ہند: ڈرامے، فلمیں، تفریح',
    'Pakistan + India: entertainment, movies, series',
    [_c('pk'), _c('in'), _l('urd'), _l('hin'), _l('pan')],
    '🎬',
    onlyGroups: ['Entertainment', 'Movies', 'Series', 'Comedy', 'Family'],
  ),
  Source(
    'بھارتی علاقائی زبانیں',
    'Tamil, Telugu, Malayalam, Kannada, Marathi, Gujarati, Bengali, Punjabi',
    [_l('tam'), _l('tel'), _l('mal'), _l('kan'), _l('mar'), _l('guj'), _l('ben'), _l('pan')],
    '🎭',
  ),
  Source(
    'برصغیر کے تمام چینلز',
    'Pakistan, India, Bangladesh, Afghanistan, Sri Lanka, Nepal',
    [_c('pk'), _c('in'), _c('bd'), _c('af'), _c('lk'), _c('np')],
    '🌏',
  ),
  Source('فلمیں (سب ممالک)', 'Movies (all countries)', ['$_base/categories/movies.m3u'], '🎞'),
  Source('ڈرامے اور سیریز (سب ممالک)', 'Series (all countries)', ['$_base/categories/series.m3u'], '📺'),
  Source(
    'مفت چینلز (Free-TV)',
    'Free-TV: officially free channels worldwide',
    ['https://raw.githubusercontent.com/Free-TV/IPTV/master/playlist.m3u8'],
    '🆓',
  ),
];

final List<Source> countries = [
  _country('pk', 'Pakistan', 'پاکستان'),
  _country('in', 'India', 'بھارت'),
  _country('af', 'Afghanistan', 'افغانستان'),
  _country('bd', 'Bangladesh', 'بنگلہ دیش'),
  _country('lk', 'Sri Lanka', 'سری لنکا'),
  _country('np', 'Nepal', 'نیپال'),
  _country('sa', 'Saudi Arabia', 'سعودی عرب'),
  _country('ae', 'United Arab Emirates', 'متحدہ عرب امارات'),
  _country('qa', 'Qatar', 'قطر'),
  _country('kw', 'Kuwait', 'کویت'),
  _country('om', 'Oman', 'عمان'),
  _country('bh', 'Bahrain', 'بحرین'),
  _country('iq', 'Iraq', 'عراق'),
  _country('ir', 'Iran', 'ایران'),
  _country('tr', 'Turkey', 'ترکی'),
  _country('eg', 'Egypt', 'مصر'),
  _country('jo', 'Jordan', 'اردن'),
  _country('lb', 'Lebanon', 'لبنان'),
  _country('sy', 'Syria', 'شام'),
  _country('ye', 'Yemen', 'یمن'),
  _country('ma', 'Morocco', 'مراکش'),
  _country('dz', 'Algeria', 'الجزائر'),
  _country('tn', 'Tunisia', 'تیونس'),
  _country('ly', 'Libya', 'لیبیا'),
  _country('sd', 'Sudan', 'سوڈان'),
  _country('gb', 'United Kingdom', 'برطانیہ'),
  _country('us', 'United States', 'امریکہ'),
  _country('ca', 'Canada', 'کینیڈا'),
  _country('de', 'Germany', 'جرمنی'),
  _country('fr', 'France', 'فرانس'),
  _country('it', 'Italy', 'اٹلی'),
  _country('es', 'Spain', 'اسپین'),
  _country('pt', 'Portugal', 'پرتگال'),
  _country('nl', 'Netherlands', 'ہالینڈ'),
  _country('be', 'Belgium', 'بیلجیم'),
  _country('ch', 'Switzerland', 'سوئٹزرلینڈ'),
  _country('at', 'Austria', 'آسٹریا'),
  _country('se', 'Sweden', 'سویڈن'),
  _country('no', 'Norway', 'ناروے'),
  _country('dk', 'Denmark', 'ڈنمارک'),
  _country('fi', 'Finland', 'فن لینڈ'),
  _country('pl', 'Poland', 'پولینڈ'),
  _country('ru', 'Russia', 'روس'),
  _country('ua', 'Ukraine', 'یوکرین'),
  _country('gr', 'Greece', 'یونان'),
  _country('az', 'Azerbaijan', 'آذربائیجان'),
  _country('kz', 'Kazakhstan', 'قازقستان'),
  _country('uz', 'Uzbekistan', 'ازبکستان'),
  _country('cn', 'China', 'چین'),
  _country('jp', 'Japan', 'جاپان'),
  _country('kr', 'South Korea', 'جنوبی کوریا'),
  _country('id', 'Indonesia', 'انڈونیشیا'),
  _country('my', 'Malaysia', 'ملائیشیا'),
  _country('th', 'Thailand', 'تھائی لینڈ'),
  _country('vn', 'Vietnam', 'ویتنام'),
  _country('ph', 'Philippines', 'فلپائن'),
  _country('au', 'Australia', 'آسٹریلیا'),
  _country('nz', 'New Zealand', 'نیوزی لینڈ'),
  _country('za', 'South Africa', 'جنوبی افریقہ'),
  _country('ng', 'Nigeria', 'نائیجیریا'),
  _country('ke', 'Kenya', 'کینیا'),
  _country('et', 'Ethiopia', 'ایتھوپیا'),
  _country('gh', 'Ghana', 'گھانا'),
  _country('br', 'Brazil', 'برازیل'),
  _country('ar', 'Argentina', 'ارجنٹائن'),
  _country('mx', 'Mexico', 'میکسیکو'),
  _country('co', 'Colombia', 'کولمبیا'),
  _country('cl', 'Chile', 'چلی'),
  _country('pe', 'Peru', 'پیرو'),
  _country('ve', 'Venezuela', 'وینیزویلا'),
];

final List<Source> categories = [
  ...allSources,
  _cat('news', 'خبریں', 'News', '📰'),
  _cat('sports', 'کھیل', 'Sports', '⚽'),
  _cat('movies', 'فلمیں', 'Movies', '🎬'),
  _cat('series', 'ڈرامے اور سیریز', 'Series', '📺'),
  _cat('kids', 'بچوں کے', 'Kids', '🧒'),
  _cat('music', 'موسیقی', 'Music', '🎵'),
  _cat('religious', 'مذہبی', 'Religious', '🕌'),
  _cat('entertainment', 'تفریح', 'Entertainment', '🎭'),
  _cat('documentary', 'دستاویزی', 'Documentary', '🎞'),
  _cat('comedy', 'مزاح', 'Comedy', '😄'),
  _cat('education', 'تعلیم', 'Education', '📚'),
  _cat('general', 'عمومی', 'General', '📡'),
  _cat('lifestyle', 'طرزِ زندگی', 'Lifestyle', '🌿'),
  _cat('cooking', 'کھانا پکانا', 'Cooking', '🍳'),
  _cat('family', 'خاندانی', 'Family', '👪'),
  _cat('animation', 'اینیمیشن', 'Animation', '🎨'),
  _cat('business', 'کاروبار', 'Business', '💼'),
  _cat('science', 'سائنس', 'Science', '🔬'),
  _cat('travel', 'سفر', 'Travel', '✈️'),
  _cat('classic', 'کلاسک', 'Classic', '📻'),
  _cat('culture', 'ثقافت', 'Culture', '🎎'),
  _cat('outdoor', 'آؤٹ ڈور', 'Outdoor', '🏕'),
];

final List<Source> languages = [
  _lang('urd', 'اردو', 'Urdu'),
  _lang('hin', 'ہندی', 'Hindi'),
  _lang('eng', 'انگریزی', 'English'),
  _lang('ara', 'عربی', 'Arabic'),
  _lang('pus', 'پشتو', 'Pashto'),
  _lang('pan', 'پنجابی', 'Punjabi'),
  _lang('snd', 'سندھی', 'Sindhi'),
  _lang('fas', 'فارسی', 'Persian'),
  _lang('tur', 'ترکی', 'Turkish'),
  _lang('ben', 'بنگالی', 'Bengali'),
  _lang('tam', 'تمل', 'Tamil'),
  _lang('tel', 'تیلگو', 'Telugu'),
  _lang('mal', 'ملیالم', 'Malayalam'),
  _lang('mar', 'مراٹھی', 'Marathi'),
  _lang('guj', 'گجراتی', 'Gujarati'),
  _lang('spa', 'ہسپانوی', 'Spanish'),
  _lang('fra', 'فرانسیسی', 'French'),
  _lang('deu', 'جرمن', 'German'),
  _lang('ita', 'اطالوی', 'Italian'),
  _lang('por', 'پرتگالی', 'Portuguese'),
  _lang('rus', 'روسی', 'Russian'),
  _lang('zho', 'چینی', 'Chinese'),
  _lang('jpn', 'جاپانی', 'Japanese'),
  _lang('kor', 'کوریائی', 'Korean'),
  _lang('ind', 'انڈونیشی', 'Indonesian'),
];
