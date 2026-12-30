--[[
  Farol — a barra leva ao lugar (3.76)

  Clique esquerdo num item da barra abre a tela do Farol que explica aquele número; clicar de novo fecha. Só abre
  telas do Farol: não age no jogo, não envia nada e não liga nenhuma função (seção desligada abre com o "Ligar" dela).
  Em combate o clique não faz nada. Ligado para todos (aprovado pelo dono): FarolDB.barClick.
]]

local _, ns = ...

local BarClick = {}
ns.BarClick = BarClick

local STRINGS = {
    pt = {
        bcl_open     = "Clique: abrir %s.",
        bcl_warn     = "Clique: ver o aviso deste item.",
        bcl_open_s   = "Clique: abrir %s",
        bcl_warn_s   = "Clique: ver o aviso",
        opt_barclick = "Clicar num item abre a tela dele",
        gen_desc_barClick = "O clique esquerdo num item da barra abre a tela dele no Farol; em combate, nada abre.",
        news_barclick = "a barra leva ao lugar: clique num item para abrir a tela dele (desligue em Configurações > Geral)",
    },
    en = {
        bcl_open     = "Click: open %s.",
        bcl_warn     = "Click: see this item's warning.",
        bcl_open_s   = "Click: open %s",
        bcl_warn_s   = "Click: see its warning",
        opt_barclick = "Clicking an item opens its screen",
        gen_desc_barClick = "Left-clicking a bar item opens its screen in Farol; nothing opens in combat.",
        news_barclick = "the bar takes you there: click an item to open its screen (turn it off in Settings > General)",
    },
}
for lang, strings in pairs(STRINGS) do
    for key, value in pairs(strings) do ns.STRINGS[lang][key] = value end
end

-- Item da barra → seção da Central (Hub.SECTIONS). Quem não está aqui (FPS, latência, zona...) não tem tela própria.
BarClick.SECTION = {
    quests = "quests", qdone = "quests", prof = "profs", rep = "reps", goals = "goals", farm = "goals",
    tasks = "tasks", notes = "notes", keep = "keep", run = "runs", clock = "alarms", bags = "where", junk = "where",
    fps = "perf", ms = "perf", mem = "perf", -- 3.88: só com a tela Desempenho ligada (Target)
    gold = "gold", session = "gold", goldh = "gold", -- "gold" é resolvido em Target
}
-- Item da barra → aviso dele (aba Avisos das Configurações).
BarClick.WARNING = { durab = "durab", ammo = "ammo", hearth = "hearthReady" }

local function DB() return ns.GetDB and ns.GetDB() end

function BarClick.Enabled()
    local db = DB()
    return db ~= nil and db.barClick == true
end

function BarClick.SetEnabled(value)
    local db = DB()
    if not db then return end
    db.barClick = value and true or false
    if ns.RefreshOptions then ns.RefreshOptions() end
end

-- Sem resposta do jogo = conta como em combate (nada abre).
local function InCombat()
    if not InCombatLockdown then return false end
    local ok, value = pcall(InCombatLockdown)
    if not ok or (ns.IsSecret and ns.IsSecret(value)) then return true end
    return value and true or false
end

local function Section(key)
    for _, section in ipairs(ns.Hub and ns.Hub.SECTIONS or {}) do
        if section.key == key then return section end
    end
end

-- Para onde o clique leva: "section", chave | "warning", aviso | nil (o item não tem tela).
function BarClick.Target(item)
    local db = DB()
    if not db or not item then return nil end
    if BarClick.WARNING[item] then return "warning", BarClick.WARNING[item] end
    local key = BarClick.SECTION[item]
    if not key then return nil end
    if key == "perf" and db.perfLog ~= true then return nil end
    if key == "gold" then key = db.spendLog == true and "spend" or db.timeline == true and "timeline" or "chars" end
    -- Janelas soltas: Personagens e Profissões são páginas da Central; sem ela, só a janela das profissões da conta.
    if not ns.Hub.Enabled() then
        if key == "profs" and db.tradeLog == true then key = "trades" end
        local section = Section(key)
        if not section or not section.open then return nil end
    end
    return "section", key
end

-- Linha do tooltip do item (nil = sem linha); short = sem ponto, para a linha única de instrução (3.80).
function BarClick.TipLine(item, short)
    if not BarClick.Enabled() or InCombat() then return nil end
    local kind, key = BarClick.Target(item)
    if kind == "warning" then return ns.T(short and "bcl_warn_s" or "bcl_warn") end
    if kind == "section" then return string.format(ns.T(short and "bcl_open_s" or "bcl_open"), ns.T("hub_" .. key)) end
end

-- Abre a Central numa seção. Instalação nova: a página Funções ainda abre na próxima vez pela Início.
local function OpenHub(key)
    local Hub, db = ns.Hub, DB()
    local before = Hub.openedThisSession
    Hub.Open(key)
    if db.startPending == true then Hub.openedThisSession = before end
end

local function OpenWarning(item, key)
    if not ns.Hub.Enabled() then ns.OpenOptions("warnings") return end
    local function Set() return _G.FarolOptions and _G.FarolOptions.detailControls end
    local set = Set()
    if ns.Hub.Current() == "settings" and set and set.tab == "warnings" and BarClick.last == item then
        ns.Hub.Frame():Hide()
        return
    end
    if ns.Hub.Current() ~= "settings" then OpenHub("settings") end
    set = Set()
    if set and set.tab ~= "warnings" then ns.OpenOptions("warnings") end
    if ns.MyWarn then ns.MyWarn.Focus(key) end
end

function BarClick.Open(item)
    if not BarClick.Enabled() or InCombat() then return false end
    local kind, key = BarClick.Target(item)
    if not kind then return false end
    if kind == "warning" then
        OpenWarning(item, key)
    elseif not ns.Hub.Enabled() then
        Section(key).open() -- a janela solta já abre e fecha com o mesmo clique
    elseif ns.Hub.Current() == key then
        ns.Hub.Frame():Hide()
    else
        OpenHub(key)
    end
    BarClick.last = item
    return true
end

-- Mouse sobre o item (AttachHover, Core): só um clique de verdade abre — apertar e soltar no mesmo item, sem arrastar.
local pressed
function BarClick.Down(item, button) pressed = button == "LeftButton" and item or nil end
function BarClick.Drag() pressed = nil end
function BarClick.Up(item, button)
    if button ~= "LeftButton" then return end
    local same = pressed ~= nil and pressed == item
    pressed = nil
    if same then BarClick.Open(item) end
end
