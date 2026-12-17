# GDD — Roguelike das Eras

Dec 3, 2026 · @Diego

## Visão geral

Um roguelike de sobrevivência contra hordas no qual o jogador atravessa as eras da humanidade, da Idade da Pedra até a era da tecnologia. Cada era traz um estilo de jogo próprio, e combinar habilidades de eras diferentes cria habilidades únicas.

**Pitch:** Sobreviva às hordas, evolua através das eras e combine o primitivo com o futurista. Imagine uma lança de pedra que dispara laser.

**Pilares do design**

1. **Eras como identidade.** Cada era muda as armas, as habilidades, os inimigos e o visual. O jogador sente que avançou no tempo.
2. **Combinações entre eras.** Juntar habilidades de eras diferentes é o maior motivo para experimentar builds e voltar a jogar.
3. **Morrer faz parte.** Cada run deixa algum progresso, e a próxima chega um pouco mais longe.

| Item | Definição |
| --- | --- |
| Gênero | Roguelike / survivor contra hordas (waves) |
| Plataforma | PC (Steam como alvo provável) |
| Idiomas | Inglês, português (Brasil), espanhol, chinês (simplificado), japonês e coreano. No protótipo, só inglês, mas com a estrutura de tradução pronta desde o início |
| Visão e arte | Isométrica, pixel art |
| Duração da run | Cerca de 20 minutos até o último chefe |
| Referências | Vampire Survivors, Death Must Die, 20 Minutes Till Dawn, Hades, Risk of Rain, Ravenswatch |
| Equipe | Desenvolvedor solo, ritmo livre |
| Objetivo | Jogo que agrade ao próprio autor; publicar e vender como consequência |

## Loop principal

Dentro da run, o jogador luta, coleta XP, escolhe melhorias e combina habilidades enquanto as eras avançam. Ao morrer, leva algum progresso para a próxima tentativa.

```text
Dentro da run:
  Enfrentar waves -> Coletar XP -> Level up (1 de 3) -> Combinar e fundir
        ^                                                     |
        +---- a cada chefe derrotado: escolher o portal ------+
                    da próxima era
  Enfrentar waves --(morreu)--> Morte -> Meta-progressão -> Nova run (escolhe o personagem)
```

O momento mais importante do loop é a fusão entre eras (em destaque), porque é ela que diferencia o jogo de outros survivors. A meta-progressão (moedas, pontos de nível e personagens) fica fora do protótipo.

## Sistema de Eras

Cada era é um capítulo da run, com arsenal, inimigos e visual próprios. As eras não seguem uma ordem fixa: depois de cada chefe, o jogador escolhe a próxima. A lista abaixo é um ponto de partida, e o número final de eras ainda não foi definido.

| Era | Fantasia do jogador | Ideias de arsenal |
| --- | --- | --- |
| Pedra | Sobrevivente primitivo, corpo a corpo | Lança, funda, pedras arremessadas, clava |
| Fogo | Domínio dos elementos | Tochas, áreas em chamas, queimadura contínua |
| Metal | Guerreiro forjado | Espadas, escudos, armaduras, lâminas giratórias |
| Pólvora / armas | Atirador | Mosquetes, canhões, explosivos |
| Tecnologia | Futurista | Lasers, drones, torretas, escudos de energia |

**Como avançar de era:** a run tem 4 etapas de cerca de 5 minutos, valor que pode ser ajustado depois. Cada etapa termina com o chefe da era atual. Ao derrotá-lo, aparecem 3 portais: 2 levam a eras sorteadas e 1 permite continuar na mesma era. Na última etapa, o chefe comum dá lugar a um chefe final especial, próprio da era em que o jogador está. Derrotá-lo vence a run.

- Cada run passa por uma sequência diferente de eras, o que aumenta a variedade.
- A escolha do portal é uma decisão de build: ir para a era que completa uma fusão ou para a que cobre uma fraqueza.

**Regra central:** quando a era muda, as habilidades já conquistadas continuam com o jogador. As novas ofertas de level up passam a vir da era atual, e é isso que torna possível combinar eras.

### Transição de era

A troca de era é o momento mais marcante da run. Regra geral: **quando a calma acaba, a era começa a colapsar.**

**1. Depois do chefe (jogo completo):** quando o chefe morre, os inimigos comuns que restam se desfazem e param de nascer novos. Segue uma **janela de calma de cerca de 15 segundos**, para o jogador recolher o XP e examinar os 3 portais com calma. No núcleo do protótipo não há chefe, então não há essa janela: o portal aparece por tempo, no meio da luta.

**2. Portal aberto:**
- O portal gira com as cores da era de destino (Tecnologia: ciano e magenta) e puxa partículas para dentro, com um som contínuo.
- **Zona de proteção:** o portal distorce o tempo ao redor; inimigos não entram num círculo em volta dele, e quem chega perto é empurrado para fora. O caminho até o portal é sempre possível, e correr para ele também é fugir da horda.
- **Prazo com colapso:** um contador visível de cerca de 60 segundos começa a correr. Enquanto isso, a era colapsa: a horda continua e fica mais intensa, e o chão perto das bordas da tela treme e racha. Quando o contador zera, o portal **puxa a Kaya** e a transição acontece do mesmo jeito. Com 3 portais (jogo completo), ela é puxada para o **mais próximo**.
- O jogador escolhe quando entrar (por exemplo, terminar de subir uma arma antes), mas não consegue adiar para sempre, e a run nunca trava.
- **Indicador de portal fora da tela:** durante todo o prazo, enquanto o portal estiver fora da tela, uma seta na borda aponta para ele, nas cores da era de destino, desenhada em blocos de pixel. Ela pulsa (clareia e avança alguns pixels na direção do portal) cada vez mais rápido conforme o prazo acaba, e some quando o portal entra na tela. Tamanho, margens e ritmo do pulso no grupo "Indicator" de `data/portal.tres`.
- **As regras do portal são as mesmas para todas as eras** (`data/portal.tres`): no jogo completo as eras são sorteadas, então o que muda a dificuldade é a etapa da run, não a era. Só o visual depende da era: a cor das rachaduras da era que colapsa e as cores do portal da era de destino (`data/eras/*.tres`).
- **Valores de teste (protótipo, em `data/portal.tres`):** o portal abre depois de 300 s numa era, num ponto aleatório de uma elipse de 300×165 px em volta da Kaya (começa dentro da tela). Zona de proteção de 218,75 px de raio, desenhada no chão como um círculo tracejado com as cores do portal e um leve tom por dentro. Prazo de 60 s, mostrado no topo da tela ("The era collapses in N"), vermelho nos últimos 10 s. Durante o prazo, os bandos chegam com metade do intervalo; rachaduras aparecem perto das bordas da tela a cada 0,6 s no começo e 0,1 s no fim, cada uma com um tranco de câmera (intensidade 0,75 no começo e 0,9 no fim: no fim, os trancos se somam num tremor contínuo). No fim do prazo, o portal **puxa a Kaya à força de onde ela estiver**, com um fio de energia que a arrasta pelo chão até ele (abaixo). O portal é um anel em pé, maior que a Kaya, com partículas espiralando para dentro.

**3. A transição.** Há duas entradas, com tempos próprios nos dados (`data/portal.tres`, grupos "Flicker" e "Tether"); depois delas, a onda e a chegada são iguais.

- **Entrada voluntária (cerca de 2,5 s no total):** a Kaya encosta no portal por conta própria.
- **Puxão forçado (cerca de 3,5 s no total):** o prazo acabou com a Kaya longe do portal.

| Tempo | O que acontece |
| --- | --- |
| Entrada voluntária (0 a 0,6 s) | O jogo desacelera para cerca de 30% e um som começa a subir. A Kaya fica parada e a silhueta dela **pisca entre as cores das eras**, como um canal de TV trocando, devagar no começo e cada vez mais rápido; a cada troca o corpo pula 1 ou 2 pixels para o lado, como interferência. Só as cores e esse pulo mudam: a imagem nunca estica nem gira. Ela fica invulnerável até o fim da transição |
| Corte (0,6 a 0,7 s) | Corte seco: ela some de um quadro para o outro, com um flash branco, e o portal se fecha. Ela reaparece onde estava, e a onda temporal nasce do portal |
| Puxão forçado (0 a 1,7 s) | Um **fio de energia** sai do anel do portal e se prende no peito da Kaya (0 a 0,15 s). Ela se vira para o portal, finca a lança no chão e resiste (animação de reação `Pull_resist`, em loop), enquanto o fio a **arrasta pelo chão** até o portal, devagar no começo e cada vez mais rápido. Ela pisca entre as cores das eras como na entrada voluntária, e o fio pulsa nas mesmas cores, engrossando e clareando. Desde que o arrasto começa, ela deixa um rastro de cópias da silhueta pelo caminho; nos últimos 0,15 s vem o puxão final, e o portal se fecha quando ela chega. Corte seco com flash, e ela reaparece no portal. **A câmera mostra para onde ela vai**, sem zoom (só desliza, para não deformar a pixel art): quando o fio se prende, ela desliza suavemente até um ponto entre a Kaya e o portal, para os dois aparecerem; se não couberem, vai até onde der, sempre com a Kaya na tela. No puxão final, ela acompanha a Kaya até o portal num movimento rápido, e a onda temporal já nasce com a câmera centrada nele. Velocidades e margem no grupo "Tether" de `data/portal.tres` |
| Onda (1,3 s) | O anel se expande até cobrir a tela. Por onde ele passa, o chão muda de era (terra vira piso metálico com linhas neon). Na frente da onda, poeira de pedra se mistura com faíscas de neon. Os inimigos tocados pela onda se desfazem em partículas, **sem dar XP** (senão o jogador juntaria uma horda antes do portal para ganhar XP de graça) |
| Chegada (0,5 s) | O tempo volta ao normal, aparece o título da era (ex.: "Era da Tecnologia"), a música troca e o HUD ganha a cor de destaque da nova era (no protótipo, a barra de XP: ocre na Pedra, ciano na Tecnologia). Os inimigos fora da tela, que a onda não alcançou, somem. No fim da chegada, a Kaya volta a se mover |

A animação de reação só existe na direção sudeste; quando o portal fica à esquerda, ela é espelhada. Outro personagem sem essa animação fica parado na pose atual enquanto é arrastado.

**4. Calma na chegada:** cerca de **3 a 5 segundos** (protótipo: 4 s) sem inimigos novos, para o jogador perceber o cenário novo, antes de a horda da nova era começar.

