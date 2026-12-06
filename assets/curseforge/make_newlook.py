"""Imagem 37 do CurseForge (3.53): o visual novo da Central em prévia. Chamado pelo make_pages.py.
Ícones de linha iguais aos de assets/media/make_icons.js (a arte do jogo)."""
# Ícones de linha, todos no mesmo estilo (traço 1.6, cantos redondos, 20x20); viram TGA brancos pintados por cor no jogo
P = {
 "home": '<path d="M3 10 10 4l7 6"/><path d="M5 9v7h4v-4h2v4h4V9"/>',
 "start": '<circle cx="10" cy="10" r="7"/><path d="m13 7-2 4-4 2 2-4z"/>',
 "chars": '<circle cx="7.5" cy="7" r="2.6"/><path d="M2.5 16c.6-3 2.5-4.5 5-4.5s4.4 1.5 5 4.5"/><circle cx="13.5" cy="6.5" r="2.1"/><path d="M14 11c2 .2 3.3 1.6 3.6 4"/>',
 "profs": '<path d="m4 16 6-6"/><path d="M9 5.5 12.5 3l4.5 4.5-2.5 3.5z"/><path d="M11.5 8.5 7 4"/>',
 "recipes": '<path d="M4 4h5a2 2 0 0 1 2 2v10a2 2 0 0 0-2-2H4z"/><path d="M16 4h-3a2 2 0 0 0-2 2v10a2 2 0 0 1 2-2h3z"/>',
 "reps": '<circle cx="10" cy="8" r="4"/><path d="m7.5 11.5-1.5 5 4-2 4 2-1.5-5"/>',
 "timeline": '<path d="M3 16h14"/><path d="m4 13 4-4 3 3 5-6"/>',
 "goals": '<circle cx="10" cy="10" r="7"/><circle cx="10" cy="10" r="3.5"/><circle cx="10" cy="10" r=".6" fill="currentColor"/>',
 "quests": '<path d="M6 3h8v14l-4-3-4 3z"/><path d="M8.5 7h3"/>',
 "dungeons": '<circle cx="7" cy="10" r="3.2"/><path d="M10.2 10H17v3"/><path d="M14 10v2.5"/>',
 "combat": '<path d="m4 4 9 9"/><path d="m16 4-9 9"/><path d="m4 16 2-2"/><path d="m16 16-2-2"/>',
 "where": '<circle cx="9" cy="9" r="5"/><path d="m13 13 4 4"/>',
 "kept": '<path d="M3.5 7 10 4l6.5 3v7L10 17l-6.5-3z"/><path d="M3.5 7 10 10l6.5-3"/><path d="M10 10v7"/>',
 "loot": '<path d="M5 8h10l-1 8H6z"/><path d="M7.5 8V6.5a2.5 2.5 0 0 1 5 0V8"/>',
 "mail": '<rect x="3" y="5" width="14" height="10" rx="1.5"/><path d="m3.5 6 6.5 5 6.5-5"/>',
 "tasks": '<path d="m4 6 1.5 1.5L8 5"/><path d="M10.5 6.5H16"/><path d="m4 12 1.5 1.5L8 11"/><path d="M10.5 12.5H16"/>',
 "notes": '<path d="M5 3h7l3 3v11H5z"/><path d="M8 9h5M8 12h5"/>',
 "alarms": '<circle cx="10" cy="11" r="5.5"/><path d="M10 8.5V11l2 1.5"/><path d="m4 5 2-2M16 5l-2-2"/>',
 "warnings": '<path d="M6 13V9a4 4 0 0 1 8 0v4l1.5 2h-11z"/><path d="M8.5 17h3"/>',
 "settings": '<circle cx="10" cy="10" r="2.5"/><path d="M10 3v2M10 15v2M3 10h2M15 10h2M5 5l1.4 1.4M13.6 13.6 15 15M5 15l1.4-1.4M13.6 6.4 15 5"/>',
 "clock": '<circle cx="10" cy="10" r="7"/><path d="M10 6v4l3 2"/>',
 "coin": '<circle cx="10" cy="10" r="6.5"/><path d="M10 6.5v7M8 8.3c0-1 4-1 4 .2s-4 1-4 2.6 4 1.3 4 .3"/>',
 "spark": '<path d="M10 3v4M10 13v4M3 10h4M13 10h4"/>',
}
def ico(k, size=16, color="currentColor"):
    return (f'<svg width="{size}" height="{size}" viewBox="0 0 20 20" fill="none" stroke="{color}" stroke-width="1.6" '
            f'stroke-linecap="round" stroke-linejoin="round">{P[k]}</svg>')

