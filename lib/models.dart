// 数据模型（v2：多剧 + 敬语 + 罗马音 + 40音教学）

class WordItem {
  final String w;
  final String pos;
  final String zh;
  final String note;
  final String roman;
  WordItem({required this.w, required this.pos, required this.zh, required this.note, required this.roman});

  factory WordItem.fromJson(Map<String, dynamic> j) => WordItem(
        w: (j['w'] ?? '').toString(),
        pos: (j['pos'] ?? '').toString(),
        zh: (j['zh'] ?? '').toString(),
        note: (j['note'] ?? '').toString(),
        roman: (j['roman'] ?? '').toString(),
      );
}

class GrammarItem {
  final String name;
  final String key;
  final String level;
  final String use;
  final String note;
  final String roman;
  GrammarItem({
    required this.name,
    required this.key,
    required this.level,
    required this.use,
    required this.note,
    required this.roman,
  });

  factory GrammarItem.fromJson(Map<String, dynamic> j) => GrammarItem(
        name: (j['name'] ?? '').toString(),
        key: (j['key'] ?? j['name'] ?? '').toString(),
        level: (j['level'] ?? '').toString(),
        use: (j['use'] ?? '').toString(),
        note: (j['note'] ?? '').toString(),
        roman: (j['roman'] ?? '').toString(),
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

class Politeness {
  final String level;   // 半语 / 해요体 / 합니다体 / 하십시오体 / 混合
  final bool isPolite;
  final String why;
  Politeness({required this.level, required this.isPolite, required this.why});

  factory Politeness.fromJson(Map<String, dynamic>? j) {
    j ??= {};
    return Politeness(
      level: (j['level'] ?? '').toString(),
      isPolite: j['is_polite'] == true,
      why: (j['why'] ?? '').toString(),
    );
  }

  String get shortLabel {
    if (level.isEmpty) return '';
    if (level.contains('半语')) return '非敬语 · 半语';
    if (level.contains('해요')) return '敬语 · 해요体';
    if (level.contains('합니다')) return '敬语 · 합니다体';
    if (level.contains('하십시오')) return '敬语 · 하십시오体';
    return '敬语 · $level';
  }
}

class Sentence {
  final String id;
  final String drama;
  final String dramaZh;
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
  final Politeness politeness;

  Sentence({
    required this.id,
    required this.drama,
    required this.dramaZh,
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
    required this.politeness,
  });

  factory Sentence.fromJson(Map<String, dynamic> j) => Sentence(
        id: (j['id'] ?? '').toString(),
        drama: (j['drama'] ?? '').toString(),
        dramaZh: (j['drama_zh'] ?? '').toString(),
        ep: (j['ep'] ?? '').toString(),
        tc: (j['tc'] ?? '').toString(),
        ko: (j['ko'] ?? '').toString(),
        roman: (j['roman'] ?? '').toString(),
        zh: (j['zh'] ?? '').toString(),
        words: ((j['words'] ?? []) as List)
            .map((e) => WordItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        grammar: ((j['grammar'] ?? []) as List)
            .map((e) => GrammarItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        sound: ((j['sound'] ?? []) as List)
            .map((e) => SoundItem.fromJson(e as Map<String, dynamic>))
            .toList(),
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
        politeness: Politeness.fromJson(j['politeness'] as Map<String, dynamic>?),
      );
}

class Drama {
  final String slug;
  final String zh;
  final String en;
  final List<Sentence> sentences;
  Drama({required this.slug, required this.zh, required this.en, required this.sentences});

  factory Drama.fromJson(Map<String, dynamic> j) => Drama(
        slug: (j['slug'] ?? '').toString(),
        zh: (j['zh'] ?? '').toString(),
        en: (j['en'] ?? '').toString(),
        sentences: ((j['sentences'] ?? []) as List)
            .map((e) => Sentence.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class JamoExample {
  final String word;
  final String zh;
  final String roman;
  JamoExample({required this.word, required this.zh, required this.roman});

  factory JamoExample.fromJson(Map<String, dynamic> j) => JamoExample(
        word: (j['word'] ?? '').toString(),
        zh: (j['zh'] ?? '').toString(),
        roman: (j['roman'] ?? '').toString(),
      );
}

class JamoTeach {
  final String ch;
  final String name;
  final String roman;
  final String mouth;
  final String tip;
  final List<JamoExample> examples;
  JamoTeach({
    required this.ch,
    required this.name,
    required this.roman,
    required this.mouth,
    required this.tip,
    required this.examples,
  });

  factory JamoTeach.fromJson(Map<String, dynamic> j) => JamoTeach(
        ch: (j['ch'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        roman: (j['roman'] ?? '').toString(),
        mouth: (j['mouth'] ?? '').toString(),
        tip: (j['tip'] ?? '').toString(),
        examples: ((j['examples'] ?? []) as List)
            .map((e) => JamoExample.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class Content {
  final List<Drama> dramas;
  final List<JamoTeach> jamo;
  final Map<String, String> wordAudio;
  final Map<String, String> grammarAudio;

  Content({
    required this.dramas,
    required this.jamo,
    required this.wordAudio,
    required this.grammarAudio,
  });

  factory Content.fromJson(Map<String, dynamic> j) => Content(
        dramas: ((j['dramas'] ?? []) as List)
            .map((e) => Drama.fromJson(e as Map<String, dynamic>))
            .toList(),
        jamo: ((j['jamo'] ?? []) as List)
            .map((e) => JamoTeach.fromJson(e as Map<String, dynamic>))
            .toList(),
        wordAudio: ((j['word_audio'] ?? {}) as Map).map((k, v) => MapEntry(k.toString(), v.toString())),
        grammarAudio: ((j['grammar_audio'] ?? {}) as Map).map((k, v) => MapEntry(k.toString(), v.toString())),
      );
}
