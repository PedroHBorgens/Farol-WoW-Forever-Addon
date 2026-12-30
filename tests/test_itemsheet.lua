-- Ficha do item (3.84): na Central, clicar num item abre tudo o que o Farol anotou dele numa tela só.
-- Item sheet (3.84): click an item to see everything Farol noted about it on one screen.

local NOW = os.time()
local DAY = 86400

local function setup(Mock, extra)
    local H = Mock.new({ locale = "ptBR" })
    local saved = { items = { fps = true }, hub = true, hubNew = true, startPending = false, mailLog = true, recipeLog = true }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:login(saved); H:event("PLAYER_ENTERING_WORLD", true, false)
    local db = H.ns.GetDB()
    local _, realm = H.ns.CurrentCharacter()
    rawget(db, "whereNames")[2318] = { n = "Couro Macio", q = 1, t = NOW }
    rawget(db, "whereNames")[2320] = { n = "Linha Grossa", q = 1, t = NOW }
    rawget(db, "whereNames")[4242] = { n = "Bolsa de Couro", q = 2, t = NOW }
    local wc = rawget(db, "whereChars"); wc[realm] = wc[realm] or {}
    wc[realm].Mira = { t = NOW, kt = NOW - DAY, b = { [2318] = 20, [2320] = 3 }, k = { [2318] = 5 }, e = {} }
    rawget(db, "mailChars")[realm] = { Tor = { t = NOW, l = { { x = NOW + 5 * DAY, i = { [2318] = 12 } } } } }
    wc[realm].Tor = { t = NOW, b = { [4242] = 1 }, k = {}, e = {} }
    rawget(db, "recipeChars")[realm] = { Tor = { t = NOW, p = { [165] = { n = "Curtume", s = 180, m = 225, t = NOW, r = { [900] = 4242, [901] = 0 } } } } }
    rawget(db, "recipeNames")[900] = { n = "Bolsa de Couro", t = NOW }
    rawget(db, "recipeNames")[901] = { n = "Botas Simples", t = NOW }
    rawget(db, "recipeMats")[900] = { t = NOW, m = { { i = 2318, q = 6 } } }
    rawget(db, "recipeMats")[901] = { t = NOW, m = { { i = 2318, q = 4 }, { i = 2320, q = 1 } } }
    for _, m in ipairs({ "Mail", "Recipes" }) do if H.ns[m].Touch then H.ns[m].Touch() end end
    return H, db, realm
