-- Recordes pessoais (3.64): o seu melhor dia, sessão, nível, masmorra e luta, num cartão da Início e em
-- /farol recordes, com aviso opcional de novo recorde. Desligado até o jogador ligar; só números, datas, o nome da
-- masmorra e o do seu personagem são salvos (validados ao carregar).
-- Personal records (3.64). Off by default.

local NOW = os.time()
local DAY = 86400

local function chat(H) return H.strip(table.concat(H.msgs, "\n")) end
local function home(H) return H.env.FarolHub and H.env.FarolHub.pages.home end
local function shown(H, card)
    local out = {}
    for _, r in ipairs(card.rows) do
        if r.left:IsShown() then out[#out + 1] = { H.strip(H:text(r.left)), H.strip(H:text(r.right)) } end
    end
    return out
end
local function dayKey(t) return tonumber(os.date("%Y%m%d", t)) end

local function setup(Mock, opts, extra, char)
    local H = Mock.new(opts or { locale = "ptBR" })
    local saved = { items = { fps = true }, hub = true, hubNew = true, startPending = false }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:login(saved, char)
    H.ns.Records.clock = function() return NOW end
    return H
end

-- Masmorras e lutas já anotadas pelo personagem (o ponto de partida dos recordes).
local function history()
    return {
        runs = { list = {
            { n = "Cripta Velha", k = "party", t = NOW - 5 * DAY, s = 1800, x = 9000, g = 500, l = 12, r = 1, e = 0, d = 0 },
            { n = "Cripta Velha", k = "party", t = NOW - 3 * DAY, s = 1500, x = 8000, g = 400, l = 7, r = 0, e = 0, d = 1 },
            { n = "Torre Partida", k = "party", t = NOW - 2 * DAY, s = 2400, x = 7000, g = 300, l = 20, r = 0, e = 1, d = 0 },
        } },
        combat = { last = 3, list = {
            { t = NOW - DAY, s = 20, d = 3000, tk = 100, h = 0, dd = 0, sp = {}, hits = {}, pa = {} },
            { t = NOW - 2 * DAY, s = 5, d = 4000, tk = 10, h = 0, dd = 0, sp = {}, hits = {}, pa = {} },
        } },
    }
end

local function days()
    return {
        { d = dayKey(NOW - 2 * DAY), qg = 10000, lg = 5000, sg = 0, og = 0, x = 40000, n = 6, r = 0, u = 1, p = 3600 },
        { d = dayKey(NOW - DAY), qg = 2000, lg = 1000, sg = -500, og = 0, x = 90000, n = 3, r = 1, u = 0, p = 1800 },
    }
end

return {
    { "3.64 off by default (new install and update); nothing is noted while off", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ hub = true, hubNew = true, startPending = false })
        T.eq(H.env.FarolDB.recordLog, false, "new install: off"); T.eq(H.env.FarolDB.recordWarn, false)
        local U = setup(Mock, nil, { timeline = true, timelineDays = days() }, history())
        T.eq(U.env.FarolDB.recordLog, false, "updating: off")
        T.eq(next(U.env.FarolDB.records), nil)
        T.eq(next(rawget(U.env.FarolDB, "recordRuns")), nil, "nothing noted while off")
        U.ns.Records.OnRun({ n = "X", s = 600, t = NOW, l = 3 }); U.ns.Records.OnDay(days()[1])
        T.eq(U.ns.Records.Count(), 0)
        T.eq(U.env.FarolCharDB.recLevel, nil, "no level timer while off")
        U:slash("central"); U:update(1)
        T.ok(not home(U).records:IsShown(), "no card while off")
        U.msgs = {}; U:slash("recordes"); T.has(chat(U), "Nenhum recorde ainda")
        U:slash("recordes xyz"); T.has(chat(U), "uso: /farol recordes [ligar|desligar|aviso ligar|aviso desligar|limpar]")
    end },

    { "3.64 turning on starts from what is already saved: days, dungeons (fastest of each) and fights", function(T, Mock)
        local H = setup(Mock, nil, { timeline = true, timelineDays = days(), combatLog = true }, history())
        H.msgs = {}; H:slash("recordes ligar")
        T.eq(H.env.FarolDB.recordLog, true); T.has(chat(H), "Recordes pessoais ligados")
        local R = H.env.FarolDB.records
        T.eq(R.dayGold.v, 15000); T.eq(R.dayGold.d, dayKey(NOW - 2 * DAY))
        T.eq(R.dayXP.v, 90000); T.eq(R.dayXP.d, dayKey(NOW - DAY))
        T.eq(R.dayQuests.v, 6)
        T.eq(R.runFast.v, 1500); T.eq(R.runFast.n, "Cripta Velha")
        T.eq(R.runLoot.v, 20); T.eq(R.runLoot.n, "Torre Partida")
        T.eq(R.fightDmg.v, 4000)
        T.eq(R.fightDps.v, 150, "only fights of 10 s or more count for damage per second")
        local me = H.ns.CurrentCharacter()
        T.eq(R.runFast.c, me, "your own character's name")
        local runs = H.ns.Records.Runs()
        T.eq(#runs, 2); T.eq(runs[1].n, "Cripta Velha"); T.eq(runs[1].s, 1500); T.eq(runs[2].n, "Torre Partida")
        H.msgs = {}; H:slash("recordes")
        local text = chat(H)
        T.has(text, "Recordes pessoais:")
        T.has(text, "Masmorra mais rápida: 25m 00s")
        T.has(text, "Dia com mais missões: 6 missões")
        T.has(text, "Dia com mais missões: 6 missões (" .. os.date("%d/%m/%y", NOW - 2 * DAY) .. ")")
        T.has(text, "Mais rápida de cada masmorra:")
        T.has(text, "Torre Partida: 40m 00s")
        T.ok(not string.find(text, "Ligue a Linha do tempo", 1, true))
    end },

    { "3.64 new records while playing: dungeons, fights, days and sessions; the notice only when asked", function(T, Mock)
        local H = setup(Mock, nil, { recordLog = true, timeline = true, timelineDays = days(), combatLog = true }, history())
        local Rec = H.ns.Records
        T.eq(Rec.Count(), 7, "seeded on login")
        local notes = {}
        H.ns.Warnings.Notice = function(text, key) notes[#notes + 1] = key .. ":" .. H.strip(text) end
        Rec.OnRun({ n = "Cripta Velha", s = 1200, t = NOW - 1200, l = 2 })
        T.eq(H.env.FarolDB.records.runFast.v, 1200)
        T.eq(#notes, 0, "notice off: silent")
        H:slash("recordes aviso ligar"); T.eq(H.env.FarolDB.recordWarn, true)
        Rec.OnRun({ n = "Torre Partida", s = 900, t = NOW - 900, l = 30 })
        T.eq(notes[1], "record:Novo recorde: Masmorra mais rápida — 15m 00s")
        T.eq(notes[2], "record:Novo recorde: Masmorra com mais saques — 30 itens")
        T.eq(#notes, 2)
        T.eq(H.ns.Records.Runs()[2].s, 900, "fastest of that dungeon updated")
        Rec.OnRun({ n = "Torre Partida", s = 3000, t = NOW, l = 1 }); T.eq(#notes, 2, "slower: nothing")
        Rec.OnFight({ t = NOW, s = 40, d = 20000 })
        T.has(notes[3], "Luta com mais dano"); T.has(notes[4], "Maior dano por segundo — 500 por segundo")
        -- dia: hoje passa o recorde de outro dia (avisa uma vez); continuar subindo hoje só atualiza
        local today = { d = dayKey(NOW), qg = 0, lg = 0, sg = 0, og = 0, x = 95000, n = 0, r = 0, u = 0, p = 0 }
        Rec.OnDay(today); T.has(notes[5], "Dia com mais XP"); T.eq(#notes, 5)
        today.x = 120000; Rec.OnDay(today)
        T.eq(#notes, 5, "same day: no new notice"); T.eq(H.env.FarolDB.records.dayXP.v, 120000)
        -- sessão: o primeiro recorde nunca avisa; o da sessão seguinte avisa ao passar
        H.money = 1234567 + 50000; H:event("PLAYER_MONEY")
        T.eq(H.env.FarolDB.records.sessGold.v, 50000); T.eq(#notes, 5, "the first of its kind never warns")
        H.money = H.money + 1000; H:event("PLAYER_MONEY"); T.eq(#notes, 5)
        H.env.FarolDB.records.sessGold.p = 12345 -- veio de outra sessão
        H.money = H.money + 1000; H:event("PLAYER_MONEY")
        T.has(notes[6], "Sessão com mais ouro")
        H:slash("recordes aviso desligar"); T.eq(H.env.FarolDB.recordWarn, false)
    end },

    { "3.64 fastest level: played time in the level, only when the whole level was watched", function(T, Mock)
        local H = setup(Mock, nil, { recordLog = true })
        H.xp.level = 30
        H:event("PLAYER_ENTERING_WORLD")
        T.eq(H.env.FarolCharDB.recLevel.l, 30)
        T.eq(H.env.FarolCharDB.recLevel.f, nil, "started in the middle of the level")
        H.now = H.now + 1200; H:event("PLAYER_XP_UPDATE", "player")
        H.xp.level = 31; H:event("PLAYER_LEVEL_UP", 31)
        T.eq(H.env.FarolDB.records.levelFast, nil, "the level started before the Farol was watching")
        T.eq(H.env.FarolCharDB.recLevel.l, 31); T.eq(H.env.FarolCharDB.recLevel.f, true)
        H.now = H.now + 1500; H:event("PLAYER_XP_UPDATE", "player")
        H:event("PLAYER_LOGOUT")
        T.eq(H.env.FarolCharDB.recLevel.p, 1500, "time saved on logout")
        -- entra de novo: continua contando
        local saved, char = H.env.FarolDB, H.env.FarolCharDB
        local H2 = Mock.new({ locale = "ptBR" }); H2.xp.level = 31
        H2:login(saved, char); H2.ns.Records.clock = function() return NOW end
        T.eq(H2.env.FarolCharDB.recLevel.p, 1500)
        H2.now = H2.now + 900; H2.xp.level = 32; H2:event("PLAYER_LEVEL_UP", 32)
        local e = H2.env.FarolDB.records.levelFast
        T.eq(e.v, 2400); T.eq(e.l, 32)
        H2.msgs = {}; H2:slash("recordes"); T.has(chat(H2), "Nível mais rápido: 40m 00s")
        T.has(chat(H2), "nível 32")
        -- nível estranho (pulou dois) ou rápido demais não vale
        H2.now = H2.now + 30; H2:event("PLAYER_LEVEL_UP", 33)
        T.eq(H2.env.FarolDB.records.levelFast.v, 2400, "under a minute: ignored")
        H2.now = H2.now + 120; H2:event("PLAYER_LEVEL_UP", 35)
        T.eq(H2.env.FarolDB.records.levelFast.v, 2400, "skipped a level: ignored")
    end },

    { "3.64 the card on Home (modern and classic hub); clear asks twice", function(T, Mock)
        local H = setup(Mock, nil, { recordLog = true, timeline = true, timelineDays = days(), combatLog = true }, history())
        H:slash("central"); H:update(1)
        local card = home(H).records
        T.ok(card:IsShown()); T.eq(H:text(card.title), "Recordes"); T.eq(H:text(card.sub), "7 recordes")
        local rows = shown(H, card)
        T.eq(#rows, 6, "three records, each with its date line")
        T.eq(H.ns.Hub.HomeCount(), 7)
        H.msgs = {}; H:click(card); T.has(chat(H), "Recordes pessoais:")
        -- clássica: com Sua semana e Quem jogar agora, três cartões na faixa de baixo
        local C = setup(Mock, nil, { hubNew = false, recordLog = true, weekCard = true, whoCard = true, timeline = true,
            timelineDays = days() }, history())
        C:slash("central"); C:update(1)
        local page = home(C)
        T.eq(page.farolStrip, 3); T.ok(not page.chars:IsShown())
        T.ok(page.records:IsShown()); T.eq(page.records.farolRows, 4)
        T.eq(#shown(C, page.records), 4, "two records fit in the strip")
        -- limpar pede confirmação
        H.msgs = {}; H:slash("recordes limpar"); T.has(chat(H), "Apagar 9 recordes?")
        T.eq(H.ns.Records.Count(), 7)
        H:slash("recordes limpar"); T.has(H:lastMsg(), "Recordes apagados.")
        T.eq(H.ns.Records.Count(), 0); T.eq(#H.ns.Records.Runs(), 0)
        H:update(1); T.has(shown(H, card)[1][1], "Nenhum recorde ainda")
        -- Primeiros passos
        local row
        H.ns.Hub.Select("start"); H:update(1)
        for _, r in ipairs(H.env.FarolHub.pages.start.rows) do if r.f.id == "records" then row = r end end
        T.ok(row); T.eq(row.button.farolOn, true)
        H:click(row.button); T.eq(H.env.FarolDB.recordLog, false)
    end },

    { "3.64 saved data is validated; broken reads never break it", function(T, Mock)
        local bad = {
            dayGold = { v = 0 / 0, t = NOW }, dayXP = { v = 1 / 0, t = NOW }, sessXP = { v = 100, t = -1 },
            runFast = { v = 600, t = NOW, n = "A|cffff0000B" .. string.rep("x", 100), c = 7 },
            fightDmg = "x", levelFast = { v = 300, t = NOW, l = 0 / 0, d = 20231399 }, weird = { v = 1, t = 1 },
        }
        local runs = { { n = "A", s = 10, t = NOW }, { n = "B", s = 700, t = NOW }, { n = "B", s = 600, t = NOW }, "bad",
            { n = string.rep(" ", 3000), s = 900, t = NOW } }
        local H = setup(Mock, { locale = "enUS" }, { recordLog = true, recordWarn = "yes", recordRuns = runs, ["records"] = bad },
            { recLevel = { l = 1 / 0, p = 5 } })
        local R = H.env.FarolDB.records
        T.eq(R.dayGold, nil); T.eq(R.dayXP, nil); T.eq(R.sessXP, nil); T.eq(R.fightDmg, nil); T.eq(R.weird, nil)
        T.eq(R.runFast.v, 600); T.eq(R.runFast.c, nil); T.ok(not string.find(R.runFast.n, "|", 1, true))
        T.ok(#R.runFast.n <= 40)
        T.eq(R.levelFast.l, nil); T.eq(R.levelFast.d, nil)
        T.eq(H.env.FarolDB.recordWarn, false)
        local list = H.env.FarolDB.recordRuns
        T.eq(#list, 1, "short, broken and blank runs dropped; one per dungeon"); T.eq(list[1].s, 600)
        -- leituras quebradas
        local Rec = H.ns.Records
        T.ok(pcall(Rec.OnRun, { n = 5, s = 0 / 0 })); T.ok(pcall(Rec.OnFight, { d = -1, s = "x" }))
        T.ok(pcall(Rec.OnDay, { d = "hoje", x = 1 / 0 })); T.ok(pcall(Rec.OnLevel, 0 / 0))
        H.ns.GetSessionMoney = function() error("boom") end; H.ns.CurrentCharacter = function() error("boom") end
        T.ok(pcall(Rec.OnSession)); T.ok(pcall(Rec.OnRun, { n = "Z", s = 120, t = NOW }))
        H.env.UnitLevel = function() error("boom") end; T.ok(pcall(Rec.StartLevel))
        H.ns.Records.clock = function() error("boom") end; T.ok(pcall(Rec.Command, "clear"))
        T.ok(pcall(H.slash, H, "hub")); H:update(2); T.ok(pcall(H.ns.Hub.Refresh))
    end },
}
