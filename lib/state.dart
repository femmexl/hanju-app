import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'jamo.dart';
import 'models.dart';

class GrammarEntry {
  final String key;
  final GrammarItem info;
  final List<Sentence> sentences;
  GrammarEntry({required this.key, required this.info, required this.sentences});
}

class AppState extends ChangeNotifier {
  Content? content;
  List<Drama> dramas = [];
  int dramaIndex = 0;

  List<Sentence> allSentences = [];
  Map<String, List<Sentence>> wordIndex = {};     // word -> 全剧句子
  Map<String, WordItem> wordInfo = {};
  Map<String, GrammarEntry> grammarIndex = {};    // key -> 跨剧
  Map<String, List<Sentence>> jamoIndex = {};     // jamo -> 全剧句子

  Set<String> favorites = {};
  Set<String> learned = {};
  Map<String, int> srs = {};
  bool loading = true;

  Drama? get drama => dramas.isEmpty ? null : dramas[dramaIndex];
  String get slug => drama?.slug ?? '';
  List<Sentence> get sentences => drama?.sentences ?? [];
  List<JamoTeach> get jamoTeach => content?.jamo ?? [];
  Map<String, String> get wordAudio => content?.wordAudio ?? {};
  Map<String, String> get grammarAudio => content?.grammarAudio ?? {};

  Future<void> load() async {
    final raw = await rootBundle.loadString('assets/content.json');
    content = Content.fromJson(json.decode(raw) as Map<String, dynamic>);
    dramas = content!.dramas;
    for (final d in dramas) {
      for (final s in d.sentences) {
        allSentences.add(s);
      }
    }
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
    wordInfo = {};
    grammarIndex = {};
    jamoIndex = {};
    for (final s in allSentences) {
      for (final w in s.words) {
        final k = w.w.trim();
        if (k.isEmpty) continue;
        wordIndex.putIfAbsent(k, () => []).add(s);
        wordInfo.putIfAbsent(k, () => w);
      }
      for (final g in s.grammar) {
        final k = g.key.trim().isEmpty ? g.name.trim() : g.key.trim();
        if (k.isEmpty) continue;
        final e = grammarIndex.putIfAbsent(k, () => GrammarEntry(key: k, info: g, sentences: []));
        e.sentences.add(s);
      }
      for (final j in jamoOf(s.ko)) {
        jamoIndex.putIfAbsent(j, () => []).add(s);
      }
    }
  }

  void setDrama(int i) {
    if (i < 0 || i >= dramas.length) return;
    dramaIndex = i;
    notifyListeners();
  }

  /// 当前剧的词（按出现次数排序）
  List<String> get currentWords {
    final set = <String>{};
    for (final s in sentences) {
      for (final w in s.words) {
        if (w.w.trim().isNotEmpty) set.add(w.w.trim());
      }
    }
    final list = set.toList();
    list.sort((a, b) => _countIn(a, sentences).compareTo(_countIn(b, sentences)));
    return list;
  }

  int _countIn(String word, List<Sentence> list) {
    var n = 0;
    for (final s in list) {
      for (final w in s.words) {
        if (w.w.trim() == word) n++;
      }
    }
    return n;
  }

  /// 某词在其他剧里的例句
  List<Sentence> otherDramaSentences(String word, String currentSlug) {
    final all = wordIndex[word] ?? [];
    return all.where((s) => s.drama != currentSlug).toList();
  }

  List<Sentence> sentencesOfGrammarInDrama(String key, String slug) {
    final e = grammarIndex[key];
    if (e == null) return [];
    return e.sentences.where((s) => s.drama == slug).toList();
  }

  List<Sentence> sentencesOfGrammarOther(String key, String slug) {
    final e = grammarIndex[key];
    if (e == null) return [];
    return e.sentences.where((s) => s.drama != slug).toList();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('fav', favorites.toList());
    await prefs.setStringList('learned', learned.toList());
    await prefs.setString('srs', json.encode(srs));
  }

  void resetProgress() {
    favorites.clear();
    learned.clear();
    srs.clear();
    _save();
    notifyListeners();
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

  void review(String id, int q) {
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
    return set.toList()..sort();
  }
}
