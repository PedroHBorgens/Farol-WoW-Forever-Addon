"""Gera news.html: vídeo do YouTube (~1,5 min, narrado em inglês) com as novidades depois do vídeo da Central moderna
(3.59): Sua semana (3.61), Lista de compras (3.62), Quem jogar agora (3.63), Recordes pessoais (3.64), Checklist da
semana (3.65) e a medição de memória (/farol diagnostico medir, 3.60, com o Farol mais leve da 3.59–3.62.1).
Mesmo motor do modern.py (youtube.js + modern.render) e as telas no estilo da Central moderna. Ilustração (não é
gravação do jogo), nomes genéricos, nada da Blizzard. Duração das cenas: news_timing.json
(FAROL_VIDEO=news youtube_audio.py piper ...) ou uma estimativa.
Uso: python3 assets/video/news.py  →  PAGE=news.html node assets/video/record.js video news-silent.mp4"""
import json, os, sys
OUT = os.path.dirname(os.path.abspath(__file__))

# Narração de cada cena (o texto enviado ao gerador de voz) e a legenda curta da tela (EN/PT).
SCENES = [
    ("intro", "Farol keeps growing. Here is what is new since our modern hub video: five new features for players with several characters, and a lighter Farol.",
     "Farol — what is new, 3.60 to 3.65", "Farol — as novidades, da 3.60 à 3.65"),
    ("week", "Your week is a new card on Home. It shows the last seven days: the gold you earned, compared with the week before, experience and levels, quests, dungeons, time played, and your best day. Type slash farol week to see it in the chat.",
     "Your week: the last 7 days on Home", "Sua semana: os últimos 7 dias na Início"),
    ("shop", "The shopping list joins everything your craft plans and farm goals need into one list. For each material, it shows how many you need, how many you have across all your characters, and what is still missing. Click an item to see where it is, or turn what is missing into farm goals.",
     "Shopping list: what your plans and goals still need", "Lista de compras: o que falta para seus planos e metas"),
    ("who", "Not sure which character to play? Who to play next looks at your other characters, and shows the one with the most waiting: mail about to expire, something ready to craft, a full rest bonus, or weekly tasks still to do.",
     "Who to play next: the character with the most waiting", "Quem jogar agora: o personagem com mais coisa esperando"),
    ("records", "Personal records keeps your best day and session of gold and experience, your fastest level, the fastest run of each dungeon, and your biggest fight. When you beat one, Farol can tell you.",
     "Personal records: your best day, dungeon, level and fight", "Recordes pessoais: seu melhor dia, masmorra, nível e luta"),
    ("checklist", "The weekly checklist puts the tasks of all your characters in one grid: done, to do, or not used, with the time to each reset. Nothing is marked from here: you still mark each task yourself. And Home shows how many tasks are left on your other characters.",
     "Weekly checklist: every character's tasks in one grid", "Checklist da semana: as tarefas de todos numa grade"),
    ("measure", "And Farol got lighter. Type slash farol diag measure, and for one minute Farol measures how heavy it is, with what was open, and tells you if it is light, normal or heavy. Nothing is saved, and nothing is sent.",
     "Farol is lighter · /farol diag measure", "O Farol ficou mais leve · /farol diagnostico medir"),
    ("outro", "Every new feature comes turned off: you choose what to turn on, in Getting started. Farol is free, open source, and in English and Portuguese. Get it on CurseForge, and thanks for watching!",
     "Free · open source · everything new starts off — on CurseForge", "Grátis · código aberto · toda novidade vem desligada — no CurseForge"),
]
# Narração traduzida (legenda em português do YouTube): uma frase para cada frase da narração em inglês.
NARRATION_PT = {
    "intro": "O Farol continua crescendo. Estas são as novidades desde o nosso vídeo da Central moderna: cinco funções novas para quem joga com vários personagens, e um Farol mais leve.",
    "week": "Sua semana é um cartão novo na Início. Ele mostra os últimos sete dias: o ouro que você ganhou, comparado com a semana anterior, experiência e níveis, missões, masmorras, tempo jogado e o seu melhor dia. Digite barra farol semana para ver no chat.",
    "shop": "A lista de compras junta numa lista só tudo o que seus planos de fabricar e suas metas de farm precisam. Para cada material, ela mostra quanto você precisa, quanto tem somando todos os seus personagens, e o que ainda falta. Clique num item para ver onde ele está, ou transforme o que falta em metas de farm.",
    "who": "Na dúvida sobre qual personagem jogar? Quem jogar agora olha os seus outros personagens e mostra o que tem mais coisa esperando: correio quase vencendo, algo pronto para fabricar, descanso cheio ou tarefas semanais por fazer.",
    "records": "Recordes pessoais guarda o seu melhor dia e a melhor sessão de ouro e de experiência, o nível mais rápido, a corrida mais rápida de cada masmorra e a sua maior luta. Quando você bate um, o Farol pode te avisar.",
    "checklist": "O checklist da semana coloca as tarefas de todos os seus personagens numa grade: feita, falta ou não usa, com o tempo até cada reset. Nada é marcado daqui: você continua marcando cada tarefa. E a Início mostra quantas tarefas faltam nos seus outros personagens.",
    "measure": "E o Farol ficou mais leve. Digite barra farol diagnostico medir e, por um minuto, o Farol mede quanto ele pesa, com o que estava aberto, e diz se está leve, normal ou pesado. Nada é salvo, e nada é enviado.",
    "outro": "Toda função nova vem desligada: você escolhe o que ligar, nos Primeiros passos. O Farol é grátis, de código aberto, e está em inglês e português. Baixe no CurseForge, e obrigado por assistir!",
}
# Tempo mínimo de cada cena (a animação precisa disso), em segundos.
MIN_DUR = {"intro": 7, "week": 13, "shop": 14, "who": 12, "records": 12, "checklist": 14, "measure": 12, "outro": 9}

