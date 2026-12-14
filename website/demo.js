// StatusWall demo: simulates a StatusWall in the browser.
// Injected into the normal web interface (firmware/web/index.html) by tools/build_site.py.
// It answers the /api/... requests itself and shows a virtual wall you can click to simulate outages.
(function () {
  'use strict';
  const STORE = 'statuswall-demo-v1';
  const de = (navigator.language || '').toLowerCase().startsWith('de');

  // ---------- simulated device ----------
  function defaults() {
    const m = (id, name, type, target, dependsOn, extra) => Object.assign({ id, name, type, target, dependsOn, warnMs: 0, okStates: '', warnStates: '' }, extra || {});
    return {
      cfg: {
        name: 'StatusWall', interval: 30, failsBeforeRed: 2, brightness: 40, ledPin: 4,
        night: { enabled: true, from: '22:00', to: '07:00', brightness: 6 },
        timezone: 'CET-1CEST,M3.5.0,M10.5.0/3', language: 'auto', ha: { url: 'http://homeassistant.local:8123', tokenSet: true }, passwordSet: false,
        modules: [
          m('wifi01', de ? 'WLAN' : 'WiFi', 'wlan', '', ''),
          m('inet01', 'Internet', 'ping', '1.1.1.1\n8.8.8.8', 'wifi01'),
          m('hass01', 'Home Assistant', 'http', 'http://homeassistant.local:8123', 'wifi01'),
          m('cams01', de ? 'Kameras' : 'Cameras', 'multi', '192.168.1.31\n192.168.1.32\n192.168.1.33\n192.168.1.34', 'wifi01'),
          m('nas001', 'NAS', 'port', '192.168.1.20:445', 'wifi01'),
          m('zigb01', 'Zigbee', 'ha', 'binary_sensor.zigbee2mqtt_bridge', 'hass01'),
        ],
      },
      world: { cams01: 'warn' },   // simulated state per module: ok / warn / fail
    };
  }
  let db;
  try { db = JSON.parse(localStorage.getItem(STORE)) || defaults(); } catch (e) { db = defaults(); }
  const persist = () => localStorage.setItem(STORE, JSON.stringify(db));
  const started = Date.now();
  const firstSeen = {};
  let identify = { id: '', until: 0 };

  function lang() { return db.cfg.language && db.cfg.language !== 'auto' ? db.cfg.language : (de ? 'de' : 'en'); }

  function simulate(m) {
    const w = db.world[m.id] || 'ok';
    const lines = (m.target || '').split('\n').filter(Boolean).length || 1;
    const r = (health, detail) => ({ health, detail });
    switch (m.type) {
      case 'wlan': return w === 'fail' ? r('fail', 'not_connected') : w === 'warn' ? r('warn', 'router_no_reply') : r('ok', 'dbm:-54');
      case 'ping': return w === 'fail' ? r('fail', 'no_reply') : w === 'warn' ? r('warn', 'ms:240') : r('ok', 'ms:14');
      case 'http': return w === 'fail' ? r('fail', 'unreachable') : w === 'warn' ? r('warn', 'ms:2600') : r('ok', 'ms:120');
      case 'port': return w === 'fail' ? r('fail', 'closed') : r('ok', 'open');
      case 'ha': return w === 'fail' ? r('fail', 'state:off') : w === 'warn' ? r('warn', 'state:' + ((m.warnStates || 'unknown').split(',')[0].trim())) : r('ok', 'state:' + ((m.okStates || 'on').split(',')[0].trim()));
      case 'multi': return w === 'fail' ? r('fail', 'count:0/' + lines) : w === 'warn' ? r('warn', 'count:' + Math.max(0, lines - 1) + '/' + lines) : r('ok', 'count:' + lines + '/' + lines);
      default: return r('unknown', 'no_check');
    }
  }

  // same rules as the firmware (checks.cpp): no WiFi -> everything else fails, failed parents turn children grey
  function statuses() {
    const mods = db.cfg.modules;
    const wifiDown = mods.some(m => m.type === 'wlan' && (db.world[m.id] || 'ok') === 'fail');
    const out = {};
    for (const m of mods) {
      if (!firstSeen[m.id]) firstSeen[m.id] = Date.now();
      let r = (m.type !== 'wlan' && wifiDown) ? { health: 'fail', detail: 'no_wifi' } : simulate(m);
      if (Date.now() - firstSeen[m.id] < 1500) r = { health: 'unknown', detail: '' };
      out[m.id] = { raw: r.health, shown: r.health, detail: r.detail };
    }
    for (let pass = 0; pass < mods.length; pass++) {
      let changed = false;
      for (const m of mods) {
        const p = out[m.dependsOn];
        if (!p) continue;
        if ((p.shown === 'fail' || p.shown === 'dependent') && out[m.id].shown !== 'dependent' && out[m.id].raw !== 'ok') { out[m.id].shown = 'dependent'; changed = true; }
      }
      if (!changed) break;
    }
    return out;
  }

  function json(body, code) {
    return Promise.resolve(new Response(JSON.stringify(body), { status: code || 200, headers: { 'Content-Type': 'application/json' } }));
  }
  const realFetch = window.fetch.bind(window);
  window.fetch = function (input, opts) {
    const url = typeof input === 'string' ? input : input.url;
    const path = new URL(url, location.href).pathname.replace(/^.*\/api\//, '/api/');
    if (!path.startsWith('/api/')) return realFetch(input, opts);
    const method = (opts && opts.method) || 'GET';
    const body = opts && opts.body ? JSON.parse(opts.body) : {};
    if (path === '/api/config' && method === 'GET') return json(db.cfg);
    if (path === '/api/config') {
      const c = JSON.parse(JSON.stringify(body));
      if (c.ha) { c.ha.tokenSet = !!c.ha.token || db.cfg.ha.tokenSet; delete c.ha.token; }
      c.passwordSet = c.clearPassword ? false : (!!c.password || db.cfg.passwordSet);
      delete c.password; delete c.clearPassword;
      db.cfg = c; persist(); render();
      return json({ ok: true, restartNeeded: false });
    }
    if (path === '/api/status') {
      const st = statuses();
      const now = new Date();
      return json({
        name: db.cfg.name, version: 'demo', hostname: 'statuswall', uptime: Math.floor((Date.now() - started) / 1000) + 3600 * 5,
        wifi: { ssid: lang() === 'de' ? 'Heimnetz' : 'Home', connected: !db.cfg.modules.some(m => m.type === 'wlan' && db.world[m.id] === 'fail'), ip: '192.168.1.50', rssi: -54 },
        haConfigured: true, language: db.cfg.language, time: String(now.getHours()).padStart(2, '0') + ':' + String(now.getMinutes()).padStart(2, '0'),
        identify: Date.now() < identify.until ? identify.id : '',
        modules: db.cfg.modules.map(m => ({ id: m.id, health: st[m.id].shown, detail: st[m.id].detail, age: 3 })),
      });
    }
    if (path === '/api/identify') { identify = { id: body.id || '', until: Date.now() + (body.ms || 10000) }; render(); return json({ ok: true }); }
    if (path === '/api/test') {
      const r = simulate(Object.assign({ id: '' }, body));
      return new Promise(res => setTimeout(() => res(json(r)), 600));
    }
    if (path === '/api/check' || path === '/api/restart' || path === '/api/wifi/reset') return json({ ok: true });
    return json({ error: 'Not available in the demo' }, 404);
  };
  // firmware upload: pretend it worked
  const realOpen = XMLHttpRequest.prototype.open, realSend = XMLHttpRequest.prototype.send;
  XMLHttpRequest.prototype.open = function (m, url) { this._demo = /\/api\/update$/.test(url); return realOpen.apply(this, arguments); };
  XMLHttpRequest.prototype.send = function () {
    if (!this._demo) return realSend.apply(this, arguments);
    const x = this;
    Object.defineProperty(x, 'status', { value: 500 });
    Object.defineProperty(x, 'responseText', { value: JSON.stringify({ error: lang() === 'de' ? 'In der Demo nicht möglich' : 'Not possible in the demo' }) });
    setTimeout(() => x.onload && x.onload(), 400);
  };

  // ---------- virtual wall ----------
  const TXT = {
    de: { banner: 'Demo – das ist keine echte StatusWall. Klicke an der virtuellen Wand auf ein Modul, um eine Störung zu simulieren.', wall: 'Virtuelle StatusWall',
      hint: 'Klick auf ein Modul: OK → gelb → ausgefallen → OK', reset: 'Demo zurücksetzen', back: '← Zur Projektseite' },
    en: { banner: 'Demo – this is not a real StatusWall. Click a module on the virtual wall to simulate an outage.', wall: 'Virtual StatusWall',
      hint: 'Click a module: OK → yellow → down → OK', reset: 'Reset demo', back: '← Project page' },
  };
  const css = document.createElement('style');
  css.textContent = `
  .demo-banner{background:#17181a;color:#fff;padding:10px 16px;font-size:14px;display:flex;gap:14px;align-items:center;justify-content:center;flex-wrap:wrap}
  .demo-banner a{color:#9cc0ff}
  :root{--wall:#e6e3de} html[data-theme=dark]{--wall:#26272b}
  #demoWall .vw{background:var(--wall);border-radius:12px;padding:18px;display:flex;flex-direction:column;align-items:center}
  #demoWall .vh{width:100%;max-width:300px;height:36px;background:#17181a;border-radius:10px 10px 2px 2px;display:flex;align-items:center;justify-content:center;font:600 10px ui-monospace,Menlo,monospace;letter-spacing:.2em;color:#9a9ca3}
  #demoWall .vm{width:100%;max-width:300px;height:46px;margin-top:2px;background:#17181a;border:0;border-radius:2px;display:flex;align-items:center;gap:14px;padding:0 14px;cursor:pointer;font:inherit}
  #demoWall .vm:hover{background:#222326}
  #demoWall .vl{width:15px;height:15px;border-radius:50%;flex-shrink:0}
  #demoWall .vn{flex-grow:1;height:30px;background:#0f1012;border-radius:3px;display:flex;align-items:center;padding-left:10px;color:#f1f1f2;font-weight:600;font-size:15px;text-align:left;overflow:hidden;white-space:nowrap}
  #demoWall .vend{width:100%;max-width:300px;height:6px;background:#17181a;border-radius:2px 2px 8px 8px;margin-top:2px}
  .vl.ok{background:#22c55e;box-shadow:0 0 10px 3px rgba(34,197,94,.55)}
  .vl.warn{background:#f5a524;box-shadow:0 0 10px 3px rgba(245,165,36,.55)}
  .vl.fail{background:#ef4444;box-shadow:0 0 10px 3px rgba(239,68,68,.6);animation:vbl 1s steps(1) infinite}
  .vl.dependent{background:#55565b}
  .vl.unknown{background:#3a3b3f;animation:vbr 1.2s ease-in-out infinite}
  .vl.ident{background:#fff;box-shadow:0 0 10px 3px rgba(255,255,255,.6);animation:vbl .3s steps(1) infinite}
  @keyframes vbl{50%{opacity:.15}} @keyframes vbr{50%{background:#6a6b70}}
  @media (max-width:960px){#demoWall{order:0}}`;
  document.head.appendChild(css);

  const banner = document.createElement('div');
  banner.className = 'demo-banner';
  document.body.prepend(banner);

  const card = document.createElement('section');
  card.className = 'card'; card.id = 'demoWall';
  card.innerHTML = '<div class="card-head"><h2></h2><button type="button" class="btn" style="min-height:34px"></button></div><div class="vw"></div><p class="hint" style="margin:0"></p>';
  document.querySelector('.col-side').prepend(card);
  card.querySelector('button').onclick = () => { localStorage.removeItem(STORE); location.reload(); };

  let lastSig = '';
  function render() {
    const st = statuses();
    const sig = JSON.stringify([lang(), db.cfg.modules.map(m => m.name), st, Date.now() < identify.until ? identify.id : '']);
    if (sig === lastSig) return;
    lastSig = sig;
    const tx = TXT[lang()];
    banner.innerHTML = '<span></span><a href="index.html"></a>';
    banner.children[0].textContent = tx.banner; banner.children[1].textContent = tx.back;
    card.querySelector('h2').textContent = tx.wall;
    card.querySelector('button').textContent = tx.reset;
    card.querySelector('p').textContent = tx.hint;
    const vw = card.querySelector('.vw');
    vw.innerHTML = '<div class="vh">STATUSWALL</div>';
    db.cfg.modules.forEach(m => {
      const b = document.createElement('button'); b.type = 'button'; b.className = 'vm';
      const h = (Date.now() < identify.until && identify.id === m.id) ? 'ident' : st[m.id].shown;
      b.innerHTML = '<span class="vl"></span><span class="vn"></span>';
      b.children[0].classList.add(h); b.children[1].textContent = m.name;
      b.setAttribute('aria-label', m.name);
      b.onclick = () => { const order = ['ok', 'warn', 'fail']; const cur = db.world[m.id] || 'ok'; db.world[m.id] = order[(order.indexOf(cur) + 1) % 3]; persist(); render(); };
      vw.appendChild(b);
    });
    const end = document.createElement('div'); end.className = 'vend'; vw.appendChild(end);
  }
  render();
  setInterval(render, 1000);
})();
