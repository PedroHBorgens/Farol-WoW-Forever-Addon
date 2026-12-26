--[[
  Farol — barra de informações para WoW Forever (não oficial, não afiliado à Blizzard)
  Painel na tela com FPS, latência, memória, coordenadas, zona, velocidade, durabilidade, bolsas,
  ouro, ouro da sessão, XP, horário, tempo de sessão, amigos e guilda — você escolhe o que aparece.
  On-screen info bar with selectable items. (PT / EN)

  Princípios de segurança deste addon:
    * Não usa loadstring/RunScript nem executa código vindo de chat, arquivos ou outros jogadores.
    * Não envia nem recebe mensagens de addon (SendAddonMessage) — nenhum dado sai do seu cliente.
    * Não automatiza ações de jogo (nada de bot); apenas LÊ informações e as mostra.
    * Só grava posição, idioma e itens visíveis em SavedVariables, e valida esses dados ao carregar.
    * Cada leitura de dados é isolada (pcall): se o jogo bloquear algo, aparece "--", nunca um erro.
]]

local ADDON_NAME, ns = ... -- ns: tabela compartilhada com Alarm.lua
local ICON = "|TInterface\\AddOns\\Farol\\Media\\Farol:16:16|t" -- ícone do addon (Media/Farol.tga)
local PREFIX = "|cff33ccffFarol|r: "
local UPDATE_INTERVAL = 1 -- segundos entre atualizações do painel (3.59: era 0,5)

-- Itens da barra, na ordem em que aparecem.
local ITEM_ORDER = {
    "fps", "ms", "mem", "coords", "zone", "speed", "hearth", "durab", "bags", "junk", "ammo", "keep",
    "gold", "session", "goldh", "xp", "xph", "rep", "prof", "goals", "farm", "quests", "qdone", "clock", "reset", "tasks", "notes", "playtime", "run", "friends", "guild",
}

-- Visível por padrão? Os itens originais vêm ligados; os novos, desligados (ative no menu).
local ITEM_DEFAULTS = {
    fps = true, ms = true, coords = true, zone = true, durab = true, gold = true,
    hearth = true, -- aprovado pelo dono (3.10): só em instalação nova; quem já usa recebe desligado
    mem = false, speed = false, bags = false, session = false, xp = false,
    goldh = false, xph = false, rep = false, prof = false, goals = false, farm = false, quests = false, qdone = false, junk = false, ammo = false, keep = false,
    clock = false, reset = false, tasks = false, notes = false, playtime = false, run = false, friends = false, guild = false,
}

-- Nomes aceitos nos comandos /farol show|hide (português e inglês).
local ITEM_ALIASES = {
    fps = "fps",
    ms = "ms", ping = "ms", latencia = "ms", latency = "ms",
    mem = "mem", memoria = "mem", memory = "mem",
    coords = "coords", coord = "coords", coordenadas = "coords", coordinates = "coords",
    zona = "zone", zone = "zone",
    vel = "speed", velocidade = "speed", speed = "speed",
    regresso = "hearth", pedra = "hearth", hearth = "hearth", hearthstone = "hearth",
    durab = "durab", dur = "durab", durabilidade = "durab", durability = "durab",
    bolsas = "bags", bags = "bags", bolsa = "bags", bag = "bags",
    ouro = "gold", gold = "gold",
    sessao = "session", session = "session",
    xph = "xph", xphora = "xph", xpperhour = "xph",
    ouroh = "goldh", ourohora = "goldh", goldh = "goldh", goldperhour = "goldh",
    rep = "rep", reputacao = "rep", reputation = "rep", faccao = "rep", faction = "rep",
    prof = "prof", profissao = "prof", profissoes = "prof", profession = "prof", professions = "prof",
    lixo = "junk", junk = "junk", cinza = "junk", cinzas = "junk", gray = "junk", grey = "junk",
    municao = "ammo", ammo = "ammo", reagentes = "ammo", reagents = "ammo", reagente = "ammo",
    xp = "xp", experiencia = "xp", experience = "xp",
    hora = "clock", horario = "clock", relogio = "clock", clock = "clock", time = "clock",
    reset = "reset", resets = "reset", reinicio = "reset",
    tarefas = "tasks", tarefa = "tasks", tasks = "tasks", task = "tasks", todo = "tasks",
    notas = "notes", nota = "notes", notes = "notes", note = "notes", anotacoes = "notes", bloco = "notes",
    guardados = "keep", guardado = "keep", keep = "keep", kept = "keep",
    metas = "goals", meta = "goals", goals = "goals", goal = "goals", objetivo = "goals",
    farm = "farm", farmar = "farm", coleta = "farm",
    missoes = "quests", missao = "quests", quests = "quests", quest = "quests", diario = "quests",
    concluidas = "qdone", concluida = "qdone", completed = "qdone", completas = "qdone", qdone = "qdone",
    masmorra = "run", masmorras = "run", dungeon = "run", dungeons = "run", run = "run", corrida = "run",
    tempo = "playtime", playtime = "playtime", played = "playtime",
    amigos = "friends", friends = "friends",
    guilda = "guild", guild = "guild",
}

local DEFAULTS = {
    shown = true,
    locked = false,
    point = "TOP",
    relPoint = "TOP",
    x = 0,
    y = -20,
    lang = "auto", -- "auto" (segue o idioma do cliente), "pt" ou "en"
    serverTime = false, -- relógio mostra o horário do servidor em vez do local
    summary = true,     -- mostrar o resumo da última sessão ao entrar no jogo
    goldTotal = false,  -- item Ouro mostra também o total de todos os seus personagens do reino
    tooltipFull = false, -- false = cada item mostra só o seu tooltip (Shift mostra tudo); true = sempre completo
    runSummary = true,  -- resumo no chat ao sair de uma masmorra ou raide (Runs.lua)
    questRecord = false, -- registrar missões entregues (Completed.lua): regra 8, só o jogador liga
    combatLog = false, -- registro de combate (Combat.lua, 3.35): regra 8, só o jogador liga
    timeline = false,  -- linha do tempo (Timeline.lua, 3.38): regra 8, só o jogador liga
    weekCard = false,  -- cartão "Sua semana" na Início (Timeline.lua, 3.61): regra 8, só o jogador liga
    whoCard = false,   -- cartão "Quem jogar agora" na Início (Who.lua, 3.63): regra 8, só o jogador liga
    recordLog = false, -- recordes pessoais (Records.lua, 3.64): regra 8, só o jogador liga
    recordWarn = false, -- aviso "novo recorde" (Records.lua, 3.64)
    checklist = false, -- checklist da semana (Checklist.lua, 3.65): regra 8, só o jogador liga
    tradeLog = false,  -- profissões da conta (Trades.lua, 3.66): regra 8, só o jogador liga
    spendLog = false,  -- para onde vai o ouro (Spend.lua, 3.68): regra 8, só o jogador liga
    itemWhereTip = false, -- linha "onde está" no tooltip do item (Where.lua, 3.39)
    repLog = false,     -- reputações (Reputation.lua, 3.41): regra 8, só o jogador liga
    repWarn = false,    -- aviso ao subir de nível de reputação (Reputation.lua, 3.41)
    repTip = false,     -- "em ~N dias" no tooltip do item Rep (Reputation.lua, 3.41)
    mailLog = false,    -- caixa de correio (Mail.lua, 3.42): regra 8, só o jogador liga
    mailWarn = false,   -- aviso no login de cartas expirando (Mail.lua, 3.42)
    recipeLog = false,  -- receitas dos personagens (Recipes.lua, 3.43): regra 8, só o jogador liga
    recipeTip = false,  -- quem sabe fazer, no tooltip do item (Recipes.lua, 3.43)
    homeFull = false,     -- 3.70: cartões vazios da Início inteiros (false = finos, aprovado pelo dono para todos)
    hubAllNav = false,    -- 3.69: lateral completa (false = lateral enxuta, as desligadas no "+ Mais funções"; aprovado pelo dono)
    hubCollapsed = false, -- Central com a barra lateral recolhida, só os ícones (Hub.lua, 3.44): lembra a escolha
    barClick = true,    -- clicar num item da barra abre a tela dele (BarClick.lua, 3.76): ligado, aprovado pelo dono para todos
    hubSearch = true,   -- caixa de busca da Central (Search.lua, 3.40): ligada por padrão, aprovado pelo dono
    startPending = false, -- Primeiros passos (Start.lua, 3.36): abrir a página 1x na 1ª Central de uma instalação nova
    questShowOld = false, -- janela de missões concluídas: mostrar também as de antes do registro (só o ID)
    chatWindow = "",    -- janela de chat das mensagens do Farol ("" = chat principal; nome de uma aba do jogador)
    sources = false,    -- de onde vem o XP e o ouro (Sources.lua): regra 8, só o jogador liga
    colorblind = false, -- cores para daltonismo: azul / amarelo / laranja no lugar de verde / amarelo / vermelho
    newsSeen = 0,       -- quantas novidades (NEWS) o jogador já viu; boas-vindas/novidades aparecem uma vez
    snoozeMinutes = 5,  -- duração da soneca dos alarmes (1 a 60)
    -- Aparência
    scale = 1,              -- escala da barra (0.5 a 2)
    bgAlpha = 0.7,          -- opacidade do fundo (0 a 1)
    border = true,          -- mostrar a borda
    barWidth = 0,           -- largura máxima escolhida pelo jogador (0 = tudo em uma linha; 1 = uma coluna)
    hideCombat = false,     -- esconder em combate
    hideInstance = false,   -- esconder em masmorras, raides, arenas e campos de batalha
    icons = true,           -- ícone antes de cada informação da barra
    warnButton = true,      -- botão do histórico de avisos ao lado da barra
    lootButton = true,      -- botão da janela de saques ao lado da barra
    notesButton = false,    -- botão das anotações ao lado da barra (3.25, desligado: regra 8)
    keepMerchant = false,   -- itens guardados: lembrar ao abrir um comerciante (3.26, desligado)
    keepReady = false,      -- itens guardados: avisar quando ficarem prontos (3.26, desligado)
    keepTooltip = false,    -- itens guardados: linha "guardado" no tooltip do item (3.26, desligado)
    hub = false,            -- estilo detalhado: Central do Farol (3.27, desligado = estilo simples de sempre)
    hubScale = 1,           -- tamanho da Central (3.31): 0.7 a 1.3, proporcional
    hubNew = false,         -- visual novo da Central (Hub.lua, 3.53): ligado só em instalação nova (3.54, aprovado)
    hubW = 1000, hubH = 682, -- tamanho da Central no visual novo (3.53): a janela muda de tamanho de verdade
    fontSize = 11,          -- tamanho do texto da barra (8 a 24)
    iconSize = 14,          -- tamanho dos ícones da barra e dos botões ao lado (10 a 32)
}

local VALID_LANGS = { auto = true, pt = true, en = true }

---------------------------------------------------------------------------
-- Textos / Strings (Português e English)
---------------------------------------------------------------------------

local STRINGS = {
    pt = {
        help_toggle  = "  /farol               - mostrar/esconder a barra",
        help_lock    = "  /farol travar        - travar/destravar a barra (destravada, arraste com o botão esquerdo)",
        help_reset   = "  /farol reset         - voltar a barra à posição padrão",
        help_show    = "  /farol mostrar <item> - mostrar um item na barra",
        help_hide    = "  /farol esconder <item> - esconder um item da barra",
        help_items   = "  /farol itens         - listar os itens e o que está visível",
        help_version = "  /farol versao        - mostrar a versão do cliente e o número de Interface",
        help_lang    = "  /farol idioma pt||en||auto - escolher o idioma (auto = idioma do cliente)",
        shown        = "barra visível.",
        hidden       = "barra escondida.",
        locked       = "barra travada.",
        unlocked     = "barra destravada — arraste para mover.",
        reset        = "posição restaurada.",
        version      = "cliente %s (build %s, %s) — Interface: |cffffff00%s|r",
        version_hint = "use esse número na linha '## Interface:' do arquivo .toc.",
        lang_set     = "idioma: Português.",
        lang_auto    = "idioma: automático (segue o cliente).",
        lang_usage   = "uso: /farol idioma pt || en || auto",
        item_usage   = "uso: /farol mostrar||esconder",
        item_on      = "%s: %svisível|r",
        item_off     = "%s: %sescondido|r",
        items_title  = "itens da barra:",
        none_shown   = "Farol — /farol mostrar <item>",
        name_fps = "FPS",              cmd_fps = "fps",
        name_ms = "Latência",          cmd_ms = "ms",
        name_mem = "Memória",          cmd_mem = "mem",
        name_coords = "Coordenadas",   cmd_coords = "coords",
        name_zone = "Zona",            cmd_zone = "zona",
        name_speed = "Velocidade",     cmd_speed = "vel",
        name_durab = "Durabilidade",   cmd_durab = "durab",
        name_bags = "Bolsas",          cmd_bags = "bolsas",
        name_gold = "Ouro",            cmd_gold = "ouro",
        name_session = "Ouro da sessão", cmd_session = "sessao",
        name_goldh = "Ouro por hora",  cmd_goldh = "ouroh",
        name_xph = "XP por hora",      cmd_xph = "xph",
        name_rep = "Reputação",        cmd_rep = "rep",
        name_prof = "Profissões",      cmd_prof = "prof",
        name_junk = "Lixo nas bolsas", cmd_junk = "lixo",
        name_ammo = "Munição e reagentes", cmd_ammo = "municao",
        name_xp = "Experiência (XP)",  cmd_xp = "xp",
        name_clock = "Horário",        cmd_clock = "hora",
        name_reset = "Resets (diário/semanal)", cmd_reset = "reset",
        name_playtime = "Tempo de sessão", cmd_playtime = "tempo",
        name_friends = "Amigos online", cmd_friends = "amigos",
        name_guild = "Guilda online",  cmd_guild = "guilda",
        label_durab  = "Dur",
        label_mem    = "Mem",
        label_speed  = "Vel",
        label_bags   = "Bolsas",
        label_session = "Sessão",
        label_goldh  = "Ouro/h",
        label_xph    = "XP/h",
        label_rep    = "Rep",
        label_prof   = "Prof",
        label_junk   = "Lixo",
        label_ammo   = "Munição",
        sup_ammo     = "Munição",
        sup_shard    = "Fragmentos",
        sup_powder   = "Pó Arcano",
        sup_runes    = "Runas",
        sup_candle   = "Velas",
        sup_symbol   = "Símbolos",
        sup_seed     = "Sementes",
        sup_gift     = "Dádiva",
        sup_ankh     = "Ankhs",
        sup_flash    = "Pó de Lampejo",
        sup_blind    = "Pó Cegante",
        tt_supply    = "Munição e reagentes",
        tt_supply_limits = "Atenção / crítico abaixo de",
        tt_supply_hint = "Reabasteça num vendedor (o Farol só conta, nunca compra).",
        tt_supply_none = "nenhum reagente acompanhado para a sua classe ainda",
        label_playtime = "Jogando",
        label_reset  = "Reset",
        label_reset_daily = "Diário",
        label_reset_weekly = "Semanal",
        label_friends = "Amigos",
        label_guild  = "Guilda",
        opt_servertime = "Horário do servidor",
        opt_summary  = "Resumo da sessão ao entrar",
        opt_goldtotal = "Ouro de todos os personagens na barra",
        opt_forget   = "Esquecer personagens",
        opt_forget_confirm = "Clique de novo para confirmar",
        label_gold_total = "Total %s",
        tt_gold_total = "Ouro na conta (%s)",
        tt_gold_this = "este",
        tt_rest_title = "Descanso dos seus personagens (estimativa)",
        tt_locks     = "Instâncias salvas",
        tt_locks_none = "nenhuma",
        tt_locks_wait = "carregando...",
        tt_locks_bosses = "%d/%d chefes",
        tt_locks_reset = "reset em %s",
        tt_locks_alts = "Instâncias salvas dos seus personagens",
        locks_title  = "instâncias salvas deste personagem:",
        locks_none   = "este personagem não está salvo em nenhuma instância.",
        locks_alts   = "outros personagens deste reino:",
        locks_status = "instâncias salvas: %d (função: %s).",
        help_locks   = "  /farol instancias    - instâncias salvas (bloqueios de raide) deste e dos outros personagens",
        tt_rest_full = "cheio",
        tt_rest_eta  = "cheio em ~%s",
        tt_rest_inn  = "estalagem/cidade",
        tt_rest_out  = "fora",
        gold_forgot  = "personagem esquecido: %s.",
        gold_unforgot = "desfeito: %s voltou para a lista de personagens.",
        gold_forgot_all = "%d personagens deste reino esquecidos (o atual continua).",
        gold_forgot_all_1 = "%d personagem deste reino esquecido (o atual continua).",
        gold_forget_self = "não dá para esquecer o personagem em que você está.",
        gold_not_found = "personagem não encontrado neste reino: %s.",
        gold_list    = "ouro dos seus personagens em %s (total %s):",
        realm_this   = "este reino",
        char_status  = "personagem: %s · reino: %s",
        realm_none   = "o jogo não informou (usando um reino de reserva)",
        gold_total_on = "total de ouro na barra: ligado.",
        gold_total_off = "total de ouro na barra: desligado.",
        help_gold    = "  /farol ouro [total on||off || esquecer Nome || desfazer] - ouro de todos os seus personagens do reino",
        gold_nothing_undo = "nada para desfazer: nenhum personagem foi esquecido nesta sessão.",
        sum_title    = "resumo da sessão (%s):",
        sum_last     = "última sessão (%s, %s):",
        sum_gold     = "Ouro: %s",
        sum_xp       = "XP: +%s",
        sum_level1   = "1 nível",
        sum_levels   = "%d níveis",
        sum_rep      = "Reputação: +%s %s",
        sum_loot     = "Saques: %d",
        sum_rare1    = "1 raro",
        sum_rares    = "%d raros",
        sum_epic1    = "1 épico",
        sum_epics    = "%d épicos",
        sum_legend1  = "1 lendário",
        sum_legends  = "%d lendários",
        sum_warns    = "Avisos: %d",
        sum_on       = "resumo da sessão ao entrar: ligado.",
        sum_off      = "resumo da sessão ao entrar: desligado.",
        help_summary = "  /farol resumo [on||off] - resumo da sessão atual (ou ligar/desligar o resumo ao entrar)",
        tt_mem       = "Memória Lua (interface + addons)",
        tt_speed     = "Velocidade",
        tt_bags      = "Bolsas (livres / total)",
        tt_session   = "Ouro na sessão",
        tt_goldh     = "Ouro por hora",
        tt_xph       = "XP por hora",
        tt_tolevel   = "Próximo nível em",
        tt_rep       = "Reputação",
        tt_rep_standing = "Nível",
        tt_rep_progress = "Progresso",
        tt_rep_rate  = "Reputação por hora",
        tt_rep_next  = "Próximo nível em",
        tt_rep_none  = "nenhuma facção acompanhada (marque 'Mostrar como barra de experiência' no painel de reputação)",
        tt_prof      = "Profissões",
        tt_junk      = "Lixo nas bolsas (valor de venda)",
        tt_junk_slots = "Espaços ocupados por lixo",
        tt_junk_pending = "carregando informações de %d itens...",
        tt_junk_pending_1 = "carregando informações de %d item...",
        tt_junk_hint = "Venda no comerciante (o Farol só mostra, nunca vende).",
        junk_status  = "lixo nas bolsas: %s em %d espaço(s) (função: %s).",
        tt_prof_none = "nenhuma profissão aprendida",
        tt_prof_gain = " (+%d nesta sessão)",
        tt_prof_cap  = "no máximo do treinamento — procure um instrutor",
        prof_status  = "profissões: %s (função: %s).",
        prof_status_none = "profissões: nenhuma encontrada (função: %s).",
        rep_status   = "reputação: %s (função: %s).",
        rep_status_none = "reputação: nenhuma facção acompanhada.",
        tt_reset_daily  = "Reset diário em",
        tt_reset_weekly = "Reset semanal em",
        tt_reset_at     = "%s (%s local · %s servidor)",
        tt_reset_none   = "o jogo não informou",
        reset_status    = "resets: diário %s (função: %s) · semanal %s (função: %s).",
        weekdays        = "dom,seg,ter,qua,qui,sex,sáb",
        weekdays_long   = "domingo,segunda-feira,terça-feira,quarta-feira,quinta-feira,sexta-feira,sábado",
        months          = "jan,fev,mar,abr,mai,jun,jul,ago,set,out,nov,dez",
        when_today      = "Hoje",
        when_yesterday  = "Ontem",
        when_date       = "DD/MM",
        when_date_year  = "DD/MM/YY",
        when_long       = "WEEKDAY, DD/MM/YYYY às HH:MI",
        tt_rate_wait = "calculando... (1 min)",
        session_reset = "sessão zerada: ouro, XP e tempo recomeçam agora.",
        help_session = "  /farol sessao zerar  - recomeçar a contagem de ouro, XP e tempo da sessão",
        opt_session_reset = "Zerar sessão",
        tt_xp        = "Experiência",
        tt_rested    = "Descansado",
        tt_maxlevel  = "Nível máximo",
        tt_clock_local  = "Hora local",
        tt_clock_server = "Hora do servidor",
        tt_playtime  = "Tempo de sessão",
        tt_friends   = "Amigos online",
        tt_friends_value = "WoW %d / Battle.net %d",
        tt_guild     = "Guilda online",
        tt_noguild   = "Sem guilda",
        tt_latency   = "Latência",
        tt_lat_value = "local %d ms / mundo %d ms",
        tt_coords    = "Coordenadas",
        tt_zone      = "Zona",
        tt_subzone   = "Subzona",
        tt_durab     = "Durabilidade (menor peça)",
        tt_all_ok    = "Todo o equipamento está 100%.",
        tt_no_gear   = "Nenhum item com durabilidade equipado.",
        tt_gold      = "Ouro",
        tt_drag      = "Arraste para mover.",
        tt_locked    = "Barra travada (/farol travar).",
        tt_help      = "/farol ajuda — comandos principais",
        tt_slot      = "Espaço %d",
        help_menu    = "  /farol menu          - abrir o menu de opções (ou clique direito na barra)",
        opt_items    = "Itens da barra",
        tab_bar      = "Barra",
        tab_warnings = "Avisos",
        tab_tools    = "Ferramentas",
        tab_general  = "Geral",
        grp_perf     = "Desempenho",
        grp_place    = "Lugar",
        grp_gear     = "Equipamento e bolsas",
        grp_gold     = "Ouro",
        grp_progress = "Progresso",
        grp_time     = "Tempo e social",
        opt_sec_chat = "Chat e mensagens",
        opt_sec_bar  = "Barra e relógio",
        opt_sec_access = "Minimapa e acessibilidade",
        opt_restore  = "Restaurar e apagar",
        opt_app_more = "Aparência...",
        opt_app_hint = "tooltip completo, botões rápidos, tamanho, fundo",
        opt_forget_hint = "\"Esquecer personagens\" pede um segundo clique para confirmar.",
        tool_alarms  = "Alarmes...",       tool_alarms_desc = "até 10 alarmes, hora local ou do servidor",
        tool_tasks   = "Tarefas...",       tool_tasks_desc = "diárias e semanais, zeram sozinhas no reset",
        tool_loot    = "Saques...",        tool_loot_desc = "últimos itens, com horário e filtro de qualidade",
        tool_history = "Histórico...",     tool_history_desc = "os 10 últimos avisos",
        tool_summary = "Resumo agora",     tool_summary_desc = "ouro, XP, reputação e saques desta sessão (no chat)",
        opt_general  = "Geral",
        opt_shown    = "Mostrar",
        opt_locked   = "Travar",
        opt_lang     = "Idioma",
        opt_reset    = "Posição padrão",
        opt_alarms   = "Alarmes...",
        opt_hint     = "Marque o que deseja ver na barra.",
        opt_hint_count = "Itens na barra: %d de %d ligados — tudo é opcional, marque só o que quiser (passe o mouse para ver detalhes).",
        news_off_bar = " — desligado (ligue em Menu > Barra)",
        news_off_general = " — desligado (ligue em Menu > Geral)",
        news_colors  = "cores para daltonismo (azul, amarelo e laranja) e janelas mais legíveis",
        opt_colorblind = "Cores para daltonismo (azul · amarelo · laranja)",
        opt_chat     = "Mensagens do Farol em:",
        chat_main    = "Chat principal (padrão)",
        chat_hint    = "(nova aba: clique direito no chat)",
        chat_missing = "%s (não encontrada)",
        chat_set     = "mensagens do Farol agora em: %s.",
        chat_set_main = "mensagens do Farol agora no chat principal.",
        chat_now     = "mensagens do Farol em: %s. Janelas de chat: %s.",
        chat_gone    = "a janela de chat \"%s\" não existe agora: as mensagens vão para o chat principal.",
        chat_unknown = "janela de chat não encontrada: %s. Crie uma aba com esse nome (clique direito numa aba do chat → Nova janela) ou use /farol chat principal.",
        help_chat    = "  /farol chat Nome     - em qual janela de chat o Farol escreve (ex.: uma aba \"Farol\"); /farol chat principal volta ao padrão",
        news_chat    = "escolha em qual janela de chat o Farol escreve, por exemplo uma aba só dele (Menu > Geral ou /farol chat)",
        cb_on        = "cores para daltonismo: ligadas (bom = azul, atenção = amarelo, ruim = laranja).",
        cb_off       = "cores para daltonismo: desligadas (bom = verde, atenção = amarelo, ruim = vermelho).",
        cb_usage     = "uso: /farol cores daltonismo || /farol cores padrao",
        help_colors  = "  /farol cores         - cores para daltonismo (daltonismo) ou as padrão (padrao)",
        news_packs   = "menu mais simples: pacotes prontos (Básico, Upando, Ouro e farm, Masmorras), engrenagem para configurar cada item e avisos em grupos",
        pk_label     = "Aplicar pacote:",
        pk_applied   = "Pacote %s aplicado na barra %d (%d mudanças). Não gostou? Clique em Desfazer.",
        pk_applied_1 = "Pacote %s aplicado na barra %d (%d mudança). Não gostou? Clique em Desfazer.",
        bar_pick_info = "Trocar de barra não muda nada: só escolhe qual barra você está editando.",
        pk_basic     = "Básico",       pk_desc_basic = "volta a barra ao básico: FPS, latência, coordenadas, zona, Pedra de Regresso, durabilidade e ouro (desliga o resto).",
        pk_leveling  = "Upando",       pk_desc_leveling = "liga XP, XP por hora, diário de missões e Pedra de Regresso.",
        pk_farm      = "Ouro e farm",  pk_desc_farm = "liga ouro, ouro por hora, bolsas, lixo nas bolsas e metas de farm.",
        pk_dungeon   = "Masmorras",    pk_desc_dungeon = "liga durabilidade, bolsas, munição e reagentes, masmorra / raide atual e resets.",
        pk_undo      = "Desfazer",
        pk_done      = "pacote %s: %d itens ligados (Desfazer no menu ou /farol pacote desfazer).",
        pk_done_1    = "pacote %s: %d item ligado (Desfazer no menu ou /farol pacote desfazer).",
        pk_done_basic = "pacote %s: a barra voltou ao básico, %d itens mudaram (Desfazer no menu ou /farol pacote desfazer).",
        pk_done_basic_1 = "pacote %s: a barra voltou ao básico, %d item mudou (Desfazer no menu ou /farol pacote desfazer).",
        pk_undone    = "pacote desfeito: a barra voltou a como estava.",
        pk_nothing   = "nada para desfazer.",
        pk_usage     = "uso: /farol pacote basico||upando||farm||masmorras||desfazer",
        help_pack    = "  /farol pacote        - ligar um pacote de itens (basico, upando, farm, masmorras) ou desfazer",
        opt_gear     = "Configurar",
        gear_hearth  = "aviso de \"Pedra de Regresso pronta\" (aba Avisos).",
        gear_ammo    = "limites e aviso de munição e reagentes (aba Avisos).",
        gear_quests  = "avisos do diário de missões (aba Avisos).",
        gear_goals   = "abre a janela Metas.",
        gear_farm    = "abre a janela Metas (metas de farm).",
        gear_clock   = "abre a janela Alarmes.",
        gear_tasks   = "abre a janela Tarefas.",
        gear_run     = "abre a janela Masmorras e raides.",
        opt_info_default = "Passe o mouse num item para ver o que ele mostra. A engrenagem ao lado de um item abre a configuração dele.",
        opt_profiles_header = "Perfis (avançado)",
        news_off_warn = " — desligado (ligue em Menu > Avisos)",
        tt_rightclick_more = "Clique direito: opções (mais %d informações para ligar).",
        tt_shift_full = "Segure Shift para ver todas as informações.",
        tt_more      = "e mais %d",
        welcome1     = "Boas-vindas! A barra começa só com o básico: %s.",
        welcome_hub  = "as janelas abrem na Central do Farol (/farol central abre). Prefere janelas soltas? /farol central off.",
        welcome2     = "há mais %d informações e vários avisos desligados — clique com o botão direito na barra para escolher (ou /farol menu). /farol ajuda mostra os comandos principais.",
        news_title   = "novidades desde a sua última versão (a maioria vem desligada — ative no menu: clique direito na barra):",
        news_rep     = "reputação na barra",
        news_reset   = "contagem até os resets",
        news_lootdates = "datas na janela de saques",
        news_summary = "resumo da sessão (/farol resumo)",
        news_breaks  = "lembretes de pausa e de água",
        news_remind  = "\"Lembrar em\" de 2 a 30 min",
        news_prof    = "profissões e aviso de instrutor",
        news_junk    = "valor do lixo nas bolsas",
        news_alts    = "ouro de todos os personagens (/farol ouro)",
        news_rested  = "descanso dos seus personagens",
        news_locks   = "instâncias salvas (/farol instancias)",
        news_tooltip = "tooltip menor: cada item mostra só o seu (Shift mostra tudo)",
        news_supply  = "munição e reagentes, com limites que você escolhe",
        news_bars    = "até 3 barras: no menu (clique direito) escolha Barra 2 ou 3 e marque \"Mostrar\"",
        news_profiles = "perfil só deste personagem e \"Copiar de...\" (aba Geral do menu ou /farol perfil)",
        news_menu    = "menu em abas: Barra, Avisos, Ferramentas e Geral (clique direito na barra)",
        opt_profile  = "Perfil:",
        opt_copy     = "Copiar de...",
        pfl_account  = "Conta",
        pfl_account_all = "Conta (todos os personagens)",
        pfl_char_only = "Só este personagem",
        pfl_char_short = "Este personagem",
        pfl_none     = "nenhum outro perfil ainda",
        pfl_status_account = "perfil: o da conta (o mesmo para todos os personagens que usam a conta).",
        pfl_status_char = "perfil: só deste personagem.",
        pfl_set_account = "agora este personagem usa o perfil da conta.",
        pfl_set_char = "agora este personagem tem um perfil só dele (começa igual ao da conta).",
        pfl_copied   = "barras copiadas de %s para o perfil em uso (para voltar: /farol perfil desfazer).",
        pfl_undone   = "cópia desfeita.",
        pfl_nothing_undo = "nada para desfazer.",
        pfl_not_found = "perfil não encontrado: %s.",
        pfl_sources  = "dá para copiar de: %s.",
        pfl_no_name  = "o jogo ainda não informou o nome do personagem; tente de novo em instantes.",
        pfl_full     = "limite de perfis atingido; este personagem continua com o perfil da conta.",
        pfl_usage    = "uso: /farol perfil || /farol perfil conta || /farol perfil personagem || /farol perfil copiar Nome (ou conta) || /farol perfil desfazer",
        help_profile = "  /farol perfil        - perfil da conta ou só deste personagem; copiar de outro (\"copiar Nome\")",
        opt_bar      = "Editando:",
        opt_card_bar = "Qual barra você está editando?", opt_card_bar_sub = "só seleciona",
        pk_card      = "Começo rápido", pk_card_sub = "só liga · dá para desfazer",
        tab_bar_hub  = "Itens da barra", bar_off_info = "A barra %d está desligada: escolha-a e marque “Mostrar esta barra”.",
        opt_shown_hub = "Mostrar esta barra", opt_locked_hub = "Travar no lugar",
        opt_card_on  = "%d de %d ligados", opt_count_hub = "%d de %d itens na barra",
        opt_info_hub = "Passe o mouse num item para ver o que ele mostra.", opt_gear_word = "configurar",
        gen_card_hub = "Central do Farol", gen_card_hub_sub = "este visual",
        gen_card_chat = "Mensagens no chat", gen_lang_auto = "Auto = idioma do jogo (%s)",
        gen_card_profile = "Perfil", gen_card_profile_sub = "quais barras este personagem usa",
        gen_pfl_account = "as barras são iguais em todos os seus personagens",
        gen_pfl_char = "só este personagem usa estas barras",
        gen_app_hub = "escala, fundo, tamanho do texto, formato", gen_restore_sub = "pede um 2º clique",
        gen_line_reset = "volta a barra para o meio da tela", gen_line_sessionReset = "recomeça o ouro e o XP por hora",
        gen_line_forget = "os outros · um por vez: Central > Personagens",
        gen_hint_hub = "Passe o mouse numa opção para ver o que ela faz.",
        gen_info_hub = "As opções desta aba valem para todas as barras.",
        gen_desc_hub = "Central: as janelas do Farol abrem aqui dentro, em cartões. Desligado = janelas soltas: cada uma abre sozinha.",
        gen_desc_hubSearch = "Busca na Central: a caixa no topo procura seções, opções, itens, missões e comandos.",
        gen_desc_hubAllNav = "Lateral completa: mostra na lateral também as seções das funções desligadas. Desmarcado, elas ficam no \"+ Mais funções\".",
        opt_hub_allnav = "Lateral completa",
        gen_desc_summary = "Resumo ao entrar: ouro, XP, reputação e saques da última sessão, no chat.",
        gen_desc_sources = "Separa o XP e o ouro em missões, monstros, saques e comerciante nos tooltips e no resumo.",
        gen_desc_chat = "Em qual aba do chat o Farol escreve. O Farol nunca cria nem muda abas.",
        gen_desc_summaryNow = "Mostra agora, no chat, o ouro, o XP, a reputação e os saques desta sessão.",
        gen_desc_minimap = "Botão do Farol na borda do minimapa.",
        gen_desc_minimapLock = "Trava o botão do minimapa para ele não sair do lugar.",
        gen_desc_colorblind = "Troca verde e vermelho por azul e laranja em todo o Farol.",
        gen_desc_serverTime = "O relógio da barra mostra a hora do servidor em vez da do seu computador.",
        gen_desc_goldTotal = "O ouro da barra soma todos os seus personagens.",
        gen_desc_appearanceAll = "Escala, fundo, tamanho do texto e dos ícones, formato da barra e botões rápidos.",
        gen_desc_pflAccount = "Conta: as mesmas barras em todos os personagens.",
        gen_desc_pflChar = "Este personagem: barras só dele (começam iguais às da conta).",
        gen_desc_copy = "Copia as barras de outro perfil para o que está em uso (dá para desfazer).",
        gen_desc_reset = "Volta a barra para o meio da tela.",
        gen_desc_sessionReset = "Recomeça a contagem de ouro e XP por hora desta sessão.",
        gen_desc_forget = "Apaga o que foi guardado dos seus outros personagens deste reino: ouro, nível e registros (pede um 2º clique).",
        tools_sub_chars = "páginas e registros", tools_sub_progress = "metas e o que você fez",
        tools_sub_items = "onde as coisas estão", tools_sub_day = "hoje e lembretes",
        tools_hint_hub = "Clique numa ferramenta para abrir a seção.",
        tools_summary_hub = "\"Resumo agora\" fica em Geral > Mensagens no chat",
        tools_info_hub = "Passe o mouse numa ferramenta para ver o que ela faz.",
        tools_off_hub = "desligado · clique para ligar", tool_hub_warnings = "Histórico de avisos",
        tool_hub_chars_desc = "ouro, nível e descanso de cada personagem",
        tool_hub_profs_desc = "nível de cada profissão e o que falta treinar",
        pk_short_basic = "FPS, ouro, durabilidade", pk_short_leveling = "XP por hora e missões",
        pk_short_farm = "ouro por hora, lixo e farm", pk_short_dungeon = "corrida, resets, munição",
        opt_hint_count_short = "%d de %d itens na barra · passe o mouse num item para ver o que ele mostra",
        warn_card_count = "%d de %d",
        bar_n        = "Barra %d",
        bar_off_short = "(desl.)",
        bar_on       = "ligada",
        bar_off      = "desligada",
        bar_editing  = "editando agora",
        bars_title   = "Farol — barras (cada uma com itens, posição, aparência e ordem próprios):",
        bar_selected = "Barra %d escolhida (%s): o menu, a Aparência e a Ordem agora mudam esta barra.",
        bar_usage    = "uso: /farol barra || /farol barra N || /farol barra N mostrar || /farol barra N esconder (N = 1 a 3)",
        help_bars    = "  /farol barra N       - escolher a barra 1, 2 ou 3 (\"mostrar\" / \"esconder\" para ligar/desligar)",
        help_news    = "  /farol novidades     - ver de novo as novidades das últimas versões",
        desc_fps      = "Quadros por segundo (bom 50+, atenção 25+).",
        desc_ms       = "Latência: a maior entre local e mundo.",
        desc_mem      = "Memória Lua usada pela interface e addons.",
        desc_coords   = "Sua posição no mapa (some em instâncias).",
        desc_zone     = "Nome da zona atual.",
        desc_speed    = "Velocidade de movimento (100% = correr normal).",
        desc_durab    = "Sua peça mais gasta (alerta abaixo de 20%).",
        desc_bags     = "Espaços livres / total nas bolsas.",
        desc_junk     = "Valor de venda dos itens cinzentos (o Farol nunca vende).",
        desc_ammo     = "Munição e reagentes da sua classe; cores pelos limites da aba Avisos.",
        desc_gold     = "Seu ouro (e, opcional, o total dos seus personagens).",
        desc_session  = "Ouro ganho ou gasto desde que você entrou.",
        desc_goldh    = "Ouro da sessão por hora.",
        desc_xp       = "Porcentagem de XP e bônus descansado.",
        desc_xph      = "XP por hora e tempo até o próximo nível.",
        desc_rep      = "Facção acompanhada: nível, progresso e rep/hora.",
        desc_prof     = "Profissões com nível / limite do treinamento.",
        desc_clock    = "Hora local ou do servidor; a engrenagem abre os alarmes.",
        desc_reset    = "Tempo até o reset diário e o semanal.",
        desc_playtime = "Quanto tempo você está jogando nesta sessão.",
        desc_friends  = "Quantos amigos estão online (sem nomes).",
        desc_guild    = "Quantos membros da guilda estão online (sem nomes).",
        tt_rightclick = "Clique direito: opções.",
    },
    en = {
        help_toggle  = "  /farol               - show/hide the bar",
        help_lock    = "  /farol lock          - lock/unlock the bar (when unlocked, drag it with the left mouse button)",
        help_reset   = "  /farol reset         - move the bar back to its default position",
        help_show    = "  /farol show <item>   - show an item on the bar",
        help_hide    = "  /farol hide <item>   - hide an item from the bar",
        help_items   = "  /farol items         - list items and which are visible",
        help_version = "  /farol version       - show the client version and Interface number",
        help_lang    = "  /farol lang pt||en||auto - choose the language (auto = client language)",
        shown        = "bar shown.",
        hidden       = "bar hidden.",
        locked       = "bar locked.",
        unlocked     = "bar unlocked — drag to move.",
        reset        = "position restored.",
        version      = "client %s (build %s, %s) — Interface: |cffffff00%s|r",
        version_hint = "use this number on the '## Interface:' line of the .toc file.",
        lang_set     = "language: English.",
        lang_auto    = "language: automatic (follows the client).",
        lang_usage   = "usage: /farol lang pt || en || auto",
        item_usage   = "usage: /farol show||hide",
        item_on      = "%s: %sshown|r",
        item_off     = "%s: %shidden|r",
        items_title  = "bar items:",
        none_shown   = "Farol — /farol show <item>",
        name_fps = "FPS",              cmd_fps = "fps",
        name_ms = "Latency",           cmd_ms = "ms",
        name_mem = "Memory",           cmd_mem = "mem",
        name_coords = "Coordinates",   cmd_coords = "coords",
        name_zone = "Zone",            cmd_zone = "zone",
        name_speed = "Speed",          cmd_speed = "speed",
        name_durab = "Durability",     cmd_durab = "durab",
        name_bags = "Bags",            cmd_bags = "bags",
        name_gold = "Gold",            cmd_gold = "gold",
        name_session = "Session gold", cmd_session = "session",
        name_goldh = "Gold per hour",  cmd_goldh = "goldh",
        name_xph = "XP per hour",      cmd_xph = "xph",
        name_rep = "Reputation",       cmd_rep = "rep",
        name_prof = "Professions",     cmd_prof = "prof",
        name_junk = "Junk in bags",    cmd_junk = "junk",
        name_ammo = "Ammo & reagents", cmd_ammo = "ammo",
        name_xp = "Experience (XP)",   cmd_xp = "xp",
        name_clock = "Clock",          cmd_clock = "clock",
        name_reset = "Resets (daily/weekly)", cmd_reset = "reset",
        name_playtime = "Session time", cmd_playtime = "playtime",
        name_friends = "Friends online", cmd_friends = "friends",
        name_guild = "Guild online",   cmd_guild = "guild",
        label_durab  = "Dur",
        label_mem    = "Mem",
        label_speed  = "Speed",
        label_bags   = "Bags",
        label_session = "Session",
        label_goldh  = "Gold/h",
        label_xph    = "XP/h",
        label_rep    = "Rep",
        label_prof   = "Prof",
        label_junk   = "Junk",
        label_ammo   = "Ammo",
        sup_ammo     = "Ammo",
        sup_shard    = "Shards",
        sup_powder   = "Arcane Powder",
        sup_runes    = "Runes",
        sup_candle   = "Candles",
        sup_symbol   = "Symbols",
        sup_seed     = "Seeds",
        sup_gift     = "Gift",
        sup_ankh     = "Ankhs",
        sup_flash    = "Flash Powder",
        sup_blind    = "Blinding Powder",
        tt_supply    = "Ammo & reagents",
        tt_supply_limits = "Warning / critical below",
        tt_supply_hint = "Restock at a vendor (Farol only counts, it never buys).",
        tt_supply_none = "no reagent tracked for your class yet",
        label_playtime = "Played",
        label_reset  = "Reset",
        label_reset_daily = "Daily",
        label_reset_weekly = "Weekly",
        label_friends = "Friends",
        label_guild  = "Guild",
        opt_servertime = "Server time",
        opt_summary  = "Session summary at login",
        opt_goldtotal = "Gold of all characters on the bar",
        opt_forget   = "Forget characters",
        opt_forget_confirm = "Click again to confirm",
        label_gold_total = "Total %s",
        tt_gold_total = "Gold on this account (%s)",
        tt_gold_this = "this one",
        tt_rest_title = "Rested XP of your characters (estimate)",
        tt_locks     = "Saved instances",
        tt_locks_none = "none",
        tt_locks_wait = "loading...",
        tt_locks_bosses = "%d/%d bosses",
        tt_locks_reset = "reset in %s",
        tt_locks_alts = "Saved instances of your characters",
        locks_title  = "saved instances of this character:",
        locks_none   = "this character is not saved to any instance.",
        locks_alts   = "other characters on this realm:",
        locks_status = "saved instances: %d (function: %s).",
        help_locks   = "  /farol lockouts      - saved instances (raid lockouts) of this and your other characters",
        tt_rest_full = "full",
        tt_rest_eta  = "full in ~%s",
        tt_rest_inn  = "inn/city",
        tt_rest_out  = "outside",
        gold_forgot  = "character forgotten: %s.",
        gold_unforgot = "undone: %s is back on the character list.",
        gold_forgot_all = "%d characters on this realm forgotten (the current one stays).",
        gold_forgot_all_1 = "%d character on this realm forgotten (the current one stays).",
        gold_forget_self = "you cannot forget the character you are playing.",
        gold_not_found = "character not found on this realm: %s.",
        gold_list    = "gold of your characters on %s (total %s):",
        realm_this   = "this realm",
        char_status  = "character: %s · realm: %s",
        realm_none   = "not reported by the game (using a fallback realm)",
        gold_total_on = "gold total on the bar: on.",
        gold_total_off = "gold total on the bar: off.",
        help_gold    = "  /farol gold [total on||off || forget Name || undo] - gold of all your characters on this realm",
        gold_nothing_undo = "nothing to undo: no character was forgotten this session.",
        sum_title    = "session summary (%s):",
        sum_last     = "last session (%s, %s):",
        sum_gold     = "Gold: %s",
        sum_xp       = "XP: +%s",
        sum_level1   = "1 level",
        sum_levels   = "%d levels",
        sum_rep      = "Reputation: +%s %s",
        sum_loot     = "Loot: %d",
        sum_rare1    = "1 rare",
        sum_rares    = "%d rares",
        sum_epic1    = "1 epic",
        sum_epics    = "%d epics",
        sum_legend1  = "1 legendary",
        sum_legends  = "%d legendaries",
        sum_warns    = "Warnings: %d",
        sum_on       = "session summary at login: on.",
        sum_off      = "session summary at login: off.",
        help_summary = "  /farol summary [on||off] - current session summary (or turn the summary at login on/off)",
        tt_mem       = "Lua memory (UI + addons)",
        tt_speed     = "Speed",
        tt_bags      = "Bags (free / total)",
        tt_session   = "Gold this session",
        tt_goldh     = "Gold per hour",
        tt_xph       = "XP per hour",
        tt_tolevel   = "Next level in",
        tt_rep       = "Reputation",
        tt_rep_standing = "Standing",
        tt_rep_progress = "Progress",
        tt_rep_rate  = "Reputation per hour",
        tt_rep_next  = "Next standing in",
        tt_rep_none  = "no watched faction (tick 'Show as Experience Bar' in the reputation panel)",
        tt_prof      = "Professions",
        tt_junk      = "Junk in bags (vendor value)",
        tt_junk_slots = "Slots taken by junk",
        tt_junk_pending = "loading information for %d items...",
        tt_junk_pending_1 = "loading information for %d item...",
        tt_junk_hint = "Sell it at a vendor (Farol only shows it, it never sells).",
        junk_status  = "junk in bags: %s in %d slot(s) (function: %s).",
        tt_prof_none = "no profession learned",
        tt_prof_gain = " (+%d this session)",
        tt_prof_cap  = "at the training limit — find a trainer",
        prof_status  = "professions: %s (function: %s).",
        prof_status_none = "professions: none found (function: %s).",
        rep_status   = "reputation: %s (function: %s).",
        rep_status_none = "reputation: no watched faction.",
        tt_reset_daily  = "Daily reset in",
        tt_reset_weekly = "Weekly reset in",
        tt_reset_at     = "%s (%s local · %s server)",
        tt_reset_none   = "not reported by the game",
        reset_status    = "resets: daily %s (function: %s) · weekly %s (function: %s).",
        weekdays        = "Sun,Mon,Tue,Wed,Thu,Fri,Sat",
        weekdays_long   = "Sunday,Monday,Tuesday,Wednesday,Thursday,Friday,Saturday",
        months          = "Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec",
        when_today      = "Today",
        when_yesterday  = "Yesterday",
        when_date       = "MON D",
        when_date_year  = "MON D 'YY",
        when_long       = "WEEKDAY, MON D, YYYY at HH:MI",
        tt_rate_wait = "calculating... (1 min)",
        session_reset = "session reset: gold, XP and time start counting now.",
        help_session = "  /farol session reset - restart the session gold, XP and time counters",
        opt_session_reset = "Reset session",
        tt_xp        = "Experience",
        tt_rested    = "Rested",
        tt_maxlevel  = "Max level",
        tt_clock_local  = "Local time",
        tt_clock_server = "Server time",
        tt_playtime  = "Session time",
        tt_friends   = "Friends online",
        tt_friends_value = "WoW %d / Battle.net %d",
        tt_guild     = "Guild online",
        tt_noguild   = "No guild",
        tt_latency   = "Latency",
        tt_lat_value = "home %d ms / world %d ms",
        tt_coords    = "Coordinates",
        tt_zone      = "Zone",
        tt_subzone   = "Subzone",
        tt_durab     = "Durability (lowest item)",
        tt_all_ok    = "All gear is at 100%.",
        tt_no_gear   = "No equipped items with durability.",
        tt_gold      = "Gold",
        tt_drag      = "Drag to move.",
        tt_locked    = "Bar locked (/farol lock).",
        tt_help      = "/farol help — main commands",
        tt_slot      = "Slot %d",
        help_menu    = "  /farol menu          - open the options menu (or right-click the bar)",
        opt_items    = "Bar items",
        tab_bar      = "Bar",
        tab_warnings = "Warnings",
        tab_tools    = "Tools",
        tab_general  = "General",
        grp_perf     = "Performance",
        grp_place    = "Location",
        grp_gear     = "Gear and bags",
        grp_gold     = "Gold",
        grp_progress = "Progress",
        grp_time     = "Time and social",
        opt_sec_chat = "Chat and messages",
        opt_sec_bar  = "Bar and clock",
        opt_sec_access = "Minimap and accessibility",
        opt_restore  = "Restore and delete",
        opt_app_more = "Appearance...",
        opt_app_hint = "full tooltip, quick buttons, size, background",
        opt_forget_hint = "\"Forget characters\" asks for a second click to confirm.",
        tool_alarms  = "Alarms...",        tool_alarms_desc = "up to 10 alarms, local or server time",
        tool_tasks   = "Tasks...",         tool_tasks_desc = "daily and weekly, reset on their own",
        tool_loot    = "Loot...",          tool_loot_desc = "recent items, with time and quality filter",
        tool_history = "History...",       tool_history_desc = "the last 10 warnings",
        tool_summary = "Summary now",      tool_summary_desc = "gold, XP, reputation and loot of this session (in chat)",
        opt_general  = "General",
        opt_shown    = "Show",
        opt_locked   = "Lock",
        opt_lang     = "Language",
        opt_reset    = "Reset position",
        opt_alarms   = "Alarms...",
        opt_hint     = "Tick what you want to see on the bar.",
        opt_hint_count = "Bar items: %d of %d on — everything is optional, tick only what you want (hover for details).",
        news_off_bar = " — off (turn it on in Menu > Bar)",
        news_off_general = " — off (turn it on in Menu > General)",
        news_colors  = "colorblind-friendly colors (blue, yellow and orange) and easier-to-read windows",
        opt_colorblind = "Colorblind-friendly colors (blue · yellow · orange)",
        opt_chat     = "Farol messages in:",
        chat_main    = "Main chat (default)",
        chat_hint    = "(new tab: right-click the chat)",
        chat_missing = "%s (not found)",
        chat_set     = "Farol messages now in: %s.",
        chat_set_main = "Farol messages now in the main chat.",
        chat_now     = "Farol messages in: %s. Chat windows: %s.",
        chat_gone    = "the chat window \"%s\" does not exist right now: messages go to the main chat.",
        chat_unknown = "chat window not found: %s. Create a tab with that name (right-click a chat tab → New Window) or use /farol chat main.",
        help_chat    = "  /farol chat Name     - which chat window Farol writes to (e.g. a \"Farol\" tab); /farol chat main goes back to the default",
        news_chat    = "choose which chat window Farol writes to, for example a tab of its own (Menu > General or /farol chat)",
        cb_on        = "colorblind-friendly colors: on (good = blue, warning = yellow, bad = orange).",
        cb_off       = "colorblind-friendly colors: off (good = green, warning = yellow, bad = red).",
        cb_usage     = "usage: /farol colors colorblind || /farol colors default",
        help_colors  = "  /farol colors        - colorblind-friendly colors (colorblind) or the default ones (default)",
        news_packs   = "simpler menu: presets (Basic, Leveling, Gold & farm, Dungeons), a gear to set up each item and grouped warnings",
        pk_label     = "Apply preset:",
        pk_applied   = "Preset %s applied to bar %d (%d changes). Don't like it? Click Undo.",
        pk_applied_1 = "Preset %s applied to bar %d (%d change). Don't like it? Click Undo.",
        bar_pick_info = "Switching bars changes nothing: it only picks which bar you are editing.",
        pk_basic     = "Basic",        pk_desc_basic = "back to the basics: FPS, latency, coordinates, zone, Hearthstone, durability and gold (turns the rest off).",
        pk_leveling  = "Leveling",     pk_desc_leveling = "turns on XP, XP per hour, quest log and Hearthstone.",
        pk_farm      = "Gold & farm",  pk_desc_farm = "turns on gold, gold per hour, bags, junk in bags and farm goals.",
        pk_dungeon   = "Dungeons",     pk_desc_dungeon = "turns on durability, bags, ammo and reagents, dungeon / raid run and resets.",
        pk_undo      = "Undo",
        pk_done      = "preset %s: %d items turned on (Undo in the menu or /farol preset undo).",
        pk_done_1    = "preset %s: %d item turned on (Undo in the menu or /farol preset undo).",
        pk_done_basic = "preset %s: the bar is back to the basics, %d items changed (Undo in the menu or /farol preset undo).",
        pk_done_basic_1 = "preset %s: the bar is back to the basics, %d item changed (Undo in the menu or /farol preset undo).",
        pk_undone    = "preset undone: the bar is back to how it was.",
        pk_nothing   = "nothing to undo.",
        pk_usage     = "usage: /farol preset basic||leveling||farm||dungeons||undo",
        help_pack    = "  /farol preset        - turn on a preset of items (basic, leveling, farm, dungeons) or undo",
        opt_gear     = "Settings",
        gear_hearth  = "the \"Hearthstone ready\" warning (Warnings tab).",
        gear_ammo    = "ammo and reagent limits and warning (Warnings tab).",
        gear_quests  = "quest log warnings (Warnings tab).",
        gear_goals   = "opens the Goals window.",
        gear_farm    = "opens the Goals window (farm goals).",
        gear_clock   = "opens the Alarms window.",
        gear_tasks   = "opens the Tasks window.",
        gear_run     = "opens the Dungeons and raids window.",
        opt_info_default = "Hover an item to see what it shows. The gear next to an item opens its settings.",
        opt_profiles_header = "Profiles (advanced)",
        news_off_warn = " — off (turn it on in Menu > Warnings)",
        tt_rightclick_more = "Right-click: options (%d more items you can turn on).",
        tt_shift_full = "Hold Shift to see all information.",
        tt_more      = "and %d more",
        welcome1     = "Welcome! The bar starts with the basics only: %s.",
        welcome_hub  = "windows open in the Farol hub (/farol hub opens it). Prefer separate windows? /farol hub off.",
        welcome2     = "there are %d more items and several warnings turned off — right-click the bar to choose (or /farol menu). /farol help shows the main commands.",
        news_title   = "new since your last version (most are off by default — turn them on in the menu: right-click the bar):",
        news_rep     = "reputation on the bar",
        news_reset   = "reset countdown",
        news_lootdates = "dates in the loot window",
        news_summary = "session summary (/farol summary)",
        news_breaks  = "break and water reminders",
        news_remind  = "\"Remind in\" 2 to 30 min",
        news_prof    = "professions and trainer warning",
        news_junk    = "junk value in bags",
        news_alts    = "gold of all your characters (/farol gold)",
        news_rested  = "rested XP of your characters",
        news_locks   = "saved instances (/farol lockouts)",
        news_tooltip = "smaller tooltip: each item shows its own (Shift shows everything)",
        news_supply  = "ammo and reagents, with limits you choose",
        news_bars    = "up to 3 bars: in the menu (right-click) pick Bar 2 or 3 and tick \"Show\"",
        news_profiles = "a profile just for this character and \"Copy from...\" (General tab of the menu or /farol profile)",
        news_menu    = "tabbed menu: Bar, Warnings, Tools and General (right-click the bar)",
        opt_profile  = "Profile:",
        opt_copy     = "Copy from...",
        pfl_account  = "Account",
        pfl_account_all = "Account (all characters)",
        pfl_char_only = "This character only",
        pfl_char_short = "This character",
        pfl_none     = "no other profile yet",
        pfl_status_account = "profile: the account one (the same for every character using it).",
        pfl_status_char = "profile: this character only.",
        pfl_set_account = "this character now uses the account profile.",
        pfl_set_char = "this character now has its own profile (starts as a copy of the account one).",
        pfl_copied   = "bars copied from %s to the profile in use (to go back: /farol profile undo).",
        pfl_undone   = "copy undone.",
        pfl_nothing_undo = "nothing to undo.",
        pfl_not_found = "profile not found: %s.",
        pfl_sources  = "you can copy from: %s.",
        pfl_no_name  = "the game has not told the character name yet; try again in a moment.",
        pfl_full     = "profile limit reached; this character keeps the account profile.",
        pfl_usage    = "usage: /farol profile || /farol profile account || /farol profile character || /farol profile copy Name (or account) || /farol profile undo",
        help_profile = "  /farol profile       - account profile or this character only; copy from another (\"copy Name\")",
        opt_bar      = "Editing:",
        opt_card_bar = "Which bar are you editing?", opt_card_bar_sub = "only selects",
        pk_card      = "Quick start", pk_card_sub = "only turns on · can undo",
        tab_bar_hub  = "Bar items",   bar_off_info = "Bar %d is off: pick it and tick “Show this bar”.",
        opt_shown_hub = "Show this bar", opt_locked_hub = "Lock in place",
        opt_card_on  = "%d of %d on", opt_count_hub = "%d of %d items on the bar",
        opt_info_hub = "Hover an item to see what it shows.", opt_gear_word = "set up",
        gen_card_hub = "Farol hub", gen_card_hub_sub = "this look",
        gen_card_chat = "Chat messages", gen_lang_auto = "Auto = game language (%s)",
        gen_card_profile = "Profile", gen_card_profile_sub = "which bars this character uses",
        gen_pfl_account = "the bars are the same on all your characters",
        gen_pfl_char = "only this character uses these bars",
        gen_app_hub = "scale, background, text size, format", gen_restore_sub = "asks for a 2nd click",
        gen_line_reset = "puts the bar back in the middle of the screen", gen_line_sessionReset = "starts gold and XP per hour again",
        gen_line_forget = "the others · one by one: hub > Characters",
        gen_hint_hub = "Hover an option to see what it does.",
        gen_info_hub = "The options in this tab apply to all bars.",
        gen_desc_hub = "Hub: Farol windows open in here, in cards. Off = separate windows: each one opens on its own.",
        gen_desc_hubSearch = "Hub search: the box at the top finds sections, options, items, quests and commands.",
        gen_desc_hubAllNav = "Full side bar: also shows the sections of features that are off. Unchecked, they stay in \"+ More features\".",
        opt_hub_allnav = "Full side bar",
        gen_desc_summary = "Summary on login: gold, XP, reputation and loot of the last session, in the chat.",
        gen_desc_sources = "Splits XP and gold into quests, monsters, loot and vendor in the tooltips and the summary.",
        gen_desc_chat = "Which chat tab Farol writes to. Farol never creates or changes tabs.",
        gen_desc_summaryNow = "Shows now, in the chat, this session's gold, XP, reputation and loot.",
        gen_desc_minimap = "Farol button on the edge of the minimap.",
        gen_desc_minimapLock = "Locks the minimap button so it stays in place.",
        gen_desc_colorblind = "Swaps green and red for blue and orange all over Farol.",
        gen_desc_serverTime = "The bar clock shows the server time instead of your computer's.",
        gen_desc_goldTotal = "The gold on the bar adds up all your characters.",
        gen_desc_appearanceAll = "Scale, background, text and icon size, bar format and quick buttons.",
        gen_desc_pflAccount = "Account: the same bars on all characters.",
        gen_desc_pflChar = "This character: bars of its own (they start as the account's).",
        gen_desc_copy = "Copies the bars of another profile into the one in use (can be undone).",
        gen_desc_reset = "Puts the bar back in the middle of the screen.",
        gen_desc_sessionReset = "Starts this session's gold and XP per hour count again.",
        gen_desc_forget = "Deletes what was saved of your other characters on this realm: gold, level and records (asks for a 2nd click).",
        tools_sub_chars = "pages and records", tools_sub_progress = "goals and what you did",
        tools_sub_items = "where things are", tools_sub_day = "today and reminders",
        tools_hint_hub = "Click a tool to open its section.",
        tools_summary_hub = "\"Summary now\" is in General > Chat messages",
        tools_info_hub = "Hover a tool to see what it does.",
        tools_off_hub = "off · click to turn on", tool_hub_warnings = "Warnings history",
        tool_hub_chars_desc = "gold, level and rest of each character",
        tool_hub_profs_desc = "level of each profession and what's left to train",
        pk_short_basic = "FPS, gold, durability", pk_short_leveling = "XP per hour, quests",
        pk_short_farm = "gold per hour, junk, farm", pk_short_dungeon = "run, resets, ammo",
        opt_hint_count_short = "%d of %d items on the bar · hover an item to see what it shows",
        warn_card_count = "%d of %d",
        bar_n        = "Bar %d",
        bar_off_short = "(off)",
        bar_on       = "on",
        bar_off      = "off",
        bar_editing  = "editing now",
        bars_title   = "Farol — bars (each with its own items, position, appearance and order):",
        bar_selected = "Bar %d selected (%s): the menu, Appearance and Order now change this bar.",
        bar_usage    = "usage: /farol bar || /farol bar N || /farol bar N show || /farol bar N hide (N = 1 to 3)",
        help_bars    = "  /farol bar N         - pick bar 1, 2 or 3 (\"show\" / \"hide\" to turn it on/off)",
        help_news    = "  /farol news          - show the news of the latest versions again",
        desc_fps      = "Frames per second (good 50+, warning 25+).",
        desc_ms       = "Latency: the higher of home and world.",
        desc_mem      = "Lua memory used by the UI and addons.",
        desc_coords   = "Your map position (hidden in instances).",
        desc_zone     = "Current zone name.",
        desc_speed    = "Movement speed (100% = normal running).",
        desc_durab    = "Your most damaged item (alert below 20%).",
        desc_bags     = "Free / total bag slots.",
        desc_junk     = "Vendor value of gray items (Farol never sells).",
        desc_ammo     = "Ammo and reagents of your class; colors follow the limits in the Warnings tab.",
        desc_gold     = "Your gold (and, optionally, all your characters' total).",
        desc_session  = "Gold gained or spent since you logged in.",
        desc_goldh    = "Session gold per hour.",
        desc_xp       = "XP percentage and rested bonus.",
        desc_xph      = "XP per hour and time to the next level.",
        desc_rep      = "Watched faction: standing, progress and rep/hour.",
        desc_prof     = "Professions with level / training limit.",
        desc_clock    = "Local or server time; the gear opens the alarms.",
        desc_reset    = "Time until the daily and weekly reset.",
        desc_playtime = "How long you have been playing this session.",
        desc_friends  = "How many friends are online (no names).",
        desc_guild    = "How many guild members are online (no names).",
        tt_rightclick = "Right-click: options.",
    },
}

