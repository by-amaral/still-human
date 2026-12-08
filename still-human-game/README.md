# STILL HUMAN — exploração, inventário e rotina do abrigo

Abra `project.godot` no Godot 4.7.2 e pressione F5. Cena principal: `scenes/neighborhood.tscn`. O mapa continua contínuo, com um jogador e uma câmera. O site não faz parte deste projeto.

## Controles e interfaces

- WASD/setas: movimento. Mouse: orientação. Recuo e passos laterais têm velocidades e passadas diferentes. F: lanterna.
- E: interagir com o único alvo indicado. Coletáveis mostram nome e quantidade. A coleta dá feedback breve, sem abrir papel.
- I: abrir/fechar a mochila. Painel escuro próprio com ícone da mochila, seções Suprimentos e Documentos, seleção e descrição.
- Documento selecionado: Ler abre o papel. Esc na leitura retorna à mochila; Esc na mochila fecha tudo. I fecha a mochila inclusive durante a leitura.
- Enquanto a mochila está aberta, movimento, orientação e ações do mundo ficam bloqueados.
- Fogão, mesa e cama têm indicações contextuais próprias. Papel é reservado às descrições narrativas e à leitura, não às ações domésticas.

## Percurso

1. A janela reparável fica na parede norte do abrigo, à direita do fogão. Aproxime-se pela passagem estreita entre fogão e divisória, perto de `(452, 270)`. Custa três tábuas.
2. Saia pela porta sul e contorne a casa pela lateral direita. A pilha no pátio fornece duas tábuas, perto de `(1060, 546)`.
3. A segunda pilha fornece quatro tábuas na calçada diante da casa vizinha, em `(1540, 1000)`.
4. Entre na casa vizinha. A anotação está no chão, em `(1800, 700)`, com espaço livre para aproximação.
5. Abra a mochila com I, selecione a anotação e pressione Ler. Volte ao abrigo e repare a janela.

A caixa de mantimentos da casa vizinha continua funcional: coleta duas porções. O fogão converte um mantimento em uma refeição se houver espaço. A mesa consome refeição e recupera disposição; a cama oferece descanso até as 06h quando os requisitos noturnos são atendidos, sem recuperar disposição ou itens. Esses recursos já tinham uso implementado e foram mantidos. Não há fome, peso ou descarte. A troca automática de lotes do armário foi retirada; baús e transferências estão fora desta etapa.

## Dados e ajustes

- `scripts/item_catalog.gd`: definições imutáveis com ID, nome, categoria, descrição, ícone, limite de pilha ou texto de leitura. Não armazena quantidades.
- `scripts/inventory_session.gd`: único autoload, registrado como `InventorySession`. Capacidade inicial: quatro pilhas. Tábuas, mantimentos e refeições empilham até cinco por espaço. Documentos ficam separados.
- `scripts/pickup.gd`: coletável. No Inspector, ajuste `instance_id`, `item_id` e `initial_amount`. IDs de instância devem ser únicos e estáveis; não use IDs de execução.
- `scripts/repair_window.gd`: ajuste `window_id` e `repair_cost` no Inspector. A janela muda de aparência, preservando as colisões.
- `scripts/inventory_ui.gd`: painel da mochila e leitura; reconstrução das linhas somente quando os dados mudam.
- `scripts/world_interaction.gd`: seleção por distância e consulta física que bloqueia interação através de paredes.
- `scripts/home_station.gd`: usos domésticos; toda mudança de itens passa pelo inventário central.

Para adicionar um item, acrescente uma definição ao catálogo. Use `category = supplies` e `stack_limit` para recursos, ou `category = documents` e `text` para leitura. Crie um Node2D com `pickup.gd`, um Sprite2D e ID de instância exclusivo. Se precisar de uso contextual, implemente o efeito em uma estação existente usando `add`, `count` e `consume`; não altere os dicionários de quantidade por fora.

## Sessão e novo jogo

O autoload conserva pilhas, documentos, quantidades restantes dos coletáveis e janelas reparadas durante `change_scene_to_file()` ou recarga da cena. Reabrir uma cena não reseta o inventário. Não há salvamento em disco.

Uma nova execução começa vazia. Para iniciar novo jogo dentro da mesma execução, chame `InventorySession.new_game()` e depois `get_tree().reload_current_scene()`. O primeiro passo limpa os dados; o segundo recria os objetos removidos. Não chame `new_game()` no `_ready()` de um cenário.

`scripts/supplies_state.gd` pertence ao protótipo anterior e não está mais ligado à cena. O estado ativo é apenas `InventorySession`.

