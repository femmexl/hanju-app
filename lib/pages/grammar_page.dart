import 'package:flutter/material.dart';

import '../main.dart';
import '../models.dart';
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
    final map = <String, GrammarItem>{};
    for (final s in appState.sentences) {
      for (final g in s.grammar) {
        map.putIfAbsent(g.name.trim(), () => g);
      }
    }
    final levels = <String>{'全部'};
    for (final g in map.values) {
      levels.add(g.level);
    }
    final sortedLevels = levels.toList()..sort();

    var items = map.entries.toList();
    if (level != '全部') {
      items = items.where((e) => e.value.level == level).toList();
    }
    items.sort((a, b) {
      final c = (appState.grammarIndex[b.key]?.length ?? 0)
          .compareTo(appState.grammarIndex[a.key]?.length ?? 0);
      return c;
    });

    return Scaffold(
      appBar: AppBar(title: Text('语法 · ${map.length}')),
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
                final name = items[i].key;
                final g = items[i].value;
                final cnt = appState.grammarIndex[name]?.length ?? 0;
                return Card(
                  child: ListTile(
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(name,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0EDE4),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(g.level,
                              style: const TextStyle(fontSize: 10, color: Color(0xFF7A6A45))),
                        ),
                      ],
                    ),
                    subtitle: Text(g.use, maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: Text('$cnt 句', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => GrammarDetailPage(name: name, info: g)),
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
  final String name;
  final GrammarItem info;
  const GrammarDetailPage({super.key, required this.name, required this.info});

  @override
  Widget build(BuildContext context) {
    final list = appState.grammarIndex[name] ?? [];
    return Scaffold(
      appBar: AppBar(title: Text(name)),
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
                      child: Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0EDE4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(info.level, style: const TextStyle(fontSize: 12, color: Color(0xFF7A6A45))),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(info.use, style: const TextStyle(fontSize: 15, height: 1.5)),
                if (info.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(info.note, style: TextStyle(fontSize: 13, color: Colors.grey[600], height: 1.5)),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Text('带这个语法的句子 · ${list.length}',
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
