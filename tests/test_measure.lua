-- Medir o Farol (3.60): /farol diagnostico medir mede por 60 s quanto a memória do Farol cresce (soma das subidas a
-- cada segundo; as quedas são o jogo limpando), diz o que estava aberto e se está leve, normal ou pesado, com a causa
-- mais provável. Só lê e mostra: nada é salvo, o relógio dorme no fim e o jogo sem leitura de memória não quebra.
-- Measuring Farol: /farol diag measure sums how much Farol's memory grows each second for 60 s, says what was open and
-- whether it is light, normal or heavy, with the most likely cause. Read-only; the clock sleeps afterwards.

local function idle(H) for _ = 1, 8 do H:update(1) end end
local function all(H) return H.strip(table.concat(H.msgs, "\n")) end
-- Memória simulada: cresce `rate` KB por segundo e o "jogo" limpa a cada 10 s (a queda não conta).
local function memory(H, rate)
    local kb, n, reads = 1000, 0, 0
    H.env.UpdateAddOnMemoryUsage = function() n = n + 1 end
    H.env.GetAddOnMemoryUsage = function(name)
        if name ~= "Farol" then return 0 end
        reads = reads + 1
        kb = (reads % 10 == 0) and 1000 or kb + rate
        return kb
    end
    return function() return n end
end
local function run(H, seconds) for _ = 1, seconds do H:update(1) end end