timing_path = os.path.join(OUT, "news_timing.json")
if os.path.exists(timing_path) and len(json.load(open(timing_path))["durations"]) == len(SCENES):
    durs = json.load(open(timing_path))["durations"]
else:  # estimativa: ~2,5 palavras por segundo + respiro
    durs = [round(max(MIN_DUR[k], len(text.split()) / 2.5 + 2), 2) for k, text, _, _ in SCENES]
starts, t = [], 0.0
for d in durs:
    starts.append(round(t, 2)); t += d
TOTAL = round(t, 2)

sys.path.insert(0, OUT)
import modern as M  # desenhos e motor do vídeo da Central moderna (importar não grava nada)
NL, logo, ico, r, trk, card, irow, tg, chip, G, tbl = M.NL, M.logo, M.ico, M.r, M.trk, M.card, M.irow, M.tg, M.chip, M.G, M.tbl
for k, v in {"shop": '<path d="M2.5 4h2.2l2 9h8.3l1.8-6.2H5.6"/><circle cx="8" cy="16" r="1.2"/><circle cx="14" cy="16" r="1.2"/>',
             "checklist": '<rect x="3" y="3" width="14" height="14" rx="1.5"/><path d="M3 8h14M3 12.5h14M8 3v14"/>',
             "records": '<path d="M6.5 3h7v4.5a3.5 3.5 0 0 1-7 0z"/><path d="M6.5 5H4a2.5 2.5 0 0 0 2.7 3M13.5 5H16a2.5 2.5 0 0 1-2.7 3"/><path d="M10 11v3M7 17h6M8.2 14h3.6v3"/>',
             "who": '<circle cx="7.5" cy="7" r="2.6"/><path d="M2.5 16c.6-3 2.6-4.5 5-4.5"/><path d="m12 10 5 3-5 3z"/>',
             "week": '<rect x="3" y="4.5" width="14" height="12" rx="1.5"/><path d="M3 8.5h14M7 3v3M13 3v3"/>',
             "gauge": '<path d="M3.5 14a6.5 6.5 0 1 1 13 0"/><path d="m10 14 3.2-4"/>'}.items():
    NL.P.setdefault(k, v)
VER = "v3.65"
# Barra lateral de hoje: Lista de compras no grupo Personagens, Checklist da semana em Dia a dia (depois de Tarefas).
M.NAV = [(None, [("home", "Home"), ("start", "Getting started")]),
         ("Characters", [("chars", "Characters"), ("profs", "Professions"), ("recipes", "Recipes"), ("shop", "Shopping list"), ("reps", "Reputations"), ("timeline", "Timeline")]),
         ("Progress", [("goals", "Goals"), ("quests", "Quests"), ("dungeons", "Dungeons"), ("combat", "Combat")]),
         ("Items", [("where", "Where is the item"), ("kept", "Kept items"), ("loot", "Loot"), ("mail", "Mail")]),
         ("Day to day", [("tasks", "Tasks"), ("checklist", "Weekly checklist"), ("notes", "Notes"), ("alarms", "Alarms"), ("warnings", "Warnings")])]
OFF = {"reps", "combat"}
def window(on, title, sub, state, body, **kw):
    kw.setdefault("off", OFF)
    return M.window(on, title, sub, state, body, ver=VER, **kw)

