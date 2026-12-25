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

class Tone {
  final String emotion;
  final String pitch;
  final String speed;
  final String stress;
  final String pause;
  Tone({required this.emotion, required this.pitch, required this.speed, required this.stress, required this.pause});

  factory Tone.fromJson(Map<String, dynamic>? j) {
    j ??= {};
    return Tone(
      emotion: (j['emotion'] ?? '').toString(),
      pitch: (j['pitch'] ?? '').toString(),
      speed: (j['speed'] ?? '').toString(),
      stress: (j['stress'] ?? '').toString(),
      pause: (j['pause'] ?? '').toString(),
    );
  }
}

class SpokenDiff {
  final String type;
  final String book;
  final String actual;
  final String why;
  SpokenDiff({required this.type, required this.book, required this.actual, required this.why});

  factory SpokenDiff.fromJson(Map<String, dynamic> j) => SpokenDiff(
        type: (j['type'] ?? '').toString(),
        book: (j['book'] ?? '').toString(),
        actual: (j['actual'] ?? '').toString(),
        why: (j['why'] ?? '').toString(),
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
  final String speaker;
  final String gender;
  final Tone tone;
  final String bookVersion;
  final List<SpokenDiff> spoken;
  final String summary;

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
    required this.speaker,
    required this.gender,
    required this.tone,
    required this.bookVersion,
    required this.spoken,
    required this.summary,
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
        speaker: (j['speaker'] ?? '').toString(),
        gender: (j['gender'] ?? '').toString(),
        tone: Tone.fromJson(j['tone'] as Map<String, dynamic>?),
        bookVersion: (j['book_version'] ?? '').toString(),
        spoken: ((j['spoken'] ?? []) as List)
            .map((e) => SpokenDiff.fromJson(e as Map<String, dynamic>))
            .toList(),
        summary: (j['summary'] ?? '').toString(),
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
