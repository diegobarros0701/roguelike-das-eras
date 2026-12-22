# Cores e contorno

Parte do [GDD](../GDD.md). Seções citadas entre aspas que não estão neste arquivo ficam no GDD.

O que dá a cara de "mesmo jogo" aos personagens é o contorno igual para todos, a profundidade de sombra padronizada e o mesmo estilo de desenho, não uma paleta fixa.

## Regras (dez/2026)

- **As cores geradas não são reduzidas.** Um sprite sai com 1.000 a 2.300 cores, e isso não custa nada no Godot. Paleta fixa, paleta por grupo de cor e paleta própria por personagem foram testadas e todas estragaram o desenho: manchas no tecido, brancos amarelados e detalhes do rosto apagados.
- **Contorno:** todo pixel opaco que encosta num transparente (em cima, embaixo, à esquerda ou à direita) vira `#16101A`. Troca a cor da borda, sem aumentar o sprite.
- **Sombras:** no recorte, as sombras são escurecidas em direção às da primeira Kaya; as luzes não mudam. A força é por personagem (Kaya 100%, Nova 50%, Bastian 0%; padrão 50%) e vale para todas as poses dele.
- **No jogo,** a paleta de um sprite nunca é alterada por código (ver "Controle das hordas").

## Paleta mestra (referência)

Para retoques à mão e arte feita do zero; cenário e efeitos podem partir dela. Cada linha é uma rampa do mesmo material, da sombra ao brilho.

| Rampa | Cores |
| --- | --- |
| Contorno e escuros | `#16101a` `#2a1f2c` `#3f3546` |
| Cinza metal (frio) | `#41495b` `#54606e` `#74848f` `#a3b0b6` `#e4f0f1` |
| Branco e prata | `#5f5a6b` `#8a8696` `#b4b2be` `#d8d7df` `#f2f2f6` `#ffffff` |
| Pele morena (Kaya) | `#6b2b2e` `#8d3a35` `#ad553b` `#db8a58` `#f0b585` |
| Pele clara | `#845d5c` `#bc826b` `#e2ae8a` `#fad7b9` |
| Pele escura | `#361214` `#5a261c` `#7a4530` `#946d5d` |
| Marrom couro/cabelo | `#372322` `#5c3a2c` `#814f2f` `#a56d3c` `#c38546` |
| Pelo, osso e creme | `#896e5a` `#b39573` `#d4b786` `#f0dcaf` `#f4efe3` |
| Verde musgo | `#20351f` `#334f26` `#6b7729` `#94a03c` |
| Vermelho | `#541026` `#891f2d` `#af4536` `#c57e61` |
| Laranja | `#814120` `#be5910` `#e38239` `#f2b17a` |
| Amarelo sinalização | `#9c7139` `#ce9c00` `#edc64d` `#ffe596` |
| Azul | `#121d49` `#203671` `#32559a` `#4e7cb9` `#7fa9d4` |
| Verde-azulado | `#003d48` `#006269` `#2e8a88` `#7ab1ab` |
| Ciano e gelo (brilho) | `#3d7b90` `#29b1c5` `#67dfea` `#afffff` |
| Oliva | `#28321b` `#444c26` `#6b6b51` |
| Azul tecido | `#09122a` `#19315e` `#32507b` `#4f6887` |
| Branco quente (linho) | `#786f6b` `#9b9086` `#b7b0a2` `#d3cdc0` `#ece7dd` |
| Azul marinho | `#0b0e1d` `#1a2036` `#2b354c` `#444d5d` |
