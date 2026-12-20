-- Farol - Checklist da semana (3.65): as tarefas de todos os seus personagens numa grade — tarefas nas linhas,
-- personagens nas colunas, feita / falta / não usa — com as diárias e as semanais separadas e o tempo até cada reset.
-- Com a opção db.checklist ligada (desligada, regra 8), o Farol guarda na conta uma cópia só de leitura das tarefas
-- de cada personagem (nome, diária/semanal e quando foi marcada), atualizada quando você marca/muda e ao sair. O
-- jogador continua marcando as tarefas de cada personagem na janela Tarefas dele: daqui nada é marcado.
-- Farol - Weekly checklist (3.65): every character's tasks in one grid. Read only; nothing is sent.
--
-- FarolDB.taskChars[reino][nome] = { t = quando foi anotado, l = { {n = nome ≤ 40, w = semanal?, d? = marcada} } }
-- (20 reinos × 60 nomes, 10 tarefas por personagem; validado ao carregar por Checklist.Sanitize).
local _, ns = ...

local Checklist = {}
ns.Checklist = Checklist

local STRINGS = {
    pt = {
        cl_title       = "Checklist da semana",
        cl_sub         = "as tarefas de todos os seus personagens",
        cl_daily       = "Diárias · reset em %s",
        cl_weekly      = "Semanais · reset em %s",
        cl_done        = "feita",
        cl_todo        = "falta",
        cl_unused      = "—",
        cl_count       = "%d de %d",
        cl_you         = "você",
        cl_chars       = "personagens %d–%d de %d",
        cl_empty       = "Nenhuma tarefa ainda. Crie tarefas na seção Tarefas de cada personagem.",
        cl_foot        = "Cada personagem aparece depois de entrar com o checklist ligado. Marque as tarefas na seção Tarefas de cada um: daqui nada é marcado.",
        cl_seen        = "anotado %s",
        cl_col_tip     = "Diárias: %d de %d feitas · Semanais: %d de %d feitas",
        cl_row_tip     = "Feita por: %s",
        cl_row_todo    = "Falta para: %s",
        cl_nobody      = "ninguém",
        cl_off_title   = "Checklist da semana desligado",
        cl_off_text    = "Ligue o checklist e entre uma vez com cada personagem: a grade mostra as tarefas de todos,\nfeitas e faltando, com o tempo até o próximo reset. As tarefas continuam sendo marcadas por você.",
        cl_turn_on     = "Ligar checklist",
        cl_clear       = "Limpar checklist",
        cl_clear_ask   = "Apagar %d personagens?", cl_clear_ask_1 = "Apagar %d personagem?",
        cl_cleared     = "Checklist da semana: cópias das tarefas apagadas (as tarefas de cada personagem continuam).",
        cl_missing     = "%d faltando",         cl_missing_1 = "%d faltando",
        cl_others      = "Faltam nos outros",
        cl_who         = "%d semanais faltando", cl_who_1 = "%d semanal faltando",
        cl_on          = "Checklist da semana ligado: entre com cada personagem uma vez para ele aparecer (/farol checklist).",
        cl_off         = "Checklist da semana desligado (as cópias guardadas continuam até você limpar).",
        cl_usage       = "uso: /farol checklist [ligar||desligar||limpar]",
        cl_off_hint    = "O checklist da semana está desligado: /farol checklist ligar",
        cl_chat_head   = "Checklist da semana (diárias: reset em %s · semanais: reset em %s):",
        cl_chat_line   = "  %s: diárias %d/%d · semanais %d/%d",
        cl_chat_todo   = " — falta: %s",
        cl_chat_none   = "Checklist da semana: nenhuma tarefa anotada ainda.",
        hub_checklist  = "Checklist da semana",
        hub_st_checklist = "%d personagens", hub_st_checklist_1 = "%d personagem",
        hub_forget_tasks = "%d tarefas",        hub_forget_tasks_1 = "%d tarefa",
        tool_hub_checklist_desc = "As tarefas diárias e semanais de todos os seus personagens numa grade: feita, falta ou não usa.",
        help_checklist = "  /farol checklist      - checklist da semana: as tarefas de todos os personagens numa grade (ligar/desligar/limpar)",
        news_checklist = "Checklist da semana: as tarefas diárias e semanais de todos os seus personagens numa grade (feita, falta, não usa), na Central e no /farol checklist — desligado (ligue em Central › Checklist da semana)",
        st_checklist   = "Checklist da semana", st_checklist_d = "tarefas de todos numa grade",
    },
    en = {
        cl_title       = "Weekly checklist",
        cl_sub         = "the tasks of all your characters",
        cl_daily       = "Daily · reset in %s",
        cl_weekly      = "Weekly · reset in %s",
        cl_done        = "done",
        cl_todo        = "to do",
        cl_unused      = "—",
        cl_count       = "%d of %d",
        cl_you         = "you",
        cl_chars       = "characters %d–%d of %d",
        cl_empty       = "No tasks yet. Create tasks in the Tasks section of each character.",
        cl_foot        = "Each character shows up after you log in with the checklist on. Mark tasks in each one's Tasks section: nothing is marked from here.",
        cl_seen        = "noted %s",
        cl_col_tip     = "Daily: %d of %d done · Weekly: %d of %d done",
        cl_row_tip     = "Done by: %s",
        cl_row_todo    = "Still to do: %s",
        cl_nobody      = "nobody",
        cl_off_title   = "Weekly checklist is off",
        cl_off_text    = "Turn the checklist on and log in once with each character: the grid shows everyone's tasks,\ndone and to do, with the time to the next reset. You still mark the tasks yourself.",
        cl_turn_on     = "Turn checklist on",
        cl_clear       = "Clear checklist",
        cl_clear_ask   = "Delete %d characters?", cl_clear_ask_1 = "Delete %d character?",
        cl_cleared     = "Weekly checklist: task copies deleted (each character's own tasks stay).",
        cl_missing     = "%d to do",             cl_missing_1 = "%d to do",
        cl_others      = "To do on others",
        cl_who         = "%d weekly tasks to do", cl_who_1 = "%d weekly task to do",
        cl_on          = "Weekly checklist on: log in once with each character for it to show up (/farol checklist).",
        cl_off         = "Weekly checklist off (the saved copies stay until you clear them).",
        cl_usage       = "usage: /farol checklist [on||off||clear]",
        cl_off_hint    = "The weekly checklist is off: /farol checklist on",
        cl_chat_head   = "Weekly checklist (daily: reset in %s · weekly: reset in %s):",
        cl_chat_line   = "  %s: daily %d/%d · weekly %d/%d",
        cl_chat_todo   = " — to do: %s",
        cl_chat_none   = "Weekly checklist: no tasks noted yet.",
        hub_checklist  = "Weekly checklist",
        hub_st_checklist = "%d characters", hub_st_checklist_1 = "%d character",
        hub_forget_tasks = "%d tasks",          hub_forget_tasks_1 = "%d task",
        tool_hub_checklist_desc = "The daily and weekly tasks of all your characters in one grid: done, to do or not used.",
        help_checklist = "  /farol checklist      - weekly checklist: every character's tasks in one grid (on/off/clear)",
        news_checklist = "Weekly checklist: the daily and weekly tasks of all your characters in one grid (done, to do, not used), in the hub and with /farol checklist — off (turn it on in Hub › Weekly checklist)",
        st_checklist   = "Weekly checklist",     st_checklist_d = "everyone's tasks in a grid",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function TN(key, n) return string.format(ns.TN and ns.TN(key, n) or T(key), n) end
local function Print(msg) ns.Print(msg) end
local function DB() return ns.GetDB and ns.GetDB() end

local MAX_REALMS, MAX_NAMES, MAX_TASKS = 20, 60, 10
local TTL = 30          -- s: a grade é refeita no máximo a cada 30 s (ou com Checklist.Touch)
local CHAT_MAX = 20
local DAY = 86400

local function Int(v, lo, hi)
    if type(v) ~= "number" or v ~= v or v ~= math.floor(v) or v < lo or v > hi then return nil end
    return v
end
local function Clock()
    local ok, t = pcall(Checklist.clock or time)
    if ok and type(t) == "number" and t == t and t > 0 and t < 4102444800 then return math.floor(t) end
    return nil
end

function Checklist.Enabled()
    local db = DB()
    return db ~= nil and db.checklist == true
end

---------------------------------------------------------------------------
-- Dados salvos (da conta: todos os personagens)
---------------------------------------------------------------------------

local function CleanTask(e, now)
    if type(e) ~= "table" then return nil end
    local name = ns.Tasks and ns.Tasks.CleanName and ns.Tasks.CleanName(e.n) or ""
    if name == "" then return nil end
    local d = Int(e.d, 1, (now or 4102444800) + 60)
    return { n = name, w = e.w == true or nil, d = d }
end

local function CleanChar(info, now)
    if type(info) ~= "table" then return nil end
    local t = Int(info.t, 1, 4102444800)
    if not t then return nil end
    local list = {}
    if type(info.l) == "table" then
        for i = 1, MAX_TASKS do -- índice fixo: arquivo adulterado enorme não pesa; nil no meio para a leitura
            local task = CleanTask(info.l[i], now)
            if task then list[#list + 1] = task end
        end
    end
    return { t = t, l = list }
end

function Checklist.Sanitize(saved)
    local clean = {}
    if type(saved) ~= "table" then return clean end
    local now = Clock()
    local realms = 0
    for realm, chars in pairs(saved) do
        realms = realms + 1
        if realms > MAX_REALMS * 4 then break end
        if ns.ValidName(realm) and type(chars) == "table" then
            local list, count, seen = {}, 0, 0
            for name, info in pairs(chars) do
                seen = seen + 1
                if seen > MAX_NAMES * 4 then break end
                local entry = ns.ValidName(name) and CleanChar(info, now)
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

local function Chars()
    local db = DB()
    if not db then return {} end
    if type(rawget(db, "taskChars")) ~= "table" then rawset(db, "taskChars", {}) end
    return rawget(db, "taskChars")
end

local function Me()
    if not ns.CurrentCharacter then return nil end
    local ok, name, realm = pcall(ns.CurrentCharacter)
    if ok and ns.ValidName(name) and ns.ValidName(realm) then return name, realm end
    return nil
end

local function OwnTasks()
    local list = type(FarolCharDB) == "table" and FarolCharDB.tasks
    return type(list) == "table" and list or {}
end

local cache
function Checklist.Touch()
    cache = nil
    if ns.Who and ns.Who.Touch then pcall(ns.Who.Touch) end
end

-- Cópia só de leitura das tarefas deste personagem (só com a opção ligada). Chamada pelo Tasks a cada mudança,
-- ao entrar e ao sair. Nunca a mesma tabela do FarolCharDB.
function Checklist.Mirror()
    if not Checklist.Enabled() then return false end
    local name, realm = Me()
    local now = Clock()
    if not (name and now) then return false end
    local list = {}
    for i, task in ipairs(OwnTasks()) do
        if i > MAX_TASKS then break end
        local copy = CleanTask(task, now)
        if copy then list[#list + 1] = copy end
    end
    local chars = Chars()
    chars[realm] = chars[realm] or {}
    local realmList = chars[realm]
    if realmList[name] == nil then
        local count = 0
        for _ in pairs(realmList) do count = count + 1 end
        if count >= MAX_NAMES then return false end -- cheio: não apaga ninguém sozinho
    end
    realmList[name] = { t = now, l = list }
    Checklist.Touch()
    if Checklist.Refresh then pcall(Checklist.Refresh) end
    return true
end

---------------------------------------------------------------------------
-- A grade (guardada: tabela compartilhada, quem recebe só lê)
---------------------------------------------------------------------------

local function Resets()
    if not ns.GetResetTimes then return nil, nil end
    local ok, daily, weekly = pcall(ns.GetResetTimes)
    if not ok then return nil, nil end
    return daily, weekly
end

local function Done(task, now, daily, weekly)
    if ns.Tasks and ns.Tasks.IsDone then
        local ok, done = pcall(ns.Tasks.IsDone, task, now, daily, weekly)
        return ok and done == true
    end
    return false
end

-- { chars = { {name, current, t, dd, dt, wd, wt} }, daily = { rows }, weekly = { rows }, daily_s, weekly_s, tasks }
-- linha = { n, w, cells = { [coluna] = true (feita) | false (falta) | nil (não usa) }, done, used }
local function Build()
    local out = { chars = {}, daily = {}, weekly = {}, tasks = 0 }
    local now = Clock()
    local me, realm = Me()
    if not (now and me) then return out end
    out.daily_s, out.weekly_s = Resets()
    local sources = { { name = me, current = true, t = now, l = OwnTasks() } }
    local saved = Chars()[realm]
    if type(saved) == "table" then
        local others = {}
        for name, info in pairs(saved) do
            if name ~= me and type(info) == "table" and type(info.l) == "table" then
                others[#others + 1] = { name = name, t = info.t, l = info.l }
            end
        end
        table.sort(others, function(a, b) return a.name < b.name end)
        for _, c in ipairs(others) do sources[#sources + 1] = c end
    end
    local rows = {}
    for col, src in ipairs(sources) do
        local c = { name = src.name, current = src.current, t = src.t, dd = 0, dt = 0, wd = 0, wt = 0, todo = {} }
        out.chars[col] = c
        for i, task in ipairs(src.l) do
            if i > MAX_TASKS then break end
            if type(task) == "table" and type(task.n) == "string" and task.n ~= "" then
                local weekly = task.w == true
                local done = Done(task, now, out.daily_s, out.weekly_s)
                local key = (weekly and "w:" or "d:") .. string.lower(task.n)
                local row = rows[key]
                if not row then
                    row = { n = task.n, w = weekly, cells = {}, done = 0, used = 0 }
                    rows[key] = row
                    local group = weekly and out.weekly or out.daily
                    group[#group + 1] = row
                end
                if row.cells[col] == nil then
                    row.cells[col] = done
                    row.used = row.used + 1
                    if done then row.done = row.done + 1 end
                    out.tasks = out.tasks + 1
                end
                if weekly then
                    c.wt = c.wt + 1; if done then c.wd = c.wd + 1 end
                else
                    c.dt = c.dt + 1; if done then c.dd = c.dd + 1 end
                end
                if not done and #c.todo < 5 then c.todo[#c.todo + 1] = task.n end
            end
        end
    end
    return out
end

function Checklist.Grid()
    local now = Clock() or 0
    local name = Me()
    local c = cache
    if c and c.me == name and now >= c.at and now - c.at < TTL then return c.grid end
    local ok, grid = pcall(Build)
    if not ok or type(grid) ~= "table" then grid = { chars = {}, daily = {}, weekly = {}, tasks = 0 } end
    cache = { grid = grid, at = now, me = name }
    return grid
end

-- Para a Início e o Quem jogar agora: tarefas que faltam nos outros personagens (diárias + semanais) e, por nome,
-- quantas semanais faltam.
function Checklist.Others()
    local missing, weekly = 0, {}
    if not Checklist.Enabled() then return 0, weekly end
    for _, c in ipairs(Checklist.Grid().chars) do
        if not c.current then
            missing = missing + (c.dt - c.dd) + (c.wt - c.wd)
            if c.wt > c.wd then weekly[c.name] = c.wt - c.wd end
        end
    end
    return missing, weekly
end

function Checklist.CountChars()
    local n = 0
    for _, list in pairs(Chars()) do
        if type(list) == "table" then for _ in pairs(list) do n = n + 1 end end
    end
    return n
end

local function Countdown(seconds)
    if type(seconds) ~= "number" or seconds ~= seconds or seconds < 0 then return "--" end
    seconds = math.floor(seconds)
    if seconds >= DAY then
        return string.format("%dd %dh", math.floor(seconds / DAY), math.floor((seconds % DAY) / 3600))
    end
    return ns.FormatDuration and ns.FormatDuration(seconds) or tostring(seconds)
end
Checklist.Countdown = Countdown

---------------------------------------------------------------------------
-- Ligar, desligar, limpar e esquecer personagem
---------------------------------------------------------------------------

local Refresh -- definida com a janela

function Checklist.SetEnabled(value)
    local db = DB()
    if not db then return end
    db.checklist = value == true
    Print(db.checklist and T("cl_on") or T("cl_off"))
    if db.checklist then pcall(Checklist.Mirror) end
    Checklist.Touch()
    if ns.RefreshOptions then pcall(ns.RefreshOptions) end
    if ns.Hub and ns.Hub.Refresh then pcall(ns.Hub.Refresh) end
    if Refresh then pcall(Refresh) end
end

function Checklist.Clear()
    local db = DB()
    if not db then return end
    rawset(db, "taskChars", {})
    Print(T("cl_cleared"))
    pcall(Checklist.Mirror) -- o personagem atual volta na hora (com a opção ligada)
    Checklist.Touch()
    if Refresh then pcall(Refresh) end
end

function Checklist.Count(realm, name)
    local list = Chars()[realm]
    local info = type(list) == "table" and list[name]
    return type(info) == "table" and type(info.l) == "table" and #info.l or 0
end
function Checklist.Take(realm, name)
    local chars = Chars()
    local list = chars[realm]
    local entry = type(list) == "table" and list[name] or nil
    if type(list) == "table" then
        list[name] = nil
        if next(list) == nil then chars[realm] = nil end
    end
    Checklist.Touch()
    return type(entry) == "table" and entry or nil
end
function Checklist.Put(realm, name, entry)
    if type(entry) ~= "table" or type(realm) ~= "string" or type(name) ~= "string" then return end
    local chars = Chars()
    chars[realm] = chars[realm] or {}
    if chars[realm][name] == nil then chars[realm][name] = entry end
    Checklist.Touch()
end
function Checklist.KeepOnly(realm, name)
    local list = Chars()[realm]
    if type(list) ~= "table" then return end
    for other in pairs(list) do if other ~= name then list[other] = nil end end
    Checklist.Touch()
end

---------------------------------------------------------------------------
-- Janela (encaixa na Central como a seção "checklist")
---------------------------------------------------------------------------

local LINE_H, MAX_LINES, MAX_COLS = 24, 40, 16
local NAME_W, COL_W = 230, 84
local window
local offset, colOffset, lastLines, fit, lastCols, cols = 0, 0, 0, 12, 0, 6

local function Kit() return ns.Hub and ns.Hub.Kit end
local function Fit(fs, text, width)
    if ns.Search and ns.Search.Fit then ns.Search.Fit(fs, text, width) else fs:SetText(text) end
end

local function CellText(state)
    if state == true then
        return (ns.Keep and ns.Keep.CHECK or "") .. ns.C.good .. T("cl_done") .. "|r"
    elseif state == false then
        return ns.C.warn .. T("cl_todo") .. "|r"
    end
    return ns.C.dim .. T("cl_unused") .. "|r"
end

local function Names(grid, row, want)
    local list = {}
    for col, state in pairs(row.cells) do
        if state == want and grid.chars[col] then list[#list + 1] = grid.chars[col].name end
    end
    table.sort(list)
    return #list > 0 and table.concat(list, ", ") or T("cl_nobody")
end

local function CreateLine(frame, i)
    local line = CreateFrame("Button", "FarolChecklistLine" .. i, frame)
    line:SetHeight(LINE_H - 2)
    line.name = line:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    line.name:SetPoint("LEFT", 6, 0); line.name:SetJustifyH("LEFT")
    if line.name.SetWordWrap then line.name:SetWordWrap(false) end
    line.head = line:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    line.head:SetPoint("LEFT", 6, 0); line.head:SetJustifyH("LEFT")
    line.count = ns.Dim(line:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    line.count:SetPoint("LEFT", NAME_W - 58, 0); line.count:SetWidth(54); line.count:SetJustifyH("RIGHT")
    line.cells = {}
    for c = 1, MAX_COLS do
        local fs = line:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        fs:SetPoint("LEFT", NAME_W + (c - 1) * COL_W, 0); fs:SetWidth(COL_W - 6); fs:SetJustifyH("LEFT")
        line.cells[c] = fs
    end
    line:SetScript("OnEnter", function(self)
        local row, grid = self.row, self.grid
        if not (GameTooltip and row and grid) then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(row.n, 1, 1, 1)
        GameTooltip:AddLine(string.format(T("cl_count"), row.done, row.used), 1, 0.82, 0.2)
        GameTooltip:AddLine(string.format(T("cl_row_tip"), Names(grid, row, true)), 0.85, 0.85, 0.85, true)
        GameTooltip:AddLine(string.format(T("cl_row_todo"), Names(grid, row, false)), 0.85, 0.85, 0.85, true)
        GameTooltip:Show()
    end)
    line:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    line:EnableMouseWheel(true)
    line:SetScript("OnMouseWheel", function(_, delta) Checklist.Scroll(-(tonumber(delta) or 0) * 3) end)
    return line
end

local function CreateHead(frame, c)
    local b = CreateFrame("Button", "FarolChecklistCol" .. c, frame)
    b:SetSize(COL_W - 6, 20)
    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    b.text:SetPoint("LEFT", 0, 0); b.text:SetWidth(COL_W - 6); b.text:SetJustifyH("LEFT")
    if b.text.SetWordWrap then b.text:SetWordWrap(false) end
    b:SetScript("OnEnter", function(self)
        local c2 = self.char
        if not (GameTooltip and c2) then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(c2.name .. (c2.current and (" (" .. T("cl_you") .. ")") or ""), 1, 1, 1)
        GameTooltip:AddLine(string.format(T("cl_col_tip"), c2.dd, c2.dt, c2.wd, c2.wt), 0.85, 0.85, 0.85, true)
        if not c2.current and ns.FormatWhen then
            local ok, when = pcall(ns.FormatWhen, c2.t)
            if ok and type(when) == "string" then GameTooltip:AddLine(string.format(T("cl_seen"), when), 0.7, 0.7, 0.7) end
        end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    return b
end

local function CreateWindow()
    local frame = CreateFrame("Frame", "FarolChecklist", UIParent, ns.backdropTemplate)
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
    frame.lines, frame.heads = {}, {}
    for i = 1, MAX_LINES do frame.lines[i] = CreateLine(frame, i) end
    for c = 1, MAX_COLS do frame.heads[c] = CreateHead(frame, c) end
    frame.prev = CreateFrame("Button", "FarolChecklistPrev", frame, "UIPanelButtonTemplate")
    frame.prev:SetSize(28, 20); frame.prev:SetText("<")
    frame.prev:SetScript("OnClick", function() Checklist.ScrollCols(-1) end)
    frame.next = CreateFrame("Button", "FarolChecklistNext", frame, "UIPanelButtonTemplate")
    frame.next:SetSize(28, 20); frame.next:SetText(">")
    frame.next:SetScript("OnClick", function() Checklist.ScrollCols(1) end)
    frame.offText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.offText:SetJustifyH("LEFT"); frame.offText:SetJustifyV("TOP")
    frame.toggle = CreateFrame("Button", "FarolChecklistToggle", frame, "UIPanelButtonTemplate")
    frame.toggle:SetSize(190, 22)
    frame.toggle:SetScript("OnClick", function() Checklist.SetEnabled(not Checklist.Enabled()) end)
    frame.clear = CreateFrame("Button", "FarolChecklistClear", frame, "UIPanelButtonTemplate")
    frame.clear:SetSize(170, 22)
    frame.clear:SetScript("OnClick", function(self)
        if ns.ConfirmClick then ns.ConfirmClick(self, Checklist.CountChars(), "cl_clear_ask", Checklist.Clear)
        else Checklist.Clear() end
    end)
    frame.farolDetail = function(on) frame.farolInHub = on and true or false; pcall(Refresh) end
    frame.farolDetailSize = { 770, 530 }
    frame:SetScript("OnShow", function() pcall(Refresh) end)
    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseWheel", function(_, delta) Checklist.Scroll(-(tonumber(delta) or 0) * 3) end)
    frame:Hide()
    tinsert(UISpecialFrames, "FarolChecklist")
    ns.MakeToplevel(frame)
    return frame
end

local function HideAll(frame)
    for _, line in ipairs(frame.lines) do line:Hide() end
    for _, head in ipairs(frame.heads) do head:Hide() end
    frame.prev:Hide(); frame.next:Hide()
    frame.offText:Hide(); frame.toggle:Hide(); frame.clear:Hide()
    local K = Kit()
    if K then K.ShowPanels(frame, false) end
end

-- Linhas da grade: título das diárias, as diárias, título das semanais, as semanais.
local function Lines(grid)
    local lines = {}
    if #grid.daily > 0 then
        lines[#lines + 1] = { head = string.format(T("cl_daily"), Countdown(grid.daily_s)) }
        for _, row in ipairs(grid.daily) do lines[#lines + 1] = { row = row } end
    end
    if #grid.weekly > 0 then
        lines[#lines + 1] = { head = string.format(T("cl_weekly"), Countdown(grid.weekly_s)) }
        for _, row in ipairs(grid.weekly) do lines[#lines + 1] = { row = row } end
    end
    return lines
end

function Checklist.Scroll(step)
    offset = math.max(0, math.min(offset + (step or 0), math.max(0, lastLines - fit)))
    pcall(Refresh)
end

function Checklist.ScrollCols(step)
    colOffset = math.max(0, math.min(colOffset + (step or 0) * cols, math.max(0, lastCols - cols)))
    pcall(Refresh)
end

Refresh = function()
    if not window or not window:IsShown() then return end
    local frame = window
    local K = Kit()
    frame.title:SetText(T("cl_title"))
    if frame.farolInHub then frame.title:Hide() else frame.title:Show() end
    frame.toggle:SetText(T("cl_turn_on"))
    if not frame.clear.farolAsk then frame.clear:SetText(T("cl_clear")) end
    HideAll(frame)
    local top = frame.farolInHub and -10 or -44
    if not Checklist.Enabled() or not K then
        frame.offText:ClearAllPoints(); frame.offText:SetPoint("TOPLEFT", 30, top - 40); frame.offText:SetWidth(700)
        frame.offText:SetText(T("cl_off_text")); frame.offText:Show()
        if K then
            local p = K.Panel(frame, "off", 10, top, 750, 160)
            for _, part in ipairs(p.parts) do part:Show() end
            p.title:SetText(T("cl_off_title")); p.sub:SetText("")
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
    local grid = Checklist.Grid()
    local panel = K.Panel(frame, "grid", 10, top, W - 20, panelH)
    panel.title:SetText(T("cl_title"))
    panel.sub:SetText(T("cl_sub"))
    -- Colunas: quantas cabem; "<" ">" trocam a página de personagens.
    lastCols = #grid.chars
    cols = math.max(1, math.min(MAX_COLS, math.floor((W - 104 - NAME_W) / COL_W))) -- 64 px para "<" ">"
    colOffset = math.max(0, math.min(colOffset, math.max(0, lastCols - cols)))
    local x0 = 22
    local headY = top - 40
    if lastCols > cols then -- o subtítulo vira "personagens 1–5 de 13"
        panel.sub:SetText(string.format(T("cl_chars"), colOffset + 1, math.min(lastCols, colOffset + cols), lastCols))
        frame.prev:ClearAllPoints(); frame.prev:SetPoint("TOPLEFT", W - 84, headY); frame.prev:Show()
        frame.next:ClearAllPoints(); frame.next:SetPoint("TOPLEFT", W - 52, headY); frame.next:Show()
        if frame.prev.SetEnabled then frame.prev:SetEnabled(colOffset > 0) end
        if frame.next.SetEnabled then frame.next:SetEnabled(colOffset + cols < lastCols) end
    end
    for c = 1, cols do
        local ch = grid.chars[colOffset + c]
        local head = frame.heads[c]
        if ch then
            head.char = ch
            head:ClearAllPoints(); head:SetPoint("TOPLEFT", x0 + NAME_W + (c - 1) * COL_W, headY)
            local label = ch.current and T("cl_you") or ch.name
            Fit(head.text, label, COL_W - 8)
            head:Show()
        end
    end
    -- Linhas
    local lines = Lines(grid)
    lastLines = #lines
    fit = math.max(1, math.min(MAX_LINES, math.floor((panelH - 110) / LINE_H)))
    offset = math.max(0, math.min(offset, math.max(0, lastLines - fit)))
    local rowW = NAME_W + cols * COL_W
    for i = 1, fit do
        local item = lines[offset + i]
        local line = frame.lines[i]
        if item then
            line:ClearAllPoints(); line:SetPoint("TOPLEFT", x0 - 6, headY - 24 - (i - 1) * LINE_H)
            line:SetWidth(rowW)
            line.row, line.grid = item.row, grid
            for c = 1, MAX_COLS do line.cells[c]:SetText(""); line.cells[c]:Hide() end
            if item.head then
                line.head:SetWidth(rowW - 12)
                line.head:SetText(item.head); line.head:Show()
                line.name:SetText(""); line.name:Hide()
                line.count:SetText(""); line.count:Hide()
                line:EnableMouse(false)
            else
                line.head:SetText(""); line.head:Hide()
                local row = item.row
                line.name:SetWidth(NAME_W - 70)
                Fit(line.name, row.n, NAME_W - 70)
                line.count:SetText(string.format(T("cl_count"), row.done, row.used)); line.count:Show()
                for c = 1, cols do
                    if grid.chars[colOffset + c] then
                        line.cells[c]:SetText(CellText(row.cells[colOffset + c])); line.cells[c]:Show()
                    end
                end
                line:EnableMouse(true)
                line.name:Show()
            end
            line:Show()
        end
    end
    local shown = math.min(fit, #lines)
    local foot = ns.Dim(K.Text(frame, "foot", "GameFontHighlightSmall", 24, headY - 24 - shown * LINE_H - 10, W - 220))
    if foot.SetWordWrap then foot:SetWordWrap(true) end
    foot:SetText((#lines == 0 and (T("cl_empty") .. "\n") or "") .. T("cl_foot"))
    frame.clear:ClearAllPoints(); frame.clear:SetPoint("TOPLEFT", W - 190, top - panelH + 34); frame.clear:Show()
    -- 3.47: na Central, "Registro" e apagar ficam no cabeçalho da seção (Hub.UpdateHead usa este frame.clear)
    if frame.farolInHub then frame.clear:Hide() end
end

function Checklist.Refresh() if window and window:IsShown() then pcall(Refresh) end end

function Checklist.ToggleWindow()
    window = window or CreateWindow()
    if window:IsShown() then window:Hide() else window:Show() end
end

function Checklist.Open()
    window = window or CreateWindow()
    if not window:IsShown() then window:Show() else pcall(Refresh) end
end

---------------------------------------------------------------------------
-- Comando: /farol checklist [ligar|desligar|limpar]
---------------------------------------------------------------------------

local function PrintList()
    if not Checklist.Enabled() then Print(T("cl_off_hint")) return end
    local grid = Checklist.Grid()
    if grid.tasks == 0 then Print(T("cl_chat_none")) return end
    Print(string.format(T("cl_chat_head"), Countdown(grid.daily_s), Countdown(grid.weekly_s)))
    for i = 1, math.min(CHAT_MAX, #grid.chars) do
        local c = grid.chars[i]
        local name = c.current and (c.name .. " (" .. T("cl_you") .. ")") or c.name
        local text = string.format(T("cl_chat_line"), name, c.dd, c.dt, c.wd, c.wt)
        if #c.todo > 0 then text = text .. string.format(T("cl_chat_todo"), table.concat(c.todo, ", ")) end
        Print(text)
    end
end
Checklist.PrintList = PrintList

local clearAsk -- 2º "limpar" em até 10 s
function Checklist.Command(rest)
    local arg = string.lower(string.match(rest or "", "^%s*(%S*)") or "")
    if arg == "ligar" or arg == "on" then return Checklist.SetEnabled(true) end
    if arg == "desligar" or arg == "off" then return Checklist.SetEnabled(false) end
    if arg == "limpar" or arg == "clear" then
        local now = Clock() or 0
        local n = Checklist.CountChars()
        if n > 0 and not (clearAsk and now - clearAsk >= 0 and now - clearAsk <= 10) then
            clearAsk = now
            return Print(string.format(ns.TN("cl_clear_ask", n), n))
        end
        clearAsk = nil
        return Checklist.Clear()
    end
    if arg ~= "" then return Print(T("cl_usage")) end
    Checklist.Open() -- desligado, a janela mostra o "Ligar checklist"
    PrintList()
end

---------------------------------------------------------------------------
-- Eventos: anota ao entrar (o nome pode só chegar aqui) e ao sair.
---------------------------------------------------------------------------

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_LOGOUT")
events:SetScript("OnEvent", function()
    if Checklist.Enabled() then pcall(Checklist.Mirror) end
end)
