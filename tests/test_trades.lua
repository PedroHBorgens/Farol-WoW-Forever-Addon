-- Profissões da conta (3.66): as profissões de todos os personagens numa tabela, "treinar" quando chegou ao limite do
-- grau e metas de profissão (até 5) com ritmo. Desligado até o jogador ligar; dados validados ao carregar.
-- Account professions (3.66). Off by default; read only.

local NOW = os.time()
local HOUR, DAY = 3600, 86400

local function chat(H) return H.strip(table.concat(H.msgs, "\n")) end

local function setup(Mock, opts, extra)
    local H = Mock.new(opts or { locale = "ptBR" })
    local saved = { items = { fps = true }, hub = true, hubNew = true, startPending = false }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:login(saved)
    return H
end

local function data(H) return rawget(H.ns.GetDB(), "profChars") end
local function goals(H) return rawget(H.ns.GetDB(), "profGoals") end

-- Mira: Alfaiataria 150/150 (treinar), Primeiros Socorros 300/300 (no máximo). Bruno: Ferraria 187/225.
local function alts(H)
    local me, realm = H.ns.CurrentCharacter()
    local db = H.ns.GetDB()
    db.chars[realm] = db.chars[realm] or {}
    db.chars[realm]["Mira"] = { gold = 1, level = 25, t = NOW - DAY }
    db.chars[realm]["Bruno"] = { gold = 1, level = 12, t = NOW - HOUR }
    local pc = data(H)
    pc[realm] = pc[realm] or {}
    pc[realm]["Mira"] = { t = NOW - HOUR, p = { { n = "Alfaiataria", s = 150, m = 150 }, { n = "Primeiros Socorros", s = 300, m = 300 } } }
    pc[realm]["Bruno"] = { t = NOW - HOUR, p = { { n = "Ferraria", s = 187, m = 225 } } }
    H.ns.Trades.Touch()
    return me, realm
end

