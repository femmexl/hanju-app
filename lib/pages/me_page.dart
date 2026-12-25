import 'package:flutter/material.dart';

import '../main.dart';
import 'sentence_detail.dart';

class MePage extends StatelessWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context) {
    final total = appState.sentences.length;
    final learned = appState.learned.length;
    final fav = appState.favorites.length;
    final done = appState.srs.values.where((v) => v >= 2).length;
    final queue = appState.reviewQueue;

    return Scaffold(
      appBar: AppBar(title: const Text('我的学习')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3A5A6E), Color(0xFF5B7F91)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${appState.content?.drama ?? ''}',
                    style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _stat('$learned', '已学'),
                    _stat('$done', '已掌握'),
                    _stat('$fav', '收藏'),
                    _stat('$total', '总句数'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.refresh, color: Color(0xFF3A5A6E)),
              title: const Text('复习', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('待复习 ${queue.length} 句（翻卡：忘了 / 模糊 / 记住）'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReviewPage()),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline, color: Color(0xFF3A5A6E)),
              title: const Text('内容说明'),
              subtitle: Text(
                  '台词取自《${appState.content?.drama ?? ''}》公开韩语字幕，仅作个人学习引用；语法与词义由 AI 分析、人工抽检，可能有疏漏。'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_outline, color: Color(0xFFB0503A)),
              title: const Text('重置学习进度'),
              onTap: () {
                appState.resetProgress();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('已重置')),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String n, String label) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(n,
              style: const TextStyle(
                  color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 11)),
        ],
      ),
    );
  }
}

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  bool show = false;

  @override
  Widget build(BuildContext context) {
    final queue = appState.reviewQueue;
    if (queue.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('复习')),
        body: const Center(child: Text('都复习完了 🎉')),
      );
    }
    final s = queue.first;
    return Scaffold(
      appBar: AppBar(title: Text('复习 · 还剩 ${queue.length} 句')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            Text(s.ko,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, height: 1.45)),
            const SizedBox(height: 10),
            Text(s.roman, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
            const SizedBox(height: 24),
            if (show) ...[
              Text(s.zh, style: const TextStyle(fontSize: 17, height: 1.5)),
              const SizedBox(height: 16),
              for (final g in s.grammar)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('· ${g.name}：${g.use}',
                      style: TextStyle(fontSize: 13, color: Colors.grey[700], height: 1.45)),
                ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SentenceDetailPage(sentence: s)),
                ),
                child: const Text('看完整拆解'),
              ),
            ] else
              FilledButton(
                onPressed: () => setState(() => show = true),
                child: const Text('显示答案'),
              ),
            const Spacer(),
            if (show)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        appState.review(s.id, 0);
                        setState(() => show = false);
                      },
                      child: const Text('忘了'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        appState.review(s.id, 1);
                        setState(() => show = false);
                      },
                      child: const Text('模糊'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        appState.review(s.id, 2);
                        setState(() => show = false);
                      },
                      child: const Text('记住'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