## Validação

```sh
godot --headless --path . --editor --import
godot --headless --path . --script res://tests/inventory_smoke.gd
godot --path . --script res://tests/inventory_smoke.gd
```

O teste cobre pilhas, coleta parcial, inventário cheio, documentos sem consumo de espaços, duplicação, reparo insuficiente, consumo entre pilhas, reparo único, troca de cena, bloqueio dos controles, leitura e novo jogo. Passou em headless e em janela. A mochila foi inspecionada em uma captura real da renderização. Os pontos de coleta e a janela também foram conferidos por seleção no cenário usando as colisões reais.

Não foi uma sessão manual completa de gameplay. Os testes das etapas anteriores (`domestic_smoke.gd` e `exploration_smoke.gd`) referem-se a modelos antigos de inventário/controle e não são a validação desta etapa. Arte e animação continuam provisórias; não há campanha completa, inimigos ou ciclo temporal.


## Dia, noite e abrigo

Uma nova sessão começa no dia 1, às 14h. Um segundo real avança um minuto do jogo: o entardecer chega em três minutos reais e a noite, em cinco. O relógio usa minutos absolutos no mesmo autoload `InventorySession` que guarda o inventário, evitando contadores de dia concorrentes.

- Amanhecer: 06h–07h; dia: 07h–17h; entardecer: 17h–19h; noite: 19h–06h.
- Mochila, documento, descrição modal, confirmação de descanso, pausa e troca de cena suspendem o relógio. Fechar a leitura mantém a pausa enquanto a mochila está aberta.
- Esc fora de outros painéis abre a pausa; Esc ou Continuar retoma. Durante descanso, a transição continua funcionando sem liberar os controles.
- Avisos das 17h e 19h são únicos por dia. Saltos por descanso ou debug não reproduzem avisos intermediários.
- O relógio e o estado do abrigo aparecem acima do cenário, sem receber o escurecimento da iluminação.
- A casa vizinha recebe luz interior, mas não conta como abrigo. O gerador é tratado como funcional; não há combustível.

### Preparar e descansar

Explore, recolha tábuas, retorne e repare a janela designada ao lado do fogão. Feche a porta principal com E estando fora do vão. A janela decorativa perto da cama não é requisito.

Depois das 19h, aproxime-se da cama pela esquerda e pressione E. A confirmação mostra os requisitos pendentes quando faltam condições. É preciso estar dentro do abrigo, com a porta completamente fechada e a janela obrigatória reparada. Confirmar revalida tudo; cancelar não avança o horário.

O descanso usa uma transição breve e leva à próxima ocorrência das 06h. Às 22h do dia 1, desperta no dia 2; às 02h do dia 2, desperta ainda no dia 2. Neville reaparece em `(780, 430)`, ao lado da cama. Inventário, documentos, coleta, barricada, porta e disposição são preservados. Dormir não cura, não reabastece e não inicia um novo jogo. Também é possível simplesmente esperar o amanhecer.

“Abrigo preparado” significa apenas que os requisitos domésticos foram atendidos. Não há inimigos, ataques, dano noturno ou invulnerabilidade implementados. As portas continuam utilizáveis à noite.

### Debug e ajustes

Com a janela do jogo em foco, somente em builds de debug:

| Tecla | Efeito |
| --- | --- |
| F6 | Alternar velocidade do relógio entre 1× e 30× |
| F7 | Saltar para 16:59 |
| F8 | Saltar para 18:59 |
| F9 | Saltar para 23:59 |
| F10 | Saltar para 05:59 |

Se o horário solicitado já passou, o salto aponta para o dia seguinte. As teclas não atuam com um modal aberto e não aparecem na interface normal.

Ajuste `initial_hour`, `game_minutes_per_second`, `dawn_hour`, `day_hour`, `dusk_hour` e `night_hour` em `scripts/inventory_session.gd`. Mantenha a ordem dos horários. Os parâmetros são exportados para inspeção remota durante testes. As cores `day_color`, `dusk_color` e `night_color`, os limites físicos do abrigo e o ponto de despertar são exportados no nó `DayCycle` de `neighborhood.tscn`.

`day_cycle.gd` aplica a cor a um único CanvasModulate existente e acrescenta luz ambiente local para as duas casas. Cores são interpoladas pelo horário, com a mesma cor antes/depois da meia-noite. As luzes locais e a lanterna permanecem independentes. O HUD atualiza o horário apenas quando muda o minuto; a cor é interpolada continuamente.

