-- 3.77: aba Geral da Central por assunto
local function open(Mock, extra, locale)
    local s = { items = { fps = true }, hub = true, hubNew = true, startPending = false }
    for k, v in pairs(extra or {}) do s[k] = v end
    local H = Mock.new({ locale = locale or "ptBR" }):login(s); H:update(1)
    H:slash("central"); H.ns.Hub.Select("settings")
    local set = H.env.FarolOptions.detailControls
    H:click(set.tabs.general)
    return H, set
end
-- Toda opção da aba Geral de sempre, pelo nome do controle
local CONTROLS = { "appearanceAll", "colorblind", "chat", "summary", "summaryNow", "barClick", "serverTime", "goldTotal", "sources",
    "minimap", "minimapLock", "hub", "hubSearch", "hubAllNav", "keys", "pflAccount", "pflChar", "copy", "share", "reset", "sessionReset", "forget" }

return {
    { "3.77 five subjects; only the open one shows, and no option is missing", function(T, Mock)
        local H, set = open(Mock)
        local seen = {}
        T.eq(#H.ns.MySet.GROUPS, 5)
        for g = 1, 5 do
            H:click(H.env["FarolMySetGroup" .. g])
            T.eq(H.env["FarolMySetGroup" .. g].farolSkin, "primary"); T.eq(H.env["FarolMySetGroup" .. (g % 5 + 1)].farolSkin, "normal")
            for _, key in ipairs(CONTROLS) do
                if set[key]:IsShown() then T.eq(seen[key], nil, key .. " in one subject only"); seen[key] = g end
            end
            for key, row in pairs(set.msRows) do T.eq(row.desc:IsShown(), H.ns.MySet.GroupOf(key) == g, key) end
        end
        for _, key in ipairs(CONTROLS) do T.ok(seen[key], "missing: " .. key) end
        T.eq(seen.forget, 5); T.eq(set.forget.farolSkin, "danger"); T.ok(not set.profile:IsShown() and not set.forgetHint:IsShown())
        for _, key in ipairs({ "colorblind", "forget" }) do T.eq(seen[key], H.ns.MySet.GroupOf(key)) end
    end },

    { "3.77 every option explains itself, in both languages", function(T, Mock)
        for _, loc in ipairs({ "ptBR", "enUS" }) do
            local H, set = open(Mock, nil, loc)
            for key, row in pairs(set.msRows) do
                local text = H:text(row.desc)
                T.ok(#text > 15 and not text:find("gen_", 1, true) and not text:find("%s", 1, true), loc .. " " .. key .. ": " .. text)
            end
        end
        local H, set = open(Mock)
        T.eq(H:text(set.msRows.lang.desc), "Auto = o idioma do jogo (Português).")
        T.has(H:text(set.msRows.profile.desc), "iguais em todos")
        H:click(set.pflChar); T.eq(H.env.FarolCharDB.profile, "char"); T.eq(set.pflChar.farolSkin, "primary")
        T.has(H:text(set.msRows.profile.desc), "Só este personagem"); H:click(set.pflAccount); T.eq(H.env.FarolCharDB.profile, "account")
    end },

    { "3.77 opening and browsing changes no option; the controls still work", function(T, Mock)
        local H, set = open(Mock)
        local db = H.ns.GetDB()
        local keys = { "colorblind", "serverTime", "goldTotal", "summary", "sources", "barClick", "hub", "hubSearch", "hubAllNav", "lang", "chatWindow" }
        local before = {}
        for _, k in ipairs(keys) do before[k] = db[k] end
        for g = 1, 5 do H.ns.MySet.SetGroup(g) end
        H.ns.MySet.SetGroup(99); H.ns.MySet.SetGroup(nil); T.eq(H.ns.MySet.group, 5, "unknown subject ignored")
        for _, k in ipairs(keys) do T.eq(db[k], before[k], k) end
        H:check(set.serverTime, true); T.eq(db.serverTime, true); T.eq(H.env.FarolOptions.controls.serverTime._checked, true)
        H:click(set.langs.en); T.eq(H:text(H.env.FarolMySetGroup1), "Appearance"); T.eq(set.langs.en.farolSkin, "primary")
        local n = #H.msgs; H:click(set.summaryNow); T.ok(#H.msgs > n, "summary in the chat")
    end },

    { "3.77 'forget' still asks for a second click", function(T, Mock)
        local H, set = open(Mock); H.ns.MySet.SetGroup(5)
        H:click(set.forget); T.eq(H:text(set.forget), "Clique de novo para confirmar")
        H.ns.MySet.SetGroup(1); H.ns.MySet.SetGroup(5)
        T.eq(H:text(set.forget), "Esquecer personagens", "changing the subject cancels"); T.eq(set.forget.confirmAt, nil)
    end },

    { "3.77 Search opens the option's subject", function(T, Mock)
        local H = open(Mock)
        local MS = H.ns.MySet
        for key, g in pairs({ colorblind = 1, lang = 2, minimap = 3, hubSearch = 4, share = 5, nada = 1 }) do
            MS.Focus(key); T.eq(MS.group, g, key)
        end
        for _, loc in ipairs({ { "ptBR", "daltonismo", 1 }, { "enUS", "server time", 3 } }) do
            local S = Mock.new({ locale = loc[1] }):login({ items = { fps = true }, hub = true, startPending = false }); S:update(1)
            S:slash("central"); S.ns.MySet.group = 5
            local r = S.ns.Search.Run(loc[2])
            local went
            for _, card in ipairs(r.cards) do
                for _, e in ipairs(card.list) do
                    if not went and tostring(e.sub):find(loc[1] == "ptBR" and "Geral" or "General") then e.go(); went = true end
                end
            end
            T.ok(went, "found by Search"); T.eq(S.ns.MySet.group, loc[3])
            T.eq(S.env.FarolOptions.detailControls.tab, "general")
        end
    end },

    { "3.77 separate windows keep the usual menu", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = false }); H:update(1); H:slash("menu")
        local set = H.env.FarolOptions.controls; H:click(set.tabs.general)
        T.eq(set.msRows, nil); T.eq(set.pflAccount, nil); T.ok(set.profile:IsShown() and set.langHeader:IsShown() and set.forget:IsShown())
        T.eq(H.env.FarolMySetGroup1, nil)
    end },
}
