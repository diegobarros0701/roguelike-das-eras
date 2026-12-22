---
name: experimento-branches
description: Fluxo para testar variações de um efeito ou mecânica em branches Git separados (como portal/* e laser/*), comparar e depois juntar a escolhida e registrar as descartadas no GDD ou no arquivo de docs/ do tema.
---

# Experimento em branches

Use quando o usuário pedir para testar várias versões de uma mesma coisa (uma animação, um efeito, uma regra) para escolher jogando. Exemplos já feitos: `portal/*` (entrada no portal) e `laser/*` (visual do feixe).

## 1. Combinar antes

- Liste as variações com um nome curto para cada e confirme com o usuário. Os branches se chamam `<tema>/<variacao>` (ex.: `laser/railgun`), em inglês e minúsculas.
- Separe **a parte comum** (o que vale para todas) do que muda em cada variação.
- **Mesma estrutura em todas:** mesmos tempos, mesmos números e mesmo resultado de jogo, para a comparação ser justa. Se uma variação precisar de outro tempo ou mudar o balanceamento, aponte isso e pergunte antes. Já houve confusão com variações de duração diferente sem querer.
- Se a descrição de alguma variação estiver ambígua, pergunte antes de implementar.

## 2. Montar

- Parta do branch principal atualizado. Se houver mudanças não commitadas, pergunte o que fazer com elas antes de trocar de branch.
- Crie `<tema>/base` com a parte comum. Crie cada variação **a partir da base**, mudando só o que é dela.
- Os parâmetros de cada variação ficam em resources (`.tres`), para o usuário ajustar sem mexer em código.
- **Commits nos branches do experimento** só são permitidos sem o "Aprovado" quando o usuário autorizar para aquele experimento. Nada entra no branch principal antes da escolha.
- Rode cada branch em headless e leia o log antes de entregar.

## 3. Entregar para teste

- Explique como trocar de branch (comando exato no terminal, ou ofereça trocar por ele) e lembre de fechar e reabrir o jogo no editor depois de trocar.
- Para cada variação: o que testar, o que esperar e como provocar a situação rapidamente (teclas de debug, como F10 para o portal e F4 para o nível 6).
- Peça um vídeo de cada variação, nas mesmas condições.

## 4. Combinar variações

- O usuário pode pedir misturas (ex.: uma variação com efeitos de outra). Crie um branch novo a partir da variação de origem, com um nome que diga o que foi somado (ex.: `portal/era-flicker-tether-anim-fx`).
- Ajustes de tempo ou intensidade pedidos depois de assistir ficam no branch da variação, não na base, a não ser que valham para todas.

## 5. Depois da escolha

- Junte a variação escolhida no branch principal só depois do "Aprovado".
- A seção do tema (no arquivo de `docs/` quando o tema tiver um, como `docs/armas/laser.md`; senão, no GDD) passa a descrever **só a escolhida**, com os números finais. Acrescente uma lista **"Variações testadas e descartadas"** (mês/ano), com o nome do branch e uma ou duas frases do que cada uma fazia e, quando houver, por que foi descartada. Modelo: `docs/sistemas/transicao-de-era.md`.
- Atualize o `CLAUDE.md` se a arquitetura mudou e refaça a medição de desempenho se o efeito pesa.
- Não apague os branches do experimento sem o usuário pedir.