ns.STRINGS = STRINGS

local VALID_POINTS = {
    TOPLEFT = true, TOP = true, TOPRIGHT = true,
    LEFT = true, CENTER = true, RIGHT = true,
    BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true,
}

local db -- configurações validadas (preenchida em ADDON_LOADED)

---------------------------------------------------------------------------
-- Utilidades
---------------------------------------------------------------------------

-- Só na janela de chat do PRÓPRIO jogador (AddMessage local, nada é enviado): a escolhida em "Mensagens do Farol em"
-- (ns.ChatTarget) ou, se ela não existir mais, o chat principal.
local function Print(msg)
    local target = DEFAULT_CHAT_FRAME
    if ns.ChatTarget then
        local ok, frame = pcall(ns.ChatTarget)
        if ok and frame then target = frame end
    end
    if not pcall(target.AddMessage, target, PREFIX .. tostring(msg)) and target ~= DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage(PREFIX .. tostring(msg))
    end
end

-- Idioma ativo: escolha do usuário, ou o idioma do cliente quando "auto".
local function CurrentLang()
    local lang = db and db.lang or "auto"
    if lang == "auto" then
        local locale = GetLocale and GetLocale() or "enUS"
        return (locale == "ptBR" or locale == "ptPT") and "pt" or "en"
    end
    return lang
end

-- Busca um texto traduzido; cai para inglês se faltar.
local function T(key)
    local lang = STRINGS[CurrentLang()] or STRINGS.en
    return lang[key] or STRINGS.en[key] or key
end

ns.T = T
ns.ICON = ICON

-- Janelas do Farol ficam na mesma camada de desenho; sem isto, uma janela recém-aberta pode
-- ficar atrás de outra (ex.: Alarmes atrás do menu). Toda janela aberta vem para a frente, e
-- clicar em qualquer uma a traz para a frente (como as janelas do próprio jogo).
-- Escala que faz a janela caber na tela do jogador (3.34.1): a área útil depende da resolução e da escala da
-- interface (até ~835 x 668 numa tela 5:4 com a escala no máximo). Nunca aumenta: só diminui o que não cabe.
function ns.ScreenFit(frame, want)
    want = want or 1
    if not (frame and frame.GetWidth and UIParent and UIParent.GetWidth) then return want end
    local ok1, sw = pcall(UIParent.GetWidth, UIParent)
    local ok2, sh = pcall(UIParent.GetHeight, UIParent)
    local ok3, w = pcall(frame.GetWidth, frame)
    local ok4, h = pcall(frame.GetHeight, frame)
    if not (ok1 and ok2 and ok3 and ok4) then return want end
    for _, v in ipairs({ sw or 0, sh or 0, w or 0, h or 0 }) do -- todos números (o 0 cobre o nil)
        if type(v) ~= "number" or v ~= v or v <= 0 or v > 1e5 then return want end
    end
    return math.max(0.4, math.min(want, sw * 0.96 / w, sh * 0.96 / h))
end

function ns.MakeToplevel(frame)
    if frame.SetToplevel then frame:SetToplevel(true) end
    -- Fundo opaco por baixo da textura de diálogo: o cenário não aparece através da janela (acessibilidade: contraste).
    if frame.CreateTexture and not frame.farolBacking then
        local bg = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
        bg:SetPoint("TOPLEFT", 11, -12)
        bg:SetPoint("BOTTOMRIGHT", -12, 11)
        if bg.SetColorTexture then bg:SetColorTexture(0.05, 0.05, 0.07, 0.94) else bg:SetTexture(0.05, 0.05, 0.07, 0.94) end
        frame.farolBacking = bg
    end
    if frame.HookScript then
        frame:HookScript("OnShow", function(self)
            -- Antes do Hub.Watch (registrado depois): a Central encaixa a janela com a escala dela.
            if not self.farolDocked and not self.farolOwnScale and self.SetScale then
                local s = ns.ScreenFit(self, 1)
                if s < 1 or self.farolFitted then self:SetScale(s); self.farolFitted = s < 1 end
            end
            self:Raise()
        end)
    end
    if ns.Hub and ns.Hub.Watch then ns.Hub.Watch(frame) end -- estilo detalhado: a janela abre dentro da Central
end
-- Texto de apoio (dicas, "vazio"): cinza claro em vez da fonte apagada do jogo (contraste >= 4,5:1).
function ns.Dim(fs)
    if fs and fs.SetTextColor then fs:SetTextColor(0.75, 0.75, 0.75) end
    return fs
end
-- Apara espaços em tempo linear, depois de cortar em maxBytes. O padrão "^%s*(.-)%s*$" fica quadrático com
-- muitos espaços seguidos: um arquivo salvo adulterado com um nome enorme travaria o jogo ao entrar.
function ns.Trim(text, maxBytes)
    if type(text) ~= "string" then return "" end
    text = string.sub(text, 1, maxBytes or 1024)
    local first = string.find(text, "%S")
    if not first then return "" end
    local last = #text
    while last > first and string.find(string.sub(text, last, last), "^%s$") do last = last - 1 end
    return string.sub(text, first, last)
