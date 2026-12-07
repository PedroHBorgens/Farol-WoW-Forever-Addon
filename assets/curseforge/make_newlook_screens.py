"""Imagem 38 do CurseForge (3.54): o visual novo em todas as telas da Central (Tarefas e Onde está o item).
Chamado pelo make_pages.py; usa os ícones e o estilo do make_newlook.py."""
import make_newlook as NL

ico = NL.ico
NL.P.setdefault("check", '<path d="m5 10 3.5 3.5L15 7"/>')
NL.P.setdefault("x", '<path d="m6 6 8 8M14 6l-8 8"/>')
NL.P.setdefault("plus", '<path d="M10 4v12M4 10h12"/>')

CSS = """
.pg{display:grid;gap:10px}
.tbl{width:100%;border-collapse:collapse;font-size:12px}
.tbl th{font:bold 9.5px 'DejaVu Sans';letter-spacing:1px;color:#857a63;text-transform:uppercase;text-align:left;padding:4px 6px;border-bottom:1px solid var(--line2)}
.tbl td{padding:5px 6px;border-bottom:1px solid #241e15;color:#e6dcc6}.tbl tr:last-child td{border-bottom:0}
.tbl .n{text-align:right}.tbl th.n{text-align:right}.you{color:var(--gold)}
.in{height:28px;border-radius:7px;background:#0b0907;border:1px solid var(--line);display:flex;align-items:center;gap:7px;padding:0 10px;color:var(--mut);font-size:12px;flex:1}
.in.f{border-color:#c99a3c;color:#fff;box-shadow:0 0 0 2px #c99a3c33}
.li{display:flex;align-items:center;gap:9px;height:30px;padding:0 8px;font-size:12.5px}.li+.li{border-top:1px solid #241e15}
.li.done .tx{color:#7d7464;text-decoration:line-through}.li .del{margin-left:auto;color:#7d7464;display:flex}
.ib{width:24px;height:24px;border-radius:7px;background:#2a2113;border:1px solid #4a3d27;display:flex;align-items:center;justify-content:center;flex:none;color:var(--gold)}
.sub{font-size:11px;color:var(--mut)}
.chip{display:inline-flex;align-items:center;height:20px;padding:0 8px;border-radius:10px;background:#211c15;border:1px solid var(--line);font-size:10.5px;color:#cfc6b2}
"""

NAV = [(None, [("home", "Home"), ("start", "Getting started")]),
 ("Characters", [("chars", "Characters"), ("profs", "Professions"), ("recipes", "Recipes"), ("reps", "Reputations", "off"), ("timeline", "Timeline", "off")]),
 ("Progress", [("goals", "Goals"), ("quests", "Quests"), ("dungeons", "Dungeons"), ("combat", "Combat", "off")]),
 ("Items", [("where", "Where is the item"), ("kept", "Kept items"), ("loot", "Loot"), ("mail", "Mail", "off")]),
 ("Day to day", [("tasks", "Tasks"), ("notes", "Notes"), ("alarms", "Alarms"), ("warnings", "Warnings")])]


def side(on):
    h = ""
    for grp, items in NAV:
        if grp:
            h += f'<div class="grp">{grp}</div>'
        for it in items:
            k, n = it[0], it[1]
            st = "on" if k == on else (it[2] if len(it) > 2 else "")
            tag = '<span style="margin-left:auto;font-size:9.5px;color:#6f6756">off</span>' if st == "off" else ""
            h += f'<div class="nav {st}">{ico(k, 15)}{n}{tag}</div>'
    return h + f'<div class="nav pin">{ico("settings", 15)}Settings</div><div class="arr">&#9664;</div>'


def r(a, b): return f'<div class="r"><span>{a}</span><span class="v">{b}</span></div>'
def trk(p, c): return f'<div class="trk"><i style="width:{p}%;background:{c}"></i></div>'
def card(icon, title, meta, body, style=""):
    return f'<div class="card" style="{style}"><div class="ch">{ico(icon, 14)}<b>{title}</b><span class="m">{meta}</span></div>{body}</div>'


def window(w, h, scale, on, title, sub, state, body, logo):
    return (f'<div style="position:relative;width:{int(w * scale)}px;height:{int(h * scale)}px">'
        f'<div class="win" style="width:{w}px;height:{h}px;transform:scale({scale});transform-origin:0 0">'
        f'<div class="top"><img src="data:image/png;base64,{logo}"><span class="t">Farol</span>'
        f'<div class="sb">{ico("where", 13)}Search Farol...</div><span class="nx">&#10005;</span></div>'
        f'<div class="body"><div class="side">{side(on)}</div><div class="main">'
        f'<div class="head"><span class="hi">{ico(on, 18)}</span><div><b>{title}</b><small>{sub}</small></div>'
        f'<span style="margin-left:auto">{state}</span></div>{body}</div></div>'
        f'<div class="foot"><b>Aldric</b><span>· Level 26 · v3.54</span><span style="margin-left:auto">read-only; nothing is sent</span></div></div></div>')


