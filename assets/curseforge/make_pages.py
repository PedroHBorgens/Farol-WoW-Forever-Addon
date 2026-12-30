import re
import base64, os
OUT = os.path.dirname(os.path.abspath(__file__))
logo = base64.b64encode(open(os.path.join(OUT, '..', 'farol-icon-512.png'),'rb').read()).decode()

CSS = """
*{box-sizing:border-box;margin:0;padding:0}
body{width:1280px;height:720px;overflow:hidden;font-family:'DejaVu Sans',sans-serif;color:#fff;
 background:radial-gradient(ellipse at 70% 20%,#2a4a7a 0%,#12243f 45%,#070d1a 100%);position:relative}
.stars{position:absolute;inset:0;background-image:radial-gradient(#fff8 1px,transparent 1.5px);background-size:90px 90px;opacity:.25}
.stage{position:absolute;left:0;right:0;top:0;bottom:150px;display:flex;align-items:center;justify-content:center;gap:40px}
.cap{position:absolute;left:0;right:0;bottom:0;height:150px;background:linear-gradient(180deg,#0000,#000c 35%);
 display:flex;flex-direction:column;justify-content:center;padding:0 60px}
.cap h1{font-family:'Inter',sans-serif;font-weight:800;font-size:40px;color:#ffd75a;letter-spacing:.2px;text-shadow:0 2px 8px #000}
.cap h2{font-family:'Inter',sans-serif;font-weight:500;font-size:26px;color:#d9e4f2;margin-top:6px;text-shadow:0 2px 6px #000}
.tag{position:absolute;top:16px;right:20px;font:600 14px 'Inter';color:#ffffffaa;background:#0007;border:1px solid #fff3;border-radius:999px;padding:5px 12px}
.brand{position:absolute;top:14px;left:18px;display:flex;align-items:center;gap:10px;font:800 22px 'Inter';color:#ffd75a;text-shadow:0 2px 6px #000}
.brand img{width:40px;height:40px;border-radius:6px;box-shadow:0 0 0 2px #c9a24a}
.win{background:linear-gradient(#141821f2,#0b0e15f5);border:3px solid #6e5b2e;outline:1px solid #c9a24a;outline-offset:-6px;border-radius:8px;
 box-shadow:0 12px 40px #000c;padding:18px 20px;position:relative}
.win .t{font-family:'DejaVu Serif',serif;font-weight:bold;color:#ffd100;text-align:center;font-size:20px;margin-bottom:12px;text-shadow:0 1px 2px #000}
.x{position:absolute;top:10px;right:12px;width:22px;height:22px;border-radius:4px;background:#7a1c12;border:1px solid #d8a24a;color:#ffd;font:bold 14px/20px sans-serif;text-align:center}
.bar{background:#000b;border:2px solid #666;border-radius:6px;padding:7px 14px;display:inline-flex;gap:16px;align-items:center;font-size:15px;box-shadow:0 6px 24px #000a;white-space:nowrap}
.vbar{background:#000b;border:2px solid #666;border-radius:6px;padding:10px 14px;display:flex;flex-direction:column;gap:5px;font-size:15px;box-shadow:0 6px 24px #000a}
.it{display:inline-flex;align-items:center;gap:6px}
.ic{width:20px;height:20px;border-radius:4px;background:linear-gradient(#3a3a46,#15151b);border:1px solid #000;box-shadow:inset 0 0 0 1px #ffffff22;
 display:inline-flex;align-items:center;justify-content:center;font-size:13px;font-family:'Noto Color Emoji'}
.g{color:#40ff40}.y{color:#ffff3a}.r{color:#ff4040}.zone{color:#ffcc66}.gold{color:#ffd700}.silver{color:#c7c7cf}.copper{color:#eda55f}.blue{color:#4da6ff}.dim{color:#9a9a9a}
.btn{display:inline-block;background:linear-gradient(#a3281a,#5e130b);border:1px solid #2a0a05;box-shadow:inset 0 1px 0 #ff9a7a66;color:#ffd100;
 font:bold 14px 'DejaVu Sans';padding:5px 14px;border-radius:4px;text-shadow:0 1px 1px #000}
.btn.hl{box-shadow:inset 0 0 0 2px #ffe08a,0 0 8px #ffd10088}
.ck{display:flex;align-items:center;gap:8px;font-size:15px;margin:5px 0}
.box{vertical-align:middle;line-height:1;flex:none;width:20px;height:20px;border:2px solid #b7a26b;border-radius:3px;background:#111;display:inline-flex;align-items:center;justify-content:center;color:#ffd100;font:bold 15px sans-serif}
.h{color:#ffd100;font-weight:bold;font-size:15px;margin:10px 0 4px}
.qb{position:relative;width:26px;height:26px;border-radius:5px;background:linear-gradient(#5a4a2e,#2a1f10);border:1px solid #000;display:inline-flex;align-items:center;justify-content:center;font-family:'Noto Color Emoji';font-size:16px}
.badge{position:absolute;right:-6px;bottom:-6px;font:bold 12px sans-serif}
.input{display:inline-block;background:#000;border:1px solid #777;border-radius:3px;padding:2px 8px;min-width:34px;text-align:center;color:#fff;font-size:14px}
.tip{background:#0a0d1af2;border:2px solid #555c75;border-radius:6px;padding:12px 14px;font-size:14px;line-height:1.55;box-shadow:0 8px 30px #000c}
.row{display:flex;justify-content:space-between;gap:24px}
.k{color:#ffd100}
.q0{color:#9d9d9d}.q1{color:#fff}.q2{color:#1eff00}.q3{color:#0070dd}.q4{color:#a335ee}.q5{color:#ff8000}
"""

def page(name, stage, en, pt, extra=""):
    html = f"""<!doctype html><html><head><meta charset="utf-8"><style>{CSS}{extra}</style></head><body>
<div class="stars"></div>
<div class="brand"><img src="data:image/png;base64,{logo}">Farol</div>
<div class="tag">Illustration · Ilustração</div>
<div class="stage">{stage}</div>
<div class="cap"><h1>{en}</h1><h2>{pt}</h2></div></body></html>"""
    open(os.path.join(OUT, name + ".html"), "w", encoding="utf-8").write(html)

def ic(e): return f'<span class="ic">{e}</span>'
def item(e, html): return f'<span class="it">{ic(e)}<span>{html}</span></span>'
BAR_ITEMS = [
    ("🔭", '<span class="g">60</span> fps'), ("⚡", '<span class="g">42</span> ms'),
    ("🗺️", '45.0, 61.0'), ("🌍", '<span class="zone">Harbor Guild</span>'),
    ("🔨", 'Dur <span class="g">87%</span>'), ("🎒", 'Bags <span class="y">8</span>/80'),
    ("💰", '123<span class="gold">g</span> 45<span class="silver">s</span> 67<span class="copper">c</span>'),
    ("📈", 'Gold/h <span class="g">+</span>12<span class="gold">g</span> 30<span class="silver">s</span>'),
    ("⏳", 'XP/h 18.4k · 42m'),
]
REP_ITEM = ("🏅", 'Harbor Guild <span class="g">Honored</span> 35% <span class="g">+600/h</span>')
RESET_ITEM = ("📜", 'Daily 5h 12m · Weekly 2d 4h')
PROF_ITEM = ("⛏️", 'Mining <span class="y">148/150</span> · Herbalism 92/150')
HERO_ITEMS = BAR_ITEMS[:2] + [BAR_ITEMS[3], BAR_ITEMS[6], BAR_ITEMS[8], REP_ITEM, ("📜", 'Daily 5h 12m')]
def hbar(items=BAR_ITEMS, extra_style=""):
    return f'<div class="bar" style="{extra_style}">' + "".join(item(e,h) for e,h in items) + \
        '<span class="qb">📝<span class="badge r">2</span></span><span class="qb">👜<span class="badge g">3</span></span></div>'

# 1. Hero
page("farol-01-overview-info-bar", f"""
<div style="display:flex;flex-direction:column;align-items:center;gap:30px">
 <div style="display:flex;align-items:center;gap:26px">
  <img src="data:image/png;base64,{logo}" style="width:150px;height:150px;border-radius:14px;box-shadow:0 0 0 3px #c9a24a,0 12px 40px #000">
  <div><div style="font:800 76px 'Inter';color:#ffd75a;text-shadow:0 4px 16px #000">Farol</div>
  <div style="font:500 24px 'Inter';color:#d9e4f2">Info bar · Alarms · Loot · Warnings</div>
  <div style="font:500 20px 'Inter';color:#9fb3cf;margin-top:4px">Free & open source · Unofficial · EN / PT-BR</div></div>
 </div>
 {hbar(HERO_ITEMS)}
</div>""", "Your info bar for WoW Forever", "Sua barra de informações para o WoW Forever")

# 2. Bar: aligned columns (flexible layout) + tooltip
gitems = [("🔭",'<span class="g">60</span> fps'),("⚡",'<span class="y">172</span> ms'),("🧠",'Mem <span class="y">235 MB</span>'),
          ("🗺️",'58.5, 54.1'),("🌍",'<span class="zone">Harbor Guild</span>'),("👟",'Speed 100%'),("🔨",'Dur <span class="g">77%</span>'),
          ("🎒",'Bags <span class="g">13</span>/38'),("🦴",'Junk 3<span class="gold">g</span> 26<span class="silver">s</span> (3)'),("🏹",'Ammo <span class="y">310</span>'),("💰",'0<span class="gold">g</span> 97<span class="silver">s</span> 23<span class="copper">c</span>'),
          ("🪙",'Session <span class="g">+</span>5<span class="silver">s</span> 34<span class="copper">c</span>'),
          ("📈",'Gold/h <span class="g">+</span>1<span class="gold">g</span> 33<span class="silver">s</span>'),
          ("📖",'XP 46% <span class="blue">+0%</span>'),("⏳",'XP/h 18.4k · 42m'),REP_ITEM,PROF_ITEM,("⏰",'18:49'),
          ("✅",'Completed 412'),RESET_ITEM,("📒",'Notes <span class="y">2</span>/5'),("📦",'Kept 4 · <span class="g">1</span>'),("⌛",'Played 1h 02m'),("👥",'Friends 4'),("🛡️",'Guild 12')]
grid = ('<div class="vbar" style="display:grid;grid-template-columns:repeat(3,auto);column-gap:14px;row-gap:6px;position:relative;padding-bottom:16px;font-size:12px;white-space:nowrap">'
        + "".join(item(e,h) for e,h in gitems)
        + '<span style="position:absolute;right:4px;bottom:0;color:#ccc;font-size:14px">◢</span></div>')
tip = """<div class="tip" style="width:330px"><div style="color:#33ccff;font-weight:bold;margin-bottom:4px">💰 Gold</div>
<div class="row"><span class="k">Gold</span><span>123g 45s 67c</span></div>
<div class="row"><span class="k">Gold this session</span><span><span class="g">+</span>38g 12s</span></div>
<div class="row"><span class="k">Gold per hour</span><span><span class="g">+</span>17g 6s</span></div>
<div class="row"><span class="k">Gold on this account</span><span>1482g 10s</span></div>
<div class="row"><span>&nbsp; Aldric (60)</span><span>1020g 50s <span class="dim">Today</span></span></div>
<div class="row"><span>&nbsp; Mira (34)</span><span>338g 15s <span class="dim">Yesterday</span></span></div>
<div class="dim" style="margin-top:6px">Click: open Characters · Shift: more</div></div>"""
page("farol-02-bar-items-layout-tooltip", f"""
<div style="display:flex;flex-direction:column;gap:22px;align-items:flex-start">{hbar(BAR_ITEMS[:4])}{tip}</div>
<div style="display:flex;flex-direction:column;gap:8px;align-items:flex-start"><div class="dim">Drag the corner ◢ — one line, one column or columns</div>{grid}</div>""",
     "31 items, each with its own short tooltip (Shift: more)", "31 informações, cada uma com o seu tooltip curto (Shift: mais)")

# 3. Options menu + order
names = ["FPS","Latency","Memory","Coordinates","Zone","Speed","Hearthstone","Durability","Bags","Junk in bags","Ammo & reagents","Kept items","Gold","Session gold","Gold per hour","Experience (XP)","XP per hour","Reputation","Professions","Goals (gold/level)","Farm (item goals)","Quests (quest log)","Completed quests","Clock","Resets (daily/weekly)","Tasks (daily/weekly)","Notes (notepad)","Session time","Dungeon / raid run","Friends online","Guild online"]
on = {0,1,3,4,6,7,8,9,10,12,14,16,17,18,19,20,21,24}
half = 12
col = lambda rng: "".join(f'<div class="ck"><span class="box">{"✓" if i in on else ""}</span>{names[i]}</div>' for i in rng)
GROUPS = [("Performance", [0, 1, 2]), ("Location", [3, 4, 5, 6]), ("Gear and bags", [7, 8, 9, 10, 11]), ("Gold", [12, 13, 14]),
          ("Progress", [15, 16, 17, 18, 19, 20, 21, 22]), ("Time and social", [23, 24, 25, 26, 27, 28, 29, 30])]
GEAR = {6, 10, 19, 20, 21, 22, 23, 25, 26, 28, 11}  # itens com ⚙ (configuração)
grp = lambda title, idx: (f'<div class="grp"><div class="gh">{title}</div>'
                          + "".join(f'<div class="ck"><span class="box">{"✓" if i in on else ""}</span>{names[i]}{"<span class=gear>⚙</span>" if i in GEAR else ""}</div>' for i in idx) + '</div>')
tabs = lambda active: '<div class="tabs">' + "".join(f'<span class="tab{" on" if t == active else ""}">{t}</span>' for t in ["Bar", "Warnings", "Tools", "General"]) + '</div>'
menu = f"""<div class="win menu3" style="width:640px;padding-top:12px;padding-bottom:14px;transform:scale(.86);transform-origin:center"><div class="x">×</div><div class="t">Farol</div>
{tabs("Bar")}
<div class="line"><span class="k">Editing:</span><span class="btn hl" style="padding:2px 10px;color:#fff">Bar 1</span><span class="btn" style="padding:2px 10px">Bar 2</span><span class="btn" style="padding:2px 10px">Bar 3 (off)</span><span class="ck" style="margin:0 0 0 18px"><span class="box">✓</span>Show</span><span class="ck" style="margin:0 0 0 12px"><span class="box"></span>Lock</span></div>
<div class="line" style="background:#0008;border-radius:4px;padding:3px 6px;margin-left:-6px;margin-right:-6px"><span class="k" style="white-space:nowrap;width:auto;min-width:0;margin-right:10px">Apply preset:</span><span class="btn" style="padding:2px 9px">Basic</span><span class="btn" style="padding:2px 9px">Leveling</span><span class="btn" style="padding:2px 9px">Gold &amp; farm</span><span class="btn" style="padding:2px 9px">Dungeons</span><span class="btn" style="padding:2px 9px">Undo</span></div>
<div class="g" style="font-size:12px;margin:4px 0">Preset Leveling applied to bar 1 (3 changes). Don't like it? Click Undo.</div>
<div class="cols">{"".join(grp(t, i) for t, i in GROUPS)}</div>
<div class="info"><b style="color:#ffd100">Hearthstone:</b> where your Hearthstone is bound and how long until you can use it again.</div>
<div class="line" style="margin-top:10px"><span class="btn">Appearance...</span><span class="btn hl">Order...</span></div></div>"""
TAB_CSS = """
.tabs{display:flex;gap:4px;border-bottom:2px solid #6e5b2e;margin:0 0 8px}
.tab{font:bold 14px 'DejaVu Sans';color:#c9b88a;padding:5px 16px;border:1px solid #6e5b2e;border-bottom:none;border-radius:6px 6px 0 0;background:#1a1a22}
.tab.on{color:#ffd100;background:#3a2a10;box-shadow:inset 0 2px 0 #ffd100}
.menu3 .line{display:flex;gap:8px;align-items:center;margin:6px 0}.menu3 .line .k{width:56px;font-size:14px}
.cols{display:grid;grid-template-columns:repeat(3,1fr);gap:4px 16px}
.grp .ck{margin:2px 0;font-size:13px}.gh{color:#ffd100;font-weight:bold;font-size:13px;margin:6px 0 2px;border-bottom:1px solid #6e5b2e55}
.menu3 .box{width:16px;height:16px;font-size:12px}
.gear{display:inline-block;margin-left:4px;font-size:10px;color:#ffd75a;border:1px solid #ffd75a55;border-radius:3px;padding:0 2px;line-height:12px}
.info{margin-top:8px;background:#ffd75a12;border:1px solid #ffd75a40;border-radius:4px;padding:5px 9px;font-size:12px;color:#e8e0c8}
"""
hover_tip = ""  # a explicação de cada item aparece ao passar o mouse (não cabe junto com a janela de ordem)
order_names = [("🌍","Zone"),("🔭","FPS"),("⚡","Latency"),("💰","Gold"),("🏅","Reputation"),("📜","Resets (daily/weekly)"),("🔨","Durability"),("🎒","Bags"),("⏰","Clock (hidden)")]
order = '<div class="win" style="width:330px"><div class="x">×</div><div class="t">Bar order</div>' + "".join(
    f'<div class="ck" style="justify-content:space-between"><span><span class="dim" style="display:inline-block;width:22px;text-align:right">{i+1}.</span> {ic(e)} <span class="{"dim" if "hidden" in n else ""}">{n}</span></span><span>▲ ▼</span></div>'
    for i,(e,n) in enumerate(order_names)) + '<div style="text-align:right;margin-top:10px"><span class="btn">Restore default order</span></div></div>'
page("farol-03-options-menu-bar-order", menu.replace('<div class="x">×</div><div class="t">Farol</div>', '<div class="x">×</div><div class="t">Farol</div>' + hover_tip, 1) + order, "Menu: presets with Undo, items in groups, a gear each", "Menu: pacotes prontos com Desfazer, itens em grupos e engrenagem", TAB_CSS)

# 4. Alarms
alarms = """<div class="win" style="width:470px"><div class="x">×</div><div class="t">Alarms</div>
<div class="dim" style="font-size:13px">Up to 10 alarms. Tick the box to enable.</div>
<div class="ck" style="justify-content:space-between"><span><span class="box">✓</span> 1. 07:30 (Local) Wake up</span><span class="btn" style="padding:2px 8px">X</span></div>
<div class="ck" style="justify-content:space-between"><span><span class="box">✓</span> 2. 21:00 (Server) Raid</span><span class="btn" style="padding:2px 8px">X</span></div>
<div class="ck" style="justify-content:space-between"><span><span class="box"></span> 3. 18:15 (Local) Auction house</span><span class="btn" style="padding:2px 8px">X</span></div>
<div class="h">New alarm</div>
<div style="display:flex;gap:8px;align-items:center"><span class="input">22</span>:<span class="input">45</span><span class="btn">Server</span><span class="input" style="min-width:150px;text-align:left;color:#aaa">name (optional)</span></div>
<div style="display:flex;gap:8px;margin-top:12px"><span class="btn">Add</span><span class="btn">Test sound</span></div>
<div style="margin-top:12px;font-size:14px"><span class="k">Snooze time:</span> <span class="input">10</span> min</div></div>"""
popup = """<div style="display:flex;flex-direction:column;gap:18px">
<div class="win" style="width:400px;text-align:center"><div class="t">⏰ Alarm!</div><div style="font-size:16px">21:00 (Server) Raid</div>
<div style="display:flex;justify-content:space-between;margin-top:16px"><span class="btn">Snooze (10 min)</span><span class="btn">Stop</span></div></div>
<div class="tip" style="width:400px;font-size:13px"><span style="color:#33ccff">Farol:</span> ⏰ <span style="color:#ff6600">Alarm!</span> 21:00 (Server) Raid — /farol snooze or /farol stop</div></div>"""
page("farol-04-clock-alarms-snooze", alarms + popup, "Clock alarms with snooze — local or server time", "Alarmes do relógio com soneca — hora local ou do servidor")

# 5. Loot
loot_items = [("q5","⚔️","[Stormcaller, Blade of the Tides]","","Today","21:42"),("q4","🛡️","[Helm of the Lighthouse]","","Today","21:38"),("q3","💍","[Band of the Tides]","","Today","09:30"),
              ("q2","🌿","[Meadow Bloom]","x6","Yesterday","22:27"),("q1","🧵","[Linen Cloth]","x12","Yesterday","21:20"),("q2","🗡️","[Harbor Cutlass]","","Nov 7","21:12")]
rows = "".join(f'<div class="row" style="padding:3px 0;font-size:15px"><span style="white-space:nowrap;overflow:hidden;text-overflow:ellipsis">{ic(e)} <span class="{q}">{n}</span></span><span style="white-space:nowrap"><span class="dim">{c}</span>&nbsp;&nbsp;<span style="color:#8c8c8c">{d}</span> <span style="color:#c8c8c8">{t}</span>&nbsp;&nbsp;<span class="btn" style="padding:0 7px;font-size:11px;{'opacity:.6' if n == '[Meadow Bloom]' else ''}">{'✓' if n == '[Meadow Bloom]' else 'Keep'}</span> <span class="btn" style="padding:0 7px;font-size:11px">+ Goal</span></span></div>' for q,e,n,c,d,t in loot_items)
dd = """<div class="tip" style="position:absolute;left:236px;top:92px;width:200px;font-size:14px;line-height:1.7;z-index:2;background:#0a0d1a">
<div><span class="k">✓</span> <span class="q0">Poor</span></div><div>&nbsp;&nbsp;&nbsp;<span class="q1">Common</span></div><div><span class="k">✓</span> <span class="q2">Uncommon</span></div>
<div><span class="k">✓</span> <span class="q3">Rare</span></div><div><span class="k">✓</span> <span class="q4">Epic</span></div><div><span class="k">✓</span> <span class="q5">Legendary+</span></div>
<div class="dim">Check all</div><div class="dim">Uncheck all</div></div>"""
loot = f"""<div class="win" style="width:720px;padding-bottom:26px"><div class="x">×</div><div class="t">Recent loot</div>
<div style="display:flex;gap:10px;align-items:center;margin-bottom:10px"><span class="k">Show:</span><span class="btn">10 ▾</span><span class="k" style="margin-left:14px">Quality:</span><span class="btn">5 selected ▾</span></div>
{dd}{rows}<div class="dim" style="font-size:12px;margin-top:10px">Hover: details · Shift-click: link · Wheel: scroll · Keep: save it for later · + Goal: track the item (farm goal)</div>
<div style="position:absolute;right:8px;bottom:6px;color:#aaa">◢</div></div>"""
page("farol-05-recent-loot-window", loot, "Recent loot: quality filter, Keep and + Goal", "Últimos saques: quando você pegou, filtro de qualidade, Guardar e + Meta")

# 6. Warnings: grouped window with remind-time dropdowns + history
def wrow(text):
    return (f'<div style="display:flex;align-items:flex-start;gap:8px;margin:7px 0"><span style="flex:1;font-size:14px;line-height:1.35">{text}</span>'
            '<span class="btn" style="padding:3px 10px;font-size:13px">Silence</span>'
            '<span class="btn" style="padding:3px 10px;font-size:13px">Remind in 10 min</span>'
            '<span class="btn" style="padding:3px 7px;font-size:13px">▾</span></div>')
dd6 = """<div class="tip" style="position:absolute;right:20px;top:104px;width:96px;font-size:13px;line-height:1.7;z-index:2;background:#0a0d1a">
<div>&nbsp;&nbsp;&nbsp;2 min</div><div>&nbsp;&nbsp;&nbsp;5 min</div><div><span class="k">✓</span> 10 min</div><div>&nbsp;&nbsp;&nbsp;15 min</div><div>&nbsp;&nbsp;&nbsp;30 min</div></div>"""
warnpop = f"""<div class="win" style="width:740px"><div class="t">Warnings (3)</div>{dd6}
{wrow("Low durability: 18% — time to repair!")}
{wrow("Cooking 150/150 at the training limit — find a trainer to keep leveling.")}
{wrow("Time to drink some water!")}
<div style="display:flex;justify-content:space-between;margin-top:14px"><span class="btn">Silence all</span>
<span><span class="btn">Remind all in 10 min</span> <span class="btn" style="padding:5px 8px">▾</span></span></div>
<div style="position:absolute;right:6px;bottom:2px;color:#ddd;font-size:15px">◢</div>
<div class="tip" style="position:absolute;left:-292px;top:70px;width:270px;font-size:12.5px;line-height:1.45;z-index:3"><div class="k">Farol warning</div><div>Cooking 150/150 at the training limit — find a trainer to keep leveling.</div><div class="dim">Turn off or adjust: Menu &gt; Warnings.</div></div></div>"""
hist = """<div class="win" style="width:520px"><div class="x">×</div><div class="t">Recent warnings</div>
<div style="font-size:14px;line-height:1.9"><div><span class="dim">11/11 21:40</span>&nbsp; Time to drink some water!</div>
<div><span class="dim">11/11 21:40</span>&nbsp; You've been playing for 2h 00m — time for a break?</div>
<div><span class="dim">11/11 21:12</span>&nbsp; Lower-rank spell on your bars: Fireball (Rank 3).</div>
<div><span class="dim">11/11 20:31</span>&nbsp; Low durability: 18% — time to repair!</div></div>
<div style="text-align:right;margin-top:10px"><span class="btn">Clear</span></div></div>"""
page("farol-06-warnings-break-water-reminders", f'<div style="display:flex;flex-direction:column;gap:18px;align-items:center;transform:scale(.92)">{warnpop}{hist}</div>',
     "Warnings: nothing cut, remind in 2–30 min", "Avisos inteiros (quebra de linha e tooltip), lembretes de pausa e água, lembrar em 2 a 30 min")

# 7. Appearance
APPCSS = """<style>.ap{width:640px;flex:none;zoom:.92;background:#14110c;border:1px solid #6b5630;border-radius:10px;box-shadow:0 10px 30px #000a;color:#eadfc0;font-size:13.5px}
.ap .h{margin:0;display:flex;align-items:center;gap:8px;padding:7px 12px;background:#2a2113;border-bottom:1px solid #3b3022;border-radius:9px 9px 0 0;color:#ffd75a;font:bold 15px 'DejaVu Serif',serif}
.ap .g{display:grid;grid-template-columns:1fr 1fr;gap:10px;padding:12px}.ap .c{border:1px solid #3b3022;border-radius:8px;background:#1d1812;padding:0 12px 8px}
.ap h4{margin:0 -12px 6px;padding:6px 12px;border-bottom:1px solid #3b3022;color:#ffd75a;font-size:13px}.ap .rw{display:flex;align-items:center;gap:7px;min-height:28px}.ap .rw em{color:#eadfc0;font-style:normal;margin-right:auto}
.ap .rw i{font-style:normal;width:46px;text-align:center;font-weight:bold;color:#fff}.ap .b{border:1px solid #5c4a2b;background:#2b2214;color:#e8bf6b;border-radius:6px;padding:2px 10px;font-size:12px;font-weight:bold}
.ap .p{background:#e8c259;border-color:#ffe08c;color:#120d03}.ap .s{width:30px;height:15px;border-radius:9px;background:#2a2418;border:1px solid #6e5c2e;position:relative}.ap .s:after{content:"";position:absolute;left:2px;top:2px;width:11px;height:11px;border-radius:6px;background:#7d7363}
.ap .s.on{background:#d9a84d;border-color:#ffd759}.ap .s.on:after{left:17px;background:#fff5db}.ap .d{color:#b9b2a0;font-size:11.5px}</style>"""
def ap_step(label, value): return f'<div class="rw"><em>{label}</em><span class="b">-</span><i>{value}</i><span class="b">+</span></div>'
def ap_sw(label, on): return f'<div class="rw"><em>{label}</em><span class="s{" on" if on else ""}"></span></div>'
app = f"""{APPCSS}<div class="ap"><div class="h"><img src="data:image/png;base64,{logo}" style="width:20px">Appearance<span style="margin-left:auto;color:#b9b2a0">×</span></div><div class="g">
<div class="c"><h4>Size</h4>{ap_step("Scale","120%")}{ap_step("Text","13")}{ap_step("Icons","18")}{ap_step("Background","40%")}</div>
<div class="c"><h4>Layout</h4><div class="rw"><span class="b p">One line</span><span class="b">One column</span></div><div class="d" style="margin:4px 0">Or drag the grip at the corner of the bar (bar unlocked).</div>{ap_sw("Show border",1)}{ap_sw("Show icons",1)}</div>
<div class="c"><h4>Buttons and tooltip</h4>{ap_sw("Warning history",1)}{ap_sw("Loot",1)}{ap_sw("Notes",1)}{ap_sw("Full tooltip",0)}</div>
<div class="c"><h4>Hide the bar</h4>{ap_sw("In combat",1)}{ap_sw("In dungeons and raids",0)}<div class="d">Also in arenas and battlegrounds.</div></div>
<div style="grid-column:1/3;text-align:right"><span class="b">Restore defaults</span></div></div></div>"""
small = hbar(BAR_ITEMS[:4], "font-size:12px;transform:scale(.9)")
big = hbar(BAR_ITEMS[:4], "font-size:17px;background:#0004;border-color:#0000")
page("farol-07-appearance-settings", f'{app}<div style="display:flex;flex-direction:column;gap:30px;align-items:flex-start;zoom:.9"><div class="dim">Small · compact</div>{small}<div class="dim">Large · transparent</div>{big}</div>',
     "Make it yours: shape, size, background, hide in combat", "Do seu jeito: formato livre, tamanho do texto e ícones, fundo, esconder em combate")
# 8. Progress: XP, reputation, resets
pbar = hbar([("📖",'XP 46% <span class="blue">+12%</span>'),("⏳",'XP/h 18.4k · 42m'),REP_ITEM,("⛏️", 'Mining <span class="r">150/150</span>'),
             ("🎯",'Goal 500g <span class="y">44%</span> ~27m · Lv 40 <span class="y">36%</span> ~6h 10m')], "font-size:13px")
ptip = """<div class="tip" style="width:470px"><div style="color:#33ccff;font-weight:bold;margin-bottom:4px">Farol</div>
<div class="row"><span class="k">Experience</span><span>11,040 / 24,000 (46%)</span></div>
<div class="row"><span class="k">XP per hour</span><span>18.4k</span></div>
<div class="row"><span class="k">Next level in</span><span>42m</span></div>
<div style="height:6px"></div>
<div class="row"><span class="k">Reputation</span><span>Harbor Guild</span></div>
<div class="row"><span class="k">Standing</span><span class="g">Honored</span></div>
<div class="row"><span class="k">Progress</span><span>4.2k / 12.0k (35%)</span></div>
<div class="row"><span class="k">Reputation per hour</span><span>+600</span></div>
<div class="row"><span class="k">Next standing in</span><span>13h 00m</span></div>
<div style="height:6px"></div>
<div class="row"><span class="k">Mining</span><span><span class="r">150/150</span> (+23 this session)</span></div>
<div style="color:#ff6666;font-size:13px">&nbsp;&nbsp;&nbsp;at the training limit — find a trainer</div>
<div class="row"><span class="k">Cooking</span><span>60/75</span></div>
<div style="height:6px"></div>
<div class="k">Goals</div>
<div class="row"><span>&nbsp; Gold 500g</span><span>223g of 500g (44%)</span></div>
<div class="row dim"><span>&nbsp;&nbsp;&nbsp; estimate: ~27m (around 22:41) · pace 600g per hour</span><span></span></div>
<div class="k">Farm (item goals)</div>
<div class="row"><span>&nbsp; Silk Cloth</span><span class="y">27/40</span></div>
<div class="row dim"><span>&nbsp;&nbsp;&nbsp; +18 this session (~24/h) · ~32m left</span><span></span></div>
<div class="row"><span>&nbsp; Iron Ore</span><span class="g">20/20</span></div>
<div class="k">Quests — 17 / 20</div>
<div class="row"><span>&nbsp; Value of the ready ones</span><span>+7.4k XP · +18s</span></div>
<div class="row"><span>&nbsp; <span class="g">Turning them all in: level 35 → 36 (6.5k XP left over)</span></span><span></span></div>
<div class="row"><span>&nbsp; <span class="g">Ready to turn in (3)</span></span><span></span></div>
<div class="row"><span>&nbsp; <span style="color:#ff8040">[35]</span> The Echo Cavern</span><span class="dim">3/8</span></div>
<div style="height:6px"></div>
<div class="k">Rested XP of your characters (estimate)</div>
<div class="row"><span>&nbsp; Mira (34)</span><span>150% <span class="g">full</span> <span class="dim">inn/city</span></span></div>
<div class="row"><span>&nbsp; Tomas (22)</span><span>84% full in ~2d 1h <span class="dim">inn/city</span></span></div>
<div style="height:6px"></div>
<div class="row"><span class="k">Daily reset in</span><span>5h 12m (02:17 local · 05:17 server)</span></div>
<div class="row"><span class="k">Weekly reset in</span><span>2d 4h (Wed 01:05 local · 04:05 server)</span></div>
<div class="k">Saved instances</div>
<div class="row"><span>&nbsp; Cinder Caverns</span><span>7/10 bosses &nbsp;reset in 2d 4h</span></div></div>"""
page("farol-08-progress-xp-reputation-professions", f'<div style="display:flex;flex-direction:column;gap:12px;align-items:center;transform:scale(.72);margin-top:10px">{pbar}{ptip}</div>',
     "Progress: XP, reputation, professions, goals, farm, quests", "Seu progresso: XP, reputação, profissões, metas, farm e missões")
