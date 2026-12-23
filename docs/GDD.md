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

**Onde está cada coisa.** Este documento guarda as regras, as decisões e os resumos. O detalhe longo fica em arquivos separados, e o que está neles não se repete aqui:

| Pasta | O que tem |
| --- | --- |
| [`armas/`](armas/) | Uma ficha por arma: níveis, visual, sons e variações descartadas ([Lança](armas/lanca.md), [Funda](armas/funda.md), [Laser](armas/laser.md), [Zenith](armas/zenith.md)) |
| [`sistemas/`](sistemas/) | Sistemas com muitos passos e valores ([transição de era](sistemas/transicao-de-era.md)) |
| [`arte/`](arte/) | [Processo dos sprites](arte/processo-de-sprites.md), [cores e contorno](arte/cores-e-contorno.md), [prompts dos personagens](arte/prompts-personagens.md), [testes de arte](arte/testes-de-arte.md) e [migração de escala](arte/migracao-de-escala.md) |
| [`ideias/`](ideias/) | Ideias do "Banco de ideias" que não cabem num parágrafo ([eras candidatas](ideias/eras-candidatas.md), [skins e equipamentos](ideias/skins-e-equipamentos.md)) |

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

A troca de era é o momento mais marcante da run. Regra geral: **quando a calma acaba, a era começa a colapsar.** Tempos, tamanhos, efeitos e variações descartadas em [`docs/sistemas/transicao-de-era.md`](sistemas/transicao-de-era.md).

1. **Depois do chefe (jogo completo):** a horda se desfaz e há uma janela de calma para recolher o XP e examinar os 3 portais. No núcleo do protótipo não há chefe: o portal aparece por tempo, no meio da luta.
2. **Portal aberto:** uma zona de proteção mantém os inimigos longe dele, e uma seta na borda aponta para ele quando está fora da tela. Um prazo visível corre enquanto a era colapsa e a horda fica mais intensa. O jogador escolhe quando entrar, mas não adia para sempre: no fim do prazo, o portal mais próximo puxa a Kaya.
3. **A transição:** a Kaya pisca entre as cores das eras e some num corte seco (na entrada forçada, um fio de energia a arrasta até o portal). Uma onda temporal troca o chão e desfaz os inimigos que toca, **sem dar XP**. Ela fica invulnerável até o fim.
4. **Calma na chegada:** alguns segundos sem inimigos novos, para perceber o cenário novo.

As regras do portal são as mesmas para todas as eras; só o visual muda. A imagem da Kaya nunca estica nem gira.

### Modo infinito (depois do MVP)

O modo infinito não tenta ficar equilibrado para sempre. O poder do jogador cresce rápido no começo e depois desacelera. O dos inimigos cresce devagar no começo e depois sem limite. Por um tempo o jogador se sente muito forte, até que as curvas se cruzam e a run termina. O jogo existe para ver o quão longe cada build chega.

1. **Ciclos de eras:** depois do chefe final, a run continua no Ciclo II, III, e assim por diante. Cada ciclo repete as etapas com inimigos mais fortes e um modificador novo.
2. **O jogador continua evoluindo, mas cada vez menos:** quando todas as armas e passivas chegam ao máximo, cada level up passa a dar um bônus pequeno de atributo, com ganho decrescente.
3. **O ponto de cruzamento é ajustável:** um valor de configuração define, mais ou menos, em que minuto uma build boa começa a perder (por exemplo, entre 40 e 60 minutos).
4. **Dificuldade visível:** o ciclo atual e a força dos inimigos aparecem na tela.
5. **Recompensa por distância:** moedas e placar crescem a cada ciclo concluído, e há um recorde pessoal de maior ciclo alcançado.

### Anomalias e instabilidade temporal (modo normal)

