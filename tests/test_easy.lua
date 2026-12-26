-- Central mais fácil (3.69): lateral enxuta (as funções desligadas saem da lateral e ficam no "+ Mais funções"),
-- opção "Lateral completa", marca "nova" por 3 dias e o "?" de cada seção.
return {
    { "compact side bar: off features leave the side bar, '+ More features (N)' opens Features, nothing lost", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true, startPending = false })
        H:slash("central"); local hub = H.env.FarolHub
        T.eq(H.env.FarolDB.hubAllNav, false, "compact by default (approved by the owner, for everyone)")
        local hidden = H.ns.Hub.HiddenList()
        T.eq(#hidden, 5, "the 5 side bar entries whose features all start off")
        for _, key in ipairs(hidden) do T.ok(not H.env["FarolHubNav" .. key]:IsShown(), key .. " hidden") end
        for _, key in ipairs({ "home", "start", "chars", "where", "tasks", "notes", "settings" }) do
            T.ok(H.env["FarolHubNav" .. key]:IsShown(), key .. " stays")
        end
        local more = H.env.FarolHubMore
        T.ok(more:IsShown()); T.eq(H:text(more.text), "+ Mais funções (5)")
        -- nada sobreposto: cada botão visível abaixo do anterior, o "+ Mais" depois do último
        local last
        for _, group in ipairs(H.ns.Hub.NAV_GROUPS) do
            for _, key in ipairs(group[2]) do
                local b = H.env["FarolHubNav" .. key]
                if b:IsShown() then if last then T.ok(b._y <= last - 20, key) end; last = b._y end
            end
        end
        T.ok(more._y < last, "more below the last section")
        H.env.GameTooltip.lines = {}; more._scripts.OnEnter(more)
        local tip = H.strip(table.concat(H.env.GameTooltip.lines, " "))
        T.has(tip, "Correio"); T.has(tip, "Ouro e progresso"); T.has(tip, "não aparecem na lateral")
        H:click(more); T.eq(H.ns.Hub.Current(), "start", "opens the Features page")
        T.eq(H:text(H.env.FarolHubNavstart.text), "Funções")
        -- uma desligada aberta pela Busca/comando aparece enquanto está aberta
        H:slash("correio"); T.eq(H.ns.Hub.Current(), "mail"); T.ok(H.env.FarolHubNavmail:IsShown(), "the open section never hides")
        T.eq(H:text(more.text), "+ Mais funções (4)")
        T.eq(H.env.FarolDB.mailLog, false, "rule 8: opening never turns it on")
        H:click(H.env.FarolHubNavhome); T.ok(not H.env.FarolHubNavmail:IsShown())
        -- grupo sem nenhuma seção visível some (nenhum aqui: todos têm seções que ficam)
        for _, head in pairs(hub.groupHeads) do T.ok(head.text:IsShown()) end
        -- recolhida: o "+" continua, só o ícone
        H:click(H.env.FarolHubCollapse); T.ok(more:IsShown()); T.ok(not more.text:IsShown())
        H:click(H.env.FarolHubCollapse)
    end },

    { "turning a feature on brings its section back with a 'new' mark for 3 days or until opened", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true, startPending = false })
        H:slash("central"); H:update(1)
        T.ok(not H.env.FarolHubNavtimeline:IsShown())
        H:slash("gastos ligar"); H:click(H.env.FarolHubNavhome); H:update(1)
        local b = H.env.FarolHubNavtimeline -- 3.78: Gastos é uma aba de "Ouro e progresso"
        T.ok(b:IsShown(), "on: back in the side bar"); T.eq(H:text(H.env.FarolHubMore.text), "+ Mais funções (4)")
        T.eq(b.farolNew, true); T.ok(b.tag:IsShown()); T.eq(H:text(b.tag), "nova")
        T.eq(type(H.env.FarolDB.navNew.spend), "number")
        H:click(b); T.eq(H.ns.Hub.Current(), "spend"); T.eq(H.env.FarolDB.navNew.spend, nil, "opened: the mark goes away")
        H:click(H.env.FarolHubNavhome); T.ok(not b.tag:IsShown())
        -- dados salvos: só seções conhecidas, números válidos e recentes
        local now = os.time()
        local saved = { items = { fps = true }, hub = true, startPending = false,
            navNew = { mail = now - 60, spend = 0 / 0, combat = now - 10 * 86400, bogus = now, reps = "x", timeline = now + 9e9 } }
        local S = Mock.new({ locale = "ptBR" }):login(saved)
        local nn = S.env.FarolDB.navNew
        T.eq(type(nn.mail), "number"); T.eq(nn.spend, nil); T.eq(nn.combat, nil, "older than 3 days")
        T.eq(nn.bogus, nil); T.eq(nn.reps, nil); T.eq(nn.timeline, nil)
        local Z = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, navNew = "lixo", hubAllNav = 7 })
        T.eq(type(Z.env.FarolDB.navNew), "table"); T.eq(Z.env.FarolDB.hubAllNav, false)
    end },

    { "'Full side bar' option and command bring every section back (dimmed with 'off')", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true, startPending = false })
        H:slash("central"); H:click(H.env.FarolHubNavsettings)
        local set = H.env.FarolOptions.detailControls; H:click(set.tabs.general); H.ns.MySet.SetGroup(4)
        T.ok(set.hubAllNav:IsShown()); T.eq(H:text(set.hubAllNav.label), "Lateral completa")
        H:check(set.hubAllNav, true); T.eq(H.env.FarolDB.hubAllNav, true)
        T.ok(H.env.FarolHubNavmail:IsShown()); T.eq(H.env.FarolHubNavmail.farolOff, true); T.ok(not H.env.FarolHubMore:IsShown())
        H:slash("central lateral ligadas"); T.eq(H.env.FarolDB.hubAllNav, false); T.ok(not H.env.FarolHubNavmail:IsShown())
        T.has(H.strip(table.concat(H.msgs, " ")), "Lateral enxuta")
        H:slash("central lateral todas"); T.eq(H.env.FarolDB.hubAllNav, true); T.ok(set.hubAllNav:GetChecked())
        local E = Mock.new({ locale = "enUS" }):login({ items = { fps = true }, hub = true, startPending = false })
        E:slash("hub sidebar all"); T.eq(E.env.FarolDB.hubAllNav, true); T.has(E.strip(table.concat(E.msgs, " ")), "Full side bar")
        E:slash("hub sidebar compact"); E:slash("hub"); T.eq(E:text(E.env.FarolHubMore.text), "+ More features (5)")
    end },

    { "'?' next to every section title explains the screen, in PT and EN", function(T, Mock)
        for _, loc in ipairs({ "ptBR", "enUS" }) do
            local H = Mock.new({ locale = loc }):login({ items = { fps = true }, hub = true, startPending = false, hubAllNav = true })
            H:slash(loc == "ptBR" and "central" or "hub")
            local help = H.env.FarolHubHeadHelp
            for _, section in ipairs(H.ns.Hub.SECTIONS) do
                H.ns.Hub.Select(section.key)
                T.ok(help:IsShown(), section.key)
                local text = H.ns.T("hub_help_" .. section.key)
                T.ok(text ~= "hub_help_" .. section.key and #text > 30, "help text for " .. section.key)
                H.env.GameTooltip.lines = {}; help._scripts.OnEnter(help)
                T.has(table.concat(H.env.GameTooltip.lines, " "), text)
            end
            T.ok(H.ns.T("hub_help_search") ~= "hub_help_search")
            H.ns.Hub.Select("spend")
            H.env.GameTooltip.lines = {}; help._scripts.OnEnter(help)
            T.has(table.concat(H.env.GameTooltip.lines, " "), loc == "ptBR" and "estimativa" or "estimate")
        end
    end },
}
