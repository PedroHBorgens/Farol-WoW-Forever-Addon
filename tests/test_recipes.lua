-- Receitas dos personagens (3.43): o Farol anota, quando o jogador abre a janela de uma profissão, as receitas que
-- ele já aprendeu (número da receita e item que faz) e a perícia. Desligado até o jogador ligar; nunca fabrica nem
-- mexe na janela; profissão de outro jogador (link) não é anotada; validado ao carregar.
-- Recipes: notes the learned recipes of each character while the player has a profession window open. Off until
-- turned on; never crafts nor touches the window; another player's linked profession is not noted.

local DAY = 86400
local NOW = os.time()
local BANDAGE, HEAVY, POTION = 279968, 279969, 279970

local function R(H) return H.ns.Recipes end
-- Primeiros Socorros como no WoW Forever: a lista traz também as não aprendidas.
local function firstAid()
    return { prof = { 129, "Primeiros Socorros", 150, 150 }, recipes = {
        { 1263001, "Laboratório de Médico da Peste", false, 279900 },
        { 1230117, "Bandagem de Linho", true, BANDAGE },
        { 1230118, "Bandagem de Linho Grossa", true, HEAVY },
        { 1230119, "Kit de Primeiros Socorros", true, 0 },
        { 1230120, "Bandagem de Seda", false, 279971 },
    } }
end
local function cooking()
    return { prof = { 185, "Culinária", 75, 150 }, recipes = {
        { 2230001, "Carne Temperada", true, 280001 },
        { 2230002, "Sopa Grossa", false, 280002 },
    } }
end
local function setup(Mock, opts, extra)
    local H = Mock.new(opts or { locale = "ptBR" })
    H.items[BANDAGE] = { "Bandagem de Linho", 1, 5 }
    H.items[HEAVY] = { "Bandagem de Linho Grossa", 1, 8 }
    H.items[POTION] = { "Poção de Cura", 1, 20 }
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
    H.trade = trade or firstAid()
    H:event("TRADE_SKILL_SHOW"); H:event("TRADE_SKILL_LIST_UPDATE"); H:update(1)
end
local function close(H) H:event("TRADE_SKILL_CLOSE") end
local function data(H) return rawget(H.ns.GetDB(), "recipeChars") end
local function mine(H)
    local name, realm = H.ns.CurrentCharacter()
    return data(H)[realm] and data(H)[realm][name], name, realm
