import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createRequire } from 'node:module';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const require = createRequire(import.meta.url);
const srcDir = path.join(__dirname, '..', 'src');

const DATA = require(path.join(srcDir, 'data.js'));
const { Game } = require(path.join(srcDir, 'game.js'));

function memoryStorage(initial = {}) {
  const map = new Map(Object.entries(initial));
  return {
    getItem: (k) => (map.has(k) ? map.get(k) : null),
    setItem: (k, v) => { map.set(k, String(v)); },
    removeItem: (k) => { map.delete(k); },
  };
}

// 1. Базовая механика: проповедь, улучшения, слуги
{
  const game = new Game(memoryStorage());
  assert.equal(game.state.influence, 0);
  const res = game.tap();
  assert.ok(res.influence > 0, 'tap должен давать влияние');
  assert.equal(game.state.totalTaps, 1);
  game.state.influence = 1e6;
  const sermon = DATA.UPGRADE_BY_ID.sermon;
  assert.ok(game.buyUpgrade(sermon), 'покупка первого улучшения');
  assert.equal(game.level('sermon'), 1);
  assert.ok(game.upgradeCooldownRemaining(sermon) > 0, 'после покупки включается откат');
  assert.ok(game.followersPerSecond >= 0);
  const cost = game.acolyteCost();
  game.state.influence = cost + 10;
  assert.ok(game.hireAcolyte());
  assert.equal(game.state.acolytes, 1);
  assert.ok(game.incomePerSecond > 0 || game.tapValue > 0);
}

// 2. Страны, филиалы и сферы
{
  const game = new Game(memoryStorage());
  game.state.influence = 1e12;
  assert.ok(game.buyCountry('russia'));
  assert.ok(game.countryOwned('russia'));
  assert.ok(game.countryCost(DATA.COUNTRY_BY_ID.germany) > 0);
  assert.ok(game.buyBranch('russia'));
  assert.equal(game.branchCount('russia'), 1);
  assert.ok(game.buySphereSegment('russia', 'streets'));
  assert.equal(game.sphereSegmentsOf('russia', 'streets'), 1);
  // СМИ-сфера заперта до охвата 10
  assert.equal(game.sphereOperationUnlocked('russia', 'media'), false);
  assert.ok(game.sphereGateText('russia', 'media'));
  // Доход страны растёт
  assert.ok(game.countryIncome(DATA.COUNTRY_BY_ID.russia) > 0);
}

// 3. Миссии
{
  const game = new Game(memoryStorage());
  game.state.influence = 1e9;
  const target = DATA.COUNTRY_BY_ID.germany;
  assert.ok(game.startMission('germany'));
  assert.equal(game.state.missions.length, 1);
  assert.equal(game.missionTargetAvailable(target), false);
  // Завершаем миссию успешно
  game.state.missions[0].endsAt = Date.now() - 1000;
  const oldRandom = Math.random;
  Math.random = () => 0.01;
  try {
    game.refreshMissions();
  } finally {
    Math.random = oldRandom;
  }
  assert.equal(game.state.missions.length, 0);
  assert.ok(game.missionCompleted('germany'), 'успешная миссия отмечает страну');
  const discount = DATA.MISSIONS.discount;
  const costWithDiscount = game.countryCost(target);
  const base = Math.ceil(target.cost * (1 - game.costDiscount) * discount);
  assert.equal(costWithDiscount, base);
  const totalSeg = game.countryTotalSegments('germany');
  assert.ok(totalSeg >= 1 && totalSeg <= 2, 'миссия даёт сегменты в двух сферах');
}

// 4. Рейды, бездна, испытания
{
  const game = new Game(memoryStorage());
  game.ensureRaidStates();
  game.state.influence = 1e15;
  game.state.followers = 1e9;
  game.state.levels.sermon = 30;
  game.state.levels.doctrine = 50;
  assert.ok(game.raidPower > 0);
  const out = game.performRaid('raid', 'crimsonCross');
  assert.ok(out, 'операция рейда должна выполниться');
  assert.ok(game.state.raidCooldowns.raid > 0);
  // Благословения и испытания
  game.state.abyssEssence = 10;
  assert.ok(game.buyBlessing(DATA.ABYSS_BLESSING_BY_ID.rage1));
  assert.ok(game.abyssRaidMultiplier > 1);
  const floor = DATA.ABYSS_FLOORS[0];
  game.state.followers = 1e12;
  game.state.levels.sermon = 200;
  game.state.influence = 1e15;
  // поднимем силу рейда до нужной
  game.state.levels.sermonHymn = 40;
  assert.ok(game.canAttemptAbyssTrial(floor) || game.raidPower < game.abyssTrialRequiredPower(floor));
  if (game.canAttemptAbyssTrial(floor)) {
    const before = game.state.abyssTrialFloor;
    const result = game.attemptAbyssTrial();
    assert.ok(result);
    assert.equal(game.state.abyssTrialFloor, before + 1);
  }
}

