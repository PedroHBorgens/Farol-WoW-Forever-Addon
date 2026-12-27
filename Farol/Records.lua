-- Farol - Recordes pessoais (3.64): o seu melhor de sempre — dia e sessão com mais ouro e XP, dia com mais missões,
-- o nível subido mais rápido, a masmorra mais rápida (de cada uma) e a com mais saques, a luta com mais dano e o maior
-- dano por segundo. Lê só o que o Farol já anota (linha do tempo, masmorras, registro de combate, números da sessão);
-- guarda só números, datas, o nome da masmorra e o nome do SEU personagem (nunca de outros jogadores).
-- Desligado até o jogador ligar (regra 8: db.recordLog); o aviso "novo recorde" também (db.recordWarn).
-- Farol - Personal records (3.64): your best ever. Read only; nothing is sent.
local _, ns = ...

local Records = {}
ns.Records = Records

local STRINGS = {
    pt = {
        rec_title      = "Recordes",
        rec_sub        = "%d recordes",              rec_sub_1 = "%d recorde",
        rec_dayGold    = "Dia com mais ouro",
        rec_dayXP      = "Dia com mais XP",
        rec_dayQuests  = "Dia com mais missões",
        rec_sessGold   = "Sessão com mais ouro",
        rec_sessXP     = "Sessão com mais XP",
        rec_levelFast  = "Nível mais rápido",
        rec_runFast    = "Masmorra mais rápida",
        rec_runLoot    = "Masmorra com mais saques",
        rec_fightDmg   = "Luta com mais dano",
        rec_fightDps   = "Maior dano por segundo",
        rec_quests     = "%d missões",                rec_quests_1 = "%d missão",
        rec_items      = "%d itens",                  rec_items_1 = "%d item",
        rec_dps        = "%s por segundo",
        rec_level      = "nível %d",
        rec_on_day     = "em %s",
        rec_dungeons   = "Mais rápida de cada masmorra:",
        rec_new        = "Novo recorde: %s — %s",
        rec_empty      = "Nenhum recorde ainda: eles aparecem enquanto você joga.",
        rec_hint_tl    = "Ligue a Linha do tempo para os recordes do dia.",
        rec_hint_cbt   = "Ligue o Registro de combate para os recordes de luta.",
        rec_tip_click  = "Clique para ver todos no chat.",
        rec_chat_head  = "Recordes pessoais:",
        rec_on         = "Recordes pessoais ligados: cartão na Início da Central (/farol recordes).",
        rec_off        = "Recordes pessoais desligados (o que já foi anotado continua guardado).",
        rec_warn_on    = "Aviso de novo recorde ligado.",
        rec_warn_off   = "Aviso de novo recorde desligado.",
        rec_clear_ask  = "Apagar %d recordes? Digite /farol recordes limpar de novo em 10 s para confirmar.",
        rec_clear_ask_1 = "Apagar %d recorde? Digite /farol recordes limpar de novo em 10 s para confirmar.",
        rec_cleared    = "Recordes apagados.",
        rec_usage      = "uso: /farol recordes [ligar||desligar||aviso ligar||aviso desligar||limpar]",
        help_records   = "  /farol recordes       - seus recordes: dia e sessão com mais ouro e XP, masmorra e nível mais rápidos",
        news_records   = "Recordes pessoais: o seu melhor dia, sessão, nível, masmorra e luta, num cartão da Início e em /farol recordes, com aviso opcional de novo recorde — desligado (ligue em /farol recordes ligar)",
        st_records     = "Recordes pessoais",
    },
    en = {
        rec_title      = "Records",
        rec_sub        = "%d records",               rec_sub_1 = "%d record",
        rec_dayGold    = "Best gold day",
        rec_dayXP      = "Best XP day",
        rec_dayQuests  = "Most quests in a day",
        rec_sessGold   = "Best gold session",
        rec_sessXP     = "Best XP session",
        rec_levelFast  = "Fastest level",
        rec_runFast    = "Fastest dungeon",
        rec_runLoot    = "Most loot in a dungeon",
        rec_fightDmg   = "Most damage in a fight",
        rec_fightDps   = "Highest damage per second",
        rec_quests     = "%d quests",                 rec_quests_1 = "%d quest",
        rec_items      = "%d items",                  rec_items_1 = "%d item",
        rec_dps        = "%s per second",
        rec_level      = "level %d",
        rec_on_day     = "on %s",
        rec_dungeons   = "Fastest run of each dungeon:",
        rec_new        = "New record: %s — %s",
        rec_empty      = "No records yet: they show up as you play.",
        rec_hint_tl    = "Turn on the Timeline for the daily records.",
        rec_hint_cbt   = "Turn on the Combat log for the fight records.",
        rec_tip_click  = "Click to see them all in the chat.",
        rec_chat_head  = "Personal records:",
        rec_on         = "Personal records on: a card on the hub's Home (/farol records).",
        rec_off        = "Personal records off (what was noted stays saved).",
        rec_warn_on    = "New record notice on.",
        rec_warn_off   = "New record notice off.",
        rec_clear_ask  = "Delete %d records? Type /farol records clear again within 10 s to confirm.",
        rec_clear_ask_1 = "Delete %d record? Type /farol records clear again within 10 s to confirm.",
        rec_cleared    = "Records deleted.",
        rec_usage      = "usage: /farol records [on||off||warn on||warn off||clear]",
        help_records   = "  /farol records        - your records: best gold and XP day and session, fastest dungeon and level",
        news_records   = "Personal records: your best day, session, level, dungeon and fight, on a Home card and in /farol records, with an optional new record notice — off (turn it on with /farol records on)",
        st_records     = "Personal records",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function TN(key, n) return string.format(ns.TN and ns.TN(key, n) or T(key), n) end
local function Print(msg) ns.Print(msg) end
local function DB() return ns.GetDB and ns.GetDB() end

local MAXV = 1e12             -- teto de qualquer número (cobre, XP, dano)
local MAX_RUNS = 60           -- masmorras diferentes guardadas na "mais rápida de cada"
local NAME_MAX = 40
local MIN_LEVEL_SECONDS = 60  -- nível em menos de 1 min = leitura estranha (não vale recorde)
local MIN_FIGHT_SECONDS = 10  -- dano por segundo só de lutas de 10 s ou mais
local MAX_SEGMENT = 6 * 3600  -- um trecho de tempo jogado nunca conta mais que isso (relógio estranho)

-- Ordem da lista; low = menor é melhor; kind = como mostrar o valor; from = de onde vem (para as dicas).
local KINDS = {
    { key = "dayGold",   kind = "money", from = "day" },
    { key = "dayXP",     kind = "big",   from = "day" },
    { key = "dayQuests", kind = "quests", from = "day" },
    { key = "sessGold",  kind = "money", from = "session" },
    { key = "sessXP",    kind = "big",   from = "session" },
    { key = "levelFast", kind = "time",  low = true, from = "level" },
    { key = "runFast",   kind = "time",  low = true, from = "run" },
    { key = "runLoot",   kind = "items", from = "run" },
    { key = "fightDmg",  kind = "big",   from = "fight" },
    { key = "fightDps",  kind = "dps",   from = "fight" },
}
local BY_KEY = {}
for _, k in ipairs(KINDS) do BY_KEY[k.key] = k end
Records.KINDS = KINDS

local function Num(v, lo, hi)
    if type(v) ~= "number" or (ns.IsSecret and ns.IsSecret(v)) or v ~= v or v < lo or v > hi then return nil end
    return v
end
local function Int(v, lo, hi) v = Num(v, lo, hi); return v and math.floor(v) or nil end

local function Clock()
    local ok, t = pcall(Records.clock or time)
    return ok and Int(t, 0, 4e9) or 0
end

-- Nome seguro (masmorra ou o seu personagem): sem "|", sem controle, até 40 letras (UTF-8).
local function CleanName(text)
    if type(text) ~= "string" or (ns.IsSecret and ns.IsSecret(text)) then return nil end
    text = string.gsub(ns.Trim(text, 1024), "[|%c]", "")
    text = ns.Trim(text)
    local out, count = {}, 0
    for char in string.gmatch(text, "[\1-\127\194-\244][\128-\191]*") do
        count = count + 1
        if count > NAME_MAX then break end
        out[#out + 1] = char
    end
    text = table.concat(out)
    return text ~= "" and text or nil
end
Records.CleanName = CleanName

local function ValidDay(d)
    d = Int(d, 20000101, 21001231)
    if not d then return nil end
    local m, day = math.floor(d / 100) % 100, d % 100
    if m < 1 or m > 12 or day < 1 or day > 31 then return nil end
    return d
end

function Records.Enabled()
    local db = DB()
    return db ~= nil and db.recordLog == true
end

---------------------------------------------------------------------------
-- Dados salvos: FarolDB.records = { [chave] = { v, t, p?, d?, c?, n?, l? } } e
-- FarolDB.recordRuns = { {n, s, t, c?} } (a mais rápida de cada masmorra, no máx. 60)
---------------------------------------------------------------------------

local function CleanEntry(key, e)
    if type(e) ~= "table" then return nil end
    local k = BY_KEY[key]
    local v = k.low and Int(e.v, 1, 30 * 86400) or Int(e.v, 1, MAXV)
    local t = Int(e.t, 1, 4e9)
    if not v or not t then return nil end
    local c = { v = v, t = t }
    c.p = Int(e.p, 1, 4e9)              -- sessão (hora em que começou)
    c.d = ValidDay(e.d)                  -- dia (AAAAMMDD)
    c.c = CleanName(e.c)                 -- o seu personagem
    c.n = CleanName(e.n)                 -- masmorra
    c.l = Int(e.l, 1, 1000)              -- nível alcançado (nível mais rápido)
    return c
end

function Records.Sanitize(saved)
    local out = {}
    if type(saved) ~= "table" then return out end
    for _, k in ipairs(KINDS) do -- só as chaves conhecidas (nunca percorre um arquivo adulterado enorme)
        local e = CleanEntry(k.key, rawget(saved, k.key))
        if e then out[k.key] = e end
    end
    return out
end

local function CleanRun(e)
    if type(e) ~= "table" then return nil end
    local n, s, t = CleanName(e.n), Int(e.s, 60, 7 * 86400), Int(e.t, 1, 4e9)
    if not (n and s and t) then return nil end
    return { n = n, s = s, t = t, c = CleanName(e.c) }
end

function Records.SanitizeRuns(saved)
    local list = ns.KeepLast(saved, MAX_RUNS * 2, CleanRun)
    local best, out = {}, {}
    for _, e in ipairs(list) do
        local b = best[e.n]
        if not b or e.s < b.s then best[e.n] = e end
    end
    for _, e in ipairs(list) do
        if best[e.n] == e then out[#out + 1] = e end
    end
    table.sort(out, function(a, b)
        if a.t ~= b.t then return a.t < b.t end
        return a.n < b.n
    end)
    while #out > MAX_RUNS do table.remove(out, 1) end -- lista pequena (já cortada acima)
    return out
end

local function Recs()
    local db = DB()
    if not db then return {} end
    if type(db.records) ~= "table" then db.records = {} end
    return db.records
end
local function RunList()
    local db = DB()
    if not db then return {} end
    if type(db.recordRuns) ~= "table" then db.recordRuns = {} end
    return db.recordRuns
end

local function Me()
    if not ns.CurrentCharacter then return nil end
    local ok, name = pcall(ns.CurrentCharacter)
    return ok and CleanName(name) or nil
end

---------------------------------------------------------------------------
-- Valores na tela
---------------------------------------------------------------------------

local function Big(n) return ns.FormatBig and ns.FormatBig(n) or tostring(n) end
local function Money(c) return ns.FormatMoney and ns.FormatMoney(c) or tostring(c) end
local function Duration(s)
    s = math.floor(s)
    if s < 3600 then return string.format("%dm %02ds", math.floor(s / 60), s % 60) end
    return ns.FormatDuration and ns.FormatDuration(s) or tostring(s)
end

function Records.Label(key) return T("rec_" .. key) end

function Records.Value(key, e)
    local k = BY_KEY[key]
    if not k or type(e) ~= "table" then return "" end
    if k.kind == "money" then return Money(e.v) end
    if k.kind == "big" then return Big(e.v) end
    if k.kind == "quests" then return TN("rec_quests", e.v) end
    if k.kind == "items" then return TN("rec_items", e.v) end
    if k.kind == "dps" then return string.format(T("rec_dps"), Big(e.v)) end
    return Duration(e.v)
end

-- Dia AAAAMMDD no formato do idioma ("20/12/26" / "Dec 20 '26"), sem hora (o recorde é do dia inteiro).
local function DayText(d)
    local y, m, day = math.floor(d / 10000), math.floor(d / 100) % 100, d % 100
    local months = {}
    for name in string.gmatch(T("months"), "[^,]+") do months[#months + 1] = name end
    local tokens = { DD = string.format("%02d", day), D = tostring(day), MM = string.format("%02d", m),
        YY = string.format("%02d", y % 100), YYYY = tostring(y), MON = months[m] or tostring(m) }
    return (string.gsub(T("when_date_year"), "%u+", function(k) return tokens[k] or k end))
end

-- "20/12/26 · Nome" (dia), "Hoje 21:42 · Masmorra · Nome" (o resto)
function Records.Detail(key, e)
    if type(e) ~= "table" then return "" end
    local parts = {}
    if e.d then
        parts[1] = DayText(e.d)
    else
        local ok, when = pcall(ns.FormatWhen or tostring, e.t)
        parts[1] = ok and type(when) == "string" and when or ""
    end
    if e.l then parts[#parts + 1] = string.format(T("rec_level"), e.l) end
    if e.n then parts[#parts + 1] = e.n end
    if e.c then parts[#parts + 1] = e.c end
    return table.concat(parts, " · ")
end

---------------------------------------------------------------------------
-- Anotar: Offer(chave, valor, extra, silencioso). Bater um recorde de outro dia/sessão avisa (com o aviso ligado);
-- no mesmo dia/sessão só atualiza. O primeiro de cada tipo nunca avisa.
---------------------------------------------------------------------------

local cache -- { list, n } guardado até mudar (tabela compartilhada: quem recebe só lê)
function Records.Touch() cache = nil end

local function Better(k, v, old)
    if k.low then return v < old end
    return v > old
end

local function Warn(key, e)
    local db = DB()
    if not (db and db.recordWarn == true) then return end
    local W = ns.Warnings
    if W and W.Notice then
        pcall(W.Notice, string.format(T("rec_new"), Records.Label(key), Records.Value(key, e)), "record")
    end
end

local function Offer(key, v, extra, silent)
    local k = BY_KEY[key]
    if not k or not Records.Enabled() then return false end
    v = k.low and Int(v, 1, 30 * 86400) or Int(v, 1, MAXV)
    if not v then return false end
    local recs = Recs()
    local old = recs[key]
    if old and not Better(k, v, old.v) then return false end
    local e = { v = v, t = Clock() }
    if e.t < 1 then e.t = 1 end
    if extra then
        e.p, e.d, e.n, e.l = extra.p, extra.d, extra.n, extra.l
        e.c = extra.c
        if extra.t then e.t = extra.t end
    end
    e = CleanEntry(key, e)
    if not e then return false end
    recs[key] = e
    cache = nil
    local samePeriod = old and ((e.d and old.d == e.d) or (e.p and old.p == e.p))
    if old and not samePeriod and not silent then Warn(key, e) end
    return true
end
Records.Offer = Offer

-- Masmorra: a mais rápida de cada uma (lista) e os recordes gerais.
function Records.OnRun(run, silent)
    if not Records.Enabled() or type(run) ~= "table" then return end
    local n, s, t = CleanName(run.n), Int(run.s, 60, 7 * 86400), Int(run.t, 1, 4e9)
    if not (n and s) then return end
    local c = Me()
    local endT = t and math.min(4e9, t + s) or nil
    Offer("runFast", s, { n = n, c = c, t = endT }, silent)
    local loot = Int(run.l, 1, 100000)
    if loot then Offer("runLoot", loot, { n = n, c = c, t = endT }, silent) end
    local list = RunList()
    for i, e in ipairs(list) do
        if e.n == n then
            if s < e.s then list[i] = { n = n, s = s, t = endT or Clock(), c = c }; cache = nil end
            return
        end
    end
    list[#list + 1] = { n = n, s = s, t = endT or Clock(), c = c }
    while #list > MAX_RUNS do table.remove(list, 1) end
    cache = nil
end

-- Luta (registro de combate): dano total e dano por segundo (lutas de 10 s ou mais).
function Records.OnFight(f, silent)
    if not Records.Enabled() or type(f) ~= "table" then return end
    local d, s, t = Int(f.d, 1, MAXV), Int(f.s, 0, 86400), Int(f.t, 1, 4e9)
    if not d then return end
    local c = Me()
    Offer("fightDmg", d, { c = c, t = t }, silent)
    if s and s >= MIN_FIGHT_SECONDS then Offer("fightDps", math.floor(d / s), { c = c, t = t }, silent) end
end

-- Dia da linha do tempo (conta inteira): ouro ganho, XP e missões.
function Records.OnDay(day, silent)
    if not Records.Enabled() or type(day) ~= "table" then return end
    local d = ValidDay(day.d)
    if not d then return end
    local net = (Num(day.qg, -MAXV, MAXV) or 0) + (Num(day.lg, -MAXV, MAXV) or 0)
        + (Num(day.sg, -MAXV, MAXV) or 0) + (Num(day.og, -MAXV, MAXV) or 0)
    if net > 0 then Offer("dayGold", net, { d = d }, silent) end
    local x = Int(day.x, 1, MAXV)
    if x then Offer("dayXP", x, { d = d }, silent) end
    local n = Int(day.n, 1, 100000)
    if n then Offer("dayQuests", n, { d = d }, silent) end
end

-- Números da sessão (ouro ganho e XP desde que entrou).
-- 3.80.3: o ouro de um dia já anotado mudou (correção na Linha do tempo). Se o recorde de ouro era desse dia, procura o
-- melhor entre os dias guardados; `restore` = o recorde de antes (Desfazer). Devolve o recorde trocado, sem avisar nada.
function Records.DayChanged(d, restore)
    if not Records.Enabled() then return nil end
    local recs = Recs()
    local old = recs.dayGold
    if old and old.d ~= d then old = nil end
    if old then recs.dayGold = nil end
    local days = ns.Timeline and ns.Timeline.Days and ns.Timeline.Days() or {}
    for _, day in ipairs(days) do
        if old or day.d == d then Records.OnDay(day, true) end
    end
    local back = restore and CleanEntry("dayGold", restore)
    if back and (not recs.dayGold or recs.dayGold.v <= back.v) then recs.dayGold = back end
    cache = nil
    return old
end

function Records.OnSession(silent)
    if not Records.Enabled() then return end
    local p = ns.SessionClock and Int(ns.SessionClock(), 1, 4e9)
    if not p then return end
    local c = Me()
    local okG, gold = pcall(ns.GetSessionMoney or function() return nil end)
    gold = okG and Int(gold, 1, MAXV)
    if gold then Offer("sessGold", gold, { p = p, c = c }, silent) end
    local okX, xp = pcall(ns.GetSessionXP or function() return nil end)
    xp = okX and Int(xp, 1, MAXV)
    if xp then Offer("sessXP", xp, { p = p, c = c }, silent) end
end

-- Recordes a partir do que já está salvo (ao ligar e ao entrar): sem aviso.
function Records.Seed()
    if not Records.Enabled() then return end
    if ns.Timeline and ns.Timeline.Days then
        local ok, days = pcall(ns.Timeline.Days)
        if ok and type(days) == "table" then
            for _, day in ipairs(days) do Records.OnDay(day, true) end
        end
    end
    local runs = type(FarolCharDB) == "table" and type(FarolCharDB.runs) == "table" and FarolCharDB.runs.list
    if type(runs) == "table" then
        for _, run in ipairs(runs) do Records.OnRun(run, true) end
    end
    local fights = type(FarolCharDB) == "table" and type(FarolCharDB.combat) == "table" and FarolCharDB.combat.list
    if type(fights) == "table" then
        for _, f in ipairs(fights) do Records.OnFight(f, true) end
    end
end

---------------------------------------------------------------------------
-- Nível mais rápido: tempo jogado no nível (FarolCharDB.recLevel = { l, p, f }), somado só com a função ligada.
-- f = o nível começou com o Farol olhando (senão o tempo de antes não foi contado e não vale recorde).
---------------------------------------------------------------------------

local segStart -- GetTime do começo do trecho atual (memória)

local function GameTime()
    local ok, t = pcall(GetTime)
    return ok and Num(t, 0, 1e12) or nil
end
local function UnitLevelNow()
    local ok, l = pcall(UnitLevel, "player")
    return ok and Int(l, 1, 1000) or nil
end

function Records.SanitizeLevel(saved)
    if type(saved) ~= "table" then return nil end
    local l = Int(saved.l, 1, 1000)
    if not l then return nil end
    return { l = l, p = Int(saved.p, 0, 30 * 86400) or 0, f = saved.f == true or nil }
end

local function LevelData()
    if type(FarolCharDB) ~= "table" then return nil end
    local rec = Records.SanitizeLevel(FarolCharDB.recLevel)
    FarolCharDB.recLevel = rec
    return rec
end

local function Accumulate()
    local now = GameTime()
    if not (now and segStart and type(FarolCharDB) == "table") then segStart = now; return end
    local rec = FarolCharDB.recLevel
    if type(rec) == "table" and type(rec.p) == "number" then
        local dt = now - segStart
        if dt > 0 then rec.p = math.min(30 * 86400, rec.p + math.floor(math.min(dt, MAX_SEGMENT))) end
    end
    segStart = now
end

function Records.StartLevel()
    if not Records.Enabled() or type(FarolCharDB) ~= "table" then segStart = nil; return end
    local level = UnitLevelNow()
    local rec = LevelData()
    if level and (not rec or rec.l ~= level) then
        FarolCharDB.recLevel = { l = level, p = 0 } -- começou sem ver o nível inteiro: não vale recorde
    end
    segStart = GameTime()
end

function Records.OnLevel(level)
    if not Records.Enabled() or type(FarolCharDB) ~= "table" then return end
    level = Int(level, 2, 1000)
    if not level then return end
    Accumulate()
    local rec = LevelData()
    if rec and rec.f and rec.l == level - 1 and rec.p >= MIN_LEVEL_SECONDS then
        Offer("levelFast", rec.p, { l = level, c = Me() })
    end
    FarolCharDB.recLevel = { l = level, p = 0, f = true }
    segStart = GameTime()
end

---------------------------------------------------------------------------
-- Lista, cartão da Início e chat
---------------------------------------------------------------------------

-- { {key, e} } do mais recente para o mais antigo; .n = quantos.
function Records.List()
    if cache then return cache end
    local recs, list = Recs(), {}
    for _, k in ipairs(KINDS) do
        local e = recs[k.key]
        if type(e) == "table" and type(e.v) == "number" then list[#list + 1] = { key = k.key, e = e } end
    end
    table.sort(list, function(a, b)
        local ta, tb = a.e.t or 0, b.e.t or 0
        if ta ~= tb then return ta > tb end
        return a.key < b.key
    end)
    cache = list
    return list
end

function Records.Runs()
    local out = {}
    for _, e in ipairs(RunList()) do if type(e) == "table" and e.n and e.s then out[#out + 1] = e end end
    table.sort(out, function(a, b)
        if a.n ~= b.n then return a.n < b.n end
        return a.s < b.s
    end)
    return out
end

local function Hints()
    local out = {}
    local db = DB() or {}
    if db.timeline ~= true then out[#out + 1] = T("rec_hint_tl") end
    if db.combatLog ~= true then out[#out + 1] = T("rec_hint_cbt") end
    return out
end

-- Linhas do cartão: o nome do recorde + o valor; embaixo (fonte pequena) a data e de quem/onde.
-- maxRecs = quantos cabem (3 no cartão de 6 linhas, 2 no de 4). Devolve as linhas e o total de recordes.
function Records.Rows(maxRecs)
    maxRecs = maxRecs or 3
    local list = Records.List()
    local rows = {}
    if #list == 0 then
        rows[1] = { ns.C.dim .. T("rec_empty") .. "|r", "", small = true, fit = true }
        for _, h in ipairs(Hints()) do
            if #rows < maxRecs * 2 then rows[#rows + 1] = { ns.C.dim .. h .. "|r", "", small = true, fit = true } end
        end
        return rows, 0
    end
    for i = 1, math.min(maxRecs, #list) do
        local r = list[i]
        rows[#rows + 1] = { Records.Label(r.key), Records.Value(r.key, r.e), wrap = true }
        rows[#rows + 1] = { ns.C.dim .. Records.Detail(r.key, r.e) .. "|r", "", small = true, fit = true }
    end
    return rows, #list
end

-- Tooltip do cartão: todos os recordes.
function Records.Tooltip(owner)
    if not GameTooltip then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:AddLine(T("rec_title"))
    local list = Records.List()
    if #list == 0 then GameTooltip:AddLine(T("rec_empty"), 0.75, 0.75, 0.75, true) end
    for _, k in ipairs(KINDS) do
        local e = Recs()[k.key]
        if type(e) == "table" then
            GameTooltip:AddDoubleLine(Records.Label(k.key), Records.Value(k.key, e), 1, 0.82, 0, 1, 1, 1)
            GameTooltip:AddLine("  " .. Records.Detail(k.key, e), 0.75, 0.75, 0.75)
        end
    end
    GameTooltip:AddLine(T("rec_tip_click"), 0.75, 0.75, 0.75)
    GameTooltip:Show()
end

local function PrintList()
    local recs = Recs()
    local any = false
    Print(T("rec_chat_head"))
    for _, k in ipairs(KINDS) do
        local e = recs[k.key]
        if type(e) == "table" then
            any = true
            Print("  " .. Records.Label(k.key) .. ": " .. Records.Value(k.key, e) .. " (" .. Records.Detail(k.key, e) .. ")")
        end
    end
    if not any then Print("  " .. T("rec_empty")) end
    local runs = Records.Runs()
    if #runs > 0 then
        Print(T("rec_dungeons"))
        for i = 1, math.min(20, #runs) do
            local e = runs[i]
            Print("  " .. e.n .. ": " .. Duration(e.s) .. (e.c and (" (" .. e.c .. ")") or ""))
        end
    end
    for _, h in ipairs(Hints()) do Print(h) end
end
Records.PrintList = PrintList

function Records.Count()
    local n = 0
    for _, k in ipairs(KINDS) do if type(Recs()[k.key]) == "table" then n = n + 1 end end
    return n
end

---------------------------------------------------------------------------
-- Ligar, desligar e o comando
---------------------------------------------------------------------------

local function Refresh()
    if ns.RefreshOptions then pcall(ns.RefreshOptions) end
    if ns.Hub and ns.Hub.Refresh then pcall(ns.Hub.Refresh) end
end

function Records.SetEnabled(value)
    local db = DB()
    if not db then return end
    db.recordLog = value == true
    cache = nil
    Print(db.recordLog and T("rec_on") or T("rec_off"))
    if db.recordLog then
        pcall(Records.Seed)
        pcall(Records.StartLevel)
    else
        segStart = nil
    end
    Refresh()
end

function Records.SetWarn(value)
    local db = DB()
    if not db then return end
    db.recordWarn = value == true
    Print(db.recordWarn and T("rec_warn_on") or T("rec_warn_off"))
    Refresh()
end

local clearAsk -- hora do 1º "limpar" (memória)
function Records.Clear()
    local db = DB()
    if not db then return end
    db.records, db.recordRuns = {}, {}
    cache, clearAsk = nil, nil
    Print(T("rec_cleared"))
    Refresh()
end

function Records.Command(rest)
    local a, b = string.match(string.lower(rest or ""), "^%s*(%S*)%s*(%S*)")
    a, b = a or "", b or ""
    if a == "ligar" or a == "on" then return Records.SetEnabled(true) end
    if a == "desligar" or a == "off" then return Records.SetEnabled(false) end
    if a == "aviso" or a == "warn" then
        if b == "ligar" or b == "on" then return Records.SetWarn(true) end
        if b == "desligar" or b == "off" then return Records.SetWarn(false) end
        return Print(T("rec_usage"))
    end
    if a == "limpar" or a == "apagar" or a == "clear" then
        local n = Records.Count() + #RunList()
        local now = Clock()
        if n == 0 or (clearAsk and now >= clearAsk and now - clearAsk <= 10) then return Records.Clear() end
        clearAsk = now
        return Print(TN("rec_clear_ask", n))
    end
    if a ~= "" then return Print(T("rec_usage")) end
    PrintList()
end

---------------------------------------------------------------------------
-- Eventos (só fazem algo com a função ligada)
---------------------------------------------------------------------------

local events = CreateFrame("Frame")
for _, ev in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_LEVEL_UP", "PLAYER_XP_UPDATE", "PLAYER_MONEY", "PLAYER_LOGOUT" }) do
    events:RegisterEvent(ev)
end
local seeded
events:SetScript("OnEvent", function(_, event, arg1)
    if not Records.Enabled() then return end
    if event == "PLAYER_ENTERING_WORLD" then
        if not seeded then seeded = true; pcall(Records.Seed) end
        if not segStart then pcall(Records.StartLevel) end
    elseif event == "PLAYER_LEVEL_UP" then
        pcall(Records.OnLevel, arg1)
    elseif event == "PLAYER_XP_UPDATE" then
        pcall(Accumulate)
        pcall(Records.OnSession)
    elseif event == "PLAYER_MONEY" then
        pcall(Records.OnSession)
    elseif event == "PLAYER_LOGOUT" then
        pcall(Accumulate)
    end
end)
