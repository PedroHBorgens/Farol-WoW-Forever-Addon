-- Reputações (3.41): todas as facções do personagem, o que subiu hoje e nos últimos dias e, pelo ritmo dos dias com
-- ganho, em quantos dias chega ao próximo nível. Desligado até o jogador ligar; só números; validado ao carregar.
-- Reputations: every faction, today's and this week's gains and days to the next standing. Off until turned on.

local DAY = 86400
local DAY1 = os.time({ year = 2026, month = 11, day = 26, hour = 12 })
local function key(t) return tonumber(os.date("%Y%m%d", t)) end

local function factions()
    return {
        { name = "Clã das Colinas", header = true },
        { name = "Guarda do Vale", reaction = 6, min = 9000, max = 21000, value = 13200, id = 72 },
        { name = "Mercadores do Porto", reaction = 4, min = 0, max = 3000, value = 500, id = 21 },
        { name = "Ordem Antiga", header = true, hasRep = true, reaction = 5, min = 3000, max = 9000, value = 4000, id = 300 },
        { name = "Os Esquecidos", reaction = 8, min = 42000, max = 43000, value = 42999, id = 68 },
        { name = "Bandidos da Costa", reaction = 2, min = -6000, max = -3000, value = -4000, id = 87 },
        { name = "Grupo fechado", header = true, collapsed = true },
    }
end

local function R(H) return H.ns.Reputation end
local function setup(Mock, opts, extra, char)
    local H = Mock.new(opts or { locale = "ptBR" })
    H.factions = factions()
    local saved = { items = { fps = true }, hub = false, repLog = true }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:load()
    R(H).clock = function() return DAY1 end
    H.env.FarolDB, H.env.FarolCharDB = saved, char
    H:event("ADDON_LOADED", "Farol")
    H:event("PLAYER_ENTERING_WORLD", true, false)
    return H
