/* ==========================================================================
   OfflineMusicDB — Penyimpanan IndexedDB + Parser ID3v2 & LRC untuk iOS PWA
   Audio disimpan sebagai ArrayBuffer terpisah agar hemat RAM & stabil di WebKit iOS.
   ========================================================================== */

window.OfflineDB = (() => {
  const DB_NAME = 'OfflineMusicPWA';
  const DB_VERSION = 1;
  let dbPromise = null;

  function open() {
    if (dbPromise) return dbPromise;
    dbPromise = new Promise((resolve, reject) => {
      const req = indexedDB.open(DB_NAME, DB_VERSION);
      req.onupgradeneeded = (e) => {
        const db = e.target.result;
        if (!db.objectStoreNames.contains('tracks')) {
          db.createObjectStore('tracks', { keyPath: 'id' });
        }
        if (!db.objectStoreNames.contains('audio')) {
          db.createObjectStore('audio', { keyPath: 'id' });
        }
        if (!db.objectStoreNames.contains('meta')) {
          db.createObjectStore('meta', { keyPath: 'key' });
        }
      };
      req.onsuccess = () => resolve(req.result);
      req.onerror = () => reject(req.error);
    });
    return dbPromise;
  }

  async function txReq(storeName, mode, fn) {
    const db = await open();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(storeName, mode);
      const store = tx.objectStore(storeName);
      const req = fn(store);
      req.onsuccess = () => resolve(req.result);
      req.onerror = () => reject(req.error);
    });
  }

  async function getAllTracks() {
    return (await txReq('tracks', 'readonly', (s) => s.getAll())) || [];
  }

  async function putTrack(track, arrayBuffer, mimeType) {
    const db = await open();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(['tracks', 'audio'], 'readwrite');
      tx.objectStore('tracks').put(track);
      if (arrayBuffer) {
        tx.objectStore('audio').put({
          id: track.id,
          buffer: arrayBuffer,
          type: mimeType || track.mimeType || 'audio/mpeg'
        });
      }
      tx.oncomplete = () => resolve(track);
      tx.onerror = () => reject(tx.error);
    });
  }

  async function updateTrackMeta(track) {
    return txReq('tracks', 'readwrite', (s) => s.put(track));
  }

  async function deleteTrack(id) {
    const db = await open();
    return new Promise((resolve, reject) => {
      const tx = db.transaction(['tracks', 'audio'], 'readwrite');
      tx.objectStore('tracks').delete(id);
      tx.objectStore('audio').delete(id);
      tx.oncomplete = () => resolve();
      tx.onerror = () => reject(tx.error);
    });
  }

  async function getAudioBlob(id) {
    const row = await txReq('audio', 'readonly', (s) => s.get(id));
    if (!row || !row.buffer) return null;
    return new Blob([row.buffer], { type: row.type || 'audio/mpeg' });
  }

  async function getMeta(key, fallback) {
    const row = await txReq('meta', 'readonly', (s) => s.get(key));
    return row !== undefined && row !== null ? row.value : fallback;
  }

  async function setMeta(key, value) {
    return txReq('meta', 'readwrite', (s) => s.put({ key, value }));
  }

  // -------------------- ID3v2 Reader (Title, Artist, Album, Cover, Lyrics)
  function decodeText(bytes, encoding) {
    try {
      if (encoding === 1 || encoding === 2) {
        // UTF-16 with BOM or UTF-16BE
        let label = 'utf-16le';
        let slice = bytes;
        if (bytes.length >= 2) {
          if (bytes[0] === 0xfe && bytes[1] === 0xff) {
            label = 'utf-16be';
            slice = bytes.subarray(2);
          } else if (bytes[0] === 0xff && bytes[1] === 0xfe) {
            label = 'utf-16le';
            slice = bytes.subarray(2);
          } else if (encoding === 2) {
            label = 'utf-16be';
          }
        }
        return new TextDecoder(label).decode(slice).replace(/\0/g, '').trim();
      }
      if (encoding === 3) {
        return new TextDecoder('utf-8').decode(bytes).replace(/\0/g, '').trim();
      }
      return new TextDecoder('iso-8859-1').decode(bytes).replace(/\0/g, '').trim();
    } catch (_) {
      return '';
    }
  }

  function uint8ToBase64(bytes) {
    let binary = '';
    const chunk = 0x8000;
    for (let i = 0; i < bytes.length; i += chunk) {
      binary += String.fromCharCode.apply(null, bytes.subarray(i, i + chunk));
    }
    return btoa(binary);
  }

  function parseID3(arrayBuffer) {
    const out = { title: '', artist: '', album: '', artDataUrl: null, lyrics: '' };
    const u8 = new Uint8Array(arrayBuffer);
    if (u8.length < 10 || u8[0] !== 0x49 || u8[1] !== 0x44 || u8[2] !== 0x33) {
      return out;
    }
    const ver = u8[3]; // 3 = v2.3, 4 = v2.4
    const tagSize =
      ((u8[6] & 0x7f) << 21) |
      ((u8[7] & 0x7f) << 14) |
      ((u8[8] & 0x7f) << 7) |
      (u8[9] & 0x7f);
    const limit = Math.min(u8.length, 10 + tagSize);
    let pos = 10;

    // Skip extended header if present
    if ((u8[5] & 0x40) !== 0 && pos + 4 <= limit) {
      const extSize =
        ver === 4
          ? ((u8[pos] & 0x7f) << 21) |
            ((u8[pos + 1] & 0x7f) << 14) |
            ((u8[pos + 2] & 0x7f) << 7) |
            (u8[pos + 3] & 0x7f)
          : (u8[pos] << 24) | (u8[pos + 1] << 16) | (u8[pos + 2] << 8) | u8[pos + 3];
      pos += extSize;
    }

    while (pos + 10 <= limit) {
      if (u8[pos] === 0) break;
      const id = String.fromCharCode(u8[pos], u8[pos + 1], u8[pos + 2], u8[pos + 3]);
      const size =
        ver === 4
          ? ((u8[pos + 4] & 0x7f) << 21) |
            ((u8[pos + 5] & 0x7f) << 14) |
            ((u8[pos + 6] & 0x7f) << 7) |
            (u8[pos + 7] & 0x7f)
          : (u8[pos + 4] << 24) |
            (u8[pos + 5] << 16) |
            (u8[pos + 6] << 8) |
            u8[pos + 7];
      if (size <= 0 || pos + 10 + size > limit) break;
      const body = u8.subarray(pos + 10, pos + 10 + size);
      pos += 10 + size;

      if (id === 'TIT2' && body.length > 1) {
        out.title = decodeText(body.subarray(1), body[0]);
      } else if ((id === 'TPE1' || (!out.artist && id === 'TPE2')) && body.length > 1) {
        out.artist = decodeText(body.subarray(1), body[0]);
      } else if (id === 'TALB' && body.length > 1) {
        out.album = decodeText(body.subarray(1), body[0]);
      } else if (id === 'USLT' && body.length > 4 && !out.lyrics) {
        const enc = body[0];
        let p = 4; // skip encoding (1) + language (3)
        if (enc === 1 || enc === 2) {
          while (p + 1 < body.length && !(body[p] === 0 && body[p + 1] === 0)) p += 2;
          p += 2;
        } else {
          while (p < body.length && body[p] !== 0) p++;
          p += 1;
        }
        if (p < body.length) {
          out.lyrics = decodeText(body.subarray(p), enc);
        }
      } else if (id === 'APIC' && body.length > 16 && !out.artDataUrl) {
        const enc = body[0];
        let p = 1;
        while (p < body.length && body[p] !== 0) p++;
        const mime =
          new TextDecoder('iso-8859-1').decode(body.subarray(1, p)).trim() || 'image/jpeg';
        p += 2; // null terminator + picture type byte
        if (enc === 1 || enc === 2) {
          while (p + 1 < body.length && !(body[p] === 0 && body[p + 1] === 0)) p += 2;
          p += 2;
        } else {
          while (p < body.length && body[p] !== 0) p++;
          p += 1;
        }
        const imgBytes = body.subarray(p);
        // Batasi sampul <= 1.2 MB agar database IndexedDB tetap gesit
        if (imgBytes.length > 32 && imgBytes.length <= 1200000) {
          const cleanMime = mime.includes('png') ? 'image/png' : 'image/jpeg';
          out.artDataUrl = `data:${cleanMime};base64,${uint8ToBase64(imgBytes)}`;
        }
      }
    }
    return out;
  }

  function guessFromFileName(fileName) {
    const base = fileName.replace(/\.[^.]+$/, '').trim();
    const parts = base.split(/\s+-\s+/);
    if (parts.length >= 2) {
      return {
        artist: parts[0].trim(),
        title: parts.slice(1).join(' - ').trim()
      };
    }
    return { artist: '', title: base };
  }

  function probeAudioDuration(blob) {
    return new Promise((resolve) => {
      const url = URL.createObjectURL(blob);
      const a = new Audio();
      a.preload = 'metadata';
      const done = (dur) => {
        URL.revokeObjectURL(url);
        resolve(Number.isFinite(dur) && dur > 0 ? dur : 0);
      };
      const timer = setTimeout(() => done(0), 3500);
      a.onloadedmetadata = () => {
        clearTimeout(timer);
        done(a.duration);
      };
      a.onerror = () => {
        clearTimeout(timer);
        done(0);
      };
      a.src = url;
    });
  }

  // -------------------- LRC Parser
  const TIME_RE = /\[(\d{1,3}):(\d{1,2})(?:[.:](\d{1,3}))?\]/g;
  const OFFSET_RE = /^\[offset:\s*([+-]?\d+)\]/i;
  const META_RE = /^\[[a-zA-Z]+:.*\]$/;

  function parseLrc(raw) {
    if (!raw || !raw.trim()) return { lines: [], synced: false };
    let offsetSec = 0;
    const syncedLines = [];
    const plainLines = [];

    for (const rawLine of raw.split(/\r?\n/)) {
      const line = rawLine.trim();
      if (!line) continue;
      const offMatch = OFFSET_RE.exec(line);
      if (offMatch) {
        offsetSec = (parseInt(offMatch[1], 10) || 0) / 1000;
        continue;
      }
      TIME_RE.lastIndex = 0;
      const matches = [...line.matchAll(TIME_RE)];
      if (matches.length === 0) {
        if (!META_RE.test(line)) plainLines.push(line);
        continue;
      }
      const last = matches[matches.length - 1];
      const text = line.slice(last.index + last[0].length).trim();
      for (const m of matches) {
        const min = parseInt(m[1], 10) || 0;
        const sec = parseInt(m[2], 10) || 0;
        const ms = m[3] ? parseInt(m[3].padEnd(3, '0').slice(0, 3), 10) : 0;
        const t = Math.max(0, min * 60 + sec + ms / 1000 - offsetSec);
        syncedLines.push({ time: t, text });
      }
    }

    if (syncedLines.length > 0) {
      syncedLines.sort((a, b) => a.time - b.time);
      return { lines: syncedLines, synced: true };
    }
    return {
      lines: plainLines.map((t) => ({ time: 0, text: t })),
      synced: false
    };
  }

  function lrcIndexAt(parsed, positionSec) {
    if (!parsed || !parsed.synced || !parsed.lines.length) return -1;
    let lo = 0;
    let hi = parsed.lines.length - 1;
    let ans = -1;
    while (lo <= hi) {
      const mid = (lo + hi) >> 1;
      if (parsed.lines[mid].time <= positionSec) {
        ans = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return ans;
  }

  return {
    open,
    getAllTracks,
    putTrack,
    updateTrackMeta,
    deleteTrack,
    getAudioBlob,
    getMeta,
    setMeta,
    parseID3,
    guessFromFileName,
    probeAudioDuration,
    parseLrc,
    lrcIndexAt
  };
})();