end
-- Os "max" últimos itens válidos de uma lista salva (do mais antigo para o mais novo), em tempo linear: percorre do
-- fim e para ao juntar "max" (antes, tirar o mais antigo um por vez travava com uma lista adulterada enorme).
function ns.KeepLast(list, max, clean)
    local picked = {}
    if type(list) ~= "table" then return picked end
    local n = #list
    if type(n) ~= "number" or n ~= n then return picked end
    for i = n, 1, -1 do
        local value = clean(list[i])
        if value ~= nil then
            picked[#picked + 1] = value
            if #picked >= max then break end
        end
    end
    for i = 1, math.floor(#picked / 2) do -- volta à ordem original
        picked[i], picked[#picked - i + 1] = picked[#picked - i + 1], picked[i]
    end
    return picked
end
-- Plural: com n == 1 usa a chave "<key>_1" (se existir); senão, a chave normal (mesmos %d/%s nas duas).
function ns.TN(key, n)
    if n == 1 then
        local one = T(key .. "_1")
        if one ~= key .. "_1" then return one end
    end
    return T(key)
end
-- Botão que apaga algo: o 1º clique pergunta ("Apagar 23 itens?"), o 2º, em até 5 s, faz. Sem nada a perder
-- (count 0), faz direto. Quem atualiza a janela zera a pergunta (button.farolAsk = nil).
function ns.ConfirmClick(button, count, question, action)
    local ok, now = pcall(GetTime)
    if not ok or type(now) ~= "number" or now ~= now then now = 0 end
    if count == 0 or (button.farolAsk and now - button.farolAsk >= 0 and now - button.farolAsk <= 5) then
        button.farolAsk = nil
        action()
    else
        button.farolAsk = now
        button:SetText(string.format(ns.TN(question, count), count))
    end
end
-- Tab passa para o próximo campo de número da lista (e o último volta ao primeiro). Só grava se o valor mudou,
-- usando box.farolApply(box) (a mesma ação do Enter).
function ns.TabChain(list)
    for i, box in ipairs(list) do
        box:SetScript("OnEditFocusGained", function(self) self.farolStart = self:GetText() end)
        box:SetScript("OnTabPressed", function(self)
            if self.farolApply and self:GetText() ~= self.farolStart then self.farolApply(self) end
            self:ClearFocus()
            local nextBox = list[i % #list + 1]
            if nextBox and nextBox.SetFocus and nextBox:IsShown() then nextBox:SetFocus() end
        end)
    end
end
-- Texto-guia (3.24): frase cinza dentro da caixa vazia ("Nova tarefa..."); some ao clicar ou digitar.
-- Os scripts que a caixa já tem continuam valendo (HookScript chama os dois).
function ns.UpdatePlaceholder(box)
    local hint = box and box.farolHint
    if not hint then return end
    hint:SetText(T(box.farolHintKey))
    local focused = box.HasFocus and box:HasFocus()
    if (box:GetText() or "") == "" and not focused then hint:Show() else hint:Hide() end
end
function ns.Placeholder(box, key, anchor)
    if not box.HookScript then return end -- sem HookScript (cliente antigo) a frase não saberia sumir: fica sem ela
    local hint = ns.Dim(box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    hint:SetPoint(anchor or "LEFT", box, anchor or "LEFT", 2, 0) -- caixa de várias linhas: "TOPLEFT"
    if not anchor then -- uma linha: a frase-guia nunca passa da caixa (3.31.2)
        hint:SetPoint("RIGHT", box, "RIGHT", -4, 0)
        if hint.SetWordWrap then hint:SetWordWrap(false) end
        hint:SetJustifyH("LEFT")
    end
    box.farolHint, box.farolHintKey = hint, key
    local function Update() ns.UpdatePlaceholder(box) end
    box:HookScript("OnTextChanged", Update)
    box:HookScript("OnEditFocusGained", function() hint:Hide() end)
    box:HookScript("OnEditFocusLost", Update)
    Update()
    return hint
end
-- Faixa "Apagada: X [Desfazer]" (3.24): o mesmo rodapé em todas as janelas, com fundo dourado bem leve.
-- ns.UndoBar cria o fundo; ns.ShowUndo(frame, texto) mostra a faixa (texto = nil esconde tudo).
function ns.UndoBar(frame)
    local back = frame:CreateTexture(nil, "BORDER")
    back:SetPoint("TOPLEFT", frame.undoText, "TOPLEFT", -6, 9)
    back:SetPoint("BOTTOMRIGHT", frame.undo, "BOTTOMRIGHT", 4, -4)
    if back.SetColorTexture then back:SetColorTexture(1, 0.84, 0.35, 0.08) else back:SetTexture(1, 0.84, 0.35, 0.08) end
    frame.undoBack = back
    back:Hide()
end
function ns.ShowUndo(frame, text, buttonText)
    if text then
        frame.undoText:SetText(text); frame.undo:SetText(buttonText)
        frame.undoText:Show(); frame.undo:Show()
        if frame.undoBack then frame.undoBack:Show() end
    else
        frame.undoText:Hide(); frame.undo:Hide()
        if frame.undoBack then frame.undoBack:Hide() end
    end
end
ns.Print = Print
ns.GetDB = function() return db end

-- Garante que SavedVariables tenham só os tipos/valores esperados.
-- Um arquivo corrompido ou editado à mão nunca quebra o addon.
local function SanitizeDB(saved)
    local clean = {}
    if type(saved) ~= "table" then saved = {} end

    for key, default in pairs(DEFAULTS) do
        local value = saved[key]
        if type(value) ~= type(default) then
            value = default
        end
        clean[key] = value
    end

    if not VALID_POINTS[clean.point] then clean.point = DEFAULTS.point end
    if not VALID_POINTS[clean.relPoint] then clean.relPoint = DEFAULTS.relPoint end
    if not VALID_LANGS[clean.lang] then clean.lang = DEFAULTS.lang end
    local snooze = clean.snoozeMinutes
    if snooze ~= math.floor(snooze) or snooze < 1 or snooze > 60 then clean.snoozeMinutes = DEFAULTS.snoozeMinutes end
    -- Aparência: números fora da faixa (ou NaN) voltam ao padrão.
    if clean.scale ~= clean.scale or clean.scale < 0.5 or clean.scale > 2 then clean.scale = DEFAULTS.scale end
    if clean.hubScale ~= clean.hubScale or clean.hubScale < 0.7 or clean.hubScale > 1.3 then clean.hubScale = DEFAULTS.hubScale end
    if clean.hubW ~= clean.hubW or clean.hubW < 500 or clean.hubW > 2400 then clean.hubW = DEFAULTS.hubW end
    if clean.hubH ~= clean.hubH or clean.hubH < 500 or clean.hubH > 1600 then clean.hubH = DEFAULTS.hubH end
    clean.hubW, clean.hubH = math.floor(clean.hubW), math.floor(clean.hubH)
    if clean.bgAlpha ~= clean.bgAlpha or clean.bgAlpha < 0 or clean.bgAlpha > 1 then clean.bgAlpha = DEFAULTS.bgAlpha end
    -- Largura da barra: 0 (uma linha), 1 (uma coluna) ou de 2 a 4000 pixels.
    if clean.barWidth ~= clean.barWidth or clean.barWidth < 0 or clean.barWidth > 4000 then
        clean.barWidth = DEFAULTS.barWidth
    end
    clean.barWidth = math.floor(clean.barWidth)
    -- Quem usava a antiga "barra vertical" continua vendo uma coluna.
    if saved.vertical == true and saved.barWidth == nil then clean.barWidth = 1 end
    if clean.fontSize ~= math.floor(clean.fontSize) or clean.fontSize < 8 or clean.fontSize > 24 then
        clean.fontSize = DEFAULTS.fontSize
    end
    if clean.iconSize ~= math.floor(clean.iconSize) or clean.iconSize < 10 or clean.iconSize > 32 then
        clean.iconSize = DEFAULTS.iconSize
    end

    -- Limita deslocamentos a valores razoáveis.
    local limit = 5000
    if clean.x ~= clean.x or clean.x > limit or clean.x < -limit then clean.x = DEFAULTS.x end
    if clean.y ~= clean.y or clean.y > limit or clean.y < -limit then clean.y = DEFAULTS.y end

    -- Itens visíveis: só chaves conhecidas, só booleanos; o resto é descartado.
    local savedItems = type(saved.items) == "table" and saved.items or {}
    clean.items = {}
    for _, key in ipairs(ITEM_ORDER) do
        local value = savedItems[key]
        if type(value) == "boolean" then
            clean.items[key] = value
        elseif value == nil and next(savedItems) ~= nil then
            clean.items[key] = false -- regra 8: quem já usa o Farol recebe item novo desligado
        else
            clean.items[key] = ITEM_DEFAULTS[key] -- padrão do item (instalação nova)
        end
    end
    -- Estilo detalhado (Central do Farol): aprovado pelo dono (3.28) só em INSTALAÇÃO NOVA (sem itens salvos).
    -- Quem já usa o Farol continua no estilo simples até escolher (regra 8: atualizar nunca liga nada).
    if saved.hub == nil and next(savedItems) == nil then clean.hub = true end
    -- Visual novo da Central (3.54): aprovado pelo dono também só em INSTALAÇÃO NOVA; quem já usa continua no de sempre.
    if saved.hubNew == nil and next(savedItems) == nil then clean.hubNew = true end
    -- Primeiros passos (3.36): só a instalação nova abre a página sozinha, uma vez (Start.TakePending apaga).
    if next(savedItems) == nil and saved.startPending == nil then clean.startPending = true end

    return clean
end

---------------------------------------------------------------------------
-- Versão 3: perfis e barras. No disco, o que é de cada barra fica em profiles.account.bars[N]; o resto (idioma,
-- alarmes, avisos, saques, personagens...) continua no FarolDB. No código, db.items, db.scale etc. continuam
-- funcionando: um metatable leva essas chaves para a barra ativa. Dados antigos (2.x, tudo "solto") e novos (3.x)
-- passam pela MESMA validação de sempre (SanitizeDB, Order.Sanitize) antes de serem montados no formato novo.
---------------------------------------------------------------------------

local Profiles = { DATA_VERSION = 3, MAX_BARS = 3 } -- uma só variável local (o Core está perto do limite de 200 do Lua)
Profiles.BAR_KEYS = { "shown", "locked", "point", "relPoint", "x", "y", "scale", "bgAlpha", "border", "barWidth",
                   "fontSize", "iconSize", "icons", "hideCombat", "hideInstance", "items", "order" }
Profiles.BAR_KEY = {}
for _, key in ipairs(Profiles.BAR_KEYS) do Profiles.BAR_KEY[key] = true end
ns.BAR_KEYS = Profiles.BAR_KEYS

-- Barra N do perfil da conta, se o arquivo salvo tiver o formato 3.x (tudo validado depois, como sempre).
function Profiles.SavedBar(saved, n)
    if type(saved) ~= "table" then return nil end
    local profiles = rawget(saved, "profiles")
    local account = type(profiles) == "table" and profiles.account
    local bars = type(account) == "table" and account.bars
    local bar = type(bars) == "table" and bars[n or 1]
    return type(bar) == "table" and bar or nil
end

-- Posição padrão das barras 2 e 3: logo abaixo da barra 1, para não ficarem uma em cima da outra.
function Profiles.DefaultY(n) return DEFAULTS.y - 40 * ((n or 1) - 1) end

-- Barras 2 e 3: a mesma validação da barra 1 (SanitizeDB e Order.Sanitize), só com os campos de barra.
-- Começam escondidas; o jogador liga no menu (Barra 2 / Barra 3 → Mostrar) ou com /farol barra 2 mostrar.
-- Também serve de cópia validada de uma barra (tabelas novas, nada compartilhado com o original).
function Profiles.CleanBar(raw, n)
    if type(raw) ~= "table" then raw = {} end
    local clean = SanitizeDB(raw)
    local bar = {}
    for _, key in ipairs(Profiles.BAR_KEYS) do bar[key] = clean[key] end
    bar.order = ns.Order.Sanitize(raw.order)
    if type(raw.shown) ~= "boolean" then bar.shown = (n == 1) end
    if type(raw.y) ~= "number" or bar.y ~= raw.y then bar.y = Profiles.DefaultY(n) end
    return bar
end

function Profiles.SanitizeBar(saved, n) return Profiles.CleanBar(Profiles.SavedBar(saved, n), n) end

-- Cópia validada das barras 1..3 (para perfis novos, "Copiar de..." e "desfazer").
function Profiles.CopyBars(bars)
    local copy = {}
    for n = 1, Profiles.MAX_BARS do copy[n] = Profiles.CleanBar(type(bars) == "table" and bars[n] or nil, n) end
    return copy
end

-- Visão "solta" (como na 2.x) dos dados salvos, para a validação de sempre: campos da barra vêm do perfil.
function Profiles.Flatten(saved)
    if type(saved) ~= "table" then return saved end
    local flat = {}
    for key, value in pairs(saved) do flat[key] = value end
    local bar = Profiles.SavedBar(saved)
    if bar then
        for _, key in ipairs(Profiles.BAR_KEYS) do
            if bar[key] ~= nil then flat[key] = bar[key] end
        end
    end
    flat.profiles, flat.activeBar, flat.dataVersion = nil, nil, nil
    return flat
end

Profiles.PROXY = {
    __index = function(t, key)
        if Profiles.BAR_KEY[key] then
            return Profiles.active[Profiles.cur or 1][key]
        end
    end,
    __newindex = function(t, key, value)
        if Profiles.BAR_KEY[key] then
            Profiles.active[Profiles.cur or 1][key] = value
        else
            rawset(t, key, value)
        end
    end,
}

-- Move os campos de barra (já validados) para profiles.account.bars[1], junta as barras 2 e 3 (já validadas)
-- e liga o metatable. db.items, db.scale... = a barra atual (Profiles.cur: a escolhida no menu ou a que está
-- sendo desenhada).
function Profiles.Build(clean, extra)
    local bar = {}
    for _, key in ipairs(Profiles.BAR_KEYS) do
        bar[key] = rawget(clean, key)
        rawset(clean, key, nil)
    end
    local bars = { bar }
    for n = 2, Profiles.MAX_BARS do bars[n] = extra and extra[n] or Profiles.SanitizeBar(nil, n) end
    rawset(clean, "profiles", { account = { bars = bars }, chars = {} })
    Profiles.active, Profiles.mode = bars, "account" -- perfil em uso (conta ou só deste personagem)
    rawset(clean, "activeBar", 1)
    rawset(clean, "dataVersion", Profiles.DATA_VERSION)
    Profiles.cur = 1
    return setmetatable(clean, Profiles.PROXY)
end

-- Dados (validados) da barra N, sem passar pelo metatable.
function Profiles.Data(n) return Profiles.active[n] end

-- Executa uma leitura de dados isolada: qualquer erro/bloqueio vira nil.
local function Safe(fn, ...)
    local ok, a, b, c = pcall(fn, ...)
    if ok then return a, b, c end
    return nil
end

-- WoW Forever / Midnight podem marcar valores como "secretos" (secret values);
-- não podemos fazer contas com eles, então os tratamos como indisponíveis.
local function IsSecret(v)
    return issecretvalue ~= nil and issecretvalue(v) or false
end
ns.IsSecret = IsSecret

local function FormatMoney(copper)
    copper = tonumber(copper) or 0
    local gold = math.floor(copper / 10000)
    local silver = math.floor((copper % 10000) / 100)
    local cop = copper % 100
    return string.format("%d|cffffd700g|r %d|cffc7c7cfs|r %d|cffeda55fc|r", gold, silver, cop)
end

-- Cores: verde (bom), amarelo (médio), vermelho (ruim).
local GREEN, YELLOW, RED = "|cff00ff00", "|cffffff00", "|cffff6666" -- trocadas por Profiles.ApplyPalette
-- Paleta das cores de estado, usada por todos os módulos (ns.C.good/warn/bad/dim). "Cores para daltonismo" troca
-- verde/vermelho por azul/laranja (distintas em protanopia, deuteranopia e tritanopia; contraste >= 4,5:1).
ns.C = { good = "|cff40ff40", warn = "|cffffff3a", bad = "|cffff6666", dim = "|cffb3b3b3" }

local function ColorLowIsGood(value, good, ok)
    if value <= good then return GREEN end
    if value <= ok then return YELLOW end
    return RED
end

local function ColorHighIsGood(value, good, ok)
    if value >= good then return GREEN end
    if value >= ok then return YELLOW end
    return RED
end

---------------------------------------------------------------------------
-- Leitura de dados compatível com várias versões do cliente
---------------------------------------------------------------------------

local function GetFPS()
    return math.floor((GetFramerate() or 0) + 0.5)
end

local function GetLatency()
    -- 3.3.5a retorna (entrada, saída, latência); clientes modernos retornam também latencyWorld.
    local _, _, home, world = GetNetStats()
    home = tonumber(home) or 0
    world = tonumber(world) or 0
    return math.max(home, world), home, world
end

local function GetCoordsRaw()
    if C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition then
        local mapID = C_Map.GetBestMapForUnit("player")
        if mapID then
            local pos = C_Map.GetPlayerMapPosition(mapID, "player")
            if pos then
                local x, y = pos:GetXY()
                if x and y and (x > 0 or y > 0) then return x, y end
            end
        end
    elseif GetPlayerMapPosition then
        local x, y = GetPlayerMapPosition("player")
        if x and y and (x > 0 or y > 0) then return x, y end
    end
    return nil -- instâncias e alguns mapas não informam posição
end

local function GetCoords()
    local x, y = Safe(GetCoordsRaw)
    if x == nil or IsSecret(x) or IsSecret(y) then return nil end
    return x, y
end

local function GetZones()
    local zone = (GetRealZoneText and GetRealZoneText()) or (GetZoneText and GetZoneText()) or ""
    local sub = GetSubZoneText and GetSubZoneText() or ""
    if IsSecret(zone) then zone = "" end
    if IsSecret(sub) then sub = "" end
    return zone, sub
end

-- Durabilidade: guardada em cache e recalculada só quando o equipamento muda.
local durability = { lowest = nil, damaged = {} }
ns.GetLowestDurability = function() return durability.lowest end -- usado por Warnings.lua

local function ScanDurabilityRaw()
    local lowest, damaged = nil, {}
    for slot = 1, 19 do -- espaços de equipamento
        local cur, max = GetInventoryItemDurability(slot)
        if cur and max and not IsSecret(cur) and not IsSecret(max) and max > 0 then
            local pct = cur / max * 100
            if not lowest or pct < lowest then lowest = pct end
            if pct < 100 then
                damaged[#damaged + 1] = { slot = slot, pct = pct }
            end
        end
    end
    table.sort(damaged, function(a, b) return a.pct < b.pct end)
    durability.lowest, durability.damaged = lowest, damaged
end

local function ScanDurability()
    if not pcall(ScanDurabilityRaw) then
        durability.lowest, durability.damaged = nil, {}
    end
end

-- Estado da sessão (desde que você entrou no jogo, deu /reload ou zerou a sessão).
local session = { startMoney = nil, startTime = nil, xpGained = 0 }
local RATE_MIN_SECONDS = 60 -- taxas por hora só aparecem depois de 1 minuto (evita números absurdos)

-- Soma o XP ganho desde a última leitura, inclusive quando o personagem sobe de nível.
local function SampleXP()
    local level = UnitLevel("player")
    local cur, max = UnitXP("player"), UnitXPMax("player")
    if type(cur) ~= "number" or type(max) ~= "number" or IsSecret(cur) or IsSecret(max) then return end
    if session.lastXP then
        local before = session.xpGained
        if level > session.lastLevel then
            session.xpGained = session.xpGained + math.max(0, session.lastMax - session.lastXP) + cur
        elseif cur > session.lastXP then
            session.xpGained = session.xpGained + (cur - session.lastXP)
        end
        if session.xpGained > before and ns.Sources then pcall(ns.Sources.OnXP, session.xpGained - before) end
    end
    session.lastXP, session.lastMax, session.lastLevel = cur, max, level
end

-- Reputação da facção acompanhada (a marcada como "Mostrar como barra de experiência" no painel de
-- reputação). O nome da função mudou entre versões: clientes modernos usam
-- C_Reputation.GetWatchedFactionData; os antigos, GetWatchedFactionInfo. Tentamos as duas.
-- Devolve (dados, nome da função) ou nil se não houver facção acompanhada.
local function GetWatchedFaction()
    if C_Reputation and C_Reputation.GetWatchedFactionData then
        local data = C_Reputation.GetWatchedFactionData()
        if type(data) == "table" and data.name then
            return { id = data.factionID or data.name, name = data.name, reaction = data.reaction,
                     min = data.currentReactionThreshold, max = data.nextReactionThreshold,
                     value = data.currentStanding }, "C_Reputation"
        end
    end
    if GetWatchedFactionInfo then
        local name, reaction, min, max, value, id = GetWatchedFactionInfo()
        if name then
            return { id = id or name, name = name, reaction = reaction, min = min, max = max, value = value },
                "GetWatchedFactionInfo"
        end
    end
    return nil
end
ns.GetWatchedFaction = GetWatchedFaction

-- Dados utilizáveis: texto e números de verdade, nada bloqueado pelo jogo.
local function ValidFaction(f)
    if type(f) ~= "table" or type(f.name) ~= "string" or IsSecret(f.name) then return false end
    for _, key in ipairs({ "reaction", "min", "max", "value" }) do
        local v = f[key]
        -- número de verdade: nem bloqueado, nem NaN, nem infinito
        if type(v) ~= "number" or IsSecret(v) or v ~= v or v == math.huge or v == -math.huge then return false end
    end
    return true
end

-- Nome da facção pronto para mostrar: "|" vira barra literal (nada de códigos/links) e no máximo 48 bytes.
local function FactionName(name)
    name = string.gsub(name, "|", "||")
    if #name > 48 then
        local cut = string.sub(name, 1, 48)
        local nextByte = string.byte(name, 49)
        if nextByte >= 128 and nextByte < 192 then -- a letra seguinte ficaria cortada no meio (UTF-8)
            cut = string.gsub(cut, "[\192-\255][\128-\191]*$", "")
        end
        name = cut .. "..."
    end
    return name
end

-- Progresso no nível atual, sempre dentro da faixa: atual, total e % (0 a 100). nil se o nível não tem faixa.
local function RepProgress(f)
    local total = f.max - f.min
    if total <= 0 then return nil end
    local cur = math.max(0, math.min(total, f.value - f.min))
    return cur, total, math.floor(cur / total * 100)
end

---------------------------------------------------------------------------
-- Profissões: nível e máximo do treinamento (só leitura).
-- Clientes modernos: GetProfessions + GetProfessionInfo. Antigos (3.3.5a / clássico): GetSkillLineInfo,
-- grupo "Profissões" (as que podem ser abandonadas) e o grupo seguinte ("Profissões secundárias").
---------------------------------------------------------------------------

local PROF_FINAL = 300 -- último limite do estilo clássico: aqui não há mais instrutor para procurar

local function ValidProf(name, level, max)
    if type(name) ~= "string" or name == "" or IsSecret(name) then return false end
    for _, v in pairs({ level = level or false, max = max or false }) do -- nil vira false: ipairs pararia no nil
        if type(v) ~= "number" or IsSecret(v) or v ~= v or v < 0 or v > 100000 then return false end
    end
    return max > 0
end

local function AddProf(list, name, level, max, primary)
    if ValidProf(name, level, max) then
        list[#list + 1] = { name = name, level = math.floor(math.min(level, max)), max = math.floor(max),
                            primary = primary and true or false }
    end
end

-- 3.62.1: a leitura fica guardada (a barra e a Início pediam 2x/s; no jogo: ~165 KB/min só disto). Refeita quando o
-- jogo avisa que as perícias mudaram (Profiles.profWatch) ou a cada PROF_TTL s. A lista devolvida é compartilhada:
-- só para ler. Leitura que falhou (nil) não é guardada.
Profiles.PROF_TTL = 30
function Profiles.ProfTouch() Profiles.profCache = nil end
local function ReadProfessions()
    local cache = Profiles.profCache
    local okNow, now = pcall(GetTime)
    now = okNow and type(now) == "number" and now == now and now or nil
    if cache and now and now >= cache.at and now - cache.at < Profiles.PROF_TTL then return cache.list, cache.source end
    local list, source = Profiles.ReadProfessionsNow()
    if list and now then Profiles.profCache = { list = list, source = source, at = now } else Profiles.profCache = nil end
    return list, source
end
function Profiles.ReadProfessionsNow()
    if GetProfessions and GetProfessionInfo then
        local ok, p1, p2, _, fishing, cooking, firstAid = pcall(GetProfessions)
        if ok then
            local list = {}
            for _, slot in ipairs({ { p1, true }, { p2, true }, { cooking }, { firstAid }, { fishing } }) do
                if type(slot[1]) == "number" then
                    local okInfo, name, _, level, max = pcall(GetProfessionInfo, slot[1])
                    if okInfo then AddProf(list, name, level, max, slot[2]) end
                end
            end
            if #list > 0 or not (GetNumSkillLines and GetSkillLineInfo) then return list, "GetProfessions" end
        end
    end
    if GetNumSkillLines and GetSkillLineInfo then
        local ok, count = pcall(GetNumSkillLines)
        if not ok or type(count) ~= "number" then return nil end
        local entries, header, profHeader = {}, 0, nil
        for i = 1, math.min(count, 200) do
            local okLine, name, isHeader, _, level, _, _, max, abandonable = pcall(GetSkillLineInfo, i)
            if okLine then
                if isHeader then
                    header = header + 1
                else
                    entries[#entries + 1] = { name, level, max, abandonable, header }
                    if abandonable and not profHeader then profHeader = header end
                end
            end
        end
        local list = {}
        for _, e in ipairs(entries) do
            if profHeader and (e[5] == profHeader or (e[5] == profHeader + 1 and not e[4])) then
                AddProf(list, e[1], e[2], e[3], e[4])
            end
        end
        return list, "GetSkillLineInfo"
    end
    return nil
end
ns.ReadProfessions = ReadProfessions -- usado pelo aviso de "procure um instrutor"
do
    Profiles.profWatch = CreateFrame("Frame")
    for _, event in ipairs({ "SKILL_LINES_CHANGED", "CHAT_MSG_SKILL", "TRADE_SKILL_LIST_UPDATE", "LEARNED_SPELL_IN_TAB",
        "SPELLS_CHANGED", "PLAYER_ENTERING_WORLD" }) do
        pcall(Profiles.profWatch.RegisterEvent, Profiles.profWatch, event) -- evento que o cliente não tem: ignorado
    end
    Profiles.profWatch:SetScript("OnEvent", function() Profiles.ProfTouch() end)
end
ns.PROF_FINAL = PROF_FINAL

-- Situação no treinamento: "cap" (parou: procure um instrutor), "near" (faltam até 5), "final" ou "ok".
local function ProfState(p)
    if p.max >= PROF_FINAL then return p.level >= p.max and "final" or "ok" end
    if p.level >= p.max then return "cap" end
    if p.max - p.level <= 5 then return "near" end
    return "ok"
end
ns.ProfState = ProfState

local PROF_COLORS = { cap = "|cffff6666", near = "|cffffff3a", final = "|cff40ff40" } -- Profiles.ApplyPalette

local function ProfText(p)
    local value = p.level .. "/" .. p.max
    local color = PROF_COLORS[ProfState(p)]
    if color then value = color .. value .. "|r" end
    return value
end

-- Pontos ganhos nesta sessão, por nome da profissão.
local function SampleProfs()
    local list = ReadProfessions()
    if not list then return end
    session.profStart = session.profStart or {}
    for _, p in ipairs(list) do
        if session.profStart[p.name] == nil then session.profStart[p.name] = p.level end
    end
end

local function ProfGain(p)
    local start = session.profStart and session.profStart[p.name]
    return start and math.max(0, p.level - start) or 0
end

-- Soma a reputação ganha na facção acompanhada; trocar de facção recomeça a contagem.
local function SampleRep()
    local f = GetWatchedFaction()
    if not ValidFaction(f) then return end
    if session.repID ~= f.id then
        session.repID, session.repLast, session.repGained, session.repStart = f.id, f.value, 0, GetTime()
        session.repName, session.repFrom, session.repTo = f.name, f.reaction, f.reaction
        return
    end
    if f.value > session.repLast then
        session.repGained = session.repGained + (f.value - session.repLast)
    end
    session.repLast = f.value
    session.repTo = f.reaction
end

local function ResetSession()
    session.startMoney = Profiles.Money() -- também guarda a primeira leitura válida (Profiles.lastMoney)
    session.startTime = GetTime()
    session.startClock = time() -- hora do relógio: separa os saques e avisos desta sessão
    local okLevel, level = pcall(UnitLevel, "player")
    session.startLevel = (okLevel and type(level) == "number" and not IsSecret(level)) and level or nil
    session.xpGained = 0
    session.lastXP = nil
    session.repID = nil -- recomeça a contagem de reputação
    session.profStart = nil -- e a das profissões
    if ns.Sources then pcall(ns.Sources.Reset) end -- e a de onde vem o XP e o ouro
    pcall(SampleXP)
    pcall(SampleRep)
    pcall(SampleProfs)
end

local function StartSession()
    if session.startTime then return end
    ResetSession()
end

local function GetMemoryMB()
    return (collectgarbage("count") or 0) / 1024 -- leitura barata, sem travar o jogo
end

local function GetSpeedPercent()
    local current, run = GetUnitSpeed("player")
    local base = BASE_MOVEMENT_SPEED or 7
    local speed = (current and current > 0) and current or run or 0
    return speed / base * 100
end

---------------------------------------------------------------------------
-- Ouro dos seus personagens (FarolDB.chars[reino][nome] = { gold, level, t }).
-- Cada personagem só registra o PRÓPRIO ouro e nível, quando você joga com ele. Fica só no seu computador.
---------------------------------------------------------------------------

local MAX_REALMS, MAX_CHARS = 20, 60

-- Nome de personagem ou reino aceitável: texto de 1 a 48 bytes, sem "|" nem caracteres de controle.
local function ValidName(name)
    return type(name) == "string" and not IsSecret(name) and #name >= 1 and #name <= 48
        and not string.find(name, "[|%c]")
end

-- Mantém os "limit" itens mais recentes (maior t; empate: nome), em ordem fixa (pairs não tem ordem garantida).
local function KeepRecent(map, limit, recentOf)
    local keys = {}
    for key in pairs(map) do keys[#keys + 1] = key end
    if #keys <= limit then return map end
    table.sort(keys, function(a, b)
        local ta, tb = recentOf(map[a]), recentOf(map[b])
        if ta ~= tb then return ta > tb end
        return a < b
    end)
    local kept = {}
    for i = 1, limit do kept[keys[i]] = map[keys[i]] end
    return kept
end

ns.ValidName, ns.KeepRecent = ValidName, KeepRecent -- também usados por Completed.lua

local function SanitizeChars(saved)
    local clean = {}
    if type(saved) ~= "table" then return clean end
    for realm, chars in pairs(saved) do
        if ValidName(realm) and type(chars) == "table" then
            local list, count = {}, 0
            for name, info in pairs(chars) do
                if ValidName(name) and type(info) == "table" then
                    local gold, level, t = info.gold, info.level, info.t
                    if type(gold) == "number" and gold == gold and gold >= 0 and gold <= 1e12
                            and type(level) == "number" and level >= 1 and level <= 200
                            and type(t) == "number" and t >= 0 and t < 4102444800 then
                        local entry = { gold = math.floor(gold), level = math.floor(level), t = math.floor(t) }
                        -- Descanso (opcional): XP descansado, XP do nível e se estava em estalagem/cidade.
                        local rest, max = info.rest, info.max
                        if type(rest) == "number" and rest == rest and rest >= 0 and rest <= 1e9
                                and type(max) == "number" and max >= 1 and max <= 1e9 then
                            entry.rest, entry.max = math.floor(rest), math.floor(max)
                            entry.inn = info.inn == true
                        end
                        -- Instâncias salvas (opcional): nome, chefes mortos/total e quando o bloqueio acaba.
                        if type(info.locks) == "table" then
                            local locks = {}
                            for _, lock in ipairs(info.locks) do
                                if #locks >= 20 then break end
                                if type(lock) == "table" and type(lock.n) == "string" and #lock.n >= 1 and #lock.n <= 64
                                        and not string.find(lock.n, "[|%c]")
                                        and type(lock.r) == "number" and lock.r == lock.r and lock.r > 0 and lock.r < 4102444800 then
                                    local k, b = lock.k, lock.b
                                    if type(k) ~= "number" or k ~= k or k < 0 or k > 50 then k = nil end
                                    if type(b) ~= "number" or b ~= b or b < 1 or b > 50 then b = nil end
                                    if k and b and k > b then k = b end
                                    locks[#locks + 1] = { n = lock.n, r = math.floor(lock.r),
                                                          k = k and math.floor(k) or nil, b = b and math.floor(b) or nil }
                                end
                            end
                            if #locks > 0 then entry.locks = locks end
                        end
                        -- Pedra de Regresso (opcional): onde estava vinculada ao sair (texto limpo, até 40 letras).
                        if ns.Hearth and type(info.bind) == "string" then entry.bind = ns.Hearth.Clean(info.bind) end
                        list[name] = entry
                        count = count + 1
                    end
                end
            end
            if count > 0 then clean[realm] = KeepRecent(list, MAX_CHARS, function(e) return e.t end) end
        end
    end
    -- Arquivo adulterado com reinos demais: fica com os de atividade mais recente.
    return KeepRecent(clean, MAX_REALMS, function(chars)
        local latest = 0
        for _, e in pairs(chars) do if e.t > latest then latest = e.t end end
        return latest
    end)
end

-- Reino de reserva quando o jogo não informa o reino (o WoW Forever devolve ""). Só uma chave interna; nos textos
-- aparece como "este reino" (Profiles.RealmLabel).
Profiles.REALM_FALLBACK = "-"
function Profiles.RealmLabel(realm)
    if realm == Profiles.REALM_FALLBACK then return T("realm_this") end
    return (string.gsub(tostring(realm), "|", "||"))
end
ns.RealmLabel, ns.REALM_FALLBACK = Profiles.RealmLabel, Profiles.REALM_FALLBACK

-- Leituras cruas de quem está jogando (o único lugar que chama UnitName("player") e GetRealmName; um teste confere).
-- Devolve: ok do nome, nome, 2º valor (sobrenome no WoW Forever), ok do reino, reino. Usado por CurrentCharacter e pelo
-- /farol diagnostico (que mostra os valores como vieram do jogo).
function Profiles.ReadIdentity()
    local okName, name, second = pcall(UnitName, "player")
    local getRealm = GetNormalizedRealmName or GetRealmName
    local okRealm, realm = false, nil
    if GetRealmName then okRealm, realm = pcall(GetRealmName) end
    if (not okRealm or not ValidName(realm)) and getRealm then okRealm, realm = pcall(getRealm) end
    return okName, name, second, okRealm, realm
end
ns.ReadIdentity = function() return Profiles.ReadIdentity() end

-- Quem está jogando agora: nome e reino (nil se o jogo ainda não informou o nome).
local function CurrentCharacter()
    local okName, name, second, okRealm, realm = Profiles.ReadIdentity()
    if not okName or not ValidName(name) or name == UNKNOWNOBJECT or name == "Unknown" then return nil end
    -- O WoW Forever devolve o reino vazio: em vez de descartar o personagem, usa um reino de reserva fixo.
    if not okRealm or not ValidName(realm) then realm = Profiles.REALM_FALLBACK end
    -- O WoW Forever tem sobrenome: UnitName("player") devolve ("Oxis", "Raknash") (no WoW comum o 2º valor seria o reino,
    -- e para o próprio jogador vem vazio). Nome + sobrenome identifica o personagem sem misturar homônimos.
    if ValidName(second) and second ~= realm and ValidName(name .. " " .. second) then name = name .. " " .. second end
    return name, realm
end
ns.CurrentCharacter = CurrentCharacter

-- XP descansado do personagem atual: descanso, XP do nível e se está em estalagem/cidade (nil no nível máximo).
local function CurrentRest()
    if IsPlayerAtEffectiveMaxLevel then
        local ok, maxed = pcall(IsPlayerAtEffectiveMaxLevel)
        if ok and maxed then return nil end
    end
    local okMax, maxLevel = pcall(function() return GetMaxPlayerLevel and GetMaxPlayerLevel() end)
    local okLevel, level = pcall(UnitLevel, "player")
    if okMax and okLevel and type(maxLevel) == "number" and type(level) == "number" and level >= maxLevel then return nil end
    local okXP, max = pcall(UnitXPMax, "player")
    if not okXP or type(max) ~= "number" or IsSecret(max) or max ~= max or max < 1 or max > 1e9 then return nil end
    local rest = 0
    if GetXPExhaustion then
        local okRest, value = pcall(GetXPExhaustion)
        if okRest and type(value) == "number" and not IsSecret(value) and value == value and value >= 0 and value <= 1e9 then
            rest = value
        end
    end
    local inn = false
    if IsResting then
        local okInn, value = pcall(IsResting)
        inn = okInn and value and true or false
    end
    return math.floor(rest), math.floor(max), inn
end

---------------------------------------------------------------------------
-- Instâncias salvas (bloqueios de raide/masmorra). SÓ LÊ a lista oficial do jogo.
-- O jogo só atualiza a lista depois de pedir ao servidor (RequestRaidInfo, a mesma consulta da janela de Raide):
-- pedimos uma vez ao entrar e, depois, no máximo uma vez por minuto (tooltip/comando).
---------------------------------------------------------------------------

local LOCK_REQUEST_INTERVAL = 60
local lastLockRequest
local locksLoaded = false     -- já chegou a resposta do servidor (UPDATE_INSTANCE_INFO)?

local function RequestLockouts(force)
    if not RequestRaidInfo then return end
    local now = GetTime()
    if not force and lastLockRequest and now - lastLockRequest < LOCK_REQUEST_INTERVAL then return end
    lastLockRequest = now
    pcall(RequestRaidInfo)
end

-- Lista do personagem atual: { name, killed, total, reset (segundos) }, só bloqueios ativos. nil se a API não existe.
local function ReadLockouts()
    if not GetNumSavedInstances or not GetSavedInstanceInfo then return nil end
    local ok, count = pcall(GetNumSavedInstances)
    if not ok or type(count) ~= "number" or count ~= count or count < 0 then return nil end
    local list = {}
    for i = 1, math.min(math.floor(count), 50) do
        local okInfo, name, _, reset, _, locked, _, _, _, _, _, total, killed = pcall(GetSavedInstanceInfo, i)
        if okInfo and type(name) == "string" and not IsSecret(name) and #name >= 1 and #name <= 64
                and not string.find(name, "[|%c]") and locked
                and type(reset) == "number" and not IsSecret(reset) and reset == reset and reset > 0 and reset < 30 * 86400 then
            if type(total) ~= "number" or total ~= total or total < 1 or total > 50 then total = nil end
            if type(killed) ~= "number" or killed ~= killed or killed < 0 or killed > 50 or not total then killed = nil end
            if killed and killed > total then killed = total end
            list[#list + 1] = { name = name, reset = math.floor(reset),
                                total = total and math.floor(total), killed = killed and math.floor(killed) }
        end
    end
    table.sort(list, function(a, b)
        if a.reset ~= b.reset then return a.reset < b.reset end
        return a.name < b.name
    end)
    return list
end

ns.ReadLockouts = ReadLockouts -- usado por /farol aviso status

-- Formato para guardar: data do fim do bloqueio (não "segundos a partir de agora").
local function LocksToSave(list)
    if not list or #list == 0 then return nil end
    local saved, now = {}, time()
    for i = 1, math.min(20, #list) do
        local l = list[i]
        saved[i] = { n = l.name, k = l.killed, b = l.total, r = now + l.reset }
    end
    return saved
end

-- Registra o ouro e o nível do personagem atual (force = ao sair: grava também o descanso atual).
local function RecordCharacter(force)
    if not db or type(db.chars) ~= "table" then return end
    local name, realm = CurrentCharacter()
    if not name then return end
    local gold = Profiles.Money() -- ao sair do jogo: a última leitura feita durante o jogo
    local okLevel, level = pcall(UnitLevel, "player")
    if not gold then return end
    if not okLevel or type(level) ~= "number" or IsSecret(level) or level < 1 or level > 200 then return end
    local chars = db.chars[realm]
    if not chars then
        local realms = 0
        for _ in pairs(db.chars) do realms = realms + 1 end
        if realms >= MAX_REALMS then return end
        chars = {}
        db.chars[realm] = chars
    end
    if not chars[name] then
        local count = 0
        for _ in pairs(chars) do count = count + 1 end
        if count >= MAX_CHARS then return end
    end
    local entry = chars[name]
    gold, level = math.floor(gold), math.floor(level)
    local rest, max, inn = CurrentRest()
    if not force and entry and entry.gold == gold and entry.level == level and entry.rest == rest
            and entry.inn == inn and time() - entry.t < 60 then return end -- (o lugar da Pedra entra na próxima gravação)
    -- Instâncias salvas: atualizadas só quando a resposta do servidor já chegou; senão, mantém as anteriores.
    local locks = entry and entry.locks
    if locksLoaded then locks = LocksToSave(ReadLockouts()) end
    -- Ao sair, o jogo pode responder 0/vazio (no WoW Forever o ouro vem 0): leitura que falhou nessa hora não apaga o
    -- que já estava salvo. Instâncias vencidas somem sozinhas na exibição (r = data do fim).
    if Profiles.loggingOut and entry then
        if not rest and entry.rest and level == entry.level then rest, max, inn = entry.rest, entry.max, entry.inn end
        if not locks then locks = entry.locks end
    end
    local bind = ns.Hearth and ns.Hearth.BindLocation() or (entry and entry.bind) -- onde a Pedra está vinculada
    chars[name] = { gold = gold, level = level, t = time(), rest = rest, max = max, inn = rest and inn or nil,
                    locks = locks, bind = bind }
end

-- Estimativa do descanso de um personagem deslogado, pelas regras do estilo clássico: em estalagem/cidade ganha
-- 5% do XP do nível a cada 8 h; fora, 1/4 disso; máximo 150% (1,5 nível). Devolve %, cheio? e segundos até encher.
local REST_CAP, REST_INN_RATE, REST_OUT_RATE = 1.5, 0.05 / (8 * 3600), 0.0125 / (8 * 3600)
local function EstimateRest(info, now)
    if not info.rest or not info.max then return nil end
    local rate = (info.inn and REST_INN_RATE or REST_OUT_RATE) * info.max
    local cap = REST_CAP * info.max
    local elapsed = math.max(0, (now or time()) - info.t)
    local value = math.min(cap, info.rest + rate * elapsed)
    local eta = value >= cap and 0 or (cap - value) / rate
    return math.floor(value / info.max * 100 + 0.5), value >= cap, eta
end

-- Outros personagens do reino com descanso conhecido (o atual tem o valor real no tooltip de XP).
local function RestedAlts()
    local name, realm = CurrentCharacter()
    if not name or not db or type(db.chars) ~= "table" then return nil end
    local list, now = {}, time()
    for charName, info in pairs(db.chars[realm] or {}) do
        if charName ~= name then
            local pct, full, eta = EstimateRest(info, now)
            if pct then
                list[#list + 1] = { name = charName, level = info.level, pct = pct, full = full, eta = eta, inn = info.inn }
            end
        end
    end
    table.sort(list, function(a, b)
        if a.pct ~= b.pct then return a.pct > b.pct end
        return a.name < b.name
    end)
    return list
end
ns.RestedAlts = RestedAlts -- usado pelo aviso de "descanso cheio"

-- Todos os personagens anotados deste reino, com descanso estimado e instâncias ativas (Central do Farol, 3.28).
-- O personagem atual usa o descanso real do jogo. Só lê o que o Farol já anotou.
function Profiles.CharDetails()
    local name, realm = CurrentCharacter()
    if not name or not db or type(db.chars) ~= "table" then return nil end
    local list, now, total = {}, time(), 0
    for charName, info in pairs(db.chars[realm] or {}) do
        local row = { name = charName, level = info.level, gold = info.gold, t = info.t, bind = info.bind,
                      current = charName == name, inn = info.inn, locks = {} }
        if row.current and UnitXPMax and GetXPExhaustion then
            local okMax, max = pcall(UnitXPMax, "player")
            local okRest, rest = pcall(GetXPExhaustion)
            local function Ok(v) return type(v) == "number" and v == v and v >= 0 and v <= 1e9 and not IsSecret(v) end
            if okMax and Ok(max) and max > 0 then
                rest = (okRest and Ok(rest)) and rest or 0
                row.pct = math.floor(rest / max * 100 + 0.5); row.full = rest >= REST_CAP * max
            end
        else
            row.pct, row.full, row.eta = EstimateRest(info, now)
        end
        for _, lock in ipairs(info.locks or {}) do
            if lock.r > now then row.locks[#row.locks + 1] = { n = lock.n, k = lock.k, b = lock.b, left = lock.r - now } end
        end
        total = total + (info.gold or 0)
        list[#list + 1] = row
    end
    table.sort(list, function(a, b)
        if a.current ~= b.current then return a.current end
        if (a.level or 0) ~= (b.level or 0) then return (a.level or 0) > (b.level or 0) end
        return a.name < b.name
    end)
    return list, total
end
ns.CharDetails = function() return Profiles.CharDetails() end

-- Outros personagens do reino com instâncias ainda salvas (bloqueios vencidos somem sozinhos).
local function AltLockouts()
    local name, realm = CurrentCharacter()
    if not name or not db or type(db.chars) ~= "table" then return nil end
    local list, now = {}, time()
    for charName, info in pairs(db.chars[realm] or {}) do
        if charName ~= name and info.locks then
            local names = {}
            for _, lock in ipairs(info.locks) do
                if lock.r > now then names[#names + 1] = lock.n end
            end
            if #names > 0 then
                table.sort(names)
                list[#list + 1] = { name = charName, level = info.level, locks = names }
            end
        end
    end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end

-- Personagens do reino atual, do mais rico para o mais pobre, e o total. O atual vem marcado (current = true).
local function RealmCharacters()
    local name, realm = CurrentCharacter()
    if not name or not db or type(db.chars) ~= "table" then return nil end
    local list, total = {}, 0
    for charName, info in pairs(db.chars[realm] or {}) do
        list[#list + 1] = { name = charName, gold = info.gold, level = info.level, t = info.t, current = charName == name,
                            bind = info.bind }
        total = total + info.gold
    end
    table.sort(list, function(a, b)
        if a.gold ~= b.gold then return a.gold > b.gold end
        return a.name < b.name
    end)
    return list, total, realm
end
ns.RealmCharacters = RealmCharacters -- /farol diagnostico (Diag.lua)

-- Esquece um personagem deste reino (ou todos, menos o atual, com name = nil).
local function ForgetCharacters(target)
    local name, realm = CurrentCharacter()
    local chars = name and db.chars[realm]
    if not chars then return end
    if target == nil then
        Profiles.forgotten = nil -- "esquecer todos" não tem Desfazer: nada de devolver só um depois
        if ns.Where then ns.Where.KeepOnly(realm, name) end -- o que foi anotado das bolsas também (3.39)
        if ns.Mail then ns.Mail.KeepOnly(realm, name) end -- e do correio (3.42)
        if ns.Recipes then ns.Recipes.KeepOnly(realm, name) end -- e as receitas (3.43)
        if ns.Checklist then ns.Checklist.KeepOnly(realm, name) end -- e as tarefas copiadas (3.65)
        if ns.Trades then ns.Trades.KeepOnly(realm, name) end -- e as profissões anotadas (3.66)
        local count = 0
        local own = rawget(db, "profiles").chars[realm] or {}
        for charName in pairs(chars) do
            if charName ~= name then
                chars[charName] = nil; own[charName] = nil; count = count + 1
                if ns.Completed then ns.Completed.Forget(realm, charName) end -- a lista de missões também
            end
        end
        Print(string.format(ns.TN("gold_forgot_all", count), count))
        return
    end
    for charName in pairs(chars) do
        if string.lower(charName) == string.lower(target) then
            if charName == name then Print(T("gold_forget_self")) return end
            Profiles.ForgetOne(charName) -- perfil e lista de missões juntos, com Desfazer (3.37: /farol ouro desfazer)
            return
        end
    end
    Print(string.format(T("gold_not_found"), (string.gsub(target, "|", "||"))))
end

-- Esquecer um personagem pela página Personagens da Central (3.37), com Desfazer só nesta sessão. O jogo não diz quem
-- foi excluído (a lista da conta só existe na tela de seleção), então o Farol só sugere quem não aparece há 90 dias.
Profiles.FORGET_STALE = 90 * 86400
function Profiles.FindChar(target)
    local name, realm = CurrentCharacter()
    local chars = name and type(db.chars) == "table" and db.chars[realm]
    if type(chars) ~= "table" or type(target) ~= "string" then return nil end
    for charName, info in pairs(chars) do
        if charName == target then return charName, info, realm, charName == name end
    end
end
function Profiles.ForgetInfo(target)
    local charName, info, realm, current = Profiles.FindChar(target)
    if not charName or current then return nil end
    local now, locks = time(), 0
    for _, lock in ipairs(info.locks or {}) do if lock.r > now then locks = locks + 1 end end
    local own = rawget(db, "profiles").chars[realm]
    return { name = charName, gold = info.gold or 0, level = info.level, rest = info.rest ~= nil, locks = locks,
             bind = info.bind ~= nil, profile = own ~= nil and own[charName] ~= nil,
             quests = ns.Completed and ns.Completed.Count and ns.Completed.Count(realm, charName) or 0,
             items = ns.Where and ns.Where.Count and ns.Where.Count(realm, charName) or 0,
             mail = ns.Mail and ns.Mail.Count and ns.Mail.Count(realm, charName) or 0,
             recipes = ns.Recipes and ns.Recipes.Count and ns.Recipes.Count(realm, charName) or 0,
             tasks = ns.Checklist and ns.Checklist.Count and ns.Checklist.Count(realm, charName) or 0,
             profs = ns.Trades and ns.Trades.Count and ns.Trades.Count(realm, charName) or 0 }
end
function Profiles.ForgetOne(target)
    local info = Profiles.ForgetInfo(target)
    if not info then return nil end
    local charName, data, realm = Profiles.FindChar(target)
    local own = rawget(db, "profiles").chars[realm]
    local saved = { realm = realm, name = charName, char = data, info = info }
    db.chars[realm][charName] = nil
    if own then saved.prof = own[charName]; own[charName] = nil end
    if ns.Completed and ns.Completed.Take then saved.comp = ns.Completed.Take(realm, charName) end
    if ns.Where and ns.Where.Take then saved.where = ns.Where.Take(realm, charName) end -- 3.39
    if ns.Mail and ns.Mail.Take then saved.mail = ns.Mail.Take(realm, charName) end -- 3.42
    if ns.Recipes and ns.Recipes.Take then saved.recipes = ns.Recipes.Take(realm, charName) end -- 3.43
    if ns.Checklist and ns.Checklist.Take then saved.tasks = ns.Checklist.Take(realm, charName) end -- 3.65
    if ns.Trades and ns.Trades.Take then saved.trades = ns.Trades.Take(realm, charName) end -- 3.66
    Profiles.forgotten = saved -- só na sessão (as tabelas tiradas dos dados salvos, nunca compartilhadas)
    Print(string.format(T("gold_forgot"), (string.gsub(charName, "|", "||"))))
    if ns.UpdateText then ns.UpdateText() end
    return info
end
function Profiles.UndoForget()
    local saved = Profiles.forgotten
    if not saved then return false end
    Profiles.forgotten = nil
    db.chars[saved.realm] = db.chars[saved.realm] or {}
    if db.chars[saved.realm][saved.name] == nil then db.chars[saved.realm][saved.name] = saved.char end
    if saved.prof then
        local all = rawget(db, "profiles").chars
        all[saved.realm] = all[saved.realm] or {}
        if all[saved.realm][saved.name] == nil then all[saved.realm][saved.name] = saved.prof end
    end
    if saved.comp and ns.Completed and ns.Completed.Put then ns.Completed.Put(saved.realm, saved.name, saved.comp) end
    if saved.where and ns.Where and ns.Where.Put then ns.Where.Put(saved.realm, saved.name, saved.where) end
    if saved.mail and ns.Mail and ns.Mail.Put then ns.Mail.Put(saved.realm, saved.name, saved.mail) end
    if saved.recipes and ns.Recipes and ns.Recipes.Put then ns.Recipes.Put(saved.realm, saved.name, saved.recipes) end
    if saved.tasks and ns.Checklist and ns.Checklist.Put then ns.Checklist.Put(saved.realm, saved.name, saved.tasks) end
    if saved.trades and ns.Trades and ns.Trades.Put then ns.Trades.Put(saved.realm, saved.name, saved.trades) end
    Print(string.format(T("gold_unforgot"), (string.gsub(saved.name, "|", "||"))))
    if ns.UpdateText then ns.UpdateText() end
    return true
end
ns.CharForget = {
    Info = function(n) return Profiles.ForgetInfo(n) end,
    Forget = function(n) return Profiles.ForgetOne(n) end,
    Undo = function() return Profiles.UndoForget() end,
    Last = function() return Profiles.forgotten and Profiles.forgotten.info end,
    STALE = Profiles.FORGET_STALE,
}

---------------------------------------------------------------------------
-- Perfis por personagem (3.2): FarolDB.profiles.chars[reino][nome] = { bars = {1..3} }, só dos seus personagens.
-- Cada personagem escolhe em FarolCharDB.profile: "account" (o da conta, padrão) ou "char" (o próprio).
---------------------------------------------------------------------------

-- Valida os perfis salvos: nomes como os de chars (ValidName), no máximo 20 reinos × 60 nomes (ordem alfabética,
-- fixa), cada barra pela validação de sempre. Qualquer outra coisa é descartada.
function Profiles.SanitizeChars(saved)
    local profiles = type(saved) == "table" and rawget(saved, "profiles")
    local src = type(profiles) == "table" and profiles.chars
    local clean = {}
    if type(src) ~= "table" then return clean end
    local realms = {}
    for realm, list in pairs(src) do
        if ValidName(realm) and type(list) == "table" then realms[#realms + 1] = realm end
    end
    table.sort(realms)
    for i = 1, math.min(#realms, MAX_REALMS) do
        local realm, names = realms[i], {}
        for name, profile in pairs(src[realm]) do
            if ValidName(name) and type(profile) == "table" and type(profile.bars) == "table" then
                names[#names + 1] = name
            end
        end
        table.sort(names)
        if #names > 0 then
            clean[realm] = {}
            for j = 1, math.min(#names, MAX_CHARS) do
                clean[realm][names[j]] = { bars = Profiles.CopyBars(src[realm][names[j]].bars) }
            end
        end
    end
    return clean
end

-- Perfil próprio do personagem (create = cria uma cópia do perfil da conta se ainda não existir).
function Profiles.Own(name, realm, create)
    local chars = rawget(db, "profiles").chars
    local list = chars[realm]
    local own = list and list[name]
    if own or not create then return own end
    if not list then
        local realms = 0
        for _ in pairs(chars) do realms = realms + 1 end
        if realms >= MAX_REALMS then return nil end
        list = {}
        chars[realm] = list
    end
    local count = 0
    for _ in pairs(list) do count = count + 1 end
    if count >= MAX_CHARS then return nil end
    own = { bars = Profiles.CopyBars(rawget(db, "profiles").account.bars) }
    list[name] = own
    return own
end

-- Escolhe as barras em uso. Devolve true se mudou (o personagem pode ainda não ser conhecido no carregamento).
function Profiles.Activate()
    local target = rawget(db, "profiles").account
    if Profiles.mode == "char" then
        local name, realm = CurrentCharacter()
        local own = name and Profiles.Own(name, realm, true)
        if own then target = own end
    end
    local changed = Profiles.active ~= target.bars
    Profiles.active = target.bars
    return changed
end

-- Perfis de onde dá para copiar: a conta e os outros personagens (o reino atual primeiro, depois por nome).
function Profiles.Sources()
    local name, realm = CurrentCharacter()
    local list = {}
    local account = rawget(db, "profiles").account
    if account.bars ~= Profiles.active then list[1] = { account = true, bars = account.bars } end
    local chars = {}
    for r, names in pairs(rawget(db, "profiles").chars) do
        for n, profile in pairs(names) do
            if profile.bars ~= Profiles.active then
                chars[#chars + 1] = { name = n, realm = r, bars = profile.bars, here = r == realm }
            end
        end
    end
    table.sort(chars, function(a, b)
        if a.here ~= b.here then return a.here end
        if a.name ~= b.name then return a.name < b.name end
        return a.realm < b.realm
    end)
    for _, c in ipairs(chars) do list[#list + 1] = c end
    return list, name
end

function Profiles.SourceLabel(source)
    if source.account then return T("pfl_account") end
    local _, realm = CurrentCharacter()
    if source.realm == realm then return source.name end
    return source.name .. " (" .. Profiles.RealmLabel(source.realm) .. ")"
end

-- Última bolsa a ler (mochila = 0). Valor do jogo validado: um número estranho nunca vira um laço sem fim.
local function LastBag()
    local n = NUM_BAG_SLOTS
    if type(n) ~= "number" or n ~= n or n < 0 or n > 12 then return 4 end
    return math.floor(n)
end

local function GetBagSpace()
    local getFree = (C_Container and C_Container.GetContainerNumFreeSlots) or GetContainerNumFreeSlots
    local getSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
    if not getFree or not getSlots then return nil end
    local free, total = 0, 0
    for bag = 0, LastBag() do
        local slots = getSlots(bag) or 0
        local bagFree, family = getFree(bag)
        if slots > 0 and (family == nil or family == 0) then -- só bolsas comuns
            free = free + (bagFree or 0)
            total = total + slots
        end
    end
    if total == 0 then return nil end
    return free, total
end
ns.GetBagSpace = GetBagSpace -- usado por Warnings.lua

-- Lixo (itens cinzentos, qualidade 0) nas bolsas: valor de venda total, espaços ocupados e os itens.
-- SÓ LÊ: o Farol nunca vende nada (isso seria automação). Clientes modernos: C_Container.GetContainerItemInfo
-- (tabela); antigos: GetContainerItemInfo + GetContainerItemLink. Preço de venda: 11º valor de GetItemInfo.
-- Itens que o jogo ainda não carregou ficam "pendentes" e entram na conta na próxima atualização.
local function ItemPrice(item)
    local getInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if not getInfo or item == nil then return nil end
    local ok, name, _, quality, _, _, _, _, _, _, _, price = pcall(getInfo, item)
    if not ok or name == nil then return nil end
    return name, quality, price
end

local function ReadSlot(bag, slot)
    if C_Container and C_Container.GetContainerItemInfo then
        local ok, info = pcall(C_Container.GetContainerItemInfo, bag, slot)
        if not ok or type(info) ~= "table" then return nil end
        return info.hyperlink or info.itemID, info.stackCount, info.quality, info.hasNoValue, "C_Container"
    end
    if GetContainerItemInfo then
        local ok, _, count, _, quality, _, _, link = pcall(GetContainerItemInfo, bag, slot)
        if not ok then return nil end
        if link == nil and GetContainerItemLink then
            local okLink, value = pcall(GetContainerItemLink, bag, slot)
            if okLink then link = value end
        end
        return link, count, quality, nil, "GetContainerItemInfo"
    end
    return nil
end

local function ValidNumber(v, max)
    return type(v) == "number" and not IsSecret(v) and v == v and v >= 0 and v <= max
end

---------------------------------------------------------------------------
-- Munição e reagentes da classe (só CONTA: nunca compra, usa ou move). IDs do jogo clássico.
-- Um grupo só passa a ser acompanhado depois que o personagem já teve pelo menos 1 (FarolCharDB.supplySeen):
-- assim um mago de nível 10 não é avisado por falta de Pó Arcano que ele ainda nem usa.
---------------------------------------------------------------------------

local SUPPLIES = {
    HUNTER  = { { key = "ammo", kind = "ammo", ammoSlot = true } },
    WARLOCK = { { key = "shard", ids = { 6265 } } },
    MAGE    = { { key = "powder", ids = { 17020 } }, { key = "runes", ids = { 17031, 17032 } } },
    PRIEST  = { { key = "candle", ids = { 17028, 17029 } } },
    PALADIN = { { key = "symbol", ids = { 17033, 21177 } } },
    DRUID   = { { key = "seed", ids = { 17034, 17035, 17036, 17037, 17038 } }, { key = "gift", ids = { 17021, 17026 } } },
    SHAMAN  = { { key = "ankh", ids = { 17030 } } },
    ROGUE   = { { key = "flash", ids = { 5140 } }, { key = "blind", ids = { 5530 } } },
}
ns.SUPPLIES = SUPPLIES

local function SafeCount(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, n = pcall(fn, ...)
    if not ok or type(n) ~= "number" or IsSecret(n) or n ~= n or n < 0 or n > 100000 then return nil end
    return math.floor(n)
end

local function ItemCount(id)
    local getCount = (C_Item and C_Item.GetItemCount) or GetItemCount
    return SafeCount(getCount, id)
end

local function PlayerClass()
    if not UnitClass then return nil end
    local ok, _, classFile = pcall(UnitClass, "player")
    if ok and type(classFile) == "string" and SUPPLIES[classFile] then return classFile end
    return nil
end

-- Limites (amarelo, vermelho) escolhidos na janela de Avisos.
local function SupplyLimits(kind)
    local w = db and db.warnings
    if not w then return 0, 0 end
    if kind == "ammo" then return w.ammoYellow or 400, w.ammoRed or 200 end
    return w.reagYellow or 10, w.reagRed or 5
end
ns.SupplyLimits = SupplyLimits

-- Grupos acompanhados: { key, kind, count, yellow, red, state = "ok"|"low"|"out" }. nil se a classe não usa nada.
local function GetSupplies()
    local class = PlayerClass()
    if not class then return nil end
    local seen = type(FarolCharDB) == "table" and FarolCharDB.supplySeen
    local list = {}
    for _, group in ipairs(SUPPLIES[class]) do
        local count
        if group.ammoSlot then
            count = SafeCount(GetInventoryItemCount, "player", 0) -- espaço da munição (aljava/bolsas)
        else
            for _, id in ipairs(group.ids) do
                local n = ItemCount(id)
                if n then count = (count or 0) + n end
            end
        end
        if count then
            if count > 0 and type(seen) == "table" then seen[group.key] = true end
            if count > 0 or (type(seen) == "table" and seen[group.key]) then
                local kind = group.kind or "reagent"
                local yellow, red = SupplyLimits(kind)
                local state = (red > 0 and count < red) and "out" or ((yellow > 0 and count < yellow) and "low" or "ok")
                list[#list + 1] = { key = group.key, kind = kind, count = count, yellow = yellow, red = red, state = state }
            end
        end
    end
    return list
end
ns.GetSupplies = GetSupplies

local SUPPLY_COLORS = { low = "|cffffff3a", out = "|cffff6666" } -- Profiles.ApplyPalette

-- Paleta: padrão (verde / amarelo / vermelho claro) ou para daltonismo (azul / amarelo / laranja).
function Profiles.ApplyPalette()
    local cb = db and db.colorblind
    GREEN, YELLOW, RED = cb and "|cff66b3ff" or "|cff00ff00", "|cffffff00", cb and "|cffff8a33" or "|cffff6666"
    ns.C.good, ns.C.bad = cb and "|cff66b3ff" or "|cff40ff40", cb and "|cffff8a33" or "|cffff6666"
    PROF_COLORS.cap, PROF_COLORS.final = ns.C.bad, ns.C.good
    SUPPLY_COLORS.out = ns.C.bad
end
local function SupplyText(s)
    local n = tostring(s.count)
    if SUPPLY_COLORS[s.state] then n = SUPPLY_COLORS[s.state] .. n .. "|r" end
    return T("sup_" .. s.key) .. " " .. n
end

local function GetJunk()
    local getSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
    if not getSlots then return nil end
    local total, slots, pending, items, source = 0, 0, 0, {}, nil
    for bag = 0, LastBag() do
        local okSlots, count = pcall(getSlots, bag)
        count = (okSlots and ValidNumber(count, 200)) and count or 0
        for slot = 1, count do
            local item, stack, quality, noValue, from = ReadSlot(bag, slot)
            -- Itens guardados (3.26) ficam fora da conta do lixo: o jogador quer guardar.
            local itemID = type(item) == "number" and item or (type(item) == "string" and tonumber(string.match(item, "|Hitem:(%d+)")))
            if itemID and ns.Keep and ns.Keep.Has(itemID) then item = nil end
            if item ~= nil then
                source = source or from
                local name, infoQuality, price = ItemPrice(item)
                if not ValidNumber(quality, 10) then quality = infoQuality end
                if name == nil then
                    if quality == 0 then pending = pending + 1 end
                elseif quality == 0 and not noValue and ValidNumber(price, 1e9) and price > 0 then
                    stack = ValidNumber(stack, 10000) and math.max(1, math.floor(stack)) or 1
                    local value = math.floor(price) * stack
                    total, slots = total + value, slots + 1
                    items[#items + 1] = { name = name, count = stack, value = value }
                end
            end
        end
    end
    table.sort(items, function(a, b) return a.value > b.value end)
    return { total = total, slots = slots, pending = pending, items = items }, source
end
-- 3.59 (Farol mais leve 2): o lixo só é relido quando as bolsas mudam (BAG_UPDATE), quando um item termina de carregar,
-- quando a lista de guardados muda ou a cada 30 s (segurança). Antes eram todas as bolsas a cada meio segundo.
Profiles.junk = { dirty = true }
function Profiles.CachedJunk()
    local c = Profiles.junk
    local okT, now = pcall(GetTime)
    now = (okT and type(now) == "number" and now == now) and now or 0
    local sig = ""
    if ns.Keep and ns.Keep.Signature then
        local okS, value = pcall(ns.Keep.Signature)
        if okS and type(value) == "string" then sig = value end
    end
    if c.dirty or c.sig ~= sig or not c.at or now - c.at >= 30 or now < c.at or (c.value and c.value.pending > 0) then
        c.value, c.source = GetJunk()
        c.dirty, c.sig, c.at = false, sig, now
    end
    return c.value, c.source
end
Profiles.junkWatch = CreateFrame("Frame")
for _, event in ipairs({ "BAG_UPDATE", "BAG_UPDATE_DELAYED", "GET_ITEM_INFO_RECEIVED", "PLAYER_ENTERING_WORLD" }) do
    pcall(Profiles.junkWatch.RegisterEvent, Profiles.junkWatch, event)
end
Profiles.junkWatch:SetScript("OnEvent", function() Profiles.junk.dirty = true end)
ns.GetJunk = Profiles.CachedJunk -- usado pelo aviso de bolsas
ns.ReadBagSlot, ns.LastBag = ReadSlot, LastBag -- busca de item pelo nome nas metas de farm (Farm.lua; só lê)

-- Ouro atual. O WoW Forever devolve 0 no momento de sair do jogo (PLAYER_LOGOUT, também no /reload): nessa hora
-- vale a última leitura feita durante o jogo (Profiles.lastMoney), para não gravar "0" no ouro do personagem nem no
-- resumo da sessão.
-- É o único lugar que chama GetMoney (um teste confere). Ao sair, também anota se o jogo informou 0 tendo ouro antes
-- (Profiles.logoutZero), para o /farol diagnostico mostrar que a proteção agiu.
function Profiles.Money()
    local ok, money = pcall(GetMoney)
    local valid = ok and type(money) == "number" and not IsSecret(money) and money == money and money >= 0 and money <= 1e12
    if Profiles.loggingOut and Profiles.lastMoney then
        if valid and money == 0 and Profiles.lastMoney > 0 then Profiles.logoutZero = true end
        return Profiles.lastMoney
    end
    if not valid then return nil end
    if not Profiles.loggingOut then Profiles.lastMoney = money end
    return money
end

ns.Money = function() return Profiles.Money() end -- leitura segura do ouro (Runs/Goals)

local function GetSessionMoney()
    if not session.startMoney then return nil end
    local money = Profiles.Money()
    if not money then return nil end
    return money - session.startMoney
end

local function GetXPInfo()
    if IsPlayerAtEffectiveMaxLevel and IsPlayerAtEffectiveMaxLevel() then return nil end
    if GetMaxPlayerLevel and UnitLevel("player") >= GetMaxPlayerLevel() then return nil end
    local cur, max = UnitXP("player"), UnitXPMax("player")
    if not cur or not max or max <= 0 then return nil end
    local rested = (GetXPExhaustion and GetXPExhaustion()) or 0
    return cur, max, rested
end

-- Hora do servidor validada: horas inteiras 0-23 e minutos 0-59; qualquer outra coisa (bloqueado, NaN,
-- infinito, texto, fora da faixa) devolve nil. Usada pelo relógio, pelos alarmes e pelos resets.
local function GetServerClock()
    if type(GetGameTime) ~= "function" then return nil end
    local ok, hour, minute = pcall(GetGameTime)
    if not ok or type(hour) ~= "number" or type(minute) ~= "number" or IsSecret(hour) or IsSecret(minute) then
        return nil
    end
    if hour ~= math.floor(hour) or minute ~= math.floor(minute) then return nil end -- também recusa NaN/infinito
    if hour < 0 or hour > 23 or minute < 0 or minute > 59 then return nil end
    return hour, minute
end
ns.GetServerClock = GetServerClock

local function GetClockText(server)
    if server then
        local hour, minute = GetServerClock()
        if not hour then return "--" end
        return string.format("%02d:%02d", hour, minute)
    end
    return date("%H:%M")
end

local function GetSessionSeconds()
    if not session.startTime then return nil end
    return GetTime() - session.startTime
end
ns.GetSessionSeconds = GetSessionSeconds -- usado pelos avisos (lembrete de pausa)


local function FormatDuration(seconds)
    seconds = math.floor(seconds or 0)
    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    if hours > 0 then return string.format("%dh %02dm", hours, minutes) end
    return string.format("%dm", minutes)
end
ns.FormatDuration = FormatDuration -- usado pelos avisos (lembrete de pausa)

-- Data de um momento salvo (segundos desde 1970), para as janelas de histórico.
-- Curta: "Hoje 21:42" / "Ontem 21:27" / "08/11 21:12" (o dia vem em cinza). Longa: "domingo, 08/11/2026 às 21:12".
-- Momento inválido (0, negativo, não-número) devolve "--". Os nomes vêm das traduções.
local function ListOf(key)
    local list = {}
    for name in string.gmatch(T(key), "[^,]+") do list[#list + 1] = name end
    return list
end

local function DateTokens(t)
    local tokens = {
        DD = date("%d", t), MM = date("%m", t), YYYY = date("%Y", t), YY = date("%y", t),
        HH = date("%H", t), MI = date("%M", t),
    }
    tokens.D = tostring(tonumber(tokens.DD) or tokens.DD)
    tokens.MON = ListOf("months")[tonumber(tokens.MM) or 0] or tokens.MM
    tokens.WEEKDAY = ListOf("weekdays_long")[(tonumber(date("%w", t)) or 0) + 1] or ""
    return tokens
end

function Profiles.FormatWhenRaw(t, long)
    if type(t) ~= "number" or t ~= t or t <= 0 or t >= 4102444800 then return "--" end
    t = math.floor(t) -- segundos inteiros: date() recusa frações em motores Lua mais novos
    if t <= 0 then return "--" end
    local tokens = DateTokens(t)
    if long then return (string.gsub(T("when_long"), "%u+", tokens)) end
    local now = time()
    local day, today = date("%Y-%m-%d", t), date("%Y-%m-%d", now)
    -- Ontem = o dia de 3 h antes da meia-noite de hoje (funciona mesmo com horário de verão).
    local sinceMidnight = (tonumber(date("%H", now)) or 0) * 3600 + (tonumber(date("%M", now)) or 0) * 60
        + (tonumber(date("%S", now)) or 0)
    local yesterday = date("%Y-%m-%d", now - sinceMidnight - 3 * 3600)
    local label
    if day == today then
        label = T("when_today")
    elseif day == yesterday then
        label = T("when_yesterday")
    elseif tokens.YYYY == date("%Y", now) then
        label = string.gsub(T("when_date"), "%u+", tokens)
    else
        label = string.gsub(T("when_date_year"), "%u+", tokens)
    end
    return "|cff8c8c8c" .. label .. "|r " .. tokens.HH .. ":" .. tokens.MI
end
-- Datas de histórico sem nunca quebrar a janela (3.31): uma leitura de relógio com erro vira "--".
local function FormatWhen(t, long)
    local ok, text = pcall(Profiles.FormatWhenRaw, t, long)
    if ok and type(text) == "string" then return text end
    return "--"
end
ns.FormatWhen = FormatWhen

-- Segundos até os resets, como o próprio jogo informa. Clientes modernos: C_DateAndTime;
-- antigos (3.3.5a): GetQuestResetTime (só o diário). Devolve diário, semanal e o nome de cada função.
local function ResetSeconds(fn, limit)
    if type(fn) ~= "function" then return nil end
    local ok, seconds = pcall(fn)
    if not ok or type(seconds) ~= "number" or IsSecret(seconds) or seconds ~= seconds then return nil end
    if seconds < 0 or seconds > limit then return nil end -- também recusa infinito
    return seconds
end

local function GetResetTimes()
    local daily, dailySource, weekly, weeklySource
    local dt = C_DateAndTime
    if type(dt) == "table" then
        daily = ResetSeconds(dt.GetSecondsUntilDailyReset, 2 * 86400)
        if daily then dailySource = "C_DateAndTime" end
        weekly = ResetSeconds(dt.GetSecondsUntilWeeklyReset, 8 * 86400)
        if weekly then weeklySource = "C_DateAndTime" end
    end
    if not daily then
        daily = ResetSeconds(GetQuestResetTime, 2 * 86400)
        if daily then dailySource = "GetQuestResetTime" end
    end
    return daily, weekly, dailySource, weeklySource
end
ns.GetResetTimes = GetResetTimes

-- Tempo curto com dias: "2d 4h", "5h 12m", "38m".
local function FormatCountdown(seconds)
    seconds = math.floor(seconds)
    if seconds >= 86400 then
        return string.format("%dd %dh", math.floor(seconds / 86400), math.floor((seconds % 86400) / 3600))
    end
    return FormatDuration(seconds)
end
ns.FormatCountdown, ns.FormatMoney = FormatCountdown, FormatMoney -- /farol diagnostico (Diag.lua)

-- Quando o reset acontece: dia da semana (se for depois de hoje) e hora local, mais a hora do servidor.
local function ResetMoment(seconds)
    local at = time() + math.floor(seconds)
    local localText = date("%H:%M", at)
    if seconds >= 86400 or date("%d", at) ~= date("%d") then
        local names = {}
        for name in string.gmatch(T("weekdays"), "[^,]+") do names[#names + 1] = name end
        local day = names[(tonumber(date("%w", at)) or 0) + 1]
        if day then localText = day .. " " .. localText end
    end
    local serverText = "--"
    local hour, minute = GetServerClock()
    if hour then
        local total = (hour * 60 + minute + math.floor(seconds / 60 + 0.5)) % 1440
        serverText = string.format("%02d:%02d", math.floor(total / 60), total % 60)
    end
    return localText, serverText
end

local function GetFriendsOnline()
    local wow = 0
    if C_FriendList and C_FriendList.GetNumOnlineFriends then
        wow = C_FriendList.GetNumOnlineFriends() or 0
    elseif GetNumFriends then
        local _, online = GetNumFriends()
        wow = online or 0
    end
    local bnet = 0
    if BNGetNumFriends then
        local _, online = BNGetNumFriends()
        bnet = online or 0
    end
    return wow, bnet -- só contagens: nenhum nome é lido ou guardado
end

local function GetGuildOnline()
    if not (IsInGuild and IsInGuild()) then return nil end
    local total, online = GetNumGuildMembers()
    if online == nil then -- clientes antigos devolvem só o total
        online = 0
        for i = 1, total or 0 do
            local isOnline = select(9, GetGuildRosterInfo(i))
            if isOnline then online = online + 1 end
        end
    end
    return online, total
end

-- A lista da guilda só atualiza quando pedida; pedimos no máximo a cada 60 s.
local lastRosterRequest = -60
local function RequestGuildRoster()
    if not (IsInGuild and IsInGuild()) then return end
    local now = GetTime()
    if now - lastRosterRequest < 60 then return end
    lastRosterRequest = now
    local request = (C_GuildInfo and C_GuildInfo.GuildRoster) or GuildRoster
    if request then request() end
end

-- Versão curta: omite unidades zeradas à esquerda (ex.: "45s 20c" em vez de "0g 45s 20c").
local function FormatMoneyShort(copper)
    local gold = math.floor(copper / 10000)
    local silver = math.floor((copper % 10000) / 100)
    local cop = copper % 100
    if gold > 0 then
        return string.format("%d|cffffd700g|r %d|cffc7c7cfs|r", gold, silver)
    elseif silver > 0 then
        return string.format("%d|cffc7c7cfs|r %d|cffeda55fc|r", silver, cop)
    end
    return string.format("%d|cffeda55fc|r", cop)
end

local function FormatMoneyDelta(delta)
    if delta >= 0 then return GREEN .. "+|r" .. FormatMoneyShort(delta) end
    return RED .. "-|r" .. FormatMoneyShort(-delta)
end

-- 45200 -> "45.2k", 1250000 -> "1.3M"
local function FormatBig(n)
    if n >= 1000000 then return string.format("%.1fM", n / 1000000) end
    if n >= 1000 then return string.format("%.1fk", n / 1000) end
    return tostring(math.floor(n + 0.5))
end
ns.FormatBig, ns.FormatMoneyDelta, ns.FormatMoneyShort = FormatBig, FormatMoneyDelta, FormatMoneyShort -- Sources.lua, Mail.lua

-- XP por hora e segundos até o próximo nível (nil enquanto não há dados suficientes).
local function GetXPRate()
    local seconds = GetSessionSeconds()
    if not seconds or seconds < RATE_MIN_SECONDS or session.xpGained <= 0 then return nil end
    local perSecond = session.xpGained / seconds
    local cur, max = GetXPInfo()
    local toLevel = cur and (max - cur) / perSecond or nil
    return perSecond * 3600, toLevel
end

-- Ouro (em cobre) por hora; negativo quando você gastou mais do que ganhou.
local function GetGoldRate()
    local seconds = GetSessionSeconds()
    local delta = GetSessionMoney()
    if not seconds or not delta or seconds < RATE_MIN_SECONDS then return nil end
    return delta / seconds * 3600
end
ns.GetGoldRate = GetGoldRate -- usados pelas metas (Goals.lua)
ns.GetSessionXP = function() return session.xpGained end -- XP somado na sessão (Runs.lua conta a diferença)
ns.GetSessionMoney = GetSessionMoney -- ouro ganho na sessão (recordes, 3.64)
ns.SessionClock = function() return session.startClock end -- quando a sessão começou (recordes, 3.64)
ns.GetXPRate = GetXPRate

-- Reputação por hora na facção acompanhada (nil antes de 1 minuto ou sem ganho).
local function GetRepRate()
    if not session.repStart or not session.repGained or session.repGained <= 0 then return nil end
    local seconds = GetTime() - session.repStart
    if seconds < RATE_MIN_SECONDS then return nil end
    return session.repGained / seconds * 3600
end

-- Nome do nível (Neutro, Honrado...) com a cor do próprio jogo.
local function StandingText(reaction)
    if reaction ~= math.floor(reaction) then return "?" end
    local label = _G["FACTION_STANDING_LABEL" .. reaction]
    if type(label) ~= "string" then label = tostring(reaction) end
    local color = FACTION_BAR_COLORS and FACTION_BAR_COLORS[reaction]
    if type(color) == "table" and type(color.r) == "number" and type(color.g) == "number"
            and type(color.b) == "number" then
        local function byte(v) return math.floor(math.max(0, math.min(1, v)) * 255 + 0.5) end
        return string.format("|cff%02x%02x%02x%s|r", byte(color.r), byte(color.g), byte(color.b), label)
    end
    return label
end

---------------------------------------------------------------------------
-- Resumo da sessão: só números já calculados pela barra. Mostrado só no SEU chat.
---------------------------------------------------------------------------

local function CountSince(list, since, quality)
    local n = 0
    if type(list) ~= "table" or not since then return 0 end
    for _, entry in ipairs(list) do
        if type(entry) == "table" and type(entry.t) == "number" and entry.t >= since
                and (not quality or (type(entry.q) == "number" and quality(entry.q))) then
            n = n + 1
        end
    end
    return n
end

-- Fotografia numérica da sessão atual (é isso que fica salvo ao sair).
local function BuildSummary()
    local char = FarolCharDB or {}
    local okLevel, level = pcall(UnitLevel, "player")
    local levels = 0
    if okLevel and type(level) == "number" and not IsSecret(level) and session.startLevel then
        levels = math.max(0, level - session.startLevel)
    end
    local since = session.startClock
    return {
        t = time(),
        secs = math.floor(GetSessionSeconds() or 0),
        money = GetSessionMoney() or 0,
        xp = math.floor(session.xpGained or 0),
        levels = levels,
        rep = math.floor(session.repGained or 0),
        repName = session.repName,
        repFrom = session.repFrom,
        repTo = session.repTo,
        loot = CountSince(char.items, since),
        rare = CountSince(char.items, since, function(q) return q == 3 end),
        epic = CountSince(char.items, since, function(q) return q == 4 end),
        legend = CountSince(char.items, since, function(q) return q >= 5 end),
        warns = CountSince(char.warnHistory, since),
        src = db.sources and ns.Sources and ns.Sources.Snapshot() or nil, -- só números, só com a opção ligada
    }
end

-- Valida o resumo salvo (arquivo pode estar corrompido ou adulterado). Inválido = nil.
local function SanitizeSummary(saved)
    if type(saved) ~= "table" then return nil end
    local function int(v, lo, hi)
        if type(v) ~= "number" or v ~= v or v < lo or v > hi then return nil end
        return math.floor(v)
    end
    local t = int(saved.t, 1, 4102444799)
    if not t then return nil end
    local clean = {
        t = t,
        secs = int(saved.secs, 0, 30 * 86400) or 0,
        money = int(saved.money, -1e12, 1e12) or 0,
        xp = int(saved.xp, 0, 1e10) or 0,
        levels = int(saved.levels, 0, 100) or 0,
        rep = int(saved.rep, 0, 1e9) or 0,
        repFrom = int(saved.repFrom, 1, 8),
        repTo = int(saved.repTo, 1, 8),
        loot = int(saved.loot, 0, 100) or 0,
        rare = int(saved.rare, 0, 100) or 0,
        epic = int(saved.epic, 0, 100) or 0,
        legend = int(saved.legend, 0, 100) or 0,
        warns = int(saved.warns, 0, 10) or 0,
    }
    if type(saved.repName) == "string" and #saved.repName > 0 and #saved.repName <= 100 then
        clean.repName = saved.repName
    end
    clean.src = ns.Sources and ns.Sources.SanitizeSnap(saved.src) or nil
    return clean
end
ns.SanitizeSummary = SanitizeSummary

local function Plural(n, one, many)
    if n == 1 then return T(one) end
    return string.format(T(many), n)
end

-- Linhas de texto do resumo. "last" = resumo salvo da sessão anterior.
local function SummaryLines(s, last)
    local lines = {}
    if last then
        lines[1] = string.format(T("sum_last"), FormatWhen(s.t), FormatDuration(s.secs))
    else
        lines[1] = string.format(T("sum_title"), FormatDuration(s.secs))
    end
    local perHour = s.secs >= RATE_MIN_SECONDS and 3600 / s.secs or nil
    local parts = {}
    local gold = string.format(T("sum_gold"), FormatMoneyDelta(s.money))
    if perHour then
        local rate = s.money * perHour
        rate = rate >= 0 and math.floor(rate) or -math.floor(-rate)
        gold = gold .. " (" .. FormatMoneyDelta(rate) .. "/h)"
    end
    parts[#parts + 1] = gold
    if s.xp > 0 or s.levels > 0 then
        local xp = string.format(T("sum_xp"), FormatBig(s.xp))
        local extra = {}
        if s.levels > 0 then extra[#extra + 1] = Plural(s.levels, "sum_level1", "sum_levels") end
        if perHour and s.xp > 0 then extra[#extra + 1] = FormatBig(s.xp * perHour) .. "/h" end
        if #extra > 0 then xp = xp .. " (" .. table.concat(extra, ", ") .. ")" end
        parts[#parts + 1] = xp
    end
    lines[#lines + 1] = "  " .. table.concat(parts, " · ")
    if s.src and ns.Sources then
        for _, line in ipairs(ns.Sources.SummaryLines(s.src)) do lines[#lines + 1] = "  " .. line end
    end
    if s.rep > 0 and s.repName then
        local text = string.format(T("sum_rep"), FormatBig(s.rep), FactionName(s.repName))
        if s.repFrom and s.repTo then
            local standing = StandingText(s.repTo)
            if s.repFrom ~= s.repTo then standing = StandingText(s.repFrom) .. " → " .. standing end
            text = text .. " (" .. standing .. ")"
        end
        lines[#lines + 1] = "  " .. text
    end
    local loot = string.format(T("sum_loot"), s.loot)
    local special = {}
    if s.rare > 0 then special[#special + 1] = Plural(s.rare, "sum_rare1", "sum_rares") end
    if s.epic > 0 then special[#special + 1] = Plural(s.epic, "sum_epic1", "sum_epics") end
    if s.legend > 0 then special[#special + 1] = Plural(s.legend, "sum_legend1", "sum_legends") end
    if #special > 0 then loot = loot .. " (" .. table.concat(special, ", ") .. ")" end
    lines[#lines + 1] = "  " .. loot .. " · " .. string.format(T("sum_warns"), s.warns)
    return lines
end

local function PrintSummary(s, last)
    local ok, lines = pcall(SummaryLines, s, last)
    if not ok then return end
    for _, line in ipairs(lines) do Print(line) end
end

local SUMMARY_MIN_SECONDS = 300 -- sessões com menos de 5 minutos não ficam salvas
local summaryShown = false      -- mostra a última sessão uma vez por carregamento

-- Ao sair (ou /reload): guarda a fotografia da sessão, se ela durou o bastante.
local function SaveSummary()
    if not FarolCharDB or not session.startTime then return end
    local ok, s = pcall(BuildSummary)
    if ok and s.secs >= SUMMARY_MIN_SECONDS then FarolCharDB.lastSession = s end
end

-- Ao entrar: mostra a última sessão só no login de verdade (não depois de /reload) e apaga o registro.
local function ShowLastSummary(isInitialLogin, isReloadingUi)
    if summaryShown then return end
    summaryShown = true
    local last = FarolCharDB and FarolCharDB.lastSession
    if not db.summary or not last then return end
    if isInitialLogin == false or isReloadingUi == true then return end
    -- Cliente antigo (sem esses argumentos): um /reload logo depois de salvar não conta como sessão nova.
    if isInitialLogin == nil and time() - last.t < 120 then return end
    PrintSummary(last, true)
    FarolCharDB.lastSession = nil
end

---------------------------------------------------------------------------
-- Orientação ao jogador: quase tudo vem desligado. Boas-vindas (primeira vez) ou novidades (atualização),
-- uma única vez, só no SEU chat. Nada é ligado sozinho: só informa.
---------------------------------------------------------------------------

-- Novidades em ordem; ao lançar algo novo, acrescente no FIM (quem atualizar vê só o que ainda não viu).
local NEWS = { "news_rep", "news_reset", "news_lootdates", "news_summary", "news_breaks", "news_remind",
               "news_prof", "news_junk", "news_alts", "news_rested", "news_locks",
               "news_tooltip", "news_supply", "news_bars", "news_profiles", "news_tasks", "news_menu", "news_goals", "news_runs", "news_minimap", "news_farm", "news_quests", "news_hearth", "news_packs", "news_colors", "news_qdone", "news_qdone_old", "news_qdone_link", "news_qdone_names", "news_diag", "news_sources", "news_chat", "news_notes", "news_questvalue", "news_notesbutton", "news_keep", "news_hub", "news_combat", "news_start", "news_forget", "news_timeline", "news_where", "news_search", "news_reputations", "news_mail", "news_recipes", "news_hubside", "news_hubgroups", "news_hubbuttons", "news_hubhead", "news_settings", "news_warntab", "news_toolstab", "news_gentab", "news_newlook", "news_newlook_all", "news_crafting", "news_measure", "news_week", "news_shop", "news_who", "news_records", "news_checklist", "news_trades", "news_share", "news_spend", "news_easy", "news_home", "news_homeall", "news_help", "news_focus", "news_mybar", "news_mywarn", "news_barclick" }
ns.NEWS = NEWS -- os testes conferem a lista inteira
local onboarding                -- "welcome", "news" ou nil (decidido ao carregar os dados salvos)
local onboardingShown = false

local function ItemCounts()
    local on = 0
    for _, key in ipairs(ITEM_ORDER) do if db.items[key] then on = on + 1 end end
    return on, #ITEM_ORDER
end

-- Novidade ligada a um item da barra ou a um aviso: se estiver desligada, a linha diz onde ligar (regra 8: o que é
-- novo vem desligado; o jogador decide).
Profiles.NEWS_ITEM = { news_rep = "rep", news_reset = "reset", news_prof = "prof", news_junk = "junk", news_supply = "ammo",
                       news_tasks = "tasks", news_notes = "notes", news_goals = "goals", news_runs = "run", news_farm = "farm", news_quests = "quests",
                       news_hearth = "hearth", news_keep = "keep" }
Profiles.NEWS_WARN = { news_breaks = "pause", news_questvalue = "questValue" }
Profiles.NEWS_OPTION = { news_colors = "colorblind", news_sources = "sources", news_hub = "hub" }

-- Janela de chat das mensagens do Farol (3.20). O Farol só ESCREVE (AddMessage local) numa janela que o jogador já
-- tem; nunca cria, renomeia ou configura abas (isso mudaria as configurações de chat do jogo). Nome salvo em
-- db.chatWindow ("" = chat principal), validado; janela que sumiu = chat principal.
function Profiles.CleanChatName(name)
    if type(name) ~= "string" or IsSecret(name) or #name > 1024 then return "" end
    name = ns.Trim(name)
    if #name > 48 or string.find(name, "[%c|]") then return "" end
    return name
end

-- Janelas de chat que existem agora: { { i, name, frame } } (no máx. 20; nomes válidos, sem repetir).
function Profiles.ChatWindows()
    local list, seen = {}, {}
    local count = tonumber(NUM_CHAT_WINDOWS) or 10
    if count ~= count or count < 1 then count = 10 end
    if type(GetChatWindowInfo) ~= "function" then return list end
    for i = 1, math.min(20, math.floor(count)) do
        local ok, name, _, _, _, _, _, shown, _, docked = pcall(GetChatWindowInfo, i)
        local frame = _G["ChatFrame" .. i]
        if ok and type(name) == "string" and not IsSecret(name) and (shown or docked or i == 1)
                and type(frame) == "table" and type(frame.AddMessage) == "function" then
            local clean = Profiles.CleanChatName(name)
            if clean ~= "" and not seen[string.lower(clean)] then
                seen[string.lower(clean)] = true
                list[#list + 1] = { i = i, name = clean, frame = frame }
            end
        end
    end
    return list
end

function Profiles.FindChat(name)
    if type(name) ~= "string" or name == "" then return nil end
    local lower = string.lower(name)
    for _, w in ipairs(Profiles.ChatWindows()) do
        if string.lower(w.name) == lower then return w end
    end
    return nil
end

ns.ChatTarget = function()
    local name = db and db.chatWindow
    if type(name) ~= "string" or name == "" then return nil end
    local w = Profiles.FindChat(name)
    return w and w.frame or nil
end

function Profiles.SetChat(name)
    local w = Profiles.FindChat(name)
    db.chatWindow = (w and w.i ~= 1) and w.name or "" -- a janela 1 é o próprio chat principal
    if db.chatWindow == "" then Print(T("chat_set_main")) else Print(string.format(T("chat_set"), db.chatWindow)) end
    if ns.RefreshOptions then ns.RefreshOptions() end
end

function Profiles.ChatLabel()
    local name = db and db.chatWindow or ""
    if name == "" then return T("chat_main") end
    if Profiles.FindChat(name) then return name end
    return string.format(T("chat_missing"), name)
end

local CHAT_MAIN_WORDS = { principal = true, main = true, padrao = true, ["padrão"] = true, default = true }
function Profiles.ChatCommand(rest)
    local name = Profiles.CleanChatName(string.sub(rest or "", 1, 255))
    if name == "" then
        local names = {}
        for _, w in ipairs(Profiles.ChatWindows()) do names[#names + 1] = w.name end
        Print(string.format(T("chat_now"), Profiles.ChatLabel(), #names > 0 and table.concat(names, ", ") or "--"))
        if db.chatWindow ~= "" and not Profiles.FindChat(db.chatWindow) then
            Print(string.format(T("chat_gone"), db.chatWindow))
        end
    elseif CHAT_MAIN_WORDS[string.lower(name)] then
        Profiles.SetChat("")
    elseif Profiles.FindChat(name) then
        Profiles.SetChat(name)
    else
        Print(string.format(T("chat_unknown"), name))
    end
end

function Profiles.ChatItems()
    local items = { { text = T("chat_main"), checked = db.chatWindow == "", onClick = function() Profiles.SetChat("") end } }
    for _, w in ipairs(Profiles.ChatWindows()) do
        if w.i ~= 1 then
            items[#items + 1] = { text = w.name, checked = string.lower(w.name) == string.lower(db.chatWindow),
                                  onClick = function() Profiles.SetChat(w.name) end }
        end
    end
    items[#items + 1] = { text = T("chat_hint"), r = .6, g = .6, b = .6, onClick = function() end }
    return items
end -- opções da aba Geral
function Profiles.NewsLine(key)
    local item, warn = Profiles.NEWS_ITEM[key], Profiles.NEWS_WARN[key]
    if item and not db.items[item] then return T(key) .. T("news_off_bar") end
    if warn and db.warnings and not db.warnings[warn] then return T(key) .. T("news_off_warn") end
    local option = Profiles.NEWS_OPTION[key]
    if option and not db[option] then return T(key) .. T("news_off_general") end
    return T(key)
end

local function ShowNews(from)
    local names = {}
    for i = (from or 0) + 1, #NEWS do names[#names + 1] = Profiles.NewsLine(NEWS[i]) end
    if #names == 0 then return end
    Print(T("news_title"))
    for _, name in ipairs(names) do Print("  • " .. name) end -- uma novidade por linha, mais fácil de ler
end

local function ShowOnboarding()
    if onboardingShown or not onboarding then return end
    onboardingShown = true
    if onboarding == "welcome" then
        local shown = {}
        for _, key in ipairs(ITEM_ORDER) do if db.items[key] then shown[#shown + 1] = T("name_" .. key) end end
        local on, total = ItemCounts()
        Print(string.format(T("welcome1"), table.concat(shown, ", ")))
        Print(string.format(T("welcome2"), total - on))
        if db.hub then Print(T("welcome_hub")) end
    else
        ShowNews(db.newsSeen)
    end
    db.newsSeen = #NEWS
end

-- No 3.3.5a as coordenadas dependem do mapa "ativo"; ao trocar de zona,
-- voltamos o mapa para a zona atual (sem mexer se o jogador estiver com o mapa aberto).
local function ResetMapToCurrentZone()
    if SetMapToCurrentZone and not (C_Map and C_Map.GetBestMapForUnit) then
        if not (WorldMapFrame and WorldMapFrame:IsShown()) then
            SetMapToCurrentZone()
        end
    end
end

---------------------------------------------------------------------------
-- Itens da barra: cada um devolve o texto que aparece no painel
---------------------------------------------------------------------------

local ITEM_TEXT
-- Texto de um item da barra (Central do Farol, 3.27): o mesmo da célula, protegido.
function ns.ItemText(key)
    local fn = ITEM_TEXT and ITEM_TEXT[key]
    if not fn then return nil end
    local ok, text = pcall(fn)
    return ok and type(text) == "string" and text or nil
end
ITEM_TEXT = {
    fps = function()
        local fps = GetFPS()
        return string.format("%s%d|r fps", ColorHighIsGood(fps, 50, 25), fps)
    end,
    ms = function()
        local ms = GetLatency()
        return string.format("%s%d|r ms", ColorLowIsGood(ms, 100, 250), ms)
    end,
    coords = function()
        local x, y = GetCoords()
        if not x then return "--, --" end
        return string.format("%.1f, %.1f", x * 100, y * 100)
    end,
    zone = function()
        local zone = GetZones()
        if zone == "" then return nil end
        return "|cffffcc66" .. zone .. "|r"
    end,
    durab = function()
        local pct = durability.lowest
        if not pct then return nil end -- sem itens com durabilidade (ex.: personagem sem equipamento)
        return string.format("%s %s%d%%|r", T("label_durab"), ColorHighIsGood(pct, 50, 20), math.floor(pct))
    end,
    gold = function()
        local money = Profiles.Money()
        if not money then return nil end
        local text = FormatMoney(money)
        if db.goldTotal then
            local list, total = RealmCharacters()
            if list and #list > 1 then
                text = text .. " |cffaaaaaa(" .. string.format(T("label_gold_total"), FormatMoneyShort(total)) .. ")|r"
            end
        end
        return text
    end,
    mem = function()
        local mb = GetMemoryMB()
        return string.format("%s %s%.0f MB|r", T("label_mem"), ColorLowIsGood(mb, 150, 400), mb)
    end,
    speed = function()
        local pct = GetSpeedPercent()
        if IsSecret(pct) then return "--" end
        return string.format("%s %d%%", T("label_speed"), math.floor(pct + 0.5))
    end,
    bags = function()
        local free, total = GetBagSpace()
        if not free then return nil end
        return string.format("%s %s%d|r/%d", T("label_bags"), ColorHighIsGood(free, 9, 3), free, total)
    end,
    session = function()
        local delta = GetSessionMoney()
        if not delta then return nil end
        return T("label_session") .. " " .. FormatMoneyDelta(delta)
    end,
    xp = function()
        local cur, max, rested = GetXPInfo()
        if not cur then return nil end -- nível máximo: o item some
        local textXP = string.format("XP %d%%", math.floor(cur / max * 100))
        if rested > 0 then
            textXP = textXP .. string.format(" |cff4da6ff+%d%%|r", math.floor(rested / max * 100))
        end
        return textXP
    end,
    clock = function()
        local clock = GetClockText(db.serverTime)
        if ns.Alarm and ns.Alarm.HasEnabled() then
            clock = clock .. " |TInterface\\Icons\\INV_Misc_PocketWatch_01:12:12|t" -- há alarme ativo
        end
        return clock
    end,
    rep = function()
        local f = GetWatchedFaction()
        if not ValidFaction(f) then return T("label_rep") .. " --" end
        local text = FactionName(f.name) .. " " .. StandingText(f.reaction)
        local _, _, pct = RepProgress(f)
        if pct then text = text .. string.format(" %d%%", pct) end
        local rate = GetRepRate()
        if rate then text = text .. " " .. ns.C.good .. "+" .. FormatBig(rate) .. "/h|r" end
        return text
    end,
    ammo = function()
        local list = GetSupplies()
        if not list then return nil end -- classe sem munição/reagentes: o item some
        if #list == 0 then return T("label_ammo") .. " --" end
        local parts = {}
        for _, s in ipairs(list) do parts[#parts + 1] = SupplyText(s) end
        return table.concat(parts, " · ")
    end,
    junk = function()
        local junk = Profiles.CachedJunk()
        if not junk then return T("label_junk") .. " --" end
        if junk.slots == 0 then return T("label_junk") .. " 0" end
        return T("label_junk") .. " " .. FormatMoneyShort(junk.total) .. " (" .. junk.slots .. ")"
    end,
    prof = function()
        local list = ReadProfessions()
        if not list or #list == 0 then return T("label_prof") .. " --" end
        local shown, parts = {}, {}
        for _, p in ipairs(list) do if p.primary then shown[#shown + 1] = p end end
        if #shown == 0 then shown = list end -- só secundárias: mostra essas
        for _, p in ipairs(shown) do parts[#parts + 1] = FactionName(p.name) .. " " .. ProfText(p) end
        return table.concat(parts, " · ")
    end,
    xph = function()
        if not GetXPInfo() then return nil end -- nível máximo: o item some
        local perHour, toLevel = GetXPRate()
        if not perHour then return T("label_xph") .. " --" end
        local text = T("label_xph") .. " " .. FormatBig(perHour)
        if toLevel then text = text .. " · " .. FormatDuration(toLevel) end
        return text
    end,
    goldh = function()
        local perHour = GetGoldRate()
        if not perHour then return T("label_goldh") .. " --" end
        local copper = perHour >= 0 and math.floor(perHour) or -math.floor(-perHour)
        return T("label_goldh") .. " " .. FormatMoneyDelta(copper)
    end,
    reset = function()
        local daily, weekly = GetResetTimes()
        if not daily and not weekly then return T("label_reset") .. " --" end
        local parts = {}
        if daily then parts[#parts + 1] = T("label_reset_daily") .. " " .. FormatCountdown(daily) end
        if weekly then parts[#parts + 1] = T("label_reset_weekly") .. " " .. FormatCountdown(weekly) end
        return table.concat(parts, " · ")
    end,
    run = function() -- corrida atual numa masmorra/raide (Runs.lua); fora delas, some
        if not ns.Runs then return nil end
        return ns.Runs.BarText()
    end,
    hearth = function() -- Pedra de Regresso (Hearth.lua); sem o lugar informado, some da barra
        if not ns.Hearth then return nil end
        return ns.Hearth.BarText()
    end,
    qdone = function() -- missões concluídas (Completed.lua)
        if not ns.Completed then return nil end
        return ns.Completed.BarText()
    end,
    quests = function() -- diário de missões (Quests.lua)
        if not ns.Quests then return nil end
        return ns.Quests.BarText()
    end,
    farm = function() -- metas de farm/itens (Farm.lua)
        if not ns.Farm then return nil end
        return ns.Farm.BarText()
    end,
    goals = function() -- metas de ouro e de nível (Goals.lua)
        if not ns.Goals then return nil end
        return ns.Goals.BarText()
    end,
    tasks = function() -- lista de tarefas (Tasks.lua)
        if not ns.Tasks then return nil end
        return ns.Tasks.BarText()
    end,
    notes = function() -- bloco de notas (Notes.lua)
        if not ns.Notes then return nil end
        return ns.Notes.BarText()
    end,
    keep = function() -- itens guardados (Keep.lua)
        if not ns.Keep then return nil end
        return ns.Keep.BarText()
    end,
    playtime = function()
        local seconds = GetSessionSeconds()
        if not seconds then return nil end
        return T("label_playtime") .. " " .. FormatDuration(seconds)
    end,
    friends = function()
        local wow, bnet = GetFriendsOnline()
        return string.format("%s %d", T("label_friends"), wow + bnet)
    end,
    guild = function()
        local online = GetGuildOnline()
        if not online then return nil end -- sem guilda: o item some
        return string.format("%s %d", T("label_guild"), online)
    end,
}

---------------------------------------------------------------------------
-- Painel
---------------------------------------------------------------------------

-- Clientes modernos exigem o template "BackdropTemplate" para usar SetBackdrop; os antigos não o possuem.
local backdropTemplate = BackdropTemplateMixin and "BackdropTemplate" or nil
ns.backdropTemplate = backdropTemplate

-- Barra "atual": as funções da barra (desenhar, posicionar, alça, tooltip) usam estas variáveis e os campos db.*
-- da barra atual. Fora de um desenho, a atual é a escolhida no menu; Profiles.With(n, ...) troca por um momento.
-- A barra 1 (FarolFrame) sempre existe e recebe os eventos; as barras 2 e 3 só são criadas quando usadas.
local frame, text, measure, cells, grip
local isSizing = false   -- o jogador está arrastando a alça de largura
local layoutRows = 1     -- quantas linhas a barra tem agora
Profiles.bars, Profiles.cur = {}, 1

function Profiles.Use(n)
    local old = Profiles.bars[Profiles.cur]
    if old then old.isSizing, old.layoutRows = isSizing, layoutRows end
    local bar = Profiles.bars[n]
    Profiles.cur = n
    frame, text, measure, cells, grip = bar.frame, bar.text, bar.measure, bar.cells, bar.grip
    isSizing, layoutRows = bar.isSizing, bar.layoutRows
end

-- Executa fn com a barra N como atual e volta para a anterior (mesmo se fn der erro).
function Profiles.With(n, fn, ...)
    local prev = Profiles.cur
    if prev == n then return fn(...) end
    if not Profiles.bars[n] then return end
    Profiles.Use(n)
    local ok, err = pcall(fn, ...)
    Profiles.Use(prev)
    if not ok then error(err, 0) end
end

-- Executa fn para cada barra que existe.
function Profiles.Each(fn)
    for n = 1, Profiles.MAX_BARS do
        if Profiles.bars[n] then Profiles.With(n, fn) end
    end
end

-- Área invisível de mouse sobre o item: tooltip só deste item. Arrastar e clicar continuam indo para a barra.
local function AttachHover(cell, owner, n)
    local hover = CreateFrame("Frame", nil, owner)
    hover:EnableMouse(true)
    if hover.RegisterForDrag then hover:RegisterForDrag("LeftButton") end
    local function forward(script)
        return function(_, ...)
            local handler = owner:GetScript(script)
            if handler then handler(owner, ...) end
        end
    end
    -- 3.76: clique esquerdo abre a tela do item (BarClick.lua); arrastar não conta como clique.
    local drag, up = forward("OnDragStart"), forward("OnMouseUp")
    hover:SetScript("OnMouseDown", function(_, button) ns.BarClick.Down(cell.farolKey, button) end)
    hover:SetScript("OnDragStart", function(...) ns.BarClick.Drag(); drag(...) end)
    hover:SetScript("OnDragStop", forward("OnDragStop"))
    hover:SetScript("OnMouseUp", function(self, button) up(self, button); ns.BarClick.Up(cell.farolKey, button) end)
    hover:SetScript("OnEnter", function()
        if ns.ShowTooltip then Profiles.With(n, ns.ShowTooltip, owner, cell.farolKey) end
    end)
    hover:SetScript("OnLeave", function() GameTooltip:Hide() end)
    hover:Hide()
    cell.hover = hover
end

-- Cria o quadro da barra N (sem os scripts: Profiles.Wire, mais abaixo).
function Profiles.NewBar(n)
    local f = CreateFrame("Frame", n == 1 and "FarolFrame" or ("FarolBar" .. n), UIParent, backdropTemplate)
    f:SetSize(330, 26)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    if f.SetBackdrop then
        f:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        f:SetBackdropColor(0, 0, 0, 0.7)
        f:SetBackdropBorderColor(0.4, 0.4, 0.4, 1)
    end
    if n > 1 then f:Hide() end -- aparece só depois de configurada (ApplyVisibility)

    -- Cada informação é uma "célula" (um texto próprio), posicionada numa grade de colunas
    -- alinhadas à esquerda. O número de colunas depende da largura que o jogador escolher.
    local first = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall") -- 1ª célula
    first:SetJustifyH("LEFT")
    first.farolCell = 1
    -- Texto invisível usado só para medir a largura de cada informação e a altura de uma linha.
    local m = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    m:Hide()
    AttachHover(first, f, n)

    -- Alça no canto inferior direito: arrastar muda a LARGURA; a altura se ajusta sozinha.
    -- Fica escondida com a barra travada, para não mudar o formato sem querer.
    f:SetResizable(true)
    if f.SetResizeBounds then
        f:SetResizeBounds(60, 20, 4000, 2000)
    else
        if f.SetMinResize then f:SetMinResize(60, 20) end
        if f.SetMaxResize then f:SetMaxResize(4000, 2000) end
    end
    local g = CreateFrame("Button", n == 1 and "FarolBarResize" or ("FarolBarResize" .. n), f)
    g:SetSize(12, 12)
    g:SetPoint("BOTTOMRIGHT", -1, 1)
    g:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    g:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    g:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")

    Profiles.bars[n] = { frame = f, text = first, measure = m, cells = { first }, grip = g,
                         isSizing = false, layoutRows = 1 }
    return Profiles.bars[n]
end

Profiles.NewBar(1)
Profiles.Use(1)
-- Fonte original da barra: só o tamanho muda (a fonte e o contorno continuam os do jogo).
local FONT_PATH, _, FONT_FLAGS = text:GetFont()
text:SetText("...")

local function Cell(index)
    local cell = cells[index]
    if not cell then
        cell = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        cell:SetJustifyH("LEFT")
        cell.farolCell = index
        if FONT_PATH and db then cell:SetFont(FONT_PATH, db.fontSize, FONT_FLAGS) end
        AttachHover(cell, frame, Profiles.cur)
        cells[index] = cell
    end
    return cell
end

Profiles.PAD_X, Profiles.PAD_Y, Profiles.GAP_X = 10, 4, 14 -- margens e espaço entre colunas (pixels)

-- Altura de uma linha: a altura real do texto (medida pelo jogo) ou do ícone, o que for maior.
local function LineHeight()
    measure:SetText("Ag")
    local textHeight = measure:GetStringHeight()
    if type(textHeight) ~= "number" or textHeight <= 0 then textHeight = db.fontSize end
    return math.max(textHeight, db.icons and db.iconSize or 0) + 3
end

local function SavePosition()
    local point, _, relPoint, x, y = frame:GetPoint()
    db.point, db.relPoint = point, relPoint
    db.x, db.y = math.floor(x + 0.5), math.floor(y + 0.5)
    FarolDB = db
end

local function ApplyPosition()
    frame:ClearAllPoints()
    frame:SetPoint(db.point, UIParent, db.relPoint, db.x, db.y)
end

-- Ícone de cada item (texturas do próprio jogo). Recorte 5..59 remove a borda do ícone.
local ITEM_ICONS = {
    fps = "INV_Misc_Spyglass_03",       ms = "Spell_Nature_Lightning",
    mem = "INV_Misc_Gear_01",           coords = "INV_Misc_Map_01",
    zone = "Spell_Nature_FarSight",     speed = "Ability_Rogue_Sprint",
    durab = "Trade_BlackSmithing",      bags = "INV_Misc_Bag_08",
    gold = "INV_Misc_Coin_01",          session = "INV_Misc_Coin_02",
    goldh = "INV_Misc_Coin_04",         xp = "INV_Misc_Book_09",
    xph = "Spell_Holy_BorrowedTime",    clock = "INV_Misc_PocketWatch_01",
    rep = "Achievement_Reputation_01",  reset = "INV_Misc_Note_06",  tasks = "INV_Scroll_03",  notes = "INV_Misc_Note_02",  keep = "INV_Box_01",  goals = "Ability_Hunter_SniperShot",  farm = "INV_Misc_Bag_09",  quests = "INV_Misc_Book_09",  qdone = "INV_Misc_Book_08",  hearth = "INV_Misc_Rune_01",  run = "INV_Misc_Key_03",
    prof = "Trade_Mining",              junk = "INV_Misc_Bone_HumanSkull_01",
    ammo = "INV_Ammo_Arrow_02",
    playtime = "INV_Misc_PocketWatch_02", friends = "Spell_Holy_PrayerOfFortitude",
    guild = "INV_Shirt_GuildTabard_01",
}
ns.ITEM_ICONS = ITEM_ICONS
ns.ITEM_ORDER = ITEM_ORDER -- ordem padrão; a ordem escolhida pelo jogador fica em db.order

local function IconTag(key)
    local icon = ITEM_ICONS[key]
    if not icon then return "" end
    local size = db.iconSize
    return "|TInterface\\Icons\\" .. icon .. ":" .. size .. ":" .. size .. ":0:0:64:64:5:59:5:59|t "
end

-- Desenha a barra atual.
function Profiles.Layout()
    local parts, keys, keyList = {}, {}, {}
    for _, key in ipairs(db.order or ITEM_ORDER) do -- ordem escolhida pelo jogador
        if db.items[key] then
            local ok, value = pcall(ITEM_TEXT[key])
            if not ok then value = "--" end
            if value then
                if db.icons then value = IconTag(key) .. value end
                parts[#parts + 1] = value
                keys[#parts] = key
                keyList[#parts] = key
            end
        end
    end

    if #parts == 0 then
        parts = { ns.C.dim .. T("none_shown") .. "|r" }
    end

    -- Largura de cada informação. 3.59: só mede o texto que mudou (o resto vem do que a barra já mostrava); a
    -- aparência (fonte) apaga essa memória.
    local cache = frame.farolLayout
    if not cache then cache = { text = {}, width = {} }; frame.farolLayout = cache end
    local widths = {}
    for i, part in ipairs(parts) do
        if cache.text[i] == part and cache.width[i] then
            widths[i] = cache.width[i]
        else
            measure:SetText(part)
            widths[i] = measure:GetStringWidth() or 0
        end
    end

    -- Quantas colunas cabem: começa com tudo numa linha e reduz até caber na largura escolhida.
    -- Cada coluna tem a largura da maior informação dela (colunas alinhadas, como uma tabela).
    local n = #parts
    local available
    if isSizing then
        available = frame:GetWidth()            -- enquanto o jogador arrasta a alça
    elseif db.barWidth > 0 then
        available = db.barWidth                 -- largura escolhida (1 = uma coluna)
    end
    local cols, colWidths, total
    for c = n, 1, -1 do
        local w = {}
        for i = 1, n do
            local col = (i - 1) % c + 1
            w[col] = math.max(w[col] or 0, widths[i])
        end
        local sum = Profiles.PAD_X * 2 + Profiles.GAP_X * (c - 1)
        for col = 1, c do sum = sum + w[col] end
        if not available or sum <= available or c == 1 then
            cols, colWidths, total = c, w, sum
            break
        end
    end

    -- Posiciona cada célula na grade, alinhada à esquerda.
    local lineHeight = LineHeight()
    -- 3.59: grade igual à da última vez (mesmos itens, colunas e larguras) = só troca o texto das células que mudaram.
    local geo = n .. ":" .. cols .. ":" .. lineHeight .. ":" .. total .. ":" .. table.concat(colWidths, ",") .. ":"
        .. table.concat(keyList, ",")
    if not isSizing and cache.geo == geo then
        for i = 1, n do
            if cache.text[i] ~= parts[i] then
                local cell = Cell(i)
                cell:SetText(parts[i])
                if cache.width[i] ~= widths[i] then cell.hover:SetSize(widths[i] + Profiles.GAP_X, lineHeight) end
                cache.text[i], cache.width[i] = parts[i], widths[i]
            end
        end
        return
    end
    local colX, x = {}, Profiles.PAD_X
    for col = 1, cols do
        colX[col] = x
        x = x + colWidths[col] + Profiles.GAP_X
    end
    for i = 1, n do
        local cell = Cell(i)
        local row, col = math.floor((i - 1) / cols), (i - 1) % cols + 1
        cell:ClearAllPoints()
        cell:SetPoint("TOPLEFT", frame, "TOPLEFT", colX[col], -Profiles.PAD_Y - row * lineHeight - 2)
        cell:SetText(parts[i])
        cell:Show()
        cell.farolKey = keys[i]
        cell.hover:ClearAllPoints()
        cell.hover:SetPoint("TOPLEFT", cell, "TOPLEFT", -Profiles.GAP_X / 2, 2)
        cell.hover:SetSize(widths[i] + Profiles.GAP_X, lineHeight)
        if keys[i] then cell.hover:Show() else cell.hover:Hide() end
    end
    for i = n + 1, #cells do cells[i]:Hide(); cells[i].hover:Hide() end
    for i = 1, math.max(n, #cache.text) do cache.text[i], cache.width[i] = parts[i], widths[i] end
    cache.geo = not isSizing and geo or nil

    layoutRows = math.ceil(n / cols)
    if not isSizing then frame:SetWidth(math.max(60, total)) end -- a barra encolhe até o conteúdo
    frame:SetHeight(math.max(26, Profiles.PAD_Y * 2 + layoutRows * lineHeight))
    if Profiles.cur == 1 and ns.LayoutQuickButtons then ns.LayoutQuickButtons() end -- botões ficam na barra 1
end

-- Redesenha todas as barras.
local function UpdateText() Profiles.Each(Profiles.Layout) end

-- Escala, fundo e borda da barra atual.
function Profiles.Appearance()
    frame.farolLayout = nil -- 3.59: fonte/escala mudam as larguras: mede tudo de novo
    frame:SetScale(db.scale)
    if FONT_PATH then
        for _, cell in ipairs(cells) do cell:SetFont(FONT_PATH, db.fontSize, FONT_FLAGS) end
        measure:SetFont(FONT_PATH, db.fontSize, FONT_FLAGS)
    end
    if frame.SetBackdropColor then
        frame:SetBackdropColor(0, 0, 0, db.bgAlpha)
        frame:SetBackdropBorderColor(0.4, 0.4, 0.4, db.border and 1 or 0)
    end
    Profiles.Layout()
end

local function ApplyAppearance()
    if ns.Warnings and ns.Warnings.UpdateButton then ns.Warnings.UpdateButton() end
    if ns.Loot and ns.Loot.UpdateButton then ns.Loot.UpdateButton() end
    if ns.Notes and ns.Notes.UpdateButton then ns.Notes.UpdateButton() end
    Profiles.Each(Profiles.Appearance)
end

---------------------------------------------------------------------------
-- Tooltip (passar o mouse sobre o painel)
---------------------------------------------------------------------------

local WHITE = { 1, 1, 1 }
local GOLD_TXT = { 1, 0.82, 0 }

local function AddPair(label, value)
    GameTooltip:AddDoubleLine(label, value, GOLD_TXT[1], GOLD_TXT[2], GOLD_TXT[3], WHITE[1], WHITE[2], WHITE[3])
end

-- Listas longas: no máximo LIST_MAX linhas e um "e mais N" no fim.
local LIST_MAX = 5
local function More(count)
    if count > LIST_MAX then GameTooltip:AddLine("   " .. string.format(T("tt_more"), count - LIST_MAX), 0.6, 0.6, 0.6) end
end

-- Seções do tooltip. Cada item da barra mostra só as suas (TIP_SECTIONS); Shift ou a opção "Tooltip completo"
-- mostram todas, na ordem de TIP_ORDER.
local TIP = {}

TIP.perf = function()
    local fps = Safe(GetFPS)
    AddPair("FPS", fps and tostring(fps) or "--")
    local _, home, world = Safe(GetLatency)
    AddPair(T("tt_latency"), home and string.format(T("tt_lat_value"), home, world) or "--")
    local mb = Safe(GetMemoryMB)
    AddPair(T("tt_mem"), mb and string.format("%.1f MB", mb) or "--")
end

TIP.place = function()
    local x, y = GetCoords()
    AddPair(T("tt_coords"), x and string.format("%.1f, %.1f", x * 100, y * 100) or "--, --")
    local zone, sub = Safe(GetZones)
    AddPair(T("tt_zone"), (zone and zone ~= "") and zone or "--")
    if sub and sub ~= "" and sub ~= zone then AddPair(T("tt_subzone"), sub) end
    local speed = Safe(GetSpeedPercent)
    AddPair(T("tt_speed"), (speed and not IsSecret(speed)) and string.format("%d%%", math.floor(speed + 0.5)) or "--")
end

TIP.durab = function()
    if not durability.lowest then GameTooltip:AddLine(T("tt_no_gear"), 0.6, 0.6, 0.6) return end
    AddPair(T("tt_durab"), string.format("%s%d%%|r", ColorHighIsGood(durability.lowest, 50, 20), math.floor(durability.lowest)))
    if #durability.damaged == 0 then GameTooltip:AddLine(T("tt_all_ok"), 0.6, 0.6, 0.6) return end
    for i = 1, math.min(LIST_MAX, #durability.damaged) do
        local entry = durability.damaged[i]
        local link = Safe(GetInventoryItemLink, "player", entry.slot)
        if type(link) ~= "string" or IsSecret(link) then link = string.format(T("tt_slot"), entry.slot) end
        GameTooltip:AddDoubleLine("  " .. link, string.format("%s%d%%|r", ColorHighIsGood(entry.pct, 50, 20), math.floor(entry.pct)))
    end
    More(#durability.damaged)
end

TIP.gold = function()
    local money = Profiles.Money()
    AddPair(T("tt_gold"), money and FormatMoney(money) or "--")
    local delta = Safe(GetSessionMoney)
    if delta then AddPair(T("tt_session"), FormatMoneyDelta(delta)) end
    local goldRate = Safe(GetGoldRate)
    if goldRate then
        local copper = goldRate >= 0 and math.floor(goldRate) or -math.floor(-goldRate)
        AddPair(T("tt_goldh"), FormatMoneyDelta(copper))
    else
        AddPair(T("tt_goldh"), T("tt_rate_wait"))
    end
    if ns.Sources then pcall(ns.Sources.TipGold) end -- de onde veio o ouro (opção, desligada)
    if ns.Spend then pcall(ns.Spend.TipGold) end -- para onde foi o ouro (3.68, opção desligada; estimativa)
    local chars, charsTotal, realm = Safe(RealmCharacters)
    if chars and #chars > 1 then
        AddPair(string.format(T("tt_gold_total"), realm == Profiles.REALM_FALLBACK and T("realm_this") or FactionName(realm)), FormatMoneyShort(charsTotal))
        for i = 1, math.min(LIST_MAX, #chars) do
            local c = chars[i]
            local when = c.current and T("tt_gold_this") or FormatWhen(c.t)
            if c.bind then when = when .. " · " .. c.bind end -- onde a Pedra de Regresso estava vinculada
            GameTooltip:AddDoubleLine("   " .. FactionName(c.name) .. " (" .. c.level .. ")",
                FormatMoneyShort(c.gold) .. "  |cff8c8c8c" .. when .. "|r", 0.8, 0.8, 0.8, 1, 1, 1)
        end
        More(#chars)
    end
end

-- Seus outros personagens: descanso estimado e instâncias salvas.
TIP.alts = function()
    local rested = Safe(RestedAlts)
    if rested and #rested > 0 then
        GameTooltip:AddLine(T("tt_rest_title"), GOLD_TXT[1], GOLD_TXT[2], GOLD_TXT[3])
        for i = 1, math.min(LIST_MAX, #rested) do
            local r = rested[i]
            local status = r.full and (ns.C.good .. T("tt_rest_full") .. "|r")
                or string.format(T("tt_rest_eta"), FormatCountdown(r.eta))
            local place = "|cff8c8c8c" .. (r.inn and T("tt_rest_inn") or T("tt_rest_out")) .. "|r"
            GameTooltip:AddDoubleLine("   " .. FactionName(r.name) .. " (" .. r.level .. ")",
                r.pct .. "%  " .. status .. "  " .. place, 0.8, 0.8, 0.8, 1, 1, 1)
        end
        More(#rested)
    end
    local altLocks = Safe(AltLockouts)
    if altLocks and #altLocks > 0 then
        GameTooltip:AddLine(T("tt_locks_alts"), GOLD_TXT[1], GOLD_TXT[2], GOLD_TXT[3])
        for i = 1, math.min(LIST_MAX, #altLocks) do
            local a = altLocks[i]
            GameTooltip:AddLine("   " .. FactionName(a.name) .. " (" .. a.level .. "): " .. table.concat(a.locks, ", "),
                0.8, 0.8, 0.8, true)
        end
        More(#altLocks)
    end
end

TIP.bags = function()
    local free, total = Safe(GetBagSpace)
    AddPair(T("tt_bags"), free and string.format("%d / %d", free, total) or "--")
end

TIP.supply = function()
    local list = Safe(GetSupplies)
    if not list then return end
    if #list == 0 then AddPair(T("tt_supply"), T("tt_supply_none")) return end
    for _, s in ipairs(list) do
        local value = tostring(s.count)
        if SUPPLY_COLORS[s.state] then value = SUPPLY_COLORS[s.state] .. value .. "|r" end
        AddPair(T("sup_" .. s.key), value)
    end
    local ay, ar = SupplyLimits("ammo")
    local ry, rr = SupplyLimits("reagent")
    local kind = list[1].kind
    AddPair(T("tt_supply_limits"), kind == "ammo" and (ay .. " / " .. ar) or (ry .. " / " .. rr))
    GameTooltip:AddLine(T("tt_supply_hint"), 0.6, 0.6, 0.6)
end

TIP.junk = function()
    local junk = Safe(Profiles.CachedJunk)
    if not junk then AddPair(T("tt_junk"), "--") return end
    AddPair(T("tt_junk"), junk.slots > 0 and FormatMoneyShort(junk.total) or "0")
    if junk.slots > 0 then
        AddPair(T("tt_junk_slots"), tostring(junk.slots))
        for i = 1, math.min(LIST_MAX, #junk.items) do
            local item = junk.items[i]
            local name = "   " .. FactionName(item.name) .. (item.count > 1 and (" x" .. item.count) or "")
            GameTooltip:AddDoubleLine(name, FormatMoneyShort(item.value), 0.62, 0.62, 0.62, 1, 1, 1)
        end
        More(#junk.items)
        GameTooltip:AddLine(T("tt_junk_hint"), 0.6, 0.6, 0.6)
    end
    if junk.pending > 0 then GameTooltip:AddLine(string.format(ns.TN("tt_junk_pending", junk.pending), junk.pending), 0.6, 0.6, 0.6) end
end

TIP.xp = function()
    local cur, max, rested = Safe(GetXPInfo)
    if not cur then AddPair(T("tt_xp"), T("tt_maxlevel")) return end
    AddPair(T("tt_xp"), string.format("%d / %d (%d%%)", cur, max, math.floor(cur / max * 100)))
    if rested and rested > 0 then
        AddPair(T("tt_rested"), string.format("%d (%d%%)", rested, math.floor(rested / max * 100)))
    end
    local perHour, toLevel = Safe(GetXPRate)
    if perHour then
        AddPair(T("tt_xph"), FormatBig(perHour))
        if toLevel then AddPair(T("tt_tolevel"), FormatDuration(toLevel)) end
    else
        AddPair(T("tt_xph"), T("tt_rate_wait"))
    end
    if ns.Sources then pcall(ns.Sources.TipXP, AddPair) end -- de onde veio o XP (opção, desligada)
end

TIP.rep = function()
    local f = Safe(GetWatchedFaction)
    if not ValidFaction(f) then AddPair(T("tt_rep"), T("tt_rep_none")) return end
    AddPair(T("tt_rep"), FactionName(f.name))
    AddPair(T("tt_rep_standing"), StandingText(f.reaction))
    local cur, total, pct = RepProgress(f)
    if cur then
        AddPair(T("tt_rep_progress"), string.format("%s / %s (%d%%)", FormatBig(cur), FormatBig(total), pct))
        local rate = Safe(GetRepRate)
        if rate then
            AddPair(T("tt_rep_rate"), "+" .. FormatBig(rate))
            AddPair(T("tt_rep_next"), FormatDuration((total - cur) / rate * 3600))
        else
            AddPair(T("tt_rep_rate"), T("tt_rate_wait"))
        end
    end
    if ns.Reputation and type(f.id) == "number" then pcall(ns.Reputation.TipLine, f.id, AddPair) end -- 3.41
end

TIP.prof = function()
    local list = Safe(ReadProfessions)
    if not list or #list == 0 then AddPair(T("tt_prof"), T("tt_prof_none")) return end
    for _, p in ipairs(list) do
        local value = ProfText(p)
        local gain = ProfGain(p)
        if gain > 0 then value = value .. string.format(T("tt_prof_gain"), gain) end
        AddPair(FactionName(p.name), value)
        if ProfState(p) == "cap" then GameTooltip:AddLine("   " .. T("tt_prof_cap"), 1, 0.4, 0.4) end
    end
end

TIP.clock = function()
    AddPair(T("tt_clock_local"), Safe(GetClockText, false) or "--")
    AddPair(T("tt_clock_server"), Safe(GetClockText, true) or "--")
    if ns.Alarm then pcall(ns.Alarm.AddTooltipLines, AddPair) end
end

TIP.reset = function()
    local daily, weekly = Safe(GetResetTimes)
    for _, entry in ipairs({ { "tt_reset_daily", daily }, { "tt_reset_weekly", weekly } }) do
        if entry[2] then
            local localText, serverText = ResetMoment(entry[2])
            AddPair(T(entry[1]), string.format(T("tt_reset_at"), FormatCountdown(entry[2]), localText, serverText))
        else
            AddPair(T(entry[1]), T("tt_reset_none"))
        end
    end
    RequestLockouts(false) -- no máximo uma vez por minuto
    local locks = Safe(ReadLockouts)
    if not locks then return end
    if #locks == 0 then
        AddPair(T("tt_locks"), locksLoaded and T("tt_locks_none") or T("tt_locks_wait"))
        return
    end
    GameTooltip:AddLine(T("tt_locks"), GOLD_TXT[1], GOLD_TXT[2], GOLD_TXT[3])
    for i = 1, math.min(LIST_MAX, #locks) do
        local l = locks[i]
        local value = string.format(T("tt_locks_reset"), FormatCountdown(l.reset))
        if l.killed then value = string.format(T("tt_locks_bosses"), l.killed, l.total) .. "  " .. value end
        GameTooltip:AddDoubleLine("   " .. l.name, value, 0.8, 0.8, 0.8, 1, 1, 1)
    end
    More(#locks)
end

TIP.tasks = function() if ns.Tasks then ns.Tasks.Tooltip() end end
TIP.notes = function() if ns.Notes then ns.Notes.Tooltip() end end
TIP.goals = function() if ns.Goals then ns.Goals.Tooltip() end end
TIP.run = function() if ns.Runs then ns.Runs.Tooltip() end end
TIP.farm = function() if ns.Farm then ns.Farm.Tooltip() end end
TIP.keep = function() if ns.Keep then ns.Keep.Tooltip() end end
TIP.quests = function() if ns.Quests then ns.Quests.Tooltip() end end
TIP.hearth = function() if ns.Hearth then ns.Hearth.Tooltip() end end
TIP.qdone = function() if ns.Completed then ns.Completed.Tooltip() end end

TIP.playtime = function()
    local seconds = Safe(GetSessionSeconds)
    AddPair(T("tt_playtime"), seconds and FormatDuration(seconds) or "--")
end

TIP.social = function()
    local wow, bnet = Safe(GetFriendsOnline)
    AddPair(T("tt_friends"), wow and string.format(T("tt_friends_value"), wow, bnet) or "--")
    local gOnline, gTotal = Safe(GetGuildOnline)
    AddPair(T("tt_guild"), gOnline and string.format("%d / %d", gOnline, gTotal or 0) or T("tt_noguild"))
end

-- Item da barra -> seções do seu tooltip.
local TIP_SECTIONS = {
    fps = { "perf" }, ms = { "perf" }, mem = { "perf" },
    coords = { "place" }, zone = { "place" }, speed = { "place" }, hearth = { "hearth" },
    durab = { "durab" }, bags = { "bags", "junk" }, junk = { "junk", "bags" }, ammo = { "supply" },
    gold = { "gold", "alts" }, session = { "gold" }, goldh = { "gold" },
    xp = { "xp" }, xph = { "xp" }, rep = { "rep" }, prof = { "prof" }, goals = { "goals" }, farm = { "farm" }, quests = { "quests" }, qdone = { "qdone" },
    clock = { "clock" }, reset = { "reset" }, tasks = { "tasks" }, notes = { "notes" }, keep = { "keep" }, playtime = { "playtime" }, run = { "run" },
    friends = { "social" }, guild = { "social" },
}
ns.TIP_SECTIONS = TIP_SECTIONS

-- Tooltip completo: tudo, na ordem de sempre (rep, lixo, profissões e resets só se estiverem ligados na barra).
local TIP_ORDER = { "perf", "place", "hearth", " ", "durab", " ", "gold", "alts", "bags", "xp", " ", "clock",
                    "rep", "junk", "supply", "prof", "goals", "farm", "quests", "qdone", "reset", "tasks", "notes", "keep", "playtime", "run", "social" }
local TIP_NEEDS_ITEM = { hearth = "hearth", rep = "rep", junk = "junk", supply = "ammo", prof = "prof", reset = "reset", tasks = "tasks", notes = "notes", keep = "keep", goals = "goals", farm = "farm", quests = "quests", qdone = "qdone", run = "run" }

local function FillTooltip(key, full)
    GameTooltip:AddLine(ICON .. " Farol", 0.2, 0.8, 1)
    if full or not key then -- tooltip completo: Shift, a opção, ou o mouse no fundo da barra
        do
            for _, section in ipairs(TIP_ORDER) do
                if section == " " then
                    GameTooltip:AddLine(" ")
                elseif not TIP_NEEDS_ITEM[section] or db.items[TIP_NEEDS_ITEM[section]] then
                    pcall(TIP[section])
                end
            end
        end
    else
        for _, section in ipairs(TIP_SECTIONS[key] or {}) do pcall(TIP[section]) end
    end
    GameTooltip:AddLine(" ")
    local click = key and ns.BarClick and ns.BarClick.TipLine(key) -- 3.76
    if click then GameTooltip:AddLine(click, 1, 0.82, 0) end
    if not full then GameTooltip:AddLine(T("tt_shift_full"), 0.6, 0.6, 0.6) end
    GameTooltip:AddLine(db.locked and T("tt_locked") or T("tt_drag"), 0.6, 0.6, 0.6)
    local itemsOn, itemsTotal = ItemCounts()
    GameTooltip:AddLine(itemsOn < itemsTotal and string.format(T("tt_rightclick_more"), itemsTotal - itemsOn)
        or T("tt_rightclick"), 0.6, 0.6, 0.6)
    GameTooltip:AddLine(T("tt_help"), 0.6, 0.6, 0.6)
end

-- Qual item está sob o mouse (nil = fundo da barra). Shift ou a opção "Tooltip completo" mostram tudo.
local tipKey
local function ShiftDown()
    if not IsShiftKeyDown then return false end
    local ok, value = pcall(IsShiftKeyDown)
    return ok and value and true or false
end

local function ShowTooltip(_, key)
    if not db then return end
    tipKey, Profiles.tipBar = key, Profiles.cur
    GameTooltip:SetOwner(frame, "ANCHOR_BOTTOM")
    GameTooltip:ClearLines()
    local full = db.tooltipFull or ShiftDown() or key == nil
    pcall(FillTooltip, key, full)
    GameTooltip:Show()
end
ns.ShowTooltip = ShowTooltip

local function TooltipIsOurs()
    local bar = Profiles.bars[Profiles.tipBar or 1]
    return bar ~= nil and GameTooltip ~= nil and GameTooltip:IsShown() and GameTooltip.IsOwned ~= nil
        and GameTooltip:IsOwned(bar.frame)
end

-- A atualização periódica roda uma vez só, pela primeira barra visível (barra escondida não recebe OnUpdate).
function Profiles.Leader()
    for n = 1, Profiles.MAX_BARS do
        local bar = Profiles.bars[n]
        if bar and bar.frame:IsShown() then return n end
    end
end

-- Algum item visível em alguma barra visível? (pedidos ao servidor só se alguém vai mostrar o resultado)
function Profiles.AnyItem(key)
    for n = 1, Profiles.MAX_BARS do
        local bar = Profiles.bars[n]
        if bar and bar.frame:IsShown() and Profiles.Data(n).items[key] then return true end
    end
    return false
end

Profiles.elapsed = 0
function Profiles.Tick(n, elapsed)
    if not db or Profiles.Leader() ~= n then return end
    Profiles.elapsed = Profiles.elapsed + elapsed
    if Profiles.elapsed >= UPDATE_INTERVAL then
        Profiles.elapsed = 0
        pcall(SampleXP) -- mede o XP antes de redesenhar, para a taxa não ficar atrasada
        pcall(SampleRep)
        if Profiles.AnyItem("prof") then pcall(SampleProfs) end
        pcall(RecordCharacter) -- ouro e nível deste personagem (para o total da conta)
        UpdateText()
        if Profiles.AnyItem("guild") then RequestGuildRoster() end
        if TooltipIsOurs() then Profiles.With(Profiles.tipBar, ShowTooltip, nil, tipKey) end -- mesmo item
    end
end

ns.ApplyAppearance = function() ApplyAppearance() end

function Profiles.Grip()
    if db.locked then grip:Hide() else grip:Show() end
end
local function UpdateGrip() Profiles.Each(Profiles.Grip) end
ns.UpdateGrip = UpdateGrip

-- Atalhos de formato (usados pela janela Aparência e pelos comandos).
function ns.SetBarWidth(width) -- barra escolhida no menu
    db.barWidth = width
    UpdateText()
end
ns.UpdateText = function() UpdateText() end

-- Botões rápidos ao lado da barra (histórico de avisos, saques...), na ordem em que foram criados.
-- Os visíveis ficam encostados um no outro; se um some, o próximo encosta no anterior.
ns.quickButtons = {}
function ns.LayoutQuickButtons() Profiles.With(1, Profiles.QuickButtons) end -- sempre ao lado da barra 1
function Profiles.QuickButtons()
    local anchor = frame
    for _, button in ipairs(ns.quickButtons) do
        if button:IsShown() then
            button:ClearAllPoints()
            if anchor == frame and layoutRows > 1 then
                button:SetPoint("TOPLEFT", frame, "TOPRIGHT", 2, -4) -- várias linhas: no canto de cima
            else
                button:SetPoint("LEFT", anchor, "RIGHT", 2, 0)
            end
            button:SetSize(db.iconSize + 4, db.iconSize + 4) -- acompanha o tamanho dos ícones
            anchor = button
        end
    end
end
ns.frame = Profiles.bars[1].frame

-- Combate e instância: a barra some temporariamente se o jogador escolheu isso.
local inCombat = false

local function InHiddenInstance()
    if not (db.hideInstance and IsInInstance) then return false end
    local inside, kind = IsInInstance()
    return inside and kind ~= "none" and true or false
end

function Profiles.Visibility()
    local visible = db.shown and not Profiles.allHidden -- "esconder todas" (botão do minimapa, só nesta sessão)
        and not (db.hideCombat and inCombat)
        and not InHiddenInstance()
    if visible then frame:Show() else frame:Hide() end
end
local function ApplyVisibility() Profiles.Each(Profiles.Visibility) end

-- Esconder/mostrar todas as barras de uma vez (botão do minimapa). Só nesta sessão: não é salvo.
ns.AllBarsHidden = function() return Profiles.allHidden == true end
ns.SetAllBarsHidden = function(value)
    Profiles.allHidden = value and true or nil
    ApplyVisibility()
    return Profiles.allHidden == true
end

---------------------------------------------------------------------------
-- Ações (usadas pelos comandos e pelo menu de opções)
---------------------------------------------------------------------------

local RefreshOptions -- definida abaixo; sincroniza as caixinhas com as configurações

local function SetShown(value)
    db.shown = value
    ApplyVisibility()
    RefreshOptions()
end

local function SetLocked(value)
    db.locked = value
    UpdateGrip()
    RefreshOptions()
end

local function SetServerTime(value)
    db.serverTime = value
    UpdateText()
    RefreshOptions()
end

local function SetSummary(value)
    db.summary = value
    RefreshOptions()
end

function Profiles.SetColorblind(value)
    db.colorblind = value and true or false
    Profiles.ApplyPalette()
    UpdateText()
    RefreshOptions()
    -- Os números dos botões 📝 👜 trocam de cor na hora (não só no próximo aviso/saque).
    if ns.Warnings and ns.Warnings.UpdateButton then pcall(ns.Warnings.UpdateButton) end
    if ns.Loot and ns.Loot.UpdateButton then pcall(ns.Loot.UpdateButton) end
    if ns.Notes and ns.Notes.UpdateButton then pcall(ns.Notes.UpdateButton) end
    Print(db.colorblind and T("cb_on") or T("cb_off"))
end

local function SetGoldTotal(value)
    db.goldTotal = value
    UpdateText()
    RefreshOptions()
end

local function ResetPosition()
    db.point, db.relPoint, db.x, db.y = DEFAULTS.point, DEFAULTS.relPoint, DEFAULTS.x, Profiles.DefaultY(Profiles.cur)
    ApplyPosition()
    if ns.Warnings and ns.Warnings.SetPopupWidth then pcall(ns.Warnings.SetPopupWidth, 0) end -- janela de avisos: largura padrão
end

local function SetLang(lang)
    db.lang = lang
    UpdateText()
    RefreshOptions()
    if ns.Hub then ns.Hub.Refresh() end
    if ns.Alarm then ns.Alarm.Refresh() end
    if ns.Loot then ns.Loot.Refresh() end
    if ns.Warnings then ns.Warnings.Refresh() end
    if ns.Appearance then ns.Appearance.Refresh() end
    if ns.Order then ns.Order.Refresh() end
end

local function SetItemVisible(key, value)
    db.items[key] = value
    if Profiles.packBackup then Profiles.packBackup.name = nil end -- a faixa volta a mostrar a contagem
    UpdateText()
    RefreshOptions()
    if ns.Order then ns.Order.Refresh() end -- atualiza o "escondido" na janela de ordem
end
-- Primeiros passos (3.36, Start.lua) liga/desliga itens da barra, o resumo e as cores pelos mesmos caminhos do menu.
ns.SetItemVisible = function(key, value) if ITEM_DEFAULTS[key] ~= nil then SetItemVisible(key, value and true or false) end end
ns.SetSummary = function(value) SetSummary(value and true or false) end
ns.SetColorblind = function(value) Profiles.SetColorblind(value) end

---------------------------------------------------------------------------
-- Menu de opções (caixinhas para marcar)
-- Os mesmos controles aparecem na janela própria (/farol menu, clique direito)
-- e na lista de AddOns das configurações do jogo.
---------------------------------------------------------------------------

local controlSets = {} -- cada conjunto de controles criado (janela e painel de configurações)
local widgetCount = 0

local function NextName(kind)
    widgetCount = widgetCount + 1
    return "Farol" .. kind .. widgetCount
end

local function IsChecked(button)
    return button:GetChecked() and true or false -- 3.3.5a devolve 1/nil; clientes modernos, true/false
end

local function CreateHeader(parent, y)
    local header = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    header:SetPoint("TOPLEFT", 16, y)
    return header
end

local function CreateCheck(parent, x, y, onClick)
    local check = CreateFrame("CheckButton", NextName("Check"), parent, "UICheckButtonTemplate")
    check:SetSize(24, 24)
    check:SetPoint("TOPLEFT", x, y)
    check.label = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    check.label:SetPoint("LEFT", check, "RIGHT", 4, 0)
    check:SetScript("OnClick", function(self) onClick(IsChecked(self)) end)
    return check
end

local function CreateButton(parent, width, onClick)
    local button = CreateFrame("Button", NextName("Button"), parent, "UIPanelButtonTemplate")
    button:SetSize(width, 22)
    button:SetScript("OnClick", onClick)
    return button
end

-- Menu em abas: Barra (o que é desta barra), Avisos, Ferramentas (as janelas) e Geral (o que vale para todos).
-- Os itens aparecem em grupos; a ordem dos grupos é a mesma de ITEM_ORDER (um teste confere).
Profiles.TABS = { "bar", "warnings", "tools", "general" }
Profiles.TAB_ICONS = { bar = "Interface\\Icons\\INV_Misc_Spyglass_03", warnings = "Interface\\Icons\\INV_Misc_Bell_01",
    tools = "Interface\\Icons\\INV_Misc_Wrench_01", general = "Interface\\Icons\\INV_Misc_Gear_01" } -- abas na Central (3.48)
Profiles.GROUPS = {
    { "grp_perf", { "fps", "ms", "mem" } },
    { "grp_place", { "coords", "zone", "speed", "hearth" } },
    { "grp_gear", { "durab", "bags", "junk", "ammo", "keep" } },
    { "grp_gold", { "gold", "session", "goldh" } },
    { "grp_progress", { "xp", "xph", "rep", "prof", "goals", "farm", "quests", "qdone" } },
    { "grp_time", { "clock", "reset", "tasks", "notes", "playtime", "run", "friends", "guild" } },
}
ns.ITEM_GROUPS = Profiles.GROUPS
Profiles.MENU_W, Profiles.PAGE_H = 660, 494 -- aba Geral com a janela de chat (3.20)

-- Opções de aparência que valem para todos (ficam na aba Geral; também na janela Aparência).
function Profiles.SetGlobalToggle(key, value)
    db[key] = value
    ApplyAppearance()
    if ns.Appearance then ns.Appearance.Refresh() end
    RefreshOptions()
end

-- Seção da aba Geral (3.24): fundo levemente mais claro com borda fina e o título dourado no topo.
-- danger = ações que apagam (fundo avermelhado; o título vem na cor de alerta da paleta).
Profiles.ALERT_ICON = "|TInterface\\DialogFrame\\UI-Dialog-Icon-AlertNew:14:14|t "
function Profiles.Fill(texture, r, g, b, a)
    if texture.SetColorTexture then texture:SetColorTexture(r, g, b, a) else texture:SetTexture(r, g, b, a) end
end
function Profiles.Section(page, top, height, danger)
    local box = page:CreateTexture(nil, "BACKGROUND")
    box:SetPoint("TOPLEFT", 12, top + 4)
    box:SetSize(Profiles.MENU_W - 24, height)
    if danger then Profiles.Fill(box, 1, 0.3, 0.3, 0.08) else Profiles.Fill(box, 1, 1, 1, 0.04) end
    local line = page:CreateTexture(nil, "BORDER") -- filete dourado em cima de cada seção
    line:SetPoint("TOPLEFT", 12, top + 4)
    line:SetSize(Profiles.MENU_W - 24, 1)
    if danger then Profiles.Fill(line, 1, 0.4, 0.4, 0.5) else Profiles.Fill(line, 0.8, 0.65, 0.3, 0.5) end
    local header = page:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    header:SetPoint("TOPLEFT", 20, top - 2)
    header.farolDanger, header.farolTop, header.farolHeight = danger, top, height
    header.farolBox, header.farolLine = box, line -- a Central (3.32) esconde o fundo e o filete
    return header
end

-- Abas com cara de aba (3.24): a aberta fica destacada, com texto branco e um filete dourado embaixo.
function Profiles.MarkTab(button, active)
    if not button.farolMark then
        button.farolMark = button:CreateTexture(nil, "OVERLAY")
        button.farolMark:SetPoint("BOTTOMLEFT", 6, 1)
        button.farolMark:SetPoint("BOTTOMRIGHT", -6, 1)
        button.farolMark:SetHeight(3)
        Profiles.Fill(button.farolMark, 1, 0.82, 0, 1)
    end
    if active then button:LockHighlight(); button.farolMark:Show() else button:UnlockHighlight(); button.farolMark:Hide() end
    if button.SetNormalFontObject then button:SetNormalFontObject(active and "GameFontHighlight" or "GameFontNormal") end
    -- 3.48: na Central as abas usam os botões dela (bronze; a aberta em dourado), nunca o vermelho do jogo
    if button.farolTabSkin and ns.Hub and ns.Hub.Kit then ns.Hub.Kit.Skin(button, active and "primary" or "normal") end
end

function Profiles.SelectTab(set, tab)
    set.tab = tab
    for _, key in ipairs(Profiles.TABS) do
        if key == tab then set.pages[key]:Show() else set.pages[key]:Hide() end
        Profiles.MarkTab(set.tabs[key], key == tab)
    end
    if tab == "warnings" and ns.Warnings and ns.Warnings.RefreshControls then ns.Warnings.RefreshControls() end
end

-- Pacotes prontos (aba Barra): um clique liga um conjunto de itens que combinam; "Básico" volta ao básico.
-- Regra 8: nada liga sozinho, só quando o jogador clica. "Desfazer" volta a barra a como estava antes do pacote.
Profiles.PACKS = {
    { "basic", replace = true, items = { "fps", "ms", "coords", "zone", "hearth", "durab", "gold" } },
    { "leveling", items = { "xp", "xph", "quests", "hearth" } },
    { "farm", items = { "gold", "goldh", "bags", "junk", "farm" } },
    { "dungeon", items = { "durab", "bags", "ammo", "run", "reset" } },
}
Profiles.PACK_WORDS = { basico = "basic", basic = "basic", upando = "leveling", leveling = "leveling", level = "leveling",
    ouro = "farm", farm = "farm", gold = "farm", masmorras = "dungeon", masmorra = "dungeon", dungeon = "dungeon",
    dungeons = "dungeon", desfazer = "undo", undo = "undo" }

function Profiles.ApplyPack(name)
    local pack
    for _, entry in ipairs(Profiles.PACKS) do if entry[1] == name then pack = entry end end
    if not pack then return end
    local before = {}
    for _, key in ipairs(ITEM_ORDER) do before[key] = db.items[key] and true or false end
    Profiles.packBackup = { bar = rawget(db, "activeBar") or 1, items = before, name = name }
    local wanted, changed = {}, 0
    for _, key in ipairs(pack.items) do wanted[key] = true end
    for _, key in ipairs(ITEM_ORDER) do
        local value = wanted[key] or (not pack.replace and before[key]) or false
        if value ~= before[key] then changed = changed + 1 end
        db.items[key] = value
    end
    Profiles.packBackup.changed = changed
    if ns.MyBar then ns.MyBar.removed = nil end -- o Desfazer do rodapé passa a ser o do pacote
    UpdateText(); RefreshOptions()
    if ns.Order then ns.Order.Refresh() end
    Print(string.format(ns.TN(pack.replace and "pk_done_basic" or "pk_done", changed), T("pk_" .. name), changed))
end

function Profiles.UndoPack()
    local backup = Profiles.packBackup
    if not backup then Print(T("pk_nothing")) return end
    Profiles.packBackup = nil
    Profiles.With(backup.bar, function()
        for key, value in pairs(backup.items) do db.items[key] = value end
    end)
    UpdateText(); RefreshOptions()
    if ns.Order then ns.Order.Refresh() end
    Print(T("pk_undone"))
end

function Profiles.PackCommand(rest)
    local word = string.lower(string.match(rest or "", "^%s*(%a*)") or "")
    local action = Profiles.PACK_WORDS[word]
    if action == "undo" then Profiles.UndoPack()
    elseif action then Profiles.ApplyPack(action)
    else Print(T("pk_usage")) end
end

-- ⚙ ao lado dos itens que têm configuração: abre a janela ou a aba certa.
Profiles.GEARS = {
    hearth = "warnings", ammo = "warnings", quests = "warnings",
    goals = function() ns.Goals.ToggleWindow() end, farm = function() ns.Goals.ToggleWindow() end,
    clock = function() ns.Alarm.ToggleWindow() end, tasks = function() ns.Tasks.ToggleWindow() end,
    notes = function() ns.Notes.ToggleWindow() end, keep = function() ns.Keep.ToggleWindow() end,
    run = function() ns.Runs.ToggleWindow() end, qdone = function() ns.Completed.ToggleWindow() end,
}
function Profiles.AddGear(set, page, check, key)
    local gear = CreateFrame("Button", NextName("Gear"), page)
    gear:SetSize(16, 16)
    if gear.SetHitRectInsets then gear:SetHitRectInsets(-4, -4, -4, -4) end -- área de clique 24×24
    gear:SetPoint("LEFT", check.label, "RIGHT", 4, 0)
    gear:SetNormalTexture("Interface\\Icons\\INV_Misc_Gear_01")
    gear:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    gear.key = key
    gear:SetScript("OnClick", function()
        local target = Profiles.GEARS[key]
        if target == "warnings" then
            Profiles.SelectTab(set, "warnings")
            if set.detail and ns.MyWarn then ns.MyWarn.FromBar(key) end -- 3.75
        else target() end
    end)
    gear:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(T("opt_gear"))
        GameTooltip:AddLine(T("gear_" .. key), 1, 1, 1, true)
        GameTooltip:Show()
        Profiles.ShowInfo(set, nil, T("opt_gear") .. ": " .. T("gear_" .. key))
    end)
    gear:SetScript("OnLeave", function() GameTooltip:Hide(); Profiles.ShowInfo(set, nil) end)
    set.gears = set.gears or {}
    set.gears[key] = gear
end

-- Faixa de explicação (aba Barra): o item sob o mouse; sem nada, a dica geral.
function Profiles.ShowInfo(set, key, text)
    if not set.info then return end
    set.infoKey = key
    if text then set.info:SetText(text)
    elseif key then set.info:SetText("|cffffd100" .. T("name_" .. key) .. ":|r " .. T("desc_" .. key))
    else
        local view = set.detail and ns.MyBar and ns.MyBar.view -- 3.74: a dica da tela aberta (Sua barra / Adicionar / todos)
        local hint = view == "mine" and "mb_info" or view == "add" and "mb_info_add" or set.detail and "opt_info_hub"
        set.info:SetText(ns.C.dim .. T(hint or "opt_info_default") .. "|r")
    end
end
ns.ShowBarInfo = Profiles.ShowInfo

-- Cria todos os controles dentro de "parent", começando na altura "top".
local function BuildControls(parent, top)
    local set = { items = {}, langs = {}, groups = {}, tabs = {}, pages = {}, tools = {} }
    local index = #controlSets + 1
    for i, key in ipairs(Profiles.TABS) do
        local button = CreateButton(parent, 120, function() Profiles.SelectTab(set, key) end)
        button:SetPoint("TOPLEFT", 16 + (i - 1) * 124, top)
        set.tabs[key] = button
        local page = CreateFrame("Frame", nil, parent)
        page:SetPoint("TOPLEFT", 0, top - 34)
        page:SetSize(Profiles.MENU_W, Profiles.PAGE_H)
        set.pages[key] = page
    end
    set.tabLine = parent:CreateTexture(nil, "BORDER") -- linha embaixo das abas: as abas "pousam" nela
    set.tabLine:SetPoint("TOPLEFT", 16, top - 25)
    set.tabLine:SetSize(4 * 124 - 4, 2)
    Profiles.Fill(set.tabLine, 0.8, 0.65, 0.3, 0.6)

    -- Aba "Barra": qual barra + mostrar/travar, pacotes prontos, itens em grupos (⚙ = configurar o item),
    -- faixa de explicação do item sob o mouse, Aparência e Ordem desta barra.
    local page = set.pages.bar
    set.barLabel = page:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    set.barLabel:SetPoint("TOPLEFT", 16, -4)
    set.bars = {}
    for n = 1, Profiles.MAX_BARS do
        local button = CreateButton(page, 118, function() Profiles.Select(n) end) -- cabe "Barra 2 (desl.)" (3.31.2: +10)
        button:SetPoint("TOPLEFT", 88 + (n - 1) * 122, 0)
        -- Escolher a barra não muda nada (diferente dos pacotes): a faixa de explicação diz isso.
        button:SetScript("OnEnter", function()
            local off = set.detail and not Profiles.Data(n).shown -- o texto cita "Mostrar esta barra" (só na Central)
            Profiles.ShowInfo(set, nil, T("bar_pick_info") .. (off and (" " .. string.format(T("bar_off_info"), n)) or ""))
        end)
        button:SetScript("OnLeave", function() Profiles.ShowInfo(set, nil) end)
        set.bars[n] = button
    end
    set.hint = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    set.hint:SetPoint("TOPLEFT", 16, -60)
    set.info = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    set.info:SetPoint("TOPLEFT", 16, -408) -- abaixo do 8º item do grupo Progresso
    set.info:SetWidth(Profiles.MENU_W - 40)
    set.info:SetJustifyH("LEFT")
    for g, group in ipairs(Profiles.GROUPS) do
        local col, row = (g - 1) % 3, math.floor((g - 1) / 3)
        local x, y = 16 + col * 210, -78 - row * 130 -- 3.26: Equipamento e bolsas tem 5 itens
        local header = page:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        header:SetPoint("TOPLEFT", x, y)
        set.groups[g] = header
        for i, key in ipairs(group[2]) do
            local check = CreateCheck(page, x, y - 16 - (i - 1) * 22, function(value) SetItemVisible(key, value) end)
            check.label:SetFontObject("GameFontHighlightSmall") -- grade densa de 30 itens: a única lista de opções em letra pequena
            -- Passar o mouse: o que este item mostra (tooltip e faixa de explicação embaixo).
            check:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:AddLine(T("name_" .. key))
                GameTooltip:AddLine(T("desc_" .. key), 1, 1, 1, true)
                GameTooltip:Show()
                Profiles.ShowInfo(set, key)
            end)
            check:SetScript("OnLeave", function() GameTooltip:Hide(); Profiles.ShowInfo(set, nil) end)
            set.items[key] = check
            if Profiles.GEARS[key] then Profiles.AddGear(set, page, check, key) end
        end
    end
    set.shown = CreateCheck(page, 458, -1, SetShown) -- logo depois dos botões Barra 1/2/3 (terminam em 450)
    set.locked = CreateCheck(page, 490, -1, SetLocked)
    -- "Travar" logo depois do fim do texto de "Mostrar" (a fonte do jogo é mais larga que a estimativa).
    set.locked:ClearAllPoints()
    set.locked:SetPoint("LEFT", set.shown.label, "RIGHT", 14, 0)
    -- Pacotes num quadro próprio (fundo escuro): são ações que mudam a barra, não abas.
    set.packBox = page:CreateTexture(nil, "BACKGROUND")
    set.packBox:SetPoint("TOPLEFT", 10, -26)
    set.packBox:SetSize(Profiles.MENU_W - 20, 32)
    if set.packBox.SetColorTexture then set.packBox:SetColorTexture(0, 0, 0, 0.45) else set.packBox:SetTexture(0, 0, 0, 0.45) end
    set.packLabel = page:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    set.packLabel:SetPoint("TOPLEFT", 16, -34)
    set.packs = {}
    for i, pack in ipairs(Profiles.PACKS) do
        local button = CreateButton(page, 100, function() Profiles.ApplyPack(pack[1]) end)
        button:SetPoint("TOPLEFT", 138 + (i - 1) * 104, -30) -- depois de "Aplicar pacote:" (3.31.2: +10, não encosta)
        button.key = pack[1]
        button:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(T("pk_" .. self.key))
            GameTooltip:AddLine(T("pk_desc_" .. self.key), 1, 1, 1, true)
            GameTooltip:Show()
            Profiles.ShowInfo(set, nil, T("pk_" .. self.key) .. ": " .. T("pk_desc_" .. self.key))
        end)
        button:SetScript("OnLeave", function() GameTooltip:Hide(); Profiles.ShowInfo(set, nil) end)
        set.packs[i] = button
    end
    set.packUndo = CreateButton(page, 90, function() Profiles.UndoPack() end)
    set.packUndo:SetPoint("TOPLEFT", 138 + #Profiles.PACKS * 104 + 4, -30)
    set.appearance = CreateButton(page, 200, function() ns.Appearance.ToggleWindow() end)
    set.appearance:SetPoint("TOPLEFT", 16, -442)
    set.order = CreateButton(page, 200, function() ns.Order.ToggleWindow() end)
    set.order:SetPoint("TOPLEFT", 226, -442)

    -- Aba "Geral" (3.24): o que vale para todos, em seções. Tooltip completo e botões rápidos ficam só na
    -- janela Aparência (antes apareciam nos dois lugares). A ordem de criação das caixinhas não mudou.
    page = set.pages.general
    set.langHeader = Profiles.Section(page, 0, 52)
    local x = 20
    for _, entry in ipairs({ { "auto", "Auto" }, { "pt", "Português" }, { "en", "English" } }) do
        local lang, label = entry[1], entry[2]
        local button = CreateButton(page, 100, function() SetLang(lang) end)
        button:SetPoint("TOPLEFT", x, -22)
        button:SetText(label)
        set.langs[lang] = button
        x = x + 106
    end
    set.chatHeader = Profiles.Section(page, -58, 96)
    set.barHeader = Profiles.Section(page, -160, 98)
    set.accessHeader = Profiles.Section(page, -264, 74)
    set.serverTime = CreateCheck(page, 20, -180, SetServerTime)
    set.summary = CreateCheck(page, 20, -104, SetSummary)
    set.goldTotal = CreateCheck(page, 20, -204, SetGoldTotal)
    set.minimap = CreateCheck(page, 20, -284, function(value) ns.MinimapButton.SetShown(value) end)
    set.minimapLock = CreateCheck(page, 330, -284, function(value) ns.MinimapButton.SetLocked(value) end)
    set.colorblind = CreateCheck(page, 20, -308, function(value) Profiles.SetColorblind(value) end)
    set.sources = CreateCheck(page, 20, -128, function(value) ns.Sources.SetEnabled(value) end)
    set.hub = CreateCheck(page, 330, -180, function(value) Profiles.HubCheck(set, value) end) -- 3.27: estilo detalhado
    set.chatLabel = page:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    set.chatLabel:SetPoint("TOPLEFT", 24, -82)
    set.chat = ns.CreateDropdown(page, "FarolChatWindow" .. index, 240, function() return Profiles.ChatItems() end)
    set.chat:SetPoint("TOPLEFT", 200, -78)
    set.appearanceAll = CreateButton(page, 140, function() ns.Appearance.ToggleWindow() end)
    set.appearanceAll:SetPoint("TOPLEFT", 22, -232)
    set.appearanceHint = ns.Dim(page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    set.appearanceHint:SetPoint("LEFT", set.appearanceAll, "RIGHT", 10, 0)
    set.appearanceHint:SetWidth(Profiles.MENU_W - 210)
    set.appearanceHint:SetJustifyH("LEFT")
    -- Perfis (avançado): as mesmas barras em todos os personagens ou só neste, e "Copiar de...".
    set.profileHeader = Profiles.Section(page, -344, 54)
    set.profileLabel = page:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    set.profileLabel:SetPoint("TOPLEFT", 24, -370)
    set.profile = ns.CreateDropdown(page, "FarolProfile" .. index, 170, function()
        return {
            { text = T("pfl_account_all"), checked = Profiles.mode ~= "char", onClick = function() Profiles.SetMode("account") end },
            { text = T("pfl_char_only"), checked = Profiles.mode == "char", onClick = function() Profiles.SetMode("char") end },
        }
    end)
    set.profile:SetPoint("TOPLEFT", 94, -366)
    set.copy = ns.CreateDropdown(page, "FarolProfileCopy" .. index, 130, function()
        local items = {}
        for _, source in ipairs(Profiles.Sources()) do
            items[#items + 1] = { text = Profiles.SourceLabel(source), onClick = function() Profiles.CopyFrom(source) end }
        end
        if #items == 0 then items[1] = { text = T("pfl_none"), r = .6, g = .6, b = .6, onClick = function() end } end
        return items
    end)
    set.copy:SetPoint("TOPLEFT", 274, -366)
    -- 3.67: Copiar configurações (exportar/importar num código; janela do Share.lua)
    set.share = CreateButton(page, 180, function() if ns.Share then ns.Share.Toggle() end end)
    set.share:SetPoint("TOPLEFT", 452, -366)
    -- Restaurar e apagar: separado do resto, com fundo avermelhado; "Esquecer" é a ação de perigo.
    set.restoreHeader = Profiles.Section(page, -404, 84, true)
    set.reset = CreateButton(page, 170, function() ResetPosition() end)
    set.reset:SetPoint("TOPLEFT", 22, -428)
    set.sessionReset = CreateButton(page, 170, function()
        ResetSession()
        UpdateText()
        Print(T("session_reset"))
    end)
    set.sessionReset:SetPoint("TOPLEFT", 198, -428)
    -- "Esquecer personagens": pede um segundo clique (em até 5 s) para confirmar.
    set.forget = CreateButton(page, 200, nil)
    set.forget:SetScript("OnClick", function(self)
        local now = GetTime()
        if self.confirmAt and now - self.confirmAt <= 5 then
            self.confirmAt = nil
            ForgetCharacters(nil)
            UpdateText()
        else
            self.confirmAt = now
            self:SetText(ns.C.bad .. T("opt_forget_confirm") .. "|r")
            return
        end
        RefreshOptions()
    end)
    set.forget:SetPoint("TOPLEFT", 420, -428)
    set.forgetHint = ns.Dim(page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    set.forgetHint:SetPoint("TOPLEFT", 24, -458)

    -- Aba "Avisos": os controles do módulo de avisos (os do menu do Farol têm os nomes "FarolWarn...").
    if ns.Warnings and ns.Warnings.BuildControls then
        set.warnings = ns.Warnings.BuildControls(set.pages.warnings,
            index == 1 and "FarolPanelWarn" or (index == 2 and "FarolWarn" or "FarolHubWarn")) -- 3º conjunto: Central (3.32)
    end

    ns.SetLang = SetLang -- Central do Farol (3.27)
    function ns.SummaryNow()
        pcall(SampleXP); pcall(SampleRep)
        local ok, s = pcall(BuildSummary)
        if ok then PrintSummary(s, false) end
    end
    -- Aba "Ferramentas": um botão para cada janela, com o que ela faz.
    page = set.pages.tools
    local tools = {
        { "alarms", function() ns.Alarm.ToggleWindow() end },
        { "tasks", function() ns.Tasks.ToggleWindow() end },
        { "notes", function() ns.Notes.ToggleWindow() end },
        { "goals", function() ns.Goals.ToggleWindow() end },
        { "runs", function() ns.Runs.ToggleWindow() end },
        { "qdone", function() ns.Completed.ToggleWindow() end },
        { "loot", function() ns.Loot.ToggleWindow() end },
        { "history", function() ns.Warnings.ToggleHistory() end },
        { "summary", function() ns.SummaryNow() end },
        { "keep", function() ns.Keep.ToggleWindow() end }, -- 3.26 (no fim: os testes contam os botões por posição)
        { "combat", function() ns.Combat.ToggleWindow() end }, -- 3.35
        { "timeline", function() ns.Timeline.ToggleWindow() end }, -- 3.38
        { "where", function() ns.Where.ToggleWindow() end }, -- 3.39
        { "rep", function() ns.Reputation.ToggleWindow() end }, -- 3.41
        { "mail", function() ns.Mail.ToggleWindow() end }, -- 3.42
        { "recipes", function() ns.Recipes.ToggleWindow() end }, -- 3.43
    }
    for i, entry in ipairs(tools) do
        local button = CreateButton(page, 170, entry[2])
        button:SetPoint("TOPLEFT", 16, -(i - 1) * 32) -- 16 ferramentas (3.43): 32 px cada para caber
        button.desc = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        button.desc:SetPoint("LEFT", button, "RIGHT", 14, 0)
        button.key = entry[1]
        set.tools[i] = button
    end
    -- 3.40: Busca na Central (aba Geral, ao lado do estilo detalhado). Criada por último: os testes contam as
    -- caixinhas por posição.
    set.hubSearch = CreateCheck(set.pages.general, 330, -104, function(value) ns.Search.SetEnabled(value) end)
    set.barClick = CreateCheck(set.pages.general, 352, -204, function(value) ns.BarClick.SetEnabled(value) end) -- 3.76

    Profiles.SelectTab(set, "bar")
    controlSets[#controlSets + 1] = set
    return set, top - 34 - Profiles.PAGE_H
end

RefreshOptions = function()
    if not db then return end
    for _, set in ipairs(controlSets) do
        for _, key in ipairs(Profiles.TABS) do set.tabs[key]:SetText(T("tab_" .. key)) end
        local on, total = ItemCounts()
        local backup = Profiles.packBackup
        if backup and backup.name then -- logo depois de um pacote (até mexer num item): o que mudou e como voltar
            set.hint:SetText(ns.C.good .. string.format(ns.TN("pk_applied", backup.changed or 0), T("pk_" .. backup.name), backup.bar, backup.changed or 0) .. "|r")
        else
            set.hint:SetText(string.format(T("opt_hint_count"), on, total))
        end
        set.barLabel:SetText(T("opt_bar"))
        set.profileLabel:SetText(T("opt_profile"))
        set.profile:SetText(Profiles.mode == "char" and T("pfl_char_short") or T("pfl_account"))
        set.copy:SetText(T("opt_copy"))
        for n, button in ipairs(set.bars) do
            button:SetText(string.format(T("bar_n"), n) .. (Profiles.Data(n).shown and "" or " " .. T("bar_off_short")))
            -- A barra escolhida: destacada e com texto branco (as outras, douradas como os botões comuns).
            local active = n == rawget(db, "activeBar")
            if active then button:LockHighlight() else button:UnlockHighlight() end
            if button.SetNormalFontObject then button:SetNormalFontObject(active and "GameFontHighlight" or "GameFontNormal") end
        end
        for g, header in ipairs(set.groups) do header:SetText(T(Profiles.GROUPS[g][1])) end
        set.langHeader:SetText(T("opt_lang"))
        set.chatHeader:SetText(T("opt_sec_chat"))
        set.barHeader:SetText(T("opt_sec_bar"))
        set.accessHeader:SetText(T("opt_sec_access"))
        set.restoreHeader:SetText(ns.C.bad .. T("opt_restore") .. "|r")
        set.profileHeader:SetText(T("opt_profiles_header"))
        set.packLabel:SetText(T("pk_label"))
        for _, button in ipairs(set.packs) do button:SetText(T("pk_" .. button.key)) end
        set.packUndo:SetText(T("pk_undo"))
        -- "Desfazer" só aparece quando há o que desfazer.
        if Profiles.packBackup then set.packUndo:Enable(); set.packUndo:Show() else set.packUndo:Disable(); set.packUndo:Hide() end
        Profiles.ShowInfo(set, set.infoKey)
        for key, check in pairs(set.items) do
            check.label:SetText(T("name_" .. key))
            check:SetChecked(db.items[key])
        end
        set.shown.label:SetText(T("opt_shown"))
        set.shown:SetChecked(db.shown)
        set.locked.label:SetText(T("opt_locked"))
        set.locked:SetChecked(db.locked)
        set.serverTime.label:SetText(T("opt_servertime"))
        set.serverTime:SetChecked(db.serverTime)
        set.summary.label:SetText(T("opt_summary"))
        set.summary:SetChecked(db.summary)
        set.goldTotal.label:SetText(T("opt_goldtotal"))
        set.goldTotal:SetChecked(db.goldTotal)
        set.minimap.label:SetText(T("opt_minimap"))
        set.minimap:SetChecked(db.minimap and db.minimap.show or false)
        set.minimapLock.label:SetText(T("opt_minimap_lock"))
        set.minimapLock:SetChecked(db.minimap and db.minimap.locked or false)
        set.colorblind.label:SetText(T("opt_colorblind"))
        set.colorblind:SetChecked(db.colorblind)
        set.sources.label:SetText(T("opt_sources"))
        set.hub.label:SetText(Profiles.HubAsking(set) and (ns.C.warn .. T("opt_hub_ask") .. "|r") or T("opt_hub"))
        set.hub:SetChecked(db.hub)
        set.hubSearch.label:SetText(T("opt_hubsearch"))
        set.hubSearch:SetChecked(db.hubSearch)
        set.barClick.label:SetText(T("opt_barclick"))
        set.barClick:SetChecked(db.barClick)
        set.sources:SetChecked(db.sources)
        set.chatLabel:SetText(T("opt_chat"))
        set.chat:SetText(Profiles.ChatLabel())
        set.forget.confirmAt = nil
        set.forget:SetText(Profiles.ALERT_ICON .. ns.C.bad .. T("opt_forget") .. "|r")
        set.forgetHint:SetText(T("opt_forget_hint"))
        set.appearanceAll:SetText(T("opt_app_more"))
        set.appearanceHint:SetText(T("opt_app_hint"))
        for lang, button in pairs(set.langs) do
            if lang == db.lang then button:LockHighlight() else button:UnlockHighlight() end
        end
        set.reset:SetText(T("opt_reset"))
        set.sessionReset:SetText(T("opt_session_reset"))
        set.share:SetText(T("cp_button"))
        set.appearance:SetText(T("opt_appearance"))
        set.order:SetText(T("opt_order"))
        for _, button in ipairs(set.tools) do
            button:SetText(T("tool_" .. button.key))
            button.desc:SetText(T("tool_" .. button.key .. "_desc"))
        end
        if set.detail and Profiles.DetailLayout then Profiles.DetailLayout(set) end
    end
    if ns.Warnings and ns.Warnings.RefreshControls then ns.Warnings.RefreshControls() end
end

-- Central do Farol (3.32): o menu em cartões. É um 3º conjunto de controles (feito só quando a aba Configurações
-- da Central abre pela 1ª vez), arrumado aqui; o menu de sempre e o painel do jogo ficam como estão.
function Profiles.DetailLayout(set)
    local Kit = ns.Hub and ns.Hub.Kit
    if not Kit then return end
    local function Put(region, x, y) region:ClearAllPoints(); region:SetPoint("TOPLEFT", x, y) end
    local function HideSection(header)
        header:Hide()
        if header.farolBox then header.farolBox:Hide() end
        if header.farolLine then header.farolLine:Hide() end
    end
    local function Card(page, key, x, y, w, h, title, sub)
        local panel = Kit.Panel(page, key, x, y, w, h)
        panel.title:SetText(title or ""); panel.sub:SetText(sub or "")
        return panel
    end
    -- 3.57: na Central moderna a janela ganha a área inteira (W x H); os cartões vão para mais colunas e o rodapé desce
    -- até o fim. No tamanho de sempre (770 x 560) tudo fica exatamente onde estava.
    local W, H = 770, 560
    local window = set.pages.bar.GetParent and set.pages.bar:GetParent()
    if window and Kit.Area then W, H = Kit.Area(window, 770, 560) end
    W, H = math.floor(W), math.floor(H)
    local dx, footY = W - 770, -(H - 50 - 58)
    set.wideW, set.wideH, set.footY = W, H - 50, footY
    for _, key in ipairs(Profiles.TABS) do set.pages[key]:SetSize(W, H - 50) end
    -- Barra
    local page = set.pages.bar
    -- 3.48 (aprovado pelo dono): abas com ícone nos botões da Central, "Qual barra você está editando?", "Começo
    -- rápido" com o que cada pacote liga, "N de M ligados" em cada cartão, uma dica só e botões no tom da Central.
    -- Tudo só neste conjunto (set.detail): o menu de sempre e o painel do jogo ficam como estão.
    local skin = Kit.Skin
    for i, key in ipairs(Profiles.TABS) do
        local tab = set.tabs[key]
        tab.farolTabSkin = true
        tab:SetWidth(184); tab:ClearAllPoints(); tab:SetPoint("TOPLEFT", 8 + (i - 1) * 190, -6)
        tab:SetText("|T" .. Profiles.TAB_ICONS[key] .. ":14:14:0:0|t " .. T(key == "bar" and "tab_bar_hub" or "tab_" .. key))
        Profiles.MarkTab(tab, key == set.tab)
    end
    set.tabLine:Hide()
    Card(page, "barcard", 8, -2, 344, 84, T("opt_card_bar"), T("opt_card_bar_sub")).title:SetFontObject("GameFontNormal")
    set.barLabel:Hide()
    for n, button in ipairs(set.bars) do
        local shown = Profiles.Data(n).shown
        button:SetWidth(106); Put(button, 18 + (n - 1) * 108, -28)
        -- desligada = texto apagado (a palavra não cabe no botão); passar o mouse explica (bar_off_info)
        button:SetText(shown and string.format(T("bar_n"), n) or (ns.C.dim .. string.format(T("bar_n"), n) .. "|r"))
        skin(button, n == rawget(db, "activeBar") and "primary" or "normal")
    end
    Put(set.shown, 18, -54)
    set.locked:ClearAllPoints(); set.locked:SetPoint("LEFT", set.shown.label, "RIGHT", 10, 0)
    set.shown.label:SetText(T("opt_shown_hub")); set.locked.label:SetText(T("opt_locked_hub"))
    Card(page, "packcard", 360, -2, W - 368, 84, T("pk_card"), T("pk_card_sub")).title:SetFontObject("GameFontNormal")
    set.packBox:Hide(); set.packLabel:Hide()
    set.packDesc = set.packDesc or {}
    local packW = math.min(180, math.floor((W - 368 - 42) / 4))
    for i, button in ipairs(set.packs) do
        local x = 372 + (i - 1) * (packW + 6)
        button:SetWidth(packW); Put(button, x, -28); skin(button, "normal")
        local desc = set.packDesc[i]
        if not desc then
            desc = ns.Dim(page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
            desc:SetJustifyH("LEFT"); desc:SetJustifyV("TOP")
            set.packDesc[i] = desc
        end
        desc:SetWidth(packW); Put(desc, x + 1, -53)
        desc:SetText(T("pk_short_" .. button.key))
    end
    -- Grupos: quantas colunas couberem (3 a 6), sem passar do rodapé; cada linha tem a altura do maior cartão
    local cols, rowY, rowH = Profiles.BarGrid(W, footY)
    local gw = math.floor((W - 16 - (cols - 1) * 8) / cols)
    for g, group in ipairs(Profiles.GROUPS) do
        local col, row = (g - 1) % cols, math.floor((g - 1) / cols)
        local x, y, h = 8 + col * (gw + 8), rowY[row + 1], rowH[row + 1]
        local on = 0
        for _, key in ipairs(group[2]) do if db.items[key] then on = on + 1 end end
        local count = string.format(T("opt_card_on"), on, #group[2])
        local card = Card(page, "grp" .. g, x, y, gw, h, T(group[1]), count)
        card.title:SetFontObject("GameFontNormal")
        -- "2 de 5 ligados"; se não couber ao lado do título ("Equipamento e bolsas"), só "2 de 5" (medido sem a cor)
        local tw, sw = tonumber(card.title:GetStringWidth()) or 0, tonumber(card.sub:GetStringWidth()) or 0
        -- (3.57: o cartão pode ser mais largo; a conta guarda a folga de 15% da fonte do jogo, igual à de 246 px)
        if not ((tw + sw) * 1.15 + 8 <= gw - 24) then count = string.format(T("warn_card_count"), on, #group[2]) end
        card.sub:SetText(on == #group[2] and ("|cffffd100" .. count .. "|r") or count) -- dourado quando todos
        set.groups[g]:Hide()
        for i, key in ipairs(group[2]) do
            Put(set.items[key], x + 8, y - 26 - (i - 1) * 22)
            local gear = set.gears and set.gears[key]
            if gear then -- "⚙ configurar" escrito, quando cabe no cartão (senão só a engrenagem, com o tooltip)
                if not gear.word then
                    gear.word = page:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    gear.word:SetPoint("LEFT", gear, "RIGHT", 2, 0)
                end
                gear.word:SetText(T("opt_gear_word"))
                local lw = tonumber(set.items[key].label:GetStringWidth()) or 999
                local ww = tonumber(gear.word:GetStringWidth()) or 999
                local fits = lw == lw and ww == ww and lw + ww <= gw - 70
                if fits then gear.word:Show() else gear.word:Hide() end
                if gear.SetHitRectInsets then gear:SetHitRectInsets(-4, fits and -(ww + 6) or -4, -4, -4) end
            end
        end
    end
    -- Rodapé: "N de M itens na barra" + barrinha, Desfazer (depois de um pacote), Aparência e Ordem; embaixo, a dica
    -- (ou o que o item sob o mouse mostra).
    Card(page, "foot", 8, footY, W - 16, 56)
    local on, total = ItemCounts()
    local packMsg = Profiles.packBackup and Profiles.packBackup.name
    if not packMsg then set.hint:SetText(string.format(T("opt_count_hub"), on, total)) end
    Put(set.hint, 20, footY - 10); set.hint:SetWidth(packMsg and 380 or 200); set.hint:SetJustifyH("LEFT")
    local countBar = Kit.Bar(page, "count")
    local hw = tonumber(set.hint:GetStringWidth()) or 200
    if hw ~= hw or hw > 200 then hw = 200 end
    Kit.SetBar(countBar, 30 + hw, footY - 15, 120, total > 0 and on / total or 0, not packMsg)
    set.packUndo:SetWidth(92); Put(set.packUndo, 412 + dx, footY - 5); skin(set.packUndo, "normal")
    set.appearance:SetWidth(120); Put(set.appearance, 510 + dx, footY - 5); skin(set.appearance, "normal")
    set.order:SetWidth(120); Put(set.order, 636 + dx, footY - 5); skin(set.order, "normal")
    Put(set.info, 20, footY - 32); set.info:SetWidth(W - 40)
    Profiles.ShowInfo(set, set.infoKey)
    -- 3.74 (aprovado pelo dono, para todos): a aba abre na lista "Na sua barra" (MyBar.lua); as caixinhas acima ficam
    -- em "Ver todos os itens".
    if ns.MyBar then ns.MyBar.Layout(set, page, W, footY, Card, Put, skin) end
    -- Ferramentas (3.50, aprovado pelo dono): os grupos da lateral da Central, cada ferramenta com o ícone, o nome e o
    -- estado de agora (o mesmo do cabeçalho da seção); funções desligadas ficam apagadas e abrem a tela com o "Ligar".
    -- Os botões de sempre (set.tools) ficam escondidos; "Resumo agora" está no cartão Atalhos da aba Geral.
    page = set.pages.tools
    for _, button in ipairs(set.tools) do button:Hide(); button.desc:Hide() end
    Profiles.DetailTools(set, page, Card, Put)
    -- Geral: 2 colunas de cartões; "Restaurar e apagar" num cartão avermelhado à parte
    page = set.pages.general
    for _, header in ipairs({ set.langHeader, set.chatHeader, set.barHeader, set.accessHeader, set.profileHeader, set.restoreHeader }) do
        HideSection(header)
    end
    Profiles.DetailGeneral(set, page, Card, Put, skin)
    -- Avisos (Warnings.lua)
    if set.warnings and ns.Warnings and ns.Warnings.DetailSet then
        set.warnings.detail = true
        set.warnings.wideW, set.warnings.footY = W, footY
        ns.Warnings.DetailSet(set.warnings)
    end
end

-- 3.57: grade dos grupos de itens da aba Barra na Central moderna. Tenta de 6 colunas para baixo (no mínimo 3, a de
-- sempre) e fica com a maior que não passa do rodapé. Devolve colunas, o topo e a altura de cada linha.
function Profiles.BarGrid(W, footY)
    local groups = Profiles.GROUPS
    local most = math.max(3, math.min(6, math.floor(((tonumber(W) or 770) - 8) / 254)))
    for cols = most, 3, -1 do
        local ys, hs, y = {}, {}, -94
        for row = 1, math.ceil(#groups / cols) do
            local n = 0
            for g = (row - 1) * cols + 1, math.min(#groups, row * cols) do n = math.max(n, #groups[g][2]) end
            ys[row], hs[row] = y, n <= 5 and 140 or 206
            y = y - hs[row] - 6
        end
        if cols == 3 or y + 6 >= (tonumber(footY) or -452) + 6 then return cols, ys, hs end
    end
end

-- Aba Geral da Central (3.51, aprovado pelo dono): um assunto por cartão, perfil em dois botões que dizem o que
-- muda, o que o "Auto" escolheu, uma linha do que cada botão de "Restaurar e apagar" faz e a dica do rodapé.
-- As opções são as mesmas (mesmas funções); o menu de sempre e o painel do jogo não mudam.
Profiles.GEN_DESC = { "hub", "hubSearch", "hubAllNav", "summary", "sources", "chat", "summaryNow", "minimap", "minimapLock",
    "colorblind", "serverTime", "goldTotal", "barClick", "appearanceAll", "pflAccount", "pflChar", "copy", "reset", "sessionReset",
    "forget", "share" }

function Profiles.DetailGeneral(set, page, Card0, Put0, skin)
    -- 3.57: na Central moderna larga, "Barra e relógio" e "Restaurar e apagar" vão para a 3ª (e a 4ª) coluna.
    -- Os lugares abaixo são os do tamanho de sempre; o deslocamento (ox, oy) de cada cartão move o cartão inteiro.
    local W, footY = set.wideW or 770, set.footY or -452
    local ox, oy = 0, 0
    local function Card(p, key, x, y, ...) return Card0(p, key, x + ox, y + oy, ...) end
    local function Put(region, x, y) Put0(region, x + ox, y + oy) end
    -- Esquerda: Central do Farol, Mensagens no chat (com o "Resumo agora"), Minimapa e acessibilidade
    Card(page, "ghub", 8, -2, 372, 78, T("gen_card_hub"), T("gen_card_hub_sub"))
    Put(set.hub, 18, -28); Put(set.hubSearch, 18, -52)
    -- 3.69: "Lateral completa" (só na Central: as janelas soltas não têm lateral); criada aqui, fora da contagem
    if not set.hubAllNav then set.hubAllNav = CreateCheck(page, 0, 0, function(value) ns.Hub.SetAllNav(value) end) end
    Put(set.hubAllNav, 200, -52)
    set.hubAllNav.label:SetText(T("opt_hub_allnav")); set.hubAllNav:SetChecked(db.hubAllNav == true)
    if not set.summaryNow then
        set.summaryNow = CreateButton(page, 150, function() if ns.SummaryNow then ns.SummaryNow() end end)
        set.summaryHint = ns.Dim(page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
        set.summaryHint:SetJustifyH("LEFT")
    end
    Card(page, "chat", 8, -88, 372, 172, T("gen_card_chat"))
    Put(set.chatLabel, 20, -114); Put(set.chat, 20, -132)
    Put(set.summary, 18, -160); Put(set.sources, 18, -184)
    set.sources.label:SetWidth(320); set.sources.label:SetJustifyH("LEFT")
    set.summaryNow:SetText(T("hub_summary")); set.summaryNow:SetWidth(140); Put(set.summaryNow, 20, -218)
    set.summaryHint:SetText(T("opt_summary_now_hint")); set.summaryHint:SetWidth(196); Put(set.summaryHint, 170, -220)
    Card(page, "access", 8, -268, 372, 102, T("opt_sec_access"))
    Put(set.minimap, 18, -294); Put(set.minimapLock, 18, -318); Put(set.colorblind, 18, -342)
    set.colorblind.label:SetWidth(320); set.colorblind.label:SetJustifyH("LEFT")
    -- 3.67: Copiar configurações (exportar/importar num código)
    if not set.shareHint then
        set.shareHint = ns.Dim(page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
        set.shareHint:SetJustifyH("LEFT")
    end
    Card(page, "share", 8, -378, 372, 66, T("cp_card"))
    set.share:SetText(T("cp_button")); set.share:SetWidth(180); Put(set.share, 20, -404)
    set.shareHint:SetText(T("cp_card_hint")); set.shareHint:SetWidth(166); Put(set.shareHint, 206, -408)
    -- Direita: Idioma (o que o Auto escolheu), Perfil, Barra e relógio, Restaurar e apagar
    local lang = CurrentLang() == "pt" and "Português" or "English"
    Card(page, "lang", 390, -2, 372, 60, T("opt_lang"), string.format(T("gen_lang_auto"), lang))
    local x = 402
    for _, code in ipairs({ "auto", "pt", "en" }) do
        Put(set.langs[code], x, -28); x = x + 106
        skin(set.langs[code], code == db.lang and "primary" or "normal")
    end
    set.profileLabel:Hide(); set.profile:Hide()
    if not set.pflAccount then
        set.pflAccount = CreateButton(page, 100, function() Profiles.SetMode("account"); RefreshOptions() end)
        set.pflChar = CreateButton(page, 130, function() Profiles.SetMode("char"); RefreshOptions() end)
        set.pflStatus = ns.Dim(page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
        set.pflStatus:SetJustifyH("LEFT")
    end
    Card(page, "profiles", 390, -70, 372, 94, T("gen_card_profile"), T("gen_card_profile_sub"))
    local char = Profiles.mode == "char"
    set.pflAccount:SetText(T("pfl_account")); Put(set.pflAccount, 402, -96); skin(set.pflAccount, char and "normal" or "primary")
    set.pflChar:SetText(T("pfl_char_short")); Put(set.pflChar, 506, -96); skin(set.pflChar, char and "primary" or "normal")
    set.pflStatus:SetText(T(char and "gen_pfl_char" or "gen_pfl_account")); set.pflStatus:SetWidth(204)
    Put(set.pflStatus, 404, -126)
    Put(set.copy, 618, -122)
    if W >= 1152 then ox, oy = 382, 170 end -- 3ª coluna, no alto
    Card(page, "barclock", 390, -172, 372, 132, T("opt_sec_bar"))
    Put(set.serverTime, 400, -198); Put(set.goldTotal, 400, -222); Put(set.barClick, 400, -246)
    set.appearanceAll:SetWidth(140); Put(set.appearanceAll, 402, -276)
    set.appearanceHint:SetText(T("gen_app_hub")); set.appearanceHint:SetWidth(196)
    if W >= 1534 then ox, oy = 764, 310 elseif W >= 1152 then ox, oy = 382, 172 end -- 4ª coluna ou embaixo da 3ª
    local restore = Card(page, "restore", 390, -312, 372, 128, Profiles.ALERT_ICON .. ns.C.bad .. T("opt_restore") .. "|r",
        T("gen_restore_sub"))
    Profiles.Fill(restore.bg, 0.2, 0.05, 0.05, 0.95)
    for _, edge in ipairs({ restore.top, restore.bottom, restore.left, restore.right }) do Profiles.Fill(edge, 0.75, 0.25, 0.25, 1) end
    if not set.genDesc then
        set.genDesc = {}
        for i, key in ipairs({ "reset", "sessionReset", "forget" }) do
            local fs = ns.Dim(page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
            fs:SetJustifyH("LEFT"); set.genDesc[key] = fs
        end
    end
    for i, key in ipairs({ "reset", "sessionReset", "forget" }) do
        local y = -338 - (i - 1) * 32
        set[key]:SetWidth(172); Put(set[key], 402, y)
        set.genDesc[key]:SetText(T("gen_line_" .. key)); set.genDesc[key]:SetWidth(168); Put(set.genDesc[key], 582, y - 2)
    end
    set.forgetHint:Hide()
    for _, button in ipairs({ set.appearanceAll, set.summaryNow, set.reset, set.sessionReset, set.share }) do skin(button, "normal") end
    -- "Esquecer" é a única ação de perigo: vermelho com o ⚠ da pele (o texto vai sem o ícone e sem cor própria)
    if not set.forget.confirmAt then set.forget:SetText(T("opt_forget")) end
    skin(set.forget, "danger")
    -- Rodapé: a dica e, embaixo, o que faz a opção sob o mouse
    if not set.genHint then
        set.genHint = page:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        set.genInfo = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        set.genHint:SetJustifyH("LEFT"); set.genInfo:SetJustifyH("LEFT")
        for _, key in ipairs(Profiles.GEN_DESC) do
            local control = set[key]
            if control and control.HookScript then
                control:HookScript("OnEnter", function() set.genInfo:SetText(T("gen_desc_" .. key)) end)
                control:HookScript("OnLeave", function() set.genInfo:SetText(ns.C.dim .. T("gen_info_hub") .. "|r") end)
            end
        end
    end
    ox, oy = 0, 0
    Card(page, "gfoot", 8, footY, W - 16, 56)
    set.genHint:SetText(T("gen_hint_hub")); Put(set.genHint, 20, footY - 10); set.genHint:SetWidth(W - 40)
    set.genInfo:SetText(ns.C.dim .. T("gen_info_hub") .. "|r"); Put(set.genInfo, 20, footY - 32); set.genInfo:SetWidth(W - 40)
end

-- Aba Ferramentas da Central (3.50): uma linha clicável por seção, nos grupos de Hub.NAV_GROUPS.
Profiles.TOOL_DESC = { alarms = "alarms", tasks = "tasks", notes = "notes", goals = "goals", runs = "runs",
    quests = "qdone", loot = "loot", warnings = "history", keep = "keep", combat = "combat", timeline = "timeline",
    where = "where", reps = "rep", mail = "mail", recipes = "recipes" }
Profiles.TOOL_SUB = { hub_grp_chars = "tools_sub_chars", hub_grp_progress = "tools_sub_progress",
    hub_grp_items = "tools_sub_items", hub_grp_day = "tools_sub_day" }

function Profiles.ToolDesc(key)
    local tool = Profiles.TOOL_DESC[key]
    return T(tool and ("tool_" .. tool .. "_desc") or ("tool_hub_" .. key .. "_desc"))
end

function Profiles.ToolRow(set, page, key)
    set.toolRows = set.toolRows or {}
    local row = set.toolRows[key]
    if row then return row end
    row = CreateFrame("Button", nil, page)
    row:SetSize(352, 34)
    row.bg = row:CreateTexture(nil, "BACKGROUND"); row.bg:SetAllPoints(); Profiles.Fill(row.bg, 0.15, 0.12, 0.07, 0.95)
    row.edges = {}
    for i = 1, 4 do row.edges[i] = row:CreateTexture(nil, "BORDER"); Profiles.Fill(row.edges[i], 0.43, 0.36, 0.18, 1) end
    row.edges[1]:SetPoint("TOPLEFT"); row.edges[1]:SetPoint("TOPRIGHT"); row.edges[1]:SetHeight(1)
    row.edges[2]:SetPoint("BOTTOMLEFT"); row.edges[2]:SetPoint("BOTTOMRIGHT"); row.edges[2]:SetHeight(1)
    row.edges[3]:SetPoint("TOPLEFT"); row.edges[3]:SetPoint("BOTTOMLEFT"); row.edges[3]:SetWidth(1)
    row.edges[4]:SetPoint("TOPRIGHT"); row.edges[4]:SetPoint("BOTTOMRIGHT"); row.edges[4]:SetWidth(1)
    row.glow = row:CreateTexture(nil, "HIGHLIGHT"); row.glow:SetAllPoints(); Profiles.Fill(row.glow, 1, 0.82, 0.2, 0.12)
    row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(22, 22); row.icon:SetPoint("LEFT", 7, 0)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.name:SetPoint("TOPLEFT", 37, -3); row.name:SetJustifyH("LEFT")
    row.state = ns.Dim(row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    row.state:SetPoint("TOPLEFT", 37, -19); row.state:SetWidth(306); row.state:SetJustifyH("LEFT")
    row.key = key
    row:SetScript("OnClick", function() if ns.Hub and ns.Hub.Select then pcall(ns.Hub.Select, key) end end)
    row:SetScript("OnEnter", function()
        if set.toolInfo then set.toolInfo:SetText(row.name:GetText() .. ": " .. Profiles.ToolDesc(key)) end
    end)
    row:SetScript("OnLeave", function()
        if set.toolInfo then set.toolInfo:SetText(ns.C.dim .. T("tools_info_hub") .. "|r") end
    end)
    set.toolRows[key] = row
    return row
end

function Profiles.DetailTools(set, page, Card, Put)
    local Hub = ns.Hub
    if not (Hub and Hub.NAV_GROUPS and Hub.SECTIONS) then return end
    local icons = {}
    for _, section in ipairs(Hub.SECTIONS) do icons[section.key] = section.icon end
    local W, footY = set.wideW or 770, set.footY or -452
    -- 3.65: altura de cada grupo pelas linhas dele (36 px cada); o de baixo fica logo abaixo do de cima da mesma coluna
    local heights, slots = {}, 0
    for _, group in ipairs(Hub.NAV_GROUPS) do
        if group[1] then slots = slots + 1; heights[slots] = math.max(180, 32 + #group[2] * 36) end
    end
    local slot = 0
    for _, group in ipairs(Hub.NAV_GROUPS) do
        if group[1] then
            slot = slot + 1
            local x = slot % 2 == 1 and 8 or 390
            local y = slot <= 2 and -2 or (-2 - heights[slot - 2] - 8)
            -- 3.57: Central moderna larga = os 4 grupos lado a lado (ou 3 + 1 embaixo)
            if W >= 1534 then x, y = 8 + (slot - 1) * 382, -2 elseif W >= 1152 and slot == 3 then x, y = 772, -2 end
            Card(page, "tgrp" .. slot, x, y, 372, heights[slot], T(group[1]), T(Profiles.TOOL_SUB[group[1]] or ""))
            for i, key in ipairs(group[2]) do
                local row = Profiles.ToolRow(set, page, key)
                Put(row, x + 10, y - 30 - (i - 1) * 36)
                row.icon:SetTexture(icons[key])
                local off = Hub.IsOff and Hub.IsOff(key) or false
                row.farolOff = off
                if row.icon.SetDesaturated then pcall(row.icon.SetDesaturated, row.icon, off) end
                row.icon:SetAlpha(off and 0.55 or 1)
                row.name:SetText(key == "warnings" and T("tool_hub_warnings") or T("hub_" .. key))
                if off then row.name:SetTextColor(0.62, 0.6, 0.56) else row.name:SetTextColor(1, 0.82, 0) end
                local state = T("tools_off_hub")
                if not off then
                    local ok, text = pcall(Hub.HEAD_STATE and Hub.HEAD_STATE[key] or function() return "" end)
                    state = ok and type(text) == "string" and text or ""
                end
                row.state:SetText(state)
                row:Show()
            end
        end
    end
    if not set.toolHint then
        set.toolHint = page:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        set.toolNote = ns.Dim(page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
        set.toolInfo = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        set.toolHint:SetJustifyH("LEFT"); set.toolNote:SetJustifyH("RIGHT"); set.toolInfo:SetJustifyH("LEFT")
    end
    Card(page, "tfoot", 8, footY, W - 16, 56)
    set.toolHint:SetText(T("tools_hint_hub")); Put(set.toolHint, 20, footY - 10); set.toolHint:SetWidth(360)
    set.toolNote:SetText(T("tools_summary_hub")); set.toolNote:SetWidth(360)
    set.toolNote:ClearAllPoints(); set.toolNote:SetPoint("TOPRIGHT", page, "TOPLEFT", W - 20, footY - 12)
    set.toolInfo:SetText(ns.C.dim .. T("tools_info_hub") .. "|r"); Put(set.toolInfo, 20, footY - 32); set.toolInfo:SetWidth(W - 40)
end

-- Estilo detalhado (3.44): dentro da Central, desmarcar pede um 2º clique em até 5 s, porque a Central fecha e cada
-- seção volta a abrir na própria janela. Fora da Central (menu de sempre) muda direto, como antes.
function Profiles.HubAsking(set)
    local now = GetTime and GetTime() or 0
    return set.hubAsk ~= nil and now - set.hubAsk >= 0 and now - set.hubAsk <= 5
end

function Profiles.HubCheck(set, value)
    if not value and db.hub and set.detail and not Profiles.HubAsking(set) then
        set.hubAsk = GetTime and GetTime() or 0
        set.hub:SetChecked(true)
        set.hub.label:SetText(ns.C.warn .. T("opt_hub_ask") .. "|r")
        return
    end
    set.hubAsk = nil
    ns.Hub.SetEnabled(value)
end

-- Janela própria, criada só na primeira vez que for aberta.
local optionsWindow

local function CreateOptionsWindow()
    local window = CreateFrame("Frame", "FarolOptions", UIParent, backdropTemplate)
    window:SetFrameStrata("DIALOG")
    window:SetPoint("CENTER")
    window:SetClampedToScreen(true)
    window:SetMovable(true)
    window:EnableMouse(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", window.StopMovingOrSizing)

    if window.SetBackdrop then
        window:SetBackdrop({
            bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            tile = true, tileSize = 32, edgeSize = 32,
            insets = { left = 11, right = 12, top = 12, bottom = 11 },
        })
    end

    local title = window:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", 0, -18)
    title:SetText(ICON .. " Farol")

    local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
    window.farolClose = close -- na Central fica escondido (3.31.2)
    close:SetPoint("TOPRIGHT", -6, -6)

    local set, bottom = BuildControls(window, -46)
    window.controls = set
    window:SetSize(Profiles.MENU_W, -bottom + 12)
    window.title = title -- a Central esconde o título (ela já tem o dela)

    -- Central do Farol (3.32): dentro dela o menu aparece em cartões (um 3º conjunto de controles, feito na 1ª
    -- vez); fora dela, o de sempre. Os dois mostram as mesmas opções (RefreshOptions atualiza todos).
    window.farolDetailSize = { 770, 560 }
    -- 3.57: na Central moderna ganha a área inteira (os cartões vão para mais colunas; Profiles.DetailLayout)
    window.farolDetail = function(on)
        local simple, detail = window.controls, window.detailControls
        if on and not detail then
            detail = BuildControls(window, -6)
            detail.detail = true
            window.detailControls = detail
        end
        local function ShowSet(target, show, tab)
            if not target then return end
            for _, key in ipairs(Profiles.TABS) do
                if show then target.tabs[key]:Show() else target.tabs[key]:Hide(); target.pages[key]:Hide() end
            end
            if show then target.tabLine:Show(); Profiles.SelectTab(target, tab or target.tab or "bar") else target.tabLine:Hide() end
        end
        ShowSet(simple, not on, detail and detail.tab)
        ShowSet(detail, on, simple.tab)
        RefreshOptions()
    end

    window:SetScript("OnShow", RefreshOptions)
    tinsert(UISpecialFrames, "FarolOptions") -- ESC fecha a janela
    ns.MakeToplevel(window) -- abre na frente e vem para a frente ao clicar
    window:Hide()
    return window
end

local function ToggleOptions()
    optionsWindow = optionsWindow or CreateOptionsWindow()
    if optionsWindow:IsShown() then
        optionsWindow:Hide()
    else
        optionsWindow:Show()
    end
end

ns.RefreshOptions = function() RefreshOptions() end -- outras janelas mudam opções que também estão no menu

-- Farol mais leve (3.52): o "relógio" (OnUpdate) de um módulo só fica ligado enquanto ele tem trabalho marcado (uma
-- leitura daqui a pouco, uma luta para ler...). Sem nada pendente o quadro dorme e o jogo não chama nada dele a cada
-- quadro. ns.Wake(quadro, função) liga; ns.Sleep(quadro) desliga; ns.Ticking() conta os acordados (diagnóstico).
Profiles.ticking = {}
function ns.Wake(frame, fn, name)
    if type(frame) ~= "table" or type(fn) ~= "function" then return end
    if type(name) == "string" then frame.farolName = name end -- para o /farol diagnostico medir (3.60.2)
    if frame.farolTick ~= fn then
        frame.farolTick = fn
        frame:SetScript("OnUpdate", fn)
    end
    Profiles.ticking[frame] = true
end
function ns.Sleep(frame)
    if type(frame) ~= "table" or not frame.farolTick then return end
    frame.farolTick = nil
    frame:SetScript("OnUpdate", nil)
    Profiles.ticking[frame] = nil
end
-- Nomes dos módulos acordados agora (os sem nome aparecem como "?").
function ns.TickingNames()
    local list = {}
    for frame in pairs(Profiles.ticking) do list[#list + 1] = type(frame.farolName) == "string" and frame.farolName or "?" end
    table.sort(list)
    return list
end
function ns.Ticking()
    local n = 0
    for _ in pairs(Profiles.ticking) do n = n + 1 end
    return n
end

-- Abre o menu numa aba ("bar", "warnings", "tools", "general"); se já estiver aberto nela, fecha.
function ns.OpenOptions(tab)
    if not db then return end
    optionsWindow = optionsWindow or CreateOptionsWindow()
    local set = optionsWindow.farolDocked and optionsWindow.detailControls or optionsWindow.controls
    if optionsWindow:IsShown() and set.tab == tab then optionsWindow:Hide() return end
    Profiles.SelectTab(set, tab)
    optionsWindow:Show()
    if optionsWindow.Raise then optionsWindow:Raise() end
end

-- Também aparece em Esc > Opções > AddOns (clientes modernos) ou Interface > AddOns (antigos).
local function RegisterSettingsPanel()
    local panel = CreateFrame("Frame")
    panel.name = "Farol"

    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(ICON .. " Farol")

    BuildControls(panel, -46)
    panel:SetScript("OnShow", RefreshOptions)

    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        Settings.RegisterAddOnCategory(category)
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end
end

ns.ApplyVisibility = function() ApplyVisibility() end

-- Scripts da barra N: tudo roda com a barra N como atual.
function Profiles.Wire(n)
    local bar = Profiles.bars[n]
    local f, g = bar.frame, bar.grip
    f:SetScript("OnDragStart", function(self)
        Profiles.With(n, function()
            if db and not db.locked and not InCombatLockdown() then self:StartMoving() end
        end)
    end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        Profiles.With(n, function() if db then SavePosition() end end)
    end)
    f:SetScript("OnEnter", function() Profiles.With(n, ShowTooltip, f, nil) end)
    f:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f:SetScript("OnUpdate", function(_, elapsed) Profiles.Tick(n, elapsed) end)
    g:SetScript("OnMouseDown", function()
        Profiles.With(n, function()
            if db and not db.locked then
                isSizing = true
                frame:StartSizing("RIGHT")
            end
        end)
    end)
    g:SetScript("OnMouseUp", function()
        Profiles.With(n, function()
            if not isSizing then return end
            frame:StopMovingOrSizing()
            isSizing = false
            db.barWidth = math.max(2, math.floor(frame:GetWidth() + 0.5))
            SavePosition()
            Profiles.Layout()
        end)
        if ns.Appearance then ns.Appearance.Refresh() end
    end)
    f:SetScript("OnSizeChanged", function()
        Profiles.With(n, function() if isSizing then Profiles.Layout() end end) -- reorganiza ao vivo
    end)
    -- Clique direito abre o menu já com esta barra escolhida.
    f:SetScript("OnMouseUp", function(_, button)
        if button ~= "RightButton" or not db then return end
        local other = rawget(db, "activeBar") ~= n
        if other then Profiles.Select(n) end
        -- 3.34.1: com a Central, a 1ª vez que o Farol abre na sessão é sempre pela Início.
        if ns.Hub and ns.Hub.Enabled() and not ns.Hub.openedThisSession then ns.Hub.Open("home") return end
        -- Aberto na aba "Barra" desta barra: fecha. Senão: abre (ou troca) para a aba "Barra", com esta barra escolhida.
        if not other and optionsWindow and optionsWindow:IsShown() and optionsWindow.controls.tab == "bar" then
            optionsWindow:Hide()
        else
            optionsWindow = optionsWindow or CreateOptionsWindow()
            Profiles.SelectTab(optionsWindow.controls, "bar")
            optionsWindow:Show()
            if optionsWindow.Raise then optionsWindow:Raise() end
        end
    end)
end
Profiles.Wire(1)

-- Cria a barra N (2 ou 3) na primeira vez que for usada.
function Profiles.Ensure(n)
    if Profiles.bars[n] then return end
    Profiles.NewBar(n)
    Profiles.Wire(n)
    Profiles.With(n, function()
        ApplyPosition()
        Profiles.Grip()
        Profiles.Appearance()
        Profiles.Visibility()
    end)
end

-- Escolhe a barra que o menu, a Aparência e a Ordem mudam.
function Profiles.Select(n)
    n = tonumber(n)
    if not db or not n or n ~= math.floor(n) or n < 1 or n > Profiles.MAX_BARS then return false end
    Profiles.Ensure(n)
    rawset(db, "activeBar", n)
    Profiles.Use(n)
    RefreshOptions()
    if ns.Appearance then ns.Appearance.Refresh() end
    if ns.Order then ns.Order.Refresh() end
    return true
end

-- " — Barra N" nos títulos das janelas, só para quem usa mais de uma barra.
function ns.BarSuffix()
    if not db then return "" end
    local n = rawget(db, "activeBar") or 1
    local many = n > 1
    for k = 2, Profiles.MAX_BARS do
        if Profiles.Data(k).shown then many = true end
    end
    return many and (" — " .. string.format(T("bar_n"), n)) or ""
end

-- Depois de trocar ou copiar um perfil: cria/mostra/esconde as barras e atualiza janelas.
function Profiles.Refresh()
    for n = 2, Profiles.MAX_BARS do
        if Profiles.Data(n).shown then Profiles.Ensure(n) end
    end
    Profiles.Each(ApplyPosition)
    UpdateGrip()
    ApplyAppearance()
    ApplyVisibility()
    RefreshOptions()
    if ns.Appearance then ns.Appearance.Refresh() end
    if ns.Order then ns.Order.Refresh() end
end

function Profiles.SetMode(mode)
    if mode == "char" and not CurrentCharacter() then Print(T("pfl_no_name")) return false end
    Profiles.mode = mode == "char" and "char" or "account"
    FarolCharDB.profile = Profiles.mode
    Profiles.Activate()
    if Profiles.mode == "char" and Profiles.active == rawget(db, "profiles").account.bars then
        Profiles.mode, FarolCharDB.profile = "account", "account" -- limite de perfis: continua no da conta
        Print(T("pfl_full"))
        return false
    end
    Profiles.backup = nil
    Profiles.Refresh()
    Print(Profiles.mode == "char" and T("pfl_set_char") or T("pfl_set_account"))
    return true
end

-- Copia (validando) as 3 barras de outro perfil para o perfil em uso. Dá para desfazer nesta sessão.
function Profiles.CopyFrom(source)
    Profiles.backup = Profiles.CopyBars(Profiles.active)
    local copy = Profiles.CopyBars(source.bars)
    for n = 1, Profiles.MAX_BARS do Profiles.active[n] = copy[n] end
    Profiles.Refresh()
    Print(string.format(T("pfl_copied"), Profiles.SourceLabel(source)))
end

function Profiles.Undo()
    if not Profiles.backup then Print(T("pfl_nothing_undo")) return end
    for n = 1, Profiles.MAX_BARS do Profiles.active[n] = Profiles.backup[n] end
    Profiles.backup = nil
    Profiles.Refresh()
    Print(T("pfl_undone"))
end

-- 3.67: Copiar configurações (Share.lua). O código leva SÓ configurações (barras, avisos, alarmes e algumas opções
-- gerais); ler e aplicar fica aqui porque a validação de sempre (SanitizeDB, CleanBar, Sanitize dos módulos) mora no
-- Core. A posição das barras e a largura da janela de avisos continuam as do jogador (outra tela, outro lugar).
Profiles.SHARE_GENERAL = { "lang", "serverTime", "summary", "goldTotal", "tooltipFull", "runSummary", "colorblind",
    "barClick", "snoozeMinutes", "warnButton", "lootButton", "notesButton", "keepMerchant", "keepReady", "keepTooltip",
    "itemWhereTip", "repTip", "recipeTip" }
Profiles.SHARE_KEEP = { point = true, relPoint = true, x = true, y = true }

function Profiles.ShareCopy(value, depth)
    depth = depth or 0
    if type(value) ~= "table" then return value end
    if depth > 6 then return nil end
    local copy = {}
    for k, v in pairs(value) do copy[k] = Profiles.ShareCopy(v, depth + 1) end
    return copy
end

-- O que vai no código: cópias (nunca as tabelas salvas), sem posição das barras nem largura da janela de avisos.
function Profiles.ShareCollect()
    local bars = {}
    for n = 1, Profiles.MAX_BARS do
        local src, bar = Profiles.Data(n), {}
        for _, key in ipairs(Profiles.BAR_KEYS) do
            if not Profiles.SHARE_KEEP[key] then bar[key] = Profiles.ShareCopy(src[key]) end
        end
        bars[n] = bar
    end
    local warnings = Profiles.ShareCopy(db.warnings) or {}
    warnings.popupW = nil
    local general = {}
    for _, key in ipairs(Profiles.SHARE_GENERAL) do general[key] = db[key] end
    return { bars = bars, warnings = warnings, alarms = Profiles.ShareCopy(db.alarms) or {}, general = general }
end

-- Valida o que veio de um código (já lido pelo Share.lua, sem executar nada) com a validação de sempre.
-- Só as partes presentes; valor ruim volta ao padrão; chave desconhecida some. nil = nada aproveitável.
function Profiles.ShareClean(raw)
    if type(raw) ~= "table" then return nil end
    local clean = {}
    if type(raw.bars) == "table" then
        clean.bars = {}
        for n = 1, Profiles.MAX_BARS do
            local src, own = raw.bars[n], Profiles.Data(n)
            if type(src) == "table" then
                local bar = {}
                for _, key in ipairs(Profiles.BAR_KEYS) do
                    if Profiles.SHARE_KEEP[key] then bar[key] = own[key] else bar[key] = src[key] end
                end
                clean.bars[n] = Profiles.CleanBar(bar, n)
            else
                clean.bars[n] = Profiles.CleanBar(own, n) -- barra que não veio: fica a sua
            end
        end
    end
    if type(raw.warnings) == "table" and ns.Warnings then
        clean.warnings = ns.Warnings.Sanitize(raw.warnings)
        clean.warnings.popupW = db.warnings and db.warnings.popupW or 0
    end
    if type(raw.alarms) == "table" and ns.Alarm then clean.alarms = ns.Alarm.Sanitize(raw.alarms) end
    if type(raw.general) == "table" then
        local src, any = {}, false
        for _, key in ipairs(Profiles.SHARE_GENERAL) do
            if raw.general[key] ~= nil then src[key] = raw.general[key]; any = true end
        end
        if any then
            local checked = SanitizeDB(src)
            clean.general = {}
            for _, key in ipairs(Profiles.SHARE_GENERAL) do
                if src[key] ~= nil then clean.general[key] = checked[key] end
            end
        end
    end
    if next(clean) == nil then return nil end
    return clean
end

-- Aplica as partes escolhidas (parts = { bars = true, ... }) e devolve a cópia de antes (para o Desfazer, só na
-- sessão) e o que foi aplicado. Tudo passa de novo pela validação; nenhuma tabela é compartilhada.
function Profiles.ShareApply(data, parts)
    if type(data) ~= "table" or type(parts) ~= "table" then return nil, {} end
    local backup = { bars = Profiles.CopyBars(Profiles.active), warnings = Profiles.ShareCopy(db.warnings),
        alarms = Profiles.ShareCopy(db.alarms), general = {} }
    for _, key in ipairs(Profiles.SHARE_GENERAL) do backup.general[key] = db[key] end
    local done = {}
    if parts.bars and type(data.bars) == "table" then
        for n = 1, Profiles.MAX_BARS do Profiles.active[n] = Profiles.CleanBar(data.bars[n], n) end
        done.bars = true
    end
    if parts.warnings and type(data.warnings) == "table" and ns.Warnings then
        db.warnings = ns.Warnings.Sanitize(data.warnings); done.warnings = true
    end
    if parts.alarms and type(data.alarms) == "table" and ns.Alarm then
        db.alarms = ns.Alarm.Sanitize(data.alarms); done.alarms = true
    end
    if parts.general and type(data.general) == "table" then
        local src = {}
        for _, key in ipairs(Profiles.SHARE_GENERAL) do src[key] = data.general[key] end
        local checked = SanitizeDB(src)
        for _, key in ipairs(Profiles.SHARE_GENERAL) do
            if data.general[key] ~= nil then db[key] = checked[key] end
        end
        Profiles.ApplyPalette()
        for _, key in ipairs({ "keepTooltip", "itemWhereTip", "recipeTip" }) do
            if db[key] and ns.Keep and ns.Keep.HookTooltip then pcall(ns.Keep.HookTooltip) end
        end
        done.general = true
    end
    if next(done) == nil then return nil, done end
    Profiles.Refresh()
    SetLang(db.lang) -- texto da barra, menu, Central, alarmes, saques e avisos refeitos
    for _, mod in ipairs({ "Warnings", "Loot", "Notes" }) do
        if ns[mod] and ns[mod].UpdateButton then pcall(ns[mod].UpdateButton) end
    end
    return backup, done
end
ns.ShareCore = { Collect = Profiles.ShareCollect, Clean = Profiles.ShareClean, Apply = Profiles.ShareApply,
    GENERAL = Profiles.SHARE_GENERAL }

-- /farol perfil [conta|personagem|copiar Nome|desfazer]
Profiles.WORDS = { conta = "account", account = "account", personagem = "char", character = "char", char = "char",
                   copiar = "copy", copy = "copy", desfazer = "undo", undo = "undo" }
function Profiles.Command(rest)
    local word, target = string.match(rest or "", "^%s*(%a*)%s*(.-)%s*$")
    local action = Profiles.WORDS[string.lower(word or "")]
    target = string.sub(target or "", 1, 48)
    if word == "" then
        Print(Profiles.mode == "char" and T("pfl_status_char") or T("pfl_status_account"))
        local names = {}
        for _, source in ipairs(Profiles.Sources()) do names[#names + 1] = Profiles.SourceLabel(source) end
        if #names > 0 then Print(string.format(T("pfl_sources"), table.concat(names, ", "))) end
        Print(T("pfl_usage"))
    elseif (action == "account" or action == "char" or action == "undo") and target == "" then
        if action == "undo" then Profiles.Undo() else Profiles.SetMode(action) end
    elseif action == "copy" and target ~= "" then
        local wanted = string.lower(target)
        for _, source in ipairs(Profiles.Sources()) do
            local match = source.account and (wanted == "conta" or wanted == "account")
                or (not source.account and string.lower(source.name) == wanted)
            if match then Profiles.CopyFrom(source) return end
        end
        Print(string.format(T("pfl_not_found"), (string.gsub(target, "|", "||"))))
    else
        Print(T("pfl_usage"))
    end
end

-- /farol barra [N] [mostrar|esconder]
Profiles.SHOW = { mostrar = true, show = true, on = true, ligar = true }
Profiles.HIDE = { esconder = true, ocultar = true, hide = true, off = true, desligar = true }
function Profiles.BarCommand(rest)
    local num, word = string.match(rest or "", "^%s*(%d*)%s*(%a*)%s*$")
    if not num then Print(T("bar_usage")) return end
    word = string.lower(word or "")
    if num == "" then
        Print(T("bars_title"))
        for n = 1, Profiles.MAX_BARS do
            Print("  " .. string.format(T("bar_n"), n) .. ": " .. (Profiles.Data(n).shown and T("bar_on") or T("bar_off"))
                .. (n == rawget(db, "activeBar") and (" — " .. T("bar_editing")) or ""))
        end
        Print(T("bar_usage"))
        return
    end
    -- Tudo validado antes de mudar qualquer coisa.
    if (word ~= "" and not Profiles.SHOW[word] and not Profiles.HIDE[word])
        or string.len(num) > 2 or not Profiles.Select(num) then
        Print(T("bar_usage"))
        return
    end
    if Profiles.SHOW[word] then
        SetShown(true)
    elseif Profiles.HIDE[word] then
        SetShown(false)
    end
    Print(string.format(T("bar_selected"), rawget(db, "activeBar"),
        Profiles.Data(rawget(db, "activeBar")).shown and T("bar_on") or T("bar_off")))
end

---------------------------------------------------------------------------
-- Eventos
---------------------------------------------------------------------------

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_LOGOUT") -- guardar o resumo da sessão (também acontece no /reload)
pcall(frame.RegisterEvent, frame, "PLAYER_MONEY") -- última leitura do ouro (o WoW Forever devolve 0 ao sair)
frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
frame:RegisterEvent("UPDATE_INVENTORY_DURABILITY")
frame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
frame:RegisterEvent("PLAYER_XP_UPDATE")
frame:RegisterEvent("UPDATE_FACTION")
pcall(frame.RegisterEvent, frame, "UPDATE_INSTANCE_INFO") -- resposta do RequestRaidInfo
frame:RegisterEvent("PLAYER_REGEN_DISABLED") -- entrou em combate
frame:RegisterEvent("PLAYER_REGEN_ENABLED")  -- saiu do combate

frame:SetScript("OnEvent", function(self, event, arg1, arg2)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON_NAME then return end
        local saved = Profiles.Flatten(FarolDB) -- 2.x e 3.x viram a mesma visão, validada abaixo como sempre
        db = SanitizeDB(saved)
        -- Nova instalação = sem dados salvos. Quem já usava (dados sem "newsSeen") vê as novidades uma vez.
        if type(saved) ~= "table" or next(saved) == nil then
            onboarding = "welcome"
        else
            local seen = saved.newsSeen
            if type(seen) ~= "number" or seen ~= seen or seen < 0 then seen = 0 end
            db.newsSeen = math.min(math.floor(seen), #NEWS)
            if db.newsSeen < #NEWS then onboarding = "news" end
        end
        db.alarms = ns.Alarm.Sanitize(type(saved) == "table" and saved.alarms or nil)
        db.loot = ns.Loot.SanitizeSettings(type(saved) == "table" and saved.loot or nil)
        db.warnings = ns.Warnings.Sanitize(type(saved) == "table" and saved.warnings or nil)
        db.order = ns.Order.Sanitize(type(saved) == "table" and saved.order or nil)
        db.chars = SanitizeChars(type(saved) == "table" and saved.chars or nil)
        db.completed = ns.Completed.Sanitize(type(saved) == "table" and saved.completed or nil) -- missões concluídas
        db.questNames = ns.Completed.SanitizeNames(type(saved) == "table" and saved.questNames or nil) -- nomes aprendidos
        db.chatWindow = Profiles.CleanChatName(db.chatWindow) -- janela de chat das mensagens (3.20)
        db.notes = ns.Notes.Sanitize(type(saved) == "table" and saved.notes or nil) -- bloco de notas da conta (3.22)
        db.keep = ns.Keep.Sanitize(type(saved) == "table" and saved.keep or nil) -- itens guardados (3.26)
        db.timelineDays = ns.Timeline.Sanitize(type(saved) == "table" and saved.timelineDays or nil) -- linha do tempo (3.38)
        db.whereChars = ns.Where.SanitizeChars(type(saved) == "table" and saved.whereChars or nil) -- onde está o item (3.39)
        db.whereNames = ns.Where.SanitizeNames(type(saved) == "table" and saved.whereNames or nil)
        db.mailChars = ns.Mail.Sanitize(type(saved) == "table" and saved.mailChars or nil) -- caixa de correio (3.42)
        db.recipeChars = ns.Recipes.Sanitize(type(saved) == "table" and saved.recipeChars or nil) -- receitas (3.43)
        db.recipeNames = ns.Recipes.SanitizeNames(type(saved) == "table" and saved.recipeNames or nil)
        db.recipeMats = ns.Recipes.SanitizeMats(type(saved) == "table" and saved.recipeMats or nil) -- materiais (3.58)
        db.craftPlans = ns.Recipes.SanitizePlans(type(saved) == "table" and saved.craftPlans or nil)
        db.records = ns.Records.Sanitize(type(saved) == "table" and saved.records or nil) -- recordes pessoais (3.64)
        db.recordRuns = ns.Records.SanitizeRuns(type(saved) == "table" and saved.recordRuns or nil)
        db.taskChars = ns.Checklist.Sanitize(type(saved) == "table" and saved.taskChars or nil) -- checklist (3.65)
        db.profChars = ns.Trades.Sanitize(type(saved) == "table" and saved.profChars or nil) -- profissões da conta (3.66)
        db.profGoals = ns.Trades.SanitizeGoals(type(saved) == "table" and saved.profGoals or nil)
        db.spendDays = ns.Spend.Sanitize(type(saved) == "table" and saved.spendDays or nil) -- gastos (3.68)
        db.homeCards = ns.Hub.SanitizeHome(type(saved) == "table" and saved.homeCards or nil) -- Início do seu jeito (3.70)
        db.navNew = ns.Hub.SanitizeNew(type(saved) == "table" and saved.navNew or nil) -- marca "nova" da lateral (3.69)
        local extra = {} -- barras 2 e 3, validadas do mesmo jeito
        for n = 2, Profiles.MAX_BARS do extra[n] = Profiles.SanitizeBar(FarolDB, n) end
        db.minimap = ns.MinimapButton.Sanitize(type(saved) == "table" and saved.minimap or nil) -- botão do minimapa
        db = Profiles.Build(db, extra) -- formato 3.x: campos de cada barra em profiles.account.bars[N]
        rawget(db, "profiles").chars = Profiles.SanitizeChars(FarolDB) -- perfis por personagem (3.2)
        FarolDB = db
        local savedChar = FarolCharDB
        FarolCharDB = ns.Loot.SanitizeHistory(savedChar) -- histórico de saques deste personagem
        FarolCharDB.warnHistory = ns.Warnings.SanitizeHistory(type(savedChar) == "table" and savedChar.warnHistory or nil)
        FarolCharDB.lastSession = SanitizeSummary(type(savedChar) == "table" and savedChar.lastSession or nil)
        -- Reagentes que este personagem já teve (só chaves conhecidas, só "true").
        local seenSaved, seen = type(savedChar) == "table" and savedChar.supplySeen, {}
        if type(seenSaved) == "table" then
            for _, groups in pairs(SUPPLIES) do
                for _, group in ipairs(groups) do
                    if seenSaved[group.key] == true then seen[group.key] = true end
                end
            end
        end
        FarolCharDB.supplySeen = seen
        FarolCharDB.runs = ns.Runs.Sanitize(type(savedChar) == "table" and savedChar.runs or nil) -- masmorras
        FarolCharDB.combat = ns.Combat.Sanitize(type(savedChar) == "table" and savedChar.combat or nil) -- combates (3.35)
        FarolCharDB.recLevel = ns.Records.SanitizeLevel(type(savedChar) == "table" and savedChar.recLevel or nil) -- 3.64
        FarolCharDB.goals = ns.Goals.Sanitize(type(savedChar) == "table" and savedChar.goals or nil) -- metas
        FarolCharDB.farm = ns.Farm.Sanitize(type(savedChar) == "table" and savedChar.farm or nil) -- metas de farm
        FarolCharDB.keepSeen = ns.Keep.SanitizeSeen(type(savedChar) == "table" and savedChar.keepSeen or nil) -- itens guardados
        FarolCharDB.keepBank = ns.Keep.SanitizeBank(type(savedChar) == "table" and savedChar.keepBank or nil) -- banco anotado
        FarolCharDB.tasks = ns.Tasks.Sanitize(type(savedChar) == "table" and savedChar.tasks or nil) -- lista de tarefas
        FarolCharDB.rep = ns.Reputation.Sanitize(type(savedChar) == "table" and savedChar.rep or nil) -- reputações (3.41)
        FarolCharDB.diag = ns.Diag.Sanitize(type(savedChar) == "table" and savedChar.diag or nil) -- último logout
        -- Perfil deste personagem: o da conta (padrão) ou o próprio.
        FarolCharDB.profile = type(savedChar) == "table" and savedChar.profile == "char" and "char" or "account"
        Profiles.mode = FarolCharDB.profile
        Profiles.Activate()
        for n = 2, Profiles.MAX_BARS do
            if Profiles.Data(n).shown then Profiles.Ensure(n) end
        end
        Profiles.Each(ApplyPosition)
        UpdateGrip()
        ApplyAppearance()
        ApplyVisibility()
        pcall(RegisterSettingsPanel) -- se a API de configurações mudar, o addon continua funcionando
        pcall(ns.MinimapButton.Apply) -- botão no minimapa (se o jogo tiver minimapa)
        Profiles.ApplyPalette() -- cores de estado (padrão ou para daltonismo)
        self:UnregisterEvent("ADDON_LOADED")
        return
    end
    if not db then return end

    if event == "PLAYER_MONEY" then -- guarda a última leitura do ouro (mesmo com as barras escondidas)
        Profiles.Money()
        return
    end
    if event == "PLAYER_LOGOUT" then
        Profiles.loggingOut = true -- daqui em diante, o ouro é a última leitura feita durante o jogo
        SaveSummary()
        pcall(RecordCharacter, true) -- grava o descanso e se está em estalagem/cidade ao sair
        Profiles.Money() -- confere a leitura do jogo ao sair (anota Profiles.logoutZero; o valor não é usado)
        FarolCharDB.diag = { lz = Profiles.logoutZero and true or false, t = time() } -- só para o /farol diagnostico
        return
    end

    if event == "PLAYER_ENTERING_WORLD" then
        -- Perfil próprio: se o nome do personagem só chegou agora, troca para ele.
        if Profiles.mode == "char" and Profiles.Activate() then Profiles.Refresh() end
        pcall(ShowLastSummary, arg1, arg2) -- antes de StartSession: o registro é da sessão anterior
        pcall(ShowOnboarding)
        RequestLockouts(arg1 == true) -- login: pede já; troca de zona (ou cliente antigo): no máximo 1x por minuto
        StartSession()
        pcall(RecordCharacter)
        ResetMapToCurrentZone()
        ScanDurability()
        local okCombat, combat = pcall(function() return InCombatLockdown and InCombatLockdown() end)
        inCombat = okCombat and combat and true or false
        ApplyVisibility()
    elseif event == "ZONE_CHANGED_NEW_AREA" then
        ResetMapToCurrentZone()
        ApplyVisibility()
    elseif event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
        inCombat = (event == "PLAYER_REGEN_DISABLED")
        ApplyVisibility()
    elseif event == "UPDATE_INSTANCE_INFO" then
        locksLoaded = true
        pcall(RecordCharacter, true)
    elseif event == "UPDATE_FACTION" then
        pcall(SampleRep)
    elseif event == "PLAYER_XP_UPDATE" then
        pcall(SampleXP)
    elseif event == "UPDATE_INVENTORY_DURABILITY" or event == "PLAYER_EQUIPMENT_CHANGED" then
        ScanDurability()
    end
    UpdateText()
end)

---------------------------------------------------------------------------
-- Comandos: /farol
---------------------------------------------------------------------------

-- Lista da ajuda (3.40: também usada pela Busca na Central, cartão Comandos).
Profiles.HELP_KEYS = { "help_toggle", "help_menu", "help_lock", "help_reset", "help_show",
                           "help_hide", "help_items", "help_alarm", "help_alarm2", "help_alarm3", "help_loot", "help_session", "help_summary", "help_gold", "help_locks", "help_news", "help_warn", "help_history", "help_appearance", "help_order", "help_bars", "help_profile", "help_tasks", "help_notes", "help_keep", "help_hub", "help_goals", "help_farm", "help_pack", "help_colors", "help_runs", "help_combat", "help_timeline", "help_week", "help_who", "help_records", "help_checklist", "help_trades", "help_where", "help_rep", "help_mail", "help_recipes", "help_shop", "help_qdone", "help_sources", "help_chat", "help_diag", "help_minimap", "help_search", "help_share", "help_spend",
                           "help_version", "help_lang", "help_help", "help_focus" }
ns.HELP_KEYS = Profiles.HELP_KEYS -- os assuntos e a ajuda curta ficam no Help.lua (3.72)

local function ListItems()
    Print(T("items_title"))
    for _, key in ipairs(ITEM_ORDER) do
        local name = T("name_" .. key) .. " (" .. T("cmd_" .. key) .. ")"
        Print("  " .. string.format(db.items[key] and T("item_on") or T("item_off"), name, db.items[key] and ns.C.good or ns.C.dim))
    end
end

local function SetItem(alias, visible)
    local key = ITEM_ALIASES[alias] -- só nomes da lista fixa são aceitos
    if not key then
        local names = {}
        for _, k in ipairs(ITEM_ORDER) do names[#names + 1] = T("cmd_" .. k) end
        Print(T("item_usage") .. " " .. table.concat(names, " || ")) -- "||" = barra literal no chat do WoW
        return
    end
    SetItemVisible(key, visible)
    Print(string.format(visible and T("item_on") or T("item_off"), T("name_" .. key), visible and ns.C.good or ns.C.dim))
end

SLASH_FAROL1 = "/farol"
SlashCmdList["FAROL"] = function(msg)
    if not db then return end
    -- Aceita só palavras simples (letras); qualquer outra coisa mostra a ajuda.
    local cmd, arg = string.match(msg or "", "^%s*(%a*)%s*(%a*)")
    local rest = string.match(msg or "", "^%s*%a*%s*(.-)%s*$") or "" -- usado pelos alarmes (aceita 07:30 e nomes)
    cmd, arg = string.lower(cmd or ""), string.lower(arg or "")

    if cmd == "" and rest ~= "" then -- "/farol ?" ou "/farol 123": antes escondia a barra sem querer (3.72)
        ns.Help.Command(rest)
    elseif cmd == "" and Profiles.allHidden then -- "esconder todas" ligado: /farol traz as barras de volta
        ns.SetAllBarsHidden(false)
        Print(T("shown"))
    elseif cmd == "" then
        SetShown(not db.shown)
        Print(db.shown and T("shown") or T("hidden"))
    elseif cmd == "menu" or cmd == "config" or cmd == "opcoes" or cmd == "options" then
        ToggleOptions()
    elseif cmd == "lock" or cmd == "travar" then
        SetLocked(not db.locked)
        Print(db.locked and T("locked") or T("unlocked"))
    elseif cmd == "reset" then
        ResetPosition()
        Print(T("reset"))
    elseif cmd == "show" or cmd == "mostrar" then
        SetItem(arg, true)
    elseif cmd == "hide" or cmd == "esconder" or cmd == "ocultar" then
        SetItem(arg, false)
    elseif cmd == "items" or cmd == "itens" then
        ListItems()
    elseif cmd == "lang" or cmd == "idioma" then
        if VALID_LANGS[arg] then
            SetLang(arg)
            Print(arg == "auto" and T("lang_auto") or T("lang_set"))
        else
            Print(T("lang_usage"))
        end
    elseif cmd == "alarme" or cmd == "alarmes" or cmd == "alarm" or cmd == "alarms" then
        ns.Alarm.HandleCommand(rest)
    elseif cmd == "barra" or cmd == "barras" or cmd == "bar" or cmd == "bars" then
        Profiles.BarCommand(rest)
    elseif cmd == "masmorra" or cmd == "masmorras" or cmd == "dungeon" or cmd == "dungeons" or cmd == "run" or cmd == "runs" then
        ns.Runs.HandleCommand(rest)
    elseif cmd == "combate" or cmd == "combates" or cmd == "combat" or cmd == "luta" or cmd == "lutas" then
        ns.Combat.HandleCommand(rest)
    elseif cmd == "minimapa" or cmd == "minimap" or cmd == "mapa" then
        ns.MinimapButton.HandleCommand(rest)
    elseif cmd == "meta" or cmd == "metas" or cmd == "goal" or cmd == "goals" then
        ns.Goals.HandleCommand(rest)
    elseif cmd == "objetivo" or cmd == "objetivos" or cmd == "focus" or cmd == "objective" then
        ns.Start.GoalCommand(rest)
    elseif cmd == "cores" or cmd == "colors" or cmd == "colours" then
        local on = { on = true, ligar = true, daltonismo = true, colorblind = true }
        local off = { off = true, desligar = true, padrao = true, default = true }
        if on[arg] then Profiles.SetColorblind(true) elseif off[arg] then Profiles.SetColorblind(false) else Print(T("cb_usage")) end
    elseif cmd == "pacote" or cmd == "pacotes" or cmd == "pack" or cmd == "preset" then
        Profiles.PackCommand(rest)
    elseif cmd == "farm" or cmd == "farmar" then
        ns.Farm.HandleCommand(rest)
    elseif cmd == "concluidas" or cmd == "concluida" or cmd == "completed" or cmd == "completas" then
        ns.Completed.HandleCommand(rest)
    elseif cmd == "notas" or cmd == "nota" or cmd == "notes" or cmd == "note" or cmd == "anotacoes" then
        ns.Notes.HandleCommand(rest)
    elseif cmd == "guardar" or cmd == "guardados" or cmd == "keep" or cmd == "kept" then
        ns.Keep.HandleCommand(rest)
    elseif cmd == "central" or cmd == "hub" or cmd == "painel" then
        ns.Hub.HandleCommand(rest)
    elseif cmd == "tarefa" or cmd == "tarefas" or cmd == "task" or cmd == "tasks" then
        ns.Tasks.HandleCommand(rest)
    elseif cmd == "perfil" or cmd == "perfis" or cmd == "profile" or cmd == "profiles" then
        Profiles.Command(rest)
    elseif cmd == "ordem" or cmd == "order" then
        ns.Order.HandleCommand(rest)
    elseif cmd == "aparencia" or cmd == "appearance" or cmd == "look" then
        ns.Appearance.HandleCommand(rest)
    elseif cmd == "linha" or cmd == "linhadotempo" or cmd == "timeline" then
        ns.Timeline.HandleCommand(rest)
    elseif cmd == "semana" or cmd == "week" then
        ns.Timeline.WeekCommand(rest)
    elseif cmd == "recordes" or cmd == "records" then
        ns.Records.Command(rest)
    elseif cmd == "checklist" or cmd == "grade" then
        ns.Checklist.Command(rest)
    elseif cmd == "profissoes" or cmd == "profissao" or cmd == "professions" or cmd == "profs" then
        ns.Trades.Command(rest)
    elseif cmd == "gastos" or cmd == "gasto" or cmd == "spending" or cmd == "spent" then
        ns.Spend.Command(rest)
    elseif cmd == "exportar" or cmd == "export" or cmd == "compartilhar" or cmd == "share" then
        ns.Share.Command("export")
    elseif cmd == "importar" or cmd == "import" then
        ns.Share.Command("import")
    elseif cmd == "quem" or cmd == "who" then
        ns.Who.Command(rest)
    elseif cmd == "onde" or cmd == "where" then
        ns.Where.HandleCommand(rest)
    elseif cmd == "reputacoes" or cmd == "reputacao" or cmd == "reps" or cmd == "reputations" or cmd == "faccoes" then
        ns.Reputation.HandleCommand(rest)
    elseif cmd == "correio" or cmd == "mail" or cmd == "cartas" or cmd == "caixa" then
        ns.Mail.HandleCommand(rest)
    elseif cmd == "receitas" or cmd == "receita" or cmd == "recipes" or cmd == "recipe" or cmd == "quemfaz" then
        ns.Recipes.HandleCommand(rest)
    elseif cmd == "compras" or cmd == "compra" or cmd == "shopping" or cmd == "shop" then
        ns.Shop.HandleCommand(rest)
    elseif cmd == "buscar" or cmd == "busca" or cmd == "procurar" or cmd == "search" or cmd == "find" then
        ns.Search.HandleCommand(rest)
    elseif cmd == "historico" or cmd == "history" then
        ns.Warnings.ToggleHistory()
    elseif cmd == "aviso" or cmd == "avisos" or cmd == "warn" or cmd == "warning" or cmd == "warnings" then
        ns.Warnings.HandleCommand(rest)
    elseif cmd == "instancias" or cmd == "instancia" or cmd == "lockouts" or cmd == "lockout" or cmd == "raides" then
        RequestLockouts(false)
        local locks = ReadLockouts() or {}
        if #locks == 0 then
            Print(T("locks_none"))
        else
            Print(T("locks_title"))
            for _, l in ipairs(locks) do
                local value = string.format(T("tt_locks_reset"), FormatCountdown(l.reset))
                if l.killed then value = string.format(T("tt_locks_bosses"), l.killed, l.total) .. " · " .. value end
                Print("  " .. l.name .. " — " .. value)
            end
        end
        local alts = AltLockouts()
        if alts and #alts > 0 then
            Print(T("locks_alts"))
            for _, a in ipairs(alts) do
                Print("  " .. FactionName(a.name) .. " (" .. a.level .. "): " .. table.concat(a.locks, ", "))
            end
        end
    elseif cmd == "chat" or cmd == "bate-papo" then
        Profiles.ChatCommand(rest)
    elseif cmd == "origem" or cmd == "origens" or cmd == "source" or cmd == "sources" then
        ns.Sources.HandleCommand(rest)
    elseif cmd == "diagnostico" or cmd == "diag" or cmd == "diagnostic" or cmd == "diagnose" then
        ns.Diag.Command(rest)
    elseif cmd == "novidades" or cmd == "news" then
        ShowNews(0)
    elseif cmd == "ouro" or cmd == "gold" then
        local word, target = string.match(rest or "", "^%s*(%a*)%s*(.-)%s*$")
        word, target = string.lower(word or ""), target or ""
        local switch = string.lower(target)
        if word == "total" and (switch == "on" or switch == "ligar") then
            SetGoldTotal(true); Print(T("gold_total_on"))
        elseif word == "total" and (switch == "off" or switch == "desligar") then
            SetGoldTotal(false); Print(T("gold_total_off"))
        elseif (word == "esquecer" or word == "forget") and target ~= "" then
            ForgetCharacters(string.sub(target, 1, 48))
            UpdateText()
        elseif word == "desfazer" or word == "undo" then
            if not Profiles.UndoForget() then Print(T("gold_nothing_undo")) end
            if ns.Hub then pcall(ns.Hub.Refresh) end
        else
            pcall(RecordCharacter)
            local list, total, realm = RealmCharacters()
            if list then
                Print(string.format(T("gold_list"), Profiles.RealmLabel(realm), FormatMoneyShort(total)))
                for _, c in ipairs(list) do
                    Print("  " .. FactionName(c.name) .. " (" .. c.level .. "): " .. FormatMoneyShort(c.gold)
                        .. (c.current and (" — " .. T("tt_gold_this")) or ""))
                end
            else
                Print(T("pfl_no_name")) -- nunca em silêncio: o jogo ainda não informou o personagem
            end
        end
    elseif cmd == "resumo" or cmd == "summary" then
        if arg == "on" or arg == "ligar" then
            SetSummary(true); Print(T("sum_on"))
        elseif arg == "off" or arg == "desligar" then
            SetSummary(false); Print(T("sum_off"))
        else
            pcall(SampleXP); pcall(SampleRep)
            local ok, s = pcall(BuildSummary)
            if ok then PrintSummary(s, false) end
        end
    elseif (cmd == "sessao" or cmd == "session") and (arg == "zerar" or arg == "reset") then
        ResetSession()
        UpdateText()
        Print(T("session_reset"))
    elseif cmd == "saque" or cmd == "saques" or cmd == "loot" then
        ns.Loot.HandleCommand(rest)
    elseif cmd == "soneca" or cmd == "snooze" then
        ns.Alarm.Snooze(rest) -- "/farol soneca 10" adia só desta vez por 10 min
    elseif cmd == "parar" or cmd == "stop" then
        ns.Alarm.Stop()
    elseif cmd == "version" or cmd == "versao" then
        local version, build, date, interface = GetBuildInfo()
        -- Clientes muito antigos não retornam o 4º valor; deduzimos pela versão.
        if not interface and type(version) == "string" then
            local major, minor = string.match(version, "^(%d+)%.(%d+)")
            if major then interface = string.format("%d%02d00", tonumber(major), tonumber(minor)) end
        end
        Print(string.format(T("version"),
            tostring(version), tostring(build), tostring(date), tostring(interface)))
        Print(T("version_hint"))
    elseif cmd == "ajuda" or cmd == "help" or cmd == "comandos" or cmd == "commands" then
        ns.Help.Command(rest)
    else
        ns.Help.Unknown(msg) -- só sugere o comando parecido; nunca executa
    end
end