end
local function byId(H, id) for _, f in ipairs(H.factions) do if f.id == id then return f end end end
local function gain(H, id, n) byId(H, id).value = byId(H, id).value + n; H:event("UPDATE_FACTION"); H:update(6) end
local function days(H) return H.env.FarolCharDB.rep.d end
local function txt(H, k) local p = H.env.FarolRep.farolPanels["text:" .. k]; return p and H:text(p.fs) or nil end
local function rows(H)
    local out = {}
    for i = 1, 15 do
        local row = H.env["FarolRepRow" .. i]
        if row:IsShown() then
            out[#out + 1] = table.concat({ H:text(row.name), H:text(row.lv), H:text(row.prog), H:text(row.today), H:text(row.next) }, "|")
        end
    end
    return out
end
local function chat(H) return H.strip(table.concat(H.msgs, "\n")) end

return {
    { "off by default: nothing is read or saved, the window explains it and the command says how to turn it on", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" })
        H.factions = factions()
        H:login({ items = { fps = true }, hub = false })
        local db = H.ns.GetDB()
        T.eq(db.repLog, false); T.eq(db.repWarn, false); T.eq(db.repTip, false)
        H:event("UPDATE_FACTION"); H:update(10)
        T.eq(#H.env.FarolCharDB.rep.d, 0, "nothing noted while off")
        T.eq(#R(H).Live(), 0)
        H:slash("reputacoes guarda"); T.has(H:lastMsg(), "reputações está desligado: /farol reputacoes ligar")
        H:slash("reputacoes")
        T.ok(H.env.FarolRep:IsShown())
        T.has(H:text(H.env.FarolRep.offText), "Nada é anotado até você ligar")
        T.eq(H:text(H.env.FarolRep.toggle), "Ligar registro")
        H:click(H.env.FarolRep.toggle)
        T.eq(db.repLog, true); T.has(chat(H), "reputações: ligado.")
        T.eq(#R(H).Live(), 5, "headers without reputation are skipped, a header with reputation counts")
        T.eq(R(H).Collapsed(), 1)
        T.eq(#days(H), 1)
    end },

    { "today, 7 days, filters and the list: gains per day, next standing at the pace of the days with gains", function(T, Mock)
        local H = setup(Mock)
        local r = R(H)
        T.eq(days(H)[1].k, key(DAY1))
        gain(H, 72, 300); gain(H, 21, 50)
        local d = days(H)[1].f
        T.eq(d[72].s, 13200); T.eq(d[72].e, 13500); T.eq(d[21].e, 550)
        -- dia seguinte: começa no último valor conhecido
        r.clock = function() return DAY1 + DAY end
        gain(H, 72, 700)
        T.eq(#days(H), 2); T.eq(days(H)[2].f[72].s, 13500); T.eq(days(H)[2].f[72].e, 14200)
        local count, today, week = r.Totals()
        T.eq(count, 5); T.eq(today, 700); T.eq(week, 1050)
        H:slash("reputacoes")
        local list = H.env.FarolRep.farolPanels.list
        T.eq(H:text(list.sub), "5 facções · hoje +700 · 7 dias +1050")
        local shown = rows(H)
        T.eq(#shown, 5)
        -- média = (300 + 700) / 2 = 500 por dia com ganho; faltam 21000 - 14200 = 6800 -> 14 dias
        T.eq(shown[1], "Guarda do Vale|Honrado|5200/12000|+700|~14 dias")
        T.eq(shown[2], "Mercadores do Porto|Neutro|550/3000|-|~49 dias")
        T.eq(shown[3], "Ordem Antiga|Amistoso|1000/6000|-|--", "no gain yet: no pace")
        T.eq(shown[4], "Os Esquecidos|Exaltado|999/1000|-|", "highest standing: no next")
        T.eq(shown[5], "Bandidos da Costa|Hostil|2000/3000|-|--")
        -- Subindo (hoje) e Esta semana
        H:click(H.env.FarolRepFilter2); T.eq(#rows(H), 1); T.has(rows(H)[1], "Guarda do Vale")
        H:click(H.env.FarolRepFilter3); T.eq(#rows(H), 2)
        -- um dia sem ganho não entra na média
        r.clock = function() return DAY1 + 2 * DAY end
        H:event("UPDATE_FACTION"); H:update(6)
        local s = r.Stats(r.Live()[1]); T.eq(s.avg, 500); T.eq(s.today, 0); T.eq(s.week, 1000)
        T.eq(s.eta, 14)
        -- detalhes e gráfico da facção escolhida (a mais ativa da semana)
        H:click(H.env.FarolRepFilter1)
        T.eq(txt(H, "selName"), "Guarda do Vale")
        T.eq(txt(H, "selMissV"), "6800"); T.eq(txt(H, "selAvgV"), "+500")
        T.eq(txt(H, "selEta"), "Reverenciado em ~14 dias")
        T.eq(H:text(H.env.FarolRep.farolPanels.chart.sub), "Guarda do Vale")
        T.has(H.env.FarolRepDay13.label, "+700"); T.has(H.env.FarolRepDay14.label, "0")
        -- clicar escolhe outra
        H:click(H.env.FarolRepRow2)
        T.eq(txt(H, "selName"), "Mercadores do Porto"); T.eq(txt(H, "selEta"), "Amistoso em ~49 dias")
        H:click(H.env.FarolRepRow4); T.eq(txt(H, "selEta"), "Nível máximo.")
        H:click(H.env.FarolRepRow3); T.has(txt(H, "selEta"), "Sem ritmo ainda")
        -- a nota dos grupos fechados (nunca abrimos)
        T.has(txt(H, "closed"), "1 grupo fechado no painel de reputação do jogo")
    end },

    { "notice on a new standing only with the option on; the Rep tooltip gets the forecast only with its option", function(T, Mock)
        local H = setup(Mock, { locale = "ptBR" }, { items = { fps = true, rep = true } })
        H.faction = { name = "Guarda do Vale", reaction = 6, min = 9000, max = 21000, value = 13200, id = 72 }
        gain(H, 72, 8000) -- sobe para Reverenciado (o simulador não muda o nível sozinho)
        local f = byId(H, 72); f.reaction = 7; f.min = 21000; f.max = 42000
        H:event("UPDATE_FACTION"); H:update(6)
        T.hasnt(chat(H), "Reputação subiu", "no notice while the option is off")
        H:slash("reputacoes aviso")
        T.eq(H.ns.GetDB().repWarn, true); T.has(H:lastMsg(), "aviso ao subir de nível ligado")
        f.reaction = 8; f.min = 42000; f.max = 43000; f.value = 42000
        H:event("UPDATE_FACTION"); H:update(6)
        T.has(chat(H), "Reputação subiu: Guarda do Vale agora está Exaltado")
        -- tooltip da Rep: previsão só com repTip
        f.reaction = 6; f.min = 9000; f.max = 21000; f.value = 13200
        H.faction = { name = "Guarda do Vale", reaction = 6, min = 9000, max = 21000, value = 13200, id = 72 }
        H:event("UPDATE_FACTION"); H:update(6)
        R(H).clock = function() return DAY1 + DAY end
        gain(H, 72, 600)
        H.faction.value = byId(H, 72).value
        local found = {}
        R(H).TipLine(72, function(a, b) found[#found + 1] = a .. "=" .. b end)
        T.eq(#found, 0, "no forecast while repTip is off")
        H:slash("reputacoes tooltip sim"); T.eq(H.ns.GetDB().repTip, true)
        R(H).TipLine(72, function(a, b) found[#found + 1] = a .. "=" .. b end)
        T.eq(#found, 1); T.has(found[1], "Pelo ritmo dos dias=Reverenciado em ~")
    end },

    { "saved data is validated: bad days, NaN, fractions, huge lists, repeated days, more than 30 days", function(T, Mock)
        local bad = { d = {
            { k = 20261101, f = { [72] = { s = 1, e = 5 } } },
            { k = 20261101, f = { [72] = { s = 2, e = 9 } } },     -- repetido: fica o último
            { k = 20261399, f = { [72] = { s = 1, e = 2 } } },     -- mês 13
            { k = "x", f = {} }, "lixo", { k = 20261102 },
            { k = 20261103, f = { [0] = { s = 1, e = 2 }, [1.5] = { s = 1, e = 2 }, [5] = { s = 0 / 0, e = 1 },
                                  [6] = { s = 1, e = math.huge }, [7] = "x", [8] = { s = 1.5, e = 2 }, [9] = { s = -3, e = 4 } } },
        } }
        for i = 1, 40 do bad.d[#bad.d + 1] = { k = 20260900 + (i % 28) + 1 + (i > 28 and 100 or 0), f = { [72] = { s = i, e = i + 1 } } } end
        local big = {}
        for id = 1, 5000 do big[id] = { s = id, e = id + 1 } end
        bad.d[#bad.d + 1] = { k = 20261120, f = big }
        local H = setup(Mock, { locale = "ptBR" }, { repLog = false }, { rep = bad })
        local d = H.env.FarolCharDB.rep.d
        T.ok(#d <= 30, "at most 30 days")
        local prev = 0
        for _, e in ipairs(d) do
            T.ok(e.k > prev, "ascending, no repeated day"); prev = e.k
            local n = 0
            for id, v in pairs(e.f) do
                n = n + 1
                T.eq(math.type and math.type(id) or "integer", "integer")
                T.ok(v.s == math.floor(v.s) and v.e == math.floor(v.e))
            end
            T.ok(n <= 100, "at most 100 factions a day")
        end
        local last = d[#d]
        T.eq(last.k, 20261120)
        local one
        for _, e in ipairs(d) do if e.k == 20261103 then one = e end end
        if one then
            local ids = {}
            for id in pairs(one.f) do ids[#ids + 1] = id end
            table.sort(ids); T.eq(table.concat(ids, ","), "9")
        end
        -- tipo errado inteiro
        local E = setup(Mock, { locale = "ptBR" }, nil, { rep = "x" })
        T.eq(type(E.env.FarolCharDB.rep.d), "table")
        local F = setup(Mock, { locale = "ptBR" }, nil, { rep = { d = { [1] = { k = 20261101, f = { [72] = { s = 1, e = 2 } } }, n = 1e9 } } })
        T.ok(#F.env.FarolCharDB.rep.d >= 1)
    end },

    { "adversarial game reads: errors, NaN, blocked values, empty reads and the old API never break or wipe anything", function(T, Mock)
        local H = setup(Mock)
        local r = R(H)
        T.eq(#r.Live(), 5)
        -- leitura vazia não apaga a anterior
        H.factions = {}
        H:event("UPDATE_FACTION"); H:update(6)
        T.eq(#r.Live(), 5)
        -- valores ruins: a facção some da leitura, sem erro
        H.factions = factions()
        H.factions[2].value = 0 / 0; H.factions[3].min = math.huge; H.factions[5].name = 42; H.factions[6].id = 1.5
        H:event("UPDATE_FACTION"); H:update(6)
        T.eq(#r.Live(), 1); T.eq(r.Live()[1].name, "Ordem Antiga")
        -- nome com "|" e controle vira texto limpo
        H.factions = factions(); H.factions[2].name = "Guarda |cffff0000do|r Vale\n"
        H:event("UPDATE_FACTION"); H:update(6)
        T.hasnt(r.Live()[1].name, "|c")
        -- a API dá erro
        H.env.C_Reputation.GetFactionDataByIndex = function() error("bloqueado") end
        T.ok(pcall(r.Sample)); H:event("UPDATE_FACTION"); H:update(6)
        H.env.C_Reputation.GetNumFactions = function() return 0 / 0 end
        T.ok(pcall(r.Sample))
        H.env.C_Reputation = nil
        T.ok(pcall(r.Sample))
        -- relógio estranho
        r.clock = function() return 0 / 0 end; T.ok(pcall(r.Sample))
        r.clock = function() error("x") end; T.ok(pcall(r.Sample))
        -- janela com tudo isso
        H:slash("reputacoes"); T.ok(H.env.FarolRep:IsShown())
        T.ok(pcall(r.Scroll, 1e9)); T.ok(pcall(r.Scroll, -1e9)); T.ok(pcall(r.Select, "x")); T.ok(pcall(r.Select, 0 / 0))
        T.ok(pcall(r.HandleCommand, string.rep("a", 1000)))
        -- cliente antigo (GetFactionInfo)
        local W = setup(Mock, { locale = "ptBR", mode = "wotlk" })
        T.eq(#R(W).Live(), 5); T.eq(R(W).Collapsed(), 1)
        gain(W, 72, 120)
        T.eq(R(W).Stats(R(W).Live()[1]).today, 120)
        -- bloqueado (secret): some da leitura
        local S = setup(Mock, { locale = "ptBR", mode = "secret" })
        T.ok(pcall(R(S).Sample))
    end },

    { "chat answer, clear with confirmation, the hub section, the search box, Getting started and the Tools tab", function(T, Mock)
        local H = setup(Mock)
        gain(H, 72, 300)
        H:slash("reputacoes guarda")
        T.has(chat(H), 'Reputações com "guarda":')
        T.has(chat(H), "Guarda do Vale: Honrado 4500/12000 · hoje +300 · 7 dias +300 · Reverenciado em ~25 dias")
        H:slash("reputacoes zzz"); T.has(H:lastMsg(), 'nenhuma facção com "zzz".')
        H:slash("reputacoes aviso talvez"); T.has(H:lastMsg(), "uso: /farol reputacoes")
        -- limpar pergunta antes
        H:slash("reputacoes")
        H:click(H.env.FarolRepClear); T.has(H:text(H.env.FarolRepClear), "Apagar 1 dia?")
        T.eq(#days(H), 1)
        H:click(H.env.FarolRepClear); T.has(chat(H), "dias anotados apagados")
        T.eq(#days(H), 1, "a fresh reading starts today again"); T.eq(days(H)[1].f[72].s, 13500)
        H:click(H.env.FarolRep.toggle); T.eq(H.ns.GetDB().repLog, false)
        -- Central: seção, Busca e Primeiros passos
        local U = Mock.new({ locale = "ptBR" })
        U.factions = factions()
        U:login({ items = { fps = true }, hub = true, startPending = false, repLog = true })
        U:slash("central")
        T.eq(U:text(U.env.FarolHubNavreps.text), "Reputações")
        U:click(U.env.FarolHubNavreps); T.ok(U.env.FarolRep:IsShown()); T.ok(U.env.FarolRep.farolInHub)
        U.ns.Search.Open("vale")
        local result = U.env.FarolHub.pages.search.result
        local hit
        for _, card in ipairs(result.cards) do
            if card.key == "chars" then for _, e in ipairs(card.list) do if e.text == "Guarda do Vale" then hit = e end end end
        end
        T.ok(hit, "the search finds the faction"); T.eq(hit.sub, "Honrado 4200/12000")
        hit.go(); T.eq(U.ns.Hub.Current(), "reps"); T.eq(U.env.FarolRep.farolPanels["text:selName"].fs._text, "Guarda do Vale")
        U:slash("central passos")
        local found
        for _, row in ipairs(U.env.FarolHub.pages.start.rows) do if row.f.id == "reps" then found = row end end
        T.ok(found); T.eq(U:text(found.name), "Reputações")
        U:click(found.button); T.eq(U.env.FarolDB.repLog, false); U:click(found.button); T.eq(U.env.FarolDB.repLog, true)
        -- Ferramentas: botão no fim
        local E = Mock.new({ locale = "enUS" }); E.factions = factions(); E:login({ items = { fps = true }, hub = false })
        E:slash("menu")
        local tools = E.env.FarolOptions.controls.tools
        T.eq(E:text(tools[#tools - 2]), "Reputations...")
        E:click(tools[#tools - 2]); T.ok(E.env.FarolRep:IsShown())
        E:slash("reputations on"); T.eq(E.env.FarolDB.repLog, true)
        E:slash("reputations guard"); T.has(chat(E), 'Reputations with "guard":')
        E:slash("reputations notice maybe"); T.has(E:lastMsg(), "usage: /farol reputations")
        E:slash("help all"); T.has(chat(E), "/farol reputations [faction]")
    end },

    { "real answer of the game (WoW Forever, /run 3.41): the group comes with values but isHeaderWithRep = false", function(T, Mock)
        -- Lido no jogo: C_Reputation.GetNumFactions() = 16 e GetNumFactions = nil; linha 1 = grupo (169, 4, 0, 3000, 1309,
        -- isHeader true, isHeaderWithRep false, isCollapsed false); linhas 2-4 = facções neutras 0/3000 com 1309.
        local H = Mock.new({ locale = "ptBR" })
        H.factions = {
            { name = "Cartel do Porto", header = true, hasRep = false, reaction = 4, min = 0, max = 3000, value = 1309, id = 169 },
            { name = "Baía dos Piratas", reaction = 4, min = 0, max = 3000, value = 1309, id = 21 },
            { name = "Doca Velha", reaction = 4, min = 0, max = 3000, value = 1309, id = 2827 },
            { name = "Vila das Engrenagens", reaction = 4, min = 0, max = 3000, value = 1309, id = 369 },
        }
        H:login({ items = { fps = true }, hub = false, repLog = true })
        T.eq(H.env.GetNumFactions, nil, "the old function does not exist in the Forever client")
        local live = R(H).Live()
        T.eq(#live, 3, "the group is skipped even with values")
        T.eq(live[1].name, "Baía dos Piratas"); T.eq(R(H).LevelText(live[1]), "Neutro 1309/3000")
        T.eq(R(H).Collapsed(), 0)
    end },
}
