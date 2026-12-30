-- Farol - Lista de compras (3.62): junta numa lista só o que falta para os planos de "Fabricar" (3.58) e para as metas
-- de farm, somando o mesmo material de todos os planos, com quanto você tem em todos os personagens (Onde está o item)
-- e onde está. Vem com o registro de receitas (recipeLog); nada novo é salvo: tudo é conta feita na hora. Só lê.
-- Farol - Shopping list (3.62): one list of what your craft plans and farm goals still need, across all characters.
local _, ns = ...

local Shop = {}
ns.Shop = Shop

local STRINGS = {
    pt = {
        sh_title       = "Lista de compras",
        sh_sub         = "o que falta para seus planos e metas",
        sh_items       = "%d itens", sh_items_1 = "%d item",
        sh_missing     = "faltam %d", sh_missing_1 = "falta %d",
        sh_lack        = "falta %d",
        sh_done        = "completo",
        sh_have        = "tem %d de %d",
        sh_nobody      = "ninguém tem ainda",
        sh_craft       = "%s sabe fazer",
        sh_farm_tag    = "meta de farm",
        sh_empty       = "Nada na lista ainda. Escolha \"Quero fazer\" numa receita (seção Receitas) ou crie uma meta de farm (seção Metas).",
        sh_unknown     = "%d planos sem materiais anotados: abra a janela da profissão de quem faz.",
        sh_unknown_1   = "%d plano sem materiais anotados: abra a janela da profissão de quem faz.",
        sh_click       = "Clique num item para ver onde ele está.",
        sh_off_title   = "Lista de compras desligada",
        sh_off_text    = "A lista de compras vem com o registro de receitas. Ligue o registro, abra a janela da profissão\nde cada personagem e escolha \"Quero fazer\" numa receita: a lista soma o que falta.",
        sh_turn_on     = "Ligar registro de receitas",
        sh_sum_title   = "Resumo",
        sh_sum_sub     = "de onde vem a lista",
        sh_sum_plans   = "Planos de fabricar",
        sh_sum_farms   = "Metas de farm",
        sh_sum_items   = "Itens na lista",
        sh_sum_lack    = "Itens faltando",
        sh_farm_btn    = "Criar metas de farm",
        sh_farm_hint   = "Uma meta de farm para cada item que falta (até 10 metas no total).",
        sh_farm_done   = "Lista de compras: %d metas de farm criadas ou ajustadas.",
        sh_farm_done_1 = "Lista de compras: %d meta de farm criada ou ajustada.",
        sh_farm_none   = "Lista de compras: nada a criar, está tudo completo.",
        sh_note_title  = "Como conta",
        sh_note        = "Soma bolsas, banco, o que está vestido e o correio de todos os personagens deste reino (Onde está o item). Preço do leilão não aparece: o Farol não lê o leilão.",
        sh_chat_head   = "Lista de compras (%s):",
        sh_chat_line   = "  %s: %s (%s) — %s",
        sh_chat_ok     = "  %s: completo (%s)",
        sh_chat_more   = "  ... e mais %d itens.", sh_chat_more_1 = "  ... e mais %d item.",
        sh_chat_none   = "Lista de compras vazia: escolha \"Quero fazer\" numa receita ou crie uma meta de farm.",
        sh_off_hint    = "A lista de compras vem com o registro de receitas: /farol receitas ligar",
        sh_usage       = "uso: /farol compras [metas]",
        hub_shop       = "Lista de compras",
        hub_st_shop    = "%d itens", hub_st_shop_1 = "%d item",
        hub_goal_shop  = "Lista de compras",
        help_shop      = "  /farol compras        - lista de compras: o que falta para seus planos de fabricar e metas de farm (metas = cria as metas de farm)",
        news_shop      = "Lista de compras (vem com o registro de receitas): tudo o que seus planos de fabricar e metas de farm pedem numa lista só, com quanto você tem em todos os personagens. Central › Lista de compras ou /farol compras.",
    },
    en = {
        sh_title       = "Shopping list",
        sh_sub         = "what your plans and goals still need",
        sh_items       = "%d items", sh_items_1 = "%d item",
        sh_missing     = "%d missing", sh_missing_1 = "%d missing",
        sh_lack        = "%d missing",
        sh_done        = "complete",
        sh_have        = "have %d of %d",
        sh_nobody      = "nobody has any yet",
        sh_craft       = "%s can make it",
        sh_farm_tag    = "farm goal",
        sh_empty       = "Nothing on the list yet. Pick \"I want to make\" on a recipe (Recipes section) or create a farm goal (Goals section).",
        sh_unknown     = "%d plans with no materials noted: open the profession window of whoever makes them.",
        sh_unknown_1   = "%d plan with no materials noted: open the profession window of whoever makes it.",
        sh_click       = "Click an item to see where it is.",
        sh_off_title   = "Shopping list is off",
        sh_off_text    = "The shopping list comes with the recipe log. Turn the log on, open each character's profession\nwindow and pick \"I want to make\" on a recipe: the list adds up what is missing.",
        sh_turn_on     = "Turn the recipe log on",
        sh_sum_title   = "Summary",
        sh_sum_sub     = "where the list comes from",
        sh_sum_plans   = "Craft plans",
        sh_sum_farms   = "Farm goals",
        sh_sum_items   = "Items on the list",
        sh_sum_lack    = "Items missing",
        sh_farm_btn    = "Make farm goals",
        sh_farm_hint   = "One farm goal for each missing item (up to 10 goals in all).",
        sh_farm_done   = "Shopping list: %d farm goals created or updated.",
        sh_farm_done_1 = "Shopping list: %d farm goal created or updated.",
        sh_farm_none   = "Shopping list: nothing to create, everything is complete.",
        sh_note_title  = "How it counts",
        sh_note        = "Adds up bags, bank, what is equipped and the mail of all characters on this realm (Where is the item). No auction prices: Farol does not read the auction house.",
        sh_chat_head   = "Shopping list (%s):",
        sh_chat_line   = "  %s: %s (%s) — %s",
        sh_chat_ok     = "  %s: complete (%s)",
        sh_chat_more   = "  ... and %d more items.", sh_chat_more_1 = "  ... and %d more item.",
        sh_chat_none   = "The shopping list is empty: pick \"I want to make\" on a recipe or create a farm goal.",
        sh_off_hint    = "The shopping list comes with the recipe log: /farol recipes on",
        sh_usage       = "usage: /farol shopping [goals]",
        hub_shop       = "Shopping list",
        hub_st_shop    = "%d items", hub_st_shop_1 = "%d item",
        hub_goal_shop  = "Shopping list",
        help_shop      = "  /farol shopping        - shopping list: what your craft plans and farm goals still need (goals = make the farm goals)",
        news_shop      = "Shopping list (comes with the recipe log): everything your craft plans and farm goals need in one list, with how much you hold across all characters. Hub › Shopping list or /farol shopping.",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function TN(key, n) return string.format(ns.TN and ns.TN(key, n) or T(key), n) end
local function Print(msg) ns.Print(msg) end

local MAX_ID = 2147483647
local MAX_NEED = 1e8
local CHAT_MAX = 10
local TTL = 60 -- s: cartas que expiram e nomes que o jogo carrega depois

local function Int(v, lo, hi)
    if type(v) ~= "number" or v ~= v or v ~= math.floor(v) or v < lo or v > hi then return nil end
    return v
end
local function Clock()
    local ok, t = pcall(Shop.clock or time)
    return ok and type(t) == "number" and t == t and t or 0
end

function Shop.Enabled()
    return ns.Recipes and ns.Recipes.Enabled and ns.Recipes.Enabled() or false
end

-- Planos ("Quero fazer N", 3.58) e metas de farm; só leitura das tabelas salvas (já validadas ao carregar).
local function Plans()
    local db = ns.GetDB and ns.GetDB()
    local list = db and rawget(db, "craftPlans")
    return type(list) == "table" and list or {}
end
local function Farms()
    local list = type(FarolCharDB) == "table" and FarolCharDB.farm
    return type(list) == "table" and list or {}
end

-- Assinatura do que entra na conta (no máx. 10 planos + 10 metas: barata a cada segundo).
local function Signature()
    local parts = {}
    for _, p in ipairs(Plans()) do
        if type(p) == "table" then parts[#parts + 1] = tostring(p.r) .. "x" .. tostring(p.n) end
    end
    parts[#parts + 1] = "|"
    for _, f in ipairs(Farms()) do
        if type(f) == "table" then parts[#parts + 1] = tostring(f.id) .. "x" .. tostring(f.c) end
    end
    return table.concat(parts, ",")
end

local cache -- { out, at, sig, rec, mail }
function Shop.Touch() cache = nil end

local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if ok then return a, b end
    return nil
end

-- A lista: { items = { {id, name, need, have, lack, r, plans = {nomes}, farm = bool, crafters = {nomes}} }, plans, farms,
-- unknown, lack }. Ordem: o que falta mais primeiro, os completos no fim. A tabela devolvida é compartilhada: só ler.
local function Build()
    local out = { items = {}, plans = 0, farms = 0, unknown = 0, lack = 0 }
    if not Shop.Enabled() then return out end
    local Recipes = ns.Recipes
    local need, uses, farm, order = {}, {}, {}, {}
    local function Want(id, amount)
        if not need[id] then need[id] = 0; uses[id] = {}; order[#order + 1] = id end
        need[id] = math.min(MAX_NEED, need[id] + amount)
    end
    for _, p in ipairs(Plans()) do
        local r, n = type(p) == "table" and Int(p.r, 1, MAX_ID), type(p) == "table" and Int(p.n, 1, 999)
        if r and n then
            out.plans = out.plans + 1
            local mats = Call(Recipes.Mats, r)
            if type(mats) == "table" and #mats > 0 then
                local name = Call(Recipes.NameOf, r, 0) or ("#" .. r)
                for _, m in ipairs(mats) do
                    local id, q = type(m) == "table" and Int(m.i, 1, MAX_ID), type(m) == "table" and Int(m.q, 1, 1000)
                    if id and q then
                        Want(id, q * n)
                        local list = uses[id]
                        if #list < 5 then list[#list + 1] = name end
                    end
                end
            else
                out.unknown = out.unknown + 1
            end
        end
    end
    -- Meta de farm do mesmo item: vale a maior (a meta criada pela própria lista não soma de novo).
    for _, f in ipairs(Farms()) do
        local id, c = type(f) == "table" and Int(f.id, 1, MAX_ID), type(f) == "table" and Int(f.c, 1, 100000)
        if id and c then
            out.farms = out.farms + 1
            if not need[id] then Want(id, 0) end
            need[id] = math.max(need[id], c)
            farm[id] = true
        end
    end
    local memo = {}
    local Where = ns.Where
    for _, id in ipairs(order) do
        local have, r = 0, nil
        if Where and Where.Holdings then
            local ok, total, rec = pcall(Where.Holdings, id, memo)
            if ok and type(total) == "number" and total == total and total >= 0 and total < 1e12 then have, r = total, rec end
        end
        local name = Where and Call(Where.NameOf, id)
        if type(name) ~= "string" or name == "" then
            name = nil
            for _, f in ipairs(Farms()) do if f.id == id and type(f.n) == "string" then name = f.n end end
            name = name or ("#" .. id)
        end
        local lack = math.max(0, need[id] - have)
        local crafters = {}
        if lack > 0 then
            local who = Call(Recipes.Crafters, id)
            if type(who) == "table" then crafters = who end
        end
        out.items[#out.items + 1] = { id = id, name = name, need = need[id], have = have, lack = lack, r = r,
            plans = uses[id], farm = farm[id] or false, crafters = crafters }
        if lack > 0 then out.lack = out.lack + 1 end
    end
    table.sort(out.items, function(a, b)
        if (a.lack > 0) ~= (b.lack > 0) then return a.lack > 0 end
        if a.lack ~= b.lack then return a.lack > b.lack end
        local na, nb = string.lower(a.name), string.lower(b.name)
        if na ~= nb then return na < nb end
        return a.id < b.id
    end)
    return out
end

function Shop.List()
    local enabled = Shop.Enabled()
    local mailOn = ns.Mail and ns.Mail.Enabled and ns.Mail.Enabled() or false
    local now = Clock()
    local sig = Signature()
    local c = cache
    if c and c.rec == enabled and c.mail == mailOn and c.sig == sig and now >= c.at and now - c.at < TTL then
        return c.out
    end
    local ok, out = pcall(Build)
    if not ok or type(out) ~= "table" then out = { items = {}, plans = 0, farms = 0, unknown = 0, lack = 0 } end
    cache = { out = out, at = now, sig = sig, rec = enabled, mail = mailOn }
    return out
end

-- "Você 9 · Mira 8 (banco)" ou "ninguém tem ainda".
function Shop.WhereText(e, max)
    if type(e) ~= "table" or not e.r or not (ns.Where and ns.Where.Parts) then return T("sh_nobody") end
    local ok, text = pcall(ns.Where.Parts, e.r, max or 3)
    return ok and type(text) == "string" and text ~= "" and text or T("sh_nobody")
end

-- Segunda linha da janela e do chat: "tem 21 de 40 · Você 9 · Mira 8 (banco) · Mira sabe fazer".
function Shop.Detail(e, max)
    local parts = { string.format(T("sh_have"), e.have, e.need) }
    if e.have > 0 then parts[#parts + 1] = Shop.WhereText(e, max) end
    if e.lack > 0 and #e.crafters > 0 and ns.Recipes and ns.Recipes.WhoText then
        parts[#parts + 1] = string.format(T("sh_craft"), ns.Recipes.WhoText(e.crafters, 2))
    end
    if e.farm then parts[#parts + 1] = T("sh_farm_tag") end
    return table.concat(parts, " · ")
end

-- Uma meta de farm para cada item que falta (alvo = quanto precisa, como o "Criar metas" da 3.58). Só no clique.
function Shop.MakeFarm()
    if not (Shop.Enabled() and ns.Farm and ns.Farm.Set) then return 0 end
    local made = 0
    for _, e in ipairs(Shop.List().items) do
        if e.lack > 0 and e.need <= 100000 then
            local ok, done = pcall(ns.Farm.Set, e.id, e.name, e.need)
            if ok and done then made = made + 1 end
        end
    end
    Shop.Touch()
    if made > 0 then Print(string.format(ns.TN("sh_farm_done", made), made)) else Print(T("sh_farm_none")) end
    if Shop.Refresh then pcall(Shop.Refresh) end
    return made
end

-- Para o Início (cartão Metas) e o cabeçalho da seção: itens na lista e quantos faltam.
function Shop.Counts()
    local list = Shop.List()
    return #list.items, list.lack
end

---------------------------------------------------------------------------
-- Janela (encaixa na Central como a seção "shop")
---------------------------------------------------------------------------

local ROW_H, ROWS, MAX_ROWS = 34, 12, 40
local LIST_W, SIDE_X, SIDE_W = 500, 520, 240
local window, RefreshWindow
local offset, lastLines, fit, ext = 0, 0, ROWS, 0

local function Kit() return ns.Hub and ns.Hub.Kit end
local function Fit(fs, text, width)
    if ns.Search and ns.Search.Fit then ns.Search.Fit(fs, text, width) else fs:SetText(text) end
end

local function CreateRow(frame, i)
    local row = CreateFrame("Button", "FarolShopRow" .. i, frame)
    row:SetSize(LIST_W - 22, ROW_H - 2)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(22, 22); row.icon:SetPoint("LEFT", 4, 0)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.name:SetPoint("TOPLEFT", 32, -2); row.name:SetJustifyH("LEFT")
    if row.name.SetWordWrap then row.name:SetWordWrap(false) end
    row.lack = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.lack:SetPoint("TOPRIGHT", -6, -2); row.lack:SetJustifyH("RIGHT")
    row.info = ns.Dim(row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    row.info:SetPoint("TOPLEFT", 32, -18); row.info:SetJustifyH("LEFT")
    if row.info.SetWordWrap then row.info:SetWordWrap(false) end
    row:SetScript("OnClick", function(self)
        if self.entry and ns.ItemSheet and ns.ItemSheet.Open(self.entry.id) then return end -- 3.84: na Central, a ficha dele
        if self.entry and ns.Where and ns.Where.Open then
            local name = self.entry.name
            pcall(ns.Where.Open, string.sub(name, 1, 1) == "#" and "" or name)
        end
    end)
    row:SetScript("OnEnter", function(self)
        local e = self.entry
        if not (GameTooltip and e) then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(e.name, 1, 1, 1)
        GameTooltip:AddLine(e.lack > 0 and string.format(T("sh_lack"), e.lack) or T("sh_done"), 1, 0.82, 0.2)
        GameTooltip:AddLine(Shop.Detail(e, 8), 0.85, 0.85, 0.85, true)
        if #e.plans > 0 then GameTooltip:AddLine(table.concat(e.plans, ", "), 0.75, 0.75, 0.75, true) end
        GameTooltip:AddLine(T(ns.Hub and ns.Hub.Enabled() and "fi_click_shop" or "sh_click"), 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    row:EnableMouseWheel(true)
    row:SetScript("OnMouseWheel", function(_, delta) Shop.Scroll(-(tonumber(delta) or 0) * 3) end)
    return row
end

local function CreateWindow()
    local frame = CreateFrame("Frame", "FarolShop", UIParent, ns.backdropTemplate)
    frame:SetSize(770, 566)
    frame:SetPoint("CENTER", 0, 20)
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    if frame.SetBackdrop then
        frame:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", tile = true, tileSize = 32, edgeSize = 32,
            insets = { left = 11, right = 12, top = 12, bottom = 11 } })
    end
    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("TOP", 0, -18)
    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    frame.farolClose = close
    close:SetPoint("TOPRIGHT", -6, -6)
    frame.rows = {}
    for i = 1, MAX_ROWS do frame.rows[i] = CreateRow(frame, i) end
    frame.offText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.offText:SetJustifyH("LEFT"); frame.offText:SetJustifyV("TOP")
    frame.toggle = CreateFrame("Button", "FarolShopToggle", frame, "UIPanelButtonTemplate")
    frame.toggle:SetSize(210, 22)
    frame.toggle:SetScript("OnClick", function()
        if ns.Recipes and ns.Recipes.SetEnabled then pcall(ns.Recipes.SetEnabled, true) end
        Shop.Touch(); pcall(RefreshWindow)
    end)
    frame.farm = CreateFrame("Button", "FarolShopFarm", frame, "UIPanelButtonTemplate")
    frame.farm:SetSize(SIDE_W - 28, 22)
    frame.farm:SetScript("OnClick", function() Shop.MakeFarm() end)
    frame.farolDetail = function(on) frame.farolInHub = on and true or false; pcall(RefreshWindow) end
    frame.farolDetailSize = { 770, 530 }
    frame:SetScript("OnShow", function() pcall(RefreshWindow) end)
    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseWheel", function(_, delta) Shop.Scroll(-(tonumber(delta) or 0) * 3) end)
    frame:Hide()
    tinsert(UISpecialFrames, "FarolShop")
    ns.MakeToplevel(frame)
    return frame
end

local function HideAll(frame)
    for _, row in ipairs(frame.rows) do row:Hide() end
    frame.offText:Hide(); frame.toggle:Hide(); frame.farm:Hide()
    local K = Kit()
    if K then K.ShowPanels(frame, false) end
end

local function ShowRow(row, e, width)
    row.entry = e
    row:SetWidth(width)
    row.icon:SetTexture(ns.ItemIcon and ns.ItemIcon(e.id) or "Interface\\Icons\\INV_Misc_QuestionMark")
    local right = e.lack > 0 and (ns.C.warn .. string.format(T("sh_lack"), e.lack) .. "|r")
        or (ns.C.good .. T("sh_done") .. "|r")
    row.lack:SetText(right)
    local ok, rw = pcall(row.lack.GetStringWidth, row.lack)
    rw = (ok and type(rw) == "number" and rw == rw) and math.ceil(rw * 1.15) + 6 or 90
    local nameW = math.max(40, width - 44 - rw)
    row.name:SetWidth(nameW)
    Fit(row.name, e.name, nameW)
    if e.lack == 0 then row.name:SetText(ns.C.dim .. row.name:GetText() .. "|r") end
    ns.Hub.Kit.Underline(row, row.name, true) -- 3.86: a linha inteira já abre a ficha
    row.info:SetWidth(width - 40)
    Fit(row.info, Shop.Detail(e, 3), width - 40)
    row.name:Show(); row.lack:Show(); row.info:Show(); row.icon:Show()
    row:Show()
end

function Shop.Scroll(step)
    offset = math.max(0, math.min(offset + (step or 0), math.max(0, lastLines - fit)))
    pcall(RefreshWindow)
end

RefreshWindow = function()
    if not window or not window:IsShown() then return end
    local frame = window
    local K = Kit()
    frame.title:SetText(T("sh_title"))
    if frame.farolInHub then frame.title:Hide() else frame.title:Show() end
    frame.toggle:SetText(T("sh_turn_on"))
    frame.farm:SetText(T("sh_farm_btn"))
    HideAll(frame)
    local top = frame.farolInHub and -10 or -44
    if not Shop.Enabled() or not K then
        frame.offText:ClearAllPoints(); frame.offText:SetPoint("TOPLEFT", 30, top - 40); frame.offText:SetWidth(700)
        frame.offText:SetText(T("sh_off_text")); frame.offText:Show()
        if K then
            local p = K.Panel(frame, "off", 10, top, 750, 160)
            for _, part in ipairs(p.parts) do part:Show() end
            p.title:SetText(T("sh_off_title")); p.sub:SetText("")
        end
        frame.toggle:ClearAllPoints(); frame.toggle:SetPoint("TOPLEFT", 30, top - 120); frame.toggle:Show()
        if K and K.Skin then K.Skin(frame.toggle, frame.farolInHub and "primary" or nil) end
        return
    end
    K.ShowPanels(frame, true)
    local off = frame.farolPanels and frame.farolPanels.off
    if off then for _, part in ipairs(off.parts) do part:Hide() end end
    local W, H = 770, 530
    if frame.farolInHub then W, H = K.Area(frame, 770, 530) end
    ext = W - 770
    local listH = frame.farolInHub and (H - 30) or 500
    fit = math.max(1, math.min(MAX_ROWS, math.floor((listH - 70) / ROW_H)))
    local list = Shop.List()
    -- Lista
    local panel = K.Panel(frame, "list", 10, top, LIST_W + ext, listH)
    panel.title:SetText(T("sh_title"))
    panel.sub:SetText(#list.items > 0 and (TN("sh_items", #list.items) .. " · " .. TN("sh_missing", list.lack)) or T("sh_sub"))
    lastLines = #list.items
    offset = math.max(0, math.min(offset, math.max(0, lastLines - fit)))
    local rowW = LIST_W + ext - 28
    for i, row in ipairs(frame.rows) do
        local e = i <= fit and list.items[offset + i]
        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 22, top - 36 - (i - 1) * ROW_H)
        if e then ShowRow(row, e, rowW) end
    end
    local shown = math.min(fit, #list.items)
    local foot = ns.Dim(K.Text(frame, "foot", "GameFontHighlightSmall", 24, top - 36 - shown * ROW_H - 8, LIST_W + ext - 36))
    if foot.SetWordWrap then foot:SetWordWrap(true) end
    local lines = {}
    if #list.items == 0 then lines[#lines + 1] = T("sh_empty") else lines[#lines + 1] = T(ns.Hub and ns.Hub.Enabled() and "fi_click_shop" or "sh_click") end
    if list.unknown > 0 then lines[#lines + 1] = string.format(ns.TN("sh_unknown", list.unknown), list.unknown) end
    foot:SetText(table.concat(lines, "\n"))
    -- Resumo
    local sx = SIDE_X + ext
    local side = K.Panel(frame, "sum", sx, top, SIDE_W, 250)
    side.title:SetText(T("sh_sum_title")); side.sub:SetText(T("sh_sum_sub"))
    local stats = { { "sh_sum_plans", list.plans }, { "sh_sum_farms", list.farms }, { "sh_sum_items", #list.items },
        { "sh_sum_lack", list.lack } }
    for i, s in ipairs(stats) do
        local y = top - 36 - (i - 1) * 22
        local label = K.Text(frame, "sl" .. i, "GameFontHighlight", sx + 12, y, SIDE_W - 80)
        local value = K.Text(frame, "sv" .. i, "GameFontHighlight", sx + SIDE_W - 62, y, 50, "RIGHT")
        label:SetText(T(s[1]))
        local color = (i == 4 and s[2] > 0) and ns.C.warn or ""
        value:SetText(color .. s[2] .. (color ~= "" and "|r" or ""))
    end
    frame.farm:ClearAllPoints(); frame.farm:SetPoint("TOPLEFT", sx + 14, top - 136); frame.farm:Show()
    if frame.farm.SetEnabled then frame.farm:SetEnabled(list.lack > 0) end
    local hint = ns.Dim(K.Text(frame, "farmHint", "GameFontHighlightSmall", sx + 12, top - 166, SIDE_W - 24))
    if hint.SetWordWrap then hint:SetWordWrap(true) end
    hint:SetText(T("sh_farm_hint"))
    local note = K.Panel(frame, "note", sx, top - 258, SIDE_W, 190)
    note.title:SetText(T("sh_note_title")); note.sub:SetText("")
    local text = ns.Dim(K.Text(frame, "noteText", "GameFontHighlightSmall", sx + 12, top - 292, SIDE_W - 24))
    if text.SetWordWrap then text:SetWordWrap(true) end
    text:SetText(T("sh_note"))
    -- 3.47: na Central, o interruptor do registro fica no cabeçalho da seção
end

function Shop.Refresh() if window and window:IsShown() then pcall(RefreshWindow) end end

function Shop.ToggleWindow()
    window = window or CreateWindow()
    if window:IsShown() then window:Hide() else window:Show() end
end

function Shop.Open()
    window = window or CreateWindow()
    if not window:IsShown() then window:Show() else pcall(RefreshWindow) end
end

---------------------------------------------------------------------------
-- Comando: /farol compras [metas]
---------------------------------------------------------------------------

local WORDS = { metas = "farm", meta = "farm", farm = "farm", goals = "farm",
    lista = "list", list = "list", chat = "list" }

local function PrintList()
    if not Shop.Enabled() then Print(T("sh_off_hint")) return end
    local list = Shop.List()
    if #list.items == 0 then
        Print(T("sh_chat_none"))
        if list.unknown > 0 then Print(string.format(ns.TN("sh_unknown", list.unknown), list.unknown)) end
        return
    end
    Print(string.format(T("sh_chat_head"), TN("sh_items", #list.items) .. ", " .. TN("sh_missing", list.lack)))
    for i = 1, math.min(CHAT_MAX, #list.items) do
        local e = list.items[i]
        if e.lack > 0 then
            local where = e.have > 0 and Shop.WhereText(e, 3) or T("sh_nobody")
            Print(string.format(T("sh_chat_line"), e.name, string.format(T("sh_lack"), e.lack),
                string.format(T("sh_have"), e.have, e.need), where))
        else
            Print(string.format(T("sh_chat_ok"), e.name, string.format(T("sh_have"), e.have, e.need)))
        end
    end
    local extra = #list.items - CHAT_MAX
    if extra > 0 then Print(string.format(ns.TN("sh_chat_more", extra), extra)) end
    if list.unknown > 0 then Print(string.format(ns.TN("sh_unknown", list.unknown), list.unknown)) end
end

function Shop.HandleCommand(rest)
    rest = ns.Trim and ns.Trim(rest or "") or ""
    if #rest > 200 then Print(T("sh_usage")) return end
    local action = WORDS[string.lower(rest)]
    if rest == "" then
        Shop.Open()
        PrintList()
    elseif action == "list" then
        PrintList()
    elseif action == "farm" then
        if not Shop.Enabled() then Print(T("sh_off_hint")) return end
        Shop.MakeFarm()
    else
        Print(T("sh_usage"))
    end
end
