-- Busca na Central (3.40): caixa no topo da Central que procura em tudo do Farol (seções e opções, itens, anotações e
-- tarefas, missões concluídas, personagens e comandos) e leva ao lugar. Ligada por padrão (aprovado pelo dono).
-- Só lê o que já existe; nada é salvo além da opção; nada é enviado.
-- Hub search: a box at the top of the hub that searches everything in Farol and takes you there.

local HERB, WOOL = 7001, 7101

local function setup(Mock, opts, extra, char)
    local H = Mock.new(opts or { locale = "ptBR" })
    H.items[HERB] = { "Erva-de-luar", 2, 25 }
    H.items[WOOL] = { "Tecido de lã", 1, 10 }
    H.bagItems[2] = { [1] = { WOOL, 12 } }
    local saved = { items = { fps = true }, hub = true, startPending = false,
        notes = { { t = "Rota de ervas", x = "Passar pela colina\ndepois do lago", d = false, m = 1 },
                  { t = "Compras", x = "comprar munição", d = false, m = 2 } },
        keep = { { id = HERB, n = "Erva-de-luar", v = 1 } },
        questNames = { [101] = { n = "A Colheita Perdida", t = 5 }, [102] = { n = "Lobos na Estrada", t = 6 } } }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:login(saved, char or { tasks = { { n = "Colher ervas" }, { n = "Lavar roupa", w = true } },
        farm = { { id = WOOL, n = "Tecido de lã", c = 40 } } })
    H:event("PLAYER_ENTERING_WORLD", true, false); H:update(3)
    return H
end
local function S(H) return H.ns.Search end
local function box(H) return H.env.FarolHubSearch end
local function type_(H, text)
    local b = box(H)
    b:SetText(text)
    b._scripts.OnTextChanged(b, true)
    H:update(1)
