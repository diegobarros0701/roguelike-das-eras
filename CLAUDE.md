# Roguelike das Eras — instruções para o Claude Code

## Sobre o projeto

Roguelike de sobrevivência contra hordas (estilo Vampire Survivors / Death Must Die) para PC, com a temática de Eras: o jogador atravessa eras da humanidade (Pedra, Fogo, Metal, Pólvora, Tecnologia...), cada uma com armas, passivas e inimigos próprios, e combina habilidades de eras diferentes em fusões.

- **O design completo está em `docs/GDD.md`.** Ele é a fonte da verdade para regras, números e escopo. Leia a seção relevante antes de implementar qualquer sistema.
- **Fase atual: protótipo.** O único objetivo é responder "trocar de era e combinar habilidades é divertido?". O escopo está em `docs/GDD.md`, nas seções "Escopo do MVP" e "Conteúdo do protótipo". Não implemente nada que esteja em "Fica de fora por enquanto" sem eu pedir.

## Sobre mim

- Sou desenvolvedor web e é meu primeiro projeto sério de jogo. Já brinquei com Unity e Godot há anos, mas não domino nenhum dos dois.
- Explique decisões específicas de Godot (nós, cenas, sinais, recursos) em poucas linhas quando aparecerem pela primeira vez. Não precisa explicar programação em geral.
- Respostas em português.

## Engine e convenções

- **Godot 4** (versão estável mais recente), **2D**, **GDScript**.
- **Código todo em inglês:** nomes de variáveis, funções, classes, nós, cenas, arquivos, sinais e comentários. (As conversas comigo continuam em português.)
- **Tipagem forte em tudo:** variáveis, constantes, parâmetros, retornos, arrays e dicionários tipados (`var speed: float = 120.0`, `func take_damage(amount: int) -> void`, `var enemies: Array[Enemy] = []`, `var offsets: Dictionary[StringName, Vector2] = {}`). `:=` é aceito quando o tipo é óbvio pela expressão. Nada de `Variant` implícito: o projeto trata declaração sem tipo e acesso inseguro como **erro** (Project Settings → `debug/gdscript/warnings`), então código sem tipo nem abre.
- Nomes: `snake_case` para arquivos, variáveis e funções; `PascalCase` para `class_name` e nomes de nós.
- Uma cena por entidade (jogador, inimigo, arma, projétil, pickup de XP). Comunicação entre sistemas por **sinais**, evitando referências diretas entre cenas distantes. Sinais globais ficam no autoload `Events` (`scripts/events.gd`), um barramento de sinais.
- **Dados fora do código.** Dano, vida, velocidade, recarga, níveis de armas, ondas de inimigos e eras ficam em **Resources** (`.tres`) com scripts `class_name` próprios (`WeaponData`, `PassiveData`, `EnemyData`, `EraData`). Eu ajusto o balanceamento editando esses arquivos, sem mexer em código.
- Nada de assets pagos. Onde ainda não houver sprite, use formas simples (círculos, quadrados coloridos, `Polygon2D`) como placeholder.

## Idiomas (i18n)

- O jogo terá inglês, português (Brasil), espanhol, chinês (simplificado), japonês e coreano. **Por enquanto, só o inglês é preenchido**, mas a estrutura de tradução existe desde o primeiro texto.
- Nenhum texto visível ao jogador fica escrito no código, nas cenas ou nos `.tres`: só **chaves de tradução** em `UPPER_SNAKE_CASE` (`WEAPON_SPEAR_NAME`, `UI_LEVEL_UP_TITLE`). O texto vem de `tr()` ou da tradução automática dos nós de UI do Godot.
- As traduções ficam numa planilha CSV em `localization/translations.csv`, com as colunas `keys,en,pt_BR,es,zh_CN,ja,ko`, registrada em Project Settings → Localization. Os textos longos da wiki ficam à parte, em `localization/wiki.csv` (mesmas colunas). Ao criar uma chave, preencha `en` e deixe as outras colunas vazias.
- Textos com números usam placeholders (`tr("UI_LEVEL").format({"level": level})`), nunca concatenação, porque a ordem das palavras muda entre idiomas.
- Quando houver UI com texto: a fonte precisa cobrir chinês, japonês e coreano (por exemplo, uma fonte gratuita da família Noto com fallback CJK), e os layouts não devem ter largura fixa para o texto.

## Rodando o Godot (ambiente: tudo no Windows)

- O Claude Code roda no Windows (app desktop, com PowerShell e Git Bash). O projeto fica em `C:\Users\Diego Barros\Documents\Godot\Projects\roguelike-das-eras`.
- Executável do Godot 4.8: `C:\Godot\Godot_v4.8-stable_win64_console.exe` (no Git Bash: `/c/Godot/Godot_v4.8-stable_win64_console.exe`). Use sempre a versão `_console.exe`, que imprime a saída no terminal. O editor usa a versão sem `_console`, na mesma pasta.
- Depois de cada mudança, verifique se o projeto abre sem erros de script, rodando o Godot pela linha de comando (por exemplo, `--headless` para checagens rápidas), e leia o log antes de me pedir para testar.
  - `--check-only --script` e scripts rodados com `-s` **não carregam autoloads** (como `Events`) e acusam falsos erros. Para checar de verdade, rode o jogo: `--headless --path . --quit-after 300`. Para medir desempenho ou tirar capturas, rode uma cena temporária (`--path . res://cena.tscn`), que carrega os autoloads, e apague-a depois.
