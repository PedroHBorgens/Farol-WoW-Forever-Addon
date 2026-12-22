"""Gera modern.html: vídeo do YouTube (~2,5 min, narrado em inglês) com a Central moderna (3.53–3.59) e as funções que
chegaram depois do vídeo da 3.35 (Primeiros passos, Busca, Onde está o item, Receitas e materiais, Correio, Reputações,
Linha do tempo, esquecer personagem, Configurações amigáveis, lateral recolhida, Farol mais leve), em 13 cenas.
Mesmo modelo do youtube.py: cada cena mostra uma tela grande (desenhada no estilo de make_newlook.py, as imagens 37/38
do CurseForge), com cursor, cliques que viram os interruptores, texto digitado, destaques e o selo "desligado por
padrão". O motor de animação é o mesmo youtube.js. Ilustração (não é gravação do jogo), nomes genéricos, nada da
Blizzard. Duração das cenas: modern_timing.json (FAROL_VIDEO=modern youtube_audio.py piper ...) ou uma estimativa.
Uso: python3 assets/video/modern.py  →  PAGE=modern.html node assets/video/record.js video modern-silent.mp4"""
import json, os, re, sys
OUT = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(OUT, "..", ".."))

# Narração de cada cena (o texto enviado ao gerador de voz) e a legenda curta da tela (EN/PT).
SCENES = [
    ("intro", "This is the modern hub of Farol, with everything new since our last video. Let's take a look.",
     "Farol — the modern hub and what is new", "Farol — a Central moderna e as novidades"),
    ("look", "The modern hub has rounded cards, switches, and a sidebar grouped by theme. Drag the corner, and instead of zooming, the hub gives you more room. Home goes from two to four columns, and every screen rearranges itself to show more.",
     "Modern hub: drag the corner for more room, the screens rearrange", "Central moderna: arraste o canto e as telas se reorganizam"),
    ("start", "New here? Getting started lists every feature that comes turned off, with a short description. Turn on what you like, one by one, or turn on the recommended ones in one click. Changed your mind? Undo puts everything back.",
     "Getting started: everything that starts OFF, in one place", "Primeiros passos: tudo o que vem DESLIGADO, num lugar só"),
    ("search", "The search box at the top finds anything in Farol. Type a few letters, and you get sections, options, items, notes, quests and commands, each one taking you straight there.",
     "Search the hub: sections, options, items, quests, commands", "Busca na Central: seções, opções, itens, missões, comandos"),
    ("where", "Where is the item remembers the bags, bank and gear of all your characters. Search for an item, and see who has it, where it is, and when Farol last saw it.",
     "Where is the item: bags, bank and gear of all your characters", "Onde está o item: bolsas, banco e equipamento de todos"),
    ("recipes", "Recipes notes what each of your characters can craft, when you open the profession window. Pick a recipe, and say how many you want to make. Farol adds up the materials on all your characters, shows what is missing, and turns it into farm goals with one click.",
     "Recipes: who can craft it, and what you still need", "Receitas: quem sabe fazer e do que você ainda precisa"),
    ("mail", "Mail keeps track of the letters with items or gold on every character, and can warn you before they expire. Only the mailbox you open yourself is read, and the sender is never saved.",
     "Mail of all your characters — OFF until you turn it on", "Correio de todos os personagens — DESLIGADO até você ligar"),
    ("reps", "Reputations shows every faction, how much you gained each day, and about how many days until the next level.",
     "Reputations: gains per day and days to the next level", "Reputações: ganho por dia e dias até o próximo nível"),
    ("timeline", "Timeline keeps one summary per day, for ninety days: account gold, where your experience and gold came from, levels and dungeons.",
     "Timeline: 90 days of gold, experience and levels", "Linha do tempo: 90 dias de ouro, experiência e níveis"),
    ("chars", "Characters now lets you forget a character you deleted. Farol shows exactly what will be erased, asks again, and gives you an Undo.",
     "Forget a character, with a second click and Undo", "Esquecer personagem, com 2º clique e Desfazer"),
    ("settings", "Settings were redone too. Every card says how many items are on, packs turn on a group in one click, and switches replace the tiny boxes. Tools lists every section, and the ones that are off look dimmed.",
     "Friendlier settings: switches, packs, and sections at a glance", "Configurações mais amigáveis: interruptores, pacotes e seções"),
    ("side", "Collapse the sidebar to keep only the icons, and give the cards more room. And Farol got lighter: the bar and the hub only redraw what changed.",
     "Collapse the sidebar · Farol is lighter", "Recolha a lateral · o Farol ficou mais leve"),
    ("outro", "Farol only reads and shows. It never automates anything, and it never sends anything. It is free, open source, and in English and Portuguese. Get it on CurseForge, and thanks for watching!",
     "Free · open source · only reads and shows — on CurseForge", "Grátis · código aberto · só lê e mostra — no CurseForge"),
]
# Narração traduzida (legenda em português do YouTube): uma frase para cada frase da narração em inglês.
NARRATION_PT = {
    "intro": "Esta é a Central moderna do Farol, com tudo o que chegou desde o nosso último vídeo. Vamos dar uma olhada.",
    "look": "A Central moderna tem cartões arredondados, interruptores e uma barra lateral em grupos. Arraste o canto e, em vez de dar zoom, a Central te dá mais espaço. A Início vai de duas a quatro colunas, e cada tela se reorganiza para mostrar mais.",
    "start": "Chegou agora? Os Primeiros passos listam todas as funções que vêm desligadas, com uma descrição curta. Ligue o que quiser, uma por uma, ou ligue as recomendadas com um clique. Mudou de ideia? O Desfazer volta tudo.",
    "search": "A caixa de busca no topo encontra qualquer coisa no Farol. Digite algumas letras e aparecem seções, opções, itens, anotações, missões e comandos, cada um levando direto ao lugar.",
    "where": "Onde está o item lembra as bolsas, o banco e o equipamento de todos os seus personagens. Procure um item e veja quem tem, onde está e quando o Farol viu pela última vez.",
    "recipes": "Receitas anota o que cada personagem sabe fabricar, quando você abre a janela da profissão. Escolha uma receita e diga quantas quer fazer. O Farol soma os materiais de todos os seus personagens, mostra o que falta e transforma isso em metas de farm com um clique.",
    "mail": "Correio acompanha as cartas com itens ou ouro de cada personagem e pode avisar antes que elas expirem. Só a caixa que você mesmo abre é lida, e o remetente nunca é salvo.",
    "reps": "Reputações mostra todas as facções, quanto você ganhou em cada dia e mais ou menos quantos dias faltam para o próximo nível.",
    "timeline": "A Linha do tempo guarda um resumo por dia, por noventa dias: o ouro da conta, de onde vieram a experiência e o ouro, os níveis e as masmorras.",
    "chars": "Em Personagens agora dá para esquecer um personagem que você apagou. O Farol mostra exatamente o que será apagado, pergunta de novo e te dá um Desfazer.",
    "settings": "As Configurações também foram refeitas. Cada cartão diz quantos itens estão ligados, os pacotes ligam um grupo com um clique, e interruptores substituem as caixinhas pequenas. Ferramentas lista todas as seções, e as desligadas aparecem apagadas.",
    "side": "Recolha a barra lateral para ficar só com os ícones e dar mais espaço aos cartões. E o Farol ficou mais leve: a barra e a Central só redesenham o que mudou.",
    "outro": "O Farol só lê e mostra. Ele nunca automatiza nada, e nunca envia nada. É grátis, de código aberto, e está em inglês e português. Baixe no CurseForge, e obrigado por assistir!",
}
# Tempo mínimo de cada cena (a animação precisa disso), em segundos.
MIN_DUR = {"intro": 6, "look": 13, "start": 12, "search": 10, "where": 10, "recipes": 14, "mail": 10, "reps": 8,
           "timeline": 8, "chars": 10, "settings": 12, "side": 9, "outro": 9}

