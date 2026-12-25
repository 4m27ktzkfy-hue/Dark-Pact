/* Dark Pact — пиксельные алтари для каждой темы (Windows-порт) */
(function () {
  'use strict';

  const COLS = 27;
  const ROWS = 26;

  function draw(ctx, themeId, p, t) {
    const cell = 10;
    const W = COLS * cell;
    const H = ROWS * cell;
    ctx.clearRect(0, 0, W, H);
    ctx.fillStyle = '#020106';
    ctx.fillRect(0, 0, W, H);
    const grad = ctx.createRadialGradient(W / 2, H * 0.56, 8, W / 2, H * 0.56, W * 0.62);
    grad.addColorStop(0, p.glow + '55');
    grad.addColorStop(1, 'rgba(0,0,0,0)');
    ctx.fillStyle = grad;
    ctx.fillRect(0, 0, W, H);

    const px = (x, y, w, h, color) => {
      if (w === undefined) w = 1;
      if (h === undefined) h = 1;
      if (!color) return;
      ctx.fillStyle = color;
      ctx.fillRect(Math.round(x * cell), Math.round(y * cell), Math.max(1, Math.round(w * cell)), Math.max(1, Math.round(h * cell)));
    };
    const scene = {
      crimsonPact: (T) => drawCrimson(T),
      ashBone: (T) => drawAshBone(T),
      venomSilk: (T) => drawVenomSilk(T),
      frostObelisk: (T) => drawFrostObelisk(T),
      goldenHorde: (T) => drawGoldenHorde(T),
      bloodMoon: (T) => drawBloodMoon(T),
      emberForge: (T) => drawEmberForge(T),
      abyssVoid: (T) => drawAbyssVoid(T),
      plagueGarden: (T) => drawPlagueGarden(T),
      sunkenTemple: (T) => drawSunkenTemple(T),
    };

    const starGrid = (cx, cy, r) => {
      const pts = [];
      for (let i = 0; i < 5; i++) {
        const a = -Math.PI / 2 + i * 4 * Math.PI / 5;
        pts.push([cx + Math.cos(a) * r, cy + Math.sin(a) * r]);
      }
      return pts;
    };
    const segDist = (pxx, pyy, ax, ay, bx, by) => {
      const abx = bx - ax, aby = by - ay;
      const len2 = abx * abx + aby * aby;
      let k = len2 > 0 ? ((pxx - ax) * abx + (pyy - ay) * aby) / len2 : 0;
      k = Math.max(0, Math.min(1, k));
      const dx = pxx - (ax + k * abx), dy = pyy - (ay + k * aby);
      return Math.sqrt(dx * dx + dy * dy);
    };
    const pentagram = (cx, cy, r, color, glow) => {
      const pts = starGrid(cx, cy, r);
      for (let y = 0; y < ROWS; y++) {
        for (let x = 0; x < COLS; x++) {
          const pxx = x + 0.5, pyy = y + 0.5;
          const dist = Math.hypot(pxx - cx, pyy - cy);
          let on = Math.abs(dist - r) < 0.75;
          for (let i = 0; i < 5 && !on; i++) {
            const a = pts[i], b = pts[(i + 2) % 5];
            on = segDist(pxx, pyy, a[0], a[1], b[0], b[1]) < 0.62;
          }
          if (on) px(x, y, 1, 1, color);
          else if (Math.abs(dist - r) < r * 0.92 && dist < r && (x + y) % 3 === 0) px(x, y, 1, 1, glow);
        }
      }
    };
    const candle = (x, base, phase, flameColor, hiColor) => {
      const flick = Math.sin(t * 8 + phase) * 0.5 + 0.5;
      px(x, base - 2.4, 1.7, 2.4, p.bone);
      px(x, base - 2.4, 1.7, 0.4, p.amber);
      px(x + 0.45, base - 3.3 - flick * 0.7, 0.8, 1.1 + flick * 0.7, flameColor || p.amber);
      px(x + 0.65, base - 3.55 - flick * 0.7, 0.35, 0.55, hiColor || p.amberHi);
    };
    const steps = (topColor) => {
      px(2, 22.2, 23, 0.9, p.panelHi);
      px(0.5, 23.2, 26, 2, p.panel);
      if (topColor) px(8.5, 22.3, 10, 0.45, topColor);
    };
    const ashFall = (color) => {
      for (let i = 0; i < 12; i++) {
        const phase = (t * 0.12 + i * 0.17) % 1;
        const ax = 2 + ((i * 7) % 22) + Math.sin(t + i) * 0.6;
        const ay = phase * 22;
        px(ax, ay, 0.5, 0.5, color);
      }
    };

    // ---------- Сцены ----------
    const drawCrimson = () => {
      for (let y = 11; y < 18; y++) for (let x = 7; x < 20; x++) px(x, y, 1, 1, (x * 7 + y * 13) % 9 === 0 ? p.panel : p.panelHi);
      pentagram(13.5, 14, 3.4, p.redBright, p.red);
      px(3, 9, 21, 2, p.panelHi); px(3, 9, 21, 0.6, p.purple);
      px(4, 11, 2, 7, p.panelHi); px(21, 11, 2, 7, p.panelHi);
      px(2, 18, 23, 2, p.bone); px(2, 18, 23, 0.5, p.amber); px(3, 20, 21, 3, p.panel);
      px(11, 18, 5, 2, p.red); px(12, 19, 3, 1, p.amber);
      px(2, 23, 25, 1, p.panelHi); px(0, 24, 27, 2, p.panel);
      candle(3, 18, 0.4, p.amber, p.amberHi); candle(23, 18, 2.2, p.amber, p.amberHi);
      candle(7, 18, 1.2, p.amber, p.amberHi); candle(18, 18, 3.1, p.amber, p.amberHi);
      candle(12.5, 14, 4.0, p.redBright, p.amberHi);
      px(5.5, 17.4, 2.4, 1.4, p.bone); px(6, 17.7, 0.5, 0.5, p.panel); px(7, 17.7, 0.5, 0.5, p.panel);
      for (let i = 0; i < 9; i++) {
        const phase = (t * 0.35 + i * 0.37) % 1;
        px(13 + Math.sin(t + i) * 2.2, 17.5 - phase * 13, 0.55, 0.55, i % 2 ? p.amberHi : p.redBright);
      }
    };
    const drawAshBone = () => {
      for (let y = 4; y < 18; y++) for (let x = 6; x < 21; x++) px(x, y, 1, 1, (x * 3 + y * 11) % 7 === 0 ? p.panel : p.panelHi);
      for (let i = 0; i < 6; i++) {
        px(5.2, 6 + i * 2, 1.2, 1, p.bone); px(4.4, 6.4 + i * 2, 1, 1, p.dim);
        px(20.6, 6 + i * 2, 1.2, 1, p.bone); px(21.4, 6.4 + i * 2, 1, 1, p.dim);
      }
      px(11, 2, 5, 4, p.bone); px(11.8, 5.4, 3.4, 1.4, p.bone);
      px(12, 3, 1.2, 1.4, p.panel); px(14, 3, 1.2, 1.4, p.panel);
      px(12.4, 3.3, 0.5, 0.6, p.amberHi); px(14.4, 3.3, 0.5, 0.6, p.amberHi);
      px(11.4, 1, 0.7, 1, p.bone); px(13.2, 0.2, 0.8, 1, p.bone); px(15.2, 1, 0.7, 1, p.bone);
      px(2, 18, 23, 2, p.panelHi); px(2, 18, 23, 0.5, p.dim); px(3, 20, 21, 3, p.panel);
      px(12.5, 16.8, 2, 1.2, p.amber); px(13, 16.3, 1, 1.2, p.amberHi);
      for (const cx of [2.6, 22.2]) {
        px(cx, 15, 2.2, 3, p.bone); const fl = Math.sin(t * 8 + cx) * 0.5 + 0.5;
        px(cx + 0.65, 13.8 - fl * 0.7, 0.9, 1.4 + fl * 0.7, p.amber);
        px(cx + 0.9, 13.4 - fl * 0.7, 0.4, 0.7, p.amberHi);
      }
      px(2, 23, 23, 1, p.panelHi); px(1, 24, 25, 2, p.panel);
      ashFall(p.dim);
    };
    const drawVenomSilk = () => {
      for (let y = 3; y < 19; y++) for (let x = 5; x < 22; x++) px(x, y, 1, 1, (x + y) % 4 === 0 ? p.panel : (x + y) % 4 === 2 ? p.panelHi : p.panel);
      for (let side = 0; side < 2; side++) {
        const bx = side === 0 ? 1.2 : 22.2;
        for (let y = 0; y < 17; y++) {
          const sway = Math.sin(y * 0.55 + t * 0.6 + side * 1.7) * 0.55;
          px(bx + sway + (side === 0 ? y * 0.05 : -y * 0.05), y, 3.2, 1, p.purple);
          px(bx + 0.5 + sway, y, 0.5, 1, p.amberHi);
        }
      }
      px(11.4, 3, 4.2, 16, p.panelHi); px(11.4, 3, 0.6, 16, p.purple); px(15, 3, 0.5, 16, p.panel);
      for (let i = 0; i < 26; i++) {
        const y = 18.4 - i * 0.52;
        const x = 13.5 + Math.sin(i * 0.65 + t * 1.1) * 2;
        px(x, y, 1.7, 0.95, p.redBright);
        px(x + 0.3, y, 0.6, 0.45, p.amberHi);
      }
      px(12.2, 3.5 + Math.sin(t * 1.8) * 0.3, 3, 1.4, p.redBright);
      px(12.8, 3.8, 0.7, 0.6, p.amberHi);
      px(2, 18, 23, 2, p.panelHi); px(2, 18, 23, 0.6, p.purple); px(3, 20, 21, 3, p.panel);
      px(11.8, 15.8, 3.2, 0.7, p.amberHi); px(12.2, 16.5, 2.4, 1.2, p.amber); px(12.6, 17.7, 1.6, 0.6, p.amber);
      for (let i = 0; i < 4; i++) {
        const phase = (t * 0.7 + i * 0.27) % 1;
        px(12.3 + i * 0.55, 17.7 - phase * 2, 0.45, 0.45, p.redBright);
      }
      for (const [x, col] of [[5, p.redBright], [7.4, p.amberHi], [19, p.amberHi], [21.2, p.redBright]]) {
        px(x, 16.6, 1.4, 1.6, col); px(x + 0.4, 16, 0.6, 0.6, p.bone);
      }
      px(1, 23, 25, 1, p.panelHi); px(0, 24, 27, 2, p.panel);
      for (let i = 0; i < 8; i++) {
        const phase = (t * 0.3 + i * 0.31) % 1;
        px(6 + ((i * 5) % 16), 17 - phase * 12, 0.5, 0.5, p.redBright);
      }
    };
    const drawFrostObelisk = () => {
      for (let y = 2; y < 20; y++) for (let x = 3; x < 24; x++) px(x, y, 1, 1, (x + y) % 6 === 0 ? p.purple : p.panel);
      for (const [x, len] of [[4, 4], [8, 2.6], [18, 3.4], [22, 5]]) {
        px(x, 0, 1.4, len, p.amberHi); px(x + 0.3, 0, 0.5, len * 0.6, p.bone);
      }
      const rows = [[2, 12.5, 2], [3, 12.2, 2.6], [4, 11.8, 3.4], [5, 11.4, 4.2], [6, 11, 5], [7, 10.8, 5.4], [8, 10.6, 5.8], [9, 10.4, 6.2], [10, 10.2, 6.6], [11, 10.2, 6.6], [12, 10.2, 6.6], [13, 10.2, 6.6], [14, 10, 7], [15, 10, 7], [16, 9.8, 7.4], [17, 9.8, 7.4], [18, 9.6, 7.8], [19, 9.4, 8.2]];
      for (const [y, x, w] of rows) {
        px(x, y, w, 1, p.purple); px(x, y, 0.6, 1, p.amberHi); px(x + w - 0.6, y, 0.6, 1, p.panel);
        px(x + w * 0.45, y, 0.5, 1, p.bone);
      }
      px(12.8, 1.2, 1.4, 0.8, p.amberHi); px(13.2, 0.4, 0.6, 0.8, p.bone);
      for (const [idx, ry] of [[0, 7], [1, 11], [2, 15]]) {
        const alpha = 0.5 + 0.45 * (0.5 + 0.5 * Math.sin(t * 1.6 + idx * 1.3));
        ctx.globalAlpha = alpha;
        px(12.3, ry, 2.4, 0.5, p.amberHi); px(13.25, ry - 0.8, 0.5, 2, p.amberHi);
        ctx.globalAlpha = 1;
      }
      px(4, 19, 19, 2, p.purple); px(4, 19, 19, 0.6, p.bone); px(3, 23, 21, 1, p.purple); px(2, 24, 23, 2, p.panel);
      for (let i = 0; i < 16; i++) {
        const fx = ((i * 37) % 100) / 100 * 25;
        const ph = (t * (0.1 + (i % 3) * 0.03) + i * 0.17) % 1;
        px(fx + Math.sin(t + i) * 0.8, ph * 24, 0.5, 0.5, p.bone);
      }
    };
    const drawGoldenHorde = () => {
      for (let y = 0; y < 19; y++) for (let x = 2; x < 25; x++) px(x, y, 0.5, 1, p.panel);
      px(2, 1.2, 23, 0.8, p.amber); px(2, 9.6, 23, 0.7, p.amber);
      for (let i = 0; i < 12; i++) {
        const ang = i / 12 * Math.PI * 2 + t * 0.12;
        for (let s = 0; s < 10; s++) {
          const rr = 3 + (6 - 3) * s / 9;
          px(13.5 + Math.cos(ang) * rr, 9 + Math.sin(ang) * rr * 0.85, 0.45, 0.45, p.amber);
        }
      }
      px(11.4, 2.4, 4.4, 1.2, p.amberHi); px(11, 4.2, 5.6, 0.9, p.amber);
      px(11.4, 5.2, 4.8, 3.6, p.amber); px(12.2, 6.2, 1, 1, p.redBright); px(14.4, 6.2, 1, 1, p.redBright);
      px(11, 8.8, 5.6, 4.6, p.amber); px(12.4, 12.8, 2.8, 1, p.amberHi);
      px(8, 16.8, 11, 2, p.panel); px(2, 18.6, 23, 2, p.panelHi); px(2, 18.6, 23, 0.6, p.amber); px(3, 21, 21, 2.4, p.panel);
      for (let side = 0; side < 2; side++) {
        const bx = side === 0 ? 3.2 : 19.4;
        for (let row = 0; row < 4; row++) {
          const w = 4.4 - row * 0.9;
          px(bx + (side === 0 ? row * 0.4 : (4.4 - w) - row * 0.4), 17.3 - row * 0.8, w, 0.8, row % 2 ? p.amberHi : p.amber);
        }
      }
      for (const [x, ph] of [[3.6, 0.3], [21.8, 2.4]]) {
        const fl = Math.sin(t * 9 + ph) * 0.5 + 0.5;
        px(x, 15.2, 2.4, 1.2, p.panel);
        px(x + 0.7, 13.6 - fl * 0.8, 1, 1.6 + fl * 0.8, p.amber);
        px(x + 1, 13.2 - fl * 0.8, 0.4, 0.8, p.amberHi);
      }
      px(1, 23.4, 25, 0.9, p.panelHi); px(0, 24.3, 27, 1.8, p.panel);
      for (let i = 0; i < 9; i++) {
        const ph = (t * 0.4 + i * 0.3) % 1;
        px(5 + ((i * 5) % 17), 18 - ph * 11, 0.5, 0.5, p.amberHi);
      }
    };
    const drawBloodMoon = () => {
      for (let y = 0; y < 18; y++) for (let x = 0; x < 27; x++) px(x, y, 1, 1, (x * 7 + y * 13) % 11 === 0 ? p.panelHi : p.panel);
      for (let i = 0; i < 18; i++) px((i * 7 + 3) % 26, (i * 5 + 1) % 12, 0.4, 0.4, p.bone);
      const cx = 13.5, cy = 6, r = 4.6;
      const pulse = 0.5 + 0.5 * Math.sin(t * 1.4);
      for (let y = 1; y < 12; y++) for (let x = 8; x < 20; x++) {
        const dist = Math.hypot(x + 0.5 - cx, y + 0.5 - cy);
        if (dist < r) px(x, y, 1, 1, dist < r - 1 ? (ctx.globalAlpha = 0.65 + 0.2 * pulse, p.red) : p.redBright);
        else if (dist < r + 1.2 && (x + y) % 2 === 0) px(x, y, 1, 1, p.red);
      }
      ctx.globalAlpha = 1;
      for (let y = 2; y < 10; y++) for (let x = 9; x < 18; x++) {
        if (Math.hypot(x + 0.5 - (cx - 1.5), y + 0.5 - (cy - 0.7)) < 3.2) px(x, y, 1, 1, p.panel);
      }
      for (let side = 0; side < 2; side++) {
        const bx = side === 0 ? 1.4 : 23.6;
        for (let y = 7; y < 18; y++) px(bx, y, 2, 1, y % 4 === 0 ? p.purple : p.panelHi);
        px(bx - 0.6, 6.4, 3.2, 0.8, p.amber); px(bx - 0.4, 17.6, 2.8, 0.7, p.panel);
        const fx = side === 0 ? bx + 2.1 : bx - 1.6;
        px(fx, 7.6, 1.5, 7, p.red); px(fx + 0.35, 7.6, 0.4, 7, p.redBright);
        px(fx + 0.55, 8.9, 0.7, 0.7, p.amberHi); px(fx + 0.75, 8.5, 0.35, 2, p.amberHi);
      }
      px(4, 17, 19, 2, p.panelHi); px(4, 17, 19, 0.6, p.amber); px(5, 19.6, 17, 2.6, p.panel);
      for (let i = 0; i < 5; i++) px(7 + i * 3.1, 20.5, 1.3, 1.3, i < 3 ? p.amber : p.purple);
      px(12.6, 16.3, 2, 0.8, p.amberHi); px(13, 17.1, 1, 0.6, p.amber);
      px(6.2, 16.2, 2.2, 1.5, p.bone); px(6.6, 16.5, 0.4, 0.4, p.panel); px(7.6, 16.5, 0.4, 0.4, p.panel);
      candle(4, 17, 0.4, p.redBright, p.amberHi); candle(9, 17, 1.6, p.redBright, p.amberHi);
      candle(18.2, 17, 2.8, p.redBright, p.amberHi); candle(22.6, 17, 4, p.redBright, p.amberHi);
      px(11, 19, 0.5, 2.2, p.red); px(15.6, 19, 0.4, 1.6, p.red);
      px(2, 22.2, 23, 1, p.panelHi); px(0.5, 23.2, 26, 2, p.panel);
      for (let i = 0; i < 8; i++) {
        const ph = (t * 0.22 + i * 0.31) % 1;
        px(6 + ((i * 5) % 15) + Math.sin(t + i) * 0.7, 16.5 - ph * 9, 0.45, 0.45, i % 2 ? p.redBright : p.amberHi);
      }
    };
    const drawEmberForge = () => {
      for (let y = 3; y < 18; y++) for (let x = 2; x < 25; x++) px(x, y, 1, 1, (y % 3 === 0 || (x + (y % 2) * 2) % 5 === 0) ? p.panel : p.panelHi);
      const pulse = 0.5 + 0.5 * Math.sin(t * 1.8);
      for (let y = 7; y < 18; y++) for (let x = 8; x < 19; x++) {
        const dx = Math.abs(x + 0.5 - 13.5);
        const inside = y >= 11 || (y >= 9 && dx <= 3.2) || (y === 8 && dx <= 2);
        if (inside) {
          const d = dx / 5.5 + Math.abs(y - 15.5) / 9;
          const col = d < 0.36 ? p.amberHi : d < 0.62 ? p.amber : d < 0.84 ? p.redBright : p.red;
          ctx.globalAlpha = d < 0.5 ? 0.9 : 0.72;
          px(x, y, 1, 1, col);
          ctx.globalAlpha = 1;
        }
      }
      for (let i = 0; i < 6; i++) {
        const fl = Math.sin(t * 7.5 + i * 1.3) * 0.5 + 0.5;
        const fh = 1.6 + fl * 2.2;
        px(9.6 + i * 1.5, 16.4 - fh, 0.8, fh, p.amberHi);
        px(9.8 + i * 1.5, 16.6 - fh * 0.6, 0.4, fh * 0.6, p.bone);
      }
      px(11.4, 5.4, 4.2, 2, p.purple); px(10.2, 5, 1.4, 1.6, p.purple); px(15.4, 5, 1.4, 1.6, p.purple);
      px(9, 4.2, 1.6, 1.2, p.purple); px(16.4, 4.2, 1.6, 1.2, p.purple);
      px(12, 6, 0.9, 0.7, p.redBright); px(14.1, 6, 0.9, 0.7, p.redBright);
      for (let side = 0; side < 2; side++) {
        const cx = side === 0 ? 6.3 : 20.2;
        for (let y = 4; y < 17; y++) px(cx + (y % 2 ? 0.4 : 0), y, 0.7, 0.7, p.dim);
      }
      px(10.6, 16.9, 5.6, 0.7, p.bone); px(10.2, 17.6, 6.2, 1.1, p.bone);
      px(11.2, 18.7, 4.2, 1.6, p.purple); px(11, 16.1, 4.6, 0.7, p.amber);
      px(18.8, 13.8, 0.7, 5.4, p.dim); px(17.6, 13.2, 3, 1.4, p.bone);
      px(2.4, 18.2, 3.6, 2.4, p.panelHi); px(2.4, 18.2, 3.6, 0.5, p.purple);
      px(20.4, 18.2, 3.6, 2.4, p.panelHi); px(20.4, 18.4, 3.6, 0.5, p.redBright);
      for (const [x, ph] of [[3, 0.7], [22.8, 2.5]]) {
        const fl = Math.sin(t * 9 + ph) * 0.5 + 0.5;
        px(x, 14.8, 1.6, 2.2, p.panel);
        px(x + 0.4, 13.2 - fl * 0.8, 0.8, 1.6 + fl * 0.8, p.redBright);
        px(x + 0.6, 12.8 - fl * 0.8, 0.35, 0.8, p.amberHi);
      }
      px(1.4, 22.4, 24.2, 0.9, p.panelHi); px(0.4, 23.4, 26.2, 1.8, p.panel);
      for (let i = 0; i < 12; i++) {
        const ph = (t * 0.35 + i * 0.23) % 1;
        px(8 + ((i * 7) % 12) + Math.sin(t * 1.2 + i) * 0.8, 16.8 - ph * 13, 0.4, 0.4, i % 3 ? p.redBright : p.amberHi);
      }
    };
    const drawAbyssVoid = () => {
      for (let y = 0; y < 18; y++) for (let x = 0; x < 27; x++) px(x, y, 1, 1, (x + y) % 9 === 0 ? p.purple : p.panel);
      for (let i = 0; i < 20; i++) px((i * 11 + 3) % 26, (i * 7 + 2) % 17, 0.35, 0.35, p.bone);
      const cx = 13.5, cy = 8, pulse = 0.5 + 0.5 * Math.sin(t * 1.3);
      for (let y = 2; y < 15; y++) for (let x = 7; x < 20; x++) {
        const dx = (x + 0.5 - cx) / 6.2, dy = (y + 0.5 - cy) / 4;
        const d = Math.sqrt(dx * dx + dy * dy);
        if (d < 1) {
          if (d > 0.86) px(x, y, 1, 1, p.redBright);
          else if (d > 0.66) px(x, y, 1, 1, p.purple);
          else if (d > 0.46) px(x, y, 1, 1, p.red);
          else px(x, y, 1, 1, p.bone);
        } else if (d < 1.16 && (x + y) % 2 === 0) px(x, y, 1, 1, p.redBright);
      }
      for (let y = 5; y < 11; y++) {
        const w = Math.max(0.2, 0.9 - Math.abs(y - 8) * 0.14);
        px(cx - w / 2, y, w, 1, p.panel);
      }
      px(11.6, 6.2, 1, 0.8, p.amberHi); px(12.4, 15.6, 2.2, 1.2, p.bone);
      for (let side = 0; side < 2; side++) {
        for (let i = 0; i < 22; i++) {
          const sway = Math.sin(t * 0.8 + i * 0.35 + side * 2) * 1.2;
          const x = (side === 0 ? 0.5 : 25.5) + (side === 0 ? i * 0.33 : -i * 0.33) + sway;
          const y = 23 - i * 0.72 - Math.sin(i * 0.4) * 0.5;
          px(x, y, 1.1, 0.85, i % 3 === 0 ? p.red : p.purple);
          if (i % 5 === 0) px(x + 0.3, y + 0.2, 0.45, 0.45, p.redBright);
        }
      }
      for (const [bx, by] of [[3.4, 6], [21.4, 5.4]]) {
        const bob = Math.sin(t * 1.1 + bx) * 0.3;
        px(bx, by + bob, 2.2, 5.4, p.panelHi); px(bx + 0.4, by + bob + 0.3, 0.5, 4.8, p.purple);
        px(bx + 0.8, by + bob + 1.6, 0.5, 0.5, p.amber);
      }
      px(4, 17.2, 19, 2, p.panelHi); px(4, 17.2, 19, 0.55, p.redBright); px(5.2, 19.8, 16.6, 2.4, p.panel);
      px(11.6, 15.2, 3.8, 2, p.purple); px(12.4, 15.6, 2.2, 1.2, p.bone); px(13.2, 15.6, 0.8, 1.2, p.panel);
      candle(4, 17, 0.3, p.redBright, p.amberHi); candle(8.4, 17, 1.9, p.redBright, p.amberHi);
      candle(18.6, 17, 3.1, p.redBright, p.amberHi); candle(22.6, 17, 4.5, p.redBright, p.amberHi);
      px(2, 22.2, 23, 0.9, p.panelHi); px(0.5, 23.2, 26, 2, p.panel);
      for (let r = 0; r < 3; r++) {
        const w = 4 + r * 3 + Math.sin(t * 1.6 + r) * 0.6;
        px(13.5 - w / 2, 23.9 + r * 0.4, w, 0.28, p.purple);
      }
      for (let i = 0; i < 9; i++) {
        const ph = (t * 0.2 + i * 0.29) % 1;
        px(4 + ((i * 7) % 19) + Math.sin(t + i), 17 - ph * 10, 0.35, 0.8, i % 2 ? p.redBright : p.amber);
      }
    };
    const drawPlagueGarden = () => {
      for (let y = 2; y < 18; y++) for (let x = 1; x < 26; x++) {
        const crack = (x * 7 + y * 13) % 17 === 0;
        const moss = (x * 3 + y * 5) % 13 === 0;
        px(x, y, 1, 1, crack ? p.panel : moss ? p.purple : p.panelHi);
      }
      for (let y = 6; y < 18; y++) {
        const half = Math.max(0, 5 - Math.abs(y - 11) * 0.45);
        for (let x = 8; x < 19; x++) {
          const dx = Math.abs(x + 0.5 - 13.5);
          if (dx > half && dx < half + 1.4) px(x, y, 1, 1, dx > half + 0.8 ? p.panel : p.purple);
          else if (dx <= half) px(x, y, 1, 1, p.panel);
        }
      }
      px(11.2, 8.6, 4.6, 5, p.redBright); px(12.9, 9.2, 1.2, 4, p.amberHi);
      for (let i = 0; i < 10; i++) {
        const vx = 2 + i * 2.5;
        const sway = Math.sin(t * 0.7 + i * 0.8) * 0.35;
        const len = 2 + ((i * 3) % 4) * 0.8;
        for (let j = 0; j < Math.floor(len * 2); j++) px(vx + sway * j / 8, j * 0.5, 0.45, 0.5, i % 3 === 0 ? p.redBright : p.purple);
      }
      px(4, 17, 19, 2, p.panelHi); px(4, 17, 19, 0.6, p.purple); px(5, 19.5, 17, 2.6, p.panel);
      for (let i = 0; i < 9; i++) px(5 + i * 1.9, 18.8, 1.2, 0.35, p.redBright);
      px(11.8, 14.4, 3.6, 2.4, p.amberHi); px(12.2, 14, 2.8, 0.6, p.amberHi);
      px(14.4, 15.2, 1.8, 0.9, p.amberHi); px(15.6, 15.6, 0.9, 0.6, p.amberHi);
      px(12.6, 15, 0.8, 0.8, p.panel); px(13, 15.2, 0.35, 0.35, p.redBright);
      candle(4.2, 17, 0.6, p.redBright, p.amberHi); candle(8.4, 17, 2, p.redBright, p.amberHi);
      candle(18.3, 17, 3.4, p.redBright, p.amberHi); candle(22.4, 17, 4.7, p.redBright, p.amberHi);
      for (const [mx, my] of [[6, 17.2], [8.7, 17.4], [19, 17.3], [21, 17.2]]) {
        px(mx, my - 0.9, 0.45, 0.9, p.bone); px(mx - 0.35, my - 1.25, 1.15, 0.45, p.redBright);
      }
      px(21.8, 8.2, 0.35, 2.8, p.dim); px(20.9, 10.8, 2.3, 2, p.panel);
      for (let x = 0; x < 3; x++) px(21 + x * 0.8, 10.9, 0.25, 1.8, p.bone);
      px(1.8, 22.2, 23.4, 0.9, p.panelHi); px(0.5, 23.2, 26, 2, p.panel);
      for (let i = 0; i < 12; i++) {
        const ph = (t * 0.18 + i * 0.27) % 1;
        px(3 + ((i * 7) % 21) + Math.sin(t * 0.8 + i) * 1.1, 18 - ph * 13, 0.35, 0.35, i % 2 ? p.redBright : p.amberHi);
      }
    };
    const drawSunkenTemple = () => {
      for (let y = 0; y < 26; y++) for (let x = 0; x < 27; x++) px(x, y, 1, 1, y < 12 ? p.purple : p.panel);
      for (let i = 0; i < 5; i++) {
        const bx = 4 + i * 4.8;
        for (let y = 0; y < 14; y++) {
          const w = 1.2 + y * 0.14;
          ctx.globalAlpha = 0.10;
          px(bx + Math.sin(y * 0.2 + t * 0.25 + i) * 0.5, y, w, 0.45, p.redBright);
          ctx.globalAlpha = 1;
        }
      }
      for (let side = 0; side < 2; side++) {
        const bx = side === 0 ? 2 : 22.4;
        for (let y = 6; y < 19; y++) {
          if (side === 0 ? y > 8 : y > 6) {
            px(bx, y, 2.4, 1, y % 3 === 0 ? p.purple : p.panelHi);
            px(bx + 0.4, y, 0.5, 1, p.red);
          }
        }
        px(bx - 0.5, 5.4, 3.4, 0.8, p.panelHi);
        px(bx + 0.7, 7, 0.8, 1.6, p.redBright); px(bx + 1.5, 6.4, 0.6, 1.2, p.red);
      }
      px(8.4, 6.8, 10.2, 1, p.panelHi); px(9, 7.4, 1, 9.6, p.purple); px(17, 7.4, 1, 9.6, p.purple);
      px(4.4, 17.2, 18.2, 2, p.panelHi); px(4.4, 17.2, 18.2, 0.6, p.redBright); px(5.4, 19.8, 16.2, 2.4, p.panel);
      for (let i = 0; i < 5; i++) px(6.4 + i * 3.1, 20.4, 1.4, 0.55, p.redBright);
      px(10.4, 16, 6.2, 0.7, p.panelHi); px(11.6, 14.8, 3.8, 1.6, p.purple);
      px(12.2, 15.6, 2.6, 0.9, p.bone); px(13, 15.4, 1.1, 1.2, p.amberHi);
      px(19, 9.4, 0.55, 8, p.amber); px(18, 9.2, 2.6, 0.45, p.amber);
      px(17.9, 8.4, 0.45, 1.3, p.amber); px(19.2, 8, 0.45, 1.6, p.amberHi); px(20.5, 8.4, 0.45, 1.3, p.amber);
      for (let i = 0; i < 3; i++) {
        for (let j = 0; j < 10; j++) {
          const sway = Math.sin(t * 0.9 + j * 0.4 + i) * 0.5;
          px(6 + i * 1.2 + sway, 21 - j * 0.75, 0.55, 0.8, p.red);
        }
      }
      px(20.2, 16.4, 2, 1.4, p.bone); px(20.5, 16.7, 0.4, 0.4, p.panel); px(21.4, 16.7, 0.4, 0.4, p.panel);
      px(7, 16.6, 1, 1, p.amberHi); px(8.2, 16.9, 0.6, 0.6, p.amber);
      px(2, 22.2, 23, 0.9, p.panelHi); px(0.5, 23.2, 26, 2, p.panel);
      for (let r = 0; r < 3; r++) {
        const w = 5 + r * 4 + Math.sin(t * 1.4 + r) * 0.7;
        px(13.5 - w / 2, 23.8 + r * 0.4, w, 0.28, p.redBright);
      }
      for (let i = 0; i < 14; i++) {
        const ph = (t * 0.16 + i * 0.19) % 1;
        const sz = i % 4 === 0 ? 0.55 : 0.35;
        px(3 + ((i * 5) % 21) + Math.sin(t + i) * 0.6, 23 - ph * 20, sz, sz, p.redBright);
      }
      for (let i = 0; i < 4; i++) {
        const fx = ((t * (0.5 + i * 0.12) + i * 3) % 30) - 3;
        const fy = 4 + i * 2.4 + Math.sin(t + i) * 0.4;
        px(fx, fy, 1.4, 0.5, p.purple); px(fx - 0.5, fy - 0.25, 0.5, 0.45, p.purple);
      }
    };

    const fn = scene[themeId] || scene.crimsonPact;
    fn(t);
  }

  window.DPAltars = { draw };
})();