Quase tudo é feito por código (anel, troca do chão, partículas, desaceleração, título); o portal pode ganhar um sprite se precisar de um desenho mais elaborado. Os inimigos **evoluírem** para a versão da nova era, em vez de se desfazerem, fica para quando existirem os sprites (ver "Banco de ideias"). Todos os tempos, o prazo, o tamanho da zona de proteção e a intensidade do colapso ficam nos dados, para ajustar jogando (`data/portal.tres`; as fases da transição contam tempo real, então a câmera lenta não as alonga). As partículas da onda vêm de cada era (`wave_particles` em `data/eras/*.tres`): na frente da onda, metade é da era que acaba e metade da que começa; os inimigos desfeitos soltam as partículas da morte deles e as da era nova.

**Variações da entrada testadas e descartadas** (dez/2026), para não repetir o experimento. Os branches `portal/*` ficam no repositório até serem apagados.

- `portal/spaghetti`: a primeira versão. O portal sugava a Kaya como um aspirador de desenho animado, esticando e afinando o corpo até a boca do anel; descartada porque deforma a pixel art.
- `portal/pixel-vortex`: o corpo da Kaya se desmontava em pixels que entravam um a um no portal, numa espiral cada vez mais fechada e rápida.
- `portal/time-tear`: em vez da onda temporal, rachaduras retas (como vidro quebrado) saíam do portal pela tela, já com a cor da era nova dentro, e os pedaços do chão antigo caíam e sumiam, levando os inimigos.
- `portal/cinematic`: o jogo congelava em cinza (só a Kaya e o portal coloridos), ela era sugada para um túnel de luz com as cores das eras e caía do céu onde estava o portal, com poeira, tremida e achatamento.
- `portal/era-flicker-trail`: o piscar entre as cores das eras, mas a cada troca a Kaya saltava um passo na direção do portal, deixando um fantasma nas cores da era anterior.
- `portal/era-flicker-tether-fx`: o fio de energia sem animação de reação: ao ser preso, a Kaya levava um tranco (flash branco e faíscas no peito) e era erguida do chão (a sombra ficava e encolhia) antes do puxão; o escorregar e a poeira foram testados e tirados por quase não aparecerem.
- `portal/era-flicker-tether-anim-fx`: o arrasto com `Pull_resist` escolhido, somado a efeitos: tranco com flash e faíscas, a ponta da lança riscando um sulco no chão (poeira e lascas), a lança arrancada do chão no puxão final e os pés escorregando.

**Modo infinito (depois do MVP).** O modo infinito não tenta ficar equilibrado para sempre. O poder do jogador cresce rápido no começo e depois desacelera. O dos inimigos cresce devagar no começo e depois sem limite. Por um tempo o jogador se sente muito forte, até que as curvas se cruzam e a run termina. O jogo existe para ver o quão longe cada build chega.

1. **Ciclos de eras:** depois do chefe final, a run continua no Ciclo II, III, e assim por diante. Cada ciclo repete as etapas com inimigos mais fortes e um modificador novo.
2. **O jogador continua evoluindo, mas cada vez menos:** quando todas as armas e passivas chegam ao máximo, cada level up passa a dar um bônus pequeno de atributo, com ganho decrescente.
3. **O ponto de cruzamento é ajustável:** um valor de configuração define, mais ou menos, em que minuto uma build boa começa a perder (por exemplo, entre 40 e 60 minutos).
4. **Dificuldade visível:** o ciclo atual e a força dos inimigos aparecem na tela.
5. **Recompensa por distância:** moedas e placar crescem a cada ciclo concluído, e há um recorde pessoal de maior ciclo alcançado.

**Anomalias e instabilidade temporal (modo normal):** antes da run, o jogador pode ativar anomalias, falhas na linha do tempo que deixam a run mais difícil. Cada anomalia vale pontos, e a soma é a instabilidade temporal da run.

- **Exemplos de anomalia:** inimigos com mais vida, menos cura, chefes com ataques extras, um portal a menos após cada chefe, menos espaços de passiva.
- **Recompensa:** quanto maior a instabilidade, maior o multiplicador de moedas.
- **Desbloqueios:** alguns itens só aparecem ao vencer uma run com instabilidade mínima ou com uma anomalia específica ativa, como um personagem liberado ao vencer com instabilidade 5 ou mais.
- **Modo infinito:** as mesmas anomalias podem valer nele, multiplicando as recompensas de cada ciclo.

## Habilidades, melhorias e combinações

A cada level up, o jogador escolhe 1 entre 3 opções sorteadas, quase todas da era atual. As combinações entre eras são o diferencial do jogo e precisam ser fáceis de descobrir.

**Tipos de escolha no level up**

- **Armas / habilidades ativas:** atacam sozinhas, no estilo Vampire Survivors, e sobem de nível. São "ecos do tempo": efeitos que se materializam ao lado do personagem, nunca seguros na mão (exceção: o ataque de assinatura; ver "Arma de assinatura e ataque de assinatura").
- **Passivas:** cada era tem as suas, com características próprias (proposta abaixo).
- **Fusões entre eras:** aparecem quando o jogador tem uma combinação válida no nível exigido.

**Exemplos de fusão (rascunho)**

| Habilidade A | Habilidade B | Fusão |
| --- | --- | --- |
| Lança (Pedra) | Laser (Tecnologia) | Lança de plasma |
| Tocha (Fogo) | Canhão (Pólvora) | Bombardeio incendiário |
| Funda (Pedra) | Drone (Tecnologia) | Drone de pedregulhos |
| Lâminas giratórias (Metal) | Escudo de energia (Tecnologia) | Órbita de lâminas elétricas |

**Receitas de fusão:** visíveis desde o início. Talvez fiquem escondidas no futuro.

**Espaços e níveis:** 4 espaços de arma e 3 de passiva. As armas vão até o nível 6. Todos esses valores podem ser ajustados depois.

**Regras de fusão**

- **Só entre armas de eras diferentes.** A era vale pela origem da arma (a Lança é sempre da Pedra), não pelo caminho do jogador. O caminho entre eras continua livre, incluindo voltar a uma era já visitada.
- **Parceiros:** cada arma tem **um parceiro em cada uma das outras eras**. Com 5 eras de 3 armas, são cerca de 30 fusões no jogo completo. Mais parceiros por arma podem ser liberados no futuro.
- **Requisito:** as duas armas no nível 6; não depende do nível do personagem.
- **Como acontece:** quando o par está pronto, uma **carta de fusão destacada** aparece no level up, como opção extra. A carta **continua disponível até o jogador aceitá-la**: ele pode adiar.
- **Resultado:** a fusão consome as duas armas, cria uma arma nova e libera um espaço.
- **Acompanhamento:** nas cartas de level up, armas que têm parceiro mostram o selo "funde com X". No HUD, quando o jogador tem as duas armas de uma receita, os dois ícones aparecem ligados, com os níveis subindo juntos. O resultado da fusão é visível desde o início.
- **O momento da fusão:** o jogo desacelera por um instante, os dois ícones voam um na direção do outro e se chocam num flash, e o nome da nova arma aparece grande na tela, com um som marcante. A arma fundida já sai com a força normal dela, **sem um primeiro golpe mais forte** (isso faria os golpes seguintes parecerem fracos).
- **A arma fundida evolui:** tem 3 níveis próprios. Mesmo que a força suba pouco, cada nível deixa o efeito visual mais exagerado.
- **Visual:** a arma fundida mistura as duas eras (ex.: lança de pedra com rachaduras de neon).
- **Fusão tripla** (uma arma fundida se fundir de novo com uma terceira era): bem mais difícil; fica para depois (ver "Banco de ideias").
- **Fusão do ataque de assinatura:** quando a habilidade de assinatura do personagem é fundida, ela continua sendo o ataque de assinatura dele, evoluído, com uma animação específica para aquela fusão. O efeito pode sair da arma que ele segura ou de um eco invocado. Ex.: com a Lança de plasma, a Kaya continua estocando com a lança dela, o golpe sai com o feixe de plasma e a lança na mão ganha rachaduras de neon durante o golpe. Outra fusão da Lança poderia ter a Kaya erguendo a lança para invocar um eco dela do céu (ver "Banco de ideias").

**Passivas por era e universais:** as passivas seguem a mesma lógica das armas, e cada era tem características próprias.

| Era | Tema das passivas | Exemplos |
| --- | --- | --- |
| Pedra | Corpo e sobrevivência | Mais vida, regeneração, dano corpo a corpo |
| Fogo | Elementos | Chance de queimar, área de efeito, dano contínuo |
| Metal | Defesa | Armadura, redução de dano, espinhos |
| Pólvora | Poder de fogo | Dano de projéteis, crítico, explosões |
| Tecnologia | Eficiência | Recarga, escudo, alcance de coleta de XP |

Um pequeno grupo de passivas universais (velocidade de movimento, sorte) aparece em qualquer era. Assim, uma build não fica travada quando a era atual não oferece o que o jogador precisa.

## Personagens e meta-progressão

Personagens jogáveis são um pilar do jogo. Cada personagem vem de uma era e define o estilo inicial: arma de partida, atributos e jeito de jogar.

### Arma de assinatura e ataque de assinatura

O que o personagem segura e as habilidades da run são coisas separadas. Se as habilidades aparecessem na mão, cada personagem precisaria de sprites e animações para cada arma do jogo, o que é inviável com dezenas de armas e arte gerada por IA.

- **Arma de assinatura (visual):** cada personagem tem a sua, que faz parte do desenho e nunca muda (a Kaya sempre com a lança).
- **Habilidades (efeito):** são "ecos do tempo", armas de outras eras que se materializam ao lado do personagem por causa da linha do tempo quebrada. Nunca aparecem na mão. Se outro personagem pegar a Lança, uma lança de pedra **conjurada** aparece, estoca e some.
- **Ataque de assinatura:** a habilidade inicial de cada personagem é a da sua arma de assinatura. Ela é **própria daquele personagem**: com ela, o personagem tem uma **animação própria** e participa do ataque (a Kaya estoca com a lança dela). O efeito pode sair da arma que ele segura ou de um eco que ele invoca com a animação. São as únicas animações de ataque de cada personagem; as outras habilidades disparam sozinhas, e o sprite só anda, fica parado, leva dano e morre.
- **Outros personagens** podem pegar a mesma habilidade, mas sem essa dinâmica: para eles, ela é um eco conjurado como qualquer outra.
- **Durante o ataque de assinatura,** o personagem vira para a direção do ataque enquanto a animação toca.
- **Fusão:** o ataque de assinatura **evolui com a fusão**, e a forma da evolução depende da arma com que ele se funde. Continua sendo o ataque de assinatura do personagem, com uma animação específica para aquela fusão (ver "Regras de fusão").
- **A Lança da Kaya:** hoje a estocada é um triângulo desenhado por código, provisório. Quando a animação de estocada chegar, a lança que aparece é a da mão da Kaya, e o triângulo deixa de representar a lança: vira o **rastro do golpe** ao longo da linha da estocada, saindo da ponta da lança dela.

### Kaya, a Caçadora (personagem do protótipo, nome provisório)

