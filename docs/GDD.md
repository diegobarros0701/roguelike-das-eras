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

- **Armas / habilidades ativas:** atacam sozinhas, no estilo Vampire Survivors, e sobem de nível.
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

**Espaços e níveis:** 4 espaços de arma e 3 de passiva. As armas vão até o nível 6. Uma fusão exige as duas armas no nível 6 e não depende do nível do personagem. Ela consome as duas armas, cria uma arma nova e libera um espaço. Todos esses valores podem ser ajustados depois.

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

### Kaya, a Caçadora (personagem do protótipo, nome provisório)

| Item | Definição |
| --- | --- |
| Conceito | Jovem caçadora pré-histórica, ágil e de corpo a corpo |
| Visual | Manto de pele sobre os ombros, com borda de pelo creme, faixa verde-musgo cruzando o peito, faixas de couro nos braços e pernas, cabelo preso com tira de couro, pintura facial branca e ocre |
| Silhueta | A lança longa e o cabelo preso devem ser reconhecíveis mesmo em tamanho pequeno |
| Cores | Marrons, ocre e verde-musgo, com a pintura branca como destaque |
| Arma inicial | Lança |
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
- **Chefe da era:** encerra a era, se o avanço for por chefe.
- **Crescimento da dificuldade:** a quantidade e a vida dos inimigos sobem com o tempo. O ritmo vai ser ajustado jogando o protótipo.
- **Contato e dano (regra provisória do protótipo):** os inimigos não bloqueiam o jogador; eles param ao encostar e causam dano por contato. Depois de levar um golpe, o jogador fica invulnerável por um instante (0,5 s), então um bando encostado não tira vida a cada quadro. A cada golpe vale o maior dano entre os inimigos encostados.
- **Recuo:** cada golpe empurra o inimigo alguns pixels na direção do golpe, um empurrão curto que some rápido. A força vem da arma (`knockback` em `WeaponData`: Lança 6 px, Funda 4 px) e é reduzida pela resistência do inimigo (`knockback_resistance` em `EnemyData`, de 0 a 1; o lobo tem 0). Inimigos pesados, como elites e chefes, terão resistência alta.

### Retorno visual do combate

**Princípio:** a intensidade é proporcional à importância do evento. O que acontece centenas de vezes por segundo é sutil; o que é raro e importante é forte. Golpes comuns nunca tremem a tela nem pausam o jogo. Todos os efeitos são em blocos do tamanho do pixel do jogo e funcionam com ~1000 inimigos. Os valores ficam em `data/vfx/combat_feedback.tres` e, para a morte de cada inimigo, em `data/vfx/death_*.tres`.

| Evento | Frequência | Retorno |
| --- | --- | --- |
| Monstro leva dano | Centenas por segundo | Flash branco curto (0,08 s), pequeno "pulo" de escala, recuo (ver Recuo). Números de dano opcionais, com no máximo 30 na tela |
| Monstro comum morre | Dezenas por segundo | Animação de 0,36 s: o sprite tomba para longe do golpe, achata, pisca e estoura em partículas de pixel nas cores dele, com poeira (sem sangue). O corpo deixa de contar na hora (sem dano, sem receber golpes); a gema de XP salta com um quique no início da queda. Com muitas partículas na tela, cada estouro fica menor |
| Elite ou chefe morre (quando existirem) | Raro | Estouro maior, tremida curta e micro-pausa de ~0,05 s (campos do `DeathEffect`) |
| Jogador leva dano | Algumas vezes por minuto | A Kaya pisca em vermelho e, durante a invulnerabilidade, pisca com transparência alternada; tremida pequena; a barra de vida treme e mostra o pedaço perdido sumindo devagar. O inimigo que causou o dano faz uma pequena investida na direção dela |

- **Animação de morte do PixelLab (opcional).** O `EnemyData` aceita uma animação de morte do PixelLab (`death_animation`; o lobo usa `Death`). Ela toca na direção para onde o inimigo estava olhando, e pode ter só 2 ou 4 direções: o jogo usa a exportada mais próxima. Depois dela vêm o piscar e o estouro. Sem animação, vale a queda desenhada por código, que tomba para longe do golpe.
- **Opções do jogador:** números de dano (ligar/desligar) e intensidade da tremida de tela (desligada, 50%, 100%, 150%), salvos em `user://settings.cfg`. Enquanto não há menu de opções, F7 e F8 trocam esses valores.
- **Como nascem:** fora da tela, em bandos pequenos (2 a 4 lobos), com o intervalo entre bandos caindo ao longo da etapa. Os valores ficam nos Resources de onda (`data/waves/`).

