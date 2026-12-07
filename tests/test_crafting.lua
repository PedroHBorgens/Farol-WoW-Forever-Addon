-- Do que preciso para fabricar (3.58): junto com as receitas o Farol anota os materiais comuns de cada uma; a janela
-- Receitas mostra, para a receita escolhida, quanto precisa e quanto você tem (bolsas, banco e correio de todos os
-- personagens, pelo "Onde está o item"); "Quero fazer N" aparece no Início e "Virar metas de farm" cria metas para o
-- que falta. Vem com o registro de receitas (desligado); nada é fabricado nem comprado; tudo é validado ao carregar.
-- What do I need to craft (3.58): materials of each recipe, what you have on all characters, plans on Home and farm
-- goals for what is missing. Comes with the recipe log (off); never crafts nor buys; validated on load.

local NOW = os.time()
local DAY = 86400
local TONIC, OIL = 279980, 279981
local HERB, ROOT, FLASK, GEM = 2318, 2319, 2320, 2321

local function R(H) return H.ns.Recipes end
local function alchemy()
    return { prof = { 171, "Alquimia", 112, 150 }, recipes = {
        { 1300001, "Tônico revigorante", true, TONIC, { { HERB, 2 }, { ROOT, 1 }, { FLASK, 1 }, { GEM, 1, 2 } } },
        { 1300002, "Óleo da noite", true, OIL, { { HERB, 1 } } },
        { 1300003, "Elixir não aprendido", false, 279982, { { HERB, 9 } } },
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
    R(H).clock = function() return NOW end
    H.env.FarolDB = saved
    H:event("ADDON_LOADED", "Farol")
    H:event("PLAYER_ENTERING_WORLD", true, false); H:update(3)
    return H
end
local function open(H, trade)
    H.trade = trade or alchemy()
    H:event("TRADE_SKILL_SHOW"); H:event("TRADE_SKILL_LIST_UPDATE"); H:update(1)
    H:event("TRADE_SKILL_CLOSE")
end
-- O que os personagens têm (como o "Onde está o item" anota): o atual com 6 ervas nas bolsas e 4 no banco; Mira com
-- 1 raiz no correio... aqui no banco (o correio vem do Mail.lua).
local function holdings(H)
    local me, realm = H.ns.CurrentCharacter()
    local wc = rawget(H.ns.GetDB(), "whereChars")
    wc[realm] = wc[realm] or {}
    wc[realm][me] = { t = NOW, kt = NOW, b = { [HERB] = 6, [ROOT] = 1 }, k = { [HERB] = 4 } }
    wc[realm]["Mira"] = { t = NOW - DAY, kt = NOW - DAY, b = {}, k = { [ROOT] = 1 } }
    return me, realm
end
local function txt(H, k) local p = H.env.FarolRecipes.farolPanels["text:" .. k]; return p and p.fs:IsShown() and H:text(p.fs) or nil end

return {
    { "3.58 reading notes the common materials of learned recipes (optional ones left out); nothing with the log off", function(T, Mock)
        local H = setup(Mock, nil, { recipeLog = false })
        open(H)
        T.eq(next(rawget(H.ns.GetDB(), "recipeMats") or {}), nil, "nothing noted with the log off")
        H:slash("receitas ligar"); open(H)
        local mats = rawget(H.ns.GetDB(), "recipeMats")
        local tonic = mats[1300001]
        T.ok(tonic, "materials noted with the recipe")
        T.eq(#tonic.m, 3, "the optional material (type 2) stays out")
        T.eq(tonic.m[1].i, HERB); T.eq(tonic.m[1].q, 2); T.eq(tonic.m[3].i, FLASK)
        T.eq(mats[1300003], nil, "a recipe not learned is not noted")
        -- a game reply with bad values never breaks and never stores them
        H.trade.recipes[2][5] = { { 0 / 0, 2 }, { HERB, 1 / 0 }, { HERB, -3 }, { "x", 1 }, { ROOT, 2.5 } }
        T.ok(pcall(open, H, H.trade))
        T.eq(rawget(H.ns.GetDB(), "recipeMats")[1300002].m[1].i, HERB, "bad reply keeps what was noted")
    end },

    { "3.58 what you have: bags, bank and the other characters add up; how many you can make; what is missing", function(T, Mock)
        local H = setup(Mock)
        open(H); holdings(H)
        local need, can, missing = R(H).Need(1300001, 1)
        T.eq(need[1].have, 10, "herb: 6 in bags + 4 in the bank"); T.eq(need[1].need, 2)
        T.eq(need[2].have, 2, "root: 1 here + 1 with Mira"); T.eq(need[3].have, 0, "nobody has a flask")
        T.eq(can, 0); T.eq(missing, 1)
        need, can, missing = R(H).Need(1300001, 5)
        T.eq(need[1].need, 10); T.eq(missing, 2, "for 5: roots and flasks missing")
        T.eq(R(H).Need(1300002, 1)[1].have, 10); T.eq(select(2, R(H).Need(1300002, 1)), 10, "oil: 10 times")
        T.eq(R(H).Need(424242, 1), nil, "materials not noted")
        T.eq(R(H).CanMake(OIL), 10); T.eq(R(H).CanMake(TONIC), 0); T.eq(R(H).CanMake(999), nil)
        H:slash("receitas desligar"); T.eq(R(H).CanMake(OIL), nil, "log off: nothing")
    end },

    { "3.58 the window: click a recipe for its materials, want N goes to Home, farm goals for what is missing, back", function(T, Mock)
        local H = setup(Mock)
        open(H); holdings(H)
        H:slash("receitas")
        local row
        for i = 1, 16 do
            local r = H.env["FarolRecipesRow" .. i]
            if r:IsShown() and H:text(r.name):find("Tônico", 1, true) then row = r end
        end
        T.ok(row, "the recipe is listed")
        H:click(row)
        local mats = H.env.FarolRecipes.farolPanels.mats
        T.has(H:text(mats.title), "Tônico revigorante"); T.has(H:text(mats.sub), "dá para fazer 0")
        T.eq(H.strip(H:text(H.env.FarolRecipesMat1.name)), "Erva-sol"); T.eq(H.strip(H:text(H.env.FarolRecipesMat1.count)), "10 / 2")
        T.eq(H.strip(H:text(H.env.FarolRecipesMat3.count)), "0 / 1"); T.ok(not H.env.FarolRecipesMat4:IsShown())
        T.eq(txt(H, "matN"), "1"); T.has(txt(H, "matPlan"), "mude o número")
        T.ok(not txt(H, "char1"), "characters panel hidden while a recipe is chosen")
        -- want 5: tracked
        for _ = 1, 4 do H:click(H.env.FarolRecipesMore) end
        T.eq(txt(H, "matN"), "5"); T.eq(R(H).Plan(1300001), 5); T.has(txt(H, "matPlan"), "no Início")
        T.eq(H.strip(H:text(H.env.FarolRecipesMat1.count)), "10 / 10")
        T.has(txt(H, "matSum"), "Faltam 2 materiais para 5")
        T.eq(rawget(H.ns.GetDB(), "craftPlans")[1].n, 5)
        -- farm goals: one for each material missing (target = what you need)
        H:click(H.env.FarolRecipesFarm)
        local farm = H.env.FarolCharDB.farm
        T.eq(#farm, 2); T.eq(farm[1].id, ROOT); T.eq(farm[1].c, 5); T.eq(farm[2].id, FLASK); T.eq(farm[2].c, 5)
        T.has(H:lastMsg(), "metas de farm para o que falta de Tônico revigorante")
        -- tooltip of a material shows where it is
        local tip = H.env.GameTooltip; tip.lines = {}
        H.env.FarolRecipesMat2._scripts.OnEnter(H.env.FarolRecipesMat2)
        T.has(H.strip(table.concat(tip.lines, " / ")), "Mira 1")
        -- less down to 0 stops tracking
        for _ = 1, 5 do H:click(H.env.FarolRecipesLess) end
        T.eq(R(H).Plan(1300001), nil); T.eq(txt(H, "matN"), "1")
        -- back to the characters (and clicking the row again does the same)
        H:click(H.env.FarolRecipesBack); T.ok(txt(H, "char1"), "characters again"); T.ok(not H.env.FarolRecipesMat1:IsShown())
        H:click(row); H:click(row); T.ok(not H.env.FarolRecipesMat1:IsShown())
        -- Where: "Sabe fazer: ... · materiais para N" under the item
        rawget(H.ns.GetDB(), "whereNames")[OIL] = { n = "Óleo da noite", t = NOW }
        local _, realm = H.ns.CurrentCharacter()
        rawget(H.ns.GetDB(), "whereChars")[realm]["Mira"].b[OIL] = 1
        H:slash("onde"); local box = H.env.FarolWhereSearch
        box:SetText("noite"); box._scripts.OnTextChanged(box, true); H:update(1)
        H:click(H.env.FarolWhereRow1)
        local found
        for i = 1, 16 do
            local row = H.env["FarolWhereRow" .. i]
            if row and row:IsShown() and row.kind == "craft" then found = H:text(row.name) end
        end
        T.has(found or "", "Sabe fazer: "); T.has(found or "", " · materiais para " .. R(H).CanMake(OIL))
        -- materials not noted yet
        rawset(H.ns.GetDB(), "recipeMats", {}); H:click(row)
        T.has(txt(H, "matSum"), "Materiais ainda não anotados"); T.ok(not H.env.FarolRecipesMore:IsShown())
    end },

    { "3.58 Home shows the recipes you want to make; Where and the item tooltip show materials", function(T, Mock)
        local H = setup(Mock, nil, { hub = true, startPending = false, hubNew = false, recipeTip = true })
        open(H); holdings(H)
        R(H).SetPlan(1300001, 5); R(H).SetPlan(1300002, 2)
        H:slash("central"); H.ns.Hub.Select("home")
        local card = H.env.FarolHub.pages.home.cards[1]
        local lines = {}
        for _, r in ipairs(card.rows) do if r.left:IsShown() then lines[#lines + 1] = H:text(r.left) .. "=" .. H.strip(H:text(r.right)) end end
        local all = table.concat(lines, " / ")
        T.has(all, "Fabricar: Tônico revigorante ×5=faltam 2"); T.has(all, "Fabricar: Óleo da noite ×2=tem tudo")
        local st = R(H).PlanStatuses()
        T.eq(st[2].done, true); T.eq(st[2].pct, 100); T.ok(st[1].pct > 0 and st[1].pct < 100)
        -- tooltip of a material: used in
        local calls = {}
        H.env.TooltipDataProcessor = { AddTooltipPostCall = function(kind, fn) calls[#calls + 1] = { kind, fn } end }
        H.env.Enum = { TooltipDataType = { Item = 0 } }
        H.ns.Keep.HookTooltip()
        local tip = H.env.GameTooltip; tip.lines = {}
        for _, c in ipairs(calls) do c[2](tip, { id = HERB }) end
        T.has(H.strip(table.concat(tip.lines, " / ")), "Usado em: Tônico revigorante (2), Óleo da noite (1)")
        -- Where: who can make it + materials for N
        local Wh = H.ns.Where
        T.eq(Wh.Holdings(HERB), 10)
        T.eq(Wh.Holdings(0 / 0), 0); T.eq(Wh.Holdings(424242), 0)
        H:slash("receitas desligar"); T.eq(#R(H).PlanStatuses(), 0, "log off: Home shows nothing")
    end },

    { "3.58 saved materials and plans are validated on load (bad values, duplicates, huge lists)", function(T, Mock)
        local mats = {
            [1300001] = { t = NOW, m = { { i = HERB, q = 2 }, { i = 0 / 0, q = 1 }, { i = ROOT, q = 1e9 }, { i = FLASK, q = 1.5 }, "x" } },
            [1300002] = { t = 0 / 0, m = { { i = HERB, q = 1 } } },
            [-5] = { t = NOW, m = { { i = HERB, q = 1 } } },
            [1300004] = { t = NOW, m = {} },
            [1300005] = "nope",
        }
        local big = {}
        for k = 1, 30 do big[k] = { i = 1000 + k, q = 1 } end
        mats[1300006] = { t = NOW, m = big }
        local plans = { { r = 1300001, n = 5 }, { r = 1300001, n = 9 }, { r = 1300002, n = 0 }, { r = 1300003, n = 1000 },
            { r = 0 / 0, n = 1 }, "x" }
        for k = 1, 30 do plans[#plans + 1] = { r = 2000000 + k, n = 1 } end
        local H = setup(Mock, nil, { recipeMats = mats, craftPlans = plans })
        local db = H.ns.GetDB()
        local m = rawget(db, "recipeMats")
        T.eq(#m[1300001].m, 1, "only the valid material stays"); T.eq(m[1300001].m[1].i, HERB)
        T.eq(m[1300002], nil, "bad time"); T.eq(m[-5], nil); T.eq(m[1300004], nil, "empty list"); T.eq(m[1300005], nil)
        T.eq(#m[1300006].m, 8, "at most 8 materials")
        local p = rawget(db, "craftPlans")
        T.eq(p[1].r, 1300001); T.eq(p[1].n, 5); T.eq(#p, 10, "at most 10 plans")
        for _, e in ipairs(p) do T.ok(e.r ~= 1300002 and e.r ~= 1300003, "out-of-range counts dropped") end
        local seen = {}
        for _, e in ipairs(p) do T.ok(not seen[e.r], "no repeated recipe"); seen[e.r] = true end
        -- wrong types
        local E = setup(Mock, nil, { recipeMats = "x", craftPlans = 7 })
        T.eq(next(rawget(E.ns.GetDB(), "recipeMats")), nil); T.eq(#rawget(E.ns.GetDB(), "craftPlans"), 0)
        T.eq(R(E).SetPlan(0 / 0, 1), false); T.eq(R(E).SetPlan(1300001, 1e9), false)
        T.eq(R(E).Plan(1300001), nil, "a huge count does not track")
        -- clearing the notes also clears materials and plans
        R(H).Clear()
        T.eq(next(rawget(db, "recipeMats")), nil); T.eq(#rawget(db, "craftPlans"), 0)
    end },

    { "3.58 English texts and the separate windows", function(T, Mock)
        local H = setup(Mock, { locale = "enUS" })
        open(H); holdings(H)
        H:slash("recipes")
        for i = 1, 16 do
            local r = H.env["FarolRecipesRow" .. i]
            if r:IsShown() and H:text(r.name):find("Tônico", 1, true) then H:click(r) end
        end
        T.has(H:text(H.env.FarolRecipes.farolPanels.mats.sub), "can make 0")
        T.eq(txt(H, "matWant"), "I want to make"); T.has(txt(H, "matSum"), "1 material missing for 1")
        T.eq(H:text(H.env.FarolRecipesFarm), "Make farm goals"); T.eq(H:text(H.env.FarolRecipesBack), "Back")
        T.ok(H.env.FarolRecipes.title:IsShown(), "separate window keeps its title")
    end },
}
