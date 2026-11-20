import 'word.dart';

const localWords = [
  Word(
    id: 'hsk2-word-0001',
    hanzi: '谢谢',
    pinyin: 'xièxie',
    translation: 'спасибо',
    hskLevel: 1,
    categories: {WordCategory.verb},
    examples: [
      ExampleSentence(
        hanzi: '谢谢你！',
        pinyin: 'Xièxie nǐ!',
        translation: 'Спасибо тебе!',
      ),
      ExampleSentence(
        hanzi: '谢谢你的帮助。',
        pinyin: 'Xièxie nǐ de bāngzhù.',
        translation: 'Спасибо за помощь.',
      ),
    ],
  ),
  Word(
    id: 'hsk2-word-0002',
    hanzi: '但是',
    pinyin: 'dànshì',
    translation: 'но, однако',
    hskLevel: 2,
    categories: {WordCategory.conjunction},
    examples: [
      ExampleSentence(
        hanzi: '我想去，但是今天没时间。',
        pinyin: 'Wǒ xiǎng qù, dànshì jīntiān méi shíjiān.',
        translation: 'Я хочу пойти, но сегодня у меня нет времени.',
      ),
      ExampleSentence(
        hanzi: '这本书很贵，但是很好看。',
        pinyin: 'Zhè běn shū hěn guì, dànshì hěn hǎokàn.',
        translation: 'Эта книга дорогая, но очень интересная.',
      ),
    ],
  ),
  Word(
    id: 'hsk2-word-0003',
    hanzi: '终于',
    pinyin: 'zhōngyú',
    translation: 'наконец, в конце концов',
    hskLevel: 3,
    categories: {WordCategory.adverb},
    examples: [
      ExampleSentence(
        hanzi: '我终于找到我的手机了。',
        pinyin: 'Wǒ zhōngyú zhǎodào wǒ de shǒujī le.',
        translation: 'Я наконец нашёл свой телефон.',
      ),
      ExampleSentence(
        hanzi: '雨终于停了。',
        pinyin: 'Yǔ zhōngyú tíng le.',
        translation: 'Дождь наконец прекратился.',
      ),
    ],
  ),
];
