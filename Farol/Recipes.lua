--[[
  Farol - receitas dos personagens (3.43)

  O jogo só mostra a um addon as receitas da profissão que o próprio jogador está com a janela aberta. Por isso o
  Farol ANOTA, quando o jogador abre a janela de uma profissão, as receitas que ele já aprendeu (o número da receita e
  o item que ela faz) e a perícia; a janela mostra as de todos os seus personagens, com busca, e diz quem sabe fazer
  cada item (também na Busca da Central, no "Onde está o item" e, se o jogador ligar, no tooltip do item).

  FarolDB.recipeChars[reino][nome] = { t = quando foi lido, p = { [id da profissão] = { n = nome da profissão
      (texto do jogo, até 40), s = perícia, m = limite, t = quando, r = { [id da receita] = id do item que faz (0 =
      não informado) } } } }  (20 reinos x 60 personagens; até 12 profissões por personagem e 1000 receitas por
      profissão; só os próprios personagens; só as receitas aprendidas)
  FarolDB.recipeNames[id da receita] = { n = nome (texto do jogo, até 60), t }  (até 4000, os mais recentes: o jogo só
      dá o nome com a janela daquela profissão aberta)

  Confirmado no WoW Forever (3.43, /run): C_TradeSkillUI existe (GetNumTradeSkills não); GetAllRecipeIDs() lista
  também as receitas que ainda não foram aprendidas (32 contra 12 aprendidas em Primeiros Socorros 150), por isso só
  entram as com GetRecipeInfo(id).learned == true; GetRecipeSchematic(id, false).outputItemID = item que faz (ex.:
  1230117 → 279968); GetBaseProfessionInfo() = professionName, skillLevel 150, maxSkillLevel 150, professionID 129;
  IsTradeSkillReady() = true com a janela aberta. Com a janela fechada o jogo ainda responde com a última profissão
  aberta: por isso a leitura só acontece entre TRADE_SKILL_SHOW e TRADE_SKILL_CLOSE.

  3.58 (do que preciso para fabricar): junto com as receitas o Farol anota os materiais comuns de cada uma e mostra,
  para a receita escolhida, quanto precisa e quanto você tem em bolsas, banco e correio de todos os personagens
  (pelo "Onde está o item"); "Quero fazer N" guarda a receita no Início e "Virar metas de farm" cria metas de farm
  para o que falta (só quando o jogador clica).
  FarolDB.recipeMats[id da receita] = { t, m = { {i = id do item, q = quantidade 1..1000} } }  (até 4000 receitas, os
      mais recentes; até 8 materiais; só os comuns: reagentType 1)
  FarolDB.craftPlans = { {r = id da receita, n = 1..999} }  (até 10, sem receita repetida)
  Confirmado no WoW Forever (3.58, /run): GetRecipeSchematic(id, false).reagentSlotSchematics[i] = { quantityRequired
  = 5, reagentType = 1, reagents = { {itemID = 2318} } }.

  Desligado até o jogador ligar (regra 8: db.recipeLog; a linha no tooltip é db.recipeTip). Só lê: nunca fabrica,
  nunca abre nem fecha a janela da profissão, nunca muda filtros, não pede nada ao servidor; profissão de outro jogador
  (link), da guilda ou de NPC não é anotada. Nada é enviado. Tudo é validado ao carregar.
]]

local _, ns = ...
local Recipes = {}
ns.Recipes = Recipes

local MAX_REALMS, MAX_NAMES = 20, 60
local MAX_PROFS = 12
local MAX_RECIPES = 1000
local MAX_READ = 3000        -- ids lidos no máximo de uma vez (a lista do jogo traz também as não aprendidas)
local MAX_NAMES_DICT = 4000
local MAX_ID = 10000000
local MAX_PROF_ID = 100000
local MAX_SKILL = 1000
local READ_DELAY = 0.5       -- segundos depois do último aviso do jogo
local ROWS = 16
local ROW_H = 24
local SEEN_ROWS = 5
local WHO_MAX = 3            -- nomes mostrados antes do "+N"
local CHAT_MAX = 5
local MAX_MATS = 8           -- materiais por receita (3.58)
local MAX_QTY = 1000
local MAX_MAT_RECIPES = 4000
local MAX_PLANS, MAX_PLAN_N = 10, 999

