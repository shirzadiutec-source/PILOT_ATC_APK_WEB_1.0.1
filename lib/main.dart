
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const PilotAtcApp());

const navy = Color(0xFF071B36), navy2 = Color(0xFF0D2B50);
const blue = Color(0xFF12385F), gold = Color(0xFFFFC629), cyan = Color(0xFF59C7D9);

class PilotAtcApp extends StatelessWidget {
  const PilotAtcApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Pilot ATC', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, brightness: Brightness.dark,
      scaffoldBackgroundColor: navy,
      colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark)),
    home: const Shell(),
  );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}
class _ShellState extends State<Shell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [HomePage(go: push), const WeatherPage(), const NotamPage(),
      const ReferencePage(), MorePage(go: push)];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF06152B), indicatorColor: gold.withOpacity(.18),
        selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.cloud_outlined), label: 'Weather'),
          NavigationDestination(icon: Icon(Icons.campaign_outlined), label: 'NOTAM'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Reference'),
          NavigationDestination(icon: Icon(Icons.grid_view), label: 'More'),
        ]),
    );
  }
  void push(String name) {
    final Widget page = switch (name) {
      'Daily Updates' => const DailyPage(),
      'Store' => const StorePage(),
      'Favorites' => const FavoritesPage(),
      _ => const SettingsPage(),
    };
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
}


class IranUtcClock extends StatefulWidget {
  const IranUtcClock({super.key});
  @override
  State<IranUtcClock> createState() => _IranUtcClockState();
}
class _IranUtcClockState extends State<IranUtcClock> {
  late Timer _timer;
  DateTime _nowUtc = DateTime.now().toUtc();
  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _nowUtc = DateTime.now().toUtc());
    });
  }
  @override
  void dispose() { _timer.cancel(); super.dispose(); }
  String _two(int value) => value.toString().padLeft(2, '0');
  @override
  Widget build(BuildContext context) {
    final iran = _nowUtc.add(const Duration(hours: 3, minutes: 30));
    final g = iran.year.toString() + '/' + _two(iran.month) + '/' + _two(iran.day);
    final j = _jalaliDate(iran.year, iran.month, iran.day);
    final iranTime = _two(iran.hour) + ':' + _two(iran.minute) + ':' + _two(iran.second);
    final utcTime = _two(_nowUtc.hour) + ':' + _two(_nowUtc.minute) + ':' + _two(_nowUtc.second);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(color: navy2, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cyan.withOpacity(.28))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: const [Icon(Icons.schedule, color: gold, size: 17), SizedBox(width: 7),
          Text('WORLD CLOCK', style: TextStyle(color: gold, fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 11))]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('IRAN LOCAL TIME  •  UTC+3:30', style: TextStyle(color: cyan, fontSize: 9, fontWeight: FontWeight.bold)),
            Text(iranTime, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
          ])),
          Container(width: 1, height: 42, color: Colors.white24),
          const SizedBox(width: 13),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('UTC / ZULU', style: TextStyle(color: cyan, fontSize: 9, fontWeight: FontWeight.bold)),
            Text(utcTime, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
          ])),
        ]),
        const SizedBox(height: 8),
        Text('Gregorian: ' + g + '     |     شمسی: ' + j, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ]),
    );
  }
}
String _jalaliDate(int gy, int gm, int gd) {
  const gdm = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
  final gy2 = gm > 2 ? gy + 1 : gy;
  int days = 355666 + 365 * gy + ((gy2 + 3) ~/ 4) - ((gy2 + 99) ~/ 100) +
      ((gy2 + 399) ~/ 400) + gd + gdm[gm - 1];
  int jy = -1595 + 33 * (days ~/ 12053);
  days %= 12053;
  jy += 4 * (days ~/ 1461);
  days %= 1461;
  if (days > 365) { jy += (days - 1) ~/ 365; days = (days - 1) % 365; }
  final jm = days < 186 ? 1 + days ~/ 31 : 7 + (days - 186) ~/ 30;
  final jd = 1 + (days < 186 ? days % 31 : (days - 186) % 30);
  return jy.toString() + '/' + jm.toString().padLeft(2, '0') + '/' + jd.toString().padLeft(2, '0');
}
class HomeAirportSearch extends StatefulWidget {
  const HomeAirportSearch({super.key});
  @override
  State<HomeAirportSearch> createState() => _HomeAirportSearchState();
}
class _HomeAirportSearchState extends State<HomeAirportSearch> {
  final _controller = TextEditingController();
  Map<String, dynamic> _onlineNames = {};
  bool _loadingNames = false;
  @override
  void initState() { super.initState(); _loadAirportDirectory(); }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  Future<void> _loadAirportDirectory() async {
    setState(() => _loadingNames = true);
    try {
      final uri = Uri.parse('https://raw.githubusercontent.com/shirzadiutec-source/PILOT_ATC_APK_WEB_1.0.1/live-data/data/aviation.json');
      final response = await http.get(uri).timeout(const Duration(seconds: 18));
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data is Map && data['airportNames'] is Map && mounted) {
          setState(() => _onlineNames = Map<String, dynamic>.from(data['airportNames']));
        }
      }
    } catch (_) {
      // Static airport directory remains available offline.
    } finally { if (mounted) setState(() => _loadingNames = false); }
  }
  List<MapEntry<String, String>> get _matches {
    final q = _controller.text.trim().toLowerCase();
    if (q.length < 2) return [];
    final all = <String, String>{...airportNames};
    _onlineNames.forEach((key, value) { if (key is String && value != null) all[key] = value.toString(); });
    return all.entries.where((e) => e.key.toLowerCase().contains(q) || e.value.toLowerCase().contains(q)).take(8).toList();
  }
  void _openWeather(String code) => Navigator.push(context, MaterialPageRoute(builder: (_) => WeatherPage(initialIcao: code)));
  void _openNotam(String code) => Navigator.push(context, MaterialPageRoute(builder: (_) => NotamPage(initialIcao: code)));
  @override
  Widget build(BuildContext context) {
    final matches = _matches;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: navy2, borderRadius: BorderRadius.circular(16), border: Border.all(color: cyan.withOpacity(.25))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [Icon(Icons.search, color: gold, size: 19), SizedBox(width: 7),
          Text('AIRPORT & RESOURCE SEARCH', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 11))]),
        const SizedBox(height: 8),
        TextField(controller: _controller, onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'ICAO code, airport or city (e.g. OIII, Mehrabad, Dubai)',
            hintStyle: const TextStyle(color: Colors.white54, fontSize: 11), filled: true, fillColor: navy,
            prefixIcon: const Icon(Icons.travel_explore, color: cyan),
            suffixIcon: IconButton(icon: const Icon(Icons.clear), onPressed: () { _controller.clear(); setState(() {}); }),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))),
        if (_controller.text.trim().length >= 2 && matches.isEmpty)
          Padding(padding: const EdgeInsets.only(top: 10), child: Text(
            _loadingNames ? 'Loading worldwide airport directory…' : 'No airport found. Try an ICAO code or English airport/city name.',
            style: const TextStyle(color: Colors.white70, fontSize: 11))),
        for (final item in matches) ...[
          const Divider(color: Colors.white12, height: 14),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.key, style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
              Text(item.value, style: const TextStyle(color: Colors.white70, fontSize: 10))])),
            IconButton(tooltip: 'Weather', onPressed: () => _openWeather(item.key), icon: const Icon(Icons.cloud, color: cyan)),
            IconButton(tooltip: 'NOTAM', onPressed: () => _openNotam(item.key), icon: const Icon(Icons.campaign, color: gold)),
          ]),
        ],
        const SizedBox(height: 5),
        const Text('Tap the cloud for METAR/TAF/SIGMET or the NOTAM icon for notices. Use Reference to search uploaded documents.',
          style: TextStyle(color: Colors.white54, fontSize: 10)),
      ]),
    );
  }
}

