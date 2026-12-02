# Revisão da Etapa A

Verificado em 1 de dezembro de 2026, usando Playwright e Brave/Chromium em modo headless.

## Resultado

- Capturas inspecionadas em desktop 1440 × 1000, tablet 768 × 1024 e celular 360 × 800.
- Nenhum erro de execução ou resposta HTTP 4xx/5xx durante o carregamento dessas páginas.
- Nenhuma violação detectada pelo axe-core nas regras WCAG 2 A/AA e WCAG 2.1 AA nas três larguras. Esta verificação automatizada não equivale a uma auditoria completa de acessibilidade.
- Sem rolagem horizontal em 320, 600, 601, 768, 1024, 1280, 1440 e 1920 px.
- Link de pular ao conteúdo e os oito links da página alcançáveis por teclado, com foco visível.
- Âncoras da apresentação funcionam por clique e toque emulado.
- O conteúdo e a navegação funcionam com JavaScript desativado.
- `prefers-reduced-motion: reduce` remove a rolagem suave.
- Não existem elementos de áudio ou vídeo, nem reprodução automática.
- Página e assets verificados por HTTP em `/still-human/`, com uma pasta de teste apontando para `docs/`.
- Fontes carregadas localmente; imagens responsivas selecionadas nos três tamanhos previstos.
- A carga observada no desktop ficou em aproximadamente 232 KB de recursos, além do documento HTML. Sem bibliotecas JavaScript de execução.

## Limites

Não foram feitos testes em dispositivos físicos, Safari, Firefox, leitor de tela ou GitHub Pages publicado. Não houve push, deploy ou mudança nas configurações do GitHub.

O material é uma primeira proposta visual. Arte, composição e texto aguardam avaliação do usuário antes das próximas etapas.