timing_path = os.path.join(OUT, "modern_timing.json")
if os.path.exists(timing_path) and len(json.load(open(timing_path))["durations"]) == len(SCENES):
    durs = json.load(open(timing_path))["durations"]
else:  # estimativa: ~2,5 palavras por segundo + respiro
    durs = [round(max(MIN_DUR[k], len(text.split()) / 2.5 + 2), 2) for k, text, _, _ in SCENES]
starts, t = [], 0.0
for d in durs:
    starts.append(round(t, 2)); t += d
TOTAL = round(t, 2)

# Fundo, logo e CSS base das imagens do CurseForge; o estilo da Central moderna vem do make_newlook.py.
CF = os.path.join(REPO, "assets/curseforge")
MP = os.path.join(CF, "make_pages.py")
src = open(MP, encoding="utf-8").read()
src = src.replace('open(os.path.join(OUT, name + ".html"), "w", encoding="utf-8").write(html)', 'PAGES[name] = (stage, extra)')
src = src.replace('print("pages ok")', '')
ns = {"__file__": MP, "PAGES": {}}
exec(compile(src, "make_pages", "exec"), ns)
sys.path.insert(0, CF)
import make_newlook as NL
import make_newlook_screens as NLS
logo = ns["logo"]
ico = NL.ico
for k, v in {"check": '<path d="m5 10 3.5 3.5L15 7"/>', "x": '<path d="m6 6 8 8M14 6l-8 8"/>',
             "plus": '<path d="M10 4v12M4 10h12"/>', "undo": '<path d="M7 5 3.5 8.5 7 12"/><path d="M4 8.5h8a4 4 0 0 1 0 8H9"/>',
             "bolt": '<path d="M11 2 4 11h5l-1 7 7-9h-5z"/>'}.items():
    NL.P.setdefault(k, v)

# :root não funciona dentro do CSS de cada cena (ele é preso à camada): as cores vão para o CSS geral.
NLCSS = re.sub(r"/\*.*?\*/", "", NL.CSS, flags=re.S)
ROOT = re.search(r":root\{[^}]*\}", NLCSS).group(0)
NLCSS = NLCSS.replace(ROOT, "")
MCSS = """
.sb .sbt{color:inherit}.grip{position:absolute;right:5px;bottom:3px;color:var(--gold);font-size:15px;z-index:4}
.li[data-tg]{cursor:default}.tg{flex:none}
.fx{display:flex;align-items:center;gap:9px;min-height:34px;padding:3px 4px;font-size:12.5px}.fx+.fx{border-top:1px solid #241e15}
.fx b{display:block;color:#fff;font-weight:normal}.fx small{display:block;font-size:10.5px;color:var(--mut)}.fx .tg{margin-left:auto}
.res{display:flex;align-items:center;gap:9px;height:30px;padding:0 6px;font-size:12.5px}.res+.res{border-top:1px solid #241e15}
.res .sub{margin-left:auto}.hl{color:var(--gold);font-weight:bold}
.sel{background:#2a2113;border-radius:6px;box-shadow:inset 0 0 0 1px #6b5326}
.stp{display:inline-flex;align-items:center;gap:8px}.stp b{font:bold 18px 'DejaVu Sans';color:#fff;min-width:30px;text-align:center}
.bar7{display:flex;align-items:flex-end;gap:5px;height:60px;margin-top:6px}.bar7 i{flex:1;background:var(--good);border-radius:3px 3px 0 0;opacity:.85}
.ask{border:1px solid #c4503c;border-radius:8px;background:#2a1410;padding:10px 12px;font-size:12.5px}
.ask b{color:#ffd0c4}.ask ul{margin:6px 0 8px 18px;padding:0;color:#e6dcc6}.ask li{margin:2px 0}
.undo{display:flex;align-items:center;gap:10px;border:1px solid var(--line);border-radius:8px;background:#1f190f;padding:8px 12px;font-size:12.5px}
.trow{display:flex;align-items:center;gap:10px;height:32px;padding:0 8px;border-radius:6px;font-size:12.5px}.trow+.trow{border-top:1px solid #241e15}
.trow .st{margin-left:auto;font-size:11px;color:var(--mut)}.trow.off{color:#6f6756}.trow.off svg{color:#5a5345}.trow svg{color:#b89b5e}
.tabs{display:flex;gap:6px}
.chart{width:100%;height:150px}
.lite{display:flex;gap:16px;align-items:center;justify-content:center;margin-top:12px}
.lite div{border:1px solid var(--line);border-radius:8px;background:var(--card);padding:8px 14px;font-size:12.5px;color:#e6dcc6;text-align:center}
.lite b{display:block;font:bold 20px 'DejaVu Sans';color:var(--good)}
"""
PAGE_CSS = NLCSS + NLS.CSS + MCSS