class HomePage extends StatelessWidget {
  final void Function(String) go;
  const HomePage({super.key, required this.go});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    Row(children: [
      Container(width: 52, height: 52, decoration: BoxDecoration(color: const Color(0xFF12385F), borderRadius: BorderRadius.circular(12), border: Border.all(color: cyan.withOpacity(.35))),
        child: const Icon(Icons.flight, color: gold, size: 32)),
      const SizedBox(width: 12),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('PILOT & ATC', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 21)),
        Text('INFORMATION CENTER', style: TextStyle(color: cyan, letterSpacing: 1.5, fontSize: 10)),
      ])),
      IconButton(onPressed: () => go('Settings'), icon: const Icon(Icons.settings_outlined)),
    ]),
    const SizedBox(height: 16),
 const IranUtcClock(),
    const SizedBox(height: 14), const HomeAirportSearch(),
    const SizedBox(height: 18), const Heading('INFORMATION SERVICES'),
    GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2,
      crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.35,
      children: [
        Tile(icon: Icons.cloud, title: 'WEATHER', sub: 'METAR • TAF • SIGMET', tap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WeatherPage()))),
        Tile(icon: Icons.campaign, title: 'NOTAM', sub: 'Airport • FIR • Route', tap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotamPage()))),
        Tile(icon: Icons.menu_book, title: 'REFERENCE', sub: 'Annexes • Documents', tap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReferencePage()))),
        Tile(icon: Icons.newspaper, title: 'DAILY UPDATES', sub: 'News • Notices', tap: () => go('Daily Updates')),
        Tile(icon: Icons.shopping_bag, title: 'STORE', sub: 'Aviation products', tap: () => go('Store')),
        Tile(icon: Icons.star, title: 'FAVORITES', sub: 'Your selections', tap: () => go('Favorites')),
      ]),
    const SizedBox(height: 18), const Heading('LATEST UPDATES'),
    const Info(title: 'Welcome to PILOT & ATC', body: 'Daily aviation information will be published here.', icon: Icons.notifications_active_outlined),
    const SizedBox(height: 6), const Text('Live METAR • TAF • SIGMET weather feed • refreshes about every 10 minutes', style: TextStyle(color: Colors.white54, fontSize: 11)),
    const SizedBox(height: 18),
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [navy2, Color(0xFF17466D)]),
          borderRadius: BorderRadius.circular(18), border: Border.all(color: cyan.withOpacity(.3))),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('AVIATION INFORMATION CENTER', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 11)),
            SizedBox(height: 6), Text('Your daily aviation briefing', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
            Text('Weather • NOTAM • Documents • Updates', style: TextStyle(color: Colors.white70, fontSize: 12)),
          ])),
        const SizedBox(height: 14),
  ]);
}