# 9. Session summary (chat only)
def chatline(text): return f'<div><span style="color:#33ccff">Farol:</span> {text}</div>'
G = lambda g, sv: f'<span class="g">+</span>{g}<span class="gold">g</span> {sv}<span class="silver">s</span>'
summary_lines = [
    "session summary (2h 14m):",
    f"&nbsp;&nbsp;Gold: {G(38, 12)} ({G(17, 6)}/h) · XP: +84.2k (1 level, 37.6k/h)",
    "XP by source: quests 64% · monsters 33% · other 3% <span class=\"dim\">(optional)</span>",
    f"Gold by source: quests {G(21, 40)} · loot {G(9, 15)} · sales {G(12, 80)} · purchases and repairs <span class=\"r\">-</span>5<span class=\"gold\">g</span> 23<span class=\"silver\">s</span>",
    'Reputation: +1.3k Harbor Guild (<span class="g">Honored</span> → <span style="color:#00b3ff">Revered</span>)',
    "Loot: 46 (3 rares, 1 epic) · Warnings: 2",
]
for i in range(2, len(summary_lines)): summary_lines[i] = "&nbsp;&nbsp;" + summary_lines[i]
def chatbox(title, lines, width=760):
    return (f'<div style="width:{width}px"><div class="dim" style="margin:0 0 6px 4px;font-size:14px">{title}</div>'
            '<div class="tip" style="font-size:15px;line-height:1.7;background:#000a;border-color:#3a3f55">'
            + "".join(chatline(l) for l in lines) + '</div></div>')
last_lines = ["last session (Yesterday 23:41, 2h 14m):"] + summary_lines[1:]
page("farol-09-session-summary-chat", f'''<div style="display:flex;flex-direction:column;gap:26px;align-items:center">
{chatbox("/farol summary — any time, only in your own chat", summary_lines, 940)}
{chatbox("Next login — the last session (not after /reload)", last_lines, 940)}</div>''',
     "Session summary: gold & XP by source, rep, loot", "Resumo da sessão: ouro e XP por origem, reputação e saques — só no seu chat")

# 10. Tasks: daily and weekly checklist that resets on its own
TASK_BAR = hbar([("🔭",'<span class="g">60</span> fps'),("🌍",'<span class="zone">Lighthouse Bay</span>'),("📜",'Tasks <span class="y">3/5</span>'),
                 ("📜",'Daily 5h 12m · Weekly 2d 4h')], "font-size:14px")
TASK_BAR = TASK_BAR.replace('<span class="ic">📜</span><span>Tasks', '<span class="ic">📋</span><span>Tasks', 1)
ttasks = """<div class="tip" style="width:420px"><div style="color:#33ccff;font-weight:bold;margin-bottom:4px">Farol · Tasks</div>
<div class="row"><span class="k">Tasks</span><span>3 / 5</span></div>
<div class="row"><span>&nbsp; Fishing daily <span class="dim">(daily)</span></span><span class="g">done</span></div>
<div class="row"><span>&nbsp; Cooking daily <span class="dim">(daily)</span></span><span class="y">to do</span></div>
<div class="row"><span>&nbsp; Sell on the auction house <span class="dim">(daily)</span></span><span class="g">done</span></div>
<div class="row"><span>&nbsp; Ember Depths <span class="dim">(weekly)</span></span><span class="y">to do</span></div>
<div class="row"><span>&nbsp; Guild bank deposit <span class="dim">(weekly)</span></span><span class="g">done</span></div>
<div class="row dim"><span>&nbsp; reset in</span><span>daily 5h 12m · weekly 2d 4h</span></div></div>"""
def trow(name, kind, done):
    return (f'<div class="ck" style="justify-content:space-between"><span><span class="box">{"✓" if done else ""}</span>&nbsp;'
            f'<span class="{"g" if done else ""}">{name}</span></span><span><span class="dim" style="font-size:12px">{kind}</span>&nbsp;&nbsp;'
            '<span class="btn" style="padding:1px 7px">X</span></span></div>')
twin = ('<div class="win" style="width:470px"><div class="x">×</div><div class="t">Tasks</div>'
        '<div class="dim" style="font-size:12px;margin-bottom:6px">Tick what you have done. Daily tasks reset at the daily reset; weekly, at the weekly one.</div>'
        + '<div style="display:flex;gap:8px;align-items:center;margin-bottom:8px"><span class="input" style="min-width:200px;text-align:left;color:#888;font-style:italic">New task...</span>'
          '<span class="btn">Type: Daily</span><span class="btn">Add</span></div>'
        + trow("Fishing daily", "daily", True) + trow("Cooking daily", "daily", False) + trow("Sell on the auction house", "daily", True)
        + trow("Ember Depths", "weekly", False) + trow("Guild bank deposit", "weekly", True)
        + '<div class="ck" style="margin-top:10px"><span class="box">✓</span>Warn 1 h before the daily reset if a daily task is left</div>'
        + '<div class="dim" style="font-size:12px;margin-top:4px">Daily reset in 5h 12m · weekly in 2d 4h</div>'
        + '<div style="display:flex;justify-content:space-between;align-items:center;margin-top:8px;font-size:12.5px;padding:5px 8px;background:#ffd75a14;border:1px solid #ffd75a44;border-radius:4px">'
          '<span>Task removed: Old errand</span><span class="btn" style="padding:1px 10px">Undo</span></div></div>')
twarn = ('<div class="tip" style="width:420px;font-size:13px"><span style="color:#33ccff">Farol:</span> <span style="color:#ff9900">'
         '1 daily task left and the daily reset is in 58m.</span> <span class="dim">(Silence / Remind in 10 min)</span></div>')
page("farol-10-daily-weekly-tasks", f'<div style="display:flex;flex-direction:column;gap:16px;align-items:flex-start">{TASK_BAR}{ttasks}{twarn}</div>{twin}',
     "Daily & weekly tasks that reset on their own", "Tarefas diárias e semanais que zeram sozinhas no reset")

# 11. Dungeon and raid runs
RUN_BAR = hbar([("🔭",'<span class="g">60</span> fps'),("🔨",'Dur <span class="y">54%</span>'),
                 ("🗝️",'<span class="zone">Ember Depths</span> 18m · <span class="blue">+4.2k XP</span> · <span class="g">+</span>12<span class="gold">g</span>'),
                 ("⏳",'XP/h 14.0k · 1h 05m')], "font-size:14px")
run_summary = ('<div class="tip" style="width:560px;font-size:14px;line-height:1.7;background:#000a;border-color:#3a3f55">'
    '<div><span style="color:#33ccff">Farol:</span> left <span class="zone">Ember Depths</span> (dungeon): <b>32m</b></div>'
    '<div><span style="color:#33ccff">Farol:</span> &nbsp;XP: <span class="blue">+6.8k</span> · Gold: <span class="g">+</span>18<span class="gold">g</span> 40<span class="silver">s</span> · Loot: 14 (<span class="q3">2 rares</span>, <span class="q4">1 epic</span>) · Deaths: 1</div></div>')
RUNS = [("Today 21:42","Ember Depths","32m","+6.8k","+18g 40s","14",'<span class="q4">1 epic</span>',""),
        ("Today 19:05","Sunken Vault","48m","+9.9k","+25g 10s","21",'<span class="q3">2 rares</span>',"2"),
        ("Yesterday","Ember Depths","35m","+7.1k","+16g 05s","12",'<span class="q3">1 rare</span>',""),
        ("Yesterday","Harbor Crypt","27m","+5.2k","+9g 80s","10","",""),
        ("Nov 13","Lighthouse Caverns","1h 12m","+14.6k","+41g 20s","33",'<span class="q3">3 rares</span>',"1")]
rrows = "".join(f'<div class="rrow"><span class="dim">{d}</span><span class="zone">{n}</span><span>{t}</span><span class="blue">{x}</span><span>{g}</span><span>{l} {q}</span><span class="r">{m}</span></div>' for d, n, t, x, g, l, q, m in RUNS)
run_win = (f'<div class="win" style="width:680px"><div class="x">×</div><div class="t">Dungeons and raids</div>'
    '<div class="dim" style="font-size:12px;margin-bottom:6px">This character\'s last 10 dungeons and raids. Your own numbers only; nothing is sent.</div>'
    '<div class="rrow head"><span>When</span><span>Instance</span><span>Time</span><span>XP</span><span>Gold</span><span>Loot</span><span>Deaths</span></div>'
    + rrows + '<div style="display:flex;justify-content:space-between;align-items:center;margin-top:8px"><span class="ck" style="margin:0"><span class="box">✓</span>Show the summary in chat when leaving</span><span class="btn">Clear history</span></div></div>')
RUN_CSS = """.rrow{display:grid;grid-template-columns:82px 140px 54px 56px 76px 128px 44px;gap:5px;font-size:13px;padding:2px 0;border-bottom:1px solid #ffffff10}
.rrow.head{color:#ffd100;font-weight:bold;font-size:12px}"""
page("farol-11-dungeon-raid-runs", f'<div style="display:flex;flex-direction:column;gap:14px;align-items:center;transform:scale(.92)">{RUN_BAR}{run_summary}{run_win}</div>',
     "Dungeon & raid log: time, XP, gold, loot, deaths", "Registro de masmorras e raides: tempo, XP, ouro, saques e mortes", RUN_CSS)
# 12. Completed quests of each character
QD = [("32","Delivery to Lighthouse Bay","#4127","North Vale","Today 21:40"),("31","Wolves of the Gray Hill","#4093","Gray Hill","Today 20:58"),
      ("31","The Torn Map","#4088","Old Harbor","Today 20:12"),("30","Herbs for the Healer","#3961","North Vale","Yesterday 22:31"),
      ("30","The Tall Tower (group)","#3954","Dry Moor","Yesterday 21:05"),("29","Letters for the Keeper","#3810","Old Harbor","Nov 20"),
      ("29","Ore from the Deep Mine","#3802","Deep Mine","Nov 20"),("28","Road Patrol","#3755","Dry Moor","Nov 19")]
qrows = "".join(f'<div class="qrow"><span class="y">[{l}]</span><span>{n}</span><span class="dim">{i}</span><span class="dim">{z}</span><span class="dim" style="text-align:right">{d}</span></div>' for l, n, i, z, d in QD)
qwin = ('<div class="win" style="width:640px"><div class="x">×</div><div class="t">Completed quests</div>'
    '<div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:6px"><span>Character: <span class="btn" style="padding:2px 10px;color:#fff">Aldric — this one ▾</span></span>'
    '<span style="background:#000;border:1px solid #777;padding:3px 8px;width:200px;color:#888;font-size:13px">search by name or ID...</span></div>'
    '<div style="display:flex;justify-content:space-between;font-size:13px;margin-bottom:4px"><span>Recorded: <b>8</b></span><span>Known names: <b>37</b> of 412</span><span>Total in game: <b>412</b> <span class="dim">(includes internal markers)</span></span></div>'
    + qrows +
    '<div style="display:flex;justify-content:space-between;align-items:center;margin-top:8px"><span class="ck" style="margin:0"><span class="box">✓</span>Record turned-in quests (on this computer only; nothing is sent)</span><span class="dim" style="font-size:12px">1–8 of 8</span></div>'
    '<div class="ck" style="margin-top:4px"><span class="box"></span>Show quests from before recording (ID only)</div>'
    '<div style="display:flex;align-items:center;gap:8px;margin-top:6px;font-size:12px"><span class="k" style="color:#ffd100;width:auto">Wowhead (Ctrl+C):</span>'
    '<span style="background:#000;border:1px solid #c9a24a;padding:2px 8px;color:#fff">https://www.wowhead.com/forever/quest=4127</span></div></div>')
QD_BAR = hbar([("📜",'Quests <span class="g">12/20</span>'),("✅",'Completed 412')], "font-size:14px")
qtip = ('<div class="tip" style="width:330px"><div style="color:#33ccff;font-weight:bold;margin-bottom:4px">Farol · Completed quests</div>'
    '<div class="row"><span class="k">Aldric (this one)</span><span>412 · today +3</span></div>'
    '<div class="row"><span class="k">Mira (34)</span><span>468</span></div>'
    '<div class="row"><span class="k">Tor (12)</span><span>57</span></div>'
    '<div class="dim" style="margin-top:6px">Latest: Delivery to Lighthouse Bay · Wolves of the Gray Hill</div></div>')
QD_CSS = """.qrow{display:grid;grid-template-columns:40px 230px 56px 120px 106px;gap:6px;font-size:13px;padding:3px 0;border-bottom:1px solid #ffffff10}"""
page("farol-12-completed-quests", f'<div style="display:flex;flex-direction:column;gap:16px;align-items:flex-start">{QD_BAR}{qtip}</div>{qwin}',
     "Completed quests per character, with Wowhead links", "Missões concluídas de cada personagem, com busca e link do Wowhead", QD_CSS)

# 13. Up to 3 bars + per-character profiles
B1 = hbar([("🔭",'<span class="g">60</span> fps'),("⚡",'<span class="g">42</span> ms'),("🌍",'<span class="zone">Harbor Guild</span>'),("💰",'123<span class="gold">g</span> 45<span class="silver">s</span>')], "font-size:14px")
B2 = ('<div class="bar" style="font-size:14px">' + "".join(item(e, h) for e, h in [("📖",'XP 46%'),("⏳",'XP/h 18.4k · 42m'),("📜",'Quests <span class="g">12/20</span>')]) + '</div>')
B3 = ('<div class="vbar" style="font-size:14px">' + "".join(item(e, h) for e, h in [("⏰",'21:05'),("📜",'Daily 5h 12m'),("📋",'Tasks <span class="y">3/5</span>'),("🎒",'Bags <span class="y">8</span>/80')]) + '</div>')
bars = (f'<div style="display:flex;flex-direction:column;gap:14px;align-items:flex-start"><div class="dim">Bar 1 · top</div>{B1}'
        f'<div class="dim">Bar 2 · above the action bars</div>{B2}<div style="display:flex;gap:16px;align-items:flex-start"><div><div class="dim">Bar 3 · one column</div>{B3}</div></div></div>')
gen = f"""<div class="win menu3" style="width:520px"><div class="x">×</div><div class="t">Farol</div>{tabs("General")}
<div class="line"><span class="k" style="width:auto">Editing:</span><span class="btn" style="padding:2px 10px">Bar 1</span><span class="btn" style="padding:2px 10px">Bar 2</span><span class="btn hl" style="padding:2px 10px;color:#fff">Bar 3</span></div>
<div class="h">Profiles (advanced)</div>
<div class="line"><span>Profile:</span><span class="btn" style="padding:2px 10px;color:#fff">This character only ▾</span><span class="btn" style="padding:2px 10px">Copy from... ▾</span></div>
<div class="tip" style="margin:6px 0 0 150px;width:230px;font-size:13px;line-height:1.7"><div class="k">Copy from...</div><div>Account bars</div><div>Mira (34)</div><div>Tor (12)</div></div>
<div class="g" style="font-size:12px;margin-top:8px">Bars copied from Mira. Changed your mind? /farol profile undo</div></div>"""
page("farol-13-multiple-bars-profiles", bars + gen, "Up to 3 bars and a profile per character", "Até 3 barras e perfil por personagem — copiar de outro e desfazer", TAB_CSS)

# 14. Your characters: gold, rested XP, Hearthstone, saved instances
HB = hbar([("💰",'123<span class="gold">g</span> 45<span class="silver">s</span> <span class="dim">(Total 1482g)</span>'),("🏠",'Riverside Inn · <span class="g">ready</span>'),("📜",'Daily 5h 12m')], "font-size:14px")
ctip = """<div class="tip" style="width:560px"><div style="color:#33ccff;font-weight:bold;margin-bottom:4px">Farol</div>
<div class="row"><span class="k">Gold on this account (this realm)</span><span>1482g 10s</span></div>
<div class="row"><span>&nbsp; Aldric (60)</span><span>1020g 50s <span class="dim">Today · Riverside Inn</span></span></div>
<div class="row"><span>&nbsp; Mira (34)</span><span>338g 15s <span class="dim">Yesterday · Harbor Town</span></span></div>
<div class="row"><span>&nbsp; Lia (22) <span class="dim">— this one</span></span><span>123g 45s <span class="dim">Riverside Inn</span></span></div>
<div style="height:6px"></div>
<div class="k">Rested XP of your characters (estimate)</div>
<div class="row"><span>&nbsp; Mira (34)</span><span>150% <span class="g">full</span> <span class="dim">inn/city</span></span></div>
<div class="row"><span>&nbsp; Tor (12)</span><span>84% full in ~2d 1h <span class="dim">outside</span></span></div>
<div style="height:6px"></div>
<div class="row"><span class="k">Hearthstone</span><span>Riverside Inn · ready</span></div>
<div style="height:6px"></div>
<div class="k">Saved instances</div>
<div class="row"><span>&nbsp; Cinder Caverns</span><span>7/10 bosses · reset in 2d 4h</span></div>
<div class="row"><span>&nbsp; Aldric: Sunken Vault</span><span>reset in 4d 9h</span></div></div>"""
page("farol-14-your-characters-hearthstone", f'<div style="display:flex;flex-direction:column;gap:16px;align-items:center">{HB}{ctip}</div>',
     "Your characters: gold, rest, Hearthstone, lockouts", "Seus personagens: ouro, descanso, Pedra de Regresso e instâncias")

# 15. Where the XP and gold come from (optional)
def srow(a, b): return f'<div class="row"><span>&nbsp;&nbsp; {a}</span><span>{b}</span></div>'
sxp = ('<div class="tip" style="width:440px"><div style="color:#33ccff;font-weight:bold;margin-bottom:4px">Farol · Experience</div>'
       '<div class="row"><span class="k">XP per hour</span><span>6.6k · next level in 1h 12m</span></div>'
       '<div class="row"><span class="k">Where the XP came from (session)</span><span>8.1k</span></div>'
       '<div style="display:flex;height:8px;border-radius:4px;overflow:hidden;margin:4px 0"><i style="width:72%;background:#4da6ff"></i><i style="width:25%;background:#c07ad8"></i><i style="width:3%;background:#999"></i></div>'
       + srow("Quests (9 turned in)", "5.9k · 72%") + srow("Monsters", "2.0k · 25%") + srow("Other (places, professions)", "240 · 3%") + '</div>')
mg = lambda sign, g, sv: f'<span class="{"g" if sign == "+" else "r"}">{sign}</span>{g}{sv}'
sgold = ('<div class="tip" style="width:440px"><div style="color:#33ccff;font-weight:bold;margin-bottom:4px">💰 Gold</div>'
         '<div class="row"><span class="k">Gold this session</span><span><span class="g">+</span>1<span class="gold">g</span> 12<span class="silver">s</span></span></div>'
         '<div class="k">Where the gold came from (session)</div>'
         + srow("Quest rewards", '<span class="g">+</span>84<span class="silver">s</span>') + srow("Monster loot", '<span class="g">+</span>31<span class="silver">s</span>')
         + srow("Merchant: sales", '<span class="g">+</span>42<span class="silver">s</span>') + srow("Merchant: purchases and repairs", '<span class="r">-</span>45<span class="silver">s</span>')
         + srow("Other (mail, auction, trade)", '0<span class="copper">c</span>') + '</div>')
snote = ('<div class="tip" style="width:440px;font-size:13px;background:#0b1424e8;border-color:#c9a24a88">Off by default — turn it on in Menu &gt; General or <b>/farol source on</b>. '
         'Only events the game already sends; nothing is sent. The sum always matches the session.</div>')
page("farol-15-xp-gold-by-source", f'{sxp}<div style="display:flex;flex-direction:column;gap:16px">{sgold}{snote}</div>',
     "Where your XP and gold come from (optional)", "De onde vem o seu XP e o seu ouro (opcional)")

# 16. Messages in a chat tab of their own + diagnostics
CHAT_CSS = """.ctabs{display:flex;gap:3px}.ctabs span{background:#1a1a22d0;border:1px solid #ffffff33;border-bottom:none;border-radius:6px 6px 0 0;padding:3px 12px;font-size:13px;color:#ccc}
.ctabs span.on{background:#3a3a46;color:#fff}.cwin{background:#000a;border:1px solid #ffffff22;border-radius:0 6px 6px 6px;padding:10px 14px;font-size:13.5px;line-height:1.6}"""
diag = ["<span class=\"y\">Diagnostics</span> <span class=\"dim\">(read-only: nothing is sent or requested from the server)</span>",
        'Character: Lia Rivers · game realm: "" (empty) → saved as this realm',
        'Name from the game: "Lia" + "Rivers" · name used: "Lia Rivers"',
        'Gold now: 123<span class="gold">g</span> 45<span class="silver">s</span> 67<span class="copper">c</span>',
        'Last logout: the game reported 0 gold → the previous value was kept <span class="g">(protection active)</span>',
        "Events this session: quest turn-in 3 · reward window 3 · quest accepted 4 · gold changed 11",
        'Quest turn-in: the game reports it normally <span class="g">(ok)</span>',
        "Reward of the last turn-in: XP 3131 · gold 0g 18s 0c"]
cwin = ('<div style="width:700px"><div class="ctabs"><span>General</span><span>Combat Log</span><span class="on">Farol</span></div>'
        '<div class="cwin">' + "".join(chatline(l) for l in diag) + '</div></div>')
cmenu = f"""<div class="win menu3" style="width:440px"><div class="x">×</div><div class="t">Farol</div>{tabs("General")}
<div class="h">Chat and messages</div>
<div class="line"><span>Farol messages in:</span><span class="btn" style="padding:2px 10px;color:#fff">Farol ▾</span></div>
<div class="tip" style="margin:4px 0 0 140px;width:250px;font-size:13px;line-height:1.7"><div>Main chat (default)</div><div>Combat Log</div><div><span class="k">✓</span> Farol</div><div class="dim">(new tab: right-click the chat)</div></div>
<div class="dim" style="font-size:12px;margin-top:8px">Farol only writes in your own chat; it never creates or changes your chat tabs.</div></div>"""
page("farol-16-chat-tab-diagnostics", f'{cwin}{cmenu}', "A chat tab of its own + /farol diag", "Mensagens numa aba de chat própria e /farol diagnostico", TAB_CSS + CHAT_CSS)

# 17. Minimap button + colorblind-friendly colors
mm = """<div style="position:relative;width:250px;height:250px">
<div style="position:absolute;inset:0;border-radius:50%;background:radial-gradient(circle at 40% 40%,#6b5a3a,#2f2618 70%);border:6px solid #8a7444;box-shadow:0 10px 30px #000"></div>
<div style="position:absolute;right:-6px;top:36px;width:40px;height:40px;border-radius:50%;background:#111;border:3px solid #c9a24a;display:flex;align-items:center;justify-content:center;overflow:hidden">
<img src="data:image/png;base64,LOGO" style="width:30px;height:30px;border-radius:5px"></div></div>""".replace("LOGO", logo)
mtip = ('<div class="tip" style="width:330px;font-size:13px"><div style="color:#33ccff;font-weight:bold">Farol</div>'
        '<div>Left-click: show/hide the bar</div><div>Right-click: hide all bars (this session)</div><div>Drag: move around the minimap</div>'
        '<div class="dim">/farol minimap off · lock</div></div>')
CB = lambda good, warn, bad: hbar([("🔭",f'<span style="color:{good}">60</span> fps'),("⚡",f'<span style="color:{warn}">172</span> ms'),("🔨",f'Dur <span style="color:{bad}">18%</span>'),("🎒",f'Bags <span style="color:{warn}">8</span>/80')], "font-size:14px")
cbs = (f'<div style="display:flex;flex-direction:column;gap:12px;align-items:flex-start"><div class="dim">Default: good · attention · alert</div>{CB("#40ff40","#ffff3a","#ff6666")}'
       f'<div class="dim">Colorblind-friendly (Menu &gt; General): blue · yellow · orange</div>{CB("#66b3ff","#ffff3a","#ff8a33")}</div>')
page("farol-17-minimap-colorblind", f'<div style="display:flex;flex-direction:column;gap:14px;align-items:center">{mm}{mtip}</div>{cbs}',
     "Minimap button and colorblind-friendly colors", "Botão no minimapa e cores para daltonismo")

# 18. Notepad (account-wide notes with a done checkbox)
NCSS = """.ncols{display:grid;grid-template-columns:250px 1fr;gap:14px}
.nlst{background:#0006;border:1px solid #6e5b2e66;border-radius:5px;padding:6px}
.ni{display:flex;align-items:center;gap:8px;padding:4px 6px;border-radius:4px;font-size:14px}.ni.sel{background:#ffd10022;outline:1px solid #ffd10066}
.ndone{color:#8c8c8c;text-decoration:line-through}
.nsep{color:#9a9a9a;font-size:12px;margin:6px 6px 2px;border-top:1px solid #ffffff1a;padding-top:5px}
.ned{background:#000;border:1px solid #777;border-radius:4px;padding:8px 10px;font-size:14px;line-height:1.5;min-height:190px}
.nttl{background:#000;border:1px solid #c9a24a;border-radius:4px;padding:4px 10px;color:#ffd100;font-weight:bold;font-size:15px;margin-bottom:6px}"""
def nrow(title, done=False, sel=False):
    return (f'<div class="ni{" sel" if sel else ""}"><span class="box" style="width:16px;height:16px;font-size:12px">{"✓" if done else ""}</span>'
            f'<span class="{"ndone" if done else ""}">{title}</span></div>')
nwin = ('<div class="win" style="width:760px"><div class="x">×</div><div class="t">Notes (3/5 pending)</div><div class="ncols"><div class="nlst">'
        + nrow("Leather farming route", sel=True) + nrow("Buy at the auction house") + nrow("Friday group at 21:00")
        + '<div class="nsep">Done</div>' + nrow("Train Cooking", True) + nrow("Sell the cloth", True)
        + '<div style="margin-top:10px;display:flex;gap:6px;flex-wrap:wrap"><span class="btn">+ New note</span><span class="btn">Clear done</span></div></div>'
        + '<div><div class="nttl">Leather farming route</div><div class="ned">1. Start in the hills north of the camp<br>2. Follow the river to the old bridge<br>'
          '3. Back by the road (passes the merchant)<br><br>Goal: 40 medium leather before the Friday group.</div>'
        + '<div style="display:flex;justify-content:space-between;align-items:center;margin-top:8px"><span class="dim" style="font-size:12px">164 / 500 · saved as you type</span>'
          '<span><span class="btn">✓ Done</span> <span class="btn">Delete</span></span></div>'
        + '<div style="display:flex;justify-content:space-between;align-items:center;margin-top:8px;font-size:12.5px"><span>Deleted: Old list</span><span class="btn" style="padding:2px 10px">Undo</span></div>'
        + '</div></div></div>')
NB = hbar([("📒",'Notes <span class="y">3</span>/5'),("⏰",'21:05')], "font-size:14px")
NB = NB[:-len('</div>')] + '<span class="qb" style="box-shadow:0 0 0 2px #ffd75a">📓<span class="badge" style="color:#ffff3a">3</span></span></div>'
ntip = ('<div class="tip" style="width:300px"><div style="color:#33ccff;font-weight:bold;margin-bottom:4px">Farol · Notes</div>'
        '<div class="row"><span class="k">Notes</span><span>3 pending of 5</span></div>'
        '<div>&nbsp;&nbsp; Leather farming route</div><div>&nbsp;&nbsp; Buy at the auction house</div><div>&nbsp;&nbsp; Friday group at 21:00</div>'
        '<div class="dim" style="margin-top:4px">📓 button: click opens/closes · Shift-click: new note</div></div>'
        '<div class="tip" style="width:300px;font-size:13px;background:#0b1424e8;border-color:#c9a24a88">Key binding of your choice: Esc &gt; Options &gt; Keybindings &gt; AddOns &gt; Farol &gt; <b>Notes</b></div>')
page("farol-18-notepad", f'<div style="display:flex;flex-direction:column;gap:14px;align-items:flex-start">{NB}{ntip}</div>{nwin}',
     "Notepad: 10 notes, one click away", "Bloco de notas: 10 anotações da conta, a um clique (botão 📓 e tecla de atalho)", NCSS)

# 19. Kept items (for later recipes)
KCSS = """.kr{display:grid;grid-template-columns:26px 190px 110px 1fr 24px;gap:8px;align-items:center;padding:5px 2px;border-bottom:1px solid #ffffff10;font-size:14px}
.khd{display:grid;grid-template-columns:26px 190px 110px 1fr 24px;gap:8px;color:#ffd100;font-size:12px;font-weight:bold;padding-bottom:3px;border-bottom:1px solid #6e5b2e;margin-top:8px}
.kic{width:22px;height:22px;border:1px solid #b7a26b;border-radius:3px;background:#2a2418;display:flex;align-items:center;justify-content:center;font-family:'Noto Color Emoji';font-size:13px}
.kin{background:#000;border:1px solid #777;border-radius:3px;padding:3px 8px;color:#888;font-style:italic;font-size:13px}"""
def krow(icon, name, cls, have, why):
    return (f'<div class="kr"><span class="kic">{icon}</span><span class="{cls}">{name}</span><span>{have}</span><span>{why}</span>'
            '<span class="btn" style="padding:1px 6px">X</span></div>')
kwin = ('<div class="win" style="width:680px"><div class="x">×</div><div class="t">Kept items (4)</div>'
        '<div class="kin" style="margin-bottom:6px">Item name (or /farol keep + Shift-click the item)</div>'
        '<div style="display:flex;gap:8px;align-items:center"><span class="kin" style="flex:1">Reason (optional): Alchemy recipe...</span>'
        '<span class="btn">When: level ▾</span><span class="kin" style="width:34px;font-style:normal;color:#fff;text-align:center">35</span><span class="btn">+ Keep</span></div>'
        '<div class="khd"><span></span><span>Item</span><span>Have</span><span>What for / when</span><span></span></div>'
        + krow("🌿", "Moonleaf herb", "q2", '12 <span class="dim">(8 bank)</span>', 'Alchemy recipe · <span class="y">level 35 — 7 to go</span>')
        + krow("✨", "Glimmer dust", "", '5', 'Enchanting · <span class="g">Enchanting 150 — ready</span>')
        + krow("🦎", "Marsh leather", "", '20 <span class="dim">(20 bank)</span>', 'bag for my alt · <span class="dim">no deadline</span>')
        + krow("🍖", "Old boar meat", "q0", '3', 'village quest · <span class="dim">no deadline</span>')
        + '<div class="ck" style="margin-top:8px"><span class="box">✓</span>Remind me when I open a merchant (kept items in my bags)</div>'
        + '<div class="ck"><span class="box">✓</span>Tell me when the time comes (once per character)</div>'
        + '<div class="ck"><span class="box"></span>Show "kept" in the item tooltip</div>'
        + '<div class="dim" style="font-size:12px;margin-top:4px">Kept items are left out of "Junk in bags". Farol never sells, moves or locks items.</div></div>')
kchat = ('<div class="cwin" style="width:520px;font-size:13.5px;line-height:1.6">'
         '<div><span style="color:#33ccff">Farol:</span> <span class="y">kept items in your bags: Moonleaf herb ×4 (Alchemy recipe), Old boar meat ×3 (village quest)</span></div>'
         '<div><span style="color:#33ccff">Farol:</span> <span class="g">you reached level 35: you can now use Moonleaf herb ×12 (Alchemy recipe). 8 are in the bank.</span></div></div>')
ktip = ('<div class="tip" style="width:300px"><div class="q2" style="font-weight:bold">Moonleaf herb</div><div>Trade goods</div>'
        '<div style="color:#ffd75a;margin-top:4px">Farol: kept — Alchemy recipe (level 35)</div></div>')
kpick = ('<div class="tip" style="width:420px;font-size:13.5px;line-height:1.5"><div class="dim" style="font-size:12px">Click the item box: 3 items with "moon" · wheel to scroll</div>'
         '<div class="row"><span>🌿 <span class="q2">Moonleaf herb</span></span><span>×12 <span class="dim">bags + bank</span></span></div>'
         '<div class="row"><span>🌙 Moonstone shard</span><span>×2 <span class="dim">bank</span></span></div>'
         '<div class="row"><span>🐟 <span class="q1">Moon perch</span></span><span>×5 <span class="dim">bags</span></span></div>'
         '<div class="dim" style="font-size:12px">bank noted: Today 07:40</div></div>')
page("farol-19-kept-items", f'{kwin}<div style="display:flex;flex-direction:column;gap:16px;align-items:flex-start">{kpick}{kchat}{ktip}</div>',
     "Kept items: save materials for later, get reminded", "Itens guardados: materiais para depois, com lembrete no comerciante e na hora certa",
     KCSS + CHAT_CSS)