// 5. Реликварий и храм
{
  const game = new Game(memoryStorage());
  game.state.abyssEssence = 10;
  const oldRandom = Math.random;
  Math.random = () => 0.01;
  let dropped;
  try {
    dropped = game.rollShrineDrop(1, 'тест');
  } finally {
    Math.random = oldRandom;
  }
  assert.ok(dropped, 'святыня должна выпасть');
  assert.equal(game.shrineCopies(dropped), 1);
  assert.ok(game.insertShrine(dropped));
  assert.ok(game.shrineIsInserted(dropped));
  assert.equal(game.reliquaryHasFreeSlot, true);
  const def = DATA.SHRINE_BY_ID[dropped];
  const bonusBefore = game.reliquaryBonus(def.kind);
  assert.ok(bonusBefore > 0);
  const cost = game.shrineUpgradeCost(dropped);
  assert.equal(cost, 1);
  assert.ok(game.upgradeShrine(dropped));
  assert.equal(game.shrineLevel(dropped), 1);
  assert.ok(game.reliquaryBonus(def.kind) > bonusBefore, 'усиление увеличивает бонус');
  assert.ok(game.removeShrine(0));
  assert.equal(game.shrineIsInserted(dropped), false);
  // Храм: щит и облава
  game.state.raidTrophies = 1;
  assert.ok(game.placeTempleShield(true));
  assert.equal(game.state.templeShields, 1);
  game.state.nextTempleRaidAt = Date.now() - 1;
  game.refreshTempleRaids();
  assert.equal(game.state.templeShields, 0, 'щит тратится на облаву');
  game.state.nextTempleRaidAt = Date.now() - 1;
  game.refreshTempleRaids();
  assert.equal(game.templeRaidPenaltyActive, true);
  assert.equal(game.templeRaidIncomeFactor, 0.5);
}

// 6. Инквизиция, рынок, казна, крипта, фамильяры
{
  const game = new Game(memoryStorage());
  game.state.influence = 1e12;
  game.state.followers = 1000;
  game.state.levels.doctrine = 10;
  assert.ok(game.buyCountry('russia'));
  game.state.heresyCases.push({
    id: 'case1', countryId: 'russia', templateId: 'doubleFaith',
    startedAt: Date.now() - 1000, expiresAt: Date.now() + 600000, cost: 100,
  });
  const oldRandom = Math.random;
  Math.random = () => 0.01;
  try {
    const res = game.sendInquisitors('case1');
    assert.ok(res && res.success);
  } finally {
    Math.random = oldRandom;
  }
  assert.equal(game.state.heresyCases.length, 0);
  game.state.raidTrophies = 10;
  game.state.abyssEssence = 5;
  assert.ok(game.buyMarketLot('bloodCandle'));
  assert.equal(game.state.blackMarketPurchased.length, 1);
  assert.equal(game.blackMarketIncomeMultiplier, 2);
  assert.ok(game.forge(DATA.CRYPT_BY_ID.inquisitorSeal));
  assert.equal(game.cryptLevel('inquisitorSeal'), 1);
  assert.ok(game.upgradeFamiliar(DATA.FAMILIAR_BY_ID.imp));
  assert.equal(game.familiarLevel('imp'), 1);
  game.state.influence = 1e13;
  assert.ok(game.buyTrophyWithInfluence());
  assert.ok(game.buyEssenceWithTrophies());
  const beforeInfl = game.state.influence;
  assert.ok(game.buyInfluenceWithEssence());
  assert.ok(game.state.influence > beforeInfl);
}

// 7. Сохранение и загрузка
{
  const storage = memoryStorage();
  const game = new Game(storage);
  game.state.influence = 123456;
  game.state.followers = 77;
  game.state.ownedCountries = ['russia'];
  game.save();
  const loaded = new Game(storage);
  assert.equal(loaded.loadedFromSave, true);
  assert.ok(Math.abs(loaded.state.influence - 123456) < 1e9);
  assert.equal(loaded.state.followers >= 77, true);
  assert.ok(loaded.state.ownedCountries.includes('russia'));
}

// 8. Перерождение и сброс
{
  const game = new Game(memoryStorage());
  game.state.runInfluence = 1e8;
  const seals = game.sealsForRebirth();
  assert.ok(seals >= 3);
  const earned = game.rebirth();
  assert.equal(earned, seals);
  assert.equal(game.state.seals, seals);
  assert.equal(game.state.rebirths, 1);
  game.state.influence = 999;
  game.resetAll();
  assert.equal(game.state.influence, 0);
  assert.equal(game.state.rebirths, 0);
}

console.log('Engine smoke tests: OK');