| Item | Definição |
| --- | --- |
| Conceito | Jovem caçadora pré-histórica, ágil e de corpo a corpo |
| Visual | Manto de pele sobre os ombros, com borda de pelo creme, faixa verde-musgo cruzando o peito, faixas de couro nos braços e pernas, cabelo preso com tira de couro, pintura facial branca e ocre |
| Silhueta | A lança longa e o cabelo preso devem ser reconhecíveis mesmo em tamanho pequeno |
| Cores | Marrons, ocre e verde-musgo, com a pintura branca como destaque |
| Arma de assinatura | Lança (é a que ela segura; a habilidade inicial Lança é o ataque de assinatura dela, uma estocada com a própria lança) |
| Atributos | Velocidade acima da média, vida média |

### Meta-progressão

O que fica entre uma run e outra:

- **Moedas:** compram upgrades permanentes fora da run.
- **Pontos de nível:** melhoram as passivas do personagem.
- **Personagens:** desbloqueados ao longo do tempo.

**Era inicial:** o jogador escolhe o personagem e a era em que começa. As eras de partida são desbloqueáveis e também fazem parte da meta-progressão. Critério: uma era é desbloqueada quando o jogador entra nela pela primeira vez durante uma run e a conclui.

## Inimigos e waves

Os inimigos acompanham a era: animais e tribos rivais na Pedra, soldados e cavaleiros no Metal, robôs e drones na Tecnologia. As waves ficam mais densas com o tempo, e cada era termina com um pico de dificuldade.

- **Comuns:** muitos, fracos, vêm em enxame e soltam XP.
- **Elites:** mais fortes, com uma mecânica própria (atiram, investem, dão escudo aos outros) e dão recompensa maior.
- **Chefe da era:** encerra a era; o avanço de era é pela derrota do chefe (no núcleo do protótipo, o portal ainda aparece por tempo).
- **Crescimento da dificuldade:** a quantidade e a vida dos inimigos sobem com o tempo. O ritmo vai ser ajustado jogando o protótipo (ver "Controle das hordas").
- **Contato e dano (regra provisória do protótipo):** os inimigos não bloqueiam o jogador; eles param ao encostar e causam dano por contato. Depois de levar um golpe, o jogador fica invulnerável por um instante (0,5 s), então um bando encostado não tira vida a cada quadro. A cada golpe vale o maior dano entre os inimigos encostados.
- **Recuo:** cada golpe empurra o inimigo alguns pixels na direção do golpe, um empurrão curto que some rápido. A força vem da arma (`knockback` em `WeaponData`: Lança 7,5 px, Funda 5 px, Laser 0, porque o feixe queima em vez de empurrar) e é reduzida pela resistência do inimigo (`knockback_resistance` em `EnemyData`, de 0 a 1; o lobo tem 0). Inimigos pesados, como elites e chefes, terão resistência alta.
- **Como nascem:** fora da tela, em bandos pequenos (2 a 4 lobos), com o intervalo entre bandos caindo ao longo da etapa. Os valores ficam nos Resources de onda (`data/waves/`).

### Controle das hordas

- **Teto de inimigos vivos:** um limite de quantos inimigos existem ao mesmo tempo, para proteger o desempenho. Valor inicial entre **500 e 700**, ajustável nos dados, revisto a cada arma nova junto com as medições de desempenho. Até o controle das hordas ser implementado, o teto continua em 300 (`max_alive` em `data/waves/stone_wolves.tres`); o valor novo entra junto, depois de testar o jogo com 300. Inimigos bem mais pesados que o lobo podem ocupar mais de uma vaga.
- **Curva em dente de serra:** a intensidade (inimigos por vez) sobe ao longo da era e cai na troca de era, mas cada era começa **acima** de onde a anterior começou. Se cada era recomeçasse do zero, as eras finais seriam fáceis no início, porque o jogador já está muito mais forte.
- **Depois do teto, a pressão cresce pela qualidade:** quando a quantidade trava no teto, a dificuldade continua subindo com mais vida, mais elites e tipos mais perigosos. A tela não fica mais cheia, fica mais ameaçadora.
- **Espaço pessoal e camadas:** cada inimigo tem um espaço pessoal (raio de multidão, uma elipse 2:1 no chão, maior que o corpo de dano: lobo com 20 px de raio de multidão e 10 de corpo), que os vizinhos não invadem. O corpo continua valendo para dano, contato e armas. Quem tem o caminho até a Kaya ocupado não força passagem: desacelera e contorna pelo lado com menos vizinhos (ou espera, se está cercado dos dois lados), e a multidão forma camadas em volta dela em vez de se comprimir. Os números ficam em `data/crowd.tres` e no `crowd_radius` de cada `EnemyData`.
- **Variedade visual:** cada inimigo sorteia a velocidade da própria animação ao sair do pool (até ±10%, no grupo "Variety" de cada `EnemyData`), para o bando não correr no mesmo passo. **Regra: a paleta dos sprites nunca é alterada por código** (nem brilho, nem tom, nem escala); a variedade vem da animação, da posição e, no futuro, de variantes desenhadas. Variação de brilho e tom foi testada e descartada (dez/2026).
- **Sombra no chão:** cada personagem (inimigos e a Kaya) tem uma pequena sombra no chão, uma elipse 2:1 de pixels escuros em pontilhado, translúcidos (cerca de 40% de opacidade, como a silhueta da Kaya é a exceção à regra de não usar transparência), embaixo de todos os personagens. Marca onde cada corpo pisa no meio da horda. A dos inimigos é proporcional ao raio de multidão (lobo: 16 × 8 px); a da Kaya tem tamanho próprio. Na morte, a sombra acompanha a queda e some com o inimigo. Cor, densidade e escala ficam em `data/vfx/shadow.tres`; o tamanho da sombra da Kaya, em `shadow_radius` do `CharacterData`.
- **Reciclagem:** inimigos que ficaram muito longe, fora da tela (por exemplo, atrás da Kaya quando ela anda numa direção), são reposicionados numa borda da tela à frente dela. Assim o teto é usado onde importa, perto do jogador, e não se gastam vagas com inimigos que não fazem nada.

### Retorno visual do combate

**Princípio:** a intensidade é proporcional à importância do evento. O que acontece centenas de vezes por segundo é sutil; o que é raro e importante é forte. Golpes comuns nunca tremem a tela nem pausam o jogo. Todos os efeitos são em blocos do tamanho do pixel do jogo e funcionam com ~1000 inimigos. Os valores ficam em `data/vfx/combat_feedback.tres` e, para a morte de cada inimigo, em `data/vfx/death_*.tres`.

| Evento | Frequência | Retorno |
| --- | --- | --- |
| Monstro leva dano | Centenas por segundo | Flash branco curto (0,08 s), pequeno "pulo" de escala, recuo (ver Recuo). Números de dano opcionais, com no máximo 30 na tela |
| Monstro comum morre | Dezenas por segundo | Animação de 0,36 s: o sprite tomba para longe do golpe, achata, pisca e estoura em partículas de pixel nas cores dele, com poeira (sem sangue). O corpo deixa de contar na hora (sem dano, sem receber golpes); a gema de XP salta com um quique no início da queda. Com muitas partículas na tela, cada estouro fica menor |
| Elite ou chefe morre (quando existirem) | Raro | Estouro maior, tremida curta e micro-pausa de ~0,05 s (campos do `DeathEffect`) |
| Jogador leva dano | Algumas vezes por minuto | A Kaya pisca em vermelho e, durante a invulnerabilidade, pisca com transparência alternada; tremida pequena; a barra de vida treme e mostra o pedaço perdido sumindo devagar. O inimigo que causou o dano faz uma pequena investida na direção dela |

- **Animação de morte do PixelLab (opcional).** O `EnemyData` aceita uma animação de morte do PixelLab (`death_animation`; hoje nenhum inimigo usa: o lobo novo de 56 ainda não tem animação de morte). Ela toca na direção para onde o inimigo estava olhando, e pode ter só 2 ou 4 direções: o jogo usa a exportada mais próxima. Depois dela vêm o piscar e o estouro. Sem animação, vale a queda desenhada por código, que tomba para longe do golpe.
- **Opções do jogador:** números de dano (ligar/desligar) e intensidade da tremida de tela (desligada, 50%, 100%, 150%), salvos em `user://settings.cfg`. Enquanto não há menu de opções, F7 e F11 trocam esses valores.

## Wiki

O jogo tem uma wiki dentro do jogo, acessível pelo menu. O foco é **explicar as regras** que o jogador precisa saber (como funcionam a mira, a sorte, as fusões, os espaços de itens, a troca de era); o catálogo de armas, passivas, inimigos e fusões é uma das categorias.

- Organizada em categorias: Básico, Combate, Atributos, Itens, Fusão, Eras.
- Os números e as teclas citados vêm dos mesmos dados do jogo: se o balanceamento ou os controles mudam, a wiki acompanha.
- As páginas de itens são montadas a partir do catálogo do jogo (nome, era, efeito por nível e um texto de história opcional), sem um artigo escrito à mão para cada item.
- Cada mecânica nova entra com o seu artigo.

Artigos escritos até agora: Experiência e níveis, Mira, Projéteis e ricochete, Levar dano, Recuo, Armas, passivas e espaços.

## Escopo do MVP (protótipo)

O protótipo responde a uma única pergunta: trocar de era e combinar habilidades de eras diferentes é divertido? Para chegar a essa resposta o quanto antes, ele foca no menor conjunto que exercita esse ciclo: **duas armas de eras diferentes, a fusão delas e a troca de era**. Ele usa só 2 eras, então o portal ainda não oferece escolha. A escolha entre portais entra no vertical slice, com 3 eras ou mais.

**Como avaliar a diversão.** Num survivor, o retorno visual e sonoro faz parte da diversão: a tela cheia de efeitos é a recompensa de ter ficado forte. Por isso o protótipo é avaliado com animações, efeitos visuais (VFX) e sons (SFX), e não com formas sem retorno. O teste responde a duas perguntas:

1. **É gostoso de jogar?** Depende do retorno: animação, efeitos, som, impacto.
2. **Continua interessante?** Depende da mecânica: escolhas no level up, fusão, troca de era.

Sinal de alerta: o jogo é ótimo nos primeiros 5 minutos e fica chato na terceira run. Nesse caso, o problema está na mecânica, não nos efeitos. **Profundidade em vez de quantidade:** poucas coisas completas (animação + VFX + SFX) em vez de muitas coisas com efeitos simples.

**Entra no protótipo**