# 20. Farol hub
HCSS = """.hub{position:relative;width:1060px;height:540px;background:linear-gradient(#17140f,#0d0c0a);border:3px solid #7a5f2a;border-radius:10px;box-shadow:0 0 0 2px #000,0 14px 40px #000;display:grid;grid-template-columns:190px 1fr;grid-template-rows:46px 1fr 30px;font:13px/1.35 'DejaVu Sans',sans-serif;color:#e8e2d0;transform:scale(.88);margin-top:46px}
.htop{grid-column:1/3;display:flex;align-items:center;justify-content:center;border-bottom:2px solid #5a4520;background:linear-gradient(#2a2112,#16120b);border-radius:8px 8px 0 0;position:relative}
.hban{font:bold 20px 'DejaVu Serif',serif;color:#ffd75a;padding:2px 34px;border:1px solid #7a5f2a;border-radius:4px;background:#1b150b}
.hmeta{position:absolute;right:12px;top:12px;display:flex;gap:8px;font-size:12px;color:#a89a78}.hpill{border:1px solid #6e5b2e;border-radius:3px;padding:1px 7px;color:#e8dcb8;background:#0c0a07}
.hmed{position:absolute;left:14px;top:9px;width:28px;height:28px;z-index:3}
.hside{border-right:2px solid #3e3018;background:#100e0a;padding:22px 8px 8px;display:flex;flex-direction:column;gap:1px}
.hnav{display:flex;align-items:center;gap:10px;padding:4px 10px;border-radius:4px;color:#d8cfb4;font-size:13px}.hnav i{font-style:normal;width:18px;font-family:'Noto Color Emoji'}
.hnav.on{background:linear-gradient(90deg,#5a3f12,#2a1f0d);color:#ffd75a;box-shadow:inset 3px 0 0 #ffd100;font-weight:bold}
.hx{position:absolute;right:12px;top:11px;width:22px;height:22px;border-radius:4px;background:#7a1c12;border:1px solid #d8a24a;color:#ffd;font:bold 14px/20px sans-serif;text-align:center}
.harr{float:right;margin-top:3px;width:20px;height:20px;border:1px solid #6e5b2e;border-radius:3px;background:#1b150b;color:#ffd75a;font:11px/18px sans-serif;text-align:center}
.hside.g{padding-top:8px}.hside.g .hnav{padding:2px 10px;font-size:12px}.hub.col .hside.g .hnav{justify-content:center;padding:2px 0}
.ghd{font:bold 10px 'DejaVu Sans';letter-spacing:1.2px;color:#b08a4a;text-transform:uppercase;margin:5px 10px 1px;border-bottom:1px solid #3e3018;padding-bottom:1px}
.gdv{height:1px;background:#4a3a1c;margin:6px 8px}
.hnav.off{color:#7d7563}.hnav.off i{filter:grayscale(1) brightness(.75);opacity:.7}
.hnav .offt{margin-left:auto;font-size:10px;color:#8a8270}
.hnav.pin{margin-top:auto;border-top:1px solid #3e3018;border-radius:0;padding-top:6px!important}
.harr2{width:22px;height:20px;border:1px solid #6e5b2e;border-radius:3px;background:#1b150b;color:#ffd75a;font:11px/18px sans-serif;text-align:center;margin:4px 0 0 auto}
.hub.col .harr2{margin:4px auto 0}
.hwho{margin-top:auto;border-top:1px solid #3e3018;padding:6px 10px 0;font-size:12px}.hwho b{color:#ffd75a}
.hmain{padding:10px 14px;display:grid;grid-template-columns:repeat(3,1fr);gap:9px;align-content:start}
.hcard{border:1px solid #7a5f2a;border-radius:6px;background:linear-gradient(#1c170f,#120f0a);padding:7px 10px}
.hcard h3{margin:0 0 4px;font:bold 11px 'DejaVu Sans';color:#ffb347;letter-spacing:1px;text-transform:uppercase;border-bottom:1px solid #5a452055;padding-bottom:3px}
.hrow{display:flex;justify-content:space-between;margin:2px 0;font-size:12.5px}.hbig{font-size:19px;font-weight:bold;color:#fff}
.hfoot{grid-column:1/3;border-top:2px solid #3e3018;display:flex;align-items:center;gap:6px;padding:0 12px;background:#0f0c08;border-radius:0 0 8px 8px}
.hrow>span:first-child:has(>div){flex:1}.hnew{display:inline-block;background:#3a6a2a;color:#d8ffd0;font-size:9px;border-radius:3px;padding:0 4px;margin-left:4px;letter-spacing:0}"""
HCSS += """.hsb{position:absolute;left:62px;top:14px;width:230px;border:1px solid #6b5a35;border-radius:3px;background:#050403;color:#fff;font-size:13px;padding:3px 8px;z-index:3}.hsb b{color:#ffd100;font-weight:normal}.hsb .dim{color:#8a8270}"""
# 3.46: botões da Central — interruptor, normal (bronze), principal (borda dourada) e perigo (vermelho com ⚠)
HCSS += """.k6t{width:34px;height:17px;border-radius:9px;border:1px solid #6e5b2e;background:#1c1710;position:relative;display:inline-block;vertical-align:middle}
.k6t i{position:absolute;top:1px;left:1px;width:13px;height:13px;border-radius:50%;background:#7d7464}
.k6t.on{background:linear-gradient(#d9b45a,#a07a2a);border-color:#ffd75a}.k6t.on i{left:18px;background:#fff6dc}
.k6l{font-size:11px;min-width:24px;text-align:right;color:#8a8270;display:inline-block;vertical-align:middle;margin-right:6px}.k6l.on{color:#ffd75a;font-weight:bold}
.k6n{display:inline-block;background:linear-gradient(#3a2e18,#241c0e);border:1px solid #8a6a2e;color:#ffd75a;font:bold 12px 'DejaVu Sans';padding:3px 11px;border-radius:4px;white-space:nowrap}
.k6n.pri{background:linear-gradient(#6a4a14,#3a2a0e);border-color:#ffd75a;box-shadow:0 0 6px #ffd10044}
.k6d{display:inline-block;background:linear-gradient(#a3281a,#5e130b);border:1px solid #ff8a6a;color:#ffe0d0;font:bold 12px 'DejaVu Sans';padding:3px 11px;border-radius:4px;white-space:nowrap}
.k6r{display:flex;align-items:center;justify-content:space-between;margin-top:6px;font-size:12.5px}"""
def tog(on): return f'<span><span class="k6l{" on" if on else ""}">{"On" if on else "Off"}</span><span class="k6t{" on" if on else ""}"><i></i></span></span>'
def swrow(label="Recording", on=True): return f'<div class="k6r"><span>{label}</span>{tog(on)}</div>'

navs = [("🏠","Home",True),("👥","Characters",0),("🎯","Goals",0),("📜","Quests",0),("⚒️","Professions",0),("📋","Tasks",0),("📒","Notes",0),("📦","Kept items",0),("🗝️","Dungeons",0),("👜","Loot",0),("⏰","Alarms",0),("🔔","Warnings",0),("⚙️","Settings",0)]
def pbar2(p, c):
    return f'<div style="width:100%;height:6px;border:1px solid #000;border-radius:3px;background:#222;overflow:hidden;margin:-1px 0 3px"><div style="width:{p}%;height:100%;background:{c}"></div></div>'
def hcard(title, rows, extra=""):
    return f'<div class="hcard" style="{extra}"><h3>{title}</h3>' + "".join(f'<div class="hrow"><span>{a}</span><span>{b}</span></div>' for a, b in rows) + '</div>'
# Barra lateral em grupos (3.45): Personagens · Progresso · Itens · Dia a dia; Configurações presa no pé; desligadas apagadas
GROUPED = [(None, [("🏠","Home"),("🧭","Getting started")]),
    ("Characters", [("👥","Characters"),("⚒️","Professions"),("📖","Recipes"),("🎖️","Reputations"),("📈","Timeline")]),
    ("Progress", [("🎯","Goals"),("📜","Quests"),("🗝️","Dungeons"),("⚔️","Combat")]),
    ("Items", [("🔍","Where is the item"),("📦","Kept items"),("👜","Loot"),("✉️","Mail")]),
    ("Day to day", [("📋","Tasks"),("📒","Notes"),("⏰","Alarms"),("🔔","Warnings")])]
GROUPED_OFF = {"Timeline", "Reputations", "Mail", "Combat"}
def grouped_side(active, col=False):
    def nav(e, n, pin=False):
        off = n in GROUPED_OFF and n != active
        cls = "hnav" + (" on" if n == active else "") + (" off" if off else "") + (" pin" if pin else "")
        if col: return f'<div class="{cls}"><i>{e}</i></div>'
        return f'<div class="{cls}"><i>{e}</i>{n}' + ('<span class="offt">off</span>' if off else "") + '</div>'
    h = ""
    for title, items in GROUPED:
        if title: h += '<div class="gdv"></div>' if col else f'<div class="ghd">{title}</div>'
        h += "".join(nav(e, n) for e, n in items)
    return h + nav("⚙️", "Settings", True) + f'<div class="harr2">{"▶" if col else "◀"}</div>'
FOOT_WHO = '<span style="color:#ffd75a;font-size:11px">Aldric</span><span class="dim" style="font-size:11px">· Level 26 · v3.47</span>'
def htop(q=None):
    box = f'<div class="hsb">{q}<b>|</b></div>' if q else '<div class="hsb"><span class="dim">Search Farol...</span></div>'
    return box + '<div class="htop"><span class="hban">Farol</span><span class="hx">×</span></div>'
# Cabeçalho padrão das seções (3.47): ícone + nome + estado; à direita "Recording" + interruptor e o apagar vermelho
HCSS += """.shd{display:flex;align-items:center;gap:10px;border:1px solid #c9a24a;border-radius:4px;background:#211a0f;padding:0 10px;margin:0 0 8px;height:34px;box-sizing:border-box}
.shd .si{font-family:'Noto Color Emoji';font-size:18px}.shd b{font:bold 13px 'DejaVu Sans';color:#ffd75a;display:block;line-height:1.2}
.shd .st{font-size:11px;color:#a89a78;line-height:1.2}.shd .rt{margin-left:auto;display:flex;align-items:center;gap:10px;font-size:12px}"""
HEADS = {
    "Home": ("🏠", "this session, goals, quests and warnings"), "Getting started": ("🧭", "5 of 18 features on"),
    "Characters": ("👥", "4 characters on this realm"), "Professions": ("⚒️", "3 professions"),
    "Recipes": ("📖", "64 recipes · 5 characters noted", "⚠ Clear notes"), "Reputations": ("🎖️", "9 factions", "⚠ Clear noted days"),
    "Timeline": ("📈", "90 days noted", "⚠ Clear history"), "Goals": ("🎯", "gold, level and item goals"),
    "Quests": ("📜", "146 quests recorded for this character", "sw"), "Dungeons": ("🗝️", "10 dungeon runs saved"),
    "Combat": ("⚔️", "12 fights saved", "⚠ Clear"), "Where is the item": ("🔍", "3 characters noted"),
    "Kept items": ("📦", "4 items kept · ready: 1"), "Loot": ("👜", "38 loots in the history"),
    "Mail": ("✉️", "9 letters · 5 characters noted", "⚠ Clear notes"), "Tasks": ("📋", "daily 2 of 3 · weekly 0 of 2"),
    "Notes": ("📒", "pending: 2 of 3"), "Alarms": ("⏰", "next: 07:30 (in 9h 12m)"),
    "Warnings": ("🔔", "7 warnings in the history"), "Settings": ("⚙️", "bar, warnings and general"),
    "": ("🔍", "results in cards: click to go there"),
}
HEAD_TITLE = {"": "Search"}
def shead(active):
    e = HEADS.get(active)
    if not e: return ""
    right = ""
    if len(e) > 2:
        right = '<span>Recording</span>' + tog(True) + (f'<span class="k6d">{e[2]}</span>' if e[2] != "sw" else "")
    return (f'<div class="shd"><span class="si">{e[0]}</span><div><b>{HEAD_TITLE.get(active, active)}</b><div class="st">{e[1]}</div></div>'
            f'<div class="rt">{right}</div></div>')
def with_head(main, active):
    m = re.match(r'<div class="hmain"( style="([^"]*)")?>', main)
    if not m or not main.endswith('</div>') or active not in HEADS: return main
    style = m.group(2) or ""
    inner = main[m.end():-6]
    return ('<div class="hmain" style="display:block">' + shead(active)
            + f'<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:9px;align-content:start;{style}">' + inner + '</div></div>')
hub_html = (f'<div class="hub" style="height:682px;transform:scale(.74);margin-top:0"><div class="hmed"><img src="data:image/png;base64,{logo}" style="width:28px;height:28px;display:block"></div>'
    + htop() + '<div class="hside g">' + grouped_side("Home") + '</div>'
    '<div class="hmain" style="display:block">' + shead("Home") + '<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:9px;align-content:start">'
    '<div class="hcard" style="grid-column:1/4"><h3>This session · 1h 12m</h3><div style="display:flex;gap:46px">'
    '<div><div class="dim" style="font-size:11px">Session gold</div><div class="hbig">+38<span class="gold">g</span> 12<span class="silver">s</span></div></div>'
    '<div><div class="dim" style="font-size:11px">Gold per hour</div><div class="hbig">+31<span class="gold">g</span> 45<span class="silver">s</span></div></div>'
    '<div><div class="dim" style="font-size:11px">Experience</div><div class="hbig">72% <span class="blue" style="font-size:13px">+12%</span></div></div>'
    '<div><div class="dim" style="font-size:11px">XP per hour</div><div class="hbig">17.8k</div></div></div>'
    '<div style="height:9px;border:1px solid #000;border-radius:3px;background:#222;margin:7px 0 2px;position:relative;overflow:hidden"><span style="position:absolute;left:0;top:0;bottom:0;width:72%;background:#7a4dff"></span><span style="position:absolute;left:72%;top:0;bottom:0;width:12%;background:#2a4f8a"></span></div>'
    '<div class="dim" style="font-size:11px">XP 72% of level 26 · rested +12% · next level in ~42m</div></div>'
    + hcard('Goals <span class="hnew">new</span>', [("Gold 500g", "24% · ~11h 50m"), (pbar2(24, "#3fbf3f"), ""), ("Level 30", "45% · ~9h 20m"), (pbar2(45, "#7a4dff"), ""), ("🌿 Moonleaf", "38/60 · ~40m"), (pbar2(63, "#ffd75a"), "")])
    + hcard('Now <span class="hnew">new</span>', [('<span class="hbig" style="font-size:15px">Old Crypt</span>', "37m"), ("XP", "+14.2k"), ("Gold", '+6<span class="gold">g</span> 40<span class="silver">s</span>'), ("Loot", "23 (2 rares)"), ('<span class="dim">outside a dungeon: the next alarm</span>', "")])
    + hcard("Quests", [("Ready to turn in", '<span class="g">5</span>'), ("Value of ready ones", ""), ("12.4k XP · 18s", ""), ('<span class="g">reaches level 27</span>', ""), (pbar2(85, "#ffd75a"), ""), ("Completed", "412")])
    + hcard("Tasks and resets", [("Daily 2/3", "5h 12m"), (pbar2(66, "#3fbf3f"), ""), ("Weekly 0/2", "2d 4h"), (pbar2(0, "#3fbf3f"), "")])
    + hcard("Gear and bags", [("Durability", '<span class="y">34%</span>'), (pbar2(34, "#ffd75a"), ""), ("Bags", "72/80 used"), (pbar2(90, "#ff8a33"), ""), ("Junk", "3g 26s (3)"), ("Hearthstone", "Lighthouse Bay - ready")])
    + hcard("Warnings and reminders", [("Last warning", '<span class="dim">Today 21:40</span>'), ('<span class="y">Bags almost full</span>', ""), ("Pending notes", "2/5"), ("Kept items", '4 · <span class="g">1 ready</span>'), ("Next alarm", "07:30")])
    + hcard("Characters and professions", [("Account gold (this realm)", "1482g 10s"), ("Characters noted", "3"), ("Professions", "First Aid 133/150 · Fishing 40/75")], "grid-column:1/4")
    + '</div></div><div class="hfoot" style="gap:5px">' + FOOT_WHO + '<span class="dim" style="margin-left:auto;font-size:11px">Click a card to open its section · read-only; nothing is sent</span></div></div>')
page("farol-20-hub-detailed-style", hub_html, "Two styles: simple, or everything in the Farol hub",
     "Dois estilos: simples, ou tudo na Central do Farol (barra lateral e cartões)", HCSS)
# 21. Hub: professions and characters (3.28)
PCSS = """.ptr{position:relative;height:12px;border:1px solid #000;border-radius:3px;background:#1c1c1c;margin:16px 30px 18px 0}
.ptr .f{position:absolute;left:0;top:0;bottom:0;background:#3fbf3f}.ptr .s{position:absolute;top:0;bottom:0;background:#ffd75a}
.ptk{position:absolute;top:-3px;bottom:-3px;width:2px;background:#c9a24a}.ptl{position:absolute;top:15px;font-size:10px;color:#a89a78;transform:translateX(-50%);white-space:nowrap}
.plim{position:absolute;top:-5px;bottom:-5px;width:3px;background:#ff8a33}.ptl.top{top:-15px;color:#e8dcb8}
.pb{display:inline-block;border:1px solid #6e5b2e;border-radius:9px;padding:0 7px;font-size:10.5px;color:#e8dcb8;margin-left:6px}
.pct{display:grid;grid-template-columns:1.3fr .5fr 1fr 1fr 1.2fr .8fr;gap:6px;padding:4px 6px;font-size:12px;border-bottom:1px solid #ffffff10}
.pct.h{color:#ffb347;font-weight:bold;font-size:10.5px;letter-spacing:1px}"""
def ptrack(level, limit, start, names=("Apprentice","Journeyman","Expert","Artisan")):
    pc = lambda v: v / 300 * 100
    h = f'<div class="ptr"><span class="f" style="width:{pc(start)}%"></span><span class="s" style="left:{pc(start)}%;width:{pc(level)-pc(start)}%"></span>'
    for v, n in zip((75, 150, 225, 300), names): h += f'<span class="ptk" style="left:{pc(v)}%"></span><span class="ptl" style="left:{pc(v)}%">{v} · {n}</span>'
    return h + f'<span class="plim" style="left:{pc(limit)}%"></span><span class="ptl top" style="left:{pc(limit)}%">your limit {limit}</span></div>'
def pcard(name, rank, sub, track, row):
    return (f'<div class="hcard"><h3 style="display:flex;justify-content:space-between;text-transform:none;font-size:13px;color:#ffd75a"><span>{name}<span class="pb">{rank}</span></span>'
            f'<span style="font-weight:normal;color:#e8e2d0">{sub}</span></h3>{track}<div class="hrow"><span>{row[0]}</span><span>{row[1]}</span></div></div>')
profs_main = ('<div class="hmain" style="display:block">'
    + pcard("First Aid", "Journeyman", '133 / 150 · <span class="y">17 to the limit</span>', ptrack(133, 150, 115), ("This session", '<span class="g">+18</span> points · ~16 per hour'))
    + '<div style="height:8px"></div>' + pcard("Herbalism", "Expert", "192 / 225", ptrack(192, 225, 192), ("This session", '<span class="dim">no change</span>'))
    + '<div style="height:8px"></div>' + pcard("Fishing", "Journeyman", '150 / 150 · <span class="y">at the limit</span>', ptrack(150, 150, 141), ("Next step", '<span class="y">find a trainer to learn Expert</span>'))
    + '</div>')
chars_main = ('<div class="hmain" style="display:block"><div class="hcard"><h3 style="display:flex;justify-content:space-between;text-transform:none;font-size:13px;color:#ffd75a"><span>Characters on this realm</span><span style="font-weight:normal;color:#a89a78;font-size:11px">Account gold: 1482g 10s</span></h3>'
    '<div class="pct h"><span>CHARACTER</span><span>LEVEL</span><span>GOLD</span><span>RESTED</span><span>HEARTHSTONE</span><span>SEEN</span></div>'
    '<div class="pct"><span class="y">Aldric — you</span><span>26</span><span>123g 45s</span><span>15%</span><span>Lighthouse Bay</span><span>now</span></div>'
    '<div class="pct"><span>Mira</span><span>34</span><span>1020g 50s</span><span class="g">full (150%)</span><span>Valley Village</span><span class="dim">Yesterday</span></div>'
    '<div class="pct"><span>Tor</span><span>12</span><span>338g 15s</span><span>62%</span><span>Old Harbor</span><span class="dim">Nov 8</span></div></div>'
    '<div style="height:8px"></div>' + hcard("Saved instances", [("Tor — Ancient Crypt", "2 of 5 bosses · resets in 2d 4h"), ("Mira — Sunken Tower", "5 of 5 bosses · resets in 5h 12m")])
    + '<div style="height:8px"></div>' + hcard("Rested XP", [("Mira (34)", '<span class="g">fully rested: ready to level</span>'), ("Tor (12)", "62% · full in ~2d 6h")]) + '</div>')
def hub_page(active, main):
    return (f'<div style="width:590px;height:{int(688*.555)}px;position:relative"><div class="hub" style="height:682px;transform:scale(.555);transform-origin:top left;margin:0;position:absolute;left:0;top:0"><div class="hmed"><img src="data:image/png;base64,{logo}" style="width:28px;height:28px;display:block"></div>'
        + htop() + f'<div class="hside g">{grouped_side(active)}</div>{with_head(main, active)}'
        '<div class="hfoot" style="gap:5px">' + FOOT_WHO + '<span class="dim" style="margin-left:auto;font-size:11px">read-only; nothing is sent</span></div></div></div>')
page("farol-21-hub-professions-characters", f'<div style="display:flex;gap:28px;align-items:center;margin-top:40px">{hub_page("Professions", profs_main)}{hub_page("Characters", chars_main)}</div>',
     "Professions to your limit, and all your characters", "Profissões até o seu limite e todos os seus personagens (Central do Farol)", HCSS + PCSS)
# 22. Hub: tasks, notes and kept items in cards (3.29)
TCSS = """.hpan{border:1px solid #7a5f2a;border-radius:6px;background:linear-gradient(#1c170f,#120f0a);padding:7px 10px;margin-bottom:8px}
.hpan h4{margin:0 0 5px;display:flex;justify-content:space-between;font:bold 14px 'DejaVu Serif',serif;color:#ffd75a}.hpan h4 small{font:11px 'DejaVu Sans';color:#a89a78}
.tbar{height:7px;border:1px solid #000;border-radius:3px;background:#222;margin:2px 0 6px;overflow:hidden}.tbar span{display:block;height:100%;background:#3fbf3f}
.tk{display:flex;align-items:center;gap:7px;margin:3px 0;font-size:12.5px}.tk .box{width:13px;height:13px;font-size:10px}
.kc{display:flex;gap:8px;align-items:center;border:1px solid #5a4520;border-radius:5px;background:#16120b;padding:4px 7px;font-size:12px}.kc .ki{font-size:22px;font-family:'Noto Color Emoji'}"""
def hub_small(active, main, scale=.37, search=None):
    return (f'<div style="width:{int(1066*scale)}px;height:{int(688*scale)}px;position:relative"><div class="hub" style="height:682px;transform:scale({scale});transform-origin:top left;margin:0;position:absolute;left:0;top:0"><div class="hmed"><img src="data:image/png;base64,{logo}" style="width:28px;height:28px;display:block"></div>'
        + htop(search) + f'<div class="hside g">{grouped_side(active)}</div>{with_head(main, active)}'
        '<div class="hfoot" style="gap:5px">' + FOOT_WHO + '<span class="dim" style="margin-left:auto;font-size:11px">read-only; nothing is sent</span></div></div></div>')
def tk(done, name, kind=""):
    return f'<div class="tk"><span class="box">{"✓" if done else ""}</span><span class="{"dim" if done else ""}">{name}</span><span class="btn" style="margin-left:auto;padding:0 5px">X</span></div>'
def tcol(title, sub, pct, items):
    return f'<div class="hpan" style="flex:1;height:250px"><h4>{title}<small>{sub}</small></h4><div class="tbar"><span style="width:{pct}%"></span></div>' + "".join(items) + '</div>'
tasks_main = ('<div class="hmain" style="display:block"><div class="hpan"><h4>New task<small>daily tasks reset at the daily reset; weekly ones at the weekly</small></h4>'
    '<div style="display:flex;gap:8px"><span class="kin" style="flex:1">New task...</span><span class="btn">Type: Daily</span><span class="btn">Add</span></div></div>'
    '<div style="display:flex;gap:8px">' + tcol("Daily", "2 of 3 · resets in 5h 12m", 66, [tk(1, "Fishing daily"), tk(1, "Cooking daily"), tk(0, "Herb run")])
    + tcol("Weekly", "0 of 2 · resets in 2d 4h", 0, [tk(0, "Ancient Crypt"), tk(0, "Sunken Tower")]) + '</div>'
    '<div class="hpan"><div class="tk"><span class="box">✓</span>Warn 1 h before the daily reset if a daily is left</div></div></div>')
notes_main = ('<div class="hmain" style="display:flex;gap:8px;align-items:flex-start"><div class="hpan" style="width:270px;height:400px;white-space:nowrap"><h4>Notes<small>2 of 3 pending</small></h4>'
    + tk(0, "Farm route") + tk(0, "Buy at the auction") + tk(1, "Train First Aid")
    + '<div style="margin-top:250px;display:flex;gap:6px"><span class="btn">+ New note</span><span class="btn">Clear done</span></div></div>'
    '<div class="hpan" style="flex:1;height:400px"><h4><span></span><small>edited Today 20:27</small></h4><div class="kin" style="font-style:normal;color:#fff">Farm route</div>'
    '<div class="kin" style="height:250px;margin-top:8px;font-style:normal;color:#e8e2d0;white-space:pre-line">Lake east of the village: herbs and fish.\nThen the old mine: copper.\nSell the junk before going back.</div>'
    '<div style="display:flex;gap:6px;margin-top:8px;align-items:center"><span class="dim" style="font-size:11px">96 / 500 · saved as you type</span><span class="btn" style="margin-left:auto">✓ Done</span><span class="btn">Delete</span></div></div></div>')
def kc(icon, name, cls, have, when):
    return f'<div class="kc"><span class="ki">{icon}</span><div style="flex:1"><div class="{cls}">{name}</div><div class="dim">{have}</div></div><div style="font-size:11px;text-align:right">{when}</div><span class="btn" style="padding:0 5px">X</span></div>'
keep_main = ('<div class="hmain" style="display:block"><div class="hpan"><h4>Keep an item<small>click the box to pick from your bags and bank</small></h4>'
    '<div class="kin" style="margin-bottom:5px">Item name (or /farol keep + Shift-click the item)</div>'
    '<div style="display:flex;gap:8px"><span class="kin" style="flex:1">Reason (optional): Alchemy recipe...</span><span class="btn">When: no deadline</span><span class="btn">+ Keep</span></div></div>'
    '<div style="display:grid;grid-template-columns:1fr 1fr;gap:6px;margin-bottom:8px">'
    + kc("🌿", "Moonleaf herb", "q2", "12 (8 bank) · Alchemy recipe", '<span class="y">level 35 — 7 to go</span>')
    + kc("✨", "Glimmer dust", "", "5 · Enchanting", '<span class="g">ready</span>')
    + kc("🦎", "Marsh leather", "", "20 (20 bank) · bag for my alt", '<span class="dim">no deadline</span>')
    + kc("🍖", "Old boar meat", "q0", "3 · village quest", '<span class="dim">no deadline</span>') + '</div>'
    '<div class="hpan"><h4>Reminders<small>only in your chat; nothing is sent</small></h4>'
    '<div class="tk"><span class="box">✓</span>Remind me when I open a merchant</div><div class="tk"><span class="box">✓</span>Tell me when the time comes</div></div></div>')
page("farol-22-hub-tasks-notes-kept", '<div style="display:flex;flex-direction:column;gap:10px;align-items:center;margin-top:64px">'
     f'<div style="display:flex;gap:20px">{hub_small("Tasks", tasks_main)}{hub_small("Notes", notes_main)}</div>{hub_small("Kept items", keep_main)}</div>',
     "Tasks, notes and kept items in cards", "Tarefas, anotações e guardados em cartões (Central do Farol)", HCSS + TCSS + KCSS)
# 23. Hub: goals, completed quests and dungeons in cards (3.30)
GCSS = """.trk{height:9px;border:1px solid #000;border-radius:3px;background:#222;overflow:hidden;margin:4px 0 3px;position:relative}.trk span{position:absolute;top:0;bottom:0;left:0}
.st{display:flex;gap:30px}.st .dim{font-size:11px}.big{font-size:18px;font-weight:bold;color:#fff}
.fc{border:1px solid #5a4520;border-radius:5px;background:#16120b;padding:5px 9px;font-size:12px}.fc .ki{font-size:20px;font-family:'Noto Color Emoji';margin-right:6px}
.qr{display:grid;grid-template-columns:44px 1fr 150px 90px;gap:8px;padding:3px 4px;font-size:12px;border-bottom:1px solid #ffffff10}
.qr.h{color:#ffb347;font-weight:bold;font-size:10.5px}.qr.sel{background:#3a2a0e;box-shadow:inset 3px 0 0 #ffd100}
.rc{display:grid;grid-template-columns:1fr 64px 64px 84px 96px 50px;gap:6px;align-items:center;padding:4px 6px;font-size:12px;border:1px solid #5a452066;border-radius:4px;background:#15110a;margin-bottom:4px}"""
def gtrk(p, color="#3fbf3f"): return f'<div class="trk"><span style="width:{p}%;background:{color}"></span></div>'
def gfc(icon, name, cls, have, goal, pct, sess, eta, color="#ffd75a"):
    return (f'<div class="fc"><div style="display:flex;align-items:center"><span class="ki">{icon}</span><span class="{cls}" style="flex:1">{name} {have}/{goal}</span>'
            f'<span class="kin" style="width:40px;font-style:normal;color:#fff">{goal}</span><span class="btn" style="padding:0 5px;margin-left:8px">X</span></div>'
            f'{gtrk(pct, color)}<div style="display:flex;justify-content:space-between" class="dim"><span>{sess}</span><span>{eta}</span></div></div>')
def gstat(items): return '<div class="st">' + "".join(f'<div><div class="dim">{a}</div><div class="big">{b}</div></div>' for a, b in items) + '</div>'
goals_main = ('<div class="hmain" style="display:block"><div style="display:flex;gap:8px">'
    '<div class="hpan" style="flex:1"><h4>Gold<small>goal 500g</small></h4>' + gstat([("You have", '123<span class="gold">g</span> 45<span class="silver">s</span>'), ("Left", "376g"), ("At this pace", "~11h 50m")])
    + gtrk(24) + '<div class="dim" style="font-size:11px">24% · 31g per hour this session</div><div style="display:flex;gap:6px;margin-top:5px"><span class="kin" style="width:70px;font-style:normal;color:#fff">500</span><span class="btn">Set</span><span class="btn">Clear</span></div></div>'
    '<div class="hpan" style="flex:1"><h4>Level<small>from 24 to 30</small></h4>' + gstat([("Now", '26 <span class="dim" style="font-size:12px">72%</span>'), ("Left", "3.3 levels"), ("At this pace", "~9h 20m")])
    + gtrk(45, "#7a4dff") + '<div class="dim" style="font-size:11px">45% of the way · 17800 XP per hour</div><div style="display:flex;gap:6px;margin-top:5px"><span class="kin" style="width:40px;font-style:normal;color:#fff">30</span><span class="btn">Set</span><span class="btn">Clear</span></div></div></div>'
    '<div class="hpan"><h4>Farm (items)<small>3 of 10 · shift-click the item or "+ Goal" in the loot window</small></h4><div style="display:grid;grid-template-columns:1fr 1fr;gap:6px">'
    + gfc("🌿", "Moonleaf herb", "q2", 38, 60, 63, "+14 this session", "~40m")
    + gfc("🪨", "Copper ore", "", 20, 20, 100, '<span class="g">reached</span>', "", "#3fbf3f")
    + gfc("🐟", "Lake perch", "q1", 7, 40, 17, "+7 this session", "~1h 30m") + '</div></div>'
    '<div class="hpan"><div class="tk"><span class="box">✓</span>Warn when a goal is reached (gold, level or farm)</div></div></div>')
