-- 3.76: clicar num item da barra abre a tela dele
local ALL = {}
for _, k in ipairs({ "fps", "zone", "gold", "session", "goldh", "quests", "qdone", "prof", "rep", "goals", "farm", "tasks", "notes",
    "keep", "run", "clock", "bags", "junk", "durab", "ammo", "hearth", "xp", "reset" }) do ALL[k] = true end
local function login(Mock, extra, locale)
    local s = { items = ALL, hub = true, hubNew = true, startPending = false }
    for k, v in pairs(extra or {}) do s[k] = v end
    local H = Mock.new({ locale = locale or "ptBR" }):login(s); H:update(1)
    return H
end
local function cellOf(H, key)
    for _, fs in ipairs(H.env.FarolFrame._fontStrings) do
        if fs.farolKey == key and fs.hover and fs.hover:IsShown() then return fs end
    end
end
local function click(H, key)
    local hover = assert(cellOf(H, key), "no cell: " .. key).hover
    hover._scripts.OnMouseDown(hover, "LeftButton"); hover._scripts.OnMouseUp(hover, "LeftButton")
end
local function tip(H, key)
    local hover = cellOf(H, key).hover
    H.env.GameTooltip.lines = {}
    hover._scripts.OnEnter(hover)
    return H.strip(table.concat(H.env.GameTooltip.lines, " / "))
end
local function warnTab(H) return H.env.FarolOptions.detailControls end

