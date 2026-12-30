--[[
  Farol — Central do Farol / Farol hub (3.27, estilo "detalhado")

  Uma janela só com barra lateral: Início (cartões com o resumo do que o Farol mede), Personagens, Profissões e as
  janelas de sempre (Metas, Missões concluídas, Tarefas, Anotações, Guardados, Masmorras, Saques, Alarmes, Avisos e
  Configurações) encaixadas na área da direita. Vem DESLIGADA (regra 8): com FarolDB.hub = false tudo abre como hoje
  (estilo "simples"). Só lê e mostra; nada é enviado e não há pedido ao servidor.
  Encaixe: toda janela do Farol chama ns.MakeToplevel ao ser criada, que chama Hub.Watch(frame); com o estilo
  detalhado ligado, a janela que abrir é levada para dentro da Central (SetParent) e devolvida ao fechar.
]]

local _, ns = ...

local Hub = {}
ns.Hub = Hub

local WIDTH, HEIGHT = 1000, 682 -- 3.47: +42 px para o cabeçalho das seções (a área dos dados não mudou)
local SIDE_W = 206
local SIDE_C = 52 -- barra lateral recolhida (3.44): só os ícones
local NAV_H, NAV_ROW, NAV_HEAD = 19, 20, 15 -- botão da lateral, passo entre botões e título de grupo (3.45; 20 px desde a 3.68)
local TOP_H, FOOT_H = 52, 34
local HEAD_H = 42 -- cabeçalho padrão das seções (3.47): faixa de 34 px + 8 de espaço
local CONTENT_H = HEIGHT - TOP_H - FOOT_H - 16 - HEAD_H
local TABS_H = 26 -- 3.78: faixa de abas das telas irmãs (botões de 20 px + 6 de espaço)

---------------------------------------------------------------------------
-- Textos / Strings
---------------------------------------------------------------------------

local STRINGS = {
    pt = {
        hub_title     = "Farol",
        hub_home      = "Início",
        hub_chars     = "Personagens",
        hub_goals     = "Metas",
        hub_quests    = "Missões",
        hub_nav_timeline = "Ouro e progresso",
        hub_tab_profs = "Este personagem", hub_tab_trades = "Todos os personagens",
        hub_tab_tasks = "Este personagem", hub_tab_checklist = "Todos os personagens",
        hub_short_profs = "Este", hub_short_checklist = "Checklist", hub_short_trades = "Todos", -- abas em janela estreita (o tooltip tem o nome inteiro)
        news_families = "Telas irmãs juntas na Central: Profissões, Tarefas e Ouro e progresso agora têm abas, e a lateral ficou menor",
        hub_profs     = "Profissões",
        hub_tasks     = "Tarefas",
        hub_notes     = "Anotações",
        hub_keep      = "Guardados",
        hub_runs      = "Masmorras",
        hub_loot      = "Saques",
        hub_alarms    = "Alarmes",
        hub_warnings  = "Avisos",
        hub_settings  = "Configurações",
        hub_summary   = "Resumo agora",
        hub_collapse  = "Recolher o menu (só os ícones)",
        hub_grp_chars = "Personagens", hub_grp_progress = "Progresso", hub_grp_items = "Itens", hub_grp_day = "Dia a dia",
        hub_tag_off   = "off",
        hub_tag_new   = "nova",
        hub_edit      = "Editar Início",
        hub_edit_done = "Pronto",
        hub_edit_reset = "Voltar ao padrão",
        hub_edit_full = "Cartões vazios inteiros",
        hub_edit_full_tip = "Ligado: cartão sem nada para mostrar fica do tamanho normal. Desligado: fica fino, depois dos outros.",
        hub_edit_hint = "Interruptor = mostrar ou esconder o cartão; setas = mudar a ordem. Nada é apagado.",
        hub_edit_show = "Mostrar este cartão na Início",
        hub_edit_shown = "Na Início",
        hub_edit_hidden = "Escondido",
        hub_edit_move = "mudar a ordem",
        hub_edit_off  = "Desligado",
        hub_edit_turnon = "Ligar esta função e mostrar o cartão na Início",
        hub_edit_noroom = "Não cabe: esconda outro",
        hub_thin_goals = "Clique para criar uma meta.",
        hub_thin_now = "Sem masmorra nem alarme agora.",
        hub_thin_week = "Nenhum dia anotado ainda.",
        hub_thin_who = "Ninguém com algo esperando.",
        hub_thin_records = "Nenhum recorde ainda.",
        news_homeall  = "Editar Início agora vale para todos os cartões: Sua semana, Quem jogar agora, Recordes e Personagens também mudam de lugar, e dá para ligar os que estão desligados ali mesmo",
        hub_home_on   = "Início: os cartões vazios ficam finos.",
        hub_home_full = "Início: os cartões vazios ficam inteiros.",
        hub_home_reset = "Início: cartões, ordem e tamanho voltaram ao padrão.",
        news_home     = "Início do seu jeito: \"Editar Início\" esconde cartões e muda a ordem; cartões vazios ficam finos (Editar Início › Cartões vazios inteiros volta ao de antes)",
        news_easy     = "Central mais fácil: as funções desligadas saem da lateral e ficam no \"+ Mais funções\" (a página Funções, antiga Primeiros passos); um \"?\" ao lado do título de cada seção explica a tela. Quer como era? Configurações › Geral › Lateral completa",
        hub_more      = "+ Mais funções (%d)",
        hub_more_tip  = "Funções desligadas não aparecem na lateral. Clique para ver todas e ligar a que quiser.",
        hub_help      = "O que é esta tela?",
        hub_help_home = "O resumo de agora: a sessão, suas metas, missões, tarefas, equipamento e avisos. Clique num cartão para abrir a seção dele.",
        hub_help_start = "Todas as funções que vêm desligadas, num lugar só. Ligue ou desligue com um clique; ao ligar, a seção aparece na lateral.",
        hub_help_chars = "Ouro, nível, descanso e instâncias dos seus personagens neste reino. Cada um é anotado quando você entra com ele; o descanso dos outros é uma estimativa. Clique num personagem para abrir a ficha dele.",
        hub_help_timeline = "Um resumo por dia (até 90 dias): ouro da conta, de onde veio, níveis, masmorras e tempo jogado. Só conta os dias em que você jogou com o registro ligado.",
        hub_help_goals = "Metas de ouro, de nível e de itens, com quanto falta e uma estimativa pelo seu ritmo da sessão.",
        hub_help_quests = "As missões que você entregou com o registro ligado. Clique numa linha para copiar o link dela.",
        hub_help_profs = "As profissões deste personagem, o ganho na sessão e o limite do grau atual.",
        hub_help_tasks = "Suas tarefas do dia e da semana. Elas voltam a valer sozinhas no reset do jogo.",
        hub_help_notes = "Um bloco de notas da conta: até 10 anotações, para todos os personagens.",
        hub_help_keep = "Itens que você guardou para depois, com o motivo. O Farol lembra no comerciante e quando você já pode usar.",
        kit_link_tip = "Clique: abrir a ficha.",
        news_names = "Na Central, nome com uma linha embaixo abre a ficha do item ou do personagem",
        news_back = "Botão Voltar na Central: ele diz para onde volta e lembra os últimos 10 passos",
        hub_back_to = "Voltar para %s", hub_back_tip = "O Farol lembra os últimos 10 passos. Escolher uma tela na lateral começa de novo.",
        hub_help_where = "Em que personagem está cada item: bolsas, banco e o que está vestido. O banco só é anotado quando você abre o banco.",
        hub_help_reps = "Suas reputações, quanto subiu por dia e quando chega o próximo nível (uma estimativa pela média dos dias com ganho).",
        hub_help_mail = "Cartas com itens ou ouro de todos os personagens e quando expiram. Anotado só quando você abre a caixa de correio.",
        hub_help_recipes = "As receitas aprendidas de cada personagem e quem sabe fazer cada item. Anotado quando você abre a janela da profissão.",
        hub_help_shop = "O que falta para os seus planos de fabricar e metas de itens, somando o que todos os personagens têm.",
        hub_help_checklist = "As tarefas de todos os personagens numa grade. Cada um é atualizado quando você entra com ele.",
        hub_help_trades = "As profissões de todos os personagens numa tabela, quem precisa treinar e metas de profissão com ritmo.",
        hub_help_spend = "Para onde foi o seu ouro, por tipo de gasto. É uma estimativa: o Farol olha qual janela do jogo estava aberta quando o ouro diminuiu.",
        hub_help_runs = "Suas masmorras e raides: tempo, XP, ouro e saques de cada corrida (as 10 últimas).",
        hub_help_combat = "Suas últimas 50 lutas, lidas do medidor de dano do próprio jogo depois de cada luta.",
        hub_help_loot = "Os últimos itens que você saqueou, com filtros por qualidade.",
        hub_help_alarms = "Alarmes pela hora do servidor, com soneca.",
        hub_help_warnings = "O histórico dos avisos que o Farol mostrou (durabilidade, bolsas, talentos...).",
        hub_help_settings = "Barra, avisos e opções gerais. Tudo pode ser desfeito.",
        hub_help_search = "Resultados da busca: seções, opções, itens, missões, personagens e comandos. Clique para ir até o lugar.",
        hub_st_home = "a sessão de agora, metas, missões e avisos",
        hub_st_start = "%d de %d funções ligadas",
        hub_st_chars = "%d personagens neste reino", hub_st_chars_1 = "%d personagem neste reino",
        hub_st_profs = "%d profissões", hub_st_profs_1 = "%d profissão",
        hub_st_recipes = "%d receitas", hub_st_recipes_1 = "%d receita",
        hub_st_noted = "%d personagens anotados", hub_st_noted_1 = "%d personagem anotado",
        hub_st_mail = "%d cartas", hub_st_mail_1 = "%d carta",
        hub_st_reps = "%d facções", hub_st_reps_1 = "%d facção",
        hub_st_days = "%d dias anotados", hub_st_days_1 = "%d dia anotado",
        hub_st_fights = "%d lutas salvas", hub_st_fights_1 = "%d luta salva",
        hub_st_quests = "%d missões no registro deste personagem", hub_st_quests_1 = "%d missão no registro deste personagem",
        hub_st_goals = "metas de ouro, de nível e de itens",
        hub_st_runs = "%d masmorras salvas", hub_st_runs_1 = "%d masmorra salva",
        hub_st_keep = "%d itens guardados", hub_st_keep_1 = "%d item guardado",
        hub_st_ready = "prontos: %d",
        hub_st_loot = "%d saques no histórico", hub_st_loot_1 = "%d saque no histórico",
        hub_st_tasks = "diárias %d de %d · semanais %d de %d",
        hub_st_notes = "pendentes: %d de %d",
        hub_st_alarm = "próximo: %s (%s)", hub_st_noalarm = "nenhum alarme ligado",
        hub_st_warns = "%d avisos no histórico", hub_st_warns_1 = "%d aviso no histórico",
        hub_st_settings = "barra, avisos e geral",
        hub_st_search = "resultados em cartões: clique para ir ao lugar",
        hub_st_off = "desligado · nada é anotado",
        hub_tog_on    = "Ligado", hub_tog_off = "Desligado",
        hub_switch_log = "Registro",
        hub_tog_click_on  = "Clique para ligar.", hub_tog_click_off = "Clique para desligar.",
        hub_off_tip   = "Desligada: clique para ver e ligar.",
        hub_expand    = "Abrir o menu (ícones com nomes)",
        hub_foot      = "Clique num cartão para abrir a seção · tudo só leitura; nada é enviado",
        hub_session   = "Esta sessão",
        hub_session_t = "Esta sessão · %s",
        hub_gold      = "Ouro na sessão",
        hub_goldh     = "Ouro por hora",
        hub_xp        = "Experiência",
        hub_xph       = "XP por hora",
        hub_xpbar     = "XP %d%% do nível %d",
        hub_rested    = " · descansado +%d%%",
        hub_card_quests = "Missões",
        hub_card_tasks = "Tarefas e resets",
        hub_card_gear = "Equipamento e bolsas",
        hub_card_goals = "Metas", hub_goals_sub = "ritmo desta sessão", hub_goal_gold = "Ouro %s", hub_goal_level = "Nível %d",
        hub_goal_done = "alcançada", hub_goals_empty = "Nenhuma meta ainda.", hub_goals_click = "Clique aqui para criar uma.",
        hub_card_now  = "Agora", hub_now_run = "%s · desde %s", hub_row_xp = "XP", hub_row_goldr = "Ouro", hub_row_loot = "Saques",
        hub_now_alarm = "Próximo alarme", hub_now_out = "fora de masmorra ou raide", hub_now_none = "nenhum alarme ligado", hub_row_rings = "Toca",
        hub_quests_sub = "diário %d/%d", hub_row_ready = "Prontas para entregar", hub_row_value = "Valor das prontas",
        hub_value_up  = "sobe para o nível %d", hub_value_short = "nível %d: faltam %s XP",
        hub_value_off = "ligue em Configurações > Avisos", hub_tasks_sub = "até o reset",
        hub_row_daily_n = "Diárias %d/%d", hub_row_weekly_n = "Semanais %d/%d", hub_tasks_empty = "Nenhuma tarefa ainda.", hub_tasks_click = "Clique aqui para criar uma.",
        hub_bags_used = "%d/%d ocupados", hub_card_remind = "Avisos e lembretes", hub_row_notes2 = "Anotações pendentes",
        hub_row_keep2 = "Itens guardados", hub_xp_next = " · próximo nível em ~%s",
        hub_card_chars = "Personagens e profissões",
        hub_row_log   = "Diário",
        hub_row_done  = "Concluídas",
        hub_row_tasks = "Tarefas",
        hub_row_durab = "Durabilidade",
        hub_row_bags  = "Bolsas",
        hub_row_junk  = "Lixo",
        hub_row_hearth = "Pedra",
        hub_row_last  = "Último aviso",
        hub_row_none  = "nenhum aviso recente",
        hub_row_gold  = "Ouro da conta (este reino)",
        hub_row_count = "Personagens anotados",
        hub_none      = "--",
        hub_chars_head = "Personagens deste reino (ouro e nível anotados ao sair)",
        hub_chars_empty = "Nenhum personagem anotado ainda: o ouro e o nível de cada um são anotados quando você sai do jogo.",
        hub_chars_row = "%s (%d)",
        hub_chars_you = " — você",
        hub_forget_tip = "Esquecer este personagem (por exemplo, se você o excluiu do jogo). Pede confirmação.",
        hub_forget_ask = "Esquecer %s? Isto some do Farol:",
        hub_forget_note = "Dá para desfazer até você sair do jogo. Saques, combates e metas ficam no arquivo do personagem (pasta WTF).",
        hub_forget_yes = "Esquecer", hub_forget_cancel = "Cancelar", hub_forget_undo = "Desfazer",
        hub_forget_gold = "ouro %s", hub_forget_level = "nível %d", hub_forget_rest = "descanso",
        hub_forget_goldw = "ouro",
        hub_forget_locks = "%d instâncias", hub_forget_locks_1 = "%d instância", hub_forget_bind = "Pedra de Regresso",
        hub_forget_profile = "perfil de barras", hub_forget_quests = "%d missões concluídas", hub_forget_quests_1 = "%d missão concluída",
        hub_forgot_title = "%s esquecido. Desfazer devolve tudo:",
        hub_stale_title = "%d personagens não aparecem há mais de 90 dias.",
        hub_stale_title_1 = "%d personagem não aparece há mais de 90 dias.",
        hub_stale_text = "Se você excluiu algum do jogo, clique no X vermelho da linha para esquecê-lo. O Farol nunca apaga nada sozinho.",
        hub_stale_ago = "há %d meses",
        news_forget   = "Personagens: esqueça um personagem que você excluiu do jogo pelo X da linha, com confirmação e Desfazer (/farol central)",
        hub_level     = "Nível %d",
        hub_rank1 = "Aprendiz", hub_rank2 = "Artífice", hub_rank3 = "Perito", hub_rank4 = "Artesão", hub_rank5 = "Mestre",
        hub_limit     = "seu limite %d",
        hub_at_limit  = "no limite",
        hub_to_limit  = "faltam %d para o limite",
        hub_this_session = "Nesta sessão",
        hub_next_step = "Próximo passo",
        hub_train     = "procure um instrutor para treinar %s",
        hub_points    = "pontos",
        hub_per_hour  = "~%d por hora",
        hub_no_change = "sem mudança",
        hub_chars_title = "Personagens deste reino",
        hub_col_char  = "PERSONAGEM", hub_col_level = "NÍVEL", hub_col_gold = "OURO", hub_col_rest = "DESCANSO",
        hub_col_bind  = "PEDRA DE REGRESSO", hub_col_seen = "VISTO",
        hub_now       = "agora",
        hub_rest_full = "cheio (%d%%)",
        hub_locks_title = "Instâncias salvas",
        hub_locks_none = "nenhuma instância salva anotada",
        hub_bosses    = "%d de %d chefes",
        hub_resets_in = "reseta em %s",
        hub_rest_title = "Descanso",
        hub_rest_note = "estimado pelas regras do estilo clássico",
        hub_rest_ready = "descanso cheio: pronto para upar",
        hub_rest_eta  = "%d%% · cheio em ~%s",
        hub_rest_none = "nenhum outro personagem com descanso anotado",
        hub_profs_head = "Suas profissões (nível / limite do treinamento)",
        hub_profs_empty = "Nenhuma profissão encontrada.",
        hub_on        = "Central do Farol ligada: as janelas do Farol abrem dentro dela. /farol central off volta às janelas soltas.",
        hub_off       = "janelas soltas: cada janela do Farol abre sozinha.",
        hub_usage     = "uso: /farol central || /farol central on||off || /farol central funcoes || /farol central comandos || /farol central tamanho 70-130 || /farol central visual on||off || /farol central lateral todas||ligadas || /farol central inicio editar||padrao||cheios||finos",
        hub_nav_all   = "Lateral completa: todas as seções aparecem na lateral.",
        hub_nav_compact = "Lateral enxuta: as funções desligadas ficam no \"+ Mais funções\".",
        hub_size_tip  = "Arraste para aumentar ou diminuir a Central (agora: %d%%). Duplo clique volta a 100%%.",
        hub_look      = "Central moderna",
        hub_look_tip  = "Cantos arredondados, ícones novos e botões, interruptores e caixas de texto próprios em todas as telas. A alça no canto de baixo muda o tamanho da janela. Desligado = Central clássica.",
        hub_look_on   = "Central moderna ligada: puxe a alça no canto de baixo para mudar o tamanho da Central. Para voltar: o mesmo interruptor na Início ou /farol central visual off.",
        hub_look_off  = "Central moderna desligada: de volta à Central clássica, de moldura fixa.",
        hub_look_usage = "uso: /farol central visual on || off",
        hub_text      = "Letra %d%%",
        hub_text_tip  = "Tamanho da letra da Central (70%% a 130%%). O tamanho da janela é na alça do canto de baixo.",
        hub_size_tip_new = "Arraste para mudar o tamanho da Central (agora: %d x %d). Os cartões da Início se reorganizam. Duplo clique volta ao tamanho padrão.",
        hub_size_set  = "tamanho da Central: %d%%.",
        hub_size_usage = "uso: /farol central tamanho 70-130 (porcentagem; 100 = normal)",
        opt_hub       = "Central (desligado: janelas soltas)",
        opt_hub_ask   = "Clique de novo: volta às janelas soltas",
        news_gentab = "Aba Geral na Central com um assunto por cartão, perfil em dois botões que dizem o que muda e uma linha do que faz cada botão de Restaurar e apagar",
        news_newlook = "Central moderna (desligada): cantos arredondados, ícones novos e a Início que se adapta ao tamanho da janela — ligue no interruptor da Início",
        news_newlook_all = "Central moderna em todas as telas: quadros arredondados, botões próprios, interruptores e caixas de texto novas (desligado para quem já usa — ligue no interruptor da Início)",
        news_toolstab = "Aba Ferramentas na Central nos grupos da lateral, com ícone e o estado de agora de cada uma; as desligadas ficam apagadas e abrem a tela com o Ligar",
        news_warntab = "Aba Avisos mais amigável na Central: escolha rápida que diz o que faz, \"N de M ligados\", limites que se leem como frase e as pausas numa linha",
        news_settings = "Configurações mais amigáveis na Central: abas com ícone, \"Qual barra você está editando?\", pacotes que dizem o que ligam, \"N de M ligados\" em cada cartão e só apagar em vermelho",
        news_hubhead = "Cabeçalho igual em toda seção da Central: nome, estado e, nas seções com registro, o interruptor e o apagar sempre no mesmo lugar",
        news_hubbuttons = "Botões mais claros na Central: interruptor dourado para ligar/desligar (Primeiros passos e seções com registro); apagar em vermelho com ⚠",
        news_hubgroups = "Barra lateral da Central em grupos (Personagens, Progresso, Itens, Dia a dia); funções desligadas aparecem apagadas, com \"off\"",
        news_hubside  = "Central mais limpa: o botão de seta embaixo do menu recolhe a barra lateral (só os ícones); idioma e janelas soltas ficam em Configurações › Geral",
        help_hub      = "  /farol central       - Central do Farol: todas as janelas num painel só (off = janelas soltas)",
        news_hub      = "Central do Farol: um painel com barra lateral e um resumo em cartões; as janelas abrem dentro dela (/farol central)",
    },
    en = {
        hub_title     = "Farol",
        hub_home      = "Home",
        hub_chars     = "Characters",
        hub_goals     = "Goals",
        hub_quests    = "Quests",
        hub_nav_timeline = "Gold and progress",
        hub_tab_profs = "This character", hub_tab_trades = "All characters",
        hub_tab_tasks = "This character", hub_tab_checklist = "All characters",
        hub_short_profs = "This", hub_short_checklist = "Checklist", hub_short_trades = "All",
        news_families = "Sister screens together in the hub: Professions, Tasks and Gold and progress now have tabs, and the side bar is shorter",
        hub_profs     = "Professions",
        hub_tasks     = "Tasks",
        hub_notes     = "Notes",
        hub_keep      = "Kept items",
        hub_runs      = "Dungeons",
        hub_loot      = "Loot",
        hub_alarms    = "Alarms",
        hub_warnings  = "Warnings",
        hub_settings  = "Settings",
        hub_summary   = "Summary now",
        hub_collapse  = "Collapse the menu (icons only)",
        hub_grp_chars = "Characters", hub_grp_progress = "Progress", hub_grp_items = "Items", hub_grp_day = "Day to day",
        hub_tag_off   = "off",
        hub_tag_new   = "new",
        hub_edit      = "Edit Home",
        hub_edit_done = "Done",
        hub_edit_reset = "Back to default",
        hub_edit_full = "Full-size empty cards",
        hub_edit_full_tip = "On: a card with nothing to show keeps its normal size. Off: it becomes slim, after the others.",
        hub_edit_hint = "Switch = show or hide the card; arrows = change the order. Nothing is deleted.",
        hub_edit_show = "Show this card on Home",
        hub_edit_shown = "On Home",
        hub_edit_hidden = "Hidden",
        hub_edit_move = "change the order",
        hub_edit_off  = "Off",
        hub_edit_turnon = "Turn this feature on and show its card on Home",
        hub_edit_noroom = "No room: hide another",
        hub_thin_goals = "Click to create a goal.",
        hub_thin_now = "No dungeon or alarm right now.",
        hub_thin_week = "No days recorded yet.",
        hub_thin_who = "Nobody has anything waiting.",
        hub_thin_records = "No records yet.",
        news_homeall  = "Edit Home now covers every card: Your week, Who to play next, Records and Characters can move too, and you can turn on the ones that are off right there",
        hub_home_on   = "Home: empty cards are slim.",
        hub_home_full = "Home: empty cards are full size.",
        hub_home_reset = "Home: cards, order and size are back to default.",
        news_home     = "Home your way: \"Edit Home\" hides cards and changes their order; empty cards are slim (Edit Home > Full-size empty cards brings back the old way)",
        news_easy     = "Easier hub: features that are off leave the side bar and wait in \"+ More features\" (the Features page, formerly Getting started); a \"?\" next to each section title explains the screen. Prefer it as before? Settings > General > Full side bar",
        hub_more      = "+ More features (%d)",
        hub_more_tip  = "Features that are off don't show in the side bar. Click to see them all and turn on the ones you want.",
        hub_help      = "What is this screen?",
        hub_help_home = "Right now at a glance: the session, your goals, quests, tasks, gear and warnings. Click a card to open its section.",
        hub_help_start = "Every feature that starts off, in one place. Turn each on or off with one click; once on, its section shows in the side bar.",
        hub_help_chars = "Gold, level, rest and lockouts of your characters on this realm. Each is noted when you log in with it; the others' rest is an estimate. Click a character to open its sheet.",
        hub_help_timeline = "One summary per day (up to 90 days): account gold, where it came from, levels, dungeons and time played. Only days you played with it on count.",
        hub_help_goals = "Gold, level and item goals, with how much is left and an estimate from this session's pace.",
        hub_help_quests = "The quests you turned in with the log on. Click a row to copy its link.",
        hub_help_profs = "This character's professions, this session's gain and the current rank's cap.",
        hub_help_tasks = "Your daily and weekly tasks. They come back on their own at the game's reset.",
        hub_help_notes = "An account-wide notepad: up to 10 notes, for every character.",
        hub_help_keep = "Items you kept for later, with the reason. Farol reminds you at vendors and when you can use them.",
        kit_link_tip = "Click: open the sheet.",
        news_names = "In the hub, a name with a line under it opens the item sheet or the character sheet",
        news_back = "Back button in the hub: it says where it goes back to and remembers the last 10 steps",
        hub_back_to = "Back to %s", hub_back_tip = "Farol remembers the last 10 steps. Picking a screen on the side bar starts over.",
        hub_help_where = "Which character has each item: bags, bank and what they wear. The bank is only noted when you open it.",
        hub_help_reps = "Your reputations, how much they went up per day and when the next level comes (an estimate from the average of days with gains).",
        hub_help_mail = "Letters with items or gold on every character and when they expire. Only noted when you open the mailbox.",
        hub_help_recipes = "Each character's learned recipes and who can make each item. Noted when you open the profession window.",
        hub_help_shop = "What's missing for your crafting plans and item goals, adding up what every character has.",
        hub_help_checklist = "Every character's tasks in one grid. Each one is updated when you log in with it.",
        hub_help_trades = "Every character's professions in one table, who needs training and profession goals with a pace.",
        hub_help_spend = "Where your gold went, by kind of spending. It's an estimate: Farol looks at which game window was open when your gold went down.",
        hub_help_runs = "Your dungeons and raids: time, XP, gold and loot of each run (the last 10).",
        hub_help_combat = "Your last 50 fights, read from the game's own damage meter after each fight.",
        hub_help_loot = "The last items you looted, with quality filters.",
        hub_help_alarms = "Alarms by server time, with snooze.",
        hub_help_warnings = "The history of warnings Farol showed (durability, bags, talents...).",
        hub_help_settings = "Bar, warnings and general options. Everything can be undone.",
        hub_help_search = "Search results: sections, options, items, quests, characters and commands. Click to go there.",
        hub_st_home = "this session, goals, quests and warnings",
        hub_st_start = "%d of %d features on",
        hub_st_chars = "%d characters on this realm", hub_st_chars_1 = "%d character on this realm",
        hub_st_profs = "%d professions", hub_st_profs_1 = "%d profession",
        hub_st_recipes = "%d recipes", hub_st_recipes_1 = "%d recipe",
        hub_st_noted = "%d characters noted", hub_st_noted_1 = "%d character noted",
        hub_st_mail = "%d letters", hub_st_mail_1 = "%d letter",
        hub_st_reps = "%d factions", hub_st_reps_1 = "%d faction",
        hub_st_days = "%d days noted", hub_st_days_1 = "%d day noted",
        hub_st_fights = "%d fights saved", hub_st_fights_1 = "%d fight saved",
        hub_st_quests = "%d quests recorded for this character", hub_st_quests_1 = "%d quest recorded for this character",
        hub_st_goals = "gold, level and item goals",
        hub_st_runs = "%d dungeon runs saved", hub_st_runs_1 = "%d dungeon run saved",
        hub_st_keep = "%d items kept", hub_st_keep_1 = "%d item kept",
        hub_st_ready = "ready: %d",
        hub_st_loot = "%d loots in the history", hub_st_loot_1 = "%d loot in the history",
        hub_st_tasks = "daily %d of %d · weekly %d of %d",
        hub_st_notes = "pending: %d of %d",
        hub_st_alarm = "next: %s (%s)", hub_st_noalarm = "no alarm on",
        hub_st_warns = "%d warnings in the history", hub_st_warns_1 = "%d warning in the history",
        hub_st_settings = "bar, warnings and general",
        hub_st_search = "results in cards: click to go there",
        hub_st_off = "off · nothing is noted",
        hub_tog_on    = "On", hub_tog_off = "Off",
        hub_switch_log = "Recording",
        hub_tog_click_on  = "Click to turn on.", hub_tog_click_off = "Click to turn off.",
        hub_off_tip   = "Off: click to see it and turn it on.",
        hub_expand    = "Expand the menu (icons with names)",
        hub_foot      = "Click a card to open its section · read-only; nothing is sent",
        hub_session   = "This session",
        hub_session_t = "This session · %s",
        hub_gold      = "Session gold",
        hub_goldh     = "Gold per hour",
        hub_xp        = "Experience",
        hub_xph       = "XP per hour",
        hub_xpbar     = "XP %d%% of level %d",
        hub_rested    = " · rested +%d%%",
        hub_card_quests = "Quests",
        hub_card_tasks = "Tasks and resets",
        hub_card_gear = "Gear and bags",
        hub_card_goals = "Goals", hub_goals_sub = "pace of this session", hub_goal_gold = "Gold %s", hub_goal_level = "Level %d",
        hub_goal_done = "reached", hub_goals_empty = "No goals yet.", hub_goals_click = "Click here to create one.",
        hub_card_now  = "Now", hub_now_run = "%s · since %s", hub_row_xp = "XP", hub_row_goldr = "Gold", hub_row_loot = "Loot",
        hub_now_alarm = "Next alarm", hub_now_out = "not in a dungeon or raid", hub_now_none = "no alarm on", hub_row_rings = "Rings",
        hub_quests_sub = "log %d/%d", hub_row_ready = "Ready to turn in", hub_row_value = "Value of ready ones",
        hub_value_up  = "reaches level %d", hub_value_short = "level %d: %s XP short",
        hub_value_off = "turn on in Settings > Warnings", hub_tasks_sub = "until reset",
        hub_row_daily_n = "Daily %d/%d", hub_row_weekly_n = "Weekly %d/%d", hub_tasks_empty = "No tasks yet.", hub_tasks_click = "Click here to create one.",
        hub_bags_used = "%d/%d used", hub_card_remind = "Warnings and reminders", hub_row_notes2 = "Pending notes",
        hub_row_keep2 = "Kept items", hub_xp_next = " · next level in ~%s",
        hub_card_chars = "Characters and professions",
        hub_row_log   = "Quest log",
        hub_row_done  = "Completed",
        hub_row_tasks = "Tasks",
        hub_row_durab = "Durability",
        hub_row_bags  = "Bags",
        hub_row_junk  = "Junk",
        hub_row_hearth = "Hearthstone",
        hub_row_last  = "Last warning",
        hub_row_none  = "no recent warning",
        hub_row_gold  = "Account gold (this realm)",
        hub_row_count = "Characters noted",
        hub_none      = "--",
        hub_chars_head = "Characters on this realm (gold and level noted when you log out)",
        hub_chars_empty = "No characters noted yet: each one's gold and level are noted when you log out.",
        hub_chars_row = "%s (%d)",
        hub_chars_you = " — you",
        hub_forget_tip = "Forget this character (for example, if you deleted it in the game). Asks to confirm.",
        hub_forget_ask = "Forget %s? This leaves Farol:",
        hub_forget_note = "You can undo it until you log out. Loot, fights and goals stay in the character's own file (WTF folder).",
        hub_forget_yes = "Forget", hub_forget_cancel = "Cancel", hub_forget_undo = "Undo",
        hub_forget_gold = "gold %s", hub_forget_level = "level %d", hub_forget_rest = "rested XP",
        hub_forget_goldw = "gold",
        hub_forget_locks = "%d instances", hub_forget_locks_1 = "%d instance", hub_forget_bind = "Hearthstone",
        hub_forget_profile = "bar profile", hub_forget_quests = "%d completed quests", hub_forget_quests_1 = "%d completed quest",
        hub_forgot_title = "%s forgotten. Undo puts everything back:",
        hub_stale_title = "%d characters have not been seen for over 90 days.",
        hub_stale_title_1 = "%d character has not been seen for over 90 days.",
        hub_stale_text = "If you deleted one in the game, click the red X on its row to forget it. Farol never deletes anything by itself.",
        hub_stale_ago = "%d months ago",
        news_forget   = "Characters: forget a character you deleted in the game with the X on its row, with a confirmation and Undo (/farol hub)",
        hub_level     = "Level %d",
        hub_rank1 = "Apprentice", hub_rank2 = "Journeyman", hub_rank3 = "Expert", hub_rank4 = "Artisan", hub_rank5 = "Master",
        hub_limit     = "your limit %d",
        hub_at_limit  = "at the limit",
        hub_to_limit  = "%d to the limit",
        hub_this_session = "This session",
        hub_next_step = "Next step",
        hub_train     = "find a trainer to learn %s",
        hub_points    = "points",
        hub_per_hour  = "~%d per hour",
        hub_no_change = "no change",
        hub_chars_title = "Characters on this realm",
        hub_col_char  = "CHARACTER", hub_col_level = "LEVEL", hub_col_gold = "GOLD", hub_col_rest = "RESTED",
        hub_col_bind  = "HEARTHSTONE", hub_col_seen = "SEEN",
        hub_now       = "now",
        hub_rest_full = "full (%d%%)",
        hub_locks_title = "Saved instances",
        hub_locks_none = "no saved instances noted",
        hub_bosses    = "%d of %d bosses",
        hub_resets_in = "resets in %s",
        hub_rest_title = "Rested XP",
        hub_rest_note = "estimated with the classic-style rules",
        hub_rest_ready = "fully rested: ready to level",
        hub_rest_eta  = "%d%% · full in ~%s",
        hub_rest_none = "no other character with rested XP noted",
        hub_profs_head = "Your professions (level / training limit)",
        hub_profs_empty = "No professions found.",
        hub_on        = "Farol hub on: Farol windows open inside it. /farol hub off goes back to separate windows.",
        hub_off       = "separate windows: each Farol window opens on its own.",
        hub_usage     = "usage: /farol hub || /farol hub on||off || /farol hub features || /farol hub commands || /farol hub size 70-130 || /farol hub visual on||off || /farol hub sidebar all||compact || /farol hub home edit||default||full||slim",
        hub_nav_all   = "Full side bar: every section shows in the side bar.",
        hub_nav_compact = "Compact side bar: features that are off stay in \"+ More features\".",
        hub_size_tip  = "Drag to make the hub bigger or smaller (now: %d%%). Double-click goes back to 100%%.",
        hub_look      = "Modern hub",
        hub_look_tip  = "Rounded corners, new icons and its own buttons, switches and text boxes on every screen. The handle in the bottom corner changes the window size. Off = classic hub.",
        hub_look_on   = "Modern hub on: drag the handle in the bottom corner to change the hub size. To go back: the same switch on Home or /farol hub visual off.",
        hub_look_off  = "Modern hub off: back to the classic hub, with a fixed frame.",
        hub_look_usage = "usage: /farol hub visual on || off",
        hub_text      = "Text %d%%",
        hub_text_tip  = "Text size of the hub (70%% to 130%%). The window size is on the handle in the bottom corner.",
        hub_size_tip_new = "Drag to change the hub size (now: %d x %d). The Home cards rearrange. Double-click goes back to the default size.",
        hub_size_set  = "hub size: %d%%.",
        hub_size_usage = "usage: /farol hub size 70-130 (percent; 100 = normal)",
        opt_hub       = "Hub (off: separate windows)",
        opt_hub_ask   = "Click again: back to separate windows",
        news_gentab = "General tab in the hub with one subject per card, profile as two buttons that say what changes and a line on what each Restore and delete button does",
        news_newlook = "Modern hub (off): rounded corners, new icons and a Home page that adapts to the window size — turn it on with the switch on Home",
        news_newlook_all = "Modern hub on every screen: rounded panels, Farol's own buttons, switches and new text boxes (off if you already use Farol — turn it on with the switch on Home)",
        news_toolstab = "Tools tab in the hub in the sidebar groups, with each tool's icon and current state; the ones turned off are dimmed and open the screen with Turn on",
        news_warntab = "Friendlier Warnings tab in the hub: a quick choice that says what it does, \"N of M on\", limits that read as a sentence and breaks on one line",
        news_settings = "Friendlier settings in the hub: tabs with icons, \"Which bar are you editing?\", packs that say what they turn on, \"N of M on\" on every card and only deleting in red",
        news_hubhead = "The same header on every hub section: name, state and, in sections that record, the switch and the clear button always in the same place",
        news_hubbuttons = "Clearer hub buttons: a gold switch to turn things on/off (Getting started and sections that record); deleting in red with ⚠",
        news_hubgroups = "Hub side bar in groups (Characters, Progress, Items, Day to day); features that are off show dimmed, with \"off\"",
        news_hubside  = "Cleaner hub: the arrow button under the menu collapses the sidebar (icons only); language and separate windows are in Settings › General",
        help_hub      = "  /farol hub           - Farol hub: every window in one panel (off = separate windows)",
        news_hub      = "Farol hub: one panel with a side bar and a summary in cards; the windows open inside it (/farol hub)",
    },
}
for lang, entries in pairs(STRINGS) do
    for key, value in pairs(entries) do ns.STRINGS[lang][key] = value end