def gqr(l, n, z, t, sel=False): return f'<div class="qr{" sel" if sel else ""}"><span class="y">[{l}]</span><span>{n}</span><span class="dim">{z}</span><span class="dim">{t}</span></div>'
quests_main = ('<div class="hmain" style="display:block"><div style="display:flex;gap:8px">'
    '<div class="hpan" style="flex:1.5"><h4>Completed quests<small></small></h4><div style="display:flex;gap:6px;align-items:center"><span>Character:</span><span class="btn">Aldric — this one ▾</span><span class="kin" style="flex:1">search by name or ID...</span></div></div>'
    '<div class="hpan" style="flex:1"><h4>Summary<small>on this computer only</small></h4>' + gstat([("Recorded", "146"), ("Today", "9"), ("Total in game", "412")]) + '</div></div>'
    '<div class="hpan"><h4>Recently turned in<small>click a row for the Wowhead link</small></h4><div class="qr h"><span>Level</span><span>Quest</span><span>Zone</span><span>When</span></div>'
    + gqr(24, "Wolves on the north road", "Mill Valley", "Today 21:42", True) + gqr(25, "A parcel for the smith", "Lighthouse Bay", "Today 21:10")
    + gqr(25, "The lost diary", "Grey Hills", "Today 20:31") + gqr(23, "Herbs for the healer", "Mill Valley", "Yesterday")
    + '<div style="display:flex;gap:6px;align-items:center;margin-top:6px"><span class="dim" style="font-size:11px">Wowhead (Ctrl+C):</span><span class="kin" style="flex:1;font-style:normal;color:#fff">https://www.wowhead.com/forever/quest=1520</span></div></div>'
    '<div class="hpan"><div class="tk"><span class="box"></span>Also show quests from before the record (by ID)</div></div></div>')
def grc(n, tm, xp, gold, loot, dead): return f'<div class="rc"><span>{n}</span><span>{tm}</span><span class="blue">{xp}</span><span>{gold}</span><span>{loot}</span><span>{dead}</span></div>'
runs_main = ('<div class="hmain" style="display:block"><div style="display:flex;gap:8px">'
    '<div class="hpan" style="flex:1.2;border-color:#c9a24a"><h4>Now: Ancient Crypt<small>dungeon · since 21:05</small></h4>' + gstat([("Time", "37m"), ("XP", "+14.2k"), ("Gold", '+6<span class="gold">g</span> 40<span class="silver">s</span>'), ("Loot", "23 (2 rares)")]) + '</div>'
    '<div class="hpan" style="flex:1"><h4>Last 10<small>average per run</small></h4>' + gstat([("Time", "42m"), ("XP", "+15.1k"), ("Gold", '+7<span class="gold">g</span> 10<span class="silver">s</span>')]) + '</div></div>'
    '<div class="hpan"><h4>History<small>4 of 10 · this character</small></h4>'
    + grc('Sunken Tower <span class="dim">· Today 19:40</span>', "48m", "+16.0k", "+8g 12s", "27 (1 rare)", "1")
    + grc('Ancient Crypt <span class="dim">· Yesterday</span>', "39m", "+13.9k", "+6g 05s", "21", "0")
    + grc('Stone Keep <span class="dim">· Nov 22</span>', "1h 52m", "+31.4k", "+14g 70s", "58 (1 epic)", '<span class="y">4</span>') + '</div>'
    '<div class="hpan" style="display:flex;align-items:center"><div class="tk" style="flex:1"><span class="box">✓</span>Show the summary in chat when leaving</div><span class="btn">Clear history</span></div></div>')
page("farol-23-hub-goals-quests-dungeons", '<div style="display:flex;flex-direction:column;gap:10px;align-items:center;margin-top:64px">'
     f'<div style="display:flex;gap:20px">{hub_small("Goals", goals_main)}{hub_small("Quests", quests_main)}</div>{hub_small("Dungeons", runs_main)}</div>',
     "Goals, completed quests and dungeons in cards", "Metas, missões concluídas e masmorras em cartões (Central do Farol)", HCSS + TCSS + KCSS + GCSS)
# 24. Hub: loot, alarms and warnings in cards; size grip (3.31)
LCSS = """.lr{display:grid;grid-template-columns:24px 1fr 40px 90px 64px 64px;gap:8px;align-items:center;padding:3px 6px;font-size:12px;border:1px solid #5a452066;border-radius:4px;background:#15110a;margin-bottom:4px}.lr .ki{font-family:'Noto Color Emoji';font-size:16px}
.ac{display:grid;grid-template-columns:16px 64px 1fr 90px 22px;gap:8px;align-items:center;padding:5px 8px;border:1px solid #5a452088;border-radius:5px;background:#15110a;margin-bottom:5px;font-size:12px}.atime{font-size:19px;font-weight:bold;color:#fff}
.day{color:#ffb347;font-weight:bold;font-size:11px;letter-spacing:1px;margin:5px 0 3px}.wh{display:grid;grid-template-columns:46px 1fr;gap:8px;padding:3px 6px;font-size:12px;border-left:2px solid #c9a24a;margin:0 0 4px 4px;background:#15110a}
.grip{position:absolute;right:8px;bottom:6px;font-size:30px;color:#ffd75a;line-height:1;text-shadow:0 0 6px #000}"""
def llr(icon, name, cls, qty, when):
    return f'<div class="lr"><span class="ki">{icon}</span><span class="{cls}">{name}</span><span>×{qty}</span><span class="dim">{when}</span><span class="btn" style="padding:0 4px">Keep</span><span class="btn" style="padding:0 4px;white-space:nowrap">+ Goal</span></div>'
loot_main = ('<div class="hmain" style="display:block"><div style="display:flex;gap:8px">'
    '<div class="hpan" style="flex:1.3"><h4>Filters<small>only what you looted</small></h4><div style="display:flex;gap:6px;align-items:center"><span>Show:</span><span class="btn">10 ▾</span><span>Quality:</span><span class="btn">Uncommon+ ▾</span></div></div>'
    '<div class="hpan" style="flex:1"><h4>Summary<small>in this list</small></h4>' + gstat([("Items", "10"), ("Uncommon+", '<span class="g">3</span>'), ("Latest", "21:42")]) + '</div></div>'
    '<div class="hpan"><h4>Recent loot<small>hover: details · shift-click: link</small></h4>'
    + llr("🌿", "Moonleaf herb", "q2", 4, "Today 21:42") + llr("🪨", "Copper ore", "", 6, "Today 21:40") + llr("🗡️", "Watchman's dagger", "q2", 1, "Today 21:31")
    + llr("🐟", "Lake perch", "q1", 3, "Today 21:10") + llr("💍", "Polished copper ring", "q3", 1, "Yesterday") + '</div></div>')
def lac(on, t, name, kind, when):
    return f'<div class="ac"><span class="box" style="width:13px;height:13px;font-size:9px">{"✓" if on else ""}</span><span class="atime" style="{"" if on else "color:#8a8270"}">{t}</span><span>{name}<br><span class="dim" style="font-size:11px">{kind}</span></span><span class="dim" style="text-align:right">{when}</span><span class="btn" style="padding:0 4px">X</span></div>'
alarms_main = ('<div class="hmain" style="display:flex;gap:8px;align-items:flex-start"><div style="width:270px">'
    '<div class="hpan" style="border-color:#c9a24a"><h4>Next<small>by your computer clock</small></h4><div class="big" style="font-size:28px">07:30</div><div class="dim">Guild raid · rings in 3h 12m</div></div>'
    '<div class="hpan"><h4>New alarm<small>up to 10</small></h4><div style="display:flex;gap:6px;align-items:center"><span class="kin" style="width:30px;font-style:normal;color:#fff">21</span>:<span class="kin" style="width:30px;font-style:normal;color:#fff">00</span><span class="btn">Local</span></div>'
    '<div style="display:flex;gap:6px;margin-top:6px"><span class="btn">Add</span><span class="btn">Test sound</span></div></div></div>'
    '<div class="hpan" style="flex:1"><h4>Alarms<small>3 of 10 · tick to turn on</small></h4>'
    + lac(True, "07:30", "Guild raid", "Local", "in 3h 12m") + lac(True, "12:00", "Dailies", "Server", "in 7h 42m") + lac(False, "23:15", "Bedtime", "Local", "off") + '</div></div>')
def lwh(t, text): return f'<div class="wh"><span class="dim">{t}</span><span>{text}</span></div>'
warn_main = ('<div class="hmain" style="display:block"><div class="hpan"><h4>Summary<small>this character · the 10 most recent</small></h4>' + gstat([("Saved", "7"), ("Today", "4"), ("Latest", "12m ago")]) + '</div>'
    '<div class="hpan"><h4>Recent warnings<small>newest first</small></h4><div class="day">TODAY</div>'
    + lwh("21:40", '<span class="y">Bags almost full: 4 free slots</span>') + lwh("21:12", "Durability at 24%: time to repair") + lwh("20:31", '<span class="g">Quests ready: 3 to turn in</span>')
    + '<div class="day">YESTERDAY</div>' + lwh("23:05", "Talent point to spend") + '</div></div>')
grip_hub = hub_small("Warnings", warn_main)
grip_hub = grip_hub[:-12] + '<span class="grip">◢</span>' + grip_hub[-12:]
page("farol-24-hub-loot-alarms-warnings", '<div style="display:flex;flex-direction:column;gap:10px;align-items:center;margin-top:64px">'
     f'<div style="display:flex;gap:20px">{hub_small("Loot", loot_main)}{hub_small("Alarms", alarms_main)}</div>{grip_hub}</div>',
     "Loot, alarms and warnings in cards · drag ◢ to resize", "Saques, alarmes e avisos em cartões · arraste ◢ para mudar o tamanho", HCSS + TCSS + KCSS + GCSS + LCSS)
# 25. Hub: settings in cards (3.32)
SCSS = """.seg{display:flex;margin-bottom:6px}.seg span{border:1px solid #7a5f2a;padding:2px 14px;font-size:12px;color:#d8cfb4;background:#14100a}.seg span.on{background:linear-gradient(#6a4a14,#3a2a0e);color:#ffd75a;font-weight:bold}
.ck2{display:flex;align-items:center;gap:6px;font-size:11.5px;margin:1px 0}.ck2 .box{width:12px;height:12px;font-size:9px}.gear{font-family:'Noto Color Emoji';font-size:11px;margin-left:auto}
.g3{display:grid;grid-template-columns:1fr 1fr 1fr;gap:6px}.g2{display:grid;grid-template-columns:1fr 1fr;gap:6px}.hpan.red{border-color:#a33;background:linear-gradient(#2a1010,#160909)}.hpan.red h4{color:#ff8a8a}
.nb{display:inline-block;border:1px solid #888;background:#000;color:#fff;font-size:11px;padding:0 4px;margin:0 4px}"""
def sck(on, text, gear=False, extra=""):
    return f'<div class="ck2"><span class="box">{"✓" if on else ""}</span><span>{text}{extra}</span>{"<span class=gear>⚙️</span>" if gear else ""}</div>'
def sseg(active): return '<div class="seg">' + "".join(f'<span class="{"on" if t == active else ""}">{t}</span>' for t in ["Bar", "Warnings", "Tools", "General"]) + '</div>'
def sgrp(title, sub, items, cls=""): return f'<div class="hpan {cls}" style="margin:0"><h4>{title}<small>{sub}</small></h4>' + "".join(items) + '</div>'
# 3.48: friendlier settings (tabs with icons, which bar, quick start, "N of M on", one hint, hub buttons)
S8CSS = """
.tabs2{display:flex;gap:4px;margin-bottom:8px}.tabs2 span{flex:1;text-align:center;border:1px solid #6e5b2e;border-radius:5px;padding:5px 0;font:bold 12.5px 'DejaVu Sans';color:#d8cfb4;background:linear-gradient(#2a2214,#1a150c)}
.tabs2 span.on{color:#ffd75a;border-color:#ffd75a;background:linear-gradient(#5a3e12,#2e220c);box-shadow:inset 0 -3px 0 #ffd75a}
.tabs2 span i{font-style:normal;font-family:'Noto Color Emoji';margin-right:5px}
.seg2{display:inline-flex;border:1px solid #6e5b2e;border-radius:5px;overflow:hidden}.seg2 span{padding:4px 12px;font-size:12px;color:#c9bf9f;border-right:1px solid #6e5b2e;background:#16120b}
.seg2 span:last-child{border-right:0}.seg2 span.on{background:linear-gradient(#6a4a14,#3a2a0e);color:#fff;font-weight:bold}.seg2 small{color:#8a8270;font-size:10.5px}
.pk{display:grid;grid-template-columns:repeat(4,1fr);gap:6px}.pk div{border:1px solid #6e5b2e;border-radius:5px;background:linear-gradient(#2a2214,#1a150c);padding:5px 7px}
.pk b{display:block;color:#ffd75a;font-size:12px}.pk span{font-size:10.5px;color:#a89a78;line-height:1.25;display:block}
.pill{margin-left:auto;font-size:10.5px;border:1px solid #6e5b2e;border-radius:9px;padding:0 7px;color:#d8cfb4}.pill.full{color:#ffd75a;border-color:#c9a24a}
.ck3{display:flex;align-items:center;gap:7px;font-size:12.5px;margin:3px 0;color:#e8e2d0}.ck3 .box{width:14px;height:14px;font-size:10px}.ck3.off span:nth-child(2){color:#9a9282}
.ck3 .gr{margin-left:auto;font-size:11px;color:#c9a24a;border:1px solid #6e5b2e;border-radius:3px;padding:0 4px}
.h4r{display:flex;align-items:center}.foot2{display:flex;align-items:center;gap:10px;border-top:1px solid #5a452066;margin-top:6px;padding-top:6px}
.bar2{width:120px;height:6px;border-radius:3px;background:#2a2214;overflow:hidden}.bar2 i{display:block;height:100%;background:#c9a24a}
"""
def ck8(on, t, gear=False):
    return f'<div class="ck3{"" if on else " off"}"><span class="box">{"✓" if on else ""}</span><span>{t}</span>{"<span class=gr>⚙ set up</span>" if gear else ""}</div>'
def card8(title, n, tot, items, short=False):
    pill = f'<span class="pill{" full" if n == tot else ""}">{n} of {tot}{"" if short else " on"}</span>'
    return f'<div class="hpan" style="margin:0"><h4 class="h4r">{title}{pill}</h4>' + "".join(items) + '</div>'
def tabs8(active):
    return '<div class="tabs2">' + "".join(f'<span class="{"on" if k == active else ""}"><i>{i}</i>{k}</span>' for i, k in [("🔭", "Bar items"), ("🔔", "Warnings"), ("⚙️", "General")]) + '</div>'
set_bar = ('<div class="hmain" style="display:block">' + tabs8("Bar items")
  + '<div class="g2" style="grid-template-columns:330px 1fr;margin-bottom:6px">'
  '<div class="hpan" style="margin:0"><h4>Which bar are you editing?<small>only selects</small></h4>'
  '<div class="seg2"><span class="on">Bar 1</span><span style="color:#7d7464">Bar 2</span><span style="color:#7d7464">Bar 3</span></div>'
  '<div style="display:flex;gap:18px;margin-top:6px">' + ck8(1, "Show this bar") + ck8(1, "Lock in place") + '</div></div>'
  '<div class="hpan" style="margin:0"><h4>Quick start<small>only turns on · can undo</small></h4><div class="pk">'
  '<div><b>Basic</b><span>FPS, gold, durability</span></div><div><b>Leveling</b><span>XP per hour, quests</span></div>'
  '<div><b>Gold and farm</b><span>gold per hour, junk, farm</span></div><div><b>Dungeons</b><span>run, resets, ammo</span></div></div></div></div>'
  '<div class="g3">'
  + card8("Performance", 3, 3, [ck8(1, "FPS"), ck8(1, "Latency"), ck8(1, "Memory")])
  + card8("Place", 4, 4, [ck8(1, "Coordinates"), ck8(1, "Zone"), ck8(1, "Speed"), ck8(1, "Hearthstone", True)])
  + card8("Gear and bags", 2, 5, [ck8(1, "Durability"), ck8(0, "Bags"), ck8(1, "Junk in bags"), ck8(0, "Ammo and reagents", True), ck8(0, "Kept items", True)])
  + card8("Gold", 1, 3, [ck8(1, "Gold"), ck8(0, "Session gold"), ck8(0, "Gold per hour")])
  + card8("Progress", 3, 8, [ck8(1, "Experience (XP)"), ck8(1, "XP per hour"), ck8(0, "Reputation"), ck8(0, "Professions"), ck8(0, "Gold and level goals", True), ck8(0, "Farm goals", True), ck8(1, "Quest log", True), ck8(0, "Completed quests", True)])
  + card8("Time and social", 0, 8, [ck8(0, "Clock", True), ck8(0, "Resets"), ck8(0, "Tasks", True), ck8(0, "Notes", True), ck8(0, "Session time"), ck8(0, "Dungeon run", True), ck8(0, "Friends online"), ck8(0, "Guild online")])
  + '</div><div class="foot2"><span style="font-size:12.5px"><b style="color:#ffd75a">13</b> of 31 items on the bar</span><span class="bar2"><i style="width:42%"></i></span>'
  '<span class="dim" style="font-size:11px">hover an item to see what it shows</span><span style="margin-left:auto" class="k6n">Appearance…</span><span class="k6n pri">&lt; Your bar</span></div></div>')
W9CSS = """
.nb{display:inline-block;border:1px solid #8a6a2e;border-radius:3px;background:#0c0a07;color:#fff;font-size:11.5px;padding:0 5px;margin:0 3px;min-width:22px;text-align:center}
.sub{display:flex;align-items:center;gap:4px;font-size:11.5px;color:#a89a78;margin:-1px 0 4px 22px}
.inl{margin-left:auto;display:flex;align-items:center;gap:5px;font-size:11px;color:#a89a78}.inl .box{width:12px;height:12px;font-size:9px}
.k6n.dd::after{content:" ▾"}
"""
def n(v): return f'<span class="nb">{v}</span>'
def row(on, t, extra=""):
    return f'<div class="ck3{"" if on else " off"}"><span class="box">{"✓" if on else ""}</span><span>{t}</span>{extra}</div>'
def inl(on, t="also in fights"): return f'<span class="inl"><span class="box">{"✓" if on else ""}</span>{t}</span>'
set_warn = ('<div class="hmain" style="display:block">' + tabs8("Warnings")
  + '<div class="hpan" style="margin:0 0 6px"><h4>Quick choice<small>you can still tick each one below</small></h4><div class="pk" style="grid-template-columns:1fr 1fr">'
  '<div><b>Recommended only</b><span>turns on the 5 usual warnings and turns off the others · sound and fights don\'t change</span></div>'
  '<div><b>Turn all off</b><span>no warning at all · the history stays</span></div></div></div>'
  '<div class="g2">'
  + card8("Gear and bags", 3, 4, [row(1, "Durability below" + n(20) + "%"), row(1, "Bags with" + n(3) + "free slots or fewer"),
      row(0, "Ammo running low"), '<div class="sub">warn below' + n(400) + '· critical' + n(200) + '</div>',
      row(1, "Reagents running low"), '<div class="sub">warn below' + n(10) + '· critical' + n(5) + '</div>'])
  + card8("Quests and travel", 2, 6, [row(0, "Quest log from" + n(19) + "quests"), row(0, "Quests ready (in town or at an inn)"), row(1, "Hearthstone ready"),
      row(1, "Daily tasks left (1 h before the reset)"), row(0, "XP and gold of ready quests"), row(0, "Ready quests that level you up")])
  + card8("Character", 3, 5, [row(1, "Unspent talent points"), row(1, "Old spell ranks on your bars"), row(1, "Profession at its training limit"),
      row(0, "Another character fully rested"), row(0, "Goal reached (gold, level or farm)")])
  + card8("Breaks", 0, 2, [row(0, "Break every" + n(120) + "min", inl(0)), row(0, "Water every" + n(45) + "min", inl(0)),
      '<div class="dim" style="font-size:11px;margin-top:6px">without “also in fights”, it waits until the fight or dungeon ends</div>'])
  + '</div><div class="hpan" style="margin:6px 0 0;display:flex;align-items:center;gap:10px">' + row(1, "Play a sound")
  + '<span style="font-size:12.5px;margin-left:10px">Snooze by default</span><span class="k6n dd">15 min</span>'
  '<span style="margin-left:auto" class="k6n">Test warning</span><span class="k6n">History…</span></div>'
  '<div class="foot2"><span style="font-size:12.5px"><b style="color:#ffd75a">8</b> of 17 warnings on</span><span class="bar2"><i style="width:47%"></i></span>'
  '<span class="dim" style="font-size:11px">hover a warning to see what it does</span><span style="margin-left:auto" class="k6n pri">&lt; Your warnings</span></div></div>')
# 3.51: aba Geral em cartões por assunto, perfil explicado, o que o Auto escolhe, linha de cada botão de perigo
G51CSS = """.gl{display:flex;align-items:center;gap:10px;margin:5px 0;font-size:12.5px}.gl .d{font-size:11px;color:#a89a78}
.gl .k6n,.gl .k6d{min-width:128px;text-align:center}.st51{font-size:11px;color:#a89a78;margin:5px 0 2px}"""
def ck51(on, t): return f'<div class="ck3{"" if on else " off"}"><span class="box">{"✓" if on else ""}</span><span>{t}</span></div>'
def card51(t, sub, body, cls=""): return f'<div class="hpan {cls}" style="margin:0 0 6px"><h4>{t}<small>{sub}</small></h4>{body}</div>'
def gl51(btn, d, kind="k6n"): return f'<div class="gl"><span class="{kind}">{btn}</span><span class="d">{d}</span></div>'
# 3.77: aba Geral por assunto (sem a aba Ferramentas), cada opção com a sua explicação
G77CSS = """
.g77{display:flex;gap:12px}.g77 .gs{width:170px;flex:none;display:flex;flex-direction:column;gap:6px}.g77 .gs .k6n{text-align:center;padding:4px 0}
.g77 .ls{flex:1;display:flex;flex-direction:column;gap:5px}.o77{background:rgba(255,255,255,.045);border-radius:4px;padding:5px 11px;text-align:left}
.o77.red{background:rgba(255,77,77,.14)}.o77 p{margin:3px 0 0;font-size:11px;color:#bdb6a4;line-height:1.3}.o77 .cs{display:flex;gap:7px;align-items:center;font-size:12.5px;color:#fff}
"""
SUBJ77 = ["Appearance", "Language and chat", "Bar and buttons", "Hub", "Profiles and data"]
def btn77(*names): return "".join(f'<span class="k6n {c}">{n}</span>' for n, c in names)
def o77(control, desc, cls=""): return f'<div class="o77 {cls}"><div class="cs">{control}</div><p>{desc}</p></div>'
def gen77(active, rows):
    return ('<div class="hmain" style="display:block">' + tabs8("General") + '<div class="hpan" style="margin:0"><h4>What do you want to change?</h4><div class="g77"><div class="gs">'
        + btn77(*[(n, "pri" if n == active else "") for n in SUBJ77]) + '</div><div class="ls">' + "".join(rows) + '</div></div></div></div>')
gen_lang = gen77("Language and chat", [
    o77(btn77(("Auto", "pri"), ("Português", ""), ("English", "")), "Auto = the game language (English)."),
    o77('Farol messages in: <span class="btn" style="padding:0 6px">Main chat ▾</span>', "Which chat tab Farol writes to. Farol never creates or changes tabs."),
    o77(ck51(1, "Session summary at login"), "Summary on login: gold, XP, reputation and loot of the last session, in the chat."),
    o77(btn77(("Summary now", "")), "Shows now, in the chat, this session's gold, XP, reputation and loot."),
    o77(ck51(0, "Where XP and gold come from"), "Splits XP and gold into quests, monsters, loot and vendor in the tooltips and the summary.")])
gen_bar = gen77("Bar and buttons", [
    o77(ck51(1, "Clicking an item opens its screen"), "Left-clicking a bar item opens its screen in Farol; nothing opens in combat."),
    o77(ck51(0, "Server time"), "The bar clock shows the server time instead of your computer's."),
    o77(ck51(0, "Gold of all characters on the bar"), "The gold on the bar adds up all your characters."),
    o77(ck51(1, "Show minimap button"), "Farol button on the edge of the minimap."),
    o77(ck51(0, "Lock the minimap button"), "Locks the minimap button so it stays in place.")])
gen_data = gen77("Profiles and data", [
    o77(btn77(("Account", "pri"), ("This character", "")), "The bars are the same on all your characters."),
    o77(btn77(("Copy from... ▾", "")), "Copies the bars of another profile into the one in use (can be undone)."),
    o77(btn77(("Copy settings...", "")), "Exports your settings as a text code or imports a code (with preview and Undo)."),
    o77(btn77(("Reset position", "")), "Puts the bar back in the middle of the screen."),
    o77(btn77(("Reset session", "")), "Starts this session's gold and XP per hour count again."),
    o77(btn77(("⚠ Forget characters", "k6d")), "Deletes what was saved of your other characters on this realm (asks for a 2nd click).", "red")])
page("farol-25-hub-settings", '<div style="display:flex;flex-direction:column;gap:10px;align-items:center;margin-top:64px">'
     f'<div style="display:flex;gap:20px">{hub_small("Settings", set_bar)}{hub_small("Settings", set_warn)}</div>'
     f'<div style="display:flex;gap:20px">{hub_small("Settings", gen_bar)}{hub_small("Settings", gen_data)}</div></div>',
     "Friendlier settings, inside the hub", "Configurações mais amigáveis, dentro da Central do Farol", HCSS + TCSS + KCSS + GCSS + SCSS + S8CSS + W9CSS + G51CSS + G77CSS)
# 26. Warning and alarm popups in the hub look (3.33)
POPCSS = """.pop{position:relative;width:440px;border:1px solid #6b5630;border-radius:10px;background:#14110c;box-shadow:0 10px 30px #000a;font:13px/1.35 'DejaVu Sans';color:#e8e2d0}
.ptop{display:flex;align-items:center;gap:8px;padding:6px 10px;border-bottom:1px solid #3b3022;background:#2a2113;border-radius:9px 9px 0 0}
.ptop img{width:20px;height:20px}.ptop b{color:#ffd75a;font:bold 14px 'DejaVu Serif',serif}
.wrow{display:grid;grid-template-columns:4px 30px 1fr;gap:10px;padding:8px 10px;border-bottom:1px solid #ffffff10;align-items:center}
.stripe{align-self:stretch;border-radius:2px}.ic{font-family:'Noto Color Emoji';font-size:22px;text-align:center}
.wt{font-weight:bold;color:#fff}.wd{color:#b8af96;font-size:12px}.bt{display:flex;gap:6px;margin-top:5px}
.b2{white-space:nowrap;background:#2b2214;border:1px solid #5c4a2b;color:#e8bf6b;font-weight:bold;font-size:11px;padding:3px 10px;border-radius:6px}.b2.pri{background:#e8c259;border-color:#ffe08c;color:#120d03}
.it{display:flex;align-items:center;gap:8px;background:#1d1812;border:1px solid #3b3022;border-radius:6px;padding:3px 9px;margin-top:5px;font-size:12px}.it b{margin-left:auto;color:#ffd75a}.it i{font:14px 'Noto Color Emoji'}
.pfoot{display:flex;align-items:center;gap:6px;padding:6px 10px}.gr{margin-left:auto;color:#ffd75a}.bigt{font-size:32px;font-weight:bold;color:#fff;line-height:1}
.tg{display:inline-block;border:1px solid #6e5b2e;border-radius:9px;padding:0 7px;font-size:10.5px;color:#e8dcb8}.glow{border-color:#c9a24a;box-shadow:0 0 18px #ffd75a66}"""
def ptop(t, extra=""): return f'<div class="ptop"><img src="data:image/png;base64,{logo}"><b>{t}</b>{extra}</div>'
def prow(color, icon, title, detail, buttons=True):
    b = '<div class="bt"><span class="b2">Silence</span><span class="b2">Remind in 30 min ▾</span></div>' if buttons else ""
    return f'<div class="wrow"><span class="stripe" style="background:{color}"></span><span class="ic">{icon}</span><div><div class="wt">{title}</div><div class="wd">{detail}</div>{b}</div></div>'
def pitem(icon, name, value): return f'<div class="it"><i>{icon}</i>{name}<b>{value}</b></div>'
pop_prof = pitem("🍳", "Cooking", "225/225") + pitem("🎣", "Fishing", "150/150") + '<div style="margin-top:5px">Find a trainer to keep leveling.</div>'
PFOOT = '<div class="pfoot"><span class="b2">%s</span><span class="b2 pri" style="margin-left:auto">%s</span><span class="b2">▾</span><span class="gr" style="margin-left:0">◢</span></div></div>'
pop_one = ('<div class="pop">' + ptop("Warning") + prow("#ffd75a", "🎓", "2 professions at the training limit", pop_prof, False) + PFOOT % ("Silence", "Remind in 15 min"))
pop_many = ('<div class="pop" style="width:520px">' + ptop("Warnings (3)")
    + prow("#ff6666", "🔨", "Low durability", "18% — time to repair!") + prow("#ffd75a", "📘", "2 lower-rank spells on your bars", pitem("🔥", "Fire spell", "Rank 3 of 4") + pitem("❄️", "Frost spell", "Rank 2 of 3") + '<div style="margin-top:5px">Swap them for the rank you already know.</div>')
    + prow("#ffd75a", "🎒", "Bags almost full", "2 free slots.") + PFOOT % ("Silence all", "Remind all in 15 min"))
pop_alarm = ('<div class="pop glow" style="width:400px">' + ptop("Alarm", ' <span class="tg">+1 ringing</span>')
    + '<div style="display:grid;grid-template-columns:4px 1fr;gap:12px;padding:12px"><span class="stripe" style="background:#ffd75a"></span><div>'
    + '<div style="display:flex;align-items:baseline;gap:12px"><span class="bigt">07:30</span><span><span class="wt">Guild raid</span><br><span class="wd">Local · ringing now</span></span></div>'
    + '<div class="bt" style="margin-top:10px"><span class="b2">Snooze (5 min)</span><span class="b2 pri">Stop</span></div></div></div></div>')
page("farol-26-hub-popups", '<div style="display:flex;gap:26px;align-items:flex-start;margin-top:70px">'
     f'<div style="display:flex;flex-direction:column;gap:22px">{pop_one}{pop_alarm}</div>{pop_many}</div>',
     "Warnings and alarms in the Farol look", "Avisos e alarmes no visual do Farol (na Central)", POPCSS)
# 27. Combat log (3.35)
CBCSS = """.fc{border:1px solid #5a4520;border-radius:5px;background:#16120b;padding:4px 8px;margin-bottom:5px;font-size:12px}
.fc.on{border-color:#ffd100;background:linear-gradient(#2c2210,#16120b)}.fc b{color:#fff}.fr{display:flex;justify-content:space-between;font-size:12px;margin:2px 0}
.cb{height:6px;border:1px solid #000;border-radius:3px;background:#222;overflow:hidden;margin:1px 0 4px}.cb span{display:block;height:100%}
.sic{font-family:'Noto Color Emoji';font-size:12px;margin-right:5px}.tg2{border:1px solid;border-radius:3px;font-size:10px;padding:0 4px;margin-left:4px}"""
def cfight(t, sub, res, nums, on=False):
    return f'<div class="fc{" on" if on else ""}"><b>{t}</b><div class="dim" style="font-size:11px">{sub}</div><div class="fr">{res}<span>{nums}</span></div></div>'
def cbar(p, c): return f'<div class="cb"><span style="width:{p}%;background:{c}"></span></div>'
def fr(a, b): return f'<div class="fr"><span>{a}</span><span>{b}</span></div>'
G, R, Y = "#5fd35f", "#ff6666", "#ffd75a"
cb_list = ('<div class="hpan" style="width:236px;flex:none"><h4>Recent fights<small>12 saved</small></h4>'
    + cfight("Swamp Warrior", "Today 15:26 · 6s", f'<span style="color:{G}">victory</span>', "784 / 112", True)
    + cfight("Duel: Mira", "Today 15:12 · 41s", f'<span style="color:{Y}">duel</span>', "2,310 / 3,020")
    + cfight("Valley Shaman (+2)", "Today 15:08 · 22s", f'<span style="color:{G}">victory</span>', "1,920 / 640")
    + cfight("Cave Stalker", "Today 15:03 · 12s", f'<span style="color:{R}">defeat</span>', "930 / 1,204")
    + '<div class="dim" style="font-size:11px">damage done / damage taken</div></div>')
cb_head = ('<div class="hpan"><h4>Swamp Warrior<small>Today 15:26 · victory</small></h4>'
    + gstat([("Duration", "6s"), ("Damage done", f'<span style="color:{G}">784</span>'), ("Damage taken", f'<span style="color:{R}">112</span>'), ("Healing", "0"), ("Deaths", "0")]) + '</div>')
cb_pos = (f'<div class="hpan" style="flex:1"><h4><span style="color:{G}">+</span> Positive<small>your abilities</small></h4>'
    + fr('<span class="sic">🗡️</span><span style="color:#ffff00">Quick Strike</span>', "375 · 48%") + cbar(48, G) + fr('<span class="sic">⚔️</span><span style="color:#ffff00">Melee attack</span>', "300 · 38%") + cbar(38, G)
    + fr('<span class="sic">🧪</span><span style="color:#4dff4d">Venom Blade</span>', "109 · 14%") + cbar(14, G) + fr("Critical hits", "3 of 11 hits") + fr("Dodges and blocks", "2") + '</div>')
