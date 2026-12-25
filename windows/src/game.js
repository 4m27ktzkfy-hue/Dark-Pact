/* Dark Pact — игровой движок (порт iOS-версии на Windows/Electron) */
(function (root) {
  const DATA = root.DP_DATA || (typeof require !== 'undefined' ? require('./data.js') : {});
  const SAVE_KEY = 'darkpact_windows_save_v1';

  function nowMs() { return Date.now(); }
  function rand(a, b) { return a + Math.random() * (b - a); }
  function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }

  // ---------- Форматирование (как Fmt в iOS-версии) ----------
  const SUFFIXES = ['', 'К', 'М', 'Б', 'Т', 'Кв', 'Кн', 'Сх', 'Сп', 'Ок'];
  function mantissa(value, decimals) {
    let s = value.toFixed(decimals);
    s = s.replace('.', ',');
    if (decimals > 0) {
      while (s.endsWith('0')) s = s.slice(0, -1);
      if (s.endsWith(',')) s = s.slice(0, -1);
    }
    return s;
  }
  const Fmt = {
    n(value, decimals = 0) {
      let v = Math.max(0, Number(value) || 0);
      if (!isFinite(v)) return '∞';
      if (v < 1000) {
        if (decimals > 0) return mantissa(v, decimals);
        if (v < 10 && v !== Math.floor(v)) return mantissa(v, 1);
        return String(Math.floor(v));
      }
      let idx = 0;
      while (v >= 995 && idx < SUFFIXES.length - 1) { v /= 1000; idx += 1; }
      return mantissa(v, v < 100 ? 1 : 0) + SUFFIXES[idx];
    },
    rate(value) { return Fmt.n(value, 1); },
    duration(seconds) {
      const total = Math.max(0, Math.floor(seconds));
      const h = Math.floor(total / 3600);
      const m = Math.floor((total % 3600) / 60);
      if (h > 0) return h + ' ч ' + m + ' мин';
      if (m > 0) return m + ' мин';
      return total + ' с';
    },
    clock(seconds) {
      const s = Math.max(0, Math.ceil(seconds));
      return Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0');
    },
    date(ms) {
      const d = new Date(ms);
      const p = (x) => String(x).padStart(2, '0');
      return p(d.getDate()) + '.' + p(d.getMonth() + 1) + ' ' + p(d.getHours()) + ':' + p(d.getMinutes());
    },
  };

  function progressionCost(base, growth, level) {
    let value = base * Math.pow(growth, level) * 1.18;
    if (level > 2) value *= Math.pow(1.65, level - 2);
    return Math.ceil(value);
  }

  class Game {
    constructor(storage) {
      this.D = DATA;
      this.storage = storage || null;
      this.offlineGain = null;
      this.loadedFromSave = false;
      this._saveAccum = 0;
      this._lastTickAt = nowMs();
      this.state = this.defaultState();
      if (this.storage) {
        try {
          const raw = this.storage.getItem(SAVE_KEY);
          if (raw) {
            const saved = JSON.parse(raw);
            if (saved && typeof saved === 'object') {
              const base = this.defaultState();
              this.state = Object.assign(base, saved);
              this.loadedFromSave = true;
              this.normalizeLoaded();
            }
          }
        } catch (e) { /* повреждённое сохранение — начинаем заново */ }
      }
      this.ensureRaidStates();
      if (this.loadedFromSave) this.applyOfflineOnLoad();
      this.refreshThemes(false);
      this.refreshRelics(true);
    }

    defaultState() {
      const now = nowMs();
      return {
        v: 1,
        influence: 0,
        followers: 0,
        totalInfluence: 0,
        totalTaps: 0,
        levels: {},
        upgradeCooldowns: {},
        ritualEnds: {},
        cooldownEnds: {},
        ownedCountries: [],
        branches: {},
        sphereSegments: {},
        totalSpheresBought: 0,
        collectedRelics: [],
        seals: 0,
        prestigeLevels: {},
        rebirths: 0,
        runInfluence: 0,
        chronicle: [],
        claimedAchievements: [],
        acolytes: 0,
        mediaLevels: {},
        starLevels: {},
        raidTrophies: 0,
        raidTargets: {},
        raidCooldowns: {},
        totalRaidsWon: 0,
        totalRaidsLost: 0,
        totalRaidsDefeated: 0,
        rivalInfluence: 500,
        abyssEssence: 0,
        abyssBlessings: [],
        abyssTrialCycle: 0,
        abyssTrialFloor: 0,
        familiarLevels: {},
        cryptLevels: {},
        missions: [],
        missionCompletedCountries: [],
        reliquarySlots: [null, null, null, null],
        shrineInventory: {},
        shrineUpgrades: {},
        templeShields: 0,
        nextTempleRaidAt: now + Math.floor(rand(DATA.TEMPLE.minInterval, DATA.TEMPLE.maxInterval)) * 1000,
        templeRaidPenaltyEnds: 0,
        omenDay: -1,
        omenOffer: [],
        omenChosen: null,
        omenIncomeEnds: 0,
        omenTapEnds: 0,
        blackMarketDay: -1,
        blackMarketPurchased: [],
        blackMarketIncomeEnds: 0,
        blackMarketRaidEnds: 0,
        heresyCases: [],
        heresyPenalties: {},
        inquisitionInvestigators: 0,
        inquisitionNextRaidAt: 0,
        nextHeresyAt: now + 90000,
        festivalCelebratedDay: null,
        nextEventAt: now + 180000,
        pendingEvent: null,
        sectPeople: [],
        nextPersonAt: now + 30000,
        theme: 'crimsonPact',
        unlockedThemes: ['crimsonPact'],
        designStyle: 'pixel',
        hapticsOn: true,
        ambientOn: true,
        effectsOn: true,
        startedAt: now,
        lastSaved: now,
        playSeconds: 0,
        offlineInfluenceTotal: 0,
        finaleUnlocked: false,
        totalFollowersGained: 0,
        bestIncome: 0,
      };
    }

    normalizeLoaded() {
      const s = this.state;
      const d = this.defaultState();
      for (const k of Object.keys(d)) {
        if (s[k] === undefined) s[k] = d[k];
      }
      if (!Array.isArray(s.reliquarySlots) || s.reliquarySlots.length !== 4) {
        const slots = [null, null, null, null];
        if (Array.isArray(s.reliquarySlots)) {
          for (let i = 0; i < 4; i++) slots[i] = s.reliquarySlots[i] || null;
        }
        s.reliquarySlots = slots;
      }
      if (!Array.isArray(s.ownedCountries)) s.ownedCountries = [];
      if (!Array.isArray(s.missions)) s.missions = [];
      if (!Array.isArray(s.missionCompletedCountries)) s.missionCompletedCountries = [];
      if (!Array.isArray(s.abyssBlessings)) s.abyssBlessings = [];
      if (!Array.isArray(s.chronicle)) s.chronicle = [];
      if (!Array.isArray(s.claimedAchievements)) s.claimedAchievements = [];
      if (!Array.isArray(s.unlockedThemes)) s.unlockedThemes = ['crimsonPact'];
      if (!Array.isArray(s.sectPeople)) s.sectPeople = [];
      if (!s.reliquarySlots) s.reliquarySlots = [null, null, null, null];
      // Инвентарь святынь: привести к известным id
      const inv = {};
      for (const [k, v] of Object.entries(s.shrineInventory || {})) {
        if (DATA.SHRINE_BY_ID[k] && v > 0) inv[k] = Math.floor(v);
      }
      s.shrineInventory = inv;
      const upg = {};
      for (const [k, v] of Object.entries(s.shrineUpgrades || {})) {
        if (DATA.SHRINE_BY_ID[k] && v > 0) upg[k] = clamp(Math.floor(v), 0, DATA.SHRINE_MAX_LEVEL);
      }
      s.shrineUpgrades = upg;
    }

    ensureRaidStates() {
      for (const def of DATA.RAID_TARGETS) {
        if (!this.state.raidTargets[def.id]) {
          this.state.raidTargets[def.id] = this.initialRaidState(def);
        }
      }
      const main = this.state.raidTargets.mainRival;
      if (main) {
        if (!(main.power > 0)) main.power = Math.max(500, this.state.rivalInfluence || 500);
        if (this.state.rivalInfluence < main.power) this.state.rivalInfluence = main.power;
      }
    }

    initialRaidState(def) {
      const basePower = def.isMainRival ? Math.max(500, this.state.rivalInfluence || 500) : def.basePower;
      return {
        power: basePower,
        followers: basePower * 4,
        archives: def.baseArchives,
        morale: 100,
        reputation: 100,
        defeated: 0,
      };
    }

    applyOfflineOnLoad() {
      const now = nowMs();
      const sec = Math.min(4 * 3600, Math.max(0, (now - (this.state.lastSaved || now)) / 1000));
      if (sec > 30) {
        const gain = this.incomePerSecond * sec * 0.6;
        if (gain > 0) {
          this.state.influence += gain;
          this.state.totalInfluence += gain;
          this.state.runInfluence += gain;
          this.state.offlineInfluenceTotal += gain;
          this.offlineGain = { seconds: sec, influence: gain };
        }
      }
      this.state.lastSaved = now;
      this._lastTickAt = now;
    }

    // ---------- Сохранение ----------
    save() {
      this.state.lastSaved = nowMs();
      this.state.v = 1;
      if (this.storage) {
        try { this.storage.setItem(SAVE_KEY, JSON.stringify(this.state)); } catch (e) { /* ignore */ }
      }
    }
    autosave() { this.save(); }

    // ---------- Уровни и множители улучшений ----------
    level(id) { return this.state.levels[id] || 0; }
    upgradeSum(type) {
      let sum = 0;
      for (const u of DATA.UPGRADES) {
        if (u.eff === type) {
          const l = this.level(u.id);
          if (l) sum += u.val * l;
        }
      }
      return sum;
    }
    upgradeProduct(type) {
      let prod = 1;
      for (const u of DATA.UPGRADES) {
        if (u.eff === type) {
          const l = this.level(u.id);
          if (l) prod *= Math.pow(u.val, l);
        }
      }
      return prod;
    }
    isUpgradeUnlocked(def) {
      if (this.state.totalInfluence < def.unlockAt) return false;
      if (def.requires && this.level(def.requires) < def.requiresLevel) return false;
      return true;
    }
    upgradeRequirementText(def) {
      if (this.state.totalInfluence < def.unlockAt) return 'Нужно ' + Fmt.n(def.unlockAt) + ' всего влияния';
      if (def.requires && this.level(def.requires) < def.requiresLevel) {
        const r = DATA.UPGRADE_BY_ID[def.requires];
        return 'Нужно: «' + (r ? r.name : def.requires) + '» ур. ' + def.requiresLevel;
      }
      return '';
    }
    upgradeCost(def) { return progressionCost(def.baseCost, def.growth, this.level(def.id)); }
    isUpgradeMaxed(def) { return this.level(def.id) >= def.maxLevel; }
    upgradeCooldownDuration(level) { return Math.min(480, 6.0 * Math.pow(1.12, Math.max(1, level) - 1)); }
    upgradeCooldownRemaining(def) {
      const t = this.state.upgradeCooldowns[def.id] || 0;
      return Math.max(0, (t - nowMs()) / 1000);
    }
    canBuyUpgrade(def) {
      return this.isUpgradeUnlocked(def) && !this.isUpgradeMaxed(def)
        && this.upgradeCooldownRemaining(def) <= 0 && this.state.influence >= this.upgradeCost(def);
    }
    buyUpgrade(def) {
      if (!this.canBuyUpgrade(def)) return false;
      this.state.influence -= this.upgradeCost(def);
      const newLevel = this.level(def.id) + 1;
      this.state.levels[def.id] = newLevel;
      if (newLevel < def.maxLevel) {
        this.state.upgradeCooldowns[def.id] = nowMs() + this.upgradeCooldownDuration(newLevel) * 1000;
      }
      return true;
    }

    // ---------- Престиж ----------
    prestigeLevel(id) { return this.state.prestigeLevels[id] || 0; }
    get prestigeTapMultiplier() { return Math.pow(2, this.prestigeLevel('flesh')); }
    get prestigeFollowerMultiplier() { return Math.pow(1.5, this.prestigeLevel('souls')); }
    get mediaPrestigeMultiplier() { return Math.pow(1.5, this.prestigeLevel('media')); }
    get warPrestigeMultiplier() { return Math.pow(1.5, this.prestigeLevel('war')); }
    get startCapital() {
      const lvl = this.prestigeLevel('capital');
      return lvl === 0 ? 0 : Math.pow(10, 2 * lvl + 1);
    }
    prestigeCost(id) { return this.prestigeLevel(id) + 1; }
    canBuyPrestige(id) {
      const def = DATA.PRESTIGE.find((p) => p.id === id);
      if (!def) return false;
      return this.prestigeLevel(id) < def.maxLevel && this.state.seals >= this.prestigeCost(id);
    }
    buyPrestige(id) {
      if (!this.canBuyPrestige(id)) return false;
      this.state.seals -= this.prestigeCost(id);
      this.state.prestigeLevels[id] = this.prestigeLevel(id) + 1;
      return true;
    }
    sealsForRebirth() {
      const magnitude = Math.log10(Math.max(this.state.runInfluence, 1));
      return magnitude >= 6 ? Math.floor(magnitude) - 5 : 0;
    }
    nextSealThreshold() {
      const magnitude = Math.log10(Math.max(this.state.runInfluence, 1));
      return Math.pow(10, Math.max(6, Math.floor(magnitude) + 1));
    }

    // ---------- Реликвии и достижения ----------
    relicDef(id) { return DATA.RELICS.find((r) => r.id === id); }
    hasRelic(id) { return this.state.collectedRelics.includes(id); }
    get relicMultiplier() {
      let mult = 1;
      for (const id of this.state.collectedRelics) {
        const def = this.relicDef(id);
        if (def) mult *= 1 + def.bonus;
      }
      return mult;
    }
    refreshRelics(silent) {
      for (const r of DATA.RELICS) {
        if (r.kind === 'worldCrown') continue;
        if (this.hasRelic(r.id)) continue;
        let met = false;
        if (r.kind === 'taps') met = this.state.totalTaps >= r.threshold;
        else if (r.kind === 'influence') met = this.state.totalInfluence >= r.threshold;
        else if (r.kind === 'followers') met = this.state.followers >= r.threshold;
        else if (r.kind === 'media') met = this.mediaReach >= r.threshold;
        else if (r.kind === 'raids') met = this.state.totalRaidsWon >= r.threshold;
        else if (r.kind === 'countries') met = this.state.ownedCountries.length >= r.threshold;
        if (met) {
          this.state.collectedRelics.push(r.id);
          if (!silent) {
            this.addChronicle('Получена реликвия «' + r.name + '»: +' + Math.round(r.bonus * 100) + '% к множителю', r.icon);
          }
        }
      }
      this.state.finaleUnlocked = this.state.ownedCountries.length >= DATA.COUNTRIES.length || this.hasRelic('worldCrown');
    }
    achievementMet(id) {
      const s = this.state;
      switch (id) {
        case 'flock50': return s.followers >= 50;
        case 'taps1000': return s.totalTaps >= 1000;
        case 'firstRegion': return s.ownedCountries.length >= 1;
        case 'runMillion': return s.runInfluence >= 1e6;
        case 'relics4': return s.collectedRelics.length >= 4;
        case 'firstRebirth': return s.rebirths >= 1;
        case 'firstRaid': return s.totalRaidsWon >= 1;
        case 'firstCapture': return this.capturedCountryCount >= 1;
        case 'mediaMogul': return this.mediaReach >= 1000;
        case 'starIcon': return this.starsTotalLevels >= 5;
        case 'themeMaster': return this.unlockedThemeCount >= 3;
        default: return false;
      }
    }
    achievementProgress(id) {
      const s = this.state;
      switch (id) {
        case 'flock50': return Fmt.n(s.followers) + ' / 50';
        case 'taps1000': return Fmt.n(s.totalTaps) + ' / 1К';
        case 'firstRegion': return s.ownedCountries.length + ' / 1';
        case 'runMillion': return Fmt.n(s.runInfluence) + ' / 1М';
        case 'relics4': return s.collectedRelics.length + ' / 4';
        case 'firstRebirth': return s.rebirths + ' / 1';
        case 'firstRaid': return s.totalRaidsWon + ' / 1';
        case 'firstCapture': return this.capturedCountryCount + ' / 1';
        case 'mediaMogul': return Fmt.n(this.mediaReach) + ' / 1К';
        case 'starIcon': return this.starsTotalLevels + ' / 5';
        case 'themeMaster': return this.unlockedThemeCount + ' / 3';
        default: return '';
      }
    }
    canClaimAchievement(id) {
      return !this.state.claimedAchievements.includes(id) && this.achievementMet(id);
    }
    claimAchievement(id) {
      if (!this.canClaimAchievement(id)) return false;
      const def = DATA.ACHIEVEMENTS.find((a) => a.id === id);
      this.state.claimedAchievements.push(id);
      const reward = Math.max(250, this.incomePerSecond * 120, this.tapValue * 100);
      this.state.influence += reward;
      this.state.totalInfluence += reward;
      this.state.runInfluence += reward;
      this.addChronicle('Достижение «' + (def ? def.name : id) + '»: +' + Fmt.n(reward) + ' влияния', def ? def.icon : '🏆');
      return true;
    }

    // ---------- Звёзды, СМИ, бездна, крипта, фамильяры, реликварий ----------
    starLevel(id) { return this.state.starLevels[id] || 0; }
    outletLevel(id) { return this.state.mediaLevels[id] || 0; }
    cryptLevel(id) { return this.state.cryptLevels[id] || 0; }
    familiarLevel(id) { return this.state.familiarLevels[id] || 0; }
    get abyssTrialCycleMultiplier() { return Math.pow(3, this.state.abyssTrialCycle); }

    get mediaReach() {
      const outlets = DATA.MEDIA_OUTLETS || [];
      let extra = 0;
      for (const o of outlets) extra += o.reachPerLevel * this.outletLevel(o.id);
      return this.upgradeSum('mediaReachAdd') + extra;
    }
    get mediaOutletIncomeBase() {
      let base = 0;
      for (const o of (DATA.MEDIA_OUTLETS || [])) base += o.incomePerLevel * this.outletLevel(o.id);
      return base;
    }
    get mediaBoost() {
      let b = 1;
      for (const o of (DATA.MEDIA_OUTLETS || [])) b += o.boostPerLevel * this.outletLevel(o.id);
      return b;
    }
    get starsTotalLevels() {
      let t = 0;
      for (const st of (DATA.STARS || [])) t += this.starLevel(st.id);
      return t;
    }
    get starsRawBonus() {
      let b = 0;
      for (const st of (DATA.STARS || [])) b += st.bonusPerLevel * this.starLevel(st.id);
      return b;
    }
    get starPowerUpgradeAdd() { return this.upgradeSum('starPowerAdd'); }
    get starsMultiplier() { return 1 + this.starsRawBonus * (1 + this.starPowerUpgradeAdd); }

    outletCost(def) { return progressionCost(def.baseCost, def.growth, this.outletLevel(def.id)); }
    canUpgradeOutlet(def) {
      return this.state.totalInfluence >= def.unlockAt
        && this.outletLevel(def.id) < def.maxLevel
        && this.state.influence >= this.outletCost(def);
    }
    upgradeOutlet(def) {
      if (!this.canUpgradeOutlet(def)) return false;
      this.state.influence -= this.outletCost(def);
      this.state.mediaLevels[def.id] = this.outletLevel(def.id) + 1;
      return true;
    }
    starCost(def) { return progressionCost(def.baseCost, def.growth, this.starLevel(def.id)); }
    canUpgradeStar(def) {
      return this.state.totalInfluence >= def.unlockAt
        && this.starLevel(def.id) < def.maxLevel
        && this.state.influence >= this.starCost(def);
    }
    upgradeStar(def) {
      if (!this.canUpgradeStar(def)) return false;
      this.state.influence -= this.starCost(def);
      this.state.starLevels[def.id] = this.starLevel(def.id) + 1;
      return true;
    }

    abyssBlessingDef(id) { return DATA.ABYSS_BLESSING_BY_ID[id]; }
    abyssBonus(branch) {
      let sum = 0;
      for (const id of this.state.abyssBlessings) {
        const def = DATA.ABYSS_BLESSING_BY_ID[id];
        if (def && def.branch === branch) sum += def.value;
      }
      return sum;
    }
    get abyssRaidMultiplier() { return 1 + this.abyssBonus('rage'); }
    get abyssIncomeMultiplier() { return 1 + this.abyssBonus('greed'); }
    get abyssSphereEfficiencyAdd() { return this.abyssBonus('mystery'); }
    canBuyBlessing(def) {
      if (this.state.abyssBlessings.includes(def.id)) return false;
      if (def.requires && !this.state.abyssBlessings.includes(def.requires)) return false;
      return this.state.abyssEssence >= def.cost;
    }
    buyBlessing(def) {
      if (!this.canBuyBlessing(def)) return false;
      this.state.abyssEssence -= def.cost;
      this.state.abyssBlessings.push(def.id);
      this.addChronicle('Благословение бездны: «' + def.name + '»', def.icon);
      return true;
    }

    familiarDef(id) { return DATA.FAMILIAR_BY_ID[id]; }
    familiarCost(def) { return def.basePrice * (this.familiarLevel(def.id) + 1); }
    canUpgradeFamiliar(def) {
      if (this.familiarLevel(def.id) >= 5) return false;
      const cost = this.familiarCost(def);
      return def.pay === 'essence' ? this.state.abyssEssence >= cost : this.state.raidTrophies >= cost;
    }
    upgradeFamiliar(def) {
      if (!this.canUpgradeFamiliar(def)) return false;
      const cost = this.familiarCost(def);
      if (def.pay === 'essence') this.state.abyssEssence -= cost;
      else this.state.raidTrophies -= cost;
      this.state.familiarLevels[def.id] = this.familiarLevel(def.id) + 1;
      return true;
    }
    familiarBonus(kind) {
      let b = 0;
      for (const f of (DATA.FAMILIARS || [])) {
        if (f.kind === kind) b += f.perLevel * this.familiarLevel(f.id);
      }
      return b;
    }

    cryptDef(id) { return DATA.CRYPT_BY_ID[id]; }
    cryptTrophyCost(def) { return def.trophyCosts[Math.min(this.cryptLevel(def.id), def.trophyCosts.length - 1)]; }
    cryptInfluenceCost(def) { return def.influenceCosts[Math.min(this.cryptLevel(def.id), def.influenceCosts.length - 1)]; }
    canForge(def) {
      return this.cryptLevel(def.id) < def.maxLevel
        && this.state.raidTrophies >= this.cryptTrophyCost(def)
        && this.state.influence >= this.cryptInfluenceCost(def);
    }
    forge(def) {
      if (!this.canForge(def)) return false;
      this.state.raidTrophies -= this.cryptTrophyCost(def);
      this.state.influence -= this.cryptInfluenceCost(def);
      this.state.cryptLevels[def.id] = this.cryptLevel(def.id) + 1;
      return true;
    }
    get cryptRaidMultiplier() { return 1 + 0.10 * this.cryptLevel('inquisitorSeal'); }
    get cryptEventMultiplier() { return 1 + 0.15 * this.cryptLevel('preacherMirror'); }

    // ---------- Реликварий ----------
    shrineCopies(id) { return this.state.shrineInventory[id] || 0; }
    shrineLevel(id) { return clamp(this.state.shrineUpgrades[id] || 0, 0, DATA.SHRINE_MAX_LEVEL); }
    shrineInsertedCount(id) { return this.state.reliquarySlots.filter((x) => x === id).length; }
    shrineIsInserted(id) { return this.shrineInsertedCount(id) > 0; }
    shrineAvailableCopies(id) { return Math.max(0, this.shrineCopies(id) - this.shrineInsertedCount(id)); }
    shrineUpgradeCost(id) {
      const lvl = this.shrineLevel(id);
      return lvl < DATA.UPGRADE_COSTS_SHRINE.length ? DATA.UPGRADE_COSTS_SHRINE[lvl] : null;
    }
    canUpgradeShrine(id) {
      if (this.shrineCopies(id) <= 0) return false;
      const cost = this.shrineUpgradeCost(id);
      return cost !== null && this.state.abyssEssence >= cost;
    }
    upgradeShrine(id) {
      if (!this.canUpgradeShrine(id)) return false;
      const cost = this.shrineUpgradeCost(id);
      this.state.abyssEssence -= cost;
      this.state.shrineUpgrades[id] = this.shrineLevel(id) + 1;
      const def = DATA.SHRINE_BY_ID[id];
      if (def) this.addChronicle('Святыня «' + def.name + '» усилена до уровня ' + this.shrineLevel(id) + ' из 3', '📦');
      return true;
    }
    shrineValueAtLevel(def, level) { return def.value * (1 + 0.5 * clamp(level, 0, DATA.SHRINE_MAX_LEVEL)); }
    shrineEffectiveText(def) {
      const v = this.shrineValueAtLevel(def, this.shrineLevel(def.id));
      return '+' + Fmt.rate(v * 100) + '% ' + def.kindTitle;
    }
    reliquaryBonus(kind) {
      let sum = 0;
      for (const id of this.state.reliquarySlots) {
        if (!id) continue;
        const def = DATA.SHRINE_BY_ID[id];
        if (def && def.kind === kind) sum += this.shrineValueAtLevel(def, this.shrineLevel(id));
      }
      return sum;
    }
    get reliquaryIncomeMultiplier() { return 1 + this.reliquaryBonus('income'); }
    get reliquaryRaidMultiplier() { return 1 + this.reliquaryBonus('raid'); }
    get reliquaryEventMultiplier() { return 1 + this.reliquaryBonus('events'); }
    get reliquaryInquisitionBonus() { return this.reliquaryBonus('inquisition'); }
    get reliquaryHasFreeSlot() { return this.state.reliquarySlots.some((x) => !x); }
    canInsertShrine(id) {
      return !this.shrineIsInserted(id) && this.shrineAvailableCopies(id) > 0 && this.reliquaryHasFreeSlot;
    }
    insertShrine(id) {
      if (!this.canInsertShrine(id)) return false;
      const idx = this.state.reliquarySlots.findIndex((x) => !x);
      if (idx < 0) return false;
      this.state.reliquarySlots[idx] = id;
      const def = DATA.SHRINE_BY_ID[id];
      if (def) this.addChronicle('Святыня «' + def.name + '» вставлена в реликварий: ' + this.shrineEffectiveText(def), '📦');
      return true;
    }
    removeShrine(slotIndex) {
      if (slotIndex < 0 || slotIndex >= this.state.reliquarySlots.length) return false;
      const id = this.state.reliquarySlots[slotIndex];
      if (!id) return false;
      this.state.reliquarySlots[slotIndex] = null;
      const def = DATA.SHRINE_BY_ID[id];
      if (def) this.addChronicle('Святыня «' + def.name + '» извлечена из реликвария', '📦');
      return true;
    }
    canDismantleShrine(id) { return this.shrineAvailableCopies(id) > 0; }
    dismantleShrine(id) {
      if (!this.canDismantleShrine(id)) return false;
      const remaining = this.shrineCopies(id) - 1;
      if (remaining > 0) this.state.shrineInventory[id] = remaining;
      else delete this.state.shrineInventory[id];
      const def = DATA.SHRINE_BY_ID[id];
      const reward = def ? def.dismantle : 2;
      this.state.abyssEssence += reward;
      if (def) this.addChronicle('Святыня «' + def.name + '» разобрана: эссенция бездны +' + reward, '✨');
      return true;
    }
    rollShrineDrop(chance, source) {
      if (Math.random() >= chance) return null;
      const list = DATA.SHRINES;
      const def = list[Math.floor(Math.random() * list.length)];
      const wasNew = this.shrineCopies(def.id) === 0;
      this.state.shrineInventory[def.id] = this.shrineCopies(def.id) + 1;
      if (wasNew) this.addChronicle('В реликварий попала новая святыня «' + def.name + '» — ' + source, '📦');
      else this.addChronicle('Святыня «' + def.name + '» выпала снова (копий: ' + this.shrineCopies(def.id) + ') — ' + source, '📦');
      return def.id;
    }

    // ---------- Служки ----------
    acolyteCost() { return Math.ceil(DATA.ACOLYTE.baseCost * Math.pow(DATA.ACOLYTE.growth, this.state.acolytes)); }
    hireAcolyte() {
      const cost = this.acolyteCost();
      if (this.state.influence < cost) return false;
      this.state.influence -= cost;
      this.state.acolytes += 1;
      return true;
    }

    // ---------- Календарь и множители времени ----------
    dayNumber(sinceMs, now = nowMs()) {
      const from = new Date(sinceMs); from.setHours(0, 0, 0, 0);
      const to = new Date(now); to.setHours(0, 0, 0, 0);
      return Math.max(0, Math.round((to.getTime() - from.getTime()) / 86400000));
    }
    festivalWeekday(now = nowMs()) {
      const start = new Date(this.state.startedAt);
      const startWeekday = start.getDay(); // 0 = вс ... 6 = сб
      const mondayBased = (startWeekday + 6) % 7;
      return (mondayBased + this.dayNumber(this.state.startedAt, now)) % 7;
    }
    currentFestival(now = nowMs()) {
      return DATA.FESTIVALS[this.festivalWeekday(now)];
    }
    festivalBoost(kind, now = nowMs()) {
      const f = this.currentFestival(now);
      if (f.kind === kind) return f.multiplier;
      return 1;
    }
    secondsUntilNextDay(now = nowMs()) {
      const d = new Date(now);
      const tomorrow = new Date(d.getFullYear(), d.getMonth(), d.getDate() + 1);
      return Math.max(0, (tomorrow.getTime() - now) / 1000);
    }
    canCelebrateFestival(now = nowMs()) {
      return this.state.festivalCelebratedDay !== this.dayNumber(this.state.startedAt, now);
    }
    celebrateFestival() {
      const now = nowMs();
      if (!this.canCelebrateFestival(now)) return null;
      const f = this.currentFestival(now);
      this.state.festivalCelebratedDay = this.dayNumber(this.state.startedAt, now);
      let influence = 0, followers = 0;
      if (f.isFeast) {
        followers = Math.max(this.followersPerSecond * 120, this.state.followers * 0.10, 10);
        this.addFollowers(followers);
      } else {
        influence = Math.max(this.incomePerSecond * 180, this.tapValue * 120, 500);
        this.addInfluence(influence);
      }
      this.addChronicle('Отмечен праздник «' + f.name + '»: ' + (followers > 0 ? '+' + Fmt.n(followers) + ' учеников' : '+' + Fmt.n(influence) + ' влияния'), f.icon);
      return { festival: f.name, influence, followers };
    }

    // ---------- Ритуалы ----------
    ritualDef(id) { return DATA.RITUALS.find((r) => r.id === id); }
    ritualActive(id, now = nowMs()) { return (this.state.ritualEnds[id] || 0) > now; }
    ritualCooldownRemaining(def, now = nowMs()) {
      return Math.max(0, ((this.state.cooldownEnds[def.id] || 0) - now) / 1000);
    }
    canCastRitual(def, now = nowMs()) {
      return this.state.totalInfluence >= def.unlockAt
        && this.ritualCooldownRemaining(def, now) <= 0
        && this.state.influence >= def.cost;
    }
    castRitual(id) {
      const def = this.ritualDef(id);
      const now = nowMs();
      if (!def || !this.canCastRitual(def, now)) return false;
      this.state.influence -= def.cost;
      this.state.cooldownEnds[id] = now + def.cooldown * 1000;
      if (def.duration > 0) this.state.ritualEnds[id] = now + def.duration * 1000;
      if (id === 'abyssCall') {
        const gain = Math.max(3, this.followersPerSecond * 60, this.incomePerSecond * 60 * 0.35);
        this.addFollowers(gain);
        this.addChronicle('Зов бездны: +' + Fmt.n(gain) + ' учеников', def.icon);
      } else {
        this.addChronicle('Проведён обряд «' + def.name + '»', def.icon);
      }
      return true;
    }
    get ritualPower() { return this.upgradeProduct('ritualPowerMult'); }
    get tapBoost() { return this.ritualActive('bloodMoon') ? Math.pow(2, this.ritualPower) : 1; }
    get incomeBoost() { return this.ritualActive('blackMass') ? Math.pow(3, this.ritualPower) : 1; }
    get countryRitualBoost() { return this.ritualActive('goldenTithe') ? Math.pow(2, this.ritualPower) : 1; }
    get eventRewardRitualBoost() { return this.ritualActive('mediaStorm') ? Math.pow(3, this.ritualPower) : 1; }
    get eventIntervalRitualMul() { return this.ritualActive('mediaStorm') ? Math.pow(0.5, this.ritualPower) : 1; }
    get raidRitualBoost() { return this.ritualActive('ironCrusade') ? Math.pow(3, this.ritualPower) : 1; }

    // ---------- Базовые производные ----------
    get allMultTotal() { return this.upgradeProduct('allMult'); }
    get raidTrophyMultiplier() { return 1 + 0.02 * this.state.raidTrophies; }
    get controlledSphereCount() {
      let count = 0;
      for (const id of this.state.ownedCountries) {
        for (const sp of DATA.SPHERES) {
          if (this.sphereSegmentsOf(id, sp.id) >= DATA.SPHERE_SEGMENTS) count++;
        }
      }
      return count;
    }
    get capturedCountryCount() {
      return this.state.ownedCountries.filter((id) => this.isCountryCaptured(id)).length;
    }
    get sphereDominationMultiplier() { return 1 + 0.05 * this.controlledSphereCount; }
    get globalMult() {
      return this.allMultTotal * this.relicMultiplier * this.starsMultiplier
        * this.raidTrophyMultiplier * this.sphereDominationMultiplier;
    }
    get multiplier() { return this.globalMult; }

    get omenIncomeActive() { return (this.state.omenIncomeEnds || 0) > nowMs(); }
    get omenTapActive() { return (this.state.omenTapEnds || 0) > nowMs(); }
    get omenIncomeMultiplier() { return this.omenIncomeActive ? 2.0 : 1.0; }
    get omenTapMultiplier() { return this.omenTapActive ? 2.0 : 1.0; }
    get blackMarketIncomeMultiplier() { return (this.state.blackMarketIncomeEnds || 0) > nowMs() ? 2.0 : 1.0; }
    get blackMarketRaidMultiplier() { return (this.state.blackMarketRaidEnds || 0) > nowMs() ? 1.5 : 1.0; }
    get templeRaidPenaltyActive() { return (this.state.templeRaidPenaltyEnds || 0) > nowMs(); }
    get templeRaidIncomeFactor() { return this.templeRaidPenaltyActive ? DATA.TEMPLE.penaltyFactor : 1.0; }

    get tapAddTotal() { return 1 + this.upgradeSum('tapAdd'); }
    get tapMultTotal() { return this.upgradeProduct('tapMult'); }
    get followersPerTap() { return this.upgradeSum('followerTapAdd'); }
    get followersPerSecond() {
      const base = this.upgradeSum('followerRateAdd');
      return base * this.festivalBoost('followerRate');
    }
    get followerIncomeBase() { return 0.4 + this.upgradeSum('followerIncomeAdd'); }
    get followerIncomeMultTotal() { return this.upgradeProduct('followerIncomeMult'); }
    get countryMultTotal() { return this.upgradeProduct('countryMult'); }
    get acolyteMultTotal() { return this.upgradeProduct('acolyteMult'); }
    get eventRewardUpgradeAdd() { return this.upgradeSum('eventRewardAdd'); }
    get eventRateUpgradeMul() { return this.upgradeProduct('eventRateMul'); }
    get raidPowerUpgradeAdd() { return this.upgradeSum('raidPowerAdd'); }
    get sphereEfficiencyAdd() {
      return this.upgradeSum('sphereEfficiencyAdd') + 0.10 * this.cryptLevel('legateBrand') + this.abyssSphereEfficiencyAdd;
    }
    get costDiscount() { return Math.min(0.6, this.upgradeSum('costReduce')); }
    get festivalAllIncomeMultiplier() { return this.festivalBoost('allIncome'); }
    get festivalTapMultiplier() { return this.festivalBoost('tapPower'); }
    get festivalFollowerIncomeMultiplier() { return this.festivalBoost('followerIncome'); }
    get festivalRaidMultiplier() { return this.festivalBoost('raidPower'); }
    get festivalEventMultiplier() { return this.festivalBoost('eventReward'); }
    get festivalCountryMultiplier() { return this.festivalBoost('countryIncome'); }

    get tapValue() {
      return this.tapAddTotal * this.tapMultTotal * this.globalMult * this.tapBoost
        * this.prestigeTapMultiplier * this.festivalTapMultiplier * this.omenTapMultiplier
        * (1 + this.familiarBonus('tap'));
    }

    get commonIncomeBuff() {
      return this.incomeBoost * this.festivalAllIncomeMultiplier * this.abyssIncomeMultiplier
        * this.blackMarketIncomeMultiplier * this.omenIncomeMultiplier * this.templeRaidIncomeFactor;
    }
    get influencePerFollower() {
      return this.followerIncomeBase * this.followerIncomeMultTotal * this.prestigeFollowerMultiplier
        * this.globalMult * this.commonIncomeBuff * this.festivalFollowerIncomeMultiplier;
    }
    get followerIncomePerSecond() { return this.state.followers * this.influencePerFollower; }
    get mediaIncomePerSecond() {
      return this.mediaOutletIncomeBase * this.mediaPrestigeMultiplier * this.globalMult
        * this.commonIncomeBuff * this.mediaBoost;
    }
    get acolyteIncomePerSecond() {
      return this.state.acolytes * this.tapValue * this.acolyteMultTotal * this.commonIncomeBuff;
    }
    get countryIncomePerSecond() {
      let sum = 0;
      for (const id of this.state.ownedCountries) {
        const def = DATA.COUNTRY_BY_ID[id];
        if (def) sum += this.countryIncome(def);
      }
      return sum;
    }
    countryIncome(def) {
      if (!this.state.ownedCountries.includes(def.id)) return 0;
      return def.income
        * this.countrySphereFactor(def.id)
        * this.branchMultiplier(def.id)
        * this.countryMultTotal
        * this.globalMult
        * this.commonIncomeBuff
        * this.countryRitualBoost
        * this.festivalCountryMultiplier
        * (1 + this.familiarBonus('country'))
        * this.heresyIncomeFactor(def.id);
    }
    get incomePerSecond() {
      return this.followerIncomePerSecond + this.countryIncomePerSecond
        + this.mediaIncomePerSecond + this.acolyteIncomePerSecond;
    }
    incomeBreakdown() {
      return [
        { label: 'Ученики', value: this.followerIncomePerSecond },
        { label: 'Страны', value: this.countryIncomePerSecond },
        { label: 'СМИ', value: this.mediaIncomePerSecond },
        { label: 'Служки', value: this.acolyteIncomePerSecond },
      ].filter((x) => x.value > 0);
    }

    get raidPower() {
      const econ = Math.max(this.tapValue * 40, this.incomePerSecond * 120);
      const boost = (1 + this.raidPowerUpgradeAdd)
        * this.festivalRaidMultiplier
        * this.cryptRaidMultiplier
        * this.abyssRaidMultiplier
        * this.warPrestigeMultiplier
        * this.raidRitualBoost
        * this.blackMarketRaidMultiplier
        * (1 + this.familiarBonus('raid'))
        * this.reliquaryRaidMultiplier;
      return econ * boost;
    }

    // ---------- Страны и сферы ----------
    countryOwned(id) { return this.state.ownedCountries.includes(id); }
    missionCompleted(id) { return this.state.missionCompletedCountries.includes(id); }
    countryCost(def) {
      const base = def.cost * (1 - this.costDiscount);
      const missionFactor = this.missionCompleted(def.id) ? DATA.MISSIONS.discount : 1;
      return Math.ceil(base * missionFactor);
    }
    buyCountry(id) {
      const def = DATA.COUNTRY_BY_ID[id];
      if (!def || this.countryOwned(id)) return false;
      const cost = this.countryCost(def);
      if (this.state.influence < cost) return false;
      this.state.influence -= cost;
      this.state.ownedCountries.push(id);
      this.addChronicle('Страна ' + def.name + ' начинает обращение', '🗺');
      return true;
    }
    branchCount(id) { return this.state.branches[id] || 0; }
    branchMultiplier(id) { return Math.pow(1.25, this.branchCount(id)); }
    branchCost(id, index) {
      const def = DATA.COUNTRY_BY_ID[id];
      if (!def) return Infinity;
      return Math.ceil(def.cost * 0.4 * Math.pow(2.5, index) * (1 - this.costDiscount));
    }
    buyBranch(id) {
      const def = DATA.COUNTRY_BY_ID[id];
      if (!def || !this.countryOwned(id)) return false;
      const next = this.branchCount(id);
      if (next >= def.cities.length) return false;
      const cost = this.branchCost(id, next);
      if (this.state.influence < cost) return false;
      this.state.influence -= cost;
      this.state.branches[id] = next + 1;
      return true;
    }
    sphereKey(country, sphere) { return country + '|' + sphere; }
    sphereSegmentsOf(country, sphere) { return this.state.sphereSegments[this.sphereKey(country, sphere)] || 0; }
    countryTotalSegments(id) {
      let t = 0;
      for (const sp of DATA.SPHERES) t += this.sphereSegmentsOf(id, sp.id);
      return t;
    }
    countrySpherePercent(id) {
      return this.countryTotalSegments(id) / (DATA.SPHERES.length * DATA.SPHERE_SEGMENTS) * 100;
    }
    countrySphereFactor(id) {
      const base = 1 + 0.025 * this.countryTotalSegments(id);
      return this.isCountryCaptured(id) ? base * 2 : base;
    }
    isCountryCaptured(id) {
      if (!this.countryOwned(id)) return false;
      return DATA.SPHERES.every((sp) => this.sphereSegmentsOf(id, sp.id) >= DATA.SPHERE_SEGMENTS);
    }
    sphereOperationUnlocked(country, sphere) {
      switch (sphere) {
        case 'streets': case 'faith': return true;
        case 'media': return this.mediaReach >= 10;
        case 'money': return this.sphereSegmentsOf(country, 'streets') >= 6;
        case 'power': return this.sphereSegmentsOf(country, 'money') >= 6 && this.sphereSegmentsOf(country, 'media') >= 6;
        case 'stars': return this.starsTotalLevels >= 1;
        default: return false;
      }
    }
    sphereGateText(country, sphere) {
      switch (sphere) {
        case 'streets': case 'faith': return null;
        case 'media': return this.mediaReach >= 10 ? null : 'Нужен медиа-охват 10 (сейчас ' + Fmt.n(this.mediaReach) + ')';
        case 'money': return this.sphereSegmentsOf(country, 'streets') >= 6 ? null : 'Сначала «Улица» 6/' + DATA.SPHERE_SEGMENTS;
        case 'power': return (this.sphereSegmentsOf(country, 'money') >= 6 && this.sphereSegmentsOf(country, 'media') >= 6)
          ? null : 'Сначала «Бизнес» 6/' + DATA.SPHERE_SEGMENTS + ' и «СМИ» 6/' + DATA.SPHERE_SEGMENTS;
        case 'stars': return this.starsTotalLevels >= 1 ? null : 'Нужна хотя бы одна звезда (в разделе «СМИ и звёзды»)';
        default: return null;
      }
    }
    sphereSegmentCost(def, sphereId) {
      const sphere = DATA.SPHERE_BY_ID[sphereId];
      const seg = this.sphereSegmentsOf(def.id, sphereId);
      const base = def.cost * 0.55 * sphere.costFactor * Math.pow(1.32, seg) * def.difficulty;
      const discounted = base * (1 - this.costDiscount) / Math.max(1, 1 + this.sphereEfficiencyAdd);
      return Math.ceil(discounted);
    }
    canBuySphereSegment(countryId, sphereId) {
      const def = DATA.COUNTRY_BY_ID[countryId];
      if (!def || !this.countryOwned(countryId)) return false;
      if (!this.sphereOperationUnlocked(countryId, sphereId)) return false;
      const seg = this.sphereSegmentsOf(countryId, sphereId);
      if (seg >= DATA.SPHERE_SEGMENTS) return false;
      return this.state.influence >= this.sphereSegmentCost(def, sphereId);
    }
    buySphereSegment(countryId, sphereId) {
      if (!this.canBuySphereSegment(countryId, sphereId)) return false;
      const def = DATA.COUNTRY_BY_ID[countryId];
      const cost = this.sphereSegmentCost(def, sphereId);
      this.state.influence -= cost;
      const key = this.sphereKey(countryId, sphereId);
      const seg = (this.state.sphereSegments[key] || 0) + 1;
      this.state.sphereSegments[key] = seg;
      this.state.totalSpheresBought = (this.state.totalSpheresBought || 0) + 1;
      if (seg === DATA.SPHERE_SEGMENTS) {
        const sphere = DATA.SPHERE_BY_ID[sphereId];
        this.addChronicle('Сфера «' + sphere.name + '» в стране ' + def.name + ' под контролем Пакта', '🏴');
      }
      return true;
    }

    // ---------- Миссии ----------
    missionCost(def) { return Math.ceil(Math.max(def.cost * DATA.MISSIONS.costFactor, DATA.MISSIONS.minCost)); }
    missionDuration(def) {
      const idx = Math.max(0, DATA.COUNTRIES.findIndex((c) => c.id === def.id));
      return DATA.MISSIONS.baseDuration + Math.min(idx, DATA.MISSIONS.maxSteps) * DATA.MISSIONS.step;
    }
    missionSuccessChance(def) {
      const raw = DATA.MISSIONS.baseChance - (def.difficulty - 1.0) * DATA.MISSIONS.chanceStep;
      return Math.min(DATA.MISSIONS.maxChance, Math.max(DATA.MISSIONS.minChance, raw));
    }
    missionActive(countryId) { return this.state.missions.find((m) => m.countryId === countryId) || null; }
    missionTargetAvailable(def) {
      return !this.countryOwned(def.id) && !this.missionCompleted(def.id) && !this.missionActive(def.id);
    }
    canStartMission(def) {
      return this.state.missions.length < DATA.MISSIONS.maxActive
        && this.missionTargetAvailable(def)
        && this.state.influence >= this.missionCost(def);
    }
    startMission(countryId) {
      const def = DATA.COUNTRY_BY_ID[countryId];
      if (!def) return false;
      this.refreshMissions();
      if (!this.canStartMission(def)) return false;
      const now = nowMs();
      const cost = this.missionCost(def);
      this.state.influence -= cost;
      this.state.missions.push({
        countryId: def.id,
        startedAt: now,
        endsAt: now + this.missionDuration(def) * 1000,
        cost,
        chance: this.missionSuccessChance(def),
      });
      this.addChronicle('Миссионеры отправлены в страну ' + def.name, '✈');
      return true;
    }
    refreshMissions(now = nowMs()) {
      if (!this.state.missions.length) return;
      const finished = this.state.missions.filter((m) => m.endsAt <= now);
      if (!finished.length) return;
      this.state.missions = this.state.missions.filter((m) => m.endsAt > now);
      for (const m of finished) {
        const def = DATA.COUNTRY_BY_ID[m.countryId];
        if (!def) continue;
        if (Math.random() < m.chance) {
          if (!this.state.missionCompletedCountries.includes(def.id)) this.state.missionCompletedCountries.push(def.id);
          const spheres = DATA.SPHERES.slice().sort(() => Math.random() - 0.5).slice(0, 2);
          const rewarded = [];
          for (const sp of spheres) {
            const key = this.sphereKey(def.id, sp.id);
            const cur = this.state.sphereSegments[key] || 0;
            if (cur < DATA.SPHERE_SEGMENTS) {
              this.state.sphereSegments[key] = cur + 1;
              rewarded.push(sp.name);
            }
          }
          this.addChronicle('Миссия в страну ' + def.name + ' удалась: скидка 15% на обращение' + (rewarded.length ? ', сегменты в сферах: ' + rewarded.join(', ') : ''), '✈');
        } else {
          this.addChronicle('Миссия в страну ' + def.name + ' сорвана: влияние сгорело', '✈');
        }
      }
    }

    // ---------- Облавы: защита храма ----------
    templeRaidRemaining(now = nowMs()) { return Math.max(0, (this.state.nextTempleRaidAt - now) / 1000); }
    templeRaidPenaltyRemaining(now = nowMs()) {
      return Math.max(0, ((this.state.templeRaidPenaltyEnds || 0) - now) / 1000);
    }
    templeShieldInfluenceCost() { return Math.ceil(Math.max(250, this.incomePerSecond * 60)); }
    canPlaceTempleShield() { return this.state.templeShields < DATA.TEMPLE.maxShields; }
    canPlaceTempleShieldWithTrophies() {
      return this.canPlaceTempleShield() && this.state.raidTrophies >= DATA.TEMPLE.trophyCost;
    }
    canPlaceTempleShieldWithInfluence() {
      return this.canPlaceTempleShield() && this.state.influence >= this.templeShieldInfluenceCost();
    }
    placeTempleShield(withTrophies) {
      if (!this.canPlaceTempleShield()) return false;
      if (withTrophies) {
        if (this.state.raidTrophies < DATA.TEMPLE.trophyCost) return false;
        this.state.raidTrophies -= DATA.TEMPLE.trophyCost;
      } else {
        const cost = this.templeShieldInfluenceCost();
        if (this.state.influence < cost) return false;
        this.state.influence -= cost;
      }
      this.state.templeShields += 1;
      this.addChronicle('Оберег храма выставлен (' + this.state.templeShields + ' из ' + DATA.TEMPLE.maxShields + '): облава будет отбита без потерь', '🛡');
      return true;
    }
    refreshTempleRaids(now = nowMs()) {
      let changed = false;
      if (this.state.templeRaidPenaltyEnds && this.state.templeRaidPenaltyEnds <= now) {
        this.state.templeRaidPenaltyEnds = 0;
        this.addChronicle('Облава на храм закончилась: доход учеников и СМИ восстановлен', '🔒');
        changed = true;
      }
      if (now >= this.state.nextTempleRaidAt) {
        if (this.state.templeShields > 0) {
          this.state.templeShields -= 1;
          this.addChronicle('Облава на храм отбита оберегом: потерь нет (оберегов осталось: ' + this.state.templeShields + ')', '🛡');
        } else {
          this.state.templeRaidPenaltyEnds = now + DATA.TEMPLE.penaltyDuration * 1000;
          this.addChronicle('Облава на храм: доход учеников и СМИ снижен вдвое на 15 мин', '🔒');
          if (this.state.sectPeople.length && Math.random() < DATA.TEMPLE.leaveChance) {
            const leaver = this.state.sectPeople.splice(Math.floor(Math.random() * this.state.sectPeople.length), 1)[0];
            if (leaver) this.addChronicle('После облавы секту покинул ' + leaver.name, '🚶');
          }
        }
        this.state.nextTempleRaidAt = now + Math.floor(rand(DATA.TEMPLE.minInterval, DATA.TEMPLE.maxInterval)) * 1000;
        changed = true;
      }
      if (changed) this.save();
    }

    // ---------- Люди секты (упрощённо) ----------
    refreshSect(now = nowMs()) {
      if (this.state.sectPeople.length >= 200) return;
      const need = Math.ceil(50 * Math.pow(1.10, this.state.sectPeople.length));
      if (this.state.followers >= need && now >= this.state.nextPersonAt) {
        const first = ['Иван', 'Марья', 'Пётр', 'Ольга', 'Яков', 'Анна', 'Лука', 'Зоя', 'Тихон', 'Агата', 'Фома', 'Варвара'];
        const last = ['Пепельный', 'Тихий', 'Свечной', 'Чёрный', 'Слепой', 'Ржавый', 'Полуночный', 'Бледный', 'Хромой', 'Молчаливый'];
        const name = first[Math.floor(Math.random() * first.length)] + ' ' + last[Math.floor(Math.random() * last.length)];
        this.state.sectPeople.push({ id: Math.random().toString(36).slice(2), name });
        this.state.nextPersonAt = now + Math.floor(rand(60, 150)) * 1000;
        this.addChronicle('В секту вступил новый человек: ' + name, '👤');
      }
    }

    // ---------- События (виральные всплески) ----------
    influenceGain(seconds) {
      return Math.max(this.incomePerSecond * seconds, this.tapValue * seconds * 0.25);
    }
    eventRewardMultiplier(now = nowMs()) {
      return (1 + this.eventRewardUpgradeAdd) * this.mediaBoost * this.eventRewardRitualBoost
        * this.festivalEventMultiplier(now) * this.cryptEventMultiplier
        * (1 + this.familiarBonus('events')) * this.reliquaryEventMultiplier;
    }
    nextEventDelay(now = nowMs()) {
      const base = rand(150, 300);
      return Math.max(20, base * this.eventRateUpgradeMul * this.eventIntervalRitualMul);
    }
    makeEvent(now = nowMs()) {
      const tpl = DATA.EVENTS[Math.floor(Math.random() * DATA.EVENTS.length)];
      const mult = this.eventRewardMultiplier(now);
      const choices = tpl.choices.map((c) => {
        const influence = (c.inf >= 0 ? this.influenceGain(c.inf) : -this.influenceGain(-c.inf)) * mult;
        let followersDelta;
        if (c.fol && c.fol.max) {
          followersDelta = Math.max(this.followersPerSecond * c.fol.max[0], this.state.followers * c.fol.max[1]) * mult;
        } else if (c.fol && c.fol.frac !== undefined) {
          followersDelta = this.state.followers * c.fol.frac * mult;
        } else {
          followersDelta = 0;
        }
        return { label: c.label, influence, followersDelta };
      });
      return { title: tpl.title, body: tpl.body, icon: tpl.icon, choices };
    }
    refreshEvents(now = nowMs()) {
      if (this.state.pendingEvent) return;
      const ready = this.state.nextEventAt <= now;
      if (ready && (this.state.followers > 0 || this.state.totalInfluence > 500)) {
        this.state.pendingEvent = this.makeEvent(now);
        this.state.nextEventAt = now + this.nextEventDelay(now) * 1000;
      }
    }
    resolveEvent(index) {
      const ev = this.state.pendingEvent;
      if (!ev || !ev.choices[index]) return false;
      const choice = ev.choices[index];
      if (choice.influence >= 0) this.addInfluence(choice.influence);
      else this.state.influence = Math.max(0, this.state.influence + choice.influence);
      if (choice.followersDelta >= 0) this.addFollowers(choice.followersDelta);
      else this.state.followers = Math.max(0, this.state.followers + choice.followersDelta);
      const parts = [];
      if (choice.influence >= 0) parts.push('+' + Fmt.n(choice.influence) + ' влияния');
      else parts.push('−' + Fmt.n(-choice.influence) + ' влияния');
      if (choice.followersDelta >= 0) parts.push('+' + Fmt.n(choice.followersDelta) + ' учеников');
      else parts.push('−' + Fmt.n(-choice.followersDelta) + ' учеников');
      this.addChronicle('Всплеск: ' + ev.title + ' — «' + choice.label + '»: ' + parts.join(', '), ev.icon);
      this.state.pendingEvent = null;
      return true;
    }

    // ---------- Знамения бездны ----------
    refreshOmens(now = nowMs()) {
      const day = this.dayNumber(this.state.startedAt, now);
      if (this.state.omenDay !== day || this.state.omenOffer.length !== 3) {
        this.state.omenDay = day;
        const pool = DATA.OMENS.slice();
        const offer = [];
        for (let i = 0; i < 3 && pool.length; i++) {
          const idx = Math.floor(Math.random() * pool.length);
          offer.push(pool.splice(idx, 1)[0].id);
        }
        this.state.omenOffer = offer;
        this.state.omenChosen = null;
      }
    }
    canChooseOmen(id) {
      return !this.state.omenChosen && this.state.omenOffer.includes(id);
    }
    chooseOmen(id) {
      this.refreshOmens();
      if (!this.canChooseOmen(id)) return false;
      const def = DATA.OMEN_BY_ID[id];
      if (!def) return false;
      this.state.omenChosen = id;
      const now = nowMs();
      if (id === 'bloodDawn') this.state.omenIncomeEnds = now + 10 * 60 * 1000;
      else if (id === 'abyssWhisper') this.state.abyssEssence += 1;
      else if (id === 'mapShadow') this.state.omenTapEnds = now + 10 * 60 * 1000;
      else if (id === 'abyssHunger') this.state.raidTrophies += 1;
      this.addChronicle('Знамение бездны: «' + def.name + '» — ' + def.short, def.icon);
      this.rollShrineDrop(DATA.RELIQUARY_DROPS.omen, 'знамение бездны');
      return true;
    }

    // ---------- Чёрный рынок ----------
    refreshMarket(now = nowMs()) {
      const day = this.dayNumber(this.state.startedAt, now);
      if (this.state.blackMarketDay !== day) {
        this.state.blackMarketDay = day;
        this.state.blackMarketPurchased = [];
      }
    }
    marketDaysUntilReset(now = nowMs()) {
      return this.secondsUntilNextDay(now);
    }
    canBuyMarketLot(def) {
      this.refreshMarket();
      if (this.state.blackMarketPurchased.includes(def.id)) return false;
      return def.pay === 'essence' ? this.state.abyssEssence >= def.price : this.state.raidTrophies >= def.price;
    }
    buyMarketLot(id) {
      const def = DATA.MARKET_BY_ID[id];
      if (!def || !this.canBuyMarketLot(def)) return false;
      if (def.pay === 'essence') this.state.abyssEssence -= def.price;
      else this.state.raidTrophies -= def.price;
      this.state.blackMarketPurchased.push(id);
      const now = nowMs();
      if (id === 'bloodCandle') this.state.blackMarketIncomeEnds = now + 15 * 60 * 1000;
      else if (id === 'terrorSeal') this.state.blackMarketRaidEnds = now + 15 * 60 * 1000;
      else if (id === 'trophyCrate') this.state.raidTrophies += 2;
      else if (id === 'darkExchange') this.state.abyssEssence += 1;
      this.addChronicle('Чёрный рынок: куплено «' + def.name + '»', def.icon);
      return true;
    }

    // ---------- Тёмная казна ----------
    treasuryJitter(day, salt) {
      const x = Math.sin(day * 12.9898 + salt) * 43758.5453;
      const frac = x - Math.floor(x);
      return 0.8 + 0.4 * frac;
    }
    treasuryInfluencePerTrophy() {
      const day = this.dayNumber(this.state.startedAt);
      return Math.ceil(DATA.TREASURY.influencePerTrophy * this.treasuryJitter(day, 1.3));
    }
    treasuryTrophiesPerEssence() {
      const day = this.dayNumber(this.state.startedAt);
      return Math.max(1, Math.round(DATA.TREASURY.trophiesPerEssence * this.treasuryJitter(day, 5.1)));
    }
    treasuryInfluencePerEssence() {
      const day = this.dayNumber(this.state.startedAt);
      return Math.ceil(DATA.TREASURY.influencePerEssence * this.treasuryJitter(day, 9.7));
    }
    buyTrophyWithInfluence() {
      const cost = this.treasuryInfluencePerTrophy();
      if (this.state.influence < cost) return false;
      this.state.influence -= cost;
      this.state.raidTrophies += 1;
      return true;
    }
    buyEssenceWithTrophies() {
      const cost = this.treasuryTrophiesPerEssence();
      if (this.state.raidTrophies < cost) return false;
      this.state.raidTrophies -= cost;
      this.state.abyssEssence += 1;
      return true;
    }
    buyInfluenceWithEssence() {
      if (this.state.abyssEssence < 1) return false;
      this.state.abyssEssence -= 1;
      const gain = this.treasuryInfluencePerEssence();
      this.addInfluence(gain);
      return true;
    }

    // ---------- Рейды ----------
    raidTargetDef(id) { return DATA.RAID_TARGET_BY_ID[id]; }
    raidState(id) {
      if (!this.state.raidTargets[id]) {
        const def = this.raidTargetDef(id);
        this.state.raidTargets[id] = this.initialRaidState(def || DATA.RAID_TARGETS[0]);
      }
      return this.state.raidTargets[id];
    }
    raidTargetMaxPower(targetId) {
      const def = this.raidTargetDef(targetId);
      if (!def) return 1;
      const st = this.raidState(targetId);
      if (def.isMainRival) return Math.max(st.power, 1);
      return def.basePower * Math.pow(3, st.defeated);
    }
    raidOperationCost(op, targetId) {
      const maxP = this.raidTargetMaxPower(targetId);
      return Math.ceil(maxP * op.costFactor * (1 - this.costDiscount));
    }
    raidSuccessChance(op, targetId) {
      const st = this.raidState(targetId);
      const defense = Math.max(st.power, 1) * op.difficulty;
      return clamp(this.raidPower / (this.raidPower + defense), 0.05, 0.95);
    }
    raidCooldownRemaining(op, now = nowMs()) {
      return Math.max(0, ((this.state.raidCooldowns[op.id] || 0) - now) / 1000);
    }
    raidRequirementText(op) {
      if (op.requiresMedia > 0 && this.mediaReach < op.requiresMedia) return 'Нужен медиа-охват ' + Fmt.n(op.requiresMedia);
      if (op.requiresStar > 0 && this.starsTotalLevels < op.requiresStar) return 'Нужна хотя бы одна звезда';
      return null;
    }
    canPerformRaid(op, targetId, now = nowMs()) {
      const def = this.raidTargetDef(targetId);
      if (!def) return false;
      if (this.raidRequirementText(op)) return false;
      if (this.raidCooldownRemaining(op, now) > 0) return false;
      const st = this.raidState(targetId);
      if (def.isMainRival ? st.power <= 0 : st.power <= 0) return false;
      return this.state.influence >= this.raidOperationCost(op, targetId);
    }
    performRaid(opId, targetId) {
      const op = DATA.RAID_OP_BY_ID[opId];
      const def = this.raidTargetDef(targetId);
      if (!op || !def) return null;
      const now = nowMs();
      if (!this.canPerformRaid(op, targetId, now)) return null;
      const cost = this.raidOperationCost(op, targetId);
      const st = this.raidState(targetId);
      this.state.influence -= cost;
      this.state.raidCooldowns[opId] = now + op.cooldown * 1000;
      const success = Math.random() <= this.raidSuccessChance(op, targetId);
      const mult = success ? 1.0 : 0.25;
      const maxP = this.raidTargetMaxPower(targetId);
      let loot = 0;
      let gainedFollowers = 0;
      let trophy = false;
      switch (opId) {
        case 'raid':
          st.power -= st.power * 0.08 * mult; loot = maxP * 0.01 * mult; break;
        case 'arson':
          st.power -= st.power * 0.05 * mult; st.morale -= 12 * mult; break;
        case 'purge':
          st.followers -= st.followers * 0.20 * mult; st.power -= st.power * 0.04 * mult; break;
        case 'archives':
          if (success && st.archives > 0) st.archives -= 1;
          st.power -= st.power * 0.02 * mult; break;
        case 'indoctrinate': {
          const convert = st.followers * 0.05 * mult;
          st.followers -= convert; gainedFollowers += convert; st.morale -= 8 * mult; break;
        }
        case 'blackPR':
          st.reputation -= 20 * this.mediaBoost * mult; st.power -= st.power * 0.03 * mult; break;
        case 'bribe':
          st.power -= st.power * 0.04 * mult; st.morale -= 6 * mult; break;
        case 'espionage':
          loot = cost * 1.6 * mult; st.power -= st.power * 0.02 * mult; break;
        case 'relicTheft':
          if (st.archives > 0) st.archives -= 1;
          st.power -= st.power * 0.02 * mult;
          if (success) trophy = true;
          break;
        case 'exposure':
          st.reputation -= 30 * (1 + this.starsRawBonus) * mult;
          st.power -= st.power * 0.07 * mult; st.morale -= 10; break;
        case 'crusade':
          st.power -= st.power * 0.25 * mult; st.morale -= 15; loot = maxP * 0.05 * mult; break;
        default: break;
      }
      st.power = Math.max(0, st.power);
      st.followers = Math.max(0, st.followers);
      if (loot > 0) this.addInfluence(loot);
      if (gainedFollowers > 0) this.addFollowers(gainedFollowers);
      if (trophy) this.state.raidTrophies += 1;
      let defeated = false;
      if (st.power <= 0) {
        defeated = true;
        if (!def.isMainRival) {
          st.defeated += 1;
          st.power = def.basePower * Math.pow(3, st.defeated);
          st.followers = st.power * 4;
          st.archives = def.baseArchives;
          st.morale = 100;
          st.reputation = 100;
        } else {
          st.defeated += 1;
          st.power = Math.max(500, (this.state.rivalInfluence || 500) * 1.5);
          st.followers = st.power * 4;
          st.archives = def.baseArchives;
          st.morale = 100;
          st.reputation = 100;
        }
        st.power = Math.max(st.power, 1);
        this.state.rivalInfluence = Math.max(this.state.rivalInfluence, def.isMainRival ? st.power : this.state.rivalInfluence);
        const essenceGain = Math.max(1, Math.ceil((1 + st.defeated * 0.5) * (1 + this.familiarBonus('essence'))));
        this.state.abyssEssence += essenceGain;
        this.state.raidTrophies += 1;
        this.state.totalRaidsDefeated += 1;
        this.addChronicle((def.isMainRival ? 'Главный соперник' : def.name) + ' разгромлена! Новая волна сильнее втрое, эссенция бездны +' + essenceGain + ', трофей +1', '🏆');
      }
      if (success) this.state.totalRaidsWon += 1;
      else this.state.totalRaidsLost += 1;
      this.addChronicle('Операция «' + op.name + '» против «' + def.name + '»: ' + (success ? 'успех' : 'провал') + (loot > 0 ? ', добыча +' + Fmt.n(loot) + ' влияния' : ''), op.icon);
      return { success, operationName: op.name, targetName: def.name, loot, gainedFollowers, trophy, defeated };
    }

    // ---------- Испытания бездны ----------
    abyssFloorDef(index) { return DATA.ABYSS_FLOORS.find((f) => f.index === index); }
    abyssTrialRequiredPower(def) { return def.basePower * this.abyssTrialCycleMultiplier; }
    abyssTrialInfluenceReward(def) { return def.baseReward * this.abyssTrialCycleMultiplier; }
    canAttemptAbyssTrial(def) {
      return def.index === this.state.abyssTrialFloor
        && this.raidPower >= this.abyssTrialRequiredPower(def)
        && this.state.abyssEssence >= def.essenceCost;
    }
    attemptAbyssTrial() {
      const def = this.abyssFloorDef(this.state.abyssTrialFloor);
      if (!def || !this.canAttemptAbyssTrial(def)) return null;
      this.state.abyssEssence -= def.essenceCost;
      const reward = this.abyssTrialInfluenceReward(def);
      this.addInfluence(reward);
      this.state.abyssEssence += def.essenceReward;
      this.state.raidTrophies += def.trophyReward;
      this.state.abyssTrialFloor += 1;
      let cycleReset = false;
      if (this.state.abyssTrialFloor >= DATA.ABYSS_FLOORS.length) {
        this.state.abyssTrialFloor = 0;
        this.state.abyssTrialCycle += 1;
        cycleReset = true;
      }
      this.addChronicle('Испытание бездны пройдено: «' + def.name + '» — +' + Fmt.n(reward) + ' влияния, эссенция +' + def.essenceReward + ', трофей +' + def.trophyReward + (cycleReset ? '. Цикл бездны усилился втрое!' : ''), def.icon);
      this.rollShrineDrop(DATA.RELIQUARY_DROPS.abyss, 'испытание бездны');
      return { floorName: def.name, influenceReward: reward, essenceReward: def.essenceReward, trophyReward: def.trophyReward, cycleReset };
    }

    // ---------- Инквизиция ----------
    templateDef(id) { return (DATA.HERESY_TEMPLATES || []).find((t) => t.id === id); }
    heresyIncomeFactor(countryId) {
      const penalty = this.state.heresyPenalties[countryId];
      if (!penalty || penalty.endsAt <= nowMs()) return 1;
      return penalty.factor;
    }
    heresyProgress(c, now = nowMs()) {
      const total = Math.max(1, c.expiresAt - c.startedAt);
      return clamp(1 - Math.max(0, c.expiresAt - now) / total, 0, 1);
    }
    investigatorCost() {
      return Math.ceil(Math.max(300, this.incomePerSecond * 30) * Math.pow(2, this.state.inquisitionInvestigators));
    }
    investigatorRaidRemaining(now = nowMs()) {
      if (!this.state.inquisitionNextRaidAt) return 120;
      return Math.max(0, (this.state.inquisitionNextRaidAt - now) / 1000);
    }
    canHireInvestigator() {
      return this.state.inquisitionInvestigators < 3 && this.state.influence >= this.investigatorCost();
    }
    hireInvestigator() {
      if (!this.canHireInvestigator()) return false;
      this.state.influence -= this.investigatorCost();
      this.state.inquisitionInvestigators += 1;
      if (!this.state.inquisitionNextRaidAt) this.state.inquisitionNextRaidAt = nowMs() + 120000;
      this.addChronicle('Нанят дознаватель инквизиции (' + this.state.inquisitionInvestigators + ' из 3)', '🔎');
      return true;
    }
    heresySuccessChance() {
      return Math.min(0.98, 0.75 + this.familiarBonus('inquisition') + this.reliquaryInquisitionBonus);
    }
    investigatorSuccessChance() {
      return Math.min(0.98, 0.6 + this.familiarBonus('inquisition') + this.reliquaryInquisitionBonus);
    }
    canSendInquisitors(c) {
      return this.state.heresyCases.some((x) => x.id === c.id) && this.state.influence >= c.cost;
    }
    grantHeresyReward(heresy) {
      const roll = Math.random();
      if (roll < 0.55) {
        const gain = Math.ceil(Math.max(heresy.cost * 2.5, this.incomePerSecond * 45));
        this.addInfluence(gain);
        return { kind: 'influence', text: '+' + Fmt.n(gain) + ' влияния' };
      } else if (roll < 0.8) {
        this.state.raidTrophies += 1;
        return { kind: 'trophy', text: 'трофей +1' };
      }
      this.state.abyssEssence += 1;
      return { kind: 'essence', text: 'эссенция бездны +1' };
    }
    sendInquisitors(caseId) {
      const idx = this.state.heresyCases.findIndex((c) => c.id === caseId);
      if (idx < 0) return null;
      const heresy = this.state.heresyCases[idx];
      if (this.state.influence < heresy.cost) return null;
      const country = DATA.COUNTRY_BY_ID[heresy.countryId];
      const template = this.templateDef(heresy.templateId);
      const title = template ? template.title : 'Ересь';
      const icon = template ? template.icon : '⚠';
      this.state.influence -= heresy.cost;
      this.state.heresyCases.splice(idx, 1);
      const success = Math.random() < this.heresySuccessChance();
      let rewardText = '';
      if (success) {
        const reward = this.grantHeresyReward(heresy);
        rewardText = reward.text;
        this.addChronicle('Дело инквизиции закрыто: «' + title + '» в ' + (country ? country.name : '') + '. Награда: ' + reward.text, icon);
        this.rollShrineDrop(DATA.RELIQUARY_DROPS.inquisition, 'дело инквизиции');
      } else {
        this.addChronicle('Инквизиторы не нашли еретиков в ' + (country ? country.name : '') + ': «' + title + '» ускользнула', '⚠');
      }
      return { success, title, rewardText };
    }
    performInvestigatorRaid(now = nowMs()) {
      const targets = this.state.heresyCases.slice().sort((a, b) => a.expiresAt - b.expiresAt)
        .slice(0, this.state.inquisitionInvestigators);
      for (const heresy of targets) {
        if (!this.state.heresyCases.some((c) => c.id === heresy.id)) continue;
        const country = DATA.COUNTRY_BY_ID[heresy.countryId];
        const template = this.templateDef(heresy.templateId);
        const title = template ? template.title : 'Ересь';
        const icon = template ? template.icon : '⚠';
        if (Math.random() < this.investigatorSuccessChance()) {
          this.state.heresyCases = this.state.heresyCases.filter((c) => c.id !== heresy.id);
          const reward = this.grantHeresyReward(heresy);
          this.addChronicle('Дознаватели закрыли дело: «' + title + '» в ' + (country ? country.name : '') + '. Награда: ' + reward.text, icon);
          this.rollShrineDrop(DATA.RELIQUARY_DROPS.inquisition, 'дело инквизиции');
        } else {
          this.addChronicle('Дознаватели вернулись ни с чем: «' + title + '» в ' + (country ? country.name : '') + ' остаётся в работе', '🔎');
        }
      }
    }
    refreshHeresies(now = nowMs()) {
      const oldLen = this.state.heresyCases.length;
      this.state.heresyCases = this.state.heresyCases.filter((c) => this.countryOwned(c.countryId));
      for (const key of Object.keys(this.state.heresyPenalties)) {
        const p = this.state.heresyPenalties[key];
        if (!this.countryOwned(key) || p.endsAt <= now) delete this.state.heresyPenalties[key];
      }
      const expired = this.state.heresyCases.filter((c) => c.expiresAt <= now);
      for (const c of expired) {
        this.state.heresyCases = this.state.heresyCases.filter((x) => x.id !== c.id);
        this.state.heresyPenalties[c.countryId] = { endsAt: now + 15 * 60 * 1000, factor: 0.5 };
        const country = DATA.COUNTRY_BY_ID[c.countryId];
        if (country) this.addChronicle('Ересь в стране ' + country.name + ' осталась без ответа: доход страны снижен вдвое на 15 мин', '⚠');
      }
      if (this.state.inquisitionInvestigators > 0) {
        if (!this.state.inquisitionNextRaidAt) {
          this.state.inquisitionNextRaidAt = now + 120000;
        } else if (now >= this.state.inquisitionNextRaidAt) {
          if (this.state.heresyCases.length) this.performInvestigatorRaid(now);
          this.state.inquisitionNextRaidAt = now + 120000;
        }
      }
      if (this.state.ownedCountries.length === 0) {
        this.state.heresyCases = [];
        this.state.heresyPenalties = {};
        this.state.nextHeresyAt = now + 60000;
      } else if (this.state.heresyCases.length < 3 && now >= this.state.nextHeresyAt) {
        const busy = new Set(this.state.heresyCases.map((c) => c.countryId));
        const free = this.state.ownedCountries.filter((id) => !busy.has(id));
        const templates = DATA.HERESY_TEMPLATES || [];
        if (free.length && templates.length) {
          const countryId = free[Math.floor(Math.random() * free.length)];
          const country = DATA.COUNTRY_BY_ID[countryId];
          const tpl = templates[Math.floor(Math.random() * templates.length)];
          const duration = rand(600, 1200);
          this.state.heresyCases.push({
            id: Math.random().toString(36).slice(2) + now,
            countryId,
            templateId: tpl.id,
            startedAt: now,
            expiresAt: now + duration * 1000,
            cost: Math.ceil(Math.max(country.cost * 0.12, 50)),
          });
          this.addChronicle('Ересь в стране ' + country.name + ': «' + tpl.title + '». Дело ждёт инквизиторов', tpl.icon);
        }
        this.state.nextHeresyAt = now + Math.floor(rand(240, 480)) * 1000;
      }
      if (oldLen === 0 && this.state.heresyCases.length === 0) return;
    }

    // ---------- Основной тик ----------
    tick(dt) {
      const now = nowMs();
      if (dt <= 0 || dt > 5) dt = 0.25;
      const inc = this.incomePerSecond * dt;
      if (inc > 0) {
        this.state.influence += inc;
        this.state.totalInfluence += inc;
        this.state.runInfluence += inc;
      }
      const f = this.followersPerSecond * dt;
      if (f > 0) this.addFollowers(f, true);
      this.state.playSeconds += dt;
      if (this.incomePerSecond > this.state.bestIncome) this.state.bestIncome = this.incomePerSecond;
      // Рост главного соперника
      const main = this.state.raidTargets.mainRival;
      if (main) {
        const growth = Math.max(0.5, main.power * 0.0005) * dt;
        main.power += growth;
        main.followers = Math.max(main.followers, main.power * 4);
        this.state.rivalInfluence = Math.max(this.state.rivalInfluence, main.power);
      }
      this.refreshMissions(now);
      this.refreshTempleRaids(now);
      this.refreshOmens(now);
      this.refreshMarket(now);
      this.refreshHeresies(now);
      this.refreshEvents(now);
      this.refreshSect(now);
      this.refreshRelics(false);
      this.refreshThemes(false);
      this._saveAccum += dt;
      if (this._saveAccum >= 5) {
        this._saveAccum = 0;
        this.save();
      }
    }

    // ---------- Действия игрока ----------
    addInfluence(amount) {
      if (!(amount > 0)) return;
      this.state.influence += amount;
      this.state.totalInfluence += amount;
      this.state.runInfluence += amount;
      this.refreshRelics(false);
    }
    addFollowers(amount, silent) {
      if (!(amount > 0)) return;
      this.state.followers += amount;
      this.state.totalFollowersGained += amount;
      if (!silent) this.refreshRelics(false);
    }
    tap() {
      const value = this.tapValue;
      this.addInfluence(value);
      this.state.totalTaps += 1;
      const fp = this.followersPerTap;
      if (fp > 0) this.addFollowers(fp, true);
      this.refreshRelics(false);
      return { influence: value, followers: fp };
    }

    // ---------- Перерождение и сброс ----------
    rebirth() {
      const earned = this.sealsForRebirth();
      if (earned <= 0) return 0;
      const s = this.state;
      s.seals += earned;
      s.rebirths += 1;
      s.influence = this.startCapital;
      s.followers = 0;
      s.levels = {};
      s.upgradeCooldowns = {};
      s.ritualEnds = {};
      s.cooldownEnds = {};
      s.ownedCountries = [];
      s.branches = {};
      s.sphereSegments = {};
      s.missions = [];
      s.missionCompletedCountries = [];
      s.runInfluence = 0;
      s.acolytes = 0;
      s.mediaLevels = {};
      s.starLevels = {};
      s.heresyCases = [];
      s.heresyPenalties = {};
      s.sectPeople = [];
      s.festivalCelebratedDay = null;
      s.templeShields = 0;
      s.templeRaidPenaltyEnds = 0;
      s.nextTempleRaidAt = nowMs() + Math.floor(rand(DATA.TEMPLE.minInterval, DATA.TEMPLE.maxInterval)) * 1000;
      s.omenIncomeEnds = 0;
      s.omenTapEnds = 0;
      s.blackMarketIncomeEnds = 0;
      s.blackMarketRaidEnds = 0;
      s.pendingEvent = null;
      s.nextEventAt = nowMs() + 180000;
      s.offlineInfluenceTotal = s.offlineInfluenceTotal || 0;
      s.finaleUnlocked = false;
      this.addChronicle('Перерождение №' + s.rebirths + ': +' + earned + ' печатей', '🔄');
      this.save();
      return earned;
    }
    resetAll() {
      const startedAt = this.state.startedAt;
      this.state = this.defaultState();
      if (startedAt) this.state.startedAt = nowMs();
      this.ensureRaidStates();
      this.offlineGain = null;
      this.save();
      if (this.storage) {
        try { this.storage.removeItem(SAVE_KEY); } catch (e) { /* ignore */ }
      }
      this.save();
    }

    // ---------- Темы и настройки ----------
    themeUnlocked(id) {
      if (this.state.unlockedThemes.includes(id)) return true;
      const s = this.state;
      if (id === 'crimsonPact') return true;
      if (id === 'ashBone') return s.totalInfluence >= 100000 || s.rebirths >= 1;
      if (id === 'venomSilk') return this.capturedCountryCount >= 1 || s.ownedCountries.length >= 3;
      if (id === 'frostObelisk') return this.capturedCountryCount >= 3 || s.raidTrophies >= 5;
      if (id === 'goldenHorde') return s.finaleUnlocked || this.capturedCountryCount >= 6;
      if (id === 'bloodMoon') return s.ownedCountries.length >= 5 || s.totalInfluence >= 5000000;
      if (id === 'emberForge') return s.raidTrophies >= 8 || s.totalRaidsWon >= 5;
      if (id === 'abyssVoid') return s.abyssEssence >= 5 || s.abyssTrialFloor >= 3 || s.abyssTrialCycle >= 1;
      if (id === 'plagueGarden') return s.sectPeople.length >= 15 || s.totalInfluence >= 20000000;
      if (id === 'sunkenTemple') return s.ownedCountries.length >= 8;
      return false;
    }
    get unlockedThemeCount() {
      return DATA.THEMES.filter((t) => this.themeUnlocked(t.id)).length;
    }
    refreshThemes(announce) {
      for (const t of DATA.THEMES) {
        if (!this.state.unlockedThemes.includes(t.id) && this.themeUnlocked(t.id)) {
          this.state.unlockedThemes.push(t.id);
          if (announce) this.addChronicle('Открыта тема оформления: «' + t.name + '»', '🎨');
        }
      }
    }
    selectTheme(id) {
      if (!this.themeUnlocked(id)) return false;
      this.state.theme = id;
      if (!this.state.unlockedThemes.includes(id)) this.state.unlockedThemes.push(id);
      return true;
    }
    setDesignStyle(style) { this.state.designStyle = style; }

    addChronicle(text, icon) {
      this.state.chronicle.unshift({ date: nowMs(), text, icon: icon || '•' });
      if (this.state.chronicle.length > 60) this.state.chronicle.length = 60;
    }
  }

  // Дополнительные данные, которые нужны движку
  if (!DATA.HERESY_TEMPLATES) {
    DATA.HERESY_TEMPLATES = [
      { id: 'doubleFaith', title: 'Двоеверие', desc: 'Верные тайком молятся старым иконам и путают Пакт с прежним культом.', icon: '🔥' },
      { id: 'falseProphet', title: 'Лжепророк', desc: 'Самозваный проповедник собирает толпы и говорит, что слышит волю Пакта лучше твоих жрецов.', icon: '🧍' },
      { id: 'bloodRite', title: 'Кровавый обряд', desc: 'В подвалах режут скот и людей по чужому обряду.', icon: '🩸' },
      { id: 'hiddenChoir', title: 'Тайный хор', desc: 'По ночам в храмах звучат гимны на незнакомом языке.', icon: '🎵' },
      { id: 'reliquaryCult', title: 'Культ реликвария', desc: 'Вокруг старой реликвии сложился культ: ей поклоняются больше, чем самому Пакту.', icon: '📦' },
      { id: 'merchantHeresy', title: 'Купеческая ересь', desc: 'Богатые купцы платят жрецам, чтобы те толковали учение в их пользу.', icon: '💵' },
      { id: 'silentSchism', title: 'Тихий раскол', desc: 'Часть паствы перестала ходить на службы и собирается по домам.', icon: '👥' },
      { id: 'oldGods', title: 'Возврат старых богов', desc: 'На площадях снова ставят идолов, а проповедники Пакта вдруг забывают слова.', icon: '🌙' },
    ];
  }
  if (!DATA.MEDIA_OUTLETS) {
    DATA.MEDIA_OUTLETS = [
      { id: 'press', name: 'Подпольная листовка', flavor: 'Тираж — с подвала. Влияние — на весь квартал.', icon: '📄', baseCost: 3000, growth: 2.10, maxLevel: 25, reachPerLevel: 2, incomePerLevel: 0.4, boostPerLevel: 0.020, unlockAt: 1500 },
      { id: 'radio', name: 'Радиостанция', flavor: 'Ночной эфир слушают те, кто не спит. И те, кто боится.', icon: '📻', baseCost: 25000, growth: 2.15, maxLevel: 25, reachPerLevel: 8, incomePerLevel: 1.5, boostPerLevel: 0.020, unlockAt: 12000 },
      { id: 'paper', name: 'Национальная газета', flavor: 'Утренний тираж промывает мозги лучше кофе.', icon: '📰', baseCost: 200000, growth: 2.20, maxLevel: 25, reachPerLevel: 25, incomePerLevel: 5, boostPerLevel: 0.020, unlockAt: 90000 },
      { id: 'tv', name: 'Телеканал «Пакт-ТВ»', flavor: 'Эфир круглосуточный, совесть выключена.', icon: '📺', baseCost: 2000000, growth: 2.25, maxLevel: 25, reachPerLevel: 80, incomePerLevel: 18, boostPerLevel: 0.020, unlockAt: 800000 },
      { id: 'social', name: 'Социальная сеть', flavor: 'Лента, в которой нет ничего, кроме воли Пакта.', icon: '🌐', baseCost: 20000000, growth: 2.30, maxLevel: 25, reachPerLevel: 250, incomePerLevel: 60, boostPerLevel: 0.025, unlockAt: 8000000 },
      { id: 'streaming', name: 'Видеоплатформа', flavor: 'Рекомендации знают, что ты захочешь посмотреть завтра.', icon: '▶', baseCost: 200000000, growth: 2.35, maxLevel: 25, reachPerLevel: 800, incomePerLevel: 500, boostPerLevel: 0.025, unlockAt: 70000000 },
      { id: 'satellite', name: 'Спутниковая сеть', flavor: 'Сигнал Пакта ловят даже в открытом океане.', icon: '🛰', baseCost: 2000000000, growth: 2.40, maxLevel: 25, reachPerLevel: 2500, incomePerLevel: 3000, boostPerLevel: 0.030, unlockAt: 700000000 },
    ];
  }
  if (!DATA.STARS) {
    DATA.STARS = [
      { id: 'blogger', name: 'Блогер-миллионник', flavor: 'Утром — челлендж, вечером — проповедь.', icon: '📱', baseCost: 120000, growth: 2.10, maxLevel: 10, bonusPerLevel: 0.030, unlockAt: 50000 },
      { id: 'singer', name: 'Эстрадная звезда', flavor: 'Её новый хит — гимн Пакта в трёх куплетах.', icon: '🎤', baseCost: 600000, growth: 2.15, maxLevel: 10, bonusPerLevel: 0.035, unlockAt: 250000 },
      { id: 'actress', name: 'Актриса экрана', flavor: 'На вопрос о вере она загадочно улыбается.', icon: '🎭', baseCost: 2500000, growth: 2.20, maxLevel: 10, bonusPerLevel: 0.040, unlockAt: 1000000 },
      { id: 'athlete', name: 'Чемпион арены', flavor: 'После победы он всегда смотрит в одну сторону.', icon: '🏃', baseCost: 12000000, growth: 2.20, maxLevel: 10, bonusPerLevel: 0.045, unlockAt: 5000000 },
      { id: 'anchor', name: 'Телеведущий', flavor: 'Вечерние новости начинаются с его улыбки.', icon: '🎙', baseCost: 50000000, growth: 2.25, maxLevel: 10, bonusPerLevel: 0.050, unlockAt: 20000000 },
      { id: 'preacher', name: 'Телепроповедник', flavor: 'Собирает стадионы и не задаёт неудобных вопросов.', icon: '📣', baseCost: 200000000, growth: 2.30, maxLevel: 10, bonusPerLevel: 0.055, unlockAt: 80000000 },
      { id: 'politician', name: 'Тайный советник', flavor: 'Его лицо не показывают по телевизору — только его решения.', icon: '🕴', baseCost: 900000000, growth: 2.30, maxLevel: 10, bonusPerLevel: 0.060, unlockAt: 300000000 },
      { id: 'icon', name: 'Икона эпохи', flavor: 'Её образ висит в каждом доме. И на каждом алтаре.', icon: '🌟', baseCost: 4000000000, growth: 2.35, maxLevel: 10, bonusPerLevel: 0.070, unlockAt: 1000000000 },
    ];
  }

  root.DarkPactGame = Game;
  root.DPFmt = Fmt;
  root.DARK_PACT_SAVE_KEY = SAVE_KEY;
  if (typeof module !== 'undefined' && module.exports) {
    module.exports = { Game, Fmt, SAVE_KEY };
  }
})(typeof window !== 'undefined' ? window : globalThis);
