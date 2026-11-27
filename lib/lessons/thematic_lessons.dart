import 'fill_blank_exercise.dart';
import 'lesson.dart';
import 'matching_exercise.dart';
import 'sentence_order_exercise.dart';

const thematicLessons = [
  Lesson(
    id: 'lesson-introductions-001',
    contentVersion: 'thematic-lessons-v1',
    hskLevel: 1,
    topic: 'Знакомство',
    title: 'Как представиться',
    theory: [
      '你叫什么名字？(Nǐ jiào shénme míngzi?) — «Как тебя зовут?» Чтобы ответить, поставьте имя после 我叫: 我叫小明。— «Меня зовут Сяомин».',
      '你是哪国人？(Nǐ shì nǎ guó rén?) — «Из какой ты страны?» Например: 我是中国人。(Wǒ shì Zhōngguó rén.) — «Я китаец / китаянка».',
    ],
    wordIds: [],
    exercise: FillBlankExercise(
      id: 'task-introductions-name-001',
      prompt: 'Скажите: «Меня зовут Сяомин».',
      sentence: '我___小明。',
      options: ['喝', '叫', '看'],
      correctAnswer: '叫',
      explanation: '叫 (jiào) употребляется, когда называют имя: 我叫小明。',
    ),
    matchingExercise: MatchingExercise(
      id: 'task-introductions-dialogue-001',
      questions: [
        MatchingQuestion(
          text: '你叫什么名字？',
          correctAnswer: '我叫小明。',
          explanation: '什么名字 — «какое имя». Ответ называет имя человека.',
        ),
        MatchingQuestion(
          text: '你是哪国人？',
          correctAnswer: '我是中国人。',
          explanation: '哪国人 спрашивает о стране, из которой человек родом.',
        ),
        MatchingQuestion(
          text: '你多大了？',
          correctAnswer: '我十八岁。',
          explanation: '多大 спрашивает о возрасте. 十八岁 — «восемнадцать лет».',
        ),
      ],
      answerOptions: ['我是中国人。', '我十八岁。', '我叫小明。'],
    ),
  ),
  Lesson(
    id: 'lesson-food-001',
    contentVersion: 'thematic-lessons-v1',
    hskLevel: 2,
    topic: 'Еда и напитки',
    title: 'Заказываем в кафе',
    theory: [
      '你想喝什么？(Nǐ xiǎng hē shénme?) — «Что ты хочешь выпить?» 我想喝茶。(Wǒ xiǎng hē chá.) — «Я хочу выпить чаю». 喝 означает «пить», 吃 — «есть».',
      'Вежливая просьба: 请给我一杯茶。(Qǐng gěi wǒ yì bēi chá.) — «Дайте мне, пожалуйста, чашку чая». 杯 — счётное слово для чашек и стаканов.',
    ],
    wordIds: [],
    exercise: FillBlankExercise(
      id: 'task-food-drink-001',
      prompt: 'Выберите глагол для заказа чая.',
      sentence: '我想___茶。',
      options: ['喝', '吃', '写'],
      correctAnswer: '喝',
      explanation: '喝 (hē) — «пить». С чаем употребляется 喝茶.',
    ),
    matchingExercise: MatchingExercise(
      id: 'task-food-dialogue-001',
      questions: [
        MatchingQuestion(
          text: '你想喝什么？',
          correctAnswer: '我想喝茶。',
          explanation: '喝 означает «пить». Чай относится к напиткам.',
        ),
        MatchingQuestion(
          text: '你想吃什么？',
          correctAnswer: '我想吃米饭。',
          explanation: '吃 означает «есть». 米饭 — «варёный рис».',
        ),
        MatchingQuestion(
          text: '你要几杯茶？',
          correctAnswer: '我要一杯茶。',
          explanation: '几杯 спрашивает о количестве чашек. 一杯 — «одна чашка».',
        ),
      ],
      answerOptions: ['我要一杯茶。', '我想吃米饭。', '我想喝茶。'],
    ),
  ),
  Lesson(
    id: 'lesson-study-001',
    contentVersion: 'thematic-lessons-v1',
    hskLevel: 3,
    topic: 'Учёба',
    title: 'Планы и результат',
    theory: [
      '我打算明天去图书馆。(Wǒ dǎsuàn míngtiān qù túshūguǎn.) — «Я планирую завтра пойти в библиотеку». 打算 обозначает намерение; 明天 — «завтра».',
      '我终于写完作业了。(Wǒ zhōngyú xiě wán zuòyè le.) — «Я наконец дописал домашнюю работу». 完 после 写 указывает на завершение действия. 终于 подчёркивает долгожданный результат.',
    ],
    wordIds: ['hsk2-word-0003'],
    exercise: FillBlankExercise(
      id: 'task-study-plan-001',
      prompt: 'Скажите, что планируете завтра пойти в библиотеку.',
      sentence: '我___明天去图书馆。',
      options: ['已经', '打算', '正在'],
      correctAnswer: '打算',
      explanation: '打算 (dǎsuàn) выражает план. 已经 означает «уже», 正在 — действие в процессе.',
    ),
    sentenceOrderExercise: SentenceOrderExercise(
      id: 'task-study-result-001',
      prompt: 'Составьте: «Я наконец дописал домашнюю работу». Начните с 我.',
      options: ['作业', '终于', '我', '了', '写完'],
      correctOrder: ['我', '终于', '写完', '作业', '了'],
      explanation: '终于 стоит перед 写完. 写完作业 означает «закончить писать домашнюю работу».',
    ),
  ),
];
