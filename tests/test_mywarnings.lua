-- 3.75: "Seus avisos" (aba Avisos das Configurações, na Central)
local function open(Mock, warnings, locale, extra)
    local s = { items = { fps = true }, hub = true, hubNew = true, startPending = false, warnings = warnings }
    for k, v in pairs(extra or {}) do s[k] = v end
    local H = Mock.new({ locale = locale or "ptBR" }):login(s); H:update(1)
    H:slash("central"); H.ns.Hub.Select("settings")
    local set = H.env.FarolOptions.detailControls
    H:click(set.tabs.warnings)
    return H, set.warnings, set
end
local function names(set)
    local out = {}
    for _, row in ipairs(set.mwRows) do if row:IsShown() then out[#out + 1] = row.key end end
    return table.concat(out, " ")
end
local OFF = { durab = false, bags = false, talents = false, ranks = false, prof = false }
local function only(t) local w = {}; for k, v in pairs(OFF) do w[k] = v end; for k, v in pairs(t) do w[k] = v end; return w end

return {
    { "3.75 the tab opens on the warnings that are on; the usual screen is one click away and unchanged", function(T, Mock)
        local H, w, set = open(Mock)
        local p = set.pages.warnings.farolPanels
        T.eq(names(w), "durab bags talents ranks prof"); T.eq(H:text(p.wmine.title), "Avisos ligados (5)")
        T.ok(not w.durab:IsShown() and not w.ammo:IsShown() and not p.wgear.bg:IsShown() and not w.ammoRedBox:IsShown())
        T.ok(w.durabBox:IsShown() and w.mwRows[1].unit:IsShown() and w.sound:IsShown() and w.history:IsShown() and not w.test:IsShown())
        T.has(H:text(w.info), "Mude o número"); T.eq(H:text(w.mwRows[3].desc), "Quando você tem pontos para gastar")
        H:click(H.env.FarolMyWarnAll)
        T.ok(w.durab:IsShown() and w.ammoRedBox:IsShown() and p.wgear.bg:IsShown() and w.test:IsShown() and w.hubText.breaknote:IsShown())
        T.eq(names(w), ""); T.has(H:text(w.info), "Passe o mouse num aviso"); T.eq(H:text(w.ammoYellowLabel), "avisar com menos de")
        H:check(w.goals, true); H:click(H.env.FarolMyWarnBack); T.eq(names(w), "durab bags talents ranks prof goals")
    end },

    { "3.75 nothing turns on or off by opening it; the number is edited in place, bad values go back", function(T, Mock)
        local H, w = open(Mock, only({ durab = true, durabPct = 35, ammo = true }))
        local db = H.ns.GetDB().warnings
        T.eq(names(w), "durab ammo"); T.eq(w.durabBox:GetText(), "35")
        w.durabBox:SetText("40"); w.durabBox._scripts.OnEnterPressed(w.durabBox); T.eq(db.durabPct, 40)
        w.durabBox:SetText("9999"); w.durabBox._scripts.OnEnterPressed(w.durabBox); T.eq(db.durabPct, 40); T.eq(w.durabBox:GetText(), "40")
        w.ammoYellowBox:SetText("500"); w.ammoRedBox:SetText("100"); w.ammoRedBox._scripts.OnEnterPressed(w.ammoRedBox)
        T.eq(db.ammoYellow, 500); T.eq(db.ammoRed, 100)
        T.ok(w.ammoYellowBox:IsShown() and not w.reagYellowBox:IsShown() and not w.pauseBox:IsShown() and not w.pauseAnywhere:IsShown())
        for _, v in ipairs({ "add", "all", "mine" }) do H.ns.MyWarn.SetView(v) end
        T.eq(names(w), "durab ammo"); T.eq(db.bags, false)
    end },

    { "3.75 X turns off, Undo brings it back with the same limits; the quick buttons end the undo", function(T, Mock)
        local H, w = open(Mock, only({ bags = true, bagSlots = 7, pause = true, pauseMin = 90, pauseAnywhere = true }))
        T.eq(names(w), "bags pause"); T.ok(w.pauseAnywhere:IsShown())
        H:click(w.mwRows[2].remove); T.eq(names(w), "bags"); T.ok(not w.pauseBox:IsShown() and not w.pauseAnywhere:IsShown())
        T.eq(H:text(w.hubText.count), "Você desligou: pausa"); T.ok(w.mwUndo:IsShown())
        H:click(w.mwUndo); T.eq(names(w), "bags pause"); T.eq(w.pauseBox:GetText(), "90"); T.eq(H.ns.GetDB().warnings.pauseAnywhere, true)
        T.eq(H:text(w.hubText.count), "2 de 17 avisos ligados"); T.ok(not w.mwUndo:IsShown())
        H:click(w.mwRows[1].remove); T.eq(H.ns.GetDB().warnings.bagSlots, 7); H:click(w.allOff)
        T.ok(not w.mwUndo:IsShown() and w.mwEmpty:IsShown()); T.eq(H.ns.MyWarn.Undo(), false); T.eq(H.ns.GetDB().warnings.bags, false)
        H:click(w.recommended); T.eq(names(w), "durab bags talents ranks prof"); T.ok(not w.mwEmpty:IsShown())
        -- ligou de novo por outro caminho: nada a desfazer
        H:click(w.mwRows[1].remove); H.ns.Warnings.SetEnabled("durab", true); T.ok(not w.mwUndo:IsShown())
    end },

    { "3.75 add warning: groups with how many are off, one click turns on; unknown keys do nothing", function(T, Mock)
        local H, w = open(Mock)
        H:click(H.env.FarolMyWarnAddItem)
        T.eq(H:text(H.env.FarolMyWarnGroup1), "Equipamento e bolsas (2)"); T.eq(names(w), ""); T.ok(not w.durabBox:IsShown())
        T.eq(w.mwAddRows[1].key, "ammo"); T.eq(H:text(w.mwAddRows[1].desc), "Quando a munição passa do limite crítico")
        H:click(H.env.FarolMyWarnAddButton1); H:click(w.mwAddRows[1]); T.ok(w.mwEmpty:IsShown(), "group done")
        local db = H.ns.GetDB().warnings; T.ok(db.ammo and db.reag)
        H:click(H.env.FarolMyWarnGroup2); T.eq(#H.ns.MyWarn.Off(2), 6); T.eq(w.mwAddRows[5].key, "questValue")
        T.ok(not w.mwAddRows[5].example:IsShown(), "no popup, no example")
        H:click(H.env.FarolMyWarnGroup1); H:click(H.env.FarolMyWarnBack); H:click(H.env.FarolMyWarnAddItem)
        T.eq(H.ns.MyWarn.group, 2, "a finished group opens the next one")
        for _, bad in ipairs({ "sound", "durabPct", "popupW", "", "nope" }) do
            T.eq(H.ns.MyWarn.Add(bad), false); T.eq(H.ns.MyWarn.Remove(bad), false); T.eq(H.ns.MyWarn.Example(bad), false)
        end
        T.eq(H.ns.MyWarn.Add(nil), false); T.eq(db.sound, true)
        -- os grupos têm todos os avisos, uma vez cada
        local seen, n = {}, 0
        for _, g in ipairs(H.ns.MyWarn.GROUPS) do for _, k in ipairs(g[2]) do T.ok(not seen[k]); seen[k] = true; n = n + 1 end end
        for _, k in ipairs(H.ns.Warnings.TOGGLE_KEYS) do T.ok(seen[k], k) end
        T.eq(n, #H.ns.Warnings.TOGGLE_KEYS + 1)
    end },

    { "3.75 see example: the real popup and icon with your limit, marked as an example, never in the history", function(T, Mock)
        for _, locale in ipairs({ "ptBR", "enUS" }) do
            local H, w = open(Mock, only({ durab = true, durabPct = 20 }), locale)
            H.ns.Warnings.Respond(false) -- o aviso de verdade do login (15%)
            local saved = #H.env.FarolCharDB.warnHistory
            H:click(w.mwRows[1].example)
            local pop = H.env.FarolWarnPopup
            T.ok(pop:IsShown()); T.has(H.strip(H:text(pop.text)), "19%")
            T.has(H.strip(H:text(pop.text)), locale == "ptBR" and "(exemplo)" or "(example)")
            for _, g in ipairs(H.ns.MyWarn.GROUPS) do for _, key in ipairs(g[2]) do
                if H.ns.MyWarn.HasExample(key) then
                    T.eq(H.ns.MyWarn.Example(key), true, key)
                    local text = H.strip(H:text(pop.text))
                    T.ok(not text:find("warn_", 1, true) and not text:find("mw_", 1, true) and not text:find("%%[ds]"), key .. ": " .. text)
                    local want = H.ns.Warnings.KIND_ICON[(key == "ammo" or key == "reag") and "supply" or key]
                    T.eq(pop.farolKind._texture, want, key)
                end
                T.ok(H.ns.T("mw_d_" .. key) ~= "mw_d_" .. key, key)
            end end
            T.eq(#H.env.FarolCharDB.warnHistory, saved); T.ok(not pop.farolGroup, "one example at a time")
            H.ns.Warnings.Respond(false); T.ok(not pop:IsShown()); T.eq(names(w), "durab")
            H.ns.GetDB().warnings.bagSlots = 0; T.eq(H.ns.MyWarn.Example("bags"), true)
        end
    end },

    { "3.75 search and the bar gears open the right place; separate windows keep the usual menu", function(T, Mock)
        local H, w, set = open(Mock)
        H.ns.MyWarn.Focus("bags"); T.eq(H.ns.MyWarn.view, "mine")
        H.ns.MyWarn.Focus("water"); T.eq(H.ns.MyWarn.view, "add"); T.eq(H.ns.MyWarn.group, 4)
        H.ns.MyWarn.Focus("sound"); T.eq(H.ns.MyWarn.view, "all")
        H:click(set.gears.hearth); T.eq(H.ns.MyWarn.view, "add"); T.eq(H.ns.MyWarn.group, 2)
        H:click(set.gears.ammo); T.eq(H.ns.MyWarn.view, "all"); T.ok(w.ammoYellowBox:IsShown() and set.pages.warnings:IsShown())
        local S = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = false }); S:slash("aviso")
        local simple = S.env.FarolOptions.controls.warnings
        T.ok(simple.durab:IsShown() and simple.ammoRedBox:IsShown() and simple.test:IsShown() and simple.mwRows == nil)
        T.has(S:text(simple.info), "Tudo é opcional")
    end },
}
