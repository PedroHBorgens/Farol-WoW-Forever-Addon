-- Farol - Para onde vai o ouro (3.68): os gastos separados por categoria — consertos, compras no comerciante,
-- treinamento, voos, correio, casa de leilões e outros — na sessão, hoje, nos últimos 7 e 30 dias, com o saldo.
-- O jogo não diz o motivo de cada gasto: o Farol deduz pela janela do jogo aberta quando o ouro diminuiu, então é
-- uma ESTIMATIVA (dito na janela, no tooltip e no chat). Com a opção db.spendLog ligada (desligada, regra 8). Só
-- leitura: nunca compra, conserta, voa, envia nem dá lance; nada é enviado.
-- Farol - Where the gold goes (3.68): spending by category, an estimate made from the game window that was open.
--
-- FarolDB.spendDays = { {k = AAAAMMDD, g = ganhou, r = consertos, b = compras, t = treinamento, f = voos,
-- m = correio, a = leilão, o = outros} } (só números em cobre, máx. 30 dias, crescente, sem dia repetido).
-- A sessão fica só na memória. Nenhum nome de item, NPC ou destinatário é guardado.
local _, ns = ...

local Spend = {}
ns.Spend = Spend

local STRINGS = {
    pt = {
        gs_title       = "Para onde vai o ouro",
        gs_sub         = "estimativa pelos gastos que o Farol viu",
        gs_col_cat     = "GASTO",
        gs_col_session = "SESSÃO",
        gs_col_today   = "HOJE",
        gs_col_week    = "7 DIAS",
        gs_col_month   = "30 DIAS",
        gs_cat_r       = "Consertos",
        gs_cat_b       = "Compras no comerciante",
        gs_cat_t       = "Treinamento",
        gs_cat_f       = "Voos",
        gs_cat_m       = "Correio",
        gs_cat_a       = "Casa de leilões",
        gs_cat_o       = "Outros",
        gs_short_r = "consertos", gs_short_b = "compras", gs_short_t = "treino", gs_short_f = "voos",
        gs_short_m = "correio", gs_short_a = "leilão", gs_short_o = "outros",
        gs_spent       = "Total gasto",
        gs_gained      = "Ganhou",
        gs_net         = "Saldo",
        gs_est         = "estimativa",
        gs_est_button  = "Por que estimativa?",
        gs_tip_title   = "Por que é uma estimativa",
        gs_tip_1       = "O jogo não informa o motivo de cada gasto: o Farol olha qual janela do jogo estava aberta quando o ouro diminuiu.",
        gs_tip_2       = "Conserto e compra no comerciante são separados pelo custo de conserto antes e depois do gasto.",
        gs_tip_3       = "Voo conta até 2 segundos depois de fechar o mapa de voo.",
        gs_tip_4       = "Vendas e lances devolvidos do leilão chegam pelo correio e contam como ganho: não diminuem o gasto.",
        gs_tip_5       = "Gastos fora dessas janelas ficam em Outros. Só conta o que aconteceu com a função ligada.",
        gs_foot        = "Os valores são uma estimativa: passe o mouse em \"Por que estimativa?\" ou numa linha para saber mais. Barras = parte de cada gasto nos 30 dias.",
        gs_row_tip     = "%s nos últimos 30 dias: %s (%d%% dos gastos)",
        gs_empty       = "Nenhum gasto visto ainda. Os números aparecem quando o ouro diminuir com a função ligada.",
        gs_off_title   = "Para onde vai o ouro desligado",
        gs_off_text    = "Ligue a função e o Farol separa seus gastos por categoria (consertos, compras, treinamento,\nvoos, correio, leilão e outros), na sessão, hoje e nos últimos 7 e 30 dias. É uma estimativa:\no jogo não diz o motivo de cada gasto, então o Farol olha qual janela estava aberta.",
        gs_turn_on     = "Ligar gastos",
        gs_clear       = "Limpar gastos",
        gs_clear_ask   = "Apagar %d dias?", gs_clear_ask_1 = "Apagar %d dia?",
        gs_cleared     = "Para onde vai o ouro: gastos apagados.",
        gs_on          = "Para onde vai o ouro ligado: os gastos aparecem a partir de agora (/farol gastos). Os valores são uma estimativa.",
        gs_off         = "Para onde vai o ouro desligado (os dias anotados continuam até você limpar).",
        gs_usage       = "uso: /farol gastos [ligar||desligar||limpar]",
        gs_off_hint    = "Para onde vai o ouro está desligado: /farol gastos ligar",
        gs_chat_head   = "Para onde vai o ouro (estimativa):",
        gs_chat_line   = "  %s — sessão %s · hoje %s · 7 dias %s · 30 dias %s",
        gs_chat_net    = "  Saldo: sessão %s · hoje %s · 7 dias %s · 30 dias %s",
        gs_chat_none   = "Para onde vai o ouro: nenhum gasto visto ainda.",
        gs_chat_note   = "  Estimativa: o jogo não diz o motivo de cada gasto; o Farol olha qual janela estava aberta.",
        gs_tt_title    = "Gastos nesta sessão (estimativa)",
        gs_tt_most     = "   mais em %s",
        gs_tt_note     = "Estimativa: o Farol deduz cada gasto pela janela aberta na hora.",
        wk_spend       = "Gastos",
        hub_spend      = "Gastos",
        hub_st_spend   = "hoje %s · sessão %s",
        tool_hub_spend_desc = "Para onde vai o ouro: gastos por categoria (consertos, compras, treinamento, voos, correio, leilão), uma estimativa.",
        help_spend     = "  /farol gastos         - para onde vai o ouro: gastos por categoria, uma estimativa (ligar/desligar/limpar)",
        news_spend     = "Para onde vai o ouro: seus gastos por categoria (consertos, compras, treinamento, voos, correio, leilão e outros) na sessão, hoje e em 7 e 30 dias, uma estimativa pela janela aberta, na Central e no /farol gastos — desligado (ligue em Central › Gastos)",
        st_spend       = "Para onde vai o ouro", st_spend_d = "gastos por tipo (estimativa)",
    },
    en = {
        gs_title       = "Where the gold goes",
        gs_sub         = "an estimate from the spending Farol saw",
        gs_col_cat     = "SPENDING",
        gs_col_session = "SESSION",
        gs_col_today   = "TODAY",
        gs_col_week    = "7 DAYS",
        gs_col_month   = "30 DAYS",
        gs_cat_r       = "Repairs",
        gs_cat_b       = "Vendor purchases",
        gs_cat_t       = "Training",
        gs_cat_f       = "Flights",
        gs_cat_m       = "Mail",
        gs_cat_a       = "Auction house",
        gs_cat_o       = "Other",
        gs_short_r = "repairs", gs_short_b = "purchases", gs_short_t = "training", gs_short_f = "flights",
        gs_short_m = "mail", gs_short_a = "auctions", gs_short_o = "other",
        gs_spent       = "Total spent",
        gs_gained      = "Gained",
        gs_net         = "Balance",
        gs_est         = "estimate",
        gs_est_button  = "Why an estimate?",
        gs_tip_title   = "Why this is an estimate",
        gs_tip_1       = "The game does not say why gold was spent: Farol looks at which game window was open when your gold went down.",
        gs_tip_2       = "Repairs and vendor purchases are told apart by the repair cost before and after the spending.",
        gs_tip_3       = "A flight counts up to 2 seconds after the flight map closes.",
        gs_tip_4       = "Auction sales and returned bids arrive by mail and count as gains: they do not lower the spending.",
        gs_tip_5       = "Spending outside these windows goes to Other. Only what happened with the feature on counts.",
        gs_foot        = "The values are an estimate: hover \"Why an estimate?\" or a row to learn more. Bars = each kind's share of the 30 days.",
        gs_row_tip     = "%s in the last 30 days: %s (%d%% of the spending)",
        gs_empty       = "No spending seen yet. The numbers show up when your gold goes down with the feature on.",
        gs_off_title   = "Where the gold goes is off",
        gs_off_text    = "Turn it on and Farol splits your spending by kind (repairs, purchases, training, flights,\nmail, auction house and other), for the session, today and the last 7 and 30 days. It is an\nestimate: the game does not say why gold was spent, so Farol looks at which window was open.",
        gs_turn_on     = "Turn spending on",
        gs_clear       = "Clear spending",
        gs_clear_ask   = "Delete %d days?", gs_clear_ask_1 = "Delete %d day?",
        gs_cleared     = "Where the gold goes: spending deleted.",
        gs_on          = "Where the gold goes on: spending shows up from now on (/farol spending). The values are an estimate.",
        gs_off         = "Where the gold goes off (the noted days stay until you clear them).",
        gs_usage       = "usage: /farol spending [on||off||clear]",
        gs_off_hint    = "Where the gold goes is off: /farol spending on",
        gs_chat_head   = "Where the gold goes (estimate):",
        gs_chat_line   = "  %s — session %s · today %s · 7 days %s · 30 days %s",
        gs_chat_net    = "  Balance: session %s · today %s · 7 days %s · 30 days %s",
        gs_chat_none   = "Where the gold goes: no spending seen yet.",
        gs_chat_note   = "  Estimate: the game does not say why gold was spent; Farol looks at which window was open.",
        gs_tt_title    = "Spent this session (estimate)",
        gs_tt_most     = "   most on %s",
        gs_tt_note     = "Estimate: Farol guesses each spending from the window open at the time.",
        wk_spend       = "Spending",
        hub_spend      = "Spending",
        hub_st_spend   = "today %s · session %s",
        tool_hub_spend_desc = "Where the gold goes: spending by kind (repairs, purchases, training, flights, mail, auction house), an estimate.",
        help_spend     = "  /farol spending       - where the gold goes: spending by kind, an estimate (on/off/clear)",
        news_spend     = "Where the gold goes: your spending by kind (repairs, purchases, training, flights, mail, auction house and other) for the session, today and 7 and 30 days, an estimate from the open window, in the hub and with /farol spending — off (turn it on in Hub › Spending)",
        st_spend       = "Where the gold goes", st_spend_d = "spending by kind (estimate)",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function Print(msg) ns.Print(msg) end
local function DB() return ns.GetDB and ns.GetDB() end

local MAX_DAYS = 30
local MAX = 1e12            -- cobre: limite de qualquer número salvo
local TTL = 30              -- s: os totais são refeitos no máximo a cada 30 s (ou com Spend.Touch)
local TAXI_GRACE = 2        -- s: gasto até 2 s depois de fechar o mapa de voo ainda é o voo
local REPAIR_GRACE = 1      -- s: a durabilidade que chega até 1 s depois do gasto ainda decide se foi conserto
Spend.CATS = { "r", "b", "t", "f", "m", "a", "o" }
local FIELDS = { "g", "r", "b", "t", "f", "m", "a", "o" }

local function Num(v, lo, hi)
    if type(v) ~= "number" or v ~= v or v < lo or v > hi then return nil end
    if ns.IsSecret and ns.IsSecret(v) then return nil end
    return v
end
local function Int(v, lo, hi)
    v = Num(v, lo, hi)
    if not v or v ~= math.floor(v) then return nil end
    return v
end
local function Clock()
    local ok, t = pcall(Spend.clock or time)
    if ok and type(t) == "number" and t == t and t > 0 and t < 4102444800 then return math.floor(t) end
    return nil
end
local function Now() -- relógio da sessão, em pcall (janelas de tempo curtas)
    local ok, t = pcall(Spend.gameClock or GetTime)
    if ok and type(t) == "number" and t == t and t >= 0 and t < 1e10 then return t end
    return nil
end
local function DayKey(t)
    if not t then return nil end
    local ok, k = pcall(date, "%Y%m%d", t)
    k = ok and tonumber(k)
    return Int(k, 19700101, 29991231)
end
Spend.DayKey = DayKey

function Spend.Enabled()
    local db = DB()
    return db and db.spendLog == true or false
end

---------------------------------------------------------------------------
-- Dados salvos (validados ao carregar)
---------------------------------------------------------------------------

local function CleanDay(e)
    if type(e) ~= "table" then return nil end
    local k = Int(e.k, 19700101, 29991231)
    if not k then return nil end
    local day = { k = k }
    for i = 1, #FIELDS do
        local f = FIELDS[i]
        day[f] = Int(e[f], 0, MAX) or 0
    end
    return day
end

function Spend.Sanitize(saved)
    if type(saved) ~= "table" then return {} end
    local list = ns.KeepLast and ns.KeepLast(saved, MAX_DAYS * 4, CleanDay) or {}
    table.sort(list, function(a, b) return a.k < b.k end)
    local clean = {}
    for _, day in ipairs(list) do -- sem dia repetido: fica o último visto
        if #clean > 0 and clean[#clean].k == day.k then clean[#clean] = day else clean[#clean + 1] = day end
    end
    while #clean > MAX_DAYS do table.remove(clean, 1) end -- no máx. 120 itens aqui (KeepLast já cortou)
    return clean
end

local function Days()
    local db = DB()
    if not db then return {} end
    local list = rawget(db, "spendDays")
    if type(list) ~= "table" then list = {}; rawset(db, "spendDays", list) end
    return list
end

---------------------------------------------------------------------------
-- Sessão (só memória) e totais
---------------------------------------------------------------------------

local function Zero() local t = {} for i = 1, #FIELDS do t[FIELDS[i]] = 0 end return t end
local session = Zero()
local revision, cache = 0, nil

function Spend.Touch() revision = revision + 1; cache = nil end

local function Today(create)
    local key = DayKey(Clock())
    if not key then return nil end
    local list = Days()
    local last = list[#list]
    if last and last.k == key then return last end
    if not create then return nil end
    if last and last.k > key then return nil end -- relógio voltou: não grava fora de ordem
    local day = Zero(); day.k = key
    list[#list + 1] = day
    while #list > MAX_DAYS do table.remove(list, 1) end
    return day
end

local function Add(field, amount)
    amount = math.floor(amount)
    if amount <= 0 then return end
    session[field] = math.min(MAX, session[field] + amount)
    local day = Today(true)
    if day then day[field] = math.min(MAX, (day[field] or 0) + amount) end
    Spend.Touch()
end

-- Passa um valor de uma categoria para outra (a durabilidade chegou depois do gasto: era conserto).
local function Move(from, to, amount)
    amount = math.min(math.floor(amount), session[from])
    if amount <= 0 then return end
    session[from] = session[from] - amount; session[to] = math.min(MAX, session[to] + amount)
    local day = Today(false)
    if day and (day[from] or 0) >= amount then day[from] = day[from] - amount; day[to] = math.min(MAX, (day[to] or 0) + amount) end
    Spend.Touch()
end

local function Spent(t)
    local s = 0
    for i = 1, #Spend.CATS do s = s + (t[Spend.CATS[i]] or 0) end
    return s
end
Spend.Spent = Spent

local function Sum(into, day)
    for i = 1, #FIELDS do local f = FIELDS[i]; into[f] = into[f] + (day[f] or 0) end
end

-- Totais: { session, today, week, month } com os campos de FIELDS + spent + net (ganhou − gastou).
-- Guardado (tabela compartilhada: só ler) até Spend.Touch, outro dia ou TTL.
function Spend.Totals()
    local now = Clock() or 0
    local key = DayKey(now) or 0
    local c = cache
    if c and c.rev == revision and c.key == key and now >= c.at and now - c.at < TTL then return c.data end
    local data = { session = Zero(), today = Zero(), week = Zero(), month = Zero() }
    for i = 1, #FIELDS do local f = FIELDS[i]; data.session[f] = session[f] end
    local week = {}
    for i = 0, 6 do local k = DayKey(now - i * 86400); if k then week[k] = true end end
    local oldest = DayKey(now - 29 * 86400) or 0
    for _, day in ipairs(Days()) do
        if day.k == key then Sum(data.today, day) end
        if week[day.k] then Sum(data.week, day) end
        if day.k >= oldest and day.k <= key then Sum(data.month, day) end
    end
    for _, t in pairs(data) do t.spent = Spent(t); t.net = t.g - t.spent end
    cache = { data = data, rev = revision, key = key, at = now }
    return data
end

-- A categoria com mais gasto num total (nil se nada).
function Spend.Top(t)
    local best, value = nil, 0
    for i = 1, #Spend.CATS do
        local c = Spend.CATS[i]
        if (t[c] or 0) > value then best, value = c, t[c] end
    end
    return best, value
end

function Spend.CatName(c) return T("gs_cat_" .. c) end

---------------------------------------------------------------------------
-- Leitura: o ouro mudou → qual janela estava aberta? (só leitura)
---------------------------------------------------------------------------

local state = { merchant = false, trainer = false, mail = false, auction = false, taxi = false, taxiEnd = -100 }
Spend.state = state

local function Money() return Num(ns.Money and ns.Money(), 0, MAX) end
local function RepairCost()
    if type(GetRepairAllCost) ~= "function" then return nil end
    local ok, cost = pcall(GetRepairAllCost)
    return ok and Num(cost, 0, MAX) or nil
end

local function Classify(amount, now)
    if state.auction then return "a" end
    if state.mail then return "m" end
    if state.trainer then return "t" end
    if state.taxi or (now and now - state.taxiEnd >= 0 and now - state.taxiEnd <= TAXI_GRACE) then return "f" end
    if state.merchant then
        local before, after = state.repairCost, RepairCost()
        state.repairCost = after or before
        if before and after and before > after and (before - after) * 2 >= amount then return "r" end
        state.lastBuy = { v = amount, t = now, cost = before }
        return "b"
    end
    return "o"
end

local function OnMoney()
    local money = Money()
    if not money then return end
    local last = state.lastMoney
    state.lastMoney = money
    if not last or not Spend.Enabled() then return end
    local delta = money - last
    if delta == 0 then return end
    if delta > 0 then Add("g", delta) return end
    Add(Classify(-delta, Now()), -delta)
end
Spend.OnMoney = OnMoney

-- A durabilidade mudou logo depois de uma compra no comerciante e o custo de conserto caiu: era conserto.
local function OnDurability()
    local after = RepairCost()
    local buy = state.lastBuy
    local now = Now()
    if buy and now and buy.t and now - buy.t >= 0 and now - buy.t <= REPAIR_GRACE and buy.cost and after
        and buy.cost > after and (buy.cost - after) * 2 >= buy.v and Spend.Enabled() then
        Move("b", "r", buy.v)
    end
    state.lastBuy = nil
    if state.merchant then state.repairCost = after end
end

---------------------------------------------------------------------------
-- Ligar, desligar e limpar
---------------------------------------------------------------------------

local Refresh -- janela (definida mais abaixo)

function Spend.SetEnabled(value)
    local db = DB()
    if not db then return end
    db.spendLog = value == true
    Print(db.spendLog and T("gs_on") or T("gs_off"))
    state.lastMoney = Money() -- conta a partir de agora
    Spend.Touch()
    if ns.RefreshOptions then pcall(ns.RefreshOptions) end
    if ns.Hub and ns.Hub.Refresh then pcall(ns.Hub.Refresh) end
    if Refresh then pcall(Refresh) end
end

function Spend.CountDays() return #Days() end

function Spend.Clear()
    local db = DB()
    if not db then return end
    rawset(db, "spendDays", {})
    session = Zero()
    Spend.Touch()
    Print(T("gs_cleared"))
    if ns.Hub and ns.Hub.Refresh then pcall(ns.Hub.Refresh) end
    if Refresh then pcall(Refresh) end
end

---------------------------------------------------------------------------
-- Textos para outros lugares: tooltip do ouro, cartão Sua semana, cabeçalho da Central
---------------------------------------------------------------------------

local function Short(c) return ns.FormatMoneyShort and ns.FormatMoneyShort(math.max(0, math.floor(c or 0))) or tostring(c or 0) end
local function Delta(c) return ns.FormatMoneyDelta and ns.FormatMoneyDelta(math.floor(c or 0)) or tostring(c or 0) end
Spend.Short = Short

-- Linhas para explicar a estimativa (tooltip da janela e das linhas).
function Spend.AddEstimateTip(tip)
    tip = tip or GameTooltip
    if not tip then return end
    tip:AddLine(T("gs_tip_title"), 1, 0.82, 0)
    for i = 1, 5 do tip:AddLine(T("gs_tip_" .. i), 0.85, 0.85, 0.85, true) end
end

function Spend.TipGold()
    if not Spend.Enabled() or not GameTooltip then return end
    local s = Spend.Totals().session
    if s.spent <= 0 then return end
    GameTooltip:AddDoubleLine(T("gs_tt_title"), Short(s.spent), 1, 0.82, 0, 1, 1, 1)
    local top, value = Spend.Top(s)
    if top then GameTooltip:AddDoubleLine(string.format(T("gs_tt_most"), Spend.CatName(top)), Short(value), 0.8, 0.8, 0.8, 1, 1, 1) end
    GameTooltip:AddLine(T("gs_tt_note"), 0.6, 0.6, 0.6, true)
end

-- Linha do cartão Sua semana: { "Gastos", "12g 30s · consertos" } ou nil.
function Spend.WeekRow()
    if not Spend.Enabled() then return nil end
    local w = Spend.Totals().week
    if w.spent <= 0 then return nil end
    local top = Spend.Top(w)
    local text = Short(w.spent)
    if top then text = text .. " · " .. T("gs_short_" .. top) end -- curto: cabe no cartão estreito
    return { T("wk_spend"), text, wrap = true }
end

function Spend.HeadState()
    local t = Spend.Totals()
    return string.format(T("hub_st_spend"), Short(t.today.spent), Short(t.session.spent))
end

---------------------------------------------------------------------------
-- Janela (solta ou na Central)
---------------------------------------------------------------------------

local ROW_H = 26
local PERIODS = { "session", "today", "week", "month" }
local HEADS = { "gs_col_cat", "gs_col_session", "gs_col_today", "gs_col_week", "gs_col_month" }
local window

local function Kit() return ns.Hub and ns.Hub.Kit end

-- Linhas da tabela: 7 categorias + total gasto + ganhou + saldo.
local ROWS = { "r", "b", "t", "f", "m", "a", "o", "spent", "g", "net" }

local function RowLabel(key)
    if key == "spent" then return T("gs_spent") end
    if key == "g" then return T("gs_gained") end
    if key == "net" then return T("gs_net") end
    return Spend.CatName(key)
end

local function CreateRow(frame, i)
    local row = CreateFrame("Button", "FarolSpendRow" .. i, frame)
    row:SetHeight(ROW_H - 2)
    row.cols = {}
    for c = 1, 5 do
        local fs = row:CreateFontString(nil, "OVERLAY", c == 1 and "GameFontHighlight" or "GameFontHighlightSmall")
        fs:SetJustifyH(c == 1 and "LEFT" or "RIGHT")
        if fs.SetWordWrap then fs:SetWordWrap(false) end
        row.cols[c] = fs
    end
    row:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(RowLabel(self.key or "o"), 1, 1, 1)
        local m = Spend.Totals().month
        local cat = self.key and m[self.key] ~= nil and self.key ~= "g" and self.key ~= "net" and self.key ~= "spent"
        if cat then
            local pct = m.spent > 0 and math.floor(m[self.key] / m.spent * 100 + 0.5) or 0
            GameTooltip:AddLine(string.format(T("gs_row_tip"), RowLabel(self.key), Short(m[self.key]), pct), 0.85, 0.85, 0.85, true)
        end
        Spend.AddEstimateTip(GameTooltip)
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    return row
end

local function CreateWindow()
    local frame = CreateFrame("Frame", "FarolSpend", UIParent, ns.backdropTemplate)
    frame:SetSize(770, 566)
    frame:SetPoint("CENTER", 0, 20)
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    if frame.SetBackdrop then
        frame:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", tile = true, tileSize = 32, edgeSize = 32,
            insets = { left = 11, right = 12, top = 12, bottom = 11 } })
    end
    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("TOP", 0, -18)
    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    frame.farolClose = close
    close:SetPoint("TOPRIGHT", -6, -6)
    frame.heads = {}
    for c = 1, 5 do
        local fs = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        fs:SetJustifyH(c == 1 and "LEFT" or "RIGHT")
        frame.heads[c] = fs
    end
    frame.rows = {}
    for i = 1, #ROWS do frame.rows[i] = CreateRow(frame, i) end
    -- "Por que estimativa?": deixa claro que o cálculo não é exato (tooltip com o porquê).
    frame.why = CreateFrame("Button", "FarolSpendWhy", frame)
    frame.why:SetSize(180, 18)
    frame.why.text = frame.why:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.why.text:SetPoint("RIGHT", 0, 0); frame.why.text:SetJustifyH("RIGHT")
    frame.why:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        Spend.AddEstimateTip(GameTooltip)
        GameTooltip:Show()
    end)
    frame.why:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    frame.offText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.offText:SetJustifyH("LEFT"); frame.offText:SetJustifyV("TOP")
    frame.toggle = CreateFrame("Button", "FarolSpendToggle", frame, "UIPanelButtonTemplate")
    frame.toggle:SetSize(230, 22)
    frame.toggle:SetScript("OnClick", function() Spend.SetEnabled(not Spend.Enabled()) end)
    frame.clear = CreateFrame("Button", "FarolSpendClear", frame, "UIPanelButtonTemplate")
    frame.clear:SetSize(170, 22)
    frame.clear:SetScript("OnClick", function(self)
        if ns.ConfirmClick then ns.ConfirmClick(self, Spend.CountDays(), "gs_clear_ask", Spend.Clear)
        else Spend.Clear() end
    end)
    frame.farolDetail = function(on) frame.farolInHub = on and true or false; pcall(Refresh) end
    frame.farolDetailSize = { 770, 530 }
    frame:SetScript("OnShow", function() pcall(Refresh) end)
    frame:Hide()
    tinsert(UISpecialFrames, "FarolSpend")
    ns.MakeToplevel(frame)
    return frame
end

local function HideAll(frame)
    for _, row in ipairs(frame.rows) do row:Hide() end
    for _, head in ipairs(frame.heads) do head:Hide() end
    frame.offText:Hide(); frame.toggle:Hide(); frame.clear:Hide(); frame.why:Hide()
    local K = Kit()
    if K then
        K.ShowPanels(frame, false)
        for i = 1, #Spend.CATS do K.SetBar(K.Bar(frame, "cat" .. i), 0, 0, 1, 0, false) end
    end
end

local function Value(key, t)
    if key == "net" then return Delta(t.net) end
    if key == "spent" then return Short(t.spent) end
    local v = t[key] or 0
    if v <= 0 then return ns.C.dim .. "—|r" end
    return Short(v)
end

Refresh = function()
    if not window or not window:IsShown() then return end
    local frame = window
    local K = Kit()
    frame.title:SetText(T("gs_title"))
    if frame.farolInHub then frame.title:Hide() else frame.title:Show() end
    frame.toggle:SetText(T("gs_turn_on"))
    if not frame.clear.farolAsk then frame.clear:SetText(T("gs_clear")) end
    HideAll(frame)
    local top = frame.farolInHub and -10 or -44
    if not Spend.Enabled() or not K then
        frame.offText:ClearAllPoints(); frame.offText:SetPoint("TOPLEFT", 30, top - 40); frame.offText:SetWidth(700)
        frame.offText:SetText(T("gs_off_text")); frame.offText:Show()
        if K then
            local p = K.Panel(frame, "off", 10, top, 750, 170)
            for _, part in ipairs(p.parts) do part:Show() end
            p.title:SetText(T("gs_off_title")); p.sub:SetText("")
        end
        frame.toggle:ClearAllPoints(); frame.toggle:SetPoint("TOPLEFT", 30, top - 130); frame.toggle:Show()
        if K and K.Skin then K.Skin(frame.toggle, frame.farolInHub and "primary" or nil) end
        return
    end
    K.ShowPanels(frame, true)
    local off = frame.farolPanels and frame.farolPanels.off
    if off then for _, part in ipairs(off.parts) do part:Hide() end end
    local W, H = 770, 530
    if frame.farolInHub then W, H = K.Area(frame, 770, 530) end
    local panelH = frame.farolInHub and math.min(H - 30, 470) or 470
    local data = Spend.Totals()
    local panel = K.Panel(frame, "table", 10, top, W - 20, panelH)
    panel.title:SetText(T("gs_title"))
    panel.sub:SetText(T("gs_sub"))
    frame.why.text:SetText(T("gs_est_button"))
    frame.why:ClearAllPoints(); frame.why:SetPoint("TOPRIGHT", frame, "TOPLEFT", W - 24, top - 34); frame.why:Show()
    -- Colunas: rótulo à esquerda, 4 valores alinhados à direita; janela larga = colunas mais largas.
    local x0, headY = 22, top - 58
    local labelW = 230 + math.max(0, math.floor((W - 770) / 3))
    local colW = math.floor((W - 44 - labelW) / 4)
    local function ColX(c) return c == 1 and 0 or (labelW + (c - 2) * colW) end
    for c, fs in ipairs(frame.heads) do
        fs:ClearAllPoints()
        if c == 1 then fs:SetPoint("TOPLEFT", x0, headY); fs:SetWidth(labelW - 10)
        else fs:SetPoint("TOPLEFT", x0 + ColX(c), headY); fs:SetWidth(colW - 10) end
        fs:SetText(T(HEADS[c])); fs:Show()
    end
    local month = data.month
    local y = headY - 20
    for i, key in ipairs(ROWS) do
        if key == "spent" then y = y - 8 end -- separa as categorias dos totais
        local row = frame.rows[i]
        row.key = key
        row:ClearAllPoints(); row:SetPoint("TOPLEFT", x0 - 6, y); row:SetWidth(W - 44)
        row.cols[1]:ClearAllPoints(); row.cols[1]:SetPoint("LEFT", 6, 2); row.cols[1]:SetWidth(labelW - 16)
        row.cols[1]:SetText(RowLabel(key))
        for p = 1, 4 do
            local fs = row.cols[p + 1]
            fs:ClearAllPoints(); fs:SetPoint("LEFT", 6 + ColX(p + 1), 2); fs:SetWidth(colW - 10)
            fs:SetText(Value(key, data[PERIODS[p]]))
        end
        row:Show()
        local ci = nil
        for k = 1, #Spend.CATS do if Spend.CATS[k] == key then ci = k end end
        if ci then
            local frac = month.spent > 0 and (month[key] or 0) / month.spent or 0
            K.SetBar(K.Bar(frame, "cat" .. ci), x0, y - 18, labelW - 24, frac, true)
        end
        y = y - ROW_H
    end
    local foot = ns.Dim(K.Text(frame, "foot", "GameFontHighlightSmall", 24, y - 8, W - 240))
    if foot.SetWordWrap then foot:SetWordWrap(true) end
    foot:SetText((data.month.spent + data.session.spent == 0 and (T("gs_empty") .. "\n") or "") .. T("gs_foot"))
    frame.clear:ClearAllPoints(); frame.clear:SetPoint("TOPLEFT", W - 190, top - panelH + 34); frame.clear:Show()
    if frame.farolInHub then frame.clear:Hide() end -- na Central o apagar fica no cabeçalho da seção (3.47)
end

function Spend.Refresh() if window and window:IsShown() then pcall(Refresh) end end

function Spend.ToggleWindow()
    window = window or CreateWindow()
    if window:IsShown() then window:Hide() else window:Show() end
end

function Spend.Open()
    window = window or CreateWindow()
    if not window:IsShown() then window:Show() else pcall(Refresh) end
end

---------------------------------------------------------------------------
-- Comando: /farol gastos [ligar|desligar|limpar]
---------------------------------------------------------------------------

local function PrintList()
    if not Spend.Enabled() then Print(T("gs_off_hint")) return end
    local data = Spend.Totals()
    if data.month.spent + data.session.spent + data.month.g + data.session.g == 0 then Print(T("gs_chat_none")) return end
    Print(T("gs_chat_head"))
    for i = 1, #Spend.CATS do
        local c = Spend.CATS[i]
        if data.month[c] + data.session[c] > 0 then
            Print(string.format(T("gs_chat_line"), Spend.CatName(c), Short(data.session[c]), Short(data.today[c]),
                Short(data.week[c]), Short(data.month[c])))
        end
    end
    Print(string.format(T("gs_chat_line"), T("gs_spent"), Short(data.session.spent), Short(data.today.spent),
        Short(data.week.spent), Short(data.month.spent)))
    Print(string.format(T("gs_chat_net"), Delta(data.session.net), Delta(data.today.net), Delta(data.week.net), Delta(data.month.net)))
    Print(T("gs_chat_note"))
end
Spend.PrintList = PrintList

local clearAsk -- 2º "limpar" em até 10 s
function Spend.Command(rest)
    rest = rest or ""
    local arg = string.lower(string.match(rest, "^%s*(%S*)") or "")
    if arg == "ligar" or arg == "on" then return Spend.SetEnabled(true) end
    if arg == "desligar" or arg == "off" then return Spend.SetEnabled(false) end
    if arg == "limpar" or arg == "clear" then
        local now = Clock() or 0
        local n = Spend.CountDays()
        if n > 0 and not (clearAsk and now - clearAsk >= 0 and now - clearAsk <= 10) then
            clearAsk = now
            return Print(string.format(ns.TN("gs_clear_ask", n), n))
        end
        clearAsk = nil
        return Spend.Clear()
    end
    if arg ~= "" then return Print(T("gs_usage")) end
    Spend.Open() -- desligado, a janela mostra o "Ligar"
    PrintList()
end

---------------------------------------------------------------------------
-- Eventos: só marcam qual janela do jogo está aberta e leem o ouro (nada é pedido ao servidor)
---------------------------------------------------------------------------

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_MONEY", "MERCHANT_SHOW", "MERCHANT_CLOSED", "TRAINER_SHOW",
                         "TRAINER_CLOSED", "TAXIMAP_OPENED", "TAXIMAP_CLOSED", "MAIL_SHOW", "MAIL_CLOSED",
                         "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED", "UPDATE_INVENTORY_DURABILITY" }) do
    pcall(events.RegisterEvent, events, event)