return {
    { "3.66 off by default (new install and update): nothing is noted; the chat explains how to turn it on", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ hub = true, hubNew = true, startPending = false })
        T.eq(H.env.FarolDB.tradeLog, false, "new install: off")
        local U = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true })
        T.eq(U.env.FarolDB.tradeLog, false, "updating: off")
        H:event("PLAYER_LOGOUT")
        T.eq(next(data(H)), nil, "nothing noted while off")
        H.msgs = {}; H:slash("profissoes")
        T.has(chat(H), "Profissões da conta está desligado: /farol profissoes ligar")
        H.msgs = {}; H:slash("profissoes xyz"); T.has(chat(H), "uso: /farol profissoes")
        T.ok(H.ns.Hub.IsOff("trades"), "the section is dimmed in the sidebar")
        T.eq(next(H.ns.Trades.TrainList()), nil)
        T.eq(#H.ns.Trades.GoalStatuses(), 0)
    end },

    { "3.66 turning on notes this character; skill changes are noted 2 s later; an empty reading keeps the old one", function(T, Mock)
        local H = setup(Mock)
        H.msgs = {}; H:slash("profissoes ligar")
        T.eq(H.env.FarolDB.tradeLog, true); T.has(chat(H), "Profissões da conta ligado")
        local me, realm = H.ns.CurrentCharacter()
        local mine = data(H)[realm][me]
        T.eq(#mine.p, 3); T.eq(mine.p[1].n, "Mineração"); T.eq(mine.p[1].s, 148); T.eq(mine.p[1].m, 150)
        H.profs[1][2] = 150; H:event("SKILL_LINES_CHANGED")
        H:update(1); T.eq(data(H)[realm][me].p[1].s, 148, "waits 2 s")
        H:update(2); T.eq(data(H)[realm][me].p[1].s, 150, "then notes")
        T.ok(not table.concat(H.ns.TickingNames(), ","):find("Trades"), "and sleeps again")
        H.profs = {}; H:event("PLAYER_LOGOUT")
        T.eq(#data(H)[realm][me].p, 3, "empty reading never erases")
        -- desligado: nada muda
        H.profs = { { "Mineração", 160, 225, true } }
        H:slash("profissoes desligar"); H:event("PLAYER_LOGOUT")
        T.eq(data(H)[realm][me].p[1].s, 150)
    end },

    { "3.66 the table: you first, then A-Z; train / maxed / to go; chat list", function(T, Mock)
        local H = setup(Mock, nil, { tradeLog = true })
        local me = alts(H)
        local d = H.ns.Trades.Table()
        T.eq(#d.chars, 3); T.eq(d.chars[1].name, me); T.ok(d.chars[1].current)
        T.eq(d.chars[2].name, "Bruno"); T.eq(d.chars[3].name, "Mira")
        T.ok(d.chars[3].profs[1].train, "150/150 = train")
        T.ok(not d.chars[3].profs[2].train, "300/300 = maxed, nothing to train")
        T.ok(not d.chars[2].profs[1].train)
        T.eq(d.train, 1)
        T.eq(H.ns.Trades.NextTarget(d.chars[2].profs[1]), 225)
        T.eq(H.ns.Trades.NextTarget(d.chars[3].profs[1]), 225, "at the limit: next rank")
        T.eq(H.ns.Trades.NextTarget(d.chars[3].profs[2]), nil, "maxed: no goal")
        local train = H.ns.Trades.TrainList()
        T.eq(train["Mira"][1], "Alfaiataria"); T.eq(train["Bruno"], nil)
        H.msgs = {}; H:slash("profissoes")
        local text = chat(H)
        T.has(text, "Profissões da conta:")
        T.has(text, me .. " (você): Mineração 148/150 · Herborismo 92/150 · Culinária 60/75")
        T.has(text, "Mira: Alfaiataria 150/150 (treinar) · Primeiros Socorros 300/300")
        T.has(text, "Bruno: Ferraria 187/225")
    end },

    { "3.66 goals: click a row, chat command, pace from played time, Home card, remove; at most 5", function(T, Mock)
        local H = setup(Mock, nil, { tradeLog = true })
        local me, realm = alts(H)
        H:slash("central"); H.ns.Hub.Select("trades"); H:update(1)
        local f = H.env.FarolTrades
        T.ok(f:IsShown() and f.farolDocked, "docked in the hub")
        T.ok(not f.clear:IsShown(), "in the hub, clearing is in the header")
        -- linha 1 = você, Mineração
        local row = H.env.FarolTradesRow1
        T.has(H:text(row.cols[1]), me); T.eq(H:text(row.cols[2]), "Mineração"); T.eq(H:text(row.cols[3]), "148 / 150")
        T.eq(H.strip(H:text(row.cols[4])), "faltam 2")
        H:click(row)
        T.eq(#goals(H), 1); T.eq(goals(H)[1].g, 150); T.eq(goals(H)[1].c, me); T.eq(goals(H)[1].s, 148)
        T.eq(H.strip(H:text(H.env.FarolTradesRow1.cols[5])), "até 150")
        -- Bruno (linha 4 = Bruno Ferraria)
        T.eq(H:text(H.env.FarolTradesRow4.cols[1]), "Bruno")
        H:click(H.env.FarolTradesRow4); T.eq(goals(H)[2].g, 225)
        H:click(H.env.FarolTradesRow4); T.eq(#goals(H), 1, "clicking again removes it")
        -- comando
        H.msgs = {}; H:slash("profissoes meta herborismo 125"); T.has(chat(H), "Meta de profissão: Herborismo de " .. me .. ": 92/125")
        H.msgs = {}; H:slash("profissoes meta Pesca"); T.has(chat(H), "Profissão não encontrada neste personagem: Pesca")
        -- ritmo: 20 min jogados, +10 pontos
        H:update(1200)
        H.profs[2][2] = 102; H:event("SKILL_LINES_CHANGED"); H:update(3)
        local st
        for _, s in ipairs(H.ns.Trades.GoalStatuses()) do if s.n == "Herborismo" then st = s end end
        T.eq(st.cur, 102); T.ok(st.rate and st.rate > 25 and st.rate < 35, "about 30 per hour")
        T.has(H.ns.Trades.GoalText(st), "Herborismo de " .. me .. ": 102/125 · 30 por hora · ~")
        -- Início, cartão Metas
        H.ns.Hub.Select("home"); H:update(1)
        local found
        for _, card in ipairs(H.env.FarolHub.pages.home.cards) do
            for _, r in ipairs(card.rows or {}) do
                if r.left:IsShown() and H.strip(H:text(r.left)) == "Herborismo · " .. me then found = H.strip(H:text(r.right)) end
            end
        end
        T.eq(found, "102/125")
        -- tirar
        H.msgs = {}; H:slash("profissoes tirar 1"); T.has(chat(H), "Meta de profissão tirada: Mineração")
        T.eq(#goals(H), 1)
        H.msgs = {}; H:slash("profissoes tirar 9"); T.has(chat(H), "Não há meta de profissão número 9.")
        -- no máximo 5
        local g = goals(H)
        for i = #g + 1, 5 do g[i] = { r = realm, c = "X" .. i, n = "P", g = 10, s = 1, p = 0 } end
        H.msgs = {}; H:click(H.env.FarolTradesRow1)
        H.ns.Trades.Touch()
        T.eq(H.ns.Trades.ToggleGoal("Bruno", "Ferraria"), false)
        T.has(chat(H), "Já há 5 metas de profissão")
    end },

    { "3.66 Who to play reason, Getting started row, Search card, header state", function(T, Mock)
        local H = setup(Mock, nil, { tradeLog = true, whoCard = true })
        alts(H)
        H.ns.Who.Touch()
        local reason
        for _, e in ipairs(H.ns.Who.List()) do
            if e.name == "Mira" then for _, r in ipairs(e.reasons) do reason = reason or (r.text:find("treinar") and r.text) end end
        end
        T.eq(reason, "treinar Alfaiataria")
        H:slash("central")
        H.ns.Hub.Select("trades"); H:update(1)
        T.has(H.strip(H:text(H.env.FarolHubHead.state)), "3 personagens · 1 para treinar")
        local row
        H.ns.Hub.Select("start"); H:update(1)
        for _, r in ipairs(H.env.FarolHub.pages.start.rows) do if r.f.id == "trades" then row = r end end
        T.ok(row and row.button.farolOn == true)
        H:click(row.button); T.eq(H.env.FarolDB.tradeLog, false)
        H:click(row.button); T.eq(H.env.FarolDB.tradeLog, true)
        local found
        for _, r in ipairs(H.ns.Search.Run("alfaia", 5).cards or {}) do
            for _, e in ipairs(r.list or r.items or {}) do if type(e.text) == "string" and e.text:find("Alfaiataria") then found = e end end
        end
        T.ok(found, "search finds who has the profession")
    end },

    { "3.66 forgetting a character removes its professions and goals (in the confirmation); Undo; clear asks twice", function(T, Mock)
        local H = setup(Mock, nil, { tradeLog = true })
        local _, realm = alts(H)
        T.ok(H.ns.Trades.SetGoal("Bruno", "Ferraria"))
        local info = H.ns.CharForget.Info("Bruno"); T.eq(info.profs, 1)
        T.has(H.ns.Hub.ForgetParts(info), "1 profissão")
        H.ns.CharForget.Forget("Bruno"); T.eq(data(H)[realm]["Bruno"], nil); T.eq(#goals(H), 0)
        H.ns.CharForget.Undo(); T.eq(#data(H)[realm]["Bruno"].p, 1); T.eq(#goals(H), 1)
        H.msgs = {}; H:slash("profissoes limpar"); T.has(chat(H), "Apagar 2 personagens?")
        T.ok(data(H)[realm]["Mira"], "first time only asks")
        H:slash("profissoes limpar"); T.eq(data(H)[realm]["Mira"], nil); T.eq(#goals(H), 0)
        local me = H.ns.CurrentCharacter()
        T.ok(data(H)[realm][me], "your own notes come back right away")
    end },

    { "3.66 tampered saved data: wrong types, NaN, pipes, huge lists, bad goals", function(T, Mock)
        local pc = { ["-"] = { Mira = { t = NOW, p = { { n = "Alfa|cffff0000iataria", s = 0 / 0, m = 150 }, { n = "Ferraria", s = 400, m = 225 },
                "x", { n = "  ", s = 1, m = 2 }, { n = ("x"):rep(5000), s = 1, m = 75 }, { n = "Ferraria", s = 1, m = 75 } } },
            Bad = { t = 0 / 0, p = {} }, ["Pipe|Name"] = { t = NOW, p = {} } }, [1] = "x", bad = "x" }
        local many = {}
        for i = 1, 200 do many["N" .. i] = { t = NOW - i, p = {} } end
        pc["Big"] = many
        local big = {}
        for i = 1, 100000 do big[i] = { n = "P" .. i, s = 1, m = 75 } end
        pc["-"]["Huge"] = { t = NOW, p = big }
        local pg = { { r = "-", c = "Mira", n = "Ferraria", g = 300, s = 100, p = 0 / 0 }, { r = "-", c = "Mira", n = "ferraria", g = 300, s = 1 },
            { r = "-", c = "X|Y", n = "A", g = 2, s = 1 }, { r = "-", c = "Z", n = "A", g = 1, s = 5 }, "x",
            { r = "-", c = "W", n = "B", g = 1e9, s = 1 } }
        for i = 1, 1000 do pg[#pg + 1] = { r = "-", c = "Q" .. i, n = "C", g = 10, s = 1 } end
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, tradeLog = true, profChars = pc, profGoals = pg })
        local d = data(H)
        local mira = d["-"]["Mira"]
        T.eq(#mira.p, 2, "bad entries and the repeated name dropped")
        T.eq(mira.p[1].n, "Ferraria"); T.eq(mira.p[1].s, 225, "level never above the limit")
        T.eq(#mira.p[2].n, 40, "names cut at 40 letters")
        T.eq(d["-"]["Bad"], nil); T.eq(d["-"]["Pipe|Name"], nil)
        T.eq(#d["-"]["Huge"].p, 6)
        local n = 0; for _ in pairs(d["Big"]) do n = n + 1 end
        T.eq(n, 60, "60 characters per realm (the most recent)")
        local g = goals(H)
        T.eq(#g, 1, "only the first 5 slots are read; repeated/invalid dropped"); T.eq(g[1].p, 0, "NaN seconds = 0")
        -- uma leitura com erro nunca quebra a tabela
        H.ns.ReadProfessions = function() error("boom") end
        H.ns.Trades.Touch(); T.ok(pcall(H.ns.Trades.Table)); T.ok(pcall(H.ns.Trades.Mirror))
        H.ns.CurrentCharacter = function() error("boom") end
        H.ns.Trades.Touch(); T.eq(#H.ns.Trades.Table().chars, 0)
        T.ok(pcall(H.slash, H, "profissoes"))
        T.ok(pcall(H.slash, H, "profissoes meta x 99999"))
    end },
}
