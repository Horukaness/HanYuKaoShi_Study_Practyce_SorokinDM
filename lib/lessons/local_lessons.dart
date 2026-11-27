import 'fill_blank_exercise.dart';
import 'lesson.dart';
import 'matching_exercise.dart';
import 'pinyin_writing_exercise.dart';
import 'sentence_order_exercise.dart';
import 'thematic_lessons.dart';

const localLessons = [
  ...thematicLessons,
  Lesson(
    id: 'hsk2-lesson-0001',
    contentVersion: 'local-lessons-v1',
    hskLevel: 1,
    title: 'Как поблагодарить',
    theory: [
      '谢谢 (xièxie) означает «спасибо». Эту фразу можно сказать отдельно, например когда кто-то передал вам нужную вещь.',
      'После 谢谢 можно назвать человека: 谢谢你 — «спасибо тебе». Чтобы сказать, за что благодарите, назовите причину: 谢谢你的帮助 — «спасибо за помощь».',
    ],
    wordIds: ['hsk2-word-0001'],
    exercise: FillBlankExercise(
      id: 'hsk2-task-0001',
      prompt: 'Выберите слово, чтобы поблагодарить за помощь.',
      sentence: '___你的帮助。',
      options: ['学习', '谢谢', '睡觉'],
      correctAnswer: '谢谢',
      explanation: '谢谢 означает «спасибо», а 你的帮助 — «твоя помощь».',
    ),
    matchingExercise: MatchingExercise(
      id: 'hsk2-task-0004',
      questions: [
        MatchingQuestion(
          text: '你想喝什么？',
          correctAnswer: '我想喝水，谢谢。',
          explanation: '什么 спрашивает, что именно человек хочет выпить.',
        ),
        MatchingQuestion(
          text: '这是谁的书？',
          correctAnswer: '是我的，谢谢。',
          explanation: '谁的 означает «чей». Ответ 是我的 означает «моя».',
        ),
        MatchingQuestion(
          text: '你叫什么名字？',
          correctAnswer: '我叫小明。',
          explanation:
              'Вопрос касается имени. 我叫小明 означает «меня зовут Сяомин».',
        ),
      ],
      answerOptions: ['我叫小明。', '是我的，谢谢。', '我想喝水，谢谢。'],
    ),
  ),
  Lesson(
    id: 'hsk2-lesson-0002',
    contentVersion: 'local-lessons-v1',
    hskLevel: 2,
    title: 'Противопоставление с 但是',
    theory: [
      '但是 (dànshì) означает «но» или «однако». Союз ставят перед второй частью предложения, когда она противопоставлена первой.',
      'В предложении 我想去，但是今天没时间 сначала выражено желание пойти, а после 但是 названа причина, которая этому мешает: сегодня нет времени.',
    ],
    wordIds: ['hsk2-word-0002'],
    exercise: FillBlankExercise(
      id: 'hsk2-task-0002',
      prompt: 'Выберите союз, который противопоставляет две части предложения.',
      sentence: '我想去，___今天没时间。',
      options: ['因为', '所以', '但是'],
      correctAnswer: '但是',
      explanation: '但是 связывает две части предложения: говорящий хочет пойти, но у него нет времени.',
    ),
  ),
  Lesson(
    id: 'hsk2-lesson-0003',
    contentVersion: 'local-lessons-v1',
    hskLevel: 3,
    title: 'Долгожданный результат с 终于',
    theory: [
      '终于 (zhōngyú) означает «наконец». Это наречие подчёркивает, что результат наступил после ожидания или усилий.',
      'В предложении 雨终于停了 слово 终于 стоит перед глаголом 停. Фраза означает «дождь наконец прекратился». Частица 了 здесь отмечает изменение ситуации.',
    ],
    wordIds: ['hsk2-word-0003'],
    exercise: FillBlankExercise(
      id: 'hsk2-task-0003',
      prompt: 'Как показать, что телефон нашёлся после долгих поисков?',
      sentence: '我找了很久，___找到我的手机了。',
      options: ['终于', '经常', '马上'],
      correctAnswer: '终于',
      explanation:
          '终于 означает «наконец» и подчёркивает долгожданный результат.',
    ),
    sentenceOrderExercise: SentenceOrderExercise(
      id: 'hsk2-task-0005',
      prompt: 'Составьте предложение «Дождь наконец прекратился». Начните с подлежащего.',
      options: ['终于', '了', '雨', '停'],
      correctOrder: ['雨', '终于', '停', '了'],
      explanation: '雨 — подлежащее, 终于 ставится перед глаголом 停, а 了 отмечает изменение ситуации.',
    ),
    pinyinWritingExercise: PinyinWritingExercise(
      id: 'hsk2-task-0006',
      sentence: '雨终于___了。',
      pinyin: 'tíng',
      correctAnswer: '停',
      explanation: '停 (tíng) означает «остановиться» или «прекратиться». Здесь речь о дожде.',
    ),
  ),
];
