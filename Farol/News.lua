--[[
  Farol — Novidades (3.89)

  Página "Novidades" da Central (fora da lateral, como a de Comandos) e a faixa na Início depois de atualizar.
  /farol novidades        abre a página (janelas soltas: as 5 mais recentes no chat)
  /farol novidades tudo   a lista completa no chat
  A ordem é a de ns.NEWS (Core). Novidade nova: a chave no fim do NEWS, uma entrada em News.INFO (versão e o que o botão
  faz) e o nome e a frase em TEXT — as que têm "f" usam o nome e a frase da página Funções.
  Nada liga sozinho: só o botão que o jogador clicar, pelo caminho do próprio módulo.
]]

local _, ns = ...

local News = {}
ns.News = News

local STRINGS = {
    pt = {
        hub_news      = "Novidades",
        hub_help_news = "O que mudou no Farol, do mais novo ao mais antigo. Nada liga sozinho: só o que você clicar em Ligar.",
        hub_st_news   = "%d no total",
        hub_st_news_new = "%d novas para você · %d no total", hub_st_news_new_1 = "%d nova para você · %d no total",
        nw_strip      = "%d novidades no Farol", nw_strip_1 = "%d novidade no Farol",
        nw_see        = "Ver novidades",
        nw_dismiss    = "Dispensar",
        nw_btn_tip    = "O que mudou no Farol, do mais novo ao mais antigo",
        nw_head_new   = "NOVAS PARA VOCÊ",
        nw_head_old   = "ANTERIORES",
        nw_turn_on    = "Ligar",
        nw_look       = "Ver",
        nw_on         = "ligada",
        nw_works      = "já funciona",
        nw_newer      = "< Mais novas",
        nw_older      = "Mais antigas >",
        nw_foot       = "Nada liga sozinho: só o que você clicar.",
        nw_chat       = "%d novidades desde a sua última versão. Veja na Início da Central ou com /farol novidades.",
        nw_chat_1     = "%d novidade desde a sua última versão. Veja na Início da Central ou com /farol novidades.",
        nw_chat_last  = "novidades mais recentes (a maioria vem desligada — ative no menu: clique direito na barra):",
        nw_chat_more  = "  Todas: /farol novidades tudo",
        news_page     = "página Novidades na Central: o que mudou em cada versão, com o botão para ligar ou ver; aparece na Início depois de atualizar (/farol novidades)",
    },
    en = {
        hub_news      = "What's new",
        hub_help_news = "What changed in Farol, newest first. Nothing turns on by itself: only what you click Turn on for.",
        hub_st_news   = "%d in total",
        hub_st_news_new = "%d new for you · %d in total", hub_st_news_new_1 = "%d new for you · %d in total",
        nw_strip      = "%d new things in Farol", nw_strip_1 = "%d new thing in Farol",
        nw_see        = "See what's new",
        nw_dismiss    = "Dismiss",
        nw_btn_tip    = "What changed in Farol, newest first",
        nw_head_new   = "NEW FOR YOU",
        nw_head_old   = "EARLIER",
        nw_turn_on    = "Turn on",
        nw_look       = "See",
        nw_on         = "on",
        nw_works      = "already works",
        nw_newer      = "< Newer",
        nw_older      = "Older >",
        nw_foot       = "Nothing turns on by itself: only what you click.",
        nw_chat       = "%d new things since your last version. See them on the hub's Home or with /farol news.",
        nw_chat_1     = "%d new thing since your last version. See it on the hub's Home or with /farol news.",
        nw_chat_last  = "latest news (most are off by default — turn them on in the menu: right-click the bar):",
        nw_chat_more  = "  All of them: /farol news all",
        news_page     = "What's new page in the hub: what changed in each version, with the button to turn it on or see it; it shows on Home after an update (/farol news)",
    },
}

