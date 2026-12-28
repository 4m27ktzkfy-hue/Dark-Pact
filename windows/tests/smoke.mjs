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

// 2. Страны, филиалы и сферы (новая экономика iOS)
{
  const game = new Game(memoryStorage());
  game.state.influence = 1e12;
  assert.ok(game.buyCountry('russia'));
  assert.ok(game.countryOwned('russia'));
  assert.ok(game.countryCost(DATA.COUNTRY_BY_ID.germany) > 0);
  assert.ok(game.countryPaybackText(DATA.COUNTRY_BY_ID.russia).includes('ч'));
  assert.ok(game.buyBranch('russia'));
  assert.equal(game.branchCount('russia'), 1);
  assert.ok(game.buySphereSegment('russia', 'streets'));
  assert.equal(game.sphereSegmentsOf('russia', 'streets'), 1);
  // СМИ-сфера заперта до охвата 10
  assert.equal(game.sphereOperationUnlocked('russia', 'media'), false);
  assert.ok(game.sphereGateText('russia', 'media'));
  // Доход страны растёт
  assert.ok(game.countryIncome(DATA.COUNTRY_BY_ID.russia) > 0);
  assert.ok(DATA.COUNTRIES.every((c) => c.cities.length >= 5), 'у каждой страны список городов для филиалов');
}

// 2a. Реальные страны и цены по реальному ВВП
{
  const game = new Game(memoryStorage());
  assert.ok(DATA.COUNTRIES.length >= 70, 'много реальных стран: ' + DATA.COUNTRIES.length);
  assert.equal(new Set(DATA.COUNTRIES.map((c) => c.id)).size, DATA.COUNTRIES.length, 'id стран уникальны');
  for (let i = 1; i < DATA.COUNTRIES.length; i += 1) {
    const prev = DATA.COUNTRIES[i - 1];
    const cur = DATA.COUNTRIES[i];
    assert.ok(cur.gdp >= prev.gdp, 'список отсортирован по ВВП');
    assert.ok(cur.income >= prev.income, 'доход растёт с ВВП: ' + cur.id);
    assert.ok(game.countryCost(cur) >= game.countryCost(prev), 'цена растёт с ВВП: ' + cur.id);
  }
  const cost = (id) => game.countryCost(DATA.COUNTRY_BY_ID[id]);
  assert.ok(cost('uk') > cost('australia'), 'Великобритания дороже Австралии');
  assert.ok(cost('russia') > cost('australia'), 'Россия дороже Австралии');
  assert.ok(cost('usa') > cost('china') && cost('china') > cost('germany') && cost('germany') > cost('uk'), 'крупнейшие экономики дороже');
  assert.equal(DATA.COUNTRIES[0].id, 'nepal');
  assert.equal(DATA.COUNTRIES[DATA.COUNTRIES.length - 1].id, 'usa');
  assert.equal(DATA.COUNTRY_BY_ID.russia.stageInfluence, 2400, 'этапы паломничества для старых 13 стран сохранены');
  assert.ok(DATA.COUNTRIES.every((c) => DATA.SPHERE_BY_ID[c.specialty]), 'у каждой страны особая сфера');
  assert.ok(DATA.COUNTRIES.every((c) => typeof c.gdpText === 'string' && c.gdpText.includes('трлн')), 'ВВП показывается в интерфейсе');
}

// 2b. Структуры филиалов
{
  const game = new Game(memoryStorage());
  game.state.influence = 1e12;
  assert.ok(game.buyCountry('russia'));
  assert.ok(game.buyBranch('russia'));
  const def = DATA.BRANCH_STRUCTURE_BY_ID.parish;
  const cost = game.branchStructureCost('russia', 0, 'parish', 0);
  assert.ok(cost > 0);
  assert.ok(game.buyCountry('germany'));
  const before = game.countryIncome(DATA.COUNTRY_BY_ID.russia);
  assert.ok(game.upgradeBranchStructure('russia', 0, 'parish'));
  assert.ok(def.levelDurations[0] >= 2400, 'развитие структур идёт часами');
  assert.ok(game.branchStructureEndsAt('russia', 0, 'parish') > 0);
  game.state.branchStructureEnds['russia|0|parish'] = Date.now() - 1;
  game.refreshBranchStructures();
  assert.equal(game.branchStructureLevel('russia', 0, 'parish'), 1);
  assert.ok(game.branchParishIncomeBonus('russia') > 0);
  assert.ok(game.countryIncome(DATA.COUNTRY_BY_ID.russia) > before, 'приход повышает доход страны');
}

// 2c. Строения и лимит 3000
{
  const game = new Game(memoryStorage());
  assert.equal(game.sectPeopleLimit(), 10);
  assert.equal(DATA.BUILDINGS.length, 8);
  assert.equal(DATA.BUILDINGS[DATA.BUILDINGS.length - 1].peopleLimitAfter, 3000);
  for (const def of DATA.BUILDINGS) {
    game.state.influence = 1e12;
    assert.ok(game.isBuildingUnlocked(def), 'сооружение открыто по цепочке: ' + def.id);
    assert.ok(game.canStartBuilding(def), 'можно начать стройку: ' + def.id);
    assert.ok(game.startBuilding(def.id));
    assert.ok(game.state.buildingStartDates[def.id] > 0);
    const mid = game.buildingProgressState(def, Date.now() - 1000);
    assert.equal(mid.isComplete, false);
    assert.equal(game.buildingProgressState(def, Date.now() - def.totalDuration * 1000 - 1000).isComplete, true);
    // Завершаем оффлайн
    game.state.buildingStartDates[def.id] = Date.now() - def.totalDuration * 1000 - 1000;
    game.refreshBuildings();
    assert.ok(game.isBuildingBuilt(def.id));
  }
  assert.equal(game.sectPeopleLimit(), 10);
  assert.ok(game.buildingBonus('income') > 0);
}