## Wiki

O jogo tem uma wiki dentro do jogo, acessível pelo menu. O foco é **explicar as regras** que o jogador precisa saber (como funcionam a mira, a sorte, as fusões, os espaços de itens, a troca de era); o catálogo de armas, passivas, inimigos e fusões é uma das categorias.

- Organizada em categorias: Básico, Combate, Atributos, Itens, Fusão, Eras.
- Os números e as teclas citados vêm dos mesmos dados do jogo: se o balanceamento ou os controles mudam, a wiki acompanha.
- As páginas de itens são montadas a partir do catálogo do jogo (nome, era, efeito por nível e um texto de história opcional), sem um artigo escrito à mão para cada item.
- Cada mecânica nova entra com o seu artigo.

Artigos escritos até agora: Experiência e níveis, Mira, Projéteis e ricochete, Levar dano, Recuo, Armas, passivas e espaços.

## Escopo do MVP (protótipo)

O protótipo responde a uma única pergunta: trocar de era e combinar habilidades de eras diferentes é divertido? Para chegar a essa resposta o quanto antes, ele foca no menor conjunto que exercita esse ciclo: **duas armas de eras diferentes, a fusão delas e a troca de era**. Ele usa só 2 eras, então o portal ainda não oferece escolha. A escolha entre portais entra no vertical slice, com 3 eras ou mais.

**Entra no protótipo**

- [x] 1 personagem jogável, com movimento e ataques automáticos
- [x] XP, level up com escolha de 1 entre 3
- [ ] 2 eras: Pedra e Tecnologia (o maior contraste possível)
- [ ] Troca de era por portal: o portal aparece depois de um tempo na Pedra (sem chefe por enquanto)
- [ ] Armas: Lança (Pedra) e Laser (Tecnologia); a Funda, já pronta, também fica
- [ ] 1 fusão: Lança + Laser = Lança de plasma
- [ ] Passivas: as já prontas (Pele grossa, Força bruta, Botas) e pelo menos 1 da Tecnologia para o level up dessa era ter o que oferecer
- [ ] Inimigos: o Lobo na Pedra e 1 inimigo comum provisório na Tecnologia (forma simples, sem sprite)
- [ ] Morte, tela de resultado e reiniciar
- [ ] Câmera isométrica com arte provisória (formas simples ou assets gratuitos em pixel art)

**Depois do núcleo validado** (ainda dentro do protótipo, se o núcleo for divertido): as outras armas e passivas das duas eras (Clava, Drone, Pulso EMP, Instinto, Escudo de energia, Trevo...), a segunda fusão (Funda + Drone), mais tipos de inimigo e elites, e os chefes de era abrindo o portal.

**Fica de fora por enquanto:** meta-progressão, modo infinito, menus elaborados, som final, arte final, eras intermediárias, personagens jogáveis diferentes, a tela da wiki (os artigos já são escritos, mas ainda não aparecem no jogo), desbloqueio de artigos por descoberta e busca na wiki.

## Conteúdo do protótipo

A run do protótipo começa na Pedra. Depois de cerca de 5 minutos (ajustável), aparece um portal; ao entrar nele, o jogador vai para a Tecnologia, levando as armas e passivas que já tem, e segue até morrer. O chefe de cada era, e a vitória ao derrotar o último, entram depois do núcleo validado (ver "Escopo do MVP").

As tabelas abaixo descrevem o conteúdo completo planejado para as duas eras. **No núcleo do protótipo entram só** a Lança, a Funda, o Laser, a Lança de plasma, as passivas já prontas e 1 passiva da Tecnologia, o Lobo e 1 inimigo provisório da Tecnologia. O resto fica para depois. Cada era terá 3 armas com papéis diferentes (linha, projétil automático, área), para o jogador sentir a troca de estilo.

