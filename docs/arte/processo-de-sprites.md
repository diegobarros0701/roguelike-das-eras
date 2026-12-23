# Processo dos sprites

Parte do [GDD](../GDD.md). Seções citadas entre aspas que não estão neste arquivo ficam no GDD.

Como os sprites dos personagens são feitos (dez/2026). No Nano Banana, quem gera as imagens é o Diego; no PixelLab, o planejamento, com um limite de gerações combinado antes. O planejamento também prepara moldes e prompts, recorta, mede e entrega os quadros prontos na `_inbox/`. Os prompts completos ficam nos documentos do planejamento, fora do repositório.

## 1. Personagem parado, 8 direções

Nano Banana, 16:9, folha de 4×2 células, sobre um molde de manequim compacto que já está na pose e na grade de pixels final. A proporção vem do molde, não do texto. Todo detalhe que tem lado (arma, cabelo assimétrico, pena) é listado vista por vista.

## 2. Corrida

**Em revisão (22/12/2026):** os caminhos abaixo deram as corridas aprovadas, mas pedem ajustes demais por direção, e ainda sobram diferenças entre elas. A estratégia vai mudar antes das próximas animações (ver "Perguntas em aberto" no GDD). Não gerar mais corridas por eles sem o Diego pedir.

- **Sudeste:** um vídeo da corrida vira um guia de pose em cinza, e o Nano Banana pinta os 8 quadros por cima dele.
- **Nordeste:** o Nano Banana desenha a pose de corrida a partir da vista parada da mesma direção, e o PixelLab anima a partir dessa pose, numa tela de 112×112 com espaço em volta. Ele repete a pose que recebe, então ela precisa estar certa antes. Mão ou arma fora do lugar se corrige marcando o ponto exato com uma cor, e não por texto.
- **Noroeste:** os quadros aprovados da nordeste, virados e em cinza, viram o molde da pose, com os braços, a lança e o tronco refeitos para o lado certo. O Nano Banana pinta os 8 quadros por cima. O espelho serve só de guia: a imagem final é sempre gerada.
- **Quadro com a pose errada:** apagar só a parte errada na folha pronta e pedir ao Nano Banana para completar, com uma segunda imagem mostrando a pose. Só com texto, ele copia o quadro vizinho.

**Reprovada no jogo (23/12/2026):** a corrida sudeste refeita no PixelLab. A anterior continua em uso.

A Kaya corre com as **duas mãos na lança**, baixa e apontada para a frente.

## 3. Golpes complexos

**Caminho atual: boneco de palito e PixelLab** (ataque especial da Kaya, aprovado em 23/12/2026).

1. **Boneco de palito** em 3D, feito por código, com o golpe inteiro e o tempo de cada quadro. O movimento é ajustado e aprovado aqui, em GIF, porque mudar o boneco não custa nada e mudar a arte custa.
2. **Movimento no PixelLab**, a partir do esqueleto do boneco, em blocos de até 15 quadros. Cada bloco gera um ou dois quadros a mais nas pontas, que são descartados, e parte de um quadro pronto virado para o mesmo lado.
3. **Acabamento no PixelLab**, 3 quadros por vez, com um quadro aprovado da Kaya como referência. Não dá para pular: o esqueleto acerta a pose, mas perde rosto, roupa e nitidez.
4. **Correções** pelo próprio gerador, dizendo só o que mudar. Depois, contorno, GIF e teste no jogo.

O que faz o movimento convencer:

- **O corpo gera a força.** Num giro, a cabeça vira antes, depois o ombro, depois o quadril; a arma e a perna vêm atrasadas e chicoteiam. Com tudo girando junto, parece um compasso.
- **A velocidade não é constante:** perna recolhida gira rápido, perna esticada freia.
- **Preparação curta,** já emendando no golpe. Preparação, impacto e pose final seguram mais tempo que os outros quadros.
- **A junta da arma fica exatamente na mão.** Fora dela, o PixelLab desenha uma mão a mais.

**Caminho reserva, só Nano Banana** (primeira versão do especial): ideia → uma folha com 8 poses principais → aprovação por GIF → folhas de quadros do meio, uma por vez → teste no jogo. Marcas de cor no molde dizem onde ficam as duas pontas da arma em cada quadro.

## 4. Recorte

- Na grade nativa, sem redimensionar; pixel opaco ou transparente, sem meio-termo.
- Ajuste de sombra e contorno preto (ver [cores e contorno](cores-e-contorno.md)).
- Personagem parado em 80×80, com a linha do chão na 78. Corrida em largura maior (96 a 98) com a mesma linha. Ataque especial em 144×144, com a linha na 115; a altura a mais é o espaço do salto.
- Só objetos rígidos (a lança) e cores são corrigidos no recorte. Parte do corpo errada é gerada de novo.

## 5. Conferência antes da entrega

Contra a vista parada da mesma direção: altura, tamanho da cabeça, comprimento da arma, posição de cada mão em todos os quadros, pernas alternando, número de braços e pernas, linha do chão e nenhum pixel solto.

## 6. Arquivo

Cada animação aprovada e em uso tem uma pasta em `art/<Personagem>/`, com a folha, o GIF, a base da arte e a origem (regra no CLAUDE.md). O que sai de uso é apagado.

## Situação da Kaya (23/12/2026)

O estilo compacto é a única Kaya do jogo; a versão adulta saiu do repositório.

| Animação | Situação |
| --- | --- |
| Parada, 8 direções | Pronta (uma pose por direção, sem respiração) |
| Corrida sudeste, nordeste e noroeste | Aprovadas por enquanto; ainda há diferenças entre as direções |
| Corrida nas outras direções | A gerar, depois de definir a nova estratégia; sudoeste primeiro |
| Ataque especial, sudeste | Animação aprovada (rasteira, salto e cravada); faltam a mecânica e as outras direções |
| Ataque de assinatura (estocada) | A gerar. A primeira tentativa, estocar correndo para sudeste, foi reprovada no jogo |
| Reação ao puxão do portal | A gerar no estilo compacto (a antiga era da Kaya adulta) |
| Respiração | A gerar, por último. Feita por script foi reprovada |
