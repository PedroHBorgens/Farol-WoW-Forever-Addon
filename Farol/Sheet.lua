-- Farol — ficha do personagem (3.83): clicar num personagem abre, dentro da seção Personagens da Central, uma tela só
-- com o que o Farol já anotou dele: descanso, profissões, correio, tarefas, instâncias e itens. Só junta e mostra:
-- nada novo é lido do jogo, salvo ou enviado. Função desligada = o cartão diz isso e oferece "Ligar".
-- Farol — character sheet (3.83): everything Farol already noted about one of your characters on one screen.

local _, ns = ...
local T = ns.T
local Sheet = {}
ns.Sheet = Sheet

local STR = ns.STRINGS
do
    local pt = {
        fc_prev_tip = "Personagem anterior", fc_next_tip = "Próximo personagem",
        fc_row_tip = "Clique: ver tudo deste personagem.", fc_hint = "clique: abrir a ficha",
        fc_waiting = "Esperando por você", fc_nothing = "Nada esperando neste personagem",
        fc_nothing_d = "Correio, descanso, tarefas e profissões em dia, pelo que o Farol anotou.",
        fc_you = "Você está jogando com este personagem", fc_you_d = "Os números abaixo são os de agora.",
        fc_c_rest = "Descanso e lugar", fc_c_profs = "Profissões", fc_c_mail = "Correio", fc_c_tasks = "Tarefas",
        fc_c_locks = "Instâncias salvas", fc_c_items = "Itens",
        fc_rest = "XP descansado", fc_full_in = "Cheio em", fc_bind = "Pedra de Regresso", fc_seen = "Visto",
        fc_off = "Desligado. Ligue para ver aqui.", fc_on = "Ligar",
        fc_login = "Entre com este personagem", fc_login2 = "para o Farol anotar.",
        fc_mail_login = "Abra a caixa de correio com", fc_mail_login2 = "este personagem para anotar.",
        fc_prof_none = "Nenhuma profissão.", fc_recipes = "Receitas anotadas",
        fc_mail_none = "Nenhuma carta com itens ou ouro.", fc_mail_n = "%d cartas", fc_mail_n_1 = "1 carta",
        fc_mail_first = "Vence primeiro", fc_mail_items = "Itens diferentes", fc_mail_gold = "Ouro",
        fc_task_none = "Nenhuma tarefa na lista.", fc_daily = "Diárias", fc_weekly = "Semanais", fc_of = "%d de %d",
        fc_missing = "Falta: %s", fc_left = "faltam %d", fc_left_1 = "falta 1", fc_alldone = "tudo feito",
        fc_lock_none = "Nenhuma instância salva.", fc_lock_saved = "salva", fc_lock_reset = "Reseta em",
        fc_items = "Itens diferentes", fc_bank = "Banco visto", fc_never = "nunca",
        fc_open_profs = "Abrir Profissões", fc_open_mail = "Abrir Correio", fc_open_tasks = "Abrir Checklist",
        fc_open_items = "Ver os itens dele",
        wh_only = "Itens de %s", wh_everyone = "Ver de todos",
        news_sheet = "Ficha do personagem: na Central, clique num personagem (em Personagens, na Busca ou em Quem jogar agora) e veja tudo dele numa tela só",
    }
    local en = {
        fc_prev_tip = "Previous character", fc_next_tip = "Next character",
        fc_row_tip = "Click: see everything about this character.", fc_hint = "click: open the sheet",
        fc_waiting = "Waiting for you", fc_nothing = "Nothing waiting on this character",
        fc_nothing_d = "Mail, rest, tasks and professions are fine, from what Farol noted.",
        fc_you = "You are playing this character", fc_you_d = "The numbers below are live.",
        fc_c_rest = "Rest and place", fc_c_profs = "Professions", fc_c_mail = "Mail", fc_c_tasks = "Tasks",
        fc_c_locks = "Saved instances", fc_c_items = "Items",
        fc_rest = "Rested XP", fc_full_in = "Full in", fc_bind = "Hearthstone", fc_seen = "Seen",
        fc_off = "Off. Turn it on to see it here.", fc_on = "Turn on",
        fc_login = "Log in with this character", fc_login2 = "so Farol can note it.",
        fc_mail_login = "Open the mailbox with", fc_mail_login2 = "this character to note it.",
        fc_prof_none = "No professions.", fc_recipes = "Noted recipes",
        fc_mail_none = "No mail with items or gold.", fc_mail_n = "%d letters", fc_mail_n_1 = "1 letter",
        fc_mail_first = "First to expire", fc_mail_items = "Different items", fc_mail_gold = "Gold",
        fc_task_none = "No tasks on the list.", fc_daily = "Daily", fc_weekly = "Weekly", fc_of = "%d of %d",
        fc_missing = "Missing: %s", fc_left = "%d left", fc_left_1 = "1 left", fc_alldone = "all done",
        fc_lock_none = "No saved instances.", fc_lock_saved = "saved", fc_lock_reset = "Resets in",
        fc_items = "Different items", fc_bank = "Bank seen", fc_never = "never",
        fc_open_profs = "Open Professions", fc_open_mail = "Open Mail", fc_open_tasks = "Open Checklist",
        fc_open_items = "See its items",
        wh_only = "Items of %s", wh_everyone = "Show everyone",
        news_sheet = "Character sheet: in the hub, click a character (in Characters, Search or Who to play next) and see everything about it on one screen",
    }
    for k, v in pairs(pt) do STR.pt[k] = v end
    for k, v in pairs(en) do STR.en[k] = v end
