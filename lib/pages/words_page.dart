import 'package:flutter/material.dart';

import '../main.dart';
import '../models.dart';
import '../widgets.dart';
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
    final keys = appState.currentWords;
    final filtered = q.isEmpty
        ? keys
        : keys.where((k) {
            final info = appState.wordInfo[k];
            return k.contains(q) || (info?.zh.contains(q) ?? false) || (info?.roman.contains(q.toLowerCase()) ?? false);
          }).toList();

    return Scaffold(
      appBar: AppBar(title: Text('单词 · ${keys.length}')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: '搜韩文 / 中文 / 罗马音',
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
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final k = filtered[i];
                final w = appState.wordInfo[k]!;
                final audio = appState.wordAudio[k];
                return Card(
                  child: ListTile(
                    title: Row(
                      children: [
                        Text(k, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(width: 6),
                        if (w.roman.isNotEmpty)
                          Text(w.roman,
                              style: TextStyle(
                                  fontSize: 11, color: Colors.grey[500], fontStyle: FontStyle.italic)),
                        const SizedBox(width: 6),
                        Text(w.pos, style: TextStyle(fontSize: 10, color: Colors.grey[400])),
                      ],
                    ),
                    subtitle: Text(w.zh, maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: audio == null
                        ? null
                        : PlayButton(asset: 'audio_word/$audio'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => WordDetailPage(word: k)),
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
  const WordDetailPage({super.key, required this.word});

  @override
  Widget build(BuildContext context) {
    final info = appState.wordInfo[word];
    final audio = appState.wordAudio[word];
    final inDrama = (appState.wordIndex[word] ?? [])
        .where((s) => s.drama == appState.slug)
        .toList();
    final others = appState.otherDramaSentences(word, appState.slug);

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
                    if (info != null && info.pos.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF0F3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(info.pos,
                            style: const TextStyle(fontSize: 12, color: Color(0xFF3A5A6E))),
                      ),
                    const Spacer(),
                    if (audio != null) PlayButton(asset: 'audio_word/$audio', size: 28),
                  ],
                ),
                if (info != null && info.roman.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(info.roman,
                        style: TextStyle(
                            fontSize: 14, color: Colors.grey[600], fontStyle: FontStyle.italic)),
                  ),
                const SizedBox(height: 8),
                if (info != null) Text(info.zh, style: const TextStyle(fontSize: 16)),
                if (info != null && info.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(info.note,
                      style: TextStyle(fontSize: 13, color: Colors.grey[600], height: 1.5)),
                ],
              ],
            ),
          ),
          _section(context, '这部剧里的句子 · ${inDrama.length}', inDrama),
          if (others.isNotEmpty) _section(context, '其他剧里的句子 · ${others.length}', others, showDrama: true),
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
