# Funda (Pedra)

Parte do [GDD](../GDD.md). Seções citadas entre aspas que não estão neste arquivo ficam no GDD. Valores que mudam no balanceamento ficam no `.tres`; ao ajustar um, atualize esta ficha.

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
