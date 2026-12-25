const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('dpDisplay', {
  info: () => ipcRenderer.invoke('display:info'),
  modes: () => ipcRenderer.invoke('display:modes'),
  apply: (settings) => ipcRenderer.invoke('display:apply', settings),
  onChanged: (callback) => {
    const listener = (_event, settings) => {
      try { callback(settings); } catch (e) { /* ignore */ }
    };
    ipcRenderer.on('display:changed', listener);
    return () => ipcRenderer.removeListener('display:changed', listener);
  },
});
