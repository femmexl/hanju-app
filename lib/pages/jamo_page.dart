import 'package:flutter/material.dart';

import '../main.dart';
import '../models.dart';
import '../widgets.dart';
import 'sentence_detail.dart';

class JamoPage extends StatelessWidget {
  const JamoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final all = appState.jamoTeach;
    final cons = <int>[];
    final vows = <int>[];
    for (var i = 0; i < all.length; i++) {
      // 辅音：字母名是两个字（기역/니은…），元音名是单字（아/애…）
      if (all[i].name.runes.length > 1) {
        cons.add(i);
      } else {
        vows.add(i);
      }
    }
    return Scaffold(
      appBar: AppBar(title: const Text('韩语 40 音')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
        children: [
          _header('辅音 ${cons.length} 个'),
          _grid(context, cons),
          const SizedBox(height: 16),
          _header('元音 ${vows.length} 个'),
          _grid(context, vows),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '点字母看发音教学（怎么张嘴、舌头放哪、中国人易错点、例词），每个都有读音；再往下是剧里含这个字母的句子。',
              style: TextStyle(fontSize: 12, color: Colors.grey[600], height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(6, 10, 6, 8),
        child: Text(t,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF3A5A6E))),
      );

  Widget _grid(BuildContext context, List<int> idxs) {
    final all = appState.jamoTeach;
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 0.92,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: [
        for (final i in idxs)
          Builder(builder: (context) {
            final j = all[i];
            final cnt = appState.jamoIndex[j.ch]?.length ?? 0;
            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => JamoDetailPage(index: i)),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE3E7EA)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(j.ch, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(j.roman, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                    const SizedBox(height: 2),
                    Text('$cnt 句', style: TextStyle(fontSize: 9, color: Colors.grey[400])),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

class JamoDetailPage extends StatelessWidget {
  final int index;
  const JamoDetailPage({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final all = appState.jamoTeach;
    final j = all[index];
    final list = appState.jamoIndex[j.ch] ?? [];

    return Scaffold(
      appBar: AppBar(title: Text('${j.ch} · ${j.name}')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // 头部：字母 + 读音
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Container(
                  width: 92,
                  height: 92,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A5A6E),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Text(j.ch,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 46, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(j.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text('读音 ${j.roman}',
                          style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                      const SizedBox(height: 8),
                      PlayButton(asset: 'jamo/j${index.toString().padLeft(2, '0')}_name.mp3', label: '听字母读音'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // 发音教学
          _card(
            '怎么发音',
            j.mouth,
            icon: Icons.record_voice_over,
            color: const Color(0xFFEAF0F3),
          ),
          if (j.tip.isNotEmpty)
            _card(
              '中国人最容易错',
              j.tip,
              icon: Icons.warning_amber_rounded,
              color: const Color(0xFFFFF6E5),
            ),
          // 例词
          if (j.examples.isNotEmpty) ...[
            _sectionTitle('例词'),
            for (var i = 0; i < j.examples.length; i++)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(j.examples[i].word,
                                  style: const TextStyle(
                                      fontSize: 18, fontWeight: FontWeight.w700)),
                              const SizedBox(width: 8),
                              Text(j.examples[i].roman,
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[500],
                                      fontStyle: FontStyle.italic)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(j.examples[i].zh,
                              style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                        ],
                      ),
                    ),
                    PlayButton(
                      asset: 'jamo/j${index.toString().padLeft(2, '0')}_ex$i.mp3',
                      size: 24,
                    ),
                  ],
                ),
              ),
          ],
          // 剧里句子
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text('剧里含这个字母的句子 · ${list.length}',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.grey[600])),
          ),
          for (final s in list.take(40))
            Card(
              child: ListTile(
                title: Text(s.ko, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${s.dramaZh} · ${s.zh}', maxLines: 2, overflow: TextOverflow.ellipsis),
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

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Text(t,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF3A5A6E))),
      );

  Widget _card(String title, String body, {IconData? icon, Color? color}) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[Icon(icon, size: 15, color: Colors.grey[700]), const SizedBox(width: 6)],
              Text(title,
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700, color: Colors.grey[700])),
            ],
          ),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(fontSize: 14, height: 1.55)),
        ],
      ),
    );
  }
}
