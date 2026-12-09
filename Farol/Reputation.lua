--[[
  Farol - reputações (3.41)

  Todas as facções do painel de reputação do personagem: nível, progresso, quanto subiu hoje e nos últimos dias e,
  pelo ritmo dos dias em que subiu, em quantos dias chega ao próximo nível.

  FarolCharDB.rep = { d = { { k = AAAAMMDD, f = { [id da facção] = { s = valor no começo do dia, e = último valor } } } } }
      (máx. 30 dias, crescente, sem dia repetido; até 100 facções por dia; só números: o nome NÃO é salvo, vem do jogo)

  Desligado até o jogador ligar (regra 8: db.repLog; o aviso ao subir de nível é db.repWarn e a previsão no tooltip
  do item "rep" da barra é db.repTip). Só lê: nunca abre grupos fechados do painel de reputação (isso mexeria na
  interface do jogador), nunca marca/desmarca facções, nada é enviado e não há pedido ao servidor.
  Leitura: C_Reputation.GetNumFactions/GetFactionDataByIndex (modernos) ou GetNumFactions/GetFactionInfo (antigos),
  no login, até 5 s depois de UPDATE_FACTION e ao sair. Tudo validado ao carregar.
]]

local _, ns = ...
local Rep = {}
ns.Reputation = Rep

local MAX_DAYS = 30
local MAX_FACTIONS = 100
local MAX_ID = 10000000
local MAX_VALUE = 1000000000
local MAX_READ = 400        -- linhas do painel lidas no máximo
local NAME_MAX = 60
local READ_DELAY = 2        -- segundos depois de UPDATE_FACTION
local READ_GAP = 5          -- no máximo uma leitura a cada 5 s
local ROWS = 15
local ROW_H = 24
local CHART_DAYS = 14
local CHAT_MAX = 5