# Barra lateral: (grupo, [(chave, nome)]); OFF = seções com interruptor ainda desligado (aparecem apagadas).
NAV = [(None, [("home", "Home"), ("start", "Getting started")]),
       ("Characters", [("chars", "Characters"), ("profs", "Professions"), ("recipes", "Recipes"), ("reps", "Reputations"), ("timeline", "Timeline")]),
       ("Progress", [("goals", "Goals"), ("quests", "Quests"), ("dungeons", "Dungeons"), ("combat", "Combat")]),
       ("Items", [("where", "Where is the item"), ("kept", "Kept items"), ("loot", "Loot"), ("mail", "Mail")]),
       ("Day to day", [("tasks", "Tasks"), ("notes", "Notes"), ("alarms", "Alarms"), ("warnings", "Warnings")])]
OFF = {"reps", "timeline", "combat", "mail"}


def side(on, off=OFF, col=False):
    h = ""
    for grp, items in NAV:
        if grp:
            h += '<div class="gdv"></div>' if col else f'<div class="grp">{grp}</div>'
        for k, n in items:
            st = "on" if k == on else ("off" if k in off else "")
            tag = '<span style="margin-left:auto;font-size:9.5px;color:#6f6756">off</span>' if st == "off" and not col else ""
            h += f'<div class="nav {st}">{ico(k, 15)}{"" if col else n}{tag}</div>'
    return (h + f'<div class="nav pin{" on" if on == "settings" else ""}">{ico("settings", 15)}{"" if col else "Settings"}</div>'
            + f'<div class="arr">{"&#9654;" if col else "&#9664;"}</div>')


def window(on, title, sub, state, body, w=1000, h=682, scale=.8, off=OFF, col=False, search="", ver="v3.59"):
    sbt = f'<span class="sbt" style="color:#fff">{search}</span>' if search else '<span class="sbt">Search Farol...</span>'
    return (f'<div style="position:relative;width:{int(w * scale)}px;height:{int(h * scale)}px">'
        f'<div class="win" style="width:{w}px;height:{h}px;transform:scale({scale});transform-origin:0 0">'
        f'<div class="top"><img src="data:image/png;base64,{logo}"><span class="t">Farol</span>'
        f'<div class="sb">{ico("where", 13)}{sbt}</div><span class="nx">&#10005;</span></div>'
        f'<div class="body"><div class="side{" c" if col else ""}">{side(on, off, col)}</div><div class="main">'
        f'<div class="head"><span class="hi">{ico(on, 18)}</span><div><b>{title}</b><small>{sub}</small></div>'
        f'<span style="margin-left:auto;display:flex;gap:8px;align-items:center">{state}</span></div>{body}</div></div>'
        f'<div class="foot"><b>Aldric</b><span>· Level 26 · {ver}</span><span style="margin-left:auto">read-only; nothing is sent</span></div>'
        f'<span class="grip">&#9698;</span></div></div>')


r, trk, card, irow = NL.r, NL.trk, NLS.card, NLS.irow
def tg(on, small=False):
    s = ' style="width:28px;height:15px"' if small else ""
    k = (' style="width:9px;height:9px;left:15px"' if on else ' style="width:9px;height:9px"') if small else ""
    return f'<span class="tg{" on" if on else ""}"{s}><i{k}></i></span>'
def fx(icon, name, desc, on=False): return f'<div class="fx" data-tg="1"><span class="ib">{ico(icon, 13)}</span><span><b>{name}</b><small>{desc}</small></span>{tg(on)}</div>'
def pill(t, cls=""): return f'<span class="pill {cls}">{t}</span>'
def chip(t): return f'<span class="chip">{t}</span>'
G = lambda g, s=0: f'{g}<span class="gc">g</span>' + (f' {s}<span class="sc">s</span>' if s else "")
def tbl(head, rows, right=()):
    th = "".join(f'<th class="{"n" if i in right else ""}">{x}</th>' for i, x in enumerate(head))
    tr = "".join("<tr>" + "".join(f'<td class="{"n" if i in right else ""}">{x}</td>' for i, x in enumerate(row)) + "</tr>" for row in rows)
    return f'<table class="tbl"><tr>{th}</tr>{tr}</table>'

# ---------- telas ----------
def grip(h): return h[:-12] + '<span class="grip">&#9698;</span>' + h[-12:]  # a alça ◢ no canto da janela
HOME = {c: grip(NL.window(*wh, logo=logo).replace("v3.53", "v3.59"))
        for c, wh in {2: (760, 900, .6, 2), 3: (1000, 700, .78, 3), 4: (1220, 720, .73, 4)}.items()}
HOME_COL = NL.window(1000, 700, .78, 3, True, logo=logo).replace("v3.53", "v3.59")