Antes da run, o jogador pode ativar anomalias, falhas na linha do tempo que deixam a run mais difícil. Cada anomalia vale pontos, e a soma é a instabilidade temporal da run.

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
- **Ataque de assinatura:** a habilidade inicial de cada personagem é a da sua arma de assinatura. Ela é **própria daquele personagem**: com ela, o personagem tem uma **animação própria** e participa do ataque (a Kaya estoca com a lança dela). O efeito pode sair da arma que ele segura ou de um eco que ele invoca com a animação. Fora ela, só o ataque especial (abaixo, em definição) tem animação de ataque; as outras habilidades disparam sozinhas, e o sprite só corre, fica parado, leva dano e morre.
- **Outros personagens** podem pegar a mesma habilidade, mas sem essa dinâmica: para eles, ela é um eco conjurado como qualquer outra.
- **Durante o ataque de assinatura,** o personagem vira para a direção do ataque enquanto a animação toca.
- **Fusão:** o ataque de assinatura **evolui com a fusão**, e a forma da evolução depende da arma com que ele se funde. Continua sendo o ataque de assinatura do personagem, com uma animação específica para aquela fusão (ver "Regras de fusão").
- **A Lança da Kaya:** hoje a estocada é um triângulo desenhado por código, provisório. Quando a animação de estocada chegar, a lança que aparece é a da mão da Kaya, e o triângulo deixa de representar a lança: vira o **rastro do golpe** ao longo da linha da estocada, saindo da ponta da lança dela.

### Ataque especial (em definição)

Ideia de dez/2026: cada personagem tem um ataque especial próprio, com uma animação elaborada. **Só a animação da Kaya existe; a mecânica ainda não foi decidida, então nada além do teste de debug é implementado sem pedido explícito.**

- **O da Kaya:** ela recua a lança, gira agachada numa rasteira com a ponta riscando o chão, usa o impulso do giro para saltar e crava a lança na queda. São 42 quadros, 2,85 s, só virada para sudeste. Testado no jogo e aprovado como animação em 23/12/2026, no lugar da primeira versão (um giro em pé, arrastando a lança).
- **No teste:** a tecla E (só em debug) pausa o jogo e toca o golpe uma vez, sem dano nem efeito.
- **Em aberto:** que habilidade o golpe gera, como ele é carregado ou disparado, e se durante ele o jogo pausa ou a Kaya pode se mover. Nas poses de pé plantado e na cravada, movê-la faria os pés e a lança deslizarem.

### Kaya, a Caçadora (personagem do protótipo, nome provisório)

| Item | Definição |
| --- | --- |
| Conceito | Caçadora pré-histórica experiente, no fim dos 20 anos, robusta, ágil e de corpo a corpo |
| Visual | Manto grande de pele crua até os joelhos, com gola grossa de pelo creme; tiras de couro no peito, colar de dentes, saia verde-musgo rasgada, faixas de couro nos antebraços e de pelo nas canelas, descalça; rabo de cavalo alto e armado; pintura facial branca em pontos e listras. Rosto maduro e feminino, não de garota |
| Silhueta | A lança longa, o rabo de cavalo e o manto devem ser reconhecíveis mesmo em tamanho pequeno |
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
- [x] Zenith (Tecnologia, arma de área), no lugar do Pulso EMP, na variação maçarico (ver a [ficha do Zenith](armas/zenith.md))
- [ ] Ataque de assinatura da Kaya: a Lança sai como uma estocada dela, com animação própria (quando chegar), inclusive depois da fusão em Lança de plasma
- [ ] 1 fusão: Lança + Laser = Lança de plasma, seguindo as "Regras de fusão", com o visual misturando as duas eras
- [ ] Efeitos visuais (VFX) caprichados nas armas do núcleo (Lança, Funda, Laser) e na fusão, no padrão do teste de espetáculo da Funda
- [ ] Sons provisórios gerados por IA nas armas, golpes, mortes, dano na Kaya, level up, fusão e troca de era (entram quando os arquivos forem fornecidos; até lá, o código deixa os pontos de disparo prontos)
- [x] Passivas: as já prontas (Pele grossa, Força bruta, Botas) e pelo menos 1 da Tecnologia para o level up dessa era ter o que oferecer
- [x] Inimigos: o Lobo na Pedra e 1 inimigo comum provisório na Tecnologia (forma simples, sem sprite)
- [ ] Controle das hordas: teto de inimigos, curva em dente de serra, pressão pela qualidade depois do teto e reciclagem (ver "Controle das hordas")
- [ ] Morte, tela de resultado e reiniciar
- [ ] Câmera isométrica; Kaya e Lobo com sprites gerados por IA; efeitos feitos com recursos do Godot (partículas, shaders, rastros)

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