- Use uma única instalação do Godot para o projeto (esta), para não bagunçar a pasta de cache `.godot/`.
- Git pelo Git for Windows (não pelo WSL), para não alternar dois Gits no mesmo repositório. O `.gitattributes` com `* text=auto eol=lf` mantém os fins de linha consistentes.
- `.gitignore`: ignore a pasta `.godot/` (cache que o Godot recria) e os `*.translation` (gerados pelo Godot a partir dos CSV de `localization/`; versionados, eles mudavam a cada troca de branch e travavam o `git switch`). Os arquivos `.import` ao lado dos PNGs e dos CSV devem ser commitados.
- Para o teste de jogabilidade, sou eu quem joga: diga o que testar e o que esperar.

## Estrutura de pastas

```
res://
  assets/
    sprites/
      characters/Kaya/      # export do PixelLab: metadata.json + Base/ (rotations, animations)
      enemies/Wolf/
    audio/
  data/                     # Resources .tres: weapons/, passives/, enemies/, eras/, wiki/; codex.tres (catálogo)
  scenes/
    player/  enemies/  weapons/  pickups/  ui/  levels/
  scripts/                  # scripts compartilhados e autoloads
  localization/             # translations.csv e wiki.csv (chaves + colunas por idioma)
docs/
  GDD.md
CHANGELOG.md                # mudanças por versão, para os jogadores (ver "Versões")
```

## Como trabalhamos

1. **Um passo pequeno e jogável por vez.** Ao terminar cada passo, o jogo precisa abrir e rodar. Diga exatamente o que eu devo testar e o que esperar.
2. **Um passo só termina quando eu escrever explicitamente "Aprovado".** Elogios ou comentários ("ficou bom", "muito bom") não encerram o passo. Não avance para o próximo antes disso.
3. **Commit no Git só depois do "Aprovado"**, com mensagem curta **em inglês** no padrão **Conventional Commits** (`tipo(escopo): descrição`, com a descrição no imperativo e em minúsculas, sem ponto final).
   - Tipos: `feat` (algo novo no jogo), `fix` (correção), `refactor` (código sem mudar o comportamento), `perf` (desempenho), `docs` (GDD, CLAUDE.md, wiki só de texto), `chore` (configuração, skills, `.gitignore`), `style` (formatação), `test`, `build`, `revert`. Arte e áudio novos entram como `feat`, com o escopo de quem ganhou o asset (ex.: `feat(kaya): add thrust animation`).
   - Escopo: o sistema ou a arma afetada, em inglês e minúsculas (`laser`, `orbital`, `sling`, `era`, `portal`, `wiki`, `i18n`, `hud`, `enemies`, `skills`). Ex.: `feat(orbital): add torch variant`, `fix(sling): read aim once at spin start`, `docs(gdd): add orbital strike sheet`.
   - Mudança que quebra algo já existente (save, dados, `id` estável): `!` depois do tipo e um rodapé `BREAKING CHANGE:` explicando.
   - Vale também para os commits nos branches de experimento.
4. **Antes de decisões de arquitetura grandes** (por exemplo: física vs. colisão manual para centenas de inimigos), apresente as opções em poucas linhas e pergunte.
5. **Se uma regra de design mudar durante o desenvolvimento**, atualize `docs/GDD.md` no mesmo passo, para o documento e o código não divergirem. **Mecânica nova que o jogador precisa entender ganha (ou atualiza) o seu artigo da wiki no mesmo passo.**
6. **Efeitos e sons:** cada arma só é aprovada com os efeitos visuais (VFX) feitos. Os sons (SFX) entram quando eu fornecer os arquivos; até lá, deixe o ponto de disparo do som pronto no código. Sons precisam de limite de quantos tocam ao mesmo tempo.
7. **Código, sprite ou animação:** por padrão, efeitos, projéteis e formas simples são feitos por código (regra e "teste do quadrado" em "Código, sprite ou animação" no GDD). Quando algo novo precisar de sprite ou animação para ser reconhecível, não improvise um desenho detalhado por código: avise, use um placeholder simples e deixe o ponto de troca pronto para quando o asset chegar do PixelLab.
8. **Banco de ideias:** ideias do "Banco de ideias" do GDD não são implementadas sem pedido explícito, exceto as marcadas para o protótipo.
9. **Mantenha o `CLAUDE.md` e o `docs/GDD.md` em dia.** Ao notar que algo neles ficou desatualizado (arquivos, ambiente, números), corrija direto quando for fato verificável; quando for decisão de design, recomende a mudança e pergunte. As atualizações que vêm do planejamento chegam pela caixa `_inbox/`, na raiz do projeto, e são aplicadas com a skill `aplicar-docs` quando eu pedir `/aplicar-docs`.

