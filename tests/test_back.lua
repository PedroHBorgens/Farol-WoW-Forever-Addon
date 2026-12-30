-- Voltar da Central (3.85): um botão no cabeçalho que diz para onde volta e lembra os últimos 10 passos.
-- Hub Back button (3.85): one button in the header that names where it goes and remembers the last 10 steps.

local NOW = os.time()

local function setup(Mock, extra)
    local H = Mock.new({ locale = "ptBR" })
    local saved = { items = { fps = true }, hub = true, hubNew = true, startPending = false, mailLog = true, recipeLog = true }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:login(saved); H:event("PLAYER_ENTERING_WORLD", true, false)
    local db = H.ns.GetDB()
    local _, realm = H.ns.CurrentCharacter()
    db.chars[realm] = db.chars[realm] or {}
    db.chars[realm].Mira = { gold = 10, level = 42, t = NOW }
    rawget(db, "whereNames")[2318] = { n = "Couro Macio", q = 1, t = NOW }
    rawget(db, "whereNames")[2320] = { n = "Linha Grossa", q = 1, t = NOW }
    local wc = rawget(db, "whereChars"); wc[realm] = wc[realm] or {}
    wc[realm].Mira = { t = NOW, b = { [2318] = 20, [2320] = 3 }, k = {}, e = {} }
    wc[realm].Sumido = { t = NOW, b = { [2318] = 1 }, k = {}, e = {} } -- anotado, mas não está em chars
    rawget(db, "recipeNames")[900] = { n = "Bolsa de Couro", t = NOW }
    rawget(db, "recipeChars")[realm] = { Mira = { t = NOW, p = { [165] = { n = "Curtume", s = 180, m = 225, t = NOW, r = { [900] = 0 } } } } }
    rawget(db, "recipeMats")[900] = { t = NOW, m = { { i = 2318, q = 6 } } }
    H.ns.Recipes.Touch()
    return H, db, realm
end
local function back(H) return H.env.FarolHubHeadBack end
local function label(H) return back(H):IsShown() and H.strip(H:text(back(H))) or nil end
local function go(H) H:click(back(H)) end

