-- Esquecer personagem (3.37): pelo X da linha na página Personagens da Central, com confirmação no próprio cartão e
-- Desfazer só na sessão. O jogo não diz quem foi excluído: o Farol só sugere quem não aparece há 90 dias e nunca apaga
-- nada sozinho. Forget a character from the hub's Characters page, with a confirmation and session-only Undo.

local DAY = 86400

local function setup(Mock, locale)
    local H = Mock.new({ locale = locale or "ptBR" }); H:login({ hub = true, items = { fps = true } })
    local db = H.ns.GetDB()
    local _, realm = H.ns.CurrentCharacter()
    db.chars[realm] = db.chars[realm] or {}
    db.chars[realm]["Mira"] = { gold = 1020500, level = 34, t = os.time() - DAY, bind = "Vila do Vale" }
    db.chars[realm]["Tor"] = { gold = 33815, level = 12, t = os.time() - 120 * DAY, bind = "Porto Velho", rest = 100, max = 1000, inn = true,
        locks = { { n = "Cripta Antiga", k = 2, b = 5, r = os.time() + 2 * DAY } } }
    rawget(db, "profiles").chars[realm] = rawget(db, "profiles").chars[realm] or {}
    rawget(db, "profiles").chars[realm]["Tor"] = { bars = {} }
    rawget(db, "completed")[realm] = { Tor = { t = 3, list = { { i = 1, n = "A", l = 5, t = os.time() }, { i = 2, n = "B", l = 6, t = os.time() } } } }
    H:slash("central"); H.ns.Hub.Select("chars")
    return H, db, realm
end
local function page(H) return H.env.FarolHub.pages.chars end
local function rowOf(H, name)
    for _, r in ipairs(page(H).rows) do if r.del.charName == name and r.cells[1]:IsShown() then return r end end
end

