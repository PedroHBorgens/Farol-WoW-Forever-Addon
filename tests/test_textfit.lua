-- Layout das janelas e da Central (3.31.2): nenhum texto da interface cortado, saindo do quadro/cartão/janela,
-- botão pequeno para o texto ou sobreposição — em português e em inglês, com dados cheios e com tudo vazio.
-- Window and hub layout: no interface text clipped or leaving its panel, in PT and EN, full and empty.
-- Nomes digitados pelo jogador (de propósito compridos aqui) podem terminar com "..." e ficam de fora.
local LC = require("layout_check")

local LONG = { "comprido", "compr", "Longo", "Alternativo", "Porto Antigo", "Excepcional", "Item Com Um Nome", "Alquimia para o nível alto", "Fabricar: ", "Craft: " }
-- 3.74: Sua barra: lista (vazia, 1, 2 e 3 colunas), adicionar (todos os grupos, cheio e completo), todos os itens
local function myBar(H, check, tag)
    local MB, db = H.ns.MyBar, H.ns.GetDB()
    local before = {}
    for k in pairs(db.items) do before[k] = db.items[k] end
    for _, n in ipairs({ 0, 7, 15, 31 }) do
        for i, key in ipairs(H.ns.ITEM_ORDER) do db.items[key] = i <= n end
        MB.SetView("mine"); check(H, "FarolOptions", "my bar " .. n .. tag)
        if n == 31 then MB.Remove("tasks"); check(H, "FarolOptions", "my bar removed" .. tag); MB.Undo() end
        for g = 1, #H.ns.ITEM_GROUPS do
            MB.SetView("add"); MB.group = g; H.ns.RefreshOptions(); check(H, "FarolOptions", "my bar add " .. g .. " " .. n .. tag)
        end
        MB.SetView("all"); check(H, "FarolOptions", "my bar all " .. n .. tag)
    end
    for k, v in pairs(before) do db.items[k] = v end
    MB.SetView("mine")
end

