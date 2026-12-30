-- Farol — ficha do item (3.84): na Central, clicar num item em Onde está o item (ou na Busca e na Lista de compras) abre,
-- no lugar da lista, uma tela só com o que o Farol já anotou dele: onde está, quem sabe fazer, onde é usado, meta de farm,
-- guardado e lista de compras. Só junta e mostra: nada novo é lido do jogo, salvo ou enviado. Criar meta e guardar são os
-- caminhos de sempre dos módulos, só no clique.
-- Farol — item sheet (3.84): everything Farol already noted about one item on one screen.

local _, ns = ...
local T = ns.T
local ItemSheet = {}
ns.ItemSheet = ItemSheet

local STR = ns.STRINGS
do
    local pt = {
        fi_total = "%s no total",
        fi_have = "Você tem %s deste item", fi_have0 = "Nenhum personagem tem este item",
        fi_ok = "Nada pendente, pelo que o Farol anotou.",
        fi_s_shop = "faltam %s para a lista de compras", fi_s_farm = "faltam %s para a meta de farm",
        fi_s_mail = "%s no correio", fi_s_keep = "guardado para depois",
        fi_c_where = "Onde está", fi_c_craft = "Quem sabe fazer", fi_c_used = "Usado em", fi_c_farm = "Meta de farm",
        fi_c_keep = "Guardado para depois", fi_c_shop = "Lista de compras",
        fi_nobody = "Ninguém tem, pelo que foi anotado.", fi_more = "+%d (passe o mouse)",
        fi_no_craft = "Ninguém, pelo que foi anotado.", fi_no_craft2 = "Abra a profissão para o Farol anotar.",
        fi_can = "Materiais para", fi_no_used = "Nenhuma receita anotada usa.",
        fi_used_n = "%d receitas", fi_used_n_1 = "1 receita", fi_each = "%d cada",
        fi_no_farm = "Nenhuma meta para este item.", fi_farm_new = "Criar meta de %d", fi_farm_who = "deste personagem",
        fi_progress = "Tem", fi_of = "%s de %s", fi_lack = "Falta", fi_done = "alcançada",
        fi_no_keep = "Este item não está guardado.", fi_keep_new = "Guardar este item", fi_why = "Motivo",
        fi_no_shop = "Não está na lista de compras.", fi_need = "Precisa", fi_complete = "completo",
        fi_open_craft = "Abrir Receitas", fi_open_used = "Abrir Receitas", fi_open_farm = "Abrir Metas",
        fi_open_keep = "Abrir Guardados", fi_open_shop = "Abrir Lista de compras",
        fi_click = "clique num item para ver tudo dele", fi_click_shop = "Clique num item para ver tudo dele.",
        news_itemsheet = "Ficha do item: na Central, clique num item (em Onde está o item, na Busca ou na Lista de compras) e veja tudo dele numa tela só",
    }
    local en = {
        fi_total = "%s in total",
        fi_have = "You have %s of this item", fi_have0 = "No character has this item",
        fi_ok = "Nothing pending, from what Farol noted.",
        fi_s_shop = "%s missing for the shopping list", fi_s_farm = "%s missing for the farm goal",
        fi_s_mail = "%s in the mail", fi_s_keep = "kept for later",
        fi_c_where = "Where it is", fi_c_craft = "Who can make it", fi_c_used = "Used in", fi_c_farm = "Farm goal",
        fi_c_keep = "Kept for later", fi_c_shop = "Shopping list",
        fi_nobody = "Nobody has it, from what was noted.", fi_more = "+%d (hover)",
        fi_no_craft = "Nobody, from what was noted.", fi_no_craft2 = "Open the profession so Farol can note it.",
        fi_can = "Materials for", fi_no_used = "No noted recipe uses it.",
        fi_used_n = "%d recipes", fi_used_n_1 = "1 recipe", fi_each = "%d each",
        fi_no_farm = "No goal for this item.", fi_farm_new = "Create goal of %d", fi_farm_who = "this character",
        fi_progress = "Have", fi_of = "%s of %s", fi_lack = "Missing", fi_done = "reached",
        fi_no_keep = "This item is not kept.", fi_keep_new = "Keep this item", fi_why = "Reason",
        fi_no_shop = "Not on the shopping list.", fi_need = "Needed", fi_complete = "complete",
        fi_open_craft = "Open Recipes", fi_open_used = "Open Recipes", fi_open_farm = "Open Goals",
        fi_open_keep = "Open Kept items", fi_open_shop = "Open Shopping list",
        fi_click = "click an item to see everything about it", fi_click_shop = "Click an item to see everything about it.",
        news_itemsheet = "Item sheet: in the hub, click an item (in Where is the item, Search or the Shopping list) and see everything about it on one screen",
    }
    for k, v in pairs(pt) do STR.pt[k] = v end
    for k, v in pairs(en) do STR.en[k] = v end
