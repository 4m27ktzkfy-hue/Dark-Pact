/* Dark Pact — данные игры (порт iOS-версии на Windows) */
(function (root) {
  const DATA = {};

  DATA.VERSION = '1.1.0';

  DATA.UPGRADE_CATS = [
    { id: 'sermon', title: 'ПРОПОВЕДЬ', icon: '🔥', short: 'Проповедь' },
    { id: 'flock', title: 'ПАСТВА', icon: '👥', short: 'Паства' },
    { id: 'media', title: 'СМИ', icon: '📡', short: 'СМИ' },
    { id: 'shadow', title: 'ТАЙНЫЕ ДЕЛА', icon: '🌑', short: 'Тайное' },
    { id: 'world', title: 'МИР', icon: '🗺', short: 'Мир' },
    { id: 'cult', title: 'КУЛЬТ', icon: '👑', short: 'Культ' },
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
  ];

  DATA.UPGRADES = DATA.UPGRADES_RAW.map((r) => ({
    id: r[0], name: r[1], flavor: r[2], cat: r[3], eff: r[4], val: r[5],
    baseCost: r[6], growth: r[7], maxLevel: r[8], requires: r[9], requiresLevel: r[10], unlockAt: r[11],
  }));
  DATA.UPGRADE_BY_ID = {};
  DATA.UPGRADES.forEach((u) => { DATA.UPGRADE_BY_ID[u.id] = u; });

  DATA.ACOLYTE = { baseCost: 500, growth: 1.6 };

  DATA.RITUALS = [
    { id: 'blackMass', name: 'Чёрная месса', effectDesc: '×3 ко всему доходу на 60 с', icon: '🌑', unlockAt: 3000, cost: 5000, duration: 60, cooldown: 180 },
    { id: 'bloodMoon', name: 'Кровавая луна', effectDesc: '×2 к силе проповеди на 30 с', icon: '🌙', unlockAt: 10000, cost: 20000, duration: 30, cooldown: 150 },
    { id: 'abyssCall', name: 'Зов бездны', effectDesc: 'Мгновенный приток учеников: 60 с дохода, минимум 3', icon: '🌀', unlockAt: 50000, cost: 100000, duration: 0, cooldown: 300 },
    { id: 'mediaStorm', name: 'Медиа-шторм', effectDesc: 'Всплески вдвое чаще и ×3 к наградам на 90 с', icon: '⚡', unlockAt: 150000, cost: 250000, duration: 90, cooldown: 300 },
    { id: 'ironCrusade', name: 'Железный поход', effectDesc: '×3 к силе рейдов на 120 с', icon: '🛡', unlockAt: 600000, cost: 1000000, duration: 120, cooldown: 420 },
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
    { id: 'banner', name: 'Знамя павшей секты', flavor: 'Сорвано с чужого алтаря в ночь налёта.', icon: '🚩', bonus: 0.35, kind: 'raids', threshold: 10 },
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
    { id: 'war', name: 'Власть над войной', flavor: 'Ополчение Пакта идёт впереди твоих приказов.', icon: '🛡', maxLevel: 10 },
  ];

  DATA.ACHIEVEMENTS = [
    { id: 'flock50', name: 'Паства собрана', desc: 'Иметь 50 учеников одновременно.', icon: '👥' },
    { id: 'taps1000', name: 'Голос не дрогнул', desc: 'Провести 1000 проповедей.', icon: '🔥' },
    { id: 'firstRegion', name: 'Первый город за нами', desc: 'Начать обращение первой страны.', icon: '🗺' },
    { id: 'runMillion', name: 'Миллион за забег', desc: 'Собрать 1М влияния за один забег.', icon: '💵' },
    { id: 'relics4', name: 'Хранитель крипты', desc: 'Собрать 4 реликвии.', icon: '💎' },
    { id: 'firstRebirth', name: 'Круг завершён', desc: 'Переродиться впервые.', icon: '🔄' },
    { id: 'firstRaid', name: 'Первый налёт', desc: 'Провести успешную операцию против чужой секты.', icon: '⚔' },
    { id: 'firstCapture', name: 'Страна под Пактом', desc: 'Полностью захватить первую страну.', icon: '🏴' },
    { id: 'mediaMogul', name: 'Медиамагнат', desc: 'Достичь медиа-охвата 1000.', icon: '📺' },
    { id: 'starIcon', name: 'Икона толпы', desc: 'Завербовать 5 уровней звёзд.', icon: '⭐' },
    { id: 'themeMaster', name: 'Все краски тьмы', desc: 'Открыть 3 темы оформления.', icon: '🎨' },
  ];

  DATA.COUNTRIES = [
    { id: 'russia', name: 'Россия', desc: 'Просторы, где верят тихо и до конца.', icon: '❄', cost: 2400, income: 2.4, cities: ['Москва', 'Санкт-Петербург', 'Новосибирск'], difficulty: 1.00, mapX: 20, mapY: 1, mapW: 8, mapH: 3 },
    { id: 'germany', name: 'Германия', desc: 'Порядок, пиво и очень серьёзные собрания.', icon: '🏛', cost: 14000, income: 11, cities: ['Берлин', 'Мюнхен', 'Гамбург'], difficulty: 1.05, mapX: 15, mapY: 6, mapW: 2, mapH: 2 },
    { id: 'france', name: 'Франция', desc: 'Революции здесь начинаются с листовок.', icon: '🚩', cost: 90000, income: 55, cities: ['Париж', 'Марсель', 'Лион'], difficulty: 1.10, mapX: 14, mapY: 8, mapW: 2, mapH: 2 },
    { id: 'uk', name: 'Великобритания', desc: 'Туман, клубы и старые тайные общества.', icon: '🌫', cost: 450000, income: 230, cities: ['Лондон', 'Манчестер', 'Глазго'], difficulty: 1.15, mapX: 13, mapY: 6, mapW: 2, mapH: 2 },
    { id: 'italy', name: 'Италия', desc: 'Колыбель чужих богов — и идеальное место для своих.', icon: '🏛', cost: 2000000, income: 900, cities: ['Рим', 'Милан', 'Неаполь'], difficulty: 1.20, mapX: 16, mapY: 8, mapW: 2, mapH: 2 },
    { id: 'usa', name: 'США', desc: 'Сорок миллионов глаз и ни одного вопроса.', icon: '★', cost: 9000000, income: 3800, cities: ['Нью-Йорк', 'Лос-Анджелес', 'Чикаго'], difficulty: 1.30, mapX: 4, mapY: 4, mapW: 5, mapH: 2 },
    { id: 'brazil', name: 'Бразилия', desc: 'Карнавал веры длится круглый год.', icon: '🌿', cost: 40000000, income: 15000, cities: ['Сан-Паулу', 'Рио-де-Жанейро', 'Бразилиа'], difficulty: 1.32, mapX: 6, mapY: 10, mapW: 2, mapH: 3 },
    { id: 'turkey', name: 'Турция', desc: 'Перекрёсток, где встречаются все проповедники.', icon: '☾', cost: 180000000, income: 60000, cities: ['Стамбул', 'Анкара', 'Измир'], difficulty: 1.36, mapX: 20, mapY: 7, mapW: 2, mapH: 2 },
    { id: 'egypt', name: 'Египет', desc: 'Тысячелетние пирамиды ждут нового культа.', icon: '☀', cost: 800000000, income: 240000, cities: ['Каир', 'Александрия', 'Луксор'], difficulty: 1.40, mapX: 15, mapY: 10, mapW: 2, mapH: 2 },
    { id: 'india', name: 'Индия', desc: 'Миллиард душ и тысяча готовых ритуалов.', icon: '✳', cost: 3500000000, income: 950000, cities: ['Мумбаи', 'Дели', 'Калькутта'], difficulty: 1.46, mapX: 22, mapY: 7, mapW: 2, mapH: 3 },
    { id: 'china', name: 'Китай', desc: 'Дисциплина, масштаб и тень на каждом углу.', icon: '🏯', cost: 15000000000, income: 3800000, cities: ['Пекин', 'Шанхай', 'Гонконг'], difficulty: 1.52, mapX: 24, mapY: 5, mapW: 3, mapH: 3 },
    { id: 'japan', name: 'Япония', desc: 'Здесь новые культы вырастают за одну ночь.', icon: '⛩', cost: 70000000000, income: 16000000, cities: ['Токио', 'Осака', 'Киото'], difficulty: 1.58, mapX: 28, mapY: 5, mapW: 2, mapH: 2 },
    { id: 'australia', name: 'Австралия', desc: 'Последний континент, который ещё не слышал Пакта.', icon: '☀', cost: 300000000000, income: 65000000, cities: ['Сидней', 'Мельбурн', 'Канберра'], difficulty: 1.65, mapX: 25, mapY: 13, mapW: 4, mapH: 3 },
  ];
  DATA.COUNTRY_BY_ID = {};
  DATA.COUNTRIES.forEach((c) => { DATA.COUNTRY_BY_ID[c.id] = c; });

  DATA.SPHERES = [
    { id: 'streets', name: 'Улица', desc: 'Народные кварталы и уличные проповеди.', costFactor: 0.55 },
    { id: 'faith', name: 'Вера', desc: 'Храмы и культы под знаменем Пакта.', costFactor: 0.85 },
    { id: 'media', name: 'СМИ', desc: 'Газеты, каналы и ленты новостей.', costFactor: 1.05 },
    { id: 'money', name: 'Бизнес', desc: 'Банки, заводы и торговые сети.', costFactor: 1.25 },
    { id: 'power', name: 'Власть', desc: 'Парламенты, суды и силовые структуры.', costFactor: 1.55 },
    { id: 'stars', name: 'Звёзды', desc: 'Кумиры, артисты и телеведущие.', costFactor: 1.85 },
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
    { id: 'raid', name: 'Налёт на убежище', desc: 'Боевые группы врываются в молельни и ломают всё, что горит.', icon: '🏃', costFactor: 0.08, difficulty: 1.0, cooldown: 20, requiresMedia: 0, requiresStar: 0 },
    { id: 'arson', name: 'Поджог убежища', desc: 'Ночь, керосин и ни одного свидетеля.', icon: '🔥', costFactor: 0.05, difficulty: 0.85, cooldown: 30, requiresMedia: 0, requiresStar: 0 },
    { id: 'purge', name: 'Истребление', desc: 'Не оставлять никого, кто мог бы рассказать.', icon: '💀', costFactor: 0.18, difficulty: 1.35, cooldown: 60, requiresMedia: 0, requiresStar: 0 },
    { id: 'archives', name: 'Сжигание архивов', desc: 'Их книги, родословные и тайны превращаются в пепел.', icon: '🗃', costFactor: 0.10, difficulty: 1.0, cooldown: 45, requiresMedia: 0, requiresStar: 0 },
    { id: 'indoctrinate', name: 'Пропаганда вглубь секты', desc: 'Свои же жрецы начинают шептать, что Пакт сильнее.', icon: '👥', costFactor: 0.12, difficulty: 1.1, cooldown: 50, requiresMedia: 0, requiresStar: 0 },
    { id: 'blackPR', name: 'Пропаганда о вреде в СМИ', desc: 'Завтра все газеты напишут, что эта секта — ядовитая.', icon: '📣', costFactor: 0.07, difficulty: 0.9, cooldown: 40, requiresMedia: 10, requiresStar: 0 },
    { id: 'bribe', name: 'Подкуп жрецов', desc: 'Золото открывает двери, которые не открывает вера.', icon: '💵', costFactor: 0.06, difficulty: 0.7, cooldown: 35, requiresMedia: 0, requiresStar: 0 },
    { id: 'espionage', name: 'Шпионаж', desc: 'Наши люди уже внутри. Они слушают и запоминают.', icon: '👁', costFactor: 0.03, difficulty: 0.5, cooldown: 25, requiresMedia: 0, requiresStar: 0 },
    { id: 'relicTheft', name: 'Похищение реликвии', desc: 'Из-под алтаря — в мешок, из мешка — в крипту Пакта.', icon: '💎', costFactor: 0.20, difficulty: 1.5, cooldown: 90, requiresMedia: 0, requiresStar: 0 },
    { id: 'exposure', name: 'Публичное разоблачение', desc: 'Звезда выходит на сцену и называет их имена.', icon: '🌟', costFactor: 0.15, difficulty: 1.25, cooldown: 120, requiresMedia: 0, requiresStar: 1 },
    { id: 'crusade', name: 'Крестовый поход на секту', desc: 'Тысячи верных идут на чужой алтарь с факелами.', icon: '🛡', costFactor: 0.50, difficulty: 2.0, cooldown: 300, requiresMedia: 0, requiresStar: 0 },
  ];
  DATA.RAID_OP_BY_ID = {};
  DATA.RAID_OPS.forEach((o) => { DATA.RAID_OP_BY_ID[o.id] = o; });

  DATA.RAID_TARGETS = [
    { id: 'crimsonCross', name: 'Орден Багрового Креста', flavor: 'Воинствующие фанатики, сжигающие всё, что не похоже на их крест.', icon: '✝', basePower: 3000, baseArchives: 3 },
    { id: 'voidBrethren', name: 'Братство Пустоты', flavor: 'Они верят, что мир — ошибка, которую нужно стереть.', icon: '◌', basePower: 45000, baseArchives: 4 },
    { id: 'glassEye', name: 'Культ Стеклянного Глаза', flavor: 'Смотрят на тебя через каждого прохожего.', icon: '👁', basePower: 900000, baseArchives: 5 },
    { id: 'lastDay', name: 'Церковь Последнего Дня', flavor: 'Продаёт конец света в рассрочку.', icon: '🌅', basePower: 25000000, baseArchives: 6 },
    { id: 'silenceLegion', name: 'Легион Молчания', flavor: 'Никто не слышал, как они пришли. Никто не услышит, как уйдут.', icon: '🤫', basePower: 600000000, baseArchives: 8 },
    { id: 'blackStar', name: 'Дети Чёрной Звезды', flavor: 'Их пророк родился до звёзд и обещал вернуться после.', icon: '✦', basePower: 15000000000, baseArchives: 10 },
    { id: 'mainRival', name: 'Главный соперник', flavor: 'Твой главный враг в борьбе за души. Его можно ослабить теми же операциями, что и чужие секты.', icon: '🚩', basePower: 0, baseArchives: 5, isMainRival: true },
  ];
  DATA.RAID_TARGET_BY_ID = {};
  DATA.RAID_TARGETS.forEach((t) => { DATA.RAID_TARGET_BY_ID[t.id] = t; });
  DATA.CRUSADE_BOOSTS = [2.0, 2.5, 3.0, 4.0, 5.0];

  DATA.ABYSS_BLESSINGS = [
    { id: 'rage1', branch: 'rage', branchName: 'Ярость', rank: 1, name: 'Клык бездны', flavor: 'Первый укус тьмы делает отряды смелее.', icon: '🔥', value: 0.15, cost: 1, requires: null },
    { id: 'rage2', branch: 'rage', branchName: 'Ярость', rank: 2, name: 'Жажда крови', flavor: 'Чем больше чужих сект пало, тем громче зов.', icon: '🩸', value: 0.25, cost: 2, requires: 'rage1' },
    { id: 'rage3', branch: 'rage', branchName: 'Ярость', rank: 3, name: 'Гнев Пакта', flavor: 'Сам Пакт ведёт твои отряды в бой.', icon: '🛡', value: 0.40, cost: 3, requires: 'rage2' },
    { id: 'greed1', branch: 'greed', branchName: 'Алчность', rank: 1, name: 'Медная жила', flavor: 'Бездна щедра к тем, кто умеет брать.', icon: '💰', value: 0.10, cost: 1, requires: null },
    { id: 'greed2', branch: 'greed', branchName: 'Алчность', rank: 2, name: 'Золотой поток', flavor: 'Влияние течёт рекой в твою казну.', icon: '💵', value: 0.20, cost: 2, requires: 'greed1' },
    { id: 'greed3', branch: 'greed', branchName: 'Алчность', rank: 3, name: 'Сокровищница бездны', flavor: 'То, что попало сюда, уже никогда не вернётся.', icon: '👑', value: 0.35, cost: 3, requires: 'greed2' },
    { id: 'mystery1', branch: 'mystery', branchName: 'Тайна', rank: 1, name: 'Шёпот порогов', flavor: 'Стены стран начинают шептать твоё имя.', icon: '👁', value: 0.10, cost: 1, requires: null },
    { id: 'mystery2', branch: 'mystery', branchName: 'Тайна', rank: 2, name: 'Тропы тьмы', flavor: 'Твои люди проходят туда, где нет дверей.', icon: '🗝', value: 0.15, cost: 2, requires: 'mystery1' },
    { id: 'mystery3', branch: 'mystery', branchName: 'Тайна', rank: 3, name: 'Печать тайны', flavor: 'Ни одна сфера не укроется от взгляда бездны.', icon: '✨', value: 0.25, cost: 3, requires: 'mystery2' },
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
    { id: 'bloodCandle', name: 'Кровавая свеча', desc: '×2 ко всему доходу на 15 минут.', icon: '🕯', pay: 'trophies', price: 4 },
    { id: 'terrorSeal', name: 'Печать террора', desc: '×1,5 к силе рейдов на 15 минут.', icon: '🛡', pay: 'essence', price: 1 },
    { id: 'trophyCrate', name: 'Ящик трофеев', desc: '+2 трофея за 1 эссенцию.', icon: '📦', pay: 'essence', price: 1 },
    { id: 'darkExchange', name: 'Тёмный обмен', desc: '+1 эссенция бездны за 3 трофея.', icon: '🔄', pay: 'trophies', price: 3 },
  ];
  DATA.MARKET_BY_ID = {};
  DATA.MARKET_LOTS.forEach((l) => { DATA.MARKET_BY_ID[l.id] = l; });

  DATA.TREASURY = { influencePerTrophy: 500000, trophiesPerEssence: 4, influencePerEssence: 10000000 };

  DATA.OMENS = [
    { id: 'bloodDawn', name: 'Кровавый рассвет', desc: 'Небо наливается кровью, и каждая проповедь приносит вдвое больше. Доход секты ×2 на 10 минут.', short: 'доход ×2 на 10 минут', icon: '🌅' },
    { id: 'abyssWhisper', name: 'Шёпот бездны', desc: 'Тьма шепчет на языке, которого нет. Из глубины поднимается эссенция бездны: +1 эссенция.', short: 'эссенция бездны +1', icon: '🌊' },
    { id: 'mapShadow', name: 'Тень на карте', desc: 'Тень накрывает города, и слова проповеди звучат вдвое громче. Сила проповедей ×2 на 10 минут.', short: 'сила проповедей ×2 на 10 минут', icon: '🗺' },
    { id: 'abyssHunger', name: 'Голод бездны', desc: 'Бездна требует добычи — и отдаёт военный трофей в казну: +1 трофей.', short: 'трофей +1', icon: '🛡' },
  ];
  DATA.OMEN_BY_ID = {};
  DATA.OMENS.forEach((o) => { DATA.OMEN_BY_ID[o.id] = o; });

  DATA.SHRINES = [
    { id: 'tear', name: 'Слеза бездны', kind: 'income', kindTitle: 'к доходу', value: 0.06, dismantle: 2, glyph: ['...#...', '..#.#..', '..#.#..', '.#...#.', '.#...#.', '..#.#..', '...#...'] },
    { id: 'nail', name: 'Кровавый гвоздь', kind: 'raid', kindTitle: 'к силе рейдов', value: 0.08, dismantle: 2, glyph: ['..###..', '...#...', '...#...', '...#...', '...#...', '...#...', '..###..'] },
    { id: 'ash', name: 'Пепел мученика', kind: 'events', kindTitle: 'к наградам событий', value: 0.06, dismantle: 2, glyph: ['...#...', '..#.#..', '..###..', '.#####.', '.##.##.', '..###..', '...#...'] },
    { id: 'candle', name: 'Чёрная свеча', kind: 'income', kindTitle: 'к доходу', value: 0.04, dismantle: 2, glyph: ['...#...', '..#.#..', '..###..', '...#...', '...#...', '...#...', '..###..'] },
    { id: 'cross', name: 'Крест отступника', kind: 'income', kindTitle: 'к доходу', value: 0.08, dismantle: 3, glyph: ['...#...', '...#...', '...#...', '#######', '...#...', '...#...', '...#...'] },
    { id: 'chalice', name: 'Чаша пролитой крови', kind: 'raid', kindTitle: 'к силе рейдов', value: 0.10, dismantle: 3, glyph: ['#######', '.#####.', '..###..', '...#...', '...#...', '...#...', '..###..'] },
    { id: 'eye', name: 'Око святого', kind: 'inquisition', kindTitle: 'к шансу инквизиции', value: 0.05, dismantle: 2, glyph: ['.......', '..###..', '.#####.', '##.#.##', '.#####.', '..###..', '.......'] },
    { id: 'bell', name: 'Язык колокола', kind: 'events', kindTitle: 'к наградам событий', value: 0.08, dismantle: 3, glyph: ['...#...', '..###..', '..###..', '.#####.', '.#####.', '#######', '...#...'] },
    { id: 'crown', name: 'Терновый венец', kind: 'income', kindTitle: 'к доходу', value: 0.10, dismantle: 3, glyph: ['.......', '#.#.#.#', '.#####.', '#.#.#.#', '.#####.', '#.#.#.#', '.......'] },
    { id: 'key', name: 'Ключ от склепа', kind: 'raid', kindTitle: 'к силе рейдов', value: 0.12, dismantle: 3, glyph: ['..###..', '.#...#.', '.#...#.', '..###..', '...#...', '...#...', '..##...'] },
    { id: 'seal', name: 'Пепельная печать', kind: 'inquisition', kindTitle: 'к шансу инквизиции', value: 0.06, dismantle: 3, glyph: ['.#####.', '#######', '###.###', '##...##', '###.###', '#######', '.#####.'] },
    { id: 'halo', name: 'Ржавый нимб', kind: 'events', kindTitle: 'к наградам событий', value: 0.10, dismantle: 3, glyph: ['..###..', '.#...#.', '#.....#', '#.....#', '#.....#', '.#...#.', '..###..'] },
  ];
  DATA.SHRINE_BY_ID = {};
  DATA.SHRINES.forEach((s) => { DATA.SHRINE_BY_ID[s.id] = s; });

  DATA.UPGRADE_COSTS_SHRINE = [1, 2, 4];
  DATA.SHRINE_MAX_LEVEL = 3;

  DATA.MISSIONS = { maxActive: 3, costFactor: 0.12, minCost: 100, baseDuration: 180, step: 20, maxSteps: 10, baseChance: 0.95, chanceStep: 0.75, minChance: 0.35, maxChance: 0.90, discount: 0.85, dropChance: 0.35 };

  DATA.TEMPLE = { maxShields: 3, minInterval: 25 * 60, maxInterval: 45 * 60, penaltyDuration: 15 * 60, penaltyFactor: 0.5, trophyCost: 1, leaveChance: 0.5 };
  DATA.RELIQUARY_DROPS = { abyss: 0.5, inquisition: 0.3, omen: 0.35 };

  DATA.FESTIVALS = [
    { id: 0, name: 'Пост пепла', short: 'ПН', bonusText: '+50% к доходу стран', flavor: 'Пепел удобряет почву: страны мира приносят больше обычного.', icon: '🌫', kind: 'countryIncome', multiplier: 1.5, isFeast: false },
    { id: 1, name: 'День десятины', short: 'ВТ', bonusText: '+50% к доходу учеников', flavor: 'Каждый ученик несёт в казну больше, чем вчера.', icon: '％', kind: 'followerIncome', multiplier: 1.5, isFeast: true },
    { id: 2, name: 'Ночь свечей', short: 'СР', bonusText: '×2 к силе проповеди', flavor: 'Тьма отступает, и слова звучат вдвое громче.', icon: '🕯', kind: 'tapPower', multiplier: 2.0, isFeast: true },
    { id: 3, name: 'Великое бдение', short: 'ЧТ', bonusText: '×2 к ученикам в секунду', flavor: 'Секта не спит — и ряды её растут вдвое быстрее.', icon: '🌙', kind: 'followerRate', multiplier: 2.0, isFeast: true },
    { id: 4, name: 'Кровавая пятница', short: 'ПТ', bonusText: '×2 к силе рейдов', flavor: 'В этот день чужие алтари горят ярче.', icon: '🛡', kind: 'raidPower', multiplier: 2.0, isFeast: false },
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

  root.DP_DATA = DATA;
  if (typeof module !== 'undefined' && module.exports) module.exports = DATA;
})(typeof window !== 'undefined' ? window : globalThis);
