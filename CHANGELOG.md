# Changelog

All notable changes to Farol. Versions follow the `## Version:` line of the `.toc` files.

## 3.89.0 — What's new page
- New **What's new** page in the hub: every new thing in Farol, newest first, with its name, one sentence, the version and what you
  can do: **Turn on**, **See**, or a note that it already works.
- After an update, a strip at the top of Home says how many new things there are, with **See what's new** and **Dismiss**. It goes
  away when you click either one.
- Shorter chat: after an update there is one line instead of the whole list. `/farol news` opens the page; `/farol news all` still
  lists everything in the chat.
- Separate windows: the chat shows the 5 latest ones.
- The page also opens from a button in Features and from the search. Nothing turns on by itself.
- PT: página nova **Novidades** na Central: tudo o que mudou no Farol, do mais novo ao mais antigo, com o nome, uma frase, a versão
  e o que dá para fazer (**Ligar**, **Ver** ou "já funciona"). Depois de atualizar, uma faixa no alto da Início diz quantas
  novidades há, com **Ver novidades** e **Dispensar**; ela some ao clicar em um dos dois. Chat mais curto: uma linha depois de
  atualizar; `/farol novidades` abre a página e `/farol novidades tudo` lista tudo no chat. Com janelas soltas, o chat mostra as
  5 mais recentes. A página também abre por um botão em Funções e pela Busca. Nada liga sozinho.

## 3.88.0 — Performance screen
- New **Performance** screen, off by default: how the game is running in this session, in cards.
- **Smoothness**: FPS now, average, lowest and a graph of the last 5 minutes. **Freezes**: when, how long and where (fight,
  dungeon, city, open world). **Connection**: now, average and peak. **Addons**: the heaviest ones by memory and, when the
  game tells it, by share of the time.
- A plain-words diagnosis at the top. It is an estimate, and the screen says so.
- Temperature and usage of your processor and graphics card are not there: the game doesn't tell them to any addon.
- With it on, clicking FPS, latency or memory on the bar opens the screen. Turn it on in Features > General or with
  `/farol performance on`.
- Farol only reads and shows: no game setting is changed, the measurements are not saved and nothing is sent.
- PT: tela nova **Desempenho** (desligada): como o jogo está rodando nesta sessão. Fluidez (FPS agora, média, mínimo e gráfico
  dos últimos 5 minutos), Travadas (quando, quanto tempo e onde), Conexão (agora, média e pico) e Addons (os que mais pesam em
  memória e, se o jogo informar, em tempo), com um diagnóstico em palavras simples no alto — uma estimativa, dito na tela.
  Temperatura e uso do processador e da placa de vídeo não aparecem: o jogo não informa isso a nenhum addon. Com ela ligada,
  clicar no FPS, na latência ou na memória da barra abre a tela. Ligue em Funções > Geral ou com `/farol desempenho ligar`. O
  Farol só lê e mostra: não muda configurações do jogo, não salva as medições e não envia nada.

## 3.87.0 — Keys for the hub and the search
- Two new key bindings in Esc > Options > Keybindings > AddOns > Farol: **Open the hub** (the same key closes it) and
  **Search the hub** (opens the hub with the cursor already in the search box).
- Farol sets no key: you choose them in the game's options. The keys only open and close Farol screens.
- Settings > General > Hub shows the keys you chose, and the tooltip of the minimap button shows the hub key.
- With separate windows, the first key opens Farol's menu and the second one says in your chat that the search is in the hub.
- Nothing new is saved or sent.
- PT: duas teclas de atalho novas em Esc > Opções > Teclas de atalho > AddOns > Farol: **Abrir a Central** (a mesma tecla
  fecha) e **Buscar na Central** (abre com o cursor já na caixa de busca). O Farol não define nenhuma tecla: você escolhe nas
  opções do jogo, e elas só abrem e fecham telas do Farol. As teclas escolhidas aparecem em Configurações > Geral > Central
  e a da Central também no tooltip do botão do minimapa. Com janelas soltas, a primeira tecla abre o menu do Farol e a segunda avisa no seu chat que
  a busca fica na Central. Nada novo é salvo nem enviado.

## 3.86.0 — Names that open the sheet
- In the hub, **a name with a thin line under it opens its sheet** when you click it.
- Items: Recent loot, Mail, Kept items, Farm goals and the materials in Recipes open the **item sheet**.
- Characters: Mail, Weekly checklist and Account professions open the **character sheet**.
- The same line now marks the names that already opened a sheet (Where is the item, Shopping list, Characters, hub search,
  Who to play next).
- Item names keep their rarity color, and the tooltip adds "Click: open the sheet". **Back** returns to where you were.
- Clicking the rest of the row does what it did before (open the letter, edit the kept item, create the profession goal),
  and Shift + click in Recent loot still puts the link in your chat box.
- Separate windows do not change. Nothing new is saved or sent.
- PT: na Central, **nome com uma linha fina embaixo abre a ficha** com um clique. Itens: Últimos saques, Correio, Guardados,
  Metas de farm e os materiais das Receitas. Personagens: Correio, Checklist da semana e Profissões da conta. A mesma linha
  marca os nomes que já abriam a ficha (Onde está o item, Lista de compras, Personagens, Busca e Quem jogar agora). O nome do
  item continua com a cor da raridade, o tooltip ganha "Clique: abrir a ficha" e o **Voltar** leva de volta à tela de antes.
  Clicar no resto da linha faz o mesmo de sempre (abrir a carta, editar o item guardado, criar a meta de profissão), e
  Shift + clique nos saques continua colocando o link na sua caixa de chat. As janelas soltas não mudam. Nada novo é salvo
  nem enviado.

