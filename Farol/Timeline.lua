--[[
  Farol - linha do tempo (3.38)

  Um resumo por dia, da conta inteira: ouro da conta no fim do dia, de onde veio o ouro (missões, saques,
  comerciante, outros — os mesmos números da origem do XP e do ouro, Sources.lua), XP ganho, níveis novos, masmorras,
  missões entregues e tempo jogado. Só números, no máximo 90 dias (FarolDB.timelineDays, validado ao carregar).

  Desligado até o jogador ligar (regra 8: db.timeline). Só lê o que o Farol já lê: nada é enviado nem pedido ao
  servidor. O "dia" é a data do computador do jogador.
]]

local _, ns = ...
local Timeline = {}
ns.Timeline = Timeline

local MAX_DAYS = 90
local MAXG = 1e12          -- teto de qualquer valor em cobre/XP
local STEP = 10            -- segundos entre as anotações
local RANGES = { 30, 60, 90 }

local STRINGS = {
    pt = {
        help_timeline  = "  /farol linha          - linha do tempo: ouro da conta e níveis dia a dia (até 90 dias)",
        tool_timeline  = "Linha do tempo...",  tool_timeline_desc = "ouro da conta e níveis dia a dia",
        news_timeline  = "Linha do tempo: o ouro da conta, de onde veio, níveis e masmorras dia a dia, até 90 dias — desligado (ligue em /farol linha)",
        hub_timeline   = "Linha do tempo",
        tl_title       = "Linha do tempo",
        tl_sub         = "ouro da conta e níveis, um ponto por dia",
        tl_days        = "%d dias",
        tl_gold        = "Ouro da conta",         tl_gold_sub = "todos os seus personagens",
        tl_period      = "Nestes %d dias",        tl_avg = "%s por dia jogado",
        tl_best        = "Melhor dia",            tl_worst = "Dia mais caro",
        tl_src_title   = "De onde veio (%d dias)",
        tl_src_sub     = "missões, saques e comerciante",
        tl_src_off     = "Para separar por origem, ligue \"Mostrar de onde vem o XP e o ouro\" em Configurações > Geral.",
        tl_balance     = "Saldo do período",
        tl_quests      = "Missões",               tl_loot = "Saques",
        tl_merchant    = "Comerciante (vendas - compras)",
        tl_other       = "Outros",
        tl_net         = "Saldo do dia",
        tl_lv_title    = "Níveis e XP",
        tl_levels      = "Níveis ganhos",         tl_xp = "XP ganho",
        tl_played      = "Dias jogados",          tl_of = "%d de %d",
        tl_runs        = "Masmorras",             tl_qn = "Missões entregues",
        tl_time        = "Tempo jogado",
        tl_leg_q       = "missões",  tl_leg_l = "saques",  tl_leg_s = "comerciante",  tl_leg_o = "outros",
        tl_leg_pos     = "ganho no dia",          tl_leg_neg = "gasto no dia",
        tl_leg_lv      = "número = nível novo",
        tl_today       = "hoje",
        tl_date        = "%02d/%02d",             tl_date_style = "dm", -- dia/mês
        tl_wd_0 = "domingo", tl_wd_1 = "segunda", tl_wd_2 = "terça", tl_wd_3 = "quarta", tl_wd_4 = "quinta",
        tl_wd_5 = "sexta", tl_wd_6 = "sábado",
        tl_mon_1 = "jan", tl_mon_2 = "fev", tl_mon_3 = "mar", tl_mon_4 = "abr", tl_mon_5 = "mai", tl_mon_6 = "jun",
        tl_mon_7 = "jul", tl_mon_8 = "ago", tl_mon_9 = "set", tl_mon_10 = "out", tl_mon_11 = "nov", tl_mon_12 = "dez",
        tl_tip_none    = "não jogou",
        tl_tip_end     = "Ouro da conta no fim do dia",
        tl_tip_level   = "nível %d alcançado",
        tl_tip_runs    = "%d masmorras",          tl_tip_runs_1 = "1 masmorra",
        tl_tip_qn      = "%d missões",            tl_tip_qn_1 = "1 missão",
        tl_off_title   = "Linha do tempo (desligada)",
        tl_off_text    = "Guarda um resumo por dia: o ouro da conta, de onde veio, os níveis, as masmorras e as missões.\nSó números, no máximo 90 dias, só no seu computador. Nada é gravado até você ligar.",
        tl_turn_on     = "Ligar registro",        tl_turn_off = "Desligar registro",
        tl_clear       = "Apagar histórico",
        tl_clear_ask   = "Apagar %d dias?",       tl_clear_ask_1 = "Apagar 1 dia?",
        tl_on          = "linha do tempo ligada: um resumo por dia, até 90 dias (/farol linha).",
        tl_off         = "linha do tempo desligada (o que já foi gravado continua lá).",
        tl_cleared     = "linha do tempo apagada.",
        tl_usage       = "uso: /farol linha [ligar||desligar||limpar]",
        st_timeline    = "Linha do tempo",
        -- 3.80.3: dia cujo ouro anotado não bate com o saldo da conta
        tl_fix_title   = "%s: o ouro não bate com o saldo da conta",
        tl_fix_vals    = "Anotado: %s     Pelo saldo: %s",
        tl_fix_do      = "Corrigir",              tl_fix_ask = "Corrigir mesmo?",
        tl_fix_skip    = "Ignorar",               tl_fix_undo = "Desfazer",
        tl_fix_done    = "%s: ouro do dia corrigido",
        tl_fix_skipped = "%s: aviso ignorado",
        tl_fix_now     = "Saldo do dia: %s",
        tl_fix_tip     = "Compara o ouro da conta no fim deste dia com o do dia anotado antes dele. Corrigir muda só \"Outros\" deste dia. Se você gastou ou ganhou mesmo esse ouro, use Ignorar.",
        -- 3.61: resumo da semana
        wk_title       = "Sua semana",            wk_sub = "últimos 7 dias",
        wk_gold        = "Ouro ganho",            wk_vs = "Semana anterior",
        wk_more        = "%s a mais",             wk_less = "%s a menos",
        wk_same        = "igual",                 wk_nodata = "sem dados",
        wk_xp          = "XP",
        wk_levels      = "%d níveis",             wk_levels_1 = "1 nível",
        wk_qr          = "Missões · masmorras",
        wk_time        = "Tempo jogado",
        wk_in_days     = "%s em %d dias",         wk_in_days_1 = "%s em 1 dia",
        wk_best        = "Melhor dia",
        wk_rep         = "+%s rep",
        wk_empty       = "Nenhum dia anotado nestes 7 dias.",
        wk_need        = "Ligue a Linha do tempo para ver a semana.",
        wk_chat_head   = "Sua semana (últimos 7 dias):",
        wk_chat_rep    = "Reputação que mais subiu",
        wk_on          = "resumo da semana ligado: cartão \"Sua semana\" na Início da Central (/farol semana).",
        wk_off         = "resumo da semana desligado (o cartão sai da Início).",
        wk_usage       = "uso: /farol semana [ligar||desligar]",
        help_week      = "  /farol semana         - resumo dos últimos 7 dias: ouro, XP, missões e masmorras",
        news_week      = "Sua semana: cartão na Início da Central com o ouro, o XP, as missões e as masmorras dos últimos 7 dias, comparado com a semana anterior — desligado (ligue em /farol semana ligar)",
        st_week        = "Resumo da semana",
    },
    en = {
        help_timeline  = "  /farol timeline       - timeline: account gold and levels day by day (up to 90 days)",
        tool_timeline  = "Timeline...",        tool_timeline_desc = "account gold and levels day by day",
        news_timeline  = "Timeline: account gold, where it came from, levels and dungeons day by day, up to 90 days — off (turn it on in /farol timeline)",
        hub_timeline   = "Timeline",
        tl_title       = "Timeline",
        tl_sub         = "account gold and levels, one point per day",
        tl_days        = "%d days",
        tl_gold        = "Account gold",          tl_gold_sub = "all your characters",
        tl_period      = "In these %d days",      tl_avg = "%s per day played",
        tl_best        = "Best day",              tl_worst = "Most expensive day",
        tl_src_title   = "Where it came from (%d days)",
        tl_src_sub     = "quests, loot and merchant",
        tl_src_off     = "To split it by source, turn on \"Show where the XP and gold come from\" in Settings > General.",
        tl_balance     = "Balance of the period",
        tl_quests      = "Quests",                tl_loot = "Loot",
        tl_merchant    = "Merchant (sales - purchases)",
        tl_other       = "Other",
        tl_net         = "Day balance",
        tl_lv_title    = "Levels and XP",
        tl_levels      = "Levels gained",         tl_xp = "XP gained",
        tl_played      = "Days played",           tl_of = "%d of %d",
        tl_runs        = "Dungeons",              tl_qn = "Quests turned in",
        tl_time        = "Time played",
        tl_leg_q       = "quests",   tl_leg_l = "loot",    tl_leg_s = "merchant",     tl_leg_o = "other",
        tl_leg_pos     = "earned",                tl_leg_neg = "spent",
        tl_leg_lv      = "number = new level",
        tl_today       = "today",
        tl_date        = "%02d/%02d",             tl_date_style = "mon", -- "Nov 8"
        tl_wd_0 = "Sunday", tl_wd_1 = "Monday", tl_wd_2 = "Tuesday", tl_wd_3 = "Wednesday", tl_wd_4 = "Thursday",
        tl_wd_5 = "Friday", tl_wd_6 = "Saturday",
        tl_mon_1 = "Jan", tl_mon_2 = "Feb", tl_mon_3 = "Mar", tl_mon_4 = "Apr", tl_mon_5 = "May", tl_mon_6 = "Jun",
        tl_mon_7 = "Jul", tl_mon_8 = "Aug", tl_mon_9 = "Sep", tl_mon_10 = "Oct", tl_mon_11 = "Nov", tl_mon_12 = "Dec",
        tl_tip_none    = "not played",
        tl_tip_end     = "Account gold at the end of the day",
        tl_tip_level   = "reached level %d",
        tl_tip_runs    = "%d dungeons",           tl_tip_runs_1 = "1 dungeon",
        tl_tip_qn      = "%d quests",             tl_tip_qn_1 = "1 quest",
        tl_off_title   = "Timeline (off)",
        tl_off_text    = "Keeps a summary per day: account gold, where it came from, levels, dungeons and quests.\nNumbers only, up to 90 days, only on your computer. Nothing is saved until you turn it on.",
        tl_turn_on     = "Turn on",               tl_turn_off = "Turn off",
        tl_clear       = "Clear history",
        tl_clear_ask   = "Delete %d days?",       tl_clear_ask_1 = "Delete 1 day?",
        tl_on          = "timeline on: one summary per day, up to 90 days (/farol timeline).",
        tl_off         = "timeline off (what was already saved stays there).",
        tl_cleared     = "timeline cleared.",
        tl_usage       = "usage: /farol timeline [on||off||clear]",
        st_timeline    = "Timeline",
        tl_fix_title   = "%s: gold does not match the balance",
        tl_fix_vals    = "Noted: %s     By the balance: %s",
        tl_fix_do      = "Fix",                   tl_fix_ask = "Really fix?",
        tl_fix_skip    = "Ignore",                tl_fix_undo = "Undo",
        tl_fix_done    = "%s: gold of the day fixed",
        tl_fix_skipped = "%s: notice ignored",
        tl_fix_now     = "Day balance: %s",
        tl_fix_tip     = "Compares the account gold at the end of this day with the day noted before it. Fix only changes \"Other\" of this day. If you really spent or earned that gold, use Ignore.",
        -- 3.61: week summary
        wk_title       = "Your week",             wk_sub = "last 7 days",
        wk_gold        = "Gold earned",           wk_vs = "Week before",
        wk_more        = "%s more",               wk_less = "%s less",
        wk_same        = "the same",              wk_nodata = "no data",
        wk_xp          = "XP",
        wk_levels      = "%d levels",             wk_levels_1 = "1 level",
        wk_qr          = "Quests · dungeons",
        wk_time        = "Time played",
        wk_in_days     = "%s over %d days",       wk_in_days_1 = "%s on 1 day",
        wk_best        = "Best day",
        wk_rep         = "+%s rep",
        wk_empty       = "No day noted in these 7 days.",
        wk_need        = "Turn on the Timeline to see your week.",
        wk_chat_head   = "Your week (last 7 days):",
        wk_chat_rep    = "Reputation that rose the most",
        wk_on          = "week summary on: \"Your week\" card on the hub's Home (/farol week).",
        wk_off         = "week summary off (the card leaves Home).",
        wk_usage       = "usage: /farol week [on||off]",
        help_week      = "  /farol week           - summary of the last 7 days: gold, XP, quests and dungeons",
        news_week      = "Your week: a card on the hub's Home with the gold, XP, quests and dungeons of the last 7 days, compared with the week before — off (turn it on with /farol week on)",
        st_week        = "Week summary",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function Print(msg) ns.Print(msg) end
local function DB() return ns.GetDB and ns.GetDB() end

local function Num(v, lo, hi)
    if type(v) ~= "number" or (ns.IsSecret and ns.IsSecret(v)) or v ~= v or v < lo or v > hi then return nil end
    return v
end
local function Int(v, lo, hi) v = Num(v, lo, hi); return v and math.floor(v) or nil end

function Timeline.Enabled()
    local db = DB()
    return db and db.timeline == true or false
end

-- Relógio do computador (os testes trocam Timeline.clock para simular outros dias).
local function Clock()
    local fn = Timeline.clock or time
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

---------------------------------------------------------------------------
-- Dados salvos
---------------------------------------------------------------------------

local function CleanDay(e)
    if type(e) ~= "table" then return nil end
    local d = ValidDay(e.d)
    if not d then return nil end
    local c = { d = d }
    c.g = Int(e.g, 0, MAXG)
    for _, k in ipairs({ "qg", "lg", "sg", "og" }) do c[k] = Int(e[k], -MAXG, MAXG) or 0 end
    c.qg, c.lg = math.max(0, c.qg), math.max(0, c.lg)
    c.x = Int(e.x, 0, MAXG) or 0
    c.n = Int(e.n, 0, 100000) or 0
    c.r = Int(e.r, 0, 10000) or 0
    c.u = Int(e.u, 0, 100) or 0
    c.v = Int(e.v, 1, 100)
    c.p = Int(e.p, 0, 86400) or 0
    if e.k == true then c.k = true end -- 3.80.3: o jogador mandou ignorar a diferença deste dia
    return c
end

function Timeline.Sanitize(saved)
    -- Arquivo adulterado enorme: KeepLast olha do fim para o começo e para no limite (tempo linear).
    local list = ns.KeepLast(saved, MAX_DAYS * 2, CleanDay)
    table.sort(list, function(a, b) return a.d < b.d end)
    local out = {}
    for _, e in ipairs(list) do
        if out[#out] and out[#out].d == e.d then out[#out] = e else out[#out + 1] = e end -- um por dia
    end
    while #out > MAX_DAYS do table.remove(out, 1) end -- no máximo 90 (lista pequena: já cortada acima)
    return out
end

local function Days()
    local db = DB()
    if not db then return {} end
    if type(db.timelineDays) ~= "table" then db.timelineDays = {} end
    return db.timelineDays
end
Timeline.Days = Days

-- Entrada de hoje (cria se não existir; mantém a lista em ordem e no limite).
local function Today()
    local key = DayKey(Clock())
    if not key then return nil end
    local list = Days()
    local last = list[#list]
    if last and last.d == key then return last end
    for i = #list, 1, -1 do if list[i].d == key then return list[i] end end
    local e = { d = key, qg = 0, lg = 0, sg = 0, og = 0, x = 0, n = 0, r = 0, u = 0, p = 0 }
    list[#list + 1] = e
    if last and last.d > key then table.sort(list, function(a, b) return a.d < b.d end) end -- relógio voltou
    while #list > MAX_DAYS do table.remove(list, 1) end
    return e
end

-- Ouro da conta: os seus personagens salvos + o ouro de agora deste personagem.
local function AccountGold()
    local db = DB()
    local me, myRealm
    if ns.CurrentCharacter then
        local ok, n, r = pcall(ns.CurrentCharacter)
        if ok then me, myRealm = n, r end
    end
    local total, any, mine = 0, false, nil
    if db and type(db.chars) == "table" then
        for realm, names in pairs(db.chars) do
            if type(names) == "table" then
                for name, info in pairs(names) do
                    if not (realm == myRealm and name == me) and type(info) == "table" then
                        local g = Num(info.gold, 0, MAXG)
                        if g then total = total + g; any = true end
                    elseif type(info) == "table" then
                        mine = Num(info.gold, 0, MAXG)
                    end
                end
            end
        end
    end
    -- 3.80.3: ouro ainda não lido (tela de carregamento) = o último salvo deste personagem, nunca "sem ouro"
    local money = Num(ns.Money and ns.Money(), 0, MAXG) or mine
    if money then total = total + money; any = true end
    return any and math.floor(math.min(total, MAXG)) or nil
end
Timeline.AccountGold = AccountGold

---------------------------------------------------------------------------
-- Anotação: a cada STEP segundos soma ao dia de hoje o que mudou nos números da sessão (Sources.Snapshot)
---------------------------------------------------------------------------

local base -- { epoch, snap, gt }

local function Snapshot()
    if not (ns.Sources and ns.Sources.Snapshot) then return nil end
    local ok, s = pcall(ns.Sources.Snapshot)
    if not ok or type(s) ~= "table" then return nil end
    local c = {}
    for _, k in ipairs({ "qx", "mx", "ox", "qn", "qg", "lg", "sg", "bg", "og" }) do
        c[k] = Num(s[k], -MAXG, MAXG)
        if not c[k] then return nil end
    end
    return c
end

local function Now()
    local ok, t = pcall(GetTime)
    return ok and Num(t, 0, 1e12) or nil
end

function Timeline.Sample()
    if not Timeline.Enabled() then base = nil; return end
    local day = Today()
    if not day then return end
    local snap, now = Snapshot(), Now()
    local epoch = ns.Sources and ns.Sources.epoch or 0
    if snap and now then
        local zero = { qx = 0, mx = 0, ox = 0, qn = 0, qg = 0, lg = 0, sg = 0, bg = 0, og = 0 }
        local prev = base and (base.epoch == epoch and base.snap or zero)
        if prev then
            local xp = (snap.qx + snap.mx + snap.ox) - (prev.qx + prev.mx + prev.ox)
            local qn = snap.qn - prev.qn
            if xp >= 0 and qn >= 0 then -- número que voltou para trás = sessão recomeçou: só recomeça a contar
                day.qg = Int(day.qg + snap.qg - prev.qg, -MAXG, MAXG) or day.qg
                day.lg = Int(day.lg + snap.lg - prev.lg, -MAXG, MAXG) or day.lg
                day.sg = Int(day.sg + (snap.sg - snap.bg) - (prev.sg - prev.bg), -MAXG, MAXG) or day.sg
                day.og = Int(day.og + snap.og - prev.og, -MAXG, MAXG) or day.og
                day.x = Int(day.x + xp, 0, MAXG) or day.x
                day.n = Int(day.n + qn, 0, 100000) or day.n
            end
            if base and base.gt and now >= base.gt then
                day.p = math.min(86400, day.p + math.floor(math.min(60, now - base.gt)))
            end
        end
        base = { epoch = epoch, snap = snap, gt = now }
    end
    local g = AccountGold()
    if g then day.g = g end
    if ns.Records then pcall(ns.Records.OnDay, day) end -- recordes do dia (3.64)
end

function Timeline.OnLevel(level)
    if not Timeline.Enabled() then return end
    pcall(Timeline.Sample)
    local day = Today()
    level = Int(level, 1, 100)
    if not day or not level then return end
    day.u = math.min(100, day.u + 1)
    day.v = math.max(day.v or 0, level)
end

function Timeline.OnRun()
    if not Timeline.Enabled() then return end
    local day = Today()
    if day then day.r = math.min(10000, day.r + 1) end
end

function Timeline.SetEnabled(value)
    local db = DB()
    if not db then return end
    db.timeline = value == true
    base = nil
    Print(db.timeline and T("tl_on") or T("tl_off"))
    if db.timeline then pcall(Timeline.Sample) end
    if Timeline.SyncTick then pcall(Timeline.SyncTick) end
    if ns.RefreshOptions then pcall(ns.RefreshOptions) end
    Timeline.Refresh()
end

function Timeline.Clear()
    local db = DB()
    if not db then return end
    db.timelineDays = {}
    Timeline.lastFix = nil
    base = nil
    Print(T("tl_cleared"))
    if Timeline.Enabled() then pcall(Timeline.Sample) end
    Timeline.Refresh()
end

---------------------------------------------------------------------------
-- Contas de um período (as últimas N datas, terminando hoje)
---------------------------------------------------------------------------

local function Net(e) return (e.qg or 0) + (e.lg or 0) + (e.sg or 0) + (e.og or 0) end
Timeline.Net = Net

-- Datas dos N dias (a mais antiga primeiro): { key, t }.
local function Window(n)
    local now = Clock()
    local out, prev = {}, nil
    for i = n - 1, 0, -1 do
        local t = now - i * 86400
        local key = DayKey(t)
        if key and key == prev then t = t + 7200; key = DayKey(t) end -- mudança de horário de verão
        out[#out + 1] = { key = key, t = t }
        prev = key
    end
    return out
end

function Timeline.Period(n)
    n = (n == 30 or n == 60 or n == 90) and n or 30
    local byKey = {}
    for _, e in ipairs(Days()) do if type(e) == "table" and e.d then byKey[e.d] = e end end
    local cols = Window(n)
    local P = { n = n, cols = cols, total = 0, played = 0, qg = 0, lg = 0, sg = 0, og = 0, x = 0, u = 0, r = 0, q = 0, p = 0 }
    for _, c in ipairs(cols) do
        local e = c.key and byKey[c.key]
        c.e = e
        if e then
            local net = Net(e)
            P.total = P.total + net
            P.played = P.played + 1
            for _, k in ipairs({ "qg", "lg", "sg", "og", "x", "u", "r", "p" }) do P[k] = P[k] + (e[k] or 0) end
            P.q = P.q + (e.n or 0)
            if not P.best or net > Net(P.best.e) then P.best = c end
            if not P.worst or net < Net(P.worst.e) then P.worst = c end
        end
    end
    if P.best and Net(P.best.e) <= 0 then P.best = nil end
    if P.worst and Net(P.worst.e) >= 0 then P.worst = nil end
    return P
end

---------------------------------------------------------------------------
-- 3.80.3: dia que não bate com o saldo. O resultado de um dia tem de ser o ouro da conta no fim dele menos o do dia
-- anotado antes. Versões até a 3.80.1 podiam contar a carteira inteira como gasto ou ganho em "Outros" (leitura de 0
-- na tela de carregamento). O Farol só mostra a diferença; quem corrige (ou ignora) é o jogador.
---------------------------------------------------------------------------

local FIX_MIN = 10000 -- diferenças menores que 1 de ouro não são mostradas

-- O dia mais recente que não bate: { d, net = anotado, real = pelo saldo, diff } ou nil. Só vale quando a correção
-- diminui o "Outros": personagem esquecido ou novo muda o saldo sem mexer no "Outros" e não é erro do dia.
function Timeline.Mismatch()
    if not Timeline.Enabled() then return nil end
    local days = Days()
    for i = #days, 2, -1 do
        local e, before = days[i], days[i - 1]
        if e.g and before.g and not e.k and before.d < e.d then
            local net, real = Net(e), e.g - before.g
            local diff = real - net
            local other = e.og or 0
            if math.abs(diff) >= FIX_MIN and math.abs(other + diff) < math.abs(other) then
                return { d = e.d, net = net, real = real, diff = diff }
            end
        end
    end
    return nil
end

local function DayOf(d)
    for _, e in ipairs(Days()) do if e.d == d then return e end end
end

local function FixChanged()
    Timeline.WeekTouch()
    Timeline.Refresh()
    if ns.Hub and ns.Hub.Refresh then pcall(ns.Hub.Refresh) end
end

-- d = o dia mostrado na tela: se outro dia tomou o lugar dele, não faz nada.
function Timeline.Fix(d)
    pcall(Timeline.Sample) -- o dia de hoje: saldo e origens lidos no mesmo instante
    local m = Timeline.Mismatch()
    if not m or m.d ~= d then Timeline.Refresh() return false end
    local e = DayOf(d)
    e.og = Int(e.og + m.diff, -MAXG, MAXG) or e.og
    local fix = { d = d, diff = m.diff }
    if ns.Records and ns.Records.DayChanged then
        local ok, old = pcall(ns.Records.DayChanged, d)
        if ok then fix.rec = old end
    end
    Timeline.lastFix = fix
    FixChanged()
    return true
end

function Timeline.IgnoreFix(d)
    local m = Timeline.Mismatch()
    if not m or m.d ~= d then Timeline.Refresh() return false end
    DayOf(d).k = true
    Timeline.lastFix = { d = d, skip = true }
    FixChanged()
    return true
end

function Timeline.UndoFix()
    local fix = Timeline.lastFix
    Timeline.lastFix = nil
    local e = fix and DayOf(fix.d)
    if not e then Timeline.Refresh() return false end
    if fix.skip then
        e.k = nil
    else
        e.og = Int(e.og - fix.diff, -MAXG, MAXG) or e.og
        if ns.Records and ns.Records.DayChanged then pcall(ns.Records.DayChanged, fix.d, fix.rec) end
    end
    FixChanged()
    return true
end

---------------------------------------------------------------------------
-- 3.61: resumo da semana (cartão "Sua semana" na Início, /farol semana). Só lê os dias que a linha do tempo já
-- guardou: os últimos 7 dias contra os 7 de antes. Nada novo é salvo além da opção db.weekCard (desligada).
---------------------------------------------------------------------------

function Timeline.WeekOn()
    local db = DB()
    return db ~= nil and db.weekCard == true
end

-- A conta fica guardada (a Início pede 1x/s): refeita com outro dia, outra lista de dias, outro valor do dia de
-- hoje (a anotação a cada 10 s) ou a cada 30 s. Tabela compartilhada: quem recebe só lê.
local WEEK_TTL = 30
local weekCache
local function DaySig(e)
    if type(e) ~= "table" then return "" end
    return table.concat({ e.d or 0, e.g or 0, Net(e), e.x or 0, e.n or 0, e.r or 0, e.u or 0, e.p or 0 }, ",")
end

local function WeekNow()
    local byKey = {}
    for _, e in ipairs(Days()) do if type(e) == "table" and e.d then byKey[e.d] = e end end
    local cols = Window(14)
    local W = { gold = 0, prev = 0, x = 0, u = 0, n = 0, r = 0, p = 0, played = 0, prevPlayed = 0 }
    for i, c in ipairs(cols) do
        local e = c.key and byKey[c.key]
        if e then
            if i <= 7 then
                W.prev = W.prev + Net(e); W.prevPlayed = W.prevPlayed + 1
            else
                local net = Net(e)
                W.gold = W.gold + net; W.played = W.played + 1
                W.x = W.x + (e.x or 0); W.u = W.u + (e.u or 0); W.n = W.n + (e.n or 0)
                W.r = W.r + (e.r or 0); W.p = W.p + (e.p or 0)
                if net > 0 and (not W.best or net > W.best.net) then W.best = { t = c.t, net = net } end
            end
        end
    end
    -- Reputação que mais subiu (só com o registro de reputações ligado; o nome vem do jogo, não é salvo).
    local Rep = ns.Reputation
    if Rep and Rep.Enabled and Rep.List then
        local ok, on = pcall(Rep.Enabled)
        local ok2, list = false, nil
        if ok and on then ok2, list = pcall(Rep.List, "week") end
        local top = ok2 and type(list) == "table" and list[1]
        if type(top) == "table" and type(top.e) == "table" and type(top.s) == "table"
            and type(top.s.week) == "number" and top.s.week > 0 and type(top.e.name) == "string" then
            W.rep = { name = top.e.name, gain = top.s.week }
        end
    end
    return W
end

function Timeline.Week()
    local now = Clock()
    local days = Days()
    local key = DayKey(now)
    local sig = DaySig(days[#days])
    local c = weekCache
    if c and c.days == days and c.n == #days and c.key == key and c.sig == sig and now >= c.at and now - c.at < WEEK_TTL then
        return c.W
    end
    local W = WeekNow()
    weekCache = { W = W, days = days, n = #days, key = key, sig = sig, at = now }
    return W
end
function Timeline.WeekTouch() weekCache = nil end

local function WeekDayName(t)
    local ok, w = pcall(date, "%w", t)
    w = ok and tonumber(w)
    return w and T("tl_wd_" .. w) or ""
end

-- Linhas do resumo: { {rótulo, valor, name = true?} } (o cartão da Início e o chat usam as mesmas).
function Timeline.WeekRows()
    if not Timeline.Enabled() then return { { ns.C.dim .. T("wk_need") .. "|r", "" } }, false end
    local W = Timeline.Week()
    if W.played == 0 then return { { ns.C.dim .. T("wk_empty") .. "|r", "" } }, false end
    local Delta = ns.FormatMoneyDelta or function(c) return tostring(c) end
    local Short = ns.FormatMoneyShort or function(c) return tostring(c) end
    local Big = ns.FormatBig or function(n) return tostring(n) end
    local Dur = ns.FormatDuration or function(n) return tostring(math.floor(n / 60)) .. "m" end
    local vs
    if W.prevPlayed == 0 then vs = ns.C.dim .. T("wk_nodata") .. "|r"
    elseif W.gold > W.prev then vs = ns.C.good .. string.format(T("wk_more"), Short(W.gold - W.prev)) .. "|r"
    elseif W.gold < W.prev then vs = ns.C.warn .. string.format(T("wk_less"), Short(W.prev - W.gold)) .. "|r"
    else vs = T("wk_same") end
    local xp = Big(W.x)
    if W.u > 0 then xp = xp .. " · " .. string.format(ns.TN("wk_levels", W.u), W.u) end
    -- wrap (3.63): no cartão estreito, valor comprido vai para a linha de baixo em vez de ser cortado
    local rows = {
        { T("wk_gold"), Delta(W.gold), wrap = true },
        { T("wk_vs"), vs, wrap = true },
        { T("wk_xp"), xp, wrap = true },
        { T("wk_qr"), W.n .. " · " .. W.r, wrap = true },
        { T("wk_time"), string.format(ns.TN("wk_in_days", W.played), Dur(W.p), W.played), wrap = true },
    }
    -- 3.68: gastos da semana (estimativa) logo depois do ouro; no cartão a última linha pode sair (o chat mostra tudo)
    local spend = ns.Spend and ns.Spend.WeekRow and select(2, pcall(ns.Spend.WeekRow))
    if type(spend) == "table" then table.insert(rows, 2, spend) end
    if W.rep then
        rows[#rows + 1] = { W.rep.name, string.format(T("wk_rep"), Big(W.rep.gain)), name = true, rep = true }
    elseif W.best then
        rows[#rows + 1] = { T("wk_best"), WeekDayName(W.best.t) .. " " .. Delta(W.best.net), wrap = true }
    end
    return rows, true
end

function Timeline.SetWeek(value)
    local db = DB()
    if not db then return end
    db.weekCard = value == true
    if db.weekCard and not Timeline.Enabled() then Timeline.SetEnabled(true) end -- o cartão precisa dos dias
    Print(db.weekCard and T("wk_on") or T("wk_off"))
    if ns.RefreshOptions then pcall(ns.RefreshOptions) end
    if ns.Hub and ns.Hub.Refresh then pcall(ns.Hub.Refresh) end
end

function Timeline.WeekCommand(rest)
    local arg = string.lower(string.match(rest or "", "^%s*(%S*)") or "")
    if arg == "ligar" or arg == "on" then return Timeline.SetWeek(true) end
    if arg == "desligar" or arg == "off" then return Timeline.SetWeek(false) end
    if arg ~= "" then return Print(T("wk_usage")) end
    local rows, any = Timeline.WeekRows()
    if any then Print(T("wk_chat_head")) end
    for _, r in ipairs(rows) do
        if r.rep then Print("  " .. T("wk_chat_rep") .. ": " .. r[1] .. " " .. r[2])
        elseif r[2] ~= "" then Print("  " .. r[1] .. ": " .. r[2])
        else Print(r[1]) end
    end
end

local function DateText(t)
    local ok, d, m = pcall(function() return tonumber(date("%d", t)), tonumber(date("%m", t)) end)
    if not ok or not d or not m then return "--" end
    if T("tl_date_style") == "mon" then return T("tl_mon_" .. m) .. " " .. d end -- inglês: "Nov 8"
    return string.format(T("tl_date"), d, m)                                     -- português: "08/11"
end
local function WeekDay(t)
    local ok, w = pcall(date, "%w", t)
    w = ok and tonumber(w)
    return w and T("tl_wd_" .. w) or ""
end
local function Month(t)
    local ok, m = pcall(date, "%m", t)
    m = ok and tonumber(m)
    return m and T("tl_mon_" .. m) or ""
end
Timeline.DateText = DateText

local function Money(c) return ns.FormatMoney and ns.FormatMoney(math.max(0, c or 0)) or tostring(c or 0) end
local function Delta(c) return ns.FormatMoneyDelta and ns.FormatMoneyDelta(c or 0) or tostring(c or 0) end
local function Big(n) return ns.FormatBig and ns.FormatBig(n or 0) or tostring(n or 0) end

---------------------------------------------------------------------------
-- Janela (estilo simples) — dentro da Central ganha o visual em cartões (frame.farolDetail)
---------------------------------------------------------------------------

local window, RefreshWindow
local range = 30
local CX, CW = 24, 712                     -- gráfico: x e largura (3.56: mais largo na Central do visual novo)
local POS_H, NEG_H = 96, 30                -- altura acima e abaixo da linha do zero (POS_H cresce com a altura)

local function Kit() return ns.Hub and ns.Hub.Kit end
local function Fill(tex, r, g, b, a)
    local K = Kit()
    if K and K.Fill then K.Fill(tex, r, g, b, a) elseif tex.SetColorTexture then tex:SetColorTexture(r, g, b, a) end
end
local function PaletteRGB(code)
    local K = Kit()
    if K and K.ColorOf then return K.ColorOf(code) end
    return 1, 0.82, 0.2
end
local function Colors()
    local db = DB() or {}
    local gr, gg, gb = PaletteRGB(ns.C and ns.C.good)
    local br, bgc, bb = PaletteRGB(ns.C and ns.C.bad)
    return {
        q = { 1, 0.82, 0 },
        l = db.colorblind and { 0.8, 0.6, 1 } or { 0.42, 0.7, 1 },
        s = { gr, gg, gb },
        o = { 0.6, 0.6, 0.6 },
        neg = { br, bgc, bb },
    }
end

local function ShowDayTip(self)
    local c = self.col
    if not c or not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(WeekDay(c.t) .. ", " .. DateText(c.t), 1, 1, 1)
    local e = c.e
    if not e then
        GameTooltip:AddLine(T("tl_tip_none"), 0.75, 0.75, 0.75)
    else
        if ns.Sources and ns.Sources.Enabled and ns.Sources.Enabled() then
            for _, row in ipairs({ { "tl_quests", e.qg }, { "tl_loot", e.lg }, { "tl_leg_s", e.sg }, { "tl_other", e.og } }) do
                if row[2] ~= 0 then GameTooltip:AddDoubleLine(T(row[1]), Delta(row[2]), 0.8, 0.8, 0.8, 1, 1, 1) end
            end
        end
        GameTooltip:AddDoubleLine(T("tl_net"), Delta(Net(e)), 1, 0.82, 0, 1, 1, 1)
        if e.g then GameTooltip:AddDoubleLine(T("tl_tip_end"), Money(e.g), 0.8, 0.8, 0.8, 1, 1, 1) end
        local parts = {}
        if e.v then parts[#parts + 1] = string.format(T("tl_tip_level"), e.v) end
        if (e.r or 0) > 0 then parts[#parts + 1] = string.format(ns.TN("tl_tip_runs", e.r), e.r) end
        if (e.n or 0) > 0 then parts[#parts + 1] = string.format(ns.TN("tl_tip_qn", e.n), e.n) end
        if (e.p or 0) > 0 and ns.FormatDuration then parts[#parts + 1] = ns.FormatDuration(e.p) end
        if #parts > 0 then GameTooltip:AddLine(table.concat(parts, " · "), 0.75, 0.75, 0.75, true) end
    end
    GameTooltip:Show()
    if self.hl then self.hl:Show() end
end
local function HideDayTip(self)
    if GameTooltip then GameTooltip:Hide() end
    if self.hl then self.hl:Hide() end
end

local function CreateWindow()
    local frame = CreateFrame("Frame", "FarolTimeline", UIParent, ns.backdropTemplate)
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
    -- 30 / 60 / 90 dias
    frame.ranges = {}
    for i, n in ipairs(RANGES) do
        local b = CreateFrame("Button", "FarolTimelineRange" .. n, frame, "UIPanelButtonTemplate")
        b:SetSize(80, 22)
        b.days = n
        b:SetScript("OnClick", function(self) range = self.days; pcall(RefreshWindow) end)
        frame.ranges[i] = b
    end
    -- Gráfico: uma coluna por dia (barras de texturas + área de mouse para o detalhe do dia)
    frame.cols = {}
    for i = 1, MAX_DAYS do
        local col = CreateFrame("Button", nil, frame)
        col.hl = col:CreateTexture(nil, "BACKGROUND"); col.hl:SetAllPoints(); Fill(col.hl, 1, 1, 1, 0.08); col.hl:Hide()
        col.parts = {}
        for _, k in ipairs({ "q", "l", "s", "o", "neg" }) do
            col.parts[k] = frame:CreateTexture(nil, "ARTWORK")
        end
        col:SetScript("OnEnter", ShowDayTip)
        col:SetScript("OnLeave", HideDayTip)
        frame.cols[i] = col
    end
    frame.zero = frame:CreateTexture(nil, "ARTWORK")
    frame.badges, frame.labels = {}, {}
    frame.legend = {}
    for i = 1, 6 do
        local sw = frame:CreateTexture(nil, "ARTWORK"); sw:SetSize(9, 9)
        local fs = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        if fs.SetWordWrap then fs:SetWordWrap(false) end
        frame.legend[i] = { sw = sw, fs = fs }
    end
    -- 3.80.3: o dia que não bate com o saldo
    local function FixTip(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(T("tl_fix_tip"), 1, 1, 1, true)
        GameTooltip:Show()
    end
    for i, k in ipairs({ "Fix", "Skip", "Undo" }) do
        local b = CreateFrame("Button", "FarolTimeline" .. k, frame, "UIPanelButtonTemplate")
        b:SetSize(i == 1 and 124 or 84, 22)
        b:SetScript("OnEnter", FixTip)
        b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        b:Hide()
        frame["fix" .. k] = b
    end
    frame.fixFix:SetScript("OnClick", function(self)
        local d = self.day
        if d then ns.ConfirmClick(self, 1, "tl_fix_ask", function() Timeline.Fix(d) end) end
    end)
    frame.fixSkip:SetScript("OnClick", function(self) if self.day then Timeline.IgnoreFix(self.day) end end)
    frame.fixUndo:SetScript("OnClick", function() Timeline.UndoFix() end)
    -- Desligado
    frame.offText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.offText:SetJustifyH("LEFT"); frame.offText:SetJustifyV("TOP")
    frame.toggle = CreateFrame("Button", "FarolTimelineToggle", frame, "UIPanelButtonTemplate")
    frame.toggle:SetSize(150, 22)
    frame.toggle:SetScript("OnClick", function() Timeline.SetEnabled(not Timeline.Enabled()) end)
    frame.clear = CreateFrame("Button", "FarolTimelineClear", frame, "UIPanelButtonTemplate")
    frame.clear:SetSize(150, 22)
    frame.clear:SetScript("OnClick", function(self)
        if ns.ConfirmClick then ns.ConfirmClick(self, #Days(), "tl_clear_ask", Timeline.Clear) else Timeline.Clear() end
    end)
    frame.farolDetail = function(on) frame.farolInHub = on and true or false; pcall(RefreshWindow) end
    frame.farolDetailSize = { 770, 530 }
    frame:SetScript("OnShow", function() pcall(RefreshWindow) end)
    frame:Hide()
    tinsert(UISpecialFrames, "FarolTimeline")
    ns.MakeToplevel(frame)
    return frame
end

local function Pool(frame, list, i, template)
    local fs = list[i]
    if not fs then
        fs = frame:CreateFontString(nil, "OVERLAY", template)
        if fs.SetWordWrap then fs:SetWordWrap(false) end
        list[i] = fs
    end
    return fs
end

local function HideChart(frame)
    for _, col in ipairs(frame.cols) do
        col:Hide()
        for _, t in pairs(col.parts) do t:Hide() end
    end
    frame.zero:Hide()
    for _, fs in ipairs(frame.badges) do fs:Hide() end
    for _, fs in ipairs(frame.labels) do fs:Hide() end
    for _, l in ipairs(frame.legend) do l.sw:Hide(); l.fs:Hide() end
    for _, b in ipairs(frame.ranges) do b:Hide() end
    for _, b in pairs(frame.farolBars or {}) do b.back:Hide(); b.fill:Hide() end
    local K = Kit()
    if K then K.ShowPanels(frame, false) end
end

local function DrawChart(frame, P, top, split)
    local C = Colors()
    local n = #P.cols
    local cw = CW / n
    local bw = math.max(2, math.min(18, cw - 2))
    local maxPos, maxNeg = 1, 1
    for _, c in ipairs(P.cols) do
        local e = c.e
        if e then
            local pos, neg = 0, 0
            if split then
                for _, k in ipairs({ "qg", "lg", "sg", "og" }) do
                    if e[k] > 0 then pos = pos + e[k] else neg = neg - e[k] end
                end
            else
                local net = Net(e)
                if net > 0 then pos = net else neg = -net end
            end
            maxPos, maxNeg = math.max(maxPos, pos), math.max(maxNeg, neg)
        end
    end
    -- 3.80.2: ganhos e gastos na MESMA escala (antes, -38g podia sair menor que +6g): a linha do zero desce ou sobe
    -- conforme o maior de cada lado, dentro da mesma altura do gráfico; cada lado usado tem pelo menos 6 px.
    local area = POS_H + NEG_H
    local posH = area
    if maxNeg > 1 then posH = math.floor(math.max(6, math.min(area - 6, area * maxPos / (maxPos + maxNeg)))) end
    local unit = math.max(maxPos / posH, maxNeg / math.max(1, area - posH)) -- cobre por pixel
    if maxNeg <= 1 then unit = maxPos / posH end
    local zeroY = top - 22 - posH
    local footY = top - 22 - area
    frame.zero:ClearAllPoints(); frame.zero:SetPoint("TOPLEFT", CX, zeroY); frame.zero:SetSize(CW, 1)
    Fill(frame.zero, 0.66, 0.6, 0.47, 1); frame.zero:Show()
    local lastBadge, nb = -1000, 0
    for i, c in ipairs(P.cols) do
        local col = frame.cols[i]
        local x = CX + (i - 1) * cw
        col:ClearAllPoints(); col:SetPoint("TOPLEFT", x, top - 20); col:SetSize(math.max(2, cw), POS_H + NEG_H + 4)
        col.col = c
        col:Show()
        local e = c.e
        if e then
            local y = zeroY
            local function Up(key, v, rgb)
                local h = v / unit
                local t = col.parts[key]
                if h >= 0.5 then
                    y = y + h
                    t:ClearAllPoints(); t:SetPoint("TOPLEFT", x + (cw - bw) / 2, y); t:SetSize(bw, h)
                    Fill(t, rgb[1], rgb[2], rgb[3], 1); t:Show()
                end
            end
            local neg = 0
            if split then
                for _, p in ipairs({ { "q", "qg" }, { "l", "lg" }, { "s", "sg" }, { "o", "og" } }) do
                    local v = e[p[2]]
                    if v > 0 then Up(p[1], v, C[p[1]]) else neg = neg - v end
                end
            else
                local net = Net(e)
                if net > 0 then Up("s", net, C.s) else neg = -net end
            end
            if neg > 0 then
                local h = math.max(1, neg / unit)
                local t = col.parts.neg
                t:ClearAllPoints(); t:SetPoint("TOPLEFT", x + (cw - bw) / 2, zeroY - 1); t:SetSize(bw, h)
                Fill(t, C.neg[1], C.neg[2], C.neg[3], 1); t:Show()
            end
            -- nível novo: o número em cima (pula se encostar no anterior)
            if e.v and x - lastBadge >= 26 then
                nb = nb + 1
                local fs = Pool(frame, frame.badges, nb, "GameFontNormalSmall")
                fs:ClearAllPoints(); fs:SetPoint("TOP", frame, "TOPLEFT", x + cw / 2, top - 4)
                fs:SetText(tostring(e.v)); fs:Show()
                lastBadge = x
            end
        end
    end
    -- Datas embaixo: 30 dias = a cada semana; 60/90 = o 1º dia de cada mês; e "hoje" no fim.
    local nl, lastX = 0, -1000
    local endX = CX + CW - 40
    for i, c in ipairs(P.cols) do
        local x = CX + (i - 1) * cw
        local ok, day = pcall(date, "%d", c.t)
        day = ok and tonumber(day)
        local text
        if n <= 30 then
            if (i - 1) % 7 == 0 then text = DateText(c.t) end
        elseif day == 1 then
            text = Month(c.t)
        end
        if text and x - lastX >= 56 and x <= endX - 30 then
            nl = nl + 1
            local fs = ns.Dim(Pool(frame, frame.labels, nl, "GameFontHighlightSmall"))
            fs:ClearAllPoints(); fs:SetPoint("TOPLEFT", x, footY - 6); fs:SetText(text); fs:Show()
            lastX = x
        end
    end
    nl = nl + 1
    local today = ns.Dim(Pool(frame, frame.labels, nl, "GameFontHighlightSmall"))
    today:ClearAllPoints(); today:SetPoint("TOPRIGHT", frame, "TOPLEFT", CX + CW, footY - 6)
    today:SetText(T("tl_today")); today:Show()
    -- Legenda
    local items = split and { { C.q, "tl_leg_q" }, { C.l, "tl_leg_l" }, { C.s, "tl_leg_s" }, { C.o, "tl_leg_o" }, { C.neg, "tl_leg_neg" } }
        or { { C.s, "tl_leg_pos" }, { C.neg, "tl_leg_neg" } }
    local lx, ly = CX, footY - 26
    for i, it in ipairs(items) do
        local l = frame.legend[i]
        l.sw:ClearAllPoints(); l.sw:SetPoint("TOPLEFT", lx, ly - 2); Fill(l.sw, it[1][1], it[1][2], it[1][3], 1); l.sw:Show()
        l.fs:ClearAllPoints(); l.fs:SetPoint("TOPLEFT", lx + 13, ly); l.fs:SetWidth(96); l.fs:SetJustifyH("LEFT")
        l.fs:SetText(T(it[2])); l.fs:Show()
        lx = lx + 116
    end
    local lv = frame.legend[6]
    lv.fs:ClearAllPoints(); lv.fs:SetPoint("TOPLEFT", CX + 5 * 116, ly); lv.fs:SetWidth(CW - 5 * 116); lv.fs:SetJustifyH("LEFT")
    lv.fs:SetText(T("tl_leg_lv")); lv.fs:Show()
end

-- Rótulo à esquerda (largura w - vw - 4) e valor à direita (largura vw), sem se encostarem.
local function Row(frame, key, x, y, w, vw, label, value)
    local K = Kit()
    K.Text(frame, key .. ".l", "GameFontHighlight", x, y, w - vw - 4):SetText(label)
    K.Text(frame, key .. ".v", "GameFontHighlight", x + w - vw, y, vw, "RIGHT"):SetText(value)
end

-- Hora de um dia AAAAMMDD (meio-dia), para escrever a data dele.
local function DayTime(d)
    local ok, t = pcall(time, { year = math.floor(d / 10000), month = math.floor(d / 100) % 100, day = d % 100, hour = 12 })
    return ok and t or 0
end

local FIX_H = 46 -- faixa de cima (40) + espaço

-- Faixa "o ouro anotado não bate com o saldo" (ou o Desfazer). Devolve a altura usada (0 = nada a mostrar).
local function DrawFix(frame, K, top, w)
    local m, last = Timeline.Mismatch(), Timeline.lastFix
    if last and not DayOf(last.d) then last = nil; Timeline.lastFix = nil end
    local fix, skip, undo = frame.fixFix, frame.fixSkip, frame.fixUndo
    local p = frame.farolPanels and frame.farolPanels.fix
    if not m and not last then
        if p then for _, part in ipairs(p.parts) do part:Hide() end end
        K.Text(frame, "fix.t", "GameFontHighlight", 22, top, 100):Hide()
        K.Text(frame, "fix.v", "GameFontHighlightSmall", 22, top, 100):Hide()
        fix:Hide(); skip:Hide(); undo:Hide()
        fix.farolAsk, fix.day = nil, nil
        return 0
    end
    p = K.Panel(frame, "fix", 10, top, w, 40)
    for _, part in ipairs(p.parts) do part:Show() end
    p.title:SetText(""); p.sub:SetText("")
    local x = 10 + w - 12 -- botões da direita para a esquerda
    for _, b in ipairs({ undo, skip, fix }) do
        local on
        if b == undo then on = last ~= nil else on = m ~= nil end
        if on then
            x = x - b:GetWidth()
            b:ClearAllPoints(); b:SetPoint("TOPLEFT", x, top - 9); b:Show()
            x = x - 6
        else
            b:Hide()
        end
    end
    skip:SetText(T("tl_fix_skip")); undo:SetText(T("tl_fix_undo"))
    local day = m and m.d or nil
    local asked = fix.farolAsk and fix.day == day and Now() and Now() - fix.farolAsk <= 5
    if not asked then fix.farolAsk = nil; fix:SetText(T("tl_fix_do")) end
    fix.day, skip.day = day, day
    if K.Skin and frame.farolInHub then K.Skin(fix, "primary") end
    local head, vals
    if m then
        head = "|TInterface\\DialogFrame\\UI-Dialog-Icon-AlertNew:14:14|t " .. ns.C.warn
            .. string.format(T("tl_fix_title"), DateText(DayTime(m.d))) .. "|r"
        vals = string.format(T("tl_fix_vals"), Delta(m.net), Delta(m.real))
    else
        head = string.format(T(last.skip and "tl_fix_skipped" or "tl_fix_done"), DateText(DayTime(last.d)))
        vals = string.format(T("tl_fix_now"), Delta(Net(DayOf(last.d))))
    end
    K.Text(frame, "fix.t", "GameFontHighlight", 22, top - 6, x - 26):SetText(head)
    K.Text(frame, "fix.v", "GameFontHighlightSmall", 22, top - 23, x - 26):SetText(vals)
    return FIX_H
end

RefreshWindow = function()
    if not window or not window:IsShown() then return end
    local frame = window
    local K = Kit()
    frame.title:SetText(T("tl_title"))
    if frame.farolInHub then frame.title:Hide() else frame.title:Show() end
    frame.toggle:SetText(Timeline.Enabled() and T("tl_turn_off") or T("tl_turn_on"))
    if not frame.clear.farolAsk then frame.clear:SetText(T("tl_clear")) end
    HideChart(frame)
    local top = frame.farolInHub and -10 or -44
    if not Timeline.Enabled() or not K then
        frame.clear:Hide()
        frame.fixFix:Hide(); frame.fixSkip:Hide(); frame.fixUndo:Hide()
        if not frame.farolInHub then frame:SetHeight(566) end
        frame.offText:ClearAllPoints(); frame.offText:SetPoint("TOPLEFT", 30, top - 40); frame.offText:SetWidth(700)
        frame.offText:SetText(T("tl_off_text")); frame.offText:Show()
        if K then
            local p = K.Panel(frame, "off", 10, top, 750, 150)
            for _, part in ipairs(p.parts) do part:Show() end
            p.title:SetText(T("tl_off_title")); p.sub:SetText("")
        end
        frame.toggle:ClearAllPoints(); frame.toggle:SetPoint("TOPLEFT", 30, top - 110); frame.toggle:Show()
        if K and K.Skin then K.Skin(frame.toggle, frame.farolInHub and "primary" or nil) end
        return
    end
    frame.offText:Hide()
    -- 3.56: o espaço que a Central deu (padrão 770 x 530): o gráfico ganha a largura e a altura que sobram
    local W, H = 770, 530
    if frame.farolInHub then W, H = K.Area(frame, 770, 530) end
    K.ShowPanels(frame, true)
    -- 3.80.3: a faixa do dia que não bate empurra o resto: a janela solta cresce; na Central o gráfico encolhe
    local fixH = DrawFix(frame, K, top, W - 20)
    top = top - fixH
    if not frame.farolInHub then frame:SetHeight(566 + fixH) end
    local ext, eh = W - 770, math.min(300, H - 530)
    if frame.farolInHub and fixH > 0 then eh = eh - (fixH - 24) end
    local e1, e2 = math.floor(ext / 2), ext - math.floor(ext / 2)
    local step = 182 + math.floor(ext / 4)
    CW, POS_H = 712 + ext, 96 + eh
    local P = Timeline.Period(range)
    local split = ns.Sources and ns.Sources.Enabled and ns.Sources.Enabled() or false
    local off = frame.farolPanels and frame.farolPanels.off
    if off then for _, part in ipairs(off.parts) do part:Hide() end end
    -- Painel de cima: período, números e o gráfico
    local main = K.Panel(frame, "main", 10, top, 750 + ext, 318 + eh)
    main.title:SetText(T("tl_title")); main.sub:SetText(T("tl_sub"))
    for i, b in ipairs(frame.ranges) do
        b:SetText(string.format(T("tl_days"), b.days))
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", CX + (i - 1) * 84, top - 34); b:Show()
        if b.days == range then b:LockHighlight() else b:UnlockHighlight() end
    end
    local sy = top - 64
    local gold = AccountGold()
    K.Stat(frame, "s1", CX, sy, 170, T("tl_gold"), gold and Money(gold) or "--")
    K.Stat(frame, "s2", CX + 1 * step, sy, 170, string.format(T("tl_period"), P.n), P.played > 0 and Delta(P.total) or "--")
    K.Stat(frame, "s3", CX + 2 * step, sy, 170, T("tl_best"), P.best and Delta(Net(P.best.e)) or "--")
    K.Stat(frame, "s4", CX + 3 * step, sy, 166, T("tl_worst"), P.worst and Delta(Net(P.worst.e)) or "--")
    local avg = P.played > 0 and math.floor(P.total / P.played) or nil
    ns.Dim(K.Text(frame, "s1.s", "GameFontHighlightSmall", CX, sy - 34, 170)):SetText(T("tl_gold_sub"))
    ns.Dim(K.Text(frame, "s2.s", "GameFontHighlightSmall", CX + 1 * step, sy - 34, 170)):SetText(avg and string.format(T("tl_avg"), Delta(avg)) or "")
    ns.Dim(K.Text(frame, "s3.s", "GameFontHighlightSmall", CX + 2 * step, sy - 34, 170)):SetText(P.best and DateText(P.best.t) or "")
    ns.Dim(K.Text(frame, "s4.s", "GameFontHighlightSmall", CX + 3 * step, sy - 34, 166)):SetText(P.worst and DateText(P.worst.t) or "")
    DrawChart(frame, P, top - 108, split)
    -- De onde veio
    local by = top - 326 - eh
    local src = K.Panel(frame, "src", 10, by, 440 + e1, 160)
    src.title:SetText(string.format(T("tl_src_title"), P.n)); src.sub:SetText(split and T("tl_src_sub") or "")
    local C = Colors()
    local gross = math.max(1, math.max(0, P.qg) + math.max(0, P.lg) + math.max(0, P.sg) + math.max(0, P.og))
    local hint = K.Text(frame, "src.hint", "GameFontHighlightSmall", CX, by - 110, 416 + e1)
    if hint.SetWordWrap then hint:SetWordWrap(true) end
    ns.Dim(hint)
    if split then
        hint:SetText("")
        local rows = { { "tl_quests", P.qg, C.q }, { "tl_loot", P.lg, C.l }, { "tl_merchant", P.sg, C.s }, { "tl_other", P.og } }
        for i, r in ipairs(rows) do
            local y = by - 34 - (i - 1) * 28
            local pct = math.floor(math.max(0, r[2]) / gross * 100 + 0.5)
            Row(frame, "src" .. i, CX, y, 416 + e1, 150, T(r[1]), Delta(r[2]) .. " · " .. pct .. "%")
            local bar = K.Bar(frame, "src" .. i)
            K.SetBar(bar, CX, y - 16, 416 + e1, math.max(0, r[2]) / gross, r[3] ~= nil, r[3] and r[3][1], r[3] and r[3][2], r[3] and r[3][3])
        end
    else
        Row(frame, "src1", CX, by - 34, 416 + e1, 150, T("tl_balance"), P.played > 0 and Delta(P.total) or "--")
        for i = 2, 4 do Row(frame, "src" .. i, CX, by - 34 - (i - 1) * 28, 416 + e1, 150, "", "") end
        hint:ClearAllPoints(); hint:SetPoint("TOPLEFT", CX, by - 62); hint:SetText(T("tl_src_off"))
    end
    -- Níveis e XP
    local lv = K.Panel(frame, "lv", 458 + e1, by, 302 + e2, 160)
    lv.title:SetText(T("tl_lv_title")); lv.sub:SetText("")
    local rows = {
        { "tl_levels", tostring(P.u) }, { "tl_xp", Big(P.x) },
        { "tl_played", string.format(T("tl_of"), P.played, P.n) }, { "tl_runs", tostring(P.r) },
        { "tl_qn", tostring(P.q) }, { "tl_time", P.p > 0 and ns.FormatDuration and ns.FormatDuration(P.p) or "--" },
    }
    for i, r in ipairs(rows) do Row(frame, "lv" .. i, 472 + e1, by - 34 - (i - 1) * 20, 274 + e2, 96, T(r[1]), r[2]) end
    -- Rodapé: apagar e desligar
    frame.clear:ClearAllPoints(); frame.clear:SetPoint("TOPLEFT", CX, by - 166); frame.clear:Show()
    -- 3.47: na Central, "Registro" e apagar ficam no cabeçalho da seção (Hub.UpdateHead usa este frame.clear)
    if frame.farolInHub then
        frame.clear:Hide(); frame.toggle:Hide()
    else
        frame.toggle:ClearAllPoints(); frame.toggle:SetPoint("LEFT", frame.clear, "RIGHT", 6, 0); frame.toggle:Show()
    end
end

function Timeline.Refresh()
    if RefreshWindow then pcall(RefreshWindow) end
end

function Timeline.SetRange(n)
    if n == 30 or n == 60 or n == 90 then range = n end
    Timeline.Refresh()
end

function Timeline.ToggleWindow()
    window = window or CreateWindow()
    if window:IsShown() then window:Hide() else window:Show() end
end

function Timeline.HandleCommand(rest)
    local arg = string.lower(string.match(rest or "", "^%s*(%S*)") or "")
    if arg == "" then
        Timeline.ToggleWindow()
    elseif arg == "ligar" or arg == "on" then
        Timeline.SetEnabled(true)
    elseif arg == "desligar" or arg == "off" then
        Timeline.SetEnabled(false)
    elseif arg == "limpar" or arg == "apagar" or arg == "clear" then
        Timeline.Clear()
    elseif arg == "30" or arg == "60" or arg == "90" then
        Timeline.SetRange(tonumber(arg))
        window = window or CreateWindow()
        if not window:IsShown() then window:Show() end
    else
        Print(T("tl_usage"))
    end
end

---------------------------------------------------------------------------
-- Eventos
---------------------------------------------------------------------------

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_LEVEL_UP", "PLAYER_LOGOUT" }) do
    pcall(events.RegisterEvent, events, event)
end
local since = 0
-- 3.52 (Farol mais leve): a anotação a cada 10 s só roda com a linha do tempo ligada.
local function Tick(_, elapsed)
    since = since + (tonumber(elapsed) or 0)
    if since < STEP then return end
    since = 0
    if not ns.GetDB() or not Timeline.Enabled() then ns.Sleep(events) return end
    pcall(Timeline.Sample)
    if window and window:IsShown() then pcall(RefreshWindow) end
end
function Timeline.SyncTick()
    if Timeline.Enabled() then ns.Wake(events, Tick, "Timeline") else ns.Sleep(events) end
end
events:SetScript("OnEvent", function(_, event, arg1)
    if not ns.GetDB() then return end
    if event == "PLAYER_LEVEL_UP" then
        pcall(Timeline.OnLevel, arg1)
    else
        pcall(Timeline.Sample)
        if event == "PLAYER_ENTERING_WORLD" then pcall(Timeline.SyncTick) end
    end
end)
