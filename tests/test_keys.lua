-- 3.87: teclas de atalho da Central e da Busca
local function login(Mock, extra, locale)
    local s = { items = { fps = true }, hub = true, hubNew = true, startPending = false }
    for k, v in pairs(extra or {}) do s[k] = v end
    local H = Mock.new({ locale = locale or "ptBR" }):login(s); H:update(1)
    return H
end
local function bind(H, hub, search)
    H.env.GetBindingKey = function(a) if a == "FAROL_HUB" then return hub elseif a == "FAROL_SEARCH" then return search end end
end
local function general(H)
    if not H.ns.Hub.Current() then H.ns.Hub.Open("home") end
    H.ns.Hub.Select("settings")
    local set = H.env.FarolOptions.detailControls
    H:click(set.tabs.general); H.ns.MySet.Focus("keys")
    return set
end
local function tip(H)
    H.env.GameTooltip.lines = {}
    H.env.Farol_OnAddonCompartmentEnter(nil, H.env.UIParent)
    return table.concat(H.env.GameTooltip.lines, "\n")
end

return {
    { "3.87 the hub key opens on Home and closes; the bindings are listed in the game", function(T, Mock)
        local H = login(Mock)
        H.env.Farol_ToggleHub(); T.eq(H.ns.Hub.Current(), "home")
        H.ns.Hub.Select("notes"); H.env.Farol_ToggleHub(); T.eq(H.ns.Hub.Current(), nil, "same key closes")
        H.env.Farol_ToggleHub(); T.eq(H.ns.Hub.Current(), "home")
        H.shift = true; H.env.Farol_ToggleHub(); T.eq(H.ns.Hub.Current(), nil, "a key with Shift does the same")
        for _, n in ipairs({ "HUB", "SEARCH" }) do T.ok(#H.env["BINDING_NAME_FAROL_" .. n] > 10) end
        local f = io.open("Farol/Bindings.xml", "r"); local xml = f:read("*a"); f:close()
        for name, fn in pairs({ FAROL_HUB = "Farol_ToggleHub()", FAROL_SEARCH = "Farol_OpenSearch()", FAROL_NOTES = "Farol_ToggleNotes()",
            FAROL_WARN_HISTORY = "Farol_ToggleWarnHistory()" }) do
            T.has(xml, 'name="' .. name .. '"'); T.has(xml, fn)
        end
        local _, heads = string.gsub(xml, 'header="FAROL"', ""); T.eq(heads, 1); T.hasnt(xml, "default=")
    end },

    { "3.87 the search key puts the cursor in the box, never in the same frame", function(T, Mock)
        local H = login(Mock)
        H.env.Farol_OpenSearch(); T.eq(H.ns.Hub.Current(), "home")
        local box = H.env.FarolHubSearch
        T.ok(not box:HasFocus(), "the key's own letter is not typed")
        H:update(0.02); H:update(0.02); T.ok(box:HasFocus())
        local names = table.concat(H.ns.TickingNames(), ","); T.hasnt(names, "Keys")
        box:ClearFocus(); H.ns.Hub.Select("notes"); H.env.Farol_OpenSearch(); H:update(0.02); H:update(0.02)
        T.eq(H.ns.Hub.Current(), "notes", "already open: stays on the screen"); T.ok(box:HasFocus())
        box:ClearFocus(); H.env.Farol_OpenSearch(); H.env.Farol_ToggleHub(); H:update(0.02); H:update(0.02)
        T.ok(not box:HasFocus(), "closed before the focus"); T.eq(H.ns.Hub.Current(), nil)
    end },

    { "3.87 separate windows and search off", function(T, Mock)
        local H = login(Mock, { hub = false })
        H.env.Farol_ToggleHub(); T.ok(H.env.FarolOptions:IsShown(), "opens Farol's menu"); T.eq(H.ns.Hub.Current(), nil)
        local n = #H.msgs; H.env.Farol_OpenSearch(); T.eq(#H.msgs, n + 1); T.has(H.msgs[#H.msgs], "/farol central ligar")
        T.eq(H.ns.Hub.Current(), nil)
        H = login(Mock, { hubSearch = false }); n = #H.msgs
        H.env.Farol_OpenSearch(); T.has(H.msgs[#H.msgs], "desligada"); T.eq(H.ns.Hub.Current(), nil)
        H = login(Mock, { hub = false }, "enUS"); H.env.Farol_OpenSearch(); T.has(H.msgs[#H.msgs], "/farol hub on")
        H:slash("hub on"); T.ok(H.ns.Hub.Enabled(), "the command in the message works")
        H = login(Mock, { hub = false }); H:slash("central ligar"); T.ok(H.ns.Hub.Enabled())
    end },

    { "3.87 Settings and the minimap button show the chosen keys", function(T, Mock)
        local H = login(Mock)
        T.eq(H:text(general(H).keys), "Teclas: Central = nenhuma, Busca = nenhuma"); T.hasnt(tip(H), "Tecla:")
        bind(H, "CTRL-F", "F8"); H.env.GetBindingText = function(k) return k == "CTRL-F" and "Ctrl-F" or k end
        H.ns.RefreshOptions(); T.eq(H:text(general(H).keys), "Teclas: Central = Ctrl-F, Busca = F8"); T.has(tip(H), "Tecla: Ctrl-F")
        H = login(Mock, nil, "enUS"); bind(H, "F7"); T.eq(H:text(general(H).keys), "Keys: Hub = F7, Search = none")
        local r = H.ns.Search.Run("key bindings"); local found
        for _, card in ipairs(r.cards) do for _, e in ipairs(card.list) do if e.text == "Key bindings" then found = e end end end
        T.ok(found, "Search finds it"); found.go(); T.eq(H.ns.MySet.group, 4)
    end },

    { "3.87 strange answers from the game never break anything", function(T, Mock)
        local H = login(Mock)
        for _, v in ipairs({ 0 / 0, true, "", {}, "|cffff0000", string.rep("x", 500), "\n" }) do
            H.env.GetBindingKey = function() return v end
            T.ok(type(H.ns.Keys.Line()) == "string"); T.hasnt(H.ns.Keys.Line(), "|"); T.ok(#H.ns.Keys.Line() < 200); tip(H)
        end
        H.env.GetBindingKey = function() error("x") end; T.eq(H.ns.Keys.Of("FAROL_HUB"), nil)
        bind(H, "F7"); H.env.GetBindingText = function() error("x") end; T.eq(H.ns.Keys.Of("FAROL_HUB"), "F7")
        H.env.GetBindingText = function() return 5 end; T.eq(H.ns.Keys.Of("FAROL_HUB"), "F7")
        H.env.GetBindingKey = nil; T.eq(H.ns.Keys.Of("FAROL_HUB"), nil)
    end },
}
