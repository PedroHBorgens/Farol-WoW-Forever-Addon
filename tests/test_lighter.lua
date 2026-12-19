-- Farol mais leve 2 (3.59): menos trabalho a cada segundo, sem mudar nada do que se vê.
-- - o lixo das bolsas só é relido quando as bolsas mudam (BAG_UPDATE), a lista de guardados muda ou a cada 30 s;
-- - a barra só mede o texto que mudou e só refaz a grade quando os itens, colunas ou larguras mudam;
-- - a Central moderna não veste de novo o que já vestiu (só o novo) e a lateral/os cartões da Início só redesenham
--   quando o que mostram mudou;
-- - um teto de "lixo de memória" por minuto falha o teste se o consumo voltar a subir.
-- Lighter Farol 2 (3.59): less work every second, nothing visible changes.

local function cellsOf(H) return H.env.FarolFrame._fontStrings end
local function count(obj, method)
    local n, orig = { 0 }, obj[method]
    obj[method] = function(self, ...) n[1] = n[1] + 1; return orig(self, ...) end
    return n
end
local function allItems(Mock)
    local list = {}
    for _, k in ipairs(Mock.new():login().ns.ITEM_ORDER) do list[k] = true end
    return list
end
-- Lixo criado (KB) em `seconds` de jogo, com a coleta parada para medir tudo.
local function garbage(H, seconds)
    collectgarbage("collect")
    collectgarbage("stop")
    local before = collectgarbage("count")
    for _ = 1, seconds do H:update(1) end
    local made = collectgarbage("count") - before
    collectgarbage("restart"); collectgarbage("collect")
    return made
end