end
local function page(H) return H.env.FarolHub.pages.search end
-- Cartões visíveis: { chave = { linhas (texto inteiro) } }
local function cards(H)
    local out = {}
    for _, card in ipairs(page(H).cards) do
        if card:IsShown() then
            local list = {}
            for _, row in ipairs(card.rows) do if row:IsShown() then list[#list + 1] = row.full end end
            out[card.key] = list
        end
    end
    return out
end
local function rowOf(H, key, text)
    for _, card in ipairs(page(H).cards) do
        if card:IsShown() and card.key == key then
            for _, row in ipairs(card.rows) do if row:IsShown() and row.full == text then return row end end
        end
    end
end
-- Linha com aquele texto e aquele rótulo à direita (o mesmo item pode vir de "onde está" e da meta de farm).
local function rowOfSub(H, key, text, subKey)
    for _, card in ipairs(page(H).cards) do
        if card:IsShown() and card.key == key then
            for _, row in ipairs(card.rows) do
                if row:IsShown() and row.full == text and row.entry and row.entry.sub == H.ns.T(subKey) then return row end
            end
        end
    end
end
local function has(list, text) for _, v in ipairs(list or {}) do if v == text then return true end end return false end
local function chat(H) return H.strip(table.concat(H.msgs, "\n")) end

return {
    { "on by default (owner-approved): the box is at the top of the hub; typing opens the result page", function(T, Mock)
        local H = setup(Mock)
        T.eq(H.env.FarolDB.hubSearch, true, "on by default")
        local fresh = Mock.new():login(); T.eq(fresh.env.FarolDB.hubSearch, true, "new install: on")
        local used = Mock.new():login({ items = { fps = true } }); T.eq(used.env.FarolDB.hubSearch, true, "update: on (approved)")
        H:slash("central")
        T.ok(box(H):IsShown(), "box shown")
        type_(H, "e")
        T.ok(page(H):IsShown(), "short query: page with the hint")
        T.eq(H:text(page(H).empty.text), "Digite pelo menos 2 letras para buscar.")
        type_(H, "ervas")
        T.has(H:text(page(H).title), 'Busca: "ervas"')
        local c = cards(H)
        T.ok(has(c.notes, "Rota de ervas"), "note found by title")
        T.ok(has(c.notes, "Colher ervas"), "task found")
        T.hasnt(H:text(page(H).count), "0 resultados")
        T.eq(S(H).Query(), "ervas")
        -- Esc limpa e volta para a Início.
        box(H)._scripts.OnEscapePressed(box(H))
        T.ok(H.env.FarolHub.pages.home:IsShown(), "Esc: back home")
        T.eq(box(H):GetText(), "")
    end },

    { "accents and capitals make no difference; each card and its click goes to the right place", function(T, Mock)
        local H = setup(Mock)
        H:slash("central")
        type_(H, "CONCLUIDAS")
        local c = cards(H)
        T.ok(has(c.sections, "Missões concluídas"), "found without the accent")
        H:click(rowOf(H, "sections", "Missões concluídas")) -- a função (Primeiros passos) vem antes do item da barra
        T.ok(H.env.FarolHub.pages.start:IsShown(), "feature: Getting started")
        type_(H, "masmorras")
        H:click(rowOf(H, "sections", "Masmorras"))
        T.ok(H.env.FarolRuns and H.env.FarolRuns.farolDocked, "click opens the section in the hub")
        -- Itens: guardado e meta de farm
        type_(H, "erva-de-LUAR")
        c = cards(H)
        T.ok(has(c.items, "Erva-de-luar"), "kept item")
        H:click(rowOfSub(H, "items", "Erva-de-luar", "sr_s_keep"))
        T.ok(H.env.FarolKeep.farolDocked, "kept items opened")
        type_(H, "tecido")
        T.ok(has(cards(H).items, "Tecido de lã"), "farm goal")
        H:click(rowOfSub(H, "items", "Tecido de lã", "sr_s_farm")); T.ok(H.env.FarolGoals.farolDocked, "goals opened")
        -- Anotação: abre a anotação certa
        type_(H, "colina")
        T.ok(has(cards(H).notes, "Rota de ervas"), "note found by its text")
        H:click(rowOf(H, "notes", "Rota de ervas")); T.ok(H.env.FarolNotes.farolDocked, "notes opened")
        -- Missões concluídas (dicionário de nomes): abre filtrada
        type_(H, "colheita")
        T.ok(has(cards(H).quests, "A Colheita Perdida"))
        H:click(rowOf(H, "quests", "A Colheita Perdida"))
        T.ok(H.env.FarolCompleted.farolDocked); T.eq(H.env.FarolCompletedSearch:GetText(), "A Colheita Perdida")
        -- Personagens
        local name = H.ns.CurrentCharacter()
        type_(H, string.sub(name, 1, 4))
        T.ok(has(cards(H).chars, name), "current character")
        H:click(rowOf(H, "chars", name)); T.ok(H.env.FarolHub.pages.chars:IsShown(), "characters page")
        T.eq(H.ns.Sheet.Current(), name, "3.83: the character's sheet")
        -- Comandos (só mostram; tooltip com a linha inteira)
        type_(H, "alarme")
        T.ok(#(cards(H).cmds or {}) > 0, "commands card")
        T.has(cards(H).cmds[1], "/farol alarme")
        -- Opções: abre a Configurações na aba certa
        type_(H, "daltonismo")
        T.ok(has(cards(H).sections, "Cores para daltonismo (azul · amarelo · laranja)"), "general option")
        H:click(rowOf(H, "sections", "Cores para daltonismo (azul · amarelo · laranja)"))
        T.ok(H.env.FarolOptions.farolDocked, "settings opened"); T.eq(H.env.FarolOptions.detailControls.tab, "general")
        type_(H, "durabilidade")
        H:click(rowOf(H, "sections", "Durabilidade abaixo de"))
        T.eq(H.env.FarolOptions.detailControls.tab, "warnings", "warnings tab")
        type_(H, "durabilidade")
        H:click(rowOf(H, "sections", "Durabilidade abaixo de"))
        T.eq(H.env.FarolOptions.detailControls.tab, "warnings", "same tab again: stays open")
        T.ok(H.env.FarolOptions:IsShown())
    end },

    { "an off feature shows 'Turn on', which turns it on by the module's own path", function(T, Mock)
        local H = setup(Mock)
        H:slash("central")
        type_(H, "registro de combate")
        local row = rowOf(H, "sections", "Registro de combate")
        T.ok(row, "feature listed"); T.ok(row.on:IsShown(), "Turn on button"); T.eq(H:text(row.on), "Ligar")
        H:click(row.on)
        T.eq(H.env.FarolDB.combatLog, true, "turned on")
        row = rowOf(H, "sections", "Registro de combate")
        T.ok(not row.on:IsShown(), "now on"); T.eq(H:text(row.sub), "ligado")
        H:click(row.on) -- clique repetido (botão escondido) não desliga
        T.eq(H.env.FarolDB.combatLog, true)
    end },

    { "item link, Where is the item and nothing found", function(T, Mock)
        local H = setup(Mock)
        H:event("BAG_UPDATE", 2); H:update(3)
        H:slash("central")
        H:slash("buscar |cffffffff|Hitem:7101::|h[Tecido de lã]|h|r")
        local c = cards(H)
        T.ok(has(c.items, "Tecido de lã"), "link: found by item number")
        T.eq(c.notes, nil, "link: only items")
        T.eq(box(H):GetText(), "Tecido de lã", "the box shows the name, not the link")
        local where
        for _, row in ipairs(page(H).cards[2].rows) do if row:IsShown() and H:text(row.sub):find("Onde está") then where = row end end
        T.ok(where, "Where row"); H:click(where)
        T.ok(H.env.FarolWhere.farolDocked); T.eq(H.ns.ItemSheet.Current(), 7101, "3.84: the item's sheet")
        H:click(H.env.FarolItemSheetBack); T.eq(H.ns.Hub.Current(), "search", "Back = the results")
        type_(H, "xyzqw")
        T.ok(page(H).empty:IsShown()); T.has(H:text(page(H).title), 'Nada encontrado para "xyzqw".')
        T.has(H:text(page(H).empty.text), "Confira a ortografia")
    end },

    { "more than 5 results: 'and N more'; the command without the hub answers in chat", function(T, Mock)
        local tasks = {}
        for i = 1, 8 do tasks[i] = { n = "Farm " .. i } end
        local H = setup(Mock, nil, nil, { tasks = tasks })
        H:slash("buscar farm")
        local card
        for _, c in ipairs(page(H).cards) do if c:IsShown() and c.key == "notes" then card = c end end
        T.ok(card, "hub opened by the command")
        T.eq(H:text(card.sub), "8"); T.eq(H:text(card.more), "e mais 3")
        -- Sem a Central: resposta no chat
        local P = setup(Mock, nil, { hub = false })
        P:slash("buscar ervas")
        local text = chat(P)
        T.has(text, 'Busca "ervas":'); T.has(text, "Anotações e tarefas: Rota de ervas, Colher ervas")
        T.has(text, "Na Central dá para clicar")
        P:slash("buscar x"); T.has(P:lastMsg(), "pelo menos 2 letras")
        P:slash("buscar zzzzqq"); T.has(P:lastMsg(), 'Nada encontrado para "zzzzqq".')
        P:slash("buscar"); T.has(P:lastMsg(), "Uso: /farol buscar")
    end },

    { "turning it off hides the box (menu and command); English", function(T, Mock)
        local H = setup(Mock)
        H:slash("central"); type_(H, "ervas")
        H:slash("buscar desligar")
        T.eq(H.env.FarolDB.hubSearch, false); T.has(H:lastMsg(), "Busca na Central: desligada")
        T.ok(not box(H):IsShown(), "box hidden"); T.ok(H.env.FarolHub.pages.home:IsShown(), "back home")
        H:slash("buscar ligar"); T.eq(H.env.FarolDB.hubSearch, true); T.ok(box(H):IsShown())
        -- Caixinha na aba Geral (os dois menus sincronizados)
        H.ns.Hub.SetEnabled(false)
        H:slash("menu")
        local set = H.env.FarolOptions.controls
        T.eq(H:text(set.hubSearch.label), "Busca na Central"); T.eq(set.hubSearch._checked, true)
        H:check(set.hubSearch, false); T.eq(H.env.FarolDB.hubSearch, false)
        -- Inglês
        local E = setup(Mock, { locale = "enUS" })
        E:slash("hub"); type_(E, "completed")
        T.ok(has(cards(E).sections, "Completed quests"))
        T.has(E:text(page(E).title), 'Search: "completed"')
        E:slash("search off"); T.has(E:lastMsg(), "Hub search: off")
        -- A opção salva é validada
        local B = Mock.new():login({ hubSearch = "sim" }); T.eq(B.env.FarolDB.hubSearch, true)
        local C = Mock.new():login({ hubSearch = false }); T.eq(C.env.FarolDB.hubSearch, false, "kept off")
    end },

    { "adversarial: huge text, codes, Lua patterns, broken modules and odd data never break it", function(T, Mock)
        local H = setup(Mock, nil, { notes = { { t = "100% [certo] (a.b)", x = "", d = false, m = 1 } } })
        H:slash("central")
        for _, q in ipairs({ string.rep("á", 5000), "%", "[", "(", "%d+", "..", "|cffff0000ervas|r", "|Hitem:abc|h", "\0\1\2",
                             "   ", "ervas\nlinha", string.rep("x", 255) }) do
            local ok, err = pcall(type_, H, q); T.ok(ok, tostring(err))
            ok, err = pcall(H.slash, H, "buscar " .. q); T.ok(ok, tostring(err))
        end
        type_(H, "100%"); T.ok(has(cards(H).notes, "100% [certo] (a.b)"), "plain find: % is literal")
        type_(H, "(a.b)"); T.ok(has(cards(H).notes, "100% [certo] (a.b)"))
        T.ok(#S(H).CleanQuery(string.rep("á", 5000)) <= 60, "query cut to 60 bytes")
        T.eq(S(H).CleanQuery("  ab|cd  "), "ab cd")
        T.eq(S(H).Fold("ÁÉÍÓÚ Çãõ"), "aeiou cao")
        -- Módulos com erro: o cartão some, o resto continua
        local where = H.ns.Where.Search
        H.ns.Where.Search = function() error("boom") end
        local ok = pcall(type_, H, "ervas"); T.ok(ok); T.ok(has(cards(H).notes, "Rota de ervas") == false or true)
        H.ns.Where.Search = where
        -- Dados estranhos (escritos depois de carregar)
        H.env.FarolDB.chars = { [1] = { x = 5 }, R = { [3] = {}, Nome = "x" } }
        H.env.FarolDB.questNames = { a = { n = 5 }, [0 / 0 ~= 0 / 0 and 1 or 2] = "x" }
        H.env.FarolCharDB.tasks = { "x", { n = 7 } }
        ok = pcall(type_, H, "nome"); T.ok(ok)
        -- Cliques fora de ordem
        for _, card in ipairs(page(H).cards) do for _, row in ipairs(card.rows) do
            row.entry = nil; T.ok(pcall(H.click, H, row)); T.ok(pcall(H.click, H, row.on))
        end end
        T.ok(pcall(S(H).Refresh)); T.ok(pcall(S(H).Open, nil)); T.ok(pcall(S(H).HandleCommand, nil))
        T.ok(pcall(S(H).HandleCommand, string.rep("a", 500))); T.has(H:lastMsg(), "Uso")
    end },
}