**Fichas das armas.** Cada arma implementada tem uma ficha própria, com a tabela de níveis, o visual por fase do ataque, os sons e as variações descartadas. Arma nova ganha a ficha antes de ser implementada.

| Arma | Resumo | Ficha |
| --- | --- | --- |
| Lança | Estocada em linha, do inimigo mais próximo ao mais distante; os níveis dão alcance e perfuração | [`docs/armas/lanca.md`](armas/lanca.md) |
| Funda | Pedras em leque, com ricochete; pesada, de terra e física | [`docs/armas/funda.md`](armas/funda.md) |
| Laser | Raio elétrico de disparo curto, que atravessa a linha inteira; limpo e preciso, queima em vez de empurrar | [`docs/armas/laser.md`](armas/laser.md) |
| Zenith | Maçarico que cai do céu num inimigo aleatório e queima uma área; o caos que vem de cima | [`docs/armas/zenith.md`](armas/zenith.md) |

**Fusões** (as duas armas no nível 6; a fusão libera um espaço)

| Armas | Fusão | Como funciona |
| --- | --- | --- |
| Lança + Laser | Lança de plasma | Cada estocada dispara um feixe que atravessa a tela |
| Funda + Drone | Drone de pedregulhos | Drones disparam pedras que ricocheteiam entre inimigos |

**Para a Lança de plasma:** ela também dispara um feixe que atravessa a tela, então precisa ir além do Laser no nível 6, senão a fusão parece um passo para trás. Fica para a ficha dela.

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

**Outras ferramentas:** Git e GitHub para versionamento; Nano Banana e PixelLab para os sprites (ver "Produção de arte e áudio"); este GDD e os arquivos de `docs/` como referência.

## Produção de arte e áudio

Toda a arte e o áudio são feitos com IA, sem compra de assets nem contratação. As imagens são geradas à mão, nas ferramentas de assinatura, sem API paga; por isso o processo precisa pedir poucas gerações por personagem.

| O que | Ferramenta |
| --- | --- |
| Personagem parado, nas 8 direções | Nano Banana, sobre um molde de manequim |
| Corrida | Pose no Nano Banana, movimento no PixelLab |
| Golpes complexos (ataque especial) | Movimento num boneco de palito feito por código; arte no PixelLab, a partir do esqueleto do boneco |
| Lobo (atual) | PixelLab |

O passo a passo, o recorte e as conferências estão em [`docs/arte/processo-de-sprites.md`](arte/processo-de-sprites.md).

### Guia de estilo

| Item | Definição |
| --- | --- |
| Personagens | Sprites de **80×80 px** no **estilo compacto**: cabeça grande, tronco e pernas curtos. Escolhido em dez/2026, depois de comparar no jogo o mesmo personagem adulto e compacto; substitui a decisão anterior, de proporções adultas. Inimigos e outros personagens em telas proporcionais à altura de cada um, sempre com o mesmo tamanho de pixel |
| Câmera | Isométrica com câmera alta, como em Death Must Die, Hades e Path of Exile (High Top-Down no PixelLab) |
| Direções | 8. **Nenhuma direção é espelhada**: cada uma é gerada, porque o espelho troca os detalhes de lado. A única exceção é a reação ao portal, da arte antiga. Reduzir para as 4 diagonais está em aberto |
| Cores | As cores geradas **não são reduzidas** nem presas a uma paleta: toda redução testada estragou o desenho. A paleta mestra serve de referência para retoques e arte feita do zero (ver [cores e contorno](arte/cores-e-contorno.md)) |
| Contorno | Externo, de 1 px, quase preto (`#16101A`), igual em todos os personagens. As linhas internas ficam na cor local |
| Sombras | Profundidade ajustada por personagem no recorte; as luzes não mudam |
| Luz | Vindo de cima à esquerda |
| Animações do MVP | Parado (respiração), corrida e ataque de assinatura. **Não há animação de andar.** Os outros ataques são as armas, separadas do sprite. O ataque especial entra quando a mecânica for definida |
| Proporção nas animações | Cabeça, corpo e arma do mesmo tamanho que no personagem parado |

