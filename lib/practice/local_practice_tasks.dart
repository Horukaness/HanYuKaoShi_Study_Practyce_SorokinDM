import '../lessons/exercise_type.dart';
import 'practice_task.dart';

const listeningTasks = [
  PracticeTask(
    id: 'listening-thanks-001',
    hskLevel: 1,
    title: 'Аудирование HSK 1',
    type: ExerciseType.listening,
    prompt: 'Прослушайте запись и выберите перевод слова.',
    audioAsset: 'audio/xiexie.ogg',
    options: ['до свидания', 'спасибо', 'пожалуйста'],
    correctAnswer: 'спасибо',
    explanation: '谢谢 (xièxie) — «спасибо». Второй слог обычно произносится нейтральным тоном.',
  ),
  PracticeTask(
    id: 'listening-but-001',
    hskLevel: 2,
    title: 'Аудирование HSK 2',
    type: ExerciseType.listening,
    prompt: 'Прослушайте запись и выберите перевод союза.',
    audioAsset: 'audio/danshi.ogg',
    options: ['потому что', 'поэтому', 'но'],
    correctAnswer: 'но',
    explanation: '但是 (dànshì) — «но, однако». Союз связывает противопоставленные части предложения.',
  ),
];

const dialogueTasks = [
  PracticeTask(
    id: 'dialogue-introduction-001',
    hskLevel: 1,
    title: 'Знакомство',
    type: ExerciseType.dialogue,
    prompt: '小明：你好！你叫什么名字？\nВы：___',
    options: ['我叫安娜。', '我十八岁。', '我喜欢喝茶。'],
    correctAnswer: '我叫安娜。',
    translation: 'Сяомин: «Привет! Как тебя зовут?»\nОтвет: «Меня зовут Анна».',
    explanation: '叫什么名字 спрашивает об имени. Возраст и любимый напиток не отвечают на этот вопрос.',
  ),
  PracticeTask(
    id: 'dialogue-cafe-001',
    hskLevel: 2,
    title: 'В кафе',
    type: ExerciseType.dialogue,
    prompt: 'Официант: 你想喝什么？\nВы: 我想喝茶。\nОфициант: 你要几杯？\nВы: ___',
    options: ['茶很好喝。', '我要一杯，谢谢。', '我在学校学习。'],
    correctAnswer: '我要一杯，谢谢。',
    translation: 'Официант: «Что вы хотите выпить?»\nВы: «Я хочу чаю».\nОфициант: «Сколько чашек?»\nОтвет: «Одну чашку, спасибо».',
    explanation: '几杯 спрашивает о количестве чашек. 一杯 — «одна чашка».',
  ),
  PracticeTask(
    id: 'dialogue-shop-001',
    hskLevel: 3,
    title: 'В магазине',
    type: ExerciseType.dialogue,
    prompt: 'Продавец: 你觉得这件衣服怎么样？\nВы: 颜色很好，但是太贵了。\nПродавец: 那你想看看便宜一点儿的吗？\nВы: ___',
    options: ['好的，请拿给我看看。', '我昨天去了图书馆。', '今天的作业很多。'],
    correctAnswer: '好的，请拿给我看看。',
    translation: 'Продавец: «Как вам эта одежда?»\nВы: «Цвет хороший, но слишком дорого».\nПродавец: «Хотите посмотреть что-нибудь подешевле?»\nОтвет: «Хорошо, покажите, пожалуйста».',
    explanation: '便宜一点儿 — «немного дешевле». Ответ выражает согласие посмотреть другой вариант.',
  ),
];

PracticeTask? practiceTaskFor(String id) {
  for (final task in [...listeningTasks, ...dialogueTasks]) {
    if (task.id == id) return task;
  }
  return null;
}
