# STILL HUMAN — coleta e inventário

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

A caixa de mantimentos da casa vizinha continua funcional: coleta duas porções. O fogão converte um mantimento em uma refeição se houver espaço. A mesa consome refeição e recupera disposição; a cama recupera disposição. Esses recursos já tinham uso implementado e foram mantidos. Não há fome, peso ou descarte. A troca automática de lotes do armário foi retirada; baús e transferências estão fora desta etapa.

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
