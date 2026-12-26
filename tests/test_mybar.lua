-- 3.74: "Sua barra" (aba Itens da barra das Configurações, na Central)
local function open(Mock, saved, locale)
    local s = { items = { fps = true, zone = true, gold = true }, hub = true, hubNew = true, startPending = false }
    for k, v in pairs(saved or {}) do s[k] = v end
    local H = Mock.new({ locale = locale or "ptBR" }):login(s); H:update(1)
    H:slash("central"); H.ns.Hub.Select("settings")
    return H, H.env.FarolOptions.detailControls
end
local function names(H, set)
    local out = {}
    for _, row in ipairs(set.mbRows) do if row:IsShown() then out[#out + 1] = row.key end end
    return table.concat(out, " ")
end
local function shown(H) return table.concat((H.ns.MyBar.List()), " ") end

return {
    { "3.74 the tab opens on the list: only what is on the bar, in its order; checkboxes one click away", function(T, Mock)
        local H, set = open(Mock)
        T.eq(names(H, set), "fps zone gold"); T.eq(H:text(set.pages.bar.farolPanels.mbmine.title), "Na sua barra (3)")
        T.ok(not set.items.fps:IsShown() and not set.pages.bar.farolPanels.grp1.bg:IsShown(), "no checkboxes in the list")
        T.has(set.mbPreview.lines[1]._text, "fps"); T.eq(H:text(set.mbRows[1].desc), "Quadros por segundo")
        H:click(H.env.FarolMyBarAll)
        T.ok(set.items.fps:IsShown() and set.pages.bar.farolPanels.grp1.bg:IsShown()); T.eq(names(H, set), "")
        T.ok(not set.order:IsShown() and H.env.FarolMyBarBack:IsShown())
        H:check(set.items.ms, true); H:click(H.env.FarolMyBarBack)
        T.eq(names(H, set), "fps ms zone gold"); T.ok(set.order:IsShown())
    end },

    { "3.74 arrows skip hidden items; the bar follows; the ends do nothing", function(T, Mock)
        local H, set = open(Mock)
        T.eq(set.mbRows[1].up._disabled, true); T.eq(set.mbRows[3].down._disabled, true)
        H:click(set.mbRows[3].up); T.eq(names(H, set), "fps gold zone"); T.eq(shown(H), "fps gold zone")
        H:click(set.mbRows[1].down); T.eq(names(H, set), "gold fps zone")
        T.eq(H.ns.MyBar.Move("gold", -1), false); T.eq(H.ns.MyBar.Move("ms", 1), false, "hidden item")
        T.eq(#H.ns.GetDB().order, #H.ns.ITEM_ORDER)
        local seen = {}; for _, k in ipairs(H.ns.GetDB().order) do T.ok(not seen[k]); seen[k] = true end
        T.ok(H:bar():find("fps", 1, true) and true)
    end },

    { "3.74 X removes, Undo puts it back in the same place; only on the same bar; a preset takes over the undo", function(T, Mock)
        local H, set = open(Mock)
        H:click(set.mbRows[2].remove); T.eq(names(H, set), "fps gold")
        T.has(H:text(set.hint), "Você tirou da barra: Zona"); T.ok(set.mbUndo:IsShown())
        H:click(set.bars[2]); T.ok(not set.mbUndo:IsShown(), "another bar"); H:click(set.bars[1])
        H:click(set.mbUndo); T.eq(names(H, set), "fps zone gold"); T.ok(not set.mbUndo:IsShown())
        T.has(H:text(set.hint), "3 de 31 itens")
        H:click(set.mbRows[1].remove); H:click(set.packs[2])
        T.ok(not set.mbUndo:IsShown() and set.packUndo:IsShown()); T.eq(H.ns.MyBar.Undo(), false)
        H:click(set.packUndo); T.eq(names(H, set), "zone gold")
        -- voltou por outro caminho: nada a desfazer
        H:click(set.mbRows[1].remove); H.ns.SetItemVisible("zone", true); T.ok(not set.mbUndo:IsShown())
    end },

    { "3.74 add item: groups with how many are off, one click puts it at the end", function(T, Mock)
        local H, set = open(Mock)
        H:click(H.env.FarolMyBarAddItem)
        T.eq(H:text(H.env.FarolMyBarGroup1), "Desempenho (2)"); T.eq(names(H, set), "")
        T.eq(set.mbAddRows[1].key, "ms"); T.eq(H:text(set.mbAddRows[1].desc), "Latência: a maior entre local e mundo")
        H:click(H.env.FarolMyBarAddButton1); T.eq(shown(H), "fps zone gold ms"); T.eq(set.mbAddRows[1].key, "mem")
        H:click(set.mbAddRows[1]); T.eq(shown(H), "fps zone gold ms mem")
        T.ok(not set.mbAddRows[1]:IsShown()); T.has(H:text(set.mbEmpty), "Tudo deste grupo já está na barra.")
        H:click(H.env.FarolMyBarGroup6); T.ok(set.mbAddRows[8]:IsShown())
        T.eq(H.ns.MyBar.Add("fps"), false); T.eq(H.ns.MyBar.Add("nope"), false); T.eq(H.ns.MyBar.Add(nil), false)
        H:click(H.env.FarolMyBarBack); T.eq(names(H, set), "fps zone gold ms mem")
        H:click(H.env.FarolMyBarAddItem); T.eq(H.ns.MyBar.group, 6)
    end },

    { "3.74 empty bar, English, gear and search", function(T, Mock)
        local H, set = open(Mock, { items = { fps = true, clock = true } }, "enUS")
        T.eq(H:text(set.pages.bar.farolPanels.mbmine.title), "On your bar (2)")
        T.ok(not set.mbRows[1].gear:IsShown() and set.mbRows[2].gear:IsShown())
        H.ns.MyBar.Focus("hearth"); T.eq(H.ns.MyBar.view, "add"); T.eq(H.ns.MyBar.group, 2)
        H.ns.MyBar.Focus("fps"); T.eq(H.ns.MyBar.view, "mine")
        H:click(set.mbRows[1].remove); H:click(set.mbRows[1].remove)
        T.has(H:text(set.mbEmpty), "Your bar is empty"); T.ok(set.mbEmpty:IsShown()); T.has(H:text(set.mbPreview.lines[1]), "nothing to show")
        for _, key in ipairs(H.ns.ITEM_ORDER) do T.ok(#H.ns.MyBar.Short(key) > 4, key) end
        H.ns.SetItemVisible("clock", true); H:click(set.mbRows[1].gear)
        T.ok(H.env.FarolAlarms:IsShown(), "the gear opens the alarms")
    end },

    { "3.74 separate windows keep the usual menu; readings with errors never break the list; nothing new is saved", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ hub = false, items = { fps = true } }); H:slash("menu")
        T.ok(H.env.FarolOptions.controls.items.fps:IsShown()); T.eq(H.env.FarolMyBarAll, nil)
        local E, set = open(Mock)
        E.ns.ItemText = function() error("blocked") end
        E.ns.RefreshOptions(); E:update(1.1); T.eq(E:text(set.mbPreview.lines[1]), "--"); T.eq(names(E, set), "fps zone gold")
        E:event("PLAYER_LOGOUT")
        for k in pairs(E.env.FarolDB) do T.ok(not tostring(k):lower():find("mybar", 1, true)) end
    end },
}
