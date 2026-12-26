-- Central do Farol (3.27, estilo detalhado): desligada por padrão; barra lateral, página Início em cartões,
-- janelas de sempre encaixadas e devolvidas; volta ao estilo simples. Só lê; nada é enviado.
-- Farol hub: off by default; side bar, Home cards, regular windows docked and released; back to simple style.

local function chat(H) return H.strip(table.concat(H.msgs, "\n")) end

return {
    { "new install: detailed style on (owner, 3.28); existing users keep the simple style", function(T, Mock)
        local N = Mock.new({ locale = "ptBR" }):login()
        T.eq(N.env.FarolDB.hub, true, "new install starts in the detailed style")
        local U = Mock.new():login({ items = { fps = true } })
        T.eq(U.env.FarolDB.hub, false, "rule 8: updating never turns it on")
        local K = Mock.new():login({ items = { fps = true }, hub = true })
        T.eq(K.env.FarolDB.hub, true, "a saved choice is kept")
        local Z = Mock.new():login({ hub = false })
        T.eq(Z.env.FarolDB.hub, false, "a saved 'off' is kept even without items")
        N.ns.MinimapButton.Click("LeftButton"); T.ok(N.env.FarolHub and N.env.FarolHub:IsShown(), "minimap opens the hub")
    end },

    { "simple style for existing users (windows open on their own); /farol central turns it on and opens Home", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true } })
        T.eq(H.env.FarolDB.hub, false, "rule 8: off")
        H:slash("notas"); T.ok(H.env.FarolNotes:IsShown())
        T.eq(H.env.FarolNotes:GetParent(), H.env.UIParent, "simple style: not docked"); T.eq(H.env.FarolHub, nil, "hub not even created")
        H:slash("notas")
        H:slash("central"); T.eq(H.env.FarolDB.hub, true); T.has(chat(H), "Central do Farol ligada")
        local hub = H.env.FarolHub
        T.ok(hub and hub:IsShown(), "hub open"); T.eq(H.env.UISpecialFrames[#H.env.UISpecialFrames], "FarolHub", "Esc closes it")
        T.eq(H:text(H.env.FarolHubNavhome.text), "Início"); T.eq(H:text(H.env.FarolHubNavsettings.text), "Configurações")
        T.ok(H.env.FarolHubNavhome.mark:IsShown(), "Home is the open section")
        local home = hub.pages.home
        T.has(H:text(home.hero.title), "Esta sessão"); T.eq(H:text(home.stats[1].label), "Ouro na sessão")
        T.ok(H:text(home.stats[1].value) ~= "", "session gold shown"); T.eq(H:text(home.stats[4].label), "XP por hora")
        T.eq(H:text(home.cards[5].rows[1].left), "Durabilidade"); T.has(H:text(home.cards[5].rows[1].right), "15%", "durability shown")
        T.has(H:text(home.xpText), "XP 62% do nível")
        H:slash("central"); T.ok(not hub:IsShown(), "/farol central toggles it closed")
    end },

    { "detailed style: windows open docked in the hub, switch sections, give back on close", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ hub = true })
        H:slash("notas")
        local hub, notes = H.env.FarolHub, H.env.FarolNotes
        T.ok(hub and hub:IsShown(), "opening a window opens the hub")
        T.eq(notes:GetParent(), H.env.FarolHubContent, "docked in the content area"); T.eq(notes.farolDocked, true)
        T.ok(H.env.FarolHubNavnotes.mark:IsShown(), "Notes marked in the side bar"); T.ok(not H.env.FarolHubNavhome.mark:IsShown())
        H:click(H.env.FarolHubNavtasks)
        local tasks = H.env.FarolTasks
        T.ok(tasks:IsShown()); T.eq(tasks:GetParent(), H.env.FarolHubContent, "Tasks docked")
        T.ok(not notes:IsShown(), "previous window hidden"); T.eq(notes:GetParent(), H.env.UIParent, "and given back")
        tasks:Hide(); T.ok(hub:IsShown(), "closing the docked window keeps the hub"); T.ok(H.env.FarolHubNavhome.mark:IsShown(), "back to Home")
        T.eq(tasks:GetParent(), H.env.UIParent)
        H:click(H.env.FarolHubNavsettings); T.ok(H.env.FarolOptions:IsShown()); T.eq(H.env.FarolOptions:GetParent(), H.env.FarolHubContent)
        hub:Hide(); T.ok(not H.env.FarolOptions:IsShown(), "closing the hub closes the docked window"); T.eq(H.env.FarolOptions:GetParent(), H.env.UIParent)
        -- arrastar a janela encaixada move a Central (e o arrasto original volta ao devolver)
        H:slash("tarefa"); T.eq(tasks.farolDocked, true); T.ok(tasks:GetScript("OnDragStart") ~= tasks.farolUndock.dragStart)
        local original = tasks.farolUndock.dragStart
        tasks:Hide(); T.eq(tasks:GetScript("OnDragStart"), original, "drag restored")
        -- clique num cartão abre a seção
        H:slash("central"); H:slash("central") -- fecha e abre
        H:click(hub.pages.home.cards[4]); T.ok(H.env.FarolTasks:IsShown(), "Tasks card opens the section")
    end },

    { "own pages: characters and professions; back to simple style; menu checkbox and minimap", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" })
        H.profs = { { "Alquimia", 150, 150, true }, { "Pesca", 40, 75 } }
        H:login({ hub = true })
        H:slash("central"); local hub = H.env.FarolHub
        H:click(H.env.FarolHubNavprofs)
        local profs = hub.pages.profs
        T.ok(profs:IsShown()); T.ok(not hub.pages.home:IsShown())
        local c1, c2 = profs.cards[1], profs.cards[2]
        T.eq(H:text(c1.title), "Alquimia"); T.eq(H:text(c1.badge), "[Artífice]")
        T.has(H:text(c1.sub), "150 / 150"); T.has(H:text(c1.sub), "no limite")
        T.eq(H:text(c1.session.left), "Próximo passo"); T.has(H:text(c1.session.right), "procure um instrutor para treinar Perito")
        T.eq(H:text(c1.track.limitText), "seu limite 150"); T.eq(H:text(c1.track.labels[4]), "300 · Artesão")
        T.eq(H:text(c2.title), "Pesca"); T.eq(H:text(c2.badge), "[Aprendiz]"); T.has(H:text(c2.sub), "40 / 75")
        T.has(H:text(c2.session.right), "sem mudança")
        -- subiu na sessão: parte dourada e "+N pontos"
        H.profs[2][2] = 49; H:event("SKILL_LINES_CHANGED")
        T.has(H:text(c2.session.right), "+9"); T.ok(c2.track.gain:IsShown(), "gain shown in gold")
        T.ok(not profs.cards[3]:IsShown(), "only the professions you have")
        -- Personagens: tabela, instâncias e descanso
        H:click(H.env.FarolHubNavchars)
        local chars = hub.pages.chars
        T.ok(chars:IsShown()); T.eq(H:text(chars.table.title), "Personagens deste reino")
        T.eq(H:text(chars.heads[5]), "PEDRA DE REGRESSO")
        local first = chars.rows[1].cells
        T.has(H:text(first[1]), "— você", "current character first"); T.eq(H:text(first[6]), "agora")
        T.has(H:text(chars.locks.title), "Instâncias salvas"); T.has(H:text(chars.rest.title), "Descanso")
        -- 3.44: o "estilo simples" saiu do topo; fica em Configurações › Geral e pede um 2º clique
        T.eq(H.env.FarolHubSimple, nil, "no simple-style button on top"); T.eq(H.env.FarolHubLang, nil, "no language dropdown on top")
        H:click(H.env.FarolHubNavsettings); local dset = H.env.FarolOptions.detailControls; H:click(dset.tabs.general)
        H:check(dset.hub, false); T.eq(H.env.FarolDB.hub, true, "1st click only asks"); T.ok(hub:IsShown())
        T.eq(dset.hub._checked, true); T.has(H:text(dset.hub.label), "Clique de novo")
        H:check(dset.hub, false); T.eq(H.env.FarolDB.hub, false); T.ok(not hub:IsShown()); T.has(H:lastMsg(), "janelas soltas")
        H:slash("notas"); T.eq(H.env.FarolNotes:GetParent(), H.env.UIParent, "simple again: not docked"); H:slash("notas")
        H:slash("menu"); local set = H.env.FarolOptions.controls; H:click(set.tabs.general)
        T.eq(H:text(set.hub.label), "Central (desligado: janelas soltas)"); T.eq(set.hub._checked, false)
        H:check(set.hub, true); T.eq(H.env.FarolDB.hub, true)
        T.eq(H.env.FarolOptions:GetParent(), H.env.FarolHubContent, "the open menu moves into the hub")
        H.env.FarolHub:Hide()
        H.ns.MinimapButton.Click("LeftButton"); T.ok(H.env.FarolHub:IsShown(), "minimap click opens the hub in detailed style")
        H:slash("central talvez"); T.has(H:lastMsg(), "uso: /farol central")
        H:slash("central off"); T.eq(H.env.FarolDB.hub, false)
    end },

    { "characters page: other characters with rest estimate and saved instances (any realm name)", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ hub = true }); H:update(1)
        local name, realm = H.ns.CurrentCharacter()
        local now = H.env.time()
        H.env.FarolDB.chars[realm]["Mira"] = { gold = 10000000, level = 34, t = now - 3600, rest = 1500, max = 1000, inn = true,
            bind = "Vila do Vale", locks = { { n = "Cripta Antiga", k = 2, b = 5, r = now + 2 * 86400 + 120 } } } -- folga: o relógio pode virar o segundo no meio do teste
        H.env.FarolDB.chars[realm]["Tor"] = { gold = 500, level = 12, t = now - 86400, rest = 100, max = 1000, inn = true }
        H:slash("central"); H:click(H.env.FarolHubNavchars)
        local chars = H.env.FarolHub.pages.chars
        T.has(H:text(chars.rows[1].cells[1]), "— você")
        T.eq(H:text(chars.rows[2].cells[1]), "Mira"); T.eq(H:text(chars.rows[2].cells[5]), "Vila do Vale")
        T.has(H:text(chars.rows[2].cells[4]), "cheio")
        T.eq(H:text(chars.lockLines[1].left), "Mira — Cripta Antiga"); T.has(H:text(chars.lockLines[1].right), "2 de 5 chefes")
        T.has(H:text(chars.lockLines[1].right), "reseta em 2d")
        T.eq(H:text(chars.restLines[1].left), "Mira (34)"); T.has(H:text(chars.restLines[1].right), "pronto para upar")
        T.has(H:text(chars.restLines[2].right), "cheio em ~")
        T.has(H:text(chars.table.sub), "Ouro da conta")
    end },

    { "3.29: the medallion shows the Farol icon file (not the chat code)", function(T, Mock)
        local H = Mock.new():login({ hub = true }); H:slash("central")
        local tex = H.env.FarolHub.medal._texture
        T.eq(tex, "Interface\\AddOns\\Farol\\Media\\Farol"); T.hasnt(tostring(tex), "|T")
    end },

    { "3.29: Tasks in cards inside the hub (daily | weekly), back to the usual layout outside", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ hub = true, hubNew = false })
        H:slash("tarefa add Pescaria"); H:slash("tarefa add semanal Masmorra"); H:slash("tarefa add Ervas")
        H:slash("tarefa feita 1")
        H:slash("tarefa"); local W = H.env.FarolTasks
        T.eq(W.farolDocked, true); T.eq(W:GetWidth(), 770, "detailed size")
        local p = W.farolPanels
        T.eq(H:text(p.daily.title), "Diárias"); T.has(H:text(p.daily.sub), "1 de 2 · reseta em")
        T.eq(H:text(p.weekly.title), "Semanais"); T.has(H:text(p.weekly.sub), "0 de 1")
        T.ok(p.daily.bg:IsShown(), "panels shown"); T.eq(W.farolBars.daily.fill:GetWidth(), 174, "half of the bar")
        T.eq(W.rows[2].check._x, 402, "weekly task in the right column"); T.eq(W.rows[3].check._x, 20, "daily task in the left one")
        T.ok(not W.hint:IsShown(), "hint moved into the panel"); T.eq(W._bgAlpha, 0, "dialog frame hidden: the hub has its own")
        W:Hide()
        T.ok(not p.daily.bg:IsShown(), "panels hidden outside the hub"); T.eq(W:GetWidth(), 460, "usual size back")
        H:slash("central off"); H:slash("tarefa")
        T.eq(W.rows[2].check._x, 20, "usual layout back"); T.ok(W.hint:IsShown())
    end },

    { "3.29: Notes and Kept items in cards inside the hub", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" })
        H.items[7001] = { "Erva-de-luar", 2, 25 }; H.itemCounts[7001] = 4
        H:login({ hub = true, hubNew = false, notes = { { t = "Rota", x = "a", m = 1800000000 }, { t = "Feita", x = "", d = true } } })
        H:slash("notas"); local N = H.env.FarolNotes
        T.eq(N.farolDocked, true); T.ok(N.farolPanels.list.bg:IsShown())
        T.eq(H:text(N.farolPanels.list.title), "Anotações"); T.eq(H:text(N.farolPanels.list.sub), "1 de 2 pendentes")
        T.ok(not N.title:IsShown(), "window title hidden: the hub has the section")
        N:Hide(); T.ok(not N.farolPanels.list.bg:IsShown()); T.ok(N.title:IsShown(), "title back outside the hub")
        H:slash("guardar |cff1eff00|Hitem:7001::|h[Erva-de-luar]|h|r: receita de Alquimia")
        H:slash("guardar"); local K = H.env.FarolKeep
        T.eq(K.farolDocked, true)
        local card1, card2 = K.farolPanels.card1, K.farolPanels.card2
        T.ok(card1.bg:IsShown(), "card for the item"); T.ok(not card2.bg:IsShown(), "no card without an item")
        T.has(H:text(K.rows[1].have), "receita de Alquimia"); T.has(H:text(K.rows[1].why), "sem prazo")
        T.ok(K.rows[1].icon:IsShown(), "item icon"); T.eq(H:text(K.farolPanels.form.title), "Guardar um item")
        T.eq(H:text(K.farolPanels.options.title), "Lembretes"); T.ok(not K.note:IsShown())
        K:Hide(); T.ok(not card1.bg:IsShown()); T.eq(K.rows[1].pick._x, 22, "usual row back")
    end },

    { "3.30: Goals in cards (gold, level, farm cards) inside the hub; usual layout outside", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" })
        H.items[4306] = { "Tecido de Seda", 1, 150 }; H.itemCounts[4306] = 27
        H:login({ hub = true })
        H:slash("meta ouro 500"); H:slash("meta nivel 40")
        H:slash("meta item |cffffffff|Hitem:4306::::::::60:::::|h[Tecido de Seda]|h|r 40")
        H:slash("meta"); local W = H.env.FarolGoals
        T.eq(W.farolDocked, true); T.eq(W:GetWidth(), 770)
        local p = W.farolPanels
        T.eq(H:text(p.gold.title), "Ouro"); T.eq(H:text(p.gold.sub), "meta 500g")
        T.eq(H:text(p["text:gold1.l"].fs), "Você tem"); T.has(H:text(p["text:gold2.v"].fs), "376g")
        T.eq(H:text(p.level.title), "Nível"); T.has(H:text(p.level.sub), "ao 40")
        T.has(H:text(p["text:level2.v"].fs), "níveis")
        T.eq(H:text(p.farm.title), "Farm (itens)"); T.has(H:text(p.farm.sub), "1 de 10")
        T.ok(p.fcard1.bg:IsShown(), "card for the farm goal"); T.ok(not p.fcard2.bg:IsShown(), "no card without a goal")
        T.ok(W.farmRows[1].icon:IsShown(), "item icon"); T.has(H:text(W.farmRows[1].text), "27/40")
        T.ok(not W.farmRows[1].set:IsShown(), "Enter in the box sets the amount")
        T.ok(not W.hint:IsShown()); T.eq(W._bgAlpha, 0)
        W:Hide()
        T.ok(not p.gold.bg:IsShown(), "panels hidden outside the hub"); T.ok(not W.farmRows[1].icon:IsShown())
        H:slash("central off"); H:slash("meta")
        T.ok(W.hint:IsShown()); T.ok(W.farmRows[1].set:IsShown()); T.eq(W.gold.box._x, 84, "usual layout back")
        T.has(H:text(W.gold.status), "de 500g")
    end },

    { "3.30: Dungeons (now, averages, history) and Completed quests in cards inside the hub", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" })
        local now = 1800000000
        H.env.time = function(t) if t then return os.time(t) end return now end
        H.env.GetInstanceInfo = function() return "Cripta Antiga", H.instanceType end
        H:login({ hub = true, questRecord = true },
            { runs = { list = { { n = "Torre", k = "party", t = now - 9000, s = 2400, x = 16000, g = 81200, l = 27, r = 0, e = 0, d = 1 },
                                 { n = "Fortaleza", k = "raid", t = now - 90000, s = 6000, x = 30000, g = 140000, l = 58, r = 1, e = 0, d = 4 } } } })
        H.instanceType = "party"; H:event("PLAYER_ENTERING_WORLD")
        for _ = 1, 3 do now = now + 1; H:update(1) end
        H:slash("masmorra"); local R = H.env.FarolRuns
        T.eq(R.farolDocked, true)
        local p = R.farolPanels
        T.eq(H:text(p.now.title), "Agora: Cripta Antiga"); T.has(H:text(p.now.sub), "desde")
        T.eq(H:text(p.avg.title), "Últimas 2"); T.eq(H:text(p["text:avg1.v"].fs), "1h 10m")
        T.eq(H:text(p.hist.sub), "2 de 10 · deste personagem")
        T.ok(p.row1.bg:IsShown()); T.ok(p.row2.bg:IsShown()); T.ok(not p.row3.bg:IsShown(), "no row card without a run")
        now = now + 60; H:update(1)
        T.eq(H:text(p["text:now1.v"].fs), "1m", "the current run updates live")
        H.instanceType = nil; H:event("PLAYER_ENTERING_WORLD")
        T.eq(H:text(p.now.title), "Corrida atual"); T.eq(H:text(p.avg.title), "Últimas 3", "the run went to the history")
        R:Hide(); T.ok(not p.now.bg:IsShown())
        local name, realm = H.ns.CurrentCharacter() -- 2ª passada: reino vazio e sobrenome (WoW Forever real)
        H.env.FarolDB.completed = { [realm] = { [name] = { list = {
            { i = 1520, n = "Lobos", l = 24, z = "Vale", t = now - 60 }, { i = 1521, n = "Ervas", t = now - 3 * 86400 } } } } }
        H:slash("concluidas"); local C = H.env.FarolCompleted
        T.eq(C.farolDocked, true)
        local q = C.farolPanels
        T.eq(H:text(q.list.title), "Últimas entregues"); T.eq(H:text(q["text:sum1.v"].fs), "2")
        T.eq(H:text(q["text:sum2.v"].fs), "1", "turned in today"); T.eq(H:text(q["text:qd_col_zone"].fs), "Zona")
        T.ok(not C.recorded:IsShown()); T.ok(not C.note:IsShown())
        H:click(H.env.FarolCompletedRow1); T.ok(H.env.FarolCompletedLink:IsShown(), "link still works in the hub")
        C:Hide(); T.ok(not q.list.bg:IsShown()); T.ok(C.recorded:IsShown(), "usual texts back outside the hub")
    end },

    { "3.31: Loot, Alarms and the warnings history in cards inside the hub", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H:login({ hub = true })
        for i = 1, 3 do
            H:event("CHAT_MSG_LOOT", "Você recebe saque: |cff1eff00|Hitem:" .. (7000 + i) .. "|h[Item " .. i .. "]|h|r.")
        end
        H:event("CHAT_MSG_LOOT", "Você recebe saque: |cffffffff|Hitem:7009|h[Pano]|h|r.")
        H:slash("saque"); local L = H.env.FarolLoot
        T.eq(L.farolDocked, true); T.eq(L:GetWidth(), 770)
        local p = L.farolPanels
        T.eq(H:text(p.list.title), "Últimos saques"); T.eq(H:text(p["text:sum1.v"].fs), "4")
        T.has(H:text(p["text:sum2.v"].fs), "3", "uncommon or better")
        T.ok(p.lrow1.bg:IsShown()); T.ok(p.lrow4.bg:IsShown()); T.ok(not p.lrow5.bg:IsShown(), "no card without loot")
        T.ok(not L.grip:IsShown(), "the hub has its own size grip"); T.ok(not L.hint:IsShown())
        L:Hide(); T.ok(L.grip:IsShown(), "grip back outside the hub"); T.ok(not p.list.bg:IsShown())
        H:slash("alarme add 07:30 Raide"); H:slash("alarme add 12:00 servidor"); H:slash("alarme off 2")
        H:slash("alarme"); local A = H.env.FarolAlarms
        T.eq(A.farolDocked, true)
        local a = A.farolPanels
        T.eq(H:text(a["text:nexttime"].fs), "07:30", "next alarm on"); T.has(H:text(a["text:nextline"].fs), "Raide")
        T.eq(H:text(a.list.sub), "2 de 10 · marque para ligar")
        T.eq(H:text(a["text:atime1"].fs), "07:30"); T.has(H:text(a["text:awhen1"].fs), "em ")
        T.has(H:text(a["text:awhen2"].fs), "desligado"); T.ok(not a.arow3.bg:IsShown())
        T.ok(not A.hint:IsShown()); A:Hide(); T.ok(A.hint:IsShown(), "usual layout back"); T.eq(A.rows[1].check._x, 20)
        H.env.FarolCharDB.warnHistory = { { t = 1700000000, text = "Antigo" }, { t = os.time() - 120, text = "Bolsas quase cheias" } }
        H:slash("historico"); local W = H.env.FarolWarnHistory
        T.eq(W.farolDocked, true)
        local w = W.farolPanels
        T.eq(H:text(w["text:sum1.v"].fs), "2"); T.eq(H:text(w["text:sum2.v"].fs), "1", "today")
        T.has(H:text(w["text:sum3.v"].fs), "há "); T.eq(H:text(w["text:day1"].fs), "HOJE")
        T.eq(H:text(W.rows[1]), "Bolsas quase cheias"); T.has(H:text(w["text:day2"].fs), "/", "older day: date")
        W:Hide(); T.has(H:text(W.rows[1]) or "", "Bolsas", "usual rows back")
    end },

    { "3.31: hub size grip (70% to 130%, saved and validated), size command and the medallion parts", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H:login({ hub = true, hubNew = false })
        H:slash("central"); local hub = H.env.FarolHub
        T.eq(hub:GetScale(), 1, "100% by default"); T.ok(H.env.FarolHubResize, "grip exists")
        local cx, cy = 1000, 500
        H.env.GetCursorPosition = function() return cx, cy end
        H.ns.Hub.StartResize(H.env.FarolHubResize)
        cx = cx + 500; H.env.FarolHubResize._scripts.OnUpdate(H.env.FarolHubResize, 0.1)
        T.eq(H.env.FarolDB.hubScale, 1.3, "bigger, at most 130%"); T.eq(hub:GetScale(), 1.3)
        cx = 0; cy = 2000; H.env.FarolHubResize._scripts.OnUpdate(H.env.FarolHubResize, 0.1)
        T.eq(H.env.FarolDB.hubScale, 0.7, "smaller, at least 70%")
        H.ns.Hub.StopResize(); T.eq(H.env.FarolHubResize._scripts.OnUpdate, nil)
        H.env.FarolHubResize._scripts.OnDoubleClick(H.env.FarolHubResize); T.eq(H.env.FarolDB.hubScale, 1, "double-click: 100%")
        H:slash("central tamanho 85"); T.eq(H.env.FarolDB.hubScale, 0.85); T.has(H:lastMsg(), "85%")
        H:slash("central tamanho 300"); T.has(H:lastMsg(), "uso: /farol central tamanho"); T.eq(H.env.FarolDB.hubScale, 0.85)
        H.env.GetCursorPosition = function() error("x") end
        H.ns.Hub.StartResize(H.env.FarolHubResize) -- cursor com erro: nada quebra
        T.eq(hub.medalRing, nil, "3.31.1: no ring (it came out crooked in the game)"); T.eq(hub.medal:GetWidth(), 28); T.eq(hub.medal:GetHeight(), 28, "square")
        T.eq(hub.medal._anchorPoint, "LEFT"); T.eq(hub.medal._anchor, hub.topBack, "top-left corner of the top bar")
        T.eq(hub.title._anchor, hub.topBack, "title on the same line (both centered on the top bar)")
        T.eq(hub.medal._texture, "Interface\\AddOns\\Farol\\Media\\Farol", "the icon sits next to the title")
        for _, bad in ipairs({ 0 / 0, 1 / 0, 0.2, 5, "x" }) do
            local X = Mock.new():login({ hub = true, hubScale = bad })
            T.eq(X.env.FarolDB.hubScale, 1, "bad size goes back to 100%: " .. tostring(bad))
        end
        local Y = Mock.new():login({ hub = true, hubScale = 1.2 }); Y:slash("central")
        T.eq(Y.env.FarolHub:GetScale(), 1.2, "saved size is used when the hub opens")
    end },

    { "3.31.2: the hub X closes everything (no docked window left open); inner X hidden in the hub", function(T, Mock)
        for _, sec in ipairs({ { "warnings", "FarolWarnHistory" }, { "tasks", "FarolTasks" }, { "loot", "FarolLoot" },
                { "alarms", "FarolAlarms" }, { "notes", "FarolNotes" }, { "keep", "FarolKeep" }, { "goals", "FarolGoals" },
                { "quests", "FarolCompleted" }, { "runs", "FarolRuns" }, { "settings", "FarolOptions" } }) do
            local H = Mock.new({ locale = "ptBR" }); H:login({ hub = true })
            H:slash("central"); H.ns.Hub.Select(sec[1])
            local W = H.env[sec[2]]
            T.ok(W:IsShown() and W.farolDocked, sec[1] .. " docked")
            T.ok(W.farolClose and not W.farolClose:IsShown(), sec[1] .. ": its own X is hidden inside the hub")
            H.env.FarolHub:Hide() -- o X da Central (o jogo também esconde as janelas de dentro)
            T.ok(not W:IsShown(), sec[1] .. ": closed together with the hub, not left open on its own")
            T.eq(W:GetParent(), H.env.UIParent, sec[1] .. ": given back"); T.ok(W.farolClose:IsShown(), sec[1] .. ": X back")
            H:slash("central off")
            if sec[1] == "settings" then H:slash("menu") else H.ns.Hub.Select(sec[1]) end
        end
    end },

    { "3.31.2: Home tasks card shows the daily and weekly reset on their own lines; labels fit their text", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H:login({ hub = true }); H:slash("central")
        local card = H.env.FarolHub.pages.home.cards[4]
        -- 3.69: vazio, a linha de baixo diz o que fazer
        T.has(H:text(card.rows[1].left), "Nenhuma tarefa ainda."); T.has(H:text(card.rows[2].left), "Clique aqui para criar uma.")
        T.eq(H:text(card.rows[3].left), "Diárias 0/0"); T.eq(H:text(card.rows[4].left), "Semanais 0/0")
        T.ok(H:text(card.rows[3].right) ~= "" and H:text(card.rows[3].right) ~= "--", "daily countdown shown")
        local row = card.rows[3]
        T.ok(row.left:GetWidth() + row.right:GetWidth() + 34 <= card:GetWidth() + 0.5, "label + value fit the card")
        T.ok(row.left:GetWidth() >= 150, "the label gets the width of its text (simulator: 150)")
    end },

    { "3.32: Settings in cards inside the hub (same options, kept in sync); the usual menu outside", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H:login({ hub = true })
        H:slash("central"); H.ns.Hub.Select("settings")
        local W = H.env.FarolOptions
        local d, simple = W.detailControls, W.controls
        T.ok(d and d.detail, "a set of controls made for the hub")
        T.ok(d.pages.bar:IsShown() and not simple.pages.bar:IsShown() and not simple.tabs.bar:IsShown(), "only the cards show")
        local p = d.pages.bar.farolPanels
        T.eq(H:text(p.barcard.title), "Qual barra você está editando?"); T.eq(H:text(p.packcard.title), "Começo rápido")
        T.eq(H:text(p.grp1.title), "Desempenho"); T.has(H:text(p.grp1.sub), " de 3")
        T.has(H:text(d.hint), "itens na barra")
        H:click(d.items.mem) -- marca um item no cartão: o menu de sempre acompanha
        T.eq(simple.items.mem:GetChecked() and true or false, H.env.FarolDB.items.mem and true or false)
        H:click(d.tabs.warnings)
        T.ok(d.pages.warnings:IsShown()); T.eq(H:text(d.pages.warnings.farolPanels.wgear.title), "Equipamento e bolsas")
        H:click(d.tabs.general)
        local g = d.pages.general.farolPanels
        T.eq(H:text(g.lang.title), "Idioma"); T.has(H:text(g.restore.title), "Restaurar")
        T.ok(not d.langHeader:IsShown(), "old section headers hidden in the cards")
        H:slash("aviso"); T.ok(d.pages.warnings:IsShown(), "/farol aviso opens the Warnings card page inside the hub")
        H.env.FarolHub:Hide()
        H:slash("central off"); H:slash("menu")
        T.ok(W:IsShown() and not W.farolDocked); T.ok(simple.tabs.bar:IsShown(), "usual tabs back")
        T.ok(not d.tabs.bar:IsShown() and not d.pages.warnings:IsShown(), "cards hidden outside the hub")
    end },

    { "3.34: Home in cards: goals, now (run or next alarm), value of ready quests (off until turned on), tasks, gear, reminders", function(T, Mock)
        -- 3.70: cartões vazios inteiros (o fino tem o próprio teste em test_home)
        local H = Mock.new({ locale = "ptBR" }); H:login({ hub = true, startPending = false, homeFull = true })
        H.env.GetInstanceInfo = function() return "Cripta Antiga", H.instanceType end
        H:slash("central")
        local home = H.env.FarolHub.pages.home
        local function card(i)
            local c, out = home.cards[i], {}
            for _, row in ipairs(c.rows) do
                if row.left:IsShown() then out[#out + 1] = H:text(row.left) .. "=" .. H:text(row.right) end
            end
            return table.concat(out, " | "), c
        end
        local function bar(c, i) local b = c.farolBars and c.farolBars["home" .. i]; return b and b.back:IsShown() or false end
        -- vazio: frases curtas, nada de valor das missões (regra 8: a opção vem desligada)
        T.has(card(1), "Nenhuma meta ainda."); T.eq(H:text(home.cards[1].title), "Metas")
        T.has(card(2), "fora de masmorra ou raide"); T.has(card(2), "nenhum alarme ligado")
        T.has(card(3), "Valor das prontas"); T.has(card(3), "ligue em Menu > Avisos")
        T.has(card(4), "Diárias 0/0"); T.eq(H:text(home.cards[4].sub), "até o reset")
        T.eq(H:text(home.cards[6].title), "Avisos e lembretes"); T.has(card(6), "Anotações pendentes"); T.has(card(6), "Itens guardados")
        -- metas de ouro e nível com barras
        H:slash("meta ouro 500"); H:slash("meta nivel 40"); H.ns.Hub.Refresh()
        local text, c1 = card(1)
        T.has(text, "Ouro 500g="); T.has(text, "Nível 40="); T.ok(bar(c1, 1) and bar(c1, 2), "a bar under each goal")
        T.ok(not bar(c1, 3), "no third bar"); T.eq(H:text(c1.sub), "ritmo desta sessão")
        -- próximo alarme (fora de masmorra): no Agora e nos lembretes; clique abre Alarmes
        H:slash("alarme add 07:30 Raide"); H.ns.Hub.Refresh()
        local now, c2 = card(2)
        T.has(now, "Próximo alarme=07:30"); T.has(now, "Toca=em "); T.has(now, "Raide"); T.eq(c2.section, "alarms")
        T.has(card(6), "Próximo alarme=07:30")
        -- dentro de uma masmorra: a corrida atual
        H.instanceType = "party"; H:event("PLAYER_ENTERING_WORLD"); H.ns.Runs.Update(); H.ns.Hub.Refresh()
        now, c2 = card(2)
        T.has(now, "Cripta Antiga="); T.has(now, "XP=+"); T.has(now, "Saques=0"); T.has(H:text(c2.sub), "masmorra · desde ")
        T.eq(c2.section, "runs")
        -- valor das prontas, só com a opção ligada
        H.quests = { { title = "Pronta", level = 20, done = true, xp = 5000, money = 1800 }, { title = "Andando", level = 20 } }
        H.env.FarolDB.warnings.questValue = true; H:questSync(); H.ns.Hub.Refresh()
        local q = card(3)
        T.has(q, "Prontas para entregar="); T.has(q, "5000 XP"); T.ok(not string.find(q, "ligue em", 1, true), "no hint when on")
        T.ok(string.find(q, "sobe para o nível", 1, true) or string.find(q, ": faltam ", 1, true), "level line")
        T.has(H:text(home.cards[3].sub), "diário 2/")
        -- tarefas com barra
        H:slash("tarefa add Diária"); H:slash("tarefa add semanal Semanal"); H.ns.Hub.Refresh()
        local t, c4 = card(4)
        T.has(t, "Diárias 0/1="); T.has(t, "Semanais 0/1="); T.ok(bar(c4, 1) and bar(c4, 2), "a bar for each kind")
        -- equipamento: durabilidade e bolsas com barras
        local g, c5 = card(5)
        T.has(g, "Durabilidade=" ); T.has(g, "ocupados"); T.ok(bar(c5, 1) and bar(c5, 2))
        -- próximo nível pelo ritmo, quando há XP na sessão
        T.has(H:text(home.xpText), "XP ")
        -- inglês
        H:slash("idioma en"); H.ns.Hub.Refresh()
        T.eq(H:text(home.cards[2].title), "Now"); T.eq(H:text(home.cards[6].title), "Warnings and reminders")
    end },

    { "3.34.1: the first time Farol opens in a session it starts on Home (right-click on the bar too)", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H:login({ hub = true, startPending = false })
        H.env.FarolFrame._scripts.OnMouseUp(H.env.FarolFrame, "RightButton")
        local hub = H.env.FarolHub
        T.ok(hub and hub:IsShown(), "the hub opens"); T.ok(H.env.FarolHubNavhome.mark:IsShown(), "on Home")
        T.ok(not (H.env.FarolOptions and H.env.FarolOptions:IsShown()), "not on Settings")
        hub:Hide()
        H.env.FarolFrame._scripts.OnMouseUp(H.env.FarolFrame, "RightButton")
        T.ok(H.env.FarolOptions and H.env.FarolOptions:IsShown(), "after that, right-click opens the settings as before")
        T.ok(H.env.FarolHubNavsettings.mark:IsShown())
        -- o botão do minimapa e /farol central também abrem pela Início
        hub:Hide(); H:slash("central"); T.ok(H.env.FarolHubNavhome.mark:IsShown())
        -- estilo simples: o clique direito abre o menu, como sempre
        local S = Mock.new({ locale = "ptBR" }); S:login({ hub = false })
        S.env.FarolFrame._scripts.OnMouseUp(S.env.FarolFrame, "RightButton")
        T.ok(S.env.FarolOptions and S.env.FarolOptions:IsShown()); T.eq(S.env.FarolHub, nil)
    end },

    { "3.33: warning and alarm popups in the hub look (title + detail, level stripe, type icon); simple style unchanged", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H:login({ hub = true })
        H:update(1) -- o simulador começa com durabilidade baixa: um aviso
        local P = H.env.FarolWarnPopup
        T.ok(P and P:IsShown(), "warning shown")
        T.ok(P.farolPanels and P.farolPanels.pbg.bg:IsShown(), "Farol frame drawn"); T.ok(P.farolPopupIcon:IsShown())
        T.ok(P.farolStripe:IsShown() and P.farolKind:IsShown(), "level stripe and type icon")
        T.eq(P.farolKind._texture, "Interface\\Icons\\Trade_BlackSmithing")
        T.has(H:text(P.text), "\n", "title and detail on two lines")
        T.eq(P.title._anchorPoint, "TOPLEFT")
        H.talentPoints = 1; H:update(1)
        T.has(H:text(P.title), "(2)", "two warnings together")
        local row = P.rows[2]
        T.ok(row.farolStripe:IsShown() and row.farolKind:IsShown(), "each row has its stripe and icon")
        H:slash("central off"); H:update(1); H.talentPoints = 2; H:update(1)
        T.ok(not P.farolPanels.pbg.bg:IsShown(), "simple style: the usual popup"); T.ok(not row.farolStripe:IsShown())
        T.eq(P.title._anchorPoint, "TOP")
        -- alarme
        local A = Mock.new({ locale = "ptBR" }); A:login({ hub = true }); A:slash("alarme add 07:30 Raide da guilda")
        A:update(1); A.clock.hour, A.clock.min = 7, 30; A:update(1)
        local AP = A.env.FarolAlarmPopup
        T.ok(AP and AP:IsShown(), "alarm ringing")
        T.eq(A:text(AP.farolPanels["text:time"].fs), "07:30"); T.eq(A:text(AP.text), "Raide da guilda")
        T.has(A:text(AP.farolPanels["text:kind"].fs), "tocando agora"); T.ok(AP.farolPanels.pbg.bg:IsShown())
    end },

    { "saved value is validated; English texts; language dropdown", function(T, Mock)
        for _, bad in ipairs({ "sim", 1, 0 / 0, {} }) do
            local X = Mock.new():login({ hub = bad })
            T.eq(X.env.FarolDB.hub, false, "bad value goes back to off: " .. tostring(bad))
        end
        local E = Mock.new({ locale = "enUS" }):login({ hub = true })
        E:slash("hub"); local hub = E.env.FarolHub
        T.eq(E:text(E.env.FarolHubNavhome.text), "Home")
        T.has(E:text(hub.pages.home.hero.title), "This session")
        T.ok(hub.version, "version in the footer"); T.has(E:text(hub.foot), "nothing is sent")
        E:click(E.env.FarolHubNavsettings); local dset = E.env.FarolOptions.detailControls; E:click(dset.tabs.general)
        E:click(dset.langs.pt) -- 3.44: o idioma fica só nas Configurações
        T.eq(E.env.FarolDB.lang, "pt"); T.eq(E:text(E.env.FarolHubNavhome.text), "Início", "hub follows the language")
        T.eq(E:text(dset.summaryNow), "Resumo agora"); E:click(dset.summaryNow)
        T.has(chat(E), "resumo da sessão")
        T.has(E:text(dset.hub.label), "janelas soltas")
    end },

    { "3.44: sidebar collapses to icons, remembers the choice, the hub gets narrower and the data area keeps its size", function(T, Mock)
        for _, bad in ipairs({ "sim", 1, 0 / 0, {} }) do
            local X = Mock.new():login({ hubCollapsed = bad })
            T.eq(X.env.FarolDB.hubCollapsed, false, "bad value goes back to expanded: " .. tostring(bad))
        end
        local U = Mock.new():login({ items = { fps = true }, hub = true })
        T.eq(U.env.FarolDB.hubCollapsed, false, "rule 8: expanded for whoever updates")
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true })
        H:slash("central"); local hub = H.env.FarolHub
        local wide, cw = hub:GetWidth(), hub.content:GetWidth()
        T.ok(H.env.FarolHubNavrecipes.text:IsShown(), "names shown")
        H.env.GameTooltip.shown = false; H.env.FarolHubNavnotes._scripts.OnEnter(H.env.FarolHubNavnotes); T.ok(not H.env.GameTooltip:IsShown(), "no tooltip while expanded (a section that is on)")
        H:click(H.env.FarolHubCollapse)
        T.eq(H.env.FarolDB.hubCollapsed, true); T.ok(not H.env.FarolHubNavrecipes.text:IsShown(), "icons only")
        T.ok(H.env.FarolHubNavrecipes.icon:IsShown()); T.ok(hub.who:IsShown(), "character name stays in the footer (3.45)")
        T.eq(hub:GetWidth(), wide - 154, "the hub gets narrower"); T.eq(hub.content:GetWidth(), cw, "data area keeps its size")
        H.env.GameTooltip.lines = {}; H.env.FarolHubNavrecipes._scripts.OnEnter(H.env.FarolHubNavrecipes)
        T.ok(H.env.GameTooltip:IsShown()); T.has(H.strip(table.concat(H.env.GameTooltip.lines, " ")), "Receitas")
        H:click(H.env.FarolHubNavnotes); T.eq(H.env.FarolNotes:GetParent(), H.env.FarolHubContent, "sections still open while collapsed")
        H:slash("central"); H:slash("central")
        T.ok(not H.env.FarolHubNavhome.text:IsShown(), "stays collapsed when reopened")
        local K = Mock.new():login({ items = { fps = true }, hub = true, hubCollapsed = true })
        K:slash("central"); T.eq(K.env.FarolHub:GetWidth(), wide - 154, "remembered after reload")
        K:click(K.env.FarolHubCollapse); T.eq(K.env.FarolDB.hubCollapsed, false); T.eq(K.env.FarolHub:GetWidth(), wide)
        T.ok(K.env.FarolHubNavhome.text:IsShown(), "names back")
    end },

    { "3.44: the simple-style switch only asks inside the hub; the regular menu changes it at once", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true })
        H:slash("central"); H:click(H.env.FarolHubNavsettings)
        local dset = H.env.FarolOptions.detailControls; H:click(dset.tabs.general)
        H:check(dset.hub, false); T.eq(H.env.FarolDB.hub, true)
        H.now = H.now + 6 -- passou do prazo: volta a perguntar
        H.ns.RefreshOptions()
        T.eq(H:text(dset.hub.label), "Central (desligado: janelas soltas)", "ask expired")
        H:check(dset.hub, false); T.eq(H.env.FarolDB.hub, true, "asks again after 5 s")
        H:check(dset.hub, false); T.eq(H.env.FarolDB.hub, false)
        H:slash("menu"); local set = H.env.FarolOptions.controls; H:click(set.tabs.general)
        H:check(set.hub, true); T.eq(H.env.FarolDB.hub, true, "turning on never asks")
        local S = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = false })
        S.ns.Hub.SetEnabled(true); S.ns.Hub.Toggle()
        S:slash("menu"); local sset = S.env.FarolOptions.controls
        if S.env.FarolOptions:GetParent() == S.env.UIParent then
            S:check(sset.hub, false); T.eq(S.env.FarolDB.hub, false, "outside the hub: at once")
        end
    end },

    { "3.45: side bar in groups, settings pinned at the bottom, features that are off dimmed with 'off'", function(T, Mock)
        -- 3.69: com a "Lateral completa" (hubAllNav) a lateral é a de sempre, com as desligadas apagadas
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true, hubAllNav = true })
        H:slash("central"); local hub = H.env.FarolHub
        local heads = {}
        for _, head in pairs(hub.groupHeads) do heads[#heads + 1] = H:text(head.text) end
        table.sort(heads); T.eq(table.concat(heads, ","), "Dia a dia,Itens,Personagens,Progresso")
        -- ordem na tela: cada grupo de cima para baixo, sem sobrepor; Configurações no pé
        local last, n = nil, 0
        for _, group in ipairs(H.ns.Hub.NAV_GROUPS) do
            for _, key in ipairs(group[2]) do
                local b = H.env["FarolHubNav" .. key]; local y = b._y
                if last then T.ok(y <= last - 20, key .. " below the one before") end
                last = y; n = n + 1
            end
        end
        T.eq(n + 1, #H.ns.Hub.SECTIONS, "every section in a group, plus the pinned one")
        T.eq(H.env.FarolHubNavsettings._anchorPoint, "BOTTOMLEFT", "settings pinned at the bottom")
        -- desligadas: apagadas, com "off", clicáveis e com tooltip
        local mail = H.env.FarolHubNavmail
        T.ok(mail.tag:IsShown()); T.eq(H:text(mail.tag), "off"); T.eq(mail.farolOff, true)
        T.ok(not H.env.FarolHubNavwhere.tag:IsShown(), "where is always on: never dimmed")
        T.ok(not H.env.FarolHubNavkeep.tag:IsShown()); T.ok(not H.env.FarolHubNavruns.tag:IsShown())
        H.env.GameTooltip.lines = {}; mail._scripts.OnEnter(mail)
        T.ok(H.env.GameTooltip:IsShown()); T.has(H.strip(table.concat(H.env.GameTooltip.lines, " ")), "Correio · off")
        T.has(H.strip(table.concat(H.env.GameTooltip.lines, " ")), "clique para ver e ligar")
        H:click(mail); T.eq(H.env.FarolMail:GetParent(), H.env.FarolHubContent, "an off section still opens")
        T.eq(H.env.FarolDB.mailLog, false, "rule 8: clicking never turns it on")
        T.ok(not mail.tag:IsShown(), "the open section is never dimmed")
        H:slash("correio ligar"); H:update(1)
        H:click(H.env.FarolHubNavhome); T.ok(not mail.tag:IsShown(), "turned on: no longer dimmed"); T.eq(mail.farolOff, false)
        T.ok(H.env.FarolHubNavrecipes.tag:IsShown())
        -- recolhida: títulos viram filetes, sem "off" (o cinza fica)
        H:click(H.env.FarolHubCollapse)
        for _, head in pairs(hub.groupHeads) do T.ok(not head.text:IsShown()); T.ok(head.line:IsShown()) end
        T.ok(not H.env.FarolHubNavrecipes.tag:IsShown()); T.eq(H.env.FarolHubNavrecipes.farolOff, true)
        -- nome e nível no rodapé
        T.ok(hub.who:IsShown()); T.has(H:text(hub.whoInfo), "Nível")
        local E = Mock.new({ locale = "enUS" }):login({ items = { fps = true }, hub = true })
        E:slash("hub"); local eh = {}
        for _, head in pairs(E.env.FarolHub.groupHeads) do eh[#eh + 1] = E:text(head.text) end
        table.sort(eh); T.eq(table.concat(eh, ","), "Characters,Day to day,Items,Progress")
    end },
    { "3.46 hub buttons: switch for on/off, bronze/primary buttons, red danger only for deleting", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true, startPending = false })
        local Kit = H.ns.Hub.Kit
        -- interruptor: estado, texto curto, tooltip com a ação; o clique só pede, quem chama decide
        local asked
        local t = Kit.Toggle(H.env.UIParent, nil, function(v) asked = v end)
        T.eq(t.farolOn, false); T.eq(H:text(t.state), "Off")
        H:click(t); T.eq(asked, true); T.eq(t.farolOn, false, "the caller sets the real state")
        t:SetOn(true); T.eq(H:text(t.state), "On"); H:click(t); T.eq(asked, false)
        t.farolTip = "Receitas"; H.env.GameTooltip.lines = {}; t._scripts.OnEnter(t)
        T.has(H.strip(table.concat(H.env.GameTooltip.lines, " ")), "Clique para desligar.")
        T.eq(t.edge._texture, "Interface\\AddOns\\Farol\\Media\\ToggleTrack"); T.eq(t.knob._texture, "Interface\\AddOns\\Farol\\Media\\ToggleKnob")
        -- pele reversível
        local b = H.env.CreateFrame("Button", nil, H.env.UIParent, "UIPanelButtonTemplate")
        Kit.Skin(b, "danger"); T.eq(b.farolSkin, "danger"); T.ok(b.farolSkinParts.alert:IsShown(), "danger shows the alert icon")
        Kit.Skin(b, "normal"); T.eq(b.farolSkin, "normal"); T.ok(not b.farolSkinParts.alert:IsShown())
        Kit.Skin(b, nil); T.eq(b.farolSkin, nil); T.ok(not b.farolSkinParts.bg:IsShown(), "back to the game's button")
        Kit.Skin(nil, "normal"); Kit.Skin(H.env.CreateFrame("Button"), nil) -- nada quebra
        -- Primeiros passos: interruptores e botões de pele
        H:slash("central passos")
        local st = H.env.FarolHub.pages.start
        T.eq(H.env.FarolStartPickApply.farolSkin, "primary"); T.eq(st.goals[1].farolSkin, "normal"); T.eq(st.settings.farolSkin, "normal"); T.eq(st.undo.farolSkin, "normal")
        for _, r in ipairs(st.rows) do T.ok(r.button.SetOn, r.f.id .. " is a switch") end
        -- seções com registro (3.47): interruptor e apagar vermelho no cabeçalho; a janela esconde os dela
        local head = H.env.FarolHubHead
        local cases = { { "recipes", "recipeLog", "FarolRecipes" }, { "mail", "mailLog", "FarolMail" },
                        { "reps", "repLog", "FarolRep" }, { "timeline", "timeline", "FarolTimeline" } }
        for _, c in ipairs(cases) do
            H.env.FarolDB[c[2]] = true
            H:click(H.env["FarolHubNav" .. c[1]]); H:update(1)
            local w = H.env[c[3]]
            T.ok(w and w.farolInHub, c[1] .. " docked")
            T.ok(head.switch:IsShown(), c[1] .. " header switch"); T.eq(head.switch.farolOn, true)
            T.ok(head.clear:IsShown(), c[1] .. " header clear"); T.eq(head.clear.farolSkin, "danger")
            T.eq(H:text(head.clear), H:text(w.clear), c[1] .. " header clear mirrors the window's button")
            T.ok(not w.toggle:IsShown(), c[1] .. " hides the old on/off button"); T.ok(not w.clear:IsShown())
            H:click(head.switch); T.eq(H.env.FarolDB[c[2]], false, c[1] .. " switch turns it off")
            T.eq(head.switch.farolOn, false); T.ok(not head.clear:IsShown(), c[1] .. " off: nothing to clear")
            T.has(H:text(head.state), "desligado")
            T.ok(w.toggle:IsShown(), c[1] .. " off: the call to action is back"); T.eq(w.toggle.farolSkin, "primary")
            H:click(head.switch); T.eq(H.env.FarolDB[c[2]], true, c[1] .. " and back on")
        end
        -- estilo simples: nada muda
        local S = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = false, recipeLog = true })
        S:slash("receitas"); S:update(1)
        local w = S.env.FarolRecipes
        T.ok(w:IsShown()); T.ok(w.toggle:IsShown(), "simple style keeps the game's button")
        T.eq(w.clear.farolSkin, nil)
        T.ok(w.clear:IsShown(), "simple style keeps its Clear button")
    end },
    { "3.47 section header: name, state and actions always in the same place", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = true, startPending = false, recipeLog = true })
        H:slash("central"); H:update(1)
        local head = H.env.FarolHubHead
        T.ok(head:IsShown()); T.eq(H:text(head.title), "Início"); T.ok(not head.switch:IsShown(), "home: state only")
        T.ok(H:text(head.state) ~= "", "home has a state line")
        -- todas as seções: título, estado, nada quebra; interruptor só nas com registro
        for _, section in ipairs(H.ns.Hub.SECTIONS) do
            H.ns.Hub.Select(section.key); H:update(1)
            T.eq(H:text(head.title), H:text(H.env["FarolHubNav" .. section.key].text), section.key .. " title")
            T.ok(H:text(head.state) ~= "", section.key .. " state")
            T.eq(head.switch:IsShown(), H.ns.Hub.OFF_OPTION[section.key] ~= nil, section.key .. " switch only with recording")
        end
        -- Tarefas: só o estado
        H:slash("tarefa add pescar"); H.ns.Hub.Select("tasks"); H:update(1)
        T.has(H:text(head.state), "diárias 0 de 1"); T.ok(not head.clear:IsShown())
        -- apagar pelo cabeçalho: usa o botão da janela (lista vazia apaga direto, com a mensagem de sempre)
        H.ns.Hub.Select("recipes"); H:update(1)
        T.ok(head.clear:IsShown()); H.msgs = {}; H:click(head.clear)
        T.has(H.strip(table.concat(H.msgs, " ")), "receitas: anotações apagadas.")
        -- Missões concluídas: a caixinha virou o interruptor do cabeçalho
        H.ns.Hub.Select("quests"); H:update(1)
        T.ok(head.switch:IsShown()); T.eq(head.switch.farolOn, false)
        T.ok(not H.env.FarolCompleted.record:IsShown(), "the checkbox leaves the hub view")
        H:click(head.switch); T.eq(H.env.FarolDB.questRecord, true, "header switch turns recording on")
        T.eq(head.switch.farolOn, true); T.ok(not head.clear:IsShown(), "completed quests: no clear button")
        H:click(head.switch); T.eq(H.env.FarolDB.questRecord, false)
        -- recolhida: o cabeçalho anda junto com a área dos dados
        H:click(H.env.FarolHubCollapse); T.ok(head:IsShown())
        -- estilo simples: a caixinha volta
        local S = Mock.new({ locale = "ptBR" }):login({ items = { fps = true }, hub = false })
        S:slash("concluidas"); T.ok(S.env.FarolCompleted.record:IsShown(), "simple style keeps the checkbox")
        -- inglês
        local E = Mock.new({ locale = "enUS" }):login({ items = { fps = true }, hub = true, startPending = false })
        E:slash("hub"); E.ns.Hub.Select("combat"); E:update(1)
        T.has(E:text(E.env.FarolHubHead.state), "off"); T.eq(E:text(E.env.FarolHubHead.label), "Recording")
    end },
    { "3.48 friendlier settings: tabs with icons, which bar, quick start, N of M on, one hint, hub buttons", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" })
        H:login({ hub = true, startPending = false, items = { fps = true, ms = true, mem = true, gold = true } })
        H:slash("central"); H.ns.Hub.Select("settings")
        local W = H.env.FarolOptions
        local d, simple = W.detailControls, W.controls
        -- abas: ícone + nome; a aberta em dourado (primary), as outras bronze; nada de vermelho
        T.has(H:text(d.tabs.bar), "Itens da barra"); T.ok(H:text(d.tabs.bar) ~= "Itens da barra", "an icon before the name")
        T.eq(d.tabs.bar.farolSkin, "primary"); T.eq(d.tabs.warnings.farolSkin, "normal")
        H:click(d.tabs.warnings)
        T.eq(d.tabs.warnings.farolSkin, "primary"); T.eq(d.tabs.bar.farolSkin, "normal")
        H:click(d.tabs.bar)
        -- qual barra: a ativa em dourado; a desligada com o texto apagado e a explicação ao passar o mouse
        T.eq(d.bars[1].farolSkin, "primary"); T.eq(d.bars[2].farolSkin, "normal")
        T.has(d.bars[2]._text, "|c"); T.eq(H:text(d.bars[1]), "Barra 1")
        d.bars[2]._scripts.OnEnter(d.bars[2]); T.has(H:text(d.info), "desligada")
        d.bars[2]._scripts.OnLeave(d.bars[2])
        T.eq(H:text(d.shown.label), "Mostrar esta barra"); T.eq(H:text(d.locked.label), "Travar no lugar")
        -- começo rápido: cada pacote diz o que liga
        T.eq(H:text(d.packDesc[1]), "FPS, ouro, durabilidade"); T.eq(d.packs[1].farolSkin, "normal")
        -- "N de M ligados" (dourado quando todos); uma dica só, no rodapé
        local p = d.pages.bar.farolPanels
        local function Measure(fs) fs.GetStringWidth = function(self) return #H:text(self) * 7.2 end end
        for g = 1, 6 do Measure(p["grp" .. g].title); Measure(p["grp" .. g].sub) end
        H.ns.RefreshOptions()
        T.has(H:text(p.grp1.sub), "3 de 3 ligados")
        T.eq(H:text(p.grp3.sub), "0 de 5", "too long next to 'Equipamento e bolsas': just the numbers"); T.has(p.grp1.sub._text, "ffd100")
        T.has(H:text(p.grp4.sub), "1 de 3"); T.ok(not p.grp4.sub._text:find("ffd100", 1, true))
        T.eq(H:text(d.hint), "4 de 31 itens na barra")
        T.has(H:text(d.info), "Use as setas"); H:click(H.env.FarolMyBarAll) -- 3.74: as caixinhas ficam em "Ver todos os itens"
        T.has(H:text(d.info), "Passe o mouse num item"); T.ok(not H:text(d.info):find("engrenagem", 1, true), "the gear hint is gone")
        T.eq(d.appearance.farolSkin, "normal"); T.eq(d.order.farolSkin, "normal")
        T.eq(H:text(d.gears.hearth.word), "configurar")
        -- pacote aplicado: a mensagem no rodapé e o Desfazer ao lado
        H:click(d.packs[2])
        T.ok(d.packUndo:IsShown()); T.eq(d.packUndo.farolSkin, "normal"); T.has(H:text(d.hint), "Upando")
        H:click(d.packUndo)
        -- Geral: idioma escolhido em dourado; "Esquecer" é o único vermelho (perigo)
        H:click(d.tabs.general)
        T.eq(d.langs[H.env.FarolDB.lang].farolSkin, "primary"); T.eq(d.forget.farolSkin, "danger")
        T.eq(d.reset.farolSkin, "normal"); T.eq(H:text(d.forget), "Esquecer personagens")
        T.ok(not d.tools[1]:IsShown()); T.eq(d.warnings.recommended.farolSkin, "normal")
        -- o menu de sempre (fora da Central) não muda
        T.eq(simple.tabs.bar.farolSkin, nil); T.eq(simple.appearance.farolSkin, nil); T.eq(simple.forget.farolSkin, nil)
        T.eq(H:text(simple.tabs.bar), "Barra")
        T.has(H:text(simple.bars[2]), "(desl.)"); T.eq(H:text(simple.shown.label), "Mostrar")
        local E = Mock.new({ locale = "enUS" }); E:login({ hub = true, startPending = false })
        E:slash("hub"); E.ns.Hub.Select("settings")
        local e = E.env.FarolOptions.detailControls
        T.has(E:text(e.tabs.bar), "Bar items"); T.eq(E:text(e.pages.bar.farolPanels.packcard.title), "Quick start")
        T.eq(E:text(e.packDesc[4]), "run, resets, ammo")
    end },
    { "3.49 friendlier warnings tab: quick choice explained, N of M on, limits as a sentence, breaks on one line, one hint", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H:login({ hub = true, startPending = false })
        H:slash("central"); H.ns.Hub.Select("settings")
        local W = H.env.FarolOptions
        local d = W.detailControls
        H:click(d.tabs.warnings); H:click(H.env.FarolMyWarnAll) -- 3.75: a tela de sempre fica em "Ver todos os avisos"
        local w, p = d.warnings, d.pages.warnings.farolPanels
        T.eq(H:text(p.wtop.title), "Escolha rápida"); T.ok(not w.topHint:IsShown())
        T.has(H:text(w.hubText.rec), "liga os 5 avisos de sempre"); T.eq(H:text(w.hubText.off), "nenhum aviso · o histórico fica")
        T.eq(H:text(p.wgear.sub), "2 de 4 ligados"); T.eq(H:text(p.wchar.sub), "3 de 5 ligados"); T.eq(H:text(p.wbreak.sub), "0 de 2 ligados")
        T.eq(H:text(w.ammoYellowLabel), "avisar com menos de"); T.eq(H:text(w.ammoRedLabel), "· crítico")
        T.eq(H:text(w.pauseAnywhere.label), "também em lutas"); T.has(H:text(w.hubText.breaknote), "espera a luta")
        T.eq(H:text(w.remindLabel), "Adiar por padrão:"); T.eq(H:text(w.questReady.label), "Missões prontas (cidade ou estalagem)")
        T.eq(H:text(w.hubText.count), "5 de 17 avisos ligados")
        T.has(H:text(w.info), "Passe o mouse num aviso"); T.ok(not H:text(w.info):find("Tudo é opcional", 1, true), "the long paragraph is gone")
        w.durab._scripts.OnEnter(w.durab); T.ok(H:text(w.info):find("Passe o mouse", 1, true) == nil, "hovering shows that warning")
        w.durab._scripts.OnLeave(w.durab)
        -- tudo cheio fica dourado; desligar todos zera a contagem
        H:check(w.ammo, true); H:check(w.reag, true)
        T.eq(H:text(p.wgear.sub), "4 de 4 ligados"); T.has(p.wgear.sub._text, "ffd100")
        H:click(w.allOff); T.eq(H:text(w.hubText.count), "0 de 17 avisos ligados")
        H:click(w.recommended); T.eq(H:text(w.hubText.count), "5 de 17 avisos ligados")
        -- o menu de sempre (fora da Central) não muda
        local simple = W.controls.warnings
        T.eq(H:text(simple.remindLabel), "\"Lembrar em\" padrão:"); T.eq(H:text(simple.questReady.label), "Missões prontas (cidade/estalagem)")
        T.eq(H:text(simple.ammoYellowLabel), "atenção:"); T.eq(simple.hubText, nil)
        T.has(H:text(simple.info), "Tudo é opcional")
        local E = Mock.new({ locale = "enUS" }); E:login({ hub = true, startPending = false })
        E:slash("hub"); E.ns.Hub.Select("settings"); E:click(E.env.FarolOptions.detailControls.tabs.warnings)
        local ew = E.env.FarolOptions.detailControls.warnings
        T.eq(E:text(ew.remindLabel), "Snooze by default:"); T.eq(E:text(ew.hubText.count), "5 of 17 warnings on")
    end },
    { "3.50 friendlier tools tab: sidebar groups, icon, live state, off sections dimmed, rows open the section", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H:login({ hub = true, startPending = false })
        H:slash("central"); H.ns.Hub.Select("settings")
        local W = H.env.FarolOptions
        local d = W.detailControls
        H:click(d.tabs.tools)
        local p, rows = d.pages.tools.farolPanels, d.toolRows
        T.eq(H:text(p.tgrp1.title), "Personagens"); T.eq(H:text(p.tgrp1.sub), "páginas e registros")
        T.eq(H:text(p.tgrp4.title), "Dia a dia")
        -- uma linha por seção da lateral (fora Início, Primeiros passos e Configurações)
        local n = 0
        for _ in pairs(rows) do n = n + 1 end
        T.eq(n, 21); T.eq(rows.home, nil); T.eq(rows.settings, nil)
        T.eq(H:text(rows.warnings.name), "Histórico de avisos"); T.eq(H:text(rows.chars.name), "Personagens")
        T.ok(rows.tasks.icon._texture ~= nil or rows.tasks.icon.GetTexture ~= nil)
        -- estado de agora (o mesmo do cabeçalho) e funções desligadas apagadas
        T.has(H:text(rows.tasks.state), "diárias"); T.ok(not rows.tasks.farolOff)
        T.ok(rows.timeline.farolOff); T.eq(H:text(rows.timeline.state), "desligado · clique para ligar")
        T.ok(rows.mail.farolOff and rows.reps.farolOff and rows.combat.farolOff)
        -- os botões de sempre ficam escondidos na Central; o "Resumo agora" está em Geral > Mensagens no chat
        for _, button in ipairs(d.tools) do T.ok(not button:IsShown()) end
        T.has(H:text(d.toolNote), "Geral > Mensagens no chat"); T.eq(H:text(d.toolHint), "Clique numa ferramenta para abrir a seção.")
        -- passar o mouse explica a ferramenta no rodapé
        rows.notes._scripts.OnEnter(rows.notes); T.has(H:text(d.toolInfo), "Anotações:")
        rows.notes._scripts.OnLeave(rows.notes); T.has(H:text(d.toolInfo), "Passe o mouse numa ferramenta")
        -- clicar abre a seção (desligada abre a tela com o "Ligar")
        rows.timeline._scripts.OnClick(rows.timeline); T.eq(H.ns.Hub.Current(), "timeline")
        H.ns.Hub.Select("settings"); H:click(d.tabs.tools)
        rows.tasks._scripts.OnClick(rows.tasks); T.eq(H.ns.Hub.Current(), "tasks")
        -- ligar o registro tira o "apagado"
        H.ns.Timeline.SetEnabled(true); H.ns.Hub.Select("settings"); H:click(d.tabs.tools)
        T.ok(not rows.timeline.farolOff); T.has(H:text(rows.timeline.state), "dia")
        -- o menu de sempre (fora da Central) não muda
        for _, button in ipairs(W.controls.tools) do T.ok(button.desc ~= nil) end
        T.eq(W.controls.toolRows, nil)
        local E = Mock.new({ locale = "enUS" }); E:login({ hub = true, startPending = false })
        E:slash("hub"); E.ns.Hub.Select("settings"); E:click(E.env.FarolOptions.detailControls.tabs.tools)
        local ed = E.env.FarolOptions.detailControls
        T.eq(E:text(ed.toolRows.warnings.name), "Warnings history"); T.eq(E:text(ed.toolRows.mail.state), "off · click to turn on")
        T.eq(E:text(ed.pages.tools.farolPanels.tgrp2.sub), "goals and what you did")
    end },
    { "3.51 friendlier general tab: one subject per card, profile explained, what Auto picked, restore lines, one hint", function(T, Mock)
        local H = Mock.new({ locale = "ptBR" }); H:login({ hub = true, startPending = false })
        H:slash("central"); H.ns.Hub.Select("settings")
        local W = H.env.FarolOptions
        local d = W.detailControls
        H:click(d.tabs.general)
        local p = d.pages.general.farolPanels
        T.eq(H:text(p.ghub.title), "Central do Farol"); T.eq(H:text(p.chat.title), "Mensagens no chat")
        T.eq(H:text(p.lang.sub), "Auto = idioma do jogo (Português)")
        T.eq(p.shortcuts, nil, "the Shortcuts card is gone: Summary now lives in Chat messages")
        T.eq(H:text(d.summaryNow), "Resumo agora"); T.eq(H:text(d.summaryHint), "ouro, XP e saques desta sessão, no chat")
        -- perfil: dois botões e uma linha que diz o que muda
        T.ok(not d.profile:IsShown()); T.ok(not d.profileLabel:IsShown())
        T.eq(H:text(d.pflAccount), "Conta"); T.eq(H:text(d.pflChar), "Este personagem")
        T.eq(d.pflAccount.farolSkin, "primary"); T.eq(d.pflChar.farolSkin, "normal")
        T.eq(H:text(d.pflStatus), "as barras são iguais em todos os seus personagens")
        H:click(d.pflChar)
        T.eq(H.env.FarolCharDB.profile, "char"); T.eq(d.pflChar.farolSkin, "primary")
        T.eq(H:text(d.pflStatus), "só este personagem usa estas barras")
        H:click(d.pflAccount); T.eq(H.env.FarolCharDB.profile, "account")
        -- restaurar e apagar: uma linha do que cada botão faz
        T.eq(H:text(d.genDesc.reset), "volta a barra para o meio da tela")
        T.eq(H:text(d.genDesc.sessionReset), "recomeça o ouro e o XP por hora")
        T.has(H:text(d.genDesc.forget), "Central > Personagens"); T.ok(not d.forgetHint:IsShown())
        T.eq(d.forget.farolSkin, "danger")
        -- rodapé: dica e o que faz a opção sob o mouse
        T.eq(H:text(d.genHint), "Passe o mouse numa opção para ver o que ela faz.")
        d.colorblind._scripts.OnEnter(d.colorblind); T.has(H:text(d.genInfo), "azul e laranja")
        d.colorblind._scripts.OnLeave(d.colorblind); T.has(H:text(d.genInfo), "valem para todas as barras")
        d.forget._scripts.OnEnter(d.forget); T.has(H:text(d.genInfo), "outros personagens")
        -- idioma fixo continua mostrando o que o Auto escolheria; o menu de sempre não muda
        T.eq(d.langs.auto.farolSkin, "primary")
        local simple = W.controls
        T.eq(simple.pflAccount, nil); T.eq(simple.genHint, nil); T.ok(simple.profile ~= nil)
        local E = Mock.new({ locale = "enUS" }); E:login({ hub = true, startPending = false })
        E:slash("hub"); E.ns.Hub.Select("settings"); E:click(E.env.FarolOptions.detailControls.tabs.general)
        local ed = E.env.FarolOptions.detailControls
        T.eq(E:text(ed.pages.general.farolPanels.lang.sub), "Auto = game language (English)")
        T.eq(E:text(ed.pflStatus), "the bars are the same on all your characters"); T.eq(E:text(ed.pflChar), "This character")
    end },
}