-- { nome PT, frase PT, nome EN, frase EN } (a chave é a do NEWS sem o "news_").
local TEXT = {
    rep = { "Reputação na barra", "A facção que você acompanha e quanto falta para o próximo nível.",
        "Reputation on the bar", "The faction you watch and how much is left to the next standing." },
    reset = { "Contagem dos resets", "Na barra: quanto falta para o reset do dia e o da semana.",
        "Reset countdown", "On the bar: how long until the daily and the weekly reset." },
    lootdates = { "Datas nos saques", "A janela de últimos saques diz quando você pegou cada item.",
        "Dates in the loot window", "The latest loot window says when you got each item." },
    breaks = { "Lembretes de pausa e de água", "Um aviso de tempos em tempos para descansar e beber água.",
        "Break and water reminders", "A reminder every so often to rest and drink water." },
    remind = { "Lembrar depois", "Num aviso, escolha quando ele volta: de 2 a 30 minutos.",
        "Remind me later", "On a warning, choose when it comes back: 2 to 30 minutes." },
    prof = { "Profissões na barra", "O nível das suas profissões e quando é hora de ir ao instrutor.",
        "Professions on the bar", "Your profession levels and when it is time to see a trainer." },
    junk = { "Valor do lixo", "Na barra: por quanto o comerciante compra o lixo das suas bolsas.",
        "Junk value", "On the bar: what a vendor pays for the junk in your bags." },
    alts = { "Ouro de todos os personagens", "A soma do ouro da conta e quanto cada personagem tem.",
        "Gold of all your characters", "The account's total gold and how much each character has." },
    rested = { "Descanso dos personagens", "Uma estimativa do XP descansado de quem está deslogado.",
        "Rested XP of your characters", "An estimate of the rested XP of those logged out." },
    locks = { "Instâncias salvas", "Em quais instâncias cada personagem está salvo e até quando.",
        "Saved instances", "Which instances each character is saved to and until when." },
    tooltip = { "Tooltip por item", "Passar o mouse na barra mostra só os dados daquele item.",
        "Tooltip per item", "Hovering the bar shows only that item's data." },
    supply = { "Munição e reagentes", "Um aviso quando estão acabando, com os limites que você escolhe.",
        "Ammo and reagents", "A warning when they run low, with limits you choose." },
    bars = { "Até 3 barras", "Cada barra com os seus itens, o seu lugar e a sua aparência.",
        "Up to 3 bars", "Each bar with its own items, place and appearance." },
    profiles = { "Perfil por personagem", "Barras só deste personagem ou iguais em toda a conta.",
        "Profile per character", "Bars just for this character or the same on the whole account." },
    tasks = { "Tarefas do dia e da semana", "Sua lista de tarefas, que zera sozinha no reset.",
        "Daily and weekly tasks", "Your task list, which resets on its own." },
    menu = { "Menu em abas", "As opções separadas por assunto, com o clique direito na barra.",
        "Tabbed menu", "The options split by subject, with a right-click on the bar." },
    goals = { "Metas de ouro e de nível", "Quanto falta e uma estimativa de tempo pelo seu ritmo.",
        "Gold and level goals", "How much is left and a time estimate from your pace." },
    runs = { "Masmorras e raides", "O registro das suas corridas, com um resumo quando você sai.",
        "Dungeons and raids", "The log of your runs, with a summary when you leave." },
    minimap = { "Botão no minimapa", "Clique abre o Farol; clique direito mostra ou esconde as barras.",
        "Minimap button", "Click opens Farol; right-click shows or hides the bars." },
    farm = { "Metas de farm", "Quantos itens juntar, o ritmo por hora e uma estimativa.",
        "Farm goals", "How many items to gather, the pace per hour and an estimate." },
    quests = { "Diário de missões na barra", "Quantas missões cabem e quais já estão prontas para entregar.",
        "Quest log on the bar", "How many quests fit and which are ready to turn in." },
    hearth = { "Pedra de Regresso na barra", "Onde ela está vinculada e quanto falta da recarga.",
        "Hearthstone on the bar", "Where it is bound and how long until it is ready." },
    packs = { "Pacotes prontos", "Básico, Upando, Ouro e farm ou Masmorras: a barra montada num clique.",
        "Presets", "Basic, Leveling, Gold and farm or Dungeons: the bar set up in one click." },
    qdone = { "Missões concluídas", "Guarda as missões que você entrega, com busca pelo nome.",
        "Completed quests", "Keeps the quests you turn in, with a search by name." },
    qdone_old = { "Missões de antes do registro", "Mostra também as missões antigas, pelo número.",
        "Quests from before recording", "Also shows the earlier quests, by number." },
    qdone_link = { "Link da missão", "Clique numa missão concluída para copiar o link dela no Wowhead.",
        "Quest link", "Click a completed quest to copy its Wowhead link." },
    qdone_names = { "Nomes das missões antigas", "O Farol aprende os nomes conforme você vê as missões no jogo.",
        "Names of earlier quests", "Farol learns the names as you see the quests in the game." },
    diag = { "Diagnóstico", "/farol diagnostico mostra no seu chat como o jogo respondeu ao Farol.",
        "Diagnostics", "/farol diag shows in your chat how the game answered Farol." },
    chat = { "Janela de chat do Farol", "Escolha em qual aba do chat o Farol escreve.",
        "Farol's chat window", "Choose which chat tab Farol writes to." },
    notes = { "Bloco de notas", "Até 10 anotações da conta, com caixinha de concluída.",
        "Notepad", "Up to 10 account notes, with a done checkbox." },
    questvalue = { "Valor das missões prontas", "Quanto XP e ouro elas dão e se entregar todas sobe de nível.",
        "Value of the ready quests", "How much XP and gold they give and if turning them in levels you up." },
    notesbutton = { "Botão das anotações", "Ao lado da barra; ligue na janela Aparência.",
        "Notes button", "Next to the bar; turn it on in the Appearance window." },
    keep = { "Itens guardados", "Marque itens para usar mais tarde, com o motivo e um lembrete.",
        "Kept items", "Mark items to use later, with a reason and a reminder." },
    hub = { "Central do Farol", "Todas as telas do Farol num painel só, com a Início em cartões.",
        "Farol hub", "Every Farol screen in one panel, with Home in cards." },
    start = { "Página Funções", "O que vem desligado, para você ligar com um clique.",
        "Features page", "What starts off, for you to turn on with one click." },
    forget = { "Esquecer personagem", "Tira do Farol um personagem que você excluiu, com Desfazer.",
        "Forget a character", "Removes from Farol a character you deleted, with Undo." },
    where = { "Onde está o item", "Procure nas bolsas, no banco e no que cada personagem veste.",
        "Where is the item", "Search the bags, bank and equipped gear of every character." },
    search = { "Busca na Central", "A caixa no topo procura em todo o Farol e leva ao lugar.",
        "Hub search", "The box at the top searches all of Farol and takes you there." },
    hubside = { "Lateral que recolhe", "A seta embaixo do menu deixa só os ícones.",
        "Side bar that collapses", "The arrow under the menu leaves only the icons." },
    hubgroups = { "Lateral em grupos", "Personagens, Progresso, Itens e Dia a dia.",
        "Side bar in groups", "Characters, Progress, Items and Day to day." },
    hubbuttons = { "Botões mais claros", "Interruptor dourado para ligar; o que apaga tem cor de alerta.",
        "Clearer buttons", "A gold switch to turn things on; what deletes has the alert color." },
    hubhead = { "Cabeçalho das telas", "Nome, estado e o interruptor sempre no mesmo lugar.",
        "Screen headers", "Name, state and the switch always in the same place." },
    settings = { "Configurações mais amigáveis", "Abas com ícone e quantos itens estão ligados em cada cartão.",
        "Friendlier settings", "Tabs with icons and how many items are on in each card." },
    warntab = { "Aba Avisos mais amigável", "Escolha rápida e limites que se leem como uma frase.",
        "Friendlier Warnings tab", "A quick choice and limits that read as a sentence." },
    toolstab = { "Ferramentas em grupos", "Hoje todas as ferramentas ficam na lateral da Central.",
        "Tools in groups", "Today all the tools are in the hub's side bar." },
    gentab = { "Aba Geral por assunto", "Cada botão diz o que faz antes de você clicar.",
        "General tab by subject", "Each button says what it does before you click." },
    newlook = { "Central moderna", "Cantos arredondados, ícones novos e telas que usam o espaço da janela.",
        "Modern hub", "Rounded corners, new icons and screens that use the window's space." },
    newlook_all = { "Central moderna em todas as telas", "Quadros, botões, interruptores e caixas no mesmo visual.",
        "Modern hub on every screen", "Panels, buttons, switches and boxes in the same look." },
    crafting = { "Do que preciso para fabricar", "Os materiais de cada receita, quanto você tem e o que falta.",
        "What I need to craft", "Each recipe's materials, how many you have and what is missing." },
    measure = { "Medir o peso do Farol", "/farol diagnostico medir observa por 1 minuto e diz se está leve.",
        "Measure how heavy Farol is", "/farol diag measure watches for 1 minute and says if it is light." },
    shop = { "Lista de compras", "O que os seus planos e metas pedem, numa lista só.",
        "Shopping list", "What your plans and goals need, in one list." },
    share = { "Copiar configurações", "Leve barras, avisos e alarmes para outro computador com um código.",
        "Copy settings", "Take bars, warnings and alarms to another computer with a code." },
    easy = { "Lateral mais curta", "O que está desligado espera em \"+ Mais funções\"; o \"?\" explica cada tela.",
        "Shorter side bar", "What is off waits in \"+ More features\"; the \"?\" explains each screen." },
    home = { "Início do seu jeito", "Editar Início esconde cartões e muda a ordem deles.",
        "Home your way", "Edit Home hides cards and changes their order." },
    homeall = { "Todos os cartões na Início", "Ligue e mude de lugar também os cartões opcionais.",
        "Every card on Home", "Turn on and move the optional cards too." },
    help = { "Ajuda curta e Comandos", "Os comandos por assunto e uma sugestão quando você erra o nome.",
        "Short help and Commands", "The commands by subject and a hint when you mistype one." },
    focus = { "O que você quer do Farol?", "Escolha um objetivo e veja o que será ligado antes de confirmar.",
        "What do you want from Farol?", "Choose a goal and see what will be turned on before you confirm." },
    mybar = { "Sua barra", "Só os itens da sua barra, com setas para a ordem e Adicionar item.",
        "Your bar", "Only the items on your bar, with arrows for the order and Add item." },
    mywarn = { "Seus avisos", "Só os avisos ligados, com um exemplo de cada um.",
        "Your warnings", "Only the warnings that are on, with an example of each." },
    barclick = { "A barra leva ao lugar", "Clique num item da barra para abrir a tela dele.",
        "The bar takes you there", "Click an item on the bar to open its screen." },
    mysettings = { "Geral por assunto", "Cada opção com a sua explicação sempre à vista.",
        "General by subject", "Each option with its explanation always in view." },
    families = { "Telas irmãs juntas", "Profissões, Tarefas e Ouro e progresso agora têm abas.",
        "Sister screens together", "Professions, Tasks and Gold and progress now have tabs." },
    subjects = { "Funções por assunto", "O que cada função faz e onde ela aparece.",
        "Features by subject", "What each feature does and where it appears." },
    shorttip = { "Tooltip mais curto", "O essencial do item; segure Shift para a explicação.",
        "Shorter tooltip", "The essentials of the item; hold Shift for the explanation." },
    warncards = { "Avisos com uma linha por item", "Mais fáceis de ler, no mesmo visual das telas.",
        "Warnings with one line per item", "Easier to read, in the same look as the screens." },
    polish = { "Acabamento", "Aparência em cartões, itens raros mais legíveis e avisos agrupados.",
        "Polish", "Appearance in cards, easier to read rare items and grouped warnings." },
    sheet = { "Ficha do personagem", "Clique num personagem e veja tudo dele numa tela só.",
        "Character sheet", "Click a character and see everything about it on one screen." },
    itemsheet = { "Ficha do item", "Clique num item e veja tudo sobre ele numa tela só.",
        "Item sheet", "Click an item and see everything about it on one screen." },
    back = { "Botão Voltar", "Diz para onde volta e lembra os últimos 10 passos.",
        "Back button", "Says where it goes back to and remembers the last 10 steps." },
    names = { "Nomes que abrem a ficha", "Nome com uma linha embaixo abre a ficha do item ou do personagem.",
        "Names that open the sheet", "A name with a line under it opens the item or character sheet." },
    keys = { "Teclas da Central e da Busca", "Abra a Central ou a Busca com a tecla que você escolher.",
        "Keys for the hub and the search", "Open the hub or the search with a key you choose." },
    page = { "Página Novidades", "O que mudou em cada versão, com o botão para ligar ou ver.",
        "What's new page", "What changed in each version, with the button to turn it on or see it." },
}
for key, t in pairs(TEXT) do
    STRINGS.pt["nw_" .. key .. "_t"], STRINGS.pt["nw_" .. key .. "_d"] = t[1], t[2]
    STRINGS.en["nw_" .. key .. "_t"], STRINGS.en["nw_" .. key .. "_d"] = t[3], t[4]
