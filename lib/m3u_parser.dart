import 'dart:convert';

class Channel {
  final String name;
  final String url;
  final String? logo;
  final String group;
  final Map<String, String> headers;

  const Channel({
    required this.name,
    required this.url,
    this.logo,
    this.group = '',
    this.headers = const {},
  });
}

final RegExp _attr = RegExp(r'([\w-]+)="([^"]*)"');

/// Parses an M3U / M3U8 playlist text into a list of channels.
/// Top-level function so it can run in an isolate via compute().
List<Channel> parseM3u(String text) {
  final out = <Channel>[];
  String? name;
  String? logo;
  String group = '';
  Map<String, String> headers = {};

  for (final raw in const LineSplitter().convert(text)) {
    final line = raw.trim();
    if (line.isEmpty) continue;

    if (line.startsWith('#EXTINF')) {
      logo = null;
      group = '';
      headers = {};
      for (final m in _attr.allMatches(line)) {
        final key = m.group(1)!.toLowerCase();
        final value = m.group(2)!;
        if (key == 'tvg-logo') logo = value.isEmpty ? null : value;
        if (key == 'group-title') group = value;
      }
      final lastQuote = line.lastIndexOf('"');
      final comma = line.indexOf(',', lastQuote < 0 ? 0 : lastQuote);
      name = comma >= 0 ? line.substring(comma + 1).trim() : '';
    } else if (line.startsWith('#EXTVLCOPT:')) {
      final kv = line.substring(11);
      final i = kv.indexOf('=');
      if (i > 0) {
        final k = kv.substring(0, i).toLowerCase();
        final v = kv.substring(i + 1);
        if (k == 'http-user-agent') headers['User-Agent'] = v;
        if (k == 'http-referrer' || k == 'http-referer') headers['Referer'] = v;
      }
    } else if (!line.startsWith('#')) {
      if (name != null) {
        out.add(Channel(
          name: name.isEmpty ? line : name,
          url: line,
          logo: logo,
          group: group,
          headers: headers,
        ));
      }
      name = null;
    }
  }
  return out;
}
