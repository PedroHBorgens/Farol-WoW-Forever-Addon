-- Quem jogar agora (3.63): cartão na Início da Central e /farol quem no chat com o personagem que tem mais coisa
-- esperando — correio perto de vencer (registro do Correio), descanso cheio (estimado), plano de "Fabricar" com todos
-- os materiais na conta e quem sabe fazer (registro de Receitas) e personagem parado há semanas. Desligado até o
-- jogador ligar; nada novo é salvo além da opção.
-- Who to play next (3.63): Home card and /farol who. Off by default; nothing new is saved but the option.

local NOW = os.time()
local DAY = 86400
local HERB, TONIC, R_TONIC = 2318, 279980, 1300001

local function chat(H) return H.strip(table.concat(H.msgs, "\n")) end

local function setup(Mock, opts, extra)
    local H = Mock.new(opts or { locale = "ptBR" })
    local saved = { items = { fps = true }, hub = true, hubNew = true, startPending = false,
                    mailLog = true, recipeLog = true }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:login(saved)
    for _, m in ipairs({ "Who", "Mail", "Recipes", "Shop" }) do H.ns[m].clock = function() return NOW end end
    return H
end

-- Aldric: parado há 20 dias com descanso cheio. Mira: carta que vence em 2 dias + sabe fazer um tônico que já tem
-- todos os materiais (10 ervas com Bruno). Bruno: nada esperando.
local function alts(H, opts)
    opts = opts or {}
    local db = H.ns.GetDB()
    local me, realm = H.ns.CurrentCharacter()
    db.chars[realm] = db.chars[realm] or {}
    local chars = db.chars[realm]
    chars["Aldric"] = { gold = 1000, level = 30, t = NOW - 20 * DAY, rest = 30000, max = 20000, inn = true }
    chars["Mira"] = { gold = 2000, level = 25, t = NOW - DAY, rest = 0, max = 10000 }
    chars["Bruno"] = { gold = 500, level = 12, t = NOW - 3600, rest = 0, max = 5000 }
    if opts.mail ~= false then
        rawget(db, "mailChars")[realm] = { ["Mira"] = { t = NOW - DAY, l = {
            { x = NOW + 2 * DAY + 600, i = { [HERB] = 1 } },
            { x = NOW + 20 * DAY, g = 5000, i = {} } } } }
    end
    if opts.craft ~= false then
        rawget(db, "recipeChars")[realm] = { ["Mira"] = { t = NOW - DAY, p = {
            [171] = { n = "Alquimia", s = 120, m = 150, t = NOW - DAY, r = { [R_TONIC] = TONIC } } } } }
        rawget(db, "recipeNames")[R_TONIC] = { n = "Tônico revigorante", t = NOW }
        rawget(db, "recipeMats")[R_TONIC] = { t = NOW, m = { { i = HERB, q = 2 } } }
        rawset(db, "craftPlans", { { r = R_TONIC, n = 5 } })
        local wc = rawget(db, "whereChars")
        wc[realm] = wc[realm] or {}
        wc[realm]["Bruno"] = { t = NOW, kt = NOW, b = { [HERB] = 10 }, k = {} }
        H.ns.Where.Touch()
    end
    H.ns.Recipes.Touch(); H.ns.Who.Touch()
    return me, realm
end

