-- Tooltip por item: cada informação mostra só o seu (3.80: nome, dados e uma linha); a opção ou Shift no fundo = tudo;
-- listas limitadas a 5; arrastar e clique direito continuam funcionando sobre os itens.
-- Per-item tooltip: each item shows its own; the option or Shift on the background show everything; lists capped at 5.

local function cellOf(H, key)
    for _, cell in ipairs(H.env.FarolFrame._fontStrings) do
        if cell.farolKey == key and cell:IsShown() then return cell end
    end
end

local function hover(H, key)
    local cell = cellOf(H, key)
    assert(cell, "cell for " .. key)
    H.env.GameTooltip.lines = {}
    cell.hover._scripts.OnEnter(cell.hover)
    return H.strip(table.concat(H.env.GameTooltip.lines, " / "))
end

local function background(H)
    H.env.GameTooltip.lines = {}
    H.env.FarolFrame._scripts.OnEnter(H.env.FarolFrame)
    return H.strip(table.concat(H.env.GameTooltip.lines, " / "))
end

local function full(H)
    H.shift = true
    local text = background(H)
    H.shift = false
    return text
end

return {
    -- Os casos usam um reino e um nome fixos nos dados salvos; na passada "Forever real" eles seguem com essa
    -- identidade (o resto do comportamento real, como o ouro 0 ao sair, continua valendo). Ver test_forever_real.lua.
    fixedIdentity = true,
    { "each item shows only its own details (much smaller tooltip)", function(T, Mock)
        local H = Mock.new():login(); H:update(1)
        local gold = hover(H, "gold")
        T.has(gold, "Ouro = 123g 45s 67c"); T.has(gold, "Ouro por hora")
        T.hasnt(gold, "Latência"); T.hasnt(gold, "Durabilidade"); T.hasnt(gold, "Amigos")
        T.has(gold, "Shift: mais"); T.hasnt(gold, "Arraste"); T.hasnt(gold, "/farol ajuda")
        local durab = hover(H, "durab")
        T.has(durab, "Durabilidade (menor peça) = 15%"); T.has(durab, "[Elmo] = 50%")
        T.hasnt(durab, "Ouro =")
        local ms = hover(H, "ms")
        T.has(ms, "Latência = local 40 ms / mundo 60 ms"); T.has(ms, "FPS = 60")
        local _, gLines = string.gsub(gold, " / ", "")
        local _, fLines = string.gsub(full(H), " / ", "")
        T.ok(gLines < fLines / 2, "item tooltip is less than half of the full one")
    end },

    { "Shift explains the item; the option, or Shift on the background, show the full tooltip", function(T, Mock)
        local H = Mock.new():login(); H:update(1)
        H.shift = true
        local text = hover(H, "gold")
        T.hasnt(text, "Latência ="); T.hasnt(text, "Shift"); T.has(text, H.ns.T("desc_gold"))
        T.has(text, "Clique: abrir Personagens."); T.has(text, "Arraste para mover."); T.has(text, "Clique direito: opções"); T.has(text, "/farol ajuda")
        T.has(background(H), "Latência =", "Shift on the background = full"); T.hasnt(background(H), "Segure Shift")
        H.shift = false
        H:slash("aparencia tooltip")
        T.eq(H.env.FarolDB.tooltipFull, true)
        T.has(hover(H, "gold"), "Latência =", "option = always full"); T.has(hover(H, "gold"), "Clique: abrir Personagens.")
        T.has(background(H), "Latência =")
        H:slash("aparencia tooltip"); T.eq(H.env.FarolDB.tooltipFull, false)
        H:slash("aparencia")
        T.eq(H:text(H.env.FarolApp_tooltipFull.label), "Tooltip completo (todas as informações em qualquer item)")
        H:check(H.env.FarolApp_tooltipFull, true); T.eq(H.env.FarolDB.tooltipFull, true)
        H:slash("aparencia padrao"); T.eq(H.env.FarolDB.tooltipFull, false, "restore defaults")
    end },

    { "3.80 one title, the data and one hint line; the background shows a short summary", function(T, Mock)
        for _, loc in ipairs({ "ptBR", "enUS" }) do
            local H = Mock.new({ locale = loc }):login(); H:update(1)
            for _, key in ipairs(H.ns.ITEM_ORDER) do
                local G = H.env.GameTooltip
                G.lines = {}; H.ns.ShowTooltip(nil, key)
                T.ok(#G.lines >= 2, key)
                local first, second = H.strip(G.lines[1]), H.strip(G.lines[2])
                T.ok(first:gsub("^%s+", "") ~= second:gsub("^%s+", ""), key .. ": the name is not repeated")
                T.ok(H.strip(G.lines[#G.lines]):find("Shift: ", 1, true), key .. ": hint on the last line")
                for i = 1, #G.lines - 1 do T.ok(not G.lines[i]:find("Shift", 1, true), key .. ": only one hint") end
                H.shift = true; G.lines = {}; H.ns.ShowTooltip(nil, key); H.shift = false
                T.has(table.concat(G.lines, "/"), H.ns.T("desc_" .. key), key .. ": Shift explains it")
            end
        end
        local H = Mock.new():login(); H:update(1)
        local bg = background(H)
        for _, s in ipairs({ "Ouro = 123g", "Experiência = ", "Bolsas (livres / total)", "Durabilidade (menor peça) = 15%", "Reset diário em",
                             "Segure Shift para ver todas as informações.", "Arraste para mover.", "Clique direito", "/farol ajuda" }) do T.has(bg, s) end
        T.hasnt(bg, "Latência"); T.ok(#H.env.GameTooltip.lines <= 12)
        H.env.IsPlayerAtEffectiveMaxLevel = function() return true end
        T.has(background(H), "Experiência = Nível máximo"); H.env.IsPlayerAtEffectiveMaxLevel = nil
        -- o próximo reset é o que chega primeiro; leituras que falham nunca quebram o resumo
        H.env.C_DateAndTime.GetSecondsUntilWeeklyReset = function() return 60 end
        T.has(background(H), "Reset semanal em")
        for _, name in ipairs({ "GetMoney", "UnitXP", "UnitXPMax", "GetServerTime" }) do H.env[name] = function() error("blocked") end end
        H.env.C_DateAndTime.GetSecondsUntilWeeklyReset = function() return 0 / 0 end
        H.env.C_DateAndTime.GetSecondsUntilDailyReset = function() error("blocked") end
        bg = background(H); T.has(bg, "Bolsas"); T.has(bg, "Clique direito"); T.has(bg, "Experiência = --"); T.hasnt(bg, "Nível máximo"); T.hasnt(bg, "Reset "); T.hasnt(bg, "nan")
    end },

    { "the open tooltip refreshes for the same item", function(T, Mock)
        local H = Mock.new():login(); H:update(1)
        hover(H, "gold")
        H.env.GameTooltip.lines = {}
        H:update(1)
        local text = H.strip(table.concat(H.env.GameTooltip.lines, " / "))
        T.has(text, "Ouro ="); T.hasnt(text, "Latência", "still the gold tooltip after the refresh")
    end },

    { "right-click and drag over an item still reach the bar", function(T, Mock)
        local H = Mock.new():login({ hub = false }); H:update(1)
        local cell = cellOf(H, "zone")
        cell.hover._scripts.OnMouseUp(cell.hover, "RightButton")
        T.ok(H.env.FarolOptions and H.env.FarolOptions:IsShown(), "right-click over an item opens the options")
        local started, stopped = false, false
        local frame = H.env.FarolFrame
        local start, stop = frame._scripts.OnDragStart, frame._scripts.OnDragStop
        frame._scripts.OnDragStart = function(...) started = true; return start(...) end
        frame._scripts.OnDragStop = function(...) stopped = true; return stop(...) end
        cell.hover._scripts.OnDragStart(cell.hover)
        cell.hover._scripts.OnDragStop(cell.hover)
        T.ok(started and stopped, "drag over an item moves the bar")
    end },

    { "long lists show at most 5 lines and 'and N more'", function(T, Mock)
        local now = os.time()
        local chars = { Garrosh = { gold = 1, level = 30, t = now } }
        for i = 1, 8 do chars["Alt" .. i] = { gold = 1000 * i, level = 10, t = now } end
        local H = Mock.new():login({ chars = { Azralon = chars } }); H:update(1)
        local text = hover(H, "gold")
        local shown = 0
        for _ in string.gmatch(text, "Alt%d %(10%)") do shown = shown + 1 end
        if string.find(text, "Garrosh (30)", 1, true) then shown = shown + 1 end
        T.eq(shown, 5, "5 characters listed (the current one included)")
        T.has(text, "e mais 4", "9 characters - 5 shown")
        H.durability = {}
        for slot = 1, 8 do H.durability[slot] = { 10 + slot, 100 } end
        H:event("UPDATE_INVENTORY_DURABILITY"); H:update(1)
        T.has(hover(H, "durab"), "e mais 3")
    end },

    { "every bar item has tooltip sections; English", function(T, Mock)
        local H = Mock.new({ locale = "enUS" }):login()
        for _, key in ipairs(H.ns.ITEM_ORDER) do
            T.ok(H.ns.TIP_SECTIONS[key], "sections for " .. key)
            H:slash("show " .. key)
        end
        H:update(1)
        for _, key in ipairs(H.ns.ITEM_ORDER) do
            if cellOf(H, key) then T.has(hover(H, key), "Shift: more", key) end
        end
    end },
}
