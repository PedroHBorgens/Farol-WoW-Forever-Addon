-- 3.80.2: defeitos vistos no vídeo do dono. O jogo pode responder 0 de ouro por um instante na tela de carregamento: a
-- carteira inteira virava ganho/gasto nas masmorras, na sessão e na linha do tempo.
-- 3.80.2: the game may answer 0 gold for a moment on loading screens; the whole wallet became a gain/loss.

local WALLET = 227300

local function setup(Mock, extra, char)
    local H = Mock.new({ locale = "ptBR" })
    H.money = WALLET
    H.instanceName = "Ember Depths"
    H.env.GetInstanceInfo = function() return H.instanceName, H.instanceType end
    H.clockNow = 1800000000
    H.env.time = function(t) if t then return os.time(t) end return H.clockNow end
    local saved = { items = { fps = true, gold = true }, timeline = true, sources = true, hub = false }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:login(saved, char)
    return H
end
local function tick(H, n) for _ = 1, n do H.clockNow = H.clockNow + 1; H:update(1) end end
local function go(H, kind, zero) -- troca de zona; zero = o jogo responde 0 durante o carregamento
    local wallet = H.money
    if zero then H.money = 0 end
    H.instanceType = kind; H:event("PLAYER_ENTERING_WORLD")
    H.money = wallet