return {
    { "3.60 measure: 60 s, light result, the clock sleeps afterwards and nothing is saved", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ hub = false })
        idle(H)
        local updates = memory(H, 2) -- 2 KB/s = 120 KB/min: leve
        local before = H.ns.Ticking()
        H.msgs = {}; H:slash("diagnostico medir")
        T.has(all(H), "Medindo o Farol por 60 s")
        T.eq(H.ns.Ticking(), before + 1, "the measure clock wakes only while measuring")
        H.msgs = {}; H:slash("diagnostico medir"); T.has(all(H), "Já estou medindo: faltam 60 s")
        run(H, 30); T.eq(H.ns.Diag.Measuring(), true)
        H.msgs = {}; run(H, 30)
        local out = all(H)
        T.eq(H.ns.Diag.Measuring(), false)
        T.has(out, "Resultado: o Farol criou ~")
        T.has(out, "Leve: o Farol quase não pesa.")
        T.has(out, "Durante a medição: Central fechada · barras visíveis: 1")
        T.has(out, "É uma estimativa")
        T.eq(H.ns.Ticking(), before, "and it sleeps again at the end")
        T.ok(updates() >= 60, "memory is read once per second while measuring")
        local n = updates(); idle(H); T.eq(updates(), n, "and never after")
        T.eq(H.env.FarolCharDB.measure, nil); T.eq(H.env.FarolDB.measure, nil)
    end },

    { "3.60 measure: heavy with the hub open points at the hub page; the next one compares", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ hub = true, hubNew = true, startPending = false })
        idle(H)
        memory(H, 40) -- 40 KB/s = 2400 KB/min: pesado
        H:slash("central")
        H.msgs = {}; H:slash("diagnostico medir"); run(H, 60)
        local out = all(H)
        T.has(out, "Pesado: a causa mais provável é a Central aberta (Início)")
        T.has(out, "Central moderna aberta em Início")
        H:slash("central") -- fecha
        memory(H, 3)
        H.msgs = {}; H:slash("diag medir"); run(H, 60)
        out = all(H)
        T.has(out, "Central fechada")
        T.has(out, "Comparado com a medição anterior (Central moderna aberta em Início")
        T.has(out, "Leve")
    end },

    { "3.60 measure: normal range, English words, and stop cancels without a result", function(T, Mock)
        local E = Mock.new({ locale = "enUS" }):login({ hub = false })
        idle(E)
        memory(E, 15) -- 900 KB/min: normal
        E.msgs = {}; E:slash("diag measure stop"); T.has(E.strip(table.concat(E.msgs, "\n")), "No measurement running.")
        E.msgs = {}; E:slash("diag measure"); run(E, 20)
        E:slash("diag measure stop")
        local out = E.strip(table.concat(E.msgs, "\n"))
        T.has(out, "Measuring Farol for 60 s"); T.has(out, "Measurement cancelled.")
        T.eq(E.ns.Diag.Measuring(), false); T.eq(E.ns.Ticking(), 0)
        E.msgs = {}; run(E, 60); T.eq(#E.msgs, 0, "no result after cancelling")
        E.msgs = {}; E:slash("diagnostic measure"); run(E, 60)
        out = E.strip(table.concat(E.msgs, "\n"))
        T.has(out, "Normal: usual for an add-on")
        T.has(out, "During the measurement: hub closed")
        E.msgs = {}; E:slash("diag"); T.has(E.strip(table.concat(E.msgs, "\n")), "/farol diag measure")
    end },

    { "3.60 measure: game without memory reads, errors, NaN and huge numbers never break it", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ hub = false })
        idle(H)
        H.env.GetAddOnMemoryUsage, H.env.UpdateAddOnMemoryUsage = nil, nil
        H.msgs = {}; H:slash("diagnostico medir")
        T.has(all(H), "o jogo não informou a memória do Farol"); T.eq(H.ns.Diag.Measuring(), false)
        -- começa bem e passa a dar erro/valores ruins: sem leituras suficientes, sem resultado (e sem erro)
        local reads = 0
        H.env.UpdateAddOnMemoryUsage = function() end
        H.env.GetAddOnMemoryUsage = function()
            reads = reads + 1
            if reads <= 3 then return 500 end
            local bad = { 0 / 0, math.huge, -1, "x" }
            if reads % 5 == 0 then error("blocked") end
            return bad[reads % 4 + 1]
        end
        H.msgs = {}; H:slash("diagnostico medir"); run(H, 60)
        T.has(all(H), "não há resultado"); T.eq(H.ns.Diag.Measuring(), false); T.eq(H.ns.Ticking(), 0)
        -- relógio com saltos absurdos não conta segundos falsos
        memory(H, 1)
        H.msgs = {}; H:slash("diagnostico medir")
        H:update(0 / 0); H:update(-5); H:update(1e9)
        T.eq(H.ns.Diag.Measuring(), true, "bad frame times are ignored")
        H:slash("diagnostico medir parar")
    end },
    { "3.60.2 measure: says which Farol functions created the memory and which modules kept working; all restored", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ hub = false, items = { quests = true } })
        H.quests = {}
        for i = 1, 20 do H.quests[i] = { title = "Missão " .. i, level = 20, have = 1, need = 5 } end
        idle(H)
        memory(H, 40)
        local read, barText, update = H.ns.Quests.Read, H.ns.Quests.BarText, H.ns.UpdateText
        H.msgs = {}; H:slash("diagnostico medir")
        T.ok(H.ns.Quests.Read ~= read, "while measuring, Farol's own functions are wrapped")
        -- o diário muda o tempo todo: a leitura é refeita e aparece na lista
        for s = 1, 60 do H.quests[1].have = s % 5; H:update(1) end
        local out = all(H)
        T.has(out, "Quem mais criou memória (por minuto): ")
        T.ok(string.find(out, "Quests.", 1, true) ~= nil, "the quest log reads are named")
        T.ok(not string.find(out, "Módulos que ficaram trabalhando", 1, true), "only the measure clock was awake: not listed")
        T.has(out, "módulos trabalhando: até 0", "the measure clock itself is not counted")
        T.ok(H.ns.Quests.Read == read and H.ns.Quests.BarText == barText and H.ns.UpdateText == update,
            "every function is back to the original at the end")
        T.has(H:bar(), "Missões 20/20")
        -- um módulo acordado aparece pelo nome
        memory(H, 40)
        H.msgs = {}; H:slash("diagnostico medir")
        H:event("BAG_UPDATE", 0); run(H, 60)
        out = all(H)
        T.has(out, "Módulos que ficaram trabalhando: Where")
        -- cancelar também devolve tudo; um invólucro guardado em algum lugar só repassa a chamada
        H:slash("diagnostico medir")
        local kept = H.ns.Quests.Read
        T.ok(kept ~= read)
        H:slash("diagnostico medir parar")
        T.ok(H.ns.Quests.Read == read, "stop restores too")
        T.ok(kept() == read(), "a wrapper kept somewhere still just passes the call")
        local E = Mock.new({ locale = "enUS" }):login({ hub = false, items = { quests = true } })
        idle(E); memory(E, 40)
        E.msgs = {}; E:slash("diag measure"); run(E, 60)
        T.has(E.strip(table.concat(E.msgs, "\n")), "What created the most memory (per minute): ")
    end },
}