return {
    { "3.59 junk in bags: read again only when the bags change, the kept list changes or after 30 s", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ items = { junk = true }, hub = false })
        H:update(2)
        local reads = count(H.env.C_Container, "GetContainerItemInfo")
        for _ = 1, 20 do H:update(1) end
        T.eq(reads[1], 0, "20 s without bag changes: the bags are not read")
        T.has(H:bar(), "Lixo 3g 26s (3)", "the bar keeps showing the junk")
        H.bagItems = { [0] = { [1] = { 9001, 8 } } }; H:event("BAG_UPDATE", 0); H:update(1)
        T.ok(reads[1] > 0, "BAG_UPDATE reads them again"); T.has(H:bar(), "Lixo 64s 0c (1)")
        reads[1] = 0
        H.ns.Keep.Set(9001, "Couro Rasgado"); H:update(1)
        T.ok(reads[1] > 0, "a new kept item reads again"); T.has(H:bar(), "Lixo 0", "kept items are not junk")
        reads[1] = 0; for _ = 1, 31 do H:update(1) end
        T.ok(reads[1] > 0, "and every 30 s just in case")
    end },

    { "3.59 the bar only redraws what changed; a new item, size or font redraws the grid", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true, gold = true, clock = true }, hub = false })
        H:update(2)
        local cell = cellsOf(H)[1]
        local moves, texts = count(cell, "SetPoint"), count(cell, "SetText")
        for _ = 1, 10 do H:update(1) end
        T.eq(moves[1], 0, "same items and widths: no cell is moved")
        T.eq(texts[1], 0, "same text: not even the text is set again")
        H.env.GetFramerate = function() return 42.4 end; H:update(1)
        T.eq(moves[1], 0); T.ok(texts[1] > 0, "a new value only changes the text"); T.has(H:bar(), "42 fps")
        H:slash("show xp"); H:update(1)
        T.ok(moves[1] > 0, "a new item rebuilds the grid")
        moves[1] = 0; H:slash("aparencia texto 16"); T.ok(moves[1] > 0, "a new font size measures everything again")
    end },

    { "3.59 modern hub: what is already dressed is not dressed again every second; new rows still are", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ items = allItems(Mock), hub = true, hubNew = true, startPending = false })
        H:slash("central"); H:slash("menu"); H:update(2)
        local Kit = H.ns.Hub.Kit
        local looks, boxes = 0, 0
        local check, box = Kit.CheckLook, Kit.BoxLook
        Kit.CheckLook = function(...) looks = looks + 1; return check(...) end
        Kit.BoxLook = function(...) boxes = boxes + 1; return box(...) end
        for _ = 1, 12 do H:update(1) end
        T.eq(looks, 0, "switches already dressed are left alone"); T.eq(boxes, 0, "text boxes too")
        -- uma caixinha desativada depois continua apagada (repinta só ela)
        local window = H.env.FarolOptions
        local cb
        for _, f in ipairs(H.frames) do
            if f.farolTog and f.farolTogOn and f:IsShown() then cb = f; break end
        end
        T.ok(cb, "a dressed switch on screen")
        cb:Disable(); H:update(1)
        T.eq(cb.farolTog.edge._alpha, 0.4, "disabled = faded, like the game's box")
        cb:Enable(); H:update(1); T.eq(cb.farolTog.edge._alpha, 1)
        -- um botão criado depois (lista que cresceu) ganha o visual no próximo segundo
        local late = H.env.CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
        late:SetText("x"); H:update(1)
        T.eq(late.farolAutoSkin, true, "a button created later is dressed too")
        Kit.CheckLook, Kit.BoxLook = check, box
    end },

    { "3.59 hub sidebar and Home cards only redraw when what they show changes", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true, hubNew = true, startPending = false })
        H:slash("central"); H:update(2)
        local hub = H.env.FarolHub
        local navText = count(hub.nav.timeline.text, "SetText")
        local card = hub.pages.home.cards[1]
        local title = count(card.title, "SetText")
        for _ = 1, 8 do H:update(1) end
        T.eq(navText[1], 0, "sidebar unchanged: not redrawn")
        T.eq(title[1], 0, "Home card unchanged: not redrawn")
        T.eq(hub.nav.timeline.farolOff, true)
        H.ns.Timeline.SetEnabled(true); H:update(1)
        T.eq(hub.nav.timeline.farolOff, false, "turning a section on shows in the sidebar within a second")
        H:slash("lang en"); H:update(1)
        T.eq(H:text(hub.nav.home.text), "Home", "a new language redraws the sidebar")
        T.has(H:text(card.title), "Goals", "and the Home cards")
        H.ns.Timeline.SetEnabled(false)
    end },

    { "3.59 budget: memory garbage per minute stays low with everything shown", function(T, Mock)
        local items = allItems(Mock)
        local bar = Mock.new({ locale = "ptBR" }):login({ items = items, hub = false })
        bar:update(3)
        local kb = garbage(bar, 60)
        T.ok(kb < 1500, string.format("31 items on the bar: %.0f KB per minute (was ~1350 at 0.5 s)", kb))
        local hub = Mock.new({ locale = "ptBR" }):login({ items = items, hub = true, hubNew = true, startPending = false })
        hub:slash("central"); hub:slash("menu"); hub:update(3)
        kb = garbage(hub, 60)
        T.ok(kb < 4000, string.format("modern hub on Settings: %.0f KB per minute (was ~8400 before 3.59)", kb))
    end },
    { "3.60.1 Home craft card: the result is kept and only recomputed when bags, bank, mail, recipes or plans change", function(T, Mock)
        local now = os.time()
        local db = { hub = false, recipeLog = true, mailLog = true,
            recipeMats = { [777] = { t = now, m = { { i = 4242, q = 10 } } } },
            recipeNames = { [777] = { n = "Receita Teste", t = now } }, craftPlans = { { r = 777, n = 1 } } }
        local H = Mock.new({ locale = "ptBR" }):login(db)
        H:update(3)
        local R = H.ns.Recipes
        local first = R.PlanStatuses()
        T.eq(#first, 1); T.eq(first[1].pct, 0, "nothing in the bags: 0%")
        T.ok(R.PlanStatuses() == first, "asked again with nothing changed: the kept result, no new tables")
        H.bagItems = { [0] = { [1] = { 4242, 4 } } }; H:event("BAG_UPDATE", 0); H:update(3)
        local after = R.PlanStatuses()
        T.ok(after ~= first, "the bags changed: computed again")
        T.eq(after[1].pct, 40, "4 of 10 in the bags: 40%")
        R.SetPlan(777, 2)
        T.eq(R.PlanStatuses()[1].pct, 20, "a new plan amount (4 of 20) is computed at once")
        local kept = R.PlanStatuses()
        R.clock = function() return now + 61 end
        T.ok(R.PlanStatuses() ~= kept, "and again after 60 s (letters that expire, names loaded later)")
        R.clock = nil
        R.Clear()
        T.eq(#R.PlanStatuses(), 0, "clearing the recipes clears the card at once")
    end },

    { "3.60.1 budget: modern hub on Home with many characters, letters and craft plans stays light", function(T, Mock)
        local items = allItems(Mock)
        local now, realm = os.time(), Mock.REAL and "-" or "Azralon"
        local db = { items = items, hub = true, hubNew = true, startPending = false, mailLog = true, recipeLog = true,
            whereChars = { [realm] = {} }, mailChars = { [realm] = {} }, recipeMats = {}, craftPlans = {} }
        for c = 1, 12 do
            local name = "Alt" .. string.char(64 + c)
            local b = {}
            for i = 1, 300 do b[1000 + i * 7 + c] = i end
            db.whereChars[realm][name] = { t = now, kt = now, b = b, k = {}, e = {} }
            local l = {}
            for x = 1, 40 do
                local its = {}
                for j = 1, 6 do its[2000 + x * 10 + j] = j end
                l[x] = { x = now + 86400 * 10, g = 100, i = its }
            end
            db.mailChars[realm][name] = { t = now, l = l }
        end
        for i = 1, 10 do
            local m = {}
            for j = 1, 6 do m[j] = { i = 1000 + j * 7 + 1, q = j } end
            db.recipeMats[100000 + i] = { t = now, m = m }
            db.craftPlans[i] = { r = 100000 + i, n = 5 }
        end
        local H = Mock.new({ locale = "ptBR" }):login(db)
        H:slash("central"); H:update(3)
        local kb = garbage(H, 60)
        T.ok(kb < 5000, string.format("Home with 10 craft plans: %.0f KB per minute (was ~475000 before 3.60.1)", kb))
    end },
    { "3.60.2 quest log: read once and kept until the game says it changed (or 30 s), however many places ask", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ items = { quests = true }, hub = true, hubNew = true, startPending = false })
        H.quests = {}
        for i = 1, 20 do H.quests[i] = { title = "Missão " .. i, level = 20, have = 1, need = 5 } end
        H:slash("central"); H:slash("aviso missoes on"); H:update(2)
        local reads = count(H.env.C_QuestLog, "GetInfo")
        H:update(1); reads[1] = 0 -- trocar a função conta como mudança para o simulador: uma leitura
        for _ = 1, 20 do H:update(1) end
        T.eq(reads[1], 0, "bar, Home card and warnings for 20 s with the log unchanged: not read again")
        T.has(H:bar(), "Missões 20/20")
        H.quests[21] = { title = "Nova", level = 20 }; H:update(1)
        T.ok(reads[1] > 0 and reads[1] <= 21, "the log changed (QUEST_LOG_UPDATE): read once")
        T.has(H:bar(), "Missões 21/")
        reads[1] = 0
        for _ = 1, 31 do H:update(1) end
        T.ok(reads[1] > 0 and reads[1] <= 21 * 2, "and once every 30 s just in case")
    end },
    { "3.60.3 Recipes page: the recipe list is kept between seconds; a new reading, forgetting a character or 60 s rebuild it", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" })
        H.trade = { prof = { 171, "Alquimia", 112, 150 }, recipes = {} }
        for i = 1, 300 do H.trade.recipes[i] = { 1300000 + i, "Receita " .. i, true, 279000 + i, { { 2318, 2 } } } end
        H:login({ items = { fps = true }, hub = true, hubNew = true, startPending = false, recipeLog = true })
        H:event("TRADE_SKILL_SHOW"); H:event("TRADE_SKILL_LIST_UPDATE"); H:update(1); H:event("TRADE_SKILL_CLOSE")
        H:slash("central"); H.ns.Hub.Select("recipes"); H:update(2)
        local R = H.ns.Recipes
        local first = R.List("all", "")
        T.eq(#first, 300); T.ok(R.List("all", "") == first, "same list until something changes")
        T.has(H:text(H.env.FarolHubHead.state), "300")
        local kb = garbage(H, 30)
        T.ok(kb < 2000, string.format("Recipes page with 300 recipes for 30 s: %.0f KB (was ~5700 before 3.60.3)", kb))
        H.trade.recipes[301] = { 1300301, "Receita nova", true, 279301, { { 2318, 1 } } }
        H:event("TRADE_SKILL_SHOW"); H:event("TRADE_SKILL_LIST_UPDATE"); H:update(1); H:event("TRADE_SKILL_CLOSE")
        T.eq(#R.List("all", ""), 301, "a new reading rebuilds the list")
        H.ns.Hub.Select("recipes")
        T.has(H:text(H.env.FarolHubHead.state), "301", "the section header shows the new count")
        T.eq(#R.List("all", "receita nova"), 1, "a search is never cached")
        local me, realm = H.ns.CurrentCharacter()
        local entry = R.Take(realm, me)
        T.eq(#R.List("all", ""), 0, "forgetting the character empties it")
        R.Put(realm, me, entry); T.eq(#R.List("all", ""), 301, "and Undo brings it back")
        local now = os.time(); R.clock = function() return now end
        local kept = R.List("all", ""); T.ok(R.List("all", "") == kept)
        R.clock = function() return now + 61 end
        T.ok(R.List("all", "") ~= kept, "rebuilt after 60 s (names the game loaded later)")
    end },
    { "3.60.3 Reputations: the faction math is kept until a new reading, a cleared log, another day or 30 s", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" })
        H.factions = {
            { name = "Guarda do Vale", reaction = 6, min = 9000, max = 21000, value = 13200, id = 72 },
            { name = "Mercadores do Porto", reaction = 4, min = 0, max = 3000, value = 500, id = 21 },
        }
        local day = os.time({ year = 2026, month = 11, day = 26, hour = 12 })
        H:load(); H.ns.Reputation.clock = function() return day end
        H.env.FarolDB = { items = { fps = true }, hub = true, hubNew = true, startPending = false, repLog = true }
        H:event("ADDON_LOADED", "Farol"); H:event("PLAYER_ENTERING_WORLD", true, false); H:update(6)
        local Rep = H.ns.Reputation
        local stats = 0; local orig = Rep.Stats
        Rep.Stats = function(...) stats = stats + 1; return orig(...) end
        H:slash("central"); H.ns.Hub.Select("reps"); H:update(1); stats = 0
        for _ = 1, 20 do H:update(1) end
        T.eq(stats, 0, "Reputations page for 20 s with nothing new: no faction is counted again")
        T.ok(Rep.Count() == 2)
        local before = Rep.List("all")
        H.factions[2].value = 900; H:event("UPDATE_FACTION"); H:update(6)
        local after = Rep.List("all")
        T.ok(after ~= before, "a new reading counts again")
        local gain = 0; for _, r in ipairs(after) do if r.e.id == 21 then gain = r.s.today end end
        T.eq(gain, 400, "with the new gain")
        T.ok(Rep.List("all") == after)
        H.ns.Reputation.clock = function() return day + 86400 end
        T.ok(Rep.List("all") ~= after, "another day counts again")
        local kept = Rep.List("week"); Rep.Clear()
        T.ok(Rep.List("week") ~= kept, "clearing the log counts again")
    end },
    { "3.62.1 professions and hearthstone place: read once and kept until the game says they changed (or 30/60 s)", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" })
        H.profs = { { "Culinária", 200, 225, false }, { "Mineração", 100, 150, true } }
        H.bind = "Vila do Farol"
        H:login({ items = { prof = true, hearth = true }, hub = true, hubNew = true, startPending = false })
        H:slash("central"); H:update(2)
        local profReads, bindReads = 0, 0
        local gp, gb = H.env.GetProfessionInfo, H.env.GetBindLocation
        H.env.GetProfessionInfo = function(...) profReads = profReads + 1; return gp(...) end
        H.env.GetBindLocation = function(...) bindReads = bindReads + 1; return gb(...) end
        H:update(1); profReads, bindReads = 0, 0 -- trocar a função conta como mudança para o simulador
        for _ = 1, 20 do H:update(1) end
        T.eq(profReads, 0, "bar, Home and warnings for 20 s: professions not read again")
        T.eq(bindReads, 0, "nor the hearthstone place")
        T.has(H:bar(), "Mineração 100/150"); T.has(H:bar(), "Vila do Farol")
        H.profs[2][2] = 101; H:update(1) -- o jogo avisa (SKILL_LINES_CHANGED)
        T.has(H:bar(), "Mineração 101/150", "a skill point shows on the next second")
        H.bind = "Porto Novo"; H:update(1) -- HEARTHSTONE_BOUND
        T.has(H:bar(), "Porto Novo", "a new place shows on the next second")
        profReads, bindReads = 0, 0
        for _ = 1, 61 do H:update(1) end
        T.ok(profReads > 0 and profReads <= 2 * 3, "professions read again every 30 s just in case")
        T.ok(bindReads > 0 and bindReads <= 2, "the place every 60 s")
        H.hearthCD = { H.now, 3600 }; H:update(1)
        T.has(H:bar(), "Porto Novo · ", "the cooldown still counts down")
    end },
    { "3.62.1 quest log: a burst of QUEST_LOG_UPDATE reads at most once every 2 s; accepting a quest reads at once", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ items = { quests = true }, hub = false })
        H.quests = {}
        for i = 1, 10 do H.quests[i] = { title = "Missão " .. i, level = 20, have = 1, need = 5 } end
        H:update(3)
        local reads = 0; local orig = H.ns.Quests.Read
        local log = H.env.C_QuestLog; local gi = log.GetNumQuestLogEntries
        log.GetNumQuestLogEntries = function(...) reads = reads + 1; return gi(...) end
        H:update(3); reads = 0
        for i = 1, 10 do H.quests[1].have = i % 5; H:event("QUEST_LOG_UPDATE"); H:update(0.5) end
        T.ok(reads >= 1 and reads <= 3, "10 updates in 5 s: read at most once every 2 s (" .. reads .. ")")
        H:update(3); reads = 0
        H.quests[11] = { title = "Nova", level = 20 }; H:event("QUEST_ACCEPTED"); H:update(1)
        T.has(H:bar(), "Missões 11/", "a new quest shows on the next second")
        T.ok(orig ~= nil)
    end },
    { "3.62.1 Home: the date of the last warning is formatted once a minute, not every second", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true, hubNew = true, startPending = false },
            { warnHistory = { { text = "Bolsas quase cheias", t = os.time() - 120 } } })
        H:slash("central"); H:update(2)
        local calls = 0; local orig = H.ns.FormatWhen
        H.ns.FormatWhen = function(...) calls = calls + 1; return orig(...) end
        for _ = 1, 20 do H:update(1) end
        T.ok(calls <= 2, "20 s on Home: the date formatted at most once per minute (" .. calls .. ")")
        H.ns.FormatWhen = orig
    end },
}