end
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_MONEY" then pcall(OnMoney) return end
    if event == "PLAYER_ENTERING_WORLD" then
        if not state.lastMoney then state.lastMoney = Money() end
        return
    end
    -- O que mudou antes de a janela abrir/fechar não é dela: lê o ouro antes de trocar o estado.
    if event ~= "UPDATE_INVENTORY_DURABILITY" then pcall(OnMoney) end
    if event == "MERCHANT_SHOW" then state.merchant = true; state.repairCost = RepairCost()
    elseif event == "MERCHANT_CLOSED" then state.merchant = false; state.repairCost = nil
    elseif event == "TRAINER_SHOW" then state.trainer = true
    elseif event == "TRAINER_CLOSED" then state.trainer = false
    elseif event == "TAXIMAP_OPENED" then state.taxi = true
    elseif event == "TAXIMAP_CLOSED" then state.taxi = false; state.taxiEnd = Now() or -100
    elseif event == "MAIL_SHOW" then state.mail = true
    elseif event == "MAIL_CLOSED" then state.mail = false
    elseif event == "AUCTION_HOUSE_SHOW" then state.auction = true
    elseif event == "AUCTION_HOUSE_CLOSED" then state.auction = false
    elseif event == "UPDATE_INVENTORY_DURABILITY" then pcall(OnDurability) end
end)
