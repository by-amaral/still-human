# STILL HUMAN — landing page

Site estático em HTML, CSS e JavaScript, sem framework ou etapa de build. Todos os arquivos do site, as artes e as revisões ficam em `site/`; a raiz do repositório fica disponível para o projeto Godot.

## Visualizar

Na raiz do repositório:

```sh
python -m http.server 4173 --directory site
```

Abra http://localhost:4173. Também funciona abrindo `site/index.html` diretamente.

## Experiência atual

A rolagem atravessa quatro cenas: abertura, abrigo, diário e rádio. A luz muda progressivamente com a posição na página. Não há seletor manual de horário, rolagem capturada ou seções presas à tela.

- Abertura limpa: marca e acesso ao abrigo.
- Abrigo: cinco pontos de interesse — mesa de trabalho, cama, estoque, inventário e cozinha com fogão. Abrem informações discretas junto aos objetos e apresentam conceitos de interação, sem afirmar que o jogo já os implementa.
- Diário: seção própria, três páginas sobre a premissa, a campanha por expedições e a autoria. Folha com frente e verso vira em perspectiva ao avançar ou voltar; com redução de movimento, a troca é imediata. Todo o texto também está disponível em uma expansão nativa.
- Rádio: seção própria, três frequências com legendas sobre expedições, conceitos do abrigo e autoria. Seletor por teclado/toque, botões de frequência e botão integrado ao seletor físico da ilustração. Estática e sílabas sintetizadas aleatórias simulam fragmentos distantes de fala, sem palavras inteligíveis ou acontecimentos canônicos. As legendas são informações do projeto, não transcrição literal desse efeito.
- Som: tenta iniciar ao entrar; quando o navegador bloqueia reprodução automática, é retomado na primeira interação. O botão Som permite silenciar. Inclui ambiente discreto e respostas originais de madeira, tecido, metal, papel e sintonia, sintetizadas com Web Audio. As vozes só são agendadas enquanto a seção do rádio está ativa; sair dela cancela os fragmentos. Silenciar suspende o contexto; abas ocultas também suspendem o áudio.
- `prefers-reduced-motion` desativa transições e movimento. Animações de entrada são curtas e finitas.
- Sem JavaScript, a apresentação, as artes, os conceitos, a transcrição do diário, os créditos e os links permanecem disponíveis. Os controles dependentes de JavaScript ficam ocultos.

Não há exportação Godot, versão jogável ou download anunciado.

## Arquivos

- `index.html`, `styles.css`, `experience.js`: página, capítulos e interações.
- `sound.js`: síntese original de ambiente e efeitos; nenhum arquivo sonoro externo.
- `assets/`: imagens WebP, fontes locais e suas licenças, favicon.
- `design/art/`: originais das artes, incluindo a revisão de circulação.
- `design/ART-DIRECTION.md`: origem e prompts de produção.
- `design/review-c/`: revisão visual, prompts e validação atual.
- `design/review-b/`: histórico da segunda proposta.
- `design/review-a/`: histórico da primeira proposta.

## Arte e circulação

A arte atual (`design/art/abrigo-v4.png`) inclui um fogão de quatro bocas ao lado da pia. Contém um vão amplo na parede direita do banheiro, conectado ao ambiente principal, acesso aberto à cozinha e entrada principal desobstruída. As estantes formam um nicho aberto. A imagem é conceitual; escalas, colisões e navegação ainda precisam ser ajustadas e testadas quando o cenário for construído no Godot.

## GitHub Pages — somente quando solicitado

Os caminhos são relativos e compatíveis com `/still-human/`. O GitHub Pages não permite selecionar `/site` diretamente na opção de publicação por branch, que aceita apenas a raiz ou `/docs`. Para manter esta organização, publicar com **GitHub Actions**, enviando os arquivos públicos de `site/` como artefato do Pages.

O futuro fluxo deve copiar apenas `index.html`, `styles.css`, `experience.js`, `sound.js`, `.nojekyll` e `assets/` para uma pasta temporária; enviar essa pasta com `actions/upload-pages-artifact`; e publicar com `actions/deploy-pages`. Os originais e as capturas em `design/` não precisam ir para o artefato. Configurar **Settings → Pages → Source: GitHub Actions** somente após autorização.

Nenhum workflow foi adicionado, nenhuma configuração foi alterada e nenhum push ou deploy foi executado. Endereço esperado após uma futura publicação: https://by-amaral.github.io/still-human/.

Referência: [configuração de publicação do GitHub Pages](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site).

## Créditos

- Projeto: Guilherme Amaral, Sistemas de Informação — UEA.
- Referência literária: *Eu Sou a Lenda*, Richard Matheson. Textos originais, sem reprodução de passagens do livro.
- Arte: geração e edição pela ferramenta integrada `image_gen` da OpenAI, com direção para este projeto; prompts e histórico em `design/ART-DIRECTION.md`.
- Barlow Condensed: Jeremy Tribby; [fonte](https://github.com/google/fonts/tree/main/ofl/barlowcondensed), SIL OFL incluída em `assets/fonts/barlow-OFL.txt`.
- IBM Plex Sans: IBM; [fonte](https://github.com/google/fonts/tree/main/ofl/ibmplexsans), SIL OFL incluída em `assets/fonts/ibm-plex-OFL.txt`.
- Favicon: monograma SVG original.
- Som: síntese procedural original com Web Audio, sem gravações de terceiros. Ruído filtrado, envelopes de volume e ressonâncias curtas; nenhum asset sonoro de Igloo ou de outros jogos foi utilizado.

Referências de experiência solicitadas: [Pear](https://pear.no/) e [Igloo](https://igloo.inc/). Nenhum asset, código ou identidade desses sites ou de outros jogos foi copiado.