cb_neg = (f'<div class="hpan" style="flex:1"><h4><span style="color:{R}">−</span> Negative<small>what hit you</small></h4>'
    + fr("Swamp Warrior", f'<span class="tg2" style="color:{Y}">avoidable</span>') + fr('<span class="sic">⚔️</span><span style="color:#ffff00">Melee attack</span>', "112") + cbar(100, R)
    + fr("Missed attacks", "2") + fr("Blocked by the target", "1") + '</div>')
cb_part = ('<div class="hpan"><h4>Participants<small>who fought</small></h4><div class="dim" style="font-size:11px">ALLIES</div>'
    + fr("you · Rogue", "784 done · 112 taken") + '<div class="dim" style="font-size:11px;margin-top:4px">OPPONENTS</div>'
    + fr("Swamp Warrior · creature", "112 done · 784 taken") + '</div>')
cb_main = ('<div class="hmain" style="display:flex;gap:8px;align-items:flex-start">' + cb_list + '<div style="flex:1">' + cb_head
    + '<div style="display:flex;gap:8px">' + cb_pos + cb_neg + '</div>' + cb_part + '</div></div>')
_navs = navs
navs = _navs[:9] + [("⚔️", "Combat", 0)] + _navs[9:]
cb_html = hub_small("Combat", cb_main, scale=.74)
navs = _navs
page("farol-27-combat-log", f'<div style="display:flex;justify-content:center;margin-top:54px">{cb_html}</div>',
     "Combat log: your fights, abilities and what hit you", "Registro de combate: suas lutas, habilidades e o que te acertou",
     HCSS + TCSS + GCSS + CBCSS)
# 28. Getting started (3.36): the features that start off, one click each
STCSS = """.fx{display:grid;grid-template-columns:22px 1fr auto;gap:8px;align-items:center;border:1px solid #5a452066;border-radius:5px;background:#16120b;padding:3px 8px;margin-bottom:3px}
.fx .ic2{font-family:'Noto Color Emoji';font-size:15px}.fx b{color:#ffd75a;font-size:12.5px}.fx .d{color:#a89a78;font-size:11px}.fx .d .on{color:#5fd35f}
.bt{display:inline-block;background:linear-gradient(#a3281a,#5e130b);border:1px solid #2a0a05;color:#ffd100;font:bold 11px 'DejaVu Sans';padding:2px 10px;border-radius:3px;min-width:52px;text-align:center}
.stin{border:1px solid #c9a24a;border-radius:6px;background:linear-gradient(#2a2112,#16120b);padding:7px 12px;margin-bottom:7px;font-size:12.5px}
.stin b{color:#ffd75a;font:bold 15px 'DejaVu Serif',serif}.prog{height:7px;border:1px solid #000;border-radius:3px;background:#222;overflow:hidden;margin:6px 0 1px}.prog span{display:block;height:100%;background:#5fd35f}
.hub{height:742px!important}
.fsb{display:flex;gap:14px;border:1px solid #7a6230;border-radius:7px;background:#16120b;padding:12px}.fsb .gs{width:172px;flex:none;display:flex;flex-direction:column;gap:7px}
.fsb .gs span{white-space:nowrap;text-align:center;font-size:12.5px;border:1px solid #6a5426;border-radius:5px;padding:5px 6px;color:#e8d9b0;background:#2a2012}.fsb .gs .on{background:#e8c25a;color:#1a1408;font-weight:bold}
.fsb .ls{flex:1}.fsb .r{display:flex;gap:11px;align-items:center;min-height:46px;border-bottom:1px solid #2c2416}.fsb .r i{font:normal 20px 'Noto Color Emoji'}.fsb .r em{flex:1;font-style:normal}
.fsb .r b{color:#e8e2d0;font-size:13.5px}.fsb .r b.y{color:#ffd75a}.fsb .r s{text-decoration:none;color:#a89a78;font-size:11.5px}.fsb .r small{display:block;color:#fff;font-size:12px;margin-top:2px}"""
def fx(icon, name, desc, on=False):
    st = '<span class="on">on</span>' if on else 'off'
    nm = f'<b>{name}</b>' if on else f'<b style="color:#e8e2d0">{name}</b>'
    return f'<div class="fx"><span class="ic2">{icon}</span><div>{nm}<div class="d">{st} · {desc}</div></div>{tog(on)}</div>'
FTS = {"Characters": (1, [("👥", "Who to play next", "on Home", "A Home card with the character that has the most waiting.", 0),
        ("⚒️", "Account professions", "in the hub", "Every character's professions in one table.", 0),
        ("📖", "Recipes", "in the hub", "Shows who can make each item and which materials are missing.", 1),
        ("✉️", "Mail", "in the hub", "Remembers each character's letters and when they expire.", 0),
        ("🎖️", "Reputations", "in the hub", "How much you gained with each faction and when the next level comes.", 0)]),
    "Progress": (3, 6), "Gold": (2, [("💰", "Gold per hour", "on the bar", "How much gold you make per hour this session.", 2),
        ("🧮", "Where XP and gold come from", "in the bar tooltip", "Splits what came from quests, monsters, loot and vendors.", 0),
        ("🪙", "Where the gold goes", "in the hub", "Estimates what you spend on repairs, purchases, flights and more.", 1)]),
    "Fights": (0, 3), "Day to day": (2, [("📋", "Daily and weekly tasks", "on the bar", "Your task list, which resets on its own.", 1),
        ("🗓️", "Weekly checklist", "in the hub", "Everyone's daily and weekly tasks in one grid.", 0),
        ("📦", "Kept item reminders", "warning on screen", "Reminds you of kept items at vendors and when you can use them.", 0),
        ("☕", "Break reminder", "warning on screen", "Reminds you to take a break every 120 minutes of play.", 0),
        ("💧", "Drink water reminder", "warning on screen", "Reminds you to drink water every 45 minutes of play.", 0),
        ("🗒️", "Summary when you log in", "in chat", "Tells you how your last session went.", 2),
        ]), "General": (0, 2)} # 3.88: Desempenho e cores para daltonismo
def ftbox(cur, side=False): # 3.79: página Funções, um assunto por vez (1 = ligada com "Open", 2 = ligada)
    gs = "".join(f'<span class="{"on" if n == cur else ""}">{n} · {on} of {len(l) if isinstance(l, list) else l}</span>' for n, (on, l) in FTS.items())
    rows = "".join(f'<div class="r"><i>{i}</i><em><b class="{"y" if st else ""}">{n}</b> <s>· {w}</s><small>{d}</small></em>' + ('<span class="k6n">Open</span>' if st == 1 else '') + tog(bool(st)) + '</div>'
        for i, n, w, d, st in FTS[cur][1])
    return f'<div class="fsb"><div class="gs">{gs}</div><div class="ls">{rows}</div></div>'
st_main = ('<div class="hmain" style="display:block"><div class="stin"><div><b>What do you want from Farol?</b></div>'
    '<div style="display:flex;gap:6px;margin-top:6px"><span class="k6n">Level up</span><span class="k6n">Make gold</span><span class="k6n">Many characters</span><span class="k6n">Dungeons, fights</span><span class="k6n">Just the basics</span></div><div class="prog"><span style="width:28%"></span></div></div>'
    + ftbox("Characters", True) + '<div style="display:flex;gap:8px;margin-top:8px"><span class="k6n">Go to Settings</span><span class="k6n">Commands</span><span class="k6n">What&#39;s new</span></div></div>')
navs = _navs[:1] + [("🧭", "Getting started", 0)] + _navs[1:2] + [("📈", "Timeline", 0)] + _navs[2:8] + [("🔍", "Where is the item", 0), ("🎖️", "Reputations", 0), ("✉️", "Mail", 0), ("📖", "Recipes", 0)] + _navs[8:9] + [("⚔️", "Combat", 0)] + _navs[9:]
st_html = hub_small("Getting started", st_main, scale=.68).replace("Getting started", "Features").replace("5 of 18 features on", "5 features on") # 3.69: nome novo
navs = _navs
page("farol-28-getting-started", f'<div style="display:flex;justify-content:center;margin-top:2px">{st_html}</div>',
     "Features: turn on what you want, one click each", "Funções: ligue o que quiser, um clique em cada",
     HCSS + TCSS + SCSS + STCSS + ".hub{height:772px!important}")
# 29. Forget a character (3.37): red X on the row, confirmation in the card, Undo
FGCSS = """.ct{display:grid;grid-template-columns:1.4fr .4fr 1fr 1fr 1.1fr 1.2fr 24px;gap:6px;align-items:center;padding:5px 8px;font-size:12.5px;border-bottom:1px solid #ffffff10}
.ct.h{color:#ffb347;font-weight:bold;font-size:10.5px;letter-spacing:1px}.ct.odd{background:#ffffff08}
.xdel{display:inline-block;width:18px;height:18px;line-height:18px;text-align:center;border:1px solid #6e2a20;border-radius:9px;background:#5e130b;color:#ffd0c0;font-weight:bold;font-size:11px}
.ask{border:1px solid #a33;border-radius:5px;background:linear-gradient(#2a1010,#160909);padding:6px 10px;font-size:12px;margin:2px 8px 4px;display:flex;gap:10px;align-items:center}
.ask b{color:#ff8a8a}.bt{display:inline-block;background:linear-gradient(#a3281a,#5e130b);border:1px solid #2a0a05;color:#ffd100;font:bold 11px 'DejaVu Sans';padding:2px 10px;border-radius:3px;white-space:nowrap;min-width:70px;text-align:center}
.sug{border:1px solid #c9a24a;border-radius:6px;background:linear-gradient(#2a2112,#16120b);padding:6px 12px;font-size:12.5px;margin-bottom:8px}
.hub{height:600px!important}"""
def fgrow(n, lv, g, rest, bind, seen, odd=False, me=False, old=False):
    x = '<span></span>' if me else '<span class="xdel">✕</span>'
    nm = f'<span class="y">{n} — you</span>' if me else n
    if old: seen = f'<span class="y">{seen}</span>'
    return f'<div class="ct{" odd" if odd else ""}"><span>{nm}</span><span>{lv}</span><span>{g}</span><span>{rest}</span><span>{bind}</span><span>{seen}</span>{x}</div>'
fg_ask = ('<div class="ask"><div style="flex:1"><b>Forget Tor? This leaves Farol:</b><br>gold 338g 15s · level 12 · rested XP · 1 saved instance · '
    'Hearthstone · bar profile · 342 completed quests<br><span class="dim" style="font-size:11px">You can undo it until you log out.</span></div>'
    '<span class="bt">Forget</span><span class="bt">Cancel</span></div>')
fg_main = ('<div class="hmain" style="display:block"><div class="sug"><b style="color:#ffd75a">2 characters have not been seen for more than 90 days.</b><br>'
    '<span class="dim" style="font-size:11.5px">If you deleted one in the game, click the red X on its row to forget it. Farol never deletes anything by itself.</span></div>'
    '<div class="hcard"><h3 style="display:flex;justify-content:space-between;text-transform:none;font-size:13px;color:#ffd75a"><span>Characters on this realm</span><span style="font-weight:normal;color:#a89a78;font-size:11px">Account gold: 1482g 10s</span></h3>'
    '<div class="ct h"><span>CHARACTER</span><span>LEVEL</span><span>GOLD</span><span>RESTED</span><span>HEARTHSTONE</span><span>SEEN</span><span></span></div>'
    + fgrow("Aldric", 26, "123g 45s", "15%", "Lighthouse Bay", "now", me=True)
    + fgrow("Mira", 34, "1020g 50s", '<span class="g">full (150%)</span>', "Valley Village", "Yesterday 21:31", odd=True)
    + fgrow("Tor", 12, "338g 15s", "62%", "Old Harbor", "4 months ago", old=True) + fg_ask
    + fgrow("Lena", 8, "4g 02s", "150%", "Old Harbor", "6 months ago", odd=True, old=True) + '</div>'
    '<div style="height:8px"></div>' + hcard("Saved instances", [("Tor — Ancient Crypt", "2 of 5 bosses · resets in 2d 4h")]) + '</div>')
navs = _navs[:1] + [("🧭", "Getting started", 0)] + _navs[1:9] + [("⚔️", "Combat", 0)] + _navs[9:]
fg_html = hub_small("Characters", fg_main, scale=.74)
navs = _navs
page("farol-29-forget-character", f'<div style="display:flex;justify-content:center;margin-top:40px">{fg_html}</div>',
     "Deleted a character? Forget it with a click, with Undo", "Excluiu um personagem? Esqueça com um clique, com Desfazer",
     HCSS + TCSS + FGCSS)
# 30. Timeline (3.38): account gold and levels day by day, up to 90 days
TLCSS = """.seg{display:flex;margin-bottom:6px}.seg span{border:1px solid #7a5f2a;padding:2px 14px;font-size:12px;color:#d8cfb4;background:#14100a}
.seg span.on{background:linear-gradient(#6a4a14,#3a2a0e);color:#ffd75a;font-weight:bold}.seg span:first-child{border-radius:4px 0 0 4px}.seg span:last-child{border-radius:0 4px 4px 0}
.tst{display:flex;justify-content:space-between}.tst .dim{font-size:11px}.tbig{font-size:18px;font-weight:bold;color:#fff}
.lvb{position:absolute;top:0;font-size:10px;color:#ffd75a;border:1px solid #6e5b2e;border-radius:8px;padding:0 4px;background:#1c170f}
.ttip{position:absolute;left:250px;top:12px;width:290px;border:1px solid #c9a24a;border-radius:5px;background:#0d0b08f0;padding:6px 9px;font-size:11.5px;z-index:5}
.hub{height:682px!important}"""
import random as _rnd
_rnd.seed(7)
_days = []
for i in range(90):
    if i in (2, 3, 11, 19, 20, 33, 34, 41, 47, 52, 58, 64, 65, 77, 83) or _rnd.random() < .08: _days.append(None); continue
    q, l, sv = _rnd.randint(0, 60), _rnd.randint(5, 90), _rnd.randint(-20, 40)
    if i == 66: q, l, sv = 5, 12, -160
    if i == 27: q, l = 96, 150
    _days.append((q, l, sv))
def tl_chart():
    W, mid = 712, 108; step = W / 90; bw = step - 2; out = ''
    for i, d in enumerate(_days):
        x = i * step + 1
        if d is None: continue
        q, l, sv = d; y = mid
        for v, c in ((q, Y), (l, "#6fb3ff"), (max(sv, 0), G)):
            h = v * .4; y -= h
            out += f'<div style="position:absolute;left:{x:.1f}px;top:{y:.1f}px;width:{bw:.1f}px;height:{h:.1f}px;background:{c}"></div>'
        if sv < 0: out += f'<div style="position:absolute;left:{x:.1f}px;top:{mid}px;width:{bw:.1f}px;height:{-sv * .18:.1f}px;background:{R}"></div>'
        if i == 27: out += f'<div style="position:absolute;left:{x - 1:.1f}px;top:{y - 2:.1f}px;width:{bw + 2:.1f}px;height:{mid - y + 2:.1f}px;outline:2px solid #fff"></div>'
    out += f'<div style="position:absolute;left:0;right:0;top:{mid}px;height:1px;background:#a89a78"></div>'
    out += ''.join(f'<span style="position:absolute;left:{i * step:.0f}px;top:{mid + 34}px;font-size:10px;color:#a89a78">{t}</span>' for i, t in ((0, "Sep 6"), (30, "Oct 6"), (60, "Nov 5"), (85, "today")))
    out += ''.join(f'<span class="lvb" style="left:{i * step - 6:.0f}px">{n}</span>' for i, n in ((6, 18), (15, 19), (24, 20), (31, 21), (43, 22), (55, 23), (63, 24), (72, 25), (86, 26)))
    out += ('<div class="ttip"><b style="color:#fff">Saturday, Oct 3</b>' + fr("Quests", "96g") + fr("Loot", "150g") + fr("Merchant", "+16g")
            + fr("Account gold at the end of the day", "566g") + '<div class="dim" style="font-size:10.5px;margin-top:3px">3 dungeons · 11 quests · 4h 05m</div></div>')
    return f'<div style="position:relative;width:{W}px;height:156px;margin:14px 0 2px">{out}</div>'
def tstat(a, b, c): return f'<div><div class="dim">{a}</div><div class="tbig">{b}</div><div class="dim" style="font-size:10.5px">{c}</div></div>'
tl_leg = (f'<div style="display:flex;gap:14px;font-size:11px"><span><b style="color:{Y}">■</b> quests</span><span><b style="color:#6fb3ff">■</b> loot</span>'
          f'<span><b style="color:{G}">■</b> merchant</span><span><b style="color:{R}">■</b> spent in the day</span><span class="dim">number = new level</span></div>')
tl_top = ('<div class="hpan"><h4>Timeline<small>account gold and levels, one point per day</small></h4>'
    '<div class="seg"><span>30 days</span><span>60 days</span><span class="on">90 days</span></div><div class="tst">'
    + tstat("Account gold", "1482g 10s", "all your characters") + tstat("In these 90 days", f'<span style="color:{G}">+2914g</span>', "+38g per day played")
    + tstat("Best day", "+262g", "Oct 3") + tstat("Most expensive day", f'<span style="color:{R}">-143g</span>', "Nov 11") + '</div>'
    + tl_chart() + tl_leg + '</div>')
tl_src = ('<div class="hpan" style="flex:1.4"><h4>Where it came from (90 days)<small>quests, loot and merchant</small></h4>'
    + fr("Quests", "1107g · 38%") + cbar(38, Y) + fr("Loot", "1340g · 46%") + cbar(46, "#6fb3ff")
    + fr("Merchant (sales - purchases)", "+350g · 12%") + cbar(12, G) + fr("Other", "+117g · 4%") + '</div>')
tl_lv = ('<div class="hpan" style="flex:1"><h4>Levels and XP<small></small></h4>' + fr("Levels gained", "17 to 26") + fr("XP gained", "512,840")
    + fr("Days played", "77 of 90") + fr("Dungeons", "21") + fr("Quests turned in", "284") + fr("Time played", "96h 20m") + '</div>')
tl_main = '<div class="hmain" style="display:block">' + tl_top + '<div style="display:flex;gap:8px">' + tl_src + tl_lv + '</div></div>'
navs = _navs[:1] + [("🧭", "Getting started", 0)] + _navs[1:2] + [("📈", "Timeline", 0)] + _navs[2:9] + [("⚔️", "Combat", 0)] + _navs[9:]
tl_html = hub_small("Timeline", tl_main, scale=.74)
navs = _navs
page("farol-30-timeline", f'<div style="display:flex;justify-content:center;margin-top:30px">{tl_html}</div>',
     "Timeline: account gold and levels day by day", "Linha do tempo: ouro da conta e níveis dia a dia",
     HCSS + TCSS + CBCSS + TLCSS)
# 31. Where is the item (3.39): bags, bank and equipped of all your characters
WHCSS = """.sbx{flex:1;border:1px solid #7a5f2a;border-radius:4px;background:#000;padding:3px 8px;font-size:13px;color:#fff}
.wf{border:1px solid #7a5f2a;border-radius:3px;padding:1px 9px;font-size:11.5px;color:#ffd100;background:linear-gradient(#a3281a,#5e130b)}.wf.on{box-shadow:inset 0 0 0 1px #ffd100;background:linear-gradient(#c0392b,#7a1a10)}
.wi{border:1px solid #5a452066;border-radius:4px;background:#15110a;margin-bottom:4px;padding:3px 8px}.wi.on{border-color:#ffd100;background:linear-gradient(#2c2210,#15110a)}
.wih{display:flex;align-items:center;gap:8px;font-size:12.5px}.wic{font-family:'Noto Color Emoji';font-size:15px;width:20px;height:20px;line-height:20px;text-align:center;border:1px solid #000;background:#222}
.wtot{margin-left:auto;font-weight:bold;color:#fff}.wr{display:grid;grid-template-columns:1fr 54px 54px 68px 110px;gap:4px;font-size:12px;padding:2px 0 2px 28px;border-top:1px solid #ffffff10}
.wr.h{color:#ffb347;font-size:10px;letter-spacing:1px;font-weight:bold;border:none}.wn{text-align:right}
.hub{height:682px!important}"""
def wrow(n, b, k, e, t, me=False):
    f = lambda v: f'<span class="wn">{v}</span>' if v else '<span class="wn dim">-</span>'
    nm = f'<span style="color:{Y}">{n}</span>' if me else n
    return f'<div class="wr"><span>{nm}</span>{f(b)}{f(k)}{f(e)}<span class="wn dim">{t}</span></div>'
def witem(icon, name, info, total, color="#fff", on=False, extra=""):
    return (f'<div class="wi{" on" if on else ""}"><div class="wih"><span class="wic">{icon}</span><span style="color:{color}">{name}</span>'
            f'<span class="dim" style="font-size:11px">{info}</span><span class="wtot">{total}</span></div>{extra}</div>')
wh_list = ('<div class="hpan" style="flex:1.75"><h4>Where is the item<small>bags, bank and equipped of all characters</small></h4>'
    '<div style="display:flex;gap:6px;margin-bottom:7px"><span class="sbx">wool<span style="color:#ffd100">|</span></span><span class="wf on">All</span><span class="wf">Bags</span><span class="wf">Bank</span><span class="wf">Equipped</span></div>'
    + witem("🧥", "Reinforced Wool Cloak", "Tor · equipped", "1", "#1eff00")
    + witem("🧶", "Bolt of Woolen Cloth", "Mira · bank", "8")
    + witem("🧵", "Wool Cloth", "3 characters", "87", on=True, extra='<div class="wr h"><span>CHARACTER</span><span class="wn">BAGS</span><span class="wn">BANK</span><span class="wn">EQUIPPED</span><span class="wn">SEEN</span></div>'
        + wrow("Aldric", 12, 40, 0, "now", True) + wrow("Mira", 0, 20, 0, "Yesterday 21:31") + wrow("Tor", 15, 0, 0, "4 days ago"))
    + '<div class="dim" style="font-size:11px;margin-top:4px">3 items with "wool" · click an item to see where it is</div></div>')
def wseen(n, b, k, me=False):
    nm = f'<span style="color:{Y}">{n} (you)</span>' if me else n
    return f'<div style="margin-bottom:6px;font-size:12px">{nm}<div class="dim" style="display:flex;justify-content:space-between;font-size:11px"><span>bags: {b}</span><span>bank: {k}</span></div></div>'
wh_side = ('<div style="flex:1;display:flex;flex-direction:column;gap:0">'
    '<div class="hpan"><h4>Noted<small>what Farol has seen</small></h4>' + wseen("Aldric", "now", "now", True) + wseen("Mira", "Yesterday 21:31", "Yesterday 21:30")
    + wseen("Tor", "4 days ago", f'<span style="color:{Y}">never opened</span>') + '<div class="dim" style="font-size:11px">The bank is only read while you have it open. Open it once on each character.</div></div>'
    '<div class="hpan"><h4>Options<small></small></h4><div style="border:1px solid #c9a24a;border-radius:4px;background:#0d0b08;padding:4px 8px;font-size:11.5px;margin-bottom:6px"><b style="color:#fff">Wool Cloth</b><div class="dim">Trade Goods</div>'
    f'<div style="color:{Y}">Farol: Aldric 52 · Mira 20 (bank) · Tor 15</div></div><div style="font-size:12px">☐ Show where it is in item tooltips</div></div></div>')
wh_main = '<div class="hmain" style="display:flex;gap:8px;align-items:flex-start">' + wh_list + wh_side + '</div>'
navs = _navs[:1] + [("🧭", "Getting started", 0)] + _navs[1:2] + [("📈", "Timeline", 0)] + _navs[2:8] + [("🔍", "Where is the item", 0)] + _navs[8:9] + [("⚔️", "Combat", 0)] + _navs[9:]
wh_html = hub_small("Where is the item", wh_main, scale=.74)
navs = _navs
page("farol-31-where-is-the-item", f'<div style="display:flex;justify-content:center;margin-top:30px">{wh_html}</div>',
     "Where is the item: bags and bank of all your characters", "Onde está o item: bolsas e banco de todos os seus personagens",
     HCSS + TCSS + WHCSS)
# 32. Hub search (3.40): a box at the top of the hub; results in cards that take you there
SRCSS = """.hsb{position:absolute;left:62px;top:14px;width:230px;border:1px solid #6b5a35;border-radius:3px;background:#050403;color:#fff;font-size:13px;padding:3px 8px;z-index:3}
.hsb b{color:#ffd100;font-weight:normal}.srh{display:flex;justify-content:space-between;align-items:baseline;margin:2px 4px 8px}.srh b{color:#ffd75a;font:bold 17px 'DejaVu Serif',serif}
.sr{display:grid;grid-template-columns:20px 1fr auto;gap:8px;align-items:center;font-size:12.5px;padding:3px 4px;border-bottom:1px solid #ffffff10}
.sr .ic2{font-family:'Noto Color Emoji';font-size:14px}.sr .s{color:#a89a78;font-size:11px}.sr .on{color:#5fd35f;font-size:11px}
.srm{color:#a89a78;font-size:11px;margin:4px 0 0 32px}.hub{height:682px!important}"""
def srow(icon, name, sub="", btn=None, on=False):
    right = f'<span class="bt">{btn}</span>' if btn else (f'<span class="on">on</span>' if on else f'<span class="s">{sub}</span>')
    return f'<div class="sr"><span class="ic2">{icon}</span><span>{name}</span>{right}</div>'
def scard(title, count, rows, more=""):
    return f'<div class="hpan" style="margin:0"><h4>{title}<small>{count}</small></h4>' + "".join(rows) + (f'<div class="srm">{more}</div>' if more else "") + '</div>'
sr_main = ('<div class="hmain" style="display:block"><div class="srh"><b>Search: "quest"</b><span class="dim">14 results</span></div><div class="g2">'
    + scard("Sections and options", "8", [srow("📜", "Quests", "hub section"), srow("📜", "Completed quests", btn="Turn on"), srow("📜", "Quests ready", on=True),
        srow("📒", "Quests (log)", "Settings: Bar"), srow("🔔", "Quest log from", "Settings: Warnings")], "and 3 more")
    + scard("Completed quests", "2", [srow("📖", "The Old Mill Quest", "quest 1204"), srow("📖", "A Quest for the Weaver", "quest 1311")])
    + scard("Notes and tasks", "2", [srow("📒", "Quest chain in the swamp", "Note"), srow("📋", "Daily quest at the camp", "Task")])
    + scard("Commands", "2", [srow("📝", "/farol quests", "quest log and ready quests"), srow("📝", "/farol completed", "completed quests of each character")])
    + '</div></div>')
navs = _navs[:1] + [("🧭", "Getting started", 0)] + _navs[1:2] + [("📈", "Timeline", 0)] + _navs[2:8] + [("🔍", "Where is the item", 0)] + _navs[8:9] + [("⚔️", "Combat", 0)] + _navs[9:]
sr_html = hub_small("", sr_main, scale=.74, search="quest")
navs = _navs
page("farol-32-hub-search", f'<div style="display:flex;justify-content:center;margin-top:30px">{sr_html}</div>',
     "Search: find anything in Farol and go straight there", "Busca: ache qualquer coisa no Farol e vá direto ao lugar",
     HCSS + TCSS + SCSS + STCSS.replace(".hub{height:742px!important}", "") + SRCSS)
# 33. Reputations (3.41): every faction, today's and this week's gains, days to the next standing
RPCSS = """.rf{border:1px solid #7a5f2a;border-radius:3px;padding:1px 12px;font-size:11.5px;color:#ffd100;background:linear-gradient(#a3281a,#5e130b)}.rf.on{box-shadow:inset 0 0 0 1px #ffd100;background:linear-gradient(#c0392b,#7a1a10)}
.rr{display:grid;grid-template-columns:1.6fr 92px 70px 82px 52px 70px;gap:6px;align-items:center;font-size:12.5px;padding:4px 6px;border-bottom:1px solid #ffffff10}
.rr.h{color:#ffb347;font-size:10px;letter-spacing:1px;font-weight:bold}.rr.on{background:linear-gradient(90deg,#2c2210,#15110a);box-shadow:inset 0 0 0 1px #ffd100}
.rr .n{text-align:right}.rr>span:first-child{white-space:nowrap;overflow:hidden}.rr .lv{font-size:11.5px}.rb{height:6px;background:#1f1f1f;border:1px solid #000}.rb span{display:block;height:100%}
.pp{display:flex;justify-content:space-between;font-size:12.5px;margin:3px 0}.pp span:first-child{color:#a89a78}
.ch{display:flex;align-items:flex-end;gap:5px;height:84px;margin:6px 4px 2px;border-bottom:1px solid #ffffff20}.ch span{flex:1;background:#5fd35f;min-height:1px}.ch span.z{background:#4a4a4a}
.hub{height:682px!important}"""
G2, W2, R2 = "#5fd35f", "#ffd75a", "#ff6666"
def rrow(name, lv, pct, color, prog, today, nxt, on=False):
    t = f'<span class="n" style="color:{G2}">+{today}</span>' if today else '<span class="n dim">-</span>'
    nm = f'<span style="color:{W2}">{name}</span>' if on else f'<span>{name}</span>'
    return (f'<div class="rr{" on" if on else ""}">{nm}<span class="lv">{lv}</span><span class="rb"><span style="width:{pct}%;background:{color}"></span></span>'
            f'<span class="n dim" style="font-size:11.5px">{prog}</span>{t}<span class="n" style="font-size:11.5px">{nxt}</span></div>')
rp_list = ('<div class="hpan" style="flex:1.75"><h4>Reputations<small>9 factions · today +1,370 · 7 days +8,640</small></h4>'
    '<div style="display:flex;gap:6px;margin-bottom:7px"><span class="rf on">All</span><span class="rf">Rising</span><span class="rf">This week</span></div>'
    '<div class="rr h"><span>FACTION</span><span>STANDING</span><span></span><span class="n">PROGRESS</span><span class="n">TODAY</span><span class="n">NEXT</span></div>'
    + rrow("Valley Guard", "Honored", 43, G2, "5200/12000", 700, "~14 days", True)
    + rrow("Harbor Traders", "Friendly", 61, G2, "3650/6000", 450, "~6 days")
    + rrow("Old Order", "Revered", 22, G2, "4620/21000", 220, "~41 days")
    + rrow("Hill Clan", "Neutral", 70, W2, "2100/3000", 0, "~3 days")
    + rrow("Explorers League", "Friendly", 12, G2, "720/6000", 0, "--")
    + rrow("Green Circle", "Honored", 90, G2, "10800/12000", 0, "~2 days")
    + rrow("Frontier Watch", "Exalted", 100, G2, "999/1000", 0, "")
    + rrow("Coast Bandits", "Hostile", 66, R2, "2000/3000", 0, "--")
    + rrow("The Forgotten", "Unfriendly", 40, R2, "1200/3000", 0, "--")
    + '<div class="dim" style="font-size:11px;margin-top:5px">click a faction to see the details</div>'
    + '<div class="dim" style="font-size:11px">1 group is collapsed in the game\'s reputation panel: expand it there to see its factions.</div></div>')
bars = [0, 300, 0, 420, 650, 0, 0, 180, 500, 0, 300, 760, 0, 700]
rp_side = ('<div style="flex:1;display:flex;flex-direction:column;gap:0">'
    '<div class="hpan"><h4>Details<small></small></h4><div style="font-size:13px;color:#fff">Valley Guard</div>'
    f'<div style="font-size:11.5px;margin-bottom:4px"><span style="color:{G2}">Honored</span> <span class="dim">5200/12000</span></div>'
    '<div class="pp"><span>Missing</span><span>6800</span></div><div class="pp"><span>Today</span><span>+700</span></div>'
    '<div class="pp"><span>7 days</span><span>+2510</span></div><div class="pp"><span>Daily average</span><span>+476</span></div>'
    '<div class="dim" style="font-size:11px">counts only the days your reputation went up</div>'
    f'<div style="color:{G2};font-size:13px;margin-top:4px">Revered in ~14 days</div></div>'
    '<div class="hpan"><h4>Last 14 days<small>Valley Guard</small></h4><div class="ch">'
    + "".join(f'<span{" class=z" if v == 0 else ""} style="height:{max(1, round(80 * v / 760))}px"></span>' for v in bars)
    + '</div><div class="dim" style="display:flex;justify-content:space-between;font-size:11px"><span>13 days ago</span><span>today</span></div></div>'
    '<div class="hpan"><h4>Options<small></small></h4><div style="font-size:12px;margin-bottom:4px">☑ Notice on new standing</div>'
    '<div style="font-size:12px;margin-bottom:6px">☐ Forecast in the Rep tooltip</div>' + '</div></div>')
rp_main = '<div class="hmain" style="display:flex;gap:8px;align-items:flex-start">' + rp_list + rp_side + '</div>'
navs = _navs[:1] + [("🧭", "Getting started", 0)] + _navs[1:2] + [("📈", "Timeline", 0)] + _navs[2:8] + [("🔍", "Where is the item", 0), ("🎖️", "Reputations", 0)] + _navs[8:9] + [("⚔️", "Combat", 0)] + _navs[9:]
rp_html = hub_small("Reputations", rp_main, scale=.74)
navs = _navs
page("farol-33-reputations", f'<div style="display:flex;justify-content:center;margin-top:30px">{rp_html}</div>',
     "Reputations: what went up and when you get there", "Reputações: o que subiu e quando você chega lá",
     HCSS + TCSS + RPCSS)