**Armas** (nível máximo 6; o jogador tem 4 espaços para 6 armas)

| Era | Arma | Como funciona | Ao subir de nível |
| --- | --- | --- | --- |
| Pedra | Lança | Estocada em linha na direção da mira | Mais alcance; passa a perfurar inimigos |
| Pedra | Funda | Arremessa pedras na direção da mira (com o ataque automático, no inimigo mais próximo) | Mais pedras por disparo; ricochete |
| Pedra | Clava | Golpe em arco ao redor do jogador, empurra os inimigos | Área maior; empurrão mais forte |
| Tecnologia | Laser | Feixe contínuo em linha reta que atravessa inimigos | Feixe mais longo e mais grosso |
| Tecnologia | Drone | Orbita o jogador e atira no inimigo mais próximo | Mais drones; cadência maior |
| Tecnologia | Pulso EMP | Onda circular periódica que causa dano e atordoa | Raio maior; atordoamento mais longo |

**Mira das armas** (vale para todas as armas que atacam numa direção)

| Situação | Para onde a arma mira |
| --- | --- |
| Botão esquerdo do mouse segurado | Na direção do mouse (com o ataque automático ligado ou desligado) |
| Ataque automático ligado (padrão) | No inimigo mais próximo, a até 320 px; sem inimigo nesse raio, para onde a Kaya está olhando |
| Ataque automático desligado | Para onde a Kaya está olhando (a direção do último movimento) |

A tecla Q liga e desliga o ataque automático; o estado aparece no HUD. As armas sempre disparam sozinhas pela recarga: o modo só muda a mira. O raio fica em `auto_aim_range`, em `data/characters/kaya.tres`.

**Níveis da Lança** (valores iniciais, ajustáveis em `data/weapons/spear.tres`). A estocada sai na direção da mira (ver "Mira das armas") e acerta os inimigos em linha, do mais próximo ao mais distante; "perfuração" é quantos inimigos uma estocada atravessa.

| Nível | Dano | Recarga | Alcance | Perfuração |
| --- | --- | --- | --- | --- |
| 1 | 10 | 1,0 s | 56 px | 1 |
| 2 | 12 | 1,0 s | 64 px | 1 |
| 3 | 12 | 0,9 s | 72 px | 3 |
| 4 | 15 | 0,9 s | 84 px | 3 |
| 5 | 15 | 0,8 s | 96 px | 6 |
| 6 | 20 | 0,8 s | 112 px | todos |

**Níveis da Funda** (valores iniciais, ajustáveis em `data/weapons/sling.tres`). Arremessa pedras na direção da mira; com mais de uma pedra, elas saem num leque de 12° entre si. Cada pedra voa até 240 px (320 px/s), para no primeiro inimigo que tocar e, com ricochete, salta para o inimigo mais próximo a até 120 px do acerto, uma vez por ricochete.

| Nível | Dano | Recarga | Pedras | Ricochetes |
| --- | --- | --- | --- | --- |
| 1 | 8 | 1,2 s | 1 | 0 |
| 2 | 8 | 1,1 s | 2 | 0 |
| 3 | 10 | 1,1 s | 2 | 1 |
| 4 | 10 | 1,0 s | 3 | 1 |
| 5 | 12 | 1,0 s | 3 | 2 |
| 6 | 15 | 0,9 s | 4 | 3 |

**Visual da Funda (teste de espetáculo, só com recursos do Godot).** Paleta da Pedra: cinzas, marrons e ocre, nada neon. Tudo em blocos do tamanho do pixel do jogo. Valores em `data/vfx/sling_stone.tres`.

- **Arremesso:** antes de cada disparo, a funda gira acima da cabeça da Kaya por 0,15 s. As pedras saem no fim do giro (a recarga não muda).
- **Voo:** pedra irregular girando, num arco leve de altura, com a sombra separada no chão e um rastro curto de poeira.
- **Impacto:** o inimigo pisca em branco e recua um pouco (só visual); a pedra se estilhaça em 4 a 6 fragmentos, com uma nuvem de poeira.
- **Ricochete:** faísca e um pequeno quique; o rastro esquenta a cada ricochete (cinza → ocre → laranja), e no último acerto a pedra se desfaz.
- **Progressão:** pedras e fragmentos maiores a cada nível; no nível 6, um brilho ocre pulsante, uma rachadura no chão que some com o tempo e uma leve tremida de tela.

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

