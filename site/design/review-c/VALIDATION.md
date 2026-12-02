# Validação — revisão C

Data: 2 de dezembro de 2026.

## Ambiente

Página servida localmente, sem build, no Brave/Chromium headless por Playwright. Dependências de teste instaladas fora do repositório em `/tmp/still-human-qa`. Não foram adicionadas dependências à landing page.

## Verificações executadas

- Revisão por capturas: desktop 1440 × 1000, tablet 768 × 1024 e celular 360 × 800. Conferência adicional do diário a 320 × 800.
- Nenhum transbordamento horizontal nas larguras 320, 360, 600, 601, 768, 1024, 1280 e 1920 px.
- Nenhum erro JavaScript ou recurso HTTP ausente nos percursos testados.
- axe-core: nenhuma violação automática WCAG 2 A/AA e 2.1 AA nas três configurações principais. Isso não equivale a uma auditoria completa de acessibilidade.
- Navegação direta, link de salto, cinco objetos do abrigo por teclado, estados dos botões e legendas.
- Diário: três páginas, limites anterior/próxima, virada em ambos os sentidos, término ao redimensionar e limpeza da animação concluída. Capturas intermediárias da folha no desktop e no celular.
- Rádio: frequências por botões, teclas Home/End no seletor e botão sobre o dial físico.
- Toque emulado: navegação, inventário, diário e dial do rádio.
- Movimento reduzido: rolagem imediata e troca de página sem animação.
- Sem JavaScript: controles indisponíveis ocultos; conteúdo, transcrição do diário, links e créditos acessíveis.
- Som: nenhum AudioContext antes da ativação explícita, inclusive após interações. Sinal não nulo medido por AnalyserNode após ativar. Silenciar suspende o contexto e impede novos efeitos.
- Rádio sonoro: geração de grupos de osciladores e ruído após ativar, nova sequência ao sintonizar, cancelamento dos fragmentos ao sair da seção e ao silenciar. Observação por mais de seis segundos em cada estado confirmou ausência de novas transmissões.
- Subdiretório `/still-human/`: imagens, fontes, scripts, diário e rádio funcionaram sem erros HTTP. Aproximadamente 538 KB de recursos transferidos no percurso completo em desktop, sem originais de arte.

## Problemas encontrados e corrigidos

- O texto mais informativo da primeira página ultrapassava o papel em 320 px. A composição móvel ganhou uma coluna mais larga e um início mais alto; o texto agora permanece dentro da página.
- A imagem do rádio deixava uma borda retangular perceptível no celular. As extremidades da imagem foram suavizadas sem alterar a área dos controles.
- O diário anteriormente apenas trocava texto com um fade. Agora a folha tem frente e verso, textura da própria arte e rotação em perspectiva.
- Registros e transmissões vagos foram substituídos por informações sobre a premissa, expedições, conceitos do abrigo e autoria. As mecânicas continuam descritas como conceitos em avaliação.

## Limites e pendências de revisão

Não foram testados Safari, Firefox, aparelhos físicos ou leitores de tela. O áudio foi verificado por estado, agendamento e análise de sinal; não houve audição humana neste ambiente. O timbre e o equilíbrio percebido das vozes sintetizadas ficam sujeitos à avaliação do usuário. Não são falas gravadas nem uma narração literal das legendas.

As artes são conceituais e ainda precisam de avaliação visual do usuário. Não houve validação de circulação, escala ou colisões em Godot. Não existe download anunciado. Nenhum push, deploy ou alteração de configuração do GitHub foi realizado.