const Map<String, String> airportNames = {
  // Iran
  'OIII':'Mehrabad International Airport — Tehran, Iran',
  'OIIE':'Imam Khomeini International Airport — Tehran, Iran',
  'OIMM':'Mashhad International Airport — Mashhad, Iran',
  'OISS':'Shiraz International Airport — Shiraz, Iran',
  'OIFM':'Isfahan International Airport — Isfahan, Iran',
  'OITT':'Tabriz International Airport — Tabriz, Iran',
  'OIKB':'Bandar Abbas International Airport — Bandar Abbas, Iran',
  'OIAW':'Ahvaz International Airport — Ahvaz, Iran',
  'OIBK':'Kish International Airport — Kish Island, Iran',
  'OIZH':'Zahedan International Airport — Zahedan, Iran',
  'OIBB':'Bushehr Airport — Bushehr, Iran',
  'OIKK':'Kerman Airport — Kerman, Iran',
  'OIGG':'Rasht Airport — Rasht, Iran',
  'OINZ':'Sari Dasht-e Naz Airport — Sari, Iran',
  'OITY':'Yasuj Airport — Yasuj, Iran',
  'OIMB':'Birjand International Airport — Birjand, Iran',
  'OIMN':'Bojnord Airport — Bojnord, Iran',
  'OIMT':'Tabas Airport — Tabas, Iran',
  'OIKM':'Bam Airport — Bam, Iran',
  'OIKJ':'Jiroft Airport — Jiroft, Iran',
  'OIKR':'Rafsanjan Airport — Rafsanjan, Iran',
  'OIFS':'Sabaresh Airport — Sanandaj, Iran',
  'OICI':'Ilam Airport — Ilam, Iran',
  'OICK':'Khoramabad Airport — Khorramabad, Iran',
  'OIGM':'Maragheh Sahand Airport — Maragheh, Iran',
  'OITR':'Urmia Airport — Urmia, Iran',
  'OITP':'Parsabad-Moghan Airport — Parsabad, Iran',
  'OITZ':'Zanjan Airport — Zanjan, Iran',
  'OISL':'Lar Airport — Lar, Iran',
  'OISR':'Lamerd Airport — Lamerd, Iran',
  'OISY':'Yasuj Airport — Yasuj, Iran',
  // Middle East
  'OMDB':'Dubai International Airport — Dubai, UAE',
  'OMAA':'Zayed International Airport — Abu Dhabi, UAE',
  'OTHH':'Hamad International Airport — Doha, Qatar',
  'OKBK':'Kuwait International Airport — Kuwait City, Kuwait',
  'ORBI':'Baghdad International Airport — Baghdad, Iraq',
  'OOMS':'Muscat International Airport — Muscat, Oman',
  'OEJN':'King Abdulaziz International Airport — Jeddah, Saudi Arabia',
  'OERK':'King Khalid International Airport — Riyadh, Saudi Arabia',
  'OPIS':'Islamabad International Airport — Islamabad, Pakistan',
  'OPLA':'Allama Iqbal International Airport — Lahore, Pakistan',
  'UBBB':'Heydar Aliyev International Airport — Baku, Azerbaijan',
  // Europe
  'EGLL':'Heathrow Airport — London, United Kingdom',
  'EGKK':'Gatwick Airport — London, United Kingdom',
  'LFPG':'Charles de Gaulle Airport — Paris, France',
  'LFPO':'Paris-Orly Airport — Paris, France',
  'EDDF':'Frankfurt Airport — Frankfurt, Germany',
  'EDDM':'Munich Airport — Munich, Germany',
  'EHAM':'Amsterdam Airport Schiphol — Amsterdam, Netherlands',
  'LEMD':'Adolfo Suárez Madrid-Barajas Airport — Madrid, Spain',
  'LEBL':'Barcelona-El Prat Airport — Barcelona, Spain',
  'LIRF':'Leonardo da Vinci–Fiumicino Airport — Rome, Italy',
  'LSZH':'Zurich Airport — Zurich, Switzerland',
  'LOWW':'Vienna International Airport — Vienna, Austria',
  'LTBA':'Istanbul Atatürk Airport — Istanbul, Türkiye',
  'LTFM':'Istanbul Airport — Istanbul, Türkiye',
  'UUDD':'Domodedovo International Airport — Moscow, Russia',
  'ULLI':'Pulkovo Airport — Saint Petersburg, Russia',
  // Asia-Pacific
  'RJTT':'Tokyo Haneda Airport — Tokyo, Japan',
  'RJAA':'Narita International Airport — Tokyo, Japan',
  'RKSI':'Incheon International Airport — Seoul, South Korea',
  'ZBAA':'Beijing Capital International Airport — Beijing, China',
  'ZSPD':'Shanghai Pudong International Airport — Shanghai, China',
  'VHHH':'Hong Kong International Airport — Hong Kong',
  'WSSS':'Singapore Changi Airport — Singapore',
  'VTBS':'Suvarnabhumi Airport — Bangkok, Thailand',
  'WMKK':'Kuala Lumpur International Airport — Kuala Lumpur, Malaysia',
  'VIDP':'Indira Gandhi International Airport — Delhi, India',
  'VABB':'Chhatrapati Shivaji Maharaj International Airport — Mumbai, India',
  'YSSY':'Sydney Kingsford Smith Airport — Sydney, Australia',
  'YMML':'Melbourne Airport — Melbourne, Australia',
  // Americas
  'KJFK':'John F. Kennedy International Airport — New York, USA',
  'KLAX':'Los Angeles International Airport — Los Angeles, USA',
  'KORD':'O’Hare International Airport — Chicago, USA',
  'KATL':'Hartsfield-Jackson Atlanta International Airport — Atlanta, USA',
  'KSFO':'San Francisco International Airport — San Francisco, USA',
  'KMIA':'Miami International Airport — Miami, USA',
  'KDFW':'Dallas Fort Worth International Airport — Dallas, USA',
  'CYYZ':'Toronto Pearson International Airport — Toronto, Canada',
  'CYVR':'Vancouver International Airport — Vancouver, Canada',
  'SBGR':'São Paulo/Guarulhos International Airport — São Paulo, Brazil',
  'SCEL':'Arturo Merino Benítez International Airport — Santiago, Chile',
};
 
