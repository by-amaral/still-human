# Assets — origem, integração e pendências

## Inventário anterior

O projeto continha o ícone padrão do Godot e formas geométricas usadas no jogador e na cena de teste. Não havia sprites de móveis, materiais de cenário ou sistema de interação. Nenhuma imagem do site foi copiada ou alterada. A referência anexada orientou a composição doméstica; não foi usada como mapa pronto.

## Recursos produzidos

| Arquivos | Conteúdo | Origem |
| --- | --- | --- |
| `sources/household_atlas.png` | 16 objetos: mesa, cadeira, cama, armário, cozinha, bancada com microscópio e notas, vitrola, caixas, gerador, carro, entulho, vegetação seca, cadeira reparada, fotografia, janela com tábuas e microscópio isolado | Geração original com a ferramenta integrada `image_gen` |
| `sources/neville.png` | Neville visto de cima, voltado para a direita, com fundo transparente | Geração original com `image_gen` |
| `sources/material_atlas.png` | Madeira, ladrilho de cozinha, asfalto, calçada, terra e reboco | Geração original com `image_gen` |
| `atlas/*.tres` | Regiões dos sprites, sem alterar os originais | Recursos nativos AtlasTexture do Godot |
| `surfaces/*.png` | Seis recortes de materiais | Extraídos do atlas original pelo Godot |
| `structure/door.svg`, `structure/rug.svg` | Folha de porta e tapete simplificados, editáveis | Desenho vetorial original produzido nesta implementação |

Não foram baixados packs de terceiros. Não foram usados sprites de Darkwood, ZERO Sievert ou outros jogos comerciais. Portanto, não há autores externos ou licenças de packs a atribuir. A licença geral do repositório permanece em [LICENSE](../../LICENSE). Esses arquivos não são um pack externo; sua procedência por geração está registrada explicitamente aqui.

Os prompts usados estão preservados em `sources/prompts.json`. Uma tentativa adicional de limpeza do atlas foi avaliada, mas não adotada; o arquivo integrado é a primeira versão. Os originais de geração têm 1254 × 1254 px. O atlas de objetos tem uma grade 4 × 4; o de materiais, 3 × 2. Os recortes de materiais têm 414 × 623 px.

## Importação

Sprites com alpha, filtragem linear e mipmaps. Os AtlasTexture usam `filter_clip` para não amostrar a célula vizinha. As regiões úteis estão em `sources/regions.json`. O recorte ignora resíduos quase transparentes ao determinar os limites, mas preserva o canal alpha do original. As escalas dos sprites são uniformes, sem deformar sua proporção.

Os pisos usam repetição espelhada para reduzir emendas. Há variações discretas de cor e vegetação sobre as superfícies externas. Os limites e as portas são montados com nós separados, textura e colisão editáveis. Não existe uma imagem única que substitua o cenário.

`tools/prepare_art.gd` permite reconstruir os recortes e os recursos de atlas, caso os arquivos-fonte sejam substituídos. Execute apenas durante a edição; ele sobrescreve os derivados em `atlas/`, `surfaces/` e `sources/regions.json`. Se mudar as proporções dos recortes, confira novamente as escalas e os pivôs das cenas.

## O que continua provisório

Todo o conjunto é arte de produção provisória. A silhueta e a integração foram priorizadas; isto não encerra a direção de arte. As perspectivas dos objetos gerados têm pequenas variações e alguns contornos finos ainda podem exigir retoque. A fotografia é uma imagem fictícia gerada, sem vínculo com pessoas reais. O microscópio isolado está disponível no atlas; o cenário usa a versão que já aparece na bancada.

Para substituir um objeto, mantenha uma vista superior coerente, margem transparente de 8–12%, luz difusa neutra, materiais gastos e cores dessaturadas. Evite sombras longas incorporadas ao sprite. Mantenha a proporção e a posição do ponto de apoio; ajuste a colisão separadamente.

Para Neville, mantenha a frente para **+X**, pivô no centro dos ombros, área visível próxima de **36 × 48 px** no jogo e colisão circular de raio **14 px**. Uma futura spritesheet deve manter o mesmo pivô e tamanho de célula em todos os frames. Não use oito direções pré-renderizadas sem adaptar o controlador que gira o visual.

Para os materiais, prefira tiles periódicos de 256 ou 512 px, sem iluminação direcional e sem manchas únicas muito contrastadas. Portas e corredores devem preservar espaço confortável para a colisão de 28 px. O conjunto de cores pode evoluir, mantendo diferença de valor entre personagem, objetos e chão.

## Revisão de movimento e ambientação

`lived_in_atlas.png`, `neville_parts.png` e `journal_paper.png` foram gerados originalmente com image_gen. Prompts em `sources/revision_prompts.json`; recortes em `sources/revision_regions.json`. Os pés e o torso são animados separadamente. `tools/prepare_revision_art.gd` reconstrói esses recortes. Os sons de passos e porta foram sintetizados com Python padrão, sem amostras de terceiros; fonte editável em `tools/make_audio.py`. O vento é usado pelo Soundscape no ambiente exterior.

## Ameaça e porrete do protótipo

A ameaça reutiliza a região `torso` do atlas original `neville_parts.png`, com silhueta adicional de casaco rasgado e braços alongados feita com Polygon2D. O porrete e o arco de ataque são desenhados por código. São representações provisórias, sem material externo adicional e sem identificação com personagens narrativos.

## Interface, áudio e checkpoints

Todos os efeitos abaixo são sínteses originais do projeto, produzidas nesta implementação com Python padrão (`tools/make_audio.py`), sem gravações, samples, vozes ou músicas de terceiros. Autoria de implementação assistida por Codex para STILL HUMAN / Guilherme Amaral; disponibilização sob a licença MIT do repositório (`LICENSE`). São recursos provisórios, sujeitos a revisão auditiva.

| Arquivo em `assets/audio/` | Uso |
| --- | --- |
| `footstep.wav` | Passos, acionados pelo deslocamento real |
| `door.wav` | Abertura e fechamento da porta |
| `collect.wav` | Coleta de recursos e descobertas |
| `repair.wav` | Reparo confirmado da barricada |
| `swing.wav` | Preparação/golpe do porrete |
| `impact.wav` | Acerto confirmado em ameaça |
| `hurt.wav` | Dano confirmado ao jogador |
| `ui.wav` | Seleção discreta de interface/interação |
| `wind.wav` | Ambiente externo, agora integrado |
| `shelter.wav` | Ambiente interno |
| `night.wav` | Presença noturna abstrata, sem fala |

Os três ambientes têm 8 segundos, PCM mono a 22.050 Hz, loop configurado na importação e envelopes nas extremidades. São mantidos por uma única instância de `Soundscape`, com transições de volume e redução durante painéis/pausa. Há seis vozes espaciais para efeitos, além da voz de interface e das fontes existentes de passos/porta. Os buses são Master, Effects, Ambience e Interface (este último encaminhado a Effects). Não foi adicionada trilha musical nem simulação de oclusão.

## Revisão narrativa

record_noise.wav (agulha no fim do disco), domestic.wav (ruídos domésticos espaçados) e knock.wav (batidas localizadas) são sínteses originais do mesmo tools/make_audio.py, sob a licença MIT do repositório. Nenhuma música comercial foi adicionada. As escolhas abaixar/desligar controlam a fonte do aparelho. Copo, grades e comparação de evidências usam geometria desenhada por código. Textos originais de adaptação; condição e medicação ficcionais, sem finalidade clínica.
