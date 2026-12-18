import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:adhan/adhan.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/global_location_service.dart';
import 'widgets/live_ticker_bar.dart';
import 'widgets/mosque_selector_card.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AlMiftahApp());
}

class AlMiftahApp extends StatefulWidget {
  const AlMiftahApp({super.key});

  @override
  State<AlMiftahApp> createState() => _AlMiftahAppState();
}

class _AlMiftahAppState extends State<AlMiftahApp> {
  bool _isDark = true;
  bool _isUrdu = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'المفتاح ٹائم',
      debugShowCheckedModeBanner: false,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF07131A),
        colorSchemeSeed: const Color(0xFF0F9D68),
        useMaterial3: true,
      ),
      theme: ThemeData(
        brightness: Brightness.light,
        colorSchemeSeed: const Color(0xFF0F9D68),
        useMaterial3: true,
      ),
      home: HomeShell(
        isUrdu: _isUrdu,
        isDark: _isDark,
        onToggleLang: () => setState(() => _isUrdu = !_isUrdu),
        onToggleTheme: () => setState(() => _isDark = !_isDark),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  final bool isUrdu;
  final bool isDark;
  final VoidCallback onToggleLang;
  final VoidCallback onToggleTheme;

  const HomeShell({
    super.key,
    required this.isUrdu,
    required this.isDark,
    required this.onToggleLang,
    required this.onToggleTheme,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeDashboard(
        isUrdu: widget.isUrdu,
        isDark: widget.isDark,
        onToggleLang: widget.onToggleLang,
        onToggleTheme: widget.onToggleTheme,
        onOpenLibrary: () => setState(() => _tab = 2),
      ),
      const _InfoScreen(title: 'سمت قبلہ گائیڈ'),
      const LibraryScreen(),
      AboutScreen(onOpenLibrary: () => setState(() => _tab = 2)),
    ];

    return Directionality(
      textDirection: widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: pages[_tab],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home), label: 'ہوم'),
            NavigationDestination(icon: Icon(Icons.explore), label: 'قبلہ'),
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'کتب خانہ'),
            NavigationDestination(icon: Icon(Icons.info_outline), label: 'تعارف'),
          ],
        ),
      ),
    );
  }
}

class HomeDashboard extends StatefulWidget {
  final bool isUrdu;
  final bool isDark;
  final VoidCallback onToggleLang;
  final VoidCallback onToggleTheme;
  final VoidCallback onOpenLibrary;

  const HomeDashboard({
    super.key,
    required this.isUrdu,
    required this.isDark,
    required this.onToggleLang,
    required this.onToggleTheme,
    required this.onOpenLibrary,
  });

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  late Timer _timer;
  DateTime _now = DateTime.now();
  int _tasbeehCount = 0;
  final _locService = GlobalLocationService();
  GlobalLocationResult _loc = GlobalLocationService.offlineCities.first;

  final List<MosqueOption> _mosques = const [
    MosqueOption(
      code: 'MC-313',
      name: 'جامع مسجد طوبیٰ',
      city: 'مستونگ',
      times: {'فجر': '05:40 AM', 'ظہر': '01:30 PM', 'عصر': '04:15 PM', 'مغرب': '05:41 PM', 'عشاء': '07:15 PM', 'جمعہ': '01:30 PM'},
    ),
    MosqueOption(
      code: 'MC-101',
      name: 'مسجد الحرام',
      city: 'مکہ مکرمہ',
      times: {'فجر': '05:15 AM', 'ظہر': '12:20 PM', 'عصر': '03:35 PM', 'مغرب': '05:45 PM', 'عشاء': '07:15 PM', 'جمعہ': '12:20 PM'},
    ),
  ];

