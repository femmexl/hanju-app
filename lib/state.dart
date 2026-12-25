import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'jamo.dart';
import 'models.dart';

class AppState extends ChangeNotifier {
  Content? content;
  List<Sentence> sentences = [];
  Map<String, List<Sentence>> wordIndex = {};
  Map<String, List<Sentence>> grammarIndex = {};
  Map<String, List<Sentence>> jamoIndex = {};
  Set<String> favorites = {};
  Set<String> learned = {};
  Map<String, int> srs = {}; // id -> 等级 0..3
  bool loading = true;

  Future<void> load() async {
    final raw = await rootBundle.loadString('assets/content.json');
    content = Content.fromJson(json.decode(raw) as Map<String, dynamic>);
    sentences = content!.sentences;
    _buildIndex();
    final prefs = await SharedPreferences.getInstance();
    favorites = (prefs.getStringList('fav') ?? []).toSet();
    learned = (prefs.getStringList('learned') ?? []).toSet();
    final srsRaw = prefs.getString('srs');
    if (srsRaw != null) {
      final m = json.decode(srsRaw) as Map<String, dynamic>;
      srs = m.map((k, v) => MapEntry(k, (v as num).toInt()));
    }
    loading = false;
    notifyListeners();
  }

  void _buildIndex() {
    wordIndex = {};
    grammarIndex = {};
    jamoIndex = {};
    for (final s in sentences) {
      for (final w in s.words) {
        final k = w.w.trim();
        if (k.isEmpty) continue;
        wordIndex.putIfAbsent(k, () => []).add(s);
      }
      for (final g in s.grammar) {
        final k = g.name.trim();
        if (k.isEmpty) continue;
        grammarIndex.putIfAbsent(k, () => []).add(s);
      }
      for (final j in jamoOf(s.ko)) {
        jamoIndex.putIfAbsent(j, () => []).add(s);
      }
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('fav', favorites.toList());
    await prefs.setStringList('learned', learned.toList());
    await prefs.setString('srs', json.encode(srs));
  }

  void toggleFav(String id) {
    if (!favorites.remove(id)) favorites.add(id);
    _save();
    notifyListeners();
  }

  void toggleLearned(String id) {
    if (!learned.remove(id)) learned.add(id);
    _save();
    notifyListeners();
  }

  void resetProgress() {
    favorites.clear();
    learned.clear();
    srs.clear();
    _save();
    notifyListeners();
  }

  void review(String id, int q) {
    // q: 0 忘了 / 1 模糊 / 2 记住
    final cur = srs[id] ?? 0;
    final next = q == 2 ? (cur + 1).clamp(0, 3) : (q == 1 ? cur : 0);
    srs[id] = next;
    learned.add(id);
    _save();
    notifyListeners();
  }

  List<Sentence> get reviewQueue {
    final list = sentences.where((s) => (srs[s.id] ?? 0) < 2).toList();
    list.sort((a, b) => (srs[a.id] ?? 0).compareTo(srs[b.id] ?? 0));
    return list;
  }

  List<String> get eps {
    final set = <String>{};
    for (final s in sentences) {
      set.add(s.ep);
    }
    final list = set.toList()..sort();
    return list;
  }
}
