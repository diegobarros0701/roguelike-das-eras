# Processo dos sprites

Parte do [GDD](../GDD.md). Seções citadas entre aspas que não estão neste arquivo ficam no GDD.

Como os sprites dos personagens são feitos (dez/2026). Quem gera as imagens é o Diego; o planejamento prepara moldes e prompts, recorta, mede e entrega os quadros prontos na `_inbox/`. Os prompts completos ficam nos documentos do planejamento, fora do repositório.

## 1. Personagem parado, 8 direções

Nano Banana, 16:9, folha de 4×2 células, sobre um molde de manequim compacto que já está na pose e na grade de pixels final. A proporção vem do molde, não do texto. Todo detalhe que tem lado (arma, cabelo assimétrico, pena) é listado vista por vista.

## 2. Corrida

1. O Nano Banana desenha a pose de corrida a partir da vista parada da mesma direção.
2. Mão ou arma fora do lugar se corrige marcando o ponto exato com uma cor, e não por texto.
3. O PixelLab anima a partir dessa pose, numa tela de 112×112 com espaço em volta. Ele repete a pose que recebe, então a pose precisa estar certa antes.

A Kaya corre com as **duas mãos na lança**, baixa e apontada para a frente.

## 3. Golpes complexos

Só Nano Banana, em etapas: ideia → uma folha com 8 poses principais → aprovação por GIF → folhas de quadros do meio, uma por vez → teste no jogo. Marcas de cor no molde dizem onde ficam as duas pontas da arma em cada quadro. Cada quadro tem o seu tempo: preparação, impacto e pose final seguram mais.

## 4. Recorte

- Na grade nativa, sem redimensionar; pixel opaco ou transparente, sem meio-termo.
- Ajuste de sombra e contorno preto (ver [cores e contorno](cores-e-contorno.md)).
- Personagem parado em 80×80, com a linha do chão na 78. Corrida em largura maior (96 a 98) com a mesma linha. Ataque especial em 120×130, com a linha na 100.
- Só objetos rígidos (a lança) e cores são corrigidos no recorte. Parte do corpo errada é gerada de novo.

## 5. Conferência antes da entrega

Contra a vista parada da mesma direção: altura, tamanho da cabeça, comprimento da arma, posição de cada mão em todos os quadros, pernas alternando, número de braços e pernas, linha do chão e nenhum pixel solto.

## 6. Arquivo

Animação aprovada tem a folha completa em `art/spritesheets/` (regra no CLAUDE.md).

## Situação da Kaya compacta (22/12/2026)

| Animação | Situação |
| --- | --- |
| Parada, 8 direções | Pronta (uma pose por direção, sem respiração) |
| Corrida sudeste e nordeste | Prontas |
| Corrida nas outras direções | A gerar; noroeste e sudoeste primeiro |
| Ataque especial, sudeste | Animação aprovada; falta a mecânica |
| Ataque de assinatura (estocada) | A gerar |
| Respiração | A gerar, por último. Feita por script foi reprovada |