## Versões (Semantic Versioning)

O jogo segue o **Semantic Versioning** (`MAIOR.MENOR.CORREÇÃO`), adaptado a um jogo.

- **Fonte única do número:** Project Settings → Application → Config → **Version** (`application/config/version` no `project.godot`). Nada mais guarda o número à mão: o jogo lê dali (`ProjectSettings.get_setting("application/config/version")`) e o export do Windows usa o mesmo valor na versão do `.exe`.
- **Onde aparece:** sempre visível, pequeno no canto inferior direito da tela (`VersionLabel` do HUD, lido por `GameVersion`), e na primeira linha do overlay de debug.
- **Até o lançamento, a versão fica em `0.x.y`.** O lançamento (Early Access ou 1.0, decidido no roadmap do GDD) é a `1.0.0`.
- **Quando sai uma versão nova:** quando eu aprovar um passo, ou quando eu pedir. Não é a cada commit. O número novo vem dos commits desde a última tag (por isso o Conventional Commits):
  - algum `feat` → sobe o **MENOR** e zera a correção (`0.3.2` → `0.4.0`);
  - só `fix`, `perf`, `refactor` e afins → sobe a **CORREÇÃO** (`0.4.0` → `0.4.1`);
  - mudança que quebra algo (`!` ou `BREAKING CHANGE:`, como save ou progressão incompatível): depois da `1.0.0`, sobe o **MAIOR**; antes dela, sobe o MENOR, como manda o SemVer para versões `0.x`.
  - Só `docs` ou `chore` não geram versão nova.
- **Como fazer a versão:** no `master`, atualize o número no `project.godot` e o `CHANGELOG.md`, faça o commit `chore(release): vX.Y.Z` e crie a tag anotada `vX.Y.Z` nesse commit. Me mostre o número e o trecho do changelog antes de criar a tag.
- **`CHANGELOG.md`** na raiz, em inglês (é o que vira nota de atualização para os jogadores), com a versão mais nova no topo, a data e as seções `Added` (vindas de `feat`), `Changed`, `Fixed` (de `fix`) e `Removed`, escritas para o jogador entender, não copiadas do commit.
- **Branches de experimento nunca recebem versão nem tag.** Só o `master`.
- **Fim de cada fase do roadmap:** a versão que fecha a fase fica registrada no "Roadmap" do GDD.

## Ordem do protótipo

1. Personagem se movendo (WASD) com câmera seguindo, chão isométrico simples
2. Inimigos que nascem fora da tela e perseguem o jogador; colisão e dano; morte do jogador
3. Uma arma automática (a Lança)
4. XP que cai dos inimigos, barra de XP, level up com escolha de 1 entre 3
5. Funda (feito), troca de era por portal (Pedra -> Tecnologia, portal por tempo, sem chefe) seguindo "Transição de era" no GDD (portal com zona de proteção, prazo com colapso, onda temporal, calma na chegada), o Laser (feito; feixe de raio elétrico, escolhido entre três variações em branches `laser/*`) e o Zenith (feito; antes chamado de Ataque orbital; arma de área da Tecnologia, no lugar do Pulso EMP; variação maçarico, escolhida entre duas em branches `orbital/*`). Decidido para este passo:
   - **Controle central da velocidade do jogo:** cada efeito (micro-pausa, câmera lenta da transição, pausa do level up) pede a velocidade que quer, e o jogo aplica a combinação dos pedidos ativos. Quando um termina, a velocidade volta para a dos que continuam ativos, nunca direto para 100%. Feito: `GameSpeed` (`scripts/game_speed.gd`, estático).
   - **Terceiro caminho de remoção de inimigos:** além de `kill()` (morte com XP) e `despawn()` (some na hora, sem efeito), um caminho que desfaz o inimigo em partículas **sem XP**, para a onda temporal. Feito: `EnemyManager.dissolve()`.
6. Fusão (qual fusão da Lança vem primeiro está em "Perguntas em aberto" no GDD; até a decisão, o texto abaixo descreve a Lança de plasma): Lança + Laser no nível 6 viram a Lança de plasma e liberam um espaço, seguindo as "Regras de fusão" do GDD (carta de fusão no level up, que pode ser adiada; momento da fusão; 3 níveis próprios; visual misturando as eras). Guarde as receitas como (arma A, arma B, era em que a fusão acontece) → resultado, mesmo que no protótipo cada par tenha um único resultado: isso deixa pronta a ideia "fusão depende da era" do Banco de ideias.
7. Tela de resultado e reiniciar

Também no núcleo, quando a animação de estocada da Kaya chegar do PixelLab: o **ataque de assinatura** (ver "Arma de assinatura e ataque de assinatura" no GDD). Antes de implementar, proponha a estrutura de dados (por exemplo, o personagem define a arma de assinatura e o nome da animação de ataque).

8. Depois do núcleo validado: as outras armas, passivas e inimigos das duas eras, e os chefes abrindo o portal (ver "Escopo do MVP" no GDD)

## Câmera e visão

