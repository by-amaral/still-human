extends RefCounted
# Texto original da adaptação; ações físicas em campaign_staging.gd.
const LINES = {
 "cortman": [
  [
   "Voz de Cortman, na janela",
   "Neville! Você não vai abrir hoje?"
  ],
  [
   "Neville",
   "Ben sempre começa pelo meu nome. Antes ele batia duas vezes e esperava."
  ],
  [
   "Neville",
   "A barra está firme. Vou comer antes que esfrie."
  ]
 ],
 "chair": [
  [
   "Neville",
   "Uma ripa clara. Dois pregos de lado para não abrir a madeira."
  ],
  [
   "Neville",
   "A meia-lua riscada por baixo deve ser uma marca de montagem. Há pó antigo no assento, mas alguém limpou a mesa recentemente."
  ]
 ],
 "photo": [
  [
   "Neville",
   "Kathy não queria ficar parada. Virginia prometeu que a fotografia ia acabar antes da chuva."
  ],
  [
   "Neville",
   "Depois eu prometi que as duas ficariam bem aqui dentro."
  ],
  [
   "Neville",
   "Uso o quarto dela para guardar coisas. Nunca movi a marca de altura na parede. Nem sei o que faria com ela."
  ]
 ],
 "sample_examined": [
  [
   "Neville",
   "A etiqueta diz “M. Vale — posto da escola — vivo — 14h”. No estojo, A. Reis, plantonista, assinou que preparou e guardou a lâmina. Ficou na mesma caixa do bilhete."
  ],
  [
   "Neville",
   "Há uma data e um número de ficha. Posso comparar com a lâmina que trouxe daquele posto antes de fecharem. Não sei quem guardou o estojo nesta casa."
  ]
 ],
 "sample_compared": [
  [
   "Neville",
   "Minha ficha antiga dizia “sem resposta”. A nova registra que a pessoa conversou e voltou para casa."
  ],
  [
   "Neville",
   "O sinal que procuro aparece nas duas preparações. Isso não diz se os dois corpos funcionavam da mesma maneira."
  ],
  [
   "Neville",
   "A ficha de terça chama a casa leste de vazia. O bilhete menciona a chuva de quinta. Preciso conferir o que ficou lá."
  ]
 ],
 "research": [
  [
   "Neville",
   "Observação: sinal semelhante, relatos de estado diferentes."
  ],
  [
   "Neville",
   "Hipótese: a infecção pode persistir sem produzir a mesma condição em todos."
  ],
  [
   "Neville",
   "Dúvida: o que mantém alguém ativo? Preciso de mais que duas lâminas. Vou deixar os números das fichas juntos."
  ]
 ],
 "contact": [
  [
   "Ruth",
   "Pare. Esse porrete... eu já vi a marca que ele deixa."
  ],
  [
   "Neville",
   "Não vim atacar você. Meu nome é Robert Neville."
  ],
  [
   "Ruth",
   "Eu ouvi. Fique aí."
  ],
  [
   "Neville",
   "Você está mancando. Tem um corte no pé?"
  ],
  [
   "Ruth",
   "A sola abriu. Passei a manhã procurando um lugar onde pudesse tirar o sapato sem ficar à vista."
  ]
 ],
 "distance": [
  [
   "Neville",
   "Vou guardar isto. Não precisa chegar perto para falar."
  ],
  [
   "Ruth",
   "E deixe o caminho do lado de fora livre."
  ],
  [
   "Neville",
   "Pode passar por mim."
  ],
  [
   "Ruth",
   "Meu nome é Ruth."
  ]
 ],
 "insist": [
  [
   "Neville",
   "Deixe eu ver o ferimento."
  ],
  [
   "Ruth",
   "Não me cerque! Foi isso que eu pedi."
  ],
  [
   "Neville",
   "Está bem. Eu ouvi. Vou guardar a arma e me afastar."
  ],
  [
   "Ruth",
   "Quero ver você fazer isso primeiro."
  ]
 ],
 "arrival": [
  [
   "Neville",
   "Tenho pano limpo, água e uma cadeira. A casa é logo ali."
  ],
  [
   "Ruth",
   "Não vou entregar minha bolsa. E você fica na minha frente, onde eu possa ver suas mãos."
  ],
  [
   "Neville",
   "Pode ficar com ela. Eu mostro a porta e saio do caminho."
  ],
  [
   "Ruth",
   "Vou cuidar do pé. Só estou aceitando isso por enquanto."
  ]
 ],
 "door": [
  [
   "Ruth",
   "Essa barra abre por dentro?"
  ],
  [
   "Neville",
   "Levanta por esta ponta. Depois empurra a folha."
  ],
  [
   "Ruth",
   "Deixe que eu tente."
  ],
  [
   "Neville",
   "Certo. Eu espero aqui."
  ],
  [
   "Ruth",
   "É diferente quando sei onde pôr a mão."
  ]
 ],
 "night_one": [
  [
   "Neville",
   "Separei um lugar para você. Costumo terminar tudo antes da primeira batida na janela."
  ],
  [
   "Ruth",
   "Quantas coisas são “tudo”?"
  ],
  [
   "Neville",
   "A porta, as janelas, a água. Verificar de novo. Se eu deixo uma coisa fora do lugar, passo a noite escutando."
  ],
  [
   "Ruth",
   "Pode me mostrar o que precisa ficar livre? Não quero pedir licença toda vez que levantar."
  ],
  [
   "Neville",
   "A passagem até a porta. O resto nós acertamos."
  ],
  [
   "Ruth",
   "E minha bolsa fica comigo."
  ],
  [
   "Neville",
   "Não mexi nela."
  ],
  [
   "Ruth",
   "Você olhou quando fui tirar o sapato. Eu vi."
  ],
  [
   "Neville",
   "Tentei entender o que você trouxe. Não aparece muita gente de dia."
  ],
  [
   "Ruth",
   "Isso não torna minhas coisas suas."
  ]
 ],
 "garlic": [
  [
   "Neville",
   "Vou pendurar o alho junto à abertura. Faço isso toda noite."
  ],
  [
   "Ruth",
   "Pode afastar um pouco? Está me dando enjoo."
  ],
  [
   "Neville",
   "Você já reagiu assim antes?"
  ],
  [
   "Ruth",
   "Ao cheiro? Sim. Ao homem esperando uma resposta certa enquanto me olha, também."
  ],
  [
   "Neville",
   "Eu preciso ter cuidado."
  ],
  [
   "Ruth",
   "Eu também. O que acontece se minha resposta não for a que você quer?"
  ],
  [
   "Neville",
   "Não vou tirar uma conclusão só por isso. Posso examinar uma amostra do seu sangue."
  ],
  [
   "Ruth",
   "Hoje não. Você mal me perguntou se o pé melhorou."
  ],
  [
   "Neville",
   "Melhorou?"
  ],
  [
   "Ruth",
   "Um pouco. Obrigada pelo pano."
  ]
 ],
 "night_one_end": [
  [
   "Ruth",
   "Posso ficar esta noite. Amanhã quero poder levantar sem encontrar você entre mim e a porta."
  ],
  [
   "Neville",
   "Não vou trancar você aqui."
  ],
  [
   "Ruth",
   "E não me examine enquanto eu estiver dormindo."
  ],
  [
   "Neville",
   "Só se você permitir."
  ],
  [
   "Ruth",
   "Então deixe essa luz acesa por mais um pouco."
  ]
 ],
 "water": [
  [
   "Neville",
   "O copo fica deste lado. Não precisa atravessar a sala."
  ],
  [
   "Ruth",
   "Obrigada. Eu devolvo quando terminar."
  ]
 ],
 "space": [
  [
   "Neville",
   "Vou afastar minha cadeira. A poltrona fica para você."
  ],
  [
   "Ruth",
   "Assim consigo esticar o pé. É melhor."
  ]
 ],
 "day_exit": [
  [
   "Ruth",
   "Antes de você sair: a porta do fundo daquela casa também está fechada?"
  ],
  [
   "Neville",
   "Você quer ir até lá?"
  ],
  [
   "Ruth",
   "Quero saber por onde voltaria se a rua ficasse bloqueada."
  ],
  [
   "Neville",
   "Há um corredor pelo quintal. Vou mostrar do lado de fora, quando seu pé melhorar."
  ]
 ],
 "day_radio": [
  [
   "Ruth",
   "Esse aparelho só faz o mesmo ruído?"
  ],
  [
   "Neville",
   "A agulha gira no fim do disco. Às vezes deixo assim para não ouvir a casa."
  ],
  [
   "Ruth",
   "Na minha casa havia uma torneira que pingava. Eu reclamava. Depois senti falta de ouvir alguém tentando consertar."
  ]
 ],
 "day_rest": [
  [
   "Ruth",
   "Vou fechar os olhos um pouco. Pode avisar antes de chegar perto?"
  ],
  [
   "Neville",
   "Posso chamar daqui."
  ],
  [
   "Ruth",
   "É isso que eu quero. Não precisa cuidar de mim o tempo inteiro."
  ]
 ],
 "boundary_respected": [
  [
   "Neville",
   "Ruth? Vou passar para pegar minhas anotações."
  ],
  [
   "Ruth",
   "Pode passar. Obrigada por chamar."
  ]
 ],
 "return_notice": [
  [
   "Ruth",
   "Você voltou pelo quintal. Eu estava escutando a porta da rua."
  ],
  [
   "Neville",
   "Encontrou tudo no mesmo lugar?"
  ],
  [
   "Ruth",
   "Mudei o pano. Não olhei sua gaveta."
  ],
  [
   "Neville",
   "Não precisava explicar."
  ],
  [
   "Ruth",
   "Você também não precisa me contar cada passo. Mas ajuda saber que vai voltar."
  ]
 ],
 "revisit": [
  [
   "Neville",
   "A ficha antiga chama esta casa de vazia desde terça-feira. O bilhete fala da chuva de quinta."
  ],
  [
   "Neville",
   "Eu reconheci a marca do reparo na primeira visita. Não tinha confrontado a data."
  ],
  [
   "Neville",
   "A cadeira foi usada depois de eu considerar a casa abandonada. Há duas xícaras lavadas e um pano ainda dobrado no escorredor."
  ],
  [
   "Neville",
   "Alguém voltava aqui. Preciso corrigir “vazia” no registro."
  ]
 ],
 "family_question": [
  [
   "Ruth",
   "A menina da fotografia é sua filha?"
  ],
  [
   "Neville",
   "Kathy. A mulher é Virginia."
  ],
  [
   "Ruth",
   "Quer que eu deixe a moldura onde estava?"
  ],
  [
   "Neville",
   "Quero. Não é por sua causa. Ainda procuro as duas quando entro neste quarto."
  ],
  [
   "Ruth",
   "Vou limpar só ao redor."
  ]
 ],
 "table_set": [
  [
   "Ruth",
   "Pode trazer sua cadeira para este lado? Não quero ficar olhando para a parede."
  ],
  [
   "Neville",
   "Assim?"
  ],
  [
   "Ruth",
   "Sim. Eu já dobrei o pano. Dois lugares cabem sem tirar seus livros."
  ]
 ],
 "night_two": [
  [
   "Neville",
   "Você deixou a xícara virada para o lado errado."
  ],
  [
   "Ruth",
   "Para o meu lado. Sou eu que vou segurar."
  ],
  [
   "Neville",
   "É. Desculpe. Há meses arrumo só um lugar."
  ],
  [
   "Ruth",
   "E sempre põe tanto café? Eu gosto mais fraco."
  ],
  [
   "Neville",
   "Posso acrescentar água."
  ],
  [
   "Ruth",
   "Pode deixar. Amanhã eu preparo."
  ],
  [
   "Neville",
   "Amanhã?"
  ],
  [
   "Ruth",
   "Se você não transformar isso numa promessa."
  ],
  [
   "Neville",
   "Só ouvi a palavra. Gostei de ouvir."
  ]
 ],
 "record_noise": [
  [
   "Ruth",
   "O disco acabou faz tempo. Esse estalo está mais alto que a nossa conversa."
  ],
  [
   "Neville",
   "Achei que você gostaria de um pouco de som."
  ],
  [
   "Ruth",
   "De música, talvez. Mas agora quero ouvir você sem precisar gritar."
  ]
 ],
 "night_two_after": [
  [
   "Ruth",
   "Meu marido desmontava qualquer aparelho que começasse a reclamar. Eu ficava com os parafusos numa xícara."
  ],
  [
   "Neville",
   "Ele conseguia montar de novo?"
  ],
  [
   "Ruth",
   "Quase sempre sobrava um. Dizia que o fabricante tinha exagerado."
  ],
  [
   "Neville",
   "Parece uma desculpa que eu usaria."
  ],
  [
   "Ruth",
   "Você joga fora as coisas quebradas. Ele ficava tentando. Às vezes eu queria que parasse e viesse jantar."
  ],
  [
   "Neville",
   "Quando foi que..."
  ],
  [
   "Ruth",
   "Não hoje. Posso contar uma coisa boa sobre ele sem explicar a última?"
  ],
  [
   "Neville",
   "Pode."
  ],
  [
   "Ruth",
   "Então me passe o livro. Quero apoiar o pé, e não vou usar sua pesquisa como calço."
  ],
  [
   "Neville",
   "Este não faz falta."
  ],
  [
   "Ruth",
   "Sente um pouco. A porta já foi conferida."
  ]
 ],
 "record_read": [
  [
   "Neville",
   "“Casa leste. Dois encontrados em repouso. Nenhuma tentativa de reação.” Fui eu que escrevi."
  ],
  [
   "Neville",
   "Não anotei se respiravam. Anotei a hora de sair."
  ]
 ],
 "night_three": [
  [
   "Ruth",
   "Você deixou este registro aberto. “Nenhuma reação.” O que estava esperando que fizessem?"
  ],
  [
   "Neville",
   "Eles dormiam de dia. Eu precisava voltar antes de escurecer."
  ],
  [
   "Ruth",
   "Você os chamava?"
  ],
  [
   "Neville",
   "Não. Aprendi o que acontecia quando acordavam."
  ],
  [
   "Ruth",
   "Você aprendeu com todos eles?"
  ],
  [
   "Neville",
   "Aprendi tendo que segurar esta porta sozinho. Com alguém do outro lado usando a voz do meu amigo."
  ],
  [
   "Ruth",
   "Eu acredito que você teve medo. Mas essa linha não diz quem estava na cama."
  ],
  [
   "Neville",
   "Eu não podia levar cada um para cá e esperar para descobrir."
  ],
  [
   "Ruth",
   "Não estou pedindo que tivesse feito isso. Estou perguntando como decidiu."
  ],
  [
   "Neville",
   "Pelo que eu sabia. Pelo que parecia igual. Agora as fichas não parecem iguais."
  ],
  [
   "Ruth",
   "E se alguém estivesse tentando chegar em casa?"
  ],
  [
   "Neville",
   "Você está falando de alguém?"
  ],
  [
   "Ruth",
   "Estou tentando saber se você consegue parar antes de ter certeza."
  ]
 ],
 "virginia": [
  [
   "Neville",
   "Quando Virginia voltou, reconheci o jeito dela de ficar junto à porta. Por um segundo achei que todo o resto tinha sido engano."
  ],
  [
   "Ruth",
   "A mulher da fotografia."
  ],
  [
   "Neville",
   "Sim. Eu tinha tirado Kathy dali. Tinha fechado tudo. Achei que ainda podia proteger alguma coisa."
  ],
  [
   "Neville",
   "Não quero olhar para você e repetir aquilo. Também não quero passar o resto da vida esperando."
  ],
  [
   "Ruth",
   "Sente. Você não precisa me responder de pé com essa ferramenta na mão."
  ]
 ],
 "consent": [
  [
   "Neville",
   "Eu vou ajudar, se conseguir. Mas não posso prometer que vou entender o que encontrar."
  ],
  [
   "Ruth",
   "Pode prometer que vai falar comigo antes de agir?"
  ],
  [
   "Neville",
   "Posso."
  ],
  [
   "Ruth",
   "A porta fica destrancada. A ferramenta fica na mesa. Você me mostra suas mãos quando terminar."
  ],
  [
   "Neville",
   "Está bem."
  ],
  [
   "Ruth",
   "Então pode colher a amostra. Eu quero ficar acordada."
  ]
 ],
 "exam_conditions": [
  [
   "Ruth",
   "Daqui eu vejo a porta. Não fique nesse lado."
  ],
  [
   "Neville",
   "Vou olhar a lâmina e dizer o que vi. Só isso."
  ],
  [
   "Ruth",
   "Não esqueça a segunda parte."
  ]
 ],
 "exam": [
  [
   "Neville",
   "É o mesmo sinal."
  ],
  [
   "Ruth",
   "O que isso quer dizer?"
  ],
  [
   "Neville",
   "Preciso conferir a ficha..."
  ],
  [
   "Ruth",
   "Você parou de olhar para mim. Robert."
  ],
  [
   "Neville",
   "Não se mexa."
  ],
  [
   "Ruth",
   "Não fale assim. Deixe o caminho livre."
  ],
  [
   "Neville",
   "Eu só vou pegar—"
  ],
  [
   "Ruth",
   "Você prometeu falar primeiro!"
  ]
 ],
 "wake": [
  [
   "Neville",
   "Ruth?"
  ]
 ],
 "absence": [
  [
   "Neville",
   "O copo ficou aqui. O sapato dela, não."
  ],
  [
   "Neville",
   "Ela abriu a porta por dentro. Eu mostrei como."
  ]
 ],
 "medicine": [
  [
   "Neville",
   "A ficha dizia que ele voltou para casa. Ruth também voltava a conversar, comer, reclamar do som."
  ],
  [
   "Neville",
   "O frasco explica uma possibilidade que eu não procurei: continuar vivendo com a condição."
  ],
  [
   "Neville",
   "Observação: o tratamento e a vida diurna aparecem juntos. Hipótese: o efeito precisa ser mantido. Dúvida: por quanto tempo, e a que custo?"
  ],
  [
   "Neville",
   "Não posso testar nada disso só olhando este frasco. Mas já sei o que a lâmina não me autorizava a decidir."
  ]
 ],
 "departure": [
  [
   "Neville",
   "A bolsa está junto à porta. Cabe uma lembrança sem abrir outra caixa."
  ],
  [
   "Neville",
   "O resto eu preciso deixar."
  ]
 ],
 "hesitation": [
  [
   "Neville",
   "Falta conferir a janela do quarto. Sempre confiro antes de sair."
  ],
  [
   "Neville",
   "Eu sei que não vou dormir aqui. Mesmo assim..."
  ],
  [
   "À tarde",
   "Neville separa o que levar e torna a guardar o que não cabe. A luz muda enquanto ele procura uma última coisa para fazer."
  ],
  [
   "Neville",
   "Virginia dizia que eu demorava mais fechando a casa do que atravessando a cidade."
  ],
  [
   "Ao anoitecer",
   "A bolsa continua junto à porta. Desta vez não é a voz de Cortman que interrompe o silêncio."
  ]
 ],
 "capture": [
  [
   "Voz exterior",
   "Há luz na janela. Esperem o sinal."
  ],
  [
   "Neville",
   "Vocês conseguem me ouvir?"
  ],
  [
   "Outra voz",
   "Não chegue perto da porta!"
  ],
  [
   "Voz exterior",
   "Afastem-se. Ele pode estar armado."
  ],
  [
   "Neville",
   "A bolsa estava pronta."
  ]
 ],
 "ending": [
  [
   "Ruth",
   "Trouxe água. Posso deixar aqui?"
  ],
  [
   "Neville",
   "Pode. Você não precisa perguntar."
  ],
  [
   "Ruth",
   "Mandaram que eu esperasse do outro lado. Insisti."
  ],
  [
   "Neville",
   "São os seus?"
  ],
  [
   "Ruth",
   "São as pessoas com quem vivo. Há quem tenha perdido a família para as suas saídas. Há quem queira mostrar força diante dos outros."
  ],
  [
   "Neville",
   "O que vão fazer comigo?"
  ],
  [
   "Ruth",
   "Decidiram executar você ao amanhecer. Eu pedi que ouvissem o que aprendeu. Não aceitaram."
  ],
  [
   "Neville",
   "Você concordou?"
  ],
  [
   "Ruth",
   "Não. Também não vou conseguir abrir essa porta e levar você pela mão."
  ],
  [
   "Neville",
   "Na minha casa você olhava para a barra desse mesmo jeito."
  ],
  [
   "Ruth",
   "Eu não sabia o que faria se a lâmina desse uma resposta que você não quisesse ouvir."
  ],
  [
   "Neville",
   "Eles recuam quando me aproximo. Eu fazia isso quando ouvia passos lá fora."
  ],
  [
   "Ruth",
   "Robert... eu queria que você tivesse ido."
  ],
  [
   "Neville",
   "Eu queria sair levando a casa comigo. Não consegui escolher onde ela acabava."
  ]
 ],
 "ending_photo": [
  [
   "Ruth",
   "A fotografia ficou seca. Vou guardar sem separar os três."
  ],
  [
   "Neville",
   "Eu não apareço nela."
  ],
  [
   "Ruth",
   "Eu sei quem a tirou."
  ]
 ],
 "ending_book": [
  [
   "Ruth",
   "Trouxe o livro. A página está marcada."
  ],
  [
   "Neville",
   "Kathy sempre pedia que eu recomeçasse dali."
  ],
  [
   "Ruth",
   "Vou conservar a marca."
  ]
 ],
 "ending_close": [
  [
   "Neville",
   "Pode ficar até a luz mudar?"
  ],
  [
   "Ruth",
   "Posso ficar."
  ],
  [
   "Ao amanhecer",
   "Ruth deixa o copo ao alcance dele e permanece sentada. A chave gira. Neville se levanta com as mãos vazias. É levado para a execução; Ruth fica junto à cadeira vazia."
  ]
 ]
}
const DOCUMENTS = {
 "sample": [
  "Lâmina do posto",
  "Etiqueta: M. Vale · posto da escola · vivo · 14h. Data e número de ficha ainda legíveis. Guardada num estojo na casa vizinha, junto ao bilhete doméstico. A. Reis, plantonista, assinou a preparação e o armazenamento; não sei quem trouxe o estojo para cá. Tenho um registro anterior do mesmo posto."
 ],
 "chair_record": [
  "Uma cadeira reparada",
  "Ripa clara, dois pregos pequenos de lado. Uma meia-lua de montagem por baixo. Pó no assento; a mesa foi limpa depois. Não parece uma casa esquecida de uma só vez."
 ],
 "chair_detail": [
  "Depois de considerada vazia",
  "Minha ficha considerava a casa vazia desde terça. O bilhete menciona a chuva de quinta. Duas xícaras lavadas e o pano dobrado sugerem retornos. A nova comparação de datas muda o que eu havia entendido na primeira visita."
 ],
 "research_record": [
  "Comparação de registros",
  "Observação: sinal semelhante em duas lâminas, mas uma ficha registra ausência de resposta e a outra registra conversa e retorno à casa.\nHipótese: a infecção não produz a mesma condição em todas as pessoas.\nDúvida: identificação, conservação das amostras e o que permite a atividade diurna."
 ],
 "ruth_sample": [
  "Amostra de Ruth",
  "Colhida com consentimento. Prometi explicar o resultado antes de agir. Ela pediu a porta livre e a ferramenta longe das minhas mãos."
 ],
 "exam_record": [
  "Resultado do exame",
  "Reconheci o sinal na lâmina de Ruth. Fiquei calado para conferir a ficha. Ela me perguntou duas vezes o que estava acontecendo."
 ],
 "letter": [
  "Carta de Ruth",
  "Robert,\n\nSua respiração estava regular quando saí. Deixei água na mesa. Não toquei na fotografia.\n\nFui mandada para observar você: quando sai, como fecha a casa, o que sabe. Contei as janelas antes de você me dar o pano para o pé. Depois comecei a adiar a volta. Não tenho uma frase que explique isso direito.\n\nMeu marido morreu numa das suas caçadas. Morávamos na casa da cadeira que você encontrou. A meia-lua era a marca dele. Quando vi seu registro sobre os dois corpos, não consegui continuar fingindo que aquela era uma casa qualquer.\n\nSou infectada. Há outros como eu, vivos. Dividimos abrigo, trabalho e remédios. O frasco controla a condição; não a cura. Temos gente cuidando das crianças e gente preparada para buscar você. Eles já sabem onde esta casa fica.\n\nNa bancada, você ficou entre mim e a saída e levou a mão à mesa. Eu ouvi “não se mexa”. Não consegui esperar para descobrir o resto. Sinto muito pelo golpe.\n\nEu quis ficar algumas vezes sem estar cumprindo uma ordem. Guarde isso, se puder. Mas não fique esperando por mim. Leve sua bolsa e saia antes da noite.\n\nRuth"
 ],
 "medication": [
  "Frasco deixado na mesa",
  "O frasco que Ruth deixou junto à carta. Há marcas de doses repetidas no rótulo."
 ],
 "medicine_record": [
  "Uma condição mantida",
  "Observação: há um tratamento repetido, e Ruth conseguia permanecer ativa de dia.\nHipótese: a medicação mantém esse estado sem eliminar a infecção.\nDúvida: duração do efeito, limites e diferenças individuais. Um frasco não responde a isso."
 ],
 "family": [
  "Virginia e Kathy",
  "A fotografia que Neville escolheu levar. Virginia segura a mão de Kathy. Ele estava atrás da câmera."
 ],
 "family_book": [
  "Livro de Kathy",
  "Um livro pequeno, com a página marcada onde Kathy sempre pedia para recomeçar. Neville o separou das caixas do antigo quarto."
 ],
 "hunt_record": [
  "Uma linha sem nomes",
  "“Casa leste. Dois encontrados em repouso. Nenhuma tentativa de reação.” Neville registrou o horário, mas não anotou nomes, respiração ou como havia decidido que eram iguais aos que vinham à noite."
 ]
}