### Escala e legibilidade

Decidido em dez/2026, depois de testar no jogo: com a Kaya em 64×64 numa base de 640×360, os personagens ocupavam ~17% da altura da tela e pareciam grandes demais (e anões). A regra que manda no tamanho é **quanto da altura da tela cada coisa ocupa**, que depende da altura do sprite e da altura da resolução base juntas (o monitor só muda a escala, que amplia tudo junto).

- **Resolução base: 960×540**, com escala inteira e aspecto `expand`. Em 1080p é exatamente 2x e em 4K, 4x; em 1440p fica em 2x mostrando um pouco mais de mundo (1280×720). Mostra 2,25 vezes mais área de mundo que a base antiga.
- **Personagens humanos: tela de 80×80**, no estilo compacto (ver "Guia de estilo"), com a figura ocupando ~75 px de altura, ou seja, **~14% da altura da tela**. O tamanho pode subir no futuro, mas a decisão atual é 80.
- **Mesmo tamanho de pixel para tudo:** nenhum sprite é ampliado ou reduzido no Godot (nada de escala 0,75x ou 1,5x para acertar tamanho). Cada personagem ou inimigo é gerado numa tela proporcional à sua altura real, porque a figura ocupa a tela inteira.
- **O tamanho diz o perigo:** na horda, o jogador lê a ameaça pelo tamanho.

| Papel | Exemplos | Tela do sprite | Em relação à Kaya |
| --- | --- | --- | --- |
| Enxame | Microbot | 32 a 40 | ~1/4 da altura |
| Comum pequeno | Lobo, drone kamikaze | 56 a 64 | até o quadril |
| Comum humano | Guerreiro tribal, robô soldado | 80 | mesma altura |
| Personagem baixo | Anão, goblin | 56 a 64 | 2/3 a 3/4 |
| Elite | Mamute, mecha guardião | 112 a 128 | ~1,5x |
| Chefe | Mamute ancestral, Sentinela | 160 a 256 | 2x ou mais |

- **Personagem baixo** (anão, goblin): em aberto. Com todos no estilo compacto, a cabeça grande já não diferencia; definir quando houver o primeiro, provavelmente pela altura e pela largura da silhueta.
- **O tamanho acompanha o jogo:** área de colisão proporcional ao tamanho; inimigos maiores com mais resistência ao recuo; inimigos bem maiores que o lobo ocupam mais de uma vaga no teto (ver "Controle das hordas").
- **Leitura:** contorno preto em tudo, silhueta reconhecível só pela forma e contraste com o chão da era valem mais que o tamanho. Abaixo de 32 px o PixelLab perde consistência: é o limite inferior. **A Kaya nunca some:** quando algum inimigo fica na frente dela (mais abaixo na tela), a silhueta dela é desenhada por cima de tudo, só nos pixels dela que estão cobertos, no mesmo quadro da animação: contorno sólido de 1 px (azul) e preenchimento cheio translúcido (ciano claro), como uma sombra da Kaya sobre os inimigos (o preenchimento é a exceção à regra de não usar transparência). Sem ninguém na frente, não aparece; enquanto ela pisca translúcida depois de um golpe, a silhueta pisca junto. Cores, densidade do preenchimento e a área que conta como "na frente" ficam em `data/vfx/silhouette.tres`. Testada e descartada (dez/2026): a silhueta inteira por cima dos inimigos, com pontilhado por dentro. Vale também para chefes grandes. Acima de 128 px, gerar fica caro e menos consistente: chefes podem precisar de menos direções, menos quadros ou partes animadas por código.
- **Monitores que não são múltiplos da base:** hoje vale o `expand` (escala inteira + mais mundo). Em aberto: limitar o mundo extra (moldura decorativa no que passar do limite) e uma opção "Preencher a tela" com filtro sharp bilinear (ver "Perguntas em aberto").

