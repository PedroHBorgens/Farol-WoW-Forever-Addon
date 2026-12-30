# Farol — guia do projeto

Guia técnico para quem trabalha no código (pessoas ou assistentes de IA). Para usar o addon, veja o
[README](README.md) / [README.pt-BR](README.pt-BR.md). Mudanças por versão: [CHANGELOG](CHANGELOG.md).

**Farol** é um addon gratuito, de código aberto e **não oficial** para **WoW Forever**: barra de informações
personalizável, alarmes, janela de saques e avisos. Publicado no CurseForge: <https://www.curseforge.com/wow/addons/farol>. Licença MIT.

## Regras do projeto (não negociáveis)

1. **Segurança da informação em primeiro lugar.**
2. **Só ler e mostrar.** Nada de automação: o addon nunca lança magias, move, seleciona alvos, saqueia, rola dados,
   negocia, compra, vende, conserta ou mexe nas barras de ação. O teste `test_toc.lua` falha se o código usar APIs
   proibidas (`SendChatMessage`, `SendAddonMessage`, `CastSpell`, `PickupSpell`, `PlaceAction`, `RepairAllItems`,
   `loadstring`, `RunScript`, `C_Timer`, `hooksecurefunc`, `SetCVar`, `SetBinding`…). Não remova itens dessa lista.
3. **Não enviar nada.** Nenhuma mensagem de chat ou de addon. Amigos/guilda: só **quantidades**, nunca nomes.
4. **Português e inglês em tudo** que o jogador vê (textos do jogo, README.md e README.pt-BR.md, descrição do
   CurseForge).
5. **Todo dado salvo é validado ao carregar** (tipo, faixa, NaN/infinito); valores ruins voltam ao padrão.
6. **Toda mudança vem com teste.** Nada entra no `main` sem os testes passando.
7. **Nome e aparência não oficiais:** nunca usar marcas/arte da Blizzard como se fossem do addon.
8. **Função nova vem desligada.** O jogador decide o que liga; atualizar o addon nunca liga nada sozinho. Só vem
   ligado por padrão o que está nas listas aprovadas pelo dono em `tests/test_defaults.lua` (itens da barra, avisos,
   opções gerais e padrões `x ~= false`); o teste falha se aparecer outro. Novidade ligada a item/aviso entra em
   `Profiles.NEWS_ITEM`/`NEWS_WARN` (Core) para a mensagem de novidades dizer "desligado (ligue em Menu > ...)".

## Prioridade de design (decisão do dono, 3.32)

- **O estilo detalhado (Central do Farol) vem primeiro.** Toda novidade é desenhada primeiro para a Central: a prévia
  mostra a tela em cartões (`Hub.Kit`: `Panel`, `Card`, `Text`, `Stat`, `Bar`, `FitPair`) e o visual segue o padrão
  das telas 3.28–3.32.
- O **estilo simples** continua funcionando para quem já usa o Farol (é o padrão de quem atualizou): recebe a função,
  sem precisar do visual novo, e as janelas dele continuam no `test_textfit`.
- As regras do projeto continuam valendo igual (função nova desligada, PT/EN, nada enviado, texto nunca cortado).

## Nomes das 3 interfaces (decisão do dono, 3.56.1)

Use sempre estes nomes em textos do jogo, READMEs, CurseForge, changelog e aqui (o `test_newlook` falha se um texto
do jogo voltar a dizer "estilo simples/detalhado", "visual novo/de sempre", "simple/detailed style", "new/usual look"):

| Nome (PT / EN) | O que é | No código |
|---|---|---|
| **Janelas soltas** / **Separate windows** | cada janela abre sozinha | `db.hub = false` |
| **Central clássica** / **Classic hub** | Central com moldura fixa, a alça ◢ dá zoom | `db.hub = true`, `db.hubNew = false` |
| **Central moderna** / **Modern hub** | cartões arredondados, a alça ◢ dá espaço e as telas se reorganizam | `db.hub = true`, `db.hubNew = true` |

"Central" sozinha = qualquer uma das duas (a moderna é o padrão de instalação nova). As chaves salvas não mudam. Na
documentação técnica escreva "Central clássica" por extenso ("estilo clássico" aqui são as regras do jogo). Seções
antigas deste guia ainda falam em "estilo simples" (= janelas soltas), "estilo detalhado" (= Central) e "visual novo"
(= Central moderna).

## WoW Forever: fatos técnicos que custaram descobrir

- Cliente **1.60.1**, **Interface 16001**, família *Mainline* (API moderna, a mesma do Midnight).
- **O jogo nem sempre responde como a documentação diz (3.18).** Antes de usar uma API, pergunte: (1) e se vier `""`
  em vez de `nil` (reino vazio)? (2) o que o 2º/3º retorno significa *aqui* (no Forever o 2º de `UnitName` é o
  sobrenome, não o reino)? (3) funciona na hora em que vou ler — antes do `PLAYER_LOGIN`, em combate, no
  `PLAYER_LOGOUT` (ouro 0)? Ao sair, leitura que falhou **nunca apaga** o que já estava salvo (`RecordCharacter`
  mantém descanso e instâncias). Em dúvida, peça ao dono um `/run print(...)` no jogo **antes** do merge, e acrescente
  a resposta real ao simulador (modo `Mock.REAL`). Ouro só por `Profiles.Money()`; nome/reino só por
  `Profiles.ReadIdentity()`/`CurrentCharacter` (o `test_forever_real.lua` falha se outro arquivo chamar `GetMoney`,
  `GetRealmName`, `GetNormalizedRealmName`, `UnitName("player")` ou `UnitFullName`).
- **`/farol diagnostico` (Diag.lua, 3.18):** mostra no chat do jogador as leituras cruas (nome, sobrenome, reino,
  ouro), o último logout (`FarolCharDB.diag = { lz = o jogo deu 0 de ouro, t }`, validado) e contagens de eventos só
  na memória (`QUEST_TURNED_IN`, `QUEST_COMPLETE`, `QUEST_ACCEPTED`, mensagem `ERR_QUEST_COMPLETE_S`, `PLAYER_MONEY`).
  Ao descobrir outro comportamento estranho do jogo, acrescente uma linha ao diagnóstico.
  **3.60 (`/farol diagnostico medir`):** `Diag.Command(resto)` → `Diag.Measure(palavra)`: 60 s (`MEASURE_SECONDS`) com
  `ns.Wake` num quadro próprio, amostra a memória 1x/s (`Diag.Memory`, só crescimento positivo), conta Central/página
  (`Hub.Current`), barras visíveis e o máximo de `ns.Ticking()`; veredito leve < 400 KB/min (`Diag.LIGHT`), pesado
  ≥ 1500 (`Diag.HEAVY`) com causa provável; compara com `Diag.lastMeasure` (só na memória). Nada salvo; tempo inválido
  (NaN, < 0, > 10 s) é ignorado; `parar` cancela. `tests/test_measure.lua`.
- **De onde vem o XP e o ouro (Sources.lua, 3.19):** XP de missão = `xpReward` do `QUEST_TURNED_IN(id, xp, ouro)`;
  monstros = XP em luta ou até 3 s depois (`PLAYER_REGEN_*`); ouro de saque = com `LOOT_OPENED` aberto (+1 s);
  comerciante = entre `MERCHANT_SHOW`/`MERCHANT_CLOSED` (+ vendas, − compras/consertos). Sem valor na entrega, conta a
  mudança até 2 s antes/depois. "Outros" = total da sessão − as outras (a soma sempre bate). O XP chega pelo
  `SampleXP` do Core (`Sources.OnXP`); `ResetSession` chama `Sources.Reset`. Sem "por hora" por origem (o jogo não
  diz o tempo de cada atividade). Resumo salvo: `lastSession.src = { qx, mx, ox, qn, qg, lg, sg, bg, og }` (validado).
  Confirmado no jogo (3.19): o WoW Forever informa o XP e o ouro da recompensa no `QUEST_TURNED_IN` (ex.: XP 3131,
  18s); missão sem moedas vem com ouro 0.
- **Janela de chat (3.20):** todo texto do Farol passa por `Print` (Core), que escreve com `AddMessage` na janela
  escolhida (`FarolDB.chatWindow` = nome de uma aba do jogador; "" = chat principal; `Profiles.ChatWindows` lê
  `GetChatWindowInfo(i)` + `ChatFrame<i>`, só abas mostradas/encaixadas). Aba que sumiu ou deu erro = chat principal.
  O Farol **nunca** cria/renomeia/configura abas (`FCF_*`, `SetChatWindow*`, grupos de mensagens: proibidos no
  `test_toc.lua`). Módulo novo: use `ns.Print`, nunca `DEFAULT_CHAT_FRAME:AddMessage` direto.
- O cliente lê **`Farol_Mainline.toc`** (não o `Farol.toc`). `Farol_Camelot.toc` é reserva. Ao mudar a versão do
  cliente, atualize a linha `## Interface:` (versão `1.60.1` → `16001`).
- Pasta de addons: `World of Warcraft/_forever_/Interface/AddOns/`.
- **Personagem (3.15.1):** o WoW Forever devolve `GetRealmName() == ""` e tem sobrenome: `UnitName("player")` =
  ("Oxis", "Raknash"). `CurrentCharacter` usa nome + sobrenome ("Oxis Raknash") e o reino de reserva
  `Profiles.REALM_FALLBACK` ("-", mostrado como "este reino" por `Profiles.RealmLabel`). Nunca mostre o "-" cru: use
  `ns.RealmLabel`. `/farol aviso status` mostra como o personagem foi identificado.
- **Ouro ao sair (3.17.1):** no `PLAYER_LOGOUT` o WoW Forever devolve `GetMoney() == 0` — confirmado com o
  `/farol diagnostico` (3.18): acontece na **saída de verdade** (voltar à seleção de personagens/sair do jogo); no
  `/reload` o ouro vem certo. O simulador dá 0 nos dois casos (mais rígido, de propósito). Leia o ouro só por
  `Profiles.Money()` (guarda `Profiles.lastMoney` durante o jogo e no `PLAYER_MONEY`; com `Profiles.loggingOut` devolve
  a última leitura). Nunca chame `GetMoney` direto no que roda ao sair (ouro dos personagens, resumo da sessão).
- **"Secret values"** (restrições do Midnight): em combate alguns valores ficam bloqueados. Toda leitura passa por
  `pcall` / `Safe()` e `ns.IsSecret()`; se bloqueado, a barra mostra `--` em vez de dar erro.
- **Talentos no estilo clássico** (3 árvores, 1 ponto por nível a partir do 10, 51 no 60) e **magias com graus**.
- Pontos de talento não gastos: o nome da função mudou entre versões do WoW. `Warnings.lua` consulta **todas**
  (`UnitCharacterPoints`, `GetUnspentTalentPoints`, `GetNumUnspentTalents`, `C_Traits`) e uma **estimativa**
  (nível − 9 − pontos gastos via `GetTalentTabInfo`) e usa o **maior** valor. `/farol aviso status` mostra cada fonte.
- Reputação acompanhada: clientes modernos usam `C_Reputation.GetWatchedFactionData`, os antigos
  `GetWatchedFactionInfo`; o Core tenta os dois (`GetWatchedFaction`) e `/farol aviso status` mostra qual funcionou.
- Resets: `C_DateAndTime.GetSecondsUntilDailyReset` / `GetSecondsUntilWeeklyReset`; clientes antigos só têm
  `GetQuestResetTime` (diário). Valores fora da faixa (negativo, NaN, infinito, diário > 2 dias, semanal > 8 dias)
  são recusados (`ns.GetResetTimes`).
- Profissões: clientes modernos usam `GetProfessions` + `GetProfessionInfo`; os antigos, `GetSkillLineInfo` (o grupo
  com profissões "abandonáveis" e o grupo seguinte, das secundárias; armas e defesa ficam de fora). Não expandimos
  grupos fechados (isso mexeria na interface do jogador). Limite final do estilo clássico: 300 (`PROF_FINAL`).
- Lixo nas bolsas: clientes modernos usam `C_Container.GetContainerItemInfo` (tabela) e `C_Item.GetItemInfo`; os
  antigos, `GetContainerItemInfo`/`GetContainerItemLink` e `GetItemInfo`. Preço de venda = 11º valor de `GetItemInfo`.
  Item ainda não carregado volta `nil`: fica "pendente" e entra na próxima atualização. **Nunca vender** (o
  `test_toc.lua` proíbe as funções de vender/mover/destruir/equipar itens). `NUM_BAG_SLOTS` é validado (`LastBag`).
- Descanso de personagens deslogados: o jogo não informa; o Core **estima** (`EstimateRest`) pelas regras do estilo
  clássico — estalagem/cidade (`IsResting` ao sair) 5% do XP do nível a cada 8 h, fora 1/4 disso, máximo 150%.
  Se o WoW Forever usar outras taxas, ajuste `REST_INN_RATE`/`REST_OUT_RATE`.
- Munição e reagentes: tabela `SUPPLIES` por classe (`UnitClass` → arquivo da classe), IDs do jogo clássico; contagem
  com `C_Item.GetItemCount`/`GetItemCount` e, para munição, `GetInventoryItemCount("player", 0)`. Grupo só é
  acompanhado depois de visto (`FarolCharDB.supplySeen`). Limites em `warnings.ammoYellow/ammoRed/reagYellow/reagRed`
  (vermelho < amarelo; 0 no amarelo = sem amarelo). Se o WoW Forever usar outros IDs, ajuste `SUPPLIES`.
- Instâncias salvas: `GetNumSavedInstances`/`GetSavedInstanceInfo` (12º/11º valores = chefes mortos/total nos clientes
  modernos; o 3.3.5a não tem). A lista só existe depois de `RequestRaidInfo` → evento `UPDATE_INSTANCE_INFO`
  (`locksLoaded`). Pedido ao servidor: 1 vez no login (`isInitialLogin`) e no máximo 1 vez por minuto
  (`RequestLockouts`). Guardado em `chars[...].locks = { {n, k, b, r = data do fim} }` (máx. 20), validado ao carregar.
  São os **dois únicos** pedidos ao servidor do addon (este e a lista da guilda): nunca adicionar outro sem limite.
- Apelidos de comando (`ITEM_ALIASES`, `KEYS`, `WORDS`) não podem repetir nome: em Lua o segundo sobrescreve o
  primeiro em silêncio. Um teste do `test_toc.lua` confere. Ex.: "descanso" = pausa; XP descansado = "descansado".
- `PLAYER_ENTERING_WORLD` traz `(isInitialLogin, isReloadingUi)` nos clientes modernos; nos antigos vem sem
  argumentos e também dispara ao trocar de zona/instância. O resumo da sessão usa isso para aparecer só no login.
- No chat do WoW, `|` inicia códigos (`|c` cor, `|H` link, `|T` textura). **Barra literal = `||`.** Um teste confere
  todos os textos.
