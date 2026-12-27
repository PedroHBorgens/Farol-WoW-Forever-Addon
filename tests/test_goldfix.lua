-- 3.80.3: um dia da linha do tempo que não bate com o saldo da conta (versões até a 3.80.1 podiam anotar a carteira
-- inteira como gasto). O Farol mostra os dois valores; só o clique do jogador corrige.
-- A timeline day that does not match the account balance: shown to the player, changed only by their click.

local DAY = 86400
local T0 = os.time({ year = 2026, month = 12, day = 27, hour = 12 })
local function key(t) return tonumber(os.date("%Y%m%d", t)) end
local D25, D26, D27 = key(T0 - 2 * DAY), key(T0 - DAY), key(T0)

local function entry(d, g, og, more)
    local e = { d = d, g = g, qg = 0, lg = 0, sg = 0, og = og, x = 100, n = 1, r = 1, u = 0, p = 600 }
    for k, v in pairs(more or {}) do e[k] = v end
    return e
end
-- 26/12: 38g 43s no fim; 27/12: anotado -38g 43s, pelo saldo +62s
local function bugDays()
    return { entry(D25, 380000, 0), entry(D26, 384300, 4300), entry(D27, 390500, -390500, { lg = 6200 }) }
end

local function setup(Mock, days, extra, opts)
    local H = Mock.new(opts or { locale = "ptBR" })
    H.money = 390500
    local saved = { items = { fps = true }, timeline = false, sources = true, hub = false }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:login(saved)
    local TL = H.ns.Timeline
    TL.clock = function() return T0 end
    if H.ns.Records then H.ns.Records.clock = TL.clock end
    H.env.FarolDB.timeline = true
    H.env.FarolDB.timelineDays = days or bugDays()
    return H, TL
end
local function day(H, d) for _, e in ipairs(H.env.FarolDB.timelineDays) do if e.d == d then return e end end end
local function txt(H, k) local p = H.env.FarolTimeline.farolPanels["text:" .. k]; return p and p.fs:IsShown() and H.strip(H:text(p.fs)) or nil end

