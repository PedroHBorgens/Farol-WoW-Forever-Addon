-- Ficha do personagem (3.83): clicar num personagem abre tudo o que o Farol anotou dele numa tela só, na Central.
-- Character sheet (3.83): click a character to see everything Farol noted about it on one screen.

local NOW = os.time()
local DAY = 86400

local function setup(Mock, extra, locale)
    local H = Mock.new({ locale = locale or "ptBR" })
    local saved = { items = { fps = true }, hub = true, hubNew = true, startPending = false,
        mailLog = true, recipeLog = true, checklist = true, tradeLog = true }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:login(saved); H:event("PLAYER_ENTERING_WORLD", true, false)
    local db = H.ns.GetDB()
    local me, realm = H.ns.CurrentCharacter()
    db.chars[realm] = db.chars[realm] or {}
    db.chars[realm].Mira = { gold = 861200, level = 42, t = NOW - DAY, rest = 30000, max = 20000, inn = true, bind = "Vila do Porto",
        locks = { { n = "Cripta Antiga", k = 3, b = 5, r = NOW + DAY + 6 * 3600 } } }
    db.chars[realm].Tor = { gold = 5, level = 3, t = NOW - DAY }
    rawget(db, "mailChars")[realm] = { Mira = { t = NOW - DAY, l = {
        { x = NOW + 2 * DAY + 600, i = { [2318] = 4, [2319] = 1 } }, { x = NOW + 20 * DAY, g = 124000, i = { [2318] = 1 } },
        { x = NOW - 60, g = 99, i = { [77] = 1 } } } } }
    rawget(db, "profChars")[realm] = { Mira = { t = NOW, p = { { n = "Alquimia", s = 225, m = 225 }, { n = "Herbalismo", s = 200, m = 225 } } } }
    rawget(db, "taskChars")[realm] = { Mira = { t = NOW, l = { { n = "Transmutar" }, { n = "Raide", w = true, d = NOW } } } }
    local wc = rawget(db, "whereChars"); wc[realm] = wc[realm] or {}
    wc[realm].Mira = { t = NOW, kt = NOW - DAY, b = { [2318] = 10 }, k = { [2320] = 1 }, e = {} }
    wc[realm].Tor = { t = NOW, b = { [2321] = 1 }, k = {}, e = {} }
    for _, m in ipairs({ "Mail", "Trades", "Checklist", "Who", "Recipes" }) do if H.ns[m].Touch then H.ns[m].Touch() end end
    return H, db, realm, me