# 34. Mail (3.42): letters with items or gold of all your characters, the one expiring first on top
MLCSS = """.mr{display:grid;grid-template-columns:22px 150px 1fr 90px;gap:8px;align-items:center;font-size:12.5px;padding:4px 6px;border-bottom:1px solid #ffffff10}
.mr .ic2{font-family:'Noto Color Emoji';font-size:15px}.mr .n{text-align:right}.mr.on{background:linear-gradient(90deg,#2c2210,#15110a);box-shadow:inset 0 0 0 1px #ffd100}
.mi{display:grid;grid-template-columns:18px 1fr 70px;gap:8px;align-items:center;font-size:11.5px;padding:2px 6px 2px 34px;border-bottom:1px solid #ffffff08}
.mi .ic2{font-family:'Noto Color Emoji';font-size:12px}.mi .n{text-align:right}.gc{color:#ffd700}.sc{color:#c7c7cf}
.mc{margin-bottom:9px}.mc .l2{display:flex;justify-content:space-between;font-size:11px;color:#a89a78}
.hub{height:682px!important}"""
def mrow(icon, who, what, when, color="", on=False, me=False):
    nm = f'<span style="color:{W2}">{who}</span>' if (on or me) else f'<span>{who}</span>'
    wh = f'<span class="n" style="color:{color}">{when}</span>' if color else f'<span class="n">{when}</span>'
    return f'<div class="mr{" on" if on else ""}"><span class="ic2">{icon}</span>{nm}<span class="dim" style="font-size:11.5px">{what}</span>{wh}</div>'
def mitem(icon, name, count, q=""):
    return f'<div class="mi"><span class="ic2">{icon}</span><span class="{q}">{name}</span><span class="n">{count}</span></div>'
GOLD = lambda g, sv: f'{g}<span class="gc">g</span> {sv}<span class="sc">s</span>'
ml_list = ('<div class="hpan" style="flex:1.75"><h4>Mail<small>9 letters · ' + GOLD(48, 20) + '</small></h4>'
    '<div style="display:flex;gap:6px;margin-bottom:7px"><span class="rf on">All</span><span class="rf">Expiring</span><span class="rf">This character</span></div>'
    + mrow("🪙", "Mira", "1 item · " + GOLD(12, 50), "in 5 h", R2)
    + mrow("⛏️", "Tor", "2 items", "in 2 days", R2, on=True)
    + mitem("⛏️", "Copper ore", "x30") + mitem("🧵", "Linen cloth", "x5")
    + mrow("💍", "Aldric", "1 item", "in 4 days", W2, me=True)
    + mrow("🪙", "Lena", GOLD(35, 0), "in 6 days", W2)
    + mrow("🌿", "Mira", "3 items", "in 12 days")
    + mrow("🧪", "Aldric", "1 item", "in 19 days", me=True)
    + mrow("📜", "Bram", "1 item", "in 23 days")
    + mrow("🦴", "Tor", "4 items · " + GOLD(0, 70), "in 27 days")
    + mrow("🗡️", "Lena", "1 item", "in 29 days")
    + '<div class="dim" style="font-size:11px;margin-top:5px">click a letter to see what it holds</div></div>')
def mchar(name, n, when, me=False):
    nm = f'<span style="color:{W2}">{name} (you)</span>' if me else name
    return f'<div class="mc"><div style="font-size:13px;color:#fff">{nm}</div><div class="l2"><span>{n}</span><span>{when}</span></div></div>'
ml_side = ('<div style="flex:1;display:flex;flex-direction:column;gap:0">'
    '<div class="hpan"><h4>Characters<small>when last opened</small></h4>'
    + mchar("Aldric", "2 letters", "now", True) + mchar("Bram", "1 letter", "Yesterday 21:40") + mchar("Lena", "2 letters", "Today 18:05")
    + mchar("Mira", "2 letters", "02/12 20:12") + mchar("Tor", "2 letters", "29/11 19:30")
    + '<div class="dim" style="font-size:11px">The mail is only read when you open the mailbox. Open it once on each character.</div></div>'
    '<div class="hpan"><h4>Options<small></small></h4><div style="font-size:12px;margin-bottom:2px">☑ Notice of expiring letters</div>'
    '<div class="dim" style="font-size:11px;margin:0 0 8px 18px">at login, if something expires in less than 3 days</div>'
    '</div></div>')
ml_main = '<div class="hmain" style="display:flex;gap:8px;align-items:flex-start">' + ml_list + ml_side + '</div>'
navs = _navs[:1] + [("🧭", "Getting started", 0)] + _navs[1:2] + [("📈", "Timeline", 0)] + _navs[2:8] + [("🔍", "Where is the item", 0), ("🎖️", "Reputations", 0), ("✉️", "Mail", 0), ("📖", "Recipes", 0)] + _navs[8:9] + [("⚔️", "Combat", 0)] + _navs[9:]
ml_html = hub_small("Mail", ml_main, scale=.74)
navs = _navs
page("farol-34-mail", f'<div style="display:flex;justify-content:center;margin-top:30px">{ml_html}</div>',
     "Mail: what expires in each character's mailbox", "Correio: o que expira na caixa de cada personagem",
     HCSS + TCSS + RPCSS + MLCSS)
# 35. Recipes (3.43): learned recipes of all your characters, who can make each item
RCCSS = """.rr{display:grid;grid-template-columns:22px 1fr 150px;gap:8px;align-items:center;font-size:12.5px;padding:4px 6px;border-bottom:1px solid #ffffff10}
.rr .ic2{font-family:'Noto Color Emoji';font-size:15px}.rr .w{text-align:right;font-size:11.5px;color:#a89a78}.rr.on{background:linear-gradient(90deg,#2c2210,#15110a);box-shadow:inset 0 0 0 1px #ffd100}
.sbox{display:inline-block;width:150px;border:1px solid #6b5a3a;border-radius:3px;background:#0b0906;color:#fff;font-size:12px;padding:2px 6px}
.ttp{position:absolute;left:150px;top:150px;width:250px;background:#0b0a12f2;border:1px solid #8a8aa8;border-radius:5px;padding:8px 10px;font-size:12px;z-index:5;box-shadow:0 4px 14px #000a}
.ttp .t{color:#fff;font-size:13px}.ttp .y{color:#ffd700}.ttp .g{color:#bbb}
.mc{margin-bottom:9px}.mc .l2{font-size:11px;color:#a89a78}
.hub{height:682px!important}"""
def rrow(icon, name, who, me=False, on=False):
    nm = f'<span style="color:{W2}">{name}</span>' if me else f'<span>{name}</span>'
    return f'<div class="rr{" on" if on else ""}"><span class="ic2">{icon}</span>{nm}<span class="w">{who}</span></div>'
rc_list = ('<div class="hpan" style="flex:1.75;position:relative"><h4>Recipes<small>64 recipes</small></h4>'
    '<div style="display:flex;gap:6px;margin-bottom:7px;align-items:center"><span class="sbox">bandage</span><span class="rf on">All</span><span class="rf">This character</span></div>'
    + rrow("🩹", "Heavy linen bandage", "Aldric, Mira", True, True)
    + rrow("🩹", "Heavy wool bandage", "Mira")
    + rrow("🩹", "Linen bandage", "Aldric, Mira, Tor", True)
    + rrow("🩹", "Silk bandage", "Mira")
    + rrow("🩹", "Wool bandage", "Aldric, Mira", True)
    + '<div class="dim" style="font-size:11px;margin-top:5px">5 recipes with "bandage"</div>'
    + '<div class="ttp"><div class="t">Heavy linen bandage</div><div class="g">Use: heals 114 health over 6 sec.</div><div class="g" style="margin-top:4px">First aid</div>'
      '<div class="y">Can make it: Aldric, Mira</div></div>'
    + '</div>')
def rchar(name, profs, me=False):
    nm = f'<span style="color:{W2}">{name} (you)</span>' if me else name
    return f'<div class="mc"><div style="font-size:13px;color:#fff">{nm}</div><div class="l2">{profs}</div></div>'
rc_side = ('<div style="flex:1;display:flex;flex-direction:column;gap:0">'
    '<div class="hpan"><h4>Characters<small>professions and skill</small></h4>'
    + rchar("Aldric", "First aid 150 · Cooking 75", True) + rchar("Bram", "Mining 120 · Smithing 110") + rchar("Lena", "Herbalism 210 · Alchemy 205")
    + rchar("Mira", "First aid 225 · Tailoring 230") + rchar("Tor", "Skinning 90 · First aid 60")
    + '<div class="dim" style="font-size:11px">Recipes are only read when you open the profession window. Open each one once on each character.</div></div>'
    '<div class="hpan"><h4>Options<small></small></h4><div style="font-size:12px;margin-bottom:2px">☑ Crafters in item tooltips</div>'
    '<div class="dim" style="font-size:11px;margin:0 0 8px 18px">one more line when you hover an item</div>'
    '</div></div>')
rc_main = '<div class="hmain" style="display:flex;gap:8px;align-items:flex-start">' + rc_list + rc_side + '</div>'
navs = _navs[:1] + [("🧭", "Getting started", 0)] + _navs[1:2] + [("📈", "Timeline", 0)] + _navs[2:8] + [("🔍", "Where is the item", 0), ("🎖️", "Reputations", 0), ("✉️", "Mail", 0), ("📖", "Recipes", 0)] + _navs[8:9] + [("⚔️", "Combat", 0)] + _navs[9:]
rc_html = hub_small("Recipes", rc_main, scale=.74)
navs = _navs
page("farol-35-recipes", f'<div style="display:flex;justify-content:center;margin-top:30px">{rc_html}</div>',
     "Recipes: who can make each thing, on every character", "Receitas: quem sabe fazer cada coisa, em cada personagem",
     HCSS + TCSS + RPCSS + RCCSS)
# 36. Central com a barra lateral recolhida (3.44): só os ícones; com a alça, os dados ficam maiores no mesmo espaço
COLCSS = """.hub{height:682px!important}.hub.col .hnav{justify-content:center;padding:4px 0}.hub.col .hnav i{width:auto}
.hub.col .hwho{border:0;padding:0;display:flex;justify-content:center}.hub.col .harr{float:none}
.htip2{position:absolute;left:50px;background:#0b0a12f2;border:1px solid #8a8aa8;border-radius:5px;padding:4px 9px;font-size:12.5px;color:#fff;z-index:9;box-shadow:0 4px 14px #000a;white-space:nowrap}
.clb{font:700 17px 'Inter',sans-serif;color:#fff;text-align:center;margin-bottom:8px;text-shadow:0 2px 4px #000}.clb small{display:block;font-weight:500;font-size:13px;color:#c9d4e4}"""
navs = _navs[:1] + [("🧭", "Getting started", 0)] + _navs[1:2] + [("📈", "Timeline", 0)] + _navs[2:8] + [("🔍", "Where is the item", 0), ("🎖️", "Reputations", 0), ("✉️", "Mail", 0), ("📖", "Recipes", 0)] + _navs[8:9] + [("⚔️", "Combat", 0)] + _navs[9:]
def hub_col(main, active, scale, tip=None):
    W = 1060 - 146
    side = grouped_side(active, True)
    t = f'<div class="htip2" style="top:{tip[0]}px">{tip[1]}</div>' if tip else ""
    return (f'<div style="width:{int(W*scale)}px;height:{int(688*scale)}px;position:relative"><div class="hub col" style="width:{W}px;grid-template-columns:44px 1fr;transform:scale({scale});transform-origin:top left;margin:0;position:absolute;left:0;top:0">'
        f'<div class="hmed"><img src="data:image/png;base64,{logo}" style="width:28px;height:28px;display:block"></div>'
        + htop() + f'<div class="hside g">{side}</div>{with_head(main, active)}'
        '<div class="hfoot" style="gap:5px">' + FOOT_WHO + '<span class="dim" style="margin-left:auto;font-size:11px">read-only; nothing is sent</span></div>'
        f'{t}</div></div>')
col_html = ('<div style="display:flex;gap:36px;align-items:flex-end;margin-top:26px">'
    f'<div><div class="clb">Collapsed · Recolhida<small>icons only · só os ícones</small></div>{hub_col(rc_main, "Recipes", .55, (152, "Recipes"))}</div>'
    f'<div><div class="clb">Collapsed + size grip ◢ · Recolhida + alça ◢<small>same space, bigger data · mesmo espaço, dados maiores</small></div>{hub_col(rc_main, "Recipes", .55 * 1060 / 914)}</div></div>')
navs = _navs
page("farol-36-hub-collapsed-sidebar", col_html, "Collapse the menu: more room for what matters",
     "Recolha o menu: mais espaço para o que importa (só os ícones)", HCSS + TCSS + RPCSS + RCCSS + COLCSS)
# 39. Do que preciso para fabricar (3.58): materiais da receita escolhida, quanto tem em todos os personagens, plano e metas
CRCSS = """.mr{display:grid;grid-template-columns:22px 1fr 96px;gap:8px;align-items:center;font-size:12.5px;padding:4px 6px;border-bottom:1px solid #ffffff10}
.mr .ic2{font-family:'Noto Color Emoji';font-size:15px}.mr .c{text-align:right}.mr .ok{color:#40ff40}.mr .no{color:#ff6666}
.qb{display:inline-block;border:1px solid #6b5a3a;border-radius:3px;background:#1c160c;padding:1px 8px;font-size:13px}
.pb{display:inline-block;border:1px solid #ffd100;border-radius:4px;background:#ffd100;color:#1a1408;padding:3px 12px;font-size:12px;font-weight:600}
.nb{display:inline-block;border:1px solid #6b5a3a;border-radius:4px;padding:3px 12px;font-size:12px}"""
def mrow(icon, name, have, need):
    cls = "ok" if have >= need else "no"
    return f'<div class="mr"><span class="ic2">{icon}</span><span>{name}</span><span class="c"><span class="{cls}">{have}</span> / {need}</span></div>'
cr_list = rc_list.replace('<div class="ttp">', '<div class="ttp" style="display:none">')
cr_side = ('<div style="flex:1.15;display:flex;flex-direction:column;gap:0">'
    '<div class="hpan"><h4>Heavy linen bandage<small>can make 4</small></h4>'
    '<div style="display:flex;gap:6px;align-items:center;font-size:12.5px;margin-bottom:3px">I want to make <span class="qb">−</span><b style="color:#fff;width:22px;text-align:center">10</b><span class="qb">+</span></div>'
    '<div class="dim" style="font-size:11px;margin-bottom:8px">on Home, in Goals</div>'
    '<div class="mr" style="font-size:10.5px;color:#a89a78;border:0"><span></span><span>MATERIAL</span><span class="c">HAVE / NEED</span></div>'
    + mrow("🧵", "Linen cloth", 9, 20) + mrow("🧶", "Coarse thread", 14, 10) + mrow("🫙", "Small vial", 4, 10)
    + '<div style="font-size:12.5px;margin:10px 0 8px">2 materials missing for 10.</div>'
    '<div style="display:flex;gap:8px"><span class="pb">Make farm goals</span><span class="nb" style="margin-left:auto">Back</span></div>'
    '<div class="dim" style="font-size:11px;margin-top:12px">Counts bags, bank and mail of all characters, from Where is the item.</div></div>'
    '<div class="hpan"><h4>Home › Goals<small>what you want to make</small></h4>'
    '<div style="display:flex;font-size:12.5px"><span>Craft: Heavy linen bandage ×10</span><span style="margin-left:auto;color:#ffd100">2 missing</span></div>'
    '<div style="height:4px;background:#2a2418;border-radius:2px;margin-top:5px"><div style="width:68%;height:4px;background:#ffd100;border-radius:2px"></div></div>'
    '<div style="font-size:12px;margin-top:10px">Item tooltip: <span style="color:#ffd700">Used in: Heavy linen bandage (2), Linen bandage (1)</span></div>'
    '</div></div>')
cr_main = '<div class="hmain" style="display:flex;gap:8px;align-items:flex-start">' + cr_list + cr_side + '</div>'
navs = _navs[:1] + [("🧭", "Getting started", 0)] + _navs[1:2] + [("📈", "Timeline", 0)] + _navs[2:8] + [("🔍", "Where is the item", 0), ("🎖️", "Reputations", 0), ("✉️", "Mail", 0), ("📖", "Recipes", 0)] + _navs[8:9] + [("⚔️", "Combat", 0)] + _navs[9:]
cr_html = hub_small("Recipes", cr_main, scale=.74)
navs = _navs
page("farol-39-recipe-materials", f'<div style="display:flex;justify-content:center;margin-top:30px">{cr_html}</div>',
     "What do I need to craft: materials and what is missing",
     "Do que preciso para fabricar: materiais, quanto tem, o que falta", HCSS + TCSS + RPCSS + RCCSS + CRCSS)
# 40. Sua semana (3.61): cartão na Início (Central moderna) com os últimos 7 dias + /farol semana no chat
WKCSS = """.wk{display:grid;grid-template-columns:repeat(3,250px);gap:10px}
.wc{background:#17130d;border:1px solid #4a3d26;border-radius:10px;padding:10px 12px;font-size:12.5px;color:#ddd;min-height:132px}
.wc h5{margin:0 0 7px;font:600 14px 'Inter',sans-serif;color:#ffd100;display:flex;gap:6px;align-items:baseline}.wc h5 small{color:#a89a78;font-weight:500;font-size:11px}
.wc .wr{display:flex;justify-content:space-between;gap:8px;padding:2px 0;color:#e8dcc0}.wc .wr b{color:#fff;font-weight:500}
.wc.hl{border-color:#ffd100;box-shadow:0 0 0 2px #ffd10055,0 8px 26px #000a}
.wc .gd{color:#40ff40}.wc .gold{color:#ffd700}.wc .silver{color:#c7c7cf}
.chat{width:420px;background:#000a;border-radius:6px;padding:10px 12px;font:13px/1.55 'Inter',sans-serif;color:#fff}
.chat .f{color:#ffd100}.chat .dim{color:#bbb}"""
def wcard(title, sub, rows, hl=False):
    r = "".join(f'<div class="wr"><span>{a}</span><b>{b}</b></div>' for a, b in rows)
    return f'<div class="wc{" hl" if hl else ""}"><h5>{title}<small>{sub}</small></h5>{r}</div>'
G = lambda g, s: f'{g}<span class="gold">g</span> {s}<span class="silver">s</span>'
wk_cards = ('<div class="wk">'
    + wcard("Goals", "gold and level", [("Gold goal", "62%"), ("Level 32", "3h 10m"), ("Craft: bandage ×10", "2 missing")])
    + wcard("Now", "this session", [("Gold/h", "+" + G(12, 30)), ("XP/h", "18.4k"), ("Next alarm", "in 25m")])
    + wcard("Quests", "quest log", [("In the log", "14 / 25"), ("Ready", "3"), ("Daily reset", "5h 12m")])
    + wcard("Tasks and resets", "daily and weekly", [("Daily", "2 / 4"), ("Weekly", "1 / 2"), ("Weekly reset", "2d 4h")])
    + wcard("Gear and bags", "durability and space", [("Durability", "87%"), ("Free bag slots", "8 / 80"), ("Junk", G(1, 20))])
    + wcard("Your week", "last 7 days", [("Gold earned", '<span class="gd">+</span>' + G(62, 20)),
        ("Week before", '<span class="gd">' + G(30, 0) + ' more</span>'), ("XP", "51.7k · 2 levels"),
        ("Quests · dungeons", "12 · 3"), ("Time played", "3h 00m over 4 days"), ("Harbor Guild", "+1.2k rep")], True)
    + '</div>')
wk_chat = ('<div class="chat"><div><span class="f">Farol:</span> Your week (last 7 days):</div>'
    '<div class="dim">&nbsp;&nbsp;Gold earned: +62g 20s</div><div class="dim">&nbsp;&nbsp;Week before: 30g 0s more</div>'
    '<div class="dim">&nbsp;&nbsp;XP: 51.7k · 2 levels</div><div class="dim">&nbsp;&nbsp;Quests · dungeons: 12 · 3</div>'
    '<div class="dim">&nbsp;&nbsp;Time played: 3h 00m over 4 days</div><div class="dim">&nbsp;&nbsp;Best day: Saturday +25g 0s</div>'
    '<div style="margin-top:6px;color:#8fd">/farol week</div></div>')
wk_html = ('<div style="display:flex;gap:30px;align-items:center;justify-content:center;margin-top:26px">'
    + wk_cards + wk_chat + '</div>')
page("farol-40-your-week", wk_html, "Your week: the last 7 days on Home",
     "Sua semana: os últimos 7 dias na Início, comparados com a semana anterior", WKCSS)
# 41. Lista de compras (3.62): materiais dos planos + metas de farm numa lista, precisa/tem/falta, onde está
SHCSS = """.shw{display:flex;gap:12px}.shp{background:#17130d;border:1px solid #4a3d26;border-radius:10px;padding:10px 12px;color:#ddd}
.shp h5{margin:0 0 8px;font:600 14px 'Inter',sans-serif;color:#ffd100;display:flex;gap:6px;align-items:baseline}.shp h5 small{color:#a89a78;font-weight:500;font-size:11px}
.sr{display:grid;grid-template-columns:24px 1fr auto;gap:2px 8px;padding:6px 6px;border:1px solid #3a3020;border-radius:6px;margin-bottom:5px;background:#1d170e}
.sr .ic2{font-family:'Noto Color Emoji';font-size:16px;grid-row:span 2}.sr .n{color:#ffd100;font-size:13px}.sr .l{font-size:12.5px;text-align:right}
.sr .d{grid-column:2 / span 2;font-size:11px;color:#b5aa90}.sr.hl{border-color:#ffd100;box-shadow:0 0 0 2px #ffd10044}
.wn{color:#ffd100}.okc{color:#40ff40}.sm{display:flex;justify-content:space-between;font-size:13px;padding:3px 0}
.pb2{display:inline-block;border-radius:5px;background:#ffd100;color:#1a1408;padding:5px 14px;font-size:12.5px;font-weight:600;margin-top:10px}
.chat2{background:#000a;border-radius:6px;padding:10px 12px;font:12.5px/1.55 'Inter',sans-serif;color:#fff;margin-top:12px}
.chat2 .f{color:#ffd100}.chat2 .dim{color:#bbb}"""
def srow(icon, name, lack, detail, hl=False):
    l = f'<span class="wn">missing {lack}</span>' if lack else '<span class="okc">complete</span>'
    return f'<div class="sr{" hl" if hl else ""}"><span class="ic2">{icon}</span><span class="n">{name}</span><span class="l">{l}</span><span class="d">{detail}</span></div>'
sh_list = ('<div class="shp" style="width:560px"><h5>Shopping list<small>craft plans and farm goals together</small></h5>'
    + srow("🫙", "Small vial", 6, "have 4 of 10 · You 4 · Mira can craft it")
    + srow("🧵", "Linen cloth", 5, "have 15 of 20 · You 9 · Mira 6 (bank) · farm goal", True)
    + srow("🌿", "Sunleaf", 3, "have 11 of 14 · You 5 · Tomas 6 (mail)")
    + srow("🧶", "Coarse thread", 0, "have 14 of 10 · You 14")
    + srow("🪨", "Rough stone", 0, "have 40 of 30 · Tomas 40 (bank)")
    + '<div class="dim" style="font-size:11px;margin-top:6px">Click an item to see where it is.</div></div>')
sh_side = ('<div style="width:300px"><div class="shp"><h5>Summary<small>what this list asks</small></h5>'
    '<div class="sm"><span>Craft plans</span><b>2</b></div><div class="sm"><span>Farm goals</span><b>1</b></div>'
    '<div class="sm"><span>Items on the list</span><b>5</b></div><div class="sm"><span>Missing</span><b class="wn">3</b></div>'
    '<span class="pb2">Create farm goals</span>'
    '<div class="dim" style="font-size:11px;margin-top:8px">Counts bags, bank, equipped and mail of all your characters. Nothing is bought or moved.</div></div>'
    '<div class="chat2"><div><span class="f">Farol:</span> Shopping list (5 items, 3 missing):</div>'
    '<div class="dim">&nbsp;&nbsp;Small vial: missing 6 (have 4 of 10)</div><div class="dim">&nbsp;&nbsp;Linen cloth: missing 5 (have 15 of 20)</div>'
    '<div class="dim">&nbsp;&nbsp;Sunleaf: missing 3 (have 11 of 14)</div>'
    '<div style="margin-top:6px;color:#8fd">/farol shopping</div></div></div>')
sh_html = '<div class="shw" style="justify-content:center;margin-top:24px">' + sh_list + sh_side + '</div>'
page("farol-41-shopping-list", sh_html, "Shopping list: everything your plans and goals need",
     "Lista de compras: tudo o que os planos e metas pedem, quanto tem e o que falta", SHCSS)
# 42. Quem jogar agora (3.63): cartão na Início com o personagem que tem mais coisa esperando + /farol quem no chat
WHCSS = WKCSS + """.wc .who{color:#fff;font-weight:500}.wc .why{font-size:11.5px;color:#b5aa90;padding:0 0 5px}"""
def whcard(entries):
    r = "".join(f'<div class="wr"><span class="who">{n}</span><b>{lv}</b></div><div class="why">{why}</div>' for n, lv, why in entries)
    return f'<div class="wc hl"><h5>Who to play next<small>3 waiting</small></h5>{r}</div>'
wh_cards = ('<div class="wk">'
    + wcard("Goals", "gold and level", [("Gold goal", "62%"), ("Level 32", "3h 10m"), ("Craft: bandage ×10", "ready")])
    + wcard("Now", "this session", [("Gold/h", "+" + G(12, 30)), ("XP/h", "18.4k"), ("Next alarm", "in 25m")])
    + wcard("Quests", "quest log", [("In the log", "14 / 25"), ("Ready", "3"), ("Daily reset", "5h 12m")])
    + wcard("Tasks and resets", "daily and weekly", [("Daily", "2 / 4"), ("Weekly", "1 / 2"), ("Weekly reset", "2d 4h")])
    + wcard("Gear and bags", "durability and space", [("Durability", "87%"), ("Free bag slots", "8 / 80"), ("Junk", G(1, 20))])
    + whcard([("Mira", "level 25", "mail expires in 2 days +1"), ("Tomas", "level 30", "fully rested (150%) +1"),
              ("Brin", "level 12", "can craft Linen bandage")])
    + '</div>')
wh_chat = ('<div class="chat"><div><span class="f">Farol:</span> Who to play next (what waits on each character):</div>'
    '<div class="dim">&nbsp;&nbsp;Mira (level 25): mail expires in 2 days · can craft Healing tonic</div>'
    '<div class="dim">&nbsp;&nbsp;Tomas (level 30): fully rested (150%) · not played for 20 days</div>'
    '<div class="dim">&nbsp;&nbsp;Brin (level 12): can craft Linen bandage</div>'
    '<div style="margin-top:6px;color:#8fd">/farol who</div></div>')
wh_html = ('<div style="display:flex;gap:30px;align-items:center;justify-content:center;margin-top:26px">'
    + wh_cards + wh_chat + '</div>')
page("farol-42-who-to-play", wh_html, "Who to play next: the character with the most waiting",
     "Quem jogar agora: o personagem com mais coisa esperando, e o porquê", WHCSS)
# 43. Recordes pessoais (3.64): cartão na Início com os recordes mais recentes + "Novo recorde" + /farol records no chat
RCCSS = WHCSS + """.toast{width:300px;background:#17130d;border:1px solid #ffd100;border-radius:10px;padding:10px 12px;color:#ddd;
box-shadow:0 0 0 3px #ffd10033;font:13px 'Inter',sans-serif;margin-bottom:14px}.toast b{color:#ffd100;display:block;margin-bottom:3px}"""
def rccard(entries):
    r = "".join(f'<div class="wr"><span class="who">{n}</span><b>{v}</b></div><div class="why">{d}</div>' for n, v, d in entries)
    return f'<div class="wc hl"><h5>Records<small>9 records</small></h5>{r}</div>'
rc_cards = ('<div class="wk">'
    + wcard("Goals", "gold and level", [("Gold goal", "62%"), ("Level 32", "3h 10m"), ("Craft: bandage ×10", "ready")])
    + wcard("Now", "this session", [("Gold/h", "+" + G(12, 30)), ("XP/h", "18.4k"), ("Next alarm", "in 25m")])
    + wcard("Quests", "quest log", [("In the log", "14 / 25"), ("Ready", "3"), ("Daily reset", "5h 12m")])
    + wcard("Tasks and resets", "daily and weekly", [("Daily", "2 / 4"), ("Weekly", "1 / 2"), ("Weekly reset", "2d 4h")])
    + wcard("Gear and bags", "durability and space", [("Durability", "87%"), ("Free bag slots", "8 / 80"), ("Junk", G(1, 20))])
    + rccard([("Fastest dungeon", "18m 40s", "Today 21:42 · Old Crypt · Tomas"),
              ("Best XP day", "120.4k", "Dec 20 '26"),
              ("Fastest level", "41m 05s", "Yesterday 20:10 · level 31 · Mira")])
    + '</div>')
rc_side = ('<div style="width:340px"><div class="toast"><b>New record</b>Fastest dungeon — 18m 40s</div>'
    '<div class="chat" style="max-width:340px;box-sizing:border-box"><div><span class="f">Farol:</span> Personal records:</div>'
    '<div class="dim">&nbsp;&nbsp;Best gold day: ' + G(48, 20) + ' (Dec 18 \'26)</div>'
    '<div class="dim">&nbsp;&nbsp;Best XP session: 64.1k (Mira)</div>'
    '<div class="dim">&nbsp;&nbsp;Most loot in a dungeon: 31 items</div>'
    '<div class="dim">&nbsp;&nbsp;Highest damage per second: 412 per second</div>'
    '<div><span class="f">Farol:</span> Fastest run of each dungeon:</div>'
    '<div class="dim">&nbsp;&nbsp;Broken Tower: 33m 10s (Mira)</div><div class="dim">&nbsp;&nbsp;Old Crypt: 18m 40s (Tomas)</div>'
    '<div style="margin-top:6px;color:#8fd">/farol records</div></div></div>')
rc_html = ('<div style="display:flex;gap:22px;align-items:center;justify-content:center;margin-top:26px">'
    + rc_cards + rc_side + '</div>')
page("farol-43-personal-records", rc_html, "Personal records: your best day, dungeon, level and fight",
     "Recordes pessoais: seu melhor dia, masmorra, nível e luta, com aviso de novo recorde", RCCSS)
# 44. Checklist da semana (3.65): grade tarefas x personagens (feita / falta / não usa) + linha na Início + /farol checklist
CLCSS = WHCSS + """.clg{background:#14110b;border:1px solid #5a4a26;border-radius:12px;padding:14px 16px;color:#ddd;
font:13px 'Inter',sans-serif}.clg h5{margin:0 0 10px;color:#ffd100;font-size:16px;display:flex;justify-content:space-between}
.clg h5 small{color:#9a907a;font-size:11.5px;font-weight:400}.clg table{border-collapse:collapse}
.clg th{color:#ffd100;font-size:12px;font-weight:600;text-align:left;padding:3px 10px 6px 0;width:78px}
.clg td{padding:5px 10px 5px 0;font-size:12.5px}.clg td.t{width:190px;color:#fff}.clg td.c{color:#9a907a;font-size:11.5px;text-align:right;padding-right:16px}
.clg tr.h td{color:#ffd100;font-weight:600;padding-top:10px}.clg .ok{color:#5fd35f}.clg .no{color:#ffd23f}.clg .na{color:#6e675a}
.clg tr.r{border-top:1px solid #2a2416}"""
def clrow(name, done, used, cells):
    m = {"d": '<span class="ok">✓ done</span>', "t": '<span class="no">to do</span>', "-": '<span class="na">—</span>'}
    return (f'<tr class="r"><td class="t">{name}</td><td class="c">{done} of {used}</td>'
            + "".join(f'<td>{m[c]}</td>' for c in cells) + '</tr>')
cl_grid = ('<div class="clg"><h5>Weekly checklist<small>the tasks of all your characters</small></h5><table>'
    '<tr><th></th><th></th><th>you</th><th>Mira</th><th>Tomas</th><th>Brin</th></tr>'
    '<tr class="h"><td colspan="6">Daily · reset in 5h 12m</td></tr>'
    + clrow("Herb run", 2, 3, "dt-d") + clrow("Fishing daily", 1, 2, "-td-") + clrow("Cooking quest", 1, 1, "--d-")
    + '<tr class="h"><td colspan="6">Weekly · reset in 2d 4h</td></tr>'
    + clrow("Raid night", 2, 4, "dttd") + clrow("Guild delivery", 1, 2, "d-t-") + clrow("Crafting order", 0, 1, "---t")
    + '</table><div class="dim" style="font-size:11px;margin-top:10px;max-width:520px">Mark tasks in each character\'s Tasks section: nothing is marked from here.</div></div>')