-- 3.75: Seus avisos: lista (vazia, poucos, todos), adicionar (todos os grupos) e a tela de sempre
local function myWarn(H, check, tag)
    local MW, w = H.ns.MyWarn, H.ns.GetDB().warnings
    local keys, before = {}, {}
    for _, group in ipairs(MW.GROUPS) do for _, key in ipairs(group[2]) do keys[#keys + 1] = key; before[key] = w[key] end end
    for _, n in ipairs({ 0, 4, 10, 17, -7 }) do -- -7 = os 7 últimos (textos compridos e pausas em 1 coluna)
        for i, key in ipairs(keys) do w[key] = n >= 0 and i <= n or n < 0 and i > #keys + n end
        MW.SetView("mine"); check(H, "FarolOptions", "my warnings " .. n .. tag)
        if n == 17 then MW.Remove("questReady"); check(H, "FarolOptions", "my warnings removed" .. tag)
            MW.SetView("add"); check(H, "FarolOptions", "my warnings removed add" .. tag)
            MW.SetView("all"); check(H, "FarolOptions", "my warnings removed all" .. tag); MW.Undo() end
        for g = 1, #MW.GROUPS do
            MW.SetView("add"); MW.group = g; H.ns.Warnings.RefreshControls(); check(H, "FarolOptions", "my warnings add " .. g .. " " .. n .. tag)
        end
        MW.SetView("all"); check(H, "FarolOptions", "my warnings all " .. n .. tag)
    end
    for k, v in pairs(before) do w[k] = v end
    MW.SetView("mine")
end

-- 3.77: Geral por assunto (cada um), com o perfil do personagem e o "Esquecer" pedindo confirmação
local function subjects(H, check, tag) -- 3.79: página Funções, um assunto de cada vez
    for g = 1, #H.ns.Start.GROUPS do H.ns.Start.SetSubject(g); check(H, "FarolHub", "features " .. g .. tag) end
    H.ns.Start.SetSubject(1)
end

local function mySet(H, check, tag)
    local MS = H.ns.MySet
    local set = H.env.FarolOptions.detailControls
    for g = 1, #MS.GROUPS do MS.SetGroup(g); check(H, "FarolOptions", "general " .. g .. tag) end
    H:click(set.pflChar); H:click(set.forget); check(H, "FarolOptions", "general data asking" .. tag)
    H:click(set.pflAccount); MS.SetGroup(1)
end

local function Real(list)
    local out = {}
    for _, p in ipairs(list) do
        local user = false
        for _, word in ipairs(LONG) do if string.find(p, word, 1, true) then user = true end end
        if not user then out[#out + 1] = p end
    end
    return out
end

-- 3.35: lutas no formato do medidor de dano do jogo (nomes compridos de propósito: monstro, jogador, habilidade).
local function Fights(H)
    local ME = "Player-1-0000AAAA"
    H.spells[1759] = { "Golpe Rápido", 1 }; H.spells[6603] = { "Ataque corpo a corpo", 1 }; H.spells[1752] = { "Estocada", 1 }
    H.spells[9001] = { "Chuva Venenosa", 1 }
    H.env.FarolDB.combatLog = true
    H.ns.Combat.Baseline()
    for id = 1, 12 do
        local m = H.meter
        local pvp = id % 4 == 0
        local enemy = pvp and { name = "Jogadora Alternativo Longo", sourceGUID = "Player-2-0000BBBB", totalAmount = 123456, classFilename = "MAGE" }
            or { name = "Guerreiro do Pântano Antigo de nome comprido", sourceGUID = "Creature-0-1-" .. id, totalAmount = 987654 }
        m.sessions[#m.sessions + 1] = { sessionID = id, name = enemy.name, durationSeconds = 30 * id }
        m.by[id] = {
            [0] = { combatSources = { { name = "Oxis", isLocalPlayer = true, sourceGUID = ME, totalAmount = 987654, classFilename = "ROGUE" },
                { name = "Tobin Alternativo Longo", sourceGUID = "Player-3-1", totalAmount = 54321, classFilename = "PRIEST" } } },
            [2] = { combatSources = { { isLocalPlayer = true, sourceGUID = ME, totalAmount = 12345 } } },
            [7] = { combatSources = { { name = "Oxis", isLocalPlayer = true, sourceGUID = ME, totalAmount = 123456 } } },
            [10] = { combatSources = { enemy, { name = "Lacaio", sourceGUID = "Creature-0-9", totalAmount = 5000 },
                { name = "Lacaio Dois", sourceGUID = "Creature-0-8", totalAmount = 4000 } } },
        }
        m.src[id] = {
            [0] = { [ME] = { combatSpells = { { spellID = 1759, totalAmount = 500000 }, { spellID = 6603, totalAmount = 300000 },
                { spellID = 1752, totalAmount = 150000 }, { spellID = 9001, totalAmount = 37654 } } } },
            [7] = { [ME] = { combatSpells = { { spellID = 9001, totalAmount = 100000, isAvoidable = true, isDeadly = true,
                combatSpellDetails = { { unitName = enemy.name, amount = 100000, isMob = not pvp } } },
                { spellID = 6603, totalAmount = 23456, combatSpellDetails = { { unitName = "Lacaio", amount = 20000, isMob = true },
                { unitName = "Lacaio Dois", amount = 3456, isMob = true } } } } } },
        }
        H:event("PLAYER_REGEN_DISABLED"); H:event("UNIT_COMBAT", "target", "WOUND", "CRITICAL", 150, 1)
        if pvp then H:event("DUEL_FINISHED") end
        H:event("PLAYER_REGEN_ENABLED"); H.now = H.now + 1; H:update(1)
    end
end

-- 3.38: 90 dias de linha do tempo com os maiores valores (nível novo a cada 3 dias, dias sem jogar, um dia só de gastos).
local function TimelineData(H)
    local db = H.env.FarolDB
    db.timeline, db.sources = true, true
    local list = {}
    for i = 89, 0, -1 do
        if i % 11 ~= 5 then
            local t = os.time() - i * 86400
            list[#list + 1] = { d = tonumber(os.date("%Y%m%d", t)), g = 2147483647, qg = 99999999 + i, lg = 88888888, sg = i == 40 and -999999999 or 7777777,
                og = -12345678, x = 9876543, n = 120, r = 9, u = i % 3 == 0 and 1 or 0, v = i % 3 == 0 and (60 - math.floor(i / 3)) or nil, p = 86400 }
        end
    end
    db.timelineDays = list
end

-- 3.39: onde está o item com vários personagens (nomes compridos), números grandes e itens de nome comprido.
local function WhereData(H)
    local db = H.ns.GetDB()
    db.itemWhereTip = true
    H.items[7201] = { "Tecido de lã", 1, 10 }; H.items[7202] = { "Rolo de tecido de lã pesado", 1, 40 }
    H.items[7203] = { "Capa de lã reforçada do caçador", 3, 500 }
    H.items[7204] = { "Item Com Um Nome Bem Comprido Demais Aqui", 4, 500 }
    H.bagItems[2] = { [1] = { 7201, 999 }, [2] = { 7204, 1 } }
    H.equipped = { [15] = 7203 }
    local _, realm = H.ns.CurrentCharacter()
    local chars = rawget(db, "whereChars")
    chars[realm] = chars[realm] or {}
    local now = os.time()
    chars[realm]["Personagem Alternativo Longo"] = { t = now - 86400, kt = now - 86400, b = { [7201] = 999999 }, k = { [7202] = 999999, [7201] = 999999 }, e = { [7203] = 1 } }
    chars[realm]["Mira"] = { t = now - 86400, kt = now - 86400, b = {}, k = { [7201] = 20 }, e = {} }
    for i, n in ipairs({ "Tor", "Lena", "Bram", "Ivo", "Zara" }) do chars[realm][n] = { t = now - i * 40 * 86400, b = { [7201] = i }, k = {}, e = {} } end
end

-- 3.41: reputações com muitas facções, nomes compridos, números grandes, grupos fechados e 14 dias de ganhos.
local function RepFactions(H)
    local list = { { name = "Grupo", header = true }, { name = "Fechado", header = true, collapsed = true }, { name = "Outro", header = true, collapsed = true } }
    local names = { "Irmandade dos Guardiões do Vale Esquecido do Norte", "Mercadores do Porto", "Ordem Antiga", "Os Esquecidos",
        "Bandidos da Costa", "Liga dos Exploradores", "Círculo Verde", "Vigias da Fronteira" }
    for i = 1, 20 do
        local lv = (i % 8) + 1
        list[#list + 1] = { name = names[(i - 1) % #names + 1] .. (i > 8 and (" " .. i) or ""), reaction = lv, min = 0,
            max = i == 3 and 999999 or 21000, value = i == 3 and 999998 or 20999, id = 100 + i }
    end
    H.factions = list
end
local function RepData(H)
    local db = H.ns.GetDB()
    db.repLog, db.repWarn, db.repTip = true, true, true
    RepFactions(H)
    local d = {}
    for i = 13, 0, -1 do
        local f = {}
        for id = 101, 120 do f[id] = { s = 0, e = (id == 101 and 99999 or 1) * (14 - i) } end
        d[#d + 1] = { k = tonumber(os.date("%Y%m%d", os.time() - i * 86400)), f = f }
    end
    H.env.FarolCharDB.rep = { d = d }
end

-- 3.42: correio com vários personagens (nomes compridos), ouro grande, muitos itens, cartas expirando e expiradas.
local function MailData(H)
    local db = H.ns.GetDB()
    db.mailLog, db.mailWarn = true, true
    H.items[7301] = { "Item Com Um Nome Bem Comprido Demais Para a Linha", 4, 1 }
    local _, realm = H.ns.CurrentCharacter()
    local chars = rawget(db, "mailChars")
    chars[realm] = chars[realm] or {}
    local now = os.time()
    local function many(n)
        local l = {}
        for i = 1, n do
            local items = {}
            for id = 1, 16 do items[7300 + id] = 999999 end
            l[i] = { x = now + (i - 3) * 43200, g = i % 2 == 0 and 99999999999 or nil, i = i % 3 ~= 0 and items or {} }
            if not l[i].g and i % 3 == 0 then l[i].g = 1 end
        end
        return l
    end
    chars[realm]["Personagem Alternativo Longo"] = { t = now - 86400, n = 99999, l = many(60) }
    chars[realm][(H.ns.CurrentCharacter())] = { t = now, l = many(5) }
    for i, n in ipairs({ "Tor", "Lena", "Bram", "Ivo", "Zara" }) do chars[realm][n] = { t = now - i * 40 * 86400, l = many(i) } end
end

-- 3.43: receitas de vários personagens (nomes compridos), muitas profissões, receitas e nomes compridos.
-- 3.65: checklist da semana com muitos personagens de nome comprido e tarefas de nome comprido (diárias e semanais)
local function ChecklistData(H)
    local db = H.ns.GetDB()
    db.checklist = true
    local _, realm = H.ns.CurrentCharacter()
    local tc = rawget(db, "taskChars")
    tc[realm] = tc[realm] or {}
    local now = os.time()
    for k = 1, 12 do
        local list = {}
        for i = 1, 10 do
            list[i] = { n = "Tarefa Com Um Nome Bem Comprido " .. i, w = i > 5 or nil, d = (i + k) % 2 == 0 and now - 60 or nil }
        end
        tc[realm]["Personagem Comprido Numero " .. k] = { t = now - k, l = list }
    end
    H.ns.Checklist.Touch()
end

-- 3.66: profissões da conta com muitos personagens de nome comprido, profissões de nome comprido e metas.
local function TradesData(H)
    local db = H.ns.GetDB()
    db.tradeLog = true
    local _, realm = H.ns.CurrentCharacter()
    local pc = rawget(db, "profChars")
    pc[realm] = pc[realm] or {}
    local now = os.time()
    for k = 1, 12 do
        pc[realm]["Personagem Comprido Numero " .. k] = { t = now - k * 86400, p = {
            { n = "Profissão Com Um Nome Bem Comprido Mesmo", s = 300, m = 300 }, { n = "Alfaiataria", s = 150, m = 150 },
            { n = "Primeiros Socorros", s = 87, m = 225 } } }
    end
    local g = rawget(db, "profGoals")
    for i = #g, 1, -1 do g[i] = nil end
    g[1] = { r = realm, c = "Personagem Comprido Numero 1", n = "Primeiros Socorros", g = 225, s = 80, p = 7200 }
    g[2] = { r = realm, c = "Personagem Comprido Numero 2", n = "Alfaiataria", g = 225, s = 150, p = 0 }
    H.ns.Trades.Touch()
end

-- 3.68: gastos com números grandes em todas as categorias e períodos (saldo negativo).
local function SpendData(H)
    local db = H.ns.GetDB()
    db.spendLog = true
    local list = rawget(db, "spendDays")
    for i = #list, 1, -1 do list[i] = nil end
    local now = os.time()
    for k = 29, 0, -1 do
        list[#list + 1] = { k = tonumber(os.date("%Y%m%d", now - k * 86400)), g = 12345678, r = 9876543, b = 8765432,
            t = 7654321, f = 654321, m = 54321, a = 98765432, o = 4321 }
    end
    H.ns.Spend.Touch()
end

-- 3.88: Desempenho cheio: muitas travadas em zonas compridas, conexão ruim, muitos addons de nome comprido.
local function PerfData(H)
    H.ns.Perf.SetEnabled(true)
    H.inCombat = nil
    H.env.C_AddOns = H.env.C_AddOns or {}
    H.env.C_AddOns.GetNumAddOns = function() return 60 end
    H.env.C_AddOns.IsAddOnLoaded = function() return true end
    H.env.C_AddOns.GetAddOnInfo = function(i) return i == 1 and "Farol" or "AddonComUmNomeBemCompridoDeVerdadeNumero" .. i end
    H.env.GetAddOnMemoryUsage = function() return 987654 end
    H.env.C_AddOnProfiler = { IsEnabled = function() return true end, GetApplicationMetric = function() return 16 end,
        GetOverallMetric = function() return 5 end, GetAddOnMetric = function() return 0.01 end }
    H.env.GetNetStats = function() return 1, 2, 4321, 4321 end
    H.env.GetRealZoneText = function() return "Uma Zona Com Um Nome Bem Comprido De Verdade" end
    local d = H.ns.Perf.Data()
    for _ = 1, 400 do for _ = 1, 9 do H.ns.Perf.OnFrame(nil, 0.1) end end
    for _ = 1, 50 do H.ns.Perf.OnFrame(nil, 12.5); for _ = 1, 40 do H.ns.Perf.OnFrame(nil, 0.1) end end
    assert(d.total == 50 and #d.hist == 60)
    H.ns.Perf.ReadAddons()
end

local function RecipeData(H)
    local db = H.ns.GetDB()
    db.recipeLog, db.recipeTip = true, true
    local _, realm = H.ns.CurrentCharacter()
    local chars = rawget(db, "recipeChars")
    local names = rawget(db, "recipeNames")
    chars[realm] = chars[realm] or {}
    local now = os.time()
    local function profs(n)
        local p = {}
        for k = 1, n do
            local r = {}
            for id = 1, 40 do r[k * 1000 + id] = 7300 + id end
            p[100 + k] = { n = k == 1 and "Alquimia para o nível alto" or ("Profissão " .. k), s = 999, m = 999, t = now, r = r }
        end
        return p
    end
    for id = 1001, 1040 do names[id] = { n = "Receita Com Um Nome Bem Comprido Demais Para a Linha " .. id, t = now } end
    chars[realm]["Personagem Alternativo Longo"] = { t = now - 86400, p = profs(12) }
    chars[realm][(H.ns.CurrentCharacter())] = { t = now, p = profs(2) }
    for i, n in ipairs({ "Tor", "Lena", "Bram", "Ivo", "Zara" }) do chars[realm][n] = { t = now - i * 86400, p = profs(1) } end
    -- 3.58: materiais (8 por receita, nomes compridos, quantidades grandes), parte deles com os personagens
    local mats, wn = rawget(db, "recipeMats"), rawget(db, "whereNames")
    for id = 1001, 1039 do
        local m = {}
        for k = 1, 8 do m[k] = { i = 7400 + k, q = k == 1 and 1000 or k } end
        mats[id] = { t = now, m = m }
        mats[id + 1000] = { t = now, m = m }
    end
    for k = 1, 8 do wn[7400 + k] = { n = "Material Com Um Nome Muito Comprido Mesmo " .. k, t = now } end
    do
        local wc = rawget(db, "whereChars")
        wc[realm] = wc[realm] or {}
        wc[realm][(H.ns.CurrentCharacter())] = { t = now, b = { [7401] = 99999, [7402] = 3 } }
    end
end

local function Scenario(T, Mock, locale)
    local undo = LC.Install()
    local ok, err = pcall(function()
        local bad = {}
        local function check(H, name, title)
            LC.Check(H, name)
            for _, p in ipairs(Real(LC.Take())) do bad[#bad + 1] = title .. " → " .. p end
            local tabs = H.env.FarolHubTabs -- 3.78: abas das telas irmãs, em toda seção aberta
            if tabs and tabs:IsShown() and H.env.FarolHub:IsShown() then
                LC.Check(H, "FarolHubTabs", { height = 30 })
                for _, p in ipairs(Real(LC.Take())) do bad[#bad + 1] = title .. " (abas) → " .. p end
            end
        end
        local H = Mock.new({ locale = locale })
        H.items[4306] = { "Tecido de Seda", 1, 150 }; H.itemCounts[4306] = 12
        H:login({ hub = false })
        H:slash("menu")
        local set = H.env.FarolOptions.controls
        for _, tab in ipairs({ "bar", "warnings", "general" }) do H:click(set.tabs[tab]); check(H, "FarolOptions", "menu " .. tab) end
        H:slash("menu")
        local function open(cmd, name, setup)
            if setup then setup() end
            H:slash(cmd); check(H, name, name)
            if H.env[name] and H.env[name]:IsShown() then H.env[name]:Hide() end
        end
        open("aparencia", "FarolAppearance")
        open("ordem", "FarolOrder")
        open("alarme", "FarolAlarms", function() H:slash("alarme add 07:30 servidor Raide da guilda com nome comprido"); H:slash("alarme add 21:00") end)
        open("saque", "FarolLoot", function()
            for _ = 1, 6 do H:event("CHAT_MSG_LOOT", "Você recebe saque: |cffffffff|Hitem:4306::::|h[Tecido de Seda de Qualidade Excepcional]|h|rx12.") end end)
        open("meta", "FarolGoals", function()
            H:slash("meta ouro 500"); H:slash("meta nivel 40")
            for id = 1, 10 do H:slash("meta item |cffffffff|Hitem:" .. (7000 + id) .. "::|h[Item Com Um Nome Bem Comprido " .. id .. "]|h|r 40") end end)
        open("tarefa", "FarolTasks", function() for i = 1, 10 do H:slash("tarefa add " .. (i % 2 == 0 and "semanal " or "") .. "Tarefa de nome bem comprido " .. i) end end)
        open("masmorra", "FarolRuns")
        open("notas", "FarolNotes", function() H:slash("notas nova Rota de farm de couro com nome comprido"); H:slash("notas nova Comprar"); H:slash("notas") end)
        open("combate", "FarolCombat") -- desligado
        open("combate", "FarolCombat", function() Fights(H) end)
        open("linha", "FarolTimeline") -- desligada
        open("linha", "FarolTimeline", function() TimelineData(H) end)
        open("linha 90", "FarolTimeline")
        open("linha 60", "FarolTimeline", function() H.env.FarolDB.sources = false end)
        H.env.FarolDB.sources = true
        open("onde", "FarolWhere") -- sempre ligado (3.41.1): só as bolsas deste personagem
        open("onde", "FarolWhere", function() WhereData(H) end)
        H:slash("onde"); local wbox = H.env.FarolWhereSearch
        wbox:SetText("lã"); wbox._scripts.OnTextChanged(wbox, true)
        for i = 1, 16 do local row = H.env["FarolWhereRow" .. i]; if row.r and row.r.id == 7201 then H:click(row) end end
        check(H, "FarolWhere", "where expanded")
        H:click(H.env.FarolWhereFilter4); check(H, "FarolWhere", "where equipped")
        H:click(H.env.FarolWhereClear); check(H, "FarolWhere", "where clear asks")
        wbox:SetText("nada assim"); wbox._scripts.OnTextChanged(wbox, true); check(H, "FarolWhere", "where nothing found")
        wbox:SetText(""); wbox._scripts.OnTextChanged(wbox, true); H.env.FarolWhere:Hide()
        open("reputacoes", "FarolRep") -- desligado
        open("reputacoes", "FarolRep", function() RepData(H) end)
        H:slash("reputacoes")
        H:click(H.env.FarolRepRow3); check(H, "FarolRep", "rep at max-ish selected")
        H:click(H.env.FarolRepRow2); check(H, "FarolRep", "rep long name selected")
        H:click(H.env.FarolRepFilter2); check(H, "FarolRep", "rep rising")
        H:click(H.env.FarolRepFilter3); check(H, "FarolRep", "rep week")
        H:click(H.env.FarolRepClear); check(H, "FarolRep", "rep clear asks")
        H:click(H.env.FarolRepFilter1); H.env.FarolRep:Hide()
        open("correio", "FarolMail") -- desligado
        open("correio", "FarolMail", function() MailData(H) end)
        H:slash("correio")
        H:click(H.env.FarolMailRow2); check(H, "FarolMail", "mail letter opened")
        H:click(H.env.FarolMailFilter2); check(H, "FarolMail", "mail expiring")
        H:click(H.env.FarolMailFilter3); check(H, "FarolMail", "mail this character")
        H:click(H.env.FarolMailClear); check(H, "FarolMail", "mail clear asks")
        H:click(H.env.FarolMailFilter1); H.env.FarolMail:Hide()
        H:slash("onde"); check(H, "FarolWhere", "where with mail"); H.env.FarolWhere:Hide()
        open("compras", "FarolShop") -- desligada (vem com o registro de receitas)
        open("checklist", "FarolChecklist") -- desligado
        open("checklist", "FarolChecklist", function() H:slash("checklist ligar") end) -- ligado, sem tarefas
        open("checklist", "FarolChecklist", function() ChecklistData(H) end)
        H:slash("checklist"); H:click(H.env.FarolChecklistNext); check(H, "FarolChecklist", "checklist next page")
        H:click(H.env.FarolChecklistClear); check(H, "FarolChecklist", "checklist clear asks")
        H.env.FarolChecklist:Hide(); ChecklistData(H)
        open("profissoes", "FarolTrades") -- desligado
        open("profissoes", "FarolTrades", function() H:slash("profissoes ligar") end) -- ligado, só você
        open("profissoes", "FarolTrades", function() TradesData(H) end)
        H:slash("profissoes"); H:click(H.env.FarolTradesClear); check(H, "FarolTrades", "trades clear asks")
        H.env.FarolTrades:Hide(); TradesData(H)
        open("gastos", "FarolSpend") -- desligado
        open("gastos", "FarolSpend", function() H:slash("gastos ligar") end) -- ligado, nada visto
        open("gastos", "FarolSpend", function() SpendData(H) end)
        H:slash("gastos"); H:click(H.env.FarolSpendClear); check(H, "FarolSpend", "spend clear asks")
        H.env.FarolSpend:Hide(); SpendData(H)
        open("desempenho", "FarolPerf") -- 3.88: desligado
        open("desempenho", "FarolPerf", function() H:slash("desempenho ligar") end) -- ligado, nada medido
        open("desempenho", "FarolPerf", function() PerfData(H) end)
        H:slash("desempenho"); H:click(H.env.FarolPerfRestart); check(H, "FarolPerf", "perf restart asks")
        H.env.FarolPerf:Hide()
        -- 3.67: Copiar configurações (exportar; importar com prévia, aplicado com Desfazer, código inválido)
        open("exportar", "FarolShare")
        H:slash("importar"); check(H, "FarolShare", "share import empty")
        local sbox = H.env.FarolShareBox
        sbox:SetText(H.ns.Share.ExportCode() or ""); sbox._scripts.OnTextChanged(sbox, true); check(H, "FarolShare", "share import preview")
        H:click(H.env.FarolShareApply); check(H, "FarolShare", "share applied")
        sbox:SetText("FAROL1:{}!0"); sbox._scripts.OnTextChanged(sbox, true); check(H, "FarolShare", "share invalid")
        sbox:SetText("FAROL9:{}!00000000"); sbox._scripts.OnTextChanged(sbox, true); check(H, "FarolShare", "share newer")
        H.env.FarolShare:Hide()
        open("receitas", "FarolRecipes") -- desligado
        open("receitas", "FarolRecipes", function() RecipeData(H) end)
        H:slash("receitas")
        H:click(H.env.FarolRecipesFilter2); check(H, "FarolRecipes", "recipes this character")
        local rbox = H.env.FarolRecipesSearch
        rbox:SetText("Receita Com Um Nome Bem Comprido"); rbox._scripts.OnTextChanged(rbox, true); check(H, "FarolRecipes", "recipes search")
        rbox:SetText("nada assim mesmo de jeito nenhum"); rbox._scripts.OnTextChanged(rbox, true); check(H, "FarolRecipes", "recipes nothing found")
        rbox:SetText(""); rbox._scripts.OnTextChanged(rbox, true)
        -- 3.58: materiais da receita escolhida (falta muito; acompanhada; sem materiais anotados)
        H:click(H.env.FarolRecipesRow1); check(H, "FarolRecipes", "recipes materials")
        H:click(H.env.FarolRecipesMore); H:click(H.env.FarolRecipesMore); check(H, "FarolRecipes", "recipes materials tracked")
        -- 3.62: lista de compras cheia (10 planos, 8 materiais de nomes compridos, metas de farm)
        open("compras", "FarolShop", function()
            for id = 1001, 1010 do H.ns.Recipes.SetPlan(id, 999) end
            for k = 1, 3 do H.ns.Farm.Set(7400 + k, "Material", 100000) end
        end)
        rawset(H.ns.GetDB(), "recipeMats", {}); H.ns.Recipes.Refresh(); check(H, "FarolRecipes", "recipes no materials")
        open("compras", "FarolShop") -- planos sem materiais anotados (só as metas de farm)
        H:click(H.env.FarolRecipesBack)
        RecipeData(H)
        H:click(H.env.FarolRecipesClear); check(H, "FarolRecipes", "recipes clear asks")
        H:click(H.env.FarolRecipesFilter1); H.env.FarolRecipes:Hide()
        local wbox2 = H.env.FarolWhereSearch
        H:slash("onde"); wbox2:SetText("Item Com Um Nome"); wbox2._scripts.OnTextChanged(wbox2, true)
        H:click(H.env.FarolWhereRow1); check(H, "FarolWhere", "where with who can make it"); wbox2:SetText(""); wbox2._scripts.OnTextChanged(wbox2, true)
        H.env.FarolWhere:Hide()
        open("guardar", "FarolKeep", function()
            H.items[7001] = { "Erva-de-luar com um nome bem comprido", 2, 25 }; H.itemCounts[7001] = 4
            H:slash("guardar |cff1eff00|Hitem:7001::|h[Erva-de-luar com um nome bem comprido]|h|r: receita de Alquimia para o nível alto")
            for i = 1, 11 do H:slash("guardar |cffffffff|Hitem:" .. (7100 + i) .. "::|h[Item " .. i .. "]|h|r: motivo " .. i) end end)
        H.env.FarolDB.hub = true; H.env.FarolDB.startPending = false; H.ns.Hub.Open("home"); check(H, "FarolHub", "hub home")
        T.ok(H.env.FarolHub.pages.home:IsShown(), "home measured")
        -- 3.34: valor das missões prontas ligado e uma corrida de masmorra com nome comprido no cartão "Agora"
        H.quests = { { title = "Pronta", level = 20, done = true, xp = 123456, money = 987654 } }
        H.env.FarolDB.warnings.questValue = true
        H.env.GetInstanceInfo = function() return "Profundezas da Fortaleza de nome comprido", "party" end
        H.instanceType = "party"; H:event("PLAYER_ENTERING_WORLD"); H.ns.Runs.Update()
        H.ns.Hub.Refresh(); check(H, "FarolHub", "hub home in a run")
        H.instanceType = nil; H:event("PLAYER_ENTERING_WORLD"); H.ns.Runs.Update(); H.ns.Hub.Refresh()
        H:click(H.env.FarolHubNavprofs); check(H, "FarolHub", "hub profs")
        H:click(H.env.FarolHubNavchars); check(H, "FarolHub", "hub chars")
        -- 3.36: Primeiros passos com tudo desligado, com o recomendado ligado (e o Desfazer) e com tudo ligado
        H:click(H.env.FarolHubNavstart); check(H, "FarolHub", "hub start"); subjects(H, check, " hub")
        for _, look in ipairs({ true, false }) do -- 3.73: prévia de cada objetivo nas duas Centrais; o básico aplicado
            H.ns.Hub.SetLook(look); H.ns.Hub.Select("start")
            for _, goal in ipairs({ "level", "gold", "chars", "fight", "basic" }) do
                H:click(H.env["FarolStartGoal_" .. goal]); check(H, "FarolHub", "hub start goal " .. goal)
            end
            H:click(H.env.FarolStartPickBack)
        end
        H:click(H.env.FarolStartGoal_basic)
        if H.env.FarolStartPickApply:IsShown() then H:click(H.env.FarolStartPickApply) end
        check(H, "FarolHub", "hub start basics on")
        H:click(H.env.FarolStartGoal_basic); check(H, "FarolHub", "hub start goal already on"); H:click(H.env.FarolStartPickBack)
        for _, r in ipairs(H.env.FarolHub.pages.start.rows) do if not r.button.farolOn then H:click(r.button) end end
        H.ns.Hub.Select("start"); check(H, "FarolHub", "hub start all on"); subjects(H, check, " all on")
        for _, look in ipairs({ false, true }) do -- 3.72: página Comandos, os 6 assuntos nas duas Centrais
            H.ns.Hub.SetLook(look)
            H.ns.Hub.Select("start"); check(H, "FarolHub", "hub start with Commands")
            H.ns.Hub.Select("cmds")
            for i = 1, 6 do H:click(H.env["FarolHelpTab" .. i]); check(H, "FarolHub", "hub commands " .. i) end
        end
        -- 3.63: "Quem jogar agora" e "Sua semana" ligados (tudo ligado acima): faixa de baixo em 3 colunas na Central
        -- clássica, com nomes compridos, correio vencendo em horas e personagem parado; a moderna é medida mais abaixo.
        do
            local _, rr = H.ns.CurrentCharacter()
            local db = H.ns.GetDB()
            db.chars[rr] = db.chars[rr] or {}
            db.chars[rr]["Personagem Alternativo Longo"] = { gold = 1, level = 60, t = os.time() - 30 * 86400, rest = 3000, max = 2000, inn = true }
            db.chars[rr]["Segundo"] = { gold = 1, level = 9, t = os.time() - 86400, rest = 1500, max = 1000 }
            rawget(db, "mailChars")[rr] = { ["Segundo"] = { t = os.time(), l = { { x = os.time() + 5 * 3600, i = { [4306] = 1 } } } } }
            ChecklistData(H)
            H.ns.Who.Touch()
            -- 3.64: Recordes com nome de masmorra comprido, ouro grande e luta enorme
            local Rec = H.ns.Records
            Rec.OnRun({ n = "Catacumbas do Rei Esquecido Sem Nome", s = 3 * 3600 + 59 * 60, t = os.time(), l = 99999 })
            Rec.OnFight({ t = os.time(), s = 30, d = 987654321 })
            Rec.Offer("dayGold", 99999999999, { d = tonumber(os.date("%Y%m%d")) })
        end
        T.ok(H.ns.GetDB().whoCard and H.ns.GetDB().weekCard and H.ns.GetDB().recordLog, "the three cards on")
        local wasNew = H.ns.GetDB().hubNew == true
        H.ns.Hub.SetLook(false); H.ns.Hub.Select("home"); H.ns.Hub.Refresh(); check(H, "FarolHub", "classic hub home with who, week and records")
        H.ns.Hub.SetHomeFull(true); check(H, "FarolHub", "classic hub home, 10 full cards: one has no room")
        T.eq(H.env.FarolHub.pages.home.farolOut, "chars")
        H.ns.Hub.SetHomeEdit(true); check(H, "FarolHub", "classic edit home, no room for one"); H.ns.Hub.SetHomeEdit(false)
        H.ns.Hub.SetHomeFull(false)
        H.ns.Hub.SetLook(true); H.ns.Hub.Refresh(); check(H, "FarolHub", "modern hub home with who, week and records")
        H.ns.Hub.SetLook(wasNew)
        -- 3.40: Busca na Central (muitos resultados com nomes compridos, funções com "Ligar", comandos, nada, curta)
        for _, q in ipairs({ "nome", "comprido", "missoes", "ouro", "alarme", "farm", "zzzqx", "e" }) do
            H.ns.Search.Open(q); check(H, "FarolHub", "hub search " .. q)
        end
        H.ns.Hub.Select("home")
        local SECTIONS = { { "tasks", "FarolTasks" }, { "notes", "FarolNotes" }, { "keep", "FarolKeep" }, { "goals", "FarolGoals" },
            { "quests", "FarolCompleted" }, { "runs", "FarolRuns" }, { "combat", "FarolCombat" }, { "loot", "FarolLoot" }, { "alarms", "FarolAlarms" },
            { "warnings", "FarolWarnHistory" }, { "timeline", "FarolTimeline" }, { "where", "FarolWhere" }, { "reps", "FarolRep" }, { "mail", "FarolMail" }, { "recipes", "FarolRecipes" }, { "shop", "FarolShop" }, { "checklist", "FarolChecklist" }, { "trades", "FarolTrades" }, { "spend", "FarolSpend" }, { "perf", "FarolPerf" }, { "settings", "FarolOptions" } }
        for _, sec in ipairs(SECTIONS) do H.ns.Hub.Select(sec[1]); check(H, sec[2], "hub " .. sec[1]) end
        -- 3.32: as 4 abas da Configurações em cartões
        H.ns.Hub.Select("settings")
        local detail = H.env.FarolOptions.detailControls
        T.ok(detail, "settings in cards inside the hub")
        for _, tab in ipairs({ "bar", "warnings", "general" }) do
            H:click(detail.tabs[tab]); check(H, "FarolOptions", "hub settings " .. tab)
        end
        H:click(detail.tabs.warnings); myWarn(H, check, "")
        H:click(detail.tabs.general); mySet(H, check, ""); H.ns.MySet.SetGroup(4)
        H:click(detail.tabs.bar); myBar(H, check, "")
        -- 3.44: "Clique de novo" no lugar do rótulo do estilo detalhado; Central recolhida (só os ícones)
        H:click(detail.tabs.general); H:check(detail.hub, false); check(H, "FarolOptions", "hub settings asking about the simple style")
        T.eq(H.env.FarolDB.hub, true); detail.hubAsk = nil; H.ns.RefreshOptions()
        H:click(H.env.FarolHubCollapse)
        for _, sec in ipairs(SECTIONS) do H.ns.Hub.Select(sec[1]); check(H, sec[2], "collapsed hub " .. sec[1]) end
        for _, key in ipairs({ "home", "chars", "profs", "start" }) do H.ns.Hub.Select(key); check(H, "FarolHub", "collapsed hub " .. key) end; subjects(H, check, " collapsed")
        H.ns.Search.Open("missoes"); check(H, "FarolHub", "collapsed hub search")
        H:click(H.env.FarolHubCollapse); H.ns.Hub.Select("settings")
        -- 3.53: visual novo — a Início em várias larguras (2, 3 e 4 colunas), recolhida, e as outras telas com zoom
        H.ns.Hub.SetLook(true); H.ns.Hub.Select("home")
        for _, size in ipairs({ { 1000, 682 }, { 760, 600 }, { 900, 700 }, { 1100, 700 }, { 1300, 760 }, { 1800, 1200 } }) do
            H.ns.Hub.SetSize(size[1], size[2]); check(H, "FarolHub", "new look home " .. size[1] .. "x" .. size[2])
            for _, key in ipairs({ "profs", "tasks", "timeline" }) do -- 3.78: abas em toda largura
                H.ns.Hub.Select(key); LC.Check(H, "FarolHubTabs", { height = 30 })
                for _, p in ipairs(Real(LC.Take())) do bad[#bad + 1] = "tabs " .. key .. " " .. size[1] .. " → " .. p end
            end
            H.ns.Hub.Select("home")
        end
        H:click(H.env.FarolHubCollapse)
        for _, size in ipairs({ { 760, 600 }, { 1000, 682 }, { 1300, 760 } }) do
            H.ns.Hub.SetSize(size[1], size[2]); check(H, "FarolHub", "new look collapsed home " .. size[1])
        end
        H:click(H.env.FarolHubCollapse)
        -- 3.56: sem zoom: cada tela se reorganiza no espaço da Central (mais linhas, cartões mais largos/em colunas)
        for _, size in ipairs({ { 1000, 682 }, { 1300, 900 }, { 1800, 1200 } }) do -- (menor que 1000: a tela só diminui; o verificador não mede escala)
            H.ns.Hub.SetSize(size[1], size[2])
            local tag = " " .. size[1] .. "x" .. size[2]
            for _, sec in ipairs(SECTIONS) do H.ns.Hub.Select(sec[1]); check(H, sec[2], "new look " .. sec[1] .. tag) end
            for _, key in ipairs({ "chars", "profs", "start" }) do H.ns.Hub.Select(key); check(H, "FarolHub", "new look " .. key .. tag) end; subjects(H, check, tag)
            -- 3.58: materiais da receita escolhida
            H.ns.Hub.Select("recipes")
            if H.env.FarolRecipesRow1:IsShown() then
                H:click(H.env.FarolRecipesRow1); check(H, "FarolRecipes", "new look recipe materials" .. tag)
                H:click(H.env.FarolRecipesRow1)
            end
            -- 3.57: Busca em 3 colunas e mais linhas; Configurações em todas as abas
            for _, q in ipairs({ "nome", "comprido", "missoes", "ouro" }) do H.ns.Search.Open(q); check(H, "FarolHub", "new look search " .. q .. tag) end
            H.ns.Hub.Select("settings")
            for _, tab in ipairs({ "bar", "warnings", "general" }) do
                H:click(H.env.FarolOptions.detailControls.tabs[tab]); check(H, "FarolOptions", "new look settings " .. tab .. tag)
            end
            H:click(H.env.FarolOptions.detailControls.tabs.warnings); myWarn(H, check, tag)
            H:click(H.env.FarolOptions.detailControls.tabs.general); mySet(H, check, tag)
            H:click(H.env.FarolOptions.detailControls.tabs.bar); myBar(H, check, tag)
        end
        H:click(H.env.FarolHubCollapse); H.ns.Hub.SetSize(1800, 1200)
        for _, sec in ipairs(SECTIONS) do H.ns.Hub.Select(sec[1]); check(H, sec[2], "new look collapsed " .. sec[1] .. " 1800") end
        for _, key in ipairs({ "chars", "profs", "start" }) do H.ns.Hub.Select(key); check(H, "FarolHub", "new look collapsed " .. key .. " 1800") end
        H.ns.Search.Open("missoes"); check(H, "FarolHub", "new look collapsed search 1800")
        H:click(H.env.FarolHubCollapse); H.ns.Hub.SetSize(1300, 900)
        H.ns.Hub.Select("home"); H.ns.Hub.SetSize(1000, 682); H.ns.Hub.SetLook(false); H.ns.Hub.Select("settings")
        -- Central vazia (instalação nova) e um personagem visto hoje
        local E = Mock.new({ locale = locale }); E:login({ hub = true })
        local n, r = E.ns.CurrentCharacter()
        E.env.FarolDB.chars[r] = E.env.FarolDB.chars[r] or {}
        E.env.FarolDB.chars[r]["Personagem Alternativo Longo"] = { gold = 1234567, level = 12, t = os.time() - 3 * 3600, rest = 100, max = 1000, inn = true, bind = "Vila do Porto Antigo" }
        -- visto ontem: "Yesterday 21:31" é o texto mais largo da coluna (o teste com "3 horas atrás" só pegava isso de madrugada)
        E.env.FarolDB.chars[r]["Segundo Alternativo"] = { gold = 50, level = 9, t = os.time() - 86400, bind = "Porto" }
        E:slash("central"); check(E, "FarolHub", "empty start (first opening of a new install)")
        T.ok(E.env.FarolHubNavstart.mark:IsShown(), "new install opens on Getting started")
        E.ns.Hub.Select("home"); check(E, "FarolHub", "empty home")
        E.ns.Hub.SetLook(true)
        for _, w in ipairs({ 760, 1000, 1300 }) do E.ns.Hub.SetSize(w, 682); check(E, "FarolHub", "new look empty home " .. w) end
        -- 3.70: Editar Início (interruptores e setas nos cartões, "Voltar ao padrão" e o interruptor dos cartões vazios)
        E.ns.Hub.SetHomeEdit(true)
        for _, w in ipairs({ 760, 1000, 1300 }) do E.ns.Hub.SetSize(w, 682); check(E, "FarolHub", "new look edit home " .. w) end
        E.ns.Hub.SetSize(1000, 682); E.ns.Hub.SetLook(false); check(E, "FarolHub", "classic edit home")
        E.ns.Hub.SetHomeEdit(false); E.ns.Hub.SetHomeFull(true); check(E, "FarolHub", "classic empty home, full-size cards")
        E.ns.Hub.SetHomeFull(false)
        E.ns.Hub.Select("timeline"); check(E, "FarolTimeline", "hub timeline off")
        E:slash("linha ligar"); E.ns.Hub.Select("timeline"); check(E, "FarolTimeline", "hub timeline just turned on")
        -- 3.80.3: o dia que não bate com o saldo (aviso, pergunta, aviso + Desfazer, só o Desfazer), nas 3 interfaces
        local function FixDays()
            local list = {}
            for i = 3, 1, -1 do -- antes de hoje: o de hoje segue o ouro ao vivo
                local t = E.ns.Timeline.clock and E.ns.Timeline.clock() or os.time()
                list[#list + 1] = { d = tonumber(os.date("%Y%m%d", t - i * 86400)), g = 2147483647 - i, qg = 0, lg = 0, sg = 0,
                    og = i < 3 and -1234567890 or 0, x = 0, n = 0, r = 0, u = 0, p = 60 }
            end
            E.env.FarolDB.timelineDays, E.ns.Timeline.lastFix = list, nil
            E.ns.Timeline.Refresh()
        end
        local function FixStates(what)
            FixDays(); check(E, "FarolTimeline", what .. " gold does not match")
            T.ok(E.env.FarolTimelineFix:IsShown(), what .. ": strip shown")
            E:click(E.env.FarolTimelineFix); check(E, "FarolTimeline", what .. " really fix?")
            E:click(E.env.FarolTimelineFix); check(E, "FarolTimeline", what .. " one fixed, one left")
            T.ok(E.env.FarolTimelineUndo:IsShown() and E.env.FarolTimelineFix:IsShown(), what .. ": both")
            E:click(E.env.FarolTimelineSkip); check(E, "FarolTimeline", what .. " only undo")
        end
        E.ns.Hub.Select("timeline"); FixStates("classic hub")
        E.ns.Hub.SetLook(true)
        for _, w in ipairs({ 1000, 1300, 1800 }) do E.ns.Hub.SetSize(w, w == 1000 and 682 or 900); FixStates("modern hub " .. w) end
        E.ns.Hub.SetSize(1000, 682); E.ns.Hub.SetLook(false)
        E.env.FarolDB.timelineDays, E.ns.Timeline.lastFix = {}, nil
        E:slash("linha desligar")
        E.ns.Hub.Select("where"); check(E, "FarolWhere", "hub where (new install, little noted)")
        E.ns.Hub.Select("reps"); check(E, "FarolRep", "hub reps off")
        E:slash("reputacoes ligar"); E.ns.Hub.Select("reps"); check(E, "FarolRep", "hub reps just turned on (nothing read)")
        RepFactions(E); E.ns.Reputation.Sample(); E.ns.Hub.Select("reps"); check(E, "FarolRep", "hub reps first day")
        E:slash("reputacoes desligar")
        E.ns.Hub.Select("mail"); check(E, "FarolMail", "hub mail off")
        E:slash("correio ligar"); E.ns.Hub.Select("mail"); check(E, "FarolMail", "hub mail just turned on (nothing read)")
        E:slash("correio desligar")
        E.ns.Hub.Select("recipes"); check(E, "FarolRecipes", "hub recipes off")
        E.ns.Hub.Select("shop"); check(E, "FarolShop", "hub shop off")
        E.ns.Hub.Select("checklist"); check(E, "FarolChecklist", "hub checklist off")
        E:slash("checklist ligar"); E.ns.Hub.Select("checklist"); check(E, "FarolChecklist", "hub checklist empty")
        E.ns.Hub.Select("home"); check(E, "FarolHub", "home with the checklist and nobody else")
        E.ns.Hub.Select("trades"); check(E, "FarolTrades", "hub trades off")
        E:slash("profissoes ligar"); E.ns.Hub.Select("trades"); check(E, "FarolTrades", "hub trades only you")
        E:slash("profissoes desligar")
        E.ns.Hub.Select("spend"); check(E, "FarolSpend", "hub spend off")
        E:slash("gastos ligar"); E.ns.Hub.Select("spend"); check(E, "FarolSpend", "hub spend empty")
        E:slash("gastos desligar")
        E.ns.Hub.Select("perf"); check(E, "FarolPerf", "hub perf off")
        E:slash("desempenho ligar"); E.ns.Hub.Select("perf"); check(E, "FarolPerf", "hub perf empty")
        E:slash("desempenho desligar")
        E:slash("checklist desligar")
        E:slash("receitas ligar"); E.ns.Hub.Select("recipes"); check(E, "FarolRecipes", "hub recipes just turned on (nothing read)")
        E.ns.Hub.Select("shop"); check(E, "FarolShop", "hub shop empty")
        E:slash("receitas desligar")
        E:click(E.env.FarolHubNavchars); check(E, "FarolHub", "empty chars")
        -- 3.37: esquecer personagem — sugestão dos antigos, confirmação aberta (pior caso: tudo na lista) e Desfazer
        local edb = E.ns.GetDB()
        for k = 1, 5 do edb.chars[r]["Antigo " .. k] = { gold = 1, level = 1, t = os.time() - (100 + k) * 86400 } end
        edb.chars[r]["Velho Pesado"] = { gold = 2147483647, level = 60, t = os.time() - 400 * 86400, rest = 1, max = 2, inn = true,
            bind = "Porto", locks = { { n = "A", k = 1, b = 2, r = os.time() + 86400 }, { n = "B", k = 1, b = 2, r = os.time() + 86400 } } }
        rawget(edb, "profiles").chars[r] = rawget(edb, "profiles").chars[r] or {}
        rawget(edb, "profiles").chars[r]["Velho Pesado"] = { bars = {} }
        local qlist = {}
        for q = 1, 2000 do qlist[q] = { i = q, n = "Q", l = 1, t = os.time() } end
        rawget(edb, "completed")[r] = { ["Velho Pesado"] = { t = 1, list = qlist } }
        local mlist = {}
        for q = 1, 60 do mlist[q] = { x = os.time() + q, g = 1 } end
        rawget(edb, "mailChars")[r] = { ["Velho Pesado"] = { t = 1, l = mlist } }
        local rlist = {}
        for q = 1, 1000 do rlist[q] = q end
        rawget(edb, "recipeChars")[r] = { ["Velho Pesado"] = { t = 1, p = { [1] = { n = "P", s = 1, m = 1, t = 1, r = rlist } } } }
        E.ns.Hub.Refresh(); check(E, "FarolHub", "chars with old characters")
        local cp = E.env.FarolHub.pages.chars
        for _, row in ipairs(cp.rows) do if row.del.charName == "Velho Pesado" then E:click(row.del) end end
        T.ok(cp.askBox:IsShown(), "confirmation open"); check(E, "FarolHub", "chars forget confirmation")
        E:click(cp.askBox.yes); check(E, "FarolHub", "chars forget undo")
        for _, row in ipairs(cp.rows) do if row.del.charName == "Personagem Alternativo Longo" then E:click(row.del) end end
        check(E, "FarolHub", "chars undo + confirmation with a long name")
        E:click(cp.askBox.cancel)
        for _, sec in ipairs(SECTIONS) do E.ns.Hub.Select(sec[1]); check(E, sec[2], "empty " .. sec[1]) end
        E.ns.Search.Open("ouro"); check(E, "FarolHub", "empty search")
        -- 3.33: janelinhas no visual da Central (um aviso, vários, alarme)
        local Pp = Mock.new({ locale = locale }); Pp:login({ hub = true })
        Pp:update(1); check(Pp, "FarolWarnPopup", "popup one warning")
        Pp.talentPoints = 1; Pp.bagFree = { [0] = 0, 0, 0, 0, 1 }; Pp:update(1); check(Pp, "FarolWarnPopup", "popup several warnings")
        Pp:slash("alarme add 07:30 Raide"); Pp:update(1); Pp.clock.hour, Pp.clock.min = 7, 30; Pp:update(1)
        check(Pp, "FarolAlarmPopup", "alarm popup")
        -- 3.83: ficha do personagem cheia, vazia e com as funções desligadas; Onde está o item só dele
        for _, new in ipairs({ true, false }) do
            local F = Mock.new({ locale = locale }):login({ items = { fps = true }, hub = true, hubNew = new, startPending = false,
                mailLog = true, checklist = true, tradeLog = true, recipeLog = true, whoCard = true })
            local fdb, now = F.ns.GetDB(), os.time()
            local _, realm = F.ns.CurrentCharacter()
            local long = "Maximiliano Vasconcelos"
            fdb.chars[realm] = fdb.chars[realm] or {}
            fdb.chars[realm][long] = { gold = 9999999999, level = 60, t = now - 40 * 86400, rest = 100, max = 20000, bind = "Vila Comprida do Porto do Norte Velho", locks = {
                { n = "Cripta Antiga dos Reis do Norte", k = 10, b = 12, r = now + 6 * 86400 }, { n = "Torre", r = now + 86400 }, { n = "Forte", k = 1, b = 2, r = now + 3600 }, { n = "Gruta", r = now + 3600 } } }
            fdb.chars[realm].Nil = { gold = 0, level = 1 }
            rawget(fdb, "mailChars")[realm] = { [long] = { t = now, l = { { x = now + 86400 * 2, g = 99999999, i = { [2318] = 1 } } } } }
            rawget(fdb, "recipeChars")[realm] = { [long] = { t = now, p = { [171] = { n = "Alquimia", s = 1, m = 75, t = now, r = { [1] = 0 } } } } }
            local ps, ts = {}, {}
            for i = 1, 6 do ps[i] = { n = "Engenharia Avançada " .. i, s = 300, m = 300 }; ts[i] = { n = "Tarefa de nome bem comprido numero " .. i, w = i > 3 or nil } end
            ps[1].s, ps[1].m = 225, 225
            rawget(fdb, "profChars")[realm] = { [long] = { t = now, p = ps } }
            rawget(fdb, "taskChars")[realm] = { [long] = { t = now, l = ts } }
            F.ns.Trades.Touch(); F.ns.Checklist.Touch(); F.ns.Who.Touch(); F.ns.Mail.Touch()
            F.ns.Hub.Open("home"); F:update(1); check(F, "FarolHub", "home with who hits")
            for _, w in ipairs(new and { 1000, 1300, 1800 } or { 1000 }) do
                if new then F.ns.Hub.SetSize(w, 900) end
                F.ns.Hub.Select("chars"); check(F, "FarolHub", "characters list " .. w)
                for _, name in ipairs({ long, "Nil", (F.ns.CurrentCharacter()) }) do
                    F.ns.Sheet.Open(name); T.ok(F.env.FarolSheet:IsShown()); check(F, "FarolHub", "sheet " .. tostring(new) .. w .. name)
                end
                F.ns.Where.Open("", long); check(F, "FarolHub", "where only one " .. w)
                -- 3.84: ficha do item: vazia, cheia (muitos personagens, receitas, meta, guardado, lista) e com nome comprido
                F.ns.ItemSheet.Open(987654); check(F, "FarolHub", "item empty " .. tostring(new) .. w)
                local names, mats = rawget(fdb, "whereNames"), rawget(fdb, "recipeMats")
                names[2318] = { n = "Item Com Um Nome bem comprido de verdade para caber na ficha do item", q = 3, t = now }
                local wc = rawget(fdb, "whereChars"); wc[realm] = wc[realm] or {}
                for _, many in ipairs({ 2, 5, 9 }) do
                    for i = 1, many do wc[realm][(i == 1 and "Maximiliano Vasconcelos " or "Longo ") .. i] = { t = now - 86400 * 40, kt = now - 86400 * 50, b = { [2318] = 99999 }, k = { [2318] = 88888 }, e = { [2318] = 1 } } end
                    local recs = {}
                    for i = 1, many do recs[i] = 2318; rawget(fdb, "recipeNames")[i] = { n = "Receita de nome comprido numero " .. i, t = now }; mats[i] = { t = now, m = { { i = 2318, q = 1000 } } } end
                    for i = 1, many do rawget(fdb, "recipeChars")[realm]["Longo " .. i] = { t = now, p = { [171] = { n = "Engenharia Avançada", s = 300, m = 300, t = now, r = recs } } } end
                    F.ns.Recipes.Touch(); F.ns.Recipes.SetPlan(1, 999); F.ns.Recipes.SetPlan(2, 999)
                    if many == 9 then F.ns.Farm.Set(2318, "x", 100000); F.ns.Keep.Set(2318, "x", "Motivo comprido escrito pelo jogador aqui", { k = "p", v = 300, p = "Engenharia Avançada" }) end
                    F.ns.ItemSheet.Open(2318); T.ok(F.env.FarolItemSheet:IsShown()); check(F, "FarolHub", "item sheet " .. tostring(new) .. w .. many)
                end
                for i = 1, 9 do wc[realm][(i == 1 and "Maximiliano Vasconcelos " or "Longo ") .. i] = nil; rawget(fdb, "recipeChars")[realm]["Longo " .. i] = nil end
                F.env.FarolCharDB.farm = {}; fdb.keep = {}; F.ns.Recipes.Touch()
            end
            for _, m in ipairs({ "Mail", "Trades", "Checklist" }) do F.ns[m].SetEnabled(false) end
            F.ns.Sheet.Open(long); check(F, "FarolHub", "sheet all off " .. tostring(new))
        end
        -- 3.85: o botão Voltar no cabeçalho de todas as telas, com nome comprido, na janela mais estreita e recolhida
        for _, new in ipairs({ true, false }) do
            local B = Mock.new({ locale = locale }):login({ items = { fps = true }, hub = true, hubNew = new, startPending = false, mailLog = true,
                checklist = true, tradeLog = true, recipeLog = true, timeline = true, questRecord = true, repLog = true, combatLog = true, spendLog = true, perfLog = true })
            rawget(B.ns.GetDB(), "whereNames")[2318] = { n = "Item Com Um Nome bem comprido de verdade para caber no botão", q = 3, t = os.time() }
            B.ns.Hub.Open("home")
            for _, w in ipairs(new and { 1, 1000, 1800 } or { 1000 }) do
                if new then B.ns.Hub.SetSize(w, 900) end
                for _, col in ipairs({ false, true }) do
                    B.ns.Hub.SetCollapsed(col)
                    local keys = { "search", "cmds", "news" }
                    for _, section in ipairs(B.ns.Hub.SECTIONS) do keys[#keys + 1] = section.key end
                    for _, key in ipairs(keys) do
                        B.ns.ItemSheet.Open(2318); B.ns.Hub.Select(key)
                        T.ok(B.env.FarolHubHeadBack:IsShown() == (key ~= "home"), key)
                        if w > 1 and (new or key ~= "settings") then check(B, "FarolHub", "back " .. tostring(new) .. w .. tostring(col) .. key)
                        else check(B, "FarolHubHead", "back narrow " .. tostring(col) .. key) end
                    end
                end
                B.ns.Hub.SetCollapsed(false)
            end
        end
        -- 3.89: faixa de novidades na Início e todas as páginas de Novidades, com as funções desligadas e ligadas
        for _, new in ipairs({ true, false }) do
            for _, pending in ipairs({ 1, 90 }) do
                local N = Mock.new({ locale = locale }):login({ items = { fps = true }, hub = true, hubNew = new, startPending = false,
                    newsSeen = 1e3, newsFrom = pending == 1 and 86 or 0, homeFull = true })
                N.ns.Hub.Open("home")
                for _, w in ipairs(new and { 1, 1000, 1800 } or { 1000 }) do
                    if new then N.ns.Hub.SetSize(w, w == 1800 and 1200 or 600) end
                    T.ok(N.env.FarolHub.pages.home.farolNews:IsShown())
                    check(N, "FarolHub", "news strip " .. tostring(new) .. w)
                    N.ns.Hub.SetHomeEdit(true); check(N, "FarolHub", "news strip edit " .. tostring(new) .. w); N.ns.Hub.SetHomeEdit(false)
                end
                N.ns.News.Open()
                for _, on in ipairs({ false, true }) do
                    if on then for _, f in ipairs(N.ns.Start.FEATURES) do if not N.ns.Start.IsOn(f.id) then N.ns.Start.Toggle(f.id) end end end
                    for _, w in ipairs(new and { 1000, 1800 } or { 1000 }) do
                        if new then N.ns.Hub.SetSize(w, w == 1800 and 1200 or 600) end
                        local p = N.env.FarolHub.pages.news
                        p.at = 0; N.ns.News.Refresh(p)
                        for i = 1, 20 do
                            check(N, "FarolHub", "news " .. tostring(new) .. w .. tostring(on) .. " page " .. i)
                            if not p.older:IsShown() then break end
                            N:click(p.older)
                        end
                    end
                end
            end
        end
        -- 3.82: janela Aparência em cartões na Central moderna, e a de sempre na clássica
        for _, new in ipairs({ true, false }) do
            local A = Mock.new({ locale = locale }):login({ items = { fps = true }, hub = true, hubNew = new, startPending = false, bar2 = true })
            A:slash("aparencia"); check(A, "FarolAppearance", "appearance " .. tostring(new))
            for _ = 1, 15 do A:click(A.env.FarolAppScaleUp) end
            check(A, "FarolAppearance", "appearance 200% " .. tostring(new))
            -- histórico com avisos repetidos e texto comprido
            local h = A.env.FarolCharDB.warnHistory or {}; A.env.FarolCharDB.warnHistory = h
            for i = 1, 9 do h[i] = { text = i % 3 == 0 and "Outro aviso" or string.rep("Aviso bem comprido ", 9), t = 1800000000 + i } end
            A:slash("historico"); check(A, "FarolHub", "history " .. tostring(new))
        end
        -- 3.81: uma linha por item, nas duas Centrais, com nomes compridos e mais itens do que cabem
        for _, new in ipairs({ true, false }) do
            local Q = Mock.new({ locale = locale }); Q:login({ items = { fps = true }, hub = true, hubNew = new })
            Q:update(1); Q.ns.Warnings.Respond(false)
            local W, look = Q.ns.Warnings, new and "modern " or "classic "
            for _, w in ipairs({ 0, 520, 900 }) do
                W.SetPopupWidth(w)
                for _, kind in ipairs({ "prof", "ranks", "supply", "restFull", "goals" }) do
                    local rows = {}
                    for i = 1, 7 do rows[i] = { name = "Item " .. string.rep("comprido ", i), value = kind ~= "goals" and "Grau 10 de 12" or nil, icon = 136248 } end
                    W.Example("x", kind, W.Card(kind, rows)); check(Q, "FarolWarnPopup", look .. kind .. w)
                end
                W.Notice("Bolsas quase cheias: 2 espaços livres. Há 13 espaços com lixo (38s 14c) para vender.", "bags")
                W.Notice(Q.ns.T("warn_water"), "water"); check(Q, "FarolWarnPopup", look .. "three warnings " .. w)
                W.Respond(false)
            end
        end
        T.eq(#bad, 0, locale .. ": " .. table.concat(bad, "\n    "))
    end)
    undo()
    if not ok then error(err, 0) end
end

-- 3.34.1: telas de vários tamanhos. A área útil (UIParent) depende da resolução e da escala da interface: numa tela
-- 5:4 com a escala no máximo ela tem só ~835 x 668. Toda janela (e a Central, mesmo a 130%) tem de caber nela.
local SCREENS = { { 835, 668 }, { 1024, 768 }, { 1365, 768 }, { 1229, 768 }, { 2560, 1080 } }
local WINDOWS = { { "menu", "FarolOptions" }, { "aparencia", "FarolAppearance" }, { "ordem", "FarolOrder" },
    { "alarme", "FarolAlarms" }, { "saque", "FarolLoot" }, { "meta", "FarolGoals" }, { "tarefa", "FarolTasks" },
    { "masmorra", "FarolRuns" }, { "combate", "FarolCombat" }, { "notas", "FarolNotes" }, { "guardar", "FarolKeep" }, { "concluidas", "FarolCompleted" },
    { "linha", "FarolTimeline" }, { "onde", "FarolWhere" }, { "reputacoes", "FarolRep" }, { "correio", "FarolMail" }, { "receitas", "FarolRecipes" }, { "compras", "FarolShop" }, { "checklist", "FarolChecklist" }, { "profissoes", "FarolTrades" }, { "gastos", "FarolSpend" }, { "exportar", "FarolShare" } }
local function Screens(T, Mock, locale)
    local bad = {}
    for _, screen in ipairs(SCREENS) do
        local sw, sh = screen[1], screen[2]
        local function fits(H, name, title)
            local f = H.env[name]
            if not (f and f:IsShown()) then bad[#bad + 1] = title .. ": não abriu" return end
            local s = f:GetScale()
            local w, h = f:GetWidth() * s, f:GetHeight() * s
            if w > sw + 0.5 or h > sh + 0.5 then
                bad[#bad + 1] = string.format("%s em %dx%d: %.0f x %.0f não cabe", title, sw, sh, w, h)
            end
        end
        local H = Mock.new({ locale = locale }); H.env.UIParent:SetSize(sw, sh); H:login({ hub = false, hubNew = false })
        for _, w in ipairs(WINDOWS) do
            H:slash(w[1]); fits(H, w[2], w[2])
            if H.env[w[2]] and H.env[w[2]]:IsShown() then H.env[w[2]]:Hide() end
        end
        H.env.FarolDB.hubScale = 1.3
        H:slash("central"); fits(H, "FarolHub", "Central 130%")
        H.ns.Hub.Select("settings"); fits(H, "FarolHub", "Central 130% (Configurações)")
        H:click(H.env.FarolHubCollapse); fits(H, "FarolHub", "Central 130% recolhida")
        T.ok(H.env.FarolHub:GetWidth() < 1000, "collapsed hub is narrower"); H:click(H.env.FarolHubCollapse)
        -- 3.53: visual novo no tamanho máximo também cabe (a escala diminui, o tamanho salvo fica)
        H.ns.Hub.SetLook(true); H.ns.Hub.SetSize(1800, 1200); fits(H, "FarolHub", "Central visual novo 1800x1200")
        T.eq(H.env.FarolDB.hubW, 1800, "the saved size stays"); H.ns.Hub.SetSize(1000, 682); H.ns.Hub.SetLook(false)
        H.env.FarolHub:Hide(); H:slash("central tamanho 70"); H:slash("central"); fits(H, "FarolHub", "Central 70%")
        T.ok(H.env.FarolHub:GetScale() <= 0.7 + 1e-9, "the hub never gets bigger than asked")
        H.env.FarolHub:Hide()
    end
    T.eq(#bad, 0, locale .. ": " .. table.concat(bad, "\n    "))
end

return {
    { "3.31.2: no interface text clipped or leaving its panel (Portuguese)", function(T, Mock) Scenario(T, Mock, "ptBR") end },
    { "3.31.2: no interface text clipped or leaving its panel (English)", function(T, Mock) Scenario(T, Mock, "enUS") end },
    { "3.34.1: every window and the hub fit small and large screens (Portuguese)", function(T, Mock) Screens(T, Mock, "ptBR") end },
    { "3.34.1: every window and the hub fit small and large screens (English)", function(T, Mock) Screens(T, Mock, "enUS") end },
}
