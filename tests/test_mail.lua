-- Caixa de correio (3.42): o Farol anota, quando o jogador abre a caixa, as cartas com itens ou ouro de cada
-- personagem e quando expiram. Desligado até o jogador ligar; nunca pega, apaga nem envia nada; o remetente não é
-- salvo; validado ao carregar.
-- Mailbox: notes each character's letters with items or gold and when they expire, only while the player has the
-- mailbox open. Off until turned on; never takes, deletes or sends anything; the sender is not saved.

local DAY = 86400
local NOW = os.time()
local ORE, CLOTH, RING = 8101, 8102, 8103

local function M(H) return H.ns.Mail end
local function letters()
    return {
        { sender = "Outro Jogador", subject = "Minério", days = 29.5, items = { { ORE, 20 }, { CLOTH, 5 }, { ORE, 10 } } },
        { sender = "Casa de Leilões", subject = "Venda", money = 125000, days = 2.25 },
        { sender = "Amigo", subject = "Oi", days = 10 },                              -- só texto: não é anotada
        { sender = "Correio", subject = "Anel", days = 0.2, items = { { RING, 1 } }, returned = true },
    }
end
local function setup(Mock, opts, extra, noLogin)
    local H = Mock.new(opts or { locale = "ptBR" })
    H.items[ORE] = { "Minério de cobre", 1, 5 }
    H.items[CLOTH] = { "Tecido de linho", 1, 2 }
    H.items[RING] = { "Anel de prata", 2, 900 }
    local saved = { items = { fps = true }, hub = false, mailLog = true }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:load()
    M(H).clock = function() return NOW end
    H.env.FarolDB = saved
    H:event("ADDON_LOADED", "Farol")
    H:event("PLAYER_ENTERING_WORLD", true, false); H:update(3)
    return H
end
local function open(H, list)
    H.mail = list or letters()
    H:event("MAIL_SHOW"); H:event("MAIL_INBOX_UPDATE"); H:update(1)
end
local function data(H) return rawget(H.ns.GetDB(), "mailChars") end
local function mine(H)
    local name, realm = H.ns.CurrentCharacter()
    return data(H)[realm] and data(H)[realm][name], name, realm