end

local function T(key) return ns.T(key) end
local function Print(msg) ns.Print(msg) end
local function DB() return ns.GetDB and ns.GetDB() end

local function Fill(texture, r, g, b, a)
    if texture.SetColorTexture then texture:SetColorTexture(r, g, b, a) else texture:SetTexture(r, g, b, a) end
end

local function Num(value, low, high)
    if type(value) ~= "number" or value ~= value or value < low or value > high then return nil end
    if ns.IsSecret and ns.IsSecret(value) then return nil end
    return value
end

---------------------------------------------------------------------------
-- Seções (ordem da barra lateral). page = página própria; frame/open = janela de sempre, encaixada.
---------------------------------------------------------------------------

local SECTIONS = {
    { key = "home", icon = "Interface\\Icons\\INV_Misc_Map_01", page = true },
    { key = "start", icon = "Interface\\Icons\\INV_Misc_Book_09", page = true }, -- Primeiros passos (3.36, Start.lua)
    { key = "chars", icon = "Interface\\Icons\\INV_Misc_Coin_01", page = true },
    { key = "timeline", icon = "Interface\\Icons\\INV_Misc_Coin_03", frame = "FarolTimeline", open = function() ns.Timeline.ToggleWindow() end }, -- 3.38
    { key = "goals", icon = "Interface\\Icons\\Ability_Hunter_SniperShot", frame = "FarolGoals", open = function() ns.Goals.ToggleWindow() end },
    { key = "quests", icon = "Interface\\Icons\\INV_Misc_Book_08", frame = "FarolCompleted", open = function() ns.Completed.ToggleWindow() end },
    { key = "profs", icon = "Interface\\Icons\\Trade_Mining", page = true },
    { key = "tasks", icon = "Interface\\Icons\\INV_Scroll_03", frame = "FarolTasks", open = function() ns.Tasks.ToggleWindow() end },
    { key = "notes", icon = "Interface\\Icons\\INV_Misc_Note_02", frame = "FarolNotes", open = function() ns.Notes.ToggleWindow() end },
    { key = "keep", icon = "Interface\\Icons\\INV_Box_01", frame = "FarolKeep", open = function() ns.Keep.ToggleWindow() end },
    { key = "where", icon = "Interface\\Icons\\INV_Misc_Spyglass_02", frame = "FarolWhere", open = function() ns.Where.ToggleWindow() end }, -- 3.39
    { key = "reps", icon = "Interface\\Icons\\INV_Misc_Ribbon_01", frame = "FarolRep", open = function() ns.Reputation.ToggleWindow() end }, -- 3.41
    { key = "mail", icon = "Interface\\Icons\\INV_Letter_02", frame = "FarolMail", open = function() ns.Mail.ToggleWindow() end }, -- 3.42
    { key = "recipes", icon = "Interface\\Icons\\INV_Misc_Book_11", frame = "FarolRecipes", open = function() ns.Recipes.ToggleWindow() end }, -- 3.43
    { key = "shop", icon = "Interface\\Icons\\INV_Misc_Bag_08", frame = "FarolShop", open = function() ns.Shop.ToggleWindow() end }, -- 3.62
    { key = "checklist", icon = "Interface\\Icons\\INV_Misc_Note_04", frame = "FarolChecklist", open = function() ns.Checklist.ToggleWindow() end }, -- 3.65
    { key = "trades", icon = "Interface\\Icons\\Trade_BlackSmithing", frame = "FarolTrades", open = function() ns.Trades.ToggleWindow() end }, -- 3.66
    { key = "spend", icon = "Interface\\Icons\\INV_Misc_Coin_04", frame = "FarolSpend", open = function() ns.Spend.ToggleWindow() end }, -- 3.68
    { key = "perf", icon = "Interface\\Icons\\INV_Gizmo_02", frame = "FarolPerf", open = function() ns.Perf.ToggleWindow() end }, -- 3.88
    { key = "runs", icon = "Interface\\Icons\\INV_Misc_Key_03", frame = "FarolRuns", open = function() ns.Runs.ToggleWindow() end },
    { key = "combat", icon = "Interface\\Icons\\Ability_DualWield", frame = "FarolCombat", open = function() ns.Combat.ToggleWindow() end },
    { key = "loot", icon = "Interface\\Icons\\INV_Misc_Bag_10", frame = "FarolLoot", open = function() ns.Loot.ToggleWindow() end },
    { key = "alarms", icon = "Interface\\Icons\\INV_Misc_PocketWatch_01", frame = "FarolAlarms", open = function() ns.Alarm.ToggleWindow() end },
    { key = "warnings", icon = "Interface\\Icons\\INV_Misc_Note_06", frame = "FarolWarnHistory", open = function() ns.Warnings.ToggleHistory() end },
    { key = "settings", icon = "Interface\\Icons\\INV_Misc_Gear_01", frame = "FarolOptions", open = function() ns.OpenOptions("bar") end },
}
Hub.SECTIONS = SECTIONS
-- Barra lateral em grupos (3.45, aprovado pelo dono): a ordem aqui é a da tela; Configurações fica presa no pé.
-- (SECTIONS continua na ordem de sempre: a Busca e os testes contam com ela.)
Hub.NAV_GROUPS = {
    { false, { "home", "start" } },
    { "hub_grp_chars", { "chars", "profs", "reps", "timeline" } },
    { "hub_grp_progress", { "goals", "quests", "runs", "combat" } },
    { "hub_grp_items", { "where", "keep", "loot", "mail" } },
    { "hub_grp_day", { "tasks", "notes", "alarms", "warnings", "perf" } },
}
Hub.PINNED = "settings"
-- Telas irmãs (3.78, aprovado pelo dono): um botão na lateral (a 1ª chave) e uma aba por seção no alto da tela. As
-- chaves das seções não mudaram: Busca, comandos, clique na barra e cartões continuam abrindo direto na aba certa.
-- O nome do botão é hub_nav_<chave> (se existir) ou hub_<chave>; o da aba, hub_tab_<chave> ou hub_<chave>.
Hub.FAMILY = { profs = { "profs", "trades", "recipes", "shop" }, tasks = { "tasks", "checklist" },
    timeline = { "timeline", "spend" } }
local LEADER = {}
for leader, list in pairs(Hub.FAMILY) do for _, key in ipairs(list) do LEADER[key] = leader end end
function Hub.Leader(key) return LEADER[key] or key end
local function Named(prefix, key)
    local strings = ns.STRINGS.en
    return T(strings[prefix .. key] and prefix .. key or "hub_" .. key)
end
function Hub.NavName(key) return Named("hub_nav_", key) end
function Hub.TabName(key) return Named("hub_tab_", key) end
-- Seções de funções com interruptor: desligada = apagada na lateral (continua clicável; a seção mostra o "Ligar").
Hub.OFF_OPTION = { timeline = "timeline", quests = "questRecord", reps = "repLog", mail = "mailLog",
    recipes = "recipeLog", shop = "recipeLog", combat = "combatLog", checklist = "checklist",
    trades = "tradeLog", spend = "spendLog", perf = "perfLog" }
local BY_KEY, BY_FRAME = {}, {}
for _, section in ipairs(SECTIONS) do
    BY_KEY[section.key] = section
    if section.frame then BY_FRAME[section.frame] = section end
end

function Hub.IsOff(key)
    local option, db = Hub.OFF_OPTION[key], DB()
    return option ~= nil and db ~= nil and db[option] ~= true
end

-- O botão da lateral só conta como desligado (ou novo) pelas abas dele: desligado = todas desligadas.
function Hub.NavOff(key)
    for _, tab in ipairs(Hub.FAMILY[key] or { key }) do if not Hub.IsOff(tab) then return false end end
    return true
end

function Hub.Enabled()
    local db = DB()
    return db and db.hub == true or false
end

-- Visual novo (3.53; 3.54 em todas as telas): db.hubNew, ligado só em instalação nova (aprovado pelo dono; quem
-- atualiza recebe desligado, regra 8). Só vale com a Central ligada.
function Hub.New()
    local db = DB()
    return Hub.Enabled() and db ~= nil and db.hubNew == true
end

-- Tamanho de referência da área dos dados (o visual de sempre). No visual novo a janela muda de tamanho de verdade:
-- a Início se reorganiza em colunas e as outras telas (ainda no visual de sempre) acompanham com zoom.
local BASE_W = WIDTH - SIDE_W - 24
Hub.CARD_MIN, Hub.GAP = 248, 10
Hub.SIZE_MAX_W, Hub.SIZE_MAX_H = 1800, 1200
function Hub.HomeCols(w)
    if w >= 4 * Hub.CARD_MIN + 3 * Hub.GAP then return 4 elseif w >= 3 * Hub.CARD_MIN + 2 * Hub.GAP then return 3 end
    return 2
end
-- Altura que a Início precisa no visual novo: "Esta sessão" + linhas de cartões + Personagens e profissões.
-- 3.61: com o cartão "Sua semana" ligado a Início tem 7 cartões.
function Hub.WeekOn()
    local db = DB()
    return db ~= nil and db.weekCard == true and ns.Timeline ~= nil
end
-- 3.63: e com "Quem jogar agora", mais um.
function Hub.WhoOn()
    local db = DB()
    return db ~= nil and db.whoCard == true and ns.Who ~= nil
end
-- 3.64: e com os Recordes pessoais, mais um.
function Hub.RecOn()
    local db = DB()
    return db ~= nil and db.recordLog == true and ns.Records ~= nil
end
-- 3.71: todos os cartões (os 6, Sua semana, Quem jogar agora, Recordes e Personagens) numa grade só.
Hub.HOME_EXTRA = {
    week = { on = Hub.WeekOn, set = function(v) ns.Timeline.SetWeek(v) end },
    who = { on = Hub.WhoOn, set = function(v) ns.Who.SetEnabled(v) end },
    records = { on = Hub.RecOn, set = function(v) ns.Records.SetEnabled(v) end },
}
function Hub.HomeOff(key) -- cartão de uma função desligada
    local extra = Hub.HOME_EXTRA[key]
    return extra ~= nil and not extra.on()
end
-- Quantos cartões aparecem (ligados e não escondidos) e qual é o último da ordem.
function Hub.HomeCount()
    local cfg, n, last = Hub.HomeCfg(), 0, nil
    for _, key in ipairs(cfg.order) do
        if not cfg.hide[key] and not Hub.HomeOff(key) then n = n + 1; last = key end
    end
    return n, last
