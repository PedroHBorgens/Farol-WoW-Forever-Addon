--[[
  Farol — Ajuda curta e comandos fáceis de achar (3.72)

  /farol ajuda            as linhas essenciais e os assuntos
  /farol ajuda <assunto>  só os comandos daquele assunto (/farol ajuda tudo = a lista completa)
  /farol ajuda <comando>  a explicação daquele comando
  Página "Comandos" da Central: um cartão por assunto, sem seção nova na lateral (botão na página Funções).
  Comando que não existe: sugere o mais parecido. Só sugere: nada é executado por aproximação.
  Só lê e mostra; nada é salvo nem enviado. As linhas são os textos help_* de cada módulo.
]]

local _, ns = ...

local Help = {}
ns.Help = Help

local STRINGS = {
    pt = {
        hub_cmds       = "Comandos",
        hub_help_cmds  = "Todos os comandos do Farol, por assunto. Digite no chat do jogo: o Farol só mostra a lista, não executa nada daqui.",
        hub_st_cmds    = "%d comandos em %d assuntos",
        hp_title       = "comandos principais:",
        hp_more        = "  Mais: /farol ajuda %s",
        hp_group       = "comandos de %s:",
        hp_g_bar       = "Barra",        hp_w_bar = "barra",
        hp_g_chars     = "Personagens",  hp_w_chars = "personagens",
        hp_g_progress  = "Progresso",    hp_w_progress = "progresso",
        hp_g_items     = "Itens",        hp_w_items = "itens",
        hp_g_day       = "Dia a dia",    hp_w_day = "dia",
        hp_g_general   = "Geral",        hp_w_general = "geral",
        hp_w_all       = "tudo",
        hp_alarm2      = "cria um alarme pelo chat; também: %s",
        hp_unknown     = "não conheço o comando \"%s\".",
        hp_unknown_x   = "não conheço esse comando.",
        hp_did_you     = "Você quis dizer %s?",
        hp_see         = "/farol ajuda mostra os comandos principais.",
        hp_btn         = "Comandos",
        hp_btn_tip     = "Todos os comandos do Farol, por assunto",
        hp_back        = "Voltar às Funções",
        hp_page_hint   = "Digite no chat do jogo. O que está entre [ ] é opcional.",
        help_help      = "  /farol ajuda [assunto||comando] - comandos principais, os de um assunto ou a explicação de um comando",
        news_help      = "Ajuda mais curta: /farol ajuda mostra o essencial, /farol ajuda tudo a lista completa; a Central tem a página Comandos (em Funções) e o Farol sugere o comando certo quando você erra o nome",
    },
    en = {
        hub_cmds       = "Commands",
        hub_help_cmds  = "Every Farol command, by subject. Type them in the game chat: Farol only shows the list here, it runs nothing.",
        hub_st_cmds    = "%d commands in %d subjects",
        hp_title       = "main commands:",
        hp_more        = "  More: /farol help %s",
        hp_group       = "%s commands:",
        hp_g_bar       = "Bar",          hp_w_bar = "bar",
        hp_g_chars     = "Characters",   hp_w_chars = "characters",
        hp_g_progress  = "Progress",     hp_w_progress = "progress",
        hp_g_items     = "Items",        hp_w_items = "items",
        hp_g_day       = "Day to day",   hp_w_day = "day",
        hp_g_general   = "General",      hp_w_general = "general",
        hp_w_all       = "all",
        hp_alarm2      = "creates an alarm from the chat; also: %s",
        hp_unknown     = "I don't know the command \"%s\".",
        hp_unknown_x   = "I don't know that command.",
        hp_did_you     = "Did you mean %s?",
        hp_see         = "/farol help shows the main commands.",
        hp_btn         = "Commands",
        hp_btn_tip     = "Every Farol command, by subject",
        hp_back        = "Back to Features",
        hp_page_hint   = "Type them in the game chat. What is between [ ] is optional.",
        help_help      = "  /farol help [subject||command] - main commands, those of a subject or what a command does",
        news_help      = "Shorter help: /farol help shows the essentials, /farol help all the full list; the hub has a Commands page (in Features) and Farol suggests the right command when you mistype one",
    },
}
for lang, strings in pairs(STRINGS) do
    for key, text in pairs(strings) do ns.STRINGS[lang][key] = text end
