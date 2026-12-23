-- Para onde vai o ouro (3.68): gastos por categoria pela janela do jogo aberta quando o ouro diminuiu (consertos,
-- compras, treinamento, voos, correio, leilão, outros), na sessão, hoje e em 7/30 dias, com o saldo. É uma
-- estimativa (dito na janela, no tooltip e no chat). Desligado até o jogador ligar; dados validados ao carregar.
-- Where the gold goes (3.68). Off by default; read only; an estimate.

local NOW = os.time()
local DAY = 86400

local function chat(H) return H.strip(table.concat(H.msgs, "\n")) end

local function setup(Mock, extra, opts)
    local H = Mock.new(opts or { locale = "ptBR" })
    local saved = { items = { fps = true }, hub = true, hubNew = true, startPending = false }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:login(saved)
    H.ns.Spend.clock = function() return NOW end
    return H
end

local function days(H) return rawget(H.ns.GetDB(), "spendDays") end
local function money(H, value) H.money = value; H:event("PLAYER_MONEY") end
local function totals(H) H.ns.Spend.Touch(); return H.ns.Spend.Totals() end

return {
    { "3.68 off by default (new install and update): nothing is counted; the chat explains how to turn it on", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ hub = true, hubNew = true, startPending = false })
        T.eq(H.env.FarolDB.spendLog, false, "new install: off")
        local U = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true })
        T.eq(U.env.FarolDB.spendLog, false, "updating: off")
        H.money = 100000; H:event("PLAYER_MONEY"); money(H, 90000)
        T.eq(#days(H), 0, "nothing saved while off")
        T.eq(totals(H).session.spent, 0, "nothing counted while off")
        H.msgs = {}; H:slash("gastos")
        T.has(chat(H), "Para onde vai o ouro está desligado: /farol gastos ligar")
        H.msgs = {}; H:slash("gastos xyz"); T.has(chat(H), "uso: /farol gastos")
        T.ok(H.ns.Hub.IsOff("spend"), "the section is dimmed in the sidebar")
        T.ok(H.env.FarolSpend and H.env.FarolSpend:IsShown(), "the window opens with the turn-on button")
        T.ok(H.env.FarolSpendToggle:IsShown())
        T.eq(H.ns.Spend.WeekRow(), nil, "no line in Your week")
    end },

    { "3.68 each open window decides the kind; other spending goes to Other; gains go to Gained", function(T, Mock)
        local H = setup(Mock)
        money(H, 1000000)
        H.msgs = {}; H:slash("gastos ligar")
        T.has(chat(H), "Para onde vai o ouro ligado"); T.has(chat(H), "estimativa")
        local cost = 5000
        H.env.GetRepairAllCost = function() return cost, true end
        -- comerciante: conserto (o custo de conserto caiu) e compra (não caiu)
        H:event("MERCHANT_SHOW")
        cost = 0; money(H, 995000)        -- conserto de 50s
        money(H, 994000)                  -- compra de 10s
        money(H, 999000)                  -- venda: ganho
        H:event("MERCHANT_CLOSED")
        -- instrutor
        H:event("TRAINER_SHOW"); money(H, 989000); H:event("TRAINER_CLOSED")
        -- voo: o mapa fecha e o ouro sai logo depois (até 2 s)
        H:event("TAXIMAP_OPENED"); H:event("TAXIMAP_CLOSED"); H:update(1); money(H, 988000)
        H:update(5); money(H, 987500)    -- depois dos 2 s: outros
        -- correio e leilão; ganhos lá dentro contam como ganho
        H:event("MAIL_SHOW"); money(H, 987470); money(H, 997470); H:event("MAIL_CLOSED")
        H:event("AUCTION_HOUSE_SHOW"); money(H, 977470); H:event("AUCTION_HOUSE_CLOSED")
        local s = totals(H).session
        T.eq(s.r, 5000, "repair"); T.eq(s.b, 1000, "purchase"); T.eq(s.t, 10000, "training"); T.eq(s.f, 1000, "flight")
        T.eq(s.o, 500, "other"); T.eq(s.m, 30, "mail"); T.eq(s.a, 20000, "auction")
        T.eq(s.g, 15000, "gains (sale + mail)")
        T.eq(s.spent, 37530); T.eq(s.net, 15000 - 37530)
        local d = days(H)[1]
        T.eq(d.k, tonumber(os.date("%Y%m%d", NOW))); T.eq(d.r, 5000); T.eq(d.a, 20000); T.eq(d.g, 15000)
        local t = totals(H)
        T.eq(t.today.spent, 37530); T.eq(t.week.spent, 37530); T.eq(t.month.spent, 37530)
        T.eq((H.ns.Spend.Top(s)), "a", "most on the auction house")
    end },

    { "3.68 durability arriving right after a vendor spending turns the purchase into a repair", function(T, Mock)
        local H = setup(Mock)
        money(H, 500000); H:slash("gastos ligar")
        local cost = 8000
        H.env.GetRepairAllCost = function() return cost, true end
        H:event("MERCHANT_SHOW")
        money(H, 492000)                     -- o custo ainda não mudou: parece compra
        T.eq(totals(H).session.b, 8000)
        cost = 0; H:event("UPDATE_INVENTORY_DURABILITY")
        local s = totals(H).session
        T.eq(s.b, 0, "moved out of purchases"); T.eq(s.r, 8000, "into repairs")
        T.eq(days(H)[1].r, 8000); T.eq(days(H)[1].b, 0)
        -- compra de verdade: a durabilidade muda depois de 1 s (outra coisa) e não mexe
        cost = 3000; H:event("UPDATE_INVENTORY_DURABILITY")
        money(H, 490000); H:update(3); cost = 0; H:event("UPDATE_INVENTORY_DURABILITY")
        T.eq(totals(H).session.b, 2000, "late durability does not move it")
        -- sem GetRepairAllCost (outro cliente): compra
        H.env.GetRepairAllCost = nil
        money(H, 489000)
        T.eq(totals(H).session.b, 3000)
    end },

    { "3.68 periods: today, 7 and 30 days from the saved days; old and future days stay out; clear asks first", function(T, Mock)
        local function key(t) return tonumber(os.date("%Y%m%d", t)) end
        local H = setup(Mock, { spendLog = true, spendDays = {
            { k = key(NOW - 40 * DAY), r = 999999 },                -- fora dos 30 dias
            { k = key(NOW - 20 * DAY), b = 7000, g = 100 },
            { k = key(NOW - 3 * DAY), t = 2000, f = 300 },
            { k = key(NOW), o = 50, g = 1000 },
        } })
        H.ns.Spend.clock = function() return NOW end
        local t = totals(H)
        T.eq(t.today.spent, 50); T.eq(t.today.g, 1000); T.eq(t.today.net, 950)
        T.eq(t.week.spent, 2350); T.eq(t.month.spent, 9350); T.eq(t.month.r, 0, "older than 30 days")
        T.eq(t.session.spent, 0, "the session starts empty")
        -- Sua semana: a linha dos gastos entra logo depois do ouro
        local row = H.ns.Spend.WeekRow()
        T.eq(row[1], "Gastos"); T.has(H.strip(row[2]), "· treino")
        H.ns.GetDB().timeline = true
        local rows = H.ns.Timeline.WeekRows()
        if #rows > 1 then T.eq(rows[2][1] == "Gastos" or rows[1][1] ~= "Gastos", true) end
        -- chat
        H.msgs = {}; H:slash("gastos")
        local text = chat(H)
        T.has(text, "Para onde vai o ouro (estimativa):"); T.has(text, "Treinamento"); T.has(text, "Saldo:")
        T.has(text, "Estimativa: o jogo não diz o motivo de cada gasto")
        T.hasnt(text, "Consertos", "no zero lines")
        -- limpar pede de novo
        H.msgs = {}; H:slash("gastos limpar"); T.has(chat(H), "Apagar 4 dias?")
        T.eq(#days(H), 4)
        H:slash("gastos limpar"); T.eq(#days(H), 0); T.eq(totals(H).month.spent, 0)
    end },

    { "3.68 saved days are validated: bad values, duplicates, order, huge lists", function(T, Mock)
        local list = {}
        for i = 1, 5000 do list[i] = { k = 20260101 + (i % 28), r = i } end
        list[#list + 1] = { k = 20261201, r = -5, b = 0 / 0, t = math.huge, f = 1.5, m = "x", a = 1e13, o = 7, g = 3, extra = "nope" }
        list[#list + 1] = { k = "20261202", r = 1 }
        list[#list + 1] = { k = 1e20, r = 1 }
        list[#list + 1] = "bad"
        local clean = Mock.new({ locale = "ptBR" }):login({ spendLog = true, spendDays = list })
        local d = rawget(clean.ns.GetDB(), "spendDays")
        T.ok(#d <= 30, "at most 30 days")
        for i = 2, #d do T.ok(d[i].k > d[i - 1].k, "ascending, no repeated day") end
        local last = d[#d]
        T.eq(last.k, 20261201)
        T.eq(last.r, 0); T.eq(last.b, 0); T.eq(last.t, 0); T.eq(last.f, 0); T.eq(last.m, 0); T.eq(last.a, 0)
        T.eq(last.o, 7); T.eq(last.g, 3); T.eq(last.extra, nil)
        local junk = Mock.new({ locale = "ptBR" }):login({ spendLog = "yes", spendDays = "nope" })
        T.eq(junk.env.FarolDB.spendLog, false); T.eq(#rawget(junk.ns.GetDB(), "spendDays"), 0)
    end },

    { "3.68 the estimate is explained: gold tooltip, window button and rows, hub header; EN texts", function(T, Mock)
        local H = setup(Mock)
        money(H, 300000); H:slash("gastos ligar")
        H:event("TRAINER_SHOW"); money(H, 290000); H:event("TRAINER_CLOSED")
        -- tooltip do ouro
        H.env.GameTooltip:ClearLines()
        H.ns.Spend.TipGold()
        local all = H.strip(table.concat(H.env.GameTooltip.lines, "\n"))
        T.has(all, "Gastos nesta sessão (estimativa)")
        T.has(all, "Estimativa: o Farol deduz cada gasto pela janela aberta na hora.")
        -- janela
        H:slash("gastos")
        local f = H.env.FarolSpend
        T.ok(f:IsShown()); T.ok(H.env.FarolSpendWhy:IsShown(), "the 'Why an estimate?' button is visible")
        T.eq(H.strip(H.env.FarolSpendWhy.text:GetText()), "Por que estimativa?")
        H.env.GameTooltip:ClearLines()
        H.env.FarolSpendWhy:GetScript("OnEnter")(H.env.FarolSpendWhy)
        T.has(H.strip(table.concat(H.env.GameTooltip.lines, "\n")), "O jogo não informa o motivo de cada gasto")
        T.eq(H.strip(H.env.FarolSpendRow3.cols[1]:GetText()), "Treinamento")
        T.has(H.strip(H.env.FarolSpendRow3.cols[2]:GetText()), "1g")
        -- cabeçalho da Central
        T.has(H.strip(H.ns.Hub.HEAD_STATE.spend()), "hoje 1g 0s")
        -- inglês
        local E = setup(Mock, nil, { locale = "enUS" })
        E.msgs = {}; E:slash("spending on"); T.has(chat(E), "Where the gold goes on")
        E:slash("spending")
        T.eq(E.strip(E.env.FarolSpendWhy.text:GetText()), "Why an estimate?")
        E.msgs = {}; E:slash("spending"); T.has(chat(E), "Where the gold goes")
    end },
}
