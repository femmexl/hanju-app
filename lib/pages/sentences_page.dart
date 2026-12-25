import 'package:flutter/material.dart';

import '../main.dart';
import '../models.dart';
import 'sentence_detail.dart';

class SentencesPage extends StatefulWidget {
  const SentencesPage({super.key});

  @override
  State<SentencesPage> createState() => _SentencesPageState();
}

class _SentencesPageState extends State<SentencesPage> {
  String filter = 'all';
  String? ep;

  @override
  Widget build(BuildContext context) {
    final all = appState.sentences;
    var list = all;
    if (filter == 'fav') {
      list = list.where((s) => appState.favorites.contains(s.id)).toList();
    } else if (filter == 'todo') {
      list = list.where((s) => !appState.learned.contains(s.id)).toList();
    }
    if (ep != null) {
      list = list.where((s) => s.ep == ep).toList();
    }

    final today = all.isEmpty
        ? null
        : all[DateTime.now().difference(DateTime(2026, 1, 1)).inDays % all.length];

    return Scaffold(
      appBar: AppBar(
        title: const Text('看韩剧学韩语'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${all.length} 句',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // 剧库切换
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (var i = 0; i < appState.dramas.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                    child: ChoiceChip(
                      label: Text(appState.dramas[i].zh, style: const TextStyle(fontSize: 12)),
                      selected: appState.dramaIndex == i,
                      onSelected: (_) {
                        setState(() => ep = null);
                        appState.setDrama(i);
                      },
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ),
          if (today != null) _TodayCard(s: today),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _chip('全部', filter == 'all', () => setState(() => filter = 'all')),
                _chip('收藏', filter == 'fav', () => setState(() => filter = 'fav')),
                _chip('未学', filter == 'todo', () => setState(() => filter = 'todo')),
                const VerticalDivider(width: 16, indent: 10, endIndent: 10),
                _chip('全部集', ep == null, () => setState(() => ep = null)),
                for (final e in appState.eps)
                  _chip('EP$e', ep == e, () => setState(() => ep = e)),
              ],
            ),
          ),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: Text('这里还没有句子')),
            ),
          for (final s in list) _SentenceTile(s: s),
        ],
      ),
    );
  }

  Widget _chip(String label, bool active, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: active,
        onSelected: (_) => onTap(),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  final Sentence s;
  const _TodayCard({required this.s});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF3A5A6E),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SentenceDetailPage(sentence: s)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.today, color: Colors.white70, size: 16),
                  const SizedBox(width: 6),
                  Text('今日一句',
                      style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
                  const Spacer(),
                  Text('${s.dramaZh} · EP${s.ep}',
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                s.ko,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(s.zh,
                  style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SentenceTile extends StatelessWidget {
  final Sentence s;
  const _SentenceTile({required this.s});

  @override
  Widget build(BuildContext context) {
    final learned = appState.learned.contains(s.id);
    final fav = appState.favorites.contains(s.id);
    final p = s.politeness;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SentenceDetailPage(sentence: s)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('EP${s.ep}',
                      style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                  const SizedBox(width: 8),
                  if (p.level.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: p.isPolite ? const Color(0xFFE7F1EC) : const Color(0xFFF6EAE6),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        p.isPolite ? '敬语' : '半语',
                        style: TextStyle(
                          fontSize: 9,
                          color: p.isPolite ? const Color(0xFF3E7A5B) : const Color(0xFF9C5B45),
                        ),
                      ),
                    ),
                  if (learned)
                    const Padding(
                      padding: EdgeInsets.only(left: 6),
                      child: Icon(Icons.check_circle, size: 14, color: Color(0xFF4C8C6B)),
                    ),
                  const Spacer(),
                  if (fav) const Icon(Icons.star, size: 14, color: Color(0xFFD9A441)),
                ],
              ),
              const SizedBox(height: 6),
              Text(s.ko,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w600, height: 1.4)),
              const SizedBox(height: 4),
              Text(s.zh,
                  style: TextStyle(fontSize: 13, color: Colors.grey[700], height: 1.4)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final g in s.grammar.take(3))
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF0F3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(g.name,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF3A5A6E))),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
