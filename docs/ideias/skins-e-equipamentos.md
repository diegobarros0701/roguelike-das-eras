# Skins e equipamentos

Ideia do "Banco de ideias" do GDD, anotada em 22/12/2026.

**Só será implementada depois que o jogo estiver dado como pronto.** Até lá, não gerar arte nem preparar código para isso. A estratégia abaixo é uma proposta, ainda não aprovada ponto a ponto.

## Três níveis de skin

| Nível | O que muda | Como | Custo |
| --- | --- | --- | --- |
| 1. Cor | Cores da roupa, do cabelo, da arma | Máscara de materiais por folha + shader no jogo | Uma máscara por folha, uma vez; depois, cores à vontade |
| 2. Roupa | Roupa redesenhada, silhueta parecida | Editar as folhas prontas no Nano Banana: "troque só a roupa, mantenha a pose" | Uma edição por folha (Kaya: umas 9, sendo 4 corridas e 5 do ataque especial) |
| 3. Silhueta ou arma muito diferente | Quase tudo | Tratar como personagem novo | Refazer as animações |

- **Máscara:** cópia da folha em que cada material é pintado com uma cor chapada (capa = vermelho, couro = azul...). O shader lê a máscara para saber o que recolorir.
- **Roupas só depois que as animações do personagem estiverem fechadas:** cada animação nova multiplica pelo número de roupas.
- **Silhueta parecida:** saia por calça é fácil; capa por asas já é quase uma animação nova.

## Equipamentos

Proposta: não mostrar no corpo do personagem. 5 itens com 3 opções cada já são 243 combinações, e as habilidades são efeitos que não aparecem na mão. Mostrar como ícone, aura, brilho na arma ou algo girando em volta, tudo por código e igual para todos os personagens.

## Visual por era

A ideia "Estilo do personagem por era" (Banco de ideias do GDD) pede cerca de 5 versões por personagem. Com a máscara, parte disso pode ser feita só com cor e brilho, sem redesenhar.

## O que foi medido

Kaya compacta, 51 quadros (corridas sudeste e nordeste e ataque especial):

- Mais de 57 mil cores diferentes no total. Trocar cor por cor, com uma tabela de paleta, não serve para sprites gerados assim.
- 61% dos pixels ficam na mesma faixa de laranja e marrom (matiz de 10° a 40°): pele, cabelo, couro, pelo, capa e lança se misturam.
- **Saia (verde): separar só pela cor funcionou**, sem erro visível nos 4 quadros vistos. Matiz de 52° a 150°, saturação acima de 0,3, brilho acima de 0,12.
- **Capa: separar só pela cor falhou.** Vazou para o rosto, o colete, as faixas e a lança, e deixou partes da capa sem pintar na sombra.
- Recolorir em OKLab, trocando só o matiz e a intensidade da cor e mantendo a claridade, preserva o sombreado.

## O que falta provar

A máscara e a troca de roupa pelo Nano Banana são hipóteses. O sinal a favor: no ataque especial da Kaya, as células prontas voltaram idênticas. Primeiro teste, com duas gerações sobre a folha da corrida sudeste:

1. uma máscara de materiais;
2. uma roupa nova com a mesma pose.

Se a máscara falhar, separar os materiais por cor e posição, com mais trabalho manual.

**Material para esse dia:** as folhas completas em `art/<Personagem>/` e as folhas de fundo verde do Nano Banana (fora do repositório), que servem de molde para as edições.