end
Hub.HOME_ROW, Hub.HOME_STRIP, Hub.HOME_EDIT_ROW = 142, 100, 94 -- alturas na Central moderna
function Hub.HomeNeed(cols)
    local top = (cols >= 3 and 116 or 154) + Hub.GAP + (ns.News and ns.News.StripHeight() or 0) -- 3.89: faixa de novidades
    local n, last = Hub.HomeCount()
    local rows = math.ceil(n / cols)
    local need = top + rows * (Hub.HOME_ROW + Hub.GAP) - Hub.GAP
    -- Personagens sozinho na última linha fica mais baixo (só 3 linhas de texto)
    if last == "chars" and (n - 1) % cols == 0 then need = need - Hub.HOME_ROW + Hub.HOME_STRIP end
    -- nunca menor que o "Editar Início", que mostra todos os cartões (baixinhos)
    return math.max(need, top + math.ceil(#Hub.HOME_KEYS / cols) * (Hub.HOME_EDIT_ROW + Hub.GAP) - Hub.GAP)
end
-- Início do seu jeito (3.70, aprovado pelo dono): ordem e cartões escondidos (FarolDB.homeCards, validado) e cartões
-- vazios finos (vale para todos; db.homeFull = "cartões vazios inteiros" volta ao de antes). Nada é apagado.
-- 3.71: a ordem salva na 3.70 (6 cartões) continua valendo; os outros entram no fim.
Hub.HOME_KEYS = { "goals", "now", "quests", "tasks", "gear", "remind", "week", "who", "records", "chars" }
Hub.HOME_HIDE = {}
for _, key in ipairs(Hub.HOME_KEYS) do Hub.HOME_HIDE[key] = true end
function Hub.SanitizeHome(saved)
    local out = { hide = {}, order = {} }
    if type(saved) ~= "table" then saved = {} end
    if type(saved.hide) == "table" then
        for key in pairs(Hub.HOME_HIDE) do if saved.hide[key] == true then out.hide[key] = true end end
    end
    local seen, order = {}, type(saved.order) == "table" and saved.order or {}
    for i = 1, #Hub.HOME_KEYS do -- índice fixo: no máximo 10, sem repetir, só chaves conhecidas
        local key = order[i]
        if type(key) == "string" and Hub.HOME_HIDE[key] and not seen[key] then
            seen[key] = true; out.order[#out.order + 1] = key
        end
    end
    for _, key in ipairs(Hub.HOME_KEYS) do if not seen[key] then out.order[#out.order + 1] = key end end
    return out
end
function Hub.HomeCfg()
    local db = DB()
    if not db then return Hub.SanitizeHome(nil) end
    if type(db.homeCards) ~= "table" or type(db.homeCards.hide) ~= "table" or type(db.homeCards.order) ~= "table" then
        db.homeCards = Hub.SanitizeHome(db.homeCards)
    end
    return db.homeCards
end
function Hub.HomeHidden(key) return Hub.HomeCfg().hide[key] == true end
function Hub.HomeFull() local db = DB() return db ~= nil and db.homeFull == true end
Hub.homeEdit = false -- só na sessão
function Hub.HomeChanged()
    local frame = Hub.Frame and Hub.Frame()
    local page = frame and frame.pages and frame.pages.home
    if not page then return end
    page.farolEmptySig = nil
    for _, card in ipairs(page.cards or {}) do card.farolHomeSig = nil end
    if Hub.New() then pcall(Hub.ApplySize) return end -- a altura mínima da janela depende dos cartões
    pcall(Hub.LayoutHome, page)
    if page:IsShown() and Hub.RefreshHome then pcall(Hub.RefreshHome, page) end
end
function Hub.SetHomeEdit(value) Hub.homeEdit = value and true or false; Hub.HomeChanged() end
function Hub.SetHomeHidden(key, value)
    if not Hub.HOME_HIDE[key] then return end
    Hub.HomeCfg().hide[key] = value and true or nil
    -- 3.71: mostrar o cartão de uma função desligada liga a função, pelo caminho do módulo (só com o clique do jogador)
    if not value and Hub.HomeOff(key) then pcall(Hub.HOME_EXTRA[key].set, true) end
    Hub.HomeChanged()
end
function Hub.MoveHome(key, dir)
    local order = Hub.HomeCfg().order
    for i, k in ipairs(order) do
        if k == key then
            local j = i + (dir < 0 and -1 or 1)
            if j >= 1 and j <= #order then order[i], order[j] = order[j], order[i] end
            break
        end
    end
    Hub.HomeChanged()
end
function Hub.ResetHome()
    local db = DB()
    if db then db.homeCards = Hub.SanitizeHome(nil); db.homeFull = false end
    Hub.HomeChanged()
end
function Hub.SetHomeFull(value)
    local db = DB()
    if db then db.homeFull = value and true or false end
    Hub.HomeChanged()
end
function Hub.Zoom(cw, ch)
    if type(cw) ~= "number" or type(ch) ~= "number" or cw ~= cw or ch ~= ch or cw <= 0 or ch <= 0 then return 1 end
    return math.max(0.6, math.min(1.4, cw / BASE_W, ch / CONTENT_H))
end

---------------------------------------------------------------------------
-- Encaixe das janelas de sempre
---------------------------------------------------------------------------

local hub            -- a janela da Central (criada na primeira vez)
local docked         -- janela encaixada agora
local current = "home"
local switching = false

-- Altura da faixa de abas na seção aberta (0 = seção sem telas irmãs).
function Hub.TabsH() return LEADER[current] and TABS_H or 0 end

-- 3.56: no visual novo a janela encaixada não cresce com zoom: ganha o espaço da área dos dados (letra no tamanho de
-- "Letra N%") e se reorganiza. Só diminui (escala < 1) quando a área é menor que o tamanho de sempre da janela.
-- Devolve largura, altura e escala; fora do visual novo, nil (a janela fica como sempre).
function Hub.DetailArea(frame)
    if not (frame and Hub.New() and hub and hub.content) then return nil end
    local size = frame.farolDetailSize
    local dw = size and Num(size[1], 1, 1e5) or (frame.farolUndock and Num(frame.farolUndock.w, 1, 1e5)) or BASE_W
    local dh = size and Num(size[2], 1, 1e5) or (frame.farolUndock and Num(frame.farolUndock.h, 1, 1e5)) or CONTENT_H
    local cw, ch = Num(hub.content:GetWidth(), 1, 1e5), Num(hub.content:GetHeight(), 1, 1e5)
    if not (cw and ch) then return nil end
    ch = ch - 2
    local s = math.min(1, cw / dw, ch / dh)
    if s <= 0 then return nil end
    if frame.farolFixedSize then return math.floor(dw), math.floor(dh), s end -- fica no tamanho de sempre (só diminui)
    return math.max(math.floor(dw), math.floor(cw / s)), math.max(math.floor(dh), math.floor(ch / s)), s
end

local function FitScale(frame)
    if frame.farolDetail and frame.farolArea then return frame.farolArea[3] end
    local w, h = frame:GetWidth() or 0, frame:GetHeight() or 0
    local cw, ch = BASE_W, CONTENT_H - Hub.TabsH()
    if w <= 0 or h <= 0 then return 1 end
    local fit = math.min(1, cw / w, ch / h)
    -- 3.53: no visual novo a área dos dados pode ser maior ou menor; a janela de sempre acompanha com zoom.
    if Hub.New() and hub and hub.content then fit = fit * Hub.Zoom(hub.content:GetWidth(), hub.content:GetHeight()) end
    return fit
end

-- Janelas com layout de cartões (3.29): ao entrar na Central, perdem a moldura de diálogo (a Central já tem a dela)
-- e chamam frame.farolDetail(true), que reorganiza tudo em painéis; ao sair, voltam exatamente como eram.
local function Skin(frame, on)
    if frame.SetBackdropColor then frame:SetBackdropColor(1, 1, 1, on and 0 or 1) end
    if frame.SetBackdropBorderColor then frame:SetBackdropBorderColor(1, 1, 1, on and 0 or 1) end
    if frame.farolBacking then if on then frame.farolBacking:Hide() else frame.farolBacking:Show() end end
    if frame.title then if on then frame.title:Hide() else frame.title:Show() end end
end

local function Release(frame, hide)
    if not frame or not frame.farolDocked then return end
    frame.farolDocked = false
    local saved = frame.farolUndock or {}
    frame.farolArea = nil
    if frame.farolClose then frame.farolClose:Show() end
    if Hub.Kit then pcall(Hub.Kit.SkinTree, frame, false) end -- 3.54: devolve botões/caixinhas/caixas do jogo
    if frame.farolDetail then
        Skin(frame, false)
        if saved.w and saved.h then frame:SetSize(saved.w, saved.h) end
        pcall(frame.farolDetail, false)
    end
    switching = true
    if hide then frame:Hide() end
    switching = false
    frame:SetParent(UIParent)
    if frame.SetScale then frame:SetScale(saved.scale or 1) end
    frame:ClearAllPoints()
    frame:SetPoint("CENTER")
    frame:SetScript("OnDragStart", saved.dragStart)
    frame:SetScript("OnDragStop", saved.dragStop)
    if docked == frame then docked = nil end
end

local function Dock(frame)
    if not (hub and frame) or frame.farolDocked then return end
    frame.farolUndock = { scale = frame.GetScale and frame:GetScale() or 1,
        dragStart = frame:GetScript("OnDragStart"), dragStop = frame:GetScript("OnDragStop") }
    frame.farolDocked = true
    frame:SetParent(hub.content)
    if frame.farolClose then frame.farolClose:Hide() end -- o X da Central fecha tudo; o de dentro cobria os subtítulos
    if frame.farolDetail then
        frame.farolUndock.w, frame.farolUndock.h = frame:GetWidth(), frame:GetHeight()
        if frame.farolDetailSize then frame:SetSize(frame.farolDetailSize[1], frame.farolDetailSize[2]) end
        local w, h, sc = Hub.DetailArea(frame)
        frame.farolArea = w and { w, h, sc } or nil
        if w then frame:SetSize(w, h) end
        Skin(frame, true)
        pcall(frame.farolDetail, true)
    end
    if Hub.New() and Hub.Kit then pcall(Hub.Kit.SkinTree, frame, true) end -- 3.54: a janela inteira no visual novo
    if frame.SetScale then frame:SetScale(FitScale(frame)) end
    frame:ClearAllPoints()
    frame:SetPoint("TOP", hub.content, "TOP", 0, -2)
    if frame.SetFrameLevel and hub.content.GetFrameLevel then frame:SetFrameLevel(hub.content:GetFrameLevel() + 5) end
    -- Arrastar a janela encaixada move a Central inteira.
    frame:SetScript("OnDragStart", function() hub:StartMoving() end)
    frame:SetScript("OnDragStop", function() hub:StopMovingOrSizing() end)
    docked = frame
end

-- Chamada pelo ns.MakeToplevel de cada janela, uma vez, quando a janela é criada.
function Hub.Watch(frame)
    if not (frame and frame.GetName and frame.HookScript) then return end
    local name = frame:GetName()
    local section = name and BY_FRAME[name]
    if not section then return end
    frame:HookScript("OnShow", function(self)
        if switching or self.farolDocked or not Hub.Enabled() then return end
        Hub.Open(section.key)
    end)
    frame:HookScript("OnHide", function(self)
        if switching or not self.farolDocked then return end
        -- A janela ainda "mostrada" (IsShown) só sumiu porque a Central fechou: fecha junto (3.31.2). Sem isso, ao
        -- se soltar ela continuava aberta sozinha no meio da tela, e parecia que o X da Central não funcionava.
        if self:IsShown() then Release(self, true) return end
        Release(self, false)
        if hub and hub:IsShown() then Hub.Select("home", "new") end
    end)
end

---------------------------------------------------------------------------
-- Cartões e páginas
---------------------------------------------------------------------------

local function ItemText(key)
    local text = ns.ItemText and ns.ItemText(key)
    if type(text) ~= "string" or text == "" then return T("hub_none") end
    return text
end

-- Valor sem o rótulo da barra ("Dur 86%" -> "86%"); "raw" mantém o texto inteiro.
local function Value(key, raw)
    local text = ItemText(key)
    if raw or text == T("hub_none") then return text end
    local stripped = string.gsub(text, "^[^%d|%-+]*", "")
    return stripped ~= "" and stripped or text
end

local function Card(parent, x, y, w, h, titleKey, section, rows, leftW)
    leftW = leftW or 118
    local card = CreateFrame("Button", nil, parent, ns.backdropTemplate)
    card:SetSize(w, h)
    card.farolW = w
    card:SetPoint("TOPLEFT", x, y)
    if card.SetBackdrop then
        card:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 } })
        card:SetBackdropColor(0.09, 0.075, 0.05, 0.95)
        if card.SetBackdropBorderColor then card:SetBackdropBorderColor(0.6, 0.47, 0.2, 1) end
    end
    card.title = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    card.title:SetPoint("TOPLEFT", 12, -10)
    card.title:SetJustifyH("LEFT") -- com largura (FitPair) o jogo centraliza o texto se não disser o lado (3.53.1)
    card.titleKey = titleKey
    card.line = card:CreateTexture(nil, "ARTWORK")
    card.line:SetPoint("TOPLEFT", 10, -26)
    card.line:SetSize(w - 20, 1)
    Fill(card.line, 0.6, 0.47, 0.2, 0.5)
    card.rows = {}
    for i = 1, rows do
        local row = {}
        row.left = card:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.left:SetPoint("TOPLEFT", 12, -32 - (i - 1) * 18)
        row.left:SetJustifyH("LEFT")
        row.right = card:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.right:SetPoint("TOPRIGHT", -12, -32 - (i - 1) * 18)
        row.right:SetJustifyH("RIGHT")
        row.left:SetWidth(leftW)
        if row.left.SetWordWrap then row.left:SetWordWrap(false) end
        row.right:SetWidth(w - leftW - 30)
        if row.right.SetWordWrap then row.right:SetWordWrap(false) end
        card.rows[i] = row
    end
    card.section = section
    card:SetScript("OnClick", function(self) if self.section and not self.farolEditing then Hub.Select(self.section) end end)
    card:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    return card
end

-- Rótulo à esquerda + valor à direita numa linha (3.31.2): o rótulo ocupa só o que precisa e o valor fica com o
-- resto da largura; assim um valor comprido não é cortado só porque a coluna do rótulo tinha largura fixa.
local function FitPair(left, right, total, pad)
    if type(total) ~= "number" or total <= 0 then return end
    pad = pad or 24
    local lw = 0
    if left:GetText() and left:GetText() ~= "" and left.GetStringWidth then
        local ok, w = pcall(left.GetStringWidth, left)
        if ok and type(w) == "number" and w == w then lw = math.ceil(w) end
    end
    local rightText = right:GetText()
    if not rightText or rightText == "" then lw = total - pad end -- só o rótulo: usa a linha toda
    lw = math.max(0, math.min(math.ceil(lw * 1.12) + 6, total - pad)) -- folga: no jogo a fonte pode sair mais larga
    left:SetWidth(math.max(1, lw))
    right:SetWidth(math.max(1, total - pad - lw - 10))
end

-- 3.63: nome comprido não empurra o estado para fora: o estado fica inteiro e o nome termina em "..." (depois do FitPair)
function Hub.FitState(line, total)
    if type(total) ~= "number" or total <= 0 then return end
    local ok, rw = pcall(line.right.GetStringWidth, line.right)
    rw = (ok and type(rw) == "number" and rw == rw) and math.ceil(rw * 1.12) + 6 or 160
    rw = math.max(1, math.min(rw, total - 90))
    local lw = math.max(1, total - 34 - rw)
    line.right:SetWidth(rw); line.left:SetWidth(lw)
    local ok2, nw = pcall(line.left.GetStringWidth, line.left)
    if ok2 and type(nw) == "number" and nw == nw and math.ceil(nw * 1.18) + 6 > lw then
        if ns.Search and ns.Search.Fit then pcall(ns.Search.Fit, line.left, line.left:GetText() or "", lw) end
    end
end

local function SetRows(card, rows)
    card.title:SetText(T(card.titleKey))
    for i, row in ipairs(card.rows) do
        local data = rows[i]
        if data then
            row.left:SetText(data[1] or ""); row.right:SetText(data[2] or "")
            row.left:Show(); row.right:Show()
            FitPair(row.left, row.right, card.farolW or card:GetWidth())
        else
            row.left:Hide(); row.right:Hide()
        end
    end
end

local function XPBar()
    if not (UnitXP and UnitXPMax and UnitLevel) then return nil end
    local okXP, xp = pcall(UnitXP, "player")
    local okMax, max = pcall(UnitXPMax, "player")
    local okLevel, level = pcall(UnitLevel, "player")
    xp, max = okXP and Num(xp, 0, 1e9), okMax and Num(max, 1, 1e9)
    level = okLevel and Num(level, 1, 100)
    if not (xp and max and level) then return nil end
    local rested = 0
    if GetXPExhaustion then
        local ok, value = pcall(GetXPExhaustion)
        rested = ok and Num(value, 0, 1e9) or 0
    end
    return math.min(1, xp / max), math.min(1.5, rested / max), level -- 150% = descanso cheio
end

-- Página Início (3.34): "Esta sessão" no topo e seis cartões com linhas e barras (Metas, Agora, Missões, Tarefas e
-- resets, Equipamento e bolsas, Avisos e lembretes) + Personagens e profissões em largura total.
local HOME_ROWS, HOME_BARS = 6, 3

local function HomeCard(page, x, y, w, h, titleKey, section)
    local card = Card(page, x, y, w, h, titleKey, section, HOME_ROWS)
    card.sub = ns.Dim(card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    card.sub:SetPoint("TOPRIGHT", -12, -12)
    card.sub:SetJustifyH("RIGHT")
    if card.sub.SetWordWrap then card.sub:SetWordWrap(false) end
    return card
end

-- entries: { "rótulo", "valor" } = linha; { bar = 0..1, color = código da paleta ou {r, g, b} } = barra fina.
-- 3.59: assinatura do que o cartão mostra; igual à da última vez = nada a redesenhar (a Início atualiza 1x/s).
local function HomeSig(card, w, entries, sub)
    local parts = { tostring(w), tostring(card.farolPad), tostring(card.farolTop), tostring(card.farolNew),
        T(card.titleKey), sub or "", ns.C and ns.C.good or "" }
    for _, e in ipairs(entries) do
        local color = type(e.color) == "table" and table.concat(e.color, ",") or tostring(e.color)
        parts[#parts + 1] = tostring(e[1]) .. "\1" .. tostring(e[2]) .. "\1" .. tostring(e.bar) .. "\1" .. color
            .. "\1" .. tostring(e.small) .. "\1" .. tostring(e.name) .. "\1" .. tostring(card.farolRows)
            .. "\1" .. tostring(e.fit) .. "\1" .. tostring(e.wrap) .. "\1" .. tostring(e.char)
    end
    return table.concat(parts, "\2")
end

-- 3.83: área de clique sobre as linhas de um personagem (nome + motivo): abre a ficha dele (Sheet.lua).
function Hub.CharHit(card, i, name, y, height)
    card.farolHits = card.farolHits or {}
    local hit = card.farolHits[i]
    if not name then if hit then hit:Hide() end return end
    if not hit then
        hit = CreateFrame("Button", nil, card)
        hit:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        hit:SetScript("OnClick", function(self) if ns.Sheet then ns.Sheet.Open(self.charName) end end)
        hit:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(self.charName, 1, 0.82, 0); GameTooltip:AddLine(T("fc_row_tip"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        hit:SetScript("OnLeave", function() GameTooltip:Hide() end)
        card.farolHits[i] = hit
    end
    hit.charName = name
    hit:ClearAllPoints(); hit:SetPoint("TOPLEFT", 8, y + 2); hit:SetSize(math.max(1, (card.farolW or card:GetWidth()) - 16), height or 35)
    hit:Show()
end

local function SetHome(card, entries, sub)
    local Kit = Hub.Kit
    local w = card.farolW or card:GetWidth()
    local sig = HomeSig(card, w, entries, sub)
    if card.farolHomeSig == sig then return end
    card.farolHomeSig = sig
    card.title:SetText(T(card.titleKey))
    card.sub:SetText(sub or "")
    FitPair(card.title, card.sub, w - (card.farolPad or 0))
    local y, ri, bi, hi = card.farolTop or -32, 0, 0, 0
    for _, e in ipairs(entries) do
        if e.char then hi = hi + 1; Hub.CharHit(card, hi, e.char, y, e.hit) end
        if e.bar then
            if bi < HOME_BARS then
                bi = bi + 1
                local r, g, b
                if type(e.color) == "table" then r, g, b = e.color[1], e.color[2], e.color[3]
                else r, g, b = Kit.ColorOf(e.color) end
                local bar = Kit.Bar(card, "home" .. bi)
                if card.farolNew then Fill(bar.back, 0.17, 0.145, 0.105, 1) else Fill(bar.back, 0.12, 0.12, 0.12, 1) end
                Kit.SetBar(bar, 12, y + 1, w - 24, e.bar, true, r, g, b)
                y = y - 10
            end
        elseif ri < (card.farolRows or HOME_ROWS) then
            ri = ri + 1
            local row = card.rows[ri]
            row.left:ClearAllPoints(); row.left:SetPoint("TOPLEFT", 12, y)
            row.right:ClearAllPoints(); row.right:SetPoint("TOPRIGHT", -12, y)
            row.left:SetFontObject(e.small and "GameFontHighlightSmall" or "GameFontHighlight")
            row.left:SetText(e[1] or ""); row.right:SetText(e[2] or "")
            row.left:Show(); row.right:Show()
            if e.full then -- 3.80.2: o valor aparece inteiro; quem encolhe é o rótulo
                local ok, rw = pcall(row.right.GetStringWidth, row.right)
                rw = (ok and type(rw) == "number" and rw == rw) and math.ceil(rw * 1.18) + 4 or 80
                rw = math.max(1, math.min(rw, w - 64))
                row.right:SetWidth(rw); row.left:SetWidth(math.max(1, w - 28 - rw))
            elseif e.name then -- nome digitado pelo jogador: o valor fica com a largura dele e o nome com o resto ("...")
                local ok, rw = pcall(row.right.GetStringWidth, row.right)
                rw = (ok and type(rw) == "number" and rw == rw) and math.ceil(rw * 1.12) + 6 or 80
                rw = math.max(1, math.min(rw, w - 60))
                row.right:SetWidth(rw); row.left:SetWidth(math.max(1, w - 34 - rw))
                -- 3.61: nome que não cabe termina em "..." (Search.Fit mede como o jogo)
                if ns.Search and ns.Search.Fit then pcall(ns.Search.Fit, row.left, e[1] or "", math.max(1, w - 34 - rw)) end
            else
                FitPair(row.left, row.right, w)
                -- 3.63: valor comprido (e.wrap) que não cabe ao lado do rótulo vai para a linha de baixo
                if e.wrap and (e[2] or "") ~= "" then
                    local ok1, room = pcall(row.right.GetWidth, row.right)
                    local ok2, rw = pcall(row.right.GetStringWidth, row.right)
                    room = ok1 and type(room) == "number" and room == room and room or 0
                    rw = ok2 and type(rw) == "number" and rw == rw and rw or 0
                    if rw * 1.15 > room and ri >= (card.farolRows or HOME_ROWS) then
                        -- sem linha sobrando: o valor fica inteiro e o rótulo termina em "..."
                        local vw = math.max(1, math.min(math.ceil(rw * 1.15) + 4, w - 60))
                        row.right:SetWidth(vw); row.left:SetWidth(math.max(1, w - 34 - vw))
                        if ns.Search and ns.Search.Fit then pcall(ns.Search.Fit, row.left, e[1] or "", math.max(1, w - 34 - vw)) end
                    elseif rw * 1.15 > room then -- folga de 15%: no jogo a fonte pode sair mais larga
                        row.right:SetText(""); FitPair(row.left, row.right, w)
                        y = y - 18; ri = ri + 1
                        local nxt = card.rows[ri]
                        nxt.left:ClearAllPoints(); nxt.left:SetPoint("TOPLEFT", 12, y)
                        nxt.right:ClearAllPoints(); nxt.right:SetPoint("TOPRIGHT", -12, y)
                        nxt.left:SetFontObject("GameFontHighlight")
                        nxt.left:SetText(""); nxt.right:SetText(e[2] or "")
                        nxt.left:Show(); nxt.right:Show()
                        nxt.left:SetWidth(1); nxt.right:SetWidth(math.max(1, w - 24))
                    end
                end
                -- 3.63: texto com nome do jogo (receita) que não cabe termina em "..." (o resto vai no chat)
                if e.fit and ns.Search and ns.Search.Fit then pcall(ns.Search.Fit, row.left, e[1] or "", math.max(1, w - 24)) end
            end
            Kit.Underline(card, row.left, e.char ~= nil)
            y = y - 18
        end
    end
    for i = hi + 1, #(card.farolHits or {}) do Hub.CharHit(card, i, nil) end
    for i = ri + 1, HOME_ROWS do card.rows[i].left:Hide(); card.rows[i].right:Hide(); Kit.Underline(card, card.rows[i].left, false) end
    for i = bi + 1, HOME_BARS do Kit.SetBar(Kit.Bar(card, "home" .. i), 12, -32, w - 24, 0, false) end
end

local function Dimmed(key, ...) return ns.C.dim .. string.format(T(key), ...) .. "|r" end

local function Short(n)
    n = math.floor(n)
    if n >= 10000 then return string.format("%.1fk", n / 1000) end
    return tostring(n)
end

local function Eta(seconds)
    if type(seconds) ~= "number" or seconds ~= seconds or seconds < 0 or seconds > 3650 * 86400 then return nil end
    seconds = math.floor(seconds)
    if seconds >= 86400 then
        return string.format("%dd %dh", math.floor(seconds / 86400), math.floor((seconds % 86400) / 3600))
    end
    return ns.FormatDuration and ns.FormatDuration(seconds) or (math.floor(seconds / 60) .. "m")
end

local function Countdown(seconds)
    if type(seconds) ~= "number" or seconds ~= seconds or seconds < 0 or seconds > 30 * 86400 then return "--" end
    return ns.FormatCountdown and ns.FormatCountdown(seconds) or Eta(seconds) or "--"
end

local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c = pcall(fn, ...)
    if ok then return a, b, c end
    return nil
end

local XP_COLOR = { 0.45, 0.3, 1 }
local function Kit0Toggle(...) return Hub.Kit.Toggle(...) end

local function BuildHome(page)
    local W = WIDTH - SIDE_W - 24
    local colW = math.floor((W - 24) / 3)
    page.hero = Card(page, 0, 0, W, 108, "hub_session", nil, 0)
    -- Quatro números grandes lado a lado: ouro, ouro/hora, XP, XP/hora.
    page.stats = {}
    for i = 1, 4 do
        local stat = {}
        local x = 12 + (i - 1) * math.floor((W - 24) / 4)
        stat.label = ns.Dim(page.hero:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
        stat.label:SetPoint("TOPLEFT", x, -32)
        stat.value = page.hero:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
        stat.value:SetPoint("TOPLEFT", x, -46)
        stat.value:SetWidth(math.floor((W - 24) / 4) - 8)
        stat.value:SetJustifyH("LEFT")
        if stat.value.SetWordWrap then stat.value:SetWordWrap(false) end
        page.stats[i] = stat
    end
    page.xpBack = page.hero:CreateTexture(nil, "ARTWORK")
    page.xpBack:SetPoint("TOPLEFT", 12, -74)
    page.xpBack:SetSize(W - 24, 10)
    Fill(page.xpBack, 0.12, 0.12, 0.12, 1)
    page.xpFill = page.hero:CreateTexture(nil, "OVERLAY")
    page.xpFill:SetPoint("TOPLEFT", page.xpBack, "TOPLEFT", 0, 0)
    page.xpFill:SetHeight(10)
    Fill(page.xpFill, XP_COLOR[1], XP_COLOR[2], XP_COLOR[3], 1)
    page.xpRest = page.hero:CreateTexture(nil, "OVERLAY")
    page.xpRest:SetPoint("TOPLEFT", page.xpFill, "TOPRIGHT", 0, 0)
    page.xpRest:SetHeight(10)
    Fill(page.xpRest, 0.2, 0.35, 0.65, 1)
    page.xpText = ns.Dim(page.hero:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    page.xpText:SetPoint("TOPLEFT", page.xpBack, "BOTTOMLEFT", 0, -4)
    page.xpText:SetWidth(W - 24)
    page.xpText:SetJustifyH("LEFT")
    local y2, y3, y4, h = -116, -260, -404, 136
    local x2, x3 = colW + 12, 2 * (colW + 12)
    page.cards = {
        HomeCard(page, 0, y2, colW, h, "hub_card_goals", "goals"),
        HomeCard(page, x2, y2, colW, h, "hub_card_now", "runs"),
        HomeCard(page, x3, y2, colW, h, "hub_card_quests", "quests"),
        HomeCard(page, 0, y3, colW, h, "hub_card_tasks", "tasks"),
        HomeCard(page, x2, y3, colW, h, "hub_card_gear", nil),
        HomeCard(page, x3, y3, colW, h, "hub_card_remind", "warnings"),
        HomeCard(page, 0, y4, colW, h, "wk_title", "timeline"),   -- 3.61 (só com a opção ligada)
        HomeCard(page, x2, y4, colW, h, "who_title", "chars"),    -- 3.63 (só com a opção ligada)
        HomeCard(page, x3, y4, colW, h, "rec_title", nil),        -- 3.64 (só com a opção ligada)
        HomeCard(page, 0, y4, W, h, "hub_card_chars", "chars"),
    }
    for i, card in ipairs(page.cards) do card.farolKey = Hub.HOME_KEYS[i] end
    page.week, page.who, page.records, page.chars = page.cards[7], page.cards[8], page.cards[9], page.cards[10]
    for i = 7, 9 do page.cards[i]:Hide() end
    -- Recordes: passar o mouse mostra todos; clique lista no chat.
    page.records:SetScript("OnClick", function(self)
        if ns.Records and not self.farolEditing then pcall(ns.Records.PrintList) end
    end)
    page.records:SetScript("OnEnter", function(self)
        if ns.Records and not self.farolEditing then pcall(ns.Records.Tooltip, self) end
    end)
    page.records:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    -- 3.70: "Editar Início" (canto do cartão da sessão) e, no modo de edição, os controles no lugar dos números
    page.editBtn = CreateFrame("Button", "FarolHubHomeEdit", page.hero, "UIPanelButtonTemplate")
    page.editBtn:SetSize(130, 22); page.editBtn:SetPoint("TOPRIGHT", -10, -6)
    page.editBtn:SetScript("OnClick", function() Hub.SetHomeEdit(not Hub.homeEdit) end)
    page.editReset = CreateFrame("Button", "FarolHubHomeReset", page.hero, "UIPanelButtonTemplate")
    page.editReset:SetSize(160, 22); page.editReset:SetPoint("TOPLEFT", 12, -36)
    page.editReset:SetScript("OnClick", function() Hub.ResetHome() end)
    page.editFull = Kit0Toggle(page.hero, "FarolHubHomeFull", function(value) Hub.SetHomeFull(value) end)
    page.editFull:SetPoint("TOPLEFT", 186, -36)
    page.editFull.state:Hide(); page.editFull:SetWidth(48)
    page.editFullLabel = page.hero:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    page.editFullLabel:SetPoint("LEFT", page.editFull, "RIGHT", 8, 0); page.editFullLabel:SetJustifyH("LEFT")
    page.editHint = ns.Dim(page.hero:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    page.editHint:SetPoint("TOPLEFT", 12, -66); page.editHint:SetJustifyH("LEFT")
    for _, w in ipairs({ page.editReset, page.editFull, page.editFullLabel, page.editHint }) do w:Hide() end
end

-- 3.53: posições da Início. Visual de sempre = as medidas fixas de antes (3 colunas); visual novo = colunas pela
-- largura da área dos dados (2, 3 ou 4), a última linha estica para não deixar buraco, e os 4 números da sessão
-- quebram em 2 linhas quando a janela é estreita.
local HOME_ICONS = { "goals", "runs", "quests", "tasks", "keep", "warnings", "timeline", "chars", "goals", "chars" }
local function Place(card, x, y, w, h)
    card:ClearAllPoints(); card:SetPoint("TOPLEFT", x, y); card:SetSize(w, h); card.farolW = w
end
-- 3.70/3.71: os cartões na ordem escolhida, como lugares da grade: um cartão cheio ou { farolPair = { fino, fino } }
-- (vazios, dois por lugar, depois dos cheios). Escondidos e desligados somem; "max" = lugares que a tela tem (Central
-- clássica): sem espaço, sai o último cartão cheio da ordem (page.farolOut). No modo de edição aparecem todos.
local function HomeCells(page, max)
    local cfg, byKey, full, thin = Hub.HomeCfg(), {}, {}, {}
    for _, card in ipairs(page.cards) do byKey[card.farolKey] = card; card.farolThin = nil end
    local empty = page.farolEmpty or {}
    for _, key in ipairs(cfg.order) do
        local card = byKey[key]
        if card and not cfg.hide[key] and not Hub.HomeOff(key) then
            local list = empty[key] and not Hub.HomeFull() and thin or full
            list[#list + 1] = card
        end
    end
    page.farolOut = nil
    while max and #full > 0 and #full + math.ceil(#thin / 2) > max do
        page.farolOut = table.remove(full).farolKey
    end
    for _, card in ipairs(page.cards) do if Hub.homeEdit then card:Show() else card:Hide() end end
    if Hub.homeEdit then
        full = {}
        for _, key in ipairs(cfg.order) do full[#full + 1] = byKey[key] end
        return full
    end
    for _, card in ipairs(full) do card:Show() end
    for _, card in ipairs(thin) do card:Show(); card.farolThin = true end
    for i = 1, #thin, 2 do full[#full + 1] = { farolPair = { thin[i], thin[i + 1] } } end
    return full
end

-- Coloca os lugares em linhas de "cols"; a última estica para não deixar buraco.
local function PlaceCells(cells, W, cols, top, rowH, gap, stripH)
    local n = #cells
    local rows, half = math.ceil(n / cols), math.floor((rowH - gap) / 2)
    for i, cell in ipairs(cells) do
        local row, col = math.floor((i - 1) / cols), (i - 1) % cols
        local inRow = row == rows - 1 and (n - (rows - 1) * cols) or cols
        local w = math.floor((W - (inRow - 1) * gap) / inRow)
        local x, y = col * (w + gap), top - row * (rowH + gap)
        local pair = cell.farolPair
        if pair then
            Place(pair[1], x, y, w, half)
            if pair[2] then Place(pair[2], x, y - half - gap, w, half) end
        else
            Place(cell, x, y, w, (cell.farolKey == "chars" and inRow == 1 and cols > 1) and stripH or rowH)
        end
    end
end

local function HomeEditLayout(page)
    local Kit, edit = Hub.Kit, Hub.homeEdit
    page.editBtn:SetText(T(edit and "hub_edit_done" or "hub_edit"))
    Kit.Skin(page.editBtn, edit and "primary" or "normal")
    for _, st in ipairs(page.stats) do if edit then st.label:Hide(); st.value:Hide() else st.label:Show(); st.value:Show() end end
    for _, t in ipairs({ page.xpBack, page.xpText }) do if edit then t:Hide() else t:Show() end end
    if edit then page.xpFill:Hide(); page.xpRest:Hide() end
    for _, w in ipairs({ page.editReset, page.editFull, page.editFullLabel, page.editHint }) do
        if edit then w:Show() else w:Hide() end
    end
    if edit then
        page.editReset:SetText(T("hub_edit_reset")); Kit.Skin(page.editReset, "normal")
        page.editFull:SetOn(Hub.HomeFull()); page.editFull.farolTip = T("hub_edit_full_tip")
        page.editFullLabel:SetText(T("hub_edit_full"))
        page.editHint:SetText(T("hub_edit_hint")); page.editHint:SetWidth(math.max(1, (page.farolBarW or 700)))
    end
    for _, card in ipairs(page.cards) do
        local key = card.farolKey
        if edit and not card.edit then
            local e = {}
            e.toggle = Kit.Toggle(card, nil, function(value) Hub.SetHomeHidden(key, not value) end)
            e.toggle.state:Hide() -- o rótulo ao lado já diz "Na Início"/"Escondido"
            e.toggle:SetWidth(48)
            e.label = card:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); e.label:SetJustifyH("LEFT")
            e.left = CreateFrame("Button", nil, card, "UIPanelButtonTemplate"); e.left:SetSize(26, 22); e.left:SetText("<")
            e.left:SetScript("OnClick", function() Hub.MoveHome(key, -1) end)
            e.right = CreateFrame("Button", nil, card, "UIPanelButtonTemplate"); e.right:SetSize(26, 22); e.right:SetText(">")
            e.right:SetScript("OnClick", function() Hub.MoveHome(key, 1) end)
            e.move = ns.Dim(card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")); e.move:SetJustifyH("LEFT")
            card.edit = e
        end
        local e = card.edit
        if e then
            local top = (card.farolTop or -32) - 6
            local off = Hub.HomeOff(key)
            local hidden = off or Hub.HomeHidden(key)
            e.toggle:ClearAllPoints(); e.toggle:SetPoint("TOPLEFT", 4, top)
            e.toggle:SetOn(not hidden); e.toggle.farolTip = T(off and "hub_edit_turnon" or "hub_edit_show")
            e.label:ClearAllPoints(); e.label:SetPoint("LEFT", e.toggle, "RIGHT", 8, 0)
            e.label:SetText(T(off and "hub_edit_off" or hidden and "hub_edit_hidden"
                or page.farolOut == key and "hub_edit_noroom" or "hub_edit_shown"))
            local parts = { e.toggle, e.label, e.left, e.right, e.move }
            for _, w in ipairs(parts) do if edit then w:Show() else w:Hide() end end
            e.left:ClearAllPoints(); e.left:SetPoint("TOPLEFT", 12, top - 26)
            e.right:ClearAllPoints(); e.right:SetPoint("LEFT", e.left, "RIGHT", 6, 0)
            e.move:ClearAllPoints(); e.move:SetPoint("LEFT", e.right, "RIGHT", 8, 0); e.move:SetText(T("hub_edit_move"))
            Kit.Skin(e.left, "normal"); Kit.Skin(e.right, "normal")
            card:SetAlpha((edit and hidden) and 0.55 or 1)
        else
            card:SetAlpha(1)
        end
        card.farolEditing = edit
    end
end

local function LayoutHome(page)
    local Kit = Hub.Kit
    local new = Hub.New()
    local W = new and page:GetWidth() or BASE_W
    if type(W) ~= "number" or W ~= W or W <= 0 then W = BASE_W end
    -- 3.89: faixa "N novidades" no alto, só até o jogador ver ou dispensar. Na Central clássica (tamanho fixo) a página
    -- fica um pouco menor enquanto a faixa está lá.
    local strip = ns.News and ns.News.StripHeight() or 0
    if not new and page.SetScale then
        local sc = CONTENT_H / (CONTENT_H + strip)
        page:SetScale(sc); W = math.floor(BASE_W / sc); page:SetSize(W, math.floor(CONTENT_H / sc))
    end
    if ns.News then ns.News.LayoutStrip(page, W) end
    local function Stats(per, top)
        local sw = math.floor((W - 24) / per)
        for i, stat in ipairs(page.stats) do
            local col, row = (i - 1) % per, math.floor((i - 1) / per)
            stat.label:ClearAllPoints(); stat.label:SetPoint("TOPLEFT", 12 + col * sw, top - row * 38)
            stat.value:ClearAllPoints(); stat.value:SetPoint("TOPLEFT", 12 + col * sw, top - 14 - row * 38)
            stat.value:SetWidth(sw - 8)
        end
    end
    local function XP(y, h)
        page.xpBack:ClearAllPoints(); page.xpBack:SetPoint("TOPLEFT", 12, y); page.xpBack:SetSize(W - 24, h)
        page.xpFill:SetHeight(h); page.xpRest:SetHeight(h)
        page.xpText:SetWidth(W - 24)
        page.farolBarW = W - 24
    end
    if not new then
        Place(page.hero, 0, -strip, W, 108); Stats(4, -32); XP(-74, 10)
        Fill(page.xpBack, 0.12, 0.12, 0.12, 1)
        -- 3.71: 3 linhas de 3 cartões inteiros cabem na área dos dados (538 px); no modo de edição, 4 linhas baixas
        PlaceCells(HomeCells(page, 9), W, 3, -116 - strip, Hub.homeEdit and 90 or 135, 8, Hub.homeEdit and 90 or 84)
    else
        local cols, gap = Hub.HomeCols(W), Hub.GAP
        local per = cols >= 3 and 4 or 2
        local heroH = per == 4 and 116 or 154
        Place(page.hero, 0, -strip, W, heroH); Stats(per, -38); XP(per == 4 and -84 or -122, 8)
        Fill(page.xpBack, 0.17, 0.145, 0.105, 1)
        local edit = Hub.homeEdit
        PlaceCells(HomeCells(page), W, cols, -(heroH + gap + strip), edit and Hub.HOME_EDIT_ROW or Hub.HOME_ROW, gap,
            edit and Hub.HOME_EDIT_ROW or Hub.HOME_STRIP)
    end
    Kit.Look(page.hero, new, "clock")
    for i, card in ipairs(page.cards) do Kit.Look(card, new, HOME_ICONS[i]) end
    HomeEditLayout(page)
end
Hub.LayoutHome = LayoutHome

local function LastWarning()
    local list = type(FarolCharDB) == "table" and FarolCharDB.warnHistory
    local first = type(list) == "table" and list[1]
    if type(first) ~= "table" or type(first.text) ~= "string" then return nil end
    -- 3.62.1: a data só muda com outro aviso ou outro minuto (antes: refeita 1x/s com a Início aberta)
    local okNow, now = pcall(time)
    local key = tostring(first.t) .. "@" .. (okNow and type(now) == "number" and math.floor(now / 60) or "-")
    local memo = Hub.lastWarnMemo
    if not (memo and memo.key == key) then
        memo = { key = key, when = ns.FormatWhen and ns.FormatWhen(first.t) or "" }
        Hub.lastWarnMemo = memo
    end
    return first.text, memo.when
end

-- Cor de estado pela porcentagem (alto = bom): bom / atenção / alerta, sempre pela paleta.
local function StateColor(pct, warnAt, badAt)
    if pct <= badAt then return ns.C.bad end
    if pct <= warnAt then return ns.C.warn end
    return ns.C.good
end

-- Número finito (nada de NaN/infinito) dentro da faixa; nil se não for.
local function Finite(v, low, high)
    if type(v) ~= "number" or v ~= v or v < low or v > high then return nil end
    return v
end

local function GoalsRows()
    local Goals, Farm = ns.Goals, ns.Farm
    local rows = {}
    local function Add(label, status, color)
        if not status then return end
        status.pct = Finite(status.pct, 0, 100)
        local right
        if status.done then right = ns.C.good .. T("hub_goal_done") .. "|r"
        elseif status.pct then
            local eta = Eta(status.eta)
            right = status.pct .. "%" .. (eta and (" · ~" .. eta) or "")
        else right = T("hub_none") end
        rows[#rows + 1] = { label, right }
        rows[#rows + 1] = { bar = (status.pct or 0) / 100, color = status.done and ns.C.good or color }
    end
    local gold = Goals and Call(Goals.GoldStatus)
    if type(gold) == "table" and Finite(gold.target, 1, 1e13) then
        Add(string.format(T("hub_goal_gold"), Short(gold.target / 10000) .. "g"), gold, ns.C.good)
    end
    local level = Goals and Call(Goals.LevelStatus)
    if type(level) == "table" and Finite(level.target, 1, 200) then
        Add(string.format(T("hub_goal_level"), level.target), level, XP_COLOR)
    end
    -- 3.58: receitas acompanhadas ("Quero fazer N" na tela Receitas)
    local plans = ns.Recipes and Call(ns.Recipes.PlanStatuses)
    if type(plans) == "table" then
        for _, st in ipairs(plans) do
            if #rows >= 2 * HOME_BARS then break end
            if type(st) == "table" and type(st.name) == "string" and Finite(st.n, 1, 999) then
                local right
                if st.done then right = ns.C.good .. T("hub_craft_ok") .. "|r"
                elseif Finite(st.missing, 1, 99) then right = string.format(ns.TN("hub_craft_lack", st.missing), st.missing)
                else right = T("hub_none") end
                rows[#rows + 1] = { string.format(T("hub_goal_craft"), st.name, st.n), right, name = true }
                rows[#rows + 1] = { bar = (Finite(st.pct, 0, 100) or 0) / 100, color = st.done and ns.C.good or ns.C.warn }
            end
        end
    end
    -- 3.66: metas de profissão (Profissões da conta)
    local tgoals = ns.Trades and Call(ns.Trades.GoalStatuses)
    if type(tgoals) == "table" then
        for _, st in ipairs(tgoals) do
            if #rows >= 2 * HOME_BARS then break end
            if type(st) == "table" and type(st.n) == "string" and type(st.c) == "string"
                and Finite(st.cur, 0, 1000) and Finite(st.g, 1, 1000) then
                local right = st.done and (ns.C.good .. T("tr_goal_done") .. "|r") or (st.cur .. "/" .. st.g)
                rows[#rows + 1] = { string.format(T("hub_goal_prof"), st.n, st.c), right, name = true }
                rows[#rows + 1] = { bar = (Finite(st.pct, 0, 100) or 0) / 100, color = st.done and ns.C.good or ns.C.warn }
            end
        end
    end
    -- 3.62: lista de compras (só quando há algo nela)
    local shop = ns.Shop and ns.Shop.Enabled and Call(ns.Shop.Enabled) and ns.Shop.Counts
    if shop and #rows < 2 * HOME_BARS then
        local ok, n, lack = pcall(ns.Shop.Counts)
        n, lack = ok and Finite(n, 1, 1e6), ok and Finite(lack, 0, 1e6)
        if n and lack then
            rows[#rows + 1] = { T("hub_goal_shop"), lack > 0 and (ns.C.warn .. string.format(ns.TN("sh_missing", lack), lack) .. "|r")
                or (ns.C.good .. T("hub_craft_ok") .. "|r") }
        end
    end
    local farm = Farm and Call(Farm.Statuses)
    if type(farm) == "table" then
        for _, status in ipairs(farm) do
            if #rows >= 2 * HOME_BARS then break end
            if type(status) == "table" and Finite(status.target, 1, 1e6) then
                local name = type(status.name) == "string" and status.name or "?"
                status.have, status.pct = Finite(status.have, 0, 1e9), Finite(status.pct, 0, 100)
                local right
                if status.done then right = ns.C.good .. T("hub_goal_done") .. "|r"
                elseif status.have then
                    local eta = Eta(status.eta)
                    right = status.have .. "/" .. status.target .. (eta and (" · ~" .. eta) or "")
                else right = T("hub_none") end
                rows[#rows + 1] = { name, right, name = true }
                rows[#rows + 1] = { bar = (status.pct or 0) / 100, color = status.done and ns.C.good or ns.C.warn }
            end
        end
    end
    if #rows == 0 then return { { Dimmed("hub_goals_empty"), "" }, { Dimmed("hub_goals_click"), "" } }, nil, true end
    return rows, T("hub_goals_sub")
end

local function NowRows(card)
    local run = ns.Runs and Call(ns.Runs.Current)
    if type(run) == "table" then
        card.section = "runs"
        return { { run.name, run.time, name = true }, { T("hub_row_xp"), run.xp }, { T("hub_row_goldr"), run.gold },
            { T("hub_row_loot"), run.loot } }, string.format(T("hub_now_run"), run.kind, run.since)
    end
    local clock, left, label = nil, nil, nil
    if ns.Alarm then clock, left, label = Call(ns.Alarm.Next) end
    if type(clock) == "string" then
        card.section = "alarms"
        local rows = { { T("hub_now_alarm"), clock }, { T("hub_row_rings"), type(left) == "string" and left or "--" } }
        if type(label) == "string" and label ~= "" then rows[#rows + 1] = { label, "" } end
        rows[#rows + 1] = { Dimmed("hub_now_out"), "" }
        return rows, nil
    end
    card.section = "runs"
    return { { Dimmed("hub_now_out"), "" }, { Dimmed("hub_now_none"), "" } }, nil, true
end

local function QuestRows()
    local Quests = ns.Quests
    local data = Quests and Call(Quests.Read)
    local rows, sub = {}, nil
    if type(data) == "table" then
        local ready = #data.ready
        rows[#rows + 1] = { T("hub_row_ready"), (ready > 0 and ns.C.good or "") .. ready .. (ready > 0 and "|r" or "") }
        local db = DB()
        if db and db.warnings and db.warnings.questValue == true then
            local v = Call(Quests.Value, data)
            if type(v) == "table" and v.known then
                local parts = { Short(v.readyXP) .. " XP" }
                if v.readyMoney > 0 and ns.FormatMoney then parts[#parts + 1] = ns.FormatMoney(v.readyMoney) end
                rows[#rows + 1] = { T("hub_row_value"), "" } -- o valor na linha de baixo: não cabe ao lado do rótulo
                rows[#rows + 1] = { table.concat(parts, " · "), "" }
                if v.next then rows[#rows + 1] = { ns.C.good .. string.format(T("hub_value_up"), v.next) .. "|r", "" }
                elseif v.short and v.level then rows[#rows + 1] = { Dimmed("hub_value_short", v.level + 1, Short(v.short)), "" } end
            elseif ready > 0 then
                rows[#rows + 1] = { T("hub_row_value"), T("hub_none") }
            end
        else
            rows[#rows + 1] = { T("hub_row_value"), "" }
            rows[#rows + 1] = { Dimmed("hub_value_off"), "", small = true }
        end
        if data.max and data.max > 0 then
            local pct = data.count / data.max
            rows[#rows + 1] = { bar = pct, color = pct >= 0.9 and ns.C.warn or ns.C.good }
            sub = string.format(T("hub_quests_sub"), data.count, data.max)
        end
    else
        rows[#rows + 1] = { T("hub_row_log"), Value("quests", true) }
    end
    rows[#rows + 1] = { T("hub_row_done"), Value("qdone") }
    return rows, sub
end

local function TaskRows()
    local c = ns.Tasks and Call(ns.Tasks.SplitCounts)
    if type(c) ~= "table" then return { { T("hub_row_tasks"), Value("tasks") } }, nil end
    local rows = {}
    if c.dt + c.wt == 0 then
        rows[#rows + 1] = { Dimmed("hub_tasks_empty"), "" }; rows[#rows + 1] = { Dimmed("hub_tasks_click"), "" }
    end
    rows[#rows + 1] = { string.format(T("hub_row_daily_n"), c.dd, c.dt), Countdown(c.daily) }
    if c.dt > 0 then rows[#rows + 1] = { bar = c.dd / c.dt, color = c.dd >= c.dt and ns.C.good or ns.C.warn } end
    rows[#rows + 1] = { string.format(T("hub_row_weekly_n"), c.wd, c.wt), Countdown(c.weekly) }
    if c.wt > 0 then rows[#rows + 1] = { bar = c.wd / c.wt, color = c.wd >= c.wt and ns.C.good or ns.C.warn } end
    -- 3.65: com o checklist da semana, o que falta nos outros personagens
    if ns.Checklist and Call(ns.Checklist.Enabled) then
        local others = Call(ns.Checklist.Others)
        if type(others) == "number" and others == others and others >= 0 then
            rows[#rows + 1] = { T("cl_others"), (others > 0 and ns.C.warn or ns.C.good) .. math.floor(others) .. "|r" }
        end
    end
    return rows, T("hub_tasks_sub")
end

local function GearRows()
    local rows = {}
    local pct = ns.GetLowestDurability and Call(ns.GetLowestDurability)
    if type(pct) == "number" and pct == pct and pct >= 0 and pct <= 100 then
        local color = StateColor(pct, 50, 20)
        rows[#rows + 1] = { T("hub_row_durab"), color .. math.floor(pct) .. "%|r" }
        rows[#rows + 1] = { bar = pct / 100, color = color }
    else
        rows[#rows + 1] = { T("hub_row_durab"), T("hub_none") }
    end
    local free, total = nil, nil
    if ns.GetBagSpace then free, total = Call(ns.GetBagSpace) end
    if type(free) == "number" and type(total) == "number" and total > 0 and free >= 0 and free <= total then
        local color = free <= 3 and ns.C.bad or (free <= 9 and ns.C.warn or ns.C.good)
        rows[#rows + 1] = { T("hub_row_bags"), string.format(T("hub_bags_used"), total - free, total) }
        rows[#rows + 1] = { bar = (total - free) / total, color = color }
    else
        rows[#rows + 1] = { T("hub_row_bags"), T("hub_none") }
    end
    rows[#rows + 1] = { T("hub_row_junk"), Value("junk") }
    rows[#rows + 1] = { T("hub_row_hearth"), Value("hearth", true), full = true }
    return rows
end

local function RemindRows()
    local text, when = LastWarning()
    -- 3.35: só o começo do aviso ("Durabilidade baixa: 15% — ..." -> "Durabilidade baixa"), na fonte pequena:
    -- o aviso inteiro não cabia no cartão de 248 px. O histórico (clique no cartão) mostra tudo.
    if text then text = string.match(text, "^(.-): ") or string.match(text, "^(.-) — ") or text end
    local rows = { { T("hub_row_last"), when or "" }, { text or Dimmed("hub_row_none"), "", small = true },
        { T("hub_row_notes2"), Value("notes") }, { T("hub_row_keep2"), Value("keep") } }
    local clock = ns.Alarm and Call(ns.Alarm.Next)
    if type(clock) == "string" then rows[#rows + 1] = { T("hub_now_alarm"), clock } end
    return rows
end

local function ClearHome(card)
    card.farolHomeSig = nil
    card.title:SetText(T(card.titleKey)); card.sub:SetText("")
    for i = 1, #(card.farolHits or {}) do Hub.CharHit(card, i, nil) end
    FitPair(card.title, card.sub, (card.farolW or card:GetWidth()) - (card.farolPad or 0))
    for _, row in ipairs(card.rows) do row.left:Hide(); row.right:Hide(); Hub.Kit.Underline(card, row.left, false) end
    for i = 1, HOME_BARS do Hub.Kit.SetBar(Hub.Kit.Bar(card, "home" .. i), 12, -32, (card.farolW or 200) - 24, 0, false) end
end

-- 3.71: Personagens e profissões: com o cartão largo, as profissões numa linha só; estreito, uma por linha.
local function CharRows(card)
    local list, total = nil, nil
    if ns.RealmCharacters then
        local ok, l, t = pcall(ns.RealmCharacters)
        if ok then list, total = l, t end
    end
    local rows = {
        { T("hub_row_gold"), total and ns.FormatMoney and ns.FormatMoney(total) or T("hub_none"), wrap = true },
        { T("hub_row_count"), list and tostring(#list) or T("hub_none") },
    }
    local profs, wide = {}, (card.farolW or 0) >= 480
    local l = Call(ns.ReadProfessions)
    if type(l) == "table" then
        for i = 1, math.min(#l, 2) do
            local p = l[i]
            if type(p) == "table" and p.name then
                local level = (p.level or 0) .. "/" .. (p.max or 0)
                profs[#profs + 1] = p.name .. " " .. level
                if not wide then rows[#rows + 1] = { p.name, level, name = true } end
            end
        end
    end
    if wide or #profs == 0 then
        rows[#rows + 1] = { T("hub_profs"), #profs > 0 and table.concat(profs, " · ") or T("hub_none") }
    end
    return rows
end
-- Cartões das funções opcionais: linhas do módulo; o 3º valor = vazio (fica fino).
local function ExtraRows(key)
    if Hub.HomeOff(key) then return {}, nil end
    if key == "week" then
        local ok, rows, has = pcall(ns.Timeline.WeekRows)
        return ok and type(rows) == "table" and rows or {}, T("wk_sub"), not (ok and has)
    end
    local ok, rows, n = pcall((key == "who" and ns.Who or ns.Records).Rows, 3)
    n = ok and type(n) == "number" and n or 0
    local sub = key == "who" and "who_sub" or "rec_sub"
    return ok and type(rows) == "table" and rows or {}, n > 0 and string.format(ns.TN(sub, n), n) or "", n == 0
end

local function RefreshHome(page)
    page.hero.title:SetText(string.format(T("hub_session_t"), Value("playtime")))
    local stats = { { "hub_gold", Value("session") }, { "hub_goldh", Value("goldh") }, { "hub_xp", Value("xp") }, { "hub_xph", Value("xph") } }
    for i, stat in ipairs(page.stats) do
        stat.label:SetText(T(stats[i][1])); stat.value:SetText(stats[i][2])
    end
    local filled, rested, level = XPBar()
    local W = page.farolBarW or (WIDTH - SIDE_W - 48)
    if filled then
        page.xpFill:SetWidth(math.max(1, W * filled))
        page.xpRest:SetWidth(math.max(1, W * math.min(rested, 1 - filled)))
        local text = string.format(T("hub_xpbar"), math.floor(filled * 100), level)
            .. (rested > 0 and string.format(T("hub_rested"), math.floor(rested * 100)) or "")
        -- Próximo nível pelo ritmo da sessão (o mesmo XP/hora mostrado acima).
        local rate = ns.GetXPRate and Call(ns.GetXPRate)
        local okC, cur = pcall(UnitXP, "player")
        local okM, max = pcall(UnitXPMax, "player")
        if type(rate) == "number" and rate > 0 and rate == rate and okC and okM and type(cur) == "number" and type(max) == "number" and max > cur then
            local eta = Eta((max - cur) / rate * 3600)
            if eta then text = text .. string.format(T("hub_xp_next"), eta) end
        end
        page.xpText:SetText(text)
        page.xpFill:Show(); page.xpRest:Show()
    else
        page.xpFill:Hide(); page.xpRest:Hide(); page.xpText:SetText("")
    end
    local c = page.cards
    -- 3.70: cartão sem nada para mostrar (sem metas; sem masmorra nem alarme) fica fino, depois dos cheios
    local data = { goals = { GoalsRows() }, now = { NowRows(c[2]) }, quests = { QuestRows() }, tasks = { TaskRows() },
        gear = { GearRows() }, remind = { RemindRows() },
        week = { ExtraRows("week") }, who = { ExtraRows("who") }, records = { ExtraRows("records") }, chars = {} }
    local empty, sig, off = {}, {}, {}
    for _, key in ipairs(Hub.HOME_KEYS) do
        if data[key][3] then empty[key] = true; sig[#sig + 1] = key end
        if Hub.HomeOff(key) then off[#off + 1] = key end
    end
    sig, off = table.concat(sig, ","), table.concat(off, ",")
    if page.farolEmptySig ~= sig or page.farolOffSig ~= off then
        -- ligar/desligar uma função muda a grade e, na Central moderna, a altura mínima da janela
        local grow = page.farolOffSig and page.farolOffSig ~= off and Hub.New()
        page.farolEmptySig, page.farolEmpty, page.farolOffSig = sig, empty, off
        if grow then pcall(Hub.ApplySize) else pcall(LayoutHome, page) end
    end
    data.chars = { CharRows(page.chars) }
    for _, card in ipairs(c) do
        local key = card.farolKey
        if Hub.homeEdit then
            ClearHome(card); card.line:Show()
        elseif card.farolThin then
            card.line:Hide()
            SetHome(card, { { Dimmed("hub_thin_" .. key), "", small = true } }, nil)
        else
            card.line:Show()
            SetHome(card, data[key][1], data[key][2])
        end
    end
    if Hub.homeEdit then page.xpFill:Hide(); page.xpRest:Hide() end
end
Hub.RefreshHome = RefreshHome

---------------------------------------------------------------------------
-- Kit de estilo do modo detalhado (3.28): cartão com título e "subtítulo" à direita, trilha de progresso com marcas.
-- As próximas versões usam o mesmo kit nas outras telas da Central.
---------------------------------------------------------------------------

local Kit = {}
Hub.Kit = Kit
-- 3.54: peças já criadas, para trocar o visual de todas de uma vez (tabelas fracas: nada fica preso na memória).
Kit.cards = setmetatable({}, { __mode = "k" })
Kit.skinned = setmetatable({}, { __mode = "k" })

function Kit.Card(parent, x, y, w, h)
    local card = CreateFrame("Frame", nil, parent, ns.backdropTemplate)
    card:SetSize(w, h)
    card:SetPoint("TOPLEFT", x, y)
    if card.SetBackdrop then
        card:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 } })
        card:SetBackdropColor(0.09, 0.075, 0.05, 0.95)
        if card.SetBackdropBorderColor then card:SetBackdropBorderColor(0.6, 0.47, 0.2, 1) end
    end
    card.title = card:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    card.title:SetPoint("TOPLEFT", 12, -10)
    card.badge = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    card.badge:SetPoint("LEFT", card.title, "RIGHT", 10, 0)
    card.sub = card:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    card.sub:SetPoint("TOPRIGHT", -12, -12)
    card.sub:SetJustifyH("RIGHT")
    Kit.cards[card] = true -- 3.54: o visual novo vale para os cartões de todas as páginas
    if Hub.New() then Kit.Look(card, true) end
    return card
end

-- Painel desenhado com texturas no próprio quadro (fundo + borda dourada + título + subtítulo): como fica atrás
-- dos textos e botões da janela, serve para "vestir" as janelas de sempre quando entram na Central.
function Kit.Panel(frame, key, x, y, w, h)
    frame.farolPanels = frame.farolPanels or {}
    local p = frame.farolPanels[key]
    if not p then
        p = { parts = {} }
        local function Tex(layer, r, g, b, a)
            local t = frame:CreateTexture(nil, layer); Fill(t, r, g, b, a); p.parts[#p.parts + 1] = t; return t
        end
        p.bg = Tex("BACKGROUND", 0.09, 0.075, 0.05, 0.95)
        p.top = Tex("BORDER", 0.6, 0.47, 0.2, 1); p.bottom = Tex("BORDER", 0.6, 0.47, 0.2, 1)
        p.left = Tex("BORDER", 0.6, 0.47, 0.2, 1); p.right = Tex("BORDER", 0.6, 0.47, 0.2, 1)
        p.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"); p.parts[#p.parts + 1] = p.title
        p.sub = ns.Dim(frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")); p.parts[#p.parts + 1] = p.sub
        p.sub:SetJustifyH("RIGHT")
        frame.farolPanels[key] = p
    end
    p.bg:ClearAllPoints(); p.bg:SetPoint("TOPLEFT", x, y); p.bg:SetSize(w, h)
    p.top:ClearAllPoints(); p.top:SetPoint("TOPLEFT", x, y); p.top:SetSize(w, 1)
    p.bottom:ClearAllPoints(); p.bottom:SetPoint("TOPLEFT", x, y - h + 1); p.bottom:SetSize(w, 1)
    p.left:ClearAllPoints(); p.left:SetPoint("TOPLEFT", x, y); p.left:SetSize(1, h)
    p.right:ClearAllPoints(); p.right:SetPoint("TOPLEFT", x + w - 1, y); p.right:SetSize(1, h)
    p.title:ClearAllPoints(); p.title:SetPoint("TOPLEFT", x + 12, y - 9)
    p.sub:ClearAllPoints(); p.sub:SetPoint("TOPRIGHT", frame, "TOPLEFT", x + w - 12, y - 12)
    -- 3.54: no visual novo, fundo e borda arredondados (texturas no próprio quadro, atrás dos textos e botões)
    p.new = Hub.New() and (frame.farolDocked == true or frame.farolRoundPanels == true) -- 3.82: páginas das Configurações e Aparência
    if p.new and not p.round then
        local N = Kit.NEW
        p.round = { fill = Kit.RoundAt(frame, "BACKGROUND", "Round", 8, 1), edge = Kit.RoundAt(frame, "BORDER", "RoundEdge", 8, 1) }
        p.round.fill:Color(N.card[1], N.card[2], N.card[3], 1); p.round.edge:Color(N.edge[1], N.edge[2], N.edge[3], 1)
        p.flat = { p.bg, p.top, p.bottom, p.left, p.right }
        -- 3.55: as peças arredondadas entram em p.parts: os módulos que mostram/escondem um painel percorrendo
        -- p.parts (linhas da lista que sobram, cartões vazios) levam o fundo arredondado junto. Antes ele ficava
        -- aparecendo embaixo da lista dos Saques, por cima do rodapé da Central.
        local shown = p.bg:IsShown()
        for _, g in ipairs({ p.round.fill, p.round.edge }) do
            for _, t in ipairs(g.parts) do
                p.parts[#p.parts + 1] = t
                if shown then t:Show() else t:Hide() end
            end
        end
    end
    if p.round then
        -- o visual escolhido vai pela transparência; mostrar/esconder continua com quem desenha a tela
        p.round.fill:Place(x, y, w, h); p.round.edge:Place(x, y, w, h)
        for _, g in ipairs({ p.round.fill, p.round.edge }) do
            for _, t in ipairs(g.parts) do t:SetAlpha(p.new and 1 or 0) end
        end
        for _, t in ipairs(p.flat) do t:SetAlpha(p.new and 0 or 1) end
    end
    local N = Kit.NEW
    if p.new then p.title:SetTextColor(N.gold[1], N.gold[2], N.gold[3]) else p.title:SetTextColor(1, 0.82, 0) end
    return p
end

function Kit.ShowPanels(frame, on)
    for _, p in pairs(frame.farolPanels or {}) do
        for _, part in ipairs(p.parts) do if on then part:Show() else part:Hide() end end
    end
end

-- Barrinha de progresso feita de texturas (fundo + parte cheia), presa a um painel.
function Kit.Bar(frame, key)
    frame.farolBars = frame.farolBars or {}
    local b = frame.farolBars[key]
    if not b then
        b = { back = frame:CreateTexture(nil, "BORDER"), fill = frame:CreateTexture(nil, "ARTWORK") }
        Fill(b.back, 0.12, 0.12, 0.12, 1); Fill(b.fill, 1, 0.82, 0.2, 1)
        frame.farolBars[key] = b
    end
    return b
end

function Kit.SetBar(b, x, y, w, pct, on, r, g, bl)
    if r then Fill(b.fill, r, g, bl, 1) end
    if Hub.New() then Fill(b.back, Kit.NEW.line[1], Kit.NEW.line[2], Kit.NEW.line[3], 1) else Fill(b.back, 0.12, 0.12, 0.12, 1) end
    b.back:ClearAllPoints(); b.back:SetPoint("TOPLEFT", x, y); b.back:SetSize(w, 6)
    b.fill:ClearAllPoints(); b.fill:SetPoint("TOPLEFT", x, y); b.fill:SetSize(math.max(1, w * math.max(0, math.min(1, pct or 0))), 6)
    if on then b.back:Show(); b.fill:Show() else b.back:Hide(); b.fill:Hide() end
end

Kit.FitPair = FitPair

-- Moldura das janelinhas (aviso e alarme, 3.33): fundo escuro, borda dourada e faixa de cima com o ícone do Farol,
-- como a Central. on = false devolve o visual de sempre (fundo de diálogo do jogo).
function Kit.Popup(frame, on, w, h, glow)
    if frame.SetBackdropColor then pcall(frame.SetBackdropColor, frame, 1, 1, 1, on and 0 or 1) end
    if frame.SetBackdropBorderColor then pcall(frame.SetBackdropBorderColor, frame, 1, 1, 1, on and 0 or 1) end
    if frame.farolBacking then if on then frame.farolBacking:Hide() else frame.farolBacking:Show() end end
    if not frame.farolPopupIcon then
        frame.farolPopupIcon = frame:CreateTexture(nil, "OVERLAY")
        frame.farolPopupIcon:SetSize(20, 20)
        frame.farolPopupIcon:SetTexture("Interface\\AddOns\\Farol\\Media\\Farol")
    end
    -- 3.81: Central moderna = moldura arredondada; as peças lisas ficam transparentes (SetAlpha), nunca escondidas
    local new, N, L = on and Hub.New() or false, Kit.NEW, frame.farolPop
    if new and not L then
        L = {}
        L.shadow = Kit.Round(frame, "BACKGROUND", "Shadow", 12, 6, -8); L.shadow:Color(0, 0, 0, 0.6)
        L.fill = Kit.Round(frame, "BACKGROUND", "Round", 8, 0, -6); L.fill:Color(N.bg[1], N.bg[2], N.bg[3], 1)
        L.head = Kit.RoundAt(frame, "BACKGROUND", "Round", 8, -5); L.head:Color(N.pill[1], N.pill[2], N.pill[3], 1)
        L.low = frame:CreateTexture(nil, "BACKGROUND", nil, -4) -- cantos de baixo da faixa: retos
        Fill(L.low, N.pill[1], N.pill[2], N.pill[3], 1)
        L.line = frame:CreateTexture(nil, "BORDER"); Fill(L.line, N.edge[1], N.edge[2], N.edge[3], 1)
        L.edge = Kit.Round(frame, "BORDER", "RoundEdge", 8, 0, 1)
        frame.farolPop = L
    end
    if L then
        L.shadow:Shown(new); L.fill:Shown(new); L.head:Shown(new); L.edge:Shown(new)
        if new then L.low:Show(); L.line:Show() else L.low:Hide(); L.line:Hide() end
    end
    if frame.title then
        if new then frame.title:SetTextColor(N.gold[1], N.gold[2], N.gold[3]) else frame.title:SetTextColor(1, 0.82, 0) end
    end
    if not on then
        frame.farolPopupIcon:Hide()
        Kit.ShowPanels(frame, false)
        return
    end
    local back = Kit.Panel(frame, "pbg", 0, 0, w, h)
    back.title:SetText(""); back.sub:SetText("")
    Fill(back.bg, 0.07, 0.06, 0.045, 0.97)
    local r, g, b = 0.6, 0.47, 0.2
    if glow then r, g, b = 1, 0.82, 0.2 end -- alarme tocando: borda mais clara
    for _, edge in ipairs({ back.top, back.bottom, back.left, back.right }) do Fill(edge, r, g, b, 1) end
    local top = Kit.Panel(frame, "ptop", 0, 0, w, 32)
    top.title:SetText(""); top.sub:SetText("")
    Fill(top.bg, 0.16, 0.12, 0.07, 0.95)
    if top.bg.SetDrawLayer then pcall(top.bg.SetDrawLayer, top.bg, "BACKGROUND", 2) end -- por cima do fundo
    Kit.ShowPanels(frame, true)
    frame.farolPopupIcon:ClearAllPoints(); frame.farolPopupIcon:SetPoint("TOPLEFT", 10, -6)
    frame.farolPopupIcon:Show()
    if L then
        for _, p in ipairs({ back, top }) do
            for _, t in ipairs({ p.bg, p.top, p.bottom, p.left, p.right }) do t:SetAlpha(new and 0 or 1) end
        end
    end
    if new then
        L.head:Place(1, -1, w - 2, 31)
        L.low:ClearAllPoints(); L.low:SetPoint("TOPLEFT", 1, -20); L.low:SetSize(math.max(1, w - 2), 12)
        L.line:ClearAllPoints(); L.line:SetPoint("TOPLEFT", 1, -32); L.line:SetSize(math.max(1, w - 2), 1)
        if glow then L.edge:Color(1, 0.82, 0.2, 1) else L.edge:Color(0.42, 0.34, 0.2, 1) end
    end
end

-- Faixa colorida do nível do aviso (cor tirada da paleta ns.C, que respeita a opção de daltonismo).
function Kit.ColorOf(code)
    local hex = type(code) == "string" and string.match(code, "^|c%x%x(%x%x%x%x%x%x)")
    if not hex then return 1, 0.82, 0.2 end
    return tonumber(string.sub(hex, 1, 2), 16) / 255, tonumber(string.sub(hex, 3, 4), 16) / 255, tonumber(string.sub(hex, 5, 6), 16) / 255
end
Kit.Fill = Fill

-- Botões da Central (3.46): interruptor (ligar/desligar) e pele dos botões (normal bronze, principal com borda
-- dourada, perigo vermelho com ⚠ — só para apagar). Arte própria (Media/ToggleTrack, ToggleKnob), pintada por cor.
local MEDIA = "Interface\\AddOns\\Farol\\Media\\"
local TOGGLE_W, TOGGLE_H = 36, 18

local function Tint(t, r, g, b, a)
    if t and t.SetVertexColor then t:SetVertexColor(r, g, b, a or 1) end
end

local function PaintToggle(t)
    local on = t.farolOn
    if on then
        Tint(t.edge, 1, 0.84, 0.35); Tint(t.fill, 0.85, 0.7, 0.35); Tint(t.knob, 1, 0.96, 0.86)
    else
        Tint(t.edge, 0.43, 0.36, 0.18); Tint(t.fill, 0.11, 0.09, 0.06); Tint(t.knob, 0.49, 0.45, 0.39)
    end
    t.knob:ClearAllPoints()
    t.knob:SetPoint(on and "RIGHT" or "LEFT", t.edge, on and "RIGHT" or "LEFT", on and -2 or 2, 0)
    t.state:SetText(T(on and "hub_tog_on" or "hub_tog_off"))
    if on then t.state:SetTextColor(1, 0.84, 0.35) else t.state:SetTextColor(0.6, 0.57, 0.5) end
    if t.state:IsShown() then t:SetWidth(Kit.ToggleW()) end -- sem a palavra (Editar Início), a largura é de quem usa
end
-- 3.82: largura do interruptor com a palavra ao lado ("Ligado"/"Desligado" pede mais espaço que "On"/"Off")
function Kit.ToggleW() return T("hub_tog_off") == "Off" and 70 or 104 end

-- Interruptor: clique chama onClick(novo estado); quem chama decide e depois chama :SetOn com o estado real.
function Kit.Toggle(parent, name, onClick)
    local t = CreateFrame("Button", name, parent)
    t:SetSize(70, 22)
    t.edge = t:CreateTexture(nil, "BORDER")
    t.edge:SetTexture(MEDIA .. "ToggleTrack"); t.edge:SetSize(TOGGLE_W, TOGGLE_H); t.edge:SetPoint("RIGHT", 0, 0)
    t.fill = t:CreateTexture(nil, "ARTWORK")
    t.fill:SetTexture(MEDIA .. "ToggleTrack"); t.fill:SetSize(TOGGLE_W - 2, TOGGLE_H - 2); t.fill:SetPoint("CENTER", t.edge, "CENTER", 0, 0)
    t.knob = t:CreateTexture(nil, "OVERLAY")
    t.knob:SetTexture(MEDIA .. "ToggleKnob"); t.knob:SetSize(TOGGLE_H - 4, TOGGLE_H - 4)
    t.state = t:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    t.state:SetPoint("RIGHT", t.edge, "LEFT", -6, 0); t.state:SetJustifyH("RIGHT")
    t.farolOn = false
    function t:SetOn(value) self.farolOn = value and true or false; PaintToggle(self) end
    t:SetScript("OnClick", function(self) if onClick then onClick(not self.farolOn) end end)
    t:SetScript("OnEnter", function(self)
        if not self.farolTip then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(self.farolTip, 1, 1, 1, true)
        GameTooltip:AddLine(T(self.farolOn and "hub_tog_click_off" or "hub_tog_click_on"), 0.75, 0.75, 0.75, true)
        GameTooltip:Show()
    end)
    t:SetScript("OnLeave", function() GameTooltip:Hide() end)
    PaintToggle(t)
    return t
end

-- Visual novo (3.53): peças arredondadas em 9 partes (Media/Round, RoundEdge, Shadow: brancas, pintadas por cor) que
-- seguem o tamanho do quadro, e os ícones de linha das seções (Media/Icons: atlas 8 x 4 de 32 px).
Hub.ICON_CELLS = { home = 1, start = 2, chars = 3, profs = 4, recipes = 5, reps = 6, timeline = 7, goals = 8,
    quests = 9, runs = 10, combat = 11, where = 12, search = 12, keep = 13, loot = 14, mail = 15, tasks = 16,
    notes = 17, alarms = 18, warnings = 19, settings = 20, clock = 21, coin = 22, spark = 23, shop = 14, checklist = 16, trades = 4, spend = 22, perf = 24,
    cmds = 17, news = 23 }
function Kit.Icon(tex, key)
    local i = Hub.ICON_CELLS[key]
    if not (tex and i) then return false end
    local col, row = (i - 1) % 8, math.floor((i - 1) / 8)
    tex:SetTexture(MEDIA .. "Icons")
    tex:SetTexCoord(col / 8, (col + 1) / 8, row / 4, (row + 1) / 4)
    return true
end

local SLICES = { { 0, 0.25, 0, 0.25 }, { 0.25, 0.75, 0, 0.25 }, { 0.75, 1, 0, 0.25 },
    { 0, 0.25, 0.25, 0.75 }, { 0.25, 0.75, 0.25, 0.75 }, { 0.75, 1, 0.25, 0.75 },
    { 0, 0.25, 0.75, 1 }, { 0.25, 0.75, 0.75, 1 }, { 0.75, 1, 0.75, 1 } }
-- c = tamanho do canto na tela; out = quanto passa para fora do quadro (a sombra); sub = subcamada.
function Kit.Round(frame, layer, file, c, out, sub)
    local g = { parts = {} }
    for i, sl in ipairs(SLICES) do
        local t = frame:CreateTexture(nil, layer, nil, sub or 0)
        t:SetTexture(MEDIA .. file); t:SetTexCoord(sl[1], sl[2], sl[3], sl[4])
        g.parts[i] = t
    end
    local p = g.parts
    -- out: número (igual nos 4 lados) ou { esquerda, cima, direita, baixo }
    local ol, ot, orr, ob
    if type(out) == "table" then ol, ot, orr, ob = out[1], out[2], out[3], out[4] else ol = out or 0; ot, orr, ob = ol, ol, ol end
    p[1]:SetSize(c, c); p[1]:SetPoint("TOPLEFT", -ol, ot)
    p[3]:SetSize(c, c); p[3]:SetPoint("TOPRIGHT", orr, ot)
    p[7]:SetSize(c, c); p[7]:SetPoint("BOTTOMLEFT", -ol, -ob)
    p[9]:SetSize(c, c); p[9]:SetPoint("BOTTOMRIGHT", orr, -ob)
    p[2]:SetPoint("TOPLEFT", p[1], "TOPRIGHT"); p[2]:SetPoint("BOTTOMRIGHT", p[3], "BOTTOMLEFT")
    p[8]:SetPoint("TOPLEFT", p[7], "TOPRIGHT"); p[8]:SetPoint("BOTTOMRIGHT", p[9], "BOTTOMLEFT")
    p[4]:SetPoint("TOPLEFT", p[1], "BOTTOMLEFT"); p[4]:SetPoint("BOTTOMRIGHT", p[7], "TOPRIGHT")
    p[6]:SetPoint("TOPLEFT", p[3], "BOTTOMLEFT"); p[6]:SetPoint("BOTTOMRIGHT", p[9], "TOPRIGHT")
    p[5]:SetPoint("TOPLEFT", p[1], "BOTTOMRIGHT"); p[5]:SetPoint("BOTTOMRIGHT", p[9], "TOPLEFT")
    function g:Color(r, gg, b, a) for _, t in ipairs(self.parts) do Tint(t, r, gg, b, a) end end
    function g:Shown(on) for _, t in ipairs(self.parts) do if on then t:Show() else t:Hide() end end end
    return g
end

-- Mesmas 9 partes, mas num retângulo (x, y, w, h) dentro do quadro: os painéis das janelas encaixadas (3.54).
function Kit.RoundAt(frame, layer, file, c, sub)
    local g = { parts = {}, c = c }
    for i, sl in ipairs(SLICES) do
        local t = frame:CreateTexture(nil, layer, nil, sub or 0)
        t:SetTexture(MEDIA .. file); t:SetTexCoord(sl[1], sl[2], sl[3], sl[4])
        g.parts[i] = t
    end
    function g:Place(x, y, w, h)
        w, h = math.max(2, w or 2), math.max(2, h or 2)
        local k = math.max(1, math.min(self.c, math.floor(w / 2), math.floor(h / 2)))
        local mw, mh = math.max(1, w - 2 * k), math.max(1, h - 2 * k)
        local spots = { { x, y, k, k }, { x + k, y, mw, k }, { x + w - k, y, k, k },
            { x, y - k, k, mh }, { x + k, y - k, mw, mh }, { x + w - k, y - k, k, mh },
            { x, y - h + k, k, k }, { x + k, y - h + k, mw, k }, { x + w - k, y - h + k, k, k } }
        for i, t in ipairs(self.parts) do
            local sp = spots[i]
            t:ClearAllPoints(); t:SetPoint("TOPLEFT", frame, "TOPLEFT", sp[1], sp[2]); t:SetSize(sp[3], sp[4])
        end
    end
    function g:Color(r, gg, b, a) for _, t in ipairs(self.parts) do Tint(t, r, gg, b, a) end end
    function g:Shown(on) for _, t in ipairs(self.parts) do if on then t:Show() else t:Hide() end end end
    return g
end

Kit.NEW = { bg = { 0.078, 0.067, 0.047 }, card = { 0.115, 0.096, 0.07 }, edge = { 0.23, 0.19, 0.135 },
    line = { 0.17, 0.145, 0.105 }, gold = { 0.91, 0.75, 0.42 }, side = { 0.059, 0.051, 0.035 }, pill = { 0.165, 0.13, 0.075 } }

-- Cartão no visual novo (on) ou de volta ao de sempre (off): fundo e borda arredondados, sombra, faixa de título com
-- ícone. Reversível: só mostra/esconde peças e muda posições; quem nunca ligou não recebe nada.
function Kit.Look(card, on, icon)
    if not card then return end
    local N = Kit.NEW
    if on and not card.farolLook then
        local L = {}
        L.shadow = Kit.Round(card, "BACKGROUND", "Shadow", 12, 6, -8); L.shadow:Color(0, 0, 0, 0.55)
        L.fill = Kit.Round(card, "BACKGROUND", "Round", 8, 0, -6); L.fill:Color(N.card[1], N.card[2], N.card[3], 1)
        L.edge = Kit.Round(card, "BORDER", "RoundEdge", 8, 0, -1); L.edge:Color(N.edge[1], N.edge[2], N.edge[3], 1)
        L.icon = card:CreateTexture(nil, "OVERLAY"); L.icon:SetSize(14, 14); L.icon:SetPoint("TOPLEFT", 12, -8)
        card.farolLook = L
    end
    local L = card.farolLook
    if not L then return end
    card.farolNew = on and true or false
    L.shadow:Shown(on); L.fill:Shown(on); L.edge:Shown(on)
    local w = card.farolW or card:GetWidth() or 0
    if on then
        if card.SetBackdropColor then card:SetBackdropColor(0, 0, 0, 0) end
        if card.SetBackdropBorderColor then card:SetBackdropBorderColor(0, 0, 0, 0) end
        local hasIcon = icon and Kit.Icon(L.icon, icon)
        if hasIcon then Tint(L.icon, N.gold[1], N.gold[2], N.gold[3], 1); L.icon:Show() else L.icon:Hide() end
        card.title:ClearAllPoints(); card.title:SetPoint("TOPLEFT", hasIcon and 32 or 12, -9)
        card.title:SetTextColor(N.gold[1], N.gold[2], N.gold[3])
        card.farolPad = hasIcon and 20 or 0
        if card.line then
            card.line:ClearAllPoints(); card.line:SetPoint("TOPLEFT", 1, -30); card.line:SetSize(math.max(1, w - 2), 1)
            Fill(card.line, N.line[1], N.line[2], N.line[3], 1)
        end
        if card.sub then card.sub:ClearAllPoints(); card.sub:SetPoint("TOPRIGHT", -12, -10) end
        card.farolTop = -37
    else
        if card.SetBackdropColor then card:SetBackdropColor(0.09, 0.075, 0.05, 0.95) end
        if card.SetBackdropBorderColor then card:SetBackdropBorderColor(0.6, 0.47, 0.2, 1) end
        L.icon:Hide()
        card.title:ClearAllPoints(); card.title:SetPoint("TOPLEFT", 12, -10)
        card.title:SetTextColor(1, 0.82, 0)
        card.farolPad = 0
        if card.line then
            card.line:ClearAllPoints(); card.line:SetPoint("TOPLEFT", 10, -26); card.line:SetSize(math.max(1, w - 20), 1)
            Fill(card.line, 0.6, 0.47, 0.2, 0.5)
        end
        if card.sub then card.sub:ClearAllPoints(); card.sub:SetPoint("TOPRIGHT", -12, -12) end
        card.farolTop = nil
    end
    local top = card.farolTop or -32
    for i, row in ipairs(card.rows or {}) do
        if row.left and row.right then -- 3.57: cartões com linhas próprias (Busca) não têm rótulo + valor
            row.left:ClearAllPoints(); row.left:SetPoint("TOPLEFT", 12, top - (i - 1) * 18)
            row.right:ClearAllPoints(); row.right:SetPoint("TOPRIGHT", -12, top - (i - 1) * 18)
        end
    end
end

-- Pele de um botão do jogo (UIPanelButtonTemplate), reversível: kind = "normal" | "primary" | "danger" | nil (volta
-- ao do jogo). Só esconde (alfa 0) as partes do modelo; nada do botão muda de lugar ou de função.
local SKIN = {
    normal  = { bg = { 0.18, 0.14, 0.07 }, edge = { 0.54, 0.42, 0.18 }, text = { 1, 0.84, 0.35 } },
    primary = { bg = { 0.34, 0.24, 0.07 }, edge = { 1, 0.84, 0.35 },    text = { 1, 0.84, 0.35 } },
    danger  = { bg = { 0.5, 0.12, 0.08 },  edge = { 1, 0.54, 0.42 },    text = { 1, 0.88, 0.82 } },
}
local NEW_SKIN = {
    normal  = { bg = { 0.17, 0.135, 0.08 }, edge = { 0.36, 0.29, 0.17 }, text = { 0.91, 0.75, 0.42 } },
    primary = { bg = { 0.91, 0.76, 0.35 },  edge = { 1, 0.88, 0.55 },    text = { 0.07, 0.05, 0.01 }, flat = true },
    danger  = { bg = { 0.5, 0.13, 0.08 },   edge = { 0.77, 0.31, 0.24 }, text = { 1, 0.89, 0.85 } },
}
-- 3.80.1: a fonte do jogo tem sombra preta; no botão dourado (texto escuro) ela borra as letras. Ali a sombra some e
-- volta igual quando o botão deixa de ser o principal.
local function TextShadow(b, fs, flat)
    if not (fs and fs.SetShadowColor) then return end
    if flat then
        if not b.farolShadow then
            local ok, r, g, bl, a = pcall(fs.GetShadowColor, fs)
            if ok and type(r) == "number" and type(g) == "number" and type(bl) == "number" and type(a) == "number" then
                b.farolShadow = { r, g, bl, a }
            else
                b.farolShadow = { 0, 0, 0, 1 }
            end
        end
        fs:SetShadowColor(0, 0, 0, 0)
    elseif b.farolShadow then
        local s = b.farolShadow
        fs:SetShadowColor(s[1], s[2], s[3], s[4])
        b.farolShadow = nil
    end
end
-- Texto com cor própria (ex.: cinza de "desligado") também não se lê no dourado: ali vale só o texto escuro.
local function PlainText(b)
    local text = b.GetText and b:GetText()
    if type(text) ~= "string" or not string.find(text, "|c", 1, true) then return end
    b:SetText((string.gsub(string.gsub(text, "|c%x%x%x%x%x%x%x%x", ""), "|r", "")))
end

local function GameParts(b)
    local parts = {}
    for _, key in ipairs({ "Left", "Middle", "Right" }) do
        local tex = b[key]
        if type(tex) == "table" then parts[#parts + 1] = tex end
    end
    for _, get in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetHighlightTexture", "GetDisabledTexture" }) do
        if type(b[get]) == "function" then
            local ok, tex = pcall(b[get], b)
            if ok and type(tex) == "table" then parts[#parts + 1] = tex end
        end
    end
    return parts
end

function Kit.Skin(b, kind)
    if not b then return end
    local style = SKIN[kind]
    if not style and not b.farolSkinParts then return end
    if not b.farolSkinParts then
        local p = {}
        p.bg = b:CreateTexture(nil, "BACKGROUND"); p.bg:SetPoint("TOPLEFT", 1, -1); p.bg:SetPoint("BOTTOMRIGHT", -1, 1)
        p.hl = b:CreateTexture(nil, "HIGHLIGHT"); p.hl:SetPoint("TOPLEFT", 1, -1); p.hl:SetPoint("BOTTOMRIGHT", -1, 1)
        Fill(p.hl, 1, 0.9, 0.6, 0.12)
        p.edges = {}
        for i, side in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
            local e = b:CreateTexture(nil, "BORDER")
            e:SetPoint(side[1]); e:SetPoint(side[2])
            if i <= 2 then e:SetHeight(1) else e:SetWidth(1) end
            p.edges[i] = e
        end
        p.alert = b:CreateTexture(nil, "OVERLAY")
        p.alert:SetTexture("Interface\\DialogFrame\\UI-Dialog-Icon-AlertNew"); p.alert:SetSize(14, 14); p.alert:SetPoint("LEFT", 6, 0)
        b.farolSkinParts = p
    end
    local p = b.farolSkinParts
    local all = { p.bg, p.hl, p.alert, p.edges[1], p.edges[2], p.edges[3], p.edges[4] }
    local fs = b.GetFontString and b:GetFontString()
    Kit.skinned[b] = true
    -- 3.54: no visual novo, cantos arredondados (arte própria) e o principal cheio de dourado com texto escuro
    local new = style and Hub.New()
    if new and not p.round then
        p.round = Kit.Round(b, "BACKGROUND", "Round", 6, 0, 1)
        p.redge = Kit.Round(b, "BORDER", "RoundEdge", 6, 0, 1)
    end
    if p.round then p.round:Shown(new); p.redge:Shown(new) end
    if not style then
        for _, part in ipairs(all) do part:Hide() end
        for _, part in ipairs(GameParts(b)) do if part.SetAlpha then part:SetAlpha(1) end end
        if fs and fs.SetTextColor then fs:SetTextColor(1, 0.82, 0) end
        TextShadow(b, fs, false)
        if fs and b.farolSkin == "danger" then fs:ClearAllPoints(); fs:SetPoint("CENTER", 0, 0) end
        b.farolSkin = nil
        return
    end
    for _, part in ipairs(GameParts(b)) do if part.SetAlpha then part:SetAlpha(0) end end
    for _, part in ipairs(all) do part:Show() end
    Fill(p.bg, style.bg[1], style.bg[2], style.bg[3], 0.95)
    for _, e in ipairs(p.edges) do Fill(e, style.edge[1], style.edge[2], style.edge[3], 1) end
    if new then
        style = NEW_SKIN[kind]
        p.bg:Hide(); for _, e in ipairs(p.edges) do e:Hide() end
        p.round:Color(style.bg[1], style.bg[2], style.bg[3], 1); p.redge:Color(style.edge[1], style.edge[2], style.edge[3], 1)
    end
    if kind == "danger" then p.alert:Show() else p.alert:Hide() end
    -- o ⚠ fica à esquerda: o texto anda 8 px para a direita para não encostar nele
    if fs and (kind == "danger" or b.farolSkin == "danger") then
        fs:ClearAllPoints(); fs:SetPoint("CENTER", kind == "danger" and 8 or 0, 0)
    end
    if style.flat then PlainText(b) end
    if fs and fs.SetTextColor then fs:SetTextColor(style.text[1], style.text[2], style.text[3]) end
    TextShadow(b, fs, style.flat)
    b.farolSkin = kind
end

-- 3.54: caixinha de marcar vira interruptor (só a aparência: o clique, o GetChecked e o OnClick continuam os do
-- jogo). Reversível: on = false devolve as texturas do jogo.
local function CheckTextures(cb)
    local list = {}
    for _, get in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetHighlightTexture", "GetCheckedTexture",
        "GetDisabledCheckedTexture", "GetDisabledTexture" }) do
        if type(cb[get]) == "function" then
            local ok, tex = pcall(cb[get], cb)
            if ok and type(tex) == "table" then list[#list + 1] = tex end
        end
    end
    return list
end

local function PaintCheck(cb)
    local t = cb.farolTog
    if not (t and cb.farolTogOn) then return end
    local on = cb.GetChecked and cb:GetChecked() and true or false
    if on then
        Tint(t.edge, 1, 0.84, 0.35); Tint(t.fill, 0.85, 0.66, 0.3); Tint(t.knob, 1, 0.96, 0.86)
    else
        Tint(t.edge, 0.43, 0.36, 0.18); Tint(t.fill, 0.11, 0.09, 0.06); Tint(t.knob, 0.49, 0.45, 0.39)
    end
    t.knob:ClearAllPoints()
    t.knob:SetPoint(on and "RIGHT" or "LEFT", t.edge, on and "RIGHT" or "LEFT", on and -2 or 2, 0)
    t.farolShowsOn = on
    -- desativada (opção que depende de outra): apagada, como a caixinha do jogo
    local ok, enabled = pcall(cb.IsEnabled, cb)
    t.farolEnabled = not (ok and enabled == false)
    local a = t.farolEnabled and 1 or 0.4
    for _, part in ipairs({ t.edge, t.fill, t.knob }) do if part.SetAlpha then part:SetAlpha(a) end end
end
Kit.PaintCheck = PaintCheck

function Kit.CheckLook(cb, on)
    if not cb then return end
    if on and not cb.farolTog then
        local t = {}
        t.edge = cb:CreateTexture(nil, "ARTWORK"); t.edge:SetTexture(MEDIA .. "ToggleTrack"); t.edge:SetSize(28, 14)
        t.edge:SetPoint("CENTER", 0, 0)
        t.fill = cb:CreateTexture(nil, "ARTWORK", nil, 1); t.fill:SetTexture(MEDIA .. "ToggleTrack"); t.fill:SetSize(26, 12)
        t.fill:SetPoint("CENTER", t.edge, "CENTER", 0, 0)
        t.knob = cb:CreateTexture(nil, "OVERLAY"); t.knob:SetTexture(MEDIA .. "ToggleKnob"); t.knob:SetSize(10, 10)
        cb.farolTog = t
        -- quem marca pelo código (atualizar a janela) também repinta; o clique do jogador, pelo OnClick
        local set = cb.SetChecked
        if type(set) == "function" then
            cb.SetChecked = function(self, value) set(self, value); PaintCheck(self) end
        end
        if cb.HookScript then cb:HookScript("OnClick", PaintCheck) end
    end
    local t = cb.farolTog
    if not t then return end
    cb.farolTogOn = on and true or false
    for _, part in ipairs({ t.edge, t.fill, t.knob }) do if on then part:Show() else part:Hide() end end
    for _, tex in ipairs(CheckTextures(cb)) do if tex.SetAlpha then tex:SetAlpha(on and 0 or 1) end end
    PaintCheck(cb)
end

-- Caixa de texto do jogo (InputBoxTemplate) com fundo escuro arredondado; a borda fica dourada com o foco.
local function PaintBox(box)
    local L = box.farolBox
    if not (L and box.farolBoxOn) then return end
    local focus = box.HasFocus and box:HasFocus()
    if focus then L.edge:Color(0.79, 0.6, 0.24, 1) else L.edge:Color(Kit.NEW.edge[1], Kit.NEW.edge[2], Kit.NEW.edge[3], 1) end
end

function Kit.BoxLook(box, on)
    if not box then return end
    if on and not box.farolBox then
        -- o texto do modelo começa na borda da caixa; o fundo sobra 6 px para a esquerda, como as texturas do jogo
        local L = { fill = Kit.Round(box, "BACKGROUND", "Round", 6, { 6, 1, 1, 1 }, -6),
            edge = Kit.Round(box, "BORDER", "RoundEdge", 6, { 6, 1, 1, 1 }, -1) }
        L.fill:Color(0.043, 0.035, 0.027, 1)
        box.farolBox = L
        if box.HookScript then
            box:HookScript("OnEditFocusGained", PaintBox)
            box:HookScript("OnEditFocusLost", PaintBox)
        end
    end
    local L = box.farolBox
    if not L then return end
    box.farolBoxOn = on and true or false
    L.fill:Shown(on); L.edge:Shown(on)
    for _, key in ipairs({ "Left", "Middle", "Right" }) do
        local tex = box[key]
        if type(tex) == "table" and tex.SetAlpha then tex:SetAlpha(on and 0 or 1) end
    end
    PaintBox(box)
end

-- Passa pelos quadros de uma tela (janela encaixada ou página) e veste botões, caixinhas e caixas de texto do jogo.
-- on = false tira só o que esta função vestiu (os botões que o próprio módulo veste continuam com ele).
local function IsGameButton(b) return type(b.Left) == "table" and type(b.Middle) == "table" and type(b.Right) == "table" end
function Kit.SkinTree(root, on, depth, maxDepth)
    if not (root and root.GetChildren) then return end
    depth = depth or 0
    if depth > (maxDepth or 6) then return end
    -- 3.59: sem filhos = nada a percorrer (a maioria dos quadros); evita criar uma tabela por quadro a cada segundo
    if root.GetNumChildren then
        local okN, count = pcall(root.GetNumChildren, root)
        if okN and count == 0 then return end
    end
    local kids = { pcall(root.GetChildren, root) }
    if kids[1] ~= true then return end -- erro do jogo ao ler: deixa como está
    for i = 2, #kids do
        local kid = kids[i]
        if type(kid) == "table" then
            local ok, kind = pcall(kid.GetObjectType, kid)
            kind = ok and kind or nil
            -- 3.59: o que já está vestido não é vestido de novo a cada segundo (só repinta se ficou ativa/desativada)
            if kind == "CheckButton" then
                local t = kid.farolTog
                if on and t and kid.farolTogOn then
                    local okE, enabled = pcall(kid.IsEnabled, kid)
                    if t.farolEnabled ~= not (okE and enabled == false) then PaintCheck(kid) end
                elseif on or t then
                    Kit.CheckLook(kid, on)
                end
            elseif kind == "EditBox" then
                if IsGameButton(kid) and (on or kid.farolBox) and not (on and kid.farolBoxOn) then Kit.BoxLook(kid, on) end
            elseif kind == "Button" and IsGameButton(kid) then
                if on and not kid.farolSkin then Kit.Skin(kid, "normal"); kid.farolAutoSkin = true
                elseif not on and kid.farolAutoSkin then kid.farolAutoSkin = nil; Kit.Skin(kid, nil) end
            end
            Kit.SkinTree(kid, on, depth + 1, maxDepth)
        end
    end
end

-- Texto solto de um painel (some junto com os painéis fora da Central). justify: "LEFT" (padrão) ou "RIGHT".
-- 3.56: tamanho da janela encaixada para o layout em cartões: o espaço que a Central deu no visual novo
-- (frame.farolArea), senão o tamanho de sempre (dw x dh).
function Kit.Area(frame, dw, dh)
    local a = frame and frame.farolArea
    if a and type(a[1]) == "number" and type(a[2]) == "number" and a[1] == a[1] and a[2] == a[2] then
        return math.max(dw, a[1]), math.max(dh, a[2])
    end
    return dw, dh
end

function Kit.Text(frame, key, template, x, y, w, justify)
    frame.farolPanels = frame.farolPanels or {}
    local p = frame.farolPanels["text:" .. key]
    if not p then
        local fs = frame:CreateFontString(nil, "OVERLAY", template or "GameFontHighlight")
        if fs.SetWordWrap then fs:SetWordWrap(false) end
        p = { parts = { fs }, fs = fs }
        frame.farolPanels["text:" .. key] = p
    end
    local fs = p.fs
    fs:ClearAllPoints()
    fs:SetWidth(w or 200)
    fs:SetJustifyH(justify or "LEFT")
    fs:SetPoint("TOPLEFT", x, y)
    fs:Show()
    return fs
end

-- 3.86: nome com uma linha fina embaixo = clicar abre a ficha. Largura do texto na tela, sem passar do espaço dele.
local function NameWidth(fs, name)
    local text = name and fs:GetText()
    if name then fs:SetText(name) end
    local ok, w = pcall(fs.GetStringWidth, fs)
    if name then fs:SetText(text) end
    if not (ok and type(w) == "number" and w == w and w > 0) then return nil end
    local ok2, room = pcall(fs.GetWidth, fs)
    if ok2 and type(room) == "number" and room == room and room > 0 then w = math.min(w, room) end
    return math.min(math.ceil(w), 2000)
end

-- Só a linha (onde a linha inteira da lista já abre a ficha). name = a parte do texto que fica sublinhada.
function Kit.Underline(parent, fs, on, name)
    local line = fs.farolLine
    local w = on and Hub.Enabled() and NameWidth(fs, name) or nil
    if not w then if line then line:Hide() end return nil end
    if not line then
        line = parent:CreateTexture(nil, "ARTWORK")
        line:SetHeight(1)
        line:SetPoint("TOPLEFT", fs, "BOTTOMLEFT", 0, 0)
        Fill(line, 0.85, 0.7, 0.35, 0.8)
        fs.farolLine = line
    end
    line:SetWidth(w); line:Show()
    return w
end

-- Personagens com ficha; a lista é lida uma vez por quadro do jogo (uma tela pode ter 40 nomes).
local known, knownAt
local function HasSheet(name)
    local now = GetTime and GetTime() or nil
    if not known or now ~= knownAt then
        known, knownAt = {}, now
        local ok, list = pcall(ns.CharDetails)
        for _, c in ipairs(ok and type(list) == "table" and list or {}) do if c.name then known[c.name] = true end end
    end
    return known[name] == true
end

-- Nome que abre a ficha: kind = "item" (value = número) ou "char" (value = nome); value nil = sem link. O resto da linha
-- continua com o clique dela; com Shift/Ctrl o clique também é o dela (link do item no chat).
function Kit.Link(parent, fs, kind, value, name)
    local hit = fs.farolLink
    local on = Hub.Enabled() and value ~= nil
    if on and kind == "char" then on = HasSheet(value) elseif on then on = ns.ItemSheet ~= nil and ns.ItemSheet.Valid(value) end
    local w = Kit.Underline(parent, fs, on, name)
    if not w then if hit then hit:Hide() end return end
    if not hit then
        hit = CreateFrame("Button", nil, parent)
        hit.farolOverlay = true -- fica sobre o nome (tests/layout_check.lua)
        hit:SetPoint("LEFT", fs, "LEFT", 0, 0); hit:SetHeight(16)
        hit:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        hit:SetScript("OnClick", function(self, button)
            local mod = (IsShiftKeyDown and IsShiftKeyDown()) or (IsControlKeyDown and IsControlKeyDown())
            if not mod then
                GameTooltip:Hide()
                if self.kind == "char" then if ns.Sheet and ns.Sheet.Open(self.value) then return end
                elseif ns.ItemSheet and ns.ItemSheet.Open(self.value) then return end
            end
            local click = parent:GetObjectType() == "Button" and parent:GetScript("OnClick")
            if click then click(parent, button) end
        end)
        hit:SetScript("OnEnter", function(self)
            GameTooltip:Hide()
            local enter = parent:GetScript("OnEnter")
            if enter then enter(parent) end
            if not GameTooltip:IsShown() then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                if self.kind == "char" then GameTooltip:AddLine(self.value, 1, 0.82, 0)
                elseif not (GameTooltip.SetItemByID and pcall(GameTooltip.SetItemByID, GameTooltip, self.value)) then
                    GameTooltip:AddLine(ns.Where and ns.Where.NameOf(self.value) or "", 1, 1, 1)
                end
            end
            GameTooltip:AddLine(T("kit_link_tip"), 1, 0.82, 0.2)
            GameTooltip:Show()
        end)
        hit:SetScript("OnLeave", function() GameTooltip:Hide() end)
        fs.farolLink = hit
    end
    hit.kind, hit.value = kind, value
    hit:SetWidth(w); hit:Show()
end

-- Número em destaque com o rótulo pequeno em cima ("Você tem" / "123g 45s").
function Kit.Stat(frame, key, x, y, w, label, value)
    ns.Dim(Kit.Text(frame, key .. ".l", "GameFontHighlightSmall", x, y, w)):SetText(label or "")
    Kit.Text(frame, key .. ".v", "GameFontHighlightLarge", x, y - 14, w):SetText(value or "--")
end

function Kit.Line(card, y, w)
    local line = {}
    line.left = card:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    line.left:SetPoint("TOPLEFT", 12, y)
    line.right = card:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    line.right:SetPoint("TOPRIGHT", -12, y)
    line.right:SetJustifyH("RIGHT")
    line.right:SetWidth(w - 160)
    if line.right.SetWordWrap then line.right:SetWordWrap(false) end
    return line
end

-- Trilha 0..cap com marcas (ex.: 75/150/225/300), o que já havia (verde), o que subiu (dourado) e o limite (laranja).
function Kit.Track(card, x, y, w)
    local t = { x = x, w = w, ticks = {}, labels = {} }
    t.back = card:CreateTexture(nil, "BORDER"); t.back:SetPoint("TOPLEFT", x, y); t.back:SetSize(w, 12)
    Fill(t.back, 0.1, 0.1, 0.1, 1)
    t.base = card:CreateTexture(nil, "ARTWORK"); t.base:SetPoint("TOPLEFT", x, y); t.base:SetHeight(12)
    Fill(t.base, 0.25, 0.7, 0.25, 1)
    t.gain = card:CreateTexture(nil, "ARTWORK"); t.gain:SetPoint("TOPLEFT", t.base, "TOPRIGHT", 0, 0); t.gain:SetHeight(12)
    Fill(t.gain, 1, 0.82, 0.2, 1)
    t.limit = card:CreateTexture(nil, "OVERLAY"); t.limit:SetSize(3, 20)
    Fill(t.limit, 1, 0.54, 0.2, 1)
    t.limitText = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    t.y = y
    for i = 1, 5 do
        t.ticks[i] = card:CreateTexture(nil, "OVERLAY"); t.ticks[i]:SetSize(2, 16); Fill(t.ticks[i], 0.8, 0.64, 0.3, 1)
        t.labels[i] = ns.Dim(card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    end
    return t
end

function Kit.SetTrack(t, start, level, limit, marks, names)
    local cap = marks[#marks]
    if Hub.New() then Fill(t.back, Kit.NEW.line[1], Kit.NEW.line[2], Kit.NEW.line[3], 1) else Fill(t.back, 0.1, 0.1, 0.1, 1) end
    local function X(v) return t.x + math.max(0, math.min(1, v / cap)) * t.w end
    t.base:SetWidth(math.max(1, X(start) - t.x))
    local gain = X(level) - X(start)
    if gain >= 1 then t.gain:SetWidth(gain); t.gain:Show() else t.gain:Hide() end
    t.limit:ClearAllPoints(); t.limit:SetPoint("TOP", t.back, "TOPLEFT", X(limit) - t.x, 4)
    t.limitText:ClearAllPoints(); t.limitText:SetPoint("BOTTOM", t.limit, "TOP", 0, 1)
    t.limitText:SetText(string.format(T("hub_limit"), limit))
    for i = 1, 5 do
        local v = marks[i]
        if v then
            t.ticks[i]:ClearAllPoints(); t.ticks[i]:SetPoint("TOP", t.back, "TOPLEFT", X(v) - t.x, 2)
            t.labels[i]:ClearAllPoints(); t.labels[i]:SetPoint("TOP", t.ticks[i], "BOTTOM", 0, -1)
            t.labels[i]:SetText(v .. " · " .. (names[i] or ""))
            t.ticks[i]:Show(); t.labels[i]:Show()
        else
            t.ticks[i]:Hide(); t.labels[i]:Hide()
        end
    end
end

---------------------------------------------------------------------------
-- Página Profissões (3.28): um cartão por profissão com a trilha 75/150/225/300, o limite e o ganho da sessão.
---------------------------------------------------------------------------

local PROF_CARDS = 5
local profStart = {} -- [nome] = nível na primeira leitura desta sessão (só na memória)

local function ReadProfs()
    if not ns.ReadProfessions then return {} end
    local ok, list = pcall(ns.ReadProfessions)
    if not ok or type(list) ~= "table" then return {} end
    local out = {}
    for _, p in ipairs(list) do
        if type(p) == "table" and type(p.name) == "string" then
            local level, max = Num(p.level, 0, 1000), Num(p.max, 1, 1000)
            if level and max then
                out[#out + 1] = { name = p.name, level = level, max = max }
                if profStart[p.name] == nil or profStart[p.name] > level then profStart[p.name] = level end
            end
        end
    end
    return out
end
Hub.ReadProfs = ReadProfs

local RANKS = { 75, 150, 225, 300, 375 }
local function RankIndex(max)
    for i, v in ipairs(RANKS) do if max <= v then return i end end
    return #RANKS
end

local function BuildProfs(page)
    local W = WIDTH - SIDE_W - 24
    page.cards = {}
    for i = 1, PROF_CARDS do
        local card = Kit.Card(page, 0, -(i - 1) * 100, W, 94)
        card.track = Kit.Track(card, 20, -48, W - 110) -- folga para o rótulo da última marca
        card.session = Kit.Line(card, -76, W)
        page.cards[i] = card
    end
    page.empty = ns.Dim(page:CreateFontString(nil, "OVERLAY", "GameFontHighlight"))
    page.empty:SetPoint("TOPLEFT", 6, -6)
end

local function RefreshProfs(page)
    local list = ReadProfs()
    if #list == 0 then page.empty:SetText(T("hub_profs_empty")); page.empty:Show() else page.empty:Hide() end
    local seconds = ns.GetSessionSeconds and ns.GetSessionSeconds() or 0
    for i, card in ipairs(page.cards) do
        local p = list[i]
        if p then
            local rank = RankIndex(p.max)
            local marks, names = {}, {}
            local top = math.max(4, rank)
            for r = 1, top do marks[r] = RANKS[r]; names[r] = T("hub_rank" .. r) end
            card.title:SetText(p.name)
            card.badge:SetText("[" .. T("hub_rank" .. rank) .. "]")
            local left = p.max - p.level
            local sub = p.level .. " / " .. p.max
            if left == 0 then sub = sub .. " · " .. ns.C.warn .. T("hub_at_limit") .. "|r"
            elseif left <= 15 then sub = sub .. " · " .. ns.C.warn .. string.format(T("hub_to_limit"), left) .. "|r" end
            card.sub:SetText(sub)
            local start = math.min(profStart[p.name] or p.level, p.level)
            Kit.SetTrack(card.track, start, p.level, p.max, marks, names)
            local gain = p.level - start
            card.session.left:SetText(left == 0 and rank < #RANKS and T("hub_next_step") or T("hub_this_session"))
            if left == 0 and rank < #RANKS then
                card.session.right:SetText(ns.C.warn .. string.format(T("hub_train"), T("hub_rank" .. (rank + 1))) .. "|r")
            elseif gain > 0 then
                local text = ns.C.good .. "+" .. gain .. "|r " .. T("hub_points")
                if seconds >= 600 then text = text .. " · " .. string.format(T("hub_per_hour"), math.floor(gain * 3600 / seconds + 0.5)) end
                card.session.right:SetText(text)
            else
                card.session.right:SetText(ns.C.dim .. T("hub_no_change") .. "|r")
            end
            card:Show()
        else
            card:Hide()
        end
    end
end

---------------------------------------------------------------------------
-- Página Personagens (3.28): tabela do reino + instâncias salvas + descanso.
---------------------------------------------------------------------------

local CHAR_ROWS = 8
local COLS = { 12, 196, 232, 368, 476, 596 } -- personagem, nível, ouro, descanso, Pedra, visto ("Yesterday 21:31" cabe)
local BANNER_H, ASK_H = 40, 62               -- faixa de cima (sugestão ou Desfazer) e confirmação de "esquecer" (3.37)

local function CharButton(parent, name, width, key, onClick)
    local b = CreateFrame("Button", name, parent, "UIPanelButtonTemplate")
    b:SetSize(width, 22); b.key = key
    b:SetScript("OnClick", onClick)
    return b
end

local function BuildChars(page)
    local W = WIDTH - SIDE_W - 24
    page.W = W
    -- 3.37: faixa de cima = "N personagens não aparecem há 90 dias" ou "X esquecido" + Desfazer.
    page.banner = Kit.Card(page, 0, 0, W, BANNER_H)
    page.banner.title:SetFontObject("GameFontNormal")
    page.banner.title:ClearAllPoints(); page.banner.title:SetPoint("TOPLEFT", 12, -7)
    page.banner.title:SetWidth(W - 150); page.banner.title:SetJustifyH("LEFT")
    if page.banner.title.SetWordWrap then page.banner.title:SetWordWrap(false) end
    page.bannerText = ns.Dim(page.banner:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    page.bannerText:SetPoint("TOPLEFT", 12, -23); page.bannerText:SetWidth(W - 150); page.bannerText:SetJustifyH("LEFT")
    if page.bannerText.SetWordWrap then page.bannerText:SetWordWrap(false) end
    page.undo = CharButton(page.banner, "FarolHubCharUndo", 110, "hub_forget_undo", function()
        if ns.CharForget then pcall(ns.CharForget.Undo) end
        Hub.Refresh()
    end)
    page.undo:SetPoint("TOPRIGHT", -12, -9)
    page.table = Kit.Card(page, 0, 0, W, 60 + CHAR_ROWS * 24)
    page.heads = {}
    for i, x in ipairs(COLS) do
        local h = page.table:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        h:SetPoint("TOPLEFT", x, -36)
        page.heads[i] = h
    end
    page.rows = {}
    for r = 1, CHAR_ROWS do
        local row = { cells = {} }
        row.back = page.table:CreateTexture(nil, "BORDER")
        Fill(row.back, 1, 1, 1, r % 2 == 0 and 0.03 or 0.06)
        for i, x in ipairs(COLS) do
            local c = page.table:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            c:SetWidth((COLS[i + 1] or (W - 40)) - x - 8); c:SetJustifyH("LEFT")
            if c.SetWordWrap then c:SetWordWrap(false) end
            row.cells[i] = c
        end
        row.restBack = page.table:CreateTexture(nil, "ARTWORK")
        row.restBack:SetSize(100, 4)
        Fill(row.restBack, 0.15, 0.15, 0.15, 1)
        row.restFill = page.table:CreateTexture(nil, "OVERLAY")
        row.restFill:SetPoint("TOPLEFT", row.restBack, "TOPLEFT", 0, 0); row.restFill:SetHeight(4)
        -- ✕ (o "✓"/"✕" não existe na fonte do jogo: textura do "passar" do saque em grupo)
        row.del = CreateFrame("Button", "FarolHubCharForget" .. r, page.table)
        row.del:SetSize(18, 18)
        row.del:SetNormalTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Up")
        row.del:SetHighlightTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Highlight")
        row.del:SetPushedTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Down")
        row.del:SetScript("OnClick", function(self) page.ask = self.charName; Hub.Refresh() end)
        row.del:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:AddLine(T("hub_forget_tip"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        row.del:SetScript("OnLeave", function() GameTooltip:Hide() end)
        -- 3.83: a linha inteira (menos o X) abre a ficha do personagem
        row.open = CreateFrame("Button", "FarolHubCharOpen" .. r, page.table)
        row.open.farolOverlay = true -- fica sobre os textos da linha (tests/layout_check.lua)
        row.open:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        row.open:SetScript("OnClick", function(self) if ns.Sheet then ns.Sheet.Open(self.charName) end end)
        row.open:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(T("fc_row_tip"), 1, 1, 1, true); GameTooltip:Show()
        end)
        row.open:SetScript("OnLeave", function() GameTooltip:Hide() end)
        page.rows[r] = row
    end
    -- Confirmação no próprio cartão, logo abaixo da linha (3.37).
    local ask = CreateFrame("Frame", nil, page.table, ns.backdropTemplate)
    ask:SetSize(W - 24, ASK_H - 6)
    if ask.SetBackdrop then
        ask:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 } })
        ask:SetBackdropColor(0.22, 0.06, 0.05, 0.95)
        if ask.SetBackdropBorderColor then ask:SetBackdropBorderColor(0.75, 0.2, 0.2, 1) end
    end
    ask.title = ask:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    ask.title:SetPoint("TOPLEFT", 10, -8); ask.title:SetWidth(W - 24 - 256); ask.title:SetJustifyH("LEFT")
    if ask.title.SetWordWrap then ask.title:SetWordWrap(false) end
    ask.what = ask:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    ask.what:SetPoint("TOPLEFT", 10, -29); ask.what:SetWidth(W - 44); ask.what:SetJustifyH("LEFT")
    if ask.what.SetWordWrap then ask.what:SetWordWrap(false) end
    ask.note = ns.Dim(ask:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    ask.note:SetPoint("TOPLEFT", 10, -41); ask.note:SetWidth(W - 44); ask.note:SetJustifyH("LEFT")
    if ask.note.SetWordWrap then ask.note:SetWordWrap(false) end
    ask.cancel = CharButton(ask, "FarolHubCharCancel", 110, "hub_forget_cancel", function() page.ask = nil; Hub.Refresh() end)
    ask.cancel:SetPoint("TOPRIGHT", -10, -5)
    ask.yes = CharButton(ask, "FarolHubCharConfirm", 110, "hub_forget_yes", function()
        local target = page.ask
        page.ask = nil
        if target and ns.CharForget then pcall(ns.CharForget.Forget, target) end
        Hub.Refresh()
    end)
    ask.yes:SetPoint("TOPRIGHT", ask.cancel, "TOPLEFT", -6, 0)
    ask:Hide()
    page.askBox = ask
    page.locks = Kit.Card(page, 0, 0, W, 86)
    page.lockLines = { Kit.Line(page.locks, -34, W), Kit.Line(page.locks, -52, W), Kit.Line(page.locks, -70, W) }
    page.rest = Kit.Card(page, 0, 0, W, 68)
    page.restLines = { Kit.Line(page.rest, -34, W), Kit.Line(page.rest, -52, W) }
    page.empty = ns.Dim(page.table:CreateFontString(nil, "OVERLAY", "GameFontHighlight"))
    page.empty:SetPoint("TOPLEFT", 12, -56); page.empty:SetWidth(W - 30); page.empty:SetJustifyH("LEFT")
end

-- O que some ao esquecer (3.37): "ouro 338g 15s · nível 12 · descanso · 1 instância · ...".
-- short = sem o valor do ouro (faixa do Desfazer, ao lado do botão)
local function ForgetParts(info, short)
    local parts = { short and T("hub_forget_goldw") or
        string.format(T("hub_forget_gold"), ns.FormatMoney and ns.FormatMoney(info.gold or 0) or tostring(info.gold or 0)) }
    if info.level then parts[#parts + 1] = string.format(T("hub_forget_level"), info.level) end
    if info.rest then parts[#parts + 1] = T("hub_forget_rest") end
    if (info.locks or 0) > 0 then parts[#parts + 1] = string.format(ns.TN("hub_forget_locks", info.locks), info.locks) end
    if info.bind then parts[#parts + 1] = T("hub_forget_bind") end
    if info.profile then parts[#parts + 1] = T("hub_forget_profile") end
    if (info.quests or 0) > 0 then parts[#parts + 1] = string.format(ns.TN("hub_forget_quests", info.quests), info.quests) end
    if (info.items or 0) > 0 then parts[#parts + 1] = string.format(ns.TN("hub_forget_where", info.items), info.items) end
    if (info.mail or 0) > 0 then parts[#parts + 1] = string.format(ns.TN("hub_forget_mail", info.mail), info.mail) end
    if (info.recipes or 0) > 0 then parts[#parts + 1] = string.format(ns.TN("hub_forget_recipes", info.recipes), info.recipes) end
    if (info.tasks or 0) > 0 then parts[#parts + 1] = string.format(ns.TN("hub_forget_tasks", info.tasks), info.tasks) end
    if (info.profs or 0) > 0 then parts[#parts + 1] = string.format(ns.TN("hub_forget_profs", info.profs), info.profs) end
    return table.concat(parts, " · ")
end
Hub.ForgetParts = ForgetParts

-- A lista do que some pode passar da largura (3.42: com o correio): corta com "..." e o quadro mostra tudo no tooltip.
local function FitParts(fs, text, width, holder)
    fs:SetWidth(width)
    if ns.Search and ns.Search.Fit then ns.Search.Fit(fs, text, width, true) else fs:SetText(text) end
    holder.farolFull = text
    if holder.farolTipSet then return end
    holder.farolTipSet = true
    if holder.EnableMouse then holder:EnableMouse(true) end
    holder:SetScript("OnEnter", function(self)
        if not GameTooltip or not self.farolFull or fs:GetText() == self.farolFull then return end -- coube: sem tooltip
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(self.farolFull, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    holder:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
end

Hub.SheetKit = { Card = HomeCard, Set = SetHome, FitParts = FitParts } -- 3.83: a ficha usa os cartões da Início

local function Duration(seconds)
    seconds = math.max(0, math.floor(seconds or 0))
    if seconds >= 86400 then return string.format("%dd %dh", math.floor(seconds / 86400), math.floor(seconds % 86400 / 3600)) end
    return ns.FormatDuration and ns.FormatDuration(seconds) or tostring(seconds)
end

-- 3.56: no visual novo a página ganha a largura da área dos dados: a coluna do nome fica com a sobra e, com espaço,
-- Instâncias salvas e XP descansado ficam lado a lado.
local function LayoutChars(page, W)
    W = math.max(WIDTH - SIDE_W - 24, math.floor(W))
    page.W = W
    local ext = W - (WIDTH - SIDE_W - 24)
    page.cols = {}
    for i, x in ipairs(COLS) do page.cols[i] = x + (i > 1 and ext or 0) end
    page.banner:SetWidth(W); page.banner.title:SetWidth(W - 150); page.bannerText:SetWidth(W - 150)
    page.table:SetWidth(W)
    for i, h in ipairs(page.heads) do h:ClearAllPoints(); h:SetPoint("TOPLEFT", page.cols[i], -36) end
    for _, row in ipairs(page.rows) do
        for i, c in ipairs(row.cells) do c:SetWidth((page.cols[i + 1] or (W - 40)) - page.cols[i] - 8) end
    end
    local ask = page.askBox
    ask:SetWidth(W - 24); ask.title:SetWidth(W - 24 - 256); ask.what:SetWidth(W - 44); ask.note:SetWidth(W - 44)
    page.side = W >= 1040
    local cw = page.side and math.floor((W - 10) / 2) or W
    page.locks:SetWidth(cw); page.rest:SetWidth(cw)
    for _, line in ipairs(page.lockLines) do line.right:SetWidth(cw - 160) end
    for _, line in ipairs(page.restLines) do line.right:SetWidth(cw - 160) end
    page.empty:SetWidth(W - 30)
    if Hub.New() then for _, c in ipairs({ page.banner, page.table, page.locks, page.rest }) do pcall(Kit.Look, c, true) end end
    if ns.Sheet then pcall(ns.Sheet.Layout, page, W) end
end

-- Profissões no visual novo (3.56): com a janela larga, os cartões ficam em 2 colunas.
local function LayoutProfs(page, W)
    W = math.max(WIDTH - SIDE_W - 24, math.floor(W))
    local cols = W >= 1040 and 2 or 1
    local cw = math.floor((W - (cols - 1) * 10) / cols)
    for i, card in ipairs(page.cards) do
        local col, line = (i - 1) % cols, math.floor((i - 1) / cols)
        card:ClearAllPoints(); card:SetPoint("TOPLEFT", col * (cw + 10), -line * 100)
        card:SetWidth(cw)
        card.track.w = cw - 110; card.track.back:SetWidth(cw - 110)
        card.session.right:SetWidth(cw - 160)
        if Hub.New() then pcall(Kit.Look, card, true) end
    end
end

local function RefreshChars(page)
    if ns.Sheet and ns.Sheet.Show(page) then return end -- 3.83: a ficha de um personagem no lugar da lista
    local list, total
    if ns.CharDetails then
        local ok, l, t = pcall(ns.CharDetails)
        if ok then list, total = l, t end
    end
    list = list or {}
    local W = page.W
    local now = time()
    local stale = ns.CharForget and ns.CharForget.STALE or 90 * 86400
    local nStale = 0
    for _, c in ipairs(list) do
        if not c.current and type(c.t) == "number" and c.t == c.t and now - c.t > stale then c.stale = true; nStale = nStale + 1 end
    end
    if page.ask then -- o personagem da confirmação ainda existe?
        local found = false
        for r = 1, math.min(#list, CHAR_ROWS) do if list[r].name == page.ask and not list[r].current then found = true end end
        if not found then page.ask = nil end
    end
    -- Faixa de cima: Desfazer (logo depois de esquecer) ou a sugestão dos que não aparecem há 90 dias.
    local last = ns.CharForget and ns.CharForget.Last and ns.CharForget.Last()
    local y = 0
    page.undo:SetText(T("hub_forget_undo"))
    if last then
        page.banner.title:SetText(string.format(T("hub_forgot_title"), last.name))
        FitParts(page.bannerText, ForgetParts(last, true), W - 150, page.banner)
        page.undo:Show(); page.banner:Show(); y = -(BANNER_H + 6)
    elseif nStale > 0 then
        page.banner.title:SetText(string.format(ns.TN("hub_stale_title", nStale), nStale))
        page.bannerText:SetWidth(W - 24); page.bannerText:SetText(T("hub_stale_text"))
        page.undo:Hide(); page.banner:Show(); y = -(BANNER_H + 6)
    else
        page.banner:Hide()
    end
    page.table:ClearAllPoints(); page.table:SetPoint("TOPLEFT", 0, y)
    page.table.title:SetText(T("hub_chars_title"))
    page.table.badge:SetText(#list > 0 and (ns.C.dim .. T("fc_hint") .. "|r") or "")
    page.table.sub:SetText(total and (T("hub_row_gold") .. ": " .. (ns.FormatMoney and ns.FormatMoney(total) or total)) or "")
    for i, key in ipairs({ "hub_col_char", "hub_col_level", "hub_col_gold", "hub_col_rest", "hub_col_bind", "hub_col_seen" }) do
        page.heads[i]:SetText(T(key))
    end
    if #list == 0 then page.empty:SetText(T("hub_chars_empty")); page.empty:Show() else page.empty:Hide() end
    local ry = -54
    local ask = page.askBox
    ask:Hide()
    for r, row in ipairs(page.rows) do
        local c = list[r]
        if c then
            local cells = row.cells
            row.back:ClearAllPoints(); row.back:SetPoint("TOPLEFT", 6, ry + 3); row.back:SetSize(W - 12, 22)
            local cols = page.cols or COLS
            for i, x in ipairs(cols) do cells[i]:ClearAllPoints(); cells[i]:SetPoint("TOPLEFT", x, ry) end
            row.restBack:ClearAllPoints(); row.restBack:SetPoint("TOPLEFT", cols[4], ry - 14)
            -- 3.83: nome comprido termina em "..." (o nome inteiro está na ficha)
            local label = c.current and (c.name .. T("hub_chars_you")) or c.name
            if ns.Search and ns.Search.Fit then
                pcall(ns.Search.Fit, cells[1], label, cols[2] - cols[1] - 8)
                label = cells[1]:GetText() or label
            end
            cells[1]:SetText(c.current and (ns.C.warn .. label .. "|r") or label)
            cells[2]:SetText(tostring(c.level or "--"))
            cells[3]:SetText(ns.FormatMoney and ns.FormatMoney(c.gold or 0) or tostring(c.gold or 0))
            if c.pct then
                cells[4]:SetText(c.full and (ns.C.good .. string.format(T("hub_rest_full"), c.pct) .. "|r") or (c.pct .. "%"))
                row.restFill:SetWidth(math.max(1, 100 * math.min(1, c.pct / 150)))
                Fill(row.restFill, c.full and 0.25 or 0.3, c.full and 0.75 or 0.44, c.full and 0.25 or 0.72, 1)
                row.restBack:Show(); row.restFill:Show()
            else
                cells[4]:SetText("--"); row.restBack:Hide(); row.restFill:Hide()
            end
            cells[5]:SetText(c.bind or "--")
            if c.bind and ns.Search and ns.Search.Fit then pcall(ns.Search.Fit, cells[5], c.bind, cols[6] - cols[5] - 8) end
            if c.current then cells[6]:SetText(T("hub_now"))
            elseif c.stale then
                local months = math.max(3, math.floor((now - c.t) / (30 * 86400)))
                cells[6]:SetText(ns.C.warn .. string.format(T("hub_stale_ago"), months) .. "|r")
            else cells[6]:SetText(c.t and ns.FormatWhen and ns.FormatWhen(c.t) or "--") end
            for _, cell in ipairs(cells) do cell:Show() end
            row.back:Show()
            row.open.charName = c.name
            Hub.Kit.Underline(page.table, cells[1], true)
            row.open:ClearAllPoints(); row.open:SetPoint("TOPLEFT", 6, ry + 3); row.open:SetSize(W - 42, 22); row.open:Show()
            row.del.charName = c.name
            row.del:ClearAllPoints(); row.del:SetPoint("TOPLEFT", W - 32, ry + 2)
            if c.current then row.del:Hide() else row.del:Show() end
            ry = ry - 24
            if page.ask and page.ask == c.name then
                local info = ns.CharForget and ns.CharForget.Info(c.name)
                if info then
                    ask:ClearAllPoints(); ask:SetPoint("TOPLEFT", 12, ry + 2)
                    ask.title:SetText(ns.C.bad .. string.format(T("hub_forget_ask"), c.name) .. "|r")
                    FitParts(ask.what, ForgetParts(info), W - 44, ask)
                    ask.note:SetText(T("hub_forget_note"))
                    ask.yes:SetText(T("hub_forget_yes")); ask.cancel:SetText(T("hub_forget_cancel"))
                    ask:Show()
                    ry = ry - ASK_H
                end
            end
        else
            for _, cell in ipairs(row.cells) do cell:Hide() end
            row.back:Hide(); row.restBack:Hide(); row.restFill:Hide(); row.del:Hide(); row.open:Hide(); Hub.Kit.Underline(page.table, row.cells[1], false)
        end
    end
    local tableH = math.max(60 + 24, -ry + 6)
    if #list == 0 then tableH = 60 + 2 * 24 end
    page.table:SetHeight(tableH)
    y = y - tableH - 10
    page.locks:ClearAllPoints(); page.locks:SetPoint("TOPLEFT", 0, y)
    page.rest:ClearAllPoints()
    if page.side then page.rest:SetPoint("TOPLEFT", page.locks, "TOPRIGHT", 10, 0) -- 3.56: lado a lado na janela larga
    else page.rest:SetPoint("TOPLEFT", 0, y - 96) end
    -- Instâncias salvas (as que ainda não resetaram).
    page.locks.title:SetText(T("hub_locks_title"))
    local locks = {}
    for _, c in ipairs(list) do
        for _, l in ipairs(c.locks or {}) do locks[#locks + 1] = { c.name, l } end
    end
    for i, line in ipairs(page.lockLines) do
        local item = locks[i]
        if item then
            local l = item[2]
            line.left:SetText(item[1] .. " — " .. (l.n or ""))
            local bosses = (l.k and l.b) and (string.format(T("hub_bosses"), l.k, l.b) .. " · ") or ""
            line.right:SetText(bosses .. string.format(T("hub_resets_in"), Duration(l.left)))
        else
            line.left:SetText(i == 1 and (ns.C.dim .. T("hub_locks_none") .. "|r") or ""); line.right:SetText("")
        end
    end
    for i, line in ipairs(page.lockLines) do
        FitPair(line.left, line.right, page.locks:GetWidth())
        if locks[i] then Hub.FitState(line, page.locks:GetWidth()) end
    end
    -- Descanso dos outros personagens.
    page.rest.title:SetText(T("hub_rest_title"))
    page.rest.sub:SetText(ns.C.dim .. T("hub_rest_note") .. "|r")
    local rests = {}
    for _, c in ipairs(list) do
        if not c.current and c.pct then rests[#rests + 1] = c end
    end
    table.sort(rests, function(a, b) return a.pct > b.pct end)
    for i, line in ipairs(page.restLines) do
        local c = rests[i]
        if c then
            line.left:SetText(c.name .. " (" .. (c.level or "?") .. ")")
            line.right:SetText(c.full and (ns.C.good .. T("hub_rest_ready") .. "|r")
                or string.format(T("hub_rest_eta"), c.pct, Duration(c.eta)))
        else
            line.left:SetText(i == 1 and (ns.C.dim .. T("hub_rest_none") .. "|r") or ""); line.right:SetText("")
        end
        FitPair(line.left, line.right, page.rest:GetWidth())
        if c then Hub.FitState(line, page.rest:GetWidth()) end
    end
end

---------------------------------------------------------------------------
-- Janela
---------------------------------------------------------------------------

local function Version()
    local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    if type(get) ~= "function" then return "" end
    local ok, value = pcall(get, "Farol", "Version")
    if ok and type(value) == "string" and #value <= 20 and not string.find(value, "|", 1, true) then return "v" .. value end
    return ""
end

---------------------------------------------------------------------------
-- Cabeçalho padrão das seções (3.47, aprovado pelo dono): ícone + nome + uma linha de estado à esquerda; à direita,
-- nas seções com registro, o interruptor "Registro" e o botão de apagar (perigo), sempre no mesmo lugar. Nas outras
-- seções, só o estado. Liga/desliga pelo caminho de cada módulo; o "apagar" é o próprio botão da janela (o mesmo
-- 2º clique de confirmação), só mostrado aqui.
---------------------------------------------------------------------------

local function CharDB() return type(FarolCharDB) == "table" and FarolCharDB or nil end
local function Len(t) return type(t) == "table" and #t or 0 end
local function Mod(name) return ns[name] end
local function TN(key, n, ...) return string.format(ns.TN and ns.TN(key, n) or T(key), n, ...) end

Hub.HEAD_SET = {
    recipes  = function(v) Mod("Recipes").SetEnabled(v) end,
    shop     = function(v) Mod("Recipes").SetEnabled(v) end, -- 3.62: a lista vem com o registro de receitas
    checklist = function(v) Mod("Checklist").SetEnabled(v) end, -- 3.65
    trades   = function(v) Mod("Trades").SetEnabled(v) end, -- 3.66
    spend    = function(v) Mod("Spend").SetEnabled(v) end, -- 3.68
    perf     = function(v) Mod("Perf").SetEnabled(v) end, -- 3.88
    mail     = function(v) Mod("Mail").SetEnabled(v) end,
    reps     = function(v) Mod("Reputation").SetEnabled(v) end,
    timeline = function(v) Mod("Timeline").SetEnabled(v) end,
    combat   = function(v) Mod("Combat").SetEnabled(v) end,
    quests   = function(v) Mod("Completed").SetRecording(v) end,
}
-- Seções cujo botão de apagar aparece no cabeçalho (o botão é o frame.clear da janela).
Hub.HEAD_CLEAR = { recipes = true, mail = true, reps = true, timeline = true, combat = true, checklist = true, trades = true, spend = true }

Hub.HEAD_STATE = {
    news = function() return Mod("News").HeadState() end, -- 3.89
    cmds = function() return string.format(T("hub_st_cmds"), Mod("Help").Count()) end, -- 3.72
    home = function() return T("hub_st_home") end,
    start = function() local on, total = Mod("Start").Count(); return string.format(T("hub_st_start"), on, total) end,
    chars = function() local n = Len(ns.CharDetails and ns.CharDetails()); return TN("hub_st_chars", n) end,
    profs = function() local n = Len(ns.ReadProfessions and ns.ReadProfessions()); return TN("hub_st_profs", n) end,
    recipes = function()
        local r = Len(Mod("Recipes").List("all", "")); local c = Mod("Recipes").CountChars()
        return TN("hub_st_recipes", r) .. " · " .. TN("hub_st_noted", c)
    end,
    spend = function() return Mod("Spend").HeadState() end, -- 3.68
    perf = function() return Mod("Perf").HeadState() end, -- 3.88
    trades = function() -- 3.66
        local d = Mod("Trades").Table()
        return TN("hub_st_trades", #d.chars) .. " · " .. TN("tr_missing", d.train)
    end,
    checklist = function()
        local g = Mod("Checklist").Grid()
        return TN("hub_st_checklist", #g.chars) .. " · " .. TN("cl_missing", (Mod("Checklist").Others()))
    end,
    shop = function()
        local n, lack = Mod("Shop").Counts()
        n, lack = tonumber(n) or 0, tonumber(lack) or 0
        return TN("hub_st_shop", n) .. " · " .. TN("sh_missing", lack)
    end,
    mail = function()
        local l = Len(Mod("Mail").Letters("all")); local c = Mod("Mail").CountChars()
        return TN("hub_st_mail", l) .. " · " .. TN("hub_st_noted", c)
    end,
    reps = function() local n = Mod("Reputation").Count(); return TN("hub_st_reps", tonumber(n) or 0) end,
    timeline = function() local db = DB(); return TN("hub_st_days", Len(db and db.timelineDays)) end,
    combat = function() local c = CharDB(); return TN("hub_st_fights", Len(c and c.combat and c.combat.list)) end,
    quests = function()
        local name, realm = ns.CurrentCharacter()
        return TN("hub_st_quests", name and Mod("Completed").Count(realm, name) or 0)
    end,
    goals = function() return T("hub_st_goals") end,
    runs = function() local c = CharDB(); return TN("hub_st_runs", Len(c and c.runs and c.runs.list)) end,
    where = function() return TN("hub_st_noted", Mod("Where").CountChars()) end,
    keep = function()
        local db = DB(); local n = Len(db and db.keep)
        return TN("hub_st_keep", n) .. " · " .. string.format(T("hub_st_ready"), Mod("Keep").ReadyCount() or 0)
    end,
    loot = function() local c = CharDB(); return TN("hub_st_loot", Len(c and c.items)) end,
    tasks = function()
        local c = Mod("Tasks").SplitCounts()
        return string.format(T("hub_st_tasks"), c.dd, c.dt, c.wd, c.wt)
    end,
    notes = function() local pending, total = Mod("Notes").Counts(); return string.format(T("hub_st_notes"), pending, total) end,
    alarms = function()
        local at, left = Mod("Alarm").Next()
        if not at then return T("hub_st_noalarm") end
        return string.format(T("hub_st_alarm"), at, left or "")
    end,
    warnings = function() local c = CharDB(); return TN("hub_st_warns", Len(c and c.warnHistory)) end,
    settings = function() return T("hub_st_settings") end,
    search = function() return T("hub_st_search") end,
}

local function HeadClear(key)
    local section = BY_KEY[key]
    local w = section and section.frame and _G[section.frame]
    return w and w.clear or nil
end

function Hub.BuildHead(frame)
    local h = CreateFrame("Frame", "FarolHubHead", frame)
    h:SetSize(WIDTH - SIDE_W - 24, HEAD_H - 8)
    h:SetPoint("TOPLEFT", SIDE_W + 12, -TOP_H - 8)
    h.bg = h:CreateTexture(nil, "BACKGROUND"); h.bg:SetAllPoints(); Fill(h.bg, 0.13, 0.1, 0.06, 0.95)
    h.edges = {}
    for i, side in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local e = h:CreateTexture(nil, "BORDER"); e:SetPoint(side[1]); e:SetPoint(side[2])
        if i <= 2 then e:SetHeight(1) else e:SetWidth(1) end
        Fill(e, 0.79, 0.64, 0.29, 1); h.edges[i] = e
    end
    h.icon = h:CreateTexture(nil, "ARTWORK"); h.icon:SetSize(22, 22); h.icon:SetPoint("LEFT", 10, 0)
    h.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    h.title = h:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    h.title:SetPoint("TOPLEFT", 40, -4); h.title:SetJustifyH("LEFT")
    h.state = ns.Dim(h:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    h.state:SetPoint("TOPLEFT", 40, -19); h.state:SetJustifyH("LEFT")
    if h.title.SetWordWrap then h.title:SetWordWrap(false); h.state:SetWordWrap(false) end
    h.clear = CreateFrame("Button", "FarolHubHeadClear", h, "UIPanelButtonTemplate")
    h.clear:SetSize(170, 22); h.clear:SetPoint("RIGHT", -8, 0)
    h.clear:SetScript("OnClick", function()
        local b = HeadClear(current)
        local fn = b and b.GetScript and b:GetScript("OnClick")
        if fn then pcall(fn, b) end
        pcall(Hub.UpdateHead, frame)
    end)
    Kit.Skin(h.clear, "danger")
    h.switch = Kit.Toggle(h, "FarolHubHeadSwitch", function(value)
        local set = Hub.HEAD_SET[current]
        if set then pcall(set, value) end
        if ns.RefreshOptions then pcall(ns.RefreshOptions) end
        pcall(Hub.UpdateNav, frame); pcall(Hub.UpdateHead, frame)
    end)
    h.label = h:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    h.label:SetPoint("RIGHT", h.switch, "LEFT", -6, 0); h.label:SetJustifyH("RIGHT")
    -- 3.53: na Início, o interruptor do visual novo e, com ele ligado, o tamanho da letra.
    h.look = Kit.Toggle(h, "FarolHubHeadLook", function(value) Hub.SetLook(value) end)
    h.lookLabel = h:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    h.lookLabel:SetPoint("RIGHT", h.look, "LEFT", -6, 0); h.lookLabel:SetJustifyH("RIGHT")
    h.textSize = h:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    local function SizeButton(name, text, delta)
        local b = CreateFrame("Button", name, h, "UIPanelButtonTemplate")
        b:SetSize(24, 22); b:SetText(text)
        b:SetScript("OnClick", function() Hub.SetScale(Hub.Scale() + delta); pcall(Hub.UpdateHead, frame) end)
        b:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:AddLine(string.format(T("hub_text"), math.floor(Hub.Scale() * 100 + 0.5)))
            GameTooltip:AddLine(T("hub_text_tip"), 1, 1, 1, true); GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        Kit.Skin(b, "normal")
        return b
    end
    h.bigger = SizeButton("FarolHubTextBigger", "+", 0.1)
    h.smaller = SizeButton("FarolHubTextSmaller", "-", -0.1)
    -- 3.69: "?" ao lado do título = o que a tela mostra e de onde vêm os dados (só no tooltip, sem ocupar espaço).
    h.help = CreateFrame("Button", "FarolHubHeadHelp", h)
    h.help:SetSize(16, 16); h.help:SetPoint("LEFT", h.title, "RIGHT", 6, 0)
    h.help.text = h.help:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    h.help.text:SetPoint("CENTER", 0, 0); h.help.text:SetText("?")
    h.help.ring = h.help:CreateTexture(nil, "BACKGROUND"); h.help.ring:SetAllPoints()
    Fill(h.help.ring, 0.3, 0.23, 0.11, 0.9)
    h.help:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    h.help:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
        GameTooltip:AddLine(T("hub_" .. tostring(current)), 1, 0.82, 0)
        GameTooltip:AddLine(T("hub_help_" .. tostring(current)), 1, 1, 1, true)
        if h.farolState and h.farolState ~= h.state:GetText() then GameTooltip:AddLine(h.farolState, 0.75, 0.75, 0.75, true) end
        GameTooltip:Show()
    end)
    h.help:SetScript("OnLeave", function() GameTooltip:Hide() end)
    h.back = CreateFrame("Button", "FarolHubHeadBack", h, "UIPanelButtonTemplate") -- 3.85
    h.back:SetSize(26, 22); h.back:SetPoint("LEFT", 8, 0); h.back:Hide()
    h.back:SetScript("OnClick", function() GameTooltip:Hide(); Hub.Back() end)
    h.back:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
        GameTooltip:AddLine(string.format(T("hub_back_to"), self.farolName or ""), 1, 0.82, 0)
        GameTooltip:AddLine(T("hub_back_tip"), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    h.back:SetScript("OnLeave", function() GameTooltip:Hide() end)
    Kit.Skin(h.back, "normal")
    frame.head = h
end

local function TextWidth(fs, fallback)
    local ok, w = pcall(fs.GetStringWidth, fs)
    if ok and type(w) == "number" and w == w and w >= 0 and w < 2000 then return math.ceil(w * 1.15) + 4 end
    return fallback
end

-- 3.60.3: no relógio de 1 s (tick = true) o estado do cabeçalho só é recontado a cada HEAD_EVERY s (algumas contas
-- percorrem listas inteiras: personagens, cartas, receitas); trocar de seção, ligar/desligar ou Refresh recontam na hora.
-- 3.85: "< nome" antes do ícone. room = largura livre para o botão, o título e o estado; sem espaço fica só o "<" (o nome
-- está no tooltip). Devolve quanto o ícone e o título andam para a direita.
local BACK_MAX = 190
local function PlaceBack(h, room)
    local b, step = h.back, Hub.BackStep()
    if not step then b:Hide(); b.farolName = nil; return 0 end
    local name = Hub.StepName(step)
    local need = math.max(TextWidth(h.title, 80) + 22, TextWidth(h.state, 100))
    local free = math.min(BACK_MAX, room - need - 6)
    local fs = b:GetFontString()
    local full = "< " .. name
    b.farolName = name
    b:SetText(full)
    local w = TextWidth(fs, 90) + 16
    if w > free and free >= 80 then
        ns.Search.Fit(fs, full, free - 20)
        b:SetText(fs:GetText())
        w = free
    elseif w > free then
        b:SetText("<"); w = 26
    end
    b:SetWidth(w); b:Show()
    return w + 6
end

local HEAD_EVERY = 5
local headCache = { key = nil, text = "", ticks = 0 }
function Hub.UpdateHead(frame, tick)
    frame = frame or hub
    local h = frame and frame.head
    if not h then return end
    local key = current
    local section = BY_KEY[key]
    if Hub.New() then
        Kit.Icon(h.icon, key); h.icon:SetSize(18, 18); Tint(h.icon, Kit.NEW.gold[1], Kit.NEW.gold[2], Kit.NEW.gold[3], 1)
    else
        h.icon:SetTexture(section and section.icon or "Interface\\Icons\\INV_Misc_Spyglass_02")
        if h.farolLook then h.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92); h.icon:SetSize(22, 22); Tint(h.icon, 1, 1, 1, 1) end
    end
    h.title:SetText(T("hub_" .. key))
    local ok, state
    if tick and headCache.key == key and headCache.ticks < HEAD_EVERY - 1 then
        headCache.ticks = headCache.ticks + 1
        ok, state = true, headCache.text
    else
        ok, state = pcall(Hub.HEAD_STATE[key] or function() return "" end)
        headCache.key, headCache.ticks = key, 0
        headCache.text = ok and type(state) == "string" and state or ""
    end
    local off = Hub.IsOff(key)
    if Hub.OFF_OPTION[key] and off then state = T("hub_st_off") end
    h.state:SetText(ok and type(state) == "string" and state or "")
    local right = 0 -- largura usada à direita (para o estado não passar por baixo dos botões)
    local b = Hub.HEAD_CLEAR[key] and not off and HeadClear(key)
    if b then
        h.clear:SetText(b:GetText() or "")
        h.clear:Show(); right = 178
    else
        h.clear:Hide()
    end
    if Hub.OFF_OPTION[key] then
        h.switch:ClearAllPoints(); h.switch:SetPoint("RIGHT", -(right + 8), 0)
        h.switch.farolTip = T("hub_switch_log"); h.switch:SetOn(not off); h.switch:Show()
        h.label:SetText(T("hub_switch_log")); h.label:Show()
        right = right + Kit.ToggleW() + 8 + 80
    else
        h.switch:Hide(); h.label:Hide()
    end
    if key == "home" then
        -- Da direita para a esquerda: interruptor, rótulo, [+] "Letra N%" [-]. Em janela estreita o título e o estado
        -- vêm primeiro: some o rótulo e depois o "Letra N%" (os dois continuam no tooltip).
        local new = Hub.New()
        h.look:ClearAllPoints(); h.look:SetPoint("RIGHT", -8, 0)
        h.look.farolTip = T("hub_look") .. "\n" .. T("hub_look_tip"); h.look:SetOn(new); h.look:Show()
        h.lookLabel:SetText(T("hub_look"))
        local pct = string.format(T("hub_text"), math.floor(Hub.Scale() * 100 + 0.5))
        h.textSize:SetText(pct)
        local hw = h.GetWidth and h:GetWidth() or (WIDTH - SIDE_W - 24)
        local free = hw - 40 - 16 - math.max(TextWidth(h.title, 80) + 22, TextWidth(h.state, 160))
        local lw, tw = TextWidth(h.lookLabel, 160) + 6, TextWidth(h.textSize, 70) + 6
        local base, buttons = 8 + Kit.ToggleW() + 14, new and (24 + 6 + 24 + 10) or 0
        local showLabel = base + lw + buttons + (new and tw or 0) <= free
        local showPct = new and (base + (showLabel and lw or 0) + buttons + tw <= free)
        if showLabel then h.lookLabel:Show() else h.lookLabel:Hide() end
        right = base + (showLabel and lw or 0)
        if new then
            h.bigger:ClearAllPoints(); h.bigger:SetPoint("RIGHT", -right, 0)
            h.textSize:ClearAllPoints(); h.textSize:SetPoint("RIGHT", h.bigger, "LEFT", -6, 0)
            h.smaller:ClearAllPoints()
            if showPct then h.textSize:Show(); h.smaller:SetPoint("RIGHT", h.textSize, "LEFT", -6, 0)
            else h.textSize:Hide(); h.smaller:SetPoint("RIGHT", h.bigger, "LEFT", -6, 0) end
            h.bigger:Show(); h.smaller:Show()
            right = right + buttons + (showPct and tw or 0)
        else
            h.bigger:Hide(); h.smaller:Hide(); h.textSize:Hide()
        end
    else
        h.look:Hide(); h.lookLabel:Hide(); h.bigger:Hide(); h.smaller:Hide(); h.textSize:Hide()
    end
    local w = (h.GetWidth and h:GetWidth() or (WIDTH - SIDE_W - 24)) - 40 - right - 16
    -- 3.85: janela estreita: primeiro sai a palavra "Registro" (continua no tooltip do interruptor), depois o botão de
    -- apagar fica só com a largura do texto
    local want = TextWidth(h.title, 80) + 22 + (Hub.BackStep() and 32 or 0)
    if key ~= "home" then
        if w < math.max(want, TextWidth(h.state, 100)) and h.label:IsShown() then h.label:Hide(); w = w + 80 end
        local cw = 170
        if b and w < want then
            cw = math.min(170, TextWidth(h.clear:GetFontString(), 130) + 12)
            w = w + 170 - cw
            h.switch:ClearAllPoints(); h.switch:SetPoint("RIGHT", -(cw + 16), 0)
        end
        h.clear:SetWidth(cw)
        if w < want then h.title:SetText(Named("hub_short_", key)) end -- o nome curto da aba
    end
    local shift = PlaceBack(h, w)
    w = w - shift
    h.icon:ClearAllPoints()
    if Hub.New() and h.iconHolder then
        h.iconHolder:ClearAllPoints(); h.iconHolder:SetPoint("LEFT", 6 + shift, 0)
        h.icon:SetPoint("CENTER", h.iconHolder, "CENTER", 0, 0)
    else
        h.icon:SetPoint("LEFT", 10 + shift, 0)
    end
    h.title:ClearAllPoints(); h.title:SetPoint("TOPLEFT", 40 + shift, -4)
    h.state:ClearAllPoints(); h.state:SetPoint("TOPLEFT", 40 + shift, -19)
    -- 3.69: o título fica só com a largura dele e o "?" logo depois
    h.title:SetWidth(math.max(20, math.min(TextWidth(h.title, w), w - 22))); h.state:SetWidth(w)
    h.farolState = h.state:GetText() -- inteiro no tooltip do "?"
    if TextWidth(h.state, 0) > w then ns.Search.Fit(h.state, h.farolState or "", w, true) end
    h.help:Show()
end

-- Abas das telas irmãs (3.78): entre o cabeçalho e os dados, só nas seções de Hub.FAMILY.
function Hub.BuildTabs(frame)
    local bar = CreateFrame("Frame", "FarolHubTabs", frame)
    bar:SetSize(WIDTH - SIDE_W - 24, 20); bar:Hide()
    bar.tabs = {}
    for i = 1, 4 do
        local b = CreateFrame("Button", "FarolHubTab" .. i, bar, "UIPanelButtonTemplate")
        b:SetSize(120, 20)
        b:SetScript("OnClick", function(self) Hub.Select(self.key, "keep") end) -- aba irmã: o caminho continua
        b:SetScript("OnEnter", function(self)
            local off = Hub.IsOff(self.key)
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
            GameTooltip:AddLine(T("hub_" .. self.key) .. (off and (" · " .. T("hub_tag_off")) or ""), 1, 0.82, 0)
            GameTooltip:AddLine(T("hub_help_" .. self.key), 1, 1, 1, true)
            if off then GameTooltip:AddLine(T("hub_off_tip"), 0.75, 0.75, 0.75, true) end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        bar.tabs[i] = b
    end
    frame.tabs = bar
end

function Hub.UpdateTabs(frame)
    local bar = frame and frame.tabs
    if not bar then return end
    local list = Hub.FAMILY[LEADER[current] or ""]
    if not list then bar:Hide() return end
    local room = Num(bar:GetWidth(), 1, 1e5) or BASE_W
    -- Largura de cada aba pelo texto; sem espaço, sai a marca "nova" (continua na lateral) e depois entram nomes curtos
    for pass = 1, 3 do
        local x = 0
        for i, b in ipairs(bar.tabs) do
            local key = list[i]
            b.key = key
            if key then
                local on, off = key == current, Hub.IsOff(key)
                local text = pass == 3 and Named("hub_short_", key) or Hub.TabName(key)
                if pass == 1 and not on and Hub.IsNew(key) then text = text .. " · " .. T("hub_tag_new") end
                b.farolOff = off and not on
                b:SetText(b.farolOff and (ns.C.dim .. text .. "|r") or text)
                b:SetWidth(TextWidth(b:GetFontString() or b, 110) + 14)
                b:ClearAllPoints(); b:SetPoint("TOPLEFT", x, 0)
                x = x + b:GetWidth() + 6
                Kit.Skin(b, on and "primary" or "normal"); b:Show()
            else
                b:Hide()
            end
        end
        if x - 6 <= room then break end
    end
    bar:Show()
end

-- Posição da área dos dados: abaixo do cabeçalho e, nas telas irmãs, abaixo das abas (a janela não muda de tamanho).
function Hub.PlaceContent(frame)
    local side = Hub.Collapsed() and SIDE_C or SIDE_W
    local w, h = Hub.Size()
    local cw, ch = w - side - 24, h - TOP_H - FOOT_H - 16 - HEAD_H
    local top = -TOP_H - 8 - HEAD_H
    frame.content:ClearAllPoints(); frame.content:SetPoint("TOPLEFT", side + 12, top - Hub.TabsH())
    frame.content:SetSize(cw, ch - Hub.TabsH())
    frame.tabs:ClearAllPoints(); frame.tabs:SetPoint("TOPLEFT", side + 12, top); frame.tabs:SetWidth(cw)
    Hub.UpdateTabs(frame)
    return cw, ch
end

-- Aba que o botão da lateral abre: a última usada nesta sessão; senão, a 1ª que está ligada.
local lastTab = {}
function Hub.LastTab(key)
    local list = Hub.FAMILY[key]
    if not list then return key end
    if lastTab[key] then return lastTab[key] end
    for _, tab in ipairs(list) do if not Hub.IsOff(tab) then return tab end end
    return key
end

local function CreateHub()
    local frame = CreateFrame("Frame", "FarolHub", UIParent, ns.backdropTemplate)
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    if frame.SetBackdrop then
        frame:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border", tile = true, tileSize = 32, edgeSize = 32,
            insets = { left = 11, right = 12, top = 12, bottom = 11 } })
    end
    -- Fundo opaco (3.31): o fundo de diálogo do jogo é translúcido e deixava ver o mundo (e nomes) por trás.
    frame.backing = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
    frame.backing:SetPoint("TOPLEFT", 10, -10)
    frame.backing:SetPoint("BOTTOMRIGHT", -10, 10)
    Fill(frame.backing, 0.06, 0.05, 0.04, 1)
    -- Topo: faixa escura com o ícone e o título.
    frame.topBack = frame:CreateTexture(nil, "BORDER")
    frame.topBack:SetPoint("TOPLEFT", 12, -12)
    frame.topBack:SetPoint("TOPRIGHT", -12, -12)
    frame.topBack:SetHeight(TOP_H - 12)
    Fill(frame.topBack, 0.16, 0.12, 0.07, 0.95)
    -- Ícone do Farol (3.31.1): quadrado, no canto de cima à esquerda, na mesma linha do título "Farol". Os dois se
    -- prendem ao centro vertical da faixa de cima, então ficam sempre alinhados (sem anel nem recorte).
    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("CENTER", frame.topBack, "CENTER", 0, 0)
    frame.medal = frame:CreateTexture(nil, "OVERLAY")
    frame.medal:SetSize(28, 28)
    frame.medal:SetPoint("LEFT", frame.topBack, "LEFT", 8, 0)
    frame.medal:SetTexture("Interface\\AddOns\\Farol\\Media\\Farol") -- arquivo do ícone (ns.ICON é o código do chat)
    -- Busca na Central (3.40, Search.lua): caixa no topo, à esquerda do título; o resultado é uma página própria.
    if ns.Search then ns.Search.BuildBox(frame) end
    -- Topo limpo (3.44): só o ícone, a busca, o título e o fechar. Idioma e "estilo simples" ficam nas
    -- Configurações › Geral; a versão foi para o rodapé.
    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -8, -16)

    -- Barra lateral.
    frame.sideBack = frame:CreateTexture(nil, "BORDER")
    frame.sideBack:SetPoint("TOPLEFT", 12, -TOP_H)
    frame.sideBack:SetSize(SIDE_W - 12, HEIGHT - TOP_H - FOOT_H - 8)
    Fill(frame.sideBack, 0.05, 0.045, 0.035, 0.95)
    frame.nav = {}
    for _, section in ipairs(SECTIONS) do if Hub.Leader(section.key) == section.key then
        local b = CreateFrame("Button", "FarolHubNav" .. section.key, frame)
        b:SetSize(SIDE_W - 28, NAV_H) -- posição pelos grupos (3.45): Hub.ApplySide
        b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        b.mark = b:CreateTexture(nil, "BACKGROUND")
        b.mark:SetAllPoints()
        Fill(b.mark, 0.45, 0.3, 0.08, 0.6)
        b.edge = b:CreateTexture(nil, "ARTWORK")
        b.edge:SetPoint("TOPLEFT"); b.edge:SetPoint("BOTTOMLEFT"); b.edge:SetWidth(3)
        Fill(b.edge, 1, 0.82, 0, 1)
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetSize(20, 20)
        b.icon:SetPoint("LEFT", 8, 0)
        b.icon:SetTexture(section.icon)
        b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        b.text:SetPoint("LEFT", b.icon, "RIGHT", 10, 0)
        b.tag = ns.Dim(b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")) -- "off" (3.45)
        b.tag:SetPoint("RIGHT", -6, 0)
        b.key = section.key
        b:SetScript("OnClick", function(self) Hub.Select(Hub.LastTab(self.key), "new") end)
        b:SetScript("OnEnter", function(self) -- recolhida (3.44) ou desligada (3.45): nome e o que fazer
            local off = Hub.NavOff(self.key)
            if not (Hub.Collapsed() or off) then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(Hub.NavName(self.key) .. (off and (" · " .. T("hub_tag_off")) or ""), 1, 1, 1)
            if off then GameTooltip:AddLine(T("hub_off_tip"), 0.75, 0.75, 0.75, true) end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        frame.nav[section.key] = b
    end end
    -- 3.69: "+ Mais funções (N)" = as seções desligadas que saíram da lateral; abre a página Funções.
    frame.more = CreateFrame("Button", "FarolHubMore", frame)
    frame.more:SetSize(SIDE_W - 28, NAV_H)
    frame.more:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    frame.more.icon = frame.more:CreateTexture(nil, "ARTWORK")
    frame.more.icon:SetSize(16, 16); frame.more.icon:SetPoint("LEFT", 8, 0)
    frame.more.icon:SetTexture("Interface\\PaperDollInfoFrame\\Character-Plus")
    frame.more.text = frame.more:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    frame.more.text:SetPoint("LEFT", frame.more.icon, "RIGHT", 10, 0)
    frame.more:SetScript("OnClick", function() Hub.Select("start", "new") end)
    frame.more:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local list = Hub.HiddenList()
        GameTooltip:AddLine(string.format(T("hub_more"), #list), 1, 1, 1)
        for _, key in ipairs(list) do GameTooltip:AddLine(Hub.NavName(key), 0.75, 0.75, 0.75) end
        GameTooltip:AddLine(T("hub_more_tip"), 1, 0.82, 0, true)
        GameTooltip:Show()
    end)
    frame.more:SetScript("OnLeave", function() GameTooltip:Hide() end)
    frame.more:Hide()
    -- Títulos dos grupos (3.45): texto pequeno + filete; recolhida, só o filete.
    frame.groupHeads = {}
    for i, group in ipairs(Hub.NAV_GROUPS) do
        if group[1] then
            local head = { key = group[1] }
            head.text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            head.text:SetTextColor(0.69, 0.54, 0.29)
            head.line = frame:CreateTexture(nil, "ARTWORK")
            head.line:SetHeight(1)
            Fill(head.line, 0.3, 0.23, 0.11, 1)
            frame.groupHeads[i] = head
        end
    end
    frame.pinLine = frame:CreateTexture(nil, "ARTWORK")
    frame.pinLine:SetHeight(1)
    Fill(frame.pinLine, 0.3, 0.23, 0.11, 1)
    -- Nome e nível do personagem: no rodapé (3.45), ao lado da versão; a lateral ficou para os grupos.
    frame.who = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.who:SetPoint("BOTTOMLEFT", 24, 20)
    frame.whoInfo = ns.Dim(frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    frame.whoInfo:SetPoint("LEFT", frame.who, "RIGHT", 6, 0)
    -- Recolher / abrir a barra lateral (3.44): o Farol lembra a escolha (db.hubCollapsed).
    frame.collapse = CreateFrame("Button", "FarolHubCollapse", frame)
    frame.collapse:SetSize(24, 24)
    frame.collapse:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    frame.collapse:SetScript("OnClick", function() Hub.SetCollapsed(not Hub.Collapsed()) end)
    frame.collapse:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(T(Hub.Collapsed() and "hub_expand" or "hub_collapse"), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    frame.collapse:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- Área da direita: páginas próprias e janelas encaixadas.
    frame.content = CreateFrame("Frame", "FarolHubContent", frame)
    frame.content:SetPoint("TOPLEFT", SIDE_W + 12, -TOP_H - 8 - HEAD_H)
    frame.content:SetSize(WIDTH - SIDE_W - 24, CONTENT_H)
    Hub.BuildHead(frame)
    Hub.BuildTabs(frame)
    frame.pages = {}
    frame.pages.home = CreateFrame("Frame", nil, frame.content)
    frame.pages.home:SetPoint("TOPLEFT", 0, 0)
    frame.pages.home:SetSize(WIDTH - SIDE_W - 24, CONTENT_H)
    BuildHome(frame.pages.home)
    frame.pages.chars = CreateFrame("Frame", nil, frame.content)
    frame.pages.chars:SetPoint("TOPLEFT", 0, 0)
    frame.pages.chars:SetSize(WIDTH - SIDE_W - 24, CONTENT_H)
    BuildChars(frame.pages.chars)
    frame.pages.profs = CreateFrame("Frame", nil, frame.content)
    frame.pages.profs:SetPoint("TOPLEFT", 0, 0)
    frame.pages.profs:SetSize(WIDTH - SIDE_W - 24, CONTENT_H)
    BuildProfs(frame.pages.profs)
    if ns.Search then
        frame.pages.search = CreateFrame("Frame", nil, frame.content)
        frame.pages.search:SetPoint("TOPLEFT", 0, 0)
        frame.pages.search:SetSize(WIDTH - SIDE_W - 24, CONTENT_H)
        ns.Search.Build(frame.pages.search)
    end
    if ns.Start then
        frame.pages.start = CreateFrame("Frame", nil, frame.content)
        frame.pages.start:SetPoint("TOPLEFT", 0, 0)
        frame.pages.start:SetSize(WIDTH - SIDE_W - 24, CONTENT_H)
        ns.Start.Build(frame.pages.start)
    end
    if ns.Help then -- 3.72: página Comandos (fora da lateral; abre pela página Funções)
        frame.pages.cmds = CreateFrame("Frame", nil, frame.content)
        frame.pages.cmds:SetPoint("TOPLEFT", 0, 0)
        frame.pages.cmds:SetSize(WIDTH - SIDE_W - 24, CONTENT_H)
        ns.Help.Build(frame.pages.cmds)
    end
    if ns.News then -- 3.89: página Novidades (fora da lateral; abre pela faixa da Início, Funções, Busca e comando)
        frame.pages.news = CreateFrame("Frame", nil, frame.content)
        frame.pages.news:SetPoint("TOPLEFT", 0, 0)
        frame.pages.news:SetSize(WIDTH - SIDE_W - 24, CONTENT_H)
        ns.News.Build(frame.pages.news)
    end

    -- Rodapé.
    frame.footBack = frame:CreateTexture(nil, "BORDER")
    frame.footBack:SetPoint("BOTTOMLEFT", 12, 12)
    frame.footBack:SetPoint("BOTTOMRIGHT", -12, 12)
    frame.footBack:SetHeight(FOOT_H - 8)
    Fill(frame.footBack, 0.06, 0.05, 0.035, 0.95)
    -- Rodapé de status (3.44): versão à esquerda e o lembrete à direita. Os atalhos (Resumo agora, Aparência...)
    -- ficam nas Configurações › Geral.
    frame.version = ns.Dim(frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    frame.version:SetPoint("LEFT", frame.whoInfo, "RIGHT", 6, 0)
    frame.foot = ns.Dim(frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"))
    frame.foot:SetPoint("BOTTOMRIGHT", -24, 20)

    -- Alça ◢ (3.31): arrastar aumenta/diminui a Central inteira, na proporção (70% a 130%); duplo clique = 100%.
    frame.grip = CreateFrame("Button", "FarolHubResize", frame)
    frame.grip:SetSize(18, 18)
    frame.grip:SetPoint("BOTTOMRIGHT", -6, 6)
    frame.grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    frame.grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    frame.grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    frame.grip:SetScript("OnMouseDown", function(self) Hub.StartResize(self) end)
    frame.grip:SetScript("OnMouseUp", function() Hub.StopResize() end)
    frame.grip:SetScript("OnDoubleClick", function() if Hub.New() then Hub.SetSize(WIDTH, HEIGHT) else Hub.SetScale(1) end end)
    frame.grip:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if Hub.New() then
            local w, h = Hub.Size()
            GameTooltip:AddLine(string.format(T("hub_size_tip_new"), w, h), 1, 1, 1, true)
        else
            GameTooltip:AddLine(string.format(T("hub_size_tip"), math.floor(Hub.Scale() * 100 + 0.5)), 1, 1, 1, true)
        end
        GameTooltip:Show()
    end)
    frame.grip:SetScript("OnLeave", function() GameTooltip:Hide() end)
    frame.farolOwnScale = true
    Hub.ApplyLook(frame)
    Hub.ApplySide(frame)
    if frame.SetScale then frame:SetScale(ns.ScreenFit and ns.ScreenFit(frame, Hub.Scale()) or Hub.Scale()) end

    -- Atualiza a página Início uma vez por segundo enquanto a Central está aberta.
    local elapsed, skinTick = 0, 0
    frame:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + (tonumber(dt) or 0)
        if elapsed < 1 then return end
        elapsed = 0
        if current == "home" then pcall(RefreshHome, frame.pages.home) end
        -- 3.54: linhas e botões criados depois (a lista cresceu) também ganham o visual novo
        -- 3.59: a cada segundo só os dois primeiros níveis (onde as listas criam linhas novas); tudo a cada 10 s
        if Hub.New() then
            skinTick = (skinTick or 0) + 1
            local deep = skinTick >= 10
            if deep then skinTick = 0 end
            if docked then pcall(Kit.SkinTree, docked, true, nil, not deep and 1 or nil) end
            if frame.pages[current] then pcall(Kit.SkinTree, frame.pages[current], true, nil, not deep and 1 or nil) end
        end
        pcall(Hub.UpdateNav, frame)
        pcall(Hub.UpdateHead, frame, true)
    end)
    frame:SetScript("OnShow", function() Hub.Refresh() end)
    frame:SetScript("OnHide", function() Release(docked, true) end)
    tinsert(UISpecialFrames, "FarolHub") -- Esc fecha
    if frame.SetToplevel then frame:SetToplevel(true) end
    frame:Hide()
    return frame
end

function Hub.Refresh()
    if not (hub and hub:IsShown()) then return end
    hub.title:SetText(T("hub_title"))
    local version = Version()
    hub.version:SetText(version ~= "" and ("· " .. version) or "")
    Hub.UpdateNav(hub, true)
    local name, realm = nil, nil
    if ns.CurrentCharacter then
        local ok, n, r = pcall(ns.CurrentCharacter)
        if ok then name, realm = n, r end
    end
    hub.who:SetText(name or "")
    local level
    if UnitLevel then
        local ok, value = pcall(UnitLevel, "player")
        level = ok and Num(value, 1, 100)
    end
    hub.whoInfo:SetText(level and ("· " .. string.format(T("hub_level"), level)) or "")
    hub.foot:SetText(T("hub_foot"))
    for key, page in pairs(hub.pages) do
        if key == current then page:Show() else page:Hide() end
    end
    if current == "home" then pcall(RefreshHome, hub.pages.home)
    elseif current == "chars" then pcall(RefreshChars, hub.pages.chars)
    elseif current == "profs" then pcall(RefreshProfs, hub.pages.profs)
    elseif current == "start" and ns.Start and hub.pages.start then pcall(ns.Start.Refresh, hub.pages.start)
    elseif current == "cmds" and ns.Help and hub.pages.cmds then pcall(ns.Help.Refresh, hub.pages.cmds)
    elseif current == "news" and ns.News and hub.pages.news then pcall(ns.News.Refresh, hub.pages.news)
    elseif current == "search" and ns.Search and hub.pages.search then pcall(ns.Search.Refresh, hub.pages.search) end
    if ns.Search then pcall(ns.Search.RefreshBox, hub) end
    pcall(Hub.UpdateHead, hub)
end

-- Mostra uma seção: página própria ou a janela de sempre encaixada.
-- Voltar (3.85, aprovado pelo dono: para todos): o caminho dentro da Central, só na sessão. Cada passo diz a tela e o que
-- estava aberto nela (item, personagem, busca, aba). Clicar na lateral começa um caminho novo (o botão some).
local trail = {}
local TRAIL_MAX = 10

function Hub.Place()
    local p = { key = current, item = ns.ItemSheet and ns.ItemSheet.Current() or nil, char = ns.Sheet and ns.Sheet.Current() or nil }
    if current == "where" and ns.Where and ns.Where.Place then
        p.where = ns.Where.Place()
    elseif current == "search" and ns.Search then
        p.text = ns.Search.Query()
    elseif current == "settings" then
        local set = _G.FarolOptions and _G.FarolOptions.detailControls
        p.tab = set and set.tab or nil
    end
    return p
end

-- Guarda a tela de agora como um passo (antes de abrir outra).
function Hub.Step()
    if not (hub and hub:IsShown()) then return end
    trail[#trail + 1] = Hub.Place()
    if #trail > TRAIL_MAX then table.remove(trail, 1) end
end

local function SamePlace(a, b)
    return a.key == b.key and a.item == b.item and a.char == b.char
        and (a.where and a.where.who) == (b.where and b.where.who)
end

-- O último passo que ainda vale e a posição dele (personagem esquecido vira a lista; busca desligada é pulada). Só lê: a
-- tela pode estar no meio de uma troca; quem encurta o caminho é o Hub.Back.
function Hub.BackStep()
    local here = #trail > 0 and Hub.Place()
    for i = #trail, 1, -1 do
        local step = trail[i]
        if step.char and not (ns.Sheet and ns.Sheet.Has(step.char)) then step.char = nil end
        local gone = step.key == "search" and not (ns.Search and ns.Search.Enabled())
        if not gone and not SamePlace(step, here) then return step, i end
    end
end

function Hub.StepName(step)
    if step.item then
        local ok, name = pcall(ns.Where.NameOf, step.item)
        return ok and type(name) == "string" and name or "#" .. step.item
    end
    return step.char or T("hub_" .. step.key)
end

function Hub.Back()
    local step, at = Hub.BackStep()
    if not step then return false end
    for i = #trail, at, -1 do trail[i] = nil end
    if step.key == "search" then ns.Search.SetQuery(step.text) end
    Hub.Select(step.key, "keep")
    if step.key == "where" then
        ns.Where.SetPlace(step.where)
        if step.item then ns.ItemSheet.Put(step.item) end
    elseif step.key == "chars" and step.char then
        ns.Sheet.Put(step.char)
    elseif step.key == "settings" and step.tab then
        local set = _G.FarolOptions and _G.FarolOptions.detailControls
        if set and set.tab ~= step.tab then ns.OpenOptions(step.tab) end
    end
    Hub.UpdateHead(hub)
    return true
end

-- how: nil = um passo a mais no caminho; "new" = caminho novo (lateral); "keep" = não mexe no caminho (abas, Voltar).
function Hub.Select(key, how)
    if hub and (hub.pages[key] or BY_KEY[key]) then
        if how == "new" or (key == "home" and how ~= "keep") then -- a Início é sempre o começo
            trail = {}
        elseif how ~= "keep" then
            local here = Hub.Place()
            if here.key ~= key or here.item or here.char then Hub.Step() end
        end
    end
    if ns.Sheet then ns.Sheet.Forget() end -- 3.83: trocar de seção (ou clicar em Personagens) volta para a lista
    if ns.ItemSheet then ns.ItemSheet.Forget() end -- 3.84: idem para a ficha do item
    if (key == "search" or key == "cmds" or key == "news") and hub and hub.pages[key] then -- 3.40/3.72: páginas fora da barra lateral
        if docked then Release(docked, true) end
        current = key
        Hub.PlaceContent(hub)
        Hub.Refresh()
        return
    end
    local section = BY_KEY[key]
    if not section or not hub then return end
    if docked and (not section.frame or docked:GetName() ~= section.frame) then Release(docked, true) end
    current = key
    if LEADER[key] then lastTab[LEADER[key]] = key end
    Hub.PlaceContent(hub) -- 3.78: antes de encaixar a janela, que lê o tamanho da área
    Hub.ClearNew(key) -- 3.69: abriu a seção nova = a marca "nova" some
    if section.frame then
        local frame = _G[section.frame]
        switching = true
        if not (frame and frame:IsShown()) then pcall(section.open) end
        frame = _G[section.frame]
        if frame and not frame:IsShown() then pcall(section.open) end -- o toggle fechou: abre de novo
        switching = false
        frame = _G[section.frame]
        if frame and frame:IsShown() then Dock(frame) end
    end
    Hub.Refresh()
end

local ApplyScale -- definida mais abaixo (Tamanho da Central)

-- Barra lateral recolhida (3.44, opção A aprovada pelo dono): só os ícones (o nome aparece no tooltip) e a
-- Central fica SIDE_W - SIDE_C mais estreita. A área dos dados não muda de tamanho: páginas e janelas encaixadas
-- continuam iguais (o teste de texto cortado vale para as duas larguras). Quem quer os dados maiores usa a alça.
function Hub.Collapsed()
    local db = DB()
    return db ~= nil and db.hubCollapsed == true
end

function Hub.Width() return WIDTH - SIDE_W + (Hub.Collapsed() and SIDE_C or SIDE_W) end

function Hub.ApplySide(frame)
    frame = frame or hub
    if not frame then return end
    local col = Hub.Collapsed()
    local side = col and SIDE_C or SIDE_W
    -- Mantém o canto de cima à esquerda no lugar (a janela só encolhe/cresce para a direita).
    local okL, left = pcall(frame.GetLeft, frame)
    local okT, top = pcall(frame.GetTop, frame)
    left, top = okL and tonumber(left), okT and tonumber(top)
    frame:SetWidth((Hub.Size()))
    if left and top and left == left and top == top and math.abs(left) < 1e6 and math.abs(top) < 1e6 then
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, top)
    end
    frame.sideBack:SetSize(side - 12, HEIGHT - TOP_H - FOOT_H - 8)
    local width = col and (side - 24) or (SIDE_W - 28)
    for _, b in pairs(frame.nav) do
        b:SetSize(width, NAV_H)
        b.icon:ClearAllPoints()
        if col then b.icon:SetPoint("CENTER", 0, 0); b.text:Hide() else b.icon:SetPoint("LEFT", 8, 0); b.text:Show() end
    end
    -- Grupos (3.45): de cima para baixo (Hub.LayoutNav, chamado pelo UpdateNav); Configurações presa no pé.
    local pin = frame.nav[Hub.PINNED]
    pin:ClearAllPoints(); pin:SetPoint("BOTTOMLEFT", 20, FOOT_H + 38)
    frame.pinLine:ClearAllPoints(); frame.pinLine:SetPoint("BOTTOMLEFT", 18, FOOT_H + 63); frame.pinLine:SetWidth(side - 36)
    frame.collapse:ClearAllPoints()
    if col then frame.collapse:SetPoint("BOTTOMLEFT", (side - 24) / 2 + 2, FOOT_H + 10)
    else frame.collapse:SetPoint("BOTTOMLEFT", SIDE_W - 42, FOOT_H + 10) end
    Hub.UpdateNav(frame, true)
    local arrow = col and "Interface\\Buttons\\UI-SpellbookIcon-NextPage-" or "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-"
    frame.collapse:SetNormalTexture(arrow .. "Up")
    frame.collapse:SetPushedTexture(arrow .. "Down")
    if frame.head then frame.head:ClearAllPoints(); frame.head:SetPoint("TOPLEFT", side + 12, -TOP_H - 8) end
    Hub.ApplySize(frame)
end

-- Tamanho da Central (3.53). Visual de sempre: o de antes (a área dos dados não muda; recolher só estreita a janela).
-- Visual novo: db.hubW x db.hubH (a alça muda o tamanho de verdade); recolher deixa a janela igual e a área dos dados
-- maior. Nunca menor que o que a Início precisa (2 cartões lado a lado; a altura das colunas escolhidas).
function Hub.MinWidth() return (Hub.Collapsed() and SIDE_C or SIDE_W) + 24 + 2 * Hub.CARD_MIN + Hub.GAP end
function Hub.Size()
    local side = Hub.Collapsed() and SIDE_C or SIDE_W
    if not Hub.New() then return WIDTH - SIDE_W + side, HEIGHT end
    local db = DB()
    local w = Num(db and db.hubW, 1, 1e6) or WIDTH
    local h = Num(db and db.hubH, 1, 1e6) or HEIGHT
    w = math.max(Hub.MinWidth(), math.min(Hub.SIZE_MAX_W, math.floor(w)))
    local need = Hub.HomeNeed(Hub.HomeCols(w - side - 24)) + TOP_H + FOOT_H + 16 + HEAD_H
    h = math.max(need, math.min(Hub.SIZE_MAX_H, math.floor(h)))
    return w, h
end

function Hub.ApplySize(frame)
    frame = frame or hub
    if not frame then return end
    local new = Hub.New()
    local side = Hub.Collapsed() and SIDE_C or SIDE_W
    local w, h = Hub.Size()
    frame:SetSize(w, h)
    local cw, ch = Hub.PlaceContent(frame)
    -- Moldura: no visual novo as faixas encostam na borda arredondada (3 px); no de sempre, dentro da moldura do jogo.
    local i = new and 3 or 12
    frame.topBack:ClearAllPoints(); frame.topBack:SetPoint("TOPLEFT", i, -i); frame.topBack:SetPoint("TOPRIGHT", -i, -i)
    frame.topBack:SetHeight(TOP_H - i)
    frame.footBack:ClearAllPoints(); frame.footBack:SetPoint("BOTTOMLEFT", i, i); frame.footBack:SetPoint("BOTTOMRIGHT", -i, i)
    frame.footBack:SetHeight(FOOT_H - (new and 3 or 8))
    frame.sideBack:ClearAllPoints(); frame.sideBack:SetPoint("TOPLEFT", i, -TOP_H)
    frame.sideBack:SetSize(side - i, h - TOP_H - FOOT_H - (new and 0 or 8))
    if frame.head then frame.head:SetSize(cw, HEAD_H - 8) end
    local zoom = new and Hub.Zoom(cw, ch) or 1
    for key, page in pairs(frame.pages or {}) do
        page:ClearAllPoints()
        if key == "home" then
            if page.SetScale then page:SetScale(1) end
            page:SetPoint("TOPLEFT", 0, 0)
            page:SetSize(new and cw or BASE_W, new and ch or CONTENT_H)
            pcall(LayoutHome, page)
            if page:IsShown() then pcall(RefreshHome, page) end -- as linhas medem a largura nova dos cartões
        elseif new and (key == "chars" or key == "profs") then
            -- 3.56: sem zoom para cima: a página ganha o espaço e se reorganiza (só diminui se a área for menor)
            local ph = key == "profs" and ch - TABS_H or ch -- 3.78: Profissões tem as abas em cima
            local sc = math.min(1, cw / BASE_W, ph / CONTENT_H)
            if page.SetScale then page:SetScale(sc) end
            page:SetPoint("TOPLEFT", 0, 0)
            page:SetSize(math.floor(cw / sc), math.floor(ph / sc))
            pcall(key == "chars" and LayoutChars or LayoutProfs, page, math.floor(cw / sc))
            if page:IsShown() then pcall(key == "chars" and RefreshChars or RefreshProfs, page) end
        elseif new and (key == "start" or key == "search" or key == "cmds" or key == "news") then
            -- 3.57: Primeiros passos e Busca também ganham a área inteira (cartões lado a lado, mais linhas)
            local sc = math.min(1, cw / BASE_W, ch / CONTENT_H)
            if page.SetScale then page:SetScale(sc) end
            page:SetPoint("TOPLEFT", 0, 0)
            local pw, ph = math.floor(cw / sc), math.floor(ch / sc)
            page:SetSize(pw, ph)
            if key == "start" and ns.Start and ns.Start.Layout then pcall(ns.Start.Layout, page, pw)
            elseif key == "cmds" then pcall(ns.Help.Layout, page, pw)
            elseif key == "news" then pcall(ns.News.Layout, page, pw, ph)
            elseif key == "search" and ns.Search and ns.Search.Layout then pcall(ns.Search.Layout, page, pw, ph, true) end
            if page:IsShown() then
                pcall((key == "start" and ns.Start or key == "cmds" and ns.Help or key == "news" and ns.News or ns.Search).Refresh, page)
            end
        else
            page:SetSize(BASE_W, CONTENT_H)
            if key == "profs" then -- 3.78: cabe abaixo das abas (um pouco menor)
                if page.SetScale then page:SetScale((CONTENT_H - TABS_H) / CONTENT_H) end
                page:SetPoint("TOPLEFT", 0, 0)
            else
                if page.SetScale then page:SetScale(zoom) end
                page:SetPoint("TOPLEFT", 0, 0)
            end
            if key == "chars" then pcall(LayoutChars, page, BASE_W) elseif key == "profs" then pcall(LayoutProfs, page, BASE_W)
            elseif key == "start" and ns.Start and ns.Start.Layout then pcall(ns.Start.Layout, page, BASE_W)
            elseif key == "cmds" then pcall(ns.Help.Layout, page, BASE_W)
            elseif key == "news" then pcall(ns.News.Layout, page, BASE_W, CONTENT_H); if page:IsShown() then pcall(ns.News.Refresh, page) end
            elseif key == "search" and ns.Search and ns.Search.Layout then pcall(ns.Search.Layout, page, BASE_W, CONTENT_H) end
        end
    end
    if docked then Hub.Reflow(docked) end
    if frame.head then pcall(Hub.UpdateHead, frame) end
end

-- 3.56: a janela encaixada se reorganiza no espaço novo (tamanho da Central, recolher a lateral, trocar o visual).
function Hub.Reflow(frame)
    if not (frame and frame.farolDocked) then return end
    if frame.farolDetail then
        local w, h, sc = Hub.DetailArea(frame)
        local was = frame.farolArea
        frame.farolArea = w and { w, h, sc } or nil
        if w then frame:SetSize(w, h)
        elseif was and frame.farolDetailSize then frame:SetSize(frame.farolDetailSize[1], frame.farolDetailSize[2])
        elseif was and frame.farolUndock and frame.farolUndock.w then frame:SetSize(frame.farolUndock.w, frame.farolUndock.h) end
        if w or was then pcall(frame.farolDetail, true) end
    end
    if frame.SetScale then frame:SetScale(FitScale(frame)) end
end

-- Moldura, lateral e cabeçalho no visual novo (ou de volta ao de sempre). As peças só são criadas na 1ª vez que o
-- jogador liga; quem nunca ligou não recebe nada.
-- Janelas que ficam fora da Central mas seguem o visual dela: avisos, alarme (3.81) e Aparência (3.82).
function Hub.RedrawLoose()
    if ns.Warnings and ns.Warnings.Redraw then pcall(ns.Warnings.Redraw) end
    if ns.Alarm and ns.Alarm.Redraw then pcall(ns.Alarm.Redraw) end
    if ns.Appearance and ns.Appearance.Refresh then pcall(ns.Appearance.Refresh) end
end

function Hub.ApplyLook(frame)
    frame = frame or hub
    if not frame then return end
    local new, N = Hub.New(), Kit.NEW
    if new and not frame.farolLook then
        local L = {}
        L.shadow = Kit.Round(frame, "BACKGROUND", "Shadow", 20, 12, -8); L.shadow:Color(0, 0, 0, 0.7)
        L.fill = Kit.Round(frame, "BACKGROUND", "Round", 12, 0, -6); L.fill:Color(N.bg[1], N.bg[2], N.bg[3], 1)
        L.edge = Kit.Round(frame, "OVERLAY", "RoundEdge", 12, 0, 7); L.edge:Color(0.29, 0.24, 0.153, 1)
        local h = frame.head
        if h then
            h.farolLook = { fill = Kit.Round(h, "BACKGROUND", "Round", 8, 0, -6), edge = Kit.Round(h, "BORDER", "RoundEdge", 8, 0, -1),
                iconBack = Kit.Round(h, "ARTWORK", "Round", 6, 0, -2) }
            h.farolLook.fill:Color(N.card[1], N.card[2], N.card[3], 1); h.farolLook.edge:Color(N.edge[1], N.edge[2], N.edge[3], 1)
            h.farolLook.iconBack:Color(N.pill[1], N.pill[2], N.pill[3], 1)
            h.iconHolder = CreateFrame("Frame", nil, h); h.iconHolder:SetSize(28, 28); h.iconHolder:SetPoint("LEFT", 6, 0)
        end
        frame.farolLook = L
    end
    -- 3.54: as peças de todas as telas (cartões das páginas, botões, painéis da janela encaixada) mudam juntas
    for card in pairs(Kit.cards) do pcall(Kit.Look, card, new) end
    for b in pairs(Kit.skinned) do if b.farolSkin then pcall(Kit.Skin, b, b.farolSkin) end end
    Hub.RedrawLoose()
    for _, page in pairs(frame.pages or {}) do pcall(Kit.SkinTree, page, new) end
    if docked then
        pcall(Kit.SkinTree, docked, new)
        if docked.farolDetail then pcall(docked.farolDetail, true) end -- refaz os painéis no visual escolhido
    end
    local L = frame.farolLook
    if not L then return end
    L.shadow:Shown(new); L.fill:Shown(new); L.edge:Shown(new)
    if frame.SetBackdropColor then frame:SetBackdropColor(1, 1, 1, new and 0 or 1) end
    if frame.SetBackdropBorderColor then frame:SetBackdropBorderColor(1, 1, 1, new and 0 or 1) end
    if new then frame.backing:Hide() else frame.backing:Show() end
    if new then
        Fill(frame.topBack, 0.106, 0.09, 0.066, 1); Fill(frame.sideBack, N.side[1], N.side[2], N.side[3], 1)
        Fill(frame.footBack, 0.063, 0.051, 0.039, 1)
    else
        Fill(frame.topBack, 0.16, 0.12, 0.07, 0.95); Fill(frame.sideBack, 0.05, 0.045, 0.035, 0.95)
        Fill(frame.footBack, 0.06, 0.05, 0.035, 0.95)
    end
    local h = frame.head
    if h and h.farolLook then
        h.farolLook.fill:Shown(new); h.farolLook.edge:Shown(new)
        for _, part in ipairs(h.farolLook.iconBack.parts) do
            part:ClearAllPoints()
        end
        -- o quadradinho do ícone acompanha o h.iconHolder (28 x 28, à esquerda)
        local p = h.farolLook.iconBack.parts
        p[1]:SetPoint("TOPLEFT", h.iconHolder, "TOPLEFT"); p[3]:SetPoint("TOPRIGHT", h.iconHolder, "TOPRIGHT")
        p[7]:SetPoint("BOTTOMLEFT", h.iconHolder, "BOTTOMLEFT"); p[9]:SetPoint("BOTTOMRIGHT", h.iconHolder, "BOTTOMRIGHT")
        p[2]:SetPoint("TOPLEFT", p[1], "TOPRIGHT"); p[2]:SetPoint("BOTTOMRIGHT", p[3], "BOTTOMLEFT")
        p[8]:SetPoint("TOPLEFT", p[7], "TOPRIGHT"); p[8]:SetPoint("BOTTOMRIGHT", p[9], "BOTTOMLEFT")
        p[4]:SetPoint("TOPLEFT", p[1], "BOTTOMLEFT"); p[4]:SetPoint("BOTTOMRIGHT", p[7], "TOPRIGHT")
        p[6]:SetPoint("TOPLEFT", p[3], "BOTTOMLEFT"); p[6]:SetPoint("BOTTOMRIGHT", p[9], "TOPRIGHT")
        p[5]:SetPoint("TOPLEFT", p[1], "BOTTOMRIGHT"); p[5]:SetPoint("BOTTOMRIGHT", p[9], "TOPLEFT")
        h.farolLook.iconBack:Shown(new)
        if new then h.bg:Hide() else h.bg:Show() end
        for _, e in ipairs(h.edges) do if new then e:Hide() else e:Show() end end
        h.icon:ClearAllPoints()
        if new then h.icon:SetPoint("CENTER", h.iconHolder, "CENTER", 0, 0) else h.icon:SetPoint("LEFT", 10, 0) end
    end
end

function Hub.SetLook(value)
    local db = DB()
    if not db then return end
    db.hubNew = value and true or false
    Print(T(db.hubNew and "hub_look_on" or "hub_look_off"))
    if hub then
        Hub.ApplyLook(hub)
        Hub.ApplySide(hub)
        if hub:IsShown() then ApplyScale(Hub.Scale()); Hub.Refresh() end
    else
        Hub.RedrawLoose() -- a Central ainda não foi aberta nesta sessão
    end
end

function Hub.SetSize(w, h)
    local db = DB()
    if not db or type(w) ~= "number" or type(h) ~= "number" or w ~= w or h ~= h then return false end
    db.hubW = math.floor(math.max(Hub.MinWidth(), math.min(Hub.SIZE_MAX_W, w)))
    db.hubH = math.floor(math.max(500, math.min(Hub.SIZE_MAX_H, h)))
    if hub then
        Hub.ApplySide(hub)
        if hub:IsShown() then ApplyScale(Hub.Scale()) end
    end
    return true
end

-- Lateral enxuta (3.69, aprovado pelo dono: vale para todos, com a opção "Lateral completa" = db.hubAllNav): as
-- seções de funções desligadas saem da lateral e ficam no botão "+ Mais funções (N)", que abre a página Funções.
-- A seção aberta nunca some. Nada é apagado: Busca, comandos e a página Funções continuam levando a todas.
function Hub.Compact()
    local db = DB()
    return db ~= nil and db.hubAllNav ~= true
end
function Hub.Hidden(key)
    return Hub.Compact() and key ~= Hub.Leader(current) and Hub.NavOff(key)
end
function Hub.HiddenList()
    local list = {}
    for _, group in ipairs(Hub.NAV_GROUPS) do
        for _, key in ipairs(group[2]) do if Hub.Hidden(key) then list[#list + 1] = key end end
    end
    return list
end
function Hub.SetAllNav(value)
    local db = DB()
    if not db then return end
    db.hubAllNav = value and true or false
    if hub then pcall(Hub.UpdateNav, hub, true) end
    if ns.RefreshOptions then pcall(ns.RefreshOptions) end
end

-- "nova" (3.69): uma seção que estava desligada nesta sessão e foi ligada ganha a marca por 3 dias ou até ser aberta.
-- FarolDB.navNew = { [seção] = time() } (só chaves de OFF_OPTION; validado no carregamento).
Hub.NEW_DAYS = 3
local function Now() local ok, t = pcall(time) return ok and type(t) == "number" and t or nil end
function Hub.SanitizeNew(saved)
    local out, now = {}, Now()
    if type(saved) ~= "table" or not now then return out end
    for key in pairs(Hub.OFF_OPTION) do
        local t = saved[key]
        if type(t) == "number" and t == t and t > now - Hub.NEW_DAYS * 86400 and t <= now + 60 then out[key] = math.floor(t) end
    end
    return out
end
function Hub.IsNew(key)
    local db, now = DB(), Now()
    local t = db and type(db.navNew) == "table" and db.navNew[key]
    return type(t) == "number" and now ~= nil and now - t < Hub.NEW_DAYS * 86400 and not Hub.IsOff(key)
end
local seenOff = {} -- seções vistas desligadas nesta sessão (só na memória)
local function TrackNew()
    local db, now = DB(), Now()
    if not (db and now) then return end
    for key in pairs(Hub.OFF_OPTION) do
        local off = Hub.IsOff(key)
        if off then seenOff[key] = true
        elseif seenOff[key] then
            seenOff[key] = nil
            if type(db.navNew) ~= "table" then db.navNew = {} end
            if key ~= current then db.navNew[key] = now end
        end
    end
end
function Hub.ClearNew(key)
    local db = DB()
    if db and type(db.navNew) == "table" then db.navNew[key] = nil end
end

function Hub.LayoutNav(frame)
    local col = Hub.Collapsed()
    local side = col and SIDE_C or SIDE_W
    local y = -(TOP_H + 8)
    for i, group in ipairs(Hub.NAV_GROUPS) do
        local head, shown = frame.groupHeads[i], false
        for _, key in ipairs(group[2]) do if not Hub.Hidden(key) then shown = true end end
        if head then
            head.text:ClearAllPoints(); head.line:ClearAllPoints()
            if not shown then
                head.text:Hide(); head.line:Hide()
            elseif col then
                head.text:Hide(); head.line:Show()
                head.line:SetPoint("TOPLEFT", 18, y - 7); head.line:SetWidth(side - 36)
            else
                head.text:Show(); head.line:Show(); head.text:SetPoint("TOPLEFT", 24, y - 1)
                head.line:SetPoint("TOPLEFT", 24, y - 13); head.line:SetWidth(SIDE_W - 50)
            end
            if shown then y = y - NAV_HEAD end
        end
        for _, key in ipairs(group[2]) do
            local b = frame.nav[key]
            b:ClearAllPoints()
            if Hub.Hidden(key) then b:Hide()
            else b:Show(); b:SetPoint("TOPLEFT", 20, y); y = y - NAV_ROW end
        end
    end
    local more, n = frame.more, #Hub.HiddenList()
    if more then
        more:ClearAllPoints()
        if n > 0 then
            more:SetSize(col and (side - 24) or (SIDE_W - 28), NAV_H)
            more:SetPoint("TOPLEFT", 20, y - 6)
            more.icon:ClearAllPoints()
            if col then more.icon:SetPoint("CENTER", 0, 0); more.text:Hide()
            else more.icon:SetPoint("LEFT", 8, 0); more.text:Show() end
            more.text:SetText(string.format(T("hub_more"), n))
            more:Show()
        else
            more:Hide()
        end
    end
end

-- Estado de cada botão da lateral (3.45): aberta (dourada), desligada (apagada + "off") ou normal. Roda no Refresh e
-- uma vez por segundo com a Central aberta (uma função ligada em outro lugar aparece sem precisar reabrir).
function Hub.UpdateNav(frame, force)
    frame = frame or hub
    if not (frame and frame.nav) then return end
    local col = Hub.Collapsed()
    -- 3.59: só redesenha a lateral quando algo dela mudou (seção aberta, recolhida, visual, idioma ou uma desligada)
    TrackNew()
    local sig = { tostring(current), tostring(col), tostring(Hub.New()), tostring(frame.farolLook), T("hub_home"),
        tostring(Hub.Compact()) }
    for _, section in ipairs(SECTIONS) do
        sig[#sig + 1] = (Hub.IsOff(section.key) and "1" or "0") .. (Hub.IsNew(section.key) and "n" or "")
    end
    sig = table.concat(sig, ":")
    if not force and frame.farolNavSig == sig then return end
    frame.farolNavSig = sig
    Hub.LayoutNav(frame)
    Hub.UpdateTabs(frame)
    for _, section in ipairs(SECTIONS) do if frame.nav[section.key] then
        local b = frame.nav[section.key]
        local on, off = section.key == Hub.Leader(current), Hub.NavOff(section.key)
        b.text:SetText(Hub.NavName(section.key))
        if on then b.mark:Show(); b.edge:Show() else b.mark:Hide(); b.edge:Hide() end
        b.text:SetFontObject(on and "GameFontNormal" or "GameFontHighlight")
        off = off and not on -- a seção aberta nunca fica apagada (ela já mostra o "Ligar")
        if off then b.text:SetTextColor(0.55, 0.52, 0.45) elseif on then b.text:SetTextColor(1, 0.82, 0) else b.text:SetTextColor(1, 1, 1) end
        if Hub.New() then
            local N = Kit.NEW
            Kit.Icon(b.icon, section.key); b.icon:SetSize(16, 16)
            if b.icon.SetDesaturated then b.icon:SetDesaturated(false) end
            if on then Tint(b.icon, N.gold[1], N.gold[2], N.gold[3], 1)
            elseif off then Tint(b.icon, 0.35, 0.33, 0.27, 1) else Tint(b.icon, 0.72, 0.61, 0.37, 1) end
            b.icon:SetAlpha(1)
            Fill(b.mark, N.pill[1], N.pill[2], N.pill[3], 1); Fill(b.edge, N.gold[1], N.gold[2], N.gold[3], 1)
        else
            if frame.farolLook then -- volta ao de sempre (só para quem ligou o visual novo nesta sessão)
                b.icon:SetTexture(section.icon); b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92); b.icon:SetSize(20, 20)
                Tint(b.icon, 1, 1, 1, 1); Fill(b.mark, 0.45, 0.3, 0.08, 0.6); Fill(b.edge, 1, 0.82, 0, 1)
            end
            if b.icon.SetDesaturated then b.icon:SetDesaturated(off) end
            b.icon:SetAlpha(off and 0.6 or 1)
        end
        b.farolOff = off
        local new = false -- 3.69: ligada há pouco (3.78: qualquer aba dela)
        for _, tab in ipairs(Hub.FAMILY[section.key] or { section.key }) do new = new or not off and Hub.IsNew(tab) end
        b.farolNew = new
        b.tag:SetText(new and T("hub_tag_new") or T("hub_tag_off"))
        if new then b.tag:SetTextColor(1, 0.82, 0) else b.tag:SetTextColor(0.75, 0.75, 0.75) end
        if (off or new) and not col then b.tag:Show() else b.tag:Hide() end
    end end
    if frame.more then
        if Hub.New() then
            Kit.Icon(frame.more.icon, "start"); frame.more.icon:SetSize(16, 16)
            Tint(frame.more.icon, 0.72, 0.61, 0.37, 1)
        elseif frame.farolLook then
            frame.more.icon:SetTexture("Interface\\PaperDollInfoFrame\\Character-Plus"); frame.more.icon:SetTexCoord(0, 1, 0, 1)
            frame.more.icon:SetSize(16, 16); Tint(frame.more.icon, 1, 1, 1, 1)
        end
        frame.more.text:SetTextColor(0.85, 0.75, 0.5)
    end
    for _, head in pairs(frame.groupHeads or {}) do head.text:SetText(T(head.key)) end
end

function Hub.SetCollapsed(value)
    local db = DB()
    if not db then return end
    db.hubCollapsed = value and true or false
    if hub then
        Hub.ApplySide(hub)
        if hub:IsShown() and ApplyScale then ApplyScale(Hub.Scale()) end -- a largura mudou: confere se cabe na tela
        if GameTooltip and GameTooltip.Hide then GameTooltip:Hide() end
    end
end

function Hub.Open(key)
    if not DB() then return end
    hub = hub or CreateHub()
    local fresh = not hub:IsShown()
    if fresh then
        ApplyScale(Hub.Scale()) -- a tela pode ter mudado (resolução / escala da interface) desde a última vez
        hub:Show()
    end
    -- Instalação nova (3.36): a primeira abertura da Central vai para "Primeiros passos", uma única vez.
    if (key == nil or key == "home") and not Hub.openedThisSession and ns.Start and ns.Start.TakePending() then key = "start" end
    Hub.openedThisSession = true
    Hub.Select(key or "home", fresh and "new" or nil)
end

function Hub.Current() return hub and hub:IsShown() and current or nil end
function Hub.Frame() return hub end

function Hub.Toggle()
    if hub and hub:IsShown() then hub:Hide() else Hub.Open("home") end
end

function Hub.SetEnabled(value)
    local db = DB()
    if not db then return end
    db.hub = value and true or false
    if db.hub then
        Print(T("hub_on"))
        -- Uma janela do Farol já aberta (ex.: o menu onde a opção foi ligada) entra na Central.
        local open = "home"
        for _, section in ipairs(SECTIONS) do
            local frame = section.frame and _G[section.frame]
            if frame and frame:IsShown() then open = section.key break end
        end
        Hub.Open(open)
    else
        if hub and hub:IsShown() then hub:Hide() end
        Print(T("hub_off"))
    end
    Hub.RedrawLoose() -- 3.82: as que estão abertas trocam de visual
    if ns.RefreshOptions then ns.RefreshOptions() end
end

-- Tamanho da Central (3.31): proporcional, de 70% a 130%, salvo em db.hubScale (validado no Core).
Hub.SCALE_MIN, Hub.SCALE_MAX = 0.7, 1.3
function Hub.Scale()
    local db = DB()
    local v = db and db.hubScale
    if type(v) ~= "number" or v ~= v or v < Hub.SCALE_MIN or v > Hub.SCALE_MAX then return 1 end
    return v
end

-- Muda a escala mantendo o canto de cima à esquerda no mesmo lugar da tela.
ApplyScale = function(value)
    if not hub or not hub.SetScale then return end
    if ns.ScreenFit then value = ns.ScreenFit(hub, value) end -- 3.34.1: nunca maior que a tela do jogador
    local old = hub:GetScale() or 1
    local left, top = hub:GetLeft(), hub:GetTop()
    hub:SetScale(value)
    if type(left) == "number" and type(top) == "number" and old > 0 then
        hub:ClearAllPoints()
        hub:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left * old / value, top * old / value)
    end
end

function Hub.SetScale(value)
    local db = DB()
    if not db or type(value) ~= "number" or value ~= value then return false end
    value = math.max(Hub.SCALE_MIN, math.min(Hub.SCALE_MAX, math.floor(value * 100 + 0.5) / 100))
    db.hubScale = value
    ApplyScale(value)
    return true
end

local resizing
function Hub.StartResize(grip)
    if not hub or not GetCursorPosition then return end
    local ok, x, y = pcall(GetCursorPosition)
    local eff = hub.GetEffectiveScale and hub:GetEffectiveScale() or 1
    if not ok or type(x) ~= "number" or type(y) ~= "number" or type(eff) ~= "number" or eff <= 0 then return end
    if Hub.New() then -- 3.53: muda o tamanho da janela (não a escala); os cartões da Início se reorganizam
        local w, h = Hub.Size()
        resizing = { x = x, y = y, w = w, h = h, eff = eff }
        grip:SetScript("OnUpdate", function()
            if not resizing then return end
            local okc, cx, cy = pcall(GetCursorPosition)
            if not okc or type(cx) ~= "number" or type(cy) ~= "number" then return end
            Hub.SetSize(resizing.w + (cx - resizing.x) / resizing.eff, resizing.h + (resizing.y - cy) / resizing.eff)
        end)
        return
    end
    resizing = { x = x, y = y, scale = Hub.Scale(), w = WIDTH * eff, h = HEIGHT * eff }
    grip:SetScript("OnUpdate", function()
        if not resizing then return end
        local okc, cx, cy = pcall(GetCursorPosition)
        if not okc or type(cx) ~= "number" or type(cy) ~= "number" then return end
        local f = math.max((resizing.w + cx - resizing.x) / resizing.w, (resizing.h + resizing.y - cy) / resizing.h)
        if f == f then Hub.SetScale(resizing.scale * f) end
    end)
end

function Hub.StopResize()
    resizing = nil
    if hub and hub.grip then hub.grip:SetScript("OnUpdate", nil) end
end

local SWITCH = { on = true, ligar = true, ligado = true, sim = true, off = false, desligar = false, desligado = false, nao = false,
    simples = false, simple = false, detalhado = true, detailed = true }

function Hub.HandleCommand(rest)
    local word = string.lower(string.match(rest or "", "^%s*(%a*)") or "")
    if word == "" then
        if Hub.Enabled() then Hub.Toggle() else Hub.SetEnabled(true) end
        return
    end
    if word == "tamanho" or word == "size" or word == "escala" or word == "scale" then
        local n = tonumber(string.match(rest or "", "(%d+)%s*%%?%s*$") or "")
        if n and n >= Hub.SCALE_MIN * 100 and n <= Hub.SCALE_MAX * 100 and Hub.SetScale(n / 100) then
            Print(string.format(T("hub_size_set"), math.floor(Hub.Scale() * 100 + 0.5)))
        else
            Print(T("hub_size_usage"))
        end
        return
    end
    if word == "visual" or word == "look" then
        local opt = string.lower(string.match(rest or "", "^%s*%a+%s+(%a+)") or "")
        local value
        if opt == "" then value = not (DB() and DB().hubNew == true) else value = SWITCH[opt] end
        if value == nil then Print(T("hub_look_usage")) return end
        Hub.SetLook(value)
        if value and not Hub.Enabled() then Hub.SetEnabled(true) elseif Hub.Enabled() and not (hub and hub:IsShown()) then Hub.Open("home") end
        return
    end
    if word == "inicio" or word == "home" then -- 3.70: Início do seu jeito
        local arg = string.lower(string.match(rest or "", "^%s*%a+%s+(%a+)") or "")
        if arg == "padrao" or arg == "default" then Hub.ResetHome(); Print(T("hub_home_reset"))
        elseif arg == "cheios" or arg == "full" then Hub.SetHomeFull(true); Print(T("hub_home_full"))
        elseif arg == "finos" or arg == "slim" then Hub.SetHomeFull(false); Print(T("hub_home_on"))
        else
            if Hub.Enabled() then Hub.Open("home") else Hub.SetEnabled(true); Hub.Select("home") end
            Hub.SetHomeEdit(true)
        end
        return
    end
    if word == "lateral" or word == "sidebar" then -- 3.69: lateral completa / enxuta
        local arg = string.lower(string.match(rest or "", "^%s*%a+%s+(%a+)") or "")
        if arg == "todas" or arg == "all" or arg == "on" then Hub.SetAllNav(true)
        elseif arg == "ligadas" or arg == "compact" or arg == "off" then Hub.SetAllNav(false)
        else Hub.SetAllNav(not (DB() and DB().hubAllNav == true)) end
        Print(T(DB() and DB().hubAllNav == true and "hub_nav_all" or "hub_nav_compact"))
        return
    end
    if word == "passos" or word == "start" or word == "funcoes" or word == "features" then
        if Hub.Enabled() then Hub.Open("start") else Hub.SetEnabled(true); Hub.Select("start") end
        return
    end
    if word == "novidades" or word == "news" then
        if not Hub.Enabled() then Hub.SetEnabled(true) end
        ns.News.Open() return -- 3.89
    end
    if word == "comandos" or word == "commands" then ns.Help.Open() return end -- 3.72
    local value = SWITCH[word]
    if value == nil then Print(T("hub_usage")) else Hub.SetEnabled(value) end
end

---------------------------------------------------------------------------
-- Eventos: anota o nível das profissões ao entrar (para o "nesta sessão") e atualiza a página aberta.
---------------------------------------------------------------------------

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "SKILL_LINES_CHANGED" }) do pcall(events.RegisterEvent, events, event) end
events:SetScript("OnEvent", function()
    if not DB() then return end
    pcall(ReadProfs)
    if hub and hub:IsShown() and current == "profs" then Hub.Refresh() end
end)
