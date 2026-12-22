# Prompts dos personagens (PixelLab e Retro Diffusion)

Parte do [GDD](../GDD.md). Seções citadas entre aspas que não estão neste arquivo ficam no GDD.

**Situação (22/12/2026):** os prompts do **Lobo** continuam valendo. Os da **Kaya** são da versão adulta, substituída pelo estilo compacto, e ficam como histórico. O processo atual está em [processo dos sprites](processo-de-sprites.md).

No PixelLab, a descrição vai no campo Character Description; tamanho, câmera e contorno ficam nos outros campos (ver Guia de estilo).

## Kaya (versão adulta, histórico)

**PixelLab** (tela de 80×80, proporção adulta; versão de dez/2026 que substitui a de 64×64):

```text
A young female prehistoric hunter with realistic, adult proportions: about six heads tall, long legs, slim but athletic build, a small head relative to her body. She wears a shaggy brown fur cloak draped over her shoulders, with a lighter cream-colored fur trim along the edges, a simple tan leather tunic tied with a rope belt, a moss green cloth sash across her chest, and dark brown leather wraps around her forearms and shins. Bare feet. Long dark brown hair tied back in a ponytail with a leather strap. White and ochre tribal face paint: two horizontal stripes across each cheek. She holds a long wooden spear with a sharp chipped grey stone tip, held upright in her right hand, taller than her. Earthy color palette: browns, ochre, tan and moss green accents, with the white face paint and the cream fur trim as the brightest details. Determined expression. Clean, readable silhouette where the long spear, the ponytail and the cloak stand out. Pixel art with a dark outline and light coming from the top-left.
```

**Ataque de assinatura, estocada (PixelLab, Custom, 4 a 6 quadros).** Começar por uma diagonal lateral (south-east) e conferir antes de gerar as outras direções.

```text
quick spear thrust in the direction she is facing: she shifts her weight forward, lowers the spear and thrusts it straight ahead with a sharp jab, then pulls it back and returns to her starting stance, holding the spear upright in her right hand. Head and body keep facing the same direction and never turn toward the camera; feet stay in place. Ending in the same pose it started.
```

**Retro Diffusion** (o prompt descreve só o personagem; tamanho 64×64 nos campos de largura e altura, um estilo de asset como Game Asset, e movimento só na aba Advanced Animations):

```text
A young female prehistoric hunter standing still and facing forward, seen from above at a high top-down angle, full body. Lean but sturdy build with a slightly large head. Shaggy brown fur cloak with a thick cream-colored fur collar and trim, tan leather top with a rope belt, moss green leather skirt, dark brown leather wraps on forearms and shins, bare feet. Long dark brown hair in a high ponytail tied with a leather strap. White face paint stripes across her cheeks, determined expression. She holds a long wooden spear with a grey chipped stone tip upright in her right hand, taller than her. Colors: browns, tan, cream and moss green. Plain background.
```

## Lobo

**PixelLab** (tela de **56×56 a 64×64**, para o lobo ficar com o dorso na altura do quadril da Kaya de 80, com o mesmo tamanho de pixel; High Top-Down, Black outline, 8 direções; ver "Escala e legibilidade"). O lobo antigo foi gerado em 64×64 ao lado da Kaya antiga de 64 e ficou grande demais (ver [testes de arte](testes-de-arte.md)); o atual, de 17/12, tem 56×56:

```text
A lean, hungry prehistoric wolf on four legs, realistic proportions. Shaggy grey-brown fur, with a darker stripe along the back and a light cream-grey muzzle, chest and belly. Thick ruff of fur around the neck. Glowing yellow eyes, bared white fangs, ears pinned back. Low, hunched, aggressive stance, ready to pounce. Long bushy tail. Colors: greys, browns and cream, with the yellow eyes as the brightest detail. Clean, readable silhouette.
```

**Ataque (PixelLab, Custom, 4 a 6 quadros).** Antes, conferir se há um ataque pronto em Templates → Combat para o modelo "dog".

```text
quick lunge attack in the direction the wolf is facing: it crouches slightly, then lunges forward a short distance with a sharp forward thrust of the head and neck as if biting, then pulls back to its starting stance. The head always keeps pointing in the facing direction and never turns toward the camera; the open mouth and fangs are only visible when the viewing angle naturally shows the face. Body stays low, tail stiff behind, ending in the same pose it started.
```

Nas direções de costas (north, north-east, north-west), se ele insistir em mostrar o rosto, acrescentar no começo: `seen from behind, back of the head and ears toward the camera,`

**Morte (PixelLab, Custom, 4 a 6 quadros, só 2 ou 4 direções, começando por east e west):**

```text
the wolf is hit and dies: its legs give out and it falls over onto its side in place, without turning or moving forward, ending lying flat on the ground on its side, completely motionless, legs limp, head resting on the ground
```

**Plano B da morte:** um state do lobo deitado de lado, morto (`lying dead on its side on the ground, motionless, legs limp, eyes closed`), e o código faz a transição: flash do golpe, tombo rápido para a pose deitada, achatamento e estouro em partículas.

## Lições para prompts de animação

- Descreva o **movimento do corpo**, não detalhes que só aparecem de certos ângulos (boca, rosto). Se o prompt exige um detalhe, a IA gira o personagem para mostrá-lo.
- Uma ação principal por animação. Muitas ações numa animação curta fazem a IA cumprir metade e improvisar o resto.
- Proíba explicitamente o que não pode acontecer: "in place", "without turning", "never turns toward the camera".
- Animações que emendam com outras (ataque, idle) terminam na mesma pose do início ("ending in the same pose it started"). Animações finais (morte) terminam numa pose parada e limpa.
- Gere uma direção primeiro e confira antes de gerar as outras; para quedas e ataques, as direções laterais costumam funcionar melhor.
