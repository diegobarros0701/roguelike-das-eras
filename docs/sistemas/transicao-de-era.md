# Transição de era

Parte do [GDD](../GDD.md). Seções citadas entre aspas que não estão neste arquivo ficam no GDD.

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
| Puxão forçado (0 a 1,7 s) | Um **fio de energia** sai do anel do portal e se prende no peito da Kaya (0 a 0,15 s). Ela se vira para o portal, finca a lança no chão e resiste (animação de reação `Pull_resist`, em loop; **ainda não existe no estilo compacto:** até ser gerada, ela é arrastada na pose parada, virada para o portal), enquanto o fio a **arrasta pelo chão** até o portal, devagar no começo e cada vez mais rápido. Ela pisca entre as cores das eras como na entrada voluntária, e o fio pulsa nas mesmas cores, engrossando e clareando. Desde que o arrasto começa, ela deixa um rastro de cópias da silhueta pelo caminho; nos últimos 0,15 s vem o puxão final, e o portal se fecha quando ela chega. Corte seco com flash, e ela reaparece no portal. **A câmera mostra para onde ela vai**, sem zoom (só desliza, para não deformar a pixel art): quando o fio se prende, ela desliza suavemente até um ponto entre a Kaya e o portal, para os dois aparecerem; se não couberem, vai até onde der, sempre com a Kaya na tela. No puxão final, ela acompanha a Kaya até o portal num movimento rápido, e a onda temporal já nasce com a câmera centrada nele. Velocidades e margem no grupo "Tether" de `data/portal.tres` |
| Onda (1,3 s) | O anel se expande até cobrir a tela. Por onde ele passa, o chão muda de era (terra vira piso metálico com linhas neon). Na frente da onda, poeira de pedra se mistura com faíscas de neon. Os inimigos tocados pela onda se desfazem em partículas, **sem dar XP** (senão o jogador juntaria uma horda antes do portal para ganhar XP de graça) |
| Chegada (0,5 s) | O tempo volta ao normal, aparece o título da era (ex.: "Era da Tecnologia"), a música troca e o HUD ganha a cor de destaque da nova era (no protótipo, a barra de XP: ocre na Pedra, ciano na Tecnologia). Os inimigos fora da tela, que a onda não alcançou, somem. No fim da chegada, a Kaya volta a se mover |

Personagem sem a animação de reação (hoje, a Kaya) é arrastado na pose parada, virada para o portal e sem espelhar. Quando a animação existir só em algumas direções, o código usa a mais próxima ou o espelho dela (`pull_resist_mirror` no `CharacterData`).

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
