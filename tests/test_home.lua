-- Início do seu jeito (3.70): cartões vazios finos (para todos; "Cartões vazios inteiros" volta ao de antes),
-- "Editar Início" (mostrar/esconder e mudar a ordem dos cartões) e "Voltar ao padrão". Nada é apagado.
local function chat(H) return H.strip(table.concat(H.msgs, " ")) end
local function rows(H, card)
    local out = {}
    for _, r in ipairs(card.rows) do if r.left:IsShown() then out[#out + 1] = H:text(r.left) .. "=" .. H:text(r.right) end end
    return table.concat(out, " | ")
end
local function byKey(page, key) for _, c in ipairs(page.cards) do if c.farolKey == key then return c end end end
local function login(Mock, extra, locale)
    local saved = { items = { fps = true }, hub = true, startPending = false, newsSeen = 1e6 } -- 3.89: sem a faixa de novidades
    for k, v in pairs(extra or {}) do saved[k] = v end
    local H = Mock.new({ locale = locale or "ptBR" }):login(saved)
    H:slash("central"); H:update(1)
    return H, H.env.FarolHub.pages.home
end

return {
    { "empty cards are slim for everyone (goals, now) and come back full when they have something", function(T, Mock)
        for _, new in ipairs({ true, false }) do
            local H, p = login(Mock, { hubNew = new })
            T.eq(H.env.FarolDB.homeFull, false, "slim by default (approved by the owner, for everyone)")
            local goals, now, quests = byKey(p, "goals"), byKey(p, "now"), byKey(p, "quests")
            T.ok(goals.farolThin and now.farolThin, "no goals, no dungeon nor alarm: slim")
            T.ok(not quests.farolThin, "cards with something stay full")
            T.eq(goals:GetHeight(), new and 66 or 63); T.eq(quests:GetHeight(), new and 142 or 135)
            T.has(rows(H, goals), "Clique para criar uma meta."); T.has(rows(H, now), "Sem masmorra nem alarme agora.")
            T.eq(H:text(goals.title), "Metas")
            -- slim cards go after the full ones (below them on screen)
            T.ok(goals._y < quests._y, "slim cards after the full ones")
            T.eq(now._x, goals._x, "two slim cards share one spot"); T.ok(now._y < goals._y)
            H:click(goals); T.eq(H.ns.Hub.Current(), "goals", "clicking still opens the section")
            H.ns.Hub.Select("home")
            H:slash("meta ouro 500"); H.ns.Hub.Refresh(); H:update(1)
            T.ok(not goals.farolThin, "a goal: the card is full again"); T.has(rows(H, goals), "Ouro 500g=")
            H:slash("alarme add 07:30 Raide"); H.ns.Hub.Refresh(); H:update(1)
            T.ok(not now.farolThin); T.has(rows(H, now), "Próximo alarme=07:30")
        end
    end },

    { "Full-size empty cards (option) brings back the old Home; command finos/cheios", function(T, Mock)
        local H, p = login(Mock, { homeFull = true })
        T.ok(not byKey(p, "goals").farolThin); T.has(rows(H, byKey(p, "goals")), "Nenhuma meta ainda.")
        H.msgs = {}; H:slash("central inicio finos"); T.eq(H.env.FarolDB.homeFull, false)
        T.has(chat(H), "cartões vazios ficam finos"); T.ok(byKey(p, "goals").farolThin)
        H.msgs = {}; H:slash("central inicio cheios"); T.eq(H.env.FarolDB.homeFull, true)
        T.has(chat(H), "cartões vazios ficam inteiros"); T.ok(not byKey(p, "goals").farolThin)
        local E = Mock.new({ locale = "enUS" }):login({ items = { fps = true }, hub = true, startPending = false })
        E.msgs = {}; E:slash("hub home slim"); T.has(chat(E), "Home: empty cards are slim.")
    end },

    { "Edit Home: switch hides a card, arrows change the order, Back to default; nothing deleted", function(T, Mock)
        for _, new in ipairs({ true, false }) do
            local H, p = login(Mock, { hubNew = new })
            local btn = H.env.FarolHubHomeEdit
            T.ok(btn:IsShown()); T.eq(H:text(btn), "Editar Início")
            H:click(btn); H:update(1)
            T.ok(H.ns.Hub.homeEdit); T.eq(H:text(btn), "Pronto")
            T.ok(H.env.FarolHubHomeReset:IsShown() and H.env.FarolHubHomeFull:IsShown())
            local goals = byKey(p, "goals")
            T.ok(not goals.farolThin, "editing: every card full, to choose")
            T.ok(goals.edit and goals.edit.toggle:IsShown() and goals.edit.toggle.farolOn, "a switch per card, on")
            T.ok(p.chars.edit and p.chars.edit.toggle:IsShown() and p.chars.edit.left, "3.71: Characters moves too")
            H:click(goals); T.eq(H.ns.Hub.Current(), "home", "editing: clicking a card does not leave Home")
            -- hide goals and gear
            H:click(goals.edit.toggle); H:click(byKey(p, "gear").edit.toggle)
            T.eq(H.env.FarolDB.homeCards.hide.goals, true); T.eq(H.env.FarolDB.homeCards.hide.gear, true)
            T.eq(H:text(goals.edit.label), "Escondido"); T.ok(goals:IsShown(), "still visible while editing")
            -- move quests to the front
            local q = byKey(p, "quests")
            H:click(q.edit.left); H:click(q.edit.left); H:click(q.edit.left)
            T.eq(H.env.FarolDB.homeCards.order[1], "quests")
            H:click(btn); H:update(1)
            T.ok(not H.ns.Hub.homeEdit); T.ok(not goals:IsShown() and not byKey(p, "gear"):IsShown(), "hidden after Done")
            T.ok(not goals.edit.toggle:IsShown(), "switches gone after Done")
            T.eq(q._x, 0, "quests first")
            for _, c in ipairs(p.cards) do if c:IsShown() then T.ok(c._y <= q._y, "quests on the top row") end end
            -- goals data is still there
            H:slash("meta ouro 500"); T.ok(H.env.FarolCharDB.goals.gold, "goals still work, only the card is hidden")
            -- back to default
            H:click(btn); H:click(H.env.FarolHubHomeReset); H:click(btn); H:update(1)
            T.eq(next(H.env.FarolDB.homeCards.hide), nil); T.eq(H.env.FarolDB.homeCards.order[1], "goals")
            T.ok(goals:IsShown() and byKey(p, "gear"):IsShown())
        end
    end },

    { "Edit Home: hide Characters, full-size switch, command editar/padrao in PT and EN", function(T, Mock)
        local H, p = login(Mock, { hubNew = false })
        H:slash("central inicio editar"); T.ok(H.ns.Hub.homeEdit); T.eq(H.ns.Hub.Current(), "home")
        H:click(p.chars.edit.toggle); T.eq(H.env.FarolDB.homeCards.hide.chars, true)
        H:click(H.env.FarolHubHomeFull); T.eq(H.env.FarolDB.homeFull, true)
        H:click(H.env.FarolHubHomeEdit); H:update(1)
        T.ok(not p.chars:IsShown(), "Characters hidden"); T.ok(not byKey(p, "goals").farolThin, "full-size empty cards")
        H.msgs = {}; H:slash("central inicio padrao"); T.has(chat(H), "voltaram ao padrão")
        T.ok(p.chars:IsShown()); T.eq(H.env.FarolDB.homeFull, false)
        local E, ep = login(Mock, { hubNew = true }, "enUS")
        E:slash("hub home edit"); T.ok(E.ns.Hub.homeEdit); T.eq(E:text(E.env.FarolHubHomeEdit), "Done")
        T.eq(E:text(byKey(ep, "goals").edit.label), "On Home")
    end },

    { "saved Home cards are validated on load", function(T, Mock)
        local big = {}
        for i = 1, 5000 do big[i] = "goals" end
        local bads = {
            { hide = { goals = true, gear = "yes", chars = true, nope = true, [1] = true }, order = { "gear", "gear", "x", 5, "now" } },
            { hide = "x", order = big }, "lixo", 0 / 0, { order = { "chars", "remind" } },
        }
        for i, bad in ipairs(bads) do
            local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, homeCards = bad, homeFull = "sim" })
            local c = H.env.FarolDB.homeCards
            T.eq(H.env.FarolDB.homeFull, false, "case " .. i)
            T.eq(#c.order, 10, "case " .. i .. ": the 10 cards, each once")
            local seen = {}
            for _, k in ipairs(c.order) do T.ok(H.ns.Hub.HOME_HIDE[k] and not seen[k]); seen[k] = true end
            for k, v in pairs(c.hide) do T.ok(H.ns.Hub.HOME_HIDE[k] and v == true, "case " .. i .. ": " .. tostring(k)) end
        end
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, homeCards = bads[1] })
        T.eq(H.env.FarolDB.homeCards.order[1], "gear"); T.eq(H.env.FarolDB.homeCards.order[2], "now")
        T.eq(H.env.FarolDB.homeCards.hide.goals, true); T.eq(H.env.FarolDB.homeCards.hide.chars, true)
        T.eq(H.env.FarolDB.homeCards.hide.gear, nil)
    end },

    { "3.71 every card in one grid: the 3.70 order is kept, extra cards move and turn on from Edit Home", function(T, Mock)
        for _, new in ipairs({ true, false }) do
            -- ordem salva na 3.70 (6 cartões): vale; os outros entram no fim
            local H, p = login(Mock, { hubNew = new, homeCards = { hide = {}, order = { "quests", "goals", "now", "tasks", "gear", "remind" } } })
            T.eq(table.concat(H.env.FarolDB.homeCards.order, " "), "quests goals now tasks gear remind week who records chars")
            T.eq(H.env.FarolDB.weekCard, false); T.ok(not p.week:IsShown(), "nothing turns on by itself")
            H.ns.Hub.SetHomeEdit(true)
            T.ok(p.week:IsShown() and p.who:IsShown() and p.records:IsShown(), "editing: the ones that are off show too")
            T.eq(H:text(p.week.edit.label), "Desligado"); T.eq(p.week.edit.toggle.farolOn, false)
            H.msgs = {}; H:click(p.records); T.eq(#H.msgs, 0, "editing: clicking Records prints nothing")
            for _ = 1, 6 do H:click(p.week.edit.left) end
            T.eq(H.env.FarolDB.homeCards.order[1], "week"); T.eq(H.env.FarolDB.weekCard, false, "moving never turns on")
            H:click(p.week.edit.toggle)
            T.eq(H.env.FarolDB.weekCard, true); T.eq(H.env.FarolDB.timeline, true, "through the module: needs the timeline")
            T.eq(H:text(p.week.edit.label), "Na Início")
            H:click(p.week.edit.toggle); T.eq(H:text(p.week.edit.label), "Escondido"); T.eq(H.env.FarolDB.weekCard, true, "hiding keeps it on")
            H:click(p.week.edit.toggle); H:click(p.records.edit.toggle); T.eq(H.env.FarolDB.recordLog, true)
            H.ns.Hub.SetHomeEdit(false); H:update(1)
            T.ok(p.week:IsShown() and p.records:IsShown() and not p.who:IsShown())
            T.ok(p.records.farolThin, "no records yet: slim"); T.has(rows(H, p.records), "Nenhum recorde ainda.")
            H.ns.Hub.SetHomeFull(true); H:update(1)
            T.eq(p.week._x, 0); T.ok(p.week._y > p.cards[4]._y, "the week card comes first")
        end
    end },

    { "3.71 classic hub: 9 spots; with 10 full cards the last one leaves and Edit Home says so", function(T, Mock)
        local H, p = login(Mock, { hubNew = false, homeFull = true, weekCard = true, timeline = true, whoCard = true, recordLog = true })
        T.eq(H.ns.Hub.HomeCount(), 10); T.eq(p.farolOut, "chars"); T.ok(not p.chars:IsShown())
        for _, c in ipairs(p.cards) do if c:IsShown() then T.ok(c._y - c:GetHeight() >= -538, "inside the data area") end end
        H.ns.Hub.SetHomeEdit(true); T.eq(H:text(p.chars.edit.label), "Não cabe: esconda outro")
        H:click(p.chars.edit.left); T.eq(H:text(p.records.edit.label), "Não cabe: esconda outro", "now Records is the last one")
        H:click(byKey(p, "gear").edit.toggle); T.eq(p.farolOut, nil, "hiding one makes room")
        H.ns.Hub.SetHomeEdit(false); T.ok(p.chars:IsShown() and p.records:IsShown())
        -- na moderna a janela cresce: todos cabem
        local M, mp = login(Mock, { hubNew = true, homeFull = true, weekCard = true, timeline = true, whoCard = true, recordLog = true })
        T.eq(mp.farolOut, nil); T.ok(mp.chars:IsShown())
        for _, w in ipairs({ 700, 1000, 1300 }) do
            for _, edit in ipairs({ true, false }) do
                M.ns.Hub.SetSize(w, 500); M.ns.Hub.SetHomeEdit(edit)
                for _, c in ipairs(mp.cards) do
                    T.ok(c._y - c:GetHeight() >= -mp:GetHeight(), w .. " " .. c.farolKey .. ": inside the page")
                end
            end
        end
        -- módulo com erro: a Início continua
        M.ns.Who.Rows = function() error("x") end; M.ns.Timeline.WeekRows = function() error("x") end
        M:update(1); T.ok(mp.chars:IsShown()); T.ok(#rows(M, mp.chars) > 0)
    end },
}
