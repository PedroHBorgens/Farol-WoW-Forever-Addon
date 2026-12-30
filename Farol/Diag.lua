--[[
  Farol — Diagnóstico / Diagnostics (/farol diagnostico)

  Mostra no chat do próprio jogador como o jogo respondeu às leituras que já causaram erro no WoW Forever (reino
  vazio, sobrenome no 2º valor de UnitName, ouro 0 ao sair) e quantas vezes alguns eventos aconteceram nesta sessão
  (entrega de missão, janela de recompensa, missão aceita, mensagem de missão concluída, ouro). Só lê e mostra: nada
  é enviado, nada é pedido ao servidor. As contagens ficam só na memória; o único dado salvo é
  FarolCharDB.diag = { lz = o jogo informou 0 de ouro ao sair (proteção agiu), t = quando }, gravado pelo Core.
  É só um comando: não liga nada nem aparece na barra (regra 8).
  3.60: /farol diagnostico medir — mede por 60 s quanto a memória do Farol cresce (a soma das subidas a cada segundo;
  as quedas são o jogo limpando), com o que estava aberto (Central, tela, barras), e dá um resultado em palavras
  (leve / normal / pesado) com a causa mais provável. Só na memória; compara com a medição anterior da sessão.
]]

local _, ns = ...

local Diag = {}
ns.Diag = Diag

---------------------------------------------------------------------------
-- Textos / Strings
---------------------------------------------------------------------------