CSS = M.PAGE_CSS + """
.who2{color:#fff}.why{font-size:11px;color:var(--mut);margin:-2px 0 5px}
.chat{background:#000c;border:1px solid #3a3022;border-radius:8px;padding:12px 14px;font:15px/1.6 'DejaVu Sans',sans-serif;color:#fff;width:470px}
.chat .f{color:#ffd100}.chat .d{color:#c9c1ae}.chat .cmd{color:#8fd;margin-top:6px}.chat .g{color:#5fd35f}
.toast{border:1px solid #ffd100;border-radius:10px;background:#17130d;padding:10px 14px;font-size:15px;color:#ddd;width:470px;box-shadow:0 0 0 3px #ffd10033;margin-bottom:14px}
.toast b{display:block;color:#ffd100;margin-bottom:3px}
.cg td.c{text-align:center}.cg .ok{color:var(--good)}.cg .no{color:var(--warn)}.cg .na{color:#5a5345}
.cg tr.h td{color:var(--gold);font-weight:bold;padding-top:10px;border-top:none}
.duo{display:flex;gap:34px;align-items:center}.chat .d{line-height:1.7}
"""

# ---------- telas ----------
WHY = lambda n, lv, why: r(f'<span class="who2">{n}</span>', f'<span class="mut">level {lv}</span>') + f'<div class="why">{why}</div>'
CARDS = {
    "goals": card("goals", "Goals", "3 goals", r("Gold 500g", '62% <span class="mut">· ~4h</span>') + trk(62, "var(--good)")
                  + r("Craft: bandage ×10", '<span class="y">2 missing</span>') + trk(70, "var(--warn)") + r("Level 30", '45%') + trk(45, "var(--xp)")),
    "now": card("clock", "Now", "1h 12m", r("Gold per hour", "+" + G(31, 45)) + r("XP per hour", "17.8k") + r("Next alarm", '<span class="mut">in 25m</span>')
                + r("Quests ready", '<span class="g">5</span>')),
    "tasks": card("tasks", "Tasks and resets", "", r("Daily 2/3", '<span class="mut">reset in 5h 12m</span>') + trk(66, "var(--good)")
                  + r("Weekly 1/2", '<span class="mut">reset in 2d 4h</span>') + trk(50, "var(--good)") + r("To do on others", '<span class="y">5</span>')),
    "week": card("week", "Your week", "last 7 days", r("Gold earned", '<span class="g">+</span>' + G(62, 20)) + r("Week before", '<span class="g">+' + G(30) + ' more</span>')
                 + r("XP", "51.7k · 2 levels") + r("Quests · dungeons", "12 · 3") + r("Time played", "3h 00m · 4 days") + r("Best day", 'Saturday <span class="g">+' + G(25) + '</span>')),
    "who": card("who", "Who to play next", "3 waiting", WHY("Mira", 25, "mail expires in 2 days · +1") + WHY("Tomas", 30, "fully rested (150%)")
                + WHY("Brin", 12, "can craft Linen bandage")),
    "records": card("records", "Records", "9 records", r("Fastest dungeon", "18m 40s") + '<div class="why">Today 21:42 · Old Crypt · Tomas</div>'
                    + r("Best XP day", "120.4k") + '<div class="why">Saturday</div>' + r("Fastest level", "41m 05s") + '<div class="why">Yesterday · level 31 · Mira</div>'),
}
def home(order=("goals", "now", "tasks", "week", "who", "records"), scale=.8):
    body = '<div class="pg" style="grid-template-columns:repeat(3,1fr)">' + "".join(CARDS[k] for k in order) + "</div>"
    return window("home", "Home", "this session, goals, your characters and records", chip("Modern hub"), body, scale=scale)
HOME = home()

def chat(lines, cmd):
    body = "".join(f'<div class="{"f" if i == 0 else "d"}">{"Farol: " if i == 0 else "&nbsp;&nbsp;"}{x}</div>' for i, x in enumerate(lines))
    return f'<div class="chat">{body}<div class="cmd">{cmd}</div></div>'
def beside(key, right):
    # o cartão da Início ampliado (legível no vídeo) ao lado do chat
    return f'<div class="duo"><div class="pg" style="width:280px;zoom:1.45">{CARDS[key]}</div><div>{right}</div></div>'
WEEK_CHAT = beside("week", chat(["Your week (last 7 days):", "Gold earned: +62g 20s", "Week before: 30g more", "XP: 51.7k · 2 levels",
                                 "Quests · dungeons: 12 · 3", "Time played: 3h 00m over 4 days", "Best day: Saturday +25g"], "/farol week"))
