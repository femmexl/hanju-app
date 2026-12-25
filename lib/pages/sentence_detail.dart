import 'package:audioplayers/audioplayers.dart';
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
                Row(
                  children: [
                    if (s.politeness.level.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: s.politeness.isPolite
                              ? const Color(0xFF2F6B4F)
                              : const Color(0xFF8A4B36),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(s.politeness.shortLabel,
                            style: const TextStyle(color: Colors.white, fontSize: 10)),
                      ),
                    if (s.speaker.isNotEmpty)
                      Text('${s.speaker}${s.gender.isNotEmpty && s.gender != '未知' ? ' · ${s.gender}' : ''}',
                          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
                    const Spacer(),
                    _PlayButton(asset: 'audio/${s.id}.mp3'),
                  ],
                ),
                const SizedBox(height: 4),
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
          if (s.tone.emotion.isNotEmpty || s.summary.isNotEmpty) ...[
            _section('语气（原剧怎么说）'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: const Border(left: BorderSide(color: Color(0xFFB0503A), width: 3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (s.tone.emotion.isNotEmpty) _tag('情绪 ${s.tone.emotion}'),
                      if (s.tone.pitch.isNotEmpty) _tag('语调 ${s.tone.pitch}'),
                      if (s.tone.speed.isNotEmpty) _tag('语速 ${s.tone.speed}'),
                      if (s.tone.stress.isNotEmpty) _tag('重读 ${s.tone.stress}'),
                      if (s.tone.pause.isNotEmpty) _tag('停顿 ${s.tone.pause}'),
                    ],
                  ),
                  if (s.summary.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(s.summary, style: const TextStyle(fontSize: 13, height: 1.5)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (s.spoken.isNotEmpty || s.bookVersion.isNotEmpty) ...[
            _section('口语 vs 书本'),
            if (s.bookVersion.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0EDE4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('书本', style: TextStyle(fontSize: 11, color: Color(0xFF7A6A45))),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(s.bookVersion, style: const TextStyle(fontSize: 14, height: 1.45)),
                    ),
                  ],
                ),
              ),
            for (final d in s.spoken) _spokenCard(d),
            const SizedBox(height: 14),
          ],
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
                  onTap: () {
                    final idx = appState.jamoTeach.indexWhere((e) => e.ch == j);
                    if (idx >= 0) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => JamoDetailPage(index: idx)),
                      );
                    }
                  },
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
              const SizedBox(width: 6),
              if (w.roman.isNotEmpty)
                Text(w.roman,
                    style: TextStyle(fontSize: 11, color: Colors.grey[500], fontStyle: FontStyle.italic)),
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
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(g.name,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1F2A30))),
                    const SizedBox(width: 6),
                    if (g.roman.isNotEmpty)
                      Text(g.roman,
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey[500], fontStyle: FontStyle.italic)),
                  ],
                ),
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

  Widget _tag(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF6EDE9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(t, style: const TextStyle(fontSize: 12, color: Color(0xFF8A4B36))),
      );

  Widget _spokenCard(SpokenDiff d) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE3E7EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF3A5A6E),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(d.type, style: const TextStyle(fontSize: 10, color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(d.book,
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                        decoration: TextDecoration.lineThrough)),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.arrow_forward, size: 14, color: Colors.grey),
              ),
              Expanded(
                child: Text(d.actual,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFFB0503A))),
              ),
            ],
          ),
          if (d.why.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(d.why, style: TextStyle(fontSize: 12, color: Colors.grey[700], height: 1.45)),
          ],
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


class _PlayButton extends StatefulWidget {
  final String asset;
  const _PlayButton({super.key, required this.asset});

  @override
  State<_PlayButton> createState() => _PlayButtonState();
}

class _PlayButtonState extends State<_PlayButton> {
  final AudioPlayer player = AudioPlayer();
  bool playing = false;

  @override
  void initState() {
    super.initState();
    player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => playing = false);
    });
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (playing) {
      await player.stop();
      if (mounted) setState(() => playing = false);
      return;
    }
    try {
      await player.play(AssetSource(widget.asset));
      if (mounted) setState(() => playing = true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('这句还没有语音'), duration: Duration(seconds: 1)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _toggle,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.18),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(playing ? Icons.stop : Icons.play_arrow, size: 16, color: Colors.white),
            const SizedBox(width: 4),
            Text(playing ? '停止' : '听原句',
                style: const TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
