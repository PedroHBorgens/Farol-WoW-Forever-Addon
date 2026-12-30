-- Desempenho (3.88): FPS, travadas, conexão e addons, com um diagnóstico estimado. Desligado até o jogador ligar; só lê
-- e mostra; nada medido é salvo. / Performance (3.88): off by default, read only, nothing measured is saved.

local function setup(Mock, extra, locale)
    local H = Mock.new({ locale = locale or "ptBR" })
    local saved = { items = { fps = true, ms = true }, hub = true, hubNew = true, startPending = false }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:login(saved)
    return H
end
local function chat(H) return H.strip(table.concat(H.msgs, "\n")) end
local function run(H, seconds, fps) for _ = 1, math.floor(seconds * fps + 0.5) do H.ns.Perf.OnFrame(nil, 1 / fps) end end
local function on(Mock, extra, locale)
    local H = setup(Mock, extra, locale)
    H.ns.Perf.SetEnabled(true); run(H, 6, 60) -- passa os 5 s depois do carregamento
    return H, H.ns.Perf
end
local function near(T, a, b, tol, what) T.ok(type(a) == "number" and math.abs(a - b) <= tol, what .. ": " .. tostring(a)) end
local function text(H, key) return H.strip(H:text(H.env.FarolPerf.farolPanels["text:" .. key].fs)) end
local function addons(H, list, app)
    H.env.C_AddOns = H.env.C_AddOns or {}
    H.env.C_AddOns.GetNumAddOns = function() return #list end
    H.env.C_AddOns.GetAddOnInfo = function(i) return list[i][1], "titulo" end
    H.env.C_AddOns.IsAddOnLoaded = function(i) return list[i][4] ~= false end
    local by = {}
    for _, a in ipairs(list) do by[a[1]] = a end
    H.env.UpdateAddOnMemoryUsage = function() H.memReads = (H.memReads or 0) + 1 end
    H.env.GetAddOnMemoryUsage = function(n) return by[n][2] end
    H.env.C_AddOnProfiler = app and { IsEnabled = function() return true end, GetApplicationMetric = function() return app end,
        GetAddOnMetric = function(n) return by[n][3] end } or nil
end

