"""Gera youtube.html: vídeo do YouTube (~2 a 3 min, narrado em inglês) com a Central do Farol (3.35), em 12 cenas.
Cada cena mostra uma tela grande da Central (os mesmos desenhos das imagens do CurseForge, de make_pages.py), com
cursor, cliques, destaques e o selo "desligado por padrão" onde a função precisa ser ligada pelo jogador.
A duração de cada cena vem de youtube_timing.json (gerado por youtube_audio.py a partir do áudio) ou, sem ele, de
uma estimativa. Ilustração (não é gravação do jogo), nomes genéricos, nada da Blizzard.
Uso: python3 assets/video/youtube.py  →  PAGE=youtube.html node assets/video/record.js video saida.mp4
(as legendas .srt em inglês e português saem de youtube_audio.py subs)"""
import json, os, re
OUT = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(OUT, "..", ".."))
MP = os.path.join(REPO, "assets/curseforge/make_pages.py")
src = open(MP, encoding="utf-8").read()
src = src.replace('open(os.path.join(OUT, name + ".html"), "w", encoding="utf-8").write(html)', 'PAGES[name] = (stage, extra)')
src = src.replace('print("pages ok")', '')
ns = {"__file__": MP, "PAGES": {}}
exec(compile(src, "make_pages", "exec"), ns)

# Narração de cada cena (o texto enviado ao gerador de voz) e a legenda curta da tela (EN/PT).
SCENES = [
    ("intro", "Meet Farol: a free info bar and hub for WoW Forever. Here is a quick tour of the hub.",
     "Farol — info bar and hub for WoW Forever", "Farol — barra de informações e Central para o WoW Forever"),
    ("off", "First, something important. Almost everything in Farol starts turned off, and you decide what to turn on. Right-click the bar, tick the items you want, and they show up right away.",
     "Almost everything starts OFF — you choose what to turn on", "Quase tudo vem DESLIGADO — você escolhe o que ligar"),
    ("open", "Open the hub with the minimap button, by right-clicking the bar, or by typing slash farol hub. The first time in each session, it opens on Home.",
     "Open the hub: minimap button, right-click the bar, or /farol hub", "Abra a Central: botão do minimapa, clique direito na barra ou /farol central"),
    ("home", "Home sums up your session: gold and experience per hour, your goals with a time estimate, the dungeon you are in, the quests ready to turn in, your tasks, your gear, and your reminders.",
     "Home: your session, goals, the current run, quests and reminders", "Início: sua sessão, metas, a masmorra atual, missões e lembretes"),
    ("chars", "Professions shows how far you are from your training limit. Characters shows the gold, rested experience and saved instances of all your characters.",
     "Professions and all your characters", "Profissões e todos os seus personagens"),
    ("goals", "Set gold, level and farm goals, and see how long they will take at your current pace. Completed quests keeps a record of the quests you turn in, but the record is off until you turn it on.",
     "Goals and completed quests — the record is OFF until you turn it on", "Metas e missões concluídas — o registro vem DESLIGADO"),
    ("tasks", "Keep daily and weekly tasks that reset on their own, write notes, and list the items you are saving for later, with a reason and a reminder.",
     "Tasks, notes and kept items", "Tarefas, anotações e itens guardados"),
    ("combat", "Dungeons logs every run: time, experience, gold, loot and deaths. New in this version is the combat log. Turn it on, and it keeps your last fifty fights, with your abilities in the color of their school, and who hit you. Hover an ability to see the game's own description.",
     "Dungeons and the NEW combat log — OFF until you turn it on", "Masmorras e o NOVO registro de combate — DESLIGADO até você ligar"),
    ("loot", "Loot lists what you picked up, with filters. Alarms ring at local or server time, and the warnings history shows what Farol told you, day by day.",
     "Loot, alarms and warnings", "Saques, alarmes e avisos"),
    ("settings", "In Settings, choose the bar items and the warnings you want. Packs turn on a group in one click, and you can always undo. Most warnings start off too.",
     "Settings: tick the bar items and warnings you want", "Configurações: marque os itens da barra e os avisos que quiser"),
    ("size", "Drag the corner to make the hub bigger or smaller, and it shrinks on its own on small screens. Prefer the classic look? Click Simple style, and each window opens on its own again.",
     "Resize the hub, or go back to the simple style", "Mude o tamanho da Central ou volte ao estilo simples"),
    ("outro", "Farol only reads and shows. There is no automation, and it never sends anything. It is free, open source, and in English and Portuguese. Get it on CurseForge, and thanks for watching!",
     "Free · open source · only reads and shows — on CurseForge", "Grátis · código aberto · só lê e mostra — no CurseForge"),
]
# Narração traduzida (legenda em português do YouTube): uma frase para cada frase da narração em inglês.
NARRATION_PT = {
    "intro": "Conheça o Farol: uma barra de informações e uma Central gratuitas para o WoW Forever. Vamos dar uma volta rápida pela Central.",
    "off": "Antes, algo importante. Quase tudo no Farol vem desligado, e você decide o que ligar. Clique com o botão direito na barra, marque os itens que quiser, e eles aparecem na hora.",
    "open": "Abra a Central pelo botão do minimapa, com o clique direito na barra, ou digitando /farol central. Na primeira vez de cada sessão, ela abre na Início.",
    "home": "A Início resume a sua sessão: ouro e experiência por hora, suas metas com estimativa de tempo, a masmorra em que você está, as missões prontas para entregar, suas tarefas, seu equipamento e seus lembretes.",
    "chars": "Profissões mostra quanto falta para o limite do seu treinamento. Personagens mostra o ouro, o descanso e as instâncias salvas de todos os seus personagens.",
    "goals": "Defina metas de ouro, de nível e de farm, e veja quanto tempo elas vão levar no seu ritmo atual. Missões concluídas guarda as missões que você entrega, mas o registro vem desligado até você ligar.",
    "tasks": "Tenha tarefas diárias e semanais que zeram sozinhas, escreva anotações e liste os itens que está guardando para depois, com motivo e lembrete.",
    "combat": "Masmorras registra cada corrida: tempo, experiência, ouro, saques e mortes. A novidade desta versão é o registro de combate. Ligue, e ele guarda as suas cinquenta últimas lutas, com as suas habilidades na cor da escola delas, e quem te acertou. Passe o mouse numa habilidade para ver a descrição do próprio jogo.",
    "loot": "Saques lista o que você pegou, com filtros. Os alarmes tocam na hora local ou do servidor, e o histórico de avisos mostra o que o Farol te avisou, dia a dia.",
    "settings": "Em Configurações, escolha os itens da barra e os avisos que quiser. Os pacotes ligam um grupo com um clique, e dá sempre para desfazer. A maioria dos avisos também vem desligada.",
    "size": "Arraste o canto para aumentar ou diminuir a Central, e ela diminui sozinha em telas pequenas. Prefere o visual clássico? Clique em Estilo simples, e cada janela volta a abrir sozinha.",
    "outro": "O Farol só lê e mostra. Não há automação, e ele nunca envia nada. É grátis, de código aberto, e está em inglês e português. Baixe no CurseForge, e obrigado por assistir!",
}
# Tempo mínimo de cada cena (a animação precisa disso), em segundos.
MIN_DUR = {"intro": 6, "off": 10, "open": 8, "home": 12, "chars": 9, "goals": 11, "tasks": 9, "combat": 15, "loot": 9,
           "settings": 10, "size": 9, "outro": 9}