local STRINGS = {
    pt = {
        help_rep       = "  /farol reputacoes [facção] - reputações: nível, quanto subiu e em quantos dias chega ao próximo",
        tool_rep       = "Reputações...",          tool_rep_desc = "todas as facções, dia a dia",
        news_reputations = "Reputações: todas as facções com o que subiu hoje e na semana e em quantos dias chega ao próximo nível — desligado (ligue em /farol reputacoes)",
        hub_reps       = "Reputações",
        st_reps        = "Reputações",             st_reps_d = "o que subiu e quando chega",
        rp_title       = "Reputações",
        rp_head        = "%d facções · hoje %s · 7 dias %s",  rp_head_1 = "%d facção · hoje %s · 7 dias %s",
        rp_f_all       = "Todas",  rp_f_today = "Subindo",  rp_f_week = "Esta semana",
        rp_col_name    = "FACÇÃO", rp_col_lv = "NÍVEL", rp_col_prog = "PROGRESSO", rp_col_today = "HOJE", rp_col_next = "PRÓXIMO",
        rp_days        = "~%d dias",               rp_days_1 = "~%d dia",
        rp_many        = "+999 dias",
        rp_none_filter = "Nenhuma facção subiu nesse período.",
        rp_none        = "O jogo ainda não mostrou nenhuma facção a este personagem.",
        rp_collapsed   = "%d grupos fechados no painel de reputação do jogo: abra-os lá para as facções deles aparecerem.",
        rp_collapsed_1 = "%d grupo fechado no painel de reputação do jogo: abra-o lá para as facções dele aparecerem.",
        rp_click       = "clique numa facção para ver os detalhes",
        rp_sel_title   = "Detalhes",
        rp_sel_none    = "Escolha uma facção na lista.",
        rp_missing     = "Faltam",
        rp_today       = "Hoje",
        rp_week        = "7 dias",
        rp_avg         = "Média por dia",
        rp_avg_note    = "conta só os dias em que a reputação subiu",
        rp_eta         = "%s em ~%d dias",         rp_eta_1 = "%s em ~%d dia",
        rp_eta_many    = "%s em mais de 999 dias",
        rp_eta_wait    = "Sem ritmo ainda: suba um pouco e volte amanhã.",
        rp_eta_max     = "Nível máximo.",
        rp_chart_title = "Últimos 14 dias",
        rp_chart_all   = "todas",
        rp_chart_old   = "há 13 dias",             rp_chart_now = "hoje",
        rp_chart_tip   = "%s: %s",
        rp_opts_title  = "Opções",
        rp_warn_opt    = "Aviso ao subir de nível",
        rp_tip_opt     = "Previsão no tooltip da Rep",
        rp_turn_on     = "Ligar registro",         rp_turn_off = "Desligar registro",
        rp_clear       = "Apagar dias anotados",
        rp_clear_ask   = "Apagar %d dias?",        rp_clear_ask_1 = "Apagar 1 dia?",
        rp_off_title   = "Reputações (desligado)",
        rp_off_text    = "Mostra todas as facções deste personagem com o que subiu hoje e na semana e, pelo seu ritmo, em quantos dias chega ao próximo nível.\nSó números, só no seu computador (até 30 dias). Nada é anotado até você ligar.",
        rp_on          = "reputações: ligado. O que subir a partir de agora entra na conta de cada dia.",
        rp_off         = "reputações: desligado (os dias anotados continuam lá).",
        rp_cleared     = "reputações: dias anotados apagados.",
        rp_warn_on     = "reputações: aviso ao subir de nível ligado.",
        rp_warn_off    = "reputações: aviso ao subir de nível desligado.",
        rp_tip_on      = "reputações: previsão no tooltip da Rep ligada.",
        rp_tip_off     = "reputações: previsão no tooltip da Rep desligada.",
        rp_up          = "Reputação subiu: %s agora está %s",
        rp_tip_label   = "Pelo ritmo dos dias",
        rp_chat_head   = "Reputações com \"%s\":",
        rp_chat_line   = "%s: %s %s · hoje %s · 7 dias %s%s",
        rp_chat_eta    = " · %s",
        rp_chat_none   = "nenhuma facção com \"%s\".",
        rp_chat_more   = "... e mais %d facções (veja na janela: /farol reputacoes).",
        rp_chat_more_1 = "... e mais 1 facção (veja na janela: /farol reputacoes).",
        rp_off_hint    = "reputações está desligado: /farol reputacoes ligar",
        rp_usage       = "uso: /farol reputacoes [facção||ligar||desligar||aviso||tooltip||limpar]",
        rp_lv1 = "Odiado", rp_lv2 = "Hostil", rp_lv3 = "Inamistoso", rp_lv4 = "Neutro",
        rp_lv5 = "Amistoso", rp_lv6 = "Honrado", rp_lv7 = "Reverenciado", rp_lv8 = "Exaltado",
    },
    en = {
        help_rep       = "  /farol reputations [faction] - reputations: standing, gains and days to the next standing",
        tool_rep       = "Reputations...",         tool_rep_desc = "every faction, day by day",
        news_reputations = "Reputations: every faction with today's and this week's gains and how many days to the next standing — off (turn it on in /farol reputations)",
        hub_reps       = "Reputations",
        st_reps        = "Reputations",            st_reps_d = "gains and days to the next",
        rp_title       = "Reputations",
        rp_head        = "%d factions · today %s · 7 days %s", rp_head_1 = "%d faction · today %s · 7 days %s",
        rp_f_all       = "All",  rp_f_today = "Rising",  rp_f_week = "This week",
        rp_col_name    = "FACTION", rp_col_lv = "STANDING", rp_col_prog = "PROGRESS", rp_col_today = "TODAY", rp_col_next = "NEXT",
        rp_days        = "~%d days",               rp_days_1 = "~%d day",
        rp_many        = "999+ days",
        rp_none_filter = "No faction went up in this period.",
        rp_none        = "The game has not shown any faction to this character yet.",
        rp_collapsed   = "%d groups are collapsed in the game's reputation panel: expand them there to see their factions.",
        rp_collapsed_1 = "%d group is collapsed in the game's reputation panel: expand it there to see its factions.",
        rp_click       = "click a faction to see the details",
        rp_sel_title   = "Details",
        rp_sel_none    = "Pick a faction in the list.",
        rp_missing     = "Missing",
        rp_today       = "Today",
        rp_week        = "7 days",
        rp_avg         = "Daily average",
        rp_avg_note    = "counts only the days your reputation went up",
        rp_eta         = "%s in ~%d days",         rp_eta_1 = "%s in ~%d day",
        rp_eta_many    = "%s in more than 999 days",
        rp_eta_wait    = "No pace yet: gain a little and come back tomorrow.",
        rp_eta_max     = "Highest standing.",
        rp_chart_title = "Last 14 days",
        rp_chart_all   = "all",
        rp_chart_old   = "13 days ago",            rp_chart_now = "today",
        rp_chart_tip   = "%s: %s",
        rp_opts_title  = "Options",
        rp_warn_opt    = "Notice on new standing",
        rp_tip_opt     = "Forecast in the Rep tooltip",
        rp_turn_on     = "Turn on",                rp_turn_off = "Turn off",
        rp_clear       = "Clear noted days",
        rp_clear_ask   = "Clear %d days?",         rp_clear_ask_1 = "Clear 1 day?",
        rp_off_title   = "Reputations (off)",
        rp_off_text    = "Shows every faction of this character with today's and this week's gains and, at your pace, how many days until the next standing.\nOnly numbers, only on your computer (up to 30 days). Nothing is noted until you turn it on.",
        rp_on          = "reputations: on. What you gain from now on is counted day by day.",
        rp_off         = "reputations: off (the noted days stay there).",
        rp_cleared     = "reputations: noted days cleared.",
        rp_warn_on     = "reputations: notice on new standing on.",
        rp_warn_off    = "reputations: notice on new standing off.",
        rp_tip_on      = "reputations: forecast in the Rep tooltip on.",
        rp_tip_off     = "reputations: forecast in the Rep tooltip off.",
        rp_up          = "Reputation up: %s is now %s",
        rp_tip_label   = "At your daily pace",
        rp_chat_head   = "Reputations with \"%s\":",
        rp_chat_line   = "%s: %s %s · today %s · 7 days %s%s",
        rp_chat_eta    = " · %s",
        rp_chat_none   = "no faction with \"%s\".",
        rp_chat_more   = "... and %d more factions (see the window: /farol reputations).",
        rp_chat_more_1 = "... and 1 more faction (see the window: /farol reputations).",
        rp_off_hint    = "reputations is off: /farol reputations on",
        rp_usage       = "usage: /farol reputations [faction||on||off||notice||tooltip||clear]",
        rp_lv1 = "Hated", rp_lv2 = "Hostile", rp_lv3 = "Unfriendly", rp_lv4 = "Neutral",
        rp_lv5 = "Friendly", rp_lv6 = "Honored", rp_lv7 = "Revered", rp_lv8 = "Exalted",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function Print(msg) ns.Print(msg) end
local function DB() return ns.GetDB and ns.GetDB() end

-- Inteiro dentro da faixa (nada de fração, NaN, infinito ou valor bloqueado).
local function Int(v, lo, hi)
    if type(v) ~= "number" or v ~= v or v ~= math.floor(v) or v < lo or v > hi then return nil end
    if ns.IsSecret and ns.IsSecret(v) then return nil end
    return v
end
-- Número do jogo: finito e na faixa; fração vira inteiro (o jogo às vezes manda 1234.0).
local function Value(v)
    if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then return nil end
    if ns.IsSecret and ns.IsSecret(v) then return nil end
    v = math.floor(v)
    if v < -MAX_VALUE or v > MAX_VALUE then return nil end
    return v
end
local function Clean(text)
    if type(text) ~= "string" or (ns.IsSecret and ns.IsSecret(text)) then return "" end
    if ns.Farm and ns.Farm.CleanName then return ns.Farm.CleanName(text, NAME_MAX) end
    return ""
end

-- Relógio do computador (os testes trocam Rep.clock para simular outros dias).
local function Clock()
    local fn = Rep.clock or time
    local ok, t = pcall(fn)
    return ok and Int(t, 0, 4e9) or 0
end
local function DayKey(t)
    local ok, s = pcall(date, "%Y%m%d", t)
    return ok and Int(tonumber(s), 19700101, 29991231) or nil
end
local function ValidDay(d)
    d = Int(d, 20000101, 21001231)
    if not d then return nil end
    local m, day = math.floor(d / 100) % 100, d % 100
    if m < 1 or m > 12 or day < 1 or day > 31 then return nil end
    return d
end

function Rep.Enabled()
    local db = DB()
    return db and db.repLog == true or false
end
local function Opt(key)
    local db = DB()
    return db and db.repLog == true and db[key] == true or false
end

---------------------------------------------------------------------------
-- Dados salvos (por personagem)
---------------------------------------------------------------------------

local function CleanDay(e)
    if type(e) ~= "table" then return nil end
    local k = ValidDay(e.k)
    if not k or type(e.f) ~= "table" then return nil end
    local f, n, seen = {}, 0, 0
    for id, v in pairs(e.f) do
        seen = seen + 1
        if seen > MAX_FACTIONS * 4 then break end -- arquivo adulterado enorme: tempo limitado
        id = Int(id, 1, MAX_ID)
        if id and type(v) == "table" then
            local s, last = Int(v.s, -MAX_VALUE, MAX_VALUE), Int(v.e, -MAX_VALUE, MAX_VALUE)
            if s and last and n < MAX_FACTIONS then f[id] = { s = s, e = last }; n = n + 1 end
        end
    end
    if n == 0 then return nil end
    return { k = k, f = f }
end

function Rep.Sanitize(saved)
    local list = ns.KeepLast(type(saved) == "table" and saved.d or nil, MAX_DAYS * 2, CleanDay)
    table.sort(list, function(a, b) return a.k < b.k end)
    local out = {}
    for _, e in ipairs(list) do
        if out[#out] and out[#out].k == e.k then out[#out] = e else out[#out + 1] = e end -- um por dia
    end
    while #out > MAX_DAYS do table.remove(out, 1) end -- lista pequena: já cortada acima
    return { d = out }
end

local function Days()
    if type(FarolCharDB) ~= "table" then return {} end
    if type(FarolCharDB.rep) ~= "table" then FarolCharDB.rep = { d = {} } end
    if type(FarolCharDB.rep.d) ~= "table" then FarolCharDB.rep.d = {} end
    return FarolCharDB.rep.d
end
Rep.Days = Days

---------------------------------------------------------------------------
-- Leitura do painel de reputação (só leitura; grupos fechados não são abertos)
---------------------------------------------------------------------------

local live = {}            -- última leitura: { {id, name, r, min, max, v} } na ordem do painel
local collapsed = 0        -- grupos fechados no painel do jogo
local levels = {}          -- nível de cada facção na leitura anterior (só na memória, para o aviso)

local function Entry(id, name, reaction, min, max, value)
    id = Int(id, 1, MAX_ID)
    name = Clean(name)
    reaction = Int(reaction, 0, 20)
    min, max, value = Value(min), Value(max), Value(value)
    if not id or name == "" or not reaction or not min or not max or not value then return nil end
    if max < min then max = min end
    return { id = id, name = name, r = reaction, min = min, max = max, v = value }
end

local function ReadModern()
    local C = C_Reputation
    local ok, n = pcall(C.GetNumFactions)
    n = ok and Int(n, 0, 100000) or nil
    if not n then return nil end
    local list, closed = {}, 0
    for i = 1, math.min(n, MAX_READ) do
        local okd, d = pcall(C.GetFactionDataByIndex, i)
        if okd and type(d) == "table" then
            if d.isHeader and d.isCollapsed then closed = closed + 1 end
            if not d.isHeader or d.isHeaderWithRep then
                local e = Entry(d.factionID, d.name, d.reaction, d.currentReactionThreshold, d.nextReactionThreshold,
                    d.currentStanding)
                if e then list[#list + 1] = e end
            end
        end
    end
    return list, closed
end

local function ReadOld()
    local ok, n = pcall(GetNumFactions)
    n = ok and Int(n, 0, 100000) or nil
    if not n then return nil end
    local list, closed = {}, 0
    for i = 1, math.min(n, MAX_READ) do
        -- nome, descrição, nível, mín., máx., valor, em guerra, pode guerrear, grupo?, fechado?, grupo com rep?,
        -- acompanhada, filha, id
        local okd, name, _, reaction, min, max, value, _, _, header, isClosed, hasRep, _, _, id = pcall(GetFactionInfo, i)
        if okd then
            if header and isClosed then closed = closed + 1 end
            if not header or hasRep then
                local e = Entry(id, name, reaction, min, max, value)
                if e then list[#list + 1] = e end
            end
        end
    end
    return list, closed
end

function Rep.ReadFactions()
    local list, closed
    if type(C_Reputation) == "table" and type(C_Reputation.GetNumFactions) == "function"
            and type(C_Reputation.GetFactionDataByIndex) == "function" then
        list, closed = ReadModern()
    end
    if not list and type(GetNumFactions) == "function" and type(GetFactionInfo) == "function" then
        list, closed = ReadOld()
    end
    return list, closed
end

local function Level(r)
    if type(r) ~= "number" then return "--" end
    local label = _G["FACTION_STANDING_LABEL" .. r]
    if type(label) == "string" and label ~= "" and not (ns.IsSecret and ns.IsSecret(label)) then return Clean(label) end
    if r >= 1 and r <= 8 then return T("rp_lv" .. r) end
    return "--"
end
Rep.Level = Level

-- Cor da barra pelo nível, só pela paleta (hostil = alerta, neutro = atenção, amigável = bom).
local function LevelColor(r)
    if not ns.C then return "" end
    if r <= 3 then return ns.C.bad end
    if r == 4 then return ns.C.warn end
    return ns.C.good
end

local function AtMax(e) return e.r >= 8 or e.max <= e.min end

local function Notice(e)
    local text = string.format(T("rp_up"), e.name, Level(e.r))
    if ns.Warnings and ns.Warnings.Notice then pcall(ns.Warnings.Notice, text, "rep") else Print(text) end
end

-- Lê e anota: hoje começa no último valor conhecido (o que subiu fora do jogo, nas reputações da conta, entra hoje).
function Rep.Sample()
    if not Rep.Enabled() then return false end
    local list, closed = Rep.ReadFactions()
    if not list then return false end
    if #list == 0 and #live > 0 then return false end -- leitura vazia não apaga a anterior
    live, collapsed = list, closed or 0
    Rep.Touch()
    local key = DayKey(Clock())
    if not key then return true end
    local days = Days()
    local today = days[#days]
    if not today or today.k < key then
        today = { k = key, f = {} }
        days[#days + 1] = today
        while #days > MAX_DAYS do table.remove(days, 1) end
    end
    local count = 0
    for _ in pairs(today.f) do count = count + 1 end
    for _, e in ipairs(list) do
        local slot = today.f[e.id]
        if slot then
            slot.e = e.v
        elseif count < MAX_FACTIONS then
            local before = e.v
            for i = #days - 1, 1, -1 do
                local old = days[i].f[e.id]
                if old then before = old.e break end
            end
            today.f[e.id] = { s = before, e = e.v }
            count = count + 1
        end
        if levels[e.id] and e.r > levels[e.id] and Opt("repWarn") then Notice(e) end
        levels[e.id] = e.r
    end
    return true
end

function Rep.Live() return live end
function Rep.Collapsed() return collapsed end

---------------------------------------------------------------------------
-- Contas de cada facção
---------------------------------------------------------------------------

local function Gain(day, id)
    local slot = day and day.f[id]
    return slot and (slot.e - slot.s) or 0
end

-- { key, t } dos últimos n dias, o mais antigo primeiro.
local function Window(n)
    local now = Clock()
    local out, prev = {}, nil
    for i = n - 1, 0, -1 do
        local t = now - i * 86400
        local key = DayKey(t)
        if key and key == prev then t = t + 7200; key = DayKey(t) end -- horário de verão
        out[#out + 1] = { key = key, t = t }
        prev = key
    end
    return out
end

local function ByKey()
    local map = {}
    for _, d in ipairs(Days()) do map[d.k] = d end
    return map
end

-- Estatística de uma facção (e = linha de Rep.Live()): hoje, 7 dias, média dos dias com ganho, dias até o próximo.
function Rep.Stats(e, map, cols)
    map = map or ByKey()
    cols = cols or Window(CHART_DAYS)
    local s = { today = 0, week = 0, chart = {} }
    for i, c in ipairs(cols) do
        local g = Gain(c.key and map[c.key], e.id)
        s.chart[i] = g
        if i > #cols - 7 then s.week = s.week + g end
        if i == #cols then s.today = g end
    end
    local sum, n = 0, 0
    for _, d in ipairs(Days()) do
        local g = Gain(d, e.id)
        if g > 0 then sum = sum + g; n = n + 1 end
    end
    s.avg = n > 0 and math.floor(sum / n + 0.5) or 0
    s.max = AtMax(e)
    s.missing = s.max and 0 or math.max(0, e.max - e.v)
    if not s.max and s.avg > 0 then s.eta = math.max(1, math.ceil(s.missing / s.avg)) end
    return s
end

local function Signed(n)
    if n > 0 then return "+" .. n end
    return tostring(n)
end

local function EtaShort(s)
    if s.max then return "" end
    if not s.eta then return "--" end
    if s.eta > 999 then return T("rp_many") end
    return string.format(ns.TN("rp_days", s.eta), s.eta)
end

local function EtaLong(e, s)
    if s.max then return T("rp_eta_max") end
    if not s.eta then return T("rp_eta_wait") end
    local nextLv = Level(e.r + 1)
    if s.eta > 999 then return string.format(T("rp_eta_many"), nextLv) end
    return string.format(ns.TN("rp_eta", s.eta), nextLv, s.eta)
end

local function Progress(e)
    if AtMax(e) and e.max <= e.min then return "--" end
    local function Short(n)
        if n >= 1000000 then return string.format("%.1fM", math.floor(n / 100000) / 10) end
        if n >= 100000 then return math.floor(n / 1000) .. "k" end
        return tostring(n)
    end
    return Short(math.max(0, e.v - e.min)) .. "/" .. Short(e.max - e.min)
end

-- 3.60.3: a lista com as contas fica guardada (o cabeçalho da Central e a janela pediam 1x/s, 16 facções × 30 dias
-- cada vez) até uma leitura nova (Rep.Sample/Clear), outros dias salvos, outro dia ou 30 s. Tabela compartilhada:
-- quem recebe só lê.
local LIST_TTL = 30
local listCache = {} -- [filtro] = { out, live, days, day, at }
function Rep.Touch() listCache = {} end
function Rep.Count() return #live end

local ListNow
function Rep.List(filter)
    filter = (filter == "today" or filter == "week") and filter or "all"
    local now = Clock()
    local days = Days()
    local day = DayKey(now)
    local c = listCache[filter]
    if c and c.live == live and c.days == days and c.day == day and now >= c.at and now - c.at < LIST_TTL then
        return c.out
    end
    local out = ListNow(filter)
    listCache[filter] = { out = out, live = live, days = days, day = day, at = now }
    return out
end

-- Facções com as contas, filtradas: "all" (ordem do painel), "today" (subiu hoje) ou "week" (subiu em 7 dias).
ListNow = function(filter)
    local map, cols = ByKey(), Window(CHART_DAYS)
    local out = {}
    for i, e in ipairs(live) do
        local s = Rep.Stats(e, map, cols)
        local keep = filter == "today" and s.today > 0 or filter == "week" and s.week > 0
            or (filter ~= "today" and filter ~= "week")
        if keep then out[#out + 1] = { e = e, s = s, order = i } end
    end
    if filter == "today" or filter == "week" then
        local field = filter == "today" and "today" or "week"
        table.sort(out, function(a, b)
            if a.s[field] ~= b.s[field] then return a.s[field] > b.s[field] end
            return a.order < b.order
        end)
    end
    return out
end

function Rep.Totals()
    local today, week = 0, 0
    for _, r in ipairs(Rep.List("all")) do
        today = today + math.max(0, r.s.today); week = week + math.max(0, r.s.week)
    end
    return #live, today, week
end

-- Linha do tooltip do item "rep" da barra (Core): "Honrado em ~12 dias".
function Rep.TipLine(id, add)
    if not Opt("repTip") or type(add) ~= "function" then return end
    for _, e in ipairs(live) do
        if e.id == id then
            local s = Rep.Stats(e)
            if not s.max then add(T("rp_tip_label"), EtaLong(e, s)) end
            return
        end
    end
end

-- Facções que batem com a busca da Central (Search.lua): { e, s } com nome dobrado igual à busca.
function Rep.Find(match)
    local out = {}
    if not Rep.Enabled() or type(match) ~= "function" then return out end
    for _, r in ipairs(Rep.List("all")) do
        local score = match(r.e.name)
        if score then out[#out + 1] = { e = r.e, s = r.s, score = score } end
    end
    return out
end
function Rep.LevelText(e) return Level(e.r) .. " " .. Progress(e) end

---------------------------------------------------------------------------
-- Ligar, desligar e apagar
---------------------------------------------------------------------------

local window, RefreshWindow
local filter, selected, offset = "all", nil, 0
local lastLines = 0

function Rep.Refresh()
    if RefreshWindow then pcall(RefreshWindow) end
end

function Rep.SetEnabled(value)
    local db = DB()
    if not db then return end
    db.repLog = value == true
    Print(db.repLog and T("rp_on") or T("rp_off"))
    if db.repLog then levels = {}; pcall(Rep.Sample) end
    if ns.RefreshOptions then pcall(ns.RefreshOptions) end
    Rep.Refresh()
end

function Rep.SetOption(key, value)
    local db = DB()
    if not db or (key ~= "repWarn" and key ~= "repTip") then return end
    db[key] = value == true
    if key == "repWarn" then Print(db[key] and T("rp_warn_on") or T("rp_warn_off"))
    else Print(db[key] and T("rp_tip_on") or T("rp_tip_off")) end
    if ns.RefreshOptions then pcall(ns.RefreshOptions) end
    Rep.Refresh()
end

function Rep.Clear()
    if type(FarolCharDB) == "table" then FarolCharDB.rep = { d = {} } end
    Rep.Touch()
    Print(T("rp_cleared"))
    if Rep.Enabled() then pcall(Rep.Sample) end
    Rep.Refresh()
end

function Rep.Select(id)
    selected = Int(id, 1, MAX_ID)
    filter, offset = "all", 0
    for i, e in ipairs(live) do
        if e.id == selected then offset = math.max(0, i - ROWS) end
    end
    Rep.Refresh()
end

---------------------------------------------------------------------------
-- Janela (estilo simples) — dentro da Central ganha o visual em cartões (frame.farolDetail)
---------------------------------------------------------------------------

local LIST_W, SIDE_X, SIDE_W = 470, 488, 272
-- 3.56: na Central (visual novo) a janela ganha o espaço que sobra: "ext" px a mais de largura e "fit" linhas na lista.
local MAX_ROWS = 40
local ext, fit = 0, ROWS
local BASE_COLS = {
    name = { 4, 132 }, lv = { 140, 74 }, bar = { 218, 52 }, prog = { 274, 70 }, today = { 348, 40 }, next = { 392, 52 },
}
local FILTERS = { "all", "today", "week" }
local FILTER_KEY = { all = "rp_f_all", today = "rp_f_today", week = "rp_f_week" }
-- Colunas das linhas (x dentro da linha, largura, fonte, alinhamento)
local COLS = {
    name = { 4, 132 }, lv = { 140, 74 }, bar = { 218, 52 }, prog = { 274, 70 }, today = { 348, 40 }, next = { 392, 52 },
}

local function Kit() return ns.Hub and ns.Hub.Kit end
local function Fit(fs, text, width, small)
    if ns.Search and ns.Search.Fit then ns.Search.Fit(fs, text, width, small) else fs:SetText(text) end
end

local function CreateRow(frame, i)
    local row = CreateFrame("Button", "FarolRepRow" .. i, frame)
    row:SetSize((LIST_W + ext) - 22, ROW_H - 2)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    local function Fs(template, col, justify)
        local fs = row:CreateFontString(nil, "OVERLAY", template)
        fs:SetPoint("LEFT", row, "LEFT", COLS[col][1], 0); fs:SetWidth(COLS[col][2]); fs:SetJustifyH(justify or "LEFT")
        if fs.SetWordWrap then fs:SetWordWrap(false) end
        return fs
    end
    row.name = Fs("GameFontHighlight", "name")
    row.lv = Fs("GameFontHighlightSmall", "lv")
    row.prog = ns.Dim(Fs("GameFontHighlightSmall", "prog", "RIGHT"))
    row.today = Fs("GameFontHighlightSmall", "today", "RIGHT")
    row.next = Fs("GameFontHighlightSmall", "next", "RIGHT")
    row.back = row:CreateTexture(nil, "BORDER")
    row.back:SetPoint("LEFT", row, "LEFT", COLS.bar[1], 0); row.back:SetSize(COLS.bar[2], 6)
    row.fill = row:CreateTexture(nil, "ARTWORK")
    row.fill:SetPoint("LEFT", row, "LEFT", COLS.bar[1], 0); row.fill:SetSize(1, 6)
    if row.back.SetColorTexture then row.back:SetColorTexture(0.12, 0.12, 0.12, 1) end
    row:SetScript("OnClick", function(self)
        if self.e then selected = self.e.id; pcall(RefreshWindow) end
    end)
    row:SetScript("OnEnter", function(self)
        if not self.e or not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(self.e.name, 1, 1, 1)
        GameTooltip:AddLine(Level(self.e.r) .. " " .. Progress(self.e), 1, 0.82, 0.2)
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    row:EnableMouseWheel(true)
    row:SetScript("OnMouseWheel", function(_, delta) Rep.Scroll(-(tonumber(delta) or 0) * 3) end)
    return row
end

local function SetFill(tex, r, g, b)
    if tex.SetColorTexture then tex:SetColorTexture(r, g, b, 1) end
end

local function ShowRow(row, r)
    local e, s = r.e, r.s
    row.e = e
    row.name:SetWidth(COLS.name[2])
    Fit(row.name, e.name, COLS.name[2])
    if e.id == selected and ns.C then row.name:SetText(ns.C.warn .. row.name:GetText() .. "|r") end
    row.lv:SetText(Level(e.r))
    row.prog:SetText(Progress(e))
    row.today:SetText(s.today ~= 0 and Signed(s.today) or "-")
    if s.today > 0 and ns.C then row.today:SetText(ns.C.good .. Signed(s.today) .. "|r") end
    row.next:SetText(EtaShort(s))
    local pct = AtMax(e) and 1 or (e.max > e.min and (e.v - e.min) / (e.max - e.min) or 0)
    pct = math.max(0, math.min(1, pct))
    local K = Kit()
    local cr, cg, cb = 1, 0.82, 0.2
    if K and K.ColorOf then cr, cg, cb = K.ColorOf(LevelColor(e.r)) end
    SetFill(row.fill, cr, cg, cb)
    row.fill:SetSize(math.max(1, math.floor(COLS.bar[2] * pct)), 6)
    for _, part in ipairs({ row.name, row.lv, row.prog, row.today, row.next, row.back, row.fill }) do part:Show() end
    row:Show()
end

local function HeadRow(row)
    row.e = nil
    local keys = { name = "rp_col_name", lv = "rp_col_lv", prog = "rp_col_prog", today = "rp_col_today", next = "rp_col_next" }
    for col, key in pairs(keys) do
        local fs = row[col]
        fs:SetText(T(key)); fs:Show()
    end
    row.name:SetFontObject("GameFontNormalSmall")
    row.back:Hide(); row.fill:Hide()
    row:Show()
end

function Rep.Scroll(step)
    offset = math.max(0, math.min(offset + (step or 0), math.max(0, lastLines - fit)))
    pcall(RefreshWindow)
end

local function CreateWindow()
    local frame = CreateFrame("Frame", "FarolRep", UIParent, ns.backdropTemplate)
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
    frame.filters = {}
    for i, key in ipairs(FILTERS) do
        local b = CreateFrame("Button", "FarolRepFilter" .. i, frame, "UIPanelButtonTemplate")
        b:SetSize(96, 22)
        b.key = key
        b:SetScript("OnClick", function(self) filter = self.key; offset = 0; pcall(RefreshWindow) end)
        frame.filters[i] = b
    end
    frame.head = CreateRow(frame, 0)
    frame.head:EnableMouse(false)
    frame.rows = {}
    for i = 1, MAX_ROWS do frame.rows[i] = CreateRow(frame, i) end
    -- Gráfico dos 14 dias: uma barra por dia
    frame.chart = {}
    for i = 1, CHART_DAYS do
        local b = CreateFrame("Frame", "FarolRepDay" .. i, frame)
        b.fill = b:CreateTexture(nil, "ARTWORK")
        b.fill:SetPoint("BOTTOMLEFT", 0, 0)
        b:EnableMouse(true)
        b:SetScript("OnEnter", function(self)
            if not GameTooltip or not self.label then return end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:AddLine(self.label, 1, 1, 1)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        frame.chart[i] = b
    end
    -- Desligado / opções
    frame.offText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.offText:SetJustifyH("LEFT"); frame.offText:SetJustifyV("TOP")
    frame.toggle = CreateFrame("Button", "FarolRepToggle", frame, "UIPanelButtonTemplate")
    frame.toggle:SetSize(170, 22)
    frame.toggle:SetScript("OnClick", function() Rep.SetEnabled(not Rep.Enabled()) end)
    frame.clear = CreateFrame("Button", "FarolRepClear", frame, "UIPanelButtonTemplate")
    frame.clear:SetSize(170, 22)
    frame.clear:SetScript("OnClick", function(self)
        if ns.ConfirmClick then ns.ConfirmClick(self, #Days(), "rp_clear_ask", Rep.Clear) else Rep.Clear() end
    end)
    local function Check(name, key)
        local check = CreateFrame("CheckButton", name, frame, "UICheckButtonTemplate")
        check:SetSize(24, 24)
        check.label = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        check.label:SetPoint("TOPLEFT", check, "TOPRIGHT", 2, -5)
        check.label:SetWidth(SIDE_W - 56); check.label:SetJustifyH("LEFT")
        check:SetScript("OnClick", function(self) Rep.SetOption(key, self:GetChecked() and true or false) end)
        return check
    end
    frame.warn = Check("FarolRepWarn", "repWarn")
    frame.tip = Check("FarolRepTip", "repTip")
    frame.farolDetail = function(on) frame.farolInHub = on and true or false; pcall(RefreshWindow) end
    frame.farolDetailSize = { 770, 530 }
    frame:SetScript("OnShow", function()
        if Rep.Enabled() then pcall(Rep.Sample) end
        pcall(RefreshWindow)
    end)
    frame:Hide()
    tinsert(UISpecialFrames, "FarolRep")
    ns.MakeToplevel(frame)
    return frame
end

local function HideAll(frame)
    frame.head:Hide()
    for _, row in ipairs(frame.rows) do row:Hide() end
    for _, b in ipairs(frame.filters) do b:Hide() end
    for _, b in ipairs(frame.chart) do b:Hide() end
    frame.offText:Hide(); frame.toggle:Hide(); frame.clear:Hide(); frame.warn:Hide(); frame.tip:Hide()
    local K = Kit()
    if K then K.ShowPanels(frame, false) end
end

local function Pair(frame, K, key, label, value, y)
    local l = K.Text(frame, key .. "L", "GameFontHighlight", (SIDE_X + ext) + 12, y, 124)
    local v = K.Text(frame, key .. "V", "GameFontHighlight", (SIDE_X + ext) + 136, y, SIDE_W - 148, "RIGHT")
    ns.Dim(l); l:SetText(label); v:SetText(value)
end

RefreshWindow = function()
    if not window or not window:IsShown() then return end
    local frame = window
    local K = Kit()
    frame.title:SetText(T("rp_title"))
    if frame.farolInHub then frame.title:Hide() else frame.title:Show() end
    frame.toggle:SetText(Rep.Enabled() and T("rp_turn_off") or T("rp_turn_on"))
    if not frame.clear.farolAsk then frame.clear:SetText(T("rp_clear")) end
    HideAll(frame)
    local top = frame.farolInHub and -10 or -44
    if not Rep.Enabled() or not K then
        frame.offText:ClearAllPoints(); frame.offText:SetPoint("TOPLEFT", 30, top - 40); frame.offText:SetWidth(700)
        frame.offText:SetText(T("rp_off_text")); frame.offText:Show()
        if K then
            local p = K.Panel(frame, "off", 10, top, 750, 150)
            for _, part in ipairs(p.parts) do part:Show() end
            p.title:SetText(T("rp_off_title")); p.sub:SetText("")
        end
        frame.toggle:ClearAllPoints(); frame.toggle:SetPoint("TOPLEFT", 30, top - 110); frame.toggle:Show()
        if K and K.Skin then K.Skin(frame.toggle, frame.farolInHub and "primary" or nil) end
        return
    end
    K.ShowPanels(frame, true)
    local W, H = 770, 530
    if frame.farolInHub then W, H = K.Area(frame, 770, 530) end
    ext = W - 770
    fit = frame.farolInHub and math.max(ROWS, math.min(MAX_ROWS, math.floor((H - 172) / ROW_H))) or ROWS
    local e1, e2 = math.floor(ext / 2), ext - math.floor(ext / 2) -- metade para o nome, metade para a barra
    for key, col in pairs(BASE_COLS) do
        local x = col[1] + ((key == "lv" or key == "bar") and e1 or (key == "name" and 0 or ext))
        local w = col[2] + (key == "name" and e1 or (key == "bar" and e2 or 0))
        COLS[key] = { x, w }
    end
    local all = { frame.head }
    for _, row in ipairs(frame.rows) do all[#all + 1] = row end
    for _, row in ipairs(all) do
        row:SetWidth(LIST_W + ext - 22)
        for key, fs in pairs({ name = row.name, lv = row.lv, prog = row.prog, today = row.today, next = row.next }) do
            fs:ClearAllPoints(); fs:SetPoint("LEFT", row, "LEFT", COLS[key][1], 0); fs:SetWidth(COLS[key][2])
        end
        row.back:ClearAllPoints(); row.back:SetPoint("LEFT", row, "LEFT", COLS.bar[1], 0); row.back:SetSize(COLS.bar[2], 6)
        row.fill:ClearAllPoints(); row.fill:SetPoint("LEFT", row, "LEFT", COLS.bar[1], 0)
    end
    local off = frame.farolPanels and frame.farolPanels.off
    if off then for _, part in ipairs(off.parts) do part:Hide() end end
    -- Lista
    local count, today, week = Rep.Totals()
    local list = K.Panel(frame, "list", 10, top, (LIST_W + ext), frame.farolInHub and (H - 30) or 500)
    list.title:SetText(T("rp_title"))
    list.sub:SetText(string.format(ns.TN("rp_head", count), count, Signed(today), Signed(week)))
    for i, b in ipairs(frame.filters) do
        b:SetText(T(FILTER_KEY[b.key]))
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", 24 + (i - 1) * 100, top - 36); b:Show()
        if b.key == filter then b:LockHighlight() else b:UnlockHighlight() end
    end
    local rows = Rep.List(filter)
    if not selected or not (function() for _, e in ipairs(live) do if e.id == selected then return true end end end)() then
        selected = nil
        local watched = ns.GetWatchedFaction and select(2, pcall(ns.GetWatchedFaction)) or nil
        local wid = type(watched) == "table" and watched.id or nil
        for _, r in ipairs(Rep.List("all")) do if r.e.id == wid then selected = r.e.id end end
        if not selected then
            local best
            for _, r in ipairs(Rep.List("week")) do best = best or r.e.id end
            selected = best or (live[1] and live[1].id)
        end
    end
    lastLines = #rows
    offset = math.max(0, math.min(offset, math.max(0, #rows - fit)))
    frame.head:ClearAllPoints(); frame.head:SetPoint("TOPLEFT", 24, top - 66); HeadRow(frame.head)
    for i, row in ipairs(frame.rows) do
        local r = i <= fit and rows[offset + i]
        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 24, top - 66 - i * ROW_H)
        if r then ShowRow(row, r) end
    end
    local foot = ns.Dim(K.Text(frame, "foot", "GameFontHighlightSmall", 24, top - 66 - (fit + 1) * ROW_H - 6, (LIST_W + ext) - 28))
    if count == 0 then foot:SetText(T("rp_none"))
    elseif #rows == 0 then foot:SetText(T("rp_none_filter"))
    else foot:SetText(T("rp_click")) end
    local note = ns.Dim(K.Text(frame, "closed", "GameFontHighlightSmall", 24, top - 66 - (fit + 1) * ROW_H - 22, (LIST_W + ext) - 28))
    if note.SetWordWrap then note:SetWordWrap(true) end
    note:SetText(collapsed > 0 and string.format(ns.TN("rp_collapsed", collapsed), collapsed) or "")
    -- Detalhes da facção escolhida
    local e
    for _, x in ipairs(live) do if x.id == selected then e = x end end
    local sel = K.Panel(frame, "sel", (SIDE_X + ext), top, SIDE_W, 196)
    sel.title:SetText(T("rp_sel_title")); sel.sub:SetText("")
    local name = K.Text(frame, "selName", "GameFontHighlight", (SIDE_X + ext) + 12, top - 36, SIDE_W - 24)
    local lv = K.Text(frame, "selLv", "GameFontHighlightSmall", (SIDE_X + ext) + 12, top - 54, SIDE_W - 24)
    local s = e and Rep.Stats(e)
    if e then
        Fit(name, e.name, SIDE_W - 24)
        lv:SetText(LevelColor(e.r) .. Level(e.r) .. "|r  " .. Progress(e))
        Pair(frame, K, "selMiss", T("rp_missing"), s.max and "--" or tostring(s.missing), top - 72)
        Pair(frame, K, "selToday", T("rp_today"), Signed(s.today), top - 90)
        Pair(frame, K, "selWeek", T("rp_week"), Signed(s.week), top - 108)
        Pair(frame, K, "selAvg", T("rp_avg"), s.avg > 0 and ("+" .. s.avg) or "--", top - 126)
    else
        name:SetText(T("rp_sel_none")); lv:SetText("")
        for i, key in ipairs({ "selMiss", "selToday", "selWeek", "selAvg" }) do Pair(frame, K, key, "", "", top - 54 - i * 18) end
    end
    local avgNote = ns.Dim(K.Text(frame, "selNote", "GameFontHighlightSmall", (SIDE_X + ext) + 12, top - 144, SIDE_W - 24))
    avgNote:SetText(e and T("rp_avg_note") or "")
    local eta = K.Text(frame, "selEta", "GameFontHighlight", (SIDE_X + ext) + 12, top - 160, SIDE_W - 24)
    if eta.SetWordWrap then eta:SetWordWrap(true) end
    eta:SetText(e and EtaLong(e, s) or "")
    if e and s.eta and ns.C then eta:SetText(ns.C.good .. EtaLong(e, s) .. "|r") end
    -- Últimos 14 dias
    local chart = K.Panel(frame, "chart", (SIDE_X + ext), top - 204, SIDE_W, 140)
    chart.title:SetText(T("rp_chart_title"))
    local values, labels = {}, {}
    local cols = Window(CHART_DAYS)
    if e then
        values = s.chart
    else
        local map = ByKey()
        for i, c in ipairs(cols) do
            local sum = 0
            for _, x in ipairs(live) do sum = sum + math.max(0, Gain(c.key and map[c.key], x.id)) end
            values[i] = sum
        end
    end
    Fit(chart.sub, e and e.name or T("rp_chart_all"), 90, true)
    local peak = 0
    for i = 1, CHART_DAYS do peak = math.max(peak, values[i] or 0) end
    local barW, step, base = 12, 17, top - 204 - 112
    local gr, gg, gb = K.ColorOf(ns.C and ns.C.good or "")
    for i, b in ipairs(frame.chart) do
        local v = values[i] or 0
        local h = peak > 0 and math.max(1, math.floor(80 * math.max(0, v) / peak)) or 1
        b:ClearAllPoints(); b:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", (SIDE_X + ext) + 18 + (i - 1) * step, base)
        b:SetSize(barW, 80)
        b.fill:SetSize(barW, h)
        if v > 0 then SetFill(b.fill, gr, gg, gb) else SetFill(b.fill, 0.3, 0.3, 0.3) end
        local when = ns.FormatWhen and cols[i] and ns.FormatWhen(cols[i].t) or ""
        when = string.gsub(when, "%s+%d+:%d+$", "")
        b.label = string.format(T("rp_chart_tip"), when, Signed(v))
        b:Show()
    end
    local old = ns.Dim(K.Text(frame, "chartOld", "GameFontHighlightSmall", (SIDE_X + ext) + 12, base - 6, 120))
    old:SetText(T("rp_chart_old"))
    local now = ns.Dim(K.Text(frame, "chartNow", "GameFontHighlightSmall", (SIDE_X + ext) + SIDE_W - 132, base - 6, 120, "RIGHT"))
    now:SetText(T("rp_chart_now"))
    -- Opções
    local opts = K.Panel(frame, "opts", (SIDE_X + ext), top - 352, SIDE_W, 148)
    opts.title:SetText(T("rp_opts_title")); opts.sub:SetText("")
    frame.warn:ClearAllPoints(); frame.warn:SetPoint("TOPLEFT", (SIDE_X + ext) + 10, top - 380)
    frame.warn.label:SetText(T("rp_warn_opt")); frame.warn:SetChecked(Opt("repWarn")); frame.warn:Show()
    frame.tip:ClearAllPoints(); frame.tip:SetPoint("TOPLEFT", (SIDE_X + ext) + 10, top - 406)
    frame.tip.label:SetText(T("rp_tip_opt")); frame.tip:SetChecked(Opt("repTip")); frame.tip:Show()
    frame.clear:ClearAllPoints(); frame.clear:SetPoint("TOPLEFT", (SIDE_X + ext) + 14, top - 440); frame.clear:Show()
    -- 3.47: na Central, "Registro" e apagar ficam no cabeçalho da seção (Hub.UpdateHead usa este frame.clear)
    if frame.farolInHub then
        frame.clear:Hide(); frame.toggle:Hide()
    else
        frame.toggle:ClearAllPoints(); frame.toggle:SetPoint("TOPLEFT", (SIDE_X + ext) + 14, top - 466); frame.toggle:Show()
    end
end

function Rep.ToggleWindow()
    window = window or CreateWindow()
    if window:IsShown() then window:Hide() else window:Show() end
end

function Rep.Open(id)
    window = window or CreateWindow()
    if id then Rep.Select(id) end
    if not window:IsShown() then window:Show() else pcall(RefreshWindow) end
end

---------------------------------------------------------------------------
-- Comando: /farol reputacoes [facção | ligar | desligar | aviso | tooltip | limpar]
---------------------------------------------------------------------------

local WORDS = {
    ligar = "on", on = "on", desligar = "off", off = "off",
    limpar = "clear", apagar = "clear", clear = "clear",
    aviso = "warn", notice = "warn", warn = "warn",
    tooltip = "tip", dica = "tip", previsao = "tip",
}
local SWITCH = { on = true, ligar = true, sim = true, off = false, desligar = false, nao = false }

local function Fold(text)
    if ns.Search and ns.Search.Fold then return ns.Search.Fold(text) end
    return string.lower(text)
end

function Rep.HandleCommand(rest)
    rest = ns.Trim(rest or "")
    if #rest > 200 then Print(T("rp_usage")) return end
    local word, tail = string.match(rest, "^(%a*)%s*(.-)$")
    local action = WORDS[string.lower(word or "")]
    if rest == "" then
        Rep.ToggleWindow()
    elseif action == "on" and tail == "" then
        Rep.SetEnabled(true)
    elseif action == "off" and tail == "" then
        Rep.SetEnabled(false)
    elseif action == "clear" and tail == "" then
        Rep.Clear()
    elseif action == "warn" or action == "tip" then
        local key = action == "warn" and "repWarn" or "repTip"
        local value = SWITCH[string.lower(tail)]
        if tail == "" then local db = DB() value = not (db and db[key] == true) end
        if value == nil then Print(T("rp_usage")) else Rep.SetOption(key, value) end
    elseif not Rep.Enabled() then
        Print(T("rp_off_hint"))
    else
        pcall(Rep.Sample)
        local shown = Clean(rest)
        local q = Fold(shown)
        local found = Rep.Find(function(name)
            return string.find(Fold(name), q, 1, true) and 1 or nil
        end)
        if #found == 0 then Print(string.format(T("rp_chat_none"), shown)) return end
        Print(string.format(T("rp_chat_head"), shown))
        for i = 1, math.min(CHAT_MAX, #found) do
            local r = found[i]
            local etaText = (not r.s.max) and string.format(T("rp_chat_eta"), EtaLong(r.e, r.s)) or ""
            Print(string.format(T("rp_chat_line"), r.e.name, Level(r.e.r), Progress(r.e), Signed(r.s.today),
                Signed(r.s.week), etaText))
        end
        local extra = #found - CHAT_MAX
        if extra > 0 then Print(string.format(T(extra == 1 and "rp_chat_more_1" or "rp_chat_more"), extra)) end
    end
end

---------------------------------------------------------------------------
-- Eventos: login, até 5 s depois de cada mudança e ao sair
---------------------------------------------------------------------------

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "UPDATE_FACTION", "PLAYER_LOGOUT" }) do
    pcall(events.RegisterEvent, events, event)
end
local clock, dirty, dirtyAt, lastRead = 0, false, 0, -100
local Tick -- 3.52: só acorda com uma leitura marcada
-- O intervalo entre leituras usa o tempo do jogo (o relógio do módulo para enquanto ele dorme).
local function GameTime() local ok, t = pcall(GetTime); return ok and tonumber(t) or 0 end
local function ReadNow()
    lastRead = GameTime()
    dirty = false
    if (pcall(Rep.Sample)) and window and window:IsShown() then pcall(RefreshWindow) end
end
events:SetScript("OnEvent", function(_, event)
    if not DB() or not Rep.Enabled() then return end
    if event == "UPDATE_FACTION" then
        if not dirty then dirty, dirtyAt = true, clock; ns.Wake(events, Tick, "Reputation") end
    else
        ReadNow()
    end
end)
Tick = function(_, elapsed)
    clock = clock + (tonumber(elapsed) or 0)
    if dirty and not Rep.Enabled() then dirty = false end
    if dirty and clock - dirtyAt >= READ_DELAY and GameTime() - lastRead >= READ_GAP then ReadNow() end
    if not dirty then ns.Sleep(events) end
end
