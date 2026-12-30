--[[
  Farol — Busca na Central / Hub search (3.40)

  Caixa no topo da Central do Farol que procura em tudo o que o Farol já tem: seções e opções (com "Ligar" para as
  funções que vêm desligadas), itens (Onde está o item, Guardados, metas de farm), anotações e tarefas, missões
  concluídas, personagens e comandos. O resultado é uma página da Central, em cartões; clicar leva ao lugar certo.
  /farol buscar <texto> abre a Central com o resultado (ou, sem a Central, responde no chat).
  Ligada por padrão (aprovado pelo dono, 3.40): FarolDB.hubSearch (validado como booleano no Core).
  Só lê o que já está salvo ou na memória: nada é gravado (a busca fica só na memória), nada é enviado e não há
  pedido ao servidor.
]]

local _, ns = ...

local Search = {}
ns.Search = Search

local MIN_LEN = 2       -- letras mínimas para buscar
local MAX_LEN = 60      -- bytes da busca (o resto é cortado)
local SHOW = 5          -- linhas por cartão (o resto vira "e mais N")
local MAX_SHOW = 10     -- 3.57: na Central moderna alta, até 10 linhas por cartão
local DELAY = 0.25      -- espera depois da última letra digitada
local W, COL_W, GAP = 770, 381, 8
local CARD_H, CARD_GAP, TOP = 162, 6, -30
local ROW_W, ROW_H, ROW_TOP = 365, 22, -34
local SUB_MAX = 150     -- largura máxima do texto da direita (fonte pequena)

