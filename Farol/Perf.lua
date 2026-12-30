-- Farol - Desempenho (3.88): como o jogo está rodando — FPS (agora, média, mínimo e os últimos 5 minutos), travadas,
-- conexão e quais addons pesam mais, com uma frase simples de diagnóstico (uma ESTIMATIVA, dito na tela e no chat).
-- O jogo não informa a nenhum addon a temperatura nem o uso do processador, da placa de vídeo ou da memória do
-- computador: a tela diz isso. Com a opção db.perfLog ligada (desligada, regra 8). Só lê e mostra; não muda nenhuma
-- configuração do jogo; nada é salvo além da opção e nada é enviado: as medições valem só até sair ou /reload.
--
-- Farol - Performance (3.88): how the game is running. Off by default; read only; nothing measured is saved.
--
-- Custo: ligado, a cada quadro só soma números (nenhuma tabela nova). A memória dos addons é cara de ler
-- (UpdateAddOnMemoryUsage), por isso só é lida ao abrir a tela ou no botão Atualizar, nunca em combate.
local _, ns = ...

local Perf = {}
ns.Perf = Perf

local STRINGS = {
    pt = {
        hub_perf       = "Desempenho",
        hub_help_perf  = "Como o jogo está rodando: FPS, travadas, conexão e os addons que mais pesam. Vale para esta sessão. Travada = a tela parou por 0,25 segundo ou mais, fora das telas de carregamento.",
        hub_st_perf    = "%s FPS · %s ms · %s",
        pf_title       = "Desempenho",
        pf_on          = "Desempenho ligado: o Farol mede o FPS, as travadas e a conexão desta sessão.",
        pf_off         = "Desempenho desligado.",
        pf_off_hint    = "Desempenho está desligado: /farol desempenho ligar",
        pf_off_title   = "Desempenho desligado",
        pf_off_text    = "Ligue para ver como o jogo está rodando: FPS, travadas, conexão e quais addons pesam mais. O Farol só lê e mostra: não muda as configurações do jogo, e as medições somem quando você sai.",
        pf_turn_on     = "Ligar",
        pf_diag        = "Como está rodando",
        pf_diag_sub    = "estimativa · medindo há %s",
        pf_fps         = "Fluidez",
        pf_fps_sub     = "últimos 5 min · topo %d FPS",
        pf_now         = "FPS agora",
        pf_avg         = "Média",
        pf_min         = "Mínimo",
        pf_conn        = "Conexão",
        pf_conn_sub    = "em milissegundos",
        pf_c_now       = "agora",
        pf_c_avg       = "média",
        pf_c_peak      = "pico",
        pf_home        = "Casa",
        pf_world       = "Mundo",
        pf_conn_note   = "Casa = conexão com o reino (chat, leilão). Mundo = onde você está jogando. Quanto menor, melhor.",
        pf_hitch       = "Travadas",
        pf_hitch_sub   = "%d nesta sessão",
        pf_hitch_sub_1 = "%d nesta sessão",
        pf_hitch_none  = "Nenhuma até agora.",
        pf_hitch_what  = "Travada = a tela parou por 0,25 segundo ou mais. Telas de carregamento não contam.",
        pf_count       = "%d travadas",
        pf_count_1     = "%d travada",
        pf_k_fight     = "em luta",
        pf_k_inst      = "em masmorra ou raide",
        pf_k_city      = "em cidade ou estalagem",
        pf_k_world     = "no mundo aberto",
        pf_addons      = "Addons",
        pf_a_name      = "addon",
        pf_a_cpu       = "do tempo",
        pf_a_mem       = "memória",
        pf_a_none      = "O jogo não informou os addons.",
        pf_a_fight     = "Em luta o Farol não lê os addons. Abra de novo depois.",
        pf_update      = "Atualizar",
        pf_reset       = "Recomeçar",
        pf_reset_ask   = "Apagar %d travadas?",
        pf_reset_ask_1 = "Apagar %d travada?",
        pf_reset_done  = "Desempenho: medição recomeçada.",
        pf_foot        = "Temperatura e uso do processador, da placa de vídeo e da memória do computador não aparecem: o jogo não informa isso a nenhum addon.",
        pf_v_wait      = "Medindo... o diagnóstico aparece depois de 30 segundos de jogo.",
        pf_v_low       = "FPS baixo: média de %d. Diminuir a qualidade gráfica do jogo costuma ajudar.",
        pf_v_mid       = "FPS razoável: média de %d.",
        pf_v_good      = "Jogo fluido: média de %d FPS.",
        pf_v_hitch     = "A tela travou %d vezes, a maioria %s. A média é de %d FPS.",
        pf_v_net_none  = "Conexão: o jogo ainda não informou.",
        pf_v_net_bad   = "Conexão lenta: média de %d ms, com pico de %d.",
        pf_v_net_swing = "A conexão oscilou: média de %d ms, com pico de %d.",
        pf_v_net_mid   = "Conexão razoável: média de %d ms.",
        pf_v_net_good  = "Conexão estável: média de %d ms.",
        pf_v_add_cpu   = "Addons: cerca de %s do tempo do jogo. O maior é %s.",
        pf_v_add_mem   = "Addons: %s de memória somados. O maior é %s.",
        pf_chat_head   = "Desempenho desta sessão (estimativa):",
        pf_chat_nums   = "FPS: %s agora, %s de média, %s no mínimo · %s",
        pf_usage       = "uso: /farol desempenho || /farol desempenho ligar||desligar || /farol desempenho recomecar",
        help_perf      = "  /farol desempenho [ligar||desligar||recomecar] - FPS, travadas, conexão e os addons que mais pesam",
        news_perf      = "tela Desempenho: FPS, travadas, conexão e os addons que mais pesam (desligada; ligue em Funções › Geral ou com /farol desempenho ligar)",
    },
    en = {
        hub_perf       = "Performance",
        hub_help_perf  = "How the game is running: FPS, freezes, connection and the heaviest addons. It covers this session. Freeze = the screen stopped for 0.25 seconds or more, outside loading screens.",
        hub_st_perf    = "%s FPS · %s ms · %s",
        pf_title       = "Performance",
        pf_on          = "Performance on: Farol measures FPS, freezes and the connection of this session.",
        pf_off         = "Performance off.",
        pf_off_hint    = "Performance is off: /farol performance on",
        pf_off_title   = "Performance is off",
        pf_off_text    = "Turn it on to see how the game is running: FPS, freezes, connection and which addons weigh the most. Farol only reads and shows: it changes no game setting, and the measurements are gone when you leave.",
        pf_turn_on     = "Turn on",
        pf_diag        = "How it is running",
        pf_diag_sub    = "estimate · measuring for %s",
        pf_fps         = "Smoothness",
        pf_fps_sub     = "last 5 min · top %d FPS",
        pf_now         = "FPS now",
        pf_avg         = "Average",
        pf_min         = "Lowest",
        pf_conn        = "Connection",
        pf_conn_sub    = "in milliseconds",
        pf_c_now       = "now",
        pf_c_avg       = "average",
        pf_c_peak      = "peak",
        pf_home        = "Home",
        pf_world       = "World",
        pf_conn_note   = "Home = connection to the realm (chat, auctions). World = where you are playing. Lower is better.",
        pf_hitch       = "Freezes",
        pf_hitch_sub   = "%d this session",
        pf_hitch_sub_1 = "%d this session",
        pf_hitch_none  = "None so far.",
        pf_hitch_what  = "Freeze = the screen stopped for 0.25 seconds or more. Loading screens don't count.",
        pf_count       = "%d freezes",
        pf_count_1     = "%d freeze",
        pf_k_fight     = "in a fight",
        pf_k_inst      = "in a dungeon or raid",
        pf_k_city      = "in a city or inn",
        pf_k_world     = "in the open world",
        pf_addons      = "Addons",
        pf_a_name      = "addon",
        pf_a_cpu       = "of the time",
        pf_a_mem       = "memory",
        pf_a_none      = "The game did not list the addons.",
        pf_a_fight     = "Farol doesn't read the addons during a fight. Open it again later.",
        pf_update      = "Update",
        pf_reset       = "Start over",
        pf_reset_ask   = "Delete %d freezes?",
        pf_reset_ask_1 = "Delete %d freeze?",
        pf_reset_done  = "Performance: measuring from zero again.",
        pf_foot        = "Temperature and usage of your processor, graphics card and computer memory are not here: the game doesn't tell them to any addon.",
        pf_v_wait      = "Measuring... the diagnosis shows after 30 seconds of play.",
        pf_v_low       = "Low FPS: %d on average. Lowering the game's graphics quality usually helps.",
        pf_v_mid       = "Fair FPS: %d on average.",
        pf_v_good      = "Smooth game: %d FPS on average.",
        pf_v_hitch     = "The screen froze %d times, mostly %s. The average is %d FPS.",
        pf_v_net_none  = "Connection: the game hasn't told it yet.",
        pf_v_net_bad   = "Slow connection: %d ms on average, peak of %d.",
        pf_v_net_swing = "The connection swung: %d ms on average, peak of %d.",
        pf_v_net_mid   = "Fair connection: %d ms on average.",
        pf_v_net_good  = "Stable connection: %d ms on average.",
        pf_v_add_cpu   = "Addons: about %s of the game's time. The biggest is %s.",
        pf_v_add_mem   = "Addons: %s of memory together. The biggest is %s.",
        pf_chat_head   = "Performance this session (estimate):",
        pf_chat_nums   = "FPS: %s now, %s average, %s lowest · %s",
        pf_usage       = "usage: /farol performance || /farol performance on||off || /farol performance restart",
        help_perf      = "  /farol performance [on||off||restart] - FPS, freezes, connection and the heaviest addons",
        news_perf      = "Performance screen: FPS, freezes, connection and the heaviest addons (off; turn it on in Features › General or with /farol performance on)",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function Print(msg) ns.Print(msg) end
local function DB() return ns.GetDB and ns.GetDB() end

Perf.HITCH = 0.25       -- segundos parados para contar como travada
Perf.HITCH_X = 4        -- e pelo menos 4 vezes o tempo normal de um quadro
Perf.GRACE = 5          -- segundos ignorados depois de uma tela de carregamento
Perf.BUCKETS, Perf.BUCKET_S = 60, 5 -- gráfico: 60 colunas de 5 s = 5 minutos
Perf.NET_EVERY = 10     -- segundos entre leituras da conexão
Perf.MAX_HITCHES = 40   -- travadas guardadas na memória (as mais recentes); a contagem continua
Perf.MAX_ADDONS = 500
Perf.ADDON_GAP = 5      -- segundos mínimos entre leituras dos addons

-- Número finito e legível dentro da faixa; senão nil (valor bloqueado, NaN, infinito, texto).
local function Num(v, low, high)
    if ns.IsSecret and ns.IsSecret(v) then return nil end
    if type(v) ~= "number" or v ~= v or v < low or v > high then return nil end
    return v
end

---------------------------------------------------------------------------
-- Medição (só na memória)
---------------------------------------------------------------------------

local m -- medição atual
local loading, grace = false, Perf.GRACE
local lastAddons -- { t, list, mem, cpu } da última leitura

local function Fresh()
    m = { secs = 0, frames = 0, min = nil, now = nil, dt = nil, accT = 0, accN = 0, netT = Perf.NET_EVERY,
        hist = {}, bT = 0, bN = 0, total = 0, kinds = { fight = 0, inst = 0, city = 0, world = 0 }, list = {},
        home = { n = 0, sum = 0 }, world = { n = 0, sum = 0 } }
end
Fresh()
function Perf.Data() return m end

function Perf.Enabled()
    local db = DB()
    return db ~= nil and db.perfLog == true
end

local function Call(fn)
    if type(fn) ~= "function" then return false end
    return pcall(fn)
end

local function InFight()
    local ok, v = Call(InCombatLockdown)
    if not ok or (ns.IsSecret and ns.IsSecret(v)) then return true end
    return v and true or false
end

local function Kind()
    if InFight() then return "fight" end
    local ok, inside, kind = Call(IsInInstance)
    if ok and inside and (kind == "party" or kind == "raid") then return "inst" end
    local ok2, rest = Call(IsResting)
    if ok2 and rest then return "city" end
    return "world"
end

local function Zone()
    for _, fn in ipairs({ GetRealZoneText or false, GetZoneText or false }) do
        local ok, z = Call(fn)
        if ok and type(z) == "string" and not (ns.IsSecret and ns.IsSecret(z)) then
            z = ns.Trim((string.gsub(string.gsub(z, "|", ""), "%c", "")))
            if z ~= "" then return string.sub(z, 1, 60) end
        end
    end
    return ""
end

local function NetAdd(s, v)
    v = Num(v, 1, 60000)
    if not v then return end
    s.now, s.n, s.sum = v, s.n + 1, s.sum + v
    if not s.peak or v > s.peak then s.peak = v end
end

local function ReadNet()
    if type(GetNetStats) ~= "function" then return end
    local ok, _, _, home, world = pcall(GetNetStats)
    if not ok then return end
    NetAdd(m.home, home); NetAdd(m.world, world)
end

local function AddHitch(dt)
    local last = m.list[1]
    if last and m.secs - last.at < 2 then -- a mesma travada, em pedaços
        last.s, last.at = last.s + dt, m.secs
        return
    end
    local kind = Kind()
    m.total = m.total + 1
    m.kinds[kind] = m.kinds[kind] + 1
    local ok, now = Call(time)
    table.insert(m.list, 1, { t = ok and Num(now, 0, 4e9) or nil, s = dt, at = m.secs, k = kind, z = Zone() })
    m.list[Perf.MAX_HITCHES + 1] = nil
end

local Live -- atualiza a janela aberta (definida mais abaixo)

local function Second()
    local fps = m.accN / m.accT
    m.now = fps
    if not m.min or fps < m.min then m.min = fps end
    m.bT, m.bN = m.bT + m.accT, m.bN + m.accN
    m.netT = m.netT + m.accT
    if m.bT >= Perf.BUCKET_S then
        local h = m.hist
        if #h >= Perf.BUCKETS then table.remove(h, 1) end
        h[#h + 1] = m.bN / m.bT
        m.bT, m.bN = 0, 0
    end
    m.accT, m.accN = 0, 0
    if m.netT >= Perf.NET_EVERY then m.netT = 0; ReadNet() end
    if Live then pcall(Live) end
end

-- A cada quadro: só contas. dt acima de 60 s = o computador dormiu (não conta).
local function OnFrame(_, dt)
    dt = Num(dt, 0, 1e6)
    if not dt or dt <= 0 or loading then return end
    if grace > 0 then grace = grace - dt return end
    if dt > 60 then return end
    m.secs, m.frames = m.secs + dt, m.frames + 1
    m.accT, m.accN = m.accT + dt, m.accN + 1
    if m.dt and dt >= Perf.HITCH and dt >= m.dt * Perf.HITCH_X then
        AddHitch(dt)
    else
        m.dt = m.dt and (m.dt * 0.95 + dt * 0.05) or dt
    end
    if m.accT >= 1 then Second() end
end
Perf.OnFrame = OnFrame

local clock = CreateFrame("Frame")
local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_ENTERING_WORLD" then Perf.Sync() end
    loading = event == "LOADING_SCREEN_ENABLED"
    grace = Perf.GRACE
end)
events:RegisterEvent("PLAYER_ENTERING_WORLD") -- entrou no jogo: liga o relógio se a função estiver ligada

-- O relógio e os eventos de carregamento só existem com a função ligada.
function Perf.Sync()
    if Perf.Enabled() then
        for _, e in ipairs({ "LOADING_SCREEN_ENABLED", "LOADING_SCREEN_DISABLED" }) do
            pcall(events.RegisterEvent, events, e)
        end
        loading, grace = false, Perf.GRACE
        ns.Wake(clock, OnFrame, "Perf")
    else
        for _, e in ipairs({ "LOADING_SCREEN_ENABLED", "LOADING_SCREEN_DISABLED" }) do pcall(events.UnregisterEvent, events, e) end
        ns.Sleep(clock)
    end
end

---------------------------------------------------------------------------
-- Addons: memória e, se o jogo informar, a parte do tempo (C_AddOnProfiler). Só quando o jogador abre ou pede.
---------------------------------------------------------------------------

local function Metric(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    return ok and Num(v, 0, 1e7) or nil
end

-- Leitura do tempo por addon: função(nome) → 0..1 do tempo do jogo, e o total dos addons. nil = o jogo não informa.
local function CpuReader()
    local P = C_AddOnProfiler
    if type(P) ~= "table" then return nil end
    if type(P.IsEnabled) == "function" then
        local ok, on = pcall(P.IsEnabled)
        if not ok or not on then return nil end
    end
    local E = type(Enum) == "table" and type(Enum.AddOnProfilerMetric) == "table" and Enum.AddOnProfilerMetric or {}
    local metric = Num(E.SessionAverageTime, 0, 100) or 0
    local app = Metric(P.GetApplicationMetric, metric)
    if not app or app <= 0 then return nil end
    local all = Metric(P.GetOverallMetric, metric)
    return function(name)
        local v = Metric(P.GetAddOnMetric, name, metric)
        return v and math.min(1, v / app) or nil
    end, all and math.min(1, all / app) or nil
end

function Perf.ReadAddons()
    local ok, now = Call(GetTime)
    now = ok and Num(now, 0, 1e12) or 0
    if lastAddons and now - lastAddons.t >= 0 and now - lastAddons.t < Perf.ADDON_GAP then return lastAddons end
    if InFight() then return lastAddons end
    local A = type(C_AddOns) == "table" and C_AddOns or {}
    local info, loaded = A.GetAddOnInfo or GetAddOnInfo, A.IsAddOnLoaded or IsAddOnLoaded
    local ok1, n = Call(A.GetNumAddOns or GetNumAddOns)
    n = ok1 and Num(n, 0, 1e5) or 0
    if type(UpdateAddOnMemoryUsage) == "function" then pcall(UpdateAddOnMemoryUsage) end
    local mem = GetAddOnMemoryUsage or A.GetAddOnMemoryUsage
    local cpu, all = CpuReader()
    local out = { t = now, list = {}, mem = 0, cpu = cpu and (all or 0) or nil, hasMem = false }
    if type(info) == "function" and type(loaded) == "function" then
        for i = 1, math.min(math.floor(n), Perf.MAX_ADDONS) do
            local okL, on = pcall(loaded, i)
            local okI, name = pcall(info, i)
            if okL and on and okI and type(name) == "string" and not (ns.IsSecret and ns.IsSecret(name)) and name ~= "" then
                local e = { name = string.sub((string.gsub(string.gsub(name, "|", ""), "%c", "")), 1, 60) }
                e.mem = Metric(mem, name)
                e.cpu = cpu and cpu(name) or nil
                if e.mem then out.mem = out.mem + e.mem; out.hasMem = true end
                if cpu and not all then out.cpu = math.min(1, out.cpu + (e.cpu or 0)) end
                out.list[#out.list + 1] = e
            end
        end
    end
    table.sort(out.list, function(a, b)
        local x, y = a.cpu or -1, b.cpu or -1
        if x ~= y then return x > y end
        x, y = a.mem or -1, b.mem or -1
        if x ~= y then return x > y end
        return a.name < b.name
    end)
    lastAddons = out
    return out
end
function Perf.Addons() return lastAddons end

---------------------------------------------------------------------------
-- Textos
---------------------------------------------------------------------------

local function Round(v) return math.floor(v + 0.5) end
local function N(v) return v and tostring(Round(v)) or "--" end
local function Avg(s) return s.n > 0 and s.sum / s.n or nil end
function Perf.AvgFPS() return m.secs > 0 and m.frames / m.secs or nil end

local function Percent(v)
    if not v then return "--" end
    local p = v * 100
    if p > 0 and p < 0.1 then return "< 0.1%" end
    return string.format(p < 10 and "%.1f%%" or "%.0f%%", p)
end
-- Nome comprido de addon dentro de uma frase: corta sem partir uma letra acentuada.
local function Brief(name)
    if #name <= 30 then return name end
    return (string.gsub(string.sub(name, 1, 28), "[\192-\255][\128-\191]*$", "")) .. "..."
end
local function Mem(kb) return kb and ns.Diag and ns.Diag.FormatKB(kb) or "--" end
local function Seconds(s) return s < 10 and string.format("%.1f s", s) or string.format("%d s", Round(s)) end
local function Lasted(s)
    local min = math.floor(s / 60)
    if min < 1 then return string.format("%d s", math.floor(s)) end
    if min < 60 then return string.format("%d min", min) end
    return string.format("%d h %02d min", math.floor(min / 60), min % 60)
end
-- As mesmas faixas dos itens FPS e latência da barra.
local function FpsColor(v) return v >= 50 and ns.C.good or v >= 25 and ns.C.warn or ns.C.bad end
local function MsColor(v) return v <= 100 and ns.C.good or v <= 250 and ns.C.warn or ns.C.bad end
local function Paint(v, color) return v and color(v) .. N(v) .. "|r" or "--" end

function Perf.TopKind()
    local best
    for _, k in ipairs({ "fight", "inst", "city", "world" }) do
        if m.kinds[k] > 0 and (not best or m.kinds[k] > m.kinds[best]) then best = k end
    end
    return best
end

-- Diagnóstico: até 3 frases { cor, texto } (jogo, conexão, addons). É uma estimativa.
function Perf.Verdict()
    local C = ns.C
    if m.secs < 30 then return { { C.dim, T("pf_v_wait") } } end
    local out = {}
    local avg = Perf.AvgFPS() or 0
    if avg < 25 then out[1] = { C.bad, string.format(T("pf_v_low"), Round(avg)) }
    elseif m.total >= 3 and m.total * 600 / m.secs >= 2 then
        out[1] = { C.warn, string.format(T("pf_v_hitch"), m.total, T("pf_k_" .. Perf.TopKind()), Round(avg)) }
    elseif avg < 50 then out[1] = { C.warn, string.format(T("pf_v_mid"), Round(avg)) }
    else out[1] = { C.good, string.format(T("pf_v_good"), Round(avg)) } end
    local net = m.world.n > 0 and m.world or m.home
    local ms = Avg(net)
    if not ms then out[2] = { C.dim, T("pf_v_net_none") }
    elseif ms > 250 then out[2] = { C.bad, string.format(T("pf_v_net_bad"), Round(ms), Round(net.peak)) }
    elseif net.peak >= ms * 2 and net.peak - ms >= 100 then
        out[2] = { C.warn, string.format(T("pf_v_net_swing"), Round(ms), Round(net.peak)) }
    elseif ms > 100 then out[2] = { C.warn, string.format(T("pf_v_net_mid"), Round(ms)) }
    else out[2] = { C.good, string.format(T("pf_v_net_good"), Round(ms)) } end
    local a = lastAddons
    if a and a.list[1] then
        if a.cpu then
            local color = a.cpu < 0.1 and C.good or a.cpu < 0.25 and C.warn or C.bad
            out[3] = { color, string.format(T("pf_v_add_cpu"), Percent(a.cpu), Brief(a.list[1].name)) }
        elseif a.hasMem then
            out[3] = { C.dim, string.format(T("pf_v_add_mem"), Mem(a.mem), Brief(a.list[1].name)) }
        end
    end
    return out
end

function Perf.HeadState()
    local ms = m.world.now or m.home.now
    return string.format(T("hub_st_perf"), N(m.now), N(ms), string.format(ns.TN("pf_count", m.total), m.total))
end

---------------------------------------------------------------------------
-- Ligar, desligar, recomeçar
---------------------------------------------------------------------------

local Refresh

local function Redraw()
    if ns.RefreshOptions then pcall(ns.RefreshOptions) end
    if ns.Hub and ns.Hub.Refresh then pcall(ns.Hub.Refresh) end
    if Refresh then pcall(Refresh) end
end

function Perf.SetEnabled(value)
    local db = DB()
    if not db then return end
    db.perfLog = value == true
    Fresh(); lastAddons = nil
    Perf.Sync()
    Print(T(db.perfLog and "pf_on" or "pf_off"))
    Redraw()
end

function Perf.Restart()
    if not Perf.Enabled() then return end
    Fresh()
    Print(T("pf_reset_done"))
    Redraw()
end

---------------------------------------------------------------------------
-- Janela (solta ou na Central)
---------------------------------------------------------------------------

local window
local MAX_ROWS = 40
local GAP = 8
local DIAG_H, MID_H, GRAPH_H = 96, 170, 72

local function Kit() return ns.Hub and ns.Hub.Kit end

local function Button(frame, name, w, onClick)
    local b = CreateFrame("Button", name, frame, "UIPanelButtonTemplate")
    b:SetSize(w, 22)
    b:SetScript("OnClick", onClick)
    return b
end

local function CreateWindow()
    local frame = CreateFrame("Frame", "FarolPerf", UIParent, ns.backdropTemplate)
    frame:SetSize(770, 590)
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
    frame.cols = {}
    for i = 1, Perf.BUCKETS do
        local t = frame:CreateTexture(nil, "ARTWORK")
        t:Hide()
        frame.cols[i] = t
    end
    frame.offText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.offText:SetJustifyH("LEFT"); frame.offText:SetJustifyV("TOP")
    frame.toggle = Button(frame, "FarolPerfToggle", 230, function() Perf.SetEnabled(not Perf.Enabled()) end)
    frame.update = Button(frame, "FarolPerfUpdate", 100, function() Perf.ReadAddons(); pcall(Refresh) end)
    frame.restart = Button(frame, "FarolPerfRestart", 170, function(self)
        ns.ConfirmClick(self, m.total, "pf_reset_ask", Perf.Restart)
    end)
    frame.farolDetail = function(on) frame.farolInHub = on and true or false; pcall(Refresh) end
    frame.farolDetailSize = { 770, 530 }
    frame:SetScript("OnShow", function() if Perf.Enabled() then pcall(Perf.ReadAddons) end; pcall(Refresh) end)
    frame:Hide()
    tinsert(UISpecialFrames, "FarolPerf")
    ns.MakeToplevel(frame)
    return frame
end

local function Solid(t, r, g, b)
    if t.SetColorTexture then t:SetColorTexture(r, g, b, 1) else t:SetTexture(r, g, b, 1) end
end

-- Texto da tela na posição calculada pelo Refresh; Cut = nome de zona/addon com "..." se não couber.
local function Put(frame, key, font, x, y, w, text, justify)
    local fs = Kit().Text(frame, key, font, x, y, w, justify)
    fs:SetText(text or "")
    return fs
end
local function Cut(fs, text, w)
    if ns.Search and ns.Search.Fit then ns.Search.Fit(fs, text, w) else fs:SetText(text) end
end

local function DrawGraph(frame, x, y, w)
    local top = 60
    for _, v in ipairs(m.hist) do if v > top then top = v end end
    top = math.ceil(top / 10) * 10
    local step = w / Perf.BUCKETS
    local K, first = Kit(), Perf.BUCKETS - #m.hist
    for i, t in ipairs(frame.cols) do
        local v = m.hist[i - first]
        if v then
            local h = math.max(1, math.min(1, v / top) * GRAPH_H)
            Solid(t, K.ColorOf(FpsColor(v)))
            t:ClearAllPoints(); t:SetPoint("TOPLEFT", x + (i - 1) * step, y - (GRAPH_H - h))
            t:SetSize(math.max(1, step - 1), h); t:Show()
        else t:Hide() end
    end
    return top
end

-- Os números (1x/s com a tela aberta); os quadros são colocados pelo Refresh.
local function Draw(frame)
    local K, g = Kit(), frame.geo
    if not g then return end
    local p = frame.farolPanels
    p.diag.sub:SetText(string.format(T("pf_diag_sub"), Lasted(m.secs)))
    local verdict = Perf.Verdict()
    for i = 1, 3 do
        local v = verdict[i]
        Put(frame, "v" .. i, "GameFontHighlight", 22, g.top - 34 - (i - 1) * 19, g.W - 44, v and v[1] .. v[2] .. "|r" or "")
    end
    -- Fluidez
    local sw = math.floor((g.half - 24) / 3)
    K.Stat(frame, "now", 22, g.mid - 34, sw - 6, T("pf_now"), Paint(m.now, FpsColor))
    K.Stat(frame, "avg", 22 + sw, g.mid - 34, sw - 6, T("pf_avg"), Paint(Perf.AvgFPS(), FpsColor))
    K.Stat(frame, "min", 22 + sw * 2, g.mid - 34, sw - 6, T("pf_min"), Paint(m.min, FpsColor))
    local topFps = DrawGraph(frame, 22, g.mid - 86, g.half - 24)
    p.fps.sub:SetText(string.format(T("pf_fps_sub"), topFps))
    -- Conexão
    local cx, cw = g.x2 + 12, math.floor((g.half - 24 - 80) / 3)
    for c, key in ipairs({ "now", "avg", "peak" }) do
        ns.Dim(Put(frame, "ch" .. c, "GameFontHighlightSmall", cx + 80 + (c - 1) * cw, g.mid - 36, cw - 4, T("pf_c_" .. key), "RIGHT"))
        for r, side in ipairs({ "home", "world" }) do
            local s = m[side]
            local v = key == "now" and s.now or key == "avg" and Avg(s) or key == "peak" and s.peak or nil
            Put(frame, "c" .. r .. c, "GameFontHighlight", cx + 80 + (c - 1) * cw, g.mid - 54 - (r - 1) * 22, cw - 4, Paint(v, MsColor), "RIGHT")
        end
    end
    Put(frame, "chome", "GameFontHighlight", cx, g.mid - 54, 76, T("pf_home"))
    Put(frame, "cworld", "GameFontHighlight", cx, g.mid - 76, 76, T("pf_world"))
    local note = ns.Dim(Put(frame, "cnote", "GameFontHighlightSmall", cx, g.mid - 108, g.half - 24, T("pf_conn_note")))
    if note.SetWordWrap then note:SetWordWrap(true) end
    -- Travadas
    p.hitch.sub:SetText(string.format(ns.TN("pf_hitch_sub", m.total), m.total))
    local room = g.half - 24
    for i = 1, math.min(g.hrows, MAX_ROWS) do
        local h, y = m.list[i], g.low - 36 - (i - 1) * 20
        local when = "--"
        if h and h.t then
            local ok, s = pcall(date, "%H:%M", h.t)
            if ok and type(s) == "string" then when = s end
        end
        Put(frame, "ha" .. i, "GameFontHighlight", 22, y, 52, h and when or "")
        Put(frame, "hb" .. i, "GameFontHighlight", 78, y, 58, h and Seconds(h.s) or "")
        local fs = Put(frame, "hc" .. i, "GameFontHighlightSmall", 140, y - 1, room - 118, "")
        if h then Cut(fs, (h.z ~= "" and h.z .. " · " or "") .. T("pf_k_" .. h.k), room - 118) end
    end
    if m.total == 0 then
        Put(frame, "ha1", "GameFontHighlight", 22, g.low - 36, room, T("pf_hitch_none"))
        local what = ns.Dim(Put(frame, "hwhat", "GameFontHighlightSmall", 22, g.low - 58, room, T("pf_hitch_what")))
        if what.SetWordWrap then what:SetWordWrap(true) end
    else Put(frame, "hwhat", "GameFontHighlightSmall", 22, g.low - 58, room, "") end
    -- Addons
    local a = lastAddons
    local some = a and #a.list > 0
    local memW, cpuW = 74, (some and a.cpu) and 84 or 0
    local nameW = room - memW - cpuW - 8
    local function Row(i, y, font, name, cpu, mem)
        local fs = Put(frame, "aa" .. i, font, cx, y, nameW, "")
        Cut(fs, name, nameW)
        Put(frame, "ab" .. i, font, cx + nameW + 4, y, math.max(1, cpuW), cpuW > 0 and cpu or "", "RIGHT")
        Put(frame, "ac" .. i, font, cx + nameW + cpuW + 8, y, memW, mem, "RIGHT")
    end
    Row(0, g.low - 38, "GameFontHighlightSmall", some and T("pf_a_name") or "", T("pf_a_cpu"), some and T("pf_a_mem") or "")
    for _, k in ipairs({ "aa0", "ab0", "ac0" }) do ns.Dim(p["text:" .. k].fs) end
    for i = 1, math.min(g.arows, MAX_ROWS) do
        local e = some and a.list[i]
        Row(i, g.low - 56 - (i - 1) * 20, "GameFontHighlight", e and e.name or "", e and Percent(e.cpu) or "", e and Mem(e.mem) or "")
    end
    local none = Put(frame, "anone", "GameFontHighlight", cx, g.low - 38, room, some and "" or T(a and "pf_a_none" or "pf_a_fight"))
    if none.SetWordWrap then none:SetWordWrap(true) end
end

Live = function()
    if window and window:IsShown() and Perf.Enabled() then Draw(window) end
end

Refresh = function()
    if not window or not window:IsShown() then return end
    local frame, K = window, Kit()
    if not K then return end
    frame.title:SetText(T("pf_title"))
    if frame.farolInHub then frame.title:Hide() else frame.title:Show() end
    frame.toggle:SetText(T("pf_turn_on")); frame.update:SetText(T("pf_update"))
    if not frame.restart.farolAsk or m.total == 0 then frame.restart.farolAsk = nil; frame.restart:SetText(T("pf_reset")) end
    K.ShowPanels(frame, false)
    for _, t in ipairs(frame.cols) do t:Hide() end
    for _, x in ipairs({ frame.offText, frame.toggle, frame.update, frame.restart }) do x:Hide() end
    frame.geo = nil
    local top = frame.farolInHub and -10 or -44
    if not Perf.Enabled() then
        local p = K.Panel(frame, "off", 10, top, 750, 170)
        for _, part in ipairs(p.parts) do part:Show() end
        p.title:SetText(T("pf_off_title")); p.sub:SetText("")
        frame.offText:ClearAllPoints(); frame.offText:SetPoint("TOPLEFT", 30, top - 40); frame.offText:SetWidth(700)
        frame.offText:SetText(T("pf_off_text")); frame.offText:Show()
        frame.toggle:ClearAllPoints(); frame.toggle:SetPoint("TOPLEFT", 30, top - 130); frame.toggle:Show()
        if K.Skin then K.Skin(frame.toggle, frame.farolInHub and "primary" or nil) end
        return
    end
    local W, H = 770, 572 -- solta: o que cabe acima da borda de baixo
    if frame.farolInHub then W, H = K.Area(frame, 770, 530) end
    local half = math.floor((W - 20 - GAP) / 2)
    local g = { W = W, half = half, x2 = 10 + half + GAP, top = top, mid = top - DIAG_H - GAP }
    g.low = g.mid - MID_H - GAP
    local lowH = H + g.low - 40
    g.hrows, g.arows = math.floor((lowH - 44) / 20), math.floor((lowH - 64) / 20)
    local function Panel(key, x, y, w, h, title, sub)
        local p = K.Panel(frame, key, x, y, w, h)
        for _, part in ipairs(p.parts) do part:Show() end
        p.title:SetText(T(title)); p.sub:SetText(sub and T(sub) or "")
    end
    Panel("diag", 10, top, W - 20, DIAG_H, "pf_diag")
    Panel("fps", 10, g.mid, half, MID_H, "pf_fps")
    Panel("conn", g.x2, g.mid, half, MID_H, "pf_conn", "pf_conn_sub")
    Panel("hitch", 10, g.low, half, lowH, "pf_hitch")
    Panel("addons", g.x2, g.low, half, lowH, "pf_addons")
    frame.update:ClearAllPoints(); frame.update:SetPoint("TOPLEFT", g.x2 + half - 108, g.low - 6); frame.update:Show()
    local fy = g.low - lowH - 9
    local foot = ns.Dim(K.Text(frame, "foot", "GameFontHighlightSmall", 14, fy, W - 210))
    if foot.SetWordWrap then foot:SetWordWrap(true) end
    foot:SetText(T("pf_foot"))
    frame.restart:ClearAllPoints(); frame.restart:SetPoint("TOPLEFT", W - 180, fy); frame.restart:Show()
    if K.Skin then
        K.Skin(frame.update, frame.farolInHub and "normal" or nil); K.Skin(frame.restart, frame.farolInHub and "normal" or nil)
    end
    frame.geo = g
    Draw(frame)
end

function Perf.ToggleWindow()
    window = window or CreateWindow()
    if window:IsShown() then window:Hide() else window:Show() end
end

function Perf.Open()
    window = window or CreateWindow()
    if not window:IsShown() then window:Show() else pcall(Refresh) end
end

---------------------------------------------------------------------------
-- Comando: /farol desempenho [ligar|desligar|recomecar]
---------------------------------------------------------------------------

function Perf.PrintList()
    if not Perf.Enabled() then Print(T("pf_off_hint")) return end
    Print(T("pf_chat_head"))
    for _, v in ipairs(Perf.Verdict()) do Print("  " .. v[1] .. v[2] .. "|r") end
    Print("  " .. string.format(T("pf_chat_nums"), N(m.now), N(Perf.AvgFPS()), N(m.min),
        string.format(ns.TN("pf_count", m.total), m.total)))
end

function Perf.Command(rest)
    local arg = string.lower(string.match(rest or "", "^%s*(%S*)") or "")
    if arg == "ligar" or arg == "on" then return Perf.SetEnabled(true) end
    if arg == "desligar" or arg == "off" then return Perf.SetEnabled(false) end
    if arg == "recomecar" or arg == "recomeçar" or arg == "zerar" or arg == "restart" or arg == "reset" then
        if not Perf.Enabled() then return Print(T("pf_off_hint")) end
        return Perf.Restart()
    end
    if arg ~= "" then return Print(T("pf_usage")) end
    Perf.Open()
    Perf.PrintList()
end