**Migração de escala (aplicada em dez/2026).** Os números do jogo já são os da base nova. Para o que for criado depois: distância ligada à **tela**, ×1,5; distância ou velocidade ligada aos **personagens**, ×1,25. Casos e exceções em [`docs/arte/migracao-de-escala.md`](arte/migracao-de-escala.md).

### Descrições dos personagens

Os prompts do PixelLab para o Lobo (atuais) e para a Kaya adulta (histórico), e as lições para prompts de animação, estão em [`docs/arte/prompts-personagens.md`](arte/prompts-personagens.md).

### Teste de arte

O teste de dez/2026 aprovou a consistência dos sprites gerados por IA nas 8 direções, na caminhada da Kaya e na corrida do lobo; a primeira tentativa de morte e a de ataque do lobo foram reprovadas. Os testes seguintes levaram ao estilo compacto, ao Nano Banana e à primeira animação complexa. Critérios e resultados em [`docs/arte/testes-de-arte.md`](arte/testes-de-arte.md).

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

**Decisão:** arte em 2D, desenhada como pixel art. O caminho 3D (modelo animado e renderizado como pixel art) foi testado até o fim em dez/2026, com a Nova e a Kaya, e **não vira imagem final**: ao lado da pixel art desenhada, ficou muito destoante.

- **O que ficou do 3D:** serve como guia de pose. Se as corridas das direções não combinarem entre si, um manequim 3D com o mesmo movimento em todas as direções pode ser o molde para gerar por cima.
- **Quando reavaliar:** se o número de personagens e animações ficar inviável no 2D. Medida de referência: 8 personagens, 3 animações e 8 direções dão 192 folhas para gerar; com 4 diagonais, 96. O ataque especial da Kaya, sozinho e numa direção só, levou 11 folhas na primeira versão e cerca de 325 gerações do PixelLab na atual (o plano dá 2.000 por mês).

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

Ideias aprovadas, mas sem compromisso de implementação: nenhuma entra no código sem pedido explícito. Cada uma sai daqui quando for escolhida para uma fase. Ideia que precisa de mais do que um parágrafo tem um arquivo próprio em `docs/ideias/`; aqui fica só o resumo com o link.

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
- **Estilo do personagem por era:** a roupa-base continua a da era do personagem, mas ganha detalhes da era em que ele está (ex.: a Kaya na Tecnologia com detalhes neon no manto de pele). Em aberto: o visual **troca** (só a era atual; cerca de 5 versões por personagem) ou **acumula** (um pedaço de cada era visitada, contando o caminho da run; o número de combinações explode). No 2D, cada versão redesenhada exige todas as animações de novo; trocar só cor e brilho por máscara evitaria isso (hipótese, em [`docs/ideias/skins-e-equipamentos.md`](ideias/skins-e-equipamentos.md)).

**Mais tarde**

- **Fusão tripla:** uma arma fundida pode se fundir de novo com uma terceira era; objetivo difícil, de fim de run.
- **Hub-museu:** entre runs, um museu da história onde cada arma, fusão e inimigo descoberto vira uma peça exposta.
- **Tela final como linha do tempo:** o caminho de eras da run, as fusões criadas e onde o jogador caiu.
- **Perigo de ambiente por era:** manada de mamutes (Pedra), incêndio que se espalha (Fogo), grades de laser (Tecnologia).
- **Eras candidatas:** Dinossauros, Gelo, Antiguidade, Vapor, Atômica, Espaço e Glitch, cada uma com uma mecânica própria. Escolher só depois de o ciclo de uma era estar redondo no protótipo. Detalhes em [`docs/ideias/eras-candidatas.md`](ideias/eras-candidatas.md).
- **Variantes por paleta:** o mesmo sprite com outra paleta representa outro tipo de inimigo, com atributos próprios, inclusive velocidade de movimento e de animação (ex.: lobo cinza comum, lobo branco mais rápido, lobo negro mais resistente). A troca é feita cor a cor, cada cor da paleta original vira uma cor escolhida, nunca um tom aplicado por cima, para o sprite continuar dentro de uma paleta desenhada. A cor passa a comunicar o tipo: cada variante precisa ser reconhecível de longe e seguir uma regra consistente entre as eras. Barateia a variedade de inimigos sem gerar sprites novos.
- **Skins dos personagens (só depois que o jogo estiver pronto):** trocar as cores da roupa, a roupa inteira ou os equipamentos visíveis. A proposta tem três níveis, do mais barato ao mais caro: cor por máscara e shader, roupa redesenhada sobre as folhas prontas, e silhueta nova tratada como outro personagem. Estratégia, medidas e o primeiro teste em [`docs/ideias/skins-e-equipamentos.md`](ideias/skins-e-equipamentos.md).

