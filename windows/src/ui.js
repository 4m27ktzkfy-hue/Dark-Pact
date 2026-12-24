/* Dark Pact — интерфейс Windows-порта */
(function () {
  'use strict';
  const DATA = window.DP_DATA;
  const Fmt = window.DPFmt;
  const game = new window.DarkPactGame(window.localStorage);
  window.__darkPactGame = game;

  const ui = {
    tab: 'temple',
    upgradeCat: 'sermon',
    modal: null,
    _renderedTab: null,
    pointerDown: false,
    resetConfirm: false,
    rebirthConfirm: false,
  };

  const TABS = [
    { id: 'temple', title: 'Храм', icon: '🔥' },
    { id: 'disciples', title: 'Ученики', icon: '👥' },
    { id: 'rituals', title: 'Обряды', icon: '🌙' },
    { id: 'world', title: 'Мир', icon: '🗺' },
    { id: 'raids', title: 'Рейды', icon: '🛡' },
    { id: 'more', title: 'Ещё', icon: '⚙' },
  ];

  function esc(str) {
    return String(str).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  }

  function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }

  function timer(sec) {
    const s = Math.max(0, Math.floor(sec));
    if (s >= 3600) return Math.floor(s / 3600) + ' ч ' + Math.floor((s % 3600) / 60) + ' мин';
    return Fmt.clock(s);
  }

  function stat(label, value, cls) {
    return '<div class="stat-line"><span class="lbl">' + esc(label) + '</span><span class="val ' + (cls || '') + '">' + value + '</span></div>';
  }

  function themeDef() {
    return DATA.THEME_BY_ID[game.state.theme] || DATA.THEMES[0];
  }

  function applyTheme() {
    const p = themeDef().palette;
    const root = document.documentElement.style;
    root.setProperty('--bg', p.bg);
    root.setProperty('--panel', p.panel);
    root.setProperty('--panel-hi', p.panelHi);
    root.setProperty('--purple', p.purple);
    root.setProperty('--red', p.red);
    root.setProperty('--red-bright', p.redBright);
    root.setProperty('--amber', p.amber);
    root.setProperty('--amber-hi', p.amberHi);
    root.setProperty('--bone', p.bone);
    root.setProperty('--dim', p.dim);
    root.setProperty('--glow', p.glow);
  }

  // ---------- Тосты ----------
  let toastTimer = null;
  function toast(text) {
    const root = document.getElementById('toast-root');
    if (!root) return;
    const div = document.createElement('div');
    div.className = 'toast';
    div.textContent = text;
    root.appendChild(div);
    while (root.children.length > 3) root.removeChild(root.firstChild);
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => root.removeChild(div), 2200);
  }

  // ---------- Верхняя панель и вкладки ----------
  function renderTopbar() {
    const el = document.getElementById('topbar');
    if (!el) return;
    const s = game.state;
    el.innerHTML =
      '<div class="topbar-main">' +
        '<div class="grow">' +
          '<div class="topbar-infl">✦ ' + Fmt.n(s.influence) + '</div>' +
          '<div class="topbar-sub">👥 ' + Fmt.n(s.followers) + ' учеников · +' + Fmt.rate(game.incomePerSecond) + ' /с</div>' +
        '</div>' +
        '<div class="topbar-emblem">' + themeDef().icon + '</div>' +
      '</div>' +
      '<div class="topbar-res">' +
        '<span>Сила рейда: <b>' + Fmt.n(game.raidPower) + '</b></span>' +
        '<span>Трофеи: <b>' + s.raidTrophies + '</b></span>' +
        '<span>Эссенция: <b>' + s.abyssEssence + '</b></span>' +
        '<span>Печати: <b>' + s.seals + '</b></span>' +
      '</div>';
  }

  function renderTabs() {
    const el = document.getElementById('tabbar');
    if (!el) return;
    el.innerHTML = TABS.map((t) =>
      '<button class="tab-btn ' + (ui.tab === t.id ? 'active' : '') + '" data-act="tab" data-tab="' + t.id + '">' +
        '<span class="ico">' + t.icon + '</span><span>' + t.title + '</span>' +
      '</button>'
    ).join('');
  }

  // ---------- Общие блоки ----------
  function activeBuffs() {
    const now = Date.now();
    const buffs = [];
    for (const r of DATA.RITUALS) {
      const end = game.state.ritualEnds[r.id] || 0;
      if (end > now) buffs.push(r.icon + ' ' + r.name + ' · ' + Fmt.clock((end - now) / 1000));
    }
    if (game.omenIncomeActive) buffs.push('🌅 Кровавый рассвет ×2 · ' + Fmt.clock((game.state.omenIncomeEnds - now) / 1000));
    if (game.omenTapActive) buffs.push('🗺 Тень на карте ×2 · ' + Fmt.clock((game.state.omenTapEnds - now) / 1000));
    if (game.blackMarketIncomeMultiplier > 1) buffs.push('🕯 Кровавая свеча ×2 · ' + Fmt.clock((game.state.blackMarketIncomeEnds - now) / 1000));
    if (game.blackMarketRaidMultiplier > 1) buffs.push('🛡 Печать террора ×1,5 · ' + Fmt.clock((game.state.blackMarketRaidEnds - now) / 1000));
    if (game.templeRaidPenaltyActive) buffs.push('🔒 Облава: доход учеников и СМИ ×0,5 · ' + Fmt.clock(game.templeRaidPenaltyRemaining(now)));
    return buffs;
  }

  function sectionTitle(main, sub) {
    return '<div class="section-title"><div class="st-main">' + main + '</div>' + (sub ? '<div class="st-sub">' + sub + '</div>' : '') + '</div>';
  }

  // ======================================================================
  //  Вкладка «Храм»
  // ======================================================================
  function viewTemple() {
    const s = game.state;
    const festival = game.currentFestival();
    const buffs = activeBuffs();
    const incomes = game.incomeBreakdown();
    const remain = game.templeRaidRemaining();
    const penalty = game.templeRaidPenaltyRemaining();
    const canShieldT = game.canPlaceTempleShieldWithTrophies();
    const canShieldI = game.canPlaceTempleShieldWithInfluence();
    const foundShrines = Object.keys(s.shrineInventory || {}).length;
    return (
      sectionTitle('ПРОПОВЕДЬ У АЛТАРЯ', 'Тапни по алтарю: каждая проповедь приносит влияние и учеников.') +
      (buffs.length ? '<div class="panel amber"><div class="row wrap">' + buffs.map((b) => '<span class="badge">' + esc(b) + '</span>').join('') + '</div></div>' : '') +
      '<div class="altar-wrap"><canvas id="altar-canvas" class="altar-canvas" width="220" height="220" data-act="tap" aria-label="Алтарь — проповедь"></canvas></div>' +
      '<div style="text-align:center">' +
        '<div class="amber-text" style="font-size:11px">За проповедь: +' + Fmt.rate(game.tapValue) + ' влияния</div>' +
        (game.followersPerTap > 0 ? '<div class="small muted">+' + Fmt.rate(game.followersPerTap) + ' учеников за проповедь</div>' : '') +
      '</div>' +
      '<div class="grid2">' +
        (incomes.length
          ? incomes.map((x) => '<div class="panel" style="padding:6px 8px"><div class="tiny muted">' + x.label + '</div><div class="small amber-text">+' + Fmt.rate(x.value) + ' /с</div></div>').join('')
          : '<div class="panel small muted" style="grid-column:1/-1">Доход появится, когда придут первые ученики.</div>') +
      '</div>' +
      '<div class="panel ' + (penalty > 0 ? 'red' : 'amber') + '">' +
        '<div class="row">' +
          '<span style="font-size:16px">' + (penalty > 0 ? '🔒' : '🔐') + '</span>' +
          '<div class="grow">' +
            '<div class="small bone">ЗАЩИТА ХРАМА</div>' +
            (penalty > 0
              ? '<div class="tiny red-text">Облава идёт: доход учеников и СМИ ×0,5 · ' + Fmt.clock(penalty) + '</div>'
              : '<div class="tiny amber-text">До облавы: ' + Fmt.clock(remain) + '</div>') +
          '</div>' +
          '<div class="no-wrap">' + [0, 1, 2].map((i) => '<span style="opacity:' + (i < s.templeShields ? 1 : 0.35) + '">🛡</span>').join('') + '</div>' +
        '</div>' +
        (s.templeShields >= DATA.TEMPLE.maxShields
          ? '<div class="tiny amber-text">Обереги выставлены: ' + s.templeShields + ' из ' + DATA.TEMPLE.maxShields + '. Каждый отбивает одну облаву.</div>'
          : '<div class="row">' +
              '<button class="btn panel-btn small-btn flex-btn" data-act="shield-trophy"' + (canShieldT ? '' : ' disabled') + '>ЩИТ ЗА ' + DATA.TEMPLE.trophyCost + ' ТРОФ.</button>' +
              '<button class="btn small-btn flex-btn" data-act="shield-influence"' + (canShieldI ? '' : ' disabled') + '>ЩИТ ЗА ' + Fmt.n(game.templeShieldInfluenceCost()) + ' ВЛИЯНИЯ</button>' +
            '</div>') +
      '</div>' +
      '<div class="row">' +
        '<button class="btn panel-btn small-btn flex-btn" data-act="open" data-modal="calendar">📅 КАЛЕНДАРЬ<span class="sub">' + festival.name + '</span></button>' +
        '<button class="btn panel-btn small-btn flex-btn" data-act="open" data-modal="reliquary">📦 РЕЛИКВАРИЙ<span class="sub">Святынь: ' + foundShrines + ' из ' + DATA.SHRINES.length + '</span></button>' +
        '<button class="btn panel-btn small-btn flex-btn" data-act="open" data-modal="omen">✨ ЗНАМЕНИЕ<span class="sub">' + (s.omenChosen ? 'Выбрано' : 'Ждёт выбора') + '</span></button>' +
      '</div>' +
      '<button class="btn" data-act="tap">ПРОПОВЕДОВАТЬ<span class="sub">+' + Fmt.n(game.tapValue) + ' влияния</span></button>'
    );
  }

  // ======================================================================
  //  Вкладка «Ученики»
  // ======================================================================
  function upgradeCard(def) {
    const lvl = game.level(def.id);
    const maxed = game.isUpgradeMaxed(def);
    const unlocked = game.isUpgradeUnlocked(def);
    const cost = game.upgradeCost(def);
    const cd = game.upgradeCooldownRemaining(def);
    const can = game.canBuyUpgrade(def);
    let req = '';
    if (!unlocked) req = '<div class="tiny red-text">' + esc(game.upgradeRequirementText(def)) + '</div>';
    let button;
    if (maxed) {
      button = '<button class="btn panel-btn small-btn" disabled>МАКСИМУМ</button>';
    } else if (cd > 0) {
      button = '<button class="btn panel-btn small-btn" disabled>ОТКАТ ' + Fmt.clock(cd) + '</button>';
    } else {
      button = '<button class="btn ' + (can ? '' : 'panel-btn') + ' small-btn" data-act="buy-upgrade" data-id="' + def.id + '"' + (can ? '' : ' disabled') + '>КУПИТЬ<span class="sub">' + Fmt.n(cost) + ' влияния</span></button>';
    }
    return (
      '<div class="card">' +
        '<div class="row between"><div class="small bone grow">' + esc(def.name) + '</div><div class="tiny amber-text no-wrap">ур. ' + lvl + '/' + def.maxLevel + '</div></div>' +
        '<div class="tiny muted">' + esc(def.flavor) + '</div>' +
        '<div class="tiny amber-text">' + esc(perLevelText(def)) + '</div>' +
        req + button +
      '</div>'
    );
  }

  function perLevelText(def) {
    const v = def.val;
    switch (def.eff) {
      case 'tapAdd': return 'Сила проповеди +' + Fmt.n(v) + ' за ур.';
      case 'tapMult': return 'Сила проповеди ×' + Fmt.rate(v) + ' за ур.';
      case 'followerTapAdd': return 'Учеников за проповедь +' + Fmt.rate(v) + ' за ур.';
      case 'followerRateAdd': return 'Учеников в секунду +' + Fmt.rate(v) + ' за ур.';
      case 'followerIncomeAdd': return 'Доход с ученика +' + Fmt.rate(v) + ' за ур.';
      case 'followerIncomeMult': return 'Доход учеников ×' + Fmt.rate(v) + ' за ур.';
      case 'allMult': return 'Весь доход ×' + Fmt.rate(v) + ' за ур.';
      case 'countryMult': return 'Доход стран ×' + Fmt.rate(v) + ' за ур.';
      case 'acolyteMult': return 'Сила служек ×' + Fmt.rate(v) + ' за ур.';
      case 'eventRewardAdd': return 'Награды всплесков +' + Fmt.rate(v * 100) + '% за ур.';
      case 'eventRateMul': return 'Всплески чаще: интервал ×' + Fmt.rate(v) + ' за ур.';
      case 'ritualPowerMult': return 'Сила обрядов ×' + Fmt.rate(v) + ' за ур.';
      case 'raidPowerAdd': return 'Сила рейдов +' + Fmt.rate(v * 100) + '% за ур.';
      case 'sphereEfficiencyAdd': return 'Операции в странах +' + Fmt.rate(v * 100) + '% за ур.';
      case 'mediaReachAdd': return 'Медиа-охват +' + Fmt.n(v) + ' за ур.';
      case 'starPowerAdd': return 'Сила звёзд +' + Fmt.rate(v * 100) + '% за ур.';
      case 'costReduce': return 'Цены стран и операций −' + Fmt.rate(v * 100) + '% за ур.';
      default: return '';
    }
  }

  function viewDisciples() {
    const s = game.state;
    const cat = DATA.UPGRADE_CATS.find((c) => c.id === ui.upgradeCat) || DATA.UPGRADE_CATS[0];
    const list = DATA.UPGRADES.filter((u) => u.cat === cat.id && (game.isUpgradeUnlocked(u) || s.totalInfluence >= u.unlockAt));
    const acolyteCost = game.acolyteCost();
    return (
      sectionTitle('УЧЕНИКИ', 'Паства, улучшения и слуги Пакта. Всё, что покупается за влияние, работает на доход и рейды.') +
      '<div class="panel amber">' +
        stat('Учеников', Fmt.n(s.followers), 'bone') +
        stat('Учеников в секунду', '+' + Fmt.rate(game.followersPerSecond), 'amber-text') +
        stat('Учеников за проповедь', '+' + Fmt.rate(game.followersPerTap)) +
        stat('Доход секты', '+' + Fmt.rate(game.incomePerSecond) + ' /с', 'amber-text') +
        stat('Медиа-охват', Fmt.n(game.mediaReach)) +
        stat('Звёзд завербовано', String(game.starsTotalLevels)) +
      '</div>' +
      '<div class="panel">' +
        '<div class="row between"><div class="small bone">Служки: ' + s.acolytes + '</div><div class="tiny amber-text">+' + Fmt.rate(game.acolyteIncomePerSecond) + ' /с</div></div>' +
        '<div class="tiny muted">Служки сами проводят проповедь раз в секунду — без вашего участия.</div>' +
        '<button class="btn small-btn" data-act="hire-acolyte"' + (s.influence >= acolyteCost ? '' : ' disabled') + '>НАНЯТЬ СЛУЖКУ<span class="sub">' + Fmt.n(acolyteCost) + ' влияния</span></button>' +
      '</div>' +
      '<div class="row">' +
        '<button class="btn panel-btn small-btn flex-btn" data-act="open" data-modal="mediaStars">📺 СМИ И ЗВЁЗДЫ</button>' +
        '<button class="btn panel-btn small-btn flex-btn" data-act="open" data-modal="relics">💎 РЕЛИКВИИ · ×' + Fmt.rate(game.relicMultiplier) + '</button>' +
      '</div>' +
      '<div class="chip-grid">' +
        DATA.UPGRADE_CATS.map((c) =>
          '<button class="chip ' + (ui.upgradeCat === c.id ? 'active' : '') + '" data-act="upgrade-cat" data-cat="' + c.id + '">' + c.icon + ' ' + c.short + '</button>'
        ).join('') +
      '</div>' +
      list.map(upgradeCard).join('') +
      (list.length === 0 ? '<div class="panel small muted">В этой ветви пока нечего покупать — накопите больше влияния.</div>' : '')
    );
  }

  // ======================================================================
  //  Вкладка «Обряды»
  // ======================================================================
  function viewRituals() {
    const now = Date.now();
    const s = game.state;
    return (
      sectionTitle('ОБРЯДЫ', 'Шесть обрядов за влияние. У каждого свой откат, а сильные обряды требуют накопленного влияния.') +
      '<div class="panel amber">' +
        stat('Влияние', Fmt.n(s.influence), 'amber-text') +
        stat('Сила обрядов', '×' + Fmt.rate(game.ritualPower)) +
        stat('Активных обрядов', String(DATA.RITUALS.filter((r) => (s.ritualEnds[r.id] || 0) > now).length)) +
      '</div>' +
      DATA.RITUALS.map((r) => {
        const locked = s.totalInfluence < r.unlockAt;
        const cd = game.ritualCooldownRemaining(r, now);
        const activeEnd = s.ritualEnds[r.id] || 0;
        const active = activeEnd > now;
        const can = game.canCastRitual(r, now);
        return (
          '<div class="card ' + (active ? 'amber' : locked ? 'locked' : '') + '">' +
            '<div class="row"><span style="font-size:18px">' + r.icon + '</span><div class="grow"><div class="small bone">' + esc(r.name) + '</div><div class="tiny amber-text">' + esc(r.effectDesc) + '</div></div>' +
              (active ? '<span class="badge">' + Fmt.clock((activeEnd - now) / 1000) + '</span>' : '') +
            '</div>' +
            (locked
              ? '<div class="tiny muted">Откроется при ' + Fmt.n(r.unlockAt) + ' всего влияния</div>'
              : cd > 0
                ? '<button class="btn panel-btn small-btn" disabled>ОТКАТ ' + Fmt.clock(cd) + '</button>'
                : '<button class="btn small-btn" data-act="ritual" data-id="' + r.id + '"' + (can ? '' : ' disabled') + '>ПРОВЕСТИ<span class="sub">' + Fmt.n(r.cost) + ' влияния</span></button>') +
          '</div>'
        );
      }).join('')
    );
  }

  // ======================================================================
  //  Вкладка «Мир»
  // ======================================================================
  function viewWorld() {
    const s = game.state;
    const captured = game.capturedCountryCount;
    const activeMissions = s.missions.length;
    const discounts = s.missionCompletedCountries.length;
    const avgRow = (sphere) => {
      if (!s.ownedCountries.length) return 0;
      let sum = 0;
      for (const id of s.ownedCountries) sum += game.sphereSegmentsOf(id, sphere.id);
      return sum / s.ownedCountries.length / DATA.SPHERE_SEGMENTS * 100;
    };
    return (
      sectionTitle('КАРТА МИРА', '13 реальных стран. Обращай страны через сферы влияния: улицу, веру, СМИ, бизнес, власть и звёзд.') +
      '<div class="world-map"><canvas id="world-map-canvas" width="320" height="180"></canvas></div>' +
      '<div class="panel amber">' +
        stat('Стран под началом', s.ownedCountries.length + ' из ' + DATA.COUNTRIES.length) +
        stat('Полностью под Пактом', captured + ' из ' + DATA.COUNTRIES.length, captured > 0 ? 'amber-text' : '') +
        stat('Сфер под контролем', game.controlledSphereCount + ' из ' + (DATA.COUNTRIES.length * DATA.SPHERES.length)) +
        stat('Доход стран', '+' + Fmt.rate(game.countryIncomePerSecond) + ' /с', 'amber-text') +
        stat('Общий доход секты', '+' + Fmt.rate(game.incomePerSecond) + ' /с', 'amber-text') +
        stat('Главный соперник', 'сила ' + Fmt.n(game.raidState('mainRival').power)) +
      '</div>' +
      '<div class="panel">' +
        '<div class="small muted" style="text-align:center;margin-bottom:6px">ЗАХВАТ МИРА ПО СФЕРАМ</div>' +
        DATA.SPHERES.map((sp) => {
          const avg = avgRow(sp);
          return '<div class="row" style="margin-top:4px"><span style="width:78px" class="tiny">' + sp.name + '</span><div class="bar grow"><i style="width:' + Math.max(2, avg) + '%"></i></div><span class="tiny amber-text" style="width:34px;text-align:right">' + Math.round(avg) + '%</span></div>';
        }).join('') +
      '</div>' +
      '<button class="nav-btn" data-act="open" data-modal="missions">' +
        '<span class="icon">✈</span><span class="grow"><span class="title">МИССИИ</span><span class="sub" style="display:block">В пути: ' + activeMissions + ' из ' + DATA.MISSIONS.maxActive + ' · скидок получено: ' + discounts + '</span></span><span class="chev">›</span>' +
      '</button>' +
      (s.finaleUnlocked ? '<button class="nav-btn" data-act="open" data-modal="finale"><span class="icon">👑</span><span class="grow"><span class="title">ЗЕМЛЯ ПОД ПАКТОМ</span><span class="sub" style="display:block">Финал открыт: все страны мира под знаменем секты.</span></span><span class="chev">›</span></button>' : '') +
      '<div class="row" style="justify-content:center"><span class="tiny muted">— СТРАНЫ —</span></div>' +
      DATA.COUNTRIES.map((def) => {
        const owned = game.countryOwned(def.id);
        const cap = game.isCountryCaptured(def.id);
        const cost = game.countryCost(def);
        return (
          '<div class="card country-row ' + (cap ? 'amber' : owned ? '' : '') + '" data-act="open" data-modal="country" data-id="' + def.id + '">' +
            '<div class="row"><span style="font-size:18px;width:24px;text-align:center">' + def.icon + '</span>' +
              '<div class="grow"><div class="small bone">' + esc(def.name) + '</div>' +
              (owned
                ? '<div class="tiny amber-text">Под Пактом · ' + Math.round(game.countrySpherePercent(def.id)) + '% · ' + game.branchCount(def.id) + '/' + def.cities.length + ' филиалов</div>'
                : '<div class="tiny muted">Обращение: ' + Fmt.n(cost) + ' влияния</div>') +
              '</div>' +
              (cap ? '<span class="badge">ЗАХВАЧЕНА</span>' : owned ? '<span class="badge">НАШЕ</span>' : '') +
            '</div>' +
          '</div>'
        );
      }).join('')
    );
  }

  // ======================================================================
  //  Вкладка «Рейды»
  // ======================================================================
  function viewRaids() {
    const s = game.state;
    return (
      sectionTitle('РЕЙДЫ И БЕЗДНА', 'Ослабляй чужие секты операциями, собирай трофеи и эссенцию бездны, проходи испытания тьмы.') +
      '<div class="panel amber">' +
        stat('Сила рейдов', Fmt.n(game.raidPower), 'amber-text') +
        stat('Военные трофеи', String(s.raidTrophies)) +
        stat('Эссенция бездны', String(s.abyssEssence)) +
        stat('Побед / поражений', s.totalRaidsWon + ' / ' + s.totalRaidsLost) +
        stat('Разгромлено сект', String(s.totalRaidsDefeated)) +
      '</div>' +
      '<div class="row">' +
        '<button class="btn panel-btn small-btn flex-btn" data-act="open" data-modal="abyssTree">🌳 ДРЕВО БЕЗДНЫ</button>' +
        '<button class="btn panel-btn small-btn flex-btn" data-act="open" data-modal="abyssTrials">🚪 ИСПЫТАНИЯ БЕЗДНЫ<span class="sub">этаж ' + (s.abyssTrialFloor + 1) + ' из ' + DATA.ABYSS_FLOORS.length + '</span></button>' +
      '</div>' +
      '<div class="row" style="justify-content:center"><span class="tiny muted">— СЕКТЫ-ЦЕЛИ —</span></div>' +
      DATA.RAID_TARGETS.map((def) => {
        const st = game.raidState(def.id);
        const maxP = def.isMainRival ? st.power : game.raidTargetMaxPower(def.id);
        const pct = maxP > 0 ? clamp(st.power / maxP * 100, 0, 100) : 0;
        return (
          '<div class="card country-row" data-act="open" data-modal="target" data-id="' + def.id + '">' +
            '<div class="row"><span style="font-size:18px;width:24px;text-align:center">' + def.icon + '</span>' +
              '<div class="grow"><div class="small bone">' + esc(def.name) + '</div>' +
                '<div class="tiny muted">' + esc(def.flavor) + '</div></div>' +
              '<span class="chev muted">›</span>' +
            '</div>' +
            '<div class="bar red"><i style="width:' + Math.max(3, pct) + '%"></i></div>' +
            '<div class="row between"><span class="tiny amber-text">Сила: ' + Fmt.n(st.power) + (def.isMainRival ? '' : ' / ' + Fmt.n(maxP)) + '</span><span class="tiny muted">Архивы: ' + st.archives + ' · разгромов: ' + st.defeated + '</span></div>' +
          '</div>'
        );
      }).join('')
    );
  }

  // ======================================================================
  //  Вкладка «Ещё»
  // ======================================================================
  function moreNav(modal, icon, title, sub) {
    return (
      '<button class="nav-btn" data-act="open" data-modal="' + modal + '">' +
        '<span class="icon">' + icon + '</span>' +
        '<span class="grow"><span class="title">' + title + '</span><span class="sub" style="display:block">' + sub + '</span></span>' +
        '<span class="chev">›</span>' +
      '</button>'
    );
  }

  function viewMore() {
    const s = game.state;
    const earned = game.sealsForRebirth();
    return (
      sectionTitle('ЕЩЁ', 'Статистика, крипта, казна, инквизиция и настройки секты.') +
      '<div class="panel ' + (earned > 0 ? 'amber' : '') + '">' +
        stat('Печатей Пакта', String(s.seals), 'amber-text') +
        stat('Перерождений', String(s.rebirths)) +
        stat('Влияния за забег', Fmt.n(s.runInfluence)) +
        stat('Перерождение принесёт', earned > 0 ? '+' + earned + ' печатей' : 'пока 0 печатей') +
        '<button class="btn small-btn" data-act="open" data-modal="prestige">🔄 ПРЕСТИЖ И ПЕЧАТИ</button>' +
      '</div>' +
      moreNav('stats', '📊', 'СТАТИСТИКА', 'Все показатели секты за всё время') +
      moreNav('sect', '⛧', 'СЕКТА', 'Профиль секты и люди, вступившие в неё') +
      moreNav('achievements', '🏆', 'ДОСТИЖЕНИЯ', 'Взято: ' + s.claimedAchievements.length + ' из ' + DATA.ACHIEVEMENTS.length) +
      moreNav('chronicle', '📜', 'ЛЕТОПИСЬ', 'Последние события мира и секты') +
      moreNav('crypt', '🔨', 'КРИПТА', 'Ковка артефактов за трофеи и влияние') +
      moreNav('treasury', '💰', 'ТЁМНАЯ КАЗНА', 'Обмен влияния, трофеев и эссенции бездны') +
      moreNav('market', '⚖', 'ЧЁРНЫЙ РЫНОК', 'Ежедневные лоты за трофеи и эссенцию') +
      moreNav('inquisition', '🔎', 'ДЕЛА ИНКВИЗИЦИИ', 'Ересь в обращённых странах · дел: ' + s.heresyCases.length) +
      moreNav('familiars', '🐈', 'ФАМИЛЬЯРЫ БЕЗДНЫ', 'Шесть фамильяров и их постоянные бонусы') +
      moreNav('settings', '⚙', 'НАСТРОЙКИ', 'Темы, звук, тактильный отклик и сброс')
    );
  }

  // ======================================================================
  //  Модальные окна
  // ======================================================================
  function modalHead(title) {
    return '<div class="modal-head"><div class="modal-title">' + title + '</div><button class="btn panel-btn small-btn" style="width:auto" data-act="close-modal">✕</button></div>';
  }
  function modalClose() {
    return '<button class="btn panel-btn" data-act="close-modal">ЗАКРЫТЬ</button>';
  }
  function needModal() {
    return '<div class="panel small muted">Данные появятся позже.</div>';
  }

  function modalCalendar() {
    const day = game.festivalWeekday();
    const f = game.currentFestival();
    const can = game.canCelebrateFestival();
    return (
      modalHead('КАЛЕНДАРЬ ПРАЗДНИКОВ') +
      '<div class="chip-grid">' +
        DATA.FESTIVALS.map((d) =>
          '<div class="chip ' + (d.id === day ? 'active' : '') + '">' + d.short + '<br>' + d.icon + '</div>'
        ).join('') +
      '</div>' +
      '<div class="card amber">' +
        '<div class="row"><span style="font-size:20px">' + f.icon + '</span><div class="grow"><div class="small bone">' + esc(f.name) + '</div><div class="tiny amber-text">' + esc(f.bonusText) + '</div></div></div>' +
        '<div class="tiny muted">' + esc(f.flavor) + '</div>' +
      '</div>' +
      '<div class="panel">' +
        stat('Смена дня через', Fmt.clock(game.secondsUntilNextDay())) +
        stat('Отмечен сегодня', can ? 'нет' : 'да', can ? '' : 'amber-text') +
      '</div>' +
      '<button class="btn" data-act="celebrate"' + (can ? '' : ' disabled') + '>ОТМЕТИТЬ ПРАЗДНИК<span class="sub">' + (f.isFeast ? 'приток учеников' : 'приток влияния') + ' · раз в день</span></button>' +
      modalClose()
    );
  }

  function modalOmen() {
    const s = game.state;
    const chosen = s.omenChosen;
    const cards = s.omenOffer.map((id) => {
      const def = DATA.OMEN_BY_ID[id];
      if (!def) return '';
      const isChosen = chosen === id;
      return (
        '<div class="card ' + (isChosen ? 'amber' : '') + '">' +
          '<div class="row"><span style="font-size:20px">' + def.icon + '</span><div class="grow"><div class="small bone">' + esc(def.name) + '</div><div class="tiny amber-text">' + esc(def.short) + '</div></div></div>' +
          '<div class="tiny muted">' + esc(def.desc) + '</div>' +
          (isChosen
            ? '<div class="badge" style="text-align:center">ВЫБРАНО</div>'
            : '<button class="btn small-btn" data-act="choose-omen" data-id="' + def.id + '"' + (chosen ? ' disabled' : '') + '>ПРИНЯТЬ</button>') +
        '</div>'
      );
    }).join('');
    return (
      modalHead('ЗНАМЕНИЕ ДНЯ') +
      '<div class="panel amber">' +
        stat('Эссенции', String(s.abyssEssence), 'amber-text') +
        stat('Новые знамения через', Fmt.clock(game.secondsUntilNextDay())) +
      '</div>' +
      cards +
      modalClose()
    );
  }

  function modalReliquary() {
    const s = game.state;
    const found = Object.keys(s.shrineInventory || {}).length;
    const bonusRows = [['income', 'Доход'], ['raid', 'Сила рейдов'], ['inquisition', 'Шанс инквизиции'], ['events', 'Награды событий']]
      .map(([kind, title]) => {
        const value = game.reliquaryBonus(kind);
        if (value <= 0) return '';
        return '<div class="stat-line"><span class="lbl">' + title + '</span><span class="val amber-text">+' + Fmt.rate(value * 100) + '%</span></div>';
      }).join('');
    const slots = s.reliquarySlots.map((id, index) => {
      if (!id || !DATA.SHRINE_BY_ID[id]) {
        return '<div class="slot empty"><span style="font-size:18px;color:var(--dim)">＋</span><span class="tiny muted">ПУСТО</span></div>';
      }
      const def = DATA.SHRINE_BY_ID[id];
      return (
        '<button class="slot" data-act="remove-shrine" data-slot="' + index + '" title="Нажми, чтобы вынуть">' +
          '<canvas data-shrine="' + def.id + '" width="54" height="54"></canvas>' +
          '<div class="tiny bone" style="line-height:1.15">' + esc(def.name.toUpperCase()) + '</div>' +
          '<div class="tiny amber-text">' + esc(game.shrineEffectiveText(def)) + '</div>' +
          '<div class="tiny muted">УБРАТЬ</div>' +
        '</button>'
      );
    }).join('');
    const cards = DATA.SHRINES.map((def) => {
      const copies = game.shrineCopies(def.id);
      const owned = copies > 0;
      const inserted = game.shrineIsInserted(def.id);
      const level = game.shrineLevel(def.id);
      const upgradeCost = game.shrineUpgradeCost(def.id);
      let actions = '';
      if (game.canInsertShrine(def.id)) {
        actions += '<button class="btn small-btn" style="padding:4px;font-size:8px" data-act="insert-shrine" data-id="' + def.id + '">ВСТАВИТЬ</button>';
      }
      if (owned && upgradeCost !== null) {
        const can = game.canUpgradeShrine(def.id);
        actions += '<button class="btn ' + (can ? '' : 'panel-btn') + ' small-btn" style="padding:4px;font-size:8px" data-act="upgrade-shrine" data-id="' + def.id + '"' + (can ? '' : ' disabled') + '>УСИЛИТЬ<span class="sub">' + upgradeCost + ' эсс.</span></button>';
      } else if (owned) {
        actions += '<div class="tiny amber-text">МАКС. УРОВЕНЬ</div>';
      }
      if (game.canDismantleShrine(def.id)) {
        actions += '<button class="btn panel-btn small-btn" style="padding:4px;font-size:8px" data-act="dismantle-shrine" data-id="' + def.id + '">РАЗОБРАТЬ<span class="sub">+' + def.dismantle + ' эсс.</span></button>';
      }
      return (
        '<div class="shrine-card ' + (inserted ? 'inserted' : owned ? 'owned' : 'missing') + '">' +
          '<canvas class="shrine-glyph" data-shrine="' + def.id + '" width="38" height="38"></canvas>' +
          '<div class="tiny bone" style="line-height:1.1">' + esc(def.name.toUpperCase()) + '</div>' +
          '<div class="tiny ' + (owned ? 'amber-text' : 'muted') + '">' + esc(game.shrineEffectiveText(def)) + '</div>' +
          (owned ? '<div class="tiny ' + (level > 0 ? 'amber-text' : 'muted') + '">Ур. ' + level + ' из ' + DATA.SHRINE_MAX_LEVEL + '</div>' : '') +
          '<div class="tiny ' + (owned ? 'bone' : 'muted') + '">Копий: ' + copies + '</div>' +
          (inserted ? '<div class="badge">В СЛОТЕ</div>' : '') +
          actions +
          (!owned ? '<div class="tiny muted">НЕ НАЙДЕНА</div>' : '') +
        '</div>'
      );
    }).join('');
    return (
      modalHead('РЕЛИКВАРИЙ') +
      '<div class="panel amber">' +
        '<div class="row"><span style="font-size:20px">📦</span><div class="grow"><div class="small amber-text">Эссенции: ' + s.abyssEssence + '</div><div class="tiny muted">Святынь найдено: ' + found + ' из ' + DATA.SHRINES.length + ' · слотов занято: ' + game.state.reliquarySlots.filter((x) => x).length + ' из 4</div></div></div>' +
        bonusRows +
      '</div>' +
      '<div class="small muted">СЛОТЫ РЕЛИКВАРИЯ</div>' +
      '<div class="grid2">' + slots + '</div>' +
      '<div class="tiny muted">Нажми на занятый слот, чтобы вынуть святыню. Святыни выпадают из испытаний бездны, дел инквизиции и знамений.</div>' +
      '<div class="small muted">СВЯТЫНИ</div>' +
      '<div class="grid3">' + cards + '</div>' +
      modalClose()
    );
  }

  function modalMediaStars() {
    const s = game.state;
    const outlets = DATA.MEDIA_OUTLETS.map((o) => {
      const locked = s.totalInfluence < o.unlockAt;
      const lvl = game.outletLevel(o.id);
      const maxed = lvl >= o.maxLevel;
      const cost = game.outletCost(o);
      const can = game.canUpgradeOutlet(o);
      return (
        '<div class="card' + (locked ? ' locked' : '') + '">' +
          '<div class="row"><span style="font-size:18px">' + o.icon + '</span><div class="grow"><div class="small bone">' + esc(o.name) + '</div><div class="tiny muted">' + esc(o.flavor) + '</div></div><span class="tiny amber-text">ур. ' + lvl + '/' + o.maxLevel + '</span></div>' +
          '<div class="tiny amber-text">+ ' + o.reachPerLevel + ' охвата · +' + o.incomePerLevel + ' дохода/с · +' + Math.round(o.boostPerLevel * 100) + '% буст за ур.</div>' +
          (locked
            ? '<div class="tiny red-text">Откроется при ' + Fmt.n(o.unlockAt) + ' всего влияния</div>'
            : maxed
              ? '<button class="btn panel-btn small-btn" disabled>МАКСИМУМ</button>'
              : '<button class="btn small-btn" data-act="upgrade-outlet" data-id="' + o.id + '"' + (can ? '' : ' disabled') + '>РАЗВИТЬ<span class="sub">' + Fmt.n(cost) + ' влияния</span></button>') +
        '</div>'
      );
    }).join('');
    const stars = DATA.STARS.map((st) => {
      const locked = s.totalInfluence < st.unlockAt;
      const lvl = game.starLevel(st.id);
      const maxed = lvl >= st.maxLevel;
      const cost = game.starCost(st);
      const can = game.canUpgradeStar(st);
      return (
        '<div class="card' + (locked ? ' locked' : '') + '">' +
          '<div class="row"><span style="font-size:18px">' + st.icon + '</span><div class="grow"><div class="small bone">' + esc(st.name) + '</div><div class="tiny muted">' + esc(st.flavor) + '</div></div><span class="tiny amber-text">ур. ' + lvl + '/' + st.maxLevel + '</span></div>' +
          '<div class="tiny amber-text">+' + Fmt.rate(st.bonusPerLevel * 100) + '% к силе звёзд за ур.</div>' +
          (locked
            ? '<div class="tiny red-text">Откроется при ' + Fmt.n(st.unlockAt) + ' всего влияния</div>'
            : maxed
              ? '<button class="btn panel-btn small-btn" disabled>МАКСИМУМ</button>'
              : '<button class="btn small-btn" data-act="upgrade-star" data-id="' + st.id + '"' + (can ? '' : ' disabled') + '>ЗАВЕРБОВАТЬ<span class="sub">' + Fmt.n(cost) + ' влияния</span></button>') +
        '</div>'
      );
    }).join('');
    return (
      modalHead('СМИ И ЗВЁЗДЫ') +
      '<div class="panel amber">' +
        stat('Медиа-охват', Fmt.n(game.mediaReach), 'amber-text') +
        stat('Бонус медиа', '×' + Fmt.rate(game.mediaBoost)) +
        stat('Доход СМИ', '+' + Fmt.rate(game.mediaIncomePerSecond) + ' /с') +
        stat('Звёзд завербовано', String(game.starsTotalLevels)) +
        stat('Множитель звёзд', '×' + Fmt.rate(game.starsMultiplier)) +
      '</div>' +
      '<div class="small muted">СМИ</div>' + outlets +
      '<div class="small muted">ЗВЁЗДЫ</div>' + stars +
      modalClose()
    );
  }

  function modalRelics() {
    const cards = DATA.RELICS.map((r) => {
      const got = game.hasRelic(r.id);
      return (
        '<div class="card ' + (got ? 'amber' : 'locked') + '">' +
          '<div class="row"><span style="font-size:18px">' + r.icon + '</span><div class="grow"><div class="small bone">' + esc(r.name) + '</div><div class="tiny muted">' + esc(r.flavor) + '</div></div></div>' +
          '<div class="tiny amber-text">+' + Math.round(r.bonus * 100) + '% к общему множителю</div>' +
          '<div class="tiny ' + (got ? 'amber-text' : 'muted') + '">' + (got ? 'ПОЛУЧЕНА' : esc(r.milestone)) + '</div>' +
        '</div>'
      );
    }).join('');
    return (
      modalHead('РЕЛИКВИИ') +
      '<div class="panel amber">' +
        stat('Множитель реликвий', '×' + Fmt.rate(game.relicMultiplier), 'amber-text') +
        stat('Собрано', game.state.collectedRelics.length + ' из ' + DATA.RELICS.length) +
      '</div>' +
      '<div class="grid2">' + cards + '</div>' +
      modalClose()
    );
  }

  function modalMissions() {
    const s = game.state;
    const active = s.missions.slice().sort((a, b) => a.endsAt - b.endsAt);
    const activeHtml = active.map((m) => {
      const def = DATA.COUNTRY_BY_ID[m.countryId];
      if (!def) return '';
      const total = Math.max(1, (m.endsAt - m.startedAt) / 1000);
      const remain = Math.max(0, (m.endsAt - Date.now()) / 1000);
      const ratio = clamp(1 - remain / total, 0, 1);
      const mins = Math.max(1, Math.ceil(remain / 60));
      return (
        '<div class="card amber">' +
          '<div class="row"><span style="font-size:20px">' + def.icon + '</span><div class="grow"><div class="small bone">' + esc(def.name.toUpperCase()) + '</div><div class="tiny muted">Шанс успеха: ' + Math.round(m.chance * 100) + '%</div></div></div>' +
          '<div class="bar"><i style="width:' + Math.max(2, ratio * 100) + '%"></i></div>' +
          '<div class="row between"><span class="tiny amber-text">Осталось: ' + mins + ' мин</span><span class="tiny muted">' + Fmt.clock(remain) + '</span></div>' +
        '</div>'
      );
    }).join('');
    const targets = DATA.COUNTRIES.filter((d) => game.missionTargetAvailable(d));
    const targetHtml = targets.map((def) => {
      const chance = game.missionSuccessChance(def);
      const cost = game.missionCost(def);
      const can = game.canStartMission(def);
      const affordable = s.influence >= cost;
      const diff = def.difficulty.toFixed(2).replace('.', ',');
      return (
        '<div class="card ' + (can ? 'red' : '') + '">' +
          '<div class="row"><span style="font-size:18px">' + def.icon + '</span><div class="grow"><div class="small bone">' + esc(def.name.toUpperCase()) + '</div><div class="tiny muted">Сложность ×' + diff + '</div></div><span class="small ' + (chance >= 0.65 ? 'amber-text' : chance >= 0.5 ? 'amber-mid' : 'red-text') + '">' + Math.round(chance * 100) + '%</span></div>' +
          stat('Шанс успеха', Math.round(chance * 100) + '%') +
          stat('Время в пути', Fmt.duration(game.missionDuration(def))) +
          stat('Награда', 'скидка 15% · +1 сегмент в 2 сферах') +
          '<div class="tiny ' + (affordable ? 'amber-text' : 'red-text') + '">Цена: ' + Fmt.n(cost) + ' влияния</div>' +
          '<button class="btn small-btn" data-act="start-mission" data-id="' + def.id + '"' + (can ? '' : ' disabled') + '>ОТПРАВИТЬ МИССИЮ<span class="sub">' + Fmt.n(cost) + ' влияния</span></button>' +
          (s.missions.length >= DATA.MISSIONS.maxActive ? '<div class="tiny amber-text">Все три миссионера уже в пути</div>' : '') +
        '</div>'
      );
    }).join('');
    return (
      modalHead('МИССИИ') +
      '<div class="panel amber">' +
        stat('Влияние', Fmt.n(s.influence), 'amber-text') +
        stat('Миссионеры в пути', s.missions.length + ' из ' + DATA.MISSIONS.maxActive) +
        stat('Скидок получено', s.missionCompletedCountries.length + ' из ' + DATA.COUNTRIES.length) +
      '</div>' +
      (active.length ? '<div class="small muted">В ПУТИ</div>' + activeHtml : '') +
      '<div class="small muted">ДОСТУПНЫЕ ЦЕЛИ</div>' +
      (targetHtml || '<div class="panel small muted">Новых целей для миссий нет: все страны обращены, охвачены миссиями или уже получили скидку.</div>') +
      modalClose()
    );
  }

  function modalCountry(countryId) {
    const def = DATA.COUNTRY_BY_ID[countryId];
    if (!def) return needModal();
    const owned = game.countryOwned(def.id);
    const cap = game.isCountryCaptured(def.id);
    const cost = game.countryCost(def);
    const diff = def.difficulty.toFixed(2).replace('.', ',');
    let body = '';
    if (!owned) {
      const can = game.state.influence >= cost;
      body +=
        '<div class="panel amber">' +
          '<div class="row"><span style="font-size:24px">' + def.icon + '</span><div class="grow"><div class="small bone">' + esc(def.name) + '</div><div class="tiny muted">' + esc(def.desc) + '</div></div></div>' +
          stat('Сложность', '×' + diff) +
          stat('Базовый доход', '+' + Fmt.rate(def.income) + ' /с') +
          stat('Цена обращения', Fmt.n(cost) + ' влияния', can ? 'amber-text' : 'red-text') +
          (game.missionCompleted(def.id) ? '<div class="tiny amber-text">Действует скидка миссии: −15%</div>' : '') +
          '<button class="btn" data-act="buy-country" data-id="' + def.id + '"' + (can ? '' : ' disabled') + '>ОБРАТИТЬ СТРАНУ<span class="sub">' + Fmt.n(cost) + ' влияния</span></button>' +
        '</div>';
      return modalHead('СТРАНА · ' + esc(def.name.toUpperCase())) + body + modalClose();
    }
    body +=
      '<div class="panel amber">' +
        '<div class="row"><span style="font-size:24px">' + def.icon + '</span><div class="grow"><div class="small bone">' + esc(def.name) + '</div><div class="tiny muted">' + esc(def.desc) + '</div></div></div>' +
        stat('Доход страны', '+' + Fmt.rate(game.countryIncome(def)) + ' /с', 'amber-text') +
        stat('Захват сферами', Math.round(game.countrySpherePercent(def.id)) + '%', cap ? 'amber-text' : '') +
        stat('Множитель сфер', '×' + Fmt.rate(game.countrySphereFactor(def.id))) +
        stat('Множитель филиалов', '×' + Fmt.rate(game.branchMultiplier(def.id))) +
        (cap ? '<div class="tiny amber-text">Страна полностью под Пактом: доход сфер ×2</div>' : '') +
      '</div>';
    body += '<div class="small muted">ФИЛИАЛЫ</div>';
    def.cities.forEach((city, index) => {
      const have = game.branchCount(def.id) > index;
      const isNext = game.branchCount(def.id) === index;
      if (have) {
        body += '<div class="card"><div class="row between"><span class="small bone">🏙 ' + esc(city) + '</span><span class="badge">ФИЛИАЛ</span></div></div>';
      } else if (isNext) {
        const bCost = game.branchCost(def.id, index);
        const can = game.state.influence >= bCost;
        body +=
          '<div class="card">' +
            '<div class="row between"><span class="small bone">🏙 ' + esc(city) + '</span><span class="tiny muted">следующий филиал · ×1,25 доход</span></div>' +
            '<button class="btn small-btn" data-act="buy-branch" data-id="' + def.id + '"' + (can ? '' : ' disabled') + '>ОТКРЫТЬ ФИЛИАЛ<span class="sub">' + Fmt.n(bCost) + ' влияния</span></button>' +
          '</div>';
      }
    });
    body += '<div class="small muted">СФЕРЫ ВЛИЯНИЯ</div>';
    body += DATA.SPHERES.map((sp) => {
      const seg = game.sphereSegmentsOf(def.id, sp.id);
      const full = seg >= DATA.SPHERE_SEGMENTS;
      const gate = game.sphereGateText(def.id, sp.id);
      const costSeg = game.sphereSegmentCost(def, sp.id);
      const can = game.canBuySphereSegment(def.id, sp.id);
      return (
        '<div class="card">' +
          '<div class="row between"><span class="small bone">' + esc(sp.name) + '</span><span class="tiny amber-text">' + seg + ' / ' + DATA.SPHERE_SEGMENTS + '</span></div>' +
          '<div class="bar"><i style="width:' + Math.max(2, seg / DATA.SPHERE_SEGMENTS * 100) + '%"></i></div>' +
          '<div class="tiny muted">' + esc(sp.desc) + '</div>' +
          (gate
            ? '<div class="tiny red-text">' + esc(gate) + '</div>'
            : full
              ? '<div class="badge">ПОЛНОСТЬЮ ПОД ПАКТОМ</div>'
              : '<button class="btn small-btn" data-act="buy-sphere" data-country="' + def.id + '" data-sphere="' + sp.id + '"' + (can ? '' : ' disabled') + '>ПРОВЕСТИ ОПЕРАЦИЮ<span class="sub">' + Fmt.n(costSeg) + ' влияния</span></button>') +
        '</div>'
      );
    }).join('');
    return modalHead('СТРАНА · ' + esc(def.name.toUpperCase())) + body + modalClose();
  }

  function modalTarget(targetId) {
    const def = game.raidTargetDef(targetId);
    if (!def) return needModal();
    const st = game.raidState(targetId);
    const maxP = def.isMainRival ? st.power : game.raidTargetMaxPower(targetId);
    const ops = DATA.RAID_OPS.map((op) => {
      const cost = game.raidOperationCost(op, targetId);
      const chance = game.raidSuccessChance(op, targetId);
      const cd = game.raidCooldownRemaining(op);
      const req = game.raidRequirementText(op);
      const can = game.canPerformRaid(op, targetId);
      return (
        '<div class="card">' +
          '<div class="row"><span style="font-size:16px">' + op.icon + '</span><div class="grow"><div class="small bone">' + esc(op.name) + '</div><div class="tiny muted">' + esc(op.desc) + '</div></div><span class="tiny amber-text">' + Math.round(chance * 100) + '%</span></div>' +
          '<div class="row between"><span class="tiny ' + (game.state.influence >= cost ? 'amber-text' : 'red-text') + '">Цена: ' + Fmt.n(cost) + ' влияния</span><span class="tiny muted">Откат: ' + op.cooldown + ' с</span></div>' +
          (req ? '<div class="tiny red-text">' + esc(req) + '</div>' : '') +
          (cd > 0
            ? '<button class="btn panel-btn small-btn" disabled>ОТКАТ ' + Fmt.clock(cd) + '</button>'
            : '<button class="btn small-btn" data-act="raid-op" data-op="' + op.id + '" data-target="' + targetId + '"' + (can ? '' : ' disabled') + '>ПРОВЕСТИ ОПЕРАЦИЮ</button>') +
        '</div>'
      );
    }).join('');
    return (
      modalHead('ЦЕЛЬ · ' + esc(def.name.toUpperCase())) +
      '<div class="panel amber">' +
        '<div class="row"><span style="font-size:22px">' + def.icon + '</span><div class="grow"><div class="small bone">' + esc(def.name) + '</div><div class="tiny muted">' + esc(def.flavor) + '</div></div></div>' +
        stat('Сила секты', Fmt.n(st.power) + (def.isMainRival ? '' : ' / ' + Fmt.n(maxP)), 'red-text') +
        stat('Паства', Fmt.n(st.followers)) +
        stat('Архивы', String(st.archives)) +
        stat('Вера / репутация', Math.round(st.morale) + ' / ' + Math.round(st.reputation)) +
        stat('Разгромов', String(st.defeated)) +
        stat('Сила рейдов', Fmt.n(game.raidPower), 'amber-text') +
      '</div>' +
      ops +
      modalClose()
    );
  }

  function modalAbyssTree() {
    const s = game.state;
    const branches = ['rage', 'greed', 'mystery'];
    const names = { rage: 'ЯРОСТЬ · рейды', greed: 'АЛЧНОСТЬ · доход', mystery: 'ТАЙНА · сферы' };
    return (
      modalHead('ДРЕВО БЕЗДНЫ') +
      '<div class="panel amber">' +
        stat('Эссенция бездны', String(s.abyssEssence), 'amber-text') +
        stat('Благословений открыто', s.abyssBlessings.length + ' из ' + DATA.ABYSS_BLESSINGS.length) +
      '</div>' +
      branches.map((branch) =>
        '<div class="small muted">' + names[branch] + '</div>' +
        DATA.ABYSS_BLESSINGS.filter((b) => b.branch === branch).map((b) => {
          const bought = s.abyssBlessings.includes(b.id);
          const locked = b.requires && !s.abyssBlessings.includes(b.requires);
          const can = game.canBuyBlessing(b);
          return (
            '<div class="card ' + (bought ? 'amber' : locked ? 'locked' : '') + '">' +
              '<div class="row"><span style="font-size:18px">' + b.icon + '</span><div class="grow"><div class="small bone">' + esc(b.name) + '</div><div class="tiny muted">' + esc(b.flavor) + '</div><div class="tiny amber-text">+' + Fmt.rate(b.value * 100) + '% ' + (branch === 'rage' ? 'к силе рейдов' : branch === 'greed' ? 'ко всему доходу' : 'к эффективности операций в странах') + '</div></div></div>' +
              (bought
                ? '<div class="badge">ОТКРЫТО</div>'
                : '<button class="btn small-btn" data-act="buy-blessing" data-id="' + b.id + '"' + (can ? '' : ' disabled') + '>БЛАГОСЛОВИТЬ<span class="sub">' + b.cost + ' эссенции</span></button>') +
            '</div>'
          );
        }).join('')
      ).join('') +
      modalClose()
    );
  }

  function modalAbyssTrials() {
    const s = game.state;
    const floors = DATA.ABYSS_FLOORS.map((def) => {
      const current = def.index === s.abyssTrialFloor;
      const req = game.abyssTrialRequiredPower(def);
      const reward = game.abyssTrialInfluenceReward(def);
      const can = game.canAttemptAbyssTrial(def);
      const locked = def.index > s.abyssTrialFloor;
      return (
        '<div class="card ' + (current ? 'amber' : locked ? 'locked' : '') + '">' +
          '<div class="row"><span style="font-size:18px">' + def.icon + '</span><div class="grow"><div class="small bone">Этаж ' + (def.index + 1) + ' · ' + esc(def.name) + '</div><div class="tiny muted">' + esc(def.desc) + '</div></div></div>' +
          stat('Нужно силы рейда', Fmt.n(req), game.raidPower >= req ? 'amber-text' : 'red-text') +
          stat('Награда', '+' + Fmt.n(reward) + ' влияния · эссенция +' + def.essenceReward + ' · трофей +' + def.trophyReward) +
          stat('Плата', def.essenceCost + ' эссенции') +
          (current
            ? '<button class="btn small-btn" data-act="attempt-trial"' + (can ? '' : ' disabled') + '>ИСПЫТАТЬ</button>'
            : '<div class="tiny muted">' + (locked ? 'Впереди' : 'Пройдено в этом цикле') + '</div>') +
        '</div>'
      );
    }).join('');
    return (
      modalHead('ИСПЫТАНИЯ БЕЗДНЫ') +
      '<div class="panel amber">' +
        stat('Цикл бездны', '№' + (s.abyssTrialCycle + 1)) +
        stat('Сила этажей', '×' + Fmt.n(game.abyssTrialCycleMultiplier)) +
        stat('Сила рейда', Fmt.n(game.raidPower), 'amber-text') +
        stat('Эссенции', String(s.abyssEssence)) +
        stat('Пройдено этажей', s.abyssTrialFloor + ' / ' + DATA.ABYSS_FLOORS.length) +
      '</div>' +
      floors +
      modalClose()
    );
  }

  function modalStats() {
    const s = game.state;
    return (
      modalHead('СТАТИСТИКА') +
      '<div class="panel">' +
        stat('Всего собрано влияния', Fmt.n(s.totalInfluence)) +
        stat('За текущий забег', Fmt.n(s.runInfluence)) +
        stat('Сейчас на руках', Fmt.n(s.influence)) +
        stat('Доход в секунду', '+' + Fmt.rate(game.incomePerSecond), 'amber-text') +
        stat('Лучший доход в секунду', '+' + Fmt.rate(s.bestIncome)) +
        stat('Оффлайн-доход всего', Fmt.n(s.offlineInfluenceTotal)) +
        stat('Общий множитель', '×' + Fmt.rate(game.multiplier), 'amber-text') +
        stat('Учеников сейчас', Fmt.n(s.followers)) +
        stat('Всего обращено', Fmt.n(s.totalFollowersGained)) +
        stat('Учеников в секунду', '+' + Fmt.rate(game.followersPerSecond)) +
        stat('Всего проповедей', Fmt.n(s.totalTaps)) +
        stat('Служек нанято', String(s.acolytes)) +
        stat('Стран под началом', s.ownedCountries.length + ' из ' + DATA.COUNTRIES.length) +
        stat('Полностью под Пактом', game.capturedCountryCount + ' из ' + DATA.COUNTRIES.length) +
        stat('Сфер под контролем', game.controlledSphereCount + ' из ' + (DATA.COUNTRIES.length * DATA.SPHERES.length)) +
        stat('Медиа-охват', Fmt.n(game.mediaReach)) +
        stat('Звёзд завербовано', String(game.starsTotalLevels)) +
        stat('Сила рейдов', Fmt.n(game.raidPower)) +
        stat('Побед / поражений в рейдах', s.totalRaidsWon + ' / ' + s.totalRaidsLost) +
        stat('Разгромлено сект', String(s.totalRaidsDefeated)) +
        stat('Трофеи', String(s.raidTrophies)) +
        stat('Реликвий собрано', s.collectedRelics.length + ' из ' + DATA.RELICS.length) +
        stat('Перерождений', String(s.rebirths)) +
        stat('Печатей Пакта', String(s.seals)) +
        stat('Тем открыто', game.unlockedThemeCount + ' из ' + DATA.THEMES.length) +
        stat('Достижений взято', s.claimedAchievements.length + ' из ' + DATA.ACHIEVEMENTS.length) +
        stat('Время в игре', Fmt.duration(s.playSeconds)) +
      '</div>' +
      modalClose()
    );
  }

  function modalSect() {
    const s = game.state;
    const people = s.sectPeople.length
      ? s.sectPeople.map((p) => '<div class="card"><div class="row"><span>👤</span><span class="small bone">' + esc(p.name) + '</span></div></div>').join('')
      : '<div class="panel small muted">В секте пока нет людей. Они приходят по мере роста паствы.</div>';
    return (
      modalHead('СЕКТА «ТЁМНЫЙ ПАКТ»') +
      '<div class="panel amber">' +
        stat('Основана', Fmt.duration(s.playSeconds) + ' назад') +
        stat('Людей в секте', String(s.sectPeople.length)) +
        stat('Обращённых стран', s.ownedCountries.length + ' из ' + DATA.COUNTRIES.length) +
        stat('Военных трофеев', String(s.raidTrophies)) +
      '</div>' +
      '<div class="tiny muted">Если храм не защищён оберегом, во время облавы из секты может уйти один человек.</div>' +
      people +
      modalClose()
    );
  }

  function modalCrypt() {
    const s = game.state;
    return (
      modalHead('КРИПТА ТРОФЕЕВ') +
      '<div class="panel amber">' +
        stat('Трофеи', String(s.raidTrophies)) +
        stat('Влияние', Fmt.n(s.influence)) +
      '</div>' +
      DATA.CRYPT_RECIPES.map((r) => {
        const lvl = game.cryptLevel(r.id);
        const maxed = lvl >= r.maxLevel;
        const can = game.canForge(r);
        return (
          '<div class="card">' +
            '<div class="row"><span style="font-size:20px">' + r.icon + '</span><div class="grow"><div class="small bone">' + esc(r.name) + '</div><div class="tiny muted">' + esc(r.desc) + '</div></div><span class="tiny amber-text">' + lvl + '/' + r.maxLevel + '</span></div>' +
            '<div class="tiny amber-text">+' + Fmt.rate(r.bonusPerLevel * lvl * 100) + '% ' + r.bonusText + '</div>' +
            (maxed
              ? '<button class="btn panel-btn small-btn" disabled>ВЫКОВАНО</button>'
              : '<button class="btn small-btn" data-act="forge" data-id="' + r.id + '"' + (can ? '' : ' disabled') + '>ВЫКОВАТЬ<span class="sub">' + game.cryptTrophyCost(r) + ' троф. + ' + Fmt.n(game.cryptInfluenceCost(r)) + ' влияния</span></button>') +
          '</div>'
        );
      }).join('') +
      modalClose()
    );
  }

  function modalTreasury() {
    const s = game.state;
    return (
      modalHead('ТЁМНАЯ КАЗНА') +
      '<div class="grid3">' +
        '<div class="card"><div class="tiny muted">ВЛИЯНИЕ</div><div class="small amber-text">' + Fmt.n(s.influence) + '</div></div>' +
        '<div class="card"><div class="tiny muted">ТРОФЕИ</div><div class="small amber-text">' + s.raidTrophies + '</div></div>' +
        '<div class="card"><div class="tiny muted">ЭССЕНЦИЯ</div><div class="small amber-text">' + s.abyssEssence + '</div></div>' +
      '</div>' +
      '<div class="panel">' +
        '<button class="btn small-btn" data-act="treasury-influence-trophy"' + (s.influence >= game.treasuryInfluencePerTrophy() ? '' : ' disabled') + '>ВЛИЯНИЕ → ТРОФЕЙ<span class="sub">' + Fmt.n(game.treasuryInfluencePerTrophy()) + ' влияния за 1 трофей</span></button>' +
        '<button class="btn small-btn" style="margin-top:8px" data-act="treasury-trophy-essence"' + (s.raidTrophies >= game.treasuryTrophiesPerEssence() ? '' : ' disabled') + '>ТРОФЕИ → ЭССЕНЦИЯ<span class="sub">' + game.treasuryTrophiesPerEssence() + ' трофеев за 1 эссенцию</span></button>' +
        '<button class="btn small-btn" style="margin-top:8px" data-act="treasury-essence-influence"' + (s.abyssEssence >= 1 ? '' : ' disabled') + '>ЭССЕНЦИЯ → ВЛИЯНИЕ<span class="sub">1 эссенция за ' + Fmt.n(game.treasuryInfluencePerEssence()) + ' влияния</span></button>' +
      '</div>' +
      '<div class="tiny muted" style="text-align:center">Курсы слегка меняются раз в день · смена через ' + Fmt.clock(game.secondsUntilNextDay()) + '</div>' +
      modalClose()
    );
  }

  function modalMarket() {
    const s = game.state;
    const lots = DATA.MARKET_LOTS.map((l) => {
      const bought = s.blackMarketPurchased.includes(l.id);
      const can = game.canBuyMarketLot(l);
      return (
        '<div class="card ' + (bought ? 'amber' : '') + '">' +
          '<div class="row"><span style="font-size:20px">' + l.icon + '</span><div class="grow"><div class="small bone">' + esc(l.name) + '</div><div class="tiny muted">' + esc(l.desc) + '</div></div></div>' +
          (bought
            ? '<div class="badge">КУПЛЕНО</div>'
            : '<button class="btn small-btn" data-act="market-buy" data-id="' + l.id + '"' + (can ? '' : ' disabled') + '>КУПИТЬ<span class="sub">' + l.price + (l.pay === 'essence' ? ' эссенции' : ' трофеев') + '</span></button>') +
        '</div>'
      );
    }).join('');
    return (
      modalHead('ЧЁРНЫЙ РЫНОК') +
      '<div class="panel amber">' +
        stat('Трофеи', String(s.raidTrophies)) +
        stat('Эссенции', String(s.abyssEssence)) +
        stat('Новые лоты через', Fmt.clock(game.marketDaysUntilReset())) +
      '</div>' +
      lots +
      modalClose()
    );
  }

  function modalInquisition() {
    const s = game.state;
    const now = Date.now();
    const cases = s.heresyCases.map((c) => {
      const country = DATA.COUNTRY_BY_ID[c.countryId];
      const tpl = DATA.HERESY_TEMPLATES.find((t) => t.id === c.templateId);
      const remain = Math.max(0, (c.expiresAt - now) / 1000);
      const ratio = game.heresyProgress(c, now);
      const can = game.canSendInquisitors(c);
      return (
        '<div class="card">' +
          '<div class="row"><span style="font-size:18px">' + (tpl ? tpl.icon : '⚠') + '</span><div class="grow"><div class="small bone">' + esc(tpl ? tpl.title : 'Ересь') + ' · ' + esc(country ? country.name : '') + '</div><div class="tiny muted">' + esc(tpl ? tpl.desc : '') + '</div></div></div>' +
          '<div class="bar red"><i style="width:' + Math.max(2, ratio * 100) + '%"></i></div>' +
          '<div class="row between"><span class="tiny amber-text">Осталось: ' + Math.max(1, Math.ceil(remain / 60)) + ' мин</span><span class="tiny muted">' + Fmt.clock(remain) + '</span></div>' +
          '<button class="btn small-btn" data-act="send-inquisitors" data-id="' + c.id + '"' + (can ? '' : ' disabled') + '>ОТПРАВИТЬ ИНКВИЗИТОРОВ<span class="sub">' + Fmt.n(c.cost) + ' влияния</span></button>' +
        '</div>'
      );
    }).join('');
    const investigators = game.state.inquisitionInvestigators;
    const invCost = game.investigatorCost();
    return (
      modalHead('ДЕЛА ИНКВИЗИЦИИ') +
      '<div class="panel amber">' +
        '<div class="row"><span style="font-size:18px">🔎</span><div class="grow"><div class="small bone">ДОЗНАВАТЕЛИ: ' + investigators + ' из 3</div><div class="tiny muted">Каждый раз в 2 минуты сам закрывает самое срочное дело (шанс ' + Math.round(game.investigatorSuccessChance() * 100) + '%).</div></div></div>' +
        (investigators > 0 ? stat('До следующей облавы', Fmt.clock(game.investigatorRaidRemaining())) : '') +
        '<button class="btn small-btn" data-act="hire-investigator"' + (game.canHireInvestigator() ? '' : ' disabled') + '>НАНЯТЬ ДОЗНАВАТЕЛЯ<span class="sub">' + Fmt.n(invCost) + ' влияния</span></button>' +
      '</div>' +
      (cases || '<div class="panel small muted">Сейчас ереси в обращённых странах нет. Когда появится — дело будет ждать инквизиторов.</div>') +
      modalClose()
    );
  }

  function modalFamiliars() {
    const s = game.state;
    return (
      modalHead('ФАМИЛЬЯРЫ БЕЗДНЫ') +
      '<div class="panel amber">' +
        stat('Эссенции', String(s.abyssEssence), 'amber-text') +
        stat('Трофеи', String(s.raidTrophies)) +
      '</div>' +
      '<div class="grid2">' +
        DATA.FAMILIARS.map((f) => {
          const lvl = game.familiarLevel(f.id);
          const maxed = lvl >= 5;
          const cost = game.familiarCost(f);
          const can = game.canUpgradeFamiliar(f);
          return (
            '<div class="card">' +
              '<div style="text-align:center;font-size:24px">' + f.icon + '</div>' +
              '<div class="small bone" style="text-align:center">' + esc(f.name) + '</div>' +
              '<div class="tiny muted">' + esc(f.desc) + '</div>' +
              '<div class="tiny amber-text">+' + Fmt.n(f.perLevel * lvl * 100, 1) + '% ' + f.bonusTitle + '</div>' +
              '<div class="tiny muted" style="text-align:center">Ур. ' + lvl + ' из 5</div>' +
              (maxed
                ? '<button class="btn panel-btn small-btn" disabled>МАКСИМУМ</button>'
                : '<button class="btn small-btn" data-act="familiar-upgrade" data-id="' + f.id + '"' + (can ? '' : ' disabled') + '>' + (lvl === 0 ? 'ПРИРУЧИТЬ' : 'УКРЕПИТЬ') + '<span class="sub">' + cost + (f.pay === 'essence' ? ' эссенции' : ' трофеев') + '</span></button>') +
            '</div>'
          );
        }).join('') +
      '</div>' +
      modalClose()
    );
  }

  function modalAchievements() {
    const cards = DATA.ACHIEVEMENTS.map((a) => {
      const claimed = game.state.claimedAchievements.includes(a.id);
      const met = game.achievementMet(a.id);
      return (
        '<div class="card ' + (claimed ? 'amber' : met ? '' : 'locked') + '">' +
          '<div class="row"><span style="font-size:18px">' + a.icon + '</span><div class="grow"><div class="small bone">' + esc(a.name) + '</div><div class="tiny muted">' + esc(a.desc) + '</div></div></div>' +
          '<div class="row between"><span class="tiny ' + (met ? 'amber-text' : 'muted') + '">' + esc(game.achievementProgress(a.id)) + '</span>' +
            (claimed
              ? '<span class="badge">ВЗЯТО</span>'
              : '<button class="btn small-btn" style="width:auto" data-act="claim-achievement" data-id="' + a.id + '"' + (met ? '' : ' disabled') + '>ЗАБРАТЬ</button>') +
          '</div>' +
        '</div>'
      );
    }).join('');
    return modalHead('ДОСТИЖЕНИЯ') + cards + modalClose();
  }

  function modalChronicle() {
    const list = game.state.chronicle;
    return (
      modalHead('ЛЕТОПИСЬ СЕКТЫ') +
      (list.length
        ? list.map((e) =>
            '<div class="card" style="padding:8px">' +
              '<div class="row"><span>' + (e.icon || '•') + '</span><div class="grow"><div class="tiny bone">' + esc(e.text) + '</div><div class="tiny muted">' + Fmt.date(e.date) + '</div></div></div>' +
            '</div>'
          ).join('')
        : '<div class="panel small muted">Летопись пуста. Первые события появятся, когда секта начнёт действовать.</div>') +
      modalClose()
    );
  }

  function prestigeEffectText(def) {
    const lvl = game.prestigeLevel(def.id);
    if (def.id === 'flesh') return 'Сила проповеди ×' + Fmt.n(Math.pow(2, lvl));
    if (def.id === 'souls') return 'Доход учеников ×' + Fmt.rate(Math.pow(1.5, lvl));
    if (def.id === 'capital') return lvl === 0 ? 'Старт: без влияния' : 'Старт: ' + Fmt.n(Math.pow(10, 2 * lvl + 1)) + ' влияния';
    if (def.id === 'media') return 'Доход СМИ ×' + Fmt.rate(Math.pow(1.5, lvl));
    if (def.id === 'war') return 'Сила рейдов ×' + Fmt.rate(Math.pow(1.5, lvl));
    return '';
  }

  function modalPrestige() {
    const s = game.state;
    const earned = game.sealsForRebirth();
    const shop = DATA.PRESTIGE.map((p) => {
      const lvl = game.prestigeLevel(p.id);
      const maxed = lvl >= p.maxLevel;
      const cost = game.prestigeCost(p.id);
      const can = game.canBuyPrestige(p.id);
      return (
        '<div class="card">' +
          '<div class="row"><span style="font-size:18px">' + p.icon + '</span><div class="grow"><div class="small bone">' + esc(p.name) + '</div><div class="tiny muted">' + esc(p.flavor) + '</div></div><span class="tiny amber-text">' + lvl + '/' + p.maxLevel + '</span></div>' +
          '<div class="tiny amber-text">' + prestigeEffectText(p) + '</div>' +
          (maxed
            ? '<button class="btn panel-btn small-btn" disabled>МАКСИМУМ</button>'
            : '<button class="btn small-btn" data-act="buy-prestige" data-id="' + p.id + '"' + (can ? '' : ' disabled') + '>КУПИТЬ ЗА ' + cost + ' ПЕЧАТЬ' + (cost === 1 ? '' : 'И') + '</button>') +
        '</div>'
      );
    }).join('');
    return (
      modalHead('ПРЕСТИЖ · ПЕЧАТИ ПАКТА') +
      '<div class="panel amber">' +
        stat('Печати Пакта', String(s.seals), 'amber-text') +
        stat('Перерождений', String(s.rebirths)) +
        stat('Влияние за забег', Fmt.n(s.runInfluence)) +
        stat('Перерождение принесёт', earned > 0 ? '+' + earned + ' печатей' : 'нужно 1М влияния за забег') +
      '</div>' +
      '<div class="tiny muted">Перерождение сбрасывает улучшения, страны, сферы, миссии и доход, но оставляет печати, реликвии, реликварий, бездну, фамильяров, крипту и достижения.</div>' +
      (earned > 0
        ? (ui.rebirthConfirm
            ? '<button class="btn" data-act="rebirth-step">ТОЧНО ПЕРЕРОДИТЬСЯ?<span class="sub">сбросить забег и получить ' + earned + ' печатей</span></button>'
            : '<button class="btn" data-act="rebirth-step">ПЕРЕРОДИТЬСЯ<span class="sub">+' + earned + ' печатей</span></button>')
        : '<button class="btn panel-btn" disabled>ПЕРЕРОДИТЬСЯ<span class="sub">нужно 1М влияния за забег</span></button>') +
      '<div class="small muted">МАГАЗИН ПЕЧАТЕЙ</div>' +
      shop +
      modalClose()
    );
  }

  function modalSettings() {
    const s = game.state;
    const toggleBtn = (key, label, value) => '<button class="btn panel-btn small-btn" data-act="toggle-setting" data-key="' + key + '">' + label + ': ' + (value ? 'ВКЛ' : 'ВЫКЛ') + '</button>';
    const themes = DATA.THEMES.map((t) => {
      const unlocked = game.themeUnlocked(t.id);
      const active = s.theme === t.id;
      return (
        '<div class="card ' + (active ? 'amber' : unlocked ? '' : 'locked') + '">' +
          '<div class="row"><span style="font-size:18px">' + t.icon + '</span><div class="grow"><div class="small bone">' + esc(t.name) + '</div><div class="tiny muted">' + esc(t.tagline) + '</div></div></div>' +
          '<div class="tiny ' + (unlocked ? 'amber-text' : 'red-text') + '">' + esc(unlocked ? 'Доступна' : t.unlockText) + '</div>' +
          (active
            ? '<div class="badge">АКТИВНА</div>'
            : '<button class="btn small-btn" data-act="set-theme" data-id="' + t.id + '"' + (unlocked ? '' : ' disabled') + '>ВЫБРАТЬ</button>') +
        '</div>'
      );
    }).join('');
    return (
      modalHead('НАСТРОЙКИ') +
      '<div class="panel">' +
        '<div class="row">' + toggleBtn('hapticsOn', 'Отклик', s.hapticsOn) + toggleBtn('ambientOn', 'Эмбиент', s.ambientOn) + toggleBtn('effectsOn', 'Звуки', s.effectsOn) + '</div>' +
        '<div class="tiny muted" style="margin-top:6px">Прогресс сохраняется автоматически каждые 5 секунд и при закрытии окна.</div>' +
      '</div>' +
      '<div class="small muted">ТЕМЫ ОФОРМЛЕНИЯ</div>' +
      themes +
      '<div class="small muted">СБРОС ПРОГРЕССА</div>' +
      (ui.resetConfirm
        ? '<button class="btn" data-act="reset-step">ТОЧНО СЖЕЧЬ ВСЁ?<span class="sub">прогресс, реликвии, печати и темы будут удалены</span></button>'
        : '<button class="btn panel-btn" data-act="reset-step">СЖЕЧЬ ВСЁ</button>') +
      modalClose()
    );
  }

  function modalFinale() {
    const s = game.state;
    const got = game.hasRelic('worldCrown');
    return (
      modalHead('ЗЕМЛЯ ПОД ПАКТОМ') +
      '<div style="text-align:center;font-size:48px">👑</div>' +
      '<div class="panel amber" style="text-align:center">' +
        '<div class="small amber-text">Все страны мира под знаменем секты.</div>' +
        '<div class="stat-line"><span class="lbl">Всего влияния</span><span class="val">' + Fmt.n(s.totalInfluence) + '</span></div>' +
        '<div class="stat-line"><span class="lbl">Перерождений</span><span class="val">' + s.rebirths + '</span></div>' +
        '<div class="stat-line"><span class="lbl">Время в секте</span><span class="val">' + Fmt.duration(s.playSeconds) + '</span></div>' +
      '</div>' +
      (got
        ? '<div class="panel small muted" style="text-align:center">Корона Мира открыта в галерее реликвий и даёт +100% к общему множителю.</div>'
        : '<button class="btn amber-btn" data-act="accept-crown">ПРИНЯТЬ КОРОНУ<span class="sub">реликвия «Корона Мира»: +100% ко всему</span></button>') +
      modalClose()
    );
  }

  function renderModalContent(m) {
    switch (m.kind) {
      case 'calendar': return modalCalendar();
      case 'omen': return modalOmen();
      case 'reliquary': return modalReliquary();
      case 'mediaStars': return modalMediaStars();
      case 'relics': return modalRelics();
      case 'missions': return modalMissions();
      case 'country': return modalCountry(m.id);
      case 'target': return modalTarget(m.id);
      case 'abyssTree': return modalAbyssTree();
      case 'abyssTrials': return modalAbyssTrials();
      case 'stats': return modalStats();
      case 'sect': return modalSect();
      case 'crypt': return modalCrypt();
      case 'treasury': return modalTreasury();
      case 'market': return modalMarket();
      case 'inquisition': return modalInquisition();
      case 'familiars': return modalFamiliars();
      case 'achievements': return modalAchievements();
      case 'chronicle': return modalChronicle();
      case 'prestige': return modalPrestige();
      case 'settings': return modalSettings();
      case 'finale': return modalFinale();
      default: return needModal();
    }
  }

  function renderOfflineModal() {
    const g = game.offlineGain;
    return (
      modalHead('ОФФЛАЙН-ДОХОД') +
      '<div style="text-align:center;font-size:34px">🌙</div>' +
      '<div class="small muted" style="text-align:center">Секта трудилась, пока тебя не было.</div>' +
      '<div class="panel amber" style="text-align:center">' +
        '<div class="big-num">+' + Fmt.n(g.influence) + ' влияния</div>' +
        '<div class="tiny muted">за ' + Fmt.duration(g.seconds) + ' · 60% дохода, максимум 4 часа</div>' +
      '</div>' +
      '<button class="btn" data-act="close-offline">ПОНЯТНО</button>'
    );
  }

  function renderEventModal() {
    const ev = game.state.pendingEvent;
    const choices = ev.choices.map((c, i) => {
      const parts = [];
      parts.push((c.influence >= 0 ? '+' : '−') + Fmt.n(Math.abs(c.influence)) + ' влияния');
      if (Math.abs(c.followersDelta) > 0.0001) {
        parts.push((c.followersDelta >= 0 ? '+' : '−') + Fmt.n(Math.abs(c.followersDelta)) + ' учеников');
      }
      return '<button class="btn small-btn" data-act="resolve-event" data-index="' + i + '">' + esc(c.label) + '<span class="sub">' + parts.join(' · ') + '</span></button>';
    }).join('');
    return (
      modalHead('ВИРАЛЬНЫЙ ВСПЛЕСК') +
      '<div style="text-align:center;font-size:30px">' + ev.icon + '</div>' +
      '<div class="small bone" style="text-align:center">' + esc(ev.title) + '</div>' +
      '<div class="tiny muted" style="text-align:center">' + esc(ev.body) + '</div>' +
      '<div style="display:flex;flex-direction:column;gap:8px">' + choices + '</div>'
    );
  }

  function renderModal() {
    const root = document.getElementById('modal-root');
    if (!root) return;
    let content = '';
    if (game.offlineGain) content = renderOfflineModal();
    else if (game.state.pendingEvent) content = renderEventModal();
    else if (ui.modal) content = renderModalContent(ui.modal);
    if (!content) { root.innerHTML = ''; return; }
    const prev = root.querySelector('.modal');
    const prevScroll = prev ? prev.scrollTop : 0;
    root.innerHTML = '<div class="modal-backdrop"><div class="modal">' + content + '</div></div>';
    const box = root.querySelector('.modal');
    if (box && ui.modal && !game.offlineGain && !game.state.pendingEvent) box.scrollTop = prevScroll;
    drawModalCanvases();
  }

  // ======================================================================
  //  Отрисовка canvas
  // ======================================================================
  function drawAltarCanvas() {
    const canvas = document.getElementById('altar-canvas');
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;
    const p = themeDef().palette;
    const cell = 10;
    ctx.clearRect(0, 0, 220, 220);
    // фон-свечение
    const grad = ctx.createRadialGradient(110, 120, 10, 110, 120, 110);
    grad.addColorStop(0, p.glow + '55');
    grad.addColorStop(1, 'rgba(0,0,0,0)');
    ctx.fillStyle = grad;
    ctx.fillRect(0, 0, 220, 220);
    const px = (x, y, w, h, color) => { ctx.fillStyle = color; ctx.fillRect(x * cell, y * cell, w * cell, h * cell); };
    // пол
    px(2, 18, 18, 3, p.purple);
    px(1, 20, 20, 2, p.panelHi);
    // алтарь: основание и столешница
    px(5, 15, 12, 4, p.panelHi);
    px(5, 15, 12, 1, p.bone);
    px(4, 14, 14, 1, p.bone);
    px(5, 16, 12, 1, p.red);
    // ткань
    px(9, 16, 4, 3, p.red);
    px(10, 17, 2, 2, p.amber);
    // свечи
    const candles = [[3, 8], [17, 8]];
    for (const [cx, cy] of candles) {
      px(cx, cy, 1, 6, p.bone);
      px(cx, cy + 6, 2, 1, p.bone);
      px(cx, cy - 1, 1, 1, p.amber);
      px(cx, cy - 2, 1, 1, p.amberHi);
    }
    // перевёрнутый крест / пентаграмма на столешнице
    ctx.fillStyle = p.amberHi;
    ctx.fillRect(109, 145, 2, 10);
    ctx.fillRect(103, 148, 14, 2);
    ctx.fillRect(108, 158, 4, 2);
    // череп-символ по центру над алтарём
    px(10, 6, 2, 2, p.bone);
    px(9, 7, 4, 2, p.bone);
    px(10, 7, 1, 1, p.panel);
    px(11, 7, 1, 1, p.panel);
    px(10, 9, 2, 1, p.bone);
    // угольки
    for (let i = 0; i < 6; i++) {
      const x = 2 + ((i * 7) % 18);
      const y = 5 + ((i * 5) % 7);
      ctx.fillStyle = i % 2 ? p.redBright : p.amber;
      ctx.fillRect(x * cell, y * cell, 2, 2);
    }
  }

  function drawWorldMap() {
    const canvas = document.getElementById('world-map-canvas');
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;
    const p = themeDef().palette;
    const cell = 10;
    ctx.fillStyle = '#050b16';
    ctx.fillRect(0, 0, 320, 180);
    ctx.fillStyle = '#1a2a22';
    for (let y = 0; y < DATA.WORLD_MASK.length; y++) {
      const row = DATA.WORLD_MASK[y];
      for (let x = 0; x < row.length; x++) {
        if (row[x] === '#') ctx.fillRect(x * cell, y * cell, cell, cell);
      }
    }
    for (const def of DATA.COUNTRIES) {
      const owned = game.countryOwned(def.id);
      const captured = game.isCountryCaptured(def.id);
      if (owned) {
        ctx.globalAlpha = captured ? 0.9 : 0.55;
        ctx.fillStyle = captured ? p.redBright : p.amber;
        ctx.fillRect(def.mapX * cell, def.mapY * cell, def.mapW * cell, def.mapH * cell);
        ctx.globalAlpha = 1;
        ctx.strokeStyle = captured ? p.redBright : p.amberHi;
        ctx.lineWidth = 2;
        ctx.strokeRect(def.mapX * cell + 1, def.mapY * cell + 1, def.mapW * cell - 2, def.mapH * cell - 2);
      } else {
        ctx.strokeStyle = 'rgba(140,122,153,0.45)';
        ctx.lineWidth = 1;
        ctx.strokeRect(def.mapX * cell + 2, def.mapY * cell + 2, def.mapW * cell - 4, def.mapH * cell - 4);
      }
    }
    // прицел-пятиконечная звезда в центре
    ctx.fillStyle = p.amberHi;
    ctx.font = '14px monospace';
    ctx.fillText('✦', 152, 96);
  }

  function drawShrineCanvas(canvas) {
    const id = canvas.dataset.shrine;
    const def = DATA.SHRINE_BY_ID[id];
    if (!def) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;
    const p = themeDef().palette;
    const colors = { income: p.amberHi, raid: p.redBright, inquisition: p.amber, events: p.bone };
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    const cols = 7, rows = 7;
    const cell = Math.min(canvas.width / cols, canvas.height / rows);
    const ox = (canvas.width - cell * cols) / 2;
    const oy = (canvas.height - cell * rows) / 2;
    ctx.fillStyle = colors[def.kind] || p.amber;
    for (let y = 0; y < def.glyph.length; y++) {
      const row = def.glyph[y];
      for (let x = 0; x < row.length; x++) {
        if (row[x] === '#') ctx.fillRect(ox + x * cell, oy + y * cell, cell, cell);
      }
    }
  }

  function drawCanvases() {
    if (ui.tab === 'temple') drawAltarCanvas();
    if (ui.tab === 'world') drawWorldMap();
  }

  function drawModalCanvases() {
    const root = document.getElementById('modal-root');
    if (!root) return;
    root.querySelectorAll('canvas[data-shrine]').forEach(drawShrineCanvas);
  }

  // ======================================================================
  //  Рендер и действия
  // ======================================================================
  function renderTab() {
    switch (ui.tab) {
      case 'temple': return viewTemple();
      case 'disciples': return viewDisciples();
      case 'rituals': return viewRituals();
      case 'world': return viewWorld();
      case 'raids': return viewRaids();
      case 'more': return viewMore();
      default: return viewTemple();
    }
  }

  function render() {
    applyTheme();
    renderTopbar();
    renderTabs();
    const scroll = document.getElementById('scroll');
    if (!scroll) return;
    const prev = scroll.scrollTop;
    const tabChanged = ui._renderedTab !== ui.tab;
    scroll.innerHTML = '<div class="tab-view">' + renderTab() + '</div>';
    scroll.scrollTop = tabChanged ? 0 : prev;
    ui._renderedTab = ui.tab;
    drawCanvases();
    renderModal();
  }

  // ---------- Звук (простой WebAudio) ----------
  let audioCtx = null;
  function playTone(freq, duration, type, volume) {
    if (!game.state.effectsOn) return;
    try {
      if (!audioCtx) {
        const Ctx = window.AudioContext || window.webkitAudioContext;
        if (!Ctx) return;
        audioCtx = new Ctx();
      }
      const osc = audioCtx.createOscillator();
      const gain = audioCtx.createGain();
      osc.type = type || 'sine';
      osc.frequency.value = freq;
      gain.gain.setValueAtTime(volume || 0.05, audioCtx.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.0001, audioCtx.currentTime + duration);
      osc.connect(gain).connect(audioCtx.destination);
      osc.start();
      osc.stop(audioCtx.currentTime + duration);
    } catch (e) { /* звук не критичен */ }
  }
  function soundTap() { playTone(170, 0.05, 'square', 0.03); }
  function soundBell() { playTone(880, 0.5, 'sine', 0.06); setTimeout(() => playTone(660, 0.4, 'sine', 0.04), 90); }

  function spawnFloat(text, x, y) {
    const div = document.createElement('div');
    div.className = 'float-text';
    div.textContent = text;
    div.style.position = 'fixed';
    div.style.left = (x + (Math.random() * 40 - 20)) + 'px';
    div.style.top = (y - 16) + 'px';
    div.style.zIndex = 120;
    div.style.pointerEvents = 'none';
    document.body.appendChild(div);
    setTimeout(() => { if (div.parentNode) div.parentNode.removeChild(div); }, 1150);
  }

  function handleTap(e) {
    const res = game.tap();
    soundTap();
    if (game.state.hapticsOn && navigator.vibrate) { try { navigator.vibrate(10); } catch (err) { /* ignore */ } }
    if (e && typeof e.clientX === 'number') {
      spawnFloat('+' + Fmt.n(res.influence), e.clientX, e.clientY);
      if (res.followers > 0) spawnFloat('+' + Fmt.rate(res.followers) + ' учеников', e.clientX, e.clientY + 14);
    }
    render();
  }

  function onClick(e) {
    const el = e.target.closest('[data-act]');
    if (!el) {
      if (e.target.classList && e.target.classList.contains('modal-backdrop')) {
        if (ui.modal && !game.offlineGain && !game.state.pendingEvent) {
          ui.modal = null;
          render();
        }
      }
      return;
    }
    if (el.disabled) return;
    const act = el.dataset.act;
    switch (act) {
      case 'tab':
        if (ui.tab !== el.dataset.tab) {
          ui.tab = el.dataset.tab;
          ui.modal = null;
          render();
        }
        break;
      case 'tap':
        handleTap(e);
        break;
      case 'upgrade-cat':
        ui.upgradeCat = el.dataset.cat;
        render();
        break;
      case 'buy-upgrade': {
        const def = DATA.UPGRADE_BY_ID[el.dataset.id];
        if (def && game.buyUpgrade(def)) { soundTap(); render(); }
        break;
      }
      case 'hire-acolyte':
        if (game.hireAcolyte()) { soundTap(); render(); }
        break;
      case 'ritual': {
        const id = el.dataset.id;
        if (game.castRitual(id)) {
          soundBell();
          const def = game.ritualDef(id);
          toast('Обряд: ' + (def ? def.name : id));
          render();
        }
        break;
      }
      case 'shield-trophy':
        if (game.placeTempleShield(true)) { soundBell(); toast('Оберег храма выставлен'); render(); }
        break;
      case 'shield-influence':
        if (game.placeTempleShield(false)) { soundBell(); toast('Оберег храма выставлен'); render(); }
        break;
      case 'open':
        ui.modal = { kind: el.dataset.modal, id: el.dataset.id || null };
        ui.resetConfirm = false;
        ui.rebirthConfirm = false;
        render();
        break;
      case 'close-modal':
        ui.modal = null;
        ui.resetConfirm = false;
        ui.rebirthConfirm = false;
        render();
        break;
      case 'close-offline':
        game.offlineGain = null;
        render();
        break;
      case 'resolve-event':
        if (game.resolveEvent(Number(el.dataset.index))) { render(); }
        break;
      case 'celebrate': {
        const res = game.celebrateFestival();
        if (res) {
          soundBell();
          toast('Праздник отмечен: ' + res.festival);
          render();
        }
        break;
      }
      case 'choose-omen': {
        const id = el.dataset.id;
        if (game.chooseOmen(id)) {
          const def = DATA.OMEN_BY_ID[id];
          soundBell();
          toast('Знамение: ' + (def ? def.name : id));
          render();
        }
        break;
      }
      case 'insert-shrine':
        if (game.insertShrine(el.dataset.id)) { soundTap(); render(); }
        break;
      case 'remove-shrine':
        if (game.removeShrine(Number(el.dataset.slot))) { soundTap(); render(); }
        break;
      case 'dismantle-shrine':
        if (game.dismantleShrine(el.dataset.id)) { soundBell(); render(); }
        break;
      case 'upgrade-shrine':
        if (game.upgradeShrine(el.dataset.id)) { soundBell(); render(); }
        break;
      case 'upgrade-outlet': {
        const def = DATA.MEDIA_OUTLETS.find((o) => o.id === el.dataset.id);
        if (def && game.upgradeOutlet(def)) { soundTap(); render(); }
        break;
      }
      case 'upgrade-star': {
        const def = DATA.STARS.find((o) => o.id === el.dataset.id);
        if (def && game.upgradeStar(def)) { soundTap(); render(); }
        break;
      }
      case 'buy-country':
        if (game.buyCountry(el.dataset.id)) { soundBell(); toast('Страна обращается'); render(); }
        break;
      case 'buy-branch':
        if (game.buyBranch(el.dataset.id)) { soundTap(); render(); }
        break;
      case 'buy-sphere':
        if (game.buySphereSegment(el.dataset.country, el.dataset.sphere)) { soundTap(); render(); }
        break;
      case 'start-mission':
        if (game.startMission(el.dataset.id)) { soundBell(); render(); }
        break;
      case 'raid-op': {
        const out = game.performRaid(el.dataset.op, el.dataset.target);
        if (out) {
          if (out.success) soundBell(); else soundTap();
          toast((out.success ? 'Успех: ' : 'Провал: ') + out.operationName + (out.loot > 0 ? ' · +' + Fmt.n(out.loot) : ''));
          render();
        }
        break;
      }
      case 'buy-blessing': {
        const def = game.abyssBlessingDef(el.dataset.id);
        if (def && game.buyBlessing(def)) { soundBell(); render(); }
        break;
      }
      case 'attempt-trial': {
        const res = game.attemptAbyssTrial();
        if (res) {
          soundBell();
          toast('Пройден этаж: ' + res.floorName + ' · +' + Fmt.n(res.influenceReward));
          render();
        }
        break;
      }
      case 'forge': {
        const def = game.cryptDef(el.dataset.id);
        if (def && game.forge(def)) { soundBell(); render(); }
        break;
      }
      case 'treasury-influence-trophy':
        if (game.buyTrophyWithInfluence()) { soundTap(); render(); }
        break;
      case 'treasury-trophy-essence':
        if (game.buyEssenceWithTrophies()) { soundTap(); render(); }
        break;
      case 'treasury-essence-influence':
        if (game.buyInfluenceWithEssence()) { soundBell(); render(); }
        break;
      case 'market-buy':
        if (game.buyMarketLot(el.dataset.id)) { soundBell(); render(); }
        break;
      case 'hire-investigator':
        if (game.hireInvestigator()) { soundTap(); render(); }
        break;
      case 'send-inquisitors': {
        const res = game.sendInquisitors(el.dataset.id);
        if (res) {
          if (res.success) soundBell(); else soundTap();
          toast(res.success ? 'Дело закрыто: ' + res.rewardText : 'Еретики ускользнули');
          render();
        }
        break;
      }
      case 'familiar-upgrade': {
        const def = game.familiarDef(el.dataset.id);
        if (def && game.upgradeFamiliar(def)) { soundBell(); render(); }
        break;
      }
      case 'claim-achievement':
        if (game.claimAchievement(el.dataset.id)) { soundBell(); render(); }
        break;
      case 'buy-prestige':
        if (game.buyPrestige(el.dataset.id)) { soundBell(); render(); }
        break;
      case 'rebirth-step':
        if (!ui.rebirthConfirm) {
          ui.rebirthConfirm = true;
          render();
        } else {
          ui.rebirthConfirm = false;
          const earned = game.rebirth();
          if (earned > 0) {
            soundBell();
            toast('Перерождение: +' + earned + ' печатей');
            ui.modal = null;
            render();
          }
        }
        break;
      case 'set-theme':
        if (game.selectTheme(el.dataset.id)) { soundTap(); render(); }
        break;
      case 'toggle-setting': {
        const key = el.dataset.key;
        if (key === 'hapticsOn' || key === 'ambientOn' || key === 'effectsOn') {
          game.state[key] = !game.state[key];
          render();
        }
        break;
      }
      case 'reset-step':
        if (!ui.resetConfirm) {
          ui.resetConfirm = true;
          render();
        } else {
          ui.resetConfirm = false;
          game.resetAll();
          ui.modal = null;
          soundBell();
          toast('Всё сожжено. Новая секта начинается с нуля.');
          render();
        }
        break;
      case 'accept-crown':
        if (!game.hasRelic('worldCrown')) {
          game.state.collectedRelics.push('worldCrown');
          game.addChronicle('Принята Корона Мира: +100% ко всему доходу навсегда', '👑');
          soundBell();
          render();
        }
        break;
      default:
        break;
    }
  }

  // ---------- Инициализация ----------
  function init() {
    document.addEventListener('pointerdown', () => { ui.pointerDown = true; }, true);
    document.addEventListener('pointerup', () => {
      setTimeout(() => { ui.pointerDown = false; }, 80);
    }, true);
    document.addEventListener('pointercancel', () => { ui.pointerDown = false; }, true);
    document.addEventListener('click', onClick);
    window.addEventListener('beforeunload', () => game.save());
    let lastTick = (typeof performance !== 'undefined' ? performance.now() : Date.now());
    setInterval(() => {
      const now = (typeof performance !== 'undefined' ? performance.now() : Date.now());
      let dt = (now - lastTick) / 1000;
      lastTick = now;
      if (dt < 0) dt = 0;
      if (dt > 5) dt = 0.25;
      game.tick(dt);
      renderTopbar();
    }, 250);
    setInterval(() => {
      if (ui.pointerDown) return;
      render();
    }, 700);
    applyTheme();
    render();
    // Если открылся весь прогресс заново — быстрый приветственный тост
    if (!game.loadedFromSave) toast('Секта основана. Тапни по алтарю, чтобы начать.');
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();

