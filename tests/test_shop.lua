-- Lista de compras (3.62): junta numa lista só o que os planos de "Fabricar" (3.58) e as metas de farm pedem, somando o
-- mesmo material de todos os planos, com quanto você tem em todos os personagens (Onde está o item) e onde está. Vem com
-- o registro de receitas; nada novo é salvo; nada é comprado nem movido.
-- Shopping list (3.62): one list of what craft plans and farm goals still need, across all characters.

local NOW = os.time()
local DAY = 86400
local TONIC, OIL = 279980, 279981
local HERB, ROOT, FLASK = 2318, 2319, 2320
local R_TONIC, R_OIL = 1300001, 1300002

local function alchemy()
    return { prof = { 171, "Alquimia", 112, 150 }, recipes = {
        { R_TONIC, "Tônico revigorante", true, TONIC, { { HERB, 2 }, { ROOT, 1 }, { FLASK, 1 } } },
        { R_OIL, "Óleo da noite", true, OIL, { { HERB, 1 } } },
    } }
end
local function setup(Mock, opts, extra)
    local H = Mock.new(opts or { locale = "ptBR" })
    H.items[TONIC] = { "Tônico revigorante", 1, 5 }
    H.items[OIL] = { "Óleo da noite", 1, 5 }
    H.items[HERB] = { "Erva-sol", 1, 1 }
    H.items[ROOT] = { "Raiz-de-pedra", 1, 1 }
    H.items[FLASK] = { "Frasco de vidro", 1, 1 }
    local saved = { items = { fps = true }, hub = false, recipeLog = true }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:load()
    H.ns.Recipes.clock = function() return NOW end
    H.ns.Shop.clock = function() return NOW end
    H.env.FarolDB = saved
    H:event("ADDON_LOADED", "Farol")
    H:event("PLAYER_ENTERING_WORLD", true, false); H:update(3)
    return H
end
local function open(H)
    H.trade = alchemy()
    H:event("TRADE_SKILL_SHOW"); H:event("TRADE_SKILL_LIST_UPDATE"); H:update(1)
    H:event("TRADE_SKILL_CLOSE")
end
-- O atual: 6 ervas nas bolsas e 4 no banco, 1 raiz; Mira: 1 raiz no banco.
local function holdings(H)
    local me, realm = H.ns.CurrentCharacter()
    local wc = rawget(H.ns.GetDB(), "whereChars")
    wc[realm] = wc[realm] or {}
    wc[realm][me] = { t = NOW, kt = NOW, b = { [HERB] = 6, [ROOT] = 1 }, k = { [HERB] = 4 } }
    wc[realm]["Mira"] = { t = NOW - DAY, kt = NOW - DAY, b = {}, k = { [ROOT] = 1 } }
    local wn = rawget(H.ns.GetDB(), "whereNames")
    wn[HERB] = { n = "Erva-sol", t = NOW }; wn[ROOT] = { n = "Raiz-de-pedra", t = NOW }; wn[FLASK] = { n = "Frasco de vidro", t = NOW }
    wn[OIL] = { n = "Óleo da noite", t = NOW }
    H.ns.Where.Touch()
    return me, realm
end
-- Tônico ×5 (10 ervas, 5 raízes, 5 frascos) + Óleo ×4 (4 ervas).
local function plans(H)
    H.ns.Recipes.SetPlan(R_TONIC, 5); H.ns.Recipes.SetPlan(R_OIL, 4)
end
local function chat(H) return H.strip(table.concat(H.msgs, "\n")) end
local function byId(list, id) for _, e in ipairs(list.items) do if e.id == id then return e end end end

