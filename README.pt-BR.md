# Farol

**Português** | [English](README.md)

**Farol** é um addon **gratuito, de código aberto e não oficial** para WoW Forever: mostra um painel pequeno e arrastável com
**FPS · latência · memória · coordenadas · zona · velocidade · Pedra de Regresso · durabilidade · bolsas · valor do lixo · munição e reagentes · ouro · ouro da sessão · ouro/hora · XP ·
XP/hora · reputação · profissões · metas de ouro/nível · metas de farm (itens) · diário de missões · missões concluídas · horário · resets diário/semanal · tarefas · anotações · itens guardados · tempo de sessão · masmorra atual · amigos · guilda** — você escolhe o que aparece (31 itens).
Passe o mouse no painel para ver um tooltip com detalhes. Também tem **alarmes do relógio**, **janela de últimos
saques** e **avisos** (durabilidade, bolsas, talentos não gastos, magias de grau antigo).

## Você decide: quase tudo vem desligado

O Farol respeita a sua escolha: **só funciona o que você ligar**, e **toda função nova chega desligada** — atualizar
o addon nunca liga nada sozinho (um teste automático garante isso).

| Vem ligado na primeira vez | Todo o resto vem desligado |
|---|---|
| Barra com o básico: FPS, latência, coordenadas, zona, Pedra de Regresso, durabilidade e ouro (7 de 31 itens) | Os outros 24 itens da barra e a 2ª e 3ª barras |
| Avisos de durabilidade, bolsas, talentos não gastos, magias de grau antigo e profissões (com som) | Munição, reagentes, pausa, água, tarefas, metas, missões, descanso dos personagens |
| Resumo da sessão ao entrar e ao sair de masmorra — só no **seu** chat | Tooltip completo, horário do servidor, ouro de todos os personagens, esconder em combate |
| Botão no minimapa | Perfis por personagem, alarmes, tarefas, metas |

- **Para ligar ou desligar:** clique com o botão direito na barra (ou `/farol menu`) — passe o mouse em cada item para
  ver o que ele mostra. Tudo o que vem ligado também pode ser desligado.
- **Depois de uma atualização**, o Farol diz uma vez quantas novidades há: uma faixa na Início abre a página **Novidades**, onde
  dá para ligar cada uma (`/farol novidades` abre de novo; com janelas soltas, o chat mostra as 5 mais recentes). Quem já usa o addon mantém exatamente o que escolheu.

## Instalação

> **Vindo do "WoW Forever Info"?** O addon mudou de nome. Apague a pasta antiga
> `Interface/AddOns/WoWForeverInfo` antes de instalar o `Farol`. As configurações antigas não são
> levadas junto (é só marcar seus itens de novo no menu), e o comando agora é `/farol`.

