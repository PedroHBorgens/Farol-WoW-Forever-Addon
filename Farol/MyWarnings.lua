--[[
  Farol — Seus avisos / Your warnings (3.75)

  Aba "Avisos" das Configurações, só dentro da Central. Três telas no mesmo lugar (como a Sua barra, 3.74):
    "mine" = Avisos ligados: cada um numa linha, com o número ali mesmo, "Ver exemplo" e X;
    "add"  = Adicionar aviso: os desligados, por grupo, com uma frase de quando aparecem;
    "all"  = Todos os avisos: as caixinhas de sempre (DetailSet, em Warnings.lua).
  Nada novo é salvo: usa os mesmos db.warnings. As caixas de número são as de sempre, só mudam de lugar. A tela aberta,
  o grupo e o "Desfazer" do último aviso desligado ficam só na sessão.
]]

local _, ns = ...

local MyWarn = { view = "mine", group = 1 }
ns.MyWarn = MyWarn

local STRINGS = {
    pt = {
        mw_title = "Avisos ligados (%d)", mw_add = "+ Adicionar aviso", mw_all = "Ver todos os avisos", mw_back = "< Seus avisos",
        mw_empty = "Nenhum aviso ligado. Clique em \"+ Adicionar aviso\" para escolher.",
        mw_add_title = "Adicionar aviso", mw_add_btn = "Ligar", mw_group_full = "Tudo deste grupo já está ligado.",
        mw_group_n = "%s (%d)", mw_example = "Ver exemplo", mw_example_mark = "%s (exemplo)",
        mw_example_tip = "Mostra a janelinha deste aviso com um exemplo.", mw_off_tip = "Desligar este aviso (o número fica guardado).",
        mw_info = "Mude o número ali mesmo e aperte Enter; o X desliga o aviso.",
        mw_info_add = "Escolha um grupo e clique em Ligar: o aviso entra na sua lista.",
        mw_undo = "Desfazer", mw_removed = "Você desligou: %s",
        mw_quick_sub = "de uma vez só",
        mw_d_durab = "Quando uma peça do equipamento está gasta",
        mw_d_bags = "Quando sobram poucos espaços livres",
        mw_d_ammo = "Quando a munição passa do limite crítico",
        mw_d_reag = "Quando os reagentes passam do limite crítico",
        mw_d_talents = "Quando você tem pontos para gastar",
        mw_d_ranks = "Quando você já tem um grau melhor",
        mw_d_prof = "Quando é hora de procurar um instrutor",
        mw_d_restFull = "Ao entrar no jogo (é uma estimativa)",
        mw_d_goals = "Uma vez, quando a meta é alcançada",
        mw_d_questFull = "Quando o diário chega ao número escolhido",
        mw_d_questReady = "Ao chegar, no máximo a cada 5 min",
        mw_d_questValue = "Na barra e no tooltip do item Missões",
        mw_d_questLevel = "Quando entregar as prontas sobe de nível",
        mw_d_hearthReady = "Quando a recarga termina, fora de lutas",
        mw_d_tasks = "1 hora antes do reset diário",
        mw_d_pause = "No intervalo que você escolher",
        mw_d_water = "No intervalo que você escolher",
        mw_x_spell = "Sua magia", mw_x_prof = "Culinária 150/150", mw_x_char = "seu outro personagem (20)",
        mw_x_goal = "100 de ouro", mw_x_ammo = "Munição: 12", mw_x_reag = "Reagente: 2",
        news_mywarn = "Avisos mais simples na Central: a aba Avisos mostra só os que estão ligados, com o número ali mesmo, \"Ver exemplo\", X para desligar e \"+ Adicionar aviso\". A tela de sempre está em \"Ver todos os avisos\".",
    },
    en = {
        mw_title = "Warnings on (%d)", mw_add = "+ Add warning", mw_all = "See all warnings", mw_back = "< Your warnings",
        mw_empty = "No warnings on. Click \"+ Add warning\" to choose.",
        mw_add_title = "Add warning", mw_add_btn = "Turn on", mw_group_full = "Everything in this group is already on.",
        mw_group_n = "%s (%d)", mw_example = "See example", mw_example_mark = "%s (example)",
        mw_example_tip = "Shows this warning's popup with an example.", mw_off_tip = "Turn this warning off (its number is kept).",
        mw_info = "Change the number right there and press Enter; the X turns the warning off.",
        mw_info_add = "Pick a group and click Turn on: the warning joins your list.",
        mw_undo = "Undo", mw_removed = "You turned off: %s",
        mw_quick_sub = "all at once",
        mw_d_durab = "When a piece of your gear is worn",
        mw_d_bags = "When few free slots are left",
        mw_d_ammo = "When ammo drops past the critical limit",
        mw_d_reag = "When reagents drop past the critical limit",
        mw_d_talents = "When you have points to spend",
        mw_d_ranks = "When you already know a better rank",
        mw_d_prof = "When it is time to find a trainer",
        mw_d_restFull = "When you log in (an estimate)",
        mw_d_goals = "Once, when the goal is reached",
        mw_d_questFull = "When the log reaches the number you choose",
        mw_d_questReady = "On arrival, at most every 5 min",
        mw_d_questValue = "On the bar and the Quests tooltip",
        mw_d_questLevel = "When turning in the ready ones levels you up",
        mw_d_hearthReady = "When the cooldown ends, out of fights",
        mw_d_tasks = "1 hour before the daily reset",
        mw_d_pause = "At the interval you choose",
        mw_d_water = "At the interval you choose",
        mw_x_spell = "Your spell", mw_x_prof = "Cooking 150/150", mw_x_char = "your other character (20)",
        mw_x_goal = "100 gold", mw_x_ammo = "Ammo: 12", mw_x_reag = "Reagent: 2",
        news_mywarn = "Simpler warnings in the hub: the Warnings tab shows only the ones that are on, with the number right there, \"See example\", an X to turn off and \"+ Add warning\". The usual screen is under \"See all warnings\".",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function DB() return ns.GetDB().warnings end

---------------------------------------------------------------------------
-- Dados
---------------------------------------------------------------------------

-- Os mesmos quatro cartões de "todos os avisos", na mesma ordem.
MyWarn.GROUPS = {
    { "warn_sec_gear", { "durab", "bags", "ammo", "reag" } },
    { "warn_sec_quests", { "questFull", "questReady", "hearthReady", "tasks", "questValue", "questLevel" } },
    { "warn_sec_char", { "talents", "ranks", "prof", "restFull", "goals" } },
    { "warn_sec_breaks", { "pause", "water" } },
}

local function Pick(group, on)
    local out = {}
    for _, key in ipairs(group and group[2] or {}) do
        if (DB()[key] == true) == on then out[#out + 1] = key end
    end
    return out
end
function MyWarn.Off(g) return Pick(MyWarn.GROUPS[g], false) end
function MyWarn.List()
    local out = {}
    for _, group in ipairs(MyWarn.GROUPS) do
        for _, key in ipairs(Pick(group, true)) do out[#out + 1] = key end
    end
    return out
end

local function Known(key)
    for g, group in ipairs(MyWarn.GROUPS) do
        for _, k in ipairs(group[2]) do if k == key then return g end end
    end
end

function MyWarn.Add(key)
    if not Known(key) or DB()[key] then return false end
    MyWarn.removed = nil
    ns.Warnings.SetEnabled(key, true)
    return true
end

function MyWarn.Remove(key)
    if not Known(key) or not DB()[key] then return false end
    MyWarn.removed = { key = key, db = DB() }
    ns.Warnings.SetEnabled(key, false) -- só desliga: os limites continuam salvos
    return true
end

function MyWarn.CanUndo()
    local r = MyWarn.removed
    if r and r.db == DB() and not DB()[r.key] then return r.key end
    return nil
end

function MyWarn.Undo()
    local key = MyWarn.CanUndo()
    MyWarn.removed = nil
    if not key then return false end
    ns.Warnings.SetEnabled(key, true)
    return true
end

function MyWarn.SetView(view)
    MyWarn.view = (view == "add" or view == "all") and view or "mine"
    if MyWarn.view == "add" and #MyWarn.Off(MyWarn.group) == 0 then
        for g = #MyWarn.GROUPS, 1, -1 do if #MyWarn.Off(g) > 0 then MyWarn.group = g end end
    end
    ns.Warnings.RefreshControls()
end

-- A Busca leva ao lugar do aviso: na lista, se está ligado; senão, no grupo dele em Adicionar.
function MyWarn.Focus(key)
    local g = Known(key)
    local on = g and DB()[key] == true
    if g and not on then MyWarn.group = g end
    MyWarn.SetView(on and "mine" or g and "add" or "all")
end

-- Engrenagem de um item da barra. Os limites de munição e reagentes colorem a barra mesmo com o aviso desligado, e
-- Missões tem mais de uma opção: nesses casos, a tela com tudo.
function MyWarn.FromBar(item)
    if item == "hearth" then MyWarn.Focus("hearthReady") else MyWarn.SetView("all") end
end

-- Texto de exemplo de cada aviso: as mesmas frases do aviso de verdade, com números de exemplo (ou os seus limites).
local EXAMPLES = {
    durab = function(s) return string.format(T("warn_durab"), math.max(0, s.durabPct - 1)) end,
    bags = function(s)
        if s.bagSlots < 1 then return T("warn_bags_full") end
        return string.format(ns.TN("warn_bags", s.bagSlots), s.bagSlots)
    end,
    ammo = function() return string.format(T("warn_supply"), T("mw_x_ammo")) end,
    reag = function() return string.format(T("warn_supply"), T("mw_x_reag")) end,
    talents = function() return string.format(ns.TN("warn_talents", 2), 2) end,
    ranks = function() return string.format(T("warn_ranks"), string.format(T("warn_rank_item"), T("mw_x_spell"), 1, 2)) end,
    prof = function() return string.format(T("warn_prof"), T("mw_x_prof")) end,
    restFull = function() return string.format(T("warn_restFull"), T("mw_x_char")) end,
    goals = function() return string.format(T("warn_goals"), T("mw_x_goal")) end,
    questFull = function(s) return string.format(T("warn_questFull"), s.questMin, math.max(25, s.questMin + 1)) end,
    questReady = function() return string.format(T("warn_questReady"), 3) end,
    questLevel = function() return string.format(ns.TN("warn_questLevel", 3), 3, 20) end,
    hearthReady = function() return T("warn_hearthReady_noplace") end,
    tasks = function() return string.format(T("warn_tasks"), 2, ns.FormatDuration(3000)) end,
    pause = function(s) return string.format(T("warn_pause"), ns.FormatDuration(s.pauseMin * 60)) end,
    water = function() return T("warn_water") end,
}
local CARD_EXAMPLES = {
    ammo = { "mw_x_ammo", "Interface\\Icons\\INV_Ammo_Arrow_02" }, reag = { "mw_x_reag", "Interface\\Icons\\INV_Misc_Dust_02" },
    ranks = { "mw_x_spell", "Interface\\Icons\\INV_Misc_Book_09" }, prof = { "mw_x_prof", "Interface\\Icons\\INV_Misc_Food_15" },
    restFull = { "mw_x_char" }, goals = { "mw_x_goal" },
}
function MyWarn.HasExample(key) return EXAMPLES[key] ~= nil end -- "XP e ouro das prontas" aparece na barra, sem janelinha
function MyWarn.Example(key)
    if not EXAMPLES[key] then return false end
    local kind = (key == "ammo" or key == "reag") and "supply" or key
    -- 3.81: os avisos com itens mostram a mesma linha por item do aviso de verdade
    local card
    local text, icon = CARD_EXAMPLES[key] and T(CARD_EXAMPLES[key][1]), CARD_EXAMPLES[key] and CARD_EXAMPLES[key][2]
    if text then
        local name, value = string.match(text, "^(.-):?%s+%(?([%d/]+)%)?$")
        if key == "ranks" then value = string.format(T("wc_rank_v"), 1, 2)
        elseif key == "restFull" and value then value = string.format(T("wc_level_v"), tonumber(value) or 0) end
        card = ns.Warnings.Card(kind, { { name = name or text, value = value, icon = icon } })
        if card then card.title = string.format(T("mw_example_mark"), card.title) end
    end
    ns.Warnings.Example(string.format(T("mw_example_mark"), EXAMPLES[key](DB())), kind, card)
    return true
end

local function Icon(key) return ns.Warnings.KIND_ICON[key] or "Interface\\Icons\\INV_Misc_Coin_01" end
local function Name(key) return T(key == "questReady" and "warn_questReady_hub" or "warn_opt_" .. key) end

---------------------------------------------------------------------------
-- Desenho
---------------------------------------------------------------------------

local ROW, ADD_ROW = 26, 40
local BOX = { durab = "durabBox", bags = "bagsBox", questFull = "questBox", pause = "pauseBox", water = "waterBox" }
local UNIT = { durab = "durabUnit", bags = "bagsUnit", questFull = "questUnit", pause = "pauseUnit", water = "waterUnit" }
local UNIT_TEXT = { durab = "warn_unit_pct", bags = "warn_unit_slots", questFull = "warn_unit_quests", pause = "warn_unit_min", water = "warn_unit_min" }

local function Show(region, on) if on then region:Show() else region:Hide() end end
local function ShowPanel(page, key, on)
    local p = page.farolPanels and page.farolPanels[key]
    for _, part in ipairs(p and p.parts or {}) do Show(part, on) end
end

local function Button(page, name, width, onClick)
    local b = CreateFrame("Button", name, page, "UIPanelButtonTemplate")
    b:SetSize(width, 22); b:SetScript("OnClick", onClick)
    return b
end

local function Row(page, kind, name, iconSize, iconX)
    local row = CreateFrame(kind, name, page)
    row:EnableMouse(true)
    row.glow = row:CreateTexture(nil, "HIGHLIGHT"); row.glow:SetAllPoints()
    if row.glow.SetColorTexture then row.glow:SetColorTexture(1, 0.82, 0.2, 0.1) else row.glow:SetTexture(1, 0.82, 0.2, 0.1) end
    row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(iconSize, iconSize); row.icon:SetPoint("LEFT", iconX, 0)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); row.name:SetJustifyH("LEFT")
    row.desc = ns.Dim(row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")); row.desc:SetJustifyH("LEFT")
    row.example = Button(row, nil, 104, function() MyWarn.Example(row.key) end)
    return row
end

-- Passar o mouse: a linha explica o aviso; um botão, o que ele faz.
local function Hover(set, button, row, tip)
    button:SetScript("OnEnter", function()
        if tip then set.info:SetText(T(tip)) else ns.Warnings.ShowInfo(set, row.key) end
    end)
    button:SetScript("OnLeave", function() ns.Warnings.ShowInfo(set, nil) end)
end

local function ListRow(set, page, i)
    local row = set.mwRows[i]
    if row then return row end
    row = Row(page, "Frame", "FarolMyWarnRow" .. i, 18, 4)
    row.name:SetPoint("LEFT", 28, 0); row.desc:SetPoint("LEFT", 330, 0)
    row.unit = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.crit = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.remove = CreateFrame("Button", nil, row)
    row.remove:SetSize(18, 18); row.remove:SetPoint("RIGHT", -4, 0)
    row.remove:SetNormalTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Up")
    row.remove:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    row.remove:SetScript("OnClick", function() MyWarn.Remove(row.key) end)
    row.example:SetPoint("RIGHT", -28, 0)
    -- com 2 colunas não cabe o botão: uma luneta no lugar
    row.look = CreateFrame("Button", nil, row)
    row.look:SetSize(17, 17); row.look:SetPoint("RIGHT", -26, 0)
    row.look:SetNormalTexture("Interface\\Icons\\INV_Misc_Spyglass_03")
    row.look:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    row.look:SetScript("OnClick", function() MyWarn.Example(row.key) end)
    Hover(set, row, row); Hover(set, row.remove, row, "mw_off_tip")
    Hover(set, row.example, row, "mw_example_tip"); Hover(set, row.look, row, "mw_example_tip")
    set.mwRows[i] = row
    return row
end

local function AddRow(set, page, i)
    local row = set.mwAddRows[i]
    if row then return row end
    row = Row(page, "Button", "FarolMyWarnAdd" .. i, 26, 5)
    row.name:SetPoint("TOPLEFT", 40, -4); row.desc:SetPoint("TOPLEFT", 40, -21)
    row.add = Button(row, "FarolMyWarnAddButton" .. i, 90, function() MyWarn.Add(row.key) end)
    row.add:SetPoint("RIGHT", -6, 0); row.example:SetPoint("RIGHT", -102, 0)
    row:SetScript("OnClick", function() MyWarn.Add(row.key) end) -- a linha inteira também liga
    Hover(set, row, row); Hover(set, row.add, row); Hover(set, row.example, row, "mw_example_tip")
    set.mwAddRows[i] = row
    return row
end

local function Build(set, page)
    set.mwRows, set.mwAddRows, set.mwGroups = {}, {}, {}
    set.mwAdd = Button(page, "FarolMyWarnAddItem", 160, function() MyWarn.SetView("add") end)
    set.mwAll = Button(page, "FarolMyWarnAll", 160, function() MyWarn.SetView("all") end)
    set.mwBack = Button(page, "FarolMyWarnBack", 140, function() MyWarn.SetView("mine") end)
    set.mwUndo = Button(page, "FarolMyWarnUndo", 92, function() MyWarn.Undo() end)
    set.mwEmpty = page:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); set.mwEmpty:SetJustifyH("LEFT")
    for g in ipairs(MyWarn.GROUPS) do
        set.mwGroups[g] = Button(page, "FarolMyWarnGroup" .. g, 190, function() MyWarn.group = g; ns.Warnings.RefreshControls() end)
    end
    -- As caixas de número são da página, como as linhas: ficam acima delas para receber o clique.
    local level = (tonumber(page:GetFrameLevel()) or 1) + 5
    local function Raise(region) if region.SetFrameLevel then region:SetFrameLevel(level) end end
    for _, name in pairs(BOX) do Raise(set[name]) end
    for _, kind in ipairs({ "ammo", "reag" }) do Raise(set[kind .. "YellowBox"]); Raise(set[kind .. "RedBox"]) end
    Raise(set.pauseAnywhere); Raise(set.waterAnywhere)
end

-- O número (ou os dois limites) do aviso, na linha dele. As caixas são as mesmas da tela "todos os avisos"; os textos
-- em volta são da linha (row.unit, row.crit).
local function After(region, anchor, gap) region:ClearAllPoints(); region:SetPoint("LEFT", anchor, "RIGHT", gap, 0) end
local function PlaceNumbers(set, row, key, compact)
    local supply = key == "ammo" or key == "reag"
    if BOX[key] then
        After(set[BOX[key]], row.name, 10); After(row.unit, set[BOX[key]], 6)
        row.unit:SetText(T(UNIT_TEXT[key]))
        if key == "pause" or key == "water" then After(set[key .. "Anywhere"], row.unit, 8) end
    elseif supply then
        row.unit:SetText(compact and "" or T("warn_limit_hub")); row.crit:SetText(T("warn_crit_hub"))
        After(row.unit, row.name, 6)
        After(set[key .. "YellowBox"], compact and row.name or row.unit, 10) -- com 2 colunas, só os números
        After(row.crit, set[key .. "YellowBox"], 8); After(set[key .. "RedBox"], row.crit, 10)
    end
    row.unit:SetFontObject(supply and "GameFontHighlightSmall" or "GameFontHighlight")
    if BOX[key] or supply then row.unit:Show() else row.unit:Hide() end
    if supply then row.crit:Show() else row.crit:Hide() end
end

-- Chamado no fim do DetailSet (Warnings.lua): as caixinhas, os cartões e o rodapé já estão no lugar.
function MyWarn.Layout(set, page, W, footY)
    if not set.mwRows then Build(set, page) end
    local Kit = ns.Hub.Kit
    local function Put(region, x, y) region:ClearAllPoints(); region:SetPoint("TOPLEFT", x, y) end
    local function Card(key, y, h, title)
        local panel = Kit.Panel(page, key, 8, y, W - 16, h)
        panel.title:SetFontObject("GameFontNormal"); panel.title:SetText(title); panel.sub:SetText("")
    end
    local view, settings = MyWarn.view, DB()
    local mine, add, all = view == "mine", view == "add", view == "all"
    local top, h = -72, -72 - (footY + 50)
    -- Tela de sempre: os quatro cartões e as caixinhas
    for _, key in ipairs({ "wgear", "wquest", "wchar", "wbreak" }) do ShowPanel(page, key, all) end
    Show(set.hubText.breaknote, all); Show(set.test, all) -- nas outras telas, cada aviso tem o seu "Ver exemplo"
    if not all then page.farolPanels.wtop.sub:SetText(T("mw_quick_sub")) end
    for _, group in ipairs(MyWarn.GROUPS) do
        for _, key in ipairs(group[2]) do
            local on = all or (mine and settings[key] == true)
            Show(set[key], all)
            if BOX[key] then
                Show(set[BOX[key]], on); Show(set[UNIT[key]], all)
                if all then After(set[BOX[key]], set[key].label, 10) end
            end
            if key == "ammo" or key == "reag" then
                for _, color in ipairs({ "Yellow", "Red" }) do
                    local box, label = set[key .. color .. "Box"], set[key .. color .. "Label"]
                    Show(box, on); Show(label, all)
                    if all then After(box, label, 10) end
                end
            end
            if key == "pause" or key == "water" then Show(set[key .. "Anywhere"], on) end
        end
    end
    -- Botões
    set.mwAdd:SetText(T("mw_add")); set.mwAll:SetText(T("mw_all")); set.mwBack:SetText(T("mw_back")); set.mwUndo:SetText(T("mw_undo"))
    Show(set.mwAdd, mine); Show(set.mwAll, not all); Show(set.mwBack, not mine)
    Put(set.mwAll, W - 180, top - 5); Kit.Skin(set.mwAll, "normal")
    Put(set.mwAdd, W - 346, top - 5); Kit.Skin(set.mwAdd, "primary")
    if all then Put(set.mwBack, W - 160, footY - 5) else Put(set.mwBack, W - 326, top - 5) end
    Kit.Skin(set.mwBack, "primary")
    -- Desfazer do último aviso desligado, no rodapé
    local gone = MyWarn.CanUndo()
    Show(set.mwUndo, gone ~= nil)
    if gone then
        Put(set.mwUndo, W - 260, footY - 5); Kit.Skin(set.mwUndo, "normal")
        local count = set.hubText.count
        count:SetWidth(W - 290); count:SetText(string.format(T("mw_removed"), T("warn_name_" .. gone)))
        local bar = page.farolBars and page.farolBars.wcount
        if bar then bar.back:Hide(); bar.fill:Hide() end
    end
    -- Avisos ligados: 1 coluna enquanto couber, senão 2
    local keys = MyWarn.List()
    local n = mine and #keys or 0
    Card("wmine", top, h, string.format(T("mw_title"), #keys))
    ShowPanel(page, "wmine", mine)
    set.mwEmpty:SetText(T("mw_empty")); Put(set.mwEmpty, 20, top - 50); set.mwEmpty:SetWidth(W - 40)
    Show(set.mwEmpty, mine and n == 0)
    local fit = math.max(1, math.floor((h - 38) / ROW))
    local cols = n > fit and 2 or 1
    local cw = math.floor((W - 32 - (cols - 1) * 10) / cols)
    for i = 1, n do
        local row, key = ListRow(set, page, i), keys[i]
        row.key = key
        row:SetSize(cw, ROW - 1)
        Put(row, 16 + math.floor((i - 1) / fit) * (cw + 10), top - 34 - ((i - 1) % fit) * ROW)
        row.icon:SetTexture(Icon(key)); row.name:SetText(Name(key))
        row.name:SetFontObject(cols > 1 and "GameFontHighlightSmall" or "GameFontHighlight")
        local number = BOX[key] or key == "ammo" or key == "reag"
        Show(row.desc, cols == 1 and not number)
        if cols == 1 and not number then row.desc:SetText(T("mw_d_" .. key)) end
        row.example:SetText(T("mw_example")); Kit.Skin(row.example, "normal")
        Show(row.example, cols == 1 and MyWarn.HasExample(key)); Show(row.look, cols > 1 and MyWarn.HasExample(key))
        PlaceNumbers(set, row, key, cols > 1)
        row:Show()
    end
    for i = n + 1, #set.mwRows do set.mwRows[i]:Hide() end
    -- Adicionar aviso
    Card("wadd", top, h, T("mw_add_title"))
    ShowPanel(page, "wadd", add)
    for g, group in ipairs(MyWarn.GROUPS) do
        local b, off = set.mwGroups[g], #MyWarn.Off(g)
        local label = string.format(T("mw_group_n"), T(group[1]), off)
        b:SetText(off > 0 and label or (ns.C.dim .. label .. "|r"))
        Put(b, 20, top - 34 - (g - 1) * 28); Kit.Skin(b, g == MyWarn.group and "primary" or "normal")
        Show(b, add)
    end
    local off = add and MyWarn.Off(MyWarn.group) or {}
    if add and #off == 0 then
        set.mwEmpty:SetText(T("mw_group_full")); Put(set.mwEmpty, 230, top - 40); set.mwEmpty:SetWidth(W - 260); set.mwEmpty:Show()
    end
    for i, key in ipairs(off) do
        local row = AddRow(set, page, i)
        row.key = key
        row:SetSize(W - 244, ADD_ROW - 1); Put(row, 224, top - 31 - (i - 1) * ADD_ROW)
        row.icon:SetTexture(Icon(key)); row.name:SetText(Name(key)); row.desc:SetText(T("mw_d_" .. key))
        row.add:SetText(T("mw_add_btn")); Kit.Skin(row.add, "normal")
        row.example:SetText(T("mw_example")); Kit.Skin(row.example, "normal")
        Show(row.example, MyWarn.HasExample(key))
        row:Show()
    end
    for i = #off + 1, #set.mwAddRows do set.mwAddRows[i]:Hide() end
end