O autoload oferece sinais `phase_changed`, `night_started`, `dawn_started`, `shelter_changed`, `rest_started` e `rest_finished`. Eventos de tempo carregam a origem `normal`, `rest`, `debug` ou `new_game` conforme aplicável. `advance_minutes()` é a entrada central; o salto de descanso não simula milhares de ticks. `block_clock()` mantém bloqueios por motivo. A UI existente compartilha o motivo `modal` durante toda a cadeia inventário → leitura → inventário.

As portas usam `persistent_id` (`shelter_main` e `neighbor_main`). Uma porta em movimento durante a retirada da cena é conservada aberta, sem restaurar uma colisão sobre o jogador.

### Validação do ciclo

```sh
godot --headless --path . --script res://tests/day_cycle_smoke.gd
godot --path . --script res://tests/day_cycle_smoke.gd
```

Passaram os testes de cálculo temporal, meia-noite, descanso às 22h/02h, avisos únicos, pausa da mochila/leitura e do jogo, condições de abrigo, cancelamento, confirmação repetida, ponto de despertar livre, persistência e amanhecer natural. A regressão de inventário também passou. Foram inspecionadas capturas reais da renderização noturna do abrigo e da rua; a janela foi controlada por automação, não por uma sessão manual completa. Confira o ciclo jogando, especialmente a legibilidade noturna no seu monitor.

A persistência continua restrita à sessão. Para novo jogo, `new_game()` também restaura dia 1 às 14h e os estados iniciais das portas; recarregue o cenário em seguida.

## Ameaças e combate básico

O porrete começa equipado e não usa espaço da mochila. Clique esquerdo inicia um golpe; manter pressionado não repete golpes. A direção fica fixada no começo, mesmo que Neville continue olhando para o mouse. Durante o golpe, o deslocamento cai para 45% da velocidade normal. O arco mostrado corresponde à região de acerto. Paredes e portas fechadas bloqueiam visão e dano.

À noite surgem no máximo duas ameaças, em pontos externos definidos no nó `CombatWorld`. Os pontos são testados contra colisões, distância do jogador, câmera e outros inimigos. Se não houver um ponto válido, o surgimento espera. Não há ondas, reposição durante a mesma noite, loot ou experiência. Cada noite possui um par de IDs diferente.

Para testar: abra a cena principal com F5, dê foco à janela do jogo e use F8 para chegar às 18:59. Espere o aviso de noite, saia para a rua e siga na direção das extremidades. Também existe um ponto no pátio externo entre as casas. Mova-se ao redor do carro para quebrar a visão; correr de frente é mais rápido que recuar. A ameaça prepara o golpe por 0,65 s, permitindo sair do alcance antes do acerto.

### Valores e arquivos

| Parâmetro | Valor inicial | Onde editar |
| --- | --- | --- |
| Vida de Neville | 100 | `inventory_session.gd`, `player_max_health` |
| Dano do porrete | 25 | `player.tscn/Combat`, `player_combat.gd` |
| Alcance / meio arco | 66 px / 0,8 rad | `Player/Combat` |
| Preparação / ativo / recuperação do porrete | 0,16 / 0,13 / 0,32 s | `Player/Combat` |
| Invulnerabilidade após dano | 0,7 s | `Player/Combat` |
| Vida da ameaça | 60 | `night_enemy.tscn`, `night_enemy.gd` |
| Dano / velocidade | 20 / 122 px/s | Cena da ameaça |
| Detecção / alcance de ataque | 330 / 43 px | Cena da ameaça |
| Preparação / recuperação | 0,65 / 0,85 s | Cena da ameaça |
| Busca após perder visão | 3 s | Cena da ameaça |
| Limite de inimigos e pontos | 2 / três candidatos | `neighborhood.tscn/CombatWorld` |

`night_enemy.gd` controla ocioso, perseguição, preparação, acerto, recuperação, impacto, retirada e morte. `player_combat.gd` é o único caminho de dano do jogador; `take_damage()` da ameaça é o único caminho de dano dela. O controle de surgimento, navegação, persistência e derrota fica em `combat_world.gd`.

A navegação usa AStarGrid2D com células de 32 px, construídas consultando as colisões reais e a folga do corpo. Portas atualizam apenas células próximas quando mudam de estado. O caminho é recalculado no máximo a cada 0,45 s por inimigo; o destino é a última posição vista. Um caminho impossível retorna vazio, sem empurrar o inimigo diretamente contra a parede.

### Pausa, abrigo e estado da sessão

Mochila, leitura, pausa e descanso congelam IA, ataques, dano e invulnerabilidade junto com o relógio. A mochila não abre durante um golpe. Ações de interface não iniciam ataques. Portas verificam também os corpos inimigos antes de fechar, evitando criar colisão sobre eles.