return {
    { "step by step: list, item, recipes, character; the button names each place and Back undoes the path", function(T, Mock)
        for _, new in ipairs({ true, false }) do
            local H = setup(Mock, { hubNew = new }); local Hub = H.ns.Hub
            Hub.Open("shop"); T.eq(label(H), nil, "nothing to go back to"); H.ns.Recipes.SetPlan(900, 8); H.ns.Shop.Touch(); Hub.Refresh()
            Hub.Select("home"); Hub.Select("shop", "new"); H:click(H.env.FarolShopRow1)
            T.eq(H.ns.ItemSheet.Current(), 2318); T.eq(label(H), "< Lista de compras")
            H:click(H.env.FarolItemSheetGo_used); T.eq(Hub.Current(), "recipes"); T.eq(label(H), "< Couro Macio")
            go(H); T.eq(H.ns.ItemSheet.Current(), 2318); T.eq(Hub.Current(), "where"); T.eq(label(H), "< Lista de compras")
            -- o nome do personagem na ficha do item abre a ficha dele
            local hit
            for _, h in ipairs(H.env.FarolItemSheet.cards[1].farolHits) do if h:IsShown() and h.charName == "Mira" then hit = h end end
            for _, h in ipairs(H.env.FarolItemSheet.cards[1].farolHits) do T.ok(not h:IsShown() or h.charName ~= "Sumido", "only known characters") end
            T.ok(hit); H:click(hit); T.eq(H.ns.Sheet.Current(), "Mira"); T.eq(label(H), "< Couro Macio")
            H.ns.Where.Open("", "Mira"); T.eq(label(H), "< Mira")
            H.ns.ItemSheet.Open(2320); T.eq(label(H), "< Onde está o item")
            go(H); T.eq(H.ns.Where.Place().who, "Mira", "still only their items"); go(H); T.eq(H.ns.Sheet.Current(), "Mira")
            go(H); T.eq(H.ns.ItemSheet.Current(), 2318); go(H); T.eq(Hub.Current(), "shop"); T.eq(label(H), nil)
            T.eq(Hub.Back(), false)
        end
    end },

    { "the side bar starts a new path; sister tabs keep it; reopening the hub starts clean", function(T, Mock)
        local H = setup(Mock, { tradeLog = true }); local Hub = H.ns.Hub
        Hub.Open("home"); H:click(H.env.FarolHub.pages.home.cards[1]); T.eq(Hub.Current(), "goals"); T.eq(label(H), "< Início")
        H:click(H.env.FarolHubNavnotes); T.eq(Hub.Current(), "notes"); T.eq(label(H), nil)
        Hub.Select("profs"); T.eq(label(H), "< Anotações")
        for i = 1, 4 do local b = H.env["FarolHubTab" .. i]; if b.key == "recipes" then H:click(b) break end end
        T.eq(Hub.Current(), "recipes"); T.eq(label(H), "< Anotações", "tabs are not a step"); go(H); T.eq(Hub.Current(), "notes")
        Hub.Select("mail"); H.env.FarolHub:Hide(); Hub.Open("where"); T.eq(label(H), nil)
        H.ns.ItemSheet.Open(2318); T.eq(label(H), "< Onde está o item"); go(H); T.eq(H.ns.ItemSheet.Current(), nil)
        H.env.FarolHub:Hide(); H.ns.ItemSheet.Open(2318); T.eq(label(H), "< Onde está o item", "opened straight on the sheet")
        H.env.FarolHub:Hide(); H.ns.Sheet.Open("Mira"); T.eq(label(H), "< Personagens"); go(H); T.eq(H.ns.Sheet.Current(), nil)
        H.ns.Sheet.Open("Mira"); H:click(H.env.FarolSheetNext); go(H); T.eq(H.ns.Sheet.Current(), nil, "arrows are not steps")
    end },

    { "the list comes back as it was; search text and settings tab too", function(T, Mock)
        local H = setup(Mock); local Hub = H.ns.Hub
        Hub.Open("where"); local W = H.env.FarolWhere
        W.search:SetText("couro"); W.search._scripts.OnTextChanged(W.search, true)
        H.ns.ItemSheet.Open(2318); H.ns.Where.Open("linha"); go(H); T.eq(H.ns.ItemSheet.Current(), 2318); go(H)
        T.eq(W.search:GetText(), "couro"); T.eq(H.ns.Where.Place().query, "couro")
        T.eq(H.ns.ItemSheet.Current(), nil); H.ns.Search.Open("couro"); T.eq(Hub.Current(), "search"); T.eq(label(H), "< Onde está o item")
        H.ns.ItemSheet.Open(2318); H.ns.Search.Open("linha"); T.eq(label(H), "< Couro Macio"); go(H); go(H)
        T.eq(Hub.Current(), "search"); T.eq(H.ns.Search.Query(), "couro"); T.eq(H.env.FarolHubSearch:GetText(), "couro")
        H.ns.ItemSheet.Open(2318); H.ns.GetDB().hubSearch = false; Hub.Refresh(); T.eq(label(H), "< Onde está o item", "search off: skipped")
        H.ns.GetDB().hubSearch = true
        Hub.Select("settings", "new"); H.ns.OpenOptions("warnings"); Hub.Select("goals"); T.eq(label(H), "< Configurações")
        Hub.Select("settings", "keep"); H.ns.OpenOptions("general"); Hub.Select("goals", "keep"); go(H)
        T.eq(Hub.Current(), "settings"); T.eq(H.env.FarolOptions.detailControls.tab, "warnings")
    end },

    { "ten steps at most; forgotten characters and odd names never break it; nothing is saved", function(T, Mock)
        local H = setup(Mock); local Hub = H.ns.Hub; Hub.Open("home")
        for i = 1, 30 do Hub.Select(i % 2 == 0 and "goals" or "notes") end
        local n = 0; while Hub.Back() do n = n + 1 end
        T.eq(n, 10); T.eq(label(H), nil)
        Hub.Select("chars", "new"); H.ns.Sheet.Open("Mira"); Hub.Select("mail"); T.eq(label(H), "< Mira")
        H.ns.CharForget.Forget("Mira"); Hub.Refresh(); T.eq(label(H), "< Personagens"); go(H); T.ok(H.env.FarolHub.pages.chars.table:IsShown()); T.eq(label(H), nil)
        Hub.Select("goals", "new"); Hub.Select("nao_existe"); T.eq(Hub.Current(), "goals"); T.eq(label(H), nil)
        H.ns.ItemSheet.Open(999999); Hub.Select("mail"); T.ok(label(H)); T.ok(pcall(back(H):GetScript("OnEnter"), back(H)))
        H.ns.Where.NameOf = function() error("x") end; Hub.Refresh(); go(H); T.eq(H.ns.ItemSheet.Current(), 999999)
        for k in pairs(H.env.FarolDB) do T.hasnt(tostring(k):lower(), "trail") end
    end },

    { "separate windows have no path", function(T, Mock)
        local H = setup(Mock, { hub = false }); H:slash("onde"); H:slash("correio"); T.eq(back(H), nil); T.eq(H.ns.Hub.Back(), false)
        T.ok(H.env.FarolWhere:IsShown())
    end },
}