end

local current -- nome do personagem da ficha aberta (só na sessão)
local TOP, GAP, CARD_H, STRIP_H = 30, 10, 190, 40

-- Leitura de outro módulo: erro ou módulo ausente = nil, nunca quebra a tela.
local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if ok then return a, b end
    return nil
end
local function On(mod) return ns[mod] and Try(ns[mod].Enabled) == true end
local function Money(n) return ns.FormatMoney and ns.FormatMoney(n) or tostring(n) end
local function When(t) return type(t) == "number" and ns.FormatWhen and ns.FormatWhen(t) or "--" end
local function Dim(text) return { ns.C.dim .. text .. "|r", "", small = true, fit = true } end
local function Good(text) return ns.C.good .. text .. "|r" end
local function Warn(text) return ns.C.warn .. text .. "|r" end
local function ByName(list, name)
    for _, c in ipairs(type(list) == "table" and list or {}) do if c.name == name then return c end end
end
local function Left(seconds)
    if type(seconds) ~= "number" or seconds ~= seconds or seconds < 0 or seconds > 3650 * 86400 then return "--" end
    seconds = math.floor(seconds)
    if seconds >= 86400 then return string.format("%dd %dh", math.floor(seconds / 86400), math.floor(seconds % 86400 / 3600)) end
    return ns.FormatDuration and ns.FormatDuration(seconds) or (math.floor(seconds / 60) .. " min")
end

---------------------------------------------------------------------------
-- As linhas de cada cartão: rows, subtítulo e estado ("off" = função desligada, botão "Ligar")
---------------------------------------------------------------------------

local ROWS = {}