end
local function rows(H)
    local out = {}
    for i = 1, 16 do
        local row = H.env["FarolMailRow" .. i]
        if row:IsShown() then
            if row.kind == "letter" then
                out[#out + 1] = H:text(row.name) .. "|" .. H:text(row.info) .. "|" .. H:text(row.when)
            else
                out[#out + 1] = "  " .. H:text(row.item) .. "|" .. H:text(row.count)
            end
        end
    end
    return out
end
local function txt(H, k) local p = H.env.FarolMail.farolPanels["text:" .. k]; return p and H:text(p.fs) or nil end
local function chat(H) return H.strip(table.concat(H.msgs, "\n")) end
local function mira(H, list, t)
    local _, _, realm = mine(H)
    data(H)[realm] = data(H)[realm] or {}
    data(H)[realm]["Mira"] = { t = t or NOW - DAY, l = list }
end

return {
    { "off by default: nothing is read or saved, the window explains it and the command says how to turn it on", function(T, Mock)
        local H = setup(Mock, { locale = "ptBR" }, { mailLog = false })
        local db = H.ns.GetDB()
        T.eq(db.mailLog, false); T.eq(db.mailWarn, false)
        open(H)
        T.eq(next(data(H)), nil, "nothing noted while off")
        H:slash("correio lista"); T.has(H:lastMsg(), "correio está desligado: /farol correio ligar")
        H:slash("correio")
        T.ok(H.env.FarolMail:IsShown())
        T.has(H:text(H.env.FarolMail.offText), "quem mandou não é anotado")
        T.eq(H:text(H.env.FarolMail.toggle), "Ligar registro")
        H:click(H.env.FarolMail.toggle)
        T.eq(db.mailLog, true); T.has(chat(H), "correio: ligado.")
        T.ok(mine(H), "turning it on with the mailbox open reads it right away")
        H:event("MAIL_CLOSED")
    end },

    { "reading: only letters with items or gold, soonest first, no sender saved; the list, filters and the opened letter", function(T, Mock)
        local H = setup(Mock)
        open(H)
        local entry = mine(H)
        T.ok(entry); T.eq(entry.t, NOW); T.eq(#entry.l, 3, "the text-only letter is not noted")
        T.eq(entry.l[1].i[RING], 1); T.eq(entry.l[1].x, NOW + math.floor(0.2 * DAY))
        T.eq(entry.l[2].g, 125000); T.eq(entry.l[3].i[ORE], 30, "same item twice in a letter adds up"); T.eq(entry.l[3].i[CLOTH], 5)
        for _, l in ipairs(entry.l) do
            for k in pairs(l) do T.ok(k == "x" or k == "g" or k == "i", "only expiry, gold and items: " .. tostring(k)) end
        end
        H:event("MAIL_CLOSED")
        H:slash("correio")
        local name = H.ns.CurrentCharacter()
        local list = rows(H)
        T.eq(#list, 3)
        T.eq(list[1], name .. "|1 item|em 5 h")
        T.eq(list[2], name .. "|12g 50s|em 2 dias")
        T.eq(list[3], name .. "|2 itens|em 29 dias")
        T.eq(H:text(H.env.FarolMail.farolPanels.list.sub), "3 cartas · 12g 50s")
        T.eq(txt(H, "foot"), "clique numa carta para ver o que tem")
        -- cores pela paleta: menos de 3 dias = alerta
        T.has(H.env.FarolMailRow1.when._text, H.ns.C.bad)
        -- abrir uma carta mostra os itens embaixo, em ordem de nome
        H:click(H.env.FarolMailRow3)
        list = rows(H)
        T.eq(list[4], "  Minério de cobre|x30"); T.eq(list[5], "  Tecido de linho|x5")
        H:click(H.env.FarolMailRow2)
        list = rows(H)
        T.eq(list[2], name .. "|12g 50s|em 2 dias"); T.eq(list[3], "  ouro|12g 50s")
        -- filtros: Expirando (menos de 7 dias) e Este personagem
        H:click(H.env.FarolMailFilter2); T.eq(#rows(H), 2)
        mira(H, { { x = NOW + 3 * DAY, i = { [ORE] = 2 } } })
        H:click(H.env.FarolMailFilter3); T.eq(#rows(H), 3, "only this character")
        H:click(H.env.FarolMailFilter1); T.eq(#rows(H), 4)
        -- painel dos personagens
        T.eq(txt(H, "char1"), name .. " (você)"); T.eq(txt(H, "char1n"), "3 cartas")
        T.eq(txt(H, "char2"), "Mira"); T.eq(txt(H, "char2n"), "1 carta"); T.has(txt(H, "char2t"), "Ontem")
    end },

    { "only while the player has the mailbox open; taking things re-reads; an empty mailbox is noted as empty", function(T, Mock)
        local H = setup(Mock)
        H.mail = letters()
        H:event("MAIL_INBOX_UPDATE"); H:update(2)
        T.eq(next(data(H)), nil, "no reading without MAIL_SHOW")
        open(H)
        T.eq(#mine(H).l, 3)
        -- pegou o ouro e o anel: o jogo avisa e o Farol lê de novo
        H.mail = { letters()[1] }
        H:event("MAIL_INBOX_UPDATE"); H:update(1)
        T.eq(#mine(H).l, 1)
        -- caixa vazia é uma leitura de verdade (pegou tudo)
        H.mail = {}
        H:event("MAIL_INBOX_UPDATE"); H:event("MAIL_CLOSED")
        T.eq(#mine(H).l, 0)
        -- fechada: novas mudanças não são lidas
        H.mail = letters()
        H:event("MAIL_INBOX_UPDATE"); H:update(2)
        T.eq(#mine(H).l, 0)
        -- mais cartas do que o jogo mostra
        H.mailTotal = 70
        open(H)
        T.eq(mine(H).n, 70)
        H:slash("correio")
        T.eq(txt(H, "char1n"), "3 de 70 cartas"); T.has(txt(H, "charsNote"), "mais cartas do que o jogo mostra")
    end },

    { "notice at login: only with its option, once per session, only letters that expire in less than 3 days", function(T, Mock)
        local H = setup(Mock)
        mira(H, { { x = NOW + 2 * DAY, i = { [ORE] = 2 } }, { x = NOW + 10 * DAY, g = 500 }, { x = NOW - DAY, g = 9 } })
        H:event("PLAYER_ENTERING_WORLD", false, true); H:update(6)
        T.hasnt(chat(H), "em menos de 3 dias", "no notice while the option is off")
        H:slash("correio aviso"); T.eq(H.ns.GetDB().mailWarn, true); T.has(H:lastMsg(), "aviso de cartas expirando ligado")
        -- nova sessão com a opção ligada
        local db, char = H.env.FarolDB, H.env.FarolCharDB
        local U = Mock.new({ locale = "ptBR" })
        U:load(); M(U).clock = function() return NOW end
        U.env.FarolDB, U.env.FarolCharDB = db, char
        U:event("ADDON_LOADED", "Farol"); U:event("PLAYER_ENTERING_WORLD", true, false)
        U:update(3); T.hasnt(chat(U), "em menos de 3 dias", "waits a few seconds after login")
        U:update(3)
        T.has(chat(U), "Correio: 1 carta com itens ou ouro expira em menos de 3 dias (Mira)")
        local before = #U.msgs
        U:event("PLAYER_ENTERING_WORLD", false, false); U:update(10)
        local again = false
        for i = before + 1, #U.msgs do if string.find(U.msgs[i], "em menos de 3 dias", 1, true) then again = true end end
        T.ok(not again, "only once per session")
        -- vários personagens: até 3 nomes e "+N"
        T.eq(M(U).WarnText(), "Correio: 1 carta com itens ou ouro expira em menos de 3 dias (Mira)")
        local _, _, realm = mine(U)
        for _, n in ipairs({ "Ana", "Bia", "Caio", "Davi" }) do
            data(U)[realm][n] = { t = NOW, l = { { x = NOW + DAY, g = 1 } } }
        end
        T.eq(M(U).WarnText(), "Correio: 5 cartas com itens ou ouro expiram em menos de 3 dias (Ana, Bia, Caio, +2)")
    end },

    { "where is the item: mail items show up as one more place, only with the mail on and only letters not expired", function(T, Mock)
        local H = setup(Mock)
        open(H); H:event("MAIL_CLOSED")
        local found = H.ns.Where.Search("minério")
        T.eq(#found, 1); T.eq(found[1].total, 30); T.eq(found[1].chars[1].m, 30)
        T.has(H.ns.Where.Parts(found[1], 5), "30 (correio)")
        H:slash("onde minério"); T.has(chat(H), "(correio)")
        -- a coluna CORREIO na janela
        H:slash("onde"); local box = H.env.FarolWhereSearch
        box:SetText("minério"); box._scripts.OnTextChanged(box, true)
        T.eq(H:text(H.env.FarolWhereRow1.info), H.ns.CurrentCharacter() .. " · correio")
        H:click(H.env.FarolWhereRow1)
        T.eq(H:text(H.env.FarolWhereRow2.cols[5]), "CORREIO"); T.eq(H:text(H.env.FarolWhereRow3.cols[5]), "30")
        -- carta que já expirou não conta
        M(H).clock = function() return NOW + 30 * DAY end
        T.eq(#H.ns.Where.Search("minério"), 0)
        M(H).clock = function() return NOW end
        -- correio desligado: não aparece
        H:slash("correio desligar")
        T.eq(#H.ns.Where.Search("minério"), 0)
    end },

    { "forgetting a character removes the noted mail (listed in the confirmation); Undo and forget all", function(T, Mock)
        local H = setup(Mock)
        local _, _, realm = mine(H)
        H.env.FarolDB.chars[realm] = H.env.FarolDB.chars[realm] or {}
        H.env.FarolDB.chars[realm]["Mira"] = { gold = 500, level = 20, t = NOW - DAY }
        mira(H, { { x = NOW + DAY, g = 5 }, { x = NOW + 2 * DAY, i = { [ORE] = 1 } } })
        local info = H.ns.CharForget.Info("Mira"); T.eq(info.mail, 2)
        T.has(H.ns.Hub.ForgetParts(info), "2 cartas no correio")
        H.ns.CharForget.Forget("Mira"); T.eq(data(H)[realm], nil)
        H.ns.CharForget.Undo(); T.eq(#data(H)[realm]["Mira"].l, 2)
        open(H)
        H:slash("menu"); local forget = H.env.FarolOptions.controls.forget
        H:click(forget); H:click(forget)
        T.eq(data(H)[realm]["Mira"], nil, "forget all clears the others"); T.ok(mine(H), "your own stays")
        -- English
        local E = setup(Mock, { locale = "enUS" })
        T.has(E.ns.Hub.ForgetParts({ gold = 0, mail = 1 }), " · 1 letter in the mail")
    end },

    { "tampered saved data: validated on load, huge tables load fast", function(T, Mock)
        local big = {}
        for i = 1, 5000 do big[i] = { x = NOW + i, g = i } end
        local items = {}
        for id = 1, 3000 do items[id] = 1 end
        local saved = { ["Reino"] = {
            ["Ana"] = { t = NOW, n = 99, l = {
                { x = NOW + DAY, g = 0 / 0, i = { [ORE] = 2, [0] = 1, [1.5] = 1, [CLOTH] = math.huge, [RING] = -1 } },
                { x = "x", g = 5 }, "lixo", { x = NOW, g = 0 }, { x = NOW + 2 * DAY, i = items },
                { x = 1.5, g = 3 }, { x = NOW + 3 * DAY, g = 1e15 },
            } },
            ["Bia"] = { t = 0 / 0, l = {} }, ["Caio|cff"] = { t = NOW, l = {} }, ["Davi"] = "x",
            ["Eva"] = { t = NOW, l = big },
        }, [42] = {}, ["Outro"] = "x" }
        local t0 = os.clock()
        local H = setup(Mock, { locale = "ptBR" }, { mailChars = saved })
        T.ok(os.clock() - t0 < 5, "loads fast")
        local realm = data(H)["Reino"]
        T.ok(realm); T.eq(realm["Bia"], nil); T.eq(realm["Caio|cff"], nil); T.eq(realm["Davi"], nil)
        local ana = realm["Ana"]
        T.eq(ana.n, 99)
        T.eq(#ana.l, 2, "bad letters dropped")
        T.eq(ana.l[1].i[ORE], 2); T.eq(ana.l[1].g, nil)
        local n = 0
        for id, c in pairs(ana.l[1].i) do n = n + 1; T.ok(id == ORE and c == 2) end
        T.eq(n, 1)
        n = 0
        for _ in pairs(ana.l[2].i) do n = n + 1 end
        T.ok(n <= 16, "at most 16 items a letter")
        T.ok(#realm["Eva"].l <= 60, "at most 60 letters")
        for i = 2, #realm["Eva"].l do T.ok(realm["Eva"].l[i].x >= realm["Eva"].l[i - 1].x, "soonest first") end
        local E = setup(Mock, { locale = "ptBR" }, { mailChars = "x" })
        T.eq(type(data(E)), "table")
    end },

    { "adversarial: failing game reads, odd values and clicks out of order never break or wipe anything", function(T, Mock)
        local H = setup(Mock)
        open(H)
        local before = #mine(H).l
        -- valores ruins: a carta some da leitura, sem erro
        local bad = letters()
        bad[1].days = 0 / 0; bad[2].money = math.huge; bad[4].items = { { 1.5, 1 } }
        open(H, bad)
        T.eq(#mine(H).l, 1); T.eq(mine(H).l[1].g, nil)
        -- a API dá erro: nada é apagado
        open(H)
        T.eq(#mine(H).l, before)
        H.env.GetInboxHeaderInfo = function() error("bloqueado") end
        H:event("MAIL_INBOX_UPDATE"); H:update(1)
        T.eq(#mine(H).l, before, "no letter could be read: what was noted stays")
        H.env.GetInboxNumItems = function() error("bloqueado") end
        open(H); T.eq(#mine(H).l, before)
        H.env.GetInboxNumItems = function() return 0 / 0 end
        T.ok(pcall(M(H).Scan))
        H.env.GetInboxNumItems = nil
        T.ok(pcall(M(H).Scan))
        -- relógio estranho
        M(H).clock = function() return 0 / 0 end; T.ok(pcall(M(H).Scan)); T.ok(pcall(M(H).Letters, "all"))
        M(H).clock = function() error("x") end; T.ok(pcall(M(H).Letters, "soon"))
        M(H).clock = function() return NOW end
        -- janela e comandos fora de ordem
        H:slash("correio"); T.ok(H.env.FarolMail:IsShown())
        T.ok(pcall(M(H).Scroll, 1e9)); T.ok(pcall(M(H).Scroll, -1e9))
        T.ok(pcall(M(H).HandleCommand, string.rep("a", 1000)))
        H:click(H.env.FarolMailFilter3); H:click(H.env.FarolMailRow1); H:click(H.env.FarolMailRow1)
        H:event("MAIL_CLOSED"); H:event("MAIL_CLOSED"); H:event("MAIL_INBOX_UPDATE"); H:update(2)
        -- cliente antigo: GetInboxItem sem o id (vem do link)
        local W = setup(Mock, { locale = "ptBR", mode = "wotlk" })
        W.env.GetInboxItem = function(i, a)
            local it = W.mail[i] and W.mail[i].items and W.mail[i].items[a]
            if it then return "x", "Interface\\Icons\\INV_Misc_QuestionMark", it[2], 1, true end
        end
        open(W)
        T.eq(mine(W).l[3].i[ORE], 30)
        W.env.GetInboxItemLink = nil
        open(W)
        T.eq(#mine(W).l, 1, "without the link the old client gives no id: only the gold letter")
        -- bloqueado (secret)
        local S = setup(Mock, { locale = "ptBR", mode = "secret" })
        T.ok(pcall(open, S))
    end },

    { "the hub section, the search, Getting started, the Tools tab, the chat list and English", function(T, Mock)
        local H = setup(Mock)
        open(H); H:event("MAIL_CLOSED")
        mira(H, { { x = NOW + 3 * DAY, i = { [ORE] = 2 } } })
        H:slash("correio lista")
        T.has(chat(H), "Correio:")
        T.has(chat(H), H.ns.CurrentCharacter() .. ": 3 cartas · a primeira expira em 5 h")
        T.has(chat(H), "Mira: 1 carta · a primeira expira em 3 dias")
        H:slash("correio banana"); T.has(H:lastMsg(), "uso: /farol correio")
        H:slash("correio aviso talvez"); T.has(H:lastMsg(), "uso: /farol correio")
        -- limpar pergunta antes
        H:slash("correio")
        H:click(H.env.FarolMailClear); T.has(H:text(H.env.FarolMailClear), "Apagar 2 personagens?")
        H:click(H.env.FarolMailClear); T.has(chat(H), "correio: anotações apagadas.")
        T.eq(next(data(H)), nil)
        T.eq(txt(H, "foot"), "Nenhuma carta com itens ou ouro anotada.")
        -- Central: seção, Busca e Primeiros passos
        local U = Mock.new({ locale = "ptBR" })
        U.items[ORE] = { "Minério de cobre", 1, 5 }
        U:login({ items = { fps = true }, hub = true, startPending = false, mailLog = true })
        U.mail = letters(); U:event("MAIL_SHOW"); U:event("MAIL_INBOX_UPDATE"); U:update(1); U:event("MAIL_CLOSED"); U:update(3)
        U:slash("central")
        T.eq(U:text(U.env.FarolHubNavmail.text), "Correio")
        U:click(U.env.FarolHubNavmail); T.ok(U.env.FarolMail:IsShown()); T.ok(U.env.FarolMail.farolInHub)
        U.ns.Search.Open("minério")
        local hit
        for _, card in ipairs(U.env.FarolHub.pages.search.result.cards) do
            if card.key == "items" then for _, e in ipairs(card.list) do if e.text == "Minério de cobre" then hit = e end end end
        end
        T.ok(hit, "the search finds the item in the mail")
        U:slash("central passos")
        local found
        for _, row in ipairs(U.env.FarolHub.pages.start.rows) do if row.f.id == "mail" then found = row end end
        T.ok(found); T.eq(U:text(found.name), "Correio")
        U:click(found.button); T.eq(U.env.FarolDB.mailLog, false); U:click(found.button); T.eq(U.env.FarolDB.mailLog, true)
        -- Ferramentas: botão no fim; inglês
        local E = Mock.new({ locale = "enUS" }); E:login({ items = { fps = true }, hub = false })
        E:slash("menu")
        local tools = E.env.FarolOptions.controls.tools
        T.eq(E:text(tools[#tools - 1]), "Mail...")
        E:click(tools[#tools - 1]); T.ok(E.env.FarolMail:IsShown())
        T.eq(E:text(E.env.FarolMail.toggle), "Turn on")
        E:slash("mail on"); T.eq(E.env.FarolDB.mailLog, true)
        E:slash("mail list"); T.has(E:lastMsg(), "mail: no letter with items or gold noted")
        E:slash("mail notice maybe"); T.has(E:lastMsg(), "usage: /farol mail")
        E:slash("help all"); T.has(chat(E), "/farol mail")
    end },
}