return {
    { "the X asks in the card, lists what leaves, Cancel keeps it; your own character has no X", function(T, Mock)
        local H, db, realm = setup(Mock)
        local p = page(H)
        T.ok(p.banner:IsShown(), "suggestion shown"); T.has(H:text(p.banner.title), "1 personagem não aparece há mais de 90 dias.")
        T.ok(not p.undo:IsShown())
        T.has(H:text(rowOf(H, "Tor").cells[6]), "há 4 meses"); T.hasnt(H:text(rowOf(H, "Mira").cells[6]), "meses")
        local me = H.ns.CurrentCharacter()
        local own = rowOf(H, me); T.ok(own and not own.del:IsShown(), "no X on your own row")
        T.ok(rowOf(H, "Mira").del:IsShown())
        H:click(rowOf(H, "Tor").del)
        T.ok(p.askBox:IsShown(), "confirmation in the card")
        T.has(H:text(p.askBox.title), "Esquecer Tor?")
        local what = H:text(p.askBox.what)
        T.has(what, "nível 12"); T.has(what, "descanso"); T.has(what, "1 instância"); T.has(what, "Pedra de Regresso")
        T.has(what, "perfil de barras"); T.has(what, "2 missões concluídas")
        T.has(H:text(p.askBox.note), "desfazer")
        H:click(p.askBox.cancel)
        T.ok(not p.askBox:IsShown()); T.ok(db.chars[realm].Tor, "still there after Cancel")
    end },

    { "confirming forgets the character, profile and quest list; Undo puts all of it back", function(T, Mock)
        local H, db, realm = setup(Mock)
        local p = page(H)
        local tor = db.chars[realm].Tor
        H:click(rowOf(H, "Tor").del); H:click(p.askBox.yes)
        T.eq(db.chars[realm].Tor, nil); T.eq(rawget(db, "profiles").chars[realm].Tor, nil)
        T.eq(rawget(db, "completed")[realm], nil, "quest list gone (empty realm removed)")
        T.eq(rowOf(H, "Tor"), nil, "row gone"); T.ok(not p.askBox:IsShown())
        T.has(H:lastMsg(), "personagem esquecido: Tor.")
        T.ok(p.undo:IsShown()); T.has(H:text(p.banner.title), "Tor esquecido")
        T.has(H:text(H.env.FarolHub.pages.chars.locks.title), "")
        H:click(p.undo)
        T.eq(db.chars[realm].Tor, tor, "same data back"); T.eq(db.chars[realm].Tor.gold, 33815)
        T.ok(rawget(db, "profiles").chars[realm].Tor); T.eq(#rawget(db, "completed")[realm].Tor.list, 2)
        T.has(H:lastMsg(), "desfeito: Tor voltou")
        T.ok(rowOf(H, "Tor"), "row back"); T.ok(not p.undo:IsShown())
        -- e o que foi salvo continua válido no próximo login
        local saved, char = H.env.FarolDB, H.env.FarolCharDB
        local R = Mock.new({ locale = "ptBR" }); R:login(saved, char)
        T.eq(R.ns.GetDB().chars[realm].Tor.level, 12)
    end },

    { "nothing is ever deleted by itself, however old", function(T, Mock)
        local H, db, realm = setup(Mock)
        db.chars[realm].Velho = { gold = 1, level = 1, t = os.time() - 900 * DAY }
        H.ns.Hub.Refresh(); H:update(5); H.ns.Hub.Select("home"); H.ns.Hub.Select("chars")
        T.ok(db.chars[realm].Velho and db.chars[realm].Tor, "both kept")
        T.has(H:text(page(H).banner.title), "2 personagens não aparecem")
        local saved = H.env.FarolDB
        local R = Mock.new(); R:login(saved)
        T.ok(R.ns.GetDB().chars[realm].Velho, "kept after logging in again")
    end },

    { "simple style: /farol ouro esquecer keeps an Undo; forget-all clears it", function(T, Mock)
        local H, db, realm = setup(Mock)
        H:slash("ouro desfazer"); T.has(H:lastMsg(), "nada para desfazer")
        H:slash("ouro esquecer tor"); T.eq(db.chars[realm].Tor, nil); T.eq(rawget(db, "completed")[realm], nil)
        H:slash("ouro desfazer"); T.ok(db.chars[realm].Tor); T.eq(#rawget(db, "completed")[realm].Tor.list, 2)
        H:slash("ouro desfazer"); T.has(H:lastMsg(), "nada para desfazer")
        H:slash("ouro esquecer Tor")
        H.ns.CharForget.Forget("Mira") -- o último esquecido é o que volta
        H:slash("ouro desfazer"); T.ok(db.chars[realm].Mira); T.eq(db.chars[realm].Tor, nil)
        H:slash("ouro esquecer Mira"); H:slash("menu"); H:click(H.env.FarolOptions.controls.forget); H:click(H.env.FarolOptions.controls.forget)
        H:slash("ouro desfazer"); T.eq(db.chars[realm].Mira, nil, "forget-all has no undo")
        local U = Mock.new({ locale = "enUS" }); U:login({ hub = false, items = { fps = true } })
        U:slash("gold undo"); T.has(U:lastMsg(), "nothing to undo")
    end },

    { "adversarial: own character, unknown names, odd dates and clicks out of order never break anything", function(T, Mock)
        local H, db, realm = setup(Mock)
        local me = H.ns.CurrentCharacter()
        T.eq(H.ns.CharForget.Info(me), nil, "your own character cannot be forgotten")
        T.eq(H.ns.CharForget.Forget(me), nil); T.ok(db.chars[realm][me])
        for _, bad in ipairs({ "nope", "", "|cffff0000x", 5, false }) do
            T.ok(pcall(H.ns.CharForget.Forget, bad)); T.ok(pcall(H.ns.CharForget.Info, bad))
        end
        T.ok(not H.ns.CharForget.Undo(), "nothing to undo")
        for _, t in ipairs({ 0 / 0, math.huge, -math.huge, os.time() + 99 * DAY }) do
            db.chars[realm].Mira.t = t
            T.ok(pcall(H.ns.Hub.Refresh), "date " .. tostring(t))
        end
        db.chars[realm].Mira.t = os.time()
        -- a confirmação aberta e o personagem some por outro caminho: a confirmação fecha
        H:click(rowOf(H, "Tor").del); T.ok(page(H).askBox:IsShown())
        H:slash("ouro esquecer Tor"); H.ns.Hub.Refresh()
        T.ok(not page(H).askBox:IsShown()); T.eq(page(H).ask, nil)
        -- desfazer duas vezes
        H:click(page(H).undo); T.ok(not H.ns.CharForget.Undo())
        T.ok(db.chars[realm].Tor)
        -- inglês
        H:slash("idioma en"); H.ns.Hub.Refresh()
        T.has(H:text(page(H).banner.title), "has not been seen"); T.has(H:text(rowOf(H, "Tor").cells[6]), "months ago")
    end },
}