end
local function page(H) return H.env.FarolHub.pages.chars end
local function card(H, key) for _, c in ipairs(page(H).sheet.cards) do if c.def.key == key then return c end end end
local function text(H, key)
    local c, out = card(H, key), {}
    out[1] = H:text(c.title) .. "/" .. (H:text(c.sub) or "")
    for _, r in ipairs(c.rows) do if r.left:IsShown() then out[#out + 1] = (H:text(r.left) or "") .. "=" .. (H:text(r.right) or "") end end
    return H.strip(table.concat(out, "|"))
end
local function openRow(H, name)
    for i, r in ipairs(page(H).rows) do if r.open:IsShown() and r.open.charName == name then H:click(H.env["FarolHubCharOpen" .. i]) return true end end
end

return {
    { "clicking a character opens its sheet with everything noted; Back returns to the list", function(T, Mock)
        for _, new in ipairs({ true, false }) do
            local H = setup(Mock, { hubNew = new }); H.ns.Hub.Open("chars")
            T.ok(page(H).table:IsShown()); T.ok(openRow(H, "Mira"))
            local s = page(H).sheet
            T.ok(s:IsShown() and not page(H).table:IsShown() and not page(H).locks:IsShown())
            T.eq(H:text(s.name), "Mira"); T.eq(H:text(s.level), "Nível 42"); T.has(H.strip(H:text(s.gold)), "86")
            T.eq(H:text(s.strip.title), "Esperando por você"); T.has(s.strip.farolFull, "descanso"); T.has(s.strip.farolFull, "Alquimia")
            T.has(text(H, "rest"), "cheio (150%)"); T.has(text(H, "rest"), "Vila do Porto")
            T.has(text(H, "profs"), "Alquimia=225/225 · treinar"); T.has(text(H, "profs"), "Herbalismo=200/225")
            T.has(text(H, "mail"), "Correio/2 cartas"); T.has(text(H, "mail"), "em 2 dias"); T.has(text(H, "mail"), "Itens diferentes=2")
            T.has(text(H, "tasks"), "falta 1"); T.has(text(H, "tasks"), "Semanais=1 de 1"); T.has(text(H, "tasks"), "Falta: Transmutar")
            T.has(text(H, "locks"), "Cripta Antiga=3 de 5 chefes"); T.has(text(H, "items"), "Itens diferentes=2")
            H:click(H.env.FarolHubHeadBack)
            T.ok(not s:IsShown() and page(H).table:IsShown() and page(H).locks:IsShown())
        end
    end },

    { "arrows go through the characters and wrap; the sidebar, another section and forgetting return to the list", function(T, Mock)
        local H, _, _, me = setup(Mock); H.ns.Hub.Open("chars")
        T.ok(H.ns.Sheet.Open("Mira"))
        local seen = {}
        for _ = 1, 3 do seen[H.ns.Sheet.Current()] = true; H:click(H.env.FarolSheetNext) end
        T.ok(seen.Mira and seen.Tor and seen[me]); T.eq(H.ns.Sheet.Current(), "Mira", "wrapped")
        H:click(H.env.FarolSheetPrev); H:click(H.env.FarolSheetNext); T.eq(H.ns.Sheet.Current(), "Mira")
        H.ns.Sheet.Open(me); T.eq(H:text(page(H).sheet.strip.title), "Você está jogando com este personagem")
        H.ns.Hub.Select("chars"); T.ok(page(H).table:IsShown(), "sidebar button = the list")
        H.ns.Sheet.Open("Tor"); H.ns.CharForget.Forget("Tor"); H.ns.Hub.Refresh()
        T.ok(page(H).table:IsShown(), "forgotten: back to the list"); T.eq(H.ns.Sheet.Current(), nil)
        T.eq(H.ns.Sheet.Open("Ninguem"), false); T.eq(H.ns.Sheet.Open(nil), false); T.ok(page(H).table:IsShown())
    end },

    { "features that are off say so; only the click turns them on; nothing noted has its own text", function(T, Mock)
        local H, db = setup(Mock, { mailLog = false, checklist = false, tradeLog = false }); H.ns.Hub.Open("chars")
        H.ns.Sheet.Open("Mira")
        for key, opt in pairs({ profs = "tradeLog", mail = "mailLog", tasks = "checklist" }) do
            T.has(text(H, key), "Desligado"); T.eq(db[opt], false)
            local b = H.env["FarolSheetGo_" .. key]
            T.eq(H:text(b), "Ligar"); H:click(b); T.eq(db[opt], true, opt)
            T.eq(H.ns.Sheet.Current(), "Mira", "still on the sheet"); T.hasnt(text(H, key), "Desligado")
        end
        H.ns.Sheet.Open("Tor")
        T.has(text(H, "mail"), "Abra a caixa de correio"); T.has(text(H, "profs"), "Entre com este personagem")
        T.has(text(H, "locks"), "Nenhuma instância"); T.has(text(H, "items"), "nunca")
    end },

    { "shortcuts: Professions, Mail, Checklist and only its items in Where is the item", function(T, Mock)
        local H = setup(Mock); H.ns.Hub.Open("chars")
        for key, section in pairs({ profs = "trades", mail = "mail", tasks = "checklist" }) do
            H.ns.Sheet.Open("Mira"); H:click(H.env["FarolSheetGo_" .. key]); T.eq(H.ns.Hub.Current(), section)
        end
        H.ns.Sheet.Open("Mira"); H:click(H.env.FarolSheetGo_items); T.eq(H.ns.Hub.Current(), "where")
        local W = H.env.FarolWhere
        T.eq(H:text(W.farolPanels.list.title), "Itens de Mira"); T.ok(W.everyone:IsShown())
        for _, row in ipairs(W.rows) do if row:IsShown() then T.ok(row.r.id ~= 2321, "not Tor's"); T.eq(#row.r.chars, 1) end end
        H:click(W.everyone); T.ok(not W.everyone:IsShown()); T.eq(H:text(W.farolPanels.list.title), H.ns.T("wh_title"))
        H.ns.Sheet.Open("Mira"); H:click(H.env.FarolSheetGo_items); H.ns.Hub.Select("home"); H.ns.Hub.Select("where")
        T.ok(not W.everyone:IsShown(), "opened from the sidebar: everyone again")
    end },

    { "Who to play next opens the sheet; separate windows have none", function(T, Mock)
        local H = setup(Mock, { whoCard = true }); H.ns.Hub.Open("home"); H:update(1)
        local hit = page(H) and H.env.FarolHub.pages.home.who.farolHits[1]
        T.ok(hit and hit:IsShown()); local name = hit.charName
        H:click(hit); T.eq(H.ns.Sheet.Current(), name); T.eq(H.ns.Hub.Current(), "chars")
        H.ns.Hub.Select("home"); H.ns.Hub.SetHomeEdit(true); T.ok(not hit:IsShown(), "editing Home: no jump"); H.ns.Hub.SetHomeEdit(false)
        local L = setup(Mock, { hub = false }); T.eq(L.ns.Sheet.Open("Mira"), false); T.eq(L.env.FarolHub, nil)
    end },

    { "a module that breaks or odd values never break the sheet; nothing is saved", function(T, Mock)
        local H, db, realm = setup(Mock); H.ns.Hub.Open("chars")
        H.ns.Trades.Table = function() error("x") end; H.ns.Mail.RealmChars = function() return { { name = "Mira", info = {} } } end
        H.ns.Who.List = function() error("x") end
        db.chars[realm].Mira.t = 0 / 0; db.chars[realm].Mira.bind = nil
        T.ok(H.ns.Sheet.Open("Mira")); T.ok(page(H).sheet:IsShown()); T.has(text(H, "locks"), "Cripta Antiga")
        T.has(text(H, "mail"), "--=")
        for k in pairs(H.env.FarolDB) do T.hasnt(tostring(k):lower(), "sheet") end
    end },
}
