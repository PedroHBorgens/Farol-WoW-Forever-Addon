// Vídeo do YouTube com a Central (3.35): render(t) desenha o quadro do instante t (segundos). Cada cena usa o tempo
// local (lt) e as ações em fração da cena (f): destaque (hl), clique do cursor (click, marca a caixinha), selo (badge),
// cartão por cima (pop) e zoom. Sem relógio real: o mesmo t dá sempre o mesmo quadro.
const $ = id => document.getElementById(id);
const clamp = (x, a, b) => Math.max(a, Math.min(b, x));
const seg = (t, a, b) => clamp((t - a) / (b - a), 0, 1);
const ease = x => x < .5 ? 2 * x * x : 1 - Math.pow(-2 * x + 2, 2) / 2;
function op(el, o) { el.style.opacity = o; el.style.visibility = o <= 0.001 ? 'hidden' : 'visible'; }
window.DURATION = TOTAL;

// Acha o elemento pelo texto (o menor que contém o texto) ou por "$seletor"; up = sobe até esse quadro.
const cache = {};
function find(root, text, up) {
  const k = root.id + '|' + text + '|' + (up || '');
  if (cache[k] !== undefined) return cache[k];
  let el = null;
  if (text[0] === '$') el = root.querySelector(text.slice(1));
  else {
    let best = null, area = 1e12;
    root.querySelectorAll('*').forEach(e => {
      if (!e.textContent.includes(text)) return;
      if (up && !e.closest(up)) return; // "Notes" do menu lateral, não o título do quadro
      const r = e.getBoundingClientRect();
      if (r.width * r.height > 0 && r.width * r.height < area) { best = e; area = r.width * r.height; }
    });
    el = best;
  }
  if (el && up) el = el.closest(up) || el;
  cache[k] = el;
  return el;
}
function rect(el) { const r = el.getBoundingClientRect(); return { x: r.left, y: r.top, w: r.width, h: r.height }; }

// Caixinhas: guarda o estado original para cada quadro voltar ao começo (determinístico).
const original = new Map();
// Interruptores (.tg dentro de um quadro com data-tg) e textos digitados (type): voltam ao original a cada quadro.
const tgOrig = new Map(), typed = new Map();
function boxOf(el) { if (!el) return null; const c = el.closest('.ck, .ck2, .tk') || el; return c.querySelector('.box'); }

function activeLayer(sc, lt) {
  let idx = 0;
  sc.layers.forEach((at, i) => { if (lt >= at * sc.dur) idx = i; });
  return idx;
}