- [x] 1 personagem jogável, com movimento e ataques automáticos
- [x] XP, level up com escolha de 1 entre 3
- [x] 2 eras: Pedra e Tecnologia (o maior contraste possível)
- [x] Troca de era por portal: o portal aparece depois de um tempo na Pedra (sem chefe por enquanto), com a **onda temporal** (ver "Banco de ideias"): uma onda varre a tela, o chão muda e a era nova fica visualmente diferente (cor do chão, tons dos efeitos). Os inimigos vivos evoluírem para a versão da nova era pode ser simplificado no núcleo (por exemplo, sumirem na onda) enquanto não houver sprites para isso. Inclui o prazo com colapso, a zona de proteção em volta do portal e a calma na chegada (ver "Transição de era")
- [x] Armas: Lança (Pedra) e Laser (Tecnologia); a Funda, já pronta, também fica
- [x] Zenith (Tecnologia, arma de área), no lugar do Pulso EMP, na variação maçarico (ver "Zenith")
- [ ] Ataque de assinatura da Kaya: a Lança sai como uma estocada dela, com a animação do PixelLab (quando chegar), inclusive depois da fusão em Lança de plasma
- [ ] 1 fusão: Lança + Laser = Lança de plasma, seguindo as "Regras de fusão", com o visual misturando as duas eras
- [ ] Efeitos visuais (VFX) caprichados nas armas do núcleo (Lança, Funda, Laser) e na fusão, no padrão do teste de espetáculo da Funda
- [ ] Sons provisórios gerados por IA nas armas, golpes, mortes, dano na Kaya, level up, fusão e troca de era (entram quando os arquivos forem fornecidos; até lá, o código deixa os pontos de disparo prontos)
- [x] Passivas: as já prontas (Pele grossa, Força bruta, Botas) e pelo menos 1 da Tecnologia para o level up dessa era ter o que oferecer
- [x] Inimigos: o Lobo na Pedra e 1 inimigo comum provisório na Tecnologia (forma simples, sem sprite)
- [ ] Controle das hordas: teto de inimigos, curva em dente de serra, pressão pela qualidade depois do teto e reciclagem (ver "Controle das hordas")
- [ ] Morte, tela de resultado e reiniciar
- [ ] Câmera isométrica; Kaya e Lobo com sprites do PixelLab; efeitos feitos com recursos do Godot (partículas, shaders, rastros)

**Depois do núcleo validado** (ainda dentro do protótipo, se o núcleo for divertido): as outras armas e passivas das duas eras (Clava, Drone, Instinto, Escudo de energia, Trevo...), a segunda fusão (Funda + Drone), mais tipos de inimigo e elites, e os chefes de era abrindo o portal.

**Fica de fora por enquanto:** meta-progressão, modo infinito, menus elaborados, som final (os sons provisórios gerados por IA entram), arte final desenhada para as habilidades (no protótipo, os efeitos são feitos no Godot), eras intermediárias, as ideias do "Banco de ideias" (exceto as marcadas para o protótipo), personagens jogáveis diferentes, a tela da wiki (os artigos já são escritos, mas ainda não aparecem no jogo), desbloqueio de artigos por descoberta e busca na wiki.

## Conteúdo do protótipo

A run do protótipo começa na Pedra. Depois de cerca de 5 minutos (ajustável), aparece um portal; ao entrar nele, o jogador vai para a Tecnologia, levando as armas e passivas que já tem, e segue até morrer. O chefe de cada era, e a vitória ao derrotar o último, entram depois do núcleo validado (ver "Escopo do MVP").

As tabelas abaixo descrevem o conteúdo completo planejado para as duas eras. **No núcleo do protótipo entram só** a Lança, a Funda, o Laser, o Zenith, a primeira fusão da Lança (ver "Perguntas em aberto"), as passivas já prontas e 1 passiva da Tecnologia, o Lobo e 1 inimigo provisório da Tecnologia. O resto fica para depois. Cada era terá 3 armas com papéis diferentes (linha, projétil automático, área), para o jogador sentir a troca de estilo.

**Armas** (nível máximo 6; o jogador tem 4 espaços para 6 armas)

| Era | Arma | Como funciona | Ao subir de nível |
| --- | --- | --- | --- |
| Pedra | Lança | Estocada em linha na direção da mira. Com a Kaya, é o ataque de assinatura (ela estoca com a lança que segura); com outros personagens, uma lança conjurada | Mais alcance; passa a perfurar inimigos |
| Pedra | Funda | Arremessa pedras no inimigo mais próximo | Mais pedras por disparo; ricochete |
| Pedra | Clava | Golpe em arco ao redor do jogador, empurra os inimigos | Área maior; empurrão mais forte |
| Tecnologia | Laser | Disparo curto de um feixe em linha reta que atravessa inimigos, saindo de um emissor conjurado | Feixe mais longo e mais grosso |
| Tecnologia | Drone | Orbita o jogador e atira no inimigo mais próximo | Mais drones; cadência maior |
| Tecnologia | Zenith (Zênite) | Um raio cai do céu num inimigo aleatório na tela, depois de um aviso no chão, e causa dano em área | Área maior |

**Mira das armas**

**Só o ataque de assinatura pode ser mirado pelo jogador.** As outras habilidades escolhem o alvo sozinhas, a não ser que a ficha delas (ou uma regra deste documento) diga explicitamente que podem ser miradas.

| Situação | Para onde o ataque de assinatura mira (a Lança, com a Kaya) |
| --- | --- |
| Botão esquerdo do mouse segurado | Na direção do mouse (com o ataque automático ligado ou desligado) |
| Ataque automático ligado (padrão) | No inimigo mais próximo dentro do alcance da arma (ver abaixo); sem inimigo nesse raio, para onde a Kaya está olhando |
| Ataque automático desligado | Para onde a Kaya está olhando (a direção do último movimento) |

**As outras habilidades que atacam numa direção** (Funda, Laser e as próximas) atiram **sempre no inimigo mais próximo** dentro do alcance da arma (ver abaixo); sem inimigo nesse raio, para onde a Kaya está olhando. O mouse e a tecla Q não as afetam. Habilidades com alvo próprio seguem a ficha delas (ex.: o Zenith cai num inimigo aleatório).

A tecla Q liga e desliga o ataque automático **do ataque de assinatura**; o estado aparece no HUD. As armas sempre disparam sozinhas pela recarga: o modo só muda a mira da assinatura. O raio fica em `auto_aim_range`, em `data/characters/kaya.tres` (480 px), e vale para os dois casos.

**Cada arma só escolhe alvos dentro do próprio alcance:** o raio de busca é o menor entre o `auto_aim_range` e o alcance da arma no nível atual. Assim, uma arma nunca mira um inimigo que não consegue alcançar (por exemplo, a Funda não lança uma pedra num inimigo a 480 px se ela só voa 300 px). Sem inimigo nesse raio, vale a regra de sempre: para onde a Kaya está olhando. Vale para o ataque de assinatura no modo automático e para todas as outras armas que atacam numa direção; as que têm alvo próprio (como o Zenith) seguem a ficha delas.

**A direção trava no disparo.** As habilidades (ecos do tempo) pegam o alvo no momento em que disparam e não mudam durante o ataque: um feixe não varre, uma rajada não se curva para seguir o alvo. Só o **ataque de assinatura** (inclusive depois de fundido) pode acompanhar a mira durante o golpe, porque é o próprio personagem que ataca. Uma habilidade só acompanha a mira se a ficha dela disser isso explicitamente.

**Níveis da Lança** (valores iniciais, ajustáveis em `data/weapons/spear.tres`). A estocada sai na direção da mira (ver "Mira das armas") e acerta os inimigos em linha, do mais próximo ao mais distante; "perfuração" é quantos inimigos uma estocada atravessa.

| Nível | Dano | Recarga | Alcance | Perfuração |
| --- | --- | --- | --- | --- |
| 1 | 10 | 1,0 s | 70 px | 1 |
| 2 | 12 | 1,0 s | 80 px | 1 |
| 3 | 12 | 0,9 s | 90 px | 3 |
| 4 | 15 | 0,9 s | 105 px | 3 |
| 5 | 15 | 0,8 s | 120 px | 6 |
| 6 | 20 | 0,8 s | 140 px | todos |

**Níveis da Funda** (valores iniciais, ajustáveis em `data/weapons/sling.tres`). Arremessa pedras no inimigo mais próximo (ver "Mira das armas"); com mais de uma pedra, elas saem num leque de 12° entre si. Cada pedra voa até 300 px (400 px/s), para no primeiro inimigo que tocar e, com ricochete, salta para o inimigo mais próximo a até 150 px do acerto, uma vez por ricochete.

| Nível | Dano | Recarga | Pedras | Ricochetes |
| --- | --- | --- | --- | --- |
| 1 | 8 | 1,2 s | 1 | 0 |
| 2 | 8 | 1,1 s | 2 | 0 |
| 3 | 10 | 1,1 s | 2 | 1 |
| 4 | 10 | 1,0 s | 3 | 1 |
| 5 | 12 | 1,0 s | 3 | 2 |
| 6 | 15 | 0,9 s | 4 | 3 |

**Visual da Funda (teste de espetáculo, só com recursos do Godot).** Paleta da Pedra: cinzas, marrons e ocre, nada neon. Tudo em blocos do tamanho do pixel do jogo. Valores em `data/vfx/sling_stone.tres`.

- **Arremesso:** antes de cada disparo, uma funda **conjurada** (eco do tempo, ver "Arma de assinatura e ataque de assinatura") aparece no ar ao lado da Kaya, do lado do disparo, sem nada ligando a funda a ela: um nó flutuando, a correia se desenrola com um pequeno sopro de poeira, gira por 0,15 s e as pedras saem dela no fim do giro, na direção lida no começo dele (ver "Mira das armas"; a recarga não muda). Depois, a funda vazia se recolhe e some em degraus, com outro sopro. O centro da funda fica a 57,5 px da Kaya, na altura de onde as pedras partem, para não ficar em cima da lança dela.
- **Voo:** pedra irregular girando, num arco leve de altura, com a sombra separada no chão e um rastro curto de poeira.
- **Impacto:** o inimigo pisca em branco e é empurrado um pouco (recuo da Funda, ver "Recuo"); a pedra se estilhaça em 4 a 6 fragmentos, com uma nuvem de poeira.
- **Ricochete:** faísca e um pequeno quique; o rastro esquenta a cada ricochete (cinza → ocre → laranja), e no último acerto a pedra se desfaz.
- **Progressão:** pedras e fragmentos maiores a cada nível; no nível 6, um brilho ocre pulsante, uma rachadura no chão que some com o tempo e uma leve tremida de tela.