end

local T, Print = ns.T, ns.Print

-- Assuntos: os mesmos grupos da lateral da Central, mais Barra e Geral. Cada comando da ajuda em um só (teste confere).
Help.GROUPS = {
    { key = "bar", list = { "help_toggle", "help_items", "help_show", "help_hide", "help_pack", "help_order",
        "help_appearance", "help_bars", "help_lock", "help_reset", "help_minimap", "help_colors" } },
    { key = "chars", list = { "help_gold", "help_who", "help_week", "help_trades", "help_recipes", "help_shop",
        "help_rep", "help_timeline", "help_spend", "help_sources" } },
    { key = "progress", list = { "help_goals", "help_farm", "help_qdone", "help_runs", "help_locks", "help_combat",
        "help_records", "help_summary", "help_session" } },
    { key = "items", list = { "help_where", "help_keep", "help_loot", "help_mail" } },
    { key = "day", list = { "help_tasks", "help_checklist", "help_notes", "help_alarm", "help_alarm2", "help_alarm3",
        "help_warn", "help_history" } },
    { key = "general", list = { "help_hub", "help_menu", "help_focus", "help_search", "help_help", "help_profile", "help_share",
        "help_chat", "help_lang", "help_news", "help_diag", "help_version" } },
}
Help.MAIN = { "help_hub", "help_menu", "help_toggle", "help_lock", "help_search" }
local TOPICS = { barra = "bar", bar = "bar", personagens = "chars", personagem = "chars", characters = "chars",
    character = "chars", progresso = "progress", progress = "progress", itens = "items", item = "items",
    items = "items", dia = "day", day = "day", geral = "general", general = "general", tudo = "all", todos = "all",
    all = "all" }

function Help.Count()
    local n = 0
    for _, group in ipairs(Help.GROUPS) do n = n + #group.list end
    return n, #Help.GROUPS
end

-- "  /farol x [y] - explicação" → "/farol x [y]", "explicação" (os "||" continuam: é a barra literal do jogo).
function Help.Parse(key)
    local line = T(key)
    line = type(line) == "string" and string.gsub(line, "^%s+", "") or ""
    local cmd, desc = string.match(line, "^(.-)%s+%-%s+(.*)$")
    if not cmd then -- a linha dos alarmes é só a forma de usar: criar em cima, o resto embaixo
        local head, others = string.match(line, "^(.-%] %[.-%]) || (.*)$")
        if head then return head, string.format(T("hp_alarm2"), others) end
        return line, ""
    end
    return cmd, desc
end

---------------------------------------------------------------------------
-- Chat
---------------------------------------------------------------------------

