import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const MaterialApp(
    title: 'Spiritual Friend', home: Home()));

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late Future<List> files = load();

  Future<List> load() async {
    final r = await http.get(Uri.parse(
        'https://api.github.com/repos/yaredkdus84-eng/SpiritualFriend/contents/files'));
    if (r.statusCode == 404) return [];
    if (r.statusCode != 200) throw Exception('error');
    return jsonDecode(r.body);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Spiritual Friend'), actions: [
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
            return const Center(child: Text('ገና ፋይል የለም'));
          }
          return ListView(children: [
            for (final f in s.data!)
              ListTile(
                leading: const Icon(Icons.description),
                title: Text(f['name']),
                trailing: const Icon(Icons.download),
                onTap: () => launchUrl(Uri.parse(f['download_url']),
                    mode: LaunchMode.externalApplication),
              ),
          ]);
        },
      ),
    );
  }
}
