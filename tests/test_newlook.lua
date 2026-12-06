-- Visual novo da Central em prévia (3.53): arte própria arredondada, ícones de linha das seções, a Início que se
-- reorganiza pelo tamanho da janela (2, 3 ou 4 colunas) e a alça que muda o tamanho de verdade. Desligado (regra 8).
-- New hub look in preview: own rounded art, line icons, a Home page that rearranges by window size, real resizing.

local MEDIA = "Interface\\AddOns\\Farol\\Media\\"
local function Login(Mock, extra, opts)
    local saved = { items = { fps = true }, hub = true, startPending = false }
    for k, v in pairs(extra or {}) do saved[k] = v end
    return Mock.new(opts):login(saved)
end
local function X(f) return f._x end
local function Y(f) return f._y end

return {
    { "3.53 off by default (rule 8); saved size and switch are validated", function(T, Mock)
        local H = Login(Mock, nil, { locale = "enUS" })
        T.eq(H.env.FarolDB.hubNew, false, "new look off by default")
        T.eq(H.env.FarolDB.hubW, 1000); T.eq(H.env.FarolDB.hubH, 682)
        H:slash("central")
        local hub = H.env.FarolHub
        T.eq(hub.farolLook, nil, "nothing of the new look is created while it is off")
        T.eq(H.env.FarolHubNavhome.icon._texture, "Interface\\Icons\\INV_Misc_Map_01", "usual icons")
        T.ok(H.env.FarolHubHeadLook:IsShown(), "the switch is on the Home header")
        T.eq(H.env.FarolHubHeadLook.farolOn, false)
        T.has(H.env.FarolHubHead.lookLabel._text, "New look (preview)")
        T.ok(not H.env.FarolHubTextBigger:IsShown(), "text size only with the new look")
        H.ns.Hub.Select("tasks"); T.ok(not H.env.FarolHubHeadLook:IsShown(), "only on Home")
        for _, bad in ipairs({ "x", 0 / 0, math.huge, -5, 99999, 12 }) do
            local B = Login(Mock, { hubNew = bad, hubW = bad, hubH = bad })
            T.eq(B.env.FarolDB.hubNew, false, "bad switch: " .. tostring(bad))
            T.eq(B.env.FarolDB.hubW, 1000, "bad width: " .. tostring(bad)); T.eq(B.env.FarolDB.hubH, 682, "bad height: " .. tostring(bad))
        end
        local U = Mock.new():login({ items = { fps = true }, hub = true })
        T.eq(U.env.FarolDB.hubNew, false, "rule 8: whoever updates keeps the usual look")
    end },

    { "3.53 turning it on: rounded art, line icons, cards with a title band; off brings everything back", function(T, Mock)
        local H = Login(Mock, nil, { locale = "ptBR" })
        H:slash("central")
        local hub, home = H.env.FarolHub, H.env.FarolHub.pages.home
        local oldX = X(home.cards[2])
        H:click(H.env.FarolHubHeadLook)
        T.eq(H.env.FarolDB.hubNew, true); T.has(H:lastMsg(), "Visual novo (prévia) ligado")
        T.ok(hub.farolLook, "window art created")
        T.eq(hub.farolLook.fill.parts[1]._texture, MEDIA .. "Round"); T.eq(hub.farolLook.edge.parts[5]._texture, MEDIA .. "RoundEdge")
        T.eq(hub.farolLook.shadow.parts[9]._texture, MEDIA .. "Shadow")
        T.eq(hub._bgAlpha, 0, "the game's dialog frame is hidden"); T.ok(not hub.backing:IsShown())
        T.eq(H.env.FarolHubNavhome.icon._texture, MEDIA .. "Icons", "line icons in the sidebar")
        T.eq(H.env.FarolHubHead.icon._texture, MEDIA .. "Icons")
        for i, card in ipairs(home.cards) do
            T.ok(card.farolNew, "card " .. i .. " in the new look"); T.ok(card.farolLook.icon:IsShown(), "icon in the title band " .. i)
        end
        T.ok(home.hero.farolNew and home.chars.farolNew)
        -- 3.53.1: o título fica à esquerda (com largura, o jogo centraliza quando o lado não é dito)
        for _, card in ipairs(home.cards) do T.eq(card.title._justify, "LEFT", "card title on the left") end
        T.eq(home.hero.title._justify, "LEFT"); T.eq(home.chars.title._justify, "LEFT")
        T.ok(H.env.FarolHubTextBigger:IsShown() and H.env.FarolHubTextSmaller:IsShown(), "text size next to the switch")
        T.has(H.env.FarolHubHead.textSize._text, "Letra 100%")
        H:click(H.env.FarolHubTextBigger); T.eq(H.env.FarolDB.hubScale, 1.1); T.has(H.env.FarolHubHead.textSize._text, "Letra 110%")
        H:click(H.env.FarolHubTextSmaller); H:click(H.env.FarolHubTextSmaller); T.eq(H.env.FarolDB.hubScale, 0.9)
        -- Desliga: tudo como antes
        H:click(H.env.FarolHubHeadLook)
        T.eq(H.env.FarolDB.hubNew, false); T.has(H:lastMsg(), "desligado")
        T.eq(hub._bgAlpha, 1); T.ok(hub.backing:IsShown())
        T.eq(H.env.FarolHubNavhome.icon._texture, "Interface\\Icons\\INV_Misc_Map_01")
        T.ok(not hub.farolLook.fill.parts[1]:IsShown(), "rounded art hidden")
        for _, card in ipairs(home.cards) do T.ok(not card.farolNew and not card.farolLook.icon:IsShown()) end
        T.eq(X(home.cards[2]), oldX, "cards back in the usual place"); T.eq(hub:GetWidth(), 1000); T.eq(hub:GetHeight(), 682)
        T.ok(not H.env.FarolHubTextBigger:IsShown())
    end },

    { "3.53 the window really changes size: 3, 4 or 2 columns, never squeezed, collapsing gives the cards more room", function(T, Mock)
        local H = Login(Mock, { hubNew = true })
        H:slash("central")
        local hub, home, Hub = H.env.FarolHub, H.env.FarolHub.pages.home, H.ns.Hub
        T.eq(hub:GetWidth(), 1000); T.eq(hub:GetHeight(), 682)
        T.eq(home:GetWidth(), 770, "data area of the default size")
        local c = home.cards
        T.eq(c[1]:GetWidth(), 250); T.eq(X(c[2]), 260); T.eq(X(c[4]), 0, "3 columns: 4th card on the 2nd row")
        T.eq(Y(c[4]), Y(c[1]) - 152)
        -- Larga: 4 colunas; a última linha (2 cartões) estica para não deixar buraco
        Hub.SetSize(1300, 700)
        T.eq(H.env.FarolDB.hubW, 1300); T.eq(home:GetWidth(), 1070)
        T.eq(X(c[4]), 3 * (c[1]:GetWidth() + 10), "4 columns")
        T.eq(c[5]:GetWidth(), 530); T.eq(X(c[6]), 540); T.eq(Y(c[6]), Y(c[1]) - 152)
        -- Estreita: 2 colunas, a sessão em 2 linhas e a altura sobe até caber
        Hub.SetSize(760, 600)
        T.eq(hub:GetWidth(), 760); T.eq(home:GetWidth(), 530)
        T.eq(X(c[2]), c[1]:GetWidth() + 10); T.eq(X(c[3]), 0, "2 columns")
        T.eq(hub:GetHeight(), Hub.HomeNeed(2) + 144, "never shorter than Home needs")
        T.eq(Y(home.stats[3].label), -38 - 38, "4 numbers in 2 rows")
        Hub.SetSize(100, 100); T.eq(hub:GetWidth(), Hub.MinWidth(), "minimum width: 2 cards side by side")
        Hub.SetSize(5000, 5000); T.eq(hub:GetWidth(), 1800); T.eq(hub:GetHeight(), 1200)
        -- Recolher: a janela fica igual e a área dos dados cresce
        Hub.SetSize(1000, 682)
        H:click(H.env.FarolHubCollapse)
        T.eq(hub:GetWidth(), 1000, "same window"); T.eq(home:GetWidth(), 924, "more room for the cards")
        T.ok(c[1]:GetWidth() > 250, "wider cards")
        H:click(H.env.FarolHubCollapse); T.eq(home:GetWidth(), 770)
        -- Outras telas (ainda no visual de sempre) acompanham com zoom
        Hub.SetSize(1300, 900)
        H.ns.Hub.Select("chars"); T.ok(hub.pages.chars:GetScale() > 1.3, "characters page zoomed with the window")
        H.ns.Hub.Select("notes"); T.ok(H.env.FarolNotes:GetScale() > 1.2, "docked window zoomed with the window")
        H.ns.Hub.Select("home")
    end },

    { "3.53 the handle changes the size (not the scale); double-click goes back; the size is saved", function(T, Mock)
        local H = Login(Mock, { hubNew = true })
        H:slash("central")
        local grip = H.env.FarolHubResize
        local cx, cy = 500, 500
        H.env.GetCursorPosition = function() return cx, cy end
        grip._scripts.OnMouseDown(grip)
        cx, cy = 700, 400
        H:update(0.1)
        grip._scripts.OnMouseUp(grip)
        T.eq(H.env.FarolDB.hubW, 1200); T.eq(H.env.FarolDB.hubH, 782); T.eq(H.env.FarolDB.hubScale, 1, "the text size stays")
        T.eq(H.env.FarolHub:GetWidth(), 1200)
        grip._scripts.OnEnter(grip); T.has(table.concat(H.env.GameTooltip.lines, " "), "1200 x 782", "tooltip shows the size")
        grip._scripts.OnDoubleClick(grip); T.eq(H.env.FarolDB.hubW, 1000); T.eq(H.env.FarolDB.hubH, 682)
        -- Erro do jogo ao ler o cursor: nada muda, sem erro
        grip._scripts.OnMouseDown(grip)
        H.env.GetCursorPosition = function() error("blocked") end
        H:update(0.1); grip._scripts.OnMouseUp(grip)
        T.eq(H.env.FarolDB.hubW, 1000)
        H.env.FarolDB.hubW = 1400
        local R = Mock.new():login({ items = { fps = true }, hub = true, startPending = false, hubNew = true, hubW = 1400, hubH = 700 })
        R:slash("central"); T.eq(R.env.FarolHub:GetWidth(), 1400, "saved size used on the next login")
    end },

    { "3.53 command: /farol central visual on|off; usage for anything else", function(T, Mock)
        local H = Login(Mock, { hub = false }, { locale = "enUS" })
        H:slash("central visual on")
        T.eq(H.env.FarolDB.hubNew, true); T.eq(H.env.FarolDB.hub, true, "turns the hub on too"); T.ok(H.env.FarolHub:IsShown())
        H:slash("central visual off"); T.eq(H.env.FarolDB.hubNew, false)
        H:slash("central visual"); T.eq(H.env.FarolDB.hubNew, true, "alone: switches")
        H:slash("central visual talvez"); T.has(H:lastMsg(), "usage: /farol central visual on | off"); T.eq(H.env.FarolDB.hubNew, true)
    end },
}