timing_path = os.path.join(OUT, "youtube_timing.json")
if os.path.exists(timing_path) and len(json.load(open(timing_path))["durations"]) == len(SCENES):
    timing = json.load(open(timing_path))
    durs = timing["durations"]
else:  # estimativa: ~2,5 palavras por segundo + respiro
    durs = [round(max(MIN_DUR[k], len(text.split()) / 2.5 + 2), 2) for k, text, _, _ in SCENES]
starts, t = [], 0.0
for d in durs:
    starts.append(round(t, 2)); t += d
TOTAL = round(t, 2)

# Telas da Central (as mesmas de make_pages.py), cada uma com o CSS da imagem de onde vem.
navs = ns["navs"]
if not any(n == "Combat" for _, n, _ in navs):
    navs = navs[:9] + [("⚔️", "Combat", 0)] + navs[9:]
ns["navs"] = navs
PAGES = ns["PAGES"]
def css_of(page): return PAGES[page][1]
home_main = re.search(r'(<div class="hmain".*?)<div class="hfoot"', ns["hub_html"], re.S).group(1)
def hub(active, main, page, scale=.98, grip=False, css=""):
    h = ns["hub_small"](active, main, scale=scale).replace("v3.29", "v3.35")
    if grip: h = h[:-12] + '<span class="grip">◢</span>' + h[-12:]
    return h, css_of(page) + css
H20, H21, H22 = "farol-20-hub-detailed-style", "farol-21-hub-professions-characters", "farol-22-hub-tasks-notes-kept"
H23, H24, H25, H27 = "farol-23-hub-goals-quests-dungeons", "farol-24-hub-loot-alarms-warnings", "farol-25-hub-settings", "farol-27-combat-log"
menu_stage, menu_css = PAGES["farol-03-options-menu-bar-order"]
menu_only = re.search(r'(<div class="win menu3".*?)<div class="win"', menu_stage, re.S)
menu_html = menu_only.group(1) if menu_only else menu_stage
bar_stage, bar_css = PAGES["farol-01-overview-info-bar"]