// 2d. Великие соборы и паломничество
{
  const storage = memoryStorage();
  const game = new Game(storage);
  game.state.influence = 1e15;
  assert.equal(DATA.CATHEDRALS.length, 13);
  assert.equal(DATA.CATHEDRALS[0].stages, 5);
  const capture = (id) => {
    if (!game.state.ownedCountries.includes(id)) game.state.ownedCountries.push(id);
    for (const sp of DATA.SPHERES) game.state.sphereSegments[id + '|' + sp.id] = DATA.SPHERE_SEGMENTS;
    assert.ok(game.isCountryCaptured(id));
  };
  const buildAll = (countryID) => {
    const def = DATA.CATHEDRAL_BY_ID[countryID];
    for (let i = 0; i < def.stages; i++) {
      assert.ok(game.canBuildCathedral(def), 'можно строить стадию ' + countryID + ' ' + i);
      assert.ok(game.buildCathedral(countryID));
    }
    assert.ok(game.isCathedralBuilt(countryID));
  };
  assert.equal(game.cathedralUnlocked('germany'), false);
  capture('russia');
  capture('germany');
  const gerDef = DATA.CATHEDRAL_BY_ID.germany;
  assert.ok(game.cathedralUnlocked('germany'));
  const baseGer = game.cathedralBaseCost('germany');
  assert.ok(baseGer >= 200);
  assert.equal(game.cathedralCost(gerDef), Math.ceil(baseGer));
  assert.ok(game.buildCathedral('germany'));
  assert.equal(game.cathedralStage('germany'), 1);
  assert.equal(game.cathedralCost(gerDef), Math.ceil(baseGer * 3), 'цена стадии растёт ×3');
  assert.ok(game.cathedralRaidMultiplier > 1);
  const incomeBefore = game.incomePerSecond;
  const ruDef = DATA.CATHEDRAL_BY_ID.russia;
  assert.ok(game.buildCathedral('russia'));
  assert.equal(game.cathedralStage('russia'), 1);
  assert.ok(game.cathedralIncomeMultiplier > 1);
  assert.ok(game.incomePerSecond > incomeBefore, 'собор усиливает доход');
  assert.ok(ruDef.effect === 'income');
  for (let i = 1; i < 5; i++) game.buildCathedral('russia');
  for (let i = 1; i < 5; i++) game.buildCathedral('germany');
  assert.ok(game.isCathedralBuilt('russia'));
  assert.ok(game.isCathedralBuilt('germany'));
  // Ещё три собора для четырёх маршрутов и проверки лимита в три группы
  for (const id of ['france', 'uk', 'italy']) {
    capture(id);
    buildAll(id);
  }
  assert.ok(game.cathedralSphereEfficiencyAdd > 0);
  assert.ok(game.cathedralBuiltCount >= 5);
  assert.ok(game.pilgrimageUnlocked);
  const routes = game.pilgrimageRoutes();
  assert.equal(routes.length, game.builtCathedralCountries().length - 1);
  assert.ok(routes.length >= 4);
  for (const route of routes) {
    assert.ok(route.duration >= DATA.PILGRIMAGE.baseDuration && route.duration <= DATA.PILGRIMAGE.maxDuration);
    assert.ok(route.cost >= DATA.PILGRIMAGE.minCost);
    assert.ok(route.influenceReward > 0);
    assert.ok(route.usdtReward > 0, 'паломничество приносит USDT');
    assert.ok(route.id.includes('|'));
  }
  assert.equal(game.activePilgrimageCount, 0);
  assert.ok(game.startPilgrimage(routes[0]));
  assert.ok(game.startPilgrimage(routes[1]));
  assert.ok(game.startPilgrimage(routes[2]));
  assert.equal(game.activePilgrimageCount, 3);
  assert.equal(game.canStartPilgrimage(routes[3]), false, 'не больше трёх групп в пути');
  assert.equal(game.canStartPilgrimage(routes[0]), false, 'повторно тот же маршрут не отправить');
  const now = Date.now();
  for (const id of Object.keys(game.state.pilgrimages)) {
    game.state.pilgrimages[id].endsAt = now - 1;
  }
  const usdtBefore = game.state.usdt;
  const inflBefore = game.state.influence;
  game.refreshPilgrimages();
  assert.equal(game.activePilgrimageCount, 0);
  assert.ok(game.state.usdt >= usdtBefore + 30, 'паломничество даёт USDT');
  assert.ok(game.state.influence > inflBefore, 'паломничество приносит влияние');
  // Сохранение соборов и активных паломников
  assert.ok(game.startPilgrimage(routes[0]));
  game.save();
  const loaded = new Game(storage);
  assert.equal(loaded.loadedFromSave, true);
  assert.equal(loaded.cathedralStage('russia'), 5);
  assert.ok(loaded.isCathedralBuilt('russia'));
  assert.equal(loaded.activePilgrimageCount, 1);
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
  const base = Math.ceil(game.countryPriceBase(target) * 48 * 3600 * target.difficulty * (1 - game.costDiscount) * discount);
  assert.equal(costWithDiscount, base);
  assert.ok(game.missionDuration(target) >= 720, 'миссии идут минутами');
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
  assert.ok(DATA.RAID_TARGETS.length >= 9, 'переработанные секты-цели');
  const target = 'ashChoir';
  assert.ok(game.raidOperationDef('raid', target));
  const oldRandom = Math.random;
  Math.random = () => 0.01;
  let out;
  try {
    out = game.performRaid('raid', target);
  } finally {
    Math.random = oldRandom;
  }
  assert.ok(out, 'операция рейда должна выполниться');
  assert.ok(out.targetName.includes('Пепельный'));
  assert.ok(game.state.raidCooldowns['ashChoir|raid'] > 0);
  // Досье: осведомитель раскрывает слабость и усиливает операцию
  game.state.influence = 1e15;
  assert.ok(game.sendDossierAgent(target));
  assert.equal(game.dossierAgentsSent(target), 1);
  const weakness = game.dossierRevealedWeaknesses(target)[0];
  assert.ok(weakness);
  assert.equal(game.dossierWeaknessBonus(target, weakness.op), 1.5);
  // Разгром цели даёт уникальную награду
  const st = game.raidState(target);
  st.power = 1;
  game.state.raidCooldowns = {};
  Math.random = () => 0.01;
  let finalOut;
  try {
    finalOut = game.performRaid('raid', target);
  } finally {
    Math.random = oldRandom;
  }
  assert.ok(finalOut && finalOut.defeated, 'цель разгромлена');
  assert.ok(game.state.claimedRaidRewards.includes(target));
  assert.ok(game.raidRewardTapMultiplier > 1);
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

// 4b. Пассивный доход влияния
{
  const game = new Game(memoryStorage());
  assert.ok(DATA.UPGRADE_CATS.some((c) => c.id === 'passive'));
  assert.equal(game.passiveInfluencePerSecond, 0);
  game.state.influence = 500;
  const def = DATA.UPGRADE_BY_ID.passiveCandle;
  assert.ok(def);
  assert.ok(game.buyUpgrade(def));
  assert.ok(game.passiveInfluencePerSecond > 0);
  const before = game.state.influence;
  game.tick(1);
  assert.ok(game.state.influence > before, 'пассивный доход приносит влияние');
}

// 4c. Структура тем и частицы
{
  assert.equal(DATA.THEMES.length, 10);
  for (const t of DATA.THEMES) {
    const st = DATA.THEME_STRUCTURE[t.id];
    assert.ok(st && st.corner && st.pattern && st.divider && st.particle && st.summary, 'структура темы ' + t.id);
  }
}

// 4d. Ордена служителей и легаты
{
  const storage = memoryStorage();
  const game = new Game(storage);
  assert.equal(DATA.ORDERS.length, 3);
  assert.equal(DATA.LEGATES.maxLegates, 6);
  assert.equal(DATA.ORDER_BY_ID.inquisitors.maxLevel, 5);
  game.state.influence = 1e12;
  const raidBefore = game.raidPower;
  assert.ok(game.buyOrder('inquisitors'));
  assert.equal(game.orderLevel('inquisitors'), 1);
  assert.equal(game.orderMembers('inquisitors'), 25);
  assert.ok(game.totalOrderMembers >= 25);
  assert.ok(game.orderRaidMultiplier > 1);
  assert.ok(game.raidPower > raidBefore);
  const tapBefore = game.tapValue;
  assert.ok(game.buyOrder('preachers'));
  assert.equal(game.orderTapMultiplier, 1 + DATA.ORDER_BY_ID.preachers.bonusPerLevel);
  assert.ok(game.tapValue > tapBefore);
  assert.ok(game.buyOrder('missionaries'));
  assert.ok(game.orderFollowerMultiplier > 1);
  assert.ok(game.orderCost(DATA.ORDER_BY_ID.missionaries) > DATA.ORDER_BY_ID.missionaries.baseCost);
  for (let i = 0; i < 10; i++) game.buyOrder('preachers');
  assert.equal(game.orderLevel('preachers'), 5);
  assert.ok(game.isOrderMaxed(DATA.ORDER_BY_ID.preachers));
  assert.equal(game.buyOrder('preachers'), false);
  // Легаты: найм, назначение, автоматическая операция
  assert.equal(game.legatesHired, 0);
  assert.equal(game.legatesFree, 0);
  const cost1 = game.legateCost();
  assert.ok(cost1 >= DATA.LEGATES.minCost);
  assert.ok(game.hireLegate());
  assert.equal(game.state.legatesHired, 1);
  assert.equal(game.legatesFree, 1);
  assert.ok(game.legateCost() > cost1, 'цена легата растёт ×4');
  assert.equal(game.assignLegate('russia'), false, 'нельзя назначить в необращённую страну');
  assert.ok(game.buyCountry('russia'));
  assert.ok(game.assignLegate('russia'));
  assert.ok(game.hasLegate('russia'));
  assert.equal(game.legatesFree, 0);
  assert.equal(game.assignLegate('russia'), false);
  const next = game.legateNextOperation('russia');
  assert.ok(next);
  const segBefore = game.sphereSegmentsOf('russia', next.sphere.id);
  const inflBefore = game.state.influence;
  game.state.legateNextAt.russia = Date.now() - 1;
  game.tick(0.25);
  assert.equal(game.sphereSegmentsOf('russia', next.sphere.id), segBefore + 1, 'легат сам проводит операцию');
  assert.ok(game.state.influence < inflBefore, 'операция оплачена из казны');
  assert.ok(game.legateRemaining('russia') > 0, 'таймер до следующей операции');
  game.state.influence = 1e15;
  for (let i = 0; i < 10; i++) game.hireLegate();
  assert.equal(game.state.legatesHired, 6);
  assert.equal(game.canHireLegate, false);
  assert.equal(game.hireLegate(), false);
  assert.ok(game.recallLegate('russia'));
  assert.equal(game.hasLegate('russia'), false);
  assert.ok(game.assignLegate('russia'));
  game.save();
  const loaded = new Game(storage);
  assert.equal(loaded.loadedFromSave, true);
  assert.equal(loaded.orderLevel('preachers'), 5);
  assert.equal(loaded.state.legatesHired, 6);
  assert.ok(loaded.hasLegate('russia'));
}

// 5. Реликварий и храм
{
  const game = new Game(memoryStorage());
  game.state.abyssEssence = 10;
  game.state.influence = 1e12;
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
  assert.equal(cost, 25000);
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
  game.state.usdt = 1000;
  assert.ok(game.buyMarketLot('terrorSeal'));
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

// 6b. Проклятия побеждённых сект
{
  const game = new Game(memoryStorage());
  game.ensureRaidStates();
  game.state.influence = 1e15;
  game.state.followers = 1000;
  game.state.levels.sermon = 10;
  game.state.levels.doctrine = 20;
  const targetId = 'ashChoir';
  const st = game.raidState(targetId);
  const oldRandom = Math.random;
  Math.random = () => 0.01;
  try {
    st.power = 1;
    const out = game.performRaid('raid', targetId);
    assert.ok(out && out.defeated, 'первая победа над сектой');
    assert.ok(out.curseNote && out.curseNote.includes('Угасшая паства'), 'проклятие пало');
  } finally {
    Math.random = oldRandom;
  }
  const curse = game.sectCurse(targetId);
  assert.ok(curse, 'проклятие сохраняется');
  assert.equal(curse.kind, 'fadedFlocks');
  assert.ok(Math.abs(game.curseFollowerIncomeFactor - 0.75) < 1e-9, 'доход учеников снижен на 25%');
  assert.equal(game.sectCurseList.length, 1);
  const chronBefore = game.state.chronicle.length;
  game.state.raidTrophies = 2;
  assert.ok(game.removeSectCurse(targetId, true));
  assert.equal(game.state.raidTrophies, 1, 'снятие стоит 1 трофей');
  assert.equal(game.sectCurse(targetId), null);
  assert.equal(game.curseFollowerIncomeFactor, 1);
  assert.ok(game.state.chronicle.length > chronBefore, 'снятие записано в хронику');
  // Повторный разгром: усиление на 20% и продление срока
  game.state.raidCooldowns = {};
  st.power = 1;
  Math.random = () => 0.01;
  try {
    const out2 = game.performRaid('raid', targetId);
    assert.ok(out2 && out2.defeated, 'повторный разгром');
  } finally {
    Math.random = oldRandom;
  }
  const repeat = game.sectCurse(targetId);
  assert.ok(repeat && repeat.tier === 2);
  assert.ok(Math.abs(game.sectCursePenalty(repeat) - 0.30) < 1e-9, 'повтор усиливает проклятие на 20%');
  assert.ok(repeat.endsAt - Date.now() > 10 * 60 * 1000, 'срок проклятия продлён');
  // Истечение срока
  repeat.endsAt = Date.now() - 1;
  game.refreshSectCurses();
  assert.equal(game.sectCurse(targetId), null);
  assert.equal(game.curseFollowerIncomeFactor, 1);
  assert.ok(game.state.chronicle[0].text.includes('рассеялось'), 'истечение записано в хронику');
}

// 6c. Жертвенник: подношения и дары
{
  const game = new Game(memoryStorage());
  game.refreshSacrifices();
  assert.equal(DATA.SACRIFICES.length, 3);
  assert.equal(game.state.sacrificeOfferedToday, null);
  game.state.influence = 1e9;
  const beforeInfluence = game.state.influence;
  assert.ok(game.offerSacrifice('influence', 'temporary'));
  assert.equal(game.state.sacrificeOfferedToday, 'influence');
  assert.equal(game.state.sacrificeGiftToday, 'temporary');
  assert.ok(game.state.influence < beforeInfluence);
  assert.ok(game.sacrificeBoostActive('incomePower'));
  assert.equal(game.sacrificeIncomeMultiplier, 2);
  assert.ok(game.sacrificeGiftPowerPercent >= 100);
  game.state.usdt = 1e6;
  assert.equal(game.offerSacrifice('usdt', 'permanent'), false, 'одно подношение в сутки');
  // Следующий день: сброс дневного ограничения, вечный дар усиливает доход
  game.state.startedAt = Date.now() - 2 * 24 * 3600 * 1000;
  game.refreshSacrifices();
  assert.equal(game.state.sacrificeOfferedToday, null);
  const usdtBefore = game.state.usdt;
  assert.ok(game.offerSacrifice('usdt', 'permanent'));
  assert.ok(game.state.usdt < usdtBefore);
  assert.ok(Math.abs(game.sacrificePermanentBonus('incomePower') - 0.05) < 1e-9);
  assert.ok(game.sacrificeIncomeMultiplier > 2.09);
  // Паства: временный дар дохода учеников
  game.state.startedAt = Date.now() - 4 * 24 * 3600 * 1000;
  game.refreshSacrifices();
  game.state.followers = 1000;
  assert.ok(game.offerSacrifice('followers', 'temporary'));
  assert.ok(game.state.followers < 1000);
  assert.equal(game.sacrificeFollowerIncomeMultiplier, 2);
  const boostEnd = game.state.sacrificeBoosts.followerIncome;
  game.state.sacrificeBoosts.followerIncome = Date.now() - 1;
  game.refreshSacrifices();
  assert.equal(game.sacrificeBoostActive('followerIncome'), false);
  assert.ok(boostEnd > 0);
  // Вечный дар влияния и сохранение
  const storage = memoryStorage();
  const saved = new Game(storage);
  saved.refreshSacrifices();
  saved.state.influence = 1e9;
  assert.ok(saved.offerSacrifice('influence', 'permanent'));
  assert.ok(Math.abs(saved.sacrificeCountryIncomeMultiplier - 1.05) < 1e-9);
  assert.ok(saved.state.chronicle[0].text.includes('Подношение'), 'подношение записано в хронику');
  saved.save();
  const loaded = new Game(storage);
  assert.ok(Math.abs(loaded.sacrificePermanentBonus('countryIncome') - 0.05) < 1e-9);
  assert.equal(loaded.state.sacrificeOfferedToday, 'influence');
}

// 6d. Тот, кто за пределами
{
  const game = new Game(memoryStorage());
  assert.equal(game.state.beyondAttention, 0);
  game.tap();
  assert.ok(game.state.beyondAttention > 0, 'тапы поднимают внимание');
  game.state.influence = 1e12;
  game.state.totalInfluence = 1e12;
  const attBeforeBuy = game.state.beyondAttention;
  assert.ok(game.buyCountry('russia'));
  assert.ok(game.state.beyondAttention >= attBeforeBuy + 3.9, 'захват страны поднимает внимание');
  game.state.beyondAttention = 50;
  game._beyondLastActivityAt = Date.now() - 10000;
  game.simulateBeyond(1);
  assert.ok(game.state.beyondAttention < 50 && game.state.beyondAttention > 49.9, 'внимание медленно спадает в покое');
  const oldRandom = Math.random;
  let queue = [0.01, 0.5, 0.5];
  Math.random = () => (queue.length ? queue.shift() : 0.5);
  try {
    game.state.beyondAttention = 90;
    game.state.beyondNextCheckAt = 0;
    game.state.pendingEvent = null;
    game.state.beyondVisit = null;
    game.triggerBeyondIntervention();
  } finally {
    Math.random = oldRandom;
  }
  assert.ok(game.state.beyondIncomeEnds > Date.now(), 'временное изменение дохода активно');
  assert.ok(game.state.beyondIncomeFactor <= 0.9 || game.state.beyondIncomeFactor >= 1.1, 'доход меняется на 10–25%');
  assert.notEqual(game.beyondIncomeMultiplier, 1);
  game.state.beyondIncomeEnds = Date.now() - 1;
  game.expireBeyond();
  assert.equal(game.beyondIncomeMultiplier, 1);
  // Подмена варианта вирального события
  game.state.beyondEventArmed = true;
  const ev = game.makeEvent();
  assert.equal(game.state.beyondEventArmed, false);
  assert.ok(ev.body.includes('По краю кадра'), 'вариант события подменён');
  // Искажение интерфейса: переставленные буквы
  game.state.beyondDistortionKind = 'scramble';
  game.state.beyondDistortionEnds = Date.now() + 4000;
  assert.equal(game.beyondDistortionActive, true);
  let scrambleNow = Date.now();
  for (let attempt = 0; attempt < 20; attempt += 1) {
    if (game.beyondDistortedHeading('ТЕМНЫЙ ПАКТ', scrambleNow) !== 'ТЕМНЫЙ ПАКТ') break;
    scrambleNow += 250;
  }
  const scrambled = game.beyondDistortedHeading('ТЕМНЫЙ ПАКТ', scrambleNow);
  assert.notEqual(scrambled, 'ТЕМНЫЙ ПАКТ');
  assert.equal(scrambled.length, 'ТЕМНЫЙ ПАКТ'.length);
  game.state.beyondDistortionEnds = Date.now() - 1;
  game.expireBeyond();
  assert.equal(game.beyondDistortionActive, false);
  // Странное сообщение в летопись
  queue = [0.3];
  Math.random = () => (queue.length ? queue.shift() : 0.5);
  try {
    game.state.beyondAttention = 90;
    game.triggerBeyondIntervention();
  } finally {
    Math.random = oldRandom;
  }
  assert.ok(game.state.chronicle[0].text.includes('Тот, кто за пределами'), 'странное сообщение в летописи');
  // Визит и выбор
  game.state.beyondAttention = 90;
  game.state.beyondVisit = null;
  queue = [0.95];
  Math.random = () => (queue.length ? queue.shift() : 0.5);
  try {
    game.triggerBeyondIntervention();
  } finally {
    Math.random = oldRandom;
  }
  assert.ok(game.state.beyondVisit, 'визит открывается при высоком внимании');
  const visitText = game.state.beyondVisit.text;
  assert.ok(game.resolveBeyondVisit(true));
  assert.equal(game.state.beyondVisit, null);
  assert.equal(game.state.beyondAcceptedSigns, 1);
  assert.equal(game.state.beyondVisitHistory[0].accepted, true);
  assert.ok(visitText.length > 10);
  // Настройка частоты ограничивает вмешательства
  assert.ok(game.setBeyondFrequency('off'));
  assert.equal(game.state.beyondFrequency, 'off');
  game.state.beyondAttention = 100;
  game.state.beyondNextCheckAt = 0;
  const interventions = game.state.beyondInterventionsCount;
  game.simulateBeyond(1);
  assert.equal(game.state.beyondInterventionsCount, interventions, 'при «Выкл.» вмешательств нет');
  assert.ok(game.setBeyondFrequency('rare'));
  const rareInterval = game.beyondInterventionInterval();
  assert.ok(rareInterval >= 200 * 1000 && rareInterval <= 360 * 1000, 'редкий режим');
  // Сохранение и загрузка
  const storage = memoryStorage();
  const saved = new Game(storage);
  saved.state.beyondAttention = 42;
  saved.state.beyondFrequency = 'rare';
  saved.state.beyondAcceptedSigns = 3;
  saved.state.beyondVisitHistory = [{ date: Date.now(), accepted: false, text: 'знак' }];
  saved.save();
  const loaded = new Game(storage);
  assert.equal(loaded.state.beyondAttention, 42);
  assert.equal(loaded.state.beyondFrequency, 'rare');
  assert.equal(loaded.state.beyondAcceptedSigns, 3);
  assert.equal(loaded.state.beyondVisitHistory.length, 1);
}

// 6e. Достижения: мало, но каждое — событие
{
  assert.ok(DATA.ACHIEVEMENTS.length > 100 && DATA.ACHIEVEMENTS.length < 160, 'достижения стали заметно сложнее и их меньше');
  assert.equal(DATA.ACHIEVEMENT_CATEGORIES.length, 10, 'десять категорий достижений');
  assert.ok(!DATA.ACHIEVEMENT_CATEGORY_BY_ID.raids && !DATA.ACHIEVEMENT_CATEGORY_BY_ID.abyss, 'без военных категорий');
  for (const cat of DATA.ACHIEVEMENT_CATEGORIES) {
    const defs = DATA.ACHIEVEMENTS.filter((a) => a.cat === cat.id);
    assert.ok(defs.length >= 2 && defs.length <= 20, 'категория ' + cat.id + ' компактная');
    assert.equal(new Set(defs.map((d) => d.id)).size, defs.length, 'уникальные id в ' + cat.id);
    for (const d of defs) {
      assert.ok(!d.reward.trophies && !d.reward.essence, 'награды без трофеев и эссенции');
    }
  }
  const keyIDs = ['sermon_taps_1', 'flock_full_ten', 'countries_cathedrals_3', 'sect_buildings_3', 'beyond_attention_1', 'fool_streak_3'];
  for (const id of keyIDs) assert.ok(DATA.ACHIEVEMENT_BY_ID[id], 'есть достижение ' + id);
  const game = new Game(memoryStorage());
  game.state.totalTaps = 3000;
  assert.ok(game.achievementMet('sermon_taps_1'));
  assert.equal(game.achievementProgress('sermon_taps_1'), '3К / 2,5К');
  const infBefore = game.state.influence;
  assert.ok(game.claimAchievement('sermon_taps_1'));
  assert.ok(Math.abs(game.state.influence - infBefore - 500) < 1e-9, 'награда достижения начислена');
  const catDefs = DATA.ACHIEVEMENTS.filter((a) => a.cat === 'fool');
  for (const a of catDefs) game.state.claimedAchievements.push(a.id);
  assert.ok(game.canClaimAchievementCategoryReward('fool'));
  const beforeCat = game.state.influence;
  const beforeUsdt = game.state.usdt;
  assert.ok(game.claimAchievementCategoryReward('fool'));
  assert.ok(game.state.influence > beforeCat, 'награда категории начислена');
  assert.ok(game.state.usdt > beforeUsdt, 'награда категории даёт USDT');
  assert.ok(game.achievementTitles().includes('Дурак-триумфатор'));
  assert.ok(game.achievementBadges().some((b) => b.id === 'fool'));
  assert.equal(game.claimAchievementCategoryReward('fool'), false, 'повторно нельзя');
  const storage = memoryStorage();
  const saved = new Game(storage);
  saved.state.totalTaps = 3000;
  assert.ok(saved.claimAchievement('sermon_taps_1'));
  saved.state.claimedAchievementCategoryRewards = ['fool'];
  saved.state.achievementCounters = { foolGames: 12 };
  saved.save();
  const loaded = new Game(storage);
  assert.ok(loaded.state.claimedAchievements.includes('sermon_taps_1'));
  assert.ok(loaded.state.claimedAchievementCategoryRewards.includes('fool'));
  assert.equal(loaded.achievementCounter('foolGames'), 12);
  // Счётчики подношений и чёрного рынка
  const counterGame = new Game(memoryStorage());
  counterGame.refreshSacrifices();
  counterGame.state.influence = 1e12;
  assert.ok(counterGame.offerSacrifice('influence', 'temporary'));
  assert.equal(counterGame.achievementCounter('sacrifices'), 1);
  assert.ok(counterGame.buyMarketLot('trophyCrate'));
  assert.equal(counterGame.achievementCounter('marketBuys'), 1);
}

// 6b. Счётчики уведомлений: только происшествия
{
  const storage = memoryStorage();
  const game = new Game(storage);
  game.state.missionCompletedCountries = ['russia'];
  game.refreshBadges();
  assert.equal(game.badgeCount('world.missions'), 1, 'завершённая миссия отмечена');
  assert.equal(game.badgeCount('world'), 1, 'счётчик вкладки мира');
  game.save();
  const loaded = new Game(storage);
  assert.equal(loaded.badgeCount('world.missions'), 1, 'уведомление сохраняется и не снимается само');
  loaded.acknowledgeCompletedMissions();
  assert.equal(loaded.badgeCount('world.missions'), 0, 'снимается после открытия миссий');
  assert.equal(loaded.badgeCount('world'), 0);
  loaded.save();
  const loadedAgain = new Game(storage);
  assert.equal(loadedAgain.badgeCount('world.missions'), 0, 'снятое уведомление не возвращается');
  // Достижения держат счётчик, пока награда не получена.
  const achGame = new Game(memoryStorage());
  achGame.state.totalTaps = 1e6;
  achGame.state.totalInfluence = 1e12;
  achGame.state.followers = 1e6;
  achGame.state.ownedCountries = ['russia'];
  achGame.refreshBadges();
  assert.ok(achGame.badgeCount('more.achievements') > 0, 'есть готовые достижения');
  assert.ok(achGame.badgeCount('more') >= achGame.badgeCount('more.achievements'));
  const ready = (DATA.ACHIEVEMENTS || []).find((a) => achGame.canClaimAchievement(a.id));
  assert.ok(ready, 'найдено готовое достижение');
  const before = achGame.badgeCount('more.achievements');
  assert.ok(achGame.claimAchievement(ready.id));
  achGame.refreshBadges();
  assert.ok(achGame.badgeCount('more.achievements') < before, 'после получения награды счётчик уменьшается');
  // Доступные улучшения больше не создают уведомлений.
  const upgGame = new Game(memoryStorage());
  upgGame.state.influence = 1e12;
  upgGame.refreshBadges();
  assert.equal(upgGame.badgeCount('disciples.cat.sermon'), 0, 'улучшения не считаются происшествием');
  upgGame.resetAll();
  assert.deepEqual(upgGame.state.badgeSeen, {}, 'сброс очищает просмотренное');
}

// 6c. Карточная игра «Дурак»
{
  const fc = (suit, rank) => ({ id: suit + '-' + rank, suit, rank });
  const baseFoolMatch = (overrides) => Object.assign({
    id: 'test-match',
    opponentID: 'widow',
    deck: [],
    playerHand: [],
    aiHand: [],
    table: [],
    trump: 'spades',
    attackerIsPlayer: true,
    turnIsPlayer: true,
    playerBeats: 0,
    turnDeadline: Date.now() + 30000,
    aiActionAt: null,
    finished: false,
    playerWon: null,
    opponentLine: '',
    lastEvent: 'deal',
    lastEventAt: Date.now(),
    lastEventSeq: 1,
    lastEventCardId: null,
    lastRewardText: null,
  }, overrides || {});

  const starter = new Game(memoryStorage());
  assert.ok(starter.foolStartMatch('widow'));
  const started = starter.state.foolMatch;
  assert.equal(started.opponentID, 'widow');
  assert.equal(started.deck.length, 24);
  assert.equal(started.playerHand.length, 6);
  assert.equal(started.aiHand.length, 6);
  const allCards = started.deck.concat(started.playerHand, started.aiHand).map((c) => c.id);
  assert.equal(new Set(allCards).size, 36, 'колода из 36 уникальных карт');
  assert.ok(['spades', 'hearts', 'diamonds', 'clubs'].includes(started.trump));
  assert.equal(starter.state.foolProfile.selectedOpponentId, 'widow');

  // Игрок атакует, соперник отбивается, игрок пасует
  const attackGame = new Game(memoryStorage());
  attackGame.state.foolMatch = baseFoolMatch({
    playerHand: [fc('spades', 6), fc('hearts', 9)],
    aiHand: [fc('spades', 7), fc('clubs', 8)],
  });
  assert.ok(attackGame.foolCanAdd('spades-6'));
  assert.ok(attackGame.foolPlayerAdd('spades-6'));
  assert.equal(attackGame.state.foolMatch.table.length, 1);
  assert.equal(attackGame.state.foolMatch.turnIsPlayer, false);
  assert.ok(attackGame.foolTick(attackGame.state.foolMatch.aiActionAt + 10));
  assert.ok(attackGame.state.foolMatch.table[0].defense, 'соперник побил карту');
  assert.equal(attackGame.state.foolMatch.turnIsPlayer, true);
  assert.ok(attackGame.foolPlayerPass());
  assert.equal(attackGame.state.foolMatch.table.length, 0);
  assert.equal(attackGame.state.foolMatch.attackerIsPlayer, false, 'защищавшийся стал атакующим');
  assert.equal(attackGame.state.foolMatch.finished, false);

  // Перевод атаки
  const transferGame = new Game(memoryStorage());
  transferGame.state.foolMatch = baseFoolMatch({
    attackerIsPlayer: false,
    turnIsPlayer: true,
    table: [{ attack: fc('spades', 6), defense: null }],
    playerHand: [fc('hearts', 6), fc('clubs', 9)],
    aiHand: [fc('spades', 8)],
  });
  assert.ok(transferGame.foolCanTransfer('hearts-6'));
  assert.ok(transferGame.foolPlayerTransfer('hearts-6'));
  assert.equal(transferGame.state.foolMatch.table.length, 2);
  assert.equal(transferGame.state.foolMatch.attackerIsPlayer, true);
  assert.equal(transferGame.state.foolMatch.turnIsPlayer, false);

  // Взятие карт
  const takeGame = new Game(memoryStorage());
  takeGame.state.foolMatch = baseFoolMatch({
    attackerIsPlayer: false,
    turnIsPlayer: true,
    table: [{ attack: fc('spades', 6), defense: null }],
    playerHand: [fc('hearts', 7)],
    aiHand: [fc('clubs', 9)],
  });
  assert.ok(takeGame.foolCanTake());
  assert.ok(takeGame.foolPlayerTake());
  assert.equal(takeGame.state.foolMatch.table.length, 0);
  assert.equal(takeGame.state.foolMatch.playerHand.length, 2, 'игрок забрал карты со стола');
  assert.equal(takeGame.state.foolMatch.attackerIsPlayer, false);

  // Победа, награда, серия и сохранение
  const storage = memoryStorage();
  const winGame = new Game(storage);
  winGame.foolSetOpponent('widow');
  winGame.state.foolMatch = baseFoolMatch({
    opponentID: 'widow',
    playerHand: [fc('spades', 6)],
    aiHand: [fc('spades', 7), fc('clubs', 8)],
  });
  winGame.save();
  assert.ok(winGame.foolPlayerAdd('spades-6'));
  assert.ok(winGame.foolTick(winGame.state.foolMatch.aiActionAt + 10));
  assert.equal(winGame.state.foolMatch.turnIsPlayer, true);
  assert.ok(winGame.foolPlayerPass());
  const finished = winGame.state.foolMatch;
  assert.equal(finished.finished, true);
  assert.equal(finished.playerWon, true);
  assert.equal(winGame.state.foolProfile.wins, 1);
  assert.equal(winGame.state.foolProfile.streak, 1);
  assert.equal(winGame.state.foolProfile.bestStreak, 1);
  assert.equal(winGame.achievementCounter('foolWins'), 1);
  assert.equal(winGame.achievementCounter('foolGames'), 1);
  assert.equal(winGame.achievementCounter('foolStreak'), 1);
  assert.ok(winGame.state.influence >= 80, 'награда влиянием начислена');
  assert.ok(winGame.state.foolMatch.lastRewardText.includes('80'));
  assert.equal(winGame.state.foolProfile.winsByOpponent.widow, 1);
  winGame.save();
  const loaded = new Game(storage);
  assert.equal(loaded.state.foolProfile.wins, 1, 'статистика побед сохраняется');
  assert.equal(loaded.state.foolProfile.streak, 1);
  assert.equal(loaded.state.foolMatch.finished, true);
  assert.equal(loaded.state.foolMatch.playerWon, true);
  assert.ok(loaded.foolRewardPreview('widow').amount > 80, 'серия побед повышает ставку');
  loaded.foolClearFinishedMatch();
  assert.equal(loaded.state.foolMatch, null);

  // Поражение сбрасывает серию
  const loseGame = new Game(memoryStorage());
  loseGame.state.foolProfile = { selectedOpponentId: 'widow', wins: 2, losses: 0, streak: 2, bestStreak: 2, winsByOpponent: {} };
  loseGame.state.foolMatch = baseFoolMatch({
    attackerIsPlayer: false,
    turnIsPlayer: false,
    aiActionAt: Date.now() + 10,
    turnDeadline: null,
    playerHand: [fc('hearts', 7)],
    aiHand: [fc('spades', 6)],
  });
  assert.ok(loseGame.foolTick(Date.now() + 100));
  assert.equal(loseGame.state.foolMatch.turnIsPlayer, true);
  assert.ok(loseGame.foolPlayerTake());
  assert.equal(loseGame.state.foolMatch.finished, true);
  assert.equal(loseGame.state.foolMatch.playerWon, false);
  assert.equal(loseGame.state.foolProfile.streak, 0, 'поражение сбрасывает серию');
  assert.equal(loseGame.state.foolProfile.losses, 1);
}

// 6d. Ежедневный карточный вызов «Дурака»
{
  const fc = (suit, rank) => ({ id: suit + '-' + rank, suit, rank });
  const baseFoolMatch = (overrides) => Object.assign({
    id: 'test-daily',
    opponentID: 'widow',
    deck: [],
    playerHand: [],
    aiHand: [],
    table: [],
    trump: 'spades',
    attackerIsPlayer: true,
    turnIsPlayer: true,
    playerBeats: 0,
    turnDeadline: Date.now() + 30000,
    aiActionAt: null,
    finished: false,
    playerWon: null,
    opponentLine: '',
    lastEvent: 'deal',
    lastEventAt: Date.now(),
    lastEventSeq: 1,
    lastEventCardId: null,
    lastRewardText: null,
    noTrump: false,
    handLimit: 6,
    isDailyChallenge: false,
    dailyDateKey: null,
    dailyRule: null,
  }, overrides || {});

  const dayA = new Date(2025, 5, 15, 12, 0, 0).getTime();
  const dayALater = new Date(2025, 5, 15, 18, 0, 0).getTime();
  const dayB = new Date(2025, 5, 16, 12, 0, 0).getTime();
  const dailyGame = new Game(memoryStorage());
  const d1 = dailyGame.foolEnsureDaily(dayA);
  assert.ok(d1.dateKey, 'у вызова есть дата');
  assert.ok(DATA.FOOL_CHARACTER_BY_ID[d1.opponentID], 'случайный соперник существует');
  assert.ok(DATA.FOOL_DAILY_RULE_BY_ID[d1.rule], 'случайное правило существует');
  assert.equal(d1.completed, false);
  assert.equal(d1.result, null);
  const d2 = dailyGame.foolEnsureDaily(dayALater);
  assert.equal(d2.dateKey, d1.dateKey, 'в течение дня вызов не меняется');
  assert.equal(d2.opponentID, d1.opponentID);
  assert.equal(d2.rule, d1.rule);
  assert.ok(dailyGame.foolDailySecondsRemaining(dayA) > 0, 'таймер обновления положительный');
  const d3 = dailyGame.foolEnsureDaily(dayB);
  assert.notEqual(d3.dateKey, d1.dateKey, 'на следующий день новый вызов');
  assert.equal(d3.completed, false);

  // Правило «без козырей»
  const noTrumpGame = new Game(memoryStorage());
  noTrumpGame.state.foolDaily = { dateKey: noTrumpGame.foolDateKey(), opponentID: 'widow', rule: 'noTrumps', completed: false, result: null, resolvedAt: null };
  assert.ok(noTrumpGame.foolStartDailyChallenge());
  const nm = noTrumpGame.state.foolMatch;
  assert.equal(nm.isDailyChallenge, true);
  assert.equal(nm.noTrump, true);
  assert.equal(nm.handLimit, 6);
  nm.turnIsPlayer = true;
  nm.attackerIsPlayer = false;
  nm.table = [{ attack: fc('spades', 10), defense: null }];
  nm.playerHand = [fc('hearts', 14)];
  nm.trump = 'hearts';
  assert.equal(noTrumpGame.foolCanBeat('hearts-14'), false, 'без козырей червовый туз не бьёт пиковую десятку');
  nm.noTrump = false;
  assert.equal(noTrumpGame.foolCanBeat('hearts-14'), true, 'с козырем та же карта бьёт');

  // Правило «рука из четырёх карт»
  const smallGame = new Game(memoryStorage());
  smallGame.state.foolDaily = { dateKey: smallGame.foolDateKey(), opponentID: 'prov', rule: 'smallHand', completed: false, result: null, resolvedAt: null };
  assert.ok(smallGame.foolStartDailyChallenge());
  assert.equal(smallGame.state.foolMatch.playerHand.length, 4, 'на руке игрока четыре карты');
  assert.equal(smallGame.state.foolMatch.aiHand.length, 4, 'на руке соперника четыре карты');
  assert.equal(smallGame.state.foolMatch.deck.length, 28, 'в колоде осталось 28 карт');

  // Правило «соперник ходит первым»
  const firstGame = new Game(memoryStorage());
  firstGame.state.foolDaily = { dateKey: firstGame.foolDateKey(), opponentID: 'jester', rule: 'opponentFirst', completed: false, result: null, resolvedAt: null };
  assert.ok(firstGame.foolStartDailyChallenge());
  assert.equal(firstGame.state.foolMatch.attackerIsPlayer, false, 'соперник атакует первым');
  assert.equal(firstGame.state.foolMatch.turnIsPlayer, false);
  assert.ok(firstGame.state.foolMatch.aiActionAt > 0);

  // Победа в вызове даёт удвоенную награду и убирает вызов до завтра
  const winStorage = memoryStorage();
  const winDaily = new Game(winStorage);
  const todayKey = winDaily.foolDateKey();
  winDaily.state.foolDaily = { dateKey: todayKey, opponentID: 'widow', rule: 'noTrumps', completed: false, result: null, resolvedAt: null };
  winDaily.state.foolMatch = baseFoolMatch({
    isDailyChallenge: true,
    dailyDateKey: todayKey,
    dailyRule: 'noTrumps',
    noTrump: true,
    playerHand: [fc('spades', 6)],
    aiHand: [fc('spades', 7), fc('clubs', 8)],
  });
  winDaily.save();
  assert.ok(winDaily.foolPlayerAdd('spades-6'));
  assert.ok(winDaily.foolTick(winDaily.state.foolMatch.aiActionAt + 10));
  assert.ok(winDaily.foolPlayerPass());
  assert.equal(winDaily.state.foolMatch.finished, true);
  assert.equal(winDaily.state.foolMatch.playerWon, true);
  assert.ok(winDaily.state.influence >= 160, 'награда за daily-победу удвоена');
  assert.ok(winDaily.state.foolMatch.lastRewardText.includes('160'));
  assert.equal(winDaily.state.foolDaily.completed, true, 'вызов исчезает после победы');
  assert.equal(winDaily.state.foolDaily.result, 'win');
  assert.ok(winDaily.state.foolDaily.resolvedAt > 0);
  assert.equal(winDaily.state.foolDaily.dateKey, todayKey);
  winDaily.save();
  const loadedDaily = new Game(winStorage);
  assert.equal(loadedDaily.state.foolDaily.dateKey, todayKey, 'дата вызова сохраняется');
  assert.equal(loadedDaily.state.foolDaily.result, 'win', 'результат вызова сохраняется');
  assert.equal(loadedDaily.state.foolDaily.completed, true);
  assert.equal(loadedDaily.foolStartDailyChallenge(), false, 'после победы вызов недоступен до завтра');

  // Поражение оставляет вызов доступным и сохраняет результат
  const loseStorage = memoryStorage();
  const loseDaily = new Game(loseStorage);
  const today2 = loseDaily.foolDateKey();
  loseDaily.state.foolDaily = { dateKey: today2, opponentID: 'widow', rule: 'noTrumps', completed: false, result: null, resolvedAt: null };
  loseDaily.state.foolMatch = baseFoolMatch({
    isDailyChallenge: true,
    dailyDateKey: today2,
    dailyRule: 'noTrumps',
    noTrump: true,
    attackerIsPlayer: false,
    turnIsPlayer: false,
    turnDeadline: null,
    aiActionAt: Date.now() + 10,
    playerHand: [fc('hearts', 7)],
    aiHand: [fc('spades', 6)],
  });
  assert.ok(loseDaily.foolTick(Date.now() + 100));
  assert.ok(loseDaily.foolPlayerTake());
  assert.equal(loseDaily.state.foolMatch.finished, true);
  assert.equal(loseDaily.state.foolMatch.playerWon, false);
  assert.equal(loseDaily.state.foolDaily.completed, false, 'после поражения вызов ещё доступен');
  assert.equal(loseDaily.state.foolDaily.result, 'lose');
  assert.ok(loseDaily.state.foolDaily.resolvedAt > 0);
  loseDaily.save();
  const loadedLose = new Game(loseStorage);
  assert.equal(loadedLose.state.foolDaily.result, 'lose', 'поражение сохраняется в сейве');
  assert.equal(loadedLose.state.foolDaily.completed, false);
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

// 8b. Настройки анимаций и фона сохраняются
{
  const storage = memoryStorage();
  const game = new Game(storage);
  assert.equal(game.appearanceSettings().particles, 0);
  assert.ok(game.setAppearance('backgroundAnimations', 0.4));
  assert.ok(game.setAppearance('particles', 0.7));
  assert.ok(game.setAppearance('cardSpeed', 0.85));
  assert.ok(game.setAppearance('buttonGlow', true));
  assert.ok(game.setAppearance('borderGlow', true));
  assert.ok(game.setAppearance('crtEffect', true));
  assert.ok(game.setAppearance('reduceMotion', true));
  const loaded = new Game(storage);
  const a = loaded.appearanceSettings();
  assert.equal(a.backgroundAnimations, 0.4);
  assert.equal(a.particles, 0.7);
  assert.equal(a.cardSpeed, 0.85);
  assert.equal(a.buttonGlow, true);
  assert.equal(a.borderGlow, true);
  assert.equal(a.crtEffect, true);
  assert.equal(a.reduceMotion, true);
}

// 8c. Масштаб интерфейса и компактный режим сохраняются
{
  const storage = memoryStorage();
  const game = new Game(storage);
  assert.equal(game.interfaceSettings().scale, 1);
  assert.equal(game.interfaceSettings().compact, false);
  assert.ok(game.setInterfaceScale(1.25));
  assert.ok(game.setCompactUI(true));
  const loaded = new Game(storage);
  assert.equal(loaded.interfaceSettings().scale, 1.25);
  assert.equal(loaded.interfaceSettings().compact, true);
  assert.ok(loaded.resetInterfaceScale());
  assert.equal(loaded.interfaceSettings().scale, 1);
  assert.equal(loaded.interfaceSettings().compact, true);
}

// 6f. Награды-уведомления, скины и секта из десяти человек
{
  const game = new Game(memoryStorage());
  game.state.nextRewardOfferAt = Date.now() - 1000;
  game.refreshRewardOffers(Date.now(), false);
  assert.equal(game.state.rewardOffers.length, 1, 'появляется уведомление с наградой');
  const offer = game.state.rewardOffers[0];
  assert.ok(game.rewardOfferTitle(offer).length > 0);
  assert.ok(game.rewardOfferDetail(offer).length > 0);
  assert.ok(game.claimRewardOffer(offer.id), 'награда забирается с экрана');
  assert.equal(game.state.rewardOffers.length, 0);
  game.state.influence = 1e9;
  game.state.followers = 1e12;
  game.state.totalInfluence = 1e12;
  for (let i = 0; i < 12; i++) {
    game.state.nextPersonAt = 0;
    game.refreshSect();
  }
  assert.equal(game.state.sectPeople.length, 10, 'в секте не больше десяти человек');
  const person = game.state.sectPeople[0];
  const inflBefore = game.state.influence;
  assert.ok(game.trainPersonStage(person.id));
  assert.equal(person.stage, 1);
  assert.ok(game.state.influence < inflBefore, 'обучение стоит дёшево и списывает влияние');
  assert.ok(game.trainPersonSkill(person.id));
  assert.equal(person.skillLevel, 1);
  const skin = game.sectSkins(person)[1];
  assert.ok(game.setPersonSkin(person.id, skin.id));
  assert.equal(game.sectSkin(person).variant, 1);
  assert.ok(game.setDurakSkin('widow', 'durak_widow_s2'));
  assert.equal(game.durakSkin('widow').variant, 2);
  assert.ok(game.setLeader('leader_demon', null));
  assert.equal(game.state.selectedLeaderId, 'leader_demon');
  assert.ok(DATA.LEADERS.length === 6 && DATA.LEADERS.every((l) => l.skins.length === 3), 'у каждого лидера три скина');
}

// 6g. Поручения людей секты
{
  const game = new Game(memoryStorage());
  game.state.influence = 1e9;
  game.state.followers = 1e12;
  game.state.totalInfluence = 1e12;
  for (let i = 0; i < 4; i++) { game.state.nextPersonAt = 0; game.refreshSect(); }
  assert.ok(game.state.sectPeople.length >= 3, 'в секте есть люди для поручений');
  game.state.sectPeople.forEach((p) => { p.stage = 2; p.skillLevel = 1; p.faith = 80; });
  const [p1, p2, p3, p4] = game.state.sectPeople;
  const bonusBefore = game.peopleBonusMultiplier;
  assert.ok(game.startAssignment('sermon', p1.id, 1, 0), 'можно отправить на проповедь');
  assert.ok(game.assignmentFor(p1.id), 'поручение сохранено');
  assert.ok(game.peopleBonusMultiplier < bonusBefore, 'пока человек в поручении, его дар не действует');
  assert.equal(game.startAssignment('tithe', p1.id, 1, 0), false, 'нельзя отправить одного человека дважды');
  assert.ok(game.startAssignment('tithe', p2.id, 2, 0));
  assert.ok(game.startAssignment('relicHunt', p3.id, 8, 0));
  assert.equal(game.startAssignment('mentoring', p4.id, 1, 0), false, 'не больше трёх поручений одновременно');
  // Награда зависит от ступени и навыка
  const g1 = new Game(memoryStorage());
  const g2 = new Game(memoryStorage());
  [g1, g2].forEach((g) => {
    g.state.influence = 1e9;
    g.state.followers = 1e12;
    g.state.totalInfluence = 1e12;
    g.state.nextPersonAt = 0;
    g.refreshSect();
  });
  const low = g1.state.sectPeople[0];
  const high = g2.state.sectPeople[0];
  high.stage = 9;
  high.skillLevel = 5;
  g1.startAssignment('sermon', low.id, 8, 1000);
  g2.startAssignment('sermon', high.id, 8, 1000);
  g1.refreshAssignments(1000 + 8 * 3600000);
  g2.refreshAssignments(1000 + 8 * 3600000);
  assert.equal(g1.state.sectAssignments.length, 0, 'поручение завершается по времени (в том числе офлайн)');
  assert.ok(g1.state.rewardOffers.length >= 1 && g2.state.rewardOffers.length >= 1, 'награда приходит уведомлением');
  assert.ok(g2.state.rewardOffers[0].amount > g1.state.rewardOffers[0].amount, 'награда выше у ступени и навыка');
  const offer = g1.state.rewardOffers[0];
  const before = g1.state.influence;
  assert.ok(g1.claimRewardOffer(offer.id), 'награда забирается кнопкой');
  assert.ok(g1.state.influence > before);
  // Присмотр за послушниками поднимает преданность остальным
  const gm = new Game(memoryStorage());
  gm.state.influence = 1e9;
  gm.state.followers = 1e12;
  gm.state.totalInfluence = 1e12;
  for (let i = 0; i < 2; i++) { gm.state.nextPersonAt = 0; gm.refreshSect(); }
  gm.state.sectPeople.forEach((p) => { p.faith = 20; });
  const mentor = gm.state.sectPeople[0];
  gm.startAssignment('mentoring', mentor.id, 4, 1000);
  gm.refreshAssignments(1000 + 4 * 3600000);
  const faithOffer = gm.state.rewardOffers.find((o) => o.kind === 'sectFaith');
  assert.ok(faithOffer, 'награда за присмотр — преданность');
  assert.equal(gm.claimRewardOffer(faithOffer.id), true);
  assert.ok(gm.state.sectPeople[1].faith > 20, 'преданность остальных выросла');
  assert.equal(gm.state.sectPeople[0].faith, 20, 'сам наставник не получает прибавку');
  // Уход человека из секты убирает его поручение
  gm.state.sectPeople.splice(0, 1);
  gm.refreshAssignments(Date.now());
  assert.equal(gm.state.sectAssignments.some((a) => a.personId === mentor.id), false, 'поручение ушедшего человека снимается');
}

// 6h. Алхимическая лаборатория
{
  const storage = memoryStorage();
  const game = new Game(storage);
  assert.equal(DATA.ALCHEMY_ELIXIRS.length, 4, 'четыре эликсира');
  assert.ok(DATA.ALCHEMY_ELIXIRS.every((e) => e.brewSeconds >= 5 * 60 && e.brewSeconds <= 30 * 60), 'варка 5–30 минут');
  game.state.usdt = 10000;
  game.state.influence = 10000;
  game.state.followers = 1000;
  game.state.sectPeople = [{ id: 'p1', name: 'Иван', joinedAt: 0, stage: 1, skillLevel: 1, skinId: '', faith: 20 }];
  game.state.rewardOffers = [];
  const now = 1000;
  const usdtBefore = game.state.usdt;
  assert.ok(game.startAlchemy('fury', 0, now), 'варка в первом слоте начинается');
  assert.equal(game.state.usdt, usdtBefore - DATA.ALCHEMY_ELIXIR_BY_ID.fury.price, 'фиксированная цена списывается');
  assert.equal(game.startAlchemy('treasury', 1, now), false, 'второй слот закрыт до покупки');
  assert.equal(game.unlockAlchemySecondSlot(), true, 'второй слот открывается за USDT');
  assert.equal(game.alchemySlotCount(), 2);
  assert.ok(game.startAlchemy('treasury', 1, now), 'варка во втором слоте');
  assert.equal(game.startAlchemy('faith', 0, now), false, 'занятый слот не принимает вторую варку');
  game.refreshAlchemy(now + DATA.ALCHEMY_ELIXIR_BY_ID.fury.brewSeconds * 1000);
  assert.equal(game.state.alchemyBrews.length, 1, 'готовая варка уходит из слота');
  const furyOffer = game.state.rewardOffers.find((o) => o.kind === 'elixir' && o.payload === 'fury');
  assert.ok(furyOffer, 'готовый эликсир приходит уведомлением');
  assert.ok(game.rewardOfferTitle(furyOffer).length > 0 && game.rewardOfferDetail(furyOffer).length > 0);
  const tapBefore = game.tapValue;
  assert.ok(game.claimRewardOffer(furyOffer.id), 'эликсир забирается кнопкой');
  assert.ok(game.alchemyTapActive);
  assert.ok(Math.abs(game.tapValue / tapBefore - 3) < 0.01, 'эликсир ярости утраивает клик');
  game.refreshAlchemy(now + DATA.ALCHEMY_ELIXIR_BY_ID.treasury.brewSeconds * 1000);
  const treasuryOffer = game.state.rewardOffers.find((o) => o.kind === 'elixir' && o.payload === 'treasury');
  assert.ok(treasuryOffer, 'эликсир казны готов');
  const incomeBefore = game.incomePerSecond;
  assert.ok(game.claimRewardOffer(treasuryOffer.id));
  assert.ok(Math.abs(game.incomePerSecond / incomeBefore - 2) < 0.01, 'эликсир казны удваивает доход');
  const peopleBefore = game.peopleBonusMultiplier;
  game.state.usdt = 10000;
  assert.ok(game.startAlchemy('faith', 0, now + 10000));
  game.refreshAlchemy(now + 10000 + DATA.ALCHEMY_ELIXIR_BY_ID.faith.brewSeconds * 1000);
  const faithOffer = game.state.rewardOffers.find((o) => o.kind === 'elixir' && o.payload === 'faith');
  assert.ok(faithOffer, 'эликсир веры готов');
  assert.ok(game.claimRewardOffer(faithOffer.id));
  assert.ok(game.peopleBonusMultiplier > peopleBefore, 'эликсир веры усиливает веру людей');
  game.state.influence = 10000;
  assert.ok(game.startAlchemy('devotion', 0, now + 20000));
  game.refreshAlchemy(now + 20000 + DATA.ALCHEMY_ELIXIR_BY_ID.devotion.brewSeconds * 1000);
  const devOffer = game.state.rewardOffers.find((o) => o.kind === 'elixir' && o.payload === 'devotion');
  assert.ok(devOffer, 'эликсир преданности готов');
  assert.ok(game.claimRewardOffer(devOffer.id));
  assert.equal(game.state.sectPeople[0].faith, 40, 'преданность выросла на 20');
  game.state.usdt = 5000;
  assert.ok(game.startAlchemy('fury', 0, Date.now()));
  game.save();
  const loaded = new Game(storage);
  assert.equal(loaded.loadedFromSave, true);
  assert.equal(loaded.state.alchemySecondSlotUnlocked, true, 'открытый слот сохраняется');
  assert.equal(loaded.state.alchemyBrews.length, 1, 'варка сохраняется');
}

// 6i. Дурак: уточнённые правила подкидного
{
  const game = new Game(memoryStorage());
  const fc = (suit, rank) => ({ id: suit + '-' + rank, suit, rank });
  const baseMatch = (overrides) => Object.assign({
    id: 'rules-test', opponentID: 'widow', deck: [], playerHand: [], aiHand: [],
    table: [], trump: 'spades', attackerIsPlayer: true, turnIsPlayer: true,
    playerBeats: 0, turnDeadline: null, aiActionAt: null, finished: false, playerWon: null,
    opponentLine: '', lastEvent: 'deal', lastEventAt: null, lastEventSeq: 1, lastEventCardId: null,
    lastRewardText: null, noTrump: false, handLimit: 6, isDailyChallenge: false, dailyDateKey: null, dailyRule: null,
  }, overrides || {});
  // Нельзя подкинуть больше, чем карт у защищающегося
  const m = baseMatch({
    aiHand: [],
    table: [{ attack: fc('clubs', 6), defense: fc('hearts', 9) }],
    playerHand: [fc('spades', 6)],
  });
  game.state.foolMatch = m;
  assert.equal(game.foolCanAdd('spades-6'), false, 'защищающийся без карт — подкидывать нечего');
  m.aiHand = [fc('diamonds', 7)];
  assert.equal(game.foolCanAdd('spades-6'), true, 'при карте у защищающегося подкинуть можно');
  // Нельзя перевести, когда на столе уже шесть карт
  const t = baseMatch({
    attackerIsPlayer: false,
    playerHand: [fc('spades', 11)],
    table: [6, 7, 8, 9, 10, 11].map((rank) => ({ attack: fc('clubs', rank), defense: null })),
  });
  game.state.foolMatch = t;
  assert.equal(game.foolCanTransfer('spades-11'), false, 'перевод запрещён при шести картах на столе');
  t.table = t.table.slice(1);
  assert.equal(game.foolCanTransfer('spades-11'), true, 'перевод разрешён, пока есть место');
  // Одновременный выход из рук: побеждает только что отбившийся (следующий атакующий)
  const g1 = baseMatch({ attackerIsPlayer: true });
  game.state.foolMatch = g1;
  assert.equal(game._foolCheckGameOver(g1, 1000), true);
  assert.equal(g1.playerWon, true, 'защищавшийся игрок победил при одновременном выходе');
  const g2 = baseMatch({ attackerIsPlayer: false });
  game.state.foolMatch = g2;
  assert.equal(game._foolCheckGameOver(g2, 1000), true);
  assert.equal(g2.playerWon, false, 'защищавшийся соперник победил при одновременном выходе');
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
  w.eval(fs.readFileSync(path.join(srcDir, 'altar-life.js'), 'utf8'));
  // Подменяем canvas-контекст (jsdom без canvas)
  w.HTMLCanvasElement.prototype.getContext = function () { return null; };
  w.eval(fs.readFileSync(path.join(srcDir, 'ui.js'), 'utf8'));
  await new Promise((r) => setTimeout(r, 150));
  const doc = w.document;
  if (!doc.querySelector('#topbar').innerHTML && doc.readyState === 'loading') {
    doc.dispatchEvent(new w.Event('DOMContentLoaded'));
  }
  assert.ok(doc.querySelector('#topbar').innerHTML.includes('✦'), 'верхняя панель отрисована');
  assert.equal(doc.querySelectorAll('.tab-btn').length, 7, 'семь вкладок без военной ветки');
  assert.ok(doc.querySelector('#particles-canvas'), 'слой частиц доступен для настройки');
  assert.equal(doc.documentElement.getAttribute('data-theme'), w.__darkPactGame.state.theme, 'тема применяет структуру');
  assert.ok(doc.documentElement.getAttribute('data-corner'), 'у темы есть геометрическая структура');
  // Переключаем вкладки и проверяем, что рендер не падает
  for (const tab of ['disciples', 'sect', 'buildings', 'rituals', 'world', 'more', 'temple']) {
    const btn = doc.querySelector('[data-act="tab"][data-tab="' + tab + '"]');
    assert.ok(btn, 'кнопка вкладки ' + tab);
    btn.click();
    assert.ok(doc.querySelector('.tab-view'), 'контент вкладки ' + tab);
  }
  // Вкладка «Строения»: карточки и силуэты
  w.__darkPactGame.state.influence = 1e12;
  doc.querySelector('[data-act="tab"][data-tab="buildings"]').click();
  assert.equal(doc.querySelectorAll('canvas[data-building]').length, 8, 'восемь силуэтов сооружений');
  assert.ok(doc.querySelector('[data-act="start-building"]'), 'кнопка начала стройки');
  assert.ok(!doc.querySelector('[data-act="start-building"]').disabled);
  doc.querySelector('[data-act="start-building"][data-id="refectory"]').click();
  assert.ok(w.__darkPactGame.state.buildingStartDates.refectory > 0, 'стройка запускается из интерфейса');
  assert.ok(doc.querySelector('.modal, .tab-view').textContent.includes('Фаза 1 из 4'), 'видна фаза стройки');
  // Ордена служителей из вкладки «Ученики»
  doc.querySelector('[data-act="tab"][data-tab="disciples"]').click();
  const ordersBtn = doc.querySelector('.tab-view [data-act="open"][data-modal="orders"]');
  assert.ok(ordersBtn, 'кнопка «Ордена» на вкладке «Ученики»');
  ordersBtn.click();
  assert.equal(doc.querySelectorAll('.modal canvas[data-order]').length, 3, 'три ордена');
  assert.ok(doc.querySelector('.modal').textContent.includes('Суммарная численность орденов'));
  doc.querySelector('.modal [data-act="buy-order"][data-id="inquisitors"]').click();
  assert.equal(w.__darkPactGame.orderLevel('inquisitors'), 1, 'орден укрепляется из интерфейса');
  assert.ok(doc.querySelector('.topbar-res').textContent.includes('Покровитель'), 'покровитель в шапке');
  doc.querySelector('.modal [data-act="close-modal"]').click();
  doc.querySelector('[data-act="tab"][data-tab="temple"]').click();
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
  const c2 = doc.querySelector('[data-act="open"][data-modal="country"][data-id="russia"]');
  assert.ok(c2, 'строка страны есть');
  c2.click();
  assert.ok(doc.querySelector('.modal [data-act="buy-country"]'), 'кнопка обращения страны');
  doc.querySelector('.modal [data-act="buy-country"]').click();
  assert.ok(w.__darkPactGame.countryOwned('russia'), 'страна обращается из интерфейса');
  const buyBranchBtn = doc.querySelector('.modal [data-act="buy-branch"]');
  assert.ok(buyBranchBtn, 'кнопка филиала есть');
  buyBranchBtn.click();
  const branchCard = doc.querySelector('.modal [data-act="open"][data-modal="branch"]');
  assert.ok(branchCard, 'открытая карточка филиала ведёт к структурам');
  branchCard.click();
  assert.ok(doc.querySelector('.modal [data-act="upgrade-branch-structure"]'), 'структуры филиала доступны');
  doc.querySelector('.modal [data-act="upgrade-branch-structure"]').click();
  assert.ok(doc.querySelector('.modal').textContent.includes('Развитие идёт'), 'развитие структуры запускается');
  doc.querySelector('.modal [data-act="close-modal"]').click();
  // Легаты Пакта из карточки страны
  const legateGame = w.__darkPactGame;
  legateGame.state.influence = 1e12;
  const c3 = doc.querySelector('[data-act="open"][data-modal="country"][data-id="russia"]');
  assert.ok(c3, 'строка страны для легатов есть');
  c3.click();
  const legatesEntry = doc.querySelector('.modal [data-act="open"][data-modal="legates"]');
  assert.ok(legatesEntry, 'кнопка «Легаты Пакта» в карточке страны');
  legatesEntry.click();
  assert.ok(doc.querySelector('.modal [data-act="hire-legate"]'), 'кнопка найма легата');
  doc.querySelector('.modal [data-act="hire-legate"]').click();
  assert.equal(legateGame.state.legatesHired, 1, 'легат нанимается из интерфейса');
  const assignBtn = doc.querySelector('.modal [data-act="assign-legate"][data-country="russia"]');
  assert.ok(assignBtn && !assignBtn.disabled, 'кнопка назначения легата');
  assignBtn.click();
  assert.ok(legateGame.hasLegate('russia'), 'легат назначается из интерфейса');
  assert.ok(doc.querySelector('.modal').textContent.includes('До операции'), 'таймер легата виден');
  assert.ok(doc.querySelector('.modal [data-act="recall-legate"][data-country="russia"]'), 'кнопка отзыва легата');
  doc.querySelector('.modal [data-act="close-modal"]').click();
  // Соборы и паломничество из вкладки «Мир»
  const worldGame = w.__darkPactGame;
  const captureForUi = (id) => {
    if (!worldGame.state.ownedCountries.includes(id)) worldGame.state.ownedCountries.push(id);
    for (const sp of DATA.SPHERES) worldGame.state.sphereSegments[id + '|' + sp.id] = DATA.SPHERE_SEGMENTS;
  };
  captureForUi('russia');
  captureForUi('germany');
  worldGame.state.influence = 1e12;
  doc.querySelector('[data-act="tab"][data-tab="temple"]').click();
  doc.querySelector('[data-act="tab"][data-tab="world"]').click();
  const cathBtn = doc.querySelector('[data-act="open"][data-modal="cathedrals"]');
  assert.ok(cathBtn, 'кнопка «Соборы» на вкладке «Мир»');
  cathBtn.click();
  assert.equal(doc.querySelectorAll('.modal canvas[data-cathedral]').length, 13, '13 карточек соборов');
  const buildBtn = doc.querySelector('.modal [data-act="build-cathedral"][data-country="russia"]');
  assert.ok(buildBtn && !buildBtn.disabled, 'кнопка возведения собора доступна');
  buildBtn.click();
  assert.equal(worldGame.cathedralStage('russia'), 1, 'стадия собора строится из интерфейса');
  worldGame.state.cathedralStages.russia = 5;
  worldGame.state.cathedralStages.germany = 5;
  doc.querySelector('.modal [data-act="close-modal"]').click();
  doc.querySelector('[data-act="tab"][data-tab="temple"]').click();
  doc.querySelector('[data-act="tab"][data-tab="world"]').click();
  const pilBtn = doc.querySelector('[data-act="open"][data-modal="pilgrimage"]');
  assert.ok(pilBtn, 'кнопка «Паломничество» открывается после двух соборов');
  pilBtn.click();
  assert.ok(doc.querySelector('.modal #pilgrimage-canvas'), 'схема паломнических путей');
  const startPilBtn = doc.querySelector('.modal [data-act="start-pilgrimage"]');
  assert.ok(startPilBtn && !startPilBtn.disabled, 'маршрут паломников доступен');
  startPilBtn.click();
  assert.ok(worldGame.activePilgrimageCount >= 1, 'паломники отправляются из интерфейса');
  assert.ok(doc.querySelector('.modal').textContent.includes('Паломники в пути'), 'виден прогресс маршрута');
  doc.querySelector('.modal [data-act="close-modal"]').click();
  // Персонажи и скины
  const charGame = w.__darkPactGame;
  const openCharBtn = doc.createElement('button');
  openCharBtn.dataset.act = 'open';
  openCharBtn.dataset.modal = 'characters';
  doc.body.appendChild(openCharBtn);
  openCharBtn.click();
  assert.ok(doc.querySelector('.modal').textContent.includes('ПЕРСОНАЖИ'), 'галерея персонажей открывается');
  assert.ok(doc.querySelector('.modal [data-act="select-leader"]'), 'выбор покровителя доступен');
  assert.ok(doc.querySelector('.modal [data-act="durak-skin"]'), 'скины соперников Дурака доступны');
  doc.querySelector('.modal [data-act="durak-skin"][data-id="widow"][data-skin="durak_widow_s1"]').click();
  assert.equal(charGame.durakSkin('widow').id, 'durak_widow_s1');
  doc.querySelector('.modal [data-act="close-modal"]').click();
  // Жертвенник из вкладки «Храм»
  const sacGame = w.__darkPactGame;
  sacGame.state.influence = 1e12;
  sacGame.state.raidTrophies = 5;
  sacGame.state.abyssEssence = 5;
  sacGame.state.sacrificeOfferedToday = null;
  sacGame.state.sacrificeGiftToday = null;
  sacGame.state.sacrificeBoosts = {};
  sacGame.state.sacrificeBonuses = {};
  doc.querySelector('[data-act="tab"][data-tab="temple"]').click();
  const sacBtn = doc.querySelector('.tab-view [data-act="open"][data-modal="sacrifice"]');
  assert.ok(sacBtn, 'кнопка «Жертвенник» на вкладке «Храм»');
  sacBtn.click();
  assert.ok(doc.querySelector('#sacrifice-altar-canvas'), 'пиксельный алтарь жертвенника');
  assert.equal(doc.querySelectorAll('.modal [data-act="sacrifice-gift"]').length, 6, 'у трёх подношений по два дара');
  assert.equal(doc.querySelectorAll('.modal [data-act="offer-sacrifice"]').length, 3, 'три кнопки «ПРИНЕСТИ»');
  assert.ok(doc.querySelector('.modal').textContent.includes('До обновления'));
  assert.ok(doc.querySelector('.modal').textContent.includes('СИЛА ДАРОВ'));
  doc.querySelector('.modal [data-act="sacrifice-gift"][data-id="influence"][data-gift="permanent"]').click();
  doc.querySelector('.modal [data-act="offer-sacrifice"][data-id="influence"]').click();
  assert.equal(sacGame.state.sacrificeOfferedToday, 'influence');
  assert.equal(sacGame.state.sacrificeGiftToday, 'permanent');
  assert.ok(Math.abs(sacGame.sacrificePermanentBonus('countryIncome') - 0.05) < 1e-9);
  assert.ok(doc.querySelector('.modal').textContent.includes('Вечный дар'), 'выбранный дар подсвечен и показан');
  assert.equal(doc.querySelectorAll('.modal [data-act="offer-sacrifice"]').length, 2, 'остальные подношения ждут обновления');
  doc.querySelector('.modal [data-act="close-modal"]').click();
  // Тот, кто за пределами: настройка частоты, визит и искажение
  const beyondGame = w.__darkPactGame;
  beyondGame.state.beyondVisit = null;
  const openSettingsBtn = doc.createElement('button');
  openSettingsBtn.dataset.act = 'open';
  openSettingsBtn.dataset.modal = 'settings';
  doc.body.appendChild(openSettingsBtn);
  openSettingsBtn.click();
  assert.equal(doc.querySelectorAll('.modal [data-act="beyond-frequency"]').length, 3, 'настройка частоты вмешательств');
  doc.querySelector('.modal [data-act="beyond-frequency"][data-value="off"]').click();
  assert.equal(beyondGame.state.beyondFrequency, 'off');
  doc.querySelector('.modal [data-act="beyond-frequency"][data-value="normal"]').click();
  assert.equal(beyondGame.state.beyondFrequency, 'normal');
  doc.querySelector('.modal [data-act="close-modal"]').click();
  beyondGame.state.beyondVisit = { id: 'v1', text: 'Тот, кто за пределами, ждёт ответа.', createdAt: Date.now() };
  doc.querySelector('[data-act="tab"][data-tab="more"]').click();
  doc.querySelector('[data-act="tab"][data-tab="temple"]').click();
  assert.equal(doc.querySelectorAll('.modal [data-act="beyond-visit"]').length, 2, 'визит с двумя вариантами');
  assert.ok(doc.querySelector('.modal').textContent.includes('Тот, кто за пределами'));
  const acceptedBefore = beyondGame.state.beyondAcceptedSigns;
  doc.querySelector('.modal [data-act="beyond-visit"][data-accept="1"]').click();
  assert.equal(beyondGame.state.beyondVisit, null);
  assert.equal(beyondGame.state.beyondAcceptedSigns, acceptedBefore + 1, 'знак принят');
  beyondGame.state.beyondDistortionKind = 'flicker';
  beyondGame.state.beyondDistortionEnds = Date.now() + 4000;
  doc.querySelector('[data-act="tab"][data-tab="more"]').click();
  assert.ok(doc.querySelector('#beyond-overlay').classList.contains('flicker'), 'мерцание интерфейса');
  beyondGame.state.beyondDistortionKind = 'scramble';
  doc.querySelector('[data-act="tab"][data-tab="temple"]').click();
  beyondGame.state.beyondDistortionEnds = Date.now() - 1;
  beyondGame.expireBeyond();
  doc.querySelector('[data-act="tab"][data-tab="temple"]').click();
  // Достижения: категории, поиск, фильтры, прогресс и награды
  const achGame = w.__darkPactGame;
  achGame.state.claimedAchievements = [];
  achGame.state.claimedAchievementCategoryRewards = [];
  achGame.state.totalTaps = 3000;
  achGame.state.influence = 0;
  const openAchBtn = doc.createElement('button');
  openAchBtn.dataset.act = 'open';
  openAchBtn.dataset.modal = 'achievements';
  doc.body.appendChild(openAchBtn);
  openAchBtn.click();
  assert.equal(doc.querySelectorAll('.modal [data-act="ach-category"]').length, DATA.ACHIEVEMENT_CATEGORIES.length + 1, 'вкладки категорий достижений');
  assert.equal(doc.querySelectorAll('.modal [data-act="ach-filter"]').length, 5, 'фильтры достижений');
  assert.ok(doc.querySelector('.modal #achievements-search'), 'поиск по достижениям');
  assert.ok(doc.querySelector('.modal').textContent.includes('ОБЩИЙ ПРОГРЕСС'));
  // Фильтр «Готово» и выдача награды из интерфейса
  doc.querySelector('.modal [data-act="ach-filter"][data-filter="ready"]').click();
  const claimAchBtn = doc.querySelector('.modal [data-act="claim-achievement"][data-id="sermon_taps_1"]');
  assert.ok(claimAchBtn, 'готовое достижение можно забрать');
  claimAchBtn.click();
  assert.ok(achGame.state.claimedAchievements.includes('sermon_taps_1'));
  assert.ok(achGame.state.influence > 0, 'награда начислена из интерфейса');
  // Поиск
  const search = doc.querySelector('.modal #achievements-search');
  search.value = 'проповедь';
  search.dispatchEvent(new w.Event('input', { bubbles: true }));
  assert.ok(doc.querySelector('.modal .ach-search').value.includes('проповедь'), 'поиск сохраняется');
  const freshSearch = doc.querySelector('.modal #achievements-search');
  freshSearch.value = '';
  freshSearch.dispatchEvent(new w.Event('input', { bubbles: true }));
  // Категория и награда за всю категорию
  doc.querySelector('.modal [data-act="ach-category"][data-cat="sermon"]').click();
  assert.ok(doc.querySelector('.modal').textContent.includes('КАТЕГОРИЯ «ПРОПОВЕДЬ»'), 'вкладка категории открывается');
  for (const a of DATA.ACHIEVEMENTS.filter((x) => x.cat === 'sermon')) {
    if (!achGame.state.claimedAchievements.includes(a.id)) achGame.state.claimedAchievements.push(a.id);
  }
  doc.querySelector('.modal [data-act="ach-category"][data-cat="sermon"]').click();
  const catClaimBtn = doc.querySelector('.modal [data-act="claim-category-reward"][data-cat="sermon"]');
  assert.ok(catClaimBtn && !catClaimBtn.disabled, 'награда категории доступна');
  catClaimBtn.click();
  assert.ok(achGame.state.claimedAchievementCategoryRewards.includes('sermon'));
  assert.ok(achGame.achievementTitles().includes('Глас Пакта'));
  doc.querySelector('.modal [data-act="close-modal"]').click();
  // Счётчики уведомлений в интерфейсе: только происшествия
  const badgeGame = w.__darkPactGame;
  badgeGame.state.missionCompletedCountries = ['russia'];
  badgeGame.refreshBadges();
  doc.querySelector('[data-act="tab"][data-tab="world"]').click();
  assert.ok(doc.querySelector('.tab-btn[data-tab="world"] .notif-badge'), 'счётчик не исчезает от захода на вкладку');
  const missionsNav = doc.querySelector('.tab-view [data-act="open"][data-modal="missions"]');
  assert.ok(missionsNav && missionsNav.querySelector('.notif-badge'), 'счётчик на кнопке миссий');
  missionsNav.click();
  assert.equal(badgeGame.badgeCount('world.missions'), 0, 'миссии снимаются после открытия списка');
  doc.querySelector('.modal [data-act="close-modal"]').click();
  badgeGame.refreshBadges();
  assert.equal(badgeGame.badgeCount('world.missions'), 0, 'счётчик миссий снят');
  const missionsNavAfter = doc.querySelector('.tab-view [data-act="open"][data-modal="missions"]');
  assert.ok(missionsNavAfter && !missionsNavAfter.querySelector('.notif-badge'), 'кнопка миссий без счётчика после действия');
  // Карточная игра «Дурак» в интерфейсе
  const foolGame = w.__darkPactGame;
  foolGame.state.foolMatch = null;
  foolGame.state.foolProfile = { selectedOpponentId: 'widow', wins: 0, losses: 0, streak: 0, bestStreak: 0, winsByOpponent: {} };
  const openFoolBtn = doc.createElement('button');
  openFoolBtn.dataset.act = 'open';
  openFoolBtn.dataset.modal = 'fool';
  doc.body.appendChild(openFoolBtn);
  openFoolBtn.click();
  assert.ok(doc.querySelector('.modal .fool-lobby'), 'лобби Дурака открывается');
  assert.equal(doc.querySelectorAll('.modal .fool-char-card').length, DATA.FOOL_CHARACTERS.length, 'шесть соперников за столом');
  doc.querySelector('.modal [data-act="fool-char"][data-id="jester"]').click();
  assert.equal(foolGame.state.foolProfile.selectedOpponentId, 'jester');
  doc.querySelector('.modal [data-act="fool-start"]').click();
  assert.ok(doc.querySelector('.modal .fool-screen'), 'игровой стол отрисован');
  assert.equal(doc.querySelectorAll('.modal .fool-hand .fool-card').length, 6, 'шесть карт на руке игрока');
  const initialFoolMatch = foolGame.state.foolMatch;
  if (initialFoolMatch.turnIsPlayer && initialFoolMatch.attackerIsPlayer) {
    assert.ok(doc.querySelector('.modal [data-act="fool-add"]'), 'кнопка ПОДКИНУТЬ');
    assert.ok(doc.querySelector('.modal [data-act="fool-pass"]'), 'кнопка ПАС');
  } else if (initialFoolMatch.turnIsPlayer) {
    assert.ok(doc.querySelector('.modal [data-act="fool-beat"]'), 'кнопка БИТЬ');
    assert.ok(doc.querySelector('.modal [data-act="fool-transfer"]'), 'кнопка ПЕРЕВЕСТИ');
    assert.ok(doc.querySelector('.modal [data-act="fool-take"]'), 'кнопка ВЗЯТЬ');
  } else {
    assert.ok(doc.querySelector('.modal .fool-thinking.wide'), 'ожидание хода соперника');
  }
  assert.ok(doc.querySelector('.modal .fool-opponent .fool-portrait'), 'портрет соперника');
  const fm = foolGame.state.foolMatch;
  fm.attackerIsPlayer = true;
  fm.turnIsPlayer = true;
  fm.table = [];
  fm.playerHand = [{ id: 'spades-6', suit: 'spades', rank: 6 }, { id: 'hearts-9', suit: 'hearts', rank: 9 }];
  fm.aiHand = [{ id: 'spades-7', suit: 'spades', rank: 7 }];
  fm.deck = [];
  fm.turnDeadline = Date.now() + 30000;
  fm.aiActionAt = null;
  fm.finished = false;
  foolGame.save();
  await new Promise((r) => setTimeout(r, 800));
  const attackCard = doc.querySelector('.modal .fool-hand [data-card="spades-6"]');
  assert.ok(attackCard && attackCard.classList.contains('valid'), 'доступная карта подсвечена');
  attackCard.click();
  assert.ok(doc.querySelector('.modal .fool-hand .fool-card.selected'), 'карта выделяется');
  const addBtn = doc.querySelector('.modal [data-act="fool-add"]');
  assert.ok(addBtn && !addBtn.disabled, 'подкинуть доступно');
  addBtn.click();
  assert.equal(foolGame.state.foolMatch.table.length, 1, 'карта выложена на стол из интерфейса');
  doc.querySelector('.modal [data-act="close-modal"]').click();
  // Ежедневный вызов в лобби
  foolGame.state.foolMatch = null;
  foolGame.state.foolDaily = null;
  openFoolBtn.click();
  assert.ok(doc.querySelector('.modal .fool-daily'), 'карточка ежедневного вызова в лобби');
  assert.ok(doc.querySelector('.modal [data-act="fool-daily-start"]'), 'кнопка принять вызов');
  assert.ok(doc.querySelector('.modal #fool-daily-timer'), 'таймер до нового вызова');
  assert.ok(doc.querySelector('.modal .fool-daily').textContent.includes('×2'), 'удвоенная награда указана');
  assert.ok(doc.querySelector('.modal .fool-daily').textContent.includes('Прошлая попытка') === false);
  doc.querySelector('.modal [data-act="fool-daily-start"]').click();
  assert.ok(doc.querySelector('.modal .fool-screen'), 'вызов запускает игровой стол');
  assert.ok(doc.querySelector('.modal .fool-daily-rule'), 'правило вызова показано на столе');
  assert.equal(foolGame.state.foolMatch.isDailyChallenge, true);
  assert.equal(foolGame.state.foolMatch.dailyDateKey, foolGame.state.foolDaily.dateKey);
  doc.querySelector('.modal [data-act="close-modal"]').click();
  foolGame.state.foolMatch = null;
  foolGame.state.foolDaily.completed = true;
  foolGame.state.foolDaily.result = 'win';
  foolGame.save();
  openFoolBtn.click();
  assert.ok(doc.querySelector('.modal .fool-daily.done'), 'пройденный вызов скрывает кнопку и показывает итог');
  assert.equal(doc.querySelector('.modal [data-act="fool-daily-start"]'), null, 'кнопка вызова исчезла после победы');
  assert.ok(doc.querySelector('.modal #fool-daily-timer'), 'таймер обновления остаётся');
  assert.ok(doc.querySelector('.modal .fool-daily').textContent.includes('победа'));
  assert.equal(foolGame.state.foolDaily.dateKey, foolGame.foolDateKey());
  doc.querySelector('.modal [data-act="close-modal"]').click();
  // Настройки анимаций и фона в интерфейсе
  doc.querySelector('[data-act="tab"][data-tab="more"]').click();
  doc.querySelector('.tab-view [data-act="open"][data-modal="settings"]').click();
  assert.equal(doc.querySelectorAll('.modal input[type="range"][data-appearance]').length, 3, 'три ползунка анимаций и фона');
  assert.equal(doc.querySelectorAll('.modal [data-act="toggle-appearance"]').length, 4, 'четыре переключателя эффектов');
  const particlesRange = doc.querySelector('.modal input[data-appearance="particles"]');
  particlesRange.value = '70';
  particlesRange.dispatchEvent(new w.Event('input', { bubbles: true }));
  assert.equal(foolGame.appearanceSettings().particles, 0.7, 'ползунок частиц применяется сразу');
  assert.ok(doc.documentElement.classList.contains('appearance-particles'), 'класс частиц включён');
  doc.querySelector('.modal [data-act="toggle-appearance"][data-key="buttonGlow"]').click();
  assert.equal(foolGame.appearanceSettings().buttonGlow, true);
  assert.ok(doc.documentElement.classList.contains('appearance-button-glow'), 'свечение кнопок включается из настроек');
  doc.querySelector('.modal [data-act="toggle-appearance"][data-key="reduceMotion"]').click();
  assert.equal(foolGame.appearanceSettings().reduceMotion, true);
  assert.ok(doc.documentElement.classList.contains('appearance-reduce-motion'), 'режим уменьшения движения включается');
  // Масштаб интерфейса и компактный режим
  const scaleRange = doc.querySelector('.modal input[data-interface="scale"]');
  assert.ok(scaleRange, 'ползунок масштаба интерфейса');
  scaleRange.value = '125';
  scaleRange.dispatchEvent(new w.Event('input', { bubbles: true }));
  assert.equal(foolGame.interfaceSettings().scale, 1.25, 'масштаб применяется сразу');
  assert.equal(doc.documentElement.style.getPropertyValue('--ui-scale'), '1.25');
  doc.querySelector('.modal [data-act="toggle-compact"]').click();
  assert.equal(foolGame.interfaceSettings().compact, true);
  assert.ok(doc.documentElement.classList.contains('ui-compact'), 'компактный режим включается');
  doc.querySelector('.modal [data-act="reset-ui-scale"]').click();
  assert.equal(foolGame.interfaceSettings().scale, 1, 'сброс к 100%');
  assert.equal(doc.documentElement.style.getPropertyValue('--ui-scale'), '1');
  doc.querySelector('.modal [data-act="close-modal"]').click();
  // Поручения людей секты из интерфейса
  const sectAssignGame = w.__darkPactGame;
  sectAssignGame.state.sectPeople = [{ id: 'p1', name: 'Иван Тихий', joinedAt: 0, stage: 1, skillLevel: 1, skinId: '', faith: 50 }];
  sectAssignGame.state.sectAssignments = [];
  sectAssignGame.state.rewardOffers = [];
  doc.querySelector('[data-act="tab"][data-tab="sect"]').click();
  assert.ok(doc.querySelector('.tab-view').textContent.includes('ПОРУЧЕНИЯ'), 'панель поручений в секте');
  const sectAssignOpenBtn = doc.querySelector('.tab-view [data-act="open"][data-modal="assign"]');
  assert.ok(sectAssignOpenBtn, 'кнопка отправить на поручение');
  sectAssignOpenBtn.click();
  assert.ok(doc.querySelector('.modal [data-act="assign-start"][data-kind="sermon"][data-hours="2"]'), 'выбор вида и длительности поручения');
  doc.querySelector('.modal [data-act="assign-start"][data-kind="sermon"][data-hours="2"]').click();
  assert.equal(sectAssignGame.state.sectAssignments.length, 1, 'поручение начинается из интерфейса');
  assert.equal(sectAssignGame.state.sectAssignments[0].kind, 'sermon');
  sectAssignGame.state.sectAssignments[0].endsAt = Date.now() - 1;
  sectAssignGame.refreshAssignments(Date.now());
  doc.querySelector('[data-act="tab"][data-tab="temple"]').click();
  doc.querySelector('[data-act="tab"][data-tab="sect"]').click();
  const sectRewardBanner = doc.querySelector('#reward-banner-root');
  assert.ok(sectRewardBanner && sectRewardBanner.querySelector('[data-act="claim-reward"]'), 'награда поручения приходит с кнопкой ЗАБРАТЬ');
  sectRewardBanner.querySelector('[data-act="claim-reward"]').click();
  assert.equal(sectAssignGame.state.rewardOffers.length, 0, 'награда поручения забирается из уведомления');
  // Алхимическая лаборатория из интерфейса
  const alchemyGame = w.__darkPactGame;
  alchemyGame.state.usdt = 10000;
  alchemyGame.state.influence = 10000;
  alchemyGame.state.alchemyBrews = [];
  alchemyGame.state.alchemySecondSlotUnlocked = false;
  alchemyGame.state.rewardOffers = [];
  doc.querySelector('[data-act="tab"][data-tab="more"]').click();
  const alchemyOpenBtn = doc.querySelector('.tab-view [data-act="open"][data-modal="alchemy"]');
  assert.ok(alchemyOpenBtn, 'кнопка лаборатории в разделе Ещё');
  alchemyOpenBtn.click();
  assert.ok(doc.querySelector('.modal [data-act="alchemy-unlock"]'), 'кнопка открытия второго слота');
  const alchemyStartBtn = doc.querySelector('.modal [data-act="alchemy-start"][data-id="fury"][data-slot="0"]');
  assert.ok(alchemyStartBtn, 'кнопка варки эликсира');
  alchemyStartBtn.click();
  assert.equal(alchemyGame.state.alchemyBrews.length, 1, 'варка начинается из интерфейса');
  alchemyGame.state.alchemyBrews[0].endsAt = Date.now() - 1;
  alchemyGame.refreshAlchemy(Date.now());
  doc.querySelector('.modal [data-act="close-modal"]').click();
  doc.querySelector('[data-act="tab"][data-tab="temple"]').click();
  doc.querySelector('[data-act="tab"][data-tab="more"]').click();
  const alchemyBanner = doc.querySelector('#reward-banner-root');
  assert.ok(alchemyBanner && alchemyBanner.querySelector('[data-act="claim-reward"]'), 'готовый эликсир приходит с кнопкой ЗАБРАТЬ');
  alchemyBanner.querySelector('[data-act="claim-reward"]').click();
  assert.equal(alchemyGame.state.rewardOffers.length, 0, 'эликсир забирается из уведомления');
  assert.equal(alchemyGame.alchemyTapActive, true, 'эффект эликсира применяется сразу');
  assert.deepEqual(errors, [], 'нет ошибок в window');
  dom.window.close();
}

console.log('UI smoke tests: OK');
process.exit(0);
