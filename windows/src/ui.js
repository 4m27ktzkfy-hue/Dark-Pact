/* Dark Pact — интерфейс Windows-порта */
(function () {
  'use strict';
  const DATA = window.DP_DATA;
  const Fmt = window.DPFmt;
  const PX = window.DPPixel || null;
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
    raidOutcome: null,
    lastAltarTap: -1000,
    sacrificeGifts: {},
    achievementsCategory: 'all',
    achievementsFilter: 'all',
    achievementsSearch: '',
    foolSelectedCardId: null,
    _foolLastAnimSeq: 0,
  };

  const TABS = [
    { id: 'temple', title: 'Храм', icon: 'flame' },
    { id: 'disciples', title: 'Ученики', icon: 'cultist' },
    { id: 'sect', title: 'Секта', icon: 'pentagram' },
    { id: 'buildings', title: 'Строения', icon: 'hammer' },
    { id: 'rituals', title: 'Обряды', icon: 'moon' },
    { id: 'world', title: 'Мир', icon: 'globe' },
    { id: 'more', title: 'Ещё', icon: 'altar' },
  ];

  const DISPLAY_ASPECTS = ['16:9', '16:10', '4:3', '5:3', '5:4'];
  const DISPLAY_STORAGE_KEY = 'darkpact_windows_display_v1';
  const ASPECT_RATIOS = {
    '16:9': 16 / 9,
    '16:10': 16 / 10,
    '4:3': 4 / 3,
    '5:3': 5 / 3,
    '5:4': 5 / 4,
  };
  const displayState = {
    settings: { mode: 'window', aspect: '16:9', width: 1280, height: 720 },
    modes: [],
    display: null,
    loaded: false,
  };

  function aspectRatioValue(aspect) {
    return ASPECT_RATIOS[aspect] || ASPECT_RATIOS['16:9'];
  }

  function aspectFromSize(w, h) {
    if (!w || !h) return null;
    const ratio = w / h;
    let best = null;
    let bestDiff = Infinity;
    for (const a of DISPLAY_ASPECTS) {
      const diff = Math.abs(ratio - ASPECT_RATIOS[a]);
      if (diff < bestDiff) { bestDiff = diff; best = a; }
    }
    return best && bestDiff <= 0.03 ? best : null;
  }

  function normalizeDisplaySettings(input) {
    const next = Object.assign({}, displayState.settings);
    if (input && typeof input === 'object') {
      if (input.mode === 'window' || input.mode === 'borderless') next.mode = input.mode;
      if (ASPECT_RATIOS[input.aspect]) next.aspect = input.aspect;
      const w = Math.round(Number(input.width));
      const h = Math.round(Number(input.height));
      if (Number.isFinite(w) && w >= 800 && w <= 7680) next.width = w;
      if (Number.isFinite(h) && h >= 600 && h <= 4320) next.height = h;
    }
    return next;
  }

  function buildDisplayModes(pairs) {
    const seen = new Map();
    for (const pair of pairs || []) {
      if (!pair) continue;
      const rawW = Array.isArray(pair) ? pair[0] : pair.width;
      const rawH = Array.isArray(pair) ? pair[1] : pair.height;
      const w = Math.round(Number(rawW));
      const h = Math.round(Number(rawH));
      if (!Number.isFinite(w) || !Number.isFinite(h)) continue;
      if (w < 800 || h < 600 || w > 7680 || h > 4320) continue;
      const key = w + 'x' + h;
      if (seen.has(key)) continue;
      const aspect = aspectFromSize(w, h);
      seen.set(key, {
        width: w,
        height: h,
        aspect: aspect || (w / h).toFixed(2).replace('.', ','),
        label: w + ' × ' + h,
      });
    }
    return Array.from(seen.values()).sort((a, b) => (b.width - a.width) || (b.height - a.height));
  }

  function fallbackDisplayModes() {
    const pairs = [
      [3840, 2160], [3440, 1440], [2560, 1600], [2560, 1440], [2560, 1080],
      [1920, 1200], [1920, 1080], [1680, 1050], [1600, 900], [1600, 1200],
      [1440, 1080], [1440, 900], [1366, 768], [1280, 1024], [1280, 800],
      [1280, 720], [1024, 768], [800, 600],
    ];
    try {
      if (window.screen && window.screen.width && window.screen.height) {
        pairs.push([window.screen.width, window.screen.height]);
      }
    } catch (e) { /* ignore */ }
    return buildDisplayModes(pairs);
  }

  function loadLocalDisplaySettings() {
    try {
      const raw = window.localStorage.getItem(DISPLAY_STORAGE_KEY);
      if (!raw) return normalizeDisplaySettings(null);
      return normalizeDisplaySettings(JSON.parse(raw));
    } catch (e) {
      return normalizeDisplaySettings(null);
    }
  }

  function saveLocalDisplaySettings() {
    try {
      window.localStorage.setItem(DISPLAY_STORAGE_KEY, JSON.stringify(displayState.settings));
    } catch (e) { /* ignore */ }
  }

  function applyViewportFrame() {
    const app = document.getElementById('app');
    if (!app) return;
    const vw = window.innerWidth || displayState.settings.width || 1280;
    const vh = window.innerHeight || displayState.settings.height || 720;
    const ratio = aspectRatioValue(displayState.settings.aspect);
    let w = vw;
    let h = Math.round(vw / ratio);
    if (h > vh) {
      h = vh;
      w = Math.round(vh * ratio);
    }
    app.style.width = Math.max(1, w) + 'px';
    app.style.height = Math.max(1, h) + 'px';
  }

  function modeLabel(mode) {
    return mode === 'borderless' ? 'без рамок' : 'оконный';
  }

  function bestModeForAspect(aspect) {
    const ratio = aspectRatioValue(aspect);
    const list = displayState.modes.length ? displayState.modes : fallbackDisplayModes();
    const curW = displayState.settings.width;
    const curH = displayState.settings.height;
    const candidates = list.filter((m) => Math.abs((m.width / m.height) - ratio) < 0.03);
    if (!candidates.length) {
      return { width: curW, height: clamp(Math.round(curW / ratio), 600, 4320) };
    }
    const curArea = curW * curH;
    candidates.sort((a, b) => (Math.abs(a.width * a.height - curArea) - Math.abs(b.width * b.height - curArea)) || (b.width - a.width));
    return candidates[0];
  }

  function displayApply(patch, opts) {
    const options = opts || {};
    displayState.settings = normalizeDisplaySettings(Object.assign({}, displayState.settings, patch || {}));
    saveLocalDisplaySettings();
    applyViewportFrame();
    const api = window.dpDisplay;
    if (!api || typeof api.apply !== 'function') {
      if (options.notify) toast('Настройки экрана сохранены');
      return Promise.resolve(null);
    }
    let pending;
    try {
      pending = Promise.resolve(api.apply(Object.assign({}, displayState.settings)));
    } catch (e) {
      if (options.notify) toast('Не удалось применить настройки экрана');
      return Promise.resolve(null);
    }
    return pending.then((result) => {
      if (options.notify) {
        toast('Экран: ' + modeLabel(displayState.settings.mode) + ' · ' + displayState.settings.width + '×' + displayState.settings.height + ' · ' + displayState.settings.aspect);
      }
      return result;
    }).catch(() => {
      if (options.notify) toast('Не удалось применить настройки экрана');
      return null;
    });
  }

  async function loadDisplayState() {
    displayState.settings = loadLocalDisplaySettings();
    displayState.modes = fallbackDisplayModes();
    displayState.loaded = true;
    applyViewportFrame();
    const api = window.dpDisplay;
    if (!api) return;
    try {
      if (typeof api.info === 'function') {
        const info = await api.info();
        if (info && info.settings) displayState.settings = normalizeDisplaySettings(info.settings);
        if (info && Array.isArray(info.modes) && info.modes.length) displayState.modes = buildDisplayModes(info.modes);
        if (info && info.display) displayState.display = info.display;
        applyViewportFrame();
        saveLocalDisplaySettings();
        if (ui.modal && ui.modal.kind === 'settings') render();
      }
    } catch (e) { /* остаёмся на локальных настройках */ }
    try {
      if (typeof api.onChanged === 'function') {
        api.onChanged((settings) => {
          displayState.settings = normalizeDisplaySettings(settings);
          saveLocalDisplaySettings();
          applyViewportFrame();
          if (ui.modal && ui.modal.kind === 'settings') render();
        });
      }
    } catch (e) { /* ignore */ }
  }

  async function rescanDisplayModes(notify) {
    const api = window.dpDisplay;
    if (!api || typeof api.modes !== 'function') {
      if (notify) toast('Список разрешений доступен в приложении');
      return;
    }
    try {
      const out = await api.modes();
      if (out && Array.isArray(out.modes) && out.modes.length) displayState.modes = buildDisplayModes(out.modes);
      if (out && out.display) displayState.display = out.display;
      if (notify) toast('Список разрешений обновлён: ' + displayState.modes.length);
    } catch (e) {
      if (notify) toast('Не удалось обновить список разрешений');
    }
    render();
  }

  function icon(name, size, color) {
    if (PX && PX.svg) {
      const svg = PX.svg(name, size || 18, color);
      if (svg) return svg;
    }
    const fallback = { flame: '🔥', cultist: '👥', pentagram: '⛧', moon: '🌙', globe: '🗺', shield: '🛡', altar: '⚙', coin: '💰', crown: '👑', scroll: '📜' };
    return '<span class="emoji-px">' + (fallback[name] || name) + '</span>';
  }

  function iconFromEmoji(emoji, size) {
    if (PX && PX.html) {
      const html = PX.html(emoji, size || 16);
      if (html) return html;
    }
    return '<span class="emoji-px">' + emoji + '</span>';
  }

  function hydrateIcons(root) {
    if (PX && PX.hydrate && root) PX.hydrate(root);
  }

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

  const MODAL_BADGE_KEYS = {
    calendar: 'temple.calendar',
    omen: 'temple.omen',
    sacrifice: 'temple.sacrifice',
    mediaStars: 'disciples.mediaStars',
    orders: 'disciples.orders',
    missions: 'world.missions',
    cathedrals: 'world.cathedrals',
    pilgrimage: 'world.pilgrimage',
    abyssTree: 'raids.abyss',
    abyssTrials: 'raids.trials',
    crypt: 'more.crypt',
    market: 'more.market',
    inquisition: 'more.inquisition',
    familiars: 'more.familiars',
    achievements: 'more.achievements',
  };

  function notifBadge(key, corner) {
    const n = game.badgeCount(key);
    if (!n) return '';
    return '<span class="notif-badge' + (corner ? ' corner' : '') + '">' + (n > 99 ? '99+' : n) + '</span>';
  }

  function ackModalBadge(modal) {
    if (!modal) return;
    if (modal.kind === 'country' && modal.id) {
      game.acknowledgeCapture(modal.id);
    } else if (modal.kind === 'missions') {
      game.acknowledgeCompletedMissions();
    }
  }

  function themeDef() {
    return DATA.THEME_BY_ID[game.state.theme] || DATA.THEMES[0];
  }

  function prefersReducedMotion() {
    try {
      return !!(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);
    } catch (e) {
      return false;
    }
  }

  function applyInterfaceScale() {
    const s = game.interfaceSettings();
    const root = document.documentElement;
    root.style.setProperty('--ui-scale', String(s.scale));
    root.classList.toggle('ui-compact', s.compact);
  }

  function applyAppearance() {
    const a = game.appearanceSettings();
    const root = document.documentElement;
    const reduced = a.reduceMotion || prefersReducedMotion();
    root.style.setProperty('--appearance-bg', String(a.backgroundAnimations));
    root.style.setProperty('--appearance-particles', String(a.particles));
    root.style.setProperty('--appearance-card-speed', (0.45 * (1 - a.cardSpeed)).toFixed(3) + 's');
    root.classList.toggle('appearance-bg', a.backgroundAnimations > 0.001);
    root.classList.toggle('appearance-particles', a.particles > 0.001);
    root.classList.toggle('appearance-button-glow', a.buttonGlow);
    root.classList.toggle('appearance-border-glow', a.borderGlow);
    root.classList.toggle('appearance-crt', a.crtEffect);
    root.classList.toggle('appearance-reduce-motion', reduced);
  }

  function applyTheme() {
    const def = themeDef();
    const p = def.palette;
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
    const struct = (DATA.THEME_STRUCTURE && DATA.THEME_STRUCTURE[def.id]) || { corner: 'gothic', pattern: 'ritual', divider: 'emberLine', particles: 'drops', tracking: 2 };
    document.documentElement.setAttribute('data-theme', def.id);
    document.documentElement.setAttribute('data-corner', struct.corner || 'gothic');
    document.documentElement.setAttribute('data-divider', struct.divider || 'emberLine');
    document.documentElement.setAttribute('data-pattern', struct.pattern || 'ritual');
    root.setProperty('--tracking', (struct.tracking || 2) + 'px');
    if (window.__dpParticles) window.__dpParticles.theme = def.id;
    if (PX && PX.setPalette) PX.setPalette(p, def.id);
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
    const def = themeDef();
    const p = def.palette;
    const motif = PX && PX.motifName ? PX.motifName(def.id) : 'flame';
    el.innerHTML =
      '<div class="topbar-main">' +
        '<div class="topbar-brand">' +
          '<div class="topbar-emblem">' + icon(motif, 20, p.amberHi) + '</div>' +
          '<div class="grow">' +
            '<div class="topbar-title"><span class="brand-star">✦</span> ' + esc(game.beyondDistortedHeading('СЕКТА «ТЁМНЫЙ ПАКТ»')) + '</div>' +
            '<div class="topbar-sub">' + icon('cultist', 12, p.redBright) + ' ' + Fmt.n(s.followers) + ' учеников</div>' +
          '</div>' +
        '</div>' +
      '</div>' +
      '<div class="topbar-currencies">' +
        '<div class="currency-tile">' +
          '<div class="cur-main">' + icon('flame', 15, p.amberHi) + Fmt.n(s.influence) + '</div>' +
          '<div class="cur-label"><span>ВЛИЯНИЕ</span><span></span></div>' +
        '</div>' +
        '<div class="currency-tile usdt">' +
          '<div class="cur-main" style="color:var(--usdt)">' + icon('coin', 15, p.bone) + Fmt.rate(s.usdt || 0) + '</div>' +
          '<div class="cur-label"><span>USDT</span><span class="cur-sub">' + Fmt.rate(game.incomePerSecond) + ' /с</span></div>' +
        '</div>' +
      '</div>' +
      '<div class="topbar-res">' +
        '<span class="res-item">' + icon('pentagram', 10, p.amber) + ' Печати: <b>' + s.seals + '</b></span>' +
        '<span class="res-item">' + icon('cultist', 10, p.amber) + ' Люди: <b>' + s.sectPeople.length + '/' + game.sectPeopleLimit() + '</b></span>' +
        '<span class="res-item">' + icon('scroll', 10, p.amber) + ' Покровитель: <b>' + esc(game.leaderDef(s.selectedLeaderId).name) + '</b></span>' +
      '</div>';
  }

  function renderTabs() {
    const el = document.getElementById('tabbar');
    if (!el) return;
    const p = themeDef().palette;
    el.innerHTML = TABS.map((t) =>
      '<button class="tab-btn ' + (ui.tab === t.id ? 'active' : '') + '" data-act="tab" data-tab="' + t.id + '">' +
        '<span class="ico">' + icon(t.icon, 19, ui.tab === t.id ? p.amberHi : p.dim) + '</span><span>' + t.title + '</span>' +
        notifBadge(t.id) +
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
    if (game.blackMarketIncomeMultiplier > 1) buffs.push('📈 Печать изобилия ×2 · ' + Fmt.clock((game.state.blackMarketIncomeEnds - now) / 1000));
    if (game.rewardTapActive) buffs.push('🔥 Пламя проповеди ×2 · ' + Fmt.clock((game.state.rewardTapBoostEnds - now) / 1000));
    if (game.rewardIncomeActive) buffs.push('📈 Волна изобилия ×2 · ' + Fmt.clock((game.state.rewardIncomeBoostEnds - now) / 1000));
    if (game.alchemyTapActive) buffs.push('⚡ Эликсир ярости ×3 · ' + Fmt.clock(game.alchemyTapRemaining));
    if (game.alchemyIncomeActive) buffs.push('💵 Эликсир казны ×2 · ' + Fmt.clock(game.alchemyIncomeRemaining));
    if (game.alchemyFaithActive) buffs.push('🔥 Эликсир веры ×2 · ' + Fmt.clock(game.alchemyFaithRemaining));
    if (game.beyondIncomeMultiplier !== 1) {
      const pct = Math.round((game.beyondIncomeMultiplier - 1) * 100);
      buffs.push('👁 Взгляд извне ' + (pct >= 0 ? '+' : '−') + Math.abs(pct) + '% · ' + Fmt.clock(game.beyondIncomeRemaining(now)));
    }
    return buffs;
  }

  function curseCardHtml(curse, showSource) {
    const kind = DATA.SECT_CURSE_BY_ID[curse && curse.kind];
    if (!kind) return '';
    const remaining = Math.max(0, (curse.endsAt - Date.now()) / 1000);
    const canT = game.canRemoveSectCurse(curse.targetID, true);
    const canE = game.canRemoveSectCurse(curse.targetID, false);
    return (
      '<div class="card" style="border-color:var(--red)">' +
        '<div class="row">' +
          '<span style="font-size:16px">' + kind.icon + '</span>' +
          '<div class="grow">' +
            '<div class="small bone">' + esc(kind.name.toUpperCase()) + (curse.tier > 1 ? ' ×' + curse.tier : '') + '</div>' +
            '<div class="tiny red-text">' + esc(game.sectCurseEffectText(curse)) + '</div>' +
            (showSource ? '<div class="tiny muted">Проклятие секты «' + esc(curse.targetName) + '»</div>' : '') +
            '<div class="tiny amber-text">Осталось: ' + Fmt.clock(remaining) + '</div>' +
          '</div>' +
        '</div>' +
        '<div class="row" style="margin-top:6px">' +
          '<button class="btn small-btn flex-btn" data-act="remove-curse" data-target="' + esc(curse.targetID) + '" data-pay="trophy"' + (canT ? '' : ' disabled') + '>СНЯТЬ · 1 ТРОФЕЙ</button>' +
          '<button class="btn small-btn flex-btn" data-act="remove-curse" data-target="' + esc(curse.targetID) + '" data-pay="essence"' + (canE ? '' : ' disabled') + '>СНЯТЬ · 1 ЭССЕНЦИЯ</button>' +
        '</div>' +
      '</div>'
    );
  }

  function sectionTitle(main, sub) {
    const title = esc(game.beyondDistortedHeading(main));
    return '<div class="section-title"><div class="st-main">' + title + '</div>' + (sub ? '<div class="st-sub">' + sub + '</div>' : '') + '</div>';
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
    const curses = [];
    const sacrificeActive = DATA.SACRIFICE_BOOSTS.find((b) => game.sacrificeBoostActive(b.id));
    const sacrificeSub = s.sacrificeOfferedToday
      ? (sacrificeActive
          ? sacrificeActive.icon + ' ' + sacrificeActive.name + ' · ' + Fmt.clock(game.sacrificeBoostRemaining(sacrificeActive.id))
          : 'Дар принесён · обновление через ' + Fmt.duration(game.secondsUntilNextSacrifice()))
      : 'Раз в сутки: три подношения и два дара';
    const foundShrines = Object.keys(s.shrineInventory || {}).length;
    const incomeGrid = incomes.length
      ? '<div class="grid2">' +
          incomes.map((x) => '<div class="panel" style="padding:7px 9px"><div class="tiny muted">' + x.label + '</div><div class="small amber-text">+' + Fmt.rate(x.value) + ' /с</div></div>').join('') +
        '</div>'
      : '<div class="panel small muted">Доход появится, когда придут первые ученики.</div>';
    return (
      sectionTitle('ПРОПОВЕДЬ У АЛТАРЯ', 'Тапни по алтарю: каждая проповедь приносит влияние и учеников.') +
      (buffs.length ? '<div class="panel amber"><div class="row wrap">' + buffs.map((b) => '<span class="badge">' + esc(b) + '</span>').join('') + '</div></div>' : '') +
      '<div class="pc-split wide-left">' +
        '<div class="pc-col">' +
          '<div class="altar-wrap"><canvas id="altar-canvas" class="altar-canvas" width="270" height="260" data-act="tap" aria-label="Алтарь — проповедь"></canvas></div>' +
          '<div class="panel" style="text-align:center">' +
            '<div class="amber-text" style="font-size:12px">За проповедь: +' + Fmt.rate(game.tapValue) + ' влияния</div>' +
            (game.followersPerTap > 0 ? '<div class="small muted">+' + Fmt.rate(game.followersPerTap) + ' учеников за проповедь</div>' : '') +
          '</div>' +
          '<button class="btn" data-act="tap">ПРОПОВЕДОВАТЬ<span class="sub">+' + Fmt.n(game.tapValue) + ' влияния</span></button>' +
        '</div>' +
        '<div class="pc-col">' +
          '<div class="panel amber">' +
            '<div class="row between"><div class="small bone">ДОХОД СЕКТЫ</div><div class="small amber-text">+' + Fmt.rate(game.incomePerSecond) + ' /с</div></div>' +
            incomeGrid +
            (game.passiveInfluencePerSecond > 0
              ? '<div class="tiny amber-text" style="margin-top:6px">Пассивный приток влияния: +' + Fmt.rate(game.passiveInfluencePerSecond) + ' /с</div>'
              : '<div class="tiny muted" style="margin-top:6px">Пассивный приток влияния появится после покупки улучшений категории «Пассив».</div>') +
          '</div>' +
          '<button class="btn panel-btn small-btn" data-act="open" data-modal="sacrifice">' + notifBadge('temple.sacrifice', true) + '🔥 ЖЕРТВЕННИК<span class="sub">' + esc(sacrificeSub) + '</span></button>' +
          '<div class="row">' +
            '<button class="btn panel-btn small-btn flex-btn" data-act="open" data-modal="calendar">' + notifBadge('temple.calendar', true) + '📅 КАЛЕНДАРЬ<span class="sub">' + festival.name + '</span></button>' +
            '<button class="btn panel-btn small-btn flex-btn" data-act="open" data-modal="reliquary">📦 РЕЛИКВАРИЙ<span class="sub">Святынь: ' + foundShrines + ' из ' + DATA.SHRINES.length + '</span></button>' +
            '<button class="btn panel-btn small-btn flex-btn" data-act="open" data-modal="omen">' + notifBadge('temple.omen', true) + '✨ ЗНАМЕНИЕ<span class="sub">' + (s.omenChosen ? 'Выбрано' : 'Ждёт выбора') + '</span></button>' +
          '</div>' +
        '</div>' +
      '</div>'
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
      case 'raidPowerAdd': return 'Сила проповеди +' + Fmt.rate(v * 100) + '% за ур.';
      case 'sphereEfficiencyAdd': return 'Операции в странах +' + Fmt.rate(v * 100) + '% за ур.';
      case 'mediaReachAdd': return 'Медиа-охват +' + Fmt.n(v) + ' за ур.';
      case 'starPowerAdd': return 'Сила звёзд +' + Fmt.rate(v * 100) + '% за ур.';
      case 'costReduce': return 'Цены стран и операций −' + Fmt.rate(v * 100) + '% за ур.';
      case 'influenceRateAdd': return 'Влияние +' + Fmt.rate(v) + '/с за ур.';
      default: return '';
    }
  }

  function viewDisciples() {
    const s = game.state;
    const cat = DATA.UPGRADE_CATS.find((c) => c.id === ui.upgradeCat) || DATA.UPGRADE_CATS[0];
    const list = DATA.UPGRADES.filter((u) => u.cat === cat.id && (game.isUpgradeUnlocked(u) || s.totalInfluence >= u.unlockAt));
    const acolyteCost = game.acolyteCost();
    return (
      sectionTitle('УЧЕНИКИ', 'Паства, улучшения и слуги Пакта. Всё, что покупается за влияние, работает на доход и силу проповеди.') +
      '<div class="pc-split wide-right">' +
        '<div class="pc-col">' +
          '<div class="panel amber">' +
            stat('Учеников', Fmt.n(s.followers), 'bone') +
            stat('Учеников в секунду', '+' + Fmt.rate(game.followersPerSecond), 'amber-text') +
            stat('Учеников за проповедь', '+' + Fmt.rate(game.followersPerTap)) +
            stat('Доход секты', '+' + Fmt.rate(game.incomePerSecond) + ' /с', 'amber-text') +
            stat('Медиа-охват', Fmt.n(game.mediaReach)) +
            stat('Звёзд завербовано', String(game.starsTotalLevels)) +
            stat('Пассивное влияние', '+' + Fmt.rate(game.passiveInfluencePerSecond) + ' /с', game.passiveInfluencePerSecond > 0 ? 'amber-text' : '') +
            stat('Людей в секте', s.sectPeople.length + ' из ' + game.sectPeopleLimit()) +
          '</div>' +
          '<div class="panel">' +
            '<div class="row between"><div class="small bone">Служки: ' + s.acolytes + '</div><div class="tiny amber-text">+' + Fmt.rate(game.acolyteIncomePerSecond) + ' /с</div></div>' +
            '<div class="tiny muted" style="margin:4px 0 8px">Служки сами проводят проповедь раз в секунду — без вашего участия.</div>' +
            '<button class="btn small-btn" data-act="hire-acolyte"' + (s.influence >= acolyteCost ? '' : ' disabled') + '>НАНЯТЬ СЛУЖКУ<span class="sub">' + Fmt.n(acolyteCost) + ' влияния</span></button>' +
          '</div>' +
          '<div class="row">' +
            '<button class="btn panel-btn small-btn flex-btn" data-act="open" data-modal="mediaStars">' + notifBadge('disciples.mediaStars', true) + '📺 СМИ И ЗВЁЗДЫ</button>' +
            '<button class="btn panel-btn small-btn flex-btn" data-act="open" data-modal="relics">💎 РЕЛИКВИИ · ×' + Fmt.rate(game.relicMultiplier) + '</button>' +
          '</div>' +
          '<button class="btn panel-btn small-btn" data-act="open" data-modal="orders">' + notifBadge('disciples.orders', true) + '🛡 ОРДЕНА · численность ' + game.totalOrderMembers + '</button>' +
        '</div>' +
        '<div class="pc-col">' +
          '<div class="chip-grid">' +
            DATA.UPGRADE_CATS.map((c) =>
              '<button class="chip ' + (ui.upgradeCat === c.id ? 'active' : '') + '" data-act="upgrade-cat" data-cat="' + c.id + '">' + c.icon + ' ' + c.short + notifBadge('disciples.cat.' + c.id) + '</button>'
            ).join('') +
          '</div>' +
          '<div class="cards-grid">' + list.map(upgradeCard).join('') + '</div>' +
          (list.length === 0 ? '<div class="panel small muted">В этой ветви пока нечего покупать — накопите больше влияния.</div>' : '') +
        '</div>' +
      '</div>'
    );
  }

  // ======================================================================
  //  Вкладка «Строения»
  // ======================================================================
  function buildingCardHtml(def) {
    const built = game.isBuildingBuilt(def.id);
    const started = game.state.buildingStartDates[def.id] || 0;
    const unlocked = game.isBuildingUnlocked(def);
    const progress = started ? game.buildingProgressState(def, started) : null;
    const remaining = started ? game.buildingRemaining(def.id) : 0;
    const can = game.canStartBuilding(def);
    let status = '';
    if (built) {
      status = '<div class="badge">ПОСТРОЕНО</div>';
    } else if (started && progress) {
      const phaseNo = Math.min(def.phases, progress.completedPhases + 1);
      status =
        '<div class="tiny amber-text">Фаза ' + phaseNo + ' из ' + def.phases + ' · до конца ' + Fmt.duration(remaining) + '</div>' +
        '<div class="bar"><i style="width:' + Math.max(2, Math.round(progress.totalFraction * 100)) + '%"></i></div>' +
        '<div class="tiny muted">Идёт стройка: фазы сменяются сами, в том числе оффлайн.</div>';
    } else if (!unlocked) {
      status = '<div class="tiny muted">Сначала завершите предыдущую стройку.</div>';
    } else {
      status =
        '<button class="btn small-btn" data-act="start-building" data-id="' + def.id + '"' + (can ? '' : ' disabled') + '>НАЧАТЬ СТРОЙКУ<span class="sub">' + Fmt.n(def.cost) + ' влияния · ' + def.phases + ' фаз · ' + Fmt.duration(def.totalDuration) + '</span></button>';
    }
    const effectText = (DATA.BUILDING_EFFECT_TEXT[def.effect] || ((v) => '+' + v))(def.bonus);
    return (
      '<div class="card building-card ' + (built ? 'amber' : '') + (unlocked ? '' : ' locked') + '">' +
        '<div class="row">' +
          '<canvas class="building-glyph" data-building="' + def.id + '" width="66" height="66"></canvas>' +
          '<div class="grow">' +
            '<div class="small bone">' + esc(def.name) + '</div>' +
            '<div class="tiny muted">' + esc(def.flavor) + '</div>' +
          '</div>' +
        '</div>' +
        '<div class="tiny amber-text">' + esc(effectText) + '</div>' +
        status +
      '</div>'
    );
  }

  function viewBuildings() {
    const s = game.state;
    const builtCount = (s.completedBuildings || []).length;
    const next = game.nextBuildingDef();
    const activeCount = Object.keys(s.buildingStartDates || {}).length;
    return (
      sectionTitle('СТРОЕНИЯ СЕКТЫ', 'Цепочка из ' + DATA.BUILDINGS.length + ' сооружений: каждое открывается после предыдущего, идёт часами и усиливает секту.') +
      '<div class="panel amber">' +
        stat('Людей в секте', s.sectPeople.length + ' из ' + game.sectPeopleLimit(), 'amber-text') +
        stat('Построено', builtCount + ' из ' + DATA.BUILDINGS.length) +
        stat('Идёт строек', String(activeCount)) +
        (next
          ? stat('Следующее сооружение', next.name + ' · ' + (DATA.BUILDING_EFFECT_TEXT[next.effect] || ((v) => '+' + v))(next.bonus))
          : stat('Все сооружения', 'Построены: секта окрепла')) +
      '</div>' +
      '<div class="cards-grid">' + DATA.BUILDINGS.map(buildingCardHtml).join('') + '</div>'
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
      '<div class="pc-split">' +
        '<div class="pc-col">' +
          '<div class="panel amber">' +
            stat('Влияние', Fmt.n(s.influence), 'amber-text') +
            stat('Сила обрядов', '×' + Fmt.rate(game.ritualPower)) +
            stat('Активных обрядов', String(DATA.RITUALS.filter((r) => (s.ritualEnds[r.id] || 0) > now).length)) +
          '</div>' +
        '</div>' +
        '<div class="pc-col">' +
          '<div class="cards-grid compact">' +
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
          }).join('') +
          '</div>' +
        '</div>' +
      '</div>'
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
    const countryCards = DATA.COUNTRIES.map((def) => {
      const owned = game.countryOwned(def.id);
      const cap = game.isCountryCaptured(def.id);
      const cost = game.countryCost(def);
      return (
        '<div class="card country-row ' + (cap ? 'amber' : owned ? '' : '') + '" data-act="open" data-modal="country" data-id="' + def.id + '">' +
          '<div class="row"><span style="font-size:18px;width:26px;text-align:center">' + def.icon + '</span>' +
            '<div class="grow"><div class="small bone">' + esc(def.name) + '</div>' +
            (owned
              ? '<div class="tiny amber-text">Под Пактом · ' + Math.round(game.countrySpherePercent(def.id)) + '% · ' + game.branchCount(def.id) + '/' + def.cities.length + ' филиалов · ВВП ' + def.gdpText + '</div>'
              : '<div class="tiny muted">ВВП ' + def.gdpText + ' · обращение ' + Fmt.n(cost) + ' · окупаемость ' + game.countryPaybackText(def) + '</div>') +
            '</div>' +
            (cap ? '<span class="badge">ЗАХВАЧЕНА</span>' : owned ? '<span class="badge">НАШЕ</span>' : '') +
          '</div>' +
        '</div>'
      );
    }).join('');
    return (
      sectionTitle('КАРТА МИРА', DATA.COUNTRIES.length + ' реальных стран. Цена и доход каждой земли зависят от реального номинального ВВП: Великобритания дороже Австралии, а Австралия дешевле России. На карте отмечены земли под началом и под Пактом.') +
      '<div class="pc-split wide-left">' +
        '<div class="pc-col">' +
          '<div class="world-map"><canvas id="world-map-canvas" width="640" height="360"></canvas></div>' +
          '<div class="panel amber">' +
            stat('Стран под началом', s.ownedCountries.length + ' из ' + DATA.COUNTRIES.length) +
            stat('Полностью под Пактом', captured + ' из ' + DATA.COUNTRIES.length, captured > 0 ? 'amber-text' : '') +
            stat('Сфер под контролем', game.controlledSphereCount + ' из ' + (DATA.COUNTRIES.length * DATA.SPHERES.length)) +
            stat('Доход стран', '+' + Fmt.rate(game.countryIncomePerSecond) + ' /с', 'amber-text') +
            stat('Общий доход секты', '+' + Fmt.rate(game.incomePerSecond) + ' /с', 'amber-text') +
            stat('USDT', Fmt.rate(s.usdt || 0), 'amber-text') +
          '</div>' +
        '</div>' +
        '<div class="pc-col">' +
          '<div class="panel">' +
            '<div class="small muted" style="text-align:center;margin-bottom:6px">ЗАХВАТ МИРА ПО СФЕРАМ</div>' +
            DATA.SPHERES.map((sp) => {
              const avg = avgRow(sp);
              return '<div class="row" style="margin-top:4px"><span style="width:78px" class="tiny">' + sp.name + '</span><div class="bar grow"><i style="width:' + Math.max(2, avg) + '%"></i></div><span class="tiny amber-text" style="width:34px;text-align:right">' + Math.round(avg) + '%</span></div>';
            }).join('') +
          '</div>' +
          '<div class="cards-grid compact">' +
            '<button class="nav-btn" data-act="open" data-modal="missions">' +
              '<span class="icon">✈</span><span class="grow"><span class="title">МИССИИ</span><span class="sub" style="display:block">В пути: ' + activeMissions + ' из ' + DATA.MISSIONS.maxActive + ' · скидок получено: ' + discounts + '</span></span>' + notifBadge('world.missions') + '<span class="chev">›</span>' +
            '</button>' +
            '<button class="nav-btn" data-act="open" data-modal="cathedrals">' +
              '<span class="icon">⛪</span><span class="grow"><span class="title">СОБОРЫ</span><span class="sub" style="display:block">Возведено соборов: ' + game.cathedralBuiltCount + ' из ' + DATA.CATHEDRALS.length + ' · открываются в обращённых странах</span></span>' + notifBadge('world.cathedrals') + '<span class="chev">›</span>' +
            '</button>' +
            (game.pilgrimageUnlocked ? '<button class="nav-btn" data-act="open" data-modal="pilgrimage"><span class="icon">🚶</span><span class="grow"><span class="title">ПАЛОМНИЧЕСТВО</span><span class="sub" style="display:block">Маршруты между соборами · идут сейчас: ' + game.activePilgrimageCount + '</span></span>' + notifBadge('world.pilgrimage') + '<span class="chev">›</span></button>' : '') +
            (s.finaleUnlocked ? '<button class="nav-btn" data-act="open" data-modal="finale"><span class="icon">👑</span><span class="grow"><span class="title">ЗЕМЛЯ ПОД ПАКТОМ</span><span class="sub" style="display:block">Финал открыт: все страны мира под знаменем секты.</span></span><span class="chev">›</span></button>' : '') +
          '</div>' +
        '</div>' +
      '</div>' +
      '<div class="row center"><span class="tiny muted">— СТРАНЫ —</span></div>' +
      '<div class="cards-grid compact">' + countryCards + '</div>'
    );
  }

  // ======================================================================
  //  Вкладка «Рейды»
  // ======================================================================
  function viewRaids() {
    const s = game.state;
    const targetCards = DATA.RAID_TARGETS.map((def) => {
      const st = game.raidState(def.id);
      const maxP = game.raidTargetMaxPower(def.id);
      const weakening = Math.round(game.raidWeakening(def.id) * 100);
      const stage = game.raidStage(def.id);
      const pct = maxP > 0 ? clamp(st.power / maxP * 100, 0, 100) : 0;
      const pal = def.palette || { primary: 'var(--amber)', secondary: 'var(--purple)' };
      const quote = def.quotes && def.quotes.length ? def.quotes[Math.abs(st.defeated) % def.quotes.length] : '';
      return (
        '<div class="card country-row raid-target-card" style="box-shadow: inset 0 0 0 1px ' + pal.primary + ', 0 4px 12px rgba(0,0,0,0.35)" data-act="open" data-modal="target" data-id="' + def.id + '">' +
          notifBadge('raids.ops.' + def.id, true) +
          '<div class="row">' +
            '<canvas class="target-glyph" data-target-glyph="' + def.id + '" width="42" height="42"></canvas>' +
            '<div class="grow">' +
              '<div class="small bone">' + esc(def.name) + '</div>' +
              '<div class="tiny muted">' + esc(def.flavor) + '</div>' +
              (def.leader ? '<div class="tiny" style="color:' + pal.primary + '">' + esc(def.leader) + '</div>' : '') +
            '</div>' +
            '<span class="chev muted">›</span>' +
          '</div>' +
          '<div class="bar red"><i style="width:' + Math.max(3, pct) + '%"></i></div>' +
          '<div class="row between"><span class="tiny amber-text">Сила: ' + Fmt.n(st.power) + (def.isMainRival ? '' : ' / ' + Fmt.n(maxP)) + '</span><span class="tiny muted">' + stage.short + ' · ' + weakening + '%</span></div>' +
          '<div class="row between"><span class="tiny muted">Архивы: ' + st.archives + ' · разгромов: ' + st.defeated + '</span>' + (def.character ? '<span class="tiny muted">' + esc(({ fanatics: 'Фанатики', traders: 'Торговцы', occultists: 'Оккультисты', aggressors: 'Агрессоры' })[def.character] || '') + '</span>' : '') + '</div>' +
          (quote ? '<div class="tiny muted" style="font-style:italic">«' + esc(quote) + '»</div>' : '') +
        '</div>'
      );
    }).join('');
    return (
      sectionTitle('РЕЙДЫ И БЕЗДНА', 'Ослабляй чужие секты операциями, раскрывай их слабости через досье, собирай трофеи и эссенцию бездны.') +
      '<div class="pc-split">' +
        '<div class="pc-col">' +
          '<div class="panel amber">' +
            stat('Сила рейдов', Fmt.n(game.raidPower), 'amber-text') +
            stat('Военные трофеи', String(s.raidTrophies)) +
            stat('Эссенция бездны', String(s.abyssEssence)) +
            stat('Побед / поражений', s.totalRaidsWon + ' / ' + s.totalRaidsLost) +
            stat('Разгромлено сект', String(s.totalRaidsDefeated)) +
          '</div>' +
        '</div>' +
        '<div class="pc-col">' +
          '<div class="row">' +
            '<button class="btn panel-btn small-btn flex-btn" data-act="open" data-modal="abyssTree">' + notifBadge('raids.abyss', true) + '🌳 ДРЕВО БЕЗДНЫ</button>' +
            '<button class="btn panel-btn small-btn flex-btn" data-act="open" data-modal="abyssTrials">' + notifBadge('raids.trials', true) + '🚪 ИСПЫТАНИЯ БЕЗДНЫ<span class="sub">этаж ' + (s.abyssTrialFloor + 1) + ' из ' + DATA.ABYSS_FLOORS.length + '</span></button>' +
          '</div>' +
        '</div>' +
      '</div>' +
      '<div class="row center"><span class="tiny muted">— СЕКТЫ-ЦЕЛИ —</span></div>' +
      '<div class="cards-grid compact">' + targetCards + '</div>'
    );
  }

  // ======================================================================
  //  Вкладка «Ещё»
  // ======================================================================
  function moreNav(modal, icon, title, sub) {
    const key = MODAL_BADGE_KEYS[modal];
    return (
      '<button class="nav-btn" data-act="open" data-modal="' + modal + '">' +
        '<span class="icon">' + icon + '</span>' +
        '<span class="grow"><span class="title">' + title + '</span><span class="sub" style="display:block">' + sub + '</span></span>' +
        (key ? notifBadge(key) : '') +
        '<span class="chev">›</span>' +
      '</button>'
    );
  }

  function viewMore() {
    const s = game.state;
    const earned = game.sealsForRebirth();
    return (
      sectionTitle('ЕЩЁ', 'Персонажи, статистика, инквизиция, летопись и настройки секты.') +
      '<div class="panel ' + (earned > 0 ? 'amber' : '') + '">' +
        stat('Печатей Пакта', String(s.seals), 'amber-text') +
        stat('Перерождений', String(s.rebirths)) +
        stat('Влияния за забег', Fmt.n(s.runInfluence)) +
        stat('Перерождение принесёт', earned > 0 ? '+' + earned + ' печатей' : 'пока 0 печатей') +
        '<div style="margin-top:8px"><button class="btn small-btn" data-act="open" data-modal="prestige">🔄 ПРЕСТИЖ И ПЕЧАТИ</button></div>' +
      '</div>' +
      '<div class="cards-grid">' +
      moreNav('stats', '📊', 'СТАТИСТИКА', 'Все показатели секты за всё время') +
      moreNav('characters', '🎭', 'ПЕРСОНАЖИ', 'Скины лидеров, людей секты и соперников Дурака') +
      moreNav('fool', '🃏', 'ДУРАК', 'Карточная игра · побед: ' + game.state.foolProfile.wins + ' · серия: ' + game.state.foolProfile.streak) +
      moreNav('sect', '⛧', 'СЕКТА', 'Профиль секты и люди, вступившие в неё') +
      moreNav('achievements', '🏆', 'ДОСТИЖЕНИЯ', 'Взято: ' + s.claimedAchievements.length + ' из ' + DATA.ACHIEVEMENTS.length) +
      moreNav('chronicle', '📜', 'ЛЕТОПИСЬ', 'Последние события мира и секты') +
      moreNav('market', '⚖', 'ЧЁРНЫЙ РЫНОК', 'Ежедневные лоты за USDT и влияние') +
      moreNav('alchemy', '⚗', 'АЛХИМИЧЕСКАЯ ЛАБОРАТОРИЯ', 'Слотов открыто: ' + game.alchemySlotCount() + ' из ' + DATA.ALCHEMY_RULES.slots + ' · варка идёт: ' + (s.alchemyBrews || []).length) +
      moreNav('inquisition', '🔎', 'ДЕЛА ИНКВИЗИЦИИ', 'Ересь в обращённых странах · дел: ' + s.heresyCases.length) +
      moreNav('settings', '⚙', 'НАСТРОЙКИ', 'Темы, звук, разрешение и полноэкранный режим') +
      '</div>'
    );
  }

  // ======================================================================
  //  Вкладка «Секта» — как на iOS: профиль общины и люди
  // ======================================================================
  function viewSect() {
    const s = game.state;
    const people = s.sectPeople || [];
    const p = themeDef().palette;
    const assignments = s.sectAssignments || [];
    const busyIds = new Set(assignments.map((a) => a.personId));
    const freePeople = people.filter((person) => !busyIds.has(person.id));
    const nowMs = Date.now();
    const assignmentRows = assignments.length
      ? assignments.map((a) => {
          const def = DATA.SECT_ASSIGNMENT_BY_ID[a.kind] || { title: 'Поручение', icon: '📜' };
          const left = Math.max(0, (a.endsAt - nowMs) / 1000);
          return (
            '<div class="row" style="gap:6px;margin-top:5px">' +
              '<span>' + def.icon + '</span>' +
              '<div class="grow"><div class="tiny bone">' + esc(a.personName) + ' · ' + esc(def.title) + '</div>' +
              '<div class="tiny amber-text">Вернётся через ' + Fmt.clock(left) + '</div></div>' +
            '</div>'
          );
        }).join('')
      : '<div class="tiny muted" style="margin-top:4px">Пока никто не занят поручениями.</div>';
    const canAssignMore = assignments.length < DATA.SECT_ASSIGNMENT_MAX_ACTIVE && freePeople.length > 0;
    const freeRows = canAssignMore
      ? freePeople.map((person) => (
          '<div class="row" style="gap:6px;margin-top:5px">' +
            '<span>👤</span>' +
            '<div class="grow"><div class="tiny bone">' + esc(person.name) + '</div>' +
            '<div class="tiny muted">' + esc(game.personStageName(person.stage || 0)) + ' · навык ' + (person.skillLevel || 0) + '/5 · преданность ' + Math.round(game.personFaith(person)) + '%</div></div>' +
            '<button class="btn small-btn" data-act="open" data-modal="assign" data-id="' + esc(person.id) + '">ОТПРАВИТЬ</button>' +
          '</div>'
        )).join('')
      : '';
    const assignPanel =
      '<div class="panel" style="margin-bottom:8px">' +
        '<div class="row"><span style="font-size:18px">📜</span>' +
          '<div class="grow"><div class="small amber-text">ПОРУЧЕНИЯ ' + assignments.length + '/' + DATA.SECT_ASSIGNMENT_MAX_ACTIVE + '</div>' +
          '<div class="tiny muted">Длятся 1–8 часов. Пока человек в поручении, его дар не действует; награда зависит от ступени и навыка и приходит уведомлением с кнопкой «ЗАБРАТЬ».</div></div>' +
        '</div>' +
        assignmentRows +
        (canAssignMore ? '<div class="tiny amber-text" style="margin-top:8px">Свободные люди:</div>' + freeRows : '') +
        (assignments.length >= DATA.SECT_ASSIGNMENT_MAX_ACTIVE ? '<div class="tiny muted" style="margin-top:6px">Все три поручения заняты.</div>' : '') +
      '</div>';
    const cards = people.length
      ? people.map((person) => {
          const skin = game.sectSkin(person);
          const kind = window.DPCharacters ? window.DPCharacters.sectKind(person.name || person.id) : 'cultist';
          const stageName = game.personStageName(person.stage || 0);
          const stageCost = game.personStageCost(person);
          const skillCost = game.personSkillCost(person);
          const canStage = (person.stage || 0) < 9 && s.influence >= stageCost;
          const canSkill = (person.skillLevel || 0) < 5 && s.influence >= skillCost;
          const away = busyIds.has(person.id);
          return (
            '<div class="card">' +
              '<div class="row">' +
                '<canvas class="sect-portrait" data-person-kind="' + kind + '" data-hue="' + (skin.hue || 0) + '" data-overlay="' + (skin.overlay || 0) + '" width="52" height="62" aria-hidden="true"></canvas>' +
                '<div class="grow">' +
                  '<div class="small bone">' + esc(person.name) + '</div>' +
                  '<div class="tiny amber-text">' + esc(stageName) + ' · навык ' + (person.skillLevel || 0) + '/5 · скин: ' + esc(skin.name) + ' · преданность ' + Math.round(game.personFaith(person)) + '%</div>' +
                  (away ? '<div class="tiny muted">В поручении — дар не действует</div>' : '') +
                  '<div class="row" style="gap:4px;margin-top:4px">' +
                    '<button class="btn small-btn" data-act="person-stage" data-id="' + esc(person.id) + '"' + (canStage ? '' : ' disabled') + '>СТУПЕНЬ<span class="sub">' + Fmt.n(stageCost) + ' вл.</span></button>' +
                    '<button class="btn small-btn" data-act="person-skill" data-id="' + esc(person.id) + '"' + (canSkill ? '' : ' disabled') + '>НАВЫК<span class="sub">' + Fmt.n(skillCost) + ' вл.</span></button>' +
                  '</div>' +
                '</div>' +
                '<span class="badge">' + (away ? 'В ПОРУЧЕНИИ' : 'ВЕРЕН') + '</span>' +
              '</div>' +
            '</div>'
          );
        }).join('')
      : '<div class="panel small muted full-span">В секте пока нет людей. Они приходят по мере роста паствы.</div>';
    const leader = game.leaderDef(s.selectedLeaderId);
    const leaderSkin = game.leaderSkin(s.selectedLeaderId, s.selectedLeaderSkinId);
    return (
      sectionTitle('СЕКТА', 'Штаб общины: вера, люди и порядок. В секте не больше десяти избранных, и уходят они редко.') +
      '<div class="panel amber">' +
        '<div class="row">' +
          '<canvas class="sect-portrait" data-person-kind="' + (leader.kind || 'cultist') + '" data-hue="' + (leaderSkin.hue || 0) + '" data-overlay="' + (leaderSkin.overlay || 0) + '" width="52" height="62" aria-hidden="true"></canvas>' +
          '<div class="grow">' +
            '<div class="small bone">СЕКТА «ТЁМНЫЙ ПАКТ»' + notifBadge('sect.people') + '</div>' +
            '<div class="tiny muted">Покровитель: ' + esc(leader.name) + ' · ' + esc(leaderSkin.name) + '</div>' +
            '<div class="tiny muted">Основана ' + Fmt.duration(s.playSeconds) + ' назад · вера и порядок под Пактом</div>' +
          '</div>' +
        '</div>' +
        '<div class="grid3" style="margin-top:10px">' +
          '<div class="panel" style="padding:8px">' + stat('ЛЮДИ', people.length + ' из ' + game.sectPeopleLimit(), 'amber-text') + '</div>' +
          '<div class="panel" style="padding:8px">' + stat('ОБРАЩЕНО СТРАН', s.ownedCountries.length + ' из ' + DATA.COUNTRIES.length) + '</div>' +
          '<div class="panel" style="padding:8px">' + stat('USDT', Fmt.rate(s.usdt || 0), 'amber-text') + '</div>' +
        '</div>' +
      '</div>' +
      assignPanel +
      '<div class="cards-grid compact">' + cards + '</div>'
    );
  }

  function modalAssign(personId) {
    const person = (game.state.sectPeople || []).find((p) => p.id === personId);
    if (!person) return needModal();
    const existing = game.assignmentFor(personId);
    if (existing) {
      const def = DATA.SECT_ASSIGNMENT_BY_ID[existing.kind] || { title: 'Поручение', icon: '📜' };
      const left = Math.max(0, (existing.endsAt - Date.now()) / 1000);
      return (
        modalHead('ПОРУЧЕНИЕ · ' + esc(person.name.toUpperCase())) +
        '<div class="panel amber">' +
          '<div class="row"><span style="font-size:18px">' + def.icon + '</span><div class="grow"><div class="small bone">' + esc(def.title) + '</div><div class="tiny amber-text">Вернётся через ' + Fmt.clock(left) + '</div></div></div>' +
          '<div class="tiny muted">Пока человек в поручении, его дар не действует.</div>' +
        '</div>' +
        modalClose()
      );
    }
    if (game.state.sectAssignments.length >= DATA.SECT_ASSIGNMENT_MAX_ACTIVE) {
      return (
        modalHead('ПОРУЧЕНИЕ · ' + esc(person.name.toUpperCase())) +
        '<div class="panel"><div class="small muted">Все три поручения уже заняты — дождись возвращения людей.</div></div>' +
        modalClose()
      );
    }
    const rows = DATA.SECT_ASSIGNMENTS.map((def) => (
      '<div class="panel" style="margin-top:8px">' +
        '<div class="row"><span style="font-size:18px">' + def.icon + '</span><div class="grow">' +
          '<div class="small bone">' + esc(def.title) + '</div>' +
          '<div class="tiny muted">' + esc(def.desc) + '</div>' +
          '<div class="tiny amber-text">' + esc(def.rewardText) + '</div>' +
        '</div></div>' +
        '<div class="row" style="gap:4px;margin-top:6px">' +
          DATA.SECT_ASSIGNMENT_DURATIONS.map((h) => (
            '<button class="btn small-btn" data-act="assign-start" data-person="' + esc(personId) + '" data-kind="' + def.id + '" data-hours="' + h + '">' + h + ' ч</button>'
          )).join('') +
        '</div>' +
      '</div>'
    )).join('');
    return (
      modalHead('ПОРУЧЕНИЕ · ' + esc(person.name.toUpperCase())) +
      '<div class="panel amber">' +
        '<div class="row"><span>👤</span><div class="grow"><div class="small bone">' + esc(person.name) + '</div>' +
        '<div class="tiny muted">' + esc(game.personStageName(person.stage || 0)) + ' · навык ' + (person.skillLevel || 0) + '/5 · преданность ' + Math.round(game.personFaith(person)) + '%</div></div></div>' +
        '<div class="tiny muted" style="margin-top:5px">Чем выше ступень и навык, тем больше награда. Пока человек в поручении, его дар не действует; награда придёт уведомлением с кнопкой «ЗАБРАТЬ».</div>' +
      '</div>' +
      rows +
      modalClose()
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
        stat('USDT', Fmt.rate(s.usdt || 0), 'amber-text') +
        stat('Новые знамения через', Fmt.clock(game.secondsUntilNextDay())) +
      '</div>' +
      cards +
      modalClose()
    );
  }

  function modalSacrifice() {
    const s = game.state;
    const offeredToday = s.sacrificeOfferedToday;
    const power = game.sacrificeGiftPowerPercent;
    const pctWidth = Math.min(100, Math.max(0, power));
    const remain = game.secondsUntilNextSacrifice();
    const boostRows = DATA.SACRIFICE_BOOSTS.filter((b) => game.sacrificeBoostActive(b.id))
      .map((b) => {
        const rem = game.sacrificeBoostRemaining(b.id);
        return '<div class="tiny bone">' + b.icon + ' ' + esc(b.name) + ': ' + esc(b.desc.replace(' на 15 минут', '')) + ' · ещё ' + Fmt.clock(rem) + '</div>';
      }).join('');
    const permRows = DATA.SACRIFICE_PERMANENTS.filter((p) => game.sacrificePermanentBonus(p.id) > 0)
      .map((p) => '<div class="tiny amber-text">' + p.icon + ' ' + esc(p.name) + ': +' + Math.round(game.sacrificePermanentBonus(p.id) * 100) + '%</div>').join('');
    const cards = DATA.SACRIFICES.map((def) => {
      const offered = offeredToday === def.id;
      const locked = !!offeredToday && !offered;
      const affordable = game.canAffordSacrifice(def);
      const boost = DATA.SACRIFICE_BOOST_BY_ID[def.boostId];
      const perm = DATA.SACRIFICE_PERMANENT_BY_ID[def.permanentId];
      let body = '';
      if (offered) {
        if (s.sacrificeGiftToday === 'permanent') {
          const total = Math.round(game.sacrificePermanentBonus(def.permanentId) * 100);
          body =
            '<div class="tiny amber-text">' + perm.icon + ' ' + esc(perm.name) + ' · +' + Math.round(DATA.SACRIFICE_RULES.permanentBonus * 100) + '%</div>' +
            '<div class="tiny muted">Вечный дар · всего +' + total + '%</div>';
        } else {
          const rem = game.sacrificeBoostRemaining(def.boostId);
          body =
            '<div class="tiny ' + (rem > 0 ? 'bone' : 'muted') + '">' + boost.icon + ' ' + esc(boost.name) + ' · ' + esc(boost.desc) + '</div>' +
            '<div class="tiny amber-text">' + (rem > 0 ? 'Осталось: ' + Fmt.clock(rem) : 'Временный дар отгорел') + '</div>';
        }
      } else {
        const selected = (ui.sacrificeGifts && ui.sacrificeGifts[def.id]) === 'permanent' ? 'permanent' : 'temporary';
        const option = (kind, title, name, desc, icon) => {
          const active = selected === kind;
          return '<button class="btn small-btn flex-btn ' + (active ? '' : 'panel-btn') + '" data-act="sacrifice-gift" data-id="' + def.id + '" data-gift="' + kind + '"' + (locked ? ' disabled' : '') + '>' +
            '<span class="sub" style="opacity:1">' + title + '</span>' + icon + ' ' + esc(name) + '<span class="sub">' + esc(desc) + '</span></button>';
        };
        body =
          '<div class="row">' +
            option('temporary', 'ВРЕМЕННЫЙ ДАР', boost.name, boost.desc, boost.icon) +
            option('permanent', 'ВЕЧНЫЙ ДАР', perm.name, perm.desc, perm.icon) +
          '</div>' +
          '<button class="btn small-btn" data-act="offer-sacrifice" data-id="' + def.id + '"' + (locked || !affordable ? ' disabled' : '') + '>' +
            (locked ? 'ЖДЁТ ОБНОВЛЕНИЯ' : 'ПРИНЕСТИ') +
          '</button>';
      }
      return (
        '<div class="card ' + (offered ? 'amber' : '') + '"' + (offered ? ' style="box-shadow:inset 0 0 0 2px var(--amber-hi), 0 0 12px rgba(250,173,46,0.15)"' : '') + '>' +
          '<div class="row"><span style="font-size:18px">' + def.icon + '</span><div class="grow"><div class="small bone">' + esc(def.name) + (offered ? ' <span class="badge">ПРИНЕСЕНО</span>' : '') + '</div><div class="tiny muted">' + esc(def.desc) + '</div></div></div>' +
          '<div class="tiny ' + (offered || affordable ? 'amber-text' : 'red-text') + '">Цена: ' + esc(game.sacrificePriceText(def)) + '</div>' +
          body +
        '</div>'
      );
    }).join('');
    return (
      modalHead('ЖЕРТВЕННИК') +
      '<div class="tiny muted">Раз в сутки алтарь принимает одно из трёх подношений. Выбери временный дар или вечный бонус.</div>' +
      '<div class="panel amber">' +
        '<div class="row between"><span class="small amber-text">До обновления: ' + Fmt.duration(remain) + '</span><span class="tiny bone">СИЛА ДАРОВ: ' + power + '%</span></div>' +
        '<div class="bar" style="margin-top:6px"><i style="width:' + pctWidth + '%"></i></div>' +
        (permRows || boostRows ? '<div style="margin-top:6px">' + permRows + boostRows + '</div>' : '') +
        (offeredToday ? '<div class="tiny muted" style="margin-top:6px">Сегодняшний дар принесён. Следующее подношение — после обновления.</div>' : '') +
      '</div>' +
      '<div class="panel" style="padding:8px"><canvas id="sacrifice-altar-canvas" width="320" height="170" style="width:100%;max-width:360px;display:block;margin:0 auto"></canvas></div>' +
      cards +
      modalClose()
    );
  }

  function modalReliquary() {
    const s = game.state;
    const found = Object.keys(s.shrineInventory || {}).length;
    const bonusRows = [['income', 'Доход'], ['raid', 'Сила проповеди'], ['inquisition', 'Шанс инквизиции'], ['events', 'Награды событий']]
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
        actions += '<button class="btn ' + (can ? '' : 'panel-btn') + ' small-btn" style="padding:4px;font-size:8px" data-act="upgrade-shrine" data-id="' + def.id + '"' + (can ? '' : ' disabled') + '>УСИЛИТЬ<span class="sub">' + Fmt.n(upgradeCost) + ' вл.</span></button>';
      } else if (owned) {
        actions += '<div class="tiny amber-text">МАКС. УРОВЕНЬ</div>';
      }
      if (game.canDismantleShrine(def.id)) {
        actions += '<button class="btn panel-btn small-btn" style="padding:4px;font-size:8px" data-act="dismantle-shrine" data-id="' + def.id + '">РАЗОБРАТЬ<span class="sub">+' + Fmt.n((def.dismantle || 2) * (DATA.SHRINE_DISMANTLE_INFLUENCE_PER_POINT || 12000)) + ' вл.</span></button>';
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
        '<div class="row"><span style="font-size:20px">📦</span><div class="grow"><div class="small amber-text">Влияние: ' + Fmt.n(s.influence) + '</div><div class="tiny muted">Святынь найдено: ' + found + ' из ' + DATA.SHRINES.length + ' · слотов занято: ' + game.state.reliquarySlots.filter((x) => x).length + ' из 4</div></div></div>' +
        bonusRows +
      '</div>' +
      '<div class="small muted">СЛОТЫ РЕЛИКВАРИЯ</div>' +
      '<div class="grid2">' + slots + '</div>' +
      '<div class="tiny muted">Нажми на занятый слот, чтобы вынуть святыню. Святыни выпадают из дел инквизиции, знамений, чёрного рынка и наград.</div>' +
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

  function orderBonusLine(def, level) {
    return '+' + Fmt.rate(def.bonusPerLevel * level * 100) + '% ' + def.bonusText;
  }

  function modalOrders() {
    const cards = DATA.ORDERS.map((def) => {
      const level = game.orderLevel(def.id);
      const maxed = game.isOrderMaxed(def);
      const cost = game.orderCost(def);
      const affordable = game.canBuyOrder(def);
      const segments = '<div class="seg-row order-stages">' +
        Array.from({ length: def.maxLevel }, (_, i) =>
          '<span class="order-seg ' + (i < level ? 'filled' : '') + (maxed ? ' maxed' : '') + '"></span>'
        ).join('') +
      '</div>';
      return (
        '<div class="card order-card ' + (maxed ? 'amber' : '') + '">' +
          '<div class="row">' +
            '<canvas class="order-glyph" data-order="' + def.id + '" width="64" height="64"></canvas>' +
            '<div class="grow">' +
              '<div class="row"><span class="small bone grow">' + esc(def.name) + '</span><span class="badge">ур. ' + level + '/' + def.maxLevel + '</span></div>' +
              '<div class="tiny muted">' + esc(def.desc) + '</div>' +
              '<div class="tiny muted">Численность: ' + game.orderMembers(def.id) + ' служителей</div>' +
            '</div>' +
          '</div>' +
          segments +
          '<div class="panel" style="padding:8px">' +
            '<div class="row between"><span class="tiny muted">Сейчас</span><span class="tiny ' + (level > 0 ? 'amber-text' : 'muted') + '">' + esc(orderBonusLine(def, level)) + '</span></div>' +
            '<div class="row between"><span class="tiny muted">Следующий уровень</span><span class="tiny ' + (maxed ? 'amber-text' : 'bone') + '">' + esc(maxed ? 'предел' : orderBonusLine(def, level + 1)) + '</span></div>' +
          '</div>' +
          (maxed
            ? '<div class="badge">ОРДЕН ДОСТИГ ПРЕДЕЛА</div>'
            : '<button class="btn small-btn' + (affordable ? '' : ' panel-btn') + '" data-act="buy-order" data-id="' + def.id + '"' + (affordable ? '' : ' disabled') + '>УКРЕПИТЬ<span class="sub">' + Fmt.n(cost) + ' влияния</span></button>') +
        '</div>'
      );
    }).join('');
    return (
      modalHead('ОРДЕНА') +
      '<div class="panel amber">' +
        '<div class="row"><span style="font-size:24px">🛡</span><div class="grow">' +
          '<div class="small amber-text">Суммарная численность орденов: ' + game.totalOrderMembers + '</div>' +
          '<div class="tiny muted">' + DATA.ORDERS.map((o) => o.name + ' ' + game.orderLevel(o.id) + '/' + o.maxLevel).join(' · ') + '</div>' +
          '<div class="tiny muted">Ордена растут за влияние и распускаются при перерождении.</div>' +
        '</div></div>' +
      '</div>' +
      '<div class="cards-grid compact">' + cards + '</div>' +
      modalClose()
    );
  }

  function modalLegates() {
    const owned = DATA.COUNTRIES.filter((c) => game.countryOwned(c.id));
    const cost = game.legateCost();
    const affordable = game.canHireLegate && game.state.influence >= cost;
    const hirePanel =
      '<div class="panel">' +
        (game.canHireLegate
          ? '<button class="btn small-btn' + (affordable ? '' : ' panel-btn') + '" data-act="hire-legate"' + (affordable ? '' : ' disabled') + '>НАНЯТЬ ЛЕГАТА<span class="sub">' + Fmt.n(cost) + ' влияния</span></button>' +
            '<div class="tiny muted" style="margin-top:6px;text-align:center">Цена — 2 минуты среднего дохода обращённых стран и растёт ×4 с каждым новым легатом. Перерождение распускает наместников.</div>'
          : '<div class="small amber-text" style="text-align:center">Все ' + DATA.LEGATES.maxLegates + ' легатов наняты</div>' +
            '<div class="tiny muted" style="margin-top:4px;text-align:center">Отзывай наместника из одной страны, чтобы назначить его в другую.</div>') +
      '</div>';
    const rows = owned.map((def) => {
      const has = game.hasLegate(def.id);
      const captured = game.isCountryCaptured(def.id);
      const percent = game.countrySpherePercent(def.id);
      const canAssign = game.legatesFree > 0;
      const miniBars = DATA.SPHERES.map((sp) => {
        const seg = game.sphereSegmentsOf(def.id, sp.id);
        const frac = Math.round(seg / DATA.SPHERE_SEGMENTS * 100);
        return '<span class="legate-sphere" title="' + esc(sp.name) + '" style="background:linear-gradient(90deg, var(--amber-hi) ' + frac + '%, rgba(87,36,122,0.45) ' + frac + '%)"></span>';
      }).join('');
      let status = '';
      if (has) {
        const next = game.legateNextOperation(def.id);
        if (next) {
          status =
            '<div class="row between legate-status">' +
              '<span class="tiny amber-text">⏱ До операции: ' + Fmt.clock(game.legateRemaining(def.id)) + '</span>' +
              '<span class="tiny amber-text">' + esc(next.sphere.name) + ' · ' + Fmt.n(next.cost) + '</span>' +
            '</div>';
        } else {
          status = '<div class="legate-status"><span class="tiny amber-text">Все доступные сферы обработаны — легат ждёт</span></div>';
        }
      }
      return (
        '<div class="card legate-row ' + (has ? 'amber' : '') + '">' +
          '<div class="row">' +
            '<span class="hydrated-icon">' + def.icon + '</span>' +
            '<div class="grow">' +
              '<div class="row"><span class="small bone grow">' + esc(def.name) + '</span>' +
                (captured ? '<span class="badge">ПОД ПАКТОМ</span>' : '') +
                (has ? '<span class="badge">ЛЕГАТ</span>' : '') +
              '</div>' +
              '<div class="tiny muted">Захват сфер: ' + Math.round(percent) + '%</div>' +
              '<div class="bar"><i style="width:' + Math.max(2, Math.round(percent)) + '%"></i></div>' +
              '<div class="legate-spheres">' + miniBars + '</div>' +
            '</div>' +
            '<button class="btn small-btn ' + (has ? 'panel-btn' : '') + '" data-act="' + (has ? 'recall-legate' : 'assign-legate') + '" data-country="' + def.id + '"' + (has || canAssign ? '' : ' disabled') + '>' + (has ? 'ОТОЗВАТЬ' : 'НАЗНАЧИТЬ') + '</button>' +
          '</div>' +
          status +
        '</div>'
      );
    }).join('');
    return (
      modalHead('ЛЕГАТЫ ПАКТА') +
      '<div class="panel amber">' +
        '<div class="row"><span style="font-size:24px">🛡</span><div class="grow">' +
          '<div class="small amber-text">Свободных легатов: ' + game.legatesFree + '</div>' +
          '<div class="tiny muted">Нанято ' + game.state.legatesHired + ' из ' + DATA.LEGATES.maxLegates + ' · на службе ' + game.legatesAssigned + '</div>' +
          '<div class="tiny muted" style="margin-top:4px">Наместник раз в ' + DATA.LEGATES.interval + ' секунд сам проводит операцию в самой отстающей доступной сфере своей страны — оплачивая её из казны секты.</div>' +
        '</div></div>' +
      '</div>' +
      hirePanel +
      (owned.length === 0
        ? '<div class="panel small muted" style="text-align:center">Пока нет обращённых стран. Обрати первую страну на карте мира — и назначь в неё легата.</div>'
        : '<div class="cards-grid compact">' + rows + '</div>') +
      modalClose()
    );
  }

  function cathedralEffectText(def) {
    const pct = Fmt.rate(def.bonusPerStage * 100);
    if (def.effect === 'income') return '+' + pct + '% ко всему доходу за стадию';
    if (def.effect === 'raidPower') return '+' + pct + '% к силе проповеди за стадию';
    return '+' + pct + '% к эффективности операций в странах за стадию';
  }

  function cathedralEffectLine(def, stage) {
    const value = Fmt.rate(def.bonusPerStage * stage * 100);
    if (def.effect === 'income') return '+' + value + '% ко всему доходу';
    if (def.effect === 'raidPower') return '+' + value + '% к силе проповеди';
    return '+' + value + '% к эффективности операций';
  }

  function modalCathedrals() {
    const cards = DATA.CATHEDRALS.map((def) => {
      const country = DATA.COUNTRY_BY_ID[def.countryID];
      const stage = game.cathedralStage(def.countryID);
      const built = game.isCathedralBuilt(def.countryID);
      const unlocked = game.cathedralUnlocked(def.countryID);
      const cost = game.cathedralCost(def);
      const affordable = game.canBuildCathedral(def);
      const stagesBar = '<div class="seg-row cathedral-stages">' +
        Array.from({ length: def.stages }, (_, i) =>
          '<span class="cathedral-seg ' + (i < stage ? 'filled' : '') + (built ? ' built' : '') + '"></span>'
        ).join('') +
      '</div>';
      let footer = '';
      if (!unlocked) {
        footer = '<div class="tiny muted">🔒 Откроется после полного обращения страны ' + esc(country ? country.name : '') + '</div>';
      } else if (built) {
        footer = '<div class="badge">ВОЗВЕДЁН</div><div class="tiny muted">Постоянный бонус: ' + esc(cathedralEffectLine(def, def.stages)) + '</div>';
      } else {
        footer =
          '<div class="tiny ' + (affordable ? 'amber-text' : 'red-text') + '">Цена стадии: ' + Fmt.n(cost) + ' влияния</div>' +
          '<button class="btn small-btn' + (affordable ? '' : ' panel-btn') + '" data-act="build-cathedral" data-country="' + def.countryID + '"' + (affordable ? '' : ' disabled') + '>ВОЗВЕСТИ<span class="sub">стадия ' + (stage + 1) + ' из ' + def.stages + '</span></button>';
      }
      return (
        '<div class="card cathedral-card ' + (built ? 'amber' : '') + (unlocked ? '' : ' locked') + '">' +
          '<div class="row">' +
            '<canvas class="cathedral-glyph" data-cathedral="' + def.countryID + '" width="66" height="66"></canvas>' +
            '<div class="grow">' +
              '<div class="row"><span class="small bone grow">' + esc(def.name) + '</span>' + (built ? '<span class="badge">ВОЗВЕДЁН</span>' : '') + '</div>' +
              '<div class="tiny muted">' + esc(country ? country.name : '') + ' · стадия ' + stage + '/' + def.stages + '</div>' +
              '<div class="tiny' + (stage > 0 ? ' amber-text' : ' muted') + '">Сейчас: ' + esc(cathedralEffectLine(def, stage)) + '</div>' +
            '</div>' +
          '</div>' +
          '<div class="tiny amber-text">' + esc(cathedralEffectText(def)) + '</div>' +
          stagesBar +
          footer +
        '</div>'
      );
    }).join('');
    return (
      modalHead('СОБОРЫ') +
      '<div class="panel amber">' +
        '<div class="row"><span style="font-size:24px">⛪</span><div class="grow"><div class="small amber-text">Возведено соборов: ' + game.cathedralBuiltCount + ' из ' + DATA.CATHEDRALS.length + '</div><div class="tiny muted">Соборы открываются после полного обращения страны во всех сферах. Каждая стадия даёт постоянный глобальный множитель.</div></div></div>' +
        '<div class="divider"></div>' +
        stat('Бонус к доходу', '+' + Fmt.rate((game.cathedralIncomeMultiplier - 1) * 100) + '%') +
        stat('Бонус к силе проповеди', '+' + Fmt.rate((game.cathedralRaidMultiplier - 1) * 100) + '%') +
        stat('Бонус к эффективности сфер', '+' + Fmt.rate(game.cathedralSphereEfficiencyAdd * 100) + '%') +
      '</div>' +
      '<div class="cards-grid">' + cards + '</div>' +
      modalClose()
    );
  }

  function modalPilgrimage() {
    const built = game.builtCathedralCountries();
    const routes = game.pilgrimageRoutes();
    const activeCount = game.activePilgrimageCount;
    const maxActive = DATA.PILGRIMAGE.maxActive;
    const schemeHeight = Math.max(1, Math.ceil(built.length / 4)) * 76 + 24;
    const routeCards = routes.map((route) => {
      const fromDef = DATA.CATHEDRAL_BY_ID[route.fromCountryID];
      const toDef = DATA.CATHEDRAL_BY_ID[route.toCountryID];
      const fromName = fromDef ? fromDef.name : 'Собор';
      const toName = toDef ? toDef.name : 'Собор';
      const progress = game.pilgrimageProgress(route.id);
      const affordable = game.canStartPilgrimage(route);
      const atLimit = activeCount >= maxActive;
      let status;
      if (progress) {
        const now = Date.now();
        const remain = Math.max(0, (progress.endsAt - now) / 1000);
        const total = Math.max(1, (progress.endsAt - progress.startedAt) / 1000);
        const ratio = clamp(1 - remain / total, 0, 1);
        status =
          '<div class="bar"><i style="width:' + Math.max(2, Math.round(ratio * 100)) + '%"></i></div>' +
          '<div class="row between"><span class="tiny amber-text">Паломники в пути</span><span class="tiny amber-text">Осталось: ' + Fmt.clock(remain) + '</span></div>';
      } else {
        status =
          '<div class="tiny ' + (affordable ? 'amber-text' : 'red-text') + '">Цена: ' + Fmt.n(route.cost) + ' влияния</div>' +
          (atLimit
            ? '<div class="tiny muted">Все ' + maxActive + ' групп паломников уже в пути</div>'
            : '<button class="btn small-btn" data-act="start-pilgrimage" data-route="' + esc(route.id) + '"' + (affordable ? '' : ' disabled') + '>ОТПРАВИТЬ ПАЛОМНИКОВ<span class="sub">' + Fmt.n(route.cost) + ' влияния</span></button>');
      }
      return (
        '<div class="card ' + (progress ? 'amber' : '') + '">' +
          '<div class="row"><span style="font-size:16px">🚶</span><div class="small bone grow">' + esc(fromName) + ' → ' + esc(toName) + '</div></div>' +
          '<div class="tiny muted">В пути: ' + Fmt.clock(route.duration) + '</div>' +
          '<div class="tiny amber-text">Награда: +' + Fmt.n(route.influenceReward) + ' влияния · +' + Fmt.rate(route.usdtReward || 0) + ' USDT</div>' +
          status +
        '</div>'
      );
    }).join('');
    return (
      modalHead('ПАЛОМНИЧЕСТВО') +
      '<div class="panel amber" style="text-align:center">' +
        '<div class="small muted">Возведённые соборы притягивают паломников. Одновременно в пути до ' + maxActive + ' групп; маршруты требуют влияния, идут минуты и приносят USDT и приток влияния.</div>' +
        '<canvas id="pilgrimage-canvas" class="pilgrimage-canvas" width="640" height="' + schemeHeight + '"></canvas>' +
        '<div class="tiny muted">Схема паломнических путей между возведёнными соборами</div>' +
      '</div>' +
      (routes.length === 0
        ? '<div class="panel small muted" style="text-align:center">Для паломничества нужно два возведённых собора.</div>'
        : '<div class="tiny ' + (activeCount >= maxActive ? 'amber-text' : 'muted') + '">Паломников в пути: ' + activeCount + ' из ' + maxActive + '</div>' +
          '<div class="cards-grid compact">' + routeCards + '</div>') +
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
          stat('ВВП (номинал)', def.gdpText) +
          stat('Сложность', '×' + diff) +
          stat('Базовый доход страны', '+' + Fmt.rate(def.income) + ' /с') +
          stat('Особая сфера', esc(DATA.SPHERE_BY_ID[def.specialty] ? DATA.SPHERE_BY_ID[def.specialty].name : '—')) +
          stat('Цена обращения', Fmt.n(cost), can ? 'amber-text' : 'red-text') +
          stat('Окупаемость', game.countryPaybackText(def)) +
          (game.missionCompleted(def.id) ? '<div class="tiny amber-text">Действует скидка миссии: −15%</div>' : '') +
          '<button class="btn" data-act="buy-country" data-id="' + def.id + '"' + (can ? '' : ' disabled') + '>ОБРАТИТЬ СТРАНУ<span class="sub">' + Fmt.n(cost) + ' влияния</span></button>' +
        '</div>';
      return modalHead('СТРАНА · ' + esc(def.name.toUpperCase())) + body + modalClose();
    }
    body +=
      '<div class="panel amber">' +
        '<div class="row"><span style="font-size:24px">' + def.icon + '</span><div class="grow"><div class="small bone">' + esc(def.name) + '</div><div class="tiny muted">' + esc(def.desc) + '</div></div></div>' +
        stat('ВВП (номинал)', def.gdpText) +
        stat('Доход страны', '+' + Fmt.rate(game.countryIncome(def)) + ' /с', 'amber-text') +
        stat('Захват сферами', Math.round(game.countrySpherePercent(def.id)) + '%', cap ? 'amber-text' : '') +
        stat('Особая сфера', esc(DATA.SPHERE_BY_ID[def.specialty] ? DATA.SPHERE_BY_ID[def.specialty].name : '—') + ' · филиалы усиливают её на +50%') +
        stat('Бонус филиалов к особой сфере', '+' + Math.round(game.branchCount(def.id) * 50) + '%') +
        (cap ? '<div class="tiny amber-text">Страна полностью под Пактом: доход страны +50%, особая сфера +10%</div>' : '') +
      '</div>';
    body +=
      '<button class="nav-btn" data-act="open" data-modal="legates">' +
        '<span class="icon">🛡</span><span class="grow"><span class="title">ЛЕГАТЫ ПАКТА</span><span class="sub" style="display:block">' +
          (game.hasLegate(def.id)
            ? 'Легат на службе · операция через ' + Fmt.clock(game.legateRemaining(def.id))
            : 'Свободных легатов: ' + game.legatesFree + ' · нанято ' + game.legatesHired + ' из ' + DATA.LEGATES.maxLegates) +
        '</span></span><span class="chev">›</span>' +
      '</button>';
    body += '<div class="small muted">ФИЛИАЛЫ · ' + game.branchCount(def.id) + ' из ' + def.cities.length + '</div>';
    def.cities.forEach((city, index) => {
      const have = game.branchCount(def.id) > index;
      const isNext = game.branchCount(def.id) === index;
      if (have) {
        const stage = game.branchGrowthStage(def.id, index);
        const growthNames = ['Захудалый', 'Растущий', 'Крепкий', 'Влиятельный', 'Великий'];
        const levels = game.branchTotalStructureLevels(def.id, index);
        body +=
          '<div class="card country-row" data-act="open" data-modal="branch" data-country="' + def.id + '" data-city="' + index + '">' +
            '<div class="row between"><span class="small bone">🏙 ' + esc(city) + '</span><span class="badge">' + growthNames[stage] + '</span></div>' +
            '<div class="row between"><span class="tiny muted">Структуры: ' + levels + ' из ' + game.branchMaxStructureLevels() + '</span><span class="chev muted">›</span></div>' +
          '</div>';
      } else if (isNext) {
        const bCost = game.branchCost(def.id, index);
        const can = game.state.influence >= bCost;
        body +=
          '<div class="card">' +
            '<div class="row between"><span class="small bone">🏙 ' + esc(city) + '</span><span class="tiny muted">следующий филиал</span></div>' +
            '<div class="tiny muted">Филиал даёт +50% к доходу страны, усиливает особую сферу «' + esc(DATA.SPHERE_BY_ID[def.specialty] ? DATA.SPHERE_BY_ID[def.specialty].name : '') + '» на +50% и открывает структуры развития.</div>' +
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
          '<div class="tiny amber-text">Бонус секте: +' + Fmt.rate(game.sphereBonus(sp.id) * 100) + '% ' + esc(sp.bonusText || '') + '</div>' +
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

  function modalBranch(countryId, cityIndex) {
    const country = DATA.COUNTRY_BY_ID[countryId];
    if (!country || !(cityIndex >= 0) || cityIndex >= country.cities.length) return needModal();
    const city = country.cities[cityIndex];
    const stage = game.branchGrowthStage(countryId, cityIndex);
    const growthNames = ['Захудалый', 'Растущий', 'Крепкий', 'Влиятельный', 'Великий'];
    const total = game.branchTotalStructureLevels(countryId, cityIndex);
    const maxTotal = game.branchMaxStructureLevels();
    const cards = DATA.BRANCH_STRUCTURES.map((def) => {
      const level = game.branchStructureLevel(countryId, cityIndex, def.id);
      const maxed = level >= def.maxLevel;
      const ends = game.branchStructureEndsAt(countryId, cityIndex, def.id);
      const remaining = game.branchStructureRemaining(countryId, cityIndex, def.id);
      const cost = game.branchStructureCost(countryId, cityIndex, def.id, level);
      const can = game.canUpgradeBranchStructure(countryId, cityIndex, def.id);
      const effectNow = def.effectText(def.effect.value * level);
      const effectNext = def.effectText(def.effect.value * Math.min(def.maxLevel, level + 1));
      const duration = game.branchStructureDuration(def, level);
      return (
        '<div class="card ' + (maxed ? 'amber' : '') + '">' +
          '<div class="row"><span style="font-size:18px">' + def.icon + '</span><div class="grow"><div class="small bone">' + esc(def.name) + '</div><div class="tiny muted">' + esc(def.flavor) + '</div></div><span class="tiny amber-text no-wrap">' + level + '/' + def.maxLevel + '</span></div>' +
          '<div class="bar"><i style="width:' + Math.round(level / def.maxLevel * 100) + '%"></i></div>' +
          '<div class="tiny amber-text">' + esc(effectNow) + '</div>' +
          (maxed
            ? '<div class="badge">МАКСИМУМ</div>'
            : ends
              ? '<div class="tiny amber-text">Развитие идёт · осталось ' + Fmt.duration(remaining) + '</div>'
              : '<div class="tiny muted">Следующий уровень: ' + esc(effectNext) + ' · ' + Fmt.duration(duration) + '</div>' +
                '<button class="btn small-btn" data-act="upgrade-branch-structure" data-country="' + countryId + '" data-city="' + cityIndex + '" data-structure="' + def.id + '"' + (can ? '' : ' disabled') + '>УЛУЧШИТЬ<span class="sub">' + Fmt.n(cost) + ' влияния · ' + Fmt.duration(duration) + '</span></button>') +
        '</div>'
      );
    }).join('');
    return (
      modalHead('ФИЛИАЛ · ' + esc(city.toUpperCase())) +
      '<div class="panel amber">' +
        stat('Страна', esc(country.name)) +
        stat('Стадия роста', growthNames[stage] + ' · ' + total + ' из ' + maxTotal) +
        stat('Бонус особой сферы', '+' + Math.round(game.branchCount(countryId) * 50) + '% к сфере «' + esc(DATA.SPHERE_BY_ID[country.specialty].name) + '»') +
      '</div>' +
      '<div class="cards-grid compact">' + cards + '</div>' +
      modalClose()
    );
  }

  function modalTarget(targetId) {
    const def = game.raidTargetDef(targetId);
    if (!def) return needModal();
    const st = game.raidState(targetId);
    const maxP = game.raidTargetMaxPower(targetId);
    const weakening = game.raidWeakening(targetId);
    const stage = game.raidStage(targetId);
    const pal = def.palette || { primary: 'var(--amber)', secondary: 'var(--purple)' };
    const quote = def.quotes && def.quotes.length ? def.quotes[Math.abs(st.defeated) % def.quotes.length] : '';
    const ops = game.raidOperationDefs(targetId).map((op) => {
      const cost = game.raidOperationCost(op, targetId);
      const chance = game.raidSuccessChance(op, targetId);
      const cd = game.raidCooldownRemaining(op, targetId);
      const aff = game.raidOperationAffinity(targetId, op.op);
      const unlocked = game.isRaidOperationUnlocked(op, targetId);
      const lockReason = unlocked ? game.raidRequirementText(op) : game.raidOperationLockReason(op, targetId);
      const can = game.canPerformRaid(op, targetId);
      const affText = aff ? (aff.type === 'favorite' ? 'Любимая операция: цель к ней готова' : 'Слабость цели: эффект +25%') : '';
      const affColor = aff ? (aff.type === 'favorite' ? 'red-text' : 'amber-text') : 'muted';
      return (
        '<div class="card ' + (unlocked ? '' : 'locked') + '">' +
          '<div class="row"><span style="font-size:16px">' + op.icon + '</span><div class="grow"><div class="small bone">' + esc(op.name) + '</div><div class="tiny muted">' + esc(op.desc) + '</div></div><span class="tiny amber-text no-wrap">' + Math.round(chance * 100) + '%</span></div>' +
          '<div class="tiny amber-text">' + esc(op.effectSummary || '') + '</div>' +
          (affText ? '<div class="tiny ' + affColor + '">' + affText + '</div>' : '') +
          '<div class="row between"><span class="tiny ' + (game.state.influence >= cost ? 'amber-text' : 'red-text') + '">Цена: ' + Fmt.n(cost) + ' влияния</span><span class="tiny muted">Откат: ' + op.cooldown + ' с</span></div>' +
          (lockReason ? '<div class="tiny red-text">' + esc(lockReason) + '</div>' : '') +
          (!unlocked
            ? '<button class="btn panel-btn small-btn" disabled>ЗАКРЫТО</button>'
            : cd > 0
              ? '<button class="btn panel-btn small-btn" disabled>ОТКАТ ' + Fmt.clock(cd) + '</button>'
              : '<button class="btn small-btn" data-act="raid-op" data-op="' + op.op + '" data-target="' + targetId + '"' + (can ? '' : ' disabled') + '>ПРОВЕСТИ ОПЕРАЦИЮ</button>') +
        '</div>'
      );
    }).join('');
    // Досье
    const sent = game.dossierAgentsSent(targetId);
    const dossierDef = game.dossierDef(targetId);
    const revealed = game.dossierRevealedWeaknesses(targetId);
    const dossierCards = dossierDef ? dossierDef.weaknesses.map((w, i) => {
      const open = i < sent;
      return '<div class="card ' + (open ? 'amber' : 'locked') + '">' +
        '<div class="row between"><span class="small bone">' + (open ? esc(w.title) : 'Слабость скрыта') + '</span><span class="tiny muted">' + (open ? '👁' : '🔒') + '</span></div>' +
        (open ? '<div class="tiny amber-text">' + esc(w.effect) + '</div>' : '<div class="tiny muted">Отправьте осведомителя, чтобы раскрыть.</div>') +
      '</div>';
    }).join('') : '<div class="panel small muted">По этой цели досье пока пусто.</div>';
    const agentCost = game.dossierAgentCost(targetId);
    const canAgent = game.canSendDossierAgent(targetId);
    const curse = game.sectCurse(targetId);
    let curseBlock = '';
    if (curse) {
      curseBlock = '<div class="small muted">ПРОКЛЯТИЕ ПОБЕЖДЁННОЙ СЕКТЫ</div>' + curseCardHtml(curse, false);
    } else if (st.defeated > 0) {
      const curseKind = DATA.SECT_CURSE_BY_ID[game.sectCurseKindFor(targetId)];
      if (curseKind) {
        curseBlock = '<div class="tiny muted">Проклятие «' + esc(curseKind.name) + '» уже рассеялось.</div>';
      }
    }
    return (
      modalHead('ЦЕЛЬ · ' + esc(def.name.toUpperCase())) +
      '<div class="panel amber" style="border-color:' + pal.primary + '">' +
        '<div class="row">' +
          '<canvas class="target-glyph large" data-target-glyph="' + def.id + '" width="66" height="66"></canvas>' +
          '<div class="grow">' +
            '<div class="small bone">' + esc(def.name) + '</div>' +
            '<div class="tiny muted">' + esc(def.flavor) + '</div>' +
            '<div class="tiny" style="color:' + pal.primary + '">Вождь: ' + esc(def.leader || '—') + '</div>' +
            '<div class="tiny muted">' + esc(def.doctrine || '') + '</div>' +
          '</div>' +
        '</div>' +
        (def.story ? '<div class="tiny muted" style="margin-top:6px">' + esc(def.story) + '</div>' : '') +
        (quote ? '<div class="tiny amber-text" style="margin-top:6px;font-style:italic">«' + esc(quote) + '»</div>' : '') +
        stat('Сила секты', Fmt.n(st.power) + (def.isMainRival ? '' : ' / ' + Fmt.n(maxP)), 'red-text') +
        stat('Паства', Fmt.n(st.followers)) +
        stat('Архивы', String(st.archives)) +
        stat('Вера / репутация', Math.round(st.morale) + ' / ' + Math.round(st.reputation)) +
        stat('Ослабление', Math.round(weakening * 100) + '% · ' + stage.title) +
        stat('Разгромов', String(st.defeated)) +
        stat('Сила рейдов', Fmt.n(game.raidPower), 'amber-text') +
        '<div class="bar red"><i style="width:' + Math.max(3, Math.round(weakening * 100)) + '%"></i></div>' +
        (def.uniqueReward
          ? '<div class="tiny ' + (game.state.claimedRaidRewards.includes(def.id) ? 'muted' : 'amber-text') + '">' +
              (game.state.claimedRaidRewards.includes(def.id) ? 'Уникальная награда получена: ' : 'Награда за первое разгромление: ') +
              '«' + esc(def.uniqueReward.name) + '» — ' + esc(def.uniqueReward.desc) + '</div>'
          : '') +
      '</div>' +
      curseBlock +
      '<div class="small muted">ДОСЬЕ · ОСВЕДОМИТЕЛИ ' + sent + ' ИЗ 3</div>' +
      '<div class="panel">' +
        '<div class="row between">' +
          '<div class="tiny muted">Раскрытая слабость усиливает операцию на 50%.</div>' +
          (sent < 3
            ? '<button class="btn small-btn" data-act="send-dossier-agent" data-target="' + targetId + '"' + (canAgent ? '' : ' disabled') + '>ЗАСЛАТЬ ОСВЕДОМИТЕЛЯ<span class="sub">' + Fmt.n(agentCost) + ' влияния</span></button>'
            : '<span class="badge">ВСЕ СЛАБОСТИ РАСКРЫТЫ</span>') +
        '</div>' +
        '<div class="cards-grid compact" style="margin-top:8px">' + dossierCards + '</div>' +
      '</div>' +
      '<div class="small muted">ОПЕРАЦИИ</div>' +
      ops +
      modalClose()
    );
  }

  function renderRaidOutcomeModal() {
    const out = ui.raidOutcome;
    if (!out) return '';
    const def = game.raidTargetDef(out.targetId);
    const op = DATA.RAID_OP_BY_ID[out.opId];
    const stages = ['Секта цела', 'Трещины в вере', 'Надломлена', 'На грани краха'];
    const deltas = [];
    if (out.success && out.consequences && out.consequences.length) {
      for (const c of out.consequences) deltas.push('<div class="tiny amber-text">' + esc(c) + '</div>');
    }
    if (!out.success && out.countermeasureText) {
      deltas.push('<div class="tiny red-text">Контрмера: ' + esc(out.countermeasureText) + (out.countermeasureEffect ? ' (' + esc(out.countermeasureEffect) + ')' : '') + '</div>');
    }
    if (out.unlockedOperations && out.unlockedOperations.length) {
      deltas.push('<div class="tiny amber-text">Открыты операции: ' + esc(out.unlockedOperations.join(', ')) + '</div>');
    }
    return (
      modalHead('ОПЕРАЦИЯ · ' + esc(out.operationName.toUpperCase())) +
      '<div class="panel ' + (out.success ? 'amber' : 'red') + '" style="text-align:center">' +
        '<div class="small ' + (out.success ? 'amber-text' : 'red-text') + '">' + (out.success ? 'УСПЕХ' : 'ПРОВАЛ') + '</div>' +
        '<div class="tiny muted">' + esc(out.targetName) + '</div>' +
      '</div>' +
      '<canvas id="raid-scene-canvas" class="raid-scene-canvas" width="360" height="160"></canvas>' +
      '<div class="panel">' +
        deltas.join('') +
        (out.loot > 0 ? '<div class="tiny amber-text">Добыча: +' + Fmt.n(out.loot) + ' влияния</div>' : '') +
        (out.trophyGain > 0 ? '<div class="tiny amber-text">Трофеев: +' + out.trophyGain + '</div>' : '') +
        (out.essenceGain > 0 ? '<div class="tiny amber-text">Эссенции бездны: +' + out.essenceGain + '</div>' : '') +
        (out.defeated ? '<div class="tiny amber-text">Секта разгромлена! Новая волна сильнее втрое.</div>' : '') +
        (out.curseNote ? '<div class="tiny red-text">' + esc(out.curseNote) + '</div>' : '') +
        '<div class="tiny muted">Ослабление: ' + Math.round(out.weakeningBefore * 100) + '% ' + stages[out.stageBefore] + ' → ' + Math.round(out.weakeningAfter * 100) + '% ' + stages[out.stageAfter] + '</div>' +
      '</div>' +
      '<button class="btn" data-act="close-raid-outcome"' + (def ? ' data-target="' + def.id + '"' : '') + '>К ЦЕЛИ</button>'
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
        stat('Пассивное влияние', '+' + Fmt.rate(game.passiveInfluencePerSecond) + ' /с') +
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
        stat('Сила проповеди', Fmt.n(game.tapValue)) +
        stat('Людей в секте', s.sectPeople.length + ' из ' + game.sectPeopleLimit()) +
        stat('Покровитель секты', esc(game.leaderDef(s.selectedLeaderId).name)) +
        stat('USDT', Fmt.rate(s.usdt || 0), 'amber-text') +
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
    const titles = game.achievementTitles();
    const badges = game.achievementBadges();
    const people = s.sectPeople.length
      ? s.sectPeople.map((p) => {
          const skin = game.sectSkin(p);
          return '<div class="card"><div class="row"><span>👤</span><div class="grow"><div class="small bone">' + esc(p.name) + '</div><div class="tiny amber-text">' + esc(game.personStageName(p.stage || 0)) + ' · навык ' + (p.skillLevel || 0) + '/5 · ' + esc(skin.name) + '</div></div></div></div>';
        }).join('')
      : '<div class="panel small muted">В секте пока нет людей. Они приходят по мере роста паствы.</div>';
    return (
      modalHead('СЕКТА «ТЁМНЫЙ ПАКТ»') +
      '<div class="panel amber">' +
        stat('Основана', Fmt.duration(s.playSeconds) + ' назад') +
        stat('Людей в секте', s.sectPeople.length + ' из ' + game.sectPeopleLimit()) +
        stat('Покровитель', esc(game.leaderDef(s.selectedLeaderId).name) + ' · ' + esc(game.leaderSkin(s.selectedLeaderId, s.selectedLeaderSkinId).name)) +
        stat('Обращённых стран', s.ownedCountries.length + ' из ' + DATA.COUNTRIES.length) +
        (titles.length ? stat('Титулы', titles.join(' · '), 'amber-text') : '') +
        (badges.length
          ? '<div class="tiny muted" style="margin-top:4px">Значки достижений: ' + badges.map((b) => b.rewardBadge + ' ' + esc(b.rewardBadgeName)).join(' · ') + '</div>'
          : '') +
      '</div>' +
      '<div class="tiny muted">В секте не больше десяти избранных. Люди покидают её редко.</div>' +
      people +
      modalClose()
    );
  }

  function modalCharacters() {
    const s = game.state;
    const leader = game.leaderDef(s.selectedLeaderId);
    const lSkin = game.leaderSkin(s.selectedLeaderId, s.selectedLeaderSkinId);
    const leaderButtons = DATA.LEADERS.map((l) => (
      '<button class="btn small-btn ' + (l.id === leader.id ? '' : 'panel-btn') + '" data-act="select-leader" data-id="' + l.id + '">' + l.icon + ' ' + esc(l.name) + '</button>'
    )).join('');
    const leaderSkins = leader.skins.map((sk) => (
      '<button class="btn small-btn ' + (sk.id === lSkin.id ? '' : 'panel-btn') + '" data-act="leader-skin" data-id="' + leader.id + '" data-skin="' + sk.id + '">' + esc(sk.name) + '</button>'
    )).join('');
    const durakRows = DATA.FOOL_CHARACTERS.map((ch) => {
      const current = game.durakSkin(ch.id);
      const buttons = game.durakSkins(ch.id).map((sk) => (
        '<button class="btn small-btn ' + (sk.id === current.id ? '' : 'panel-btn') + '" data-act="durak-skin" data-id="' + ch.id + '" data-skin="' + sk.id + '">' + esc(sk.name) + '</button>'
      )).join('');
      return '<div class="card"><div class="small bone">' + esc(ch.name) + ' · ' + esc(ch.title) + '</div><div class="tiny muted">' + esc(current.desc) + '</div><div class="row" style="gap:4px;margin-top:5px;flex-wrap:wrap">' + buttons + '</div></div>';
    }).join('');
    const sectRows = (s.sectPeople || []).length
      ? s.sectPeople.map((person) => {
          const current = game.sectSkin(person);
          const buttons = game.sectSkins(person).map((sk) => (
            '<button class="btn small-btn ' + (sk.id === current.id ? '' : 'panel-btn') + '" data-act="person-skin" data-id="' + esc(person.id) + '" data-skin="' + sk.id + '">' + esc(sk.name) + '</button>'
          )).join('');
          return '<div class="card"><div class="small bone">' + esc(person.name) + ' · ' + esc(game.personStageName(person.stage || 0)) + '</div><div class="tiny muted">' + esc(current.desc) + '</div><div class="row" style="gap:4px;margin-top:5px;flex-wrap:wrap">' + buttons + '</div></div>';
        }).join('')
      : '<div class="panel small muted">Люди появятся в секте по мере роста паствы.</div>';
    return (
      modalHead('ПЕРСОНАЖИ') +
      '<div class="panel amber">' +
        '<div class="row"><span style="font-size:22px">' + leader.icon + '</span><div class="grow"><div class="small bone">' + esc(leader.name) + '</div><div class="tiny amber-text">' + esc(leader.title) + ' · ' + esc(lSkin.name) + '</div><div class="tiny muted">' + esc(leader.bio) + '</div></div></div>' +
      '</div>' +
      '<div class="small muted">ЛИДЕРЫ СЕКТ</div><div class="row" style="gap:4px;flex-wrap:wrap">' + leaderButtons + '</div>' +
      '<div class="small muted" style="margin-top:6px">СКИНЫ ЛИДЕРА</div><div class="row" style="gap:4px;flex-wrap:wrap">' + leaderSkins + '</div>' +
      '<div class="small muted" style="margin-top:8px">СОПЕРНИКИ ДУРАКА</div>' + durakRows +
      '<div class="small muted" style="margin-top:8px">ЛЮДИ СЕКТЫ</div>' + sectRows +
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
            : '<button class="btn small-btn" data-act="market-buy" data-id="' + l.id + '"' + (can ? '' : ' disabled') + '>КУПИТЬ<span class="sub">' + Fmt.n(l.price) + (l.pay === 'usdt' ? ' USDT' : ' влияния') + '</span></button>') +
        '</div>'
      );
    }).join('');
    return (
      modalHead('ЧЁРНЫЙ РЫНОК') +
      '<div class="panel amber">' +
        stat('USDT', Fmt.rate(s.usdt || 0), 'amber-text') +
        stat('Влияние', Fmt.n(s.influence)) +
        stat('Новые лоты через', Fmt.clock(game.marketDaysUntilReset())) +
      '</div>' +
      lots +
      modalClose()
    );
  }

  function modalAlchemy() {
    const s = game.state;
    const now = Date.now();
    const slotPanels = [];
    for (let slot = 0; slot < DATA.ALCHEMY_RULES.slots; slot += 1) {
      if (slot === 1 && !s.alchemySecondSlotUnlocked) {
        slotPanels.push(
          '<div class="panel">' +
            '<div class="row"><span style="font-size:18px">🔒</span><div class="grow">' +
              '<div class="small muted">СЛОТ 2 · ЗАКРЫТ</div>' +
              '<div class="tiny muted">Открой второй слот за ' + Fmt.rate(DATA.ALCHEMY_RULES.secondSlotCost) + ' USDT в панели выше.</div>' +
            '</div></div>' +
          '</div>'
        );
        continue;
      }
      const brew = game.alchemyBrewInSlot(slot);
      if (!brew) {
        slotPanels.push(
          '<div class="panel">' +
            '<div class="row"><span style="font-size:18px">⚗</span><div class="grow">' +
              '<div class="small bone">СЛОТ ' + (slot + 1) + ' · СВОБОДЕН</div>' +
              '<div class="tiny muted">Выбери рецепт ниже, чтобы начать варку.</div>' +
            '</div></div>' +
          '</div>'
        );
        continue;
      }
      const def = DATA.ALCHEMY_ELIXIR_BY_ID[brew.elixir] || { name: 'Эликсир', icon: '⚗', effectText: '' };
      const left = Math.max(0, (brew.endsAt - now) / 1000);
      const total = Math.max(1, (brew.endsAt - brew.startedAt) / 1000);
      const progress = Math.max(0, Math.min(100, (1 - left / total) * 100));
      slotPanels.push(
        '<div class="panel amber">' +
          '<div class="row"><span style="font-size:18px">' + def.icon + '</span><div class="grow">' +
            '<div class="tiny amber-text">СЛОТ ' + (slot + 1) + ' · ВАРКА ИДЁТ</div>' +
            '<div class="small bone">' + esc(def.name) + '</div>' +
            '<div class="tiny amber-text">' + esc(def.effectText) + '</div>' +
          '</div></div>' +
          '<div class="bar"><i style="width:' + progress.toFixed(0) + '%"></i></div>' +
          '<div class="row between"><span class="tiny amber-text">Осталось: ' + Fmt.clock(left) + '</span><span class="tiny muted">' + Math.round(progress) + '%</span></div>' +
        '</div>'
      );
    }
    const effects = [
      [game.alchemyTapActive, '⚡', 'Ярость: сила проповеди ×3', game.alchemyTapRemaining],
      [game.alchemyIncomeActive, '💵', 'Казна: весь доход USDT ×2', game.alchemyIncomeRemaining],
      [game.alchemyFaithActive, '🔥', 'Вера людей секты ×2', game.alchemyFaithRemaining],
    ].filter((e) => e[0]).map((e) => (
      '<div class="panel"><div class="row"><span>' + e[1] + '</span><div class="grow small bone">' + esc(e[2]) + '</div><span class="small amber-text">ещё ' + Fmt.clock(e[3]) + '</span></div></div>'
    )).join('');
    const recipes = DATA.ALCHEMY_ELIXIRS.map((def) => {
      const affordable = def.pay === 'usdt' ? (s.usdt || 0) >= def.price : s.influence >= def.price;
      const slotButtons = [0, 1].map((slot) => {
        const unlocked = game.alchemySlotUnlocked(slot);
        const busy = !!game.alchemyBrewInSlot(slot);
        const can = game.canStartAlchemy(def.id, slot);
        const label = !unlocked ? 'закрыт' : busy ? 'занят' : 'свободен';
        return '<button class="btn small-btn flex-btn" data-act="alchemy-start" data-id="' + def.id + '" data-slot="' + slot + '"' + (can ? '' : ' disabled') + '>СЛОТ ' + (slot + 1) + '<span class="sub">' + label + '</span></button>';
      }).join('');
      return (
        '<div class="card">' +
          '<div class="row"><span style="font-size:20px">' + def.icon + '</span><div class="grow"><div class="small bone">' + esc(def.name) + '</div><div class="tiny muted">' + esc(def.desc) + '</div></div></div>' +
          '<div class="tiny amber-text">' + esc(def.effectText) + '</div>' +
          '<div class="tiny ' + (affordable ? 'amber-text' : 'red-text') + '">Варка: ' + Fmt.duration(def.brewSeconds) + ' · Цена: ' + Fmt.n(def.price) + (def.pay === 'usdt' ? ' USDT' : ' влияния') + '</div>' +
          '<div class="row" style="gap:4px">' + slotButtons + '</div>' +
        '</div>'
      );
    }).join('');
    return (
      modalHead('АЛХИМИЧЕСКАЯ ЛАБОРАТОРИЯ') +
      '<div class="panel amber">' +
        '<div class="row"><span style="font-size:20px">⚗</span><div class="grow">' +
          '<div class="small amber-text">USDT: ' + Fmt.rate(s.usdt || 0) + ' · Влияние: ' + Fmt.n(s.influence) + '</div>' +
          '<div class="tiny muted">Открыто слотов: ' + game.alchemySlotCount() + ' из ' + DATA.ALCHEMY_RULES.slots + '. Цены фиксированные и не зависят от дохода.</div>' +
        '</div></div>' +
        (!s.alchemySecondSlotUnlocked
          ? '<button class="btn small-btn" style="margin-top:6px" data-act="alchemy-unlock"' + (game.canUnlockAlchemySecondSlot() ? '' : ' disabled') + '>ОТКРЫТЬ ВТОРОЙ СЛОТ<span class="sub">' + Fmt.rate(DATA.ALCHEMY_RULES.secondSlotCost) + ' USDT</span></button>'
          : '') +
      '</div>' +
      (effects ? '<div class="tiny amber-text" style="text-align:center;margin-top:6px">АКТИВНЫЕ ЭЛИКСИРЫ</div>' + effects : '') +
      '<div class="tiny amber-text" style="margin-top:8px">СЛОТЫ ВАРКИ</div>' +
      slotPanels.join('') +
      '<div class="tiny amber-text" style="margin-top:8px">РЕЦЕПТЫ</div>' +
      '<div class="tiny muted" style="margin-bottom:6px">Готовый эликсир приходит в уведомление с кнопкой «ЗАБРАТЬ» и применяется сразу.</div>' +
      recipes +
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
    const s = game.state;
    const total = DATA.ACHIEVEMENTS.length;
    const claimedTotal = s.claimedAchievements.length;
    const readyTotal = DATA.ACHIEVEMENTS.filter((a) => !s.claimedAchievements.includes(a.id) && game.achievementMet(a.id)).length;
    const pctTotal = total > 0 ? Math.round((claimedTotal / total) * 100) : 0;
    const cats = DATA.ACHIEVEMENT_CATEGORIES;
    const selectedCat = ui.achievementsCategory || 'all';
    const selectedFilter = ui.achievementsFilter || 'all';
    const query = String(ui.achievementsSearch || '').trim().toLowerCase();
    const filterLabels = [
      ['all', 'Все'],
      ['claimed', 'Получено'],
      ['ready', 'Готово'],
      ['progress', 'В процессе'],
      ['secret', 'Секретное'],
    ];
    const categoryButtons =
      '<button class="seg-btn ' + (selectedCat === 'all' ? 'active' : '') + '" data-act="ach-category" data-cat="all">Все ' + claimedTotal + '/' + total + '</button>' +
      cats.map((c) => {
        const defs = DATA.ACHIEVEMENTS.filter((a) => a.cat === c.id);
        const claimed = defs.filter((a) => s.claimedAchievements.includes(a.id)).length;
        return '<button class="seg-btn ' + (selectedCat === c.id ? 'active' : '') + '" data-act="ach-category" data-cat="' + c.id + '">' +
          c.icon + ' ' + esc(c.title) + ' ' + claimed + '/' + defs.length + '</button>';
      }).join('');
    const filterButtons = filterLabels.map(([id, label]) =>
      '<button class="seg-btn ' + (selectedFilter === id ? 'active' : '') + '" data-act="ach-filter" data-filter="' + id + '">' + label + '</button>'
    ).join('');
    let categoryPanel = '';
    if (selectedCat !== 'all') {
      const cat = game.achievementCategoryDef(selectedCat);
      if (cat) {
        const defs = DATA.ACHIEVEMENTS.filter((a) => a.cat === selectedCat);
        const claimed = defs.filter((a) => s.claimedAchievements.includes(a.id)).length;
        const pct = defs.length ? Math.round((claimed / defs.length) * 100) : 0;
        const rewardClaimed = game.achievementRewardClaimed(selectedCat);
        const canClaimCat = game.canClaimAchievementCategoryReward(selectedCat);
        categoryPanel =
          '<div class="panel ' + (rewardClaimed ? 'amber' : '') + '">' +
            '<div class="row between"><div class="small bone">' + cat.icon + ' КАТЕГОРИЯ «' + esc(cat.title.toUpperCase()) + '»</div><span class="tiny amber-text">' + claimed + ' / ' + defs.length + ' · ' + pct + '%</span></div>' +
            '<div class="bar" style="margin-top:6px"><i style="width:' + Math.max(2, pct) + '%"></i></div>' +
            '<div class="tiny muted" style="margin-top:6px">Награда категории: ' + esc(game.achievementCategoryRewardText(selectedCat)) + '</div>' +
            (rewardClaimed
              ? '<div class="badge" style="margin-top:6px">ПРОЙДЕНО · ТИТУЛ «' + esc(cat.rewardTitle.toUpperCase()) + '»</div>'
              : '<button class="btn small-btn" style="margin-top:8px" data-act="claim-category-reward" data-cat="' + selectedCat + '"' + (canClaimCat ? '' : ' disabled') + '>' +
                  (canClaimCat ? 'ЗАБРАТЬ НАГРАДУ КАТЕГОРИИ' : 'СОБЕРИ ВСЕ ДОСТИЖЕНИЯ КАТЕГОРИИ') + '</button>') +
          '</div>';
      }
    }
    const list = DATA.ACHIEVEMENTS.filter((def) => {
      if (selectedCat !== 'all' && def.cat !== selectedCat) return false;
      const claimed = s.claimedAchievements.includes(def.id);
      const met = game.achievementMet(def.id);
      const hidden = def.secret && !claimed && !met;
      if (selectedFilter === 'claimed' && !claimed) return false;
      if (selectedFilter === 'ready' && !(met && !claimed)) return false;
      if (selectedFilter === 'progress' && (claimed || met || def.secret)) return false;
      if (selectedFilter === 'secret' && !def.secret) return false;
      if (query) {
        const cat = game.achievementCategoryDef(def.cat);
        if (hidden) {
          if (!(cat && cat.title.toLowerCase().includes(query)) && !'секретное'.includes(query)) return false;
        } else {
          const hay = (def.name + ' ' + def.desc + ' ' + (cat ? cat.title : '')).toLowerCase();
          if (!hay.includes(query)) return false;
        }
      }
      return true;
    });
    const cards = list.map((def) => {
      const claimed = s.claimedAchievements.includes(def.id);
      const met = game.achievementMet(def.id);
      const hidden = def.secret && !claimed && !met;
      const frac = hidden ? 0 : game.achievementProgressFraction(def.id);
      const pct = Math.round(frac * 100);
      const badges = [];
      if (claimed) badges.push('<span class="badge">ВЗЯТО</span>');
      else if (met) badges.push('<span class="badge">ГОТОВО</span>');
      else if (hidden) badges.push('<span class="badge">СЕКРЕТНО</span>');
      else badges.push('<span class="badge">В ПРОЦЕССЕ</span>');
      if (def.tier >= 5) badges.push('<span class="badge">РЕДКОЕ</span>');
      return (
        '<div class="card ' + (claimed ? 'amber' : met ? 'red' : hidden ? 'locked' : '') + '">' +
          '<div class="row"><span style="font-size:18px">' + (hidden ? '❓' : def.icon) + '</span>' +
            '<div class="grow"><div class="small bone">' + (hidden ? '?????' : esc(def.name)) + '</div>' +
            '<div class="tiny muted">' + (hidden ? 'Секретное достижение. Условие откроется, когда оно сбудется.' : esc(def.desc)) + '</div></div></div>' +
          '<div class="row between" style="margin-top:5px"><span class="tiny ' + (met || claimed ? 'amber-text' : 'muted') + '">' +
            (hidden ? 'Прогресс: ???' : esc(game.achievementProgress(def.id))) + '</span>' +
            '<span class="no-wrap">' + badges.join(' ') + '</span></div>' +
          (hidden ? '' : '<div class="bar" style="margin-top:4px"><i style="width:' + Math.max(2, pct) + '%"></i></div>') +
          '<div class="row between" style="margin-top:6px"><span class="tiny muted">Награда: ' + esc(game.achievementRewardText(def)) + '</span>' +
            (!claimed && met ? '<button class="btn small-btn" style="width:auto" data-act="claim-achievement" data-id="' + def.id + '">ЗАБРАТЬ</button>' : '') +
          '</div>' +
        '</div>'
      );
    }).join('');
    return (
      modalHead('ДОСТИЖЕНИЯ') +
      '<div class="panel amber">' +
        '<div class="row between"><span class="small bone">ОБЩИЙ ПРОГРЕСС</span><span class="small amber-text">' + claimedTotal + ' / ' + total + '</span></div>' +
        '<div class="bar" style="margin-top:6px"><i style="width:' + Math.max(2, pctTotal) + '%"></i></div>' +
        '<div class="row between" style="margin-top:6px"><span class="tiny ' + (readyTotal > 0 ? 'red-text' : 'muted') + '">Готово к получению: ' + readyTotal + '</span><span class="tiny muted">Категорий пройдено: ' + s.claimedAchievementCategoryRewards.length + ' из ' + cats.length + '</span></div>' +
      '</div>' +
      '<div class="row"><span style="font-size:13px">🔍</span><input id="achievements-search" class="ach-search" type="text" placeholder="Поиск достижений…" value="' + esc(ui.achievementsSearch || '') + '" autocomplete="off"></div>' +
      '<div class="ach-tabs">' + categoryButtons + '</div>' +
      '<div class="row wrap">' + filterButtons + '</div>' +
      categoryPanel +
      (cards || '<div class="panel small muted">Ничего не найдено. Смени категорию, фильтр или поиск.</div>') +
      modalClose()
    );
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
    if (def.id === 'war') return 'Сила проповедей ×' + Fmt.rate(Math.pow(1.5, lvl));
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
      '<div class="tiny muted">Перерождение сбрасывает улучшения, страны, сферы, миссии и доход, но оставляет печати, реликвии, реликварий, скины и достижения.</div>' +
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

  function displayPanelHtml() {
    const st = displayState.settings;
    const modes = displayState.modes.length ? displayState.modes.slice() : fallbackDisplayModes();
    const curKey = st.width + 'x' + st.height;
    if (!modes.some((m) => m.width === st.width && m.height === st.height)) {
      modes.unshift({ width: st.width, height: st.height, aspect: st.aspect, label: st.width + ' × ' + st.height });
    }
    const options = modes.map((m) => {
      const value = m.width + 'x' + m.height;
      return '<option value="' + value + '"' + (value === curKey ? ' selected' : '') + '>' +
        esc(m.width + ' × ' + m.height + (m.aspect && ASPECT_RATIOS[m.aspect] ? ' · ' + m.aspect : '')) +
        '</option>';
    }).join('');
    const screenLine = displayState.display && displayState.display.size
      ? 'Экран: ' + displayState.display.size.width + ' × ' + displayState.display.size.height + (displayState.display.scaleFactor ? ' · масштаб ' + displayState.display.scaleFactor + '×' : '')
      : 'Список разрешений: стандартные и текущие';
    return (
      '<div class="panel amber">' +
        '<div class="row between" style="margin-bottom:8px"><div class="small bone">ЭКРАН</div><div class="tiny amber-text no-wrap">' + st.width + ' × ' + st.height + ' · ' + esc(st.aspect) + '</div></div>' +
        '<div class="tiny muted" style="margin-bottom:4px">РЕЖИМ ОКНА</div>' +
        '<div class="seg-row">' +
          '<button class="seg-btn ' + (st.mode === 'window' ? 'active' : '') + '" data-act="display-mode" data-mode="window">ОКОННЫЙ</button>' +
          '<button class="seg-btn ' + (st.mode === 'borderless' ? 'active' : '') + '" data-act="display-mode" data-mode="borderless">БЕЗРАМОЧНЫЙ F11</button>' +
        '</div>' +
        '<div class="tiny muted" style="margin:10px 0 4px">СООТНОШЕНИЕ СТОРОН</div>' +
        '<div class="seg-row">' +
          DISPLAY_ASPECTS.map((a) => '<button class="seg-btn ' + (st.aspect === a ? 'active' : '') + '" data-act="display-aspect" data-aspect="' + a + '">' + a + '</button>').join('') +
        '</div>' +
        '<div class="tiny muted" style="margin:10px 0 4px">РАЗРЕШЕНИЕ</div>' +
        '<select id="display-resolution" class="select">' + options + '</select>' +
        '<div class="row" style="margin-top:10px">' +
          '<button class="btn amber-btn small-btn flex-btn" data-act="display-apply">ПРИМЕНИТЬ</button>' +
          '<button class="btn panel-btn small-btn flex-btn" data-act="display-rescan">ОБНОВИТЬ СПИСОК</button>' +
        '</div>' +
        '<div class="display-info" style="margin-top:8px">' +
          esc(screenLine) + '<br>' +
          'Безрамочный режим разворачивает игру на весь экран поверх панели задач. F11 переключает режим, Esc выходит из полноэкранного. В списке есть пользовательские разрешения Windows и NVIDIA.' +
        '</div>' +
      '</div>'
    );
  }

  function appearanceSliderHtml(key, label, value) {
    const pct = Math.round(clamp(value, 0, 1) * 100);
    return (
      '<div class="appearance-row">' +
        '<div class="row between"><span class="tiny muted">' + esc(label) + '</span>' +
        '<span class="tiny amber-text" id="appearance-val-' + key + '">' + pct + '%</span></div>' +
        '<input type="range" class="range" min="0" max="100" step="1" value="' + pct + '" data-appearance="' + key + '" aria-label="' + esc(label) + '">' +
      '</div>'
    );
  }

  function modalSettings() {
    const s = game.state;
    const app = game.appearanceSettings();
    const iface = game.interfaceSettings();
    const toggleBtn = (key, label, value) => '<button class="seg-btn ' + (value ? 'active' : '') + '" data-act="toggle-setting" data-key="' + key + '">' + label + ': ' + (value ? 'ВКЛ' : 'ВЫКЛ') + '</button>';
    const appToggle = (key, label, value) => '<button class="seg-btn ' + (value ? 'active' : '') + '" data-act="toggle-appearance" data-key="' + key + '">' + label + ': ' + (value ? 'ВКЛ' : 'ВЫКЛ') + '</button>';
    const themes = DATA.THEMES.map((t) => {
      const unlocked = game.themeUnlocked(t.id);
      const active = s.theme === t.id;
      const motif = PX && PX.motifName ? PX.motifName(t.id) : 'flame';
      const pal = t.palette;
      const swatches = [pal.bg, pal.panel, pal.panelHi, pal.purple, pal.redBright, pal.amberHi, pal.bone];
      return (
        '<div class="theme-card ' + (active ? 'active' : '') + (unlocked ? '' : ' locked') + '">' +
          '<div class="row">' +
            '<span class="hydrated-icon">' + icon(motif, 24, pal.amberHi) + '</span>' +
            '<div class="grow"><div class="small bone">' + esc(t.name) + '</div><div class="tiny muted">' + esc(t.tagline) + '</div></div>' +
          '</div>' +
          '<div class="tiny muted">' + esc((DATA.THEME_STRUCTURE[t.id] || {}).summary || '') + '</div>' +
          '<div class="theme-swatches">' + swatches.map((c) => '<span class="theme-swatch" style="background:' + c + '"></span>').join('') + '</div>' +
          '<div class="tiny ' + (unlocked ? 'amber-text' : 'red-text') + '">' + esc(unlocked ? 'Доступна' : t.unlockText) + '</div>' +
          (active
            ? '<div class="badge">АКТИВНА</div>'
            : '<button class="btn small-btn" data-act="set-theme" data-id="' + t.id + '"' + (unlocked ? '' : ' disabled') + '>ВЫБРАТЬ</button>') +
        '</div>'
      );
    }).join('');
    return (
      modalHead('НАСТРОЙКИ') +
      '<div class="settings-grid">' +
        displayPanelHtml() +
        '<div class="pc-col">' +
          '<div class="panel interface-panel">' +
            '<div class="small bone" style="margin-bottom:8px">ИНТЕРФЕЙС</div>' +
            '<div class="appearance-row">' +
              '<div class="row between"><span class="tiny muted">Масштаб интерфейса</span>' +
              '<span class="tiny amber-text" id="interface-scale-val">' + Math.round(iface.scale * 100) + '%</span></div>' +
              '<input type="range" class="range" min="85" max="130" step="5" value="' + Math.round(iface.scale * 100) + '" data-interface="scale" aria-label="Масштаб интерфейса">' +
            '</div>' +
            '<div class="seg-row">' +
              '<button class="seg-btn ' + (iface.compact ? 'active' : '') + '" data-act="toggle-compact">Компактный режим: ' + (iface.compact ? 'ВКЛ' : 'ВЫКЛ') + '</button>' +
              '<button class="seg-btn" data-act="reset-ui-scale">СБРОСИТЬ К 100%</button>' +
            '</div>' +
          '</div>' +
          '<div class="panel appearance-panel">' +
            '<div class="small bone" style="margin-bottom:8px">АНИМАЦИИ И ФОН</div>' +
            appearanceSliderHtml('backgroundAnimations', 'Фоновые анимации', app.backgroundAnimations) +
            appearanceSliderHtml('particles', 'Частицы', app.particles) +
            appearanceSliderHtml('cardSpeed', 'Скорость появления карточек', app.cardSpeed) +
            '<div class="seg-row" style="margin-top:8px">' +
              appToggle('buttonGlow', 'Свечение кнопок', app.buttonGlow) +
              appToggle('borderGlow', 'Свечение рамок', app.borderGlow) +
              appToggle('crtEffect', 'Эффект развёртки', app.crtEffect) +
              appToggle('reduceMotion', 'Уменьшить движение', app.reduceMotion) +
            '</div>' +
          '</div>' +
          '<div class="panel">' +
            '<div class="small bone" style="margin-bottom:8px">ЗВУК И ОТКЛИК</div>' +
            '<div class="seg-row">' + toggleBtn('hapticsOn', 'Отклик', s.hapticsOn) + toggleBtn('ambientOn', 'Эмбиент', s.ambientOn) + toggleBtn('effectsOn', 'Звуки', s.effectsOn) + '</div>' +
            '<div class="tiny muted" style="margin-top:8px">Прогресс сохраняется автоматически каждые 5 секунд и при закрытии окна.</div>' +
          '</div>' +
          '<div class="panel">' +
            '<div class="small bone" style="margin-bottom:8px">ТОТ, КТО ЗА ПРЕДЕЛАМИ</div>' +
            '<div class="tiny muted" style="margin-bottom:6px">Частота вмешательств</div>' +
            '<div class="seg-row">' +
              [['normal', 'Обычно'], ['rare', 'Реже'], ['off', 'Выкл.']].map(([id, label]) =>
                '<button class="seg-btn ' + (s.beyondFrequency === id ? 'active' : '') + '" data-act="beyond-frequency" data-value="' + id + '">' + label + '</button>'
              ).join('') +
            '</div>' +
            '<div class="tiny muted" style="margin-top:6px">' +
              (s.beyondFrequency === 'off'
                ? 'Внимание копится, но сущность не вмешивается.'
                : s.beyondFrequency === 'rare' ? 'Вмешательства реже, внимание копится как обычно.' : 'Сущность изредка вмешивается при высоком внимании.') +
            '</div>' +
          '</div>' +
          '<div class="panel">' +
            '<div class="small bone" style="margin-bottom:6px">СБРОС ПРОГРЕССА</div>' +
            (ui.resetConfirm
              ? '<button class="btn" data-act="reset-step">ТОЧНО СЖЕЧЬ ВСЁ?<span class="sub">прогресс, реликвии, печати и темы будут удалены</span></button>'
              : '<button class="btn panel-btn" data-act="reset-step">СЖЕЧЬ ВСЁ</button>') +
          '</div>' +
        '</div>' +
      '</div>' +
      '<div class="small muted">ТЕМЫ ОФОРМЛЕНИЯ · ' + game.unlockedThemeCount + ' из ' + DATA.THEMES.length + '</div>' +
      '<div class="cards-grid">' + themes + '</div>' +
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

  // ======================================================================
  //  Дурак: карточная мини-игра
  // ======================================================================
  function foolRankLabel(rank) {
    return rank === 11 ? 'В' : rank === 12 ? 'Д' : rank === 13 ? 'К' : rank === 14 ? 'Т' : String(rank);
  }

  function foolSuitInfo(suit) {
    switch (suit) {
      case 'hearts': return { glyph: '&hearts;', red: true };
      case 'diamonds': return { glyph: '&diams;', red: true };
      case 'spades': return { glyph: '&spades;', red: false };
      default: return { glyph: '&clubs;', red: false };
    }
  }

  function foolCountdownText(seconds) {
    const total = Math.max(0, Math.ceil(Number(seconds) || 0));
    const h = Math.floor(total / 3600);
    const m = Math.floor((total % 3600) / 60);
    const s = total % 60;
    const p = (x) => String(x).padStart(2, '0');
    return p(h) + ':' + p(m) + ':' + p(s);
  }

  function foolCardHtml(card, opts) {
    const o = opts || {};
    const attrs = o.attrs ? ' ' + o.attrs : '';
    if (o.back) {
      return '<div class="fool-card back' + (o.cls ? ' ' + o.cls : '') + '"' + attrs + '><span class="fc-back-mark">✦</span></div>';
    }
    const s = foolSuitInfo(card.suit);
    const rank = foolRankLabel(card.rank);
    const classes = 'fool-card ' + (s.red ? 'red' : 'black') + (o.cls ? ' ' + o.cls : '');
    const inner =
      '<span class="fc-rank">' + rank + '</span>' +
      '<span class="fc-suit">' + s.glyph + '</span>' +
      '<span class="fc-center">' + s.glyph + '</span>' +
      '<span class="fc-rank bottom">' + rank + '<span class="fc-suit">' + s.glyph + '</span></span>';
    if (o.button) return '<button class="' + classes + '"' + attrs + '>' + inner + '</button>';
    return '<div class="' + classes + '"' + attrs + '>' + inner + '</div>';
  }

  function foolPortraitHtml(id, size) {
    return '<canvas class="fool-portrait" data-fool-portrait="' + esc(id) + '" width="' + size + '" height="' + size + '"></canvas>';
  }

  function foolStatusText(m) {
    if (!m) return '';
    if (m.turnIsPlayer) {
      if (m.attackerIsPlayer) {
        if (!m.table.length) return 'Выбери карту и выложи её на стол';
        return m.playerHand.length ? 'Соперник отбился: подкинь карту в масть или нажми «Пас»' : 'Карт нет — нажми «Пас»';
      }
      const pending = m.table.filter((s) => !s.defense).length;
      if (pending > 1) return 'Побей все карты, переведи атаку или возьми';
      return 'Побей карту, переведи атаку или возьми';
    }
    return m.attackerIsPlayer ? 'Соперник думает, чем отбиться…' : 'Соперник выбирает карту для атаки…';
  }

  function foolRoleText(m) {
    if (!m) return '';
    if (m.turnIsPlayer) return m.attackerIsPlayer ? 'ВЫ АТАКУЕТЕ' : 'ВЫ ЗАЩИЩАЕТЕСЬ';
    return m.attackerIsPlayer ? 'СОПЕРНИК ЗАЩИЩАЕТСЯ' : 'СОПЕРНИК АТАКУЕТ';
  }

  function foolEventText(m) {
    if (!m || !m.lastEvent) return '';
    const cardTitle = () => {
      if (!m.lastEventCardId) return '';
      const all = [];
      for (const slot of m.table || []) {
        all.push(slot.attack);
        if (slot.defense) all.push(slot.defense);
      }
      for (const c of m.playerHand || []) all.push(c);
      const found = all.find((c) => c && c.id === m.lastEventCardId);
      return found ? foolRankLabel(found.rank) + foolSuitInfo(found.suit).glyph : '';
    };
    const card = cardTitle();
    switch (m.lastEvent) {
      case 'deal': return 'Карты розданы';
      case 'attack': return card ? 'Ты выложил ' + card : 'Ты атакуешь';
      case 'beat': return card ? 'Ты побил ' + card : 'Ты отбился';
      case 'aiAttack': return card ? 'Соперник подкинул ' + card : 'Соперник атакует';
      case 'aiBeat': return card ? 'Соперник побил ' + card : 'Соперник отбился';
      case 'transfer': return card ? 'Перевод: ' + card : 'Перевод атаки';
      case 'take': return 'Ты забрал карты';
      case 'aiTake': return 'Соперник забрал карты';
      case 'pass': return 'Ты сказал «пас»';
      case 'aiPass': return 'Соперник сказал «пас»';
      default: return '';
    }
  }

  function updateFoolTimerDom() {
    const el = document.getElementById('fool-timer');
    if (el) {
      const sec = game.foolRemainingSeconds();
      if (sec !== null) {
        el.textContent = sec + 'с';
        el.classList.toggle('urgent', sec <= 5);
      }
    }
    const dailyEl = document.getElementById('fool-daily-timer');
    if (dailyEl) {
      dailyEl.textContent = foolCountdownText(game.foolDailySecondsRemaining());
    }
  }

  function modalFool() {
    const m = game.state.foolMatch;
    if (m && m.finished) return modalFoolResult(m);
    if (m) return modalFoolTable(m);
    return modalFoolLobby();
  }

  function modalFoolLobby() {
    const prof = game.state.foolProfile;
    const selected = game.foolCharacter(prof.selectedOpponentId);
    const preview = game.foolRewardPreview(selected.id);
    const daily = game.foolEnsureDaily();
    const dailyChar = game.foolCharacter(daily.opponentID);
    const dailyRule = game.foolDailyRule(daily.rule);
    const dailyReward = game.foolDailyRewardPreview(daily);
    const dailyTimer = foolCountdownText(game.foolDailySecondsRemaining());
    const dailyHtml = daily.completed
      ? '<div class="panel fool-daily done">' +
          '<div class="row between"><span class="small amber-text">✓ ВЫЗОВ ДНЯ ПРОЙДЕН</span><span class="tiny muted">' + esc(daily.dateKey) + '</span></div>' +
          '<div class="tiny bone" style="margin-top:4px">Результат: победа · ' + esc(dailyChar.name) + ' · ' + esc(dailyRule.title.toLowerCase()) + '</div>' +
          '<div class="tiny muted" style="margin-top:4px">Новый вызов через: <span id="fool-daily-timer">' + dailyTimer + '</span></div>' +
        '</div>'
      : '<div class="panel amber fool-daily">' +
          '<div class="row between"><span class="small amber-text">📅 ВЫЗОВ ДНЯ</span><span class="tiny muted">' + esc(daily.dateKey) + '</span></div>' +
          '<div class="row" style="margin-top:6px;align-items:flex-start">' + foolPortraitHtml(daily.opponentID, 54) +
            '<div class="grow">' +
              '<div class="small bone">Соперник: ' + esc(dailyChar.name) + '</div>' +
              '<div class="tiny amber-text">' + dailyRule.icon + ' ' + esc(dailyRule.title) + '</div>' +
              '<div class="tiny muted">' + esc(dailyRule.desc) + '</div>' +
            '</div>' +
          '</div>' +
          '<div class="row between" style="margin-top:6px;gap:8px;flex-wrap:wrap">' +
            '<span class="small amber-text">Награда ×2: ' + esc(dailyReward.text) + '</span>' +
            (daily.result === 'lose' ? '<span class="tiny red-text">Прошлая попытка: поражение</span>' : '') +
          '</div>' +
          '<div class="tiny muted" style="margin-top:4px">Новый вызов через: <span id="fool-daily-timer">' + dailyTimer + '</span></div>' +
          '<button class="btn" style="margin-top:8px" data-act="fool-daily-start">ПРИНЯТЬ ВЫЗОВ</button>' +
        '</div>';
    const cards = DATA.FOOL_CHARACTERS.map((c) => {
      const sel = prof.selectedOpponentId === c.id;
      const rw = game.foolRewardPreview(c.id);
      const wins = (prof.winsByOpponent && prof.winsByOpponent[c.id]) || 0;
      return (
        '<button class="fool-char-card' + (sel ? ' selected' : '') + '" data-act="fool-char" data-id="' + c.id + '">' +
          '<div class="row">' + foolPortraitHtml(c.id, 58) +
            '<div class="grow">' +
              '<div class="small bone">' + esc(c.name) + '</div>' +
              '<div class="tiny amber-text">' + esc(c.title) + '</div>' +
              '<div class="tiny muted">' + esc(c.style.title.toUpperCase()) + '</div>' +
            '</div>' +
          '</div>' +
          '<div class="tiny muted fool-char-bio">' + esc(c.bio) + '</div>' +
          '<div class="tiny amber-text">Награда: ' + esc(rw.text) + '</div>' +
          (wins > 0 ? '<div class="tiny muted">Побед против: ' + wins + '</div>' : '') +
        '</button>'
      );
    }).join('');
    return (
      modalHead('ДУРАК') +
      '<div class="fool-lobby">' +
        '<div class="fool-stats">' +
          '<div class="fool-stat"><b>' + prof.wins + '</b><span>ПОБЕД</span></div>' +
          '<div class="fool-stat"><b class="red-text">' + prof.losses + '</b><span>ПОРАЖЕНИЙ</span></div>' +
          '<div class="fool-stat"><b class="amber-text">' + prof.streak + '</b><span>СЕРИЯ</span></div>' +
          '<div class="fool-stat"><b>' + prof.bestStreak + '</b><span>РЕКОРД</span></div>' +
        '</div>' +
        '<div class="panel">' +
          '<div class="small bone">ПРАВИЛА СТОЛА</div>' +
          '<div class="tiny muted" style="margin-top:4px;line-height:1.45">Козырь — нижняя карта колоды. Бей старшей картой той же масти или козырем. Подкидывай карты в масть стола — не больше шести на столе и не больше, чем карт у защищающегося. Переводи атаку картой того же достоинства, пока стол не побит. Кто первым остался без карт — победил. На каждый ход даётся 30 секунд.</div>' +
        '</div>' +
        dailyHtml +
        '<div class="fool-char-grid">' + cards + '</div>' +
        '<button class="btn" data-act="fool-start">СЕСТЬ ЗА СТОЛ · ' + esc(selected.name.toUpperCase()) + '</button>' +
        '<div class="tiny muted" style="text-align:center">Награда за победу: ' + esc(preview.text) + ' · серия побед повышает ставку</div>' +
      '</div>' +
      modalClose()
    );
  }

  function modalFoolTable(m) {
    const ch = game.foolCharacter(m.opponentID);
    const prof = game.state.foolProfile;
    const selectedId = ui.foolSelectedCardId;
    const validIds = game.foolValidCardIds();
    const canBeat = game.foolCanBeat(selectedId);
    const canAdd = game.foolCanAdd(selectedId);
    const canTransfer = game.foolCanTransfer(selectedId);
    const freshAnim = m.lastEventSeq !== ui._foolLastAnimSeq && m.lastEventAt && (Date.now() - m.lastEventAt < 700);
    ui._foolLastAnimSeq = m.lastEventSeq;
    const event = freshAnim ? (m.lastEvent || '') : '';
    const preview = game.foolMatchRewardPreview(m);
    const isDaily = !!m.isDailyChallenge;
    const dailyRule = isDaily ? game.foolDailyRule(m.dailyRule) : null;
    const noTrump = !!m.noTrump;

    const backs = [];
    const backCount = Math.min(8, Math.max(1, m.aiHand.length));
    for (let i = 0; i < backCount; i += 1) {
      const tilt = (i - (backCount - 1) / 2) * 3.4;
      const lift = Math.abs(i - (backCount - 1) / 2) * 1.4;
      backs.push(foolCardHtml(null, { back: true, cls: 'mini', attrs: 'style="transform:rotate(' + tilt.toFixed(1) + 'deg) translateY(' + lift.toFixed(1) + 'px)"' }));
    }
    const callouts = {
      deal: ['РАЗДАЧА', 'neutral'],
      attack: ['АТАКА', ''],
      aiAttack: ['СОПЕРНИК АТАКУЕТ', 'red'],
      beat: ['БИТО!', ''],
      aiBeat: ['СОПЕРНИК ПОБИЛ', ''],
      transfer: ['ПЕРЕВОД!', ''],
      take: ['ВЗЯЛ КАРТЫ', 'red'],
      aiTake: ['СОПЕРНИК ВЗЯЛ', ''],
      pass: ['ПАС', 'neutral'],
      aiPass: ['СОПЕРНИК ПАС', 'neutral'],
    };
    const calloutInfo = event && callouts[event] ? callouts[event] : null;
    const calloutHtml = calloutInfo
      ? '<div class="fool-callout' + (calloutInfo[1] ? ' ' + calloutInfo[1] : '') + '">' + calloutInfo[0] + '</div>'
      : '';
    const slots = m.table.map((slot) => {
      const attackCls = event && (event === 'attack' || event === 'aiAttack' || event === 'transfer') && m.lastEventCardId === slot.attack.id ? ' fool-anim-play' : '';
      const defenseCls = event && (event === 'beat' || event === 'aiBeat') && slot.defense && m.lastEventCardId === slot.defense.id ? ' fool-anim-beat' : '';
      return (
        '<div class="fool-slot">' +
          foolCardHtml(slot.attack, { cls: 'table-card' + attackCls }) +
          (slot.defense ? foolCardHtml(slot.defense, { cls: 'table-card defense' + defenseCls }) : '') +
        '</div>'
      );
    }).join('');
    const deckCount = m.deck.length;
    const deckBacks = deckCount > 0
      ? foolCardHtml(null, { back: true, cls: 'deck-back' }) + foolCardHtml(null, { back: true, cls: 'deck-back offset' })
      : '<div class="fool-deck-empty">—</div>';
    const trumpCard = noTrump
      ? '<div class="fool-trump-badge fool-no-trump">🚫</div>'
      : (deckCount > 0
        ? foolCardHtml(m.deck[deckCount - 1], { cls: 'trump-card' })
        : '<div class="fool-trump-badge" style="color:' + (m.trump === 'hearts' || m.trump === 'diamonds' ? 'var(--red-bright)' : 'var(--bone)') + '">' + foolSuitInfo(m.trump).glyph + '</div>');
    const remaining = game.foolRemainingSeconds();
    let turnChip = '';
    if (remaining !== null) {
      turnChip = '<span id="fool-timer" class="fool-timer' + (remaining <= 5 ? ' urgent' : '') + '">' + remaining + 'с</span>';
    } else {
      turnChip = '<span class="fool-thinking">⏳ Ходит соперник…</span>';
    }
    const handCards = m.playerHand.map((card) => {
      const isSelected = selectedId === card.id;
      const isValid = m.turnIsPlayer && validIds.has(card.id);
      const dim = m.turnIsPlayer && !isValid;
      let cls = '';
      if (isValid) cls += ' valid';
      if (isSelected) cls += ' selected';
      if (dim) cls += ' dim';
      if (event === 'deal') cls += ' fool-anim-deal';
      return foolCardHtml(card, {
        button: true,
        cls,
        attrs: 'data-act="fool-select" data-card="' + card.id + '"' + (!m.turnIsPlayer ? ' disabled' : ''),
      });
    }).join('');
    const btn = (act, label, enabled, extra) =>
      '<button class="btn small-btn ' + (extra || '') + '" data-act="' + act + '"' + (enabled ? '' : ' disabled') + '>' + label + '</button>';
    const actions = m.turnIsPlayer
      ? (m.attackerIsPlayer
          ? btn('fool-add', m.table.length ? 'ПОДКИНУТЬ' : 'ВЫЛОЖИТЬ КАРТУ', canAdd) +
            btn('fool-pass', 'ПАС', game.foolCanPass())
          : btn('fool-beat', 'БИТЬ', canBeat) +
            btn('fool-transfer', 'ПЕРЕВЕСТИ', canTransfer, 'fool-transfer-btn') +
            btn('fool-take', 'ВЗЯТЬ', game.foolCanTake()))
      : '<div class="fool-thinking wide">⏳ ' + esc(foolRoleText(m)) + '</div>';
    const opponentCls = event === 'aiTake' ? ' fool-anim-take' : '';
    const tableCls = event === 'pass' || event === 'aiPass' ? ' fool-anim-pass' : '';
    const handCls = event === 'take' ? ' fool-anim-take' : '';
    const speechCls = event ? ' fool-anim-speech' : '';
    const trumpCount = !m.noTrump ? m.playerHand.filter((c) => c.suit === m.trump).length : 0;
    const handHead =
      '<div class="fool-hand-head">' +
        '<span class="tiny muted">ТВОЯ РУКА · ' + m.playerHand.length + '</span>' +
        (trumpCount > 0 ? '<span class="tiny amber-text">' + foolSuitInfo(m.trump).glyph + ' козырей: ' + trumpCount + '</span>' : '') +
      '</div>';
    const title = isDaily
      ? 'ДУРАК · ВЫЗОВ ДНЯ · ' + esc(ch.name.toUpperCase())
      : 'ДУРАК · СОПЕРНИК: ' + esc(ch.name.toUpperCase());
    const trumpLabel = noTrump ? 'Без козырей' : ('Козырь ' + foolSuitInfo(m.trump).glyph);
    return (
      modalHead(title) +
      '<div class="fool-screen">' +
        (isDaily && dailyRule ? '<div class="tiny amber-text fool-daily-rule">ВЫЗОВ ДНЯ · ' + esc(dailyRule.title) + ' · НАГРАДА ×2</div>' : '') +
        '<div class="fool-opponent' + opponentCls + '">' +
          '<div class="row">' +
            foolPortraitHtml(ch.id, 62) +
            '<div class="grow">' +
              '<div class="row wrap"><span class="small bone">' + esc(ch.name) + '</span><span class="badge">' + esc(ch.style.title.toUpperCase()) + '</span></div>' +
              '<div class="tiny amber-text fool-speech' + speechCls + '">' + esc(m.opponentLine || (ch.greetings && ch.greetings[0]) || '') + '</div>' +
              '<div class="tiny muted">' + esc(ch.title) + '</div>' +
            '</div>' +
          '</div>' +
          '<div class="fool-opp-hand"><span class="tiny muted">КАРТЫ СОПЕРНИКА</span><span class="fool-backs">' + backs.join('') + '</span><span class="small amber-text">' + m.aiHand.length + '</span></div>' +
        '</div>' +
        '<div class="fool-board">' +
          '<div class="fool-table-zone' + tableCls + '">' +
            '<div class="fool-deck-row">' +
              '<div class="fool-deck"><div class="fool-deck-stack">' + deckBacks + '</div><div class="tiny muted">Колода: ' + deckCount + '</div></div>' +
              '<div class="fool-trump"><div class="fool-trump-card">' + trumpCard + '</div><div class="tiny amber-text">' + trumpLabel + '</div></div>' +
              '<div class="fool-turn">' + turnChip + '</div>' +
            '</div>' +
            '<div class="fool-table">' +
              (slots || '<div class="fool-table-empty"><span>ОТБОЙНАЯ ЗОНА</span><i>♠</i></div>') +
            '</div>' +
            calloutHtml +
          '</div>' +
          '<div class="fool-actions">' + actions + '</div>' +
        '</div>' +
        '<div class="fool-status">' +
          '<span>' + (m.turnIsPlayer ? '✋' : '💬') + '</span>' +
          '<div class="grow">' +
            '<b>' + esc(foolStatusText(m)) + '</b>' +
            (foolEventText(m) ? '<div class="tiny muted fool-event-line">ХОД: ' + esc(foolEventText(m)) + '</div>' : '') +
          '</div>' +
          '<span class="badge fool-role-chip">' + esc(foolRoleText(m)) + '</span>' +
        '</div>' +
        handHead +
        '<div class="fool-hand' + handCls + '">' + handCards + '</div>' +
        '<div class="fool-footer">' +
          '<span>🔥 Серия: ' + prof.streak + ' · рекорд ' + prof.bestStreak + '</span>' +
          '<span class="amber-text">Награда: ' + esc(preview.text) + '</span>' +
        '</div>' +
      '</div>' +
      modalClose()
    );
  }

  function modalFoolResult(m) {
    const ch = game.foolCharacter(m.opponentID);
    const won = m.playerWon === true;
    const prof = game.state.foolProfile;
    const rw = m.lastRewardText || game.foolRewardPreview(ch.id).text;
    const sparks = won
      ? '<div class="fool-result-burst" aria-hidden="true">' + Array.from({ length: 16 }, (_, i) =>
          '<i style="left:' + ((i * 37 + 11) % 96) + '%;animation-delay:' + ((i * 0.17) % 2.4).toFixed(2) + 's"></i>'
        ).join('') + '</div>'
      : '';
    return (
      modalHead(won ? 'ДУРАК · ПОБЕДА' : 'ДУРАК · ПОРАЖЕНИЕ') +
      '<div class="fool-result ' + (won ? 'win' : 'lose') + '">' +
        sparks +
        '<div class="fool-result-title ' + (won ? 'win' : 'lose') + '">' + (won ? 'ПОБЕДА' : 'ПОРАЖЕНИЕ') + '</div>' +
        foolPortraitHtml(ch.id, 96) +
        '<div class="small muted">' + esc(ch.name) + ' · ' + esc(ch.title) + '</div>' +
        '<div class="panel amber fool-speech" style="text-align:center">' + esc(m.opponentLine) + '</div>' +
        '<div class="panel" style="text-align:center">' +
          (m.isDailyChallenge
            ? '<div class="tiny amber-text" style="margin-bottom:5px">ВЫЗОВ ДНЯ · ' + esc(game.foolDailyRule(m.dailyRule).title) + ' · НАГРАДА ×2</div>'
            : '') +
          (won
            ? '<div class="small amber-text" style="font-size:12px">Награда: ' + esc(rw) + '</div>'
            : '<div class="small red-text">Серия побед прервана. Тьма ждёт реванша.</div>') +
          '<div class="row" style="justify-content:center;gap:14px;margin-top:6px">' +
            '<span class="tiny muted">Побед подряд: <b class="amber-text">' + prof.streak + '</b></span>' +
            '<span class="tiny muted">Побито карт: <b class="amber-text">' + (m.playerBeats || 0) + '</b></span>' +
          '</div>' +
          '<div class="tiny muted" style="margin-top:5px">Серия: ' + prof.streak + ' · рекорд: ' + prof.bestStreak + ' · побед: ' + prof.wins + ' · поражений: ' + prof.losses + '</div>' +
        '</div>' +
        '<button class="btn" data-act="fool-again">ЕЩЁ РАЗ</button>' +
        '<button class="btn panel-btn" data-act="fool-opponents">К СОПЕРНИКАМ</button>' +
      '</div>' +
      modalClose()
    );
  }

  function renderModalContent(m) {
    switch (m.kind) {
      case 'calendar': return modalCalendar();
      case 'omen': return modalOmen();
      case 'sacrifice': return modalSacrifice();
      case 'reliquary': return modalReliquary();
      case 'mediaStars': return modalMediaStars();
      case 'orders': return modalOrders();
      case 'legates': return modalLegates();
      case 'relics': return modalRelics();
      case 'missions': return modalMissions();
      case 'cathedrals': return modalCathedrals();
      case 'pilgrimage': return modalPilgrimage();
      case 'country': return modalCountry(m.id);
      case 'branch': return modalBranch(m.country, Number(m.city));
      case 'assign': return modalAssign(m.id);
      case 'target': return modalTarget(m.id);
      case 'abyssTree': return modalAbyssTree();
      case 'abyssTrials': return modalAbyssTrials();
      case 'stats': return modalStats();
      case 'sect': return modalSect();
      case 'characters': return modalCharacters();
      case 'crypt': return modalCrypt();
      case 'treasury': return modalTreasury();
      case 'market': return modalMarket();
      case 'alchemy': return modalAlchemy();
      case 'inquisition': return modalInquisition();
      case 'familiars': return modalFamiliars();
      case 'achievements': return modalAchievements();
      case 'chronicle': return modalChronicle();
      case 'prestige': return modalPrestige();
      case 'settings': return modalSettings();
      case 'finale': return modalFinale();
      case 'fool': return modalFool();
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

  function renderBeyondVisitModal() {
    const v = game.state.beyondVisit;
    if (!v) return '';
    return (
      modalHead('ТОТ, КТО ЗА ПРЕДЕЛАМИ') +
      '<div class="panel amber" style="text-align:center">' +
        '<div style="font-size:34px">👁</div>' +
        '<div class="small amber-text" style="letter-spacing:2px">ТОТ, КТО ЗА ПРЕДЕЛАМИ</div>' +
      '</div>' +
      '<div class="panel small bone" style="white-space:pre-line">' + esc(v.text) + '</div>' +
      '<div class="row">' +
        '<button class="btn small-btn flex-btn" data-act="beyond-visit" data-accept="1">ПРИНЯТЬ ЗНАК</button>' +
        '<button class="btn panel-btn small-btn flex-btn" data-act="beyond-visit" data-accept="0">ОТВЕРНУТЬСЯ</button>' +
      '</div>'
    );
  }

  function renderModal() {
    const root = document.getElementById('modal-root');
    if (!root) return;
    let content = '';
    if (game.offlineGain) content = renderOfflineModal();
    else if (game.state.beyondVisit) content = renderBeyondVisitModal();
    else if (game.state.pendingEvent) content = renderEventModal();
    else if (ui.raidOutcome) content = renderRaidOutcomeModal();
    else if (ui.modal) content = renderModalContent(ui.modal);
    if (!content) { root.innerHTML = ''; return; }
    const prev = root.querySelector('.modal');
    const prevScroll = prev ? prev.scrollTop : 0;
    const activeEl = document.activeElement;
    const activeId = activeEl && root.contains(activeEl) && activeEl.id ? activeEl.id : null;
    const selStart = activeId && typeof activeEl.selectionStart === 'number' ? activeEl.selectionStart : null;
    const selEnd = activeId && typeof activeEl.selectionEnd === 'number' ? activeEl.selectionEnd : null;
    root.innerHTML = '<div class="modal-backdrop"><div class="modal">' + content + '</div></div>';
    const box = root.querySelector('.modal');
    if (box && ui.modal && !game.offlineGain && !game.state.pendingEvent && !ui.raidOutcome) box.scrollTop = prevScroll;
    hydrateIcons(root);
    drawModalCanvases();
    if (activeId) {
      const restored = root.querySelector('#' + activeId);
      if (restored) {
        restored.focus();
        try {
          if (selStart !== null && typeof restored.setSelectionRange === 'function') {
            restored.setSelectionRange(selStart, selEnd);
          }
        } catch (e) { /* ignore */ }
      }
    }
  }

  // ======================================================================
  //  Отрисовка canvas
  // ======================================================================
  let altarFrameTime = 0;

  function drawAltarCanvas(t) {
    const canvas = document.getElementById('altar-canvas');
    if (!canvas) return;
    const ctx = canvas.getContext && canvas.getContext('2d');
    if (!ctx) return;
    const def = themeDef();
    const time = typeof t === 'number' ? t : altarFrameTime;
    const nowSec = (typeof performance !== 'undefined' ? performance.now() : Date.now()) / 1000;
    const tapAge = ui.lastAltarTap > 0 ? Math.max(0, nowSec - ui.lastAltarTap) : null;
    const tapValue = tapAge !== null && tapAge < 0.9 ? tapAge : null;
    if (window.DPAltars && typeof window.DPAltars.draw === 'function') {
      window.DPAltars.draw(ctx, def.id, def.palette, time);
      return;
    }
    const p = def.palette;
    const W = canvas.width || 270;
    const H = canvas.height || 260;
    ctx.clearRect(0, 0, W, H);
    ctx.fillStyle = '#020106';
    ctx.fillRect(0, 0, W, H);
    const grad = ctx.createRadialGradient(W / 2, H * 0.56, 8, W / 2, H * 0.56, W * 0.62);
    grad.addColorStop(0, p.glow + '55');
    grad.addColorStop(1, 'rgba(0,0,0,0)');
    ctx.fillStyle = grad;
    ctx.fillRect(0, 0, W, H);
    const cell = 10;
    const px = (x, y, w, h, color) => { ctx.fillStyle = color; ctx.fillRect(x * cell, y * cell, w * cell, h * cell); };
    px(2, 20, 23, 3, p.purple);
    px(1, 22, 25, 2, p.panelHi);
    px(7, 17, 13, 4, p.panelHi);
    px(7, 17, 13, 1, p.bone);
    px(6, 16, 15, 1, p.bone);
    px(7, 18, 13, 1, p.red);
    px(12, 18, 3, 3, p.red);
    px(13, 19, 1, 1, p.amber);
    px(4, 10, 2, 7, p.bone);
    px(21, 10, 2, 7, p.bone);
    px(4, 9, 2, 1, p.amber);
    px(21, 9, 2, 1, p.amberHi);
    px(12, 6, 3, 3, p.bone);
    px(11, 8, 5, 3, p.bone);
    px(12, 8, 1, 1, p.panel);
    px(14, 8, 1, 1, p.panel);
  }

  function drawWorldMap() {
    const canvas = document.getElementById('world-map-canvas');
    if (!canvas) return;
    const ctx = canvas.getContext && canvas.getContext('2d');
    if (!ctx) return;
    const p = themeDef().palette;
    const W = canvas.width || 640;
    const H = canvas.height || 360;
    const mask = DATA.WORLD_MASK;
    const rows = mask.length;
    const cols = mask[0].length;
    const cell = Math.max(4, Math.floor(W / cols));
    const ox = Math.floor((W - cols * cell) / 2);
    const oy = Math.floor((H - rows * cell) / 2);
    ctx.fillStyle = '#050b16';
    ctx.fillRect(0, 0, W, H);
    // блики на воде
    ctx.fillStyle = 'rgba(60, 110, 150, 0.28)';
    for (let y = 0; y < rows; y++) {
      for (let x = 0; x < cols; x++) {
        if (mask[y][x] === '#' || (x * 5 + y * 7) % 11 !== 0) continue;
        ctx.fillRect(ox + x * cell + Math.floor(cell / 2), oy + y * cell + Math.floor(cell / 2), Math.max(2, Math.floor(cell / 10)), Math.max(2, Math.floor(cell / 10)));
      }
    }
    // суша
    for (let y = 0; y < rows; y++) {
      const row = mask[y];
      for (let x = 0; x < row.length; x++) {
        if (row[x] !== '#') continue;
        const n = (x * 3 + y * 5) % 4;
        ctx.fillStyle = n === 0 ? '#22352a' : n === 1 ? '#1a2a22' : '#1e3026';
        ctx.fillRect(ox + x * cell, oy + y * cell, cell, cell);
      }
    }
    // страны под началом и под Пактом — метки в координатах их столиц
    for (const def of DATA.COUNTRIES) {
      const owned = game.countryOwned(def.id);
      const captured = game.isCountryCaptured(def.id);
      if (!owned && !captured) continue;
      const px = ox + ((def.lon + 180) / 360) * cols * cell;
      const py = oy + ((78 - def.lat) / 134) * rows * cell;
      ctx.beginPath();
      ctx.arc(px, py, captured ? Math.max(4, cell * 0.3) : Math.max(3, cell * 0.2), 0, Math.PI * 2);
      if (captured) {
        ctx.fillStyle = p.redBright;
        ctx.fill();
        ctx.strokeStyle = p.amberHi;
        ctx.lineWidth = Math.max(1.5, cell * 0.09);
        ctx.stroke();
      } else {
        ctx.fillStyle = p.amber;
        ctx.fill();
      }
    }
    // компас в правом верхнем углу
    ctx.fillStyle = p.amberHi;
    const cx = W - 28;
    const cy = 26;
    ctx.fillRect(cx - 1, cy - 10, 2, 20);
    ctx.fillRect(cx - 10, cy - 1, 20, 2);
    ctx.fillRect(cx - 5, cy - 5, 2, 2);
    ctx.fillRect(cx + 3, cy + 3, 2, 2);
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

  function drawBuildingGlyph(canvas) {
    const id = canvas.getAttribute('data-building');
    const def = DATA.BUILDING_BY_ID[id];
    if (!def || !def.glyph) return;
    const ctx = canvas.getContext && canvas.getContext('2d');
    if (!ctx) return;
    const p = themeDef().palette;
    const rows = def.glyph.length;
    const cols = def.glyph[0].length;
    const cell = Math.min(canvas.width / cols, canvas.height / rows);
    const ox = (canvas.width - cell * cols) / 2;
    const oy = (canvas.height - cell * rows) / 2;
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    const built = game.isBuildingBuilt(id);
    const active = !!game.state.buildingStartDates[id];
    ctx.fillStyle = built ? p.amberHi : active ? p.amber : p.dim;
    for (let y = 0; y < rows; y++) {
      for (let x = 0; x < def.glyph[y].length; x++) {
        if (def.glyph[y][x] === '#') ctx.fillRect(ox + x * cell, oy + y * cell, cell, cell);
      }
    }
  }

  function drawTargetGlyph(canvas) {
    const id = canvas.getAttribute('data-target-glyph');
    const def = DATA.RAID_TARGET_BY_ID[id];
    if (!def || !def.glyph) return;
    const ctx = canvas.getContext && canvas.getContext('2d');
    if (!ctx) return;
    const pal = def.palette || { primary: themeDef().palette.amber, secondary: themeDef().palette.purple };
    const rows = def.glyph.length;
    const cols = def.glyph[0].length;
    const cell = Math.min(canvas.width / cols, canvas.height / rows);
    const ox = (canvas.width - cell * cols) / 2;
    const oy = (canvas.height - cell * rows) / 2;
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    for (let y = 0; y < rows; y++) {
      const row = def.glyph[y];
      for (let x = 0; x < row.length; x++) {
        const ch = row[x];
        if (ch === '#') ctx.fillStyle = pal.primary;
        else if (ch === 'o') ctx.fillStyle = pal.secondary;
        else continue;
        ctx.fillRect(ox + x * cell, oy + y * cell, cell, cell);
      }
    }
  }

  function drawRaidScene() {
    const canvas = document.getElementById('raid-scene-canvas');
    if (!canvas) return;
    const ctx = canvas.getContext && canvas.getContext('2d');
    if (!ctx) return;
    const out = ui.raidOutcome;
    if (!out) return;
    const def = game.raidTargetDef(out.targetId);
    const pal = (def && def.palette) || { primary: themeDef().palette.amber, secondary: themeDef().palette.purple };
    const p = themeDef().palette;
    const W = canvas.width || 360;
    const H = canvas.height || 160;
    const cell = 8;
    ctx.clearRect(0, 0, W, H);
    ctx.fillStyle = '#05030a';
    ctx.fillRect(0, 0, W, H);
    // Задник: градиент в цвет цели
    const grad = ctx.createLinearGradient(0, 0, W, H);
    grad.addColorStop(0, p.bg);
    grad.addColorStop(1, pal.secondary);
    ctx.globalAlpha = 0.35;
    ctx.fillStyle = grad;
    ctx.fillRect(0, 0, W, H);
    ctx.globalAlpha = 1;
    const px = (x, y, w, h, color) => {
      ctx.fillStyle = color;
      ctx.fillRect(Math.round(x * cell), Math.round(y * cell), Math.max(1, Math.round(w * cell)), Math.max(1, Math.round(h * cell)));
    };
    // Земля
    px(0, 17, W / cell, 3, '#120b18');
    px(0, 17, W / cell, 0.4, pal.primary);
    // Алтарь слева (секта игрока)
    px(3, 13, 6, 4, p.panelHi);
    px(4.5, 11.5, 3, 1.5, p.bone);
    px(5.4, 9.8, 1.2, 1.7, p.amber);
    px(5.7, 9.3, 0.6, 0.8, p.amberHi);
    // Силуэт цели справа (крепость/эмблема)
    if (def && def.glyph) {
      const g = def.glyph;
      const ox = 32;
      const oy = 5;
      for (let y = 0; y < g.length; y++) {
        for (let x = 0; x < g[y].length; x++) {
          const ch = g[y][x];
          if (ch === '#') px(ox + x * 0.9, oy + y * 0.9, 0.86, 0.86, pal.primary);
          else if (ch === 'o') px(ox + x * 0.9, oy + y * 0.9, 0.86, 0.86, pal.secondary);
        }
      }
    }
    // Эффекты операции
    const op = out.opId;
    const success = out.success;
    const fxColor = success ? p.amberHi : p.redBright;
    if (op === 'arson' || op === 'crusade') {
      for (let i = 0; i < 8; i++) {
        const fx = 24 + i * 1.7;
        const fh = 1 + ((i * 7) % 3);
        px(fx, 15 - fh, 1.2, fh, i % 2 === 0 ? p.redBright : p.amber);
        px(fx + 0.3, 14.6 - fh, 0.6, 0.7, p.amberHi);
      }
    } else if (op === 'archives') {
      for (let i = 0; i < 5; i++) px(28 + i * 1.2, 14 - i * 0.7, 1.0, 0.8, i % 2 ? p.bone : p.dim);
      for (let i = 0; i < 4; i++) px(29 + i * 1.5, 10 - i * 0.5, 0.5, 0.5, p.amber);
    } else if (op === 'espionage' || op === 'exposure') {
      px(35, 7, 4, 2, p.bone);
      px(36.4, 7.4, 1.2, 1.2, p.redBright);
      px(24, 6, 1, 1, fxColor);
      px(28, 9, 1, 1, fxColor);
    } else if (op === 'bribe') {
      for (let i = 0; i < 6; i++) px(25 + i * 2.1, 8 + (i % 3) * 2, 1.1, 1.1, p.amberHi);
      px(30, 13, 2.2, 1.2, p.amber);
    } else if (op === 'relicTheft') {
      px(34, 13, 2.2, 1.8, p.bone);
      px(34.7, 13.5, 0.8, 0.8, p.redBright);
      px(27, 11, 1.1, 1.1, p.amberHi);
    } else {
      // Скрещённые клинки / удар
      for (let i = 0; i < 10; i++) {
        px(20 + i * 1.4, 14 - i * 1.1, 1.2, 0.7, fxColor);
        px(20 + i * 1.4, 15 - i * 0.4, 1.0, 0.5, p.bone);
      }
    }
    // Символ исхода
    if (success) px(12, 6, 2, 2, p.amberHi);
    else px(12, 6, 2, 2, p.redBright);
    // Рамка
    ctx.strokeStyle = pal.primary;
    ctx.lineWidth = 2;
    ctx.strokeRect(2, 2, W - 4, H - 4);
  }

  // Глобальный слой частиц темы (как на iOS)
  function drawParticlesCanvas(timeSec) {
    const canvas = document.getElementById('particles-canvas');
    if (!canvas) return;
    const ctx = canvas.getContext && canvas.getContext('2d');
    if (!ctx) return;
    const def = themeDef();
    const p = def.palette;
    const struct = DATA.THEME_STRUCTURE[def.id] || { particle: 'drops' };
    const W = canvas.width || 1280;
    const H = canvas.height || 720;
    ctx.clearRect(0, 0, W, H);
    const app = game.appearanceSettings();
    const reduce = app.reduceMotion || prefersReducedMotion();
    const t = reduce ? 0 : timeSec;
    const rnd = (i, salt) => {
      const v = Math.sin(i * 12.9898 + salt * 78.233) * 43758.5453;
      return v - Math.floor(v);
    };
    const wrap = (v, total) => { const m = v % total; return m < 0 ? m + total : m; };
    const kind = struct.particle;
    const count = kind === 'embers' ? 48 : kind === 'snow' ? 42 : 34;
    for (let i = 0; i < count; i++) {
      let x, y, radius, alpha, color;
      if (kind === 'drops') {
        const speed = 24 + rnd(i, 1) * 34;
        const span = H + 26;
        y = wrap(t * speed + rnd(i, 2) * span, span) - 13;
        x = rnd(i, 3) * W + Math.sin(t * (0.6 + rnd(i, 4) * 0.8) + i) * 5;
        const len = 3.5 + rnd(i, 5) * 3.5;
        alpha = 0.20 + rnd(i, 7) * 0.22;
        color = i % 4 === 0 ? p.red : p.redBright;
        ctx.globalAlpha = alpha;
        ctx.fillStyle = color;
        ctx.fillRect(x, y - len / 2, 1.6, len);
        ctx.globalAlpha = 1;
        continue;
      } else if (kind === 'snow') {
        const speed = 8 + rnd(i, 11) * 13;
        const span = H + 24;
        y = wrap(t * speed + rnd(i, 13) * span, span) - 12;
        x = wrap(rnd(i, 14) * (W + 40) - 20 + Math.sin(t * (0.35 + rnd(i, 15) * 0.45) + i * 1.7) * (8 + rnd(i, 16) * 10), W + 24) - 12;
        radius = 1.1 + rnd(i, 17) * 1.8;
        alpha = 0.18 + rnd(i, 18) * 0.26;
        color = i % 5 === 0 ? p.amberHi : p.bone;
      } else if (kind === 'pollen' || kind === 'garden') {
        const baseX = rnd(i, 21) * W, baseY = rnd(i, 22) * H;
        const speed = 4 + rnd(i, 23) * 7;
        x = baseX + Math.sin(t * (0.25 + rnd(i, 24) * 0.3) + i) * 26;
        y = wrap(baseY - t * speed, H + 16) - 8;
        radius = 1.2 + rnd(i, 26) * 1.5;
        alpha = 0.14 + 0.26 * (0.5 + 0.5 * Math.sin(t * (0.8 + rnd(i, 25) * 0.9) + i * 2.1));
        color = i % 3 === 0 ? p.amber : p.redBright;
      } else if (kind === 'dust') {
        const speed = 3 + rnd(i, 71) * 7;
        const span = H + 20;
        y = wrap(t * speed + rnd(i, 72) * span, span) - 10;
        x = rnd(i, 73) * (W + 30) - 15 + Math.sin(t * (0.3 + rnd(i, 74) * 0.4) + i) * 14;
        radius = 1.0 + rnd(i, 76) * 1.8;
        alpha = 0.12 + 0.28 * (0.5 + 0.5 * Math.sin(t * (0.7 + rnd(i, 75) * 0.9) + i * 1.9));
        color = i % 4 === 0 ? p.amberHi : p.amber;
      } else if (kind === 'motes') {
        const speed = 5 + rnd(i, 81) * 8;
        const span = H + 22;
        const rising = i % 2 === 0;
        const raw = t * speed + rnd(i, 82) * span;
        y = rising ? (H + 11 - wrap(raw, span)) : (wrap(raw, span) - 11);
        x = rnd(i, 83) * (W + 24) - 12 + Math.sin(t * (0.4 + rnd(i, 84) * 0.5) + i) * 12;
        radius = 1.2 + rnd(i, 86) * 1.8;
        alpha = 0.12 + 0.3 * (0.5 + 0.5 * Math.sin(t * (0.8 + rnd(i, 85) * 1.1) + i * 2.3));
        color = i % 3 === 0 ? p.bone : p.redBright;
      } else if (kind === 'embers') {
        const speed = 24 + rnd(i, 31) * 44;
        const span = H + 34;
        const rise = wrap(t * speed + rnd(i, 32) * span, span);
        y = H + 12 - rise;
        x = rnd(i, 33) * W + Math.sin(t * (0.7 + rnd(i, 34) * 0.8) + i) * 11;
        radius = 1.1 + rnd(i, 36) * 2.0;
        alpha = (0.16 + 0.38 * (0.55 + 0.45 * Math.sin(t * (3 + rnd(i, 35) * 4) + i * 2.3))) * (0.3 + 0.7 * (1 - rise / span));
        color = i % 3 === 0 ? p.amberHi : i % 3 === 1 ? p.amber : p.redBright;
      } else if (kind === 'abyss') {
        const speed = 4 + rnd(i, 91) * 8;
        const span = H + 26;
        y = wrap(t * speed + rnd(i, 92) * span, span) - 13;
        x = rnd(i, 93) * W + Math.sin(t * (0.4 + rnd(i, 94)) + i) * 16;
        radius = 1.2 + rnd(i, 95) * 2.2;
        alpha = 0.10 + 0.24 * (0.5 + 0.5 * Math.sin(t * (0.7 + rnd(i, 96)) + i));
        color = i % 4 === 0 ? p.amberHi : '#9461cc';
      } else { // bubbles
        const speed = 12 + rnd(i, 101) * 22;
        const span = H + 28;
        y = H + 14 - wrap(t * speed + rnd(i, 102) * span, span);
        x = rnd(i, 103) * W + Math.sin(t * (0.8 + rnd(i, 104)) + i) * 9;
        radius = 1.5 + rnd(i, 105) * 2.5;
        alpha = 0.12 + rnd(i, 106) * 0.22;
        color = i % 4 === 0 ? p.amberHi : '#7fe4ea';
      }
      ctx.globalAlpha = alpha;
      ctx.fillStyle = color;
      ctx.beginPath();
      ctx.arc(x, y, radius, 0, Math.PI * 2);
      ctx.fill();
      ctx.globalAlpha = 1;
    }
    if (game.beyondDistortionActive && game.state.beyondDistortionKind === 'eye') {
      drawBeyondEyeOnParticles(ctx, W, H, t);
    }
  }

  function drawBeyondEyeOnParticles(ctx, W, H, t) {
    const cx = W * (0.72 + 0.06 * Math.sin(t * 0.9));
    const cy = H * (0.34 + 0.05 * Math.cos(t * 0.7));
    const pulse = 0.18 + 0.10 * (0.5 + 0.5 * Math.sin(t * 3.1));
    const ew = 96;
    const eh = 48;
    ctx.save();
    ctx.globalAlpha = pulse;
    ctx.fillStyle = '#e9dcc8';
    ctx.beginPath();
    ctx.ellipse(cx, cy, ew / 2, eh / 2, 0, 0, Math.PI * 2);
    ctx.fill();
    ctx.globalAlpha = Math.min(1, pulse + 0.22);
    ctx.fillStyle = '#faad2e';
    ctx.beginPath();
    ctx.arc(cx, cy, 17, 0, Math.PI * 2);
    ctx.fill();
    ctx.globalAlpha = 0.9;
    ctx.fillStyle = '#05030a';
    ctx.beginPath();
    ctx.arc(cx, cy, 7, 0, Math.PI * 2);
    ctx.fill();
    ctx.restore();
  }

  function drawCanvases() {
    if (ui.tab === 'temple') drawAltarCanvas();
    if (ui.tab === 'sect') {
      document.querySelectorAll('canvas[data-person-kind]').forEach((canvas) => {
        const ctx = canvas.getContext && canvas.getContext('2d');
        if (ctx && window.DPCharacters) {
          ctx.fillStyle = '#120b17';
          ctx.fillRect(0, 0, canvas.width, canvas.height);
          window.DPCharacters.draw(ctx, canvas.getAttribute('data-person-kind'), canvas.width, canvas.height,
            Number(canvas.getAttribute('data-hue')) || 0, Number(canvas.getAttribute('data-overlay')) || 0);
        }
      });
    }
    if (ui.tab === 'world') drawWorldMap();
    if (ui.tab === 'buildings') {
      document.querySelectorAll('canvas[data-building]').forEach(drawBuildingGlyph);
    }
    if (ui.tab === 'raids') {
      document.querySelectorAll('canvas[data-target-glyph]').forEach(drawTargetGlyph);
    }
  }

  function drawOrderGlyph(canvas) {
    const id = canvas.getAttribute('data-order');
    const def = DATA.ORDER_BY_ID[id];
    if (!def || !def.glyph) return;
    const ctx = canvas.getContext && canvas.getContext('2d');
    if (!ctx) return;
    const p = themeDef().palette;
    const tint = id === 'inquisitors' ? p.redBright : id === 'missionaries' ? p.amber : p.amberHi;
    const rows = def.glyph.length;
    const cols = def.glyph[0].length;
    const cell = Math.min(canvas.width / cols, canvas.height / rows);
    const ox = (canvas.width - cell * cols) / 2;
    const oy = (canvas.height - cell * rows) / 2;
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    for (let y = 0; y < rows; y++) {
      for (let x = 0; x < def.glyph[y].length; x++) {
        const ch = def.glyph[y][x];
        if (ch === '#') ctx.fillStyle = tint;
        else if (ch === 'b') ctx.fillStyle = p.amberHi;
        else continue;
        ctx.fillRect(ox + x * cell, oy + y * cell, cell, cell);
      }
    }
  }

  function drawCathedralGlyph(canvas) {
    const countryID = canvas.getAttribute('data-cathedral');
    const def = DATA.CATHEDRAL_BY_ID[countryID];
    if (!def) return;
    const ctx = canvas.getContext && canvas.getContext('2d');
    if (!ctx) return;
    const p = themeDef().palette;
    const glyph = DATA.CATHEDRAL_GLYPH;
    const rows = glyph.length;
    const cols = glyph[0].length;
    const cell = Math.min(canvas.width / cols, canvas.height / rows);
    const ox = (canvas.width - cell * cols) / 2;
    const oy = (canvas.height - cell * rows) / 2;
    const stage = game.cathedralStage(countryID);
    const built = game.isCathedralBuilt(countryID);
    const progress = clamp(stage / def.stages, 0, 1);
    const filledRows = Math.round(progress * rows);
    const cutoff = rows - filledRows;
    const accent = built ? p.amberHi : def.effect === 'income' ? p.amberHi
      : def.effect === 'raidPower' ? p.redBright : p.amber;
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    for (let y = 0; y < rows; y++) {
      for (let x = 0; x < glyph[y].length; x++) {
        if (glyph[y][x] !== '#') continue;
        ctx.globalAlpha = y >= cutoff ? 1 : 0.32;
        ctx.fillStyle = y >= cutoff ? accent : p.dim;
        ctx.fillRect(ox + x * cell, oy + y * cell, cell, cell);
      }
    }
    ctx.globalAlpha = 1;
  }

  function drawPilgrimageScheme() {
    const canvas = document.getElementById('pilgrimage-canvas');
    if (!canvas) return;
    const ctx = canvas.getContext && canvas.getContext('2d');
    if (!ctx) return;
    const p = themeDef().palette;
    const nodes = game.builtCathedralCountries();
    const activeRoutes = new Set(Object.keys(game.state.pilgrimages || {}));
    const W = canvas.width || 640;
    const H = canvas.height || 100;
    ctx.clearRect(0, 0, W, H);
    const count = nodes.length;
    if (!count) return;
    const cols = Math.max(1, Math.min(4, count));
    const colW = W / cols;
    const center = (index) => {
      const row = Math.floor(index / cols);
      const colInRow = index % cols;
      const col = row % 2 === 0 ? colInRow : cols - 1 - colInRow;
      return { x: colW * (col + 0.5), y: 26 + row * 76 };
    };
    // Пунктирные линии между соседними соборами
    for (let i = 0; i < count - 1; i++) {
      const a = center(i);
      const b = center(i + 1);
      const active = activeRoutes.has(nodes[i] + '|' + nodes[i + 1]);
      const color = active ? p.amberHi : p.purple;
      const dx = b.x - a.x;
      const dy = b.y - a.y;
      const dist = Math.max(1, Math.hypot(dx, dy));
      for (let t = 0; t <= dist; t += 9) {
        ctx.globalAlpha = active ? 0.95 : 0.65;
        ctx.fillStyle = color;
        ctx.fillRect(a.x + dx * (t / dist) - 1.5, a.y + dy * (t / dist) - 1.5, 3, 3);
      }
      ctx.globalAlpha = 1;
    }
    // Квадраты-соборы с пиксельным силуэтом
    const glyph = ['..#..', '.###.', '#####', '##.##', '#####'];
    for (let index = 0; index < count; index++) {
      const c = center(index);
      const x = c.x - 22;
      const y = c.y - 22;
      ctx.fillStyle = p.panelHi;
      ctx.fillRect(x, y, 44, 44);
      ctx.strokeStyle = p.amber;
      ctx.lineWidth = 2;
      ctx.strokeRect(x + 1, y + 1, 42, 42);
      const cell = 3;
      const ox = c.x - 5 * cell / 2;
      const oy = c.y - 5 * cell / 2;
      ctx.fillStyle = p.bone;
      for (let gy = 0; gy < glyph.length; gy++) {
        for (let gx = 0; gx < glyph[gy].length; gx++) {
          if (glyph[gy][gx] === '#') ctx.fillRect(ox + gx * cell, oy + gy * cell, cell, cell);
        }
      }
    }
  }

  function drawSacrificeAltar() {
    const canvas = document.getElementById('sacrifice-altar-canvas');
    if (!canvas) return;
    const ctx = canvas.getContext && canvas.getContext('2d');
    if (!ctx) return;
    const p = themeDef().palette;
    const glyph = [
      '.....................',
      '.........aaa.........',
      '..........b..........',
      '........bbbbb........',
      '..........b..........',
      '..........b..........',
      '.aaa.....aaa.....aaa.',
      '.ara.....ara.....ara.',
      '.aaa....bbbbb....aaa.',
      '.sssssssssssssssssss.',
      '.###################.',
      '..#################..',
      '..#sss###rrr###sss#..',
      '..#rrr#########rrr#..',
      '..#################..',
    ];
    const rows = glyph.length;
    const cols = glyph[0].length;
    const cell = Math.min(canvas.width / cols, canvas.height / rows);
    const ox = (canvas.width - cell * cols) / 2;
    const oy = (canvas.height - cell * rows) / 2;
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    for (let y = 0; y < rows; y++) {
      for (let x = 0; x < glyph[y].length; x++) {
        const ch = glyph[y][x];
        if (ch === '.') continue;
        if (ch === '#') ctx.fillStyle = p.panelHi;
        else if (ch === 's' || ch === 'b') ctx.fillStyle = p.bone;
        else if (ch === 'r') ctx.fillStyle = p.redBright;
        else if (ch === 'a') ctx.fillStyle = p.amberHi;
        else continue;
        ctx.fillRect(Math.round(ox + x * cell), Math.round(oy + y * cell), Math.ceil(cell), Math.ceil(cell));
      }
    }
  }

  function drawFoolPortrait(canvas) {
    const id = canvas.getAttribute('data-fool-portrait');
    const ch = DATA.FOOL_CHARACTER_BY_ID && DATA.FOOL_CHARACTER_BY_ID[id];
    if (!ch) return;
    const ctx = canvas.getContext && canvas.getContext('2d');
    if (!ctx) return;
    ctx.fillStyle = '#120b17';
    ctx.fillRect(0, 0, canvas.width, canvas.height);
    if (window.DPCharacters) {
      const skin = game.durakSkin(id);
      window.DPCharacters.draw(ctx, window.DPCharacters.foolKind(id), canvas.width, canvas.height,
        skin.hue || 0, skin.overlay || 0);
      return;
    }
    const p = themeDef().palette;
    const colors = { s: p.bone, h: p.purple, c: p.red, a: p.amberHi, e: p.bg, w: '#ffffff' };
    const grid = ch.portrait || [];
    const rows = grid.length;
    const cols = grid.reduce((m, r) => Math.max(m, r.length), 0) || 9;
    const cell = Math.min(canvas.width / cols, canvas.height / rows);
    const ox = (canvas.width - cell * cols) / 2;
    const oy = (canvas.height - cell * rows) / 2;
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    ctx.fillStyle = 'rgba(0,0,0,0.38)';
    ctx.fillRect(0, 0, canvas.width, canvas.height);
    for (let y = 0; y < rows; y += 1) {
      for (let x = 0; x < grid[y].length; x += 1) {
        const color = colors[grid[y][x]];
        if (!color) continue;
        ctx.fillStyle = color;
        ctx.fillRect(Math.floor(ox + x * cell), Math.floor(oy + y * cell), Math.ceil(cell) + 0.5, Math.ceil(cell) + 0.5);
      }
    }
  }

  function drawModalCanvases() {
    const root = document.getElementById('modal-root');
    if (!root) return;
    root.querySelectorAll('canvas[data-fool-portrait]').forEach(drawFoolPortrait);
    root.querySelectorAll('canvas[data-shrine]').forEach(drawShrineCanvas);
    root.querySelectorAll('canvas[data-target-glyph]').forEach(drawTargetGlyph);
    root.querySelectorAll('canvas[data-cathedral]').forEach(drawCathedralGlyph);
    root.querySelectorAll('canvas[data-order]').forEach(drawOrderGlyph);
    if (root.querySelector('#raid-scene-canvas')) drawRaidScene();
    if (root.querySelector('#pilgrimage-canvas')) drawPilgrimageScheme();
    if (root.querySelector('#sacrifice-altar-canvas')) drawSacrificeAltar();
  }

  // ======================================================================
  //  Рендер и действия
  // ======================================================================
  function renderTab() {
    switch (ui.tab) {
      case 'temple': return viewTemple();
      case 'disciples': return viewDisciples();
      case 'sect': return viewSect();
      case 'buildings': return viewBuildings();
      case 'rituals': return viewRituals();
      case 'world': return viewWorld();
      case 'raids': return viewRaids();
      case 'more': return viewMore();
      default: return viewTemple();
    }
  }

  function renderRewardBanner() {
    const app = document.getElementById('app');
    if (!app) return;
    let root = document.getElementById('reward-banner-root');
    if (!root) {
      root = document.createElement('div');
      root.id = 'reward-banner-root';
      root.className = 'reward-banner-root';
      app.appendChild(root);
    }
    const offers = (game.state && game.state.rewardOffers) || [];
    const offer = offers[0];
    if (!offer) { root.innerHTML = ''; return; }
    const count = offers.length;
    const icons = { influence: '🔥', usdt: '💵', followers: '👥', relic: '📦', tapBoost: '🔥', incomeBoost: '📈', sectFaith: '❤️', elixir: '⚗' };
    root.innerHTML =
      '<div class="reward-banner">' +
        '<div class="row">' +
          '<span style="font-size:20px">' + (icons[offer.kind] || '🎁') + '</span>' +
          '<div class="grow"><div class="small amber-text">' + esc(game.rewardOfferTitle(offer).toUpperCase()) + (count > 1 ? ' +' + (count - 1) : '') + '</div>' +
          '<div class="tiny bone">' + esc(game.rewardOfferDetail(offer)) + '</div></div>' +
        '</div>' +
        '<button class="btn small-btn" data-act="claim-reward" data-id="' + esc(offer.id) + '">ЗАБРАТЬ</button>' +
      '</div>';
  }

  function render() {
    applyTheme();
    const tabChanged = ui._renderedTab !== ui.tab;
    game.refreshBadges();
    const overlay = document.getElementById('beyond-overlay');
    if (overlay) {
      const active = game.beyondDistortionActive;
      const kind = active ? (game.state.beyondDistortionKind || '') : '';
      overlay.className = 'beyond-overlay' + (active && kind === 'flicker' ? ' flicker active' : '');
    }
    renderTopbar();
    renderTabs();
    const scroll = document.getElementById('scroll');
    if (!scroll) return;
    const prev = scroll.scrollTop;
    scroll.innerHTML = '<div class="tab-view' + (tabChanged ? ' tab-enter' : '') + '">' + renderTab() + '</div>';
    scroll.scrollTop = tabChanged ? 0 : prev;
    ui._renderedTab = ui.tab;
    hydrateIcons(scroll);
    drawCanvases();
    renderModal();
    renderRewardBanner();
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
      const now = audioCtx.currentTime;
      gain.gain.setValueAtTime(0.0001, now);
      gain.gain.linearRampToValueAtTime(volume || 0.03, now + 0.005);
      gain.gain.exponentialRampToValueAtTime(0.0001, now + duration);
      osc.connect(gain).connect(audioCtx.destination);
      osc.start(now);
      osc.stop(now + duration);
    } catch (e) { /* звук не критичен */ }
  }
  function soundTap() { playTone(160, 0.05, 'sine', 0.018); }
  function soundBell() { playTone(190, 0.11, 'sine', 0.026); }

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
    ui.lastAltarTap = (typeof performance !== 'undefined' ? performance.now() : Date.now()) / 1000;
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
        if (ui.raidOutcome) {
          ui.raidOutcome = null;
          render();
        } else if (ui.modal && !game.offlineGain && !game.state.pendingEvent) {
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
          ui.raidOutcome = null;
          render();
        }
        break;
      case 'tap':
        handleTap(e);
        break;
      case 'upgrade-cat':
        ui.upgradeCat = el.dataset.cat;
        game.acknowledgeBadge('disciples.cat.' + ui.upgradeCat);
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
      case 'claim-reward':
        if (game.claimRewardOffer(el.dataset.id)) { soundBell(); toast('Награда получена'); render(); }
        break;
      case 'alchemy-start': {
        const elixirId = el.dataset.id;
        const alchemySlot = Number(el.dataset.slot);
        if (game.startAlchemy(elixirId, alchemySlot)) { soundTap(); toast('Варка начата'); render(); }
        break;
      }
      case 'alchemy-unlock':
        if (game.unlockAlchemySecondSlot()) { soundBell(); toast('Второй слот открыт'); render(); }
        break;
      case 'person-stage':
        if (game.trainPersonStage(el.dataset.id)) { soundTap(); toast('Ступень повышена'); render(); }
        break;
      case 'person-skill':
        if (game.trainPersonSkill(el.dataset.id)) { soundTap(); toast('Навык освоен'); render(); }
        break;
      case 'person-skin':
        if (game.setPersonSkin(el.dataset.id, el.dataset.skin)) { soundTap(); render(); }
        break;
      case 'assign-start':
        if (game.startAssignment(el.dataset.kind, el.dataset.person, Number(el.dataset.hours))) {
          soundTap();
          toast('Человек отправлен на поручение');
          ui.modal = null;
          render();
        }
        break;
      case 'select-leader':
        if (game.setLeader(el.dataset.id, null)) { soundBell(); toast('Покровитель выбран'); render(); }
        break;
      case 'leader-skin':
        if (game.setLeader(el.dataset.id, el.dataset.skin)) { soundTap(); render(); }
        break;
      case 'durak-skin':
        if (game.setDurakSkin(el.dataset.id, el.dataset.skin)) { soundTap(); render(); }
        break;
      case 'buy-order': {
        const id = el.dataset.id;
        if (game.buyOrder(id)) { soundTap(); toast('Орден укреплён'); render(); }
        break;
      }
      case 'hire-legate':
        if (game.hireLegate()) { soundBell(); toast('Легат нанят'); render(); }
        break;
      case 'assign-legate':
        if (game.assignLegate(el.dataset.country)) { soundTap(); toast('Легат назначен'); render(); }
        break;
      case 'recall-legate':
        if (game.recallLegate(el.dataset.country)) { soundTap(); toast('Легат отозван'); render(); }
        break;
      case 'start-building':
        if (game.startBuilding(el.dataset.id)) { soundTap(); toast('Начата стройка'); render(); }
        break;
      case 'build-cathedral': {
        const countryID = el.dataset.country;
        if (game.buildCathedral(countryID)) {
          if (game.isCathedralBuilt(countryID)) {
            soundBell();
            toast('Великий собор возведён');
          } else {
            soundTap();
            toast('Стадия собора построена');
          }
          render();
        }
        break;
      }
      case 'start-pilgrimage': {
        const routeId = el.dataset.route;
        const route = game.pilgrimageRoutes().find((r) => r.id === routeId);
        if (route && game.startPilgrimage(route)) {
          soundTap();
          toast('Паломники отправились в путь');
          render();
        }
        break;
      }
      case 'upgrade-branch-structure':
        if (game.upgradeBranchStructure(el.dataset.country, Number(el.dataset.city), el.dataset.structure)) { soundTap(); render(); }
        break;
      case 'send-dossier-agent':
        if (game.sendDossierAgent(el.dataset.target)) { soundTap(); toast('Осведомитель отправлен'); render(); }
        break;
      case 'remove-curse': {
        const targetId = el.dataset.target;
        const withTrophies = el.dataset.pay === 'trophy';
        if (game.removeSectCurse(targetId, withTrophies)) { soundBell(); toast('Проклятие снято'); render(); }
        break;
      }
      case 'sacrifice-gift': {
        const id = el.dataset.id;
        if (DATA.SACRIFICE_BY_ID[id]) {
          if (!ui.sacrificeGifts || typeof ui.sacrificeGifts !== 'object') ui.sacrificeGifts = {};
          ui.sacrificeGifts[id] = el.dataset.gift === 'permanent' ? 'permanent' : 'temporary';
          render();
        }
        break;
      }
      case 'beyond-frequency': {
        if (game.setBeyondFrequency(el.dataset.value)) { soundTap(); render(); }
        break;
      }
      case 'beyond-visit': {
        if (game.resolveBeyondVisit(el.dataset.accept === '1')) { soundBell(); render(); }
        break;
      }
      case 'offer-sacrifice': {
        const id = el.dataset.id;
        const gift = (ui.sacrificeGifts && ui.sacrificeGifts[id]) === 'permanent' ? 'permanent' : 'temporary';
        if (game.offerSacrifice(id, gift)) {
          soundBell();
          toast('Дар получен');
          render();
        }
        break;
      }
      case 'close-raid-outcome': {
        const targetId = el.dataset.target;
        ui.raidOutcome = null;
        if (targetId && game.raidTargetDef(targetId)) ui.modal = { kind: 'target', id: targetId };
        render();
        break;
      }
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
        ui.modal = { kind: el.dataset.modal, id: el.dataset.id || null, country: el.dataset.country || null, city: el.dataset.city || null };
        ui.raidOutcome = null;
        ui.resetConfirm = false;
        ui.rebirthConfirm = false;
        if (ui.modal.kind === 'fool') {
          ui.foolSelectedCardId = null;
          ui._foolLastAnimSeq = game.state.foolMatch ? game.state.foolMatch.lastEventSeq : 0;
          game.foolResume();
        }
        ackModalBadge(ui.modal);
        render();
        break;
      case 'fool-char':
        game.foolSetOpponent(el.dataset.id);
        ui.foolSelectedCardId = null;
        render();
        break;
      case 'fool-start':
        ui.foolSelectedCardId = null;
        if (game.foolStartMatch(game.state.foolProfile.selectedOpponentId)) { soundTap(); render(); }
        break;
      case 'fool-again': {
        ui.foolSelectedCardId = null;
        const fm = game.state.foolMatch;
        const canRetryDaily = fm && fm.isDailyChallenge && !fm.playerWon && game.state.foolDaily && !game.state.foolDaily.completed;
        if (canRetryDaily) {
          if (game.foolStartDailyChallenge()) { soundTap(); render(); }
        } else if (fm && game.foolStartMatch(fm.opponentID)) {
          soundTap();
          render();
        }
        break;
      }
      case 'fool-daily-start':
        ui.foolSelectedCardId = null;
        if (game.foolStartDailyChallenge()) { soundTap(); render(); }
        break;
      case 'fool-opponents':
        ui.foolSelectedCardId = null;
        game.foolClearFinishedMatch();
        render();
        break;
      case 'fool-select': {
        const cardId = el.dataset.card;
        if (ui.foolSelectedCardId === cardId) {
          const fm = game.state.foolMatch;
          let acted = false;
          if (fm && fm.turnIsPlayer) {
            if (fm.attackerIsPlayer) acted = game.foolPlayerAdd(cardId);
            else if (game.foolCanBeat(cardId)) acted = game.foolPlayerBeat(cardId);
            else if (game.foolCanTransfer(cardId)) acted = game.foolPlayerTransfer(cardId);
          }
          if (acted) {
            soundTap();
            ui.foolSelectedCardId = null;
            render();
            break;
          }
        }
        ui.foolSelectedCardId = ui.foolSelectedCardId === cardId ? null : cardId;
        render();
        break;
      }
      case 'fool-beat':
        if (game.foolPlayerBeat(ui.foolSelectedCardId)) { soundBell(); ui.foolSelectedCardId = null; render(); }
        break;
      case 'fool-add':
        if (game.foolPlayerAdd(ui.foolSelectedCardId)) { soundTap(); ui.foolSelectedCardId = null; render(); }
        break;
      case 'fool-transfer':
        if (game.foolPlayerTransfer(ui.foolSelectedCardId)) { soundBell(); ui.foolSelectedCardId = null; render(); }
        break;
      case 'fool-take':
        if (game.foolPlayerTake()) { soundTap(); ui.foolSelectedCardId = null; render(); }
        break;
      case 'fool-pass':
        if (game.foolPlayerPass()) { soundTap(); ui.foolSelectedCardId = null; render(); }
        break;
      case 'close-modal':
        ui.modal = null;
        ui.raidOutcome = null;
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
          ui.raidOutcome = out;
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
      case 'ach-category':
        ui.achievementsCategory = el.dataset.cat || 'all';
        render();
        break;
      case 'ach-filter':
        ui.achievementsFilter = el.dataset.filter || 'all';
        render();
        break;
      case 'claim-category-reward':
        if (game.claimAchievementCategoryReward(el.dataset.cat)) { soundBell(); toast('Награда категории получена'); render(); }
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
      case 'display-mode': {
        const mode = el.dataset.mode;
        if (mode !== 'window' && mode !== 'borderless') break;
        displayApply({ mode }, { notify: false });
        render();
        break;
      }
      case 'display-aspect': {
        const aspect = el.dataset.aspect;
        if (!ASPECT_RATIOS[aspect]) break;
        const best = bestModeForAspect(aspect);
        displayApply({ aspect, width: best.width, height: best.height }, { notify: false });
        render();
        break;
      }
      case 'display-apply':
        displayApply({}, { notify: true });
        break;
      case 'display-rescan':
        rescanDisplayModes(true);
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
      case 'toggle-appearance': {
        const key = el.dataset.key;
        const cur = game.appearanceSettings();
        if (['buttonGlow', 'borderGlow', 'crtEffect', 'reduceMotion'].includes(key)) {
          game.setAppearance(key, !cur[key]);
          applyAppearance();
          render();
        }
        break;
      }
      case 'toggle-compact': {
        const cur = game.interfaceSettings();
        game.setCompactUI(!cur.compact);
        applyInterfaceScale();
        render();
        break;
      }
      case 'reset-ui-scale':
        game.resetInterfaceScale();
        applyInterfaceScale();
        render();
        break;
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

  function onChange(e) {
    const target = e.target;
    if (!target || target.id !== 'display-resolution') return;
    const parts = String(target.value || '').split('x');
    const w = Math.round(Number(parts[0]));
    const h = Math.round(Number(parts[1]));
    if (!Number.isFinite(w) || !Number.isFinite(h)) return;
    const patch = { width: w, height: h };
    const autoAspect = aspectFromSize(w, h);
    if (autoAspect) patch.aspect = autoAspect;
    displayApply(patch, { notify: false });
    render();
  }

  function onInput(e) {
    const target = e.target;
    if (!target) return;
    if (target.id === 'achievements-search') {
      ui.achievementsSearch = target.value || '';
      render();
      return;
    }
    const appearanceKey = target.dataset ? target.dataset.appearance : null;
    if (appearanceKey && ['backgroundAnimations', 'particles', 'cardSpeed'].includes(appearanceKey)) {
      const value = clamp(Number(target.value) / 100, 0, 1);
      game.setAppearance(appearanceKey, value);
      applyAppearance();
      const label = document.getElementById('appearance-val-' + appearanceKey);
      if (label) label.textContent = Math.round(value * 100) + '%';
      return;
    }
    const interfaceKey = target.dataset ? target.dataset.interface : null;
    if (interfaceKey === 'scale') {
      const value = clamp(Number(target.value) / 100, 0.85, 1.30);
      game.setInterfaceScale(value);
      applyInterfaceScale();
      const label = document.getElementById('interface-scale-val');
      if (label) label.textContent = Math.round(value * 100) + '%';
    }
  }

  function startAltarAnimation() {
    if (typeof window.requestAnimationFrame !== 'function') return;
    let last = 0;
    const loop = (ts) => {
      const stamp = typeof ts === 'number' ? ts : Date.now();
      if (stamp - last >= 32) {
        last = stamp;
        const modalOpen = !!(ui.modal || ui.raidOutcome || game.offlineGain || game.state.pendingEvent);
        if (ui.tab === 'temple' && !modalOpen) {
          altarFrameTime = stamp / 1000;
          drawAltarCanvas(altarFrameTime);
        }
        const app = game.appearanceSettings();
        if (app.particles > 0.001) {
          sizeParticleCanvas();
          drawParticlesCanvas(stamp / 1000);
        }
      }
      window.requestAnimationFrame(loop);
    };
    window.requestAnimationFrame(loop);
  }

  // ---------- Инициализация ----------
  function sizeParticleCanvas() {
    const canvas = document.getElementById('particles-canvas');
    if (!canvas) return;
    const app = document.getElementById('app');
    const w = (app && app.clientWidth) || window.innerWidth || 1280;
    const h = (app && app.clientHeight) || window.innerHeight || 720;
    if (canvas.width !== w) canvas.width = w;
    if (canvas.height !== h) canvas.height = h;
  }

  function init() {
    document.addEventListener('pointerdown', () => { ui.pointerDown = true; }, true);
    document.addEventListener('pointerup', () => {
      setTimeout(() => { ui.pointerDown = false; }, 80);
    }, true);
    document.addEventListener('pointercancel', () => { ui.pointerDown = false; }, true);
    document.addEventListener('click', onClick);
    document.addEventListener('change', onChange);
    document.addEventListener('input', onInput);
    window.addEventListener('resize', () => { applyViewportFrame(); sizeParticleCanvas(); });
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
      if (ui.modal && ui.modal.kind === 'fool') {
        const changed = game.foolTick();
        if (changed) {
          ui.foolSelectedCardId = null;
          render();
        } else {
          updateFoolTimerDom();
        }
      }
    }, 250);
    setInterval(() => {
      if (ui.pointerDown) return;
      if (typeof document.hidden === 'boolean' && document.hidden) return;
      render();
    }, 700);
    applyTheme();
    applyAppearance();
    applyInterfaceScale();
    sizeParticleCanvas();
    loadDisplayState();
    render();
    startAltarAnimation();
    // Если открылся весь прогресс заново — быстрый приветственный тост
    if (!game.loadedFromSave) toast('Секта основана. Тапни по алтарю, чтобы начать.');
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();

