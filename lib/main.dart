
import 'package:flutter/material.dart';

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
    Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [navy2, Color(0xFF17466D)]),
      borderRadius: BorderRadius.circular(18), border: Border.all(color: cyan.withOpacity(.3))),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('AVIATION INFORMATION CENTER', style: TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 11)),
        SizedBox(height: 6), Text('Your daily aviation briefing', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        Text('Weather • NOTAM • Documents • Updates', style: TextStyle(color: Colors.white70, fontSize: 12)),
      ])),
    const SizedBox(height: 14), const SearchField(hint: 'Search Airport, ICAO, NOTAM or FIR...'),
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
    const SizedBox(height: 6), const Text('Live data connections will be enabled after source validation.', style: TextStyle(color: Colors.white54, fontSize: 11)),
  ]);
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});
  @override
  State<WeatherPage> createState() => _WeatherPageState();
}
class _WeatherPageState extends State<WeatherPage> {
  String language = 'Spanish';
  @override
  Widget build(BuildContext context) => Page(title: 'Weather', child: [
    const SearchField(hint: 'Search airport by ICAO / IATA / name...'),
    const SizedBox(height: 14), const Tabs(labels: ['METAR', 'TAF', 'SIGMET', 'MAP']),
    const SizedBox(height: 16),
    const Info(title: 'Airport weather lookup', body: 'Enter an ICAO code such as OIII to request current reports.', icon: Icons.flight_takeoff),
    const Info(title: 'Original report', body: 'The exact source METAR / TAF text will appear here.', icon: Icons.code),
    const Info(title: 'English interpretation', body: 'A clear English explanation will appear here.', icon: Icons.translate),
    const Info(title: 'تفسیر فارسی', body: 'ترجمه و تفسیر فارسی گزارش در این قسمت نمایش داده می‌شود.', icon: Icons.language),
    LanguageChoiceCard(value: language, onChanged: (v) => setState(() => language = v)),
    const Text('Selected language: translation will be shown when the interpretation service is connected.', style: TextStyle(color: Colors.white54, fontSize: 11)),
    const Text('Prototype only — no live operational weather feed or translation service is connected.', style: TextStyle(color: gold, fontSize: 11)),
  ]);
}

class NotamPage extends StatefulWidget {
  const NotamPage({super.key});
  @override
  State<NotamPage> createState() => _NotamPageState();
}
class _NotamPageState extends State<NotamPage> {
  String language = 'Spanish';
  @override
  Widget build(BuildContext context) => Page(title: 'NOTAM', child: [
    const Tabs(labels: ['AIRPORT', 'FIR', 'ROUTE']),
    const SizedBox(height: 14), const SearchField(hint: 'Search ICAO, FIR, route or NOTAM number...'),
    const Info(title: 'Search filters', body: 'Validity • Issue time • Subject • Active / expired', icon: Icons.filter_alt_outlined),
    const Info(title: 'NOTAM results', body: 'Original text will be preserved with separate English and Persian explanations.', icon: Icons.info_outline),
    const Info(title: 'English interpretation', body: 'A clear English explanation will appear here.', icon: Icons.translate),
    const Info(title: 'تفسیر فارسی', body: 'ترجمه و تفسیر فارسی NOTAM در این قسمت نمایش داده می‌شود.', icon: Icons.language),
    LanguageChoiceCard(value: language, onChanged: (v) => setState(() => language = v)),
    const Text('Selected language: translation will be shown when the interpretation service is connected.', style: TextStyle(color: Colors.white54, fontSize: 11)),
    const Text('Iran and international NOTAM data access must be validated before live results are enabled.', style: TextStyle(color: gold, fontSize: 11)),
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

class ReferencePage extends StatelessWidget {
  const ReferencePage({super.key});
  @override
  Widget build(BuildContext context) => Page(title: 'Reference Center', child: [
    const SearchField(hint: 'Search documents and titles...'),
    const SizedBox(height: 12),
    for (final item in ['ICAO Annexes  •  Annex 1–19','ICAO Documents','ICAO Manuals',
      'AIP Documents','Aviation Regulations','Training Materials','Other Documents'])
      Info(title: item, body: 'Browse documents and publications', icon: Icons.folder_outlined),
    const Text('PDF upload, download and full-text search will be managed through the administrator panel.',
      style: TextStyle(color: Colors.white54, fontSize: 11)),
  ]);
}
class DailyPage extends StatelessWidget {
  const DailyPage({super.key});
  @override
  Widget build(BuildContext context) => const Page(title: 'Daily Updates', child: [
    SearchField(hint: 'Search news and notices...'),
    Info(title: 'No updates published yet', body: 'New aviation notices and daily information will appear here.', icon: Icons.newspaper),
  ]);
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
    const Text('Product listings will appear here when the online store catalogue is connected.', style: TextStyle(color: Colors.white54, fontSize: 11), textAlign: TextAlign.center),
  ]);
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
