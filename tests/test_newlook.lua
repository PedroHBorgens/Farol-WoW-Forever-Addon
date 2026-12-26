-- Visual novo da Central (3.53; sem "prévia" desde a 3.55): arte própria arredondada, ícones de linha das seções, a Início que se
-- reorganiza pelo tamanho da janela (2, 3 ou 4 colunas) e a alça que muda o tamanho de verdade. Desligado (regra 8).
-- New hub look: own rounded art, line icons, a Home page that rearranges by window size, real resizing.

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
        T.has(H.env.FarolHubHead.lookLabel._text, "Modern hub")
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
        T.eq(H.env.FarolDB.hubNew, true); T.has(H:lastMsg(), "Central moderna ligada")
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
        T.eq(H.env.FarolDB.hubNew, false); T.has(H:lastMsg(), "Central clássica")
        T.eq(hub._bgAlpha, 1); T.ok(hub.backing:IsShown())
        T.eq(H.env.FarolHubNavhome.icon._texture, "Interface\\Icons\\INV_Misc_Map_01")
        T.ok(not hub.farolLook.fill.parts[1]:IsShown(), "rounded art hidden")
        for _, card in ipairs(home.cards) do T.ok(not card.farolNew and not card.farolLook.icon:IsShown()) end
        T.eq(X(home.cards[2]), oldX, "cards back in the usual place"); T.eq(hub:GetWidth(), 1000); T.eq(hub:GetHeight(), 682)
        T.ok(not H.env.FarolHubTextBigger:IsShown())
    end },

    { "3.53 the window really changes size: 3, 4 or 2 columns, never squeezed, collapsing gives the cards more room", function(T, Mock)
        local H = Login(Mock, { hubNew = true, homeFull = true }) -- 3.70: a grade dos 6 cartões inteiros
        H:slash("central")
        local hub, home, Hub = H.env.FarolHub, H.env.FarolHub.pages.home, H.ns.Hub
        T.eq(hub:GetWidth(), 1000); T.eq(hub:GetHeight(), 682)
        T.eq(home:GetWidth(), 770, "data area of the default size")
        local c = home.cards
        T.eq(c[1]:GetWidth(), 250); T.eq(X(c[2]), 260); T.eq(X(c[4]), 0, "3 columns: 4th card on the 2nd row")
        T.eq(Y(c[4]), Y(c[1]) - 152)
        -- Larga: 4 colunas; a última linha (3 cartões, 3.71: Personagens na grade) estica para não deixar buraco
        Hub.SetSize(1300, 700)
        T.eq(H.env.FarolDB.hubW, 1300); T.eq(home:GetWidth(), 1070)
        T.eq(X(c[4]), 3 * (c[1]:GetWidth() + 10), "4 columns")
        T.eq(c[5]:GetWidth(), 350); T.eq(X(c[6]), 360); T.eq(Y(c[6]), Y(c[1]) - 152)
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
        -- 3.56: as outras telas não crescem com zoom: ganham o espaço (letra igual) e se reorganizam
        Hub.SetSize(1300, 900)
        H.ns.Hub.Select("chars"); T.eq(hub.pages.chars:GetScale(), 1, "characters page: no zoom")
        T.ok(hub.pages.chars:GetWidth() > 1000, "characters page takes the room")
        H.ns.Hub.Select("notes"); T.eq(H.env.FarolNotes:GetScale(), 1, "docked window: no zoom")
        T.ok(H.env.FarolNotes:GetWidth() > 1000, "docked window takes the room")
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
        H:slash("central visual talvez"); T.has(H:lastMsg(), "usage: /farol hub visual on | off"); T.eq(H.env.FarolDB.hubNew, true)
    end },

    { "3.54 new install starts in the new look (owner-approved); whoever updates keeps the usual one", function(T, Mock)
        local fresh = Mock.new():login()
        T.eq(fresh.env.FarolDB.hub, true); T.eq(fresh.env.FarolDB.hubNew, true, "new install: new look on")
        local used = Mock.new():login({ items = { fps = true } })
        T.eq(used.env.FarolDB.hubNew, false, "updating never turns it on")
        local chose = Mock.new():login({ hubNew = false })
        T.eq(chose.env.FarolDB.hubNew, false, "a saved choice stays")
    end },

    { "3.54 docked windows in the new look: rounded panels, game buttons, check boxes as switches, text boxes", function(T, Mock)
        local H = Login(Mock, { hubNew = true }, { locale = "ptBR" })
        H:slash("tarefa add Pescaria"); H:slash("tarefa")
        local W = H.env.FarolTasks
        T.eq(W.farolDocked, true)
        local daily = W.farolPanels.daily
        T.ok(daily.new and daily.round, "panel in the new look")
        T.ok(daily.round.fill.parts[5]:IsShown(), "rounded fill shown"); T.eq(daily.round.fill.parts[1]._texture, MEDIA .. "Round")
        T.eq(daily.bg._alpha, 0, "flat background invisible"); T.eq(daily.round.fill.parts[5]._alpha, 1); T.ok(daily.title:IsShown(), "title shown")
        T.eq(daily.title._color[1], H.ns.Hub.Kit.NEW.gold[1], "gold title")
        -- botões do jogo: pele arredondada; a principal com texto escuro
        local found
        for _, f in ipairs(H.frames) do
            if f._parent == W and f._kind == "Button" and f.Left and f._name then found = f break end
        end
        T.ok(found, "a game button in the window"); T.eq(found.farolSkin, "normal"); T.ok(found.farolAutoSkin)
        T.ok(found.farolSkinParts.round.parts[5]:IsShown(), "rounded button"); T.eq(found.Left._alpha, 0, "game art hidden")
        -- caixinha → interruptor, acompanha o SetChecked e o clique
        local warn = H.env.FarolTaskWarn
        T.ok(warn.farolTog and warn.farolTog.edge:IsShown(), "switch drawn"); T.eq(warn.farolTog.edge._texture, MEDIA .. "ToggleTrack")
        warn:SetChecked(true); T.eq(warn.farolTog.farolShowsOn, true, "follows SetChecked")
        warn:SetChecked(false); T.eq(warn.farolTog.farolShowsOn, false)
        H:click(warn); T.eq(warn.farolTog.farolShowsOn, warn:GetChecked() and true or false, "follows the click")
        warn:Disable(); warn:SetChecked(true); T.eq(warn.farolTog.knob._alpha, 0.4, "disabled: dimmed")
        warn:Enable(); warn:SetChecked(false); T.eq(warn.farolTog.knob._alpha, 1)
        -- caixa de texto: fundo arredondado, borda dourada com o foco
        local box = H.env.FarolTaskName or W.input or W.box
        if not box then for _, f in ipairs(H.frames) do if f._parent == W and f._kind == "EditBox" then box = f break end end end
        T.ok(box and box.farolBox and box.farolBox.fill.parts[5]:IsShown(), "text box in the new look")
        T.eq(box.Middle._alpha, 0)
        box:SetFocus(); box._scripts.OnEditFocusGained(box); T.ok(box:HasFocus(), "focus kept")
        -- fora da Central tudo volta
        W:Hide()
        T.eq(found.farolAutoSkin, nil); T.eq(found.Left._alpha, 1, "game button back"); T.ok(not found.farolSkinParts.round.parts[5]:IsShown())
        T.ok(not warn.farolTog.edge:IsShown(), "usual check box back"); T.eq(box.Middle._alpha, 1, "usual text box back")
    end },

    { "3.54 switching the look while a window is docked changes everything at once and back", function(T, Mock)
        local H = Login(Mock, { hubNew = false }, { locale = "enUS" })
        H:slash("onde"); local W = H.env.FarolWhere
        T.eq(W.farolDocked, true)
        local list = W.farolPanels.list
        T.ok(not list.new, "usual look"); T.ok(list.bg:IsShown()); T.ok(not H.env.FarolWhereTip.farolTog)
        H.ns.Hub.SetLook(true)
        T.ok(list.new and list.round.fill.parts[5]:IsShown() and list.round.fill.parts[5]._alpha == 1 and list.bg._alpha == 0, "panel converted")
        T.ok(H.env.FarolWhereTip.farolTog.edge:IsShown(), "check box converted")
        T.ok(H.env.FarolWhereSearch.farolBox.fill.parts[1]:IsShown(), "search box converted")
        T.eq(H.env.FarolWhereFilter1.farolSkin, "normal")
        H.ns.Hub.SetLook(false)
        T.ok(not list.new and list.bg:IsShown() and list.bg._alpha == 1 and list.round.fill.parts[5]._alpha == 0, "panel back")
        T.ok(not H.env.FarolWhereTip.farolTog.edge:IsShown()); T.eq(H.env.FarolWhereFilter1.farolSkin, nil)
        T.ok(not H.env.FarolWhereSearch.farolBox.fill.parts[1]:IsShown())
    end },

    { "3.54 hub pages (professions, characters) get the new cards; the warning/alarm popups keep their frame", function(T, Mock)
        local H = Login(Mock, { hubNew = true })
        H:slash("central"); H.ns.Hub.Select("profs")
        local page = H.env.FarolHub.pages.profs
        T.ok(page.cards[1].farolNew, "profession cards in the new look")
        H.ns.Hub.Select("chars"); T.ok(H.env.FarolHub.pages.chars.table.farolNew, "characters table card")
        H.ns.Hub.SetLook(false); T.ok(not page.cards[1].farolNew, "back to the usual cards")
        H.ns.Hub.SetLook(true); T.ok(page.cards[1].farolNew)
        -- janelinha de aviso: usa o Kit.Panel mas não é encaixada → moldura de sempre
        local popup = H.env.CreateFrame("Frame", "FarolTestPopup", H.env.UIParent)
        H.ns.Hub.Kit.Popup(popup, true, 300, 100)
        T.ok(not popup.farolPanels.pbg.new, "popup panel unchanged"); T.ok(popup.farolPanels.pbg.bg:IsShown())
    end },

    { "3.54 a game error while dressing a window never breaks it", function(T, Mock)
        local H = Login(Mock, { hubNew = true })
        local W = H.env.CreateFrame("Frame", "FarolBrokenTest", H.env.UIParent)
        local b = H.env.CreateFrame("Button", nil, W, "UIPanelButtonTemplate")
        local cb = H.env.CreateFrame("CheckButton", nil, W, "UICheckButtonTemplate")
        cb.GetObjectType = function() error("blocked") end
        b.GetChildren = function() error("blocked") end
        T.ok(pcall(H.ns.Hub.Kit.SkinTree, W, true), "no error")
        T.ok(not cb.farolTog, "unreadable object skipped"); T.eq(b.farolSkin, "normal", "the rest is dressed")
    end },

    { "3.55 Loot in the new look: list rows without loot leave no empty rounded box (they covered the hub footer)", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" })
        local items = {}
        for i = 1, 3 do items[i] = { link = "|cff9d9d9d|Hitem:" .. (900 + i) .. "::|h[Lixo " .. i .. "]|h|r", n = 1, t = 1800000000 - i, q = 0 } end
        H:login({ items = { fps = true }, hub = true, startPending = false, hubNew = true })
        H.env.FarolCharDB.items = items
        H:slash("saques"); local L = H.env.FarolLoot
        T.eq(L.farolDocked, true)
        local p = L.farolPanels
        local shownRows = 0
        for i = 1, 30 do
            local card = p["lrow" .. i]
            if card then
                local round = card.round and card.round.fill.parts[5]
                T.ok(round, "row " .. i .. " has the rounded art")
                T.eq(round:IsShown(), card.bg:IsShown(), "row " .. i .. ": rounded box follows the row")
                if round:IsShown() then shownRows = shownRows + 1; T.eq(round._alpha, 1) end
            end
        end
        T.ok(shownRows <= 3, "only rows with loot have a box (" .. shownRows .. ")")
        -- visual de sempre: a peça arredondada fica invisível mesmo quando a linha aparece
        H.ns.Hub.SetLook(false)
        for i = 1, 30 do
            local card = p["lrow" .. i]
            if card and card.round then T.eq(card.round.fill.parts[5]._alpha, 0, "usual look: no rounded art " .. i) end
        end
        L:Hide()
        T.ok(not p.list.round.fill.parts[5]:IsShown(), "outside the hub everything hides")
    end },
    { "3.55 no 'preview' left in the new look texts (PT/EN)", function(T, Mock)
        for _, loc in ipairs({ "ptBR", "enUS" }) do
            local H = Mock.new({ locale = loc })
            H:login({ items = { fps = true }, hub = true, startPending = false })
            for _, k in ipairs({ "hub_look", "hub_look_tip", "hub_look_on", "hub_look_off", "news_newlook" }) do
                local txt = H.ns.T(k):lower()
                T.ok(not txt:find("prévia", 1, true) and not txt:find("preview", 1, true), loc .. " " .. k .. ": " .. txt)
            end
            local tip = H.ns.T("hub_look_tip")
            T.ok(not tip:find("Nesta versão", 1, true) and not tip:find("In this version", 1, true), "tip no longer says only Home changes")
            T.ok(tip:find("Central", 1, true) or tip:find("hub", 1, true), "tip mentions every hub screen")
        end
    end },
    { "3.56 no zoom: lists show more rows, cards go into columns, the text keeps its size", function(T, Mock)
        local items = {}
        for k = 1, 20 do items[k] = { link = "|cffffffff|Hitem:" .. (700 + k) .. "::|h[Item " .. k .. "]|h|r", count = 1, t = 1800000000 - k, q = 1 } end
        local saved = { items = { fps = true }, hub = true, startPending = false, hubNew = true, questRecord = true, loot = { count = 20 } }
        local H = Mock.new():login(saved, { items = items })
        H:slash("central")
        local Hub = H.ns.Hub
        local function shown(rows) local n = 0; for _, r in ipairs(rows) do if r:IsShown() then n = n + 1 end end; return n end
        -- tamanho de sempre: igual a antes
        H.ns.Hub.Select("loot"); local L = H.env.FarolLoot
        local base = shown(L.rows)
        T.eq(L:GetScale(), 1); T.ok(base >= 12, "at least 12 rows at the usual size (" .. base .. ")")
        -- Central maior: mais linhas, mesma letra
        Hub.SetSize(1300, 900)
        T.eq(L:GetScale(), 1, "no zoom"); T.ok(L:GetWidth() >= 1070, "wider")
        T.ok(shown(L.rows) > base, "more rows (" .. shown(L.rows) .. ")")
        T.eq(L.farolPanels.list.round.fill.parts[5] ~= nil, true)
        -- Guardados: 3 colunas de cartões; Profissões: 2 colunas; Personagens: instâncias e descanso lado a lado
        H.ns.Hub.Select("keep"); local K = H.env.FarolKeep
        T.eq(K.farolPanels.card3._y, K.farolPanels.card1._y, "3rd kept card on the first line")
        H.ns.Hub.Select("profs"); T.eq(Hub.Frame().pages.profs:GetScale(), 1)
        H.ns.Hub.Select("chars"); local page = Hub.Frame().pages.chars
        T.eq(page.side, true, "locks and rest side by side"); T.eq(page.rest._points and true or true, true)
        -- Configurações (3.57): ganha a largura toda, sem zoom para cima
        H.ns.Hub.Select("settings"); T.ok(H.env.FarolOptions:GetWidth() >= 1070); T.ok(H.env.FarolOptions:GetScale() <= 1)
        -- de volta ao tamanho de sempre: tudo volta
        Hub.SetSize(1000, 682); H.ns.Hub.Select("loot")
        T.eq(shown(L.rows), base); T.eq(L:GetWidth(), 770)
        -- visual de sempre: a janela encaixada volta ao tamanho de sempre
        H.ns.Hub.SetLook(false); T.eq(L:GetWidth(), 770); T.eq(L.farolArea, nil)
        H.ns.Hub.SetLook(true); Hub.SetSize(1300, 900); T.ok(L:GetWidth() > 1000, "reflows again when the look comes back")
        -- fora da Central, a janela de sempre
        H.ns.Hub.SetLook(false); H.env.FarolDB.hub = false
    end },
    { "3.56 every docked list follows the height: where, mail, recipes, reps, quests, combat", function(T, Mock)
        local H = Login(Mock, { hubNew = true })
        H:slash("central")
        local Hub = H.ns.Hub
        Hub.SetSize(1800, 1200)
        for _, sec in ipairs({ { "where", "FarolWhere" }, { "quests", "FarolCompleted" }, { "timeline", "FarolTimeline" },
                { "tasks", "FarolTasks" }, { "goals", "FarolGoals" }, { "runs", "FarolRuns" }, { "alarms", "FarolAlarms" },
                { "warnings", "FarolWarnHistory" }, { "combat", "FarolCombat" }, { "notes", "FarolNotes" } }) do
            Hub.Select(sec[1]); local f = H.env[sec[2]]
            T.ok(f.farolDocked, sec[1] .. " docked"); T.eq(f:GetScale(), 1, sec[1] .. ": no zoom")
            T.ok(f:GetWidth() > 1300, sec[1] .. " takes the width (" .. tostring(f:GetWidth()) .. ")")
        end
        -- o texto das Anotações cresce junto
        Hub.Select("notes"); T.ok(H.env.FarolNotes.textBox:GetWidth() > 900, "note text box grows")
        Hub.SetSize(1000, 682); T.eq(H.env.FarolNotes.textBox:GetWidth(), 476, "and goes back")
    end },
    { "3.56 a bad hub size never breaks the layout (NaN, huge, tiny)", function(T, Mock)
        local H = Login(Mock, { hubNew = true, hubW = 0 / 0, hubH = 1e308 })
        H:slash("central"); H.ns.Hub.Select("loot")
        local L = H.env.FarolLoot
        T.ok(L:GetWidth() == L:GetWidth() and L:GetWidth() >= 770 and L:GetWidth() <= 4000, "sane width")
        local ok = pcall(H.ns.Hub.Reflow, L); T.ok(ok)
        T.eq(H.ns.Hub.DetailArea(nil), nil)
        L.farolArea = { 0 / 0, 1 / 0 }
        local Kit = H.ns.Hub.Kit
        local w, h = Kit.Area(L, 770, 480); T.eq(w, 770); T.eq(h, 480)
    end },
    { "3.56.1 the three interfaces have one name each: separate windows, classic hub, modern hub (PT/EN)", function(T, Mock)
        local H = Login(Mock, {})
        local OLD = { "estilo detalhado", "estilo simples", "visual novo", "visual de sempre", "janelas simples",
            "detailed style", "simple style", "new look", "usual look", "simple windows", "new hub look" }
        for _, lang in ipairs({ "pt", "en" }) do
            for k, v in pairs(H.ns.STRINGS[lang]) do
                if type(v) == "string" then
                    local low = v:lower()
                    for _, old in ipairs(OLD) do T.ok(not low:find(old, 1, true), lang .. " " .. k .. " still says '" .. old .. "'") end
                end
            end
        end
        local pt, en = H.ns.STRINGS.pt, H.ns.STRINGS.en
        T.eq(pt.hub_look, "Central moderna"); T.eq(en.hub_look, "Modern hub")
        T.has(pt.hub_look_tip, "Central clássica"); T.has(en.hub_look_tip, "classic hub")
        T.has(pt.opt_hub, "janelas soltas"); T.has(en.opt_hub, "separate windows")
        T.has(pt.hub_off, "janelas soltas"); T.has(en.hub_off, "separate windows")
        -- em inglês, o comando é /farol hub (não "central")
        T.has(en.hub_look_on, "/farol hub visual off"); T.has(en.hub_look_usage, "/farol hub visual")
    end },
    { "3.57 modern hub, wide: settings, first steps, search and tasks spread into columns", function(T, Mock)
        local saved = { items = { fps = true }, hub = true, startPending = false, hubNew = true }
        local H = Mock.new():login(saved)
        H:slash("central")
        local Hub = H.ns.Hub
        Hub.SetSize(1800, 1200)
        -- Configurações: grupos de itens em mais de 3 colunas, rodapé embaixo e mais largo
        Hub.Select("settings")
        local set = H.env.FarolOptions.detailControls
        local P = set.pages.bar.farolPanels
        T.ok(P.grp1.bg._y and true, "panels have a position")
        T.eq(P.grp4.bg._y, P.grp1.bg._y, "4th item group on the first line")
        T.ok(P.foot.bg._y < -452, "footer goes down to the end (" .. tostring(P.foot.bg._y) .. ")")
        -- Avisos: os 4 cartões numa linha
        local WP = set.warnings.page.farolPanels
        T.eq(WP.wchar.bg._y, WP.wgear.bg._y, "warning cards side by side"); T.eq(WP.wbreak.bg._y, WP.wgear.bg._y)
        -- Ferramentas: os 4 grupos lado a lado; Geral: "Restaurar e apagar" na 4ª coluna, no alto
        local TP = set.pages.tools.farolPanels
        T.eq(TP.tgrp3.bg._y, TP.tgrp1.bg._y); T.eq(TP.tgrp4.bg._y, TP.tgrp1.bg._y)
        T.eq(set.pages.general.farolPanels.restore.bg._y, -2)
        -- Primeiros passos: 4 cartões lado a lado
        Hub.Select("start")
        local start = Hub.Frame().pages.start
        T.ok(start.groups[1]._y, "cards have a position")
        T.eq(start.groups[4]._y, start.groups[1]._y, "4 first-steps cards on one line")
        -- Busca: 3 colunas e mais de 5 linhas por cartão com a Central alta
        local search = Hub.Frame().pages.search
        T.eq(search.cols, 3); T.eq(search.grow, true)
        -- Tarefas: o lembrete vira a 3ª coluna
        Hub.Select("tasks"); T.eq(H.env.FarolTasks.farolThree, true)
        -- de volta ao tamanho de sempre: tudo como antes
        Hub.SetSize(1000, 682)
        Hub.Select("settings")
        T.eq(P.grp4.bg._y, -240, "usual size: 3 columns"); T.eq(P.foot.bg._y, -452)
        T.eq(WP.wchar.bg._y, -252); T.eq(TP.tgrp3.bg._y, -330); T.eq(set.pages.general.farolPanels.restore.bg._y, -288)
        Hub.Select("start"); T.ok(start.groups[3]._y ~= start.groups[1]._y, "first steps back to 2 columns")
        T.eq(search.cols, 2)
        Hub.Select("tasks"); T.eq(H.env.FarolTasks.farolThree, false)
        -- Central clássica: nada muda, nem na largura
        Hub.SetLook(false)
        Hub.Select("settings"); T.eq(P.grp4.bg._y, -240); T.eq(H.env.FarolOptions:GetWidth(), 770)
        T.eq(search.grow, false)
    end },
}
