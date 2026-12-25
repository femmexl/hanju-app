// 韩语 40 音（19 辅音 + 21 元音）与音节分解

class Jamo {
  final String ch;
  final String name;   // 字母名 / 读音
  final String roman;  // 罗马音
  final String note;   // 发音要点
  final bool consonant;
  const Jamo(this.ch, this.name, this.roman, this.note, this.consonant);
}

const List<Jamo> kConsonants = [
  Jamo('ㄱ', '기역', 'g/k', '舌根抵软腭。词首发 k，词中发 g，收音发 k', true),
  Jamo('ㄲ', '쌍기역', 'kk', '紧音，喉部绷紧，短促用力，不送气', true),
  Jamo('ㄴ', '니은', 'n', '舌尖抵上齿龈，鼻音', true),
  Jamo('ㄷ', '디귿', 'd/t', '词首发 t，词中发 d，收音发 t', true),
  Jamo('ㄸ', '쌍디귿', 'tt', '紧音，短促用力，不送气', true),
  Jamo('ㄹ', '리을', 'r/l', '元音前近 r，收音和辅音前近 l，舌尖轻弹', true),
  Jamo('ㅁ', '미음', 'm', '双唇闭合的鼻音', true),
  Jamo('ㅂ', '비읍', 'b/p', '词首发 p，词中发 b，收音发 p', true),
  Jamo('ㅃ', '쌍비읍', 'pp', '紧音，双唇绷紧，短促不送气', true),
  Jamo('ㅅ', '시옷', 's', '舌尖近上齿，送气摩擦；在 i 前变 [ɕ]', true),
  Jamo('ㅆ', '쌍시옷', 'ss', '紧音，用力摩擦，如“丝”的重音', true),
  Jamo('ㅇ', '이응', 'ng', '词首不发音（只占位），收音发 ng', true),
  Jamo('ㅈ', '지읒', 'j', '词中近 j，词首偏 ch（不送气）', true),
  Jamo('ㅉ', '쌍지읒', 'jj', '紧音，短促用力', true),
  Jamo('ㅊ', '치읓', 'ch', '送气音，舌尖破擦，用力吐气', true),
  Jamo('ㅋ', '키읔', 'k', '送气音，舌根音用力吐气', true),
  Jamo('ㅌ', '티읕', 't', '送气音，舌尖音用力吐气', true),
  Jamo('ㅍ', '피읖', 'p', '送气音，双唇音用力吐气', true),
  Jamo('ㅎ', '히읗', 'h', '喉音，轻送气；在收音位常弱化或脱落', true),
];

const List<Jamo> kVowels = [
  Jamo('ㅏ', '아', 'a', '张口，舌平放，类似“啊”', false),
  Jamo('ㅐ', '애', 'ae', '口型比 ㅏ 小，类似“爱”的 e', false),
  Jamo('ㅑ', '야', 'ya', 'ㅏ 前加 y 音', false),
  Jamo('ㅒ', '얘', 'yae', 'ㅐ 前加 y 音', false),
  Jamo('ㅓ', '어', 'eo', '口半开，舌后缩，类似“哦”的开口音', false),
  Jamo('ㅔ', '에', 'e', '口型比 ㅐ 窄，现代口语常与 ㅐ 同音', false),
  Jamo('ㅕ', '여', 'yeo', 'ㅓ 前加 y 音', false),
  Jamo('ㅖ', '예', 'ye', 'ㅔ 前加 y 音', false),
  Jamo('ㅗ', '오', 'o', '双唇收圆，舌后缩', false),
  Jamo('ㅘ', '와', 'wa', 'ㅗ + ㅏ 复合', false),
  Jamo('ㅙ', '왜', 'wae', 'ㅗ + ㅐ 复合', false),
  Jamo('ㅚ', '외', 'oe', 'ㅗ + ㅣ，现代口语多读 we', false),
  Jamo('ㅛ', '요', 'yo', 'ㅗ 前加 y 音', false),
  Jamo('ㅜ', '우', 'u', '双唇收圆前突，类似“乌”', false),
  Jamo('ㅝ', '워', 'wo', 'ㅜ + ㅓ 复合', false),
  Jamo('ㅞ', '웨', 'we', 'ㅜ + ㅔ 复合', false),
  Jamo('ㅟ', '위', 'wi', 'ㅜ + ㅣ 复合', false),
  Jamo('ㅠ', '유', 'yu', 'ㅜ 前加 y 音', false),
  Jamo('ㅡ', '으', 'eu', '口扁平，舌居中，类似“呃”', false),
  Jamo('ㅢ', '의', 'ui', 'ㅡ + ㅣ 复合', false),
  Jamo('ㅣ', '이', 'i', '嘴角展开，类似“衣”', false),
];

const List<String> kChosung = ['ㄱ', 'ㄲ', 'ㄴ', 'ㄷ', 'ㄸ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅃ', 'ㅅ', 'ㅆ', 'ㅇ', 'ㅈ', 'ㅉ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ'];
const List<String> kJungsung = ['ㅏ', 'ㅐ', 'ㅑ', 'ㅒ', 'ㅓ', 'ㅔ', 'ㅕ', 'ㅖ', 'ㅗ', 'ㅘ', 'ㅙ', 'ㅚ', 'ㅛ', 'ㅜ', 'ㅝ', 'ㅞ', 'ㅟ', 'ㅠ', 'ㅡ', 'ㅢ', 'ㅣ'];
const List<String> kJongsung = ['', 'ㄱ', 'ㄲ', 'ㄳ', 'ㄴ', 'ㄵ', 'ㄶ', 'ㄷ', 'ㄹ', 'ㄺ', 'ㄻ', 'ㄼ', 'ㄽ', 'ㄾ', 'ㄿ', 'ㅀ', 'ㅁ', 'ㅂ', 'ㅄ', 'ㅅ', 'ㅆ', 'ㅇ', 'ㅈ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ'];

/// 从韩文句子中提取出现过的 40 音（去重，按辅音→元音顺序）
List<String> jamoOf(String text) {
  final found = <String>{};
  for (final r in text.runes) {
    if (r < 0xAC00 || r > 0xD7A3) continue;
    final code = r - 0xAC00;
    found.add(kChosung[code ~/ 588]);
    found.add(kJungsung[(code % 588) ~/ 28]);
  }
  final ordered = <String>[];
  for (final c in kChosung) {
    if (found.contains(c)) ordered.add(c);
  }
  for (final v in kJungsung) {
    if (found.contains(v)) ordered.add(v);
  }
  return ordered;
}

Jamo? jamoInfo(String ch) {
  for (final j in kConsonants) {
    if (j.ch == ch) return j;
  }
  for (final j in kVowels) {
    if (j.ch == ch) return j;
  }
  return null;
}
