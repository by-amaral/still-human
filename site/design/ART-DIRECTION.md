# Direção de arte — revisão A

Data: 1 de dezembro de 2026.

Direção aprovada: pintura áspera, vista superior de um abrigo doméstico urbano, materiais desgastados, paleta fria e dessaturada com uma pequena luz quente. A imagem é uma proposta visual para a landing page; não confirma gráficos, cenário ou mecânicas do jogo.

## Origem e arquivos

Geração original feita com a ferramenta integrada `image_gen` da OpenAI, sem imagens de referência anexadas e sem reutilizar assets de outros jogos. Produção dirigida por Codex; revisão artística e aprovação final: Guilherme Amaral.

- Original preservado: `site/design/art/abrigo-source.png`.
- Versões de publicação: `site/assets/images/abrigo-1536.webp`, `abrigo-1200.webp` e `abrigo-768.webp`.
- Conversão e redimensionamento: cwebp, qualidade 83 na maior e 82 nas menores.
- Textos e controles são HTML, não estão embutidos na arte.

A imagem foi inspecionada antes da integração. No celular, o cenário ocupa uma área própria abaixo da chamada. No desktop e tablet, o gradiente de sombra protege o texto à esquerda. Pendentes de avaliação: atmosfera, intensidade da luz quente, composição e tratamento tipográfico.

## Prompt final utilizado

Use case: stylized-concept.
Asset type: original painted environmental key art for STILL HUMAN, a literary survival horror game landing page. A wide landscape composition, 1536x1024 or wider.
Primary request: evocative hand-painted, rough, organic, worn illustration of an occupied survivor's suburban domestic shelter, viewed strictly from above with roof removed, not isometric. A dark desaturated urban house, lived-in isolation, vulnerable refuge. No people or creatures.
Scene: modest rectangular home occupying the RIGHT TWO THIRDS of the picture, with battered wood floor, peeling plaster walls, a kitchen sink and dusty cupboards, a narrow bed and blanket, a worktable with open notebook, a battered small radio, a chair pulled out, modest stored supplies, and a boarded-up window. On far right a sliver of cracked suburban pavement and abandoned neighboring wall, no forest. The left third recedes into dark charcoal shadow with very sparse detail for website typography.
Art direction: confident painterly marks, dry brush, scratched wood, tangible dust, muted olive grey, charcoal, dirty brown. Atmospheric illustrated horror environment, rich material variation and restrained fine detail, not photorealism, not pixel art, not 3D render, not clean vector illustration. Original art and original house layout, never reproduce any existing game asset.
Lighting: cold grey daylight entering through a narrow boarded window, contrasting with one small amber incandescent lamp on the table, casting a localized warm pool on the notebook and surrounding floor. Dense deep shadows, but furniture and room layout clearly readable. Quiet, eerie, intimate. No theatrical orange fog. No excessive vignette obscuring the subject.
Composition: confident graphic composition, house rooms clearly seen from above, crop close enough for the table, bed, radio and barricaded window to be recognizable. Painted irregular dark edges melt into charcoal around the house. Entire right-hand room should remain usable as a mobile crop. Keep the warm worktable around 65 percent horizontal, 50 percent vertical.
Text: none. No lettering, labels, logos, watermarks, interface, borders, collage, title, UI, guns or blood. This is illustration for presentation, not a gameplay screenshot.


## Revisão atual

A versão em uso é `site/design/art/abrigo-v4.png`, com acessos revisados e fogão, acompanhada de aproximações do diário e do rádio. Consulte [direção e prompts atuais](review-c/ART-REVISION.md) e [validação](review-c/VALIDATION.md). As propostas anteriores são mantidas apenas como histórico em `review-a/` e `review-b/`.