function ROWS.rest(c)
    local rows = {}
    if c.pct then
        rows[1] = { T("fc_rest"), c.full and Good(string.format(T("hub_rest_full"), c.pct)) or (c.pct .. "%") }
        rows[2] = { bar = math.max(0, math.min(1, c.pct / 150)), color = c.full and ns.C.good or { 0.3, 0.44, 0.72 } }
        if not c.current and not c.full and c.eta then rows[#rows + 1] = { T("fc_full_in"), Left(c.eta) } end
    else
        rows[1] = { T("fc_rest"), "--" }
    end
    rows[#rows + 1] = { T("fc_seen"), c.current and T("hub_now") or When(c.t) }
    rows[#rows + 1] = { T("fc_bind"), c.bind and "" or "--" }
    if c.bind then rows[#rows + 1] = Dim(c.bind) end
    return rows
end

function ROWS.profs(c, realm)
    if not On("Trades") then return nil, nil, "off" end
    local entry = ByName((Try(ns.Trades.Table) or {}).chars, c.name)
    if not entry then return { Dim(T("fc_login")), Dim(T("fc_login2")) } end
    local rows = {}
    for i, p in ipairs(entry.profs) do
        if i > 5 then break end
        local level = p.s .. "/" .. p.m
        rows[#rows + 1] = { p.n, p.train and Warn(level .. " · " .. T("tr_train")) or level, name = true }
    end
    if #rows == 0 then rows[1] = Dim(T("fc_prof_none")) end
    local n = On("Recipes") and Try(ns.Recipes.Count, realm, c.name) or 0
    if n > 0 then rows[#rows + 1] = { T("fc_recipes"), tostring(n) } end
    return rows
end

function ROWS.mail(c, realm)
    if not On("Mail") then return nil, nil, "off" end
    local entry = ByName(Try(ns.Mail.RealmChars), c.name)
    if not entry then return { Dim(T("fc_mail_login")), Dim(T("fc_mail_login2")) } end
    local now = ns.Mail.clock and ns.Mail.clock() or time()
    local n, gold, first = 0, 0, nil
    for _, letter in ipairs(entry.info.l) do
        if letter.x > now then
            n, gold = n + 1, gold + (letter.g or 0)
            if not first or letter.x < first then first = letter.x end
        end
    end
    local seen = { T("fc_seen"), When(entry.info.t) }
    if n == 0 then return { Dim(T("fc_mail_none")), seen } end
    local items = 0
    for _ in pairs(Try(ns.Mail.Items, realm, c.name) or {}) do items = items + 1 end
    local rows = { { T("fc_mail_first"), Try(ns.Mail.Expiry, first) or "--" } }
    if items > 0 then rows[#rows + 1] = { T("fc_mail_items"), tostring(items) } end
    if gold > 0 then rows[#rows + 1] = { T("fc_mail_gold"), Money(gold) } end
    rows[#rows + 1] = seen
    return rows, string.format(ns.TN("fc_mail_n", n), n)
end

function ROWS.tasks(c)
    if not On("Checklist") then return nil, nil, "off" end
    local e = ByName((Try(ns.Checklist.Grid) or {}).chars, c.name)
    if not e then return { Dim(T("fc_login")), Dim(T("fc_login2")) } end
    local rows = {}
    local function Add(key, done, total)
        if total == 0 then return end
        local text = string.format(T("fc_of"), done, total)
        rows[#rows + 1] = { T(key), done == total and Good(text) or text }
    end
    Add("fc_daily", e.dd, e.dt); Add("fc_weekly", e.wd, e.wt)
    if #rows == 0 then return { Dim(T("fc_task_none")) } end
    local left = e.dt - e.dd + e.wt - e.wd
    for i = 1, math.min(3, #e.todo) do rows[#rows + 1] = Dim(string.format(T("fc_missing"), e.todo[i])) end
    return rows, left > 0 and string.format(ns.TN("fc_left", left), left) or T("fc_alldone")
end

function ROWS.locks(c)
    local rows = {}
    for i, l in ipairs(c.locks or {}) do
        if i > 3 then break end
        rows[#rows + 1] = { l.n or "", l.k and l.b and string.format(T("hub_bosses"), l.k, l.b) or T("fc_lock_saved"), name = true }
        rows[#rows + 1] = { ns.C.dim .. T("fc_lock_reset") .. "|r", Left(l.left) }
    end
    if #rows == 0 then return { Dim(T("fc_lock_none")) } end
    return rows, #c.locks > 3 and tostring(#c.locks) or nil
end

function ROWS.items(c, realm)
    if not ns.Where then return { Dim("--") } end
    local entry = ByName(Try(ns.Where.RealmChars), c.name)
    if not entry then return { Dim(T("fc_login")), Dim(T("fc_login2")) }, nil, "none" end
    return { { T("fc_items"), tostring(Try(ns.Where.Count, realm, c.name) or 0) },
        { T("fc_bank"), entry.info.kt and When(entry.info.kt) or Warn(T("fc_never")) } }
end

-- Ordem na tela; mod = módulo do "Ligar"; open = botão que leva à tela completa.
local CARDS = {
    { key = "rest", icon = "clock" },
    { key = "profs", icon = "profs", mod = "Trades", open = function() ns.Hub.Select("trades") end },
    { key = "mail", icon = "mail", mod = "Mail", open = function() ns.Hub.Select("mail") end },
    { key = "tasks", icon = "tasks", mod = "Checklist", open = function() ns.Hub.Select("checklist") end },
    { key = "locks", icon = "runs" },
    { key = "items", icon = "where", open = function() ns.Where.Open("", current) end },
}

---------------------------------------------------------------------------
-- A tela
---------------------------------------------------------------------------

local function Button(parent, name, w, text, onClick, tip)
    local b = CreateFrame("Button", name, parent, "UIPanelButtonTemplate")
    b:SetSize(w, 22); if text then b:SetText(text) end
    b:SetScript("OnClick", onClick)
    if tip then
        b:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(T(tip), 1, 1, 1); GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    return b
end

-- Os seis cartões, cada um com um botão embaixo (também usados pela ficha do item, ItemSheet.lua).
function Sheet.AddCards(f, defs, titles, names, refresh)
    local Hub = ns.Hub
    f.cards = {}
    for i, def in ipairs(defs) do
        local card = Hub.SheetKit.Card(f, 0, 0, 248, CARD_H, titles .. def.key, nil)
        card.def = def
        if card.SetHighlightTexture then card:SetHighlightTexture("") end -- o cartão não é um botão; só o de baixo
        card.go = Button(card, names .. def.key, 170, nil, function()
            if card.farolOff then
                Try(ns[def.mod] and ns[def.mod].SetEnabled, true) -- o caminho de sempre do módulo; só no clique
                refresh()
            elseif card.farolAct then
                Try(card.farolAct)
                refresh()
            elseif def.open then
                def.open()
            end
        end)
        card.go:SetPoint("BOTTOMLEFT", 12, 10)
        f.cards[i] = card
    end
end

-- rows[chave](...) devolve linhas, subtítulo, estado ("off" = desligada, "none" = sem botão) e ação { texto, função }.
function Sheet.DrawCards(f, rows, open, ...)
    local Hub = ns.Hub
    for _, card in ipairs(f.cards) do
        local def = card.def
        local ok, list, sub, state, act = pcall(rows[def.key], ...)
        if not ok then list, sub, state, act = { { "--", "" } }, nil, nil, nil end -- um cartão com problema não derruba os outros
        card.farolOff, card.farolAct = state == "off", act and act[2] or nil
        Hub.SheetKit.Set(card, list or { Dim(T("fc_off")) }, sub)
        if card.farolOff then
            card.go:SetText(T("fc_on")); Hub.Kit.Skin(card.go, "primary"); card.go:Show()
        elseif state ~= "none" and (act or def.open) then
            card.go:SetText(act and act[1] or T(open .. def.key)); Hub.Kit.Skin(card.go, "normal"); card.go:Show()
        else
            card.go:Hide()
        end
    end
end

local function Build(page)
    local Hub = ns.Hub
    local f = CreateFrame("Frame", "FarolSheet", page)
    f:SetPoint("TOPLEFT", 0, 0)
    page.sheet = f
    f.name = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    f.name:SetPoint("TOPLEFT", 4, -3); f.name:SetJustifyH("LEFT")
    if f.name.SetWordWrap then f.name:SetWordWrap(false) end
    f.level = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    f.level:SetPoint("LEFT", f.name, "RIGHT", 8, 0); f.level:SetJustifyH("LEFT")
    f.next = Button(f, "FarolSheetNext", 26, ">", function() Sheet.Step(1) end, "fc_next_tip")
    f.next:SetPoint("TOPRIGHT", 0, 0)
    f.prev = Button(f, "FarolSheetPrev", 26, "<", function() Sheet.Step(-1) end, "fc_prev_tip")
    f.prev:SetPoint("TOPRIGHT", -32, 0)
    f.gold = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    f.gold:SetPoint("TOPRIGHT", -70, -4); f.gold:SetJustifyH("RIGHT")
    f.strip = Hub.Kit.Card(f, 0, -TOP, 100, STRIP_H)
    f.strip.title:SetFontObject("GameFontNormal")
    f.strip.title:ClearAllPoints(); f.strip.title:SetPoint("TOPLEFT", 12, -7)
    f.why = f.strip:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.why:SetPoint("TOPLEFT", 12, -23); f.why:SetJustifyH("LEFT")
    if f.why.SetWordWrap then f.why:SetWordWrap(false) end
    Sheet.AddCards(f, CARDS, "fc_c_", "FarolSheetGo_", function() Hub.Refresh() end)
    Sheet.Layout(page, page.W or 770)
    return f
end

-- 3 colunas em toda largura (a página nunca tem menos que o tamanho de sempre).
function Sheet.Layout(page, W)
    if page.sheet then Sheet.Place(page.sheet, W) end
end
function Sheet.Place(f, W)
    local Hub = ns.Hub
    f.W = W
    f:SetSize(W, TOP + STRIP_H + GAP * 2 + CARD_H * 2)
    f.strip:SetWidth(W)
    local cw = math.floor((W - GAP * 2) / 3)
    for i, card in ipairs(f.cards) do
        local col, line = (i - 1) % 3, math.floor((i - 1) / 3)
        card:ClearAllPoints()
        card:SetPoint("TOPLEFT", col * (cw + GAP), -(TOP + STRIP_H + GAP + line * (CARD_H + GAP)))
        card:SetWidth(cw); card.farolW = cw; card.farolHomeSig = nil
        if card.line then card.line:SetWidth(cw - 20) end
        Hub.Kit.Look(card, Hub.New(), card.def.icon)
    end
end

local function List()
    local list = Try(ns.CharDetails)
    return type(list) == "table" and list or {}
end

-- Chamada pelo RefreshChars da Central: true = a ficha está na tela e a lista fica escondida.
function Sheet.Show(page)
    local c = current and ByName(List(), current)
    if not c then
        current = nil
        if page.sheet then page.sheet:Hide() end
        page.table:Show(); page.locks:Show(); page.rest:Show()
        return false
    end
    local Hub = ns.Hub
    local f = page.sheet or Build(page)
    page.banner:Hide(); page.table:Hide(); page.locks:Hide(); page.rest:Hide(); page.askBox:Hide()
    f:Show()
    local _, realm = Try(ns.CurrentCharacter)
    local W = f.W
    f.gold:SetText(Money(c.gold or 0))
    f.level:SetText(c.level and string.format(T("hub_level"), c.level) or "")
    local gw = (Try(f.gold.GetStringWidth, f.gold) or 100) * 1.15
    local lw = (Try(f.level.GetStringWidth, f.level) or 60) * 1.15
    local room = math.max(60, W - 4 - 70 - gw - lw - 24)
    f.name:SetWidth(room); ns.Search.Fit(f.name, c.name, room)
    f.name:SetWidth(math.min(room, math.ceil((Try(f.name.GetStringWidth, f.name) or room) * 1.18) + 2))
    if #List() > 1 then f.prev:Show(); f.next:Show() else f.prev:Hide(); f.next:Hide() end
    -- O que está esperando: as mesmas contas do Quem jogar agora (só leitura; não precisa do cartão da Início)
    local title, text = T("fc_nothing"), T("fc_nothing_d")
    if c.current then
        title, text = T("fc_you"), T("fc_you_d")
    else
        local e = ns.Who and ByName(Try(ns.Who.List), c.name)
        if e and #e.reasons > 0 then
            local parts = {}
            for i, r in ipairs(e.reasons) do parts[i] = r.text end
            title, text = T("fc_waiting"), table.concat(parts, " · ")
        end
    end
    f.strip.title:SetText(title)
    Hub.SheetKit.FitParts(f.why, text, W - 24, f.strip)
    Sheet.DrawCards(f, ROWS, "fc_open_", c, realm)
    return true
end

-- Peças para a ficha do item (ItemSheet.lua)
Sheet.Util = { Try = Try, On = On, When = When, Dim = Dim, Good = Good, Warn = Warn, Button = Button }

function Sheet.Current() return current end
function Sheet.Forget() current = nil end -- outra seção (ou o botão da lateral): volta para a lista

function Sheet.Has(name) return type(name) == "string" and ByName(List(), name) ~= nil end

-- Mostra a ficha na página já aberta, sem mexer no caminho (usado pelo Voltar da Central, 3.85).
function Sheet.Put(name)
    current = Sheet.Has(name) and name or nil
    ns.Hub.Refresh()
end

function Sheet.Step(step)
    local list = List()
    for i, c in ipairs(list) do
        if c.name == current then
            current = list[(i - 1 + step) % #list + 1].name
            break
        end
    end
    ns.Hub.Refresh()
end

-- Abre a ficha de um personagem deste reino. Nome desconhecido = a lista de Personagens.
function Sheet.Open(name)
    local Hub = ns.Hub
    if not (Hub and Hub.Enabled and Hub.Enabled()) then return false end
    local shown = Hub.Frame and Hub.Frame() and Hub.Frame():IsShown()
    local list = not shown or Hub.Current() == "chars"
    if not shown then Hub.Open("chars") elseif not list then Hub.Select("chars") end
    if list and current ~= name and (current or Sheet.Has(name)) then Hub.Step() end -- 3.85: o Voltar leva de volta à lista
    Sheet.Put(name)
    return current ~= nil
end