- Visão **isométrica com câmera alta**, como em Death Must Die, Hades e Path of Exile.
- O chão usa `TileMapLayer` com tiles isométricos (losango 2:1). No começo pode ser uma grade simples desenhada por código ou tiles placeholder.
- O movimento do jogador é livre (8 direções pelo teclado); o sprite mostra a direção mais próxima entre as disponíveis.
- O ordenamento de profundidade usa `y_sort_enabled`, para personagens mais abaixo na tela aparecerem na frente.
- Resolução base de 960×540 (antes, 640×360) com escala inteira (`window/stretch/scale_mode = integer`, aspecto `expand`): a janela amplia os pixels 2x, 3x... e mostra mais mundo quando sobra espaço. A janela abre maximizada.
  - **Decidido em dez/2026: a base é 960×540 e os personagens humanos, sprites de 80×80 com proporção adulta** (regras e tabela de tamanhos em "Escala e legibilidade" no GDD). A "Migração de escala" do GDD já foi aplicada (distâncias ligadas à tela e HUD ×1,5; distâncias e velocidades ligadas aos personagens ×1,25; inteiros de até 2 px ficam iguais). A Kaya de 80 já está no jogo; falta o lobo novo, e o raio do corpo dele é medido no sprite novo. Número novo que dependa do tamanho segue a mesma regra. Nunca acerte o tamanho de um sprite com escala no Godot: cada um é gerado no tamanho certo.

## Sprites (gerados no PixelLab)

- Pixel art: em Project Settings, `rendering/textures/canvas_textures/default_texture_filter = Nearest`. Use escala inteira na tela (2x, 3x...) para os pixels não deformarem. **Não** ative `rendering/2d/snap/snap_2d_transforms_to_pixel`: com a escala inteira ele arredonda as posições para o pixel do jogo (degraus de 2–3 px na tela), e o movimento em diagonal fica tremido/borrado.
- Os arquivos vêm do export do PixelLab, cada personagem com um `metadata.json` que lista todas as poses e quadros. Leia o `metadata.json` em vez de supor nomes ou quantidades. Mantenha a estrutura de pastas do export como veio; não renomeie nem reorganize os arquivos.
- **Como o PixelLab organiza:** personagem → *states* (versões visuais, listadas em `"states"` no metadata) → rotações e animações de cada state.
  - A pasta `Base/` é o **state-base** do personagem. O código deve pegar o nome do state (`"folder"`) no metadata, não fixar "Base" no código.
  - As `rotations/` do state são poses estáticas de referência (uma por direção, no tamanho da tela do personagem: 80×80 na Kaya). As animações ficam em `animations/<Nome>/<direção>/frame_NNN.png`.
  - Os nomes das animações podem ser renomeados por mim no export (pasta e `metadata.json` juntos), como foi feito com `Idle`. O código lê os nomes do metadata e liga cada estado do jogo (parado, em movimento) a um nome de animação num único lugar.
  - Futuramente pode haver mais states (por exemplo, a Kaya com visual de outra era). Cada state terá o mesmo conjunto de animações; trocar de state é trocar de conjunto de animações.
- **Kaya** (personagem jogável), em `assets/sprites/characters/Kaya/` (export de 17/12/2026, tela de 80×80, proporção adulta):
  - Parada (`Base/animations/Idle/`): respiração, 8 quadros por direção, 8 direções.
  - Correr (`Base/animations/Running/`): 8 quadros por direção, 8 direções. É a animação de movimento (`move_animation` em `data/characters/kaya.tres`); o export novo não tem `Walking`.
  - Reação ao puxão do portal (`Base/animations/Pull_resist/`): 9 quadros, só south-east (espelhada para o outro lado).
  - Telas das animações: 112×112 em todas as direções.
  - Ataque de assinatura (estocada com a lança): em produção no PixelLab (a estocada do export antigo, de 64, saiu junto com ele). Quando chegar, a habilidade Lança com a Kaya toca essa animação virada para a direção do ataque; até lá, a Lança continua com o efeito atual.
  - O jogo não terá mecânica de correr (velocidade única, como em survivors). O movimento usa a corrida; deixe fácil trocar qual animação é usada para "em movimento".
- **Lobo** (inimigo comum da Pedra), em `assets/sprites/enemies/Wolf/`:
  - Export de 17/12/2026, tela de 56×56 (proporções da escala nova, ao lado da Kaya de 80). Só correr (`Base/animations/Running/`): 8 direções, 8 quadros, telas de 76×76 (68×68 em north e south). O raio do corpo (`body_radius` 10 em `data/enemies/wolf.tres`) foi medido nesse sprite. Não ajuste a escala dele por código sem eu pedir.
  - Morte: o export novo não tem a animação `Death` (a do lobo antigo estava em validação), então o lobo usa a queda feita por código. Quando houver uma animação de morte, ligue em `death_animation` de `data/enemies/wolf.tres`.
  - Ataque ainda em produção no PixelLab (a primeira tentativa foi reprovada). Até chegar, vale a investida feita por código.