## Perguntas em aberto

- [ ] Nome do jogo
- [ ] Quantas eras na versão final, e quais?
- [ ] Lista inicial de anomalias e seus pontos
- [ ] Monitores que não são múltiplos de 960×540 (1440p, ultrawide, 1600×900): limitar o mundo extra do `expand` com moldura decorativa? Oferecer no menu a opção "Preencher a tela" com filtro sharp bilinear?
- [ ] Personagens em 80×80 ou maiores no futuro (a decisão atual é 80)
- [ ] 8 direções ou só as 4 diagonais? Proposta: fechar as 4 diagonais da corrida da Kaya e testar no jogo antes de gerar as outras 4
- [ ] Como gerar as animações dos personagens com consistência? O caminho usado nas corridas da Kaya (dez/2026) funciona, mas pede ajustes demais por direção, e ainda sobram diferenças entre elas. Definir outra estratégia antes de gerar as direções que faltam, a respiração e os outros personagens. O boneco de palito com o PixelLab deu certo no ataque especial; a corrida sudeste refeita no PixelLab foi reprovada em 23/12/2026 (ver [`docs/arte/processo-de-sprites.md`](arte/processo-de-sprites.md))
- [ ] Ataque especial: que habilidade ele gera, como é disparado, e se o jogo pausa ou o personagem se move durante ele (ver "Ataque especial")
- [x] Nome do Ataque orbital: **Zenith** (Zênite), decidido em dez/2026
- [ ] Qual fusão da Lança na Tecnologia fazer primeiro: Lança de plasma (com o Laser) ou Lança do céu (com o Zenith, ver "Banco de ideias")? Decidir depois de jogar o Zenith sozinho. Pela regra de parceiros, a Lança tem um único parceiro na Tecnologia; o Laser ou o Orbital ficaria para outra arma da Pedra.
- [ ] Ataque de assinatura em movimento: a Kaya anda e estoca ao mesmo tempo, com o sprite virando para a direção do ataque. Validar no jogo se isso fica natural ou se ela deve parar por um instante durante a estocada. A primeira tentativa (23/12/2026, só sudeste) foi reprovada.
- [ ] Itens de eras anteriores continuam podendo subir de nível depois da troca de era? (Hoje sim: sem isso, uma fusão Pedra + Tecnologia ficaria quase impossível. Confirmar ao testar a troca de era.)
- [ ] Limites de partículas na tela: hoje o teto é 4000 (`MAX_PARTICLES`) e, acima de 1500 vivas (`SOFT_PARTICLE_LIMIT`), cada rajada nova sai pela metade, os dois em `scenes/vfx/pixel_effects.gd`. O teto veio com os efeitos da Funda e o corte com o retorno visual do combate (os dois em 14/12/2026), e nenhum dos dois foi medido antes de ser escolhido: o teto é uma trava de segurança, e o corte é visual, para a tela não encher. A única medição é de 15/12/2026, na base antiga de 640×360: 403 lobos desfeitos de uma vez bateram no teto de 4000, e o pior dos 30 quadros seguintes levou 6,7 ms (~150 FPS). Ela não basta, porque os lobos já tinham sumido e foi uma rajada só. Medir o FPS no jogo, com a horda cheia e um efeito grande na tela (o ataque especial da Kaya passa de 4000 partículas no teste fora do jogo), e então decidir se os limites sobem ou se os efeitos usam menos partículas.
