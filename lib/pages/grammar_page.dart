import 'package:flutter/material.dart';

import '../main.dart';
import '../models.dart';
import '../state.dart';
import '../widgets.dart';
import 'sentence_detail.dart';

class GrammarPage extends StatefulWidget {
  const GrammarPage({super.key});

  @override
  State<GrammarPage> createState() => _GrammarPageState();
}

class _GrammarPageState extends State<GrammarPage> {
  String level = '全部';

  @override
  Widget build(BuildContext context) {
    final entries = appState.grammarIndex.values.toList();
    final levels = <String>{'全部'};
    for (final e in entries) {
      if (e.info.level.isNotEmpty) levels.add(e.info.level);
    }
    final sortedLevels = levels.toList()..sort();

    var items = entries;
    if (level != '全部') {
      items = items.where((e) => e.info.level == level).toList();
    }
    items.sort((a, b) {
      final ca = a.sentences.where((s) => s.drama == appState.slug).length;
      final cb = b.sentences.where((s) => s.drama == appState.slug).length;
      if (ca != cb) return cb.compareTo(ca);
      return b.sentences.length.compareTo(a.sentences.length);
    });

    return Scaffold(
      appBar: AppBar(title: Text('语法 · ${entries.length}')),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final l in sortedLevels)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                    child: ChoiceChip(
                      label: Text(l, style: const TextStyle(fontSize: 12)),
                      selected: level == l,
                      onSelected: (_) => setState(() => level = l),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, i) {
                final e = items[i];
                final cur = e.sentences.where((s) => s.drama == appState.slug).length;
                final other = e.sentences.length - cur;
                return Card(
                  child: ListTile(
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(e.key,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0EDE4),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(e.info.level,
                              style: const TextStyle(fontSize: 10, color: Color(0xFF7A6A45))),
                        ),
                      ],
                    ),
                    subtitle: Text(
                      '${e.info.use}${other > 0 ? '  ·  其他剧 $other 句' : ''}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: cur > 0
                        ? Text('$cur 句', style: TextStyle(fontSize: 12, color: Colors.grey[500]))
                        : null,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => GrammarDetailPage(grammarKey: e.key)),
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

class GrammarDetailPage extends StatelessWidget {
  final String grammarKey;
  const GrammarDetailPage({super.key, required this.grammarKey});

  @override
  Widget build(BuildContext context) {
    final key = grammarKey;
    final e = appState.grammarIndex[key];
    if (e == null) {
      return Scaffold(appBar: AppBar(title: Text(key)), body: const Center(child: Text('没有这个语法')));
    }
    final info = e.info;
    final audio = appState.grammarAudio[key];
    final cur = appState.sentencesOfGrammarInDrama(key, appState.slug);
    final others = appState.sentencesOfGrammarOther(key, appState.slug);

    return Scaffold(
      appBar: AppBar(title: Text(key)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(key,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                    ),
                    if (audio != null) PlayButton(asset: 'audio_grammar/$audio', size: 28),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0EDE4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(info.level,
                          style: const TextStyle(fontSize: 12, color: Color(0xFF7A6A45))),
                    ),
                  ],
                ),
                if (info.roman.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(info.roman,
                        style: TextStyle(
                            fontSize: 14, color: Colors.grey[600], fontStyle: FontStyle.italic)),
                  ),
                const SizedBox(height: 8),
                Text(info.use, style: const TextStyle(fontSize: 15, height: 1.5)),
                if (info.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(info.note,
                      style: TextStyle(fontSize: 13, color: Colors.grey[600], height: 1.5)),
                ],
              ],
            ),
          ),
          _section(context, '这部剧里的句子 · ${cur.length}', cur),
          if (others.isNotEmpty)
            _section(context, '其他剧里的句子（举一反三）· ${others.length}', others, showDrama: true),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, List<Sentence> list, {bool showDrama = false}) {
    if (list.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
          child: Text(title,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.grey[600])),
        ),
        for (final s in list)
          Card(
            child: ListTile(
              title: Text(s.ko, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                  showDrama ? '${s.dramaZh} · ${s.zh}' : s.zh,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SentenceDetailPage(sentence: s)),
              ),
            ),
          ),
      ],
    );
  }
}