CSS = """
*{box-sizing:border-box}
.num{position:absolute;width:24px;height:24px;border-radius:50%;background:#5fd3ff;color:#001;font:bold 13px 'DejaVu Sans';
 display:flex;align-items:center;justify-content:center;box-shadow:0 0 0 2px #000;z-index:9}
/* ===== kit novo ===== */
:root{--bg:#14110c;--side:#0f0d09;--card:#1c1812;--card2:#211c15;--line:#3a3022;--line2:#2c251a;--gold:#e8c06a;--gold2:#c99a3c;
 --tx:#ece4d2;--mut:#9c917c;--good:#5fd36a;--warn:#ffd04a;--bad:#ff6666;--xp:#8a63ff;--rest:#3a6fc0}
.win{position:absolute;left:0;top:0;text-align:left;border-radius:10px;background:var(--bg);border:1px solid #4a3d27;
 box-shadow:0 0 0 1px #000,0 14px 40px #000c,inset 0 1px 0 #ffffff10;overflow:hidden}
.top{height:44px;display:flex;align-items:center;gap:12px;padding:0 12px 0 14px;border-bottom:1px solid var(--line2);
 background:linear-gradient(#1d1912,#16130e)}
.top img{width:26px;height:26px}.top .t{font:bold 15px 'DejaVu Sans';color:var(--gold);letter-spacing:.5px}
.sb{margin-left:18px;width:260px;height:26px;border-radius:13px;background:#0b0907;border:1px solid var(--line);display:flex;align-items:center;gap:7px;padding:0 10px;color:var(--mut);font-size:12px}
.nx{margin-left:auto;width:26px;height:26px;border-radius:6px;display:flex;align-items:center;justify-content:center;color:var(--mut);font-size:15px;border:1px solid var(--line2)}
.body{display:flex;height:calc(100% - 44px - 30px)}
.side{width:186px;background:var(--side);border-right:1px solid var(--line2);padding:8px 8px;display:flex;flex-direction:column}
.grp{font:bold 9.5px 'DejaVu Sans';letter-spacing:1.4px;color:#857a63;text-transform:uppercase;margin:9px 8px 3px}
.nav{display:flex;align-items:center;gap:9px;height:22px;padding:0 8px;border-radius:6px;font-size:12px;color:#d8cfbb;position:relative}
.nav svg{color:#b89b5e;flex:none}
.nav.on{background:#2a2113;color:#fff}.nav.on svg{color:var(--gold)}
.nav.on:before{content:"";position:absolute;left:0;top:4px;bottom:4px;width:3px;border-radius:2px;background:var(--gold)}
.nav.off{color:#6f6756}.nav.off svg{color:#5a5345}.nav .tag{margin-left:auto;font-size:9.5px;color:#6f6756}
.nav.pin{margin-top:auto}
.side.c{width:52px;padding:8px 6px;align-items:center}.side.c .nav{width:36px;justify-content:center;padding:0}
.side.c .nav.on:before{left:-2px}
.gdv{width:30px;height:1px;background:#3a3022;margin:9px 0 7px}
.arr{width:24px;height:20px;border-radius:5px;border:1px solid #3a3022;color:var(--gold);font-size:10px;display:flex;align-items:center;justify-content:center;margin:6px 0 0 auto}
.side.c .arr{margin:6px auto 0}
.tip{position:absolute;background:#0b0907;border:1px solid #4a3d27;border-radius:6px;padding:4px 9px;font-size:12px;color:#fff;box-shadow:0 4px 10px #000a;z-index:5}
.hint{position:absolute;font-size:12px;color:#c9bfa8;text-align:center}.hint b{color:#ffd75a}
.main{flex:1;padding:12px 14px;display:flex;flex-direction:column;gap:10px}
.head{display:flex;align-items:center;gap:11px;height:42px;padding:0 12px;border-radius:8px;background:var(--card);border:1px solid var(--line)}
.head .hi{width:30px;height:30px;border-radius:8px;background:#2a2113;display:flex;align-items:center;justify-content:center;color:var(--gold)}
.head b{display:block;font-size:14px;color:#fff}.head small{font-size:11px;color:var(--mut)}
.grid{display:grid;grid-template-columns:repeat(3,1fr);gap:10px}
.card{border-radius:8px;background:linear-gradient(var(--card2),var(--card));border:1px solid var(--line);
 box-shadow:0 2px 6px #0007,inset 0 1px 0 #ffffff0d;padding:0 12px 10px}
.ch{display:flex;align-items:center;gap:7px;height:30px;border-bottom:1px solid var(--line2);margin:0 -12px 7px;padding:0 12px;color:var(--gold)}
.ch b{font-size:11.5px;letter-spacing:.6px;text-transform:uppercase}.ch .m{margin-left:auto;font-size:11px;color:var(--mut);letter-spacing:0;text-transform:none}
.r{display:flex;justify-content:space-between;align-items:baseline;gap:10px;font-size:12.5px;margin:4px 0}
.r span:first-child{color:#cfc6b2}.r .v{color:#fff}
.lab{font-size:10.5px;color:var(--mut);text-transform:uppercase;letter-spacing:.8px}
.big{font:bold 21px 'DejaVu Sans';color:#fff;line-height:1.25}
.trk{height:6px;border-radius:3px;background:#2b251b;overflow:hidden;margin:2px 0 6px}.trk i{display:block;height:100%;border-radius:3px}
.g{color:var(--good)}.y{color:var(--warn)}.b{color:var(--bad)}.mut{color:var(--mut)}
.gc{color:#e8c06a}.sc{color:#c8c8c8}
.pill{display:inline-flex;align-items:center;height:18px;padding:0 7px;border-radius:9px;font-size:10.5px;background:#2a2113;color:var(--gold);border:1px solid #4a3d27}
.pill.g{background:#173018;color:#9be3a1;border-color:#2c5a2e}
.foot{height:30px;display:flex;align-items:center;gap:8px;padding:0 14px;border-top:1px solid var(--line2);background:#100d0a;font-size:11px;color:var(--mut)}
.foot b{color:var(--gold);font-weight:normal}
/* botões e caixinhas */
.btn{display:inline-flex;align-items:center;gap:6px;height:26px;padding:0 12px;border-radius:6px;font:bold 12px 'DejaVu Sans';
 background:linear-gradient(#2e2618,#231d12);border:1px solid #4e4129;color:var(--gold);box-shadow:inset 0 1px 0 #ffffff12}
.btn.pri{background:linear-gradient(#e2b456,#b98a30);border-color:#f2cd78;color:#1a1208}
.btn.dng{background:linear-gradient(#8e2a1e,#641b12);border-color:#c4503c;color:#ffe2d8}
.btn.ghost{background:none;border-color:transparent;color:#d8cfbb}
.cbx{display:flex;align-items:center;gap:8px;font-size:12.5px;margin:6px 0}
.cbx i{width:15px;height:15px;border-radius:4px;border:1.5px solid #6a5a3a;display:inline-flex;align-items:center;justify-content:center;flex:none}
.cbx.on i{background:var(--gold);border-color:var(--gold)}
.cbx.on i:after{content:"";width:7px;height:4px;border-left:2px solid #1a1208;border-bottom:2px solid #1a1208;transform:rotate(-45deg) translate(1px,-1px)}
.tg{width:34px;height:18px;border-radius:9px;background:#2b251b;border:1px solid #4a3d27;position:relative;display:inline-block}
.tg i{position:absolute;top:2px;left:2px;width:12px;height:12px;border-radius:50%;background:#7d7464}
.tg.on{background:var(--gold2);border-color:var(--gold)}.tg.on i{left:18px;background:#fff6dc}
/* "hoje" (aproximação do que o jogo desenha hoje) */
.old{position:absolute;background:#0b0907;border:2px solid #8a6a2e;box-shadow:0 0 0 1px #000;font-family:'DejaVu Sans'}
.old .oc{border:1px solid #7a5f2a;background:#0e0b07;padding:5px 8px;margin:0}
.old h3{margin:0 0 4px;font:normal 12px 'DejaVu Sans';color:#ffd100}
.old .r{font-size:11.5px;margin:2px 0}.old .ob{background:linear-gradient(#a3281a,#5e130b);border:1px solid #d9b45a;color:#ffd100;font-size:11px;padding:2px 10px;border-radius:2px;display:inline-block}
.old .ok{display:flex;align-items:center;gap:6px;font-size:11.5px;margin:4px 0}.old .ok i{width:13px;height:13px;border:1px solid #888;background:#111;font-style:normal;color:#ffd100;font-size:12px;line-height:11px;text-align:center}
"""