Valores iniciais das passivas já implementadas (total no nível 1 → 5; ajustáveis em `data/passives/`): Pele grossa +20 → +100 de vida máxima (o ganho também cura); Força bruta +10% → +50% de dano em todas as armas; Botas +8% → +40% de velocidade.

**XP e level up (protótipo)**

- Cada inimigo solta uma gema de XP ao morrer (lobo: 1 XP). Gemas a até 40 px da Kaya voam até ela e são coletadas; as outras ficam no chão.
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
| Tecnologia | Microbot | Comum | Muito fraco, vem em enxames enormes |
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
| Personagens | Sprites de 64×64 px, com proporções estilizadas (cerca de 3,5 cabeças de altura); inimigos menores, como o lobo, na mesma tela de 64 px, com a altura proporcional à da Kaya. Subir para 128 px, com proporções mais realistas, fica para depois, se valer assinar o PixelLab |
| Câmera | Isométrica com câmera alta, como em Death Must Die, Hades e Path of Exile; no PixelLab, 8 direções, com o ângulo High Top-Down |
| Paleta | Limitada e fixa para o jogo todo; sugestão: Endesga 32 (32 cores) |
| Contorno | Preto em todos os personagens e inimigos (Black outline no PixelLab) |
| Luz | Vindo de cima à esquerda |
| Animações do MVP | Parado (respiração) e andando, em 8 direções; a corrida também foi gerada, para comparar com a caminhada no jogo (não há mecânica de correr). Os ataques são as armas, separadas do sprite. Quadros e telas de cada animação: ver o `metadata.json` do export e o CLAUDE.md |

### Descrições dos personagens

No PixelLab, a descrição vai no campo Character Description; tamanho, câmera e contorno ficam nos outros campos (ver Guia de estilo).

#### Kaya

**PixelLab** (tela de 64×64):

```text
A young female prehistoric hunter, lean and agile build. She wears a shaggy brown fur cloak draped over her shoulders, with a lighter cream-colored fur trim along the edges, a simple tan leather tunic tied with a rope belt, a moss green cloth sash across her chest, and dark brown leather wraps around her forearms and shins. Bare feet. Long dark brown hair tied back in a ponytail with a leather strap. White and ochre tribal face paint: two horizontal stripes across each cheek. She holds a long wooden spear with a sharp chipped grey stone tip, held upright in her right hand, taller than her. Earthy color palette: browns, ochre, tan and moss green accents, with the white face paint as the brightest detail. Determined expression. Clean, readable silhouette where the long spear and ponytail stand out. Pixel art with a dark outline and light coming from the top-left.
```

**Retro Diffusion** (o prompt descreve só o personagem; tamanho 64×64 nos campos de largura e altura, um estilo de asset como Game Asset, e movimento só na aba Advanced Animations):

```text
A young female prehistoric hunter standing still and facing forward, seen from above at a high top-down angle, full body. Lean but sturdy build with a slightly large head. Shaggy brown fur cloak with a thick cream-colored fur collar and trim, tan leather top with a rope belt, moss green leather skirt, dark brown leather wraps on forearms and shins, bare feet. Long dark brown hair in a high ponytail tied with a leather strap. White face paint stripes across her cheeks, determined expression. She holds a long wooden spear with a grey chipped stone tip upright in her right hand, taller than her. Colors: browns, tan, cream and moss green. Plain background.
```

#### Lobo

**PixelLab** (tela de 48×48, para o lobo sair menor que a Kaya com o mesmo tamanho de pixel; High Top-Down, Black outline, 8 direções). O lobo atual do jogo foi gerado em 64×64 e ficou grande demais (ver Resultados); a tela de 48×48 vale para a próxima geração do lobo comum:

```text
A lean, hungry prehistoric wolf on four legs, slightly stylized proportions with a large head and big paws. Shaggy grey-brown fur, with a darker stripe along the back and a light cream-grey muzzle, chest and belly. Thick ruff of fur around the neck. Glowing yellow eyes, bared white fangs, ears pinned back. Low, hunched, aggressive stance, ready to pounce. Long bushy tail. Colors: greys, browns and cream, with the yellow eyes as the brightest detail. Clean, readable silhouette.
```

