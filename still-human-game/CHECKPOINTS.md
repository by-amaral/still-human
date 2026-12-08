# Interface, áudio e checkpoints

Abra `project.godot` no Godot 4.7.2 e pressione F5. O projeto inicia em `scenes/main_menu.tscn`, com Continuar, Nova partida, Configurações, Controles, Créditos e Sair. Continuar fica desabilitado sem checkpoint válido; um backup válido é identificado com aviso. A metadata mostra somente número do capítulo e dia. Nova partida pede confirmação se houver progresso e conserva preferências.

## Controles e interfaces

WASD/setas movem; mouse orienta o olhar; botão esquerdo usa o porrete; E interage; I abre a mochila; F alterna a lanterna. Enter/clique avança falas. Tab/setas navegam nos menus e sliders; o foco tem contorno visível. A página de controles consulta o Input Map para movimento, interação e lanterna; os demais comandos correspondem aos handlers existentes.

Esc fecha primeiro o documento, depois a mochila. No mundo abre pausa; na pausa retoma. Durante diálogo obrigatório abre pausa por cima, conservando a fala e o bloqueio narrativo. No descanso abre/fecha apenas o painel já existente, sem interromper seu fade. Pausa oferece Retomar, Configurações, Controles e Voltar ao menu. O retorno informa que alterações posteriores ao checkpoint serão perdidas e solicita confirmação. Não grava para evitar essa confirmação.

`GameFlow` reutiliza a pausa da árvore e a chave `pause` dos bloqueios do relógio. Retomar remove somente essa chave: não libera um diálogo ainda aberto. Há uma proteção breve contra o clique de fechar virar ataque. HUDs anteriores foram preservados e ajustados: vida baixa possui texto, controles completos ficaram no menu, o estado do abrigo aparece dentro dele e avisos usam uma fila limitada a quatro pendentes mais o atual. Orientações curtas de movimento, interação, mochila e ataque são registradas no checkpoint.

## Áudio e preferências

Configurações: volume geral, efeitos, ambiente, tela cheia quando suportada e redução dos flashes de dano existentes. Zero silencia o bus, sem logaritmo de zero. Preferências usam arquivo próprio e não sobrescrevem progresso. Não foi adicionado tremor de câmera.

Passos/porta existentes e oito novos efeitos/ambientes são originais e provisórios. Origem, autoria e licença MIT estão em [assets/CREDITS.md](assets/CREDITS.md); o gerador é `tools/make_audio.py`. Não há dublagem, samples externos ou trilha extraída de jogos. Ambiente interno/externo/noturno tem transições suaves, sem reiniciar a cada minuto. A pausa interrompe ações e reduz ambientes; carregar remove sons de ações antigas. O encerramento para os loops e aguarda uma atualização do mixer antes de sair.

## Política do checkpoint

Há **um slot automático** e um backup anterior. Solicitações ocorrem no início de uma campanha iniciada pelo menu, depois de descansar, ao concluir interações narrativas e antes do desfecho, quando seguro. Uma solicitação aguarda o próximo estado estável: jogador vivo, parado, fora de colisões, sem ataque/dano/invulnerabilidade temporária, porta em movimento, painel, pausa, fade, diálogo ou ameaça próxima/preparando golpe. Só aparece “Checkpoint salvo” após escrita e verificação bem-sucedidas.

O último checkpoint retomável permanece após a conclusão. **Continuar retorna ao ponto anterior ao final**, não à tela terminal. Derrota permite retomar, reiniciar com confirmação ou voltar ao menu; captura narrativa mantém apresentação própria. Retomar restaura a vida exata registrada, sem cura extra, e desfaz alterações posteriores em todo o estado.

A estrutura JSON v2 tem uma lista fechada de cenas/IDs aceitos. Contém cena, posição validada, vida, minutos absolutos, disposição, pilhas/documentos, coletáveis restantes, reparos/portas, campanha/evidências/escolhas/eventos, localização lógica e posição nomeada de Ruth, orientações, lanterna e registros das ameaças noturnas. Não guarda nós, IDs de instâncias ou objetos do motor. O snapshot é uma cópia independente; transformações vetoriais viram pares numéricos. Luz, objetivos apresentados e personagens são reconstruídos.

A carga valida tudo antes de alterar a sessão; pausa a árvore, remove o mundo anterior, restaura dados globais, instancia o mapa e aguarda o registro das colisões. Depois valida a posição (fallback em `780,430`, ponto livre do abrigo, ou `1850,770` no cativeiro), reconcilia mundo/HUD, limpa ataques/bloqueios/avisos e libera entrada. Não chama `new_game` durante uma carga. Ruth é reconstruída uma única vez; recompensas e coletas não são refeitas.

## Arquivos

- `user://checkpoint.json`: progresso atual.
- `user://checkpoint.json.bak`: cópia anterior válida.
- `user://checkpoint.json.tmp` e `.bak.tmp`: arquivos temporários de escrita.
- `user://preferences.cfg`: preferências independentes.

Neste Linux, `user://` corresponde a `/home/amaral/.local/share/godot/app_userdata/still-human-game/`. Nenhum save é escrito em `res://` ou no repositório. Em outros sistemas, Godot resolve a pasta local do usuário.