def r(a, b): return f'<div class="r"><span>{a}</span><span class="v">{b}</span></div>'
def trk(p, c): return f'<div class="trk"><i style="width:{p}%;background:{c}"></i></div>'
def card(icon, title, meta, body, span=""):
    return (f'<div class="card" style="{span}"><div class="ch">{ico(icon, 14)}<b>{title}</b><span class="m">{meta}</span></div>{body}</div>')


def r(a, b): return f'<div class="r"><span>{a}</span><span class="v">{b}</span></div>'
def trk(p, c): return f'<div class="trk"><i style="width:{p}%;background:{c}"></i></div>'
def card(icon, title, meta, body, span=""):
    return (f'<div class="card" style="{span}"><div class="ch">{ico(icon, 14)}<b>{title}</b><span class="m">{meta}</span></div>{body}</div>')

NAV = [(None, [("home", "Home", "on"), ("start", "Getting started", "")]),
 ("Characters", [("chars", "Characters", ""), ("profs", "Professions", ""), ("recipes", "Recipes", ""), ("reps", "Reputations", "off"), ("timeline", "Timeline", "off")]),
 ("Progress", [("goals", "Goals", ""), ("quests", "Quests", ""), ("dungeons", "Dungeons", ""), ("combat", "Combat", "off")]),
 ("Items", [("where", "Where is the item", ""), ("kept", "Kept items", ""), ("loot", "Loot", ""), ("mail", "Mail", "off")]),
 ("Day to day", [("tasks", "Tasks", ""), ("notes", "Notes", ""), ("alarms", "Alarms", ""), ("warnings", "Warnings", "")])]


