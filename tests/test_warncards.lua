-- 3.81: avisos com vários itens = título com a contagem e uma linha por item; Central moderna com moldura e botões dela.
-- Warnings with several items: a counted title and one line per item; the Modern hub's frame and buttons.

local function login(Mock, saved, locale, profs)
    local H = Mock.new({ locale = locale or "ptBR" })
    H.durability = { [1] = { 100, 100 } }
    H.profs = profs or { { "Culinária", 225, 225, false }, { "Pesca", 150, 150, false } }
    local base = { items = { fps = true }, hub = true, hubNew = true, startPending = false, warnings = { prof = true, durab = true } }
    for k, v in pairs(saved or {}) do base[k] = v end
    H:login(base); H:event("PLAYER_ENTERING_WORLD", true, false); H:update(1); H:update(5)
    return H
end
local function lines(H, owner)
    local out = {}
    for _, l in ipairs(owner.farolCard and owner.farolCard.lines or {}) do
        if l.name:IsShown() then out[#out + 1] = H.strip(H:text(l.name)) .. "|" .. (l.value:IsShown() and H:text(l.value) or "") end
    end
    return table.concat(out, ";")
end
local function many(n)
    local rows = {}
    for i = 1, n do rows[i] = { name = "Item " .. i, value = i, icon = 100 + i } end
    return rows
end

return {
    { "two capped professions: one line each, the count in the title, the sentence in chat and history", function(T, Mock)
        for _, new in ipairs({ true, false }) do
            local H = login(Mock, { hubNew = new })
            local P = H.env.FarolWarnPopup
            T.ok(P and P:IsShown())
            T.eq(H:text(P.text), "2 profissões no máximo do treinamento")
            T.eq(lines(H, P), "Culinária|225/225;Pesca|150/150")
            T.eq(H:text(P.farolCard.hint), "Procure um instrutor para continuar subindo.")
            T.eq(P.farolCard.lines[1].icon._texture, 136248, "the game's own icon")
            local hist = H.env.FarolCharDB.warnHistory
            T.has(hist[#hist].text, "Culinária 225/225, Pesca 150/150 no máximo do treinamento")
            T.eq(P.remind.farolSkin, new and "primary" or nil, "buttons follow the look")
            T.eq(P.farolPop ~= nil, new, "rounded frame only in the Modern hub")
        end
        local E = login(Mock, nil, "enUS", { { "Cooking", 150, 150, false } })
        T.eq(E:text(E.env.FarolWarnPopup.text), "1 profession at the training limit")
    end },

    { "separate windows: the usual sentence and game buttons, no cards", function(T, Mock)
        local H = login(Mock, { hub = false })
        local P = H.env.FarolWarnPopup
        T.has(H:text(P.text), "Culinária 225/225, Pesca 150/150"); T.eq(P.farolCard, nil); T.eq(P.remind.farolSkin, nil)
    end },

    { "a warning without items after one with items leaves no lines behind; several warnings keep their own lines", function(T, Mock)
        local H = login(Mock)
        local W, P = H.ns.Warnings, H.env.FarolWarnPopup
        W.Notice("Bolsas quase cheias: 2 espaços livres.", "bags")
        T.ok(P.farolGroup); T.eq(lines(H, P), "", "single layout cleared")
        T.eq(lines(H, P.rows[1]), "Culinária|225/225;Pesca|150/150"); T.eq(lines(H, P.rows[2]), "")
        T.eq(P.rows[1].silence.farolSkin, "normal")
        T.ok(P.rows[1].text:GetWidth() > 400, "the text uses the whole width (buttons below)")
        T.ok(P.rows[2].farolSep:IsShown() and not P.rows[1].farolSep)
        H:click(P.rows[1].silence) -- sobra o das bolsas
        T.ok(not P.farolGroup); T.eq(lines(H, P), ""); T.has(H:text(P.text), "Bolsas quase cheias")
        H:click(P.silence); T.ok(not P:IsShown())
    end },

    { "more than 5 items: '+ N' and the whole list on hover; bad icons and long names never break it", function(T, Mock)
        local H = login(Mock, nil, nil, {})
        local W = H.ns.Warnings; W.Respond(false)
        W.Example("frase", "supply", W.Card("supply", many(8)))
        local P = H.env.FarolWarnPopup
        T.eq(select(2, lines(H, P):gsub(";", "")), 4, "5 lines"); T.has(H:text(P.farolCard.hint), "+ 3 · ")
        H.env.GameTooltip.lines = {}; P._scripts.OnEnter(P)
        T.has(table.concat(H.env.GameTooltip.lines, " / "), "Item 8")
        local card = W.Card("prof", { { name = string.rep("Nome ", 40), value = "1/2", icon = 0 / 0 }, { icon = {} }, { name = "x", icon = -1 } })
        T.eq(card.rows[1].icon, nil); T.eq(card.rows[2].icon, nil); T.eq(card.rows[2].name, ""); T.eq(card.rows[3].icon, nil)
        W.Example("frase", "prof", card); T.has(lines(H, P), "|1/2;") -- o corte com "..." é medido no test_textfit
        T.eq(W.Card("prof", {}), nil); T.eq(#W.Card("supply", many(300)).rows, 20, "at most 20 kept")
        T.eq(W.Card("supply", many(300)).total, 300)
    end },

    { "changing the look with the popup open redraws it, and back", function(T, Mock)
        local H = login(Mock)
        local P = H.env.FarolWarnPopup
        H:slash("central")
        H.ns.Hub.SetLook(false)
        T.eq(P.remind.farolSkin, nil, "game buttons in the Classic hub"); T.ok(not P.farolPop.line:IsShown())
        T.eq(P.farolPanels.pbg.bg._alpha or 1, 1); T.eq(lines(H, P), "Culinária|225/225;Pesca|150/150")
        H.ns.Hub.SetLook(true)
        T.eq(P.remind.farolSkin, "primary"); T.ok(P.farolPop.line:IsShown()); T.eq(P.farolPanels.pbg.bg._alpha, 0)
    end },

    { "outdated spells, goals and rested characters also get one line per item; the alarm follows the look", function(T, Mock)
        local H = login(Mock, nil, nil, {})
        local M, P = H.ns.MyWarn, nil
        for key, want in pairs({ ranks = "Sua magia|Grau 1 de 2", prof = "Culinária|150/150", ammo = "Munição|12", reag = "Reagente|2",
            restFull = "seu outro personagem|nível 20", goals = "100 de ouro|" }) do
            M.Example(key); P = H.env.FarolWarnPopup
            T.eq(lines(H, P), want, key); T.has(H:text(P.text), "(exemplo)")
        end
        H.ns.Warnings.Respond(false)
        H:slash("alarme add 07:30 Raide"); H:update(1); H.clock.hour, H.clock.min = 7, 30; H:update(1)
        local A = H.env.FarolAlarmPopup
        T.ok(A:IsShown()); T.eq(A.stop.farolSkin, "primary"); T.eq(A.snooze.farolSkin, "normal"); T.ok(A.farolPop.line:IsShown())
        H:slash("central"); H.ns.Hub.SetLook(false)
        T.eq(A.stop.farolSkin, nil); T.ok(not A.farolPop.line:IsShown())
    end },
}
