import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'm3u_parser.dart';
import 'player_screen.dart';
import 'sources.dart';

final Map<String, List<Channel>> _cache = {};

class _Msg implements Exception {
  final String text;
  _Msg(this.text);
}

class _Result {
  final List<Channel> channels;
  final String? error;
  _Result(this.channels, this.error);
}

List<String> _tokens(String group) => group
    .split(';')
    .map((e) => e.trim())
    .where((e) => e.isNotEmpty)
    .toList();

Future<_Result> _fetchOne(String url) async {
  try {
    final res =
        await http.get(Uri.parse(url)).timeout(const Duration(seconds: 45));
    if (res.statusCode == 404) {
      return _Result([], 'اس کی پلے لسٹ دستیاب نہیں ہے');
    }
    if (res.statusCode != 200) {
      return _Result([], 'سرور کا جواب: ${res.statusCode}');
    }
    final text = utf8.decode(res.bodyBytes, allowMalformed: true);
    return _Result(await compute(parseM3u, text), null);
  } catch (_) {
    return _Result(
        [], 'لسٹ لوڈ نہیں ہو سکی۔ انٹرنیٹ چیک کر کے دوبارہ کوشش کریں۔');
  }
}

class ChannelsScreen extends StatefulWidget {
  final Source source;
  const ChannelsScreen({super.key, required this.source});

  @override
  State<ChannelsScreen> createState() => _ChannelsScreenState();
}

class _ChannelsScreenState extends State<ChannelsScreen> {
  List<Channel> _all = [];
  List<String> _groups = [];
  String? _group;
  String _query = '';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _apply(List<Channel> list) {
    final counts = <String, int>{};
    for (final c in list) {
      for (final t in _tokens(c.group)) {
        counts[t] = (counts[t] ?? 0) + 1;
      }
    }
    final groups = counts.keys.toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    setState(() {
      _all = list;
      _groups = groups.take(16).toList();
      _group = null;
      _loading = false;
    });
  }

  Future<void> _load({bool force = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final key = widget.source.key;

    if (!force && _cache.containsKey(key)) {
      _apply(_cache[key]!);
      return;
    }

    final results = await Future.wait(widget.source.urls.map(_fetchOne));
    if (!mounted) return;

    final seen = <String>{};
    final merged = <Channel>[];
    String? firstError;
    var ok = 0;
    for (final r in results) {
      if (r.error != null) {
        firstError ??= r.error;
        continue;
      }
      ok++;
      for (final c in r.channels) {
        if (seen.add(c.url)) merged.add(c);
      }
    }

    if (ok == 0) {
      setState(() {
        _error = firstError ?? 'لسٹ لوڈ نہیں ہو سکی۔';
        _loading = false;
      });
      return;
    }

    var list = merged;
    final only = widget.source.onlyGroups.map((e) => e.toLowerCase()).toSet();
    if (only.isNotEmpty) {
      list = merged
          .where((c) =>
              _tokens(c.group).any((t) => only.contains(t.toLowerCase())))
          .toList();
    }
    _cache[key] = list;
    _apply(list);
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final shown = _all.where((c) {
      if (_group != null && !_tokens(c.group).contains(_group)) return false;
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          c.group.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.source.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _load(force: true),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off, size: 48),
                        const SizedBox(height: 12),
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () => _load(force: true),
                          child: const Text('دوبارہ کوشش کریں'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                      child: TextField(
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'چینل تلاش کریں',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onChanged: (v) => setState(() => _query = v),
                      ),
                    ),
                    if (_groups.isNotEmpty)
                      SizedBox(
                        height: 48,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          children: [
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 8),
                              child: ChoiceChip(
                                label: const Text('سب'),
                                selected: _group == null,
                                onSelected: (_) =>
                                    setState(() => _group = null),
                              ),
                            ),
                            for (final g in _groups)
                              Padding(
                                padding:
                                    const EdgeInsetsDirectional.only(end: 8),
                                child: ChoiceChip(
                                  label: Text(g),
                                  selected: _group == g,
                                  onSelected: (_) => setState(
                                      () => _group = _group == g ? null : g),
                                ),
                              ),
                          ],
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 2),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text('${shown.length} چینل'),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: shown.length,
                        itemBuilder: (context, i) {
                          final c = shown[i];
                          return ListTile(
                            leading: SizedBox(
                              width: 48,
                              height: 48,
                              child: c.logo == null
                                  ? const Icon(Icons.tv)
                                  : Image.network(
                                      c.logo!,
                                      fit: BoxFit.contain,
                                      cacheWidth: 96,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.tv),
                                    ),
                            ),
                            title: Text(
                              c.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: c.group.isEmpty
                                ? null
                                : Text(
                                    c.group,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    PlayerScreen(channels: shown, index: i),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}
