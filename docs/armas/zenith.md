# Zenith (Tecnologia)

Parte do [GDD](../GDD.md). Seções citadas entre aspas que não estão neste arquivo ficam no GDD. Valores que mudam no balanceamento ficam no `.tres`; ao ajustar um, atualize esta ficha.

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
