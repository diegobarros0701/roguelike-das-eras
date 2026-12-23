# Kaya, ataque especial sudeste: rasteira, salto e cravada

- **Base:** boneco de palito. `boneco.gif` mostra o movimento, `boneco.png` é a folha com a mesma grade da spritesheet, e `boneco.json` guarda as juntas em 3D de cada quadro. Para redesenhar: `python art/desenhar_boneco.py art/Kaya/special_south-east`.
- **Cores do boneco:** membros claros = lado direito dela; escuros = lado esquerdo; ponto branco = rosto.
- **Arte:** PixelLab, em 23/12/2026. O esqueleto do boneco gera o movimento e uma segunda passada recupera os detalhes da Kaya.
- **Jogo:** 42 quadros de 144×144, chão na linha 115, 2,85 s. O tempo de cada quadro está no `spritesheet.json`.
- **No ar:** `frame_026` a `frame_032`. O salto já está dentro do quadro.

| Parte | Quadros |
|---|---|
| Preparação | 0 a 7 |
| Rasteira, girando e agachando | 8 a 23 |
| Desenrola e salta | 24 a 30 |
| Desce e crava | 31 a 34 |
| Segura a pose | 35 |
| Volta à guarda | 36 a 41 |

Para fazer as outras direções, este é o ponto de partida: as juntas são 3D, então o mesmo movimento pode ser girado e redesenhado antes de gerar a arte.
