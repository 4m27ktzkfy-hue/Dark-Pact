/* Dark Pact — пиксельные персонажи, нарисованные кодом (как на iOS) */
(function (root) {
  const P = {
    ink: '#09060d', shadow: '#110b16',
    robeDark: '#1b1724', robeMid: '#2b2638', robeLight: '#403852',
    crimsonDark: '#57121c', crimson: '#a11c26', crimsonHi: '#d93b33',
    bone: '#e7dbc2', boneShade: '#ab9e8a',
    skin: '#d6a682', skinShade: '#9e735c',
    pale: '#e0d1c4', paleShade: '#a89494',
    gold: '#d19c3d', goldHi: '#f5d173',
    steel: '#8c8a99', steelDark: '#4d475c',
    flame: '#ed8c2e', flameHi: '#ffd661',
    brown: '#694a38', brownHi: '#997352',
    zombie: '#879c80', zombieShade: '#5c6e5c', zombieRobe: '#363833',
    abyss: '#545e4f', abyssShade: '#333b33',
    goat: '#756959', goatShade: '#4d453b',
    hair: '#1f1a26', wing: '#2b1f33',
    demon: '#b32e26', demonDark: '#73171a', demonHi: '#e04f3d',
  };

  function drawRobeBase(px, robe, shade, hi) {
    px(5, 8, 10, 2, P.ink); px(4, 10, 12, 7, P.ink); px(3, 17, 14, 4, P.ink);
    px(6, 8, 8, 2, robe); px(5, 10, 10, 7, robe); px(4, 17, 12, 4, robe);
    px(5, 10, 1, 7, shade); px(14, 10, 1, 7, shade);
    px(4, 17, 1, 4, shade); px(15, 17, 1, 4, shade);
    px(9, 12, 1, 7, shade);
    px(7, 11, 1, 6, hi); px(12, 11, 1, 4, hi);
    px(4, 20, 12, 1, shade);
    px(6, 21, 3, 3, P.ink); px(11, 21, 3, 3, P.ink);
    px(7, 21, 1, 3, shade); px(12, 21, 1, 3, shade);
  }

  function drawSleeves(px, robe, hand, handShade) {
    px(1, 11, 3, 5, P.ink); px(16, 11, 3, 5, P.ink);
    px(2, 11, 1, 4, robe); px(17, 11, 1, 4, robe);
    px(2, 16, 2, 2, P.ink); px(16, 16, 2, 2, P.ink);
    px(2, 16, 1, 1, hand); px(17, 16, 1, 1, hand);
    px(2, 17, 1, 1, handShade); px(17, 17, 1, 1, handShade);
  }

  function drawHood(px, robe, shade, hi) {
    px(6, 1, 8, 1, P.ink); px(5, 2, 10, 1, P.ink);
    px(4, 3, 12, 2, P.ink); px(4, 5, 12, 3, P.ink);
    px(7, 2, 6, 1, robe); px(6, 3, 8, 1, robe); px(5, 4, 10, 4, robe);
    px(5, 4, 1, 4, shade); px(14, 4, 1, 4, shade);
    px(6, 2, 2, 1, hi); px(6, 4, 1, 2, hi);
    px(7, 5, 6, 3, P.shadow);
  }

  function drawFace(px) {
    px(7, 6, 6, 1, P.skin); px(8, 6, 1, 1, P.ink); px(11, 6, 1, 1, P.ink);
    px(7, 7, 6, 1, P.skinShade); px(9, 7, 2, 1, P.shadow);
  }

  function drawSkullFace(px) {
    px(7, 5, 6, 1, P.bone); px(7, 6, 6, 1, P.bone);
    px(8, 6, 1, 1, P.ink); px(11, 6, 1, 1, P.ink);
    px(7, 7, 6, 1, P.boneShade); px(9, 7, 2, 1, P.ink);
    px(8, 7, 1, 1, P.bone); px(11, 7, 1, 1, P.bone);
  }

  function drawSigil(px, color, hi, dark) {
    px(8, 11, 4, 1, color); px(7, 12, 6, 2, color); px(8, 14, 4, 1, color);
    px(9, 12, 2, 2, dark); px(9, 12, 1, 1, hi); px(10, 13, 1, 1, hi);
  }

  function drawCross(px, color, hi) {
    px(9, 10, 2, 6, color); px(7, 12, 6, 2, color);
    px(9, 10, 1, 5, hi); px(7, 12, 3, 1, hi);
  }

  const drawers = {
    cultist(px) {
      drawRobeBase(px, P.robeMid, P.robeDark, P.robeLight);
      drawSleeves(px, P.robeMid, P.skin, P.skinShade);
      drawHood(px, P.robeMid, P.robeDark, P.robeLight);
      drawFace(px);
      drawSigil(px, P.crimson, P.crimsonHi, P.crimsonDark);
      px(4, 19, 12, 1, P.robeDark);
    },
    priest(px) {
      drawRobeBase(px, P.crimson, P.crimsonDark, P.crimsonHi);
      drawSleeves(px, P.crimson, P.skin, P.skinShade);
      drawHood(px, P.crimson, P.crimsonDark, P.crimsonHi);
      drawFace(px);
      drawCross(px, P.gold, P.goldHi);
      px(4, 20, 12, 1, P.gold);
    },
    skullCultist(px) {
      drawRobeBase(px, P.robeMid, P.robeDark, P.robeLight);
      drawSleeves(px, P.robeMid, P.bone, P.boneShade);
      drawHood(px, P.robeMid, P.robeDark, P.robeLight);
      drawSkullFace(px);
      drawCross(px, P.crimson, P.crimsonHi);
    },
    bishop(px) {
      drawRobeBase(px, P.crimson, P.crimsonDark, P.crimsonHi);
      drawSleeves(px, P.crimson, P.skin, P.skinShade);
      drawHood(px, P.crimson, P.crimsonDark, P.crimsonHi);
      drawFace(px);
      px(6, 0, 8, 1, P.ink); px(5, 1, 10, 4, P.ink);
      px(7, 1, 6, 1, P.gold); px(6, 2, 8, 3, P.gold);
      px(7, 2, 1, 2, P.goldHi); px(12, 2, 1, 2, P.crimsonDark);
      px(9, 1, 2, 3, P.crimson); px(8, 2, 4, 1, P.goldHi);
      px(9, 1, 2, 1, P.goldHi); px(9, 3, 2, 1, P.goldHi);
      px(7, 17, 2, 4, P.gold); px(11, 17, 2, 4, P.gold);
      px(7, 17, 1, 4, P.goldHi); px(11, 17, 1, 4, P.goldHi);
      px(4, 20, 12, 1, P.gold);
      drawCross(px, P.gold, P.goldHi);
    },
    goatBishop(px) {
      drawRobeBase(px, P.robeDark, P.shadow, P.robeMid);
      drawSleeves(px, P.robeDark, P.boneShade, P.bone);
      px(7, 9, 2, 11, P.crimson); px(11, 9, 2, 11, P.crimson);
      px(7, 9, 1, 11, P.crimsonHi); px(11, 9, 1, 11, P.crimsonHi);
      px(4, 20, 12, 1, P.crimsonDark);
      const both = (x, y, w, h, c) => { px(x, y, w, h, c); px(20 - x - w, y, w, h, c); };
      both(5, 0, 4, 1, P.ink); both(3, 1, 4, 1, P.ink); both(2, 2, 3, 2, P.ink);
      both(3, 4, 3, 1, P.ink); both(5, 5, 2, 1, P.ink);
      both(6, 1, 2, 1, P.brown); both(4, 2, 2, 1, P.brown); both(3, 3, 2, 2, P.brown);
      both(4, 4, 1, 1, P.brown); both(6, 5, 1, 1, P.brown);
      px(6, 2, 8, 1, P.ink); px(5, 3, 10, 5, P.ink); px(6, 8, 8, 2, P.ink);
      px(7, 3, 6, 1, P.goat); px(6, 4, 8, 3, P.goat);
      px(7, 7, 6, 1, P.goatShade); px(8, 8, 4, 2, P.goatShade);
      px(6, 5, 2, 1, P.crimsonHi); px(12, 5, 2, 1, P.crimsonHi);
      px(6, 5, 1, 1, P.ink); px(13, 5, 1, 1, P.ink);
      px(9, 8, 2, 1, P.ink); px(9, 9, 2, 1, P.shadow);
      drawSigil(px, P.gold, P.goldHi, P.shadow);
    },
    vampire(px) {
      const both = (x, y, w, h, c) => { px(x, y, w, h, c); px(20 - x - w, y, w, h, c); };
      drawRobeBase(px, P.robeDark, P.ink, P.robeMid);
      drawSleeves(px, P.robeDark, P.pale, P.paleShade);
      both(5, 10, 1, 8, P.crimson);
      both(3, 5, 3, 5, P.ink); both(4, 6, 2, 4, P.crimsonDark); both(4, 6, 1, 4, P.crimson);
      px(5, 1, 10, 1, P.ink); px(4, 2, 12, 2, P.ink);
      px(6, 2, 8, 1, P.hair); px(5, 3, 10, 1, P.hair);
      px(5, 4, 2, 3, P.hair); px(13, 4, 2, 3, P.hair);
      px(7, 3, 6, 1, P.pale); px(9, 3, 2, 1, P.hair);
      px(7, 4, 6, 1, P.pale); px(8, 4, 1, 1, P.crimsonHi); px(11, 4, 1, 1, P.crimsonHi);
      px(7, 5, 6, 1, P.pale); px(8, 5, 1, 1, P.ink); px(11, 5, 1, 1, P.ink);
      px(7, 6, 6, 1, P.paleShade); px(9, 6, 2, 1, P.crimsonDark);
      px(8, 6, 1, 1, P.bone); px(11, 6, 1, 1, P.bone);
      px(7, 7, 6, 1, P.paleShade);
      drawSigil(px, P.crimson, P.crimsonHi, P.crimsonDark);
    },
    zombie(px) {
      drawRobeBase(px, P.zombieRobe, P.shadow, P.zombieShade);
      drawSleeves(px, P.zombieRobe, P.zombie, P.zombieShade);
      px(6, 2, 8, 1, P.ink); px(5, 3, 10, 5, P.ink); px(6, 8, 8, 1, P.ink);
      px(7, 3, 6, 1, P.zombie); px(6, 4, 8, 3, P.zombie);
      px(7, 7, 6, 1, P.zombieShade); px(7, 3, 3, 1, P.zombieShade);
      px(7, 5, 2, 1, P.ink); px(11, 5, 2, 1, P.ink); px(7, 5, 1, 1, P.flameHi);
      px(8, 7, 4, 1, P.ink); px(9, 7, 1, 1, P.bone); px(11, 7, 1, 1, P.bone);
      px(6, 11, 2, 1, P.shadow); px(12, 13, 2, 2, P.shadow);
      px(7, 18, 3, 1, P.zombieShade); px(12, 11, 1, 3, P.shadow);
      px(4, 19, 2, 1, P.shadow);
    },
    snakeWoman(px) {
      const both = (x, y, w, h, c) => { px(x, y, w, h, c); px(20 - x - w, y, w, h, c); };
      px(4, 1, 12, 1, P.ink); px(3, 2, 14, 5, P.ink);
      px(5, 2, 10, 1, P.hair); px(4, 3, 2, 8, P.hair); px(14, 3, 2, 8, P.hair);
      px(6, 7, 8, 8, P.ink); px(7, 8, 6, 6, P.pale);
      px(7, 8, 1, 5, P.paleShade); px(12, 8, 1, 5, P.paleShade);
      both(2, 8, 3, 7, P.ink); both(3, 9, 1, 5, P.pale); both(3, 14, 1, 1, P.paleShade);
      px(6, 12, 8, 2, P.crimsonDark); px(7, 12, 6, 1, P.crimson);
      px(7, 8, 6, 1, P.gold); px(9, 9, 2, 1, P.goldHi);
      px(5, 2, 10, 1, P.ink); px(4, 3, 12, 4, P.ink);
      px(5, 3, 10, 1, P.hair); px(5, 4, 2, 4, P.hair); px(13, 4, 2, 4, P.hair);
      px(7, 4, 6, 3, P.pale); px(8, 5, 1, 1, P.crimsonHi); px(11, 5, 1, 1, P.crimsonHi);
      px(9, 6, 2, 1, P.crimsonDark);
      both(6, 0, 2, 1, P.ink); both(5, 1, 2, 1, P.boneShade);
      px(5, 15, 10, 2, P.ink); px(4, 17, 12, 2, P.ink);
      px(3, 19, 7, 2, P.ink); px(8, 20, 9, 4, P.ink);
      px(6, 15, 8, 1, P.crimsonDark); px(5, 17, 10, 2, P.crimsonDark);
      px(6, 18, 8, 1, P.crimson); px(4, 19, 5, 2, P.crimson);
      px(5, 20, 3, 1, P.crimsonHi); px(9, 20, 7, 3, P.crimsonDark);
      px(10, 21, 5, 1, P.crimson); px(11, 22, 3, 1, P.crimsonHi);
      px(4, 21, 2, 1, P.crimsonDark);
    },
  };

  function draw(ctx, kind, width, height) {
    const fn = drawers[kind] || drawers.cultist;
    const cols = 20;
    const rows = 24;
    const cell = Math.min(width / cols, height / rows);
    const ox = (width - cell * cols) / 2;
    const oy = (height - cell * rows) / 2;
    ctx.clearRect(0, 0, width, height);
    const px = (x, y, w, h, color) => {
      ctx.fillStyle = color;
      ctx.fillRect(Math.round(ox + x * cell), Math.round(oy + y * cell),
        Math.ceil(w * cell), Math.ceil(h * cell));
    };
    fn(px);
  }

  function hashString(s) {
    let h = 7;
    for (let i = 0; i < s.length; i++) h = ((h * 31) + s.charCodeAt(i)) & 0x7fffffff;
    return h;
  }

  function sectKind(name) {
    const h = hashString(String(name || ''));
    switch (h % 12) {
      case 0: return 'zombie';
      case 1: return 'snakeWoman';
      case 2: return 'skullCultist';
      case 3: return 'skullCultist';
      case 4: return 'priest';
      case 5: return 'bishop';
      case 6: return 'goatBishop';
      case 7: return 'vampire';
      default: return 'cultist';
    }
  }

  function foolKind(id) {
    switch (id) {
      case 'widow': return 'vampire';
      case 'prov': return 'bishop';
      case 'jester': return 'skullCultist';
      case 'luka': return 'cultist';
      case 'mora': return 'snakeWoman';
      case 'kuzya': return 'zombie';
      default: return 'cultist';
    }
  }

  root.DPCharacters = { colors: P, draw, sectKind, foolKind };
})(window);