def side(col=False):
    h = ""
    for g, items in NAV:
        if g:
            h += '<div class="gdv"></div>' if col else f'<div class="grp">{g}</div>'
        for k, n, st in items:
            h += f'<div class="nav {st}">{ico(k, 15)}{"" if col else n}</div>'
    return (h + f'<div class="nav pin">{ico("settings", 15)}{"" if col else "Settings"}</div>'
            + f'<div class="arr">{"&#9654;" if col else "&#9664;"}</div>')


def window(w, h, scale, cols, col=False, logo=""):
    per = 4 if cols >= 3 else 2
    session = (f'<div class="card" style="grid-column:1/-1"><div class="ch">{ico("clock", 14)}<b>This session</b><span class="m">1h 12m</span></div>'
        f'<div style="display:grid;grid-template-columns:repeat({per},auto);justify-content:start;gap:8px 44px">'
        '<div><div class="lab">Gold this session</div><div class="big">+38<span class="gc">g</span> 12<span class="sc">s</span></div></div>'
        '<div><div class="lab">Gold per hour</div><div class="big">+31<span class="gc">g</span> 45<span class="sc">s</span></div></div>'
        '<div><div class="lab">Experience</div><div class="big">72% <span style="font-size:13px;color:#8fb0ff">+12% rested</span></div></div>'
        '<div><div class="lab">XP per hour</div><div class="big">17.8k</div></div></div>'
        '<div style="height:8px;border-radius:4px;background:#2b251b;margin:9px 0 5px;position:relative;overflow:hidden">'
        '<i style="position:absolute;left:0;top:0;bottom:0;width:72%;background:var(--xp);border-radius:4px"></i>'
        '<i style="position:absolute;left:72%;top:0;bottom:0;width:12%;background:var(--rest)"></i></div>'
        '<div style="font-size:11px;color:var(--mut)">level 26 · next level in ~42 min</div></div>')
    cards = (session
      + card("goals", "Goals", "3 goals", r("Gold 500g", '24% <span class="mut">· ~11h 50m</span>') + trk(24, "var(--good)")
             + r("Level 30", '45% <span class="mut">· ~9h 20m</span>') + trk(45, "var(--xp)") + r("Moonleaf", '38/60 <span class="mut">· ~40m</span>') + trk(63, "var(--warn)"))
      + card("dungeons", "Now", "37 min", '<div class="big" style="font-size:16px;margin:2px 0 4px">Old Crypt</div>'
             + r("XP", "+14.2k") + r("Gold", '+6<span class="gc">g</span> 40<span class="sc">s</span>') + r("Loot", '23 <span class="mut">(2 rare)</span>'))
      + card("quests", "Quests", "", r("Ready to turn in", '<span class="g">5</span>') + r("Value of the ready ones", "12.4k XP · 18s")
             + trk(85, "var(--warn)") + '<div style="font-size:11px" class="g">reaches level 27</div>' + r("Completed", "412"))
      + card("tasks", "Tasks and resets", "", r("Daily 2/3", '<span class="mut">reset in 5h 12m</span>') + trk(66, "var(--good)")
             + r("Weekly 0/2", '<span class="mut">reset in 2d 4h</span>') + trk(2, "var(--good)"))
      + card("kept", "Gear and bags", "", r("Durability", '<span class="y">34%</span>') + trk(34, "var(--warn)")
             + r("Bags", "72/80 used") + trk(90, "#ff8a33") + r("Junk", '3<span class="gc">g</span> 26<span class="sc">s</span> <span class="mut">(3)</span>'))
      + card("warnings", "Warnings and reminders", "", r("Last warning", '<span class="mut">Today 21:40</span>') + '<div style="font-size:12.5px;margin:2px 0 5px" class="y">Bags almost full</div>'
             + r("Notes pending", "2/5") + r("Kept items", '4 · <span class="pill g">1 ready</span>') + r("Next alarm", "07:30"))
      + card("chars", "Characters and professions", "3 characters on this realm", '<div style="display:flex;flex-wrap:wrap;gap:0 40px">' + r("Account gold", '1482<span class="gc">g</span> 10<span class="sc">s</span>')
             + r("First Aid", "133/150") + r("Fishing", "40/75") + '</div>', "grid-column:1/-1"))
    # Cabeçalho como no jogo: [-] Text 100% [+]  New look (preview) (interruptor); estreita = só os botões e o interruptor
    pct = "Text 100%" if cols >= 3 else ""
    lbl = '<span style="margin-left:10px">New look (preview)</span>' if cols >= 3 else ""
    ctl = ('<span style="margin-left:auto;display:flex;gap:7px;align-items:center;font-size:11.5px;color:#cfc6b2">'
           f'<span class="btn" style="padding:0 8px;height:22px">&minus;</span>{pct}<span class="btn" style="padding:0 8px;height:22px">+</span>'
           f'{lbl}<span class="tg on" style="margin-left:6px"><i></i></span></span>')
    return (f'<div style="position:relative;width:{int(w * scale)}px;height:{int(h * scale)}px">'
        f'<div class="win" style="width:{w}px;height:{h}px;transform:scale({scale});transform-origin:0 0">'
        f'<div class="top"><img src="data:image/png;base64,{logo}"><span class="t">Farol</span>'
        f'<div class="sb">{ico("where", 13)}Search Farol...</div><span class="nx">&#10005;</span></div>'
        f'<div class="body"><div class="side{" c" if col else ""}">{side(col)}</div><div class="main">'
        f'<div class="head"><span class="hi">{ico("home", 18)}</span><div><b>Home</b><small>this session, goals, quests and warnings</small></div>{ctl}</div>'
        f'<div class="grid" style="grid-template-columns:repeat({cols},1fr)">{cards}</div></div></div>'
        f'<div class="foot"><b>Aldric</b><span>· Level 26 · v3.53</span><span style="margin-left:auto">read-only; nothing is sent</span></div></div></div>')


LBL = ".nlb{font:700 17px 'Inter',sans-serif;color:#fff;text-align:center;margin-bottom:8px;text-shadow:0 2px 4px #000}.nlb small{display:block;font-weight:500;font-size:13px;color:#c9d4e4}"


def build(page, logo):
    stage = ('<div style="display:flex;gap:28px;align-items:flex-end;margin-top:30px">'
        f'<div><div class="nlb">Wide · Larga<small>3 columns · 3 colunas</small></div>{window(1000, 700, .52, 3, logo=logo)}</div>'
        f'<div><div class="nlb">Narrow · Estreita<small>2 columns · 2 colunas</small></div>{window(760, 910, .47, 2, logo=logo)}</div>'
        f'<div><div class="nlb">Collapsed · Recolhida<small>wider cards · cartões mais largos</small></div>{window(600, 910, .47, 2, True, logo=logo)}</div></div>')
    page("farol-37-hub-new-look", stage, "New look (preview): resize the window, the cards follow",
         "Visual novo (prévia): mude o tamanho da janela e os cartões acompanham", CSS + LBL)