O abrigo não concede imunidade por área. Uma porta aberta permite entrada física; uma fechada bloqueia passagem e ataques. Descansar exige os requisitos domésticos anteriores e ausência de inimigo vivo dentro do abrigo ou golpe válido contra Neville. Um inimigo do lado de fora, bloqueado pelas paredes, não impede descanso. Dormir não recupera vida.

No amanhecer natural, ataques pendentes são cancelados e as ameaças voltam ao ponto de origem. Se a retirada não se resolver em dez segundos, desaparecem com uma transição breve. No salto por descanso, a retirada é resolvida durante a transição, sem simular horas de combate. Essa é uma regra deste inimigo hostil do protótipo, não uma regra narrativa para todos os infectados.

Vida, posições, mortes e grupos são guardados no autoload existente, sem referências persistentes a nós. Ao recarregar a cena, inimigos vivos retomam na posição registrada, mas reiniciam o comportamento em estado ocioso, cancelando ataques pendentes. Se a posição estiver ocupada pelo jogador, a restauração aguarda espaço. A memória de perseguição não é preservada entre cenas. Mortos não retornam na mesma noite.

Ao morrer, Neville para e aparece apenas a opção **Reiniciar partida**, que limpa horário, vida, inventário, coleta, reparos, portas e ameaças. Não há checkpoint ou salvamento em disco.

### Testes de combate

```sh
godot --headless --path . --script res://tests/combat_smoke.gd
godot --path . --script res://tests/combat_playthrough.gd
```

Os testes verificam detecção, bloqueios físicos, caminhos livres ao redor do carro, golpe único, direção fixada, alvo atrás/atrás de parede, invulnerabilidade, pausa, mochila durante golpe, fuga do alcance, morte, persistência, limite do grupo, retirada, derrota e reinício. O percurso automatizado em janela faz a perseguição contornar um carro, quebra a visão, derrota uma ameaça e descansa com outra bloqueada fora. As regressões de inventário e ciclo também são executadas.

A execução em janela usa entradas e posicionamentos controlados pelo teste, não uma sessão manual de gameplay. A captura foi inspecionada para leitura da silhueta, barra de vida e combate noturno. Ainda é necessário avaliar manualmente dificuldade, sensação dos golpes e aproximação de cantos estreitos. O visual da ameaça reutiliza o torso provisório, com casaco rasgado e braços alongados; não representa Ruth ou Cortman. Não foram adicionados ataques a barricadas, armas de fogo, stamina ou combos.

### Missões, investigação e eventos narrativos

Os seis capítulos estão conectados ao cenário principal: abrigo → exploração → pesquisa → encontro diurno com Ruth → três noites de convivência → exame, carta e desfecho. Os objetivos aparecem no HUD; E inicia interações, botões/Enter conduzem diálogos e I permite reler descobertas. A bancada tem seleção e confirmação próprias. O final oferece nova partida e interrompe combate/relógio.

Veja [CAMPAIGN.md](CAMPAIGN.md) para o percurso completo, IDs, condições, escolhas, adaptações e comandos de teste. O progresso persiste apenas na sessão. As observações de etapas antigas acima sobre ausência de campanha descrevem o estado histórico daquela entrega.

### Interface, áudio e checkpoints

F5 agora abre o menu inicial. Continuar retoma um checkpoint persistente; Nova partida pede confirmação quando houver progresso. Esc respeita documento → mochila → pausa e permite pausar uma conversa sem perder sua posição. Configurações incluem volumes, tela cheia e redução de flashes de dano. Efeitos e ambientes originais estão integrados.

O jogo salva automaticamente em pontos estáveis após início, descanso e marcos narrativos. Derrota oferece retomada completa; o final conserva o último checkpoint anterior. Preferências ficam separadas do progresso. Veja [CHECKPOINTS.md](CHECKPOINTS.md) para política, localização dos arquivos, testes isolados e limitações. As notas anteriores sobre persistência somente na sessão descrevem a entrega anterior.

### Revisão narrativa da campanha

Ruth tem rotina, aproximação física e conversas contextuais; investigação usa etiqueta/comparação/registro, e o desfecho tem etapas retomáveis. A folha sobre a mesa permite organizar a casa até o próximo horário quando tarefas e segurança permitirem, preservando o relógio normal. Checkpoints v1 são migrados para v2. Percurso, pistas, estimativas e limites de validação estão em [CAMPAIGN.md](CAMPAIGN.md) e [CHECKPOINTS.md](CHECKPOINTS.md).
