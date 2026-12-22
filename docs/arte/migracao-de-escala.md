# Migração de escala

Parte do [GDD](../GDD.md). Seções citadas entre aspas que não estão neste arquivo ficam no GDD.

**Migração de escala (aplicada em dez/2026, antes da Kaya de 80 chegar).** A base nova e os sprites novos mudam o tamanho do mundo em pixels: os personagens ficam 1,25x maiores (64 → 80) e a tela 1,5x maior (640 → 960). Os números do GDD e das fichas já são os novos. A regra continua valendo para o que for criado depois:

- **Distâncias ligadas ao tamanho da tela: ×1,5.** Raio do ataque automático (480 px), alcances que atravessam a tela (Laser no nível 6), onde o portal aparece, a folga da câmera no puxão, a tremida de tela, e o HUD e as fontes (para manterem o tamanho físico na tela).
- **Distâncias e velocidades ligadas ao tamanho dos personagens: ×1,25.** Velocidades de movimento (Kaya e inimigos), alcances e áreas das armas, recuo, coleta de XP, zona de proteção do portal, losango do chão, margens que escondem um corpo fora da tela (nascimento e onda temporal), projéteis e efeitos desenhados em pixels. Tamanhos inteiros de até 2 px ficam como estão; a partir de 3 px, ×1,25 arredondado.
- **Teto de inimigos e ritmo dos bandos:** ajustados jogando.
- **Sprites:** a Kaya de 80 entrou no jogo em 17/12 (parada, corrida e reação ao puxão; a estocada ainda está em produção). O lobo novo, de 56×56, entrou no jogo no mesmo dia, com o raio do corpo medido no sprite (10, antes 12). Os sprites do Zenith em teste nos branches `zenith/*` não foram trocados; as áreas novas pedem tamanhos novos (provavelmente gerados em 160 e reduzidos para 120 e 80).
