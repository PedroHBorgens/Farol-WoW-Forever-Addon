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
}