end

local U = ns.Sheet.Util
local Try, On, When, Dim, Good, Warn = U.Try, U.On, U.When, U.Dim, U.Good, U.Warn
local MAX_ID = 2147483647
local current -- item da ficha (só na sessão); de onde veio quem sabe é o caminho da Central (Hub.Back, 3.85)

local function ValidId(id)
    return type(id) == "number" and id == id and id >= 1 and id <= MAX_ID and id == math.floor(id)
end
local function Num(n) return type(n) == "number" and ns.Where.Short(n) or "--" end
local function Plain(text) return (string.gsub(string.gsub(text or "", "|c%x%x%x%x%x%x%x%x", ""), "|r", "")) end
local function Hub() return ns.Hub end

---------------------------------------------------------------------------
-- Leituras: tudo vem do que os módulos já sabem
---------------------------------------------------------------------------

local function FarmOf(id)
    local list = FarolCharDB and type(FarolCharDB.farm) == "table" and FarolCharDB.farm or {}
    for i, e in ipairs(list) do
        if type(e) == "table" and e.id == id then return (Try(ns.Farm.Statuses) or {})[i] end
    end
end
local function ShopOf(id)
    if not (ns.Shop and Try(ns.Shop.Enabled)) then return nil end
    for _, e in ipairs((Try(ns.Shop.List) or {}).items or {}) do if e.id == id then return e end end
end
local function KeepOf(id) return ns.Keep and Try(ns.Keep.Entry, id) or nil end

