# Campanha de STILL HUMAN

Atualização: a etapa de interface adicionou menu inicial e persistência em disco. Consulte [CHECKPOINTS.md](CHECKPOINTS.md); as referências abaixo a persistência somente na sessão descrevem o estado anterior dessa etapa.

Abra `project.godot` no Godot e pressione F5. A cena principal é `scenes/neighborhood.tscn`. Uma sessão nova começa no primeiro capítulo. E interage; os botões/Enter avançam falas e escolhem respostas; I abre documentos. E não avança o diálogo recém-aberto. O relógio anda normalmente enquanto se explora; a cama avança até as 06h, após os requisitos do abrigo e das conversas.

| Capítulo / ID | Próxima ação e conclusão |
| --- | --- |
| 1 / `shelter` | Examinar/reparar a janela junto ao fogão com 3 tábuas (quintal e rua), fechar a porta, ouvir Cortman de noite no abrigo e descansar. Reparo antecipado vale. |
| 2 / `neighbors` | Casa vizinha, a leste: bilhete, lâmina sobre a mesa e cadeira reparada. Os três registros são obrigatórios; a fotografia da família pode ser examinada sem bloquear esta etapa. |
| 3 / `research` | Bancada junto à cozinha: selecionar lâmina, confirmar exame, registrar observação/hipótese/pergunta. |
| 4 / `contact` | Ruth aparece durante o dia no caminho entre as casas, perto do varal. Abordagem, aceitação e transição ao abrigo. Fechar a porta aciona seu comentário sobre a barra. |
| 5 / `companionship` | Primeira conversa à noite, descanso, retorno diurno à cadeira vizinha, segunda conversa em outra noite, novo descanso e terceira conversa em outra noite. Ruth fica junto à mesa. |
| 6 / `revelation` | Examinar amostra consentida, despertar, recolher carta/frasco na mesa, ler a carta pela mochila, examinar medicação na bancada, selecionar fotografia ao lado da cama, hesitação/captura/último encontro/final. Nova partida está disponível no final. |

## Organização e estado

- `scripts/campaign_dialogue.gd`: falas e documentos originais em português; o bilhete existente em `item_catalog.gd` foi preservado.
- `scripts/campaign_data.gd`: estrutura inicial, IDs de objetivos e contrato de pré-requisitos/conclusões.
- `scripts/campaign_director.gd`: avaliação do estado real, objetivos, roteamento dos objetos, encontros, escolhas, transições e debug.
- `scripts/narrative_ui.gd`: apresentação e avanço explícito. `scripts/ruth.gd`: personagem provisória sem colisão, dano ou grupo hostil.
- `InventorySession.campaign`: capítulo, objetivo, eventos, evidências, escolhas, descansos e localização lógica de Ruth. Persistência **somente na sessão**, inclusive recarregamento do cenário; não há salvamento em disco nem botão Continuar.

Eventos principais: `cortman`, `first_rest`, `research`, `arrival`, `door`, `night_one`, `revisit`, `night_two`, `night_three`, `exam`, `wake`, `letter_read`, `medicine`, `departure`, `ending`. A conclusão é idempotente. Interromper uma conversa incompleta por troca de cena permite recomeçá-la, sem repetir recompensas. Objetivos verificam inventário e reparos atuais, não apenas sinais de coleta.

Evidências consultáveis, únicas e sem consumo: `sample`, `chair_record`, `chair_detail`, `research_record`, `ruth_sample`, `exam_record`, `letter`, `medication`, `medicine_record`, `family`, além de `neighbor_note`. O resultado confirmado é um registro separado da amostra; não há spoiler no nome anterior ao exame. Documentos não ocupam os espaços de suprimentos.

`choices.approach` (`distance`/`insist`) muda a reação imediata e a confiança expressa na terceira noite. `choices.gesture` (`water`/`space`) muda o gesto inicial e sua lembrança na terceira noite. `choices.music` (`lower`/`off`) muda a resposta cotidiana e a referência de Ruth no final. Não são rotas alternativas nem pontos de romance.

As noites usam eventos + contagem de descansos + última noite efetivamente vivida. Saltar dias não executa encontros automaticamente. Uma noite perdida é recuperável em outra noite válida. Descanso informa a conversa pendente; Ruth tem raio de interação amplo. Durante diálogos, relógio/IA/dano/mira/interações ficam bloqueados, golpes inimigos passam a recuperação de 1,2 s e o ataque do jogador impede iniciar o diálogo. O final suspende o mundo sem reduzir a vida a zero.

## Adaptação e encenação

As três noites, os objetos, a meia-lua na cadeira e todas as falas são originais desta adaptação, não transcrições de Matheson. A morte do marido pertence às caçadas passadas de Neville. A nova sociedade não é tratada como moralmente perfeita; sentimentos e medo de Ruth coexistem. Medicação controla a condição ficcional, não cura e não habilita receitas.

O mapa existente concentra a exploração. Cortman é uma voz textual exterior, sem inimigo eliminável ou dublagem. Ruth usa silhueta provisória com respiração/recuo, sem escolta ou colisão; aproximação, golpe, passagem de tempo e captura usam texto e fades. O pano à mesa e a ausência de Ruth marcam mudanças domésticas. O último encontro é representado sobre fundo escuro, sem construir prisão, cidade ou multidão. A fotografia registra Virginia e Kathy e o antigo quarto convertido em depósito.

## Validação

Com o executável do Godot disponível como `godot`:

```sh
godot --headless --path still-human-game --editor --import
godot --headless --path still-human-game --script res://tests/campaign_playthrough.gd
godot --path still-human-game --script res://tests/campaign_playthrough.gd -- alternate
godot --headless --path still-human-game --script res://tests/campaign_edges.gd
```

O percurso completo foi executado em headless e em janela, nas duas combinações de escolhas. Não usa inicialização de capítulos: coleta, interações E, diálogos, leitura, bancada, descanso, final e nova partida seguem o fluxo normal. O teste posiciona o jogador e acelera a passagem do tempo; não substitui uma sessão manual de caminhada/combate. Confere alcance/linha de visão dos alvos, coleta antecipada, noite perdida, bloqueio do sono, repetição, troca de cena, unicidade de Ruth, carta relida e reinício. Capturas em `/tmp/still-human-story-*.png` e `/tmp/still-human-campaign-ending.png` foram inspecionadas para legibilidade e sobreposição.

`campaign_edges.gd` cobre os seis preparadores de debug, bloqueio durante ataques, cancelamento do golpe inimigo, imunidade durante diálogos, troca de cena, cancelamento da bancada e recuperação do despertar sem repetir o exame confirmado. `inventory_smoke`, `day_cycle_smoke`, `combat_smoke` e `combat_playthrough` continuam cobrindo sistemas anteriores. Os dois testes focados em descanso removem o diretor narrativo para isolar a mecânica; as restrições narrativas de descanso são verificadas pelo percurso integrado.

Somente em builds de debug, fora de painéis: **Ctrl+Shift+1…6** prepara cada capítulo com reparos, documentos, eventos, Ruth e horário coerentes, e recarrega a cena. Os atalhos F6–F10 do relógio permanecem disponíveis. Não são necessários para concluir a campanha.

Limitações: arte/encenação provisórias, sem vozes, sem salvamento em disco. A validação visual foi automatizada, não uma sessão manual integral. Ritmo de leitura, espera entre noites e dificuldade do combate ainda precisam de avaliação humana.
