-- Checklist da semana (3.65): as tarefas de todos os personagens numa grade (feita / falta / não usa), diárias e
-- semanais separadas com o tempo até o reset. Desligado até o jogador ligar; com ele ligado, a conta guarda uma cópia
-- só de leitura das tarefas de cada personagem (FarolDB.taskChars), validada ao carregar. Nada é marcado daqui.
-- Weekly checklist (3.65). Off by default; read-only copies of each character's tasks.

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

local function data(H) return rawget(H.ns.GetDB(), "taskChars") end

-- Mira: diária "Ninho" feita há 1 h, semanal "Raide" que falta, diária "Pesca" feita ontem (antes do reset = falta).
-- Bruno: semanal "Raide" feita há 2 dias. Resets do simulador: diário em 5h12, semanal em 2d4h.
local function alts(H)
    local me, realm = H.ns.CurrentCharacter()
    local db = H.ns.GetDB()
    db.chars[realm] = db.chars[realm] or {}
    db.chars[realm]["Mira"] = { gold = 1, level = 25, t = NOW - DAY }
    db.chars[realm]["Bruno"] = { gold = 1, level = 12, t = NOW - HOUR }
    local tc = data(H)
    tc[realm] = tc[realm] or {}
    tc[realm]["Mira"] = { t = NOW - HOUR, l = { { n = "Ninho", d = NOW - HOUR }, { n = "Raide", w = true },
        { n = "Pesca", d = NOW - 20 * HOUR } } }
    tc[realm]["Bruno"] = { t = NOW - HOUR, l = { { n = "raide", w = true, d = NOW - 2 * DAY } } }
    H.ns.Checklist.Touch()
    return me, realm
end

