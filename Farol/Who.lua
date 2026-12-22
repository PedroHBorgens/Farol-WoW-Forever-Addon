-- Farol - Quem jogar agora (3.63): diz qual dos seus outros personagens tem mais coisa esperando e por quê —
-- correio com itens/ouro perto de vencer (com o registro do Correio), descanso cheio (estimado), um plano de
-- "Fabricar" que já tem todos os materiais e quem sabe fazer (com o registro de Receitas) e personagem parado há
-- semanas. Só lê o que o Farol já anotou; nada novo é salvo além da opção db.whoCard (desligada, regra 8).
-- Farol - Who to play next (3.63): which of your other characters has the most waiting, and why. Read only.
local _, ns = ...

local Who = {}
ns.Who = Who

local STRINGS = {
    pt = {
        who_title      = "Quem jogar agora",
        who_sub        = "%d esperando",          who_sub_1 = "%d esperando",
        who_lv         = "nível %d",
        who_mail       = "correio vence %s",
        who_craft      = "pode fabricar %s",
        who_full       = "descanso cheio (150%%)",
        who_rest       = "descanso %d%%",
        who_stale      = "sem jogar há %d dias",  who_stale_1 = "sem jogar há %d dia",
        who_more       = "+%d",
        who_empty      = "Nada esperando nos outros personagens.",
        who_alone      = "Entre com outros personagens para compará-los.",
        who_hint       = "Ligue o Correio e as Receitas para ver mais motivos.",
        who_chat_head  = "Quem jogar agora (o que espera cada personagem):",
        who_on         = "\"Quem jogar agora\" ligado: cartão na Início da Central (/farol quem).",
        who_off        = "\"Quem jogar agora\" desligado (o cartão sai da Início).",
        who_usage      = "uso: /farol quem [ligar||desligar]",
        help_who       = "  /farol quem           - qual personagem tem mais coisa esperando: correio, descanso, fabricar",
        news_who       = "Quem jogar agora: cartão na Início da Central que mostra qual dos seus personagens tem mais coisa esperando (correio vencendo, descanso cheio, algo pronto para fabricar) — desligado (ligue em /farol quem ligar)",
        st_who         = "Quem jogar agora",      st_who_d = "personagem com algo esperando",
    },
    en = {
        who_title      = "Who to play next",
        who_sub        = "%d waiting",            who_sub_1 = "%d waiting",
        who_lv         = "level %d",
        who_mail       = "mail expires %s",
        who_craft      = "can craft %s",
        who_full       = "fully rested (150%%)",
        who_rest       = "rested %d%%",
        who_stale      = "not played for %d days", who_stale_1 = "not played for %d day",
        who_more       = "+%d",
        who_empty      = "Nothing waiting on your other characters.",
        who_alone      = "Log in with other characters to compare them.",
        who_hint       = "Turn on Mail and Recipes to see more reasons.",
        who_chat_head  = "Who to play next (what waits on each character):",
        who_on         = "\"Who to play next\" on: a card on the hub's Home (/farol who).",
        who_off        = "\"Who to play next\" off (the card leaves Home).",
        who_usage      = "usage: /farol who [on||off]",
        help_who       = "  /farol who            - which character has the most waiting: mail, rest, crafting",
        news_who       = "Who to play next: a card on the hub's Home showing which of your characters has the most waiting (mail about to expire, full rest, something ready to craft) — off (turn it on with /farol who on)",
        st_who         = "Who to play next",      st_who_d = "a character with something waiting",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function TN(key, n) return string.format(ns.TN and ns.TN(key, n) or T(key), n) end
local function Print(msg) ns.Print(msg) end
local function DB() return ns.GetDB and ns.GetDB() end

local TTL = 30                 -- s: a Início pede 1x/s; a conta é refeita no máximo a cada 30 s (ou com Who.Touch)
local SOON = 3 * 86400         -- correio: "vence logo" (mesmo limite do aviso do Correio)
local NEAR = 7 * 86400         -- correio: "vencendo"
local STALE = 14 * 86400       -- personagem parado há 2 semanas
local CHAT_MAX = 20
-- Peso de cada motivo (o que se perde primeiro vale mais): correio que some > fabricar pronto > descanso > parado.
local SCORE = { mailSoon = 50, mailNear = 20, craft = 30, full = 25, rest = 15, tasks = 10, train = 10, stale = 5 }

local function Clock()
    local ok, t = pcall(Who.clock or time)
    return ok and type(t) == "number" and t == t and t or 0
end
local function Num(v, lo, hi)
    if type(v) ~= "number" or v ~= v or v < lo or v > hi then return nil end
    return v
end
local function On(mod)
    local m = ns[mod]
    if not (m and m.Enabled) then return false end
    local ok, on = pcall(m.Enabled)
    return ok and on == true
end

function Who.Enabled()
    local db = DB()
    return db ~= nil and db.whoCard == true
end

---------------------------------------------------------------------------
-- A conta (guardada: tabela compartilhada, quem recebe só lê)
---------------------------------------------------------------------------

local cache -- { list, at, mail, rec }
function Who.Touch() cache = nil end

local function Add(map, name, score, text)
    local e = map[name]
    if not e then return end
    e.score = e.score + score
    e.reasons[#e.reasons + 1] = { s = score, text = text }
end

local function Build(now)
    local out, map = { known = 0 }, {}
    local ok, chars = pcall(ns.CharDetails or function() return nil end)
    if not ok or type(chars) ~= "table" then return out end
    for _, c in ipairs(chars) do
        if type(c) == "table" and type(c.name) == "string" then
            out.known = out.known + 1
            if not c.current then
                local e = { name = c.name, level = Num(c.level, 1, 1000), score = 0, reasons = {} }
                map[c.name] = e
                -- descanso (estimado pelo Farol para quem está deslogado)
                local pct = Num(c.pct, 0, 1000)
                if c.full == true then Add(map, c.name, SCORE.full, string.format(T("who_full")))
                elseif pct and pct >= 100 then Add(map, c.name, SCORE.rest, string.format(T("who_rest"), math.floor(pct))) end
                -- parado há semanas
                local t = Num(c.t, 1, 4e9)
                if t and now - t >= STALE then
                    local days = math.floor((now - t) / 86400)
                    Add(map, c.name, SCORE.stale, TN("who_stale", days))
                end
            end
        end
    end
    -- correio: a carta que vence primeiro de cada personagem (só com o registro do Correio)
    if On("Mail") and ns.Mail.Letters then
        local okL, letters = pcall(ns.Mail.Letters, "all")
        local seen = {}
        if okL and type(letters) == "table" then
            for _, r in ipairs(letters) do -- já vem da que vence primeiro para a última
                local x = type(r) == "table" and type(r.letter) == "table" and Num(r.letter.x, 0, 4e9)
                local left = x and x - now
                if left and left > 0 and left < NEAR and map[r.who] and not seen[r.who] then
                    seen[r.who] = true
                    local okE, when = pcall(ns.Mail.Expiry, x, true)
                    when = okE and type(when) == "string" and when or ""
                    Add(map, r.who, left < SOON and SCORE.mailSoon or SCORE.mailNear, string.format(T("who_mail"), when))
                end
            end
        end
    end
    -- fabricar: plano com todos os materiais na conta e quem sabe fazer (só com o registro de Receitas)
    if On("Recipes") and ns.Recipes.ReadyPlans then
        local okP, plans = pcall(ns.Recipes.ReadyPlans)
        if okP and type(plans) == "table" then
            for _, p in ipairs(plans) do
                if type(p) == "table" and type(p.who) == "table" and type(p.name) == "string" then
                    for _, name in ipairs(p.who) do Add(map, name, SCORE.craft, string.format(T("who_craft"), p.name)) end
                end
            end
        end
    end
    -- tarefas semanais que faltam (só com o checklist da semana, 3.65)
    if On("Checklist") and ns.Checklist.Others then
        local okC, _, weekly = pcall(ns.Checklist.Others)
        if okC and type(weekly) == "table" then
            for name, n in pairs(weekly) do
                if map[name] and type(n) == "number" and n >= 1 and n <= 10 then
                    Add(map, name, SCORE.tasks, TN("cl_who", n))
                end
            end
        end
    end
    -- profissões que chegaram ao limite do grau (só com Profissões da conta, 3.66)
    if On("Trades") and ns.Trades.TrainList then
        local okT, train = pcall(ns.Trades.TrainList)
        if okT and type(train) == "table" then
            for name, list in pairs(train) do
                if map[name] and type(list) == "table" and type(list[1]) == "string" then
                    table.sort(list)
                    Add(map, name, SCORE.train, string.format(T("tr_who"), table.concat(list, ", ")))
                end
            end
        end
    end
    for _, e in pairs(map) do
        if #e.reasons > 0 then
            table.sort(e.reasons, function(a, b)
                if a.s ~= b.s then return a.s > b.s end
                return a.text < b.text
            end)
            out[#out + 1] = e
        end
    end
    table.sort(out, function(a, b)
        if a.score ~= b.score then return a.score > b.score end
        return a.name < b.name
    end)
    return out
end

-- { {name, level, score, reasons = { {s, text} }} } da maior pontuação para a menor; .known = personagens anotados.
function Who.List()
    local now = Clock()
    local mail, rec, tasks, trades = On("Mail"), On("Recipes"), On("Checklist"), On("Trades")
    local c = cache
    if c and c.mail == mail and c.rec == rec and c.tasks == tasks and c.trades == trades and now >= c.at and now - c.at < TTL then return c.list end
    local list = Build(now)
    cache = { list = list, at = now, mail = mail, rec = rec, tasks = tasks, trades = trades }
    return list
end

local function Hint()
    if On("Mail") and On("Recipes") then return nil end
    return T("who_hint")
end

-- Linhas do cartão da Início: nome + nível numa linha e o motivo principal embaixo (fonte pequena).
-- maxChars = quantos personagens cabem (3 no cartão de 6 linhas, 2 no de 4). Devolve as linhas e quantos esperam.
function Who.Rows(maxChars)
    maxChars = maxChars or 3
    local list = Who.List()
    local rows = {}
    if #list == 0 then
        rows[1] = { ns.C.dim .. ((list.known or 0) <= 1 and T("who_alone") or T("who_empty")) .. "|r", "", small = true, fit = true }
        local hint = Hint()
        if hint then rows[2] = { ns.C.dim .. hint .. "|r", "", small = true, fit = true } end
        return rows, 0
    end
    for i = 1, math.min(maxChars, #list) do
        local e = list[i]
        rows[#rows + 1] = { e.name, e.level and string.format(T("who_lv"), e.level) or "", name = true }
        local text = e.reasons[1].text
        if #e.reasons > 1 then text = text .. " " .. string.format(T("who_more"), #e.reasons - 1) end
        rows[#rows + 1] = { ns.C.dim .. text .. "|r", "", small = true, fit = true }
    end
    return rows, #list
end

---------------------------------------------------------------------------
-- Ligar, desligar e o comando
---------------------------------------------------------------------------

function Who.SetEnabled(value)
    local db = DB()
    if not db then return end
    db.whoCard = value == true
    Print(db.whoCard and T("who_on") or T("who_off"))
    if ns.RefreshOptions then pcall(ns.RefreshOptions) end
    if ns.Hub and ns.Hub.Refresh then pcall(ns.Hub.Refresh) end
end

function Who.Command(rest)
    local arg = string.lower(string.match(rest or "", "^%s*(%S*)") or "")
    if arg == "ligar" or arg == "on" then return Who.SetEnabled(true) end
    if arg == "desligar" or arg == "off" then return Who.SetEnabled(false) end
    if arg ~= "" then return Print(T("who_usage")) end
    local list = Who.List()
    if #list == 0 then
        Print((list.known or 0) <= 1 and T("who_alone") or T("who_empty"))
    else
        Print(T("who_chat_head"))
        for i = 1, math.min(CHAT_MAX, #list) do
            local e = list[i]
            local parts = {}
            for k, r in ipairs(e.reasons) do parts[k] = r.text end
            local head = e.level and (e.name .. " (" .. string.format(T("who_lv"), e.level) .. ")") or e.name
            Print("  " .. head .. ": " .. table.concat(parts, " · "))
        end
    end
    local hint = Hint()
    if hint then Print(hint) end
end