class WeatherPage extends StatefulWidget {
  final String initialIcao;
  const WeatherPage({super.key, this.initialIcao = 'OIII'});
  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  static const feedUrl = 'https://raw.githubusercontent.com/shirzadiutec-source/PILOT_ATC_APK_WEB_1.0.1/live-data/data/aviation.json';
  late final TextEditingController _icaoController;  Map<String, dynamic> _feed = {};  bool _loading = false;  String _kind = 'METAR';
  String? _error;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _icaoController = TextEditingController(text: widget.initialIcao);
    _loadFeed();
    _refreshTimer = Timer.periodic(const Duration(minutes: 10), (_) => _loadFeed());
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _icaoController.dispose();
    super.dispose();
  }

  Future<void> _loadFeed() async {
    setState(() { _loading = true; _error = null; });
    try {
      final feedUri = Uri.parse(feedUrl).replace(queryParameters: {'t': DateTime.now().millisecondsSinceEpoch.toString()});
      final response = await http.get(feedUri).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw Exception('Live data feed HTTP ${response.statusCode}');
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) throw Exception('Invalid live data format');
      if (!mounted) return;
      setState(() { _feed = decoded; _loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = 'دریافت اطلاعات آنلاین ناموفق بود. اتصال اینترنت را بررسی کنید یا کمی بعد دوباره تلاش کنید.\n$e'; });
    }
  }

  String _airportName(String icao) {
    if (icao.length != 4 || !RegExp(r'^[A-Z]+$').hasMatch(icao)) {
      return 'Enter a 4-letter ICAO code';
    }
    final directory = _feed['airportNames'];
    if (directory is Map) {
      final onlineName = directory[icao]?.toString().trim() ?? '';
      if (onlineName.isNotEmpty) return onlineName;
    }
    return airportNames[icao] ?? 'Airport name is not available in the current directory';
  }

  String _reportForSelection() {
    final icao = _icaoController.text.trim().toUpperCase();
    if (_kind == 'SIGMET') {
      final items = _feed['sigmet'];
      if (items is List) {
        const firByAirport = {
          'OIIE':'OIIX','OIII':'OIIX','OIMM':'OIIX','OISS':'OIIX','OIFM':'OIIX',
          'OITT':'OIIX','OIKB':'OIIX','OIAW':'OIIX','OIBK':'OIIX','OIZH':'OIIX',
          'OIBB':'OIIX','OIKK':'OIIX','OIGG':'OIIX','OINZ':'OIIX','OITY':'OIIX',
          'OMDB':'OMAE','OMAA':'OMAE','OTHH':'OTDF','OKBK':'OKAC','LTFM':'LTBB',
          'ORBI':'ORBB','OEJN':'OEJD','OOMS':'OOMM','OPIS':'OPLR','UBBB':'UBBA',
          'EGLL':'EGTT','LFPG':'LFFF','EDDF':'EDGG','KJFK':'KZNY','KLAX':'KZLA','RJTT':'RJJJ'
        };
        final fir = firByAirport[icao] ?? icao;
        final matching = items.where((item) => item.toString().toUpperCase().contains(fir))
            .map((e) => e.toString()).toList();
        return matching.isEmpty ? 'No current SIGMET bulletin found for FIR $fir.' : matching.join('\n\n');
      }
      return 'No SIGMET data in the current feed.';
    }
    final key = _kind.toLowerCase();
    final data = _feed[key];
    if (data is Map) return (data[icao] ?? '').toString();
    return '';
  }

  Map<String, String> _decodeMetarBoth(String raw) {
    final fa = <String>[];
    final en = <String>[];
    final wind = RegExp(r'\b(\d{3}|VRB)(\d{2,3})(?:G(\d{2,3}))?KT\b').firstMatch(raw);
    if (wind != null) {
      final direction = wind.group(1) == 'VRB' ? 'متغیر' : 'از سمت ${wind.group(1)} درجه';
      final directionEn = wind.group(1) == 'VRB' ? 'variable direction' : 'from ${wind.group(1)} degrees';
      final gustFa = wind.group(3) == null ? '' : '، تندباد تا ${wind.group(3)} گره';
      final gustEn = wind.group(3) == null ? '' : ', gusting to ${wind.group(3)} knots';
      fa.add('باد: $direction با سرعت ${wind.group(2)} گره$gustFa');
      en.add('Wind: $directionEn at ${wind.group(2)} knots$gustEn.');
    }
    final vis = RegExp(r'\b(9999|[0-9]{4})\b').firstMatch(raw);
    if (vis != null) {
      fa.add(vis.group(1) == '9999' ? 'دید افقی: ۱۰ کیلومتر یا بیشتر' : 'دید افقی گزارش‌شده: ${vis.group(1)} متر');
      en.add(vis.group(1) == '9999' ? 'Prevailing visibility: 10 km or more.' : 'Reported visibility: ${vis.group(1)} metres.');
    }
    final temp = RegExp(r'\b(M?\d{2})/(M?\d{2})\b').firstMatch(raw);
    if (temp != null) {
      String c(String v) => v.startsWith('M') ? '-${v.substring(1)}' : v;
      fa.add('دما: ${c(temp.group(1)!)}°C، نقطه شبنم: ${c(temp.group(2)!)}°C');
      en.add('Temperature: ${c(temp.group(1)!)}°C; dew point: ${c(temp.group(2)!)}°C.');
    }
    final qnh = RegExp(r'\bQ(\d{4})\b').firstMatch(raw);
    final alt = RegExp(r'\bA(\d{4})\b').firstMatch(raw);
    if (qnh != null) {
      fa.add('QNH: ${qnh.group(1)} هکتوپاسکال');
      en.add('QNH: ${qnh.group(1)} hPa.');
    }
    if (alt != null) {
      fa.add('تنظیم ارتفاع‌سنج: ${alt.group(1)} اینچ جیوه');
      en.add('Altimeter setting: ${alt.group(1)} inches of mercury.');
    }
    final clouds = RegExp(r'\b(FEW|SCT|BKN|OVC)(\d{3})(CB|TCU)?\b').allMatches(raw);
    const labelsFa = {'FEW':'کم', 'SCT':'پراکنده', 'BKN':'نیمه‌ابری تا ابری', 'OVC':'تمام‌ابری'};
    const labelsEn = {'FEW':'few clouds', 'SCT':'scattered clouds', 'BKN':'broken cloud', 'OVC':'overcast'};
    for (final m in clouds) {
      final height = int.parse(m.group(2)!) * 100;
      final extra = m.group(3) == null ? '' : ' ${m.group(3)}';
      fa.add('ابر: ${labelsFa[m.group(1)]} در $height پا$extra');
      en.add('Cloud: ${labelsEn[m.group(1)]} at $height ft$extra.');
    }
    return {
      'fa': fa.isEmpty ? 'تفسیر خودکار در دسترس نیست؛ متن اصلی گزارش را ملاک قرار دهید.' : fa.join('\n'),
      'en': en.isEmpty ? 'Automatic interpretation is unavailable; refer to the original report.' : en.join('\n'),
    };
  }
  @override
  Widget build(BuildContext context) {
    final icao = _icaoController.text.trim().toUpperCase();
    final raw = _reportForSelection();
    final updated = _feed['updatedAt']?.toString() ?? '—';
    return Page(title: 'Weather', child: [
      TextField(
        controller: _icaoController,
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(
          filled: true, fillColor: navy2, prefixIcon: const Icon(Icons.search, color: gold),
          hintText: 'Any ICAO code e.g. OIII / KJFK / EGLL',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onSubmitted: (_) => setState(() {}),
      ),
      const SizedBox(height: 5),
      const Text('پوشش جهانی گزارش‌های موجود؛ کد چهارحرفی ICAO فرودگاه را وارد کنید.', style: TextStyle(color: Colors.white60, fontSize: 11)),
      if (icao.length == 4)
        Padding(padding: const EdgeInsets.only(top: 5), child: Text(_airportName(icao),
          style: const TextStyle(color: gold, fontWeight: FontWeight.w600, fontSize: 12))),
      const SizedBox(height: 12),
      Wrap(spacing: 8, children: ['METAR','TAF','SIGMET'].map((v) =>
        ChoiceChip(label: Text(v), selected: _kind == v,
          onSelected: (_) => setState(() => _kind = v))).toList()),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: Text('Source: Aviation Weather Center (NOAA)', style: const TextStyle(color: cyan, fontSize: 11))),
        IconButton(onPressed: _loading ? null : _loadFeed, icon: const Icon(Icons.refresh, color: gold)),
      ]),
      Text('Last feed update: $updated UTC • auto refresh 10 min', style: const TextStyle(color: Colors.white54, fontSize: 11)),
      if (_loading) const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator())),
      if (_error != null) Info(title: 'Connection error', body: _error!, icon: Icons.cloud_off),
      if (!_loading && _error == null && raw.trim().isEmpty)
        Info(title: 'No report available', body: 'No current $_kind bulletin was found for $icao in the latest feed. This does not mean the airport is clear or has no operational restrictions.', icon: Icons.info_outline),
      if (!_loading && raw.trim().isNotEmpty) ...[
        Info(title: 'Original $_kind report — $icao', body: raw, icon: Icons.code),
        if (_kind == 'METAR') ...[
          Info(title: 'Interpretation — English', body: _decodeMetarBoth(raw)['en']!, icon: Icons.translate),
          Info(title: 'تفسیر فارسی', body: _decodeMetarBoth(raw)['fa']!, icon: Icons.translate),
        ],
        const Text('اصل پیام هوانوردی بدون تغییر نمایش داده شده است. این اطلاعات صرفاً کمکی است و جایگزین منابع رسمی عملیاتی و briefing معتبر نیست.',
          style: TextStyle(color: gold, fontSize: 11)),
      ],
    ]);
  }
}