end
for lang, strings in pairs(STRINGS) do
    for key, text in pairs(strings) do ns.STRINGS[lang][key] = text end
end

local T, TN, Print = ns.T, ns.TN, ns.Print
local function DB() return ns.GetDB and ns.GetDB() or nil end

-- v = versão; f = função da página Funções (Ligar/Abrir); go = seção da Central; item = item da barra; warn = aviso; tab =
-- aba das Configurações; opt = opção que vem ligada (se o jogador desligou, "Ver" leva às Configurações); look = Central
-- moderna. Sem nada disso: "já funciona".
News.INFO = {
    rep = { v = "2.15", item = "rep" }, reset = { v = "2.16", item = "reset" }, lootdates = { v = "2.17", go = "loot" },
    summary = { v = "2.18", f = "summary" }, breaks = { v = "2.19", f = "pause" }, remind = { v = "2.19" },
    prof = { v = "2.20", item = "prof" }, junk = { v = "2.21", item = "junk" }, alts = { v = "2.22", go = "chars" },
    rested = { v = "2.23", go = "chars" }, locks = { v = "2.25", go = "chars" }, tooltip = { v = "2.26" },
    supply = { v = "2.27", f = "supply" }, bars = { v = "3.1", tab = "bar" }, profiles = { v = "3.2", tab = "general" },
    tasks = { v = "3.3", go = "tasks" }, menu = { v = "3.4", tab = "bar" }, goals = { v = "3.5", go = "goals" },
    runs = { v = "3.6", go = "runs" }, minimap = { v = "3.7", tab = "general" }, farm = { v = "3.8", go = "goals" },
    quests = { v = "3.9", item = "quests" }, hearth = { v = "3.10", item = "hearth" }, packs = { v = "3.11", tab = "bar" },
    colors = { v = "3.12", f = "colorblind" }, qdone = { v = "3.14", f = "qrec" }, qdone_old = { v = "3.15", go = "quests" },
    qdone_link = { v = "3.16", go = "quests" }, qdone_names = { v = "3.17", go = "quests" }, diag = { v = "3.18" },
    sources = { v = "3.19", f = "sources" }, chat = { v = "3.20", tab = "general" }, notes = { v = "3.22", go = "notes" },
    questvalue = { v = "3.23", warn = "questValue" }, notesbutton = { v = "3.25", tab = "general" }, keep = { v = "3.26", go = "keep" },
    hub = { v = "3.27" }, combat = { v = "3.35", f = "combat" }, start = { v = "3.36", go = "start" }, forget = { v = "3.37", go = "chars" },
    timeline = { v = "3.38", f = "timeline" }, where = { v = "3.39", go = "where" }, search = { v = "3.40", opt = "hubSearch" },
    reputations = { v = "3.41", f = "reps" }, mail = { v = "3.42", f = "mail" }, recipes = { v = "3.43", f = "recipes" },
    hubside = { v = "3.44" }, hubgroups = { v = "3.45" }, hubbuttons = { v = "3.46" }, hubhead = { v = "3.47" },
    settings = { v = "3.48", tab = "bar" }, warntab = { v = "3.49", tab = "warnings" }, toolstab = { v = "3.50" },
    gentab = { v = "3.51", tab = "general" }, newlook = { v = "3.53", look = true }, newlook_all = { v = "3.54", look = true },
    crafting = { v = "3.58", f = "recipes" }, measure = { v = "3.60" }, week = { v = "3.61", f = "week" },
    shop = { v = "3.62", f = "recipes", go = "shop" }, who = { v = "3.63", f = "who" }, records = { v = "3.64", f = "records" },
    checklist = { v = "3.65", f = "checklist" }, trades = { v = "3.66", f = "trades" }, share = { v = "3.67", tab = "general" },
    spend = { v = "3.68", f = "spend" }, easy = { v = "3.69" }, home = { v = "3.70", go = "home" }, homeall = { v = "3.71", go = "home" },
    help = { v = "3.72", go = "cmds" }, focus = { v = "3.73", go = "start" }, mybar = { v = "3.74", tab = "bar" },
    mywarn = { v = "3.75", tab = "warnings" }, barclick = { v = "3.76", opt = "barClick" }, mysettings = { v = "3.77", tab = "general" },
    families = { v = "3.78", go = "profs" }, subjects = { v = "3.79", go = "start" }, shorttip = { v = "3.80" },
    warncards = { v = "3.81", tab = "warnings" }, polish = { v = "3.82" }, sheet = { v = "3.83", go = "chars" },
    itemsheet = { v = "3.84", go = "where" }, back = { v = "3.85" }, names = { v = "3.86" }, keys = { v = "3.87", tab = "general" },
    perf = { v = "3.88", f = "perf" }, page = { v = "3.89" },
}

