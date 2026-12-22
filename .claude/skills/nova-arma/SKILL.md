---
name: nova-arma
description: Checklist para implementar uma arma (habilidade) nova ou refazer uma existente no Roguelike das Eras, dos dados ao VFX, sons, wiki e medição de desempenho. Use sempre que for criar ou reformular uma arma.
---

# Nova arma

Siga este checklist ao criar uma arma nova ou ao refazer uma existente. A arquitetura citada está no `CLAUDE.md` (parágrafos "Armas", "Efeitos visuais" e "Retorno visual do combate"); o design está no `docs/GDD.md` e na ficha da arma, em `docs/armas/<arma>.md`.

## 0. Antes de escrever código

- **A arma tem ficha?** Procure em `docs/armas/<arma>.md` uma ficha no formato da Funda e do Laser: níveis (tabela), aparição, ataque, impacto, progressão até o nível 6, paleta da era e sons. Se só existe a linha da tabela "Armas" do GDD, **pare e me peça a ficha**. Arma nova ganha arquivo próprio em `docs/armas/` e uma linha na tabela "Fichas das armas" do GDD. Não invente o visual: é onde mora a diversão, e ele é decidido no planejamento.
- **Teste do quadrado** ("Código, sprite ou animação" no GDD): se a forma precisa ser reconhecível (drone, clava conjurada), não desenhe um detalhe complexo por código. Avise, use um placeholder simples e deixe o ponto de troca pronto para o asset do PixelLab.
- **Ataque de assinatura?** Se a arma for a arma de assinatura de algum personagem, siga também "Arma de assinatura e ataque de assinatura" no GDD.
- **Fusão:** veja em "Regras de fusão" e na tabela de fusões se a arma tem parceiro. Ela precisa de um `id` estável para as receitas.

## 1. Dados

- `WeaponData` em `data/weapons/<id>.tres`: `id` estável (nunca muda depois de lançado), era de origem, chaves de nome e descrição, `lore_key` opcional, `knockback` (ver "Recuo" no GDD) e a lista de `WeaponLevel`, um por nível, com os valores da tabela da ficha.
- Use os campos compartilhados de `WeaponLevel` (`amount`, `bounces`, `speed`, `duration`, `hit_interval`...). Só crie um campo novo se nenhum servir, e diga qual criou.
- Parâmetros só visuais ficam num resource de estilo em `data/vfx/` (como `ProjectileStyle` e `BeamStyle`), nunca no `WeaponData`: nada visual muda o balanceamento.

## 2. Cena e script

- `scenes/weapons/<id>.tscn`, com script que estende `Weapon` e implementa `_attack()`.
- **Direção:** leia `Weapon.attack_direction()` **uma vez, no disparo**. A habilidade não acompanha a mira durante o ataque, a não ser que a ficha diga isso explicitamente (regra em "Mira das armas" no GDD). Só o ataque de assinatura pode reler a direção durante o golpe.
- **Dano:** sempre por `damage_of()`, para incluir as passivas.
- **Alvos:** pela grade do `EnemyManager` (`query_radius`, `query_line`, `query_nearest`, `apply_damage`), nunca `Area2D`. Para lembrar de um inimigo entre passos, use `id_of(index)`.
- **Projéteis** vão para o `ProjectileManager`. **Feixes** seguem o padrão do Laser. Outro tipo (área, órbita): proponha a estrutura antes de escrever.
- **Habilidades nunca aparecem na mão do personagem.** São ecos conjurados ao lado dele (a única exceção é o ataque de assinatura: ver "Arma de assinatura e ataque de assinatura" no GDD).

## 3. Catálogo e textos

- Registre a arma no `Codex` (`data/codex.tres`), senão ela não aparece no level up.
- Chaves de tradução em `localization/translations.csv` (`WEAPON_<ID>_NAME`, descrição e o que mais a UI mostrar): preencha `en` e deixe as outras colunas vazias. Números por placeholder, nunca concatenados.

## 4. Wiki

- A página do item é montada a partir do catálogo. Quando houver a tela da wiki, confira se nome, era e efeito por nível aparecem; por enquanto, confira o `id`, as chaves de tradução e a `lore_key`.
- Se a arma traz uma **mecânica nova** que o jogador precisa entender (atordoamento, órbita, queimadura), crie ou atualize o artigo em `data/wiki/articles/` e `localization/wiki.csv`, com números e teclas por placeholder em `WikiData.facts()`.
- Rode o jogo em debug e confira no log que `WikiData.validate()` não acusou nada.

## 5. Efeitos visuais

- No padrão do teste de espetáculo da Funda: tudo em blocos do tamanho do pixel do jogo, desaparecimento em degraus, partículas pelo `PixelEffects`, o que fica no chão pelo `GroundEffects`.
- Paleta da era da arma (Pedra: cinzas, marrons e ocre; Tecnologia: ciano, magenta e branco).
- Retorno do combate: o inimigo pisca em branco (padrão de todas as armas). Golpes comuns **nunca** tremem a tela nem pausam o jogo; tremida leve só no clímax do nível 6, se a ficha pedir.
- Cada nível deixa o efeito um pouco maior; o nível 6 é o momento "uau" descrito na ficha.
- A arma só é aprovada com o VFX pronto.

## 6. Sons

- Ponto de disparo para cada som da ficha via `Events.sound_requested(id, posição)`, com ids claros (`laser_charge`, `laser_fire`...).
- Os arquivos entram quando o usuário fornecer; o limite de sons simultâneos vale para todos.

## 7. Verificação antes de pedir teste

- Rode `--headless --path . --quit-after 300` e leia o log (sem erros de script nem avisos da wiki). Essa checagem só carrega as armas com que a Kaya começa: rode também uma cena temporária que equipa a arma e a sobe até o nível 6, lendo o log.
- **Desempenho:** meça a arma no nível 6 com ~1000 lobos, sozinha e junto com as outras armas no nível 6. Atualize a "Medição de referência" no `CLAUDE.md`. Se o pior quadro passar do orçamento, avise e proponha alternativas antes de otimizar.

## 8. Teste e encerramento

- Diga ao usuário exatamente o que testar e o que esperar: como pegar a arma (no level up; F6 dá o XP que falta para o próximo nível), com inimigos (F2) e no nível 6 (F4 cinco vezes). Peça um vídeo com inimigos na tela e outro no nível 6.
- Se algum número ou comportamento mudar durante os ajustes, atualize a ficha (`docs/armas/<arma>.md`) no mesmo passo.
- Commit só depois do "Aprovado", com a mensagem no padrão da regra 3 do `CLAUDE.md` (Conventional Commits, em inglês).
