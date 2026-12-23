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
        T.eq(H:text(page(H).intro.title), "Primeiros passos")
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
            elseif id == "colorblind" then return db.colorblind end
        end
        local ids = { "combat", "qrec", "keep", "mail", "recipes", "checklist", "pause", "water", "supply", "qready", "week", "records", "goldh", "xph", "tasks", "goals", "who", "trades",
                      "timeline", "sources", "spend", "summary", "reps", "colorblind" }
        T.eq(#page(H).rows, #ids, "one row per feature")
        for _, id in ipairs(ids) do
            local r = row(H, id); T.ok(r, id)
            local was = read(id) == true
            T.has(H:text(r.desc), was and "ligado" or "desligado")
            T.eq(r.button.farolOn, was and true or false); T.eq(H:text(r.button.state), was and "On" or "Off")
            H:click(r.button)
            T.eq(read(id) == true, not was, id .. " switched")
            T.eq(r.button.farolOn, not was, id .. " switch follows")
            H:click(r.button)
            T.eq(read(id) == true, was, id .. " back")
        end
        -- o lembrete de pausa mostra o intervalo escolhido
        T.has(H:text(row(H, "pause").desc), "a cada 120 min")
        -- menu sincronizado: ligar a origem do XP aqui marca a caixinha da aba Geral
        H:click(row(H, "sources").button)
        T.eq(db.sources, true); T.has(chat(H), "de onde vem o XP e o ouro")
        T.has(H:text(page(H).count), "de 24 ligadas")
    end },

    { "turn on the recommended: only turns things on, says how many, Undo puts them back", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H:login({ hub = true, items = { fps = true }, summary = false })
        H:slash("central passos")
        local db = H.ns.GetDB()
        db.combatLog = false
        T.ok(not page(H).undo:IsShown(), "no Undo before")
        H:click(page(H).rec)
        T.eq(db.items.goldh, true); T.eq(db.items.xph, true); T.eq(db.items.tasks, true)
        T.eq(db.warnings.questReady, true); T.eq(db.summary, true)
        T.eq(db.combatLog, false, "the rest stays off"); T.eq(db.warnings.pause, false)
        T.has(chat(H), "Ligadas 5 funções recomendadas.")
        T.ok(page(H).undo:IsShown(), "Undo shown")
        H:click(page(H).undo)
        T.eq(db.items.goldh, false); T.eq(db.items.xph, false); T.eq(db.items.tasks, false)
        T.eq(db.warnings.questReady, false); T.eq(db.summary, false)
        T.ok(not page(H).undo:IsShown()); T.has(H:lastMsg(), "Desfeito")
        -- só uma faltando: singular; nenhuma faltando: avisa e não mostra o Desfazer
        H:click(page(H).rec); H:click(row(H, "xph").button)
        H:click(page(H).rec); T.has(H:lastMsg(), "Ligada 1 função recomendada.")
        H:click(page(H).rec); T.has(H:lastMsg(), "já estão ligadas"); T.ok(not page(H).undo:IsShown())
        -- desfazer não desliga o que o jogador ligou depois por conta própria
        H:click(row(H, "goldh").button) -- desliga
        H:click(page(H).rec); H:click(row(H, "pause").button); H:click(page(H).undo)
        T.eq(db.items.goldh, false); T.eq(db.warnings.pause, true, "kept the player's own choice")
        -- Ir para Configurações
        H:click(page(H).settings); T.ok(H.env.FarolHubNavsettings.mark:IsShown())
    end },

    { "English texts and a module that fails does not break the page", function(T, Mock)
        local H = Mock.new({ locale = "enUS" }); H:login({ hub = true, items = { fps = true } })
        H:slash("hub start")
        T.eq(H:text(page(H).intro.title), "Getting started"); T.eq(H:text(H.env.FarolHubNavstart.text), "Getting started")
        T.eq(H:text(row(H, "combat").name), "Combat log"); T.eq(row(H, "combat").button.farolOn, false)
        T.eq(H:text(page(H).rec), "Turn on the recommended"); T.has(H:text(page(H).count), " of 24 on")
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
        H:click(page(H).rec); H:click(page(H).undo); T.ok(pcall(H.ns.Start.Undo)); T.eq(db.items.goldh, false)
        -- a contagem nunca passa do total, mesmo com leitura que dá erro
        H.ns.Start.GROUPS[1].list[1].get = function() error("bloqueado") end
        local on, total = H.ns.Start.Count(); T.ok(on <= total and total == 24)
        T.ok(pcall(H.ns.Hub.Refresh)); T.has(H:text(row(H, "combat").desc), "desligado")
        -- esconder e mostrar a Central no meio
        H.env.FarolHub:Hide(); T.ok(pcall(H.ns.Start.Toggle, "goldh")); T.eq(db.items.goldh, true)
    end },
}