local function Feature(id)
    for _, f in ipairs(id and ns.Start and ns.Start.FEATURES or {}) do if f.id == id then return f end end
end
local function Short(key) return (string.gsub(key, "^news_", "")) end

function News.Title(key)
    key = Short(key)
    if TEXT[key] then return T("nw_" .. key .. "_t"), T("nw_" .. key .. "_d") end
    local f = Feature((News.INFO[key] or {}).f)
    if f then return T("st_" .. f.id), ns.Start.Why(f.id) end
    return T("news_" .. key), ""
end

local FAROL = "Interface\\AddOns\\Farol\\Media\\Farol"
local GEAR = "Interface\\Icons\\INV_Misc_Gear_01"
function News.Icon(key)
    local info = News.INFO[Short(key)] or {}
    if info.go then
        for _, s in ipairs(ns.Hub and ns.Hub.SECTIONS or {}) do if s.key == info.go then return s.icon end end
    end
    local f = Feature(info.f)
    if f then return f.icon end
    if info.item and ns.ITEM_ICONS and ns.ITEM_ICONS[info.item] then return "Interface\\Icons\\" .. ns.ITEM_ICONS[info.item] end
    if info.tab or info.warn or info.opt then return GEAR end
    return FAROL
end

local function Section(key) return function() ns.Hub.Select(key) end end
local function Tab(tab)
    return function()
        ns.Hub.Select("settings")
        local window = _G.FarolOptions
        local set = window and window.detailControls
        if set and set.tab ~= tab and ns.OpenOptions then ns.OpenOptions(tab) end
    end