logo = ns["logo"]
HOME_CSS = ".hub{height:612px!important}"  # a Início tem mais cartões que as outras telas
HERO = (f'<div class="hero"><img src="data:image/png;base64,{logo}"><div><h1>Farol</h1><h2>Info bar · Farol hub · Combat log</h2>'
        '<h3>Free & open source · Unofficial · EN / PT-BR</h3></div></div>')
OUTRO = (f'<div class="hero"><img src="data:image/png;base64,{logo}"><div><h1>Farol</h1><h2>Only reads and shows · never sends anything</h2>'
         '<h3>Free & open source · curseforge.com/wow/addons/farol</h3></div></div>')

# Camadas de cada cena: [(quando entra, fração da cena), html, css]. Ações (fração da cena):
#   hl = destacar o elemento com esse texto ("$seletor" = CSS), up = subir até o quadro; click = o cursor vai e clica
#   (e marca a caixinha, se for uma); badge = selo no alto; pop = cartão por cima (at = [x, y]).
LAYERS = {
    "intro": [(0, HERO, ""), (0.35, f'<div class="scaled s85">{ns["hbar"]()}</div>', "")],
    "off": [(0, f'<div class="scaled s120">{menu_html}</div>', menu_css)],
    "open": [(0, *hub("Home", home_main, H20, .8, css=HOME_CSS))],
    "home": [(0, *hub("Home", home_main, H20, .8, css=HOME_CSS))],
    "chars": [(0, *hub("Professions", ns["profs_main"], H21)), (0.5, *hub("Characters", ns["chars_main"], H21))],
    "goals": [(0, *hub("Goals", ns["goals_main"], H23)), (0.5, *hub("Quests", ns["quests_main"], H23))],
    "tasks": [(0, *hub("Tasks", ns["tasks_main"], H22)), (0.36, *hub("Notes", ns["notes_main"], H22)), (0.68, *hub("Kept items", ns["keep_main"], H22))],
    "combat": [(0, *hub("Dungeons", ns["runs_main"], H23)), (0.3, *hub("Combat", ns["cb_main"], H27))],
    "loot": [(0, *hub("Loot", ns["loot_main"], H24)), (0.36, *hub("Alarms", ns["alarms_main"], H24)), (0.68, *hub("Warnings", ns["warn_main"], H24))],
    "settings": [(0, *hub("Settings", ns["set_bar"], H25)), (0.55, *hub("Settings", ns["set_warn"], H25))],
    "size": [(0, *hub("Warnings", ns["warn_main"], H24, grip=True))],
    "outro": [(0, OUTRO, "")],
}
OFF_BADGE = "OFF by default — you turn it on · DESLIGADO por padrão — você liga"
POP_QD = ('<div class="popc"><b>Completed quests</b><span class="dim">The record is off. Turn it on to keep the quests you turn in.</span>'
          '<span class="btn" id="pbq">Turn on record</span></div>')
POP_CB = ('<div class="popc"><b>Combat log is off</b><span class="dim">Turn it on to keep your last 50 fights.</span>'
          '<span class="btn" id="pbc">Turn on</span></div>')
POP_TIP = ('<div class="tip" style="width:300px"><b style="color:#fff">Quick Strike</b><br><span class="dim">Instant · melee range</span><br>'
           'A quick strike that causes 3 damage in addition to your normal weapon damage. Awards 1 combo point.</div>')
