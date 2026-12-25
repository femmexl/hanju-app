import 'package:flutter/material.dart';

import '../jamo.dart';
import '../main.dart';
import '../models.dart';
import 'jamo_page.dart';

class SentenceDetailPage extends StatelessWidget {
  final Sentence sentence;
  const SentenceDetailPage({super.key, required this.sentence});

  @override
  Widget build(BuildContext context) {
    final s = sentence;
    final jamos = jamoOf(s.ko);
    return Scaffold(
      appBar: AppBar(
        title: Text('EP${s.ep} · ${s.tc.split(' --> ').first}'),
        actions: [
          AnimatedBuilder(
            animation: appState,
            builder: (_, __) {
              final fav = appState.favorites.contains(s.id);
              return IconButton(
                icon: Icon(fav ? Icons.star : Icons.star_border,
                    color: fav ? const Color(0xFFD9A441) : null),
                onPressed: () => appState.toggleFav(s.id),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        children: [
          // 原句
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF3A5A6E),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.ko,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        height: 1.45)),
                const SizedBox(height: 8),
                Text(s.roman,
                    style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 13)),
                const SizedBox(height: 10),
                Text(s.zh,
                    style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _section('单词'),
          for (final w in s.words) _wordRow(w),
          const SizedBox(height: 14),
          _section('语法'),
          for (final g in s.grammar) _grammarCard(g),
          if (s.sound.isNotEmpty) ...[
            const SizedBox(height: 14),
            _section('音变（听到的就是这个音）'),
            for (final x in s.sound) _soundRow(x),
          ],
          const SizedBox(height: 14),
          _section('本句用到的 40 音'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final j in jamos)
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => JamoDetailPage(ch: j)),
                  ),
                  child: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFD8DEE2)),
                    ),
                    child: Text(j, style: const TextStyle(fontSize: 20)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (s.tip.isNotEmpty) ...[
            _section('学习要点'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF6E5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_outline, size: 18, color: Color(0xFFB8860B)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(s.tip,
                        style: const TextStyle(fontSize: 14, height: 1.55)),
                  ),
                ],
              ),
            ),
          ],
          if (s.pattern.isNotEmpty) ...[
            const SizedBox(height: 14),
            _section('举一反三'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEDF4EF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(s.pattern, style: const TextStyle(fontSize: 14, height: 1.55)),
            ),
          ],
        ],
      ),
      bottomSheet: _bottomBar(context, s),
    );
  }

  Widget _section(String t) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(t,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.grey[600],
                letterSpacing: 0.5)),
      );

  Widget _wordRow(WordItem w) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(w.w,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1F2A30))),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF0F3),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(w.pos, style: const TextStyle(fontSize: 10, color: Color(0xFF3A5A6E))),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(w.zh,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF444444))),
              ),
            ],
          ),
          if (w.note.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(w.note, style: TextStyle(fontSize: 12, color: Colors.grey[600], height: 1.45)),
          ],
        ],
      ),
    );
  }

  Widget _grammarCard(GrammarItem g) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: const Border(left: BorderSide(color: Color(0xFF3A5A6E), width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(g.name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1F2A30))),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0EDE4),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(g.level, style: const TextStyle(fontSize: 10, color: Color(0xFF7A6A45))),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(g.use, style: const TextStyle(fontSize: 13.5, height: 1.5)),
          if (g.note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(g.note, style: TextStyle(fontSize: 12, color: Colors.grey[600], height: 1.45)),
          ],
        ],
      ),
    );
  }

  Widget _soundRow(SoundItem x) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(x.from, style: const TextStyle(fontSize: 15)),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Icon(Icons.arrow_forward, size: 14, color: Colors.grey),
          ),
          Text(x.to,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFFB0503A))),
          const SizedBox(width: 8),
          Expanded(
            child: Text(x.rule, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar(BuildContext context, Sentence s) {
    return AnimatedBuilder(
      animation: appState,
      builder: (_, __) {
        final learned = appState.learned.contains(s.id);
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, -4)),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => appState.toggleLearned(s.id),
                    icon: Icon(learned ? Icons.check_circle : Icons.circle_outlined, size: 18),
                    label: Text(learned ? '已学' : '标记已学'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      appState.review(s.id, 2);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('记住了，下次见'), duration: Duration(seconds: 1)),
                      );
                    },
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('记住了'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
