const { app, BrowserWindow, Menu, ipcMain, screen } = require('electron');
const path = require('path');
const fs = require('fs');
const { execFile } = require('child_process');

const ASPECTS = {
  '16:9': 16 / 9,
  '16:10': 16 / 10,
  '4:3': 4 / 3,
  '5:3': 5 / 3,
  '5:4': 5 / 4,
};
const DEFAULT_SETTINGS = { mode: 'window', aspect: '16:9', width: 1280, height: 720 };

let win = null;
let displaySettings = { ...DEFAULT_SETTINGS };

function settingsPath() {
  return path.join(app.getPath('userData'), 'display-settings.json');
}

function sanitizeSettings(input) {
  const next = { ...displaySettings };
  if (!input || typeof input !== 'object') return next;
  if (input.mode === 'window' || input.mode === 'borderless') next.mode = input.mode;
  if (ASPECTS[input.aspect]) next.aspect = input.aspect;
  const w = Math.round(Number(input.width));
  const h = Math.round(Number(input.height));
  if (Number.isFinite(w) && w >= 800 && w <= 7680) next.width = w;
  if (Number.isFinite(h) && h >= 600 && h <= 4320) next.height = h;
  return next;
}

function loadDisplaySettings() {
  try {
    const raw = fs.readFileSync(settingsPath(), 'utf8');
    displaySettings = sanitizeSettings(Object.assign({}, DEFAULT_SETTINGS, JSON.parse(raw)));
  } catch (e) {
    displaySettings = { ...DEFAULT_SETTINGS };
  }
}

function saveDisplaySettings() {
  try {
    fs.mkdirSync(path.dirname(settingsPath()), { recursive: true });
    fs.writeFileSync(settingsPath(), JSON.stringify(displaySettings, null, 2), 'utf8');
  } catch (e) { /* не критично */ }
}

function aspectLabel(width, height) {
  const ratio = width / height;
  let best = null;
  let bestDiff = Infinity;
  for (const [name, value] of Object.entries(ASPECTS)) {
    const diff = Math.abs(ratio - value);
    if (diff < bestDiff) { bestDiff = diff; best = name; }
  }
  if (best && bestDiff <= 0.04) return best;
  return ratio.toFixed(2).replace('.', ',');
}

function standardModes() {
  return [
    [3840, 2160], [3440, 1440], [2560, 1600], [2560, 1440], [2560, 1080],
    [1920, 1200], [1920, 1080], [1680, 1050], [1600, 900], [1600, 1200],
    [1440, 1080], [1440, 900], [1366, 768], [1280, 1024], [1280, 800],
    [1280, 720], [1024, 768], [800, 600],
  ];
}

function buildModeList(pairs) {
  const seen = new Map();
  for (const [w, h] of pairs) {
    if (!Number.isFinite(w) || !Number.isFinite(h)) continue;
    if (w < 800 || h < 600 || w > 7680 || h > 4320) continue;
    const key = w + 'x' + h;
    if (!seen.has(key)) {
      seen.set(key, {
        width: w,
        height: h,
        ratio: Number((w / h).toFixed(3)),
        aspect: aspectLabel(w, h),
        label: w + ' × ' + h,
      });
    }
  }
  return Array.from(seen.values()).sort((a, b) => (b.width - a.width) || (b.height - a.height));
}