**Níveis do Laser** (valores iniciais, ajustáveis em `data/weapons/laser.tres`). Onde a Funda é pesada, de terra e física, o Laser é limpo, preciso e elétrico: ele não empurra, queima. Cada ataque é um **disparo curto**: o emissor aparece (0,15 s), carrega (0,15 s), o feixe fica ligado por 0,4 s e desliga (0,15 s). O alvo (o inimigo mais próximo, ver "Mira das armas") trava no começo da carga. O feixe atravessa todos os inimigos na linha e causa o dano em **4 pulsos**, um a cada 0,1 s (o primeiro quando ele sai). O emissor e o feixe **ficam fixos onde o disparo começou**: a Kaya pode continuar andando, e o ponto de partida não a acompanha. **A pausa (recarga) conta depois que o feixe apaga**, então dois feixes nunca se sobrepõem; a Bateria encurta só essa pausa. **Sem recuo** (`knockback` 0). O dano por disparo é baixo de propósito (12 no nível 1, contra 10 da Lança), porque o Laser atravessa todos os inimigos da linha desde o começo.

| Nível | Dano por pulso (x4) | Pausa (recarga) | Alcance | Espessura |
| --- | --- | --- | --- | --- |
| 1 | 3 | 0,8 s | 150 px | 5 px |
| 2 | 3 | 0,7 s | 175 px | 5 px |
| 3 | 4 | 0,7 s | 200 px | 6,25 px |
| 4 | 4 | 0,6 s | 225 px | 6,25 px |
| 5 | 5 | 0,5 s | 250 px | 7,5 px |
| 6 | 6 | 0,4 s | 600 px (atravessa a tela) | 10 px |

A espessura conta as três camadas (contorno magenta dos dois lados, ciano e centro branco); o centro branco tem pelo menos 1 px em todos os níveis.

**Visual do Laser (só com recursos do Godot).** Paleta da Tecnologia: ciano, magenta e branco, nada de marrom ou ocre. Tudo em blocos do tamanho do pixel do jogo; o feixe é desenhado em fileiras de pixels, nunca uma imagem girada ou esticada. Valores em `data/vfx/laser_beam.tres`.

O feixe é um **raio elétrico**, escolhido em dez/2026 entre três variações (ver "Variações do feixe testadas e descartadas", abaixo).

- **Aparição (0,15 s):** um **emissor conjurado** (eco do tempo) se monta no ar a 42,5 px da Kaya, do lado do disparo, na altura do corpo dos inimigos (15 px), para o feixe passar por dentro deles. É um losango de 11 px (13 px a partir do nível 4), com borda ciano e núcleo magenta bem visível, feito por código. Ele se monta em linhas horizontais, como imagem de TV com interferência (no lugar do sopro de poeira da Funda). Precisa ser bem diferente do Drone, que terá sprite.
- **Carga (0,15 s):** o núcleo do emissor clareia em degraus e uma linha fina e tracejada, ciano, mostra por onde o feixe vai passar. Faz parte da sequência; a pausa da tabela conta só depois.
- **Disparo (0,4 s):** o feixe é um **zigue-zague** entre o emissor e a ponta, com um ponto a cada cerca de 15 px desviando até 4 px para os lados, redesenhado a cada 0,05 s, com as três camadas (contorno magenta, ciano e centro branco). Um clarão curto na boca do emissor quando ele sai. A cada pulso de dano, 2 **galhos** curtos (10 a 20 px) saltam do feixe na direção de inimigos próximos dele e somem em 0,07 s; sem inimigos por perto, saltam para os lados. Os galhos são só visuais: o dano continua só na linha.
- **Desligar (0,15 s):** o último zigue-zague se parte em pedaços que se separam e somem fora de ordem, afinando em degraus (contorno, depois ciano, depois o centro). Ao mesmo tempo, o emissor se desmonta em linhas, do mesmo jeito que apareceu.
- **Acerto:** o inimigo pisca em branco (como em todas as armas) e solta faíscas ciano, magenta e brancas (no máximo 10 inimigos com faíscas por golpe). Nenhum empurrão.
- **Progressão:** o feixe fica mais longo e mais grosso a cada nível, o emissor um pouco maior, o zigue-zague mais aberto (até 5 px a partir do nível 4) e os galhos mais numerosos (3 a partir do nível 3). No **nível 6**, o feixe atravessa a tela, o zigue-zague abre até 8 px, saem 5 galhos por pulso, o emissor ganha um brilho pulsante, e cada disparo vem com um clarão maior e uma leve tremida de tela (como a Funda no nível 6).
- **Sons (pontos de disparo):** zumbido subindo na carga, o som do disparo, um estalo ao desligar e um chiado no acerto, com limite de quantos tocam ao mesmo tempo.

**Variações do feixe testadas e descartadas** (dez/2026), para não repetir o experimento. Todas tinham a mesma sequência, os mesmos números e o mesmo dano total por disparo. Os branches `laser/*` ficam no repositório até serem apagados (`laser/base` tem só a parte comum, com um feixe reto de três camadas).

- `laser/railgun` (estalo): o feixe surgia inteiro de uma vez, com o dobro da espessura, branco com borda ciano, e um golpe único somava o dano dos 4 pulsos; depois virava um rastro que se desfazia em pixels do emissor até a ponta.
- `laser/scanline` (varredura de monitor): o feixe era feito de segmentos que corriam para a ponta alternando o brilho, com chuvisco nas bordas, faixas claras a cada pulso e pulos de 1 px; desligava como uma TV antiga, numa linha branca e depois num ponto.

**Para a Lança de plasma:** ela também dispara um feixe que atravessa a tela, então precisa ir além do Laser no nível 6, senão a fusão parece um passo para trás. Fica para a ficha dela.

**Zenith** (Zênite; antes chamado de Ataque orbital; valores iniciais, ajustáveis em `data/weapons/orbital.tres`, cujo `id` estável continua `orbital`). A arma de área da Tecnologia, no lugar do Pulso EMP. O Laser é preciso (uma linha certeira no inimigo mais próximo); o Orbital é o caos que vem de cima. Tudo feito por código (pelo teste do quadrado, uma elipse e uma coluna de luz bastam).

- **Alvo:** um inimigo **aleatório visível na tela**. O ponto é **onde o inimigo vai estar no fim do aviso** (posição + velocidade × duração do aviso, sem passar do corpo da Kaya, onde ele para), escolhido e travado no começo do aviso; o raio fica **fixo** ali (não segue o inimigo). Sem inimigos na tela, a arma espera. Não usa a mira (ver "Mira das armas").
- **Área:** um círculo no chão, desenhado como elipse 2:1 por causa da câmera isométrica. Acerta todos os inimigos dentro dela.
- **Sem recuo** (`knockback` 0), como o Laser: a Tecnologia queima, não empurra.
- **A pausa (recarga) conta depois que o raio apaga**, como no Laser; a Bateria encurta só a pausa.
- Paleta da Tecnologia: ciano, magenta e branco. Tudo em blocos do tamanho do pixel do jogo, com desaparecimento em degraus.

| Nível | Dano por pulso (x5) | Pausa | Raio da área |
| --- | --- | --- | --- |
| 1 | 4 | 1,4 s | 30 px |
| 2 | 4 | 1,2 s | 35 px |
| 3 | 5 | 1,0 s | 40 px |
| 4 | 5 | 0,8 s | 45 px |
| 5 | 6 | 0,6 s | 52,5 px |
| 6 | 8 | 0,4 s | 70 px |

- **Aviso (0,5 s):** a elipse aparece no chão nas cores da era, com um anel tracejado magenta fechando até o tamanho da área, e uma linha fina de luz acende do alto da tela até o centro.
- **Raio (maçarico):** a analogia para a animação inteira é um **maçarico**. O feixe desce fino e concentrado, com centro branco e bordas ciano, como a chama azul de um maçarico, e fica ligado **2,0 s**, fixo no ponto. Perto do chão, o feixe **engrossa e abre num cone de chama**, com largura e brilho tremulando. No ponto de contato, uma chama curta espirra para os lados e muitas faíscas saem em leque, quicam no chão e se apagam em degraus. É energia, não metal em brasa: só ciano, magenta e branco (as cores das faíscas e da poça ficam em `data/vfx/orbital.tres`). O chão embaixo fica **incandescente**: uma poça que cresce enquanto o feixe está ligado, até a borda magenta chegar à borda da área quando o feixe apaga. Para não chamar mais atenção que a Kaya e os inimigos (nem parecer ataque inimigo), a cor forte fica só na **borda** (linha magenta) e no **centro**, onde o feixe toca (ponto branco com anel ciano); o interior é um **pontilhado de pixels** (dithering: ciano na metade de dentro, magenta na de fora), com o chão aparecendo entre eles, sem transparência suave. Densidade do pontilhado e cores no `data/vfx/orbital.tres`. **Zona de dano:** quem estiver na área toma dano a cada 0,4 s enquanto o feixe está ligado (5 pulsos); quem sai para de tomar. Não é uma queimadura que acompanha o inimigo. Apagar: o feixe corta de cima para baixo, as últimas faíscas caem e a marca, do tamanho da área e desenhada como a poça (borda sólida e interior pontilhado, mais ralo), esfria em degraus em cerca de 1,5 s, sem mancha lisa ou translúcida: o branco some, o ciano encolhe, o magenta escurece duas vezes e a marca some. Nível 6: mais faíscas e uma poça incandescente mais larga.
- **Progressão:** a área cresce a cada nível, e o feixe e o cone ficam mais grossos. No **nível 6**, a área é bem maior, saem o dobro de faíscas, a poça começa mais larga e há uma leve tremida de tela quando o raio bate.
- **Sons (pontos de disparo):** bip de mira no aviso, o impacto, um chiado contínuo enquanto o feixe está ligado e um estalo ao apagar, com limite de quantos tocam ao mesmo tempo.

**Variações do raio testadas e descartadas** (dez/2026), para não repetir o experimento. As duas tinham o mesmo aviso, os mesmos números e o mesmo dano total por disparo (5 pulsos). Os branches `orbital/*` ficam no repositório até serem apagados (`orbital/base` tem só a parte comum, com uma coluna de luz simples).

- `orbital/strike` (raio): uma coluna de luz descia do alto da tela e ficava 1,0 s, com um pulso a cada 0,2 s e pausas 1 s maiores (2,4 s a 1,4 s); ao bater soltava um anel de choque no chão (duplo no nível 6) e pixels subindo; apagando, afinava de cima para baixo e deixava uma marca de queimado que esfriava do ciano ao escuro. Ficou o maçarico, um derretimento contínuo em vez do golpe seco.

**Fusões** (as duas armas no nível 6; a fusão libera um espaço)

| Armas | Fusão | Como funciona |
| --- | --- | --- |
| Lança + Laser | Lança de plasma | Cada estocada dispara um feixe que atravessa a tela |
| Funda + Drone | Drone de pedregulhos | Drones disparam pedras que ricocheteiam entre inimigos |

**Passivas** (3 por era e 2 universais; 5 níveis cada)

| Origem | Passiva | Efeito |
| --- | --- | --- |
| Pedra | Pele grossa | Mais vida máxima |
| Pedra | Instinto | Regeneração de vida |
| Pedra | Força bruta | Mais dano |
| Tecnologia | Bateria | Recarga mais rápida |
| Tecnologia | Escudo de energia | Absorve um golpe a cada poucos segundos |
| Tecnologia | Ímã | Maior alcance de coleta de XP |
| Universal | Botas | Mais velocidade de movimento |
| Universal | Trevo | Mais chance de opções raras no level up |