cl_side = ('<div style="width:300px">'
    + '<div class="wk" style="grid-template-columns:1fr;margin-bottom:14px">'
    + wcard("Tasks and resets", "daily and weekly", [("Daily", "2 / 3"), ("Weekly", "1 / 2"), ("To do on others", '<span style="color:#ffd23f">5</span>')])
    + '</div><div class="chat" style="max-width:300px;box-sizing:border-box"><div><span class="f">Farol:</span> Weekly checklist (daily: reset in 5h 12m · weekly: reset in 2d 4h):</div>'
    '<div class="dim">&nbsp;&nbsp;Mira: daily 1/2 · weekly 0/1 — to do: Raid night</div>'
    '<div class="dim">&nbsp;&nbsp;Tomas: daily 1/1 · weekly 1/2</div>'
    '<div style="margin-top:6px;color:#8fd">/farol checklist</div></div></div>')
cl_html = ('<div style="display:flex;gap:26px;align-items:center;justify-content:center;margin-top:22px">'
    + cl_grid + cl_side + '</div>')
page("farol-44-weekly-checklist", cl_html, "Weekly checklist: every character's tasks in one grid",
     "Checklist da semana: as tarefas de todos os personagens numa grade", CLCSS)
# 45. Profissões da conta (3.66): tabela de todos os personagens (nível / limite, treinar, meta) + metas na Início + chat
TRCSS = CLCSS + """.clg td.p{width:170px;color:#fff}.clg td.n{width:150px;color:#e8e2d0}.clg td.lv{width:80px;color:#e8e2d0}.clg td.s{width:96px}.clg td.g{width:70px}"""
def trrow(char, prof, lvl, state, goal):
    st = {"t": '<span class="no">train</span>', "m": '<span class="ok">maxed</span>'}.get(state, f'<span class="na">{state}</span>')
    return (f'<tr class="r"><td class="n">{char}</td><td class="p">{prof}</td><td class="lv">{lvl}</td><td class="s">{st}</td>'
            f'<td class="g">{goal if goal else "<span class=na>—</span>"}</td></tr>')
tr_grid = ('<div class="clg"><h5>Account professions<small>the professions of all your characters</small></h5><table>'
    '<tr><th>CHARACTER</th><th>PROFESSION</th><th>LEVEL</th><th>STATUS</th><th>GOAL</th></tr>'
    + trrow("Oren (you)", "Mining", "148 / 150", "2 to go", "to 150") + trrow("", "Herbalism", "92 / 150", "58 to go", "")
    + trrow("Brin", "Blacksmithing", "187 / 225", "38 to go", "to 225")
    + trrow("Mira", "Tailoring", "150 / 150", "t", "") + trrow("", "First aid", "300 / 300", "m", "")
    + trrow("Tomas", "Cooking", "75 / 75", "t", "") + trrow("", "Fishing", "210 / 225", "15 to go", "")
    + '</table><div class="dim" style="font-size:11px;margin-top:10px;max-width:560px">Click a row: goal up to the next limit (click again to remove it). Read only: it never opens the profession window.</div></div>')
tr_side = ('<div style="width:300px">'
    + '<div class="wk" style="grid-template-columns:1fr;margin-bottom:14px">'
    + wcard("Goals", "gold, level and professions", [("Blacksmithing · Brin", "187/225"), ("Mining · Oren", "148/150"), ("Gold goal", "62%")])
    + '</div><div class="chat" style="max-width:300px;box-sizing:border-box"><div><span class="f">Farol:</span> Profession goals:</div>'
    '<div class="dim">&nbsp;&nbsp;1. Blacksmithing of Brin: 187/225 · 24 per hour · ~1h 35m</div>'
    '<div class="dim">&nbsp;&nbsp;Who to play next: Mira — train Tailoring</div>'
    '<div style="margin-top:6px;color:#8fd">/farol professions</div></div></div>')
tr_html = ('<div style="display:flex;gap:26px;align-items:center;justify-content:center;margin-top:22px">'
    + tr_grid + tr_side + '</div>')
page("farol-45-account-professions", tr_html, "Account professions: every character, who to train",
     "Profissões da conta: todos os personagens, quem treinar e metas de profissão", TRCSS)
# 46. Copiar configurações (3.67): Exportar (código + partes) e Importar (prévia, Aplicar, Desfazer)
CPCSS = CLCSS + """.cpw{width:520px}.cpw .tabs{display:flex;gap:8px;margin-bottom:10px}.cpw .tab{padding:5px 18px;border:1px solid #5a4a26;
border-radius:7px;color:#ddd;font-size:12.5px}.cpw .tab.on{background:#ffd100;color:#1a1408;border-color:#ffd100;font-weight:600}
.cpw .parts{display:flex;gap:16px;margin:4px 0 10px;font-size:12.5px;color:#e8e2d0}.cpw .parts i{color:#5fd35f;font-style:normal;margin-right:5px}
.cpw .cbx{display:block;width:auto;box-sizing:border-box;background:#0c0a06;border:1px solid #ffd100;border-radius:6px;padding:7px 9px;font:12px monospace;color:#cfc6b0;
white-space:nowrap;overflow:hidden}.cpw .lbl{font-size:12px;color:#ddd;margin-bottom:5px}.cpw .st{font-size:11.5px;margin:7px 0}
.cpw .pv div{font-size:12.5px;color:#e8e2d0;margin:4px 0}.cpw .btns{display:flex;gap:10px;margin-top:12px}.cpw .b{padding:5px 22px;
border-radius:7px;border:1px solid #5a4a26;font-size:12.5px;color:#ddd}.cpw .b.p{background:#ffd100;color:#1a1408;font-weight:600;border-color:#ffd100}"""
cp_export = ('<div class="clg cpw"><h5>Copy settings<small>to another computer or to a friend</small></h5>'
    '<div class="tabs"><span class="tab on">Export</span><span class="tab">Import</span></div>'
    '<div class="parts"><span><i>✓</i>Bars</span><span><i>✓</i>Warnings</span><span><i>✓</i>Alarms</span><span><i>✓</i>General options</span></div>'
    '<div class="lbl">Code: click the box and use Ctrl+A and Ctrl+C to copy.</div>'
    '<div class="cbx">FAROL1:{s6:alarms{n1;{s7:enabledts1:hn7;s5:labels5:Raids1:mn30;s6:serverf}}s4:bars{n1;{s6:bgAlphan0.7;...</div>'
    '<div class="st dim">2,184 letters · settings only: no character, gold or note goes along.</div></div>')
cp_import = ('<div class="clg cpw"><h5>Copy settings<small>preview first, then Apply</small></h5>'
    '<div class="tabs"><span class="tab">Export</span><span class="tab on">Import</span></div>'
    '<div class="lbl">Paste the code here (Ctrl+V):</div>'
    '<div class="cbx">FAROL1:{s6:alarms{n1;{s7:enabledts1:hn7;s5:labels5:Raids1:mn30;...!3fa20b71</div>'
    '<div class="st" style="color:#5fd35f">Valid code. Check what will change:</div><div class="pv">'
    '<div>Bars: bar 1 with 12 items · bar 2 with 4 items · bar 3 hidden (your position stays)</div>'
    '<div>Warnings: 9 of 16 on</div><div>Alarms: 2 (07:30, 21:15)</div>'
    '<div>General options: 17 (language: automatic; colorblind colors: no)</div></div>'
    '<div class="btns"><span class="b p">Apply</span><span class="b">Undo</span></div></div>')
cp_html = ('<div style="display:flex;gap:26px;align-items:center;justify-content:center;margin-top:22px">'
    + cp_export + cp_import + '</div>')
page("farol-46-copy-settings", cp_html, "Copy settings: export a code, import with a preview",
     "Copiar configurações: exporte num código e importe com prévia e Desfazer", CPCSS)
# 47. Para onde vai o ouro (3.68): tabela de gastos por categoria e período (estimativa) + tooltip do ouro + chat
SPCSS = CLCSS + """.clg td.c1{width:190px;color:#fff;text-align:left}.clg td.v{width:92px;text-align:right;color:#e8e2d0}
.clg th.v{text-align:right}.spbar{height:5px;background:#2a2416;border-radius:3px;margin-top:3px;width:160px}
.spbar i{display:block;height:5px;background:#ffd100;border-radius:3px}.clg tr.tot td{border-top:1px solid #5a4a26}
.why{text-align:right;font-size:12px;margin:-4px 0 4px}.why span{color:#ffd100;border-bottom:1px dotted #ffd100}
.tipq{background:#0c0a06;border:1px solid #5a4a26;border-radius:6px;padding:9px 11px;font-size:11.5px;color:#d8d0bc;margin-top:12px}
.tipq b{color:#ffd100;display:block;margin-bottom:4px}"""
def sprow(name, pct, vals, cls="r"):
    bar = f'<div class="spbar"><i style="width:{pct}%"></i></div>' if pct is not None else ""
    return (f'<tr class="{cls}"><td class="c1">{name}{bar}</td>' + "".join(f'<td class="v">{v}</td>' for v in vals) + '</tr>')
G = lambda g, s: f'{g}<span style="color:#ffd700">g</span> {s}<span style="color:#c7c7cf">s</span>'
DASH = '<span class="na">—</span>'
sp_grid = ('<div class="clg" style="width:640px"><h5>Where the gold goes<small>an estimate from the spending Farol saw</small></h5>'
    '<div class="why"><span>Why an estimate?</span></div><table>'
    '<tr><th>SPENDING</th><th class="v">SESSION</th><th class="v">TODAY</th><th class="v">7 DAYS</th><th class="v">30 DAYS</th></tr>'
    + sprow("Repairs", 34, [G(4, 20), G(6, 85), G(31, 40), G(118, 5)])
    + sprow("Vendor purchases", 18, [G(1, 5), G(2, 10), G(14, 70), G(62, 30)])
    + sprow("Training", 22, [DASH, DASH, G(25, 0), G(75, 0)])
    + sprow("Flights", 9, [G(0, 85), G(1, 70), G(8, 45), G(30, 60)])
    + sprow("Mail", 1, [DASH, G(0, 30), G(1, 20), G(3, 90)])
    + sprow("Auction house", 13, [DASH, DASH, G(12, 0), G(45, 0)])
    + sprow("Other", 3, [G(0, 40), G(0, 40), G(3, 10), G(9, 75)])
    + sprow("Total spent", None, [G(6, 50), G(11, 35), G(95, 85), G(344, 60)], "r tot")
    + sprow("Gained", None, [G(38, 10), G(52, 75), G(310, 0), G(1204, 15)])
    + sprow("Balance", None, ['<span class="ok">+</span>' + G(31, 60), '<span class="ok">+</span>' + G(41, 40),
        '<span class="ok">+</span>' + G(214, 15), '<span class="ok">+</span>' + G(859, 55)])
    + '</table><div class="dim" style="font-size:11px;margin-top:10px;max-width:600px">The values are an estimate: hover "Why an estimate?" or a row to learn more. Bars = each kind\'s share of the 30 days.</div></div>')
sp_side = ('<div style="width:300px">'
    + '<div class="tipq"><b>Why this is an estimate</b>The game does not say why gold was spent: Farol looks at which game window was open when your gold went down. '
    'A flight counts up to 2 s after the map closes; auction sales and returned bids arrive by mail as gains; the rest is Other.</div>'
    + '<div class="tipq"><b>Gold tooltip</b>Spent this session (estimate) &nbsp; ' + G(6, 50) + '<br>&nbsp;&nbsp;most on Repairs &nbsp; ' + G(4, 20)
    + '<br><span class="dim">Estimate: Farol guesses each spending from the window open at the time.</span></div>'
    + '<div class="chat" style="max-width:300px;box-sizing:border-box;margin-top:12px"><div><span class="f">Farol:</span> Where the gold goes (estimate):</div>'
    '<div class="dim">&nbsp;&nbsp;Repairs — session 4g 20s · today 6g 85s · 7 days 31g 40s · 30 days 118g 5s</div>'
    '<div style="margin-top:6px;color:#8fd">/farol spending</div></div></div>')
sp_html = ('<div style="display:flex;gap:22px;align-items:center;justify-content:center;margin-top:18px">'
    + sp_grid + sp_side + '</div>')
page("farol-47-where-the-gold-goes", sp_html, "Where the gold goes: spending by kind, an estimate",
     "Para onde vai o ouro: gastos por categoria, uma estimativa", SPCSS)
# 48. Central mais fácil (3.69): lateral completa x lateral enxuta com "+ Mais funções", marca "nova" e o "?"
EZCSS = SPCSS + """.ezs{width:220px;background:#0d0b08;border:1px solid #5a4a26;border-radius:8px;padding:8px 0 8px}
.ezs h6{margin:0 0 6px;padding:0 14px;font-size:12px;color:#ffd100;letter-spacing:.5px}
.ezs .g{font-size:10px;color:#b08a4a;padding:3px 16px 1px;border-bottom:1px solid #3a2f18;margin:0 12px 3px}
.ezs .r{font-size:11.5px;color:#fff;padding:1px 16px 1px 22px;display:flex;justify-content:space-between}
.ezs .r.off{color:#8c8572}.ezs .r .t{font-size:10px;color:#9a9a9a}.ezs .r .n{font-size:10px;color:#ffd100}
.ezs .r.cur{background:#3a2a10;border-left:3px solid #ffd100;padding-left:19px;color:#ffd100}
.ezs .more{font-size:12px;color:#d9bf80;padding:7px 16px 3px 22px;margin-top:6px;border-top:1px solid #3a2f18}
.ezh{width:330px}.ezh .hd{background:#1c160c;border:1px solid #c9a34a;border-radius:6px;padding:8px 12px;display:flex;gap:10px;align-items:center}
.ezh .hd b{color:#ffd100;font-size:14px}.ezh .q{display:inline-block;width:16px;height:16px;border-radius:8px;background:#4a3a1c;color:#ffd100;
font-size:11px;text-align:center;line-height:16px;margin-left:6px}.ezh .st{font-size:11px;color:#bdb6a4}
.ezlbl{font-size:12px;color:#bdb6a4;text-align:center;margin-bottom:6px}"""
def ezside(title, groups, more=None):
    h = f'<div class="ezs"><h6>{title}</h6>'
    for g, rows in groups:
        if g: h += f'<div class="g">{g}</div>'
        for r in rows:
            name, cls, tag = (r + ("", ""))[:3] if isinstance(r, tuple) else (r, "", "")
            t = f'<span class="{"n" if tag == "new" else "t"}">{tag}</span>' if tag else ""
            h += f'<div class="r {cls}"><span>{name}</span>{t}</div>'
    if more: h += f'<div class="more">{more}</div>'
    return h + '</div>'
OFF = lambda n: (n, "off", "off")
ez_full = ezside("Full side bar (before)", [
    (None, ["Home", "Getting started"]),
    ("CHARACTERS", ["Characters", "Professions", OFF("Account professions"), OFF("Recipes"), OFF("Shopping list"), OFF("Reputations"), OFF("Timeline"), OFF("Spending")]),
    ("PROGRESS", ["Goals", OFF("Completed quests"), "Dungeons", OFF("Combat")]),
    ("ITEMS", ["Where is the item", "Kept items", "Loot", OFF("Mail")]),
    ("DAY TO DAY", ["Tasks", OFF("Checklist"), "Notes", "Alarms", "Warnings"])])
ez_new = ezside("Compact side bar (now)", [
    (None, [("Home", "cur", ""), "Features"]),
    ("CHARACTERS", ["Characters", "Professions", ("Spending", "", "new")]),
    ("PROGRESS", ["Goals", "Dungeons"]),
    ("ITEMS", ["Where is the item", "Kept items", "Loot"]),
    ("DAY TO DAY", ["Tasks", "Notes", "Alarms", "Warnings"])], "+ More features (9)")
ez_help = ('<div class="ezh"><div class="hd"><span><b>Spending</b><span class="q">?</span><br><span class="st">this session: 6g 50s spent (estimate)</span></span></div>'
    '<div class="tipq"><b>Spending</b>Where your gold went, by kind of spending. It\'s an estimate: Farol looks at which game window was open when your gold went down.</div>'
    '<div class="tipq"><b>+ More features (9)</b><span class="dim">Timeline · Completed quests · Reputations · Mail · Recipes · Shopping list · Combat · Checklist · Account professions</span><br>'
    'Features that are off don\'t show in the side bar. Click to see them all and turn on the ones you want.</div>'
    '<div class="tipq"><b>Prefer it as before?</b>Settings › General › <span style="color:#fff">Full side bar</span></div></div>')
ez_html = ('<div style="display:flex;gap:26px;align-items:center;justify-content:center;margin-top:-10px">'
    + ez_full + ez_new + ez_help + '</div>')
page("farol-48-easier-hub", ez_html, "Easier hub: a short side bar, every feature one click away",
     "Central mais fácil: lateral curta, todas as funções a um clique", EZCSS)
# 49 (3.70): Início do seu jeito — cartões vazios finos e "Editar Início"
HMCSS = SPCSS + """.hm{width:372px;background:#0d0b08;border:1px solid #5a4a26;border-radius:8px;padding:10px}
.hm h6{margin:0 0 8px;font-size:12px;color:#ffd100;display:flex;justify-content:space-between;align-items:center}
.hm h6 .eb{font-size:10px;color:#1a1408;background:#e8c25a;border-radius:4px;padding:2px 8px}
.hm h6 .ebn{font-size:10px;color:#e8d9b0;background:#2a2114;border:1px solid #6a5426;border-radius:4px;padding:1px 8px}
.hm .gr{display:grid;grid-template-columns:1fr 1fr;gap:6px}
.hm .c{background:#1c160c;border:1px solid #7a6230;border-radius:6px;padding:6px 8px;min-height:74px;font-size:10.5px;color:#fff}
.hm .c b{display:block;color:#ffd100;font-size:11.5px;border-bottom:1px solid #3a2f18;padding-bottom:3px;margin-bottom:4px}
.hm .c .d{color:#8c8572}.hm .c .l{display:flex;justify-content:space-between}
.hm .thin{min-height:0;padding:4px 8px}.hm .thin b{border:0;margin:0;padding:0;display:inline}.hm .pair{display:flex;flex-direction:column;gap:6px}
.hm .c.hid{opacity:.5}.hm .tg{display:inline-block;width:26px;height:13px;border-radius:7px;background:#d9b04a;vertical-align:middle;position:relative;margin-right:5px}
.hm .tg:after{content:"";position:absolute;right:2px;top:2px;width:9px;height:9px;border-radius:5px;background:#fff6dc}
.hm .tg.off{background:#2a2114;border:1px solid #6a5426}.hm .tg.off:after{left:2px;right:auto;background:#7c7363}
.hm .ar{display:inline-block;font-size:10px;color:#e8d9b0;border:1px solid #6a5426;border-radius:3px;padding:0 5px;margin-right:3px}"""
def hmcard(title, lines, cls=""):
    body = "".join(f'<div class="l"><span>{a}</span><span>{b}</span></div>' for a, b in lines)
    return f'<div class="c {cls}"><b>{title}</b>{body}</div>'
def hmthin(title, text):
    return f'<div class="c thin"><b>{title}</b> <span class="d">· {text}</span></div>'
hm_before = ('<div class="hm"><h6>Home before <span class="ebn">Edit Home</span></h6><div class="gr">'
    + hmcard("Goals", [('<span class="d">No goals yet.</span>', ""), ('<span class="d">Click here to create one.</span>', "")])
    + hmcard("Now", [('<span class="d">Outside dungeons or raids</span>', ""), ('<span class="d">No alarm on</span>', "")])
    + hmcard("Quests", [("Quest log", "14/25"), ("Ready", "3"), ("Value of ready", "5350 XP")])
    + hmcard("Tasks and resets", [("Dailies", "2/4"), ("Weeklies", "1/2"), ("Daily reset", "6h 12m")])
    + hmcard("Gear and bags", [("Durability", "84%"), ("Bags", "31/48"), ("Junk", "1g 20s")])
    + hmcard("Warnings and reminders", [("Last warning", "Today 21:42"), ("Notes to do", "2"), ("Kept items", "4")])
    + '</div></div>')
hm_after = ('<div class="hm"><h6>Home now <span class="ebn">Edit Home</span></h6><div class="gr">'
    + hmcard("Quests", [("Quest log", "14/25"), ("Ready", "3"), ("Value of ready", "5350 XP")])
    + hmcard("Tasks and resets", [("Dailies", "2/4"), ("Weeklies", "1/2"), ("Daily reset", "6h 12m")])
    + hmcard("Gear and bags", [("Durability", "84%"), ("Bags", "31/48"), ("Junk", "1g 20s")])
    + hmcard("Warnings and reminders", [("Last warning", "Today 21:42"), ("Notes to do", "2"), ("Kept items", "4")])
    + '<div class="pair">' + hmthin("Goals", "Click to create a goal.") + hmthin("Now", "No dungeon or alarm right now.") + '</div>'
    + '</div></div>')
def hmedit(title, on=True, arrows=True):
    sw = f'<span class="tg{"" if on else " off"}"></span>{"On Home" if on else "Hidden"}'
    ar = '<div style="margin-top:6px"><span class="ar">&lt;</span><span class="ar">&gt;</span> <span class="d">change the order</span></div>' if arrows else ""
    return f'<div class="c{"" if on else " hid"}"><b>{title}</b>{sw}{ar}</div>'
hm_edit = ('<div class="hm"><h6>Edit Home <span class="eb">Done</span></h6>'
    '<div style="font-size:10.5px;color:#e8d9b0;margin:-2px 0 8px"><span class="ar">Back to default</span> '
    '<span class="tg off"></span>Full-size empty cards</div><div class="gr">'
    + hmedit("Quests") + hmedit("Tasks and resets") + hmedit("Gear and bags", False) + hmedit("Warnings and reminders")
    + hmedit("Goals") + hmedit("Now") + '</div>'
    '<div class="d" style="font-size:10px;margin-top:6px">Switch = show or hide the card; arrows = change the order. Nothing is deleted.</div></div>')
hm_html = ('<div style="display:flex;gap:18px;align-items:flex-start;justify-content:center;margin-top:-10px">'
    + hm_before + hm_after + hm_edit + '</div>')
page("farol-49-home-your-way", hm_html, "Home your way: empty cards get slim, you choose and order the cards",
     "Início do seu jeito: cartões vazios ficam finos, você escolhe e ordena os cartões", HMCSS)
# 50 (3.71): todos os cartões da Início na mesma grade; ligar os desligados pelo "Editar Início"
HACSS = HMCSS + ".hm.w{width:540px}.hm.w .gr{grid-template-columns:1fr 1fr 1fr}.hm.w .c{min-height:70px}.hm.w .thin{min-height:0}"
ha_edit = ('<div class="hm w"><h6>Edit Home <span class="eb">Done</span></h6>'
    '<div style="font-size:10.5px;color:#e8d9b0;margin:-2px 0 8px"><span class="ar">Back to default</span> '
    '<span class="tg off"></span>Full-size empty cards</div><div class="gr">'
    + hmedit("Your week") + hmedit("Quests") + hmedit("Tasks and resets") + hmedit("Gear and bags") + hmedit("Reminders")
    + hmedit("Goals") + hmedit("Now") + hmedit("Characters") + hmedit("Who to play next", False).replace("Hidden", "Off")
    + hmedit("Records", False).replace("Hidden", "Off") + '</div>'
    '<div class="d" style="font-size:10px;margin-top:6px">Off = the switch turns the feature on. Nothing turns on by itself.</div></div>')
ha_after = ('<div class="hm w"><h6>Your Home <span class="ebn">Edit Home</span></h6><div class="gr">'
    + hmcard("Your week", [("Gold earned", "+62g 10s"), ("XP", "51.7k"), ("Time played", "11h 20m"), ("Best day", "Sat +21g")])
    + hmcard("Quests", [("Quest log", "14/25"), ("Ready", "3"), ("Value of ready", "5350 XP")])
    + hmcard("Tasks and resets", [("Dailies", "2/4"), ("Weeklies", "1/2"), ("Daily reset", "6h 12m")])
    + hmcard("Gear and bags", [("Durability", "84%"), ("Bags", "31/48"), ("Junk", "1g 20s")])
    + hmcard("Reminders", [("Last warning", "21:42"), ("Notes to do", "2"), ("Kept items", "4")])
    + hmcard("Characters", [("Gold (all)", "318g 40s"), ("Characters", "5"), ("Cooking", "225/300")])
    + hmcard("Who to play next", [("Mira", "level 25"), ('<span class="d">mail expires in 2 days</span>', "")])
    + '<div class="pair">' + hmthin("Goals", "Click to create one.") + hmthin("Now", "No dungeon.") + '</div>'
    + '<div class="pair">' + hmthin("Records", "No records yet.") + '</div></div></div>')
ha_html = ('<div style="display:flex;gap:24px;align-items:flex-start;justify-content:center;margin-top:-10px">'
    + ha_edit + ha_after + '</div>')
page("farol-50-home-all-cards", ha_html, "One Home grid: move any card, turn the optional ones on right there",
     "Uma grade só: mova qualquer cartão e ligue os opcionais ali mesmo", HACSS)
# 51 (3.72): ajuda curta, "Você quis dizer...?" e página Comandos
HPCSS = HMCSS + """.hc{width:560px;background:rgba(0,0,0,.72);border:1px solid #333;border-radius:6px;padding:12px 14px;font-size:12.5px;line-height:1.55;color:#fff}
.hc .me{color:#9fd0ff}.hc b{color:#ffd100}.hc .sp{height:8px}.hp{width:540px}
.hp .tabs{display:flex;gap:5px;margin-bottom:8px}.hp .tabs span{flex:1;text-align:center;font-size:11px;color:#e8d9b0;background:#2a2114;border:1px solid #6a5426;border-radius:4px;padding:4px 0}
.hp .tabs .on{background:#e8c25a;color:#1a1408}.hp .cm{padding:7px 4px;border-bottom:1px solid #2c2416}.hp .cm b{display:block;color:#ffd100;font-size:13px}.hp .cm span{font-size:11.5px;color:#bdb6a4}"""
hp_chat = ('<div class="hc"><div class="me">/farol help</div><b>Farol:</b> main commands:<br>&nbsp; /farol hub - every window in one panel<br>'
    '&nbsp; /farol menu - open the options menu<br>&nbsp; /farol - show/hide the bar<br>&nbsp; /farol lock - lock/unlock the bar<br>'
    '&nbsp; /farol search text - search everything in Farol<br>&nbsp; More: /farol help bar · characters · progress · items · day · general · all'
    '<div class="sp"></div><div class="me">/farol maill</div><b>Farol:</b> I don\'t know the command "maill".<br><b>Farol:</b> Did you mean /farol mail?</div>')
hp_tabs = "".join(f'<span class="{"on" if t == "Items" else ""}">{t}</span>' for t in ("Bar", "Characters", "Progress", "Items", "Day to day", "General"))
hp_rows = "".join(f'<div class="cm"><b>{c}</b><span>{d}</span></div>' for c, d in (
    ("/farol where [item]", "where is the item: bags, bank and equipped of all your characters"),
    ("/farol keep", "items kept for later (reason, when they become useful, reminders)"),
    ("/farol loot [clear]", "open the recent loot window (or clear the history)"),
    ("/farol mail", "mailbox: letters with items or gold and when they expire")))
hp_html = ('<div style="display:flex;gap:24px;align-items:flex-start;justify-content:center;margin-top:-10px">' + hp_chat
    + f'<div class="hm hp" style="width:540px"><h6>Commands <span class="ebn">&lt; Features</span></h6><div class="tabs">{hp_tabs}</div>{hp_rows}</div></div>')
page("farol-51-short-help", hp_html, "Short help: the essentials first, the right command when you mistype",
     "Ajuda curta: o essencial primeiro, e o comando certo quando você erra", HPCSS)
# 52 (3.73): O que você quer do Farol? (objetivos e prévia)
GOCSS = HMCSS + """.go{width:760px}.go .bs{display:flex;gap:6px;margin-bottom:10px}.go .bs span{flex:1;text-align:center;font-size:12px;color:#e8d9b0;background:#2a2114;border:1px solid #6a5426;border-radius:5px;padding:5px 0}
.go .bs .on,.go .ap{background:#e8c25a;color:#1a1408;font-weight:bold}.go .pv{background:#1c160c;border:1px solid #7a6230;border-radius:7px;padding:10px 14px}
.go .rw{display:flex;align-items:center;gap:12px;padding:6px 0;border-bottom:1px solid #2c2416}.go .rw i{font:normal 21px 'Noto Color Emoji'}.go .rw div{flex:1}
.go .rw b{display:block;color:#ffd100;font-size:13px}.go .rw div span,.go .ab{font-size:12px;color:#bdb6a4}.go .ok{color:#5fd35f;font-size:12px}
.go .hd{display:flex;justify-content:space-between;color:#ffd100;font-weight:bold;font-size:15px}.go .ft{display:flex;gap:8px;align-items:center;margin-top:10px;font-size:11.5px;color:#bdb6a4}
.go .ft b{border:1px solid #6a5426;border-radius:5px;padding:4px 14px;font-size:12px;font-weight:normal;color:#e8d9b0;background:#2a2114}.go .ft .ap{color:#1a1408;background:#e8c25a;font-weight:bold}"""
go_rows = "".join(f'<div class="rw"><i>{i}</i><div><b>{n}</b><span>{d}</span></div>{t}</div>' for i, n, d, t in (
    ("💰", "Gold per hour", "On the bar: how much gold you make per hour this session.", '<span class="ok">already on</span>'),
    ("🧮", "Where XP and gold come from", "Splits what came from quests, monsters, loot and vendors.", tog(True)),
    ("🪙", "Spending", "Estimates what you spend on repairs, purchases, flights and more.", tog(True)),
    ("📈", "Timeline", "One summary per day: gold, levels and dungeons, for up to 90 days.", tog(True)),
    ("📅", "Your week", "A Home card with your last 7 days. Uses the Timeline.", tog(False))))
go_html = ('<div style="display:flex;justify-content:center;margin-top:-34px"><div class="hm go"><h6 style="font-size:15px">What do you want from Farol?</h6><div class="bs">'
    + "".join(f'<span class="{"on" if n == "Make gold" else ""}">{n}</span>' for n in ("Level up", "Make gold", "Many characters", "Dungeons, fights", "Just the basics"))
    + f'</div><div class="pv"><div class="hd"><span>Make gold</span><span class="ab">1 of 5 on</span></div><div class="ab">See how much comes in, from where, and where it goes.</div>{go_rows}'
    '<div class="ft"><b class="ap">Turn on 3 features</b><b>Back</b>It only turns things on: nothing you use is turned off. You can undo.</div></div></div></div>')
page("farol-52-what-do-you-want", go_html, "What do you want from Farol? See the set, then turn it on",
     "O que você quer do Farol? Veja o conjunto e ligue", HCSS + TCSS + SCSS + STCSS + GOCSS)
# 53 (3.74): Sua barra (lista na ordem da barra e Adicionar item)
MBCSS = GOCSS + """.mb{width:575px}.mb .ex{background:#0c0a07;border:1px solid #3a2f18;border-radius:4px;padding:6px 10px;font-size:12px;color:#fff;margin-bottom:6px}.mb .ex span{color:#a89a78}
.mb .r{display:flex;align-items:center;gap:8px;padding:5px 4px;border-bottom:1px solid #2c2416;font-size:12.5px;color:#fff}.mb .r i{font:normal 17px 'Noto Color Emoji';width:22px}.mb .r b{width:118px;font-weight:normal}.mb .r .d{flex:1;font-size:11px;color:#bdb6a4}
.mb .r .a{color:#ffd100;font-size:12px;width:14px;text-align:center}.mb .r .rm{color:#ff6666;font-size:14px;width:14px;text-align:center}.mb .bt{font-size:11.5px;font-weight:normal;border:1px solid #6a5426;border-radius:5px;padding:3px 10px;color:#e8d9b0;background:#2a2114}
.mb .bt.p{background:#e8c25a;color:#1a1408;font-weight:bold}.mb h6{display:flex;gap:6px;align-items:center;font-size:14px}.mb h6 span:first-child{flex:1}
.mb .ad{display:flex;gap:12px}.mb .gs{width:165px;flex:none;display:flex;flex-direction:column;gap:6px}.mb .gs .bt{text-align:center}.mb .lst{flex:1}.mb .r em{flex:1;font-style:normal}.mb .r em small{display:block;font-size:10.5px;color:#bdb6a4}"""
def mbrow(i, n, d, gear=False):
    return f'<div class="r"><i>{i}</i><b>{n}</b><span class="d">{d}</span><span class="a">{"⚙" if gear else ""}</span><span class="a">▲</span><span class="a">▼</span><span class="rm">✕</span></div>'
mb_list = ('<div class="hm mb"><h6><span>On your bar (7)</span><span class="bt p">+ Add item</span><span class="bt">See all items</span></h6>'
    '<div class="ex"><span>Right now:</span> 🖥️ 60 fps &nbsp; 📶 42 ms &nbsp; 🧭 45.2, 61.8 &nbsp; 🛡️ 84% &nbsp; 💰 318g 40s</div>'
    + mbrow("🖥️", "FPS", "Frames per second") + mbrow("📶", "Latency", "Latency: the higher of home and world")
    + mbrow("🧭", "Coordinates", "Your map position") + mbrow("🗺️", "Zone", "Current zone name")
    + mbrow("🪨", "Hearthstone", "Where it is bound, how long until you can use it", True)
    + mbrow("🛡️", "Durability", "Your most damaged item") + mbrow("💰", "Gold", "Your gold") + '</div>')