1. Instale pelo **[CurseForge](https://www.curseforge.com/wow/addons/farol)**, ou baixe este repositório (botão **Code → Download ZIP**).
2. Copie a pasta `Farol` para `World of Warcraft/_forever_/Interface/AddOns/`
   (a pasta final deve ser `_forever_/Interface/AddOns/Farol/Core.lua`).
   Outros clientes usam a própria pasta, como `_retail_` ou `_classic_era_`.
3. Na tela de personagens, clique em **AddOns** e ative **Farol**.
   Se aparecer "desatualizado", marque **Carregar AddOns desatualizados**.

## Comandos

| Comando             | O que faz |
|---------------------|--------------------------------------------------------|
| `/farol`            | Mostra/oculta o painel |
| `/farol menu`       | Abre o menu de opções (ou clique direito no painel) |
| `/farol saque`      | Abre a janela de últimos saques |
| `/farol saque limpar`| Apaga o histórico de saques deste personagem |
| `/farol sessao zerar`| Recomeça ouro da sessão, ouro/h, XP/h, rep/h e tempo |
| `/farol novidades [tudo]` | O que mudou no Farol: abre a página Novidades (`tudo`: a lista inteira no chat) |
| `/farol instancias` | Instâncias salvas (bloqueios de raide) deste e dos outros personagens |
| `/farol resumo`     | Resumo da sessão atual (ouro, XP, reputação, saques, avisos) |
| `/farol ouro`       | Ouro de todos os seus personagens deste reino |
| `/farol ouro total on` / `off` | Mostra / esconde o total do reino ao lado do ouro na barra |
| `/farol ouro esquecer Nome` | Esquece um personagem que você apagou ou não usa mais (`/farol ouro desfazer` traz de volta) |
| `/farol resumo on` / `off` | Mostra / não mostra o resumo da última sessão ao entrar |
| `/farol aviso`      | Abre o menu na aba Avisos (durabilidade, bolsas, talentos, graus de magia, pausa, água) |
| `/farol aviso status`| Mostra o que o Farol consegue ler no seu cliente (talentos, reputação, resets) |
| `/farol historico`  | Últimos 10 avisos (também pelo botão ao lado da barra ou por atalho de teclado) |
| `/farol aparencia`  | Abre a janela de aparência (escala, fundo, formato, esconder em combate) |
| `/farol ordem`      | Escolhe a ordem das informações na barra |
| `/farol meta`       | Metas de ouro e de nível com estimativa de tempo (`/farol meta ouro 500`, `/farol meta nivel 40`) |
| `/farol pacote`     | Liga um pacote de itens: `basico` (volta ao básico), `upando`, `farm`, `masmorras`; `desfazer` |
| `/farol meta item`  | Metas de farm: `/farol meta item [link] 40` (Shift + clique no item) ou pelo nome; `remover`, `limpar` |
| `/farol minimapa`   | Mostra/esconde ou trava o botão do minimapa (`on`, `off`, `travar`, `destravar`) |
| `/farol masmorra`   | Suas 10 últimas masmorras e raides: tempo, XP, ouro, saques, mortes |
| `/farol combate`    | Registro de combate: suas 50 últimas lutas, habilidades, quem te acertou, participantes (`ligar`/`desligar`/`limpar`) |
| `/farol linha`      | Linha do tempo: ouro da conta, de onde veio, níveis e masmorras dia a dia, até 90 dias (`ligar`/`desligar`/`limpar`, `30`/`60`/`90`) |
| `/farol compras`    | Lista de compras: tudo o que os planos de fabricar e as metas de farm pedem, quanto você tem e o que falta (`metas` cria as metas de farm) |
| `/farol semana`     | Sua semana: os últimos 7 dias no chat; `ligar`/`desligar` mostra o cartão na Início da Central |
| `/farol quem`       | Quem jogar agora: qual personagem tem mais coisa esperando (correio vencendo, descanso cheio, algo pronto para fabricar); `ligar`/`desligar` mostra o cartão na Início da Central |
| `/farol checklist`  | Checklist da semana: as tarefas diárias e semanais de todos os personagens numa grade (feita / falta / não usa); `ligar`/`desligar`, `limpar` apaga as cópias (pede 2 vezes) |
| `/farol gastos`     | Para onde vai o ouro: seus gastos por categoria (consertos, compras, treinamento, voos, correio, leilão, outros) na sessão, hoje, em 7 e 30 dias — uma estimativa; `ligar`/`desligar`, `limpar` (pede 2 vezes) |
| `/farol exportar`   | Copiar configurações: suas barras, avisos, alarmes e opções num código de texto para copiar (`/farol importar` abre a caixa para colar um código, com prévia e Desfazer) |
| `/farol profissoes` | Profissões da conta: as profissões de todos os personagens, quem precisa treinar e até 5 metas de profissão; `ligar`/`desligar`, `meta <profissão> [nível]`, `tirar <n>`, `limpar` (pede 2 vezes) |
| `/farol recordes`   | Recordes pessoais: seu melhor dia, sessão, nível, masmorra e luta; `ligar`/`desligar` mostra o cartão na Início da Central, `aviso ligar`/`aviso desligar` avisa ao bater um recorde, `limpar` apaga (pede 2 vezes) |
| `/farol correio`    | Correio: cartas com itens ou ouro de todos os personagens e quando expiram (`lista`/`ligar`/`desligar`/`aviso`/`limpar`) |
| `/farol receitas`   | Receitas: as receitas aprendidas de todos os personagens; com texto, quem sabe fazer (`/farol receitas bandagem`; `lista`/`ligar`/`desligar`/`tooltip`/`limpar`) |
| `/farol reputacoes` | Reputações: todas as facções, o que subiu hoje e na semana e em quantos dias chega ao próximo nível (`/farol reputacoes guarda`; `ligar`/`desligar`/`aviso`/`tooltip`/`limpar`) |
| `/farol buscar`     | Busca na Central: procure em tudo do Farol e vá direto ao lugar (`/farol buscar lã`; `ligar`/`desligar`) |
| `/farol onde`       | Onde está o item: procure um item nas bolsas, no banco e no que está vestido de todos os seus personagens (`/farol onde lã`; `tooltip`/`limpar`) |
| `/farol concluidas` | Missões concluídas de cada personagem (lista com busca e total); `registrar on\|off` |
| `/farol chat Nome`  | Em qual janela de chat o Farol escreve (ex.: uma aba "Farol"); `/farol chat principal` volta ao padrão |
| `/farol origem on\|off` | Mostra de onde vem o XP e o ouro da sessão (missões, monstros, saque, comerciante) |
| `/farol diagnostico` | Mostra no seu próprio chat como o jogo respondeu (personagem, reino, ouro, último logout, eventos); só leitura |
| `/farol central`    | Central do Farol: todas as janelas num painel com barra lateral; `off` = janelas soltas; `funcoes` (ou `passos`) = Funções; `lateral todas|ligadas` = lateral completa ou enxuta; `tamanho 70-130` = tamanho da Central; `visual on/off` = Central moderna / clássica |
| `/farol guardar`    | Itens guardados para depois: motivo, quando ficam úteis, lembretes (`[item]: motivo`, `lista`, `tirar N`, `desfazer`) |
| `/farol notas`      | Bloco de notas da conta: até 10 anotações com caixinha de concluída (`nova Título`, `lista`, `desfazer`) |
| `/farol tarefa`     | Lista de tarefas diárias e semanais (zera sozinha; `/farol tarefa add Nome`) |
| `/farol perfil`     | Perfil da conta ou só deste personagem; copiar de outro (`/farol perfil copiar Nome`) |
| `/farol barra 2 mostrar` | Liga a barra 2 (ou 3) e escolhe ela para o menu, a Aparência e a Ordem (`/farol barra` lista as barras) |
| `/farol alarme`     | Abre a janela de alarmes |
| `/farol alarme add 07:30`| Cria um alarme (veja abaixo) |
| `/farol soneca`     | Adia o alarme que está tocando (tempo configurado, padrão 5 min) |
| `/farol parar`      | Para o alarme que está tocando |
| `/farol lock`       | Trava/destrava o painel (arraste com o botão esquerdo) |
| `/farol reset`      | Volta o painel para a posição padrão |
| `/farol show <item>`| Mostra um item na barra |
| `/farol hide <item>`| Esconde um item da barra |
| `/farol itens`      | Lista os itens e o que está visível |
| `/farol ajuda`      | Os comandos principais; `/farol ajuda <assunto>` (barra, personagens, progresso, itens, dia, geral), `/farol ajuda tudo` para a lista completa ou `/farol ajuda <comando>` para um só |
| `/farol version`    | Mostra a versão do cliente e o número de **Interface** |
| `/farol objetivo ouro` | Liga as funções para o seu jeito de jogar (`nivel`, `ouro`, `personagens`, `masmorras`, `basico`; `desfazer` volta) |
| `/farol lang pt`    | Interface em português |
| `/farol lang en`    | Interface em inglês |
| `/farol lang auto`  | Segue o idioma do cliente (padrão) |

## Menu de opções

Marque ou desmarque cada item, sem precisar de comandos. Abra de qualquer um destes jeitos:

- **Clique no botão do Farol no minimapa** (ou na lista de addons do jogo ao lado do minimapa, nos clientes modernos)
- **Clique direito** no painel
- Digite `/farol menu`
- **Esc → Opções → AddOns → Farol**

O menu tem **quatro abas**:

- **Barra** — o que é da barra escolhida: **Editando: Barra 1 / 2 / 3** (só escolhe qual barra você está editando,
  não muda nada), **Mostrar** e **Travar**; num quadro à parte, **Aplicar pacote:** com os **pacotes prontos**
  (**Básico** volta ao básico; **Upando**, **Ouro e farm** e **Masmorras** ligam um conjunto de itens que combinam;
  depois de aplicar, o menu diz o que mudou e aparece **Desfazer** para voltar como estava — também
  `/farol pacote upando` / `/farol pacote desfazer`); os itens em grupos
  (Desempenho, Lugar, Equipamento e bolsas, Ouro, Progresso, Tempo e social), com uma **engrenagem** ao lado dos que
  têm configuração (ela abre a janela ou o aviso daquele item); uma **faixa embaixo explica o item sob o mouse**; e os
  botões **Aparência...** e **Ordem...** desta barra.
- **Avisos** — todos os avisos em grupos: Equipamento e bolsas, Personagem, Missões e viagem, Pausas, Como avisar
  (som, "Lembrar em", testar, histórico). No topo, **Só os recomendados** e **Desligar todos**
  (`/farol aviso recomendados` / `/farol aviso nenhum`); embaixo, a explicação do aviso sob o mouse. `/farol aviso`
  abre o menu nesta aba.
- **Ferramentas** (só nas janelas soltas; na Central, use a lateral) — um botão para cada janela, com o que ela faz: Alarmes, Tarefas, Metas, Masmorras, **Missões concluídas**, Saques, Histórico e **Resumo agora**.
- **Geral** — o que vale para todos os seus personagens, em seções: **Idioma** (Auto / Português / English);
  **Chat e mensagens** (qual aba do chat, resumo da sessão ao entrar, de onde vem o XP e o ouro); **Barra e relógio**
  (hora do servidor, ouro de todos os personagens e o botão **Aparência...** para tooltip completo, botões rápidos,
  tamanho e fundo); **Minimapa e acessibilidade** (botão do minimapa mostrar / travar, cores para daltonismo);
  **Perfis (avançado)**: as mesmas barras em todos os personagens ou só neste, e **Copiar de...**; e, separado em
  vermelho, **Restaurar e apagar**: posição da barra, zerar sessão e **esquecer personagens** (pede um segundo clique).

**Botão no minimapa:** clique = menu, **clique direito = esconde/mostra todas as barras de uma vez** (só nesta sessão —
bom para prints; `/farol` também traz de volta), Shift + clique = aba Avisos. Arraste em volta do minimapa (se não
estiver travado). `/farol minimapa on|off|travar|destravar`. É um botão do próprio Farol — não precisa de outro addon
nem de biblioteca.

Aperte **Esc** para fechar. Se esconder a barra, use `/farol menu` para trazê-la de volta.

### Até 3 barras

No alto do menu, **Editando: [Barra 1] [Barra 2] [Barra 3]** escolhe qual barra o menu, a **Aparência...** e a
**Ordem...** mudam. Escolha **Barra 2**, marque **Mostrar** e os itens que quiser: cada barra tem **itens,
posição, aparência (escala, fundo, texto, formato, esconder em combate) e ordem próprios**. O clique direito numa barra
abre o menu já com ela escolhida. As barras 2 e 3 começam desligadas (e abaixo da barra 1); também dá para usar
`/farol barra 2 mostrar` / `/farol barra 2 esconder`. Alarmes, saques, avisos, idioma e os botões rápidos (📝 👜, ao lado
da barra 1) são compartilhados.

### Perfis: da conta ou só deste personagem

**Perfil: [Conta ▾]** no menu: por padrão todos os personagens usam o perfil da **conta** (as mesmas barras).
Escolha **Só este personagem** para dar ao personagem atual barras só dele (começa como cópia do perfil da conta; o
da conta continua guardado). **Copiar de... ▾** copia as 3 barras da conta ou de outro personagem seu para o perfil em
uso — `/farol perfil desfazer` volta como estava (até você sair do jogo). Comandos: `/farol perfil`,
`/farol perfil conta`, `/farol perfil personagem`, `/farol perfil copiar Nome` (ou `conta`). Só perfis dos seus
próprios personagens; esquecer um personagem (`/farol ouro esquecer Nome`) também esquece o perfil dele.

## Alarmes do relógio

Crie até **10 alarmes**, cada um com **hora local** ou **hora do servidor (do jogo)**, e um nome opcional.

- Abra a janela pelo botão **Alarmes...** no menu de opções, ou digite `/farol alarme`.
- Digite hora e minutos, clique em **Local/Servidor** para escolher o relógio, dê um nome se quiser e clique em **Adicionar**.
- Marque ou desmarque um alarme para ativar/desativar; **X** apaga. **Testar som** toca o som do alarme.
- **Tempo da soneca:** digite de 1 a 60 minutos e aperte **Enter** (padrão 5). O botão Soneca mostra o tempo atual.

Quando o alarme dispara, ele toca um som e mostra uma mensagem **só na sua janela de chat** — nada é
enviado ao servidor ou a outros jogadores — e aparece uma janelinha com **Soneca** e **Parar**.
Ele **repete a cada 30 segundos** até você apertar soneca ou parar. Um alarme ativado volta a tocar no dia seguinte.
Os alarmes funcionam mesmo com o painel escondido, e o item Horário mostra um ícone de relógio quando há alarme ativo.

Comandos no chat:

| Comando                                              | O que faz                                      |
|------------------------------------------------------|------------------------------------------------|
| `/farol alarme add 07:30`                            | Alarme às 07:30 (hora local)                   |
| `/farol alarme add 22:15 servidor Raide`             | Alarme às 22:15 do servidor com o nome "Raide" |
| `/farol alarme lista`                                | Lista os alarmes com seus números              |
| `/farol alarme ativar 2` / `/farol alarme desativar 2` | Ativa / desativa o alarme número 2           |
| `/farol alarme remover 2`                            | Apaga o alarme número 2                        |
| `/farol alarme soneca 10`                            | Define a soneca para 10 minutos (1 a 60)       |
| `/farol soneca`                                      | Adia pelo tempo configurado                    |
| `/farol soneca 15`                                   | Adia só desta vez por 15 minutos               |
| `/farol parar`                                       | Para o alarme tocando                          |

Os alarmes só tocam com o jogo aberto. Um alarme não dispara no mesmo minuto em que foi criado, nem
depois de um `/reload` dentro desse minuto (isso evita alarmes falsos).

## Aparência

Abra **Aparência...** no menu de opções (ou `/farol aparencia`). Na Central moderna (3.82), as mesmas opções vêm em quatro
cartões: Tamanho, Formato, Botões e tooltip, Esconder a barra.

- **Escala** de 50% a 200% e **opacidade do fundo** de 0% a 100% (0% = só o texto flutuando na tela), com botões [-]/[+].
- **Tamanho do texto** de 8 a 24 e **tamanho dos ícones** de 10 a 32, separados (a escala aumenta tudo junto). A barra
  e os botões ao lado se ajustam sozinhos.
- **Formato livre**: arraste a **alça no canto inferior direito da barra** (com a barra destravada) para escolher a
  largura. As informações se reorganizam em **colunas alinhadas à esquerda** que caibam: larga = uma linha, estreita =
  uma informação por linha, e no meio = 2, 3, 4… colunas. A altura se ajusta sozinha. Atalhos: **Uma linha** / **Uma
  coluna**. Travar a barra (`/farol lock`) esconde a alça.
- **Mostrar borda**, **mostrar ícones na barra** (um por item) e **mostrar o botão do histórico de avisos**, **mostrar o botão de saques**, **mostrar o botão das anotações** (desligado) e **tooltip completo** (todas as informações em qualquer item).
- **Esconder em combate** (volta quando a luta acaba) e **esconder em masmorras, raides, arenas e campos de batalha**.
  Os alarmes e os avisos continuam funcionando com a barra escondida.
- **Restaurar padrão** volta tudo ao normal.

Comandos: `/farol aparencia escala 120`, `/farol aparencia fundo 40`, `/farol aparencia texto 14`, `/farol aparencia icones 20`, `/farol aparencia linha`, `/farol aparencia coluna`, `/farol aparencia largura 400`,
`/farol aparencia borda`, `/farol aparencia combate`, `/farol aparencia instancia`, `/farol aparencia icones` (liga/desliga),
`/farol aparencia botao` (botão do histórico de avisos), `/farol aparencia botaosaques`, `/farol aparencia tooltip`,
`/farol aparencia padrao`.

## Avisos de durabilidade e bolsas

O Farol avisa **uma vez** quando a sua peça mais gasta fica abaixo de **20%** de durabilidade, e quando sobram
**2 ou menos** espaços nas bolsas (com um aviso separado de "Bolsas cheias!"). O aviso aparece **no centro da
tela e no seu chat** (nada é enviado a ninguém), com o som de checagem de prontidão do jogo.
Quando há lixo para vender, o aviso de bolsas diz: "… Há 3 espaço(s) com lixo (3g 26s) para vender."

- Só avisa de novo depois que a situação melhora (você reparou / liberou espaço), e no máximo uma vez a cada
  5 minutos, para não ficar repetindo enquanto você saqueia ou vende.
- Abra a aba **Avisos** do menu (ou `/farol aviso`) para ligar/desligar cada aviso, mudar os limites
  (durabilidade 5–50%, bolsas 0–10 espaços), desligar o som ou testar.
- Comandos: `/farol aviso durab 25`, `/farol aviso bolsas 4`, `/farol aviso durab off`, `/farol aviso som off`.

### Talentos e graus de magia

- **Pontos de talento não gastos:** "Você tem 2 ponto(s) de talento para gastar." Avisa ao entrar e a cada ponto novo.
- **Magias de grau antigo nas barras de ação:** "Bola de Fogo (Grau 3) — você já tem o Grau 5". O Farol lê seu
  grimório e suas barras e avisa uma vez por magia até você trocar. Ele **nunca** mexe nas suas barras (isso seria
  automação): quem arrasta o grau novo é você.
- Esses dois avisos nunca aparecem no meio da luta; esperam o combate acabar.
- `/farol aviso status` mostra o que o Farol consegue ler no seu cliente: os pontos não gastos, o resultado de **cada**
  fonte de talentos (o nome da função do jogo mudou entre versões do WoW, então o Farol consulta todas e usa o maior
  valor, além de uma estimativa pelo nível: nível − 9 menos os pontos gastos) e as magias de grau antigo encontradas. Para desligar: `/farol aviso talentos off` / `/farol aviso graus off`.

### Munição e reagentes

O item **Munição e reagentes** (desligado por padrão) conta o que a sua classe usa: munição do caçador, Fragmentos
de Alma do bruxo, Pó Arcano e runas do mago, velas do sacerdote, símbolos do paladino, sementes e reagentes de Dádiva
do druida, Ankhs do xamã, pós do ladino. **Você escolhe os limites de atenção e crítico** na aba Avisos
(padrão: munição 400 / 200, reagentes 10 / 5; o crítico precisa ser menor que o de atenção, 0 em atenção = sem
atenção; na barra, atenção = amarelo e crítico = vermelho, ou laranja com as cores para daltonismo), ou com `/farol aviso municao 400 200` e `/farol aviso reagentes 10 5`. Os avisos opcionais (desligados por
padrão) aparecem uma vez abaixo do vermelho, esperam a luta acabar e voltam depois que você reabastecer:
"Munição: 150 acabando — reabasteça antes de sair da cidade." Um reagente só passa a ser acompanhado depois que o
personagem já teve pelo menos um (um mago de nível 10 não é avisado sobre Pó Arcano). O Farol só **conta** — nunca
compra, usa ou move itens. `/farol aviso status` mostra o que foi encontrado.

### Profissões: procure um instrutor

No estilo clássico, as profissões param de subir em cada limite de treinamento (75, 150, 225, 300). Quando uma
chega ao limite, o Farol avisa uma vez: "Mineração 150/150 no máximo do treinamento — procure um instrutor para
continuar subindo." Avisa de novo no próximo limite depois que você treinar, nunca no último (300/300). Várias ao
mesmo tempo aparecem num aviso só. Espera a luta acabar, tem Silenciar / Lembrar como os outros e desliga com
`/farol aviso profissoes off` ou na janela de Avisos. `/farol aviso status` mostra as profissões lidas e qual
função do jogo respondeu.

### Lembretes de pausa e de beber água

Dois lembretes opcionais, **os dois desligados por padrão**, que você liga na janela de Avisos:

- **Lembrete de pausa**: "Você está jogando há 2h 00m — que tal uma pausa?"
- **Lembrete de beber água**: "Hora de beber água!"
- Você escolhe o intervalo de cada um (**15 a 240 minutos**; padrão 120 e 45). A contagem começa no login (ou
  quando você liga / muda o intervalo) e se repete.
- **Também em lutas, raides e masmorras** (desmarcado por padrão): desmarcado, um lembrete que vence durante uma
  luta ou dentro de masmorra, raide, arena ou campo de batalha **espera** e aparece assim que você sair.
- **Silenciar** desliga aquele lembrete até o fim da sessão (ele volta no próximo login).
- Comandos: `/farol aviso pausa 90`, `/farol aviso agua 30`, `/farol aviso pausa on` / `off`,
  `/farol aviso agua lutas on` / `off`.

### Silenciar ou lembrar depois

Cada aviso abre uma janelinha com duas opções:

- **Silenciar**: o aviso fica quieto e só volta se a situação mudar (ex.: você reparou e a durabilidade caiu de
  novo, ou ganhou um ponto de talento novo).
- **Lembrar em [30 min ▾]**: escolha **2, 5, 10, 15 ou 30 minutos** no menu; se o problema continuar, o aviso
  aparece de novo. O tempo que já vem escolhido é definido na janela de Avisos (padrão 30).

- **Vários avisos ao mesmo tempo aparecem juntos** numa janela só, uma linha para cada (com o próprio
  Silenciar / Lembrar), e mais **Silenciar todos** e **Lembrar todos em [N min ▾]**.
- Um lembrete por tipo de aviso: lembrar de novo troca o horário anterior. Lembrete de um problema que já foi
  resolvido (você reparou, gastou os pontos…) é descartado. Os lembretes acabam no `/reload` ou ao sair do jogo.
- No chat: `/farol aviso silenciar` e `/farol aviso lembrar [minutos]` (todos os avisos abertos), `/farol aviso padrao 10`.
- **Nada fica cortado (desde a 3.21):** um aviso longo quebra em até 3 linhas e a janela cresce na altura; passe o
  mouse num aviso para ver o texto inteiro, do que ele trata e onde ajustar. Arraste a **alça ◢** no canto para deixar
  a janela mais larga ou mais estreita (fica salvo; clique direito na alça ou **Posição padrão** volta à largura padrão).

### Histórico de avisos

Os **10 últimos avisos** (com data e hora) ficam guardados por personagem. Para abrir:

- clique no **botão de bilhete ao lado da barra**: um número vermelho mostra quantos avisos novos você ainda não viu;
- um **atalho de teclado** à sua escolha: Esc → Opções → Teclas de atalho → AddOns → Farol (usa o `Bindings.xml`
  oficial do jogo; só abre a janela);
- `/farol historico`, ou **Histórico...** na janela de Avisos.

## Metas de ouro e de nível

Escolha uma meta — **ouro** (por exemplo 500 de ouro) e/ou um **nível** (por exemplo 40) — com `/farol meta`, **Metas...**
na aba Ferramentas do menu, ou `/farol meta ouro 500` / `/farol meta nivel 40`. O item **Metas** da barra (desligado por
padrão) mostra quanto de cada meta você já tem e uma **estimativa** do tempo que falta pelo ritmo da sessão (ouro por
hora, XP por hora): `Meta 500g 44% ~27m · Nv 40 36% ~6h 10m` (amarelo enquanto falta, verde "alcançada"). O tooltip
mostra quanto você tem, a estimativa ("por volta das 22:41") e o ritmo. A estimativa de nível supõe que cada nível que
falta custa o XP do nível atual — use como referência. Aviso opcional (desligado): **"Meta alcançada: 500g!"**, uma vez
por meta. As metas são de cada personagem. `/farol meta limpar [ouro|nivel]` apaga.

### Metas de farm (itens)

Para juntar material de profissão, de missão ou de reputação: `/farol meta item [link] 40` (digite o comando e dê
**Shift + clique** no item para colocar o link) ou pelo nome, `/farol meta item Tecido de Seda 40` (o item precisa estar
nas bolsas ou no histórico de saques). Também dá para clicar em **+ Meta** numa linha da janela de saques 👜 (meta de 20,
que você muda depois). O item **Farm** da barra (desligado por padrão) mostra o item e o progresso
(`Tecido de Seda 27/40`: vermelho no começo, amarelo, verde ao completar) ou, com várias metas, quantas já foram
concluídas (`Farm 2/5`). O tooltip lista cada item com quantos você pegou nesta sessão, o ritmo por hora e a
estimativa ("+18 nesta sessão (~24/h) · faltam ~32m"). A contagem inclui o banco quando o jogo informa. A janela
**Metas...** lista os itens para mudar a quantidade ou apagar (X — apagou sem querer? **Desfazer**, ao lado do título
"Farm", ou `/farol meta item desfazer`). Até 10 itens por personagem; o aviso de meta
alcançada vale também para eles, uma vez por item. `/farol meta item remover <nome ou número>`, `/farol meta item limpar`.
O Farol só **conta** os itens: nunca move, vende, usa ou saqueia nada, e nada é enviado.

## Acessibilidade

- **Cores para daltonismo** (aba Geral, desligada por padrão; `/farol cores daltonismo` / `/farol cores padrao`):
  troca o verde (bom) por **azul** e o vermelho (ruim) por **laranja**, mantendo o amarelo (atenção). As três cores
  continuam diferentes para quem tem protanopia, deuteranopia ou tritanopia. Vale para a barra, os tooltips e os
  números dos botões 📝 👜.
- Valores em ouro mostram o número na cor normal do texto e só as letras **g / s / c** em dourado, prateado e cobre:
  assim o amarelo sempre quer dizer "atenção".
- Apagar uma tarefa ou uma meta de farm, ou aplicar um pacote, pode ser **desfeito** com um clique (nesta sessão).
- As cores de estado sempre vêm com um número ou uma palavra (`60 fps`, `Dur 54%`, `pronta`): a cor nunca é a única
  informação.
- O vermelho da barra é mais claro, para ler melhor sobre cenários claros; as janelas têm fundo opaco e as dicas usam
  um cinza mais claro.
- **Tab** passa para o próximo campo de número (aba Avisos e janela Metas); Enter confirma e Esc fecha.

## Pedra de Regresso

O item **Pedra de Regresso** mostra onde ela está vinculada e quanto falta da recarga: `Vila do Farol · 23m` (amarelo),
`Vila do Farol · pronta` (verde) ou `Vila do Farol · sem pedra` (cinza, quando ela não está nas bolsas — o lugar
continua aparecendo). O tooltip mostra a que horas ela fica pronta. Vem ligado **só em instalação nova** (aprovado
como exceção à regra "função nova vem desligada"); quem já usa o Farol recebe desligado e liga em Menu > Barra
(`/farol mostrar regresso`). Aviso opcional (desligado) na aba **Avisos**: **"Pedra de Regresso pronta"**, uma vez por
recarga, esperando o combate e a masmorra acabarem (`/farol aviso regresso on`). O tooltip do **ouro** também mostra
onde cada um dos seus personagens estava vinculado ao sair. O Farol só **lê**: nunca usa a pedra nem vincula em outro
lugar.

## Diário de missões

O item **Missões** da barra (desligado por padrão) mostra quantas missões há no diário e quantas cabem, e quantas já
estão **prontas para entregar**: `Missões 17/20 · 3 prontas` (verde com folga, amarelo a partir de 3 do limite, vermelho
cheio). O tooltip lista primeiro as **prontas para entregar** e depois as **em andamento**, com o objetivo que falta
(`3/8`), o nível colorido pela dificuldade (como no jogo) e quantas estão bem acima do seu nível (no máximo 5 por lista,
"… e mais N"). Dois avisos opcionais (desligados) na aba **Avisos**: **diário quase cheio** a partir de N missões
(`/farol aviso missoes 19`, `/farol aviso missoes on`) e **missões prontas** ao entrar numa cidade ou estalagem
(`/farol aviso prontas on`; no máximo a cada 5 minutos). O Farol só **lê** o diário: nunca aceita, entrega, abandona ou
compartilha missões, e não abre categorias fechadas do diário. `/farol aviso status` mostra o que foi lido.

**Quanto valem as missões prontas (desde a 3.23, desligado):** marque **XP e ouro das prontas** na aba Avisos e a barra
mostra `Missões 8/40 · 5 prontas (+7.4k XP)`; o tooltip ganha o total de XP e ouro das prontas, cada pronta com a sua
recompensa (as que mais dão XP primeiro), **"Entregando todas: nível 23 → 24 (sobram 6.5k XP)"** (ou quanto XP ainda
falta) e o XP das missões em andamento. As recompensas vêm do próprio jogo, para cada missão do diário (clientes
modernos). Aviso opcional **Prontas que sobem de nível** (desligado): uma vez por nível, quando entregar as prontas já
basta para subir de nível.

## Missões concluídas

A janela **Missões concluídas** (Menu > Ferramentas, ou `/farol concluidas`) mostra as missões que cada um dos **seus**
personagens entregou: `[32] Entrega na Baía do Farol — #4127 — Vale Norte — Hoje 21:40`, da mais nova para a mais
antiga, com **busca pelo nome ou pelo ID** e rolagem com a roda do mouse. O **ID** (`#4127`) é o número único que o jogo
dá a cada missão. **Clique numa missão** para ver o link dela no Wowhead, na seção do WoW Forever
(`https://www.wowhead.com/forever/pt/quest=ID/`), já selecionado para copiar com Ctrl+C e colar no navegador. Vale
também para as missões de antes do registro, que só têm o ID. O Farol não acessa a internet: só monta o endereço. No alto, escolha o personagem (só os seus, do mesmo reino).

- **O registro vem desligado.** Marque **"Registrar missões entregues"** na janela (ou `/farol concluidas registrar on`)
  e, a partir daí, cada missão entregue é guardada com nome, nível, zona e data (até 2.000 por personagem, as mais
  recentes).
- **Missões de antes do registro, só pelo ID:** marque **"Mostrar missões de antes do registro (só o ID)"** na janela
  (vem desligado) para ver, depois das registradas, as missões que o jogo informa como concluídas: `#3210 (antes do
  registro)`, das maiores para as menores, e buscáveis pelo ID. O Farol guarda esses IDs (até 15.000 por personagem) cada
  vez que você entra com o registro ligado; outros personagens aparecem depois que entrarem uma vez com ele ligado. A
  lista inclui marcadores internos do jogo (IDs que não são missões de verdade).
- **Nomes aprendidos com o jogo:** com o registro ligado, o Farol guarda o nome de cada missão que você **vê** — ao ler
  no NPC, ao aceitar, enquanto está no diário e ao entregar — num dicionário da conta (até 5.000 nomes, para todos os
  seus personagens). As missões de antes do registro mostram o nome quando ele já é conhecido; as outras aparecem como
  "(nome ainda não visto)". A janela mostra "Nomes conhecidos: X de Y". Tudo é leitura local: nenhum pedido ao servidor.
- **Total no jogo:** o número de missões que o jogo diz que o personagem já concluiu, **incluindo as de antes do
  registro**. Os nomes dessas missões antigas não aparecem: o jogo só os informa se o addon pedir ao servidor, e o Farol
  não faz esse pedido. O total inclui alguns marcadores internos do jogo, então pode ser um pouco maior que o real. Se o
  cliente não informar, aparece `--` (a lista do registro continua funcionando).
- Item opcional na barra (desligado): `Concluídas 412`, com o total de cada personagem, quantas foram entregues hoje e as
  últimas no tooltip.
- Fica tudo no seu computador (`FarolDB`); nada é enviado. **Esquecer personagens** também apaga a lista deles.
  `/farol aviso status` mostra qual função do jogo informou o total. O Farol só **lê**: nunca aceita, entrega ou
  abandona missões.

## Masmorras e raides

Ao entrar numa **masmorra ou raide**, o Farol começa uma "corrida" sozinho: tempo dentro, **XP**, **ouro** (o saldo,
então consertos entram na conta), **saques** (com raros e épicos) e **mortes** — só os seus números. O item **Masmorra /
raide** da barra (desligado por padrão) mostra isso enquanto você está dentro (`Ember Depths 18m · +4.2k XP · +12g`);
passe o mouse para ver detalhes e a última vez que esteve ali. Ao sair, um **resumo no seu chat** (pode desligar):
"saiu de Ember Depths (masmorra): 32m · XP +6.8k · Ouro +18g 40s · Saques 14 (2 raros, 1 épico) · Mortes 1". A janela
**Masmorras e raides** (`/farol masmorra`, ou **Masmorras...** na aba Ferramentas) mostra as **10 últimas corridas** do
personagem.

Um `/reload` lá dentro continua a corrida; se você ficar mais de 15 minutos fora do jogo, ela termina no último momento
visto. Visitas de menos de 1 minuto não ficam salvas. `/farol masmorra resumo on|off`, `/farol masmorra limpar`.
(`/farol instancias` continua listando suas instâncias salvas.)

## Registro de combate (desde a 3.35)

**Desligado até você ligar** (`/farol combate ligar`, ou **Ligar registro** na janela **Combates...** da aba
Ferramentas; na Central, a seção **Combates**). Guarda as suas **50 últimas lutas**, cada uma com:

- o título que o jogo dá a ela (o inimigo principal, "Duelo: ..." num duelo, "+2" quando eram mais inimigos), quando,
  quanto durou, vitória ou derrota, dano causado e recebido, cura e mortes;
- **Positivo**: suas habilidades pelo nome, com o **ícone de cada uma** e na **cor da escola** (fogo, gelo, sombra...
  como no registro de combate do jogo) — passe o mouse para ver a explicação do próprio jogo — dano, porcentagem e barra; acertos críticos; esquivas e bloqueios;
- **Negativo**: quem te acertou e com o quê (marcado como **evitável** ou **mortal** quando o jogo informa), seus
  golpes que erraram e os que o alvo bloqueou;
- **Participantes**: aliados e oponentes com nome, classe (ou monstro/mascote), dano causado e recebido — cada um
  deles quando mais de dois lutam.

O jogo bloqueia o registro de combate dele para os addons (no WoW Forever, como no cliente moderno), então o Farol não
o lê. Os números vêm do **medidor de dano do próprio jogo**, lido **depois** de cada luta, e dos números de combate
seus e do seu alvo. O Farol só lê: nunca apaga as lutas do jogo, nunca mexe no registro de combate dele e não envia
nada. **Nomes de outros jogadores só aparecem durante a sessão**: nas lutas guardadas eles viram "outro jogador" (os
monstros mantêm o nome). `/farol combate limpar` apaga as lutas guardadas (na janela, pergunta antes).

## Linha do tempo (desde a 3.38)

**Desligada até você ligar** (`/farol linha ligar`, **Ligar registro** na seção **Linha do tempo** da Central ou nos
Funções, ou **Linha do tempo...** na aba Ferramentas). O Farol passa a guardar **um resumo por dia**, só
números, até **90 dias**:

- **Ouro da conta** no fim do dia (todos os seus personagens), o saldo do dia, o melhor dia e o mais caro, e a média
  por dia jogado;
- **De onde veio** — missões, saques, comerciante (vendas menos compras) e outros — quando "Mostrar de onde vem o XP e
  o ouro" está ligado;
- **Níveis e XP**: níveis ganhos (o nível novo aparece marcado no gráfico), XP, missões entregues, masmorras e tempo
  jogado.

Escolha **30, 60 ou 90 dias** no alto; passe o mouse num dia para ver os detalhes. Dias sem jogar ficam vazios. Nada é
gravado enquanto está desligada; desligar mantém o que já foi gravado, e **Apagar histórico** (pergunta antes) apaga.

**Um dia que não bate (desde a 3.80.3):** versões até a 3.80.1 podiam anotar um ganho ou gasto falso numa tela de
carregamento. Quando o ouro anotado num dia não bate com o saldo da conta (o ouro no fim dele menos o do dia anterior),
um aviso no alto da Linha do tempo mostra os dois valores. **Corrigir** (pergunta antes) muda só "Outros" daquele dia, e
o recorde de ouro por dia se ele veio de lá; **Ignorar** deixa o dia como está e não pergunta de novo; **Desfazer** vale
até você sair do jogo ou usar `/reload`. O Farol nunca muda um dia sozinho.

### Sua semana (desde a 3.61)

**Desligado até você ligar** (`/farol semana ligar` ou o interruptor nos **Funções**; liga também a linha do
tempo, de onde ele lê). A **Início** da Central ganha o cartão **Sua semana** com os **últimos 7 dias**: ouro ganho e a
comparação com os 7 dias de antes, XP e níveis, missões · masmorras, tempo jogado e em quantos dias, e o melhor dia —
ou, com o registro de reputações ligado, a reputação que mais subiu. Clique no cartão para abrir a Linha do tempo. Na
Central moderna ele entra na grade de cartões; na Central clássica divide a faixa de baixo com Personagens.
`/farol semana` mostra o mesmo resumo no chat (funciona também com as janelas soltas). Nada novo é gravado: tudo é
contado a partir dos dias da linha do tempo. Com o **Quem jogar agora** também ligado, a faixa de baixo da Central
clássica mostra os dois cartões lado a lado e o cartão Personagens fica na página Personagens.

### Quem jogar agora (desde a 3.63)

**Desligado até você ligar** (`/farol quem ligar` ou o interruptor nos **Funções**). A **Início** da Central
ganha o cartão **Quem jogar agora** com os seus **outros personagens que têm algo esperando**, o que tem mais primeiro,
e o porquê:
- **correio vencendo** com itens ou ouro (em até 7 dias; em até 3 conta mais) — precisa do registro do Correio;
- **algo pronto para fabricar**: um plano "Quero fazer N" que já tem todos os materiais na conta, e quem sabe fazer —
  precisa do registro de Receitas;
- **descanso cheio** (150%) ou acima de 100% — estimado pelo Farol, como na página Personagens;
- **sem jogar há 2 semanas** ou mais.

O cartão mostra o nome, o nível e o motivo principal ("+1" = mais um); clique para abrir Personagens. `/farol quem`
lista todos com todos os motivos no chat (funciona também com as janelas soltas). Com o registro do Correio ou de
Receitas desligado, o cartão e o chat avisam. Com o Checklist da semana ligado, as tarefas semanais que faltam num
personagem também contam. Nada novo é gravado: tudo é contado a partir do que o Farol já anotou, no máximo a cada 30 s.

### Checklist da semana (desde a 3.65)

**Desligado até você ligar** (`/farol checklist ligar`, o interruptor nos **Funções** ou o cabeçalho da
seção). A seção **Checklist da semana** da Central (grupo Dia a dia, logo depois de Tarefas; também `/farol checklist`)
mostra as tarefas de **todos os seus personagens** numa grade: tarefas nas linhas, personagens nas colunas (você
primeiro), cada casa **feita**, **falta** ou **—** (aquele personagem não tem a tarefa). Diárias e semanais ficam
separadas, cada uma com o tempo até o próximo reset, e cada linha diz "N de M" feitas. A mesma tarefa em dois
personagens é reconhecida pelo nome. Mais personagens do que cabem: **<** e **>** passam as páginas; passe o mouse
numa coluna ou numa linha para ver os detalhes.

Você continua marcando as tarefas de cada personagem na seção **Tarefas** dele: daqui nada é marcado. Com o checklist
ligado, o Farol guarda na conta uma **cópia só de leitura** das tarefas de cada personagem (nome, diária/semanal e
quando foi marcada), atualizada quando você marca ou muda uma e ao sair — então o personagem aparece depois de você
entrar com ele uma vez. Feita ou não é calculado pelos resets, igual às Tarefas. O cartão **Tarefas e resets** da
Início ganha a linha "Faltam nos outros", e o **Quem jogar agora** conta as semanais que faltam. Até 60 personagens por
reino e 10 tarefas cada, validados ao carregar; esquecer um personagem apaga a cópia dele (com Desfazer); `limpar`
apaga todas as cópias (pede 2 vezes).

### O que você quer do Farol? (desde a 3.73)

Não sabe quais das 25 funções ligar? A página **Funções** começa com cinco objetivos:

| Objetivo | O que liga |
|---|---|
| **Subir de nível** | XP por hora, missões prontas, missões concluídas, resumo ao entrar |
| **Juntar ouro** | ouro por hora, de onde vem XP e ouro, gastos, linha do tempo, Sua semana |
| **Vários personagens** | correio, receitas, profissões da conta, checklist, quem jogar agora |
| **Masmorras e lutas** | registro de combate, munição e reagentes, recordes, reputações |
| **Só o básico** | ouro por hora, XP por hora, tarefas, missões prontas, resumo ao entrar (o antigo "recomendado") |

O clique só mostra uma **prévia**: o que cada função faz e quais já estão ligadas. Desmarque o que não quiser e confirme.
Ele só **liga**, nunca desliga; os objetivos se somam, e o **Desfazer** volta só o que aquele objetivo mudou. No chat:
`/farol objetivo` lista os objetivos, `/farol objetivo ouro` aplica um na hora e `/farol objetivo desfazer` volta. Os 24
interruptores continuam lá, como antes.

### Ajuda curta e comandos fáceis de achar (desde a 3.72)

`/farol ajuda` agora mostra só o **essencial** (7 linhas). Quer mais? `/farol ajuda itens` (ou barra, personagens,
progresso, dia, geral) lista um assunto, `/farol ajuda tudo` a lista completa e `/farol ajuda correio` explica um
comando. Na Central, a página **Funções** tem o botão **Comandos**: todos os comandos, por assunto, com uma explicação
curta (também `/farol central comandos`). Errou o nome? O Farol sugere o mais parecido ("Você quis dizer /farol
correio?"); ele **só sugere**, nunca executa um palpite. Todos os comandos que já existiam continuam funcionando.

### Central mais fácil (desde a 3.69)

O Farol tem muitas funções, então a Central deixa a **lateral curta**: as seções das funções **desligadas** não
aparecem nela. Elas ficam num botão só, **"+ Mais funções (N)"**, no fim da lateral, que mostra a lista e abre a página
**Funções** (a antiga Primeiros passos) — o lugar para descobrir e ligar funções. Instalação nova vê 13 seções em vez
de 23. A seção aberta nunca some, e a Busca e os comandos continuam levando a todas. Ao ligar uma função, a seção volta
com a marca **"nova"** por 3 dias ou até você abrir. O título de cada seção tem um **"?"**: passe o mouse para ver o que
a tela mostra, de onde vêm os dados e se é estimativa. Prefere todas as seções na lateral? **Configurações › Geral ›
Lateral completa** (ou `/farol central lateral todas`; `ligadas` volta).

### Início do seu jeito (desde a 3.70)

Cartões da Início **sem nada para mostrar** (sem metas; sem masmorra nem alarme) ficam **finos**: uma linha com o que
fazer, dois por lugar, depois dos cartões que têm conteúdo — o espaço vai para o que você usa. O cartão volta ao
tamanho normal sozinho assim que tiver algo. **Editar Início** (no canto do cartão da sessão) mostra em cada cartão um
interruptor para **mostrar ou esconder** e setas para **mudar a ordem**; Personagens e profissões também pode ser
escondido. Nada é apagado: o cartão escondido só sai da tela. **Voltar ao padrão** desfaz tudo, e o interruptor
**Cartões vazios inteiros** traz a Início de antes. Também `/farol central inicio editar|padrao|cheios|finos`. Fica
salvo: os cartões escondidos e a ordem (validados ao carregar).

**Desde a 3.71, todos os cartões ficam na mesma grade.** Sua semana, Quem jogar agora, Recordes e Personagens e
profissões também têm interruptor e setas, e qualquer um pode ser o primeiro. Os cartões de funções desligadas aparecem
no **Editar Início** marcados como **Desligado**: o interruptor liga a função ali mesmo (nada liga sozinho). Vazio
(nenhum recorde ainda, ninguém esperando), o cartão fica fino como os outros. A Central clássica tem tamanho fixo, com
lugar para 9 cartões inteiros: se você mostrar 10, o último da sua ordem fica de fora e o Editar Início marca nele
**Não cabe: esconda outro**. A Central moderna cresce até caber todos.

### Para onde vai o ouro (desde a 3.68, vem desligado)

A outra metade do "de onde vem o ouro": a seção **Gastos** da Central (grupo Personagens) e o `/farol gastos` separam
o que você gastou em **Consertos**, **Compras no comerciante**, **Treinamento**, **Voos**, **Correio**, **Casa de
leilões** e **Outros**, na **sessão**, **hoje** e nos últimos **7** e **30 dias**, com o que você ganhou e o
**saldo**. Uma barra mostra a parte de cada gasto nos 30 dias. Ligado, o tooltip do ouro mostra "Gastos nesta sessão
(estimativa)" e onde você mais gastou, e o cartão Sua semana ganha a linha Gastos.

**É uma estimativa, não uma conta exata:** o jogo não diz o motivo de cada gasto, então o Farol olha **qual janela do
jogo estava aberta** quando o ouro diminuiu (comerciante, instrutor, mapa de voo, correio, casa de leilões). Conserto
e compra no comerciante são separados pelo custo de conserto antes e depois; o voo conta até 2 segundos depois de
fechar o mapa; vendas e lances devolvidos do leilão chegam pelo correio e contam como ganho; o resto vai para Outros.
A janela diz isso ("Por que estimativa?" e cada linha explicam ao passar o mouse), e o tooltip e o chat também.

Só leitura: o Farol nunca compra, conserta, voa, envia carta nem dá lance. Salvo: só números por dia (até 30 dias),
nenhum nome de item, NPC ou destinatário; a sessão fica só na memória. Ligue nos Funções ou no cabeçalho da
seção; `/farol gastos limpar` apaga os dias (pede 2 vezes).

### Copiar configurações (desde a 3.67)

Leve suas configurações do Farol para **outro computador** ou para **um amigo**: **Configurações > Geral > Copiar
configurações...** (ou `/farol exportar`) mostra um **código de texto** numa caixa — clique nela, aperte Ctrl+A e
Ctrl+C e cole onde quiser. Escolha o que vai no código: **Barras** (itens, ordem e aparência das barras 1–3),
**Avisos**, **Alarmes** e **Opções gerais** (idioma, relógio, resumos, botões rápidos, cores para daltonismo...).

Para trazer, abra a aba **Importar** (ou `/farol importar`) e cole o código com Ctrl+V. O Farol mostra antes **o que
vai mudar** ("barra 1 com 12 itens", "Avisos: 9 de 16 ligados", "Alarmes: 2"); nada muda até você clicar em
**Aplicar**, e o **Desfazer** volta como estava (nesta sessão). Dá para desmarcar as partes que você não quer.

**Só configurações:** o código nunca leva personagens, ouro, nomes, anotações, saques, correio ou receitas, e a
**posição das barras continua a sua** (outra tela, outro lugar). Importar nunca executa código: o próprio Farol lê o
código, com limite de tamanho e de profundidade, e tudo passa pela mesma validação dos dados salvos — valor ruim volta
ao padrão e chave desconhecida é descartada. Código cortado, alterado ou de versão mais nova só diz "código inválido".
O Farol não envia o código para lugar nenhum: copiar e colar é sempre você (o jogo não deixa addons usarem a área de
transferência).

### Profissões da conta (desde a 3.66)

**Desligado até você ligar** (`/farol profissoes ligar`, o interruptor nos **Funções** ou o cabeçalho da
seção). A seção **Profissões da conta** da Central (grupo Personagens, logo depois de Profissões; também
`/farol profissoes`) mostra as profissões de **todos os seus personagens** numa tabela: personagem, profissão, nível /
limite do treinamento, situação e meta. A situação diz **treinar** quando a profissão chegou ao limite do grau (75,
150, 225…) e ainda há grau acima — hora de ir ao instrutor —, **no máximo** no limite final, ou quantos pontos faltam.
O **Quem jogar agora** conta as profissões para treinar.

**Metas de profissão** (até 5): clique numa linha para criar uma meta até o próximo limite (clique de novo tira), ou
`/farol profissoes meta <profissão> [nível]` para o personagem em que você está; `tirar <n>` tira a meta n. Cada meta
aparece no cartão **Metas** da Início com uma barra; o ritmo por hora e o tempo que falta são medidos pelo tempo que você
joga com aquele personagem desde que a meta foi criada.

Com a função ligada, o Farol anota as profissões do personagem em que você está ao entrar, quando uma perícia muda e ao
sair (nome, nível e limite, até 6 por personagem, 60 personagens por reino), validadas ao carregar. O personagem aparece
depois de você entrar com ele uma vez. Só leitura: nunca abre a janela da profissão nem fabrica nada. Esquecer um
personagem apaga as anotações e as metas dele (com Desfazer); `limpar` apaga tudo (pede 2 vezes).

### Recordes pessoais (desde a 3.64)

**Desligado até você ligar** (`/farol recordes ligar` ou o interruptor nos **Funções**). O Farol guarda o seu
**melhor de sempre**:
- **dia com mais ouro**, **dia com mais XP** e **dia com mais missões** — da conta inteira, precisa da Linha do tempo;
- **sessão com mais ouro** e **sessão com mais XP** (de quando você entra até sair);
- **nível mais rápido**: o tempo jogado num nível, só quando o Farol viu o nível inteiro (ligado antes de começá-lo);
- **masmorra mais rápida** (e a mais rápida de **cada** masmorra) e **masmorra com mais saques**;
- **luta com mais dano** e **maior dano por segundo** (lutas de 10 s ou mais) — precisa do Registro de combate.

A **Início** da Central ganha o cartão **Recordes** com os 3 mais recentes (data, masmorra, personagem); passe o mouse
para ver todos e clique para listá-los no chat. `/farol recordes` lista tudo no chat (funciona também com as janelas
soltas). Com `/farol recordes aviso ligar` (desligado), a janelinha de avisos mostra **"Novo recorde"** quando você
passa um recorde de outro dia ou de outra sessão — no mesmo dia só atualiza, e o primeiro de cada tipo nunca avisa. Ao
ligar, os recordes começam com o que já está salvo: os dias da Linha do tempo (até 90) e as últimas masmorras e lutas
de cada personagem. Só números, datas, o nome da masmorra e o do **seu** personagem são salvos — nunca nomes de outros
jogadores. Na Central clássica, com Sua semana e Quem jogar agora também ligados, a faixa de baixo mostra os três
cartões.

### Lista de compras (desde a 3.62)

Vem com o **registro de receitas** (sem opção nova). A seção **Lista de compras** da Central (no grupo Personagens,
depois de Receitas; também `/farol compras`) junta numa **lista só** todos os materiais dos seus planos **"Quero fazer
N"** e das suas **metas de farm** — o mesmo material em dois planos é somado; quando uma meta de farm pede o mesmo
item, vale o número maior (nunca conta duas vezes). Cada item mostra **quanto precisa, quanto tem e quanto falta**,
somando bolsas, banco, o que está vestido e o correio de **todos os seus personagens** do reino, e **onde** está
("Você 9 · Mira 8 (banco)"). O que falta vem primeiro; se um personagem seu sabe fabricar o item que falta, aparece
lá. Clique num item para abrir a **ficha** dele na Central (ou o **Onde está o item**, com janelas soltas). **Criar metas de farm** cria uma meta para cada item que
falta (`/farol compras metas`). O Farol nunca compra, vende nem move nada, e não mostra preços de leilão. Nada novo é
gravado: a lista é contada a partir dos planos, das metas e do que o Farol já anotou.

## Onde está o item (desde a 3.39)

**Sempre ligado** (desde a 3.41.1; não tem como desligar — abra pela seção **Onde está o item** da Central, com
`/farol onde` ou em **Onde está o item...** na aba Ferramentas; só a linha no tooltip do item é opcional). O jogo só mostra a um addon os itens do personagem
que você está jogando, então o Farol **anota** o que cada um dos seus personagens tem — **bolsas** e o que está
**vestido** alguns segundos depois de mudarem, o **banco** só enquanto você o deixa aberto (abra-o uma vez em cada
personagem) — e procura em todos:

- **Ficha do item (3.84):** na Central, clique num item para ver numa tela só tudo o que o Farol anotou dele: onde está,
  quem sabe fazer, em que receitas é usado, a sua meta de farm, se está guardado e a lista de compras. Ela também abre pela
  Busca e pela Lista de compras, e clicar no nome de um personagem abre a ficha dele. **Criar meta** e **Guardar este item** só agem com o seu clique.
  Com janelas soltas, o clique continua abrindo os personagens embaixo do item.
- Digite parte do nome (ou `/farol onde lã`, ou Shift + clique num item depois de `/farol onde `): cada item mostra o
  total e, ao clicar, uma linha por personagem com bolsas, banco, vestido e quando foi visto. Filtros: Todos, Bolsas,
  Banco, Vestido. Com o [Correio](#correio-desde-a-342) ligado, o que está no correio aparece também (coluna **Correio**);
  com as [Receitas](#receitas-desde-a-343) ligadas, o item aberto diz também quem sabe fazê-lo ("Sabe fazer: Aldric, Mira").
- **Anotado** mostra quando as bolsas e o banco de cada personagem foram vistos ("nunca aberto" para um banco que o
  Farol ainda não viu).
- Linha opcional no **tooltip do item** (opção própria, desligada): "Farol: Aldric 52 · Mira 20 (banco) · Tor 15".

Só o número e a quantidade de cada item (e o nome do item), só os seus personagens, só no seu computador; o leilão
não é lido (exigiria pedidos ao servidor) e o correio só com o [Correio](#correio-desde-a-342) ligado. **Apagar anotações** (pergunta antes) apaga tudo, e esquecer um
personagem também esquece o que foi anotado dele.

## Reputações (desde a 3.41)

**Desligado** até você ligar (`/farol reputacoes ligar`, Funções ou o botão da janela). Todas as facções do
painel de reputação do personagem numa lista:

- Cada facção com o nível (Odiado … Exaltado), uma barra de progresso na cor do nível (hostil / neutro / amigável), o
  **progresso** no nível atual, quanto subiu **hoje** e, pelo seu ritmo, o **próximo** nível em "~N dias" ("--" enquanto
  ainda não há ritmo; nada no nível máximo).
- No topo: quantas facções, o que subiu hoje e nos últimos 7 dias; filtros **Todas**, **Subindo** (subiu hoje) e
  **Esta semana**.
- **Detalhes** da facção escolhida: quanto falta para o próximo nível, hoje, 7 dias, **média por dia** (conta só os
  dias em que a reputação subiu) e "Reverenciado em ~12 dias"; gráfico dos **últimos 14 dias**.
- Opções (desligadas): **aviso** quando uma facção sobe de nível (a mesma janelinha dos avisos) e a previsão no tooltip
  do item **Rep** da barra.
- `/farol reputacoes guarda` responde no chat; a busca da Central também acha facções pelo nome.

Só números por facção e por dia (até 30 dias, por personagem), só no seu computador — os nomes das facções vêm do jogo.
Grupos fechados do painel de reputação do jogo nunca são abertos (o Farol só diz quantos estão fechados). Nada é enviado
e não há pedido ao servidor.

## Receitas (desde a 3.43)

**Desligado** até você ligar (`/farol receitas ligar`, Funções ou o botão da janela). O jogo só mostra a um
addon as receitas da profissão que está com a janela aberta, então o Farol **anota**, quando você abre a janela de uma
profissão, as receitas que aquele personagem **já aprendeu** (e a perícia) — e mostra as de todos os seus personagens
numa lista só:

- Uma linha por receita com quem sabe ("Aldric, Mira +2"; o seu personagem primeiro); passe o mouse para ver o item
  que ela faz. **Busca** pelo nome da receita, do item ou da profissão; filtros **Todas** e **Este personagem**.
- **Personagens**: as profissões e a perícia de cada um ("Alquimia 215 · Culinária 150"). Abra cada profissão uma vez
  em cada personagem.
- **Quem sabe fazer** aparece também no [Onde está o item](#onde-está-o-item-desde-a-339), na busca da Central e, com
  opção própria (desligada), numa linha a mais no **tooltip do item** ("Sabe fazer: Aldric, Mira").
  `/farol receitas bandagem` responde no chat; `/farol receitas lista` mostra as profissões de cada personagem.
- **Do que preciso para fabricar** (desde a 3.58): clique numa receita para ver os **materiais**, quanto precisa e
  quanto você **tem em todos os personagens** (bolsas, banco e correio, pelo Onde está o item) — "10 / 2", em vermelho
  quando não basta — e quantas vezes dá para fazer. **Quero fazer** [−] N [+] deixa a receita no **Início** (cartão
  Metas: "Fabricar: Tônico ×5 — faltam 2"); **Virar metas de farm** cria uma [meta de farm](#metas-de-farm-itens)
  para cada material que falta (só quando você clica). O Onde está o item acrescenta "· materiais para N" ao "Sabe
  fazer", e a opção do tooltip do item mostra "Usado em: Tônico (2), Óleo (1)". Os materiais são anotados junto com as
  receitas (abra a janela da profissão mais uma vez depois de atualizar).

Só números (a receita, o item que ela faz, os materiais, a perícia) e os nomes que o jogo dá, só os seus personagens, só no seu
computador. O Farol nunca fabrica, nunca abre nem fecha a janela da profissão e nunca muda os filtros dela; profissão
de outro jogador (link), da guilda ou de NPC não é anotada; não há pedidos ao servidor. **Apagar anotações** (pergunta
antes) apaga tudo, e esquecer um personagem também esquece as receitas dele.

## Correio (desde a 3.42)

**Desligado** até você ligar (`/farol correio ligar`, Funções ou o botão da janela). O jogo só mostra a um
addon o correio do personagem que você está jogando, e só com a caixa aberta, então o Farol **anota**, quando você abre
a caixa de correio, cada carta que tem **itens ou ouro** e quando ela **expira** — e mostra as cartas de todos os seus
personagens numa lista só:

- A carta que expira primeiro em cima: personagem, o que tem ("3 itens · 12g 50s") e "em 2 dias" (menos de 3 dias =
  alerta, menos de 7 = atenção, pela paleta); um clique mostra o ouro e cada item. Filtros: **Todas**, **Expirando**
  (menos de 7 dias) e **Este personagem**.
- **Personagens**: quantas cartas cada um tem e quando a caixa dele foi aberta (abra-a uma vez em cada personagem).
- Opção (desligada): **aviso no login** quando algo expira em menos de 3 dias ("Correio: 2 cartas com itens ou ouro
  expiram em menos de 3 dias (Mira, Tor)"), uma vez por sessão, na janelinha dos avisos.
- O [Onde está o item](#onde-está-o-item-desde-a-339) e a busca da Central também acham o que está no correio;
  `/farol correio lista` responde no chat.

Só quando expira, o ouro e os itens (número e quantidade), só os seus personagens, só no seu computador — **quem mandou
não é salvo** (pode ser outro jogador). O Farol nunca pega, devolve, apaga nem envia cartas, e não pede o correio ao
servidor (quem pede é a própria caixa do jogo quando você a abre). **Apagar anotações** (pergunta antes) apaga tudo, e
esquecer um personagem também esquece o correio dele.

## Busca na Central (desde a 3.40)

**Ligada** (é uma ferramenta da Central; desligue em Menu > Geral > "Busca na Central" ou com `/farol buscar desligar`).
Uma caixa no topo da Central do Farol procura em tudo o que o Farol já tem, enquanto você digita (a partir de 2 letras;
acentos e maiúsculas não fazem diferença), e mostra o resultado em cartões — um clique leva até lá:

- **Seções e opções** — seções da Central, itens da barra, avisos e opções gerais (abre a Configurações na aba certa);
  uma função que vem desligada mostra **Ligar** ali mesmo.
- **Itens** — Onde está o item, guardados e metas de farm; Shift + clique num item para a caixa (ou
  `/farol buscar [item]`) procura pelo próprio item.
- **Anotações e tarefas**, **Missões concluídas** (os nomes que o Farol já aprendeu), **Personagens** e **Comandos**
  (os comandos `/farol`, para digitar no chat).

Até 5 linhas por cartão ("e mais N"). Esc limpa a caixa. `/farol buscar lã` abre a Central com o resultado; no estilo
simples, responde no chat. A busca fica só na memória: nada é salvo, nada é enviado e não há pedido ao servidor.

## Tarefas diárias e semanais

Sua lista de coisas para fazer, por personagem (até 10): abra com `/farol tarefa` ou **Tarefas...** no menu, escreva a
tarefa, escolha **Diária** ou **Semanal** e clique em **Adicionar**. Marque o que já fez. **As diárias voltam a "falta"
no reset diário, e as semanais no reset semanal** — sozinhas. O item **Tarefas** da barra (desligado por padrão) mostra
quantas já fez (`Tarefas 3/5`, amarelo enquanto falta alguma, verde quando todas foram feitas); passe o mouse para ver
a lista. Aviso opcional (desligado): **1 hora antes do reset diário, se faltar alguma diária**.

O Farol não confere nada no jogo — quem marca as tarefas é você. Comandos: `/farol tarefa add [diaria|semanal] Nome`,
`/farol tarefa feita N`, `/farol tarefa apagar N`, `/farol tarefa desfazer`, `/farol tarefa lista`, `/farol tarefa aviso on|off`.
Na janela, **Tipo: Diária / Semanal** escolhe o tipo da nova tarefa; apagou uma sem querer (X)? Aparece
**Tarefa apagada: ... [Desfazer]**, que a devolve ao mesmo lugar (só nesta sessão).

## Anotações (bloco de notas)

Desde a 3.22, o Farol tem um bloco de notas da **conta inteira** (as mesmas anotações em todos os personagens): até
**10 anotações**, cada uma com um título curto (até 40 letras) e um texto de várias linhas (até 500 letras), salvos ao
digitar. Abra com `/farol notas` ou **Anotações...** em Menu > Ferramentas.

- À esquerda, a lista com uma caixinha para cada anotação: marque quando concluir. As concluídas vão para baixo, em
  cinza, e ficam até você apagar (nada zera sozinho).
- À direita, o título e o texto da anotação escolhida; **✓ Concluída / Reabrir** e **Apagar**.
- **Apagar** e **Apagar concluídas** perguntam antes (clique de novo para confirmar) e mostram **Desfazer** (só nesta
  sessão).
- Item opcional na barra **Anotações** (desligado): `Notas 2/5` = 2 pendentes de 5; passe o mouse para ver as pendentes.
- **Botão das anotações** ao lado da barra (desde a 3.25, desligado; Menu > Geral > **Aparência...** > "Mostrar botão
  das anotações", ou `/farol notas botao on`): o número mostra as pendentes; clique abre/fecha a janela,
  **Shift + clique** abre com uma anotação nova e passar o mouse lista as pendentes.
- **Tecla de atalho** à sua escolha: Esc → Opções → Teclas de atalho → AddOns → Farol → "Anotações" (o Farol não define
  nenhuma tecla).
- Comandos: `/farol notas nova Título`, `/farol notas lista`, `/farol notas desfazer`, `/farol notas botao on|off`.
- As anotações ficam só no seu computador; nada é enviado. O texto salvo é conferido ao carregar (tamanhos máximos,
  sem códigos do chat).

## Central do Farol

O Farol tem três interfaces (nomes desde a 3.56.1):

| Nome | O que é | Como escolher |
|---|---|---|
| **Janelas soltas** | cada janela abre sozinha, como sempre | `/farol central off`, ou desmarcar Configurações › Geral › "Central (desligado: janelas soltas)" |
| **Central clássica** | tudo num painel com moldura fixa; a alça ◢ dá zoom | interruptor "Central moderna" do cabeçalho da Início desligado, ou `/farol central visual off` |
| **Central moderna** | cartões arredondados; a alça ◢ dá mais espaço e as telas se reorganizam | interruptor "Central moderna" ligado, ou `/farol central visual on` |

Uma **instalação nova** começa na Central moderna. Quem já usava o Farol continua como estava até escolher. Dentro da
Central, voltar às janelas soltas pede um 2º clique (3.44).

- Uma **caixa de busca** no topo (3.40, ligada): veja [Busca na Central](#busca-na-central-desde-a-340).
- Barra lateral com todas as seções: Início · Funções · Personagens · Linha do tempo · Metas · Missões · Profissões · Tarefas ·
  Anotações · Guardados · Onde está o item · Reputações · Correio · Receitas · Masmorras · Combates · Saques · Alarmes · Avisos · Configurações, e o nome e o nível do
  personagem embaixo.
- **Funções** (3.36): as funções que vêm desligadas num lugar só, cada uma com o que faz, se está ligada ou
  desligada e um interruptor (por assunto desde a 3.79) — na Central (registro de combate, registro de missões concluídas,
  lembretes dos guardados, correio, receitas), avisos (pausa, beber água, munição e reagentes, missões prontas),
  barra (ouro por hora, XP por hora, tarefas, metas de ouro e nível) e geral (de onde vem o XP e o ouro, resumo ao entrar, reputações, cores para
  daltonismo). No topo, **O que você quer do Farol?** liga um conjunto de funções para o seu jeito de jogar
  (3.73, veja [abaixo](#o-que-você-quer-do-farol-desde-a-373)), e **Ir para Configurações** abre o resto. Uma **instalação nova** abre a
  Central nesta página na primeira vez, uma vez só; quem atualiza nunca a vê abrir sozinha (`/farol central passos`
  abre).
- **Início** (refeita na 3.34) mostra esta sessão no topo (ouro, ouro por hora, XP, XP por hora, a barra de XP com o
  descansado e "próximo nível em ~42m" no ritmo atual) e cartões com barras: **Metas** (ouro, nível e farm, com o tempo
  no ritmo da sessão), **Agora** (a corrida da masmorra atual: tempo, XP, ouro e saques; fora de masmorra, o próximo
  alarme), **Missões** (prontas para entregar, a barra do diário e, com a opção "valor das prontas" ligada, o XP e o
  ouro delas e se entregar sobe de nível), **Tarefas e resets** (diárias e semanais, cada uma com barra e o tempo até o
  reset), **Equipamento e bolsas** (durabilidade e bolsas com barras, lixo, Pedra de Regresso), **Avisos e lembretes**
  (último aviso, anotações pendentes, itens guardados, próximo alarme) e **Personagens e profissões**. Clique num
  cartão para abrir a seção.
- **Profissões** (3.28): um cartão por profissão com o grau, uma trilha com as marcas 75 · 150 · 225 · 300 (verde = o
  que você tinha, dourado = o que subiu nesta sessão, laranja = o limite do seu treinamento), os pontos ganhos na sessão
  (e por hora) e o próximo passo ("procure um instrutor para treinar Perito") ao chegar no limite.
- **Personagens** (3.28): tabela dos seus personagens deste reino (nível, ouro, descanso com barra, onde está a Pedra de
  Regresso, quando foram vistos), as instâncias salvas (chefes, tempo para resetar) e quem está com o descanso cheio ou
  quando vai estar.
  - **Ficha do personagem** (3.83): clique num personagem para ver numa tela só tudo o que o Farol anotou dele — o que está
    esperando, descanso e Pedra de Regresso, profissões, correio, tarefas, instâncias salvas e itens. `<` e `>` trocam de
    personagem. Ela também abre pela Busca da Central e pelo cartão Quem jogar agora. O cartão de uma
    função desligada oferece **Ligar**; **Ver os itens dele** abre o Onde está o item só com os itens daquele personagem.
  - **Esquecer personagem** (3.37): excluiu algum no jogo? Clique no **X** vermelho da linha. Uma confirmação abre logo
    abaixo, com o que sai do Farol (ouro, nível, descanso, instâncias salvas, Pedra de Regresso, perfil de barras,
    missões concluídas); **Esquecer** tira e **Desfazer** (só nesta sessão) devolve tudo. Quem não aparece há mais de
    90 dias ganha a marca "há N meses" e uma sugestão no alto, mas o Farol **nunca apaga nada sozinho** (o jogo não diz
    aos addons quais personagens existem). O personagem atual não tem X. O que fica no arquivo do próprio personagem
    (saques, lutas, corridas) continua na pasta `WTF` do jogo.
- **Tarefas, Anotações e Guardados** (3.29) em cartões: tarefas em duas colunas (diárias e semanais, cada uma com
  "N de M", barra de progresso e o tempo até o reset); anotações com a lista à esquerda e o editor à direita
  ("editada ..."); guardados em cartões com o ícone do item, a quantidade (com o banco), o motivo e quando dá para
  usar. As janelas soltas continuam como sempre.
- **Metas, Missões concluídas e Masmorras** (3.30) em cartões: ouro e nível lado a lado ("Você tem", "Falta", o
  tempo no ritmo atual e uma barra) e as metas de farm em cartões (ícone, barra, ganho da sessão, estimativa); missões
  concluídas com um resumo (registradas, hoje, total no jogo) e a lista com o link do Wowhead; masmorras com a corrida
  atual ao vivo, as médias das últimas corridas e o histórico.
- **Saques, Alarmes e Avisos** (3.31) em cartões: saques com filtros, um resumo e um cartão por item (botões Guardar
  e + Meta); alarmes com o próximo em destaque ("toca em ...", ao vivo), o formulário e um cartão por alarme; o
  histórico de avisos numa linha do tempo por dia (HOJE, ONTEM) com um resumo.
- **Configurações** (3.32) em cartões dentro da Central: aba Barra com os cartões da barra e dos pacotes e um cartão
  por grupo de itens ("3 de 8" ligados), Avisos em cartões por grupo com os números na própria linha, um cartão por
  ferramenta e Geral em cartões (Idioma, Perfis, Chat, Barra e relógio, Minimapa e acessibilidade; "Restaurar e
  apagar" à parte, em vermelho). As mesmas opções do menu de sempre, sincronizadas; fora da Central o menu fica igual.
- **Uma linha por item** (3.81) nos avisos com vários itens (profissões no máximo do treinamento, magias de grau antigo,
  munição e reagentes, personagens descansados, metas): o título traz a contagem, cada linha tem ícone e número, até 5
  linhas ("+ N" para o resto, lista inteira ao passar o mouse). Na Central moderna, as janelinhas têm cantos arredondados
  e os botões da Central.
- **Janelinhas de aviso e de alarme** (3.33) no visual da Central quando a Central está ligada: moldura do
  Farol, faixa colorida do nível (alerta, atenção, informação), ícone do tipo de aviso e o texto em título + detalhe; o
  alarme mostra a hora em destaque, o nome e Local/Servidor, com a borda mais clara enquanto toca.
- **Tamanho da Central** (3.31): arraste a alça ◢ no canto inferior direito para aumentar ou diminuir a Central
  inteira (70% a 130%); duplo clique volta a 100%, ou use `/farol central tamanho 85`. Fica salvo na conta. Numa tela
  pequena (ou com a escala da interface grande), a Central e todas as janelas do Farol diminuem sozinhas para caber
  (3.34.1).
- Na primeira vez que você abre o Farol na sessão (botão do minimapa, clique direito na barra, `/farol central`), a
  Central começa pela **Início** (3.34.1).
- As outras seções são as janelas de sempre, encaixadas na Central; arrastá-las move a Central. Com o estilo
  detalhado ligado, qualquer janela do Farol (por comando, pelo menu ou pelo botão do minimapa) abre dentro dela.
- **Topo limpo (3.44):** só a busca, o título e o fechar. Idioma e a escolha entre Central e janelas soltas ficam em **Configurações ›
  Geral**; o **Resumo agora** fica no cartão Atalhos de lá; a linha de baixo mostra a versão.
- **Recolher o menu (3.44):** o botão de seta embaixo da barra lateral deixa só os ícones (passe o mouse para ver o
  nome) e a Central fica mais estreita; os dados continuam do mesmo tamanho. Quer os dados maiores? Recolha e arraste a
  alça ◢: mesmo espaço, texto maior. O Farol lembra a sua escolha (aberta para quem atualiza).
- **Barra lateral em grupos (3.45):** Início e Funções no alto, depois **Personagens** (personagens,
  profissões, reputações, ouro e progresso), **Progresso** (metas, missões, masmorras, combate), **Itens** (onde
  está o item, guardados, saques, correio) e **Dia a dia** (tarefas, anotações, alarmes, avisos, desempenho); **Configurações** fica
  no pé. Função desligada aparece apagada, com "off": continua abrindo (com o botão Ligar) e nada liga sozinho. O nome e
  o nível do personagem foram para a linha de baixo, ao lado da versão.
- **Botões mais claros (3.46):** dentro da Central, ligar ou desligar uma função é um **interruptor** (dourado com a
  bolinha à direita = ligado; escuro = desligado) nos Funções e nas seções com registro (receitas, correio,
  reputações, linha do tempo, combate); os outros botões são bronze, o principal com borda dourada, e só **apagar** é
  vermelho com ⚠. As caixinhas das Configurações ficam como estavam; as janelas soltas continuam com os botões do jogo.
- **Cabeçalho das seções (3.47):** toda seção da Central começa com a mesma faixa: ícone, nome e uma linha de estado
  ("64 receitas · 5 personagens anotados", "diárias 2 de 3 · semanais 0 de 2"...). Nas seções com registro (receitas,
  correio, reputações, linha do tempo, combate, missões concluídas) o interruptor **Registro** e o botão vermelho de
  apagar ficam sempre à direita dela; nas outras, só o estado. A caixinha "Registro" das Missões concluídas virou esse
  interruptor dentro da Central.
- **Configurações mais amigáveis (3.48):** dentro da Central, as Configurações têm abas com ícone ("Itens da barra",
  Avisos, Geral) nos botões bronze da Central (a aberta em dourado), "Qual barra você está editando?" (barra
  desligada aparece apagada; passe o mouse para ver por quê), o cartão **Começo rápido**, em que cada pacote diz o que
  liga, "3 de 3 ligados" em cada cartão, uma dica só no rodapé com "13 de 31 itens na barra" e "⚙ configurar" escrito
  ao lado dos itens que têm configuração. Só "Esquecer personagens" fica em vermelho. As caixinhas e as janelas soltas
  continuam como estavam.
- **Sua barra (3.74):** na Central, a aba Itens da barra abre numa lista curta, **só com o que está na sua barra**, na
  ordem dela: as setas mudam a ordem, o X tira um item (com **Desfazer**) e a engrenagem abre a configuração dele. Uma
  linha mostra o que os itens dizem agora. **+ Adicionar item** traz os desligados, por grupo, cada um com uma frase; o
  item adicionado entra no fim da barra. **Ver todos os itens** traz as caixinhas de sempre. Nada muda na sua barra ao
  atualizar, e as janelas soltas continuam com o menu de sempre.
- **Página Novidades (3.89):** depois de atualizar, uma faixa na Início diz quantas novidades há; a página lista da mais nova à
  mais antiga, com uma frase, a versão e o botão para ligar ou ver cada uma. Também em Funções, na Busca e no
  `/farol novidades` (`/farol novidades tudo` = a lista inteira no chat). Nada liga sozinho.
- **Desempenho (3.88, vem desligado):** como o jogo está rodando nesta sessão: FPS (agora, média, mínimo e gráfico de 5
  minutos), travadas (quando e onde), conexão e os addons que mais pesam, com um diagnóstico em palavras simples (uma
  estimativa). O jogo não informa aos addons a temperatura nem o uso do processador, por isso eles não aparecem. Nada do que
  é medido fica salvo. `/farol desempenho ligar`.
- **Teclas da Central e da Busca (3.87):** em Esc → Opções → Teclas de atalho → AddOns → Farol, escolha uma tecla para
  abrir e fechar a Central e outra para abrir já com o cursor na caixa de busca. O Farol não define nenhuma tecla; as que
  você escolheu aparecem em Configurações → Geral → Central.
- **Nomes que abrem a ficha (3.86):** na Central, nome com uma linha fina embaixo abre a ficha do item ou do personagem:
  saques, correio, guardados, metas de farm, materiais das receitas, checklist, profissões da conta e outros. O resto da
  linha faz o mesmo de sempre, e Shift + clique nos saques continua colocando o link na sua caixa de chat.
- **Botão Voltar (3.85):** quando um clique leva de uma tela da Central para outra, um botão ao lado do título diz para onde
  volta ("< Lista de compras", "< Couro Macio"). Ele lembra os últimos 10 passos e devolve cada tela como estava (item ou
  personagem aberto, busca, filtro, aba das Configurações). Escolher uma tela na lateral começa de novo. Nada é salvo.
- **A barra leva ao lugar (3.76):** clique com o botão esquerdo num item da barra para abrir a tela que explica aquele
  número: o ouro abre Personagens (ou Gastos ou a Linha do tempo, se você usa), as metas abrem Metas, o relógio abre
  Alarmes, as bolsas abrem Onde está o item, e durabilidade, munição e Pedra de Regresso abrem o aviso delas. Clique de
  novo para fechar. O tooltip diz para onde o clique leva; itens sem tela própria (FPS, latência...) não têm clique. Só
  abre telas do Farol: nada acontece no jogo, nada é ligado e, em combate, nada abre. Arrastar e o clique direito
  continuam iguais. Vem ligado para todos; desligue em Configurações › Geral ("Clicar num item abre a tela dele").
- **Seus avisos (3.75):** na Central, a aba Avisos abre numa lista curta, **só com os avisos ligados**, com o número
  para mudar ali mesmo, **Ver exemplo** (a janelinha de verdade, marcada como exemplo e fora do histórico) e um X para
  desligar, com **Desfazer**. **+ Adicionar aviso** traz os desligados, por grupo, e diz quando cada um aparece. **Ver
  todos os avisos** traz a tela de sempre. Nenhum aviso liga ou desliga ao atualizar, seus limites continuam iguais e as
  janelas soltas continuam com o menu de sempre.
- **Aba Avisos mais amigável (3.49):** na Central, "Só os recomendados" e "Desligar todos" dizem o que fazem antes do
  clique, cada cartão mostra "3 de 5 ligados", os limites de munição e reagentes se leem como frase ("avisar com menos
  de 400 · crítico 200"), cada pausa tem "também em lutas" na mesma linha, "Adiar por padrão" substitui o rótulo
  antigo e uma dica só no rodapé ("5 de 17 avisos ligados") substitui o parágrafo longo — passe o mouse num aviso para
  ver o que ele faz.
- **Configurações mais simples (3.77):** na Central, a aba Geral tem cinco assuntos à esquerda — **Aparência**, **Idioma e
  chat**, **Barra e botões**, **Central**, **Perfis e dados** — e mostra só as opções do assunto escolhido, cada uma com
  uma frase do que faz (sem precisar passar o mouse). Apagar só existe em Perfis e dados, em vermelho, e continua pedindo
  um segundo clique. A Busca abre no assunto certo. A aba **Ferramentas** saiu da Central, porque a lateral e o "+ Mais
  funções" já levam a todas as seções; o menu das janelas soltas continua com ela. Nenhuma opção foi retirada e nada muda
  de valor ao atualizar.
- **Telas irmãs juntas (3.78):** telas do mesmo assunto dividem um botão na lateral, com abas no alto: **Profissões**
  (Este personagem · Todos os personagens · Receitas · Lista de compras), **Tarefas** (Este personagem · Todos os
  personagens) e **Ouro e progresso** (Linha do tempo · Gastos). Aba apagada = função desligada: clique para ler o que ela
  faz e ligar ali mesmo. O botão abre a última aba usada na sessão; Busca, comandos, a barra e os cartões da Início vão
  direto à aba certa. Nada foi retirado.
- **Funções por assunto (3.79):** a página Funções tem cinco assuntos à esquerda — **Personagens**, **Progresso**, **Ouro**,
  **Lutas**, **Dia a dia** e **Geral** — e mostra só as funções do assunto escolhido, cada uma com uma frase do que faz, onde aparece
  (na barra, na Central, na Início, aviso na tela, no chat...), o interruptor e, quando ligada e com tela própria, o botão
  **Abrir**. Nada foi retirado.
- **Central moderna (3.53–3.57; chamada de "visual novo" até a 3.56):** interruptor "Central moderna" no cabeçalho da Início, ou
  `/farol central visual on|off`. Vem ligado só em instalação nova; quem já usava o Farol continua na Central clássica
  até ligar. Janela e cartões arredondados com sombra leve, ícones de linha, cartões com faixa de título e barras mais
  finas. Desde a 3.54 **todas as telas da Central** usam o visual: quadros arredondados, botões próprios (a ação
  principal em dourado, apagar em vermelho), caixinhas desenhadas como interruptores e caixas de texto escuras e
  arredondadas, com borda dourada enquanto você digita. A alça ◢ muda o tamanho da janela de verdade: a Início se arruma
  em 2, 3 ou 4 colunas e, desde a 3.56, as outras telas usam o espaço sem zoom: listas (Saques, Onde está o item,
  Missões, Masmorras, Combates, Correio, Receitas, Avisos) mostram mais linhas, cartões (Profissões, Personagens,
  Tarefas, Metas, Guardados) alargam ou vão para mais colunas e a caixa das anotações alarga — a letra fica no tamanho
  escolhido nos botões − / +. Desde a 3.57 Configurações, Funções e Busca também usam o espaço: os cartões
  de cada aba das Configurações vão para até 4 colunas (ou mais grupos de itens lado a lado), Funções mostra
  os 4 cartões lado a lado, a Busca vai para 3 colunas e mostra até 10 resultados por cartão, e Tarefas põe o lembrete
  numa 3ª coluna. Recolher a
  lateral mantém o tamanho da janela e alarga os cartões. Desligar volta à Central clássica.
- A barra em si não muda nos dois estilos. Só leitura; nada é enviado.

## Itens guardados (para depois)

Desde a 3.26, dá para ter uma lista de itens que você quer guardar — por exemplo um material de uma receita que só
aprende num nível mais alto. Abra com `/farol guardar` ou **Guardados...** em Menu > Ferramentas. A lista é da
**conta inteira** (até 50 itens).

- No topo: o item — **clique na caixa para escolher numa lista do que você tem** (bolsas, mais o banco como estava na
  última vez que você o abriu; digitar filtra, a rodinha rola, clique ou Enter escolhe), ou use `/farol guardar` e
  Shift + clique no item —, um **motivo** opcional e
  **quando** ele fica útil: sem prazo, num **nível do personagem** ou num **nível de profissão** (das suas profissões).
  Clique numa linha para trazê-la de volta ao formulário e mudar.
- Cada linha mostra quantos você tem (e quantos estão no banco, quando o jogo informa), o motivo e o estado:
  "nível 35 — faltam 7", "já pode" ou "sem prazo". **X** tira da lista, com **Desfazer** no rodapé.
- Itens guardados não entram no **Lixo nas bolsas**. A janela de **Saques** tem um botão **Guardar** em cada item
  (um ✓ quando já está guardado).
- O jogo só mostra o banco enquanto ele está aberto: ao abrir, o Farol anota quais itens estão lá (número e nome do
  item, até 1000, por personagem) só para essa lista. Ele nunca abre o banco nem mexe em itens.
- Lembretes opcionais (desligados, na janela ou por comando):
  - **no comerciante** (`/farol guardar comerciante on`): quais guardados estão nas bolsas, com o motivo;
  - **na hora certa** (`/farol guardar hora on`): uma vez por personagem, ao chegar no nível ou na profissão;
  - **no tooltip do item** (`/farol guardar tooltip on`): uma linha "Farol: guardado — motivo".
- Item opcional na barra **Itens guardados** (desligado): `Guardados 4 · 1` = 4 guardados, 1 já pode.
- O Farol nunca vende, move nem trava itens: só lembra. Nada é enviado; a lista é conferida ao carregar.

## Resumo da sessão

`/farol resumo` mostra, **só no seu chat**, o que você fez nesta sessão:

```
Farol: resumo da sessão (2h 14m):
Farol:   Ouro: +38g 12s (+17g 6s/h) · XP: +84.2k (1 nível, 37.6k/h)
Farol:   Reputação: +1.3k Harbor Guild (Honrado → Reverenciado)
Farol:   Saques: 46 (3 raros, 1 épico) · Avisos: 2
```

- Quando você sai do jogo, o Farol guarda esse resumo para o personagem e, **na próxima vez que você entrar**, mostra
  "última sessão (data, duração)" no seu chat. Ele não aparece depois de um `/reload`, e sessões com menos de
  5 minutos não são guardadas.
- Para desligar: **Resumo da sessão ao entrar** no menu de opções, ou `/farol resumo off`.
- Usa os mesmos números da barra (ouro da sessão, XP/h, reputação por hora) e os históricos de saques e de avisos.
  Nada é enviado a ninguém.

### Mensagens do Farol numa aba de chat própria (desde a 3.20)

O Farol só escreve no **seu** chat (nada é enviado). Por padrão, no chat principal; para separar:

1. Clique direito numa aba do chat → **Nova janela** e dê o nome **Farol** (uma vez; o Farol nunca cria nem renomeia
   abas).
2. Escolha em Menu > Geral > **"Mensagens do Farol em"**, ou digite `/farol chat Farol`.

Tudo o que o Farol escreve vai para lá: resumo da sessão, avisos no chat, diagnóstico, respostas dos comandos,
novidades. As janelinhas de alarme e de aviso continuam na tela, como antes. Se a aba for fechada ou renomeada, as
mensagens voltam ao chat principal, para nada se perder. `/farol chat` lista as suas janelas de chat;
`/farol chat principal` volta ao padrão.

### De onde vem o XP e o ouro (opcional, desde a 3.19)

Ligue **"Mostrar de onde vem o XP e o ouro"** (Menu > Geral, ou `/farol origem on`) e os tooltips do XP e do ouro,
além do resumo da sessão, dividem a sessão por origem:

- **XP:** missões (com quantas você entregou), monstros (XP ganho em luta ou até 3 s depois) e outros (descobrir
  lugares, profissões).
- **Ouro:** recompensas de missão, saque de monstros (com a janela de saque aberta), vendas ao comerciante, compras
  e consertos no comerciante, e outros (correio, leilão, troca, treinadores, voos...).
- Missões usam o XP e o ouro que o jogo informa na entrega; se o jogo não informar, conta a mudança que chega junto
  da entrega (até 2 s). "Outros" é sempre o total da sessão menos as outras origens, então a soma bate com o ouro e o
  XP da sessão. O `/farol diagnostico` mostra se o jogo informou a recompensa.
- As porcentagens são da sessão inteira (o jogo não informa quanto tempo você passou em cada atividade, então não há
  "por hora" de cada origem). Vem desligado; só lê eventos que o jogo já manda; nada é enviado.

## Janela de últimos saques

Uma janela separada que lista os itens que **você** saqueou ou recebeu, do mais novo para o mais antigo.

- Abra pelo **botão de bolsa ao lado da barra** (um número verde mostra os itens saqueados desde a última vez
  que você abriu), pelo botão **Saques...** no menu de opções, ou com `/farol saque`.
- Menu **Mostrar** — 5, 10, 15 ou 20 itens recentes.
- Menu **Qualidade** — marque Inferior, Comum, Incomum, Raro, Épico e Lendário+ (nomes e cores vêm do próprio jogo), ou use *Marcar todas* / *Desmarcar todas*.
- **Redimensionável** — arraste a alça do canto; a lista acompanha a largura e rola com a roda do mouse quando não cabe tudo. O tamanho fica salvo.
- Cada linha mostra o ícone, o link do item colorido, a quantidade e **quando** você saqueou: **Hoje 21:42**,
  **Ontem 21:27**, ou a data para os mais antigos (**08/11 21:12**). Passe o mouse para ver o tooltip do item, que
  também mostra a data completa ("Saqueado: domingo, 08/11/2026 às 21:12"); **Shift+clique** coloca o link na sua
  caixa de chat (você decide se envia).
- O histórico é salvo **por personagem** (últimos 100 itens). **Apagar** pergunta antes ("Apagar 23 itens?") e o
  segundo clique, em até 5 segundos, apaga tudo. O mesmo vale para o Histórico de avisos e para as masmorras.

Ele lê só as mensagens de saque do próprio jogo sobre **você** ("Você recebe saque: …"), usando os textos do
cliente, então funciona em qualquer idioma. O saque de outros jogadores é ignorado. Em algumas situações de
instância/combate o cliente moderno pode esconder o conteúdo do chat dos addons; esses itens simplesmente não são registrados.

## Itens da barra

Seis itens vêm ligados (FPS, latência, coordenadas, zona, durabilidade e ouro); os outros começam desligados —
marque no menu.

Os itens de sessão (ouro da sessão, ouro/h, XP/h, reputação por hora, tempo de sessão) contam desde que você entrou ou deu `/reload`.
Use **Zerar sessão** no menu, ou `/farol sessao zerar`, para recomeçar (por exemplo, ao trocar de lugar de farm).

| Item             | Mostra                                                    | Nome no comando | Padrão     |
|------------------|-----------------------------------------------------------|-----------------|------------|
| FPS              | Quadros por segundo (verde ≥ 50, amarelo ≥ 25)            | `fps`           | ligado     |
| Latência         | A maior entre latência local/mundo (verde ≤ 100 ms)       | `ms`            | ligado     |
| Memória          | Memória Lua total (interface + addons)                    | `mem`           | desligado  |
| Coordenadas      | Sua posição no mapa (`--` dentro de instâncias)           | `coords`        | ligado     |
| Zona             | Nome da zona atual                                        | `zona`          | ligado     |
| Velocidade       | Velocidade de movimento (100% = correndo normal)          | `vel`           | desligado  |
| Durabilidade     | Sua peça **mais danificada** (vermelho abaixo de 20%)     | `durab`         | ligado     |
| Bolsas           | Espaços livres / total (vermelho com 2 ou menos)          | `bolsas`        | desligado  |
| Lixo nas bolsas  | Valor de venda dos itens cinzentos e espaços que ocupam   | `lixo`          | desligado  |
| Munição e reagentes | Munição/reagentes da sua classe, com cores pelos seus limites | `municao` | desligado  |
| Ouro             | Dinheiro do personagem (total opcional de todos os seus personagens) | `ouro` | ligado     |
| Ouro da sessão   | Quanto ganhou ou gastou desde que entrou / `/reload`      | `sessao`        | desligado  |
| Ouro por hora    | Ouro da sessão por hora (vermelho quando negativo)        | `ouroh`         | desligado  |
| Experiência (XP) | % de XP e bônus descansado (some no nível máximo)         | `xp`            | desligado  |
| XP por hora      | XP/h e tempo até o próximo nível (após 1 min de sessão)   | `xph`           | desligado  |
| Reputação        | Facção acompanhada: nível (cores do jogo), progresso %, rep/hora | `rep`           | desligado  |
| Profissões       | Profissões principais com nível/limite do treinamento (amarelo perto, vermelho no limite) | `prof` | desligado |
| Missões concluídas | Total de missões concluídas deste personagem (lista de cada personagem na janela) | `concluidas` | desligado |
| Horário          | Hora local, ou do servidor (opção no menu)                | `hora`          | desligado  |
| Resets           | Tempo até o reset diário e o semanal                      | `reset`         | desligado  |
| Anotações        | Anotações pendentes do bloco de notas (`Notas 2/5`)        | `notas`         | desligado  |
| Itens guardados  | Itens guardados para depois e quantos já podem ser usados (`Guardados 4 · 1`) | `guardados` | desligado |
| Tempo de sessão  | Quanto tempo está jogando desde que entrou / `/reload`    | `tempo`         | desligado  |
| Amigos online    | Quantidade de amigos online (WoW + Battle.net)            | `amigos`        | desligado  |
| Guilda online    | Quantidade de membros da guilda online (some sem guilda)  | `guilda`        | desligado  |

**Ordem:** na Central, use as setas em Configurações › Itens da barra. Em qualquer lugar, abra **Ordem...** no menu de opções (ou `/farol ordem`) e use as setas [▲]/[▼] para mover cada item;
a barra muda na hora (em qualquer formato). Os itens escondidos aparecem em cinza, para você já deixar a posição
pronta. **Restaurar ordem padrão** (ou `/farol ordem padrao`) desfaz tudo.

Exemplo: `/farol hide ouro` esconde o ouro; `/farol show ouro` mostra de volta. Também funcionam
`mostrar`/`esconder` e os nomes em inglês (`zone`, `gold`, `bags`…). Suas escolhas ficam salvas.

**Reputação:** mostra a facção que você marcar como **"Mostrar como barra de experiência"** no painel de reputação
do jogo. O tooltip mostra também o progresso, a reputação por hora e uma estimativa do tempo até o próximo nível.

**Ouro de todos os seus personagens:** o Farol lembra do ouro e do nível de cada personagem **seu** quando você
joga com ele, e o tooltip do ouro lista todos por reino (do mais rico ao mais pobre, com a última vez que você jogou
com cada um) e o total. Marque **Ouro de todos os personagens na barra** (ou `/farol ouro total on`) para ver
`123g 45s 67c (Total 1482g 10s)`. Ele só conhece um personagem depois que você entra com ele uma vez com o Farol
ligado. Use **Esquecer personagens** nas opções (dois cliques para confirmar) ou `/farol ouro esquecer Nome` para
personagens que você apagou. Tudo fica só no seu computador.

**Descanso dos seus personagens:** ao sair, o Farol também guarda o seu XP descansado e se você estava numa estalagem
ou cidade. O tooltip do ouro mostra então uma **estimativa** para os outros personagens — por exemplo
`Mira (34) 150% cheio` ou `Tomas (22) 5% cheio em ~9d 16h` — pelas regras do estilo clássico: em estalagem/cidade,
5% de um nível a cada 8 horas; fora, um quarto disso; até 150%. O valor real substitui a estimativa quando você entra
com o personagem. Aviso opcional (desligado por padrão) na janela de Avisos ou com `/farol aviso descansado on`:
"Descanso cheio (150%): Mira (34)…", uma vez por sessão.

**Lixo nas bolsas:** soma o preço de venda dos itens cinzentos (Inferior), por exemplo `Lixo 3g 26s (3)`; o
tooltip mostra os que valem mais. **O Farol nunca vende nada** (isso seria automação): quem vende é você, no
comerciante. Itens que o jogo ainda não carregou entram na conta assim que as informações chegam.

**Profissões:** a barra mostra as profissões principais (ou as secundárias, se você não tiver principal); o tooltip
lista todas, incluindo culinária, pesca e primeiros socorros, com os pontos ganhos nesta sessão.

**Resets:** contagem regressiva até o reset **diário** e o **semanal**, com o tempo que o próprio jogo informa. O
tooltip mostra quando cada um acontece, na hora local e na do servidor. Clientes antigos só informam o diário.
O tooltip também lista as suas **instâncias salvas** (bloqueios de raide/masmorra) — por exemplo
`Núcleo Derretido 7/10 chefes, reset em 2d 4h` — e o tooltip do ouro mostra onde os seus **outros personagens** estão
salvos (guardado ao sair; bloqueios vencidos somem sozinhos). `/farol instancias` lista tudo no seu chat. Para ter a
lista, o Farol pede ao servidor uma vez ao entrar e, depois, no máximo uma vez por minuto (o mesmo pedido da janela de
Raide do próprio jogo).

**Tooltip:** passe o mouse num item para ver **só os detalhes dele** — por exemplo, o ouro mostra seu ouro, ouro por
hora, seus personagens e o descanso/instâncias deles; a durabilidade mostra cada peça danificada; os Resets mostram os
horários e as instâncias salvas. No fim, uma linha diz para onde o clique leva (3.80). Segure **Shift** no item para ver
a explicação dele e as instruções. A borda da barra mostra um **resumo**: ouro, XP, bolsas, durabilidade e o próximo
reset; com **Shift** nela, você vê **tudo** de uma vez: latência local/mundo, subzona, XP exato, hora local *e* do
servidor, amigos separados por WoW / Battle.net, e mais.
Listas longas mostram 5 linhas e "e mais N". Prefere o jeito antigo? Marque **Tooltip completo** na janela de
Aparência (`/farol aparencia tooltip`).

**Privacidade:** os itens de amigos e guilda leem só **quantidades**; nenhum nome é lido ou guardado.

## Idioma

Por padrão o addon usa o idioma do seu cliente: **português** em clientes `ptBR`/`ptPT`
e **inglês** em todos os outros. Você pode trocar a qualquer momento com `/farol lang pt` ou `/farol lang en`;
a escolha fica salva.

## Descobrindo a versão do seu cliente

Rode `/farol version` no jogo. O número de Interface que aparecer vai na primeira linha do `.toc`:

- `Farol_Mainline.toc` — **WoW Forever** (16001) e Retail. **É este o arquivo que o WoW Forever lê.**
- `Farol_Camelot.toc` — reserva específica do WoW Forever (16001)
- `Farol_Vanilla.toc` — Classic Era (11507)
- `Farol.toc` — padrão para qualquer outro cliente

O cliente escolhe o `.toc` com o sufixo correspondente e, se não houver, usa o padrão. Se um patch futuro do
WoW Forever marcar o addon como incompatível, atualize o número no `_Mainline.toc` a partir da versão da tela
de login (ex.: 1.60.1 → 16001), ou confira no jogo com `/run print(select(4, GetBuildInfo()))`.

### Observações sobre o WoW Forever

O WoW Forever roda no cliente moderno (Midnight) e herda as restrições de combate chamadas "secret values".
Toda leitura do Farol é protegida: se o jogo esconder ou bloquear um valor (por exemplo, em combate), o painel
mostra `--` em vez de dar erro.

O WoW Forever **não informa o reino** e os personagens têm **nome e sobrenome**. O Farol identifica cada personagem
pelo nome + sobrenome (ex.: "Oxis Raknash") e agrupa todos num reino de reserva, mostrado como "este reino". Isso vale
para o ouro e o descanso dos seus personagens, as instâncias salvas, os perfis por personagem e as missões concluídas.
`/farol aviso status` mostra como o personagem foi identificado. No momento de sair do jogo, o WoW Forever informa
0 de ouro; por isso o Farol grava o ouro da última leitura feita durante o jogo, e outras leituras que falharem nessa
hora (XP descansado, instâncias salvas, lugar da Pedra de Regresso) nunca apagam o que já estava salvo.

`/farol diagnostico` (desde a 3.18) mostra **no seu próprio chat** como o jogo respondeu: nome e sobrenome do
personagem, o reino como o jogo informou, o ouro atual, se o jogo informou 0 de ouro no seu último logout (e o Farol
manteve o valor certo), hora do servidor e resets, missões concluídas e quantas vezes alguns eventos do jogo aconteceram
nesta sessão (entrega de missão, janela de recompensa, missão aceita, ouro mudou). Só lê: nada é enviado nem pedido ao
servidor, e as contagens ficam só na memória. Um print dele ajuda muito ao relatar um problema.

**Leve no jogo (3.52):** cada parte do Farol só "acorda" quando tem o que fazer (uma caixa de correio para ler,
bolsas que mudaram, uma masmorra em andamento, uma busca sendo digitada) e dorme o resto do tempo; com o registro de
combate desligado, o Farol nem escuta os eventos da luta. O `/farol diagnostico` mostra quanta memória o Farol usa e
quantas partes estão trabalhando agora.
**A medição aponta o culpado (3.60.2):** o `/farol diagnostico medir` também lista as funções do Farol que mais
criaram memória e quais módulos ficaram trabalhando, para o relato já apontar a causa. O diário de missões agora é
lido uma vez e guardado até o jogo avisar que mudou.

**Receitas e Reputações mais leves (3.60.3):** com a Central aberta em Receitas ou Reputações, o Farol não remonta
mais a lista inteira de receitas (nem refaz a conta de cada facção) a cada segundo; guarda o resultado até algo
mudar. O cabeçalho da seção reconta a cada 5 s. Nada muda no que se vê.

**Início mais leve com planos de fabricar (3.60.1):** com a Central aberta na Início e planos de "Fabricar", o Farol
não reconta mais a cada segundo o que todos os personagens têm; só quando bolsas, banco, correio, receitas ou planos
mudam (ou uma vez por minuto). Nada muda no que se vê.

**Medir o Farol (3.60):** `/farol diagnostico medir` observa por 60 segundos quanto a memória do Farol cresce e depois
diz o que estava aberto (qual Central e página, quantas barras, quantas partes trabalhando), se isso é leve, normal
ou pesado, a causa mais provável quando é pesado, e compara com a medição anterior da mesma sessão
(`/farol diagnostico medir parar` cancela). Só lê: nada é salvo nem enviado. Experimente com a Central aberta e depois
fechada, e mande os dois resultados ao relatar lentidão.
**Ainda mais leve (3.59):** a barra atualiza uma vez por segundo e só redesenha o que mudou; o lixo nas bolsas só é
relido quando as bolsas mudam; a Central moderna não "veste" de novo todos os interruptores e botões a cada segundo, e
a lateral e os cartões da Início só redesenham quando o que mostram muda. Com a Central aberta nas Configurações, o
Farol cria cerca de 5× menos memória temporária (menos trabalho para a limpeza de memória do jogo). Nada do que se vê
muda.

## Segurança

Segurança da informação é a primeira regra deste projeto:

- **Nada sai do seu computador.** O addon não usa `SendAddonMessage`, chat ou qualquer canal para enviar dados.
- **Nenhum código externo é executado.** Sem `loadstring`/`RunScript`; comandos aceitam só palavras fixas.
- **Sem automação.** Ele só lê e exibe informações; não joga por você (o que violaria as regras do servidor).
- **Dados salvos são validados.** `FarolDB` guarda só as suas configurações: posição e estado do painel, idioma,
  itens visíveis e a ordem deles, aparência, alarmes (hora, tipo de relógio, ligado/desligado, um nome já limpo e o
  tempo da soneca), ajustes da janela de saques e dos avisos (desde a 3.0 os ajustes da barra ficam agrupados num perfil), as suas anotações (bloco de notas, títulos e textos conferidos ao carregar) e o ouro e o nível dos **seus próprios** personagens
  por reino (para o total da conta). `FarolCharDB` (por personagem) guarda só o histórico
  de saques (links de item validados), os 10 últimos avisos, o resumo da última sessão (só números, inclusive o XP/ouro por origem quando essa opção está ligada) e se o jogo informou 0 de ouro no último logout (sim/não e quando, para o `/farol diagnostico`). Tudo é verificado ao carregar — um arquivo corrompido
  ou adulterado volta para os valores padrão.
- **Baixe só das fontes oficiais** (este repositório ou a página do CurseForge). Addons são texto Lua: você pode ler
  todo o código na pasta `Farol`.

Encontrou um problema de segurança? Relate de forma **privada** (Security → Report a vulnerability), como explicado
no [`SECURITY.md`](SECURITY.md). Nunca inclua dados pessoais, senhas ou informações da sua conta.

## Testes

O addon tem testes automáticos que rodam **fora do jogo**, em Lua 5.1 (a mesma versão do cliente do WoW),
usando um simulador simples da API do WoW (`tests/wow_mock.lua`). Eles cobrem a barra nos clientes WoW Forever
e 3.3.5a, os valores bloqueados (secret values), o menu de opções, os alarmes e a soneca, a janela de saques,
os avisos (inclusive os lembretes de pausa e água e a janela agrupada), a aparência, a reputação, os resets, o resumo
da sessão, os arquivos `.toc`, uma varredura que falha se o código algum dia usar APIs de automação, de mensagens ou
de execução de código, uma checagem de que o addon não cria nomes globais genéricos (só `Farol…`), e um fuzzing com
comandos, mensagens de chat e dados salvos aleatórios e maliciosos. A suíte roda em Lua 5.1 e também é conferida em
Lua 5.4. Ela roda **duas vezes**: uma com um simulador "de livro" e outra ("forever-real") do jeito que o WoW Forever
responde de verdade — reino vazio, sobrenome no nome do personagem e ouro 0 ao sair —, além de um teste em que todas
as leituras do jogo voltam 0 ou vazio no logout e nada salvo pode se perder.

```
lua5.1 tests/run.lua
```

O GitHub Actions roda os testes em cada pull request e em cada push na `main` (`.github/workflows/tests.yml`). As
execuções da `main` (e as rodadas à mão, em *Run workflow*) anexam um pacote `Farol-<versão>` pronto para instalar, guardado
por 7 dias (aba Actions → a execução → *Artifacts*). Cada execução também
faz uma verificação de segurança automática (`lua5.1 tests/security.lua`): nada de segredos, e-mails ou pastas pessoais
no repositório, o próprio workflow (ações fixadas pelo commit, permissão só de leitura, sem segredos), só arquivos de
addon no pacote e a mesma versão em todos os `.toc`; também roda os testes em Lua 5.4 três vezes e confere o pacote.

## Publicando no CurseForge

O texto da página está em [`assets/curseforge-description.md`](assets/curseforge-description.md) e o avatar do
projeto em [`assets/farol-icon-400.png`](assets/farol-icon-400.png); as imagens (ilustrações) estão em
[`assets/curseforge/`](assets/curseforge/). Envie um ZIP que tenha na raiz **só** a pasta `Farol` (com o
`LICENSE.txt` dentro dela — qualquer arquivo solto na raiz é recusado), e selecione a versão do jogo do WoW Forever
(1.60.1). Cada execução do GitHub Actions na `main` monta esse pacote para você (*Artifacts*).

O ícone do jogo (`Farol/Media/Farol.tga`, que aparece na lista de AddOns) é uma arte original feita para este projeto.

## Conformidade com a política de addons da Blizzard

Este addon segue a [Política de Desenvolvimento de AddOns da Blizzard](https://us.forums.blizzard.com/en/wow/t/ui-add-on-development-policy/24534):

| Regra da política | Este addon |
|---|---|
| Deve ser gratuito | ✅ Gratuito, licença MIT — sem versão paga nem funções pagas |
| Código visível (sem ofuscação) | ✅ Lua simples e comentado na pasta `Farol` |
| Sem propaganda, e sem pedido de doação no jogo | ✅ Nenhum no jogo. O único link de doação é opcional e fica na página do CurseForge e neste README, como a regra 5 da política permite ("limitado ao site ou ao site de distribuição do addon") |
| Não pode prejudicar o desempenho do servidor | ✅ Só dois pedidos ao servidor, ambos de leitura e com limite: a lista da guilda (no máximo 1 vez por minuto, só com o item Guilda ligado) e a lista de instâncias salvas (1 vez ao entrar e depois no máximo 1 vez por minuto) — os mesmos pedidos que as janelas de Guilda e de Raide do jogo fazem |
| Não pode automatizar o jogo | ✅ Usa só a API oficial de addons para **ler e mostrar** informações; nunca lança magias, move, seleciona alvos, compra, vende ou manda mensagens |
| Deve seguir os Termos de Uso / EULA | ✅ Sem programas externos, sem leitura de memória, sem injeção — não é um `.exe` |

**Não é afiliado à Blizzard Entertainment.** World of Warcraft e WoW Forever são marcas da Blizzard Entertainment, Inc.

### Como evitar banimento

- O que dá ban são **bots, programas de automação, "unlockers", ferramentas de memória/injeção e exploits** — não addons Lua comuns como este.
- Evite programas que apertam teclas por você (ex.: macros de AutoHotkey); eles podem gerar ban por "automação de terceiros".
- Nunca rode um `.exe` que diga ser addon. Addon de verdade é só arquivo de texto `.lua`/`.toc`/`.xml`.
- Baixe só deste repositório (ou das releases oficiais dele) e nunca digite sua senha fora do launcher oficial da Battle.net.

## Gostou do Farol?

- **Deixe um comentário na [página do CurseForge](https://www.curseforge.com/wow/addons/farol).** Isso ajuda outros jogadores a achar o Farol e me diz o que melhorar.
- **Achou um erro ou tem uma ideia?** [Abra uma issue](https://github.com/PedroHBorgens/Farol-WoW-Forever-Addon/issues) — eu leio todas.
- **Quer agradecer?** Você pode me pagar uma cerveja pelo PayPal: envie o valor que quiser para **pphhbbdev@gmail.com** (no PayPal, escolha *Enviar* e digite esse e-mail). É totalmente opcional: o Farol continua gratuito, com todas as funções, para todo mundo, e a doação não libera nada.

## Histórico de versões

Veja o [`CHANGELOG.md`](CHANGELOG.md) para as mudanças de cada versão (em inglês).

## Licença

MIT — use, modifique e distribua livremente. Veja `LICENSE`.