return {
    { "3.65 off by default (new install and update): nothing is copied; the chat explains how to turn it on", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ hub = true, hubNew = true, startPending = false })
        T.eq(H.env.FarolDB.checklist, false, "new install: off")
        local U = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true })
        T.eq(U.env.FarolDB.checklist, false, "updating: off")
        H:slash("tarefa add diaria Ninho")
        T.eq(next(data(H)), nil, "no copy while off")
        H.msgs = {}; H:slash("checklist")
        T.has(chat(H), "O checklist da semana está desligado: /farol checklist ligar")
        H.msgs = {}; H:slash("checklist xyz"); T.has(chat(H), "uso: /farol checklist [ligar|desligar|limpar]")
        T.ok(H.ns.Hub.IsOff("checklist"), "the section is dimmed in the sidebar")
        T.eq(H.ns.Checklist.Others(), 0)
    end },

    { "3.65 turning on copies this character's tasks; marking updates the copy (never the same table)", function(T, Mock)
        local H = setup(Mock)
        H:slash("tarefa add diaria Ninho"); H:slash("tarefa add semanal Raide")
        H.msgs = {}; H:slash("checklist ligar")
        T.eq(H.env.FarolDB.checklist, true); T.has(chat(H), "Checklist da semana ligado")
        local me, realm = H.ns.CurrentCharacter()
        local copy = data(H)[realm][me]
        T.eq(#copy.l, 2); T.eq(copy.l[1].n, "Ninho"); T.eq(copy.l[2].w, true); T.eq(copy.l[1].d, nil)
        T.ok(copy.l ~= H.env.FarolCharDB.tasks and copy.l[1] ~= H.env.FarolCharDB.tasks[1], "a copy")
        H:slash("tarefa feita 1")
        T.ok(data(H)[realm][me].l[1].d, "marking updates the copy")
        H:slash("tarefa remover 2")
        T.eq(#data(H)[realm][me].l, 1, "removing too")
        -- desligado: a cópia fica, mas não muda mais
        H:slash("checklist desligar"); H:slash("tarefa add diaria Pesca")
        T.eq(#data(H)[realm][me].l, 1)
        -- sair grava
        H:slash("checklist ligar"); H:event("PLAYER_LOGOUT")
        T.eq(#data(H)[realm][me].l, 2)
    end },

    { "3.65 the grid: you first, done / to do / not used, resets respected, same task matched by name", function(T, Mock)
        local H = setup(Mock, nil, { checklist = true })
        H:slash("tarefa add diaria Ninho"); H:slash("tarefa feita 1")
        local me = alts(H)
        local g = H.ns.Checklist.Grid()
        T.eq(#g.chars, 3); T.eq(g.chars[1].name, me); T.ok(g.chars[1].current)
        T.eq(g.chars[2].name, "Bruno"); T.eq(g.chars[3].name, "Mira")
        T.eq(#g.daily, 2, "Ninho and Pesca"); T.eq(#g.weekly, 1, "Raide = raide")
        local ninho = g.daily[1]
        T.eq(ninho.n, "Ninho"); T.eq(ninho.cells[1], true); T.eq(ninho.cells[2], nil); T.eq(ninho.cells[3], true)
        T.eq(ninho.done, 2); T.eq(ninho.used, 2)
        T.eq(g.daily[2].cells[3], false, "marked before the daily reset = to do")
        local raide = g.weekly[1]
        T.eq(raide.cells[2], true, "weekly marked 2 days ago = done"); T.eq(raide.cells[3], false)
        local others, weekly = H.ns.Checklist.Others()
        T.eq(others, 2, "Mira: Pesca + Raide"); T.eq(weekly["Mira"], 1); T.eq(weekly["Bruno"], nil)
        -- chat
        H.msgs = {}; H:slash("checklist")
        local text = chat(H)
        T.has(text, "Checklist da semana (diárias: reset em")
        T.has(text, me .. " (você): diárias 1/1 · semanais 0/0")
        T.has(text, "Mira: diárias 1/2 · semanais 0/1 — falta: Raide, Pesca")
        T.has(text, "Bruno: diárias 0/0 · semanais 1/1")
    end },

    { "3.65 the section in the hub: columns, cells, counts, Home card line, Who reason, Getting started", function(T, Mock)
        local H = setup(Mock, nil, { checklist = true, whoCard = true })
        H:slash("tarefa add diaria Ninho")
        alts(H)
        H:slash("central"); H.ns.Hub.Select("checklist"); H:update(1)
        local f = H.env.FarolChecklist
        T.ok(f:IsShown() and f.farolDocked, "docked in the hub")
        T.eq(H:text(H.env.FarolChecklistCol1.text), "você"); T.eq(H:text(H.env.FarolChecklistCol3.text), "Mira")
        T.has(H.strip(H:text(f.lines[1].head)), "Diárias · reset em")
        T.eq(H:text(f.lines[2].name), "Ninho"); T.eq(H:text(f.lines[2].count), "1 de 2")
        T.eq(H.strip(H:text(f.lines[2].cells[1])), "falta")
        T.eq(H.strip(H:text(f.lines[2].cells[2])), "—")
        T.has(H.strip(H:text(f.lines[2].cells[3])), "feita")
        T.ok(not f.clear:IsShown(), "in the hub, clearing is in the header")
        -- Início: linha nos Tarefas e resets
        H.ns.Hub.Select("home"); H:update(1)
        local found
        for _, card in ipairs(H.env.FarolHub.pages.home.cards) do
            for _, r in ipairs(card.rows or {}) do
                if r.left:IsShown() and H.strip(H:text(r.left)) == "Faltam nos outros" then found = H.strip(H:text(r.right)) end
            end
        end
        T.eq(found, "2")
        -- Quem jogar agora
        H.ns.Who.Touch()
        local reason
        for _, e in ipairs(H.ns.Who.List()) do
            if e.name == "Mira" then for _, r in ipairs(e.reasons) do reason = reason or (r.text:find("semana") and r.text) end end
        end
        T.eq(reason, "1 semanal faltando")
        -- Primeiros passos
        local row
        H.ns.Hub.Select("start"); H:update(1)
        for _, r in ipairs(H.env.FarolHub.pages.start.rows) do if r.f.id == "checklist" then row = r end end
        T.ok(row and row.button.farolOn == true)
        H:click(row.button); T.eq(H.env.FarolDB.checklist, false)
    end },

    { "3.65 more characters than columns: < and > page through them", function(T, Mock)
        local H = setup(Mock, { locale = "enUS" }, { checklist = true, hub = false })
        local _, realm = H.ns.CurrentCharacter()
        local tc = data(H); tc[realm] = {}
        for i = 1, 12 do tc[realm][string.format("Alt%02d", i)] = { t = NOW, l = { { n = "Nest" } } } end
        H.ns.Checklist.Touch()
        H:slash("checklist"); H:update(1)
        local f = H.env.FarolChecklist
        T.ok(f:IsShown()); T.ok(f.next:IsShown())
        T.eq(H:text(H.env.FarolChecklistCol2.text), "Alt01")
        H:click(f.next)
        T.ok(H:text(H.env.FarolChecklistCol1.text) ~= "you", "next page of characters")
        H:click(f.prev); T.eq(H:text(H.env.FarolChecklistCol1.text), "you")
    end },

    { "3.65 forgetting a character removes its copy (in the confirmation); Undo; clear asks twice", function(T, Mock)
        local H = setup(Mock, nil, { checklist = true })
        local _, realm = alts(H)
        local info = H.ns.CharForget.Info("Mira"); T.eq(info.tasks, 3)
        T.has(H.ns.Hub.ForgetParts(info), "3 tarefas")
        H.ns.CharForget.Forget("Mira"); T.eq(data(H)[realm]["Mira"], nil)
        H.ns.CharForget.Undo(); T.eq(#data(H)[realm]["Mira"].l, 3)
        H.msgs = {}; H:slash("checklist limpar"); T.has(chat(H), "Apagar 3 personagens?")
        T.ok(data(H)[realm]["Mira"], "first time only asks")
        H:slash("checklist limpar"); T.eq(data(H)[realm]["Mira"], nil)
        local me = H.ns.CurrentCharacter()
        T.ok(data(H)[realm][me], "your own copy comes back right away")
    end },

    { "3.65 tampered saved data: wrong types, NaN, pipes, future marks, huge lists and too many characters", function(T, Mock)
        local tc = { ["-"] = { Mira = { t = NOW, l = { { n = "A|cffff0000b", d = 0 / 0 }, { n = "  " }, "x",
                { n = "Z", w = "yes", d = NOW + 9 * DAY }, { n = ("x"):rep(5000) } } },
            Bad = { t = 0 / 0, l = {} }, ["Pipe|Name"] = { t = NOW, l = {} } }, [1] = "x", bad = "x" }
        local many = {}
        for i = 1, 200 do many["N" .. i] = { t = NOW - i, l = {} } end
        tc["Big"] = many
        local big = {}
        for i = 1, 100000 do big[i] = { n = "T" .. i } end
        tc["-"]["Huge"] = { t = NOW, l = big }
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, checklist = true, taskChars = tc })
        local d = data(H)
        local mira = d["-"]["Mira"]
        T.eq(#mira.l, 3); T.eq(#mira.l[3].n, 40, "names cut at 40 letters"); T.eq(mira.l[1].n, "Acffff0000b"); T.eq(mira.l[1].d, nil)
        T.eq(mira.l[2].w, nil, "w must be true"); T.eq(mira.l[2].d, nil, "a mark in the future is dropped")
        T.eq(d["-"]["Bad"], nil); T.eq(d["-"]["Pipe|Name"], nil)
        T.eq(#d["-"]["Huge"].l, 10)
        local n = 0; for _ in pairs(d["Big"]) do n = n + 1 end
        T.eq(n, 60, "60 characters per realm (the most recent)")
        T.ok(d["Big"]["N1"] and not d["Big"]["N61"])
        -- uma leitura com erro nunca quebra a grade
        H.ns.Tasks.IsDone = function() error("boom") end
        H.ns.Checklist.Touch(); T.ok(pcall(H.ns.Checklist.Grid))
        H.ns.CurrentCharacter = function() error("boom") end
        H.ns.Checklist.Touch(); T.eq(#H.ns.Checklist.Grid().chars, 0)
        T.ok(pcall(H.slash, H, "checklist"))
    end },
}