  late MosqueOption _selectedMosque = _mosques.first;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _now = DateTime.now());
      _syncWidgetPrefs();
    });
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _tasbeehCount = prefs.getInt('tasbeeh_count') ?? 0);
  }

  Future<void> _syncWidgetPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('widget_clock', _fmtTime(_now));
    await prefs.setString('widget_next_prayer', 'فجر — ${_selectedMosque.times['فجر']}');
  }

  Future<void> _incTasbeeh() async {
    final prefs = await SharedPreferences.getInstance();
    final next = _tasbeehCount + 1;
    await prefs.setInt('tasbeeh_count', next);
    setState(() => _tasbeehCount = next);
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _fmtTime(DateTime dt) {
    final h12 = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final ap = dt.hour >= 12 ? 'PM' : 'AM';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(h12)}:${two(dt.minute)}:${two(dt.second)} $ap';
  }

  @override
  Widget build(BuildContext context) {
    final coords = Coordinates(_loc.lat, _loc.lng);
    final params = CalculationMethod.karachi.getParameters()..madhab = Madhab.hanafi;
    final times = PrayerTimes(coords, DateComponents.from(_now), params);

    final tickerText =
        '${_loc.city}, ${_loc.country}  |  ${_fmtTime(_now)}  |  ${_selectedMosque.name} (${_selectedMosque.code})  |  '
        'فجر ${_fmtTime(times.fajr)}  •  ظہر ${_fmtTime(times.dhuhr)}  •  عصر ${_fmtTime(times.asr)}  •  '
        'مغرب ${_fmtTime(times.maghrib)}  •  عشاء ${_fmtTime(times.isha)}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('المفتاح ٹائم'),
        actions: [
          TextButton(onPressed: widget.onToggleLang, child: Text(widget.isUrdu ? 'EN' : 'اردو')),
          IconButton(icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode), onPressed: widget.onToggleTheme),
        ],
      ),
      body: Column(
        children: [
          LiveTickerBar(text: tickerText),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.location_on, color: Colors.tealAccent),
                    title: Text('${_loc.city} (${_loc.country})'),
                    subtitle: Text('${_loc.lat.toStringAsFixed(3)}, ${_loc.lng.toStringAsFixed(3)}'),
                    trailing: FilledButton.tonalIcon(
                      onPressed: () async {
                        final res = await _locService.detectAutoLocation();
                        setState(() => _loc = res);
                      },
                      icon: const Icon(Icons.my_location, size: 16),
                      label: const Text('آٹو GPS'),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                MosqueSelectorCard(
                  mosques: _mosques,
                  selected: _selectedMosque,
                  onChanged: (m) => setState(() => _selectedMosque = m),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(onPressed: widget.onOpenLibrary, icon: const Icon(Icons.library_books), label: const Text('کتب خانہ')),
                    FilledButton.tonalIcon(onPressed: _incTasbeeh, icon: const Icon(Icons.fingerprint), label: Text('تسبیح ($_tasbeehCount)')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final List<File> _books = [];
  final _urlCtrl = TextEditingController();
  bool _downloading = false;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<Directory> _booksDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/books');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<void> _loadBooks() async {
    final dir = await _booksDir();
    final entries = dir.listSync().whereType<File>().where((f) => f.path.toLowerCase().endsWith('.pdf')).toList();
    setState(() {
      _books
        ..clear()
        ..addAll(entries);
    });
  }

  Future<void> _uploadLocalPdf() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (res == null || res.files.single.path == null) return;
    final src = File(res.files.single.path!);
    final dir = await _booksDir();
    final dst = File('${dir.path}/${res.files.single.name}');
    await src.copy(dst.path);
    await _loadBooks();
  }

  Future<void> _downloadPdfFromUrl() async {
    final url = _urlCtrl.text.trim();
    if (!url.startsWith('http')) return;
    setState(() => _downloading = true);
    try {
      final dir = await _booksDir();
      final name = Uri.parse(url).pathSegments.isNotEmpty ? Uri.parse(url).pathSegments.last : 'book_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final fileName = name.toLowerCase().endsWith('.pdf') ? name : '$name.pdf';
      final dst = File('${dir.path}/$fileName');
      await Dio().download(url, dst.path);
      _urlCtrl.clear();
      await _loadBooks();
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('کتب خانہ (ذاتی لائبریری)')),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(onPressed: _uploadLocalPdf, icon: const Icon(Icons.upload_file), label: const Text('موبائل سے PDF اپلوڈ')),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: TextField(controller: _urlCtrl, decoration: const InputDecoration(hintText: 'آن لائن PDF لنک پیسٹ کریں...', border: OutlineInputBorder()))),
                const SizedBox(width: 8),
                FilledButton(onPressed: _downloading ? null : _downloadPdfFromUrl, child: Text(_downloading ? '...' : 'ڈاؤنلوڈ')),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _books.isEmpty
                  ? const Center(child: Text('ابھی کوئی PDF کتاب موجود نہیں۔'))
                  : ListView.builder(
                      itemCount: _books.length,
                      itemBuilder: (_, i) {
                        final f = _books[i];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.picture_as_pdf, color: Colors.amber),
                            title: Text(f.uri.pathSegments.last),
                            subtitle: const Text('آف لائن محفوظ'),
                            onTap: () => OpenFilex.open(f.path),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  final VoidCallback onOpenLibrary;
  const AboutScreen({super.key, required this.onOpenLibrary});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المفتاح ٹائم — تعارف')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: ListTile(
              leading: Icon(Icons.verified_user, size: 36, color: Colors.tealAccent),
              title: Text('المفتاح ٹائم (Al-Miftah Time)', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('مرتب / About: حکیم مفتی امین صفدر
ای میل: maminbal7@gmail.com'),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: onOpenLibrary, icon: const Icon(Icons.menu_book), label: const Text('کتب خانہ کھولیں')),
        ],
      ),
    );
  }
}

class _InfoScreen extends StatelessWidget {
  final String title;
  const _InfoScreen({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('$title — آف لائن موڈ میں فعال')),
    );
  }
}
