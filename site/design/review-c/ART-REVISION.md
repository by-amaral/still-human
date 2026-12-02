# Revisão C — sequência do abrigo

Data: 2 de dezembro de 2026.

## Direção

Abertura limpa, abrigo, diário e rádio em seções próprias. A passagem do dia acompanha a rolagem natural. Textos promocionais flutuantes, botão de movimento e controle manual de horário foram removidos conforme solicitado.

O abrigo apresenta cinco conceitos: mesa de trabalho, cama, estoque, inventário e cozinha. Diário e rádio deixaram de ser pontos de interesse do abrigo. Após a revisão do usuário, frases atmosféricas vagas foram substituídas por conteúdo sobre a premissa, a campanha por expedições e a autoria do jogo. Não são registros canônicos do livro ou um histórico de desenvolvimento.

O diário vira uma folha com frente e verso em perspectiva, usando a textura da própria arte. A animação dura 720 ms, sem prender o scroll, e é desativada quando o visitante prefere movimento reduzido. Texto e controles continuam em HTML.

## Artes

Produzidas com a ferramenta integrada `image_gen`, usando a arte original do próprio projeto como referência; nenhum asset externo de jogo ou das referências de websites foi copiado.

- `site/design/art/abrigo-v4.png`: cozinha com fogão de quatro bocas ao lado da pia; preservados os acessos do banheiro e da cozinha.
- `site/design/art/diario.png`: aproximação do caderno e da luminária da mesma mesa, com páginas livres para texto HTML.
- `site/design/art/radio.png`: aproximação noturna do mesmo rádio, com controles HTML e botão sobre o seletor da ilustração.
- Publicação: `site/assets/images/`, versões WebP com 1536 e 1000 px de largura.

O cenário continua conceitual: não há teste de escala, colisão ou navegação de personagem em Godot.

## Som

Autorizado explicitamente pelo usuário como discreto e opcional. Síntese original via Web Audio em `site/sound.js`: ruído filtrado para ambiente, envelopes curtos de papel, madeira, tecido, metal e sintonia. O rádio combina estática com grupos aleatórios de sílabas sintetizadas por formantes, simulando uma voz distante e interrompida. Não há fala inteligível; as legendas apresentam informações reais do projeto. Os fragmentos param ao sair da seção, silenciar ou ocultar a aba. Nenhum áudio é iniciado antes de clicar em Som. O controle permite silenciar a qualquer momento; a preferência não é salva entre visitas.

## Prompts finais

### shelter

Precise-object-edit. Edit this overhead painted domestic shelter. Change ONLY the upper-left kitchen: add a clearly recognizable small worn enamel gas stove with FOUR circular burners and a front oven, next to the existing sink. Replace the counter area with the pot to the LEFT of the sink with this stove; do not place it in a walking passage. No active flames. Keep the kitchen doorway, the main entrance, the broad open bathroom entrance, all other furniture, radio, notebook, bed, storage shelves, backpack, walls, lighting, framing, scale and brushwork IDENTICAL. Preserve the visibly open bathroom right-wall passage; never close it. No text, labels, UI or people. Landscape 1536x1024.

### journal

Use case: stylized-concept, illustration-story. The supplied house image is a reference for this exact room's materials, lamp and notebook. Create a NEW CLOSE-UP from straight overhead of the notebook on that wooden worktable. Same hand-painted worn dry-brush art, NOT photorealism or 3D. Landscape 1536x1024. An open battered cloth-bound notebook is centered, square to camera, no rotation or perspective skew. The left page occupies approximately x22%-49%, y18%-84%; right page x51%-78%, y18%-84%. Both pages EMPTY, warm pale old paper with very subtle stains and fibers, NO writing, NO symbols, NO lines, NO illustrations. Page surfaces must be bright and evenly lit so actual HTML text can be overlaid. Thick dark cloth cover, frayed corners, credible sewn central crease. A brass desk lamp partly visible upper-left casts a warm oval of light across the book. A small pencil lies on the wood at far right, outside the pages. Dark weathered wood around the book fades into charcoal green-black edges, some cool late-afternoon window shadow on the outer table only. Intimate, quiet domestic survival horror, painterly organic texture matching reference. No other book, no printed lettering, no watermark, no people, no UI. The open book is the hero and fills most of the image.

### radio

Use case: stylized-concept. The supplied house image is the exact reference for the old portable brown radio on its worktable and the paint style. Create a NEW CLOSE-UP of that SAME radio at night on the SAME scratched wooden tabletop. Landscape 1536x1024. A slightly elevated close frontal view, clearly illustrated with dry-brush paint, organic worn surfaces, NOT a photo or 3D render. Preserve the identity: compact rectangular brown portable transistor radio, leather handle arching over the top, short telescopic antenna, large circular fabric speaker on LEFT, horizontal analog tuning scale across upper front, one larger round brass/brown tuning knob lower RIGHT and one small knob. The complete radio is centered in the RIGHT TWO THIRDS of the image, approximately x36%-90%, y24%-76%, unobstructed. No text/logos/brandnames; fine unlabeled tuning tick marks are okay. Warm low amber light from an offscreen table lamp to the left touches the radio's worn edges and tuning glass, very subdued cold green-blue night shadows. Left third and outside tabletop fade into deep charcoal so website controls can sit beside the object. Nighttime, quiet isolation. No people, creatures, headphones, digital displays, neon, extra radios, letters, watermarks or UI.

