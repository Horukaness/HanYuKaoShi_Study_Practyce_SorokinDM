import 'dart:math';

import 'diagnostic_question.dart';

const diagnosticQuestions = [
  DiagnosticQuestion(
    id: 'diagnostic-1-vocabulary-1',
    level: 1,
    skill: DiagnosticSkill.vocabulary,
    prompt: 'Что означает 学校?',
    options: ['больница', 'школа', 'магазин'],
    correctIndex: 1,
    explanation: '学校 (xuéxiào) — «школа». Больница — 医院 (yīyuàn), магазин — 商店 (shāngdiàn).',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-1-vocabulary-2',
    level: 1,
    skill: DiagnosticSkill.vocabulary,
    prompt: 'Выберите местоимение «я».',
    options: ['我', '你', '他'],
    correctIndex: 0,
    explanation: '我 (wǒ) — «я», 你 (nǐ) — «ты», 他 (tā) — «он».',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-1-grammar-1',
    level: 1,
    skill: DiagnosticSkill.grammar,
    prompt: 'Дополните: «Я студент».\n我___学生。',
    options: ['在', '有', '是'],
    correctIndex: 2,
    explanation: '是 (shì) связывает подлежащее с существительным: 我是学生 (Wǒ shì xuésheng).',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-1-grammar-2',
    level: 1,
    skill: DiagnosticSkill.grammar,
    prompt: 'Дополните: «Я не пью чай».\n我___喝茶。',
    options: ['吗', '不', '的'],
    correctIndex: 1,
    explanation:
        '不 (bù) ставят перед глаголом для отрицания: 我不喝茶 (Wǒ bù hē chá).',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-1-listening-1',
    level: 1,
    skill: DiagnosticSkill.listening,
    prompt: 'Прослушайте приветствие и выберите перевод.',
    audioAsset: 'audio/nihao.ogg',
    options: ['здравствуйте', 'до свидания', 'спасибо'],
    correctIndex: 0,
    explanation: '你好 (nǐ hǎo) — «здравствуй / здравствуйте».',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-1-listening-2',
    level: 1,
    skill: DiagnosticSkill.listening,
    prompt: 'Прослушайте слово и выберите перевод.',
    audioAsset: 'audio/xiexie.ogg',
    options: ['пожалуйста', 'до свидания', 'спасибо'],
    correctIndex: 2,
    explanation: '谢谢 (xièxie) — «спасибо».',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-2-vocabulary-1',
    level: 2,
    skill: DiagnosticSkill.vocabulary,
    prompt: 'Что означает 便宜?',
    options: ['дорогой', 'дешёвый', 'далёкий'],
    correctIndex: 1,
    explanation: '便宜 (piányi) — «дешёвый». 贵 (guì) — «дорогой».',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-2-vocabulary-2',
    level: 2,
    skill: DiagnosticSkill.vocabulary,
    prompt: 'Выберите перевод 起床.',
    options: ['вставать с кровати', 'бежать', 'опаздывать'],
    correctIndex: 0,
    explanation: '起床 (qǐchuáng) — «вставать с кровати».',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-2-grammar-1',
    level: 2,
    skill: DiagnosticSkill.grammar,
    prompt: 'Дополните: «Сегодня холоднее, чем вчера».\n今天___昨天冷。',
    options: ['把', '被', '比'],
    correctIndex: 2,
    explanation: '比 (bǐ) вводит сравнение: 今天比昨天冷 (Jīntiān bǐ zuótiān lěng).',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-2-grammar-2',
    level: 2,
    skill: DiagnosticSkill.grammar,
    prompt: 'Укажите опыт: «Я бывал в Пекине».\n我去___北京。',
    options: ['着', '过', '得'],
    correctIndex: 1,
    explanation:
        '过 (guo) после глагола указывает на опыт: 我去过北京 (Wǒ qù guo Běijīng).',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-2-listening-1',
    level: 2,
    skill: DiagnosticSkill.listening,
    prompt: 'Прослушайте союз и выберите перевод.',
    audioAsset: 'audio/danshi.ogg',
    options: ['но', 'поэтому', 'потому что'],
    correctIndex: 0,
    explanation: '但是 (dànshì) — «но, однако».',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-2-listening-2',
    level: 2,
    skill: DiagnosticSkill.listening,
    prompt: 'Прослушайте слово и выберите перевод.',
    audioAsset: 'audio/feichang.ogg',
    options: ['иногда', 'снова', 'очень'],
    correctIndex: 2,
    explanation: '非常 (fēicháng) — «очень, чрезвычайно».',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-3-vocabulary-1',
    level: 3,
    skill: DiagnosticSkill.vocabulary,
    prompt: 'Что означает 决定?',
    options: ['объяснять', 'принимать решение', 'вспоминать'],
    correctIndex: 1,
    explanation: '决定 (juédìng) — «решать, принимать решение».',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-3-vocabulary-2',
    level: 3,
    skill: DiagnosticSkill.vocabulary,
    prompt: 'Выберите перевод 练习.',
    options: ['упражняться', 'путешествовать', 'отдыхать'],
    correctIndex: 0,
    explanation: '练习 (liànxí) — «упражняться, тренироваться; упражнение».',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-3-grammar-1',
    level: 3,
    skill: DiagnosticSkill.grammar,
    prompt: 'Дополните: «Я наконец понял на слух».\n我终于听___了。',
    options: ['再', '比', '懂'],
    correctIndex: 2,
    explanation: '听懂 (tīng dǒng) означает «понять услышанное». 懂 указывает на результат действия 听.',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-3-grammar-2',
    level: 3,
    skill: DiagnosticSkill.grammar,
    prompt:
        'Выберите правильную просьбу: «Пожалуйста, положите книгу на стол».',
    options: ['请书把放在桌子上。', '请把书放在桌子上。', '请在桌子上把放书。'],
    correctIndex: 1,
    explanation: 'Объект 书 ставят после 把: 请把书放在桌子上 (Qǐng bǎ shū fàng zài zhuōzi shàng).',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-3-listening-1',
    level: 3,
    skill: DiagnosticSkill.listening,
    prompt: 'Прослушайте слово и выберите перевод.',
    audioAsset: 'audio/zhongyao.ogg',
    options: ['важный', 'удобный', 'старый'],
    correctIndex: 0,
    explanation: '重要 (zhòngyào) — «важный».',
  ),
  DiagnosticQuestion(
    id: 'diagnostic-3-listening-2',
    level: 3,
    skill: DiagnosticSkill.listening,
    prompt: 'Прослушайте слово и выберите перевод.',
    audioAsset: 'audio/faxian.ogg',
    options: ['заканчивать', 'выбирать', 'обнаруживать'],
    correctIndex: 2,
    explanation: '发现 (fāxiàn) — «обнаруживать, замечать».',
  ),
];

List<DiagnosticQuestion> createDiagnosticPaper({Random? random}) {
  final generator = random ?? Random.secure();
  return List.unmodifiable(
    diagnosticQuestions.map((question) {
      final order = List.generate(question.options.length, (index) => index)
        ..shuffle(generator);
      return DiagnosticQuestion(
        id: question.id,
        level: question.level,
        skill: question.skill,
        prompt: question.prompt,
        options: List.unmodifiable(
          order.map((index) => question.options[index]),
        ),
        correctIndex: order.indexOf(question.correctIndex),
        explanation: question.explanation,
        audioAsset: question.audioAsset,
      );
    }),
  );
}
