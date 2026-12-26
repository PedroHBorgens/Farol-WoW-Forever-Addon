--[[
  Farol — Primeiros passos / Getting started (3.36)

  Página da Central (estilo detalhado) que mostra, num lugar só, as funções que vêm DESLIGADAS (regra 8) e liga ou
  desliga cada uma com um clique, pelos mesmos caminhos do menu de opções (cada módulo grava e valida como sempre).
  Nada liga sozinho: só o clique do jogador muda alguma coisa. "Ligar o recomendado" liga cinco funções de uma vez e
  tem "Desfazer" (só na sessão). Abre sozinha uma única vez, na primeira abertura da Central numa instalação nova
  (FarolDB.startPending, gravado pelo Core); quem atualiza o Farol nunca a vê abrir sozinha.
  Só lê e mostra; nada é enviado e não há pedido ao servidor.
]]

local _, ns = ...

local Start = {}
ns.Start = Start

local W = 770                       -- largura da área da Central
local COL_W, GAP = 381, 8
local CARD_H, ROW_H, ROW_TOP = 210, 29, -31 -- 5 linhas por cartão (3.39); 6 desde a 3.64 (linhas de 29 px)
local INTRO_H = 66

local STRINGS = {
    pt = {
        hub_start      = "Funções",
        st_intro       = "Quase tudo vem desligado: você escolhe o que ligar. Ao ligar, a seção aparece na lateral.",
        st_count       = "%d de %d ligadas",
        st_on          = "ligado",
        st_off         = "desligado",
        st_turn_on     = "Ligar",
        st_turn_off    = "Desligar",
        st_g_central   = "Na Central",       st_g_central_sub = "janelas e registros",
        st_g_warn      = "Avisos e resumos", st_g_warn_sub = "na tela e no chat",
        st_g_bar       = "Barra e Início",   st_g_bar_sub = "mais itens em Configurações",
        st_g_general   = "Geral",            st_g_general_sub = "outras opções",
        st_combat      = "Registro de combate",      st_combat_d = "suas 50 últimas lutas",
        st_qrec        = "Missões concluídas",       st_qrec_d = "guarda o que você entrega",
        st_goals       = "Metas de ouro e nível",    st_goals_d = "quanto falta, no seu ritmo",
        st_keep        = "Lembretes dos guardados",  st_keep_d = "no comerciante e na hora",
        st_pause       = "Lembrete de pausa",        st_pause_d = "a cada %s min",
        st_water       = "Lembrete de beber água",   st_water_d = "a cada %s min",
        st_supply      = "Munição e reagentes",      st_supply_d = "quando estiverem acabando",
        st_qready      = "Missões prontas",          st_qready_d = "ao chegar na cidade",
        st_goldh       = "Ouro por hora",            st_goldh_d = "ritmo da sessão",
        st_xph         = "XP por hora",              st_xph_d = "e tempo até o nível",
        st_tasks       = "Tarefas do dia e semana",  st_tasks_d = "zeram sozinhas no reset",
        st_sources     = "De onde vem XP e ouro",    st_sources_d = "missões, monstros, saques",
        st_summary     = "Resumo ao entrar",         st_summary_d = "como foi a última sessão",
        st_colorblind  = "Cores para daltonismo",    st_colorblind_d = "azul, amarelo e laranja",
        st_bar_more    = "Mais itens e pacotes prontos em Configurações.",
        st_recommended = "Ligar o recomendado",
        st_rec_tip     = "Liga: ouro por hora, XP por hora, tarefas, missões prontas e o resumo ao entrar.",
        st_settings    = "Ir para Configurações",
        st_undo        = "Desfazer",
        st_rec_done_1  = "Ligada %d função recomendada.",
        st_rec_done    = "Ligadas %d funções recomendadas.",
        st_rec_none    = "As recomendadas já estão ligadas.",
        st_undone      = "Desfeito: as funções voltaram como estavam.",
        news_start     = "Primeiros passos: página nova da Central com as funções que vêm desligadas, para ligar com um clique (/farol central passos)",
    },
    en = {
        hub_start      = "Features",
        st_intro       = "Almost everything starts off: you choose what to turn on. Once on, it shows in the side bar.",
        st_count       = "%d of %d on",
        st_on          = "on",
        st_off         = "off",
        st_turn_on     = "Turn on",
        st_turn_off    = "Turn off",
        st_g_central   = "In the hub",       st_g_central_sub = "windows and logs",
        st_g_warn      = "Warnings and summaries", st_g_warn_sub = "on screen and in chat",
        st_g_bar       = "Bar and Home",     st_g_bar_sub = "more items in Settings",
        st_g_general   = "General",          st_g_general_sub = "other options",
        st_combat      = "Combat log",               st_combat_d = "your last 50 fights",
        st_qrec        = "Completed quests",         st_qrec_d = "keeps what you turn in",
        st_goals       = "Gold and level goals",     st_goals_d = "how much is left, at your pace",
        st_keep        = "Kept item reminders",      st_keep_d = "at vendors and when ready",
        st_pause       = "Break reminder",           st_pause_d = "every %s min",
        st_water       = "Drink water reminder",     st_water_d = "every %s min",
        st_supply      = "Ammo and reagents",        st_supply_d = "when they are running low",
        st_qready      = "Quests ready",             st_qready_d = "reminds you in town",
        st_goldh       = "Gold per hour",            st_goldh_d = "this session's pace",
        st_xph         = "XP per hour",              st_xph_d = "and time to level",
        st_tasks       = "Daily and weekly tasks",   st_tasks_d = "they reset on their own",
        st_sources     = "Where XP and gold come from", st_sources_d = "quests, monsters, loot",
        st_summary     = "Summary when you log in",  st_summary_d = "how your last session went",
        st_colorblind  = "Colorblind colors",        st_colorblind_d = "blue, yellow and orange",
        st_bar_more    = "More items and ready-made packs in Settings.",
        st_recommended = "Turn on the recommended",
        st_rec_tip     = "Turns on: gold per hour, XP per hour, tasks, quests ready and the login summary.",
        st_settings    = "Go to Settings",
        st_undo        = "Undo",
        st_rec_done_1  = "Turned on %d recommended feature.",
        st_rec_done    = "Turned on %d recommended features.",
        st_rec_none    = "The recommended features are already on.",
        st_undone      = "Undone: the features are back as they were.",
        news_start     = "Getting started: a new hub page with the features that start off, to turn on with one click (/farol hub start)",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function DB() return ns.GetDB and ns.GetDB() end
local function Warn(key) local db = DB() return db and type(db.warnings) == "table" and db.warnings[key] == true or false end
local function Item(key) local db = DB() return db and type(db.items) == "table" and db.items[key] == true or false end
local function Call(fn, ...) if type(fn) == "function" then pcall(fn, ...) end end
local function Mod(name) return ns[name] end

-- Intervalo do lembrete (15 a 240 min, validado pelo Warnings); leitura ruim = sem número.
local function Minutes(key)
    local db = DB()
    local v = db and type(db.warnings) == "table" and db.warnings[key .. "Min"]
    if type(v) ~= "number" or v ~= v or v < 1 or v > 1440 then return nil end
    return math.floor(v)
end

---------------------------------------------------------------------------
-- Funções da página. get() = ligada agora? set(valor) = liga/desliga pelo caminho do próprio módulo.
---------------------------------------------------------------------------

local function WarnFeature(id, icon, key, minutesKey)
    return { id = id, icon = icon,
        get = function() return Warn(key) end,
        set = function(v) if Mod("Warnings") then Call(ns.Warnings.SetEnabled, key, v) end end,
        minutes = minutesKey }
end

local function ItemFeature(id, icon, key)
    return { id = id, icon = icon,
        get = function() return Item(key) end,
        set = function(v) Call(ns.SetItemVisible, key, v) end }
end

local GROUPS = {
    { key = "central", list = {
        { id = "combat", icon = "Interface\\Icons\\Ability_DualWield",
          get = function() local db = DB() return db and db.combatLog == true or false end,
          set = function(v) if Mod("Combat") then Call(ns.Combat.SetEnabled, v) end end },
        { id = "qrec", icon = "Interface\\Icons\\INV_Misc_Book_08",
          get = function() local db = DB() return db and db.questRecord == true or false end,
          set = function(v) if Mod("Completed") then Call(ns.Completed.SetRecording, v) end end },
        { id = "keep", icon = "Interface\\Icons\\INV_Box_01",
          get = function() local db = DB() return db and db.keepMerchant == true and db.keepReady == true or false end,
          set = function(v)
              if not Mod("Keep") then return end
              local db = DB() or {}
              if (db.keepMerchant == true) ~= v then Call(ns.Keep.SetOption, "keepMerchant", v) end
              if (db.keepReady == true) ~= v then Call(ns.Keep.SetOption, "keepReady", v) end
          end },
        { id = "mail", icon = "Interface\\Icons\\INV_Letter_02", -- 3.42
          get = function() local db = DB() return db and db.mailLog == true or false end,
          set = function(v) if Mod("Mail") then Call(ns.Mail.SetEnabled, v) end end },
        { id = "recipes", icon = "Interface\\Icons\\INV_Misc_Book_11", -- 3.43
          get = function() local db = DB() return db and db.recipeLog == true or false end,
          set = function(v) if Mod("Recipes") then Call(ns.Recipes.SetEnabled, v) end end },
        { id = "checklist", icon = "Interface\\Icons\\INV_Misc_Note_04", -- 3.65: checklist da semana
          get = function() local db = DB() return db and db.checklist == true or false end,
          set = function(v) if Mod("Checklist") then Call(ns.Checklist.SetEnabled, v) end end },
    } },
    { key = "warn", list = {
        WarnFeature("pause", "Interface\\Icons\\Spell_Nature_Sleep", "pause", "pause"),
        WarnFeature("water", "Interface\\Icons\\INV_Drink_07", "water", "water"),
        { id = "supply", icon = "Interface\\Icons\\INV_Ammo_Arrow_02",
          get = function() return Warn("ammo") and Warn("reag") end,
          set = function(v)
              if not Mod("Warnings") then return end
              if Warn("ammo") ~= v then Call(ns.Warnings.SetEnabled, "ammo", v) end
              if Warn("reag") ~= v then Call(ns.Warnings.SetEnabled, "reag", v) end
          end },
        WarnFeature("qready", "Interface\\Icons\\INV_Misc_Note_01", "questReady"),
        { id = "week", icon = "Interface\\Icons\\INV_Misc_PocketWatch_01", -- 3.61: cartão "Sua semana" na Início
          get = function() local db = DB() return db and db.weekCard == true or false end,
          set = function(v) if Mod("Timeline") then Call(ns.Timeline.SetWeek, v) end end },
        { id = "records", icon = "Interface\\Icons\\INV_Misc_Trophy_03", -- 3.64: recordes pessoais
          get = function() local db = DB() return db and db.recordLog == true or false end,
          set = function(v) if Mod("Records") then Call(ns.Records.SetEnabled, v) end end },
    } },
    { key = "bar", list = {
        ItemFeature("goldh", "Interface\\Icons\\INV_Misc_Coin_01", "goldh"),
        ItemFeature("xph", "Interface\\Icons\\Spell_Holy_HolyBolt", "xph"),
        ItemFeature("tasks", "Interface\\Icons\\INV_Scroll_03", "tasks"),
        ItemFeature("goals", "Interface\\Icons\\Ability_Hunter_SniperShot", "goals"), -- 3.43: veio da Central (5 por cartão)
        { id = "who", icon = "Interface\\Icons\\INV_Misc_GroupNeedMore", -- 3.63: cartão "Quem jogar agora" na Início
          get = function() local db = DB() return db and db.whoCard == true or false end,
          set = function(v) if Mod("Who") then Call(ns.Who.SetEnabled, v) end end },
        { id = "trades", icon = "Interface\\Icons\\Trade_BlackSmithing", -- 3.66: profissões da conta
          get = function() local db = DB() return db and db.tradeLog == true or false end,
          set = function(v) if Mod("Trades") then Call(ns.Trades.SetEnabled, v) end end },
    } },
    { key = "general", list = {
        { id = "timeline", icon = "Interface\\Icons\\INV_Misc_Coin_03", -- 3.38
          get = function() local db = DB() return db and db.timeline == true or false end,
          set = function(v) if Mod("Timeline") then Call(ns.Timeline.SetEnabled, v) end end },
        { id = "sources", icon = "Interface\\Icons\\INV_Misc_Coin_02",
          get = function() local db = DB() return db and db.sources == true or false end,
          set = function(v) if Mod("Sources") then Call(ns.Sources.SetEnabled, v) end end },
        { id = "spend", icon = "Interface\\Icons\\INV_Misc_Coin_04", -- 3.68: para onde vai o ouro (estimativa)
          get = function() local db = DB() return db and db.spendLog == true or false end,
          set = function(v) if Mod("Spend") then Call(ns.Spend.SetEnabled, v) end end },
        { id = "summary", icon = "Interface\\Icons\\INV_Letter_15",
          get = function() local db = DB() return db and db.summary == true or false end,
          set = function(v) Call(ns.SetSummary, v) end },
        { id = "reps", icon = "Interface\\Icons\\INV_Misc_Ribbon_01", -- 3.41
          get = function() local db = DB() return db and db.repLog == true or false end,
          set = function(v) if Mod("Reputation") then Call(ns.Reputation.SetEnabled, v) end end },
        { id = "colorblind", icon = "Interface\\Icons\\INV_Misc_Gem_Variety_01",
          get = function() local db = DB() return db and db.colorblind == true or false end,
          set = function(v) Call(ns.SetColorblind, v) end },
    } },
}
Start.GROUPS = GROUPS
local BY_ID = {}
for _, group in ipairs(GROUPS) do for _, f in ipairs(group.list) do BY_ID[f.id] = f end end

-- "Ligar o recomendado" (aprovado pelo dono na prévia da 3.36): só liga, nunca desliga nada.
Start.RECOMMENDED = { "goldh", "xph", "tasks", "qready", "summary" }

local function State(f)
    local ok, on = pcall(f.get)
    return ok and on == true
end

function Start.IsOn(id) -- 3.40: a Busca na Central mostra "ligado" / "Ligar"
    local f = BY_ID[id]
    return f ~= nil and State(f)
end

function Start.Count()
    local on, total = 0, 0
    for _, group in ipairs(GROUPS) do
        for _, f in ipairs(group.list) do
            total = total + 1
            if State(f) then on = on + 1 end
        end
    end
    return on, total
end

local page        -- a página (criada pela Central)
local undo        -- { [id] = estado antes } do último "Ligar o recomendado" (só na sessão)

local function Changed()
    if ns.RefreshOptions then pcall(ns.RefreshOptions) end
    if ns.UpdateText then pcall(ns.UpdateText) end
    if page and page:IsShown() then Start.Refresh(page) end
end

function Start.Toggle(id)
    local f = BY_ID[id]
    if not f then return end
    Call(f.set, not State(f))
    Changed()
end

function Start.Recommended()
    local before, n = {}, 0
    for _, id in ipairs(Start.RECOMMENDED) do
        local f = BY_ID[id]
        if f and not State(f) then
            before[id] = false
            Call(f.set, true)
            n = n + 1
        end
    end
    if n == 0 then ns.Print(T("st_rec_none")) undo = nil
    else
        undo = before
        ns.Print(string.format(ns.TN and ns.TN("st_rec_done", n) or T("st_rec_done"), n))
    end
    Changed()
end

function Start.Undo()
    if not undo then return end
    local saved = undo
    undo = nil
    for id, value in pairs(saved) do
        local f = BY_ID[id]
        if f and State(f) ~= value then Call(f.set, value) end
    end
    ns.Print(T("st_undone"))
    Changed()
end

---------------------------------------------------------------------------
-- Página
---------------------------------------------------------------------------

local function Button(parent, name, width, onClick)
    local b = CreateFrame("Button", name, parent, "UIPanelButtonTemplate")
    b:SetSize(width, 22)
    b:SetScript("OnClick", onClick)
    return b
end

function Start.Build(p)
    page = p
    local Kit = ns.Hub.Kit
    p.intro = Kit.Card(p, 0, 0, W, INTRO_H)
    p.introText = p.intro:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    p.introText:SetPoint("TOPLEFT", 12, -32)
    p.introText:SetWidth(W - 24); p.introText:SetJustifyH("LEFT")
    if p.introText.SetWordWrap then p.introText:SetWordWrap(false) end
    p.bar = Kit.Bar(p.intro, "progress")
    p.count = ns.Dim(p.intro:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    p.count:SetPoint("TOPRIGHT", -12, -12); p.count:SetJustifyH("RIGHT")
    p.groups = {}
    p.rows = {}
    for gi, group in ipairs(GROUPS) do
        local x = ((gi - 1) % 2) * (COL_W + GAP)
        local y = -(INTRO_H + GAP) - math.floor((gi - 1) / 2) * (CARD_H + GAP)
        local card = Kit.Card(p, x, y, COL_W, CARD_H)
        card.key = group.key
        ns.Dim(card.sub)
        card.sub:SetFontObject("GameFontHighlightSmall")
        for ri, f in ipairs(group.list) do
            local ry = ROW_TOP - (ri - 1) * ROW_H
            local row = { f = f }
            row.icon = card:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(22, 22); row.icon:SetPoint("TOPLEFT", 12, ry - 4)
            row.icon:SetTexture(f.icon); row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            row.name = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            row.name:SetPoint("TOPLEFT", 42, ry - 2)
            row.name:SetWidth(COL_W - 42 - 100); row.name:SetJustifyH("LEFT")
            row.desc = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.desc:SetPoint("TOPLEFT", 42, ry - 18)
            row.desc:SetWidth(COL_W - 42 - 100); row.desc:SetJustifyH("LEFT")
            -- uma linha só (3.36): o teste de texto cortado mede; quebrar encostaria na linha de baixo
            if row.name.SetWordWrap then row.name:SetWordWrap(false); row.desc:SetWordWrap(false) end
            -- 3.46: interruptor (dourado = ligado); o clique segue o caminho de sempre (Start.Toggle)
            row.button = Kit.Toggle(card, "FarolStart_" .. f.id, function() Start.Toggle(f.id) end)
            row.button:SetPoint("TOPRIGHT", -12, ry - 4)
            p.rows[#p.rows + 1] = row
        end
        -- 3.63: com 5 linhas a dica não cabe embaixo; ela vira o subtítulo do cartão (st_g_bar_sub)
        if group.key == "bar" and #group.list < 5 then
            card.more = ns.Dim(card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
            card.more:SetPoint("TOPLEFT", 12, ROW_TOP - #group.list * ROW_H - 6)
            card.more:SetWidth(COL_W - 24); card.more:SetJustifyH("LEFT")
        end
        p.groups[gi] = card
    end
    p.rec = Button(p, "FarolStartRecommended", 190, function() Start.Recommended() end)
    p.rec:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(T("st_rec_tip"), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    p.rec:SetScript("OnLeave", function() GameTooltip:Hide() end)
    p.settings = Button(p, "FarolStartSettings", 170, function() if ns.Hub then ns.Hub.Select("settings") end end)
    -- 3.72: todos os comandos por assunto (página da Central fora da lateral)
    p.cmds = Button(p, "FarolStartCommands", 130, function() if ns.Hub then ns.Hub.Select("cmds") end end)
    p.cmds:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(T("hp_btn_tip"), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    p.cmds:SetScript("OnLeave", function() GameTooltip:Hide() end)
    Kit.Skin(p.cmds, "normal")
    p.undo = Button(p, "FarolStartUndo", 110, function() Start.Undo() end)
    Kit.Skin(p.rec, "primary"); Kit.Skin(p.settings, "normal"); Kit.Skin(p.undo, "normal")
    Start.Layout(p, W)
end

-- 3.57: na Central moderna a página ganha a área inteira. Com espaço para 4 cartões de 381 px, os 4 ficam lado a
-- lado; senão, 2 × 2 com cartões mais largos. Sem número válido = o tamanho de sempre (770 px, 2 × 2).
function Start.Layout(p, w)
    p = p or page
    if not p then return end
    w = tonumber(w)
    if not w or w ~= w or w < W or w > 1e5 then w = W end
    w = math.floor(w)
    p.W = w
    local cols = w >= 4 * COL_W + 3 * GAP and 4 or 2
    local cw = math.floor((w - (cols - 1) * GAP) / cols)
    local Kit = ns.Hub.Kit
    p.intro:SetWidth(w); p.introText:SetWidth(w - 24)
    for gi, card in ipairs(p.groups) do
        local x = ((gi - 1) % cols) * (cw + GAP)
        local y = -(INTRO_H + GAP) - math.floor((gi - 1) / cols) * (CARD_H + GAP)
        card:ClearAllPoints(); card:SetPoint("TOPLEFT", x, y); card:SetWidth(cw)
        if card.more then card.more:SetWidth(cw - 24) end
    end
    for _, row in ipairs(p.rows) do row.name:SetWidth(cw - 42 - 100); row.desc:SetWidth(cw - 42 - 100) end
    local lines = math.ceil(#p.groups / cols)
    local fy = -(INTRO_H + GAP) - lines * (CARD_H + GAP) - 2
    p.rec:ClearAllPoints(); p.rec:SetPoint("TOPLEFT", 0, fy)
    p.settings:ClearAllPoints(); p.settings:SetPoint("TOPLEFT", 198, fy)
    p.cmds:ClearAllPoints(); p.cmds:SetPoint("TOPLEFT", 376, fy)
    p.undo:ClearAllPoints(); p.undo:SetPoint("TOPLEFT", w - 110, fy)
    if ns.Hub.New and ns.Hub.New() then
        pcall(Kit.Look, p.intro, true)
        for _, card in ipairs(p.groups) do pcall(Kit.Look, card, true) end
    end
end

function Start.Refresh(p)
    p = p or page
    if not p then return end
    local Kit = ns.Hub.Kit
    p.intro.title:SetText(T("hub_start"))
    p.introText:SetText(T("st_intro"))
    local on, total = Start.Count()
    p.count:SetText(string.format(T("st_count"), on, total))
    local r, g, b = Kit.ColorOf(ns.C.good)
    Kit.SetBar(p.bar, 12, -52, (p.W or W) - 24, total > 0 and on / total or 0, true, r, g, b)
    for gi, group in ipairs(GROUPS) do
        local card = p.groups[gi]
        card.title:SetText(T("st_g_" .. group.key))
        card.sub:SetText(T("st_g_" .. group.key .. "_sub"))
        if card.more then card.more:SetText(T("st_bar_more")) end
    end
    for _, row in ipairs(p.rows) do
        local f = row.f
        local state = State(f)
        row.name:SetText(T("st_" .. f.id))
        local desc = T("st_" .. f.id .. "_d")
        if f.minutes then desc = string.format(desc, tostring(Minutes(f.minutes) or "--")) end
        local status = state and (ns.C.good .. T("st_on")) or (ns.C.dim .. T("st_off"))
        row.desc:SetText(status .. "|r · " .. ns.C.dim .. desc .. "|r")
        row.button:SetOn(state)
        row.button.farolTip = T("st_" .. f.id)
        if state then row.name:SetTextColor(1, 0.82, 0) else row.name:SetTextColor(0.92, 0.9, 0.84) end
    end
    p.rec:SetText(T("st_recommended"))
    p.settings:SetText(T("st_settings"))
    p.cmds:SetText(T("hp_btn"))
    p.undo:SetText(T("st_undo"))
    if undo then p.undo:Show() else p.undo:Hide() end
end

-- Abre sozinha só uma vez, na primeira abertura da Central de uma instalação nova (startPending, Core).
function Start.TakePending()
    local db = DB()
    if not (db and db.startPending == true) then return false end
    db.startPending = false
    return true
end