mb_add = ('<div class="hm mb"><h6><span>Add item</span><span class="bt p">&lt; Your bar</span><span class="bt">See all items</span></h6><div class="ad"><div class="gs">'
    + "".join(f'<span class="bt{" p" if n == "Progress" else ""}">{n} ({c})</span>' for n, c in (("Performance", 1), ("Place", 1), ("Gear and bags", 4), ("Gold", 2), ("Progress", 8), ("Time and social", 8)))
    + '</div><div class="lst">' + "".join(f'<div class="r"><i>{i}</i><em>{n}<small>{d}</small></em><span class="bt">Add</span></div>' for i, n, d in (
    ("⭐", "Experience (XP)", "XP percentage and rested bonus"), ("⏩", "XP per hour", "XP per hour and time to the next level"),
    ("🎖️", "Reputation", "Watched faction: standing, progress and rep/hour"), ("⚒️", "Professions", "Professions with level / training limit"),
    ("🎯", "Goals (gold/level)", "How much is left for your goals"), ("🌾", "Farm (item goals)", "How many you have and need"),
    ("📜", "Quests (quest log)", "How many in your log, how many ready"))) + '</div></div></div>')
page("farol-53-your-bar", '<div style="display:flex;gap:22px;align-items:flex-start;justify-content:center;margin-top:-20px">' + mb_list + mb_add + '</div>',
     "Your bar: see it, reorder it, add what you want", "Sua barra: veja, mude a ordem e adicione o que quiser", HCSS + TCSS + SCSS + STCSS + MBCSS)
# 54 (3.75): Seus avisos (lista dos ligados, exemplo e Adicionar aviso)
MWCSS = MBCSS + """.mw .r b{width:auto}.mw .nb{display:inline-block;border:1px solid #8a6a2e;border-radius:3px;background:#0c0a07;padding:0 7px;margin:0 6px}.mw .r .g{flex:1}
.mwp{margin:14px auto 0;width:430px;background:#17120a;border:1px solid #7a6230;border-radius:8px;padding:10px 14px;color:#fff;font-size:12.5px;box-shadow:0 6px 18px #000a}.mwp h5{margin:0 0 8px;color:#ffd100;font-size:13px}
.mwp .t{display:flex;gap:10px;align-items:center;border-left:4px solid #ff6666;padding-left:10px}.mwp .t i{font:normal 22px 'Noto Color Emoji'}.mwp .t b{display:block;color:#ffd100}.mwp .q{display:flex;gap:8px;justify-content:center;margin-top:10px}"""
def mwn(v): return f'<span class="nb">{v}</span>'
def mwrow(i, t, d=""):
    return f'<div class="r"><i>{i}</i><b>{t}</b><span class="d" style="text-align:right;padding-right:8px">{d}</span><span class="bt">See example</span><span class="rm">✕</span></div>'
mw_list = ('<div class="hm mb mw"><h6><span>Warnings on (6)</span><span class="bt p">+ Add warning</span><span class="bt">See all warnings</span></h6>'
    + mwrow("🔨", "Durability below" + mwn(20) + "%") + mwrow("👜", "Bags with only" + mwn(2) + "free slots")
    + mwrow("🎯", "Unspent talent points", "When you have points to spend")
    + mwrow("📘", "Lower-rank spells on your bars", "When you know a better rank")
    + mwrow("⚙️", "Profession at its training limit", "When it is time to find a trainer")
    + mwrow("⏳", "Break every" + mwn(120) + "min")
    + '<div class="mwp"><h5>Warning</h5><div class="t"><i>🔨</i><div><b>Low durability</b>19% — time to repair! (example)</div></div>'
    '<div class="q"><span class="bt">Silence</span><span class="bt">Remind in 30 min</span></div></div></div>')
mw_add = ('<div class="hm mb"><h6><span>Add warning</span><span class="bt p">&lt; Your warnings</span><span class="bt">See all warnings</span></h6><div class="ad"><div class="gs">'
    + "".join(f'<span class="bt{" p" if n == "Quests and travel" else ""}">{n} ({c})</span>' for n, c in (("Gear and bags", 2), ("Quests and travel", 6), ("Character", 2), ("Breaks", 1)))
    + '</div><div class="lst">' + "".join(f'<div class="r"><i>{i}</i><em>{n}<small>{d}</small></em>' + ('<span class="bt">See example</span>' if x else '') + '<span class="bt">Turn on</span></div>' for i, n, d, x in (
    ("📜", "Quest log from", "When the log reaches the number you choose", 1), ("❗", "Quests ready (in town or at an inn)", "On arrival, at most every 5 min", 1),
    ("🪨", "Hearthstone ready", "When the cooldown ends, out of fights", 1), ("📋", "Daily tasks left", "1 hour before the daily reset", 1),
    ("🪙", "XP and gold of the ready ones", "On the bar and the Quests tooltip", 0), ("⭐", "Ready quests that level you up", "When turning them in levels you up", 1))) + '</div></div></div>')
page("farol-54-your-warnings", '<div style="display:flex;gap:22px;align-items:flex-start;justify-content:center;margin-top:-20px">' + mw_list + mw_add + '</div>',
     "Your warnings: only what you use, with examples", "Seus avisos: só os que você usa, com exemplos", HCSS + TCSS + SCSS + STCSS + MWCSS)
# 55 (3.76): a barra leva ao lugar (clique num item da barra)
BCCSS = MWCSS + """.bc{display:flex;flex-direction:column;align-items:center;gap:16px;margin-top:-6px}.bc .bar{display:flex;gap:20px;background:rgba(0,0,0,.75);border:1px solid #666;border-radius:6px;padding:9px 18px;color:#fff;font-size:15px}
.bc .bar .on{outline:2px solid #e8c25a;outline-offset:5px;border-radius:3px}.bc .two{display:flex;gap:26px;align-items:flex-start}
.bc .tp{width:290px;background:rgba(8,8,24,.94);border:1px solid #888;border-radius:5px;padding:10px 13px;color:#fff;font-size:13px;line-height:1.6}.bc .tp b{color:#33ccff}.bc .tp .g{color:#a5a5a5;font-size:12px}.bc .tp .c{color:#ffd100;font-weight:bold}
.bc .tp div{display:flex;justify-content:space-between}.bc .ar{align-self:center;color:#ffd100;font-size:34px}.bc .to{display:grid;grid-template-columns:1fr 1fr;column-gap:22px}"""
bc_to = "".join(f'<div class="r"><i>{i}</i><em>{a}</em><span class="d" style="text-align:right">{b}</span></div>' for i, a, b in (
    ("💰", "Gold", "Characters"), ("📜", "Quests", "Quests"), ("⚒️", "Professions", "Professions"), ("🎖️", "Reputation", "Reputations"),
    ("🎯", "Goals, farm", "Goals"), ("📋", "Tasks", "Tasks"), ("🕐", "Clock", "Alarms"), ("👜", "Bags, junk", "Where is the item"),
    ("🛡️", "Durability", "its warning"), ("🪨", "Hearthstone", "its warning")))
bc_html = ('<div class="bc"><div class="bar"><span>🖥️ 60 fps</span><span>🛡️ 84%</span><span class="on">💰 318g 40s</span><span>🎯 72%</span><span>📋 2/5</span><span>🕐 21:42</span></div>'
    '<div class="two"><div class="tp"><b>💰 Gold</b><div><span>Gold</span><span>318g 40s</span></div><div><span>This session</span><span>+24g 10s</span></div><div><span>All characters</span><span>1204g 85s</span></div>'
    '<span class="g">Click: open Characters · Shift: more</span></div><div class="ar">➜</div>'
    f'<div class="hm mb" style="width:600px"><h6><span>One click on the bar opens...</span></h6><div class="to">{bc_to}</div></div></div></div>')
page("farol-55-bar-click", bc_html, "Click an item on the bar to open its screen",
     "Clique num item da barra para abrir a tela dele", HCSS + TCSS + SCSS + STCSS + BCCSS)
# 56 (3.77): Configurações mais simples (aba Geral por assunto)
G56CSS = ".s56{display:flex;gap:24px;justify-content:center;align-items:flex-start;margin-top:68px;zoom:.94}.s56 .hmain{width:560px;flex:none;padding:12px;border:1px solid #7a6230;border-radius:8px;background:#14100a;box-shadow:0 10px 30px #000a}.s56 .o77 .cs{font-size:14px}.s56 .o77 p{font-size:12px}"
page("farol-56-simpler-settings", f'<div class="s56">{gen_lang}{gen_data}</div>',
     "Simpler settings: every option explained", "Configurações mais simples: cada opção com a sua explicação", HCSS + TCSS + KCSS + GCSS + SCSS + S8CSS + G51CSS + G77CSS + G56CSS)
# 57 (3.78): telas irmãs juntas (um botão na lateral, abas no alto da tela)
FMCSS = MBCSS + """.fm{display:flex;flex-direction:column;gap:14px;width:640px}.fm .hm{padding:12px 14px;width:610px;max-width:none}.fm h6{font-size:15px;margin:0 0 8px}.fm h6 small{display:block;font-weight:normal;font-size:11px;color:#bdb6a4;margin-top:2px}
.tb{display:flex;gap:7px;margin-bottom:9px}.tb span{white-space:nowrap;font-size:12.5px;border:1px solid #6a5426;border-radius:5px;padding:4px 12px;color:#e8d9b0;background:#2a2012}.tb .on{background:#e8c25a;color:#1a1408;font-weight:bold}.tb .no{color:#8a8068}
.fm .r{display:flex;gap:10px;font-size:12.5px;color:#fff;padding:4px 2px;border-bottom:1px solid #2c2416}.fm .r b{width:170px;font-weight:normal}.fm .r span{flex:1;text-align:right;color:#bdb6a4}"""
def fmbox(title, state, tabs, rows):
    tb = "".join(f'<span class="{c}">{n}</span>' for n, c in tabs)
    return (f'<div class="hm"><h6>{title}<small>{state}</small></h6><div class="tb">{tb}</div>'
        + "".join(f'<div class="r"><b>{a}</b><span>{b}</span></div>' for a, b in rows) + '</div>')
fm_side = ezside("Side bar: 19, was 24", [
    (None, ["Home", "Features"]),
    ("CHARACTERS", ["Characters", ("Professions", "cur", ""), "Reputations", "Gold and progress"]),
    ("PROGRESS", ["Goals", "Completed quests", "Dungeons", "Combat"]),
    ("ITEMS", ["Where is the item", "Kept items", "Loot", "Mail"]),
    ("DAY TO DAY", ["Tasks", "Notes", "Alarms", "Warnings", "Settings"])])
fm_html = ('<div style="display:flex;gap:30px;align-items:center;justify-content:center;margin-top:-6px">' + fm_side + '<div class="fm">'
    + fmbox("Account professions", "4 characters · 2 to train", [("This character", ""), ("All characters", "on"), ("Recipes", ""), ("Shopping list", "no")],
        [("Main character", "Mining 150/150 · train"), ("Second character", "Herbalism 212/225"), ("Third character", "Tailoring 75/75 · train")])
    + fmbox("Tasks", "daily 1 of 3 · weekly 0 of 1", [("This character", "on"), ("All characters", "")],
        [("Fishing daily", "done"), ("Cooking daily", "to do")])
    + fmbox("Spending", "this session: 6g 50s spent (estimate)", [("Timeline", ""), ("Spending", "on")],
        [("Repairs", "4g 20s"), ("Flights", "2g 30s")])
    + '</div></div>')
page("farol-57-sister-screens", fm_html, "Sister screens together: one entry, tabs at the top",
     "Telas irmãs juntas: um botão na lateral, abas no alto da tela", HCSS + TCSS + SCSS + STCSS + EZCSS + FMCSS)
# 58 (3.79): Funções por assunto
F58CSS = ".f58{display:flex;gap:22px;justify-content:center;align-items:flex-start;margin-top:14px}.f58 .fsb{width:880px;box-shadow:0 10px 30px #000a}"
page("farol-58-features-by-subject", f'<div class="f58">{ftbox("Day to day")}</div>',
     "Features by subject: what each one does and where", "Funções por assunto: o que cada uma faz e onde aparece", HCSS + TCSS + SCSS + STCSS + F58CSS)
# 59 (3.80): tooltip mais curto (um item, Shift e o fundo da barra)
T59CSS = BCCSS + """.t59{display:flex;gap:30px;justify-content:center;align-items:flex-start;margin-top:44px}.t59 figure{margin:0;width:350px}.t59 figcaption{color:#ffd100;font:bold 16px 'DejaVu Sans';text-align:center;margin-bottom:12px}
.t59 .tp{width:auto;background:rgba(8,8,24,.94);border:1px solid #888;border-radius:5px;padding:12px 15px;color:#fff;font-size:13.5px;line-height:1.75}.t59 .tp b{color:#33ccff}.t59 .tp div{display:flex;justify-content:space-between}.t59 .tp div span:first-child{color:#ffd100}.t59 .tp p{margin:8px 0 6px}.t59 .tp .g{display:block;color:#a5a5a5;font-size:12.5px}"""
def t59(cap, title, rows, end):
    return f'<figure><figcaption>{cap}</figcaption><div class="tp"><b>{title}</b>' + "".join(f'<div><span>{a}</span><span>{b}</span></div>' for a, b in rows) + end + '</div></figure>'
t59_gold = [("Gold", "318g 40s 12c"), ("Session gold", "+24g 10s"), ("Gold per hour", "+16g 5s")]
def t59g(*l): return "".join(f'<span class="g">{x}</span>' for x in l)
page("farol-59-shorter-tooltip", '<div class="t59">' + t59("Hover an item", "💰 Gold", t59_gold, t59g("Click: open Characters · Shift: more"))
     + t59("Hold Shift on it", "💰 Gold", t59_gold, "<p>Your gold (and, optionally, all your characters' total).</p>" + t59g("Click: open Characters.", "Drag to move.", "Right-click: options.", "/farol help — main commands"))
     + t59("Edge of the bar", "Farol", [("Gold", "318g 40s 12c"), ("Experience", "6200 / 10000 (62%)"), ("Bags (free / total)", "6 / 80"), ("Durability (lowest item)", "84%"), ("Daily reset in", "5h 12m")],
         '<p></p>' + t59g("Hold Shift to see all information.", "Drag to move.", "Right-click: options.", "/farol help — main commands")) + '</div>',
     "Shorter tooltip: the data first, one hint line", "Tooltip mais curto: os dados primeiro, uma linha de instrução", HCSS + TCSS + SCSS + STCSS + T59CSS)
# 60. Ficha do personagem (3.83)
FSCSS = """.fs{width:1090px;zoom:.92;background:#14110c;border:1px solid #6b5630;border-radius:12px;color:#eadfc0;font-size:13.5px;padding:14px 18px;box-shadow:0 10px 30px #000a}
.fs .hd{display:flex;align-items:center;gap:12px;margin-bottom:11px}.fs .nm{font-size:21px;font-weight:bold;color:#ffd75a}.fs .bt{border:1px solid #5c4a2b;background:#2b2214;color:#e8bf6b;border-radius:6px;padding:3px 10px;font-size:12px;font-weight:bold}
.fs .wy{border:1px solid #8a6d2f;background:#2a2113;border-radius:8px;padding:8px 14px;margin-bottom:11px}.fs .wy b{color:#ffd75a}
.fs .gr{display:grid;grid-template-columns:1fr 1fr 1fr;gap:11px}.fs .cd{border:1px solid #3b3022;border-radius:9px;background:#1d1812;height:176px;padding:0 13px;position:relative}
.fs h5{margin:0 -13px 7px;padding:7px 13px;border-bottom:1px solid #3b3022;color:#ffd75a;font-size:13.5px}.fs h5 small{float:right;font-weight:normal;font-size:11.5px;color:#b9b2a0}
.fs .ln{display:flex;justify-content:space-between;line-height:25px}.fs .ln b{color:#fff}.fs .ln b.ok{color:#66e066}.fs .ln b.at{color:#ffd75a}.fs .ba{height:5px;background:#66e066;border-radius:3px;margin:1px 0 3px}.fs .cd>.bt{position:absolute;left:13px;bottom:10px}"""
def fsl(l, v, c=""): return f'<div class="ln"><span>{l}</span><b class="{c}">{v}</b></div>'
def fsc(t, sub, body, go=""): return f'<div class="cd"><h5>{t}<small>{sub}</small></h5>{body}{f"""<span class="bt">{go}</span>""" if go else ""}</div>'
fs_html = ('<div class="fs"><div class="hd"><span class="bt">&lt; Characters</span><span class="nm">Mira</span><span>Level 42</span>'
    '<b style="margin-left:auto">86g 12s</b><span class="bt">&lt;</span><span class="bt">&gt;</span></div>'
    '<div class="wy"><b>Waiting for you:</b> mail expires in 2 days · fully rested (150%) · train Alchemy</div><div class="gr">'
    + fsc("Rest and place", "", fsl("Rested XP", "full (150%)", "ok") + '<div class="ba"></div>' + fsl("Seen", "Yesterday") + fsl("Hearthstone", "Harbor Town"))
    + fsc("Professions", "", fsl("Alchemy", "225/225 · train", "at") + fsl("Herbalism", "214/225") + fsl("Noted recipes", "48"), "Open Professions")
    + fsc("Mail", "3 letters", fsl("First to expire", "in 2 days", "at") + fsl("Different items", "14") + fsl("Gold", "12g 40s"), "Open Mail")
    + fsc("Tasks", "2 left", fsl("Daily", "1 of 3") + fsl("Weekly", "2 of 2", "ok"), "Open Checklist")
    + fsc("Saved instances", "", fsl("Old Crypt", "3 of 5 bosses") + fsl("Resets in", "1d 6h"))
    + fsc("Items", "", fsl("Different items", "86") + fsl("Bank seen", "Yesterday"), "See its items") + '</div></div>')
page("farol-60-character-sheet", fs_html, "Click a character: everything about it on one screen",
     "Clique num personagem: tudo dele numa tela só", FSCSS)
# 61. Ficha do item (3.84), no desenho da 60
is_html = ('<div class="fs"><div class="hd"><span class="bt">&lt; Shopping list</span><span class="nm">Soft Leather</span>'
    '<b style="margin-left:auto">37 in total</b></div>'
    '<div class="wy"><b>You have 37 of this item:</b> 11 missing for the shopping list · 12 in the mail</div><div class="gr">'
    + fsc("Where it is", "2 characters", fsl("Mira", "25") + fsl("bags 20 · bank 5 · Yesterday", "") + fsl("Tom", "12") + fsl("mail 12", ""))
    + fsc("Who can make it", "", fsl("Tom", "180/225") + fsl("Leatherworking", "") + fsl("Materials for", "4", "ok"), "Open Recipes")
    + fsc("Used in", "3 recipes", fsl("Leather Bag", "6 each") + fsl("Simple Boots", "4 each") + fsl("Simple Gloves", "3 each"), "Open Recipes")
    + fsc("Farm goal", "this character", fsl("Have", "25 of 40") + '<div class="ba" style="width:62%;background:#ffd75a"></div>' + fsl("Missing", "15", "at"), "Open Goals")
    + fsc("Kept for later", "", fsl("This item is not kept.", ""), "Keep this item")
    + fsc("Shopping list", "", fsl("Needed", "48") + fsl("Have", "37") + fsl("Missing", "11", "at"), "Open Shopping list") + '</div></div>')
page("farol-61-item-sheet", is_html, "Click an item: everything about it on one screen",
     "Clique num item: tudo dele numa tela só", FSCSS)
# 62. Botão Voltar no cabeçalho da Central (3.85)
def bkw(n, back, title, st, body, go=""):
    b = f'<span class="bk">&lt; {back}</span>' if back else ""
    g = f'<span class="bt">{go}</span>' if go else ""
    return f'<div><div class="cp">{n}</div><div class="cd"><h5>{b}{title}<small>{st}</small></h5>{body}{g}</div></div>'
bk_html = ('<div class="fs bkp">'
    + bkw("1. You are on the Shopping list", "", "Shopping list", "1 plan · 11 missing", fsl('<u>Soft Leather</u>', "37 of 48", "at") + fsl("Coarse Thread", "20 of 20", "ok") + fsl("Dark Ink", "3 of 6", "at"))
    + bkw("2. Click an item: the button says where it goes back", "Shopping list", "Soft Leather", "37 in total", fsl("<u>Mira</u>", "25") + fsl("<u>Tom</u>", "12") + fsl("Who can make it", "Tom"), "Open Recipes")
    + bkw("3. Open the recipes: back to the item", "Soft Leather", "Recipes", "2 characters", fsl("Leather Bag", "Tom") + fsl("Simple Boots", "Tom") + fsl("Minor Potion", "Mira"))
    + bkw("4. Or click a name: also back to the item", "Soft Leather", "Tom", "Level 42", fsl("Waiting", "12 items in the mail", "at") + fsl("Leatherworking", "180/225") + fsl("Rested XP", "150%", "ok"), "Open Mail")
    + '</div>')
page("farol-62-back-button", bk_html, "A Back button that says where it goes",
     "Um botão Voltar que diz para onde vai", FSCSS + """
.bkp{display:grid;grid-template-columns:1fr 1fr;gap:12px 16px}.bkp .cp{color:#cfd6e6;font-weight:bold;margin:0 0 5px 2px;font-size:13px}.fs.bkp .cd{height:180px}
.bkp h5{font-size:15px}.fs.bkp h5 small{line-height:22px}.bk{border:1px solid #d9b45a;background:#3a2d16;color:#ffd75a;border-radius:6px;padding:2px 9px;font-size:12px;margin-right:10px}.bkp u{color:#ffd75a}""")
# 63. Nomes que abrem a ficha (3.86)
def nm(t, c="#fff"): return f'<i style="color:{c}">{t}</i>'
GRN = "#6fe06f"
nm_html = ('<div class="fs bkp nmp">'
    + bkw("Recent loot", "", "Recent loot", "3 items", fsl(nm("Soft Leather"), "x5") + fsl(nm("Dark Ink", GRN), "x1") + fsl(nm("Coarse Thread"), "x3"))
    + bkw("Mail", "", "Mail", "2 letters", fsl(nm("Mira"), "in 2 days", "at") + fsl(nm("Soft Leather"), "x12") + fsl(nm("Tom"), "in 18 days"))
    + bkw("Kept items and farm goals", "", "Kept items", "2 items", fsl(nm("Old Ring", GRN), "for level 40") + fsl(nm("Dark Ink", GRN), "for Alchemy") + fsl(nm("Soft Leather") + " 25/40", "farm goal", "at"))
    + bkw("Checklist and account professions", "", "Weekly checklist", "3 characters", fsl(nm("Mira"), "2 left", "at") + fsl(nm("Tom"), "all done", "ok") + fsl(nm("Bento"), "1 left", "at"))
    + '</div>')
page("farol-63-names-open-the-sheet", nm_html, "A line under a name: click to open its sheet",
     "Linha embaixo do nome: clique e abra a ficha", FSCSS + """
.bkp{display:grid;grid-template-columns:1fr 1fr;gap:12px 16px}.bkp .cp{color:#cfd6e6;font-weight:bold;margin:0 0 5px 2px;font-size:13px}.fs.bkp .cd{height:180px}
.bkp h5{font-size:15px}.fs.bkp h5 small{line-height:22px}.nmp i{font-style:normal;border-bottom:1px solid #d9b45a;padding-bottom:1px}.nmp .ln{line-height:32px;font-size:15px}""")
# 64. Teclas da Central e da Busca (3.87)
def key(t): return f'<kbd>{t}</kbd>'
ky_html = ('<div class="ky"><div class="k1"><div>' + key("Ctrl") + "+" + key("F") + '</div><p>Open the hub<small>The same key closes it</small></p></div>'
    '<div class="k1"><div>' + key("F8") + '</div><p>Search the hub<small>The cursor is already in the box</small></p></div>'
    '<div class="fs kh"><div class="cd"><div class="kb">dark ink<b></b></div>'
    + fsl("Dark Ink", "item") + fsl("Item sheet", "Mira 3, Tom 1") + fsl("/farol where", "command") + '</div></div>'
    '<p class="kn">You choose the keys in Esc &gt; Options &gt; Keybindings &gt; AddOns &gt; Farol. Farol sets none.</p></div>')
page("farol-64-keys", ky_html, "One key opens the hub, another one searches",
     "Uma tecla abre a Central, outra já busca", FSCSS + """
.ky{display:grid;grid-template-columns:1fr 1fr;gap:18px 26px;width:900px;margin:14px auto 0}.k1{background:#14100a;border:1px solid #7a6230;border-radius:10px;padding:18px;text-align:center;color:#d9b45a;font-size:22px}
.k1 kbd{display:inline-block;min-width:44px;padding:9px 14px;margin:0 6px;border-radius:8px;background:#2a2418;border:1px solid #d9b45a;border-bottom-width:4px;color:#fff;font:bold 22px sans-serif}
.k1 p{margin:14px 0 0;font-size:19px;font-weight:bold;color:#ffd75a}.k1 small{display:block;color:#cfc6b0;font-size:14px;font-weight:normal;margin-top:3px}
.kh{grid-column:1/3;width:auto!important}.fs.kh .cd{height:auto;padding:14px 16px}.kb{border:1px solid #d9b45a;border-radius:6px;background:#050403;color:#fff;font-size:16px;padding:7px 12px;margin-bottom:8px}.kb b{display:inline-block;width:2px;height:17px;background:#ffd75a;margin-left:3px;vertical-align:-3px}
.kn{grid-column:1/3;margin:0;text-align:center;color:#cfd6e6;font-size:15px}""")
# 65. Desempenho (3.88)
def pfs(l, v, c="ok"): return f'<div class="pst"><small>{l}</small><b class="{c}">{v}</b></div>'
def pfr(a, b, c, k=""): return f'<div class="pr {k}"><span>{a}</span><b>{b}</b><b>{c}</b></div>'
def pfn(a, *v): return f'<div class="pr p4"><span>{a}</span>' + "".join(f"<b>{x}</b>" for x in v) + '</div>'
pf_v = [62, 63, 61, 62, 60, 58, 61, 62, 63, 62, 61, 44, 38, 41, 47, 56, 60, 62, 61, 62, 63, 62, 60, 61, 62, 62, 34, 31, 42, 58, 61, 62, 63, 62, 61, 62, 60, 61, 62, 61]
pf_g = '<div class="pg">' + "".join(f'<i style="height:{v}px;background:{"#66e066" if v >= 50 else "#ffd75a"}"></i>' for v in pf_v) + '</div>'
pf_html = ('<div class="fs pf"><div class="cd dg"><h5>How it is running<small>estimate · measuring for 42 min</small></h5>'
    '<p class="at">The screen froze 9 times, mostly in a city or inn. The average is 58 FPS.</p>'
    '<p class="ok">Stable connection: 48 ms on average.</p><p class="ok">Addons: about 6.2% of the game&#39;s time. The biggest is Map Helper.</p></div>'
    + '<div class="cd"><h5>Smoothness<small>last 5 min · top 70 FPS</small></h5><div class="ps">' + pfs("FPS now", "61") + pfs("Average", "58") + pfs("Lowest", "31", "at") + '</div>' + pf_g + '</div>'
    + '<div class="cd"><h5>Connection<small>in milliseconds</small></h5>' + pfn("", "now", "average", "peak").replace("p4", "p4 h") + pfn("Home", "38", "41", "72") + pfn("World", "45", "48", "95") + '<p class="nt">World = where you are playing. Lower is better.</p></div>'
    + '<div class="cd"><h5>Freezes<small>9 this session</small></h5>' + pfr("Harbor Town · in a city or inn", "21:42", "0.8 s") + pfr("Old Crypt · in a dungeon or raid", "21:30", "0.4 s") + pfr("Harbor Town · in a city or inn", "21:12", "1.1 s") + '</div>'
    + '<div class="cd"><h5>Addons<small>of the time · memory</small></h5>' + pfr("Map Helper", "3.1%", "24.0 MB") + pfr("Auction Notes", "1.4%", "61.5 MB") + pfr("Farol", "0.3%", "6.1 MB") + '</div>'
    '<p class="pf0">Processor temperature and usage are not here: the game doesn&#39;t tell them to any addon.</p></div>')
page("farol-65-performance", pf_html, "See how the game is running on your PC",
     "Veja como o jogo está rodando no seu PC", FSCSS + """
.fs.pf{display:grid;grid-template-columns:1fr 1fr;gap:10px 14px;width:1000px}.pf .cd{height:auto;min-height:128px;padding-bottom:9px}.pf .dg{grid-column:1/3;min-height:0}.pf h5{font-size:15px}
.pf p{margin:0;font-size:15px;line-height:24px}.pf .ok{color:#66e066}.pf .at{color:#ffd75a}.pf p.nt{color:#b9b2a0;font-size:13px;margin-top:8px}.pf p.pf0{grid-column:1/3;color:#b9b2a0;font-size:13.5px;text-align:center}
.ps{display:flex}.pst{flex:1}.pst small{display:block;color:#b9b2a0;font-size:12px}.pst b{font-size:21px}.pg{display:flex;align-items:flex-end;height:64px;gap:2px;margin-top:6px}.pg i{flex:1;border-radius:1px}
.pr{display:grid;grid-template-columns:1fr 62px 80px;line-height:27px;font-size:14.5px}.pr b{text-align:right;color:#fff}.pr.p4{grid-template-columns:1fr 80px 80px 80px}.pr.p4 b{color:#66e066}.pr.h b{color:#b9b2a0;font-weight:normal;font-size:12px}""")
# 66. Novidades (3.89)
def nwr(i, n, d, v, act, c=""): return (f'<div class="nr"><i>{i}</i><div><b>{n}</b><small>{d}</small></div><em>{v}</em>'
    + (f'<span class="k6n {c}">{act}</span>' if c != "on" else f'<span class="nok">{act}</span>') + '</div>')
nw_html = ('<div class="nw"><div class="nb ns"><span><b>3 new things</b> in Farol</span><span class="k6n p">See what&#39;s new</span><span class="k6n">Dismiss</span></div>'
    '<div class="nb"><div class="nh">NEW FOR YOU</div>'
    + nwr("🆕", "What&#39;s new page", "What changed in each version, with the button to turn it on or see it.", "3.89", "already works", "on")
    + nwr("📊", "Performance", "FPS, freezes, connection and the heaviest addons.", "3.88", "Turn on", "p")
    + nwr("⌨️", "Keys for the hub and the search", "Open the hub or the search with a key you choose.", "3.87", "See")
    + '<div class="nh">EARLIER</div>'
    + nwr("🔗", "Names that open the sheet", "A name with a line under it opens the item or character sheet.", "3.86", "already works", "on")
    + nwr("👥", "Character sheet", "Click a character and see everything about it on one screen.", "3.83", "See")
    + nwr("🪙", "Where the gold goes", "Estimates what you spend on repairs, purchases, flights and more.", "3.68", "Open")
    + '</div><p>Nothing turns on by itself: only what you click.</p></div>')
page("farol-66-whats-new", nw_html, "What's new: see it and turn it on right there", "Novidades: veja o que mudou e ligue ali mesmo", """
.nw{width:980px;font-size:15px}.nb{background:#15110b;border:1px solid #7a6030;border-radius:9px;padding:8px 16px;box-shadow:0 6px 18px rgba(0,0,0,.6)}
.ns{display:flex;align-items:center;gap:10px;margin-bottom:12px}.ns span:first-child{flex:1}.ns b{color:#ffd75a}.nw .k6n{background:#2b2214;border:1px solid #8a6a2e;color:#ffd75a;font:bold 13px 'DejaVu Sans';padding:5px 12px;border-radius:5px;white-space:nowrap}.nw .k6n.p{background:#e6c25c;color:#1c1508}
.nh{color:#b99a55;font-size:12px;letter-spacing:1px;margin:6px 0 0}.nr{display:grid;grid-template-columns:38px 1fr 60px 116px;align-items:center;border-bottom:1px solid #2a2216;padding:6px 0}
.nr i{font-style:normal;font-size:21px}.nr b{color:#ffd75a}.nr small{display:block;color:#e8e2d0;font-size:13px;margin-top:2px}.nr em{font-style:normal;color:#8f8877;font-size:13px}.nr .k6n{text-align:center}.nok{color:#66e066;font-size:13px;text-align:center}
.nw p{margin:8px 0 0;color:#b9b2a0;font-size:13px;text-align:right}""")
import sys; sys.path.insert(0, OUT)
import make_newlook; make_newlook.build(page, logo) # 37 (3.53): Central moderna
import make_newlook_screens; make_newlook_screens.build(page, logo) # 38 (3.54): Central moderna em todas as telas
print("pages ok")
