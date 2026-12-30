-- Resumo da semana (3.61): cartão "Sua semana" na Início da Central e /farol semana no chat, com os últimos 7 dias
-- da linha do tempo (ouro ganho, comparação com os 7 dias de antes, XP, níveis, missões, masmorras, tempo jogado,
-- melhor dia ou a reputação que mais subiu). Desligado até o jogador ligar; nada novo é salvo além da opção.
-- Week summary (3.61): "Your week" card on Home and /farol week in chat, from the timeline's last 7 days. Off by
-- default; nothing new is saved but the option.

local DAY = 86400
local NOW = os.time({ year = 2026, month = 12, day = 9, hour = 12 }) -- quarta-feira
local function key(t) return tonumber(os.date("%Y%m%d", t)) end
local function chat(H) return H.strip(table.concat(H.msgs, "\n")) end

-- Dias da linha do tempo: i = quantos dias atrás (0 = hoje).
local function Day(i, net, extra)
    local e = { d = key(NOW - i * DAY), g = 500000, qg = net, lg = 0, sg = 0, og = 0, x = 0, n = 0, r = 0, u = 0, p = 0 }
    for k, v in pairs(extra or {}) do e[k] = v end
    return e
end
local function Days()
    return {
        Day(12, 20000), Day(10, 10000), -- semana anterior: 3g
        Day(6, 15000, { x = 20000, n = 4, r = 1, p = 3600 }),
        Day(4, 50000, { x = 30000, n = 6, r = 2, u = 1, v = 31, p = 5400 }), -- sábado: melhor dia (+5g)
        Day(1, -5000, { x = 1200, n = 1, p = 1200 }),
        Day(0, 2000, { x = 500, n = 1, p = 600, u = 1, v = 32 }),
    }
end

local function setup(Mock, opts, extra)
    local H = Mock.new(opts or { locale = "ptBR" })
    -- 3.70: cartões vazios inteiros, para a grade da Início ficar como antes (o fino tem o próprio teste)
    local saved = { newsSeen = 1e6, items = { fps = true }, timeline = true, hub = true, hubNew = true, startPending = false, homeFull = true }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:login(saved)
    H.ns.Timeline.clock = function() return NOW end
    H.env.FarolDB.timelineDays = Days()
    return H