- **Alinhamento:** as telas têm tamanhos diferentes entre rotações e animações (Kaya: 80 e 112; lobo: 56 e 68 a 76), e às vezes entre direções. Alinhe tudo por um ponto fixo nos pés: calcule um offset por animação e direção a partir da linha dos pés (o ponto mais baixo típico dos quadros), e não quadro a quadro, para preservar o balanço natural da passada.
- Animações a **10–12 quadros por segundo** (as prévias do PixelLab rodam mais devagar).
- Direções nos arquivos: `south`, `south-east`, `east`, `north-east`, `north`, `north-west`, `west`, `south-west`. Talvez o jogo use só 4 diagonais no futuro; deixe o código preparado para trocar a quantidade de direções num lugar só.
- Monte as animações com `AnimatedSprite2D` + `SpriteFrames`, uma animação por estado e direção (por exemplo `walk_south_east`).

## Desempenho

O jogo terá muitos monstros e muitas magias ao mesmo tempo. Desde o passo 2:
- movimento de inimigos simples (seguir o jogador em linha reta, sem pathfinding);
- reaproveitar inimigos, projéteis e pickups de XP (pool) em vez de criar e destruir a todo momento;
  - ao reativar um nó do pool, chame `show()` **antes** de mudar a posição e de `reset_physics_interpolation()`: num nó escondido o reset é ignorado, e com a interpolação de física ligada o nó "voa" do lugar antigo até o novo.
- colisão leve. Se o desempenho cair, me avise e proponha alternativas antes de reescrever.
- **Controle das hordas** (regras em "Controle das hordas" no GDD): teto de inimigos vivos nos dados (valor inicial entre 500 e 700; até o controle das hordas ser implementado, continua o `max_alive = 300` de `data/waves/stone_wolves.tres`), reciclagem dos inimigos muito longe fora da tela para uma borda à frente do jogador, e intensidade em dente de serra por era. Ao implementar, proponha como encaixar no `EnemyManager` e nos Resources de onda (`data/waves/`) antes de escrever.

**Arquitetura dos inimigos (decidida no passo 2):** um `EnemyManager` central guarda o estado de todos os inimigos em arrays (posição, tipo, vida) e os move num único loop. Inimigos **não usam física do Godot**. Perguntas de "quem está perto" vão para uma `SpatialGrid` (grade espacial reconstruída a cada passo de física). As cenas `Enemy` são só visuais, num pool.
- **Armas e magias consultam a grade** (`EnemyManager.query_radius` e futuras consultas de linha e "mais próximo"), em vez de usar `Area2D`.
- Os inimigos não bloqueiam o jogador fisicamente: param no corpo dele e causam dano por contato.
- **Multidão:** a separação usa o `crowd_radius` do `EnemyData` (espaço pessoal, elipse 2:1: distâncias medidas com o eixo vertical dobrado), não o `body_radius`, que vale para dano, contato e consultas das armas. No mesmo laço de vizinhos, o inimigo que tem um vizinho à frente (no cone `blocked_cone_degrees` em direção à Kaya) fica bloqueado (`_detour`): anda devagar e dá um passo para o lado oposto ao dos bloqueadores. Os números ficam em `CrowdRules` (`data/crowd.tres`, ligado no `EnemyManager`). A célula da grade cresce sozinha para 2 × o maior `crowd_radius`.
- Caminho futuro, se preciso: desenhar os inimigos em lote (`MultiMesh`) e/ou levar o loop quente para C++ (GDExtension). A lógica de jogo e as armas não mudam.
- **Medição de referência** (RX 6750 XT, 165 Hz): só lobos, 1000 inimigos a 165 FPS (~7 ms de física por passo), 1500 a ~150 FPS, 2000 a ~55 FPS. Com a Lança no nível 6 e ~1000 lobos: 165 FPS, ~8 ms. Lança e Funda no nível 6 com ~1000 lobos: 165 FPS. Com os efeitos visuais da Funda (teste de espetáculo), Funda no nível 6 com ~1000 lobos: média de 163 FPS (mínimo 147), até ~230 partículas vivas; Funda + Lança no nível 6: média de 164 FPS (mínimo 156). Com o retorno visual do combate (passo seguinte), Lança + Funda no nível 6, ~1000 lobos e 200 mortes por segundo (40 a cada 0,2 s): média de 163 FPS (mínimo 148), nenhum quadro acima de 25 ms. Teste extremo, 300 lobos mortos no mesmo quadro a cada segundo: média de 163 FPS, `apply_damage` dos 300 em ~1,2 ms e um quadro de ~15–20 ms logo depois. (O overlay de debug refazia o texto a cada morte: 300 mortes custavam 8 ms; agora ele atualiza uma vez por quadro.) O limite é o loop em GDScript (orçamento de 16,6 ms por passo de física). Lança, Funda e Laser (feixe de raio elétrico) no nível 6 com ~1000 lobos: 165 FPS, pior quadro ~16 ms (só o Laser: 165 FPS, ~15 ms). Com o Zenith (maçarico) no nível 6 e ~1000 lobos: só ele, 165 FPS, com picos isolados de 16–25 ms (provavelmente mortes em massa na área; não investigado); as quatro armas no nível 6, 165 FPS, pior quadro ~14–15 ms. As medições acima são de antes da migração de escala (base 640×360). Depois dela (base 960×540), com ~1000 lobos: as quatro armas no nível 6, 163 FPS, pior quadro ~18 ms; só a Lança no nível 6, 165 FPS, com um pico isolado de ~21 ms. Com o lobo novo de 56 (raio 10), com o editor do Godot aberto ao mesmo tempo: as quatro armas, 147–155 FPS, pior quadro ~18–19 ms; só a Lança, 158 FPS, ~21 ms. Com o espaço pessoal da multidão (branch `crowd/readability`, editor aberto): as quatro armas, 165 FPS, pior quadro ~14 ms (o `master`, medido logo antes nas mesmas condições: 146 FPS, ~19 ms); só a Lança, 165 FPS, ~15 ms. Refaça a medição a cada arma nova.
- Ainda não otimizado: cada quadro de animação é uma textura separada (cerca de 1 draw call por inimigo). Se a renderização pesar, juntar os quadros num atlas.