-- "bolsas 20 · banco 5"
local function Places(who)
    local parts = {}
    for _, f in ipairs({ "b", "k", "e", "m" }) do
        if (who[f] or 0) > 0 then parts[#parts + 1] = T("wh_in_" .. f) .. " " .. Num(who[f]) end
    end
    return table.concat(parts, " · ")
end
local function Seen(who)
    if who.me then return T("wh_now") end
    local t = math.max(who.k > 0 and who.kt or 0, (who.b > 0 or who.e > 0) and who.t or 0, who.m > 0 and who.mt or 0)
    return t > 0 and When(t) or "--"
end

-- 3.85: o nome de um personagem deste reino é clicável e abre a ficha dele
local function Known(name) return ns.Sheet.Has(name) and name or nil end

local ROWS = {}

function ROWS.where(d)
    local chars = d.r and d.r.chars or {}
    if #chars == 0 then return { Dim(T("fi_nobody")) } end
    local rows = {}
    for i, who in ipairs(chars) do
        if #chars > 3 and i == 6 and #chars > 6 then
            rows[#rows + 1] = Dim(string.format(T("fi_more"), #chars - 5))
            break
        end
        rows[#rows + 1] = { who.name, Num(who.total), name = true, char = Known(who.name), hit = #chars <= 3 and 35 or 17 }
        if #chars <= 3 then rows[#rows + 1] = Dim(Places(who) .. " · " .. Seen(who)) end
    end
    return rows, string.format(ns.TN("wh_chars", #chars), #chars)
end

function ROWS.craft(d)
    if not On("Recipes") then return nil, nil, "off" end
    local makers = Try(ns.Recipes.Makers, d.id) or {}
    if #makers == 0 then return { Dim(T("fi_no_craft")), Dim(T("fi_no_craft2")) } end
    local rows = {}
    for i, m in ipairs(makers) do
        if i > 4 then rows[#rows + 1] = Dim(string.format(T("fi_more"), #makers - 4)) break end
        rows[#rows + 1] = { m.name, m.level, name = true, char = Known(m.name), hit = #makers <= 2 and 35 or 17 }
        if #makers <= 2 then rows[#rows + 1] = Dim(m.prof) end
    end
    local can = Try(ns.Recipes.CanMake, d.id)
    if type(can) == "number" then rows[#rows + 1] = { T("fi_can"), can > 0 and Good(Num(can)) or "0" } end
    return rows
end

function ROWS.used(d)
    if not On("Recipes") then return nil, nil, "off" end
    local list = Try(ns.Recipes.UsedIn, d.id) or {}
    if #list == 0 then return { Dim(T("fi_no_used")) } end
    local rows = {}
    for i, u in ipairs(list) do
        if i == 6 and #list > 6 then rows[#rows + 1] = Dim(string.format(T("fi_more"), #list - 5)) break end
        rows[#rows + 1] = { u.name, string.format(T("fi_each"), u.q), name = true }
    end
    return rows, string.format(ns.TN("fi_used_n", #list), #list)
end

function ROWS.farm(d)
    local s = d.farm
    if not s then
        local target = d.shop and d.shop.need <= 100000 and d.shop.need or ns.Farm.DEFAULT_TARGET
        return { Dim(T("fi_no_farm")) }, nil, nil, { string.format(T("fi_farm_new"), target), function()
            ns.Farm.Set(d.id, d.name, target, true)
        end }
    end
    local rows = { { T("fi_progress"), string.format(T("fi_of"), Num(s.have), Num(s.target)) } }
    if s.have then
        rows[2] = { bar = math.max(0, math.min(1, s.have / s.target)), color = s.done and ns.C.good or ns.C.warn }
        rows[3] = s.done and { Good(T("fi_done")), "" } or { T("fi_lack"), Warn(Num(s.target - s.have)) }
    end
    return rows, T("fi_farm_who")
end

function ROWS.keep(d)
    local e = d.keep
    if not e then
        return { Dim(T("fi_no_keep")) }, nil, nil, { T("fi_keep_new"), function() ns.Keep.Set(d.id, d.name) end }
    end
    local rows = {}
    if e.r then rows[1] = { T("fi_why"), "" }; rows[2] = Dim(e.r) end
    local ready, text = Try(ns.Keep.Status, e)
    text = Plain(text)
    rows[#rows + 1] = { ready and Good(text) or text, "", small = true, fit = true }
    return rows
end

function ROWS.shop(d)
    if not On("Recipes") then return nil, nil, "off" end
    local e = d.shop
    if not e then return { Dim(T("fi_no_shop")) } end
    local rows = { { T("fi_need"), Num(e.need) }, { T("fi_progress"), Num(e.have) },
        e.lack > 0 and { T("fi_lack"), Warn(Num(e.lack)) } or { Good(T("fi_complete")), "" } }
    for i = 1, math.min(2, #e.plans) do rows[#rows + 1] = Dim(e.plans[i]) end
    return rows
end

local CARDS = {
    { key = "where", icon = "where" },
    { key = "craft", icon = "recipes", mod = "Recipes", open = function() Hub().Select("recipes") end },
    { key = "used", icon = "recipes", mod = "Recipes", open = function() Hub().Select("recipes") end },
    { key = "farm", icon = "goals", open = function() Hub().Select("goals") end },
    { key = "keep", icon = "keep", open = function() Hub().Select("keep") end },
    { key = "shop", icon = "shop", mod = "Recipes", open = function() Hub().Select("shop") end },
}

---------------------------------------------------------------------------
-- A tela (dentro da janela Onde está o item encaixada na Central)
---------------------------------------------------------------------------

local function Refresh() if ns.Where then ns.Where.Refresh() end end

-- A lista inteira de um cartão ao passar o mouse (no cartão só cabem as primeiras linhas).
local function CardTip(card)
    local d, key = ItemSheet.data, card.def.key
    if not (d and GameTooltip) then return end
    local lines = {}
    if key == "where" and d.r then
        for _, who in ipairs(d.r.chars) do lines[#lines + 1] = { who.name .. " — " .. Num(who.total), Places(who) .. " · " .. Seen(who) } end
    elseif key == "used" and On("Recipes") then
        for _, u in ipairs(Try(ns.Recipes.UsedIn, d.id) or {}) do lines[#lines + 1] = { u.name, string.format(T("fi_each"), u.q) } end
    elseif key == "craft" and On("Recipes") then
        for _, m in ipairs(Try(ns.Recipes.Makers, d.id) or {}) do lines[#lines + 1] = { m.name, m.prof .. " " .. m.level } end
    elseif key == "keep" and d.keep then
        if d.keep.r then lines[1] = { d.keep.r, "" } end
        local _, text = Try(ns.Keep.Status, d.keep)
        lines[#lines + 1] = { Plain(text), "" }
    end
    if #lines == 0 then return end
    GameTooltip:SetOwner(card, "ANCHOR_RIGHT")
    GameTooltip:AddLine(d.name, 1, 0.82, 0)
    for i, l in ipairs(lines) do
        if i > 30 then GameTooltip:AddLine("+" .. (#lines - 30), 0.75, 0.75, 0.75) break end
        GameTooltip:AddDoubleLine(l[1], l[2], 1, 1, 1, 0.85, 0.85, 0.85)
    end
    GameTooltip:Show()
end

local function Build(frame)
    local f = CreateFrame("Frame", "FarolItemSheet", frame)
    f:SetPoint("TOPLEFT", 6, -4)
    frame.itemSheet = f
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetSize(22, 22); f.icon:SetPoint("TOPLEFT", 0, 0)
    f.name = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    f.name:SetPoint("TOPLEFT", 30, -3); f.name:SetJustifyH("LEFT")
    if f.name.SetWordWrap then f.name:SetWordWrap(false) end
    f.total = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    f.total:SetPoint("TOPRIGHT", -4, -4); f.total:SetJustifyH("RIGHT")
    -- o item inteiro no tooltip do próprio jogo, só leitura
    f.hover = CreateFrame("Frame", nil, f)
    f.hover.farolOverlay = true -- fica sobre o ícone e o nome (tests/layout_check.lua)
    f.hover:SetPoint("TOPLEFT", 0, 0); f.hover:SetSize(260, 22); f.hover:EnableMouse(true)
    f.hover:SetScript("OnEnter", function(self)
        local d = ItemSheet.data
        if not (d and GameTooltip) then return end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
        if not (GameTooltip.SetItemByID and pcall(GameTooltip.SetItemByID, GameTooltip, d.id)) then GameTooltip:AddLine(d.name, 1, 1, 1) end
        GameTooltip:Show()
    end)
    f.hover:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    f.strip = Hub().Kit.Card(f, 0, -30, 100, 40)
    f.strip.title:SetFontObject("GameFontNormal")
    f.strip.title:ClearAllPoints(); f.strip.title:SetPoint("TOPLEFT", 12, -7)
    f.why = f.strip:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f.why:SetPoint("TOPLEFT", 12, -23); f.why:SetJustifyH("LEFT")
    if f.why.SetWordWrap then f.why:SetWordWrap(false) end
    ns.Sheet.AddCards(f, CARDS, "fi_c_", "FarolItemSheetGo_", Refresh)
    for _, card in ipairs(f.cards) do
        card:SetScript("OnEnter", CardTip)
        card:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    end
    return f
end

local function Read(id)
    local r = (Try(ns.Where.Search, string.format("|Hitem:%d|h", id)) or {})[1]
    local name, q = Try(ns.Where.NameOf, id)
    return { id = id, r = r, name = type(name) == "string" and name or "#" .. id, q = q, total = r and r.total or 0,
        farm = FarmOf(id), shop = ShopOf(id), keep = KeepOf(id) }
end

-- Chamada pela janela Onde está o item: true = a ficha está na tela e a lista fica escondida.
function ItemSheet.Show(frame, W)
    local f = frame.itemSheet
    if not (current and frame.farolInHub) then
        ItemSheet.data = nil
        if f then f:Hide() end
        return false
    end
    f = f or Build(frame)
    W = W - 12
    ns.Sheet.Place(f, W)
    f:Show()
    local d = Read(current)
    ItemSheet.data = d
    f.icon:SetTexture(ns.ItemIcon and ns.ItemIcon(d.id) or nil)
    f.total:SetText(string.format(T("fi_total"), Num(d.total)))
    local tw = (Try(f.total.GetStringWidth, f.total) or 100) * 1.18
    local room = math.max(60, W - 30 - tw - 20)
    f.name:SetWidth(room); ns.Search.Fit(f.name, d.name, room)
    local cr, cg, cb = ns.Where.QualityColor(d.q)
    if cr then f.name:SetTextColor(cr, cg, cb) else f.name:SetTextColor(1, 0.82, 0) end
    -- O resumo: o que falta primeiro
    local parts, mail = {}, 0
    for _, who in ipairs(d.r and d.r.chars or {}) do mail = mail + (who.m or 0) end
    if d.shop and d.shop.lack > 0 then parts[#parts + 1] = string.format(T("fi_s_shop"), Num(d.shop.lack)) end
    if d.farm and d.farm.have and not d.farm.done then parts[#parts + 1] = string.format(T("fi_s_farm"), Num(d.farm.target - d.farm.have)) end
    if mail > 0 then parts[#parts + 1] = string.format(T("fi_s_mail"), Num(mail)) end
    if d.keep then parts[#parts + 1] = T("fi_s_keep") end
    f.strip.title:SetText(d.total > 0 and string.format(T("fi_have"), Num(d.total)) or T("fi_have0"))
    Hub().SheetKit.FitParts(f.why, #parts > 0 and table.concat(parts, " · ") or T("fi_ok"), W - 24, f.strip)
    ns.Sheet.DrawCards(f, ROWS, "fi_open_", d)
    return true
end

ItemSheet.Valid = ValidId -- 3.86: Kit.Link só põe a linha em item com ficha
function ItemSheet.Current() return current end

-- Outra seção (ou o botão da lateral): volta para a lista.
function ItemSheet.Forget()
    if not current then return end
    current = nil
    Refresh()
end

-- Mostra a ficha na janela já encaixada, sem mexer no caminho (usado pelo Voltar da Central, 3.85).
function ItemSheet.Put(id)
    if not ValidId(id) then return end
    current = id
    Refresh()
end

-- Abre a ficha de um item. Só na Central; com janelas soltas devolve false (quem chama segue o caminho de sempre).
function ItemSheet.Open(id)
    local H = Hub()
    if not (ValidId(id) and ns.Where and H and H.Enabled and H.Enabled()) then return false end
    local shown = H.Frame and H.Frame() and H.Frame():IsShown()
    local list = not shown or H.Current() == "where"
    if not shown then H.Open("where") elseif not list then H.Select("where") end
    if list and current ~= id then H.Step() end -- 3.85: o Voltar da Central leva de volta à lista
    ItemSheet.Put(id)
    H.UpdateHead()
    return true
end