- `GetChecked()` devolve `1/nil` em clientes antigos: sempre converter com `and true or false`.
- **Esconder uma caixa de texto tira o foco dela (3.53.1):** no jogo, `Hide()` num `EditBox` (ou no quadro em que ele
  está) tira o foco. Janela que se redesenha a cada letra **nunca** esconde e mostra a caixa de busca (o "Onde está o
  item" e o Receitas faziam isso: uma letra por vez). O simulador faz igual e o `tests/test_focus.lua` digita em todas
  as caixas de todas as janelas (simples e na Central). Janela nova com caixa de texto entra na lista `WINDOWS` dele.
- **Texto com largura e sem lado definido sai centralizado no jogo (3.53.1):** FontString com `SetWidth` (ex.: pelo
  `FitPair`) precisa de `SetJustifyH("LEFT")`/`"RIGHT"`; o simulador não centraliza, então confira o `_justify`.
- **Nunca valide vários retornos com `ipairs({ a, b, c })`**: o `ipairs` para no primeiro `nil` e deixa passar um valor
  ausente (já causou erro no arrasto do botão do minimapa). Use índice fixo (`for i = 1, n`) ou trate `nil` antes.
- Metas de farm: contagem com `C_Item.GetItemCount(id, true)`/`GetItemCount(id, true)` (o `true` inclui o banco quando
  o cliente informa). Do link (Shift + clique) só se lê o número e o nome do item; nada é guardado do link. Busca pelo
  nome: `GetItemInfo(nome)`, depois bolsas, depois o histórico de saques. A contagem do início da sessão fica só na
  memória (recomeça se a quantidade cair, ex.: vendeu/usou).
- Diário de missões: modernos `C_QuestLog` (`GetNumQuestLogEntries`, `GetInfo`, `IsComplete`, `IsFailed`,
  `GetQuestObjectives`, `GetMaxNumQuestsCanAccept`); antigos `GetQuestLogTitle` — a ordem muda: quando o 4º valor é
  número (grupo sugerido do 3.3.5a), categoria/fechada/completa andam uma posição; completa = 1 (pronta) ou -1 (falhou).
  Limite: `GetMaxNumQuestsCanAccept` → `MAX_QUESTLOGQUESTS` → 20. Nunca abrir categorias fechadas (só avisar no tooltip).
- **Valor das missões prontas (3.23):** `GetQuestLogRewardXP(id)` / `GetQuestLogRewardMoney(id)` (cobre) pelo ID de cada
  missão do diário — confirmado no WoW Forever com `/run` (ex.: 5350 XP, 1800 cobre; sem moedas = 0). `Quests.Value`
  soma as prontas e compara com `UnitXPMax − UnitXP` ("nível 23 → 24 (sobram X XP)"; o XP do nível seguinte o jogo não
  informa, então não mostramos %). Opções `warnings.questValue` (barra/tooltip) e `warnings.questLevel` (aviso 1x por
  nível), ambas desligadas. Clientes antigos: sem recompensa por ID (pedir a recompensa exigiria selecionar a missão
  no diário, `SelectQuestLogEntry`, proibido).
- Pedra de Regresso: item 6948; lugar com `GetBindLocation`; recarga com `C_Container.GetItemCooldown` (modernos) ou
  `GetItemCooldown` (antigos) — duração ≤ 1,5 s é a recarga global e não conta. Sem lugar informado, o item some da barra.
- Item da barra **ausente** nos dados salvos (item novo para quem já usa) vem **desligado**; o padrão de `ITEM_DEFAULTS`
  só vale em instalação nova (sem lista de itens salva). Valor inválido volta ao padrão.
- **Cores de estado só pela paleta `ns.C`** (`good`/`warn`/`bad`/`dim`, Core): nunca escreva `|cff40ff40` etc. nos
  módulos (um teste do `test_a11y.lua` confere). `Profiles.ApplyPalette()` troca a paleta pela opção `colorblind`
  (azul `66b3ff` / amarelo / laranja `ff8a33`; padrão verde / amarelo / vermelho `ff6666`). Texto de apoio: `ns.Dim(fs)`
  (cinza 0,75), não `GameFontDisable`. Campos de número: `box.farolApply` + `ns.TabChain(lista)` (Tab grava só se mudou).
  `ns.MakeToplevel` também põe o fundo opaco (`frame.farolBacking`). Selos dos botões 📝 👜 também via `ns.C` (nada de
  `badge:SetTextColor`); `Profiles.SetColorblind` repinta na hora. Ouro: número na cor do texto, cor só em g/s/c
  (`FormatMoney`): amarelo é só "atenção". **Textos descrevem o estado, não a cor** ("bom/atenção/alerta",
  limites "atenção/crítico"): com a opção de daltonismo, verde/vermelho viram azul/laranja (`test_copy.lua` confere).
- **Plurais e "Limpar" (3.13.1):** nada de "(s)"/"(ns)" (só em textos de diagnóstico `*_status`/`*_usage`): chave
  normal = plural e `<chave>_1` = singular, com os mesmos `%d/%s`; use `ns.TN(chave, n)`. Botão que apaga uma lista
  usa `ns.ConfirmClick(botão, n, "chave_ask", ação)`: 1º clique pergunta "Apagar N itens?", 2º em até 5 s faz;
  lista vazia faz direto; quem atualiza a janela zera `botão.farolAsk`.
- **Dados salvos enormes (3.13.2):** um arquivo adulterado pode ter centenas de milhares de itens ou nomes com
  megabytes de espaços. No `Sanitize`, listas usam `ns.KeepLast(lista, máx., limpar)` (pega os mais recentes do fim
  para o começo, linear) — nunca `while #l > máx. do table.remove(l, 1) end` — e textos usam `ns.Trim(texto)` (corta em
  1024 bytes e apara em tempo linear) — nunca `string.match(texto, "^%s*(.-)%s*$")` em texto salvo (quadrático). Só
  comandos do chat (≤ 255 letras) podem usar esse padrão. `tests/test_hardening.lua` confere.
- **Desfazer (3.13):** ação que apaga ou muda várias coisas de uma vez tem "Desfazer" visível, só na sessão:
  `Profiles.packBackup` (pacotes; `name` some ao mexer num item), `Tasks.lastRemoved` / `Farm.lastRemoved` (cópias,
  nunca a tabela salva; posição inválida → fim da lista; respeita o limite de 10). Botão escondido quando não há o
  que desfazer.
- Missões concluídas (3.14): entrega por `QUEST_TURNED_IN(id)`; nome/nível capturados no `QUEST_COMPLETE` (janela de
  recompensa: `GetQuestID`/`GetTitleText` + diário) ou `C_QuestLog.GetTitleForQuestID`; clientes antigos (sem
  `C_QuestLog`) pela mensagem do sistema `ERR_QUEST_COMPLETE_S`. Total: `C_QuestLog.GetAllCompletedQuestIDs` (moderno) ou
  `GetQuestsCompleted` (antigo; 0 = não informado, porque no 3.3.5a precisa de `QueryQuestsCompleted`, um pedido ao
  servidor que **não** fazemos). Nomes de missões antigas exigiriam pedir ao servidor: não pedimos. Nada é gravado com
  `questRecord` desligado (regra 8); o total ao vivo aparece na barra mesmo assim (só leitura). 3.15: com o registro
  ligado, `Completed.ReadIDs` guarda os IDs concluídos em `completed[...].a` (crescente, sem repetir, máx. 15000, os
  maiores) a cada login; a opção `questShowOld` (desligada) mostra na janela os que não estão no registro, só pelo ID.
  3.16: clicar numa linha mostra o link do Wowhead (`Completed.WowheadURL`: `wowhead.com/forever/pt/quest=ID/` ou
  `/forever/quest=ID` em inglês, sem barra no fim; só de ID inteiro válido) numa caixa só de leitura para Ctrl+C; o addon não acessa a internet.
  3.17: dicionário `FarolDB.questNames[id] = { n ≤ 60, l?, t }` (conta, máx. 5000 os mais recentes; `SanitizeNames`
  escolhe os mais recentes pelos números antes de limpar o texto) aprendido de `QUEST_DETAIL`, `QUEST_ACCEPTED`,
  `QUEST_LOG_UPDATE` (no máx. a cada 5 s), `QUEST_COMPLETE` e entregas; só com `questRecord` ligado. Nunca buscar nomes
  no Wowhead (termos de uso proíbem coleta) nem com pedido ao servidor sem autorização do dono.
- **Itens guardados (3.26, Keep.lua):** `FarolDB.keep = { {id, n ≤ 40, r? ≤ 40, k = "l"|"p"|nil, v, p?} }` (máx. 50,
  sem id repetido) + `FarolCharDB.keepSeen[id] = true` (aviso "já pode" dado uma vez por personagem). Contagem:
  `GetItemCount(id, true)` (total) e `GetItemCount(id)` (bolsas); banco = diferença. Nível do evento
  `PLAYER_LEVEL_UP(level)` vale mais que `UnitLevel` (que ainda pode estar no antigo). Profissão pelo nome em
  `ns.ReadProfessions`. Junk (`GetJunk`) pula ids guardados. Linha no tooltip do item: `TooltipDataProcessor.
  AddTooltipPostCall(Enum.TooltipDataType.Item, …)` (modernos) ou `GameTooltip:HookScript("OnTooltipSetItem")`
  (antigos), registrada **só** quando o jogador liga `keepTooltip`, uma única vez, cada chamada em `pcall`, só
  acrescenta uma linha no `GameTooltip`. Shift + clique de item só chega na caixa do chat: o fluxo é
  `/farol guardar [link]: motivo` (a caixa da janela aceita o nome). Lista de escolha (`FarolKeepPick`): bolsas
  (`ns.ReadBagSlot`) + `FarolCharDB.keepBank = { t, l = { {id, n, c, q} } }` (máx. 1000), anotado só com o banco
  aberto (`BANKFRAME_OPENED`/`PLAYERBANKSLOTS_CHANGED`/`BAG_UPDATE` enquanto aberto; bolsas -1, `LastBag()+1..+NUM_BANKBAGSLOTS`
  e `Enum.BagIndex.CharacterBankTab_N`); leitura sem espaços não apaga o anotado. "✓" não existe na fonte do jogo:
  `Keep.CHECK` usa a textura `ReadyCheck-Ready`. Janela de saques: botão "Guardar" (`Keep.KeepLink`).
- **Registro de combate (3.35, Combat.lua):** o `COMBAT_LOG_EVENT_UNFILTERED` é **bloqueado** para addons no WoW Forever
  (`RegisterEvent` dá o aviso "ForceTaint_Strong", confirmado com `/run`); `C_CombatLog` só tem configuração (nunca
  usar: `ClearEntries`, `SetMessageLimit`...). O que funciona (lido no jogo): **`C_DamageMeter`** —
  `GetAvailableCombatSessions()` = `{ {sessionID, name (o inimigo principal), durationSeconds} }`;
  `GetCombatSessionFromID(id, tipo)` = `{ combatSources = { {name, sourceGUID, classFilename, totalAmount,
  amountPerSecond, isLocalPlayer, deathTimeSeconds, deathRecapID...} } }`; `GetCombatSessionSourceFromID(id, tipo,
  guid)` = `{ combatSpells = { {spellID, totalAmount, isAvoidable, isDeadly, overkillAmount, creatureName,
  combatSpellDetails = { {unitName, amount, isMob, isPet, unitClassFilename} }} } }`. Tipos (`Enum.DamageMeterType`):
  DamageDone 0, Dps 1, HealingDone 2, Hps 3, Absorbs 4, Interrupts 5, Dispels 6, DamageTaken 7, AvoidableDamageTaken 8,
  Deaths 9, EnemyDamageTaken 10; sessões: Overall 0, Current 1, Expired 2. Lido **depois** da luta
  (`PLAYER_REGEN_ENABLED` → no próximo segundo, fora de `InCombatLockdown`), só sessões com id maior que
  `combat.last` (`Combat.Baseline` no login). **Nunca** `ResetAllCombatSessions` (o simulador marca `H.meterReset`).
  `UNIT_COMBAT(unit, ação, flag, valor, escola)` funciona em combate (WOUND/MISS/DODGE..., flag CRITICAL/BLOCK_REDUCED);
  o jogo manda cada evento **duas vezes**: ignora a cópia no mesmo `GetTime`. Nome da habilidade: `C_Spell.GetSpellName`;
  ícone `C_Spell.GetSpellTexture`; explicação ao passar o mouse `GameTooltip:SetSpellByID` (em `pcall`). A escola
  (cor) da habilidade o medidor não informa e `C_Spell.GetSpellInfo` também não (lido no jogo): `Combat.SpellSchool`
  procura em `C_Spell.GetSpellDescription(id)` o nome de cada escola dado pelo jogo (`C_Spell.GetSchoolString(2..64)`,
  ex.: "dano de Fogo" / "Fire damage"); sem escola mágica = física (1); descrição vazia = sem cor e tenta de novo. Cor
  = `COMBATLOG_DEFAULT_COLORS.schoolColoring[escola]` (existe no Forever; validada) ou as padrão do registro de combate.
  As constantes `SCHOOL_MASK_*` não existem no Forever (use os números). **Nomes de outros jogadores só na memória** (`live`, tabela fraca;
  decisão do dono): no disco `pl = true` sem `n`, título de luta contra jogador `np = true`; o `Sanitize` apaga
  qualquer `n` com `pl`. `FarolCharDB.combat = { last, list (máx. 50, mais recente primeiro) = { {t, s, n?, np?, x, k
  = "duel"?, r = "w"/"l", d, tk, h, dd, sp = { {i, a} } (10), hits = { {i, a, n?, pl?, c?, ev?, dl?, pt?} } (10),
  pa = { {a, b, al?, me?, pl?, n?, c?, pt?} } (20), u = {hit, crit, miss, blk, got, gcrit, avoid}} } }`. Opção
  `db.combatLog` (desligada). Textos com o prefixo `cbt_` (o `cb_` já era das cores: o `test_toc` agora falha se dois
  arquivos definirem a mesma chave de texto).
- **Linha do tempo (3.38, Timeline.lua):** `db.timeline` (desligada) + `FarolDB.timelineDays = { {k = AAAAMMDD, ...} }`
  (máx. 90, crescente, sem dia repetido; `Timeline.Sanitize` com `ns.KeepLast`). Cada dia guarda só números: ouro da
  conta no fim (`AccountGold` = `chars` menos o atual + `ns.Money()`, nunca `GetMoney`), origens pelas diferenças do
  `Sources.Snapshot` (`Sources.epoch` muda no `Sources.Reset`: base zerada; diferença negativa = ignora), níveis
  (`PLAYER_LEVEL_UP`), masmorras (`Runs.Finish` → `Timeline.OnRun`), missões e tempo jogado (`GetTime`, no máx. 60 s
  por amostra). Amostra a cada 10 s, no `PLAYER_ENTERING_WORLD` e no `PLAYER_LOGOUT`. Relógio: `Timeline.clock` (testes)
  ou `time`. Comando `/farol linha` (`historico` já é o histórico de avisos).
- **Onde está o item (3.39, Where.lua):** **sempre ligado** (decisão do dono, 3.41.1: sem opção `itemWhere`, sem
  botão/comando de desligar, fora dos Primeiros passos; `itemWhere` salvo é descartado) + `db.itemWhereTip` (desligado) e `FarolDB.whereChars[reino][nome]
  = { t, kt?, b = {[id] = qtd}, k = {...}, e = {...} }` (bolsas/banco/vestido; 20 reinos × 60 nomes, 600 itens por
  mapa, 30 vestidos; banco sem `kt` = nunca visto e é descartado) + `whereNames[id] = { n ≤ 80, q?, t }` (máx. 4000, os
  mais recentes). Bolsas por `ns.ReadBagSlot` 2 s depois de `BAG_UPDATE`/`PLAYER_EQUIPMENT_CHANGED`; banco só entre
  `BANKFRAME_OPENED`/`CLOSED` (`Keep.BankBags`/`Keep.NumSlots` exportados); vestido por `GetInventoryItemID("player",
  1..19)` (erro = mantém o anotado); leitura com 0 espaços não apaga. Tooltip: o gancho é o do Keep (`Keep.HookTooltip`
  chama `Where.AddTooltipLine`; `Keep.TooltipItemId`). Esquecer personagem: `Where.Take/Put/KeepOnly/Count` (Core).
  Números ≥ 100000 viram "999k"/"2.0M" (coluna estreita). Start: cartões com 5 linhas (`CARD_H` 210, `ROW_H` 34);
  barra lateral da Central: 20 seções em grupos (3.45), 22 px cada. Correio (3.42): `Where.Search` soma `ns.Mail.Items(reino, nome)`
  (só com `mailLog` e só cartas não expiradas) no campo `m` (coluna CORREIO; VISTO na fonte pequena); `Where.NameOf` exportado.
- **Busca na Central (3.40, Search.lua):** `db.hubSearch` vem **ligada** (aprovado pelo dono: lista `ON_GENERAL` do
  `test_defaults.lua`; vale para quem atualiza também). Caixa `FarolHubSearch` no topo da Central (`Search.BuildBox`,
  só com a opção ligada; `Search.RefreshBox` no `Hub.Refresh`); página `pages.search` fora da barra lateral
  (`Hub.Select("search")`, `Hub.Current()`/`Hub.Frame()` exportados). Digitar espera 0,25 s (`OnTextChanged` só com
  `userInput`); ≥ 2 letras; `Search.Fold` (minúsculas + sem acentos UTF-8) e `string.find(..., true)` (nunca padrão do
  Lua); busca limpa sem `|` e até 60 bytes; link de item = procura pelo número (só o cartão Itens). Cartões
  (`Search.CARDS`): seções e opções (`Hub.SECTIONS`, `Start.GROUPS` com "Ligar" por `Start.Toggle`/`Start.IsOn`,
  `name_<item>`, `warn_opt_<aviso>`, opções gerais → `ns.OpenOptions(aba)` na Central), itens (Where/keep/farm), anotações
  (`Notes.Select`) e tarefas, missões (lista do personagem + `questNames`; filtra o `FarolCompletedSearch`), personagens,
  comandos (`ns.HELP_KEYS` = `Profiles.HELP_KEYS`, a lista da ajuda). Até 5 linhas por cartão. Textos que não cabem
  são cortados com "..." por `Search.Fit` (mede com `GetStringWidth`, folga de 18%); o tooltip mostra o texto inteiro.
  Sem a Central, `/farol buscar` responde no chat. Nada é salvo além da opção. Caixinha "Busca na Central" é a
  **última** criada no `BuildControls` (os testes contam por posição).
- **Reputações (3.41, Reputation.lua):** `db.repLog` + `db.repWarn` + `db.repTip` (desligados) e
  `FarolCharDB.rep = { d = { {k = AAAAMMDD, f = { [id] = {s, e} }} } }` (máx. 30 dias crescentes sem repetir, 100 facções
  por dia; só números: o nome **não** é salvo, vem do jogo). Leitura: `C_Reputation.GetNumFactions`/
  `GetFactionDataByIndex` (modernos; campos `factionID`, `reaction`, `currentReactionThreshold`, `nextReactionThreshold`,
  `currentStanding`, `isHeader`, `isHeaderWithRep`, `isCollapsed`) ou `GetNumFactions`/`GetFactionInfo` (antigos; 14º
  valor = id). **Confirmado no WoW Forever (3.41, `/run`):** `C_Reputation.GetNumFactions()` = 16 e o
  `GetNumFactions`/`GetFactionInfo` globais não existem (`nil`); o grupo vem com valores, mas `isHeaderWithRep = false`
  (é pulado); valores absolutos (neutro 0/3000 com 1309). Grupo fechado: **nunca** abrir (só contar e avisar). No login, até 5 s depois de `UPDATE_FACTION` e no
  `PLAYER_LOGOUT`; leitura vazia não apaga a anterior. O dia começa no último valor conhecido (`s` = `e` do dia anterior
  com a facção). Média = só os dias com ganho; "próximo em ~N dias" = falta / média. Aviso de nível novo pela
  janelinha dos avisos: `Warnings.Notice(texto, chave)` (exportado na 3.41; sem estado, Silenciar/Lembrar não guardam
  nada). Cor da barra só pela paleta (≤3 `bad`, 4 `warn`, ≥5 `good`). Busca: facções entram no cartão "Personagens e
  reputações" (`Reputation.Find`). Testes trocam `Reputation.clock`. Simulador: `H.factions`.
- **Caixa de correio (3.42, Mail.lua):** `db.mailLog` + `db.mailWarn` (desligados) e `FarolDB.mailChars[reino][nome] =
  { t, n? = total na caixa se maior que o mostrado, l = { {x = expira (time()), g? = cobre, i = {[id] = qtd}} } }` (20 reinos
  × 60 nomes; 60 cartas por personagem, as que expiram primeiro; 16 itens por carta; só cartas com itens ou ouro; **o
  remetente nunca é salvo**). Leitura só com a caixa aberta pelo jogador: `MAIL_SHOW` marca aberta (a caixa ainda vem
  vazia), lê 0,5 s depois de `MAIL_INBOX_UPDATE` e no `MAIL_CLOSED`; `GetInboxNumItems` (mostradas, total),
  `GetInboxHeaderInfo(i)` (5º = dinheiro, 7º = dias com fração, 8º = tem item), item por `GetInboxItemLink` (id do link) e
  `GetInboxItem` (moderno: nome, **id**, textura, qtd; antigo: nome, textura, qtd), `ATTACHMENTS_MAX_RECEIVE` validado. **Confirmado no WoW Forever (3.42, `/run`):** `GetInboxNumItems()` = 2, 2;
  `GetInboxHeaderInfo` = dinheiro em cobre (1649), dias com fração (29.92), itens = número de anexos ou `nil`;
  `GetInboxItem(1, 1)` = "Carne-seca Dura", **117**, 133972, 1, 1, true, false (formato moderno).
  Caixa vazia de verdade grava lista vazia; nenhuma carta lida (erro em todas) não apaga. **Nunca** pegar/devolver/apagar/
  enviar nem `CheckInbox` (pedido ao servidor; a janela do jogo é quem pede): proibidas no `test_toc`. Aviso no login
  (5 s depois do 1º `PLAYER_ENTERING_WORLD`, 1 vez por sessão) por `Warnings.Notice(texto, "mail")`. Esquecer
  personagem: `Mail.Count/Take/Put/KeepOnly` (Core); a lista da confirmação (`Hub.FitParts`) corta com "..." e mostra
  tudo no tooltip. Testes trocam `Mail.clock`; simulador `H.mail`/`H.mailTotal`.
- **Receitas dos personagens (3.43, Recipes.lua):** `db.recipeLog` + `db.recipeTip` (desligados) e
  `FarolDB.recipeChars[reino][nome] = { t, p = { [id da profissão] = { n ≤ 40, s, m, t, r = {[id da receita] = id do item
  (0 = não informado)} } } }` (20 reinos × 60 nomes; 12 profissões, 1000 receitas cada; só as aprendidas) +
  `FarolDB.recipeNames[id] = { n ≤ 60, t }` (máx. 4000; `SanitizeNames` escolhe pelos números antes de limpar o texto).
  **Confirmado no WoW Forever (3.43, `/run`):** `C_TradeSkillUI` existe e `GetNumTradeSkills` não; `GetAllRecipeIDs()`
  traz **também as não aprendidas** (32 contra 12 em Primeiros Socorros) → filtra `GetRecipeInfo(id).learned == true`;
  `GetRecipeSchematic(id, false).outputItemID` = item (1230117 → 279968; os ids de item do Forever são grandes);
  `GetBaseProfessionInfo()` = professionName, skillLevel 150, maxSkillLevel 150, professionID 129; `IsTradeSkillReady()`
  = true com a janela aberta; **com a janela fechada o jogo ainda responde com a última profissão** → lê só entre
  `TRADE_SKILL_SHOW` e `TRADE_SKILL_CLOSE` (0,5 s depois de `TRADE_SKILL_LIST_UPDATE`/`DATA_SOURCE_CHANGED`/
  `NEW_RECIPE_LEARNED`). Link de outro jogador, guilda ou NPC (`IsTradeSkillLinked`/`Guild`/`GuildMember`/
  `IsNPCCrafting`) não anota; leitura vazia não apaga. **Nunca** fabricar, abrir/fechar a janela nem mudar filtros
  (proibidas no `test_toc`). Quem sabe fazer: `Recipes.Crafters(item)` (só com `recipeLog`) usado pelo `Where` (linha
  `kind = "craft"` embaixo do item aberto), pela Busca (cartão Itens, `Recipes.Find`) e pelo tooltip (gancho do
  `Keep.HookTooltip` → `Recipes.AddTooltipLine`, só com `recipeTip`). Esquecer personagem: `Recipes.Count/Take/Put/
  KeepOnly` (Core). Testes trocam `Recipes.clock`; simulador `H.trade = { prof = {id, nome, s, m}, ready, linked,
  recipes = { {id, nome, aprendida, item} } }` (sem `C_TradeSkillUI` no modo `wotlk`). Primeiros passos: "Metas de
  ouro e nível" foi para o cartão Barra (cada cartão tem 5 linhas).
  **3.58 (do que preciso para fabricar):** junto com as receitas, `FarolDB.recipeMats[receita] = { t, m = { {i, q 1..1000} } }`
  (máx. 4000 receitas pelos mais recentes, 8 materiais, só `reagentType` 1 = comum; o opcional fica de fora) e
  `FarolDB.craftPlans = { {r, n 1..999} }` (máx. 10, sem receita repetida; `SanitizeMats`/`SanitizePlans`). **Confirmado
  no WoW Forever (3.58, `/run`):** `GetRecipeSchematic(id, false).reagentSlotSchematics[i]` = `{ quantityRequired = 5,
  reagentType = 1, reagents = { {itemID = 2318} } }`. Quanto tem = `Where.Holdings(id)` (bolsas + banco + vestido +
  correio de todos os personagens do reino); `Recipes.Need(id, n)`, `CanMake(item)` (linha "materiais para N" do
  Where), `UsedIn(item)` (tooltip "Usado em", com `recipeTip`), `SetPlan`/`PlanStatuses` (cartão Metas da Início,
  linhas "Fabricar: …" com barra) e `MakeFarm` (`Farm.Set` para cada material que falta, só no clique). Janela:
  clicar numa receita troca o quadro Personagens pelo de materiais (`FarolRecipesMat1..8`, `Less`/`More`, `Farm`,
  `Back`; seleção só na sessão). Simulador: 5º campo da receita no `H.trade` = `{ {item, qtd, tipo?} }`.
  `tests/test_crafting.lua`. A busca do Onde está o item usa `string.lower` (não iguala "Ó"/"ó").
- **Nomes genéricos** em tudo que o jogador vê (addon, READMEs, CurseForge, imagens, vídeos): nada de personagens,
  lugares ou itens da Blizzard. Um teste do `test_toc.lua` procura uma lista desses nomes; ao achar outro, acrescente.

## Estrutura

```
Farol/
  Farol*.toc        4 arquivos (.toc); mesma versão em todos; ordem de carga: Core, Alarm, Loot, Warnings,
                    Appearance, Order, MyBar, MyWarnings, BarClick, MySettings, Tasks, Notes, Goals, Farm, Keep, Quests, Hearth, Runs, Combat, Completed, Sources, Timeline, Where, Reputation, Mail, Recipes, Shop, Who, Records, Checklist, Trades, Spend, Perf, Share, Sheet, ItemSheet, Search, Help, Diag, News,
                    Hub, Start, MinimapButton
  Core.lua          barras (até 3, grade de células), 31 itens, tooltip, menu de opções, comandos /farol, dados salvos
  Alarm.lua         alarmes do relógio, soneca, janela e janelinha
  Loot.lua          janela de últimos saques, menus suspensos próprios, botão 👜
  Warnings.lua      avisos (durabilidade, bolsas, talentos, graus, profissões, munição, reagentes, pausa, água, tarefas),
                    "Silenciar / Lembrar em N min" (2–30), janela agrupada para vários avisos (texto quebra em até 3 linhas,
                    tooltip com o aviso inteiro, alça ◢ de largura em `warnings.popupW`), histórico 📝, controles da aba Avisos
  Appearance.lua    escala, fundo, tamanhos de texto/ícone, formato (uma linha / uma coluna), esconder em combate,
                    mostrar/esconder os botões rápidos 📝 👜
  Order.lua         ordem dos itens na barra
  MyBar.lua         Sua barra (3.74): lista dos itens ligados, adicionar item e ver todos, na aba Itens da barra da Central
  MyWarnings.lua    Seus avisos (3.75): lista dos avisos ligados, exemplo, adicionar aviso e ver todos, na aba Avisos da Central
  BarClick.lua      A barra leva ao lugar (3.76, ligado para todos): clique esquerdo num item abre a tela dele
  MySettings.lua    Configurações mais simples (3.77): aba Geral da Central por assunto, cada opção com a sua explicação
  Tasks.lua         lista de tarefas diárias/semanais (janela, item "tasks" da barra, tooltip, /farol tarefa)
  Notes.lua         bloco de notas da conta (até 10 anotações: título + texto + concluída; janela, item "notes",
                    tooltip, /farol notas; apagar com confirmação e Desfazer)
  Goals.lua         metas de ouro e de nível (janela, item "goals" da barra, tooltip, estimativa pelo ritmo, /farol meta)
  Farm.lua          metas de farm/itens (item "farm", tooltip com ritmo, linhas na janela de Metas, "+ Meta" nos saques,
                    /farol meta item, /farol farm)
  Keep.lua          itens guardados para depois (3.26: lista da conta com motivo e "quando", lembretes no comerciante
                    e na hora certa, linha opcional no tooltip do item, fora do lixo; item "keep"; /farol guardar)
  Quests.lua        diário de missões (item "quests", tooltip; avisos questFull/questReady ficam em Warnings.lua)
  Hearth.lua        Pedra de Regresso (item "hearth": lugar + recarga; aviso hearthReady em Warnings.lua; lugar dos
                    personagens em chars[...].bind, gravado pelo Core)
  Runs.lua          registro de masmorras/raides (corrida atual no item "run", resumo ao sair, 10 últimas, /farol masmorra)
  Combat.lua        registro de combate (3.35, desligado: 50 lutas lidas do medidor de dano do jogo, habilidades com
                    ícone e tooltip, quem te acertou, participantes; seção "combat" da Central; /farol combate)
  Completed.lua     missões concluídas por personagem (janela com busca, item "qdone", registro desligado até o
                    jogador ligar, total do jogo; /farol concluidas)
  Sources.lua       de onde vem o XP e o ouro (opção "sources", desligada; tooltips XP/ouro, resumo, /farol origem)
  Timeline.lua      linha do tempo (3.38, desligada: um resumo por dia até 90 dias — ouro da conta, origens, níveis,
                    masmorras; janela/seção "timeline" da Central; /farol linha)
  Where.lua         onde está o item (3.39, sempre ligado desde a 3.41.1: bolsas, banco e vestido de cada personagem anotados; busca,
                    filtros, linha opcional no tooltip do item; seção "where" da Central; /farol onde)
  Reputation.lua    reputações (3.41, desligado: todas as facções, ganho por dia até 30 dias, previsão do próximo nível,
                    aviso opcional; seção "reps" da Central; /farol reputacoes)
  Mail.lua          caixa de correio (3.42, desligado: cartas com itens ou ouro de todos os personagens, anotadas com a
                    caixa aberta, e quando expiram; aviso opcional no login; seção "mail" da Central; /farol correio)
  Recipes.lua       receitas dos personagens (3.43, desligado: receitas aprendidas de cada personagem, anotadas com a
                    janela da profissão aberta; quem sabe fazer cada item, também no Onde está o item, na Busca e no
                    tooltip opcional; seção "recipes" da Central; /farol receitas)
  Who.lua           quem jogar agora (3.63, desligado: cartão na Início e /farol quem com o personagem que tem mais
                    coisa esperando — correio vencendo, fabricar pronto, descanso, parado; só leitura)
  Records.lua       recordes pessoais (3.64, desligado: melhor dia/sessão de ouro e XP, nível e masmorra mais
                    rápidos, maior luta; cartão na Início, aviso opcional; /farol recordes; só lê os outros módulos)
  Checklist.lua     checklist da semana (3.65, desligado: tarefas de todos os personagens numa grade — feita/falta/
                    não usa; cópia só de leitura das tarefas na conta; seção "checklist" da Central; /farol checklist)
  Trades.lua        profissões da conta (3.66, desligado: as profissões de todos os personagens numa tabela, "treinar"
                    no limite do grau, até 5 metas de profissão com ritmo; seção "trades" da Central; /farol profissoes)
  Spend.lua         para onde vai o ouro (3.68, desligado: gastos por categoria pela janela do jogo aberta — consertos,
                    compras, treinamento, voos, correio, leilão, outros —, sessão/hoje/7/30 dias; uma ESTIMATIVA, dita
                    na janela, no tooltip e no chat; seção "spend" da Central; /farol gastos)
  Perf.lua          desempenho (3.88, desligado: FPS, travadas, conexão e addons desta sessão, com diagnóstico estimado; seção
                    "perf" da Central; /farol desempenho; nada medido é salvo)
  Share.lua         copiar configurações (3.67: exportar/importar barras, avisos, alarmes e opções num código de texto,
                    com prévia, Aplicar e Desfazer; leitor próprio que nunca executa nada; /farol exportar|importar)
  Sheet.lua         ficha do personagem (3.83: tudo de um personagem numa tela, dentro de Personagens na Central)
  ItemSheet.lua     ficha do item (3.84: tudo de um item numa tela, dentro de Onde está o item na Central)
  Shop.lua          lista de compras (3.62, vem com o registro de receitas: materiais dos planos de fabricar + metas de
                    farm numa lista, precisa/tem/falta de todos os personagens; seção "shop" da Central; /farol compras)
  Search.lua        Busca na Central (3.40, ligada: caixa no topo da Central, resultado em cartões que levam ao lugar;
                    /farol buscar)
  Help.lua          ajuda (3.72: /farol ajuda curta, por assunto e por comando; "Você quis dizer...?"; página Comandos da Central)
  Diag.lua          /farol diagnostico: leituras cruas do jogo, último logout e contagem de eventos; medir (3.60) (só leitura)
  News.lua          novidades (3.89: página da Central com o que mudou em cada versão, faixa na Início depois de atualizar e
                    chat curto; /farol novidades [tudo])
  Hub.lua           Central do Farol (3.27, estilo detalhado, `db.hub` desligado): barra lateral, página Início em
                    cartões, Personagens, Profissões; as janelas de sempre encaixadas (/farol central)
  Start.lua         Funções (3.36 Primeiros passos; nome novo na 3.69): página da Central com as 25 funções que vêm desligadas, Ligar/Desligar
                    pelo caminho de cada módulo, "Ligar o recomendado" com Desfazer (/farol central passos)
  MinimapButton.lua botão próprio no minimapa (sem bibliotecas) + entrada AddonCompartment do .toc (/farol minimapa)
  Bindings.xml      atalhos de teclado oficiais (só abrem janelas: Central, Busca, histórico de avisos e anotações; nenhuma tecla definida)
  Media/Farol.tga   ícone original (64×64)
  Media/Toggle*.tga  arte do interruptor da Central (3.46: trilho 64×32 e bolinha 32×32, brancas, pintadas por cor)
  Media/Round*.tga, Shadow.tga, Icons.tga  visual novo (3.53): cantos arredondados, sombra e atlas de ícones de linha
                    (gerados por assets/media/)
tests/              suíte de testes em Lua 5.1 com simulador da API do WoW
assets/             ícones, texto do CurseForge, imagens de divulgação (assets/curseforge/ + gerador), vídeo (assets/video/)
.github/            workflow de testes (ações fixadas por SHA) e Dependabot
```

### Arquitetura

- Arquivos compartilham a tabela `ns` (`local _, ns = ...`). O Core exporta `ns.T` (tradução), `ns.Print`,
  `ns.GetDB`, `ns.IsSecret`, `ns.frame`, `ns.UpdateText`, `ns.ApplyAppearance`, `ns.ApplyVisibility`,
  `ns.MakeToplevel`, `ns.LayoutQuickButtons`, `ns.SetBarWidth`, `ns.ITEM_ORDER`, `ns.ITEM_ICONS`,
  `ns.GetWatchedFaction`, `ns.GetJunk`, `ns.ReadBagSlot`/`ns.LastBag` (leitura de bolsas, usada pelo Farm), `ns.GetGoldRate`, `ns.GetXPRate`, `ns.GetSessionXP`, `ns.ReadProfessions`, `ns.GetResetTimes`, `ns.GetServerClock` (hora do servidor validada: relógio, alarmes e
  resets usam só ela, nunca `GetGameTime` direto) e `ns.FormatWhen(t, longo)` (datas de histórico: "Hoje 21:42" /
  "Ontem" / "08/11"; longo = "domingo, 08/11/2026 às 21:12"; inválido = "--").
- Cada módulo adiciona seus textos em `ns.STRINGS.pt` / `ns.STRINGS.en` e usa `T("chave")`.
- **Globais:** só nomes começando com `Farol` (janelas/botões), `FarolDB`, `FarolCharDB`, `SLASH_FAROL1`,
  `Farol_ToggleWarnHistory`, `Farol_ToggleNotes` (3.25), `Farol_ToggleHub`, `Farol_OpenSearch` (3.87), `Farol_OnAddonCompartmentClick/Enter/Leave` (citadas no `.toc`), `BINDING_*`. Nada de
  globais genéricos. O `test_globals` lê **todos** os `.lua` (lista `FILES`): arquivo novo entra nela.
- **Perfis (3.x):** no disco, os campos de cada barra (`ns.BAR_KEYS`: posição, aparência, `items`, `order`…) ficam
  em `FarolDB.profiles.account.bars[N]`; `activeBar` e `dataVersion = 3` ao lado. No código, `db.items`, `db.scale`
  etc. continuam valendo: um metatable (`Profiles.PROXY` no Core) leva essas chaves para a barra ativa. Por isso
  **nunca percorra o `db` com `pairs`/`next`** (não vê os campos da barra) e use `rawget` só de propósito. Ao carregar,
  `Profiles.Flatten` monta a visão "solta" (2.x e 3.x iguais), passa pela validação de sempre e `Profiles.Build`
  remonta o formato novo; perfis desconhecidos e chaves estranhas são descartados. Campo novo de barra: entra em
  `BAR_KEYS`. O Core está perto do limite de 200 variáveis locais do Lua: agrupe funções novas numa tabela
  (`Profiles.*`), nunca em `local` novos no topo do arquivo.
- **Várias barras (3.1):** até `Profiles.MAX_BARS` (3). Barra 1 = `FarolFrame` (sempre existe, recebe os eventos, tem
  os botões rápidos); barras 2/3 = `FarolBar2`/`FarolBar3`, criadas só quando usadas (`Profiles.Ensure`). As funções
  da barra (`Profiles.Layout`, `Appearance`, `Visibility`, `Grip`, `SavePosition`...) trabalham na **barra atual**
  (`frame`, `cells`, `grip`... + `db.*`). `Profiles.With(n, fn)` troca a atual por um momento e volta (mesmo com erro);
  `Profiles.Each(fn)` roda em todas; `UpdateText`/`ApplyAppearance`/`ApplyVisibility` já fazem isso. Todo script de
  quadro de barra passa por `Profiles.With(n, ...)` (`Profiles.Wire`). Fora disso, a atual é a escolhida no menu
  (`activeBar`, volta para 1 ao carregar). A atualização periódica roda só pela primeira barra visível
  (`Profiles.Leader`); pedidos ao servidor só se uma barra visível mostra o item (`Profiles.AnyItem`).
- **Perfis por personagem (3.2):** `FarolDB.profiles.chars[reino][nome] = { bars = {1..3} }` (só os próprios
  personagens, `ValidName`, 20 reinos × 60 nomes em ordem alfabética, `Profiles.SanitizeChars`); a escolha de cada um em
  `FarolCharDB.profile` ("account"/"char"). `Profiles.active` = as barras em uso (o metatable lê/escreve nelas);
  `Profiles.Activate()` escolhe (o nome do personagem pode só chegar no `PLAYER_ENTERING_WORLD`, que reaplica).
  Toda cópia passa por `Profiles.CleanBar`/`CopyBars` (validação + tabelas novas, nunca compartilhadas). "Copiar de..."
  guarda `Profiles.backup` (só na sessão) para `/farol perfil desfazer`. Esquecer um personagem apaga o perfil dele.
- **Botão do minimapa (3.7):** `FarolDB.minimap = { show, locked, angle 0–360 }` (validado). Clique direito chama
  `ns.SetAllBarsHidden` ("esconder todas", só na sessão: `Profiles.allHidden`, respeitado por `Profiles.Visibility`;
  `/farol` sozinho desfaz). Sem `Minimap` (outra interface) o botão simplesmente não é criado.
- **Dados salvos:** `FarolDB` (conta: configurações, `items`, `order`, `alarms`, `loot`, `warnings`, `chars` = ouro
  e nível dos **próprios** personagens por reino — `chars[reino][nome] = { gold, level, t, rest?, max?, inn?, locks?, bind? }`
  (bind = onde a Pedra de Regresso estava vinculada, texto limpo até 40 letras)
  (descanso: XP descansado, XP do nível e se estava em estalagem/cidade, gravados ao sair), nomes sem `|`/controle
  e até 48 bytes, no máximo 20 reinos × 60 personagens; nunca nomes de outros jogadores), `questRecord` (registro de
  missões, desligado), `questShowOld` (mostrar as de antes do registro, desligado), `questNames` (dicionário ID → nome
  aprendido com o jogo, máx. 5000), `notes` (bloco de notas da conta: `{ {t ≤ 40, x ≤ 500 com quebras de linha, d, m} }`,
  máx. 10, sem `|`/controle), `completed[reino][nome] = { t = total
  do jogo, tt = quando, a = { IDs concluídos, máx. 15000 }, list = { {i, n ≤ 60, l, z ≤ 40, t} } }`
  (máx. 2000 por personagem, 20 reinos × 60 nomes; só os próprios personagens; `ns.KeepLast`/`ns.KeepRecent`) e
  `FarolCharDB` (personagem: `items` = histórico de saques, `warnHistory`, `runs` = `{ list (máx. 10), cur }` corridas
  em masmorras/raides `{ n, k = "party"/"raid", t, s ≥ 60, x, g, l, r, e, d, u (só cur) }` — o `/reload` continua a
  corrida, mais de 15 min fora fecha no último momento visto; saques contados via `Runs.OnLoot` chamado pelo
  `Record` do Loot; XP pela diferença de `ns.GetSessionXP`, `goals` = metas `{ gold = cobre alvo
  (≤ 1 milhão de ouro), level = nível alvo, ls = nível ao criar, gw/lw = "alcançada" já avisada }`, `tasks` = lista de tarefas
  `{ n = nome limpo (≤ 40 letras), w = semanal?, d = time() da marca }` (máx. 10; feita = `d` depois do último reset do
  tipo, calculado com `ns.GetResetTimes`), `farm` = metas de itens `{ id, n = nome limpo (≤ 40 letras), c = alvo
  1–100000, w = "alcançada" já avisada }` (máx. 10, sem id repetido), `diag = { lz, t }` = o jogo deu 0 de ouro no último logout? (para o `/farol diagnostico`), `lastSession` = resumo da última sessão, só números, salvo em `PLAYER_LOGOUT` — que também acontece no `/reload`). O Core monta o `db` limpo em
  `ADDON_LOADED` chamando o `Sanitize` de cada módulo; chaves desconhecidas são descartadas.
- **Tooltip:** dividido em seções (`TIP.perf`, `TIP.gold`, `TIP.reset`…). Cada célula tem uma área invisível de
  mouse (`AttachHover`) que mostra só as seções do item (`TIP_SECTIONS`) e repassa arrastar/clique para a barra.
  A opção `tooltipFull` ou Shift no fundo da barra mostram tudo (`TIP_ORDER`; ver 3.80). Listas: no máximo `LIST_MAX` (5).
- **Barra:** cada informação é uma **célula** (FontString) numa grade de **colunas alinhadas à esquerda**. O número
  de colunas é o máximo que cabe em `db.barWidth` (0 = uma linha, 1 = uma coluna, N = pixels escolhidos pela alça).
  A altura segue as linhas. Botões rápidos (📝 👜 e, desde a 3.25, 📓 das anotações) via `ns.quickButtons` +
  `ns.LayoutQuickButtons()`; cada módulo tem seu `UpdateButton` (chamado por `ApplyAppearance` e `SetColorblind`).
  O das anotações (`Notes.UpdateButton`, `db.notesButton`, desligado) também é atualizado a cada mudança das notas.
- **Janelas:** todas chamam `ns.MakeToplevel(frame)` (abrem na frente; clique traz para a frente) e entram em
  `UISpecialFrames` (Esc fecha).
- **Menu de opções (3.4):** abas `Profiles.TABS` = Barra / Avisos / Ferramentas / Geral (`BuildControls` no Core, um
  conjunto de controles para a janela `FarolOptions` e outro para o painel Esc → Opções → AddOns; `RefreshOptions`
  sincroniza os dois). Itens em grupos `Profiles.GROUPS` (`ns.ITEM_GROUPS`) **na mesma ordem de `ITEM_ORDER`** (um
  teste confere; os testes de menu contam as caixinhas por posição). A aba Avisos usa `Warnings.BuildControls(página,
  prefixo)` (`FarolWarn…` no menu, `FarolPanelWarn…` no painel); não existe mais a janela `FarolWarnings`.
  `ns.OpenOptions(aba)` abre/fecha numa aba (`/farol aviso` → "warnings"; clique direito → "bar"). Item novo na barra:
  também entra num grupo. Opção que existe em duas janelas: chame `ns.RefreshOptions()` depois de mudar.
  **Menu 3.11:** aba Barra = "Editando:" barra 1/2/3 (só escolhe; a ativa em texto branco) + Mostrar/Travar,
  quadro "Aplicar pacote:" (`set.packBox`), `Profiles.PACKS` (pacotes: só ligam o que o jogador clica;
  "basic" substitui, os outros somam; `Profiles.packBackup` guarda a barra antes para "Desfazer"; `/farol pacote`),
  `Profiles.GEARS` (⚙ ao lado do item: aba "warnings" ou função que abre a janela) e a faixa `set.info`
  (`Profiles.ShowInfo`: `desc_<item>`). Perfil e "Copiar de..." ficam na aba Geral. Aba Avisos: grupos, botões
  `Warnings.SetAll(true/false)` ("Só os recomendados" = padrões de `DEFAULTS`; o som e "também em lutas" não mudam) e a
  faixa `Warnings.ShowInfo` (`warn_desc_<chave>`, um teste confere PT/EN). A ordem de criação das caixinhas não mudou
  (os testes contam por posição): itens, Mostrar, Travar, aba Geral, avisos. Coluna 2 da aba Avisos: rótulos curtos.
- **Padrão visual (3.24):** aba Geral em seções (`Profiles.Section(página, topo, altura, perigo)`: fundo leve + filete
  + título; `perigo` = fundo avermelhado, só para "Restaurar e apagar"); abas marcadas por `Profiles.MarkTab` (filete
  dourado `farolMark` + texto branco). Tooltip completo e botões rápidos ficam **só** na janela Aparência (a aba Geral
  tem o botão "Aparência..."). Ação de perigo: `Profiles.ALERT_ICON` + `ns.C.bad`, numa seção à parte, com 2º clique.
  Janelas: criar no topo, lista no meio, Desfazer no rodapé (`ns.UndoBar(frame)` + `ns.ShowUndo(frame, texto, botão)`,
  com `frame.undoText`/`frame.undo`); caixas vazias com texto-guia `ns.Placeholder(caixa, chave)` (usa `HookScript`,
  mantém os scripts da caixa; `ns.UpdatePlaceholder` ao trocar o idioma); janela vazia com a ação (Missões concluídas:
  "Ligar registro"). Rótulos de opções na fonte normal; a pequena é para dicas (exceção: a grade dos 31 itens).
- **Caixa de várias linhas (3.24.1):** um `EditBox` com `SetMultiLine(true)` fora de um ScrollFrame só aceita clique
  na altura do texto (vazio = uma linha fina) e pode ficar por baixo de um fundo com backdrop. Faça a caixa **filha**
  do fundo (fica por cima) e deixe o fundo com `EnableMouse(true)` + `OnMouseDown` → `caixa:SetFocus()` (Notes.lua).
- **Central do Farol (3.27, Hub.lua):** estilo detalhado = `db.hub` (desligado). `ns.MakeToplevel` chama
  `Hub.Watch(frame)`: as janelas listadas em `Hub.SECTIONS` (pelo nome, `FarolNotes` etc.) ganham `HookScript`
  OnShow/OnHide; com o estilo ligado, ao abrir vão para `FarolHubContent` (`SetParent`, `SetScale` para caber, arrastar
  move a Central; `frame.farolDocked`/`farolUndock` guardam o que volta) e ao fechar voltam ao `UIParent`. Janela nova
  que deve abrir na Central: entra em `SECTIONS`. Cartões da Início usam `ns.ItemText(item)` (o texto da célula da
  barra, sem o rótulo); a página atualiza 1x/s só com a Central aberta. `ns.SetLang`, `ns.SummaryNow` exportados.
  **3.28:** `db.hub` vem **ligado só em instalação nova** (sem itens salvos; aprovado pelo dono, lista
  `ON_NEW_INSTALL` do `test_defaults.lua`); quem já usa recebe desligado. Kit de estilo `Hub.Kit` (`Card`, `Line`,
  `Track`/`SetTrack`) para as próximas telas (só no estilo detalhado; o simples fica como está). Profissões: graus pelo
  limite (75/150/225/300/375), ganho da sessão em `profStart` (só memória, anotado no `PLAYER_ENTERING_WORLD`).
  Personagens: `ns.CharDetails()` (Core) = personagens do reino com descanso estimado/real e instâncias ativas.
  **3.37 (esquecer personagem):** X por linha (nunca no atual) → confirmação no cartão (`page.askBox`) com
  `Hub.ForgetParts(ns.CharForget.Info(nome))`; `ns.CharForget = { Info, Forget, Undo, Last, STALE }` (Core:
  `Profiles.ForgetOne` tira `chars`, `profiles.chars` e `Completed.Take`, guarda as tabelas em `Profiles.forgotten`
  só na sessão; `UndoForget` devolve se a vaga estiver vazia; "esquecer todos" zera o Desfazer). Sem visita há
  `STALE` (90 dias) = marca "há N meses" + sugestão; **nunca apagar sozinho** (o jogo não diz quem foi excluído).
  **3.34:** Início refeita: `HomeCard`/`SetHome(card, entries, sub)` (entrada `{rótulo, valor}` = linha, `{bar = 0..1,
  color}` = barra fina via `Kit.Bar(card, "homeN")`, `name = true` = valor com a largura dele e o nome com o resto);
  cartões `cards[1..6]` = Metas, Agora, Missões, Tarefas e resets, Equipamento e bolsas, Avisos e lembretes.
  Leituras só por funções dos módulos: `Tasks.SplitCounts`, `Alarm.Next` (hora, "em ...", nome, minutos),
  `Runs.Current`, `Quests.Value` (só com `warnings.questValue` ligado), `Goals.*Status`, `Farm.Statuses`; números
  passam por `Finite`. Cartão de 248 px: valor comprido vai na linha de baixo, nunca ao lado do rótulo.
  **3.29:** janela encaixada com `frame.farolDetail(on)` (+ `frame.farolDetailSize` opcional) ganha o visual em
  cartões só dentro da Central: `Dock` chama `Skin` (fundo/borda transparentes, esconde `farolBacking` e o título),
  aplica o tamanho e chama `farolDetail(true)`; `Release` desfaz e chama `farolDetail(false)` (que volta ao layout
  simples: `SimpleLayout` em Tasks/Keep). Painéis com `Hub.Kit.Panel(frame, chave, x, y, w, h)` (fundo + borda +
  título + subtítulo, em `frame.farolPanels`), `Kit.ShowPanels`, `Kit.Bar`/`SetBar`. O medalhão usa o caminho da
  textura (`Interface\\AddOns\\Farol\\Media\\Farol`), nunca `ns.ICON` (é um código `|T…|t` de chat).
  **3.30:** Metas (`Farm.DetailRows`/`SimpleRows` para os cartões de farm; ícone por `ns.ItemIcon`, do Keep),
  Missões concluídas e Masmorras (a corrida atual se atualiza pelo `Runs.Update` enquanto a janela está encaixada).
  Textos e números dos cartões: `Kit.Text(frame, chave, fonte, x, y, w, alinhamento)` e `Kit.Stat(...)` (rótulo pequeno +
  número grande), guardados em `frame.farolPanels["text:" .. chave]` e escondidos junto com os painéis;
  `Kit.SetBar(..., r, g, b)` aceita a cor. Testes de janela no estilo simples fazem login com `hub = false`.
  **3.31:** Saques (com a Central a lista tem altura fixa: `DETAIL_ROWS`, e a alça própria da janela some), Alarmes
  (`Alarm.Live` atualiza o "toca em" pelo relógio do módulo) e Histórico de avisos (`HistoryDetail`, dias por
  `date("%Y%m%d")`). Tamanho da Central: `db.hubScale` 0,7–1,3 (validado no Core), alça `FarolHubResize`
  (`Hub.StartResize`/`StopResize`, `GetCursorPosition` em `pcall`; mantém o canto de cima à esquerda), duplo clique
  = 1, `/farol central tamanho N`. Ícone (3.31.1): `frame.medal` quadrado 28×28 no canto de cima à esquerda; ícone e
  título presos ao centro vertical de `frame.topBack` (mesma linha); sem anel/recorte (o anel do minimapa saía torto no jogo: não voltar a ele); fundo opaco `frame.backing`. `FormatWhen` passa por `pcall` (`Profiles.FormatWhenRaw`).
- **Configurações na Central (3.32):** dentro da Central o `FarolOptions` mostra um **3º conjunto de controles**
  (`window.detailControls`, `BuildControls(window, -6)` feito na 1ª vez, `set.detail = true`; avisos com o prefixo
  `FarolHubWarn`), arrumado em cartões por `Profiles.DetailLayout(set)` (chamado no fim do `RefreshOptions`) e
  `Warnings.DetailSet(set)`; o conjunto de sempre (`window.controls`) só é escondido. `window.farolDetail(on)` troca um
  pelo outro; `ns.OpenOptions` usa o da Central quando a janela está encaixada. `Profiles.Section` guarda
  `farolBox`/`farolLine` para a Central esconder. Testes de menu no estilo simples fazem login com `hub = false`.
- **Janelinhas no visual da Central (3.33):** com `db.hub` ligado, a de avisos (`Render` → `StylePopup`/`Mark` em
  Warnings.lua) e a de alarme (`UpdatePopup` em Alarm.lua) usam `Hub.Kit.Popup(frame, on, w, h, brilho)` (moldura +
  faixa de cima com o ícone), a faixa do nível (`KIND_LEVEL` → `ns.C.bad/warn`, o resto dourado; `Kit.ColorOf` lê a cor
  da paleta) e o ícone do tipo (`KIND_ICON`); o texto vira título + detalhe (`TitleAndDetail`: corta no primeiro ": "
  ou " — "). Desligado, tudo volta ao lugar de sempre a cada `Render`. Testes das janelinhas no estilo simples usam
  `NoHub(saved)` no login.
- **Texto nunca cortado (3.31.2):** `tests/test_textfit.lua` (com `tests/layout_check.lua`) mede todas as janelas e
  páginas da Central como o jogo — larguras de letra medidas em prints do WoW Forever, fonte normal +15% de folga — e
  falha se um texto da interface for cortado (largura fixa sem quebra), sair do quadro (`Kit.Panel`), do cartão
  (`Kit.Card`) ou da janela, não couber no botão ou se sobrepuser a outro. Roda em PT e EN, com dados cheios e com
  tudo vazio. Tela/estado novo: acrescente o cenário lá. Nomes digitados pelo jogador podem terminar em "..." (lista
  `LONG`). Regras: rótulo + valor numa linha = `FitPair` (Hub; o rótulo fica só com a largura dele); texto de largura
  fixa = `SetWordWrap(false)` só para nomes do jogador; frase-guia de caixa (`ns.Placeholder`) presa às duas bordas
  da caixa. Aumentar a Central (alça ◢) aumenta o texto junto: não resolve corte, o layout é que tem de caber.
  **3.34.1:** o checker também confere a **borda de baixo** (texto/botão que começa num quadro termina 3 px acima do
  fim dele; área de clique sem texto pode ir até a borda), o fundo da janela e os quadros das **páginas** dentro da
  janela (as abas da Configurações), que antes ficavam de fora — foi assim que o botão "Masmorras" passou.
- **Caber na tela (3.34.1):** a área útil (`UIParent`) depende da resolução e da escala da interface (até ~835 x 668
  numa tela 5:4 com a escala no máximo). `ns.ScreenFit(frame, escala)` (Core) devolve a escala que cabe (só diminui,
  mínimo 0,4; leitura inválida/erro = a pedida); `ns.MakeToplevel` aplica no `OnShow` (antes do `Hub.Watch`; janela
  com `farolOwnScale` cuida da sua) e a Central usa no `ApplyScale` (o `db.hubScale` salvo não muda). O teste
  `Screens` do `test_textfit` abre todas as janelas e a Central (70%/130%) em 5 tamanhos de tela: janela nova entra
  na lista `WINDOWS`. Mais um 1º acesso: com a Central ligada, a 1ª abertura da sessão (`Hub.openedThisSession`)
  é pela Início, inclusive pelo clique direito na barra; testes do menu de sempre fazem login com `hub = false`.
- **Primeiros passos (3.36, Start.lua):** página própria da Central (`SECTIONS[2]`, `key = "start"`; `Hub` chama
  `ns.Start.Build/Refresh`). `Start.GROUPS` = 4 cartões de funções `{ id, icon, get, set }`; `set` usa **só** o
  caminho do módulo (`Combat.SetEnabled`, `Completed.SetRecording`, `Keep.SetOption`, `Warnings.SetEnabled`,
  `Sources.SetEnabled`, `ns.SetItemVisible`, `ns.SetSummary`, `ns.SetColorblind`, exportados na 3.36) e depois
  `ns.RefreshOptions` (menu sincronizado); tudo em `pcall`. `Start.RECOMMENDED` só liga (aprovado pelo dono);
  `Start.Undo` (só na sessão) volta só o que ele ligou. Abrir sozinha: `FarolDB.startPending` (boolean validado),
  `true` só em instalação nova (sem itens salvos); `Hub.Open` troca "home" por "start" na 1ª abertura da sessão e
  `Start.TakePending` grava `false`. Quem atualiza nunca a vê abrir sozinha. Testes que fazem login "novo" com
  `hub = true` e esperam a Início passam `startPending = false`. Função nova desligada: ver 3.79 (`FEATURES` + um assunto).
- **Fechar a Central (3.31.2):** o jogo dispara o `OnHide` das janelas de dentro quando a Central some (elas continuam
  `IsShown()`); o `Hub.Watch` fecha a janela junto (`Release(self, true)`), senão ela se soltava e ficava aberta sozinha.
  O simulador faz o mesmo (filhos primeiro). Dentro da Central o X de cada janela (`frame.farolClose`) fica escondido.
- **Topo limpo e menu recolhível (3.44, revisão de design com o dono):** o topo da Central tem só ícone, busca, título
  e X (nada de idioma/versão/"Estilo simples" lá: idioma = cartão Idioma, estilo = caixinha `set.hub` em Configurações ›
  Geral; dentro da Central desmarcar pede 2º clique em 5 s, `Profiles.HubCheck`/`HubAsking`, rótulo `opt_hub_ask`).
  Rodapé = linha de status (`hub.version` + `hub.foot`); "Resumo agora" = cartão Atalhos (`set.summaryNow`, criado no
  `DetailLayout`). Botão `FarolHubCollapse` (seta, embaixo da lateral) → `Hub.SetCollapsed` grava `db.hubCollapsed`
  (boolean, desligado) e `Hub.ApplySide`: lateral `SIDE_C` (52 px, só ícones; tooltip com o nome), Central 154 px mais
  estreita (canto de cima à esquerda fixo), **área dos dados igual** (opção A do dono: páginas não mudam; dados maiores
  = alça ◢). O `test_textfit` mede as seções também recolhidas. Próximos passos aprovados: grupos na lateral com funções
  desligadas **apagadas** (3.45) e botões de ligar/desligar mais claros, vermelho só para perigo (3.46).
- **Lateral em grupos (3.45):** `Hub.NAV_GROUPS` (ordem na tela; `SECTIONS` não mudou de ordem porque Busca e testes
  contam com ela) com títulos `hub_grp_*` (`frame.groupHeads`: texto + filete; recolhida = só o filete) e
  `Hub.PINNED = "settings"` no pé (`frame.pinLine`), acima do botão de recolher. Passo 22 px (21 desde a 3.66), botão 21 (20), título 15
  (`NAV_ROW`/`NAV_H`/`NAV_HEAD`). `Hub.OFF_OPTION` (seção → opção: timeline, questRecord, repLog, mailLog, recipeLog,
  combatLog) + `Hub.IsOff`: desligada = ícone sem cor + texto apagado + `b.tag` "off" + tooltip `hub_off_tip`; nunca a
  seção aberta; `b.farolOff` para os testes. `Hub.UpdateNav` no Refresh e 1x/s com a Central aberta. Nome/nível do
  personagem no rodapé (`hub.who`/`whoInfo` antes de `hub.version`). Seção nova com interruptor: entra num grupo e em
  `OFF_OPTION`.
- **Botões da Central (3.46):** `Hub.Kit.Toggle(pai, nome, onClick)` = interruptor (arte própria `Media/ToggleTrack.tga`
  e `ToggleKnob.tga`, brancas, pintadas com `SetVertexColor`; `:SetOn(bool)`, `farolOn`, `state` "On"/"Off",
  `farolTip` no tooltip; o clique só chama `onClick(novo)` e quem chama grava pelo caminho do módulo e chama `SetOn`).
  `Kit.Skin(botão, "normal"|"primary"|"danger"|nil)` =
  pele reversível de um `UIPanelButtonTemplate` (alfa 0 nas partes do jogo, só tabelas; `farolSkin`); "danger" (⚠,
  vermelho) **só para apagar**. Só dentro da Central (`farolInHub`): fora dela, os botões do jogo. As caixinhas das
  Configurações **não mudam** (decisão do dono). Seção com registro: "Registro" e "Limpar" ficam no cabeçalho
  (3.47) e o "Ligar" da tela desligada vira "primary".
- **Cabeçalho das seções (3.47, aprovado pelo dono):** `FarolHubHead` (`Hub.BuildHead`/`Hub.UpdateHead`, no Refresh e
  1x/s) acima da área dos dados em **toda** seção: ícone + `hub_<seção>` + estado (`Hub.HEAD_STATE[seção]`, textos
  `hub_st_*` com plural `_1`; só leituras dos módulos, em `pcall`). Seções de `OFF_OPTION`: interruptor "Registro"
  (`Hub.HEAD_SET` = caminho do módulo; Missões concluídas = `Completed.SetRecording`, a caixinha some na Central) e, em
  `Hub.HEAD_CLEAR`, o botão "danger" que chama o `OnClick` do `frame.clear` da janela (mesmo 2º clique; o texto é
  espelhado). Dentro da Central as janelas escondem o `toggle`/`clear` delas; desligada, o "Ligar" (primary) fica no
  corpo. `HEIGHT` 682 (`HEAD_H` 42); `CONTENT_H` = área dos dados, igual à de antes. Seção nova: entra em `HEAD_STATE`.
- **Configurações amigáveis (3.48, aprovado pelo dono):** só no conjunto da Central (`set.detail`, `Profiles.DetailLayout`):
  abas com ícone (`Profiles.TAB_ICONS`, `tab_bar_hub`) e `tab.farolTabSkin` → `Profiles.MarkTab` usa `Kit.Skin` (aberta
  "primary", outras "normal"; `tabLine` some); barras 1/2/3 com pele (ativa "primary"; desligada = texto apagado, a
  palavra não cabe no botão: o `OnEnter` mostra `bar_off_info`); "Começo rápido" com `set.packDesc[i]` (`pk_short_*`);
  `opt_card_on` "N de M ligados" (sem "ligados" se não couber ao lado do título, medido com `GetStringWidth` antes da
  cor; dourado quando todos); rodapé de 2 linhas (`opt_count_hub` + `Kit.Bar` "count", `packUndo`, Aparência/Ordem;
  embaixo `set.info` com `opt_info_hub`); `gear.word` "configurar" só quando cabe. Botões das abas Geral/
  Avisos com pele "normal", idioma escolhido "primary", `set.forget` "danger" (sem o ícone no texto). O menu de sempre
  e o painel do jogo não mudam (os testes contam controles por posição).
- **Aba Avisos amigável (3.49, aprovado pelo dono):** só no `DetailSet` (Warnings.lua, conjunto da Central): cartão
  "Escolha rápida" (`warn_quick`; `set.hubText.rec`/`off` = `warn_rec_desc` com o nº de `DEFAULTS` ligados em
  `TOGGLE_KEYS`, `warn_off_desc`; `topHint` some), `warn_card_on` em cada cartão (dourado quando todos), limites com
  `warn_limit_hub`/`warn_crit_hub`, "também em lutas" na linha da pausa (`warn_anywhere_hub`, x 642) + `hubText.breaknote`,
  `warn_remind_hub`, `warn_questReady_hub`, rodapé `hubText.count` ("N de 17": `TOGGLE_KEYS` + `questValue`) + `Kit.Bar`
  "wcount" e `set.info` com `warn_hint_hub`. Textos novos só com `_hub` (o menu de sempre tem rótulos curtos).
- **Aba Geral por assunto (3.77, aprovado pelo dono; MySettings.lua, `ns.MySet`):** só no conjunto da Central.
  `Profiles.DetailGeneral` (Core) cria o que só existe ali (`hubAllNav`, `summaryNow`, `pflAccount`/`pflChar`), põe textos e
  pele e chama `MySet.Layout`, que coloca os controles. `MySet.GROUPS` = 5 assuntos (`FarolMySetGroup1..5`) com as linhas;
  opção nova da aba Geral entra num assunto (o `tests/test_mysettings.lua` confere que nenhuma falta), ganha
  `gen_desc_<linha>` em PT/EN (frase sempre visível) e, para a Busca, uma entrada em `GENERAL_OPTS`. `MySet.group` só na
  sessão; `MySet.Focus(linha)` = destino da Busca. **Sem aba Ferramentas na Central** (`SelectTab` troca "tools" por
  "general"); o menu das janelas soltas continua com as 4 abas. Os cartões e as linhas de ferramenta da 3.50/3.51 saíram.
- **Farol mais leve (3.52):** OnUpdate de módulo só com trabalho marcado: `ns.Wake(quadro, fn)` liga, `ns.Sleep(quadro)`
  desliga, `ns.Ticking()` conta (diagnóstico). Mail/Recipes/Reputation/Where/Search acordam no evento que marca a
  leitura e dormem depois; `Combat.SyncEvents()` registra os eventos da luta só com `combatLog`; `Timeline.SyncTick()`
  só com a linha do tempo ligada; Runs só durante uma corrida. Sempre ligados: barra, alarmes, avisos (Hub só aberto,
  minimapa só arrastando). O `/farol diagnostico` mostra a memória (`UpdateAddOnMemoryUsage` + `GetAddOnMemoryUsage`/
  `C_AddOns.GetAddOnMemoryUsage`, em `pcall`, validada). Módulo novo com relógio: use `ns.Wake`/`ns.Sleep`
  (`tests/test_light.lua` confere que tudo dorme após o login).
- **Visual novo (3.53; "prévia" saiu do nome na 3.55, aprovado pelo dono):** `db.hubNew` (desligado, regra 8) + `db.hubW`/`hubH` (tamanho da
  Central no visual novo; validados 500–2400 × 500–1600). Interruptor só no cabeçalho da Início (`FarolHubHeadLook`,
  rótulo `hub_look`; com ele ligado, `FarolHubTextSmaller`/`FarolHubTextBigger` + "Letra N%" = `db.hubScale`; em janela
  estreita somem o rótulo e depois o "Letra N%", que continuam no tooltip) e `/farol central visual on|off`.
  `Hub.SetLook` → `Hub.ApplyLook` (moldura/sombra/cabeçalho, criados só na 1ª vez que liga) + `Hub.ApplySide` →
  `Hub.ApplySize` (tamanho da janela, faixas, área dos dados, páginas; refaz a Início e o cabeçalho). Visual de sempre =
  geometria de antes, igualzinha. Visual novo: a alça muda `hubW/hubH` (`Hub.SetSize`, limites `Hub.MinWidth()` = lateral
  + 2 cartões de 248 + 10, máx. 1800 × 1200; a altura nunca fica menor que `Hub.HomeNeed(colunas)` + 144); a Início
  (`LayoutHome`, `Hub.HomeCols`: 4 colunas com ≥ 1022 px de dados, 3 com ≥ 764, senão 2; a última linha estica; a sessão
  em 2 linhas com 2 colunas); recolher mantém a janela e alarga os cartões; as outras páginas/janelas encaixadas ainda
  no visual de sempre, com zoom `Hub.Zoom` (0,6–1,4). Kit: `Kit.Round(frame, camada, arquivo, canto, fora, sub)` (9
  partes de `Media/Round|RoundEdge|Shadow.tga`, `:Color`/`:Shown`), `Kit.Icon(tex, chave)` (atlas `Media/Icons.tga`
  8 × 4, `Hub.ICON_CELLS`), `Kit.Look(cartão, on, ícone)` (faixa de título; desligado devolve o cartão ao de antes),
  cores `Kit.NEW`. Arte gerada por `node assets/media/make_icons.js && python3 assets/media/make_media.py` (ícones SVG
  próprios → TGA sem compressão; `test_toc` confere).
- **Visual novo em todas as telas (3.54, aprovado pelo dono):** `db.hubNew` vem **ligado só em instalação nova** (lista
  `ON_NEW_INSTALL` do `test_defaults.lua`; quem atualiza recebe desligado). As peças do Kit mudam juntas: `Kit.Panel`
  (só em janela encaixada, `frame.farolDocked`; as janelinhas de aviso/alarme ficam iguais) desenha fundo/borda com
  `Kit.RoundAt(frame, camada, arquivo, canto).Place(x, y, w, h)`; as peças arredondadas entram em `p.parts` (3.54.1: os
  módulos mostram/escondem painéis percorrendo `p.parts`) e o visual vai só pela **transparência** (`SetAlpha`: lisas
  0 / arredondadas 1 no visual novo, o contrário no de sempre) — nunca esconder uma peça para trocar o visual; `Kit.SetBar`/`SetTrack` trocam a cor do trilho; `Kit.Card` entra em `Kit.cards` e ganha
  `Kit.Look`; `Kit.Skin` usa cantos arredondados (`NEW_SKIN`: principal dourado com texto escuro) e registra em
  `Kit.skinned`. `Kit.SkinTree(quadro, on)` (no `Dock`, no `Release` com off, 1x/s com a Central aberta e no
  `ApplyLook`) veste o que é do jogo: botão com `Left/Middle/Right` (`UIPanelButtonTemplate`) → `Kit.Skin "normal"`
  (`farolAutoSkin`), `CheckButton` → interruptor (`Kit.CheckLook`: troca só a aparência; `SetChecked` da instância
  repinta, `OnClick` por `HookScript`, desativada = alfa 0,4), caixa `InputBoxTemplate` → `Kit.BoxLook` (borda dourada
  com o foco, sem esconder a caixa). `Kit.Round(…, out)` aceita `{esq, cima, dir, baixo}`. As outras telas ainda
  crescem com zoom (`Hub.Zoom`); a Início é a única que se reorganiza. Simulador: `GetChildren`, `GetObjectType`,
  `SetAlpha`, `IsEnabled` e `Left/Middle/Right` nos modelos de botão/caixa. Testes do visual de sempre que fazem login
  "novo" passam `hubNew = false`.
- **Sem zoom no visual novo (3.56, aprovado pelo dono):** com `db.hubNew`, as telas da Central não crescem mais com
  `Hub.Zoom`: a letra fica no `db.hubScale` e o espaço extra mostra mais. `Hub.DetailArea(frame)` devolve (W, H, escala)
  da janela encaixada (escala = min(1, área/tamanho de sempre), só diminui; W/H = o tamanho de sempre ou a área inteira;
  `frame.farolFixedSize` = só o tamanho de sempre, usado pelas Configurações); `Dock` grava `frame.farolArea = {w, h, sc}`
  (o `Release` apaga) e o `FitScale` usa a escala dele; `Hub.Reflow(frame)` (chamado pelo `ApplySize`) refaz o tamanho e
  chama `farolDetail(true)`. Nos módulos, `Kit.Area(frame, w, h)` = max(tamanho de sempre, área) (NaN = o de sempre):
  listas mostram mais linhas (`MAX_ROWS` = 40 criadas, `fit` pela altura), cartões alargam ou vão para mais colunas
  (Guardados, Metas de farm), caixas de texto alargam (Anotações). Personagens/Profissões: `LayoutChars`/`LayoutProfs`
  (≥ 1040 px: instâncias e descanso lado a lado; profissões em 2 colunas). Configurações, Primeiros passos e Busca
  ficam no tamanho de sempre, centralizadas. Visual de sempre e estilo simples: iguais. O checker do `test_textfit`
  ignora `SetScale`: ele mede as telas em 1000×682, 1300×900 e 1800×1200 (e recolhida em 1800).
- **Central moderna terminada (3.57, aprovado pelo dono):** Configurações, Primeiros passos e Busca também usam a área
  inteira (o `farolFixedSize` das Configurações saiu). Configurações: `Profiles.DetailLayout` lê `W, H` por
  `Kit.Area(janela, 770, 560)` e guarda `set.wideW`/`wideH`/`footY` (rodapé em `-(H - 108)`; também em `set.warnings`);
  grupos de itens por `Profiles.BarGrid(W, footY)` (3 a 6 colunas, a maior que não passa do rodapé; altura da linha
  = maior cartão: ≤ 5 itens 140, senão 206); Avisos movem cartões inteiros com um deslocamento
  (`ox, oy`) sobre os lugares de sempre: ≥ 1152 px = 3ª coluna, ≥ 1534 px = 4 colunas. "N de M ligados" ao lado do
  título só cabe se `(título + sub) * 1,15 + 8 ≤ largura - 24`. Primeiros passos: `Start.Layout(p, w)` (≥ 1548 = 4
  cartões lado a lado). Busca: `Search.Layout(p, w, h, grow)` (≥ 1159 = 3 colunas; `grow` só na Central moderna:
  até `MAX_SHOW` 10 linhas por cartão pela altura; `Search.Run(texto, n)`, o chat continua com 5). Tarefas: com
  `W ≥ 1152` o lembrete vira a 3ª coluna (`frame.farolThree`). `Kit.Look` só mexe em linhas com `left`/`right`. No
  tamanho de sempre (770) tudo fica igual; Central clássica e janelas soltas não mudam.
- **Do que preciso para fabricar (3.58, aprovado pelo dono):** materiais das receitas, quanto tem em todos os
  personagens, "Quero fazer N" no Início e metas de farm para o que falta; vem com `recipeLog` (sem opção nova).
  Detalhes na seção das Receitas acima.
- **Farol mais leve 2 (3.59, aprovado pelo dono):** medido no simulador (`tests/test_lighter.lua`, com teto de lixo
  por minuto). Barra: `UPDATE_INTERVAL` 1 s (era 0,5); `Profiles.Layout` guarda em `frame.farolLayout` o texto/largura
  de cada célula e a assinatura da grade (`geo` = itens, colunas, larguras, altura da linha): grade igual = só
  `SetText` nas células que mudaram; `Profiles.Appearance` apaga a memória (fonte nova). Lixo: `Profiles.CachedJunk`
  (= `ns.GetJunk`) relê só com `BAG_UPDATE`/`BAG_UPDATE_DELAYED`/`GET_ITEM_INFO_RECEIVED`/`PLAYER_ENTERING_WORLD`
  (quadro `Profiles.junkWatch`), item pendente, `Keep.Signature()` diferente ou 30 s. Testes que mudam
  `H.bagItems`/preços disparam `BAG_UPDATE` (como o jogo). Central: `Kit.SkinTree(raiz, on, prof, maxProf)` pula
  quadro sem filhos (`GetNumChildren`), não veste de novo o que já está vestido (interruptor só repinta se mudou
  ativo/desativado: `farolTog.farolEnabled`); 1x/s só 2 níveis, tudo a cada 10 s. `Hub.UpdateNav(frame, force)` e
  `SetHome` (`card.farolHomeSig`) comparam uma assinatura antes de redesenhar. O "memória viva" do simulador não vale
  para o jogo (os quadros do simulador são tabelas Lua; no jogo ficam no C).
- **Início mais leve (3.60.1, medido no jogo com o `/farol diagnostico medir`: 16–81 MB/min com a Início aberta):**
  `Recipes.PlanStatuses` (cartão "Fabricar" da Início, pedido 1x/s) guarda o resultado (`planCache`, lista
  compartilhada: só ler) e só refaz com `Recipes.Touch()` — chamado por `Where.Touch`/`Mail.Touch` em toda escrita
  (bolsas, banco, caixa lida, esquecer/devolver personagem) e por `SetPlan`/`Scan`/`Clear` —, quando muda
  `recipeLog`/`mailLog` ou a cada 60 s (`PLAN_TTL`: cartas que expiram). `Where.Holdings(id, memo)` e
  `Recipes.Need(id, n, memo)`: o `memo` guarda a lista de personagens e o correio de cada um durante um recálculo;
  personagem sem o item não cria tabela. Escrita nova em `whereChars`/`mailChars`/`recipeMats`/`craftPlans`: chame o
  `Touch`. `tests/test_lighter.lua` tem o teto da Início com 12 personagens, 40 cartas e 10 planos (< 5 MB/min).
- **Diário guardado e medição com culpados (3.60.2; no jogo a 3.60.1 ainda deu 21,8 MB/min):** `Quests.Read` guarda a
  leitura (tabela compartilhada: só ler) até `QUEST_LOG_UPDATE`/`QUEST_ACCEPTED`/`QUEST_REMOVED`/`QUEST_TURNED_IN`/
  `UNIT_QUEST_LOG_CHANGED`/`QUEST_WATCH_UPDATE`/`PLAYER_LEVEL_UP`/`PLAYER_ENTERING_WORLD` (`Quests.Touch`) ou 30 s
  (`READ_TTL`). O simulador dispara `QUEST_LOG_UPDATE` sozinho quando `H.quests` ou as funções do diário mudam
  (`H:questSync()`, chamado no `update`/`event`/`slash`; teste que muda o diário e lê sem passar por eles chama
  `H:questSync()`). Medir: `Diag.ProfileStart/Stop` embrulham as funções de `ns` e dos módulos de `Diag.MODULES`
  (`rawset`, só durante os 60 s; o invólucro anota `collectgarbage("count")` só da parte dela, com pilha `depth`/
  `childKB`, zerada a cada segundo por `Diag.ProfileReset`) e devolvem as originais no fim ou no "parar"; linha
  `dg_m_top` com as 5 maiores e `dg_m_awake` com os nomes de `ns.TickingNames()` (`ns.Wake(quadro, fn, nome)`). O
  relógio da medição não conta em "módulos trabalhando". Módulo novo: entra em `Diag.MODULES`; `ns.Wake` com nome.
- **Receitas e Reputações guardadas (3.60.3; no jogo a 3.60.2 deu 14,4 MB/min, culpados `Recipes.List` 26x e
  `Reputation.Stats` 390x):** o cabeçalho (`Hub.HEAD_STATE`) pedia as listas inteiras 1x/s. `Recipes.List(filtro, "")`
  guarda o resultado (tabela compartilhada: só ler; busca com texto nunca) até `Recipes.Touch` (leitura, plano,
  `Take`/`Put`/`KeepOnly`, `Clear`), outra tabela `recipeChars`, outro personagem ou `LIST_TTL` 60 s.
  `Reputation.List(filtro)` guarda até `Reputation.Touch` (`Sample`/`Clear`), outra tabela de dias, outro dia ou 30 s;
  `Reputation.Count()` = nº de facções (o cabeçalho usa ele). `Hub.UpdateHead(frame, tick)`: no relógio de 1 s o
  estado só é recontado a cada `HEAD_EVERY` (5) s; trocar de seção/Refresh reconta na hora. Escrita nova em
  `recipeChars` ou nos dias de reputação: chame o `Touch`.
- **Sua semana (3.61, aprovado pelo dono):** `db.weekCard` (desligado; ligar por `Timeline.SetWeek(true)` liga também a
  `timeline`). `Timeline.Week()` = conta dos últimos 7 dias (`Window(14)`: os 7 primeiros são a semana anterior) com
  `gold` (soma de `Net`), `prev`, `played`/`prevPlayed`, `x`, `u`, `n`, `r`, `p`, `best = {t, net}` e `rep = {name, gain}`
  (`Reputation.List("week")[1]`, só com `repLog`; o nome vem do jogo e não é salvo). Guardado (tabela compartilhada: só
  ler) até mudar a tabela/nº de dias, o dia ou os números do último dia (`DaySig`), ou 30 s; `Timeline.WeekTouch()`.
  `Timeline.WeekRows()` = linhas `{rótulo, valor}` usadas pelo cartão e pelo chat (`/farol semana`, `WeekCommand`).
  Central: `page.week` (`HomeCard`, clique abre a Linha do tempo), `Hub.WeekOn()`/`Hub.HomeCount()` (7 ou 6; usado no
  `HomeNeed`); moderna = 7º cartão da grade; clássica = divide a faixa de baixo com Personagens (altura 110,
  `farolRows = 4`). `SetHome` corta nomes compridos com `Search.Fit`. Primeiros passos: id `week` no cartão "Avisos e
  resumos". `tests/test_week.lua`.
- **Lista de compras (3.62, aprovado pelo dono, Shop.lua):** vem com `recipeLog` (sem opção nova, nada novo gravado).
  `Shop.List()` junta `craftPlans` × `recipeMats` (soma o mesmo material) com `FarolCharDB.farm` (meta do mesmo item =
  o maior número, nunca soma) → `{ items = { {id, name, need, have, lack, r, plans, farm, crafters} }, plans, farms,
  unknown (planos sem materiais anotados), lack }`, o que falta primeiro. Quanto tem/onde = `Where.Holdings`/`Where.Parts`;
  quem sabe fazer = `Recipes.Crafters` (só do que falta). Guardado (tabela compartilhada: só ler) até `Shop.Touch()`
  (chamado pelo `Recipes.Touch`), outra assinatura de planos/metas, outra opção ou 60 s (`Shop.clock` nos testes).
  Janela `FarolShop` (linhas `FarolShopRow1..40`, clique = `Where.Open(nome)`, `FarolShopFarm` = `Shop.MakeFarm` →
  `Farm.Set` só no clique), seção `shop` no grupo Personagens (`OFF_OPTION` = recipeLog), linha "Lista de compras" no
  cartão Metas da Início, `/farol compras [lista|metas]`. Nunca compra/vende/move nem mostra preço. Arquivo novo:
  entra nos 4 `.toc`, no `ADDON_FILES` do simulador, no `FILES` do `test_globals`, nas listas do `test_hardening`,
  `test_forever_real`, `test_toc`, `test_defaults`, `test_a11y`, `test_chat`, no `Diag.MODULES` e no `git add` (o
  `tests/security.lua` confere o `.toc` contra os arquivos versionados). `tests/test_shop.lua`.
- **Quem jogar agora (3.63, aprovado pelo dono, Who.lua):** `db.whoCard` (desligado; `Who.SetEnabled`). `Who.List()` =
  os **outros** personagens do reino com algo esperando `{ name, level, score, reasons = { {s, text} } }` (maior
  pontuação primeiro; `.known` = quantos anotados): correio com itens/ouro vencendo (`Mail.Letters("all")`, só com
  `mailLog`; < 3 dias 50, < 7 dias 20), plano com todos os materiais (`Recipes.ReadyPlans()` = planos com `missing == 0`
  + quem sabe a receita, só com `recipeLog`; 30), descanso cheio 25 / ≥ 100% 15 (`ns.CharDetails`, estimado) e parado
  há ≥ 14 dias 5. Guardado (tabela compartilhada: só ler) até `Who.Touch()` (chamado pelo `Recipes.Touch`, que o
  correio e o Onde está o item já chamam), outro estado dos registros ou 30 s (`Who.clock` nos testes). `Who.Rows(n)` =
  nome + nível (`name = true`) e o motivo principal embaixo (`small`, `fit` = `Search.Fit`, "+N"). Tarefas não entram
  (ficam no `FarolCharDB` de cada um). Central: `page.who` (`HomeCard`, clique = Personagens), `Hub.WhoOn()`,
  `Hub.HomeCount()` = 6 + semana + quem; moderna = mais um cartão na grade; clássica = faixa de baixo dividida com
  Personagens; com os dois extras a faixa fica só com eles (`page.chars` escondido; `page.farolStrip`). `SetHome`
  ganhou `wrap = true` (valor comprido vai para a linha de baixo; usado pelas linhas da semana). Primeiros passos: id
  `who` no cartão "Barra e Início" (5 linhas: a dica "mais itens em Configurações" virou o subtítulo).
  `/farol quem [ligar|desligar]`. `tests/test_who.lua`.
- **Recordes pessoais (3.64, aprovado pelo dono, Records.lua):** `db.recordLog` (desligado; a opção **não** pode se
  chamar `records`, que é a tabela salva) + `db.recordWarn` (aviso "Novo recorde" por `Warnings.Notice(texto, "record")`,
  desligado). `FarolDB.records = { [chave] = { v, t, p? = sessão (`ns.SessionClock`), d? = dia AAAAMMDD, c? = o seu
  personagem, n? = masmorra, l? = nível } }` (só as 10 chaves de `Records.KINDS`; `low` = menor é melhor) +
  `FarolDB.recordRuns = { {n, s ≥ 60, t, c?} }` (a mais rápida de cada masmorra, máx. 60) + `FarolCharDB.recLevel =
  { l, p = segundos jogados no nível, f = viu o nível inteiro }`. Fontes: `Timeline.Sample` → `Records.OnDay(dia)`,
  `Runs` (Finish) → `OnRun(corrida)`, `Combat.Collect` → `OnFight(luta)` (`d` = o seu dano; dps só com `s ≥ 10`),
  `PLAYER_MONEY`/`PLAYER_XP_UPDATE` → `OnSession` (`ns.GetSessionMoney`/`ns.GetSessionXP`), `PLAYER_LEVEL_UP` →
  `OnLevel` (tempo somado a cada `PLAYER_XP_UPDATE` e no `PLAYER_LOGOUT`; < 60 s ou nível pulado não vale). `Offer`:
  bater o recorde de outro dia/sessão avisa; no mesmo só atualiza; o primeiro de cada tipo nunca avisa. `Records.Seed()`
  (ao ligar e no 1º `PLAYER_ENTERING_WORLD`) começa pelo que está salvo, sem aviso. Central: `page.records`
  (`HomeCard` sem seção: mouse = `Records.Tooltip`, clique = `Records.PrintList`), `Hub.RecOn()`, `HomeCount` +1; na
  clássica, com os três extras, a faixa de baixo tem três colunas. Primeiros passos: id `records` no cartão "Avisos e
  resumos" (6 linhas por cartão: `ROW_H` 29). `/farol recordes [ligar|desligar|aviso ligar|aviso desligar|limpar]`
  (limpar pede de novo em 10 s). Testes trocam `Records.clock`. `tests/test_records.lua`.
- **Checklist da semana (3.65, aprovado pelo dono, Checklist.lua):** `db.checklist` (desligado; `Checklist.SetEnabled`)
  + `FarolDB.taskChars[reino][nome] = { t, l = { {n ≤ 40 (`Tasks.CleanName`), w = true?, d? ≤ agora + 60} } }` (20
  reinos × 60 nomes pelos mais recentes, 10 tarefas lidas por índice fixo). `Checklist.Mirror()` grava uma **cópia** das
  `FarolCharDB.tasks` do personagem atual (nunca a mesma tabela), só com a opção: chamada pelo `Changed()` do Tasks
  (Add/Remove/Undo/SetDone), ao ligar, no `PLAYER_ENTERING_WORLD` e no `PLAYER_LOGOUT`; reino cheio não apaga ninguém.
  `Checklist.Grid()` = `{ chars = { {name, current, t, dd, dt, wd, wt, todo} } (você primeiro, depois A-Z, com as
  tarefas ao vivo), daily/weekly = { {n, w, cells = {[coluna] = true|false|nil}, done, used} }, daily_s, weekly_s,
  tasks }`; feita = `Tasks.IsDone` (exportado) com `ns.GetResetTimes`; a mesma tarefa = mesmo tipo + nome em minúsculas.
  Guardada (compartilhada: só ler) até `Checklist.Touch()` (que também chama `Who.Touch`), outro personagem ou 30 s
  (`Checklist.clock` nos testes). `Checklist.Others()` = (tarefas que faltam nos outros, { [nome] = semanais que faltam })
  → linha "Faltam nos outros" no cartão Tarefas e resets da Início e motivo do `Who` (peso 10). Janela `FarolChecklist`
  (linhas `FarolChecklistLine1..40`, cabeçalhos `FarolChecklistCol1..16` com tooltip, `Prev`/`Next` = página de
  personagens, `Clear` = `ns.ConfirmClick`); seção `checklist` no grupo Dia a dia (`OFF_OPTION`, `HEAD_SET`,
  `HEAD_CLEAR`, `HEAD_STATE`, ícone 16). Esquecer personagem: `Checklist.Count/Take/Put/KeepOnly` (Core) e
  `hub_forget_tasks`. Primeiros passos: id `checklist` no cartão "Central". `/farol checklist
  [ligar|desligar|limpar]` (abre a janela e responde no chat). `tests/test_checklist.lua`.
- **Profissões da conta (3.66, aprovado pelo dono, Trades.lua):** `db.tradeLog` (desligado; `Trades.SetEnabled`) +
  `FarolDB.profChars[reino][nome] = { t, p = { {n ≤ 40, s 0..m, m 1..1000} } }` (20 reinos × 60 nomes, 6 profissões lidas
  por índice fixo, sem nome repetido) + `FarolDB.profGoals = { {r, c, n, g, s ≤ g, p = segundos jogados} }` (máx. 5, só
  os 5 primeiros lidos, sem personagem+profissão repetido). `Trades.Mirror()` anota o personagem atual (cópia de
  `ns.ReadProfessions`, nunca a lista do Core) só com a opção: no `PLAYER_ENTERING_WORLD`/`SKILL_LINES_CHANGED`/
  `CHAT_MSG_SKILL` 2 s depois (`ns.Wake(…, "Trades")`, dorme em seguida) e no `PLAYER_LOGOUT`; leitura vazia ou com erro
  não apaga. Tempo da meta: a diferença de `GetTime` entre amostras (no máx. `GAP_MAX` 1800 s) soma em `p` das metas do
  personagem atual; ritmo só com `p ≥ 600` e ganho > 0. `Trades.Table()` = `{ chars = { {name, current, t, profs =
  { {n, s, m, train, goal} }} } (você ao vivo primeiro, depois A-Z), train, profs }`, guardada (só ler) até
  `Trades.Touch()` (também chama `Who.Touch`), outro personagem ou 30 s (`Trades.clock`/`gameClock` nos testes).
  `Train(p)` = `s ≥ m` e `m < ns.PROF_FINAL`; `NextTarget(p)` = o limite atual ou o próximo grau (75/150/225/300).
  `GoalStatuses()` → linhas no cartão Metas da Início (`hub_goal_prof`); `TrainList()` → motivo do `Who` (peso 10);
  `Find(score)` → cartão Personagens da Busca. Janela `FarolTrades` (linhas `FarolTradesRow1..40`, clique =
  `ToggleGoal`; `FarolTradesClear` = `ns.ConfirmClick`), seção `trades` no grupo Personagens (`OFF_OPTION`, `HEAD_SET`,
  `HEAD_CLEAR`, `HEAD_STATE`, ícone 4). Esquecer personagem: `Trades.Count/Take/Put/KeepOnly` (o `Take` devolve
  `{e, g}` = anotações + metas) e `hub_forget_profs`. Primeiros passos: id `trades` no cartão "Barra e Início" (6
  linhas). Lateral da Central: passo 21 px desde a 3.66 (`NAV_ROW`; 24 seções; 20 px e botão 19 desde a 3.68, 25 seções). `/farol profissoes [ligar|desligar|
  limpar|meta <profissão> [nível]|tirar <n>]`. `tests/test_trades.lua`.
- **Copiar configurações (3.67, aprovado pelo dono, Share.lua):** sem opção (só age quando o jogador pede; nada novo
  gravado). Código `FAROL1:` + corpo + `!` + soma (8 hex, estilo Adler); corpo = `t`/`f`, `n<número>;`,
  `s<tamanho>:<bytes>` (≤ 200 bytes, sem `|`/controle), `{ chave valor ... }` (chave = texto ou inteiro 1..100, sem
  repetir); limites `MAX_CODE` 16000 letras, profundidade 5, 3000 valores, 200 chaves por tabela; chaves em ordem fixa
  (mesmo dado = mesmo código). Leitor próprio (`Share.Decode`, em `pcall`; **nunca** `loadstring`), versão maior =
  `cp_newer`, o resto = `cp_invalid`/`cp_too_long`/`cp_empty_code`. O Core monta e aplica (`ns.ShareCore = { Collect,
  Clean, Apply }` = `Profiles.ShareCollect/ShareClean/ShareApply`): partes `bars` (campos de `BAR_KEYS` menos
  `SHARE_KEEP` = posição, das barras ativas; `CleanBar`), `warnings` (`Warnings.Sanitize`; `popupW` fica o do
  jogador), `alarms` (`Alarm.Sanitize`) e `general` (`Profiles.SHARE_GENERAL`, por `SanitizeDB`; sem Central/estilo
  nem registros). `ShareApply` devolve a cópia de antes (`Share.backup`, só na sessão; Desfazer = `ShareApply` dela) e
  refaz tudo (`Profiles.Refresh` + `SetLang`). Janela `FarolShare` (solta, também com a Central): abas
  `FarolShareExport`/`Import`, `FarolSharePart1..4`, caixa `FarolShareBox` (exportar = só leitura: o que digitar volta
  ao código), `FarolShareApply`/`Undo`. Botão `set.share` no menu (aba Geral, seção Perfil) e cartão "share" na aba
  Geral da Central. Textos `cp_*` (`sh_` é da Lista de compras). `Warnings.TOGGLE_KEYS` exportado. `tests/test_share.lua`.
- **Para onde vai o ouro (3.68, aprovado pelo dono, Spend.lua):** `db.spendLog` (desligado; `Spend.SetEnabled`) +
  `FarolDB.spendDays = { {k = AAAAMMDD, g, r, b, t, f, m, a, o} }` (cobre, 0..1e12, máx. 30 dias crescentes sem repetir;
  `Spend.Sanitize` com `ns.KeepLast`); a sessão fica só na memória. Categorias (`Spend.CATS`): r consertos, b compras no
  comerciante, t treinamento, f voos, m correio, a leilão, o outros; g = ganhou (saldo = g − gasto). Leitura: o ouro por
  `ns.Money()` a cada `PLAYER_MONEY`; diminuiu → categoria pela janela aberta (`AUCTION_HOUSE_SHOW/CLOSED` > `MAIL_SHOW/
  CLOSED` > `TRAINER_SHOW/CLOSED` > `TAXIMAP_OPENED/CLOSED` + 2 s > `MERCHANT_SHOW/CLOSED` > outros). Comerciante:
  conserto se `GetRepairAllCost()` (só leitura, em `pcall`) caiu pelo menos metade do gasto; se a
  `UPDATE_INVENTORY_DURABILITY` chega até 1 s depois e o custo caiu, `Move("b", "r")`. Antes de trocar o estado de
  uma janela lê o ouro (o que mudou antes não é dela). **É uma estimativa** (pedido do dono: deixar claro): botão
  `FarolSpendWhy` ("Por que estimativa?") e cada linha (`FarolSpendRow1..10`) com tooltip `gs_tip_1..5`, "(estimativa)"
  no tooltip do ouro (`Spend.TipGold`, chamado pelo `TIP.gold`) e `gs_chat_note` no chat. `Spend.Totals()` = { session,
  today, week, month } com os campos + `spent`/`net`, guardado (só ler) até `Spend.Touch`, outro dia ou 30 s
  (`Spend.clock`/`gameClock` nos testes). `Spend.WeekRow()` → linha "Gastos" logo depois do ouro no `Timeline.WeekRows`
  (no cartão a última linha pode sair; o chat mostra tudo). Seção `spend` no grupo Personagens (`OFF_OPTION`,
  `HEAD_SET`, `HEAD_CLEAR`, `HEAD_STATE` = `Spend.HeadState`, ícone 22); Primeiros passos: id `spend` no cartão
  "Geral" (6 linhas). Nunca compra/conserta/voa/envia/dá lance. `/farol gastos [ligar|desligar|limpar]`.
  `tests/test_spend.lua`.
- **Central mais fácil (3.69, aprovado pelo dono: vale para todos):** lateral enxuta — `Hub.Hidden(key)` = `Hub.Compact()`
  (`db.hubAllNav ~= true`) e `Hub.IsOff(key)` e não é a seção aberta; `Hub.LayoutNav(frame)` (chamado pelo `UpdateNav`
  quando a assinatura muda; a assinatura inclui `Compact` e as marcas) esconde as desligadas, some com o título do
  grupo sem seções e põe `FarolHubMore` ("+ Mais funções (N)", `Hub.HiddenList()` no tooltip) no fim, que abre a página
  `start` (agora "Funções"/"Features"; `/farol central funcoes`, `passos` continua). Opção "Lateral completa"
  (`set.hubAllNav`, criada só no `DetailGeneral` da Central, fora da contagem de caixinhas, x 200 do cartão `ghub`;
  `Hub.SetAllNav`; `/farol central lateral todas|ligadas`). Marca "nova": `FarolDB.navNew = { [seção] = time() }` (só
  chaves de `OFF_OPTION`, últimos 3 dias, `Hub.SanitizeNew`), gravada quando uma seção vista desligada nesta sessão é
  ligada (`TrackNew`, memória `seenOff`), apagada ao abrir a seção (`Hub.ClearNew` no `Select`); `b.farolNew`. Cabeçalho:
  `FarolHubHeadHelp` ("?") logo depois do título (o título fica com a largura do texto) e tooltip `hub_help_<seção>`
  (todas as seções + `search`; seção nova precisa do texto, `tests/test_easy.lua` confere). Testes da lateral de antes
  fazem login com `hubAllNav = true`. Cartões vazios da Início: `hub_goals_click`/`hub_tasks_click`.
- **Início do seu jeito (3.70, aprovado pelo dono: cartões finos para todos):** `FarolDB.homeCards = { hide = {[chave] =
  true}, order = {6 chaves} }` (`Hub.SanitizeHome`: só `Hub.HOME_HIDE` — os 6 cartões + `chars` —, ordem lida por índice
  fixo, sem repetir, as que faltam no fim) + `db.homeFull` (boolean, desligado = cartões vazios finos). Cada cartão tem
  `card.farolKey` (`Hub.HOME_KEYS`); `RefreshHome` calcula as linhas de todos antes de desenhar — `GoalsRows`/`NowRows`
  devolvem um 3º valor `true` quando vazios — e, se o conjunto de vazios mudar (`page.farolEmptySig`), chama o
  `LayoutHome`. `HomeSplit(page)` = cheios e finos na ordem escolhida (escondidos somem; no modo de edição todos
  inteiros); fino = `card.farolThin`, dois por lugar da grade (clássica 62 px, moderna 66), depois dos cheios e dos
  cartões extras; nunca aumenta a altura da Início. Texto do fino: `hub_thin_<chave>` (cartão novo que pode ficar vazio
  precisa do texto). "Editar Início" (`FarolHubHomeEdit` no canto do cartão da sessão; `Hub.homeEdit` só na sessão):
  esconde os números da sessão e mostra `FarolHubHomeReset` (`Hub.ResetHome`) e `FarolHubHomeFull` (`Hub.SetHomeFull`);
  em cada cartão `card.edit` = interruptor (`Hub.SetHomeHidden`; o texto "On/Off" do interruptor fica escondido porque o
  cartão é um Button e o checker acusaria sobreposição) + rótulo + setas `<`/`>` (`Hub.MoveHome`; Personagens só
  mostra/esconde); clicar no cartão não navega (`farolEditing`). Tudo passa por `Hub.HomeChanged`. Comando
  `/farol central inicio [editar|padrao|cheios|finos]` (EN `hub home edit|default|full|slim`). `tests/test_home.lua`;
  testes antigos que esperam o cartão vazio inteiro fazem login com `homeFull = true`.
- **Início do seu jeito, todos os cartões (3.71, aprovado pelo dono):** `Hub.HOME_KEYS` = os 6 + `week`, `who`,
  `records`, `chars` (10; ordem salva com 6 continua valendo, os outros entram no fim), todos `HomeCard` em
  `page.cards[1..10]` (`page.week/who/records/chars` = 7 a 10) numa grade só: a faixa de baixo da clássica
  (`farolStrip`, `farolRows = 4`) e o `HomeSplit` **não existem mais** (textos da 3.61 à 3.70 acima estão velhos nisso).
  `HomeCells(page, max)` = lugares da grade (cheio ou `{ farolPair }` de finos); `PlaceCells` posiciona e estica a última
  linha. Clássica: `max` = 9 lugares (3 linhas de 135 px); sem espaço sai o último cheio da ordem (`page.farolOut`,
  rótulo `hub_edit_noroom` no modo de edição). Moderna: sem limite, `Hub.HomeNeed(cols)` = altura das linhas
  (Personagens sozinho na última linha = 100 px) e nunca menor que o modo de edição (10 cartões de 94 px).
  `Hub.HomeCount()` = cartões ligados e não escondidos (+ o último da ordem). `Hub.HOME_EXTRA[chave] = { on, set }`:
  função desligada (`Hub.HomeOff`) só aparece no modo de edição ("Desligado"); o interruptor chama `SetHomeHidden(chave,
  false)`, que liga pelo caminho do módulo; esconder nunca desliga a função. Vazios: `ExtraRows` devolve o 3º valor
  (`WeekRows` = false, `Who.Rows`/`Records.Rows` com 0). `page.farolOffSig` = quais estão desligadas (mudou = refaz a
  grade e, na moderna, a altura). Cartão novo: chave em `HOME_KEYS`, `HomeCard` na mesma posição, `HOME_ICONS`, `data`
  no `RefreshHome` e, se for opcional, `HOME_EXTRA` + `hub_thin_<chave>`.
- **Ajuda curta e comandos (3.72, aprovado pelo dono: curta para todos; Help.lua):** sem opção e nada salvo.
  `Help.GROUPS` = 6 assuntos (`bar`, `chars`, `progress`, `items`, `day`, `general`; textos `hp_g_*`/`hp_w_*`) com as
  chaves `help_*` de cada módulo: comando novo entra em `Profiles.HELP_KEYS` **e** em um assunto (`tests/test_help.lua`
  confere que cada um está em exatamente um), no formato `"  /farol x [y] - explicação"` (PT e EN; `Help.Parse` separa
  no primeiro " - "). `Help.Command(resto)`: vazio/`?` = `Help.Short` (`Help.MAIN` + assuntos, 7 linhas), assunto ou
  `tudo` = `Help.Topic`, comando = a linha dele. O fim do `SlashCmdList` chama `Help.Unknown(msg)`: `Help.Suggest` tira
  as palavras das próprias linhas da ajuda (idioma em uso primeiro), sem acentos (`Search.Fold`), distância ≤ 2 (≤ 1 até
  4 letras) ou começo com 3+ letras; **só sugere, nunca executa**; igual ao comando = resto errado, mostra a linha dele.
  `/farol` só mostra/esconde a barra sem nada depois. Página `pages.cmds` (fora da lateral, como a da busca:
  `Hub.Select("cmds")`; `Help.Build/Layout/Refresh`, abas `FarolHelpTab1..6`), aberta pelo
  `FarolStartCommands` da página Funções e por `/farol central comandos`.
- **O que você quer do Farol? (3.73, aprovado pelo dono; Start.lua):** `Start.GOALS` = 5 objetivos (`level`, `gold`,
  `chars`, `fight`, `basic` = o antigo `Start.RECOMMENDED`, que não existe mais, nem `p.rec`/`Start.Recommended`) com até
  5 ids de `Start.GROUPS`; botões `FarolStartGoal_<chave>` no cartão do topo. `Start.Pick(chave)` abre a prévia
  (`p.preview`, no lugar dos 4 cartões; `p.pick = { key, skip }` só na sessão, some ao trocar de seção); só o
  `FarolStartPickApply` liga: `Start.Apply(chave, skip)` compara o estado de **todas** as funções antes e depois (Sua
  semana liga a Linha do tempo) e guarda em `undo` só o que mudou; nada ligado = mantém o Desfazer anterior. Função com
  mais de uma opção (`supply`) tem `save`/`load` para o Desfazer devolver cada parte. Textos `go_*`; função nova num
  objetivo precisa de `go_why_<id>` (uma frase) em PT/EN. `/farol objetivo` (EN `focus`; `goal` já é das metas) só lista;
  com palavra (`Start.GOAL_WORDS`) aplica direto; `desfazer`. Nada salvo. `tests/test_start.lua`.
- **Sua barra (3.74, aprovado pelo dono: para todos; MyBar.lua):** só no conjunto da Central (`set.detail`):
  `MyBar.Layout(set, page, W, footY, Card, Put, skin)` roda no fim da aba Barra do `Profiles.DetailLayout`, depois de as
  caixinhas e o rodapé estarem no lugar. `MyBar.view` (só na sessão) = `mine` (lista dos ligados na ordem de `db.order`:
  `FarolMyBarRow1..31`, 1 coluna com frase, 2 ou 3 quando não cabe), `add` (`FarolMyBarGroup1..6` + `FarolMyBarAdd1..8`)
  ou `all` (os cartões `grp1..6` de sempre; "< Sua barra" fica no lugar do "Ordem..."). `Move` troca com o vizinho
  visível, `Add` põe no fim, `Remove`/`Undo` guardam só o último (`MyBar.removed`: mesma barra e mesmo `db.items`; um
  pacote apaga). Nada novo salvo. `mb_d_<item>` = frase curta quando a `desc_<item>` é comprida (`MyBar.Short`); item
  novo na barra: confira se a frase cabe (`test_textfit`, cenário `myBar`). `Focus(item)` = destino da Busca. Prévia
  1x/s só com a tela aberta, em `pcall`. Testes que querem as caixinhas clicam em `FarolMyBarAll`. `tests/test_mybar.lua`.
- **Seus avisos (3.75, aprovado pelo dono: para todos; MyWarnings.lua, `ns.MyWarn`):** só no conjunto da Central:
  `MyWarn.Layout(set, page, W, footY)` roda no fim do `DetailSet` (Warnings.lua). `MyWarn.view` (só na sessão) = `mine`
  (`FarolMyWarnRow1..17`; 1 coluna, 2 quando não cabe), `add` (`FarolMyWarnGroup1..4` + `FarolMyWarnAdd1..6`) ou `all`
  (os cartões de sempre). `MyWarn.GROUPS` = os 17 avisos (aviso novo entra num grupo, em `EXAMPLES` e ganha `mw_d_<aviso>`).
  As caixas de número (`set.durabBox` etc.) são **as mesmas** da tela de sempre: só mudam de âncora, por isso a tela
  `all` devolve cada uma ao lugar; os textos em volta são da linha (`row.unit`, `row.crit`). A linha é um `Frame` (não
  um botão) para não disputar o clique com a caixa. `Remove`/`Undo` guardam só o último (`MyWarn.removed`; `SetAll`
  apaga); os limites nunca mudam. `Example(aviso)` → `Warnings.Example(texto, tipo)`: o caminho do "Testar aviso" (chave
  "test", fora do histórico), com `entry.kind` para o ícone. `Focus(aviso)` = destino da Busca; `FromBar(item)` = destino
  das engrenagens. Testes da tela de sempre clicam em `FarolMyWarnAll`. `tests/test_mywarnings.lua`.
- **A barra leva ao lugar (3.76, aprovado pelo dono: ligado para todos; BarClick.lua):** `db.barClick` (lista
  `ON_GENERAL` do `test_defaults.lua`). `BarClick.SECTION[item]` = seção da Central, `BarClick.WARNING[item]` = aviso;
  item novo na barra com tela própria entra num dos dois. `Target(item)` resolve o ouro (Gastos > Linha do tempo >
  Personagens, conforme o que está ligado) e, com janelas soltas, devolve `nil` se a tela é só da Central. O clique é
  apertar e soltar no mesmo item sem arrastar (`Down`/`Drag`/`Up`, chamados pelo `AttachHover`: o jogo manda
  `OnMouseUp` também depois de arrastar). Em combate (ou sem resposta do jogo) nada abre nem aparece no tooltip. Só abre
  telas, nunca liga nada. Com `startPending`, o clique não gasta a 1ª abertura (página Funções). A caixinha
  `set.barClick` agora é a **última** do `BuildControls`. `tests/test_barclick.lua`.
- **Telas irmãs juntas (3.78, aprovado pelo dono: para todos; Hub.lua):** `Hub.FAMILY[líder] = { seções }` (`profs`,
  `tasks`, `timeline`) = um botão na lateral (a chave líder) e abas `FarolHubTab1..4` (`FarolHubTabs`, `Hub.UpdateTabs`)
  entre o cabeçalho e os dados. **As chaves das seções não mudaram**: quem abre uma tela continua com `Hub.Select(chave)`
  / `Hub.Open`, e `Hub.Current()` devolve a seção real; `Hub.Leader(chave)` = o botão dela. Só as líderes têm
  `FarolHubNav<chave>` e entram em `NAV_GROUPS` (19 no total, com Configurações). `Hub.NavOff(líder)` = todas as abas
  desligadas (é o que esconde/apaga na lateral; `Hub.IsOff` continua por seção); "nova" = qualquer aba nova. Nomes:
  `hub_nav_<chave>`, `hub_tab_<chave>`, `hub_short_<chave>` (janela estreita), senão `hub_<chave>`. Última aba só na
  sessão (`Hub.LastTab`; na 1ª vez, a 1ª ligada). A faixa (`TABS_H` 26) sai da área dos dados: `Hub.PlaceContent` (no
  `Select` e no `ApplySize`) ajusta o `frame.content`, `Hub.TabsH()` diz a altura; a janela não muda de tamanho. O
  `layout_check` agora entende página com `SetScale` < 1. Tela nova do mesmo assunto = mais uma chave na família, não um
  botão novo. `tests/test_families.lua`.
- **Funções por assunto (3.79, aprovado pelo dono: para todos; Start.lua):** `Start.FEATURES` = as funções (lista única) e
  `SUBJECTS` = 5 assuntos `{ função, onde aparece, seção do "Abrir"? }`, de onde sai o `Start.GROUPS` (`chars`, `progress`,
  `gold`, `fight`, `day`; no máximo 7 por assunto). Substitui os 4 cartões da 3.36: função nova entra em `FEATURES` **e** em
  um assunto e ganha `st_<id>` + a frase `go_why_<id>` (PT/EN), usada na página, na prévia dos objetivos e na Busca por
  `Start.Why(id)` (as `st_<id>_d` não existem mais). Onde aparece = `st_w_<lugar>`. Página: `p.card`, `p.subjects`
  (`FarolStartSubject1..5`), `p.rows` (todas criadas; só as do assunto aparecem), `row.open` (`FarolStartOpen_<id>`, só
  ligada e com tela). `Start.SetSubject(n)` (só na sessão; fecha a prévia), `Start.Focus(id)` = destino da Busca. 2 colunas
  de funções na Central moderna larga (`p.cols`).
- **Tooltip mais curto (3.80, aprovado pelo dono: para todos; Core.lua):** `ShowTooltip` escolhe: `Profiles.TipFull(key)`
  (opção `tooltipFull`, ou Shift no fundo da barra = tudo, `TIP_ORDER`), `Profiles.TipItem(key, shift)` (nome do item com
  ícone, `TIP_SECTIONS`, uma linha `BarClick.TipLine(key, true)` + `tt_shift_more`; com Shift = `desc_<item>` +
  `Profiles.TipHints`) ou `Profiles.TipSummary()` (fundo: ouro, XP, bolsas, durabilidade, próximo reset). Item cujos dados
  já começam com o próprio nome entra em `Profiles.TIP_TITLED` (sem repetir o título; `tests/test_tooltip.lua` confere).
  Nos testes, `H:fullTip()` abre o tooltip completo.
- **Texto no botão dourado (3.80.1, print do dono):** a fonte do jogo tem sombra preta; texto escuro no dourado saía
  borrado. `NEW_SKIN.primary` tem `flat = true`: `Kit.Skin` tira a sombra (`TextShadow`, devolve ao trocar de pele) e as
  cores de dentro do texto (`PlainText`). Texto escuro em fundo claro: sempre sem sombra. Nada no rodapé com `y` fixo: use
  o `footY` (a barrinha "wcount" ficava no meio da tela).
- **Ouro 0 no carregamento (3.80.2, vídeo do dono):** o jogo pode responder `GetMoney() == 0` por um instante no
  `PLAYER_ENTERING_WORLD` (deduzido dos valores do vídeo e reproduzido no simulador). `Profiles.Money()` segura o 0 se havia
  ouro (última leitura ou `db.chars`) até 5 s seguidos (`ZERO_WAIT`; recomeça em cada `PLAYER_ENTERING_WORLD`) e devolve a
  última leitura, ou `nil` se a sessão ainda não leu nada: quem usa `ns.Money()` trata `nil`. `tests/test_zerogold.lua`.
- **Avisos com uma linha por item (3.81, aprovado pelo dono; Warnings.lua):** `Announce(texto, chave, tipo, card)`; `card` =
  `Warnings.Card(tipo, linhas, total?)` = `{ title (wc_<tipo>, com plural), hint? (wc_<tipo>_h), rows = { {name, value?,
  icon?} } (máx. 20), total }`, usado por `prof`, `ranks`, `supply`, `restFull` e `goals`. A frase de sempre continua no chat,
  no histórico e nas janelas soltas; o cartão só aparece na Central (`DrawCard`/`HideCard`, até `CARD_ROWS` 5 linhas). Aviso
  novo com vários itens: monte o cartão junto com a frase e um exemplo em `CARD_EXAMPLES` (MyWarnings.lua). Central moderna:
  `Kit.Popup` desenha a moldura arredondada (`frame.farolPop`; as peças lisas ficam com alfa 0), botões por `Kit.Skin`, e
  na lista os botões vão embaixo do texto (`RowButtons`). Trocar o visual com a janelinha aberta: `Warnings.Redraw`/
  `Alarm.Redraw`. `tests/test_warncards.lua`.
- **Ficha do personagem (3.83, aprovado pelo dono: para todos; Sheet.lua):** dentro da seção `chars` (sem seção nem botão novos):
  `Sheet.Open(nome)` (só personagem deste reino, só na Central) troca a lista pela `page.sheet` (`FarolSheet`); `Sheet.Show(page)`
  é chamado no começo do `RefreshChars` (true = ficha na tela). `Hub.Select` sempre chama `Sheet.Forget()`: trocar de seção volta
  para a lista. 6 cartões (`CARDS` + `ROWS[chave](c, reino)` → linhas do `SetHome`, subtítulo, `"off"` = função desligada →
  botão "Ligar" pelo `SetEnabled` do módulo); cada um em `pcall`. "Esperando" = `Who.List()`. Só junta leituras dos módulos: nada
  salvo. `Hub.SheetKit` = peças da Início (`Card`, `Set`, `FitParts`). Entrada do `SetHome` com `char = nome` ganha área de clique
  (`Hub.CharHit`). `Where.Open(texto, nome)` = só os itens dele (`FarolWhereEveryone` volta). `farolOverlay = true` = área de
  clique sem texto sobre textos (o `layout_check` aceita). `tests/test_sheet.lua`.
- **Novidades (3.89, aprovado pelo dono: para todos; News.lua):** página `pages.news` (fora da lateral, como a de Comandos;
  `News.Open`, `/farol novidades`, `/farol central novidades`, botão `FarolStartNews`, Busca) + faixa na Início
  (`News.LayoutStrip`, chamada pelo `LayoutHome`; 46 px: entra no `Hub.HomeNeed` na moderna; na clássica a página da Início fica com
  `SetScale` < 1 enquanto a faixa existe). `db.newsFrom` = quantas novidades já eram conhecidas (-1 = nada esperando; validado por
  `News.CleanFrom`); abrir a página ou "Dispensar" zera (`Seen`), e as novas continuam marcadas até o fim da sessão (`from`, só na
  memória). **Novidade nova:** a chave no fim do `NEWS` (Core) + `News.INFO[chave] = { v = versão, f/go/item/warn/tab/opt/look }`
  (o que o botão faz) + `TEXT[chave]` = nome e frase em PT/EN (com `f`, pode usar os da página Funções); `tests/test_news.lua` confere.
  Chat: com a Central, uma linha depois de atualizar; com janelas soltas, as 5 mais recentes; `novidades tudo` = tudo. Testes que
  medem a Início num login "de quem atualizou" passam `newsSeen = 1e6`.
- **Desempenho (3.88, aprovado pelo dono; Perf.lua):** `db.perfLog` (desligado; `Perf.SetEnabled`). Nada medido é salvo: tudo em
  `Perf.Data()` (só na sessão). **O jogo não informa a nenhum addon a temperatura nem o uso do processador, da placa de vídeo ou
  da memória do computador**: a tela diz isso (`pf_foot`); não prometer nem tentar contornar com programa externo. `Perf.OnFrame`
  (`ns.Wake(…, "Perf")`, só com a opção ligada) apenas soma números a cada quadro; tabela nova só numa travada. Travada = quadro
  ≥ 0,25 s **e** ≥ 4× o quadro normal, fora de `LOADING_SCREEN_*` + 5 s; pedaços em até 2 s = uma só; quadro > 60 s = o
  computador dormiu. Gráfico = 60 colunas de 5 s. Conexão (`GetNetStats`) a cada 10 s. Addons (`Perf.ReadAddons`): só ao abrir a
  tela ou no botão, no máximo a cada 5 s e **nunca em luta** (`UpdateAddOnMemoryUsage` é caro); tempo por
  `C_AddOnProfiler.GetAddOnMetric(nome, SessionAverageTime)` ÷ `GetApplicationMetric` (**confirmado no WoW Forever com `/run`**:
  `IsEnabled()` = true, jogo 14,0 ms, addons 0,92 ms, Farol 0,042 ms; `C_AddOns.GetNumAddOns()` existe), sem ele só a memória. `Perf.Verdict()` = até 3 frases (estimativa). Seção `perf` no grupo Dia a dia
  (botão próprio, que só aparece ligado), ícone 24; Funções ganhou o 6º assunto `general` (Desempenho e daltonismo).
  FPS/latência/memória na barra abrem a tela só com ela ligada. `/farol desempenho [ligar|desligar|recomecar]`.
  `tests/test_perf.lua`.
- **Teclas da Central e da Busca (3.87, aprovado pelo dono: para todos; MinimapButton.lua, `ns.Keys`):** `Bindings.xml` ganhou
  `FAROL_HUB` (`Farol_ToggleHub`: `Hub.Toggle`, ou o menu com janelas soltas) e `FAROL_SEARCH` (`Farol_OpenSearch`); o
  `header="FAROL"` fica só na primeira. Nenhuma tecla vem definida (`SetBinding` continua proibido); `Keys.Of(ação)` só lê
  `GetBindingKey`/`GetBindingText` (em `pcall`, validados) para a linha `keys` das Configurações › Geral › Central e o tooltip
  do minimapa. A letra da própria tecla ainda pode chegar como texto: o foco vai para a caixa 2 quadros depois
  (`ns.Wake(…, "Keys")`, dorme em seguida). Com a Central aberta, a tecla da Busca não troca de tela.
  `tests/test_keys.lua`.
- **Nomes que abrem a ficha (3.86, aprovado pelo dono: para todos, linha sempre visível; Hub.lua):**
  `Kit.Link(pai, fontString, "item"|"char", valor|nil, parte do texto?)` = linha fina embaixo do nome (`fs.farolLine`) + área
  de clique (`fs.farolLink`, `farolOverlay`) que abre a ficha; `nil`, id inválido, personagem sem ficha ou janelas soltas =
  sem linha. Linha reaproveitada (listas com rolagem): chame também com `nil`. Shift/Ctrl + clique e ficha que não abriu vão
  para o `OnClick` do pai; o tooltip é o do pai + `kit_link_tip`. `Kit.Underline(pai, fs, on)` = só a linha, onde a linha
  inteira da lista já abre a ficha (Onde está o item, Lista de compras, Personagens, Busca com `sheet = true`, entradas do
  `SetHome` com `char`). Chame **depois** de pôr o texto e a largura. Tela nova com nome de item ou de personagem: use um dos
  dois, para a regra valer sempre. `tests/test_names.lua`.
- **Botão Voltar (3.85, aprovado pelo dono: para todos; Hub.lua):** `trail` = até 10 passos, só na sessão, cada um
  `Hub.Place()` = `{ key, item?, char?, where? (Where.Place), text? (busca), tab? (Configurações) }`. `Hub.Select(chave, how)`:
  `nil` = guarda a tela de agora como passo; `"new"` = caminho novo (lateral, "+ Mais funções", Central reaberta; a Início
  sempre); `"keep"` = não mexe (abas irmãs, o próprio Voltar). Tela que troca o que mostra **sem** `Hub.Select` (ficha aberta
  de dentro da lista) chama `Hub.Step()` antes. `Hub.BackStep()` só lê (pula busca desligada, personagem esquecido vira a
  lista); `Hub.Back()` encurta o caminho e devolve o estado (`Where.SetPlace`, `Search.SetQuery`, `ItemSheet.Put`,
  `Sheet.Put`). Botão `FarolHubHeadBack` no cabeçalho (`PlaceBack` no `UpdateHead`: nome com "...", só "<" sem espaço).
  Cabeçalho estreito: some "Registro", encolhe o Apagar, título curto `hub_short_<chave>`, estado com "..." (inteiro no "?").
  **Nenhuma tela da Central tem botão próprio de voltar para outra seção.** Linha do `SetHome` com `char` aceita `hit` =
  altura do clique. `tests/test_back.lua`.
- **Ficha do item (3.84, aprovado pelo dono: para todos; ItemSheet.lua):** dentro da janela `FarolWhere` encaixada na Central
  (sem seção nem botão novos). `ItemSheet.Open(id)` (só na Central; senão devolve `false` e quem chama segue o caminho de
  sempre) guarda o item (só na sessão; desde a 3.85 quem volta é o `Hub.Back`); `ItemSheet.Show(frame, W)` é
  chamado no `RefreshWindow` do Where (true = ficha no lugar da lista). `Hub.Select` e `Where.Open` chamam
  `ItemSheet.Forget()`. Os cartões vêm de `Sheet.AddCards`/`Sheet.DrawCards`/`Sheet.Place` (iguais aos da ficha do
  personagem); `ROWS[chave](d)` pode devolver uma 4ª coisa, `{ texto, função }`, para o botão do cartão ("Criar meta",
  "Guardar este item": `Farm.Set`/`Keep.Set`, só no clique). `Recipes.Makers(id)` = quem sabe fazer, com a profissão. Nada
  salvo. Com janelas soltas o clique abre a lista embaixo da linha. `tests/test_itemsheet.lua`.
- **Acabamento (3.82, aprovado pelo dono: para todos):** Aparência na Central moderna em 4 cartões (`Modern(frame, on)` no
  `RefreshWindow`, reversível; opção nova entra em `CHECK_ORDER`, em `CARDS` e ganha `app_m_<chave>`). `frame.farolRoundPanels`
  = `Kit.Panel` arredondado fora de janela encaixada (páginas das Configurações, Aparência). `Hub.RedrawLoose()` = janelas
  soltas que seguem o visual. `ns.ReadableColor(r, g, b)`/`ns.ReadableLink(link)`: azul raro legível, **só na tela** (link
  salvo não muda). `ns.MenuText(texto)`: "Menu > Barra" vira "Configurações > Itens da barra" com a Central ligada (use em
  todo texto com caminho). Botão que apaga diz "Apagar" em PT, nunca "Limpar" (`tests/test_polish.lua` confere `*_clear`).
  `Kit.ToggleW()` = largura do interruptor com a palavra ("Desligado" pede 104 px): nunca 70 fixo. Frase-guia de caixa sempre
  por `ns.Placeholder` (presa à janela, fica atrás do fundo da caixa). `Warnings.HistoryGroups(lista)` junta avisos iguais e
  seguidos do mesmo dia só na tela.
- **Dia que não bate com o saldo (3.80.3, aprovado pelo dono; Timeline.lua):** `Timeline.Mismatch()` = o dia mais recente em
  que `g` − `g` do dia anotado antes difere do `Net` em ≥ 1 de ouro **e** a correção diminui o `|og|` (personagem novo ou
  esquecido não acusa). Faixa no alto da janela (`DrawFix`, `FarolTimelineFix/Skip/Undo`): `Timeline.Fix(d)` soma a
  diferença só em `og`; `IgnoreFix(d)` grava `k = true` no dia (validado no `CleanDay`); `UndoFix` (`Timeline.lastFix`, só
  na sessão). `Records.DayChanged(d, restaurar)` refaz o recorde `dayGold` se era daquele dia. Nunca corrige sozinho.
  `AccountGold` sem leitura do ouro usa o último salvo do personagem. `tests/test_goldfix.lua`.
- **Símbolos que a fonte do jogo não tem (3.80.2):** ▲ ▼ ✓ saem como quadradinho; use +/- ou uma textura. O ícone
  `INV_Misc_Trophy_03` não existe no WoW Forever. `ns.ITEM_ICONS` guarda só o nome (falta `Interface\\Icons\\`).
- **Barra e Início mais leves (3.62.1; no jogo a 3.62.0 deu 1,6 MB/min só com a barra e 2,7 com a Início parada,
  culpados `Quests.Read`, `ReadProfessions`, `Hearth.BindLocation`/`BarText`, `FormatWhen`):** `ReadProfessions`
  (Core) guarda a lista em `Profiles.profCache` (compartilhada: só ler; leitura `nil` não é guardada) até
  `SKILL_LINES_CHANGED`/`CHAT_MSG_SKILL`/`TRADE_SKILL_LIST_UPDATE`/`LEARNED_SPELL_IN_TAB`/`SPELLS_CHANGED`/
  `PLAYER_ENTERING_WORLD` (`Profiles.ProfTouch`) ou `PROF_TTL` 30 s; a leitura de verdade é `Profiles.ReadProfessionsNow`.
  `Hearth.BindLocation` guarda o lugar limpo até `HEARTHSTONE_BOUND`/`PLAYER_ENTERING_WORLD` (`Hearth.Touch`) ou 60 s;
  `Hearth.BarText` só refaz o texto se mudar lugar/pedra/segundo da recarga. `Quests`: `QUEST_LOG_UPDATE`/
  `UNIT_QUEST_LOG_CHANGED`/`QUEST_WATCH_UPDATE` só marcam a leitura como velha (`Quests.Stale`): no máximo uma releitura
  a cada `NOISY_GAP` 2 s; os outros eventos do diário valem na hora. `LastWarning` (Hub) guarda a data por aviso e
  minuto (`Hub.lastWarnMemo`). O simulador dispara `SKILL_LINES_CHANGED`/`HEARTHSTONE_BOUND` quando o teste muda
  `H.profs`/`H.skillLines`/`H.bind` ou as funções (no `questSync`); teste que muda o diário duas vezes seguidas avança 2 s.
- **Memória (confirmado no WoW Forever, 3.52, `/run`):** `GetAddOnMemoryUsage` existe (função) e
  `C_AddOns.GetAddOnMemoryUsage` é `nil`; o simulador no modo `Mock.REAL` responde igual.
- **Menus suspensos:** implementação própria em `Loot.lua` (o `UIDropDownMenu` da Blizzard é obsoleto e causa taint).
- **Sliders:** usamos botões [-]/[+] (o template de slider mudou entre versões).

## Testes

```
lua5.1 tests/run.lua        # ~900 testes (2 passadas); deve terminar com "0 failed"
```

- `FAROL_ONLY=test_toc,test_globals lua5.1 tests/run.lua` roda só essas suítes; `lua5.1 tests/security.lua` roda só a
  verificação de segurança (precisa do `git ls-files`; no `lupa` não há `io.popen` e o teste do repositório inteiro é pulado, mas o passo do
  workflow falha de verdade).
- **Duas passadas (3.18):** a 1ª com o simulador "de livro"; a 2ª, **forever-real** (`Mock.REAL`), com reino `""` e
  sobrenome ("Montes"). O ouro 0 no `PLAYER_LOGOUT` vale sempre no modo `forever` (`H.loggingOut`; dispare
  `PLAYER_MONEY` ao mudar `H.money` no meio do teste, como o jogo faz). Suítes com dados salvos num reino/nome fixos
  declaram `fixedIdentity = true` e mantêm essa identidade na 2ª passada. `FAROL_PASS=1`/`2` roda só uma.

- Barras 2/3 nos testes: `H.env.FarolBar2._fontStrings` (`H:cells()`/`H:bar()` leem só a barra 1); `tests/test_bars.lua`.
- `tests/wow_mock.lua`: simulador da API (modos `forever`, `wotlk` e `secret`). `H:login()`, `H:slash()`,
  `H:update(seg)`, `H:event()`, `H:bar()` (texto da barra), `H:cells()`, `H:click()`.
- Cuidados com o simulador: campos inexistentes devolvem `nil`; métodos desconhecidos (MaiúsculaInicial) viram
  no-op. Quando um teste falhar, confira primeiro se o erro é do simulador ou do addon.
- `test_fuzz.lua` bombardeia comandos, mensagens de saque e dados salvos adulterados. Novos campos salvos devem
  aparecer nele.
- `test_globals.lua` usa todas as funções e falha se aparecer qualquer global fora de `Farol…`/`BINDING_*`/
  `SLASH_FAROL1`, ou um `function Nome()` sem `local`. Esquecer o `local` é o erro mais fácil de cometer.
- Leituras do jogo que decidem quando avisar (`InCombatLockdown`, `IsInInstance`) passam por `pcall`; se falharem,
  o aviso **espera** (conta como "em combate"), nunca quebra a verificação.
- Rode também em Lua 5.4 (`lupa.lua54`): ele recusa frações em `date()` e `%d`, e pega erros que o 5.1 deixa passar.
  O 5.4 **embaralha a ordem do `pairs`** a cada execução: nunca dependa dela (use `KeepRecent`/`table.sort`). Rode o
  5.4 algumas vezes seguidas para pegar testes que só falham às vezes.
- Sem Lua instalado, dá para rodar com a biblioteca Python `lupa` (`lupa.lua51`).

## Fluxo de trabalho

1. Branch a partir do `main` atualizado.
2. Mudança + testes + README.md **e** README.pt-BR.md + `assets/curseforge-description.md` se for algo visível.
3. Subir a versão em **todos os 4 `.toc`** (`## Version:`) e registrar no `CHANGELOG.md`. Função nova e visível:
   acrescentar uma chave **no fim** de `NEWS` (Core.lua) com o texto `news_*` em PT/EN — quem atualizar vê só o que
   ainda não viu — com a entrada em `News.INFO`/`TEXT` (News.lua, 3.89) e, se for item ou aviso, em `Profiles.NEWS_ITEM`/`NEWS_WARN` (regra 8: vem desligado). Item novo na barra: também `desc_<item>` em PT/EN (explicação ao passar o mouse; um teste confere) e uma
   entrada em `TIP_SECTIONS` (quais seções `TIP.*` o tooltip daquele item mostra; um teste confere).
4. Pull request. O `main` é protegido: o merge exige **`test`** aprovado. Esperar também o
   **`github-advanced-security`** (AI Scan / "Code scanning AI findings": análise de segurança por IA do GitHub,
   a única automática que cobre Lua, já que o CodeQL não analisa Lua).
   - Ele é **consultivo**: não bloqueia o merge pela regra do repositório, e pode **não rodar** (depende de estar
     ligado em Settings → Advanced Security e, na versão de teste, de licença/créditos de IA do Copilot). Rodou nos
     PRs #17–#25 e parou de ser disparado a partir do #26.
   - **Verificação automática (depois da 3.60.0):** o próprio `test` agora roda `tests/security.lua` (segredos,
     e-mails, pastas pessoais, regras do workflow, conteúdo do pacote e versão dos `.toc`; também a suíte
     `test_security`), a varredura de APIs proibidas como passo à parte (`FAROL_ONLY=test_toc,test_globals,...`),
     os testes em Lua 5.4 três vezes e o formato do pacote. Arquivo novo no pacote só pode ser `.lua/.toc/.xml/.tga`;
     e-mail nenhum em arquivo versionado (crédito de commit fica só no git). Mexer no workflow: ações fixadas pelo SHA,
     `permissions: contents: read`, sem `secrets.`, checkout com `persist-credentials: false` (o teste confere).
   - Se ele **não rodar** (esperar alguns minutos depois do `test`), o merge só acontece com: (1) a **análise de
     segurança local completa** passando — testes em Lua 5.1 e 5.4, fuzzing, `test_globals`, varredura de APIs
     proibidas e de escrita em `_G`, procura de segredos/dados pessoais, workflow sem mudanças e um teste
     adversarial do código novo (APIs do jogo com erro, valores NaN/infinito/bloqueados, cliques fora de ordem);
     e (2) a **autorização explícita do dono** do repositório para aquele merge.
   - Nunca fechar/reabrir PR nem enviar commit vazio só para tentar disparar a verificação.
5. Pacote para o CurseForge: ZIP com **uma única pasta `Farol` na raiz e mais nada** — `LICENSE.txt` fica
   **dentro** de `Farol/` (`Farol/LICENSE.txt`). Qualquer arquivo solto na raiz do ZIP faz o CurseForge rejeitar
   ("This ZIP contains files at the top level"). O workflow gera esse pacote como *artifact* nas execuções da `main` e nas rodadas à mão (guardado por 7 dias; os PRs só testam);
   ao montar à mão: `cp LICENSE Farol/LICENSE.txt` e zipar só a pasta `Farol`. Conferir com `unzip -Z1`.
6. Sessões automatizadas não conseguem apagar branches no GitHub; isso é feito pela interface do GitHub.

## Imagens do CurseForge

`assets/curseforge/`: ilustrações 1280×720 com legenda EN/PT e selo "Illustration · Ilustração" (não são prints do
jogo). Nome dos arquivos: `farol-NN-o-que-mostra.png` (número = ordem no CurseForge; o gerador já salva com o nome
final, definido em `page("...")` no `make_pages.py`). Para regenerar: `python3 assets/curseforge/make_pages.py` e `node assets/curseforge/shoot.js` (Playwright).
Ao mudar uma janela do addon, atualize a ilustração correspondente:

| Mudança | Imagens |
|---|---|
| Item novo na barra / no tooltip | 02 (contagem de itens, grade, tooltip), 03 (caixinhas e ordem); 08 se for de progresso; 01 se for destaque |
| Opção nova no menu (abas Barra / Geral / Ferramentas) | 03 |
| Alarmes | 04 · Janela de saques: 05 · Avisos (aba Avisos do menu) / histórico: 06 |
| Aparência (escala, fundo, formato, botões rápidos) | 07 (e 02 se mudar o formato da barra) |
| Resumo da sessão (textos no chat) | 09 |
| Tarefas (janela, item, aviso) | 10 |
| Metas, metas de farm e diário de missões (item e tooltip de progresso) | 08 (e 02/03 pela contagem de itens) |
| Masmorras e raides (item, resumo, janela) | 11 (e 02/03 pela contagem de itens) |
| Missões concluídas (janela, item, tooltip) | 12 (e 02/03 pela contagem de itens) |
| Várias barras e perfis por personagem | 13 |
| Ouro/descanso dos personagens, Pedra de Regresso, instâncias salvas | 14 |
| De onde vem o XP e o ouro (tooltips) | 15 (e 09 pelo resumo) |
| Janela de chat do Farol e `/farol diagnostico` | 16 |
| Botão do minimapa e cores para daltonismo | 17 |
| Bloco de notas (janela, item, tooltip) | 18 (e 02/03 pela contagem de itens) |
| Itens guardados (janela, lembretes, tooltip do item) | 19 (e 02/03 pela contagem de itens) |
| Central do Farol (estilo detalhado: moldura, barra lateral, cartões) | 20 |
| Central: páginas Profissões e Personagens (e esquecer personagem) | 21 |
| Central: Tarefas, Anotações e Guardados em cartões | 22 |
| Central: Metas, Missões concluídas e Masmorras em cartões | 23 |
| Central: Saques, Alarmes e Avisos em cartões; alça de tamanho | 24 |
| Central: Configurações em cartões | 25 |
| Janelinhas de aviso e de alarme no visual da Central | 26 |
| Registro de combate (janela / seção Combates) | 27 |
| Primeiros passos (página da Central) | 28 |
| Esquecer personagem (X, confirmação, Desfazer, sugestão dos 90 dias) | 29 |
| Linha do tempo (janela / seção da Central) | 30 |
| Onde está o item (janela / seção da Central, linha no tooltip) | 31 |
| Busca na Central (caixa no topo, página de resultados) | 32 |
| Reputações (janela / seção da Central) | 33 |
| Correio (janela / seção da Central) | 34 |
| Receitas (janela / seção da Central, linha "Sabe fazer") | 35 |
| Central: lateral recolhida (e topo/rodapé de todas as telas da Central: 20–36) | 36 |
| Visual novo da Central (prévia: cartões arredondados, Início em 2/3/4 colunas) | 37 |
| Visual novo nas outras telas da Central (painéis, botões, interruptores, caixas de texto) | 38 |
| Do que preciso para fabricar (materiais na janela Receitas, "Fabricar" no Início, "Usado em") | 39 |
| Sua semana (cartão da Início, `/farol semana`) | 40 |
| Lista de compras (seção da Central, linha no cartão Metas, `/farol compras`) | 41 |
| Quem jogar agora (cartão da Início, `/farol quem`) | 42 |
| Recordes pessoais (cartão da Início, `/farol recordes`, aviso de novo recorde) | 43 |
| Checklist da semana (seção da Central, `/farol checklist`, linha na Início) | 44 |
| Profissões da conta (seção da Central, `/farol profissoes`, metas no cartão Metas) | 45 |
| Copiar configurações (janela Exportar/Importar, botão em Configurações › Geral) | 46 |
| Para onde vai o ouro (seção Gastos da Central, `/farol gastos`, linha no tooltip do ouro) | 47 |
| Central mais fácil (lateral enxuta, "+ Mais funções", marca "nova", "?" das seções) | 48 |
| Início do seu jeito (cartões vazios finos, Editar Início) | 49 |
| Início do seu jeito: todos os cartões na grade, ligar pelo Editar Início | 50 |
| Ajuda curta, "Você quis dizer...?" e página Comandos | 51 |
| O que você quer do Farol? (objetivos e prévia na página Funções; também 28) | 52 |
| Sua barra (aba Itens da barra da Central: lista, Adicionar item; também 25) | 53 |
| Seus avisos (aba Avisos da Central: lista, Ver exemplo, Adicionar aviso; também 25) | 54 |
| A barra leva ao lugar (clique num item da barra, linha no tooltip) | 55 |
| Configurações mais simples (aba Geral da Central por assunto; também 25) | 56 |
| Telas irmãs juntas (abas de Profissões, Tarefas e Ouro e progresso na Central) | 57 |
| Funções por assunto (página Funções da Central; também 28) | 58 |
| Tooltip mais curto (item, Shift e fundo da barra; também 02 e 55) | 59 |
| Ficha do personagem (clicar num personagem na Central) | 60 |
| Ficha do item (clicar num item na Central) | 61 |
| Botão Voltar no cabeçalho da Central | 62 |
| Nomes que abrem a ficha (linha embaixo do nome) | 63 |
| Teclas da Central e da Busca (atalhos, linha em Configurações › Geral › Central) | 64 |
| Desempenho (seção da Central, `/farol desempenho`) | 65 |
| Novidades (página da Central, faixa na Início; o botão em Funções também em 28) | 66 |

As imagens saem idênticas quando não mudam (o gerador é determinístico): suba no CurseForge só as que mudaram
e apague lá as versões antigas.

**Vídeo do YouTube** (`assets/video/`, o único desde a 3.35: o de 60 s foi retirado; ~2,5 min, 1920×1080, narrado em
inglês com o Piper, legendas EN/PT; mesmas regras das imagens: selo "Illustration · Ilustração", nomes genéricos, nada
da Blizzard): passeio pela Central em 12 cenas
(`youtube.py`: `SCENES`/`NARRATION_PT`, telas em `LAYERS` vindas do `make_pages.py`, ações em `ACTS`; `youtube.js`
desenha o quadro). Ao mudar uma tela da Central, a cena correspondente muda junto (os desenhos são os das imagens).
Comandos no `assets/video/README.md`. **Vídeo da Central moderna (3.59, `modern.py`):** 13 cenas (~2,7 min) com a
Central moderna e as funções da 3.36 à 3.59, telas no estilo do `make_newlook.py`, mesmo motor (`youtube.js` também
vira interruptores e digita texto) e `FAROL_VIDEO=modern` no `youtube_audio.py`; o `test_toc` confere as tabelas de cenas.
**Vídeo das novidades (3.65, `news.py`):** 8 cenas (~2 min) com as funções da 3.60 à 3.65 (Sua semana, Lista de
compras, Quem jogar agora, Recordes, Checklist, medição); importa o `modern.py` (desenhos; `modern.render(nome, ...)`
grava o HTML, só roda no `__main__`) e usa `FAROL_VIDEO=news`. Próximo vídeo de novidades: copie o `news.py`.
`.html`/`.mp4`/prévias não são versionados.

## GitHub econômico (plano grátis)

O dono usa o plano **grátis** do GitHub e não tem verba para pagar mais. Nos repositórios **privados**, o GitHub
Actions tem uma cota por mês (2.000 minutos e 0,5 GB de armazenamento); nos públicos, os runners padrão são grátis.
Toda mudança em workflow, Dependabot ou arquivos versionados segue estas regras:

- **Gatilhos:** `push` só na `main` (`branches: [main]`) + `pull_request` + `workflow_dispatch` se precisar.
  Nunca `push` em todas as branches: o pull request já roda os mesmos testes.
- **`concurrency`** em todo workflow, cancelando a execução antiga nos pull requests
  (`cancel-in-progress: ${{ github.event_name == 'pull_request' }}`).
- **`paths-ignore`** para o que o workflow não testa (`**.md`, `docs/**` e pastas de outros projetos).
- **Artifacts:** só quando alguém vai baixar (execuções da `main` ou rodadas à mão), sempre com `retention-days`
  de no máximo 7. Pull request só testa, não guarda nada.
- **Agendamentos (`schedule`):** no máximo uma vez por mês.
- **Dependabot:** `groups` para juntar atualizações (pacotes que andam juntos num PR só); intervalo mensal, exceto
  as dependências do servidor, que podem ser semanais.
- **Cache** (`cache:` do `actions/setup-*`) pode usar: tem cota própria e não conta nos 0,5 GB.
- **Nada de arquivo grande no git:** vídeos, builds, ZIPs e exportações ficam no `.gitignore`. Use Releases, Drive ou
  itch.io para eles.
- **Publicar sites e jogos** no Cloudflare Pages ou itch.io, não por Actions em repositório privado.
- **Rodar os testes no computador antes do push**, para o GitHub só confirmar.
- Antes de criar um workflow novo, pergunte ao dono se ele é mesmo necessário, e diga quanto ele gasta.