return {
    { "3.76 each item opens its section; the same item closes it", function(T, Mock)
        local H = login(Mock, { perfLog = true }); local Hub = H.ns.Hub -- 3.88: FPS abre Desempenho só ligado
        for item, section in pairs({ fps = "perf", gold = "chars", goals = "goals", tasks = "tasks", notes = "notes", clock = "alarms",
            bags = "where", quests = "quests", prof = "profs", durab = "settings" }) do
            if cellOf(H, item) then
                click(H, item); T.eq(Hub.Current(), section, item)
                click(H, item); T.eq(Hub.Current(), nil, item .. " closes")
            end
        end
        T.ok(cellOf(H, "gold") and cellOf(H, "goals") and cellOf(H, "clock") and cellOf(H, "durab"), "the usual items are on the bar")
        click(H, "clock"); click(H, "notes"); T.eq(Hub.Current(), "notes", "another item goes there")
        for item, key in pairs(H.ns.BarClick.SECTION) do
            local kind, target = H.ns.BarClick.Target(item)
            T.eq(kind, "section", item); T.ok(H.ns.STRINGS.en["hub_" .. target] and H.ns.STRINGS.pt["hub_" .. target], item)
            T.ok(H.ns.TIP_SECTIONS[item], "a real bar item: " .. item)
        end
    end },

    { "3.76 gold goes to what the player uses", function(T, Mock)
        for _, c in ipairs({ { {}, "chars" }, { { timeline = true }, "timeline" }, { { timeline = true, spendLog = true }, "spend" } }) do
            local H = login(Mock, c[1]); click(H, "gold"); T.eq(H.ns.Hub.Current(), c[2])
        end
    end },

    { "3.76 warnings open on the new list, on that warning, and turn nothing on", function(T, Mock)
        local H = login(Mock); local db = H.ns.GetDB()
        click(H, "durab"); T.eq(warnTab(H).tab, "warnings"); T.eq(H.ns.MyWarn.view, "mine")
        H.ns.BarClick.Open("hearth"); T.eq(H.ns.Hub.Current(), "settings", "another warning stays open"); T.eq(H.ns.MyWarn.view, "add")
        T.eq(db.warnings.hearthReady, false)
        H.ns.BarClick.Open("hearth"); T.eq(H.ns.Hub.Current(), nil)
        H.ns.BarClick.Open("rep"); T.eq(H.ns.Hub.Current(), "reps"); T.eq(db.repLog, false, "an off section is only opened")
    end },

    { "3.76 dragging, other buttons, items without a screen, combat and the option: nothing opens", function(T, Mock)
        local H = login(Mock); local Hub = H.ns.Hub
        local hover = cellOf(H, "gold").hover; local s = hover._scripts
        s.OnMouseDown(hover, "LeftButton"); s.OnDragStart(hover); s.OnMouseUp(hover, "LeftButton"); s.OnDragStop(hover); T.eq(Hub.Current(), nil, "drag, mouse up first")
        s.OnMouseDown(hover, "LeftButton"); s.OnDragStart(hover); s.OnDragStop(hover); s.OnMouseUp(hover, "LeftButton"); T.eq(Hub.Current(), nil, "drag, stop first")
        s.OnMouseUp(hover, "LeftButton"); T.eq(Hub.Current(), nil, "no press")
        s.OnMouseDown(hover, "MiddleButton"); s.OnMouseUp(hover, "MiddleButton"); T.eq(Hub.Current(), nil)
        local other = cellOf(H, "clock").hover
        s.OnMouseDown(hover, "LeftButton"); other._scripts.OnMouseUp(other, "LeftButton"); T.eq(Hub.Current(), nil, "released on another item")
        click(H, "fps"); T.eq(Hub.Current(), nil)
        local real = H.env.InCombatLockdown
        H.env.InCombatLockdown = function() return true end
        click(H, "gold"); T.eq(Hub.Current(), nil, "combat"); T.hasnt(tip(H, "gold"), "Clique: abrir")
        H.env.InCombatLockdown = function() error("blocked") end
        T.eq(H.ns.BarClick.Open("gold"), false, "unknown counts as combat")
        H.env.InCombatLockdown = real
        H.ns.BarClick.SetEnabled(false)
        click(H, "gold"); T.eq(Hub.Current(), nil, "off"); T.hasnt(tip(H, "gold"), "Clique: abrir")
        T.eq(H.ns.BarClick.Target(nil), nil); T.eq(H.ns.BarClick.Target("nada"), nil)
    end },

    { "3.76 the tooltip says where the click goes, in both languages", function(T, Mock)
        local H = login(Mock)
        T.has(tip(H, "gold"), "Clique: abrir Personagens · Shift: mais"); T.has(tip(H, "durab"), "Clique: ver o aviso · Shift: mais")
        H.shift = true; T.has(tip(H, "gold"), "Clique: abrir Personagens."); T.has(tip(H, "durab"), "Clique: ver o aviso deste item."); H.shift = false
        T.hasnt(tip(H, "fps"), "Clique: ")
        T.has(tip(login(Mock, nil, "enUS"), "clock"), "Click: open Alarms · Shift: more")
    end },

    { "3.76 separate windows: the item's own window, or no click at all", function(T, Mock)
        local H = login(Mock, { hub = false })
        click(H, "notes"); T.ok(H.env.FarolNotes:IsShown()); T.ok(not H.env.FarolNotes.farolDocked)
        click(H, "notes"); T.ok(not H.env.FarolNotes:IsShown())
        T.eq(H.ns.BarClick.Open("gold"), false); T.hasnt(tip(H, "gold"), "Clique: abrir"); T.eq(H.ns.BarClick.Target("prof"), nil)
        click(H, "durab"); T.eq(H.env.FarolOptions.controls.tab, "warnings"); T.ok(H.env.FarolOptions:IsShown())
        click(H, "durab"); T.ok(not H.env.FarolOptions:IsShown())
        local S = login(Mock, { hub = false, spendLog = true, tradeLog = true })
        click(S, "gold"); T.ok(S.env.FarolSpend:IsShown()); S.ns.BarClick.Open("prof"); T.ok(S.env.FarolTrades:IsShown())
    end },

    { "3.76 on for everyone, validated, one checkbox in both menus, and shared settings carry it", function(T, Mock)
        T.eq(login(Mock).ns.GetDB().barClick, true, "update"); T.eq(login(Mock, { barClick = false }).ns.GetDB().barClick, false, "kept off")
        T.eq(login(Mock, { barClick = "x" }).ns.GetDB().barClick, true, "bad value")
        local H = login(Mock); H:slash("central"); H.ns.Hub.Select("settings")
        local set = warnTab(H); H:click(set.tabs.general)
        T.eq(H:text(set.barClick.label), "Clicar num item abre a tela dele"); T.eq(set.barClick._checked, true)
        H:check(set.barClick, false); T.eq(H.ns.GetDB().barClick, false); T.eq(H.env.FarolOptions.controls.barClick._checked, false, "synced")
        T.eq(H.ns.ShareCore.Collect().general.barClick, false)
    end },

    { "3.76 a new install still gets the Features page the first time it opens the hub from the bar", function(T, Mock)
        local H = Mock.new():login(); H:update(1)
        T.eq(H.ns.GetDB().startPending, true)
        H.ns.BarClick.Open("notes"); T.eq(H.ns.Hub.Current(), "notes")
        H.ns.Hub.Frame():Hide()
        H.env.FarolFrame._scripts.OnMouseUp(H.env.FarolFrame, "RightButton"); T.eq(H.ns.Hub.Current(), "start")
    end },
}