class NotamPage extends StatefulWidget {
  final String initialIcao;
  const NotamPage({super.key, this.initialIcao = 'OIII'});
  @override
  State<NotamPage> createState() => _NotamPageState();
}

class _NotamPageState extends State<NotamPage> {
  late final TextEditingController _locationController;
  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _notams = [];
  int? _total;
  String? _searchedLocation;

  @override
  void initState() { super.initState(); _locationController = TextEditingController(text: widget.initialIcao); }

  @override
  void dispose() { _locationController.dispose(); super.dispose(); }

  Future<void> _searchNotams() async {
    final location = _locationController.text.trim().toUpperCase();
    if (!RegExp(r'^[A-Z0-9]{4}$').hasMatch(location)) {
      setState(() => _error = 'کد ICAO فرودگاه یا FIR باید چهار کاراکتر باشد.');
      return;
    }
    setState(() { _loading = true; _error = null; _notams = []; _total = null; });
    try {
      final now = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
      final uri = Uri.https('api.autorouter.aero', '/v1.0/notam', {
        'itemas': jsonEncode([location]), 'offset': '0', 'limit': '100',
        'startvalidity': '0', 'endvalidity': '${now + 30 * 24 * 60 * 60}',      });
      final response = await http.get(uri, headers: {'Accept': 'application/json'})          .timeout(const Duration(seconds: 25));
      if (response.statusCode != 200) {        throw Exception('HTTP ${response.statusCode}. ممکن است API به مجوز دسترسی نیاز داشته باشد.');
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map) throw Exception('ساختار پاسخ NOTAM معتبر نیست.');
      final rows = decoded['rows'];
      final allRecords = rows is List
          ? rows.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
          : <Map<String, dynamic>>[];
      final records = allRecords.where((item) {
        final starts = int.tryParse('${item['startvalidity'] ?? ''}');
        final ends = int.tryParse('${item['endvalidity'] ?? ''}');
        return (starts == null || starts <= now + 30 * 24 * 60 * 60) &&
            (ends == null || ends >= now);
      }).toList();
      if (!mounted) return;
      setState(() {
        _notams = records;
        _total = int.tryParse('${decoded['total'] ?? records.length}');
        _searchedLocation = location;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = 'دریافت آنلاین NOTAM انجام نشد: $e'; });
    }
  }