// 9. UI smoke test через jsdom
{
  const { JSDOM } = require('jsdom');
  const html = fs.readFileSync(path.join(srcDir, 'index.html'), 'utf8').replace(/<script[^>]*><\/script>/g, '');
  const dom = new JSDOM(html, { url: 'https://darkpact.local/', runScripts: 'outside-only', pretendToBeVisual: true });
  const w = dom.window;
  const errors = [];
  w.addEventListener('error', (e) => errors.push(e.error || e.message));
  w.eval(fs.readFileSync(path.join(srcDir, 'glyphs.js'), 'utf8'));
  w.eval(fs.readFileSync(path.join(srcDir, 'data.js'), 'utf8'));
  w.eval(fs.readFileSync(path.join(srcDir, 'game.js'), 'utf8'));
  w.eval(fs.readFileSync(path.join(srcDir, 'altars.js'), 'utf8'));
  // Подменяем canvas-контекст (jsdom без canvas)
  w.HTMLCanvasElement.prototype.getContext = function () { return null; };
  w.eval(fs.readFileSync(path.join(srcDir, 'ui.js'), 'utf8'));
  await new Promise((r) => setTimeout(r, 150));
  const doc = w.document;
  if (!doc.querySelector('#topbar').innerHTML && doc.readyState === 'loading') {
    doc.dispatchEvent(new w.Event('DOMContentLoaded'));
  }
  assert.ok(doc.querySelector('#topbar').innerHTML.includes('✦'), 'верхняя панель отрисована');
  assert.equal(doc.querySelectorAll('.tab-btn').length, 7, 'семь вкладок');
  // Переключаем вкладки и проверяем, что рендер не падает
  for (const tab of ['disciples', 'sect', 'rituals', 'world', 'raids', 'more', 'temple']) {
    const btn = doc.querySelector('[data-act="tab"][data-tab="' + tab + '"]');
    assert.ok(btn, 'кнопка вкладки ' + tab);
    btn.click();
    assert.ok(doc.querySelector('.tab-view'), 'контент вкладки ' + tab);
  }
  // Тап
  const tapEl = doc.querySelector('[data-act="tap"]');
  tapEl.click();
  assert.ok(w.__darkPactGame.state.totalTaps >= 1, 'тап обработан');
  // Открываем модалки и закрываем
  const game = w.__darkPactGame;
  for (const kind of ['calendar', 'omen', 'reliquary', 'missions', 'abyssTree', 'abyssTrials', 'stats', 'sect', 'crypt', 'treasury', 'market', 'inquisition', 'familiars', 'achievements', 'chronicle', 'prestige', 'settings']) {
    game.state.influence = 1e12;
    const fake = doc.createElement('button');
    fake.dataset.act = 'open';
    fake.dataset.modal = kind;
    doc.body.appendChild(fake);
    fake.click();
    assert.ok(doc.querySelector('.modal'), 'модалка ' + kind + ' открывается');
    if (kind === 'settings') {
      assert.ok(doc.querySelector('.modal #display-resolution'), 'выбор разрешения в настройках');
      assert.equal(doc.querySelectorAll('.modal [data-act="display-aspect"]').length, 5, 'пять соотношений сторон');
      assert.equal(doc.querySelectorAll('.modal [data-act="display-mode"]').length, 2, 'два режима окна');
      const borderless = doc.querySelector('.modal [data-act="display-mode"][data-mode="borderless"]');
      borderless.click();
      assert.ok(doc.querySelector('.modal [data-act="display-mode"][data-mode="borderless"]').classList.contains('active'), 'выбран режим без рамок');
      const backWindow = doc.querySelector('.modal [data-act="display-mode"][data-mode="window"]');
      backWindow.click();
      assert.ok(doc.querySelector('.modal [data-act="display-mode"][data-mode="window"]').classList.contains('active'), 'выбран оконный режим');
      const sel = doc.querySelector('.modal #display-resolution');
      sel.value = '1920x1080';
      sel.dispatchEvent(new w.Event('change', { bubbles: true }));
      const saved = JSON.parse(w.localStorage.getItem('darkpact_windows_display_v1'));
      assert.equal(saved.width, 1920, 'выбранное разрешение сохраняется');
      assert.equal(saved.height, 1080, 'высота разрешения сохраняется');
      assert.equal(saved.aspect, '16:9', 'соотношение подбирается по разрешению');
    }
    const close = doc.querySelector('.modal [data-act="close-modal"]');
    if (close) close.click();
  }
  // Открываем страну и цель рейда
  const c = doc.querySelector('[data-act="open"][data-modal="country"]');
  if (c) {
    c.click();
    assert.ok(doc.querySelector('.modal'));
    doc.querySelector('.modal [data-act="close-modal"]').click();
  }
  game.state.influence = 1e12;
  const btnWorld = doc.querySelector('[data-act="tab"][data-tab="world"]');
  btnWorld.click();
  const c2 = doc.querySelector('[data-act="open"][data-modal="country"]');
  assert.ok(c2, 'строка страны есть');
  c2.click();
  assert.ok(doc.querySelector('.modal [data-act="buy-country"]'), 'кнопка обращения страны');
  doc.querySelector('.modal [data-act="close-modal"]').click();
  const btnRaids = doc.querySelector('[data-act="tab"][data-tab="raids"]');
  btnRaids.click();
  const t = doc.querySelector('[data-act="open"][data-modal="target"]');
  assert.ok(t, 'карточка цели рейда есть');
  t.click();
  assert.ok(doc.querySelector('.modal [data-act="raid-op"]'), 'операции рейда есть');
  assert.deepEqual(errors, [], 'нет ошибок в window');
  dom.window.close();
}

console.log('UI smoke tests: OK');
process.exit(0);