ACTS = {
    "intro": [],
    "off": [{"f": .05, "d": .9, "badge": OFF_BADGE}, {"f": .45, "click": "Session gold"}, {"f": .6, "click": "Memory"},
            {"f": .75, "click": "Speed"}],
    "open": [{"f": .05, "d": .9, "badge": "Minimap button · right-click the bar · /farol hub"}, {"f": .55, "hl": "Home", "up": ".hnav", "d": .4}],
    "home": [{"f": .08, "hl": "This session", "up": ".hcard", "d": .14}, {"f": .24, "hl": "Gold 500g", "up": ".hcard", "d": .12},
             {"f": .38, "hl": "Old Crypt", "up": ".hcard", "d": .12}, {"f": .52, "hl": "Ready to turn in", "up": ".hcard", "d": .12},
             {"f": .65, "hl": "Daily 2/3", "up": ".hcard", "d": .1}, {"f": .76, "hl": "Durability", "up": ".hcard", "d": .1},
             {"f": .87, "hl": "Pending notes", "up": ".hcard", "d": .12}],
    "chars": [{"f": .08, "hl": "First Aid", "up": ".hcard", "d": .35}, {"f": .47, "click": "Characters", "up": ".hnav"}],
    "goals": [{"f": .06, "hl": "You have", "up": ".hpan", "d": .3}, {"f": .47, "click": "Quests", "up": ".hnav"},
              {"f": .6, "d": .4, "badge": OFF_BADGE}, {"f": .62, "d": .36, "pop": POP_QD, "at": [560, 230]}, {"f": .82, "click": "$#pbq"}],
    "tasks": [{"f": .1, "hl": "Fishing daily", "up": ".hpan", "d": .2}, {"f": .33, "click": "Notes", "up": ".hnav"},
              {"f": .65, "click": "Kept items", "up": ".hnav"}],
    "combat": [{"f": .06, "hl": "Sunken", "up": ".hpan", "d": .18}, {"f": .27, "click": "Combat", "up": ".hnav"},
               {"f": .31, "d": .3, "badge": OFF_BADGE}, {"f": .32, "d": .2, "pop": POP_CB, "at": [560, 240]}, {"f": .48, "click": "$#pbc"},
               {"f": .56, "hl": "Positive", "up": ".hpan", "d": .14}, {"f": .7, "hl": "Negative", "up": ".hpan", "d": .1},
               {"f": .82, "click": "Quick Strike"}, {"f": .83, "d": .17, "pop": POP_TIP, "at": [700, 300]}],
    "loot": [{"f": .08, "hl": "Recent loot", "up": ".hpan", "d": .22}, {"f": .33, "click": "Alarms", "up": ".hnav"},
             {"f": .65, "click": "Warnings", "up": ".hnav"}],
    "settings": [{"f": .05, "d": .9, "badge": "Tick what you want · Marque o que quiser"}, {"f": .22, "click": "Session gold"},
                 {"f": .32, "click": "Reputation"}, {"f": .42, "hl": "Packs", "up": ".hpan", "d": .1}, {"f": .52, "click": "Warnings", "up": ".seg span"},
                 {"f": .72, "hl": "Character", "up": ".hpan", "d": .2}],
    "size": [{"f": .08, "click": "$.grip"}, {"f": .1, "zoom": 1.03, "d": .35}, {"f": .62, "hl": "Simple style", "d": .3}],
    "outro": [],
}

def scope(css, sid):
    # Prende o CSS de cada tela à sua cena (as imagens usam nomes de classe iguais com regras diferentes).
    out = []
    for rule in css.split("}"):
        if "{" not in rule: continue
        sel, body = rule.split("{", 1)
        sels = ",".join(f"#{sid} {s.strip()}" for s in sel.split(",") if s.strip())
        out.append(f"{sels}{{{body}}}")
    return "\n".join(out)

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

EXTRA = """
.scene{position:absolute;inset:0;opacity:0;visibility:hidden}
.layer{position:absolute;left:0;right:0;top:48px;bottom:118px;display:flex;align-items:center;justify-content:center;opacity:0}
.scaled{transform:scale(1);transform-origin:center}.scaled.s120{transform:scale(1.1) translateY(14px)}.scaled.s85{transform:scale(.86)}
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
.popc{display:flex;flex-direction:column;gap:8px;width:330px;background:linear-gradient(#1c170f,#100d09);border:2px solid #c9a24a;border-radius:8px;
 padding:14px 16px;box-shadow:0 0 0 2px #000,0 14px 40px #000c;font-size:14px}.popc b{color:#ffd75a;font:bold 17px 'DejaVu Serif',serif}
.popc .btn{align-self:flex-start}
#cursor{position:absolute;width:26px;height:34px;z-index:60;pointer-events:none;opacity:0}
#ring{position:absolute;width:46px;height:46px;margin:-23px 0 0 -23px;border-radius:50%;border:3px solid #ffd75a;z-index:59;pointer-events:none;opacity:0}
"""
CURSOR = ('<svg id="cursor" viewBox="0 0 26 34"><path d="M2 2 L2 28 L9 21 L14 32 L19 30 L14 19 L23 19 Z" fill="#fff" stroke="#000" stroke-width="2"/></svg>'
          '<div id="ring"></div>')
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
open(os.path.join(OUT, "youtube.html"), "w", encoding="utf-8").write(html)
open(os.path.join(OUT, "youtube_script.txt"), "w", encoding="utf-8").write("\n\n".join(sc[1] for sc in SCENES) + "\n")
print(f"youtube.html ok — {len(SCENES)} cenas, {TOTAL:.1f} s")