**Armas (decidido no passo 3):** cada arma é uma cena cujo script estende `Weapon` (`scenes/weapons/weapon.gd`), filha do nó `Weapons` do jogador. A base cuida da recarga e do nível; cada arma implementa `_attack()`. Os números ficam em `WeaponData` (`data/weapons/*.tres`), com uma lista de `WeaponLevel` (um por nível; o nível máximo é o tamanho da lista). As armas acham o `EnemyManager` pelo grupo `EnemyManager.GROUP` e usam `query_radius`, `query_line`, `query_nearest` e `apply_damage`. Os índices de inimigos mudam quando algum morre; para lembrar de um inimigo entre passos, use `id_of(index)`, que é estável. **Projéteis** (Funda e futuros) vão para o `ProjectileManager` (grupo `ProjectileManager.GROUP`, nó `Projectiles` da cena principal): arrays, um loop por passo de física, desenho num único nó interpolado entre os dois últimos passos, acerto no primeiro inimigo tocado e ricochete para o mais próximo. Os campos de `WeaponLevel` são compartilhados entre armas (`amount`, `bounces`, `speed`, `duration`, `hit_interval`...); cada arma usa os que fazem sentido. **Feixes** (Laser) não passam pelo `ProjectileManager`: a arma consulta `query_line` a cada `hit_interval` enquanto o feixe está ligado, com o emissor e o feixe fixos no mundo onde o disparo começou (não acompanham a Kaya) e a direção travada, e desenha emissor e feixe em nós filhos `top_level` (coordenadas do mundo), o do feixe com `z_index` 1 (acima dos personagens); o visual fica em `BeamStyle` (`data/vfx/laser_beam.tres`). **Armas de área** (Zenith) estendem `AreaWeapon` (`scenes/weapons/area_weapon.gd`): o alvo é um ponto do mundo escolhido por `_pick_target()` (por padrão, um inimigo aleatório visível na tela, mirado onde ele vai estar no fim do aviso, por `EnemyManager.predicted_position`); sem alvo, a arma espera sem gastar a recarga (gancho `_has_target()` do `Weapon`). A sequência é aviso → ligado (pulsos de dano a cada `hit_interval` em `query_ground_circle`, a elipse 2:1 do chão) → apagando, e a recarga conta depois dela. Desenha num nó do chão (filho do `GroundEffects`) e num nó do céu (`top_level`, `z_index` 1); o visual fica em `AreaStyle` (`data/vfx/orbital.tres`). Preenchimentos grandes no chão usam pontilhado de pixels (`draw_ground_ellipse_dithered`), nunca cor lisa ou translúcida, para não competir com os personagens. A direção de ataque nunca vem direto do jogador. **Só o ataque de assinatura é mirado** (mouse segurado > ataque automático no mais próximo > direção do olhar; Q liga e desliga o automático dele); as outras armas que atacam numa direção vão sempre no inimigo mais próximo dentro de `Weapon.target_range()`, o menor entre o `auto_aim_range` e o alcance da arma no nível atual (sem inimigo, direção do olhar; o ataque de assinatura no automático usa o mesmo raio), sem mouse nem Q, a não ser que a ficha diga que podem ser miradas (regra em "Mira das armas" no GDD). A direção é lida uma vez, no disparo; só o ataque de assinatura pode relê-la durante o golpe (regra em "Mira das armas" no GDD). Inimigos mortos emitem `Events.enemy_killed`. **Habilidades são efeitos, nunca aparecem na mão do personagem**; a única exceção é o ataque de assinatura (a habilidade da arma de assinatura do personagem, inclusive depois de fundida): o personagem toca uma animação própria e participa do ataque, e o efeito pode sair da arma que ele segura ou de um eco que ele invoca; cada fusão da arma de assinatura pode ter a sua animação. Com outro personagem, a mesma habilidade é conjurada como efeito.