  String _utc(dynamic value) {
    final seconds = int.tryParse('$value');
    if (seconds == null || seconds <= 0) return '—';
    return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true)
        .toIso8601String().replaceFirst('T', ' ').substring(0, 16) + ' UTC';
  }

  Map<String, String> _interpret(Map<String, dynamic> item) {
    final raw = (item['iteme'] ?? '').toString().trim();
    const glossary = <String, List<String>>{
      'RWY':['runway','باند پروازی'], 'TWY':['taxiway','مسیر خزش'],
      'CLSD':['closed','بسته'], 'U/S':['unserviceable','غیرقابل استفاده'],
      'NOT AVBL':['not available','در دسترس نیست'], 'AVBL':['available','در دسترس است'],
      'WIP':['work in progress','عملیات عمرانی در حال انجام'], 'OBST':['obstacle','مانع'],
      'LGT':['lighting','روشنایی'], 'PAPI':['precision approach path indicator','سامانه نشان‌دهنده مسیر تقرب دقیق'],
      'ILS':['instrument landing system','سامانه فرود با دستگاه'], 'VOR':['VHF omnidirectional radio range','سامانه کمک‌ناوبری VOR'],
      'DLY':['daily','روزانه'], 'BTN':['between','بین'], 'EXC':['except','به‌استثنای'],
      'TWR':['control tower','برج مراقبت'], 'ATS':['air traffic services','خدمات ترافیک هوایی'],
      'FIR':['flight information region','منطقه اطلاعات پرواز'], 'SFC':['surface','سطح زمین'],
      'GND':['ground','زمین'], 'MIL':['military','نظامی'], 'HRS':['hours','ساعت'],
    };
    var en = raw;
    var fa = raw;
    for (final entry in glossary.entries) {
      final token = RegExp(r'\b' + RegExp.escape(entry.key) + r'\b');
      en = en.replaceAll(token, entry.value[0]);
      fa = fa.replaceAll(token, entry.value[1]);
    }
    return {
      'en': en.isEmpty ? 'No plain-language interpretation available.' : 'Abbreviation aid: $en',
      'fa': fa.isEmpty ? 'تفسیر متنی در دسترس نیست.' : 'راهنمای اختصارات: $fa',
    };
  }

  @override
  Widget build(BuildContext context) => Page(title: 'NOTAM', child: [
    TextField(
      controller: _locationController,
      textCapitalization: TextCapitalization.characters,
      decoration: InputDecoration(
        filled: true, fillColor: navy2, prefixIcon: const Icon(Icons.search, color: gold),
        hintText: 'Airport / FIR ICAO code e.g. OIII / EDDF',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
      onSubmitted: (_) => _searchNotams(),
    ),
    const SizedBox(height: 8),
    const Text('Search active NOTAMs by four-character ICAO airport or FIR identifier.',
      style: TextStyle(color: Colors.white60, fontSize: 11)),
    const SizedBox(height: 8),
    SizedBox(width: double.infinity, child: FilledButton.icon(
      onPressed: _loading ? null : _searchNotams,
      icon: const Icon(Icons.travel_explore), label: const Text('Search online NOTAMs'),
      style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: navy))),
    const SizedBox(height: 10),
    const Info(title: 'Online source', body: 'Autorouter API. The provider documents its NOTAM feed as sourced from EUROCONTROL EAD; distribution may not include every national/local notice.', icon: Icons.cloud_done),
    if (_loading) const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
    if (_error != null) Info(title: 'Online connection issue', body: _error!, icon: Icons.cloud_off),
    if (!_loading && _searchedLocation != null && _error == null)
      Info(title: 'Search result', body: '$_total NOTAM record(s) returned for $_searchedLocation.', icon: Icons.info_outline),
    if (!_loading && _searchedLocation != null && _notams.isEmpty && _error == null)
      const Info(title: 'No records returned', body: 'No records were returned by this source. This does not prove that no NOTAM exists; verify with the responsible State AIS/official briefing service.', icon: Icons.warning_amber_outlined),
    for (final item in _notams) ...[
      Builder(builder: (context) {
        final id = '${item['series'] ?? ''}${item['number'] ?? ''}/${item['year'] ?? ''}';
        final loc = item['itema'] is List ? (item['itema'] as List).join(', ') : '${item['itema'] ?? _searchedLocation}';
        final raw = (item['iteme'] ?? 'No item E text returned.').toString();
        final translated = _interpret(item);
        return Card(
          color: navy2, margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: cyan.withOpacity(.25))),
          child: Padding(padding: const EdgeInsets.all(14), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(id.isEmpty ? 'NOTAM' : id, style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text('Location: $loc • FIR: ${item['fir'] ?? '—'}', style: const TextStyle(color: cyan, fontSize: 11)),
              Text('Validity: ${_utc(item['startvalidity'])} — ${_utc(item['endvalidity'])}', style: const TextStyle(color: Colors.white60, fontSize: 10)),
              const Divider(color: Colors.white24),
              const Text('ORIGINAL NOTAM — ITEM E', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 11)),
              SelectableText(raw, style: const TextStyle(color: Colors.white, fontSize: 12)),
              const SizedBox(height: 10),
              const Text('English interpretation', style: TextStyle(color: cyan, fontWeight: FontWeight.bold)),
              Text(translated['en']!, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 8),
              const Text('تفسیر فارسی', style: TextStyle(color: cyan, fontWeight: FontWeight.bold)),
              Text(translated['fa']!, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ])));
      }),
    ],
    const SizedBox(height: 8),
    const Text('Interpretations are an automated abbreviation aid, not an approved operational briefing. Always verify validity and completeness through the official AIS/PIB of the responsible State.',
      style: TextStyle(color: gold, fontSize: 11)),
  ]);
}
class LanguageChoiceCard extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const LanguageChoiceCard({super.key, required this.value, required this.onChanged});
  static const languages = ['Arabic', 'Chinese', 'French', 'German', 'Hindi', 'Italian', 'Japanese', 'Portuguese', 'Russian', 'Spanish', 'Turkish'];
  @override
  Widget build(BuildContext context) => Card(
    color: const Color(0xFF315D9B),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    child: Padding(padding: const EdgeInsets.all(14), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Choose language for interpretation', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          isExpanded: true,
          decoration: InputDecoration(
            filled: true, fillColor: navy2,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          dropdownColor: navy2,
          items: languages.map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(),
          onChanged: (v) { if (v != null) onChanged(v); },
        ),
      ],
    )),
  );
}

const supabaseUrl = 'https://tiysmlillifpxjrmcctg.supabase.co';
const supabasePublicKey = 'sb_publishable_h7BordvyCUFDO_sMJnbfjw_G3W7efxg';
const referenceCategories = ['ICAO Annexes', 'ICAO Documents', 'ICAO Manuals',
  'AIP Documents', 'Aviation Regulations', 'Training Materials', 'Other Documents'];

Map<String, String> _supabaseHeaders() => {
  'apikey': supabasePublicKey,
  'Authorization': 'Bearer $supabasePublicKey',
};

class ReferencePage extends StatefulWidget {  const ReferencePage({super.key});
  @override
  State<ReferencePage> createState() => _ReferencePageState();
}
class _ReferencePageState extends State<ReferencePage> {
  List<Map<String, dynamic>> documents = [];
  bool loading = true;
  String? error;
  String search = '';

  @override
  void initState() { super.initState(); loadDocuments(); }

  Future<void> loadDocuments() async {
    setState(() { loading = true; error = null; });
    try {
      final uri = Uri.parse('$supabaseUrl/rest/v1/reference_documents')
          .replace(queryParameters: {'select': '*', 'order': 'created_at.desc'});
      final response = await http.get(uri, headers: _supabaseHeaders())
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! List) throw Exception('Invalid reference list response');
      if (!mounted) return;
      setState(() { documents = decoded.cast<Map<String, dynamic>>(); loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { loading = false; error = 'دریافت منابع ناموفق بود: $e'; });
    }
  }

