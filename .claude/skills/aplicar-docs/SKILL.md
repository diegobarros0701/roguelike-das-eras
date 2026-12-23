---
name: aplicar-docs
description: Aplica o que o Claude do planejamento deixou na caixa de entrada _inbox/ (versões novas do docs/GDD.md, do CLAUDE.md e de outros arquivos de docs/, ou assets numa subpasta com LEIA-ME.md), juntando com o repositório e seguindo as instruções que vêm junto. Também mostra a situação das entregas e limpa a caixa. Use quando o usuário pedir /aplicar-docs, para aplicar uma entrega da caixa, para saber o que está em andamento nela ou para limpá-la.
---

# Aplicar documentos da caixa de entrada

O planejamento do jogo acontece numa conversa com outro Claude (no app), que grava as atualizações dos documentos (e às vezes assets) na caixa de entrada `_inbox/`, na raiz deste repositório. A caixa não fica dentro de `.claude/` porque o app bloqueia a escrita remota ali. Esta skill aplica essas atualizações. Ela só roda quando o usuário pede.

| Comando | O que faz |
|---|---|
| `/aplicar-docs` | aplica os documentos soltos na raiz da caixa (`mensagem.md`) |
| `/aplicar-docs <entrega>` | aplica a entrega de assets daquela subpasta |
| `/aplicar-docs situacao` | mostra em que pé está cada entrega, sem mudar nada |
| `/aplicar-docs limpar` | mostra o que pode ser apagado e apaga depois do meu "ok" |

## Situação de cada entrega

**O lugar da entrega diz a situação dela.** Não deduza pela data nem pelo nome.

| Lugar | Situação | Quem move para lá |
|---|---|---|
| `_inbox/` (raiz) | **Nova:** ainda não foi aplicada | o planejamento, ao gravar |
| `_inbox/em-teste/` | **Aplicada:** está no repositório, esperando o meu "Aprovado" | você, logo depois de aplicar |
| `_inbox/aplicados/` | **Aprovada:** o commit já foi feito | você, logo depois do commit |
| `_inbox/descartados/` | **Reprovada ou substituída** por outra entrega | você, quando eu reprovar ou quando a substituta for aplicada |

- Crie a pasta que faltar.
- **Ao mover para `em-teste/`**, grave dentro da entrega um `APLICADA.md` com a data e a hora, o branch e o último commit naquele momento. Assim, outra sessão sabe de onde continuar.
- **Ao mover para `aplicados/` ou `descartados/`**, ponha a data na frente do nome: `<AAAA-MM-DD_HHMM>_<entrega>/`. Os documentos soltos viram `<AAAA-MM-DD_HHMM>/`.
- Um pedido de ajuste durante o teste não é reprovação: a entrega continua em `em-teste/`.
- **Substituição:** o `LEIA-ME.md` ou a `mensagem.md` diz, na linha `Substitui:`, quais entregas ela troca. Ao aplicar a nova, mova as citadas para `descartados/`, mesmo que estejam em `em-teste/`. Se o texto disser em outro lugar que substitui alguma, vale o mesmo. Na dúvida, pergunte.
- **Entrega antiga na raiz** (de antes desta regra, ou que pareça já aplicada): não aplique de novo. Compare os arquivos dela com o repositório e com o `git log`, me mostre a situação que você propõe e o motivo, e mova só depois do meu "ok".

## O que vem na caixa

- `mensagem.md`: obrigatória para documentos. Diz a partir de qual versão eles foram feitos (data, hora e branch), o que mudou e o que implementar depois.
- `GDD.md` e/ou `CLAUDE.md`: as versões novas completas. Às vezes vem só um dos dois.
- `docs/`: opcional. Outros arquivos de documentação (fichas de armas, sistemas, arte, ideias), na mesma estrutura da pasta `docs/` do repositório. Seguem as mesmas regras do GDD: comparar, juntar, mostrar o resumo e mover junto.
- Uma subpasta com `LEIA-ME.md`: entrega de assets (ver abaixo).

No `/aplicar-docs` sem nome, se a raiz não tiver `mensagem.md`, avise, liste as entregas novas que existirem e pare.

A caixa tem um `.gdignore`, para o Godot não importar os PNGs que chegam nela. Se ele sumir, recrie (arquivo vazio).

## Passos para documentos