function enumerateDisplayModes() {
  return new Promise((resolve) => {
    const fallbackPairs = standardModes();
    try {
      const d = screen.getPrimaryDisplay();
      if (d && d.size) fallbackPairs.push([d.size.width, d.size.height]);
      if (d && d.bounds) fallbackPairs.push([d.bounds.width, d.bounds.height]);
    } catch (e) { /* ignore */ }
    const fallback = buildModeList(fallbackPairs);
    if (process.platform !== 'win32') {
      resolve(fallback);
      return;
    }
    const script = [
      'Add-Type @"',
      'using System;',
      'using System.Runtime.InteropServices;',
      'public class DPDisplayModes {',
      '  [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Ansi)]',
      '  public struct DEVMODE {',
      '    [MarshalAs(UnmanagedType.ByValTStr, SizeConst=32)] public string dmDeviceName;',
      '    public short dmSpecVersion; public short dmDriverVersion; public short dmSize; public short dmDriverExtra; public int dmFields;',
      '    public int dmPositionX; public int dmPositionY; public int dmDisplayOrientation; public int dmDisplayFixedOutput;',
      '    public short dmColor; public short dmDuplex; public short dmYResolution; public short dmTTOption; public short dmCollate;',
      '    [MarshalAs(UnmanagedType.ByValTStr, SizeConst=32)] public string dmFormName;',
      '    public short dmLogPixels; public int dmBitsPerPel; public int dmPelsWidth; public int dmPelsHeight;',
      '    public int dmDisplayFlags; public int dmDisplayFrequency;',
      '    public int dmICMMethod; public int dmICMIntent; public int dmMediaType; public int dmDitherType;',
      '    public int dmReserved1; public int dmReserved2; public int dmPanningWidth; public int dmPanningHeight;',
      '  }',
      '  [DllImport("user32.dll", CharSet=CharSet.Ansi)]',
      '  public static extern bool EnumDisplaySettings(string deviceName, int modeNum, ref DEVMODE devMode);',
      '  public static string List() {',
      '    var sb = new System.Text.StringBuilder();',
      '    for (int i = 0; i < 2000; i++) {',
      '      DEVMODE dm = new DEVMODE();',
      '      dm.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));',
      '      if (!EnumDisplaySettings(null, i, ref dm)) break;',
      '      if (dm.dmBitsPerPel == 32 && dm.dmPelsWidth >= 800 && dm.dmPelsHeight >= 600)',
      '        sb.Append(dm.dmPelsWidth).Append("x").Append(dm.dmPelsHeight).Append(";");',
      '    }',
      '    Console.Write(sb.ToString());',
      '  }',
      '}',
      '"@',
      '[DPDisplayModes]::List()',
    ].join('\n');
    execFile(
      'powershell.exe',
      ['-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass', '-Command', script],
      { windowsHide: true, timeout: 7000 },
      (err, stdout) => {
        if (err && !stdout) {
          resolve(fallback);
          return;
        }
        const pairs = [];
        const parts = String(stdout || '').split(';');
        for (const part of parts) {
          const m = /^(\d+)x(\d+)$/.exec(part.trim());
          if (m) pairs.push([Number(m[1]), Number(m[2])]);
        }
        if (!pairs.length) {
          resolve(fallback);
          return;
        }
        const modes = buildModeList(pairs);
        for (const mode of fallback) {
          if (!modes.some((x) => x.width === mode.width && x.height === mode.height)) {
            modes.push(mode);
          }
        }
        modes.sort((a, b) => (b.width - a.width) || (b.height - a.height));
        resolve(modes);
      }
    );
  });
}

function primaryDisplayInfo() {
  try {
    const d = screen.getPrimaryDisplay();
    return {
      bounds: d.bounds,
      workArea: d.workArea,
      scaleFactor: d.scaleFactor,
      size: d.size,
    };
  } catch (e) {
    return { bounds: { x: 0, y: 0, width: 1920, height: 1080 }, workArea: { x: 0, y: 0, width: 1920, height: 1040 }, scaleFactor: 1, size: { width: 1920, height: 1080 } };
  }
}

function centerWindowOnWorkArea(width, height) {
  if (!win) return;
  let workArea;
  try {
    const d = screen.getDisplayMatching(win.getBounds());
    workArea = d.workArea;
  } catch (e) {
    workArea = primaryDisplayInfo().workArea;
  }
  const scale = Math.min(1, workArea.width / width, workArea.height / height);
  const clampedW = Math.max(800, Math.floor(width * scale));
  const clampedH = Math.max(600, Math.floor(height * scale));
  win.setContentSize(clampedW, clampedH);
  const b = win.getBounds();
  const x = Math.round(workArea.x + (workArea.width - b.width) / 2);
  const y = Math.round(workArea.y + (workArea.height - b.height) / 2);
  win.setPosition(x, y);
}

function applyWindowed() {
  if (!win) return;
  const width = Math.max(800, displaySettings.width);
  const height = Math.max(600, displaySettings.height);
  centerWindowOnWorkArea(width, height);
}

