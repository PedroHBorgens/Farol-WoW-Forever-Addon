-- Farol - Profissões da conta (3.66): as profissões de todos os seus personagens numa tabela — nível, limite do
-- treinamento, "treinar" quando chegou ao limite do grau — e metas de profissão (até 5) com ritmo e tempo estimado.
-- Com a opção db.tradeLog ligada (desligada, regra 8), o Farol anota as profissões do personagem atual ao entrar,
-- quando o nível muda e ao sair. Só leitura: nunca abre a janela da profissão, nunca fabrica, nada é enviado.
-- Farol - Account professions (3.66): every character's professions in one table, plus up to 5 profession goals.
--
-- FarolDB.profChars[reino][nome] = { t = quando foi anotado, p = { {n = nome ≤ 40, s = nível, m = limite} } }
-- (20 reinos × 60 nomes, 6 profissões por personagem) e FarolDB.profGoals = { {r, c, n ≤ 40, g = alvo, s = nível ao
-- criar, p = segundos jogados com o personagem desde então} } (máx. 5, sem personagem+profissão repetido).
local _, ns = ...

local Trades = {}
ns.Trades = Trades

local STRINGS = {
    pt = {
        tr_title       = "Profissões da conta",
        tr_sub         = "as profissões de todos os seus personagens",
        tr_col_char    = "PERSONAGEM",
        tr_col_prof    = "PROFISSÃO",
        tr_col_level   = "NÍVEL",
        tr_col_state   = "SITUAÇÃO",
        tr_col_goal    = "META",
        tr_you         = "você",
        tr_train       = "treinar",
        tr_final       = "no máximo",
        tr_left        = "faltam %d",
        tr_left_1      = "falta %d",
        tr_goal_to     = "até %d",
        tr_no_goal     = "—",
        tr_seen        = "anotado %s",
        tr_none_char   = "sem profissões",
        tr_empty       = "Nenhuma profissão anotada ainda. Entre com cada personagem com a função ligada.",
        tr_foot        = "Clique numa linha: meta até o próximo limite (clique de novo tira). Cada personagem aparece depois de entrar com a função ligada.",
        tr_row_tip     = "Clique: meta até %d",
        tr_row_untip   = "Clique: tirar a meta (até %d)",
        tr_row_max     = "Já está no máximo: sem meta.",
        tr_row_train   = "Chegou ao limite do grau: procure um instrutor para continuar.",
        tr_more        = "personagens %d–%d de %d",
        tr_off_title   = "Profissões da conta desligado",
        tr_off_text    = "Ligue a função e entre uma vez com cada personagem: a tabela mostra as profissões de todos,\no nível de cada uma e quem precisa treinar. Você também pode criar metas de profissão.",
        tr_turn_on     = "Ligar profissões da conta",
        tr_clear       = "Limpar anotações",
        tr_clear_ask   = "Apagar %d personagens?", tr_clear_ask_1 = "Apagar %d personagem?",
        tr_cleared     = "Profissões da conta: anotações e metas apagadas.",
        tr_on          = "Profissões da conta ligado: entre com cada personagem uma vez para ele aparecer (/farol profissoes).",
        tr_off         = "Profissões da conta desligado (as anotações continuam até você limpar).",
        tr_usage       = "uso: /farol profissoes [ligar||desligar||limpar||meta <profissão> [nível]||tirar <n>]",
        tr_off_hint    = "Profissões da conta está desligado: /farol profissoes ligar",
        tr_chat_head   = "Profissões da conta:",
        tr_chat_line   = "  %s: %s",
        tr_chat_none   = "Profissões da conta: nada anotado ainda.",
        tr_chat_goals  = "Metas de profissão:",
        tr_chat_goal   = "  %d. %s",
        tr_goal_set    = "Meta de profissão: %s",
        tr_goal_gone   = "Meta de profissão tirada: %s",
        tr_goal_full   = "Já há 5 metas de profissão: tire uma antes (/farol profissoes tirar <n>).",
        tr_goal_bad    = "Profissão não encontrada neste personagem: %s",
        tr_goal_none   = "Não há meta de profissão número %s.",
        tr_goal_max    = "%s já está no máximo.",
        tr_goal_label  = "%s (%s)",
        tr_goal_text   = "%s de %s: %d/%d",
        tr_goal_rate   = " · %d por hora · ~%s",
        tr_goal_done   = "alcançada",
        tr_who         = "treinar %s",
        tr_missing     = "%d para treinar", tr_missing_1 = "%d para treinar",
        hub_trades     = "Profissões da conta",
        hub_st_trades  = "%d personagens", hub_st_trades_1 = "%d personagem",
        hub_forget_profs = "%d profissões",  hub_forget_profs_1 = "%d profissão",
        hub_goal_prof  = "%s · %s",
        tool_hub_trades_desc = "As profissões de todos os seus personagens numa tabela, quem precisa treinar e metas de profissão.",
        help_trades    = "  /farol profissoes     - profissões da conta: todos os personagens, quem treinar e metas (ligar/desligar/limpar/meta/tirar)",
        news_trades    = "Profissões da conta: as profissões de todos os seus personagens numa tabela, quem precisa treinar e metas de profissão com ritmo, na Central e no /farol profissoes — desligado (ligue em Central › Profissões da conta)",
        st_trades      = "Profissões da conta", st_trades_d = "todos os personagens e metas",
    },
    en = {
        tr_title       = "Account professions",
        tr_sub         = "the professions of all your characters",
        tr_col_char    = "CHARACTER",
        tr_col_prof    = "PROFESSION",
        tr_col_level   = "LEVEL",
        tr_col_state   = "STATUS",
        tr_col_goal    = "GOAL",
        tr_you         = "you",
        tr_train       = "train",
        tr_final       = "maxed",
        tr_left        = "%d to go",
        tr_left_1      = "%d to go",
        tr_goal_to     = "to %d",
        tr_no_goal     = "—",
        tr_seen        = "noted %s",
        tr_none_char   = "no professions",
        tr_empty       = "No professions noted yet. Log in with each character with the feature on.",
        tr_foot        = "Click a row: goal up to the next limit (click again to remove it). Each character shows up after you log in with the feature on.",
        tr_row_tip     = "Click: goal up to %d",
        tr_row_untip   = "Click: remove the goal (to %d)",
        tr_row_max     = "Already maxed: no goal.",
        tr_row_train   = "Reached the rank limit: visit a trainer to keep going.",
        tr_more        = "characters %d–%d of %d",
        tr_off_title   = "Account professions is off",
        tr_off_text    = "Turn it on and log in once with each character: the table shows everyone's professions,\nthe level of each one and who needs to train. You can also create profession goals.",
        tr_turn_on     = "Turn account professions on",
        tr_clear       = "Clear notes",
        tr_clear_ask   = "Delete %d characters?", tr_clear_ask_1 = "Delete %d character?",
        tr_cleared     = "Account professions: notes and goals deleted.",
        tr_on          = "Account professions on: log in once with each character for it to show up (/farol profissoes).",
        tr_off         = "Account professions off (the notes stay until you clear them).",
        tr_usage       = "usage: /farol professions [on||off||clear||goal <profession> [level]||remove <n>]",
        tr_off_hint    = "Account professions is off: /farol professions on",
        tr_chat_head   = "Account professions:",
        tr_chat_line   = "  %s: %s",
        tr_chat_none   = "Account professions: nothing noted yet.",
        tr_chat_goals  = "Profession goals:",
        tr_chat_goal   = "  %d. %s",
        tr_goal_set    = "Profession goal: %s",
        tr_goal_gone   = "Profession goal removed: %s",
        tr_goal_full   = "There are already 5 profession goals: remove one first (/farol professions remove <n>).",
        tr_goal_bad    = "Profession not found on this character: %s",
        tr_goal_none   = "There is no profession goal number %s.",
        tr_goal_max    = "%s is already maxed.",
        tr_goal_label  = "%s (%s)",
        tr_goal_text   = "%s of %s: %d/%d",
        tr_goal_rate   = " · %d per hour · ~%s",
        tr_goal_done   = "reached",
        tr_who         = "train %s",
        tr_missing     = "%d to train", tr_missing_1 = "%d to train",
        hub_trades     = "Account professions",
        hub_st_trades  = "%d characters", hub_st_trades_1 = "%d character",
        hub_forget_profs = "%d professions", hub_forget_profs_1 = "%d profession",
        hub_goal_prof  = "%s · %s",
        tool_hub_trades_desc = "The professions of all your characters in one table, who needs to train and profession goals.",
        help_trades    = "  /farol professions    - account professions: every character, who to train and goals (on/off/clear/goal/remove)",
        news_trades    = "Account professions: the professions of all your characters in one table, who needs to train and profession goals with a pace, in the hub and with /farol professions — off (turn it on in Hub › Account professions)",
        st_trades      = "Account professions", st_trades_d = "every character and goals",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function TN(key, n) return string.format(ns.TN and ns.TN(key, n) or T(key), n) end
local function Print(msg) ns.Print(msg) end
local function DB() return ns.GetDB and ns.GetDB() end

local MAX_REALMS, MAX_NAMES, MAX_PROFS, MAX_GOALS = 20, 60, 6, 5
local NAME_MAX = 40
local TTL = 30          -- s: a tabela é refeita no máximo a cada 30 s (ou com Trades.Touch)
local GAP_MAX = 1800    -- s: no máximo isto entre duas amostras conta como tempo jogado (meta de profissão)
local RANKS = { 75, 150, 225, 300, 375 }
local CHAT_MAX = 20

local function Int(v, lo, hi)
    if type(v) ~= "number" or v ~= v or v ~= math.floor(v) or v < lo or v > hi then return nil end
    return v
end
local function Clock()
    local ok, t = pcall(Trades.clock or time)
    if ok and type(t) == "number" and t == t and t > 0 and t < 4102444800 then return math.floor(t) end
    return nil
end
local function Now() -- relógio da sessão (tempo jogado), em pcall
    local ok, t = pcall(Trades.gameClock or GetTime)
    if ok and type(t) == "number" and t == t and t >= 0 and t < 1e10 then return t end
    return nil
end
local function Final() return Int(ns.PROF_FINAL, 1, 1000) or 300 end

local function CleanName(text)
    if type(text) ~= "string" then return nil end
    text = string.sub(text, 1, 1024)
    text = string.gsub(text, "[%c|]", "")
    text = ns.Trim and ns.Trim(text) or text
    if text == "" then return nil end
    if #text > NAME_MAX then text = string.sub(text, 1, NAME_MAX) end
    return text
end
Trades.CleanName = CleanName

function Trades.Enabled()
    local db = DB()
    return db ~= nil and db.tradeLog == true
end

---------------------------------------------------------------------------
-- Dados salvos (da conta: todos os personagens)
---------------------------------------------------------------------------

local function CleanProf(e)
    if type(e) ~= "table" then return nil end
    local n, s, m = CleanName(e.n), Int(e.s, 0, 1000), Int(e.m, 1, 1000)
    if not (n and s and m) then return nil end
    return { n = n, s = math.min(s, m), m = m }
end

local function CleanChar(info)
    if type(info) ~= "table" then return nil end
    local t = Int(info.t, 1, 4102444800)
    if not t then return nil end
    local list, seen = {}, {}
    if type(info.p) == "table" then
        for i = 1, MAX_PROFS do -- índice fixo: arquivo adulterado enorme não pesa
            local p = CleanProf(info.p[i])
            if p and not seen[p.n] then seen[p.n] = true; list[#list + 1] = p end
        end
    end
    return { t = t, p = list }
end

function Trades.Sanitize(saved)
    local clean = {}
    if type(saved) ~= "table" then return clean end
    local realms = 0
    for realm, chars in pairs(saved) do
        realms = realms + 1
        if realms > MAX_REALMS * 4 then break end
        if ns.ValidName(realm) and type(chars) == "table" then
            local list, count, seen = {}, 0, 0
            for name, info in pairs(chars) do
                seen = seen + 1
                if seen > MAX_NAMES * 4 then break end
                local entry = ns.ValidName(name) and CleanChar(info)
                if entry then list[name] = entry; count = count + 1 end
            end
            if count > 0 then clean[realm] = ns.KeepRecent(list, MAX_NAMES, function(c) return c.t end) end
        end
    end
    return ns.KeepRecent(clean, MAX_REALMS, function(chars)
        local latest = 0
        for _, info in pairs(chars) do latest = math.max(latest, info.t) end
        return latest
    end)
end

local function CleanGoal(e)
    if type(e) ~= "table" then return nil end
    local r, c, n = e.r, e.c, CleanName(e.n)
    local g, s = Int(e.g, 1, 1000), Int(e.s, 0, 1000)
    local p = Int(e.p, 0, 1e8) or 0
    if not (ns.ValidName(r) and ns.ValidName(c) and n and g and s) or s > g then return nil end
    return { r = r, c = c, n = n, g = g, s = s, p = p }
end

function Trades.SanitizeGoals(saved)
    local out, seen = {}, {}
    if type(saved) ~= "table" then return out end
    for i = 1, MAX_GOALS do
        local goal = CleanGoal(saved[i])
        local key = goal and (goal.r .. "\1" .. goal.c .. "\1" .. string.lower(goal.n))
        if goal and not seen[key] then seen[key] = true; out[#out + 1] = goal end
    end
    return out
end

local function Chars()
    local db = DB()
    if not db then return {} end
    if type(rawget(db, "profChars")) ~= "table" then rawset(db, "profChars", {}) end
    return rawget(db, "profChars")
end

local function Goals()
    local db = DB()
    if not db then return {} end
    if type(rawget(db, "profGoals")) ~= "table" then rawset(db, "profGoals", {}) end
    return rawget(db, "profGoals")
end

local function Me()
    if not ns.CurrentCharacter then return nil end
    local ok, name, realm = pcall(ns.CurrentCharacter)
    if ok and ns.ValidName(name) and ns.ValidName(realm) then return name, realm end
    return nil
end

-- Profissões do personagem atual, do jogo (lista compartilhada do Core: copiada aqui).
local function Live()
    if not ns.ReadProfessions then return nil end
    local ok, list = pcall(ns.ReadProfessions)
    if not ok or type(list) ~= "table" then return nil end
    local out, seen = {}, {}
    for i = 1, math.min(#list, MAX_PROFS) do
        local p = list[i]
        if type(p) == "table" then
            local clean = CleanProf({ n = p.name, s = p.level, m = p.max })
            if clean and not seen[clean.n] then seen[clean.n] = true; out[#out + 1] = clean end
        end
    end
    return out
end

local cache
function Trades.Touch()
    cache = nil
    if ns.Who and ns.Who.Touch then pcall(ns.Who.Touch) end
end

local Refresh -- definida com a janela

-- Tempo jogado com este personagem: soma às metas dele (só com a opção ligada).
local lastSample
local function AddPlayed(name, realm)
    local now = Now()
    if not now then return end
    local gap = lastSample and now - lastSample or 0
    lastSample = now
    if gap <= 0 then return end
    gap = math.min(gap, GAP_MAX)
    for _, goal in ipairs(Goals()) do
        if goal.r == realm and goal.c == name then goal.p = math.min(1e8, math.floor((goal.p or 0) + gap)) end
    end
end

-- Anota as profissões deste personagem (só com a opção ligada). Leitura vazia ou que falhou não apaga o anotado.
function Trades.Mirror()
    if not Trades.Enabled() then return false end
    local name, realm = Me()
    local now = Clock()
    if not (name and now) then return false end
    AddPlayed(name, realm)
    local list = Live()
    local chars = Chars()
    chars[realm] = chars[realm] or {}
    local realmList = chars[realm]
    local old = realmList[name]
    if not list or (#list == 0 and type(old) == "table") then
        if type(old) == "table" then old.t = now end
        return false
    end
    if old == nil then
        local count = 0
        for _ in pairs(realmList) do count = count + 1 end
        if count >= MAX_NAMES then return false end -- cheio: não apaga ninguém sozinho
    end
    realmList[name] = { t = now, p = list }
    Trades.Touch()
    if Refresh then pcall(Refresh) end
    return true
end

---------------------------------------------------------------------------
-- Leituras: a tabela, quem treinar, metas
---------------------------------------------------------------------------

-- Chegou ao limite do grau e ainda há grau acima: hora de ir ao instrutor.
function Trades.Train(p)
    return type(p) == "table" and type(p.s) == "number" and type(p.m) == "number" and p.s >= p.m and p.m < Final()
end

-- Alvo sugerido: o limite atual (se ainda não chegou) ou o próximo grau. nil = já no máximo.
function Trades.NextTarget(p)
    if type(p) ~= "table" or type(p.s) ~= "number" or type(p.m) ~= "number" then return nil end
    local final = Final()
    if p.s >= final then return nil end
    if p.s < p.m then return math.min(p.m, final) end
    for _, r in ipairs(RANKS) do if r > p.s and r <= final then return r end end
    return nil
end

local function GoalOf(realm, name, prof)
    local low = string.lower(prof)
    for i, goal in ipairs(Goals()) do
        if goal.r == realm and goal.c == name and string.lower(goal.n) == low then return goal, i end
    end
    return nil
end

-- { chars = { {name, current, t, profs = { {n, s, m, train, goal} }} } (você primeiro, depois A-Z), train = n }
local function Build()
    local out = { chars = {}, train = 0, profs = 0 }
    local me, realm = Me()
    if not me then return out end
    out.realm = realm
    local saved = Chars()[realm]
    local mine = Live()
    if not mine or (#mine == 0 and type(saved) == "table" and type(saved[me]) == "table") then
        mine = type(saved) == "table" and type(saved[me]) == "table" and saved[me].p or mine or {}
    end
    local sources = { { name = me, current = true, t = Clock(), p = mine } }
    if type(saved) == "table" then
        local others = {}
        for name, info in pairs(saved) do
            if name ~= me and type(info) == "table" and type(info.p) == "table" then
                others[#others + 1] = { name = name, t = info.t, p = info.p }
            end
        end
        table.sort(others, function(a, b) return a.name < b.name end)
        for _, c in ipairs(others) do sources[#sources + 1] = c end
    end
    for _, src in ipairs(sources) do
        local c = { name = src.name, current = src.current, t = src.t, profs = {} }
        for i, p in ipairs(src.p) do
            if i > MAX_PROFS then break end
            if type(p) == "table" and type(p.n) == "string" then
                local row = { n = p.n, s = p.s, m = p.m, train = Trades.Train(p) }
                row.goal = GoalOf(realm, src.name, p.n)
                c.profs[#c.profs + 1] = row
                out.profs = out.profs + 1
                if row.train then out.train = out.train + 1 end
            end
        end
        out.chars[#out.chars + 1] = c
    end
    return out
end

-- Guardada (tabela compartilhada: quem recebe só lê) até Trades.Touch, outro personagem ou TTL.
function Trades.Table()
    local now = Clock() or 0
    local name = Me()
    local c = cache
    if c and c.me == name and now >= c.at and now - c.at < TTL then return c.data end
    local ok, data = pcall(Build)
    if not ok or type(data) ~= "table" then data = { chars = {}, train = 0, profs = 0 } end
    cache = { data = data, at = now, me = name }
    return data
end

-- Para o Quem jogar agora: { [nome] = { profissões para treinar } } dos outros personagens.
function Trades.TrainList()
    local out = {}
    if not Trades.Enabled() then return out end
    for _, c in ipairs(Trades.Table().chars) do
        if not c.current then
            for _, p in ipairs(c.profs) do
                if p.train then out[c.name] = out[c.name] or {}; table.insert(out[c.name], p.n) end
            end
        end
    end
    return out
end

function Trades.CountChars()
    local n = 0
    for _, list in pairs(Chars()) do
        if type(list) == "table" then for _ in pairs(list) do n = n + 1 end end
    end
    return n
end

local function Duration(seconds)
    if ns.FormatDuration then
        local ok, text = pcall(ns.FormatDuration, seconds)
        if ok and type(text) == "string" then return text end
    end
    return tostring(math.floor(seconds / 60)) .. " min"
end

-- { {i, r, c, n, g, s, cur, pct, done, rate, eta, known} } na ordem das metas.
function Trades.GoalStatuses()
    local out = {}
    if not Trades.Enabled() then return out end
    local data = Trades.Table()
    local levels = {}
    for _, c in ipairs(data.chars) do
        for _, p in ipairs(c.profs) do levels[c.name .. "\1" .. string.lower(p.n)] = p.s end
    end
    for i, goal in ipairs(Goals()) do
        if goal.r == data.realm then
            local cur = levels[goal.c .. "\1" .. string.lower(goal.n)]
            local st = { i = i, r = goal.r, c = goal.c, n = goal.n, g = goal.g, s = goal.s, known = cur ~= nil }
            cur = cur or goal.s
            st.cur = cur
            local span = goal.g - goal.s
            st.pct = span > 0 and math.max(0, math.min(100, math.floor((cur - goal.s) * 100 / span))) or 100
            st.done = cur >= goal.g
            local gain = cur - goal.s
            if not st.done and gain > 0 and (goal.p or 0) >= 600 then
                st.rate = gain * 3600 / goal.p
                st.eta = (goal.g - cur) / st.rate * 3600
            end
            out[#out + 1] = st
        end
    end
    return out
end

function Trades.GoalText(st)
    local text = string.format(T("tr_goal_text"), st.n, st.c, st.cur, st.g)
    if st.done then return text .. " · " .. T("tr_goal_done") end
    if st.rate and st.eta and st.eta == st.eta and st.eta < 1e8 then
        text = text .. string.format(T("tr_goal_rate"), math.floor(st.rate + 0.5), Duration(st.eta))
    end
    return text
end

-- Busca (cartão Personagens): profissões dos personagens anotados.
function Trades.Find(score)
    local out = {}
    if not Trades.Enabled() or type(score) ~= "function" then return out end
    for _, c in ipairs(Trades.Table().chars) do
        for _, p in ipairs(c.profs) do
            local ok, s = pcall(score, p.n)
            if ok and type(s) == "number" then
                out[#out + 1] = { char = c.name, n = p.n, s = p.s, m = p.m, train = p.train, score = s }
            end
        end
    end
    return out
end

---------------------------------------------------------------------------
-- Metas
---------------------------------------------------------------------------

local function Changed()
    Trades.Touch()
    if Refresh then pcall(Refresh) end
    if ns.Hub and ns.Hub.Refresh then pcall(ns.Hub.Refresh) end
end

-- Liga/desliga a meta de uma profissão de um personagem anotado (o alvo vem do NextTarget se não for dado).
function Trades.SetGoal(name, prof, target)
    if not Trades.Enabled() then return false end
    local me, realm = Me()
    if not me or type(name) ~= "string" or type(prof) ~= "string" then return false end
    local found
    for _, c in ipairs(Trades.Table().chars) do
        if c.name == name then
            for _, p in ipairs(c.profs) do if string.lower(p.n) == string.lower(prof) then found = p end end
        end
    end
    if not found then return false, "bad" end
    target = Int(target, 1, 1000) or Trades.NextTarget(found)
    if not target or target <= found.s then return false, "max" end
    local goals = Goals()
    local goal = GoalOf(realm, name, found.n)
    if goal then
        goal.g = target; goal.s = math.min(goal.s, found.s)
    else
        if #goals >= MAX_GOALS then return false, "full" end
        goals[#goals + 1] = { r = realm, c = name, n = found.n, g = target, s = found.s, p = 0 }
        if name == me then lastSample = Now() end
    end
    Print(string.format(T("tr_goal_set"), string.format(T("tr_goal_text"), found.n, name, found.s, target)))
    Changed()
    return true
end

function Trades.RemoveGoal(index)
    local goals = Goals()
    local goal = Int(index, 1, MAX_GOALS) and goals[index]
    if not goal then return false end
    table.remove(goals, index)
    Print(string.format(T("tr_goal_gone"), string.format(T("tr_goal_label"), goal.n, goal.c)))
    Changed()
    return true
end

-- Clique numa linha da tabela: tira a meta que existe ou cria uma até o próximo limite.
function Trades.ToggleGoal(name, prof)
    local _, realm = Me()
    local _, index = GoalOf(realm or "", name, prof)
    if index then return Trades.RemoveGoal(index) end
    local ok, why = Trades.SetGoal(name, prof)
    if not ok and why == "full" then Print(T("tr_goal_full")) end
    return ok
end

---------------------------------------------------------------------------
-- Ligar, desligar, limpar e esquecer personagem
---------------------------------------------------------------------------

function Trades.SetEnabled(value)
    local db = DB()
    if not db then return end
    db.tradeLog = value == true
    Print(db.tradeLog and T("tr_on") or T("tr_off"))
    if db.tradeLog then lastSample = Now(); pcall(Trades.Mirror) end
    Trades.Touch()
    if ns.RefreshOptions then pcall(ns.RefreshOptions) end
    if ns.Hub and ns.Hub.Refresh then pcall(ns.Hub.Refresh) end
    if Refresh then pcall(Refresh) end
end

function Trades.Clear()
    local db = DB()
    if not db then return end
    rawset(db, "profChars", {})
    rawset(db, "profGoals", {})
    Print(T("tr_cleared"))
    pcall(Trades.Mirror) -- o personagem atual volta na hora (com a opção ligada)
    Trades.Touch()
    if Refresh then pcall(Refresh) end
end

function Trades.Count(realm, name)
    local list = Chars()[realm]
    local info = type(list) == "table" and list[name]
    return type(info) == "table" and type(info.p) == "table" and #info.p or 0
end
-- Esquecer personagem: as anotações e as metas dele saem juntas (o Desfazer devolve as duas).
function Trades.Take(realm, name)
    local chars = Chars()
    local list = chars[realm]
    local entry = type(list) == "table" and list[name] or nil
    if type(list) == "table" then
        list[name] = nil
        if next(list) == nil then chars[realm] = nil end
    end
    local goals, kept, taken = Goals(), {}, {}
    for _, goal in ipairs(goals) do
        if goal.r == realm and goal.c == name then taken[#taken + 1] = goal else kept[#kept + 1] = goal end
    end
    for i = #goals, 1, -1 do goals[i] = nil end
    for i, goal in ipairs(kept) do goals[i] = goal end
    Trades.Touch()
    if type(entry) ~= "table" and #taken == 0 then return nil end
    return { e = type(entry) == "table" and entry or nil, g = taken }
end
function Trades.Put(realm, name, saved)
    if type(saved) ~= "table" or type(realm) ~= "string" or type(name) ~= "string" then return end
    if type(saved.e) == "table" then
        local chars = Chars()
        chars[realm] = chars[realm] or {}
        if chars[realm][name] == nil then chars[realm][name] = saved.e end
    end
    local goals = Goals()
    for _, goal in ipairs(type(saved.g) == "table" and saved.g or {}) do
        if #goals < MAX_GOALS and not GoalOf(realm, name, goal.n) then goals[#goals + 1] = goal end
    end
    Trades.Touch()
end
function Trades.KeepOnly(realm, name)
    local list = Chars()[realm]
    if type(list) == "table" then
        for other in pairs(list) do if other ~= name then list[other] = nil end end
    end
    local goals, kept = Goals(), {}
    for _, goal in ipairs(goals) do if goal.r ~= realm or goal.c == name then kept[#kept + 1] = goal end end
    for i = #goals, 1, -1 do goals[i] = nil end
    for i, goal in ipairs(kept) do goals[i] = goal end
    Trades.Touch()
end

---------------------------------------------------------------------------
-- Janela (encaixa na Central como a seção "trades")
---------------------------------------------------------------------------

local LINE_H, MAX_LINES = 24, 40
local COLS = { 0, 200, 380, 470, 600 } -- personagem, profissão, nível, situação, meta
local window
local offset, lastLines, fit = 0, 0, 12

local function Kit() return ns.Hub and ns.Hub.Kit end
local function Fit(fs, text, width)
    if ns.Search and ns.Search.Fit then ns.Search.Fit(fs, text, width) else fs:SetText(text) end
end

local function StateText(p)
    if p.train then return ns.C.warn .. T("tr_train") .. "|r" end
    if p.s >= p.m then return ns.C.good .. T("tr_final") .. "|r" end
    local left = p.m - p.s
    return ns.C.dim .. string.format(ns.TN("tr_left", left), left) .. "|r"
end

local function CreateLine(frame, i)
    local line = CreateFrame("Button", "FarolTradesRow" .. i, frame)
    line:SetHeight(LINE_H - 2)
    line.cols = {}
    local fonts = { "GameFontHighlight", "GameFontHighlight", "GameFontHighlightSmall", "GameFontHighlightSmall", "GameFontHighlightSmall" }
    for c = 1, #COLS do
        local fs = line:CreateFontString(nil, "OVERLAY", fonts[c])
        fs:SetPoint("LEFT", 6 + COLS[c], 0); fs:SetJustifyH("LEFT")
        if fs.SetWordWrap then fs:SetWordWrap(false) end
        line.cols[c] = fs
    end
    line:SetScript("OnClick", function(self)
        if self.char and self.prof then Trades.ToggleGoal(self.char, self.prof.n) end
    end)
    line:SetScript("OnEnter", function(self)
        local p = self.prof
        if not (GameTooltip and p) then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(p.n .. " · " .. (self.char or ""), 1, 1, 1)
        GameTooltip:AddLine(p.s .. " / " .. p.m, 1, 0.82, 0.2)
        if p.train then GameTooltip:AddLine(T("tr_row_train"), 0.85, 0.85, 0.85, true) end
        if p.goal then
            GameTooltip:AddLine(string.format(T("tr_row_untip"), p.goal.g), 0.85, 0.85, 0.85, true)
        else
            local target = Trades.NextTarget(p)
            GameTooltip:AddLine(target and string.format(T("tr_row_tip"), target) or T("tr_row_max"), 0.85, 0.85, 0.85, true)
        end
        if self.seen and ns.FormatWhen then
            local ok, when = pcall(ns.FormatWhen, self.seen)
            if ok and type(when) == "string" then GameTooltip:AddLine(string.format(T("tr_seen"), when), 0.7, 0.7, 0.7) end
        end
        GameTooltip:Show()
    end)
    line:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    line:EnableMouseWheel(true)
    line:SetScript("OnMouseWheel", function(_, delta) Trades.Scroll(-(tonumber(delta) or 0) * 3) end)
    return line
end

local function CreateWindow()
    local frame = CreateFrame("Frame", "FarolTrades", UIParent, ns.backdropTemplate)
    frame:SetSize(770, 566)
    frame:SetPoint("CENTER", 0, 20)
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    if frame.SetBackdrop then
        frame:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", tile = true, tileSize = 32, edgeSize = 32,
            insets = { left = 11, right = 12, top = 12, bottom = 11 } })
    end
    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("TOP", 0, -18)
    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    frame.farolClose = close
    close:SetPoint("TOPRIGHT", -6, -6)
    frame.heads = {}
    for c = 1, #COLS do
        local fs = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        fs:SetJustifyH("LEFT")
        frame.heads[c] = fs
    end
    frame.lines = {}
    for i = 1, MAX_LINES do frame.lines[i] = CreateLine(frame, i) end
    frame.offText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.offText:SetJustifyH("LEFT"); frame.offText:SetJustifyV("TOP")
    frame.toggle = CreateFrame("Button", "FarolTradesToggle", frame, "UIPanelButtonTemplate")
    frame.toggle:SetSize(230, 22)
    frame.toggle:SetScript("OnClick", function() Trades.SetEnabled(not Trades.Enabled()) end)
    frame.clear = CreateFrame("Button", "FarolTradesClear", frame, "UIPanelButtonTemplate")
    frame.clear:SetSize(170, 22)
    frame.clear:SetScript("OnClick", function(self)
        if ns.ConfirmClick then ns.ConfirmClick(self, Trades.CountChars(), "tr_clear_ask", Trades.Clear)
        else Trades.Clear() end
    end)
    frame.farolDetail = function(on) frame.farolInHub = on and true or false; pcall(Refresh) end
    frame.farolDetailSize = { 770, 530 }
    frame:SetScript("OnShow", function() pcall(Refresh) end)
    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseWheel", function(_, delta) Trades.Scroll(-(tonumber(delta) or 0) * 3) end)
    frame:Hide()
    tinsert(UISpecialFrames, "FarolTrades")
    ns.MakeToplevel(frame)
    return frame
end

local function HideAll(frame)
    for _, line in ipairs(frame.lines) do line:Hide() end
    for _, head in ipairs(frame.heads) do head:Hide() end
    frame.offText:Hide(); frame.toggle:Hide(); frame.clear:Hide()
    local K = Kit()
    if K then K.ShowPanels(frame, false) end
end

-- Linhas: uma por profissão (o nome do personagem só na primeira); personagem sem profissão = uma linha.
local function Lines(data)
    local lines = {}
    for _, c in ipairs(data.chars) do
        if #c.profs == 0 then
            lines[#lines + 1] = { char = c, first = true }
        else
            for i, p in ipairs(c.profs) do lines[#lines + 1] = { char = c, prof = p, first = i == 1 } end
        end
    end
    return lines
end

function Trades.Scroll(step)
    offset = math.max(0, math.min(offset + (step or 0), math.max(0, lastLines - fit)))
    pcall(Refresh)
end

Refresh = function()
    if not window or not window:IsShown() then return end
    local frame = window
    local K = Kit()
    frame.title:SetText(T("tr_title"))
    if frame.farolInHub then frame.title:Hide() else frame.title:Show() end
    frame.toggle:SetText(T("tr_turn_on"))
    if not frame.clear.farolAsk then frame.clear:SetText(T("tr_clear")) end
    HideAll(frame)
    local top = frame.farolInHub and -10 or -44
    if not Trades.Enabled() or not K then
        frame.offText:ClearAllPoints(); frame.offText:SetPoint("TOPLEFT", 30, top - 40); frame.offText:SetWidth(700)
        frame.offText:SetText(T("tr_off_text")); frame.offText:Show()
        if K then
            local p = K.Panel(frame, "off", 10, top, 750, 160)
            for _, part in ipairs(p.parts) do part:Show() end
            p.title:SetText(T("tr_off_title")); p.sub:SetText("")
        end
        frame.toggle:ClearAllPoints(); frame.toggle:SetPoint("TOPLEFT", 30, top - 120); frame.toggle:Show()
        if K and K.Skin then K.Skin(frame.toggle, frame.farolInHub and "primary" or nil) end
        return
    end
    K.ShowPanels(frame, true)
    local off = frame.farolPanels and frame.farolPanels.off
    if off then for _, part in ipairs(off.parts) do part:Hide() end end
    local W, H = 770, 530
    if frame.farolInHub then W, H = K.Area(frame, 770, 530) end
    local panelH = frame.farolInHub and (H - 30) or 500
    local data = Trades.Table()
    local panel = K.Panel(frame, "table", 10, top, W - 20, panelH)
    panel.title:SetText(T("tr_title"))
    panel.sub:SetText(T("tr_sub"))
    -- Colunas: com a janela larga, as últimas ganham espaço.
    local extra = math.max(0, math.floor((W - 770) / 5))
    local x0, headY = 22, top - 40
    local xs = {}
    for c = 1, #COLS do xs[c] = COLS[c] + (c > 1 and (c - 1) * extra or 0) end
    local widths = {}
    for c = 1, #COLS do widths[c] = (c < #COLS and xs[c + 1] or (W - 56)) - xs[c] - 10 end
    local heads = { "tr_col_char", "tr_col_prof", "tr_col_level", "tr_col_state", "tr_col_goal" }
    for c, fs in ipairs(frame.heads) do
        fs:ClearAllPoints(); fs:SetPoint("TOPLEFT", x0 + xs[c], headY)
        fs:SetText(T(heads[c])); fs:Show()
    end
    local lines = Lines(data)
    lastLines = #lines
    fit = math.max(1, math.min(MAX_LINES, math.floor((panelH - 110) / LINE_H)))
    offset = math.max(0, math.min(offset, math.max(0, lastLines - fit)))
    if lastLines > fit then
        panel.sub:SetText(string.format(T("tr_more"), offset + 1, math.min(lastLines, offset + fit), lastLines))
    end
    for i = 1, fit do
        local item = lines[offset + i]
        local line = frame.lines[i]
        if item then
            line:ClearAllPoints(); line:SetPoint("TOPLEFT", x0 - 6, headY - 20 - (i - 1) * LINE_H)
            line:SetWidth(W - 44)
            local c, p = item.char, item.prof
            line.char, line.prof, line.seen = c.name, p, (not c.current) and c.t or nil
            for k = 1, #COLS do
                local fs = line.cols[k]
                fs:ClearAllPoints(); fs:SetPoint("LEFT", 6 + xs[k], 0); fs:SetWidth(widths[k])
                fs:SetText("")
            end
            if item.first or i == 1 then
                Fit(line.cols[1], c.current and (c.name .. " (" .. T("tr_you") .. ")") or c.name, widths[1])
            end
            if p then
                Fit(line.cols[2], p.n, widths[2])
                line.cols[3]:SetText(p.s .. " / " .. p.m)
                line.cols[4]:SetText(StateText(p))
                line.cols[5]:SetText(p.goal and string.format(T("tr_goal_to"), p.goal.g) or (ns.C.dim .. T("tr_no_goal") .. "|r"))
                line:EnableMouse(true)
            else
                line.cols[2]:SetText(ns.C.dim .. T("tr_none_char") .. "|r")
                line:EnableMouse(false)
            end
            line:Show()
        end
    end
    local shown = math.min(fit, #lines)
    local foot = ns.Dim(K.Text(frame, "foot", "GameFontHighlightSmall", 24, headY - 20 - shown * LINE_H - 10, W - 220))
    if foot.SetWordWrap then foot:SetWordWrap(true) end
    foot:SetText((data.profs == 0 and (T("tr_empty") .. "\n") or "") .. T("tr_foot"))
    frame.clear:ClearAllPoints(); frame.clear:SetPoint("TOPLEFT", W - 190, top - panelH + 34); frame.clear:Show()
    if frame.farolInHub then frame.clear:Hide() end -- na Central o apagar fica no cabeçalho da seção (3.47)
end

function Trades.Refresh() if window and window:IsShown() then pcall(Refresh) end end

function Trades.ToggleWindow()
    window = window or CreateWindow()
    if window:IsShown() then window:Hide() else window:Show() end
end

function Trades.Open()
    window = window or CreateWindow()
    if not window:IsShown() then window:Show() else pcall(Refresh) end
end

---------------------------------------------------------------------------
-- Comando: /farol profissoes [ligar|desligar|limpar|meta <profissão> [nível]|tirar <n>]
---------------------------------------------------------------------------

local function PrintList()
    if not Trades.Enabled() then Print(T("tr_off_hint")) return end
    local data = Trades.Table()
    if data.profs == 0 then Print(T("tr_chat_none")) return end
    Print(T("tr_chat_head"))
    for i = 1, math.min(CHAT_MAX, #data.chars) do
        local c = data.chars[i]
        local parts = {}
        for _, p in ipairs(c.profs) do
            parts[#parts + 1] = p.n .. " " .. p.s .. "/" .. p.m .. (p.train and (" (" .. ns.C.warn .. T("tr_train") .. "|r)") or "")
        end
        local name = c.current and (c.name .. " (" .. T("tr_you") .. ")") or c.name
        Print(string.format(T("tr_chat_line"), name, #parts > 0 and table.concat(parts, " · ") or T("tr_none_char")))
    end
    local goals = Trades.GoalStatuses()
    if #goals > 0 then
        Print(T("tr_chat_goals"))
        for _, st in ipairs(goals) do Print(string.format(T("tr_chat_goal"), st.i, Trades.GoalText(st))) end
    end
end
Trades.PrintList = PrintList

local clearAsk -- 2º "limpar" em até 10 s
function Trades.Command(rest)
    rest = rest or ""
    local arg, tail = string.match(rest, "^%s*(%S*)%s*(.-)%s*$")
    arg = string.lower(arg or "")
    if arg == "ligar" or arg == "on" then return Trades.SetEnabled(true) end
    if arg == "desligar" or arg == "off" then return Trades.SetEnabled(false) end
    if arg == "limpar" or arg == "clear" then
        local now = Clock() or 0
        local n = Trades.CountChars()
        if n > 0 and not (clearAsk and now - clearAsk >= 0 and now - clearAsk <= 10) then
            clearAsk = now
            return Print(string.format(ns.TN("tr_clear_ask", n), n))
        end
        clearAsk = nil
        return Trades.Clear()
    end
    if arg == "meta" or arg == "goal" then
        if not Trades.Enabled() then return Print(T("tr_off_hint")) end
        local prof, level = string.match(tail or "", "^(.-)%s+(%d+)$")
        if not prof then prof = tail end
        prof = CleanName(prof)
        if not prof then return Print(T("tr_usage")) end
        local me = Me()
        local ok, why = Trades.SetGoal(me, prof, tonumber(level))
        if not ok then
            if why == "full" then Print(T("tr_goal_full"))
            elseif why == "max" then Print(string.format(T("tr_goal_max"), (string.gsub(prof, "|", "||"))))
            else Print(string.format(T("tr_goal_bad"), (string.gsub(prof, "|", "||")))) end
        end
        return
    end
    if arg == "tirar" or arg == "remove" then
        local n = tonumber(tail)
        if not Trades.RemoveGoal(n) then Print(string.format(T("tr_goal_none"), (string.gsub(tail or "", "|", "||")))) end
        return
    end
    if arg ~= "" then return Print(T("tr_usage")) end
    Trades.Open() -- desligado, a janela mostra o "Ligar"
    PrintList()
end

---------------------------------------------------------------------------
-- Eventos: anota ao entrar, quando a perícia muda (2 s depois, com o Core já relido) e ao sair.
---------------------------------------------------------------------------

local events = CreateFrame("Frame")
local due
local function Tick()
    local now = Now()
    if due and now and now >= due then
        due = nil
        if ns.Sleep then ns.Sleep(events) end
        pcall(Trades.Mirror)
    elseif not due and ns.Sleep then
        ns.Sleep(events)
    end
end
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_LOGOUT", "SKILL_LINES_CHANGED", "CHAT_MSG_SKILL" }) do
    pcall(events.RegisterEvent, events, event)
end
events:SetScript("OnEvent", function(_, event)
    if not Trades.Enabled() then return end
    if event == "PLAYER_LOGOUT" then pcall(Trades.Mirror) return end
    if event == "PLAYER_ENTERING_WORLD" and not lastSample then lastSample = Now() end
    local now = Now()
    if not now then return end
    due = now + 2
    if ns.Wake then ns.Wake(events, Tick, "Trades") end
end)