**XP e level up (decidido no passo 4):** as gemas de XP seguem o mesmo padrão dos inimigos: um `XpGemManager` guarda todas em arrays e desenha todas num único nó. O `LevelingSystem` conta o XP, pausa o jogo e mostra a `LevelUpScreen`; as opções vêm do `Codex` (`data/codex.tres`), o catálogo de tudo o que existe no jogo; arma, passiva ou inimigo novo precisa ser adicionado lá. Passivas são `PassiveData` (`data/passives/*.tres`) com um atributo (`Stat`) e o bônus total por nível; o `Player` soma os bônus em `max_health()`, `move_speed()` e `damage_multiplier()`. Toda arma deve usar `damage_of()` para o dano já incluir os bônus.

**Efeitos visuais (teste de espetáculo da Funda):** efeitos só com recursos do Godot, sem arte gerada. O `PixelEffects` (grupo `PixelEffects.GROUP`, nó `Effects` da cena principal) guarda partículas e rachaduras em arrays e desenha tudo num nó só, no mesmo padrão dos gerenciadores. Cada partícula é um quadrado preso à grade de pixels do jogo, com altura própria (cai, quica e para no chão) e desaparecimento em degraus, nunca suave. O que fica no chão (sombras dos projéteis, rachaduras) é desenhado no nó `GroundEffects`, que fica antes de `World` na árvore e por isso aparece embaixo dos personagens. Os parâmetros visuais ficam em `ProjectileStyle` (`data/vfx/*.tres`: giro, pedra, voo, rastro, impacto, ricochete, nível máximo), com rajadas `ParticleBurst` como sub-recursos; nada ali muda o balanceamento. O inimigo atingido pisca em branco (`modulate` acima de 1, vale para todas as armas) e é empurrado pelo recuo da arma (ver "Retorno visual do combate"). A tremida de tela vem de `Events.screen_shake` (`CameraShake` na câmera).

**Retorno visual do combate:** regras e tabela em "Retorno visual do combate" no GDD (intensidade proporcional à importância do evento). Os números ficam em `CombatFeedback` (`data/vfx/combat_feedback.tres`, ligado no `EnemyManager`, no `Player` e no HUD) e, por tipo de inimigo, em `DeathEffect` (`data/vfx/death_*.tres`, campo `death_effect` de `EnemyData`).
- As reações do `Enemy` (flash, pulo, investida, morte) são cronômetros no `_process`, ligado só enquanto há reação ativa: nada de `Tween` por golpe.
- `apply_damage(indices, amount, direction, knockback)`: a direção serve para o recuo e para a queda na morte. O recuo é real (array `_knock` no `EnemyManager`), não só visual.
- `kill()` tira o inimigo dos arrays na hora; o nó visual toca a morte e só volta ao pool ao emitir `death_finished`.
- Números de dano: no `PixelEffects`, com fonte de pixel 3×5 desenhada por código. Acima de 1500 partículas vivas, cada rajada nova emite metade.
- Opções do jogador: `GameSettings` (estático, `user://settings.cfg`: `screen_shake`, `damage_numbers`). A tremida passa por `Events.screen_shake` e já sai multiplicada pela opção; a micro-pausa por `Events.hit_stop`, que o `main.gd` transforma num pedido ao `GameSpeed`.

**Velocidade do jogo (passo 5):** nada mexe direto em `Engine.time_scale` nem em `get_tree().paused`. Tudo passa pelo `GameSpeed`: `request(id, escala)`/`release(id)` para câmera lenta (vale a menor escala pedida), `freeze(id, segundos)` para micro-pausas, e `pause(id)`/`unpause(id)` para o level up e a tela de morte (pausa a árvore; telas com process mode "Always" continuam funcionando). Ao reiniciar a run, `GameSpeed.reset()`.

