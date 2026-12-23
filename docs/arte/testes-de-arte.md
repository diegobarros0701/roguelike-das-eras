# Testes de arte

Parte do [GDD](../GDD.md). Seções citadas entre aspas que não estão neste arquivo ficam no GDD. Histórico. As decisões atuais ficam no GDD.

## Primeiro teste (13 e 14/12/2026, arte antiga em 64×64)

- [x] Gerar uma imagem de referência da Kaya e uma do Lobo
- [x] Gerar o sprite base no tamanho e na paleta do guia
- [x] Gerar as 8 direções e a caminhada
- [ ] Limpar no editor de pixel art (Pixelorama ou LibreSprite, gratuitos)
- [x] Importar no Godot e ver os dois se movendo no jogo

O teste passa se o personagem for o mesmo em todas as direções e quadros, se der para entendê-lo no tamanho real e se o processo levar horas, não dias. Se falhar, o plano B é gerar modelos 3D e renderizá-los como pixel art no Blender, ou trocar a câmera para top-down 3/4.

### Resultados

**Resultado da primeira geração da Kaya (13/12, PixelLab, Low Top-Down, Black outline, 8 direções):** consistência aprovada. Ela é a mesma personagem nas 8 direções, em pixel art limpa, com pintura facial e rabo de cavalo visíveis. O único ajuste foi o contraste: de costas, o manto marrom se mistura com chão de terra. Por isso a descrição ganhou a borda creme no manto e a faixa verde-musgo. Uma sombra ou círculo sob o personagem no jogo também resolve, e dá para decidir isso no protótipo. Próximo teste: a animação de caminhada.

**Versão adotada (13/12, PixelLab, High Top-Down, Black outline, 64×64, 8 direções):** rabo de cavalo, gola de pelo creme, verde, pintura facial e faixas de couro visíveis em todas as direções, e a gola resolve o contraste de costas. A proporção é estilizada, por causa do modelo base "mannequin" do PixelLab. Ela ocupa os 64 px inteiros, sem margem, então é preciso conferir na animação se a lança ou a cabeça saem cortadas. Próximo teste: a caminhada.

**Caminhada, direção sul (13/12, PixelLab, Templates → Walking, paleta None):** aprovada. São 6 quadros numa tela de 96×96, com margem para a lança e os pés. A personagem é a mesma em todos os quadros, a lança fica firme na mão direita e o ciclo das pernas fecha certinho. Nenhuma cor nova em relação à Kaya parada, então a paleta não foi necessária. No jogo, a caminhada deve rodar mais rápido que o GIF de prévia, e a versão parada (64 px) e a caminhada (96 px) precisam ser alinhadas pelos pés.

**Lobo, corrida em 8 direções (14/12, PixelLab, tela de 64×64):** aprovado para o teste. O lobo é o mesmo em todas as direções e quadros, o galope de lado e nas diagonais convence e o contraste com o chão funciona. Detalhes pequenos, sem prioridade agora: de frente e de costas a corrida parece um balanço, e a ponta da cauda pisca entre preto e cinza em alguns quadros. Pendência para depois: gerado em 64, ele ficou grande perto da Kaya (dorso na altura do peito dela) e com proporção mais realista; pode virar uma variante maior ou o elite, e o lobo comum seria gerado numa tela menor.

**Export para o jogo (14/12, PixelLab, 8 direções):** os arquivos estão em `assets/sprites/`, na estrutura do export (`metadata.json` + state `Base/`). Kaya: poses estáticas de 64×64, respiração parada (9 quadros), caminhada (8 quadros) e corrida (8 quadros), em telas de 88×88 a 92×92. Lobo: poses estáticas de 64×64, parado e corrida (8 quadros cada), em telas de 84×84 a 88×88. Esta versão substitui a caminhada de 6 quadros do teste acima. Próximo teste: ver a Kaya se movendo no jogo (passo 1 do protótipo) e decidir entre caminhada e corrida para o movimento.

**Morte do lobo, 1ª tentativa (14/12, PixelLab, Custom, direção south, 9 quadros):** reprovada. O lobo girou o corpo para a direita e terminou agachado, como se fosse dar o bote, sem cair. Causas prováveis: direção de frente (cair de lado exige girar o corpo), o pedido de "cambalear para trás" (a IA moveu o lobo em vez de derrubá-lo) e ações demais numa animação curta. Próxima tentativa: direção east, com a descrição nova focada só na queda, ou o plano B.

**Ataque do lobo, 1ª tentativa (14/12, PixelLab, Custom, direção north):** reprovada. O prompt pedia a boca aberta e as presas visíveis, e de costas a IA virou a cabeça para a câmera para mostrar a boca. A descrição foi reescrita (ver Lobo, "Ataque", em [prompts dos personagens](prompts-personagens.md)).

## Testes de 18 a 23/12/2026

| Teste | Resultado |
| --- | --- |
| Proporção adulta contra compacta (Bastian nas duas, Nova), no jogo | Compacta escolhida |
| GPT Image para sprites | Descartado: parece ilustração, não combina com o estilo |
| Nano Banana para as 8 direções, com molde | Aprovado |
| Animação de andar no Nano Banana | Reprovada: as pernas trocavam de lado e o corpo girava. Os personagens não terão animação de andar |
| Modelo 3D renderizado como pixel art (Nova e Kaya) | Funciona, mas ficou destoante da pixel art desenhada; só como guia de pose |
| Redução de cores (paleta fixa, por grupo e por personagem) | Reprovada |
| Respiração por script | Reprovada |
| Corrida sudeste da Kaya: vídeo → guia cinza → Nano Banana | Aprovada na 5ª versão |
| Corrida nordeste da Kaya: pose no Nano Banana, movimento no PixelLab | Aprovada por enquanto; o caminho não será usado nas próximas direções, porque pede ajustes demais (ver o processo dos sprites) |
| Nano Banana preenchendo os quadros entre duas poses de corrida | Preterido: repetiu a mesma perna em dois quadros |
| Ataque especial da Kaya, 1ª versão (35 quadros, Nano Banana), no jogo | Aprovado: dá para gerar animações relativamente complexas. Substituído pela versão abaixo |
| Ataque especial da Kaya, versão atual (42 quadros, boneco de palito e PixelLab), no jogo | Aprovado |
| Corrida sudeste da Kaya refeita no PixelLab, no jogo | Reprovada |
| Estocada da Kaya em movimento, sudeste (4 quadros no meio da corrida, PixelLab), no jogo | Reprovada |
