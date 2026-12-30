--[[
  Farol — Primeiros passos / Getting started (3.36)

  Página da Central (estilo detalhado) que mostra, num lugar só, as funções que vêm DESLIGADAS (regra 8) e liga ou
  desliga cada uma com um clique, pelos mesmos caminhos do menu de opções (cada módulo grava e valida como sempre).
  Nada liga sozinho: só o clique do jogador muda alguma coisa. "Ligar o recomendado" liga cinco funções de uma vez e
  tem "Desfazer" (só na sessão). Abre sozinha uma única vez, na primeira abertura da Central numa instalação nova
  (FarolDB.startPending, gravado pelo Core); quem atualiza o Farol nunca a vê abrir sozinha.
  3.79: um assunto de cada vez (Start.GROUPS), com uma frase por função, onde ela aparece e "Abrir".
  Só lê e mostra; nada é enviado e não há pedido ao servidor.
]]

local _, ns = ...

local Start = {}
ns.Start = Start

local W = 770                       -- largura da área da Central
local GAP = 8
local CARD_H = 428                  -- cartão das funções (e a prévia do objetivo)
local ROW_H, ROW_TOP = 55, -34 -- até 7 linhas por assunto
local SIDE = 190                    -- coluna dos assuntos
local INTRO_H = 66