end
local function rows(H)
    local out = {}
    for i = 1, 16 do
        local row = H.env["FarolRecipesRow" .. i]
        if row:IsShown() then out[#out + 1] = H:text(row.name) .. "|" .. H:text(row.who) end
    end
    return out
end
local function txt(H, k) local p = H.env.FarolRecipes.farolPanels["text:" .. k]; return p and H:text(p.fs) or nil end
local function chat(H) return H.strip(table.concat(H.msgs, "\n")) end
local function mira(H, t)
    local _, _, realm = mine(H)
    data(H)[realm] = data(H)[realm] or {}
    data(H)[realm]["Mira"] = { t = t or NOW - DAY, p = {
        [171] = { n = "Alquimia", s = 215, m = 225, t = NOW - DAY, r = { [3000001] = POTION, [1230117] = BANDAGE } } } }
    rawget(H.ns.GetDB(), "recipeNames")[3000001] = { n = "Poção de Cura", t = NOW - DAY }
end

return {
    { "off by default: nothing is read or saved, the window explains it and the command says how to turn it on", function(T, Mock)
        local H = setup(Mock, { locale = "ptBR" }, { recipeLog = false })
        local db = H.ns.GetDB()
        T.eq(db.recipeLog, false); T.eq(db.recipeTip, false)
        open(H)
        T.eq(next(data(H)), nil, "nothing noted while off")
        H:slash("receitas lista"); T.has(H:lastMsg(), "receitas está desligado: /farol receitas ligar")
        H:slash("receitas bandagem"); T.has(H:lastMsg(), "receitas está desligado")
        H:slash("receitas")
        T.ok(H.env.FarolRecipes:IsShown())
        T.has(H:text(H.env.FarolRecipes.offText), "Nada é anotado até você ligar")
        T.eq(H:text(H.env.FarolRecipes.toggle), "Ligar registro")
        H:click(H.env.FarolRecipes.toggle)
        T.eq(db.recipeLog, true); T.has(chat(H), "receitas: ligado.")
        T.ok(mine(H), "turning it on with the profession window open reads it right away")
        close(H)
    end },

    { "reading: only learned recipes, the item each one makes, skill and names; the list, filter, search and characters", function(T, Mock)
        local H = setup(Mock)
        open(H); close(H)
        local entry = mine(H)
        T.ok(entry); T.eq(entry.t, NOW)
        local prof = entry.p[129]
        T.eq(prof.n, "Primeiros Socorros"); T.eq(prof.s, 150); T.eq(prof.m, 150)
        local n = 0
        for _ in pairs(prof.r) do n = n + 1 end
        T.eq(n, 3, "only the 3 learned recipes")
        T.eq(prof.r[1230117], BANDAGE); T.eq(prof.r[1230119], 0, "no item reported: 0")
        T.eq(prof.r[1263001], nil, "not learned: not saved")
        T.eq(rawget(H.ns.GetDB(), "recipeNames")[1230118].n, "Bandagem de Linho Grossa")
        -- outra profissão soma
        open(H, cooking()); close(H)
        T.ok(mine(H).p[185]); T.ok(mine(H).p[129], "the first one stays")
        mira(H)
        H:slash("receitas")
        local me = H.ns.CurrentCharacter()
        local list = rows(H)
        T.eq(#list, 5)
        T.eq(list[1], "Bandagem de Linho|" .. me .. ", Mira", "your character first, then the others")
        T.ok(table.concat(list, "/"):find("Poção de Cura|Mira", 1, true))
        T.eq(txt(H, "foot"), "clique numa receita para ver os materiais")
        T.has(H.env.FarolRecipes.farolPanels.list.sub and H:text(H.env.FarolRecipes.farolPanels.list.sub) or "", "5 receitas")
        -- filtro e busca
        H:click(H.env.FarolRecipesFilter2)
        T.eq(#rows(H), 4, "this character only")
        H:click(H.env.FarolRecipesFilter1)
        local box = H.env.FarolRecipesSearch
        box:SetText("culinária"); box._scripts.OnTextChanged(box, true)
        T.eq(rows(H)[1], "Carne Temperada|" .. me, "the profession name is searched too")
        box:SetText("poção"); box._scripts.OnTextChanged(box, true)
        T.eq(#rows(H), 1); T.eq(txt(H, "foot"), "1 receita com \"poção\"")
        box:SetText("zzz"); box._scripts.OnTextChanged(box, true)
        T.eq(#rows(H), 0); T.eq(txt(H, "foot"), "Nenhuma receita com \"zzz\".")
        -- personagens: profissões e perícia
        T.eq(txt(H, "char1"), me .. " (você)")
        T.eq(txt(H, "char1p"), "Culinária 75 · Primeiros Socorros 150")
        T.eq(txt(H, "char2"), "Mira"); T.eq(txt(H, "char2p"), "Alquimia 215")
        -- tooltip da linha: o item e quem sabe fazer
        box:SetText(""); box._scripts.OnTextChanged(box, true)
        local tip = H.env.GameTooltip; tip.lines = {}
        H.env.FarolRecipesRow1._scripts.OnEnter(H.env.FarolRecipesRow1)
        T.has(H.strip(table.concat(tip.lines, " / ")), "Sabe fazer: " .. me .. ", Mira")
    end },

    { "only while the window is open, ready and the player's own; empty or failed reads never wipe anything", function(T, Mock)
        local H = setup(Mock)
        -- o jogo responde com a janela fechada (a última profissão): não lê
        H.trade = firstAid(); H:event("TRADE_SKILL_LIST_UPDATE"); H:update(2)
        T.eq(next(data(H)), nil, "closed window: nothing read")
        -- ainda carregando
        local loading = firstAid(); loading.ready = false
        open(H, loading); T.eq(next(data(H)), nil, "not ready: nothing read")
        close(H)
        -- profissão de outro jogador (link)
        local linked = firstAid(); linked.linked = true
        open(H, linked); close(H)
        T.eq(next(data(H)), nil, "another player's profession is not noted")
        open(H); close(H)
        T.ok(mine(H).p[129])
        -- leitura vazia (nada aprendido / lista vazia): mantém
        open(H, { prof = { 129, "Primeiros Socorros", 150, 150 }, recipes = {} }); close(H)
        T.ok(mine(H).p[129].r[1230117], "an empty read keeps what was noted")
        -- aprendeu uma receita com a janela aberta: lê de novo
        local more = firstAid(); more.recipes[5][3] = true
        open(H, more)
        H:event("NEW_RECIPE_LEARNED", 1230120); H:update(1)
        T.eq(mine(H).p[129].r[1230120], 279971)
        close(H)
        -- sem C_TradeSkillUI (cliente antigo): nada, sem erro
        local W = setup(Mock, { locale = "ptBR", mode = "wotlk" })
        T.ok(pcall(open, W)); T.eq(next(data(W)), nil)
    end },

    { "who can make it: where is the item, the item tooltip (its own option), the hub search and the chat", function(T, Mock)
        local H = setup(Mock)
        open(H); close(H); mira(H)
        local me = H.ns.CurrentCharacter()
        local who = R(H).Crafters(BANDAGE); T.eq(#who, 2); T.eq(who[1], me); T.eq(who[2], "Mira")
        T.eq(#R(H).Crafters(POTION), 1); T.eq(#R(H).Crafters(424242), 0)
        -- onde está o item: a linha "Sabe fazer" embaixo do item escolhido
        H.bags = H.bags or {}
        local Wh = H.ns.Where
        local realmList = rawget(H.ns.GetDB(), "whereChars")
        local _, _, realm = mine(H)
        realmList[realm] = realmList[realm] or {}
        realmList[realm]["Mira"] = { t = NOW, b = { [BANDAGE] = 4 }, k = {}, e = {} }
        rawget(H.ns.GetDB(), "whereNames")[BANDAGE] = { n = "Bandagem de Linho", t = NOW }
        H:slash("onde"); local box = H.env.FarolWhereSearch
        box:SetText("bandagem"); box._scripts.OnTextChanged(box, true)
        H:click(H.env.FarolWhereRow1)
        local found
        for i = 1, 16 do
            local row = H.env["FarolWhereRow" .. i]
            if row:IsShown() and row.kind == "craft" then found = H:text(row.name) end
        end
        T.eq(found, "Sabe fazer: " .. me .. ", Mira")
        T.ok(Wh)
        -- tooltip do item: só com a opção
        local calls = {}
        H.env.TooltipDataProcessor = { AddTooltipPostCall = function(kind, fn) calls[#calls + 1] = { kind, fn } end }
        H.env.Enum = { TooltipDataType = { Item = 0 } }
        T.eq(#calls, 0, "nothing hooked while the option is off")
        H:slash("receitas tooltip"); T.eq(H.env.FarolDB.recipeTip, true); T.eq(#calls, 1)
        local tip = H.env.GameTooltip; tip.lines = {}
        calls[1][2](tip, { id = POTION })
        T.has(H.strip(table.concat(tip.lines, " / ")), "Sabe fazer: Mira")
        tip.lines = {}; calls[1][2](tip, { id = 424242 }); T.eq(#tip.lines, 0)
        H:slash("receitas tooltip off"); tip.lines = {}; calls[1][2](tip, { id = POTION }); T.eq(#tip.lines, 0)
        -- chat: quem sabe fazer
        H:slash("receitas bandagem")
        T.has(chat(H), "Bandagem de Linho — " .. me .. ", Mira")
        H:slash("receitas banana"); T.has(H:lastMsg(), "ninguém anotado sabe fazer \"banana\"")
        H:slash("receitas lista")
        T.has(chat(H), me .. ": Primeiros Socorros 150"); T.has(chat(H), "Mira: Alquimia 215")
        -- registro desligado: ninguém aparece
        H:slash("receitas desligar"); T.eq(#R(H).Crafters(BANDAGE), 0)
    end },

    { "forgetting a character removes its recipes (listed in the confirmation); Undo and forget all", function(T, Mock)
        local H = setup(Mock)
        local _, _, realm = mine(H)
        H.env.FarolDB.chars[realm] = H.env.FarolDB.chars[realm] or {}
        H.env.FarolDB.chars[realm]["Mira"] = { gold = 500, level = 20, t = NOW - DAY }
        mira(H)
        local info = H.ns.CharForget.Info("Mira"); T.eq(info.recipes, 2)
        T.has(H.ns.Hub.ForgetParts(info), "2 receitas")
        H.ns.CharForget.Forget("Mira"); T.eq(data(H)[realm], nil)
        H.ns.CharForget.Undo(); T.ok(data(H)[realm]["Mira"].p[171])
        open(H); close(H)
        H:slash("menu"); local forget = H.env.FarolOptions.controls.forget
        H:click(forget); H:click(forget)
        T.eq(data(H)[realm]["Mira"], nil, "forget all clears the others"); T.ok(mine(H), "your own stays")
        local E = setup(Mock, { locale = "enUS" })
        T.has(E.ns.Hub.ForgetParts({ gold = 0, recipes = 1 }), " · 1 recipe")
    end },

    { "tampered saved data: validated on load, huge tables load fast", function(T, Mock)
        local big = {}
        for id = 1, 20000 do big[id] = id end
        local profs = {}
        for id = 1, 200 do profs[id] = { n = "P" .. id, s = 1, m = 1, t = NOW, r = { [1] = 1 } } end
        local saved = { ["Reino"] = {
            ["Ana"] = { t = NOW, p = {
                [129] = { n = "Primeiros Socorros", s = 0 / 0, m = -5, t = NOW,
                          r = { [1230117] = BANDAGE, [0] = 1, [1.5] = 1, [5] = math.huge, [6] = -1, [7] = 0 } },
                [130] = { n = "", t = NOW, r = { [1] = 1 } }, [131] = { n = "X", t = NOW, r = {} },
                [1.5] = { n = "Y", t = NOW, r = { [1] = 1 } }, [132] = "lixo",
                [133] = { n = "Grande", s = 2000, t = NOW, r = big },
            } },
            ["Bia"] = { t = 0 / 0, p = {} }, ["Caio|cff"] = { t = NOW, p = { [1] = { n = "Z", t = NOW, r = { [1] = 1 } } } },
            ["Davi"] = "x", ["Eva"] = { t = NOW, p = profs },
        }, [42] = {}, ["Outro"] = "x" }
        local names = {}
        for id = 1, 20000 do names[id] = { n = string.rep(" ", 100) .. "Nome", t = id } end
        names[0] = { n = "x", t = 1 }; names[30000] = { n = 5, t = 1 }; names[30001] = "x"
        local t0 = os.clock()
        local H = setup(Mock, { locale = "ptBR" }, { recipeChars = saved, recipeNames = names })
        T.ok(os.clock() - t0 < 10, "loads fast")
        local realm = data(H)["Reino"]
        T.ok(realm); T.eq(realm["Bia"], nil); T.eq(realm["Caio|cff"], nil); T.eq(realm["Davi"], nil)
        local ana = realm["Ana"]
        local fa = ana.p[129]
        T.eq(fa.s, 0); T.eq(fa.m, 0); T.eq(fa.r[1230117], BANDAGE); T.eq(fa.r[7], 0)
        local n = 0
        for _ in pairs(fa.r) do n = n + 1 end
        T.eq(n, 2, "bad recipes dropped")
        T.eq(ana.p[130], nil); T.eq(ana.p[131], nil); T.eq(ana.p[132], nil)
        n = 0
        for _ in pairs(ana.p[133].r) do n = n + 1 end
        T.ok(n <= 1000, "at most 1000 recipes a profession"); T.eq(ana.p[133].s, 0, "skill out of range")
        n = 0
        for _ in pairs(realm["Eva"].p) do n = n + 1 end
        T.ok(n <= 12, "at most 12 professions")
        local dict = rawget(H.ns.GetDB(), "recipeNames")
        n = 0
        for id, e in pairs(dict) do n = n + 1; T.eq(e.n, "Nome"); T.ok(id >= 1) end
        T.ok(n <= 4000 and n > 0, "at most 4000 names, the most recent of those read")
        local E = setup(Mock, { locale = "ptBR" }, { recipeChars = "x", recipeNames = 5 })
        T.eq(type(data(E)), "table")
    end },

    { "adversarial: failing game reads, odd values and clicks out of order never break or wipe anything", function(T, Mock)
        local H = setup(Mock)
        open(H); close(H)
        local before = mine(H).p[129].r[1230117]
        -- valores ruins: só a receita ruim some
        local bad = firstAid()
        bad.recipes[2][4] = 0 / 0; bad.recipes[3][1] = 1.5; bad.prof[3] = math.huge
        open(H, bad); close(H)
        T.eq(mine(H).p[129].r[1230117], 0, "bad item id: 0"); T.eq(mine(H).p[129].s, 0)
        -- a API dá erro: nada é apagado
        open(H); close(H)
        local api = H.env.C_TradeSkillUI
        for _, name in ipairs({ "GetAllRecipeIDs", "GetBaseProfessionInfo", "GetRecipeInfo" }) do
            local keep = api[name]
            api[name] = function() error("bloqueado") end
            open(H); close(H)
            T.eq(mine(H).p[129].r[1230117], before, name .. " failing keeps what was noted")
            api[name] = keep
        end
        api.GetRecipeSchematic = function() error("x") end
        open(H); close(H); T.eq(mine(H).p[129].r[1230117], 0, "no schematic: recipe kept with item 0")
        api.GetBaseProfessionInfo = function() return { professionID = 0 / 0, professionName = "X" } end
        T.ok(pcall(R(H).Scan))
        api.GetAllRecipeIDs = function() return "x" end
        T.ok(pcall(R(H).Scan))
        api.IsTradeSkillLinked = function() error("x") end
        T.ok(pcall(R(H).Scan))
        H.env.C_TradeSkillUI = nil
        T.ok(pcall(open, H))
        -- relógio estranho
        R(H).clock = function() return 0 / 0 end; T.ok(pcall(R(H).List, "all", ""))
        R(H).clock = function() error("x") end; T.ok(pcall(R(H).Scan))
        R(H).clock = function() return NOW end
        -- janela e comandos fora de ordem
        H:slash("receitas"); T.ok(H.env.FarolRecipes:IsShown())
        T.ok(pcall(R(H).Scroll, 1e9)); T.ok(pcall(R(H).Scroll, -1e9))
        T.ok(pcall(R(H).HandleCommand, string.rep("a", 1000)))
        T.ok(pcall(R(H).HandleCommand, "%%%[(.-"))
        local box = H.env.FarolRecipesSearch
        box:SetText("[(%"); box._scripts.OnTextChanged(box, true)
        H:click(H.env.FarolRecipesFilter2); H.env.FarolRecipesRow1._scripts.OnEnter(H.env.FarolRecipesRow1)
        close(H); close(H); H:event("TRADE_SKILL_LIST_UPDATE"); H:update(2)
        T.ok(pcall(R(H).AddTooltipLine, nil)); T.ok(pcall(R(H).AddTooltipLine, H.env.GameTooltip, { id = 0 / 0 }))
        T.ok(pcall(R(H).Crafters, 0 / 0)); T.ok(pcall(R(H).Crafters, "x"))
        -- bloqueado (secret)
        local S = setup(Mock, { locale = "ptBR", mode = "secret" })
        T.ok(pcall(open, S))
    end },

    { "the hub section, the search, Getting started, the Tools tab, clearing and English", function(T, Mock)
        local H = setup(Mock)
        open(H); close(H); mira(H)
        H:slash("receitas banana banana"); T.has(H:lastMsg(), "ninguém anotado")
        H:slash("receitas tooltip talvez"); T.has(H:lastMsg(), "uso: /farol receitas")
        -- limpar pergunta antes
        H:slash("receitas")
        H:click(H.env.FarolRecipesClear); T.has(H:text(H.env.FarolRecipesClear), "Apagar 2 personagens?")
        H:click(H.env.FarolRecipesClear); T.has(chat(H), "receitas: anotações apagadas.")
        T.eq(next(data(H)), nil)
        T.eq(txt(H, "foot"), "Nenhuma receita anotada: abra a janela de uma profissão.")
        -- Central: seção, Busca e Primeiros passos
        local U = Mock.new({ locale = "ptBR" })
        U:login({ items = { fps = true }, hub = true, startPending = false, recipeLog = true })
        U.trade = firstAid(); U:event("TRADE_SKILL_SHOW"); U:update(1); U:event("TRADE_SKILL_CLOSE")
        U:slash("central")
        U:click(U.env.FarolHubNavprofs); T.eq(U:text(U.env.FarolHubTab3), "Receitas")
        U:click(U.env.FarolHubTab3); T.ok(U.env.FarolRecipes:IsShown()); T.ok(U.env.FarolRecipes.farolInHub)
        U.ns.Search.Open("bandagem de linho grossa")
        local hit
        for _, card in ipairs(U.env.FarolHub.pages.search.result.cards) do
            if card.key == "items" then for _, e in ipairs(card.list) do if e.text == "Bandagem de Linho Grossa" then hit = e end end end
        end
        T.ok(hit, "the search finds the recipe"); T.has(hit.sub, "receita · ")
        hit.go(); T.ok(U.env.FarolRecipes:IsShown()); T.eq(U.env.FarolRecipesSearch:GetText(), "Bandagem de Linho Grossa")
        U:slash("central passos")
        local found
        for _, row in ipairs(U.env.FarolHub.pages.start.rows) do if row.f.id == "recipes" then found = row end end
        T.ok(found); T.eq(U:text(found.name), "Receitas")
        U:click(found.button); T.eq(U.env.FarolDB.recipeLog, false); U:click(found.button); T.eq(U.env.FarolDB.recipeLog, true)
        -- Ferramentas: botão no fim; inglês
        local E = Mock.new({ locale = "enUS" }); E:login({ items = { fps = true }, hub = false })
        E:slash("menu")
        local tools = E.env.FarolOptions.controls.tools
        T.eq(E:text(tools[#tools]), "Recipes...")
        E:click(tools[#tools]); T.ok(E.env.FarolRecipes:IsShown())
        T.eq(E:text(E.env.FarolRecipes.toggle), "Turn on")
        E:slash("recipes list"); T.has(E:lastMsg(), "recipes is off: /farol recipes on")
        E:slash("recipes on"); E:slash("recipes list"); T.has(E:lastMsg(), "recipes: none noted")
        E:slash("recipes tooltip maybe"); T.has(E:lastMsg(), "usage: /farol recipes")
        E:slash("help all"); T.has(chat(E), "/farol recipes")
    end },
}