end
local function net(H) local d = H.ns.Timeline.Days(); return H.ns.Timeline.Net(d[#d]) end
local function runs(H) return H.env.FarolCharDB.runs.list end

return {
    { "a 0 on the loading screen never becomes a gain or a loss (runs, session, timeline)", function(T, Mock)
        local H = setup(Mock); tick(H, 15)
        go(H, "party", true); tick(H, 100); H.money = H.money + 500; H:event("PLAYER_MONEY"); tick(H, 20)
        go(H, nil, true); tick(H, 12)
        go(H, "party"); tick(H, 100); go(H, nil, true); H:event("PLAYER_LOGOUT")
        T.eq(#runs(H), 2); T.eq(runs(H)[1].g + runs(H)[2].g, 500) -- a mais recente primeiro
        T.eq(net(H), 500); T.eq(H.ns.Money(), WALLET + 500)
        local days = H.ns.Timeline.Days(); T.eq(days[#days].g, WALLET + 500)
        H.msgs = {}; H:slash("diagnostico")
        T.has(H.strip(table.concat(H.msgs, "\n")), "Ouro 0 ignorado em telas de carregamento nesta sessão: 3")
    end },

    { "a real 0 is accepted after 5 seconds in a row; the wait restarts on each loading screen", function(T, Mock)
        local H = setup(Mock); tick(H, 10)
        H.money = 0; H:event("PLAYER_MONEY")
        T.eq(H.ns.Money(), WALLET, "held at first"); tick(H, 3); T.eq(H.ns.Money(), WALLET)
        H:event("PLAYER_ENTERING_WORLD"); tick(H, 3); T.eq(H.ns.Money(), WALLET, "restarted")
        tick(H, 4); T.eq(H.ns.Money(), 0, "spent everything")
        H:event("PLAYER_ENTERING_WORLD"); T.eq(H.ns.Money(), 0, "0 after 0 is not held")
        H.money = 700; H:event("PLAYER_MONEY"); T.eq(H.ns.Money(), 700)
    end },

    { "0 at login with gold saved: the session waits for the first real reading", function(T, Mock)
        local H = setup(Mock); tick(H, 12); H:event("PLAYER_LOGOUT")
        local db = H.env.FarolDB
        local B = Mock.new({ locale = "ptBR" }); B.money = 0
        B:login(db, H.env.FarolCharDB)
        T.eq(B.ns.Money(), nil, "nothing read yet"); T.ok(pcall(B.update, B, 1))
        B.money = WALLET; B:update(1); B:update(1)
        T.eq(B.ns.GetSessionMoney(), 0); T.eq(B.ns.Sources.Snapshot().og, 0)
        B.money = WALLET + 90; B:event("PLAYER_MONEY"); T.eq(B.ns.GetSessionMoney(), 90)
        -- personagem novo, sem ouro de verdade: 0 vale na hora
        local N = Mock.new(); N.money = 0; N:login(); T.eq(N.ns.Money(), 0)
    end },

    { "adversarial: failing clock, NaN, negative and blocked readings never break it", function(T, Mock)
        local H = setup(Mock); tick(H, 3)
        local real = H.env.GetTime
        for _, bad in ipairs({ function() error("x") end, function() return 0 / 0 end, function() return "a" end }) do
            H.env.GetTime = bad; H.money = 0; T.eq(H.ns.Money(), WALLET)
        end
        H.env.GetTime = real
        for _, bad in ipairs({ 0 / 0, -1, math.huge, "x" }) do H.money = bad; T.ok(pcall(H.ns.Money)); tick(H, 1) end
        H.money = WALLET; T.eq(H.ns.Money(), WALLET)
    end },

    { "timeline chart: gains and spending share one scale", function(T, Mock)
        local function key(t) return tonumber(os.date("%Y%m%d", t)) end
        local function day(t, og) return { d = key(t), g = 1, qg = 0, lg = 0, sg = 0, og = og, x = 0, n = 0, r = 0, u = 0, p = 60 } end
        local now = 1800000000
        local H = setup(Mock, { timelineDays = { day(now - 86400 * 3, 60000), day(now - 86400 * 2, -380000) } })
        H:slash("linha")
        local tall, seen = {}, 0
        for _, col in ipairs(H.env.FarolTimeline.cols) do
            for _, tex in pairs(col.parts) do
                if col:IsShown() and tex:IsShown() then seen = seen + 1; tall[#tall + 1] = tex:GetHeight() end
            end
        end
        table.sort(tall)
        T.eq(seen, 2); T.ok(tall[2] / tall[1] > 5 and tall[2] / tall[1] < 7.5, "-38g is about 6x +6g: " .. tall[1] .. "/" .. tall[2])
        T.ok(tall[1] + tall[2] <= 127, "fits the chart")
    end },

    { "search rows always have a real icon path; no missing-glyph symbols in the texts", function(T, Mock)
        local H = setup(Mock, { hub = true, startPending = false })
        for _, q in ipairs({ "bolsas", "aviso", "ouro", "resumo", "recorde" }) do
            for _, card in ipairs(H.ns.Search.Find and H.ns.Search.Find(q) or {}) do
                for _, e in ipairs(card.items or card) do
                    if e.icon then T.has(e.icon, "Interface\\", e.text) end
                end
            end
        end
        H:slash("central"); local box = H.env.FarolHubSearch
        box:SetText("bolsas"); box._scripts.OnTextChanged(box, true); H:update(1)
        local n = 0
        for name, row in pairs(H.env) do
            if type(name) == "string" and name:find("^FarolSearch") and type(row) == "table" and row.icon and row.entry and row:IsShown() then
                n = n + 1; T.has(row.icon._texture, "Interface\\"); T.hasnt(row.icon._texture, "QuestionMark")
            end
        end
        T.ok(n > 0, "rows found")
        for _, lang in ipairs({ "pt", "en" }) do
            for k, text in pairs(H.ns.STRINGS[lang]) do
                for _, g in ipairs({ "▲", "▼", "✓" }) do T.hasnt(text, g, k) end
            end
        end
        for _, f in ipairs({ "Combat", "Start", "Warnings", "Notes" }) do
            local file = assert(io.open("Farol/" .. f .. ".lua")); local s = file:read("*a"); file:close()
            for _, g in ipairs({ "▲", "▼", "INV_Misc_Trophy" }) do T.hasnt(s, g, f) end
        end
    end },

    { "home: rested XP goes up to 150%; the hearthstone place is never cut", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H.bind = "Vila do Farol Grande"
        H.env.GetXPExhaustion = function() return H.xp.max * 1.5 end
        H:login({ items = { fps = true }, hub = true, startPending = false }); H:event("PLAYER_ENTERING_WORLD", true, false)
        H:slash("central"); H:update(1)
        local found = {}
        local function walk(f, depth)
            if type(f) ~= "table" or depth > 8 then return end
            for _, fs in ipairs(f._fontStrings or {}) do local t = H:text(fs); if t then found[#found + 1] = t end end
            for _, c in ipairs({ f:GetChildren() }) do walk(c, depth + 1) end
        end
        walk(H.env.FarolHub, 0); found = table.concat(found, "\n")
        T.has(found, "descansado +150%"); T.has(found, "Vila do Farol Grande")
    end },

    { "where: names up to 80 letters; names cut at 40 by older versions heal; the place always shows", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" })
        local long = "Compêndio Ilustrado de Tecidos de Especialista"
        H.items[7101] = { long, 1, 10 }
        H.equipped = { [15] = 7101 }
        H:login({ items = { fps = true }, hub = false, whereNames = { [7101] = { n = string.sub(long, 1, 41), q = 1, t = 5 } } })
        H:event("PLAYER_ENTERING_WORLD", true, false); H:update(3)
        T.eq(H.ns.Where.NameOf(7101), long)
        H:slash("onde"); H.env.FarolWhereSearch:SetText("ilustrado"); H.env.FarolWhereSearch._scripts.OnTextChanged(H.env.FarolWhereSearch)
        T.has(H:text(H.env.FarolWhereRow1.info), "vestido")
    end },
}