return {
    { "the notice shows both numbers; Fix asks first, changes only Other, and Undo gives it back", function(T, Mock)
        local H, TL = setup(Mock)
        H:slash("linha")
        local fix, skip, undo = H.env.FarolTimelineFix, H.env.FarolTimelineSkip, H.env.FarolTimelineUndo
        T.ok(fix:IsShown() and skip:IsShown()); T.ok(not undo:IsShown(), "nothing to undo yet")
        T.has(txt(H, "fix.t"), "27/12"); T.has(txt(H, "fix.t"), "não bate com o saldo")
        T.has(txt(H, "fix.v"), "38g 43s"); T.has(txt(H, "fix.v"), "62s")
        H:click(fix)
        T.eq(day(H, D27).og, -390500, "the 1st click only asks"); T.eq(H:text(fix), "Corrigir mesmo?")
        H:update(10)
        H:click(fix); T.eq(day(H, D27).og, -390500, "more than 5 s later it asks again")
        H:click(fix)
        local e = day(H, D27)
        T.eq(TL.Net(e), 6200, "the day is now the balance difference"); T.eq(e.og, 0)
        T.eq(e.lg, 6200, "loot unchanged"); T.eq(e.x, 100); T.eq(e.g, 390500)
        T.eq(day(H, D26).og, 4300, "other days unchanged"); T.eq(TL.Mismatch(), nil)
        T.ok(not fix:IsShown() and undo:IsShown()); T.has(txt(H, "fix.t"), "corrigido")
        H:click(undo)
        T.eq(day(H, D27).og, -390500); T.ok(fix:IsShown() and not undo:IsShown())
    end },

    { "Ignore stays ignored after a reload (validated), and can be undone", function(T, Mock)
        local H, TL = setup(Mock)
        H:slash("linha"); H:click(H.env.FarolTimelineSkip)
        T.eq(day(H, D27).k, true); T.eq(day(H, D27).og, -390500, "the value stays"); T.eq(TL.Mismatch(), nil)
        T.eq(TL.Sanitize(H.env.FarolDB.timelineDays)[3].k, true, "saved")
        for _, bad in ipairs({ 1, "true", 0 / 0, {} }) do
            T.eq(TL.Sanitize({ entry(D27, 1, 0, { k = bad }) })[1].k, nil, "only true is accepted")
        end
        H:click(H.env.FarolTimelineUndo)
        T.eq(day(H, D27).k, nil); T.ok(TL.Mismatch(), "asks again")
    end },

    { "no notice: matching days, small differences, no earlier day, or a character added or forgotten", function(T, Mock)
        local H, TL = setup(Mock, { entry(D26, 384300, 0), entry(D27, 390500, 6200) })
        T.eq(TL.Mismatch(), nil, "matches")
        H:slash("linha"); T.ok(not H.env.FarolTimelineFix:IsShown()); T.eq(txt(H, "fix.t"), nil)
        T.eq(H.env.FarolTimeline:GetHeight(), 566, "window as always")
        local function none(days, why) H.env.FarolDB.timelineDays = days; T.eq(TL.Mismatch(), nil, why) end
        none({ entry(D26, 384300, 0), entry(D27, 390500, -3000) }, "less than 1 gold")
        none({ entry(D27, 390500, -390500) }, "no earlier day to compare")
        none({ { d = D26, og = 0 }, entry(D27, 390500, -390500) }, "earlier day without the balance")
        none({ entry(D26, 384300, 0), entry(D27, 9000000, 6200) }, "a character with gold was added")
        none({ entry(D26, 9000000, 0), entry(D27, 390500, -100) }, "a character was forgotten")
        none({ entry(D27, 384300, 0), entry(D26, 390500, -390500) }, "days out of order (clock changed)")
        none({}, "empty")
        H.env.FarolDB.timelineDays = bugDays(); H.env.FarolDB.timeline = false
        T.eq(TL.Mismatch(), nil, "timeline off")
    end },

    { "a wrong day in the list, stale clicks and clearing never touch another day", function(T, Mock)
        local H, TL = setup(Mock)
        for _, bad in ipairs({ D26, 0, "x", 0 / 0 }) do T.eq(TL.Fix(bad), false); T.eq(TL.IgnoreFix(bad), false) end
        T.eq(TL.Fix(nil), false); T.eq(TL.UndoFix(), false, "nothing to undo")
        T.eq(day(H, D27).og, -390500); T.eq(day(H, D26).og, 4300)
        T.eq(TL.Fix(D27), true); T.eq(TL.Fix(D27), false, "only once")
        TL.Clear(); T.eq(TL.UndoFix(), false, "cleared: no undo")
    end },

    { "today keeps counting after the fix, and Undo keeps what came later", function(T, Mock)
        local H, TL = setup(Mock)
        H:event("PLAYER_ENTERING_WORLD", false, true); H:update(10)
        T.eq(TL.Fix(D27), true)
        H.money = H.money + 700; H:event("PLAYER_MONEY"); H:update(10)
        T.eq(day(H, D27).og, 700); T.eq(TL.Mismatch(), nil)
        TL.UndoFix(); T.eq(day(H, D27).og, -390500 + 700)
    end },

    { "the week and the daily gold record follow the fix", function(T, Mock)
        local days = { entry(D25, 380000, 20000), entry(D26, 384300, 384300), entry(D27, 390500, 6200) }
        local H, TL = setup(Mock, days, { recordLog = false })
        H.env.FarolDB.recordLog = true; H.ns.Records.Seed()
        local rec = function() return H.env.FarolDB.records.dayGold end
        T.eq(rec().v, 384300, "false gain is the record"); T.eq(rec().d, D26)
        local before = TL.Week().gold
        T.eq(TL.Fix(D26), true)
        T.eq(TL.Week().gold, before - 380000, "the week is counted again")
        T.eq(rec().v, 20000, "the best of the other days"); T.eq(rec().d, D25)
        TL.UndoFix()
        T.eq(rec().v, 384300); T.eq(rec().d, D26); T.eq(TL.Week().gold, before)
    end },

    { "gold not read yet: the account gold uses the saved value of this character", function(T, Mock)
        local H, TL = setup(Mock, { entry(D26, 384300, 0) })
        local real = H.ns.Money
        local name, realm = H.ns.CurrentCharacter()
        H.env.FarolDB.chars = { [realm] = { [name] = { gold = 390500, level = 20, t = T0 }, Outro = { gold = 1000, level = 5, t = T0 } } }
        H.ns.Money = function() return nil end
        TL.Sample(); T.eq(day(H, D27).g, 391500, "nobody left out")
        H.ns.Money = real
    end },

    { "English, and the hub: the strip appears in both looks", function(T, Mock)
        local H = setup(Mock, nil, { hub = true, hubNew = false, startPending = false }, { locale = "enUS" })
        H.ns.Hub.Select("timeline"); H.ns.Hub.Open("timeline")
        T.ok(H.env.FarolTimelineFix:IsShown()); T.has(txt(H, "fix.t"), "does not match")
        H.ns.Hub.SetLook(true); T.ok(H.env.FarolTimelineFix:IsShown())
        H:click(H.env.FarolTimelineFix); H:click(H.env.FarolTimelineFix)
        T.eq(day(H, D27).og, 0); T.has(txt(H, "fix.t"), "fixed")
    end },
}