A gravação escreve/flush no temporário, reabre e valida, prepara o backup e substitui o principal por rename. Plataformas que recusam substituir um destino existente usam o backup confirmado antes da troca. Não se promete sobrevivência a qualquer falha de hardware, mas nunca se substitui o único checkpoint válido por um estado morto/terminal. Ao iniciar nova campanha, o backup também passa a pertencer ao novo início.

Arquivo ausente, JSON corrompido, versão incompatível ou campos inválidos retornam erro legível. Backup válido pode ser carregado com aviso. A leitura não apaga arquivos inválidos nem inicia uma partida nova silenciosamente. O formato v1 é validado antes da migração em memória: pesquisa concluída ganha observação/comparação, segunda noite ganha mesa preparada, terceira noite ganha preparação familiar e registro das caçadas, carta lida ganha ausência. A posição lógica de Ruth é derivada do estado anterior. Nenhuma fala concluída precisa ser repetida; o próximo save estável escreve v2. A leitura não reescreve nem apaga o arquivo v1. Versões desconhecidas continuam sendo recusadas.

## Testar com segurança

Os atalhos Ctrl+Shift+1…6 de capítulos **desativam autosave naquela sessão**. Nova partida ou Continuar pelo menu volta ao fluxo normal. Scripts `--script` usam um caminho isolado e não gravam no slot pessoal; testes de persistência habilitam explicitamente pastas sob `user://tests/`.

Para testar manualmente sem tocar no progresso real:

```sh
godot --path still-human-game -- --checkpoint-test
```

Esse modo debug usa apenas `user://tests/manual/`. Ctrl+Shift+F5 solicita checkpoint no próximo ponto estável. Ctrl+Shift+F12 aplica dano letal **somente no slot de teste**; feche painéis antes. Use Retomar na derrota ou encerre/reabra com o mesmo comando e escolha Continuar. Para testar corrupção manualmente, faça uma cópia de segurança da pasta `tests/manual` e altere somente seu `checkpoint.json`; mantenha `.bak` para conferir recuperação, ou corrompa também a cópia de teste do backup para conferir erro. Não altere o checkpoint principal pessoal.

Testes automatizados (executar write e read em processos separados, nessa ordem):

```sh
godot --headless --path still-human-game --editor --import
godot --headless --path still-human-game --script res://tests/checkpoints_smoke.gd
godot --headless --path still-human-game --script res://tests/checkpoints_smoke.gd -- read
godot --headless --path still-human-game --script res://tests/checkpoints_narrative.gd
godot --headless --path still-human-game --script res://tests/audio_smoke.gd
godot --resolution 1280x720 --path still-human-game --script res://tests/interface_visual.gd
godot --resolution 1280x720 --path still-human-game --script res://tests/interface_visual.gd -- 1080p
```

O caso de persistência coleta seis tábuas, repara a janela, ouve Cortman, descansa, salva com vida 73, modifica mundo/inventário/escolhas, sofre derrota e retoma. O processo `read` confere novamente o mesmo snapshot e preferências após reabertura. Também testa cancelamento de nova partida, prioridade de Esc, pausa sobre fala, relógio/golpe inimigo congelados, cópia independente, corrupção/backup, versões/cenas inválidas e recusa de saves mortos/terminais.

O teste narrativo cobre Ruth, eventos não repetidos, hora/luz, posição obstruída, proteção do debug, reset completo e preservação de preferências/último checkpoint no final. Testes de áudio verificam os eventos de playback, passos bloqueados por parede, impactos válidos, polifonia e interrupção na pausa. Isso **não é uma avaliação auditiva humana**.

Telas de menu, configurações, controles, HUD e pausa foram capturadas e inspecionadas em 1280×720 e 1920×1080 (`/tmp/still-human-*.png`). Importação, testes anteriores de inventário/descanso/combate e percurso narrativo integrado também foram executados. Ainda falta uma sessão manual prolongada e avaliação auditiva de volume/conforto; validação de persistência e substituição de arquivos foi feita neste Linux, sem exportação para outras plataformas.

## Arquivos de implementação

- `game_flow.gd`: menus, pausa, transição de sessão, política e ordem de carga/gravação.
- `checkpoint_store.gd`: schema v2, validação, temporários e backup.
- `shell_ui.gd`: containers, foco e apresentação dos menus.
- `soundscape.gd`: buses, preferências, efeitos e ambientes únicos.
- `inventory_session.gd`: continua sendo a autoridade do estado de gameplay; recebeu apenas as flags de orientação.

Os hooks nos sistemas existentes preservam campanha, combate, inventário e mapa. O site não faz parte desta etapa.

## Revisão narrativa

Cada etapa final é retomável: despertar, ausência, leitura, medicação, bolsa com lembrança, hesitação e captura. A última conversa encerra a campanha, sem gravar o terminal. Durante o cativeiro, o bloqueio narrativo permanente de ameaças é reconstruído e permitido pela política de checkpoint; os demais bloqueios ainda impedem salvar. Movimento de Ruth e da cadeira também precisam terminar antes da gravação.

campaign_persistence.gd testa o percurso alternativo com saves/cargas entre interações, migração v1 e rejeição de IDs/preparação inválidos. campaign_revision.gd cobre a revalidação do salto de tempo e consequências físicas/sonoras. Consulte CAMPAIGN.md para limitações de playtest desta revisão.