return {
    { "3.62 comes with the recipe log: off, the list is empty and the window and chat say how to turn it on", function(T, Mock)
        local H = setup(Mock, nil, { recipeLog = false })
        T.eq(#H.ns.Shop.List().items, 0)
        H.msgs = {}; H:slash("compras"); T.has(chat(H), "/farol receitas ligar")
        H.ns.Shop.Open()
        local w = H.env.FarolShop
        T.ok(w:IsShown()); T.ok(w.offText:IsShown()); T.has(H:text(w.offText), "registro de receitas")
        H:click(w.toggle)
        T.eq(H.ns.GetDB().recipeLog, true, "the button turns the recipe log on")
        T.ok(not w.offText:IsShown())
        T.eq(rawget(H.env.FarolDB, "shop"), nil, "nothing new is saved")
    end },

    { "3.62 the same material from every plan adds up; a farm goal counts once; what is missing comes first", function(T, Mock)
        local H = setup(Mock)
        open(H); holdings(H); plans(H)
        local list = H.ns.Shop.List()
        T.eq(list.plans, 2); T.eq(list.farms, 0); T.eq(#list.items, 3)
        local herb, root, flask = byId(list, HERB), byId(list, ROOT), byId(list, FLASK)
        T.eq(herb.need, 14, "10 for the tonics + 4 for the oils"); T.eq(herb.have, 10); T.eq(herb.lack, 4)
        T.eq(root.need, 5); T.eq(root.have, 2, "1 here + 1 with Mira"); T.eq(root.lack, 3)
        T.eq(flask.need, 5); T.eq(flask.have, 0); T.eq(flask.lack, 5)
        T.eq(list.items[1].id, FLASK); T.eq(list.items[2].id, HERB); T.eq(list.items[3].id, ROOT)
        T.eq(list.lack, 3)
        T.has(H.ns.Shop.Detail(herb), "tem 10 de 14")
        T.has(H.ns.Shop.Detail(root), "Mira 1 (banco)")
        T.has(H.ns.Shop.Detail(flask), "tem 0 de 5")
        -- meta de farm do mesmo material: vale a maior; meta de outro item entra na lista
        H.ns.Farm.Set(ROOT, "Raiz-de-pedra", 8); H.ns.Farm.Set(OIL, "Óleo da noite", 3)
        list = H.ns.Shop.List()
        root = byId(list, ROOT)
        T.eq(root.need, 8, "the farm goal is bigger than the plans: it wins"); T.eq(root.lack, 6); T.ok(root.farm)
        T.eq(list.farms, 2); T.eq(#list.items, 4)
        local oil = byId(list, OIL)
        T.eq(oil.need, 3); T.eq(oil.crafters[1], (H.ns.CurrentCharacter()), "who can make it")
        T.has(H.ns.Shop.Detail(oil), "sabe fazer")
        T.has(H.ns.Shop.Detail(root), "meta de farm")
        -- plano sem materiais anotados: contado à parte
        H.ns.Recipes.SetPlan(9999999, 2)
        list = H.ns.Shop.List()
        T.eq(list.unknown, 1)
    end },

    { "3.62 chat: /farol compras lists what is missing; 'metas' turns each missing item into a farm goal", function(T, Mock)
        local H = setup(Mock)
        open(H); holdings(H); plans(H)
        H.msgs = {}; H:slash("compras")
        local text = chat(H)
        T.has(text, "Lista de compras (3 itens, faltam 3):")
        T.has(text, "Frasco de vidro: falta 5 (tem 0 de 5) — ninguém tem ainda")
        T.has(text, "Erva-sol: falta 4 (tem 10 de 14)")
        T.has(text, "Raiz-de-pedra: falta 3 (tem 2 de 5)")
        H.msgs = {}; H:slash("compras metas")
        T.has(chat(H), "3 metas de farm criadas")
        local farm = H.env.FarolCharDB.farm
        T.eq(#farm, 3)
        local want = { [HERB] = 14, [ROOT] = 5, [FLASK] = 5 }
        for _, f in ipairs(farm) do T.eq(f.c, want[f.id], "target = what is needed") end
        -- metas já existem: a lista não soma de novo
        local list = H.ns.Shop.List()
        T.eq(byId(list, HERB).need, 14)
        H:slash("compras xyz"); T.has(H:lastMsg(), "uso: /farol compras")
        -- tudo completo
        local me, realm = H.ns.CurrentCharacter()
        local wc = rawget(H.ns.GetDB(), "whereChars")
        wc[realm][me].b = { [HERB] = 20, [ROOT] = 9, [FLASK] = 9 }
        H.ns.Where.Touch()
        H.msgs = {}; H:slash("compras metas"); T.has(chat(H), "nada a criar")
        H.msgs = {}; H:slash("compras"); T.has(chat(H), "Erva-sol: completo (tem 24 de 14)")
    end },

    { "3.62 window: one row per item, missing first; clicking opens Where is the item; the farm button", function(T, Mock)
        local H = setup(Mock)
        open(H); holdings(H); plans(H)
        H:slash("compras lista")
        H.ns.Shop.Open()
        local w = H.env.FarolShop
        T.ok(w:IsShown())
        local r1 = H.env.FarolShopRow1
        T.ok(r1:IsShown()); T.eq(H:text(r1.name), "Frasco de vidro"); T.eq(H.strip(H:text(r1.lack)), "falta 5")
        T.has(H:text(H.env.FarolShopRow3.info), "Mira 1 (banco)")
        T.ok(not H.env.FarolShopRow4:IsShown())
        H:click(H.env.FarolShopRow2)
        T.ok(H.env.FarolWhere:IsShown(), "clicking opens Where is the item")
        T.eq(H.env.FarolWhere.search:GetText(), "Erva-sol")
        H:click(w.farm)
        T.eq(#H.env.FarolCharDB.farm, 3)
        -- tooltip
        T.ok(pcall(H.env.FarolShopRow1:GetScript("OnEnter"), H.env.FarolShopRow1))
    end },

    { "3.62 kept between seconds: the list is counted again only when plans, goals, bags or mail change", function(T, Mock)
        local H = setup(Mock)
        open(H); holdings(H); plans(H)
        local Shop = H.ns.Shop
        local first = Shop.List()
        T.ok(Shop.List() == first, "same list while nothing changes")
        H.ns.Recipes.SetPlan(R_OIL, 6)
        local second = Shop.List()
        T.ok(second ~= first, "a plan changed"); T.eq(byId(second, HERB).need, 16)
        H.ns.Farm.Set(FLASK, "Frasco de vidro", 9)
        local third = Shop.List()
        T.ok(third ~= second, "a farm goal changed"); T.eq(byId(third, FLASK).need, 9)
        local me, realm = H.ns.CurrentCharacter()
        rawget(H.ns.GetDB(), "whereChars")[realm][me].b[FLASK] = 4
        H.ns.Where.Touch()
        local fourth = Shop.List()
        T.ok(fourth ~= third, "bags changed"); T.eq(byId(fourth, FLASK).have, 4)
        Shop.clock = function() return NOW + 61 end
        T.ok(Shop.List() ~= fourth, "and once a minute")
    end },

    { "3.62 hub: section next to Recipes, off with the recipe log, header state and a line on Home", function(T, Mock)
        local H = setup(Mock, nil, { hub = true, hubNew = true, startPending = false, recipeLog = false })
        local Hub = H.ns.Hub
        H:slash("central"); H:update(1)
        Hub.Select("profs"); H:update(1) -- 3.78: aba de Profissões
        local tab = H.env.FarolHubTab4
        T.eq(tab.key, "shop"); T.ok(tab.farolOff, "dimmed while the recipe log is off")
        H:click(tab); H:update(1)
        T.eq(H.env.FarolShop:GetParent(), H.env.FarolHubContent)
        T.eq(H:text(H.env.FarolHubHead.title), "Lista de compras")
        H:slash("receitas ligar"); open(H); holdings(H); plans(H)
        Hub.Refresh(); H:update(6)
        T.ok(not tab.farolOff)
        T.eq(H:text(H.env.FarolHubHead.state), "3 itens · faltam 3")
        Hub.Select("home"); H:update(1)
        local found
        for _, r in ipairs(H.env.FarolHub.pages.home.cards[1].rows) do
            if r.left:IsShown() and H:text(r.left) == "Lista de compras" then found = H.strip(H:text(r.right)) end
        end
        T.eq(found, "faltam 3", "Home > Goals has a line")
    end },

    { "3.62 English; bad saved plans and goals and failing reads never break the list", function(T, Mock)
        local H = setup(Mock, { locale = "enUS" })
        open(H); holdings(H); plans(H)
        H.msgs = {}; H:slash("shopping")
        local text = chat(H)
        T.has(text, "Shopping list (3 items, 3 missing):")
        T.has(text, "nobody has any yet")
        H:slash("shopping goals"); T.has(chat(H), "3 farm goals created")
        -- dados adulterados (passam pelo Sanitize ao carregar)
        local B = setup(Mock, nil, { craftPlans = { { r = 0 / 0, n = 3 }, { r = R_TONIC, n = 1 / 0 }, "x", { r = R_OIL, n = 2 } } })
        T.ok(pcall(B.ns.Shop.List)); T.ok(pcall(B.slash, B, "compras"))
        B.env.FarolCharDB.farm = { { id = "x", c = 3 }, { id = HERB, c = 0 / 0 }, 7 }
        B.ns.Shop.Touch(); T.ok(pcall(B.ns.Shop.List))
        -- leituras que falham
        B.ns.Where.Holdings = function() error("boom") end
        B.ns.Recipes.Crafters = function() error("boom") end
        B.ns.Shop.Touch()
        T.ok(pcall(B.ns.Shop.List)); T.ok(pcall(B.slash, B, "compras"))
        B.ns.Shop.Open(); T.ok(B.env.FarolShop:IsShown())
    end },
}