def start(rec):
    # rec = o "Ligar o recomendado" já foi clicado (os cliques um por um são refeitos pelo youtube.js em cada camada)
    return window("start", "Getting started", "18 features start turned off · you choose", f'<span class="btn" id="undo">{ico("undo", 12)}Undo</span><span class="btn pri">Turn on the recommended</span>',
    '<div class="pg" style="grid-template-columns:1fr 1fr">'
    + card("start", "On the bar", f"{5 if rec else 1} of 5 on", fx("coin", "Gold per hour", "this session's pace", rec) + fx("spark", "XP per hour", "and time to level", rec)
           + fx("goals", "Gold and level goals", "how much is left, at your pace", True) + fx("tasks", "Daily and weekly tasks", "they reset on their own", rec)
           + fx("quests", "Quests ready", "and what they are worth", rec))
    + card("chars", "Records", "0 of 5 on", fx("quests", "Completed quests", "keeps what you turn in") + fx("combat", "Combat log", "your last 50 fights")
           + fx("timeline", "Timeline", "gold and levels day by day") + fx("reps", "Reputations", "gains and days to the next") + fx("mail", "Mail", "what expires in the mail"))
    + card("kept", "Items", "0 of 2 on", fx("recipes", "Recipes", "who can make each thing") + fx("kept", "Kept item reminders", "at vendors and when ready"))
    + card("warnings", "Reminders", "0 of 2 on", fx("alarms", "Break reminder", "every 120 min") + fx("notes", "Drink water reminder", "every 45 min"))
    + "</div>")

START = {k: start(k) for k in (False, True)}

SEARCH = window("home", "Search", '12 results for "wool"', chip("Esc clears the search"),
    '<div class="pg" style="grid-template-columns:1fr 1fr">'
    + card("settings", "Sections and options", "2", f'<div class="res">{ico("where", 13)}<span class="hl">Where is the item</span><span class="sub">hub section</span></div>'
           f'<div class="res">{ico("kept", 13)}Show where it is in item <span class="hl">tooltips</span><span class="sub">{tg(False, True)}</span></div>')
    + card("kept", "Items", "4", irow("loot", '<span class="hl">Wool</span> Cloth', "3 characters", "87") + irow("loot", 'Bolt of <span class="hl">Wool</span>en Cloth', "Mira · bank", "8")
           + irow("kept", 'Reinforced <span class="hl">Wool</span> Cloak', "Tor · equipped", "1") + irow("recipes", 'Heavy <span class="hl">wool</span> bandage', "Mira can make it", ""))
    + card("quests", "Quests", "3", f'<div class="res">{ico("quests", 13)}<span class="hl">Wool</span> for the Weaver<span class="sub">level 18 · done</span></div>'
           f'<div class="res">{ico("quests", 13)}A Coat of <span class="hl">Wool</span><span class="sub">level 22 · in your log</span></div>'
           f'<div class="res">{ico("quests", 13)}Lost <span class="hl">Wool</span> Sacks<span class="sub">level 24 · done</span></div>')
    + card("notes", "Notes, tasks and commands", "3", f'<div class="res">{ico("notes", 13)}Sell the <span class="hl">wool</span> surplus<span class="sub">note</span></div>'
           f'<div class="res">{ico("tasks", 13)}Farm <span class="hl">wool</span> for bandages<span class="sub">daily task</span></div>'
           f'<div class="res">{ico("settings", 13)}/farol where <span class="hl">wool</span><span class="sub">command</span></div>')
    + "</div>", search="wool")

WHERE = window("where", "Where is the item", "3 characters noted", chip("bags, bank and equipped"),
    '<div class="pg" style="grid-template-columns:1fr 280px">'
    + card("where", "Search", '3 items with "wool"',
        f'<div style="display:flex;gap:8px;align-items:center"><span class="in f">{ico("where", 13)}<span id="wq">wool</span></span><span class="btn pri">All</span><span class="btn">Bags</span><span class="btn">Bank</span><span class="btn">Equipped</span></div>'
        '<div style="margin-top:8px">' + irow("kept", "Reinforced Wool Cloak", "Tor · equipped", "1", "g") + irow("loot", "Bolt of Woolen Cloth", "Mira · bank", "8")
        + '<div style="border:1px solid #6b5326;border-radius:7px;background:#1f190f;margin-top:4px;padding:0 6px 6px">' + irow("loot", "Wool Cloth", "3 characters", "87")
        + tbl(["Character", "Bags", "Bank", "Mail", "Seen"], [['<span class="you">Aldric</span>', "12", "40", '<span class="mut">-</span>', '<span class="mut">now</span>'],
              ["Mira", '<span class="mut">-</span>', "20", "5", '<span class="mut">Yesterday 21:31</span>'], ["Tor", "10", '<span class="mut">-</span>', '<span class="mut">-</span>', '<span class="mut">4 days ago</span>']], (1, 2, 3, 4))
        + '<div class="sub" style="margin-top:6px">Can make it: Mira (Heavy wool bandage)</div></div></div>', "grid-row:span 2")
    + card("chars", "Noted", "what Farol has seen", r('<span class="you">Aldric (you)</span>', '<span class="mut">now</span>') + r("Mira", '<span class="mut">bank: yesterday</span>')
        + r("Tor", '<span class="y">bank never opened</span>') + '<div class="sub" style="margin-top:6px">the bank is only read while it is open</div>')
    + card("settings", "Options", "", f'<div class="li" style="padding:0">{tg(False, True)}Show where it is in item tooltips</div>')
    + "</div>")

def mat(icon, name, have, need, cls):
    return (f'<div class="li" style="height:34px"><span class="ib">{ico(icon, 13)}</span><span>{name}</span>'
            f'<span class="{cls}" style="margin-left:auto;font-weight:bold">{have} / {need}</span></div>')