end

-- O que a linha oferece agora: texto, função do clique (nil = só o texto), é "Ligar"?
function News.Action(key)
    local info = News.INFO[Short(key)] or {}
    local db = DB() or {}
    if info.f then
        if not ns.Start.IsOn(info.f) then return T("nw_turn_on"), function() ns.Start.Toggle(info.f) end, true end
        local open = info.go or (Feature(info.f) or {}).open
        if open then return T("st_open"), Section(open) end
        return T("nw_on")
    elseif info.item then
        if db.items and db.items[info.item] then return T("nw_on") end
        return T("nw_turn_on"), function() ns.SetItemVisible(info.item, true); if ns.RefreshOptions then ns.RefreshOptions() end end, true
    elseif info.warn then
        if db.warnings and db.warnings[info.warn] then return T("nw_on") end
        return T("nw_turn_on"), function() ns.Warnings.SetEnabled(info.warn, true); if ns.RefreshOptions then ns.RefreshOptions() end end, true
    elseif info.look then
        if ns.Hub.New() then return T("nw_on") end
        return T("nw_turn_on"), function() ns.Hub.SetLook(true) end, true
    elseif info.opt and db[info.opt] ~= true then return T("nw_look"), Tab("general")
    elseif info.go then return T("nw_look"), Section(info.go)
    elseif info.tab then return T("nw_look"), Tab(info.tab) end
    return T("nw_works")
