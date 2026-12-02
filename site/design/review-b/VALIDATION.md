# Validação da revisão B

Data: 2 de dezembro de 2026. Navegador: Brave/Chromium headless, controlado por Playwright. Dependências de teste instaladas somente em `/tmp`, fora do projeto.

## Verificações realizadas

- Inspeção das capturas em 1440 × 1000, 768 × 1024 e 360 × 800, nos estados inicial, exploração e noite.
- Correção de uma sobreposição entre a introdução e o título do modo de exploração: a animação de entrada mantinha a introdução visível. A introdução agora desaparece visualmente e é retirada da árvore de acessibilidade durante a exploração.
- Ajuste da posição dos marcadores em relação aos objetos e reforço do fundo escuro sob o texto no celular.
- Nenhuma violação encontrada pelo axe-core nas regras WCAG 2 A/AA e WCAG 2.1 AA nas três larguras, tanto na abertura quanto durante a exploração noturna. Isso não substitui uma auditoria manual completa.
- Nenhuma rolagem horizontal nas larguras 320, 360, 600, 601, 768, 1024, 1280 e 1920 px.
- Teclado: pular experiência, entrar na exploração com Enter, percorrer e ativar os três objetos, sair com Escape e devolver o foco ao botão Explorar.
- Horário: botões Dia e Noite, controle por Home/End, alternância entre horário manual e passagem pelo scroll.
- Texto da janela muda entre dia e noite; registros ficcionais são identificados.
- Movimento: resposta ao ponteiro, luz localizada na exploração noturna, pausa manual e estado inicial reduzido com `prefers-reduced-motion`.
- Toque emulado: abrir exploração, ativar rádio e selecionar Noite; a luz permanece estática.
- Sem JavaScript: apresentação, créditos e links disponíveis, controles interativos ocultos.
- Nenhum elemento de áudio ou vídeo; nenhuma reprodução automática.
- Nenhum erro JavaScript ou resposta HTTP de erro durante a verificação das telas.
- Execução em `/still-human/` verificada com servidor local e pasta de teste apontando para `site/`, incluindo imagens, fontes, CSS, JavaScript e interação com o rádio.
- Transferência observada dos recursos no desktop: aproximadamente 229 KB, além do documento HTML. A imagem maior usa cerca de 130 KB. Nenhuma biblioteca de execução é carregada.
- `node --check site/experience.js` passou.

## Circulação na arte

Inspeção visual da versão v3: acesso do banheiro aberto pela parede direita, entrada principal livre, cozinha conectada ao espaço central e estantes sem parede frontal. A construção de escala, colisões e navegação do personagem continua sendo trabalho futuro no Godot.

## Limites

Não foram executados testes em dispositivos físicos, Safari, Firefox, leitor de tela ou GitHub Pages publicado. Os efeitos são de composição 2D, sem geometria 3D. Não houve push, deploy, criação de workflow ou alteração nas configurações do GitHub.

## Capturas

- `desktop.png`, `tablet.png`, `mobile.png`: página inicial completa.
- `desktop-explore.png`, `tablet-explore.png`, `mobile-explore.png`: exploração durante o dia.
- `desktop-night.png`, `tablet-night.png`, `mobile-night.png`: exploração noturna.