return {
    { "3.88 the values the owner read in the game: addons 6.5% of the time, Farol 0.3%", function(T, Mock)
        local H, P = on(Mock)
        addons(H, { { "Farol", 17580.549804688, 0.042223976912277 } }, 14.006999228899)
        H.env.C_AddOnProfiler.GetOverallMetric = function() return 0.91596527374103 end
        H.env.GetNetStats = function() return 5.0879430770874, 0.12386014312506, 179, 153 end
        run(H, 40, 60); H.ns.Hub.Open("perf")
        T.eq(text(H, "ab1"), "0.3%"); T.eq(text(H, "ac1"), "17.2 MB"); T.has(P.Verdict()[3][2], "cerca de 6.5% do tempo")
        T.eq(P.Data().home.now, 179); T.eq(P.Data().world.now, 153); T.has(P.Verdict()[2][2], "Conexão razoável: média de")
    end },

    { "3.88 off by default: no clock, no reading; the screen and the chat explain how to turn it on", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login()
        T.eq(H.env.FarolDB.perfLog, false, "new install: off")
        H = setup(Mock)
        T.eq(H.ns.GetDB().perfLog, false, "updating: off")
        for _ = 1, 8 do H:update(1) end
        T.eq(H.ns.Ticking(), 0); T.eq(H.ns.Perf.Data().secs, 0, "nothing measured while off")
        T.eq(H.ns.BarClick.Target("fps"), nil, "clicking FPS opens nothing while off")
        T.ok(H.ns.Hub.IsOff("perf"))
        H.msgs = {}; H:slash("desempenho"); T.has(chat(H), "Desempenho está desligado: /farol desempenho ligar")
        T.eq(H.ns.Hub.Current(), "perf"); T.eq(H.ns.GetDB().perfLog, false, "opening never turns it on")
        T.ok(H.env.FarolPerfToggle:IsShown()); H:click(H.env.FarolPerfToggle)
        T.eq(H.ns.GetDB().perfLog, true); T.ok(not H.env.FarolPerfToggle:IsShown())
        T.eq(H.ns.TickingNames()[1], "Perf")
        H.msgs = {}; H:slash("desempenho xyz"); T.has(chat(H), "uso: /farol desempenho")
        H:slash("desempenho desligar"); T.eq(H.ns.Ticking(), 0, "off: the clock sleeps")
        for _, bad in ipairs({ "sim", 1, {}, 0 / 0 }) do
            T.eq(setup(Mock, { perfLog = bad }).ns.GetDB().perfLog, false)
        end
        local L = setup(Mock, { perfLog = true }); for _ = 1, 8 do L:update(1) end
        T.eq(L.ns.TickingNames()[1], "Perf", "on: starts at login")
    end },

    { "3.88 smoothness: average, lowest and the graph; loading screens and a sleeping computer don't count", function(T, Mock)
        local H, P = on(Mock)
        P.Restart(); run(H, 40, 60); run(H, 10, 20)
        near(T, P.AvgFPS(), 52, 0.5, "average = frames / time"); near(T, P.Data().min, 20, 1, "lowest second")
        near(T, #P.Data().hist, 10, 1, "one column per 5 s"); T.eq(P.Data().total, 0, "low FPS alone is not a freeze")
        run(H, 400, 60); T.eq(#P.Data().hist, P.BUCKETS, "the graph keeps 5 minutes")
        local secs = P.Data().secs
        H:event("LOADING_SCREEN_ENABLED"); P.OnFrame(nil, 9); H:event("LOADING_SCREEN_DISABLED"); P.OnFrame(nil, 1)
        run(H, 3.9, 60); near(T, P.Data().secs, secs, 0.001, "loading and the 5 s after it"); T.eq(P.Data().total, 0)
        run(H, 1, 60); P.OnFrame(nil, 300); T.eq(P.Data().total, 0, "the computer slept")
        for _, bad in ipairs({ 0 / 0, math.huge, -1, "x", 0 }) do P.OnFrame(nil, bad) end
        P.OnFrame(nil, nil); T.ok(P.AvgFPS() > 0 and P.AvgFPS() < 1000)
        -- no máximo a memória não cresce com os quadros
        collectgarbage(); collectgarbage(); local kb = collectgarbage("count")
        collectgarbage("stop"); for _ = 1, 50 do P.OnFrame(nil, 0.001) end
        local grew = collectgarbage("count") - kb; collectgarbage("restart")
        T.ok(grew < 2, "a frame makes no garbage: " .. grew)
    end },

    { "3.88 freezes: when, how long and where; pieces of one freeze count once; the list has a limit", function(T, Mock)
        local H, P = on(Mock)
        H.inCombat = true; P.OnFrame(nil, 0.8); P.OnFrame(nil, 0.4); H.inCombat = false
        T.eq(P.Data().total, 1, "same freeze in pieces"); near(T, P.Data().list[1].s, 1.2, 0.001, "added up")
        T.eq(P.Data().list[1].k, "fight"); run(H, 3, 60)
        H.instanceType = "party"; P.OnFrame(nil, 0.3); run(H, 3, 60); H.instanceType = nil
        H.resting = true; P.OnFrame(nil, 0.3); run(H, 3, 60); H.resting = false
        H.env.GetRealZoneText = function() return "|cffff0000Zona\n" end
        P.OnFrame(nil, 0.3); run(H, 3, 60)
        local l = P.Data().list
        T.eq(l[3].k, "inst"); T.eq(l[2].k, "city"); T.eq(l[1].k, "world"); T.ok(not l[1].z:find("[|%c]"))
        T.eq(P.Data().total, 4)
        P.OnFrame(nil, 0.2); T.eq(P.Data().total, 4, "0.2 s is not a freeze")
        run(H, 5, 3); T.eq(P.Data().total <= 5, true, "a steady 3 FPS is low FPS, not dozens of freezes")
        P.Restart(); run(H, 3, 60)
        for _ = 1, 60 do P.OnFrame(nil, 0.5); run(H, 3, 60) end
        T.eq(P.Data().total, 60); T.eq(#P.Data().list, P.MAX_HITCHES)
        T.has(H.strip(P.Verdict()[1][2]), "A tela travou 60 vezes, a maioria no mundo aberto")
        -- leituras com erro: a travada é anotada mesmo assim, sem quebrar
        for _, fn in ipairs({ "InCombatLockdown", "IsInInstance", "IsResting", "GetRealZoneText", "GetZoneText" }) do
            H.env[fn] = function() error("blocked") end
        end
        P.OnFrame(nil, 0.5); T.eq(P.Data().total, 61); T.eq(P.Data().list[1].k, "fight"); T.eq(P.Data().list[1].z, "")
    end },

    { "3.88 connection: now, average and peak; bad values are ignored; the diagnosis follows", function(T, Mock)
        local H, P = on(Mock)
        T.has(H.strip(P.Verdict()[1][2]), "Medindo...")
        local home, world = 40, 60
        H.env.GetNetStats = function() return 1, 2, home, world end
        P.Restart(); run(H, 41, 60)
        T.eq(P.Data().world.now, 60); T.eq(P.Data().home.peak, 40)
        T.has(P.Verdict()[1][2], "Jogo fluido: média de 60 FPS"); T.has(P.Verdict()[2][2], "Conexão estável: média de 60 ms")
        world = 500; run(H, 11, 60); T.has(P.Verdict()[2][2], "A conexão oscilou"); T.eq(P.Data().world.peak, 500)
        run(H, 100, 60); T.has(P.Verdict()[2][2], "Conexão lenta")
        local n = P.Data().world.n
        for _, bad in ipairs({ 0, -5, 0 / 0, math.huge, "x" }) do world = bad; run(H, 11, 60) end
        T.eq(P.Data().world.n, n, "bad values do not count"); T.eq(P.Data().world.peak, 500)
        H.env.GetNetStats = function() error("blocked") end; run(H, 11, 60)
        P.Restart(); run(H, 40, 60); T.has(P.Verdict()[2][2], "ainda não informou")
        P.Restart(); run(H, 40, 20); T.has(P.Verdict()[1][2], "FPS baixo: média de 20")
        P.Restart(); run(H, 40, 35); T.has(P.Verdict()[1][2], "FPS razoável")
    end },

    { "3.88 addons: share of the time when the game tells it, otherwise memory; never read during a fight", function(T, Mock)
        local H, P = on(Mock)
        addons(H, { { "Leve", 9000, 0.02 }, { "Pesado|r", 500, 4 }, { "Parado", 1, 9, false }, { "Farol", 1536, 0.1 } }, 20)
        local a = P.ReadAddons()
        T.eq(#a.list, 3, "only the loaded ones"); T.eq(a.list[1].name, "Pesador", "no color codes")
        near(T, a.list[1].cpu, 0.2, 0.0001, "4 of 20 ms"); near(T, a.cpu, 4.12 / 20, 0.0001, "total")
        P.ReadAddons(); T.eq(H.memReads, 1, "not again within 5 s")
        H:update(6); H.inCombat = true; T.eq(P.ReadAddons(), a, "in a fight: the last reading"); T.eq(H.memReads, 1)
        H.inCombat = false; run(H, 40, 60); T.has(P.Verdict()[3][2], "cerca de 21% do tempo do jogo. O maior é Pesador")
        addons(H, { { "Leve", 9000 }, { "Farol", 1536 } }); a = P.ReadAddons()
        T.eq(a.cpu, nil); T.eq(a.list[1].name, "Leve", "by memory"); T.has(P.Verdict()[3][2], "10.3 MB de memória")
        -- medidor do jogo desligado, com erro ou com valores ruins
        H.env.C_AddOnProfiler = { IsEnabled = function() return false end, GetApplicationMetric = function() return 5 end }
        H:update(6); T.eq(P.ReadAddons().cpu, nil)
        for _, bad in ipairs({ 0 / 0, 0, -1, math.huge, "x" }) do
            H.env.C_AddOnProfiler = { GetApplicationMetric = function() return bad end, GetAddOnMetric = function() return bad end }
            H:update(6); T.eq(P.ReadAddons().cpu, nil)
        end
        H.env.C_AddOnProfiler = { GetApplicationMetric = function() return 10 end, GetAddOnMetric = function() error("x") end }
        H.env.GetAddOnMemoryUsage = function() return 0 / 0 end
        H:update(6); a = P.ReadAddons(); T.eq(a.list[1].cpu, nil); T.eq(a.list[1].mem, nil)
        H.env.C_AddOns, H.env.GetNumAddOns, H.env.GetAddOnInfo = nil, nil, nil
        H:update(6); T.eq(#P.ReadAddons().list, 0); T.ok(pcall(P.PrintList))
    end },

    { "3.88 the screen: numbers live, Update, Start over asks first, bar click, notice about the processor", function(T, Mock)
        local H, P = on(Mock)
        addons(H, { { "Outro", 2048, 1 }, { "Farol", 1024, 0.5 } }, 20)
        run(H, 30, 60); P.OnFrame(nil, 0.5); run(H, 3, 60)
        T.eq(select(2, H.ns.BarClick.Target("ms")), "perf"); H.ns.BarClick.Open("fps"); T.eq(H.ns.Hub.Current(), "perf")
        T.eq(text(H, "now.v"), "60"); T.eq(text(H, "aa1"), "Outro"); T.eq(text(H, "ab1"), "5.0%"); T.eq(text(H, "ac1"), "2.0 MB")
        T.eq(text(H, "hb1"), "0.5 s"); T.has(text(H, "foot"), "não informa isso a nenhum addon")
        T.has(H.strip(H:text(H.env.FarolHubHead.state or H.env.FarolHub.head.sub)), "1 travada")
        run(H, 2, 30); T.eq(text(H, "now.v"), "30", "updates by itself")
        H:click(H.env.FarolPerfRestart); T.has(H:text(H.env.FarolPerfRestart), "Apagar 1 travada?"); T.eq(P.Data().total, 1)
        H:click(H.env.FarolPerfRestart); T.eq(P.Data().total, 0); T.eq(H:text(H.env.FarolPerfRestart), "Recomeçar")
        T.eq(text(H, "ha1"), "Nenhuma até agora.")
        H:update(6); H:click(H.env.FarolPerfUpdate); T.eq(H.memReads, 2)
        -- nada medido vai para os dados salvos
        local function find(t, seen)
            for k, v in pairs(t) do
                T.ok(k ~= "hist" and k ~= "kinds" and k ~= "frames", "nothing measured is saved")
                if type(v) == "table" and not seen[v] then seen[v] = true; find(v, seen) end
            end
        end
        find(H.env.FarolDB, {}); find(H.env.FarolCharDB, {})
        local E = on(Mock, { hub = false }, "enUS"); E.msgs = {}; E:slash("performance")
        T.has(chat(E), "Performance this session (estimate):"); T.ok(E.env.FarolPerf:IsShown(), "separate windows too")
        T.has(text(E, "foot"), "doesn't tell them to any addon")
    end },
}
