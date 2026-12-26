-- Telas irmãs juntas (3.78): um botão na lateral por assunto e abas no alto da tela.
local LC = require("layout_check") -- mede os textos como o jogo
local function Login(Mock, db, locale)
    local H = Mock.new({ locale = locale or "ptBR" })
    db = db or {}
    db.items, db.hub, db.startPending = { fps = true }, true, false
    H:login(db); H:slash(locale == "enUS" and "hub" or "central"); H:update(1)
    return H
end
local function Tabs(H)
    local out = {}
    if not H.env.FarolHubTabs:IsShown() then return "" end
    for i = 1, 4 do
        local b = H.env["FarolHubTab" .. i]
        if b:IsShown() then out[#out + 1] = H.strip(H:text(b)) end
    end
    return table.concat(out, "|")
end

return {
    { "3.78: each subject has one side bar button and its tabs; every section is reachable", function(T, Mock)
        local undo = LC.Install()
        local ok, err = pcall(function()
        local H = Login(Mock, { hubAllNav = true })
        local Hub = H.ns.Hub
        T.eq(Tabs(H), "", "no tabs on Home")
        for _, key in ipairs({ "trades", "recipes", "shop", "checklist", "spend" }) do
            T.eq(H.env["FarolHubNav" .. key], nil, key .. " is a tab, not a button")
        end
        H:click(H.env.FarolHubNavprofs)
        T.eq(Tabs(H), "Este personagem|Todos os personagens|Receitas|Lista de compras")
        H:click(H.env.FarolHubNavtasks); T.eq(Tabs(H), "Este personagem|Todos os personagens")
        T.eq(H:text(H.env.FarolHubNavtimeline.text), "Ouro e progresso")
        H:click(H.env.FarolHubNavtimeline); T.eq(Tabs(H), "Linha do tempo|Gastos")
        H:click(H.env.FarolHubNavnotes); T.eq(Tabs(H), "", "gone in a section without sisters")
        -- toda seção está num grupo (ou presa no pé) pelo botão dela
        local seen = { [Hub.PINNED] = true }
        for _, group in ipairs(Hub.NAV_GROUPS) do for _, key in ipairs(group[2]) do seen[key] = true end end
        for _, section in ipairs(Hub.SECTIONS) do
            T.ok(seen[Hub.Leader(section.key)], section.key .. " reachable from the side bar")
            Hub.Select(section.key); T.eq(Hub.Current(), section.key)
            T.ok(H.env["FarolHubNav" .. Hub.Leader(section.key)].mark:IsShown(), section.key .. " lights its button")
        end
        local E = Login(Mock, {}, "enUS"); E:click(E.env.FarolHubNavprofs)
        T.eq(Tabs(E), "This character|All characters|Recipes|Shopping list")
        -- janela estreita: nomes curtos em vez de abas para fora
        local N = Login(Mock, { hubNew = true }); N.ns.Hub.SetSize(500, 600); N:click(N.env.FarolHubNavprofs)
        T.eq(Tabs(N), "Este|Todos|Receitas|Lista de compras")
        local last = N.env.FarolHubTab4
        T.ok(last._x + last:GetWidth() <= N.env.FarolHubTabs:GetWidth(), "the last tab ends inside")
        end)
        undo()
        if not ok then error(err, 0) end
    end },

    { "3.78: an off tab is dimmed, opens with the call to turn it on and never turns on by itself", function(T, Mock)
        local H = Login(Mock)
        H:click(H.env.FarolHubNavprofs); T.eq(H.ns.Hub.Current(), "profs")
        local tab = H.env.FarolHubTab3
        T.eq(tab.farolOff, true); T.eq(H.env.FarolHubTab1.farolOff, false)
        T.eq(H.env.FarolHubTab1.farolSkin, "primary"); T.eq(tab.farolSkin, "normal")
        H.env.GameTooltip.lines = {}; tab._scripts.OnEnter(tab)
        T.has(H.strip(table.concat(H.env.GameTooltip.lines, " ")), "Receitas · off")
        H:click(tab); T.eq(H.ns.Hub.Current(), "recipes"); T.eq(H.env.FarolDB.recipeLog, false, "rule 8")
        T.eq(tab.farolSkin, "primary"); T.eq(H.env.FarolHubTab1.farolSkin, "normal")
        T.ok(H.env.FarolRecipes.toggle:IsShown()); T.eq(H:text(H.env.FarolHubHead.title), "Receitas")
        H:click(H.env.FarolRecipes.toggle); H:update(1); T.eq(H.env.FarolDB.recipeLog, true)
        T.eq(H.env.FarolHubTab4.farolOff, false, "the shopping list comes with the recipe log")
    end },

    { "3.78: the button opens the last tab used (this session); commands and search go straight to the tab", function(T, Mock)
        local H = Login(Mock, { spendLog = true })
        local Hub = H.ns.Hub
        T.ok(H.env.FarolHubNavtimeline:IsShown(), "one tab on = the button stays")
        T.eq(H.env.FarolHubNavtimeline.farolOff, false)
        H:click(H.env.FarolHubNavtimeline); T.eq(Hub.Current(), "spend", "first time: the tab that is on")
        H:click(H.env.FarolHubTab1); H:click(H.env.FarolHubNavhome)
        H:click(H.env.FarolHubNavtimeline); T.eq(Hub.Current(), "timeline", "then the last one used")
        H:slash("checklist"); T.eq(Hub.Current(), "checklist"); T.eq(H.env.FarolHubTab2.farolSkin, "primary")
        H:click(H.env.FarolHubNavhome); H:click(H.env.FarolHubNavtasks); T.eq(Hub.Current(), "checklist")
        for key in pairs(H.env.FarolDB) do T.ok(not tostring(key):find("[Tt]ab$"), "nothing new saved") end
        local R = Login(Mock); T.ok(not R.env.FarolHubNavtimeline:IsShown(), "both off: leaves the compact side bar")
        R:click(R.env.FarolHubNavtasks); T.eq(R.ns.Hub.Current(), "tasks", "new session starts over")
    end },

    { "3.78: tabs take their strip from the data area; the window keeps its size, in both hubs", function(T, Mock)
        for _, new in ipairs({ true, false }) do
            local H = Login(Mock, { hubNew = new })
            local hub, Hub = H.env.FarolHub, H.ns.Hub
            local w, h, ch = hub:GetWidth(), hub:GetHeight(), hub.content:GetHeight()
            for _, key in ipairs({ "profs", "tasks", "checklist", "recipes" }) do
                Hub.Select(key)
                T.eq(hub:GetWidth(), w); T.eq(hub:GetHeight(), h); T.eq(hub.content:GetHeight(), ch - 26, key)
            end
            local f = H.env.FarolRecipes
            T.ok(f:GetHeight() * f:GetScale() <= hub.content:GetHeight(), "the docked screen fits below the tabs")
            local p = hub.pages.profs; Hub.Select("profs")
            T.ok(p:GetHeight() * p:GetScale() <= hub.content:GetHeight() + 1, "so does Professions")
            Hub.Select("notes"); T.eq(hub.content:GetHeight(), ch, "back to the whole area")
            Hub.SetCollapsed(true); Hub.Select("tasks"); T.ok(H.env.FarolHubTabs:IsShown())
        end
        local S = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = false })
        S:slash("receitas"); T.ok(S.env.FarolRecipes:IsShown()); T.eq(S.env.FarolHub, nil, "separate windows: as before")
    end },
}