Valores iniciais das passivas já implementadas (total no nível 1 → 5; ajustáveis em `data/passives/`): Pele grossa +20 → +100 de vida máxima (o ganho também cura); Força bruta +10% → +50% de dano em todas as armas; Botas +8% → +40% de velocidade; Bateria −8% → −40% de recarga em todas as armas (a recarga nunca cai abaixo de 10% da original).

**XP e level up (protótipo)**

- Cada inimigo solta uma gema de XP ao morrer (lobo: 1 XP). Gemas a até 50 px da Kaya voam até ela e são coletadas; as outras ficam no chão.
- **Teto de gemas no chão:** existe um número máximo de gemas soltas no mapa (400, em `gem_limit` de `data/leveling.tres`). Quando um inimigo morre com o teto cheio, a gema dele não é criada: o valor dela é somado à gema mais distante da Kaya, que vira uma gema acumulada (a partir de 5 XP, a gema é desenhada maior e dourada; placeholder até haver sprite). Nenhuma XP é descartada: a soma das gemas no chão é sempre a XP de todos os inimigos mortos e não coletados. Um efeito que puxe toda a XP do mapa (item ou habilidade) traz todas as gemas, inclusive as acumuladas, e o teto mantém esse efeito barato. Explicado no artigo "Experiência e níveis" da wiki.
- XP para o próximo nível: 5 no nível 1, e +6 a cada nível (5, 11, 17, 23...). Valores em `data/leveling.tres`.
- O jogo pausa e oferece 3 opções sorteadas entre: armas e passivas **novas da era atual** (e passivas universais) e **níveis a mais de qualquer item que o jogador já tem**, de qualquer era. Itens no nível máximo e itens novos com os espaços cheios (4 armas, 3 passivas) não aparecem.

**Inimigos**

| Era | Inimigo | Tipo | Comportamento |
| --- | --- | --- | --- |
| Pedra | Lobo | Comum | Rápido e frágil, chega em bando. **Valor de teste:** 30 de vida (3 golpes da Lança no nível 1), para dar para ver as reações de dano antes da morte |
| Pedra | Guerreiro tribal | Comum | Lento e resistente, corpo a corpo |
| Pedra | Arremessador | Comum | Mantém distância e joga pedras |
| Pedra | Mamute | Elite | Investe em linha reta depois de um aviso |
| Tecnologia | Drone kamikaze | Comum | Rápido, explode ao encostar |
| Tecnologia | Robô soldado | Comum | Avança e atira em rajadas curtas |
| Tecnologia | Microbot | Comum | Muito fraco, vem em enxames enormes. **Valor de teste:** 8 de vida (morre com um golpe da Lança no nível 1), 118,75 de velocidade, 3 de dano, bandos de 5 a 9. Até ter sprite, é uma cúpula cinza com olho magenta desenhada por código |
| Tecnologia | Mecha guardião | Elite | Dá escudo aos inimigos próximos |

**Chefes**

| Era | Chefe | Ataques |
| --- | --- | --- |
| Pedra | Mamute ancestral | Investidas, pisão em área, chama matilhas de lobos |
| Tecnologia | Sentinela | Lasers em padrões, chama drones kamikaze, fase com escudo que precisa ser quebrado |

O chefe final especial fica para o vertical slice. No protótipo, a Sentinela faz esse papel.

## Tecnologia e ferramentas

Recomendação: **Godot 4, em 2D, com GDScript.** Para um dev web trabalhando sozinho e com o Claude Code, é o caminho com menos atrito.

| Critério | Godot 4 | Unity |
| --- | --- | --- |
| Custo e licença | Grátis, código aberto (MIT), sem royalties | Grátis até certo faturamento, com termos que já mudaram antes |
| Linguagem | GDScript, parecido com Python e rápido de aprender | C# |
| Trabalho com o Claude Code | Cenas e recursos são arquivos de texto, fáceis de ler e editar | Muita configuração fica no editor, com arquivos menos legíveis |
| Foco em 2D | Muito bom | Bom, mas a engine é pensada primeiro para 3D |
| Sua experiência | Já deu uma olhada | Usou há muitos anos |

**Ponto técnico a observar:** survivors chegam a centenas de inimigos na tela. O protótipo deve testar esse limite cedo (movimento simples, colisão leve, reaproveitar objetos em vez de criar e destruir).

**Outras ferramentas:** Git e GitHub para versionamento; Aseprite ou assets gratuitos (itch.io, Kenney) para a arte provisória; este GDD como referência, levado para o repositório quando o código começar.

## Produção de arte e áudio

Toda a arte e o áudio serão feitos com IA, sem compra de assets nem contratação. O protótipo usa formas simples; em paralelo, um teste de arte valida que a IA produz sprites consistentes antes de investir em conteúdo.

### Guia de estilo

| Item | Definição |
| --- | --- |
| Personagens | Sprites de **80×80 px**, com **proporções adultas** (cerca de 5,5 cabeças de altura), decidido em dez/2026 (ver "Escala e legibilidade"). A Kaya foi gerada de novo em 80×80 (dez/2026); a antiga tinha 64×64, cerca de 3,5 cabeças, proporção de anã. Inimigos e outros personagens em telas proporcionais à altura de cada um, sempre com o mesmo tamanho de pixel. Um teste em 64×64 com proporção adulta falhou: nessa tela, o PixelLab volta para a cabeça grande |
| Câmera | Isométrica com câmera alta, como em Death Must Die, Hades e Path of Exile; no PixelLab, 8 direções, com o ângulo High Top-Down |
| Paleta | Limitada e fixa para o jogo todo; sugestão: Endesga 32 (32 cores) |
| Contorno | Preto em todos os personagens e inimigos (Black outline no PixelLab) |
| Luz | Vindo de cima à esquerda |
| Animações do MVP | Parado (respiração) e andando, em 8 direções; a corrida também foi gerada, para comparar com a caminhada no jogo (não há mecânica de correr). Os ataques são as armas, separadas do sprite, com uma exceção: o ataque de assinatura (para a Kaya, a estocada com a lança), a única animação de ataque do personagem. Quadros e telas de cada animação: ver o `metadata.json` do export e o CLAUDE.md |

### Escala e legibilidade

Decidido em dez/2026, depois de testar no jogo: com a Kaya em 64×64 numa base de 640×360, os personagens ocupavam ~17% da altura da tela e pareciam grandes demais (e anões). A regra que manda no tamanho é **quanto da altura da tela cada coisa ocupa**, que depende da altura do sprite e da altura da resolução base juntas (o monitor só muda a escala, que amplia tudo junto).

- **Resolução base: 960×540**, com escala inteira e aspecto `expand`. Em 1080p é exatamente 2x e em 4K, 4x; em 1440p fica em 2x mostrando um pouco mais de mundo (1280×720). Mostra 2,25 vezes mais área de mundo que a base antiga.
- **Personagens humanos: tela de 80×80**, com a figura ocupando ~75 px de altura, ou seja, **~14% da altura da tela**. O tamanho pode subir no futuro, mas a decisão atual é 80.
- **Mesmo tamanho de pixel para tudo:** nenhum sprite é ampliado ou reduzido no Godot (nada de escala 0,75x ou 1,5x para acertar tamanho). Cada personagem ou inimigo é gerado numa tela proporcional à sua altura real, porque o PixelLab desenha a figura ocupando a tela inteira.
- **O tamanho diz o perigo:** na horda, o jogador lê a ameaça pelo tamanho.

| Papel | Exemplos | Tela do sprite | Em relação à Kaya |
| --- | --- | --- | --- |
| Enxame | Microbot | 32 a 40 | ~1/4 da altura |
| Comum pequeno | Lobo, drone kamikaze | 56 a 64 | até o quadril |
| Comum humano | Guerreiro tribal, robô soldado | 80 | mesma altura |
| Personagem baixo | Anão, goblin | 56 a 64 | 2/3 a 3/4 |
| Elite | Mamute, mecha guardião | 112 a 128 | ~1,5x |
| Chefe | Mamute ancestral, Sentinela | 160 a 256 | 2x ou mais |

- **Personagem baixo com proporção adulta** (não anão): gerar em 80, pedindo na descrição que a figura ocupe menos altura da tela, porque em telas pequenas o PixelLab desenha cabeça grande.
- **O tamanho acompanha o jogo:** área de colisão proporcional ao tamanho; inimigos maiores com mais resistência ao recuo; inimigos bem maiores que o lobo ocupam mais de uma vaga no teto (ver "Controle das hordas").
- **Leitura:** contorno preto em tudo, silhueta reconhecível só pela forma e contraste com o chão da era valem mais que o tamanho. Abaixo de 32 px o PixelLab perde consistência: é o limite inferior. **A Kaya nunca some:** quando algum inimigo fica na frente dela (mais abaixo na tela), a silhueta dela é desenhada por cima de tudo, só nos pixels dela que estão cobertos, no mesmo quadro da animação: contorno sólido de 1 px (azul) e preenchimento cheio translúcido (ciano claro), como uma sombra da Kaya sobre os inimigos (o preenchimento é a exceção à regra de não usar transparência). Sem ninguém na frente, não aparece; enquanto ela pisca translúcida depois de um golpe, a silhueta pisca junto. Cores, densidade do preenchimento e a área que conta como "na frente" ficam em `data/vfx/silhouette.tres`. Testada e descartada (dez/2026): a silhueta inteira por cima dos inimigos, com pontilhado por dentro. Vale também para chefes grandes. Acima de 128 px, gerar fica caro e menos consistente: chefes podem precisar de menos direções, menos quadros ou partes animadas por código.
- **Monitores que não são múltiplos da base:** hoje vale o `expand` (escala inteira + mais mundo). Em aberto: limitar o mundo extra (moldura decorativa no que passar do limite) e uma opção "Preencher a tela" com filtro sharp bilinear (ver "Perguntas em aberto").

**Migração de escala (aplicada em dez/2026, antes da Kaya de 80 chegar).** A base nova e os sprites novos mudam o tamanho do mundo em pixels: os personagens ficam 1,25x maiores (64 → 80) e a tela 1,5x maior (640 → 960). Os números deste documento já são os novos. A regra continua valendo para o que for criado depois:

- **Distâncias ligadas ao tamanho da tela: ×1,5.** Raio do ataque automático (480 px), alcances que atravessam a tela (Laser no nível 6), onde o portal aparece, a folga da câmera no puxão, a tremida de tela, e o HUD e as fontes (para manterem o tamanho físico na tela).
- **Distâncias e velocidades ligadas ao tamanho dos personagens: ×1,25.** Velocidades de movimento (Kaya e inimigos), alcances e áreas das armas, recuo, coleta de XP, zona de proteção do portal, losango do chão, margens que escondem um corpo fora da tela (nascimento e onda temporal), projéteis e efeitos desenhados em pixels. Tamanhos inteiros de até 2 px ficam como estão; a partir de 3 px, ×1,25 arredondado.
- **Teto de inimigos e ritmo dos bandos:** ajustados jogando.
- **Sprites:** a Kaya de 80 entrou no jogo em 17/12 (parada, corrida e reação ao puxão; a estocada ainda está em produção). O lobo novo, de 56×56, entrou no jogo no mesmo dia, com o raio do corpo medido no sprite (10, antes 12). Os sprites do Zenith em teste nos branches `zenith/*` não foram trocados; as áreas novas pedem tamanhos novos (provavelmente gerados em 160 e reduzidos para 120 e 80).

### Descrições dos personagens

No PixelLab, a descrição vai no campo Character Description; tamanho, câmera e contorno ficam nos outros campos (ver Guia de estilo).

#### Kaya

**PixelLab** (tela de 80×80, proporção adulta; versão de dez/2026 que substitui a de 64×64):

```text
A young female prehistoric hunter with realistic, adult proportions: about six heads tall, long legs, slim but athletic build, a small head relative to her body. She wears a shaggy brown fur cloak draped over her shoulders, with a lighter cream-colored fur trim along the edges, a simple tan leather tunic tied with a rope belt, a moss green cloth sash across her chest, and dark brown leather wraps around her forearms and shins. Bare feet. Long dark brown hair tied back in a ponytail with a leather strap. White and ochre tribal face paint: two horizontal stripes across each cheek. She holds a long wooden spear with a sharp chipped grey stone tip, held upright in her right hand, taller than her. Earthy color palette: browns, ochre, tan and moss green accents, with the white face paint and the cream fur trim as the brightest details. Determined expression. Clean, readable silhouette where the long spear, the ponytail and the cloak stand out. Pixel art with a dark outline and light coming from the top-left.
```

**Ataque de assinatura, estocada (PixelLab, Custom, 4 a 6 quadros).** Começar por uma diagonal lateral (south-east) e conferir antes de gerar as outras direções.

```text
quick spear thrust in the direction she is facing: she shifts her weight forward, lowers the spear and thrusts it straight ahead with a sharp jab, then pulls it back and returns to her starting stance, holding the spear upright in her right hand. Head and body keep facing the same direction and never turn toward the camera; feet stay in place. Ending in the same pose it started.
```

**Retro Diffusion** (o prompt descreve só o personagem; tamanho 64×64 nos campos de largura e altura, um estilo de asset como Game Asset, e movimento só na aba Advanced Animations):

```text
A young female prehistoric hunter standing still and facing forward, seen from above at a high top-down angle, full body. Lean but sturdy build with a slightly large head. Shaggy brown fur cloak with a thick cream-colored fur collar and trim, tan leather top with a rope belt, moss green leather skirt, dark brown leather wraps on forearms and shins, bare feet. Long dark brown hair in a high ponytail tied with a leather strap. White face paint stripes across her cheeks, determined expression. She holds a long wooden spear with a grey chipped stone tip upright in her right hand, taller than her. Colors: browns, tan, cream and moss green. Plain background.
```

#### Lobo

**PixelLab** (tela de **56×56 a 64×64**, para o lobo ficar com o dorso na altura do quadril da Kaya de 80, com o mesmo tamanho de pixel; High Top-Down, Black outline, 8 direções; ver "Escala e legibilidade"). O lobo antigo foi gerado em 64×64 ao lado da Kaya antiga de 64 e ficou grande demais (ver Resultados); o atual, de 17/12, tem 56×56:

```text
A lean, hungry prehistoric wolf on four legs, realistic proportions. Shaggy grey-brown fur, with a darker stripe along the back and a light cream-grey muzzle, chest and belly. Thick ruff of fur around the neck. Glowing yellow eyes, bared white fangs, ears pinned back. Low, hunched, aggressive stance, ready to pounce. Long bushy tail. Colors: greys, browns and cream, with the yellow eyes as the brightest detail. Clean, readable silhouette.
```

**Ataque (PixelLab, Custom, 4 a 6 quadros).** Antes, conferir se há um ataque pronto em Templates → Combat para o modelo "dog".

```text
quick lunge attack in the direction the wolf is facing: it crouches slightly, then lunges forward a short distance with a sharp forward thrust of the head and neck as if biting, then pulls back to its starting stance. The head always keeps pointing in the facing direction and never turns toward the camera; the open mouth and fangs are only visible when the viewing angle naturally shows the face. Body stays low, tail stiff behind, ending in the same pose it started.
```

Nas direções de costas (north, north-east, north-west), se ele insistir em mostrar o rosto, acrescentar no começo: `seen from behind, back of the head and ears toward the camera,`

**Morte (PixelLab, Custom, 4 a 6 quadros, só 2 ou 4 direções, começando por east e west):**

```text
the wolf is hit and dies: its legs give out and it falls over onto its side in place, without turning or moving forward, ending lying flat on the ground on its side, completely motionless, legs limp, head resting on the ground
```

**Plano B da morte:** um state do lobo deitado de lado, morto (`lying dead on its side on the ground, motionless, legs limp, eyes closed`), e o código faz a transição: flash do golpe, tombo rápido para a pose deitada, achatamento e estouro em partículas.

### Lições para prompts de animação

- Descreva o **movimento do corpo**, não detalhes que só aparecem de certos ângulos (boca, rosto). Se o prompt exige um detalhe, a IA gira o personagem para mostrá-lo.
- Uma ação principal por animação. Muitas ações numa animação curta fazem a IA cumprir metade e improvisar o resto.
- Proíba explicitamente o que não pode acontecer: "in place", "without turning", "never turns toward the camera".
- Animações que emendam com outras (ataque, idle) terminam na mesma pose do início ("ending in the same pose it started"). Animações finais (morte) terminam numa pose parada e limpa.
- Gere uma direção primeiro e confira antes de gerar as outras; para quedas e ataques, as direções laterais costumam funcionar melhor.

### Teste de arte

- [x] Gerar uma imagem de referência da Kaya e uma do Lobo
- [x] Gerar o sprite base no tamanho e na paleta do guia
- [x] Gerar as 8 direções e a caminhada
- [ ] Limpar no editor de pixel art (Pixelorama ou LibreSprite, gratuitos)
- [x] Importar no Godot e ver os dois se movendo no jogo

O teste passa se o personagem for o mesmo em todas as direções e quadros, se der para entendê-lo no tamanho real e se o processo levar horas, não dias. Se falhar, o plano B é gerar modelos 3D e renderizá-los como pixel art no Blender, ou trocar a câmera para top-down 3/4.

#### Resultados

**Resultado da primeira geração da Kaya (13/12, PixelLab, Low Top-Down, Black outline, 8 direções):** consistência aprovada. Ela é a mesma personagem nas 8 direções, em pixel art limpa, com pintura facial e rabo de cavalo visíveis. O único ajuste foi o contraste: de costas, o manto marrom se mistura com chão de terra. Por isso a descrição ganhou a borda creme no manto e a faixa verde-musgo. Uma sombra ou círculo sob o personagem no jogo também resolve, e dá para decidir isso no protótipo. Próximo teste: a animação de caminhada.

**Versão adotada (13/12, PixelLab, High Top-Down, Black outline, 64×64, 8 direções):** rabo de cavalo, gola de pelo creme, verde, pintura facial e faixas de couro visíveis em todas as direções, e a gola resolve o contraste de costas. A proporção é estilizada, por causa do modelo base "mannequin" do PixelLab. Ela ocupa os 64 px inteiros, sem margem, então é preciso conferir na animação se a lança ou a cabeça saem cortadas. Próximo teste: a caminhada.

**Caminhada, direção sul (13/12, PixelLab, Templates → Walking, paleta None):** aprovada. São 6 quadros numa tela de 96×96, com margem para a lança e os pés. A personagem é a mesma em todos os quadros, a lança fica firme na mão direita e o ciclo das pernas fecha certinho. Nenhuma cor nova em relação à Kaya parada, então a paleta não foi necessária. No jogo, a caminhada deve rodar mais rápido que o GIF de prévia, e a versão parada (64 px) e a caminhada (96 px) precisam ser alinhadas pelos pés.

**Lobo, corrida em 8 direções (14/12, PixelLab, tela de 64×64):** aprovado para o teste. O lobo é o mesmo em todas as direções e quadros, o galope de lado e nas diagonais convence e o contraste com o chão funciona. Detalhes pequenos, sem prioridade agora: de frente e de costas a corrida parece um balanço, e a ponta da cauda pisca entre preto e cinza em alguns quadros. Pendência para depois: gerado em 64, ele ficou grande perto da Kaya (dorso na altura do peito dela) e com proporção mais realista; pode virar uma variante maior ou o elite, e o lobo comum seria gerado numa tela menor.

**Export para o jogo (14/12, PixelLab, 8 direções):** os arquivos estão em `assets/sprites/`, na estrutura do export (`metadata.json` + state `Base/`). Kaya: poses estáticas de 64×64, respiração parada (9 quadros), caminhada (8 quadros) e corrida (8 quadros), em telas de 88×88 a 92×92. Lobo: poses estáticas de 64×64, parado e corrida (8 quadros cada), em telas de 84×84 a 88×88. Esta versão substitui a caminhada de 6 quadros do teste acima. Próximo teste: ver a Kaya se movendo no jogo (passo 1 do protótipo) e decidir entre caminhada e corrida para o movimento.

**Morte do lobo, 1ª tentativa (14/12, PixelLab, Custom, direção south, 9 quadros):** reprovada. O lobo girou o corpo para a direita e terminou agachado, como se fosse dar o bote, sem cair. Causas prováveis: direção de frente (cair de lado exige girar o corpo), o pedido de "cambalear para trás" (a IA moveu o lobo em vez de derrubá-lo) e ações demais numa animação curta. Próxima tentativa: direção east, com a descrição nova focada só na queda, ou o plano B.

**Ataque do lobo, 1ª tentativa (14/12, PixelLab, Custom, direção north):** reprovada. O prompt pedia a boca aberta e as presas visíveis, e de costas a IA virou a cabeça para a câmera para mostrar a boca. A descrição foi reescrita (ver Lobo → Ataque).

### Código, sprite ou animação

Regra prática: **o código cuida do movimento e do comportamento; o sprite cuida da forma.** Na maioria dos casos, o resultado é uma mistura dos dois.

