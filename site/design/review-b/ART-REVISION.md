# Revisão da arte e da experiência

Revisão concluída em 2 de dezembro de 2026. Aprovação final da direção visual: pendente do retorno do usuário.

Todo o site foi concentrado em `site/`. A revisão troca a composição editorial por uma cena em tela cheia, tipografia de grande escala, controles de luz e exploração do ambiente. Os textos longos foram reduzidos e os créditos ficam em uma expansão opcional.

## Correção da circulação

- Banheiro: vão aberto na parede direita, com largura visual semelhante à entrada principal, conectado ao piso do ambiente central. A pia foi deslocada para a esquerda.
- Cozinha: passagem para o ambiente central e para o corredor lateral da mesa.
- Armazenamento: estantes em nicho aberto, sem parede frontal fechando o acesso.
- Entrada principal: vão livre até o corredor da mesa.

Esta verificação é visual. Não há personagem, escala métrica, colisões ou navegação Godot para testar. A imagem orienta o cenário; não substitui uma planta técnica ou um teste de movimentação.

## Origem

Edições realizadas com a ferramenta integrada `image_gen`, a partir da arte original do próprio projeto. Originais preservados em `site/design/art/abrigo-circulation-v2.png` e `site/design/art/abrigo-circulation-v3.png`. A versão v3 é usada no site, convertida em WebP de 1536 px e 1000 px.

## Prompt da primeira correção

Use case: precise-object-edit. Edit the provided illustration for the STILL HUMAN game website.
CRITICAL architectural correction: this is a playable shelter floorplan, all rooms must have clear, physically traversable doorways.
Preserve the existing painterly worn illustration style, overhead view, house outer perimeter, furniture identity, palette, table lamp lighting, no text. Maintain 1536 x 1024 composition.
Bathroom is at bottom left. It currently has NO ENTRANCE. Remove a substantial 90-pixel-long section of its RIGHT wall, approximately x640-685 y750-840, creating an unmistakably open human-width doorway from the large main room into the bathroom. Make the opening 1/2 of that wall segment so unmistakable. Show uninterrupted floor through the opening, a visible threshold and wooden door OPEN toward the inside, tucked clear of the opening along the bathroom's bottom wall. No wall, fixtures or furniture may obstruct this path. Keep toilet and sink on left and top walls away from the entry.
Kitchen at top left must also connect to the main room: make a clear open gap in its RIGHT partition around y270-370. The shelves between kitchen and bathroom are a shallow storage alcove, open toward the central room, not an inaccessible sealed room: remove the front/right vertical wall of this shelf alcove.
Main entrance at bottom center: make it a clear open doorway, door leaf tucked aside inside, enough space to walk from the exterior onto the rug, past the table, to kitchen and bathroom. Keep walkway between table and shelving unobstructed.
Improve framing for a premium immersive website: keep house as subject in right two thirds, left third charcoal sparse, same composition.
NO labels or diagram overlays. NO people, monsters, weapons, additional rooms, UI, watermarks. Do not seal any doorway. This edit is primarily about clear, correct circulation.

## Prompt de ampliação do acesso ao banheiro

Precise architectural correction to the supplied overhead painted shelter. Preserve the whole image and all furniture, color, style, lighting, composition and rooms unchanged except the bathroom entrance, bottom-left room.
The bathroom right partition at x630-650 currently leaves an entrance that is too narrow. WIDEN THE OPEN DOORWAY so the clear opening is at least the same width as the main front entrance at bottom center. Remove the bathroom right wall from y710 through y825, leaving a completely open unobstructed 115-pixel-wide passage from the main wooden-floor room to the tiled bathroom. Keep only a short wall stub attached to the top bathroom wall and a short bottom stub. Keep the opened wooden door leaf INSIDE the bathroom and along its bottom wall, out of the passage. Move the sink toward the left if necessary so the entry is clear. Threshold must visibly show continuous floor and enough space for an adult to walk through. No extra walls. No text, no overlays, no people. Everything else must remain identical.
