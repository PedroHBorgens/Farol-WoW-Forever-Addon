-- Nomes que abrem a ficha (3.86): na Central, nome com uma linha embaixo leva à ficha do item ou do personagem.
-- Names that open the sheet (3.86): in the hub, a name with a line under it opens the item or character sheet.

local NOW = os.time()
local LINK = "|cffffffff|Hitem:2318:0:0:0|h[Couro Macio]|h|r"

local function setup(Mock, extra)
    local H = Mock.new({ locale = "ptBR" })
    local saved = { items = { fps = true }, hub = true, hubNew = true, startPending = false, mailLog = true, recipeLog = true,
        checklist = true, tradeLog = true }
    for k, v in pairs(extra or {}) do saved[k] = v end
    H:login(saved, { items = { { link = LINK, count = 2, t = NOW } } }); H:event("PLAYER_ENTERING_WORLD", true, false)
    local db = H.ns.GetDB()
    local _, realm = H.ns.CurrentCharacter()
    db.chars[realm] = db.chars[realm] or {}
    db.chars[realm].Mira = { gold = 10, level = 42, t = NOW }
    rawget(db, "whereNames")[2318] = { n = "Couro Macio", q = 1, t = NOW }
    local wc = rawget(db, "whereChars"); wc[realm] = wc[realm] or {}
    wc[realm].Mira = { t = NOW, b = { [2318] = 20 }, k = {}, e = {} }
    rawget(db, "mailChars")[realm] = { Mira = { t = NOW, l = { { x = NOW + 5 * 86400, g = 100, i = { [2318] = 12 } } } } }
    rawget(db, "recipeNames")[900] = { n = "Bolsa de Couro", t = NOW }
    rawget(db, "recipeChars")[realm] = { Mira = { t = NOW, p = { [165] = { n = "Curtume", s = 180, m = 225, t = NOW, r = { [900] = 0 } } } } }
    rawget(db, "recipeMats")[900] = { t = NOW, m = { { i = 2318, q = 6 } } }
    rawget(db, "taskChars")[realm] = { Mira = { t = NOW, l = { { n = "Pesca" } } }, Sumido = { t = NOW, l = { { n = "Pesca" } } } }
    rawget(db, "profChars")[realm] = { Mira = { t = NOW, p = { { n = "Curtume", s = 180, m = 225 }, { n = "Pesca", s = 10, m = 75 } } } }
    H.ns.Recipes.Touch(); H.ns.Checklist.Touch(); H.ns.Trades.Touch()
    H.ns.Farm.Set(2318, "Couro Macio", 40)
    H.ns.Keep.Set(2318, "Couro Macio", "para depois")
    H:update(1)
    return H, db, realm
end