local STRINGS = {
    pt = {
        help_recipes   = "  /farol receitas [texto] - receitas de todos os personagens; com texto, quem sabe fazer",
        tool_recipes   = "Receitas...",            tool_recipes_desc = "quem sabe fazer cada coisa",
        news_recipes   = "Receitas: as receitas de todos os seus personagens e quem sabe fazer cada item — desligado (ligue em /farol receitas)",
        hub_recipes    = "Receitas",
        hub_forget_recipes = "%d receitas",        hub_forget_recipes_1 = "1 receita",
        st_recipes     = "Receitas",
        rc_title       = "Receitas",
        rc_sub         = "receitas aprendidas de todos os personagens",
        rc_head        = "%d receitas",            rc_head_1 = "1 receita",
        rc_f_all       = "Todas",  rc_f_me = "Este personagem",
        rc_search      = "Buscar receita...",
        rc_who_more    = "+%d",
        rc_none        = "Nenhuma receita anotada: abra a janela de uma profissão.",
        rc_none_filter = "Nenhuma receita com \"%s\".",
        rc_count       = "%d receitas com \"%s\"", rc_count_1 = "%d receita com \"%s\"",
        rc_chars_title = "Personagens",            rc_chars_sub = "profissões e perícia",
        rc_you         = "%s (você)",
        rc_no_prof     = "nenhuma profissão anotada",
        rc_more        = "e mais %d personagens",  rc_more_1 = "e mais 1 personagem",
        rc_note        = "As receitas só são lidas quando você abre a janela da profissão. Abra cada uma uma vez em cada personagem.",
        rc_opts_title  = "Opções",
        rc_tip_opt     = "Quem sabe fazer, no tooltip",
        rc_tip_hint    = "uma linha a mais ao passar o mouse num item",
        rc_turn_on     = "Ligar registro",         rc_turn_off = "Desligar registro",
        rc_clear       = "Apagar anotações",
        rc_clear_ask   = "Apagar %d personagens?", rc_clear_ask_1 = "Apagar 1 personagem?",
        rc_off_title   = "Receitas (desligado)",
        rc_off_text    = "Anota, quando você abre a janela de uma profissão, as receitas que cada personagem já aprendeu, e mostra todas aqui com busca: quem sabe fazer cada item.\nSó números e nomes do jogo, só no seu computador. Nada é anotado até você ligar.",
        rc_on          = "receitas: ligado. Abra a janela de cada profissão em cada personagem para anotar as receitas.",
        rc_off         = "receitas: desligado (as receitas anotadas continuam lá).",
        rc_cleared     = "receitas: anotações apagadas.",
        rc_tip_on      = "receitas: quem sabe fazer, no tooltip do item, ligado.",
        rc_tip_off     = "receitas: quem sabe fazer, no tooltip do item, desligado.",
        rc_tip_prefix  = "Sabe fazer:",
        rc_craft       = "Sabe fazer: %s",
        rc_known       = "receita · %s",
        rc_prof        = "%s %d",
        rc_chat_head   = "Receitas:",
        rc_chat_line   = "%s: %s",
        rc_chat_none   = "receitas: nenhuma anotada (abra a janela de uma profissão).",
        rc_chat_found  = "%s — %s",
        rc_chat_nofind = "receitas: ninguém anotado sabe fazer \"%s\".",
        rc_chat_more   = "... e mais %d (veja na janela: /farol receitas).",
        rc_off_hint    = "receitas está desligado: /farol receitas ligar",
        rc_usage       = "uso: /farol receitas [lista||ligar||desligar||tooltip||limpar||texto]",
        rc_unknown     = "receita %d",
        rc_hover2      = "clique numa receita para ver os materiais",
        rc_makes       = "dá para fazer %d",
        rc_want        = "Quero fazer",
        rc_plan_on     = "no Início, em Metas",
        rc_plan_off    = "mude o número para acompanhar no Início",
        rc_col_mat     = "MATERIAL",               rc_col_have = "TEM / PRECISA",
        rc_missing     = "Faltam %d materiais para %d.", rc_missing_1 = "Falta %d material para %d.",
        rc_all_set     = "Você tem tudo para %d.",
        rc_to_farm     = "Virar metas de farm",
        rc_back        = "Voltar",
        rc_no_mats     = "Materiais ainda não anotados: abra a janela da profissão com esta receita.",
        rc_mat_none    = "ninguém tem",
        rc_mats_note   = "Conta bolsas, banco e correio de todos os personagens, pelo Onde está o item.",
        rc_farm_done   = "receitas: metas de farm para o que falta de %s.",
        rc_used_in     = "Usado em:",
        rc_craft_mats  = "Sabe fazer: %s · materiais para %d",
        news_crafting  = "Receitas: clique numa receita para ver os materiais, quanto você tem em todos os personagens e o que falta; \"Quero fazer N\" no Início e metas de farm para o que falta — vem com o registro de receitas (desligado; ligue em /farol receitas)",
        hub_goal_craft = "Fabricar: %s ×%d",
        hub_craft_ok   = "tem tudo",
        hub_craft_lack = "faltam %d",               hub_craft_lack_1 = "falta 1",
    },
    en = {
        help_recipes   = "  /farol recipes [text]  - recipes of all your characters; with text, who can make it",
        tool_recipes   = "Recipes...",             tool_recipes_desc = "who can make each thing",
        news_recipes   = "Recipes: the recipes of all your characters and who can make each item — off (turn it on in /farol recipes)",
        hub_recipes    = "Recipes",
        hub_forget_recipes = "%d recipes",         hub_forget_recipes_1 = "1 recipe",
        st_recipes     = "Recipes",
        rc_title       = "Recipes",
        rc_sub         = "learned recipes of all characters",
        rc_head        = "%d recipes",             rc_head_1 = "1 recipe",
        rc_f_all       = "All",  rc_f_me = "This character",
        rc_search      = "Search recipe...",
        rc_who_more    = "+%d",
        rc_none        = "No recipe noted: open a profession window.",
        rc_none_filter = "No recipe with \"%s\".",
        rc_count       = "%d recipes with \"%s\"", rc_count_1 = "%d recipe with \"%s\"",
        rc_chars_title = "Characters",             rc_chars_sub = "professions and skill",
        rc_you         = "%s (you)",
        rc_no_prof     = "no profession noted",
        rc_more        = "and %d more characters", rc_more_1 = "and 1 more character",
        rc_note        = "Recipes are only read when you open the profession window. Open each one once on each character.",
        rc_opts_title  = "Options",
        rc_tip_opt     = "Crafters in item tooltips",
        rc_tip_hint    = "one more line when you hover an item",
        rc_turn_on     = "Turn on",                rc_turn_off = "Turn off",
        rc_clear       = "Clear notes",
        rc_clear_ask   = "Clear %d characters?",   rc_clear_ask_1 = "Clear 1 character?",
        rc_off_title   = "Recipes (off)",
        rc_off_text    = "When you open a profession window, notes the recipes each character has learned, and shows them all here with a search: who can make each item.\nOnly numbers and game names, only on your computer. Nothing is noted until you turn it on.",
        rc_on          = "recipes: on. Open each profession window on each character to note its recipes.",
        rc_off         = "recipes: off (the noted recipes stay there).",
        rc_cleared     = "recipes: notes cleared.",
        rc_tip_on      = "recipes: who can make it, in the item tooltip, on.",
        rc_tip_off     = "recipes: who can make it, in the item tooltip, off.",
        rc_tip_prefix  = "Can make it:",
        rc_craft       = "Can make it: %s",
        rc_known       = "recipe · %s",
        rc_prof        = "%s %d",
        rc_chat_head   = "Recipes:",
        rc_chat_line   = "%s: %s",
        rc_chat_none   = "recipes: none noted (open a profession window).",
        rc_chat_found  = "%s — %s",
        rc_chat_nofind = "recipes: no noted character can make \"%s\".",
        rc_chat_more   = "... and %d more (see the window: /farol recipes).",
        rc_off_hint    = "recipes is off: /farol recipes on",
        rc_usage       = "usage: /farol recipes [list||on||off||tooltip||clear||text]",
        rc_unknown     = "recipe %d",
        rc_hover2      = "click a recipe to see its materials",
        rc_makes       = "can make %d",
        rc_want        = "I want to make",
        rc_plan_on     = "on Home, under Goals",
        rc_plan_off    = "change the number to track it on Home",
        rc_col_mat     = "MATERIAL",               rc_col_have = "HAVE / NEED",
        rc_missing     = "%d materials missing for %d.", rc_missing_1 = "%d material missing for %d.",
        rc_all_set     = "You have everything for %d.",
        rc_to_farm     = "Make farm goals",
        rc_back        = "Back",
        rc_no_mats     = "Materials not noted yet: open the profession window with this recipe.",
        rc_mat_none    = "nobody has it",
        rc_mats_note   = "Counts bags, bank and mail of all characters, from Where is the item.",
        rc_farm_done   = "recipes: farm goals for what %s is missing.",
        rc_used_in     = "Used in:",
        rc_craft_mats  = "Can make it: %s · materials for %d",
        news_crafting  = "Recipes: click a recipe to see its materials, how many you have on all characters and what is missing; \"I want to make N\" on Home and farm goals for what is missing — comes with the recipe log (off; turn it on in /farol recipes)",
        hub_goal_craft = "Craft: %s ×%d",
        hub_craft_ok   = "all set",
        hub_craft_lack = "%d missing",              hub_craft_lack_1 = "1 missing",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function Print(msg) ns.Print(msg) end
local function DB() return ns.GetDB and ns.GetDB() end

-- Inteiro dentro da faixa (nada de fração, NaN, infinito ou valor bloqueado).
local function Int(v, lo, hi)
    if type(v) ~= "number" or v ~= v or v ~= math.floor(v) or v < lo or v > hi then return nil end
    if ns.IsSecret and ns.IsSecret(v) then return nil end
    return v
end
local function Clean(text, limit)
    if type(text) ~= "string" or (ns.IsSecret and ns.IsSecret(text)) then return "" end
    if ns.Farm and ns.Farm.CleanName then return ns.Farm.CleanName(text, limit or 40) end
    return ""
end
local function Fold(text)
    if ns.Search and ns.Search.Fold then return ns.Search.Fold(text) end
    return string.lower(text or "")
end

-- Relógio do computador (os testes trocam Recipes.clock).
local function Clock()
    local fn = Recipes.clock or time
    local ok, t = pcall(fn)
    return ok and Int(t, 0, 4e9) or 0
end

function Recipes.Enabled()
    local db = DB()
    return db and db.recipeLog == true or false
end
local function TipOn()
    local db = DB()
    return db and db.recipeLog == true and db.recipeTip == true or false
end

---------------------------------------------------------------------------
-- Dados salvos (da conta: todos os personagens)
---------------------------------------------------------------------------

local function CleanProf(e)
    if type(e) ~= "table" then return nil end
    local name = Clean(e.n, 40)
    local t = Int(e.t, 0, 4e9)
    if name == "" or not t then return nil end
    local r, n, seen = {}, 0, 0
    if type(e.r) == "table" then
        for id, item in pairs(e.r) do
            seen = seen + 1
            if seen > MAX_RECIPES * 4 then break end -- arquivo adulterado enorme: tempo limitado
            id, item = Int(id, 1, MAX_ID), Int(item, 0, MAX_ID)
            if id and item and n < MAX_RECIPES then r[id] = item; n = n + 1 end
        end
    end
    if n == 0 then return nil end
    local s = Int(e.s, 0, MAX_SKILL) or 0
    local m = Int(e.m, 0, MAX_SKILL) or 0
    return { n = name, s = s, m = math.max(m, s), t = t, r = r }
end

local function CleanChar(info)
    if type(info) ~= "table" then return nil end
    local t = Int(info.t, 0, 4e9)
    if not t or type(info.p) ~= "table" then return nil end
    local p, n, seen = {}, 0, 0
    for id, prof in pairs(info.p) do
        seen = seen + 1
        if seen > MAX_PROFS * 4 then break end
        id = Int(id, 1, MAX_PROF_ID)
        local clean = id and CleanProf(prof)
        if clean and n < MAX_PROFS then p[id] = clean; n = n + 1 end
    end
    if n == 0 then return nil end
    return { t = t, p = p }
end

function Recipes.Sanitize(saved)
    local clean = {}
    if type(saved) ~= "table" then return clean end
    local realms = 0
    for realm, chars in pairs(saved) do
        realms = realms + 1
        if realms > MAX_REALMS * 4 then break end
        if ns.ValidName(realm) and type(chars) == "table" then
            local list, count, seen = {}, 0, 0
            for name, info in pairs(chars) do
                seen = seen + 1
                if seen > MAX_NAMES * 4 then break end
                local entry = ns.ValidName(name) and CleanChar(info)
                if entry then list[name] = entry; count = count + 1 end
            end
            if count > 0 then clean[realm] = ns.KeepRecent(list, MAX_NAMES, function(c) return c.t end) end
        end
    end
    return ns.KeepRecent(clean, MAX_REALMS, function(chars)
        local latest = 0
        for _, info in pairs(chars) do latest = math.max(latest, info.t) end
        return latest
    end)
end

-- Dicionário de nomes: escolhe os mais recentes pelos números ANTES de limpar o texto (arquivo enorme = tempo linear).
function Recipes.SanitizeNames(saved)
    if type(saved) ~= "table" then return {} end
    local pick, seen = {}, 0
    for id, e in pairs(saved) do
        seen = seen + 1
        if seen > MAX_NAMES_DICT * 4 then break end
        id = Int(id, 1, MAX_ID)
        local t = id and type(e) == "table" and Int(e.t, 0, 4e9)
        if t then pick[id] = e end
    end
    pick = ns.KeepRecent(pick, MAX_NAMES_DICT, function(e) return e.t end)
    local clean = {}
    for id, e in pairs(pick) do
        local name = Clean(e.n, 60)
        if name ~= "" then clean[id] = { n = name, t = e.t } end
    end
    return clean
end

-- Materiais (3.58): escolhe os mais recentes pelos números ANTES de limpar as listas (arquivo enorme = tempo linear).
local function CleanMats(m)
    if type(m) ~= "table" then return nil end
    local out = {}
    for k = 1, MAX_MATS * 2 do
        local e = m[k]
        if e == nil then break end
        local i = type(e) == "table" and Int(e.i, 1, MAX_ID)
        local q = type(e) == "table" and Int(e.q, 1, MAX_QTY)
        if i and q and #out < MAX_MATS then out[#out + 1] = { i = i, q = q } end
    end
    return #out > 0 and out or nil
end
function Recipes.SanitizeMats(saved)
    if type(saved) ~= "table" then return {} end
    local pick, seen = {}, 0
    for id, e in pairs(saved) do
        seen = seen + 1
        if seen > MAX_MAT_RECIPES * 4 then break end
        id = Int(id, 1, MAX_ID)
        local t = id and type(e) == "table" and Int(e.t, 0, 4e9)
        if t then pick[id] = e end
    end
    pick = ns.KeepRecent(pick, MAX_MAT_RECIPES, function(e) return e.t end)
    local clean = {}
    for id, e in pairs(pick) do
        local m = CleanMats(e.m)
        if m then clean[id] = { t = e.t, m = m } end
    end
    return clean
end
function Recipes.SanitizePlans(saved)
    local clean, seen = {}, {}
    if type(saved) ~= "table" then return clean end
    for k = 1, MAX_PLANS * 4 do
        local e = saved[k]
        if e == nil then break end
        local r = type(e) == "table" and Int(e.r, 1, MAX_ID)
        local n = type(e) == "table" and Int(e.n, 1, MAX_PLAN_N)
        if r and n and not seen[r] and #clean < MAX_PLANS then clean[#clean + 1] = { r = r, n = n }; seen[r] = true end
    end
    return clean
end

local function Chars()
    local db = DB()
    if not db then return {} end
    if type(rawget(db, "recipeChars")) ~= "table" then rawset(db, "recipeChars", {}) end
    return rawget(db, "recipeChars")
end
local function Names()
    local db = DB()
    if not db then return {} end
    if type(rawget(db, "recipeNames")) ~= "table" then rawset(db, "recipeNames", {}) end
    return rawget(db, "recipeNames")
end

local function Mats()
    local db = DB()
    if not db then return {} end
    if type(rawget(db, "recipeMats")) ~= "table" then rawset(db, "recipeMats", {}) end
    return rawget(db, "recipeMats")
end
local function Plans()
    local db = DB()
    if not db then return {} end
    if type(rawget(db, "craftPlans")) ~= "table" then rawset(db, "craftPlans", {}) end
    return rawget(db, "craftPlans")
end

local function Me()
    if not ns.CurrentCharacter then return nil end
    local ok, name, realm = pcall(ns.CurrentCharacter)
    if ok and ns.ValidName(name) and ns.ValidName(realm) then return name, realm end
    return nil
end

---------------------------------------------------------------------------
-- Leitura (só com a janela da profissão aberta pelo jogador; nunca fabrica nem mexe na janela)
---------------------------------------------------------------------------

local function Call(name, ...)
    local api = C_TradeSkillUI
    local fn = type(api) == "table" and api[name]
    if type(fn) ~= "function" then return false end
    return pcall(fn, ...)
end

-- Janela de outro jogador (link), da guilda ou de NPC: não é do personagem, não anota.
local function Foreign()
    for _, name in ipairs({ "IsTradeSkillLinked", "IsTradeSkillGuild", "IsTradeSkillGuildMember", "IsNPCCrafting" }) do
        local ok, value = Call(name)
        if ok and value then return true end
    end
    return false
end

-- Lê a profissão aberta. Devolve id da profissão, { n, s, m, t, r } e os nomes { [id] = nome }; nil se não deu.
function Recipes.ReadOpen()
    if type(C_TradeSkillUI) ~= "table" then return nil end
    local okReady, ready = Call("IsTradeSkillReady")
    if okReady and ready == false then return nil end -- ainda carregando
    if Foreign() then return nil end
    local ok, info = Call("GetBaseProfessionInfo")
    if not ok or type(info) ~= "table" then return nil end
    local profId = Int(info.professionID, 1, MAX_PROF_ID)
    local profName = Clean(info.professionName, 40)
    if not profId or profName == "" then return nil end
    local okIds, ids = Call("GetAllRecipeIDs")
    if not okIds or type(ids) ~= "table" then return nil end
    local r, names, mats, n = {}, {}, {}, 0
    for i = 1, math.min(#ids, MAX_READ) do
        local id = Int(ids[i], 1, MAX_ID)
        if id and r[id] == nil and n < MAX_RECIPES then
            local okR, recipe = Call("GetRecipeInfo", id)
            if okR and type(recipe) == "table" and recipe.learned == true then
                local item = 0
                local okS, schematic = Call("GetRecipeSchematic", id, false)
                if okS and type(schematic) == "table" then
                    item = Int(schematic.outputItemID, 1, MAX_ID) or 0
                    -- 3.58: materiais comuns (reagentType 1); os opcionais/de qualidade ficam de fora
                    local slots, list = schematic.reagentSlotSchematics, {}
                    if type(slots) == "table" then
                        for k = 1, MAX_MATS * 2 do
                            local slot = slots[k]
                            if slot == nil then break end
                            local basic = type(slot) == "table" and (slot.reagentType == 1 or slot.reagentType == nil)
                            local first = basic and type(slot.reagents) == "table" and slot.reagents[1]
                            local mid = type(first) == "table" and Int(first.itemID, 1, MAX_ID)
                            local q = mid and Int(slot.quantityRequired, 1, MAX_QTY)
                            if q and #list < MAX_MATS then list[#list + 1] = { i = mid, q = q } end
                        end
                    end
                    if #list > 0 then mats[id] = list end
                end
                r[id] = item; n = n + 1
                local name = Clean(recipe.name, 60)
                if name ~= "" then names[id] = name end
            end
        end
    end
    if n == 0 then return nil end -- leitura vazia: não apaga o que já estava anotado
    local s = Int(info.skillLevel, 0, MAX_SKILL) or 0
    local m = Int(info.maxSkillLevel, 0, MAX_SKILL) or 0
    return profId, { n = profName, s = s, m = math.max(m, s), t = Clock(), r = r }, names, mats
end

local tradeOpen = false

local function Learn(names, now)
    local dict = Names()
    local count = 0
    for _ in pairs(dict) do count = count + 1 end
    for id, name in pairs(names) do
        if dict[id] then
            dict[id].n, dict[id].t = name, now
        elseif count < MAX_NAMES_DICT then
            dict[id] = { n = name, t = now }; count = count + 1
        end
    end
end

function Recipes.Scan()
    if not (Recipes.Enabled() and tradeOpen) then return false end
    local profId, prof, names, mats = Recipes.ReadOpen()
    if not profId then return false end
    local name, realm = Me()
    if not name then return false end
    local chars = Chars()
    local realmList = chars[realm]
    if not realmList then
        local n = 0
        for _ in pairs(chars) do n = n + 1 end
        if n >= MAX_REALMS then return false end
        realmList = {}
        chars[realm] = realmList
    end
    local entry = realmList[name]
    if not entry then
        local n = 0
        for _ in pairs(realmList) do n = n + 1 end
        if n >= MAX_NAMES then return false end
        entry = { t = prof.t, p = {} }
        realmList[name] = entry
    end
    if not entry.p[profId] then
        local n = 0
        for _ in pairs(entry.p) do n = n + 1 end
        if n >= MAX_PROFS then return false end
    end
    entry.p[profId] = prof
    entry.t = prof.t
    Learn(names, prof.t)
    Recipes.Touch()
    local dict, count = Mats(), 0
    for _ in pairs(dict) do count = count + 1 end
    for id, list in pairs(mats or {}) do
        if dict[id] then
            dict[id].m, dict[id].t = list, prof.t
        elseif count < MAX_MAT_RECIPES then
            dict[id] = { t = prof.t, m = list }; count = count + 1
        end
    end
    return true
end

---------------------------------------------------------------------------
-- Contas
---------------------------------------------------------------------------

-- Personagens do reino atual com o que foi anotado (o atual primeiro).
local function RealmChars()
    local me, realm = Me()
    local out = {}
    local list = realm and Chars()[realm]
    if type(list) ~= "table" then return out end
    for name, info in pairs(list) do
        if type(info) == "table" and type(info.p) == "table" then
            out[#out + 1] = { name = name, info = info, me = name == me }
        end
    end
    table.sort(out, function(a, b)
        if a.me ~= b.me then return a.me end
        return a.name < b.name
    end)
    return out
end
Recipes.RealmChars = RealmChars

function Recipes.NameOf(id, item)
    local e = Names()[id]
    if type(e) == "table" and type(e.n) == "string" then return e.n end
    if item and item > 0 and ns.Where and ns.Where.NameOf then
        local name = ns.Where.NameOf(item)
        if name then return name end
    end
    return string.format(T("rc_unknown"), id)
end

-- Profissões de um personagem: "Alquimia 215 · Culinária 150" (em ordem de nome).
local function ProfLine(info)
    local list = {}
    for _, prof in pairs(info.p or {}) do list[#list + 1] = prof end
    table.sort(list, function(a, b) return a.n < b.n end)
    local parts = {}
    for _, prof in ipairs(list) do parts[#parts + 1] = string.format(T("rc_prof"), prof.n, prof.s) end
    return table.concat(parts, " · ")
end
Recipes.ProfLine = ProfLine

-- 3.60.3: a lista sem busca fica guardada (o cabeçalho da Central pedia 1x/s; a Busca e o "Usado em" também) até
-- uma leitura nova, outro personagem/reino, esquecer/devolver personagem, um plano (Recipes.Touch) ou LIST_TTL s
-- (nomes que o jogo carregou depois). Tabela compartilhada: quem recebe só lê.
local LIST_TTL = 60
local listCache = {} -- [filtro] = { out, chars, me, realm, at }
local ListNow
function Recipes.List(filter, query)
    filter = filter == "me" and "me" or "all"
    if type(query) == "string" and query ~= "" then return ListNow(filter, query) end
    local chars, now = Chars(), Clock()
    local me, realm = Me()
    local c = listCache[filter]
    if c and c.chars == chars and c.me == me and c.realm == realm and type(now) == "number"
        and now >= c.at and now - c.at < LIST_TTL then
        return c.out
    end
    local out = ListNow(filter, "")
    listCache[filter] = { out = out, chars = chars, me = me, realm = realm, at = type(now) == "number" and now or 0 }
    return out
end

-- Receitas do reino atual, uma por número: { id, item, n, prof, who = { nomes } , me }. filter "all" ou "me";
-- query = texto (procura no nome da receita, do item e da profissão).
ListNow = function(filter, query)
    local q = Fold(Clean(query or "", 60))
    local byId, out = {}, {}
    for _, c in ipairs(RealmChars()) do
        if filter ~= "me" or c.me then
            for _, prof in pairs(c.info.p) do
                for id, item in pairs(prof.r) do
                    local e = byId[id]
                    if not e then
                        e = { id = id, item = item, prof = prof.n, who = {}, me = false }
                        byId[id] = e
                    end
                    if e.item == 0 and item > 0 then e.item = item end
                    e.who[#e.who + 1] = c.name
                    if c.me then e.me = true end
                end
            end
        end
    end
    for _, e in pairs(byId) do
        e.n = Recipes.NameOf(e.id, e.item)
        local hit = q == "" or string.find(Fold(e.n), q, 1, true) or string.find(Fold(e.prof), q, 1, true)
        if not hit and e.item > 0 and ns.Where and ns.Where.NameOf then
            local itemName = ns.Where.NameOf(e.item)
            hit = itemName and string.find(Fold(itemName), q, 1, true)
        end
        if hit then out[#out + 1] = e end
    end
    table.sort(out, function(a, b)
        local na, nb = string.lower(a.n), string.lower(b.n)
        if na ~= nb then return na < nb end
        return a.id < b.id
    end)
    local me = Me()
    for _, e in ipairs(out) do
        table.sort(e.who, function(a, b)
            if (a == me) ~= (b == me) then return a == me end
            return a < b
        end)
    end
    return out
end

-- Quem (do reino atual) sabe fazer o item: lista de nomes, o atual primeiro. Só com o registro ligado.
function Recipes.Crafters(item)
    item = Int(item, 1, MAX_ID)
    if not item or not Recipes.Enabled() then return {} end
    local out = {}
    for _, c in ipairs(RealmChars()) do
        local found = false
        for _, prof in pairs(c.info.p) do
            for _, made in pairs(prof.r) do
                if made == item then found = true break end
            end
            if found then break end
        end
        if found then out[#out + 1] = c.name end
    end
    return out
end

-- 3.84 (ficha do item): os mesmos, com a profissão: { {name, prof = "Alquimia", level = "180/225"} }.
function Recipes.Makers(item)
    item = Int(item, 1, MAX_ID)
    local out = {}
    if not item or not Recipes.Enabled() then return out end
    for _, c in ipairs(RealmChars()) do
        local best
        for _, prof in pairs(c.info.p) do
            for _, made in pairs(prof.r) do
                if made == item then
                    if not best or (prof.n or "") < (best.n or "") then best = prof end
                    break
                end
            end
        end
        if best then out[#out + 1] = { name = c.name, prof = best.n or "", level = best.s and best.m and best.s .. "/" .. best.m or "" } end
    end
    return out
end

-- "Aldric, Mira +2"
local function WhoText(who, max)
    local shown = {}
    for i = 1, math.min(max or WHO_MAX, #who) do shown[i] = who[i] end
    local text = table.concat(shown, ", ")
    if #who > #shown then text = text .. " " .. string.format(T("rc_who_more"), #who - #shown) end
    return text
end
Recipes.WhoText = WhoText

-- Busca da Central (cartão Itens): receitas que casam com score(nome).
function Recipes.Find(score)
    local out = {}
    if not Recipes.Enabled() or type(score) ~= "function" then return out end
    for _, e in ipairs(Recipes.List("all", "")) do
        local s = score(e.n)
        if s then out[#out + 1] = { e = e, score = s } end
    end
    return out
end

---------------------------------------------------------------------------
-- 3.58: do que preciso para fabricar (materiais, quanto tem, quanto falta, metas)
---------------------------------------------------------------------------

function Recipes.Mats(id)
    local e = Mats()[id]
    return type(e) == "table" and type(e.m) == "table" and e.m or nil
end

local function ItemName(id)
    if ns.Where and ns.Where.NameOf then
        local ok, name = pcall(ns.Where.NameOf, id)
        if ok and type(name) == "string" then return name end
    end
    return "#" .. id
end

-- Materiais da receita para fazer n: { {i, q, need, have, name, r = registro do Where} }, quantas dá para fazer agora e
-- quantos materiais faltam. nil se os materiais não foram anotados.
-- memo (3.60.1, opcional): tabela vazia compartilhada por várias contas seguidas; o Where guarda nela a lista de
-- personagens e o correio de cada um, montados uma vez só (antes, cada material remontava o correio de todos).
function Recipes.Need(id, n, memo)
    local mats = Recipes.Mats(id)
    if not mats then return nil end
    n = Int(n, 1, MAX_PLAN_N) or 1
    local out, can, missing = {}, nil, 0
    for _, m in ipairs(mats) do
        local have, r = 0, nil
        if ns.Where and ns.Where.Holdings then
            local ok, total, rec = pcall(ns.Where.Holdings, m.i, memo)
            if ok and type(total) == "number" and total == total and total >= 0 then have, r = total, rec end
        end
        local need = m.q * n
        out[#out + 1] = { i = m.i, q = m.q, need = need, have = have, name = ItemName(m.i), r = r }
        local times = math.floor(have / m.q)
        can = can and math.min(can, times) or times
        if have < need then missing = missing + 1 end
    end
    return out, can or 0, missing
end

-- Quantas vezes dá para fazer o item (a melhor receita anotada no reino); nil se nenhuma tem materiais anotados.
function Recipes.CanMake(item)
    item = Int(item, 1, MAX_ID)
    if not item or not Recipes.Enabled() then return nil end
    local best
    for _, c in ipairs(RealmChars()) do
        for _, prof in pairs(c.info.p) do
            for id, made in pairs(prof.r) do
                if made == item then
                    local need, can = Recipes.Need(id, 1)
                    if need then best = math.max(best or 0, can) end
                end
            end
        end
    end
    return best
end

-- Receitas (do reino) que usam o item: { {name, q} } em ordem de nome.
function Recipes.UsedIn(item)
    item = Int(item, 1, MAX_ID)
    local out = {}
    if not item or not Recipes.Enabled() then return out end
    for _, e in ipairs(Recipes.List("all", "")) do
        for _, m in ipairs(Recipes.Mats(e.id) or {}) do
            if m.i == item then out[#out + 1] = { name = e.n, q = m.q }; break end
        end
    end
    return out
end

function Recipes.Plan(id)
    for _, p in ipairs(Plans()) do if p.r == id then return p.n end end
    return nil
end

-- Guarda "quero fazer n" (aparece no Início); n nil/0 tira. Até 10 receitas.
function Recipes.SetPlan(id, n)
    id = Int(id, 1, MAX_ID)
    if not id then return false end
    local list = Plans()
    n = Int(n, 0, MAX_PLAN_N) or 0
    for k, p in ipairs(list) do
        if p.r == id then
            if n == 0 then table.remove(list, k) else p.n = n end
            Recipes.Touch()
            return true
        end
    end
    if n == 0 or #list >= MAX_PLANS then return false end
    list[#list + 1] = { r = id, n = n }
    Recipes.Touch()
    return true
end

-- 3.60.1: o Início pede isto a cada segundo. Antes, cada pedido somava de novo, para cada material de cada receita, as
-- bolsas, o banco e o correio de todos os personagens (o correio era remontado carta por carta para cada material):
-- no jogo, com o correio e alguns planos, isso criava dezenas de MB de memória temporária por minuto. Agora a conta
-- fica guardada e só é refeita quando algo muda (bolsas, banco, correio, receitas, planos: Recipes.Touch) ou a cada
-- PLAN_TTL segundos (cartas que expiram, nomes que o jogo carregou depois).
local PLAN_TTL = 60
local planCache -- { out, at, rec, mail }
function Recipes.Touch()
    planCache = nil; listCache = {}
    if ns.Shop and ns.Shop.Touch then ns.Shop.Touch() end -- 3.62: a lista de compras usa as mesmas leituras
    if ns.Who and ns.Who.Touch then ns.Who.Touch() end -- 3.63: "Quem jogar agora" usa o correio e os planos
end

-- Para o Início: { {name, n, missing, pct, done} } das receitas acompanhadas (só com o registro ligado).
-- A lista devolvida é compartilhada (guardada): só para ler.
function Recipes.PlanStatuses()
    local enabled = Recipes.Enabled()
    local mailOn = ns.Mail and ns.Mail.Enabled and ns.Mail.Enabled() or false
    local now = Clock()
    local c = planCache
    if c and c.rec == enabled and c.mail == mailOn and type(now) == "number" and now >= c.at and now - c.at < PLAN_TTL then
        return c.out
    end
    local out = {}
    planCache = { out = out, at = now, rec = enabled, mail = mailOn }
    if not enabled then return out end
    local memo = {}
    for _, p in ipairs(Plans()) do
        local need, _, missing = Recipes.Need(p.r, p.n, memo)
        local st = { name = Recipes.NameOf(p.r, 0), n = p.n, missing = missing or 0 }
        if need then
            local got, all = 0, 0
            for _, m in ipairs(need) do got = got + math.min(m.have, m.need); all = all + m.need end
            st.pct = all > 0 and math.floor(got / all * 100) or 0
            st.done = missing == 0
        end
        out[#out + 1] = st
    end
    return out
end

-- 3.63 (Quem jogar agora): planos que já têm todos os materiais na conta e quem do reino sabe fazer cada um.
-- { {name, n, who = {nomes}} }; só com o registro ligado. Lista nova a cada chamada (o Who guarda a conta dele).
function Recipes.ReadyPlans()
    local out = {}
    if not Recipes.Enabled() then return out end
    local chars, memo = RealmChars(), {}
    for _, p in ipairs(Plans()) do
        local need, _, missing = Recipes.Need(p.r, p.n, memo)
        if need and missing == 0 then
            local who = {}
            for _, c in ipairs(chars) do
                for _, prof in pairs(c.info.p) do
                    if type(prof) == "table" and type(prof.r) == "table" and prof.r[p.r] ~= nil then
                        who[#who + 1] = c.name
                        break
                    end
                end
            end
            out[#out + 1] = { name = Recipes.NameOf(p.r, 0), n = p.n, who = who }
        end
    end
    return out
end

-- "Virar metas de farm": uma meta para cada material que falta (alvo = quanto precisa). Só quando o jogador clica.
function Recipes.MakeFarm(id, n)
    local need = Recipes.Need(id, n)
    if not (need and ns.Farm and ns.Farm.Set) then return 0 end
    local made = 0
    for _, m in ipairs(need) do
        if m.have < m.need and m.need <= 100000 then
            local ok, done = pcall(ns.Farm.Set, m.i, m.name, m.need)
            if ok and done then made = made + 1 end
        end
    end
    if made > 0 then Print(string.format(T("rc_farm_done"), Recipes.NameOf(id, 0))) end
    return made
end

-- Linha no tooltip do item (opcional; o gancho é o dos itens guardados: Keep.HookTooltip).
function Recipes.AddTooltipLine(tooltip, data)
    if not (TipOn() and tooltip and tooltip.AddLine and ns.Keep and ns.Keep.TooltipItemId) then return end
    local id = ns.Keep.TooltipItemId(tooltip, data)
    if not Int(id, 1, MAX_ID) then return end
    local who = Recipes.Crafters(id)
    if #who > 0 then tooltip:AddLine(T("rc_tip_prefix") .. " " .. WhoText(who), 1, 0.84, 0.35, true) end
    -- 3.58: material de receitas anotadas = "Usado em: Tônico (2), Óleo (1)"
    local used = Recipes.UsedIn(id)
    if #used > 0 then
        local parts = {}
        for k = 1, math.min(3, #used) do parts[k] = used[k].name .. " (" .. used[k].q .. ")" end
        local text = table.concat(parts, ", ")
        if #used > 3 then text = text .. " " .. string.format(T("rc_who_more"), #used - 3) end
        tooltip:AddLine(T("rc_used_in") .. " " .. text, 1, 0.84, 0.35, true)
    end
end

---------------------------------------------------------------------------
-- Ligar, desligar, apagar e esquecer um personagem
---------------------------------------------------------------------------

local window, RefreshWindow
local filter, query, offset = "all", "", 0
local selected -- 3.58: receita escolhida (só na sessão)
local lastLines = 0

function Recipes.Refresh()
    if RefreshWindow then pcall(RefreshWindow) end
end

local function RefreshOthers()
    if ns.RefreshOptions then pcall(ns.RefreshOptions) end
    if ns.Where and ns.Where.Refresh then pcall(ns.Where.Refresh) end
    Recipes.Refresh()
end

function Recipes.SetEnabled(value)
    local db = DB()
    if not db then return end
    db.recipeLog = value == true
    Print(db.recipeLog and T("rc_on") or T("rc_off"))
    if db.recipeLog and tradeOpen then pcall(Recipes.Scan) end
    if db.recipeLog and db.recipeTip and ns.Keep then pcall(ns.Keep.HookTooltip) end
    RefreshOthers()
end

function Recipes.SetTip(value)
    local db = DB()
    if not db then return end
    db.recipeTip = value == true
    if db.recipeTip and ns.Keep then pcall(ns.Keep.HookTooltip) end
    Print(db.recipeTip and T("rc_tip_on") or T("rc_tip_off"))
    RefreshOthers()
end

function Recipes.CountChars()
    local n = 0
    for _, list in pairs(Chars()) do
        if type(list) == "table" then for _ in pairs(list) do n = n + 1 end end
    end
    return n
end

function Recipes.Clear()
    local db = DB()
    if not db then return end
    rawset(db, "recipeChars", {})
    rawset(db, "recipeNames", {})
    rawset(db, "recipeMats", {})
    rawset(db, "craftPlans", {})
    Recipes.Touch()
    offset, selected = 0, nil
    Print(T("rc_cleared"))
    if Recipes.Enabled() and tradeOpen then pcall(Recipes.Scan) end
    RefreshOthers()
end

-- Esquecer personagem (Core/Hub): quantas receitas, tirar/devolver, ficar só com o atual.
function Recipes.Count(realm, name)
    local list = Chars()[realm]
    local info = type(list) == "table" and list[name]
    if type(info) ~= "table" or type(info.p) ~= "table" then return 0 end
    local n = 0
    for _, prof in pairs(info.p) do
        if type(prof) == "table" and type(prof.r) == "table" then for _ in pairs(prof.r) do n = n + 1 end end
    end
    return n
end
function Recipes.Take(realm, name)
    local chars = Chars()
    local list = chars[realm]
    local entry = type(list) == "table" and list[name] or nil
    if type(list) == "table" then
        list[name] = nil
        if next(list) == nil then chars[realm] = nil end
    end
    Recipes.Touch()
    return type(entry) == "table" and entry or nil
end
function Recipes.Put(realm, name, entry)
    if type(entry) ~= "table" or type(realm) ~= "string" or type(name) ~= "string" then return end
    local chars = Chars()
    chars[realm] = chars[realm] or {}
    if chars[realm][name] == nil then chars[realm][name] = entry end
    Recipes.Touch()
end
function Recipes.KeepOnly(realm, name)
    local list = Chars()[realm]
    if type(list) ~= "table" then return end
    for other in pairs(list) do if other ~= name then list[other] = nil end end
    Recipes.Touch()
end

---------------------------------------------------------------------------
-- Janela (estilo simples) — dentro da Central ganha o visual em cartões (frame.farolDetail)
---------------------------------------------------------------------------

local LIST_W, SIDE_X, SIDE_W = 470, 488, 272
-- 3.56: na Central (visual novo) a janela ganha o espaço que sobra: "ext" px a mais de largura e "fit" linhas na lista.
local MAX_ROWS = 40
local ext, fit = 0, ROWS
local FILTERS = { { "all", 84 }, { "me", 150 } }
local FILTER_KEY = { all = "rc_f_all", me = "rc_f_me" }
local BOOK = "Interface\\Icons\\INV_Misc_Book_11"

local function Kit() return ns.Hub and ns.Hub.Kit end
local function Fit(fs, text, width, small)
    if ns.Search and ns.Search.Fit then ns.Search.Fit(fs, text, width, small) else fs:SetText(text) end
end

local function CreateRow(frame, i)
    local row = CreateFrame("Button", "FarolRecipesRow" .. i, frame)
    row:SetSize((LIST_W + ext) - 22, ROW_H - 2)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(20, 20); row.icon:SetPoint("LEFT", 4, 0)
    local function Fs(template, x, w, justify)
        local fs = row:CreateFontString(nil, "OVERLAY", template)
        fs:SetPoint("LEFT", row, "LEFT", x, 0); fs:SetWidth(w); fs:SetJustifyH(justify or "LEFT")
        if fs.SetWordWrap then fs:SetWordWrap(false) end
        return fs
    end
    row.name = Fs("GameFontHighlight", 30, 240)
    row.who = ns.Dim(Fs("GameFontHighlightSmall", 276, 170, "RIGHT"))
    row:SetScript("OnEnter", function(self)
        local e = self.e
        if not (e and GameTooltip) then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if not (e.item > 0 and GameTooltip.SetItemByID and pcall(GameTooltip.SetItemByID, GameTooltip, e.item)) then
            GameTooltip:AddLine(e.n, 1, 1, 1)
        end
        GameTooltip:AddLine(e.prof, 0.75, 0.75, 0.75)
        GameTooltip:AddLine(string.format(T("rc_craft"), table.concat(e.who, ", ")), 1, 0.84, 0.35, true)
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    -- 3.58: clicar escolhe a receita (materiais ao lado); clicar de novo volta aos personagens
    row:SetScript("OnClick", function(self)
        if not self.e then return end
        selected = selected ~= self.e.id and self.e.id or nil
        pcall(RefreshWindow)
    end)
    row:EnableMouseWheel(true)
    row:SetScript("OnMouseWheel", function(_, delta) Recipes.Scroll(-(tonumber(delta) or 0) * 3) end)
    return row
end

-- 3.58: linha de material (nome à esquerda, "tem / precisa" à direita; o mouse mostra onde está)
local function CreateMatRow(frame, i)
    local row = CreateFrame("Button", "FarolRecipesMat" .. i, frame)
    row:SetSize(SIDE_W - 24, 20)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.name:SetPoint("LEFT", 0, 0); row.name:SetWidth(SIDE_W - 130); row.name:SetJustifyH("LEFT")
    row.count = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.count:SetPoint("RIGHT", 0, 0); row.count:SetWidth(100); row.count:SetJustifyH("RIGHT")
    for _, fs in ipairs({ row.name, row.count }) do if fs.SetWordWrap then fs:SetWordWrap(false) end end
    row:SetScript("OnEnter", function(self)
        local m = self.m
        if not (m and GameTooltip) then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if not (GameTooltip.SetItemByID and pcall(GameTooltip.SetItemByID, GameTooltip, m.i)) then
            GameTooltip:AddLine(m.name, 1, 1, 1)
        end
        local parts = m.r and ns.Where and ns.Where.Parts and ns.Where.Parts(m.r, 4)
        GameTooltip:AddLine(parts and parts ~= "" and parts or T("rc_mat_none"), 1, 0.84, 0.35, true)
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    return row
end

local function CreateWindow()
    local frame = CreateFrame("Frame", "FarolRecipes", UIParent, ns.backdropTemplate)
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
    local box = CreateFrame("EditBox", "FarolRecipesSearch", frame, "InputBoxTemplate")
    box:SetSize(150, 22)
    box:SetAutoFocus(false)
    box:SetMaxLetters(60)
    box:SetScript("OnTextChanged", function(self)
        local text = self:GetText() or ""
        if text ~= query then query = text; offset = 0; pcall(RefreshWindow) end
    end)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    frame.search = box
    ns.Placeholder(box, "rc_search")
    frame.filters = {}
    for i, f in ipairs(FILTERS) do
        local b = CreateFrame("Button", "FarolRecipesFilter" .. i, frame, "UIPanelButtonTemplate")
        b:SetSize(f[2], 22)
        b.key = f[1]
        b:SetScript("OnClick", function(self) filter = self.key; offset = 0; pcall(RefreshWindow) end)
        frame.filters[i] = b
    end
    frame.rows = {}
    for i = 1, MAX_ROWS do frame.rows[i] = CreateRow(frame, i) end
    frame.offText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.offText:SetJustifyH("LEFT"); frame.offText:SetJustifyV("TOP")
    frame.toggle = CreateFrame("Button", "FarolRecipesToggle", frame, "UIPanelButtonTemplate")
    frame.toggle:SetSize(170, 22)
    frame.toggle:SetScript("OnClick", function() Recipes.SetEnabled(not Recipes.Enabled()) end)
    frame.clear = CreateFrame("Button", "FarolRecipesClear", frame, "UIPanelButtonTemplate")
    frame.clear:SetSize(170, 22)
    frame.clear:SetScript("OnClick", function(self)
        if ns.ConfirmClick then ns.ConfirmClick(self, Recipes.CountChars(), "rc_clear_ask", Recipes.Clear) else Recipes.Clear() end
    end)
    local check = CreateFrame("CheckButton", "FarolRecipesTip", frame, "UICheckButtonTemplate")
    check:SetSize(24, 24)
    check.label = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    check.label:SetPoint("TOPLEFT", check, "TOPRIGHT", 2, -5)
    check.label:SetWidth(SIDE_W - 56); check.label:SetJustifyH("LEFT")
    check:SetScript("OnClick", function(self) Recipes.SetTip(self:GetChecked() and true or false) end)
    frame.tip = check
    -- 3.58: materiais da receita escolhida
    frame.mats = {}
    for i = 1, MAX_MATS do frame.mats[i] = CreateMatRow(frame, i) end
    local function Btn(name, w, text, fn)
        local b = CreateFrame("Button", name, frame, "UIPanelButtonTemplate")
        b:SetSize(w, 22); b:SetText(text); b:SetScript("OnClick", fn)
        return b
    end
    frame.less = Btn("FarolRecipesLess", 26, "-", function()
        local n = selected and Recipes.Plan(selected)
        if n then Recipes.SetPlan(selected, n - 1) end
        pcall(RefreshWindow)
    end)
    frame.more = Btn("FarolRecipesMore", 26, "+", function()
        if selected then Recipes.SetPlan(selected, math.min(MAX_PLAN_N, (Recipes.Plan(selected) or 1) + 1)) end
        pcall(RefreshWindow)
    end)
    frame.toFarm = Btn("FarolRecipesFarm", 160, "", function()
        if selected then Recipes.MakeFarm(selected, Recipes.Plan(selected) or 1) end
        pcall(RefreshWindow)
    end)
    frame.back = Btn("FarolRecipesBack", 80, "", function() selected = nil; pcall(RefreshWindow) end)
    frame.farolDetail = function(on) frame.farolInHub = on and true or false; pcall(RefreshWindow) end
    frame.farolDetailSize = { 770, 530 }
    frame:SetScript("OnShow", function() pcall(RefreshWindow) end)
    frame:Hide()
    tinsert(UISpecialFrames, "FarolRecipes")
    ns.MakeToplevel(frame)
    return frame
end

-- A caixa de busca não entra aqui (3.53.1): no jogo, esconder uma caixa de texto tira o foco dela, e a cada letra
-- digitada o jogador tinha de clicar de novo na caixa. Ela só some com o registro desligado.
local function HideAll(frame)
    for _, row in ipairs(frame.rows) do row:Hide() end
    for _, b in ipairs(frame.filters) do b:Hide() end
    frame.offText:Hide(); frame.toggle:Hide(); frame.clear:Hide(); frame.tip:Hide()
    for _, row in ipairs(frame.mats) do row:Hide() end
    frame.less:Hide(); frame.more:Hide(); frame.toFarm:Hide(); frame.back:Hide()
    local K = Kit()
    if K then K.ShowPanels(frame, false) end
end

local function ShowRow(row, e)
    row.e = e
    row.icon:SetTexture(e.item > 0 and ns.ItemIcon and ns.ItemIcon(e.item) or BOOK)
    Fit(row.name, e.n, 240)
    if e.me and ns.C then row.name:SetText(ns.C.warn .. row.name:GetText() .. "|r") end
    Fit(row.who, WhoText(e.who), 170, true)
    if e.id == selected then row:LockHighlight() else row:UnlockHighlight() end
    row:Show()
end

local CHAR_KEYS = { "chars", "opts", "text:charsMore", "text:charsNote", "text:tipHint" }
for i = 1, SEEN_ROWS do CHAR_KEYS[#CHAR_KEYS + 1] = "text:char" .. i; CHAR_KEYS[#CHAR_KEYS + 1] = "text:char" .. i .. "p" end
local MAT_KEYS = { "mats", "text:matWant", "text:matN", "text:matPlan", "text:matHead1", "text:matHead2", "text:matSum",
    "text:matNote" }
local function HideKeys(frame, keys)
    for _, key in ipairs(keys) do
        local p = frame.farolPanels and frame.farolPanels[key]
        if p then for _, part in ipairs(p.parts) do part:Hide() end end
    end
end

-- 3.58: materiais da receita escolhida, no lugar de Personagens e Opções
-- números grandes ficam curtos na coluna estreita: 12345 = "12k", 2500000 = "2.5M"
local function Num(n)
    if n >= 1000000 then return string.format("%.1fM", math.floor(n / 100000) / 10) end
    if n >= 10000 then return math.floor(n / 1000) .. "k" end
    return tostring(n)
end

local function ShowMats(frame, K, e, top, height)
    local sx, inner = SIDE_X + ext, SIDE_W - 24
    local texts = {}
    for _, key in ipairs(MAT_KEYS) do if key ~= "mats" then texts[#texts + 1] = key end end
    HideKeys(frame, texts)
    local n = Recipes.Plan(e.id)
    local want = n or 1
    local need, can, missing = Recipes.Need(e.id, want)
    local p = K.Panel(frame, "mats", sx, top, SIDE_W, height)
    p.sub:SetText(need and string.format(T("rc_makes"), can) or "")
    local subW = tonumber(p.sub:GetStringWidth()) or 90
    if subW ~= subW or subW > 120 then subW = 120 end
    Fit(p.title, e.n, inner - subW - 12)
    frame.back:SetText(T("rc_back"))
    frame.back:ClearAllPoints(); frame.back:SetPoint("TOPLEFT", sx + SIDE_W - 92, top - height + 34); frame.back:Show()
    if not need then
        local sum = K.Text(frame, "matSum", "GameFontHighlight", sx + 12, top - 40, inner)
        if sum.SetWordWrap then sum:SetWordWrap(true) end
        sum:SetText(T("rc_no_mats"))
        return
    end
    K.Text(frame, "matWant", "GameFontHighlight", sx + 12, top - 38, inner - 96):SetText(T("rc_want"))
    frame.less:ClearAllPoints(); frame.less:SetPoint("TOPLEFT", sx + SIDE_W - 104, top - 34); frame.less:Show()
    K.Text(frame, "matN", "GameFontHighlight", sx + SIDE_W - 78, top - 38, 40, "CENTER"):SetText(tostring(want))
    frame.more:ClearAllPoints(); frame.more:SetPoint("TOPLEFT", sx + SIDE_W - 38, top - 34); frame.more:Show()
    ns.Dim(K.Text(frame, "matPlan", "GameFontHighlightSmall", sx + 12, top - 62, inner)):SetText(T(n and "rc_plan_on" or "rc_plan_off"))
    K.Text(frame, "matHead1", "GameFontNormalSmall", sx + 12, top - 84, inner - 90):SetText(T("rc_col_mat"))
    K.Text(frame, "matHead2", "GameFontNormalSmall", sx + SIDE_W - 102, top - 84, 90, "RIGHT"):SetText(T("rc_col_have"))
    for i, row in ipairs(frame.mats) do
        local m = need[i]
        row:ClearAllPoints(); row:SetPoint("TOPLEFT", sx + 12, top - 98 - (i - 1) * 22)
        if m then
            row.m = m
            Fit(row.name, m.name, SIDE_W - 130)
            ns.Hub.Kit.Link(row, row.name, "item", m.i) -- 3.86
            local color = ns.C and (m.have >= m.need and ns.C.good or ns.C.bad) or ""
            row.count:SetText(color .. Num(m.have) .. "|r / " .. Num(m.need))
            row:Show()
        else
            row.m = nil
        end
    end
    local y = top - 98 - #need * 22 - 10
    local sum = K.Text(frame, "matSum", "GameFontHighlight", sx + 12, y, inner)
    if missing > 0 then
        sum:SetText(string.format(ns.TN("rc_missing", missing), missing, want))
        frame.toFarm:SetText(T("rc_to_farm"))
        frame.toFarm:ClearAllPoints(); frame.toFarm:SetPoint("TOPLEFT", sx + 12, y - 30); frame.toFarm:Show()
        if K.Skin and frame.farolInHub then K.Skin(frame.toFarm, "primary") end
    else
        sum:SetText(string.format(T("rc_all_set"), want))
    end
    local note = ns.Dim(K.Text(frame, "matNote", "GameFontHighlightSmall", sx + 12, top - height + 74, inner))
    if note.SetWordWrap then note:SetWordWrap(true) end
    note:SetText(T("rc_mats_note"))
end

function Recipes.Scroll(step)
    offset = math.max(0, math.min(offset + (step or 0), math.max(0, lastLines - fit)))
    pcall(RefreshWindow)
end

RefreshWindow = function()
    if not window or not window:IsShown() then return end
    local frame = window
    local K = Kit()
    frame.title:SetText(T("rc_title"))
    if frame.farolInHub then frame.title:Hide() else frame.title:Show() end
    frame.toggle:SetText(Recipes.Enabled() and T("rc_turn_off") or T("rc_turn_on"))
    if not frame.clear.farolAsk then frame.clear:SetText(T("rc_clear")) end
    HideAll(frame)
    local top = frame.farolInHub and -10 or -44
    if not Recipes.Enabled() or not K then
        frame.search:Hide()
        frame.offText:ClearAllPoints(); frame.offText:SetPoint("TOPLEFT", 30, top - 40); frame.offText:SetWidth(700)
        frame.offText:SetText(T("rc_off_text")); frame.offText:Show()
        if K then
            local p = K.Panel(frame, "off", 10, top, 750, 150)
            for _, part in ipairs(p.parts) do part:Show() end
            p.title:SetText(T("rc_off_title")); p.sub:SetText("")
        end
        frame.toggle:ClearAllPoints(); frame.toggle:SetPoint("TOPLEFT", 30, top - 110); frame.toggle:Show()
        if K and K.Skin then K.Skin(frame.toggle, frame.farolInHub and "primary" or nil) end
        return
    end
    K.ShowPanels(frame, true)
    local W, H = 770, 530
    if frame.farolInHub then W, H = K.Area(frame, 770, 530) end
    ext = W - 770
    fit = frame.farolInHub and math.max(ROWS, math.min(MAX_ROWS, math.floor((H - 126) / ROW_H))) or ROWS
    for _, row in ipairs(frame.rows) do
        row:SetWidth(LIST_W + ext - 22)
        row.name:SetWidth(240 + ext)
        row.who:ClearAllPoints(); row.who:SetPoint("LEFT", row, "LEFT", 276 + ext, 0)
    end
    local off = frame.farolPanels and frame.farolPanels.off
    if off then for _, part in ipairs(off.parts) do part:Hide() end end
    -- Lista de receitas
    local all = Recipes.List("all", "")
    local list = K.Panel(frame, "list", 10, top, (LIST_W + ext), frame.farolInHub and (H - 30) or 500)
    list.title:SetText(T("rc_title"))
    list.sub:SetText(#all > 0 and string.format(ns.TN("rc_head", #all), #all) or T("rc_sub"))
    frame.search:ClearAllPoints(); frame.search:SetPoint("TOPLEFT", 30, top - 36); frame.search:Show()
    ns.UpdatePlaceholder(frame.search)
    local x = 186
    for _, b in ipairs(frame.filters) do
        b:SetText(T(FILTER_KEY[b.key]))
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", x, top - 36); b:Show()
        x = x + b:GetWidth() + 4
        if b.key == filter then b:LockHighlight() else b:UnlockHighlight() end
    end
    local shown = Recipes.List(filter, query)
    lastLines = #shown
    offset = math.max(0, math.min(offset, math.max(0, #shown - fit)))
    for i, row in ipairs(frame.rows) do
        local e = i <= fit and shown[offset + i]
        row:ClearAllPoints(); row:SetPoint("TOPLEFT", 24, top - 66 - (i - 1) * ROW_H)
        if e then ShowRow(row, e) end
    end
    local foot = ns.Dim(K.Text(frame, "foot", "GameFontHighlightSmall", 24, top - 66 - fit * ROW_H - 8, (LIST_W + ext) - 28))
    local clean = Clean(query, 60)
    if #all == 0 then
        foot:SetText(T("rc_none"))
    elseif #shown == 0 then
        Fit(foot, string.format(T("rc_none_filter"), clean), (LIST_W + ext) - 28, true)
    elseif clean ~= "" then
        Fit(foot, string.format(ns.TN("rc_count", #shown), #shown, clean), (LIST_W + ext) - 28, true)
    else
        foot:SetText(T("rc_hover2"))
    end
    -- 3.58: receita escolhida = materiais no lugar de Personagens e Opções
    local pick
    if selected then for _, e in ipairs(all) do if e.id == selected then pick = e break end end end
    if not pick then selected = nil end
    if pick then
        HideKeys(frame, CHAR_KEYS)
        ShowMats(frame, K, pick, top, frame.farolInHub and (H - 30) or 500)
        if frame.farolInHub then frame.clear:Hide(); frame.toggle:Hide() end
        return
    end
    HideKeys(frame, MAT_KEYS)
    -- Personagens: profissões e perícia
    local chars = RealmChars()
    local side = K.Panel(frame, "chars", (SIDE_X + ext), top, SIDE_W, 280)
    side.title:SetText(T("rc_chars_title")); side.sub:SetText(T("rc_chars_sub"))
    local inner = SIDE_W - 24
    for i = 1, SEEN_ROWS do
        local c = chars[i]
        local y = top - 34 - (i - 1) * 36
        local name = K.Text(frame, "char" .. i, "GameFontHighlight", (SIDE_X + ext) + 12, y, inner)
        local profs = ns.Dim(K.Text(frame, "char" .. i .. "p", "GameFontHighlightSmall", (SIDE_X + ext) + 12, y - 16, inner))
        if c then
            local label = c.me and string.format(T("rc_you"), c.name) or c.name
            Fit(name, label, inner)
            if c.me and ns.C then name:SetText(ns.C.warn .. name:GetText() .. "|r") end
            local line = ProfLine(c.info)
            Fit(profs, line ~= "" and line or T("rc_no_prof"), inner, true)
        else
            name:SetText(""); profs:SetText("")
        end
    end
    local more = ns.Dim(K.Text(frame, "charsMore", "GameFontHighlightSmall", (SIDE_X + ext) + 12, top - 34 - SEEN_ROWS * 36, inner))
    more:SetText(#chars > SEEN_ROWS and string.format(ns.TN("rc_more", #chars - SEEN_ROWS), #chars - SEEN_ROWS) or "")
    local note = ns.Dim(K.Text(frame, "charsNote", "GameFontHighlightSmall", (SIDE_X + ext) + 12, top - 34 - SEEN_ROWS * 36 - 16, inner))
    if note.SetWordWrap then note:SetWordWrap(true) end
    note:SetText(T("rc_note"))
    -- Opções
    local opts = K.Panel(frame, "opts", (SIDE_X + ext), top - 288, SIDE_W, 212)
    opts.title:SetText(T("rc_opts_title")); opts.sub:SetText("")
    frame.tip:ClearAllPoints(); frame.tip:SetPoint("TOPLEFT", (SIDE_X + ext) + 10, top - 322)
    frame.tip.label:SetText(T("rc_tip_opt")); frame.tip:SetChecked(TipOn()); frame.tip:Show()
    local hint = ns.Dim(K.Text(frame, "tipHint", "GameFontHighlightSmall", (SIDE_X + ext) + 40, top - 348, SIDE_W - 52))
    if hint.SetWordWrap then hint:SetWordWrap(true) end
    hint:SetText(T("rc_tip_hint"))
    frame.clear:ClearAllPoints(); frame.clear:SetPoint("TOPLEFT", (SIDE_X + ext) + 14, top - 424); frame.clear:Show()
    -- 3.47: na Central, "Registro" e apagar ficam no cabeçalho da seção (Hub.UpdateHead usa este frame.clear)
    if frame.farolInHub then
        frame.clear:Hide(); frame.toggle:Hide()
    else
        frame.toggle:ClearAllPoints(); frame.toggle:SetPoint("TOPLEFT", (SIDE_X + ext) + 14, top - 450); frame.toggle:Show()
    end
end

function Recipes.ToggleWindow()
    window = window or CreateWindow()
    if window:IsShown() then window:Hide() else window:Show() end
end

function Recipes.Open()
    window = window or CreateWindow()
    if not window:IsShown() then window:Show() else pcall(RefreshWindow) end
end

-- Abre a janela já com uma busca (Busca da Central).
function Recipes.Show(text)
    Recipes.Open()
    local box = window and window.search
    if box then
        box:SetText(type(text) == "string" and text or "")
        query = box:GetText() or ""; offset = 0
        pcall(RefreshWindow)
    end
end

---------------------------------------------------------------------------
-- Comando: /farol receitas [lista | ligar | desligar | tooltip | limpar | texto]
---------------------------------------------------------------------------

local WORDS = {
    ligar = "on", on = "on", desligar = "off", off = "off",
    limpar = "clear", apagar = "clear", clear = "clear",
    tooltip = "tip", dica = "tip", tip = "tip",
    lista = "list", list = "list", resumo = "list",
}
local SWITCH = { on = true, ligar = true, sim = true, off = false, desligar = false, nao = false }

function Recipes.HandleCommand(rest)
    rest = ns.Trim(rest or "")
    if #rest > 200 then Print(T("rc_usage")) return end
    local word, tail = string.match(rest, "^(%a*)%s*(.-)$")
    local action = WORDS[string.lower(word or "")]
    if rest == "" then
        Recipes.ToggleWindow()
    elseif action == "on" and tail == "" then
        Recipes.SetEnabled(true)
    elseif action == "off" and tail == "" then
        Recipes.SetEnabled(false)
    elseif action == "clear" and tail == "" then
        Recipes.Clear()
    elseif action == "tip" then
        local value = SWITCH[string.lower(tail)]
        if tail == "" then value = not TipOn() end
        if value == nil then Print(T("rc_usage")) else Recipes.SetTip(value) end
    elseif action == "list" and tail == "" then
        if not Recipes.Enabled() then Print(T("rc_off_hint")) return end
        local rows = RealmChars()
        if #rows == 0 then Print(T("rc_chat_none")) return end
        Print(T("rc_chat_head"))
        for i = 1, math.min(CHAT_MAX, #rows) do
            Print(string.format(T("rc_chat_line"), rows[i].name, ProfLine(rows[i].info)))
        end
        if #rows > CHAT_MAX then Print(string.format(T("rc_chat_more"), #rows - CHAT_MAX)) end
    else
        -- texto: quem sabe fazer
        if not Recipes.Enabled() then Print(T("rc_off_hint")) return end
        local text = Clean(rest, 60)
        if text == "" then Print(T("rc_usage")) return end
        local found = Recipes.List("all", text)
        if #found == 0 then Print(string.format(T("rc_chat_nofind"), text)) return end
        for i = 1, math.min(CHAT_MAX, #found) do
            Print(string.format(T("rc_chat_found"), found[i].n, table.concat(found[i].who, ", ")))
        end
        if #found > CHAT_MAX then Print(string.format(T("rc_chat_more"), #found - CHAT_MAX)) end
    end
end

---------------------------------------------------------------------------
-- Eventos: só com a janela da profissão aberta pelo jogador
---------------------------------------------------------------------------

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE",
                         "TRADE_SKILL_DATA_SOURCE_CHANGED", "NEW_RECIPE_LEARNED", "TRADE_SKILL_CLOSE" }) do
    pcall(events.RegisterEvent, events, event)
end
local clock, dirty, dirtyAt = 0, false, 0
local Tick -- 3.52: só acorda com uma leitura marcada
local function ReadNow()
    dirty = false
    local ok, saved = pcall(Recipes.Scan)
    if ok and saved then
        if window and window:IsShown() then pcall(RefreshWindow) end
        if ns.Where and ns.Where.Refresh then pcall(ns.Where.Refresh) end
    end
end
events:SetScript("OnEvent", function(_, event)
    if not DB() then return end
    if event == "TRADE_SKILL_SHOW" then
        tradeOpen = true
        if Recipes.Enabled() then dirty, dirtyAt = true, clock; ns.Wake(events, Tick, "Recipes") end
    elseif event == "TRADE_SKILL_CLOSE" then
        if dirty and Recipes.Enabled() then ReadNow() end
        tradeOpen, dirty = false, false
    elseif event == "PLAYER_ENTERING_WORLD" then
        if TipOn() and ns.Keep then pcall(ns.Keep.HookTooltip) end
    elseif tradeOpen and Recipes.Enabled() then
        -- a lista mudou (carregou, aprendeu uma receita, trocou de profissão): lê um pouco depois do último aviso
        dirty, dirtyAt = true, clock
        ns.Wake(events, Tick, "Recipes")
    end
end)
Tick = function(_, elapsed)
    clock = clock + (tonumber(elapsed) or 0)
    if dirty and clock - dirtyAt >= READ_DELAY then
        if Recipes.Enabled() and tradeOpen then ReadNow() else dirty = false end
    end
    if not dirty then ns.Sleep(events) end
end