window.render = function (t) {
  t = clamp(t, 0, TOTAL - 0.001);
  let si = 0;
  SCENES.forEach((sc, i) => { if (t >= sc.start) si = i; });
  const sc = SCENES[si], lt = t - sc.start, d = sc.dur;
  // Cenas: entra e sai com fade curto.
  SCENES.forEach((s, i) => {
    const el = $('S_' + s.key);
    const o = i === si ? Math.min(seg(lt, 0, .45), 1 - seg(lt, d - .35, d)) : 0;
    op(el, i === si ? Math.max(o, 0.001 + (si === SCENES.length - 1 && lt > d - .4 ? 0 : 0)) : 0);
    if (i === si) el.style.opacity = o;
  });
  const li = activeLayer(sc, lt);
  sc.layers.forEach((at, i) => {
    const el = $(`L_${sc.key}_${i}`);
    const enter = at * d, next = i + 1 < sc.layers.length ? sc.layers[i + 1] * d : 1e9;
    let o = 0;
    if (i === li) o = i === 0 ? 1 : seg(lt, enter, enter + .35);
    else if (i === li - 1) o = 1 - seg(lt, sc.layers[li] * d, sc.layers[li] * d + .35);
    if (sc.key === 'intro' && i === 0) o = 1; // o logo fica e a barra aparece embaixo
    op(el, o);
    el.style.transform = sc.key === 'intro' && i === 1 ? `translateY(${170 + (1 - ease(seg(lt, enter, enter + .6))) * 30}px)` : '';
    if (sc.key === 'intro' && i === 0) el.style.transform = `translateY(${-60 * ease(seg(lt, d * .3, d * .3 + .6))}px) scale(${0.85 + 0.15 * ease(seg(lt, 0, .8))})`;
  });
  const root = $(`L_${sc.key}_${li}`);
  // Legenda curta da tela
  $('cen').textContent = sc.en; $('cpt').textContent = sc.pt;
  op($('capx'), Math.min(seg(lt, .2, .6), 1 - seg(lt, d - .3, d)));
  // Caixinhas de volta ao original
  original.forEach((txt, box) => { box.textContent = txt; });
  tgOrig.forEach((cls, tg) => { tg.className = cls; });
  typed.forEach((html, el) => { el.innerHTML = html; });
  let hl = null, badge = null, pop = null, zoom = 1;
  let cur = null, curPrev = null, curT0 = 0, curT1 = 0, clickAt = -1;
  for (const a of sc.acts) {
    const at = a.f * d, until = at + (a.d || 0) * d;
    if (a.hl && lt >= at && lt < until) {
      const el = find(root, a.hl, a.up); if (el) hl = { el, k: Math.min(seg(lt, at, at + .25), 1 - seg(lt, until - .25, until)) };
    }
    if (a.badge && lt >= at && lt < until) badge = { text: a.badge, k: Math.min(seg(lt, at, at + .3), 1 - seg(lt, until - .3, until)) };
    if (a.pop && lt >= at && lt < until) pop = { html: a.pop, at: a.at, k: Math.min(seg(lt, at, at + .3), 1 - seg(lt, until - .3, until)) };
    if (a.type && lt >= at) {
      // digita o texto aos poucos dentro do elemento (into), com o cursor de texto piscando
      const el = find(root, a.into);
      if (el) {
        if (!typed.has(el)) typed.set(el, el.innerHTML);
        const n = Math.round(a.type.length * seg(lt, at, until));
        el.innerHTML = a.type.slice(0, n) + (Math.floor(lt * 2.5) % 2 ? '' : '<span style="color:#ffd75a">|</span>');
      }
    }
    if (a.zoom && lt >= at) zoom = 1 + (a.zoom - 1) * ease(seg(lt, at, until));
    if (a.click) {
      // o cursor sai do ponto anterior 0,9 s antes do clique
      if (lt >= at - 0.9) { curPrev = cur; cur = a; curT0 = at - 0.9; curT1 = at; }
      if (lt >= at) clickAt = at;
    }
  }
  // Pop por cima (antes de procurar os alvos dos cliques dentro dele)
  if (pop) {
    if ($('pop').dataset.html !== pop.html) { $('pop').innerHTML = pop.html; $('pop').dataset.html = pop.html; }
    $('pop').style.left = pop.at[0] + 'px'; $('pop').style.top = pop.at[1] + 'px';
    op($('pop'), pop.k); $('pop').style.transform = `scale(${0.94 + 0.06 * ease(pop.k)})`;
  } else op($('pop'), 0);
  // Marcar as caixinhas clicadas até agora
  for (const a of sc.acts) {
    if (!a.click || lt < a.f * d) continue;
    const target = a.click[0] === '$' && a.click.startsWith('$#p') ? document.querySelector(a.click.slice(1)) : find(root, a.click, a.up);
    const row = target && target.closest('[data-tg]'), tg = row && row.querySelector('.tg');
    if (tg) { if (!tgOrig.has(tg)) tgOrig.set(tg, tg.className); const o = tgOrig.get(tg); tg.className = / on\b/.test(o) ? o.replace(/ on\b/, '') : o + ' on'; }
    const box = boxOf(target);
    if (box) { if (!original.has(box)) original.set(box, box.textContent); box.textContent = original.get(box) ? '' : '✓'; }
  }
  root.style.transform = zoom !== 1 ? `scale(${zoom})` : root.style.transform;
  // Destaque
  if (hl) {
    const r = rect(hl.el), pad = 6;
    Object.assign($('hlbox').style, { left: (r.x - pad) + 'px', top: (r.y - pad) + 'px', width: (r.w + 2 * pad) + 'px', height: (r.h + 2 * pad) + 'px' });
    op($('hlbox'), hl.k);
  } else op($('hlbox'), 0);
  // Selo
  if (badge) { $('offb').textContent = badge.text; op($('offb'), badge.k); } else op($('offb'), 0);
  // Cursor: anda até o alvo do clique e aperta
  const target = a => {
    if (!a) return null;
    const el = a.click[0] === '$' && a.click.startsWith('$#p') ? document.querySelector(a.click.slice(1)) : find(root, a.click, a.up);
    if (!el) return null;
    const r = rect(el); return [r.x + Math.min(r.w / 2, 40), r.y + r.h / 2];
  };
  if (cur) {
    const p1 = target(cur) || [900, 500], p0 = target(curPrev) || [1060, 560];
    const k = ease(seg(lt, curT0, curT1));
    const x = p0[0] + (p1[0] - p0[0]) * k, y = p0[1] + (p1[1] - p0[1]) * k;
    Object.assign($('cursor').style, { left: x + 'px', top: y + 'px' });
    op($('cursor'), Math.min(seg(lt, curT0, curT0 + .3), 1 - seg(lt, d - .4, d)));
    const rk = clickAt >= 0 ? seg(lt, clickAt, clickAt + .45) : 1;
    Object.assign($('ring').style, { left: x + 'px', top: y + 'px', transform: `scale(${0.5 + rk})` });
    op($('ring'), clickAt >= 0 && rk < 1 ? 1 - rk : 0);
  } else { op($('cursor'), 0); op($('ring'), 0); }
};
render(0);
