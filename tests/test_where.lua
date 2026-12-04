-- Onde está o item (3.39): o Farol anota bolsas, banco (só aberto) e o que está vestido de cada personagem e procura um
-- item em todos. Desligado até o jogador ligar; só números; validado ao carregar; nada é enviado.
-- Where is the item: notes bags, bank (only while open) and equipped gear of each character and searches all of them.

local WOOL, BOLT, CLOAK = 7101, 7102, 7103
local LINK = "|cffffffff|Hitem:7101::|h[Tecido de lã]|h|r"

local function setup(Mock, opts, extra)
    local H = Mock.new(opts or { locale = "ptBR" })
    H.items[WOOL] = { "Tecido de lã", 1, 10 }
    H.items[BOLT] = { "Rolo de tecido de lã", 1, 40 }
    H.items[CLOAK] = { "Capa de lã reforçada", 2, 500 }
    H.bagItems[2] = { [1] = { WOOL, 12 } }
    H.equipped = { [15] = CLOAK }
    local saved = { items = { fps = true }, hub = false }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:login(saved)
    H:event("PLAYER_ENTERING_WORLD", true, false); H:update(3)
    return H
end
local function W(H) return H.ns.Where end
local function data(H) return rawget(H.ns.GetDB(), "whereChars") end
local function me(H)
    local name, realm = H.ns.CurrentCharacter()
    return data(H)[realm] and data(H)[realm][name], name, realm
end
-- Dois outros personagens do mesmo reino: Mira (banco aberto ontem) e Tor (nunca abriu o banco).
local function others(H)
    local _, _, realm = me(H)
    local now = os.time()
    data(H)[realm] = data(H)[realm] or {}
    data(H)[realm]["Mira"] = { t = now - 86400, kt = now - 86400, b = {}, k = { [WOOL] = 20, [BOLT] = 8 }, e = {} }
    data(H)[realm]["Tor"] = { t = now - 4 * 86400, b = { [WOOL] = 15 }, k = {}, e = { [CLOAK] = 1 } }