function applyDisplaySettings(payload) {
  displaySettings = sanitizeSettings(payload);
  saveDisplaySettings();
  if (!win) return Promise.resolve({ settings: displaySettings, display: primaryDisplayInfo() });
  if (displaySettings.mode === 'borderless') {
    win.setFullScreen(true);
    if (win.setMenuBarVisibility) win.setMenuBarVisibility(false);
    return new Promise((resolve) => {
      setTimeout(() => {
        resolve({ settings: displaySettings, display: primaryDisplayInfo(), fullscreen: win.isFullScreen() });
      }, 120);
    });
  }
  const finish = () => {
    applyWindowed();
    return { settings: displaySettings, display: primaryDisplayInfo(), fullscreen: false };
  };
  if (win.isFullScreen()) {
    return new Promise((resolve) => {
      let done = false;
      const onLeave = () => {
        if (done) return;
        done = true;
        win.removeListener('leave-full-screen', onLeave);
        setTimeout(() => resolve(finish()), 60);
      };
      win.once('leave-full-screen', onLeave);
      win.setFullScreen(false);
      setTimeout(() => {
        if (done) return;
        done = true;
        win.removeListener('leave-full-screen', onLeave);
        resolve(finish());
      }, 450);
    });
  }
  return Promise.resolve(finish());
}

function setupWindowEvents() {
  if (!win) return;
  win.webContents.on('before-input-event', (event, input) => {
    if (input.type !== 'keyDown') return;
    const key = String(input.key || '').toLowerCase();
    if (key === 'f11') {
      event.preventDefault();
      const nextMode = win.isFullScreen() ? 'window' : 'borderless';
      displaySettings.mode = nextMode;
      applyDisplaySettings(displaySettings).then(() => {
        if (win && !win.isDestroyed()) win.webContents.send('display:changed', displaySettings);
      });
    } else if (key === 'escape' && win.isFullScreen()) {
      displaySettings.mode = 'window';
      applyDisplaySettings(displaySettings).then(() => {
        if (win && !win.isDestroyed()) win.webContents.send('display:changed', displaySettings);
      });
    }
  });
  win.on('enter-full-screen', () => {
    if (displaySettings.mode !== 'borderless') {
      displaySettings.mode = 'borderless';
      saveDisplaySettings();
      if (!win.isDestroyed()) win.webContents.send('display:changed', displaySettings);
    }
  });
  win.on('leave-full-screen', () => {
    if (displaySettings.mode !== 'window') {
      displaySettings.mode = 'window';
      saveDisplaySettings();
      if (!win.isDestroyed()) win.webContents.send('display:changed', displaySettings);
    }
  });
}

function createWindow() {
  const initialW = Math.max(800, displaySettings.width);
  const initialH = Math.max(600, displaySettings.height);
  win = new BrowserWindow({
    width: initialW,
    height: initialH,
    useContentSize: true,
    minWidth: 800,
    minHeight: 560,
    backgroundColor: '#05030a',
    title: 'Dark Pact — Тёмный Пакт',
    autoHideMenuBar: true,
    frame: true,
    show: false,
    webPreferences: {
      preload: path.join(__dirname, 'preload.cjs'),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
    },
  });
  Menu.setApplicationMenu(null);
  setupWindowEvents();
  win.once('ready-to-show', () => {
    if (!win) return;
    if (displaySettings.mode === 'borderless') {
      win.show();
      win.setFullScreen(true);
      if (win.setMenuBarVisibility) win.setMenuBarVisibility(false);
    } else {
      applyWindowed();
      win.show();
    }
  });
  win.loadFile(path.join(__dirname, 'src', 'index.html'));
}

ipcMain.handle('display:info', async () => {
  const modes = await enumerateDisplayModes();
  return { settings: displaySettings, modes, display: primaryDisplayInfo(), aspects: Object.keys(ASPECTS) };
});

ipcMain.handle('display:modes', async () => {
  const modes = await enumerateDisplayModes();
  return { modes, display: primaryDisplayInfo() };
});

ipcMain.handle('display:apply', async (_event, payload) => {
  const result = await applyDisplaySettings(payload);
  if (win && !win.isDestroyed()) win.webContents.send('display:changed', displaySettings);
  return result;
});

app.whenReady().then(() => {
  loadDisplaySettings();
  createWindow();
  app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
  });
});

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit();
});
