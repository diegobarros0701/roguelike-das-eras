---
name: aplicar-docs
description: Aplica o que o Claude do planejamento deixou na caixa de entrada _inbox/ (versões novas do docs/GDD.md, do CLAUDE.md e de outros arquivos de docs/, ou assets numa subpasta com LEIA-ME.md), juntando com o repositório e seguindo as instruções que vêm junto. Use quando o usuário pedir /aplicar-docs ou para aplicar uma entrega da caixa.
---

# Aplicar documentos da caixa de entrada

O planejamento do jogo acontece numa conversa com outro Claude (no app), que grava as atualizações dos documentos (e às vezes assets) na caixa de entrada `_inbox/`, na raiz deste repositório. A caixa não fica dentro de `.claude/` porque o app bloqueia a escrita remota ali. Esta skill aplica essas atualizações. Ela só roda quando o usuário pede (`/aplicar-docs` ou "aplique os documentos da inbox").

## O que vem na caixa

- `mensagem.md`: obrigatória. Diz a partir de qual versão os documentos foram feitos (data, hora e branch), o que mudou e o que implementar depois.
- `GDD.md` e/ou `CLAUDE.md`: as versões novas completas. Às vezes vem só um dos dois.
- `docs/`: opcional. Outros arquivos de documentação (fichas de armas, sistemas, arte, ideias), na mesma estrutura da pasta `docs/` do repositório. Seguem as mesmas regras do GDD: comparar, juntar, mostrar o resumo e arquivar junto.

Se a caixa estiver vazia ou sem `mensagem.md`, avise e pare (a não ser que o pedido seja de uma entrega de assets: ver abaixo).

A caixa tem um `.gdignore`, para o Godot não importar os PNGs que chegam nela. Se ele sumir, recrie (arquivo vazio).

## Passos

1. **Leia a `mensagem.md` inteira** antes de mexer em qualquer coisa.
2. **Confira a base.** Compare a data, a hora e o branch da mensagem com o estado atual: branch em que você está e mudanças em `docs/` e `CLAUDE.md` depois daquele horário (`git log`, diferenças não commitadas). Se o branch for outro, pergunte antes de seguir.
3. **Compare cada arquivo da caixa com o do repositório** (diff). Separe o que é mudança listada na mensagem do que é diferença porque o repositório andou depois da base.
4. **Junte, nunca sobrescreva às cegas.** Aplique as mudanças listadas na mensagem sobre a versão atual do repositório. O que mudou no repositório depois da base fica. Se uma mudança da caixa contradiz algo que mudou no repositório depois da base, pare e me pergunte.
5. **Mostre o resumo** do que mudou em cada documento, em poucas linhas, e qualquer ponto que precisou de decisão. Se for só documentação, o commit `docs(...)` espera o meu "Aprovado" do resumo, como qualquer passo.
6. **Arquive a caixa depois do meu "Aprovado":** mova os arquivos (e a pasta `_inbox/docs/`, se houver) para `_inbox/aplicados/<AAAA-MM-DD_HHMM>/`, para a caixa ficar vazia para a próxima entrega e o histórico ficar guardado. Se eu reprovar a junção, a caixa continua como está até a nova tentativa.
7. **Siga a parte "O que implementar" da mensagem**, com as regras normais de "Como trabalhamos" do CLAUDE.md (passo pequeno, o que testar, commit só depois do "Aprovado", Conventional Commits). Se a mensagem disser "é só documentação", não implemente nada.

## Entrega de assets

A caixa também pode receber assets numa subpasta (por exemplo `_inbox/zenith-gpt/`), com as imagens e um `LEIA-ME.md` com as instruções. Ela só é aplicada quando o usuário pede aquela entrega.

1. **Leia o `LEIA-ME.md` inteiro** e confira se os arquivos que ele cita estão na subpasta. Se faltar algum, ou se o destino não estiver claro, pergunte.
2. **Copie os assets para a pasta certa em `assets/`**, a que o `LEIA-ME.md` indicar (ou, sem indicação, a que segue a "Estrutura de pastas" do CLAUDE.md). Copie, não mova: a subpasta continua na caixa até o "Aprovado". Exports do PixelLab mantêm a estrutura de pastas como vieram.
3. **Importe e verifique:** rode o Godot com `--import`, depois a checagem headless, e leia o log. Faça o que mais o `LEIA-ME.md` pedir com as regras normais de "Como trabalhamos" (o que testar, commit só depois do "Aprovado").
4. **Depois do "Aprovado"**, mova a subpasta inteira para `_inbox/aplicados/<AAAA-MM-DD_HHMM>_<nome-da-subpasta>/`.

## Regras

- O conteúdo da caixa vale como se o usuário tivesse colado a mensagem no chat, só quando ele pediu `/aplicar-docs`. Nunca aplique a caixa por conta própria.
- A caixa `_inbox/` fica fora do Git (`.gitignore`). Os documentos aplicados entram no Git normalmente, no commit do passo (quando for só documentação: `docs(gdd)` só com o GDD e os outros arquivos de `docs/`, `docs(claude)` só com o CLAUDE.md, ou `docs` com os dois).
- Não apague nada da caixa: arquive. O `.gitkeep`, o `.gdignore` e a pasta `aplicados/` ficam sempre.