end

---------------------------------------------------------------------------
-- O que ainda não foi visto. db.newsFrom (salvo) = quantas novidades já eram conhecidas (-1 = nada esperando);
-- a página zera ao abrir, mas continua marcando as novas até o fim da sessão (from, só na memória).
---------------------------------------------------------------------------

local from
function News.CleanFrom(value)
    if type(value) ~= "number" or value ~= value or value < 0 or value >= #ns.NEWS then return -1 end
    return math.floor(value)
end
function News.Waiting()
    local db = DB()
    local start = db and News.CleanFrom(db.newsFrom) or -1
    return start >= 0 and #ns.NEWS - start or 0
end
function News.Fresh() return from and #ns.NEWS - from or 0 end

-- Depois de atualizar (Core): a faixa só existe com a Central. Atualizou de novo sem olhar = continua da mais antiga.
function News.Arrived(seen)
    local db = DB()
    if not (db and db.hub) then return end
    local old = News.CleanFrom(db.newsFrom)
    if old < 0 or seen < old then db.newsFrom = News.CleanFrom(seen) end
end

local function Seen()
    local db = DB()
    if News.Waiting() == 0 then return end
    from = News.CleanFrom(db.newsFrom)
    db.newsFrom = -1
    if ns.Hub and ns.Hub.HomeChanged then pcall(ns.Hub.HomeChanged) end -- a faixa da Início some
end
function News.Dismiss() Seen() end

function News.Count() return #ns.NEWS end
function News.HeadState()
    local n, total = News.Fresh(), News.Count()
    if n > 0 then return string.format(TN("hub_st_news_new", n), n, total) end
    return string.format(T("hub_st_news"), total)
end

---------------------------------------------------------------------------
-- Chat
---------------------------------------------------------------------------