WHO_CHAT = beside("who", chat(["Who to play next:", "Mira (level 25): mail expires in 2 days · can craft Healing tonic",
                               "Tomas (level 30): fully rested (150%) · 2 weekly tasks to do", "Brin (level 12): can craft Linen bandage"], "/farol who"))
REC_CHAT = beside("records", '<div class="toast"><b>New record</b>Fastest dungeon — Old Crypt in 18m 40s</div>'
                  + chat(["Personal records:", "Best gold day: 48g 20s (Thursday)", "Best XP session: 64.1k (Mira)", "Fastest level: 41m 05s (level 31, Mira)",
                          "Biggest fight: 412 damage per second", "Old Crypt: 18m 40s (Tomas)", "Broken Tower: 33m 10s (Mira)"], "/farol records"))

def srow(icon, name, need, have, detail, rid=""):
    lack = need - have
    st = f'<span class="y">missing {lack}</span>' if lack > 0 else '<span class="g">complete</span>'
    return (f'<div class="li" style="height:auto;padding:5px 4px"{rid}><span class="ib">{ico(icon, 13)}</span>'
            f'<span><span style="color:#fff">{name}</span><span class="why" style="display:block;margin:0">{detail}</span></span>'
            f'<span style="margin-left:auto;text-align:right"><b>{have} / {need}</b><br>{st}</span></div>')
SHOP = window("shop", "Shopping list", "what your plans and goals still need", chip("3 missing"),
    '<div class="pg" style="grid-template-columns:1fr 290px">'
    + card("shop", "Shopping list", "5 items · craft plans and farm goals",
        srow("loot", "Small vial", 10, 4, "You 4 · Mira can craft it")
        + srow("loot", "Linen cloth", 20, 15, "You 9 · Mira 6 (bank) · farm goal", ' id="linen"')
        + srow("recipes", "Sunleaf", 14, 11, "You 5 · Tomas 6 (mail)")
        + srow("kept", "Coarse thread", 10, 14, "You 14")
        + srow("kept", "Rough stone", 30, 40, "Tomas 40 (bank)")
        + '<div class="sub" style="margin-top:6px">Click an item to see where it is.</div>', "grid-row:span 2")
    + card("goals", "Summary", "what this list asks", r("Craft plans", "2") + r("Farm goals", "1") + r("Items on the list", "5") + r("Missing", '<span class="y">3</span>')
           + f'<div style="margin-top:8px"><span class="btn pri" id="farm">{ico("goals", 12)}Create farm goals</span></div>')
    + card("where", "Linen cloth", "where it is", r('<span class="you">Aldric (you)</span>', "9 · bags") + r("Mira", "6 · bank") + r("Tomas", '<span class="mut">-</span>')
           + '<div class="sub" style="margin-top:6px">counts bags, bank, gear and mail · nothing is bought or moved</div>')
    + "</div>")

def ccell(c): return {"d": '<span class="ok">&#10003; done</span>', "t": '<span class="no">to do</span>', "-": '<span class="na">&mdash;</span>'}[c]
def crow(name, done, used, cells): return [f'<span style="color:#fff">{name}</span>', f'<span class="mut">{done} of {used}</span>'] + [ccell(c) for c in cells]
def chead(t): return [f'<span class="hl">{t}</span>', "", "", "", "", ""]
GRID = ('<div class="cg">' + tbl(['Task', '', '<span class="you">you</span>', 'Mira', 'Tomas', 'Brin'],
        [chead("Daily · reset in 5h 12m"), crow("Herb run", 2, 3, "dt-d"), crow("Fishing daily", 1, 2, "-td-"), crow("Cooking quest", 1, 1, "--d-"),
         chead("Weekly · reset in 2d 4h"), crow("Raid night", 2, 4, "dttd"), crow("Guild delivery", 1, 2, "d-t-"), crow("Crafting order", 0, 1, "---t")], ())
        + '</div>')
CHECK = window("checklist", "Weekly checklist", "the tasks of all your characters", '<span class="tg on"><i></i></span><span class="mut" style="font-size:11.5px">Record</span>',
    '<div class="pg">' + card("checklist", "4 characters", "done · to do · not used", GRID
        + '<div class="sub" style="margin-top:8px">Each character shows up after you log in with the checklist on. Mark tasks in each one\'s Tasks section: nothing is marked from here.</div>')
    + "</div>")

LITE = ('<div class="lite"><div><b>1&times;</b>per second, the bar</div><div><b>only</b>the cells that changed</div>'
        '<div><b>cached</b>quests, professions, recipes</div><div><b>read-only</b>nothing saved or sent</div></div>')
