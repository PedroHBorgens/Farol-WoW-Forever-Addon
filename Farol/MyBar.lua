--[[
  Farol — Sua barra / Your bar (3.74)

  Aba "Itens da barra" das Configurações, só dentro da Central. Três telas no mesmo lugar:
    "mine" = Na sua barra: só os itens ligados, na ordem da barra, com setas, X e a engrenagem;
    "add"  = Adicionar item: os desligados, por grupo, com uma frase do que cada um mostra;
    "all"  = Todos os itens: as caixinhas de sempre (Profiles.DetailLayout, no Core).
  Nada novo é salvo: usa os mesmos db.items e db.order do menu e da janela Ordem. A tela aberta, o grupo e o
  "Desfazer" do último item tirado ficam só na sessão.
]]

local _, ns = ...

local MyBar = { view = "mine", group = 1 }
ns.MyBar = MyBar

local STRINGS = {
    pt = {
        mb_title = "Na sua barra (%d)", mb_add = "+ Adicionar item", mb_all = "Ver todos os itens", mb_back = "< Sua barra",
        mb_preview = "Como está:", mb_empty = "Sua barra está vazia. Clique em \"+ Adicionar item\" para escolher o que ver.",
        mb_preview_none = "nada para mostrar agora",
        mb_add_title = "Adicionar item", mb_add_btn = "Adicionar", mb_group_full = "Tudo deste grupo já está na barra.",
        mb_off_n = "%s (%d)", mb_info = "Use as setas para mudar a ordem e o X para tirar da barra.",
        mb_info_add = "Escolha um grupo e clique em Adicionar: o item entra no fim da barra.",
        mb_up = "Mover para antes", mb_down = "Mover para depois", mb_remove = "Tirar da barra", mb_undo = "Desfazer",
        mb_removed = "Você tirou da barra: %s",
        mb_d_ammo = "Quanto resta de munição e reagentes da sua classe",
        mb_d_farm = "Itens que você quer juntar: quantos tem e quantos faltam",
        mb_d_goals = "Quanto falta para as suas metas de ouro e de nível",
        mb_d_hearth = "Onde a pedra está vinculada e quanto falta para usar",
        mb_d_keep = "Itens que você guarda para depois e quantos já pode usar",
        mb_d_notes = "Seu bloco de notas, com até 10 anotações",
        mb_d_qdone = "Quantas missões este personagem já concluiu",
        mb_d_quests = "Quantas missões tem no diário e quantas estão prontas",
        mb_d_run = "Tempo, XP e ouro da masmorra ou raide em que você está",
        mb_d_tasks = "Quantas tarefas diárias e semanais você já fez",
        mb_d_clock = "Hora local ou do servidor",
        mb_d_gold = "Seu ouro",
        news_mybar = "Configurações mais simples na Central: a aba Itens da barra mostra só o que está na sua barra, com setas para a ordem, X para tirar e \"+ Adicionar item\". As caixinhas de sempre estão em \"Ver todos os itens\".",
    },
    en = {
        mb_title = "On your bar (%d)", mb_add = "+ Add item", mb_all = "See all items", mb_back = "< Your bar",
        mb_preview = "Right now:", mb_empty = "Your bar is empty. Click \"+ Add item\" to choose what to see.",
        mb_preview_none = "nothing to show right now",
        mb_add_title = "Add item", mb_add_btn = "Add", mb_group_full = "Everything in this group is already on the bar.",
        mb_off_n = "%s (%d)", mb_info = "Use the arrows to change the order and the X to take an item off the bar.",
        mb_info_add = "Pick a group and click Add: the item goes to the end of the bar.",
        mb_up = "Move earlier", mb_down = "Move later", mb_remove = "Take off the bar", mb_undo = "Undo",
        mb_removed = "You took off the bar: %s",
        mb_d_ammo = "How much ammo and reagents your class has left",
        mb_d_farm = "Items you want to gather: how many you have and need",
        mb_d_goals = "How much is left for your gold and level goals",
        mb_d_hearth = "Where the stone is bound and how long until you can use it",
        mb_d_keep = "Items you keep for later and how many you can use now",
        mb_d_notes = "Your notepad, with up to 10 notes",
        mb_d_qdone = "How many quests this character has completed",
        mb_d_quests = "How many quests are in your log and how many are ready",
        mb_d_run = "Time, XP and gold of the dungeon or raid you are in",
        mb_d_tasks = "How many daily and weekly tasks you have done",
        mb_d_clock = "Local or server time",
        mb_d_gold = "Your gold",
        news_mybar = "Simpler Settings in the hub: the Bar items tab shows only what is on your bar, with arrows for the order, an X to take off and \"+ Add item\". The usual checkboxes are under \"See all items\".",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function DB() return ns.GetDB() end

---------------------------------------------------------------------------
-- Dados: itens ligados na ordem da barra; mover, adicionar, tirar e desfazer
---------------------------------------------------------------------------

-- Chaves ligadas, na ordem da barra, e o lugar de cada uma em db.order.
function MyBar.List()
    local db, keys, at = DB(), {}, {}
    for i, key in ipairs(db.order) do
        if db.items[key] then keys[#keys + 1] = key; at[key] = i end
    end
    return keys, at
end

local function Changed()
    ns.UpdateText()
    if ns.Order then ns.Order.Refresh() end
    ns.RefreshOptions()
end

-- Troca de lugar com o vizinho que aparece na barra (os escondidos no meio não contam nem mudam de lugar).
function MyBar.Move(key, direction)
    local keys, at = MyBar.List()
    for i, k in ipairs(keys) do
        local other = k == key and keys[i + direction]
        if other then
            local order = DB().order
            order[at[key]], order[at[other]] = other, key
            Changed()
            return true
        end
    end
    return false
end

-- Entra no fim: depois do último item que aparece na barra.
function MyBar.Add(key)
    local db = DB()
    if not (ns.ITEM_ICONS[key] and db.items[key] ~= nil) or db.items[key] then return false end
    local order, keep = db.order, {}
    for _, k in ipairs(order) do if k ~= key then keep[#keep + 1] = k end end
    if #keep ~= #order - 1 then return false end
    local last = 0
    for i, k in ipairs(keep) do if db.items[k] then last = i end end
    table.insert(keep, last + 1, key)
    for i, k in ipairs(keep) do order[i] = k end
    MyBar.removed = nil
    ns.SetItemVisible(key, true)
    return true
end

local function BarId() return rawget(DB(), "activeBar") or 1 end

function MyBar.Remove(key)
    if not DB().items[key] then return false end
    MyBar.removed = { key = key, bar = BarId(), items = DB().items }
    ns.SetItemVisible(key, false) -- a posição em db.order continua a mesma: o Desfazer devolve o lugar
    return true
end

-- O que dá para desfazer agora: só na mesma barra (e no mesmo perfil) e se o item continua fora dela.
function MyBar.CanUndo()
    local r = MyBar.removed
    if r and r.bar == BarId() and r.items == DB().items and not DB().items[r.key] then return r.key end
    return nil
end

function MyBar.Undo()
    local key = MyBar.CanUndo()
    MyBar.removed = nil
    if not key then return false end
    ns.SetItemVisible(key, true)
    return true
end

-- Itens desligados de um grupo (na ordem do grupo).
function MyBar.Off(g)
    local out, group = {}, ns.ITEM_GROUPS[g]
    for _, key in ipairs(group and group[2] or {}) do
        if not DB().items[key] then out[#out + 1] = key end
    end
    return out
end

function MyBar.SetView(view)
    MyBar.view = (view == "add" or view == "all") and view or "mine"
    if MyBar.view == "add" and #MyBar.Off(MyBar.group) == 0 then
        for g = #ns.ITEM_GROUPS, 1, -1 do if #MyBar.Off(g) > 0 then MyBar.group = g end end
    end
    ns.RefreshOptions()
end

-- A Busca leva ao lugar do item: na lista, se está na barra; senão, no grupo dele em Adicionar.
function MyBar.Focus(key)
    MyBar.view = "mine"
    if not DB().items[key] then
        MyBar.view = "add"
        for g, group in ipairs(ns.ITEM_GROUPS) do
            for _, k in ipairs(group[2]) do if k == key then MyBar.group = g end end
        end
    end
    ns.RefreshOptions()
end

-- Frase curta do item: a própria (mb_d_<item>) ou o começo da explicação de sempre, sem o que vem entre parênteses.
function MyBar.Short(key)
    local own = T("mb_d_" .. key)
    if own ~= "mb_d_" .. key then return own end
    local text = T("desc_" .. key)
    text = string.gsub(text, "%s*%b()", "")
    return (string.gsub(text, "%.%s*$", ""))
end

local function ShortName(key) return (string.gsub(T("name_" .. key), "%s*%b()", "")) end

---------------------------------------------------------------------------
-- Desenho (dentro da página da aba, na Central)
---------------------------------------------------------------------------

local ARROW = "Interface\\ChatFrame\\UI-ChatIcon-Scroll"
local ROW, ADD_ROW = 25, 40

local function Info(set, key, text) ns.ShowBarInfo(set, key, text) end

local function Hover(set, button, text)
    button:SetScript("OnEnter", function(self) Info(set, nil, type(text) == "function" and text(self) or T(text)) end)
    button:SetScript("OnLeave", function() Info(set, nil) end)
end

local function Small(row, set, up, tip, onClick)
    local b = CreateFrame("Button", nil, row)
    b:SetSize(18, 18)
    if up ~= nil then
        local base = ARROW .. (up and "Up" or "Down")
        b:SetNormalTexture(base .. "-Up"); b:SetPushedTexture(base .. "-Down")
        b:SetDisabledTexture(base .. "-Disabled")
    end
    b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    b:SetScript("OnClick", onClick)
    Hover(set, b, tip)
    return b
end

local function BackGlow(row)
    row.glow = row:CreateTexture(nil, "HIGHLIGHT"); row.glow:SetAllPoints()
    if row.glow.SetColorTexture then row.glow:SetColorTexture(1, 0.82, 0.2, 0.1) else row.glow:SetTexture(1, 0.82, 0.2, 0.1) end
end

local function ItemRow(set, page, i)
    local row = set.mbRows[i]
    if row then return row end
    row = CreateFrame("Button", "FarolMyBarRow" .. i, page)
    BackGlow(row)
    row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(18, 18); row.icon:SetPoint("LEFT", 4, 0)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.name:SetPoint("LEFT", 28, 0); row.name:SetJustifyH("LEFT")
    row.desc = ns.Dim(row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    row.desc:SetJustifyH("LEFT")
    row.remove = Small(row, set, nil, "mb_remove", function() MyBar.Remove(row.key) end)
    row.remove:SetNormalTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Up")
    row.remove:SetPoint("RIGHT", -4, 0)
    row.down = Small(row, set, false, "mb_down", function() MyBar.Move(row.key, 1) end)
    row.down:SetPoint("RIGHT", -24, 0)
    row.up = Small(row, set, true, "mb_up", function() MyBar.Move(row.key, -1) end)
    row.up:SetPoint("RIGHT", -44, 0)
    row.gear = Small(row, set, nil, function() return T("opt_gear") .. ": " .. T("gear_" .. row.key) end, function()
        local gear = set.gears and set.gears[row.key]
        local click = gear and gear:GetScript("OnClick")
        if click then click(gear) end
    end)
    row.gear:SetSize(15, 15); row.gear:SetNormalTexture("Interface\\Icons\\INV_Misc_Gear_01")
    row.gear:SetPoint("RIGHT", -66, 0)
    row:SetScript("OnEnter", function() Info(set, row.key) end)
    row:SetScript("OnLeave", function() Info(set, nil) end)
    set.mbRows[i] = row
    return row
end

local function AddRow(set, page, i)
    local row = set.mbAddRows[i]
    if row then return row end
    row = CreateFrame("Button", "FarolMyBarAdd" .. i, page)
    BackGlow(row)
    row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(26, 26); row.icon:SetPoint("LEFT", 5, 0)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.name:SetPoint("TOPLEFT", 40, -4); row.name:SetJustifyH("LEFT")
    row.desc = ns.Dim(row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    row.desc:SetPoint("TOPLEFT", 40, -21); row.desc:SetJustifyH("LEFT")
    row.add = CreateFrame("Button", "FarolMyBarAddButton" .. i, row, "UIPanelButtonTemplate")
    row.add:SetSize(100, 22); row.add:SetPoint("RIGHT", -6, 0)
    local function Do() MyBar.Add(row.key) end
    row.add:SetScript("OnClick", Do)
    row:SetScript("OnClick", Do) -- a linha inteira também adiciona
    for _, b in ipairs({ row, row.add }) do
        b:SetScript("OnEnter", function() Info(set, row.key) end)
        b:SetScript("OnLeave", function() Info(set, nil) end)
    end
    set.mbAddRows[i] = row
    return row
end

-- "Como está": os textos de agora, com o ícone de cada item, em até 2 linhas ("+N" quando não cabe tudo).
local function Preview(set)
    local box = set.mbPreview
    local lines, width, left = { "", "" }, box.farolWidth or 600, 0
    local line, used, any = 1, 0, false
    for _, key in ipairs((MyBar.List())) do
        local text = ns.ItemText(key)
        if text and text ~= "" then
            any = true
            local piece = "|TInterface\\Icons\\" .. (ns.ITEM_ICONS[key] or "INV_Misc_QuestionMark") .. ":13:13|t " .. text
            box.probe:SetText(text)
            local w = (tonumber(box.probe:GetStringWidth()) or 80) * 1.15 + 36 -- ícone + espaço até o próximo
            if w ~= w then w = 80 end
            if line == 1 and used > 0 and used + w > width then line, used = 2, 0 end
            if left > 0 or (line == 2 and used > 0 and used + w > width - 40) then
                left = left + 1
            else
                lines[line] = lines[line] .. (used > 0 and "    " or "") .. piece
                used = used + w
            end
        end
    end
    if left > 0 then lines[2] = lines[2] .. "    " .. ns.C.dim .. "+" .. left .. "|r" end
    if not any then lines[1] = ns.C.dim .. T("mb_preview_none") .. "|r" end
    for i = 1, 2 do if box.lines[i].farolText ~= lines[i] then box.lines[i].farolText = lines[i]; box.lines[i]:SetText(lines[i]) end end
end
function MyBar.RefreshPreview(set)
    if not pcall(Preview, set) then set.mbPreview.lines[1]:SetText("--"); set.mbPreview.lines[1].farolText = nil end
end

local function Button(page, name, width, onClick)
    local b = CreateFrame("Button", name, page, "UIPanelButtonTemplate")
    b:SetSize(width, 22); b:SetScript("OnClick", onClick)
    return b
end

local function Build(set, page)
    set.mbRows, set.mbAddRows, set.mbGroups = {}, {}, {}
    set.mbAdd = Button(page, "FarolMyBarAddItem", 150, function() MyBar.SetView("add") end)
    set.mbAll = Button(page, "FarolMyBarAll", 150, function() MyBar.SetView("all") end)
    set.mbBack = Button(page, "FarolMyBarBack", 120, function() MyBar.SetView("mine") end)
    set.mbUndo = Button(page, "FarolMyBarUndo", 92, function() MyBar.Undo() end)
    set.mbEmpty = page:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); set.mbEmpty:SetJustifyH("LEFT")
    for g in ipairs(ns.ITEM_GROUPS) do
        set.mbGroups[g] = Button(page, "FarolMyBarGroup" .. g, 190, function() MyBar.group = g; ns.RefreshOptions() end)
    end
    local box = CreateFrame("Frame", nil, page)
    box.label = ns.Dim(box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")); box.label:SetPoint("TOPLEFT", 0, -1)
    box.probe = box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); box.probe:Hide()
    box.lines = {}
    for i = 1, 2 do
        box.lines[i] = box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); box.lines[i]:SetJustifyH("LEFT")
    end
    -- os valores mudam sozinhos: 1x/s, e só enquanto esta tela está aberta (quadro escondido não recebe OnUpdate)
    box:SetScript("OnUpdate", function(self, elapsed)
        self.wait = (self.wait or 0) + (tonumber(elapsed) or 0)
        if self.wait < 1 then return end
        self.wait = 0
        if page:IsVisible() then MyBar.RefreshPreview(set) end
    end)
    set.mbPreview = box
end

local function Show(region, on) if on then region:Show() else region:Hide() end end
local function ShowPanel(page, key, on)
    local p = page.farolPanels and page.farolPanels[key]
    for _, part in ipairs(p and p.parts or {}) do Show(part, on) end
end

-- Chamado no fim da aba Barra do Profiles.DetailLayout (o rodapé e as caixinhas já estão no lugar).
function MyBar.Layout(set, page, W, footY, Card, Put, skin)
    if not set.mbRows then Build(set, page) end
    local view = MyBar.view
    local mine, add, all = view == "mine", view == "add", view == "all"
    local top, h = -94, -94 - (footY + 6)
    -- Caixinhas de sempre: só em "Ver todos os itens"
    for g in ipairs(ns.ITEM_GROUPS) do ShowPanel(page, "grp" .. g, all) end
    for key, check in pairs(set.items) do
        Show(check, all)
        local gear = set.gears and set.gears[key]
        if gear then
            Show(gear, all)
            if gear.word and not all then gear.word:Hide() end
        end
    end
    -- Botões
    set.mbAdd:SetText(T("mb_add")); set.mbAll:SetText(T("mb_all")); set.mbBack:SetText(T("mb_back")); set.mbUndo:SetText(T("mb_undo"))
    Show(set.mbAdd, mine); Show(set.mbAll, not all); Show(set.mbBack, not mine)
    Put(set.mbAll, W - 170, top - 5); skin(set.mbAll, "normal")
    Put(set.mbAdd, W - 326, top - 5); skin(set.mbAdd, "primary")
    -- em "todos", o "< Sua barra" fica no lugar do "Ordem..." (a ordem se muda na lista)
    if all then Put(set.mbBack, W - 134, footY - 5) else Put(set.mbBack, W - 296, top - 5) end
    skin(set.mbBack, "primary")
    Show(set.order, not all)
    -- Desfazer do último item tirado, no rodapé; aplicar um pacote apaga este Desfazer (Core)
    local gone = MyBar.CanUndo()
    Show(set.mbUndo, gone ~= nil)
    if gone then
        set.packUndo:Hide()
        Put(set.mbUndo, W - 358, footY - 5); skin(set.mbUndo, "normal")
        set.hint:SetWidth(380); set.hint:SetText(string.format(T("mb_removed"), ShortName(gone)))
        local bar = page.farolBars and page.farolBars.count
        if bar then bar.back:Hide(); bar.fill:Hide() end
    end
    -- Na sua barra
    local keys = MyBar.List()
    local n = mine and #keys or 0
    local card = Card(page, "mbmine", 8, top, W - 16, h, string.format(T("mb_title"), #keys))
    ShowPanel(page, "mbmine", mine)
    card.title:SetFontObject("GameFontNormal")
    local box = set.mbPreview
    Show(box, mine)
    Put(box, 20, top - 34); box:SetSize(W - 40, 34)
    box.label:SetText(T("mb_preview"))
    local lw = math.min(120, (tonumber(box.label:GetStringWidth()) or 70) * 1.15 + 10)
    if lw ~= lw then lw = 90 end
    box.farolWidth = W - 40 - lw
    for i = 1, 2 do box.lines[i]:ClearAllPoints(); box.lines[i]:SetPoint("TOPLEFT", lw, -1 - (i - 1) * 16) end
    if mine then MyBar.RefreshPreview(set) end
    set.mbEmpty:SetText(T("mb_empty")); Put(set.mbEmpty, 20, top - 90); set.mbEmpty:SetWidth(W - 40)
    Show(set.mbEmpty, mine and n == 0)
    -- 1 coluna (com a frase de cada item) enquanto couber; senão 2 ou 3, lidas de cima para baixo
    local fit = math.max(1, math.floor((h - 76) / ROW))
    local cols = math.max(1, math.ceil(n / fit))
    local cw = math.floor((W - 32 - (cols - 1) * 10) / cols)
    for i = 1, n do
        local row, key = ItemRow(set, page, i), keys[i]
        row.key = key
        row:SetSize(cw, ROW - 1)
        Put(row, 16 + math.floor((i - 1) / fit) * (cw + 10), top - 72 - ((i - 1) % fit) * ROW)
        row.icon:SetTexture("Interface\\Icons\\" .. (ns.ITEM_ICONS[key] or "INV_Misc_QuestionMark"))
        row.name:SetFontObject(cw < 300 and "GameFontHighlightSmall" or "GameFontHighlight")
        row.name:SetText(cw < 300 and ShortName(key) or T("name_" .. key))
        Show(row.desc, cols == 1)
        if cols == 1 then
            row.desc:ClearAllPoints(); row.desc:SetPoint("LEFT", 236, 0)
            row.desc:SetText(MyBar.Short(key))
        end
        Show(row.gear, set.gears and set.gears[key] ~= nil)
        if i == 1 then row.up:Disable() else row.up:Enable() end
        if i == n then row.down:Disable() else row.down:Enable() end
        row:Show()
    end
    for i = n + 1, #set.mbRows do set.mbRows[i]:Hide() end
    -- Adicionar item
    Card(page, "mbadd", 8, top, W - 16, h, T("mb_add_title")).title:SetFontObject("GameFontNormal")
    ShowPanel(page, "mbadd", add)
    for g, group in ipairs(ns.ITEM_GROUPS) do
        local b, off = set.mbGroups[g], #MyBar.Off(g)
        local label = string.format(T("mb_off_n"), T(group[1]), off)
        b:SetText(off > 0 and label or (ns.C.dim .. label .. "|r"))
        Put(b, 20, top - 34 - (g - 1) * 28); skin(b, g == MyBar.group and "primary" or "normal")
        Show(b, add)
    end
    local off = add and MyBar.Off(MyBar.group) or {}
    if add and #off == 0 then
        set.mbEmpty:SetText(T("mb_group_full")); Put(set.mbEmpty, 230, top - 40); set.mbEmpty:SetWidth(W - 260); set.mbEmpty:Show()
    end
    for i, key in ipairs(off) do
        local row = AddRow(set, page, i)
        row.key = key
        row:SetSize(W - 244, ADD_ROW - 1); Put(row, 224, top - 31 - (i - 1) * ADD_ROW)
        row.icon:SetTexture("Interface\\Icons\\" .. (ns.ITEM_ICONS[key] or "INV_Misc_QuestionMark"))
        row.name:SetText(T("name_" .. key)); row.desc:SetText(MyBar.Short(key))
        row.add:SetText(T("mb_add_btn")); skin(row.add, "normal")
        row:Show()
    end
    for i = #off + 1, #set.mbAddRows do set.mbAddRows[i]:Hide() end
    Info(set, set.infoKey)
end
