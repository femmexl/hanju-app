import 'package:flutter/material.dart';

import '../main.dart';
import '../models.dart';
import 'sentence_detail.dart';

class WordsPage extends StatefulWidget {
  const WordsPage({super.key});

  @override
  State<WordsPage> createState() => _WordsPageState();
}

class _WordsPageState extends State<WordsPage> {
  String q = '';

  @override
  Widget build(BuildContext context) {
    // 聚合词条
    final map = <String, WordItem>{};
    for (final s in appState.sentences) {
      for (final w in s.words) {
        map.putIfAbsent(w.w.trim(), () => w);
      }
    }
    var keys = map.keys.toList();
    if (q.isNotEmpty) {
      keys = keys.where((k) => k.contains(q) || (map[k]?.zh.contains(q) ?? false)).toList();
    }
    keys.sort((a, b) => (appState.wordIndex[b]?.length ?? 0).compareTo(appState.wordIndex[a]?.length ?? 0));

    return Scaffold(
      appBar: AppBar(title: Text('单词 · ${map.length}')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: '搜韩文或中文',
                prefixIcon: const Icon(Icons.search, size: 20),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => setState(() => q = v.trim()),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: keys.length,
              itemBuilder: (context, i) {
                final k = keys[i];
                final w = map[k]!;
                final cnt = appState.wordIndex[k]?.length ?? 0;
                return Card(
                  child: ListTile(
                    title: Row(
                      children: [
                        Text(k, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(width: 8),
                        Text(w.pos, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                      ],
                    ),
                    subtitle: Text(w.zh, maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: Text('$cnt 句', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => WordDetailPage(word: k, info: w)),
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

class WordDetailPage extends StatelessWidget {
  final String word;
  final WordItem info;
  const WordDetailPage({super.key, required this.word, required this.info});

  @override
  Widget build(BuildContext context) {
    final list = appState.wordIndex[word] ?? [];
    return Scaffold(
      appBar: AppBar(title: Text(word)),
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
                    Text(word, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF0F3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(info.pos, style: const TextStyle(fontSize: 12, color: Color(0xFF3A5A6E))),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(info.zh, style: const TextStyle(fontSize: 16)),
                if (info.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(info.note, style: TextStyle(fontSize: 13, color: Colors.grey[600], height: 1.5)),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Text('出现过的句子 · ${list.length}',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.grey[600])),
          ),
          for (final s in list)
            Card(
              child: ListTile(
                title: Text(s.ko, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(s.zh, maxLines: 2, overflow: TextOverflow.ellipsis),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SentenceDetailPage(sentence: s)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