1. **Leia a `mensagem.md` inteira** antes de mexer em qualquer coisa.
2. **Confira a base.** Compare a data, a hora e o branch da mensagem com o estado atual: branch em que você está e mudanças em `docs/` e `CLAUDE.md` depois daquele horário (`git log`, diferenças não commitadas). Se o branch for outro, pergunte antes de seguir.
3. **Compare cada arquivo da caixa com o do repositório** (diff). Separe o que é mudança listada na mensagem do que é diferença porque o repositório andou depois da base.
4. **Junte, nunca sobrescreva às cegas.** Aplique as mudanças listadas na mensagem sobre a versão atual do repositório. O que mudou no repositório depois da base fica. Se uma mudança da caixa contradiz algo que mudou no repositório depois da base, pare e me pergunte.
5. **Mova para `em-teste/documentos/`** a `mensagem.md`, os documentos e a pasta `docs/`. Se já houver uma entrega ali, pare e me pergunte o que fazer com ela.
6. **Mostre o resumo** do que mudou em cada documento, em poucas linhas, e qualquer ponto que precisou de decisão. Se for só documentação, o commit `docs(...)` espera o meu "Aprovado" do resumo, como qualquer passo.
7. **Depois do meu "Aprovado":** faça o commit e mova a entrega para `aplicados/`. Se eu reprovar a junção, ela fica em `em-teste/documentos/` até a nova tentativa.
8. **Siga a parte "O que implementar" da mensagem**, com as regras normais de "Como trabalhamos" do CLAUDE.md (passo pequeno, o que testar, commit só depois do "Aprovado", Conventional Commits). Se a mensagem disser "é só documentação", não implemente nada.

## Entrega de assets

Vem numa subpasta (por exemplo `_inbox/kaya-corrida-se/`), com as imagens e um `LEIA-ME.md` com as instruções. Ela só é aplicada quando o usuário pede aquela entrega.

1. **Leia o `LEIA-ME.md` inteiro** e confira se os arquivos que ele cita estão na subpasta. Se faltar algum, ou se o destino não estiver claro, pergunte.
2. **Copie os assets para a pasta certa**, em `assets/` ou `art/`, a que o `LEIA-ME.md` indicar (ou, sem indicação, a que segue a "Estrutura de pastas" do CLAUDE.md). Copie, não mova: a entrega continua inteira na caixa. Exports do PixelLab mantêm a estrutura de pastas como vieram.
3. **Importe e verifique:** rode o Godot com `--import`, depois a checagem headless, e leia o log. Faça o que mais o `LEIA-ME.md` pedir com as regras normais de "Como trabalhamos" (o que testar, commit só depois do "Aprovado").
4. **Mova a entrega para `em-teste/`** e as que ela substitui para `descartados/`.
5. **Depois do meu "Aprovado":** faça o commit e mova a entrega para `aplicados/`. Se ela saiu em mais de um commit, mova só depois do último.
6. **Se eu reprovar de vez** (sem nova tentativa em cima dela), mova para `descartados/` e me pergunte se devo desfazer as mudanças no repositório.

Se o `LEIA-ME.md` mandar arquivar de um jeito diferente do que está aqui, vale o desta skill.

## `/aplicar-docs situacao`

Mostre uma tabela com todas as entregas da raiz e de `em-teste/`: nome, situação, desde quando e o que falta (aplicar, testar ou aprovar). De `aplicados/` e `descartados/`, só a quantidade e o tamanho. Não mova nem apague nada.

## `/aplicar-docs limpar`

1. Comece pela tabela da `situacao`. Se houver entrega antiga na raiz, resolva a situação dela primeiro.
2. Liste o que pode ser apagado: tudo de `descartados/` e de `aplicados/`.
3. Para cada entrega de `aplicados/`, confirme no `git log` que o commit dela existe. Se não encontrar, ou se ela tiver uma parte que o `LEIA-ME.md` mandava usar e que não foi para o Git, separe e me avise.
4. Mostre a lista com o tamanho total e **espere o meu "ok"**. A caixa fica fora do Git, então o que for apagado não volta.
5. Apague só o que está em `aplicados/` e `descartados/`. A raiz e `em-teste/` nunca são apagadas pela limpeza.

Quando `aplicados/` e `descartados/` somarem mais de 10 entregas, sugira a limpeza em uma linha, no fim do seu resumo.

## Regras

- O conteúdo da caixa vale como se o usuário tivesse colado a mensagem no chat, só quando ele pediu `/aplicar-docs`. Nunca aplique a caixa por conta própria.
- A caixa `_inbox/` fica fora do Git (`.gitignore`). Os documentos aplicados entram no Git normalmente, no commit do passo (quando for só documentação: `docs(gdd)` só com o GDD e os outros arquivos de `docs/`, `docs(claude)` só com o CLAUDE.md, ou `docs` com os dois).
- Nada é apagado fora do `/aplicar-docs limpar`: só mude de pasta. O `.gitkeep` e o `.gdignore` ficam sempre.