MLINES = ['<span class="f">Farol:</span> <span style="color:#fff">Measuring Farol for 60 s</span>: play normally (open or close the hub to compare).',
          '<span class="f">Farol:</span> <span class="g">Result</span>: Farol created ~180 KB per minute of temporary memory · memory 2.1 MB → 2.2 MB',
          '&nbsp;&nbsp;During the measurement: hub closed · visible bars: 1 · modules working: up to 1',
          '&nbsp;&nbsp;<span class="g">Light</span>: Farol barely weighs anything.',
          "&nbsp;&nbsp;This is an estimate: the game reports the add-on's memory, not its processing time."]
def measure(done):
    lines = "".join(f'<div class="d">{x}</div>' for x in MLINES) if done else ""
    return (f'<div style="width:960px"><div class="chat" style="width:auto;font-size:16px">'
            f'<div class="cmd" style="margin:0 0 8px">&gt; <span id="mq">{"/farol diag measure" if done else ""}</span></div>{lines}</div>'
            + (LITE if done else '<div class="lite" style="visibility:hidden">' + LITE[18:]) + '</div>')
HERO = (f'<div class="hero"><img src="data:image/png;base64,{logo}"><div><h1>Farol</h1><h2>What is new · 3.60 – 3.65</h2>'
        '<h3>Free & open source · Unofficial · EN / PT-BR</h3></div></div>')
OUTRO = (f'<div class="hero"><img src="data:image/png;base64,{logo}"><div><h1>Farol</h1><h2>Everything new starts off · you choose</h2>'
         '<h3>Free & open source · curseforge.com/wow/addons/farol</h3></div></div>')

# Camadas de cada cena: [(quando entra, fração da cena), html, css]; ações como no modern.py (hl, click, type, badge).
LAYERS = {
    "intro": [(0, HERO, "")],
    "week": [(0, HOME, CSS), (0.6, WEEK_CHAT, CSS)],
    "shop": [(0, SHOP, CSS)],
    "who": [(0, HOME, CSS), (0.62, WHO_CHAT, CSS)],
    "records": [(0, HOME, CSS), (0.55, REC_CHAT, CSS)],
    "checklist": [(0, CHECK, CSS), (0.72, HOME, CSS)],
    "measure": [(0, measure(False), CSS), (0.24, measure(True), CSS)],
    "outro": [(0, OUTRO, "")],
}
OFF_BADGE = "OFF by default — you turn it on · DESLIGADO por padrão — você liga"
SHOP_BADGE = "Comes with Recipes — no new switch · Vem com as Receitas — sem opção nova"
ACTS = {
    "intro": [],
    "week": [{"f": .04, "d": .3, "badge": OFF_BADGE}, {"f": .08, "hl": "Your week", "up": ".card", "d": .26},
             {"f": .36, "hl": "Week before", "up": ".r", "d": .2}, {"f": .64, "hl": "$.chat", "d": .32}],
    "shop": [{"f": .03, "d": .26, "badge": SHOP_BADGE}, {"f": .1, "hl": "Shopping list", "up": ".card", "d": .2},
             {"f": .34, "hl": "$#linen", "d": .2}, {"f": .58, "hl": "where it is", "up": ".card", "d": .16}, {"f": .78, "click": "$#farm"}],
    "who": [{"f": .04, "d": .3, "badge": OFF_BADGE}, {"f": .1, "hl": "Who to play next", "up": ".card", "d": .48}, {"f": .66, "hl": "$.chat", "d": .3}],
    "records": [{"f": .04, "d": .3, "badge": OFF_BADGE}, {"f": .08, "hl": "Records", "up": ".card", "d": .44}, {"f": .58, "hl": "$.toast", "d": .2},
                {"f": .8, "hl": "Old Crypt: 18m 40s", "up": "div", "d": .18}],
    "checklist": [{"f": .04, "d": .28, "badge": OFF_BADGE}, {"f": .12, "hl": "Raid night", "up": "tr", "d": .2},
                  {"f": .36, "hl": "Weekly · reset in 2d 4h", "up": "tr", "d": .14}, {"f": .52, "hl": "nothing is marked from here", "d": .18},
                  {"f": .76, "hl": "To do on others", "up": ".r", "d": .22}],
    "measure": [{"f": .03, "d": .16, "type": "/farol diag measure", "into": "$#mq"}, {"f": .36, "hl": "Light", "up": "div", "d": .22},
                {"f": .62, "hl": "$.lite", "d": .34}],
    "outro": [],
}

if __name__ == "__main__":
    M.render("news", SCENES, LAYERS, ACTS, starts, durs, TOTAL)
