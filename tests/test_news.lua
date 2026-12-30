-- Novidades (3.89): faixa na Início depois de atualizar, página da Central e chat curto.
local HUB = { hub = true, startPending = false, items = { fps = true } }
local function old(Mock, back, extra) -- quem atualizou: não viu as "back" últimas novidades
    local total = #Mock.new():login({ hub = false }).ns.NEWS
    local saved = { newsSeen = total - back }
    for k, v in pairs(HUB) do saved[k] = v end
    for k, v in pairs(extra or {}) do saved[k] = v end
    return Mock.new({ locale = "ptBR" }):login(saved), total
end
local function chat(H) return table.concat(H.msgs or {}, "\n") end
local function bullets(H) local n = 0; for _ in string.gmatch(chat(H), "•") do n = n + 1 end return n end
local function row(H, name)
    for i, r in ipairs(H.env.FarolHub.pages.news.rows) do
        if r.name:IsShown() and H:text(r.name) == name then return r, H.env["FarolNewsRow" .. i] end
    end
end

return {
    { "3.89 every news has a version, a name, a sentence and an action, in both languages", function(T, Mock)
        for _, locale in ipairs({ "ptBR", "enUS" }) do
            local H = Mock.new({ locale = locale }):login(HUB)
            local N, seen, last = H.ns.News, {}, 0
            for _, key in ipairs(H.ns.NEWS) do
                local short = key:gsub("^news_", "")
                local info = N.INFO[short]
                T.ok(info and info.v and info.v:match("^%d+%.%d+$"), key .. " version")
                local a, b = info.v:match("(%d+)%.(%d+)")
                T.ok(a * 1000 + b >= last, key .. " in order"); last = a * 1000 + b
                local title, desc = N.Title(key)
                T.ok(#title > 2 and #desc > 5 and not title:find("_") and not desc:find("nw_"), key .. " texts: " .. title)
                T.ok(not seen[title], "repeated name " .. title); seen[title] = true
                T.ok(type(N.Icon(key)) == "string", key .. " icon")
                T.ok(type((N.Action(key))) == "string", key .. " action")
            end
            for short in pairs(N.INFO) do T.ok(H.ns.STRINGS.pt["news_" .. short], short .. " is in NEWS") end
        end
    end },

    { "3.89 after an update with the hub: one chat line, the strip on Home, and it stays until seen", function(T, Mock)
        local H, total = old(Mock, 3)
        T.has(chat(H), "3 novidades desde a sua última versão"); T.eq(bullets(H), 0)
        T.eq(H.env.FarolDB.newsFrom, total - 3); T.eq(H.env.FarolDB.newsSeen, total)
        H:slash("central")
        local s = H.env.FarolHub.pages.home.farolNews
        T.ok(s:IsShown()); T.eq(H:text(s.text), "3 novidades no Farol")
        local R = Mock.new({ locale = "ptBR" }):login(H.env.FarolDB) -- sem olhar: continua esperando, sem repetir no chat
        T.hasnt(chat(R), "novidades desde"); T.eq(R.ns.News.Waiting(), 3)
        R:slash("central"); R:click(R.env.FarolNewsSee)
        T.eq(R.ns.Hub.Current(), "news"); T.eq(R.env.FarolDB.newsFrom, -1)
        local p = R.env.FarolHub.pages.news
        T.ok(p.heads[1]:IsShown() and p.heads[2]:IsShown()); T.eq(R.ns.News.HeadState(), "3 novas para você · " .. total .. " no total")
        T.eq(R:text(p.rows[1].name), "Página Novidades"); T.eq(R:text(p.rows[1].ver), "3.89")
        R.ns.Hub.Select("home"); T.ok(not R.env.FarolHub.pages.home.farolNews:IsShown())
        R.ns.News.Open(); T.ok(p.heads[1]:IsShown(), "still marked during the session")
        T.eq(R.env.FarolHub.nav.news, nil, "no new button in the side bar")
    end },

    { "3.89 Dismiss, a second update before looking, separate windows and new installs", function(T, Mock)
        local H = old(Mock, 1)
        T.has(chat(H), "1 novidade desde"); H:slash("central"); H:click(H.env.FarolNewsDismiss)
        T.eq(H.ns.News.Waiting(), 0); T.ok(not H.env.FarolHub.pages.home.farolNews:IsShown()); T.eq(H.ns.Hub.Current(), "home")
        local A, total = old(Mock, 2, { newsFrom = 40 })
        T.eq(A.env.FarolDB.newsFrom, 40, "keeps the oldest not seen"); T.eq(A.ns.News.Waiting(), total - 40)
        local W = old(Mock, 20, { hub = false })
        T.eq(bullets(W), 5); T.has(chat(W), "Todas: /farol novidades tudo"); T.eq(W.env.FarolDB.newsFrom, -1)
        W.msgs = {}; W:slash("novidades tudo"); T.eq(bullets(W), total)
        W.msgs = {}; W:slash("novidades"); T.eq(bullets(W), 5); T.eq(W.env.FarolHub, nil)
        local N = Mock.new({ locale = "ptBR" }):login(); T.eq(N.ns.News.Waiting(), 0); T.hasnt(chat(N), "novidades desde")
    end },

    { "3.89 nothing turns on by itself; Turn on, Open, See and the pages", function(T, Mock)
        local H, total = old(Mock, 5)
        local db = H.ns.GetDB()
        H:slash("novidades"); T.eq(H.ns.Hub.Current(), "news")
        T.ok(db.perfLog ~= true)
        local r, b = row(H, "Desempenho"); T.eq(H:text(b), "Ligar"); H:click(b); T.eq(db.perfLog, true)
        r, b = row(H, "Desempenho"); T.eq(H:text(b), "Abrir"); H:click(b); T.eq(H.ns.Hub.Current(), "perf")
        H.ns.Hub.Back(); T.eq(H.ns.Hub.Current(), "news")
        r = row(H, "Botão Voltar"); T.has(H:text(r.state), "já funciona"); T.ok(not r.button:IsShown())
        r, b = row(H, "Teclas da Central e da Busca"); T.eq(H:text(b), "Ver"); H:click(b); T.eq(H.ns.Hub.Current(), "settings")
        T.eq(H.env.FarolOptions.detailControls.tab, "general")
        H.ns.News.Open()
        local p, seen, pages = H.env.FarolHub.pages.news, {}, 0
        T.ok(not p.newer:IsShown())
        repeat
            pages = pages + 1
            for _, x in ipairs(p.rows) do if x.key then T.ok(not seen[x.key]); seen[x.key] = true; seen[#seen + 1] = x.key end end
            local more = p.older:IsShown()
            if more then H:click(p.older) end
        until not more or pages > 40
        T.eq(#seen, total, "every news is there"); T.eq(H:text(p.rows[1].name) ~= "", true)
        r, b = row(H, "Reputação na barra"); T.eq(H:text(b), "Ligar"); H:click(b); T.eq(db.items.rep, true)
        r = row(H, "Reputação na barra"); T.has(H:text(r.state), "ligada")
        H:click(p.newer); T.ok(p.older:IsShown())
        T.eq(db.combatLog ~= true and db.mailLog ~= true, true, "only what was clicked")
    end },

    { "3.89 tampered data, Features button, Search and the classic hub", function(T, Mock)
        for _, bad in ipairs({ 0 / 0, math.huge, -5, 1e9, "x", {}, true }) do
            local H = Mock.new():login({ hub = true, startPending = false, items = { fps = true }, newsSeen = 1e9, newsFrom = bad })
            T.eq(H.env.FarolDB.newsFrom, -1)
        end
        local H = old(Mock, 3, { hubNew = false })
        H:slash("central")
        local home = H.env.FarolHub.pages.home
        T.ok(home:GetScale() < 1); H:click(H.env.FarolNewsDismiss); T.eq(home:GetScale(), 1)
        H.ns.Hub.Select("start"); H:click(H.env.FarolStartNews); T.eq(H.ns.Hub.Current(), "news")
        local found
        for _, c in ipairs(H.ns.Search.Run("novidades").cards) do for _, e in ipairs(c.list) do if e.text == "Novidades" then found = e end end end
        H.ns.Hub.Select("home"); found.go()
        T.eq(H.ns.Hub.Current(), "news")
        local h2 = old(Mock, 3, { hubNew = true })
        local before = select(2, h2.ns.Hub.Size()); h2.ns.News.Dismiss(); T.ok(select(2, h2.ns.Hub.Size()) <= before)
    end },
}