local function TopicWords()
    local words = {}
    for _, group in ipairs(Help.GROUPS) do words[#words + 1] = T("hp_w_" .. group.key) end
    words[#words + 1] = T("hp_w_all")
    return table.concat(words, " · ")
end

function Help.Short()
    Print(T("hp_title"))
    for _, key in ipairs(Help.MAIN) do Print(T(key)) end
    Print(string.format(T("hp_more"), TopicWords()))
end

function Help.Topic(topic)
    for _, group in ipairs(Help.GROUPS) do
        if topic == "all" or group.key == topic then
            Print(string.format(T("hp_group"), T("hp_g_" .. group.key)))
            for _, key in ipairs(group.list) do Print(T(key)) end
        end
    end
end

-- Palavras dos comandos tiradas das próprias linhas da ajuda: primeiro o idioma em uso, depois o outro.
-- { {palavra, chave da linha} }, sem repetir a palavra.
local wordCache = {}
local function Words()
    local first = T("hp_w_all") == "all" and "en" or "pt"
    if wordCache[first] then return wordCache[first] end
    local out, seen = {}, {}
    for _, lang in ipairs({ first, first == "pt" and "en" or "pt" }) do
        for _, group in ipairs(Help.GROUPS) do
            for _, key in ipairs(group.list) do
                for word in string.gmatch(ns.STRINGS[lang][key] or "", "/farol%s+(%a+)") do
                    word = string.lower(word)
                    if not seen[word] then seen[word] = true; out[#out + 1] = { word, key } end
                end
            end
        end
    end
    wordCache[first] = out
    return out
end

-- Distância de edição com troca de letras vizinhas (palavras curtas: até 20 letras).
local function Distance(a, b)
    local prev2, prev, row = nil, {}, nil
    for j = 0, #b do prev[j] = j end
    for i = 1, #a do
        row = { [0] = i }
        for j = 1, #b do
            local ca, cb = string.byte(a, i), string.byte(b, j)
            local d = math.min(prev[j] + 1, row[j - 1] + 1, prev[j - 1] + (ca == cb and 0 or 1))
            if i > 1 and j > 1 and ca == string.byte(b, j - 1) and string.byte(a, i - 1) == cb then
                d = math.min(d, prev2[j - 2] + 1)
            end
            row[j] = d
        end
        prev2, prev = prev, row
    end
    return prev[#b]
end

-- O comando mais parecido: palavra, chave da linha, distância (0 = igual); nil = nada parecido.
function Help.Suggest(text)
    local word = string.match(tostring(text or ""), "^%s*(%S*)") or ""
    if word == "" or #word > 40 then return nil end
    word = ns.Search and ns.Search.Fold and ns.Search.Fold(word) or string.lower(word)
    if #word < 2 or #word > 20 or string.find(word, "[^%a%-]") then return nil end
    local best, bestKey, bestD
    for _, w in ipairs(Words()) do
        local d = Distance(word, w[1])
        -- começo da palavra (3+ letras): "corr" → "correio"
        if d > 1 and #word >= 3 and string.sub(w[1], 1, #word) == word then d = 1 end
        local limit = math.min(#word, #w[1]) <= 4 and 1 or 2
        if d <= limit and (not bestD or d < bestD) then best, bestKey, bestD = w[1], w[2], d end
    end
    return best, bestKey, bestD
end

local function ShowCommand(word)
    local done
    for _, group in ipairs(Help.GROUPS) do
        for _, key in ipairs(group.list) do
            for _, lang in ipairs({ "pt", "en" }) do
                if done ~= key then
                    for w in string.gmatch(ns.STRINGS[lang][key] or "", "/farol%s+(%a+)") do
                        if string.lower(w) == word and done ~= key then Print(T(key)); done = key end
                    end
                end
            end
        end
    end
end

-- Comando que o Farol não reconheceu: só explica ou sugere (nunca executa).
function Help.Unknown(text)
    local raw = string.match(tostring(text or ""), "^%s*(%S*)") or ""
    local word, _, d = Help.Suggest(raw)
    if word and d == 0 and string.lower(raw) == word then ShowCommand(word) return end -- comando certo, resto errado
    if raw ~= "" and #raw <= 40 and not string.find(raw, "%c") then
        Print(string.format(T("hp_unknown"), (string.gsub(raw, "|", "||"))))
    else
        Print(T("hp_unknown_x"))
    end
    if word then Print(string.format(T("hp_did_you"), "/farol " .. word)) end
    Print(T("hp_see"))
end

-- /farol ajuda [assunto|comando]
function Help.Command(rest)
    local raw = string.match(rest or "", "^%s*/?(%S*)") or ""
    if raw == "" or raw == "?" then return Help.Short() end
    local topic = TOPICS[string.lower(raw)]
    if topic then return Help.Topic(topic) end
    Help.Unknown(raw)
end

---------------------------------------------------------------------------
-- Página "Comandos" da Central (fora da lateral, como a da busca)
---------------------------------------------------------------------------

local W = 770
local TAB_H, TOP, ROW_H, ROW_TOP = 24, -32, 36, -32
local page

function Help.Open()
    if not ns.Hub then return end
    if ns.Hub.Enabled() then ns.Hub.Open("home") else ns.Hub.SetEnabled(true) end
    ns.Hub.Select("cmds")
end

function Help.Build(p)
    page = p
    local Kit = ns.Hub.Kit
    p.topic = "bar" -- só na sessão
    p.tabs = {}
    for i, group in ipairs(Help.GROUPS) do
        local b = CreateFrame("Button", "FarolHelpTab" .. i, p, "UIPanelButtonTemplate")
        b:SetHeight(TAB_H - 2)
        b.key = group.key
        b:SetScript("OnClick", function(self) p.topic = self.key; Help.Refresh(p) end)
        p.tabs[i] = b
    end
    local most = 0
    for _, group in ipairs(Help.GROUPS) do most = math.max(most, #group.list) end
    p.card = Kit.Card(p, 0, TOP, W, -ROW_TOP + most * ROW_H + 8)
    p.rows = {}
    for i = 1, most do
        local y = ROW_TOP - (i - 1) * ROW_H
        local row = {}
        row.cmd = p.card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        row.cmd:SetPoint("TOPLEFT", 12, y - 2); row.cmd:SetJustifyH("LEFT")
        row.desc = ns.Dim(p.card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
        row.desc:SetPoint("TOPLEFT", 12, y - 19); row.desc:SetJustifyH("LEFT")
        if row.cmd.SetWordWrap then row.cmd:SetWordWrap(false); row.desc:SetWordWrap(false) end
        p.rows[i] = row
    end
    p.back = CreateFrame("Button", "FarolHelpBack", p, "UIPanelButtonTemplate")
    p.back:SetSize(170, 22)
    p.back:SetScript("OnClick", function() ns.Hub.Select("start") end)
    p.hint = ns.Dim(p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    p.hint:SetPoint("LEFT", p.back, "RIGHT", 12, 0); p.hint:SetJustifyH("LEFT")
    Help.Layout(p, W)
end

function Help.Layout(p, w)
    p = p or page
    if not p then return end
    w = tonumber(w)
    if not w or w ~= w or w < W or w > 1e5 then w = W end
    w = math.floor(w)
    local tw = math.floor((w - (#p.tabs - 1) * 6) / #p.tabs)
    for i, b in ipairs(p.tabs) do
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", (i - 1) * (tw + 6), 0); b:SetWidth(tw)
    end
    p.card:SetWidth(w)
    for _, row in ipairs(p.rows) do row.cmd:SetWidth(w - 24); row.desc:SetWidth(w - 24) end
    p.back:ClearAllPoints(); p.back:SetPoint("TOPLEFT", 0, TOP + ROW_TOP - #p.rows * ROW_H - 16)
    if ns.Hub.New and ns.Hub.New() then pcall(ns.Hub.Kit.Look, p.card, true) end
end

function Help.Refresh(p)
    p = p or page
    if not p then return end
    local Kit = ns.Hub.Kit
    for i, group in ipairs(Help.GROUPS) do
        local b = p.tabs[i]
        b:SetText(T("hp_g_" .. group.key))
        Kit.Skin(b, group.key == p.topic and "primary" or "normal")
        if group.key == p.topic then
            p.card.title:SetText(T("hp_g_" .. group.key)); p.card.sub:SetText(tostring(#group.list))
            for r, row in ipairs(p.rows) do
                local key = group.list[r]
                if key then
                    local cmd, desc = Help.Parse(key)
                    row.cmd:SetText(cmd); row.desc:SetText(desc)
                    row.cmd:Show(); row.desc:Show()
                else
                    row.cmd:Hide(); row.desc:Hide()
                end
            end
        end
    end
    p.back:SetText(T("hp_back")); Kit.Skin(p.back, "normal")
    p.hint:SetText(T("hp_page_hint"))
end
