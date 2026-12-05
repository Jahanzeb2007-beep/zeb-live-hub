import 'package:flutter/material.dart';

import 'channels_screen.dart';
import 'sources.dart';

void main() => runApp(const IptvApp());

class IptvApp extends StatelessWidget {
  const IptvApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'آئی پی ٹی وی',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('آئی پی ٹی وی'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'خاص'),
              Tab(text: 'ممالک'),
              Tab(text: 'زمرے'),
              Tab(text: 'زبانیں'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            SourceList(items: special),
            SourceList(items: countries, searchable: true),
            SourceList(items: categories),
            SourceList(items: languages, searchable: true),
          ],
        ),
      ),
    );
  }
}

class SourceList extends StatefulWidget {
  final List<Source> items;
  final bool searchable;
  const SourceList({super.key, required this.items, this.searchable = false});

  @override
  State<SourceList> createState() => _SourceListState();
}

class _SourceListState extends State<SourceList> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final shown = q.isEmpty
        ? widget.items
        : widget.items
            .where((s) =>
                s.title.contains(q) || s.subtitle.toLowerCase().contains(q))
            .toList();

    return Column(
      children: [
        if (widget.searchable)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'تلاش کریں (اردو یا English)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: shown.length,
            itemBuilder: (context, i) {
              final s = shown[i];
              return ListTile(
                leading: Text(s.leading, style: const TextStyle(fontSize: 28)),
                title: Text(s.title),
                subtitle: Text(s.subtitle),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ChannelsScreen(source: s),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
