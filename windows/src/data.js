/* Dark Pact — данные игры (порт iOS-версии на Windows) */
(function (root) {
  const DATA = {};

  DATA.VERSION = '3.0.0';

  // ---------- Дурак: чудаки и незнакомцы за столом ----------
  DATA.FOOL_CHARACTERS = [
    {
      id: 'widow', name: 'Марьяна Тихая', title: 'Пепельная вдова',
      bio: 'Старая гадалка с пепельной свечой. Бережёт козыри и не любит рисковать.',
      style: { title: 'Осторожная', addCards: 0.35, trumpUse: 0.25, transfer: 0.20 },
      rewardKind: 'influence', baseReward: 80,
      portrait: [
        '.........',
        '..aaaaa..',
        '.ahhhhha.',
        '.ahsssha.',
        '.aseessa.',
        '.asssssa.',
        '..aaaaa..',
        '.ccccccc.',
        'ccccccccc',
      ],
      greetings: ['Не спеши, милок. Карты сами скажут, кто останется в дураках.', 'Свеча горит тихо, а колода помнит всех.'],
      hotStreakGreetings: ['Опять победы? Тьма загордилась — поглядим, надолго ли.', 'Твоя серия длиннее моей тени. Соберу её в узелок.'],
      attackLines: ['С этой карты и начнём.', 'Пепел к пеплу, карта к карте.'],
      beatLines: ['Побила — и не дрогнула.', 'Тише, милок, я ещё не всё сказала.'],
      takeLines: ['Что ж, возьму. Зато козырь при мне.', 'Пускай рука тяжелеет, зато голова ясная.'],
      winLines: ['Вот и сглаз снят. В другой раз слушай старших.', 'Дурак ты, милок. Но живой.'],
      loseLines: ['Ай да молодец. Пепел мой развеял.', 'Не ожидала. Забери своё влияние честно.'],
      loseStreakLines: ['Серия растёт, как пламя. Боюсь, скоро и меня перегоришь.', 'Ну всё, милок, в следующий раз я так просто не отдамся.'],
    },
    {
      id: 'prov', name: 'Толстяк Пров', title: 'Купец из притона',
      bio: 'Бойкий торговец, привыкший подкидывать всё, что плохо лежит, и не скупиться на атаку.',
      style: { title: 'Азартный', addCards: 0.85, trumpUse: 0.55, transfer: 0.35 },
      rewardKind: 'usdt', baseReward: 4,
      portrait: [
        '.........',
        '..hhhhh..',
        '.hhhhhhh.',
        '.hsssssh.',
        '.sseessa.',
        '.sssssss.',
        '..sssss..',
        '.ccccccc.',
        'ccccccccc',
      ],
      greetings: ['Ставь на стол, не стесняйся! У Прова карты всегда с прибылью.', 'Хе-хе, поглядим, кто кому должен останется.'],
      hotStreakGreetings: ['Слышал, ты серию набил? Сейчас я её по курсу обнулю.', 'Богатенький стал? Одолжи мне победу, я верну.'],
      attackLines: ['Подкидываю! Считай, что это аванс.', 'Эй, плати по счетам!'],
      beatLines: ['Куплено-оплачено.', 'Хорошая карта — хорошая сделка.'],
      takeLines: ['Беру товар оптом!', 'Эх, пригодится в хозяйстве.'],
      winLines: ['Ха! Знай наших: коммерция — тоже искусство.', 'Вот тебе и процент с процентом.'],
      loseLines: ['Да ты меня по миру пустил! Ладно, вот твои трофеи.', 'Убыток — тоже опыт. Следующая партия моя.'],
      loseStreakLines: ['Ты, брат, уже на целый капитал наиграл! Придётся занять у совести.', 'Ещё раз выиграешь — придётся тебя в долю брать.'],
    },
    {
      id: 'jester', name: 'Пиковый Шут', title: 'Шут без колоды',
      bio: 'Хитрый шут обожает неожиданные переводы и любит пускать козыри в ход раньше срока.',
      style: { title: 'Хитрый', addCards: 0.55, trumpUse: 0.75, transfer: 0.75 },
      rewardKind: 'usdt', baseReward: 8,
      portrait: [
        '..a...a..',
        '..aa.aa..',
        '...hhh...',
        '..hsssh..',
        '..seess..',
        '..sssss..',
        '...aaa...',
        '.cccaccc.',
        'ccccccccc',
      ],
      greetings: ['Ха-ха! Садись, я уже перепутал колоду в твою честь.', 'Дурак — это не тот, кто проиграл, а тот, кто не смеялся.'],
      hotStreakGreetings: ['О-о, серия! Я как раз учу новый фокус с переводом.', 'Побеждаешь подряд? Сейчас карты улыбнутся по-моему.'],
      attackLines: ['Смотри, что вытащил из рукава!', 'Переводить будешь, или как?'],
      beatLines: ['А вот и фокус-покус.', 'Пики в пляс пошли!'],
      takeLines: ['Забираю! Шут ведь всегда с добычей.', 'Ой, сколько блестящего...'],
      winLines: ['Ха-ха! Вот тебе и весь фокус.', 'В следующий раз приноси колоду побольше.'],
      loseLines: ['Ну и ладно! Зато я первый придумал тебя проиграть.', 'Забирай, забирай. Шут не плачет — шут смеётся.'],
      loseStreakLines: ['Серия — это тоже фокус, но у тебя он пока не кончается.', 'Ха! Ещё немного — и я начну перед тобой кланяться.'],
    },
    {
      id: 'luka', name: 'Слепой Лука', title: 'Нищий гадальщик',
      bio: 'Слепой старик слышит карты на ощупь. Терпелив, козыри спит и не спешит подкидывать.',
      style: { title: 'Терпеливый', addCards: 0.30, trumpUse: 0.15, transfer: 0.30 },
      rewardKind: 'followers', baseReward: 8,
      portrait: [
        '.........',
        '...hhh...',
        '..hhhhh..',
        '..hsssh..',
        '..eeeee..',
        '..sssss..',
        '...ccc...',
        '.ccccccc.',
        'ccccccccc',
      ],
      greetings: ['Я не вижу карт, зато вижу, как ты нервничаешь.', 'Садись рядом, дитя. Колода сама расскажет.'],
      hotStreakGreetings: ['Серия твоя громкая, как колокол. Слепому слышно.', 'Много побед — много шума. Посмотрим, что скажут карты.'],
      attackLines: ['Слышу, как шелестит эта карта.', 'Тихо. Это моя атака.'],
      beatLines: ['Чувствую масть. Бью.', 'Не обманешь, я знаю её стук.'],
      takeLines: ['Возьму, не жалко. Бедным быть привык.', 'Пусть будет. Зато не ошибся на ощупь.'],
      winLines: ['Слепой увидел больше тебя. Бывает.', 'Не печалься, дитя. Просто в другой раз слушай карты.'],
      loseLines: ['Видно, карты сегодня говорят твоим голосом.', 'Хорошая рука. Отдал бы и последнюю.'],
      loseStreakLines: ['Серия твоя светит даже сквозь мою повязку.', 'Ох, разошёлся! Не ослепни от славы, дитя.'],
    },
    {
      id: 'mora', name: 'Панна Мора', title: 'Ведьма с моноклем',
      bio: 'Расчётливая ведьма считает каждую карту и обожает переводить атаку в чужие руки.',
      style: { title: 'Расчётливая', addCards: 0.65, trumpUse: 0.45, transfer: 0.55 },
      rewardKind: 'influence', baseReward: 100,
      portrait: [
        '.........',
        '..h.h.h..',
        '.hhhhhhh.',
        '.hsssssh.',
        '.sseeess.',
        '.asssssa.',
        '..aaaaa..',
        '.ccccccc.',
        'ccccccccc',
      ],
      greetings: ['Монокль показывает, что ты проиграешь. Но я могу и ошибаться.', 'Садись. Только не трогай мои карты руками.'],
      hotStreakGreetings: ['Серия? Как мило. Сейчас посчитаю, где она заканчивается.', 'Победы идут подряд — значит, пора их остудить.'],
      attackLines: ['Расчёт ясен. Атакую.', 'Эта карта пополнит статистику.'],
      beatLines: ['Всё сходится.', 'Я так и знала.'],
      takeLines: ['Возьму. Иногда выгоднее отступить.', 'Придётся немного поправить расклад.'],
      winLines: ['Математика не врёт. В отличие от тебя.', 'Монокль не солгал — ты в дураках.'],
      loseLines: ['Погрешность в расчётах. Бывает и у ведьм.', 'Забирай победу. Но монокль я не отдам.'],
      loseStreakLines: ['Твоя серия интереснее моих расчётов. Продолжай, я записываю.', 'Хм. Ещё одна победа — и я потребую реванш по всем правилам.'],
    },
    {
      id: 'kuzya', name: 'Бродяга Кузя', title: 'Пьяный странник',
      bio: 'Весёлый пропойца играет как получится: то удача, то полная неразбериха.',
      style: { title: 'Беспечный', addCards: 0.75, trumpUse: 0.65, transfer: 0.25 },
      rewardKind: 'followers', baseReward: 6,
      portrait: [
        '.........',
        '..aaaaa..',
        '.aasssaa.',
        '.asssssa.',
        '.sseessa.',
        '.sssssss.',
        '..sssss..',
        '.caccacc.',
        'cc.cc.ccc',
      ],
      greetings: ['Хе-хе! Садись, у меня и колода есть... кажется.', 'Ты меня обыграешь? А я тебя перепью... то есть переиграю!'],
      hotStreakGreetings: ['Серия? Ух ты! Наливай, за победителя!', 'Слышал, ты всех подряд бьёшь. Кузя тоже хочет попробовать.'],
      attackLines: ['Вот тебе! Или не вот тебе...', 'Эх, была не была!'],
      beatLines: ['Попал! Или мимо? Попал!', 'А я и не смотрел даже!'],
      takeLines: ['Давай сюда всё! Мне ещё и на добавку хватит.', 'Ох, тяжело... зато весело!'],
      winLines: ['Ха! Кузя обыграл! Вот это праздник!', 'Да ты не грусти, пойдём лучше выпьем.'],
      loseLines: ['Эх, продулся! Ну и ладно, зато карты хорошие были.', 'Ты выиграл? А я и не заметил! Давай ещё!'],
      loseStreakLines: ['Ух ты, серия! Кузя уже гордится, что играл с тобой.', 'Ещё победа — и я тебя на руках понесу!'],
    },
  ];
  DATA.FOOL_CHARACTER_BY_ID = {};
  DATA.FOOL_CHARACTERS.forEach((c) => { DATA.FOOL_CHARACTER_BY_ID[c.id] = c; });

  DATA.FOOL_DAILY_RULES = [
    { id: 'noTrumps', title: 'БЕЗ КОЗЫРЕЙ', desc: 'Козырей нет: карта бьётся только старшей той же масти.', icon: '🚫' },
    { id: 'smallHand', title: 'РУКА ИЗ 4 КАРТ', desc: 'На руке и при доборе — по четыре карты вместо шести.', icon: '🖐' },
    { id: 'opponentFirst', title: 'СОПЕРНИК ХОДИТ ПЕРВЫМ', desc: 'Первым атакует соперник.', icon: '⚡' },
  ];
  DATA.FOOL_DAILY_RULE_BY_ID = {};
  DATA.FOOL_DAILY_RULES.forEach((r) => { DATA.FOOL_DAILY_RULE_BY_ID[r.id] = r; });

  DATA.UPGRADE_CATS = [
    { id: 'sermon', title: 'ПРОПОВЕДЬ', icon: '🔥', short: 'Проповедь' },
    { id: 'flock', title: 'ПАСТВА', icon: '👥', short: 'Паства' },
    { id: 'media', title: 'СМИ', icon: '📡', short: 'СМИ' },
    { id: 'shadow', title: 'ТАЙНЫЕ ДЕЛА', icon: '🌑', short: 'Тайное' },
    { id: 'world', title: 'МИР', icon: '🗺', short: 'Мир' },
    { id: 'cult', title: 'КУЛЬТ', icon: '👑', short: 'Культ' },
    { id: 'passive', title: 'ПАССИВНЫЙ ДОХОД', icon: '🕯', short: 'Пассив' },
  ];

  // [id, name, flavor, cat, effType, effValue, baseCost, growth, maxLevel, requires, reqLevel, unlockAt]
  DATA.UPGRADES_RAW = [
    ['sermon', 'Пылающая проповедь', 'Слова, что жгут разум и наполняют казну.', 'sermon', 'tapAdd', 1, 15, 1.70, 200, null, 0, 0],
    ['sermonEmber', 'Тлеющие угли', 'Старые проповеди не гаснут — они тлеют под кожей.', 'sermon', 'tapAdd', 2, 250, 1.75, 150, 'sermon', 5, 0],
    ['sermonChoir', 'Хор во тьме', 'Когда поют сотни голосов, сомнения не слышно.', 'sermon', 'tapMult', 1.15, 1500, 1.90, 50, 'sermon', 10, 1000],
    ['sermonLitany', 'Пепельная литания', 'Каждое слово — горсть пепла на языке.', 'sermon', 'tapAdd', 12, 15000, 1.85, 150, 'sermonEmber', 5, 5000],
    ['sermonBlood', 'Кровавые слова', 'Имя, произнесённое с кровью на губах, звучит громче.', 'sermon', 'tapMult', 1.20, 120000, 2.00, 50, 'sermonChoir', 5, 40000],
    ['sermonAbyss', 'Слова бездны', 'Бездна отвечает эхом, и эхо приносит влияние.', 'sermon', 'tapAdd', 150, 1500000, 1.90, 150, 'sermonLitany', 5, 500000],
    ['sermonHymn', 'Гимн конца', 'Его поют перед каждым концом света.', 'sermon', 'tapMult', 1.25, 20000000, 2.10, 40, 'sermonBlood', 5, 5000000],
    ['sermonCrown', 'Венец проповеди', 'Корона из чужих обещаний.', 'sermon', 'tapAdd', 4000, 300000000, 1.95, 150, 'sermonAbyss', 5, 60000000],
    ['sermonEcho', 'Эхо в костях', 'Слова отскакивают от рёбер и возвращаются вдвойне.', 'sermon', 'tapMult', 1.30, 5000000000, 2.20, 30, 'sermonHymn', 5, 1000000000],

    ['recruit', 'Вербовка у алтаря', 'Слабые духом сами идут на свет свечей.', 'flock', 'followerTapAdd', 0.4, 60, 1.65, 150, null, 0, 0],
    ['internet', 'Проповедь в интернете', 'Стримы и ролики: каждый просмотр — потенциальная душа.', 'flock', 'followerRateAdd', 0.3, 150, 1.70, 150, null, 0, 0],
    ['flockSermon', 'Уличные проповедники', 'Они стоят на углах и улыбаются слишком широко.', 'flock', 'followerRateAdd', 0.6, 400, 1.70, 120, 'recruit', 3, 200],
    ['doctrine', 'Глубокое учение', 'Ученики молятся даже во сне.', 'flock', 'followerIncomeAdd', 0.2, 600, 1.80, 150, null, 0, 0],
    ['flockCells', 'Тайные ячейки', 'По три человека в каждом подвале — уже паства.', 'flock', 'followerTapAdd', 2, 9000, 1.80, 120, 'recruit', 10, 3000],
    ['flockTithe', 'Десятина', 'Каждый отдаёт десятую часть — и благодарит.', 'flock', 'followerIncomeMult', 1.12, 30000, 1.90, 50, 'doctrine', 5, 12000],
    ['flockSchools', 'Воскресные школы', 'Детей учат раньше, чем они научатся читать.', 'flock', 'followerRateAdd', 30, 60000, 1.80, 120, 'flockSermon', 5, 25000],
    ['flockMonastery', 'Монастыри', 'За стенами молятся круглосуточно, сменами.', 'flock', 'followerRateAdd', 250, 800000, 1.85, 120, 'flockSchools', 5, 300000],
    ['flockBlood', 'Кровные узы', 'Семья, связанная обрядом, крепче любой другой.', 'flock', 'followerIncomeMult', 1.15, 3000000, 2.00, 50, 'flockTithe', 5, 1000000],
    ['doctrineVoid', 'Учение пустоты', 'Чем больше ученик смотрит в ничто, тем больше оно платит.', 'flock', 'followerIncomeAdd', 12, 40000000, 1.95, 120, 'doctrine', 10, 10000000],
    ['flockCity', 'Города-ульи', 'Целые кварталы живут по расписанию секты.', 'flock', 'followerRateAdd', 6000, 60000000, 1.90, 120, 'flockMonastery', 5, 20000000],
    ['flockSea', 'Море паствы', 'Когда их миллиарды, ты уже не считаешь.', 'flock', 'followerIncomeMult', 1.20, 300000000, 2.10, 40, 'flockBlood', 5, 100000000],

    ['mediaLeaflet', 'Подпольные листовки', 'Бумага дешевле, чем совесть.', 'media', 'mediaReachAdd', 2, 2500, 1.80, 100, 'internet', 1, 1000],
    ['mediaPaper', 'Своя газета', 'Утренний тираж промывает мозги лучше кофе.', 'media', 'mediaReachAdd', 10, 40000, 1.85, 100, 'mediaLeaflet', 5, 20000],
    ['mediaRadio', 'Ночное радио', 'Шёпот в наушниках — всё равно что шёпот в ухо.', 'media', 'mediaReachAdd', 40, 400000, 1.90, 100, 'mediaPaper', 5, 150000],
    ['mediaTv', 'Телеканал «Пакт-ТВ»', 'Эфир круглосуточный, совесть выключена.', 'media', 'mediaReachAdd', 180, 8000000, 1.95, 100, 'mediaRadio', 5, 2000000],
    ['mediaNet', 'Сеть соцсетей', 'Лента, в которой нет ничего, кроме воли Пакта.', 'media', 'mediaReachAdd', 800, 150000000, 2.00, 100, 'mediaTv', 5, 50000000],
    ['mediaGlobal', 'Мировая медиаимперия', 'Все каналы планеты говорят одним голосом.', 'media', 'mediaReachAdd', 3500, 4000000000, 2.10, 50, 'mediaNet', 5, 1000000000],
    ['mediaPropaganda', 'Отдел пропаганды', 'Правда — это то, что успели напечатать первым.', 'media', 'eventRewardAdd', 0.15, 60000, 1.95, 25, 'mediaPaper', 1, 30000],
    ['mediaViral', 'Вирусный отдел', 'Они знают, что ты посмотришь, ещё до тебя.', 'media', 'eventRateMul', 0.94, 250000, 2.00, 15, 'mediaPropaganda', 3, 100000],
    ['mediaBlackPR', 'Чёрный пиар', 'Грязь, выставленная на витрину, продаётся лучше правды.', 'media', 'raidPowerAdd', 0.10, 2000000, 2.00, 25, 'mediaPropaganda', 5, 800000],
    ['mediaStars', 'Светская хроника', 'Сегодня в журнале: с кем ужинала звезда и кому она молится.', 'media', 'starPowerAdd', 0.10, 5000000, 2.00, 25, 'mediaViral', 3, 2000000],

    ['candle', 'Вечная свеча', 'Реликт из крипты под храмом. Не знает темноты.', 'shadow', 'allMult', 1.15, 2500, 2.30, 40, null, 0, 0],
    ['shadowAcolytes', 'Орден служек', 'Они служат не тебе, а тому, что говорит через тебя.', 'shadow', 'acolyteMult', 1.25, 25000, 2.00, 50, 'candle', 1, 10000],
    ['shadowRites', 'Тайные обряды', 'То, что не описано в книгах, работает сильнее.', 'shadow', 'ritualPowerMult', 1.20, 150000, 2.00, 25, 'candle', 3, 60000],
    ['shadowVault', 'Крипта-хранилище', 'В подземельях хранят не золото, а рычаги влияния.', 'shadow', 'costReduce', 0.03, 800000, 2.10, 15, 'candle', 5, 300000],
    ['shadowSilence', 'Обет молчания', 'Молчание стоит дороже любой рекламы.', 'shadow', 'eventRewardAdd', 0.20, 8000000, 2.05, 20, 'shadowRites', 1, 3000000],
    ['shadowSacrifice', 'Кровавые жертвы', 'Алтарь любит, когда на него кладут что-то тёплое.', 'shadow', 'tapAdd', 600, 5000000, 2.00, 150, 'shadowAcolytes', 5, 2000000],
    ['shadowInquisition', 'Инквизиция', 'Они приходят с вопросом и не принимают ответа.', 'shadow', 'raidPowerAdd', 0.25, 20000000, 2.10, 20, 'shadowVault', 3, 8000000],
    ['shadowBlood', 'Кровавый договор', 'Подпись ставится не чернилами.', 'shadow', 'allMult', 1.20, 40000000, 2.20, 20, 'shadowRites', 3, 15000000],
    ['shadowAbyss', 'Печать бездны', 'Тот, кто видел её, уже не принадлежит себе.', 'shadow', 'allMult', 1.25, 1000000000, 2.30, 15, 'shadowBlood', 5, 300000000],

    ['worldMap', 'Карты и проводники', 'Местные проводники знают, где прячутся чужие боги.', 'world', 'sphereEfficiencyAdd', 0.08, 12000, 1.90, 50, 'sermon', 5, 4000],
    ['worldTrade', 'Торговые пути', 'Караваны везут товар в одну сторону, веру — в обе.', 'world', 'countryMult', 1.12, 150000, 2.00, 50, 'worldMap', 3, 50000],
    ['worldBribes', 'Подкуп чиновников', 'Любая граница открывается перед правильным конвертом.', 'world', 'costReduce', 0.04, 500000, 2.10, 15, 'worldTrade', 2, 200000],
    ['worldEmbassies', 'Тайные посольства', 'Послы Пакта не пьют вино и не снимают перчаток.', 'world', 'sphereEfficiencyAdd', 0.12, 4000000, 2.00, 50, 'worldBribes', 2, 1500000],
    ['worldCult', 'Мировой культ', 'Религия, которая не знает границ, — уже не религия.', 'world', 'countryMult', 1.20, 100000000, 2.10, 40, 'worldEmbassies', 3, 30000000],
    ['worldOutreach', 'Дальние миссии', 'Там, где никогда не слышали о Пакте, уже ждут.', 'world', 'sphereEfficiencyAdd', 0.20, 300000000, 2.10, 30, 'worldEmbassies', 5, 100000000],
    ['worldEmpire', 'Империя тени', 'Ни одной страны без нашего алтаря.', 'world', 'countryMult', 1.30, 2000000000, 2.20, 30, 'worldCult', 5, 500000000],

    ['cultLegends', 'Легенды о Пакте', 'Сказки рассказывают быстрее, чем новости.', 'cult', 'starPowerAdd', 0.15, 800000, 2.00, 40, 'mediaStars', 1, 400000],
    ['cultMartyrs', 'Мученики веры', 'Каждый погибший — вечный знаменосец.', 'cult', 'allMult', 1.10, 1200000, 2.00, 30, 'doctrine', 5, 500000],
    ['cultProphecy', 'Книга пророчеств', 'В ней заранее записано всё, что ты сделаешь.', 'cult', 'followerIncomeMult', 1.20, 15000000, 2.15, 30, 'cultMartyrs', 3, 5000000],
    ['cultIdols', 'Кумиры толпы', 'Толпа любит тех, кто уже любим, — и молится им.', 'cult', 'starPowerAdd', 0.20, 60000000, 2.10, 40, 'cultLegends', 5, 20000000],
    ['cultApocrypha', 'Апокрифы', 'Чем меньше людей их читали, тем сильнее они звучат.', 'cult', 'ritualPowerMult', 1.30, 400000000, 2.20, 20, 'shadowRites', 5, 150000000],
    ['cultNight', 'Ночь длиною в век', 'Одна молитва — и сутки не заканчиваются.', 'cult', 'followerRateAdd', 120000, 3000000000, 2.10, 50, 'flockCity', 5, 1000000000],
    ['cultEternity', 'Вечность Пакта', 'Договор, который переживёт звёзды.', 'cult', 'allMult', 1.30, 15000000000, 2.30, 20, 'shadowAbyss', 3, 5000000000],
    ['cultGenesis', 'Начало начал', 'То, с чего началась вся эта тьма.', 'cult', 'tapMult', 1.50, 60000000000, 2.40, 10, 'cultEternity', 1, 20000000000],

    // ПАССИВНЫЙ ДОХОД — 13 улучшений: приток влияния в секунду без множителей и тапов
    ['passiveCandle', 'Неугасимая свеча', 'Огонёк теплится сам по себе и приносит крохи влияния.', 'passive', 'influenceRateAdd', 0.2, 120, 1.88, 20, null, 0, 0],
    ['passivePrayer', 'Молитва в тишине', 'Слова, сказанные в пустом храме, всё равно доходят до Пакта.', 'passive', 'influenceRateAdd', 0.5, 120, 1.88, 20, 'passiveCandle', 1, 1000],
    ['passiveIncense', 'Дым благовоний', 'Вьётся вверх и уносит с собой чужие сомнения.', 'passive', 'influenceRateAdd', 1.2, 1210, 1.88, 18, 'passivePrayer', 1, 10000],
    ['passiveChoir', 'Несмолкаемый хор', 'Голоса звучат без отдыха, даже когда певцы уже молчат.', 'passive', 'influenceRateAdd', 3, 6050, 1.88, 18, 'passiveIncense', 1, 50000],
    ['passiveReliquary', 'Тихая реликвия', 'Лежит в тёмном углу и понемногу собирает веру вокруг.', 'passive', 'influenceRateAdd', 8, 30250, 1.88, 16, 'passiveChoir', 1, 250000],
    ['passiveCrypt', 'Шёпот крипты', 'Из-под алтаря доносится шёпот, и он никогда не смолкает.', 'passive', 'influenceRateAdd', 20, 181500, 1.88, 15, 'passiveReliquary', 1, 1500000],
    ['passiveAltar', 'Дремлющий алтарь', 'Он не спит — он ждёт, пока ты отвернёшься.', 'passive', 'influenceRateAdd', 50, 968000, 1.88, 14, 'passiveCrypt', 1, 8000000],
    ['passiveBell', 'Колокол без языка', 'Его звон слышен только тем, кто уже принадлежит Пакту.', 'passive', 'influenceRateAdd', 120, 4840000, 1.88, 12, 'passiveAltar', 1, 40000000],
    ['passiveNight', 'Вечная ночь', 'Тьма стала гуще, и в ней легче собирать души.', 'passive', 'influenceRateAdd', 300, 24200000, 1.88, 12, 'passiveBell', 1, 200000000],
    ['passiveAbyss', 'Дыхание бездны', 'Оно приносит влияние так же естественно, как ветер — пыль.', 'passive', 'influenceRateAdd', 750, 121000000, 1.88, 10, 'passiveNight', 1, 1000000000],
    ['passiveStars', 'Хор звёзд', 'Даже далёкие огни повторяют имя Пакта.', 'passive', 'influenceRateAdd', 2000, 605000000, 1.88, 10, 'passiveAbyss', 1, 5000000000],
    ['passiveWorld', 'Молитва мира', 'Миллионы голосов сливаются в один нескончаемый приток.', 'passive', 'influenceRateAdd', 5000, 3025000000, 1.88, 8, 'passiveStars', 1, 25000000000],
    ['passiveEternity', 'Вечный приток', 'Пакт не устаёт. Устают только те, кто ещё не верит в него.', 'passive', 'influenceRateAdd', 12000, 18150000000, 1.88, 8, 'passiveWorld', 1, 150000000000],
  ];

  // Мягкий рост цены уровня (1,30–1,45) вместо прежних 1,65–2,30.
  DATA.UPGRADES = DATA.UPGRADES_RAW.map((r) => ({
    id: r[0], name: r[1], flavor: r[2], cat: r[3], eff: r[4], val: r[5],
    baseCost: r[6], growth: Math.min(1.45, Math.max(1.30, r[7])), maxLevel: r[8],
    requires: r[9], requiresLevel: r[10], unlockAt: r[11],
  }));
  DATA.UPGRADE_BY_ID = {};
  DATA.UPGRADES.forEach((u) => { DATA.UPGRADE_BY_ID[u.id] = u; });

  DATA.ACOLYTE = { baseCost: 500, growth: 1.6 };

  DATA.RITUALS = [
    { id: 'blackMass', name: 'Чёрная месса', effectDesc: '×3 ко всему доходу на 60 с', icon: '🌑', unlockAt: 3000, cost: 5000, duration: 60, cooldown: 180 },
    { id: 'bloodMoon', name: 'Кровавая луна', effectDesc: '×2 к силе проповеди на 30 с', icon: '🌙', unlockAt: 10000, cost: 20000, duration: 30, cooldown: 150 },
    { id: 'abyssCall', name: 'Зов бездны', effectDesc: 'Мгновенный приток учеников: 60 с дохода, минимум 3', icon: '🌀', unlockAt: 50000, cost: 100000, duration: 0, cooldown: 300 },
    { id: 'mediaStorm', name: 'Медиа-шторм', effectDesc: 'Всплески вдвое чаще и ×3 к наградам на 90 с', icon: '⚡', unlockAt: 150000, cost: 250000, duration: 90, cooldown: 300 },
    { id: 'ironCrusade', name: 'Пламенная месса', effectDesc: '×3 к силе проповеди на 120 с', icon: '🔥', unlockAt: 600000, cost: 1000000, duration: 120, cooldown: 420 },
    { id: 'goldenTithe', name: 'Золотая десятина', effectDesc: '×2 к доходу стран на 120 с', icon: '💰', unlockAt: 3000000, cost: 5000000, duration: 120, cooldown: 480 },
  ];

  DATA.RELICS = [
    { id: 'skulls', name: 'Черепа предков', flavor: 'Первые, кто поверил без доказательств.', icon: '💀', bonus: 0.05, kind: 'taps', threshold: 100 },
    { id: 'chalice', name: 'Кровавый потир', flavor: 'Не пустеет никогда.', icon: '🍷', bonus: 0.10, kind: 'influence', threshold: 10000 },
    { id: 'seal', name: 'Печать стража', flavor: 'Сотня душ — и замок поддался.', icon: '🛡', bonus: 0.15, kind: 'followers', threshold: 100 },
    { id: 'shard', name: 'Осколок бездны', flavor: 'Он тёплый на ощупь. Это неправильно.', icon: '💎', bonus: 0.20, kind: 'influence', threshold: 1e6 },
    { id: 'tooth', name: 'Зуб левиафана', flavor: 'Найден в том, что выловили сетью.', icon: '🌊', bonus: 0.25, kind: 'taps', threshold: 500 },
    { id: 'crown', name: 'Корона ереси', flavor: 'Десять тысяч голов под одним культом.', icon: '👑', bonus: 0.30, kind: 'followers', threshold: 10000 },
    { id: 'microphone', name: 'Микрофон проповедника', flavor: 'Его слышно в каждом доме страны.', icon: '🎙', bonus: 0.25, kind: 'media', threshold: 1000 },
    { id: 'heart', name: 'Сердце пустоши', flavor: 'Бьётся раз в столетие. Сегодня его очередь.', icon: '🖤', bonus: 0.40, kind: 'influence', threshold: 1e8 },
    { id: 'banner', name: 'Знамя павшей секты', flavor: 'Сорвано с чужого алтаря в ночь великой проповеди.', icon: '🚩', bonus: 0.35, kind: 'taps', threshold: 100000 },
    { id: 'eye', name: 'Око бездны', flavor: 'Смотрит в ответ.', icon: '👁', bonus: 0.50, kind: 'followers', threshold: 100000 },
    { id: 'key', name: 'Ключ от столицы', flavor: 'Открывает двери, которые не открывает проповедь.', icon: '🗝', bonus: 0.30, kind: 'countries', threshold: 5 },
    { id: 'worldCrown', name: 'Корона Мира', flavor: 'Земля под Пактом. Венец над всеми городами.', icon: '🌍', bonus: 1.0, kind: 'worldCrown', threshold: 0 },
  ];
  DATA.RELICS.forEach((r) => {
    if (r.kind === 'taps') r.milestone = 'Веха: ' + r.threshold + ' проповедей';
    else if (r.kind === 'influence') r.milestone = 'Веха: ' + r.threshold + ' влияния собрано';
    else if (r.kind === 'followers') r.milestone = 'Веха: ' + r.threshold + ' учеников';
    else if (r.kind === 'media') r.milestone = 'Веха: медиа-охват ' + r.threshold;
    else if (r.kind === 'raids') r.milestone = 'Веха: ' + r.threshold + ' побед в рейдах';
    else if (r.kind === 'countries') r.milestone = 'Веха: ' + r.threshold + ' стран под началом';
    else r.milestone = 'Награда за «Землю под Пактом»';
  });

  DATA.PRESTIGE = [
    { id: 'flesh', name: 'Власть над плотью', flavor: 'Каждое слово вдвое тяжелее.', icon: '✋', maxLevel: 10 },
    { id: 'souls', name: 'Власть над душами', flavor: 'Ученики молятся усерднее.', icon: '👥', maxLevel: 10 },
    { id: 'capital', name: 'Стартовый капитал', flavor: 'Начинать новый забег — не с нуля.', icon: '💵', maxLevel: 3 },
    { id: 'media', name: 'Власть над эфиром', flavor: 'Твои слова звучат из каждого приёмника.', icon: '📡', maxLevel: 10 },
    { id: 'war', name: 'Власть над пламенем', flavor: 'Каждая проповедь звучит как приговор.', icon: '🔥', maxLevel: 10 },
  ];

  // Достижения генерируются ниже, после описания всех систем.

  DATA.COUNTRIES = [
    { id: 'russia', name: 'Россия', desc: 'Просторы, где верят тихо и до конца.', icon: '❄', income: 0.5, difficulty: 1.00, mapX: 20, mapY: 1, mapW: 8, mapH: 3, specialty: 'faith',
      cities: ['Москва', 'Санкт-Петербург', 'Новосибирск', 'Екатеринбург', 'Казань', 'Нижний Новгород', 'Челябинск', 'Самара', 'Омск', 'Ростов-на-Дону', 'Уфа', 'Красноярск', 'Пермь', 'Воронеж', 'Волгоград', 'Краснодар', 'Саратов', 'Тюмень', 'Тольятти', 'Ижевск'] },
    { id: 'germany', name: 'Германия', desc: 'Порядок, пиво и очень серьёзные собрания.', icon: '🏛', income: 1.5, difficulty: 1.05, mapX: 15, mapY: 6, mapW: 2, mapH: 2, specialty: 'money',
      cities: ['Берлин', 'Мюнхен', 'Гамбург', 'Кёльн', 'Франкфурт-на-Майне', 'Штутгарт', 'Дюссельдорф', 'Дортмунд', 'Эссен', 'Лейпциг', 'Дрезден', 'Нюрнберг'] },
    { id: 'france', name: 'Франция', desc: 'Революции здесь начинаются с листовок.', icon: '🚩', income: 4.5, difficulty: 1.10, mapX: 14, mapY: 8, mapW: 2, mapH: 2, specialty: 'media',
      cities: ['Париж', 'Марсель', 'Лион', 'Тулуза', 'Ницца', 'Нант', 'Страсбург', 'Монпелье', 'Бордо', 'Лилль'] },
    { id: 'uk', name: 'Великобритания', desc: 'Туман, клубы и старые тайные общества.', icon: '🌫', income: 13.5, difficulty: 1.15, mapX: 13, mapY: 6, mapW: 2, mapH: 2, specialty: 'media',
      cities: ['Лондон', 'Манчестер', 'Глазго', 'Бирмингем', 'Ливерпуль', 'Лидс', 'Шеффилд', 'Бристоль', 'Эдинбург', 'Кардифф'] },
    { id: 'italy', name: 'Италия', desc: 'Колыбель чужих богов — и идеальное место для своих.', icon: '🏛', income: 40.5, difficulty: 1.20, mapX: 16, mapY: 8, mapW: 2, mapH: 2, specialty: 'faith',
      cities: ['Рим', 'Милан', 'Неаполь', 'Турин', 'Палермо', 'Генуя', 'Болонья', 'Флоренция', 'Бари', 'Венеция'] },
    { id: 'usa', name: 'США', desc: 'Сорок миллионов глаз и ни одного вопроса.', icon: '★', income: 121.5, difficulty: 1.30, mapX: 4, mapY: 4, mapW: 5, mapH: 2, specialty: 'stars',
      cities: ['Нью-Йорк', 'Лос-Анджелес', 'Чикаго', 'Хьюстон', 'Финикс', 'Филадельфия', 'Сан-Антонио', 'Сан-Диего', 'Даллас', 'Сан-Хосе', 'Остин', 'Джексонвилл', 'Форт-Уэрт', 'Колумбус', 'Шарлотт', 'Сан-Франциско', 'Индианаполис', 'Сиэтл', 'Денвер', 'Вашингтон'] },
    { id: 'brazil', name: 'Бразилия', desc: 'Карнавал веры длится круглый год.', icon: '🌿', income: 364.5, difficulty: 1.32, mapX: 6, mapY: 10, mapW: 2, mapH: 3, specialty: 'streets',
      cities: ['Сан-Паулу', 'Рио-де-Жанейро', 'Бразилиа', 'Салвадор', 'Форталеза', 'Белу-Оризонти', 'Манаус', 'Куритиба', 'Ресифи', 'Порту-Алегри', 'Белен', 'Гояния', 'Гуарульюс', 'Кампинас', 'Сан-Луис'] },
    { id: 'turkey', name: 'Турция', desc: 'Перекрёсток, где встречаются все проповедники.', icon: '☾', income: 1093.5, difficulty: 1.36, mapX: 20, mapY: 7, mapW: 2, mapH: 2, specialty: 'faith',
      cities: ['Стамбул', 'Анкара', 'Измир', 'Бурса', 'Анталья', 'Адана', 'Конья', 'Газиантеп'] },
    { id: 'egypt', name: 'Египет', desc: 'Тысячелетние пирамиды ждут нового культа.', icon: '☀', income: 3280.5, difficulty: 1.40, mapX: 15, mapY: 10, mapW: 2, mapH: 2, specialty: 'power',
      cities: ['Каир', 'Александрия', 'Луксор', 'Гиза', 'Порт-Саид', 'Суэц'] },
    { id: 'india', name: 'Индия', desc: 'Миллиард душ и тысяча готовых ритуалов.', icon: '✳', income: 9841.5, difficulty: 1.46, mapX: 22, mapY: 7, mapW: 2, mapH: 3, specialty: 'streets',
      cities: ['Мумбаи', 'Дели', 'Калькутта', 'Бангалор', 'Хайдарабад', 'Ченнаи', 'Ахмадабад', 'Пуна', 'Сурат', 'Джайпур', 'Лакхнау', 'Канпур', 'Нагпур', 'Индаур', 'Тхане', 'Бхопал', 'Вишакхапатнам', 'Патна', 'Вадодара', 'Лудхияна'] },
    { id: 'china', name: 'Китай', desc: 'Дисциплина, масштаб и тень на каждом углу.', icon: '🏯', income: 29524.5, difficulty: 1.52, mapX: 24, mapY: 5, mapW: 3, mapH: 3, specialty: 'power',
      cities: ['Пекин', 'Шанхай', 'Гонконг', 'Гуанчжоу', 'Шэньчжэнь', 'Чэнду', 'Чунцин', 'Тяньцзинь', 'Ухань', 'Сиань', 'Ханчжоу', 'Нанкин', 'Шэньян', 'Харбин', 'Циндао', 'Далянь', 'Сямынь', 'Куньмин', 'Чанша', 'Сучжоу'] },
    { id: 'japan', name: 'Япония', desc: 'Здесь новые культы вырастают за одну ночь.', icon: '⛩', income: 88573.5, difficulty: 1.58, mapX: 28, mapY: 5, mapW: 2, mapH: 2, specialty: 'stars',
      cities: ['Токио', 'Осака', 'Киото', 'Иокогама', 'Нагоя', 'Саппоро', 'Фукуока', 'Кобе', 'Хиросима', 'Сендай', 'Кавасаки', 'Сайтама', 'Тиба', 'Кумамото', 'Ниигата'] },
    { id: 'australia', name: 'Австралия', desc: 'Последний континент, который ещё не слышал Пакта.', icon: '☀', income: 265720.5, difficulty: 1.65, mapX: 25, mapY: 13, mapW: 4, mapH: 3, specialty: 'money',
      cities: ['Сидней', 'Мельбурн', 'Канберра', 'Брисбен', 'Перт', 'Аделаида', 'Хобарт'] },
  ];
  DATA.COUNTRY_BY_ID = {};
  DATA.COUNTRIES.forEach((c, index) => {
    c.cost = Math.ceil(c.income * 48 * 3600 * c.difficulty);
    c.stageInfluence = 2400 * Math.pow(3, index);
    DATA.COUNTRY_BY_ID[c.id] = c;
  });

  DATA.SPHERES = [
    { id: 'streets', name: 'Улица', desc: 'Народные кварталы и уличные проповеди.', icon: '🚶', bonusText: 'к силе проповеди и доходу учеников', costFactor: 0.70 },
    { id: 'faith', name: 'Вера', desc: 'Храмы и культы под знаменем Пакта.', icon: '🔥', bonusText: 'ко всему доходу', costFactor: 0.80 },
    { id: 'media', name: 'СМИ', desc: 'Газеты, каналы и ленты новостей.', icon: '📣', bonusText: 'к доходу СМИ и наградам всплесков', costFactor: 0.90 },
    { id: 'money', name: 'Бизнес', desc: 'Банки, заводы и торговые сети.', icon: '🏦', bonusText: 'к доходу стран', costFactor: 1.05 },
    { id: 'power', name: 'Власть', desc: 'Парламенты, суды и силовые структуры.', icon: '🏛', bonusText: 'к силе проповеди', costFactor: 1.20 },
    { id: 'stars', name: 'Звёзды', desc: 'Кумиры, артисты и телеведущие.', icon: '⭐', bonusText: 'к наградам событий', costFactor: 1.30 },
  ];
  DATA.SPHERE_BY_ID = {};
  DATA.SPHERES.forEach((s) => { DATA.SPHERE_BY_ID[s.id] = s; });
  DATA.SPHERE_SEGMENTS = 20;

  DATA.WORLD_MASK = [
    '................................',
    '....####............#####.......',
    '...######..........#########....',
    '...#######.........###########..',
    '....#####..........############.',
    '.....####...........##########..',
    '......###.....##....###########.',
    '......##......###....##########.',
    '......#.......####....#########.',
    '......##......####.....########.',
    '......###.....####.......#####..',
    '.......###....####........###...',
    '.......####....###..............',
    '........###....###......#####...',
    '.........##.....###.....######..',
    '.........#......###......#####..',
    '.........#.......#.............#',
    '................................',
  ];

  DATA.RAID_OPS = [
    { id: 'raid', name: 'Налёт на убежище', desc: 'Боевые группы врываются в молельни и ломают всё, что горит.', icon: '🏃', effectText: 'Сила секты −8%, часть влияния уходит тебе', costFactor: 0.08, difficulty: 1.0, cooldown: 20, requiresMedia: 0, requiresStar: 0, powerDamage: 0.08, followersDamage: 0, archiveDamage: 0, moraleDamage: 0, reputationDamage: 0, lootFactor: 0.010, defaultTrophy: 0, defaultEssence: 0 },
    { id: 'arson', name: 'Поджог убежища', desc: 'Ночь, керосин и ни одного свидетеля.', icon: '🔥', effectText: 'Сила −5%, вера паствы −12', costFactor: 0.05, difficulty: 0.85, cooldown: 30, requiresMedia: 0, requiresStar: 0, powerDamage: 0.05, followersDamage: 0, archiveDamage: 0, moraleDamage: 12, reputationDamage: 0, lootFactor: 0.007, defaultTrophy: 0, defaultEssence: 0 },
    { id: 'purge', name: 'Истребление', desc: 'Не оставлять никого, кто мог бы рассказать.', icon: '💀', effectText: 'Паства −20%, сила −4%', costFactor: 0.18, difficulty: 1.35, cooldown: 60, requiresMedia: 0, requiresStar: 0, powerDamage: 0.04, followersDamage: 0.20, archiveDamage: 0, moraleDamage: 0, reputationDamage: 0, lootFactor: 0.006, defaultTrophy: 0, defaultEssence: 0 },
    { id: 'archives', name: 'Сжигание архивов', desc: 'Их книги, родословные и тайны превращаются в пепел.', icon: '🗃', effectText: 'Архив −1, сила −2%', costFactor: 0.10, difficulty: 1.0, cooldown: 45, requiresMedia: 0, requiresStar: 0, powerDamage: 0.02, followersDamage: 0, archiveDamage: 1, moraleDamage: 0, reputationDamage: 0, lootFactor: 0.005, defaultTrophy: 0, defaultEssence: 1 },
    { id: 'indoctrinate', name: 'Пропаганда вглубь секты', desc: 'Свои же жрецы начинают шептать, что Пакт сильнее.', icon: '👥', effectText: 'Часть паствы переходит к тебе, вера −8%', costFactor: 0.12, difficulty: 1.1, cooldown: 50, requiresMedia: 0, requiresStar: 0, powerDamage: 0, followersDamage: 0.05, archiveDamage: 0, moraleDamage: 8, reputationDamage: 0, lootFactor: 0.005, defaultTrophy: 0, defaultEssence: 0 },
    { id: 'blackPR', name: 'Пропаганда о вреде в СМИ', desc: 'Завтра все газеты напишут, что эта секта — ядовитая.', icon: '📣', effectText: 'Репутация −20, сила −3% (усиливается медиа-охватом)', costFactor: 0.07, difficulty: 0.9, cooldown: 40, requiresMedia: 10, requiresStar: 0, powerDamage: 0.03, followersDamage: 0, archiveDamage: 0, moraleDamage: 0, reputationDamage: 20, lootFactor: 0.008, defaultTrophy: 0, defaultEssence: 0 },
    { id: 'bribe', name: 'Подкуп жрецов', desc: 'Золото открывает двери, которые не открывает вера.', icon: '💵', effectText: 'Сила −4%, вера −6%', costFactor: 0.06, difficulty: 0.7, cooldown: 35, requiresMedia: 0, requiresStar: 0, powerDamage: 0.04, followersDamage: 0, archiveDamage: 0, moraleDamage: 6, reputationDamage: 0, lootFactor: 0.008, defaultTrophy: 0, defaultEssence: 0 },
    { id: 'espionage', name: 'Шпионаж', desc: 'Наши люди уже внутри. Они слушают и запоминают.', icon: '👁', effectText: 'Кража влияния, сила −2%', costFactor: 0.03, difficulty: 0.5, cooldown: 25, requiresMedia: 0, requiresStar: 0, powerDamage: 0.02, followersDamage: 0, archiveDamage: 0, moraleDamage: 0, reputationDamage: 0, lootFactor: 0.018, defaultTrophy: 0, defaultEssence: 0 },
    { id: 'relicTheft', name: 'Похищение реликвии', desc: 'Из-под алтаря — в мешок, из мешка — в крипту Пакта.', icon: '💎', effectText: 'Архив −1, военный трофей (+2% ко всему доходу)', costFactor: 0.20, difficulty: 1.5, cooldown: 90, requiresMedia: 0, requiresStar: 0, powerDamage: 0.02, followersDamage: 0, archiveDamage: 1, moraleDamage: 0, reputationDamage: 0, lootFactor: 0.020, defaultTrophy: 1, defaultEssence: 0 },
    { id: 'exposure', name: 'Публичное разоблачение', desc: 'Звезда выходит на сцену и называет их имена.', icon: '🌟', effectText: 'Репутация −30, сила −7%, вера −10 (усиливается звёздами)', costFactor: 0.15, difficulty: 1.25, cooldown: 120, requiresMedia: 0, requiresStar: 1, powerDamage: 0.07, followersDamage: 0, archiveDamage: 0, moraleDamage: 10, reputationDamage: 30, lootFactor: 0.008, defaultTrophy: 0, defaultEssence: 1 },
    { id: 'crusade', name: 'Крестовый поход на секту', desc: 'Тысячи верных идут на чужой алтарь с факелами.', icon: '🛡', effectText: 'Сила −25%, вера −15, крупная добыча', costFactor: 0.50, difficulty: 2.0, cooldown: 300, requiresMedia: 0, requiresStar: 0, powerDamage: 0.25, followersDamage: 0, archiveDamage: 0, moraleDamage: 15, reputationDamage: 0, lootFactor: 0.030, defaultTrophy: 1, defaultEssence: 1 },
  ];
  DATA.RAID_OP_BY_ID = {};
  DATA.RAID_OPS.forEach((o) => { DATA.RAID_OP_BY_ID[o.id] = o; });

  DATA.RAID_TARGETS = [
    { id: 'ashChoir', name: 'Пепельный Хор', flavor: 'Хор сгоревшей деревни, который поёт только пеплом.', icon: '🔥', symbol: 'flame.fill',
      leader: 'Старица Морена, настоятельница пепла', doctrine: 'Молчание — молитва, пепел — причастие.',
      story: 'Хор родился в сгоревшей деревне: уцелевшие пели не словами, а треском угля. Теперь они скупают гарь у пожаров и верят, что каждое сгоревшее слово становится ближе к Пакту.',
      quotes: ['Мы поём тише, когда пламя ближе.', 'Сгоревшее — значит услышанное.', 'Не мешай нам дышать пеплом.'],
      character: 'fanatics', palette: { primary: '#c7bfb3', secondary: '#736b61' }, stageInfluence: 50000, baseArchives: 3,
      glyph: ['....#....', '...#o#...', '..#ooo#..', '..#o#o#..', '.#oo#oo#.', '.#o###o#.', '..#ooo#..', '..##o##..', '...###...'],
      favoriteOps: ['arson', 'indoctrinate'], weakOps: ['bribe', 'blackPR'],
      uniqueReward: { name: 'Пепельная свеча', desc: '+10% к силе проповеди навсегда', kind: 'tap', value: 0.10 } },
    { id: 'goldenCandle', name: 'Общество Золотой Свечи', flavor: 'Свечная лавка, которая научилась торговать верой в рассрочку.', icon: '💰', symbol: 'banknote.fill',
      leader: 'Банкир Ольдрин Счёт', doctrine: 'Вера — это долговая расписка, и срок платежа всегда близко.',
      story: 'Общество начиналось как касса взаимопомощи при свечной лавке. Сегодня его проповедники приходят с бархатными кошелями, а в молитвенниках у них — столбцы расходов.',
      quotes: ['Платят всё равно все. Вопрос только в сроке.', 'Свеча горит лучше, когда её купили.', 'Мы не продаём отпущение. Мы даём рассрочку.'],
      character: 'traders', palette: { primary: '#f5c240', secondary: '#9e6b14' }, stageInfluence: 400000, baseArchives: 4,
      glyph: ['....o....', '...#o#...', '...###...', '...###...', '..#####..', '..#o#o#..', '.#oo#oo#.', '..#ooo#..', '...###...'],
      favoriteOps: ['bribe', 'blackPR'], weakOps: ['purge', 'arson'],
      uniqueReward: { name: 'Золотая расписка', desc: '+10% ко всему доходу навсегда', kind: 'income', value: 0.10 } },
    { id: 'hollowFaces', name: 'Театр Пустых Лиц', flavor: 'Труппа, которая играет чужими лицами и не помнит своего.', icon: '🎭', symbol: 'theatermasks.fill',
      leader: 'Режиссёр Без Имени', doctrine: 'У каждого лица есть цена. Мы уже заплатили.',
      story: 'Акты театра выходят к публике в чужих лицах и уходят, не оставив своих. Говорят, первый состав до сих пор играет где-то в подвалах — просто его больше некому узнать.',
      quotes: ['Не доверяй лицу, которое помнит тебя.', 'Мы играли твою роль ещё до тебя.', 'Пустота — лучший грим.'],
      character: 'occultists', palette: { primary: '#ad7af2', secondary: '#6133a8' }, stageInfluence: 2000000, baseArchives: 5,
      glyph: ['..#...#..', '.#.....#.', '#..#.#..#', '#.......#', '#.#...#.#', '#.......#', '.#.....#.', '..#...#..', '...###...'],
      favoriteOps: ['espionage', 'exposure'], weakOps: ['archives', 'crusade'],
      uniqueReward: { name: 'Маска без лица', desc: '+15% к притоку учеников навсегда', kind: 'followers', value: 0.15 } },
    { id: 'ironHeel', name: 'Железная Пята', flavor: 'Дружина, которая решает, кому молиться, и закапывает несогласных.', icon: '🛡', symbol: 'shield.fill',
      leader: 'Воевода Ратмир Кровавый', doctrine: 'Чужая вера сгорает быстрее сырого дерева.',
      story: 'Когда-то это была дружина, охранявшая паломников. Теперь она сама решает, кому молиться, а несогласных закапывает вместе с их иконами под храмом.',
      quotes: ['Стой ровно. Скоро всё равно упадёшь.', 'Милосердие — для тех, кто слабее.', 'Мы приходим как засуха.'],
      character: 'aggressors', palette: { primary: '#e63333', secondary: '#730f14' }, stageInfluence: 12000000, baseArchives: 6,
      glyph: ['..#####..', '..#...#..', '..#...#..', '..#...#..', '..#...###', '..#.....#', '..#.....#', '.########', '.#######.'],
      favoriteOps: ['raid', 'purge', 'crusade'], weakOps: ['espionage', 'blackPR'],
      uniqueReward: { name: 'Подкова Железной Пяты', desc: '+15% к силе рейдов навсегда', kind: 'raidPower', value: 0.15 } },
    { id: 'quietOffice', name: 'Контора Тихих Дел', flavor: 'Секта без храмов: только списки должников и очень терпеливые люди.', icon: '📄', symbol: 'doc.text.fill',
      leader: 'Госпожа Вельда Счёт', doctrine: 'Всё, что случилось, — сделка. Всё, что ещё нет, — уже в смете.',
      story: 'У конторы нет храмов и проповедников — только списки должников и люди, которые умеют ждать. Её влияние покупается тихо, как счёт за воду, и однажды оказывается, что ты должен ей уже всё.',
      quotes: ['Подпишите здесь. И здесь.', 'Мы не угрожаем. Мы напоминаем о долге.', 'Тишина тоже стоит денег.'],
      character: 'traders', palette: { primary: '#3dc785', secondary: '#0f6640' }, stageInfluence: 80000000, baseArchives: 6,
      glyph: ['..#####..', '..#ooo#..', '.#o###o#.', '.#o###o#.', '.#o###o#.', '.#o###o#.', '..#ooo#..', '..#####..', '....#....'],
      favoriteOps: ['bribe', 'espionage', 'blackPR'], weakOps: ['purge', 'exposure'],
      uniqueReward: { name: 'Чёрная бухгалтерия', desc: '+2 военных трофея', kind: 'trophies', value: 2 } },
    { id: 'lastBreath', name: 'Часовня Последнего Вздоха', flavor: 'Часовня у лазарета, где последний вздох научились дарить чужим.', icon: '⏳', symbol: 'hourglass',
      leader: 'Проповедник Иона Тихий', doctrine: 'Каждый вздох — последний. Поэтому мы не тратим их на сомнения.',
      story: 'Часовню построили у старого лазарета, где никто не выживал дольше недели. Иона убедил умирающих, что последний вздох можно подарить Пакту — и с тех пор часовня не знает тишины.',
      quotes: ['Выдохни — и отдай.', 'У тебя остался ещё один. Пока.', 'Мы не торопим. Мы просто рядом.'],
      character: 'fanatics', palette: { primary: '#c21f2e', secondary: '#fa665c' }, stageInfluence: 450000000, baseArchives: 7,
      glyph: ['#########', '.#.....#.', '..#...#..', '...#.#...', '....#....', '...#.#...', '..#...#..', '.#.....#.', '#########'],
      favoriteOps: ['exposure', 'crusade', 'indoctrinate'], weakOps: ['relicTheft', 'archives'],
      uniqueReward: { name: 'Свеча последнего вздоха', desc: '+2 эссенции бездны', kind: 'essence', value: 2 } },
    { id: 'wellOfEyes', name: 'Колодец Тысячи Глаз', flavor: 'В заброшенном колодце нашли не воду, а глаза.', icon: '👁', symbol: 'eye.fill',
      leader: 'Слепая Пифия', doctrine: 'Смотреть — значит уже касаться. Мы коснулись всех.',
      story: 'В заброшенном колодце нашли не воду, а глаза. Их вынесли, разнесли по городам, и с тех пор секта видит всё, что отражается в чужих окнах. Сама Пифия не видит ничего — ей это больше не нужно.',
      quotes: ['Мы видели, как ты закроешь дверь.', 'Не смотри в отражения. Поздно.', 'У колодца нет дна. У нас — есть.'],
      character: 'occultists', palette: { primary: '#40a3db', secondary: '#0f385f' }, stageInfluence: 2500000000, baseArchives: 8,
      glyph: ['...###...', '..#ooo#..', '.#oo#oo#.', '#oo###oo#', '#oo#o#oo#', '.#oo#oo#.', '..#ooo#..', '...###...', '....o....'],
      favoriteOps: ['espionage', 'blackPR', 'exposure'], weakOps: ['arson', 'purge'],
      uniqueReward: { name: 'Око колодца', desc: '+20% к силе проповеди навсегда', kind: 'tap', value: 0.20 } },
    { id: 'northHammer', name: 'Северный Молот', flavor: 'Дружины с северных скал, которые приходят вместе со стужей.', icon: '❄', symbol: 'snowflake',
      leader: 'Конунг Хальдир Морозный', doctrine: 'Тёплая вера — гнилая вера. Мы приходим, когда холод уже сделал работу.',
      story: 'Дружины Хальдира спускаются с северных скал, когда реки встают. Они не грабят города — они забирают у людей страх и учат молиться тому, что сильнее стужи.',
      quotes: ['Замёрзнешь — вспомнишь нас.', 'Мы не жжём. Мы охлаждаем.', 'Твоя вера не выдержит первой ночи.'],
      character: 'aggressors', palette: { primary: '#b8e6fa', secondary: '#4785c2' }, stageInfluence: 11000000000, baseArchives: 9,
      glyph: ['.#######.', '#ooooooo#', '###.#.###', '..#.#.#..', '....#....', '....#....', '....#....', '....#....', '...###...'],
      favoriteOps: ['raid', 'crusade', 'purge'], weakOps: ['bribe', 'indoctrinate'],
      uniqueReward: { name: 'Морозный трофей', desc: '+25% к притоку учеников навсегда', kind: 'followers', value: 0.25 } },
    { id: 'blackSun', name: 'Чёрное Солнце', flavor: 'Секта, которая считает дни до рассвета, которого никто не видел.', icon: '🌑', symbol: 'sun.max.fill',
      leader: 'Пророк Асмодей Ноль', doctrine: 'Свет — это тень, которая забыла своё место.',
      story: 'Пророк утверждает, что Чёрное Солнце уже взошло, просто его свет ещё не дошёл до земли. Секта считает дни до этого момента и собирает десятину чужими душами — заранее.',
      quotes: ['Солнце уже взошло. Просто ты ещё в тени.', 'Тьма не приходит. Она возвращается.', 'Мы — рассвет после конца.'],
      character: 'occultists', palette: { primary: '#9461cc', secondary: '#1f1233' }, stageInfluence: 270000000000, baseArchives: 10,
      glyph: ['....#....', '..#####..', '.#ooooo#.', '#oo###oo#', '#o#...#o#', '#oo###oo#', '.#ooooo#.', '..#####..', '....#....'],
      favoriteOps: ['archives', 'exposure', 'crusade'], weakOps: ['relicTheft', 'espionage'],
      uniqueReward: { name: 'Корона Чёрного Солнца', desc: '+25% ко всему доходу навсегда', kind: 'income', value: 0.25 } },
    { id: 'mainRival', name: 'Главный соперник', flavor: 'Твой главный враг в борьбе за души. Его силу, паству и архивы можно ослабить теми же операциями, что и чужие секты.', icon: '🚩', symbol: 'flag.fill',
      leader: 'Главный соперник', doctrine: 'Соперничество за каждую душу.',
      story: 'Он растёт вместе с тобой и не прощает невнимания.',
      quotes: ['Твой алтарь когда-нибудь опустеет.'],
      character: 'aggressors', palette: { primary: '#e63333', secondary: '#730f14' }, stageInfluence: 0, baseArchives: 5, isMainRival: true,
      glyph: ['.........', '.#######.', '.#.....#.', '.#.###.#.', '.#.#o#.#.', '.#.###.#.', '.#.....#.', '.#######.', '.........'],
      favoriteOps: [], weakOps: [], uniqueReward: null },
  ];
  DATA.RAID_TARGET_BY_ID = {};
  DATA.RAID_TARGETS.forEach((t) => { DATA.RAID_TARGET_BY_ID[t.id] = t; });

  // ---------- Проклятия побеждённых сект ----------
  DATA.SECT_CURSES = [
    { id: 'fadedFlocks', name: 'Угасшая паства', desc: 'Доход учеников снижен на 25%', effect: 'followerIncome', basePenalty: 0.25, icon: '🔥' },
    { id: 'emptyPews', name: 'Пустые скамьи', desc: 'Приток учеников снижен на 30%', effect: 'followerRate', basePenalty: 0.30, icon: '🪑' },
    { id: 'shakingRanks', name: 'Дрожь в рядах', desc: 'Сила рейдов снижена на 20%', effect: 'raidPower', basePenalty: 0.20, icon: '⚡' },
  ];
  DATA.SECT_CURSE_BY_ID = {};
  DATA.SECT_CURSES.forEach((c) => { DATA.SECT_CURSE_BY_ID[c.id] = c; });
  DATA.SECT_CURSE_RULES = {
    baseDurationMin: 10 * 60,
    baseDurationMax: 15 * 60,
    repeatPenaltyStep: 0.20,
    repeatDurationStep: 0.5,
    removeTrophies: 1,
    removeEssence: 1,
  };
  DATA.SECT_CURSE_FOR_TARGET = {};
  DATA.RAID_TARGETS.forEach((t, i) => {
    if (!t.isMainRival) DATA.SECT_CURSE_FOR_TARGET[t.id] = DATA.SECT_CURSES[i % DATA.SECT_CURSES.length].id;
  });
  DATA.CRUSADE_BOOSTS = [2.0, 2.5, 3.0, 4.0, 5.0];

  DATA.ABYSS_BLESSINGS = [
    { id: 'rage1', branch: 'rage', branchName: 'Ярость', rank: 1, name: 'Клык бездны', flavor: 'Первый укус тьмы делает отряды смелее.', icon: '🔥', value: 0.08, cost: 1, requires: null },
    { id: 'rage2', branch: 'rage', branchName: 'Ярость', rank: 2, name: 'Жажда крови', flavor: 'Чем больше чужих сект пало, тем громче зов.', icon: '🩸', value: 0.12, cost: 2, requires: 'rage1' },
    { id: 'rage3', branch: 'rage', branchName: 'Ярость', rank: 3, name: 'Гнев Пакта', flavor: 'Сам Пакт ведёт твои отряды в бой.', icon: '🛡', value: 0.20, cost: 3, requires: 'rage2' },
    { id: 'greed1', branch: 'greed', branchName: 'Алчность', rank: 1, name: 'Медная жила', flavor: 'Бездна щедра к тем, кто умеет брать.', icon: '💰', value: 0.05, cost: 1, requires: null },
    { id: 'greed2', branch: 'greed', branchName: 'Алчность', rank: 2, name: 'Золотой поток', flavor: 'Влияние течёт рекой в твою казну.', icon: '💵', value: 0.10, cost: 2, requires: 'greed1' },
    { id: 'greed3', branch: 'greed', branchName: 'Алчность', rank: 3, name: 'Сокровищница бездны', flavor: 'То, что попало сюда, уже никогда не вернётся.', icon: '👑', value: 0.18, cost: 3, requires: 'greed2' },
    { id: 'mystery1', branch: 'mystery', branchName: 'Тайна', rank: 1, name: 'Шёпот порогов', flavor: 'Стены стран начинают шептать твоё имя.', icon: '👁', value: 0.05, cost: 1, requires: null },
    { id: 'mystery2', branch: 'mystery', branchName: 'Тайна', rank: 2, name: 'Тропы тьмы', flavor: 'Твои люди проходят туда, где нет дверей.', icon: '🗝', value: 0.08, cost: 2, requires: 'mystery1' },
    { id: 'mystery3', branch: 'mystery', branchName: 'Тайна', rank: 3, name: 'Печать тайны', flavor: 'Ни одна сфера не укроется от взгляда бездны.', icon: '✨', value: 0.12, cost: 3, requires: 'mystery2' },
  ];
  DATA.ABYSS_BLESSING_BY_ID = {};
  DATA.ABYSS_BLESSINGS.forEach((b) => { DATA.ABYSS_BLESSING_BY_ID[b.id] = b; });

  DATA.ABYSS_FLOORS = [
    { index: 0, name: 'Врата шёпота', desc: 'Порог бездны. За дверью слышны голоса тех, кто уже не вернулся.', icon: '🚪', basePower: 10000, essenceCost: 1, baseReward: 150000, essenceReward: 2, trophyReward: 1 },
    { index: 1, name: 'Зал зеркал', desc: 'Тысяча отражений смотрит, как ты проходишь. Не всем отражениям это нравится.', icon: '🪞', basePower: 60000, essenceCost: 1, baseReward: 600000, essenceReward: 2, trophyReward: 1 },
    { index: 2, name: 'Пепельный мост', desc: 'Мост из пепла висит над пустотой. Каждый шаг осыпается за спиной.', icon: '🌉', basePower: 300000, essenceCost: 2, baseReward: 3000000, essenceReward: 3, trophyReward: 1 },
    { index: 3, name: 'Логово теней', desc: 'Тени здесь густые, как смола. Они тянут руки к каждому живому.', icon: '🌑', basePower: 1800000, essenceCost: 2, baseReward: 15000000, essenceReward: 3, trophyReward: 1 },
    { index: 4, name: 'Трон бездны', desc: 'Сердце испытания. Здесь тьма сидит на троне и ждёт, кто осмелится подойти.', icon: '👑', basePower: 10000000, essenceCost: 3, baseReward: 80000000, essenceReward: 5, trophyReward: 2 },
  ];

  DATA.FAMILIARS = [
    { id: 'imp', name: 'Бес', desc: 'Мелкий проказник шепчет слова прямо в уши. Каждый уровень даёт +10% к силе тапа.', icon: '😈', kind: 'tap', perLevel: 0.10, pay: 'essence', basePrice: 1, bonusTitle: 'к силе тапа' },
    { id: 'raven', name: 'Ворон', desc: 'Разносит слухи быстрее ветра. Каждый уровень даёт +5% к наградам событий.', icon: '🐦‍⬛', kind: 'events', perLevel: 0.05, pay: 'trophies', basePrice: 2, bonusTitle: 'к наградам событий' },
    { id: 'hound', name: 'Гончая', desc: 'Идёт по следу чужих сект без устали. Каждый уровень даёт +10% к силе рейдов.', icon: '🐕', kind: 'raid', perLevel: 0.10, pay: 'essence', basePrice: 1, bonusTitle: 'к силе рейдов' },
    { id: 'serpent', name: 'Змей', desc: 'Высасывает силу из разбитых алтарей. Каждый уровень даёт +15% к эссенции за разгром сект.', icon: '🐍', kind: 'essence', perLevel: 0.15, pay: 'essence', basePrice: 1, bonusTitle: 'к эссенции за разгром сект' },
    { id: 'cat', name: 'Кот', desc: 'Спит на сундуках и следит за порядком. Каждый уровень даёт +8% к доходу стран.', icon: '🐈‍⬛', kind: 'country', perLevel: 0.08, pay: 'trophies', basePrice: 2, bonusTitle: 'к доходу стран' },
    { id: 'owl', name: 'Сова', desc: 'Видит ересь раньше, чем она случится. Каждый уровень даёт +5% к шансу успеха дел инквизиции.', icon: '🦉', kind: 'inquisition', perLevel: 0.05, pay: 'trophies', basePrice: 2, bonusTitle: 'к шансу успеха дел инквизиции' },
  ];
  DATA.FAMILIAR_BY_ID = {};
  DATA.FAMILIARS.forEach((f) => { DATA.FAMILIAR_BY_ID[f.id] = f; });

  DATA.CRYPT_RECIPES = [
    { id: 'inquisitorSeal', name: 'Печать инквизитора', desc: 'Раскалённая печать, которой клеймят отряды перед рейдом.', icon: '🔏', bonusPerLevel: 0.10, bonusText: 'к силе рейдов', trophyCosts: [1, 2, 3], influenceCosts: [30000, 250000, 2000000], maxLevel: 3 },
    { id: 'preacherMirror', name: 'Зеркало проповедника', desc: 'В нём каждое слово отражается вдвое громче.', icon: '🪞', bonusPerLevel: 0.15, bonusText: 'к наградам всплесков', trophyCosts: [1, 2, 3], influenceCosts: [25000, 220000, 1800000], maxLevel: 3 },
    { id: 'legateBrand', name: 'Клеймо легата', desc: 'Знак наместника: чужие сферы поддаются быстрее.', icon: '🔑', bonusPerLevel: 0.10, bonusText: 'к эффективности операций в странах', trophyCosts: [1, 2, 3], influenceCosts: [35000, 300000, 2500000], maxLevel: 3 },
  ];
  DATA.CRYPT_BY_ID = {};
  DATA.CRYPT_RECIPES.forEach((r) => { DATA.CRYPT_BY_ID[r.id] = r; });

  DATA.MARKET_LOTS = [
    { id: 'bloodCandle', name: 'Кровавая свеча', desc: 'Разовый приток влияния: фиксированная награда и 45 секунд дохода.', icon: '🕯', pay: 'usdt', price: 150 },
    { id: 'terrorSeal', name: 'Печать изобилия', desc: '×2 ко всему доходу на 15 минут.', icon: '📈', pay: 'usdt', price: 400 },
    { id: 'trophyCrate', name: 'Ларец реликвий', desc: '+10% к текущей пастве и шанс 35% найти святыню для реликвария.', icon: '📦', pay: 'influence', price: 8000 },
    { id: 'darkExchange', name: 'Тёмный обмен', desc: 'USDT за влияние: разовый приток за 90 секунд дохода.', icon: '🔄', pay: 'influence', price: 4000 },
  ];
  DATA.MARKET_BY_ID = {};
  DATA.MARKET_LOTS.forEach((l) => { DATA.MARKET_BY_ID[l.id] = l; });

  DATA.TREASURY = { influencePerTrophy: 500000, trophiesPerEssence: 4, influencePerEssence: 10000000 };

  DATA.OMENS = [
    { id: 'bloodDawn', name: 'Кровавый рассвет', desc: 'Небо наливается кровью, и каждая проповедь приносит вдвое больше. Доход секты ×2 на 10 минут.', short: 'доход ×2 на 10 минут', icon: '🌅' },
    { id: 'abyssWhisper', name: 'Шёпот бездны', desc: 'Тьма шепчет на языке, которого нет, и в казну приходит USDT. Разовый приток 60 секунд дохода.', short: 'приток USDT', icon: '🌊' },
    { id: 'mapShadow', name: 'Тень на карте', desc: 'Тень накрывает города, и слова проповеди звучат вдвое громче. Сила проповедей ×2 на 10 минут.', short: 'сила проповедей ×2 на 10 минут', icon: '🗺' },
    { id: 'abyssHunger', name: 'Голод бездны', desc: 'Бездна требует добычи — и приводит в секту новых учеников: +10% к текущей пастве.', short: 'новые ученики', icon: '🛡' },
  ];
  DATA.OMEN_BY_ID = {};
  DATA.OMENS.forEach((o) => { DATA.OMEN_BY_ID[o.id] = o; });

  // ---------- Жертвенник: подношения и дары ----------
  DATA.SACRIFICE_RULES = {
    boostDuration: 15 * 60,
    permanentBonus: 0.05,
    multiplier: 2.0,
    usdtCostSeconds: 90,
    minUsdtCost: 20,
    followerCostShare: 0.05,
    minFollowerCost: 5,
    influenceCostSeconds: 120,
    minInfluenceCost: 250,
  };
  DATA.SACRIFICE_BOOSTS = [
    { id: 'incomePower', name: 'Тёмное изобилие', desc: '×2 ко всему доходу на 15 минут', icon: '📈' },
    { id: 'tapPower', name: 'Огненная проповедь', desc: '×2 к силе проповеди на 15 минут', icon: '🔥' },
    { id: 'followerIncome', name: 'Тёмный урожай', desc: '×2 к доходу учеников на 15 минут', icon: '👥' },
  ];
  DATA.SACRIFICE_BOOST_BY_ID = {};
  DATA.SACRIFICE_BOOSTS.forEach((b) => { DATA.SACRIFICE_BOOST_BY_ID[b.id] = b; });
  DATA.SACRIFICE_PERMANENTS = [
    { id: 'countryIncome', name: 'Земли Пакта', desc: '+5% к доходу стран навсегда', icon: '🗺' },
    { id: 'incomePower', name: 'Изобилие Пакта', desc: '+5% ко всему доходу навсегда', icon: '📈' },
    { id: 'followerIncome', name: 'Шёпот бездны', desc: '+5% к доходу учеников навсегда', icon: '🌙' },
  ];
  DATA.SACRIFICE_PERMANENT_BY_ID = {};
  DATA.SACRIFICE_PERMANENTS.forEach((p) => { DATA.SACRIFICE_PERMANENT_BY_ID[p.id] = p; });
  DATA.SACRIFICES = [
    { id: 'influence', name: 'Подношение влиянием', desc: 'Отдай часть казны Пакту — алтарь примет дар и ответит.', icon: '✨', costKind: 'influence', boostId: 'incomePower', permanentId: 'countryIncome' },
    { id: 'usdt', name: 'Подношение USDT', desc: 'Звонкая монета, сложенная у подножия алтаря.', icon: '💵', costKind: 'usdt', boostId: 'tapPower', permanentId: 'incomePower' },
    { id: 'followers', name: 'Подношение паствой', desc: 'Часть учеников остаётся у алтаря на ночную молитву.', icon: '👥', costKind: 'followers', boostId: 'followerIncome', permanentId: 'followerIncome' },
  ];
  DATA.SACRIFICE_BY_ID = {};
  DATA.SACRIFICES.forEach((s) => { DATA.SACRIFICE_BY_ID[s.id] = s; });

  DATA.SHRINES = [
    { id: 'tear', name: 'Слеза бездны', kind: 'income', kindTitle: 'к доходу', value: 0.06, dismantle: 2, glyph: ['...#...', '..#.#..', '..#.#..', '.#...#.', '.#...#.', '..#.#..', '...#...'] },
    { id: 'nail', name: 'Кровавый гвоздь', kind: 'raid', kindTitle: 'к силе проповеди', value: 0.08, dismantle: 2, glyph: ['..###..', '...#...', '...#...', '...#...', '...#...', '...#...', '..###..'] },
    { id: 'ash', name: 'Пепел мученика', kind: 'events', kindTitle: 'к наградам событий', value: 0.06, dismantle: 2, glyph: ['...#...', '..#.#..', '..###..', '.#####.', '.##.##.', '..###..', '...#...'] },
    { id: 'candle', name: 'Чёрная свеча', kind: 'income', kindTitle: 'к доходу', value: 0.04, dismantle: 2, glyph: ['...#...', '..#.#..', '..###..', '...#...', '...#...', '...#...', '..###..'] },
    { id: 'cross', name: 'Крест отступника', kind: 'income', kindTitle: 'к доходу', value: 0.08, dismantle: 3, glyph: ['...#...', '...#...', '...#...', '#######', '...#...', '...#...', '...#...'] },
    { id: 'chalice', name: 'Чаша пролитой крови', kind: 'raid', kindTitle: 'к силе проповеди', value: 0.10, dismantle: 3, glyph: ['#######', '.#####.', '..###..', '...#...', '...#...', '...#...', '..###..'] },
    { id: 'eye', name: 'Око святого', kind: 'inquisition', kindTitle: 'к шансу инквизиции', value: 0.05, dismantle: 2, glyph: ['.......', '..###..', '.#####.', '##.#.##', '.#####.', '..###..', '.......'] },
    { id: 'bell', name: 'Язык колокола', kind: 'events', kindTitle: 'к наградам событий', value: 0.08, dismantle: 3, glyph: ['...#...', '..###..', '..###..', '.#####.', '.#####.', '#######', '...#...'] },
    { id: 'crown', name: 'Терновый венец', kind: 'income', kindTitle: 'к доходу', value: 0.10, dismantle: 3, glyph: ['.......', '#.#.#.#', '.#####.', '#.#.#.#', '.#####.', '#.#.#.#', '.......'] },
    { id: 'key', name: 'Ключ от склепа', kind: 'raid', kindTitle: 'к силе проповеди', value: 0.12, dismantle: 3, glyph: ['..###..', '.#...#.', '.#...#.', '..###..', '...#...', '...#...', '..##...'] },
    { id: 'seal', name: 'Пепельная печать', kind: 'inquisition', kindTitle: 'к шансу инквизиции', value: 0.06, dismantle: 3, glyph: ['.#####.', '#######', '###.###', '##...##', '###.###', '#######', '.#####.'] },
    { id: 'halo', name: 'Ржавый нимб', kind: 'events', kindTitle: 'к наградам событий', value: 0.10, dismantle: 3, glyph: ['..###..', '.#...#.', '#.....#', '#.....#', '#.....#', '.#...#.', '..###..'] },
  ];
  DATA.SHRINE_BY_ID = {};
  DATA.SHRINES.forEach((s) => { DATA.SHRINE_BY_ID[s.id] = s; });

  DATA.UPGRADE_COSTS_SHRINE = [25000, 75000, 200000];
  DATA.SHRINE_MAX_LEVEL = 3;
  DATA.SHRINE_DISMANTLE_INFLUENCE_PER_POINT = 12000;

  DATA.MISSIONS = { maxActive: 3, costSeconds: 480, minCost: 400, baseDuration: 720, step: 120, maxSteps: 10, baseChance: 0.95, chanceStep: 0.75, minChance: 0.35, maxChance: 0.90, discount: 0.85, dropChance: 0.35, sphereRewardSegments: 1, sphereRewardCount: 2 };

  DATA.TEMPLE = { maxShields: 3, minInterval: 25 * 60, maxInterval: 45 * 60, penaltyDuration: 15 * 60, penaltyFactor: 0.5, trophyCost: 1, leaveChance: 0.5 };
  DATA.RELIQUARY_DROPS = { abyss: 0.5, inquisition: 0.3, omen: 0.35 };

  DATA.FESTIVALS = [
    { id: 0, name: 'Пост пепла', short: 'ПН', bonusText: '+50% к доходу стран', flavor: 'Пепел удобряет почву: страны мира приносят больше обычного.', icon: '🌫', kind: 'countryIncome', multiplier: 1.5, isFeast: false },
    { id: 1, name: 'День десятины', short: 'ВТ', bonusText: '+50% к доходу учеников', flavor: 'Каждый ученик несёт в казну больше, чем вчера.', icon: '％', kind: 'followerIncome', multiplier: 1.5, isFeast: true },
    { id: 2, name: 'Ночь свечей', short: 'СР', bonusText: '×2 к силе проповеди', flavor: 'Тьма отступает, и слова звучат вдвое громче.', icon: '🕯', kind: 'tapPower', multiplier: 2.0, isFeast: true },
    { id: 3, name: 'Великое бдение', short: 'ЧТ', bonusText: '×2 к ученикам в секунду', flavor: 'Секта не спит — и ряды её растут вдвое быстрее.', icon: '🌙', kind: 'followerRate', multiplier: 2.0, isFeast: true },
    { id: 4, name: 'Пламенная пятница', short: 'ПТ', bonusText: '×2 к силе проповеди', flavor: 'В этот день каждое слово звучит вдвое громче.', icon: '🔥', kind: 'raidPower', multiplier: 2.0, isFeast: false },
    { id: 5, name: 'Суббота пророков', short: 'СБ', bonusText: '×2 к наградам всплесков', flavor: 'Слухи и видения разлетаются вдвое быстрее.', icon: '📣', kind: 'eventReward', multiplier: 2.0, isFeast: true },
    { id: 6, name: 'Воскресенье Пакта', short: 'ВС', bonusText: '+50% ко всему доходу', flavor: 'День, когда вся секта празднует силу договора.', icon: '👑', kind: 'allIncome', multiplier: 1.5, isFeast: true },
  ];

  DATA.THEMES = [
    { id: 'crimsonPact', name: 'Багровый Пакт', tagline: 'Тьма, кровь и свечи — как всё начиналось.', unlockText: 'Доступна с начала', icon: '🔥',
      palette: { bg: '#08050d', panel: '#160c21', panelHi: '#241534', purple: '#57247a', red: '#c71629', redBright: '#fa4538', amber: '#faad2e', amberHi: '#ffdb7a', bone: '#f2e6d1', dim: '#9c8bab', glow: '#f23d33' } },
    { id: 'ashBone', name: 'Пепел и Кость', tagline: 'Пепел проповедей и кости старых богов.', unlockText: 'Откроется при 100К влияния или первом перерождении', icon: '🌫',
      palette: { bg: '#0b0b0d', panel: '#1b191d', panelHi: '#2a272d', purple: '#4d4754', red: '#8c3d24', redBright: '#de7838', amber: '#e0c285', amberHi: '#ffedc7', bone: '#ede6d4', dim: '#999187', glow: '#de7838' } },
    { id: 'venomSilk', name: 'Ядовитый Шёлк', tagline: 'Шёлк и яд: секта вплетается в мир.', unlockText: 'Откроется, когда под Пактом будет первая страна (или 3 страны начнут обращение)', icon: '🌿',
      palette: { bg: '#050d09', panel: '#0d1b12', panelHi: '#14291c', purple: '#22573b', red: '#29803d', redBright: '#6bdb5c', amber: '#d6c742', amberHi: '#faed85', bone: '#deedd4', dim: '#809e82', glow: '#6bdb5c' } },
    { id: 'frostObelisk', name: 'Ледяной Обелиск', tagline: 'Холод севера и кристальная воля.', unlockText: 'Откроется за 3 страны под Пактом или 5 военных трофеев', icon: '❄',
      palette: { bg: '#050810', panel: '#0d1422', panelHi: '#142033', purple: '#2b4c80', red: '#3870ad', redBright: '#80d1ff', amber: '#ccebff', amberHi: '#f2faff', bone: '#e0edfa', dim: '#8099b8', glow: '#80d1ff' } },
    { id: 'goldenHorde', name: 'Золотая Орда', tagline: 'Вся земля под Пактом в золоте и крови.', unlockText: 'Откроется за финал «Земля под Пактом» или 6 стран под Пактом', icon: '👑',
      palette: { bg: '#0d0903', panel: '#1d1408', panelHi: '#2f210d', purple: '#613f14', red: '#991e14', redBright: '#f25226', amber: '#f2b833', amberHi: '#ffe080', bone: '#f5e6bf', dim: '#a88f66', glow: '#f2b833' } },
    { id: 'bloodMoon', name: 'Кровавая Луна', tagline: 'Багровый диск над алтарём и серебро ночных обетов.', unlockText: 'Откроется при 5 странах под началом или 5М всего влияния', icon: '🌙',
      palette: { bg: '#080614', panel: '#161129', panelHi: '#241b41', purple: '#663894', red: '#b81438', redBright: '#ff4061', amber: '#d1adcc', amberHi: '#ffe6f5', bone: '#f2e8f5', dim: '#9485bd', glow: '#ff4061' } },
    { id: 'emberForge', name: 'Пламенная Кузня', tagline: 'Уголь, железо и жар, в котором куют волю Пакта.', unlockText: 'Откроется за 8 трофеев или 5 побед в рейдах', icon: '🔨',
      palette: { bg: '#0e0a08', panel: '#1f1610', panelHi: '#322217', purple: '#61361f', red: '#db4714', redBright: '#ff7a1f', amber: '#ffad2e', amberHi: '#ffe38a', bone: '#f5e3c9', dim: '#a38773', glow: '#ff7019' } },
    { id: 'abyssVoid', name: 'Бездна', tagline: 'Тысяча глаз в пустоте смотрит сквозь твоих верных.', unlockText: 'Откроется за 5 эссенции бездны, 3 этажа испытаний или пройденный цикл', icon: '👁',
      palette: { bg: '#06050d', panel: '#120d25', panelHi: '#201740', purple: '#6b2ead', red: '#851a94', redBright: '#db47f2', amber: '#6ba3f5', amberHi: '#b8e6ff', bone: '#e6e0ff', dim: '#8c85bd', glow: '#b85cff' } },
    { id: 'plagueGarden', name: 'Чумной Сад', tagline: 'Корни, мох и бледные свечи там, где жизнь гниёт во славу Пакта.', unlockText: 'Откроется при 15 людях в секте или 20М всего влияния', icon: '🌿',
      palette: { bg: '#080b07', panel: '#141910', panelHi: '#21291a', purple: '#525229', red: '#994d2e', redBright: '#c7db40', amber: '#e0d16b', amberHi: '#faf59e', bone: '#e6e6c7', dim: '#919e75', glow: '#c2e042' } },
    { id: 'sunkenTemple', name: 'Затонувший Храм', tagline: 'Жемчуг, кораллы и тишина затонувших алтарей.', unlockText: 'Откроется при 8 странах под началом', icon: '🌊',
      palette: { bg: '#040a10', panel: '#091621', panelHi: '#0f2633', purple: '#1a5773', red: '#1f7a85', redBright: '#4dccd6', amber: '#d1c794', amberHi: '#f5f0c7', bone: '#e0f2eb', dim: '#759ea8', glow: '#4dccd6' } },
  ];
  DATA.THEME_BY_ID = {};
  DATA.THEMES.forEach((t) => { DATA.THEME_BY_ID[t.id] = t; });

  DATA.EVENTS = [
    { title: 'Набег просмотров', body: 'Ролик ночной проповеди разлетелся по сети.', icon: '▶', choices: [
      { label: 'Закрепить пост', inf: 90, fol: { max: [60, 0.05] } },
      { label: 'Продать рекламное место', inf: 200, fol: { frac: -0.08 } },
    ] },
    { title: 'Псарня скептиков', body: 'Интернет-скептики роются в прошлом секты.', icon: '🙈', choices: [
      { label: 'Выступить с ответом', inf: 120, fol: { frac: -0.05 } },
      { label: 'Сделать вид, что не слышали', inf: -30, fol: { max: [90, 0.06] } },
    ] },
    { title: 'Буйство толпы', body: 'Толпа любопытных собралась у храма.', icon: '👥', choices: [
      { label: 'Открыть двери', inf: -45, fol: { max: [120, 0.10] } },
      { label: 'Запереться и молиться', inf: 75, fol: { max: [30, 0.02] } },
    ] },
    { title: 'Репортаж с телеканала', body: 'Телеканал снимает репортаж о «странной общине».', icon: '📹', choices: [
      { label: 'Дать интервью', inf: 240, fol: { frac: -0.06 } },
      { label: 'Откупиться от эфира', inf: -90, fol: { max: [60, 0.08] } },
    ] },
    { title: 'Чужой культ рядом', body: 'По соседству завёлся конкурирующий культ.', icon: '🔥', choices: [
      { label: 'Предать их алтарь огню', inf: 150, fol: { frac: -0.04 } },
      { label: 'Переманить паству', inf: -60, fol: { max: [100, 0.09] } },
    ] },
    { title: 'Скандал со звездой', body: 'Знаменитость заметили выходящей из храма.', icon: '⭐', choices: [
      { label: 'Устроить шоу для прессы', inf: 300, fol: { max: [80, 0.08] } },
      { label: 'Скрыть всё', inf: 60, fol: { frac: -0.02 } },
    ] },
    { title: 'Вирусный ролик', body: 'Кто-то снял ваш обряд на телефон.', icon: '⚡', choices: [
      { label: 'Подлить масла в огонь', inf: 180, fol: { max: [140, 0.12] } },
      { label: 'Требовать удаления', inf: -25, fol: { max: [30, 0.02] } },
    ] },
    { title: 'Утечка архива', body: 'Кто-то выложил внутренние документы секты.', icon: '📄', choices: [
      { label: 'Отрицать всё', inf: 100, fol: { frac: -0.05 } },
      { label: 'Покаяться публично', inf: -40, fol: { max: [80, 0.07] } },
    ] },
  ];

  // ---------- Строения секты (перенос с iOS) ----------
  DATA.BUILDINGS = [
    { id: 'refectory', name: 'Трапезная', flavor: 'Длинные столы и общая молитва перед каждой миской.', icon: '🍲',
      effect: 'followerIncome', bonus: 0.05, cost: 2500, phaseHours: [3.75, 3.75, 3.75, 3.75], peopleLimitAfter: 300,
      glyph: ['...........', '.....#.....', '....###....', '...#####...', '..#######..', '.#########.', '###########', '#.#.#.#.#.#', '###########', '#.#.#.#.#.#', '###########'] },
    { id: 'dormitory', name: 'Общежитие', flavor: 'Койки в три яруса — зато свои, не на улице.', icon: '🛏',
      effect: 'followerRate', bonus: 0.08, cost: 6000, phaseHours: [3.75, 5, 5, 6.25], peopleLimitAfter: 450,
      glyph: ['...........', '...........', '.#########.', '###########', '##.#.#.#.##', '###########', '##.#.#.#.##', '###########', '##.#.#.#.##', '###########', '###########'] },
    { id: 'scriptorium', name: 'Скрипторий', flavor: 'Переписчики трудятся ночами, чтобы слова Пакта звучали громче.', icon: '📚',
      effect: 'mediaIncome', bonus: 0.08, cost: 15000, phaseHours: [5, 5, 5, 5, 5], peopleLimitAfter: 700,
      glyph: ['.....#.....', '....###....', '.....#.....', '..#######..', '.#########.', '###########', '##.......##', '###.###.###', '##.......##', '###########', '###########'] },
    { id: 'seminary', name: 'Семинария', flavor: 'Здесь учат проповедовать так, чтобы не оставалось сомнений.', icon: '🎓',
      effect: 'tap', bonus: 0.06, cost: 40000, phaseHours: [5, 6.25, 6.25, 7.5], peopleLimitAfter: 1000,
      glyph: ['.....#.....', '....###....', '...#####...', '..#######..', '.#########.', '###########', '##.#.#.#.##', '###########', '##.#.#.#.##', '###########', '###########'] },
    { id: 'bellTower', name: 'Колокольня', flavor: 'Её звон слышен даже тем, кто ещё не знает о Пакте.', icon: '🔔',
      effect: 'eventReward', bonus: 0.08, cost: 100000, phaseHours: [5, 5, 5, 5, 5], peopleLimitAfter: 1400,
      glyph: ['.....#.....', '....###....', '...#.#.#...', '....###....', '....###....', '...#####...', '....###....', '....###....', '....###....', '...#####...', '###########'] },
    { id: 'chapel', name: 'Часовня', flavor: 'Скромный алтарь для чужих земель, где ещё не ступала твоя тень.', icon: '⛪',
      effect: 'countryIncome', bonus: 0.08, cost: 250000, phaseHours: [5, 6.25, 6.25, 6.25, 6.25], peopleLimitAfter: 1900,
      glyph: ['.....#.....', '.....#.....', '....###....', '...#####...', '..#######..', '.#########.', '###########', '###.#.#.###', '###########', '###.#.#.###', '###########'] },
    { id: 'dungeons', name: 'Сокровищница', flavor: 'Толстые стены, крепкие двери и очень тихие коридоры.', icon: '🕳',
      effect: 'raidPower', bonus: 0.10, cost: 350000, phaseHours: [5, 7.5, 7.5, 7.5, 7.5], peopleLimitAfter: 2400,
      glyph: ['...........', '...........', '...........', '###########', '#.........#', '#..#####..#', '#.##...##.#', '#.#.....#.#', '#.#.....#.#', '#.#.....#.#', '###########'] },
    { id: 'citadel', name: 'Цитадель', flavor: 'Последний оплот Пакта, венец всех прошлых строек.', icon: '🏰',
      effect: 'income', bonus: 0.08, cost: 900000, phaseHours: [7.5, 7.5, 7.5, 7.5, 7.5, 7.5], peopleLimitAfter: 3000,
      glyph: ['#.#.#.#.#.#', '###########', '##.......##', '##.#.#.#.##', '###########', '#####.#####', '#####.#####', '#####.#.###', '#####.#.###', '###########', '###########'] },
  ];
  DATA.BUILDING_BY_ID = {};
  DATA.BUILDINGS.forEach((b) => {
    b.phases = b.phaseHours.length;
    b.totalDuration = b.phaseHours.reduce((a, h) => a + h * 3600, 0);
    b.phaseDurations = b.phaseHours.map((h) => h * 3600);
    DATA.BUILDING_BY_ID[b.id] = b;
  });
  DATA.SECT_BASE_PEOPLE_LIMIT = 10;
  DATA.SECT_MAX_PEOPLE = 10;
  DATA.PERSON_STAGES = ['Послушник', 'Служник', 'Чтец', 'Жрец', 'Проповедник', 'Настоятель', 'Епископ', 'Иерарх', 'Избранник Пакта', 'Голос Пакта'];

  DATA.BUILDING_EFFECT_TEXT = {
    followerIncome: (v) => '+' + Math.round(v * 100) + '% к доходу учеников',
    followerRate: (v) => '+' + Math.round(v * 100) + '% к притоку учеников',
    mediaIncome: (v) => '+' + Math.round(v * 100) + '% к доходу СМИ',
    tap: (v) => '+' + Math.round(v * 100) + '% к силе проповеди',
    eventReward: (v) => '+' + Math.round(v * 100) + '% к наградам событий',
    countryIncome: (v) => '+' + Math.round(v * 100) + '% к доходу стран',
    raidPower: (v) => '+' + Math.round(v * 100) + '% к силе проповеди',
    income: (v) => '+' + Math.round(v * 100) + '% ко всему доходу',
  };

  // ---------- Структуры филиалов ----------
  DATA.BRANCH_STRUCTURES = [
    { id: 'parish', name: 'Приход', flavor: 'Молельный дом, где каждого прихожанина знают по имени.', icon: '🔥', maxLevel: 5,
      levelDurations: [2400, 4800, 9600, 19200, 28800], costFactor: 0.60, costGrowth: 1.75,
      effect: { type: 'branchIncome', value: 0.10 }, effectText: (v) => '+' + Math.round(v * 100) + '% к доходу страны за уровень' },
    { id: 'printing', name: 'Типография', flavor: 'Печатный станок не устаёт и не задаёт вопросов.', icon: '📄', maxLevel: 4,
      levelDurations: [3840, 7680, 14400, 28800], costFactor: 0.70, costGrowth: 1.80,
      effect: { type: 'sphere', sphere: 'media', value: 0.02 }, effectText: (v) => '+' + (v * 100).toFixed(1).replace('.', ',') + '% к бонусу сферы «СМИ» за уровень' },
    { id: 'radio', name: 'Радиостанция', flavor: 'Голос Пакта звучит в каждом доме, даже выключенном.', icon: '📻', maxLevel: 4,
      levelDurations: [4800, 9600, 21600, 43200], costFactor: 0.80, costGrowth: 1.80,
      effect: { type: 'sphere', sphere: 'faith', value: 0.02 }, effectText: (v) => '+' + (v * 100).toFixed(1).replace('.', ',') + '% к бонусу сферы «Вера» за уровень' },
    { id: 'school', name: 'Школа', flavor: 'Детей учат молиться раньше, чем говорить.', icon: '🎓', maxLevel: 5,
      levelDurations: [2880, 5760, 12000, 24000, 43200], costFactor: 0.75, costGrowth: 1.75,
      effect: { type: 'followers', value: 0.05 }, effectText: (v) => '+' + Math.round(v * 100) + '% к притоку учеников за уровень' },
    { id: 'shelter', name: 'Странноприимный дом', flavor: 'Тёплая крыша и общий стол для каждого путника, идущего к алтарю.', icon: '🏠', maxLevel: 3,
      levelDurations: [7200, 14400, 28800], costFactor: 0.90, costGrowth: 1.90,
      effect: { type: 'followers', value: 0.05 }, effectText: (v) => '+' + Math.round(v * 100) + '% к притоку учеников за уровень' },
  ];
  DATA.BRANCH_STRUCTURE_BY_ID = {};
  DATA.BRANCH_STRUCTURES.forEach((s) => { DATA.BRANCH_STRUCTURE_BY_ID[s.id] = s; });

  // ---------- Переработанные рейды: наборы операций целей ----------
  // [opId, unlock, overrides]
  DATA.RAID_TARGET_OPS = {
    ashChoir: [
      ['raid', 'always', { costFactor: 0.08, difficulty: 0.95, cooldown: 25, power: 0.09, loot: 0.010 }],
      ['arson', 'always', { costFactor: 0.05, difficulty: 0.90, cooldown: 30, power: 0.05, morale: 8, loot: 0.007 }],
      ['indoctrinate', 'always', { costFactor: 0.12, difficulty: 1.05, cooldown: 45, followers: 0.06, morale: 10 }],
      ['archives', 'after:arson:1', { costFactor: 0.10, difficulty: 0.95, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1 }],
      ['bribe', 'stage:1', { costFactor: 0.06, difficulty: 0.60, cooldown: 35, power: 0.04, morale: 7, loot: 0.009 }],
      ['blackPR', 'faith:0.80', { costFactor: 0.07, difficulty: 0.80, cooldown: 40, power: 0.03, reputation: 22, loot: 0.008 }],
      ['crusade', 'stage:2', { costFactor: 0.46, difficulty: 1.90, cooldown: 260, power: 0.23, morale: 12, loot: 0.030, trophy: 1, essence: 1 }],
    ],
    goldenCandle: [
      ['raid', 'always', { costFactor: 0.08, difficulty: 1.00, cooldown: 20, power: 0.08, loot: 0.010 }],
      ['bribe', 'always', { costFactor: 0.05, difficulty: 0.55, cooldown: 35, power: 0.04, morale: 5, loot: 0.009 }],
      ['blackPR', 'always', { costFactor: 0.065, difficulty: 0.80, cooldown: 40, power: 0.03, reputation: 18, loot: 0.008 }],
      ['purge', 'after:bribe:1', { costFactor: 0.16, difficulty: 1.30, cooldown: 55, power: 0.03, followers: 0.22, loot: 0.006 }],
      ['arson', 'stage:1', { costFactor: 0.05, difficulty: 0.75, cooldown: 30, power: 0.06, morale: 12, loot: 0.008 }],
      ['archives', 'stage:1', { costFactor: 0.10, difficulty: 0.90, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1 }],
      ['espionage', 'after:blackPR:1', { costFactor: 0.03, difficulty: 0.40, cooldown: 25, power: 0.02, loot: 0.020 }],
      ['crusade', 'stage:2', { costFactor: 0.50, difficulty: 1.95, cooldown: 300, power: 0.24, morale: 15, loot: 0.030, trophy: 1, essence: 1 }],
    ],
    hollowFaces: [
      ['espionage', 'always', { costFactor: 0.03, difficulty: 0.45, cooldown: 25, power: 0.02, loot: 0.020 }],
      ['archives', 'always', { costFactor: 0.10, difficulty: 0.95, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1 }],
      ['raid', 'always', { costFactor: 0.08, difficulty: 1.00, cooldown: 20, power: 0.08, loot: 0.010 }],
      ['blackPR', 'after:espionage:1', { costFactor: 0.07, difficulty: 0.85, cooldown: 40, power: 0.03, reputation: 20, loot: 0.008 }],
      ['exposure', 'after:espionage:2', { costFactor: 0.15, difficulty: 1.15, cooldown: 110, power: 0.08, morale: 10, reputation: 30, loot: 0.008, essence: 1 }],
      ['indoctrinate', 'stage:1', { costFactor: 0.12, difficulty: 1.05, cooldown: 50, followers: 0.06, morale: 8 }],
      ['crusade', 'stage:2', { costFactor: 0.48, difficulty: 1.85, cooldown: 280, power: 0.24, morale: 14, loot: 0.030, trophy: 1, essence: 1 }],
    ],
    ironHeel: [
      ['raid', 'always', { costFactor: 0.07, difficulty: 0.95, cooldown: 22, power: 0.08, loot: 0.010 }],
      ['purge', 'always', { costFactor: 0.17, difficulty: 1.30, cooldown: 55, power: 0.03, followers: 0.22, loot: 0.006 }],
      ['espionage', 'always', { costFactor: 0.035, difficulty: 0.50, cooldown: 25, power: 0.02, loot: 0.022 }],
      ['blackPR', 'after:espionage:1', { costFactor: 0.07, difficulty: 0.90, cooldown: 40, power: 0.035, reputation: 22, loot: 0.008 }],
      ['archives', 'after:raid:1', { costFactor: 0.10, difficulty: 1.00, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1 }],
      ['bribe', 'stage:1', { costFactor: 0.07, difficulty: 0.75, cooldown: 35, power: 0.035, morale: 8, loot: 0.009 }],
      ['crusade', 'archives:2', { costFactor: 0.50, difficulty: 2.05, cooldown: 300, power: 0.22, morale: 14, loot: 0.030, trophy: 1, essence: 1 }],
    ],
    quietOffice: [
      ['raid', 'always', { costFactor: 0.08, difficulty: 1.00, cooldown: 20, power: 0.08, loot: 0.010 }],
      ['espionage', 'always', { costFactor: 0.03, difficulty: 0.45, cooldown: 25, power: 0.02, loot: 0.020 }],
      ['bribe', 'always', { costFactor: 0.05, difficulty: 0.60, cooldown: 35, power: 0.04, morale: 6, loot: 0.009 }],
      ['blackPR', 'after:espionage:1', { costFactor: 0.065, difficulty: 0.80, cooldown: 40, power: 0.035, reputation: 20, loot: 0.008 }],
      ['purge', 'stage:1', { costFactor: 0.18, difficulty: 1.35, cooldown: 60, power: 0.03, followers: 0.24, loot: 0.006 }],
      ['exposure', 'followers:0.60', { costFactor: 0.14, difficulty: 1.20, cooldown: 110, power: 0.08, morale: 10, reputation: 32, loot: 0.008, essence: 1 }],
      ['archives', 'stage:1', { costFactor: 0.10, difficulty: 1.00, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1 }],
      ['crusade', 'stage:2', { costFactor: 0.50, difficulty: 2.00, cooldown: 300, power: 0.24, morale: 15, loot: 0.030, trophy: 1, essence: 1 }],
    ],
    lastBreath: [
      ['indoctrinate', 'always', { costFactor: 0.12, difficulty: 1.05, cooldown: 45, followers: 0.06, morale: 9 }],
      ['relicTheft', 'always', { costFactor: 0.18, difficulty: 1.35, cooldown: 80, power: 0.02, archives: 1, loot: 0.021, trophy: 1 }],
      ['raid', 'always', { costFactor: 0.08, difficulty: 1.00, cooldown: 20, power: 0.08, loot: 0.010 }],
      ['exposure', 'after:indoctrinate:1', { costFactor: 0.14, difficulty: 1.25, cooldown: 115, power: 0.07, morale: 12, reputation: 28, loot: 0.008, essence: 1 }],
      ['archives', 'stage:1', { costFactor: 0.10, difficulty: 0.95, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1 }],
      ['blackPR', 'faith:0.65', { costFactor: 0.07, difficulty: 0.90, cooldown: 40, power: 0.03, reputation: 20, loot: 0.008 }],
      ['crusade', 'stage:2', { costFactor: 0.52, difficulty: 2.10, cooldown: 320, power: 0.26, morale: 16, loot: 0.032, trophy: 1, essence: 1 }],
    ],
    wellOfEyes: [
      ['espionage', 'always', { costFactor: 0.03, difficulty: 0.45, cooldown: 25, power: 0.02, loot: 0.020 }],
      ['raid', 'always', { costFactor: 0.08, difficulty: 1.00, cooldown: 20, power: 0.08, loot: 0.010 }],
      ['arson', 'always', { costFactor: 0.05, difficulty: 0.80, cooldown: 30, power: 0.06, morale: 12, loot: 0.008 }],
      ['purge', 'always', { costFactor: 0.17, difficulty: 1.30, cooldown: 60, power: 0.03, followers: 0.22, loot: 0.006 }],
      ['blackPR', 'after:espionage:1', { costFactor: 0.07, difficulty: 0.85, cooldown: 40, power: 0.03, reputation: 20, loot: 0.008 }],
      ['exposure', 'after:blackPR:1', { costFactor: 0.15, difficulty: 1.25, cooldown: 120, power: 0.075, morale: 10, reputation: 30, loot: 0.008, essence: 1 }],
      ['archives', 'stage:1', { costFactor: 0.10, difficulty: 1.00, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1 }],
      ['crusade', 'power:0.45', { costFactor: 0.50, difficulty: 2.00, cooldown: 300, power: 0.25, morale: 15, loot: 0.030, trophy: 1, essence: 1 }],
    ],
    northHammer: [
      ['raid', 'always', { costFactor: 0.07, difficulty: 0.95, cooldown: 22, power: 0.08, loot: 0.010 }],
      ['purge', 'always', { costFactor: 0.17, difficulty: 1.30, cooldown: 55, power: 0.03, followers: 0.22, loot: 0.006 }],
      ['bribe', 'always', { costFactor: 0.055, difficulty: 0.65, cooldown: 35, power: 0.04, morale: 6, loot: 0.009 }],
      ['indoctrinate', 'after:bribe:1', { costFactor: 0.12, difficulty: 1.05, cooldown: 50, followers: 0.06, morale: 9 }],
      ['archives', 'after:raid:1', { costFactor: 0.10, difficulty: 1.00, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1 }],
      ['espionage', 'stage:1', { costFactor: 0.035, difficulty: 0.55, cooldown: 25, power: 0.02, loot: 0.022 }],
      ['crusade', 'stage:2', { costFactor: 0.50, difficulty: 2.05, cooldown: 300, power: 0.23, morale: 15, loot: 0.030, trophy: 1, essence: 1 }],
    ],
    blackSun: [
      ['archives', 'always', { costFactor: 0.10, difficulty: 0.95, cooldown: 45, power: 0.02, archives: 1, loot: 0.006, essence: 1 }],
      ['relicTheft', 'always', { costFactor: 0.18, difficulty: 1.35, cooldown: 80, power: 0.02, archives: 1, loot: 0.021, trophy: 1 }],
      ['espionage', 'always', { costFactor: 0.03, difficulty: 0.45, cooldown: 25, power: 0.02, loot: 0.020 }],
      ['raid', 'always', { costFactor: 0.08, difficulty: 1.00, cooldown: 20, power: 0.08, loot: 0.010 }],
      ['exposure', 'archives:2', { costFactor: 0.15, difficulty: 1.25, cooldown: 120, power: 0.075, morale: 10, reputation: 30, loot: 0.008, essence: 1 }],
      ['blackPR', 'after:exposure:1', { costFactor: 0.07, difficulty: 0.90, cooldown: 40, power: 0.03, reputation: 20, loot: 0.008 }],
      ['indoctrinate', 'stage:1', { costFactor: 0.12, difficulty: 1.05, cooldown: 50, followers: 0.06, morale: 9 }],
      ['crusade', 'stage:2', { costFactor: 0.52, difficulty: 2.10, cooldown: 320, power: 0.26, morale: 15, loot: 0.032, trophy: 1, essence: 1 }],
    ],
  };

  DATA.RAID_COUNTERMEASURES = {
    ashChoir: { text: 'Хор поёт громче: пепел сплачивает паству', power: 0.02, morale: 8 },
    goldenCandle: { text: 'Общество списывает убытки и докупает веру', power: 0.025, reputation: 12 },
    hollowFaces: { text: 'Труппа меняет личины, заметая следы', power: 0.02, reputation: 10 },
    ironHeel: { text: 'Дружина смыкает щиты и отбрасывает налётчиков', power: 0.03, followers: 0.03 },
    quietOffice: { text: 'Контора переписывает счета и прячет концы', morale: 6, reputation: 12 },
    lastBreath: { text: 'Часовня собирает последние вздохи, вера крепнет', followers: 0.02, morale: 10 },
    wellOfEyes: { text: 'Колодец закрывает глаза, соглядатаев не нашли', power: 0.025, reputation: 8 },
    northHammer: { text: 'Дружины уходят в стужу, заметая следы', power: 0.03, morale: 6 },
    blackSun: { text: 'Пророк объявляет затмение, секта сплачивается', power: 0.02, morale: 10 },
  };

  // ---------- Досье: слабости сект (раскрываются осведомителями) ----------
  DATA.DOSSIER = [
    { targetID: 'mainRival', weaknesses: [
      { id: 'mr1', title: 'Проповедует на площадях', effect: '+50% к пропаганде вглубь секты', op: 'indoctrinate' },
      { id: 'mr2', title: 'Держит летописи в скитах', effect: '+50% к сжиганию архивов', op: 'archives' },
      { id: 'mr3', title: 'Вожди падки на золото', effect: '+50% к подкупу жрецов', op: 'bribe' },
    ] },
    { targetID: 'ashChoir', weaknesses: [
      { id: 'ac1', title: 'Проповедуют за медяк', effect: '+50% к подкупу жрецов', op: 'bribe' },
      { id: 'ac2', title: 'Боятся чужой молвы', effect: '+50% к пропаганде о вреде в СМИ', op: 'blackPR' },
      { id: 'ac3', title: 'Пепел хранит их тайны', effect: '+50% к сжиганию архивов', op: 'archives' },
    ] },
    { targetID: 'goldenCandle', weaknesses: [
      { id: 'gc1', title: 'Жрецы любят роскошь', effect: '+50% к истреблению', op: 'purge' },
      { id: 'gc2', title: 'Свечные лавки из дерева', effect: '+50% к поджогу убежища', op: 'arson' },
      { id: 'gc3', title: 'Всё записано в приходные книги', effect: '+50% к сжиганию архивов', op: 'archives' },
    ] },
    { targetID: 'hollowFaces', weaknesses: [
      { id: 'hf1', title: 'Старые роли хранятся в архивах', effect: '+50% к сжиганию архивов', op: 'archives' },
      { id: 'hf2', title: 'Не выдерживают прямого штурма', effect: '+50% к крестовому походу', op: 'crusade' },
      { id: 'hf3', title: 'Труппа зависит от слухов', effect: '+50% к чёрному пиару', op: 'blackPR' },
    ] },
    { targetID: 'ironHeel', weaknesses: [
      { id: 'ih1', title: 'Воеводы скрывают планы в шатрах', effect: '+50% к шпионажу', op: 'espionage' },
      { id: 'ih2', title: 'Боятся дурной славы', effect: '+50% к чёрному пиару', op: 'blackPR' },
      { id: 'ih3', title: 'Летописи походов хранятся в шатрах', effect: '+50% к сжиганию архивов', op: 'archives' },
    ] },
    { targetID: 'quietOffice', weaknesses: [
      { id: 'qo1', title: 'Писцы не умеют держать оружие', effect: '+50% к истреблению', op: 'purge' },
      { id: 'qo2', title: 'Боятся публичного разоблачения', effect: '+50% к публичному разоблачению', op: 'exposure' },
      { id: 'qo3', title: 'Вся бухгалтерия в архивах', effect: '+50% к сжиганию архивов', op: 'archives' },
    ] },
    { targetID: 'lastBreath', weaknesses: [
      { id: 'lb1', title: 'Реликвии лежат на виду', effect: '+50% к похищению реликвии', op: 'relicTheft' },
      { id: 'lb2', title: 'Летописи часовни не защищены', effect: '+50% к сжиганию архивов', op: 'archives' },
      { id: 'lb3', title: 'Вера держится на страхе смерти', effect: '+50% к пропаганде вглубь секты', op: 'indoctrinate' },
    ] },
    { targetID: 'wellOfEyes', weaknesses: [
      { id: 'we1', title: 'Колодец боится огня', effect: '+50% к поджогу убежища', op: 'arson' },
      { id: 'we2', title: 'Слепые служители без охраны', effect: '+50% к истреблению', op: 'purge' },
      { id: 'we3', title: 'Питаются чужими слухами', effect: '+50% к чёрному пиару', op: 'blackPR' },
    ] },
    { targetID: 'northHammer', weaknesses: [
      { id: 'nh1', title: 'Вожди падки на золото', effect: '+50% к подкупу жрецов', op: 'bribe' },
      { id: 'nh2', title: 'Дружинники сомневаются в стуже', effect: '+50% к пропаганде вглубь секты', op: 'indoctrinate' },
      { id: 'nh3', title: 'Хроники походов вырезаны на досках', effect: '+50% к сжиганию архивов', op: 'archives' },
    ] },
    { targetID: 'blackSun', weaknesses: [
      { id: 'bs1', title: 'Реликвии собраны в одном месте', effect: '+50% к похищению реликвии', op: 'relicTheft' },
      { id: 'bs2', title: 'Шпионы уже внутри храма', effect: '+50% к шпионажу', op: 'espionage' },
      { id: 'bs3', title: 'Пророчества записаны в свитках', effect: '+50% к сжиганию архивов', op: 'archives' },
    ] },
  ];
  DATA.DOSSIER_BY_TARGET = {};
  DATA.DOSSIER.forEach((d) => { DATA.DOSSIER_BY_TARGET[d.targetID] = d; });

  // ---------- Графическая структура тем (форма панелей, узор, разделители, частицы) ----------
  DATA.THEME_STRUCTURE = {
    crimsonPact: { corner: 'gothic', pattern: 'ritual', divider: 'emberLine', particle: 'drops', tracking: 2.2,
      summary: 'Скошенные готические рамки, свечные метки по углам и ровные разделители.' },
    ashBone: { corner: 'bone', pattern: 'ash', divider: 'ashDots', particle: 'snow', tracking: 1.6,
      summary: 'Ступенчатые костяные рамки, пепельные штрихи и пунктирные линии.' },
    venomSilk: { corner: 'silk', pattern: 'silk', divider: 'vine', particle: 'pollen', tracking: 2.9,
      summary: 'Листовидные панели, лозы по углам и волнистые шёлковые разделители.' },
    frostObelisk: { corner: 'crystal', pattern: 'frost', divider: 'icicle', particle: 'snow', tracking: 2.0,
      summary: 'Гранёные кристаллические панели, ледяная сетка и зубчатые разделители.' },
    goldenHorde: { corner: 'banner', pattern: 'horde', divider: 'zigzag', particle: 'dust', tracking: 2.5,
      summary: 'Резные знамёна с выемками, орнаментальные ленты и зигзаг-разделители.' },
    bloodMoon: { corner: 'arch', pattern: 'moon', divider: 'moonArc', particle: 'motes', tracking: 2.7,
      summary: 'Арочные панели, серпы в углах и дуги-разделители.' },
    emberForge: { corner: 'plate', pattern: 'forge', divider: 'gearBar', particle: 'embers', tracking: 1.3,
      summary: 'Клёпаные плиты, кирпичный узор и заклёпки по краям.' },
    abyssVoid: { corner: 'portal', pattern: 'abyss', divider: 'tentacle', particle: 'abyss', tracking: 2.6,
      summary: 'Вогнутые порталы, щупальца с глазами и живые разделители.' },
    plagueGarden: { corner: 'organic', pattern: 'garden', divider: 'twig', particle: 'garden', tracking: 1.8,
      summary: 'Округлые живые панели, побеги по углам и ветвистые линии.' },
    sunkenTemple: { corner: 'wave', pattern: 'tide', divider: 'wave', particle: 'bubbles', tracking: 2.3,
      summary: 'Панели с волнистым низом, кораллы, пузыри и волновые разделители.' },
  };

  // ---------- Великие соборы мира ----------
  DATA.CATHEDRALS = [
    { countryID: 'russia', name: 'Собор Пепла', flavor: 'Первый собор Пакта, сложенный из пепла старых церквей.', effect: 'income', bonusPerStage: 0.10, stages: 5, icon: '⛪' },
    { countryID: 'germany', name: 'Собор Железа', flavor: 'Его шпили собраны из бронированных балок — и молчат о том, что видели.', effect: 'raidPower', bonusPerStage: 0.10, stages: 5, icon: '⛪' },
    { countryID: 'france', name: 'Хрустальный алтарь', flavor: 'Сквозь его витражи сферы влияния видны насквозь.', effect: 'sphereEfficiency', bonusPerStage: 0.05, stages: 5, icon: '⛪' },
    { countryID: 'uk', name: 'Собор Тумана', flavor: 'Его колокола слышны только тем, кто уже в секте.', effect: 'income', bonusPerStage: 0.10, stages: 5, icon: '⛪' },
    { countryID: 'italy', name: 'Мраморный алтарь', flavor: 'Мрамор здесь старше веры, но уже служит Пакту.', effect: 'sphereEfficiency', bonusPerStage: 0.05, stages: 5, icon: '⛪' },
    { countryID: 'usa', name: 'Звёздный собор', flavor: 'Небоскрёб веры, освещённый собственными прожекторами.', effect: 'raidPower', bonusPerStage: 0.10, stages: 5, icon: '⛪' },
    { countryID: 'brazil', name: 'Собор Пламени', flavor: 'Его факелы не гаснут даже во время карнавала.', effect: 'income', bonusPerStage: 0.10, stages: 5, icon: '⛪' },
    { countryID: 'turkey', name: 'Собор Двух Лун', flavor: 'На двух куполах — две луны, и обе смотрят на запад.', effect: 'raidPower', bonusPerStage: 0.10, stages: 5, icon: '⛪' },
    { countryID: 'egypt', name: 'Пирамида Пакта', flavor: 'Древняя форма, новая вера. Камни помнят больше, чем жрецы.', effect: 'sphereEfficiency', bonusPerStage: 0.05, stages: 5, icon: '⛪' },
    { countryID: 'india', name: 'Собор Тысячи Рук', flavor: 'Каждая рука держит свечу, и ни одна не дрогнет.', effect: 'income', bonusPerStage: 0.10, stages: 5, icon: '⛪' },
    { countryID: 'china', name: 'Нефритовый собор', flavor: 'Зелёный камень, в котором отражается чужая армия.', effect: 'raidPower', bonusPerStage: 0.10, stages: 5, icon: '⛪' },
    { countryID: 'japan', name: 'Храм Восходящего Пепла', flavor: 'Восходит не солнце — восходит пепел проповедей.', effect: 'sphereEfficiency', bonusPerStage: 0.05, stages: 5, icon: '⛪' },
    { countryID: 'australia', name: 'Собор Последнего Берега', flavor: 'Венец Пакта на краю земли, где ещё слышны чужие боги.', effect: 'income', bonusPerStage: 0.10, stages: 5, icon: '⛪' },
  ];
  DATA.CATHEDRAL_BY_ID = {};
  DATA.CATHEDRALS.forEach((c) => { DATA.CATHEDRAL_BY_ID[c.countryID] = c; });
  DATA.CATHEDRAL_GLYPH = [
    '.....#.....',
    '....###....',
    '.....#.....',
    '....###....',
    '...#####...',
    '..#######..',
    '.#########.',
    '###########',
    '##.#.#.#.##',
    '###########',
    '###########',
  ];
  DATA.CATHEDRAL_BASE_SECONDS = 2700;

  // ---------- Паломничество к соборам ----------
  DATA.PILGRIMAGE = {
    maxActive: 3,
    baseDuration: 180,
    durationStep: 30,
    maxDuration: 600,
    usdtRewardSeconds: 2.5,
    rewardFixedSeconds: 30,
    rewardMaxIncomeSeconds: 20,
    costSecondsDivisor: 40,
    minCost: 15,
  };

  // ---------- Ордена служителей ----------
  DATA.ORDERS = [
    { id: 'inquisitors', name: 'Инквизиторы', desc: 'Их пламенные речи зажигают паству быстрее любого алтаря.', icon: '🔥',
      bonusPerLevel: 0.10, bonusText: 'к силе проповеди', baseCost: 1500, growth: 1.40, maxLevel: 5, membersPerLevel: 25,
      glyph: ['#########', '###bbb###', '####b####', '###bbb###', '#########', '.#######.', '..#####..', '...###...', '....#....'] },
    { id: 'missionaries', name: 'Миссионеры', desc: 'Обращают кварталы быстрее, чем ты успеваешь считать.', icon: '👥',
      bonusPerLevel: 0.15, bonusText: 'к ученикам в секунду', baseCost: 2200, growth: 1.40, maxLevel: 5, membersPerLevel: 25,
      glyph: ['.........', '.#######.', '.#.....#.', '.#.###.#.', '.#.#b#.#.', '.#.###.#.', '.#.....#.', '.#######.', '.........'] },
    { id: 'preachers', name: 'Проповедники', desc: 'Их голос звучит громче, чем у самого алтаря.', icon: '🔥',
      bonusPerLevel: 0.08, bonusText: 'к силе проповеди', baseCost: 1000, growth: 1.40, maxLevel: 5, membersPerLevel: 25,
      glyph: ['....#....', '...##....', '..###.#..', '..#####..', '.#######.', '.###b###.', '.###b###.', '..#####..', '...###...'] },
  ];
  DATA.ORDER_BY_ID = {};
  DATA.ORDERS.forEach((o) => { DATA.ORDER_BY_ID[o.id] = o; });

  // ---------- Легаты: наместники в обращённых странах ----------
  DATA.LEGATES = {
    maxLegates: 6,
    interval: 25,
    baseSeconds: 120,
    growth: 4.0,
    minCost: 50,
  };

  // ---------- Достижения: 200+ с категориями ----------
  DATA.ACHIEVEMENT_CATEGORIES = [
    { id: 'sermon', title: 'Проповедь', icon: '🔥', reward: { influence: 1500, followers: 100, trophies: 0, essence: 0 }, rewardTitle: 'Глас Пакта', rewardBadge: '🔥', rewardBadgeName: 'Пламя алтаря' },
    { id: 'flock', title: 'Паства', icon: '👥', reward: { influence: 2000, followers: 300, trophies: 1, essence: 0 }, rewardTitle: 'Пастырь Тьмы', rewardBadge: '👥', rewardBadgeName: 'Печать паствы' },
    { id: 'countries', title: 'Страны', icon: '🗺', reward: { influence: 3000, followers: 0, trophies: 2, essence: 1 }, rewardTitle: 'Покоритель земель', rewardBadge: '🗺', rewardBadgeName: 'Клеймо земель' },
    { id: 'raids', title: 'Рейды', icon: '⚔', reward: { influence: 2500, followers: 0, trophies: 3, essence: 1 }, rewardTitle: 'Гроза сект', rewardBadge: '⚔', rewardBadgeName: 'Щит налётчика' },
    { id: 'abyss', title: 'Бездна', icon: '🌊', reward: { influence: 2500, followers: 0, trophies: 2, essence: 2 }, rewardTitle: 'Сосуд Бездны', rewardBadge: '🌊', rewardBadgeName: 'Капля бездны' },
    { id: 'relics', title: 'Реликвии', icon: '📦', reward: { influence: 2500, followers: 0, trophies: 2, essence: 2 }, rewardTitle: 'Хранитель святынь', rewardBadge: '📦', rewardBadgeName: 'Ларец реликвий' },
    { id: 'sect', title: 'Секта', icon: '⛧', reward: { influence: 3000, followers: 200, trophies: 1, essence: 1 }, rewardTitle: 'Настоятель', rewardBadge: '⛧', rewardBadgeName: 'Венец общины' },
    { id: 'economy', title: 'Экономика', icon: '💰', reward: { influence: 4000, followers: 0, trophies: 2, essence: 1 }, rewardTitle: 'Тёмный казначей', rewardBadge: '💰', rewardBadgeName: 'Печать казны' },
    { id: 'media', title: 'СМИ', icon: '📺', reward: { influence: 2500, followers: 100, trophies: 1, essence: 0 }, rewardTitle: 'Владыка эфира', rewardBadge: '📺', rewardBadgeName: 'Эфирный знак' },
    { id: 'themes', title: 'Темы', icon: '🎨', reward: { influence: 1500, followers: 0, trophies: 2, essence: 1 }, rewardTitle: 'Мастер облика', rewardBadge: '🎨', rewardBadgeName: 'Кисть тьмы' },
    { id: 'events', title: 'События', icon: '📜', reward: { influence: 2500, followers: 50, trophies: 1, essence: 1 }, rewardTitle: 'Летописец', rewardBadge: '📜', rewardBadgeName: 'Перо летописи' },
    { id: 'beyond', title: 'Тот, кто за пределами', icon: '👁', reward: { influence: 3000, followers: 0, trophies: 1, essence: 2 }, rewardTitle: 'Замеченный извне', rewardBadge: '👁', rewardBadgeName: 'Знак глаза' },
    { id: 'fool', title: 'Дурак', icon: '🃏', reward: { influence: 2000, followers: 0, trophies: 2, essence: 1 }, rewardTitle: 'Дурак-триумфатор', rewardBadge: '🃏', rewardBadgeName: 'Козырная карта' },
  ];
  DATA.ACHIEVEMENT_CATEGORY_BY_ID = {};
  DATA.ACHIEVEMENT_CATEGORIES.forEach((c) => { DATA.ACHIEVEMENT_CATEGORY_BY_ID[c.id] = c; });

  (function buildAchievements() {
    const ROMAN = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X'];
    const list = [];

    function fmtNum(v) {
      if (v >= 1000) {
        const suffixes = ['', 'К', 'М', 'Б', 'Т', 'Кв', 'Кн', 'Сх', 'Сп', 'Ок'];
        let n = v, i = 0;
        while (n >= 995 && i < suffixes.length - 1) { n /= 1000; i += 1; }
        const str = n >= 100 ? String(Math.round(n)) : String(Math.round(n * 10) / 10).replace('.', ',');
        return str + suffixes[i];
      }
      if (v === Math.floor(v)) return String(v);
      return String(Math.round(v * 1000) / 1000).replace('.', ',');
    }
    function durationText(sec) {
      const h = Math.floor(sec / 3600);
      const m = Math.floor((sec % 3600) / 60);
      if (h > 0) return h + ' ч ' + m + ' мин';
      if (m > 0) return m + ' мин';
      return sec + ' с';
    }
    function catIndex(cat) {
      return Math.max(0, DATA.ACHIEVEMENT_CATEGORIES.findIndex((c) => c.id === cat));
    }
    function influenceForTier(tier) {
      return [25, 60, 150, 400, 1000, 2500][Math.min(6, Math.max(1, tier)) - 1];
    }
    function followersForTier(tier) {
      return [3, 10, 25, 80, 250, 800][Math.min(6, Math.max(1, tier)) - 1];
    }
    function rewardFor(cat, index, tier) {
      switch ((index + catIndex(cat)) % 9) {
        case 3: return { influence: 0, followers: followersForTier(tier), trophies: 0, essence: 0 };
        case 5: return { influence: 0, followers: 0, trophies: tier >= 4 ? 2 : 1, essence: 0 };
        case 8: return { influence: 0, followers: 0, trophies: 0, essence: 1 };
        default: return { influence: influenceForTier(tier), followers: 0, trophies: 0, essence: 0 };
      }
    }
    function tierFor(i, count) {
      if (count <= 1) return 2;
      return Math.min(5, 1 + Math.round((i / (count - 1)) * 4));
    }
    function sequence(cat, prefix, title, icon, targets, stat, opts) {
      opts = opts || {};
      const secret = new Set(opts.secretIndexes || []);
      const legacy = opts.legacyIDs || {};
      targets.forEach((target, index) => {
        const tier = tierFor(index, targets.length);
        const id = legacy[index] || (cat + '_' + prefix + '_' + (index + 1));
        list.push({
          id,
          cat,
          name: title + ' ' + ROMAN[Math.min(index, ROMAN.length - 1)],
          desc: opts.describe(target),
          icon,
          tier,
          secret: secret.has(index),
          target,
          stat,
          param: opts.param || null,
          reward: rewardFor(cat, index, tier),
        });
      });
    }
    function single(id, cat, name, desc, icon, tier, target, stat, param, secret, reward) {
      list.push({
        id, cat, name, desc, icon, tier, secret: !!secret,
        target, stat, param: param || null,
        reward: reward || { influence: influenceForTier(tier), followers: 0, trophies: 0, essence: 0 },
      });
    }

    // Проповедь (20)
    sequence('sermon', 'taps', 'Голос алтаря', '🔥', [1, 100, 1000, 5000, 25000, 100000, 500000], 'taps', {
      legacyIDs: { 2: 'taps1000' }, describe: (t) => 'Провести ' + fmtNum(t) + ' проповедей.',
    });
    sequence('sermon', 'tapValue', 'Сила слова', '⚡', [1, 10, 100, 1000, 10000, 100000], 'tapValue', {
      secretIndexes: [5], describe: (t) => 'Довести силу одной проповеди до ' + fmtNum(t) + '.',
    });
    sequence('sermon', 'followerTap', 'Слово, ведущее за собой', '👤', [0.1, 1, 10, 100], 'followersPerTap', {
      describe: (t) => 'Довести приток учеников за проповедь до ' + fmtNum(t) + '.',
    });
    sequence('sermon', 'rituals', 'Обрядовая практика', '🌙', [1, 10, 50], 'rituals', {
      describe: (t) => 'Провести ' + fmtNum(t) + ' обрядов.',
    });

    // Паства (20)
    sequence('flock', 'followers', 'Собранная паства', '👥', [10, 50, 500, 5000, 50000, 500000, 5000000], 'followers', {
      legacyIDs: { 1: 'flock50' }, describe: (t) => 'Собрать ' + fmtNum(t) + ' учеников одновременно.',
    });
    sequence('flock', 'rate', 'Поток душ', '📈', [0.1, 1, 10, 100, 1000], 'followersPerSecond', {
      describe: (t) => 'Довести приток учеников до ' + fmtNum(t) + ' в секунду.',
    });
    sequence('flock', 'gained', 'Долгий призыв', '👥', [100, 10000, 1000000], 'followersGained', {
      describe: (t) => 'Привести в секту ' + fmtNum(t) + ' учеников за всё время.',
    });
    sequence('flock', 'acolytes', 'Служки у алтаря', '🙌', [1, 10, 50], 'acolytes', {
      describe: (t) => 'Нанять ' + fmtNum(t) + ' служек.',
    });
    sequence('flock', 'people', 'Община', '🏠', [1, 10], 'sectPeople', {
      secretIndexes: [1], describe: (t) => 'Собрать в секте ' + fmtNum(t) + ' человек.',
    });

    // Страны (24)
    sequence('countries', 'owned', 'Знамя над землями', '🗺', [1, 2, 4, 8, 12], 'countries', {
      legacyIDs: { 0: 'firstRegion' }, describe: (t) => 'Обратить стран: ' + fmtNum(t) + '.',
    });
    sequence('countries', 'captured', 'Полная власть', '🏴', [1, 2, 5, 10], 'capturedCountries', {
      legacyIDs: { 0: 'firstCapture' }, describe: (t) => 'Полностью подчинить стран во всех сферах: ' + fmtNum(t) + '.',
    });
    sequence('countries', 'spheres', 'Пакт в каждой сфере', '⬢', [10, 100, 500, 2000], 'spheresBought', {
      describe: (t) => 'Провести ' + fmtNum(t) + ' операций в сферах стран.',
    });
    sequence('countries', 'branches', 'Сеть филиалов', '🏙', [5, 25, 100, 250], 'branches', {
      describe: (t) => 'Открыть ' + fmtNum(t) + ' филиалов в городах.',
    });
    sequence('countries', 'missions', 'Дальние миссии', '✈', [1, 4, 8, 12], 'missionsDone', {
      describe: (t) => 'Завершить ' + fmtNum(t) + ' миссий в чужие страны.',
    });
    sequence('countries', 'cathedrals', 'Великие соборы', '⛪', [1, 5, 10], 'cathedralsBuilt', {
      secretIndexes: [2], describe: (t) => 'Возвести великих соборов: ' + fmtNum(t) + '.',
    });

    // Рейды (23)
    sequence('raids', 'wins', 'Налётчик', '⚔', [1, 5, 25, 100, 500], 'raidWins', {
      legacyIDs: { 0: 'firstRaid' }, describe: (t) => 'Выиграть ' + fmtNum(t) + ' рейдовых операций.',
    });
    sequence('raids', 'defeated', 'Разгром чужих алтарей', '🔥', [1, 5, 15, 40], 'raidDefeated', {
      describe: (t) => 'Разгромить чужие секты ' + fmtNum(t) + ' раз.',
    });
    sequence('raids', 'trophies', 'Военная добыча', '💎', [1, 10, 50, 200], 'trophies', {
      describe: (t) => 'Добыть ' + fmtNum(t) + ' военных трофеев.',
    });
    sequence('raids', 'power', 'Гроза сект', '⚡', [100, 10000, 1000000, 100000000], 'raidPower', {
      secretIndexes: [3], describe: (t) => 'Довести силу рейда до ' + fmtNum(t) + '.',
    });
    sequence('raids', 'rewards', 'Уникальные трофеи', '🏆', [1, 4, 8], 'raidUniqueRewards', {
      describe: (t) => 'Получить ' + fmtNum(t) + ' уникальных наград за разгром сект.',
    });
    sequence('raids', 'dossier', 'Тайные осведомители', '👁', [3, 12, 24], 'dossierAgents', {
      describe: (t) => 'Отправить ' + fmtNum(t) + ' осведомителей в чужие секты.',
    });

    // Бездна (21)
    sequence('abyss', 'essence', 'Эссенция бездны', '💧', [1, 5, 25, 100, 500], 'essence', {
      describe: (t) => 'Собрать ' + fmtNum(t) + ' эссенции бездны.',
    });
    sequence('abyss', 'blessings', 'Древо бездны', '🌿', [1, 3, 6, 9], 'abyssBlessings', {
      describe: (t) => 'Открыть ' + fmtNum(t) + ' благословений древа бездны.',
    });
    sequence('abyss', 'floors', 'Этажи тьмы', '🚪', [1, 5, 10, 25, 50], 'abyssFloors', {
      describe: (t) => 'Пройти ' + fmtNum(t) + ' этажей испытаний бездны.',
    });
    sequence('abyss', 'cycles', 'Круги бездны', '🔄', [1, 3, 10], 'abyssCycles', {
      describe: (t) => 'Завершить ' + fmtNum(t) + ' циклов испытаний бездны.',
    });
    sequence('abyss', 'familiars', 'Повелитель фамильяров', '🐾', [1, 5, 15, 30], 'familiarLevels', {
      secretIndexes: [3], describe: (t) => 'Поднять суммарный уровень фамильяров до ' + fmtNum(t) + '.',
    });

    // Реликвии (18)
    sequence('relics', 'relics', 'Сокровища секты', '💎', [1, 4, 6, 8, 10], 'relics', {
      legacyIDs: { 1: 'relics4' }, describe: (t) => 'Собрать ' + fmtNum(t) + ' реликвий.',
    });
    sequence('relics', 'shrines', 'Святыни реликвария', '📦', [1, 4, 8, 12], 'shrines', {
      describe: (t) => 'Найти ' + fmtNum(t) + ' святынь реликвария.',
    });
    sequence('relics', 'filled', 'Заполненный ларец', '🗄', [1, 2, 4], 'reliquaryFilled', {
      describe: (t) => 'Заполнить слотов реликвария: ' + fmtNum(t) + '.',
    });
    sequence('relics', 'upgrades', 'Сияние святынь', '✨', [1, 5, 12], 'shrineUpgrades', {
      describe: (t) => 'Провести ' + fmtNum(t) + ' усилений святынь.',
    });
    sequence('relics', 'crypt', 'Кузнец крипты', '🔨', [1, 3, 6], 'cryptLevels', {
      secretIndexes: [2], describe: (t) => 'Выковать ' + fmtNum(t) + ' артефактов в крипте.',
    });

    // Секта (23)
    sequence('sect', 'rebirths', 'Круг завершён', '🔄', [1, 3, 10, 25], 'rebirths', {
      legacyIDs: { 0: 'firstRebirth' }, describe: (t) => 'Переродиться ' + fmtNum(t) + ' раз.',
    });
    sequence('sect', 'seals', 'Печати Пакта', '🔱', [1, 10, 50, 200], 'seals', {
      describe: (t) => 'Заработать ' + fmtNum(t) + ' печатей Пакта.',
    });
    sequence('sect', 'prestige', 'Власть над культом', '👑', [1, 10, 25, 50], 'prestigeLevels', {
      describe: (t) => 'Купить ' + fmtNum(t) + ' уровней престижа.',
    });
    sequence('sect', 'people', 'Люди секты', '👥', [1, 5, 15, 30, 100], 'sectPeople', {
      describe: (t) => 'Собрать в секте ' + fmtNum(t) + ' человек.',
    });
    sequence('sect', 'legates', 'Наместники Пакта', '🚶', [1, 3, 6], 'legates', {
      describe: (t) => 'Нанять ' + fmtNum(t) + ' легатов Пакта.',
    });
    sequence('sect', 'limit', 'Стены растут', '🏛', [300, 1000, 3000], 'sectLimit', {
      secretIndexes: [2], describe: (t) => 'Расширить предел секты до ' + fmtNum(t) + ' человек.',
    });

    // Экономика (20)
    sequence('economy', 'total', 'Вся мощь культа', '∑', [1000, 100000, 10000000, 1000000000, 100000000000], 'totalInfluence', {
      describe: (t) => 'Собрать ' + fmtNum(t) + ' влияния за всё время.',
    });
    sequence('economy', 'run', 'Сила одного забега', '💵', [1000000, 10000000, 100000000, 1000000000, 10000000000], 'runInfluence', {
      legacyIDs: { 0: 'runMillion' }, describe: (t) => 'Собрать ' + fmtNum(t) + ' влияния за один забег.',
    });
    sequence('economy', 'income', 'Поток богатства', '📊', [1, 100, 10000, 1000000, 100000000], 'income', {
      describe: (t) => 'Довести доход секты до ' + fmtNum(t) + ' в секунду.',
    });
    sequence('economy', 'buildings', 'Каменный рост', '🔨', [1, 4, 8], 'buildingsDone', {
      describe: (t) => 'Достроить сооружений: ' + fmtNum(t) + '.',
    });
    sequence('economy', 'orders', 'Сильные ордена', '🛡', [5, 15], 'orderLevels', {
      secretIndexes: [1], describe: (t) => 'Укрепить ордена служителей до суммарного уровня ' + fmtNum(t) + '.',
    });

    // СМИ (20)
    sequence('media', 'reach', 'Голос в эфире', '📺', [100, 1000, 10000, 100000, 1000000], 'mediaReach', {
      legacyIDs: { 1: 'mediaMogul' }, describe: (t) => 'Достичь медиа-охвата ' + fmtNum(t) + '.',
    });
    sequence('media', 'levels', 'Империя СМИ', '📻', [1, 10, 50, 120], 'mediaLevels', {
      describe: (t) => 'Поднять суммарный уровень СМИ до ' + fmtNum(t) + '.',
    });
    sequence('media', 'outlets', 'Собственные каналы', '📡', [1, 3, 5, 7], 'mediaOwned', {
      describe: (t) => 'Запустить СМИ-каналов: ' + fmtNum(t) + '.',
    });
    sequence('media', 'stars', 'Звёздная труппа', '⭐', [1, 5, 20, 50], 'starLevels', {
      legacyIDs: { 1: 'starIcon' }, describe: (t) => 'Завербовать уровней звёзд: ' + fmtNum(t) + '.',
    });
    sequence('media', 'boost', 'Сила слова в массы', '📣', [1.5, 2.5, 4], 'mediaBoost', {
      secretIndexes: [2], describe: (t) => 'Довести медиа-множитель до ×' + fmtNum(t) + '.',
    });

    // Темы (21)
    const themePairs = [
      ['crimsonPact', 'Багровый Пакт'],
      ['ashBone', 'Пепел и Кость'],
      ['venomSilk', 'Ядовитый Шёлк'],
      ['frostObelisk', 'Ледяной Обелиск'],
      ['goldenHorde', 'Золотая Орда'],
      ['bloodMoon', 'Кровавая Луна'],
      ['emberForge', 'Пламенная Кузня'],
      ['abyssVoid', 'Бездна'],
      ['plagueGarden', 'Чумной Сад'],
      ['sunkenTemple', 'Затонувший Храм'],
    ];
    themePairs.forEach((pair, index) => {
      const tier = Math.min(4, 1 + Math.floor(index / 3));
      single('themes_unlock_' + pair[0], 'themes', 'Тема: ' + pair[1], 'Открыть тему оформления «' + pair[1] + '».',
        '🎨', tier, 1, 'themeUnlocked', pair[0], false, rewardFor('themes', index, tier));
    });
    themePairs.forEach((pair, index) => {
      const tier = Math.min(5, 1 + Math.floor(index / 2));
      single('themes_select_' + pair[0], 'themes', 'Облик: ' + pair[1], 'Выбрать тему оформления «' + pair[1] + '».',
        '🖌', tier, 1, 'themeSelected', pair[0], index === themePairs.length - 1, rewardFor('themes', index + 10, tier));
    });
    single('themeMaster', 'themes', 'Мастер декора', 'Открыть три темы оформления.', '🎨', 3, 3,
      'themesUnlocked', null, false, rewardFor('themes', 5, 3));

    // События (20)
    sequence('events', 'events', 'Виральные волны', '📡', [1, 10, 50, 200, 1000], 'events', {
      describe: (t) => 'Пережить ' + fmtNum(t) + ' виральных всплесков.',
    });
    sequence('events', 'rituals', 'Обрядовый круг', '🌙', [1, 10, 50, 200], 'rituals', {
      describe: (t) => 'Провести ' + fmtNum(t) + ' обрядов.',
    });
    sequence('events', 'time', 'Время тьмы', '⌛', [600, 3600, 21600, 86400, 604800], 'playSeconds', {
      describe: (t) => 'Провести в секте ' + durationText(t) + '.',
    });
    sequence('events', 'sacrifices', 'Дары алтарю', '🔥', [1, 10, 50], 'counter', {
      param: 'sacrifices', describe: (t) => 'Принести дары на жертвенник ' + fmtNum(t) + ' раз.',
    });
    sequence('events', 'market', 'Покупатель тьмы', '🛒', [1, 10, 50], 'counter', {
      param: 'marketBuys', secretIndexes: [2], describe: (t) => 'Купить лотов на чёрном рынке: ' + fmtNum(t) + '.',
    });

    // Тот, кто за пределами (15)
    sequence('beyond', 'interventions', 'Замеченный', '👁', [1, 5, 20, 50], 'beyondInterventions', {
      describe: (t) => 'Пережить вмешательств Того, кто за пределами: ' + fmtNum(t) + '.',
    });
    sequence('beyond', 'whispers', 'Странные послания', '💬', [1, 5, 25], 'beyondWhispers', {
      describe: (t) => 'Получить странных посланий в летопись: ' + fmtNum(t) + '.',
    });
    sequence('beyond', 'accepted', 'Принятый знак', '✅', [1, 3, 10], 'beyondAccepted', {
      describe: (t) => 'Принять знак Того, кто за пределами: ' + fmtNum(t) + ' раз.',
    });
    sequence('beyond', 'turned', 'Отвернувшийся', '↩', [1, 5], 'beyondTurnedAway', {
      describe: (t) => 'Отвернуться от знака: ' + fmtNum(t) + ' раз.',
    });
    sequence('beyond', 'visits', 'Визиты извне', '❓', [1, 5], 'beyondVisits', {
      describe: (t) => 'Пережить визитов сущности: ' + fmtNum(t) + '.',
    });
    single('beyond_attention_1', 'beyond', 'Полное внимание', 'Довести внимание Того, кто за пределами, до 100.',
      '👁', 5, 100, 'beyondAttention', null, true, { influence: 1000, followers: 0, trophies: 0, essence: 2 });

    // Дурак (16)
    sequence('fool', 'games', 'За столом', '🃏', [1, 5, 25, 100], 'counter', {
      param: 'foolGames', describe: (t) => 'Сыграть партий в «Дурака»: ' + fmtNum(t) + '.',
    });
    sequence('fool', 'wins', 'Победитель', '👑', [1, 5, 25, 50, 100], 'counter', {
      param: 'foolWins', describe: (t) => 'Выиграть партий в «Дурака»: ' + fmtNum(t) + '.',
    });
    sequence('fool', 'streak', 'Серия побед', '🔥', [1, 3, 5, 10], 'counter', {
      param: 'foolStreak', secretIndexes: [3], describe: (t) => 'Довести серию побед в «Дураке» до ' + fmtNum(t) + '.',
    });
    sequence('fool', 'cards', 'Битые карты', '🃏', [10, 100, 500], 'counter', {
      param: 'foolCardsBeaten', describe: (t) => 'Побить карт в «Дураке»: ' + fmtNum(t) + '.',
    });

    DATA.ACHIEVEMENTS = list;
    DATA.ACHIEVEMENT_BY_ID = {};
    DATA.ACHIEVEMENTS.forEach((a) => { DATA.ACHIEVEMENT_BY_ID[a.id] = a; });
  })();

  // ---------- Достижения 3.0: мало, но каждое — событие ----------
  DATA.ACHIEVEMENT_CATEGORIES = [
    { id: 'sermon', title: 'Проповедь', icon: '🔥', reward: { influence: 25000, followers: 0, usdt: 15, relic: null }, rewardTitle: 'Глас Пакта', rewardBadge: '🔥', rewardBadgeName: 'Пламя алтаря' },
    { id: 'flock', title: 'Паства', icon: '👥', reward: { influence: 40000, followers: 200, usdt: 15, relic: null }, rewardTitle: 'Пастырь Тьмы', rewardBadge: '👥', rewardBadgeName: 'Печать паствы' },
    { id: 'countries', title: 'Страны', icon: '🗺', reward: { influence: 80000, followers: 0, usdt: 40, relic: null }, rewardTitle: 'Покоритель земель', rewardBadge: '🗺', rewardBadgeName: 'Клеймо земель' },
    { id: 'relics', title: 'Реликвии', icon: '📦', reward: { influence: 60000, followers: 0, usdt: 30, relic: 'heart' }, rewardTitle: 'Хранитель святынь', rewardBadge: '📦', rewardBadgeName: 'Ларец реликвий' },
    { id: 'sect', title: 'Секта', icon: '⛧', reward: { influence: 60000, followers: 150, usdt: 30, relic: null }, rewardTitle: 'Настоятель', rewardBadge: '⛧', rewardBadgeName: 'Венец общины' },
    { id: 'economy', title: 'Экономика', icon: '💰', reward: { influence: 120000, followers: 0, usdt: 80, relic: null }, rewardTitle: 'Тёмный казначей', rewardBadge: '💰', rewardBadgeName: 'Печать казны' },
    { id: 'media', title: 'СМИ', icon: '📺', reward: { influence: 50000, followers: 100, usdt: 25, relic: null }, rewardTitle: 'Владыка эфира', rewardBadge: '📺', rewardBadgeName: 'Эфирный знак' },
    { id: 'events', title: 'События', icon: '📜', reward: { influence: 80000, followers: 0, usdt: 50, relic: null }, rewardTitle: 'Летописец', rewardBadge: '📜', rewardBadgeName: 'Перо летописи' },
    { id: 'beyond', title: 'Тот, кто за пределами', icon: '👁', reward: { influence: 80000, followers: 0, usdt: 30, relic: 'eye' }, rewardTitle: 'Замеченный извне', rewardBadge: '👁', rewardBadgeName: 'Знак глаза' },
    { id: 'fool', title: 'Дурак', icon: '🃏', reward: { influence: 50000, followers: 0, usdt: 60, relic: null }, rewardTitle: 'Дурак-триумфатор', rewardBadge: '🃏', rewardBadgeName: 'Козырная карта' },
  ];
  DATA.ACHIEVEMENT_CATEGORY_BY_ID = {};
  DATA.ACHIEVEMENT_CATEGORIES.forEach((c) => { DATA.ACHIEVEMENT_CATEGORY_BY_ID[c.id] = c; });

  (function buildAchievementsV3() {
    const ROMAN = ['I', 'II', 'III', 'IV', 'V'];
    const list = [];
    function fmtNum(v) {
      if (v >= 1000) {
        const suffixes = ['', 'К', 'М', 'Б', 'Т', 'Кв', 'Кн', 'Сх', 'Сп', 'Ок'];
        let n = v, i = 0;
        while (n >= 995 && i < suffixes.length - 1) { n /= 1000; i += 1; }
        const str = n >= 100 ? String(Math.round(n)) : String(Math.round(n * 10) / 10).replace('.', ',');
        return str + suffixes[i];
      }
      if (v === Math.floor(v)) return String(v);
      return String(Math.round(v * 1000) / 1000).replace('.', ',');
    }
    function durationText(sec) {
      const h = Math.floor(sec / 3600);
      const m = Math.floor((sec % 3600) / 60);
      if (h > 0) return h + ' ч ' + m + ' мин';
      if (m > 0) return m + ' мин';
      return sec + ' с';
    }
    function catIndex(cat) { return Math.max(0, DATA.ACHIEVEMENT_CATEGORIES.findIndex((c) => c.id === cat)); }
    function influenceForTier(tier) { return [500, 3000, 20000, 150000, 1000000][Math.min(5, Math.max(1, tier)) - 1]; }
    function followersForTier(tier) { return [60, 250, 1500, 10000, 80000][Math.min(5, Math.max(1, tier)) - 1]; }
    function usdtForTier(tier) { return [4, 12, 35, 110, 400][Math.min(5, Math.max(1, tier)) - 1]; }
    function rewardFor(cat, index, tier) {
      switch ((index + catIndex(cat)) % 7) {
        case 2: return { influence: 0, followers: followersForTier(tier), usdt: 0, relic: null };
        case 4: return { influence: 0, followers: 0, usdt: usdtForTier(tier), relic: null };
        case 6:
          if (tier >= 4) {
            const relics = DATA.RELICS.filter((r) => r.id !== 'worldCrown').map((r) => r.id);
            return { influence: influenceForTier(tier) * 0.5, followers: 0, usdt: 0, relic: relics[(catIndex(cat) + index) % relics.length] };
          }
          return { influence: influenceForTier(tier), followers: 0, usdt: 0, relic: null };
        default: return { influence: influenceForTier(tier), followers: 0, usdt: 0, relic: null };
      }
    }
    function tierFor(i, count) { return count <= 1 ? 3 : Math.min(5, 1 + Math.round((i / (count - 1)) * 4)); }
    function sequence(cat, prefix, title, icon, targets, stat, opts) {
      opts = opts || {};
      const secret = new Set(opts.secretIndexes || []);
      targets.forEach((target, index) => {
        const tier = tierFor(index, targets.length);
        list.push({
          id: cat + '_' + prefix + '_' + (index + 1), cat,
          name: title + ' ' + ROMAN[Math.min(index, ROMAN.length - 1)],
          desc: opts.describe(target), icon, tier, secret: secret.has(index), target, stat,
          param: opts.param || null, reward: rewardFor(cat, index, tier),
        });
      });
    }
    function single(id, cat, name, desc, icon, tier, target, stat, param, secret, reward) {
      list.push({ id, cat, name, desc, icon, tier, secret: !!secret, target, stat, param: param || null, reward });
    }

    sequence('sermon', 'taps', 'Голос алтаря', '🔥', [2500, 25000, 250000, 2000000], 'taps', { describe: (t) => 'Провести ' + fmtNum(t) + ' проповедей.' });
    sequence('sermon', 'tapValue', 'Сила слова', '⚡', [50, 5000, 500000], 'tapValue', { secretIndexes: [2], describe: (t) => 'Довести силу одной проповеди до ' + fmtNum(t) + '.' });
    sequence('sermon', 'rituals', 'Обрядовая практика', '🌙', [25, 250, 1000], 'rituals', { describe: (t) => 'Провести ' + fmtNum(t) + ' обрядов.' });
    sequence('sermon', 'followerTap', 'Слово, ведущее за собой', '👤', [1, 50, 500], 'followersPerTap', { describe: (t) => 'Довести приток учеников за проповедь до ' + fmtNum(t) + '.' });
    single('sermon_final_word', 'sermon', 'Последняя проповедь', 'Довести силу одной проповеди до 50 млн.', '♾', 5, 50000000, 'tapValue', null, true,
      { influence: 0, followers: 0, usdt: 500, relic: 'worldCrown' });

    sequence('flock', 'followers', 'Собранная паства', '👥', [1000, 50000, 1000000, 25000000], 'followers', { describe: (t) => 'Собрать ' + fmtNum(t) + ' учеников одновременно.' });
    sequence('flock', 'rate', 'Поток душ', '📈', [10, 1000, 100000], 'followersPerSecond', { describe: (t) => 'Довести приток учеников до ' + fmtNum(t) + ' в секунду.' });
    sequence('flock', 'gained', 'Долгий призыв', '👥', [25000, 2000000, 100000000], 'followersGained', { describe: (t) => 'Привести в секту ' + fmtNum(t) + ' учеников за всё время.' });
    sequence('flock', 'acolytes', 'Служки у алтаря', '🙌', [10, 75, 250], 'acolytes', { describe: (t) => 'Нанять ' + fmtNum(t) + ' служек.' });
    single('flock_full_ten', 'flock', 'Десять избранных', 'Собрать в секте полные десять человек.', '🏠', 4, 10, 'sectPeople', null, true,
      { influence: 100000, followers: 500, usdt: 25, relic: null });

    sequence('countries', 'owned', 'Знамя над землями', '🗺', [2, 6, 12], 'countries', { describe: (t) => 'Обратить стран: ' + fmtNum(t) + '.' });
    sequence('countries', 'captured', 'Полная власть', '🏴', [1, 5, 10], 'capturedCountries', { describe: (t) => 'Полностью подчинить стран во всех сферах: ' + fmtNum(t) + '.' });
    sequence('countries', 'spheres', 'Пакт в каждой сфере', '⬢', [50, 500, 2500], 'spheresBought', { describe: (t) => 'Провести ' + fmtNum(t) + ' операций в сферах стран.' });
    sequence('countries', 'branches', 'Сеть филиалов', '🏙', [20, 100, 300], 'branches', { describe: (t) => 'Открыть ' + fmtNum(t) + ' филиалов в городах.' });
    sequence('countries', 'missions', 'Дальние миссии', '✈', [2, 6, 12], 'missionsDone', { describe: (t) => 'Завершить ' + fmtNum(t) + ' миссий в чужие страны.' });
    sequence('countries', 'cathedrals', 'Великие соборы', '⛪', [2, 6, 12], 'cathedralsBuilt', { secretIndexes: [2], describe: (t) => 'Возвести великих соборов: ' + fmtNum(t) + '.' });

    sequence('relics', 'relics', 'Сокровища секты', '💎', [2, 6, 10], 'relics', { describe: (t) => 'Собрать ' + fmtNum(t) + ' реликвий.' });
    sequence('relics', 'shrines', 'Святыни реликвария', '📦', [3, 8, 12], 'shrines', { describe: (t) => 'Найти ' + fmtNum(t) + ' святынь реликвария.' });
    sequence('relics', 'filled', 'Заполненный ларец', '🗄', [2, 4], 'reliquaryFilled', { describe: (t) => 'Заполнить слотов реликвария: ' + fmtNum(t) + '.' });
    sequence('relics', 'upgrades', 'Сияние святынь', '✨', [3, 10, 20], 'shrineUpgrades', { describe: (t) => 'Провести ' + fmtNum(t) + ' усилений святынь.' });

    sequence('sect', 'rebirths', 'Круг завершён', '🔄', [1, 5, 20], 'rebirths', { describe: (t) => 'Переродиться ' + fmtNum(t) + ' раз.' });
    sequence('sect', 'seals', 'Печати Пакта', '🔱', [10, 100, 500], 'seals', { describe: (t) => 'Заработать ' + fmtNum(t) + ' печатей Пакта.' });
    sequence('sect', 'prestige', 'Власть над культом', '👑', [5, 30, 80], 'prestigeLevels', { describe: (t) => 'Купить ' + fmtNum(t) + ' уровней престижа.' });
    sequence('sect', 'legates', 'Наместники Пакта', '🚶', [2, 6], 'legates', { describe: (t) => 'Нанять ' + fmtNum(t) + ' легатов Пакта.' });
    sequence('sect', 'buildings', 'Каменный рост', '🔨', [3, 6, 8], 'buildingsDone', { describe: (t) => 'Достроить сооружений: ' + fmtNum(t) + '.' });
    sequence('sect', 'orders', 'Сильные ордена', '🛡', [8, 20, 40], 'orderLevels', { secretIndexes: [2], describe: (t) => 'Укрепить ордена служителей до суммарного уровня ' + fmtNum(t) + '.' });

    sequence('economy', 'total', 'Вся мощь культа', '∑', [50000, 5000000, 500000000, 50000000000], 'totalInfluence', { describe: (t) => 'Собрать ' + fmtNum(t) + ' влияния за всё время.' });
    sequence('economy', 'run', 'Сила одного забега', '💵', [10000000, 1000000000, 100000000000], 'runInfluence', { describe: (t) => 'Собрать ' + fmtNum(t) + ' влияния за один забег.' });
    sequence('economy', 'income', 'Поток богатства', '📊', [100, 100000, 100000000], 'income', { describe: (t) => 'Довести доход секты до ' + fmtNum(t) + ' USDT в секунду.' });
    sequence('economy', 'people', 'Цена человека', '👤', [5, 10], 'sectPeople', { secretIndexes: [1], describe: (t) => 'Собрать в секте ' + fmtNum(t) + ' человек.' });

    sequence('media', 'reach', 'Голос в эфире', '📺', [1000, 100000, 10000000], 'mediaReach', { describe: (t) => 'Достичь медиа-охвата ' + fmtNum(t) + '.' });
    sequence('media', 'levels', 'Империя СМИ', '📻', [20, 100, 300], 'mediaLevels', { describe: (t) => 'Поднять суммарный уровень СМИ до ' + fmtNum(t) + '.' });
    sequence('media', 'outlets', 'Собственные каналы', '📡', [2, 4, 7], 'mediaOwned', { describe: (t) => 'Запустить СМИ-каналов: ' + fmtNum(t) + '.' });
    sequence('media', 'stars', 'Звёздная труппа', '⭐', [5, 30, 80], 'starLevels', { describe: (t) => 'Завербовать уровней звёзд: ' + fmtNum(t) + '.' });
    sequence('media', 'boost', 'Сила слова в массы', '📣', [3, 8, 15], 'mediaBoost', { secretIndexes: [2], describe: (t) => 'Довести медиа-множитель до ×' + fmtNum(t) + '.' });

    sequence('events', 'events', 'Виральные волны', '📡', [10, 100, 1000], 'events', { describe: (t) => 'Пережить ' + fmtNum(t) + ' виральных всплесков.' });
    sequence('events', 'time', 'Время тьмы', '⌛', [4 * 3600, 24 * 3600, 7 * 86400], 'playSeconds', { describe: (t) => 'Провести в секте ' + durationText(t) + '.' });
    sequence('events', 'sacrifices', 'Дары алтарю', '🔥', [3, 30, 150], 'counter', { param: 'sacrifices', describe: (t) => 'Принести дары на жертвенник ' + fmtNum(t) + ' раз.' });
    sequence('events', 'market', 'Покупатель тьмы', '🛒', [3, 30, 150], 'counter', { param: 'marketBuys', secretIndexes: [2], describe: (t) => 'Купить лотов на чёрном рынке: ' + fmtNum(t) + '.' });

    sequence('beyond', 'interventions', 'Замеченный', '👁', [3, 15, 50], 'beyondInterventions', { describe: (t) => 'Пережить вмешательств Того, кто за пределами: ' + fmtNum(t) + '.' });
    sequence('beyond', 'whispers', 'Странные послания', '💬', [5, 25, 100], 'beyondWhispers', { describe: (t) => 'Получить странных посланий в летопись: ' + fmtNum(t) + '.' });
    sequence('beyond', 'accepted', 'Принятый знак', '✅', [2, 8, 25], 'beyondAccepted', { describe: (t) => 'Принять знак Того, кто за пределами: ' + fmtNum(t) + ' раз.' });
    sequence('beyond', 'visits', 'Визиты извне', '❓', [3, 10, 30], 'beyondVisits', { describe: (t) => 'Пережить визитов сущности: ' + fmtNum(t) + '.' });
    single('beyond_attention_1', 'beyond', 'Полное внимание', 'Довести внимание Того, кто за пределами, до 100.', '👁', 4, 100, 'beyondAttention', null, true,
      { influence: 0, followers: 0, usdt: 60, relic: 'eye' });

    sequence('fool', 'games', 'За столом', '🃏', [10, 100, 500], 'counter', { param: 'foolGames', describe: (t) => 'Сыграть партий в «Дурака»: ' + fmtNum(t) + '.' });
    sequence('fool', 'wins', 'Победитель', '👑', [10, 100, 500], 'counter', { param: 'foolWins', describe: (t) => 'Выиграть партий в «Дурака»: ' + fmtNum(t) + '.' });
    sequence('fool', 'streak', 'Серия побед', '🔥', [5, 10, 20], 'counter', { param: 'foolStreak', secretIndexes: [2], describe: (t) => 'Довести серию побед в «Дураке» до ' + fmtNum(t) + '.' });
    sequence('fool', 'cards', 'Битые карты', '🃏', [200, 2000, 10000], 'counter', { param: 'foolCardsBeaten', describe: (t) => 'Побить карт в «Дураке»: ' + fmtNum(t) + '.' });

    DATA.ACHIEVEMENTS = list;
    DATA.ACHIEVEMENT_BY_ID = {};
    DATA.ACHIEVEMENTS.forEach((a) => { DATA.ACHIEVEMENT_BY_ID[a.id] = a; });
  })();

  // ---------- Персонажи и скины 3.0 ----------
  DATA.LEADERS = [
    { id: 'leader_matryona', name: 'Матрёна Пепельная', title: 'Настоятельница Собора Пепла', bio: 'Пережила три раскола и двух соперников. Её молитвы слышны даже в закрытых храмах.', kind: 'goatBishop', icon: '👑',
      skins: [
        { id: 'leader_matryona_s0', name: 'Настоятельница', desc: 'Строгое облачение настоятельницы.', variant: 0, hue: 0, overlay: 0 },
        { id: 'leader_matryona_s1', name: 'Невеста Пепла', desc: 'Белый саван и венец из свечей.', variant: 1, hue: 20, overlay: 1 },
        { id: 'leader_matryona_s2', name: 'Пепельная королева', desc: 'Тёмная мантия и корона из углей.', variant: 2, hue: 210, overlay: 2 },
      ] },
    { id: 'leader_veres', name: 'Инквизитор Верес', title: 'Молот Тайного Суда', bio: 'Слепой судья, который слышит ложь по дыханию. Никогда не повышает голоса.', kind: 'armoredDemon', icon: '⚔',
      skins: [
        { id: 'leader_veres_s0', name: 'Инквизитор', desc: 'Походный доспех судьи.', variant: 0, hue: 0, overlay: 0 },
        { id: 'leader_veres_s1', name: 'Верховный судья', desc: 'Золотые латы и алый плюмаж.', variant: 1, hue: 15, overlay: 1 },
        { id: 'leader_veres_s2', name: 'Тёмный палач', desc: 'Чёрный доспех и багровое пламя.', variant: 2, hue: 230, overlay: 2 },
      ] },
    { id: 'leader_oniks', name: 'Брат Оникс', title: 'Хранитель Крипты', bio: 'Тихий монах, знающий имена всех мёртвых основателей Пакта.', kind: 'skullCultist', icon: '📦',
      skins: [
        { id: 'leader_oniks_s0', name: 'Хранитель', desc: 'Простая тёмная ряса.', variant: 0, hue: 0, overlay: 0 },
        { id: 'leader_oniks_s1', name: 'Магистр реликвий', desc: 'Золотые печати и посох.', variant: 1, hue: 25, overlay: 1 },
        { id: 'leader_oniks_s2', name: 'Костяной жрец', desc: 'Ритуальные руны и зелёное пламя.', variant: 2, hue: 110, overlay: 2 },
      ] },
    { id: 'leader_mor', name: 'Сестра Мор', title: 'Повелительница Шёпота', bio: 'Говорит с бездной и записывает её ответы на стенах храма.', kind: 'snakeWoman', icon: '🌊',
      skins: [
        { id: 'leader_mor_s0', name: 'Сестра бездны', desc: 'Мокрый шёлк и тёмные глаза.', variant: 0, hue: 0, overlay: 0 },
        { id: 'leader_mor_s1', name: 'Голос глубины', desc: 'Сияющие спирали и жемчуг.', variant: 1, hue: 170, overlay: 1 },
        { id: 'leader_mor_s2', name: 'Невеста бездны', desc: 'Чёрная корона и багровый свет.', variant: 2, hue: 250, overlay: 2 },
      ] },
    { id: 'leader_glukh', name: 'Старец Глух', title: 'Первый Проповедник', bio: 'Его проповеди длились по три дня. Никто не помнит, о чём они были.', kind: 'bishop', icon: '🔥',
      skins: [
        { id: 'leader_glukh_s0', name: 'Старец', desc: 'Выцветшая митра и посох.', variant: 0, hue: 0, overlay: 0 },
        { id: 'leader_glukh_s1', name: 'Святой Пакта', desc: 'Золотое облачение и нимб.', variant: 1, hue: 30, overlay: 1 },
        { id: 'leader_glukh_s2', name: 'Первый голос', desc: 'Пепельная ряса и руны.', variant: 2, hue: 190, overlay: 2 },
      ] },
    { id: 'leader_demon', name: 'Князь Тьмы', title: 'Тот, Кто Смотрит', bio: 'Не человек и не дух. Его тень появляется раньше его самого.', kind: 'demon', icon: '😈',
      skins: [
        { id: 'leader_demon_s0', name: 'Князь', desc: 'Алый демон с костяными рогами.', variant: 0, hue: 0, overlay: 0 },
        { id: 'leader_demon_s1', name: 'Владыка пламени', desc: 'Золотые рога и огненный ореол.', variant: 1, hue: 35, overlay: 1 },
        { id: 'leader_demon_s2', name: 'Бездонный', desc: 'Фиолетовое пламя и корона из глаз.', variant: 2, hue: 225, overlay: 2 },
      ] },
  ];
  DATA.LEADER_BY_ID = {};
  DATA.LEADERS.forEach((l) => { DATA.LEADER_BY_ID[l.id] = l; });
  DATA.SECT_SKIN_TEMPLATES = [
    { name: 'Послушание', desc: 'Сдержанное облачение и привычные краски.', variant: 0, hue: 0, overlay: 0 },
    { name: 'Проповедь', desc: 'Золотая отделка и тёплый отблеск свечей.', variant: 1, hue: 18, overlay: 1 },
    { name: 'Тайный обряд', desc: 'Тёмный обряд, холодное свечение и знаки Пакта.', variant: 2, hue: 205, overlay: 2 },
  ];
  DATA.DURAK_SKINS = {
    widow: ['Пепельная вдова', 'Вдова в трауре', 'Королева пепла'],
    prov: ['Купец из притона', 'Богатый лавочник', 'Хозяин рынка'],
    jester: ['Шут без колоды', 'Придворный шут', 'Пиковый владыка'],
    luka: ['Нищий гадальщик', 'Странствующий старец', 'Слепой оракул'],
    mora: ['Ведьма с моноклем', 'Госпожа в шёлке', 'Тёмная ведьма'],
    kuzya: ['Пьяный странник', 'Бродяга в лохмотьях', 'Ночной гуляка'],
  };

  root.DP_DATA = DATA;
  if (typeof module !== 'undefined' && module.exports) module.exports = DATA;
})(typeof window !== 'undefined' ? window : globalThis);