News.CHAT = 5
function News.PrintList(all, first)
    local total = #ns.NEWS
    first = math.max(first or 1, all and 1 or total - News.CHAT + 1)
    Print(T(all and "news_title" or "nw_chat_last"))
    for i = first, total do Print("  • " .. ns.NewsLine(ns.NEWS[i])) end
    if not all then Print(T("nw_chat_more")) end
end

-- Uma vez depois de atualizar: com a Central, uma linha só; com janelas soltas, até 5 novidades.
function News.Announce(seen)
    local n, db = #ns.NEWS - seen, DB()
    if n <= 0 then return end
    if db and db.hub then
        News.Arrived(seen)
        Print(string.format(TN("nw_chat", n), n))
    else
        News.PrintList(false, seen + 1)
    end
end

local ALL = { tudo = true, todas = true, all = true }
function News.Command(rest)
    if ALL[string.lower(string.match(rest or "", "^%s*(%S*)") or "")] then return News.PrintList(true) end
    if ns.Hub and ns.Hub.Enabled() then return News.Open() end
    News.PrintList(false)
end

function News.Open()
    if not (ns.Hub and ns.Hub.Enabled()) then return end
    if not ns.Hub.Current() then ns.Hub.Open("home") end
    ns.Hub.Select("news")
end

---------------------------------------------------------------------------
-- Faixa na Início: devolve a altura que ela ocupa (0 = sem novidades).
---------------------------------------------------------------------------

News.STRIP_H, News.STRIP = 36, 46 -- a faixa e o lugar que ela ocupa
function News.StripHeight() return News.Waiting() > 0 and News.STRIP or 0 end

function News.LayoutStrip(home, w)
    local Kit = ns.Hub.Kit
    local n = News.Waiting()
    local s = home.farolNews
    if n == 0 then if s then s:Hide() end return 0 end
    if not s then
        s = Kit.Card(home, 0, 0, w, News.STRIP_H)
        s.title:Hide(); s.sub:Hide()
        s.text = s:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        s.text:SetPoint("LEFT", 12, 0); s.text:SetJustifyH("LEFT")
        s.dismiss = CreateFrame("Button", "FarolNewsDismiss", s, "UIPanelButtonTemplate")
        s.dismiss:SetSize(92, 22); s.dismiss:SetPoint("RIGHT", -8, 0)
        s.dismiss:SetScript("OnClick", News.Dismiss)
        s.see = CreateFrame("Button", "FarolNewsSee", s, "UIPanelButtonTemplate")
        s.see:SetSize(120, 22); s.see:SetPoint("RIGHT", s.dismiss, "LEFT", -8, 0)
        s.see:SetScript("OnClick", News.Open)
        home.farolNews = s
    end
    s:Show()
    s:SetWidth(w); s.farolW = w
    s.text:SetText(string.format(TN("nw_strip", n), n))
    s.see:SetText(T("nw_see")); s.dismiss:SetText(T("nw_dismiss"))
    Kit.Skin(s.see, "primary"); Kit.Skin(s.dismiss, "normal")
    return News.STRIP
end

---------------------------------------------------------------------------
-- Página
---------------------------------------------------------------------------

local W, H = 770, 538
local TOP, ROW_H, HEAD_H, FOOT_H, MAX_ROWS = 10, 46, 20, 36, 26
local page