-- áreas de clique dos nomes que estão na tela (e a janela em que estão)
local function links(H)
    local out = {}
    for _, f in ipairs(H.frames) do
        if f.farolOverlay and f.kind and f.value ~= nil then
            local p, on = f, true
            while p do if p._shown == false then on = false end p = p._parent end
            if on then out[#out + 1] = f end
        end
    end
    return out
end
local function find(H, kind, value)
    for _, f in ipairs(links(H)) do if f.kind == kind and f.value == value then return f end end
end

return {
    { "items: loot, mail, kept, farm goals and recipe materials open the item sheet and Back returns", function(T, Mock)
        for _, new in ipairs({ true, false }) do
            local H = setup(Mock, { hubNew = new }); local Hub = H.ns.Hub
            local function check(key)
                Hub.Select(key, "new"); T.eq(Hub.Current(), key)
                if key == "mail" then H:click(H.env.FarolMailRow1) end
                if key == "recipes" then H:click(H.env.FarolRecipesRow1) end
                local link = find(H, "item", 2318)
                T.ok(link, key .. ": item link shown")
                H:click(link); T.eq(H.ns.ItemSheet.Current(), 2318, key); T.eq(Hub.Current(), "where", key)
                H:click(H.env.FarolHubHeadBack); T.eq(Hub.Current(), key, "back to " .. key)
            end
            Hub.Open("home")
            for _, key in ipairs({ "loot", "mail", "keep", "goals", "recipes" }) do check(key) end
        end
    end },
    { "characters: mail, checklist and account professions open the character sheet; unknown names have no link", function(T, Mock)
        local H = setup(Mock); local Hub = H.ns.Hub
        Hub.Open("home")
        for _, key in ipairs({ "mail", "checklist", "trades" }) do
            Hub.Select(key, "new")
            local link = find(H, "char", "Mira")
            T.ok(link, key .. ": character link shown"); T.eq(find(H, "char", "Sumido"), nil, key)
            H:click(link); T.eq(H.ns.Sheet.Current(), "Mira", key); T.eq(Hub.Current(), "chars")
            H:click(H.env.FarolHubHeadBack); T.eq(Hub.Current(), key)
        end
    end },
    { "the rest of the row does what it did: open the letter, edit the kept item, Shift + click links in chat", function(T, Mock)
        local H = setup(Mock); local Hub = H.ns.Hub
        Hub.Open("mail"); T.eq(find(H, "item", 2318), nil, "closed letter")
        H:click(H.env.FarolMailRow1); T.ok(find(H, "item", 2318), "open letter"); T.eq(Hub.Current(), "mail")
        H:click(H.env.FarolMailRow1); T.eq(find(H, "item", 2318), nil, "no line left over from the row before")
        Hub.Select("keep"); H:click(H.env.FarolKeepRow1); T.eq(Hub.Current(), "keep")
        Hub.Select("loot"); H.shift = true; H.clickedLink = nil
        H:click(find(H, "item", 2318)); T.eq(H.clickedLink, LINK); T.eq(Hub.Current(), "loot"); H.shift = false
        -- o tooltip do item continua e ganha a linha do clique
        local link = find(H, "item", 2318); H.env.GameTooltip:ClearLines(); link._scripts.OnEnter(link)
        T.ok(string.find(table.concat(H.env.GameTooltip.lines, "\n"), "abrir a ficha", 1, true))
        T.eq(H.env.GameTooltip.link, LINK)
        -- linha sem item (o nome some junto)
        H.ns.Loot.Clear(); Hub.Refresh(); T.eq(find(H, "item", 2318), nil)
    end },
    { "separate windows have no lines; bad values and game errors never break the screen", function(T, Mock)
        local H = setup(Mock, { hub = false })
        H.ns.Loot.ToggleWindow(); H:slash("correio"); H:slash("guardar"); H:slash("meta"); H:slash("checklist"); H:slash("profissoes")
        T.eq(#links(H), 0)
        local G = setup(Mock); local Hub = G.ns.Hub; Hub.Open("home")
        local Kit, p = Hub.Kit, G.env.CreateFrame("Button", nil, G.env.UIParent)
        local fs = p:CreateFontString(nil, "OVERLAY"); fs:SetText("x")
        for _, v in ipairs({ 0 / 0, 1 / 0, -1, 1.5, "2318", {}, true }) do Kit.Link(p, fs, "item", v); T.ok(not (fs.farolLink and fs.farolLink:IsShown())) end
        fs.GetStringWidth = function() error("blocked") end
        Kit.Link(p, fs, "item", 2318); T.ok(not (fs.farolLink and fs.farolLink:IsShown()))
        fs.GetStringWidth = function() return 0 / 0 end
        Kit.Link(p, fs, "item", 2318); T.ok(not (fs.farolLink and fs.farolLink:IsShown()))
        fs.GetStringWidth = function() return 90 end; fs:SetWidth(50)
        Kit.Link(p, fs, "item", 2318); T.eq(fs.farolLink:GetWidth(), 50, "never wider than the name's space")
        G.ns.CharDetails = function() error("blocked") end; G:update(1)
        Hub.Select("mail"); T.eq(Hub.Current(), "mail"); T.eq(find(G, "char", "Mira"), nil)
    end },
}
