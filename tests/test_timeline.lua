-- Linha do tempo (3.38): um resumo por dia da conta (ouro, de onde veio, níveis, masmorras, missões), até 90 dias.
-- Timeline: one summary per day (account gold, where it came from, levels, dungeons, quests), up to 90 days.
-- Desligada até o jogador ligar; só números; validada ao carregar; nada é enviado.

local DAY = 86400
local DAY1 = os.time({ year = 2026, month = 11, day = 26, hour = 12 })
local function key(t) return tonumber(os.date("%Y%m%d", t)) end

local function money(H, delta) H.money = (H.money or 0) + delta; H:event("PLAYER_MONEY") end
local function xp(H, gain) H.xp.cur = H.xp.cur + gain; H:event("PLAYER_XP_UPDATE", "player") end
local function TL(H) return H.ns.Timeline end
local function day(H, t)
    for _, e in ipairs(H.env.FarolDB.timelineDays or {}) do if e.d == key(t) then return e end end
end
local function txt(H, k) local p = H.env.FarolTimeline.farolPanels["text:" .. k]; return p and H:text(p.fs) or nil end

-- Um dia de jogo: missão com recompensa, saque, compra no comerciante e correio.
local function play(H)
    xp(H, 300)
    H:event("LOOT_OPENED"); money(H, 250); H:event("LOOT_CLOSED")
    H:update(30); xp(H, 900); money(H, 1500); H:event("QUEST_TURNED_IN", 501, 900, 1500)
    H:event("MERCHANT_SHOW"); money(H, 4205); money(H, -4550); H:event("MERCHANT_CLOSED")
    H:update(30); money(H, 700)
    H:update(10)
end

local function setup(Mock, opts, extra)
    local H = Mock.new(opts or { locale = "ptBR" })
    H.money = 100000
    local saved = { items = { fps = true }, timeline = true, sources = true, hub = false }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:login(saved)
    TL(H).clock = function() return DAY1 end
    H.env.FarolDB.timelineDays = {} -- o login já anotou o dia de hoje pelo relógio de verdade
    H:event("PLAYER_ENTERING_WORLD", true, false); H:update(10)
    return H
end