  String _fileUrl(String path) {
    final encoded = path.split('/').map(Uri.encodeComponent).join('/');
    return '$supabaseUrl/storage/v1/object/public/reference-files/$encoded';
  }
  Future<void> _openDocument(Map<String, dynamic> doc) async {
    final path = (doc['file_path'] ?? '').toString();
    if (path.isEmpty) {      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('برای این منبع هنوز فایل PDF ثبت نشده است.')));      return;
    }
    final uri = Uri.parse(_fileUrl(path));
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('باز کردن فایل ممکن نشد. دوباره تلاش کنید.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = search.trim().toLowerCase();
    final filtered = documents.where((d) {
      final text = ['title','category','language','edition','description']
          .map((k) => (d[k] ?? '').toString().toLowerCase()).join(' ');
      return q.isEmpty || text.contains(q);
    }).toList();
    final categories = q.isEmpty ? referenceCategories.toList()
        : (filtered.map((d) => (d['category'] ?? 'Other Documents').toString()).toSet().toList()..sort());
    return Page(title: 'Reference Center', child: [
      TextField(
        onChanged: (v) => setState(() => search = v),
        decoration: InputDecoration(
          filled: true, fillColor: navy2, prefixIcon: const Icon(Icons.search, color: gold),
          hintText: 'Search documents and titles...',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
      ),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: Text('${documents.length} resources available',
          style: const TextStyle(color: cyan, fontSize: 12))),
        IconButton(onPressed: loading ? null : loadDocuments,
          icon: const Icon(Icons.refresh, color: gold), tooltip: 'Refresh'),
      ]),
      if (loading) const Center(child: Padding(
        padding: EdgeInsets.all(28), child: CircularProgressIndicator())),
      if (error != null) Info(title: 'Connection error', body: error!, icon: Icons.cloud_off),
      if (!loading && error == null && filtered.isEmpty)
        Info(title: 'No documents found',
          body: q.isEmpty ? 'هنوز فایلی در پنل مدیریت منتشر نشده است.' : 'موردی با این عبارت پیدا نشد.',
          icon: Icons.folder_open),
      if (!loading && error == null)
        for (final category in categories) ...[
          const SizedBox(height: 8),
          ExpansionTile(
            initiallyExpanded: q.isNotEmpty,
            collapsedBackgroundColor: navy2, backgroundColor: navy2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            leading: const Icon(Icons.folder_outlined, color: gold),
            title: Text(category, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${filtered.where((d) => (d['category'] ?? 'Other Documents') == category).length} documents',
              style: const TextStyle(color: Colors.white60, fontSize: 11)),
            children: [
              for (final doc in filtered.where((d) =>
                (d['category'] ?? 'Other Documents').toString() == category))
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf, color: cyan),
                  title: Text((doc['title'] ?? 'Untitled').toString()),
                  subtitle: Text([
                    if ((doc['edition'] ?? '').toString().isNotEmpty) doc['edition'].toString(),
                    if ((doc['language'] ?? '').toString().isNotEmpty) doc['language'].toString(),
                    if ((doc['description'] ?? '').toString().isNotEmpty) doc['description'].toString(),
                  ].join(' • '), style: const TextStyle(color: Colors.white60, fontSize: 11)),
                  trailing: const Icon(Icons.open_in_new, color: gold, size: 18),
                  onTap: () => _openDocument(doc),
                ),
            ],
          ),
        ],
      const Padding(padding: EdgeInsets.only(top: 14),
        child: Text('منابع این بخش از کتابخانه آنلاین دریافت می‌شوند و با انتشار فایل جدید، بدون به‌روزرسانی APK قابل مشاهده‌اند.',
          style: TextStyle(color: Colors.white54, fontSize: 11))),
    ]);
  }
}

class DailyPage extends StatefulWidget {
  const DailyPage({super.key});
  @override
  State<DailyPage> createState() => _DailyPageState();
}
class _DailyPageState extends State<DailyPage> {
  List<Map<String, dynamic>> updates = [];
  bool loading = true;
  String? error;
  String search = '';

  @override
  void initState() { super.initState(); loadUpdates(); }

