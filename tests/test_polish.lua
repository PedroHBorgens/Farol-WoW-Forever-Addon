-- 3.82: acabamento — Aparência em cartões na Central moderna, azul legível, "Apagar", caminhos de tela, textos-guia,
-- avisos repetidos numa linha e cabeçalho dos Alarmes na hora.
-- 3.82: polish — Appearance in cards, readable blue, one word for deleting, screen paths, hints, grouped warnings.

local function login(Mock, saved, locale)
    local H = Mock.new({ locale = locale or "ptBR" })
    local base = { items = { fps = true }, hub = true, hubNew = true, startPending = false }
    for k, v in pairs(saved or {}) do base[k] = v end
    H:login(base); H:event("PLAYER_ENTERING_WORLD", true, false); H:update(1)
    return H
end

return {
    { "Appearance: cards, switches and gold choice in the Modern hub; the usual window elsewhere; same options", function(T, Mock)
        local H = login(Mock); H:slash("aparencia")
        local A = H.env.FarolAppearance
        T.eq(A:GetWidth(), 640); T.eq(H:text(A.farolPanels.size.title), "Tamanho"); T.eq(H:text(A.farolPanels.hide.title), "Esconder a barra")
        T.ok(A.farolPanels.size.round, "rounded cards"); T.eq(H:text(A.scale.label), "Escala")
        T.eq(H.env.FarolAppOneLine.farolSkin, "primary"); T.eq(H.env.FarolAppOneColumn.farolSkin, "normal")
        H:click(H.env.FarolAppOneColumn); T.eq(H.env.FarolDB.barWidth, 1)
        T.eq(H.env.FarolAppOneColumn.farolSkin, "primary"); T.eq(H.env.FarolAppOneLine.farolSkin, "normal")
        for _, key in ipairs({ "border", "icons", "warnButton", "lootButton", "notesButton", "tooltipFull", "hideCombat", "hideInstance" }) do
            local check = H.env["FarolApp_" .. key]
            T.ok(check:IsShown() and check.farolTogOn, key .. " is a switch")
            local was = H.env.FarolDB[key] and true or false
            H:check(check, not was); T.eq(H.env.FarolDB[key] and true or false, not was, key)
        end
        H:click(H.env.FarolAppReset); T.eq(H.env.FarolDB.barWidth, 0); T.eq(H.env.FarolAppOneLine.farolSkin, "primary")
        -- trocar o visual com a janela aberta: volta à de sempre, e de novo aos cartões
        H.ns.Hub.SetLook(false)
        T.eq(A:GetWidth(), 520); T.eq(H:text(A.scale.label), "Escala:"); T.eq(H.env.FarolAppOneLine.farolSkin, nil)
        T.eq(H:text(H.env.FarolApp_lootButton.label), "Mostrar botão de saques"); T.ok(not H.env.FarolApp_lootButton.farolTogOn)
        T.ok(not A.farolPanels.size.title:IsShown(), "no card left behind")
        H.ns.Hub.SetLook(true); T.eq(A:GetWidth(), 640); T.ok(A.farolPanels.size.title:IsShown())
        H.ns.Hub.SetEnabled(false); T.eq(A:GetWidth(), 520, "separate windows: the usual one")
        for _, saved in ipairs({ { hubNew = false }, { hub = false } }) do
            local C = login(Mock, saved); C:slash("aparencia")
            T.eq(C.env.FarolAppearance:GetWidth(), 520); T.eq(C.env.FarolAppearance.farolPanels, nil, "never touched")
        end
    end },

    { "rare items: a lighter blue only on screen; the saved link and other colors stay", function(T, Mock)
        local H = login(Mock)
        local r, g, b = H.ns.ReadableColor(0, 0.44, 0.87); T.ok(r > 0.25 and g > 0.6 and b == 1)
        r, g, b = H.ns.ReadableColor(0.64, 0.21, 0.93); T.eq(r, 0.64); T.eq(g, 0.21); T.eq(b, 0.93)
        T.eq(H.ns.ReadableColor(nil), nil); T.eq(H.ns.ReadableLink(nil), nil)
        T.eq(H.ns.ReadableLink("|cnIQ3:|Hitem:1::|h[X]|h|r"), "|cff4da3ff|Hitem:1::|h[X]|h|r")
        T.eq(H.ns.ReadableLink("|cffa335ee|Hitem:1::|h[X]|h|r"), "|cffa335ee|Hitem:1::|h[X]|h|r")
        local link = "|cff0070dd|Hitem:8001::|h[Espada]|h|r"
        H:event("CHAT_MSG_LOOT", "Você recebe saque: " .. link .. "."); H:slash("saque")
        T.has(H.env.FarolLoot.rows[1].text._text, "4da3ff"); T.has(H.env.FarolCharDB.items[1].link, "0070dd")
        T.eq(H.env.FarolLoot.rows[1].link, H.env.FarolCharDB.items[1].link, "tooltip and buttons use the real link")
    end },

    { "screen paths follow the interface; delete buttons say the same word and 'apagar' works as a command", function(T, Mock)
        local H = login(Mock)
        T.eq(H.ns.MenuText("ligue em Menu > Barra"), "ligue em Configurações > Itens da barra")
        T.eq(H.ns.MenuText("Desligar ou ajustar: Menu > Avisos."), "Desligar ou ajustar: Configurações > Avisos.")
        T.eq(login(Mock, nil, "enUS").ns.MenuText("in Menu > Bar)"), "in Settings > Bar items)")
        T.eq(login(Mock, { hub = false }).ns.MenuText("ligue em Menu > Barra"), "ligue em Menu > Barra")
        for key, text in pairs(H.ns.STRINGS.pt) do
            if key:find("_clear$") then T.ok(not text:find("^Limpar"), key .. ": " .. text) end
        end
        H:event("CHAT_MSG_LOOT", "Você recebe saque: |cff1eff00|Hitem:8001::|h[Erva]|h|r.")
        H:slash("saque apagar"); T.eq(#H.env.FarolCharDB.items, 0)
    end },

    { "hints inside the empty boxes: quest search, goals and alarms; they leave when typing", function(T, Mock)
        local H = login(Mock, { questRecord = true })
        H:slash("concluidas"); H:slash("meta"); H:slash("alarme")
        for name, text in pairs({ FarolGoalGold = "ex.: 100", FarolGoalLevel = "ex.: 60", FarolAlarmHour = "hh",
                                  FarolAlarmMinute = "mm", FarolAlarmLabel = "nome (opcional)" }) do
            local box = H.env[name]
            T.eq(H:text(box.farolHint), text, name); T.ok(box.farolHint:IsShown(), name)
            box:SetText("12"); H.ns.UpdatePlaceholder(box); T.ok(not box.farolHint:IsShown(), name .. " typed")
        end
        local s = H.env.FarolCompletedSearch
        T.eq(s.farolHint._parent or s, s, "the hint belongs to the box (it was behind its background)")
        T.ok(#H:text(s.farolHint) > 3)
    end },

    { "history: equal warnings in a row share one line with the count; nothing saved changes", function(T, Mock)
        local H = login(Mock)
        local W = H.ns.Warnings
        local t = H.env.time()
        local list = { { text = "A", t = t - 5 * 86400 }, { text = "A", t = t - 60 }, { text = "A", t = t - 50 }, { text = "B", t = t - 40 }, { text = "A", t = t - 30 } }
        local g = W.HistoryGroups(list)
        T.eq(#g, 4); T.eq(g[1].n, 1); T.eq(g[2].text, "B"); T.eq(g[3].n, 2); T.eq(g[3].t, t - 50, "the newest time"); T.eq(g[4].n, 1, "another day is another line")
        T.eq(#W.HistoryGroups({}), 0)
        H.env.FarolCharDB.warnHistory = list; H:slash("historico")
        local rows = H.env.FarolWarnHistory.rows
        T.eq(H:text(rows[3]), "A (2x)"); T.eq(H:text(rows[1]), "A"); T.ok(#list == 5)
        list[#list + 1] = { text = string.rep("comprido ", 30), t = t - 20 }; list[#list + 1] = { text = string.rep("comprido ", 30), t = t - 10 }
        W.Refresh(); T.has(H:text(rows[1]), "(2x)", "a long text never hides the count")
    end },

    { "Alarms header changes at once when an alarm is added, switched off or deleted", function(T, Mock)
        local H = login(Mock); H:slash("alarme"); H:update(1)
        local state = H.env.FarolHubHead.state
        local none = H:text(state)
        H:slash("alarme add 07:30 Raide"); T.has(H:text(state), "07:30")
        H:slash("alarme del 1"); T.eq(H:text(state), none)
    end },

    { "Settings cards are rounded in the Modern hub and flat in the Classic one", function(T, Mock)
        for _, new in ipairs({ true, false }) do
            local H = login(Mock, { hubNew = new }); H:slash("menu")
            local set = H.env.FarolOptions.detailControls
            T.eq(set.pages.bar.farolPanels.barcard.new, new)
            T.eq(set.pages.bar.farolPanels.barcard.bg._alpha or 1, new and 0 or 1)
        end
    end },
}