RECIPES = window("recipes", "Recipes", "3 characters · 41 recipes", '<span class="tg on"><i></i></span><span class="mut" style="font-size:11.5px">Record</span>',
    '<div class="pg" style="grid-template-columns:1fr 1.1fr">'
    + card("recipes", "First Aid", "Aldric 133/150 · Mira 150/150",
        f'<div class="res sel" id="rsel">{ico("recipes", 13)}Heavy linen bandage<span class="sub">Aldric, Mira</span></div>'
        f'<div class="res">{ico("recipes", 13)}Linen bandage<span class="sub">Aldric, Mira, Tor</span></div>'
        f'<div class="res">{ico("recipes", 13)}Heavy wool bandage<span class="sub">Mira</span></div>'
        f'<div class="res">{ico("recipes", 13)}Wool bandage<span class="sub">Aldric, Mira</span></div>'
        f'<div class="res">{ico("recipes", 13)}Anti-venom<span class="sub">Mira</span></div>'
        f'<div class="res">{ico("recipes", 13)}Silk bandage<span class="sub">Mira</span></div>'
        '<div class="sub" style="margin-top:8px">click a recipe to see its materials</div>')
    + card("loot", "Heavy linen bandage", "can make 7",
        f'<div style="display:flex;align-items:center;gap:10px;font-size:12.5px;margin:2px 0 8px">I want to make'
        f'<span class="stp"><span class="btn" style="padding:0 9px">&minus;</span><b>10</b><span class="btn" id="more" style="padding:0 9px">+</span></span>'
        '<span class="sub">on Home, under Goals</span></div>'
        '<div class="lab" style="display:flex"><span>Material</span><span style="margin-left:auto">Have / need</span></div>'
        + mat("loot", "Linen cloth", 14, 20, "y") + mat("kept", "Spool of thread", 12, 10, "g")
        + '<div class="y" style="font-size:12.5px;margin:8px 0">1 material missing for 10.</div>'
        + f'<div style="display:flex;gap:8px"><span class="btn pri" id="farm">{ico("goals", 12)}Make farm goals</span><span class="btn">Back</span></div>'
        + '<div class="sub" style="margin-top:8px">Counts bags, bank and mail of all characters, from Where is the item.</div>')
    + card("goals", "On Home", "Goals", r("Craft: Heavy linen bandage ×10", '<span class="y">1 missing</span>') + trk(70, "var(--warn)")
           + r("Farm: Linen cloth", "14/20") + trk(70, "var(--good)"), "grid-column:1/-1")
    + "</div>")

def mrow(icon, who, what, when, cls=""):
    return [f'<span style="display:inline-flex;gap:8px;align-items:center"><span class="ib">{ico(icon, 13)}</span>{who}</span>', what, f'<span class="{cls}">{when}</span>']
MAIL = window("mail", "Mail", "letters with items or gold · 5 characters", '<span class="tg on"><i></i></span><span class="mut" style="font-size:11.5px">Record</span>',
    '<div class="pg" style="grid-template-columns:1fr 280px">'
    + card("mail", "Expiring first", "9 letters", tbl(["Character", "What", "Expires"],
        [mrow("loot", "Tor", "2 items", "in 2 days", "b"), mrow("coin", "Mira", "1 item · " + G(12, 50), "in 3 days", "y"), mrow("kept", '<span class="you">Aldric</span>', "1 item", "in 4 days", "y"),
         mrow("coin", "Lena", G(35), "in 9 days"), mrow("loot", "Mira", "3 items", "in 12 days"), mrow("kept", '<span class="you">Aldric</span>', "1 item", "in 19 days"),
         mrow("notes", "Bram", "1 item", "in 23 days"), mrow("loot", "Tor", "4 items · " + G(0, 70), "in 26 days")], (2,)), "grid-row:span 2")
    + card("chars", "Characters", "when the mailbox was opened", r("Aldric (you)", '<span class="mut">now</span>') + r("Mira", '<span class="mut">Yesterday</span>')
           + r("Tor", '<span class="mut">3 days ago</span>') + r("Lena", '<span class="mut">6 days ago</span>') + r("Bram", '<span class="mut">8 days ago</span>'))
    + card("warnings", "Warning", "", f'<div class="li" style="padding:0" data-tg="1" id="mwarn">{tg(False, True)}Warn at login when a letter expires soon</div>'
           '<div class="sub" style="margin-top:6px">only the mailbox you open is read · the sender is never saved</div>')
    + "</div>")

def rep(name, lvl, pct, prog, today, nxt, color="var(--good)"):
    return (f'<div style="margin:5px 0"><div class="r"><span><b style="color:#fff;font-weight:normal">{name}</b> <span class="mut">· {lvl}</span></span>'
            f'<span class="v">{prog} <span class="g">{today}</span> <span class="mut">{nxt}</span></span></div>{trk(pct, color)}</div>')
REPS = window("reps", "Reputations", "16 factions · 30 days noted", '<span class="tg on"><i></i></span><span class="mut" style="font-size:11.5px">Record</span>',
    '<div class="pg" style="grid-template-columns:1fr 280px">'
    + card("reps", "Factions", "gains today · next level",
        rep("Valley Guard", "Honored", 43, "5200/12000", "+700", "~14 days") + rep("Harbor Traders", "Friendly", 61, "3650/6000", "+450", "~6 days")
        + rep("Green Circle", "Honored", 90, "10800/12000", "", "~2 days") + rep("Old Order", "Revered", 22, "4620/21000", "+220", "~41 days")
        + rep("Hill Clan", "Neutral", 70, "2100/3000", "", "~3 days", "var(--warn)") + rep("Coast Bandits", "Hostile", 66, "2000/3000", "", "--", "var(--bad)"), "grid-row:span 2")
    + card("timeline", "Valley Guard", "last 7 days", '<div class="bar7">' + "".join(f'<i style="height:{h}%"></i>' for h in (30, 55, 0, 80, 45, 100, 70)) + '</div>'
           + r("Average", "+510 per day") + r("Next: Revered", "in ~14 days"))
    + card("settings", "Options", "", f'<div class="li" style="padding:0">{tg(True, True)}Warn on a new level</div><div class="li" style="padding:0">{tg(False, True)}Show in the bar tooltip</div>')
    + "</div>", off=OFF - {"reps"})

