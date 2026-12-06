-- Farol mais leve (3.52): o "relógio" (OnUpdate) de cada módulo só fica ligado enquanto há trabalho marcado; com
-- as funções desligadas, nada do Farol roda a cada quadro além da barra, dos alarmes e dos avisos, e os eventos da
-- luta nem chegam. O /farol diagnostico mostra a memória do Farol e quantos módulos estão trabalhando.
-- Lighter Farol: each module's OnUpdate only runs while it has work scheduled; fight events are only registered
-- with the combat log on; /farol diagnostico shows Farol's memory and how many modules are working.

local function idle(H) for _ = 1, 8 do H:update(1) end end
local function fightFrames(H)
    local n = 0
    for _, f in ipairs(H.frames) do if f._events and f._events.UNIT_COMBAT then n = n + 1 end end
    return n
end
local function all(H) return H.strip(table.concat(H.msgs, "\n")) end

return {
    { "3.52 idle: after login every module sleeps; nothing from the fight is registered with the combat log off", function(T, Mock)
        local H = Mock.new():login()
        idle(H)
        T.eq(H.ns.Ticking(), 0, "no module clock running when there is nothing to do")
        T.eq(fightFrames(H), 0, "UNIT_COMBAT is not registered while the combat log is off")
        H.ns.Combat.SetEnabled(true)
        T.eq(fightFrames(H), 1, "turning the combat log on registers the fight events")
        H:event("PLAYER_REGEN_DISABLED"); H:event("PLAYER_REGEN_ENABLED")
        T.eq(H.ns.Ticking(), 1, "a fight to read wakes the combat clock")
        idle(H)
        T.eq(H.ns.Ticking(), 0, "and it sleeps again after reading")
        H.ns.Combat.SetEnabled(false)
        T.eq(fightFrames(H), 0, "turning it off unregisters them again")
    end },

    { "3.52 the clock wakes only while needed: timeline on, mailbox read, bags changed, a typed search", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true, startPending = false })
        idle(H)
        T.eq(H.ns.Ticking(), 0)
        -- linha do tempo: anota a cada 10 s só enquanto ligada
        H.ns.Timeline.SetEnabled(true)
        T.eq(H.ns.Ticking(), 1); for _ = 1, 25 do H:update(1) end
        T.eq(H.ns.Ticking(), 1, "stays awake while the timeline is on")
        T.ok(#H.env.FarolDB.timelineDays >= 1, "and it keeps sampling")
        H.ns.Timeline.SetEnabled(false); T.eq(H.ns.Ticking(), 0)
        -- bolsas mudaram: acorda, lê 2 s depois e dorme
        H:event("BAG_UPDATE"); T.eq(H.ns.Ticking(), 1)
        idle(H); T.eq(H.ns.Ticking(), 0)
        -- busca digitada na Central: espera um pouco, procura e dorme
        H:slash("central")
        local box = H.env.FarolHubSearch
        box:SetText("tarefas"); box._scripts.OnTextChanged(box, true)
        T.eq(H.ns.Ticking(), 1); H:update(1)
        T.eq(H.ns.Hub.Current(), "search"); T.eq(H.ns.Ticking(), 0)
    end },

    { "3.52 dungeon runs tick only inside; reputation and mailbox reads wake and sleep", function(T, Mock)
        local H = Mock.new()
        H.instanceName = "Ember Depths"
        H.env.GetInstanceInfo = function() return H.instanceName, H.instanceType end
        H:login({ items = { run = true }, repLog = true, mailLog = true })
        idle(H); T.eq(H.ns.Ticking(), 0)
        H.instanceType = "party"; H:event("PLAYER_ENTERING_WORLD")
        for _ = 1, 3 do H:update(1) end -- (entrar no mundo também marca uma leitura das bolsas, 2 s depois)
        T.eq(H.ns.Ticking(), 1, "inside a dungeon the run clock stays awake")
        T.ok(H.env.FarolCharDB.runs.cur ~= nil)
        H.instanceType = nil; H:event("PLAYER_ENTERING_WORLD"); idle(H)
        T.eq(H.ns.Ticking(), 0, "outside it sleeps again")
        H:event("UPDATE_FACTION"); T.eq(H.ns.Ticking(), 1); idle(H); T.eq(H.ns.Ticking(), 0)
        H:event("MAIL_SHOW"); H:event("MAIL_INBOX_UPDATE"); T.eq(H.ns.Ticking(), 1)
        H:update(1); T.eq(H.ns.Ticking(), 0)
        H:event("MAIL_CLOSED")
    end },

    { "3.52 diagnostics show Farol's memory (or -- when the game does not tell) and the working modules", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login()
        idle(H)
        H.env.GetAddOnMemoryUsage, H.env.UpdateAddOnMemoryUsage = nil, nil -- jogo que não informa
        H.msgs = {}; H:slash("diagnostico")
        T.has(all(H), "Memória do Farol: -- · módulos trabalhando agora: 0")
        local updated = 0
        H.env.UpdateAddOnMemoryUsage = function() updated = updated + 1 end
        H.env.GetAddOnMemoryUsage = function(name) return name == "Farol" and 2048 or 0 end
        H.msgs = {}; H:slash("diagnostico")
        T.has(all(H), "Memória do Farol: 2.0 MB"); T.eq(updated, 1, "memory is only read when the player asks")
        H.env.GetAddOnMemoryUsage = function() return 512.4 end
        H.msgs = {}; H:slash("diagnostico"); T.has(all(H), "Memória do Farol: 512 KB")
        for _, bad in ipairs({ 0 / 0, math.huge, -5, "x" }) do
            H.env.GetAddOnMemoryUsage = function() return bad end
            H.msgs = {}; H:slash("diagnostico"); T.has(all(H), "Memória do Farol: --")
        end
        H.env.UpdateAddOnMemoryUsage = function() error("blocked") end
        H.env.GetAddOnMemoryUsage = function() error("blocked") end
        H.msgs = {}; H:slash("diagnostico"); T.has(all(H), "Memória do Farol: --")
        local E = Mock.new({ locale = "enUS" }):login(); idle(E)
        E.env.GetAddOnMemoryUsage, E.env.UpdateAddOnMemoryUsage = nil, nil
        E.msgs = {}; E:slash("diagnostic"); T.has(E.strip(table.concat(E.msgs, "\n")), "Farol memory: -- · modules working now: 0")
    end },

    { "3.53 WoW Forever as it really answers: GetAddOnMemoryUsage exists, C_AddOns.GetAddOnMemoryUsage does not", function(T, Mock)
        local was = Mock.REAL
        Mock.REAL = true
        local ok, err = pcall(function()
            local H = Mock.new({ locale = "ptBR" }):login(); idle(H)
            T.eq(type(H.env.GetAddOnMemoryUsage), "function"); T.eq(H.env.C_AddOns and H.env.C_AddOns.GetAddOnMemoryUsage, nil)
            H.msgs = {}; H:slash("diagnostico"); T.has(all(H), "Memória do Farol: 1.5 MB")
        end)
        Mock.REAL = was
        if not ok then error(err, 0) end
    end },

    { "3.52 the helpers ignore bad input and only count awake frames once", function(T, Mock)
        local H = Mock.new():login(); idle(H)
        local f = H.env.CreateFrame("Frame")
        local fn = function() end
        H.ns.Wake(nil, fn); H.ns.Wake(f, nil); H.ns.Sleep(nil); H.ns.Sleep(f)
        T.eq(H.ns.Ticking(), 0)
        H.ns.Wake(f, fn); H.ns.Wake(f, fn); T.eq(H.ns.Ticking(), 1); T.eq(f._scripts.OnUpdate, fn)
        H.ns.Sleep(f); H.ns.Sleep(f); T.eq(H.ns.Ticking(), 0); T.eq(f._scripts.OnUpdate, nil)
    end },
}
