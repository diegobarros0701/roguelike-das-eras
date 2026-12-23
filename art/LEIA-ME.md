# Arquivo de arte

Uma pasta por animação **aprovada e em uso no jogo**, com tudo o que a define: `art/<Personagem>/<animação>_<direção>/`. O jogo não usa nada daqui.

| Arquivo | O que é |
|---|---|
| `spritesheet.png` e `.json` | a folha completa e a receita (feitas pelo `pack_spritesheets.gd` a partir dos quadros do jogo) |
| `animacao.gif` | a animação na velocidade do jogo |
| `boneco.*`, `molde.*` ou `pose_inicial.png` | a base de onde a arte saiu |
| `origem.md` | como foi feita, em poucas linhas |

- **Animação trocada:** a pasta inteira é substituída pela versão nova. Nada da antiga fica.
- **Animação removida do jogo:** a pasta é apagada.
- **Animação em teste:** não entra aqui até ser aprovada.

As versões antigas continuam no histórico do Git.
