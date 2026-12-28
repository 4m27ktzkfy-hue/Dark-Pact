/* Dark Pact — игровой движок (порт iOS-версии на Windows/Electron) */
(function (root) {
  const DATA = root.DP_DATA || (typeof require !== 'undefined' ? require('./data.js') : {});
  const SAVE_KEY = 'darkpact_windows_save_v2';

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
    return Math.ceil(base * Math.pow(growth, Math.max(0, level)));
  }

  // ---------- Дурак: карты и правила ----------
  const FOOL_SUITS = ['spades', 'hearts', 'diamonds', 'clubs'];
  const FOOL_TURN_SECONDS = 30;
  const FOOL_AI_DELAY = 0.8;

  function foolCard(suit, rank) {
    return { id: suit + '-' + rank, suit, rank };
  }
  function foolCanBeatCard(card, attack, trump) {
    if (card.suit === attack.suit) return card.rank > attack.rank;
    return card.suit === trump && attack.suit !== trump;
  }
  function foolCardStrength(card, trump) {
    return (card.suit === trump ? 20 : 0) + card.rank;
  }
  function foolSortHand(cards, trump) {
    return cards.slice().sort((a, b) => {
      const at = a.suit === trump;
      const bt = b.suit === trump;
      if (at !== bt) return at ? 1 : -1;
      if (a.suit !== b.suit) return FOOL_SUITS.indexOf(a.suit) - FOOL_SUITS.indexOf(b.suit);
      return a.rank - b.rank;
    });
  }
  function foolMakeDeck() {
    const deck = [];
    for (const suit of FOOL_SUITS) {
      for (let rank = 6; rank <= 14; rank += 1) deck.push(foolCard(suit, rank));
    }
    for (let i = deck.length - 1; i > 0; i -= 1) {
      const j = Math.floor(Math.random() * (i + 1));
      const tmp = deck[i];
      deck[i] = deck[j];
      deck[j] = tmp;
    }
    return deck;
  }
  function foolPendingIndex(match) {
    if (!match || !Array.isArray(match.table)) return -1;
    return match.table.findIndex((s) => !s.defense);
  }
  function foolTableRanks(table) {
    const ranks = new Set();
    for (const slot of table || []) {
      ranks.add(slot.attack.rank);
      if (slot.defense) ranks.add(slot.defense.rank);
    }
    return ranks;
  }
  function foolDefendedCount(table) {
    let count = 0;
    for (const slot of table || []) if (slot && slot.defense) count += 1;
    return count;
  }
  function foolMaxAttackCards(m) {
    const defenderCards = m.attackerIsPlayer ? (m.aiHand || []).length : (m.playerHand || []).length;
    return Math.min(6, defenderCards + foolDefendedCount(m.table));
  }
  function foolPickLine(lines) {
    if (!Array.isArray(lines) || !lines.length) return '';
    return lines[Math.floor(Math.random() * lines.length)];
  }
  function foolMatchTrump(match) {
    return match && match.noTrump ? null : (match ? match.trump : null);
  }
  function foolRewardText(kind, amount) {
    if (kind === 'influence') return '+' + Fmt.n(amount) + ' влияния';
    if (kind === 'followers') return '+' + Fmt.n(amount) + ' учеников';
    if (kind === 'usdt') return '+' + Fmt.n(amount) + ' USDT';
    if (kind === 'trophies') return '+' + amount + (amount === 1 ? ' трофей' : amount < 5 ? ' трофея' : ' трофеев');
    return '+' + amount + ' эссенции бездны';
  }
  function foolCountdown(seconds) {
    const total = Math.max(0, Math.ceil(Number(seconds) || 0));
    const h = Math.floor(total / 3600);
    const m = Math.floor((total % 3600) / 60);
    const s = total % 60;
    const p = (x) => String(x).padStart(2, '0');
    return p(h) + ':' + p(m) + ':' + p(s);
  }

  class Game {
    constructor(storage) {
      this.D = DATA;
      this.storage = storage || null;
      this.offlineGain = null;
      this.loadedFromSave = false;
      this._saveAccum = 0;
      this._badgeCounts = {};
      this._badgeSignals = {};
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
      this.refreshSacrifices();
      this.expireBeyond();
      this._beyondLastActivityAt = nowMs();
      this.refreshPilgrimages();
      if (this.loadedFromSave) this.applyOfflineOnLoad();
      this.refreshThemes(false);
      this.refreshRelics(true);
      this.refreshAssignments(nowMs());
      this.refreshAlchemy(nowMs());
      this.refreshBadges();
      this.refreshRewardOffers(nowMs(), true);
    }

    defaultState() {
      const now = nowMs();
      return {
        v: 1,
        influence: 0,
        usdt: 0,
        followers: 0,
        totalInfluence: 0,
        totalTaps: 0,
        levels: {},
        upgradeCooldowns: {},
        ritualEnds: {},
        cooldownEnds: {},
        ownedCountries: [],
        branches: {},
        branchStructureLevels: {},
        branchStructureEnds: {},
        sphereSegments: {},
        totalSpheresBought: 0,
        completedBuildings: [],
        buildingStartDates: {},
        cathedralStages: {},
        pilgrimages: {},
        collectedRelics: [],
        seals: 0,
        prestigeLevels: {},
        rebirths: 0,
        runInfluence: 0,
        chronicle: [],
        claimedAchievements: [],
        claimedAchievementCategoryRewards: [],
        achievementCounters: {},
        badgeSeen: {},
        foolProfile: { selectedOpponentId: 'widow', wins: 0, losses: 0, streak: 0, bestStreak: 0, winsByOpponent: {} },
        foolMatch: null,
        foolDaily: null,
        acolytes: 0,
        mediaLevels: {},
        starLevels: {},
        raidTrophies: 0,
        raidTargets: {},
        raidCooldowns: {},
        claimedRaidRewards: [],
        sectCurses: {},
        dossierAgents: {},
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
        orderLevels: {},
        legatesHired: 0,
        legateCountries: [],
        legateNextAt: {},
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
        sacrificeDay: -1,
        sacrificeOfferedToday: null,
        sacrificeGiftToday: null,
        sacrificeBoosts: {},
        sacrificeBonuses: {},
        beyondAttention: 0,
        beyondFrequency: 'normal',
        beyondIncomeFactor: 1,
        beyondIncomeEnds: 0,
        beyondDistortionKind: null,
        beyondDistortionEnds: 0,
        beyondEventArmed: false,
        beyondVisit: null,
        beyondVisitHistory: [],
        beyondAcceptedSigns: 0,
        beyondTurnedAway: 0,
        beyondWhisperCount: 0,
        beyondInterventionsCount: 0,
        beyondNextCheckAt: now + 30000,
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
        sectAssignments: [],
        nextPersonAt: now + 30000,
        nextSectLeaveAt: now + Math.floor(rand(300, 600)) * 1000,
        rewardOffers: [],
        rewardTapBoostEnds: 0,
        rewardIncomeBoostEnds: 0,
        nextRewardOfferAt: now + Math.floor(rand(90, 150)) * 1000,
        alchemyBrews: [],
        alchemySecondSlotUnlocked: false,
        alchemyTapBoostEnds: 0,
        alchemyIncomeBoostEnds: 0,
        alchemyFaithBoostEnds: 0,
        selectedLeaderId: 'leader_matryona',
        selectedLeaderSkinId: 'leader_matryona_s0',
        durakSkins: {},
        theme: 'crimsonPact',
        unlockedThemes: ['crimsonPact'],
        designStyle: 'pixel',
        hapticsOn: true,
        ambientOn: true,
        effectsOn: true,
        appearance: {
          backgroundAnimations: 0,
          particles: 0,
          cardSpeed: 0.5,
          buttonGlow: false,
          borderGlow: false,
          crtEffect: false,
          reduceMotion: false,
        },
        uiScale: 1,
        compactUI: false,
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
      const validAchIds = new Set((DATA.ACHIEVEMENTS || []).map((a) => a.id));
      s.claimedAchievements = s.claimedAchievements.filter((id) => validAchIds.has(id));
      if (!Array.isArray(s.claimedAchievementCategoryRewards)) s.claimedAchievementCategoryRewards = [];
      const validAchievementCats = new Set((DATA.ACHIEVEMENT_CATEGORIES || []).map((c) => c.id));
      s.claimedAchievementCategoryRewards = s.claimedAchievementCategoryRewards.filter((id) => validAchievementCats.has(id));
      if (!s.achievementCounters || typeof s.achievementCounters !== 'object') s.achievementCounters = {};
      const achCounters = {};
      for (const [k, v] of Object.entries(s.achievementCounters)) {
        if (Number(v) > 0) achCounters[k] = Math.floor(Number(v));
      }
      s.achievementCounters = achCounters;
      if (!s.badgeSeen || typeof s.badgeSeen !== 'object' || Array.isArray(s.badgeSeen)) s.badgeSeen = {};
      const keptBadgeKeys = new Set(['world.captures', 'world.missions']);
      const cleanedBadgeSeen = {};
      for (const [key, ids] of Object.entries(s.badgeSeen)) {
        if (!keptBadgeKeys.has(key) || !Array.isArray(ids)) continue;
        const uniq = Array.from(new Set(ids.filter((x) => typeof x === 'string' && x)));
        if (uniq.length) cleanedBadgeSeen[key] = uniq;
      }
      s.badgeSeen = cleanedBadgeSeen;
      const chars = DATA.FOOL_CHARACTER_BY_ID || {};
      const defaultOpp = DATA.FOOL_CHARACTERS && DATA.FOOL_CHARACTERS[0] ? DATA.FOOL_CHARACTERS[0].id : 'widow';
      if (!s.foolProfile || typeof s.foolProfile !== 'object' || Array.isArray(s.foolProfile)) {
        s.foolProfile = { selectedOpponentId: defaultOpp, wins: 0, losses: 0, streak: 0, bestStreak: 0, winsByOpponent: {} };
      } else {
        if (!chars[s.foolProfile.selectedOpponentId]) s.foolProfile.selectedOpponentId = defaultOpp;
        for (const k of ['wins', 'losses', 'streak', 'bestStreak']) {
          s.foolProfile[k] = Math.max(0, Math.floor(Number(s.foolProfile[k]) || 0));
        }
        if (!s.foolProfile.winsByOpponent || typeof s.foolProfile.winsByOpponent !== 'object') s.foolProfile.winsByOpponent = {};
      }
      if (s.foolMatch) {
        const m = s.foolMatch;
        const valid = m && typeof m === 'object' && chars[m.opponentID]
          && Array.isArray(m.deck) && Array.isArray(m.playerHand) && Array.isArray(m.aiHand) && Array.isArray(m.table)
          && FOOL_SUITS.includes(m.trump) && typeof m.attackerIsPlayer === 'boolean' && typeof m.turnIsPlayer === 'boolean';
        if (valid) {
          if (typeof m.playerBeats !== 'number') m.playerBeats = 0;
          if (typeof m.lastEventSeq !== 'number') m.lastEventSeq = 0;
          if (m.finished === undefined) m.finished = false;
          if (m.handLimit !== undefined) m.handLimit = Math.max(1, Math.min(6, Math.floor(Number(m.handLimit) || 6)));
          m.noTrump = !!m.noTrump;
          m.isDailyChallenge = !!m.isDailyChallenge;
        } else {
          s.foolMatch = null;
        }
      } else {
        s.foolMatch = null;
      }
      if (s.foolDaily) {
        const d = s.foolDaily;
        const rules = DATA.FOOL_DAILY_RULE_BY_ID || {};
        const validDaily = d && typeof d === 'object' && typeof d.dateKey === 'string' && d.dateKey
          && chars[d.opponentID] && rules[d.rule];
        if (validDaily) {
          d.completed = !!d.completed;
          if (d.result !== 'win' && d.result !== 'lose') d.result = null;
          if (typeof d.resolvedAt !== 'number') d.resolvedAt = null;
        } else {
          s.foolDaily = null;
        }
      } else {
        s.foolDaily = null;
      }
      if (!Array.isArray(s.unlockedThemes)) s.unlockedThemes = ['crimsonPact'];
      s.uiScale = clamp(Number.isFinite(Number(s.uiScale)) ? Number(s.uiScale) : 1, 0.85, 1.30);
      s.compactUI = !!s.compactUI;
      // Настройки анимаций и фона
      if (!s.appearance || typeof s.appearance !== 'object' || Array.isArray(s.appearance)) {
        s.appearance = {
          backgroundAnimations: 0,
          particles: 0,
          cardSpeed: 0.5,
          buttonGlow: false,
          borderGlow: false,
          crtEffect: false,
          reduceMotion: false,
        };
      } else {
        s.appearance.backgroundAnimations = clamp(Number(s.appearance.backgroundAnimations) || 0, 0, 1);
        s.appearance.particles = clamp(Number(s.appearance.particles) || 0, 0, 1);
        s.appearance.cardSpeed = clamp(Number.isFinite(Number(s.appearance.cardSpeed)) ? Number(s.appearance.cardSpeed) : 0.5, 0, 1);
        for (const key of ['buttonGlow', 'borderGlow', 'crtEffect', 'reduceMotion']) {
          s.appearance[key] = !!s.appearance[key];
        }
      }
      if (!Array.isArray(s.sectPeople)) s.sectPeople = [];
      for (const p of s.sectPeople) {
        if (!p || typeof p !== 'object') continue;
        p.stage = clamp(Math.floor(Number(p.stage) || 0), 0, 9);
        p.skillLevel = clamp(Math.floor(Number(p.skillLevel) || 0), 0, 5);
        p.faith = clamp(Number.isFinite(Number(p.faith)) ? Math.round(Number(p.faith)) : 80, 0, 100);
        if (typeof p.skinId !== 'string') p.skinId = '';
      }
      if (!Array.isArray(s.sectAssignments)) s.sectAssignments = [];
      {
        const personIds = new Set(s.sectPeople.map((p) => p.id));
        const seenAssigned = new Set();
        s.sectAssignments = s.sectAssignments.filter((a) => {
          if (!a || typeof a !== 'object') return false;
          if (!personIds.has(a.personId) || !DATA.SECT_ASSIGNMENT_BY_ID[a.kind]) return false;
          if (!Number.isFinite(Number(a.endsAt)) || !Number.isFinite(Number(a.startedAt))) return false;
          if (seenAssigned.has(a.personId) || seenAssigned.size >= DATA.SECT_ASSIGNMENT_MAX_ACTIVE) return false;
          seenAssigned.add(a.personId);
          a.startedAt = Number(a.startedAt);
          a.endsAt = Number(a.endsAt);
          return true;
        });
      }
      s.nextSectLeaveAt = Number(s.nextSectLeaveAt) || (nowMs() + Math.floor(rand(300, 600)) * 1000);
      s.usdt = Math.max(0, Number(s.usdt) || 0);
      if (!Array.isArray(s.rewardOffers)) s.rewardOffers = [];
      s.rewardOffers = s.rewardOffers.slice(0, 3).filter((o) => o && typeof o === 'object');
      s.rewardTapBoostEnds = Number(s.rewardTapBoostEnds) || 0;
      s.rewardIncomeBoostEnds = Number(s.rewardIncomeBoostEnds) || 0;
      s.nextRewardOfferAt = Number(s.nextRewardOfferAt) || (nowMs() + Math.floor(rand(240, 420)) * 1000);
      s.alchemySecondSlotUnlocked = !!s.alchemySecondSlotUnlocked;
      if (!Array.isArray(s.alchemyBrews)) s.alchemyBrews = [];
      {
        const maxAlchemySlots = s.alchemySecondSlotUnlocked ? DATA.ALCHEMY_RULES.slots : 1;
        const seenAlchemySlots = new Set();
        s.alchemyBrews = s.alchemyBrews.filter((b) => {
          if (!b || typeof b !== 'object' || !DATA.ALCHEMY_ELIXIR_BY_ID[b.elixir]) return false;
          const slot = Number(b.slot);
          if (!Number.isInteger(slot) || slot < 0 || slot >= maxAlchemySlots || seenAlchemySlots.has(slot)) return false;
          if (!Number.isFinite(Number(b.startedAt)) || !Number.isFinite(Number(b.endsAt))) return false;
          if (Number(b.endsAt) <= Number(b.startedAt)) return false;
          seenAlchemySlots.add(slot);
          b.slot = slot;
          b.startedAt = Number(b.startedAt);
          b.endsAt = Number(b.endsAt);
          return true;
        });
      }
      s.alchemyTapBoostEnds = Number(s.alchemyTapBoostEnds) || 0;
      s.alchemyIncomeBoostEnds = Number(s.alchemyIncomeBoostEnds) || 0;
      s.alchemyFaithBoostEnds = Number(s.alchemyFaithBoostEnds) || 0;
      if (typeof s.selectedLeaderId !== 'string') s.selectedLeaderId = 'leader_matryona';
      if (typeof s.selectedLeaderSkinId !== 'string') s.selectedLeaderSkinId = 'leader_matryona_s0';
      if (!s.durakSkins || typeof s.durakSkins !== 'object') s.durakSkins = {};
      if (!Array.isArray(s.completedBuildings)) s.completedBuildings = [];
      if (!s.buildingStartDates || typeof s.buildingStartDates !== 'object') s.buildingStartDates = {};
      if (!s.branchStructureLevels || typeof s.branchStructureLevels !== 'object') s.branchStructureLevels = {};
      if (!s.branchStructureEnds || typeof s.branchStructureEnds !== 'object') s.branchStructureEnds = {};
      if (!s.dossierAgents || typeof s.dossierAgents !== 'object') s.dossierAgents = {};
      if (!Array.isArray(s.claimedRaidRewards)) s.claimedRaidRewards = [];
      if (!s.sectCurses || typeof s.sectCurses !== 'object') s.sectCurses = {};
      const curseNow = nowMs();
      const restoredCurses = {};
      for (const [targetId, c] of Object.entries(s.sectCurses)) {
        const def = DATA.RAID_TARGET_BY_ID[targetId];
        if (!def || def.isMainRival || !c || typeof c !== 'object') continue;
        if (!DATA.SECT_CURSE_BY_ID[c.kind] || !(c.endsAt > curseNow)) continue;
        restoredCurses[targetId] = {
          kind: c.kind,
          targetID: targetId,
          targetName: def.name,
          tier: Math.max(1, Math.floor(Number(c.tier) || 1)),
          endsAt: Number(c.endsAt),
        };
      }
      s.sectCurses = restoredCurses;
      s.sacrificeDay = Math.floor(Number(s.sacrificeDay));
      if (!Number.isFinite(s.sacrificeDay)) s.sacrificeDay = -1;
      if (!DATA.SACRIFICE_BY_ID[s.sacrificeOfferedToday]) s.sacrificeOfferedToday = null;
      if (!s.sacrificeOfferedToday || (s.sacrificeGiftToday !== 'temporary' && s.sacrificeGiftToday !== 'permanent')) {
        s.sacrificeGiftToday = null;
      }
      if (!s.sacrificeBoosts || typeof s.sacrificeBoosts !== 'object') s.sacrificeBoosts = {};
      const restoredSacBoosts = {};
      const sacNow = nowMs();
      for (const [k, v] of Object.entries(s.sacrificeBoosts)) {
        if (DATA.SACRIFICE_BOOST_BY_ID[k] && typeof v === 'number' && v > sacNow) restoredSacBoosts[k] = v;
      }
      s.sacrificeBoosts = restoredSacBoosts;
      if (!s.sacrificeBonuses || typeof s.sacrificeBonuses !== 'object') s.sacrificeBonuses = {};
      const restoredSacBonuses = {};
      for (const [k, v] of Object.entries(s.sacrificeBonuses)) {
        if (DATA.SACRIFICE_PERMANENT_BY_ID[k] && Number(v) > 0) restoredSacBonuses[k] = Number(v);
      }
      s.sacrificeBonuses = restoredSacBonuses;
      // Тот, кто за пределами
      s.beyondAttention = clamp(Number(s.beyondAttention) || 0, 0, 100);
      if (!['normal', 'rare', 'off'].includes(s.beyondFrequency)) s.beyondFrequency = 'normal';
      s.beyondIncomeFactor = Number(s.beyondIncomeFactor) || 1;
      s.beyondIncomeEnds = Number(s.beyondIncomeEnds) || 0;
      if (!(s.beyondIncomeEnds > nowMs()) || s.beyondIncomeFactor < 0.5 || s.beyondIncomeFactor > 1.5) {
        s.beyondIncomeEnds = 0;
        s.beyondIncomeFactor = 1;
      }
      if (!['flicker', 'eye', 'scramble'].includes(s.beyondDistortionKind)) s.beyondDistortionKind = null;
      s.beyondDistortionEnds = Number(s.beyondDistortionEnds) || 0;
      if (!(s.beyondDistortionEnds > nowMs())) {
        s.beyondDistortionKind = null;
        s.beyondDistortionEnds = 0;
      }
      s.beyondEventArmed = !!s.beyondEventArmed;
      if (!s.beyondVisit || typeof s.beyondVisit !== 'object' || !s.beyondVisit.text) s.beyondVisit = null;
      if (!Array.isArray(s.beyondVisitHistory)) s.beyondVisitHistory = [];
      s.beyondVisitHistory = s.beyondVisitHistory
        .filter((v) => v && typeof v === 'object' && typeof v.text === 'string')
        .slice(0, 6);
      s.beyondAcceptedSigns = Math.max(0, Math.floor(Number(s.beyondAcceptedSigns) || 0));
      s.beyondTurnedAway = Math.max(0, Math.floor(Number(s.beyondTurnedAway) || 0));
      s.beyondWhisperCount = Math.max(0, Math.floor(Number(s.beyondWhisperCount) || 0));
      s.beyondInterventionsCount = Math.max(0, Math.floor(Number(s.beyondInterventionsCount) || 0));
      s.beyondNextCheckAt = Number(s.beyondNextCheckAt) || (nowMs() + 30000);
      if (!s.cathedralStages || typeof s.cathedralStages !== 'object') s.cathedralStages = {};
      const cath = {};
      for (const [k, v] of Object.entries(s.cathedralStages)) {
        const def = DATA.CATHEDRAL_BY_ID[k];
        if (def && v > 0) cath[k] = Math.min(def.stages, Math.floor(v));
      }
      s.cathedralStages = cath;
      if (!s.pilgrimages || typeof s.pilgrimages !== 'object') s.pilgrimages = {};
      const pil = {};
      for (const [k, v] of Object.entries(s.pilgrimages)) {
        if (v && typeof v === 'object' && v.endsAt > 0) pil[k] = v;
      }
      s.pilgrimages = pil;
      // Ордена служителей
      if (!s.orderLevels || typeof s.orderLevels !== 'object') s.orderLevels = {};
      const ord = {};
      for (const [k, v] of Object.entries(s.orderLevels)) {
        const def = DATA.ORDER_BY_ID[k];
        if (def && v > 0) ord[k] = Math.min(def.maxLevel, Math.max(0, Math.floor(v)));
      }
      s.orderLevels = ord;
      // Легаты
      s.legatesHired = Math.min(DATA.LEGATES.maxLegates, Math.max(0, Math.floor(Number(s.legatesHired) || 0)));
      if (!Array.isArray(s.legateCountries)) s.legateCountries = [];
      const ownedLegates = s.legateCountries.filter((id, i, arr) =>
        s.ownedCountries.includes(id) && arr.indexOf(id) === i
      ).slice(0, s.legatesHired);
      s.legateCountries = ownedLegates;
      if (!s.legateNextAt || typeof s.legateNextAt !== 'object') s.legateNextAt = {};
      const nextMap = {};
      for (const id of ownedLegates) {
        const val = s.legateNextAt[id];
        if (typeof val === 'number' && val > 0) nextMap[id] = val;
      }
      s.legateNextAt = nextMap;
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
      // Совместимость со старыми id целей
      for (const legacy of ['crimsonCross', 'voidBrethren', 'glassEye', 'lastDay', 'silenceLegion', 'blackStar']) {
        if (this.state.raidTargets[legacy] && !DATA.RAID_TARGET_BY_ID[legacy]) {
          delete this.state.raidTargets[legacy];
        }
      }
    }

    raidBasePower(def) {
      if (def.isMainRival) return Math.max(500, this.state.rivalInfluence || 500);
      const stageInfluence = def.stageInfluence || 0;
      const referenceIncome = Math.max(0.05, stageInfluence * 0.00055);
      return Math.ceil(referenceIncome * 120);
    }

    initialRaidState(def) {
      const basePower = def.isMainRival ? Math.max(500, this.state.rivalInfluence || 500) : this.raidBasePower(def);
      return {
        power: basePower,
        followers: basePower * 4,
        archives: def.baseArchives,
        morale: 100,
        reputation: 100,
        defeated: 0,
        opSuccesses: {},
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
    upgradeCost(def) { return Math.ceil(progressionCost(def.baseCost, def.growth, this.level(def.id)) * 0.45); }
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
      this.beyondAddAttention(0.25);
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
    achievementDef(id) { return (DATA.ACHIEVEMENT_BY_ID && DATA.ACHIEVEMENT_BY_ID[id]) || null; }
    achievementCategoryDef(id) { return (DATA.ACHIEVEMENT_CATEGORY_BY_ID && DATA.ACHIEVEMENT_CATEGORY_BY_ID[id]) || null; }
    achievementCounter(key) {
      return (this.state.achievementCounters && this.state.achievementCounters[key]) || 0;
    }
    bumpAchievementCounter(key, by = 1) {
      if (!key || !by) return;
      if (!this.state.achievementCounters || typeof this.state.achievementCounters !== 'object') {
        this.state.achievementCounters = {};
      }
      this.state.achievementCounters[key] = this.achievementCounter(key) + by;
    }
    achievementStatValue(stat, param) {
      const s = this.state;
      switch (stat) {
        case 'taps': return s.totalTaps;
        case 'tapValue': return this.tapValue;
        case 'followersPerTap': return this.followersPerTap;
        case 'rituals': return s.totalRituals;
        case 'followers': return s.followers;
        case 'followersPerSecond': return this.followersPerSecond;
        case 'followersGained': return s.totalFollowersGained;
        case 'acolytes': return s.acolytes;
        case 'sectPeople': return s.sectPeople.length;
        case 'countries': return s.ownedCountries.length;
        case 'capturedCountries': return this.capturedCountryCount;
        case 'spheresBought': return s.totalSpheresBought || 0;
        case 'branches': return Object.values(s.branches || {}).reduce((a, b) => a + (Number(b) || 0), 0);
        case 'missionsDone': return (s.missionCompletedCountries || []).length;
        case 'cathedralsBuilt': return this.cathedralBuiltCount;
        case 'raidWins': return s.totalRaidsWon || 0;
        case 'raidDefeated': return s.totalRaidsDefeated || 0;
        case 'trophies': return s.raidTrophies;
        case 'raidPower': return this.raidPower;
        case 'raidUniqueRewards': return (s.claimedRaidRewards || []).length;
        case 'dossierAgents': return Object.values(s.dossierAgents || {}).reduce((a, b) => a + (Number(b) || 0), 0);
        case 'essence': return s.abyssEssence;
        case 'abyssBlessings': return (s.abyssBlessings || []).length;
        case 'abyssFloors': return (s.abyssTrialCycle || 0) * 5 + (s.abyssTrialFloor || 0);
        case 'abyssCycles': return s.abyssTrialCycle || 0;
        case 'familiarLevels': return Object.values(s.familiarLevels || {}).reduce((a, b) => a + (Number(b) || 0), 0);
        case 'relics': return (s.collectedRelics || []).length;
        case 'shrines': return Object.keys(s.shrineInventory || {}).length;
        case 'reliquaryFilled': return (s.reliquarySlots || []).filter(Boolean).length;
        case 'shrineUpgrades': return Object.values(s.shrineUpgrades || {}).reduce((a, b) => a + (Number(b) || 0), 0);
        case 'cryptLevels': return Object.values(s.cryptLevels || {}).reduce((a, b) => a + (Number(b) || 0), 0);
        case 'rebirths': return s.rebirths || 0;
        case 'seals': return s.seals || 0;
        case 'prestigeLevels': return Object.values(s.prestigeLevels || {}).reduce((a, b) => a + (Number(b) || 0), 0);
        case 'sectLimit': return this.sectPeopleLimit();
        case 'legates': return s.legatesHired || 0;
        case 'totalInfluence': return s.totalInfluence || 0;
        case 'runInfluence': return s.runInfluence || 0;
        case 'income': return this.incomePerSecond;
        case 'buildingsDone': return (s.completedBuildings || []).length;
        case 'orderLevels': return Object.values(s.orderLevels || {}).reduce((a, b) => a + (Number(b) || 0), 0);
        case 'mediaReach': return this.mediaReach;
        case 'mediaLevels': return Object.values(s.mediaLevels || {}).reduce((a, b) => a + (Number(b) || 0), 0);
        case 'mediaOwned': return Object.values(s.mediaLevels || {}).filter((v) => v > 0).length;
        case 'starLevels': return this.starsTotalLevels;
        case 'mediaBoost': return this.mediaBoost;
        case 'events': return s.totalEvents || 0;
        case 'playSeconds': return s.playSeconds || 0;
        case 'themesUnlocked': return this.unlockedThemeCount;
        case 'themeUnlocked': return param && this.themeUnlocked(param) ? 1 : 0;
        case 'themeSelected': return s.theme === param ? 1 : 0;
        case 'counter': return this.achievementCounter(param || '');
        case 'beyondInterventions': return s.beyondInterventionsCount || 0;
        case 'beyondWhispers': return s.beyondWhisperCount || 0;
        case 'beyondAccepted': return s.beyondAcceptedSigns || 0;
        case 'beyondTurnedAway': return s.beyondTurnedAway || 0;
        case 'beyondVisits': return (s.beyondVisitHistory || []).length;
        case 'beyondAttention': return s.beyondAttention || 0;
        default: return 0;
      }
    }
    achievementProgressValue(def) {
      return def ? this.achievementStatValue(def.stat, def.param) : 0;
    }
    achievementMet(id) {
      const def = this.achievementDef(id);
      return !!def && this.achievementProgressValue(def) >= def.target;
    }
    achievementProgress(id) {
      const def = this.achievementDef(id);
      if (!def) return '';
      const v = this.achievementProgressValue(def);
      const fmt = (x) => {
        if (x >= 1000) return Fmt.n(x);
        if (x === Math.floor(x)) return String(x);
        return Fmt.rate(x);
      };
      return fmt(v) + ' / ' + fmt(def.target);
    }
    achievementProgressFraction(id) {
      const def = this.achievementDef(id);
      if (!def || !(def.target > 0)) return 0;
      return clamp(this.achievementProgressValue(def) / def.target, 0, 1);
    }
    achievementRewardText(def) {
      if (!def || !def.reward) return '—';
      const r = def.reward;
      const parts = [];
      if (r.influence > 0) parts.push('+' + Fmt.n(r.influence) + ' влияния');
      if (r.followers > 0) parts.push('+' + Fmt.n(r.followers) + ' учеников');
      if (r.usdt > 0) parts.push('+' + Fmt.rate(r.usdt) + ' USDT');
      if (r.relic) {
        const relic = DATA.RELICS.find((x) => x.id === r.relic);
        if (relic) parts.push('реликвия «' + relic.name + '»');
      }
      return parts.length ? parts.join(' · ') : '—';
    }
    achievementCategoryRewardText(catId) {
      const def = this.achievementCategoryDef(catId);
      if (!def) return '—';
      const r = def.reward || {};
      const parts = [];
      if (r.influence > 0) parts.push('+' + Fmt.n(r.influence) + ' влияния');
      if (r.followers > 0) parts.push('+' + Fmt.n(r.followers) + ' учеников');
      if (r.usdt > 0) parts.push('+' + Fmt.rate(r.usdt) + ' USDT');
      if (r.relic) {
        const relic = DATA.RELICS.find((x) => x.id === r.relic);
        if (relic) parts.push('реликвия «' + relic.name + '»');
      }
      parts.push('титул «' + def.rewardTitle + '»');
      parts.push('значок «' + def.rewardBadgeName + '»');
      return parts.join(' · ');
    }
    canClaimAchievement(id) {
      return !this.state.claimedAchievements.includes(id) && this.achievementMet(id);
    }
    applyAchievementReward(reward) {
      if (!reward) return;
      if (reward.influence > 0) {
        this.state.influence += reward.influence;
        this.state.totalInfluence += reward.influence;
        this.state.runInfluence += reward.influence;
      }
      if (reward.followers > 0) this.addFollowers(reward.followers, true);
      if (reward.usdt > 0) this.state.usdt = (this.state.usdt || 0) + reward.usdt;
      if (reward.relic) {
        const relic = DATA.RELICS.find((x) => x.id === reward.relic);
        if (relic && !this.hasRelic(relic.id)) {
          this.state.collectedRelics.push(relic.id);
          this.addChronicle('Получена реликвия «' + relic.name + '»: +' + Math.round(relic.bonus * 100) + '% к множителю', relic.icon);
        }
      }
      if (reward.trophies > 0) this.state.raidTrophies += reward.trophies;
      if (reward.essence > 0) this.state.abyssEssence += reward.essence;
    }
    claimAchievement(id) {
      if (!this.canClaimAchievement(id)) return false;
      const def = this.achievementDef(id);
      this.state.claimedAchievements.push(id);
      this.applyAchievementReward(def ? def.reward : null);
      this.addChronicle('Достижение «' + (def ? def.name : id) + '»: ' + (def ? this.achievementRewardText(def) : '—'), def ? def.icon : '🏆');
      return true;
    }
    achievementRewardClaimed(catId) {
      return (this.state.claimedAchievementCategoryRewards || []).includes(catId);
    }
    canClaimAchievementCategoryReward(catId) {
      if (this.achievementRewardClaimed(catId)) return false;
      const cat = this.achievementCategoryDef(catId);
      if (!cat) return false;
      const defs = DATA.ACHIEVEMENTS.filter((a) => a.cat === catId);
      return defs.length > 0 && defs.every((a) => this.state.claimedAchievements.includes(a.id));
    }
    claimAchievementCategoryReward(catId) {
      if (!this.canClaimAchievementCategoryReward(catId)) return false;
      const cat = this.achievementCategoryDef(catId);
      if (!Array.isArray(this.state.claimedAchievementCategoryRewards)) this.state.claimedAchievementCategoryRewards = [];
      this.state.claimedAchievementCategoryRewards.push(catId);
      this.applyAchievementReward(cat.reward);
      this.addChronicle('Категория достижений «' + cat.title + '» пройдена: титул «' + cat.rewardTitle + '», значок «' + cat.rewardBadgeName + '»', cat.icon);
      return true;
    }
    achievementTitles() {
      return DATA.ACHIEVEMENT_CATEGORIES
        .filter((c) => this.achievementRewardClaimed(c.id))
        .map((c) => c.rewardTitle);
    }
    achievementBadges() {
      return DATA.ACHIEVEMENT_CATEGORIES.filter((c) => this.achievementRewardClaimed(c.id));
    }
    activeAchievementTitle() {
      const t = this.achievementTitles();
      return t.length ? t[t.length - 1] : null;
    }

    // ---------- Счётчики уведомлений ----------
    badgeCount(key) {
      return (this._badgeCounts && this._badgeCounts[key]) || 0;
    }
    acknowledgeBadge(key) {
      if (!key) return;
      this.refreshBadges();
      const current = this._badgeSignals ? this._badgeSignals[key] : null;
      if (!current || !current.size) return;
      const ids = Array.from(current);
      if (!this.state.badgeSeen || typeof this.state.badgeSeen !== 'object') this.state.badgeSeen = {};
      let changed = false;
      const addTo = (k) => {
        const old = new Set(this.state.badgeSeen[k] || []);
        const before = old.size;
        for (const id of ids) old.add(id);
        if (old.size !== before) {
          this.state.badgeSeen[k] = Array.from(old).sort();
          changed = true;
        }
      };
      addTo(key);
      const dot = key.indexOf('.');
      if (dot > 0) {
        const parent = key.slice(0, dot);
        if (['temple', 'disciples', 'sect', 'buildings', 'rituals', 'world', 'raids', 'more'].includes(parent)) {
          addTo(parent);
        }
      }
      if (changed) {
        this.refreshBadges();
        this.save();
      }
    }
    acknowledgeSignal(key, signal) {
      if (!key || !signal) return;
      if (!this.state.badgeSeen || typeof this.state.badgeSeen !== 'object') this.state.badgeSeen = {};
      const seen = new Set(this.state.badgeSeen[key] || []);
      if (seen.has(signal)) return;
      seen.add(signal);
      this.state.badgeSeen[key] = Array.from(seen).sort();
      const dot = key.indexOf('.');
      if (dot > 0) {
        const parent = key.slice(0, dot);
        if (['temple', 'disciples', 'sect', 'buildings', 'rituals', 'world', 'raids', 'more'].includes(parent)) {
          const pSeen = new Set(this.state.badgeSeen[parent] || []);
          pSeen.add(signal);
          this.state.badgeSeen[parent] = Array.from(pSeen).sort();
        }
      }
      this.refreshBadges();
      this.save();
    }
    acknowledgeCapture(countryID) {
      this.acknowledgeSignal('world.captures', 'capture:' + countryID);
    }
    acknowledgeCompletedMissions() {
      for (const countryID of (this.state.missionCompletedCountries || [])) {
        this.acknowledgeSignal('world.missions', 'mission:' + countryID);
      }
    }
    refreshBadges(now = nowMs()) {
      const signals = this.computeBadgeSignals(now);
      this._badgeSignals = signals;
      const previousSeen = (this.state && this.state.badgeSeen && typeof this.state.badgeSeen === 'object')
        ? this.state.badgeSeen : {};
      const keys = new Set(Object.keys(signals));
      for (const k of Object.keys(previousSeen)) keys.add(k);
      const newSeen = {};
      let seenChanged = false;
      const counts = {};
      for (const key of keys) {
        const current = signals[key] || new Set();
        const old = new Set(Array.isArray(previousSeen[key]) ? previousSeen[key] : []);
        const retained = new Set();
        for (const id of old) { if (current.has(id)) retained.add(id); }
        if (retained.size !== old.size) seenChanged = true;
        if (retained.size) newSeen[key] = Array.from(retained).sort();
        let unseen = 0;
        for (const id of current) { if (!retained.has(id)) unseen += 1; }
        if (unseen > 0) counts[key] = unseen;
      }
      if (seenChanged && this.state) {
        this.state.badgeSeen = newSeen;
      }
      this._badgeCounts = counts;
    }
    computeBadgeSignals(now = nowMs()) {
      return this.computeIncidentBadgeSignals(now);
    }
    computeIncidentBadgeSignals(now = nowMs()) {
      const raw = {};
      const add = (key, signal) => {
        if (!raw[key]) raw[key] = new Set();
        raw[key].add(signal);
      };
      const s = this.state;
      // Мир: захваты стран и завершённые миссии (снимаются просмотром карточки/миссий).
      for (const id of (s.ownedCountries || [])) {
        if (this.isCountryCaptured(id)) add('world.captures', 'capture:' + id);
      }
      for (const countryID of (s.missionCompletedCountries || [])) {
        add('world.missions', 'mission:' + countryID);
      }
      // Ещё: награды достижений и дела инквизиции.
      const claimed = new Set(s.claimedAchievements || []);
      const statCache = new Map();
      for (const def of (DATA.ACHIEVEMENTS || [])) {
        if (claimed.has(def.id)) continue;
        const cacheKey = def.stat + '|' + (def.param || '');
        let value = statCache.get(cacheKey);
        if (value === undefined) {
          value = this.achievementStatValue(def.stat, def.param);
          statCache.set(cacheKey, value);
        }
        if (value >= def.target) add('more.achievements', 'ach:' + def.id);
      }
      for (const cat of (DATA.ACHIEVEMENT_CATEGORIES || [])) {
        if (this.canClaimAchievementCategoryReward(cat.id)) add('more.achievements', 'cat:' + cat.id);
      }
      for (const heresy of (s.heresyCases || [])) {
        add('more.inquisition', 'heresy:' + heresy.id);
      }
      for (const offer of (s.rewardOffers || [])) {
        add('more.rewards', 'reward:' + offer.id);
      }
      const tabChildren = {
        world: ['world.captures', 'world.missions'],
        more: ['more.achievements', 'more.inquisition', 'more.rewards'],
      };
      const signals = {};
      for (const key of Object.keys(raw)) signals[key] = new Set(raw[key]);
      for (const [tab, children] of Object.entries(tabChildren)) {
        const union = new Set(raw[tab] || []);
        for (const child of children) {
          const childSignals = raw[child];
          if (childSignals) for (const id of childSignals) union.add(id);
        }
        signals[tab] = union;
      }
      return signals;
    }
    _legacyComputeBadgeSignals(now = nowMs()) {
      const raw = {};
      const add = (key, signal) => {
        if (!raw[key]) raw[key] = new Set();
        raw[key].add(signal);
      };
      const s = this.state;
      // Храм
      if (!s.omenChosen) add('temple.omen', 'omen');
      if (this.canCelebrateFestival(now)) add('temple.calendar', 'festival');
      if (!s.sacrificeOfferedToday && (DATA.SACRIFICES || []).some((d) => this.canAffordSacrifice(d))) {
        add('temple.sacrifice', 'sacrifice');
      }
      // Ученики
      for (const def of DATA.UPGRADES) {
        if (this.canBuyUpgrade(def)) add('disciples.cat.' + def.cat, 'upgrade:' + def.id);
      }
      for (const def of DATA.ORDERS) {
        if (this.canBuyOrder(def)) add('disciples.orders', 'order:' + def.id);
      }
      for (const def of (DATA.MEDIA_OUTLETS || [])) {
        if (this.canUpgradeOutlet(def)) add('disciples.mediaStars', 'media:' + def.id);
      }
      for (const def of (DATA.STARS || [])) {
        if (this.canUpgradeStar(def)) add('disciples.mediaStars', 'star:' + def.id);
      }
      for (const def of (DATA.FAMILIARS || [])) {
        if (this.canUpgradeFamiliar(def)) add('more.familiars', 'familiar:' + def.id);
      }
      // Секта
      for (const person of (s.sectPeople || [])) {
        add('sect.people', 'person:' + person.id);
      }
      // Строения: завершённые фазы
      for (const def of DATA.BUILDINGS) {
        let completed = 0;
        if (this.isBuildingBuilt(def.id)) completed = def.phases;
        else if (s.buildingStartDates && s.buildingStartDates[def.id]) {
          completed = this.buildingProgressState(def, s.buildingStartDates[def.id], now).completedPhases;
        }
        for (let phase = 1; phase <= completed; phase += 1) {
          add('buildings', 'building:' + def.id + ':p' + phase);
        }
      }
      // Обряды
      for (const def of DATA.RITUALS) {
        if (this.canCastRitual(def, now) && !this.ritualActive(def.id, now)) {
          add('rituals', 'ritual:' + def.id);
        }
      }
      // Мир
      for (const countryID of (s.missionCompletedCountries || [])) {
        add('world.missions', 'mission:' + countryID);
      }
      for (const id of (s.ownedCountries || [])) {
        if (this.isCountryCaptured(id)) add('world.captures', 'capture:' + id);
      }
      for (const def of DATA.CATHEDRALS) {
        if (this.canBuildCathedral(def)) add('world.cathedrals', 'cathedral:' + def.countryID);
      }
      if (this.pilgrimageUnlocked) {
        for (const route of this.pilgrimageRoutes()) {
          if (this.canStartPilgrimage(route)) add('world.pilgrimage', 'pilgrimage:' + route.id);
        }
      }
      // Рейды
      for (const def of (DATA.ABYSS_BLESSINGS || [])) {
        if (this.canBuyBlessing(def)) add('raids.abyss', 'blessing:' + def.id);
      }
      const floor = this.abyssFloorDef(s.abyssTrialFloor);
      if (floor && this.canAttemptAbyssTrial(floor)) {
        add('raids.trials', 'trial:' + s.abyssTrialCycle + ':' + s.abyssTrialFloor);
      }
      for (const target of DATA.RAID_TARGETS) {
        for (const op of this.raidOperationDefs(target.id)) {
          if (this.canPerformRaid(op, target.id, now)) add('raids.ops.' + target.id, 'op:' + op.op);
        }
      }
      // Ещё
      const claimed = new Set(s.claimedAchievements || []);
      const statCache = new Map();
      for (const def of (DATA.ACHIEVEMENTS || [])) {
        if (claimed.has(def.id)) continue;
        const cacheKey = def.stat + '|' + (def.param || '');
        let value = statCache.get(cacheKey);
        if (value === undefined) {
          value = this.achievementStatValue(def.stat, def.param);
          statCache.set(cacheKey, value);
        }
        if (value >= def.target) add('more.achievements', 'ach:' + def.id);
      }
      for (const cat of (DATA.ACHIEVEMENT_CATEGORIES || [])) {
        if (this.canClaimAchievementCategoryReward(cat.id)) add('more.achievements', 'cat:' + cat.id);
      }
      for (const heresy of (s.heresyCases || [])) {
        add('more.inquisition', 'heresy:' + heresy.id);
      }
      for (const def of (DATA.CRYPT_RECIPES || [])) {
        if (this.canForge(def)) add('more.crypt', 'crypt:' + def.id);
      }
      for (const def of (DATA.MARKET_LOTS || [])) {
        if ((s.blackMarketPurchased || []).includes(def.id)) continue;
        const affordable = def.pay === 'essence' ? s.abyssEssence >= def.price : s.raidTrophies >= def.price;
        if (affordable) add('more.market', 'market:' + def.id);
      }
      // Вкладка объединяет счётчики своих разделов.
      const categoryKeys = (DATA.UPGRADE_CATS || []).map((c) => 'disciples.cat.' + c.id);
      const raidOpKeys = DATA.RAID_TARGETS.map((t) => 'raids.ops.' + t.id);
      const tabChildren = {
        temple: ['temple.omen', 'temple.calendar', 'temple.sacrifice'],
        disciples: ['disciples.orders', 'disciples.mediaStars'].concat(categoryKeys),
        sect: ['sect.people'],
        world: ['world.missions', 'world.cathedrals', 'world.pilgrimage', 'world.captures'],
        raids: ['raids.abyss', 'raids.trials'].concat(raidOpKeys),
        more: ['more.achievements', 'more.inquisition', 'more.crypt', 'more.market', 'more.familiars'],
      };
      const signals = {};
      for (const key of Object.keys(raw)) signals[key] = new Set(raw[key]);
      for (const [tab, children] of Object.entries(tabChildren)) {
        const union = new Set(raw[tab] || []);
        for (const child of children) {
          const childSignals = raw[child];
          if (childSignals) for (const id of childSignals) union.add(id);
        }
        signals[tab] = union;
      }
      return signals;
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
      return cost !== null && this.state.influence >= cost;
    }
    upgradeShrine(id) {
      if (!this.canUpgradeShrine(id)) return false;
      const cost = this.shrineUpgradeCost(id);
      this.state.influence -= cost;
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
      const reward = def ? (def.dismantle || 2) * (DATA.SHRINE_DISMANTLE_INFLUENCE_PER_POINT || 12000) : 24000;
      this.addInfluence(reward);
      if (def) this.addChronicle('Святыня «' + def.name + '» разобрана: +' + Fmt.n(reward) + ' влияния', '✨');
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
      this.beyondAddAttention(0.5);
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
    raidRewardBonus(type) {
      let sum = 0;
      for (const targetId of (this.state.claimedRaidRewards || [])) {
        const def = DATA.RAID_TARGET_BY_ID[targetId];
        if (!def || !def.uniqueReward || def.uniqueReward.kind !== type) continue;
        sum += def.uniqueReward.value || 0;
      }
      return sum;
    }
    get raidRewardTapMultiplier() { return 1 + this.raidRewardBonus('tap'); }
    get raidRewardIncomeMultiplier() { return 1 + this.raidRewardBonus('income'); }
    get raidRewardFollowerMultiplier() { return 1 + this.raidRewardBonus('followers'); }
    get raidRewardRaidMultiplier() { return 1 + this.raidRewardBonus('raidPower'); }
    get globalMult() {
      return this.allMultTotal * this.relicMultiplier * this.starsMultiplier * this.raidTrophyMultiplier;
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
      return base * this.orderFollowerMultiplier * this.festivalBoost('followerRate') * this.buildingsFollowerRateMultiplier
        * (1 + this.branchSchoolFollowerBonus) * this.raidRewardFollowerMultiplier * this.curseFollowerRateFactor;
    }
    get followerIncomeBase() { return 0.4 + this.upgradeSum('followerIncomeAdd'); }
    get followerIncomeMultTotal() { return this.upgradeProduct('followerIncomeMult'); }
    get countryMultTotal() { return this.upgradeProduct('countryMult'); }
    get acolyteMultTotal() { return this.upgradeProduct('acolyteMult'); }
    get eventRewardUpgradeAdd() { return this.upgradeSum('eventRewardAdd'); }
    get eventRateUpgradeMul() { return this.upgradeProduct('eventRateMul'); }
    get raidPowerUpgradeAdd() { return this.upgradeSum('raidPowerAdd'); }
    get sphereEfficiencyAdd() {
      return this.upgradeSum('sphereEfficiencyAdd') + 0.10 * this.cryptLevel('legateBrand')
        + this.abyssSphereEfficiencyAdd + this.cathedralSphereEfficiencyAdd;
    }
    get costDiscount() { return Math.min(0.6, this.upgradeSum('costReduce')); }
    get passiveInfluencePerSecond() {
      let total = 0;
      for (const u of DATA.UPGRADES) {
        if (u.eff === 'influenceRateAdd') total += u.val * this.level(u.id);
      }
      return total;
    }
    get festivalAllIncomeMultiplier() { return this.festivalBoost('allIncome'); }
    get festivalTapMultiplier() { return this.festivalBoost('tapPower'); }
    get festivalFollowerIncomeMultiplier() { return this.festivalBoost('followerIncome'); }
    get festivalRaidMultiplier() { return this.festivalBoost('raidPower'); }
    get festivalEventMultiplier() { return this.festivalBoost('eventReward'); }
    get festivalCountryMultiplier() { return this.festivalBoost('countryIncome'); }

    get rewardTapActive() { return (this.state.rewardTapBoostEnds || 0) > nowMs(); }
    get rewardIncomeActive() { return (this.state.rewardIncomeBoostEnds || 0) > nowMs(); }
    get rewardTapMultiplier() { return this.rewardTapActive ? 2.0 : 1.0; }
    get rewardIncomeMultiplier() { return this.rewardIncomeActive ? 2.0 : 1.0; }

    get alchemyTapActive() { return (this.state.alchemyTapBoostEnds || 0) > nowMs(); }
    get alchemyIncomeActive() { return (this.state.alchemyIncomeBoostEnds || 0) > nowMs(); }
    get alchemyFaithActive() { return (this.state.alchemyFaithBoostEnds || 0) > nowMs(); }
    get alchemyTapRemaining() { return Math.max(0, ((this.state.alchemyTapBoostEnds || 0) - nowMs()) / 1000); }
    get alchemyIncomeRemaining() { return Math.max(0, ((this.state.alchemyIncomeBoostEnds || 0) - nowMs()) / 1000); }
    get alchemyFaithRemaining() { return Math.max(0, ((this.state.alchemyFaithBoostEnds || 0) - nowMs()) / 1000); }
    get alchemyTapMultiplier() { return this.alchemyTapActive ? 3.0 : 1.0; }
    get alchemyIncomeMultiplier() { return this.alchemyIncomeActive ? 2.0 : 1.0; }
    get alchemyFaithMultiplier() { return this.alchemyFaithActive ? 2.0 : 1.0; }

    get tapValue() {
      // Все прежние военные бонусы перекованы в пламя проповеди.
      const repurposed = (1 + this.raidPowerUpgradeAdd)
        * this.orderRaidMultiplier
        * this.festivalRaidMultiplier
        * this.reliquaryRaidMultiplier
        * this.cathedralRaidMultiplier
        * this.buildingsRaidMultiplier
        * (1 + this.familiarBonus('raid'))
        * this.warPrestigeMultiplier
        * this.raidRitualBoost
        * this.powerSphereMultiplier;
      return this.tapAddTotal * this.tapMultTotal * this.globalMult * this.tapBoost
        * this.prestigeTapMultiplier * this.orderTapMultiplier * this.festivalTapMultiplier * this.omenTapMultiplier
        * this.sacrificeTapMultiplier
        * (1 + this.familiarBonus('tap')) * this.streetsSphereMultiplier
        * this.buildingsTapMultiplier * this.raidRewardTapMultiplier
        * this.rewardTapMultiplier * this.alchemyTapMultiplier * repurposed * this.peopleBonusMultiplier;
    }

    get commonIncomeBuff() {
      return this.incomeBoost * this.festivalAllIncomeMultiplier * this.abyssIncomeMultiplier
        * this.blackMarketIncomeMultiplier * this.omenIncomeMultiplier * this.templeRaidIncomeFactor
        * this.cathedralIncomeMultiplier;
    }
    get influencePerFollower() {
      return this.followerIncomeBase * this.followerIncomeMultTotal * this.prestigeFollowerMultiplier
        * this.globalMult * this.commonIncomeBuff * this.festivalFollowerIncomeMultiplier
        * this.streetsSphereMultiplier * this.faithSphereMultiplier
        * this.buildingsFollowerIncomeMultiplier * this.buildingsIncomeMultiplier
        * this.raidRewardIncomeMultiplier;
    }
    get followerIncomePerSecond() {
      return this.state.followers * this.influencePerFollower * this.curseFollowerIncomeFactor
        * this.sacrificeFollowerIncomeMultiplier;
    }
    get mediaIncomePerSecond() {
      return this.mediaOutletIncomeBase * this.mediaPrestigeMultiplier * this.globalMult
        * this.commonIncomeBuff * this.mediaBoost * this.mediaSphereMultiplier * this.faithSphereMultiplier
        * this.buildingsMediaMultiplier * this.buildingsIncomeMultiplier * this.raidRewardIncomeMultiplier;
    }
    get acolyteIncomePerSecond() {
      return this.state.acolytes * 2 * this.tapValue * this.acolyteMultTotal * this.commonIncomeBuff
        * this.faithSphereMultiplier * this.buildingsIncomeMultiplier * this.raidRewardIncomeMultiplier;
    }
    get countryIncomePerSecond() {
      let sum = 0;
      for (const id of this.state.ownedCountries) {
        const def = DATA.COUNTRY_BY_ID[id];
        if (def) sum += this.countryIncome(def);
      }
      return sum;
    }
    countryBaseIncome(def) {
      return def.income
        * (this.isCountryCaptured(def.id) ? 1.5 : 1.0)
        * this.faithSphereMultiplier
        * this.moneySphereMultiplier
        * this.countryMultTotal
        * this.globalMult
        * this.abyssIncomeMultiplier
        * this.cathedralIncomeMultiplier
        * (1 + this.familiarBonus('country'))
        * this.buildingsCountryMultiplier
        * this.buildingsIncomeMultiplier;
    }
    countryIncome(def) {
      if (!this.state.ownedCountries.includes(def.id)) return 0;
      return this.countryBaseIncome(def)
        * 8
        * this.branchMultiplier(def.id)
        * this.incomeBoost
        * this.countryRitualBoost
        * this.festivalCountryMultiplier
        * this.festivalAllIncomeMultiplier
        * this.heresyIncomeFactor(def.id)
        * this.blackMarketIncomeMultiplier
        * this.omenIncomeMultiplier
        * this.templeRaidIncomeFactor
        * (1 + this.branchParishIncomeBonus(def.id))
        * this.sacrificeCountryIncomeMultiplier;
    }
    get incomePerSecond() {
      return (this.followerIncomePerSecond + this.countryIncomePerSecond
        + this.mediaIncomePerSecond + this.acolyteIncomePerSecond)
        * this.beyondIncomeMultiplier * this.rewardIncomeMultiplier * this.sacrificeIncomeMultiplier * this.alchemyIncomeMultiplier;
    }
    incomeBreakdown() {
      const mult = this.beyondIncomeMultiplier * this.rewardIncomeMultiplier * this.sacrificeIncomeMultiplier * this.alchemyIncomeMultiplier;
      return [
        { label: 'Ученики', value: this.followerIncomePerSecond * mult },
        { label: 'Страны', value: this.countryIncomePerSecond * mult },
        { label: 'СМИ', value: this.mediaIncomePerSecond * mult },
        { label: 'Служки', value: this.acolyteIncomePerSecond * mult },
      ].filter((x) => x.value > 0);
    }

    get raidPower() {
      const econ = Math.max(this.tapValue * 40, this.incomePerSecond * 120);
      const boost = (1 + this.raidPowerUpgradeAdd)
        * this.orderRaidMultiplier
        * this.festivalRaidMultiplier
        * this.cryptRaidMultiplier
        * this.abyssRaidMultiplier
        * this.warPrestigeMultiplier
        * this.raidRitualBoost
        * this.blackMarketRaidMultiplier
        * (1 + this.familiarBonus('raid'))
        * this.reliquaryRaidMultiplier
        * this.powerSphereMultiplier
        * this.buildingsRaidMultiplier
        * this.raidRewardRaidMultiplier
        * this.cathedralRaidMultiplier
        * this.curseRaidPowerFactor
        * this.sacrificeRaidMultiplier;
      return econ * boost;
    }

    // ---------- Страны и сферы ----------
    countryOwned(id) { return this.state.ownedCountries.includes(id); }
    missionCompleted(id) { return this.state.missionCompletedCountries.includes(id); }
    countryPaybackSeconds(def) {
      const missionFactor = this.missionCompleted(def.id) ? DATA.MISSIONS.discount : 1;
      return (48 * 3600 * def.difficulty * (1 - this.costDiscount) * missionFactor) / (8 * this.branchMultiplier(def.id));
    }
    countryPaybackText(def) {
      const seconds = this.countryPaybackSeconds(def);
      if (seconds <= 0) return '—';
      if (seconds < 60) return 'меньше минуты';
      return '≈ ' + Fmt.duration(seconds);
    }
    countryPriceBase(def) { return def.income * 8; }
    countryCost(def) {
      const base = this.countryPriceBase(def) * 48 * 3600 * def.difficulty * (1 - this.costDiscount);
      const missionFactor = this.missionCompleted(def.id) ? DATA.MISSIONS.discount : 1;
      return Math.ceil(Math.max(0.5, base * missionFactor));
    }
    buyCountry(id) {
      const def = DATA.COUNTRY_BY_ID[id];
      if (!def || this.countryOwned(id)) return false;
      const cost = this.countryCost(def);
      if (this.state.influence < cost) return false;
      this.state.influence -= cost;
      this.state.ownedCountries.push(id);
      this.beyondAddAttention(4.0);
      this.addChronicle('Страна ' + def.name + ' начинает обращение', '🗺');
      return true;
    }
    branchCount(id) { return this.state.branches[id] || 0; }
    branchMultiplier(id) { return 1 + 0.50 * this.branchCount(id); }
    branchCost(id, index) {
      const def = DATA.COUNTRY_BY_ID[id];
      if (!def) return Infinity;
      const base = this.countryPriceBase(def) * 900 * def.difficulty * Math.pow(2, index);
      return Math.ceil(Math.max(1, base * (1 - this.costDiscount)));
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
      this.beyondAddAttention(0.3);
      this.addChronicle('Открыт филиал «' + def.cities[next] + '» в стране ' + def.name, '🏙');
      return true;
    }

    // Структуры филиалов
    branchStructureKey(countryID, cityIndex, structureID) { return countryID + '|' + cityIndex + '|' + structureID; }
    parseBranchStructureKey(key) {
      const parts = String(key || '').split('|');
      if (parts.length !== 3) return null;
      const countryID = parts[0];
      const cityIndex = Number(parts[1]);
      const structureID = parts[2];
      if (!DATA.COUNTRY_BY_ID[countryID] || !DATA.BRANCH_STRUCTURE_BY_ID[structureID] || !(cityIndex >= 0)) return null;
      return { countryID, cityIndex, structureID };
    }
    branchStructureLevel(countryID, cityIndex, structureID) {
      const key = this.branchStructureKey(countryID, cityIndex, structureID);
      const def = DATA.BRANCH_STRUCTURE_BY_ID[structureID];
      const maxLevel = def ? def.maxLevel : 0;
      return Math.min(maxLevel, Math.max(0, this.state.branchStructureLevels[key] || 0));
    }
    branchStructureEndsAt(countryID, cityIndex, structureID) {
      return this.state.branchStructureEnds[this.branchStructureKey(countryID, cityIndex, structureID)] || null;
    }
    branchStructureRemaining(countryID, cityIndex, structureID, now = nowMs()) {
      const end = this.branchStructureEndsAt(countryID, cityIndex, structureID);
      if (!end) return 0;
      return Math.max(0, (end - now) / 1000);
    }
    branchStructureDuration(def, currentLevel) {
      if (!def.levelDurations.length) return 0;
      return def.levelDurations[Math.min(Math.max(0, currentLevel), def.levelDurations.length - 1)];
    }
    branchStructureCost(countryID, cityIndex, structureID, currentLevel) {
      const def = DATA.BRANCH_STRUCTURE_BY_ID[structureID];
      if (!def) return Infinity;
      const base = this.branchCost(countryID, cityIndex) * def.costFactor * Math.pow(def.costGrowth, currentLevel);
      return Math.ceil(Math.max(1, base));
    }
    canUpgradeBranchStructure(countryID, cityIndex, structureID) {
      const def = DATA.BRANCH_STRUCTURE_BY_ID[structureID];
      const country = DATA.COUNTRY_BY_ID[countryID];
      if (!def || !country) return false;
      if (!this.countryOwned(countryID) || this.branchCount(countryID) <= cityIndex) return false;
      if (this.branchStructureEndsAt(countryID, cityIndex, structureID)) return false;
      const level = this.branchStructureLevel(countryID, cityIndex, structureID);
      if (level >= def.maxLevel) return false;
      const cost = this.branchStructureCost(countryID, cityIndex, structureID, level);
      return this.state.influence >= cost;
    }
    upgradeBranchStructure(countryID, cityIndex, structureID) {
      if (!this.canUpgradeBranchStructure(countryID, cityIndex, structureID)) return false;
      const def = DATA.BRANCH_STRUCTURE_BY_ID[structureID];
      const country = DATA.COUNTRY_BY_ID[countryID];
      const level = this.branchStructureLevel(countryID, cityIndex, structureID);
      const cost = this.branchStructureCost(countryID, cityIndex, structureID, level);
      this.state.influence -= cost;
      const key = this.branchStructureKey(countryID, cityIndex, structureID);
      this.state.branchStructureEnds[key] = nowMs() + this.branchStructureDuration(def, level) * 1000;
      this.addChronicle('Начато развитие филиала «' + country.cities[cityIndex] + '»: ' + def.name + ' до ур. ' + (level + 1), def.icon);
      return true;
    }
    branchStructureSum(countryID, structureID) {
      const count = this.branchCount(countryID);
      if (count <= 0) return 0;
      let total = 0;
      for (let i = 0; i < count; i++) total += this.branchStructureLevel(countryID, i, structureID);
      return total;
    }
    branchTotalStructureLevels(countryID, cityIndex) {
      let total = 0;
      for (const def of DATA.BRANCH_STRUCTURES) total += this.branchStructureLevel(countryID, cityIndex, def.id);
      return total;
    }
    branchMaxStructureLevels() {
      return DATA.BRANCH_STRUCTURES.reduce((sum, d) => sum + d.maxLevel, 0);
    }
    branchGrowthStage(countryID, cityIndex) {
      const fraction = this.branchTotalStructureLevels(countryID, cityIndex) / Math.max(1, this.branchMaxStructureLevels());
      if (fraction >= 0.85) return 4;
      if (fraction >= 0.60) return 3;
      if (fraction >= 0.35) return 2;
      if (fraction >= 0.15) return 1;
      return 0;
    }
    branchParishIncomeBonus(countryID) {
      return this.branchStructureSum(countryID, 'parish') * 0.10;
    }
    get branchSchoolFollowerBonus() {
      let total = 0;
      for (const id of this.state.ownedCountries) {
        total += this.branchStructureSum(id, 'school') + this.branchStructureSum(id, 'shelter');
      }
      return total * 0.05;
    }
    branchStructureSphereBonus(countryID, sphere) {
      let total = 0;
      for (const def of DATA.BRANCH_STRUCTURES) {
        if (def.effect.type === 'sphere' && def.effect.sphere === sphere) {
          total += this.branchStructureSum(countryID, def.id) * def.effect.value;
        }
      }
      return total;
    }
    branchShelterSlowdown(countryID) {
      const levels = this.branchStructureSum(countryID, 'shelter');
      return Math.max(0.25, 1 - levels * 0.08);
    }
    refreshBranchStructures(now = nowMs()) {
      const ends = this.state.branchStructureEnds || {};
      const completed = Object.keys(ends).filter((k) => ends[k] <= now);
      if (!completed.length) return;
      for (const key of completed) {
        delete ends[key];
        const parsed = this.parseBranchStructureKey(key);
        if (!parsed) continue;
        const def = DATA.BRANCH_STRUCTURE_BY_ID[parsed.structureID];
        const country = DATA.COUNTRY_BY_ID[parsed.countryID];
        if (!def || !country || !this.countryOwned(country.id)) continue;
        if (this.branchCount(country.id) <= parsed.cityIndex) continue;
        const current = this.branchStructureLevel(parsed.countryID, parsed.cityIndex, parsed.structureID);
        if (current >= def.maxLevel) continue;
        const next = current + 1;
        this.state.branchStructureLevels[key] = next;
        this.addChronicle('Филиал «' + country.cities[parsed.cityIndex] + '»: ' + def.name + ' улучшен до ур. ' + next, def.icon);
      }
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
    // Бонусы сфер: +1% за сегмент, +10% за захваченную страну особой сферы,
    // каждый филиал усиливает особую сферу страны на +50%.
    sphereCountryContribution(countryID, sphere) {
      const segments = this.sphereSegmentsOf(countryID, sphere);
      if (!segments) return 0;
      const def = DATA.COUNTRY_BY_ID[countryID];
      const branchBoost = def && def.specialty === sphere ? 1 + 0.50 * this.branchCount(countryID) : 1;
      return segments * branchBoost * 0.01;
    }
    sphereBonus(sphere) {
      let sum = 0;
      for (const id of this.state.ownedCountries) {
        sum += this.sphereCountryContribution(id, sphere);
        const def = DATA.COUNTRY_BY_ID[id];
        if (def && def.specialty === sphere && this.isCountryCaptured(id)) sum += 0.10;
        sum += this.branchStructureSphereBonus(id, sphere);
      }
      return sum;
    }
    get streetsSphereMultiplier() { return 1 + this.sphereBonus('streets'); }
    get faithSphereMultiplier() { return 1 + this.sphereBonus('faith'); }
    get mediaSphereMultiplier() { return 1 + this.sphereBonus('media'); }
    get moneySphereMultiplier() { return 1 + this.sphereBonus('money'); }
    get powerSphereMultiplier() { return 1 + this.sphereBonus('power'); }
    get starsSphereMultiplier() { return 1 + this.sphereBonus('stars'); }
    countrySphereFactor(id) {
      // Совместимость: суммарный бонус всех сфер страны к её доходу.
      const base = 1 + this.countryTotalSegments(id) * 0.01;
      return this.isCountryCaptured(id) ? base * 1.5 : base;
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
      const base = this.countryPriceBase(def) * 240 * sphere.costFactor * Math.pow(1.32, seg);
      const discounted = base * (1 - this.costDiscount) / Math.max(1, 1 + this.sphereEfficiencyAdd);
      return Math.ceil(Math.max(1, discounted));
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
      this.applySphereSegment(countryId, sphereId);
      this.beyondAddAttention(0.4);
      return true;
    }
    applySphereSegment(countryId, sphereId) {
      const def = DATA.COUNTRY_BY_ID[countryId];
      if (!def || !this.countryOwned(countryId)) return;
      const seg = this.sphereSegmentsOf(countryId, sphereId);
      if (seg >= DATA.SPHERE_SEGMENTS) return;
      const wasCaptured = this.isCountryCaptured(countryId);
      const key = this.sphereKey(countryId, sphereId);
      this.state.sphereSegments[key] = seg + 1;
      this.state.totalSpheresBought = (this.state.totalSpheresBought || 0) + 1;
      if (seg + 1 === DATA.SPHERE_SEGMENTS) {
        const sphere = DATA.SPHERE_BY_ID[sphereId];
        this.addChronicle('Сфера «' + sphere.name + '» в стране ' + def.name + ' под контролем Пакта', '🏴');
      }
      if (!wasCaptured && this.isCountryCaptured(countryId)) {
        this.addChronicle('Страна ' + def.name + ' полностью под Пактом: доход страны +50%, особая сфера усилена', '🏴');
      }
    }

    // ---------- Миссии ----------
    missionCost(def) {
      return Math.ceil(Math.max(this.countryPriceBase(def) * DATA.MISSIONS.costSeconds * def.difficulty, DATA.MISSIONS.minCost));
    }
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

    // ---------- Люди секты (не больше десяти избранных) ----------
    sectPeopleLimit() { return DATA.SECT_MAX_PEOPLE || 10; }
    nextPersonFollowersNeeded() {
      return 4 * Math.pow(1.75, Math.max(0, this.state.sectPeople.length));
    }
    nextPersonInfluenceNeeded() {
      return 150 * Math.pow(1.75, Math.max(0, this.state.sectPeople.length));
    }
    _generateSectPerson(now) {
      const first = ['Иван', 'Марья', 'Пётр', 'Ольга', 'Яков', 'Анна', 'Лука', 'Зоя', 'Тихон', 'Агата', 'Фома', 'Варвара'];
      const last = ['Пепельный', 'Тихий', 'Свечной', 'Чёрный', 'Слепой', 'Ржавый', 'Полуночный', 'Бледный', 'Хромой', 'Молчаливый'];
      const name = first[Math.floor(Math.random() * first.length)] + ' ' + last[Math.floor(Math.random() * last.length)];
      const id = Math.random().toString(36).slice(2) + String(now);
      return { id, name, joinedAt: now, stage: 0, skillLevel: 0, skinId: '', faith: Math.floor(rand(60, 81)) };
    }
    personStageName(stage) { return (DATA.PERSON_STAGES || ['Послушник'])[clamp(Math.floor(stage || 0), 0, 9)]; }
    personStageCost(person) { return Math.ceil(80 * Math.pow(1.32, clamp(Math.floor(person.stage || 0), 0, 9))); }
    personSkillCost(person) { return Math.ceil(60 * Math.pow(1.28, clamp(Math.floor(person.skillLevel || 0), 0, 5))); }
    personFaith(person) {
      return clamp(Number.isFinite(Number(person.faith)) ? Number(person.faith) : 80, 0, 100);
    }
    get peopleBonusMultiplier() {
      const busy = this.assignedPersonIds();
      let bonus = 0;
      for (const p of (this.state.sectPeople || [])) {
        if (busy.has(p.id)) continue;
        const faithMult = (0.5 + 0.5 * this.personFaith(p) / 100) * this.alchemyFaithMultiplier;
        bonus += (0.01 * (p.stage || 0) + 0.005 * (p.skillLevel || 0)) * faithMult;
      }
      return 1 + bonus;
    }
    trainPersonStage(personId) {
      const p = (this.state.sectPeople || []).find((x) => x.id === personId);
      if (!p || (p.stage || 0) >= 9) return false;
      const cost = this.personStageCost(p);
      if (this.state.influence < cost) return false;
      this.state.influence -= cost;
      p.stage = (p.stage || 0) + 1;
      this.addChronicle(p.name + ' получает ступень «' + this.personStageName(p.stage) + '»', '👤');
      this.save();
      return true;
    }
    trainPersonSkill(personId) {
      const p = (this.state.sectPeople || []).find((x) => x.id === personId);
      if (!p || (p.skillLevel || 0) >= 5) return false;
      const cost = this.personSkillCost(p);
      if (this.state.influence < cost) return false;
      this.state.influence -= cost;
      p.skillLevel = (p.skillLevel || 0) + 1;
      this.addChronicle(p.name + ' осваивает навык до уровня ' + p.skillLevel, '📖');
      this.save();
      return true;
    }
    refreshSect(now = nowMs()) {
      if (this.state.sectPeople.length < this.sectPeopleLimit()
          && (this.state.followers >= this.nextPersonFollowersNeeded() || this.state.totalInfluence >= this.nextPersonInfluenceNeeded())
          && now >= this.state.nextPersonAt) {
        const person = this._generateSectPerson(now);
        this.state.sectPeople.push(person);
        this.state.nextPersonAt = now + Math.floor(rand(300, 720)) * 1000;
        this.addChronicle('В секту вступил новый человек: ' + person.name + ' (людей: ' + this.state.sectPeople.length + ' из ' + this.sectPeopleLimit() + ')', '👤');
      }
      // Люди уходят редко: проверка раз в 5–10 минут и лишь в 1% случаев.
      if (!(this.state.nextSectLeaveAt > 0)) this.state.nextSectLeaveAt = now + Math.floor(rand(300, 600)) * 1000;
      if (now >= this.state.nextSectLeaveAt) {
        this.state.nextSectLeaveAt = now + Math.floor(rand(300, 600)) * 1000;
        if (this.state.sectPeople.length && Math.random() < 0.01) {
          const idx = Math.floor(Math.random() * this.state.sectPeople.length);
          const leaver = this.state.sectPeople.splice(idx, 1)[0];
          if (leaver) this.addChronicle(leaver.name + ' покидает секту', '🚶');
        }
      }
    }

    // ---------- Поручения людей секты ----------
    assignmentFor(personId) {
      return (this.state.sectAssignments || []).find((a) => a.personId === personId) || null;
    }
    assignedPersonIds() {
      return new Set((this.state.sectAssignments || []).map((a) => a.personId));
    }
    freePeopleForAssignment() {
      const busy = this.assignedPersonIds();
      return (this.state.sectPeople || []).filter((p) => !busy.has(p.id));
    }
    canStartAssignment(personId) {
      const list = this.state.sectAssignments || [];
      if (list.length >= DATA.SECT_ASSIGNMENT_MAX_ACTIVE) return false;
      if (!(this.state.sectPeople || []).some((p) => p.id === personId)) return false;
      return !list.some((a) => a.personId === personId);
    }
    startAssignment(kindId, personId, durationHours, now = nowMs()) {
      const def = DATA.SECT_ASSIGNMENT_BY_ID[kindId];
      if (!def || !this.canStartAssignment(personId)) return false;
      const person = (this.state.sectPeople || []).find((p) => p.id === personId);
      if (!person) return false;
      let hours = Math.round(Number(durationHours) || 1);
      if (!DATA.SECT_ASSIGNMENT_DURATIONS.includes(hours)) {
        hours = DATA.SECT_ASSIGNMENT_DURATIONS.reduce((best, h) => (Math.abs(h - hours) < Math.abs(best - hours) ? h : best), 1);
      }
      if (!Array.isArray(this.state.sectAssignments)) this.state.sectAssignments = [];
      const assignment = {
        id: 'asg_' + now + '_' + Math.floor(Math.random() * 1e6),
        personId,
        personName: person.name,
        kind: kindId,
        startedAt: now,
        endsAt: now + hours * 3600000,
      };
      this.state.sectAssignments.push(assignment);
      this.addChronicle(person.name + ' отправлен(а) на поручение «' + def.title + '»', def.icon);
      this.save();
      return true;
    }
    _grantRewardOffer(offer) {
      if (!Array.isArray(this.state.rewardOffers)) this.state.rewardOffers = [];
      while (this.state.rewardOffers.length >= 3) this.state.rewardOffers.shift();
      this.state.rewardOffers.push(offer);
    }
    refreshAssignments(now = nowMs()) {
      const list = this.state.sectAssignments || [];
      if (!list.length) return;
      const ids = new Set((this.state.sectPeople || []).map((p) => p.id));
      let changed = false;
      const kept = list.filter((a) => {
        if (ids.has(a.personId)) return true;
        changed = true;
        return false;
      });
      const due = kept.filter((a) => now >= a.endsAt).sort((a, b) => a.endsAt - b.endsAt);
      if (!due.length) {
        if (changed) this.state.sectAssignments = kept;
        return;
      }
      const dueIds = new Set(due.map((a) => a.id));
      this.state.sectAssignments = kept.filter((a) => !dueIds.has(a.id));
      for (const a of due) this._completeAssignment(a, now);
    }
    _completeAssignment(a, now) {
      const person = (this.state.sectPeople || []).find((p) => p.id === a.personId);
      const def = DATA.SECT_ASSIGNMENT_BY_ID[a.kind];
      if (!person || !def) return;
      const hours = Math.max(0.25, (a.endsAt - a.startedAt) / 3600000);
      const stage = person.stage || 0;
      const skill = person.skillLevel || 0;
      const mult = (1 + 0.12 * stage) * (1 + 0.06 * skill);
      const offerId = 'offer_' + now + '_' + Math.floor(Math.random() * 1e6);
      let offer = null;
      if (a.kind === 'sermon') {
        const gain = Math.max(80, this.incomePerSecond * 90 * hours) * mult;
        offer = { id: offerId, kind: 'influence', amount: Math.ceil(gain), payload: null, createdAt: now };
      } else if (a.kind === 'tithe') {
        const gain = Math.max(8, this.incomePerSecond * 75 * hours) * mult;
        offer = { id: offerId, kind: 'usdt', amount: Math.ceil(gain), payload: null, createdAt: now };
      } else if (a.kind === 'relicHunt') {
        const uncollected = DATA.RELICS.filter((r) => r.kind !== 'worldCrown' && !this.hasRelic(r.id));
        const chance = Math.min(0.9, (0.22 + 0.025 * stage + 0.015 * skill) * (1 + 0.15 * (hours - 1)));
        if (Math.random() < chance && uncollected.length) {
          const relic = uncollected[Math.floor(Math.random() * uncollected.length)];
          offer = { id: offerId, kind: 'relic', amount: 0, payload: relic.id, createdAt: now };
        } else if (Math.random() < 0.35) {
          offer = { id: offerId, kind: Math.random() < 0.5 ? 'tapBoost' : 'incomeBoost', amount: 600, payload: null, createdAt: now };
        } else {
          const gain = Math.max(60, this.incomePerSecond * 60 * hours) * mult;
          offer = { id: offerId, kind: 'influence', amount: Math.ceil(gain), payload: null, createdAt: now };
        }
      } else if (a.kind === 'mentoring') {
        const faith = Math.min(40, (5 + 1.2 * stage + 0.8 * skill) * (1 + 0.15 * (hours - 1)));
        offer = { id: offerId, kind: 'sectFaith', amount: Math.ceil(faith), payload: person.id, createdAt: now };
      }
      if (offer) this._grantRewardOffer(offer);
      this.addChronicle('Поручение выполнено: ' + a.personName + ' — «' + def.title + '»', def.icon);
      this.save();
    }

    // ---------- Строения секты ----------
    buildingDef(id) { return DATA.BUILDING_BY_ID[id]; }
    isBuildingBuilt(id) { return (this.state.completedBuildings || []).includes(id); }
    nextBuildingDef() { return DATA.BUILDINGS.find((b) => !this.isBuildingBuilt(b.id)) || null; }
    isBuildingUnlocked(def) {
      if (this.isBuildingBuilt(def.id) || this.state.buildingStartDates[def.id]) return true;
      const idx = DATA.BUILDINGS.findIndex((b) => b.id === def.id);
      if (idx <= 0) return true;
      return this.isBuildingBuilt(DATA.BUILDINGS[idx - 1].id);
    }
    buildingBonus(effect) {
      let sum = 0;
      for (const id of (this.state.completedBuildings || [])) {
        const def = DATA.BUILDING_BY_ID[id];
        if (def && def.effect === effect) sum += def.bonus;
      }
      return sum;
    }
    get buildingsFollowerIncomeMultiplier() { return 1 + this.buildingBonus('followerIncome'); }
    get buildingsFollowerRateMultiplier() { return 1 + this.buildingBonus('followerRate'); }
    get buildingsMediaMultiplier() { return 1 + this.buildingBonus('mediaIncome'); }
    get buildingsTapMultiplier() { return 1 + this.buildingBonus('tap'); }
    get buildingsEventMultiplier() { return 1 + this.buildingBonus('eventReward'); }
    get buildingsCountryMultiplier() { return 1 + this.buildingBonus('countryIncome'); }
    get buildingsRaidMultiplier() { return 1 + this.buildingBonus('raidPower'); }
    get buildingsIncomeMultiplier() { return 1 + this.buildingBonus('income'); }
    buildingProgressState(def, startedAt, now = nowMs()) {
      const elapsed = Math.max(0, (now - startedAt) / 1000);
      const durations = def.phaseDurations;
      if (!(def.totalDuration > 0)) {
        return { completedPhases: def.phases, phaseFraction: 1, phaseRemaining: 0, totalFraction: 1, isComplete: true };
      }
      let remaining = elapsed;
      for (let i = 0; i < durations.length; i++) {
        if (remaining >= durations[i]) { remaining -= durations[i]; continue; }
        return {
          completedPhases: i,
          phaseFraction: Math.min(1, Math.max(0, remaining / durations[i])),
          phaseRemaining: Math.max(0, durations[i] - remaining),
          totalFraction: Math.min(1, elapsed / def.totalDuration),
          isComplete: false,
        };
      }
      return { completedPhases: def.phases, phaseFraction: 1, phaseRemaining: 0, totalFraction: 1, isComplete: true };
    }
    canStartBuilding(def) {
      return this.isBuildingUnlocked(def)
        && !this.isBuildingBuilt(def.id)
        && !this.state.buildingStartDates[def.id]
        && this.state.influence >= def.cost;
    }
    startBuilding(id) {
      const def = DATA.BUILDING_BY_ID[id];
      if (!def || !this.canStartBuilding(def)) return false;
      this.state.influence -= def.cost;
      this.state.buildingStartDates[id] = nowMs();
      this.beyondAddAttention(1.0);
      this.addChronicle('Начата стройка: ' + def.name + ' — ' + def.phases + ' фаз впереди', '🔨');
      return true;
    }
    buildingRemaining(id, now = nowMs()) {
      const def = DATA.BUILDING_BY_ID[id];
      const started = this.state.buildingStartDates[id];
      if (!def || !started) return 0;
      const st = this.buildingProgressState(def, started, now);
      if (st.isComplete) return 0;
      // Оставшееся время по всем фазам после текущей.
      let remaining = st.phaseRemaining;
      for (let i = st.completedPhases + 1; i < def.phaseDurations.length; i++) remaining += def.phaseDurations[i];
      return remaining;
    }
    refreshBuildings(now = nowMs()) {
      const starts = this.state.buildingStartDates || {};
      const ids = Object.keys(starts);
      if (!ids.length) return;
      let finished = [];
      for (const id of ids) {
        const def = DATA.BUILDING_BY_ID[id];
        if (!def) { finished.push(id); continue; }
        if (this.buildingProgressState(def, starts[id], now).isComplete) finished.push(id);
      }
      if (!finished.length) return;
      for (const id of finished) {
        delete starts[id];
        const def = DATA.BUILDING_BY_ID[id];
        if (!def || this.isBuildingBuilt(id)) continue;
        this.state.completedBuildings.push(id);
        const effectText = (DATA.BUILDING_EFFECT_TEXT[def.effect] || ((v) => '+' + v))(def.bonus);
        this.addChronicle('Стройка завершена: ' + def.name + ' — ' + effectText + ', лимит секты до ' + def.peopleLimitAfter, '🔨');
      }
    }

    // ---------- События (виральные всплески) ----------
    influenceGain(seconds) {
      return Math.max(this.incomePerSecond * seconds, this.tapValue * seconds * 0.25);
    }
    eventRewardMultiplier(now = nowMs()) {
      return (1 + this.eventRewardUpgradeAdd) * this.mediaBoost * this.eventRewardRitualBoost
        * this.festivalEventMultiplier * this.cryptEventMultiplier
        * (1 + this.familiarBonus('events')) * this.reliquaryEventMultiplier
        * this.mediaSphereMultiplier * this.starsSphereMultiplier * this.buildingsEventMultiplier;
    }
    nextEventDelay(now = nowMs()) {
      const base = rand(150, 300);
      return Math.max(20, base * this.eventRateUpgradeMul * this.eventIntervalRitualMul);
    }
    makeEvent(now = nowMs()) {
      const event = this.makeBaseEvent(now);
      if (!this.state.beyondEventArmed) return event;
      this.state.beyondEventArmed = false;
      if (!Array.isArray(event.choices) || event.choices.length < 2) return event;
      const labels = [
        'Ответить тому, кто за пределами',
        'Подчиниться чужому взгляду',
        'Зажечь свечу для Того, кто за пределами',
        'Сделать вид, что не заметил глаза',
      ];
      event.choices[1] = Object.assign({}, event.choices[1], {
        label: labels[Math.floor(Math.random() * labels.length)],
      });
      event.body = event.body + ' По краю кадра кто-то смотрит.';
      this.addChronicle('Тот, кто за пределами, подменил вариант всплеска «' + event.title + '»', '👁');
      return event;
    }
    makeBaseEvent(now = nowMs()) {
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
      else if (id === 'abyssWhisper') this.state.usdt = Math.max(0, (this.state.usdt || 0) + Math.max(25, Math.ceil(this.incomePerSecond * 60)));
      else if (id === 'mapShadow') this.state.omenTapEnds = now + 10 * 60 * 1000;
      else if (id === 'abyssHunger') this.addFollowers(Math.max(4, Math.ceil(this.state.followers * 0.10), this.followersPerSecond * 120));
      this.addChronicle('Знамение бездны: «' + def.name + '» — ' + def.short, def.icon);
      this.rollShrineDrop(DATA.RELIQUARY_DROPS.omen, 'знамение бездны');
      return true;
    }

    // ---------- Жертвенник ----------
    get sacrificeInfluenceCost() {
      return Math.ceil(Math.max(DATA.SACRIFICE_RULES.minInfluenceCost,
        this.incomePerSecond * DATA.SACRIFICE_RULES.influenceCostSeconds));
    }
    sacrificePriceText(def) {
      switch (def.costKind) {
        case 'influence': return Fmt.n(this.sacrificeInfluenceCost) + ' влияния';
        case 'usdt': return Fmt.rate(this.sacrificeUsdtCost) + ' USDT';
        case 'followers': return Fmt.n(this.sacrificeFollowerCost) + ' учеников';
        default: return '';
      }
    }
    get sacrificeUsdtCost() {
      return Math.ceil(Math.max(DATA.SACRIFICE_RULES.minUsdtCost, this.incomePerSecond * DATA.SACRIFICE_RULES.usdtCostSeconds));
    }
    get sacrificeFollowerCost() {
      return Math.ceil(Math.max(DATA.SACRIFICE_RULES.minFollowerCost, this.state.followers * DATA.SACRIFICE_RULES.followerCostShare));
    }
    canAffordSacrifice(def) {
      switch (def.costKind) {
        case 'influence': return this.state.influence >= this.sacrificeInfluenceCost;
        case 'usdt': return (this.state.usdt || 0) >= this.sacrificeUsdtCost;
        case 'followers': return this.state.followers >= this.sacrificeFollowerCost;
        default: return false;
      }
    }
    secondsUntilNextSacrifice(now = nowMs()) { return this.secondsUntilNextDay(now); }
    sacrificePermanentBonus(id) {
      return (this.state.sacrificeBonuses && this.state.sacrificeBonuses[id]) || 0;
    }
    sacrificeBoostRemaining(id, now = nowMs()) {
      const end = (this.state.sacrificeBoosts && this.state.sacrificeBoosts[id]) || 0;
      return Math.max(0, (end - now) / 1000);
    }
    sacrificeBoostActive(id, now = nowMs()) { return this.sacrificeBoostRemaining(id, now) > 0; }
    get sacrificeTapMultiplier() {
      return this.sacrificeBoostActive('tapPower') ? DATA.SACRIFICE_RULES.multiplier : 1;
    }
    get sacrificeRaidMultiplier() { return this.sacrificeIncomeMultiplier; }
    get sacrificeIncomeMultiplier() {
      return (1 + this.sacrificePermanentBonus('incomePower'))
        * (this.sacrificeBoostActive('incomePower') ? DATA.SACRIFICE_RULES.multiplier : 1);
    }
    get sacrificeFollowerIncomeMultiplier() {
      return (1 + this.sacrificePermanentBonus('followerIncome'))
        * (this.sacrificeBoostActive('followerIncome') ? DATA.SACRIFICE_RULES.multiplier : 1);
    }
    get sacrificeCountryIncomeMultiplier() { return 1 + this.sacrificePermanentBonus('countryIncome'); }
    get sacrificeGiftPowerPercent() {
      let permanent = 0;
      for (const v of Object.values(this.state.sacrificeBonuses || {})) permanent += Number(v) || 0;
      let temporary = 0;
      for (const b of DATA.SACRIFICE_BOOSTS) {
        if (this.sacrificeBoostActive(b.id)) temporary += DATA.SACRIFICE_RULES.multiplier - 1;
      }
      return Math.round((permanent + temporary) * 100);
    }
    canOfferSacrifice(id) {
      this.refreshSacrifices();
      const def = DATA.SACRIFICE_BY_ID[id];
      return !!def && !this.state.sacrificeOfferedToday && this.canAffordSacrifice(def);
    }
    offerSacrifice(id, gift, now = nowMs()) {
      this.refreshSacrifices(now);
      const def = DATA.SACRIFICE_BY_ID[id];
      if (!def || this.state.sacrificeOfferedToday || !this.canAffordSacrifice(def)) return false;
      if (gift !== 'temporary' && gift !== 'permanent') return false;
      if (def.costKind === 'influence') this.state.influence -= this.sacrificeInfluenceCost;
      else if (def.costKind === 'usdt') this.state.usdt = Math.max(0, (this.state.usdt || 0) - this.sacrificeUsdtCost);
      else if (def.costKind === 'followers') this.state.followers = Math.max(0, this.state.followers - Math.min(this.state.followers, this.sacrificeFollowerCost));
      this.state.sacrificeOfferedToday = id;
      this.state.sacrificeGiftToday = gift;
      this.beyondAddAttention(0.8);
      this.bumpAchievementCounter('sacrifices');
      if (gift === 'temporary') {
        const boost = DATA.SACRIFICE_BOOST_BY_ID[def.boostId];
        this.state.sacrificeBoosts[def.boostId] = now + DATA.SACRIFICE_RULES.boostDuration * 1000;
        if (boost) this.addChronicle('Подношение «' + def.name + '»: дар «' + boost.name + '» — ' + boost.desc, boost.icon);
      } else {
        const perm = DATA.SACRIFICE_PERMANENT_BY_ID[def.permanentId];
        this.state.sacrificeBonuses[def.permanentId] = this.sacrificePermanentBonus(def.permanentId) + DATA.SACRIFICE_RULES.permanentBonus;
        if (perm) this.addChronicle('Подношение «' + def.name + '»: вечный дар «' + perm.name + '» — ' + perm.desc, perm.icon);
      }
      this.save();
      return true;
    }
    refreshSacrifices(now = nowMs()) {
      const day = this.dayNumber(this.state.startedAt, now);
      let changed = false;
      if (this.state.sacrificeDay !== day) {
        this.state.sacrificeDay = day;
        if (this.state.sacrificeOfferedToday || this.state.sacrificeGiftToday) {
          this.state.sacrificeOfferedToday = null;
          this.state.sacrificeGiftToday = null;
        }
        changed = true;
      }
      for (const [k, end] of Object.entries(this.state.sacrificeBoosts || {})) {
        if (!(end > now)) {
          delete this.state.sacrificeBoosts[k];
          changed = true;
        }
      }
      if (changed) this.save();
    }

    // ---------- Тот, кто за пределами ----------
    get beyondIncomeMultiplier() {
      return (this.state.beyondIncomeEnds || 0) > nowMs() ? (this.state.beyondIncomeFactor || 1) : 1;
    }
    beyondIncomeRemaining(now = nowMs()) {
      return Math.max(0, ((this.state.beyondIncomeEnds || 0) - now) / 1000);
    }
    get beyondDistortionActive() {
      return !!(this.state.beyondDistortionKind && (this.state.beyondDistortionEnds || 0) > nowMs());
    }
    beyondDistortionRemaining(now = nowMs()) {
      return Math.max(0, ((this.state.beyondDistortionEnds || 0) - now) / 1000);
    }
    beyondDistortedHeading(text, now = nowMs()) {
      if (!this.beyondDistortionActive || this.state.beyondDistortionKind !== 'scramble') return text;
      const chars = Array.from(String(text));
      if (chars.length < 3) return text;
      const bucket = Math.floor(now / 250);
      let seed = ((Math.imul(bucket | 0, 2654435761) >>> 0) + chars.length) >>> 0;
      const next = () => {
        seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
        return seed;
      };
      const result = chars.slice();
      const swaps = Math.max(2, Math.min(5, Math.floor(chars.length / 4)));
      for (let s = 0; s < swaps; s++) {
        const r = next();
        const i = r % chars.length;
        const j = (r >>> 13) % chars.length;
        if (i !== j && result[i] !== ' ' && result[j] !== ' ') {
          const tmp = result[i];
          result[i] = result[j];
          result[j] = tmp;
        }
      }
      return result.join('');
    }
    setBeyondFrequency(freq) {
      if (!['normal', 'rare', 'off'].includes(freq)) return false;
      if (this.state.beyondFrequency === freq) return true;
      this.state.beyondFrequency = freq;
      this.state.beyondNextCheckAt = nowMs() + (freq === 'off' ? 3600 * 1000 : this.beyondInterventionInterval());
      this.save();
      return true;
    }
    beyondAddAttention(amount) {
      if (!(amount > 0)) return;
      this._beyondLastActivityAt = nowMs();
      const next = Math.min(100, Math.max(0, (this.state.beyondAttention || 0) + amount));
      if (Math.abs(next - (this.state.beyondAttention || 0)) > 0.0001) this.state.beyondAttention = next;
    }
    expireBeyond(now = nowMs()) {
      if (this.state.beyondIncomeEnds && this.state.beyondIncomeEnds <= now) {
        this.state.beyondIncomeEnds = 0;
        this.state.beyondIncomeFactor = 1;
      }
      if (this.state.beyondDistortionEnds && this.state.beyondDistortionEnds <= now) {
        this.state.beyondDistortionEnds = 0;
        this.state.beyondDistortionKind = null;
      }
    }
    beyondInterventionInterval() {
      if (this.state.beyondFrequency === 'rare') return rand(200, 360) * 1000;
      if (this.state.beyondFrequency === 'off') return 3600 * 1000;
      return rand(60, 120) * 1000;
    }
    makeBeyondWhisper() {
      const s = this.state;
      const templates = [
        'Тот, кто за пределами, шепчет: «' + s.totalTaps + ' проповедей… Я слышал каждую».',
        'Тот, кто за пределами, считает: «' + s.ownedCountries.length + ' стран под твоим знаком. Мне видно все».',
        'Тот, кто за пределами, усмехается: «' + (s.totalRaidsDefeated || 0) + ' разгромленных сект. Ты не устал?».',
        'Тот, кто за пределами, помнит: «' + (s.rebirths || 0) + ' перерождений. Я помню твои прежние имена».',
        'Тот, кто за пределами, стучит изнутри: «Ты провёл здесь ' + Fmt.duration(s.playSeconds || 0) + '. Я жду дольше».',
        'Тот, кто за пределами, повторяет: «Не смотри в отражение, когда молишься».',
        'Тот, кто за пределами, шепчет: «Свеча, которую ты зажёг, горит не для меня».',
        'Тот, кто за пределами, считает твои тени: «Их стало на одну больше».',
      ];
      return templates[Math.floor(Math.random() * templates.length)];
    }
    makeBeyondVisitText() {
      return this.makeBeyondWhisper() + '\n\nТот, кто за пределами, остановил время и ждёт ответа. Принять знак или отвернуться?';
    }
    simulateBeyond(dt, now = nowMs()) {
      this.expireBeyond(now);
      const last = this._beyondLastActivityAt || now;
      if ((this.state.beyondAttention || 0) > 0 && now - last > 8000) {
        this.state.beyondAttention = Math.max(0, this.state.beyondAttention - 0.02 * dt);
      }
      if (this.state.beyondFrequency === 'off') {
        if ((this.state.beyondNextCheckAt || 0) < now) this.state.beyondNextCheckAt = now + 30000;
        return;
      }
      if (now < (this.state.beyondNextCheckAt || 0)) return;
      if (this.state.beyondVisit || this.state.pendingEvent) {
        this.state.beyondNextCheckAt = now + 15000;
        return;
      }
      if ((this.state.beyondAttention || 0) < 60) {
        this.state.beyondNextCheckAt = now + 20000;
        return;
      }
      this.triggerBeyondIntervention(now);
    }
    triggerBeyondIntervention(now = nowMs()) {
      const canVisit = (this.state.beyondAttention || 0) >= 70 && !this.state.beyondVisit;
      const roll = Math.random();
      let chosen = 'whisper';
      if (roll < 0.25) chosen = 'income';
      else if (roll < 0.50) chosen = 'whisper';
      else if (roll < 0.70) chosen = 'distortion';
      else if (roll < 0.85) chosen = 'event';
      else chosen = canVisit ? 'visit' : 'whisper';
      if (chosen === 'income') {
        const mag = rand(0.10, 0.25);
        const factor = 1 + mag;
        const duration = rand(120, 240);
        this.state.beyondIncomeFactor = factor;
        this.state.beyondIncomeEnds = now + duration * 1000;
        const pct = Math.round(mag * 100);
        const mins = Math.max(1, Math.round(duration / 60));
        this.addChronicle('Тот, кто за пределами, дышит рядом: доход +' + pct + '% на ' + mins + ' мин', '👁');
      } else if (chosen === 'distortion') {
        const kinds = ['flicker', 'eye', 'scramble'];
        const kind = kinds[Math.floor(Math.random() * kinds.length)];
        this.state.beyondDistortionKind = kind;
        this.state.beyondDistortionEnds = now + rand(3, 5) * 1000;
        this.state.beyondWhisperCount = (this.state.beyondWhisperCount || 0) + 1;
        const texts = {
          flicker: 'мир на миг задрожал и погас',
          eye: 'в частицах открылся лишний глаз',
          scramble: 'буквы в заголовках переставились сами',
        };
        this.addChronicle('Тот, кто за пределами, коснулся взглядом: ' + texts[kind], '👁');
      } else if (chosen === 'event') {
        this.state.beyondEventArmed = true;
        this.state.beyondWhisperCount = (this.state.beyondWhisperCount || 0) + 1;
        this.addChronicle('Тот, кто за пределами, усмехнулся: «Следующий всплеск будет немного не твоим»', '👁');
      } else if (chosen === 'visit') {
        this.state.beyondVisit = { id: 'visit-' + now, text: this.makeBeyondVisitText(), createdAt: now };
      } else {
        this.state.beyondWhisperCount = (this.state.beyondWhisperCount || 0) + 1;
        this.addChronicle(this.makeBeyondWhisper(), '👁');
      }
      this.state.beyondInterventionsCount = (this.state.beyondInterventionsCount || 0) + 1;
      this.state.beyondAttention = Math.max(0, (this.state.beyondAttention || 0) - rand(2, 5));
      this.state.beyondNextCheckAt = now + this.beyondInterventionInterval();
    }
    resolveBeyondVisit(accept) {
      const visit = this.state.beyondVisit;
      if (!visit) return false;
      this.state.beyondVisit = null;
      if (accept) {
        this.state.beyondAcceptedSigns = (this.state.beyondAcceptedSigns || 0) + 1;
        this.state.beyondAttention = Math.max(0, (this.state.beyondAttention || 0) - 8);
        this.addChronicle('Знак принят. Тот, кто за пределами, на мгновение отвёл взгляд', '👁');
      } else {
        this.state.beyondTurnedAway = (this.state.beyondTurnedAway || 0) + 1;
        this.state.beyondAttention = Math.max(0, (this.state.beyondAttention || 0) - 18);
        this.addChronicle('Ты отвернулся от знака. Тот, кто за пределами, запомнил это', '👁');
      }
      if (!Array.isArray(this.state.beyondVisitHistory)) this.state.beyondVisitHistory = [];
      this.state.beyondVisitHistory.unshift({ date: nowMs(), accepted: !!accept, text: visit.text });
      if (this.state.beyondVisitHistory.length > 6) this.state.beyondVisitHistory.length = 6;
      this.state.beyondNextCheckAt = nowMs() + this.beyondInterventionInterval();
      this.save();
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
      if (def.pay === 'usdt') return (this.state.usdt || 0) >= def.price;
      if (def.pay === 'influence') return this.state.influence >= def.price;
      return def.pay === 'essence' ? this.state.abyssEssence >= def.price : this.state.raidTrophies >= def.price;
    }
    buyMarketLot(id) {
      const def = DATA.MARKET_BY_ID[id];
      if (!def || !this.canBuyMarketLot(def)) return false;
      if (def.pay === 'usdt') this.state.usdt = Math.max(0, (this.state.usdt || 0) - def.price);
      else if (def.pay === 'influence') this.state.influence -= def.price;
      else if (def.pay === 'essence') this.state.abyssEssence -= def.price;
      else this.state.raidTrophies -= def.price;
      this.state.blackMarketPurchased.push(id);
      const now = nowMs();
      let rewardNote = '';
      if (id === 'bloodCandle') {
        const gain = Math.max(40, Math.ceil(this.incomePerSecond * 45));
        this.addInfluence(gain);
        rewardNote = ' — +' + Fmt.n(gain) + ' влияния';
      } else if (id === 'terrorSeal') {
        this.state.blackMarketIncomeEnds = now + 15 * 60 * 1000;
        rewardNote = ' — доход ×2 на 15 минут';
      } else if (id === 'trophyCrate') {
        const gain = Math.max(3, Math.ceil(this.state.followers * 0.10), this.followersPerSecond * 120);
        this.addFollowers(gain, true);
        this.rollShrineDrop(0.35, 'чёрный рынок');
        rewardNote = ' — +' + Fmt.n(gain) + ' учеников';
      } else if (id === 'darkExchange') {
        const gain = Math.max(25, Math.ceil(this.incomePerSecond * 90));
        this.state.usdt = (this.state.usdt || 0) + gain;
        rewardNote = ' — +' + Fmt.rate(gain) + ' USDT';
      }
      this.beyondAddAttention(0.4);
      this.bumpAchievementCounter('marketBuys');
      this.addChronicle('Чёрный рынок: куплено «' + def.name + '»' + rewardNote, def.icon);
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

    // ---------- Проклятия побеждённых сект ----------
    sectCurseBaseDuration(targetId) {
      const idx = Math.max(0, DATA.RAID_TARGETS.findIndex((t) => t.id === targetId));
      const rules = DATA.SECT_CURSE_RULES;
      const span = Math.floor((rules.baseDurationMax - rules.baseDurationMin) / 60) + 1;
      const minutes = rules.baseDurationMin / 60 + (idx % span);
      return minutes * 60 * 1000;
    }
    sectCurseKindFor(targetId) {
      return DATA.SECT_CURSE_FOR_TARGET[targetId] || null;
    }
    sectCursePenalty(curse) {
      const def = DATA.SECT_CURSE_BY_ID[curse && curse.kind];
      if (!def) return 0;
      const scale = 1 + DATA.SECT_CURSE_RULES.repeatPenaltyStep * Math.max(0, (curse.tier || 1) - 1);
      return Math.min(0.9, def.basePenalty * scale);
    }
    sectCursePenaltyPercent(curse) {
      return Math.round(this.sectCursePenalty(curse) * 100);
    }
    sectCurseEffectText(curse) {
      const def = DATA.SECT_CURSE_BY_ID[curse && curse.kind];
      if (!def) return '';
      const pct = this.sectCursePenaltyPercent(curse);
      switch (def.effect) {
        case 'followerIncome': return 'Доход учеников −' + pct + '%';
        case 'followerRate': return 'Приток учеников −' + pct + '%';
        case 'raidPower': return 'Сила рейдов −' + pct + '%';
        default: return def.desc;
      }
    }
    get sectCurseList() {
      const now = nowMs();
      return Object.values(this.state.sectCurses || {})
        .filter((c) => c && c.endsAt > now)
        .sort((a, b) => a.endsAt - b.endsAt);
    }
    sectCurse(targetId, now = nowMs()) {
      const c = (this.state.sectCurses || {})[targetId];
      return c && c.endsAt > now ? c : null;
    }
    sectCurseRemaining(targetId, now = nowMs()) {
      const c = this.sectCurse(targetId, now);
      return c ? Math.max(0, (c.endsAt - now) / 1000) : 0;
    }
    sectCursePenaltyByEffect(effect, now = nowMs()) {
      const list = this.sectCurseList.filter((c) => {
        const def = DATA.SECT_CURSE_BY_ID[c.kind];
        return def && def.effect === effect && c.endsAt > now;
      });
      return Math.min(0.9, list.reduce((sum, c) => sum + this.sectCursePenalty(c), 0));
    }
    get curseFollowerIncomeFactor() { return 1 - this.sectCursePenaltyByEffect('followerIncome'); }
    get curseFollowerRateFactor() { return 1 - this.sectCursePenaltyByEffect('followerRate'); }
    get curseRaidPowerFactor() { return 1 - this.sectCursePenaltyByEffect('raidPower'); }
    applySectCurse(def, tier, now = nowMs()) {
      if (!def || def.isMainRival) return null;
      const kindId = this.sectCurseKindFor(def.id);
      const kind = DATA.SECT_CURSE_BY_ID[kindId];
      if (!kind) return null;
      if (!this.state.sectCurses || typeof this.state.sectCurses !== 'object') this.state.sectCurses = {};
      const existing = this.state.sectCurses[def.id];
      const wasActive = !!(existing && existing.endsAt > now);
      const clampedTier = Math.max(1, Math.floor(tier || 1));
      const baseMs = this.sectCurseBaseDuration(def.id);
      const rules = DATA.SECT_CURSE_RULES;
      let endsAt;
      if (wasActive) {
        endsAt = Math.max(now, existing.endsAt) + baseMs * rules.repeatDurationStep;
      } else {
        endsAt = now + baseMs * (1 + rules.repeatDurationStep * Math.max(0, clampedTier - 1));
      }
      const curse = { kind: kindId, targetID: def.id, targetName: def.name, tier: clampedTier, endsAt };
      this.state.sectCurses[def.id] = curse;
      const effect = this.sectCurseEffectText(curse);
      const remaining = Fmt.duration(Math.max(0, (endsAt - now) / 1000));
      if (wasActive) {
        this.addChronicle('Проклятие «' + kind.name + '» усилилось после разгрома ' + def.name + ': ' + effect + ' на ' + remaining, '⚠');
      } else if (clampedTier > 1) {
        this.addChronicle('Проклятие «' + kind.name + '» снова пало на секту после разгрома ' + def.name + ': ' + effect + ' на ' + remaining + ' (усилено повтором)', '⚠');
      } else {
        this.addChronicle('Проклятие «' + kind.name + '» пало на секту после разгрома ' + def.name + ': ' + effect + ' на ' + remaining, '⚠');
      }
      return 'Проклятие «' + kind.name + '»: ' + effect + ' на ' + remaining;
    }
    canRemoveSectCurse(targetId, payWithTrophies) {
      if (!this.sectCurse(targetId)) return false;
      return payWithTrophies
        ? this.state.raidTrophies >= DATA.SECT_CURSE_RULES.removeTrophies
        : this.state.abyssEssence >= DATA.SECT_CURSE_RULES.removeEssence;
    }
    removeSectCurse(targetId, payWithTrophies) {
      const curse = this.sectCurse(targetId);
      if (!curse) return false;
      let paymentText;
      if (payWithTrophies) {
        if (this.state.raidTrophies < DATA.SECT_CURSE_RULES.removeTrophies) return false;
        this.state.raidTrophies -= DATA.SECT_CURSE_RULES.removeTrophies;
        paymentText = '1 трофей';
      } else {
        if (this.state.abyssEssence < DATA.SECT_CURSE_RULES.removeEssence) return false;
        this.state.abyssEssence -= DATA.SECT_CURSE_RULES.removeEssence;
        paymentText = '1 эссенцию бездны';
      }
      delete this.state.sectCurses[targetId];
      const kind = DATA.SECT_CURSE_BY_ID[curse.kind];
      this.addChronicle('Проклятие «' + (kind ? kind.name : curse.kind) + '» снято с секты за ' + paymentText, '✨');
      return true;
    }
    refreshSectCurses(now = nowMs()) {
      if (!this.state.sectCurses || typeof this.state.sectCurses !== 'object') return;
      for (const [targetId, curse] of Object.entries(this.state.sectCurses)) {
        if (!curse || curse.endsAt <= now) {
          delete this.state.sectCurses[targetId];
          const kind = curse ? DATA.SECT_CURSE_BY_ID[curse.kind] : null;
          this.addChronicle('Проклятие «' + (kind ? kind.name : 'секты') + '» рассеялось', '✨');
        }
      }
    }

    // ---------- Рейды (переработанные: характеры, операции, ослабление, досье) ----------
    raidTargetDef(id) { return DATA.RAID_TARGET_BY_ID[id]; }
    raidState(id) {
      if (!this.state.raidTargets[id]) {
        const def = this.raidTargetDef(id);
        this.state.raidTargets[id] = this.initialRaidState(def || DATA.RAID_TARGETS[0]);
      }
      const st = this.state.raidTargets[id];
      if (!st.opSuccesses) st.opSuccesses = {};
      return st;
    }
    raidTargetMaxPower(targetId) {
      const def = this.raidTargetDef(targetId);
      if (!def) return 1;
      const st = this.raidState(targetId);
      if (def.isMainRival) return Math.max(st.power, 1);
      return this.raidBasePower(def) * Math.pow(3, st.defeated);
    }
    parseRaidUnlock(raw) {
      const parts = String(raw || 'always').split(':');
      if (parts[0] === 'after') return { type: 'afterSuccess', op: parts[1], count: Number(parts[2] || 1) };
      if (parts[0] === 'stage') return { type: 'stage', value: Number(parts[1] || 0) };
      if (parts[0] === 'archives') return { type: 'archivesDestroyed', count: Number(parts[1] || 0) };
      if (parts[0] === 'faith') return { type: 'faithBelow', value: Number(parts[1] || 1) };
      if (parts[0] === 'followers') return { type: 'followersBelow', value: Number(parts[1] || 1) };
      if (parts[0] === 'power') return { type: 'powerBelow', value: Number(parts[1] || 1) };
      return { type: 'always' };
    }
    raidUnlockRequirementText(unlock) {
      switch (unlock.type) {
        case 'afterSuccess': {
          const base = DATA.RAID_OP_BY_ID[unlock.op];
          return 'Нужно успешно провести «' + (base ? base.name : unlock.op) + '» ×' + unlock.count;
        }
        case 'stage': return 'Нужно ослабить секту до этапа «' + this.raidStageForWeakening([0, 0.2, 0.45, 0.70][Math.max(0, Math.min(3, unlock.value))]).title + '»';
        case 'archivesDestroyed': return 'Нужно уничтожить архивов: ' + unlock.count;
        case 'faithBelow': return 'Нужно опустить веру паствы до ' + Math.round(unlock.value * 100) + '%';
        case 'followersBelow': return 'Нужно сократить паству до ' + Math.round(unlock.value * 100) + '%';
        case 'powerBelow': return 'Нужно ослабить силу секты до ' + Math.round(unlock.value * 100) + '%';
        default: return '';
      }
    }
    raidStageForWeakening(w) {
      const stages = [
        { stage: 0, title: 'Секта цела', short: 'Цела' },
        { stage: 1, title: 'Трещины в вере', short: 'Трещины' },
        { stage: 2, title: 'Надломлена', short: 'Надломлена' },
        { stage: 3, title: 'На грани краха', short: 'На грани' },
      ];
      if (w >= 0.70) return stages[3];
      if (w >= 0.45) return stages[2];
      if (w >= 0.20) return stages[1];
      return stages[0];
    }
    raidOperationDefs(targetId) {
      const raw = DATA.RAID_TARGET_OPS[targetId];
      const build = (opId, unlock, overrides) => {
        const base = DATA.RAID_OP_BY_ID[opId];
        if (!base) return null;
        const o = overrides || {};
        const powerDamage = o.power !== undefined ? o.power : base.powerDamage;
        const followersDamage = o.followers !== undefined ? o.followers : base.followersDamage;
        const archiveDamage = o.archives !== undefined ? o.archives : base.archiveDamage;
        const moraleDamage = o.morale !== undefined ? o.morale : base.moraleDamage;
        const reputationDamage = o.reputation !== undefined ? o.reputation : base.reputationDamage;
        const lootFactor = o.loot !== undefined ? o.loot : base.lootFactor;
        const trophyReward = o.trophy !== undefined ? o.trophy : base.defaultTrophy;
        const essenceReward = o.essence !== undefined ? o.essence : base.defaultEssence;
        const effectParts = [];
        if (powerDamage > 0) effectParts.push('сила −' + Math.round(powerDamage * 100) + '%');
        if (followersDamage > 0) effectParts.push('паства −' + Math.round(followersDamage * 100) + '%');
        if (archiveDamage > 0) effectParts.push('архив −' + archiveDamage);
        if (moraleDamage > 0) effectParts.push('вера −' + moraleDamage);
        if (reputationDamage > 0) effectParts.push('репутация −' + reputationDamage);
        if (lootFactor > 0) effectParts.push('добыча влиянием');
        if (trophyReward > 0) effectParts.push('+' + trophyReward + ' трофей');
        if (essenceReward > 0) effectParts.push('+' + essenceReward + ' эссенция');
        return {
          op: opId, id: opId, name: base.name, desc: base.desc, icon: base.icon,
          unlock,
          requiresMedia: base.requiresMedia, requiresStar: base.requiresStar,
          costFactor: o.costFactor !== undefined ? o.costFactor : base.costFactor,
          difficulty: o.difficulty !== undefined ? o.difficulty : base.difficulty,
          cooldown: o.cooldown !== undefined ? o.cooldown : base.cooldown,
          powerDamage, followersDamage, archiveDamage, moraleDamage, reputationDamage, lootFactor,
          trophyReward, essenceReward,
          effectSummary: effectParts.join(' · '),
        };
      };
      if (raw) {
        return raw.map((r) => build(r[0], this.parseRaidUnlock(r[1]), r[2])).filter(Boolean);
      }
      return DATA.RAID_OPS.map((o) => build(o.id, { type: 'always' }, null));
    }
    raidOperationDef(opId, targetId) {
      return this.raidOperationDefs(targetId).find((o) => o.op === opId) || null;
    }
    raidOperationCost(op, targetId) {
      const maxP = this.raidTargetMaxPower(targetId);
      return Math.ceil(maxP * op.costFactor * (1 - this.costDiscount));
    }
    raidOperationAffinity(targetId, opId) {
      const def = this.raidTargetDef(targetId);
      if (!def || def.isMainRival) return null;
      if ((def.favoriteOps || []).includes(opId)) return { type: 'favorite', chanceDelta: -0.08, multiplier: 0.90 };
      if ((def.weakOps || []).includes(opId)) return { type: 'weak', chanceDelta: 0.08, multiplier: 1.25 };
      return null;
    }
    raidSuccessChance(op, targetId) {
      const st = this.raidState(targetId);
      const defense = Math.max(st.power, 1) * op.difficulty;
      const p = this.raidPower / (this.raidPower + defense);
      const aff = this.raidOperationAffinity(targetId, op.op || op.id);
      const delta = aff ? aff.chanceDelta : 0;
      return clamp(p + delta, 0.05, 0.95);
    }
    raidCooldownKey(targetId, opId) { return targetId + '|' + opId; }
    raidCooldownRemaining(op, targetId, now = nowMs()) {
      const opId = op && op.op ? op.op : (op && op.id ? op.id : op);
      const key = this.raidCooldownKey(targetId, opId);
      return Math.max(0, ((this.state.raidCooldowns[key] || 0) - now) / 1000);
    }
    raidRequirementText(op) {
      if (op.requiresMedia > 0 && this.mediaReach < op.requiresMedia) return 'Нужен медиа-охват ' + Fmt.n(op.requiresMedia);
      if (op.requiresStar > 0 && this.starsTotalLevels < op.requiresStar) return 'Нужна хотя бы одна звезда';
      return null;
    }
    raidWeakening(targetId) {
      const def = this.raidTargetDef(targetId);
      if (!def) return 0;
      const st = this.raidState(targetId);
      const maxP = Math.max(this.raidTargetMaxPower(targetId), 1);
      const maxF = Math.max(maxP * 4, 1);
      const maxA = Math.max(def.baseArchives + st.defeated, 1);
      const powerLoss = 1 - Math.min(1, Math.max(0, st.power / maxP));
      const followerLoss = 1 - Math.min(1, Math.max(0, st.followers / maxF));
      const archiveLoss = 1 - Math.min(1, Math.max(0, st.archives / maxA));
      const moraleLoss = 1 - Math.min(1, Math.max(0, st.morale / 100));
      return clamp(0.55 * powerLoss + 0.20 * followerLoss + 0.15 * archiveLoss + 0.10 * moraleLoss, 0, 1);
    }
    raidStage(targetId) { return this.raidStageForWeakening(this.raidWeakening(targetId)); }
    raidOperationUnlocked(op, targetId) {
      const def = this.raidTargetDef(targetId);
      if (!def) return false;
      const st = this.raidState(targetId);
      const maxP = this.raidTargetMaxPower(targetId);
      const u = op.unlock || { type: 'always' };
      switch (u.type) {
        case 'afterSuccess': return (st.opSuccesses[u.op] || 0) >= u.count;
        case 'stage': return this.raidStage(targetId).stage >= Math.max(0, Math.min(3, u.value));
        case 'archivesDestroyed': {
          const maxA = Math.max(def.baseArchives + st.defeated, 1);
          return (maxA - Math.min(st.archives, maxA)) >= u.count;
        }
        case 'faithBelow': return st.morale <= u.value * 100;
        case 'followersBelow': return st.followers <= Math.max(maxP * 4, 1) * u.value;
        case 'powerBelow': return st.power <= Math.max(maxP, 1) * u.value;
        default: return true;
      }
    }
    isRaidOperationUnlocked(op, targetId) { return this.raidOperationUnlocked(op, targetId); }
    raidOperationLockReason(op, targetId) {
      if (!this.raidOperationUnlocked(op, targetId)) return this.raidUnlockRequirementText(op.unlock);
      return this.raidRequirementText(op);
    }
    canPerformRaid(opOrId, targetId, now = nowMs()) {
      const op = typeof opOrId === 'string' ? this.raidOperationDef(opOrId, targetId) : opOrId;
      const def = this.raidTargetDef(targetId);
      if (!op || !def) return false;
      if (!this.raidOperationUnlocked(op, targetId)) return false;
      if (this.raidRequirementText(op)) return false;
      if (this.raidCooldownRemaining(op, targetId, now) > 0) return false;
      const st = this.raidState(targetId);
      if (!(st.power > 0 || def.isMainRival)) return false;
      const maxP = this.raidTargetMaxPower(targetId);
      return this.state.influence >= this.raidOperationCost(op, targetId) && maxP > 0;
    }
    performRaid(opId, targetId) {
      const def = this.raidTargetDef(targetId);
      const op = this.raidOperationDef(opId, targetId);
      if (!def || !op) return null;
      const now = nowMs();
      if (!this.canPerformRaid(op, targetId, now)) return null;
      const isMainRival = !!def.isMainRival;
      const st = this.raidState(targetId);
      const maxP = this.raidTargetMaxPower(targetId);
      const maxF = Math.max(maxP * 4, 1);
      const maxA = Math.max(def.baseArchives + st.defeated, 1);
      const cost = this.raidOperationCost(op, targetId);
      const stageBefore = this.raidStage(targetId);
      const weakeningBefore = this.raidWeakening(targetId);
      const unlockedBefore = this.raidOperationDefs(targetId).filter((o) => this.raidOperationUnlocked(o, targetId)).map((o) => o.op);
      this.state.influence -= cost;
      const cooldownKey = this.raidCooldownKey(targetId, opId);
      this.state.raidCooldowns[cooldownKey] = now + op.cooldown * 1000;
      const success = Math.random() <= this.raidSuccessChance(op, targetId);
      let loot = 0;
      let gainedFollowers = 0;
      let trophiesGained = 0;
      let essenceGain = 0;
      let counterText = null;
      let counterEffect = null;
      const consequences = [];
      const operationReward = (fixed, incomeSeconds, factor) => {
        const seconds = Math.min(20, Math.max(0, incomeSeconds * factor));
        return Math.ceil(Math.max(0, fixed * factor) + Math.max(0, this.incomePerSecond) * seconds);
      };
      if (success) {
        const weakness = this.dossierWeaknessBonus(targetId, opId);
        const aff = this.raidOperationAffinity(targetId, opId);
        const mult = weakness * (aff ? aff.multiplier : 1);
        if (op.powerDamage > 0) {
          st.power -= maxP * op.powerDamage * mult;
          consequences.push('Сила −' + Fmt.rate(op.powerDamage * mult * 100) + '%');
        }
        if (op.followersDamage > 0) {
          const amount = maxF * op.followersDamage * mult;
          if (opId === 'indoctrinate') {
            const convert = Math.min(st.followers, amount);
            st.followers -= convert;
            gainedFollowers += convert;
            consequences.push('Паства −' + Fmt.rate(op.followersDamage * mult * 100) + '%, к тебе ушло ' + Fmt.n(convert) + ' учеников');
          } else {
            st.followers -= amount;
            consequences.push('Паства −' + Fmt.rate(op.followersDamage * mult * 100) + '%');
          }
        }
        if (op.archiveDamage > 0) {
          const before = st.archives;
          st.archives = Math.max(0, st.archives - op.archiveDamage);
          if (before > st.archives) consequences.push('Архивы −' + (before - st.archives));
        }
        if (op.moraleDamage > 0) {
          st.morale -= op.moraleDamage * mult;
          consequences.push('Вера паствы −' + Fmt.rate(op.moraleDamage * mult));
        }
        if (op.reputationDamage > 0) {
          let repBoost = 1;
          if (opId === 'blackPR') repBoost = this.mediaBoost;
          else if (opId === 'exposure') repBoost = 1 + this.starsRawBonus * 0.05;
          st.reputation -= op.reputationDamage * repBoost * mult;
          consequences.push('Репутация −' + Fmt.rate(op.reputationDamage * repBoost * mult));
        }
        if (op.lootFactor > 0) {
          loot = operationReward(maxP * op.lootFactor, Math.min(1.5, Math.max(0.4, op.lootFactor * 60)), mult);
        }
        if (op.trophyReward > 0) { trophiesGained += op.trophyReward; consequences.push('Трофей +' + op.trophyReward); }
        if (op.essenceReward > 0) { essenceGain += op.essenceReward; consequences.push('Эссенция +' + op.essenceReward); }
        st.opSuccesses[opId] = (st.opSuccesses[opId] || 0) + 1;
      } else {
        const cm = DATA.RAID_COUNTERMEASURES[targetId] || { text: 'Секта перегруппировывается', power: 0.01 };
        counterText = cm.text;
        const parts = [];
        if (cm.power) parts.push('сила +' + Fmt.rate(cm.power * 100) + '%');
        if (cm.followers) parts.push('паства +' + Fmt.rate(cm.followers * 100) + '%');
        if (cm.archives) parts.push('архивы +' + cm.archives);
        if (cm.morale) parts.push('вера +' + Fmt.rate(cm.morale));
        if (cm.reputation) parts.push('репутация +' + Fmt.rate(cm.reputation));
        counterEffect = parts.join(' · ');
        st.power = Math.min(maxP, st.power + maxP * (cm.power || 0));
        st.followers = Math.min(maxF, st.followers + maxF * (cm.followers || 0));
        st.archives = Math.min(maxA, st.archives + (cm.archives || 0));
        st.morale = Math.min(100, st.morale + (cm.morale || 0));
        st.reputation = Math.min(100, st.reputation + (cm.reputation || 0));
      }
      st.power = Math.max(0, st.power);
      st.followers = Math.max(0, st.followers);
      st.morale = Math.max(0, Math.min(100, st.morale));
      st.reputation = Math.max(0, Math.min(100, st.reputation));
      st.archives = Math.max(0, Math.min(maxA, st.archives));
      const postWeakening = this.raidWeakening(targetId);
      let defeated = false;
      let rewardNote = '';
      let curseNote = null;
      if (st.power <= maxP * 0.01 || postWeakening >= 0.80) {
        defeated = true;
        loot += Math.ceil(Math.max(0, maxP * 0.2) + Math.max(0, this.incomePerSecond) * 4);
        st.defeated += 1;
        const newMax = isMainRival ? maxP * 3 : this.raidBasePower(def) * Math.pow(3, st.defeated);
        st.power = newMax;
        st.followers = newMax * 4;
        st.archives = def.baseArchives + st.defeated;
        st.morale = 100;
        st.reputation = 100;
        st.opSuccesses = {};
        trophiesGained += 1;
        this.state.totalRaidsDefeated += 1;
        if (isMainRival) {
          this.state.rivalInfluence = Math.max(this.state.rivalInfluence || 0, newMax);
          essenceGain += Math.min(6, 2 + st.defeated);
        } else {
          const idx = DATA.RAID_TARGETS.findIndex((t) => t.id === def.id);
          essenceGain += Math.min(6, Math.max(1, idx + 1));
          curseNote = this.applySectCurse(def, st.defeated, now);
          if (def.uniqueReward && !(this.state.claimedRaidRewards || []).includes(def.id)) {
            if (!Array.isArray(this.state.claimedRaidRewards)) this.state.claimedRaidRewards = [];
            this.state.claimedRaidRewards.push(def.id);
            if (def.uniqueReward.kind === 'trophies') trophiesGained += def.uniqueReward.value;
            else if (def.uniqueReward.kind === 'essence') essenceGain += def.uniqueReward.value;
            rewardNote = 'Уникальная награда: «' + def.uniqueReward.name + '» — ' + def.uniqueReward.desc;
            this.addChronicle('Уникальная награда за разгром ' + def.name + ': «' + def.uniqueReward.name + '» — ' + def.uniqueReward.desc, '🏆');
          }
        }
        this.addChronicle(def.name + ' разгромлена! Новая волна сильнее втрое, трофей +1, эссенция бездны +' + essenceGain, '🏆');
      }
      if (loot > 0) this.addInfluence(loot);
      if (gainedFollowers > 0) this.addFollowers(gainedFollowers);
      if (trophiesGained > 0) this.state.raidTrophies += trophiesGained;
      if (essenceGain > 0) this.state.abyssEssence += essenceGain;
      if (success) this.state.totalRaidsWon += 1;
      else this.state.totalRaidsLost += 1;
      this.beyondAddAttention(success ? (defeated ? 2.4 : 0.6) : 0.15);
      const stageAfter = this.raidStage(targetId);
      const weakeningAfter = this.raidWeakening(targetId);
      const unlockedOperations = this.raidOperationDefs(targetId)
        .filter((o) => this.raidOperationUnlocked(o, targetId) && !unlockedBefore.includes(o.op))
        .map((o) => o.name);
      const outcomeText = (success ? 'Успех: ' : 'Провал: ') + op.name + ' против «' + def.name + '». '
        + (success ? consequences.join(' · ') : (counterText + (counterEffect ? ' (' + counterEffect + ')' : '')))
        + (loot > 0 ? ' · добыча +' + Fmt.n(loot) + ' влияния' : '')
        + (rewardNote ? ' · ' + rewardNote : '');
      this.addChronicle((success ? 'Успех' : 'Провал') + ': «' + op.name + '» против «' + def.name + '»'
        + (consequences.length && success ? ' — ' + consequences.join(', ') : '')
        + (loot > 0 ? ', добыча +' + Fmt.n(loot) : ''), op.icon);
      return {
        success, operationName: op.name, targetName: def.name, text: outcomeText,
        loot, influenceGain: loot, followersGain: gainedFollowers, trophy: trophiesGained > 0,
        defeated, isMainRival, opID: opId, opId, targetID: targetId, targetId,
        essenceGain, trophyGain: trophiesGained,
        weakeningBefore, weakeningAfter, stageBefore: stageBefore.stage, stageAfter: stageAfter.stage,
        countermeasureText: counterText, countermeasureEffect: counterEffect,
        consequences, unlockedOperations, curseNote,
      };
    }

    // ---------- Досье ----------
    dossierDef(targetId) { return DATA.DOSSIER_BY_TARGET[targetId] || null; }
    dossierAgentsSent(targetId) { return Math.min(3, Math.max(0, this.state.dossierAgents[targetId] || 0)); }
    dossierAgentCost(targetId) {
      const def = this.raidTargetDef(targetId);
      if (!def) return Infinity;
      const base = def.isMainRival ? this.raidTargetMaxPower(targetId) : this.raidBasePower(def);
      return Math.ceil(base * 0.15 * Math.pow(2, this.dossierAgentsSent(targetId)));
    }
    canSendDossierAgent(targetId) {
      return this.dossierAgentsSent(targetId) < 3 && this.state.influence >= this.dossierAgentCost(targetId);
    }
    sendDossierAgent(targetId) {
      if (!this.raidTargetDef(targetId) || !this.canSendDossierAgent(targetId)) return false;
      this.state.influence -= this.dossierAgentCost(targetId);
      const next = this.dossierAgentsSent(targetId) + 1;
      this.state.dossierAgents[targetId] = next;
      const dd = this.dossierDef(targetId);
      if (dd && next - 1 < dd.weaknesses.length) {
        const w = dd.weaknesses[next - 1];
        this.addChronicle('Досье: осведомитель раскрыл слабость — ' + w.title + ': ' + w.effect, '👁');
      }
      return true;
    }
    dossierRevealedWeaknesses(targetId) {
      const dd = this.dossierDef(targetId);
      if (!dd) return [];
      return dd.weaknesses.slice(0, this.dossierAgentsSent(targetId));
    }
    dossierWeaknessBonus(targetId, opId) {
      return this.dossierRevealedWeaknesses(targetId).some((w) => w.op === opId) ? 1.5 : 1.0;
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
      this.beyondAddAttention(1.5);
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
      return Math.ceil(120 * Math.pow(2, this.state.inquisitionInvestigators));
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
        const bonus = Math.max(8, Math.ceil(this.incomePerSecond * 45));
        this.state.usdt = (this.state.usdt || 0) + bonus;
        return { kind: 'usdt', text: '+' + Fmt.rate(bonus) + ' USDT' };
      }
      const gain = Math.max(4, Math.ceil(this.state.followers * 0.06), this.followersPerSecond * 90);
      this.addFollowers(gain, true);
      return { kind: 'followers', text: '+' + Fmt.n(gain) + ' учеников' };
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
            cost: Math.ceil(Math.max(this.countryPriceBase(country) * 133, 50)),
          });
          this.addChronicle('Ересь в стране ' + country.name + ': «' + tpl.title + '». Дело ждёт инквизиторов', tpl.icon);
        }
        this.state.nextHeresyAt = now + Math.floor(rand(240, 480)) * 1000;
      }
      if (oldLen === 0 && this.state.heresyCases.length === 0) return;
    }

    // ---------- Великие соборы мира ----------
    cathedralDef(countryID) { return DATA.CATHEDRAL_BY_ID[countryID] || null; }
    cathedralStage(countryID) {
      const def = DATA.CATHEDRAL_BY_ID[countryID];
      if (!def) return 0;
      return Math.min(def.stages, Math.max(0, this.state.cathedralStages[countryID] || 0));
    }
    isCathedralBuilt(countryID) {
      const def = DATA.CATHEDRAL_BY_ID[countryID];
      return !!def && this.cathedralStage(countryID) >= def.stages;
    }
    cathedralUnlocked(countryID) { return this.isCountryCaptured(countryID); }
    cathedralBaseCost(countryID) {
      const def = DATA.COUNTRY_BY_ID[countryID];
      const income = def ? this.countryPriceBase(def) : 0;
      return Math.max(200, income * DATA.CATHEDRAL_BASE_SECONDS);
    }
    cathedralCost(def) {
      const stage = this.cathedralStage(def.countryID);
      return Math.ceil(this.cathedralBaseCost(def.countryID) * Math.pow(3, stage));
    }
    canBuildCathedral(def) {
      return this.cathedralUnlocked(def.countryID)
        && !this.isCathedralBuilt(def.countryID)
        && this.state.influence >= this.cathedralCost(def);
    }
    buildCathedral(countryID) {
      const def = DATA.CATHEDRAL_BY_ID[countryID];
      if (!def || !this.canBuildCathedral(def)) return false;
      this.state.influence -= this.cathedralCost(def);
      this.state.cathedralStages[countryID] = this.cathedralStage(countryID) + 1;
      this.beyondAddAttention(1.2);
      if (this.isCathedralBuilt(countryID)) {
        this.addChronicle('Возведён великий собор: ' + def.name, '⛪');
      } else {
        this.addChronicle('Стройка собора «' + def.name + '»: стадия ' + this.cathedralStage(countryID) + ' из ' + def.stages, '⛪');
      }
      return true;
    }
    get cathedralBuiltCount() {
      return DATA.CATHEDRALS.filter((d) => this.isCathedralBuilt(d.countryID)).length;
    }
    cathedralBonus(effect) {
      let sum = 0;
      for (const def of DATA.CATHEDRALS) {
        if (def.effect === effect) sum += def.bonusPerStage * this.cathedralStage(def.countryID);
      }
      return sum;
    }
    get cathedralIncomeMultiplier() { return 1 + this.cathedralBonus('income'); }
    get cathedralRaidMultiplier() { return 1 + this.cathedralBonus('raidPower'); }
    get cathedralSphereEfficiencyAdd() { return this.cathedralBonus('sphereEfficiency'); }

    // ---------- Паломничество к соборам ----------
    builtCathedralCountries() {
      return DATA.CATHEDRALS.map((c) => c.countryID).filter((id) => this.isCathedralBuilt(id));
    }
    get pilgrimageUnlocked() { return this.builtCathedralCountries().length >= 2; }
    makePilgrimRoute(a, b) {
      const indexA = DATA.CATHEDRALS.findIndex((c) => c.countryID === a);
      const indexB = DATA.CATHEDRALS.findIndex((c) => c.countryID === b);
      const tier = Math.max(0, indexA, indexB);
      const duration = Math.min(
        DATA.PILGRIMAGE.maxDuration,
        DATA.PILGRIMAGE.baseDuration + tier * DATA.PILGRIMAGE.durationStep
      );
      const tierCountryID = DATA.CATHEDRALS[Math.min(tier, DATA.CATHEDRALS.length - 1)].countryID;
      const tierCost = (DATA.COUNTRY_BY_ID[tierCountryID] && DATA.COUNTRY_BY_ID[tierCountryID].stageInfluence) || 0;
      const fixedReward = Math.ceil(Math.max(0.05, tierCost * 0.00055) * DATA.PILGRIMAGE.rewardFixedSeconds);
      const incomeSeconds = Math.min(DATA.PILGRIMAGE.rewardMaxIncomeSeconds, duration / 24);
      const reward = Math.ceil(Math.max(0, fixedReward) + Math.max(0, this.incomePerSecond) * Math.max(0, incomeSeconds));
      const cost = Math.max(DATA.PILGRIMAGE.minCost, Math.ceil(this.incomePerSecond * duration / DATA.PILGRIMAGE.costSecondsDivisor));
      return {
        id: a + '|' + b,
        fromCountryID: a,
        toCountryID: b,
        duration,
        cost,
        influenceReward: reward,
        usdtReward: Math.max(10, Math.ceil(Math.max(0.05, tierCost * 0.00055) * duration * DATA.PILGRIMAGE.usdtRewardSeconds)),
      };
    }
    pilgrimageRoutes() {
      const built = this.builtCathedralCountries();
      if (built.length < 2) return [];
      const routes = [];
      for (let i = 0; i < built.length - 1; i++) {
        routes.push(this.makePilgrimRoute(built[i], built[i + 1]));
      }
      return routes;
    }
    get activePilgrimageCount() { return Object.keys(this.state.pilgrimages || {}).length; }
    pilgrimageProgress(routeID) { return (this.state.pilgrimages || {})[routeID] || null; }
    pilgrimageRemaining(routeID, now = nowMs()) {
      const progress = this.pilgrimageProgress(routeID);
      if (!progress) return 0;
      return Math.max(0, (progress.endsAt - now) / 1000);
    }
    canStartPilgrimage(route) {
      if (!route) return false;
      return !this.pilgrimageProgress(route.id)
        && this.activePilgrimageCount < DATA.PILGRIMAGE.maxActive
        && this.state.influence >= route.cost;
    }
    startPilgrimage(route) {
      if (!this.canStartPilgrimage(route)) return false;
      this.state.influence -= route.cost;
      const now = nowMs();
      if (!this.state.pilgrimages) this.state.pilgrimages = {};
      this.state.pilgrimages[route.id] = {
        startedAt: now,
        endsAt: now + route.duration * 1000,
        rewardInfluence: route.influenceReward,
        usdtReward: route.usdtReward,
      };
      return true;
    }
    refreshPilgrimages(now = nowMs()) {
      const list = this.state.pilgrimages || {};
      const finished = Object.keys(list).filter((id) => list[id] && list[id].endsAt <= now);
      if (!finished.length) return;
      for (const id of finished) {
        const progress = list[id];
        delete list[id];
        const reward = progress.rewardInfluence || 0;
        const usdtReward = progress.usdtReward || 0;
        this.addInfluence(reward);
        this.state.usdt = (this.state.usdt || 0) + usdtReward;
        const parts = id.split('|');
        const fromDef = DATA.CATHEDRAL_BY_ID[parts[0]];
        const toDef = DATA.CATHEDRAL_BY_ID[parts[1]];
        const fromName = fromDef ? fromDef.name : 'собор';
        const toName = toDef ? toDef.name : 'собор';
        this.addChronicle('Паломники прошли путь «' + fromName + '» → «' + toName + '»: +' + Fmt.n(reward) + ' влияния, +' + Fmt.rate(usdtReward) + ' USDT', '🚶');
      }
    }

    // ---------- Ордена служителей ----------
    orderDef(id) { return DATA.ORDER_BY_ID[id] || null; }
    orderLevel(id) {
      const def = DATA.ORDER_BY_ID[id];
      if (!def) return 0;
      return Math.min(def.maxLevel, Math.max(0, this.state.orderLevels[id] || 0));
    }
    orderMembers(id) {
      const def = DATA.ORDER_BY_ID[id];
      return def ? def.membersPerLevel * this.orderLevel(id) : 0;
    }
    get totalOrderMembers() {
      let sum = 0;
      for (const def of DATA.ORDERS) sum += this.orderMembers(def.id);
      return sum;
    }
    orderCost(def) { return progressionCost(def.baseCost, def.growth, this.orderLevel(def.id)); }
    isOrderMaxed(def) { return this.orderLevel(def.id) >= def.maxLevel; }
    canBuyOrder(def) { return !this.isOrderMaxed(def) && this.state.influence >= this.orderCost(def); }
    buyOrder(id) {
      const def = DATA.ORDER_BY_ID[id];
      if (!def || !this.canBuyOrder(def)) return false;
      this.state.influence -= this.orderCost(def);
      this.state.orderLevels[id] = this.orderLevel(id) + 1;
      this.beyondAddAttention(0.5);
      return true;
    }
    get orderRaidMultiplier() {
      const def = DATA.ORDER_BY_ID.inquisitors;
      return 1 + (def ? def.bonusPerLevel : 0) * this.orderLevel('inquisitors');
    }
    get orderFollowerMultiplier() {
      const def = DATA.ORDER_BY_ID.missionaries;
      return 1 + (def ? def.bonusPerLevel : 0) * this.orderLevel('missionaries');
    }
    get orderTapMultiplier() {
      const def = DATA.ORDER_BY_ID.preachers;
      return 1 + (def ? def.bonusPerLevel : 0) * this.orderLevel('preachers');
    }

    // ---------- Легаты: наместники в странах ----------
    legateReferenceIncome() {
      const owned = this.state.ownedCountries
        .map((id) => DATA.COUNTRY_BY_ID[id])
        .filter(Boolean);
      if (!owned.length) {
        const first = DATA.COUNTRIES[0];
        return Math.max(1, this.countryPriceBase(first));
      }
      let total = 0;
      for (const def of owned) total += this.countryPriceBase(def);
      return Math.max(1, total / Math.max(1, owned.length));
    }
    legateCost() {
      return Math.ceil(
        Math.max(DATA.LEGATES.minCost, this.legateReferenceIncome() * DATA.LEGATES.baseSeconds)
        * Math.pow(DATA.LEGATES.growth, this.state.legatesHired)
      );
    }
    get legatesHired() { return this.state.legatesHired; }
    get canHireLegate() { return this.state.legatesHired < DATA.LEGATES.maxLegates; }
    get legatesAssigned() { return (this.state.legateCountries || []).length; }
    get legatesFree() { return Math.max(0, this.state.legatesHired - this.legatesAssigned); }
    hasLegate(countryID) { return (this.state.legateCountries || []).includes(countryID); }
    hireLegate() {
      if (!this.canHireLegate) return false;
      const cost = this.legateCost();
      if (this.state.influence < cost) return false;
      this.state.influence -= cost;
      this.state.legatesHired += 1;
      this.beyondAddAttention(1.0);
      return true;
    }
    assignLegate(countryID) {
      if (!this.countryOwned(countryID) || this.hasLegate(countryID) || this.legatesFree <= 0) return false;
      if (!Array.isArray(this.state.legateCountries)) this.state.legateCountries = [];
      this.state.legateCountries.push(countryID);
      if (!this.state.legateNextAt) this.state.legateNextAt = {};
      this.state.legateNextAt[countryID] = nowMs() + DATA.LEGATES.interval * 1000;
      return true;
    }
    recallLegate(countryID) {
      if (!this.hasLegate(countryID)) return false;
      this.state.legateCountries = (this.state.legateCountries || []).filter((id) => id !== countryID);
      if (this.state.legateNextAt) delete this.state.legateNextAt[countryID];
      return true;
    }
    legateRemaining(countryID, now = nowMs()) {
      if (!this.hasLegate(countryID)) return 0;
      const next = (this.state.legateNextAt || {})[countryID] || now;
      return Math.max(0, (next - now) / 1000);
    }
    legateNextOperation(countryID) {
      if (!this.countryOwned(countryID)) return null;
      const def = DATA.COUNTRY_BY_ID[countryID];
      if (!def) return null;
      const candidates = DATA.SPHERES.filter((sp) =>
        this.sphereSegmentsOf(countryID, sp.id) < DATA.SPHERE_SEGMENTS
        && this.sphereOperationUnlocked(countryID, sp.id)
      );
      if (!candidates.length) return null;
      let target = candidates[0];
      let best = this.sphereSegmentsOf(countryID, target.id);
      for (const sp of candidates) {
        const seg = this.sphereSegmentsOf(countryID, sp.id);
        if (seg < best) { best = seg; target = sp; }
      }
      return { sphere: target, cost: this.sphereSegmentCost(def, target.id) };
    }
    performLegateOperation(countryID) {
      if (!this.countryOwned(countryID)) return false;
      const next = this.legateNextOperation(countryID);
      if (!next) return false;
      if (this.state.influence < next.cost) return false;
      this.state.influence -= next.cost;
      this.applySphereSegment(countryID, next.sphere.id);
      return true;
    }
    simulateLegates(now = nowMs()) {
      const assigned = this.state.legateCountries || [];
      if (!assigned.length) return;
      if (!this.state.legateNextAt) this.state.legateNextAt = {};
      for (const id of assigned) {
        if (!this.countryOwned(id) || !DATA.COUNTRY_BY_ID[id]) continue;
        const scheduled = this.state.legateNextAt[id];
        if (scheduled) {
          if (now >= scheduled) {
            this.performLegateOperation(id);
            this.state.legateNextAt[id] = now + DATA.LEGATES.interval * 1000;
          }
        } else {
          this.state.legateNextAt[id] = now + DATA.LEGATES.interval * 1000;
        }
      }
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
      const passive = this.passiveInfluencePerSecond * dt;
      if (passive > 0) {
        this.state.influence += passive;
        this.state.totalInfluence += passive;
        this.state.runInfluence += passive;
      }
      const f = this.followersPerSecond * dt;
      if (f > 0) this.addFollowers(f, true);
      this.state.playSeconds += dt;
      if (this.incomePerSecond > this.state.bestIncome) this.state.bestIncome = this.incomePerSecond;
      // Рост главного соперника
      const main = this.state.raidTargets.mainRival;
      if (main) {
        let slow = 1;
        for (const id of this.state.ownedCountries) slow = Math.min(slow, this.branchShelterSlowdown(id));
        const growth = Math.max(0.5, main.power * 0.0005) * dt * slow;
        main.power += growth;
        main.followers = Math.max(main.followers, main.power * 4);
        this.state.rivalInfluence = Math.max(this.state.rivalInfluence, main.power);
      }
      this.refreshMissions(now);
      this.refreshOmens(now);
      this.refreshSacrifices(now);
      this.simulateBeyond(dt, now);
      this.refreshMarket(now);
      this.refreshHeresies(now);
      this.refreshEvents(now);
      this.refreshSect(now);
      this.refreshBuildings(now);
      this.refreshBranchStructures(now);
      this.refreshPilgrimages(now);
      this.simulateLegates(now);
      this.refreshRelics(false);
      this.refreshThemes(false);
      this.refreshRewardOffers(now || nowMs(), false);
      this.refreshAssignments(now || nowMs());
      this.refreshAlchemy(now || nowMs());
      this.refreshBadges(now);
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
      this.beyondAddAttention(0.03);
      const fp = this.followersPerTap;
      if (fp > 0) this.addFollowers(fp, true);
      this.refreshRelics(false);
      return { influence: value, followers: fp };
    }

    // ---------- Персонажи и скины ----------
    leaderDef(id) { return DATA.LEADER_BY_ID[id] || DATA.LEADERS[0]; }
    leaderSkin(leaderId, skinId) {
      const leader = this.leaderDef(leaderId);
      return (leader.skins || []).find((sk) => sk.id === skinId) || leader.skins[0];
    }
    setLeader(id, skinId) {
      if (!DATA.LEADER_BY_ID[id]) return false;
      const leader = DATA.LEADER_BY_ID[id];
      const skin = this.leaderSkin(id, skinId || this.state.selectedLeaderSkinId);
      this.state.selectedLeaderId = id;
      this.state.selectedLeaderSkinId = (skin && leader.skins.includes(skin)) ? skin.id : leader.skins[0].id;
      this.save();
      return true;
    }
    sectSkins(person) {
      return (DATA.SECT_SKIN_TEMPLATES || []).map((tpl, index) => ({
        id: 'person_' + person.id + '_s' + index,
        name: tpl.name, desc: tpl.desc, variant: tpl.variant, hue: tpl.hue, overlay: tpl.overlay,
      }));
    }
    sectSkin(person) {
      const skins = this.sectSkins(person);
      return skins.find((sk) => sk.id === person.skinId) || skins[0];
    }
    setPersonSkin(personId, skinId) {
      const p = (this.state.sectPeople || []).find((x) => x.id === personId);
      if (!p) return false;
      const skin = this.sectSkins(p).find((sk) => sk.id === skinId);
      if (!skin) return false;
      p.skinId = skin.id;
      this.save();
      return true;
    }
    durakSkins(characterId) {
      const names = (DATA.DURAK_SKINS && DATA.DURAK_SKINS[characterId]) || ['Обычный', 'Праздничный', 'Ритуальный'];
      return names.map((name, index) => ({
        id: 'durak_' + characterId + '_s' + index,
        name,
        desc: index === 0 ? 'Привычный облик.' : index === 1 ? 'Праздничные краски и золотая отделка.' : 'Тёмный ритуал и холодное свечение.',
        variant: index, hue: index === 0 ? 0 : index === 1 ? 18 : 205, overlay: index,
      }));
    }
    durakSkin(characterId) {
      const skins = this.durakSkins(characterId);
      const chosen = this.state.durakSkins && this.state.durakSkins[characterId];
      return skins.find((sk) => sk.id === chosen) || skins[0];
    }
    setDurakSkin(characterId, skinId) {
      if (!DATA.FOOL_CHARACTER_BY_ID[characterId]) return false;
      const skin = this.durakSkins(characterId).find((sk) => sk.id === skinId);
      if (!skin) return false;
      if (!this.state.durakSkins || typeof this.state.durakSkins !== 'object') this.state.durakSkins = {};
      this.state.durakSkins[characterId] = skin.id;
      this.save();
      return true;
    }

    // ---------- Уведомления-награды на экране ----------
    refreshRewardOffers(now = nowMs(), offline = false) {
      if (!(now >= (this.state.nextRewardOfferAt || 0))) return;
      const limit = offline ? 2 : 1;
      let made = 0;
      while ((this.state.rewardOffers || []).length < 3 && made < limit) {
        const offer = this._makeRewardOffer(now);
        if (!offer) break;
        this.state.rewardOffers.push(offer);
        made += 1;
      }
      this.state.nextRewardOfferAt = now + Math.floor(rand(240, 420)) * 1000;
    }
    _makeRewardOffer(now) {
      const uncollected = DATA.RELICS.filter((r) => r.kind !== 'worldCrown' && !this.hasRelic(r.id));
      const pool = [['influence', 26], ['usdt', 22], ['followers', 18], ['tapBoost', 12], ['incomeBoost', 12]];
      if (uncollected.length) pool.push(['relic', 10]);
      const total = pool.reduce((a, e) => a + e[1], 0);
      let roll = Math.random() * total;
      let kind = 'influence';
      for (const entry of pool) { roll -= entry[1]; if (roll < 0) { kind = entry[0]; break; } }
      const id = 'offer_' + now + '_' + Math.floor(Math.random() * 1e6);
      if (kind === 'influence') {
        const gain = Math.max(50, Math.ceil(Math.max(this.incomePerSecond * 90, this.tapValue * 45, 60) * 1.5));
        return { id, kind, amount: gain, payload: null, createdAt: now };
      }
      if (kind === 'usdt') {
        const gain = Math.max(6, Math.min(200, Math.ceil(this.incomePerSecond * 12 + 4)));
        return { id, kind, amount: gain, payload: null, createdAt: now };
      }
      if (kind === 'followers') {
        const gain = Math.max(4, Math.ceil(this.state.followers * 0.12), Math.ceil(this.followersPerSecond * 180));
        return { id, kind, amount: gain, payload: null, createdAt: now };
      }
      if (kind === 'relic') {
        const relic = uncollected[Math.floor(Math.random() * uncollected.length)];
        return { id, kind, amount: 0, payload: relic.id, createdAt: now };
      }
      return { id, kind, amount: 600, payload: null, createdAt: now };
    }
    rewardOfferTitle(offer) {
      switch (offer.kind) {
        case 'influence': return 'Дар влияния';
        case 'usdt': return 'Тёмная казна';
        case 'followers': return 'Новые души';
        case 'relic': return 'Найдена реликвия';
        case 'tapBoost': return 'Пламя проповеди';
        case 'incomeBoost': return 'Волна изобилия';
        case 'sectFaith': return 'Общее попечение';
        case 'elixir': {
          const elixirDef = DATA.ALCHEMY_ELIXIR_BY_ID[offer.payload];
          return elixirDef ? elixirDef.name : 'Готовый эликсир';
        }
        default: return 'Награда';
      }
    }
    rewardOfferDetail(offer) {
      switch (offer.kind) {
        case 'influence': return '+' + Fmt.n(offer.amount) + ' влияния';
        case 'usdt': return '+' + Fmt.rate(offer.amount) + ' USDT';
        case 'followers': return '+' + Fmt.n(offer.amount) + ' учеников';
        case 'relic': {
          const relic = DATA.RELICS.find((r) => r.id === offer.payload);
          return relic ? 'Реликвия «' + relic.name + '»: +' + Math.round(relic.bonus * 100) + '% ко всему доходу' : 'Редкая реликвия';
        }
        case 'tapBoost': return '×2 к силе проповеди на ' + Fmt.duration(offer.amount);
        case 'incomeBoost': return '×2 ко всему доходу на ' + Fmt.duration(offer.amount);
        case 'sectFaith': return '+' + Fmt.n(offer.amount) + ' преданности всем остальным людям секты';
        case 'elixir': {
          const elixirDef = DATA.ALCHEMY_ELIXIR_BY_ID[offer.payload];
          return elixirDef ? elixirDef.effectText : 'Эликсир готов';
        }
        default: return '';
      }
    }
    claimRewardOffer(id, now = nowMs()) {
      const offers = this.state.rewardOffers || [];
      const index = offers.findIndex((o) => o.id === id);
      if (index < 0) return false;
      const offer = offers.splice(index, 1)[0];
      if (offer.kind === 'influence') this.addInfluence(offer.amount);
      else if (offer.kind === 'usdt') this.state.usdt = (this.state.usdt || 0) + offer.amount;
      else if (offer.kind === 'followers') this.addFollowers(offer.amount, true);
      else if (offer.kind === 'relic') {
        if (offer.payload && !this.hasRelic(offer.payload)) this.state.collectedRelics.push(offer.payload);
      } else if (offer.kind === 'tapBoost') {
        this.state.rewardTapBoostEnds = Math.max(this.state.rewardTapBoostEnds || 0, now + offer.amount * 1000);
      } else if (offer.kind === 'incomeBoost') {
        this.state.rewardIncomeBoostEnds = Math.max(this.state.rewardIncomeBoostEnds || 0, now + offer.amount * 1000);
      } else if (offer.kind === 'sectFaith') {
        for (const p of (this.state.sectPeople || [])) {
          if (p.id === offer.payload) continue;
          p.faith = clamp(this.personFaith(p) + offer.amount, 0, 100);
        }
      } else if (offer.kind === 'elixir') {
        if (offer.payload) this._applyElixir(offer.payload, now);
      }
      this.addChronicle('Награда получена: «' + this.rewardOfferTitle(offer) + '» — ' + this.rewardOfferDetail(offer), '🎁');
      this.save();
      return true;
    }

    // ---------- Алхимическая лаборатория ----------
    alchemySlotCount() {
      return (this.state.alchemySecondSlotUnlocked ? DATA.ALCHEMY_RULES.slots : 1);
    }
    alchemySlotUnlocked(slot) {
      return slot === 0 || !!this.state.alchemySecondSlotUnlocked;
    }
    alchemyBrewInSlot(slot) {
      return (this.state.alchemyBrews || []).find((b) => b.slot === slot) || null;
    }
    canAffordAlchemy(id) {
      const def = DATA.ALCHEMY_ELIXIR_BY_ID[id];
      if (!def) return false;
      return def.pay === 'usdt' ? (this.state.usdt || 0) >= def.price : this.state.influence >= def.price;
    }
    canUnlockAlchemySecondSlot() {
      return !this.state.alchemySecondSlotUnlocked && (this.state.usdt || 0) >= DATA.ALCHEMY_RULES.secondSlotCost;
    }
    unlockAlchemySecondSlot() {
      if (!this.canUnlockAlchemySecondSlot()) return false;
      this.state.usdt = (this.state.usdt || 0) - DATA.ALCHEMY_RULES.secondSlotCost;
      this.state.alchemySecondSlotUnlocked = true;
      this.addChronicle('Алхимическая лаборатория: открыт второй слот варки', '⚗');
      this.save();
      return true;
    }
    canStartAlchemy(id, slot) {
      const def = DATA.ALCHEMY_ELIXIR_BY_ID[id];
      if (!def) return false;
      if (!this.alchemySlotUnlocked(slot)) return false;
      if (this.alchemyBrewInSlot(slot)) return false;
      return this.canAffordAlchemy(id);
    }
    startAlchemy(id, slot, now = nowMs()) {
      const def = DATA.ALCHEMY_ELIXIR_BY_ID[id];
      if (!def || !this.canStartAlchemy(id, slot)) return false;
      if (def.pay === 'usdt') this.state.usdt = (this.state.usdt || 0) - def.price;
      else this.state.influence -= def.price;
      if (!Array.isArray(this.state.alchemyBrews)) this.state.alchemyBrews = [];
      this.state.alchemyBrews.push({
        id: 'brew_' + now + '_' + Math.floor(Math.random() * 1e6),
        slot,
        elixir: id,
        startedAt: now,
        endsAt: now + def.brewSeconds * 1000,
      });
      this.addChronicle('В лаборатории начата варка: «' + def.name + '»', def.icon);
      this.save();
      return true;
    }
    refreshAlchemy(now = nowMs()) {
      const list = this.state.alchemyBrews || [];
      if (!list.length) return;
      const due = list.filter((b) => now >= b.endsAt).sort((a, b) => a.endsAt - b.endsAt);
      if (!due.length) return;
      this.state.alchemyBrews = list.filter((b) => now < b.endsAt);
      for (const b of due) {
        this._grantRewardOffer({
          id: 'offer_' + now + '_' + Math.floor(Math.random() * 1e6),
          kind: 'elixir',
          amount: 0,
          payload: b.elixir,
          createdAt: now,
        });
        const def = DATA.ALCHEMY_ELIXIR_BY_ID[b.elixir];
        if (def) this.addChronicle('Эликсир готов: «' + def.name + '» — забери в уведомлении', def.icon);
      }
      this.save();
    }
    _applyElixir(id, now = nowMs()) {
      const def = DATA.ALCHEMY_ELIXIR_BY_ID[id];
      if (!def) return;
      if (id === 'fury') {
        this.state.alchemyTapBoostEnds = Math.max(this.state.alchemyTapBoostEnds || 0, now + def.effectSeconds * 1000);
      } else if (id === 'treasury') {
        this.state.alchemyIncomeBoostEnds = Math.max(this.state.alchemyIncomeBoostEnds || 0, now + def.effectSeconds * 1000);
      } else if (id === 'faith') {
        this.state.alchemyFaithBoostEnds = Math.max(this.state.alchemyFaithBoostEnds || 0, now + def.effectSeconds * 1000);
      } else if (id === 'devotion') {
        for (const p of (this.state.sectPeople || [])) {
          p.faith = clamp(this.personFaith(p) + DATA.ALCHEMY_RULES.loyaltyGain, 0, 100);
        }
      }
    }

    // ---------- Дурак ----------
    foolCharacter(id) {
      return (DATA.FOOL_CHARACTER_BY_ID && DATA.FOOL_CHARACTER_BY_ID[id]) || DATA.FOOL_CHARACTERS[0];
    }
    _foolEnsureProfile() {
      if (!this.state.foolProfile || typeof this.state.foolProfile !== 'object') {
        this.state.foolProfile = {
          selectedOpponentId: (DATA.FOOL_CHARACTERS[0] || { id: 'widow' }).id,
          wins: 0, losses: 0, streak: 0, bestStreak: 0, winsByOpponent: {},
        };
      }
      if (!this.state.foolProfile.winsByOpponent || typeof this.state.foolProfile.winsByOpponent !== 'object') {
        this.state.foolProfile.winsByOpponent = {};
      }
      return this.state.foolProfile;
    }
    foolRewardFor(character, streak) {
      const kind = character.rewardKind;
      const base = character.baseReward || 0;
      if (kind === 'influence' || kind === 'followers' || kind === 'usdt') {
        const mult = 1 + Math.min(5, Math.max(0, streak)) * 0.2;
        const amount = Math.max(1, Math.round(base * mult));
        return { kind, amount, text: foolRewardText(kind, amount) };
      }
      if (kind === 'trophies') {
        const amount = base + Math.min(2, Math.floor(Math.max(0, streak) / 2));
        return { kind, amount, text: foolRewardText('trophies', amount) };
      }
      const amount = base + Math.min(1, Math.floor(Math.max(0, streak) / 3));
      return { kind: 'essence', amount, text: foolRewardText('essence', amount) };
    }
    foolRewardPreview(opponentId) {
      const prof = this._foolEnsureProfile();
      const ch = this.foolCharacter(opponentId || prof.selectedOpponentId);
      return this.foolRewardFor(ch, prof.streak || 0);
    }
    foolDailyRule(id) {
      return (DATA.FOOL_DAILY_RULE_BY_ID && DATA.FOOL_DAILY_RULE_BY_ID[id]) || DATA.FOOL_DAILY_RULES[0];
    }
    foolDailyRewardPreview(daily) {
      const ch = this.foolCharacter(daily && daily.opponentID);
      const base = this.foolRewardFor(ch, this._foolEnsureProfile().streak || 0);
      return { kind: base.kind, amount: base.amount * 2, text: foolRewardText(base.kind, base.amount * 2) };
    }
    foolMatchRewardPreview(match) {
      const ch = this.foolCharacter(match && match.opponentID);
      const base = this.foolRewardFor(ch, this._foolEnsureProfile().streak || 0);
      if (match && match.isDailyChallenge) {
        return { kind: base.kind, amount: base.amount * 2, text: foolRewardText(base.kind, base.amount * 2) };
      }
      return base;
    }
    foolDateKey(now = nowMs()) {
      const d = new Date(now);
      const p = (x) => String(x).padStart(2, '0');
      return d.getFullYear() + '-' + p(d.getMonth() + 1) + '-' + p(d.getDate());
    }
    foolDailySecondsRemaining(now = nowMs()) {
      return Math.max(0, this.secondsUntilNextDay(now));
    }
    foolEnsureDaily(now = nowMs()) {
      const key = this.foolDateKey(now);
      const chars = DATA.FOOL_CHARACTER_BY_ID || {};
      const rules = DATA.FOOL_DAILY_RULE_BY_ID || {};
      const existing = this.state.foolDaily;
      if (existing && existing.dateKey === key && chars[existing.opponentID] && rules[existing.rule]) {
        if (existing.result !== 'win' && existing.result !== 'lose') existing.result = null;
        return existing;
      }
      const charsList = DATA.FOOL_CHARACTERS || [];
      const rulesList = DATA.FOOL_DAILY_RULES || [];
      const opponent = charsList[Math.floor(Math.random() * charsList.length)] || { id: 'widow' };
      const rule = rulesList[Math.floor(Math.random() * rulesList.length)] || { id: 'noTrumps' };
      this.state.foolDaily = {
        dateKey: key,
        opponentID: opponent.id,
        rule: rule.id,
        completed: false,
        result: null,
        resolvedAt: null,
      };
      this.save();
      return this.state.foolDaily;
    }
    foolStartDailyChallenge(now = nowMs()) {
      const daily = this.foolEnsureDaily(now);
      if (!daily || daily.completed) return false;
      const rules = DATA.FOOL_DAILY_RULE_BY_ID || {};
      if (!rules[daily.rule] || !DATA.FOOL_CHARACTER_BY_ID[daily.opponentID]) return false;
      return this._foolBeginMatch(daily.opponentID, daily.rule, daily.dateKey, now, false);
    }
    foolSetOpponent(id) {
      if (!DATA.FOOL_CHARACTER_BY_ID[id]) return false;
      this._foolEnsureProfile().selectedOpponentId = id;
      this.save();
      return true;
    }
    foolStartMatch(opponentId, now = nowMs()) {
      if (opponentId && !DATA.FOOL_CHARACTER_BY_ID[opponentId]) return false;
      return this._foolBeginMatch(opponentId, null, null, now, true);
    }
    _foolBeginMatch(opponentId, ruleId, dailyKey, now, updateSelection) {
      const ch = this.foolCharacter(opponentId);
      const handLimit = ruleId === 'smallHand' ? 4 : 6;
      const noTrump = ruleId === 'noTrumps';
      const deck = foolMakeDeck();
      const playerHand = [];
      const aiHand = [];
      for (let i = 0; i < handLimit; i += 1) playerHand.push(deck.shift());
      for (let i = 0; i < handLimit; i += 1) aiHand.push(deck.shift());
      const bottom = deck[deck.length - 1];
      const trump = bottom.suit;
      const playerStarts = ruleId === 'opponentFirst' ? false : (Math.random() < 0.5);
      const prof = this._foolEnsureProfile();
      if (updateSelection) prof.selectedOpponentId = ch.id;
      const effectiveTrump = noTrump ? null : trump;
      this.state.foolMatch = {
        id: 'fool-' + now + '-' + Math.floor(Math.random() * 1e9),
        opponentID: ch.id,
        deck,
        playerHand: foolSortHand(playerHand, effectiveTrump),
        aiHand: foolSortHand(aiHand, effectiveTrump),
        table: [],
        trump,
        attackerIsPlayer: playerStarts,
        turnIsPlayer: playerStarts,
        playerBeats: 0,
        turnDeadline: playerStarts ? now + FOOL_TURN_SECONDS * 1000 : null,
        aiActionAt: playerStarts ? null : now + FOOL_AI_DELAY * 1000,
        finished: false,
        playerWon: null,
        opponentLine: foolPickLine(prof.streak >= 2 ? ch.hotStreakGreetings : ch.greetings),
        lastEvent: 'deal',
        lastEventAt: now,
        lastEventSeq: 1,
        lastEventCardId: null,
        lastRewardText: null,
        noTrump,
        handLimit,
        isDailyChallenge: !!dailyKey,
        dailyDateKey: dailyKey || null,
        dailyRule: ruleId || null,
      };
      this.save();
      return true;
    }
    foolClearFinishedMatch() {
      if (this.state.foolMatch && this.state.foolMatch.finished) {
        this.state.foolMatch = null;
        this.save();
      }
    }
    foolResume() {
      const m = this.state.foolMatch;
      if (!m || m.finished) return;
      const now = nowMs();
      if (m.turnIsPlayer) {
        m.turnDeadline = now + FOOL_TURN_SECONDS * 1000;
        m.aiActionAt = null;
      } else {
        m.aiActionAt = now + 600;
        m.turnDeadline = null;
      }
    }
    foolCanBeat(cardId) {
      const m = this.state.foolMatch;
      if (!m || m.finished || !m.turnIsPlayer || m.attackerIsPlayer || !cardId) return false;
      const card = m.playerHand.find((c) => c.id === cardId);
      if (!card) return false;
      const idx = foolPendingIndex(m);
      if (idx < 0 || !m.table[idx]) return false;
      return foolCanBeatCard(card, m.table[idx].attack, foolMatchTrump(m));
    }
    foolCanAdd(cardId) {
      const m = this.state.foolMatch;
      if (!m || m.finished || !m.turnIsPlayer || !m.attackerIsPlayer || !cardId) return false;
      const card = m.playerHand.find((c) => c.id === cardId);
      if (!card) return false;
      if (!m.table.length) return true;
      if (!m.table.every((s) => s.defense) || m.table.length >= foolMaxAttackCards(m)) return false;
      return foolTableRanks(m.table).has(card.rank);
    }
    foolCanTransfer(cardId) {
      const m = this.state.foolMatch;
      if (!m || m.finished || !m.turnIsPlayer || m.attackerIsPlayer || !cardId) return false;
      if (!m.table.length || m.table.length >= 6 || !m.table.every((s) => !s.defense)) return false;
      const card = m.playerHand.find((c) => c.id === cardId);
      return !!card && m.table.some((s) => s.attack.rank === card.rank);
    }
    foolCanTake() {
      const m = this.state.foolMatch;
      return !!m && !m.finished && m.turnIsPlayer && !m.attackerIsPlayer && m.table.length > 0;
    }
    foolCanPass() {
      const m = this.state.foolMatch;
      return !!m && !m.finished && m.turnIsPlayer && m.attackerIsPlayer
        && m.table.length > 0 && m.table.every((s) => s.defense);
    }
    foolValidCardIds() {
      const m = this.state.foolMatch;
      const ids = new Set();
      if (!m || m.finished || !m.turnIsPlayer) return ids;
      for (const card of m.playerHand) {
        if (m.attackerIsPlayer ? this.foolCanAdd(card.id) : (this.foolCanBeat(card.id) || this.foolCanTransfer(card.id))) {
          ids.add(card.id);
        }
      }
      return ids;
    }
    foolRemainingSeconds(now = nowMs()) {
      const m = this.state.foolMatch;
      if (!m || m.finished || !m.turnIsPlayer || !m.turnDeadline) return null;
      return Math.max(0, Math.ceil((m.turnDeadline - now) / 1000));
    }
    foolPlayerBeat(cardId, now = nowMs()) { return this._foolPlayerAct('beat', cardId, now); }
    foolPlayerAdd(cardId, now = nowMs()) { return this._foolPlayerAct('add', cardId, now); }
    foolPlayerTransfer(cardId, now = nowMs()) { return this._foolPlayerAct('transfer', cardId, now); }
    foolPlayerTake(now = nowMs()) { return this._foolPlayerAct('take', null, now); }
    foolPlayerPass(now = nowMs()) { return this._foolPlayerAct('pass', null, now); }
    _foolPlayerAct(kind, cardId, now) {
      const m = this.state.foolMatch;
      if (!m || m.finished) return false;
      let ok = false;
      if (kind === 'beat') ok = this._foolPerformBeat(m, cardId, now);
      else if (kind === 'add') ok = this._foolPerformAdd(m, cardId, now);
      else if (kind === 'transfer') ok = this._foolPerformTransfer(m, cardId, now);
      else if (kind === 'take') ok = this._foolPerformTake(m, now);
      else if (kind === 'pass') ok = this._foolPerformPass(m, now);
      if (ok) {
        m.lastEventSeq = (m.lastEventSeq || 0) + 1;
        m.lastEventAt = now;
        this.save();
      }
      return ok;
    }
    _foolPerformBeat(m, cardId, now) {
      if (!m.turnIsPlayer || m.attackerIsPlayer) return false;
      const idx = foolPendingIndex(m);
      if (idx < 0) return false;
      const hi = m.playerHand.findIndex((c) => c.id === cardId);
      if (hi < 0) return false;
      const card = m.playerHand[hi];
      if (!foolCanBeatCard(card, m.table[idx].attack, foolMatchTrump(m))) return false;
      m.playerHand.splice(hi, 1);
      m.table[idx].defense = card;
      m.playerBeats = (m.playerBeats || 0) + 1;
      this.bumpAchievementCounter('foolCardsBeaten');
      m.lastEvent = 'beat';
      m.lastEventCardId = card.id;
      if (!m.deck.length && !m.playerHand.length && foolPendingIndex(m) < 0) {
        this._foolFinishMatch(m, true, now);
        return true;
      }
      if (foolPendingIndex(m) >= 0) {
        m.turnDeadline = now + FOOL_TURN_SECONDS * 1000;
      } else {
        m.turnIsPlayer = false;
        m.turnDeadline = null;
        m.aiActionAt = now + FOOL_AI_DELAY * 1000;
      }
      return true;
    }
    _foolPerformAdd(m, cardId, now) {
      if (!m.turnIsPlayer || !m.attackerIsPlayer) return false;
      const hi = m.playerHand.findIndex((c) => c.id === cardId);
      if (hi < 0) return false;
      const card = m.playerHand[hi];
      if (m.table.length) {
        if (!m.table.every((s) => s.defense) || m.table.length >= foolMaxAttackCards(m)) return false;
        if (!foolTableRanks(m.table).has(card.rank)) return false;
      }
      m.playerHand.splice(hi, 1);
      m.table.push({ attack: card, defense: null });
      m.turnIsPlayer = false;
      m.turnDeadline = null;
      m.aiActionAt = now + FOOL_AI_DELAY * 1000;
      m.lastEvent = 'attack';
      m.lastEventCardId = card.id;
      return true;
    }
    _foolPerformTransfer(m, cardId, now) {
      if (!m.turnIsPlayer || m.attackerIsPlayer) return false;
      if (!m.table.length || m.table.length >= 6 || !m.table.every((s) => !s.defense)) return false;
      const hi = m.playerHand.findIndex((c) => c.id === cardId);
      if (hi < 0) return false;
      const card = m.playerHand[hi];
      if (!m.table.some((s) => s.attack.rank === card.rank)) return false;
      const ch = this.foolCharacter(m.opponentID);
      m.playerHand.splice(hi, 1);
      m.table.push({ attack: card, defense: null });
      m.attackerIsPlayer = !m.attackerIsPlayer;
      m.turnIsPlayer = false;
      m.turnDeadline = null;
      m.aiActionAt = now + FOOL_AI_DELAY * 1000;
      m.lastEvent = 'transfer';
      m.lastEventCardId = card.id;
      m.opponentLine = foolPickLine(ch.beatLines);
      return true;
    }
    _foolPerformTake(m, now) {
      if (!m.turnIsPlayer || m.attackerIsPlayer || !m.table.length) return false;
      const taken = [];
      for (const slot of m.table) {
        taken.push(slot.attack);
        if (slot.defense) taken.push(slot.defense);
      }
      m.playerHand = foolSortHand(m.playerHand.concat(taken), foolMatchTrump(m));
      m.table = [];
      m.lastEvent = 'take';
      m.lastEventCardId = null;
      this._foolCompleteBout(m, true, now);
      return true;
    }
    _foolPerformPass(m, now) {
      if (!m.turnIsPlayer || !m.attackerIsPlayer || !m.table.length) return false;
      if (!m.table.every((s) => s.defense)) return false;
      m.table = [];
      m.lastEvent = 'pass';
      m.lastEventCardId = null;
      this._foolCompleteBout(m, false, now);
      return true;
    }
    _foolCompleteBout(m, defenderTook, now) {
      const attackerWasPlayer = m.attackerIsPlayer;
      const ch = this.foolCharacter(m.opponentID);
      this._foolDrawToSix(m, attackerWasPlayer);
      if (!defenderTook) m.attackerIsPlayer = !m.attackerIsPlayer;
      if (m.attackerIsPlayer) {
        m.turnIsPlayer = true;
        m.turnDeadline = now + FOOL_TURN_SECONDS * 1000;
        m.aiActionAt = null;
      } else {
        m.turnIsPlayer = false;
        m.turnDeadline = null;
        m.aiActionAt = now + FOOL_AI_DELAY * 1000;
      }
      if (defenderTook && !attackerWasPlayer) m.opponentLine = foolPickLine(ch.takeLines);
      if (this._foolCheckGameOver(m, now)) return;
      m.opponentLine = foolPickLine(ch.attackLines);
    }
    _foolDrawToSix(m, attackerWasPlayer) {
      const limit = Math.max(1, Math.min(6, m.handLimit || 6));
      const trump = foolMatchTrump(m);
      const fillPlayer = () => {
        while (m.playerHand.length < limit && m.deck.length) m.playerHand.push(m.deck.shift());
        m.playerHand = foolSortHand(m.playerHand, trump);
      };
      const fillAI = () => {
        while (m.aiHand.length < limit && m.deck.length) m.aiHand.push(m.deck.shift());
        m.aiHand = foolSortHand(m.aiHand, trump);
      };
      if (attackerWasPlayer) {
        fillPlayer();
        fillAI();
      } else {
        fillAI();
        fillPlayer();
      }
    }
    _foolCheckGameOver(m, now) {
      if (m.deck.length) return false;
      if (!m.playerHand.length && !m.aiHand.length) {
        this._foolFinishMatch(m, m.attackerIsPlayer, now);
        return true;
      }
      if (!m.playerHand.length) {
        this._foolFinishMatch(m, true, now);
        return true;
      }
      if (!m.aiHand.length) {
        this._foolFinishMatch(m, false, now);
        return true;
      }
      return false;
    }
    _foolFinishMatch(m, playerWon, now) {
      const ch = this.foolCharacter(m.opponentID);
      const prof = this._foolEnsureProfile();
      m.finished = true;
      m.playerWon = playerWon;
      m.turnIsPlayer = false;
      m.turnDeadline = null;
      m.aiActionAt = null;
      if (playerWon) {
        const streakBefore = prof.streak || 0;
        const reward = this.foolMatchRewardPreview(m);
        prof.wins = (prof.wins || 0) + 1;
        prof.streak = streakBefore + 1;
        prof.bestStreak = Math.max(prof.bestStreak || 0, prof.streak);
        prof.winsByOpponent[ch.id] = (prof.winsByOpponent[ch.id] || 0) + 1;
        m.lastRewardText = reward.text;
        this._foolApplyReward(reward);
        this.bumpAchievementCounter('foolWins');
        const cur = this.achievementCounter('foolStreak');
        if (prof.streak > cur) this.bumpAchievementCounter('foolStreak', prof.streak - cur);
        this.addChronicle('Дурак: победа над «' + ch.name + '» — ' + reward.text + ', серия ' + prof.streak, '🃏');
        m.opponentLine = foolPickLine(prof.streak >= 2 ? ch.loseStreakLines : ch.loseLines);
        m.lastEvent = 'win';
      } else {
        prof.losses = (prof.losses || 0) + 1;
        prof.streak = 0;
        m.lastRewardText = null;
        m.opponentLine = foolPickLine(ch.winLines);
        m.lastEvent = 'lose';
      }
      if (m.isDailyChallenge && this.state.foolDaily && this.state.foolDaily.dateKey === m.dailyDateKey) {
        const daily = this.state.foolDaily;
        if (playerWon) {
          daily.completed = true;
          daily.result = 'win';
        } else {
          daily.result = 'lose';
        }
        daily.resolvedAt = now;
      }
      this.bumpAchievementCounter('foolGames');
      m.lastEventAt = now;
      this.save();
    }
    _foolApplyReward(reward) {
      if (!reward) return;
      if (reward.kind === 'influence') {
        const amount = reward.amount;
        this.state.influence += amount;
        this.state.totalInfluence += amount;
        this.state.runInfluence += amount;
      } else if (reward.kind === 'followers') {
        this.addFollowers(reward.amount, true);
      } else if (reward.kind === 'usdt') {
        this.state.usdt = (this.state.usdt || 0) + reward.amount;
      } else if (reward.kind === 'trophies') {
        this.state.raidTrophies += reward.amount;
      } else if (reward.kind === 'essence') {
        this.state.abyssEssence += reward.amount;
      }
    }
    _foolAIChooseLead(hand, trump, style) {
      const nonTrumps = hand.filter((c) => c.suit !== trump).sort((a, b) => a.rank - b.rank);
      for (const card of nonTrumps) {
        const copies = hand.filter((c) => c.rank === card.rank).length;
        if (copies >= 2 && card.rank <= 10) return card;
      }
      if (nonTrumps.length) return nonTrumps[0];
      const trumps = hand.filter((c) => c.suit === trump).sort((a, b) => a.rank - b.rank);
      if (trumps.length) {
        if (style.trumpUse < 0.3) {
          const other = hand.slice().sort((a, b) => a.rank - b.rank)[0];
          return other;
        }
        return trumps[0];
      }
      return hand[0];
    }
    _foolAIChooseAdd(hand, table, trump, defenderCards, maxAttackCards, style) {
      if (!table.length || table.length >= maxAttackCards) return null;
      const ranks = foolTableRanks(table);
      const cands = hand.filter((c) => ranks.has(c.rank))
        .sort((a, b) => foolCardStrength(a, trump) - foolCardStrength(b, trump));
      if (!cands.length) return null;
      const nonTrump = cands.find((c) => c.suit !== trump);
      if (nonTrump) return style.addCards >= 0.30 ? nonTrump : null;
      if (style.addCards >= 0.65 || defenderCards <= 1) return cands[0];
      return null;
    }
    _foolAIChooseBeat(attack, hand, trump, style) {
      const beaters = hand.filter((c) => foolCanBeatCard(c, attack, trump))
        .sort((a, b) => foolCardStrength(a, trump) - foolCardStrength(b, trump));
      if (!beaters.length) return null;
      const best = beaters[0];
      const needsTrump = best.suit === trump && attack.suit !== trump;
      const trumpCount = hand.filter((c) => c.suit === trump).length;
      const nonTrumpCount = hand.length - trumpCount;
      if (needsTrump && trumpCount === 1 && attack.rank <= 9 && (hand.length >= 4 || style.trumpUse < 0.4)) return null;
      if (needsTrump && style.trumpUse < 0.25 && attack.rank <= 7 && nonTrumpCount >= 4) return null;
      return best;
    }
    _foolAITransferCard(m, ch) {
      if (!m.table.length || m.table.length >= 6 || !m.table.every((s) => !s.defense)) return null;
      const ranks = new Set(m.table.map((s) => s.attack.rank));
      const trump = foolMatchTrump(m);
      const same = m.aiHand.filter((c) => ranks.has(c.rank))
        .sort((a, b) => foolCardStrength(a, trump) - foolCardStrength(b, trump))[0];
      if (!same) return null;
      const canBeat = m.table.some((slot) => m.aiHand.some((c) => foolCanBeatCard(c, slot.attack, trump)));
      if (!canBeat) return same;
      if (ch.style.transfer >= 0.70) return same;
      if (m.playerHand.length <= 2 && ch.style.transfer >= 0.30) return same;
      if (ch.style.transfer >= 0.50 && same.rank <= 9) return same;
      return null;
    }
    _foolTakenCards(m) {
      const taken = [];
      for (const slot of m.table) {
        taken.push(slot.attack);
        if (slot.defense) taken.push(slot.defense);
      }
      return taken;
    }
    _foolAIStep(m, now) {
      const ch = this.foolCharacter(m.opponentID);
      if (m.attackerIsPlayer) {
        const idx = foolPendingIndex(m);
        if (idx < 0) {
          m.turnIsPlayer = true;
          m.turnDeadline = now + FOOL_TURN_SECONDS * 1000;
          m.aiActionAt = null;
          return true;
        }
        if (m.table.length && m.table.every((s) => !s.defense)) {
          const transfer = this._foolAITransferCard(m, ch);
          if (transfer) {
            m.aiHand = m.aiHand.filter((c) => c.id !== transfer.id);
            m.table.push({ attack: transfer, defense: null });
            m.attackerIsPlayer = false;
            m.turnIsPlayer = true;
            m.turnDeadline = now + FOOL_TURN_SECONDS * 1000;
            m.aiActionAt = null;
            m.lastEvent = 'transfer';
            m.lastEventCardId = transfer.id;
            m.opponentLine = foolPickLine(ch.beatLines);
            return true;
          }
        }
        const attack = m.table[idx].attack;
        const beat = this._foolAIChooseBeat(attack, m.aiHand, foolMatchTrump(m), ch.style);
        if (beat) {
          m.aiHand = m.aiHand.filter((c) => c.id !== beat.id);
          m.table[idx].defense = beat;
          m.lastEvent = 'aiBeat';
          m.lastEventCardId = beat.id;
          m.opponentLine = foolPickLine(ch.beatLines);
          if (!m.deck.length && !m.aiHand.length && foolPendingIndex(m) < 0) {
            this._foolFinishMatch(m, false, now);
            return true;
          }
          if (foolPendingIndex(m) >= 0) {
            m.aiActionAt = now + 650;
          } else {
            m.turnIsPlayer = true;
            m.turnDeadline = now + FOOL_TURN_SECONDS * 1000;
            m.aiActionAt = null;
          }
          return true;
        }
        const taken = this._foolTakenCards(m);
        m.aiHand = foolSortHand(m.aiHand.concat(taken), foolMatchTrump(m));
        m.table = [];
        m.lastEvent = 'aiTake';
        m.lastEventCardId = null;
        this._foolCompleteBout(m, true, now);
        if (!m.finished) m.opponentLine = foolPickLine(ch.takeLines);
        return true;
      }
      if (!m.table.length) {
        if (!m.aiHand.length) {
          this._foolFinishMatch(m, true, now);
          return true;
        }
        const card = this._foolAIChooseLead(m.aiHand, foolMatchTrump(m), ch.style);
        m.aiHand = m.aiHand.filter((c) => c.id !== card.id);
        m.table.push({ attack: card, defense: null });
        m.turnIsPlayer = true;
        m.turnDeadline = now + FOOL_TURN_SECONDS * 1000;
        m.aiActionAt = null;
        m.lastEvent = 'aiAttack';
        m.lastEventCardId = card.id;
        m.opponentLine = foolPickLine(ch.attackLines);
        return true;
      }
      const add = m.table.every((s) => s.defense)
        ? this._foolAIChooseAdd(m.aiHand, m.table, foolMatchTrump(m), m.playerHand.length, foolMaxAttackCards(m), ch.style)
        : null;
      if (add) {
        m.aiHand = m.aiHand.filter((c) => c.id !== add.id);
        m.table.push({ attack: add, defense: null });
        m.turnIsPlayer = true;
        m.turnDeadline = now + FOOL_TURN_SECONDS * 1000;
        m.aiActionAt = null;
        m.lastEvent = 'aiAttack';
        m.lastEventCardId = add.id;
        m.opponentLine = foolPickLine(ch.attackLines);
        return true;
      }
      m.table = [];
      m.lastEvent = 'aiPass';
      m.lastEventCardId = null;
      this._foolCompleteBout(m, false, now);
      return true;
    }
    _foolAutoPlayerStep(m, now) {
      if (m.attackerIsPlayer) {
        if (!m.table.length) {
          if (!m.playerHand.length) {
            this._foolFinishMatch(m, true, now);
            return true;
          }
          const card = m.playerHand.slice().sort((a, b) => foolCardStrength(a, foolMatchTrump(m)) - foolCardStrength(b, foolMatchTrump(m)))[0];
          return this._foolPerformAdd(m, card.id, now);
        }
        if (m.table.every((s) => s.defense)) return this._foolPerformPass(m, now);
        return false;
      }
      const idx = foolPendingIndex(m);
      if (idx < 0) return false;
      const attack = m.table[idx].attack;
      const beat = m.playerHand.filter((c) => foolCanBeatCard(c, attack, foolMatchTrump(m)))
        .sort((a, b) => foolCardStrength(a, foolMatchTrump(m)) - foolCardStrength(b, foolMatchTrump(m)))[0];
      if (beat) return this._foolPerformBeat(m, beat.id, now);
      return this._foolPerformTake(m, now);
    }
    foolTick(now = nowMs()) {
      const m = this.state.foolMatch;
      if (!m || m.finished) return false;
      let changed = false;
      if (!m.turnIsPlayer && m.aiActionAt && now >= m.aiActionAt) {
        changed = this._foolAIStep(m, now);
      } else if (m.turnIsPlayer && m.turnDeadline && now >= m.turnDeadline) {
        changed = this._foolAutoPlayerStep(m, now);
      }
      if (changed) {
        m.lastEventSeq = (m.lastEventSeq || 0) + 1;
        m.lastEventAt = now;
        this.save();
      }
      return changed;
    }

    // ---------- Перерождение и сброс ----------
    rebirth() {
      const earned = this.sealsForRebirth();
      if (earned <= 0) return 0;
      const s = this.state;
      s.seals += earned;
      s.rebirths += 1;
      this.beyondAddAttention(15.0);
      s.influence = this.startCapital;
      s.followers = 0;
      s.levels = {};
      s.upgradeCooldowns = {};
      s.ritualEnds = {};
      s.cooldownEnds = {};
      s.ownedCountries = [];
      s.branches = {};
      s.branchStructureLevels = {};
      s.branchStructureEnds = {};
      s.sphereSegments = {};
      s.dossierAgents = {};
      s.orderLevels = {};
      s.legatesHired = 0;
      s.legateCountries = [];
      s.legateNextAt = {};
      s.missions = [];
      s.missionCompletedCountries = [];
      s.runInfluence = 0;
      s.acolytes = 0;
      s.mediaLevels = {};
      s.starLevels = {};
      s.heresyCases = [];
      s.heresyPenalties = {};
      s.sectPeople = [];
      s.sectAssignments = [];
      s.festivalCelebratedDay = null;
      s.templeShields = 0;
      s.templeRaidPenaltyEnds = 0;
      s.sectCurses = {};
      s.nextSectLeaveAt = nowMs() + Math.floor(rand(300, 600)) * 1000;
      s.rewardTapBoostEnds = 0;
      s.rewardIncomeBoostEnds = 0;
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
      this.state.chronicle = [];
      this.state.claimedAchievements = [];
      this.state.claimedAchievementCategoryRewards = [];
      this.state.achievementCounters = {};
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
      if (id === 'frostObelisk') return this.capturedCountryCount >= 3 || s.collectedRelics.length >= 4;
      if (id === 'goldenHorde') return s.finaleUnlocked || this.capturedCountryCount >= 6;
      if (id === 'bloodMoon') return s.ownedCountries.length >= 5 || s.totalInfluence >= 5000000;
      if (id === 'emberForge') return this.cathedralBuiltCount >= 1 || s.collectedRelics.length >= 6;
      if (id === 'abyssVoid') return s.totalInfluence >= 50000000;
      if (id === 'plagueGarden') return s.sectPeople.length >= 8 || s.totalInfluence >= 20000000;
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
    interfaceSettings() {
      return {
        scale: clamp(Number.isFinite(Number(this.state.uiScale)) ? Number(this.state.uiScale) : 1, 0.85, 1.30),
        compact: !!this.state.compactUI,
      };
    }
    setInterfaceScale(value) {
      this.state.uiScale = clamp(Number(value) || 1, 0.85, 1.30);
      this.save();
      return true;
    }
    setCompactUI(value) {
      this.state.compactUI = !!value;
      this.save();
      return true;
    }
    resetInterfaceScale() {
      this.state.uiScale = 1;
      this.save();
      return true;
    }
    appearanceSettings() {
      const a = this.state.appearance || {};
      const unit = (v, fallback) => clamp(Number.isFinite(Number(v)) ? Number(v) : fallback, 0, 1);
      return {
        backgroundAnimations: unit(a.backgroundAnimations, 0),
        particles: unit(a.particles, 0),
        cardSpeed: unit(a.cardSpeed, 0.5),
        buttonGlow: !!a.buttonGlow,
        borderGlow: !!a.borderGlow,
        crtEffect: !!a.crtEffect,
        reduceMotion: !!a.reduceMotion,
      };
    }
    setAppearance(key, value) {
      if (!this.state.appearance || typeof this.state.appearance !== 'object') {
        this.state.appearance = this.appearanceSettings();
      }
      if (['backgroundAnimations', 'particles', 'cardSpeed'].includes(key)) {
        this.state.appearance[key] = clamp(Number(value) || 0, 0, 1);
      } else if (['buttonGlow', 'borderGlow', 'crtEffect', 'reduceMotion'].includes(key)) {
        this.state.appearance[key] = !!value;
      } else {
        return false;
      }
      this.save();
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
