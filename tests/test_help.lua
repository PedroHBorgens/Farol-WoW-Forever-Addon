-- 3.72: ajuda curta, por assunto, página Comandos e "Você quis dizer...?"
local function chat(H) return H.strip(table.concat(H.msgs, "\n")) end
local function login(Mock, saved, locale)
    local s = { items = { fps = true }, hub = true, hubNew = true, startPending = false }
    for k, v in pairs(saved or {}) do s[k] = v end
    local H = Mock.new({ locale = locale or "ptBR" }):login(s); H:update(1); H.msgs = {}
    return H
end
local function say(H, cmd) H.msgs = {}; H:slash(cmd); return chat(H) end

return {
    { "3.72 every command of the help is in exactly one subject, with an explanation in PT and EN", function(T, Mock)
        for _, loc in ipairs({ "ptBR", "enUS" }) do
            local H = login(Mock, nil, loc)
            local seen, n = {}, 0
            for _, g in ipairs(H.ns.Help.GROUPS) do
                T.ok(H.ns.T("hp_g_" .. g.key) ~= "hp_g_" .. g.key)
                for _, key in ipairs(g.list) do
                    T.ok(not seen[key], key .. " twice"); seen[key] = true; n = n + 1
                    local cmd, desc = H.ns.Help.Parse(key)
                    T.eq(string.sub(cmd, 1, 6), "/farol", key); T.ok(#desc > 10, key .. ": explanation")
                end
            end
            for _, key in ipairs(H.ns.HELP_KEYS) do T.ok(seen[key], key .. " has no subject") end
            T.eq(n, #H.ns.HELP_KEYS); T.eq(n, (H.ns.Help.Count()))
        end
    end },

    { "3.72 short help: 7 lines; subjects; all; one command", function(T, Mock)
        local H = login(Mock)
        local text = say(H, "ajuda")
        T.eq(#H.msgs, 7); T.has(text, "comandos principais:"); T.has(text, "/farol central"); T.has(text, "/farol buscar")
        T.has(text, "Mais: /farol ajuda barra · personagens · progresso · itens · dia · geral · tudo")
        text = say(H, "ajuda itens")
        T.eq(#H.msgs, 5); T.has(text, "comandos de Itens:"); T.has(text, "/farol onde"); T.hasnt(text, "/farol combate")
        say(H, "ajuda tudo"); T.eq(#H.msgs, #H.ns.HELP_KEYS + 6)
        text = say(H, "ajuda correio"); T.eq(#H.msgs, 1); T.has(text, "caixa de correio")
        text = say(H, "ajuda soneca"); T.eq(#H.msgs, 1); T.has(text, "/farol soneca")
        local E = login(Mock, nil, "enUS")
        T.has(say(E, "help"), "More: /farol help bar · characters · progress · items · day · general · all")
        T.eq(#E.msgs, 7); T.has(say(E, "help day"), "Day to day commands:"); T.has(say(E, "help mail"), "mailbox")
        T.has(say(E, "commands"), "main commands:")
        for _, w in ipairs({ "bar", "characters", "progress", "items", "day", "general" }) do
            say(E, "help " .. w); T.ok(#E.msgs >= 5, w)
        end
    end },

    { "3.72 did you mean: typos, accents, beginnings; it only suggests, never runs", function(T, Mock)
        local H = login(Mock)
        for typed, right in pairs({ corrreio = "correio", corerio = "correio", ["histórico"] = "historico", ["reputações"] = "reputacoes",
                                    ["sessão"] = "sessao", alrme = "alarme", taerfa = "tarefa", recei = "receitas", cental = "central" }) do
            T.has(say(H, typed), "Você quis dizer /farol " .. right .. "?", typed)
        end
        T.has(say(H, "corrreio"), "não conheço o comando \"corrreio\".")
        T.ok(not H.env.FarolMail or not H.env.FarolMail:IsShown(), "nothing opened")
        T.ok(not H.env.FarolHub or not H.env.FarolHub:IsShown(), "the hub was not opened by a typo")
        local locked = H.env.FarolDB.locked
        T.has(say(H, "travra"), "/farol travar?"); T.eq(H.env.FarolDB.locked, locked)
        local text = say(H, "xyzwq"); T.hasnt(text, "quis dizer"); T.has(text, "/farol ajuda mostra os comandos principais.")
        T.has(say(H, "ajuda corrreio"), "Você quis dizer /farol correio?")
        -- comando certo com o resto errado: explica o comando
        text = say(H, "sessao"); T.eq(#H.msgs, 1); T.has(text, "/farol sessao zerar")
        T.has(say(login(Mock, nil, "enUS"), "alarn"), "Did you mean /farol alarm?")
    end },

    { "3.72 strange input never breaks the chat", function(T, Mock)
        local H = login(Mock)
        for _, s in ipairs({ "x|cff|Hitem:1|h", "a|", string.rep("a", 5000), "a%s%d%", "é", "zz\1\2", "ajuda |T", "ajuda %s", "ajuda " .. string.rep("é", 400), "a-b" }) do
            H.msgs = {}; H:slash(s); T.ok(#H.msgs >= 2, "answers something")
            for _, m in ipairs(H.msgs) do T.ok(#m < 400, "short answer") end
        end
        H.msgs = {}; H:slash("x|cffzz"); T.has(table.concat(H.msgs, "\n"), "x||cffzz", "literal bar escaped")
        local shown = H.env.FarolDB.shown
        T.has(say(H, "?"), "comandos principais:"); T.has(say(H, "123"), "não conheço o comando")
        T.eq(H.env.FarolDB.shown, shown, "no longer hides the bar by accident")
        H:slash(""); T.eq(H.env.FarolDB.shown, not shown, "/farol alone still shows and hides")
        T.eq(H.ns.Help.Suggest(nil), nil); T.eq(H.ns.Help.Suggest(""), nil)
    end },

    { "3.72 Commands page: button in Features, one card per subject, back; not in the side bar", function(T, Mock)
        for _, new in ipairs({ true, false }) do
            local H = login(Mock, { hubNew = new })
            H:slash("central"); H.ns.Hub.Select("start"); H:update(1)
            H:click(H.env.FarolStartCommands)
            T.eq(H.ns.Hub.Current(), "cmds")
            local p = H.env.FarolHub.pages.cmds
            T.ok(p:IsShown() and not H.env.FarolHub.pages.start:IsShown())
            T.eq(H.env.FarolHub.nav.cmds, nil, "no new section in the side bar")
            T.eq(H:text(H.env.FarolHub.head.title), "Comandos"); T.has(H:text(H.env.FarolHub.head.state), "56 comandos em 6 assuntos")
            T.eq(H:text(p.rows[1].cmd), "/farol")
            H:click(H.env.FarolHelpTab4)
            T.has(H:text(p.rows[1].cmd), "/farol onde"); T.has(H:text(p.rows[1].desc), "onde está o item")
            T.ok(p.rows[4].cmd:IsShown() and not p.rows[5].cmd:IsShown())
            H:update(3); H:click(H.env.FarolHubHeadBack); T.eq(H.ns.Hub.Current(), "start")
            H:slash("central comandos"); T.eq(H.ns.Hub.Current(), "cmds")
        end
        local S = login(Mock, { hub = false }, "enUS")
        S:slash("hub commands"); T.eq(S.ns.Hub.Current(), "cmds"); T.ok(S.env.FarolHub:IsShown())
    end },
}