  Future<void> loadUpdates() async {
    setState(() { loading = true; error = null; });
    try {
      final uri = Uri.parse('$supabaseUrl/rest/v1/daily_updates')
          .replace(queryParameters: {'select': '*', 'is_published': 'eq.true', 'order': 'created_at.desc'});
      final response = await http.get(uri, headers: _supabaseHeaders())
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) throw Exception('HTTP ${response.statusCode}');
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! List) throw Exception('Invalid updates response');
      if (!mounted) return;
      setState(() { updates = decoded.cast<Map<String, dynamic>>(); loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { loading = false; error = 'دریافت اطلاعیه‌ها ناموفق بود: $e'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = search.trim().toLowerCase();
    final visible = updates.where((d) =>
      ('${d['title'] ?? ''} ${d['body'] ?? ''} ${d['kind'] ?? ''}').toLowerCase().contains(q)).toList();
    return Page(title: 'Daily Updates', child: [
      TextField(
        onChanged: (v) => setState(() => search = v),
        decoration: InputDecoration(filled: true, fillColor: navy2,
          prefixIcon: const Icon(Icons.search, color: gold),
          hintText: 'Search news and notices...',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
      ),
      Row(children: [
        const Expanded(child: Text('Published aviation notices',
          style: TextStyle(color: cyan, fontSize: 12))),
        IconButton(onPressed: loading ? null : loadUpdates,
          icon: const Icon(Icons.refresh, color: gold)),
      ]),
      if (loading) const Center(child: Padding(
        padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
      if (error != null) Info(title: 'Connection error', body: error!, icon: Icons.cloud_off),
      if (!loading && error == null && visible.isEmpty)
        const Info(title: 'No updates published yet',
          body: 'New aviation notices and daily information will appear here.', icon: Icons.newspaper),
      for (final item in visible)
        Info(title: (item['title'] ?? '').toString(),
          body: '${item['body'] ?? ''}\n${item['created_at'] ?? ''}',
          icon: item['kind'] == 'safety' ? Icons.warning_amber : Icons.newspaper),
    ]);
  }
}
class StorePage extends StatelessWidget {
  const StorePage({super.key});
  @override
  Widget build(BuildContext context) => Page(title: 'Aviation Store', child: [
    const SizedBox(height: 8),
    const Center(child: Icon(Icons.shopping_bag_outlined, size: 62, color: gold)),
    const SizedBox(height: 8),
    const Center(child: Text('COMING SOON', style: TextStyle(fontSize: 23, color: gold, fontWeight: FontWeight.w900, letterSpacing: 1.2))),
    const Center(child: Text('بزودی محصولات بارگزاری میشود', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 14))),
    const SizedBox(height: 20),
    StoreFolder(title: 'AVIATION BOOKS', subtitle: 'Books, manuals and publications', icon: Icons.menu_book_outlined),
    StoreFolder(title: 'PILOT ACCESSORY', subtitle: 'Equipment and accessories for pilots', icon: Icons.flight_takeoff),
    StoreFolder(title: 'TRAINING MATERIAL', subtitle: 'Courses, notes and training resources', icon: Icons.school_outlined),
    const SizedBox(height: 8),
    const Text('Product listings will appear here when the online store catalogue is connected.', style: TextStyle(color: Colors.white54, fontSize: 11), textAlign: TextAlign.center),  ]);
}

class StoreFolder extends StatelessWidget {
  final String title, subtitle; final IconData icon;
  const StoreFolder({super.key, required this.title, required this.subtitle, required this.icon});
  @override
  Widget build(BuildContext context) => Info(title: title, body: subtitle, icon: icon,
    tap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StoreCategoryPage(title: title))));
}

class StoreCategoryPage extends StatelessWidget {
  final String title;
  const StoreCategoryPage({super.key, required this.title});
  @override
  Widget build(BuildContext context) => Page(title: title, child: const [
    SizedBox(height: 28),
    Center(child: Icon(Icons.inventory_2_outlined, size: 58, color: gold)),
    SizedBox(height: 12),
    Center(child: Text('COMING SOON', style: TextStyle(fontSize: 22, color: gold, fontWeight: FontWeight.bold))),
    Center(child: Text('بزودی محصولات بارگزاری میشود', style: TextStyle(color: Colors.white70))),
    SizedBox(height: 18),
    Info(title: 'No products yet', body: 'Products will be published in this category.', icon: Icons.folder_open_outlined),
  ]);
}
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});
  @override
  Widget build(BuildContext context) => const Page(title: 'Favorites', child: [
    Info(title: 'Your saved items', body: 'Favorite airports, weather stations and NOTAM searches will appear here.', icon: Icons.star_outline),
  ]);
}
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) => Page(title: 'Settings', child: [
    const Info(title: 'Notifications', body: 'Manage alerts', icon: Icons.notifications_outlined),
    const Info(title: 'Time display', body: 'UTC & Local', icon: Icons.access_time),
    const Info(title: 'Units', body: 'Metric', icon: Icons.straighten),
    const Info(title: 'Data refresh', body: 'Automatic', icon: Icons.sync),
    Info(title: 'About app', body: 'Creator and application information', icon: Icons.info_outline,
      tap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutAppPage()))),
  ]);
}

class AboutAppPage extends StatelessWidget {
  const AboutAppPage({super.key});
  @override
  Widget build(BuildContext context) => const Page(title: 'About app', child: [
    SizedBox(height: 10),
    Center(child: Icon(Icons.flight, size: 54, color: gold)),
    Center(child: Text('PILOT ATC', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 21))),
    SizedBox(height: 20),
    Info(title: 'سازنده', body: 'سعید شیرزادی، کنترلر رادار مرکز کنترل', icon: Icons.person_outline),
    Info(title: 'Creator', body: 'saeed shirzadi', icon: Icons.person),
    Info(title: 'Position', body: 'Radar controller', icon: Icons.radar),
    Info(title: 'Email', body: 'Shirzadi.utec@gmail.com', icon: Icons.email_outlined),
  ]);
}
class MorePage extends StatelessWidget {
  final void Function(String) go;
  const MorePage({super.key, required this.go});
  @override
  Widget build(BuildContext context) => Page(title: 'More', child: [
    for (final p in ['Daily Updates','Store','Favorites','Settings'])
      Info(title: p, body: 'Open $p', icon: Icons.chevron_right, tap: () => go(p)),
  ]);
}

class Page extends StatelessWidget {
  final String title; final List<Widget> child;
  const Page({super.key, required this.title, required this.child});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(leading: IconButton(onPressed: () => Navigator.maybePop(context), icon: const Icon(Icons.arrow_back)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      actions: const [Padding(padding: EdgeInsets.only(right: 14), child: Icon(Icons.flight, color: gold))]),
    body: SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: child)),
  );
}
class SearchField extends StatelessWidget {
  final String hint; const SearchField({super.key, required this.hint});
  @override
  Widget build(BuildContext context) => TextField(decoration: InputDecoration(
    filled: true, fillColor: navy2, prefixIcon: const Icon(Icons.search, color: gold),
    hintText: hint, hintStyle: const TextStyle(color: Colors.white54, fontSize: 12),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: cyan.withOpacity(.3))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: cyan.withOpacity(.3))),
  ));
}
class Heading extends StatelessWidget {
  final String text; const Heading(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 10),
    child: Text(text, style: const TextStyle(color: gold, fontWeight: FontWeight.bold, letterSpacing: 1)));
}
class Tile extends StatelessWidget {
  final IconData icon; final String title, sub; final VoidCallback tap;
  const Tile({super.key, required this.icon, required this.title, required this.sub, required this.tap});
  @override
  Widget build(BuildContext context) => InkWell(onTap: tap, borderRadius: BorderRadius.circular(16),
    child: Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [blue, navy2]), borderRadius: BorderRadius.circular(16),
      border: Border.all(color: cyan.withOpacity(.4))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: gold, size: 29), const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
        Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 10)),
      ])));
}
class Info extends StatelessWidget {
  final String title, body; final IconData icon; final VoidCallback? tap;
  const Info({super.key, required this.title, required this.body, required this.icon, this.tap});
  @override
  Widget build(BuildContext context) => Card(color: navy2, margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: cyan.withOpacity(.2))),
    child: ListTile(onTap: tap, leading: Icon(icon, color: gold), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text(body, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      trailing: const Icon(Icons.chevron_right, color: Colors.white54)));
}
class Tabs extends StatelessWidget {
  final List<String> labels;
  const Tabs({super.key, required this.labels});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: navy2,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: labels.map((label) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: label == labels.first ? gold : Colors.white70,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}