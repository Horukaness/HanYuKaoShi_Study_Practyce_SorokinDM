import 'dart:convert';

import 'exam_paper.dart';

final hsk3ExamPaper = ExamPaper.fromJson(
  jsonDecode(r'''{
  "id": "hsk3-full-local",
  "version": "hsk3-v1",
  "title": "HSK 3 · Вариант 1",
  "level": 3,
  "schema": 1,
  "scoring": "equal-section-v1",
  "seconds": 5100,
  "questions": [
    {
      "id": "hsk3-1",
      "section": "listening",
      "part": 1,
      "instruction": "Прослушайте диалог и выберите карточку A, B или C.",
      "prompt": "去火车站坐几路车？",
      "options": [
        {
          "text": "A"
        },
        {
          "text": "B"
        },
        {
          "text": "C"
        }
      ],
      "correctIndex": 2,
      "explanation": "男：去火车站坐几路车？女：坐三路车，在银行门口下车，再走五分钟就到了。\nПравильный ответ: 三路车.",
      "audio": "assets/exams/audio/e3db034c-a336-4d5a-b16f-ac1d330f19f2.mp3",
      "image": "assets/exams/images/hsk3_1.png"
    },
    {
      "id": "hsk3-2",
      "section": "listening",
      "part": 1,
      "instruction": "Прослушайте диалог и выберите карточку A, B или C.",
      "prompt": "在哪里下车？",
      "options": [
        {
          "text": "A"
        },
        {
          "text": "B"
        },
        {
          "text": "C"
        }
      ],
      "correctIndex": 1,
      "explanation": "男：去火车站坐几路车？女：坐三路车，在银行门口下车，再走五分钟就到了。\nПравильный ответ: 银行门口.",
      "audio": "assets/exams/audio/e3db034c-a336-4d5a-b16f-ac1d330f19f2.mp3",
      "image": "assets/exams/images/hsk3_2.png"
    },
    {
      "id": "hsk3-3",
      "section": "listening",
      "part": 1,
      "instruction": "Прослушайте диалог и выберите карточку A, B или C.",
      "prompt": "下车后还要做什么？",
      "options": [
        {
          "text": "A"
        },
        {
          "text": "B"
        },
        {
          "text": "C"
        }
      ],
      "correctIndex": 0,
      "explanation": "男：去火车站坐几路车？女：坐三路车，在银行门口下车，再走五分钟就到了。\nПравильный ответ: 走五分钟.",
      "audio": "assets/exams/audio/e3db034c-a336-4d5a-b16f-ac1d330f19f2.mp3",
      "image": "assets/exams/images/hsk3_3.png"
    },
    {
      "id": "hsk3-4",
      "section": "listening",
      "part": 1,
      "instruction": "Прослушайте диалог и выберите карточку A, B или C.",
      "prompt": "男的看完书了吗？",
      "options": [
        {
          "text": "A"
        },
        {
          "text": "B"
        },
        {
          "text": "C"
        }
      ],
      "correctIndex": 0,
      "explanation": "女：这本书你看完了吗？男：还没有。我每天晚上看半个小时，星期五以前可以还给你。\nПравильный ответ: 还没有.",
      "audio": "assets/exams/audio/0974d1ac-7d70-400d-b034-8b47d52c8aad.mp3",
      "image": "assets/exams/images/hsk3_4.png"
    },
    {
      "id": "hsk3-5",
      "section": "listening",
      "part": 1,
      "instruction": "Прослушайте диалог и выберите карточку A, B или C.",
      "prompt": "男的什么时候看书？",
      "options": [
        {
          "text": "A"
        },
        {
          "text": "B"
        },
        {
          "text": "C"
        }
      ],
      "correctIndex": 2,
      "explanation": "女：这本书你看完了吗？男：还没有。我每天晚上看半个小时，星期五以前可以还给你。\nПравильный ответ: 晚上.",
      "audio": "assets/exams/audio/0974d1ac-7d70-400d-b034-8b47d52c8aad.mp3",
      "image": "assets/exams/images/hsk3_5.png"
    },
    {
      "id": "hsk3-6",
      "section": "listening",
      "part": 1,
      "instruction": "Прослушайте диалог и выберите карточку A, B или C.",
      "prompt": "他什么时候还书？",
      "options": [
        {
          "text": "A"
        },
        {
          "text": "B"
        },
        {
          "text": "C"
        }
      ],
      "correctIndex": 2,
      "explanation": "女：这本书你看完了吗？男：还没有。我每天晚上看半个小时，星期五以前可以还给你。\nПравильный ответ: 星期五以前.",
      "audio": "assets/exams/audio/0974d1ac-7d70-400d-b034-8b47d52c8aad.mp3",
      "image": "assets/exams/images/hsk3_6.png"
    },
    {
      "id": "hsk3-7",
      "section": "listening",
      "part": 1,
      "instruction": "Прослушайте диалог и выберите карточку A, B или C.",
      "prompt": "他们原来想明天做什么？",
      "options": [
        {
          "text": "A"
        },
        {
          "text": "B"
        },
        {
          "text": "C"
        }
      ],
      "correctIndex": 1,
      "explanation": "男：明天去爬山怎么样？女：天气预报说明天下雨，我们还是星期天去吧。男：好，星期天我也有时间。\nПравильный ответ: 去爬山.",
      "audio": "assets/exams/audio/0fec1aca-d4a9-4fcf-b480-9e9086564d3e.mp3",
      "image": "assets/exams/images/hsk3_7.png"
    },
    {
      "id": "hsk3-8",
      "section": "listening",
      "part": 1,
      "instruction": "Прослушайте диалог и выберите карточку A, B или C.",
      "prompt": "明天天气怎么样？",
      "options": [
        {
          "text": "A"
        },
        {
          "text": "B"
        },
        {
          "text": "C"
        }
      ],
      "correctIndex": 0,
      "explanation": "男：明天去爬山怎么样？女：天气预报说明天下雨，我们还是星期天去吧。男：好，星期天我也有时间。\nПравильный ответ: 下雨.",
      "audio": "assets/exams/audio/0fec1aca-d4a9-4fcf-b480-9e9086564d3e.mp3",
      "image": "assets/exams/images/hsk3_8.png"
    },
    {
      "id": "hsk3-9",
      "section": "listening",
      "part": 1,
      "instruction": "Прослушайте диалог и выберите карточку A, B или C.",
      "prompt": "他们决定什么时候去？",
      "options": [
        {
          "text": "A"
        },
        {
          "text": "B"
        },
        {
          "text": "C"
        }
      ],
      "correctIndex": 2,
      "explanation": "男：明天去爬山怎么样？女：天气预报说明天下雨，我们还是星期天去吧。男：好，星期天我也有时间。\nПравильный ответ: 星期天.",
      "audio": "assets/exams/audio/0fec1aca-d4a9-4fcf-b480-9e9086564d3e.mp3",
      "image": "assets/exams/images/hsk3_9.png"
    },
    {
      "id": "hsk3-10",
      "section": "listening",
      "part": 1,
      "instruction": "Прослушайте диалог и выберите карточку A, B или C.",
      "prompt": "谁快过生日了？",
      "options": [
        {
          "text": "A"
        },
        {
          "text": "B"
        },
        {
          "text": "C"
        }
      ],
      "correctIndex": 0,
      "explanation": "女：妈妈的生日快到了，我想给她买件衣服。男：她不是喜欢音乐吗？送她一张音乐会的票吧。女：这个主意不错。\nПравильный ответ: 妈妈.",
      "audio": "assets/exams/audio/67abea50-82b3-40ca-8ff4-7be6d9e675dc.mp3",
      "image": "assets/exams/images/hsk3_10.png"
    },
    {
      "id": "hsk3-11",
      "section": "listening",
      "part": 2,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "女的原来想买什么？",
      "options": [
        {
          "text": "杯子"
        },
        {
          "text": "自行车"
        },
        {
          "text": "衣服"
        }
      ],
      "correctIndex": 2,
      "explanation": "女：妈妈的生日快到了，我想给她买件衣服。男：她不是喜欢音乐吗？送她一张音乐会的票吧。女：这个主意不错。\nПравильный ответ: 衣服.",
      "audio": "assets/exams/audio/67abea50-82b3-40ca-8ff4-7be6d9e675dc.mp3"
    },
    {
      "id": "hsk3-12",
      "section": "listening",
      "part": 2,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "男的建议送什么？",
      "options": [
        {
          "text": "一双鞋"
        },
        {
          "text": "一本词典"
        },
        {
          "text": "音乐会的票"
        }
      ],
      "correctIndex": 2,
      "explanation": "女：妈妈的生日快到了，我想给她买件衣服。男：她不是喜欢音乐吗？送她一张音乐会的票吧。女：这个主意不错。\nПравильный ответ: 音乐会的票.",
      "audio": "assets/exams/audio/67abea50-82b3-40ca-8ff4-7be6d9e675dc.mp3"
    },
    {
      "id": "hsk3-13",
      "section": "listening",
      "part": 2,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "他们可能在哪里？",
      "options": [
        {
          "text": "图书馆"
        },
        {
          "text": "机场"
        },
        {
          "text": "饭馆"
        }
      ],
      "correctIndex": 2,
      "explanation": "男：请问，你们这里有什么好吃的？女：面条和鱼都不错。男：我不吃鱼，来一碗面条和一杯茶吧。\nПравильный ответ: 饭馆.",
      "audio": "assets/exams/audio/60e05f1c-b0d6-4a99-818c-3f1b6ae056f5.mp3"
    },
    {
      "id": "hsk3-14",
      "section": "listening",
      "part": 2,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "男的点了什么？",
      "options": [
        {
          "text": "米饭"
        },
        {
          "text": "鱼"
        },
        {
          "text": "面条"
        }
      ],
      "correctIndex": 2,
      "explanation": "男：请问，你们这里有什么好吃的？女：面条和鱼都不错。男：我不吃鱼，来一碗面条和一杯茶吧。\nПравильный ответ: 面条.",
      "audio": "assets/exams/audio/60e05f1c-b0d6-4a99-818c-3f1b6ae056f5.mp3"
    },
    {
      "id": "hsk3-15",
      "section": "listening",
      "part": 2,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "男的想喝什么？",
      "options": [
        {
          "text": "茶"
        },
        {
          "text": "牛奶"
        },
        {
          "text": "咖啡"
        }
      ],
      "correctIndex": 0,
      "explanation": "男：请问，你们这里有什么好吃的？女：面条和鱼都不错。男：我不吃鱼，来一碗面条和一杯茶吧。\nПравильный ответ: 茶.",
      "audio": "assets/exams/audio/60e05f1c-b0d6-4a99-818c-3f1b6ae056f5.mp3"
    },
    {
      "id": "hsk3-16",
      "section": "listening",
      "part": 2,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "男的做完了什么作业？",
      "options": [
        {
          "text": "英语"
        },
        {
          "text": "数学"
        },
        {
          "text": "汉语"
        }
      ],
      "correctIndex": 1,
      "explanation": "女：你的作业做完了吗？男：数学做完了，汉语还没做。女：先把作业做完，再玩游戏吧。\nПравильный ответ: 数学.",
      "audio": "assets/exams/audio/79400c4b-2643-4761-9781-3dfae6995791.mp3"
    },
    {
      "id": "hsk3-17",
      "section": "listening",
      "part": 2,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "什么作业还没做？",
      "options": [
        {
          "text": "汉语"
        },
        {
          "text": "数学"
        },
        {
          "text": "都做完了"
        }
      ],
      "correctIndex": 0,
      "explanation": "女：你的作业做完了吗？男：数学做完了，汉语还没做。女：先把作业做完，再玩游戏吧。\nПравильный ответ: 汉语.",
      "audio": "assets/exams/audio/79400c4b-2643-4761-9781-3dfae6995791.mp3"
    },
    {
      "id": "hsk3-18",
      "section": "listening",
      "part": 2,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "女的建议先做什么？",
      "options": [
        {
          "text": "看电视"
        },
        {
          "text": "玩游戏"
        },
        {
          "text": "完成作业"
        }
      ],
      "correctIndex": 2,
      "explanation": "女：你的作业做完了吗？男：数学做完了，汉语还没做。女：先把作业做完，再玩游戏吧。\nПравильный ответ: 完成作业.",
      "audio": "assets/exams/audio/79400c4b-2643-4761-9781-3dfae6995791.mp3"
    },
    {
      "id": "hsk3-19",
      "section": "listening",
      "part": 2,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "男的哪里不舒服？",
      "options": [
        {
          "text": "牙疼"
        },
        {
          "text": "头疼"
        },
        {
          "text": "腿疼"
        }
      ],
      "correctIndex": 1,
      "explanation": "男：医生，我这两天头疼，也不想吃东西。女：你先休息几天，多喝水。如果还不舒服，就再来看看。\nПравильный ответ: 头疼.",
      "audio": "assets/exams/audio/76c2ece1-1a53-494b-88f8-58040dc979d1.mp3"
    },
    {
      "id": "hsk3-20",
      "section": "listening",
      "part": 2,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "医生建议多做什么？",
      "options": [
        {
          "text": "跑步"
        },
        {
          "text": "吃糖"
        },
        {
          "text": "喝水"
        }
      ],
      "correctIndex": 2,
      "explanation": "男：医生，我这两天头疼，也不想吃东西。女：你先休息几天，多喝水。如果还不舒服，就再来看看。\nПравильный ответ: 喝水.",
      "audio": "assets/exams/audio/76c2ece1-1a53-494b-88f8-58040dc979d1.mp3"
    },
    {
      "id": "hsk3-21",
      "section": "listening",
      "part": 3,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "如果还不舒服，应该怎么办？",
      "options": [
        {
          "text": "再来看医生"
        },
        {
          "text": "不再休息"
        },
        {
          "text": "马上去上班"
        }
      ],
      "correctIndex": 0,
      "explanation": "男：医生，我这两天头疼，也不想吃东西。女：你先休息几天，多喝水。如果还不舒服，就再来看看。\nПравильный ответ: 再来看医生.",
      "audio": "assets/exams/audio/76c2ece1-1a53-494b-88f8-58040dc979d1.mp3"
    },
    {
      "id": "hsk3-22",
      "section": "listening",
      "part": 3,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "女的在找什么？",
      "options": [
        {
          "text": "手机"
        },
        {
          "text": "眼镜"
        },
        {
          "text": "护照"
        }
      ],
      "correctIndex": 0,
      "explanation": "女：我的手机怎么不见了？男：你刚才不是把它放在桌子上了吗？女：桌子上没有。男：看看包里。女：找到了，谢谢！\nПравильный ответ: 手机.",
      "audio": "assets/exams/audio/789b962c-247a-4c64-81e2-8ef4134e7cb7.mp3"
    },
    {
      "id": "hsk3-23",
      "section": "listening",
      "part": 3,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "男的以为手机在哪里？",
      "options": [
        {
          "text": "床上"
        },
        {
          "text": "椅子下"
        },
        {
          "text": "桌子上"
        }
      ],
      "correctIndex": 2,
      "explanation": "女：我的手机怎么不见了？男：你刚才不是把它放在桌子上了吗？女：桌子上没有。男：看看包里。女：找到了，谢谢！\nПравильный ответ: 桌子上.",
      "audio": "assets/exams/audio/789b962c-247a-4c64-81e2-8ef4134e7cb7.mp3"
    },
    {
      "id": "hsk3-24",
      "section": "listening",
      "part": 3,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "最后在哪里找到了？",
      "options": [
        {
          "text": "教室里"
        },
        {
          "text": "包里"
        },
        {
          "text": "商店里"
        }
      ],
      "correctIndex": 1,
      "explanation": "女：我的手机怎么不见了？男：你刚才不是把它放在桌子上了吗？女：桌子上没有。男：看看包里。女：找到了，谢谢！\nПравильный ответ: 包里.",
      "audio": "assets/exams/audio/789b962c-247a-4c64-81e2-8ef4134e7cb7.mp3"
    },
    {
      "id": "hsk3-25",
      "section": "listening",
      "part": 3,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "女的以前每周游泳几次？",
      "options": [
        {
          "text": "三次"
        },
        {
          "text": "一次"
        },
        {
          "text": "五次"
        }
      ],
      "correctIndex": 0,
      "explanation": "男：你最近常去游泳吗？女：以前每周去三次，现在工作太忙，只能星期六去一次。男：运动以后注意休息。\nПравильный ответ: 三次.",
      "audio": "assets/exams/audio/fba006b6-d3b9-415c-9b56-aea59c52657e.mp3"
    },
    {
      "id": "hsk3-26",
      "section": "listening",
      "part": 3,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "现在为什么去得少了？",
      "options": [
        {
          "text": "不喜欢水"
        },
        {
          "text": "不会游泳"
        },
        {
          "text": "工作忙"
        }
      ],
      "correctIndex": 2,
      "explanation": "男：你最近常去游泳吗？女：以前每周去三次，现在工作太忙，只能星期六去一次。男：运动以后注意休息。\nПравильный ответ: 工作忙.",
      "audio": "assets/exams/audio/fba006b6-d3b9-415c-9b56-aea59c52657e.mp3"
    },
    {
      "id": "hsk3-27",
      "section": "listening",
      "part": 3,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "她现在什么时候去？",
      "options": [
        {
          "text": "星期三"
        },
        {
          "text": "星期六"
        },
        {
          "text": "每天早上"
        }
      ],
      "correctIndex": 1,
      "explanation": "男：你最近常去游泳吗？女：以前每周去三次，现在工作太忙，只能星期六去一次。男：运动以后注意休息。\nПравильный ответ: 星期六.",
      "audio": "assets/exams/audio/fba006b6-d3b9-415c-9b56-aea59c52657e.mp3"
    },
    {
      "id": "hsk3-28",
      "section": "listening",
      "part": 3,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "男的去过上海几次？",
      "options": [
        {
          "text": "三次"
        },
        {
          "text": "一次"
        },
        {
          "text": "两次"
        }
      ],
      "correctIndex": 2,
      "explanation": "女：你去过上海吗？男：去过两次，第一次是坐飞机去的，第二次坐的火车。女：下次我也想坐火车去。\nПравильный ответ: 两次.",
      "audio": "assets/exams/audio/19d829b0-24ac-4776-a37d-f2024f763777.mp3"
    },
    {
      "id": "hsk3-29",
      "section": "listening",
      "part": 3,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "第一次怎么去的？",
      "options": [
        {
          "text": "坐火车"
        },
        {
          "text": "坐飞机"
        },
        {
          "text": "坐汽车"
        }
      ],
      "correctIndex": 1,
      "explanation": "女：你去过上海吗？男：去过两次，第一次是坐飞机去的，第二次坐的火车。女：下次我也想坐火车去。\nПравильный ответ: 坐飞机.",
      "audio": "assets/exams/audio/19d829b0-24ac-4776-a37d-f2024f763777.mp3"
    },
    {
      "id": "hsk3-30",
      "section": "listening",
      "part": 3,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "女的下次想怎么去？",
      "options": [
        {
          "text": "骑自行车"
        },
        {
          "text": "走路"
        },
        {
          "text": "坐火车"
        }
      ],
      "correctIndex": 2,
      "explanation": "女：你去过上海吗？男：去过两次，第一次是坐飞机去的，第二次坐的火车。女：下次我也想坐火车去。\nПравильный ответ: 坐火车.",
      "audio": "assets/exams/audio/19d829b0-24ac-4776-a37d-f2024f763777.mp3"
    },
    {
      "id": "hsk3-31",
      "section": "listening",
      "part": 4,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "他们在谈什么变化？",
      "options": [
        {
          "text": "搬家后的上班路程"
        },
        {
          "text": "公司的午饭"
        },
        {
          "text": "周末的电影"
        }
      ],
      "correctIndex": 0,
      "explanation": "男：你搬家以后，上班方便吗？女：方便多了。以前要坐一个小时的车，现在走路十分钟就到公司了。\nПравильный ответ: 搬家后的上班路程.",
      "audio": "assets/exams/audio/9896be1f-daa9-475f-9652-dbc50d4b3e2c.mp3"
    },
    {
      "id": "hsk3-32",
      "section": "listening",
      "part": 4,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "女的以前上班要多久？",
      "options": [
        {
          "text": "十分钟"
        },
        {
          "text": "三小时"
        },
        {
          "text": "一个小时"
        }
      ],
      "correctIndex": 2,
      "explanation": "男：你搬家以后，上班方便吗？女：方便多了。以前要坐一个小时的车，现在走路十分钟就到公司了。\nПравильный ответ: 一个小时.",
      "audio": "assets/exams/audio/9896be1f-daa9-475f-9652-dbc50d4b3e2c.mp3"
    },
    {
      "id": "hsk3-33",
      "section": "listening",
      "part": 4,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "她现在怎么上班？",
      "options": [
        {
          "text": "走路"
        },
        {
          "text": "坐飞机"
        },
        {
          "text": "坐船"
        }
      ],
      "correctIndex": 0,
      "explanation": "男：你搬家以后，上班方便吗？女：方便多了。以前要坐一个小时的车，现在走路十分钟就到公司了。\nПравильный ответ: 走路.",
      "audio": "assets/exams/audio/9896be1f-daa9-475f-9652-dbc50d4b3e2c.mp3"
    },
    {
      "id": "hsk3-34",
      "section": "listening",
      "part": 4,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "一双鞋多少钱？",
      "options": [
        {
          "text": "五十块"
        },
        {
          "text": "二百块"
        },
        {
          "text": "三百块"
        }
      ],
      "correctIndex": 1,
      "explanation": "女：这双鞋多少钱？男：二百块。今天买两双可以便宜五十块。女：不用了，我只买这一双。\nПравильный ответ: 二百块.",
      "audio": "assets/exams/audio/aee3c409-f1b1-4311-88ba-72ff67f0b687.mp3"
    },
    {
      "id": "hsk3-35",
      "section": "listening",
      "part": 4,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "买两双有什么好处？",
      "options": [
        {
          "text": "免费送饭"
        },
        {
          "text": "送一件衣服"
        },
        {
          "text": "便宜五十块"
        }
      ],
      "correctIndex": 2,
      "explanation": "女：这双鞋多少钱？男：二百块。今天买两双可以便宜五十块。女：不用了，我只买这一双。\nПравильный ответ: 便宜五十块.",
      "audio": "assets/exams/audio/aee3c409-f1b1-4311-88ba-72ff67f0b687.mp3"
    },
    {
      "id": "hsk3-36",
      "section": "listening",
      "part": 4,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "女的最后买几双？",
      "options": [
        {
          "text": "两双"
        },
        {
          "text": "一双"
        },
        {
          "text": "三双"
        }
      ],
      "correctIndex": 1,
      "explanation": "女：这双鞋多少钱？男：二百块。今天买两双可以便宜五十块。女：不用了，我只买这一双。\nПравильный ответ: 一双.",
      "audio": "assets/exams/audio/aee3c409-f1b1-4311-88ba-72ff67f0b687.mp3"
    },
    {
      "id": "hsk3-37",
      "section": "listening",
      "part": 4,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "今天的课改成几点？",
      "options": [
        {
          "text": "十点"
        },
        {
          "text": "八点"
        },
        {
          "text": "九点"
        }
      ],
      "correctIndex": 2,
      "explanation": "男：今天的课几点开始？女：原来是八点，老师有事，改成九点了。男：那我先去图书馆借本书。\nПравильный ответ: 九点.",
      "audio": "assets/exams/audio/99fb6737-4afc-4278-b534-405a8fcc4161.mp3"
    },
    {
      "id": "hsk3-38",
      "section": "listening",
      "part": 4,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "为什么改时间？",
      "options": [
        {
          "text": "老师有事"
        },
        {
          "text": "学生都生病了"
        },
        {
          "text": "学校关门了"
        }
      ],
      "correctIndex": 0,
      "explanation": "男：今天的课几点开始？女：原来是八点，老师有事，改成九点了。男：那我先去图书馆借本书。\nПравильный ответ: 老师有事.",
      "audio": "assets/exams/audio/99fb6737-4afc-4278-b534-405a8fcc4161.mp3"
    },
    {
      "id": "hsk3-39",
      "section": "listening",
      "part": 4,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "男的先去哪里？",
      "options": [
        {
          "text": "饭馆"
        },
        {
          "text": "图书馆"
        },
        {
          "text": "火车站"
        }
      ],
      "correctIndex": 1,
      "explanation": "男：今天的课几点开始？女：原来是八点，老师有事，改成九点了。男：那我先去图书馆借本书。\nПравильный ответ: 图书馆.",
      "audio": "assets/exams/audio/99fb6737-4afc-4278-b534-405a8fcc4161.mp3"
    },
    {
      "id": "hsk3-40",
      "section": "listening",
      "part": 4,
      "instruction": "Прослушайте диалог и выберите ответ.",
      "prompt": "新邻居做什么工作？",
      "options": [
        {
          "text": "司机"
        },
        {
          "text": "医生"
        },
        {
          "text": "老师"
        }
      ],
      "correctIndex": 1,
      "explanation": "女：你认识新来的邻居吗？男：认识。他是医生，住在我家楼上。他的女儿跟我儿子在同一个学校。\nПравильный ответ: 医生.",
      "audio": "assets/exams/audio/c1cbcb0b-3a6d-49f6-8021-b3969547d0ee.mp3"
    },
    {
      "id": "hsk3-41",
      "section": "reading",
      "part": 1,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n请____门关上。",
      "options": [
        {
          "text": "把"
        },
        {
          "text": "比"
        },
        {
          "text": "被"
        }
      ],
      "correctIndex": 0,
      "explanation": "把 выносит известный объект перед глаголом. Сказуемое должно сообщать результат, направление или изменение объекта. Простого глагола без продолжения обычно недостаточно.\n\n请把门关上。\nqǐng bǎ mén guān shàng 。\nПожалуйста, закрой дверь.\n\n我把作业做完了。\nwǒ bǎ zuò yè zuò wán le 。\nЯ закончил домашнее задание.",
      "audio": null
    },
    {
      "id": "hsk3-42",
      "section": "reading",
      "part": 1,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n我的杯子____他打破了。",
      "options": [
        {
          "text": "比"
        },
        {
          "text": "把"
        },
        {
          "text": "被"
        }
      ],
      "correctIndex": 2,
      "explanation": "В конструкции 被 подлежащим становится тот, кто испытывает действие. Исполнитель после 被 может быть опущен. В сказуемом обычно указывают результат или изменение.\n\n我的杯子被他打破了。\nwǒ de bēi zi bèi tā dǎ pò le 。\nМою чашку разбил он.\n\n我的自行车被偷走了。\nwǒ de zì xíng chē bèi tōu zǒu le 。\nМой велосипед украли.",
      "audio": null
    },
    {
      "id": "hsk3-43",
      "section": "reading",
      "part": 1,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n字太小，我看____清楚。",
      "options": [
        {
          "text": "没"
        },
        {
          "text": "不"
        },
        {
          "text": "的"
        }
      ],
      "correctIndex": 1,
      "explanation": "Глагол + 得/不 + результат показывает, достижим ли результат: 看得懂、听不清楚. Это отличается от описания качества действия с 得.\n\n字太小，我看不清楚。\nzì tài xiǎo ， wǒ kàn bù qīng chǔ 。\nБуквы слишком мелкие, я не могу разглядеть.\n\n这本书我看得懂。\nzhè běn shū wǒ kàn de dǒng 。\nЯ могу понять эту книгу.",
      "audio": null
    },
    {
      "id": "hsk3-44",
      "section": "reading",
      "part": 1,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n他一边听音乐，____做饭。",
      "options": [
        {
          "text": "因为"
        },
        {
          "text": "所以"
        },
        {
          "text": "一边"
        }
      ],
      "correctIndex": 2,
      "explanation": "一边 + действие 1 + 一边 + действие 2 описывает два параллельных действия одного субъекта. Для сочетания качеств служит 又……又…….\n\n他一边听音乐，一边做饭。\ntā yī biān tīng yīn yuè ， yī biān zuò fàn 。\nОн готовит и одновременно слушает музыку.\n\n这个苹果又大又甜。\nzhè ge píng guǒ yòu dà yòu tián 。\nЭто яблоко и большое, и сладкое.",
      "audio": null
    },
    {
      "id": "hsk3-45",
      "section": "reading",
      "part": 1,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n先洗手，____吃饭。",
      "options": [
        {
          "text": "又"
        },
        {
          "text": "再"
        },
        {
          "text": "正在"
        }
      ],
      "correctIndex": 1,
      "explanation": "先 вводит первое действие, 再 — следующее, 然后 — дальнейшее. После 以后 и 之前 можно ставить событие или временной ориентир.\n\n先洗手，再吃饭。\nxiān xǐ shǒu ， zài chī fàn 。\nСначала вымой руки, затем ешь.\n\n下课以后，我回家。\nxià kè yǐ hòu ， wǒ huí jiā 。\nПосле уроков я пойду домой.",
      "audio": null
    },
    {
      "id": "hsk3-46",
      "section": "reading",
      "part": 1,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n天气____冷了。",
      "options": [
        {
          "text": "除了"
        },
        {
          "text": "一边"
        },
        {
          "text": "越来越"
        }
      ],
      "correctIndex": 2,
      "explanation": "越来越 + качество показывает изменение со временем. 越 A 越 B связывает изменение двух признаков: чем больше A, тем больше B.\n\n天气越来越冷了。\ntiān qì yuè lái yuè lěng le 。\nСтановится всё холоднее.\n\n你越练习，说得越好。\nnǐ yuè liàn xí ， shuō dé yuè hǎo 。\nЧем больше тренируешься, тем лучше говоришь.",
      "audio": null
    },
    {
      "id": "hsk3-47",
      "section": "reading",
      "part": 1,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n____努力，才能进步。",
      "options": [
        {
          "text": "只有"
        },
        {
          "text": "只要"
        },
        {
          "text": "虽然"
        }
      ],
      "correctIndex": 0,
      "explanation": "只 ограничивает количество или круг действий. 只有 вводит необходимое условие; 才 указывает результат, возможный лишь при нём.\n\n只有努力，才能进步。\nzhǐ yǒu nǔ lì ， cái néng jìn bù 。\nТолько приложив усилия, можно добиться прогресса.\n\n我只买了一本书。\nwǒ zhǐ mǎi le yī běn shū 。\nЯ купил только одну книгу.",
      "audio": null
    },
    {
      "id": "hsk3-48",
      "section": "reading",
      "part": 1,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n只要有时间，我____去。",
      "options": [
        {
          "text": "才"
        },
        {
          "text": "被"
        },
        {
          "text": "就"
        }
      ],
      "correctIndex": 2,
      "explanation": "只要 вводит достаточное условие. Если оно выполнено, наступает результат с 就. Это не то же самое, что необходимое условие с 只有.\n\n只要有时间，我就去。\nzhǐ yào yǒu shí jiān ， wǒ jiù qù 。\nЕсли только будет время, я пойду.\n\n只要认真学习，就会进步。\nzhǐ yào rèn zhēn xué xí ， jiù huì jìn bù 。\nЕсли учиться внимательно, будет прогресс.",
      "audio": null
    },
    {
      "id": "hsk3-49",
      "section": "reading",
      "part": 1,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n除了汉语，他____会说英语。",
      "options": [
        {
          "text": "被"
        },
        {
          "text": "还"
        },
        {
          "text": "只"
        }
      ],
      "correctIndex": 1,
      "explanation": "除了 A 以外，还/也 B добавляет B к A. 除了 A 以外，都 B исключает A из общего утверждения.\n\n除了汉语，他还会说英语。\nchú le hàn yǔ ， tā hái huì shuō yīng yǔ 。\nПомимо китайского, он говорит ещё и по-английски.\n\n除了小王，大家都来了。\nchú le xiǎo wáng ， dà jiā dōu lái le 。\nПришли все, кроме Сяо Вана.",
      "audio": null
    },
    {
      "id": "hsk3-50",
      "section": "reading",
      "part": 1,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n这个问题连孩子____知道。",
      "options": [
        {
          "text": "都"
        },
        {
          "text": "才"
        },
        {
          "text": "把"
        }
      ],
      "correctIndex": 0,
      "explanation": "连 подчёркивает крайний или неожиданный случай. 都 или 也 ставится перед сказуемым. При отрицании часто используется 连……也不/没…….\n\n这个问题连孩子都知道。\nzhè ge wèn tí lián hái zi dōu zhī dào 。\nОтвет на этот вопрос знают даже дети.\n\n他连饭也没吃。\ntā lián fàn yě méi chī 。\nОн даже не поел.",
      "audio": null
    },
    {
      "id": "hsk3-51",
      "section": "reading",
      "part": 2,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n今天比昨天暖和____。",
      "options": [
        {
          "text": "多了"
        },
        {
          "text": "最"
        },
        {
          "text": "正在"
        }
      ],
      "correctIndex": 0,
      "explanation": "极了 и 得很 ставятся после прилагательного. 多了 показывает значительную разницу при сравнении. 一点儿 — небольшую.\n\n今天比昨天暖和多了。\njīn tiān bǐ zuó tiān nuǎn huo duō le 。\nСегодня намного теплее, чем вчера.\n\n这里漂亮极了。\nzhè lǐ piào liàng jí le 。\nЗдесь необыкновенно красиво.",
      "audio": null
    },
    {
      "id": "hsk3-52",
      "section": "reading",
      "part": 2,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n这件衣服____那件贵。",
      "options": [
        {
          "text": "没在"
        },
        {
          "text": "不是"
        },
        {
          "text": "没有"
        }
      ],
      "correctIndex": 2,
      "explanation": "和……一样 + признак выражает равенство. 没有……那么…… и 不如 выражают меньшую степень качества по сравнению с ориентиром.\n\n这件衣服没有那件贵。\nzhè jiàn yī fú méi yǒu nà jiàn guì 。\nЭта одежда не такая дорогая, как та.\n\n我和他一样高。\nwǒ hé tā yī yàng gāo 。\nЯ такого же роста, как он.",
      "audio": null
    },
    {
      "id": "hsk3-53",
      "section": "reading",
      "part": 2,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n我是昨天来____。",
      "options": [
        {
          "text": "得"
        },
        {
          "text": "的"
        },
        {
          "text": "地"
        }
      ],
      "correctIndex": 1,
      "explanation": "是……的 выделяет время, место, способ или участника уже известного события. 是 может опускаться, но 的 в этой модели сохраняется.\n\n我是昨天来的。\nwǒ shì zuó tiān lái de 。\nЯ приехал именно вчера.\n\n他是坐火车来的。\ntā shì zuò huǒ chē lái de 。\nОн приехал на поезде.",
      "audio": null
    },
    {
      "id": "hsk3-54",
      "section": "reading",
      "part": 2,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n门开____呢。",
      "options": [
        {
          "text": "过"
        },
        {
          "text": "得"
        },
        {
          "text": "着"
        }
      ],
      "correctIndex": 2,
      "explanation": "着 после глагола показывает продолжающееся состояние или фон другого действия. 了 обозначает изменение или результат, а не само состояние.\n\n门开着呢。\nmén kāi zhe ne 。\nДверь открыта.\n\n他笑着说。\ntā xiào zhe shuō 。\nОн говорит улыбаясь.",
      "audio": null
    },
    {
      "id": "hsk3-55",
      "section": "reading",
      "part": 2,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n她认真____听老师说话。",
      "options": [
        {
          "text": "的"
        },
        {
          "text": "得"
        },
        {
          "text": "地"
        }
      ],
      "correctIndex": 2,
      "explanation": "的 связывает определение и существительное, 地 — обстоятельство и действие, 得 — действие и оценку его выполнения. Выбор зависит от структуры, а не от русского окончания.\n\n她认真地听老师说话。\ntā rèn zhēn dì tīng lǎo shī shuō huà 。\nОна внимательно слушает учителя.\n\n他的汉语说得很好。\ntā de hàn yǔ shuō dé hěn hǎo 。\nОн очень хорошо говорит по-китайски.",
      "audio": null
    },
    {
      "id": "hsk3-56",
      "section": "reading",
      "part": 2,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n我学了三年汉语____。",
      "options": [
        {
          "text": "过"
        },
        {
          "text": "了"
        },
        {
          "text": "着"
        }
      ],
      "correctIndex": 1,
      "explanation": "Глагол + 了 + промежуток + 了 показывает, что действие продолжается до настоящего момента. 对……感兴趣 обозначает интерес к теме.\n\n我学了三年汉语了。\nwǒ xué le sān nián hàn yǔ le 。\nЯ уже три года учу китайский и продолжаю учить.\n\n我对中国文化感兴趣。\nwǒ duì zhōng guó wén huà gǎn xìng qù 。\nЯ интересуюсь китайской культурой.",
      "audio": null
    },
    {
      "id": "hsk3-57",
      "section": "reading",
      "part": 2,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n我____迟到了，幸好赶上了车。",
      "options": [
        {
          "text": "总是"
        },
        {
          "text": "正在"
        },
        {
          "text": "差点儿"
        }
      ],
      "correctIndex": 2,
      "explanation": "差点儿 обозначает близость нежелательного или значимого события. 几乎 означает почти полное достижение степени или почти отсутствие исключений. С отрицанием смысл зависит от контекста.\n\n我差点儿迟到了，幸好赶上了车。\nwǒ chà diǎn ér chí dào le ， xìng hǎo gǎn shàng le chē 。\nЯ чуть не опоздал, но, к счастью, успел на автобус.\n\n大家几乎都来了。\ndà jiā jī hū dōu lái le 。\nПришли почти все.",
      "audio": null
    },
    {
      "id": "hsk3-58",
      "section": "reading",
      "part": 2,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n他一到家____给我打电话。",
      "options": [
        {
          "text": "又"
        },
        {
          "text": "才"
        },
        {
          "text": "就"
        }
      ],
      "correctIndex": 2,
      "explanation": "一 + событие + 就 + действие показывает, что второе происходит сразу после первого. 刚 и 刚才 описывают недавность с разными позициями в предложении.\n\n他一到家就给我打电话。\ntā yī dào jiā jiù gěi wǒ dǎ diàn huà 。\nОн звонит мне сразу по приходе домой.\n\n我刚才见到他了。\nwǒ gāng cái jiàn dào tā le 。\nЯ только что видел его.",
      "audio": null
    },
    {
      "id": "hsk3-59",
      "section": "reading",
      "part": 2,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n太晚了，我们____回家吧。",
      "options": [
        {
          "text": "还是"
        },
        {
          "text": "或者"
        },
        {
          "text": "但是"
        }
      ],
      "correctIndex": 0,
      "explanation": "В утверждении 还是 может давать совет, а не выбор в вопросе. 吧 смягчает предположение; 可能 обозначает возможность.\n\n太晚了，我们还是回家吧。\ntài wǎn le ， wǒ men hái shì huí jiā ba 。\nСлишком поздно, давай всё-таки пойдём домой.\n\n他可能在办公室。\ntā kě néng zài bàn gōng shì 。\nВозможно, он в кабинете.",
      "audio": null
    },
    {
      "id": "hsk3-60",
      "section": "reading",
      "part": 2,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n墙上挂____一张画。",
      "options": [
        {
          "text": "得"
        },
        {
          "text": "着"
        },
        {
          "text": "过"
        }
      ],
      "correctIndex": 1,
      "explanation": "Место + глагол + 着 + предмет описывает положение: 墙上挂着一张画. При сравнении 很多 — количество, 多 — оценка количества после существительного.\n\n墙上挂着一张画。\nqiáng shàng guà zhe yī zhāng huà 。\nНа стене висит картина.\n\n桌子上放着一本书。\nzhuō zi shàng fàng zhe yī běn shū 。\nНа столе лежит книга.",
      "audio": null
    },
    {
      "id": "hsk3-61",
      "section": "reading",
      "part": 3,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n辛苦您，____。\n（тетя ; тетушка）",
      "options": [
        {
          "text": "比较"
        },
        {
          "text": "阿姨"
        },
        {
          "text": "甜"
        },
        {
          "text": "声音"
        }
      ],
      "correctIndex": 1,
      "explanation": "辛苦您，阿姨。\nВы такая добрая женщина.\naruhito, al_ex_an_der · Tatoeba 2219029/1948533 · CC BY 2.0 FR",
      "audio": null
    },
    {
      "id": "hsk3-62",
      "section": "reading",
      "part": 3,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n他____走了。\n（переезжать; передвигать）",
      "options": [
        {
          "text": "然后"
        },
        {
          "text": "结束"
        },
        {
          "text": "应该"
        },
        {
          "text": "搬"
        }
      ],
      "correctIndex": 3,
      "explanation": "他搬走了。\nОн переехал.\nIvanovb, Balamax · Tatoeba 9839455/2661708 · CC BY 2.0 FR",
      "audio": null
    },
    {
      "id": "hsk3-63",
      "section": "reading",
      "part": 3,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n我的家乡在中国____。\n（север; на севере）",
      "options": [
        {
          "text": "放"
        },
        {
          "text": "刮风"
        },
        {
          "text": "声音"
        },
        {
          "text": "北方"
        }
      ],
      "correctIndex": 3,
      "explanation": "我的家乡在中国北方。\nМой родной город на севере Китая.",
      "audio": null
    },
    {
      "id": "hsk3-64",
      "section": "reading",
      "part": 3,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n这个城市的____很大。\n（перемена, менять）",
      "options": [
        {
          "text": "拿"
        },
        {
          "text": "万"
        },
        {
          "text": "变化"
        },
        {
          "text": "越"
        }
      ],
      "correctIndex": 2,
      "explanation": "这个城市的变化很大。\nЭтот город сильно изменился.",
      "audio": null
    },
    {
      "id": "hsk3-65",
      "section": "reading",
      "part": 3,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n你住在哪____楼？\n（этаж, слой）",
      "options": [
        {
          "text": "树"
        },
        {
          "text": "熊猫"
        },
        {
          "text": "层"
        },
        {
          "text": "马"
        }
      ],
      "correctIndex": 2,
      "explanation": "你住在哪层楼？\nНа каком этаже ты живёшь?\nBobbyLee, mrtaistoi · Tatoeba 9419166/2341546 · CC BY 2.0 FR",
      "audio": null
    },
    {
      "id": "hsk3-66",
      "section": "reading",
      "part": 3,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n她上学很少____。\n（опаздывать）",
      "options": [
        {
          "text": "奇怪"
        },
        {
          "text": "迟到"
        },
        {
          "text": "为了"
        },
        {
          "text": "搬"
        }
      ],
      "correctIndex": 1,
      "explanation": "她上学很少迟到。\nОна редко опаздывает в школу.\nruicong, shanghainese · Tatoeba 354510/618589 · CC BY 2.0 FR",
      "audio": null
    },
    {
      "id": "hsk3-67",
      "section": "reading",
      "part": 3,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n我____去那里。\n（планировать; план）",
      "options": [
        {
          "text": "元"
        },
        {
          "text": "打算"
        },
        {
          "text": "声音"
        },
        {
          "text": "张"
        }
      ],
      "correctIndex": 1,
      "explanation": "我打算去那里。\nЯ собираюсь туда идти.\nMartha, FeuDRenais · Tatoeba 824353/824361 · CC BY 2.0 FR",
      "audio": null
    },
    {
      "id": "hsk3-68",
      "section": "reading",
      "part": 3,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n这是你的____？\n（место; пункт）",
      "options": [
        {
          "text": "最后"
        },
        {
          "text": "越"
        },
        {
          "text": "地方"
        },
        {
          "text": "嘴"
        }
      ],
      "correctIndex": 2,
      "explanation": "这是你的地方？\nЭто твоё место?\nverdastelo9604, marafon · Tatoeba 5554044/3532639 · CC BY 2.0 FR",
      "audio": null
    },
    {
      "id": "hsk3-69",
      "section": "reading",
      "part": 3,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n善待小____。\n（животное）",
      "options": [
        {
          "text": "一直"
        },
        {
          "text": "超市"
        },
        {
          "text": "动物"
        },
        {
          "text": "把"
        }
      ],
      "correctIndex": 2,
      "explanation": "善待小动物。\nБудьте добры к зверюшкам.\nnickyeow, Ivanovb · Tatoeba 345959/9815921 · CC BY 2.0 FR",
      "audio": null
    },
    {
      "id": "hsk3-70",
      "section": "reading",
      "part": 3,
      "instruction": "Выберите подходящее слово.",
      "prompt": "选择合适的词语填空：\n我给你____了一条短信。\n（посылать; испускать）",
      "options": [
        {
          "text": "为了"
        },
        {
          "text": "辆"
        },
        {
          "text": "发"
        },
        {
          "text": "节目"
        }
      ],
      "correctIndex": 2,
      "explanation": "我给你发了一条短信。\nwǒ gěi nǐ fā le yī tiáo duǎn xìn 。\nЯ отправил тебе сообщение.",
      "audio": null
    },
    {
      "id": "hsk3-71",
      "section": "writing",
      "part": 1,
      "instruction": "Введите предложение из данных слов.",
      "prompt": "正在 / 他 / 看书",
      "options": [
        {
          "text": "他正在看书"
        },
        {
          "text": "Другой ответ"
        }
      ],
      "correctIndex": 0,
      "explanation": "Образец ответа — 他正在看书。"
    },
    {
      "id": "hsk3-72",
      "section": "writing",
      "part": 1,
      "instruction": "Введите предложение из данных слов.",
      "prompt": "比 / 高 / 哥哥 / 我 （哥哥 выше меня）",
      "options": [
        {
          "text": "哥哥比我高"
        },
        {
          "text": "Другой ответ"
        }
      ],
      "correctIndex": 0,
      "explanation": "Образец ответа — 哥哥比我高。"
    },
    {
      "id": "hsk3-73",
      "section": "writing",
      "part": 1,
      "instruction": "Введите предложение из данных слов.",
      "prompt": "把 / 请 / 关上 / 门",
      "options": [
        {
          "text": "请把门关上"
        },
        {
          "text": "Другой ответ"
        }
      ],
      "correctIndex": 0,
      "explanation": "Образец ответа — 请把门关上。"
    },
    {
      "id": "hsk3-74",
      "section": "writing",
      "part": 1,
      "instruction": "Введите предложение из данных слов.",
      "prompt": "说得 / 中文 / 他 / 很好 （начните с 他）",
      "options": [
        {
          "text": "他中文说得很好"
        },
        {
          "text": "Другой ответ"
        }
      ],
      "correctIndex": 0,
      "explanation": "Образец ответа — 他中文说得很好。"
    },
    {
      "id": "hsk3-75",
      "section": "writing",
      "part": 1,
      "instruction": "Введите предложение из данных слов.",
      "prompt": "了 / 我 / 吃完 / 饭",
      "options": [
        {
          "text": "我吃完饭了"
        },
        {
          "text": "Другой ответ"
        }
      ],
      "correctIndex": 0,
      "explanation": "Образец ответа — 我吃完饭了。"
    },
    {
      "id": "hsk3-76",
      "section": "writing",
      "part": 2,
      "instruction": "Введите пропущенный иероглиф по пиньиню.",
      "prompt": "我每天坐地铁去上___。 (bān)",
      "options": [
        {
          "text": "班"
        },
        {
          "text": "Другой ответ"
        }
      ],
      "correctIndex": 0,
      "explanation": "Образец ответа — 班。"
    },
    {
      "id": "hsk3-77",
      "section": "writing",
      "part": 2,
      "instruction": "Введите пропущенный иероглиф по пиньиню.",
      "prompt": "他正在看一___书。 (běn)",
      "options": [
        {
          "text": "本"
        },
        {
          "text": "Другой ответ"
        }
      ],
      "correctIndex": 0,
      "explanation": "Образец ответа — 本。"
    },
    {
      "id": "hsk3-78",
      "section": "writing",
      "part": 2,
      "instruction": "Введите пропущенный иероглиф по пиньиню.",
      "prompt": "今天的天___很好。 (qì)",
      "options": [
        {
          "text": "气"
        },
        {
          "text": "Другой ответ"
        }
      ],
      "correctIndex": 0,
      "explanation": "Образец ответа — 气。"
    },
    {
      "id": "hsk3-79",
      "section": "writing",
      "part": 2,
      "instruction": "Введите пропущенный иероглиф по пиньиню.",
      "prompt": "请你等我五分___。 (zhōng)",
      "options": [
        {
          "text": "钟"
        },
        {
          "text": "Другой ответ"
        }
      ],
      "correctIndex": 0,
      "explanation": "Образец ответа — 钟。"
    },
    {
      "id": "hsk3-80",
      "section": "writing",
      "part": 2,
      "instruction": "Введите пропущенный иероглиф по пиньиню.",
      "prompt": "这件衣服太___了。 (guì)",
      "options": [
        {
          "text": "贵"
        },
        {
          "text": "Другой ответ"
        }
      ],
      "correctIndex": 0,
      "explanation": "Образец ответа — 贵。"
    }
  ]
}''') as Map<String, dynamic>,
);