PTS = [(0, 118), (1, 112), (2, 104), (3, 98), (4, 100), (5, 86), (6, 74), (7, 70), (8, 58), (9, 52), (10, 40), (11, 30), (12, 22), (13, 12)]
CHART = ('<svg class="chart" viewBox="0 0 520 130" preserveAspectRatio="none"><path d="M0 129H520" stroke="#3a3022"/>'
         '<path d="' + " ".join(f'{"M" if i == 0 else "L"}{x * 40} {y}' for i, (x, y) in enumerate(PTS)) + '" fill="none" stroke="#e8c06a" stroke-width="2.5"/>'
         + "".join(f'<rect x="{x * 40 - 6}" y="{122 - h}" width="12" height="{h}" fill="#8a63ff" opacity=".55"/>' for x, h in ((2, 8), (5, 8), (9, 8), (12, 8))) + '</svg>')
TIMELINE = window("timeline", "Timeline", "one summary per day · up to 90 days", '<span class="tg on"><i></i></span><span class="mut" style="font-size:11.5px">Record</span>',
    '<div class="pg" style="grid-template-columns:1fr 1fr 1fr">'
    + card("coin", "Account gold", "last 14 days", CHART + '<div class="sub">gold line · purple marks = level up</div>', "grid-column:1/-1")
    + card("coin", "Gold", "14 days", '<div class="big">+412<span class="gc">g</span></div>' + r("Quests", G(160)) + r("Loot", G(118)) + r("Merchant", G(96)))
    + card("spark", "Experience", "14 days", '<div class="big">4 levels</div>' + r("Quests", "61%") + r("Monsters", "32%") + r("Other", "7%"))
    + card("dungeons", "Days", "", r("Today", '<span class="g">+38g</span> · 1h 12m') + r("Yesterday", '<span class="g">+52g</span> · 2 runs') + r("Sat 05/12", '<span class="g">+71g</span> · level 25'))
    + "</div>", off=OFF - {"timeline"})

def crow(name, lvl, gold, rest, seen, me=False):
    x = '' if me else f'<span class="del" id="x{name}" style="display:inline-flex;color:#c4503c">{ico("x", 12)}</span>'
    return [f'<span class="{"you" if me else ""}">{name}{" (you)" if me else ""}</span>', lvl, gold, rest, f'<span class="mut">{seen}</span>', x]
CHARS_T = tbl(["Character", "Level", "Gold", "Rested", "Seen", ""],
    [crow("Aldric", 26, G(612, 10), "+12%", "now", True), crow("Mira", 31, G(540), "150%", "Yesterday"), crow("Lena", 18, G(214), "64%", "6 days ago"),
     crow("Bram", 12, G(76), "88%", "8 days ago"), crow("Tor", 22, G(40), "150%", "4 months ago")], (1, 2, 3))
def chars(extra):
    return window("chars", "Characters", "5 characters on this realm", chip(f'account gold {G(1482, 10)}'),
        '<div class="pg">' + card("chars", "Your characters", "gold, rested and when you last played", CHARS_T + extra) + "</div>")
CHARS = chars('<div class="sub" style="margin-top:8px">Tor: not played for 4 months — forget it, if it was deleted?</div>')
ASK = chars('<div class="ask" style="margin-top:10px"><b>Forget Tor?</b> This erases what Farol noted about Tor:<ul><li>gold, level and rested</li>'
            '<li>bar profile and 37 completed quests</li><li>items noted in bags and bank, 2 letters, 4 recipes</li></ul>'
            '<span class="btn dng" id="forget">&#9888; Forget Tor</span> <span class="btn">Cancel</span></div>')
UNDO = chars(f'<div class="undo" style="margin-top:10px">{ico("check", 14)}Tor was forgotten.<span class="btn" style="margin-left:auto">{ico("undo", 12)}Undo</span></div>').replace(
    crow("Tor", 22, G(40), "150%", "4 months ago")[0], '<s class="mut">Tor</s>')

def sw(name, on): return f'<div class="li" data-tg="1" style="height:28px;padding:0">{tg(on, True)}{name}</div>'
TABS = lambda a: '<div class="tabs">' + "".join(f'<span class="btn{" pri" if t == a else ""}">{t}</span>' for t in ("Bar", "Warnings", "Tools", "General")) + "</div>"
SET_BAR = window("settings", "Settings", "the bar, warnings, tools and general options", TABS("Bar"),
    '<div class="pg" style="grid-template-columns:1fr 1fr 1fr">'
    + card("start", "Quick start", "packs", '<div style="display:flex;gap:6px;flex-wrap:wrap"><span class="btn">Basic</span><span class="btn" id="pk">Leveling</span><span class="btn">Dungeons</span><span class="btn">Gathering</span></div>'
           '<div class="sub" style="margin-top:6px">a pack only turns on · Undo puts the bar back</div>', "grid-column:1/-1")
    + card("coin", "Money", "1 of 3 on", sw("Gold", True) + sw("Gold per hour", False) + sw("Session gold", False))
    + card("spark", "Progress", "1 of 4 on", sw("Experience", True) + sw("XP per hour", False) + sw("Reputation", False) + sw("Goals", False))
    + card("clock", "Time and server", "2 of 3 on", sw("Clock", True) + sw("Latency", True) + sw("Resets", False))
    + "</div>")