local STRINGS = {
    pt = {
        hub_start      = "Funções",
        st_intro       = "Quase tudo vem desligado: você escolhe.",
        st_count       = "%d de %d ligadas",
        st_on          = "ligado",
        st_turn_on     = "Ligar",
        st_turn_off    = "Desligar",
        st_combat      = "Registro de combate",
        st_qrec        = "Missões concluídas",
        st_goals       = "Metas de ouro e nível",
        st_keep        = "Lembretes dos guardados",
        st_pause       = "Lembrete de pausa",
        st_water       = "Lembrete de beber água",
        st_supply      = "Munição e reagentes",
        st_qready      = "Missões prontas",
        st_goldh       = "Ouro por hora",
        st_xph         = "XP por hora",
        st_tasks       = "Tarefas do dia e semana",
        st_sources     = "De onde vem XP e ouro",
        st_summary     = "Resumo ao entrar",
        st_colorblind  = "Cores para daltonismo",
        st_settings    = "Ir para Configurações",
        st_undo        = "Desfazer",
        st_undone      = "Desfeito: as funções voltaram como estavam.",
        -- 3.79: funções por assunto (frase inteira = go_why_*; onde aparece = st_w_*)
        st_s_chars = "Personagens", st_s_progress = "Progresso", st_s_gold = "Ouro", st_s_fight = "Lutas", st_s_day = "Dia a dia", st_s_general = "Geral",
        st_perf = "Desempenho", go_why_perf = "FPS, travadas, conexão e os addons que mais pesam.",
        st_subject     = "%s · %d de %d",
        st_open        = "Abrir",
        st_w_bar = "na barra", st_w_hub = "na Central", st_w_home = "na Início", st_w_warn = "aviso na tela",
        st_w_chat = "no chat", st_w_tip = "no tooltip da barra", st_w_all = "em todo o Farol",
        go_why_goals    = "Na barra: quanto falta para a sua meta de ouro ou de nível.",
        go_why_keep     = "Lembra os itens guardados no comerciante e quando já dá para usar.",
        go_why_pause    = "Lembra você de fazer uma pausa a cada %s minutos de jogo.",
        go_why_water    = "Lembra você de beber água a cada %s minutos de jogo.",
        go_why_colorblind = "Troca verde e vermelho por azul e laranja nos textos e barras.",
        news_subjects   = "Funções por assunto: a página Funções mostra um assunto de cada vez, com o que cada função faz e onde ela aparece",
        go_title       = "O que você quer do Farol?",
        go_level       = "Subir de nível",      go_level_d = "Acompanhe o ritmo do XP e não esqueça missões prontas.",
        go_gold        = "Juntar ouro",         go_gold_d = "Veja quanto entra, de onde vem e para onde vai.",
        go_chars       = "Vários personagens",  go_chars_d = "Saiba o que cada personagem tem e o que falta fazer.",
        go_fight       = "Masmorras e lutas",   go_fight_d = "Reveja suas lutas e entre com tudo em dia.",
        go_basic       = "Só o básico",         go_basic_d = "Um bom começo para qualquer jeito de jogar.",
        go_btn_tip     = "Mostra o que será ligado. Nada liga antes de você confirmar.",
        go_already     = "já ligada",
        go_apply       = "Ligar %d funções",    go_apply_1 = "Ligar %d função",
        go_back        = "Voltar",
        go_note        = "Só liga: nada que você já usa é desligado. Dá para desfazer.",
        go_all_on      = "Tudo deste objetivo já está ligado.",
        go_none        = "Escolha pelo menos uma função.",
        go_done        = "%s: %d funções ligadas (%s).",  go_done_1 = "%s: %d função ligada (%s).",
        go_done_all    = "%s: tudo já está ligado.",
        go_undo_hint   = "Para voltar: /farol objetivo desfazer",
        go_nothing     = "não há objetivo para desfazer.",
        go_list        = "o que você quer do Farol? Digite /farol objetivo e uma destas palavras:",
        go_w_level = "nivel", go_w_gold = "ouro", go_w_chars = "personagens", go_w_fight = "masmorras", go_w_basic = "basico",
        go_why_xph      = "Na barra: quanto XP você ganha por hora e quanto falta para o nível.",
        go_why_qready   = "Um aviso na cidade quando há missões prontas para entregar.",
        go_why_qrec     = "Guarda as missões que você entrega, com busca pelo nome.",
        go_why_summary  = "Ao entrar no jogo, conta no chat como foi a última sessão.",
        go_why_goldh    = "Na barra: quanto ouro você ganha por hora nesta sessão.",
        go_why_sources  = "Separa o que veio de missões, monstros, saques e comerciante.",
        go_why_spend    = "Estima seus gastos com consertos, compras, voos e outros.",
        go_why_timeline = "Um resumo por dia: ouro, níveis e masmorras, por até 90 dias.",
        go_why_week     = "Um cartão na Início com os últimos 7 dias. Usa a Linha do tempo.",
        go_why_mail     = "Lembra as cartas de cada personagem e quando elas expiram.",
        go_why_recipes  = "Mostra quem sabe fazer cada item e quais materiais faltam.",
        go_why_trades   = "As profissões de todos os personagens numa tabela só.",
        go_why_checklist = "As tarefas do dia e da semana de todos, numa grade.",
        go_why_who      = "Um cartão na Início com o personagem que tem mais coisa esperando.",
        go_why_combat   = "Suas 50 últimas lutas: dano, habilidades e quem acertou você.",
        go_why_supply   = "Avisa quando a munição ou os reagentes estão acabando.",
        go_why_records  = "Guarda seus melhores dias, masmorras e lutas.",
        go_why_reps     = "Quanto você ganhou com cada facção e quando chega o próximo nível.",
        go_why_tasks    = "Na barra: sua lista de tarefas, que zera sozinha no reset.",
        help_focus     = "  /farol objetivo [nivel||ouro||personagens||masmorras||basico||desfazer] - liga as funções para o seu jeito de jogar",
        news_focus     = "O que você quer do Farol? A página Funções agora tem objetivos (subir de nível, juntar ouro, vários personagens, masmorras e lutas): veja o que será ligado, escolha e confirme (também /farol objetivo)",
        news_start     = "Primeiros passos: página nova da Central com as funções que vêm desligadas, para ligar com um clique (/farol central passos)",
    },
    en = {
        hub_start      = "Features",
        st_intro       = "Almost everything starts off: you choose.",
        st_count       = "%d of %d on",
        st_on          = "on",
        st_turn_on     = "Turn on",
        st_turn_off    = "Turn off",
        st_combat      = "Combat log",
        st_qrec        = "Completed quests",
        st_goals       = "Gold and level goals",
        st_keep        = "Kept item reminders",
        st_pause       = "Break reminder",
        st_water       = "Drink water reminder",
        st_supply      = "Ammo and reagents",
        st_qready      = "Quests ready",
        st_goldh       = "Gold per hour",
        st_xph         = "XP per hour",
        st_tasks       = "Daily and weekly tasks",
        st_sources     = "Where XP and gold come from",
        st_summary     = "Summary when you log in",
        st_colorblind  = "Colorblind colors",
        st_settings    = "Go to Settings",
        st_undo        = "Undo",
        st_undone      = "Undone: the features are back as they were.",
        st_s_chars = "Characters", st_s_progress = "Progress", st_s_gold = "Gold", st_s_fight = "Fights", st_s_day = "Day to day", st_s_general = "General",
        st_perf = "Performance", go_why_perf = "FPS, freezes, connection and the heaviest addons.",
        st_subject     = "%s · %d of %d",
        st_open        = "Open",
        st_w_bar = "on the bar", st_w_hub = "in the hub", st_w_home = "on Home", st_w_warn = "warning on screen",
        st_w_chat = "in chat", st_w_tip = "in the bar tooltip", st_w_all = "all over Farol",
        go_why_goals    = "On the bar: how much is left for your gold or level goal.",
        go_why_keep     = "Reminds you of kept items at vendors and when you can use them.",
        go_why_pause    = "Reminds you to take a break every %s minutes of play.",
        go_why_water    = "Reminds you to drink water every %s minutes of play.",
        go_why_colorblind = "Swaps green and red for blue and orange in texts and bars.",
        news_subjects   = "Features by subject: the Features page shows one subject at a time, with what each feature does and where it appears",
        go_title       = "What do you want from Farol?",
        go_level       = "Level up",            go_level_d = "Follow your XP pace and never forget a ready quest.",
        go_gold        = "Make gold",           go_gold_d = "See how much comes in, from where, and where it goes.",
        go_chars       = "Many characters",     go_chars_d = "Know what each character has and still has to do.",
        go_fight       = "Dungeons, fights",    go_fight_d = "Look back at your fights and go in prepared.",
        go_basic       = "Just the basics",     go_basic_d = "A good start for any way of playing.",
        go_btn_tip     = "Shows what will be turned on. Nothing changes until you confirm.",
        go_already     = "already on",
        go_apply       = "Turn on %d features", go_apply_1 = "Turn on %d feature",
        go_back        = "Back",
        go_note        = "It only turns things on: nothing you use is turned off. You can undo.",
        go_all_on      = "Everything for this one is already on.",
        go_none        = "Choose at least one feature.",
        go_done        = "%s: %d features turned on (%s).",  go_done_1 = "%s: %d feature turned on (%s).",
        go_done_all    = "%s: everything is already on.",
        go_undo_hint   = "To go back: /farol focus undo",
        go_nothing     = "there is nothing to undo.",
        go_list        = "what do you want from Farol? Type /farol focus and one of these words:",
        go_w_level = "level", go_w_gold = "gold", go_w_chars = "characters", go_w_fight = "dungeons", go_w_basic = "basic",
        go_why_xph      = "On the bar: how much XP you gain per hour and what is left to level.",
        go_why_qready   = "A warning in town when you have quests ready to turn in.",
        go_why_qrec     = "Keeps the quests you turn in, with a search by name.",
        go_why_summary  = "When you log in, tells you in chat how the last session went.",
        go_why_goldh    = "On the bar: how much gold you make per hour this session.",
        go_why_sources  = "Splits what came from quests, monsters, loot and vendors.",
        go_why_spend    = "Estimates what you spend on repairs, purchases, flights and more.",
        go_why_timeline = "One summary per day: gold, levels and dungeons, for up to 90 days.",
        go_why_week     = "A Home card with your last 7 days. Uses the Timeline.",
        go_why_mail     = "Remembers each character's letters and when they expire.",
        go_why_recipes  = "Shows who can make each item and which materials are missing.",
        go_why_trades   = "The professions of all your characters in one table.",
        go_why_checklist = "Everyone's daily and weekly tasks in one grid.",
        go_why_who      = "A Home card with the character that has the most waiting.",
        go_why_combat   = "Your last 50 fights: damage, abilities and who hit you.",
        go_why_supply   = "Warns you when ammo or reagents are running low.",
        go_why_records  = "Keeps your best days, dungeons and fights.",
        go_why_reps     = "How much you gained with each faction and when the next level comes.",
        go_why_tasks    = "On the bar: your task list, which resets on its own.",
        help_focus     = "  /farol focus [level||gold||characters||dungeons||basic||undo] - turns on the features for your way of playing",
        news_focus     = "What do you want from Farol? The Features page now has goals (level up, make gold, many characters, dungeons and fights): see what will be turned on, choose and confirm (also /farol focus)",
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

local FEATURES = {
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
        WarnFeature("pause", "Interface\\Icons\\Spell_Nature_Sleep", "pause", "pause"),
        WarnFeature("water", "Interface\\Icons\\INV_Drink_07", "water", "water"),
        { id = "supply", icon = "Interface\\Icons\\INV_Ammo_Arrow_02",
          get = function() return Warn("ammo") and Warn("reag") end,
          set = function(v)
              if not Mod("Warnings") then return end
              if Warn("ammo") ~= v then Call(ns.Warnings.SetEnabled, "ammo", v) end
              if Warn("reag") ~= v then Call(ns.Warnings.SetEnabled, "reag", v) end
          end,
          -- 3.73: são dois avisos; o Desfazer devolve cada um como estava (um deles podia já estar ligado)
          save = function() return { ammo = Warn("ammo"), reag = Warn("reag") } end,
          load = function(old)
              if not Mod("Warnings") then return end
              for _, key in ipairs({ "ammo", "reag" }) do
                  if Warn(key) ~= old[key] then Call(ns.Warnings.SetEnabled, key, old[key]) end
              end
          end },
        WarnFeature("qready", "Interface\\Icons\\INV_Misc_Note_01", "questReady"),
        { id = "week", icon = "Interface\\Icons\\INV_Misc_PocketWatch_01", -- 3.61: cartão "Sua semana" na Início
          get = function() local db = DB() return db and db.weekCard == true or false end,
          set = function(v) if Mod("Timeline") then Call(ns.Timeline.SetWeek, v) end end },
        { id = "records", icon = "Interface\\Icons\\INV_Crown_01", -- 3.64: recordes pessoais
          get = function() local db = DB() return db and db.recordLog == true or false end,
          set = function(v) if Mod("Records") then Call(ns.Records.SetEnabled, v) end end },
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
        { id = "timeline", icon = "Interface\\Icons\\INV_Misc_Coin_03", -- 3.38
          get = function() local db = DB() return db and db.timeline == true or false end,
          set = function(v) if Mod("Timeline") then Call(ns.Timeline.SetEnabled, v) end end },
        { id = "sources", icon = "Interface\\Icons\\INV_Misc_Coin_02",
          get = function() local db = DB() return db and db.sources == true or false end,
          set = function(v) if Mod("Sources") then Call(ns.Sources.SetEnabled, v) end end },
        { id = "spend", icon = "Interface\\Icons\\INV_Misc_Coin_04", -- 3.68: para onde vai o ouro (estimativa)
          get = function() local db = DB() return db and db.spendLog == true or false end,
          set = function(v) if Mod("Spend") then Call(ns.Spend.SetEnabled, v) end end },
        { id = "perf", icon = "Interface\\Icons\\INV_Gizmo_02", -- 3.88: como o jogo está rodando
          get = function() local db = DB() return db and db.perfLog == true or false end,
          set = function(v) if Mod("Perf") then Call(ns.Perf.SetEnabled, v) end end },
        { id = "summary", icon = "Interface\\Icons\\INV_Letter_15",
          get = function() local db = DB() return db and db.summary == true or false end,
          set = function(v) Call(ns.SetSummary, v) end },
        { id = "reps", icon = "Interface\\Icons\\INV_Misc_Ribbon_01", -- 3.41
          get = function() local db = DB() return db and db.repLog == true or false end,
          set = function(v) if Mod("Reputation") then Call(ns.Reputation.SetEnabled, v) end end },
        { id = "colorblind", icon = "Interface\\Icons\\INV_Misc_Gem_Variety_01",
          get = function() local db = DB() return db and db.colorblind == true or false end,
          set = function(v) Call(ns.SetColorblind, v) end },
}
local BY_ID = {}
for _, f in ipairs(FEATURES) do BY_ID[f.id] = f end
-- Assuntos (3.79, aprovado pelo dono): { função, onde aparece (st_w_*), seção do botão "Abrir" }. Função nova entra em
-- FEATURES e num assunto (no máximo 7 por assunto; tests/test_start.lua confere) e ganha a frase go_why_<id>.
local SUBJECTS = {
    { "chars", { { "who", "home", "home" }, { "trades", "hub", "trades" }, { "recipes", "hub", "recipes" },
        { "mail", "hub", "mail" }, { "reps", "hub", "reps" } } },
    { "progress", { { "xph", "bar" }, { "goals", "bar", "goals" }, { "qrec", "hub", "quests" }, { "qready", "warn" },
        { "timeline", "hub", "timeline" }, { "week", "home", "home" } } },
    { "gold", { { "goldh", "bar" }, { "sources", "tip" }, { "spend", "hub", "spend" } } },
    { "fight", { { "combat", "hub", "combat" }, { "supply", "warn" }, { "records", "home", "home" } } },
    { "day", { { "tasks", "bar", "tasks" }, { "checklist", "hub", "checklist" }, { "keep", "warn", "keep" },
        { "pause", "warn" }, { "water", "warn" }, { "summary", "chat" } } },
    { "general", { { "perf", "hub", "perf" }, { "colorblind", "all" } } }, -- 3.88
}
local GROUPS = {}
for i, subject in ipairs(SUBJECTS) do
    local group = { key = subject[1], list = {} }
    for n, entry in ipairs(subject[2]) do
        local f = BY_ID[entry[1]]
        f.where, f.open, f.subject = entry[2], entry[3], i
        group.list[n] = f
    end
    GROUPS[i] = group
end
Start.GROUPS, Start.FEATURES = GROUPS, FEATURES

-- Objetivos (3.73, aprovado pelo dono): o jeito de jogar escolhe as funções. Só ligam, nunca desligam nada, e só
-- depois da prévia confirmada. "basic" é o antigo "Ligar o recomendado" (3.36).
Start.GOALS = {
    { key = "level", list = { "xph", "qready", "qrec", "summary" } },
    { key = "gold", list = { "goldh", "sources", "spend", "timeline", "week" } },
    { key = "chars", list = { "mail", "recipes", "trades", "checklist", "who" } },
    { key = "fight", list = { "combat", "supply", "records", "reps" } },
    { key = "basic", list = { "goldh", "xph", "tasks", "qready", "summary" } },
}
local GOAL = {}
for _, goal in ipairs(Start.GOALS) do GOAL[goal.key] = goal end
-- Palavras do /farol objetivo (PT e EN)
Start.GOAL_WORDS = { nivel = "level", level = "level", upar = "level", upando = "level", leveling = "level",
    ouro = "gold", gold = "gold", personagens = "chars", characters = "chars", alts = "chars",
    masmorras = "fight", masmorra = "fight", lutas = "fight", dungeons = "fight", dungeon = "fight", fights = "fight",
    basico = "basic", basic = "basic", basics = "basic", desfazer = "undo", undo = "undo" }

local function State(f)
    local ok, on = pcall(f.get)
    return ok and on == true
end

function Start.IsOn(id) -- 3.40: a Busca na Central mostra "ligado" / "Ligar"
    local f = BY_ID[id]
    return f ~= nil and State(f)
end

-- A frase da função (com os minutos do lembrete, quando ela tem um).
function Start.Why(id)
    local f, text = BY_ID[id], T("go_why_" .. id)
    if f and f.minutes then text = string.format(text, tostring(Minutes(f.minutes) or "--")) end
    return text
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
local undo        -- { [id] = estado antes } do último objetivo aplicado (só na sessão)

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

-- Liga as funções do objetivo que estão desligadas; skip = { [id] = true } (as desmarcadas na prévia).
-- Devolve quantas ligou. Uma função pode ligar outra (Sua semana liga a Linha do tempo): compara tudo antes e depois.
function Start.Apply(key, skip)
    local goal = GOAL[key]
    if not goal then return 0 end
    local before = {}
    for id, f in pairs(BY_ID) do before[id] = { on = State(f), old = f.save and f.save() or nil } end
    for _, id in ipairs(goal.list) do
        if not before[id].on and not (skip and skip[id]) then Call(BY_ID[id].set, true) end
    end
    local changed, names = {}, {}
    for _, group in ipairs(GROUPS) do
        for _, f in ipairs(group.list) do
            if State(f) and not before[f.id].on then
                changed[f.id] = before[f.id]
                names[#names + 1] = T("st_" .. f.id)
            end
        end
    end
    if #names == 0 then
        ns.Print(string.format(T("go_done_all"), T("go_" .. key)))
    else
        undo = changed
        ns.Print(string.format(ns.TN("go_done", #names), T("go_" .. key), #names, table.concat(names, ", ")))
        ns.Print(T("go_undo_hint"))
    end
    Changed()
    return #names
end

function Start.Undo()
    if not undo then return false end
    local saved = undo
    undo = nil
    for id, was in pairs(saved) do
        local f = BY_ID[id]
        if f and State(f) then -- o que o jogador já desligou por conta própria fica como está
            if f.load and was.old then Call(f.load, was.old) else Call(f.set, false) end
        end
    end
    ns.Print(T("st_undone"))
    Changed()
    return true
end

-- /farol objetivo [palavra]
function Start.GoalCommand(rest)
    local word = string.match(rest or "", "^%s*(%S*)") or ""
    word = ns.Search and ns.Search.Fold and ns.Search.Fold(word) or string.lower(word)
    local key = Start.GOAL_WORDS[word]
    if key == "undo" then
        if not Start.Undo() then ns.Print(T("go_nothing")) end
    elseif key then
        Start.Apply(key)
    else
        ns.Print(T("go_list"))
        for _, goal in ipairs(Start.GOALS) do
            local names = {}
            for _, id in ipairs(goal.list) do names[#names + 1] = T("st_" .. id) end
            ns.Print("  " .. T("go_w_" .. goal.key) .. " - " .. table.concat(names, ", "))
        end
    end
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
    p.goals = {}
    for i, goal in ipairs(Start.GOALS) do
        local b = Button(p.intro, "FarolStartGoal_" .. goal.key, 144, function() Start.Pick(goal.key) end)
        b:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:AddLine(T("go_" .. goal.key .. "_d"), 1, 0.82, 0, true)
            GameTooltip:AddLine(T("go_btn_tip"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        b.key = goal.key
        p.goals[i] = b
    end
    p.bar = Kit.Bar(p.intro, "progress")
    p.count = ns.Dim(p.intro:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    p.count:SetPoint("TOPRIGHT", -12, -12); p.count:SetJustifyH("RIGHT")
    -- 3.79: assuntos à esquerda; à direita só as funções do assunto aberto (uma linha por função, criadas uma vez).
    local card = Kit.Card(p, 0, -(INTRO_H + GAP), W, CARD_H)
    p.card = card
    p.subjects, p.rows = {}, {}
    p.subject = p.subject or 1
    for g in ipairs(GROUPS) do
        local b = Button(card, "FarolStartSubject" .. g, SIDE, function() Start.SetSubject(g) end)
        b:SetHeight(26); b:SetPoint("TOPLEFT", 12, ROW_TOP - 4 - (g - 1) * 32)
        p.subjects[g] = b
    end
    for _, f in ipairs(FEATURES) do
        local row = { f = f }
        row.icon = card:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(30, 30); row.icon:SetTexture(f.icon); row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        row.name = card:CreateFontString(nil, "OVERLAY", "GameFontNormal"); row.name:SetJustifyH("LEFT")
        row.where = ns.Dim(card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")); row.where:SetJustifyH("LEFT")
        row.where:SetPoint("LEFT", row.name, "RIGHT", 6, 0)
        row.desc = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.desc:SetJustifyH("LEFT"); row.desc:SetJustifyV("TOP")
        -- 3.46: interruptor (dourado = ligado); o clique segue o caminho de sempre (Start.Toggle)
        row.button = Kit.Toggle(card, "FarolStart_" .. f.id, function() Start.Toggle(f.id) end)
        if f.open then
            row.open = Button(card, "FarolStartOpen_" .. f.id, 64, function() ns.Hub.Select(f.open) end)
            row.open:SetPoint("RIGHT", row.button, "LEFT", -8, 0); Kit.Skin(row.open, "normal")
        end
        p.rows[#p.rows + 1] = row
    end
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
    -- 3.89: o que mudou no Farol (página da Central fora da lateral)
    p.news = Button(p, "FarolStartNews", 130, function() if ns.News then ns.News.Open() end end)
    p.news:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(T("nw_btn_tip"), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    p.news:SetScript("OnLeave", function() GameTooltip:Hide() end)
    Kit.Skin(p.news, "normal")
    p.undo = Button(p, "FarolStartUndo", 110, function() Start.Undo() end)
    Kit.Skin(p.settings, "normal"); Kit.Skin(p.undo, "normal")
    p.introText = ns.Dim(p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    p.introText:SetPoint("LEFT", p.news, "RIGHT", 12, 0); p.introText:SetJustifyH("LEFT")
    Start.BuildPick(p)
    p:SetScript("OnHide", function() p.pick = nil end) -- outra seção = fecha a prévia
    Start.Layout(p, W)
end

-- Prévia do objetivo (3.73): ocupa o lugar dos 4 cartões até confirmar ou voltar. Nada liga antes do "Ligar N".
local PICK_ROW, PICK_TOP, PICK_MAX = 56, -64, 5
function Start.BuildPick(p)
    local Kit = ns.Hub.Kit
    local c = Kit.Card(p, 0, -(INTRO_H + GAP), W, CARD_H)
    p.preview = c
    c.about = c:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    c.about:SetPoint("TOPLEFT", 12, -38); c.about:SetJustifyH("LEFT")
    c.rows = {}
    for i = 1, PICK_MAX do
        local y = PICK_TOP - (i - 1) * PICK_ROW
        local row = {}
        row.icon = c:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(32, 32); row.icon:SetPoint("TOPLEFT", 16, y - 6); row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        row.name = c:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        row.name:SetPoint("TOPLEFT", 60, y - 6); row.name:SetJustifyH("LEFT")
        row.why = ns.Dim(c:CreateFontString(nil, "OVERLAY", "GameFontHighlight"))
        row.why:SetPoint("TOPLEFT", 60, y - 25); row.why:SetJustifyH("LEFT")
        if row.name.SetWordWrap then row.name:SetWordWrap(false); row.why:SetWordWrap(false) end
        row.already = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.already:SetPoint("TOPRIGHT", -16, y - 14); row.already:SetJustifyH("RIGHT")
        row.button = Kit.Toggle(c, "FarolStartPick" .. i, function(value)
            if not p.pick or not row.id then return end
            p.pick.skip[row.id] = not value or nil
            Start.Refresh(p)
        end)
        row.button:SetPoint("TOPRIGHT", -16, y - 12)
        c.rows[i] = row
    end
    c.apply = Button(c, "FarolStartPickApply", 180, function()
        local pick = p.pick
        if not pick then return end
        p.pick = nil
        if Start.Apply(pick.key, pick.skip) == 0 then Start.Refresh(p) end
    end)
    c.apply:SetPoint("BOTTOMLEFT", 16, 14)
    c.back = Button(c, "FarolStartPickBack", 110, function() p.pick = nil; Start.Refresh(p) end)
    Kit.Skin(c.apply, "primary"); Kit.Skin(c.back, "normal")
    c.note = ns.Dim(c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    c.note:SetPoint("LEFT", c.back, "RIGHT", 12, 0); c.note:SetJustifyH("LEFT")
    c:Hide()
end

-- Assunto aberto (só na sessão); Focus = o assunto de uma função (destino da Busca).
function Start.SetSubject(g)
    if not page or not GROUPS[g] then return end
    page.subject, page.pick = g, nil
    Start.Refresh(page)
end
function Start.Focus(id)
    if BY_ID[id] then Start.SetSubject(BY_ID[id].subject) end
end

-- Abre a prévia do objetivo; clicar de novo no mesmo fecha.
function Start.Pick(key)
    if not page or not GOAL[key] then return end
    if page.pick and page.pick.key == key then page.pick = nil else page.pick = { key = key, skip = {} } end
    Start.Refresh(page)
end

local function RefreshPick(p)
    local c, pick = p.preview, p.pick
    local open = pick ~= nil
    if open then p.card:Hide() else p.card:Show() end
    for _, x in ipairs({ p.settings, p.cmds, p.news, p.introText }) do if open then x:Hide() else x:Show() end end
    if not open then c:Hide() return end
    c:Show()
    local goal, n, on = GOAL[pick.key], 0, 0
    c.title:SetText(T("go_" .. pick.key)); c.about:SetText(T("go_" .. pick.key .. "_d"))
    for i, row in ipairs(c.rows) do
        local id = goal.list[i]
        local f = id and BY_ID[id]
        row.id = id
        for _, x in ipairs({ row.icon, row.name, row.why }) do if f then x:Show() else x:Hide() end end
        row.button:Hide(); row.already:Hide()
        if f then
            row.icon:SetTexture(f.icon)
            row.name:SetText(T("st_" .. id)); row.why:SetText(Start.Why(id))
            if State(f) then
                on = on + 1
                row.already:SetText(ns.C.good .. T("go_already") .. "|r"); row.already:Show()
            else
                local want = not pick.skip[id]
                if want then n = n + 1 end
                row.button.farolTip = T("st_" .. id); row.button:SetOn(want); row.button:Show()
            end
        end
    end
    c.sub:SetText(string.format(T("st_count"), on, #goal.list))
    c.back:ClearAllPoints()
    if n > 0 then
        c.apply:SetText(string.format(ns.TN("go_apply", n), n)); c.apply:Show()
        c.back:SetPoint("LEFT", c.apply, "RIGHT", 8, 0)
    else
        c.apply:Hide(); c.back:SetPoint("BOTTOMLEFT", 16, 14)
    end
    c.back:SetText(T("go_back"))
    c.note:SetText(T(n > 0 and "go_note" or on == #goal.list and "go_all_on" or "go_none"))
end

-- 3.57: na Central moderna a página ganha a área inteira: com espaço, as funções vão em 2 colunas. Sem número válido =
-- o tamanho de sempre (770 px, 1 coluna).
function Start.Layout(p, w)
    p = p or page
    if not p then return end
    w = tonumber(w)
    if not w or w ~= w or w < W or w > 1e5 then w = W end
    w = math.floor(w)
    p.W = w
    local left = 12 + SIDE + 16
    local cols = w - left >= 1000 and 2 or 1
    local cw = math.floor((w - left - 12 - (cols - 1) * 24) / cols)
    local Kit = ns.Hub.Kit
    p.intro:SetWidth(w); p.preview:SetWidth(w)
    for _, row in ipairs(p.preview.rows) do row.name:SetWidth(w - 60 - 134); row.why:SetWidth(w - 60 - 134) end
    local gw = math.floor((w - 24 - (#p.goals - 1) * 6) / #p.goals)
    for i, b in ipairs(p.goals) do
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", 12 + (i - 1) * (gw + 6), -31); b:SetWidth(gw)
    end
    p.card:SetWidth(w)
    p.cols = cols
    for _, group in ipairs(GROUPS) do
        for i, f in ipairs(group.list) do
            for _, row in ipairs(p.rows) do
                if row.f == f then
                    local x = left + ((i - 1) % cols) * (cw + 24)
                    local y = ROW_TOP - math.floor((i - 1) / cols) * ROW_H
                    row.icon:ClearAllPoints(); row.icon:SetPoint("TOPLEFT", x, y - 8)
                    row.name:ClearAllPoints(); row.name:SetPoint("TOPLEFT", x + 40, y - 6)
                    row.desc:ClearAllPoints(); row.desc:SetPoint("TOPLEFT", x + 40, y - 23); row.desc:SetWidth(cw - 40 - 86 - Kit.ToggleW())
                    row.button:ClearAllPoints(); row.button:SetPoint("TOPLEFT", x + cw - Kit.ToggleW(), y - 12)
                end
            end
        end
    end
    local fy = -(INTRO_H + GAP) - CARD_H - GAP - 2
    p.settings:ClearAllPoints(); p.settings:SetPoint("TOPLEFT", 0, fy)
    p.cmds:ClearAllPoints(); p.cmds:SetPoint("TOPLEFT", 178, fy)
    p.news:ClearAllPoints(); p.news:SetPoint("TOPLEFT", 316, fy)
    p.undo:ClearAllPoints(); p.undo:SetPoint("TOPLEFT", w - 110, fy)
    if ns.Hub.New and ns.Hub.New() then
        pcall(Kit.Look, p.intro, true); pcall(Kit.Look, p.preview, true)
        pcall(Kit.Look, p.card, true)
    end
end

function Start.Refresh(p)
    p = p or page
    if not p then return end
    local Kit = ns.Hub.Kit
    p.intro.title:SetText(T("go_title"))
    p.introText:SetText(T("st_intro"))
    local on, total = Start.Count()
    p.count:SetText(string.format(T("st_count"), on, total))
    local r, g, b = Kit.ColorOf(ns.C.good)
    Kit.SetBar(p.bar, 12, -57, (p.W or W) - 24, total > 0 and on / total or 0, true, r, g, b)
    p.card.title:SetText(T("hub_start"))
    for gi, group in ipairs(GROUPS) do
        local n = 0
        for _, f in ipairs(group.list) do if State(f) then n = n + 1 end end
        p.subjects[gi]:SetText(string.format(T("st_subject"), T("st_s_" .. group.key), n, #group.list))
        Kit.Skin(p.subjects[gi], gi == p.subject and "primary" or "normal")
    end
    for _, row in ipairs(p.rows) do
        local f = row.f
        local state, open = State(f), f.subject == p.subject
        row.name:SetText(T("st_" .. f.id))
        row.where:SetText("· " .. T("st_w_" .. f.where))
        row.desc:SetText(Start.Why(f.id))
        row.button:SetOn(state)
        row.button.farolTip = T("st_" .. f.id)
        if state then row.name:SetTextColor(1, 0.82, 0) else row.name:SetTextColor(0.92, 0.9, 0.84) end
        for _, x in ipairs({ row.icon, row.name, row.where, row.desc, row.button }) do if open then x:Show() else x:Hide() end end
        if row.open then
            row.open:SetText(T("st_open"))
            if open and state then row.open:Show() else row.open:Hide() end
        end
    end
    for _, b in ipairs(p.goals) do
        b:SetText(T("go_" .. b.key))
        Kit.Skin(b, p.pick and p.pick.key == b.key and "primary" or "normal")
    end
    p.settings:SetText(T("st_settings"))
    p.cmds:SetText(T("hp_btn")); p.news:SetText(T("hub_news"))
    p.undo:SetText(T("st_undo"))
    if undo and not p.pick then p.undo:Show() else p.undo:Hide() end
    RefreshPick(p)
    if undo then p.introText:Hide() end -- 3.89: com o Desfazer não há lugar para a frase
end

-- Abre sozinha só uma vez, na primeira abertura da Central de uma instalação nova (startPending, Core).
function Start.TakePending()
    local db = DB()
    if not (db and db.startPending == true) then return false end
    db.startPending = false
    return true
end
