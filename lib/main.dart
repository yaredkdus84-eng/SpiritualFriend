import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

const navy = Color(0xFF121A33);
const card = Color(0xFF1F2A4D);
const gold = Color(0xFFE8B84A);

void main() => runApp(MaterialApp(
      title: 'Spiritual Friend',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          scaffoldBackgroundColor: navy,
          colorScheme: ColorScheme.fromSeed(
              seedColor: gold, brightness: Brightness.dark, surface: navy)),
      home: const Home(),
    ));

void go(BuildContext c, Widget page) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => page));

Widget tile(IconData? icon, String text, VoidCallback onTap) => Card(
      color: card,
      child: InkWell(
        onTap: onTap,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (icon != null) Icon(icon, size: 48, color: gold),
          const SizedBox(height: 8),
          Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17)),
        ]),
      ),
    );

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) {
    void list(String title, String path) =>
        go(context, Files(title: title, path: path));
    return Scaffold(
      appBar: AppBar(title: const Text('መንፈሳዊ ጓደኛ')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(12),
        children: [
          tile(Icons.school, 'ሰንበት ት/ቤት\nመጻሕፍት',
              () => go(context, const Grades())),
          tile(Icons.search, 'መጽሐፍ ቅዱስ\nጥናት',
              () => list('መጽሐፍ ቅዱስ ጥናት', 'files/tinat')),
          tile(Icons.auto_stories, 'መጽሐፍ ቅዱስ',
              () => list('መጽሐፍ ቅዱስ', 'files/bible')),
          tile(Icons.music_note, 'መዝሙረ ዳዊት',
              () => list('መዝሙረ ዳዊት', 'files/dawit')),
        ],
      ),
    );
  }
}

class Grades extends StatelessWidget {
  const Grades({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ሰንበት ት/ቤት')),
      body: GridView.count(
        crossAxisCount: 3,
        padding: const EdgeInsets.all(12),
        children: [
          for (var g = 1; g <= 12; g++)
            tile(
                null,
                '$gኛ ክፍል',
                () => go(context,
                    Files(title: '$gኛ ክፍል', path: 'files/sunday/$g'))),
        ],
      ),
    );
  }
}

class Files extends StatefulWidget {
  const Files({super.key, required this.title, required this.path});
  final String title, path;
  @override
  State<Files> createState() => _FilesState();
}

class _FilesState extends State<Files> {
  late Future<List> files = load();

  Future<List> load() async {
    final r = await http.get(Uri.parse(
        'https://api.github.com/repos/yaredkdus84-eng/SpiritualFriend/contents/${widget.path}'));
    if (r.statusCode == 404) return [];
    if (r.statusCode != 200) throw Exception('error');
    return (jsonDecode(r.body) as List)
        .where((f) => f['type'] == 'file' && !f['name'].startsWith('.'))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), actions: [
        IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {
                  files = load();
                })),
      ]),
      body: FutureBuilder<List>(
        future: files,
        builder: (context, s) {
          if (s.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.hasError) {
            return const Center(child: Text('ኢንተርኔትህን አረጋግጥ'));
          }
          if (s.data!.isEmpty) {
            return const Center(child: Text('በቅርቡ ይጨመራል'));
          }
          return ListView(children: [
            for (final f in s.data!)
              ListTile(
                leading: const Icon(Icons.menu_book, color: gold),
                title: Text(f['name']),
                onTap: () => launchUrl(Uri.parse(f['download_url']),
                    mode: LaunchMode.externalApplication),
              ),
          ]);
        },
      ),
    );
  }
}
