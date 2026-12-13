/* ==========================================================================
   Offline Music iOS PWA — Logic Utama (Beranda, Cari, Koleksi, Jelajah,
   Audio Player, Lirik Sinkron .LRC, Equalizer 5-Pita, Sleep Timer, Lock Screen)
   ========================================================================== */

(() => {
  'use strict';

  const GRADIENTS = [
    ['#1db954', '#0f4c25'],
    ['#8e2de2', '#4a00e0'],
    ['#e91429', '#6b0913'],
    ['#00b4db', '#00527a'],
    ['#f7971e', '#8a3b00'],
    ['#ec008c', '#6e0b45'],
    ['#11998e', '#0b4f4a'],
    ['#396afc', '#162b75']
  ];

  const EQ_FREQS = [60, 230, 910, 3600, 14000];
  const EQ_PRESETS = {
    'Datar': [0, 0, 0, 0, 0],
    'Bass Boost': [6, 4, 0, 0, 0],
    'Vokal': [-2, 0, 3, 4, 1],
    'Treble': [0, 0, 0, 3, 6],
    'Pop': [-1, 2, 4, 2, -1],
    'Rock': [4, 2, -1, 2, 4],
    'Akustik': [3, 1, 1, 2, 2],
    'Elektronik': [5, 3, 0, 2, 4]
  };

  const FREE_PORTALS = [
    { name: 'Free Music Archive (FMA)', sub: 'Ribuan lagu indie & instrumental Creative Commons.', url: 'https://freemusicarchive.org/', badge: 'CC / Indie' },
    { name: 'YouTube Audio Library', sub: 'Koleksi musik bebas royalti resmi dari YouTube.', url: 'https://studio.youtube.com/channel/UC/music', badge: 'Bebas Royalti' },
    { name: 'Pixabay Music', sub: 'Unduh MP3 gratis berbagai genre ke aplikasi File iPhone.', url: 'https://pixabay.com/music/', badge: 'MP3 Gratis' },
    { name: 'Musopen', sub: 'Rekaman musik klasik domain publik tanpa hak cipta.', url: 'https://musopen.org/music/', badge: 'Domain Publik' },
    { name: 'Internet Archive Audio', sub: 'Arsip jutaan rekaman konser & musik legal.', url: 'https://archive.org/details/audio', badge: 'Arsip Terbuka' }
  ];

  const JAMENDO_GENRES = ['', 'pop', 'rock', 'electronic', 'chillout', 'lofi', 'jazz', 'acoustic', 'classical', 'ambient'];

  const ICONS = {
    note: '<svg viewBox="0 0 24 24"><path d="M12 3v10.55A4 4 0 1 0 14 17V7h4V3h-6z"/></svg>',
    heart: '<svg viewBox="0 0 24 24"><path d="M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5c0 3.78-3.4 6.86-8.55 11.54L12 21.35z"/></svg>',
    heartOutline: '<svg viewBox="0 0 24 24"><path d="M16.5 3c-1.74 0-3.41.81-4.5 2.09C10.91 3.81 9.24 3 7.5 3 4.42 3 2 5.42 2 8.5c0 3.78 3.4 6.86 8.55 11.54L12 21.35l1.45-1.32C18.6 15.36 22 12.28 22 8.5 22 5.42 19.58 3 16.5 3zm-4.4 15.55-.1.1-.1-.1C7.14 14.24 4 11.39 4 8.5 4 6.5 5.5 5 7.5 5c1.54 0 3.04.99 3.57 2.36h1.87C13.46 5.99 14.96 5 16.5 5c2 0 3.5 1.5 3.5 3.5 0 2.89-3.14 5.74-7.9 10.05z"/></svg>',
    play: '<svg viewBox="0 0 24 24"><path d="M8 5v14l11-7z"/></svg>',
    pause: '<svg viewBox="0 0 24 24"><path d="M6 19h4V5H6v14zm8-14v14h4V5h-4z"/></svg>',
    prev: '<svg viewBox="0 0 24 24"><path d="M6 6h2v12H6zm3.5 6 8.5 6V6z"/></svg>',
    next: '<svg viewBox="0 0 24 24"><path d="M6 18l8.5-6L6 6v12zM16 6v12h2V6h-2z"/></svg>',
    shuffle: '<svg viewBox="0 0 24 24"><path d="M10.59 9.17 5.41 4 4 5.41l5.17 5.17 1.42-1.41zM14.5 4l2.04 2.04L4 18.59 5.41 20 17.96 7.46 20 9.5V4h-5.5zm.33 9.41-1.41 1.41 3.13 3.13L14.5 20H20v-5.5l-2.04 2.04-3.13-3.13z"/></svg>',
    repeat: '<svg viewBox="0 0 24 24"><path d="M7 7h10v3l4-4-4-4v3H5v6h2V7zm10 10H7v-3l-4 4 4 4v-3h12v-6h-2v4z"/></svg>',
    repeatOne: '<svg viewBox="0 0 24 24"><path d="M7 7h10v3l4-4-4-4v3H5v6h2V7zm10 10H7v-3l-4 4 4 4v-3h12v-6h-2v4zm-4-2V9h-1l-2 1v1h1.5v4H13z"/></svg>',
    plus: '<svg viewBox="0 0 24 24"><path d="M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z"/></svg>',
    more: '<svg viewBox="0 0 24 24"><path d="M12 8c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2zm0 2c-1.1 0-2 .9-2 2s.9 2 2 2 2-.9 2-2-.9-2-2-2zm0 6c-1.1 0-2 .9-2 2s.9 2 2 2 2-.9 2-2-.9-2-2-2z"/></svg>',
    tune: '<svg viewBox="0 0 24 24"><path d="M3 17v2h6v-2H3zM3 5v2h10V5H3zm10 16v-2h8v-2h-8v-2h-2v6h2zM7 9v2H3v2h4v2h2V9H7zm14 4v-2H11v2h10zm-6-4h2V7h4V5h-4V3h-2v6z"/></svg>',
    down: '<svg viewBox="0 0 24 24"><path d="M7.41 8.59 12 13.17l4.59-4.58L18 10l-6 6-6-6 1.41-1.41z"/></svg>',
    back: '<svg viewBox="0 0 24 24"><path d="M20 11H7.83l5.59-5.59L12 4l-8 8 8 8 1.41-1.41L7.83 13H20v-2z"/></svg>',
    queue: '<svg viewBox="0 0 24 24"><path d="M15 6H3v2h12V6zm0 4H3v2h12v-2zM3 16h8v-2H3v2zM17 6v8.18c-.31-.11-.65-.18-1-.18-1.66 0-3 1.34-3 3s1.34 3 3 3 3-1.34 3-3V8h3V6h-5z"/></svg>',
    lyrics: '<svg viewBox="0 0 24 24"><path d="M14 2H6c-1.1 0-2 .9-2 2v16c0 1.1.89 2 1.99 2H18c1.1 0 2-.9 2-2V8l-6-6zm2 16H8v-2h8v2zm0-4H8v-2h8v2zm-3-5V3.5L18.5 9H13z"/></svg>',
    moon: '<svg viewBox="0 0 24 24"><path d="M12.34 2.02C6.59 1.82 2 6.42 2 12c0 5.52 4.48 10 10 10 3.71 0 6.93-2.02 8.66-5.02-7.51-.25-12.09-8.43-8.32-14.96z"/></svg>',
    eq: '<svg viewBox="0 0 24 24"><path d="M10 20h4V4h-4v16zm-6 0h4v-8H4v8zM16 9v11h4V9h-4z"/></svg>',
    history: '<svg viewBox="0 0 24 24"><path d="M13 3a9 9 0 0 0-9 9H1l3.89 3.89.07.14L9 12H6c0-3.87 3.13-7 7-7s7 3.13 7 7-3.13 7-7 7c-1.93 0-3.68-.79-4.94-2.06l-1.42 1.42A8.954 8.954 0 0 0 13 21a9 9 0 0 0 0-18zm-1 5v5l4.28 2.54.72-1.21-3.5-2.08V8H12z"/></svg>',
    fire: '<svg viewBox="0 0 24 24"><path d="M13.5.67s.74 2.65.74 4.8c0 2.06-1.35 3.73-3.41 3.73-2.07 0-3.63-1.67-3.63-3.73l.03-.36C5.21 7.51 4 10.62 4 14c0 4.42 3.58 8 8 8s8-3.58 8-8C20 8.61 17.41 3.8 13.5.67z"/></svg>',
    trash: '<svg viewBox="0 0 24 24"><path d="M6 19c0 1.1.9 2 2 2h8c1.1 0 2-.9 2-2V7H6v12zM19 4h-3.5l-1-1h-5l-1 1H5v2h14V4z"/></svg>',
    edit: '<svg viewBox="0 0 24 24"><path d="M3 17.25V21h3.75L17.81 9.94l-3.75-3.75L3 17.25zM20.71 7.04a1 1 0 0 0 0-1.41l-2.34-2.34a1 1 0 0 0-1.41 0l-1.83 1.83 3.75 3.75 1.83-1.83z"/></svg>',
    download: '<svg viewBox="0 0 24 24"><path d="M19 9h-4V3H9v6H5l7 7 7-7zM5 18v2h14v-2H5z"/></svg>',
    close: '<svg viewBox="0 0 24 24"><path d="M19 6.41 17.59 5 12 10.59 6.41 5 5 6.41 10.59 12 5 17.59 6.41 19 12 13.41 17.59 19 19 17.59 13.41 12z"/></svg>'
  };

  // -------------------- State Aplikasi
  const state = {
    tracks: [],
    playlists: [],
    favorites: [],
    recent: [],
    settings: {
      repeat: 'off', // 'off' | 'all' | 'one'
      eqEnabled: false,
      eqGains: [0, 0, 0, 0, 0],
      eqPreset: 'Datar',
      jamendoClientId: '',
      hideIosBanner: false
    },
    tab: 'home',
    subView: null, // { type: 'collection' | 'playlist', ... }
    libFilter: 'all',
    libSort: 'title',
    searchQuery: '',
    // Player
    queue: [], // array of track IDs in effective order
    baseQueue: [], // original order before shuffle
    queuePos: -1,
    shuffle: false,
    playing: false,
    npOpen: false,
    npShowLyrics: false,
    parsedLyrics: null,
    lastLyricIdx: -1,
    currentObjectUrl: null,
    lrcTargetTrackId: null,
    // Sleep timer
    sleepMode: 'off', // 'off' | 'timer' | 'end'
    sleepAt: 0,
    sleepInterval: null,
    // Jamendo
    jamendoResults: [],
    jamendoLoading: false,
    jamendoError: null,
    jamendoTag: '',
    jamendoQuery: '',
    jamendoDownloading: {}
  };

  // -------------------- DOM Elements
  const elScreen = document.getElementById('screen-root');
  const elMini = document.getElementById('mini-player');
  const elNp = document.getElementById('now-playing-modal');
  const elSheetBg = document.getElementById('sheet-backdrop');
  const elSheetBox = document.getElementById('sheet-box');
  const elBusy = document.getElementById('busy-bar');
  const elBusyLabel = document.getElementById('busy-label');
  const elToast = document.getElementById('toast');
  const elFilePicker = document.getElementById('file-picker');
  const elLrcPicker = document.getElementById('lrc-picker');
  const audio = document.getElementById('audio-el');

  // -------------------- Web Audio 5-Band Equalizer (Lazy connect for iOS background stability)
  let audioCtx = null;
  let eqFilters = [];
  let eqConnected = false;

  function ensureEqualizerGraph() {
    if (eqConnected) return;
    try {
      const Ctx = window.AudioContext || window.webkitAudioContext;
      if (!Ctx) return;
      audioCtx = new Ctx();
      const source = audioCtx.createMediaElementSource(audio);
      eqFilters = EQ_FREQS.map((freq, i) => {
        const f = audioCtx.createBiquadFilter();
        f.type = i === 0 ? 'lowshelf' : i === EQ_FREQS.length - 1 ? 'highshelf' : 'peaking';
        f.frequency.value = freq;
        f.Q.value = 1.1;
        f.gain.value = state.settings.eqEnabled ? (state.settings.eqGains[i] || 0) : 0;
        return f;
      });
      let prev = source;
      for (const f of eqFilters) {
        prev.connect(f);
        prev = f;
      }
      prev.connect(audioCtx.destination);
      eqConnected = true;
    } catch (e) {
      console.warn('WebAudio EQ init:', e);
    }
  }

  function syncEqualizerGains() {
    if (state.settings.eqEnabled && !eqConnected) {
      ensureEqualizerGraph();
    }
    if (audioCtx && audioCtx.state === 'suspended' && state.playing) {
      audioCtx.resume().catch(() => {});
    }
    if (!eqConnected) return;
    eqFilters.forEach((f, i) => {
      f.gain.value = state.settings.eqEnabled ? (state.settings.eqGains[i] || 0) : 0;
    });
  }

  // -------------------- Helpers
  function esc(str) {
    return String(str ?? '')
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;');
  }

  function newId() {
    return Date.now().toString(36) + Math.random().toString(36).slice(2, 8);
  }

  function fmtDur(sec) {
    if (!Number.isFinite(sec) || sec < 0) sec = 0;
    const total = Math.floor(sec);
    const h = Math.floor(total / 3600);
    const m = Math.floor((total % 3600) / 60);
    const s = String(total % 60).padStart(2, '0');
    return h > 0 ? `${h}:${String(m).padStart(2, '0')}:${s}` : `${m}:${s}`;
  }

  function gradientFor(seed) {
    const s = String(seed || 'music');
    let h = 0;
    for (let i = 0; i < s.length; i++) h = (h * 31 + s.charCodeAt(i)) & 0x7fffffff;
    return GRADIENTS[h % GRADIENTS.length];
  }

  function coverHtml(trackOrObj, size = 48, radius = 6, customGrad = null, iconSvg = ICONS.note) {
    const art = trackOrObj?.artDataUrl || trackOrObj?.imageUrl || null;
    const seed = trackOrObj?.seed || `${trackOrObj?.artist || ''}-${trackOrObj?.album || trackOrObj?.title || ''}`;
    const [c1, c2] = customGrad || gradientFor(seed);
    if (art) {
      return `<div class="cover" style="width:${size}px;height:${size}px;border-radius:${radius}px;background:linear-gradient(135deg,${c1},${c2})"><img src="${esc(art)}" alt="" loading="lazy" /></div>`;
    }
    return `<div class="cover" style="width:${size}px;height:${size}px;border-radius:${radius}px;background:linear-gradient(135deg,${c1},${c2})">${iconSvg}</div>`;
  }

  let toastTimer = null;
  function showToast(msg) {
    elToast.textContent = msg;
    elToast.classList.remove('hidden');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => elToast.classList.add('hidden'), 2600);
  }

  function setBusy(label) {
    if (!label) {
      elBusy.classList.add('hidden');
    } else {
      elBusyLabel.textContent = label;
      elBusy.classList.remove('hidden');
    }
  }

  function byId(id) {
    return state.tracks.find((t) => t.id === id) || null;
  }

  function currentTrack() {
    if (state.queuePos < 0 || state.queuePos >= state.queue.length) return null;
    return byId(state.queue[state.queuePos]);
  }

  function isFav(id) {
    return state.favorites.includes(id);
  }

  async function saveMetaAll() {
    await Promise.all([
      OfflineDB.setMeta('playlists', state.playlists),
      OfflineDB.setMeta('favorites', state.favorites),
      OfflineDB.setMeta('recent', state.recent),
      OfflineDB.setMeta('settings', state.settings)
    ]);
  }

  // -------------------- Import Audio & LRC Files
  async function handleImportFiles(fileList) {
    const files = Array.from(fileList || []);
    if (!files.length) return;

    const lrcFiles = [];
    const audioFiles = [];
    for (const f of files) {
      const ext = (f.name.split('.').pop() || '').toLowerCase();
      if (ext === 'lrc' || ext === 'txt') {
        lrcFiles.push(f);
      } else {
        audioFiles.push(f);
      }
    }

    let added = 0;
    for (let i = 0; i < audioFiles.length; i++) {
      const f = audioFiles[i];
      setBusy(`Mengimpor ${i + 1}/${audioFiles.length}: ${f.name}`);
      try {
        const dup = state.tracks.find((t) => t.fileName === f.name && t.fileSize === f.size);
        if (dup) continue;

        const buf = await f.arrayBuffer();
        const id3 = OfflineDB.parseID3(buf);
        const guess = OfflineDB.guessFromFileName(f.name);
        const blob = new Blob([buf], { type: f.type || 'audio/mpeg' });
        const duration = await OfflineDB.probeAudioDuration(blob);

        const track = {
          id: newId(),
          title: id3.title || guess.title || f.name,
          artist: id3.artist || guess.artist || 'Artis tidak dikenal',
          album: id3.album || 'Koleksi Offline',
          duration,
          artDataUrl: id3.artDataUrl || null,
          lyricsText: id3.lyrics || null,
          source: 'import',
          license: null,
          addedAt: Date.now(),
          playCount: 0,
          lastPlayedAt: null,
          fileName: f.name,
          fileSize: f.size,
          mimeType: f.type || 'audio/mpeg'
        };
        await OfflineDB.putTrack(track, buf, track.mimeType);
        state.tracks.push(track);
        added++;
      } catch (err) {
        console.error('Gagal impor:', f.name, err);
      }
    }

    let lrcMatched = 0;
    for (const lf of lrcFiles) {
      try {
        const text = await lf.text();
        const base = lf.name.replace(/\.[^.]+$/, '').trim().toLowerCase();
        const match = state.tracks.find((t) => {
          const tb = (t.fileName || '').replace(/\.[^.]+$/, '').trim().toLowerCase();
          return tb === base || t.title.toLowerCase() === base;
        });
        if (match) {
          match.lyricsText = text;
          await OfflineDB.updateTrackMeta(match);
          if (currentTrack()?.id === match.id) {
            state.parsedLyrics = OfflineDB.parseLrc(text);
          }
          lrcMatched++;
        }
      } catch (_) {}
    }

    setBusy(null);
    renderAll();
    if (added > 0) {
      showToast(`${added} lagu tersimpan untuk diputar 100% offline!`);
    } else if (lrcMatched > 0) {
      showToast(`${lrcMatched} file lirik berhasil dipasangkan.`);
    } else {
      showToast('File sudah ada di koleksi offline.');
    }
  }

  // -------------------- Audio Playback & Lock Screen MediaSession
  async function loadAndPlayCurrent() {
    const t = currentTrack();
    if (!t) return;

    const blob = await OfflineDB.getAudioBlob(t.id);
    if (!blob) {
      showToast('Data audio lagu ini tidak ditemukan.');
      return;
    }

    if (state.currentObjectUrl) {
      URL.revokeObjectURL(state.currentObjectUrl);
    }
    state.currentObjectUrl = URL.createObjectURL(blob);
    audio.src = state.currentObjectUrl;
    state.parsedLyrics = t.lyricsText ? OfflineDB.parseLrc(t.lyricsText) : null;
    state.lastLyricIdx = -1;

    syncEqualizerGains();

    try {
      await audio.play();
      state.playing = true;
    } catch (e) {
      state.playing = false;
      console.warn('Autoplay menunggu interaksi:', e);
    }

    // Tandai diputar
    t.playCount = (t.playCount || 0) + 1;
    t.lastPlayedAt = Date.now();
    OfflineDB.updateTrackMeta(t).catch(() => {});
    state.recent = [t.id, ...state.recent.filter((id) => id !== t.id)].slice(0, 50);
    OfflineDB.setMeta('recent', state.recent).catch(() => {});

    updateMediaSession(t);
    renderAll();
  }

  function playTrackList(tracks, index = 0, shuffle = false) {
    if (!tracks || !tracks.length) return;
    const ids = tracks.map((t) => t.id);
    state.baseQueue = [...ids];
    state.shuffle = shuffle;

    if (shuffle) {
      const startId = ids[Math.max(0, Math.min(index, ids.length - 1))];
      const rest = ids.filter((id) => id !== startId);
      for (let i = rest.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        [rest[i], rest[j]] = [rest[j], rest[i]];
      }
      state.queue = [startId, ...rest];
      state.queuePos = 0;
    } else {
      state.queue = [...ids];
      state.queuePos = Math.max(0, Math.min(index, ids.length - 1));
    }
    loadAndPlayCurrent();
  }

  function togglePlay() {
    if (!currentTrack()) {
      if (state.tracks.length) playTrackList(sortedTracks('title'), 0, false);
      return;
    }
    if (audioCtx && audioCtx.state === 'suspended') {
      audioCtx.resume().catch(() => {});
    }
    if (audio.paused) {
      audio.play().then(() => {
        state.playing = true;
        renderMiniAndNp();
      }).catch(() => {});
    } else {
      audio.pause();
      state.playing = false;
      renderMiniAndNp();
    }
  }

  function nextTrack(fromEnded = false) {
    if (!state.queue.length) return;
    if (fromEnded && state.sleepMode === 'end') {
      cancelSleepTimer();
      audio.pause();
      state.playing = false;
      renderMiniAndNp();
      showToast('Sleep Timer: berhenti di akhir lagu.');
      return;
    }
    if (fromEnded && state.settings.repeat === 'one') {
      audio.currentTime = 0;
      audio.play().catch(() => {});
      return;
    }
    if (state.queuePos + 1 < state.queue.length) {
      state.queuePos++;
      loadAndPlayCurrent();
    } else if (state.settings.repeat === 'all') {
      state.queuePos = 0;
      loadAndPlayCurrent();
    } else {
      audio.pause();
      audio.currentTime = 0;
      state.playing = false;
      renderMiniAndNp();
    }
  }

  function prevTrack() {
    if (!state.queue.length) return;
    if (audio.currentTime > 3 || state.queuePos <= 0) {
      audio.currentTime = 0;
    } else {
      state.queuePos--;
      loadAndPlayCurrent();
    }
  }

  function toggleShuffle() {
    const cur = currentTrack();
    state.shuffle = !state.shuffle;
    if (state.shuffle && state.queue.length > 1) {
      const curId = cur?.id;
      const rest = state.baseQueue.filter((id) => id !== curId);
      for (let i = rest.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        [rest[i], rest[j]] = [rest[j], rest[i]];
      }
      state.queue = curId ? [curId, ...rest] : rest;
      state.queuePos = 0;
    } else if (!state.shuffle && state.baseQueue.length) {
      state.queue = [...state.baseQueue];
      state.queuePos = cur ? Math.max(0, state.queue.indexOf(cur.id)) : 0;
    }
    renderMiniAndNp();
  }

  function cycleRepeat() {
    const order = ['off', 'all', 'one'];
    const idx = (order.indexOf(state.settings.repeat) + 1) % order.length;
    state.settings.repeat = order[idx];
    OfflineDB.setMeta('settings', state.settings).catch(() => {});
    renderMiniAndNp();
  }

  function updateMediaSession(track) {
    if (!('mediaSession' in navigator) || !track) return;
    try {
      const artwork = track.artDataUrl
        ? [{ src: track.artDataUrl, sizes: '512x512', type: 'image/jpeg' }]
        : [{ src: './icons/icon-512.png', sizes: '512x512', type: 'image/png' }];
      navigator.mediaSession.metadata = new MediaMetadata({
        title: track.title,
        artist: track.artist,
        album: track.album,
        artwork
      });
      navigator.mediaSession.setActionHandler('play', () => togglePlay());
      navigator.mediaSession.setActionHandler('pause', () => togglePlay());
      navigator.mediaSession.setActionHandler('previoustrack', () => prevTrack());
      navigator.mediaSession.setActionHandler('nexttrack', () => nextTrack(false));
      navigator.mediaSession.setActionHandler('seekto', (d) => {
        if (typeof d.seekTime === 'number') audio.currentTime = d.seekTime;
      });
    } catch (_) {}
  }

  audio.addEventListener('play', () => {
    state.playing = true;
    renderMiniAndNp();
  });
  audio.addEventListener('pause', () => {
    state.playing = false;
    renderMiniAndNp();
  });
  audio.addEventListener('ended', () => nextTrack(true));
  audio.addEventListener('loadedmetadata', () => {
    const t = currentTrack();
    if (t && Number.isFinite(audio.duration) && audio.duration > 0 && !t.duration) {
      t.duration = audio.duration;
      OfflineDB.updateTrackMeta(t).catch(() => {});
    }
    updateProgressUI();
  });
  audio.addEventListener('timeupdate', () => updateProgressUI());

  // -------------------- Sleep Timer
  function startSleepTimer(minutes) {
    cancelSleepTimer();
    state.sleepMode = 'timer';
    state.sleepAt = Date.now() + minutes * 60 * 1000;
    state.sleepInterval = setInterval(async () => {
      const left = state.sleepAt - Date.now();
      if (left <= 0) {
        cancelSleepTimer();
        const orig = audio.volume;
        for (let i = 8; i >= 0; i--) {
          audio.volume = (orig * i) / 8;
          await new Promise((r) => setTimeout(r, 200));
        }
        audio.pause();
        audio.volume = orig;
        state.playing = false;
        renderMiniAndNp();
        showToast('Sleep Timer selesai — musik dijeda.');
      } else if (state.npOpen) {
        const pill = document.getElementById('np-sleep-label');
        if (pill) pill.textContent = fmtDur(left / 1000);
      }
    }, 1000);
    showToast(`Sleep Timer diatur ${minutes} menit.`);
    renderMiniAndNp();
  }

  function cancelSleepTimer() {
    if (state.sleepInterval) clearInterval(state.sleepInterval);
    state.sleepInterval = null;
    state.sleepMode = 'off';
    state.sleepAt = 0;
  }

  // -------------------- Sorting & Filtering Helpers
  function sortedTracks(mode = 'title') {
    const arr = [...state.tracks];
    if (mode === 'newest') arr.sort((a, b) => (b.addedAt || 0) - (a.addedAt || 0));
    else if (mode === 'mostPlayed') arr.sort((a, b) => (b.playCount || 0) - (a.playCount || 0));
    else if (mode === 'artist') arr.sort((a, b) => a.artist.localeCompare(b.artist) || a.title.localeCompare(b.title));
    else arr.sort((a, b) => a.title.localeCompare(b.title));
    return arr;
  }

  function groupBy(field) {
    const map = new Map();
    for (const t of state.tracks) {
      const k = t[field] || 'Tidak dikenal';
      if (!map.has(k)) map.set(k, []);
      map.get(k).push(t);
    }
    return [...map.entries()].sort((a, b) => a[0].localeCompare(b[0]));
  }

  // -------------------- Rendering: Track Row
  function renderTrackRows(tracks, playlistId = null) {
    const curId = currentTrack()?.id;
    return tracks
      .map((t, idx) => {
        const isCur = t.id === curId;
        const fav = isFav(t.id);
        return `
        <div class="track-row ${isCur ? 'current' : ''}" data-play-idx="${idx}">
          ${coverHtml(t, 48, 6)}
          <div class="track-info">
            <div class="track-title">${esc(t.title)}</div>
            <div class="track-sub">
              ${t.lyricsText ? '<span class="badge">LIRIK</span>' : ''}
              ${t.source === 'jamendo' ? '<span class="badge cc">CC</span>' : ''}
              <span>${esc(t.artist)}</span>
            </div>
          </div>
          <div class="track-right">
            ${fav ? `<span style="color:var(--green);display:flex;width:16px;height:16px">${ICONS.heart}</span>` : ''}
            ${t.duration ? `<span>${fmtDur(t.duration)}</span>` : ''}
            <button class="icon-btn" data-track-menu="${esc(t.id)}" data-pl-ctx="${esc(playlistId || '')}" type="button" aria-label="Opsi lagu">${ICONS.more}</button>
          </div>
        </div>`;
      })
      .join('');
  }

  function bindTrackRowEvents(container, contextTracks) {
    container.querySelectorAll('[data-play-idx]').forEach((row) => {
      row.addEventListener('click', (e) => {
        if (e.target.closest('[data-track-menu]')) return;
        const idx = parseInt(row.getAttribute('data-play-idx'), 10) || 0;
        const tapped = contextTracks[idx];
        if (tapped && currentTrack()?.id === tapped.id) {
          togglePlay();
        } else {
          playTrackList(contextTracks, idx, false);
        }
      });
    });
    container.querySelectorAll('[data-track-menu]').forEach((btn) => {
      btn.addEventListener('click', (e) => {
        e.stopPropagation();
        const id = btn.getAttribute('data-track-menu');
        const plId = btn.getAttribute('data-pl-ctx') || null;
        const t = byId(id);
        if (t) openTrackActionsSheet(t, plId);
      });
    });
  }

  // -------------------- Rendering: Screens
  function greeting() {
    const h = new Date().getHours();
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 19) return 'Selamat sore';
    return 'Selamat malam';
  }

  function isStandaloneMode() {
    return (
      window.navigator.standalone === true ||
      window.matchMedia('(display-mode: standalone)').matches
    );
  }

  function renderHome() {
    const showInstallTip = !isStandaloneMode() && !state.settings.hideIosBanner;
    const bannerHtml = showInstallTip
      ? `<div class="ios-banner">
          <div style="flex:1">
            <strong>Pasang jadi Aplikasi iPhone:</strong> Di Safari, ketuk tombol <b>Share (⬆️)</b> di bawah lalu pilih <b>"Tambah ke Layar Utama" (Add to Home Screen)</b> agar terbuka layar penuh &amp; permanen offline.
          </div>
          <button class="icon-btn" id="dismiss-ios-tip" type="button" style="width:28px;height:28px">${ICONS.close}</button>
        </div>`
      : '';

    if (!state.tracks.length) {
      elScreen.innerHTML = `
        <div class="app-header">
          <h1>${greeting()}</h1>
          <div class="header-actions">
            <button class="icon-btn" id="btn-top-import" type="button" title="Impor Lagu">${ICONS.plus}</button>
            <button class="icon-btn" id="btn-top-settings" type="button" title="Pengaturan">${ICONS.tune}</button>
          </div>
        </div>
        ${bannerHtml}
        <div class="hero-card">
          <div style="width:46px;height:46px;border-radius:12px;background:rgba(0,0,0,0.28);display:flex;align-items:center;justify-content:center">${ICONS.note}</div>
          <h2>Koleksi Musik Offline di iPhone Kamu</h2>
          <p>Putar musik 100% tanpa internet &amp; tanpa batas 7 hari. Mendukung MP3, M4A, FLAC, WAV, OGG, lirik sinkron (.lrc), kontrol Lock Screen iPhone, Equalizer 5-pita, dan Sleep Timer.</p>
          <div class="hero-actions">
            <button class="btn-primary white" id="btn-hero-import" type="button">${ICONS.plus} Pilih Lagu dari File iPhone</button>
            <button class="btn-outline" id="btn-hero-discover" type="button">Musik Gratis Legal</button>
          </div>
        </div>`;
      elScreen.querySelector('#btn-top-import')?.addEventListener('click', () => elFilePicker.click());
      elScreen.querySelector('#btn-hero-import')?.addEventListener('click', () => elFilePicker.click());
      elScreen.querySelector('#btn-top-settings')?.addEventListener('click', openSettingsSheet);
      elScreen.querySelector('#btn-hero-discover')?.addEventListener('click', () => switchTab('discover'));
      elScreen.querySelector('#dismiss-ios-tip')?.addEventListener('click', () => {
        state.settings.hideIosBanner = true;
        saveMetaAll();
        renderHome();
      });
      return;
    }

    const allSorted = sortedTracks('title');
    const added = sortedTracks('newest').slice(0, 10);
    const recentTracks = state.recent.map(byId).filter(Boolean).slice(0, 10);
    const topTracks = sortedTracks('mostPlayed').filter((t) => t.playCount > 0).slice(0, 5);

    elScreen.innerHTML = `
      <div class="app-header">
        <h1>${greeting()}</h1>
        <div class="header-actions">
          <button class="icon-btn" id="btn-top-import" type="button" title="Tambah Lagu">${ICONS.plus}</button>
          <button class="icon-btn" id="btn-top-settings" type="button" title="Pengaturan & EQ">${ICONS.tune}</button>
        </div>
      </div>
      ${bannerHtml}
      <div class="quick-grid">
        <div class="quick-card" id="qc-fav">
          <div class="quick-icon" style="background:linear-gradient(135deg,#450af5,#8e8ee5)">${ICONS.heart}</div>
          <div class="quick-meta"><div class="quick-title">Lagu Disukai</div><div class="quick-sub">${state.favorites.length} lagu</div></div>
        </div>
        <div class="quick-card" id="qc-shuffle">
          <div class="quick-icon" style="background:linear-gradient(135deg,#1db954,#0b5e28)">${ICONS.shuffle}</div>
          <div class="quick-meta"><div class="quick-title">Putar Acak</div><div class="quick-sub">${allSorted.length} lagu</div></div>
        </div>
        <div class="quick-card" id="qc-recent">
          <div class="quick-icon" style="background:linear-gradient(135deg,#00b4db,#00527a)">${ICONS.history}</div>
          <div class="quick-meta"><div class="quick-title">Baru Diputar</div><div class="quick-sub">${recentTracks.length} riwayat</div></div>
        </div>
        <div class="quick-card" id="qc-top">
          <div class="quick-icon" style="background:linear-gradient(135deg,#f7971e,#8a3b00)">${ICONS.fire}</div>
          <div class="quick-meta"><div class="quick-title">Sering Diputar</div><div class="quick-sub">Top favoritmu</div></div>
        </div>
      </div>

      ${recentTracks.length ? `
        <div class="sec-head"><h3>Lanjutkan Mendengarkan</h3></div>
        <div class="h-scroll" id="hs-recent">
          ${recentTracks.map((t, i) => `
            <div class="h-card" data-h-idx="${i}">
              ${coverHtml(t, 128, 10)}
              <div class="h-card-title">${esc(t.title)}</div>
              <div class="h-card-sub">${esc(t.artist)}</div>
            </div>`).join('')}
        </div>` : ''}

      <div class="sec-head">
        <h3>Baru Ditambahkan</h3>
        <button class="link-btn" id="go-lib-all" type="button">Koleksi</button>
      </div>
      <div class="h-scroll" id="hs-added">
        ${added.map((t, i) => `
          <div class="h-card" data-h-idx="${i}">
            ${coverHtml(t, 128, 10)}
            <div class="h-card-title">${esc(t.title)}</div>
            <div class="h-card-sub">${esc(t.artist)}</div>
          </div>`).join('')}
      </div>

      ${topTracks.length ? `
        <div class="sec-head"><h3>Paling Sering Diputar</h3></div>
        <div id="home-top-list">${renderTrackRows(topTracks)}</div>
      ` : ''}

      <div class="sec-head">
        <h3>Semua Lagu (${allSorted.length})</h3>
        <button class="link-btn" id="go-lib-songs" type="button">Lihat semua</button>
      </div>
      <div id="home-all-list">${renderTrackRows(allSorted.slice(0, 12))}</div>
    `;

    elScreen.querySelector('#btn-top-import')?.addEventListener('click', () => elFilePicker.click());
    elScreen.querySelector('#btn-top-settings')?.addEventListener('click', openSettingsSheet);
    elScreen.querySelector('#dismiss-ios-tip')?.addEventListener('click', () => {
      state.settings.hideIosBanner = true;
      saveMetaAll();
      renderHome();
    });
    elScreen.querySelector('#qc-shuffle')?.addEventListener('click', () => playTrackList(allSorted, 0, true));
    elScreen.querySelector('#qc-fav')?.addEventListener('click', () =>
      openCollectionView('Lagu yang Disukai', 'Koleksi Favorit', ['#450af5', '#8e8ee5'], () =>
        state.favorites.map(byId).filter(Boolean)
      )
    );
    elScreen.querySelector('#qc-recent')?.addEventListener('click', () =>
      openCollectionView('Baru Diputar', 'Riwayat Pemutaran', ['#00b4db', '#00527a'], () =>
        state.recent.map(byId).filter(Boolean)
      )
    );
    elScreen.querySelector('#qc-top')?.addEventListener('click', () =>
      openCollectionView('Paling Sering Diputar', 'Statistik Offline', ['#f7971e', '#8a3b00'], () =>
        sortedTracks('mostPlayed').filter((t) => t.playCount > 0)
      )
    );
    elScreen.querySelector('#go-lib-all')?.addEventListener('click', () => switchTab('library'));
    elScreen.querySelector('#go-lib-songs')?.addEventListener('click', () => {
      state.libFilter = 'songs';
      switchTab('library');
    });

    elScreen.querySelectorAll('#hs-recent [data-h-idx]').forEach((card) => {
      card.addEventListener('click', () => playTrackList(recentTracks, +card.dataset.hIdx, false));
    });
    elScreen.querySelectorAll('#hs-added [data-h-idx]').forEach((card) => {
      card.addEventListener('click', () => playTrackList(added, +card.dataset.hIdx, false));
    });
    const topEl = elScreen.querySelector('#home-top-list');
    if (topEl) bindTrackRowEvents(topEl, topTracks);
    const allEl = elScreen.querySelector('#home-all-list');
    if (allEl) bindTrackRowEvents(allEl, allSorted);
  }

  function renderSearch() {
    const q = state.searchQuery.trim().toLowerCase();
    const matchedTracks = q
      ? state.tracks.filter(
          (t) =>
            t.title.toLowerCase().includes(q) ||
            t.artist.toLowerCase().includes(q) ||
            t.album.toLowerCase().includes(q)
        )
      : [];
    const matchedPl = q
      ? state.playlists.filter((p) => p.name.toLowerCase().includes(q))
      : [];

    const lrcCount = state.tracks.filter((t) => !!t.lyricsText).length;
    const ccCount = state.tracks.filter((t) => t.source === 'jamendo').length;

    elScreen.innerHTML = `
      <div class="app-header"><h1>Cari</h1></div>
      <div class="search-box">
        <input id="search-input" class="input-field" type="search" placeholder="Judul lagu, artis, album, playlist…" value="${esc(state.searchQuery)}" />
        ${state.searchQuery ? `<button id="search-clear" class="icon-btn search-clear" type="button">${ICONS.close}</button>` : ''}
      </div>
      <div id="search-body">
        ${
          !q
            ? `<div class="cat-grid">
                <div class="cat-card" data-cat="fav" style="background:linear-gradient(135deg,#450af5,#8e2de2)"><h4>Lagu Disukai</h4><span>${state.favorites.length} lagu</span></div>
                <div class="cat-card" data-cat="lrc" style="background:linear-gradient(135deg,#1db954,#0e5a2a)"><h4>Dengan Lirik</h4><span>${lrcCount} lagu</span></div>
                <div class="cat-card" data-cat="new" style="background:linear-gradient(135deg,#e91429,#7b0a16)"><h4>Baru Ditambah</h4><span>${state.tracks.length} lagu</span></div>
                <div class="cat-card" data-cat="top" style="background:linear-gradient(135deg,#f7971e,#934400)"><h4>Sering Diputar</h4><span>Top koleksi</span></div>
                <div class="cat-card" data-cat="cc" style="background:linear-gradient(135deg,#00b4db,#00527a)"><h4>Unduhan Jamendo</h4><span>${ccCount} lagu CC</span></div>
                <div class="cat-card" data-cat="rec" style="background:linear-gradient(135deg,#ec008c,#6e0b45)"><h4>Baru Diputar</h4><span>${state.recent.length} lagu</span></div>
              </div>`
            : !matchedTracks.length && !matchedPl.length
              ? `<p style="text-align:center;color:var(--text-sub);padding:32px">Tidak ada hasil untuk "${esc(state.searchQuery)}".</p>`
              : `
                ${matchedPl.map((p) => `
                  <div class="track-row" data-open-pl="${esc(p.id)}">
                    ${coverHtml({ seed: p.name }, 46, 6)}
                    <div class="track-info">
                      <div class="track-title">${esc(p.name)}</div>
                      <div class="track-sub">Playlist • ${p.trackIds.length} lagu</div>
                    </div>
                  </div>`).join('')}
                <div id="search-tracks">${renderTrackRows(matchedTracks)}</div>
              `
        }
      </div>`;

    const input = elScreen.querySelector('#search-input');
    input?.addEventListener('input', (e) => {
      const pos = e.target.selectionStart;
      state.searchQuery = e.target.value;
      renderSearch();
      const nextInput = elScreen.querySelector('#search-input');
      if (nextInput) {
        nextInput.focus();
        nextInput.setSelectionRange(pos, pos);
      }
    });
    elScreen.querySelector('#search-clear')?.addEventListener('click', () => {
      state.searchQuery = '';
      renderSearch();
    });
    elScreen.querySelectorAll('[data-open-pl]').forEach((el) => {
      el.addEventListener('click', () => openPlaylistView(el.dataset.openPl));
    });
    const st = elScreen.querySelector('#search-tracks');
    if (st) bindTrackRowEvents(st, matchedTracks);

    const catActions = {
      fav: () => openCollectionView('Lagu yang Disukai', 'Koleksi Favorit', ['#450af5', '#8e2de2'], () => state.favorites.map(byId).filter(Boolean)),
      lrc: () => openCollectionView('Dengan Lirik (.lrc)', 'Lirik Sinkron', ['#1db954', '#0e5a2a'], () => state.tracks.filter((t) => !!t.lyricsText)),
      new: () => openCollectionView('Baru Ditambahkan', 'Koleksi Offline', ['#e91429', '#7b0a16'], () => sortedTracks('newest')),
      top: () => openCollectionView('Paling Sering Diputar', 'Statistik Offline', ['#f7971e', '#934400'], () => sortedTracks('mostPlayed').filter((t) => t.playCount > 0)),
      cc: () => openCollectionView('Unduhan Jamendo', 'Creative Commons', ['#00b4db', '#00527a'], () => state.tracks.filter((t) => t.source === 'jamendo')),
      rec: () => openCollectionView('Baru Diputar', 'Riwayat', ['#ec008c', '#6e0b45'], () => state.recent.map(byId).filter(Boolean))
    };
    elScreen.querySelectorAll('[data-cat]').forEach((c) => {
      c.addEventListener('click', () => catActions[c.dataset.cat]?.());
    });
  }

  function renderLibrary() {
    const filters = [
      ['all', 'Semua'],
      ['playlists', 'Playlist'],
      ['songs', `Lagu (${state.tracks.length})`],
      ['artists', 'Artis'],
      ['albums', 'Album']
    ];
    const songs = sortedTracks(state.libSort);

    let bodyHtml = '';
    const favRow = `
      <div class="track-row" id="lib-fav-row">
        ${coverHtml({ seed: 'fav' }, 52, 8, ['#450af5', '#8e8ee5'], ICONS.heart)}
        <div class="track-info">
          <div class="track-title">Lagu yang Disukai</div>
          <div class="track-sub">Playlist disematkan • ${state.favorites.length} lagu</div>
        </div>
      </div>`;

    const plRows = state.playlists
      .map((p) => {
        const valid = p.trackIds.map(byId).filter(Boolean);
        return `
        <div class="track-row" data-open-pl="${esc(p.id)}">
          ${coverHtml({ seed: p.name, artDataUrl: valid[0]?.artDataUrl }, 52, 8)}
          <div class="track-info">
            <div class="track-title">${esc(p.name)}</div>
            <div class="track-sub">Playlist • ${valid.length} lagu</div>
          </div>
        </div>`;
      })
      .join('');

    if (state.libFilter === 'playlists') {
      bodyHtml = `
        ${favRow}
        <div class="track-row" id="btn-create-pl-row">
          <div class="cover" style="width:52px;height:52px;border-radius:8px;color:var(--green)">${ICONS.plus}</div>
          <div class="track-info"><div class="track-title">Buat playlist baru</div></div>
        </div>
        ${plRows}`;
    } else if (state.libFilter === 'artists' || state.libFilter === 'albums') {
      const isArtist = state.libFilter === 'artists';
      const groups = groupBy(isArtist ? 'artist' : 'album');
      bodyHtml = groups.length
        ? groups
            .map(
              ([name, list], idx) => `
            <div class="track-row" data-group-idx="${idx}">
              ${coverHtml({ seed: name, artDataUrl: list[0]?.artDataUrl }, 52, isArtist ? 26 : 8)}
              <div class="track-info">
                <div class="track-title">${esc(name)}</div>
                <div class="track-sub">${isArtist ? 'Artis' : 'Album'} • ${list.length} lagu</div>
              </div>
            </div>`
            )
            .join('')
        : `<p style="text-align:center;color:var(--text-sub);padding:32px">Belum ada data di koleksi.</p>`;
    } else {
      bodyHtml = `
        ${state.libFilter === 'all' ? favRow + plRows : ''}
        <div style="display:flex;align-items:center;justify-content:space-between;padding:8px 16px">
          <select id="lib-sort-sel" style="background:var(--surface-elev);color:var(--text);border:none;padding:6px 10px;border-radius:8px;font-size:13px;font-weight:600">
            <option value="title" ${state.libSort === 'title' ? 'selected' : ''}>Judul (A–Z)</option>
            <option value="newest" ${state.libSort === 'newest' ? 'selected' : ''}>Terbaru ditambahkan</option>
            <option value="mostPlayed" ${state.libSort === 'mostPlayed' ? 'selected' : ''}>Paling sering diputar</option>
            <option value="artist" ${state.libSort === 'artist' ? 'selected' : ''}>Nama artis</option>
          </select>
          ${songs.length ? `<button class="btn-tonal" id="lib-shuffle-all" type="button" style="padding:7px 14px">${ICONS.shuffle} Acak</button>` : ''}
        </div>
        ${
          songs.length
            ? `<div id="lib-songs-list">${renderTrackRows(songs)}</div>`
            : `<div style="text-align:center;padding:30px">
                <p style="color:var(--text-sub)">Belum ada lagu di koleksi offline.</p>
                <button class="btn-primary" id="lib-empty-import" type="button">${ICONS.plus} Impor Lagu dari File iPhone</button>
              </div>`
        }`;
    }

    elScreen.innerHTML = `
      <div class="app-header">
        <h1>Koleksi Kamu</h1>
        <div class="header-actions">
          <button class="icon-btn" id="btn-new-pl" type="button" title="Playlist Baru">${ICONS.queue}</button>
          <button class="icon-btn" id="btn-lib-import" type="button" title="Impor Lagu">${ICONS.plus}</button>
        </div>
      </div>
      <div class="chips-row">
        ${filters
          .map(
            ([k, label]) =>
              `<button class="chip ${state.libFilter === k ? 'active' : ''}" data-lib-f="${k}" type="button">${esc(label)}</button>`
          )
          .join('')}
      </div>
      ${bodyHtml}`;

    elScreen.querySelector('#btn-lib-import')?.addEventListener('click', () => elFilePicker.click());
    elScreen.querySelector('#lib-empty-import')?.addEventListener('click', () => elFilePicker.click());
    elScreen.querySelector('#btn-new-pl')?.addEventListener('click', () => promptCreatePlaylist());
    elScreen.querySelector('#btn-create-pl-row')?.addEventListener('click', () => promptCreatePlaylist());
    elScreen.querySelectorAll('[data-lib-f]').forEach((b) => {
      b.addEventListener('click', () => {
        state.libFilter = b.dataset.libF;
        renderLibrary();
      });
    });
    elScreen.querySelector('#lib-sort-sel')?.addEventListener('change', (e) => {
      state.libSort = e.target.value;
      renderLibrary();
    });
    elScreen.querySelector('#lib-shuffle-all')?.addEventListener('click', () => playTrackList(songs, 0, true));
    elScreen.querySelector('#lib-fav-row')?.addEventListener('click', () =>
      openCollectionView('Lagu yang Disukai', 'Koleksi Favorit', ['#450af5', '#8e8ee5'], () =>
        state.favorites.map(byId).filter(Boolean)
      )
    );
    elScreen.querySelectorAll('[data-open-pl]').forEach((el) => {
      el.addEventListener('click', () => openPlaylistView(el.dataset.openPl));
    });

    if (state.libFilter === 'artists' || state.libFilter === 'albums') {
      const isArtist = state.libFilter === 'artists';
      const groups = groupBy(isArtist ? 'artist' : 'album');
      elScreen.querySelectorAll('[data-group-idx]').forEach((el) => {
        el.addEventListener('click', () => {
          const [name] = groups[+el.dataset.groupIdx];
          openCollectionView(name, isArtist ? 'Artis' : 'Album', gradientFor(name), () =>
            state.tracks.filter((t) => t[isArtist ? 'artist' : 'album'] === name)
          );
        });
      });
    }

    const listEl = elScreen.querySelector('#lib-songs-list');
    if (listEl) bindTrackRowEvents(listEl, songs);
  }

  function openCollectionView(title, subtitle, grad, selectorFn) {
    state.subView = { type: 'collection', title, subtitle, grad, selectorFn };
    renderScreen();
  }

  function openPlaylistView(playlistId) {
    state.subView = { type: 'playlist', playlistId };
    renderScreen();
  }

  function renderSubView() {
    const sv = state.subView;
    if (!sv) return;

    if (sv.type === 'collection') {
      const tracks = sv.selectorFn();
      const [c1] = sv.grad || gradientFor(sv.title);
      const totalSec = tracks.reduce((s, t) => s + (t.duration || 0), 0);

      elScreen.innerHTML = `
        <div style="background:linear-gradient(180deg,${c1}88 0%,#121212 100%)">
          <div class="app-header">
            <button class="icon-btn" id="sv-back" type="button">${ICONS.back}</button>
            <h1 style="flex:1;font-size:18px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${esc(sv.title)}</h1>
          </div>
          <div class="col-hero">
            ${coverHtml({ seed: sv.title, artDataUrl: tracks[0]?.artDataUrl }, 112, 10, sv.grad)}
            <div style="min-width:0">
              <div style="font-size:11px;font-weight:700;color:var(--text-sub);letter-spacing:1px">${esc(sv.subtitle.toUpperCase())}</div>
              <div style="font-size:21px;font-weight:800;margin:4px 0 6px">${esc(sv.title)}</div>
              <div style="font-size:12.5px;color:var(--text-sub)">${tracks.length} lagu${totalSec > 0 ? ' • ' + fmtDur(totalSec) : ''}</div>
            </div>
          </div>
        </div>
        ${
          tracks.length
            ? `<div class="col-bar">
                <button class="btn-outline" id="sv-shuffle" type="button">${ICONS.shuffle} Acak</button>
                <button class="fab-play" id="sv-play" type="button">${ICONS.play}</button>
              </div>
              <div id="sv-list">${renderTrackRows(tracks)}</div>`
            : `<p style="text-align:center;color:var(--text-sub);padding:36px">Belum ada lagu di daftar ini.</p>`
        }`;

      elScreen.querySelector('#sv-back')?.addEventListener('click', () => {
        state.subView = null;
        renderScreen();
      });
      elScreen.querySelector('#sv-play')?.addEventListener('click', () => playTrackList(tracks, 0, false));
      elScreen.querySelector('#sv-shuffle')?.addEventListener('click', () => playTrackList(tracks, 0, true));
      const listEl = elScreen.querySelector('#sv-list');
      if (listEl) bindTrackRowEvents(listEl, tracks);
      return;
    }

    if (sv.type === 'playlist') {
      const pl = state.playlists.find((p) => p.id === sv.playlistId);
      if (!pl) {
        state.subView = null;
        renderScreen();
        return;
      }
      const tracks = pl.trackIds.map(byId).filter(Boolean);
      const [c1] = gradientFor(pl.name);

      elScreen.innerHTML = `
        <div style="background:linear-gradient(180deg,${c1}88 0%,#121212 100%)">
          <div class="app-header">
            <button class="icon-btn" id="sv-back" type="button">${ICONS.back}</button>
            <h1 style="flex:1;font-size:18px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${esc(pl.name)}</h1>
            <div class="header-actions">
              <button class="icon-btn" id="pl-add-songs" type="button" title="Tambah lagu">${ICONS.plus}</button>
              <button class="icon-btn" id="pl-rename" type="button" title="Ganti nama">${ICONS.edit}</button>
              <button class="icon-btn" id="pl-delete" type="button" title="Hapus playlist">${ICONS.trash}</button>
            </div>
          </div>
          <div class="col-hero">
            ${coverHtml({ seed: pl.name, artDataUrl: tracks[0]?.artDataUrl }, 106, 10)}
            <div>
              <div style="font-size:11px;font-weight:700;color:var(--text-sub)">PLAYLIST PRIBADI</div>
              <div style="font-size:21px;font-weight:800;margin:4px 0">${esc(pl.name)}</div>
              <div style="font-size:12.5px;color:var(--text-sub)">${tracks.length} lagu</div>
            </div>
          </div>
        </div>
        ${
          tracks.length
            ? `<div class="col-bar">
                <button class="btn-outline" id="sv-shuffle" type="button">${ICONS.shuffle} Acak</button>
                <button class="fab-play" id="sv-play" type="button">${ICONS.play}</button>
              </div>
              <div id="sv-list">${renderTrackRows(tracks, pl.id)}</div>`
            : `<div style="text-align:center;padding:36px">
                <p style="color:var(--text-sub)">Playlist ini masih kosong.</p>
                <button class="btn-primary" id="pl-empty-add" type="button">${ICONS.plus} Tambah Lagu</button>
              </div>`
        }`;

      elScreen.querySelector('#sv-back')?.addEventListener('click', () => {
        state.subView = null;
        renderScreen();
      });
      elScreen.querySelector('#sv-play')?.addEventListener('click', () => playTrackList(tracks, 0, false));
      elScreen.querySelector('#sv-shuffle')?.addEventListener('click', () => playTrackList(tracks, 0, true));
      elScreen.querySelector('#pl-add-songs')?.addEventListener('click', () => openPlaylistSongPicker(pl));
      elScreen.querySelector('#pl-empty-add')?.addEventListener('click', () => openPlaylistSongPicker(pl));
      elScreen.querySelector('#pl-rename')?.addEventListener('click', async () => {
        const next = prompt('Nama baru playlist:', pl.name);
        if (next && next.trim()) {
          pl.name = next.trim();
          await saveMetaAll();
          renderScreen();
        }
      });
      elScreen.querySelector('#pl-delete')?.addEventListener('click', async () => {
        if (confirm(`Hapus playlist "${pl.name}"? Lagu di dalamnya tetap aman.`)) {
          state.playlists = state.playlists.filter((x) => x.id !== pl.id);
          await saveMetaAll();
          state.subView = null;
          renderScreen();
        }
      });
      const listEl = elScreen.querySelector('#sv-list');
      if (listEl) bindTrackRowEvents(listEl, tracks);
    }
  }

  // -------------------- Discover / Jamendo Screen
  async function searchJamendo(query = state.jamendoQuery, tag = state.jamendoTag) {
    state.jamendoQuery = query;
    state.jamendoTag = tag;
    const cid = (state.settings.jamendoClientId || '').trim();
    if (!cid) {
      state.jamendoResults = [];
      renderScreen();
      return;
    }
    state.jamendoLoading = true;
    state.jamendoError = null;
    renderScreen();

    try {
      const params = new URLSearchParams({
        client_id: cid,
        format: 'json',
        limit: '25',
        audioformat: 'mp32',
        include: 'licenses',
        order: query.trim() ? 'relevance' : 'popularity_week'
      });
      if (query.trim()) params.set('search', query.trim());
      if (tag) params.set('fuzzytags', tag);

      const resp = await fetch(`https://api.jamendo.com/v3.0/tracks/?${params}`);
      const body = await resp.json();
      if (body?.headers?.status !== 'success') {
        throw new Error(body?.headers?.error_message || 'Client ID ditolak Jamendo');
      }
      state.jamendoResults = (body.results || []).filter((r) => r.audiodownload || r.audio);
    } catch (e) {
      state.jamendoError = `Gagal memuat Jamendo: ${e.message || e}`;
    } finally {
      state.jamendoLoading = false;
      renderScreen();
    }
  }

  async function downloadJamendoTrack(jt) {
    const jid = String(jt.id);
    if (state.jamendoDownloading[jid]) return;
    state.jamendoDownloading[jid] = true;
    renderScreen();

    try {
      const url = jt.audiodownload_allowed !== false && jt.audiodownload ? jt.audiodownload : jt.audio;
      const resp = await fetch(url);
      if (!resp.ok) throw new Error(`HTTP ${resp.status}`);
      const buf = await resp.arrayBuffer();

      let artDataUrl = null;
      const imgUrl = jt.album_image || jt.image;
      if (imgUrl) {
        try {
          const ir = await fetch(imgUrl);
          if (ir.ok) {
            const ib = new Uint8Array(await ir.arrayBuffer());
            if (ib.length < 900000) {
              let bin = '';
              for (let i = 0; i < ib.length; i += 0x8000) {
                bin += String.fromCharCode.apply(null, ib.subarray(i, i + 0x8000));
              }
              artDataUrl = `data:image/jpeg;base64,${btoa(bin)}`;
            }
          }
        } catch (_) {}
      }

      const track = {
        id: newId(),
        title: jt.name || 'Tanpa judul',
        artist: jt.artist_name || 'Artis Jamendo',
        album: jt.album_name || 'Single',
        duration: Number(jt.duration) || 0,
        artDataUrl,
        lyricsText: null,
        source: 'jamendo',
        license: jt.license_ccurl || jt.shareurl || null,
        addedAt: Date.now(),
        playCount: 0,
        lastPlayedAt: null,
        fileName: `${jt.artist_name} - ${jt.name}.mp3`,
        fileSize: buf.byteLength,
        mimeType: 'audio/mpeg'
      };
      await OfflineDB.putTrack(track, buf, 'audio/mpeg');
      state.tracks.push(track);
      showToast(`"${track.title}" tersimpan offline!`);
    } catch (e) {
      showToast(`Gagal mengunduh: ${e.message || e}`);
    } finally {
      delete state.jamendoDownloading[jid];
      renderScreen();
    }
  }

  function renderDiscover() {
    const hasKey = !!(state.settings.jamendoClientId || '').trim();
    elScreen.innerHTML = `
      <div class="app-header">
        <h1>Musik Gratis Legal</h1>
        <div class="header-actions">
          <button class="icon-btn" id="disc-import" type="button" title="Impor File">${ICONS.plus}</button>
        </div>
      </div>
      <div class="ios-banner" style="border-color:rgba(29,185,84,0.3)">
        <div>Internet hanya dipakai saat mencari/mengunduh. Setelah terunduh, lagu tersimpan di memori iPhone dan bisa diputar <b>100% offline (Mode Pesawat)</b>.</div>
      </div>

      <div class="sec-head">
        <h3>Katalog Jamendo (Creative Commons)</h3>
        <button class="link-btn" id="btn-jamendo-key" type="button">${hasKey ? 'Ubah ID' : 'Atur ID'}</button>
      </div>

      ${
        !hasKey
          ? `<div style="margin:0 16px 14px;padding:16px;background:var(--surface);border-radius:12px">
              <p style="margin:0 0 12px;font-size:13px;color:var(--text-sub);line-height:1.45">Masukkan <b>Jamendo Client ID</b> gratis (dari <i>devportal.jamendo.com</i>) untuk mencari &amp; mengunduh ribuan lagu CC sekali ketuk langsung ke koleksi offline.</p>
              <div style="display:flex;gap:8px;flex-wrap:wrap">
                <button class="btn-primary" id="btn-set-jid" type="button">Masukkan Client ID</button>
                <a class="btn-outline" href="https://devportal.jamendo.com/" target="_blank" rel="noopener">Daftar Gratis</a>
              </div>
            </div>`
          : `
            <div class="search-box">
              <input id="jam-q" class="input-field" type="search" placeholder="Cari lagu bebas royalti di Jamendo…" value="${esc(state.jamendoQuery)}" />
            </div>
            <div class="chips-row">
              ${JAMENDO_GENRES.map((g) => `<button class="chip ${state.jamendoTag === g ? 'active' : ''}" data-jam-g="${g}" type="button">${g ? g[0].toUpperCase() + g.slice(1) : 'Populer'}</button>`).join('')}
            </div>
            ${
              state.jamendoLoading
                ? `<div style="display:flex;justify-content:center;padding:28px"><div class="spinner-sm" style="width:26px;height:26px"></div></div>`
                : state.jamendoError
                  ? `<p style="color:var(--danger);padding:12px 16px;font-size:13px">${esc(state.jamendoError)}</p>`
                  : state.jamendoResults
                      .map((jt) => {
                        const busy = state.jamendoDownloading[String(jt.id)];
                        const saved = state.tracks.find(
                          (t) =>
                            t.source === 'jamendo' &&
                            t.title.toLowerCase() === String(jt.name || '').toLowerCase()
                        );
                        return `
                        <div class="track-row">
                          ${coverHtml({ imageUrl: jt.album_image || jt.image, seed: jt.artist_name }, 48, 8)}
                          <div class="track-info">
                            <div class="track-title">${esc(jt.name)}</div>
                            <div class="track-sub">${esc(jt.artist_name)} • ${fmtDur(Number(jt.duration) || 0)}</div>
                          </div>
                          ${
                            busy
                              ? `<div class="spinner-sm"></div>`
                              : saved
                                ? `<button class="icon-btn" data-jam-play="${esc(saved.id)}" style="color:var(--green)" type="button">${ICONS.play}</button>`
                                : `<button class="icon-btn" data-jam-dl="${esc(jt.id)}" type="button">${ICONS.download}</button>`
                          }
                        </div>`;
                      })
                      .join('')
            }`
      }

      <div class="sec-head"><h3>Sumber Musik Bebas Royalti Lainnya</h3></div>
      <p style="margin:0 16px 12px;font-size:12.5px;color:var(--text-sub);line-height:1.4">Unduh MP3 dari situs legal berikut ke aplikasi <b>File (Files)</b> iPhone, lalu ketuk tombol <b>+ Impor</b> di atas:</p>
      ${FREE_PORTALS.map(
        (p) => `
        <a class="portal-card" href="${esc(p.url)}" target="_blank" rel="noopener">
          <div>
            <div style="font-weight:700;font-size:14.5px">${esc(p.name)}</div>
            <div style="font-size:12px;color:var(--text-sub);margin-top:3px">${esc(p.sub)}</div>
          </div>
          <span class="badge cc" style="font-size:10.5px;padding:3px 8px;border-radius:99px">${esc(p.badge)}</span>
        </a>`
      ).join('')}
    `;

    elScreen.querySelector('#disc-import')?.addEventListener('click', () => elFilePicker.click());
    const askKey = async () => {
      const val = prompt('Masukkan Jamendo Client ID (dari devportal.jamendo.com):', state.settings.jamendoClientId || '');
      if (val !== null) {
        state.settings.jamendoClientId = val.trim();
        await saveMetaAll();
        if (state.settings.jamendoClientId) searchJamendo('', state.jamendoTag);
        else renderDiscover();
      }
    };
    elScreen.querySelector('#btn-jamendo-key')?.addEventListener('click', askKey);
    elScreen.querySelector('#btn-set-jid')?.addEventListener('click', askKey);
    elScreen.querySelector('#jam-q')?.addEventListener('keydown', (e) => {
      if (e.key === 'Enter') searchJamendo(e.target.value, state.jamendoTag);
    });
    elScreen.querySelectorAll('[data-jam-g]').forEach((b) => {
      b.addEventListener('click', () => searchJamendo(state.jamendoQuery, b.dataset.jamG));
    });
    elScreen.querySelectorAll('[data-jam-dl]').forEach((b) => {
      b.addEventListener('click', () => {
        const jt = state.jamendoResults.find((x) => String(x.id) === b.dataset.jamDl);
        if (jt) downloadJamendoTrack(jt);
      });
    });
    elScreen.querySelectorAll('[data-jam-play]').forEach((b) => {
      b.addEventListener('click', () => {
        const t = byId(b.dataset.jamPlay);
        if (t) playTrackList([t], 0, false);
      });
    });
  }

  // -------------------- Mini Player & Full Now Playing
  function renderMiniAndNp() {
    const t = currentTrack();
    if (!t) {
      elMini.classList.add('hidden');
      if (state.npOpen) closeNowPlaying();
      return;
    }

    elMini.classList.remove('hidden');
    const fav = isFav(t.id);
    const [c1, c2] = gradientFor(`${t.artist}-${t.album}`);

    elMini.style.background = `linear-gradient(90deg, ${c2}cc, #242424)`;
    elMini.innerHTML = `
      <div class="mini-inner">
        <div id="mini-open-art">${coverHtml(t, 42, 6)}</div>
        <div class="mini-text" id="mini-open-text">
          <div class="mini-title">${esc(t.title)}</div>
          <div class="mini-artist">${esc(t.artist)}</div>
        </div>
        <button class="icon-btn" id="mini-fav" type="button" style="color:${fav ? 'var(--green)' : 'var(--text-sub)'}">${fav ? ICONS.heart : ICONS.heartOutline}</button>
        <button class="icon-btn" id="mini-play" type="button">${state.playing ? ICONS.pause : ICONS.play}</button>
      </div>
      <div class="mini-progress"><div id="mini-prog-fill" class="mini-progress-fill"></div></div>`;

    elMini.querySelector('#mini-open-art')?.addEventListener('click', openNowPlaying);
    elMini.querySelector('#mini-open-text')?.addEventListener('click', openNowPlaying);
    elMini.querySelector('#mini-fav')?.addEventListener('click', (e) => {
      e.stopPropagation();
      toggleFavorite(t.id);
    });
    elMini.querySelector('#mini-play')?.addEventListener('click', (e) => {
      e.stopPropagation();
      togglePlay();
    });

    if (state.npOpen) renderNowPlayingModal(t, c1, c2);
    updateProgressUI();
  }

  function openNowPlaying() {
    if (!currentTrack()) return;
    state.npOpen = true;
    elNp.classList.remove('hidden');
    renderMiniAndNp();
  }

  function closeNowPlaying() {
    state.npOpen = false;
    elNp.classList.add('hidden');
  }

  function renderNowPlayingModal(t, c1, c2) {
    const fav = isFav(t.id);
    const rep = state.settings.repeat;
    const sleepOn = state.sleepMode !== 'off';
    const sleepLeft = state.sleepMode === 'end' ? 'Akhir' : state.sleepAt ? fmtDur((state.sleepAt - Date.now()) / 1000) : '';

    let stageHtml = '';
    if (state.npShowLyrics) {
      if (!state.parsedLyrics || !state.parsedLyrics.lines.length) {
        stageHtml = `
          <div class="lyrics-box" style="display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;gap:12px">
            <p style="margin:0;font-weight:700;font-size:16px">Belum ada lirik (.lrc)</p>
            <p style="margin:0;font-size:13px;color:var(--text-sub)">Lampirkan file .lrc atau .txt dari aplikasi File iPhone agar tampil mengikuti ketukan lagu.</p>
            <button class="btn-tonal" id="np-attach-lrc" type="button">${ICONS.lyrics} Pilih File .LRC</button>
          </div>`;
      } else {
        stageHtml = `
          <div class="lyrics-box" id="np-lyrics-scroll">
            ${state.parsedLyrics.lines
              .map(
                (l, i) =>
                  `<div class="lyric-line" data-lrc-idx="${i}" data-lrc-time="${l.time}">${esc(l.text || '♪')}</div>`
              )
              .join('')}
          </div>`;
      }
    } else {
      stageHtml = `<div class="np-art-wrap" id="np-swipe-art">${coverHtml(t, 330, 16)}</div>`;
    }

    elNp.style.background = `linear-gradient(180deg, ${c1}aa 0%, ${c2}66 48%, #121212 100%)`;
    elNp.innerHTML = `
      <div class="np-top">
        <button class="icon-btn" id="np-close" type="button">${ICONS.down}</button>
        <div class="np-top-center">
          <div class="np-eyebrow">MEMUTAR SECARA OFFLINE</div>
          <div class="np-album">${esc(t.album)}</div>
        </div>
        <button class="icon-btn" id="np-more" type="button">${ICONS.more}</button>
      </div>

      <div class="np-stage">${stageHtml}</div>

      <div class="np-meta">
        <div style="min-width:0;flex:1">
          <div class="np-title">${esc(t.title)}</div>
          <div class="np-artist">${esc(t.artist)}</div>
        </div>
        <button class="icon-btn" id="np-fav" type="button" style="color:${fav ? 'var(--green)' : '#fff'}">${fav ? ICONS.heart : ICONS.heartOutline}</button>
      </div>

      <div class="seek-wrap">
        <input id="np-seek" class="seek-slider" type="range" min="0" max="1000" value="0" />
        <div class="seek-times">
          <span id="np-pos">0:00</span>
          <span id="np-dur">${fmtDur(audio.duration || t.duration || 0)}</span>
        </div>
      </div>

      <div class="np-controls">
        <button class="icon-btn" id="np-shuffle" type="button" style="color:${state.shuffle ? 'var(--green)' : 'rgba(255,255,255,0.72)'}">${ICONS.shuffle}</button>
        <button class="icon-btn" id="np-prev" type="button" style="width:46px;height:46px">${ICONS.prev}</button>
        <button class="np-play-circle" id="np-play" type="button">${state.playing ? ICONS.pause : ICONS.play}</button>
        <button class="icon-btn" id="np-next" type="button" style="width:46px;height:46px">${ICONS.next}</button>
        <button class="icon-btn" id="np-repeat" type="button" style="color:${rep !== 'off' ? 'var(--green)' : 'rgba(255,255,255,0.72)'}">${rep === 'one' ? ICONS.repeatOne : ICONS.repeat}</button>
      </div>

      <div class="np-tools">
        <button class="tool-pill ${state.npShowLyrics ? 'active' : ''}" id="np-toggle-lrc" type="button">${ICONS.lyrics} ${state.npShowLyrics ? 'Sampul' : 'Lirik'}</button>
        <button class="tool-pill ${state.settings.eqEnabled ? 'active' : ''}" id="np-open-eq" type="button">${ICONS.eq} EQ</button>
        <button class="tool-pill ${sleepOn ? 'active' : ''}" id="np-open-sleep" type="button">${ICONS.moon} <span id="np-sleep-label">${sleepOn ? esc(sleepLeft) : 'Timer'}</span></button>
        <button class="tool-pill" id="np-open-queue" type="button">${ICONS.queue} Antrean</button>
      </div>`;

    elNp.querySelector('#np-close')?.addEventListener('click', closeNowPlaying);
    elNp.querySelector('#np-more')?.addEventListener('click', () => openTrackActionsSheet(t));
    elNp.querySelector('#np-fav')?.addEventListener('click', () => toggleFavorite(t.id));
    elNp.querySelector('#np-play')?.addEventListener('click', togglePlay);
    elNp.querySelector('#np-prev')?.addEventListener('click', prevTrack);
    elNp.querySelector('#np-next')?.addEventListener('click', () => nextTrack(false));
    elNp.querySelector('#np-shuffle')?.addEventListener('click', toggleShuffle);
    elNp.querySelector('#np-repeat')?.addEventListener('click', cycleRepeat);
    elNp.querySelector('#np-toggle-lrc')?.addEventListener('click', () => {
      state.npShowLyrics = !state.npShowLyrics;
      state.lastLyricIdx = -1;
      renderMiniAndNp();
    });
    elNp.querySelector('#np-open-eq')?.addEventListener('click', openEqualizerSheet);
    elNp.querySelector('#np-open-sleep')?.addEventListener('click', openSleepTimerSheet);
    elNp.querySelector('#np-open-queue')?.addEventListener('click', openQueueSheet);
    elNp.querySelector('#np-attach-lrc')?.addEventListener('click', () => {
      state.lrcTargetTrackId = t.id;
      elLrcPicker.click();
    });

    const seek = elNp.querySelector('#np-seek');
    let dragging = false;
    seek?.addEventListener('input', () => {
      dragging = true;
      const dur = audio.duration || t.duration || 0;
      const preview = (seek.value / 1000) * dur;
      const posEl = document.getElementById('np-pos');
      if (posEl) posEl.textContent = fmtDur(preview);
    });
    seek?.addEventListener('change', () => {
      const dur = audio.duration || t.duration || 0;
      if (dur > 0) audio.currentTime = (seek.value / 1000) * dur;
      dragging = false;
    });
    seek && (seek._isDragging = () => dragging);

    // Klik baris lirik untuk seek
    elNp.querySelectorAll('[data-lrc-time]').forEach((lineEl) => {
      lineEl.addEventListener('click', () => {
        if (state.parsedLyrics?.synced) {
          audio.currentTime = parseFloat(lineEl.dataset.lrcTime) || 0;
        }
      });
    });

    // Swipe kiri/kanan di sampul album untuk ganti lagu
    const artEl = elNp.querySelector('#np-swipe-art');
    if (artEl) {
      let startX = 0;
      artEl.addEventListener('touchstart', (e) => {
        startX = e.touches[0].clientX;
      }, { passive: true });
      artEl.addEventListener('touchend', (e) => {
        const dx = e.changedTouches[0].clientX - startX;
        if (dx < -55) nextTrack(false);
        else if (dx > 55) prevTrack();
      });
    }
  }

  function updateProgressUI() {
    const t = currentTrack();
    if (!t) return;
    const pos = audio.currentTime || 0;
    const dur = (Number.isFinite(audio.duration) && audio.duration > 0 ? audio.duration : t.duration) || 0;
    const pct = dur > 0 ? Math.min(100, (pos / dur) * 100) : 0;

    const miniFill = document.getElementById('mini-prog-fill');
    if (miniFill) miniFill.style.width = `${pct}%`;

    if (state.npOpen) {
      const seek = document.getElementById('np-seek');
      if (seek && (!seek._isDragging || !seek._isDragging())) {
        seek.value = dur > 0 ? Math.round((pos / dur) * 1000) : 0;
        const posEl = document.getElementById('np-pos');
        if (posEl) posEl.textContent = fmtDur(pos);
      }
      const durEl = document.getElementById('np-dur');
      if (durEl && dur > 0) durEl.textContent = fmtDur(dur);

      if (state.npShowLyrics && state.parsedLyrics?.synced) {
        const active = OfflineDB.lrcIndexAt(state.parsedLyrics, pos);
        if (active !== state.lastLyricIdx) {
          state.lastLyricIdx = active;
          const box = document.getElementById('np-lyrics-scroll');
          if (box) {
            box.querySelectorAll('.lyric-line').forEach((el, idx) => {
              el.classList.toggle('active', idx === active);
            });
            const activeEl = box.querySelector(`[data-lrc-idx="${active}"]`);
            if (activeEl) {
              activeEl.scrollIntoView({ behavior: 'smooth', block: 'center' });
            }
          }
        }
      }
    }
  }

  // -------------------- Bottom Sheets
  function openSheet(html, bindFn) {
    elSheetBox.innerHTML = `<div class="sheet-handle"></div>${html}`;
    elSheetBg.classList.remove('hidden');
    if (bindFn) bindFn(elSheetBox);
  }

  function closeSheet() {
    elSheetBg.classList.add('hidden');
    elSheetBox.innerHTML = '';
  }

  elSheetBg.addEventListener('click', (e) => {
    if (e.target === elSheetBg) closeSheet();
  });

  async function toggleFavorite(trackId) {
    if (isFav(trackId)) {
      state.favorites = state.favorites.filter((id) => id !== trackId);
    } else {
      state.favorites = [trackId, ...state.favorites];
    }
    await OfflineDB.setMeta('favorites', state.favorites);
    renderAll();
  }

  async function promptCreatePlaylist(initialTrackId = null) {
    const name = prompt('Nama playlist baru (mis. Santai Malam):');
    if (!name) return;
    const pl = {
      id: newId(),
      name: name.trim() || 'Playlist Baru',
      trackIds: initialTrackId ? [initialTrackId] : [],
      createdAt: Date.now()
    };
    state.playlists.unshift(pl);
    await saveMetaAll();
    showToast(`Playlist "${pl.name}" dibuat.`);
    renderScreen();
  }

  function openTrackActionsSheet(track, inPlaylistId = null) {
    const fav = isFav(track.id);
    openSheet(
      `
      <div style="display:flex;align-items:center;gap:12px;padding:4px 20px 12px;border-bottom:1px solid #333">
        ${coverHtml(track, 50, 8)}
        <div style="min-width:0;flex:1">
          <div style="font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${esc(track.title)}</div>
          <div style="font-size:12.5px;color:var(--text-sub);white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${esc(track.artist)} • ${esc(track.album)}</div>
        </div>
      </div>
      <button class="sheet-item" data-act="next" type="button">${ICONS.play} Putar berikutnya</button>
      <button class="sheet-item" data-act="queue" type="button">${ICONS.queue} Tambahkan ke antrean</button>
      <button class="sheet-item" data-act="fav" type="button">${fav ? ICONS.heart : ICONS.heartOutline} ${fav ? 'Hapus dari Lagu Disukai' : 'Tambah ke Lagu Disukai'}</button>
      <button class="sheet-item" data-act="addpl" type="button">${ICONS.plus} Tambahkan ke playlist…</button>
      ${inPlaylistId ? `<button class="sheet-item" data-act="rmpl" type="button">${ICONS.close} Hapus dari playlist ini</button>` : ''}
      <button class="sheet-item" data-act="lrc" type="button">${ICONS.lyrics} ${track.lyricsText ? 'Ganti file lirik (.lrc)' : 'Lampirkan file lirik (.lrc)'}</button>
      <button class="sheet-item" data-act="edit" type="button">${ICONS.edit} Edit info lagu</button>
      <button class="sheet-item danger" data-act="del" type="button">${ICONS.trash} Hapus dari koleksi offline</button>
      `,
      (box) => {
        box.querySelector('[data-act="next"]')?.addEventListener('click', () => {
          closeSheet();
          if (!state.queue.length) playTrackList([track], 0, false);
          else {
            state.queue.splice(state.queuePos + 1, 0, track.id);
            state.baseQueue.push(track.id);
            showToast(`"${track.title}" diputar berikutnya.`);
          }
        });
        box.querySelector('[data-act="queue"]')?.addEventListener('click', () => {
          closeSheet();
          if (!state.queue.length) playTrackList([track], 0, false);
          else {
            state.queue.push(track.id);
            state.baseQueue.push(track.id);
            showToast(`"${track.title}" masuk antrean.`);
          }
        });
        box.querySelector('[data-act="fav"]')?.addEventListener('click', () => {
          closeSheet();
          toggleFavorite(track.id);
        });
        box.querySelector('[data-act="addpl"]')?.addEventListener('click', () => {
          openAddToPlaylistSheet(track);
        });
        box.querySelector('[data-act="rmpl"]')?.addEventListener('click', async () => {
          closeSheet();
          const pl = state.playlists.find((p) => p.id === inPlaylistId);
          if (pl) {
            pl.trackIds = pl.trackIds.filter((id) => id !== track.id);
            await saveMetaAll();
            renderScreen();
          }
        });
        box.querySelector('[data-act="lrc"]')?.addEventListener('click', () => {
          closeSheet();
          state.lrcTargetTrackId = track.id;
          elLrcPicker.click();
        });
        box.querySelector('[data-act="edit"]')?.addEventListener('click', async () => {
          closeSheet();
          const title = prompt('Judul lagu:', track.title);
          if (title === null) return;
          const artist = prompt('Nama artis:', track.artist);
          if (artist === null) return;
          const album = prompt('Nama album:', track.album);
          if (album === null) return;
          if (title.trim()) track.title = title.trim();
          if (artist.trim()) track.artist = artist.trim();
          if (album.trim()) track.album = album.trim();
          await OfflineDB.updateTrackMeta(track);
          renderAll();
          showToast('Info lagu diperbarui.');
        });
        box.querySelector('[data-act="del"]')?.addEventListener('click', async () => {
          closeSheet();
          if (!confirm(`Hapus "${track.title}" dari penyimpanan iPhone?`)) return;
          if (currentTrack()?.id === track.id) {
            audio.pause();
            audio.removeAttribute('src');
            state.playing = false;
          }
          await OfflineDB.deleteTrack(track.id);
          state.tracks = state.tracks.filter((x) => x.id !== track.id);
          state.favorites = state.favorites.filter((id) => id !== track.id);
          state.recent = state.recent.filter((id) => id !== track.id);
          state.queue = state.queue.filter((id) => id !== track.id);
          state.baseQueue = state.baseQueue.filter((id) => id !== track.id);
          if (state.queuePos >= state.queue.length) state.queuePos = state.queue.length - 1;
          for (const p of state.playlists) {
            p.trackIds = p.trackIds.filter((id) => id !== track.id);
          }
          await saveMetaAll();
          renderAll();
          showToast('Lagu dihapus.');
        });
      }
    );
  }

  function openAddToPlaylistSheet(track) {
    openSheet(
      `
      <div style="padding:4px 20px 10px;font-size:18px;font-weight:800">Tambahkan ke Playlist</div>
      <button class="sheet-item" id="sh-new-pl" type="button"><span style="color:var(--green);display:flex">${ICONS.plus}</span> Buat playlist baru</button>
      ${state.playlists
        .map(
          (p) => `
          <button class="sheet-item" data-pick-pl="${esc(p.id)}" type="button">
            ${coverHtml({ seed: p.name }, 40, 6)}
            <div style="flex:1">
              <div style="font-weight:600">${esc(p.name)}</div>
              <div style="font-size:12px;color:var(--text-sub)">${p.trackIds.length} lagu</div>
            </div>
          </button>`
        )
        .join('')}
      `,
      (box) => {
        box.querySelector('#sh-new-pl')?.addEventListener('click', () => {
          closeSheet();
          promptCreatePlaylist(track.id);
        });
        box.querySelectorAll('[data-pick-pl]').forEach((b) => {
          b.addEventListener('click', async () => {
            closeSheet();
            const pl = state.playlists.find((p) => p.id === b.dataset.pickPl);
            if (!pl) return;
            if (!pl.trackIds.includes(track.id)) {
              pl.trackIds.push(track.id);
              await saveMetaAll();
              showToast(`Ditambahkan ke "${pl.name}".`);
            } else {
              showToast(`Sudah ada di "${pl.name}".`);
            }
          });
        });
      }
    );
  }

  function openPlaylistSongPicker(pl) {
    const all = sortedTracks('title');
    openSheet(
      `
      <div style="padding:4px 20px 10px;font-size:17px;font-weight:800">Kelola Lagu "${esc(pl.name)}"</div>
      ${
        !all.length
          ? `<p style="padding:18px 20px;color:var(--text-sub)">Koleksi lagu masih kosong.</p>`
          : all
              .map((t) => {
                const inside = pl.trackIds.includes(t.id);
                return `
                <button class="sheet-item" data-toggle-pl-song="${esc(t.id)}" type="button">
                  ${coverHtml(t, 42, 6)}
                  <div style="flex:1;min-width:0">
                    <div style="font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${esc(t.title)}</div>
                    <div style="font-size:12px;color:var(--text-sub)">${esc(t.artist)}</div>
                  </div>
                  <span style="color:${inside ? 'var(--green)' : 'var(--text-sub)'};font-weight:700;font-size:13px">${inside ? 'Tersimpan ✓' : '+ Tambah'}</span>
                </button>`;
              })
              .join('')
      }
      `,
      (box) => {
        box.querySelectorAll('[data-toggle-pl-song]').forEach((b) => {
          b.addEventListener('click', async () => {
            const tid = b.dataset.togglePlSong;
            if (pl.trackIds.includes(tid)) {
              pl.trackIds = pl.trackIds.filter((id) => id !== tid);
            } else {
              pl.trackIds.push(tid);
            }
            await saveMetaAll();
            openPlaylistSongPicker(pl);
            renderScreen();
          });
        });
      }
    );
  }

  function openQueueSheet() {
    const qTracks = state.queue.map(byId).filter(Boolean);
    openSheet(
      `
      <div style="padding:4px 20px 10px;font-size:18px;font-weight:800">Antrean Pemutaran (${qTracks.length})</div>
      ${
        !qTracks.length
          ? `<p style="padding:20px;color:var(--text-sub)">Antrean kosong.</p>`
          : qTracks
              .map(
                (t, i) => `
                <div class="track-row ${i === state.queuePos ? 'current' : ''}" data-q-jump="${i}">
                  ${coverHtml(t, 42, 6)}
                  <div class="track-info">
                    <div class="track-title">${esc(t.title)}</div>
                    <div class="track-sub">${esc(t.artist)}</div>
                  </div>
                  <button class="icon-btn" data-q-rm="${i}" type="button">${ICONS.close}</button>
                </div>`
              )
              .join('')
      }
      `,
      (box) => {
        box.querySelectorAll('[data-q-jump]').forEach((row) => {
          row.addEventListener('click', (e) => {
            if (e.target.closest('[data-q-rm]')) return;
            state.queuePos = +row.dataset.qJump;
            closeSheet();
            loadAndPlayCurrent();
          });
        });
        box.querySelectorAll('[data-q-rm]').forEach((btn) => {
          btn.addEventListener('click', (e) => {
            e.stopPropagation();
            const idx = +btn.dataset.qRm;
            state.queue.splice(idx, 1);
            if (idx < state.queuePos) state.queuePos--;
            openQueueSheet();
            renderMiniAndNp();
          });
        });
      }
    );
  }

  function openEqualizerSheet() {
    const labels = ['60Hz', '230Hz', '910Hz', '3.6kHz', '14kHz'];
    openSheet(
      `
      <div style="display:flex;align-items:center;justify-content:space-between;padding:4px 20px 12px">
        <div style="font-size:18px;font-weight:800">Equalizer 5-Pita (iOS)</div>
        <button class="chip ${state.settings.eqEnabled ? 'active' : ''}" id="eq-toggle" type="button">${state.settings.eqEnabled ? 'Aktif' : 'Nonaktif'}</button>
      </div>
      <div class="chips-row">
        ${Object.keys(EQ_PRESETS)
          .map(
            (name) =>
              `<button class="chip ${state.settings.eqPreset === name ? 'active' : ''}" data-eq-pre="${esc(name)}" type="button">${esc(name)}</button>`
          )
          .join('')}
      </div>
      <div class="eq-bands">
        ${labels
          .map((lb, i) => {
            const g = state.settings.eqGains[i] || 0;
            return `
            <div class="eq-col">
              <span id="eq-val-${i}" style="font-size:11px;color:var(--text-sub)">${g >= 0 ? '+' : ''}${g}dB</span>
              <input type="range" min="-12" max="12" step="1" value="${g}" data-eq-band="${i}" />
              <span style="font-size:11px;font-weight:700;color:var(--text-sub)">${lb}</span>
            </div>`;
          })
          .join('')}
      </div>
      `,
      (box) => {
        box.querySelector('#eq-toggle')?.addEventListener('click', async () => {
          state.settings.eqEnabled = !state.settings.eqEnabled;
          syncEqualizerGains();
          await saveMetaAll();
          openEqualizerSheet();
          renderMiniAndNp();
        });
        box.querySelectorAll('[data-eq-pre]').forEach((b) => {
          b.addEventListener('click', async () => {
            const name = b.dataset.eqPre;
            state.settings.eqPreset = name;
            state.settings.eqGains = [...EQ_PRESETS[name]];
            state.settings.eqEnabled = true;
            syncEqualizerGains();
            await saveMetaAll();
            openEqualizerSheet();
            renderMiniAndNp();
          });
        });
        box.querySelectorAll('[data-eq-band]').forEach((sl) => {
          sl.addEventListener('input', () => {
            const i = +sl.dataset.eqBand;
            const v = parseFloat(sl.value) || 0;
            state.settings.eqGains[i] = v;
            state.settings.eqPreset = '';
            state.settings.eqEnabled = true;
            syncEqualizerGains();
            const lbl = box.querySelector(`#eq-val-${i}`);
            if (lbl) lbl.textContent = `${v >= 0 ? '+' : ''}${v}dB`;
          });
          sl.addEventListener('change', () => saveMetaAll());
        });
      }
    );
  }

  function openSleepTimerSheet() {
    const mins = [5, 10, 15, 30, 45, 60, 90];
    openSheet(
      `
      <div style="display:flex;align-items:center;justify-content:space-between;padding:4px 20px 10px">
        <div style="font-size:18px;font-weight:800">Sleep Timer</div>
        ${state.sleepMode !== 'off' ? `<button class="btn-tonal" id="sl-cancel" type="button" style="padding:6px 12px;color:var(--green)">Matikan</button>` : ''}
      </div>
      <button class="sheet-item" id="sl-end" type="button">${ICONS.moon} Akhir lagu saat ini ${state.sleepMode === 'end' ? '✓' : ''}</button>
      ${mins.map((m) => `<button class="sheet-item" data-sl-min="${m}" type="button">${ICONS.history} ${m} menit</button>`).join('')}
      `,
      (box) => {
        box.querySelector('#sl-cancel')?.addEventListener('click', () => {
          cancelSleepTimer();
          closeSheet();
          renderMiniAndNp();
          showToast('Sleep Timer dimatikan.');
        });
        box.querySelector('#sl-end')?.addEventListener('click', () => {
          cancelSleepTimer();
          state.sleepMode = 'end';
          closeSheet();
          renderMiniAndNp();
          showToast('Musik akan berhenti di akhir lagu ini.');
        });
        box.querySelectorAll('[data-sl-min]').forEach((b) => {
          b.addEventListener('click', () => {
            closeSheet();
            startSleepTimer(+b.dataset.slMin);
          });
        });
      }
    );
  }

  function openSettingsSheet() {
    const lrcCount = state.tracks.filter((t) => !!t.lyricsText).length;
    openSheet(
      `
      <div style="padding:4px 20px 10px">
        <div style="font-size:18px;font-weight:800">Pengaturan &amp; Alat Audio</div>
        <div style="font-size:12.5px;color:var(--text-sub);margin-top:3px">${state.tracks.length} lagu offline • ${state.playlists.length} playlist • ${lrcCount} lirik (.lrc)</div>
      </div>
      <button class="sheet-item" id="st-import" type="button">${ICONS.plus} Impor Lagu / Lirik (.lrc) dari File iPhone</button>
      <button class="sheet-item" id="st-eq" type="button">${ICONS.eq} Equalizer 5-Pita</button>
      <button class="sheet-item" id="st-sleep" type="button">${ICONS.moon} Sleep Timer</button>
      `,
      (box) => {
        box.querySelector('#st-import')?.addEventListener('click', () => {
          closeSheet();
          elFilePicker.click();
        });
        box.querySelector('#st-eq')?.addEventListener('click', openEqualizerSheet);
        box.querySelector('#st-sleep')?.addEventListener('click', openSleepTimerSheet);
      }
    );
  }

  // -------------------- Navigation & Boot
  function switchTab(tab) {
    state.tab = tab;
    state.subView = null;
    document.querySelectorAll('.nav-btn').forEach((b) => {
      b.classList.toggle('active', b.dataset.tab === tab);
    });
    if (tab === 'discover' && state.settings.jamendoClientId && !state.jamendoResults.length && !state.jamendoLoading) {
      searchJamendo();
    } else {
      renderScreen();
    }
  }

  function renderScreen() {
    if (state.subView) {
      renderSubView();
      return;
    }
    if (state.tab === 'home') renderHome();
    else if (state.tab === 'search') renderSearch();
    else if (state.tab === 'library') renderLibrary();
    else if (state.tab === 'discover') renderDiscover();
  }

  function renderAll() {
    renderScreen();
    renderMiniAndNp();
  }

  document.querySelectorAll('.nav-btn').forEach((btn) => {
    btn.addEventListener('click', () => switchTab(btn.dataset.tab));
  });

  elFilePicker.addEventListener('change', async () => {
    if (elFilePicker.files?.length) {
      await handleImportFiles(elFilePicker.files);
      elFilePicker.value = '';
    }
  });

  elLrcPicker.addEventListener('change', async () => {
    const f = elLrcPicker.files?.[0];
    elLrcPicker.value = '';
    if (!f || !state.lrcTargetTrackId) return;
    const t = byId(state.lrcTargetTrackId);
    if (!t) return;
    t.lyricsText = await f.text();
    await OfflineDB.updateTrackMeta(t);
    if (currentTrack()?.id === t.id) {
      state.parsedLyrics = OfflineDB.parseLrc(t.lyricsText);
      state.lastLyricIdx = -1;
    }
    renderAll();
    showToast(`Lirik ditambahkan ke "${t.title}".`);
  });

  async function init() {
    try {
      if (navigator.storage && navigator.storage.persist) {
        navigator.storage.persist().catch(() => {});
      }
      if ('serviceWorker' in navigator) {
        navigator.serviceWorker.register('./sw.js').catch(() => {});
      }
      await OfflineDB.open();
      const [tracks, playlists, favorites, recent, settings] = await Promise.all([
        OfflineDB.getAllTracks(),
        OfflineDB.getMeta('playlists', []),
        OfflineDB.getMeta('favorites', []),
        OfflineDB.getMeta('recent', []),
        OfflineDB.getMeta('settings', {})
      ]);
      state.tracks = tracks;
      state.playlists = playlists;
      state.favorites = favorites;
      state.recent = recent;
      state.settings = { ...state.settings, ...settings };
    } catch (e) {
      console.error('Gagal memuat IndexedDB:', e);
    }
    renderAll();
  }

  init();
})();