local STRINGS = {
    pt = {
        dg_title       = "%sDiagnóstico|r %s(só leitura: nada é enviado nem pedido ao servidor)|r",
        dg_char        = "Personagem: %s · reino do jogo: %s → salvo como %s",
        dg_char_none   = "Personagem: o jogo ainda não informou o nome (tente de novo em alguns segundos)",
        dg_name        = "Nome do jogo: %s + %s · nome usado: %s",
        dg_empty       = "\"\" (vazio)",
        dg_nothing     = "nada",
        dg_blocked     = "bloqueado",
        dg_money       = "Ouro agora: %s",
        dg_money_none  = "Ouro agora: -- (o jogo não informou)",
        dg_zero_held   = "Ouro 0 ignorado em telas de carregamento nesta sessão: %d",
        dg_fight       = "Golpes que o jogo informou nesta sessão: %d · no seu alvo %d · bloqueados %d · só o valor bloqueado %d",
        dg_logout_zero = "Último logout: o jogo informou ouro 0 → mantido o valor anterior %s(proteção ativa)|r",
        dg_logout_ok   = "Último logout: o ouro foi lido normalmente %s(ok)|r",
        dg_logout_none = "Último logout: ainda sem registro (saia do jogo ou use /reload uma vez)",
        dg_clock       = "Hora do servidor: %s · reset diário em %s · semanal em %s",
        dg_quests      = "Missões concluídas no jogo: %s %s(%s)|r · registradas pelo Farol: %d",
        dg_events      = "Eventos nesta sessão: entrega de missão %d · janela de recompensa %d · missão aceita %d · mensagem de missão concluída %d · ouro mudou %d",
        dg_turnin_ok   = "Entrega de missão: o jogo avisa normalmente %s(ok)|r",
        dg_turnin_chat = "%sAtenção:|r o jogo não avisou a entrega, mas mostrou a mensagem de missão concluída (serve de plano B).",
        dg_turnin_none = "%sAtenção:|r houve janela de recompensa, mas o jogo não avisou a entrega nem mostrou a mensagem de missão concluída.",
        dg_saved       = "Personagens salvos neste reino: %d · dados salvos: validados ao carregar",
        dg_hint        = "Dica: tire um print desta lista se for relatar um problema.",
        dg_memory      = "Memória do Farol: %s · módulos trabalhando agora: %d (os outros dormem até ter o que fazer)",
        help_diag      = "  /farol diagnostico [medir]   - mostra no chat como o jogo respondeu; medir = quanto o Farol pesa em 1 minuto (só leitura)",
        news_diag      = "novo comando /farol diagnostico: mostra no seu chat como o jogo respondeu (só leitura, nada é enviado)",
        news_measure   = "novo /farol diagnostico medir: mede por 1 minuto quanto o Farol pesa, com o que estava aberto, e diz se está leve, normal ou pesado (só leitura, nada é salvo)",
        dg_m_hint      = "Para medir quanto o Farol pesa por 1 minuto: /farol diagnostico medir",
        dg_m_start     = "%sMedindo o Farol por %d s|r: jogue normalmente (abra ou feche a Central para comparar). Para cancelar: /farol diagnostico medir parar",
        dg_m_busy      = "Já estou medindo: faltam %d s. Para cancelar: /farol diagnostico medir parar",
        dg_m_stop      = "Medição cancelada.",
        dg_m_idle      = "Nenhuma medição em andamento.",
        dg_m_none      = "Medição: o jogo não informou a memória do Farol, então não há resultado.",
        dg_m_result    = "%sResultado|r: o Farol criou ~%s por minuto de memória temporária · memória %s → %s (maior: %s)",
        dg_m_ctx       = "Durante a medição: %s · barras visíveis: %d · módulos trabalhando: até %d",
        dg_m_hub_off   = "Central fechada",
        dg_m_hub_on    = "%s aberta em %s (%d de %d s)",
        dg_m_modern    = "Central moderna",
        dg_m_classic   = "Central clássica",
        dg_m_light     = "%sLeve|r: o Farol quase não pesa.",
        dg_m_normal    = "%sNormal|r: consumo comum para um addon com barra e janelas.",
        dg_m_heavy     = "%sPesado|r: %s",
        dg_m_cause_hub = "a causa mais provável é a Central aberta (%s); meça de novo com ela fechada e compare.",
        dg_m_cause_mod = "%d módulos ficaram trabalhando; provavelmente uma leitura que não terminou (tente /reload).",
        dg_m_cause_bar = "a causa mais provável é a barra; menos itens ou menos barras ajudam.",
        dg_m_compare   = "Comparado com a medição anterior (%s): %s → %s por minuto",
        dg_m_note      = "É uma estimativa: o jogo informa a memória do addon, não o processamento.",
        dg_m_top       = "Quem mais criou memória (por minuto): %s",
        dg_m_awake     = "Módulos que ficaram trabalhando: %s",
    },
    en = {
        dg_memory      = "Farol memory: %s · modules working now: %d (the others sleep until there is work)",
        dg_title       = "%sDiagnostics|r %s(read-only: nothing is sent or requested from the server)|r",
        dg_char        = "Character: %s · game realm: %s → saved as %s",
        dg_char_none   = "Character: the game has not reported the name yet (try again in a few seconds)",
        dg_name        = "Name from the game: %s + %s · name used: %s",
        dg_empty       = "\"\" (empty)",
        dg_nothing     = "nothing",
        dg_blocked     = "blocked",
        dg_money       = "Gold now: %s",
        dg_money_none  = "Gold now: -- (not reported by the game)",
        dg_zero_held   = "Gold 0 ignored on loading screens this session: %d",
        dg_fight       = "Hits the game reported this session: %d · on your target %d · blocked %d · only the amount blocked %d",
        dg_logout_zero = "Last logout: the game reported 0 gold → the previous value was kept %s(protection active)|r",
        dg_logout_ok   = "Last logout: gold was read normally %s(ok)|r",
        dg_logout_none = "Last logout: nothing recorded yet (log out or use /reload once)",
        dg_clock       = "Server time: %s · daily reset in %s · weekly in %s",
        dg_quests      = "Completed quests in the game: %s %s(%s)|r · recorded by Farol: %d",
        dg_events      = "Events this session: quest turn-in %d · reward window %d · quest accepted %d · quest completed message %d · gold changed %d",
        dg_turnin_ok   = "Quest turn-in: the game reports it normally %s(ok)|r",
        dg_turnin_chat = "%sAttention:|r the game did not report the turn-in, but showed the quest completed message (works as plan B).",
        dg_turnin_none = "%sAttention:|r there was a reward window, but the game neither reported the turn-in nor showed the quest completed message.",
        dg_saved       = "Characters saved on this realm: %d · saved data: validated on load",
        dg_hint        = "Tip: take a screenshot of this list if you report a problem.",
        help_diag      = "  /farol diag [measure]   - shows in chat how the game answered; measure = how heavy Farol is over 1 minute (read-only)",
        news_diag      = "new command /farol diag: shows in your chat how the game answered (read-only, nothing is sent)",
        news_measure   = "new /farol diag measure: measures for 1 minute how heavy Farol is, with what was open, and says if it is light, normal or heavy (read-only, nothing is saved)",
        dg_m_hint      = "To measure how heavy Farol is over 1 minute: /farol diag measure",
        dg_m_start     = "%sMeasuring Farol for %d s|r: play normally (open or close the hub to compare). To cancel: /farol diag measure stop",
        dg_m_busy      = "Already measuring: %d s left. To cancel: /farol diag measure stop",
        dg_m_stop      = "Measurement cancelled.",
        dg_m_idle      = "No measurement running.",
        dg_m_none      = "Measurement: the game did not report Farol's memory, so there is no result.",
        dg_m_result    = "%sResult|r: Farol created ~%s per minute of temporary memory · memory %s → %s (highest: %s)",
        dg_m_ctx       = "During the measurement: %s · visible bars: %d · modules working: up to %d",
        dg_m_hub_off   = "hub closed",
        dg_m_hub_on    = "%s open on %s (%d of %d s)",
        dg_m_modern    = "Modern hub",
        dg_m_classic   = "Classic hub",
        dg_m_light     = "%sLight|r: Farol barely weighs anything.",
        dg_m_normal    = "%sNormal|r: usual for an add-on with a bar and windows.",
        dg_m_heavy     = "%sHeavy|r: %s",
        dg_m_cause_hub = "the most likely cause is the open hub (%s); measure again with it closed and compare.",
        dg_m_cause_mod = "%d modules kept working; probably a read that did not finish (try /reload).",
        dg_m_cause_bar = "the most likely cause is the bar; fewer items or fewer bars help.",
        dg_m_compare   = "Compared with the previous measurement (%s): %s → %s per minute",
        dg_m_note      = "This is an estimate: the game reports the add-on's memory, not its processing time.",
        dg_m_top       = "What created the most memory (per minute): %s",
        dg_m_awake     = "Modules that kept working: %s",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do
        ns.STRINGS[lang][key] = value
    end
end

local function T(key) return ns.T(key) end

---------------------------------------------------------------------------
-- Dados salvos: FarolCharDB.diag = { lz = boolean, t = número }
---------------------------------------------------------------------------

function Diag.Sanitize(saved)
    if type(saved) ~= "table" then return nil end
    local t = saved.t
    if type(t) ~= "number" or t ~= t or t < 0 or t > 4102444800 then return nil end -- também NaN/infinito
    if type(saved.lz) ~= "boolean" then return nil end
    return { lz = saved.lz, t = math.floor(t) }
end

---------------------------------------------------------------------------
-- Contagem de eventos (só na memória desta sessão)
---------------------------------------------------------------------------

local COUNTED = { "QUEST_TURNED_IN", "QUEST_COMPLETE", "QUEST_ACCEPTED", "PLAYER_MONEY", "CHAT_MSG_SYSTEM" }
local counts = {}
Diag.counts = counts
for _, event in ipairs(COUNTED) do counts[event] = 0 end
local CHAT_DONE = "CHAT_DONE" -- mensagem do sistema "<missão> concluída."
counts[CHAT_DONE] = 0

local events = CreateFrame("Frame")
for _, event in ipairs(COUNTED) do pcall(events.RegisterEvent, events, event) end
events:SetScript("OnEvent", function(_, event, arg1)
    if event == "CHAT_MSG_SYSTEM" then
        local ok, title = pcall(function() return ns.Completed and ns.Completed.MatchComplete(arg1) end)
        if not (ok and title) then return end
        event = CHAT_DONE
    end
    if counts[event] and counts[event] < 1000000 then counts[event] = counts[event] + 1 end
end)

---------------------------------------------------------------------------
-- Relatório
---------------------------------------------------------------------------

-- Valor cru vindo do jogo, mostrado com segurança: aspas, "|" escapado, no máximo 48 bytes.
local function Show(value)
    if ns.IsSecret(value) then return T("dg_blocked") end
    if value == nil then return T("dg_nothing") end
    if type(value) ~= "string" then return (string.gsub(string.sub(tostring(value), 1, 48), "|", "||")) end
    if value == "" then return T("dg_empty") end
    return "\"" .. string.gsub(string.sub(value, 1, 48), "|", "||") .. "\""
end

local function Line(fn)
    local ok, text = pcall(fn)
    if ok and type(text) == "string" then ns.Print(text) else ns.Print("--") end
end

-- Memória do Farol (3.52): só lê, quando o jogador pede o diagnóstico. Sem a leitura do jogo, mostra "--".
function Diag.Memory()
    if type(UpdateAddOnMemoryUsage) == "function" then pcall(UpdateAddOnMemoryUsage) end
    local reader = GetAddOnMemoryUsage or (C_AddOns and C_AddOns.GetAddOnMemoryUsage)
    if type(reader) ~= "function" then return nil end
    local ok, kb = pcall(reader, "Farol")
    kb = ok and tonumber(kb) or nil
    if not kb or kb ~= kb or kb < 0 or kb == math.huge then return nil end
    return kb
end

function Diag.FormatKB(kb)
    if type(kb) ~= "number" or kb ~= kb or kb < 0 or kb == math.huge then return "--" end
    return kb >= 1024 and string.format("%.1f MB", kb / 1024) or string.format("%d KB", math.floor(kb + 0.5))
end

function Diag.MemoryLine()
    local kb = Diag.Memory()
    return string.format(T("dg_memory"), kb and Diag.FormatKB(kb) or "--", ns.Ticking and ns.Ticking() or 0)
end

---------------------------------------------------------------------------
-- Medir por 1 minuto (3.60): só enquanto o jogador pediu; o relógio dorme no fim (ns.Wake/ns.Sleep).
---------------------------------------------------------------------------

Diag.MEASURE_SECONDS = 60
Diag.LIGHT, Diag.HEAVY = 400, 1500 -- KB por minuto: abaixo de LIGHT = leve; a partir de HEAVY = pesado
local measure -- medição em andamento (só na memória)
local meter = CreateFrame("Frame")

-- Quem criou a memória (3.60.2): durante a medição, cada função exportada dos módulos (ns.Quests.Read, ns.Hub...)
-- passa por um invólucro que anota quanto a memória do jogo cresceu enquanto ela rodava (collectgarbage("count"),
-- só a parte dela: o que as funções chamadas por ela criaram vai para elas). Só funções do próprio Farol; nada é
-- salvo; tudo volta ao original no fim (um invólucro que ficou guardado em algum lugar só repassa a chamada).
Diag.MODULES = { "Alarm", "Loot", "Warnings", "Appearance", "Order", "Tasks", "Notes", "Goals", "Farm", "Keep", "Shop", "Who", "Records", "Checklist", "Trades", "Spend", "Perf", "News", "Share", "Sheet", "ItemSheet",
    "Quests", "Hearth", "Runs", "Combat", "Completed", "Sources", "Timeline", "Where", "Reputation", "Mail", "Recipes",
    "Search", "Help", "Hub", "Start", "MyBar", "MyWarn", "BarClick", "MySet" }
Diag.SKIP_NS = { Wake = true, Sleep = true, Ticking = true, Print = true, T = true, TN = true, GetDB = true }
Diag.TOP = 5
local prof -- { on, totals = {nome = KB}, calls = {nome = n}, wrapped = { {tabela, chave, original, invólucro} } }
local depth, childKB = 0, {}

local function Count()
    local ok, kb = pcall(collectgarbage, "count")
    return ok and type(kb) == "number" and kb == kb and kb or 0
end

local function Done(name, before, ...)
    local p, d = prof, depth
    if d > 0 then
        local made = Count() - before
        if made < 0 then made = 0 end -- a coleta rodou no meio: conta o que der
        local own = made - (childKB[d] or 0)
        if own < 0 then own = 0 end
        depth = d - 1
        if depth > 0 then childKB[depth] = (childKB[depth] or 0) + made end
        if p and p.on then
            p.totals[name] = (p.totals[name] or 0) + own
            p.calls[name] = (p.calls[name] or 0) + 1
        end
    end
    return ...
end

local function Wrap(tbl, key, name)
    local original = rawget(tbl, key)
    if type(original) ~= "function" then return end
    local function wrapper(...)
        if not (prof and prof.on) then return original(...) end
        depth = depth + 1
        childKB[depth] = 0
        return Done(name, Count(), original(...))
    end
    rawset(tbl, key, wrapper)
    prof.wrapped[#prof.wrapped + 1] = { tbl, key, original, wrapper }
end

function Diag.ProfileStart()
    Diag.ProfileStop()
    prof = { on = true, totals = {}, calls = {}, wrapped = {} }
    depth = 0
    for _, mod in ipairs(Diag.MODULES) do
        local tbl = rawget(ns, mod)
        if type(tbl) == "table" and tbl ~= Diag then
            local keys = {}
            for key, value in pairs(tbl) do
                if type(key) == "string" and type(value) == "function" then keys[#keys + 1] = key end
            end
            for _, key in ipairs(keys) do Wrap(tbl, key, mod .. "." .. key) end
        end
    end
    local keys = {}
    for key, value in pairs(ns) do
        if type(key) == "string" and type(value) == "function" and not Diag.SKIP_NS[key] then keys[#keys + 1] = key end
    end
    for _, key in ipairs(keys) do Wrap(ns, key, key) end
end

-- Devolve as originais e a lista { {nome, KB, chamadas} } das que mais criaram memória (maior primeiro).
function Diag.ProfileStop()
    local p = prof
    prof, depth = nil, 0
    if not p then return nil end
    p.on = false
    for _, w in ipairs(p.wrapped) do
        if rawget(w[1], w[2]) == w[4] then rawset(w[1], w[2], w[3]) end
    end
    local list = {}
    for name, kb in pairs(p.totals) do
        if kb > 0 then list[#list + 1] = { name, kb, p.calls[name] or 0 } end
    end
    table.sort(list, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
    return list
end

-- A cada segundo do relógio da medição nada do Farol está rodando: zera a pilha (uma função que deu erro no meio
-- não deixa a contagem torta).
function Diag.ProfileReset() depth = 0 end

-- Quadros acordados (ns.Wake) pelo nome do módulo; o relógio da própria medição não conta.
local function AwakeNames(m)
    local list = ns.TickingNames and ns.TickingNames() or {}
    for _, name in ipairs(list) do
        if name ~= "Diag" then m.awake[name] = true end
    end
end

local function VisibleBars()
    local n = 0
    for _, bar in ipairs({ FarolFrame or false, FarolBar2 or false, FarolBar3 or false }) do
        local ok, shown = pcall(function() return bar and bar:IsShown() end)
        if ok and shown then n = n + 1 end
    end
    return n
end

local function HubState()
    local ok, page = pcall(function() return ns.Hub and ns.Hub.Current() end)
    if not ok or type(page) ~= "string" then return nil end
    return page
end

local function Sample(m)
    local page = HubState()
    if page then
        m.hubSec = m.hubSec + 1
        m.pages[page] = (m.pages[page] or 0) + 1
    end
    local ticking = ns.Ticking and ns.Ticking() or 0
    if measure == m and ticking > 0 then ticking = ticking - 1 end -- o relógio da própria medição não conta
    if ticking > m.maxTick then m.maxTick = ticking end
    if m.awake then AwakeNames(m) end
    m.secs = m.secs + 1
    local kb = Diag.Memory()
    if not kb then return end
    if m.last and kb > m.last then m.grow = m.grow + (kb - m.last) end
    if not m.first then m.first = kb end
    if kb > m.peak then m.peak = kb end
    m.last, m.valid = kb, m.valid + 1
end

-- Nome da tela da Central para o texto (o mesmo da barra lateral).
local function PageName(page)
    local ok, text = pcall(T, "hub_" .. page)
    return ok and type(text) == "string" and text ~= "hub_" .. page and text or page
end

function Diag.Finish()
    local m = measure
    measure = nil
    ns.Sleep(meter)
    local top5 = Diag.ProfileStop()
    if not m then return end
    local C = ns.C
    if m.valid < 10 or not m.first then ns.Print(T("dg_m_none")); return end
    local perMin = m.grow * 60 / math.max(1, m.secs)
    ns.Print(string.format(T("dg_m_result"), C.warn, Diag.FormatKB(perMin), Diag.FormatKB(m.first), Diag.FormatKB(m.last),
        Diag.FormatKB(m.peak)))
    local top, topSec = nil, -1
    for page, sec in pairs(m.pages) do
        if sec > topSec or (sec == topSec and page < top) then top, topSec = page, sec end
    end
    local db = ns.GetDB and ns.GetDB()
    local hubText = T("dg_m_hub_off")
    local hubOpen = top and m.hubSec * 2 >= m.secs
    if top then
        local kind = T(db and db.hubNew and "dg_m_modern" or "dg_m_classic")
        hubText = string.format(T("dg_m_hub_on"), kind, PageName(top), m.hubSec, m.secs)
    end
    ns.Print(string.format(T("dg_m_ctx"), hubText, VisibleBars(), m.maxTick))
    local verdict
    if perMin < Diag.LIGHT then
        verdict = string.format(T("dg_m_light"), C.good)
    elseif perMin < Diag.HEAVY then
        verdict = string.format(T("dg_m_normal"), C.good)
    else
        local cause
        if hubOpen then cause = string.format(T("dg_m_cause_hub"), PageName(top))
        elseif m.maxTick >= 3 then cause = string.format(T("dg_m_cause_mod"), m.maxTick)
        else cause = T("dg_m_cause_bar") end
        verdict = string.format(T("dg_m_heavy"), C.bad, cause)
    end
    ns.Print(verdict)
    if top5 and #top5 > 0 then
        local parts = {}
        for i = 1, math.min(Diag.TOP, #top5) do
            local e = top5[i]
            parts[#parts + 1] = string.format("%s %s (%dx)", e[1], Diag.FormatKB(e[2] * 60 / math.max(1, m.secs)), e[3])
        end
        ns.Print(string.format(T("dg_m_top"), table.concat(parts, " · ")))
    end
    local names = {}
    for name in pairs(m.awake or {}) do names[#names + 1] = name end
    table.sort(names)
    if #names > 0 then ns.Print(string.format(T("dg_m_awake"), table.concat(names, ", "))) end
    local prev = Diag.lastMeasure
    if prev then
        ns.Print(string.format(T("dg_m_compare"), prev.ctx, Diag.FormatKB(prev.perMin), Diag.FormatKB(perMin)))
    end
    Diag.lastMeasure = { perMin = perMin, ctx = hubText }
    ns.Print(C.dim .. T("dg_m_note") .. "|r")
end

local function Tick(_, elapsed)
    local m = measure
    if not m then ns.Sleep(meter); return end
    if type(elapsed) ~= "number" or elapsed ~= elapsed or elapsed < 0 or elapsed > 10 then elapsed = 0 end
    Diag.ProfileReset()
    m.acc = m.acc + elapsed
    while m.acc >= 1 and measure do
        m.acc = m.acc - 1
        Sample(m)
        if m.secs >= Diag.MEASURE_SECONDS then Diag.Finish() end
    end
end

function Diag.Measure(word)
    word = string.lower(word or "")
    if word == "parar" or word == "stop" or word == "cancelar" or word == "cancel" then
        if measure then measure = nil; ns.Sleep(meter); Diag.ProfileStop(); ns.Print(T("dg_m_stop")) else ns.Print(T("dg_m_idle")) end
        return
    end
    if measure then ns.Print(string.format(T("dg_m_busy"), Diag.MEASURE_SECONDS - measure.secs)); return end
    if not Diag.Memory() then ns.Print(T("dg_m_none")); return end
    measure = { acc = 0, secs = 0, valid = 0, grow = 0, peak = 0, hubSec = 0, pages = {}, maxTick = 0, awake = {} }
    ns.Wake(meter, Tick, "Diag")
    Sample(measure) -- leitura do começo (o ponto de partida; os 60 s contam depois dela)
    measure.secs, measure.hubSec, measure.pages, measure.maxTick = 0, 0, {}, 0
    Diag.ProfileStart()
    ns.Print(string.format(T("dg_m_start"), ns.C.warn, Diag.MEASURE_SECONDS))
end

function Diag.Measuring() return measure ~= nil end

-- /farol diagnostico [medir [parar]]
function Diag.Command(rest)
    local word, arg = string.match(rest or "", "^%s*(%S*)%s*(%S*)")
    word = string.lower(word or "")
    if word == "medir" or word == "measure" or word == "medicao" or word == "medição" then
        Diag.Measure(arg)
    else
        Diag.Report()
    end
end

function Diag.Report()
    local C = ns.C
    ns.Print(string.format(T("dg_title"), C.warn, C.dim))
    local name, realm = ns.CurrentCharacter()
    Line(function()
        if not name then return T("dg_char_none") end
        local _, _, _, _, rawRealm = ns.ReadIdentity()
        return string.format(T("dg_char"), name, Show(rawRealm), ns.RealmLabel(realm))
    end)
    Line(function()
        local _, first, second = ns.ReadIdentity()
        return string.format(T("dg_name"), Show(first), Show(second), name and Show(name) or "--")
    end)
    Line(function()
        local money = ns.Money()
        if not money then return T("dg_money_none") end
        return string.format(T("dg_money"), ns.FormatMoney(money))
    end)
    Line(function() return string.format(T("dg_zero_held"), ns.ZeroHeld()) end)
    Line(function()
        local last = type(FarolCharDB) == "table" and FarolCharDB.diag
        if type(last) ~= "table" then return T("dg_logout_none") end
        return last.lz and string.format(T("dg_logout_zero"), C.good) or string.format(T("dg_logout_ok"), C.good)
    end)
    Line(function()
        local hour, minute = ns.GetServerClock()
        local daily, weekly = ns.GetResetTimes()
        return string.format(T("dg_clock"), hour and string.format("%02d:%02d", hour, minute) or "--",
            daily and ns.FormatCountdown(daily) or "--", weekly and ns.FormatCountdown(weekly) or "--")
    end)
    Line(function()
        local total, source = ns.Completed.ReadTotal()
        local own = 0
        local data = name and FarolDB and type(FarolDB.completed) == "table" and FarolDB.completed[realm]
        data = type(data) == "table" and data[name]
        if type(data) == "table" and type(data.list) == "table" then own = #data.list end
        return string.format(T("dg_quests"), total and tostring(total) or "--", C.dim, tostring(source or "--"), own)
    end)
    Line(function()
        return string.format(T("dg_events"), counts.QUEST_TURNED_IN, counts.QUEST_COMPLETE, counts.QUEST_ACCEPTED,
            counts[CHAT_DONE], counts.PLAYER_MONEY)
    end)
    if counts.QUEST_TURNED_IN > 0 then
        Line(function() return string.format(T("dg_turnin_ok"), C.good) end)
    elseif counts.QUEST_COMPLETE > 0 then
        Line(function()
            return string.format(T(counts[CHAT_DONE] > 0 and "dg_turnin_chat" or "dg_turnin_none"), C.warn)
        end)
    end
    if ns.Sources then Line(ns.Sources.DiagLine) end
    if ns.Combat and ns.Combat.Enabled() then -- 3.80.2: por que uma luta fica sem contagem de golpes
        Line(function()
            local c = ns.Combat.seen
            return string.format(T("dg_fight"), c.all, c.target, c.secret, c.amount)
        end)
    end
    if ns.Combat then Line(ns.Combat.DiagLine) end
    Line(Diag.MemoryLine)
    Line(function()
        local list = ns.RealmCharacters()
        return string.format(T("dg_saved"), list and #list or 0)
    end)
    ns.Print(C.dim .. T("dg_hint") .. "|r")
    ns.Print(C.dim .. T("dg_m_hint") .. "|r")
end