end
local function home(H) return H.env.FarolHub and H.env.FarolHub.pages.home end
local function rowsOf(card)
    local out = {}
    for _, r in ipairs(card.rows) do
        if r.left:IsShown() then out[#out + 1] = r end
    end
    return out
end
local function line(H, card, label)
    local rows = rowsOf(card)
    for i, r in ipairs(rows) do
        if H:text(r.left) == label then
            local value = H.strip(H:text(r.right))
            -- 3.63: valor comprido vai para a linha de baixo (wrap)
            if value == "" and rows[i + 1] and H:text(rows[i + 1].left) == "" then value = H.strip(H:text(rows[i + 1].right)) end
            return value
        end
    end
end

return {
    { "3.61 off by default: new install and update; no card on Home; the chat explains what is needed", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ hub = true, hubNew = true, startPending = false })
        T.eq(H.env.FarolDB.weekCard, false, "new install: off")
        local U = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true, hubNew = true })
        T.eq(U.env.FarolDB.weekCard, false, "updating: off")
        H:slash("central"); H:update(1)
        T.ok(not home(H).week:IsShown(), "no card while off")
        T.eq(H.ns.Hub.HomeCount(), 7, "the 6 cards and Characters")
        H.msgs = {}; H:slash("semana")
        T.has(chat(H), "Ligue a Linha do tempo para ver a semana.")
        T.eq(#H.env.FarolDB.timelineDays, 0, "asking never records anything")
        H:slash("semana xyz"); T.has(chat(H), "uso: /farol semana")
    end },

    { "3.61 the week math: last 7 days against the 7 before, levels, quests, dungeons, time and the best day", function(T, Mock)
        local H = setup(Mock)
        local W = H.ns.Timeline.Week()
        T.eq(W.gold, 62000); T.eq(W.prev, 30000); T.eq(W.played, 4); T.eq(W.prevPlayed, 2)
        T.eq(W.x, 51700); T.eq(W.u, 2); T.eq(W.n, 12); T.eq(W.r, 3); T.eq(W.p, 10800)
        T.eq(W.best.net, 50000)
        H.msgs = {}; H:slash("semana")
        local text = chat(H)
        T.has(text, "Sua semana (últimos 7 dias):")
        T.has(text, "Ouro ganho: +6g 20s")
        T.has(text, "Semana anterior: 3g 20s a mais")
        T.has(text, "XP: 51.7k · 2 níveis")
        T.has(text, "Missões · masmorras: 12 · 3")
        T.has(text, "Tempo jogado: 3h 00m em 4 dias")
        T.has(text, "Melhor dia: sábado +5g 0s")
        -- semana mais fraca, sem a anterior, sem níveis e um só dia
        H.env.FarolDB.timelineDays = { Day(20, 90000), Day(9, 90000), Day(2, 1000, { x = 10, p = 60 }) }
        H.ns.Timeline.WeekTouch()
        H.msgs = {}; H:slash("semana")
        text = chat(H)
        T.has(text, "Semana anterior: 8g 90s a menos")
        T.has(text, "XP: 10\n"); T.has(text, "em 1 dia")
        H.env.FarolDB.timelineDays = { Day(3, 100) }; H.ns.Timeline.WeekTouch()
        H.msgs = {}; H:slash("semana"); T.has(chat(H), "Semana anterior: sem dados")
        H.env.FarolDB.timelineDays = { Day(9, 100) }; H.ns.Timeline.WeekTouch()
        H.msgs = {}; H:slash("semana"); T.has(chat(H), "Nenhum dia anotado nestes 7 dias.")
    end },

    { "3.61 turning it on (Getting started, command) shows the card on Home and turns the timeline on", function(T, Mock)
        -- Personagens escondido: a semana fica sozinha na última linha, larga (os valores ao lado dos rótulos)
        local H = setup(Mock, nil, { timeline = false, homeCards = { hide = { chars = true } } })
        H:slash("central"); H:update(1)
        H.msgs = {}; H:slash("semana ligar")
        T.eq(H.env.FarolDB.weekCard, true); T.eq(H.env.FarolDB.timeline, true, "the card needs the timeline: turned on")
        T.has(chat(H), "resumo da semana ligado"); T.has(chat(H), "linha do tempo ligada")
        H.env.FarolDB.timelineDays = Days(); H.ns.Timeline.WeekTouch()
        H.ns.Hub.Refresh(); H:update(1)
        local card = home(H).week
        T.ok(card:IsShown(), "the card is on Home")
        T.eq(H:text(card.title), "Sua semana"); T.eq(H:text(card.sub), "últimos 7 dias")
        T.eq(line(H, card, "Ouro ganho"), "+6g 20s")
        T.eq(line(H, card, "Missões · masmorras"), "12 · 3")
        T.eq(line(H, card, "Melhor dia"), "sábado +5g 0s")
        H:click(card); T.ok(H.env.FarolTimeline:IsShown(), "clicking opens the Timeline")
        H.ns.Hub.Select("home")
        H:slash("semana desligar"); T.eq(H.env.FarolDB.weekCard, false); T.eq(H.env.FarolDB.timeline, true, "the timeline stays on")
        H:update(1); T.ok(not card:IsShown(), "the card leaves Home")
        -- Primeiros passos
        local row
        H.ns.Hub.Select("start"); H:update(1)
        for _, r in ipairs(H.env.FarolHub.pages.start.rows) do if r.f.id == "week" then row = r end end
        T.ok(row, "Getting started has the switch"); T.eq(row.button.farolOn, false)
        H:click(row.button); T.eq(H.env.FarolDB.weekCard, true); T.eq(row.button.farolOn, true)
    end },

    { "3.61 modern hub: the card joins the grid (2, 3 or 4 columns) and the hub grows to fit it", function(T, Mock)
        local H = setup(Mock, nil, { weekCard = true, hubW = 1300, hubH = 800 })
        H:slash("central"); H:update(1)
        local page = home(H)
        T.ok(page.week:IsShown())
        local x, y, y6 = page.week._x, page.week._y, page.cards[6]._y
        T.eq(page.week:GetHeight(), 142)
        T.ok(y <= y6 and y < -(116 + 142), "the card comes after the 6")
        T.ok(x + page.week:GetWidth() <= page:GetWidth() + 1, "inside the page")
        T.ok(page.chars._x > x and page.chars._y == y, "3.71: Characters comes after it, in the same grid")
        local Hub = H.ns.Hub
        T.eq(Hub.HomeCount(), 8)
        T.eq(Hub.HomeNeed(2), 154 + 10 + 4 * 152 - 10, "2 columns: 4 full rows")
        H.env.FarolDB.homeCards.hide.week = true
        T.eq(Hub.HomeNeed(2), 154 + 10 + 3 * 152 + 100, "Characters alone on the last row: a shorter row")
        H.env.FarolDB.homeCards.hide.week = nil
        H.env.FarolDB.hubW = 700; Hub.ApplySize(); H:update(1)
        local _, h = Hub.Size()
        T.ok(h >= Hub.HomeNeed(2) + 144, "the hub is never shorter than Home needs")
        H:slash("semana desligar"); H:update(1)
        T.eq(Hub.HomeCount(), 7); T.ok(not page.week:IsShown())
    end },

    { "3.61 classic hub: the card joins the only grid, beside Characters; separate windows only have the chat", function(T, Mock)
        local H = setup(Mock, nil, { weekCard = true, hubNew = false })
        H:slash("central"); H:update(1)
        local page = home(H)
        T.ok(page.week:IsShown())
        T.eq(page.week:GetHeight(), 135, "3.71: a full card in the only grid"); T.eq(page.chars:GetHeight(), 135)
        T.ok(page.chars:GetWidth() < 400, "Characters shares the last row")
        T.eq(#rowsOf(page.week), 6, "every row fits")
        T.ok(page.week._y > -402.5 and page.week._y - 135 >= -538, "inside the data area")
        H:slash("semana desligar"); H:update(1)
        T.ok(not page.week:IsShown()); T.ok(page.chars:GetWidth() > 700, "Characters back to the whole strip")
        local S = setup(Mock, nil, { weekCard = true, hub = false })
        S.msgs = {}; S:slash("semana"); T.has(chat(S), "Ouro ganho: +6g 20s")
    end },

    { "3.61 the reputation that rose the most (only with the reputation log on); its name is never saved", function(T, Mock)
        local H = setup(Mock, nil, { weekCard = true, repLog = true, homeCards = { hide = { chars = true } } })
        H.ns.Reputation.clock = function() return NOW end
        H.env.FarolCharDB.rep.d = {} -- o login já anotou o dia de hoje pelo relógio de verdade
        H.factions = { { name = "Guarda do Vale", reaction = 5, min = 3000, max = 9000, value = 4000, id = 72 } }
        H:event("UPDATE_FACTION"); H:update(6)
        H.factions[1].value = 5250; H:event("UPDATE_FACTION"); H:update(6)
        H.ns.Timeline.WeekTouch()
        H.msgs = {}; H:slash("semana")
        T.has(chat(H), "Reputação que mais subiu: Guarda do Vale +1.2k rep")
        H:slash("central"); H:update(1)
        local found
        for _, r in ipairs(rowsOf(home(H).week)) do if H:text(r.left) == "Guarda do Vale" then found = r end end
        T.ok(found, "the card shows it in place of the best day")
        for _, e in ipairs(H.env.FarolDB.timelineDays) do
            for k, v in pairs(e) do T.ok(type(v) == "number", "only numbers in the days: " .. k) end
        end
    end },

    { "3.61 kept between seconds: Home asks every second, the math runs again only when a day changes", function(T, Mock)
        local H = setup(Mock, nil, { weekCard = true })
        H:slash("central"); H:update(1)
        local TL = H.ns.Timeline
        local first = TL.Week()
        H:update(5); T.ok(TL.Week() == first, "same result while nothing changes")
        local today = H.env.FarolDB.timelineDays[#H.env.FarolDB.timelineDays]
        today.qg = today.qg + 10000
        local again = TL.Week()
        T.ok(again ~= first, "today's numbers changed: counted again"); T.eq(again.gold, 72000)
        TL.clock = function() return NOW + DAY end
        T.ok(TL.Week() ~= again, "another day: counted again")
    end },

    { "3.61 English, and bad saved days or failing reads never break the card or the chat", function(T, Mock)
        local H = setup(Mock, { locale = "enUS" }, { weekCard = true, repLog = true })
        H.msgs = {}; H:slash("week")
        local text = chat(H)
        T.has(text, "Your week (last 7 days):"); T.has(text, "Gold earned: +6g 20s"); T.has(text, "3g 20s more")
        T.has(text, "Best day: Saturday +5g 0s"); T.has(text, "3h 00m over 4 days")
        H:slash("week off"); T.eq(H.env.FarolDB.weekCard, false); T.has(chat(H), "week summary off")
        H:slash("week on")
        -- dados adulterados: passam pelo Sanitize da linha do tempo ao carregar
        local bad = { { d = key(NOW), qg = 0 / 0, x = 1 / 0, n = -5, p = "x" }, { d = "hoje" }, "lixo", { d = key(NOW - DAY), qg = 1e300 } }
        local B = Mock.new({ locale = "ptBR" }):login({ timeline = true, weekCard = true, timelineDays = bad, hub = true, hubNew = true, startPending = false })
        B.ns.Timeline.clock = function() return NOW end
        T.ok(pcall(B.slash, B, "semana")); B:slash("central"); T.ok(pcall(B.update, B, 2))
        -- leituras que falham
        H.ns.Reputation.List = function() error("boom") end
        H.ns.Timeline.WeekTouch()
        T.ok(pcall(H.slash, H, "week"))
        H:slash("central"); T.ok(pcall(H.update, H, 2))
        T.ok(home(H).week:IsShown())
    end },
}