### Teste de arte

- [x] Gerar uma imagem de referência da Kaya e uma do Lobo
- [x] Gerar o sprite base no tamanho e na paleta do guia
- [x] Gerar as 8 direções e a caminhada
- [ ] Limpar no editor de pixel art (Pixelorama ou LibreSprite, gratuitos)
- [ ] Importar no Godot e ver os dois se movendo no jogo

O teste passa se o personagem for o mesmo em todas as direções e quadros, se der para entendê-lo no tamanho real e se o processo levar horas, não dias. Se falhar, o plano B é gerar modelos 3D e renderizá-los como pixel art no Blender, ou trocar a câmera para top-down 3/4.

#### Resultados

**Resultado da primeira geração da Kaya (13/12, PixelLab, Low Top-Down, Black outline, 8 direções):** consistência aprovada. Ela é a mesma personagem nas 8 direções, em pixel art limpa, com pintura facial e rabo de cavalo visíveis. O único ajuste foi o contraste: de costas, o manto marrom se mistura com chão de terra. Por isso a descrição ganhou a borda creme no manto e a faixa verde-musgo. Uma sombra ou círculo sob o personagem no jogo também resolve, e dá para decidir isso no protótipo. Próximo teste: a animação de caminhada.

**Versão adotada (13/12, PixelLab, High Top-Down, Black outline, 64×64, 8 direções):** rabo de cavalo, gola de pelo creme, verde, pintura facial e faixas de couro visíveis em todas as direções, e a gola resolve o contraste de costas. A proporção é estilizada, por causa do modelo base "mannequin" do PixelLab. Ela ocupa os 64 px inteiros, sem margem, então é preciso conferir na animação se a lança ou a cabeça saem cortadas. Próximo teste: a caminhada.

**Caminhada, direção sul (13/12, PixelLab, Templates → Walking, paleta None):** aprovada. São 6 quadros numa tela de 96×96, com margem para a lança e os pés. A personagem é a mesma em todos os quadros, a lança fica firme na mão direita e o ciclo das pernas fecha certinho. Nenhuma cor nova em relação à Kaya parada, então a paleta não foi necessária. No jogo, a caminhada deve rodar mais rápido que o GIF de prévia, e a versão parada (64 px) e a caminhada (96 px) precisam ser alinhadas pelos pés.

**Lobo, corrida em 8 direções (14/12, PixelLab, tela de 64×64):** aprovado para o teste. O lobo é o mesmo em todas as direções e quadros, o galope de lado e nas diagonais convence e o contraste com o chão funciona. Detalhes pequenos, sem prioridade agora: de frente e de costas a corrida parece um balanço, e a ponta da cauda pisca entre preto e cinza em alguns quadros. Pendência para depois: gerado em 64, ele ficou grande perto da Kaya (dorso na altura do peito dela) e com proporção mais realista; pode virar uma variante maior ou o elite, e o lobo comum seria gerado numa tela menor.

**Export para o jogo (14/12, PixelLab, 8 direções):** os arquivos estão em `assets/sprites/`, na estrutura do export (`metadata.json` + state `Base/`). Kaya: poses estáticas de 64×64, respiração parada (9 quadros), caminhada (8 quadros) e corrida (8 quadros), em telas de 88×88 a 92×92. Lobo: poses estáticas de 64×64, parado e corrida (8 quadros cada), em telas de 84×84 a 88×88. Esta versão substitui a caminhada de 6 quadros do teste acima. Próximo teste: ver a Kaya se movendo no jogo (passo 1 do protótipo) e decidir entre caminhada e corrida para o movimento.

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

## Perguntas em aberto

- [ ] Nome do jogo
- [ ] Quantas eras na versão final, e quais?
- [ ] Lista inicial de anomalias e seus pontos
- [ ] Itens de eras anteriores continuam podendo subir de nível depois da troca de era? (Hoje sim: sem isso, uma fusão Pedra + Tecnologia ficaria quase impossível. Confirmar ao testar a troca de era.)