end
local function sheet(H) return H.env.FarolItemSheet end
local function open(H) return sheet(H) ~= nil and sheet(H):IsShown() end
local function text(H, key)
    for _, c in ipairs(sheet(H).cards) do
        if c.def.key == key then
            local out = { H:text(c.title) .. "/" .. (H:text(c.sub) or "") }
            for _, r in ipairs(c.rows) do if r.left:IsShown() then out[#out + 1] = (H:text(r.left) or "") .. "=" .. (H:text(r.right) or "") end end
            return H.strip(table.concat(out, "|"))
        end
    end
end
local function clickItem(H, id)
    for _, row in ipairs(H.env.FarolWhere.rows) do if row:IsShown() and row.kind == "item" and row.r.id == id then H:click(row) return true end end
end

return {
    { "clicking an item opens its sheet with everything noted; Back returns to the same list", function(T, Mock)
        for _, new in ipairs({ true, false }) do
            local H = setup(Mock, { hubNew = new }); H.ns.Hub.Open("where")
            local W = H.env.FarolWhere
            W.search:SetText("couro"); W.search._scripts.OnTextChanged(W.search, true)
            T.ok(clickItem(H, 2318)); T.ok(open(H) and not W.search:IsShown() and not W.rows[1]:IsShown())
            local s = sheet(H)
            T.eq(H:text(s.name), "Couro Macio"); T.eq(H:text(s.total), "37 no total")
            T.eq(H:text(s.strip.title), "Você tem 37 deste item"); T.has(s.strip.farolFull or H:text(s.why), "12 no correio")
            T.has(text(H, "where"), "Onde está/2 personagens"); T.has(text(H, "where"), "Mira=25"); T.has(text(H, "where"), "bolsas 20 · banco 5")
            T.has(text(H, "where"), "Tor=12"); T.has(text(H, "where"), "correio 12")
            T.has(text(H, "used"), "Usado em/2 receitas"); T.has(text(H, "used"), "Bolsa de Couro=6 cada"); T.has(text(H, "used"), "Botas Simples=4 cada")
            T.has(text(H, "craft"), "Ninguém"); T.has(text(H, "farm"), "Nenhuma meta"); T.has(text(H, "keep"), "não está guardado")
            T.has(text(H, "shop"), "Não está na lista")
            for _, c in ipairs(s.cards) do T.ok(pcall(c:GetScript("OnEnter"), c)) end
            T.ok(pcall(s.hover:GetScript("OnEnter"), s.hover))
            H:click(H.env.FarolItemSheetBack)
            T.ok(not open(H) and W.search:IsShown() and W.rows[1]:IsShown()); T.eq(W.search:GetText(), "couro", "same search")
            T.ok(clickItem(H, 4242)); T.has(text(H, "craft"), "Tor=180/225"); T.has(text(H, "craft"), "Curtume"); T.has(text(H, "craft"), "Materiais para=6")
        end
    end },

    { "create a goal and keep the item, only on the click; the shopping list card and the summary follow", function(T, Mock)
        local H, db = setup(Mock); H.ns.Hub.Open("where")
        T.ok(H.ns.ItemSheet.Open(2318)); T.eq(#(H.env.FarolCharDB.farm or {}), 0); T.eq(#rawget(db, "keep"), 0)
        T.ok(H.ns.Recipes.SetPlan(900, 8)); H.ns.Where.Refresh()
        T.has(text(H, "shop"), "Precisa=48"); T.has(text(H, "shop"), "Tem=37"); T.has(text(H, "shop"), "Falta=11"); T.has(text(H, "shop"), "Bolsa de Couro")
        T.has(sheet(H).strip.farolFull or H:text(sheet(H).why), "faltam 11 para a lista")
        local b = H.env.FarolItemSheetGo_farm
        T.eq(H:text(b), "Criar meta de 48"); H:click(b)
        T.eq(#H.env.FarolCharDB.farm, 1); T.eq(H.env.FarolCharDB.farm[1].c, 48); T.ok(open(H)); T.eq(H:text(b), "Abrir Metas")
        H:click(H.env.FarolItemSheetGo_keep); T.eq(#rawget(db, "keep"), 1); T.eq(rawget(db, "keep")[1].id, 2318)
        T.eq(H:text(H.env.FarolItemSheetGo_keep), "Abrir Guardados")
        for key, section in pairs({ craft = "recipes", used = "recipes", farm = "goals", keep = "keep", shop = "shop" }) do
            H.ns.ItemSheet.Open(2318); H:click(H.env["FarolItemSheetGo_" .. key]); T.eq(H.ns.Hub.Current(), section, key); T.ok(not open(H))
        end
    end },

    { "features that are off say so; only the click turns them on", function(T, Mock)
        local H, db = setup(Mock, { recipeLog = false }); H.ns.Hub.Open("where"); H.ns.ItemSheet.Open(2318)
        for _, key in ipairs({ "craft", "used", "shop" }) do T.has(text(H, key), "Desligado") end
        T.eq(db.recipeLog, false); T.eq(H:text(H.env.FarolItemSheetGo_used), "Ligar")
        H:click(H.env.FarolItemSheetGo_used); T.eq(db.recipeLog, true); T.ok(open(H)); T.has(text(H, "used"), "2 receitas")
    end },

    { "from Search and the Shopping list, Back returns there; the sidebar shows the list", function(T, Mock)
        local H = setup(Mock); H.ns.Hub.Open("home"); H.ns.Recipes.SetPlan(900, 8)
        H.ns.Hub.Select("shop"); H:click(H.env.FarolShopRow1)
        T.ok(open(H)); T.eq(H.ns.ItemSheet.Current(), 2318); T.eq(H.ns.Hub.Current(), "where")
        H:click(H.env.FarolItemSheetBack); T.eq(H.ns.Hub.Current(), "shop")
        H:click(H.env.FarolShopRow1); H.ns.Hub.Select("where"); T.ok(not open(H) and H.env.FarolWhere.rows[1]:IsShown(), "sidebar button = the list")
        H.ns.ItemSheet.Open(2318); H.ns.Hub.Select("home"); H.ns.Hub.Select("where"); T.ok(not open(H))
        H.ns.ItemSheet.Open(2318); H.ns.Where.Open("", "Mira"); T.ok(not open(H), "a character's items = the list")
        H.ns.ItemSheet.Open(2318); H.env.FarolHub:Hide(); T.ok(not H.env.FarolWhere:IsShown()); H.ns.Hub.Open("where"); T.ok(not open(H))
    end },

    { "separate windows keep the list under the row", function(T, Mock)
        local H = setup(Mock, { hub = false }); T.eq(H.ns.ItemSheet.Open(2318), false)
        H:slash("onde"); T.ok(clickItem(H, 2318)); T.eq(sheet(H), nil)
        local heads = 0
        for _, row in ipairs(H.env.FarolWhere.rows) do if row:IsShown() and row.kind == "char" then heads = heads + 1 end end
        T.eq(heads, 2); T.eq(H.ns.Where.Refresh(), nil)
    end },

    { "odd ids, unknown items and broken modules never break the sheet; nothing is saved", function(T, Mock)
        local H = setup(Mock); H.ns.Hub.Open("where")
        for _, id in ipairs({ 0, -1, 1.5, 0 / 0, 1 / 0, "2318", {}, true }) do T.eq(H.ns.ItemSheet.Open(id), false) end
        T.eq(H.ns.ItemSheet.Open(nil), false)
        T.ok(H.ns.ItemSheet.Open(999999)); T.ok(open(H)); T.eq(H:text(sheet(H).strip.title), "Nenhum personagem tem este item")
        H.ns.Recipes.UsedIn = function() error("x") end; H.ns.Shop.List = function() error("x") end; H.ns.Keep.Entry = function() error("x") end
        H.ns.Farm.Statuses = function() error("x") end; H.ns.Recipes.Makers = function() return { {} } end
        T.ok(H.ns.ItemSheet.Open(2318)); T.ok(open(H)); T.has(text(H, "where"), "Mira=25")
        for _, c in ipairs(sheet(H).cards) do pcall(c:GetScript("OnEnter"), c) end
        for k in pairs(H.env.FarolDB) do T.hasnt(tostring(k):lower(), "itemsheet") end
    end },
}