## 3.85.0 — Back button in the hub
- One **Back** button, always in the same place: in the hub header, next to the title. It says where it goes ("< Shopping
  list", "< Soft Leather").
- It goes back **step by step** (the last 10), and the screen comes back as it was: the item or character that was open,
  the search text, the filter of the list and the settings tab.
- It only shows when there is somewhere to go back to. Picking a screen on the side bar, or Home, starts a new path.
- In the item sheet, **click a character's name** to open their sheet.
- It replaces the "< Back" of the item sheet, the "< All" of the character sheet and "Back to Features" of the Commands
  page. To see all your characters, click Characters on the side bar.
- In a very narrow hub, the section header no longer cuts the title.
- Separate windows do not change. The path is kept only until you log out or reload: nothing is saved or sent.
- PT: **botão Voltar na Central**, sempre no mesmo lugar (no cabeçalho, ao lado do título), dizendo para onde vai ("< Lista
  de compras", "< Couro Macio"). Volta **passo a passo** (os últimos 10) e a tela volta como estava: item ou personagem
  aberto, texto da busca, filtro da lista e aba das Configurações. Só aparece quando há para onde voltar; escolher uma tela
  na lateral, ou a Início, começa um caminho novo. Na ficha do item, **clicar no nome de um personagem** abre a ficha dele.
  Ele substitui o "< Voltar" da ficha do item, o "< Todos" da ficha do personagem e o "Voltar às Funções" da página
  Comandos; para ver todos os personagens, clique em Personagens na lateral. Numa Central muito estreita, o cabeçalho não
  corta mais o título. As janelas soltas não mudam. O caminho fica só até você sair ou recarregar: nada é salvo nem enviado.

## 3.84.0 — Item sheet
- In the hub, **click an item** to see everything Farol noted about it on one screen: where it is, who can make it, which
  recipes use it, your farm goal, whether it is kept for later and the shopping list. A line at the top sums it up.
- Open it from Where is the item, from the hub search and from the Shopping list; "< Back" returns to where you were.
- **Create goal** and **Keep this item** right there, only when you click. A card whose feature is off offers "Turn on".
- Separate windows keep the list of characters under the item, as before.
- No new side bar entry; no new kind of saved data and nothing sent. Farol never buys, sells or moves items.
- PT: **ficha do item**: na Central, clique num item e veja numa tela só o que o Farol anotou dele: onde está, quem sabe
  fazer, em que receitas é usado, a sua meta de farm, se está guardado e a lista de compras. Uma linha no topo resume.
  Abre por Onde está o item, pela Busca e pela Lista de compras; "< Voltar" volta para onde você estava. Dá para **criar
  meta** e **guardar o item** ali mesmo, só com o seu clique. Cartão de função desligada oferece "Ligar". As janelas soltas
  continuam com a lista de personagens embaixo do item. A lateral não ganha botão, nenhum tipo novo de dado é salvo e nada
  é enviado. O Farol nunca compra, vende ou move itens.

## 3.83.0 — Character sheet
- In the hub, **click a character** to see everything Farol noted about it on one screen: what is waiting, rest and
  Hearthstone, professions, mail, tasks, saved instances and items. Arrows go to the next character; "< All" goes back.
- Open it from Characters, from the hub search and from the Who to play next card.
- A card whose feature is off says so and offers "Turn on"; nothing turns on by itself.
- "See its items" opens Where is the item with only that character's items ("Show everyone" goes back).
- Characters list: very long names, places and saved instances end in "..." instead of running over other text.
- No new side bar entry; nothing new is saved or sent.
- PT: **ficha do personagem**: na Central, clique num personagem e veja numa tela só o que o Farol anotou dele: o que está
  esperando, descanso e Pedra de Regresso, profissões, correio, tarefas, instâncias salvas e itens. As setas trocam de
  personagem e "< Todos" volta para a lista. Também abre pela Busca e pelo cartão Quem jogar agora. Cartão de função
  desligada diz isso e oferece "Ligar"; nada liga sozinho. "Ver os itens dele" abre o Onde está o item só com os itens
  daquele personagem. Na lista, nomes muito compridos terminam em "..." em vez de passar por cima de outro texto. A lateral
  não ganha botão, e nada novo é salvo ou enviado.

## 3.82.0 — Polish
- **Appearance** window in four cards in the Modern hub: Size, Layout, Buttons and tooltip, Hide the bar. Same options, with
  the hub's switches and buttons. The Classic hub and separate windows keep the usual window.
- Easier to read: rare items in a **lighter blue** in the Farol windows, more room between titles and numbers (Goals, Runs,
  Loot, Warnings, Completed quests) and rounded cards in Settings too (Modern hub).
- Clearer texts: with the hub on, messages say "Settings > Warnings", the name on the screen; empty boxes in Completed quests,
  Goals and Alarms have a hint inside.
- **Repeated warnings** in a row, on the same day, share one line in the history: "... (3x)". Nothing saved changes.
- The status at the top of the Alarms screen changes at once (it could take 5 seconds).
- PT: janela **Aparência** em quatro cartões na Central moderna (Tamanho, Formato, Botões e tooltip, Esconder a barra), com as
  mesmas opções; na Central clássica e nas janelas soltas ela continua a de sempre. Itens raros em **azul mais claro** nas
  janelas do Farol, mais espaço entre títulos e números e cartões arredondados também nas Configurações (Central moderna).
  Com a Central ligada, as mensagens dizem "Configurações > Avisos", o nome que está na tela; os botões que apagam dados
  dizem sempre **"Apagar"** (os comandos aceitam "limpar" e "apagar") e os interruptores dizem **"Ligado/Desligado"**. As
  caixas vazias de Missões concluídas, Metas e Alarmes têm um texto-guia. **Avisos repetidos** e seguidos, no mesmo dia,
  viram uma linha só no histórico: "... (3x)"; nada salvo muda. O estado no alto da tela Alarmes muda na hora.

## 3.81.0 — Easier to read warnings
- In the hub, warnings about several things now show **one line per item**, with its icon and number: professions at the
  training limit, lower-rank spells, ammo and reagents, characters with full rested XP and goals reached. The title counts
  them and the tip stays below. Up to 5 lines; the rest becomes "+ N", with the whole list on hover.
- In the **Modern hub**, the warning and alarm popups get the hub's look: rounded frame, its buttons ("Remind" and "Stop"
  in gold) and, with several warnings, each one in its own block with the buttons below the text.
- The Classic hub keeps its frame and buttons; separate windows, chat, history, sound and when each warning appears are
  the same.
- PT: na Central, avisos com vários itens agora mostram **uma linha por item**, com ícone e número: profissões no máximo do
  treinamento, magias de grau antigo, munição e reagentes, personagens com descanso cheio e metas alcançadas. O título traz
  a contagem e a dica fica embaixo. Até 5 linhas; o resto vira "+ N", com a lista inteira ao passar o mouse. Na **Central
  moderna**, as janelinhas de aviso e de alarme ganham o visual da Central: cantos arredondados, os botões dela ("Lembrar"
  e "Parar" em dourado) e, com vários avisos, cada um no seu bloco, com os botões embaixo do texto. A Central clássica
  mantém a moldura e os botões; janelas soltas, chat, histórico, som e quando cada aviso aparece continuam iguais.

## 3.80.3 — Fix a day with wrong gold
- New in the Timeline: when the gold noted on a day does not match the account balance, a notice at the top shows both
  numbers, with **Fix** (asks first), **Ignore** and **Undo**. It repairs days saved with a false gain or loss by versions
  up to 3.80.1. Only "Other" of that day changes, and the daily gold record if it came from it. Nothing changes by itself,
  and the notice only appears when there is a day to check (it needs an earlier noted day to compare with).
- Fixed: while the game had not answered the gold yet (loading screen), the account gold could leave the current character
  out for a few seconds.
- PT: novo na Linha do tempo: quando o ouro anotado num dia não bate com o saldo da conta, um aviso no alto mostra os dois
  valores, com **Corrigir** (pergunta antes), **Ignorar** e **Desfazer**. Conserta dias gravados com ganho ou gasto falso
  por versões até a 3.80.1. Só muda "Outros" daquele dia, e o recorde de ouro por dia se ele veio de lá. Nada muda
  sozinho, e o aviso só aparece quando há um dia a conferir (precisa de um dia anterior anotado para comparar). Corrigido
  também: enquanto o jogo não informava o ouro (tela de carregamento), o ouro da conta podia ficar alguns segundos sem o
  personagem atual.

## 3.80.2 — Gold and display fixes
- Fixed: **wrong gold** in dungeon runs and in the timeline. On loading screens the game can answer "0 gold" for a moment,
  and the whole wallet was counted as a gain or a loss. Farol now keeps the last good reading and accepts 0 only after 5
  seconds in a row. Values already saved by older versions are not changed.
- Fixed: the timeline chart draws gains and spending on the same scale (a big loss could look smaller than a small gain).
- Fixed: Fights showed "0 of 0 hits" when the game did not report the hits; it now shows "--", and hits whose amount is
  blocked are counted.
- Fixed: rested XP on the Home page goes up to 150% (it stopped at 100%).
- Fixed: missing icons (personal records and search results) and empty squares in Fights and on the note "Done" button.
- Fixed: cut texts — character and place in "Where is the item", item names over 40 letters, the "next" column in
  Reputations and the Hearthstone place on the Home page.
- `/farol diagnostic` now shows how many 0 gold readings were ignored and, with the combat log on, the hits reported.
- PT: corrigido o **ouro errado** nas masmorras e na linha do tempo: na tela de carregamento o jogo pode responder "0 de
  ouro" por um instante, e a carteira inteira virava ganho ou gasto. O Farol agora mantém a última leitura e só aceita 0
  depois de 5 segundos seguidos. Valores já gravados por versões antigas não mudam. Corrigidos também: gráfico da linha do
  tempo com ganhos e gastos na mesma escala; Combates mostra "--" (e não "0 de 0") quando o jogo não informa os golpes, e
  conta golpes com o valor bloqueado; descanso até 150% na Início; ícones que faltavam (recordes e Busca) e quadradinhos
  vazios (Combates e botão "Concluída" das anotações); textos cortados em Onde está o item, Reputações e Início. O
  `/farol diagnostico` mostra quantas leituras de 0 foram ignoradas e, com o registro de combate ligado, os golpes
  informados.

## 3.80.1 — Easier to read gold buttons
- Fixed: in the Modern hub, the text of selected (gold) buttons looked blurry. The game's font shadow is now off there, the
  text is darker and the gold is lighter. Applies to every tab and button of the hub.
- Fixed: a selected button could show grey text on gold (groups with nothing to add, sections that are off).
- Fixed: on the Warnings tab, the small progress bar stayed in the middle of the screen when the hub was enlarged; it now
  stays in the footer, next to "N of 17 warnings on".
- PT: corrigido o texto borrado dos botões selecionados (dourados) da Central moderna: sem a sombra da fonte do jogo, com
  texto mais escuro e dourado mais claro, em todas as telas. Corrigido o texto cinza em botão dourado. Corrigida a
  barrinha da aba Avisos, que ficava solta no meio da tela com a Central aumentada; agora fica no rodapé.

## 3.80.0 — Shorter tooltip
- Hovering an item on the bar now shows **the item's name, its data and one hint line** ("Click: open Characters · Shift:
  more") instead of up to five lines of fixed instructions. The data of each item did not change.
- **Shift on an item** explains what it shows and lists the instructions (click, drag, right-click, help).
- **The edge of the bar** now shows a short summary — gold, XP, bags, durability and the next reset. Hold Shift there to see
  everything at once.
- For everyone (approved by the owner). If you ticked **Full tooltip** in Appearance, you still see everything on every item.
- Fixed: an XP reading the game blocked showed "Max level" in the tooltip; it now shows "--".
- PT: parar o mouse num item da barra agora mostra **o nome do item, os dados dele e uma linha de instrução** ("Clique:
  abrir Personagens · Shift: mais"), no lugar de até cinco linhas fixas. Os dados de cada item não mudaram. **Shift no
  item** explica o que ele mostra e lista as instruções (clique, arrastar, clique direito, ajuda). **A borda da barra**
  mostra um resumo curto — ouro, XP, bolsas, durabilidade e o próximo reset; com Shift, ela mostra tudo de uma vez. Quem
  marcou **Tooltip completo** em Aparência continua vendo tudo em qualquer item. Corrigido: XP que o jogo bloqueou aparecia
  como "Nível máximo" no tooltip; agora aparece "--".

## 3.79.0 — Features by subject
- The **Features** page used to show all 24 features at once, grouped by where they appear. Now it has five subjects on the
  left — **Characters, Progress, Gold, Fights, Day to day** — and shows only the features of the one you pick. Each subject
  says how many are on ("Gold · 1 of 3").
- Every feature now has a **whole sentence** that says what it does, **where it appears** (on the bar, in the hub, on Home,
  warning on screen, in chat...) and, when it is on and has a screen, an **Open** button.
- Clicking a feature in Search opens its subject.
- For everyone (approved by the owner). No feature was removed and nothing turns on or off when you update; the goals ("What
  do you want from Farol?"), the preview and Undo work as before.
- PT: a página **Funções** mostrava as 24 funções de uma vez, separadas por onde aparecem. Agora são cinco assuntos à
  esquerda — **Personagens, Progresso, Ouro, Lutas, Dia a dia** — e só as funções do assunto escolhido. Cada assunto diz
  quantas estão ligadas ("Ouro · 1 de 3"). Cada função tem uma **frase inteira** do que faz, **onde aparece** (na barra, na
  Central, na Início, aviso na tela, no chat...) e, ligada e com tela própria, o botão **Abrir**. Clicar numa função na
  Busca abre no assunto dela. Nenhuma função foi retirada e nada liga ou desliga ao atualizar; os objetivos, a prévia e o
  Desfazer continuam iguais.

## 3.78.0 — Sister screens together
- In the hub, screens about the same subject now share **one side bar entry, with tabs at the top of the screen**:
  **Professions** (This character · All characters · Recipes · Shopping list), **Tasks** (This character · All characters)
  and **Gold and progress** (Timeline · Spending). The full side bar goes from 24 to 19 entries.
- The tab of a feature that is off is dimmed: it opens, explains itself and shows the button to turn it on. Opening it
  never turns it on. Each entry opens the last tab you used in the session.
- Search, commands, clicks on the bar and Home cards still open the right tab directly.
- For everyone (approved by the owner). No screen or feature was removed, nothing turns on or off when you update, and
  your saved data stays the same. With the hub at its usual size, these screens are drawn about 5% smaller to make room for
  the tabs. Separate windows did not change.
- PT: na Central, telas do mesmo assunto agora dividem **um botão na lateral, com abas no alto da tela**: **Profissões**
  (Este personagem · Todos os personagens · Receitas · Lista de compras), **Tarefas** (Este personagem · Todos os
  personagens) e **Ouro e progresso** (Linha do tempo · Gastos). A lateral completa cai de 24 para 19 botões. Aba de
  função desligada fica apagada e, ao abrir, explica e mostra o "Ligar" (abrir nunca liga). Cada botão abre na última aba
  usada na sessão. Busca, comandos, clique na barra e cartões da Início continuam indo direto à aba certa. Nenhuma tela ou
  função foi retirada e nada liga ou desliga ao atualizar. Com a Central no tamanho de sempre, essas telas ficam cerca de
  5% menores para dar lugar às abas. As janelas soltas não mudaram.

## 3.77.0 — Simpler Settings
- **Settings › General** in the hub now has five subjects — Appearance, Language and chat, Bar and buttons, Hub, Profiles
  and data — and shows only the options of the one you pick, **each with a sentence that says what it does**.
- The **Tools** tab left the hub's Settings (approved by the owner): the side bar and "+ More features" already lead to
  every section. Separate windows keep the usual menu, Tools tab included.
- "Forget characters" is only in Profiles and data, in red, and still asks for a second click.
- Search opens the right subject, and now also finds "Full side bar" and "Copy settings".
- No option was removed; nothing turns on, turns off or changes value when you update.
- PT: **Configurações › Geral** na Central agora tem cinco assuntos — Aparência, Idioma e chat, Barra e botões, Central,
  Perfis e dados — e mostra só as opções do escolhido, **cada uma com uma frase do que faz**. A aba **Ferramentas** saiu da
  Central (a lateral e o "+ Mais funções" já levam a tudo); as janelas soltas continuam com ela. "Esquecer personagens" fica
  só em Perfis e dados e continua pedindo um segundo clique. A Busca abre no assunto certo e agora também acha "Lateral
  completa" e "Copiar configurações". Nenhuma opção foi retirada e nada muda de valor ao atualizar.

## 3.76.0 — The bar takes you there
- **Left-click an item on the bar** to open the screen that explains it: quests, professions, reputation, goals, tasks,
  notes, kept items, dungeons, alarms (clock), where is the item (bags, junk) and characters (gold; Spending or the
  Timeline if you use them). Durability, ammo and Hearthstone open their warning. Click again to close.
- The item's tooltip says where the click goes. Items without a screen of their own (FPS, latency, zone...) have no click.
- In combat nothing opens. Dragging the bar and right-clicking work as before; a section that is off opens without
  turning on. With separate windows it opens the item's window, when it has one.
- On for everyone (approved by the owner); turn it off in **Settings › General**: "Clicking an item opens its screen".
- PT: **clique com o botão esquerdo num item da barra** para abrir a tela que explica aquele número; clique de novo para
  fechar. O tooltip diz para onde o clique leva. Em combate nada abre; arrastar e o clique direito continuam iguais, e
  nenhuma função é ligada. Vem ligado para todos; desligue em **Configurações › Geral**: "Clicar num item abre a tela
  dele".

## 3.75.0 — Your warnings
- **Settings › Warnings** in the hub opens on **Warnings on**: only the warnings that are on, with the number to edit
  right there and an X to turn it off (approved by the owner, for everyone). **Undo** brings it back with the same limits.
- **See example** opens the real popup of each warning with your own limit, marked "(example)" and never in the history.
- **+ Add warning**: the warnings that are off, by group, each saying when it appears.
- **See all warnings** keeps the usual screen one click away. Search and the gears of the bar items open the right place.
- The ammo and reagent warning now has its own icon and the critical stripe in the hub's popup.
- No warning turns on or off when you update; limits, separate windows and saved data stay the same.
- PT: **Configurações › Avisos** na Central abre em **Avisos ligados**: só os que estão ligados, com o número ali mesmo e
  X para desligar (com **Desfazer** e os mesmos limites). **Ver exemplo** mostra a janelinha de cada aviso, fora do
  histórico. **+ Adicionar aviso** traz os desligados, por grupo, dizendo quando aparecem; **Ver todos os avisos** traz a
  tela de sempre. O aviso de munição e reagentes ganhou ícone próprio. Nada liga ou desliga ao atualizar e nada novo é salvo.

## 3.74.0 — Your bar
- **Settings › Bar items** in the hub opens on **On your bar**: only the items that are on, in the bar's order, with
  arrows to reorder, an X to take off and the gear to set up (approved by the owner, for everyone).
- **+ Add item**: the items that are off, by group, each with one sentence. The added item goes to the end of the bar.
- **Right now**: a line with what the items read at the moment. **Undo** puts the last item you took off back in its place.
- **See all items** keeps the 31 checkboxes one click away. Search opens an item where it is: in the list or in Add item.
- Your bar does not change when you update; the Order window, separate windows and saved data stay the same.
- PT: **Configurações › Itens da barra** na Central abre em **Na sua barra**: só os itens ligados, com setas para a
  ordem, X para tirar (com **Desfazer**) e engrenagem. **+ Adicionar item** mostra os desligados por grupo, com uma frase
  cada; **Ver todos os itens** traz as 31 caixinhas de sempre. Nada muda na sua barra ao atualizar e nada novo é salvo.

## 3.73.0 — What do you want from Farol?
- The **Features** page starts with five choices: **Level up**, **Make gold**, **Many characters**, **Dungeons, fights**
  and **Just the basics** (the old "Turn on the recommended", approved by the owner). A click shows a preview with what
  each feature does and what is already on; uncheck what you don't want and confirm.
- It only turns things on, choices add up and **Undo** puts back just what that choice changed. Undo now also restores
  the ammo and reagent warnings one by one, if only one of them was on.
- `/farol focus [level|gold|characters|dungeons|basic|undo]`; `/farol focus` alone only lists the choices.
- Nothing turns on by itself; the 24 switches are the same.
- PT: a página **Funções** começa com **O que você quer do Farol?**: **Subir de nível**, **Juntar ouro**, **Vários
  personagens**, **Masmorras e lutas** e **Só o básico** (o antigo "Ligar o recomendado"). O clique mostra a prévia; dá
  para desmarcar, confirmar e desfazer. Também `/farol objetivo [nivel|ouro|personagens|masmorras|basico|desfazer]`.

## 3.72.0 — Short help, commands easy to find
- **Short help for everyone** (approved by the owner): `/farol help` shows the 5 essential commands and the subjects
  instead of more than 50 lines. `/farol help bar|characters|progress|items|day|general` lists one subject,
  `/farol help all` the full list, `/farol help <command>` explains one command.
- **Commands page** in the hub: one card per subject, each command with its explanation. Opens from the new **Commands**
  button in Features or with `/farol hub commands`; no new section in the side bar.
- **Did you mean...?**: an unknown command suggests the closest one (typos, accents, beginnings). It only suggests and
  never runs anything. A known command with the wrong options shows how to use it.
- `/farol ?` shows the help and `/farol 123` answers in chat; both used to show or hide the bar by accident.
- PT: **Ajuda curta para todos** (aprovado pelo dono): `/farol ajuda` mostra o essencial; `/farol ajuda <assunto>`,
  `/farol ajuda tudo` e `/farol ajuda <comando>` mostram o resto. Página **Comandos** na Central (botão em Funções ou
  `/farol central comandos`). **"Você quis dizer...?"** quando o comando não existe: só sugere, nunca executa.
  `/farol ?` e `/farol 123` não escondem mais a barra sem querer. Os comandos de antes continuam iguais.

## 3.71.0 — Home your way, every card
- **One grid for every Home card**: Your week, Who to play next, Personal records and Characters and professions join the
  other six. In **Edit Home** they have a switch and arrows too, so any card can come first. The order saved in 3.70
  stays; the others come after it. In the classic hub the bottom strip is gone (3 rows of 3 cards).
- **Turn features on from Edit Home**: the cards of features that are off (Your week, Who to play next, Records) show
  there marked **Off**; the switch turns the feature on. Nothing turns on by itself.
- **Slim when empty** also for these three (no days recorded, nobody waiting, no records yet).
- **Classic hub limit**: its size is fixed, with room for 9 full-size cards. With all 10, the last one in your order stays
  out and Edit Home marks it "No room: hide another". The modern hub grows to fit them all.
- PT: **Uma grade só para todos os cartões da Início**: Sua semana, Quem jogar agora, Recordes e Personagens e profissões
  também têm interruptor e setas no **Editar Início**. As funções desligadas aparecem lá como **Desligado** e o
  interruptor liga ali mesmo (nada liga sozinho). Vazios, esses cartões também ficam finos. Na Central clássica cabem 9
  cartões inteiros: com os 10, o último da ordem fica de fora e o Editar Início avisa qual. A ordem salva na 3.70 vale.

## 3.70.0 — Home your way
- **Slim empty cards** (approved by the owner, for everyone): a Home card with nothing to show (no goals yet; no
  dungeon and no alarm) becomes a slim line with what to do, two per spot, after the cards that have something. It
  comes back to full size by itself. Prefer the old Home: **Edit Home > Full-size empty cards** or
  `/farol hub home full` (`slim` goes back).
- **Edit Home** (top right of the session card): a switch on each card to show or hide it, arrows to change the order
  (Characters and professions can be hidden), **Back to default**. Nothing is deleted; only the card leaves the screen.
  Works in the classic and the modern hub. `/farol hub home edit|default`.
- Saved: `homeCards = { hide, order }` (only the known cards, each once) and `homeFull` (boolean), validated on load.
- PT: **Cartões vazios finos** (aprovado pelo dono, para todos): cartão da Início sem nada para mostrar (sem metas; sem
  masmorra nem alarme) vira uma linha fina com o que fazer, dois por lugar, depois dos que têm conteúdo, e volta sozinho
  quando tiver algo. **Editar Início** (canto do cartão da sessão): interruptor para mostrar/esconder cada cartão, setas
  para mudar a ordem, **Voltar ao padrão** e **Cartões vazios inteiros** (a Início de antes). Nada é apagado.
  `/farol central inicio editar|padrao|cheios|finos`.

## 3.69.0 — Easier hub
- **Compact side bar** (approved by the owner, for everyone): the sections of features that are off (timeline,
  completed quests, reputations, mail, recipes, shopping list, combat, checklist, account professions, spending) leave
  the hub's side bar. A single **"+ More features (N)"** button lists them and opens the Features page. A fresh install
  sees 13 sections instead of 23. The section you have open never hides, and Search, commands and the Features page
  still reach everything. Turning a feature on brings its section back with a **"new"** mark for 3 days or until you
  open it. Prefer it as before? **Settings > General > Full side bar** or `/farol hub sidebar all|compact`.
- **Getting started is now "Features"**: the one place to discover and turn on features (`/farol hub features`; `start`
  still works).
- **"?" next to every section title**: two or three sentences on what the screen shows, where the data comes from and
  whether it is an estimate (tooltip only, no space taken).
- Empty Home cards (goals, tasks) say what to do: "Click here to create one."
- Saved: `hubAllNav` (boolean) and `navNew` (section → time, only known sections, the last 3 days), validated on load.
- PT: **Lateral enxuta** (aprovada pelo dono, para todos): as seções das funções desligadas saem da lateral da Central e
  ficam num botão só, **"+ Mais funções (N)"**, que abre a página Funções (a antiga Primeiros passos). Instalação nova vê
  13 seções em vez de 23; a seção aberta nunca some; Busca, comandos e a página Funções levam a todas. Ao ligar uma
  função, a seção volta com a marca **"nova"** por 3 dias ou até ser aberta. Quer como era? **Configurações › Geral ›
  Lateral completa** ou `/farol central lateral todas|ligadas`. Um **"?"** ao lado do título de cada seção explica a tela.
  Cartões vazios da Início dizem o que fazer ("Clique aqui para criar uma").

## 3.68.0 — Where the gold goes
- New (off by default): **Where the gold goes** — a hub section "Spending" (Characters group) and `/farol spending`
  with your spending by kind: repairs, vendor purchases, training, flights, mail, auction house and other, for the
  session, today, the last 7 and 30 days, plus gained and balance; a bar per kind with its share of the 30 days.
  Switch in Getting started (24 features) and in the section header; `clear` asks twice.
- **It is an estimate**: the game does not say why gold was spent, so Farol looks at which game window was open when
  your gold went down (vendor, trainer, flight map, mailbox, auction house). Repairs and purchases are told apart by the
  repair cost before and after; a flight counts up to 2 s after the map closes; auction sales and returned bids arrive
  by mail as gains; the rest is Other. Said in the window ("Why an estimate?" and every row on hover), the gold tooltip
  and the chat.
- With it on, the gold tooltip shows "Spent this session (estimate)" and the top kind, and the Your week card gets a
  Spending line. Saved: numbers per day only (30 days), validated on load; no item, NPC or recipient names. Read only:
  never buys, repairs, flies, mails or bids. The hub sidebar step is 20 px (25 sections).
- PT: Novo (vem desligado): **Para onde vai o ouro** — seção "Gastos" na Central (grupo Personagens) e `/farol gastos`
  com seus gastos por categoria: consertos, compras no comerciante, treinamento, voos, correio, casa de leilões e
  outros, na sessão, hoje e em 7 e 30 dias, com o ganho e o saldo. **É uma estimativa**: o jogo não diz o motivo de cada
  gasto, então o Farol olha qual janela estava aberta; isso aparece na janela ("Por que estimativa?" e cada linha ao
  passar o mouse), no tooltip do ouro e no chat. Salva só números por dia (30 dias); só leitura.

## 3.67.0 — Copy settings
- New: **Copy settings** — Settings > General > "Copy settings..." (also a card in the hub's General tab) and
  `/farol export` / `/farol import`. Export shows your settings as a text code to copy (Ctrl+A, Ctrl+C); choose the
  parts: bars (items, order and look of bars 1–3), warnings, alarms and general options. Import shows first what will
  change; nothing changes until **Apply**, and **Undo** brings back what you had (this session).
- Settings only: no characters, gold, names, notes, loot, mail or recipes; the position of the bars and the width of
  the warnings window stay yours. Farol reads the code itself (never runs it), with limits of size (16,000 letters),
  depth, keys and text, plus a checksum; everything goes through the same checks as the saved data. Cut, changed or
  newer codes say "invalid code". Nothing is sent: copying and pasting is always you.
- PT: Novo: **Copiar configurações** — Configurações > Geral > "Copiar configurações..." (também um cartão na aba
  Geral da Central) e `/farol exportar` / `/farol importar`. Exportar mostra suas configurações num código de texto
  para copiar (Ctrl+A, Ctrl+C); escolha as partes: barras, avisos, alarmes e opções gerais. Importar mostra antes o que
  vai mudar; nada muda até **Aplicar**, e o **Desfazer** volta como estava (nesta sessão). Só configurações: nada de
  personagens, ouro, nomes ou anotações; a posição das barras continua a sua. O Farol lê o código sem executar, com
  limites e soma de conferência, e tudo passa pela validação de sempre. Nada é enviado.

## 3.66.0 — Account professions
- New (off by default): **Account professions** — a hub section (Characters group, after Professions) and
  `/farol professions` with the professions of all your characters in one table: level / training limit, **train** when
  a profession reached the limit of its rank and there is a rank above, **maxed**, or the points left. Switch in Getting
  started (23 features) and in the section header.
- **Profession goals** (up to 5): click a row (goal up to the next limit; click again removes it) or
  `/farol professions goal <profession> [level]`; `remove <n>`. Shown in the Home Goals card with a bar; pace per hour
  and time left from the time played with that character since the goal was created.
- With it on, the account notes each character's professions (name, level, limit; 6 per character, 60 characters per
  realm) when you log in, when a skill changes and when you log out; validated on load. Read only: never opens the
  profession window. Who to play next counts professions to train; the hub search finds who has a profession.
  Forgetting a character removes its notes and goals (with Undo); `clear` asks twice.
- Hub sidebar: 21 px per row (one more section fits).
- PT: Novo (desligado): **Profissões da conta** — seção da Central (grupo Personagens, depois de Profissões) e
  `/farol profissoes` com as profissões de todos os personagens numa tabela: nível / limite, **treinar** quando chegou
  ao limite do grau, **no máximo** ou quantos pontos faltam. **Metas de profissão** (até 5): clique numa linha ou
  `/farol profissoes meta <profissão> [nível]`; aparecem no cartão Metas da Início com barra, ritmo e tempo estimado.
  Com a função ligada, a conta anota as profissões de cada personagem ao entrar, quando a perícia muda e ao sair
  (validadas ao carregar); só leitura. O Quem jogar agora conta quem precisa treinar e a Busca acha quem tem cada
  profissão. Esquecer personagem apaga as anotações e metas (com Desfazer).

## 3.65.0 — Weekly checklist
- New (off by default): **Weekly checklist** — a hub section (Day to day group, after Tasks) and `/farol checklist`
  with the tasks of all your characters in one grid: tasks in the rows, characters in the columns, each cell done / to
  do / not used, daily and weekly separated with the time to each reset and "N of M" per row. `<` `>` page through
  many characters. Switch in Getting started (22 features) and in the section header.
- With it on, the account keeps a read-only copy of each character's tasks (name, daily/weekly, when marked), updated
  when you mark or change a task and when you log out; validated on load (60 characters per realm, 10 tasks each).
  Nothing is marked from the checklist. Forgetting a character removes its copy (with Undo); `clear` asks twice.
- The Home "Tasks and resets" card shows "To do on others"; Who to play next counts weekly tasks still to do.
- Settings › Tools: each group card is as tall as its rows.
- PT: Novo (desligado): **Checklist da semana** — seção da Central (grupo Dia a dia, depois de Tarefas) e
  `/farol checklist` com as tarefas de todos os personagens numa grade: feita / falta / não usa, diárias e semanais
  separadas com o tempo até cada reset e "N de M" por linha; `<` `>` passam as páginas de personagens. Com ele ligado,
  a conta guarda uma cópia só de leitura das tarefas de cada personagem (atualizada ao marcar/mudar e ao sair),
  validada ao carregar; nada é marcado daqui. O cartão "Tarefas e resets" da Início mostra "Faltam nos outros" e o
  Quem jogar agora conta as semanais que faltam. Esquecer personagem apaga a cópia (com Desfazer).

## 3.64.0 — Personal records
- New (off by default): **Personal records** — your best gold and XP day, most quests in a day, best gold and XP
  session, fastest level (time played in the level), fastest dungeon (and the fastest run of each dungeon), most loot in
  a dungeon, most damage in a fight and highest damage per second. A **Records** card on the hub's Home (hover for all,
  click to list them in the chat) and `/farol records` (`/farol recordes`). Switch in Getting started.
- Optional notice (off): `/farol records warn on` shows "New record" in the warning popup when you beat a record from
  another day or session; `clear` deletes them (asks twice).
- When turned on, the records start from what is already saved (Timeline days, the last dungeons and fights). Only
  numbers, dates, the dungeon name and your own character's name are saved, validated on load.
- Classic hub: with Your week, Who to play next and Records on, the bottom strip shows the three cards.
- Getting started: the cards now have 6 rows (21 features).
- PT: Novo (desligado): **Recordes pessoais** — dia e sessão com mais ouro e XP, dia com mais missões, nível mais
  rápido, masmorra mais rápida (e a de cada uma), masmorra com mais saques, luta com mais dano e maior dano por segundo.
  Cartão **Recordes** na Início (mouse = todos, clique = lista no chat) e `/farol recordes`; aviso opcional de novo
  recorde (`/farol recordes aviso ligar`); `limpar` pede 2 vezes. Começa com o que já está salvo; só números, datas, o
  nome da masmorra e o do seu personagem. Na Central clássica, com os três cartões extras, a faixa de baixo mostra os
  três.

## 3.63.0 — Who to play next
- New (off by default): a **Who to play next** card on the hub's Home and `/farol who` (`/farol quem`). It lists your
  other characters that have something waiting, the one with the most first, and why: mail with items or gold about to
  expire (mail log), an "I want to make N" plan that already has every material and who can craft it (recipe log),
  full or over-100% rest (estimated) and weeks without playing. Click the card to open Characters. Switch in Getting
  started (the "Bar" card is now "Bar and Home").
- Nothing new is saved besides the option; it is counted from what Farol already noted, at most every 30 s.
- Classic hub: with Your week and Who to play next both on, the bottom strip shows the two cards and Characters stays
  on its page.
- Fixed: on a narrow Home, a long value of Your week (gold less than the week before, time played) was cut; now it goes
  to the line below (with no line left, the label is shortened with "..."). On the Characters page a long name could push the rest status out; now the name ends in "...".
- PT: Novo (desligado): cartão **Quem jogar agora** na Início da Central e `/farol quem`, com os outros personagens que
  têm algo esperando e o porquê — correio vencendo, plano de fabricar com todos os materiais e quem sabe fazer,
  descanso cheio e semanas sem jogar. Nada novo é gravado além da opção. Na Central clássica, com Sua semana e Quem
  jogar agora ligados, a faixa de baixo mostra os dois. Corrigido: valor comprido da Sua semana cortado em cartão
  estreito (agora vai para a linha de baixo) e nome comprido empurrando o descanso na página Personagens.

## 3.62.1 — Lighter bar and Home
- Fixed: measured in the game with `/farol diag measure`, the bar alone made ~1.6 MB of temporary memory per minute and
  the hub resting on Home ~2.7 MB. The culprits: professions read again every second (`ReadProfessions`), the
  Hearthstone place asked and cleaned several times per second (`Hearth.BindLocation`/`BarText`), the quest log read
  again on every `QUEST_LOG_UPDATE` (the game sends many while you quest) and the date of the last warning on Home
  formatted every second.
- Now professions are kept until the game says your skills changed (or 30 s), the Hearthstone place until you bind it
  (or 60 s; the cooldown still counts every second), a burst of quest log updates reads the log at most once every
  2 s (accepting, turning in or abandoning a quest still shows at once), and the warning date is redone once a minute.
  Nothing visible changes.
- PT: Corrigido: medido no jogo, a barra sozinha criava ~1,6 MB de memória temporária por minuto e a Central parada na
  Início ~2,7 MB. Agora as profissões ficam guardadas até o jogo avisar que mudaram (ou 30 s), o lugar da Pedra de
  Regresso até você vincular (ou 60 s), o diário é relido no máximo a cada 2 s numa rajada de atualizações (aceitar,
  entregar ou abandonar continua na hora) e a data do último aviso na Início é refeita 1x por minuto. Nada muda no que
  se vê.

## 3.62.0 — Shopping list
- New (comes with the recipe log): a **Shopping list** section in the hub (Characters group, after Recipes) and
  `/farol shopping` (`/farol compras`). It joins every material of your "I want to make N" craft plans and your farm
  goals in one list: the same material in several plans is added up, and a farm goal for the same item counts only its
  larger number. Each item shows need / have / missing (bags, bank, equipped and mail of all your characters on the
  realm), where it is, and who can craft a missing item. Missing items come first.
- Click an item to open Where is the item on it; **Create farm goals** (or `/farol shopping goals`) makes a farm goal
  for each missing item. The Home's Goals card gets a "Shopping list: N missing" line.
- Nothing new is saved; the list is counted from your plans, goals and notes and kept until something changes (or 60
  s). Farol never buys, sells or moves items and shows no prices.
- PT: Novo (vem com o registro de receitas): seção **Lista de compras** na Central e `/farol compras`. Junta os
  materiais dos planos "Quero fazer N" e as metas de farm numa lista só (somando o mesmo material; meta de farm do
  mesmo item vale o número maior), com precisa / tem / falta de todos os personagens, onde está e quem sabe fazer.
  Clique abre o Onde está o item; **Criar metas de farm** (ou `/farol compras metas`). Linha "Lista de compras: faltam
  N" no cartão Metas da Início. Nada novo é gravado.

## 3.61.0 — Your week
- New (off until you turn it on): a **Your week** card on the hub's **Home** with the **last 7 days** from the
  timeline — gold earned and how it compares with the 7 days before, XP and levels, quests · dungeons, time played and
  in how many days, and the best day (or, with the reputation log on, the reputation that rose the most). Click it to
  open the Timeline. Modern hub: it joins the grid of cards (2, 3 or 4 columns); classic hub: it shares the bottom
  strip with Characters.
- `/farol week` (`/farol semana`) shows the same summary in chat, with any interface; `on`/`off` turns the card on or
  off. Also a switch in **Getting started** (the "Warnings" card is now "Warnings and summaries").
- Turning it on also turns the timeline on (the card reads from it). Nothing new is saved besides the option; the
  week is counted from the saved days and kept between seconds.
- PT: Novo (desligado até você ligar): cartão **Sua semana** na **Início** da Central com os **últimos 7 dias** da
  linha do tempo — ouro ganho comparado com os 7 dias de antes, XP e níveis, missões · masmorras, tempo jogado e o
  melhor dia (ou a reputação que mais subiu). `/farol semana` mostra o mesmo no chat; interruptor nos Primeiros passos.
  Ligar o cartão liga a linha do tempo; nada novo é gravado além da opção.

## 3.60.3 — Lighter Recipes and Reputations pages
- Fixed: with the hub open on **Recipes**, the section header rebuilt the whole recipe list of every character every
  second (and the search and the "Used in" tooltip line rebuilt it too); on **Reputations** it redid every faction's
  math for the last 30 days every second. In the game `/farol diag measure` named them: `Recipes.List` and
  `Reputation.Stats`.
- Now both are kept until something changes (a new reading, a cleared log, forgetting a character, another day) or
  every 60/30 s, and the section header recounts every 5 s. In tests with 300 recipes: ~5.7 MB per 30 s before,
  ~0.3 MB now. Nothing visible changes.
- PT: Corrigido: com a Central aberta em **Receitas**, o cabeçalho da seção remontava a lista inteira de receitas a
  cada segundo; em **Reputações**, refazia a conta de cada facção dos últimos 30 dias. Agora as duas ficam guardadas
  até algo mudar (ou a cada 60/30 s) e o cabeçalho reconta a cada 5 s. Nada muda no que se vê.

## 3.60.2 — Quest log read once, and the measure names the culprit
- The quest log is now read once and kept until the game says it changed (or every 30 s). Before, the bar, the hub's
  Home and the warnings each read it again several times per second, and every read creates a large table per quest
  in the game. Nothing visible changes.
- `/farol diag measure` now also lists **what created the most memory** (the 5 Farol functions with the most, per
  minute, and how many times each ran) and **which modules kept working**. The measure's own clock no longer counts
  as a "module working". Only Farol's own functions are watched, only during the 60 s; everything goes back to normal
  at the end and nothing is saved.
- PT: O diário de missões agora é lido uma vez e guardado até o jogo avisar que mudou (ou a cada 30 s). O
  `/farol diagnostico medir` mostra também **quem mais criou memória** e **quais módulos ficaram trabalhando**.

## 3.60.1 — Lighter Home with craft plans
- Fixed: with the hub open on **Home** and "Craft" plans (3.58), Farol recomputed every second, for every material of
  every plan, what all your characters hold in bags, bank and mail, rebuilding each mailbox letter by letter. In the
  game this showed up in `/farol diag measure` as **16–81 MB of temporary memory per minute** (verdict "heavy", cause
  "hub open (Home)").
- Now the result is kept and only recomputed when something changes (bags, bank, mail, recipes or plans) or every
  60 s; within one recompute each character's mail is read once, and characters without the item create nothing. In
  tests with 12 characters, 40 letters each and 10 plans: ~475 MB per minute before, under 2 MB now. Nothing visible
  changes.
- PT: Corrigido: com a Central aberta na **Início** e planos de "Fabricar" (3.58), o Farol recalculava a cada segundo,
  para cada material de cada plano, o que todos os personagens têm nas bolsas, banco e correio (o correio era remontado
  carta por carta). Agora a conta fica guardada e só é refeita quando algo muda ou a cada 60 s.

### Automatic security check (internal, nothing changes in the game)
- Every push and pull request now runs a security check on GitHub (`tests/security.lua`, also in the test suite):
  secrets (private keys and tokens), e-mails and personal folders in any versioned file; the workflow itself (actions
  pinned by commit SHA, read-only permissions, no `pull_request_target`, no secrets, checkout without credentials);
  the package (only `.lua`/`.toc`/`.xml`/`.tga`, nothing hidden, every file listed in the `.toc` exists, the same
  version in the 4 `.toc`). It never prints what it found, only the file and line.
- The workflow also shows the forbidden-API scan as its own step, runs the tests on Lua 5.4 three times and checks the
  package layout (only the `Farol` folder, with `LICENSE.txt` inside). `FAROL_ONLY=suite1,suite2` runs only some suites.

## 3.60.0 — Measure Farol
- New `/farol diag measure` (PT: `/farol diagnostico medir`): for 60 seconds it watches how much Farol's memory grows,
  then shows in your chat what was open (separate windows, classic or modern hub and the page; visible bars; how many
  parts were working), a verdict (**light** under 400 KB/min, **normal** under 1.5 MB/min, **heavy** above), the most
  likely cause when heavy (the hub page, a read that didn't finish or the bar) and a comparison with your previous
  measurement in the same session. `/farol diag measure stop` cancels.
- Only reads: nothing is saved, sent or requested from the server; the clock sleeps again when the measurement ends.

## 3.59.0 — Even lighter
- Less work every second, nothing visible changes:
  - the bar updates once a second (was twice) and only redraws the items whose text changed; the grid is rebuilt only
    when items, columns or widths change;
  - junk in bags is read again only when your bags change, an item finishes loading, the kept list changes or every
    30 s (was every half second);
  - modern hub: switches, buttons and text boxes are styled once (new rows still get the look within a second), and
    the sidebar and Home cards only redraw when what they show changes.
- In tests, the modern hub on Settings now creates ~1.6 MB of temporary memory per minute instead of ~8.4 MB, and a
  new test fails if that goes back up. No new option; nothing is turned on.

## 3.58.0 — What do I need to craft
- Recipes: click a recipe to see its **materials**, how many you need and how many you have on **all your
  characters** (bags, bank and mail, from Where is the item), and how many times you can make it.
- **I want to make** [−] N [+] keeps the recipe on Home (Goals card: "Craft: Tonic ×5 — 2 missing", with a bar).
- **Make farm goals** creates a farm goal for each missing material (only when you click).
- Where is the item: "Can make it: Aldric · materials for 3". Item tooltip (recipe option): "Used in: Tonic (2)".
- Comes with the recipe log (**off**); materials are noted with the recipes (open the profession window once more).
  Only numbers are saved, validated on load; Farol never crafts, buys or asks the server for anything.

## 3.57.0 — Finishing the modern hub
- Modern hub: the last screens that stayed at the usual size now use a bigger window too, with the text at the size
  you chose:
  - **Settings**: every tab spreads out — item groups side by side (up to 6), the four warning cards on one line, the
    four tool groups side by side and the General cards in 3–4 columns; the footer goes down to the bottom.
  - **Getting started**: the 4 cards side by side.
  - **Search**: 3 columns and, with a taller window, up to 10 results per card.
  - **Tasks**: daily, weekly and the reminder in 3 columns.
- At the usual size everything stays where it was. The classic hub and separate windows don't change. No new option;
  nothing is turned on.

## 3.56.1 — One name for each interface
- The three interfaces now have one name each, the same in the game, the help and the READMEs:
  **separate windows** (each window opens on its own; was "simple style"), **classic hub** (fixed frame; was
  "detailed style" + "usual look") and **modern hub** (rounded cards that rearrange; was "new look").
- The switch in the Home header now reads "Modern hub" / "Central moderna"; the box in Settings › General reads
  "Hub (off: separate windows)" / "Central (desligado: janelas soltas)".
- Fix: in English, the messages of the switch said `/farol central visual`; they now say `/farol hub visual` (both work).
- Only texts change: nothing is turned on and the saved settings stay the same.

## 3.56.0 — Bigger hub, more on screen (new look)
- In the new look, the hub screens no longer zoom when you make the window bigger with the ◢ grip: the text keeps the
  size chosen with "Text N%" and the extra space shows more. Lists (Loot, Where is the item, Completed quests,
  Dungeons, Combat, Mail, Recipes, Reputations, Warnings) show more rows; cards (Professions in 2 columns, Characters
  with instances and rest side by side, Tasks, Goals, Kept items in more columns, Timeline, Alarms) widen; the note
  box widens too.
- Settings, Getting started and Search keep their usual size, centered.
- The usual look and the simple style don't change. No new option; nothing is turned on.

## 3.55.0 — New look, no longer a preview
- The hub's new look is no longer called a preview: the switch on Home now reads "New look" / "Visual novo", and its
  messages and tooltip were updated (the tooltip now says it covers every hub screen, not only Home).
- Nothing else changes: it stays on by default only for new installs; players who updated keep their choice.

## 3.54.1 — Fix
- New look: in Loot (and other screens with a list), the rows without loot no longer leave empty rounded boxes below
  the list, covering the bottom of the hub.

## 3.54.0 — New look on every hub screen
- The new look now covers **every screen of the hub**, not only Home: the panels of every section (Characters,
  Professions, Tasks, Notes, Kept items, Where is the item, Loot, Goals, Quests, Dungeons, Alarms, Warnings, Settings
  and the others) get rounded corners and the new colors; game buttons inside the hub get Farol's own rounded buttons
  (main action in gold, delete in red); check boxes are drawn as switches (same click, same option); text boxes are
  dark and rounded, with a gold border while you type. Profession and character cards use the new cards too.
- **New installs start with the new look** (approved by the owner). If you already use Farol nothing changes: the
  switch on the Home header turns it on, and turning it off brings everything back as it was.
- Leaving the hub (simple style) the windows keep the usual game look. The warning and alarm popups keep their frame.

## 3.53.1 — Fixes
- Where is the item and Recipes: typing in the search box no longer loses the focus after each letter (you had to
  click the box again for every letter). A new test types in every text box of every window, in the simple style and
  inside the hub.
- New look: card titles stay on the left, next to the icon (they were centered in the game).

## 3.53.0 — New look (preview)
- Optional new look for the hub, **off by default**: switch it on in the Home header ("New look (preview)") or with
  `/farol hub visual on` (`off` goes back). Rounded window and cards with a soft shadow (Farol's own art), one style of
  line icons in the sidebar and headers, cards with a title band (icon, title and a short note on the right) and
  thinner bars.
- With the new look, the ◢ grip changes the **window size** (wider/taller) instead of zooming: Home rearranges itself
  in 2, 3 or 4 columns (the last row stretches, the session numbers go to 2 rows when narrow) and never gets smaller
  than what it needs. The text size is now its own control (− "Text 100%" +) next to the switch. Double-click on the
  grip goes back to the default size.
- Collapsing the sidebar keeps the window size and gives the cards the extra room.
- Only Home is redrawn in this version; the other screens keep the usual look and zoom with the window. Turning the
  switch off brings everything back as it was.
- `/farol diag` memory line: matches what WoW Forever really answers (`GetAddOnMemoryUsage`).

## 3.52.0 — Lighter Farol
- Each module's per-frame clock now runs only while it has work scheduled (mailbox, recipes, reputations, item
  locations, search, combat log, timeline, dungeon runs) and sleeps the rest of the time; with everything at the
  defaults, only the bar, alarms and warnings tick.
- Fight events (`UNIT_COMBAT` and the regen events of the combat log) are only registered while the combat log is on.
- `/farol diagnostico` shows Farol's memory use (read only when you ask; "--" when the game doesn't tell) and how many
  modules are working right now.
- Nothing changes on screen and no option changes.

## 3.51.0 — Friendlier General tab
- General tab inside the hub (approved by the owner): one subject per card — Farol hub (detailed style, hub search),
  Chat messages (chat tab, summary at login, where XP and gold come from and "Summary now"; the Shortcuts card is
  gone), Minimap and accessibility, Language, Profile, Bar and clock, Restore and delete.
- Profile is two buttons, "Account | This character", with a line saying what it means ("the bars are the same on all
  your characters"); Language says what "Auto" picked ("Auto = game language (English)").
- Each Restore and delete button has one line on what it does; "Forget characters" stays red with a 2nd click and
  points to hub > Characters to forget one by one. The footer explains the option under the mouse.
- Same options as before; the regular menu and the game panel don't change. CurseForge image 25 updated.

## 3.50.0 — Friendlier Tools tab
- Tools tab inside the hub (approved by the owner): the tools come in the sidebar groups (Characters, Progress, Items,
  Day to day), each row with the section icon, its name and what it has right now (the same text as the section
  header, e.g. "daily 2 of 3 · weekly 0 of 2"). The whole row opens the section.
- Characters and Professions are listed too; features turned off are dimmed with "off · click to turn on" and open
  the screen with the Turn on button; hovering a tool explains it in the footer.
- "Summary now" is no longer in this tab (it is in General › Shortcuts). The regular menu and the game panel don't
  change.
- CurseForge image 25 updated (now with the Tools tab).

## 3.49.0 — Friendlier Warnings tab
- Warnings tab inside the hub (approved by the owner): a **Quick choice** card where "Recommended only" ("turns on the
  5 usual warnings and turns off the others · sound and fights don't change") and "Turn all off" ("no warning at all ·
  the history stays") say what they do before the click.
- "N of M on" on every card (gold when all are on); ammo and reagent limits on their own line, as a sentence ("warn
  below 400 · critical 200"); "also in fights" next to each break, with one note instead of two; "Snooze by default"
  instead of the quoted "Remind in" label; "Quests ready (in town or at an inn)".
- One hint only: "5 of 17 warnings on" with a small bar, and below it what the warning under the mouse does (the long
  grey paragraph is gone in the hub). Warnings work the same; the regular menu and the simple style don't change.
- CurseForge image 25 updated.

## 3.48.0 — Friendlier settings
- Settings inside the hub (approved by the owner, after a design and UX-copy review): tabs with icons ("Bar items",
  Warnings, Tools, General) in the hub's bronze buttons, the open tab in gold — no more red tabs.
- Bar tab: "Which bar are you editing?" (only selects; a bar that is off shows dimmed, and hovering explains it),
  "Show this bar" / "Lock in place", a **Quick start** card where each pack says what it turns on (Undo moves to the
  footer), "3 of 3 on" on every card (gold when all are on; just "2 of 5" when it doesn't fit next to the title), one
  hint only ("13 of 31 items on the bar" with a small bar, and below it what the item under the mouse shows), and
  "⚙ set up" written next to items with settings when it fits.
- Every button in Settings uses the hub's buttons; the chosen language is gold and only "Forget characters" is red
  (danger). The checkboxes stay checkboxes; the regular menu, the game's AddOns panel and the simple style don't change.
- CurseForge image 25 updated.

## 3.47.0 — Section header
- Every hub section starts with the same header (approved by the owner): icon, name and one line of state — e.g.
  "64 recipes · 5 characters noted", "daily 2 of 3 · weekly 0 of 2", "next: 07:30 (in 9h 12m)", or "off · nothing is
  noted". Sections that record (recipes, mail, reputations, timeline, combat, completed quests) have the **Recording**
  switch and the red clear button on its right, always in the same place; the other sections show only the state.
- Inside the hub the windows no longer show their own Turn off / Clear buttons (the header's clear button is the
  window's, with the same second-click confirmation). Completed quests: the "Record" checkbox became the header switch.
  When a feature is off, its "Turn on" stays in the section as the main button.
- The hub is 42 px taller; the data area keeps its size (every page stays the same). Simple style unchanged.
  CurseForge images 20–36 updated.

## 3.46.0 — Clearer hub buttons
- Three kinds of button inside the hub (approved by the owner): **switch** for on/off — gold with the knob on the right
  and "On" when on, dark with the knob on the left and "Off" when off (our own art, `Media/ToggleTrack.tga` and
  `ToggleKnob.tga`); **normal** buttons in bronze, the main one with a gold border; **danger** in red with ⚠, only for
  deleting.
- Getting started: every row has a switch (the feature's name turns gold when on); "Turn on the recommended" is the
  main button. Recipes, mail, reputations, timeline and combat: the "Turn off" button became a "Recording" switch, and
  "Clear notes" is the red danger button; when the feature is off, "Turn on" is the main button. Completed quests:
  "Turn on recording" is the main button.
- Unchanged: checkboxes in Settings and the simple style (the game's buttons). Clicking does exactly what it did
  before, through each module's own switch. CurseForge images updated.

## 3.45.0 — Side bar in groups
- The hub's side bar is now in groups (approved by the owner): Home and Getting started on top, then **Characters**
  (characters, professions, recipes, reputations, timeline), **Progress** (goals, quests, dungeons, combat), **Items**
  (where is the item, kept items, loot, mail) and **Day to day** (tasks, notes, alarms, warnings). **Settings** is
  pinned at the bottom, above the collapse button. Collapsed, the group titles become thin lines.
- A section whose feature is **off** (timeline, completed quests, reputations, mail, recipes, combat) shows dimmed
  with "off"; hovering says "Off: click to see it and turn it on". It still opens (the section has its Turn on
  button) and nothing turns on by itself. Updated once a second while the hub is open. The open section is never
  dimmed; features that always work (where is the item, kept items, dungeons...) are never dimmed.
- The character's name and level moved from the side bar to the bottom line, next to the version (the groups needed
  the room); the side bar rows are 3 px closer. CurseForge images 20 and 36 updated.

## 3.44.0 — Cleaner hub, collapsible menu
- **Collapse the side menu:** the arrow button under the hub's side bar leaves only the icons (hover one to see the
  section's name) and the hub gets 154 px narrower; the data area keeps its size, so every page stays the same. Want
  the data bigger? Collapse and drag the ◢ grip: the same space as before, ~16% bigger. Farol remembers the choice
  (`FarolDB.hubCollapsed`, validated; expanded for whoever updates).
- **Clean top:** only the icon, the search, the title and the close button. The language dropdown left the top (the
  Language card in Settings › General already had it) and so did the **Simple style** button: the "Detailed style"
  box in Settings › General does it, and inside the hub unchecking it asks for a second click within 5 s ("Click
  again: back to simple windows"), because the hub closes. The regular menu changes it at once, as before.
- **Status footer:** the version on the left and "read-only; nothing is sent" on the right. **Summary now** moved to a
  new Shortcuts card in Settings › General; Bar... and Appearance... were already in Settings.
- Design review of the hub with the owner (top bar, side bar, buttons); next steps: side bar groups with features
  that are off dimmed, and clearer on/off buttons. CurseForge: new image 36; images 20–35 updated (top and footer).

## 3.43.0 — Recipes
- New **Recipes** (off until you turn it on): when you open a profession window, Farol notes the recipes that
  character has **already learned** (the recipe, the item it makes) and the skill, and shows the recipes of all your
  characters in one list with who knows each one ("Aldric, Mira +2"), a search (recipe, item or profession name) and
  the filters All / This character; hover a recipe to see its item. A Characters panel shows each one's professions
  and skill.
- **Who can make it** also shows in **Where is the item** (a "Can make it: ..." line under the opened item), in the
  hub search (Items card) and, with its own option (off), as one more line in the item tooltip.
  `/farol recipes <text>` answers in chat; `/farol recipes list` lists each character's professions.
- Hub section **Recipes** (below Mail; the side bar items are 1 px closer to fit 20 sections), **Recipes...** in the
  Tools tab (the tool buttons are 2 px closer), one more feature in Getting started (18; "Gold and level goals" moved
  to the Bar card, so each card keeps 5), `/farol recipes` (`/farol receitas`) `[list|on|off|tooltip|clear|text]`.
- Forgetting a character also forgets its recipes (with Undo).
- Read-only: `FarolDB.recipeChars` keeps only numbers per profession (skill, recipe → item; up to 12 professions per
  character and 1000 recipes per profession) and `FarolDB.recipeNames` the recipe names the game gave (up to 4000);
  validated on load. Only learned recipes are noted (the game also lists the ones not learned yet — checked in the
  game). Read only while the profession window is open and ready; a profession linked by another player, a guild's or
  an NPC's is not noted. Farol never crafts, never opens or closes the window and never changes its filters (the
  `test_toc` forbids those game functions). New CurseForge image 35; images 28 and 34 updated (side bar).

## 3.42.0 — Mail
- New **Mail** (off until you turn it on): when you open the mailbox, Farol notes each letter with **items or gold**
  and when it expires, and shows the letters of all your characters in one list, the one expiring first on top
  ("in 2 days", colored by the palette: less than 3 days = alert, less than 7 = attention); a click shows the gold and
  each item. Filters All / Expiring / This character; a Characters panel with how many letters each one has and when
  its mailbox was last opened.
- Option (off): a notice at login when letters expire in less than 3 days (once per session, warnings popup).
- **Where is the item** shows what is in the mail too (new **Mail** column; the **Seen** column now uses the small
  font), so the hub search finds it as well.
- Hub section **Mail** (below Reputations), **Mail...** in the Tools tab (the tool buttons are 2 px closer to fit),
  one more feature in Getting started (17), `/farol mail` (`/farol correio`) `[list|on|off|notice|clear]`.
- Forgetting a character also forgets its mail (with Undo); the confirmation list is cut with "..." when it does not
  fit and shows everything in its tooltip.
- Read-only: `FarolDB.mailChars` keeps only the expiry, the gold and the items of each letter (up to 60 letters per
  character, 16 items per letter; validated on load) — the sender is not saved. Farol never takes, returns, deletes or
  sends letters, and does not ask the server for the mail (the game's mailbox does that when you open it); the
  `test_toc` forbids those game functions. New CurseForge image 34; image 28 updated.

## 3.41.1 — Where is the item always on
- **Where is the item** is now always on (owner's decision): it notes bags, bank (only while open) and equipped gear
  without having to turn it on, there is no switch to turn it off (`/farol where on|off` only says it is always on) and
  it left Getting started (back to 16 features). The line in the item tooltip is still an option, off. An old saved
  `itemWhere` is dropped on load.

## 3.41.0 — Reputations
- New **Reputations** (off until you turn it on): every faction of the character's reputation panel with its standing,
  a progress bar colored by standing, progress, today's gain and, at the pace of the days your reputation went up, the
  next standing in "~N days". Header with today's and the last 7 days' gains; filters All / Rising / This week.
- **Details** of the chosen faction (missing, today, 7 days, daily average, "Revered in ~12 days") and a chart of the
  last 14 days.
- Options (off): a notice on a new standing (same popup as the warnings; `Warnings.Notice`) and the forecast in the
  **Rep** bar item tooltip.
- Hub section **Reputations** (below Where is the item), **Reputations...** in the Tools tab, one more feature in
  Getting started, the hub search also finds factions, `/farol reputations` (`/farol reputacoes`)
  `[faction|on|off|notice|tooltip|clear]`.
- Read-only: only numbers per faction and per day (`FarolCharDB.rep`, up to 30 days, validated on load); names come
  from the game and are not saved; collapsed groups of the reputation panel are never expanded; nothing is sent and
  there are no requests to the server. The hub side bar is a little more compact to fit the new section. New
  CurseForge image 33.

## 3.40.0 — Hub search
- New **Hub search** (on — approved by the owner; Menu > General > "Hub search" or `/farol search off` turns it off): a
  box at the top of the Farol hub searches, as you type, everything Farol already has — sections and options (bar items,
  warnings, general options; features that start off show **Turn on**), items (Where is the item, kept items, farm
  goals; also by item link), notes and tasks, completed quests (learned names), characters and `/farol` commands —
  in cards of up to 5 lines; a click goes to the section, the right Settings tab, the note or the filtered list.
- Accents and capital letters make no difference; Esc clears the box. `/farol search <text>` (`/farol buscar`) opens
  the hub with the result, or answers in chat in the simple style.
- Read-only: the search lives only in memory, nothing is sent and there are no requests to the server. New option
  `hubSearch` (validated on load). New CurseForge image 32.

## 3.39.0 — Where is the item
- New **Where is the item** (off until you turn it on): Farol notes the bags and equipped gear of each of your
  characters (a couple of seconds after they change) and the bank (only while you have it open), and searches all of
  them: total per item, one line per character (bags, bank, equipped, when seen), filters All / Bags / Bank / Equipped,
  and when each character's bags and bank were last seen.
- Optional line in the item tooltip (its own option, off), sharing the kept items hook.
- Hub section **Where is the item** (below Kept items), **Where is the item...** in the Tools tab, one more feature in
  Getting started (cards with five rows), `/farol where` (`/farol onde`) `[item|on|off|tooltip|clear]`.
- Saved data (`whereChars`, `whereNames`) validated on load; forgetting a character also forgets its notes.
- The hub side bar is a little more compact to fit the new section. New CurseForge image 31.

## 3.38.0 — Timeline
- New **Timeline** (off until you turn it on): one summary per day, only numbers, up to 90 days — account gold at the
  end of the day, the day's balance, best and most expensive day, average per day played, where the gold came from
  (quests, loot, merchant, other; uses "where the XP and gold come from"), levels gained, XP, quests turned in,
  dungeons and time played. Chart for 30, 60 or 90 days with a tooltip per day.
- Hub section **Timeline** (below Characters), **Timeline...** in the Tools tab, one more feature in Getting started,
  `/farol timeline` (`/farol linha`) `on|off|clear|30|60|90`. Saved data (`timelineDays`) validated on load.
- The hub side bar is a little more compact to fit the new section. New CurseForge image 30.

## 3.37.0 — Forget a character
- Hub > **Characters**: a red **X** on each row (not on your current character) forgets a character you deleted in
  the game. A confirmation opens right below the row and lists what leaves Farol (gold, level, rested XP, saved
  instances, Hearthstone, bar profile, completed quests); **Forget** / **Cancel**.
- **Undo** (this session only) at the top of the page puts back exactly what was forgotten; `/farol gold undo`
  (`/farol ouro desfazer`) does the same for `/farol gold forget Name`. "Forget all" in the menu has no undo.
- Characters not seen for more than **90 days** show "N months ago" and a suggestion at the top. Farol never deletes
  anything by itself: the game does not tell addons which characters exist.
- Columns of the table adjusted: the gold column fits up to the game's gold limit.

## 3.36.0 — Getting started
- New **Getting started** page in the hub, right below Home: the 14 features that start off, in four cards (In the
  hub, Warnings, Bar, General), each with what it does, whether it is on or off and a **Turn on** / **Turn off**
  button. Each button uses the same switch as the menu (the menu stays in sync) and nothing changes without a click.
- **Turn on the recommended** turns on gold per hour, XP per hour, tasks, quests ready and the login summary; it only
  turns things on, says how many, and **Undo** (this session only) puts them back. **Go to Settings** opens the rest.
- A **new install** opens the hub on this page the first time, only once (`startPending`, validated on load). If you
  are updating, it never opens by itself: `/farol hub start` (`/farol central passos`) opens it.
- New CurseForge image 28.

## 3.35.1 — Characters page: "Yesterday" no longer cut
- Hub > Characters: the "Seen" column was too narrow for "Yesterday 21:31" in English (the Hearthstone column gave
  up a little room). `test_textfit` now always includes a character seen yesterday (before, the test only met this
  case when it ran just after midnight).
- CurseForge description rewritten with the hub first; the 60-second promo video was removed (the YouTube tour of the
  hub is the only video now).

## 3.35.0 — Combat log
- New **Combat** section in the hub (and a **Combat...** window in the Tools tab; `/farol combat`), **off until you
  turn it on**: your **last 50 fights** with title, when, duration, victory/defeat/duel, damage done and taken,
  healing and deaths.
  - **Positive**: your abilities with their own icon and in the color of their school, as in the game's combat log
    (hover = the game's own tooltip of the ability), damage, share and a bar; critical hits; dodges and blocks. The
    school is read from the ability's own description ("Fire damage"); no magic school = physical.
  - **Negative**: who hit you and with what (avoidable / deadly when the game says so); your missed attacks and the
    hits the target blocked.
  - **Participants**: allies and opponents with name, class (or creature/pet), damage done and taken.
- The game blocks its own combat log for add-ons (checked in WoW Forever), so Farol reads only what is allowed: the
  game's **damage meter** (`C_DamageMeter`), after each fight, and the combat numbers of you and your target
  (`UNIT_COMBAT`). Farol never clears the game's fights, never changes the game's combat log and sends nothing.
- **Other players' names are only shown during the session**; saved fights keep "another player" (owner's decision).
  Saved data is validated on load (50 fights, 10 abilities, 10 hits, 20 participants each).
- `/farol diagnostico` gains a line about the damage meter and the combat log.
- Home: the last warning in the "Warnings and reminders" card shows only its start, in the small font (a long warning
  was cut at the card's edge).
- A test now fails if one file overwrites another file's interface text (the combat log first used two keys of the
  colorblind option). Image 27. 836 tests (2 passes).

## 3.34.1 — Fits every screen; the hub starts on Home
- Settings in the hub: the "Dungeons" pack button (2nd row) and the Show/Lock checkboxes no longer sit on the bottom
  border of their cards (the top cards are taller and the item groups moved down). Notes: the "+ New note" and
  "Clear done" buttons no longer touch the bottom of the list card.
- The hub and every Farol window shrink on their own when they do not fit the screen (small resolution or large UI
  scale, down to ~835 x 668); never bigger than asked, back to normal on a larger screen. The hub size you chose
  (70%–130%) stays saved.
- The first time Farol opens in a session (minimap, right-click on the bar, `/farol hub`) the hub starts on Home.
- `test_textfit` now also checks the bottom edge of every card (including the cards inside the Settings tabs, which
  were not checked before) and the bottom of each window, and a new test opens every window and the hub at 70% and
  130% on five screen sizes (835x668 to 2560x1080), in PT and EN. 820 tests (2 passes).

## 3.34.0 — Hub: new Home page
- **This session** on top gains "next level in ~42m" at this session's pace, next to the XP bar.
- New cards, with thin bars:
  - **Goals**: gold, level and farm goals, each with its bar and the time at this session's pace.
  - **Now**: the current dungeon/raid run (time, XP, gold, loot); outside a dungeon, the next alarm ("Rings in ...").
  - **Quests**: ready to turn in, the quest log bar ("log 34/40") and, only with the "value of ready quests" option
    on (off by default, Menu > Warnings), their XP and gold and "reaches level N" / "level N: X XP short".
  - **Tasks and resets**: daily and weekly separately ("Daily 2/3"), each with a bar and the time until reset.
  - **Gear and bags**: durability and used bag slots with bars (good / attention / alert colors), junk, Hearthstone.
  - **Warnings and reminders**: last warning, pending notes, kept items and the next alarm.
- Cards with nothing to show say so in a short line ("No goals yet."). Nothing new is saved, nothing is sent and no
  new server request. The simple style is unchanged.
- Image 20. `test_textfit` checks the new Home with a run and the quest value on. 814 tests (2 passes).

## 3.33.0 — Warning and alarm popups in the hub look
- With the detailed style on, the warning popup gets the Farol frame (dark background, gold border, top bar with the
  icon), a colored stripe for the level (alert, attention, information — colorblind palette respected), an icon for the
  kind of warning and the text split into title + detail. Several warnings together: one row each, with its stripe and
  icon; "Silence all", "Remind all" and the ◢ width grip as before.
- The alarm popup shows the time in big numbers, the name, Local/Server · "ringing now", "+1 ringing" when there are
  more, and a brighter border while it rings.
- The simple style keeps the usual popups. Nothing new is saved and nothing is sent.
- Image 26. `test_textfit` checks the popups too. 812 tests (2 passes).

## 3.32.0 — Hub: settings in cards
- **Settings** inside the hub (detailed style), tab by tab:
  - **Bar**: a "Bar" card (Bar 1/2/3, Show, Lock), a "Packs" card, one card per item group with how many are on
    ("3 of 8") and the ⚙ next to items with settings, and the count with Appearance and Order at the bottom.
  - **Warnings**: one card per group (gear and bags, character, quests and travel, breaks) with the numbers on the
    line, and "How to warn" at the bottom.
  - **Tools**: one card per window, with its short description.
  - **General**: Language, Profiles, Chat and messages, Bar and clock, Minimap and accessibility; "Restore and delete"
    in a red card apart, still with the 2nd click.
- Same options as the usual menu, kept in sync (a 3rd set of controls, made only when the hub opens Settings).
  Outside the hub the menu stays as always. `/farol warn` opens the Warnings cards when the hub is open.
- Image 25. `test_textfit` checks the 4 tabs in the hub too. 810 tests (2 passes).

## 3.31.2 — Hub: no more cut texts; the hub X closes everything
- The hub X now closes everything: a window open inside it (Warnings, Tasks, Loot...) no longer stays open on its own
  in the middle of the screen. Inside the hub, each window's own X is hidden (it covered the panel subtitles).
- Text review of the hub and the windows, in Portuguese and English: Home cards (labels take only the space they need;
  the daily and weekly resets on their own lines), Characters columns ("Today 07:49", Hearthstone), saved instances and
  rested lines, empty Tasks, Completed quest columns, Alarm names, Notes and Order lists, Appearance window, bar
  buttons in the menu, and box hints that no longer go past their box.
- New test (`test_textfit`): measures every window and hub page like the game and fails if interface text is cut or
  leaves its panel; names you type can still end in "...".
- 808 tests (2 passes).

## 3.31.1 — Hub icon in the corner, on the title line
- The Farol icon is now square, in the top-left corner of the hub, on the same line as the "Farol" title (both are
  centered on the top bar), without the round frame that came out crooked.
- Images 20–24 updated to match.

## 3.31.0 — Hub: loot, alarms and warnings in cards; hub size
- **Loot** (detailed style): filters and a summary on top (items, uncommon or better, latest), one card per item with
  the Keep and + Goal buttons, and Clear at the bottom.
- **Alarms**: the next alarm in big numbers ("rings in 3h 12m", updates live), the "New alarm" form and snooze on the
  left, and one card per alarm (time, name, Local/Server, time left or "off").
- **Warnings history**: a summary (saved, today, latest) and a timeline by day (TODAY, YESTERDAY, date).
- **Hub size**: drag the ◢ grip in the corner to resize the whole hub (70% to 130%, in proportion); double-click =
  100%; `/farol hub size 85` (PT `/farol central tamanho 85`). Saved and checked on load (`hubScale`).
- Fixes: the hub icon now sits inside its ring (same proportions as the minimap button, round); the hub background is
  opaque (the game could be seen through it); long item names in the Kept items cards no longer overlap the count.
- Date readings in the history windows never break a window if the game clock fails.
- Image 24 (loot, alarms and warnings in the hub). 800 tests (2 passes).

## 3.30.0 — Hub: goals, completed quests and dungeons in cards
- **Goals** (detailed style): Gold and Level cards side by side ("You have" / "Now", "Left", time at this pace, a
  progress bar and the Set/Clear boxes); farm goals as cards in two columns (item icon, count, progress bar, gain
  this session and the estimate; Enter in the box changes the amount).
- **Completed quests**: character and search on top, a summary (recorded, today, total in the game), the list with
  column titles and the Wowhead link in the footer, and the options in their own panel.
- **Dungeons**: the current run updates live (time, XP, gold, loot), the averages of the last runs and the history
  as rows; summary and "Clear history" at the bottom.
- Only inside the hub: the simple style keeps the usual windows. Nothing new is saved and nothing is sent.
- Image 23 (goals, completed quests and dungeons in the hub). 796 tests (2 passes).

## 3.29.0 — Hub: tasks, notes and kept items in cards
- **Tasks** (detailed style): a "New task" panel on top and two columns, **Daily** and **Weekly**, each with "N of M",
  the time to reset and a progress bar; the "warn before the reset" option in its own panel.
- **Notes**: the list on the left ("N of M pending") and the editor on the right ("edited Today 20:27").
- **Kept items**: a "Keep an item" panel, the items as cards in two columns (icon, name in the item's quality color,
  count with the bank, reason and when you can use it) and the reminders in their own panel.
- Only inside the hub: the simple style keeps the usual windows, and they go back to normal when you close the hub.
- Fix: the Farol icon now shows in the top-left corner of the hub.
- Image 22 (tasks, notes and kept items in the hub). 792 tests (2 passes).

## 3.28.0 — Hub: professions and characters
- **Professions** page (detailed style): a card per profession with its rank (Apprentice · Journeyman · Expert ·
  Artisan), a track with the 75/150/225/300 marks — green = what you had at login, gold = gained this session, orange =
  your training limit — points gained this session (per hour after 10 min) and the next step at the limit ("find a
  trainer to learn Expert"). The session gain stays in memory only.
- **Characters** page: table of your characters on this realm (current first; level, gold, rested XP with a bar,
  Hearthstone location, last seen), their saved instances (bosses, time to reset) and rested XP (who is full, when the
  others will be).
- A shared style kit for the detailed style (card, line, track), to be used by the other hub screens next.
- **New installs start in the detailed style** (approved by the owner). Players who already use Farol keep the simple
  style until they choose (rule 8: updating never turns anything on). The welcome message says how to go back
  (`/farol hub off`); the minimap tooltip says "open the Farol hub" in the detailed style.
- Image 21 (professions and characters). 786 tests (2 passes).

## 3.27.0 — Farol hub (detailed style)
- New **detailed style**: the **Farol hub**, one panel with a side bar (Home · Characters · Goals · Quests ·
  Professions · Tasks · Notes · Kept items · Dungeons · Loot · Alarms · Warnings · Settings). Off by default: the
  **simple style** works as always. Turn it on with `/farol hub` (PT `/farol central`), Menu > General > "Detailed
  style (Farol hub)" or the button inside; `/farol hub off` or **Simple style** goes back. The minimap button opens the
  hub when the detailed style is on.
- **Home** in cards: this session (gold, gold/hour, XP, XP/hour, XP bar with rested), quests, tasks and resets, gear and
  bags, notes, kept items, last warning, characters and professions; click a card to open its section.
- **Characters** (this realm: level, gold, last seen) and **Professions** (bar up to the training limit) pages.
- The usual windows open inside the hub (scaled to fit, dragging moves the hub) and go back to normal when closed or
  when you switch to the simple style. The bar itself does not change. Read-only; nothing is sent.
- Saved: `hub` (account, checked on load). New image 20. 780 tests (2 passes).

## 3.26.0 — Kept items
- New **Kept items** window (`/farol keep`, Menu > Tools > Kept items...): an account list (up to 50) of items you want
  to hold on to, with an optional reason and **when** they become useful (no deadline, a character level or a
  profession level). Rows show how many you have (and how many are in the bank), the reason and the state ("level 35 —
  7 to go" / "ready"); click a row to edit it; X removes it, with Undo.
- Optional reminders, all off by default: at a merchant (kept items in your bags), when the time comes (once per
  character, on level up or profession skill up) and a "Farol: kept" line in the item tooltip (registered only when
  turned on, each call protected).
- **Pick from a list:** clicking the item box opens a list of what you have — bags, plus the bank as it was the last
  time you opened it (the game only shows the bank while it is open; Farol notes item number and name, up to 1000 per
  character, only for this list) — in alphabetical order with icon, count and where; typing filters, the wheel
  scrolls, click or Enter picks. The **Loot** window gets a **Keep** button on each item.
- Kept items are left out of **Junk in bags**. New bar item **Kept items** (off; 31 items; Gear and bags group).
- Saved: `FarolDB.keep` (id, name, reason ≤ 40 letters, when), `keepMerchant`/`keepReady`/`keepTooltip` and
  `FarolCharDB.keepSeen` and `FarolCharDB.keepBank`, all checked on load. Farol never sells, moves or locks items; nothing is sent.
- Images 02, 03 (31 items) and 05 (Keep button) updated and new image 19 (kept items). 772 tests (2 passes).

## 3.25.0 — Notes button and key binding
- New **notes button** next to bar 1, after the warning history and loot buttons (off by default; Menu > General >
  Appearance... > "Show the notes button", `/farol notes button on|off` or `/farol appearance notesbutton`). Its number
  is the count of pending notes (palette "attention" color, hidden when none). Click opens/closes the Notes window,
  Shift-click opens it with a new note, hovering lists the pending notes.
- New **key binding** "Notes" (Esc > Options > Keybindings > AddOns > Farol): opens/closes the window. Farol sets no
  key; you choose it.
- Saved: `notesButton` (account, checked on load). Nothing is sent. Images 07 and 18 updated. 754 tests (2 passes).

## 3.24.1 — Notes: the description box takes clicks again
- Fix: in game, the description box of a note only took clicks on a thin strip the height of its text (empty = one
  line) and could stay under its background, so only the title could be typed. Now a click anywhere on the dark area
  puts the cursor in the description, the box is always drawn above its background, and an empty description shows a
  grey hint ("Write the description here..."). Enter in the title still jumps to the description. 750 tests.

## 3.24.0 — Clearer menu, consistent windows
- Menu tabs look like tabs: the open one is highlighted, with white text and a gold line under it.
- **General tab in sections:** Language · Chat and messages · Bar and clock · Minimap and accessibility · Profiles
  (advanced) · **Restore and delete**. Full tooltip and the quick buttons are now only in the Appearance window (they
  were in both places); an **Appearance...** button in the General tab opens it and says what is there.
- **Forget characters** is a danger action: alert icon and alert color, in its own reddish section; it still asks
  for a second click.
- Same pattern in the windows: **Tasks** creates at the top (box, type, Add) with the list below; the empty boxes show
  a grey hint ("New task...", "Note title") that disappears when you click or type; the **Undo** strip at the bottom
  has the same light background in Tasks and Notes.
- **Completed quests** with recording off: the empty window explains it and has a **Turn on recording** button
  (still off until you click). Option labels in Tasks and Completed quests use the normal font.
- No feature changed; nothing turns on by itself. Images 10, 13 and 16 updated. 750 tests (2 passes).

## 3.23.0 — Value of the ready quests
- New option **XP and gold of ready ones** (Warnings tab, off by default): the Quests bar item shows the XP of the
  quests ready to turn in (`5 ready (+7.4k XP)`) and its tooltip shows the total XP and gold, each ready quest with
  its reward (most XP first), whether turning them all in levels you up ("level 23 → 24 (6.5k XP left over)", or how
  much is missing) and the XP of the quests in progress.
- New optional warning **Ready ones level you up** (off by default): once per level.
- Rewards read with `GetQuestLogRewardXP` / `GetQuestLogRewardMoney` for each quest of the log (modern clients),
  confirmed in WoW Forever with a `/run` in game. Read-only; nothing is sent. No level-up line at max level.
- Warnings tab: the help strip moved down to make room. Image 08 updated. 744 tests (2 passes).

## 3.22.0 — Notepad
- New **notepad** for the whole account (`/farol notes`, Menu > Tools > Notes...): up to 10 notes, each with a title
  (up to 40 letters) and a multi-line text (up to 500 letters), saved as you type, with a **done** checkbox. Done
  notes go below, in grey, and stay until deleted. **Delete** and **Clear done** ask first and have **Undo**.
- New bar item **Notes** (off by default): pending of total, with the pending ones in the tooltip. 30 bar items.
- Saved in `FarolDB.notes` and validated on load (no `|` or control characters except line breaks, size limits, at
  most 10; a huge tampered file loads fast).
- XP/gold by source: sources that had nothing are no longer shown (no more "+0c" or "quests 0%" in the summary and the
  tooltips).
- Images 02 and 03 updated (30 items) and new image 18 (notepad). 734 tests (2 passes).

## 3.21.0 — Warnings window: nothing cut
- Long warnings no longer end in "…": each one wraps onto up to 3 lines and the window grows taller (one warning or
  several); the Silence / Remind buttons stay at the right of each warning.
- Hovering a warning shows a tooltip with the whole text, what that warning is about and where to adjust it
  (Menu > Warnings).
- New **◢ grip** in the corner of the warnings window: drag to make it wider or narrower (520–1400 px, saved in
  `warnings.popupW`, validated on load); right-click the grip, or **Reset position**, goes back to the default width.
- Image 06 updated. 722 tests (2 passes).

## 3.20.0 — Farol messages in a chat tab of their own
- New option in Menu > General, **"Farol messages in"** (and `/farol chat Name`): choose which of your chat windows
  Farol writes to, for example a tab named "Farol" that you create (right-click a chat tab → New Window). Default:
  the main chat, as before. `/farol chat` lists your chat windows; `/farol chat main` goes back.
- Farol only writes (`AddMessage`) in a window you already have; it never creates, renames or configures chat tabs
  (new forbidden-API entries in `test_toc.lua`). If the tab disappears, is renamed or fails, messages go to the main
  chat. Saved name validated (`FarolDB.chatWindow`, at most 48 bytes, no `|` or control characters).
- CLAUDE.md: confirmed in game that WoW Forever reports the quest XP and gold rewards on turn-in.
- 714 tests (2 passes).

## 3.19.0 — Where the XP and gold come from
- New option (off by default) **"Show where the XP and gold come from"** (Menu > General, `/farol source on|off`):
  the XP and gold tooltips and the session summary split the session by source — XP from quests (with how many were
  turned in), monsters (in combat or up to 3 s after) and other; gold from quest rewards, monster loot (loot window
  open), merchant sales, merchant purchases and repairs, and other (mail, auction, trade, trainers, flights).
- Quests use the XP and gold reported by `QUEST_TURNED_IN`; when the game does not report them, the change within 2 s
  of the turn-in counts. "Other" = session total minus the other sources, so the sum always matches.
- `/farol diag` shows the reward of the last turn-in (or "not reported"). The saved summary keeps only numbers
  (`lastSession.src`, validated on load); the counting itself lives only in memory. Nothing is sent.
- CLAUDE.md: confirmed in game that WoW Forever reports 0 gold only on a real logout, not on `/reload`.
- Image 09 (session summary) updated. 700 tests (2 passes).

## 3.18.0 — Diagnostics and tests that answer like WoW Forever
- New command **`/farol diag`** (`/farol diagnostico`): shows in your own chat how the game answered — name and
  surname, the realm as reported (WoW Forever: empty), current gold, whether the game reported 0 gold at your last
  logout (and Farol kept the right value), server time and resets, completed quests and how many times some events
  happened this session (quest turn-in, reward window, quest accepted, quest completed message, gold changed). It warns
  when there was a reward window but no turn-in event. Read-only: nothing is sent or requested from the server; the
  counts live only in memory; the only saved value is a yes/no + time of the last logout (`FarolCharDB.diag`,
  validated on load). It is just a command: it turns nothing on.
- Fixed (preventive): at logout, a game reading that fails at that moment (rested XP, saved instances) no longer
  erases what was already saved for the character.
- Gold is read in a single place (`Profiles.Money`) and the character/realm in a single place
  (`Profiles.ReadIdentity`); a test fails if any file calls `GetMoney`, `GetRealmName` or `UnitName("player")` directly.
- Tests: the whole suite now runs twice — "textbook" mock and **forever-real** (empty realm, surname, 0 gold at logout);
  new `test_forever_real.lua` with a "wrong moment" logout where every reading returns 0/empty. 690 tests.

## 3.17.1 — Gold of your other characters on WoW Forever
- Fixed: WoW Forever reports 0 gold at the moment you log out, so the character you left was saved with 0 gold
  (`/farol gold` and the gold tooltip) and the next session summary could show the whole gold as lost. Farol now
  saves the last gold reading made while playing (`Profiles.Money`, also sampled on `PLAYER_MONEY`, so it works with
  the bars hidden). The dungeon/raid log and the gold goal use the same safe reading (logging out inside a dungeon no
  longer records the whole gold as lost).
- New regression tests with the values seen in game.

## 3.17.0 — Quest names learned from the game
- Completed quests: with recording on, Farol learns the **name of every quest you see** — at the NPC (`QUEST_DETAIL`),
  when you accept it (`QUEST_ACCEPTED`), while it is in your log (`QUEST_LOG_UPDATE`, read at most every 5 s) and when
  you turn it in — into an account-wide dictionary (`FarolDB.questNames`, up to 5,000 names, the most recent, validated
  on load; a huge tampered file loads in under a second).
- Quests from before recording show their name when it is known ("(name not seen yet)" otherwise); search by name finds
  them; new counter "Known names: X of Y"; turn-ins without the reward window take the name from the dictionary.
- Local reads only: no server request, nothing sent; nothing is learned or saved while recording is off.

## 3.16.0 — Wowhead link for completed quests
- Completed quests window: click a quest (recorded or from before recording) to get its **Wowhead link** in the WoW
  Forever section (`wowhead.com/forever/pt/quest=ID/` in Portuguese, `wowhead.com/forever/quest=ID` in English),
  already selected to copy with Ctrl+C. Read-only box; the address is built only from a valid quest ID.
- Farol still does not access the internet: it only shows the address for you to copy.
- Tests for the link (clicks, read-only box, invalid IDs, English) and the adversarial script.

## 3.15.1 — Characters on WoW Forever (no realm, name + surname)
- Fixed: WoW Forever returns an empty realm, so Farol could not identify the character and the completed quests list,
  the gold/rested XP of your characters, saved instances of alts and per-character profiles stayed empty. A fixed
  fallback realm is now used (shown as "this realm").
- WoW Forever characters have a surname: `UnitName("player")` returns ("Name", "Surname"). The character is now
  identified as "Name Surname", so characters with the same first name are not mixed up.
- `/farol gold` no longer stays silent when the character is not identified; it says so.
- `/farol warn status` shows the identified character and realm. New `tests/test_realm.lua`.

## 3.15.0 — Earlier completed quests by ID
- Completed quests window: new option **"Show quests from before recording (ID only)"** (off by default). It lists, after
  the recorded quests, the IDs the game reports as completed (`#3210 (before recording)`), highest first, searchable by ID.
- With recording on, Farol saves each character's completed quest IDs at login (up to 15,000, the highest, validated on
  load); names are still not requested from the server. The list includes some internal markers of the game.
- Tests: earlier IDs (off by default, order, search, old client, validation) and fuzzing.

## 3.14.0 — Completed quests
- New **Completed quests** window (Menu > Tools, `/farol completed`): the quests each of your characters turned in, with
  name, level, the game's unique **quest ID**, zone and date, newest first, a search by name or ID and a character
  menu (your own characters only).
- **Recording starts off** (rule 8): tick "Record turned-in quests" in the window or `/farol completed record on`.
  Up to 2,000 quests per character; validated on load; "Forget characters" also deletes the lists.
- **Total in game** for each character (`C_QuestLog.GetAllCompletedQuestIDs` or `GetQuestsCompleted`), including quests
  from before recording (names are not available without a server request, which Farol does not make).
- New bar item **Completed** (off by default) with each character's total, today's count and the latest quests.
- Turn-ins come from `QUEST_TURNED_IN` (+ the reward window for the name and level); old clients use the system
  message "<quest> completed.". Read-only: no quest is accepted, turned in or abandoned; nothing is sent.
- Options menu: the Bar tab is a little taller (8 items in the Progress group).
- New `tests/test_completed.lua`; fuzzing covers the new saved data.

## 3.13.2 — Security hardening
- Manual security audit of the whole add-on, CI workflow and asset scripts (details in the pull request).
- Fixed: a tampered saved-variables file with a huge loot history, warning history or dungeon log, or a name made
  of hundreds of thousands of spaces, could freeze the game at login (trimming lists one item at a time and the
  `^%s*(.-)%s*$` trim pattern were quadratic). Lists now keep the most recent entries in linear time (`ns.KeepLast`)
  and names are trimmed in linear time (`ns.Trim`). No change for normal saved data.
- New `tests/test_hardening.lua`; SECURITY.md mentions the check.

## 3.13.1 — Text review
- **Clear** in the loot window and the warning history now asks first ("Delete 23 items?"); a second click within
  5 seconds deletes. The dungeon log asks the same way ("Delete 7 runs?"). Empty lists clear at once.
- Real plurals instead of "(s)": "3 free slots", "1 unspent talent point", "3 changes"...
- Texts describe the state, not the color, so they hold with the colorblind option: ammo/reagent limits are
  **warning / critical** (were yellow / red), FPS "good 50+, warning 25+", durability "alert below 20%".
- `/farol items` uses the palette (it was the last place with fixed colors).
- Same words for the same actions: alarms are turned **on/off** and **deleted** like everything else; neutral welcome
  in Portuguese; clearer Warnings tab hint, "Remind in" default, "Quests ready (city/inn)" and "+ Goal" tooltip.
- Loot window footer: scroll position and Clear on the bottom line, the hint above with the full width.

## 3.13.0 — Clearer menu and Undo
- Bar tab: the row now reads **Editing: [Bar 1] [Bar 2] [Bar 3]** (the chosen bar in white; hovering explains that
  switching bars changes nothing), and the presets sit in a box of their own, **Apply preset:**.
- After a preset, the menu says what changed ("Preset Leveling applied to bar 1 (3 changes)") and the **Undo** button
  appears (hidden when there is nothing to undo).
- **Undo** when removing a task (Tasks window, `/farol task undo`) or a farm goal (Goals window, `/farol goal item
  undo`): it goes back to the same place, this session only.
- Tasks window: the type of the new task is now **Type: Daily / Weekly**.
- Gold amounts: the number in the normal text color, only **g / s / c** colored, so yellow always means "warning".
- The counters on the 📝 👜 buttons follow the palette (and the colorblind option, right away).

## 3.12.0 — Accessibility
- New option **Colorblind-friendly colors** (General tab, off by default; `/farol colors colorblind`): good = blue,
  warning = yellow, bad = orange, distinct for protanopia, deuteranopia and tritanopia. All modules use one palette.
- The default red is lighter (contrast on bright scenery 2.9:1 → 3.7:1).
- Windows get an opaque background (the scenery no longer shows through); hint and "empty" texts use a lighter gray.
- The gear next to items is bigger (16 px, 24×24 click area).
- **Tab** moves between number fields (Warnings tab, Goals window), saving only what changed.
- A test keeps status colors in the palette, so the option reaches every module.

## 3.11.1 — Text review and menu fixes
- Bar tab: "Lock" no longer overlaps "Show" (it now sits right after the label, whatever the font); the row reads
  "Bar: [1] [2] [3]  Show  Lock", and the bar buttons are wider so "Bar 2 (off)" fits.
- The dungeon item is now called "Dungeon / raid run" so its gear fits inside the window.
- Order window wider (long names + "(hidden)" no longer touch the arrows); Alarms window and alarm popup wider, with
  long alarm names cut with "..."; warning popup buttons wider so "Remind all in 30 min" fits.
- Every text reviewed in Portuguese and English: "panel" is now "bar" everywhere; Portuguese help uses the Portuguese
  commands (/farol mostrar, esconder, travar, idioma, versao); "(off)" is "(desl.)" in Portuguese; outdated texts fixed
  (Warnings tab instead of window, the "+ Goal" button, profiles in the General tab, Goals window with farm goals,
  /farol warn recommended / none in the usage line).

## 3.11.0 — Simpler menu
- Bar tab: **presets** (Basic, Leveling, Gold & farm, Dungeons) set up the bar in one click, with **Undo**
  (`/farol preset leveling`, `/farol preset undo`); presets only change what you click (nothing turns on by itself).
- A **gear** next to items with settings (Hearthstone, ammo, quests, goals, farm, clock, tasks, dungeon) opens that
  item's window or warning.
- A strip at the bottom of the Bar and Warnings tabs explains the item or warning under the mouse.
- Warnings tab in groups (Gear and bags, Character, Quests and travel, Breaks, How to warn), with **Recommended only**
  and **Turn all off** (`/farol warn recommended`, `/farol warn none`).
- Profile and "Copy from..." moved to the General tab (Profiles, advanced). No setting changed.

## 3.10.0 — Hearthstone
- New bar item **Hearthstone**: where it is bound and the cooldown (`Lighthouse Village · 23m` / `ready` / `no stone`);
  the tooltip shows what time it will be ready.
- On only on a fresh install (approved exception to rule 8); existing players get it off, and the news says where to
  turn it on. Bar items missing from saved data now always arrive off.
- Optional warning (Warnings tab, off): "Hearthstone ready", once per cooldown, after combat and dungeons.
- The gold tooltip shows where each of your characters was bound when they logged out.
- Only reads (item-using and binding APIs added to the forbidden list); nothing sent. The Order window rows are a bit
  shorter so the 28 items fit on smaller screens.

## 3.9.1 — You decide: almost everything starts off
- New project rule: **every new feature starts off**; updating never turns anything on. An automated test keeps the
  exact list of what is on by default (nothing changed in this version).
- After an update, each news line says when the feature is off and where to turn it on
  (e.g. "quest log on the bar — off (turn it on in Menu > Bar)").
- The menu says everything is optional (Bar and Warnings tabs); READMEs and the CurseForge page list what starts on.

## 3.9.0 — Quest log
- New bar item **Quests** (off by default): `Quests 17/20 · 3 ready`, green / yellow / red as the log fills up.
- Tooltip: quests ready to turn in first, then the ones in progress with the objective left and the level colored by
  difficulty; how many are well above your level.
- Two optional warnings (Warnings tab): quest log almost full from N quests (`/farol warn quests 19`) and quests ready
  when you enter a city or inn (`/farol warn ready on`).
- Only reads the quest log (never accepts, turns in, abandons or shares; never opens collapsed categories); nothing sent.
- Images and docs use generic names only (no Blizzard characters, places or items); a test checks it.
- Fix: `/farol warn status` no longer errors if the game blocks the level reading.

## 3.8.0 — Farm goals (items)
- New **farm goals**: pick items to gather (`/farol goal item [link] 40`, shift-click the item, or by name), up to 10
  per character.
- New bar item **Farm** (off by default): `Silk Cloth 27/40`, or `Farm 2/5` (goals done) with several items.
- Tooltip: progress, how many this session, pace per hour and a time estimate; counts the bank when the game reports it.
- **+ Goal** button on each row of the loot window (goal of 20); the **Goals...** window lists the items to change the
  amount or remove them.
- The optional "goal reached" warning also covers farm goals, once per item.
- Only counts items (never moves, sells, uses or loots); nothing is sent. Saved goals are validated on load.
- Fixes: dragging the minimap button no longer errors if the game returns a missing cursor value; a missing
  profession level is skipped safely.

## 3.7.0 — Minimap button
- New **Farol button on the minimap**: click opens the menu, right-click hides/shows every bar at once (this session
  only; `/farol` also brings them back), Shift-click opens the Warnings tab. Drag it around the minimap.
- Modern clients also list Farol in the game's **addon list** next to the minimap (same clicks).
- **General** tab: "Show the minimap button" (on by default) and "Lock the minimap button position";
  `/farol minimap on|off|lock|unlock`.
- Farol's own button: no other addon or library; nothing is sent. The position is validated on load.

## 3.6.0 — Dungeon and raid runs
- Entering a dungeon or raid starts a **run**: time, XP, gold, loot (rares/epics) and deaths of your character.
- New bar item **Dungeon / raid** (off by default): shown only while inside (`Ember Depths 18m · +4.2k XP · +12g`);
  the tooltip has the details and your last time there.
- When you leave: a short summary in your chat (can be turned off).
- New window **Dungeons and raids** (`/farol dungeon`, or **Dungeons...** in the Tools tab): the last 10 runs.
- A `/reload` inside keeps the run; more than 15 minutes away ends it at the last moment seen; visits under one minute
  are not saved. Reads only your own data; no new server request, nothing sent. Saved runs are validated on load.

## 3.5.0 — Gold and level goals
- New **Goals** (`/farol goal`, or **Goals...** in the Tools tab): a gold goal and/or a level goal per character.
- New bar item **Goals** (off by default): `Goal 500g 44% ~27m · Lv 40 36% ~6h 10m` — how much you have and an
  estimate of the time left from this session's gold per hour and XP per hour; green "reached" when done. The
  tooltip shows the estimate ("around 22:41") and the pace.
- Optional warning (off by default, Warnings tab): "Goal reached: 500g!", once per goal.
- Reads only your own gold, level and XP; no new server request, nothing sent. Goals are validated on load.

## 3.4.0 — Tabbed menu
- The options menu now has four tabs: **Bar** (bar 1/2/3, profile, show/lock, the items in six groups, Appearance
  and Order of this bar), **Warnings** (all warnings in sections: gear and bags, character, breaks, how to warn),
  **Tools** (Alarms, Tasks, Loot, History, Summary now — one button each, with what it does) and **General** (what
  applies to all characters: language, server time, session summary, gold of all characters, full tooltip, quick
  buttons, and Restore).
- The separate Warnings window became the Warnings tab; `/farol warn` opens the menu on it. Shorter labels.
- New checkbox for the daily-tasks warning. The same tabs appear in Esc → Options → AddOns → Farol.
- All commands are unchanged.

## 3.3.0 — Daily and weekly tasks
- New **Tasks** window (`/farol task`, or **Tasks...** in the menu): up to 10 tasks per character, each **daily** or
  **weekly**. Tick what you have done; daily tasks reset at the daily reset and weekly ones at the weekly reset.
- New bar item **Tasks** (off by default): `Tasks 3/5`, yellow while something is left, green when all are done;
  the tooltip lists each task.
- Optional warning (off by default): 1 hour before the daily reset, if a daily task is left.
- You tick the tasks yourself — Farol does not check quests or anything in the game. Task names are cleaned and
  everything is validated on load.

## 3.2.0 — Per-character profiles
- New **Profile: [Account ▾]** in the menu: every character uses the account profile by default; choose
  **This character only** to give the current character its own 3 bars (starts as a copy of the account profile).
- **Copy from... ▾** copies the bars of the account or of another of your characters into the profile in use;
  `/farol profile undo` puts them back (this session).
- `/farol profile` (`/farol perfil`): status, `account`, `character`, `copy Name`, `undo`.
- Profiles of your own characters only, validated on load (same limits as the gold list: 20 realms × 60 characters);
  forgetting a character also forgets its profile.

## 3.1.0 — Up to 3 bars
- New **Bar: [Bar 1] [Bar 2] [Bar 3]** buttons at the top of the menu choose which bar the menu, Appearance and Order
  change. Each bar has its own items, position (drag), appearance, layout, lock, hide in combat/instance and order.
- Bars 2 and 3 start off, below bar 1. Turn them on in the menu (pick the bar, tick **Show panel**) or with
  `/farol bar 2 show`; `/farol bar` lists the bars. Right-clicking a bar opens the menu with that bar chosen.
- Alarms, loot, warnings, language and the quick buttons (next to bar 1) stay shared.
- Bars that were never turned on are not created. Saved bars are validated on load like bar 1.

## 3.0.0 — New settings structure (profiles and bars)
- Internal change preparing for multiple bars and per-character profiles: the bar's settings (position, appearance,
  visible items and their order) now live in `profiles.account.bars[1]` inside `FarolDB`.
- Your 2.x settings are converted automatically on the first login: **the bar looks exactly the same**.
- Old and new data go through the same validation as before; tampered profiles fall back to defaults.
- Alarms, loot window, warnings and characters stay account-wide, as before.

## 2.27.0 — Ammo and reagents
- New bar item **Ammo & reagents** (off by default): what your class uses (hunter ammo, soul shards, arcane powder and
  runes, candles, symbols, seeds, ankhs, rogue powders), yellow/red by the limits **you choose** in the Warnings window
  (`/farol warn ammo 400 200`, `/farol warn reagents 10 5`).
- Optional warnings (off by default) below red: once, wait for combat, again after restocking.
- A reagent is tracked only after the character has had one. Farol only counts — it never buys, uses or moves items.

## 2.26.0 — Smaller tooltip
- Each bar item now has its own short tooltip with only its details (e.g. gold: gold, gold/h, your characters,
  their rested XP and lockouts). Hold **Shift**, or hover the edge of the bar, for the full tooltip.
- Long lists (characters, damaged items, lockouts, junk) show at most 5 lines and "and N more".
- Option **Full tooltip** in the Appearance window (`/farol appearance tooltip`) for the old behavior.
- Dragging the bar and right-clicking for the options still work anywhere on the bar.

## 2.25.0 — Saved instances
- The Resets tooltip lists your saved instances (raid/dungeon lockouts) with bosses killed and time to reset; the
  gold tooltip shows where your other characters are saved (saved on logout; expired lockouts disappear).
- `/farol lockouts` (`/farol instancias`) lists everything; `/farol warn status` shows the count.
- Reads the game's saved-instance list; asks the server (RequestRaidInfo, like the Raid window) once at login and
  at most once a minute after that. Saved data validated on load.

## 2.24.1
- The list of news after an update shows one item per line (easier to read).

## 2.24.0 — Getting started
- First time: a welcome in your chat explains that the bar starts with the basics and how to turn on the rest
  (right-click the bar). After an update: the news since your version are listed once. `/farol news` shows them again.
  Nothing is turned on automatically.
- Options menu: counter "Bar items: 6 of 21 on" and, on hover, what each item shows (both languages).
- Bar tooltip: "Right-click: options (15 more items you can turn on)".
- Fix: when a tampered file had too many realms/characters, the ones kept were random (Lua 5.4 shuffles tables);
  now the most recently active are kept, in a fixed order.

## 2.23.0 — Rested XP of your characters
- On logout Farol saves your rested XP and whether you were in an inn/city; the gold tooltip shows an estimate for
  your other characters (classic rules: 5% of a level per 8 h in an inn/city, 1/4 of that outside, up to 150%) with
  "full" or the time until full.
- Optional warning (off by default): at login, another character has full rested XP. `/farol warn rested on|off`
  (`descansado` in Portuguese — `descanso` still means the break reminder).
- New test: command alias tables cannot repeat a name (found a clash between the two "rest" words).

## 2.22.0 — Gold of all your characters
- Farol remembers the gold and level of each of your characters (only on your computer) and the gold tooltip lists
  them per realm, richest first, with the total and when you last played each one.
- Option **Gold of all characters on the bar** (off by default): `123g 45s 67c (Total 1482g 10s)`.
- `/farol gold` lists them; `/farol gold forget Name` or **Forget characters** in the options (click twice to
  confirm) removes characters you no longer play. Saved names and values are validated on load (limits: 20 realms,
  60 characters each).

## 2.21.0 — Junk value
- New bar item **Junk in bags** (off by default): vendor value of gray items and the slots they take
  (`Junk 3g 26s (3)`); the tooltip lists the most valuable ones. Farol only shows it — it never sells.
- The bag warning now says how much junk you can sell.
- Works with the modern (`C_Container`) and old (`GetContainerItemInfo`) APIs; `/farol warn status` shows which.
- Robustness: a strange bag count from the game can no longer cause an endless loop. The forbidden-API test now also
  blocks selling, moving, destroying or equipping items and training/abandoning professions.

## 2.20.0 — Professions
- New bar item **Professions** (off by default): main professions with level / training limit (yellow when close,
  red at the limit, green at 300); the tooltip lists all of them with the points gained this session.
- New warning (on by default): a profession at its training limit → "find a trainer to keep leveling"; once per
  limit, never at 300/300; waits for combat; Silence / Remind; `/farol warn professions off`.
- Works with the modern (`GetProfessions`) and classic (`GetSkillLineInfo`) APIs; `/farol warn status` shows which.

## 2.19.0 — Break and water reminders, flexible "Remind"
- New optional **break** and **drink water** reminders, **off by default**: choose the interval (15–240 min) and
  whether they may show during fights, raids and dungeons (by default they wait). Silence = until the end of the session.
- **Remind in [N min ▾]**: every warning has a dropdown with 2, 5, 10, 15 or 30 minutes; the default (30) is set in
  the Warnings window. `/farol warn remind 10`, `/farol warn default 10`.
- Several warnings at once now appear **together in one window**, each with its own buttons, plus **Silence all**
  and **Remind all**. One reminder per warning type; solved problems are not reminded; reminders end on `/reload`.
- New settings validated on load and added to the fuzz test.
- Security review: turning a reminder off removes its open warning; the combat check is protected (if the game
  API fails, warnings wait instead of stopping); new permanent test against generic global names.

## 2.18.0 — Session summary
- `/farol summary` (`/farol resumo`) shows the current session **in your own chat**: gold and gold per hour, XP,
  levels and XP per hour, reputation (standing before → after), loot (rares, epics, legendaries) and warnings.
- On logout the summary is saved per character and shown **the next time you log in** ("last session"); not after
  `/reload`, and sessions under 5 minutes are not saved. Option **Session summary at login** (on by default) and
  `/farol summary on|off`.
- The saved summary holds numbers only and is validated on load (tampered values fall back or are discarded).

## 2.17.0 — Loot dates
- The recent loot window shows the day before the time: **Today 21:42**, **Yesterday 21:27** or the date
  (**Nov 8 21:12** / **08/11 21:12**; the year is added for older years). The day is dimmed so the item stands out.
- Hovering an item adds the full date to its tooltip ("Looted: Sunday, Nov 8, 2026 at 21:12").
- Works across midnight and daylight saving time; invalid saved dates show `--`; fractional timestamps are rounded
  down instead of failing on newer Lua engines (found in the security review).

## 2.16.1 — Security review
- Server time is validated (whole hours 0–23, minutes 0–59) before use in the clock, alarms and reset tooltip;
  an invalid or blocked value shows `--` (server-time alarms wait) instead of a wrong time or an error.

## 2.16.0 — Resets
- New bar item **Resets** (off by default): countdown to the daily and weekly reset (`Daily 5h 12m · Weekly 2d 4h`);
  the tooltip shows when each happens in local and server time.
- Uses `C_DateAndTime` (modern) or `GetQuestResetTime` (old clients, daily only); `/farol warn status` shows which.

## 2.15.1 — Security review
- Reputation: infinite values are rejected, progress always stays between 0% and 100%, odd standings show `?`.
- Faction names are shown as plain text (`|` cannot create links/icons) and are cut at 48 bytes without breaking letters.

## 2.15.0 — Reputation
- New bar item **Reputation** (off by default): watched faction, standing in the game's colors, progress %,
  reputation per hour; the tooltip adds progress and the time to the next standing.
- Works with the modern (`C_Reputation`) and old (`GetWatchedFactionInfo`) APIs; `/farol warn status` shows which one.

## 2.14.1 — Security review
- Fixed: corrupted saved history dates (infinite/NaN) no longer break the warning history and loot windows.
- Fuzz tests for commands, loot messages and tampered saved data.
- GitHub Actions pinned by commit SHA; `SECURITY.md` with private vulnerability reporting.

## 2.14.0 — Flexible bar
- Drag the grip at the bottom-right corner to choose the bar width; items rearrange into **left-aligned columns**
  (one line, one column or anything in between). Height adjusts automatically.
- "Vertical bar" option replaced by **One line / One column** shortcuts (old vertical setting migrates to one column).

## 2.13.1
- Fixed: vertical bar background was taller than the text; quick buttons move to the top corner.

## 2.13.0 — Bar order
- Choose the order of the bar items with ▲/▼ arrows (Order... window, `/farol order`).

## 2.12.0
- Separate **text size** (8–24) and **icon size** (10–32) options.

## 2.11.2
- Fixed: windows opened from the options menu could appear behind it.

## 2.11.1
- Fixed: unspent talent warning on WoW Forever (all talent sources are checked, plus a level-based estimate).

## 2.11.0
- Quick **loot button** 👜 next to the bar, with a new-items counter.

## 2.10.0
- One **icon** for every bar item.
- **History of the last 10 warnings**: note button 📝 with unread counter, key binding and `/farol history`.

## 2.9.0
- Warnings for **unspent talent points** and **lower-rank spells** on the action bars (never changes the bars).
- Every warning offers **Silence** or **Remind in 30 min**.

## 2.8.0 — Appearance
- Scale, background opacity, border, vertical bar, hide in combat and hide in instances.

## 2.7.0
- **Durability** and **bag** warnings (on screen and in your own chat, warns once).

## 2.6.0
- **XP per hour** (with time to next level) and **gold per hour**; session reset.

## 2.5.1
- Automated test suite and CI. Fixed: chat help showed broken `|` separators.

## 2.5.0
- Loot window: dropdown menus for count and quality filter; resizable window.

## 2.4.0
- Original lighthouse icon (AddOns list, menu, tooltip) and CurseForge materials.

## 2.3.0
- **Recent loot window** (last 5/10/15/20 items, quality filter, per-character history).

## 2.2.0
- Configurable alarm snooze (1–60 minutes).

## 2.1.0
- **Clock alarms** (local or server time) with snooze and stop.

## 2.0.0 — Renamed to Farol
- Renamed from "WoW Forever Info" to **Farol** (`/farol`) so it does not look like an official Blizzard product.

## 1.5.0
- Nine more bar items: memory, speed, bags, session gold, XP, clock, session time, friends, guild.

## 1.4.0
- Options menu with checkboxes.

## 1.3.0
- Zone and durability items, show/hide per item, hover tooltip.

## 1.2.0
- Slash command `/wfi`.

## 1.1.x
- Portuguese / English. WoW Forever support (Interface 16001; the client reads `_Mainline.toc`).

## 1.0.0
- First version ("WoW Forever Info"): FPS, latency, coordinates and gold.
