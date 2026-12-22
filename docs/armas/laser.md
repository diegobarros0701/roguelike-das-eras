# Laser (Tecnologia)

Parte do [GDD](../GDD.md). Seções citadas entre aspas que não estão neste arquivo ficam no GDD. Valores que mudam no balanceamento ficam no `.tres`; ao ajustar um, atualize esta ficha.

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