function News.Build(p)
    page = p
    local Kit = ns.Hub.Kit
    p.at = 0 -- quantas foram puladas (só na sessão)
    p.card = Kit.Card(p, 0, 0, W, H - FOOT_H)
    p.card.title:Hide(); p.card.sub:Hide()
    p.heads = {}
    for i = 1, 2 do
        local h = p.card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        h:SetJustifyH("LEFT"); p.heads[i] = h
    end
    p.rows = {}
    for i = 1, MAX_ROWS do
        local row = {}
        row.icon = p.card:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(28, 28)
        row.name = p.card:CreateFontString(nil, "OVERLAY", "GameFontNormal"); row.name:SetJustifyH("LEFT")
        row.desc = p.card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); row.desc:SetJustifyH("LEFT")
        row.ver = ns.Dim(p.card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")); row.ver:SetJustifyH("RIGHT")
        row.state = p.card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); row.state:SetJustifyH("CENTER")
        row.button = CreateFrame("Button", "FarolNewsRow" .. i, p.card, "UIPanelButtonTemplate")
        row.button:SetSize(92, 22)
        row.button:SetScript("OnClick", function()
            local _, act = News.Action(row.key)
            if act then act() end
            if ns.Hub.Current() == "news" then News.Refresh(p) end
        end)
        p.rows[i] = row
    end
    local function Pager(name, step)
        local b = CreateFrame("Button", name, p, "UIPanelButtonTemplate")
        b:SetSize(130, 22)
        b:SetScript("OnClick", function() p.at = p.at + step * p.fit; News.Refresh(p) end)
        Kit.Skin(b, "normal")
        return b
    end
    p.newer, p.older = Pager("FarolNewsNewer", -1), Pager("FarolNewsOlder", 1)
    p.foot = ns.Dim(p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")); p.foot:SetJustifyH("RIGHT")
    News.Layout(p, W, H)
end

function News.Layout(p, w, h)
    p = p or page
    if not p then return end
    local function Size(v, least) v = tonumber(v); return v and v == v and v >= least and v < 1e5 and math.floor(v) or least end
    w, h = Size(w, W), Size(h, H)
    local ch = h - FOOT_H
    p.W = w
    p.fit = math.max(1, math.min(MAX_ROWS, math.floor((ch - TOP - 2 * HEAD_H - 4) / ROW_H)))
    p.card:SetSize(w, ch); p.card.farolW = w
    p.newer:ClearAllPoints(); p.newer:SetPoint("TOPLEFT", 0, -(ch + 8))
    p.older:ClearAllPoints(); p.older:SetPoint("TOPLEFT", 138, -(ch + 8))
    p.foot:ClearAllPoints(); p.foot:SetPoint("TOPRIGHT", p, "TOPLEFT", w - 4, -(ch + 12))
end

function News.Refresh(p)
    p = p or page
    if not p then return end
    if ns.Hub.Current() == "news" then Seen() end -- a Central também refaz as páginas que não estão na tela
    local Kit = ns.Hub.Kit
    local total, w, fresh = News.Count(), p.W or W, News.Fresh()
    p.at = math.max(0, math.min(p.at, math.floor((total - 1) / p.fit) * p.fit))
    for _, h in ipairs(p.heads) do h:Hide() end
    local y, group = -TOP, nil
    for i, row in ipairs(p.rows) do
        local n = p.at + i -- 1 = a mais nova
        local key = i <= p.fit and ns.NEWS[total - n + 1] or nil
        local parts = { row.icon, row.name, row.desc, row.ver, row.state, row.button }
        row.key = key
        if key then
            local g = n <= fresh and 1 or 2
            if fresh > 0 and g ~= group then
                local h = p.heads[g]
                h:ClearAllPoints(); h:SetPoint("TOPLEFT", 12, y - 2)
                h:SetText(T(g == 1 and "nw_head_new" or "nw_head_old")); h:Show()
                y = y - HEAD_H
            end
            group = g
            row.icon:ClearAllPoints(); row.icon:SetPoint("TOPLEFT", 12, y - 8)
            row.name:ClearAllPoints(); row.name:SetPoint("TOPLEFT", 50, y - 7)
            row.desc:ClearAllPoints(); row.desc:SetPoint("TOPLEFT", 50, y - 24)
            row.ver:ClearAllPoints(); row.ver:SetPoint("TOPRIGHT", -118, y - 15)
            row.button:ClearAllPoints(); row.button:SetPoint("TOPRIGHT", -12, y - 11)
            row.state:ClearAllPoints(); row.state:SetPoint("TOPRIGHT", -12, y - 15); row.state:SetWidth(92)
            local title, desc = News.Title(key)
            row.icon:SetTexture(News.Icon(key))
            row.name:SetText(title); row.desc:SetText(desc); row.ver:SetText((News.INFO[Short(key)] or {}).v or "")
            local text, act, on = News.Action(key)
            for _, x in ipairs(parts) do x:Show() end
            if act then
                row.button:SetText(text); Kit.Skin(row.button, on and "primary" or "normal"); row.state:Hide()
            else
                row.state:SetText(ns.C.good .. text .. "|r"); row.button:Hide()
            end
            y = y - ROW_H
        else
            for _, x in ipairs(parts) do x:Hide() end
        end
    end
    p.newer:SetText(T("nw_newer")); p.older:SetText(T("nw_older"))
    if p.at > 0 then p.newer:Show() else p.newer:Hide() end
    if p.at + p.fit < total then p.older:Show() else p.older:Hide() end
    p.foot:SetText(T("nw_foot"))
end