local function home(H) return H.env.FarolHub and H.env.FarolHub.pages.home end
local function shown(H, card)
    local out = {}
    for _, r in ipairs(card.rows) do
        if r.left:IsShown() then out[#out + 1] = { H.strip(H:text(r.left)), H.strip(H:text(r.right)) } end
    end
    return out
end

return {
    { "3.63 off by default: new install and update; no card on Home; the chat still answers", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ hub = true, hubNew = true, startPending = false })
        T.eq(H.env.FarolDB.whoCard, false, "new install: off")
        local U = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true, hubNew = true })
        T.eq(U.env.FarolDB.whoCard, false, "updating: off")
        H:slash("central"); H:update(1)
        T.ok(not home(H).who:IsShown(), "no card while off")
        T.eq(#home(H).cards, 6)
        H.msgs = {}; H:slash("quem")
        T.has(chat(H), "Entre com outros personagens para compará-los.")
        T.has(chat(H), "Ligue o Correio e as Receitas para ver mais motivos.")
        H:slash("quem xyz"); T.has(chat(H), "uso: /farol quem [ligar|desligar]")
        T.eq(rawget(H.env.FarolDB, "who"), nil, "nothing new is saved")
    end },

    { "3.63 the math: mail about to expire and a ready craft first, then rest, then characters left for weeks", function(T, Mock)
        local H = setup(Mock)
        alts(H)
        local list = H.ns.Who.List()
        T.eq(#list, 2, "Bruno has nothing waiting; the current character never counts")
        T.eq(list[1].name, "Mira"); T.eq(list[1].score, 80)
        T.eq(list[1].reasons[1].text, "correio vence em 2 dias")
        T.eq(list[1].reasons[2].text, "pode fabricar Tônico revigorante")
        T.eq(list[2].name, "Aldric"); T.eq(list[2].score, 30)
        T.eq(list[2].reasons[1].text, "descanso cheio (150%)")
        T.eq(list[2].reasons[2].text, "sem jogar há 20 dias")
        H.msgs = {}; H:slash("quem")
        local text = chat(H)
        T.has(text, "Quem jogar agora (o que espera cada personagem):")
        T.has(text, "Mira (nível 25): correio vence em 2 dias · pode fabricar Tônico revigorante")
        T.has(text, "Aldric (nível 30): descanso cheio (150%) · sem jogar há 20 dias")
        T.ok(not string.find(text, "Bruno", 1, true)); T.ok(not string.find(text, "Ligue o Correio", 1, true))
        -- carta mais longe (5 dias) vale menos; com 1 material a menos o plano sai da conta
        local _, realm = H.ns.CurrentCharacter()
        rawget(H.ns.GetDB(), "mailChars")[realm]["Mira"].l[1].x = NOW + 5 * DAY
        rawget(H.ns.GetDB(), "whereChars")[realm]["Bruno"].b[HERB] = 9
        H.ns.Where.Touch(); H.ns.Recipes.Touch()
        list = H.ns.Who.List()
        T.eq(list[1].name, "Aldric"); T.eq(list[2].name, "Mira"); T.eq(list[2].score, 20)
        T.eq(#list[2].reasons, 1, "not every material: no craft reason")
        -- descanso abaixo de 100% não conta; entre 100% e 150% conta menos
        H.ns.GetDB().chars[realm]["Aldric"] = { gold = 1, level = 30, t = NOW - 60, rest = 24000, max = 20000, inn = true }
        H.ns.Who.Touch()
        T.eq(H.ns.Who.List()[2].reasons[1].text, "descanso 120%")
    end },

    { "3.63 without the Mail and Recipes logs: only rest and idle days, and a hint to turn them on", function(T, Mock)
        local H = setup(Mock, nil, { mailLog = false, recipeLog = false })
        alts(H)
        local list = H.ns.Who.List()
        T.eq(#list, 1); T.eq(list[1].name, "Aldric")
        H.msgs = {}; H:slash("quem")
        T.has(chat(H), "Aldric (nível 30)"); T.has(chat(H), "Ligue o Correio e as Receitas")
        -- ninguém esperando
        local _, realm = H.ns.CurrentCharacter()
        H.ns.GetDB().chars[realm]["Aldric"] = nil
        H.ns.Who.Touch()
        H.msgs = {}; H:slash("quem"); T.has(chat(H), "Nada esperando nos outros personagens.")
    end },

    { "3.63 the card on Home (modern hub): name, level and the main reason; click opens Characters", function(T, Mock)
        local H = setup(Mock)
        alts(H)
        H:slash("central"); H:update(1)
        H.msgs = {}; H:slash("quem ligar")
        T.eq(H.env.FarolDB.whoCard, true); T.has(chat(H), "\"Quem jogar agora\" ligado")
        H:update(1)
        local card = home(H).who
        T.ok(card:IsShown(), "the card is on Home")
        T.eq(H:text(card.title), "Quem jogar agora"); T.eq(H:text(card.sub), "2 esperando")
        local rows = shown(H, card)
        T.eq(rows[1][1], "Mira"); T.eq(rows[1][2], "nível 25")
        T.eq(rows[2][1], "correio vence em 2 dias +1")
        T.eq(rows[3][1], "Aldric"); T.eq(rows[4][1], "descanso cheio (150%) +1")
        T.eq(#rows, 4)
        T.eq(H.ns.Hub.HomeCount(), 7)
        H:click(card); T.eq(H.ns.Hub.Current(), "chars", "clicking opens Characters")
        H.ns.Hub.Select("home")
        H:slash("quem desligar"); T.eq(H.env.FarolDB.whoCard, false)
        H:update(1); T.ok(not card:IsShown(), "the card leaves Home")
        -- Primeiros passos
        local row
        H.ns.Hub.Select("start"); H:update(1)
        for _, r in ipairs(H.env.FarolHub.pages.start.rows) do if r.f.id == "who" then row = r end end
        T.ok(row, "Getting started has the switch"); T.eq(row.button.farolOn, false)
        H:click(row.button); T.eq(H.env.FarolDB.whoCard, true); T.eq(row.button.farolOn, true)
    end },

    { "3.63 classic hub: the bottom strip splits in two; with Your week too, Characters leaves Home", function(T, Mock)
        local H = setup(Mock, nil, { hubNew = false, whoCard = true })
        H:slash("central"); H:update(1)
        local page = home(H)
        T.ok(page.who:IsShown())
        T.eq(shown(H, page.who)[1][1], "Entre com outros personagens para compará-los.")
        T.eq(page.farolStrip, 2); T.eq(page.who.farolRows, 4)
        alts(H); H:update(1)
        T.eq(#shown(H, page.who), 4, "two characters fit in the strip")
        H.env.FarolDB.timeline = true; H:slash("semana ligar"); H:update(1)
        T.eq(page.farolStrip, 2, "week + who: three cards would cut the values")
        T.ok(page.week:IsShown()); T.ok(page.who:IsShown()); T.ok(not page.chars:IsShown(), "characters stay on their page")
        T.ok(page.who.farolW > 300); T.eq(H.ns.Hub.HomeCount(), 8)
        H:slash("semana desligar"); H:update(1)
        T.ok(page.chars:IsShown(), "characters come back with one extra card"); T.eq(page.farolStrip, 2)
        T.eq(H.ns.Hub.HomeCount(), 7)
    end },

    { "3.63 kept between seconds; a broken read from the game or a module never breaks it", function(T, Mock)
        local H = setup(Mock, { locale = "enUS" })
        alts(H)
        local a = H.ns.Who.List(); T.ok(H.ns.Who.List() == a, "the same list within 30 s")
        local t = NOW
        H.ns.Who.clock = function() return t end
        t = NOW + 31; T.ok(H.ns.Who.List() ~= a, "redone after 30 s")
        T.eq(H.ns.Who.List()[1].reasons[1].text, "mail expires in 2 days")
        H.ns.Mail.Letters = function() error("boom") end
        H.ns.Recipes.ReadyPlans = function() error("boom") end
        H.ns.Who.Touch(); T.ok(pcall(H.ns.Who.List)); T.eq(H.ns.Who.List()[1].name, "Aldric")
        H.ns.CharDetails = function() error("boom") end
        H.ns.Who.Touch(); T.eq(#H.ns.Who.List(), 0)
        H.msgs = {}; T.ok(pcall(H.slash, H, "who")); T.has(chat(H), "Log in with other characters")
        H.ns.CharDetails = function() return { { name = "X", level = 0 / 0, t = 1 / 0, pct = -5, full = "yes" }, "bad", { name = 7 } } end
        H.ns.Who.Touch(); T.ok(pcall(H.ns.Who.List)); T.eq(#H.ns.Who.List(), 0)
        H.env.FarolDB.whoCard = true; H:slash("hub"); H:update(2); T.ok(pcall(H.ns.Hub.Refresh))
    end },
}