def trow(k, n, st, off=False): return f'<div class="trow{" off" if off else ""}">{ico(k, 15)}{n}<span class="st">{st}</span></div>'
SET_TOOLS = window("settings", "Settings", "every section of the hub", TABS("Tools"),
    '<div class="pg" style="grid-template-columns:1fr 1fr">'
    + card("chars", "Characters", "", trow("chars", "Characters", "5 on this realm") + trow("recipes", "Recipes", "41 recipes") + trow("reps", "Reputations", "off", True) + trow("timeline", "Timeline", "off", True))
    + card("goals", "Progress", "", trow("goals", "Goals", "3 goals") + trow("quests", "Quests", "412 completed") + trow("dungeons", "Dungeons", "10 runs") + trow("combat", "Combat", "off", True))
    + card("kept", "Items", "", trow("where", "Where is the item", "3 characters") + trow("kept", "Kept items", "4 items") + trow("loot", "Loot", "48 items") + trow("mail", "Mail", "off", True))
    + card("tasks", "Day to day", "", trow("tasks", "Tasks", "2 of 5 done") + trow("notes", "Notes", "2 pending") + trow("alarms", "Alarms", "next 07:30") + trow("warnings", "Warnings", "6 of 17 on"))
    + "</div>")

LITE = ('<div class="lite"><div><b>1&times;</b>per second, the bar</div><div><b>only</b>the cells that changed</div>'
        '<div><b>bags</b>read again only when they change</div></div>')

HERO = (f'<div class="hero"><img src="data:image/png;base64,{logo}"><div><h1>Farol</h1><h2>The modern hub · what is new</h2>'
        '<h3>Free & open source · Unofficial · EN / PT-BR</h3></div></div>')
OUTRO = (f'<div class="hero"><img src="data:image/png;base64,{logo}"><div><h1>Farol</h1><h2>Only reads and shows · never sends anything</h2>'
         '<h3>Free & open source · curseforge.com/wow/addons/farol</h3></div></div>')

# Camadas de cada cena: [(quando entra, fração da cena), html, css]. Ações (fração da cena), as mesmas do youtube.js:
#   hl = destacar (up = subir até o quadro); click = o cursor vai e clica (vira o interruptor de um quadro data-tg);
#   type = digita o texto dentro de "into"; badge = selo no alto; pop = cartão por cima (at = [x, y]).
C = PAGE_CSS
LAYERS = {
    "intro": [(0, HERO, "")],
    "look": [(0, HOME[2], C), (0.38, HOME[3], C), (0.66, HOME[4], C)],
    "start": [(0, START[False], C), (0.62, START[True], C), (0.88, START[False], C)],
    "search": [(0, HOME[3], C), (0.4, SEARCH, C)],
    "where": [(0, WHERE, C)],
    "recipes": [(0, RECIPES, C)],
    "mail": [(0, MAIL, C)],
    "reps": [(0, REPS, C)],
    "timeline": [(0, TIMELINE, C)],
    "chars": [(0, CHARS, C), (0.42, ASK, C), (0.72, UNDO, C)],
    "settings": [(0, SET_BAR, C), (0.55, SET_TOOLS, C)],
    "side": [(0, HOME[3], C), (0.3, HOME_COL, C), (0.62, f'<div>{grip(NL.window(1000, 700, .66, 3, True, logo=logo).replace("v3.53", "v3.59"))}{LITE}</div>', C)],
    "outro": [(0, OUTRO, "")],
}
OFF_BADGE = "OFF by default — you turn it on · DESLIGADO por padrão — você liga"
ACTS = {
    "intro": [],
    "look": [{"f": .06, "hl": "$.side", "d": .14}, {"f": .22, "hl": "$.tg.on", "d": .12},
             {"f": .36, "click": "$.grip"}, {"f": .64, "click": "$.grip"}, {"f": .76, "hl": "This session", "up": ".card", "d": .18}],
    "start": [{"f": .04, "d": .3, "badge": OFF_BADGE}, {"f": .3, "click": "Combat log"}, {"f": .42, "click": "Recipes", "up": ".fx"},
              {"f": .6, "click": "Turn on the recommended"}, {"f": .66, "hl": "On the bar", "up": ".card", "d": .16}, {"f": .86, "click": "$#undo"}],
    "search": [{"f": .06, "click": "$.sbt"}, {"f": .14, "d": .2, "type": "wool", "into": "$.sbt"},
               {"f": .48, "hl": "Items", "up": ".card", "d": .16}, {"f": .68, "hl": "Quests", "up": ".card", "d": .12}, {"f": .82, "click": "Where is the item", "up": ".res"}],
    "where": [{"f": .08, "hl": "$.in", "d": .2}, {"f": .34, "hl": "Wool Cloth", "up": ".li", "d": .16},
              {"f": .52, "hl": "$.tbl", "d": .3}, {"f": .84, "hl": "Noted", "up": ".card", "d": .14}],
    "recipes": [{"f": .05, "d": .22, "badge": OFF_BADGE}, {"f": .3, "click": "$#rsel"}, {"f": .45, "click": "$#more"},
                {"f": .56, "hl": "Linen cloth", "up": ".li", "d": .14}, {"f": .74, "click": "$#farm"}, {"f": .86, "hl": "On Home", "up": ".card", "d": .14}],
    "mail": [{"f": .04, "d": .3, "badge": OFF_BADGE}, {"f": .2, "hl": "Tor", "up": "tr", "d": .18}, {"f": .5, "click": "$#mwarn"},
             {"f": .66, "hl": "the sender is never saved", "d": .3}],
    "reps": [{"f": .05, "d": .3, "badge": OFF_BADGE}, {"f": .3, "hl": "Valley Guard", "up": "div[style]", "d": .2}, {"f": .6, "hl": "last 7 days", "up": ".card", "d": .35}],
    "timeline": [{"f": .05, "d": .3, "badge": OFF_BADGE}, {"f": .2, "hl": "Account gold", "up": ".card", "d": .3}, {"f": .55, "hl": "+412", "up": ".card", "d": .2},
                 {"f": .78, "hl": "4 levels", "up": ".card", "d": .2}],
    "chars": [{"f": .1, "hl": "not played for 4 months", "d": .2}, {"f": .38, "click": "$#xTor"},
              {"f": .48, "hl": "$.ask", "d": .2}, {"f": .7, "click": "$#forget"}, {"f": .82, "click": "Undo", "up": ".btn"}],
    "settings": [{"f": .08, "hl": "1 of 4 on", "d": .14}, {"f": .26, "click": "$#pk"}, {"f": .38, "click": "XP per hour"},
                 {"f": .48, "click": "Gold per hour"}, {"f": .6, "hl": "Reputations", "up": ".trow", "d": .14}, {"f": .78, "hl": "Combat", "up": ".trow", "d": .14}],
    "side": [{"f": .26, "click": "$.arr"}, {"f": .4, "hl": "$.side", "d": .18}, {"f": .66, "hl": "$.lite", "d": .3}],
    "outro": [],
}

