/* Dark Pact — пиксельные иконки и тематические мотивы для Windows-порта */
(function () {
  'use strict';

  const BITMAPS = {
    flame: ["....#....","...##a...","..#o##a..",".#oo###..",".#o####r.","#oo####r.","#o#####r.",".#####rr.","..###rr.."],
    skull: ["..#####..",".#######.",".#xx#xx#.",".#xx#xx#.",".###x###.","..#####..","..#x#x#..","..#.#.#..","........."],
    hornedSkull: ["#.........#","##.......##",".##.....##.","..#######..",".#########.",".#xx###xx#.",".#xx#o#xx#.",".###ooo###.","..#######..","...##.##...","....#.#...."],
    crown: ["#...#...#","#...#...#","##..#..##","###.#.###","#########","#a#####a#","#########",".#######.","........."],
    eye: ["...#####...",".##.....##.","#...aaa...#","#..aa#aa..#","#..aa#aa..#","#...aaa...#",".##.....##.","...#####...","..........."],
    book: [".#######.","#oooooo##","#o#####o#","#o#aaa#o#","#o#####o#","#o#####o#","#oooooo##",".#######.","....r...."],
    dagger: ["....#....","....#....","....#....","...###...","...###...","...###...","....#....","....r....","....r....","...rrr...","....r...."],
    cultist: ["...###...","..#####..","..#+++#..","..#+#+#..","..#####..",".#######.","##oo#oo##","#o##r##o#","#o#####o#",".#######.","..##.##.."],
    chalice: ["#########","#ooooooo#",".#ooooo#.","..#####..","....#....","....#....","...###...","..#####..","........."],
    altar: ["..r.r.r..",".#######.","#ooooooo#","#########","#a#a#a#a#","#########","#.......#","#########","........."],
    chain: ["......###",".....##o#","....##o#.","...##o#..","..#o##...",".#o##....","#o##.....","###......","........."],
    drop: ["....#....","...#o#...","...#o#...","..##o##..",".##oo###.","#ooo####.","#o######.",".#######.","..#####.."],
    church: ["....#....","...###...","..#.#.#..",".#######.","##ooooo##","#o##r##o#","#o##r##o#","#########","#########"],
    banner: ["...###...","..#o#o#..","..#o#o#..","..#o#o#..","..#aaa#..","..#o#o#..","..#####..","...#.#...","...#.#...","..##.##..","........."],
    gate: ["..#####..",".##...##.","##..#..##","#...#...#","#...#...#","#...#...#","#..#a#..#","#########","#########"],
    cauldron: ["..#.#.#..",".#######.","#ooooooo#","#o#a#a#o#","##aaaaa##",".#######.","..#.#.#..",".#######.","........."],
    hands: ["#.......#","##.....##","#o#...#o#","#o#...#o#","#oo###oo#","#ooooooo#",".#######.","..#####..","........."],
    coin: ["....#....","..#####..",".#..#..#.","#...#....","..#####..","....#...#",".#..#..#.","..#####..","....#...."],
    globe: ["..#####..",".##o#oo#.","#o#o#o#o#","#oo#oo#o#","#o#o#o#o#","#oo#oo#o#",".##o#oo#.","..#####..","........."],
    hammer: [".#######.","#ooooooo#","##.....##","..##.##..","...###...","....#....","....#....","....#....","........."],
    shield: ["#########","#########","##ooooo##","##o###o##",".##ooo##.",".##ooo##.","..#####..","...###...","....#...."],
    lock: ["..#####..",".##...##.",".#.....#.","#########","#ooooooo#","#ooo#ooo#","#ooo#ooo#","#########","........."],
    moon: ["...####..","..#ooo#..",".#oo##...","#ooo#....","#ooo#....","#ooo#....",".#oo##...","..#ooo#..","...####.."],
    sun: ["....#....",".#..#..#.","..#####..",".##ooo##.","#oo#a#oo#",".##ooo##.","..#####..",".#..#..#.","....#...."],
    leaf: ["......###","....##o##","...##oo#.","..##oo#..",".##oo#...","##oo#....","#oo#.....","##.......","#........"],
    snowflake: ["....#....",".#..#..#.","..#.#.#..","...#.#...","####a####","...#.#...","..#.#.#..",".#..#..#.","....#...."],
    bolt: ["....###..","...###...","..###....",".#######.","....###..","...###...","..###....",".###.....","##......."],
    scroll: [".#######.","#o#aaa#o#","#o#####o#","#o#aaa#o#","#o#####o#","#o#aaa#o#","#o#####o#",".#######.","........."],
    envelope: ["#########","##ooooo##","#o##o##o#","#oo###oo#","#o#####o#","#ooooooo#","#########",".........","........."],
    star: ["....#....","...###...","#########",".#######.","..#####..",".###.###.","###...###","#.......#","........."],
    infinity: ["..##...##..",".#oo#.#oo#.","#o#o#o#o#o#","#o##o#o##o#","#o#o#o#o#o#",".#oo#.#oo#.","..##...##..","...........","..........."],
    serpent: ["...####..","..#ooo#..",".#o##o#..",".#o#.#o#.","..#o##o#.","...#oo#..","..#o##...",".#o#.....",".##......"],
  };

  const EMOJI = {
    '🔥': 'flame', '♨': 'flame', '🕯': 'flame', '🕯️': 'flame',
    '💀': 'skull', '☠': 'skull', '☠️': 'skull',
    '👥': 'cultist', '👤': 'cultist', '🧍': 'cultist', '🐈': 'cultist', '🐈‍⬛': 'cultist', '🕴': 'cultist', '🧙': 'cultist',
    '🌙': 'moon', '🌫': 'moon', '🌫️': 'moon', '☁': 'moon',
    '❄': 'snowflake', '❄️': 'snowflake',
    '🌿': 'leaf', '🌳': 'leaf', '🍃': 'leaf', '🌱': 'leaf',
    '🩸': 'drop', '💧': 'drop', '🌊': 'drop', '💦': 'drop',
    '🗺': 'globe', '🗺️': 'globe', '🌐': 'globe',
    '🛡': 'shield', '🛡️': 'shield',
    '⚙': 'altar', '⚙️': 'altar', '⛩': 'gate', '🚪': 'gate',
    '👑': 'crown', '🏆': 'crown',
    '📅': 'scroll', '📜': 'scroll', '📄': 'scroll', '📰': 'scroll', '📊': 'scroll', '📺': 'scroll', '📻': 'scroll', '📱': 'scroll', '🎤': 'scroll', '🎭': 'scroll', '🎙': 'scroll', '📣': 'scroll', '🛰': 'scroll', '🛰️': 'scroll', '✈': 'scroll', '✈️': 'scroll', '▶': 'scroll', '▶️': 'scroll', '📈': 'scroll',
    '📦': 'altar', '🎁': 'altar', '🗃': 'altar', '🛒': 'altar',
    '💎': 'star', '🌟': 'star', '⭐': 'star', '✨': 'star',
    '⛧': 'pentagram', '✦': 'pentagram', '🔺': 'pentagram', '🔻': 'pentagram', '🔄': 'pentagram', '🎨': 'pentagram',
    '🔨': 'hammer', '⚒': 'hammer',
    '💰': 'coin', '💵': 'coin', '💼': 'coin', '🪙': 'coin', '％': 'coin', '%': 'coin',
    '⚖': 'chain', '⚖️': 'chain', '🔗': 'chain', '⛓': 'chain', '⛓️': 'chain', '📿': 'chain',
    '🔎': 'eye', '👁': 'eye', '👁️': 'eye', '🔍': 'eye',
    '⛪': 'church', '✝': 'church', '✝️': 'church',
    '🗡': 'dagger', '🗡️': 'dagger', '⚔': 'dagger', '⚔️': 'dagger',
    '🔒': 'lock', '🔓': 'lock', '🗝': 'lock', '🔑': 'lock',
    '🍷': 'chalice', '🏺': 'chalice', '⚗': 'cauldron', '🧪': 'cauldron',
    '☀': 'sun', '☀️': 'sun', '🌞': 'sun', '🌅': 'sun',
    '📖': 'book', '📚': 'book', '📕': 'book', '📘': 'book',
    '✉': 'envelope', '✉️': 'envelope', '📩': 'envelope',
    '🦇': 'serpent', '🐍': 'serpent', '🕸': 'chain',
  };

  const THEME_MOTIF = {
    crimsonPact: 'pentagram',
    ashBone: 'hornedSkull',
    venomSilk: 'serpent',
    frostObelisk: 'snowflake',
    goldenHorde: 'crown',
    bloodMoon: 'moon',
    emberForge: 'flame',
    abyssVoid: 'eye',
    plagueGarden: 'leaf',
    sunkenTemple: 'drop',
  };

  const DEFAULT_PALETTE = { bg: '#08050d', panel: '#160c21', panelHi: '#241534', purple: '#57247a', red: '#c71629', redBright: '#fa4538', amber: '#faad2e', amberHi: '#ffdb7a', bone: '#f2e6d1', dim: '#9c8bab', glow: '#f23d33' };
  let currentPalette = DEFAULT_PALETTE;
  let currentTheme = 'crimsonPact';
  let pentagramCache = null;

  function via(p) { return p || currentPalette || DEFAULT_PALETTE; }

  function pentagramBitmap() {
    if (pentagramCache) return pentagramCache;
    const n = 11;
    const grid = Array.from({ length: n }, () => Array.from({ length: n }, () => '.'));
    const cx = 5, cy = 5, r = 4.5;
    const plot = (x, y) => {
      const ix = Math.round(x), iy = Math.round(y);
      if (ix >= 0 && ix < n && iy >= 0 && iy < n) grid[iy][ix] = '#';
    };
    for (let i = 0; i < 140; i++) {
      const a = i / 140 * Math.PI * 2;
      plot(cx + Math.cos(a) * r, cy + Math.sin(a) * r);
    }
    const pts = [];
    for (let i = 0; i < 5; i++) {
      const a = -Math.PI / 2 + i * 4 * Math.PI / 5;
      pts.push([cx + Math.cos(a) * r, cy + Math.sin(a) * r]);
    }
    for (let i = 0; i < 5; i++) {
      const a = pts[i], b = pts[(i + 1) % 5];
      for (let s = 0; s <= 48; s++) {
        const k = s / 48;
        plot(a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k);
      }
    }
    pentagramCache = grid.map((row) => row.join(''));
    return pentagramCache;
  }

  function motifName(themeId) { return THEME_MOTIF[themeId] || 'pentagram'; }

  function bitmap(name) {
    if (!name) return null;
    let key = name;
    if (key === 'pentagram') key = motifName(currentTheme);
    if (key === 'pentagram' || key === 'motif') return pentagramBitmap();
    if (BITMAPS[key]) return BITMAPS[key];
    const alias = {
      'flame.fill': 'flame', 'skull.fill': 'skull', 'crown.fill': 'crown', 'eye.fill': 'eye',
      'book.fill': 'book', 'drop.fill': 'drop', 'shield.fill': 'shield', 'lock.fill': 'lock',
      'building.columns.fill': 'church', 'sparkles': 'pentagram', 'sparkle': 'pentagram',
      'person.fill': 'cultist', 'person.2.fill': 'cultist', 'person.3.fill': 'cultist',
      'moon.fill': 'moon', 'moon.stars.fill': 'moon', 'star.fill': 'star',
      'dollarsign.circle.fill': 'coin', 'map.fill': 'globe', 'scroll.fill': 'scroll',
      'shippingbox.fill': 'altar', 'seal.fill': 'pentagram', 'checkmark.seal.fill': 'pentagram',
      'circle.circle.fill': 'pentagram', 'arrow.triangle.2.circlepath': 'pentagram',
      'hammer.fill': 'hammer', 'bolt.fill': 'bolt', 'leaf.fill': 'leaf', 'sun.max.fill': 'sun',
    };
    if (alias[name]) {
      let k = alias[name];
      if (k === 'pentagram') return pentagramBitmap();
      return BITMAPS[k] || null;
    }
    return null;
  }

  function colorFor(ch, p) {
    switch (ch) {
      case '#': return { color: p.amberHi, op: 1 };
      case 'o': return { color: p.amberHi, op: 0.55 };
      case '+': return { color: p.bone, op: 0.9 };
      case 'r': return { color: p.redBright, op: 1 };
      case 'a': return { color: p.amber, op: 1 };
      case 'x': return { color: '#000000', op: 0.72 };
      case 'b': return { color: p.bone, op: 1 };
      default: return null;
    }
  }

  function svgHtml(name, size, color, palette) {
    const rows = bitmap(name);
    const p = via(palette);
    const s = Math.max(8, Math.round(size || 18));
    if (!rows) return '';
    const cols = Math.max(...rows.map((r) => r.length));
    const rects = [];
    for (let y = 0; y < rows.length; y++) {
      const row = rows[y];
      for (let x = 0; x < row.length; x++) {
        let ch = row[x];
        if (ch === '.') continue;
        if (ch === '#' && color) {
          rects.push('<rect x="' + x + '" y="' + y + '" width="1" height="1" fill="' + color + '"/>');
          continue;
        }
        const c = colorFor(ch, p);
        if (!c) continue;
        rects.push('<rect x="' + x + '" y="' + y + '" width="1" height="1" fill="' + c.color + '"' + (c.op < 1 ? ' fill-opacity="' + c.op + '"' : '') + '/>');
      }
    }
    return '<span class="pxg" style="width:' + s + 'px;height:' + s + 'px">' +
      '<svg viewBox="0 0 ' + cols + ' ' + rows.length + '" width="' + s + '" height="' + s + '" shape-rendering="crispEdges" aria-hidden="true">' +
      rects.join('') + '</svg></span>';
  }

  function html(icon, size, color) {
    if (!icon) return '';
    if (BITMAPS[icon] || icon === 'pentagram' || THEME_MOTIF[icon]) {
      const svg = svgHtml(icon, size, color);
      if (svg) return svg;
    }
    if (EMOJI[icon]) {
      const svg = svgHtml(EMOJI[icon], size, color);
      if (svg) return svg;
    }
    return '<span class="emoji-px">' + String(icon) + '</span>';
  }

  const EMOJI_KEYS = Object.keys(EMOJI).sort((a, b) => b.length - a.length);
  function escapeRegExp(str) { return str.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'); }
  const EMOJI_RE = new RegExp(EMOJI_KEYS.map(escapeRegExp).join('|'), 'g');

  function hydrate(root) {
    if (!root || typeof document === 'undefined') return;
    if (!document.createTreeWalker) return;
    const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, null);
    const nodes = [];
    while (walker.nextNode()) nodes.push(walker.currentNode);
    for (const node of nodes) {
      const parent = node.parentNode;
      if (!parent) continue;
      const tag = parent.nodeName ? parent.nodeName.toUpperCase() : '';
      if (tag === 'SCRIPT' || tag === 'STYLE' || tag === 'CANVAS' || tag === 'OPTION') continue;
      if (parent.closest && parent.closest('svg')) continue;
      const text = node.nodeValue || '';
      if (!text) continue;
      EMOJI_RE.lastIndex = 0;
      if (!EMOJI_RE.test(text)) { EMOJI_RE.lastIndex = 0; continue; }
      EMOJI_RE.lastIndex = 0;
      const frag = document.createDocumentFragment();
      let last = 0;
      let m;
      while ((m = EMOJI_RE.exec(text))) {
        if (m.index > last) frag.appendChild(document.createTextNode(text.slice(last, m.index)));
        const span = document.createElement('span');
        span.className = 'emoji-px';
        span.innerHTML = html(EMOJI[m[0]], 16);
        frag.appendChild(span);
        last = m.index + m[0].length;
      }
      if (last < text.length) frag.appendChild(document.createTextNode(text.slice(last)));
      parent.replaceChild(frag, node);
    }
  }

  function setPalette(palette, themeId) {
    if (palette) currentPalette = palette;
    if (themeId) currentTheme = themeId;
  }

  window.DPPixel = {
    svg: svgHtml,
    html,
    hydrate,
    bitmap,
    motifName,
    setPalette,
    emojiMap: EMOJI,
  };
})();