**Eras (passo 5):** cada era é um `EraData` (`data/eras/*.tres`: id, nome, cores do chão, onda de inimigos). A ordem das eras da run fica em `RunData` (`data/run.tres`). O `EraDirector` (nó da cena principal, grupo `EraDirector.GROUP`) guarda a era atual e o tempo nela e emite `Events.era_changed`; o chão (`IsoGround`), o `EnemySpawner`, o `LevelingSystem` e o overlay de debug escutam o sinal. O `id` da era é o mesmo valor do campo `era` de armas e passivas. O `EraDirector` também abre o portal (`scenes/levels/portal.tscn`, desenhado por código) e cuida do prazo e do colapso (no fim do prazo, puxa a Kaya à força de onde ela estiver); os números são iguais para todas as eras e ficam em `PortalRules` (`data/portal.tres`, ligado no campo `portal` do `RunData`); no `EraData` fica só o visual: a cor das rachaduras da era que está acabando (`collapse_crack_color`) e as cores do portal (`portal_colors`) da era de destino. A transição (entrada, corte, onda temporal, chegada, calma) é uma máquina de estados no `EraDirector` (`Phase`), contada em tempo real; ele esconde e devolve a Kaya (`Player.begin_suck`, `reappear`, `finish_transition`); a entrada é um `FlickerEffect` (`scenes/levels/flicker_effect.gd`), que desmonta o quadro atual da Kaya em pixels do jogo e os recolore pelo brilho com as paletas das eras (sem shader nem reamostragem, então nada gira nem deforma). Há duas entradas, separadas no código (`_swallow(forced)` no `EraDirector`) e nos dados: **voluntária** (encostou no portal; pisca no lugar e corte; grupo "Flicker" do `PortalRules`) e **forçada** (o prazo acabou; fio de energia, animação de reação e arrasto pelo chão até o portal; grupo "Tether"). A reação vem do `CharacterData` (`pull_resist_animation` e afins) e do `Player.pull_resist()`, que escolhe a direção exportada mais próxima ou o espelho dela. Na entrada forçada, o `EraDirector` enquadra a cena com a câmera da Kaya (`Player.camera`, um `CameraShake`): `frame_between` (Kaya e portal), `frame_on` (segue a Kaya no puxão) e `settle` (volta para ela depois do corte); a câmera só desliza, via `offset`, sem zoom, e a tremida soma por cima. O `EraDirector` avisa os outros por sinais: `temporal_wave`/`temporal_wave_finished` (o `IsoGround` revela o chão novo num círculo, o `EnemyManager` desfaz os inimigos, o `TemporalWaveView` desenha o anel), `spawning_paused`, `screen_flash` e `era_arrived` (título e cor de destaque do HUD; gancho da música). Sons: `Events.sound_requested(id, posição)` é o ponto de disparo; ainda não há tocador. A zona de proteção é uma zona de repulsão do `EnemyManager` (`set_repel_zone`, ligada por `Events.portal_opened`/`portal_closed`), calculada no mesmo loop que move os inimigos. Inimigo sem sprite (campo `sprite_metadata_path` vazio) é desenhado como forma provisória com as cores do grupo "Placeholder" do `EnemyData`, com as mesmas reações dos outros.
- HUD: `HealthBar` (barra de vida desenhada por código) e `PortalIndicator` (seta na borda apontando para o portal fora da tela, desenhada em pixels por código; escuta `Events.portal_opened`, que traz as cores do portal, `portal_countdown` e `portal_closed`; números no grupo "Indicator" do `PortalRules`). Não há vinheta vermelha: foi testada e removida.

**Wiki (decidido no passo 5):** artigos de regras são `WikiArticle` (`data/wiki/articles/*.tres`: id, categoria, ordem, chaves de título e texto, ids relacionados), listados em `data/wiki/wiki.tres` (`WikiData`), com os textos em `localization/wiki.csv`. **Números e teclas nunca vão escritos no texto:** use placeholders (`{weapon_slots}`, `{key_auto_aim}`) e adicione o valor em `WikiData.facts()`, lido dos `.tres` e do InputMap. Weapon/Passive/EnemyData têm `id` estável (não mudar depois de lançado) e `lore_key` opcional. Em builds de debug, a cena principal roda `WikiData.validate()` ao abrir e acusa no log id repetido, link quebrado, texto faltando ou placeholder sem valor. Ainda não há tela da wiki.

**Ferramentas de debug** (só em builds de debug): overlay com versão, FPS, inimigos, abates, vida, nível das armas, era e velocidade, e embaixo **todas as opções de debug como botões clicáveis**; **Esc** pausa o jogo e abre um menu com os mesmos botões (`DebugMenu`; Esc de novo fecha e despausa). As opções são uma lista única de `DebugCommand` montada no `main.gd`, usada pelas teclas, pelos botões e pelo menu: opção nova entra ali. Uma delas, só por botão, é **atacar sem inimigos** (`Weapon.debug_fire_without_enemies`, sobrevive ao reinício): armas que esperam um inimigo na tela (as de área) atacam um ponto aleatório da tela. Outra, também só por botão, é a **resolução base** (`DebugResolution`): alterna entre 960×540 (a base), 640×360 (a antiga) e 800×450 na hora, sem reiniciar a run, mantendo a escala inteira e o aspecto `expand`; é só para comparar o tamanho dos personagens e quanto mundo aparece, e o overlay mostra a base, a escala e o tamanho visível. Nenhum número do jogo muda com ela. Teclas: F1 liga/desliga o nascimento normal de inimigos (sobrevive ao reinício; o F2 continua funcionando); F2 faz nascer 500 inimigos da era atual (ignora de propósito o teto de inimigos vivos: é teste de estresse); F3 liga/desliga god mode; F4 sobe um nível de todas as armas; F6 ganha o XP que falta para o próximo nível; F7 liga/desliga os números de dano; F11 troca a intensidade da tremida (desligada, 50%, 100%, 150%; não é F8 porque, rodando pelo editor, F8 é o atalho de parar o jogo); F9 pula para a próxima era na hora (troca seca, sem portal nem efeitos); F10 abre o portal na hora; R reinicia a run a qualquer momento; P pausa e despausa (as duas funcionam mesmo com o jogo pausado); - e + (também no teclado numérico) mudam a velocidade de tudo (0,1x, 0,25x, 0,5x, 1x, 2x; `GameSpeed.debug_scale`, que vale também para o que conta tempo real e sobrevive ao reinício).
