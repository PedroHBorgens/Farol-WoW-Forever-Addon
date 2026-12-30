-- Primeiros passos (3.36): página da Central com as funções que vêm desligadas, para ligar com um clique.
-- Getting started: hub page listing the features that start off; each button uses the module's own switch.
-- Abre sozinha só uma vez, numa instalação nova; quem atualiza nunca a vê abrir sozinha; nada liga sem clique.

local function page(H) return H.env.FarolHub.pages.start end
local function row(H, id)
    for _, r in ipairs(page(H).rows) do if r.f.id == id then return r end end
end
local function chat(H) return table.concat(H.msgs, "\n") end

return {
    { "new install: the first hub opening goes to Getting started, only once; nothing is turned on by itself", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H:login()
        local db = H.ns.GetDB()
        T.eq(db.hub, true, "new install: detailed style (3.28)"); T.eq(db.startPending, true)
        local before = H.ns.Start.Count()
        H.env.FarolFrame._scripts.OnMouseUp(H.env.FarolFrame, "RightButton")
        T.ok(H.env.FarolHub:IsShown()); T.ok(H.env.FarolHubNavstart.mark:IsShown(), "on Getting started")
        T.ok(page(H):IsShown()); T.ok(not H.env.FarolHub.pages.home:IsShown())
        T.eq(db.startPending, false, "only once")
        T.eq((H.ns.Start.Count()), before, "opening the page turns nothing on")
        T.eq(H:text(H.env.FarolHub.head.title), "Funções")
        T.has(H:text(page(H).introText), "vem desligado")
        H.env.FarolHub:Hide(); H:slash("central"); T.ok(H.env.FarolHubNavhome.mark:IsShown(), "next time: Home")
        -- salvo como false: no próximo login não abre de novo
        local saved = H.env.FarolDB
        local R = Mock.new({ locale = "ptBR" }); R:login(saved)
        T.eq(R.ns.GetDB().startPending, false)
        R:slash("central"); T.ok(R.env.FarolHubNavhome.mark:IsShown())
    end },

    { "updating Farol never opens it by itself; a tampered value goes back to the default", function(T, Mock)
        local U = Mock.new({ locale = "ptBR" }); U:login({ hub = true, items = { fps = true } })
        T.eq(U.ns.GetDB().startPending, false)
        U:slash("central"); T.ok(U.env.FarolHubNavhome.mark:IsShown(), "updater: Home")
        for _, bad in ipairs({ "sim", 1, {}, 0 / 0 }) do
            local B = Mock.new(); B:login({ hub = true, items = { fps = true }, startPending = bad })
            T.eq(B.ns.GetDB().startPending, false)
        end
        -- o item novo da barra lateral fica logo abaixo da Início
        T.eq(U.ns.Hub.SECTIONS[2].key, "start")
        U:slash("central passos"); T.ok(U.env.FarolHubNavstart.mark:IsShown(), "/farol central passos")
    end },

    { "each button turns its feature on and off through the module's own switch", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H:login({ hub = true, items = { fps = true } })
        H:slash("central passos")
        local db = H.ns.GetDB()
        local function read(id)
            if id == "combat" then return db.combatLog
            elseif id == "qrec" then return db.questRecord
            elseif id == "goals" or id == "goldh" or id == "xph" or id == "tasks" then return db.items[id]
            elseif id == "keep" then return db.keepMerchant and db.keepReady
            elseif id == "pause" or id == "water" then return db.warnings[id]
            elseif id == "supply" then return db.warnings.ammo and db.warnings.reag
            elseif id == "qready" then return db.warnings.questReady
            elseif id == "timeline" then return db.timeline
            elseif id == "sources" then return db.sources
            elseif id == "summary" then return db.summary
            elseif id == "reps" then return db.repLog
            elseif id == "mail" then return db.mailLog
            elseif id == "recipes" then return db.recipeLog
            elseif id == "week" then return db.weekCard
            elseif id == "who" then return db.whoCard
            elseif id == "records" then return db.recordLog
            elseif id == "checklist" then return db.checklist
            elseif id == "trades" then return db.tradeLog
            elseif id == "spend" then return db.spendLog
            elseif id == "perf" then return db.perfLog
            elseif id == "colorblind" then return db.colorblind end
        end
        local ids = { "combat", "qrec", "keep", "mail", "recipes", "checklist", "pause", "water", "supply", "qready", "week", "records", "goldh", "xph", "tasks", "goals", "who", "trades",
                      "timeline", "sources", "spend", "perf", "summary", "reps", "colorblind" }
        T.eq(#page(H).rows, #ids, "one row per feature")
        for _, id in ipairs(ids) do
            local r = row(H, id); T.ok(r, id)
            local was = read(id) == true
            T.ok(#H:text(r.desc) > 25 and not H:text(r.desc):find("go_why_"), id .. ": a whole sentence")
            T.eq(r.button.farolOn, was and true or false); T.eq(H:text(r.button.state), was and "Ligado" or "Desligado")
            H:click(r.button)
            T.eq(read(id) == true, not was, id .. " switched")
            T.eq(r.button.farolOn, not was, id .. " switch follows")
            H:click(r.button)
            T.eq(read(id) == true, was, id .. " back")
        end
        -- o lembrete de pausa mostra o intervalo escolhido
        T.has(H:text(row(H, "pause").desc), "a cada 120 minutos")
        -- menu sincronizado: ligar a origem do XP aqui marca a caixinha da aba Geral
        H:click(row(H, "sources").button)
        T.eq(db.sources, true); T.has(chat(H), "de onde vem o XP e o ouro")
        T.has(H:text(page(H).count), "de 25 ligadas")
    end },

    { "3.79 by subject: one subject at a time, where each feature appears, Open, every feature in one subject", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H:login({ hub = true, items = { fps = true } })
        H:slash("central passos")
        local p, Start = page(H), H.ns.Start
        local function visible()
            local out = {}
            for _, r in ipairs(p.rows) do if r.name:IsShown() then out[r.f.id] = true; out.n = (out.n or 0) + 1 end end
            return out
        end
        T.eq(#p.subjects, 6); T.eq(H:text(p.subjects[1]), "Personagens · 0 de 5"); T.eq(p.subjects[1].farolSkin, "primary")
        local v = visible(); T.eq(v.n, 5); T.ok(v.mail and v.trades and not v.goldh)
        H:click(p.subjects[3]); v = visible()
        T.eq(v.n, 3); T.ok(v.goldh and v.sources and v.spend); T.eq(p.subjects[1].farolSkin, "normal")
        T.has(H:text(row(H, "goldh").where), "na barra"); T.has(H:text(row(H, "spend").where), "na Central")
        -- "Abrir" só com a função ligada e com tela; ligar conta no assunto
        local spend = row(H, "spend")
        T.ok(not spend.open:IsShown()); T.eq(row(H, "goldh").open, nil, "no screen of its own")
        H:click(spend.button); T.ok(spend.open:IsShown()); T.eq(H:text(p.subjects[3]), "Ouro · 1 de 3")
        H:click(spend.open); T.eq(H.ns.Hub.Current(), "spend")
        H.ns.Hub.Select("start"); T.eq(p.subject, 3, "remembers the subject in the session")
        -- escolher um assunto fecha a prévia de um objetivo
        H:click(H.env.FarolStartGoal_basic); T.ok(not p.card:IsShown()); Start.SetSubject(2); T.ok(p.card:IsShown())
        -- a Busca abre no assunto da função
        H.ns.Search.Open("gua")
        Start.Focus("water"); T.eq(p.subject, 5); Start.Focus("nope"); T.eq(p.subject, 5)
        T.ok(pcall(Start.SetSubject, 99)); T.eq(p.subject, 5); T.ok(pcall(Start.SetSubject, 0 / 0))
        -- cada função em exatamente um assunto, com frase e lugar em PT e EN
        local seen, n = {}, 0
        for _, g in ipairs(Start.GROUPS) do
            T.ok(#g.list <= 7, g.key .. " fits the card")
            for _, f in ipairs(g.list) do T.ok(not seen[f.id], f.id); seen[f.id] = true; n = n + 1 end
        end
        T.eq(n, #Start.FEATURES)
        for _, lang in ipairs({ "pt", "en" }) do
            local str = H.ns.STRINGS[lang]
            for _, f in ipairs(Start.FEATURES) do
                T.ok(str["go_why_" .. f.id], lang .. " " .. f.id); T.ok(str["st_w_" .. f.where], lang .. " " .. f.where)
            end
        end
    end },

    { "3.73 goals: preview first, choose, turn on, Undo puts back only what it turned on", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H:login({ hub = true, items = { fps = true }, summary = false })
        H:slash("central passos")
        local db, p, c = H.ns.GetDB(), page(H), page(H).preview
        T.eq(#p.goals, 5); T.eq(H:text(p.intro.title), "O que você quer do Farol?")
        T.ok(not p.undo:IsShown() and not c:IsShown())
        H:click(H.env.FarolStartGoal_basic)
        T.ok(c:IsShown() and not p.card:IsShown(), "the preview takes the card's place")
        T.eq(db.items.goldh, false, "the preview turns nothing on")
        T.eq(H:text(c.rows[1].name), "Ouro por hora"); T.has(H:text(c.rows[1].why), "ouro você ganha por hora")
        T.eq(H:text(c.apply), "Ligar 5 funções")
        H:click(c.rows[2].button); T.eq(H:text(c.apply), "Ligar 4 funções"); H:click(c.rows[2].button) -- desmarca e volta
        H:click(c.apply)
        T.ok(not c:IsShown() and p.card:IsShown())
        for _, id in ipairs({ "goldh", "xph", "tasks" }) do T.eq(db.items[id], true) end
        T.eq(db.warnings.questReady, true); T.eq(db.summary, true)
        T.eq(db.combatLog, false, "the rest stays off"); T.eq(db.warnings.pause, false)
        T.has(chat(H), "Só o básico: 5 funções ligadas (")
        T.ok(p.undo:IsShown()); H:click(p.undo)
        for _, id in ipairs({ "goldh", "xph", "tasks" }) do T.eq(db.items[id], false) end
        T.eq(db.warnings.questReady, false); T.eq(db.summary, false)
        T.ok(not p.undo:IsShown()); T.has(H:lastMsg(), "Desfeito")
        -- já ligada: sem interruptor, não entra na conta nem no Desfazer
        H:click(row(H, "goldh").button); H:click(H.env.FarolStartGoal_basic)
        T.ok(not c.rows[1].button:IsShown()); T.has(H:text(c.rows[1].already), "já ligada")
        T.eq(H:text(c.sub), "1 de 5 ligadas"); T.eq(H:text(c.apply), "Ligar 4 funções")
        for i = 3, 5 do H:click(c.rows[i].button) end
        T.eq(H:text(c.apply), "Ligar 1 função"); H:click(c.rows[2].button)
        T.ok(not c.apply:IsShown()); T.eq(H:text(c.note), "Escolha pelo menos uma função.")
        H:click(c.rows[2].button); H:click(c.apply)
        T.eq(db.items.xph, true); T.eq(db.items.tasks, false, "unchecked stays off")
        H:click(row(H, "pause").button); H:click(p.undo)
        T.eq(db.items.goldh, true, "it was on before"); T.eq(db.items.xph, false); T.eq(db.warnings.pause, true, "the player's own choice")
        -- clicar de novo no objetivo ou trocar de seção fecha a prévia
        H:click(H.env.FarolStartGoal_gold); T.ok(c:IsShown()); H:click(H.env.FarolStartGoal_gold); T.ok(not c:IsShown())
        H:click(H.env.FarolStartGoal_gold); H.ns.Hub.Select("home"); H.ns.Hub.Select("start"); T.ok(not c:IsShown())
        H:click(p.settings); T.ok(H.env.FarolHubNavsettings.mark:IsShown())
    end },

    { "3.73 every goal: known features, texts in PT and EN, adds up and undoes to the state before", function(T, Mock)
        for _, loc in ipairs({ "ptBR", "enUS" }) do
            local H = Mock.new({ locale = loc }); H:login({ hub = true, items = { fps = true } })
            H:slash("central passos")
            local Start = H.ns.Start
            local function states()
                local out = {}
                for _, g in ipairs(Start.GROUPS) do for _, f in ipairs(g.list) do out[#out + 1] = f.id .. "=" .. tostring(f.get()) end end
                return table.concat(out, ",")
            end
            for _, goal in ipairs(Start.GOALS) do
                for _, k in ipairs({ "go_" .. goal.key, "go_" .. goal.key .. "_d", "go_w_" .. goal.key }) do T.ok(H.ns.T(k) ~= k, k) end
                T.eq(Start.GOAL_WORDS[H.ns.T("go_w_" .. goal.key)], goal.key)
                T.ok(#goal.list <= 5)
                local before = states()
                T.ok(Start.Apply(goal.key) >= 1, goal.key)
                for _, id in ipairs(goal.list) do
                    T.ok(Start.IsOn(id), goal.key .. " " .. id); T.ok(H.ns.T("go_why_" .. id) ~= "go_why_" .. id, id)
                end
                T.ok(Start.Undo()); T.eq(states(), before, goal.key .. ": undo"); T.ok(not Start.Undo())
            end
            Start.Apply("gold"); Start.Apply("level"); T.ok(Start.IsOn("spend") and Start.IsOn("qrec"), "goals add up")
        end
    end },

    { "3.73 Undo with two parts and with a feature that turns on another; the command", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H:login({ hub = false, items = { fps = true } })
        local db, Start = H.ns.GetDB(), H.ns.Start
        H.ns.Warnings.SetEnabled("ammo", true); H.ns.Warnings.SetEnabled("reag", false)
        Start.Apply("fight"); T.ok(db.warnings.ammo and db.warnings.reag)
        Start.Undo(); T.eq(db.warnings.ammo, true, "was on before"); T.eq(db.warnings.reag, false)
        -- "Sua semana" liga a Linha do tempo mesmo desmarcada: entra na mensagem e no Desfazer
        Start.Apply("gold", { timeline = true }); T.eq(db.timeline, true); T.has(chat(H), "Linha do tempo")
        Start.Undo(); T.eq(db.timeline, false); T.eq(db.weekCard, false)
        H.msgs = {}; H:slash("objetivo"); T.eq(#H.msgs, 6); T.has(chat(H), "masmorras - "); T.eq(db.goldh, nil)
        T.eq(db.items.goldh, false, "the list turns nothing on")
        H:slash("objetivo Ouro"); T.eq(db.spendLog, true); T.has(chat(H), "/farol objetivo desfazer")
        H.msgs = {}; H:slash("objetivo ouro"); T.has(chat(H), "tudo já está ligado")
        H:slash("objetivo desfazer"); T.eq(db.spendLog, false, "an empty apply keeps the previous undo")
        H:slash("objetivo desfazer"); T.has(H:lastMsg(), "não há objetivo para desfazer")
        H:slash("objetivo nível"); T.eq(db.questRecord, true, "accents"); H:slash("focus undo"); T.eq(db.questRecord, false)
        for _, s in ipairs({ "objetivo |cff", "objetivo %s", "objetivo " .. string.rep("é", 300) }) do H:slash(s) end
        T.eq((Start.Apply("nope")), 0); T.eq((Start.Apply(nil)), 0)
    end },

    { "English texts and a module that fails does not break the page", function(T, Mock)
        local H = Mock.new({ locale = "enUS" }); H:login({ hub = true, items = { fps = true } })
        H:slash("hub start")
        T.eq(H:text(H.env.FarolHub.head.title), "Features"); T.eq(H:text(H.env.FarolHubNavstart.text), "Features")
        T.eq(H:text(row(H, "combat").name), "Combat log"); T.eq(row(H, "combat").button.farolOn, false)
        T.eq(H:text(H.env.FarolStartGoal_basic), "Just the basics"); T.has(H:text(page(H).count), " of 25 on")
        H.ns.Combat.SetEnabled = function() error("boom") end
        H:click(row(H, "combat").button) -- não quebra
        T.eq(row(H, "combat").button.farolOn, false)
        H.ns.Warnings.SetEnabled = nil
        H:click(row(H, "pause").button); T.eq(H.ns.GetDB().warnings.pause, false)
    end },

    { "adversarial: clicks out of order, bad values and failing game reads never break the page", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H:login({ hub = true, items = { fps = true } })
        T.ok(pcall(H.ns.Start.Refresh), "refresh before the hub exists")
        T.ok(pcall(H.ns.Start.Undo), "undo with nothing to undo")
        T.ok(pcall(H.ns.Start.Toggle, "nope")); T.ok(pcall(H.ns.Start.Toggle, nil))
        H:slash("central passos")
        local db = H.ns.GetDB()
        for _, v in ipairs({ 0 / 0, math.huge, -5, "x" }) do
            db.warnings.pauseMin = v; H.ns.Hub.Refresh()
            T.has(H:text(row(H, "pause").desc), "a cada -- min")
        end
        db.warnings.pauseMin = 120
        -- clique duplo rápido: liga e desliga, sem erro
        H:click(row(H, "combat").button); H:click(row(H, "combat").button); T.eq(db.combatLog, false)
        -- desfazer duas vezes: a segunda não faz nada
        H.ns.Start.Apply("basic"); H:click(page(H).undo); T.ok(pcall(H.ns.Start.Undo)); T.eq(db.items.goldh, false)
        -- a contagem nunca passa do total, mesmo com leitura que dá erro
        H.ns.Start.GROUPS[4].list[1].get = function() error("bloqueado") end
        local on, total = H.ns.Start.Count(); T.ok(on <= total and total == 25)
        T.ok(pcall(H.ns.Hub.Refresh)); T.eq(row(H, "combat").button.farolOn, false)
        -- esconder e mostrar a Central no meio
        H.env.FarolHub:Hide(); T.ok(pcall(H.ns.Start.Toggle, "goldh")); T.eq(db.items.goldh, true)
    end },
}