return {
    { "off by default: nothing is saved, the window explains it and has the button", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H.money = 100000; H:login()
        T.eq(H.env.FarolDB.timeline, false, "new install: off")
        H:event("PLAYER_ENTERING_WORLD", true, false); H:update(30); money(H, 500); H:update(30)
        T.eq(#H.env.FarolDB.timelineDays, 0, "nothing recorded while off")
        local U = Mock.new({ locale = "ptBR" }); U:login({ items = { fps = true } })
        T.eq(U.env.FarolDB.timeline, false, "updating: off")
        H:slash("linha"); local w = H.env.FarolTimeline
        T.ok(w:IsShown()); T.has(H:text(w.offText), "Nada é gravado até você ligar")
        T.eq(H:text(w.toggle), "Ligar registro")
        H:click(w.toggle)
        T.eq(H.env.FarolDB.timeline, true); T.has(H.strip(table.concat(H.msgs, "\n")), "linha do tempo ligada")
        T.eq(#H.env.FarolDB.timelineDays, 1, "today starts right away")
        T.eq(H:text(w.toggle), "Desligar registro")
        H:slash("linha desligar"); T.eq(H.env.FarolDB.timeline, false)
        T.eq(#H.env.FarolDB.timelineDays, 1, "turning off keeps what was saved")
    end },

    { "a day adds up quests, loot, merchant and other; the next day starts its own entry", function(T, Mock)
        local H = setup(Mock)
        play(H)
        local d = day(H, DAY1)
        T.ok(d, "today's entry")
        T.eq(d.qg, 1500); T.eq(d.lg, 250); T.eq(d.sg, -345); T.eq(d.og, 700)
        T.eq(d.n, 1, "one quest"); T.eq(d.x, 1200, "XP of the day")
        T.eq(d.g, H.money, "account gold = this character (no others saved)")
        T.ok(d.p >= 60, "time played counted")
        -- dia seguinte: outra entrada; nível novo e masmorra
        TL(H).clock = function() return DAY1 + DAY end
        H:event("LOOT_OPENED"); money(H, 5000); H:event("LOOT_CLOSED"); H:update(10)
        H:event("PLAYER_LEVEL_UP", 27); TL(H).OnRun()
        local d2 = day(H, DAY1 + DAY)
        T.eq(d2.lg, 5000); T.eq(d2.u, 1); T.eq(d2.v, 27); T.eq(d2.r, 1)
        T.eq(day(H, DAY1).lg, 250, "yesterday unchanged")
        -- terceiro dia: só gastos (dia mais caro)
        TL(H).clock = function() return DAY1 + 2 * DAY end
        H:event("MERCHANT_SHOW"); money(H, -20000); H:event("MERCHANT_CLOSED"); H:update(10)
        local P = TL(H).Period(30)
        T.eq(P.played, 3); T.eq(P.total, 2105 + 5000 - 20000)
        T.eq(P.best.e.d, key(DAY1 + DAY), "best day"); T.eq(P.worst.e.d, key(DAY1 + 2 * DAY), "most expensive day")
        T.eq(P.u, 1); T.eq(P.r, 1); T.eq(P.q, 1)
        -- salvo e validado no próximo login
        local saved = H.env.FarolDB
        local R = Mock.new({ locale = "ptBR" }); R:login(saved)
        local kept = {}
        for _, e in ipairs(R.env.FarolDB.timelineDays) do kept[e.d] = e end
        T.ok(kept[key(DAY1)] and kept[key(DAY1 + 2 * DAY)], "the three days are back")
        T.eq(kept[key(DAY1 + DAY)].v, 27); T.eq(kept[key(DAY1)].qg, 1500)
    end },

    { "account gold adds your other characters; logout (gold 0 in the game) never lowers it", function(T, Mock)
        local H = setup(Mock)
        local _, realm = H.ns.CurrentCharacter()
        local db = H.ns.GetDB()
        db.chars[realm] = db.chars[realm] or {}
        db.chars[realm]["Outra"] = { gold = 50000, level = 10, t = os.time() }
        db.chars["Outro Reino"] = { Mais = { gold = 7, level = 5, t = os.time() } }
        H:update(10)
        local g = day(H, DAY1).g
        T.eq(g, H.money + 50007)
        H:event("PLAYER_LOGOUT")
        T.eq(day(H, DAY1).g, g, "the 0 gold at logout is not saved")
    end },

    { "window: numbers, 30/60/90 days, day tooltip, legend with and without the source split", function(T, Mock)
        local H = setup(Mock)
        play(H)
        TL(H).clock = function() return DAY1 + DAY end
        H:event("PLAYER_LEVEL_UP", 27); H:update(10)
        H:slash("linha")
        local w = H.env.FarolTimeline
        T.ok(w:IsShown())
        T.eq(txt(H, "s2.l"), "Nestes 30 dias")
        T.has(txt(H, "s2.v"), "+21s")
        T.eq(txt(H, "s3.s"), os.date("%d/%m", DAY1))
        T.eq(H:text(w.legend[1].fs), "missões"); T.eq(H:text(w.legend[6].fs), "número = nível novo")
        T.has(txt(H, "lv3.v"), "2 de 30")
        T.eq(txt(H, "lv1.v"), "1", "levels gained")
        -- o número do nível aparece em cima do dia
        local badges = {}
        for _, fs in ipairs(w.badges) do if fs:IsShown() then badges[#badges + 1] = H:text(fs) end end
        T.eq(badges[1], "27")
        -- detalhe do dia (o penúltimo da lista = ontem)
        H.env.GameTooltip.lines = {}
        w.cols[29]._scripts.OnEnter(w.cols[29])
        local tip = H.strip(table.concat(H.env.GameTooltip.lines, " / "))
        T.has(tip, "Missões = +15s"); T.has(tip, "Saques = +2s"); T.has(tip, "Saldo do dia = +21s")
        T.has(tip, "Ouro da conta no fim do dia"); T.has(tip, "1 missão")
        w.cols[1]._scripts.OnEnter(w.cols[1])
        T.has(H.strip(table.concat(H.env.GameTooltip.lines, " / ")), "não jogou")
        -- 90 dias
        H:click(H.env.FarolTimelineRange90); T.eq(txt(H, "s2.l"), "Nestes 90 dias")
        H:slash("linha 60"); T.eq(txt(H, "s2.l"), "Nestes 60 dias")
        -- sem a origem do XP e do ouro: barra de uma cor e o convite para ligar
        H:slash("origem off")
        TL(H).Refresh()
        T.eq(H:text(w.legend[1].fs), "ganho no dia"); T.eq(H:text(w.legend[2].fs), "gasto no dia")
        T.has(txt(H, "src.hint"), "Mostrar de onde vem o XP e o ouro")
        -- inglês
        H:slash("idioma en"); TL(H).Refresh()
        T.eq(txt(H, "s2.l"), "In these 60 days"); T.eq(H:text(w.legend[1].fs), "earned")
        T.eq(TL(H).DateText(DAY1), "Nov 26")
    end },

    { "session reset and a clock that goes back never subtract or break anything", function(T, Mock)
        local H = setup(Mock)
        play(H)
        local before = day(H, DAY1).qg
        H:slash("sessao zerar"); H:update(10); H:update(10)
        T.eq(day(H, DAY1).qg, before, "reset does not subtract")
        money(H, 300); H:update(10)
        T.eq(day(H, DAY1).og, 1000, "counting goes on after the reset")
        TL(H).clock = function() return DAY1 - 5 * DAY end
        H:update(10)
        local list = H.env.FarolDB.timelineDays
        for i = 2, #list do T.ok(list[i - 1].d < list[i].d, "kept in order") end
    end },

    { "tampered saved data: at most 90 valid days, in order, one per date", function(T, Mock)
        local junk = {}
        for i = 1, 400 do
            junk[#junk + 1] = { d = 20260000 + (i % 12 + 1) * 100 + (i % 28 + 1), qg = i, lg = -5, sg = 0 / 0, og = math.huge,
                x = -1, n = "x", r = 1e20, u = 3, v = 999, p = 1e9, g = -50 }
        end
        for _, bad in ipairs({ { d = 20261340 }, { d = 20261100 }, { d = "20261101" }, { d = 0 / 0 }, "lixo", 5, { d = 1e15 } }) do
            junk[#junk + 1] = bad
        end
        local H = Mock.new({ locale = "ptBR" }); H:login({ items = { fps = true }, timelineDays = junk })
        local list = H.env.FarolDB.timelineDays
        T.ok(#list <= 90 and #list > 0, "at most 90 days")
        for i, e in ipairs(list) do
            if i > 1 then T.ok(list[i - 1].d < e.d, "in order, no repeated date") end
            T.ok(e.lg >= 0 and e.sg == 0 and e.og == 0 and e.x == 0 and e.n == 0 and e.r == 0)
            T.eq(e.v, nil); T.eq(e.p, 0); T.eq(e.g, nil)
        end
        for _, bad in ipairs({ "x", 5, true, { {} } }) do
            local B = Mock.new(); B:login({ items = { fps = true }, timelineDays = bad })
            T.eq(type(B.env.FarolDB.timelineDays), "table")
        end
        T.eq(#H.ns.Timeline.Sanitize(nil), 0)
    end },

    { "clear asks first; the hub, Getting started, Tools tab and English command", function(T, Mock)
        local H = setup(Mock, nil, { hub = true, startPending = false })
        play(H)
        TL(H).clock = function() return DAY1 + DAY end; H:update(10)
        H:slash("linha")
        local w = H.env.FarolTimeline
        T.ok(w.farolDocked, "opens inside the hub"); T.ok(H.env.FarolHubNavtimeline.mark:IsShown())
        H:click(w.clear); T.has(H:text(w.clear), "Apagar 2 dias?"); T.eq(#H.env.FarolDB.timelineDays, 2)
        H:click(w.clear); T.has(H:lastMsg(), "linha do tempo apagada")
        T.eq(#H.env.FarolDB.timelineDays, 1, "only today, started again")
        -- Primeiros passos tem a função
        H.ns.Hub.Select("start")
        local found
        for _, r in ipairs(H.env.FarolHub.pages.start.rows) do if r.f.id == "timeline" then found = r end end
        T.ok(found); T.eq(H:text(found.name), "Linha do tempo")
        H:click(found.button); T.eq(H.env.FarolDB.timeline, false)
        -- Ferramentas: botão no fim
        local E = Mock.new({ locale = "enUS" }); E:login({ items = { fps = true }, hub = false })
        E:slash("menu")
        local tools = E.env.FarolOptions.controls.tools
        T.eq(E:text(tools[#tools - 4]), "Timeline...")
        E:click(tools[#tools - 4]); T.ok(E.env.FarolTimeline:IsShown())
        E:slash("timeline on"); T.eq(E.env.FarolDB.timeline, true)
        E:slash("timeline banana"); T.has(E:lastMsg(), "usage: /farol timeline")
    end },

    { "adversarial: failing game reads, odd values and clicks out of order never break it", function(T, Mock)
        local H = setup(Mock)
        T.ok(pcall(TL(H).Refresh)); T.ok(pcall(TL(H).OnRun)); T.ok(pcall(TL(H).OnLevel, "x")); T.ok(pcall(TL(H).OnLevel, 0 / 0))
        H.ns.Sources.Snapshot = function() error("boom") end
        H:update(10); T.ok(day(H, DAY1), "still records the day")
        H.ns.Sources.Snapshot = function() return { qx = 0 / 0 } end
        H:update(10)
        TL(H).clock = function() error("clock") end
        H:update(10)
        TL(H).clock = function() return 1e30 end
        H:update(10)
        TL(H).clock = function() return DAY1 end
        H.money = 0 / 0; H:event("PLAYER_MONEY"); H:update(10)
        H:slash("linha"); H:click(H.env.FarolTimelineRange90); H:click(H.env.FarolTimelineRange30)
        T.ok(H.env.FarolTimeline:IsShown())
        for _, e in ipairs(H.env.FarolDB.timelineDays) do
            for k, v in pairs(e) do if type(v) == "number" then T.ok(v == v and v > -math.huge and v < math.huge, k) end end
        end
        -- ligar e desligar várias vezes
        for _ = 1, 3 do H:click(H.env.FarolTimelineToggle) end
        T.eq(H.env.FarolDB.timeline, false)
        -- valores salvos estranhos no dia de hoje também não quebram a janela
        H.env.FarolDB.timelineDays = { { d = key(DAY1), qg = 0, lg = 0, sg = 0, og = 0, x = 0, n = 0, r = 0, u = 0, p = 0 } }
        H:slash("linha ligar"); T.ok(pcall(TL(H).Refresh))
    end },
}