- **Feito por código** quando a forma é simples (pedra, feixe, anel, faísca, poeira), o movimento depende do jogo (trajetória, arco, giro, ricochete), a aparência muda com os dados (tamanho por nível, cor esquentando) ou aparece em grande quantidade (partículas, projéteis). É fácil de ajustar e acompanha o balanceamento.
- **Sprite ou animação pronta** quando a forma precisa ser reconhecível (drone, clava, portal elaborado, personagens), o movimento é orgânico, quadro a quadro (bicho correndo, explosão desenhada), ou é um momento especial em que o desenho importa mais que a flexibilidade (golpe de chefe, estouro de fusão).
- **Teste do quadrado:** "se eu trocar essa coisa por um quadrado, o jogador ainda entende o que é?" Se sim (a pedra da Funda vira um quadradinho cinza e continua parecendo uma pedra voando), código basta. Se não (o drone vira um quadrado e deixa de ser um drone), precisa de sprite.

| Habilidade | Forma | Movimento e efeitos |
| --- | --- | --- |
| Funda | Código: pedra simples | Código: arco, giro, rastro, estilhaços |
| Laser | Código: emissor em losango e feixe | Código: montagem do emissor, carga, pulsação, faíscas |
| Zenith | Código: elipse de aviso e feixe com cone de chama | Código: anel tracejado, faíscas, poça e marca pontilhadas |
| Drone | Sprite: o drone precisa parecer um drone | Código: órbita, disparos |
| Lança (Kaya) | Animação da Kaya estocando | Código: rastro do golpe |
| Lança conjurada | Sprite de uma lança de pedra | Código: aparecer, estocar, sumir |
| Clava conjurada | Sprite de uma clava | Código: arco do golpe, empurrão |

### 2D ou 3D

**Decisão atual:** arte em 2D, gerada direto como pixel art no PixelLab. A comparação com o caminho 3D (modelo 3D animado e renderizado como pixel art) fica para explorar depois.

- **A favor do 2D:** rápido, já validado com a Kaya e o Lobo, pixel art de verdade, sem aprender outra ferramenta.
- **A favor do 3D:** consistência total entre direções e quadros, animações reaproveitáveis entre personagens, variações baratas (equipamento, estilo por era) e direções extras de graça.
- **Contra o 3D:** curva de aprendizado (Blender, esqueleto, renderização com pixelização), muito trabalho antes do primeiro resultado, risco de visual "renderizado demais" e quadrúpedes mais difíceis de animar. Misturar 2D e 3D no mesmo jogo exige calibrar paleta e tamanho de pixel.
- **Quando reavaliar:** se o número de personagens e animações crescer muito (vertical slice), se o PixelLab falhar repetidamente num tipo de animação, ou se o **estilo do personagem por era** (Banco de ideias) for adotado. Um teste pequeno (um modelo, uma animação, visto no jogo) decide sem apostar o projeto.
- **Para decidir com dados:** anotar quanto custa cada personagem completo no 2D (gerações, tentativas reprovadas e horas).

### Áudio e Steam

**Áudio:** efeitos sonoros e músicas também por IA. Antes de usar qualquer ferramenta, confirmar que o plano escolhido permite uso comercial.

**Steam:** todo conteúdo gerado por IA que o jogador vê ou ouve precisa ser declarado no formulário da Steam, e a declaração aparece na página da loja. Usar IA para programar não precisa ser declarado.

## Roadmap

São quatro fases sem datas fixas, porque o ritmo é livre. Cada uma termina num portão: se a resposta for não, o certo é ajustar antes de avançar.

```text
1. Protótipo            -> [é divertido?] ->
2. Vertical slice       -> [dá orgulho de mostrar?] ->
3. Demo e Steam         -> [demo bem recebida?] ->
4. Lançamento

1. Protótipo: 2 eras, troca de era por portal, 1 fusão (depois: chefes e mais fusões), teste de arte com IA
2. Vertical slice: 3 eras, chefes, portais; arte e som próprios; meta-progressão
3. Demo e Steam: página na Steam, demo pública, ouvir jogadores
4. Lançamento: todas as eras, polimento, Early Access ou 1.0
```

O portão mais importante é o primeiro. Se o protótipo com 2 eras não for divertido, mais conteúdo não vai resolver.

**Versões:** o jogo segue o Semantic Versioning, em `0.x.y` até o lançamento, que é a `1.0.0` (regras no CLAUDE.md, "Versões"). A versão que fecha cada fase fica registrada aqui:

| Fase | Versão de saída |
| --- | --- |
| Protótipo | (em andamento) |
| Vertical slice | |
| Demo e Steam | |
| Lançamento | 1.0.0 |

## Banco de ideias

Ideias aprovadas, mas sem compromisso de implementação: nenhuma entra no código sem pedido explícito. Cada uma sai daqui quando for escolhida para uma fase.

**No protótipo**

- **Onda temporal:** ao atravessar o portal, uma onda varre a tela, o chão muda e os inimigos vivos evoluem para a versão da nova era. **No protótipo**, os inimigos tocados pela onda se desfazem em partículas, sem dar XP; a evolução fica para quando houver sprites das versões de cada era (ver "Transição de era").
- **Visual de fusão:** a arma fundida mistura as duas eras no visual (ex.: lança de pedra com rachaduras de neon).
- **Lança do céu (candidata a fusão Lança + Zenith):** a Kaya ergue a lança (animação de assinatura da fusão), e um eco da lança, mesclado com o raio orbital, cai do céu e fica fincado no chão; o terreno em volta se ergue em ondas, com área e dano maiores que os do Zenith. Concorre com a Lança de plasma como a fusão da Lança na Tecnologia (ver "Perguntas em aberto"). Em aberto: onde a lança cai (na direção da mira, no maior grupo de inimigos ou aleatório).

**Vertical slice**

- **Inimigos por arquétipo:** cada papel tem uma versão por era (rápido em bando: lobo → cão de guerra → cão-robô).
- **Portais com informação e risco:** cada portal mostra a era e um modificador (ex.: "+20% de XP, inimigos deixam chamas no chão").
- **Fusão depende da era:** o mesmo par de armas gera resultados diferentes conforme a era em que a fusão acontece. Como os portais são sorteados, adiar uma fusão vira uma aposta.
- **O Viajante:** elite raro de outra era; ao ser derrotado, permite pegar um item daquela era antes da hora.
- **Afinidade do personagem:** armas da era do personagem ganham bônus e aparecem um pouco mais.
- **Gestos de assinatura reaproveitáveis:** como cada fusão da arma de assinatura pede uma animação do personagem, as animações saem de um conjunto pequeno de gestos (estocar, erguer/invocar, cravar), e cada fusão escolhe um deles e muda só o efeito. Evita multiplicar animações por fusão e por personagem.
- **Estilo do personagem por era:** a roupa-base continua a da era do personagem, mas ganha detalhes da era em que ele está (ex.: a Kaya na Tecnologia com detalhes neon no manto de pele). Em aberto: o visual **troca** (só a era atual; cerca de 5 versões por personagem) ou **acumula** (um pedaço de cada era visitada, contando o caminho da run; o número de combinações explode). No 2D, cada versão exige todas as animações de novo; é um dos motivos para avaliar o 3D (ver "2D ou 3D").

**Mais tarde**

- **Fusão tripla:** uma arma fundida pode se fundir de novo com uma terceira era; objetivo difícil, de fim de run.
- **Hub-museu:** entre runs, um museu da história onde cada arma, fusão e inimigo descoberto vira uma peça exposta.
- **Tela final como linha do tempo:** o caminho de eras da run, as fusões criadas e onde o jogador caiu.
- **Perigo de ambiente por era:** manada de mamutes (Pedra), incêndio que se espalha (Fogo), grades de laser (Tecnologia).
- **Eras candidatas:** além das cinco do "Sistema de Eras", cada uma com uma mecânica própria, não só um visual novo. Escolher só depois de o ciclo de uma era estar redondo no protótipo (cada era nova pede inimigos, chefe, chão e efeitos).
  - **Dinossauros** (antes da Pedra): garras, ovos explosivos, rugido, ossos; inimigos de tamanhos bem variados (raptores em bando, T-rex como chefe).
  - **Gelo** (glacial): estalactites, nevasca, lança de gelo; lentidão e congelamento, o contraponto do Fogo (abre fusões como fogo + gelo = vapor).
  - **Antiguidade** (gregos e romanos): lança e escudo, raios divinos, bigas; mitologia como magia, chefes como Minotauro e Medusa.
  - **Vapor** (industrial): engrenagens giratórias, jatos de vapor, bobina elétrica; empurrão e pressão, ponte entre a Pólvora e a Tecnologia.
  - **Atômica:** ondas de radiação, núcleos instáveis; dano que se espalha entre inimigos e explosões em cadeia.
  - **Espaço** (futuro distante): gravidade, buracos negros, meteoros; puxar e agrupar inimigos.
  - **Glitch** (o tempo quebrado): cópias, rebobinar, pixels corrompidos; amarra a história dos ecos do tempo e do portal. Candidata a era final ou secreta, com o chefe final.
- **Variantes por paleta:** o mesmo sprite com outra paleta representa outro tipo de inimigo, com atributos próprios, inclusive velocidade de movimento e de animação (ex.: lobo cinza comum, lobo branco mais rápido, lobo negro mais resistente). A troca é feita cor a cor, cada cor da paleta original vira uma cor escolhida, nunca um tom aplicado por cima, para o sprite continuar dentro de uma paleta desenhada. A cor passa a comunicar o tipo: cada variante precisa ser reconhecível de longe e seguir uma regra consistente entre as eras. Barateia a variedade de inimigos sem gerar sprites novos.

## Perguntas em aberto

- [ ] Nome do jogo
- [ ] Quantas eras na versão final, e quais?
- [ ] Lista inicial de anomalias e seus pontos
- [ ] Monitores que não são múltiplos de 960×540 (1440p, ultrawide, 1600×900): limitar o mundo extra do `expand` com moldura decorativa? Oferecer no menu a opção "Preencher a tela" com filtro sharp bilinear?
- [ ] Personagens em 80×80 ou maiores no futuro (a decisão atual é 80)
- [x] Nome do Ataque orbital: **Zenith** (Zênite), decidido em dez/2026
- [ ] Qual fusão da Lança na Tecnologia fazer primeiro: Lança de plasma (com o Laser) ou Lança do céu (com o Zenith, ver "Banco de ideias")? Decidir depois de jogar o Zenith sozinho. Pela regra de parceiros, a Lança tem um único parceiro na Tecnologia; o Laser ou o Orbital ficaria para outra arma da Pedra.
- [ ] Ataque de assinatura em movimento: a Kaya anda e estoca ao mesmo tempo, com o sprite virando para a direção do ataque. Validar no jogo se isso fica natural ou se ela deve parar por um instante durante a estocada.
- [ ] Itens de eras anteriores continuam podendo subir de nível depois da troca de era? (Hoje sim: sem isso, uma fusão Pedra + Tecnologia ficaria quase impossível. Confirmar ao testar a troca de era.)
