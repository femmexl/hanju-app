// 数据模型
class WordItem {
  final String w;
  final String pos;
  final String zh;
  final String note;
  WordItem({required this.w, required this.pos, required this.zh, required this.note});

  factory WordItem.fromJson(Map<String, dynamic> j) => WordItem(
        w: (j['w'] ?? '').toString(),
        pos: (j['pos'] ?? '').toString(),
        zh: (j['zh'] ?? '').toString(),
        note: (j['note'] ?? '').toString(),
      );
}

class GrammarItem {
  final String name;
  final String level;
  final String use;
  final String note;
  GrammarItem({required this.name, required this.level, required this.use, required this.note});

  factory GrammarItem.fromJson(Map<String, dynamic> j) => GrammarItem(
        name: (j['name'] ?? '').toString(),
        level: (j['level'] ?? '').toString(),
        use: (j['use'] ?? '').toString(),
        note: (j['note'] ?? '').toString(),
      );
}

class SoundItem {
  final String from;
  final String to;
  final String rule;
  SoundItem({required this.from, required this.to, required this.rule});

  factory SoundItem.fromJson(Map<String, dynamic> j) => SoundItem(
        from: (j['from'] ?? '').toString(),
        to: (j['to'] ?? '').toString(),
        rule: (j['rule'] ?? '').toString(),
      );
}

class Sentence {
  final String id;
  final String ep;
  final String tc;
  final String ko;
  final String roman;
  final String zh;
  final List<WordItem> words;
  final List<GrammarItem> grammar;
  final List<SoundItem> sound;
  final String tip;
  final String pattern;

  Sentence({
    required this.id,
    required this.ep,
    required this.tc,
    required this.ko,
    required this.roman,
    required this.zh,
    required this.words,
    required this.grammar,
    required this.sound,
    required this.tip,
    required this.pattern,
  });

  factory Sentence.fromJson(Map<String, dynamic> j) => Sentence(
        id: (j['id'] ?? '').toString(),
        ep: (j['ep'] ?? '').toString(),
        tc: (j['tc'] ?? '').toString(),
        ko: (j['ko'] ?? '').toString(),
        roman: (j['roman'] ?? '').toString(),
        zh: (j['zh'] ?? '').toString(),
        words: ((j['words'] ?? []) as List).map((e) => WordItem.fromJson(e as Map<String, dynamic>)).toList(),
        grammar: ((j['grammar'] ?? []) as List).map((e) => GrammarItem.fromJson(e as Map<String, dynamic>)).toList(),
        sound: ((j['sound'] ?? []) as List).map((e) => SoundItem.fromJson(e as Map<String, dynamic>)).toList(),
        tip: (j['tip'] ?? '').toString(),
        pattern: (j['pattern'] ?? '').toString(),
      );
}

class Content {
  final String drama;
  final List<Sentence> sentences;
  Content({required this.drama, required this.sentences});

  factory Content.fromJson(Map<String, dynamic> j) => Content(
        drama: (j['drama'] ?? '').toString(),
        sentences: ((j['sentences'] ?? []) as List)
            .map((e) => Sentence.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
