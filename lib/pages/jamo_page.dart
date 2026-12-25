import 'package:flutter/material.dart';

import '../jamo.dart';
import '../main.dart';
import 'sentence_detail.dart';

class JamoPage extends StatelessWidget {
  const JamoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('韩语 40 音')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
        children: [
          _header('辅音 19 个'),
          _grid(context, kConsonants),
          const SizedBox(height: 16),
          _header('元音 21 个'),
          _grid(context, kVowels),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '点任意一个字母，看它的发音要点，以及含这个字母的韩剧句子。句子里的字母会自动标出来。',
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

  Widget _grid(BuildContext context, List<Jamo> list) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 0.95,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: [
        for (final j in list)
          Builder(builder: (context) {
            final cnt = appState.jamoIndex[j.ch]?.length ?? 0;
            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => JamoDetailPage(ch: j.ch)),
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
  final String ch;
  const JamoDetailPage({super.key, required this.ch});

  @override
  Widget build(BuildContext context) {
    final info = jamoInfo(ch);
    final list = appState.jamoIndex[ch] ?? [];
    return Scaffold(
      appBar: AppBar(title: Text(ch)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A5A6E),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(ch,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 44, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(info?.name ?? '',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('读音 ${info?.roman ?? ''}',
                          style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                      const SizedBox(height: 6),
                      Text(info?.note ?? '',
                          style: const TextStyle(fontSize: 13, height: 1.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Text('含这个字母的句子 · ${list.length}',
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
