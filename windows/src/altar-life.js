/* Dark Pact — живая сцена вокруг алтаря: украшения, жители, частицы и вспышка тапа (Windows-порт) */
(function (root) {
  'use strict';

  const COLS = 27;
  const ROWS = 26;
  const CELL = 10;

  function rnd(i, salt) {
    const v = Math.sin(i * 12.9898 + salt * 78.233) * 43758.5453;
    return v - Math.floor(v);
  }

  function wrap(v, total) {
    if (!(total > 0)) return 0;
    const m = v % total;
    return m < 0 ? m + total : m;
  }

  const THEME_LIFE = {
    crimsonPact: { motif: 'candles', particle: 'drops', residentTint: 'red' },
    ashBone: { motif: 'bones', particle: 'snow', residentTint: 'bone' },
    venomSilk: { motif: 'vines', particle: 'pollen', residentTint: 'leaf' },
    frostObelisk: { motif: 'ice', particle: 'snow', residentTint: 'ice' },
    goldenHorde: { motif: 'banners', particle: 'dust', residentTint: 'gold' },
    bloodMoon: { motif: 'crescents', particle: 'motes', residentTint: 'moon' },
    emberForge: { motif: 'forge', particle: 'embers', residentTint: 'ember' },
    abyssVoid: { motif: 'tentacles', particle: 'abyss', residentTint: 'abyss' },
    plagueGarden: { motif: 'garden', particle: 'garden', residentTint: 'leaf' },
    sunkenTemple: { motif: 'coral', particle: 'bubbles', residentTint: 'tide' },
  };

  function tintColor(p, kind) {
    switch (kind) {
      case 'red': return p.redBright;
      case 'leaf': return '#7fd25c';
      case 'ice': return '#bfeaff';
      case 'gold': return p.amberHi;
      case 'moon': return '#ffd8ec';
      case 'ember': return p.amber;
      case 'abyss': return '#c98bff';
      case 'tide': return '#7fe4ea';
      default: return p.bone;
    }
  }

  function draw(ctx, themeId, p, t, tapAge) {
    if (!ctx) return;
    const meta = THEME_LIFE[themeId] || THEME_LIFE.crimsonPact;
    const W = COLS * CELL;
    const H = ROWS * CELL;
    const time = typeof t === 'number' ? t : 0;
    const px = (x, y, w, h, color) => {
      if (!color) return;
      ctx.fillStyle = color;
      ctx.fillRect(Math.round(x * CELL), Math.round(y * CELL), Math.max(1, Math.round(w * CELL)), Math.max(1, Math.round(h * CELL)));
    };

    // ----- Вспышка и разлёт частиц при тапе -----
    if (typeof tapAge === 'number' && tapAge >= 0 && tapAge < 0.85) {
      const k = tapAge / 0.85;
      const alpha = (1 - k) * 0.75;
      const halo = 2.2 + k * 8.2;
      const grad = ctx.createRadialGradient(W / 2, H * 0.55, 4, W / 2, H * 0.55, halo * CELL);
      grad.addColorStop(0, p.amberHi);
      grad.addColorStop(0.45, p.glow);
      grad.addColorStop(1, 'rgba(0,0,0,0)');
      ctx.globalAlpha = alpha;
      ctx.fillStyle = grad;
      ctx.fillRect(0, 0, W, H);
      ctx.globalAlpha = 1;
      for (let i = 0; i < 16; i++) {
        const a = (i / 16) * Math.PI * 2 + rnd(i, 3) * 0.5;
        const dist = 2 + k * (7 + rnd(i, 5) * 5);
        const cx = 13.5 + Math.cos(a) * dist;
        const cy = 13.2 + Math.sin(a) * dist * 0.8;
        px(cx, cy, 0.45, 0.45, i % 2 === 0 ? p.amberHi : p.redBright);
      }
    }

    // ----- Тематический фон: углы и края вокруг алтаря -----
    const motifColor = p.amber;
    const tint = tintColor(p, meta.residentTint);
    const drawCandle = (x, base, phase) => {
      const flick = 0.55 + 0.45 * Math.sin(time * 8 + phase);
      px(x, base - 2.1, 0.85, 2.1, p.bone);
      px(x + 0.25, base - 2.8 - flick * 0.5, 0.55, 0.85 + flick * 0.4, p.amber);
      px(x + 0.4, base - 3.0 - flick * 0.5, 0.24, 0.35, p.amberHi);
      ctx.globalAlpha = 0.16;
      px(x - 0.4, base - 3.4, 1.9, 1.9, p.glow);
      ctx.globalAlpha = 1;
    };
    const drawBanner = (x, y, wid, hei, phase, color) => {
      const sway = Math.sin(time * 1.1 + phase) * 0.35;
      px(x - 0.2, y, wid + 0.4, 0.22, p.purple);
      px(x, y + 0.22, wid, hei - 0.22, color);
      px(x + wid * 0.18, y + 0.5, wid * 0.64, hei * 0.45, p.amber);
      px(x + sway, y + hei - 1.0, wid, 0.5, color);
      px(x + wid * 0.5 - 0.18, y + hei - 0.5, 0.36, 0.5, color);
    };
    const drawSpire = (x, base, h, color) => {
      px(x, base - h, 0.9, h, color);
      px(x - 0.35, base - h * 0.55, 1.6, 0.5, color);
      px(x - 0.2, base - h * 0.82, 1.3, 0.35, color);
    };
    const drawVine = (x, y, dir, phase) => {
      for (let i = 0; i < 5; i++) {
        const sway = Math.sin(time * 1.2 + phase + i * 0.5) * 0.3;
        px(x + dir * (i * 0.55 + sway), y + i * 0.65, 0.42, 0.42, i % 2 === 0 ? '#6fbf58' : p.amber);
      }
    };
    const drawEye = (x, y) => {
      const blink = Math.sin(time * 0.9 + x) > 0.92 ? 0.25 : 1;
      px(x - 0.5, y - 0.22 * blink, 1.0, 0.44 * blink, p.bone);
      px(x - 0.18, y - 0.18 * blink, 0.36, 0.36 * blink, p.redBright);
    };

    switch (meta.motif) {
      case 'candles':
        drawCandle(1.4, 23.5, 0.2); drawCandle(2.6, 24.2, 1.7);
        drawCandle(24.2, 24.2, 2.4); drawCandle(25.4, 23.5, 0.9);
        px(1, 4, 1.1, 3, p.purple); px(24.9, 4, 1.1, 3, p.purple);
        break;
      case 'bones':
        px(1, 23.5, 3, 0.4, p.bone); px(23, 23.5, 3, 0.4, p.bone);
        px(1.4, 22.9, 0.4, 1.3, p.bone); px(3.2, 22.9, 0.4, 1.3, p.bone);
        px(23.4, 22.9, 0.4, 1.3, p.bone); px(25.2, 22.9, 0.4, 1.3, p.bone);
        px(2, 5, 1.5, 1.5, p.dim); px(23.5, 5, 1.5, 1.5, p.dim);
        break;
      case 'vines':
        drawVine(1.2, 5, 1, 0.3); drawVine(1.6, 20, 1, 1.2);
        drawVine(25.4, 5, -1, 0.8); drawVine(25.1, 20, -1, 2.1);
        px(1, 23.8, 25, 0.5, '#273d1e');
        break;
      case 'ice':
        drawSpire(1.2, 24, 4.5, '#9fdcff');
        drawSpire(2.6, 24, 2.8, '#cbefff');
        drawSpire(25.2, 24, 4.2, '#9fdcff');
        drawSpire(23.9, 24, 2.6, '#cbefff');
        px(1, 4.5, 25, 0.25, '#9fdcff');
        for (let i = 0; i < 5; i++) px(3 + i * 5, 4.5, 0.3, 0.8 + (i % 2) * 0.6, '#cbefff');
        break;
      case 'banners':
        drawBanner(1.2, 4.5, 2.4, 6.2, 0.2, p.red);
        drawBanner(23.4, 4.5, 2.4, 6.2, 1.4, p.red);
        px(2.2, 21.5, 0.5, 3.0, p.amber);
        px(2.1, 21.3, 0.7, 0.5, p.amberHi);
        break;
      case 'crescents':
        const crescent = (cx, cy, r) => {
          for (let y = -r; y <= r; y += 0.5) {
            for (let x = -r; x <= r; x += 0.5) {
              const d = Math.hypot(x, y);
              const d2 = Math.hypot(x - 0.7, y - 0.35);
              if (d <= r && d2 > r * 0.78) px(cx + x, cy + y, 0.5, 0.5, p.amberHi);
            }
          }
        };
        crescent(2.2, 5.2, 1.6); crescent(24.8, 5.2, 1.6);
        drawCandle(1.6, 24, 0.4); drawCandle(25.2, 24, 1.7);
        break;
      case 'forge':
        px(1, 22.5, 4, 1.4, p.panelHi); px(1.4, 22.2, 3.2, 0.4, p.amber);
        px(22, 22.5, 4, 1.4, p.panelHi); px(22.4, 22.2, 3.2, 0.4, p.amber);
        for (let i = 0; i < 5; i++) {
          const glow = 0.35 + 0.35 * Math.sin(time * 3 + i);
          ctx.globalAlpha = glow;
          px(1.7 + i * 0.7, 22.3, 0.4, 0.2, p.redBright);
          px(22.7 + i * 0.7, 22.3, 0.4, 0.2, p.redBright);
        }
        ctx.globalAlpha = 1;
        drawSpire(25.3, 7.5, 3.5, p.dim);
        break;
      case 'tentacles':
        for (let i = 0; i < 3; i++) {
          const baseX = 1.2 + i * 0.9;
          const sway = Math.sin(time * 1.3 + i) * 0.45;
          for (let k = 0; k < 4; k++) px(baseX + sway * k * 0.25, 23.5 - k * 0.75, 0.55, 0.55, p.purple);
        }
        for (let i = 0; i < 2; i++) {
          const baseX = 24.4 - i * 0.9;
          const sway = Math.sin(time * 1.2 + i + 2) * 0.45;
          for (let k = 0; k < 4; k++) px(baseX + sway * k * 0.25, 23.5 - k * 0.75, 0.55, 0.55, p.purple);
        }
        drawEye(2.4, 6.0); drawEye(24.6, 6.4);
        break;
      case 'garden':
        for (let i = 0; i < 4; i++) {
          const x = 1.2 + i * 0.9;
          px(x, 22.2, 0.4, 2.3, '#4d7a3c');
          px(x - 0.35, 22.0, 1.1, 0.5, '#8fc85c');
        }
        for (let i = 0; i < 4; i++) {
          const x = 24.6 - i * 0.9;
          px(x, 22.2, 0.4, 2.3, '#4d7a3c');
          px(x - 0.35, 22.0, 1.1, 0.5, '#8fc85c');
        }
        px(2.0, 5.2, 1.3, 0.9, '#b8d95c'); px(23.8, 5.2, 1.3, 0.9, '#b8d95c');
        break;
      case 'coral':
        for (let i = 0; i < 3; i++) {
          const x = 1.2 + i * 1.0;
          const sway = Math.sin(time * 1.4 + i) * 0.3;
          px(x + sway * 0.2, 22.6, 0.4, 2.0, '#4dccd6');
          px(x - 0.4 + sway * 0.2, 22.4, 1.2, 0.4, '#4dccd6');
          px(x - 0.15 + sway * 0.2, 21.9, 0.7, 0.4, p.amberHi);
        }
        for (let i = 0; i < 2; i++) {
          const x = 25.0 - i * 1.0;
          px(x, 22.6, 0.4, 2.0, '#4dccd6');
          px(x - 0.4, 22.4, 1.2, 0.4, '#4dccd6');
        }
        break;
      default:
        break;
    }

    // ----- Местные частицы -----
    const drawLocalParticle = (i, kind) => {
      const phase = rnd(i, 41);
      const span = H + 20;
      const speed = 10 + rnd(i, 42) * 16;
      const xBase = rnd(i, 43) * W;
      const sway = Math.sin(time * (0.6 + rnd(i, 44)) + i) * 10;
      let y, color;
      if (kind === 'snow') {
        y = wrap(time * speed + phase * span, span) - 10;
        color = i % 5 === 0 ? p.amberHi : p.bone;
      } else if (kind === 'embers') {
        y = H + 10 - wrap(time * speed + phase * span, span);
        color = i % 3 === 0 ? p.amberHi : p.redBright;
      } else if (kind === 'bubbles') {
        y = H + 10 - wrap(time * speed * 0.7 + phase * span, span);
        color = p.amberHi;
      } else if (kind === 'pollen' || kind === 'garden') {
        y = wrap(time * speed * 0.5 + phase * span, span) - 10;
        color = i % 2 === 0 ? '#c7db40' : p.amberHi;
      } else if (kind === 'drops') {
        y = wrap(time * speed + phase * span, span) - 10;
        color = i % 3 === 0 ? p.red : p.redBright;
      } else if (kind === 'abyss') {
        y = H + 10 - wrap(time * speed * 0.6 + phase * span, span);
        color = i % 2 === 0 ? '#c98bff' : p.amber;
      } else {
        y = wrap(time * speed * 0.4 + phase * span, span) - 10;
        color = p.amber;
      }
      ctx.globalAlpha = 0.16 + rnd(i, 45) * 0.28;
      const sz = 0.22 + rnd(i, 46) * 0.26;
      px((xBase + sway) / CELL, y / CELL, sz, sz, color);
      ctx.globalAlpha = 1;
    };
    for (let i = 0; i < 18; i++) drawLocalParticle(i, meta.particle);

    // ----- Жители у алтаря -----
    const residents = [
      { lane: 22.6, speed: 0.55, phase: 0.0, side: 0 },
      { lane: 23.8, speed: 0.42, phase: 2.4, side: 1 },
      { lane: 23.1, speed: 0.35, phase: 4.1, side: 0 },
    ];
    const tapActive = typeof tapAge === 'number' && tapAge >= 0 && tapAge < 0.9;
    residents.forEach((r, idx) => {
      // Ходит по нижнему краю слева направо и обратно.
      const span = 18;
      const raw = wrap(time * r.speed + r.phase, span * 2);
      const forward = raw < span;
      const pos = forward ? raw : span * 2 - raw;
      let x = 4.5 + pos;
      let y = r.lane;
      let walking = true;
      let praying = false;
      // Возле алтаря иногда останавливается помолиться.
      const nearCenter = Math.abs(x - 13.5) < 2.2;
      const prayPhase = Math.sin(time * 0.7 + idx * 1.9);
      if (nearCenter && prayPhase > 0.05) {
        praying = true;
        walking = false;
        x = 13.5 + Math.sin(idx * 2.1 + time * 0.2) * 1.8;
        y = r.lane + 0.15;
      }
      if (tapActive) {
        y -= 0.35 + Math.sin(tapAge * Math.PI) * 0.55;
      }
      const facing = forward ? 1 : -1;
      const bob = walking ? Math.sin(time * 9 + idx * 2.2) * 0.12 : (praying ? Math.sin(time * 2.2 + idx) * 0.06 : 0);
      const bodyColor = idx === 0 ? p.red : idx === 1 ? tint : p.amber;
      const headColor = p.bone;
      // Тень
      ctx.globalAlpha = 0.28;
      px(x - 0.25, y + 0.1, 1.15, 0.22, '#000000');
      ctx.globalAlpha = 1;
      // Тело (2 клетки в высоту) и голова
      px(x, y - 1.55 + bob, 0.72, 1.55, bodyColor);
      px(x + 0.15, y - 2.05 + bob, 0.42, 0.5, headColor);
      // Капюшон/деталь темы
      px(x + 0.08, y - 2.22 + bob, 0.56, 0.24, p.panel);
      // Руки: при молитве подняты, при тапе вскинуты
      if (praying) {
        px(x + 0.3, y - 1.95 + bob, 0.18, 0.62, headColor);
        px(x + 0.44, y - 1.9 + bob, 0.18, 0.58, headColor);
      } else if (tapActive) {
        px(x - 0.28, y - 2.2 - Math.sin(tapAge * Math.PI) * 0.3, 0.2, 0.85, headColor);
        px(x + 0.82, y - 2.2 - Math.sin(tapAge * Math.PI) * 0.3, 0.2, 0.85, headColor);
      } else {
        const swing = walking ? Math.sin(time * 9 + idx * 2.2) * 0.25 : 0;
        px(x + (facing > 0 ? 0.72 : -0.2), y - 1.35 + bob + swing, 0.2, 0.72, headColor);
      }
      // Пара глаз
      px(x + (facing > 0 ? 0.4 : 0.18), y - 1.95 + bob, 0.1, 0.1, p.redBright);
      if (idx === 0 && meta.motif === 'candles') {
        px(x + 0.95, y - 1.1 + bob, 0.24, 0.5, p.bone);
        px(x + 1.0, y - 1.3 + bob + Math.sin(time * 8) * 0.05, 0.14, 0.22, p.amberHi);
      }
    });
  }

  root.DPAltarLife = { draw };
})(typeof window !== 'undefined' ? window : globalThis);
