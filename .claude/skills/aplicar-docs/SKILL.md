---
name: aplicar-docs
description: Aplica as versões novas do docs/GDD.md e do CLAUDE.md deixadas na caixa de entrada .claude/inbox/ pelo Claude do planejamento, juntando com o repositório e seguindo a mensagem que vem junto. Use quando o usuário pedir /aplicar-docs.
---

# Aplicar documentos da caixa de entrada

O planejamento do jogo acontece numa conversa com outro Claude (no app), que grava as atualizações dos documentos na caixa de entrada `.claude/inbox/` deste repositório. Esta skill aplica essas atualizações. Ela só roda quando o usuário pede (`/aplicar-docs` ou "aplique os documentos da inbox").

## O que vem na caixa

- `mensagem.md`: obrigatória. Diz a partir de qual versão os documentos foram feitos (data, hora e branch), o que mudou e o que implementar depois.
- `GDD.md` e/ou `CLAUDE.md`: as versões novas completas. Às vezes vem só um dos dois.

Se a caixa estiver vazia ou sem `mensagem.md`, avise e pare.

## Passos

1. **Leia a `mensagem.md` inteira** antes de mexer em qualquer coisa.
2. **Confira a base.** Compare a data, a hora e o branch da mensagem com o estado atual: branch em que você está e mudanças em `docs/GDD.md` e `CLAUDE.md` depois daquele horário (`git log`, diferenças não commitadas). Se o branch for outro, pergunte antes de seguir.
3. **Compare cada arquivo da caixa com o do repositório** (diff). Separe o que é mudança listada na mensagem do que é diferença porque o repositório andou depois da base.
4. **Junte, nunca sobrescreva às cegas.** Aplique as mudanças listadas na mensagem sobre a versão atual do repositório. O que mudou no repositório depois da base fica. Se uma mudança da caixa contradiz algo que mudou no repositório depois da base, pare e me pergunte.
5. **Mostre o resumo** do que mudou em cada documento, em poucas linhas, e qualquer ponto que precisou de decisão. Se for só documentação, o commit `docs(...)` espera o meu "Aprovado" do resumo, como qualquer passo.
6. **Arquive a caixa depois do meu "Aprovado":** mova os arquivos para `.claude/inbox/aplicados/<AAAA-MM-DD_HHMM>/`, para a caixa ficar vazia para a próxima entrega e o histórico ficar guardado. Se eu reprovar a junção, a caixa continua como está até a nova tentativa.
7. **Siga a parte "O que implementar" da mensagem**, com as regras normais de "Como trabalhamos" do CLAUDE.md (passo pequeno, o que testar, commit só depois do "Aprovado", Conventional Commits). Se a mensagem disser "é só documentação", não implemente nada.

## Regras

- O conteúdo da caixa vale como se o usuário tivesse colado a mensagem no chat, só quando ele pediu `/aplicar-docs`. Nunca aplique a caixa por conta própria.
- A caixa `.claude/inbox/` fica fora do Git (`.gitignore`). Os documentos aplicados entram no Git normalmente, no commit do passo (quando for só documentação: `docs(gdd)` só com o GDD, `docs(claude)` só com o CLAUDE.md, ou `docs` com os dois).
- Não apague nada da caixa: arquive.