def li(t, done=False):
    knob = 'left:18px;background:#fff6dc' if done else ''
    return (f'<div class="li{" done" if done else ""}"><span class="tg{" on" if done else ""}" style="width:28px;height:15px">'
            f'<i style="width:9px;height:9px;{knob if done else ""}{";left:15px" if done else ""}"></i></span>'
            f'<span class="tx">{t}</span><span class="del">{ico("x", 12)}</span></div>')


def irow(icon, name, sub, n, cls=""):
    return (f'<div class="li" style="height:34px"><span class="ib">{ico(icon, 13)}</span><span class="{cls}">{name}</span>'
            f'<span class="sub">{sub}</span><span style="margin-left:auto;font-weight:bold">{n}</span></div>')


def build(page, logo):
    tasks = window(1000, 682, .58, "tasks", "Tasks", "daily 2 of 3 · weekly 0 of 2", '<span class="chip">daily reset in 5h 12m</span>',
        '<div class="pg" style="grid-template-columns:1fr 1fr">'
        + card("plus", "New task", "", '<div style="display:flex;gap:8px"><span class="in">Task name...</span><span class="btn">Type: daily</span><span class="btn pri">Add</span></div>', "grid-column:1/-1")
        + card("tasks", "Daily", "2 of 3 · reset in 5h 12m", trk(66, "var(--good)") + li("Fishing daily", True) + li("Cooking daily", True) + li("Herb run"))
        + card("tasks", "Weekly", "0 of 2 · reset in 2d 4h", trk(2, "var(--good)") + li("Ancient Crypt") + li("Sunken Tower"))
        + card("alarms", "Reminder", "", '<div class="li" style="padding:0"><span class="tg on" style="width:28px;height:15px"><i style="width:9px;height:9px;left:15px"></i></span>Warn 1 h before the daily reset if a daily is left</div>', "grid-column:1/-1")
        + '<div style="grid-column:1/-1;display:flex;gap:8px;justify-content:flex-end"><span class="btn dng">&#9888; Clear done</span></div>'
        + '</div>', logo)
    where = window(1000, 682, .58, "where", "Where is the item", "3 characters noted", '<span class="chip">bags, bank and equipped</span>',
        '<div class="pg" style="grid-template-columns:1fr 280px">'
        + card("where", "Search", '3 items with "wool"',
            f'<div style="display:flex;gap:8px;align-items:center"><span class="in f">{ico("where", 13)}wool|</span><span class="btn pri">All</span><span class="btn">Bags</span><span class="btn">Bank</span><span class="btn">Equipped</span></div>'
            '<div style="margin-top:8px">' + irow("kept", "Reinforced Wool Cloak", "Tor · equipped", "1", "g") + irow("loot", "Bolt of Woolen Cloth", "Mira · bank", "8")
            + '<div style="border:1px solid #6b5326;border-radius:7px;background:#1f190f;margin-top:4px;padding:0 6px 6px">' + irow("loot", "Wool Cloth", "3 characters", "87")
            + '<table class="tbl"><tr><th>Character</th><th class="n">Bags</th><th class="n">Bank</th><th class="n">Equipped</th><th class="n">Seen</th></tr>'
              '<tr><td class="you">Aldric</td><td class="n">12</td><td class="n">40</td><td class="n mut">-</td><td class="n mut">now</td></tr>'
              '<tr><td>Mira</td><td class="n mut">-</td><td class="n">20</td><td class="n mut">-</td><td class="n mut">Yesterday 21:31</td></tr>'
              '<tr><td>Tor</td><td class="n">15</td><td class="n mut">-</td><td class="n mut">-</td><td class="n mut">4 days ago</td></tr></table></div></div>', "grid-row:span 2")
        + card("chars", "Noted", "what Farol has seen", r('<span class="you">Aldric (you)</span>', '<span class="mut">now</span>') + r("Mira", '<span class="mut">bank: yesterday</span>')
            + r("Tor", '<span class="y">bank never opened</span>') + '<div class="sub" style="margin-top:6px">the bank is only read while it is open</div>')
        + card("settings", "Options", "", '<div class="li" style="padding:0"><span class="tg" style="width:28px;height:15px"><i style="width:9px;height:9px"></i></span>Show where it is in item tooltips</div>')
        + '</div>', logo)
    stage = (f'<div style="display:flex;gap:30px;align-items:flex-start;margin-top:30px">'
             f'<div><div class="nlb">Tasks · Tarefas<small>switches, rounded boxes, gold main button</small></div>{tasks}</div>'
             f'<div><div class="nlb">Where is the item · Onde está o item<small>gold border while you type</small></div>{where}</div></div>')
    page("farol-38-hub-new-look-screens", stage, "The new look on every hub screen",
         "O visual novo em todas as telas da Central", NL.CSS + NL.LBL + CSS)