end
local function txt(H, k) local p = H.env.FarolWhere.farolPanels["text:" .. k]; return p and H:text(p.fs) or nil end
local function rows(H)
    local out = {}
    for i = 1, 16 do
        local row = H.env["FarolWhereRow" .. i]
        if row:IsShown() then
            if row.kind == "item" then out[#out + 1] = H:text(row.name) .. "|" .. H:text(row.info) .. "|" .. H:text(row.total)
            else
                local cols = {}
                for c = 1, 5 do cols[c] = H:text(row.cols[c]) end
                out[#out + 1] = table.concat(cols, "|")
            end
        end
    end
    return out
end
local function chat(H) return H.strip(table.concat(H.msgs, "\n")) end

return {
    { "off by default: nothing is noted, the window explains it and the command says how to turn it on", function(T, Mock)
        local H = setup(Mock)
        T.eq(H.env.FarolDB.itemWhere, false); T.eq(H.env.FarolDB.itemWhereTip, false)
        H:event("BAG_UPDATE", 0); H:update(5)
        H.bankSlots = { [-1] = 28 }; H.bagItems[-1] = { [1] = { WOOL, 40 } }; H:event("BANKFRAME_OPENED"); H:event("BANKFRAME_CLOSED")
        T.eq(next(data(H)), nil, "nothing noted while off")
        H:slash("onde lã"); T.has(H:lastMsg(), "onde está o item está desligado: /farol onde ligar")
        H:slash("onde"); local win = H.env.FarolWhere
        T.ok(win:IsShown()); T.has(H:text(win.offText), "Nada é anotado até você ligar")
        T.eq(H:text(H.env.FarolWhereToggle), "Ligar registro")
        H:click(H.env.FarolWhereToggle); T.eq(H.env.FarolDB.itemWhere, true)
        T.has(chat(H), "onde está o item: ligado"); T.ok(H.env.FarolWhereSearch:IsShown())
        local entry = me(H); T.eq(entry.b[WOOL], 12, "bags read right away"); T.eq(entry.e[CLOAK], 1, "equipped too")
        T.eq(entry.kt, nil, "bank not read: it is closed")
    end },

    { "bags, equipped and bank (only while open) are noted; search by part of the name; chat lines", function(T, Mock)
        local H = setup(Mock, nil, { itemWhere = true })
        local entry = me(H)
        T.eq(entry.b[WOOL], 12); T.ok(entry.b[9001], "other bag items too"); T.eq(entry.e[CLOAK], 1)
        T.eq(rawget(H.ns.GetDB(), "whereNames")[WOOL].n, "Tecido de lã")
        -- mudou nas bolsas: anota de novo alguns segundos depois (nada a cada evento)
        H.bagItems[2][1] = { WOOL, 30 }; H:event("BAG_UPDATE", 2); H:update(1); T.eq(me(H).b[WOOL], 12, "waits a little")
        H:update(2); T.eq(me(H).b[WOOL], 30)
        -- banco: só aberto
        H.bankSlots = { [-1] = 28 }; H.bagItems[-1] = { [1] = { WOOL, 40 }, [2] = { BOLT, 3 } }
        H:event("PLAYERBANKSLOTS_CHANGED"); H:update(3); T.eq(me(H).kt, nil, "closed bank: not read")
        H:event("BANKFRAME_OPENED"); T.eq(me(H).k[WOOL], 40); T.ok(me(H).kt)
        H.bagItems[-1][2] = { BOLT, 5 }; H:event("PLAYERBANKSLOTS_CHANGED"); H:update(1); T.eq(me(H).k[BOLT], 5, "re-read while open")
        H:event("BANKFRAME_CLOSED")
        H.bagItems[-1] = {}; H:event("PLAYERBANKSLOTS_CHANGED"); H:update(3); T.eq(me(H).k[WOOL], 40, "closed: kept")
        -- a busca: parte do nome, sem diferença de maiúsculas
        local r = W(H).Search("LÃ")
        T.eq(#r, 0, "upper-case accents are not lowered by the game either")
        r = W(H).Search("lã")
        T.eq(#r, 3); T.eq(r[1].n, "Capa de lã reforçada"); T.eq(r[3].n, "Tecido de lã"); T.eq(r[3].total, 70)
        T.eq(#W(H).Search("tecido"), 2); T.eq(W(H).Search(LINK)[1].id, WOOL, "a link finds exactly that item")
        T.eq(#W(H).Search("lã", "k"), 2, "bank filter"); T.eq(#W(H).Search("lã", "e"), 1, "equipped filter")
        H.msgs = {}; H:slash("onde tecido")
        local name = H.ns.CurrentCharacter()
        T.has(chat(H), 'Onde está "tecido":'); T.has(chat(H), "Tecido de lã: 70 — " .. name .. " 70")
        T.has(chat(H), "Rolo de tecido de lã: 5 — " .. name .. " 5 (banco)")
        H.msgs = {}; H:slash("onde " .. LINK); T.has(chat(H), 'Onde está "Tecido de lã":')
        H.msgs = {}; H:slash("onde banana"); T.has(chat(H), 'nenhum item com "banana" anotado.')
    end },

    { "other characters: totals, the item opens a line per character, filters, seen panel; English", function(T, Mock)
        local H = setup(Mock, nil, { itemWhere = true }); others(H)
        local name = H.ns.CurrentCharacter()
        H:slash("onde"); local box = H.env.FarolWhereSearch
        box:SetText("lã"); box._scripts.OnTextChanged(box, true)
        local list = rows(H)
        T.eq(list[1], "Capa de lã reforçada|2 personagens|2"); T.eq(list[2], "Rolo de tecido de lã|Mira · banco|8")
        T.eq(list[3], "Tecido de lã|3 personagens|47")
        T.eq(txt(H, "foot"), '3 itens com "lã" · clique num item para ver onde está')
        H:click(H.env.FarolWhereRow3)
        list = rows(H)
        T.eq(list[4], "PERSONAGEM|BOLSAS|BANCO|VESTIDO|VISTO")
        T.eq(list[5], name .. "|12|-|-|agora", "you first")
        T.eq(list[6], "Mira|-|20|-|Ontem " .. os.date("%H:%M", os.time() - 86400))
        T.has(list[7], "Tor|15|-|-|")
        H:click(H.env.FarolWhereRow3); T.eq(#rows(H), 3, "click again closes it")
        H:click(H.env.FarolWhereFilter3); T.eq(#rows(H), 2, "bank only"); T.eq(rows(H)[2], "Tecido de lã|Mira · banco|20")
        H:click(H.env.FarolWhereFilter4); T.eq(rows(H)[1], "Capa de lã reforçada|2 personagens|2")
        -- Anotado: quando as bolsas e o banco foram vistos
        T.eq(txt(H, "seen1"), name .. " (você)"); T.eq(txt(H, "seen1b"), "bolsas: agora")
        T.eq(txt(H, "seen3"), "Tor"); T.eq(txt(H, "seen3k"), "banco: nunca aberto")
        box:SetText("banana"); box._scripts.OnTextChanged(box, true); T.eq(txt(H, "foot"), 'Nenhum item com "banana".')
        local E = setup(Mock, { locale = "enUS" }, { itemWhere = true }); others(E)
        E:slash("where"); local ebox = E.env.FarolWhereSearch; ebox:SetText("lã"); ebox._scripts.OnTextChanged(ebox, true)
        E:click(E.env.FarolWhereRow3)
        T.eq(rows(E)[4], "CHARACTER|BAGS|BANK|EQUIPPED|SEEN"); T.has(rows(E)[6], "Mira|-|20|-|Yesterday")
        T.eq(E:text(E.env.FarolWhereFilter4), "Equipped"); T.eq(E:text(E.env.FarolWhereToggle), "Turn off")
        T.eq(E:text(E.env.FarolWhere.tip.label), "Show where it is in item tooltips")
    end },

    { "item tooltip line: its own option (off), hooked once, protected", function(T, Mock)
        local H = setup(Mock, nil, { itemWhere = true }); others(H)
        local calls = {}
        H.env.TooltipDataProcessor = { AddTooltipPostCall = function(kind, fn) calls[#calls + 1] = { kind, fn } end }
        H.env.Enum = { TooltipDataType = { Item = 0 } }
        T.eq(#calls, 0, "nothing hooked while the tooltip option is off")
        H:slash("onde tooltip"); T.eq(H.env.FarolDB.itemWhereTip, true); T.eq(#calls, 1)
        H:slash("guardar tooltip on"); T.eq(#calls, 1, "one hook for kept items and where is the item")
        local tip = H.env.GameTooltip; tip.lines = {}
        calls[1][2](tip, { id = WOOL })
        local name = H.ns.CurrentCharacter()
        T.has(H.strip(table.concat(tip.lines, " / ")), "Farol: " .. name .. " 12 · Mira 20 (banco) · Tor 15")
        tip.lines = {}; calls[1][2](tip, { id = CLOAK }); T.has(H.strip(table.concat(tip.lines, " / ")), "Tor 1 (vestido)")
        tip.lines = {}; calls[1][2](tip, { id = 424242 }); T.eq(#tip.lines, 0, "item nobody has: nothing")
        calls[1][2]({ AddLine = function() error("boom") end }, { id = WOOL }); T.ok(true, "errors are swallowed")
        H:slash("onde tooltip off"); tip.lines = {}; calls[1][2](tip, { id = WOOL }); T.eq(#tip.lines, 0)
        H:slash("onde tooltip on"); H:slash("onde desligar"); tip.lines = {}; calls[1][2](tip, { id = WOOL })
        T.eq(#tip.lines, 0, "feature off: no tooltip line either")
    end },

    { "forgetting a character removes what was noted (listed in the confirmation); Undo brings it back", function(T, Mock)
        local H = setup(Mock, { locale = "ptBR" }, { itemWhere = true })
        local _, _, realm = me(H)
        local now = os.time()
        H.env.FarolDB.chars[realm] = H.env.FarolDB.chars[realm] or {}
        H.env.FarolDB.chars[realm]["Mira"] = { gold = 500, level = 20, t = now - 86400 }
        others(H)
        local info = H.ns.CharForget.Info("Mira"); T.eq(info.items, 2)
        T.has(H.ns.Hub.ForgetParts(info), "2 itens anotados")
        H.ns.CharForget.Forget("Mira"); T.eq(data(H)[realm]["Mira"], nil)
        H.ns.CharForget.Undo(); T.eq(data(H)[realm]["Mira"].k[WOOL], 20)
        H:slash("menu"); local forget = H.env.FarolOptions.controls.forget
        H:click(forget); H:click(forget) -- 2º clique confirma
        T.eq(data(H)[realm]["Tor"], nil, "forget all clears the others"); T.ok(me(H), "your own stays")
    end },

    { "tampered saved data: validated on load, huge tables load fast", function(T, Mock)
        local _, realm
        local big, names = {}, {}
        for i = 1, 50000 do big[i] = 3; names[i] = { n = string.rep("x", 30), t = i } end
        local H = Mock.new({ locale = "ptBR" })
        H:login({ items = { fps = true }, itemWhere = "sim", itemWhereTip = 1, whereChars = {
            ["Bom"] = { ["Ana"] = { t = 100, b = { [WOOL] = 5, [BOLT] = 0 / 0, x = 1, [-3] = 2, [CLOAK] = 1.5 }, k = { [WOOL] = 2 }, e = "x" },
                        ["Bad|Name"] = { t = 1 }, ["Big"] = { t = 5, kt = 6, b = big, k = big, e = big },
                        ["NoTime"] = { b = { [WOOL] = 1 } }, ["Inf"] = { t = math.huge } },
            [5] = {}, ["Vazio"] = "x" },
            whereNames = { [WOOL] = { n = "Tecido|cffff0000 de lã", q = 9, t = 1 }, [BOLT] = { n = 5 }, x = { n = "y" } } })
        local db = H.ns.GetDB()
        T.eq(db.itemWhere, false); T.eq(db.itemWhereTip, false)
        local chars = rawget(db, "whereChars")
        local ana = chars["Bom"]["Ana"]
        T.eq(ana.b[WOOL], 5); T.eq(ana.b[BOLT], nil); T.eq(ana.b.x, nil); T.eq(ana.b[-3], nil); T.eq(ana.b[CLOAK], nil)
        T.eq(ana.kt, nil); T.eq(next(ana.k), nil, "bank without a date is dropped"); T.eq(next(ana.e), nil)
        T.eq(chars["Bom"]["Bad|Name"], nil); T.eq(chars["Bom"]["NoTime"], nil); T.eq(chars["Bom"]["Inf"], nil)
        T.eq(chars[5], nil); T.eq(chars["Vazio"], nil)
        local n = 0
        for _ in pairs(chars["Bom"]["Big"].b) do n = n + 1 end
        T.ok(n <= 600, "at most 600 items")
        n = 0
        for _ in pairs(chars["Bom"]["Big"].e) do n = n + 1 end
        T.ok(n <= 30, "at most 30 equipped")
        local dict = rawget(db, "whereNames")
        T.eq(dict[WOOL].n, "Tecidocffff0000 de lã"); T.eq(dict[WOOL].q, nil); T.eq(dict[BOLT], nil); T.eq(dict.x, nil)
        local Z = Mock.new(); Z:login({ items = { fps = true }, whereNames = names })
        n = 0
        for _ in pairs(rawget(Z.ns.GetDB(), "whereNames")) do n = n + 1 end
        T.ok(n <= 4000, "at most 4000 names")
        T.ok(rawget(Z.ns.GetDB(), "whereNames")[50000], "the most recent ones stay")
    end },

    { "clear asks first; the hub, Getting started, Tools tab and English command", function(T, Mock)
        local H = setup(Mock, nil, { itemWhere = true }); others(H)
        H:slash("onde")
        local clear = H.env.FarolWhereClear
        H:click(clear); T.eq(H:text(clear), "Apagar 3 personagens?"); T.ok(next(data(H)))
        H:click(clear); T.has(chat(H), "anotações apagadas"); T.ok(me(H), "your own bags are noted again right away")
        local _, _, realm = me(H); T.eq(data(H)[realm]["Mira"], nil)
        -- Central: seção depois de Guardados
        local U = Mock.new({ locale = "ptBR" }); U:login({ items = { fps = true }, hub = true, startPending = false })
        local keys = {}
        for i, s in ipairs(U.ns.Hub.SECTIONS) do keys[s.key] = i end
        T.eq(keys.where, keys.keep + 1)
        U:slash("onde"); T.ok(U.env.FarolWhere:IsShown()); T.ok(U.env.FarolWhere.farolDocked, "opens inside the hub")
        T.ok(U.env.FarolHubNavwhere.mark:IsShown()); T.eq(U:text(U.env.FarolHubNavwhere.text), "Onde está o item")
        -- Primeiros passos
        U:slash("central passos")
        local found
        for _, r in ipairs(U.env.FarolHub.pages.start.rows) do if r.f.id == "where" then found = r end end
        T.ok(found); T.eq(U:text(found.name), "Onde está o item")
        U:click(found.button); T.eq(U.env.FarolDB.itemWhere, true); U:click(found.button); T.eq(U.env.FarolDB.itemWhere, false)
        -- Ferramentas: botão no fim
        local E = Mock.new({ locale = "enUS" }); E:login({ items = { fps = true }, hub = false })
        E:slash("menu")
        local tools = E.env.FarolOptions.controls.tools
        T.eq(E:text(tools[#tools - 1]), "Where is the item...")
        E:click(tools[#tools - 1]); T.ok(E.env.FarolWhere:IsShown())
        E:slash("where on"); T.eq(E.env.FarolDB.itemWhere, true)
        E:slash("where tooltip maybe"); T.has(E:lastMsg(), "usage: /farol where")
        E:slash("where wool"); T.has(E:lastMsg(), 'no noted item with "wool".')
    end },

    { "adversarial: failing game reads, odd values and clicks out of order never break it", function(T, Mock)
        local H = setup(Mock, nil, { itemWhere = true })
        local before = me(H).b[WOOL]
        -- o jogo não mostra as bolsas (0 espaços): nada é apagado
        local real = H.env.C_Container.GetContainerNumSlots
        H.env.C_Container.GetContainerNumSlots = function() return 0 end
        H:event("BAG_UPDATE", 0); H:update(3); T.eq(me(H).b[WOOL], before)
        H.env.C_Container.GetContainerNumSlots = function() error("boom") end
        H:event("BAG_UPDATE", 0); H:update(3); T.eq(me(H).b[WOOL], before)
        H.env.C_Container.GetContainerNumSlots = real
        -- leituras com erro ou valores estranhos
        H.env.C_Container.GetContainerItemInfo = function(bag, slot)
            if slot == 1 then error("boom") end
            if slot == 2 then return { itemID = 0 / 0, stackCount = 1 } end
            if slot == 3 then return { itemID = WOOL, stackCount = math.huge } end
            if slot == 4 then return { hyperlink = "|Hitem:abc|h[x]|h", stackCount = 2 } end
        end
        H.env.GetInventoryItemID = function() error("blocked") end
        H:event("BAG_UPDATE", 0); H:update(3)
        T.eq(me(H).e[CLOAK], 1, "equipped read failed: kept")
        T.ok(pcall(W(H).Search, string.rep("a", 1000))); T.ok(pcall(W(H).Search, nil, "zzz"))
        T.ok(pcall(W(H).AddTooltipLine, nil)); T.ok(pcall(W(H).AddTooltipLine, H.env.GameTooltip, { id = 0 / 0 }))
        H:slash("onde " .. string.rep("x", 600)); T.has(H:lastMsg(), "uso: /farol onde")
        -- cliques fora de ordem
        H:slash("onde"); H:click(H.env.FarolWhereRow1); H:click(H.env.FarolWhereRow16); W(H).Scroll(500); W(H).Scroll(-500)
        H:click(H.env.FarolWhereFilter2); H:click(H.env.FarolWhereClear); H:slash("onde desligar"); H:click(H.env.FarolWhereRow1)
        H:event("BANKFRAME_CLOSED"); H:event("BANKFRAME_CLOSED"); H:update(5)
        T.ok(true)
        -- modo de valores bloqueados e cliente antigo
        local S = Mock.new({ mode = "secret" }); S:login({ items = { fps = true }, itemWhere = true }); S:update(3); S:slash("onde a")
        local O = Mock.new({ mode = "wotlk" }); O:login({ items = { fps = true }, itemWhere = true }); O:update(3); O:slash("onde pão")
        T.has(O:lastMsg(), "Pão de Centeio")
    end },
}