def scope(css, sid):
    # Prende o CSS de cada tela à sua camada (as telas usam nomes de classe iguais com regras diferentes).
    out = []
    for rule in css.split("}"):
        if "{" not in rule: continue
        sel, body = rule.split("{", 1)
        sels = ",".join(f"#{sid} {s.strip()}" for s in sel.split(",") if s.strip())
        out.append(f"{sels}{{{body}}}")
    return "\n".join(out)

EXTRA = ROOT + """
.scene{position:absolute;inset:0;opacity:0;visibility:hidden}
.layer{position:absolute;left:0;right:0;top:48px;bottom:118px;display:flex;align-items:center;justify-content:center;opacity:0}
.layer>div>div{margin:0 auto}
.hero{display:flex;align-items:center;gap:34px}.hero img{width:170px;height:170px;border-radius:24px;box-shadow:0 0 0 4px #c9a24a,0 20px 50px #000}
.hero h1{font:800 84px 'Inter',sans-serif;color:#ffd75a;text-shadow:0 4px 16px #000}.hero h2{font:600 30px 'Inter';color:#fff;margin-top:6px}
.hero h3{font:500 21px 'Inter';color:#c9d6ea;margin-top:10px}
#capx{position:absolute;left:0;right:0;bottom:0;height:118px;background:linear-gradient(180deg,#0000,#000d 40%);display:flex;flex-direction:column;justify-content:center;padding:0 56px}
#capx h1{font:800 32px 'Inter',sans-serif;color:#ffd75a;text-shadow:0 2px 8px #000;white-space:nowrap}
#capx h2{font:500 22px 'Inter';color:#d9e4f2;margin-top:4px;text-shadow:0 2px 6px #000}
#hlbox{position:absolute;border:3px solid #ffd75a;border-radius:8px;box-shadow:0 0 0 4px #ffd75a33,0 0 24px #ffd75a88;z-index:40;pointer-events:none;opacity:0}
#offb{position:absolute;top:10px;left:50%;transform:translateX(-50%);z-index:45;font:800 19px 'Inter';color:#111;background:#ffd75a;border-radius:999px;
 padding:8px 22px;box-shadow:0 0 0 3px #000,0 8px 26px #000c;white-space:nowrap;opacity:0}
#pop{position:absolute;z-index:44;opacity:0}
#cursor{position:absolute;width:26px;height:34px;z-index:60;pointer-events:none;opacity:0}
#ring{position:absolute;width:46px;height:46px;margin:-23px 0 0 -23px;border-radius:50%;border:3px solid #ffd75a;z-index:59;pointer-events:none;opacity:0}
"""
CURSOR = ('<svg id="cursor" viewBox="0 0 26 34"><path d="M2 2 L2 28 L9 21 L14 32 L19 30 L14 19 L23 19 Z" fill="#fff" stroke="#000" stroke-width="2"/></svg>'
          '<div id="ring"></div>')


def render(name, scenes, layers_of, acts, starts, durs, total):
    # Monta <name>.html (as cenas, o cursor e as legendas) e <name>_script.txt (a narração, um parágrafo por cena).
    # Também usado pelo news.py (vídeo das novidades).
    SCENES, LAYERS, ACTS, TOTAL = scenes, layers_of, acts, total
    css_parts, scenes_html, js_scenes = [], [], []
    for i, (key, _, en, pt) in enumerate(SCENES):
        layers = []
        for j, (at, html, css) in enumerate(LAYERS[key]):
            lid = f"L_{key}_{j}"
            css_parts.append(scope(css, lid))
            layers.append(f'<div class="layer" id="{lid}">{html}</div>')
        scenes_html.append(f'<div class="scene" id="S_{key}">{"".join(layers)}</div>')
        js_scenes.append({"key": key, "start": starts[i], "dur": durs[i], "layers": [at for at, _, _ in LAYERS[key]],
                          "acts": ACTS[key], "en": en, "pt": pt})
    html = f"""<!doctype html><html><head><meta charset="utf-8"><style>{ns["CSS"]}{EXTRA}{chr(10).join(css_parts)}</style></head><body>
<div class="stars"></div>
<div class="brand"><img src="data:image/png;base64,{logo}">Farol</div>
<div class="tag">Illustration · Ilustração</div>
{"".join(scenes_html)}
<div id="hlbox"></div><div id="offb"></div><div id="pop"></div>{CURSOR}
<div id="capx"><h1 id="cen"></h1><h2 id="cpt"></h2></div>
<script>const SCENES = {json.dumps(js_scenes)}; const TOTAL = {TOTAL};</script>
<script src="youtube.js"></script>
</body></html>"""
    open(os.path.join(OUT, name + ".html"), "w", encoding="utf-8").write(html)
    open(os.path.join(OUT, name + "_script.txt"), "w", encoding="utf-8").write("\n\n".join(sc[1] for sc in SCENES) + "\n")
    print(f"{name}.html ok — {len(SCENES)} cenas, {TOTAL:.1f} s")


if __name__ == "__main__":
    render("modern", SCENES, LAYERS, ACTS, starts, durs, TOTAL)