local STRINGS = {
    pt = {
        hub_search     = "Busca",
        sr_box         = "Buscar no Farol...",
        sr_title       = "Busca: \"%s\"",
        sr_count       = "%d resultados",
        sr_count_1     = "%d resultado",
        sr_short       = "Digite pelo menos 2 letras para buscar.",
        sr_none        = "Nada encontrado para \"%s\".",
        sr_none_hint   = "Confira a ortografia ou tente só uma parte do nome. Acentos e maiúsculas não fazem diferença.",
        sr_more        = "e mais %d",
        sr_more_1      = "e mais %d",
        sr_c_sections  = "Seções e opções",
        sr_c_items     = "Itens",
        sr_c_notes     = "Anotações e tarefas",
        sr_c_quests    = "Missões concluídas",
        sr_c_chars     = "Personagens e reputações",
        sr_c_cmds      = "Comandos",
        sr_s_section   = "seção da Central",
        sr_s_start     = "Primeiros passos",
        sr_s_bar       = "Configurações: Barra",
        sr_s_warn      = "Configurações: Avisos",
        sr_s_general   = "Configurações: Geral",
        sr_s_where     = "Onde está: %s",
        sr_s_keep      = "Guardados",
        sr_s_farm      = "Meta de farm",
        sr_s_note      = "Anotação",
        sr_s_task      = "Tarefa",
        sr_s_quest     = "missão %d",
        sr_s_char      = "nível %d · %s",
        sr_cmd_tip     = "Digite no chat:",
        sr_go_tip      = "Clique para ir até lá.",
        sr_chat_head   = "Busca \"%s\": %s",
        sr_chat_line   = "  %s: %s",
        sr_chat_hub    = "Na Central dá para clicar e ir direto (/farol central).",
        sr_on          = "Busca na Central: ligada (caixa no topo da Central).",
        sr_off         = "Busca na Central: desligada. Ligue em Configurações > Geral ou com /farol buscar ligar.",
        sr_usage       = "Uso: /farol buscar <texto> (ou ligar / desligar)",
        opt_hubsearch  = "Busca na Central",
        help_search    = "  /farol buscar texto  - procurar em tudo do Farol: seções, opções, itens, anotações, missões, personagens e comandos",
        news_search    = "Busca na Central: caixa no topo da Central que procura em tudo do Farol e leva direto ao lugar (/farol buscar)",
    },
    en = {
        hub_search     = "Search",
        sr_box         = "Search Farol...",
        sr_title       = "Search: \"%s\"",
        sr_count       = "%d results",
        sr_count_1     = "%d result",
        sr_short       = "Type at least 2 letters to search.",
        sr_none        = "Nothing found for \"%s\".",
        sr_none_hint   = "Check the spelling or try just part of the name. Accents and capital letters make no difference.",
        sr_more        = "and %d more",
        sr_more_1      = "and %d more",
        sr_c_sections  = "Sections and options",
        sr_c_items     = "Items",
        sr_c_notes     = "Notes and tasks",
        sr_c_quests    = "Completed quests",
        sr_c_chars     = "Characters and reputations",
        sr_c_cmds      = "Commands",
        sr_s_section   = "hub section",
        sr_s_start     = "Getting started",
        sr_s_bar       = "Settings: Bar",
        sr_s_warn      = "Settings: Warnings",
        sr_s_general   = "Settings: General",
        sr_s_where     = "Where is it: %s",
        sr_s_keep      = "Kept items",
        sr_s_farm      = "Farm goal",
        sr_s_note      = "Note",
        sr_s_task      = "Task",
        sr_s_quest     = "quest %d",
        sr_s_char      = "level %d · %s",
        sr_cmd_tip     = "Type in chat:",
        sr_go_tip      = "Click to go there.",
        sr_chat_head   = "Search \"%s\": %s",
        sr_chat_line   = "  %s: %s",
        sr_chat_hub    = "In the hub you can click and go straight there (/farol hub).",
        sr_on          = "Hub search: on (box at the top of the hub).",
        sr_off         = "Hub search: off. Turn it on in Settings > General or with /farol search on.",
        sr_usage       = "Usage: /farol search <text> (or on / off)",
        opt_hubsearch  = "Hub search",
        help_search    = "  /farol search text   - search everything in Farol: sections, options, items, notes, quests, characters and commands",
        news_search    = "Hub search: a box at the top of the hub that searches everything in Farol and takes you straight there (/farol search)",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function DB() return ns.GetDB and ns.GetDB() end
local function Has(key) return ns.STRINGS.pt[key] ~= nil and ns.STRINGS.en[key] ~= nil end
local function Int(v, low, high)
    if type(v) ~= "number" or v ~= v or v < low or v > high then return nil end
    return math.floor(v)
end

function Search.Enabled()
    local db = DB()
    return db ~= nil and db.hubSearch == true
end

---------------------------------------------------------------------------
-- Texto: minúsculas e sem acentos (UTF-8 latino), para "concluidas" achar "concluídas".
---------------------------------------------------------------------------

local FOLD = {}
do
    local groups = {
        a = "àáâãäåÀÁÂÃÄÅ", e = "èéêëÈÉÊË", i = "ìíîïÌÍÎÏ", o = "òóôõöÒÓÔÕÖ", u = "ùúûüÙÚÛÜ",
        c = "çÇ", n = "ñÑ", y = "ýÿÝ",
    }
    for plain, list in pairs(groups) do
        for ch in string.gmatch(list, "[\192-\255][\128-\191]*") do FOLD[ch] = plain end
    end
end

local function Fold(text)
    if type(text) ~= "string" then return "" end
    text = string.lower(text)
    return (string.gsub(text, "[\195][\128-\191]", FOLD))
end
Search.Fold = Fold

-- A busca digitada: sem códigos "|", sem espaços nas pontas, no máximo MAX_LEN bytes (sem cortar uma letra no meio).
local function CleanQuery(text)
    if type(text) ~= "string" then return "" end
    if #text > 4096 then text = string.sub(text, 1, 4096) end
    text = string.gsub(text, "[%c|]", " ")
    local out, n = {}, 0
    for ch in string.gmatch(text, "[\1-\127\192-\255][\128-\191]*") do
        if n + #ch > MAX_LEN then break end
        out[#out + 1] = ch
        n = n + #ch
    end
    text = table.concat(out)
    text = string.gsub(text, "^%s+", "")
    text = string.gsub(text, "%s+$", "")
    return text
end
Search.CleanQuery = CleanQuery

---------------------------------------------------------------------------
-- Fontes. Cada uma devolve { { text, sub, icon, go, feature, cmd, full, score } }.
---------------------------------------------------------------------------

-- 1 = começa com a busca (ou uma palavra começa), 2 = contém; nil = não achou.
local function Score(text, q)
    local f = Fold(text)
    local at = string.find(f, q, 1, true)
    if not at then return nil end
    if at == 1 or string.find(string.sub(f, at - 1, at - 1), "[%s%p]") then return 1 end
    return 2
end

local function Section(key) return function() if ns.Hub then ns.Hub.Select(key) end end end

-- Abre a Configurações (na Central) numa aba.
local function OpenTab(tab)
    if not ns.Hub then return end
    ns.Hub.Select("settings")
    local window = _G.FarolOptions
    local set = window and window.farolDocked and window.detailControls or window and window.controls
    if set and set.tab ~= tab and ns.OpenOptions then ns.OpenOptions(tab) end
end

-- Texto da opção → a linha dela na aba Geral da Central (MySet.GROUPS, 3.77)
local GENERAL_OPTS = { { "opt_summary", "summary" }, { "opt_servertime", "serverTime" }, { "opt_goldtotal", "goldTotal" },
    { "opt_barclick", "barClick" }, { "opt_minimap", "minimap" }, { "opt_minimap_lock", "minimapLock" },
    { "opt_colorblind", "colorblind" }, { "opt_sources", "sources" }, { "opt_hub", "hub" }, { "opt_hubsearch", "hubSearch" },
    { "opt_hub_allnav", "hubAllNav" }, { "ky_title", "keys" }, { "opt_chat", "chat" }, { "opt_lang", "lang" }, { "opt_profile", "profile" },
    { "cp_card", "share" }, { "opt_forget", "forget" }, { "opt_reset", "reset" }, { "opt_session_reset", "sessionReset" },
    { "opt_app_more", "appearanceAll" } }
local WARN_KEYS = { "durab", "bags", "talents", "ranks", "prof", "restFull", "ammo", "reag", "pause", "water", "tasks",
    "goals", "questFull", "questReady", "hearthReady", "questValue", "questLevel", "sound" }

local function Label(key)
    local text = T(key)
    if type(text) ~= "string" or string.find(text, "%", 1, true) then return nil end
    text = string.gsub(text, "[:%s]+$", "")
    return text
end

local GEAR = "Interface\\Icons\\INV_Misc_Gear_01" -- opções sem ícone próprio (3.80.2: antes, "?")
local function Sections(q)
    local out = {}
    local function Add(text, sub, icon, go, extra, desc)
        if not text then return end
        local s = Score(text, q)
        if not s and desc then s = Score(desc, q) and 3 end
        if not s then return end
        local e = { text = text, sub = sub, icon = icon, go = go, score = s }
        if extra then for k, v in pairs(extra) do e[k] = v end end
        out[#out + 1] = e
    end
    for _, section in ipairs(ns.Hub and ns.Hub.SECTIONS or {}) do
        Add(T("hub_" .. section.key), T("sr_s_section"), section.icon, Section(section.key))
    end
    if ns.News then Add(T("hub_news"), T("sr_s_section"), "Interface\\Icons\\INV_Misc_Note_02", ns.News.Open) end -- 3.89
    if ns.Start and ns.Start.GROUPS then
        for _, group in ipairs(ns.Start.GROUPS) do
            for _, f in ipairs(group.list) do
                Add(T("st_" .. f.id), T("sr_s_start"), f.icon, function()
                    Section("start")()
                    ns.Start.Focus(f.id) -- 3.79: no assunto dela
                end, { feature = f.id }, ns.Start.Why(f.id))
            end
        end
    end
    for _, key in ipairs(ns.ITEM_ORDER or {}) do
        Add(T("name_" .. key), T("sr_s_bar"), ns.ITEM_ICONS and ns.ITEM_ICONS[key] and "Interface\\Icons\\" .. ns.ITEM_ICONS[key], function()
            OpenTab("bar")
            if ns.MyBar then ns.MyBar.Focus(key) end -- 3.74: na lista ou no grupo dele em "Adicionar item"
        end, nil,
            Has("desc_" .. key) and T("desc_" .. key) or nil)
    end
    for _, key in ipairs(WARN_KEYS) do
        if Has("warn_opt_" .. key) then
            Add(Label("warn_opt_" .. key), T("sr_s_warn"), ns.Warnings and ns.Warnings.KIND_ICON[key] or GEAR, function()
                OpenTab("warnings")
                if ns.MyWarn then ns.MyWarn.Focus(key) end -- 3.75: na lista ou no grupo dele em "Adicionar aviso"
            end, nil,
                Has("warn_desc_" .. key) and T("warn_desc_" .. key) or nil)
        end
    end
    for _, opt in ipairs(GENERAL_OPTS) do
        if Has(opt[1]) then
            Add(Label(opt[1]), T("sr_s_general"), GEAR, function()
                OpenTab("general")
                if ns.MySet then ns.MySet.Focus(opt[2]) end -- 3.77: no assunto dela
            end)
        end
    end
    return out
end

local function ItemIcon(id) return ns.ItemIcon and ns.ItemIcon(id) or nil end

local function Items(q, linkId)
    local out = {}
    local db = DB()
    if not db then return out end
    local function Match(id, name)
        if linkId then return id == linkId and 1 or nil end
        return Score(name, q)
    end
    if ns.Where and ns.Where.Search then -- onde está o item: sempre ligado (3.41.1)
        local ok, list = pcall(ns.Where.Search, "", "")
        if ok and type(list) == "table" then
            for _, r in ipairs(list) do
                local s = type(r) == "table" and Match(r.id, r.n)
                if s then
                    local name = r.n
                    out[#out + 1] = { text = name, sub = string.format(T("sr_s_where"), tostring(r.total or 0)),
                        icon = ItemIcon(r.id), score = s, sheet = true, go = function()
                            if ns.ItemSheet then ns.ItemSheet.Open(r.id) end -- 3.84: a ficha do item
                        end }
                end
            end
        end
    end
    -- Receitas (3.43, Recipes.lua): só com o registro ligado; "receita · quem sabe fazer"
    if not linkId and ns.Recipes and ns.Recipes.Find then
        local ok, found = pcall(ns.Recipes.Find, function(name) return Score(name, q) end)
        for _, f in ipairs(ok and found or {}) do
            local e = f.e
            out[#out + 1] = { text = e.n, sub = string.format(T("rc_known"), ns.Recipes.WhoText(e.who)),
                icon = e.item > 0 and ItemIcon(e.item) or "Interface\\Icons\\INV_Misc_Book_11", score = f.score,
                go = function()
                    if ns.Hub then ns.Hub.Select("recipes") end
                    pcall(ns.Recipes.Show, e.n)
                end }
        end
    end
    local keep = rawget(db, "keep")
    if type(keep) == "table" then
        for _, e in ipairs(keep) do
            local s = type(e) == "table" and type(e.n) == "string" and Match(e.id, e.n)
            if s then out[#out + 1] = { text = e.n, sub = T("sr_s_keep"), icon = ItemIcon(e.id), score = s, go = Section("keep") } end
        end
    end
    local farm = FarolCharDB and type(FarolCharDB.farm) == "table" and FarolCharDB.farm or {}
    for _, e in ipairs(farm) do
        local s = type(e) == "table" and type(e.n) == "string" and Match(e.id, e.n)
        if s then out[#out + 1] = { text = e.n, sub = T("sr_s_farm"), icon = ItemIcon(e.id), score = s, go = Section("goals") } end
    end
    return out
end

local function Notes(q)
    local out = {}
    local db = DB()
    local notes = db and rawget(db, "notes")
    if type(notes) == "table" then
        for i, n in ipairs(notes) do
            if type(n) == "table" then
                local title = type(n.t) == "string" and n.t or ""
                local body = type(n.x) == "string" and n.x or ""
                local s = Score(title, q) or (Score(body, q) and 3)
                if s then
                    local text = title ~= "" and title or string.match(body, "^[^\n]*") or ""
                    out[#out + 1] = { text = text, sub = T("sr_s_note"), icon = "Interface\\Icons\\INV_Misc_Note_02", score = s,
                        go = function()
                            if not ns.Hub then return end
                            ns.Hub.Select("notes")
                            if ns.Notes and ns.Notes.Select then pcall(ns.Notes.Select, i) end
                        end }
                end
            end
        end
    end
    local tasks = FarolCharDB and type(FarolCharDB.tasks) == "table" and FarolCharDB.tasks or {}
    for _, e in ipairs(tasks) do
        local s = type(e) == "table" and type(e.n) == "string" and Score(e.n, q)
        if s then out[#out + 1] = { text = e.n, sub = T("sr_s_task"), icon = "Interface\\Icons\\INV_Scroll_03", score = s, go = Section("tasks") } end
    end
    return out
end

local function Quests(q)
    local out, seen = {}, {}
    local db = DB()
    if not db then return out end
    local function Add(id, name)
        id = Int(id, 1, 10000000)
        if not id or seen[id] or type(name) ~= "string" or name == "" then return end
        local s = Score(name, q) or (tostring(id) == q and 1)
        if not s then return end
        seen[id] = true
        out[#out + 1] = { text = name, sub = string.format(T("sr_s_quest"), id), icon = "Interface\\Icons\\INV_Misc_Book_08",
            score = s, go = function()
                if not ns.Hub then return end
                ns.Hub.Select("quests")
                local box = _G.FarolCompletedSearch
                if box then
                    box:SetText(name)
                    local fn = box:GetScript("OnTextChanged")
                    if fn then pcall(fn, box, false) end
                end
            end }
    end
    -- O personagem atual primeiro, depois o dicionário de nomes aprendidos.
    local completed = rawget(db, "completed")
    if type(completed) == "table" and ns.CurrentCharacter then
        local ok, name, realm = pcall(ns.CurrentCharacter)
        local mine = ok and type(completed[realm]) == "table" and completed[realm][name]
        if type(mine) == "table" and type(mine.list) == "table" then
            for _, e in ipairs(mine.list) do if type(e) == "table" then Add(e.i, e.n) end end
        end
    end
    local names = rawget(db, "questNames")
    if type(names) == "table" then
        for id, e in pairs(names) do if type(e) == "table" then Add(id, e.n) end end
    end
    return out
end

local function Chars(q)
    local out = {}
    local db = DB()
    local chars = db and rawget(db, "chars")
    if type(chars) ~= "table" then return out end
    local okC, _, here = pcall(ns.CurrentCharacter) -- 3.83: personagem deste reino = abre a ficha dele
    if not okC then here = nil end
    for realm, list in pairs(chars) do
        if type(realm) == "string" and type(list) == "table" then
            for name, info in pairs(list) do
                local s = type(name) == "string" and (Score(name, q) or (Score(realm, q) and 3))
                if s then
                    local level = type(info) == "table" and Int(info.level, 1, 200) or nil
                    local where = ns.RealmLabel and ns.RealmLabel(realm) or realm
                    out[#out + 1] = { text = name, sub = level and string.format(T("sr_s_char"), level, where) or where,
                        icon = "Interface\\Icons\\INV_Misc_Coin_01", score = s, sheet = realm == here,
                        go = function() if not (ns.Sheet and realm == here and ns.Sheet.Open(name)) then Section("chars")() end end }
                end
            end
        end
    end
    -- Profissões dos personagens (3.66, Trades.lua): só com Profissões da conta ligado.
    if ns.Trades and ns.Trades.Find then
        local ok, found = pcall(ns.Trades.Find, function(name) return Score(name, q) end)
        for _, r in ipairs(ok and type(found) == "table" and found or {}) do
            out[#out + 1] = { text = r.n .. " · " .. r.char, sub = r.s .. " / " .. r.m .. (r.train and (" · " .. T("tr_train")) or ""),
                icon = "Interface\\Icons\\Trade_BlackSmithing", score = r.score, go = Section("trades") }
        end
    end
    -- Facções (3.41, Reputation.lua): só com o registro de reputações ligado; o nome vem do jogo, nada é salvo.
    if ns.Reputation and ns.Reputation.Find then
        local ok, found = pcall(ns.Reputation.Find, function(name) return Score(name, q) end)
        for _, r in ipairs(ok and found or {}) do
            local id = r.e.id
            out[#out + 1] = { text = r.e.name, sub = ns.Reputation.LevelText(r.e), icon = "Interface\\Icons\\INV_Misc_Ribbon_01",
                score = r.score + 1, go = function()
                    if ns.Hub then ns.Hub.Select("reps") end
                    pcall(ns.Reputation.Select, id)
                end }
        end
    end
    return out
end

local function Commands(q)
    local out = {}
    for _, key in ipairs(ns.HELP_KEYS or {}) do
        local line = T(key)
        if type(line) == "string" then
            local s = Score(line, q)
            if s then
                local plain = string.gsub(string.gsub(line, "||", "|"), "^%s+", "")
                local cmd, desc = string.match(plain, "^(.-)%s+%-%s+(.*)$")
                cmd = cmd or plain
                local head = string.match(cmd, "^(/%S+%s*%S*)") or cmd
                head = string.gsub(head, "[%[<].*$", "")
                head = string.gsub(head, "%s+$", "")
                out[#out + 1] = { text = head, sub = desc or "", cmd = true, full = plain, score = s,
                    icon = "Interface\\Icons\\INV_Misc_Note_01" }
            end
        end
    end
    return out
end

local CARDS = {
    { key = "sections", run = Sections },
    { key = "items", run = Items },
    { key = "notes", run = Notes },
    { key = "quests", run = Quests },
    { key = "chars", run = Chars },
    { key = "cmds", run = Commands },
}
Search.CARDS = CARDS

-- Roda a busca: { query, short, link, total, cards = { { key, list (até SHOW), total } } } (só os cartões com algo).
-- show (3.57): quantas linhas por cartão (1..MAX_SHOW; sem número = SHOW, como no chat).
function Search.Run(text, show)
    show = tonumber(show)
    if not show or show ~= show then show = SHOW end
    show = math.max(1, math.min(MAX_SHOW, math.floor(show)))
    local query = CleanQuery(text)
    local result = { query = query, total = 0, cards = {} }
    local linkId, linkName
    if ns.Farm and ns.Farm.ParseLink and type(text) == "string" then linkId, linkName = ns.Farm.ParseLink(text) end
    if linkId then result.query = linkName or query; result.link = linkId end
    local q = Fold(result.query)
    if not linkId and #q < MIN_LEN then result.short = true return result end
    for _, card in ipairs(CARDS) do
        local ok, list = true, {}
        if not linkId or card.key == "items" then ok, list = pcall(card.run, q, linkId) end
        if ok and type(list) == "table" and #list > 0 then
            for i, e in ipairs(list) do e.order = i end
            table.sort(list, function(a, b)
                if a.score ~= b.score then return a.score < b.score end
                return a.order < b.order
            end)
            local shown = {}
            for i = 1, math.min(show, #list) do shown[i] = list[i] end
            result.cards[#result.cards + 1] = { key = card.key, list = shown, total = #list }
            result.total = result.total + #list
        end
    end
    return result
end

---------------------------------------------------------------------------
-- Texto que cabe: corta com "..." até caber na largura (mede como o jogo).
---------------------------------------------------------------------------

local function Fit(fs, text, width, small)
    fs:SetText(text)
    local factor = small and 1.02 or 1.18
    local ok, w = pcall(fs.GetStringWidth, fs)
    if not ok or type(w) ~= "number" or w * factor <= width then return end
    local chars = {}
    for ch in string.gmatch(text, "[\1-\127\192-\255][\128-\191]*") do chars[#chars + 1] = ch end
    local low, high, best = 0, #chars - 1, nil
    while low <= high do
        local mid = math.floor((low + high) / 2)
        local candidate = table.concat(chars, "", 1, mid) .. "..."
        fs:SetText(candidate)
        local okc, cw = pcall(fs.GetStringWidth, fs)
        if okc and type(cw) == "number" and cw * factor <= width then best = candidate; low = mid + 1 else high = mid - 1 end
    end
    -- Medida que não muda com o texto (leitura estranha): mostra inteiro em vez de "...".
    fs:SetText(best or text)
end
Search.Fit = Fit

---------------------------------------------------------------------------
-- Caixa no topo da Central
---------------------------------------------------------------------------

local pending, wait = nil, 0
local ticker = CreateFrame("Frame")
local current = ""   -- a busca da página (só na memória)

local function Go(text)
    current = text or ""
    if not ns.Hub then return end
    if CleanQuery(current) == "" then
        if ns.Hub.Current() == "search" then ns.Hub.Select("home", "new") end
        return
    end
    ns.Hub.Select("search")
end

-- 3.52: o relógio só acorda enquanto há uma busca digitada esperando.
local function Tick(_, dt)
    if not pending then ns.Sleep(ticker) return end
    wait = wait - (tonumber(dt) or 0)
    if wait > 0 then return end
    local text = pending
    pending = nil
    ns.Sleep(ticker)
    pcall(Go, text)
end

function Search.BuildBox(hub)
    local box = CreateFrame("EditBox", "FarolHubSearch", hub, "InputBoxTemplate")
    box:SetSize(220, 22)
    box:SetPoint("TOPLEFT", 54, -21)
    box:SetAutoFocus(false)
    box:SetMaxLetters(MAX_LEN)
    box:SetScript("OnTextChanged", function(self, userInput)
        if not userInput then return end
        pending, wait = self:GetText() or "", DELAY
        ns.Wake(ticker, Tick, "Search")
    end)
    box:SetScript("OnEnterPressed", function(self)
        pending = nil
        pcall(Go, self:GetText() or "")
        self:ClearFocus()
    end)
    box:SetScript("OnEscapePressed", function(self)
        pending = nil
        self:SetText("")
        self:ClearFocus()
        pcall(Go, "")
    end)
    ns.Placeholder(box, "sr_box")
    hub.searchBox = box
end

function Search.RefreshBox(hub)
    local box = hub and hub.searchBox
    if not box then return end
    if Search.Enabled() then box:Show() else box:Hide() end
    if ns.UpdatePlaceholder then pcall(ns.UpdatePlaceholder, box) end
end

-- Abre a Central já com a busca (comando ou outros módulos).
function Search.Open(text)
    if not ns.Hub then return end
    if not ns.Hub.Current() then ns.Hub.Open("home") end -- já aberta: a busca é mais um passo (3.85)
    local hub = ns.Hub.Frame()
    if hub and hub.searchBox then
        local shown = text or ""
        local id, name
        if ns.Farm and ns.Farm.ParseLink then id, name = ns.Farm.ParseLink(shown) end
        if id then shown = name or "" end -- link de item: a caixa mostra só o nome
        hub.searchBox:SetText(CleanQuery(shown))
        if ns.UpdatePlaceholder then pcall(ns.UpdatePlaceholder, hub.searchBox) end
    end
    pending = nil
    Go(text or "")
end

function Search.Query() return current end
function Search.SetQuery(text) -- 3.85: o Voltar da Central devolve a busca daquele passo
    pending, current = nil, text or ""
    local hub = ns.Hub and ns.Hub.Frame()
    if hub and hub.searchBox then hub.searchBox:SetText(CleanQuery(current)) end
end

---------------------------------------------------------------------------
-- Página do resultado
---------------------------------------------------------------------------

local page

local function ShowTip(self)
    local e = self.entry
    if not e then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if e.cmd then
        GameTooltip:AddLine(T("sr_cmd_tip"))
        GameTooltip:AddLine(e.full or e.text, 1, 1, 1, true)
    else
        GameTooltip:AddLine(e.text, 1, 1, 1, true)
        if e.sub and e.sub ~= "" then GameTooltip:AddLine(e.sub, 0.75, 0.75, 0.75, true) end
        if e.go then GameTooltip:AddLine(T("sr_go_tip"), 0.75, 0.75, 0.75, true) end
    end
    GameTooltip:Show()
end

local function FeatureOn(id)
    return ns.Start and ns.Start.IsOn and ns.Start.IsOn(id) or false
end

local function CreateRow(card, c, i)
    local row = CreateFrame("Button", "FarolSearchRow" .. c .. "_" .. i, card)
    row:SetSize(ROW_W, ROW_H - 2)
    row:SetPoint("TOPLEFT", 8, ROW_TOP - (i - 1) * ROW_H)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(16, 16); row.icon:SetPoint("LEFT", 2, 0)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.name:SetPoint("LEFT", row, "LEFT", 24, 0)
    row.name:SetJustifyH("LEFT")
    if row.name.SetWordWrap then row.name:SetWordWrap(false) end
    row.sub = ns.Dim(row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    row.sub:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.sub:SetJustifyH("RIGHT")
    if row.sub.SetWordWrap then row.sub:SetWordWrap(false) end
    row.on = CreateFrame("Button", "FarolSearchOn" .. c .. "_" .. i, row, "UIPanelButtonTemplate")
    row.on:SetSize(72, 18)
    row.on:SetPoint("RIGHT", row, "RIGHT", -2, 0)
    row.on:SetScript("OnClick", function(self)
        local e = self:GetParent().entry
        if e and e.feature and ns.Start and ns.Start.Toggle and not FeatureOn(e.feature) then pcall(ns.Start.Toggle, e.feature) end
        if page and page:IsShown() then Search.Refresh(page) end
    end)
    row:SetScript("OnClick", function(self)
        local e = self.entry
        if e and e.go then pcall(e.go) end
    end)
    row:SetScript("OnEnter", ShowTip)
    row:SetScript("OnLeave", function() GameTooltip:Hide() end)
    row:Hide()
    return row
end

function Search.Build(p)
    page = p
    p.title = p:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    p.title:SetPoint("TOPLEFT", 8, -4)
    p.title:SetJustifyH("LEFT")
    if p.title.SetWordWrap then p.title:SetWordWrap(false) end
    p.count = ns.Dim(p:CreateFontString(nil, "OVERLAY", "GameFontHighlight"))
    p.count:SetPoint("TOPRIGHT", p, "TOPLEFT", W - 8, -6)
    p.count:SetJustifyH("RIGHT")
    p.cards = {}
    for c = 1, #CARDS do
        local card = ns.Hub.Kit.Card(p, 0, TOP, COL_W, CARD_H)
        card.rows = {}
        for i = 1, MAX_SHOW do card.rows[i] = CreateRow(card, c, i) end
        card.more = ns.Dim(card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
        card.more:SetPoint("TOPLEFT", 32, ROW_TOP - SHOW * ROW_H - 2)
        card:Hide()
        p.cards[c] = card
    end
    p.empty = ns.Hub.Kit.Card(p, 0, TOP, W, 96)
    p.empty.text = p.empty:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    p.empty.text:SetPoint("TOPLEFT", 12, -40)
    p.empty.text:SetWidth(W - 24)
    p.empty.text:SetJustifyH("LEFT")
    p.empty:Hide()
    Search.Layout(p, W, 538)
end

-- 3.57: na Central moderna a página ganha a área inteira: 3 colunas quando cabem cartões de 381 px e, com a área
-- alta (grow), até MAX_SHOW linhas por cartão. Sem número válido = o tamanho de sempre (770 px, 2 colunas, 5 linhas).
function Search.Layout(p, w, h, grow)
    p = p or page
    if not p then return end
    w, h = tonumber(w), tonumber(h)
    if not w or w ~= w or w < W or w > 1e5 then w = W end
    if not h or h ~= h or h < 0 or h > 1e5 then h = 538 end
    p.W, p.H = math.floor(w), math.floor(h)
    p.grow = grow and true or false -- só a Central moderna mostra mais linhas
    p.cols = p.W >= 3 * COL_W + 2 * GAP and 3 or 2
    p.colW = math.floor((p.W - (p.cols - 1) * GAP) / p.cols)
    p.count:ClearAllPoints(); p.count:SetPoint("TOPRIGHT", p, "TOPLEFT", p.W - 8, -6)
    p.empty:SetWidth(p.W); p.empty.text:SetWidth(p.W - 24)
    for _, card in ipairs(p.cards) do
        card:SetWidth(p.colW)
        for _, row in ipairs(card.rows) do row:SetWidth(p.colW - 16) end
    end
    if ns.Hub and ns.Hub.New and ns.Hub.New() then
        for _, card in ipairs(p.cards) do pcall(ns.Hub.Kit.Look, card, true) end
        pcall(ns.Hub.Kit.Look, p.empty, true)
    end
end

-- Quantas linhas por cartão cabem com n cartões (3.57): na altura de sempre, SHOW.
local function RowsFor(p, n)
    if not p.grow then return SHOW end
    local lines = math.max(1, math.ceil(n / (p.cols or 2)))
    local per = math.floor(((p.H or 538) + TOP) / lines) - CARD_GAP
    local extra = math.floor((per - CARD_H) / ROW_H)
    return math.max(SHOW, math.min(MAX_SHOW, SHOW + extra))
end

local function FillRow(row, e)
    row.entry = e
    row.icon:SetTexture(e.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    local right = 0
    row.on:Hide(); row.sub:Show()
    if e.feature then
        local on = FeatureOn(e.feature)
        if on then
            row.sub:SetWidth(0)
            row.sub:SetText(ns.C.good .. T("st_on") .. "|r")
        else
            row.sub:SetText(""); row.sub:Hide()
            row.on:SetText(T("st_turn_on")); row.on:Show()
            right = 76
        end
    end
    if right == 0 then
        local subText = e.feature and (ns.C.good .. T("st_on") .. "|r") or (e.sub or "")
        row.sub:SetWidth(0)
        local max = e.cmd and 230 or SUB_MAX
        Fit(row.sub, subText, max, true)
        local ok, w = pcall(row.sub.GetStringWidth, row.sub)
        w = ok and type(w) == "number" and math.min(max, math.ceil(w * 1.02) + 2) or max
        row.sub:SetWidth(w)
        right = w + 12
    end
    local nameW = (row:GetWidth() or ROW_W) - 24 - right - 4
    if type(nameW) ~= "number" or nameW ~= nameW then nameW = ROW_W - 24 - right - 4 end
    row.name:SetWidth(nameW)
    Fit(row.name, e.text or "", nameW)
    ns.Hub.Kit.Underline(row, row.name, e.sheet == true) -- 3.86: resultado que abre a ficha
    row.full = e.text
    row:Show()
end

function Search.Refresh(p)
    p = p or page
    if not p then return end
    local cols, colW, PW = p.cols or 2, p.colW or COL_W, p.W or W
    local result = Search.Run(current)
    local show = RowsFor(p, #result.cards)
    if show > SHOW and #result.cards > 0 then result = Search.Run(current, show) end
    p.result = result
    for _, card in ipairs(p.cards) do card:Hide() end
    p.empty:Hide()
    p.title:SetWidth(PW - 200)
    Fit(p.title, string.format(T("sr_title"), result.query), PW - 200)
    if result.short then
        p.count:SetText("")
        p.empty.title:SetText(T("hub_search")); p.empty.sub:SetText("")
        p.empty.text:SetText(T("sr_short"))
        p.empty:Show()
        return
    end
    p.count:SetText(string.format(ns.TN("sr_count", result.total), result.total))
    if result.total == 0 then
        p.empty.title:SetText(T("hub_search"))
        p.empty.sub:SetText("")
        p.empty.text:SetText(T("sr_none_hint"))
        Fit(p.title, string.format(T("sr_none"), result.query), PW - 200)
        p.empty:Show()
        return
    end
    for i, data in ipairs(result.cards) do
        local index
        for c, def in ipairs(CARDS) do if def.key == data.key then index = c end end
        local card = p.cards[index]
        local col, line = (i - 1) % cols, math.floor((i - 1) / cols)
        local cardH = CARD_H + (show - SHOW) * ROW_H
        card:ClearAllPoints()
        card:SetPoint("TOPLEFT", col * (colW + GAP), TOP - line * (cardH + CARD_GAP))
        card:SetHeight(cardH)
        card.more:ClearAllPoints(); card.more:SetPoint("TOPLEFT", 32, ROW_TOP - show * ROW_H - 2)
        card.title:SetText(T("sr_c_" .. data.key))
        card.sub:SetText(tostring(data.total))
        for r, row in ipairs(card.rows) do
            local e = data.list[r]
            if e then FillRow(row, e) else row.entry = nil; row.full = nil; row:Hide() end
        end
        local more = data.total - #data.list
        if more > 0 then card.more:SetText(string.format(ns.TN("sr_more", more), more)); card.more:Show() else card.more:Hide() end
        card.key = data.key
        card:Show()
    end
end

---------------------------------------------------------------------------
-- Opção e comando
---------------------------------------------------------------------------

function Search.SetEnabled(value)
    local db = DB()
    if not db then return end
    db.hubSearch = value and true or false
    ns.Print(T(db.hubSearch and "sr_on" or "sr_off"))
    if not db.hubSearch and ns.Hub and ns.Hub.Current() == "search" then ns.Hub.Select("home", "new") end
    if ns.Hub and ns.Hub.Refresh then pcall(ns.Hub.Refresh) end
    if ns.RefreshOptions then ns.RefreshOptions() end
end

-- Resposta no chat: uma linha por cartão, até SHOW nomes.
function Search.PrintResult(text)
    local result = Search.Run(text)
    if result.short then ns.Print(T("sr_short")) return 0 end
    if result.total == 0 then
        ns.Print(string.format(T("sr_none"), result.query))
        return 0
    end
    ns.Print(string.format(T("sr_chat_head"), result.query, string.format(ns.TN("sr_count", result.total), result.total)))
    for _, data in ipairs(result.cards) do
        local names = {}
        for i, e in ipairs(data.list) do names[i] = e.text end
        local line = table.concat(names, ", ")
        local more = data.total - #data.list
        if more > 0 then line = line .. " (" .. string.format(ns.TN("sr_more", more), more) .. ")" end
        line = string.gsub(line, "|", "||")
        ns.Print(string.format(T("sr_chat_line"), T("sr_c_" .. data.key), line))
    end
    return result.total
end

local SWITCH = { ligar = true, on = true, desligar = false, off = false }

function Search.HandleCommand(rest)
    rest = type(rest) == "string" and rest or ""
    if #rest > 400 then ns.Print(T("sr_usage")) return end
    local word = string.lower(string.match(rest, "^%s*(%a*)%s*$") or "")
    if SWITCH[word] ~= nil then Search.SetEnabled(SWITCH[word]) return end
    if string.match(rest, "^%s*$") then
        if ns.Hub and ns.Hub.Enabled() and Search.Enabled() then
            Search.Open("")
            local hub = ns.Hub.Frame()
            if hub and hub.searchBox then hub.searchBox:SetFocus() end
        else
            ns.Print(T("sr_usage"))
        end
        return
    end
    if ns.Hub and ns.Hub.Enabled() and Search.Enabled() then
        Search.Open(rest)
    else
        if Search.PrintResult(rest) > 0 and ns.Hub and not ns.Hub.Enabled() then ns.Print(T("sr_chat_hub")) end
    end
end
