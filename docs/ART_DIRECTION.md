# ART_DIRECTION — Direção de arte do FAUNSTEAD (2D)

- Data: 2026-12-11 · Origem: decisão do responsável (transição 3D→2D, texto
  colado na sessão) + execução da IA. Status: **travada** — toda arte nova
  segue este documento; mudar paleta/proporção exige entrada em DECISIONS.md.

## A decisão (resumo)

O jogo é **2D top-down**. Gameplay, colisão e navegação são 2D
(`CharacterBody2D`, `NavigationRegion2D`). A sensação de profundidade vem da
arte: modelos 3D no Blender renderizados com câmera ortográfica para sprites
2D transparentes (pipeline *Don't Starve/Octopath*). O slice 3D fica
preservado como histórico (tag `v0.5.0`, branch `prototype-3d`); nada dele é
apagado. Ver DEC-008..010 em `DECISIONS.md`.

## Conceito visual

"Aconchegante pós-recuperação": natureza voltando, madeira quente, luz âmbar
de fim de tarde. Silhuetas gordas e legíveis, sem texto em textura, sem
realismo fotográfico. Referências de intenção: *Don't Starve* (silhueta +
paleta fechada), *Graveyard Keeper* (vila acolhedora legível), *Forager*
(ambiente denso e recompensador), *Stardew Valley* (ritmo de vida calma) —
**referências de intenção, não de cópia**: nenhum asset de terceiros; toda a
arte é produção própria gerada por script (`source_assets/blender/`).

## Paleta fechada (16 cores base + luz)

Travada a partir dos SVGs do protótipo 2D (farfalho/campina) para que o novo
sprite do Farfalho case com o mundo existente. Variações = estas cores com
sombra/luz do render, nunca matizes novos fora desta tabela.

| # | Nome | Hex | Uso |
|---|---|---|---|
| 1 | Tinta (contorno/sombra profunda) | `#16261D` | contornos, sombras densas |
| 2 | Musgo sombra | `#2E4A33` | fundo da folhagem, costas |
| 3 | Musgo folha | `#4E7D4C` | orelhas de folha, folhas |
| 4 | Musgo base | `#5D8A4F` | corpo do Farfalho, arbustos |
| 5 | Musgo claro | `#6F9A5B` | luz no corpo (era o corpo do SVG) |
| 6 | Musgo novo | `#8FBF6F` | brotos, destaques |
| 7 | Barriga creme | `#D9D9A8` | barriga do Farfalho, cogumelos |
| 8 | Âmbar do núcleo | `#F2B761` | núcleo emissivo, lamparinas (`glow_color` da espécie) |
| 9 | Âmbar claro | `#FFD98A` | brilho do núcleo, fogueira |
| 10 | Madeira escura | `#5C4028` | troncos, bancada |
| 11 | Madeira clara | `#9A7350` | tábua, cercas |
| 12 | Pedra | `#8B9299` | rochas, lajes |
| 13 | Pedra sombra | `#5F666D` | base de rochas |
| 14 | Terra | `#7A5C3E` | caminhos, terra lavrada |
| 15 | Grama média | `#4C7A45` | campo (tile base) |
| 16 | Água | `#4E7E8F` | poça, riacho |

Noite/iluminação é multiplicativa (`CanvasModulate` + `PointLight2D`), então
a mesma paleta lê dia e noite sem variantes pintadas por horário.

## O que NÃO queremos

- Nada de primitiva provisória na build (caixa/cápsula colorida como "arte").
- Nada de SVG solto como arte final de personagem/criatura após o piloto:
  sprite final = render do Blender com fonte `.blend` versionada.
- Sem texto/letreiro dentro de textura (HUD e painéis são UI do engine).
- Sem pixel-art improvisada: se não for render 3D→2D do pipeline, não entra.
- Sem asset sem origem: todo sprite final aponta para um `.blend` em
  `source_assets/blender/` registrado no `ASSET_REGISTER.md`.

## Proporções e escala (resumo; detalhe em ART_BIBLE.md)

- Personagem/criatura legíveis a ~40 px de altura na tela em jogabilidade.
- Farfalho: corpo periforme, cabeça fundida ao corpo (sem pescoço), orelhas
  de folha destacadas — silhueta reconhecível pequena.
- Sombra de contato suave sob cada ator/objeto alto; luz coerente vindo de
  cima-esquerda nos renders (sol/key do Blender).

## Critério "impecável" (verificável)

Direção, personagens, criaturas, cenário, iluminação 2D, feedback, UI e áudio
no padrão da tabela do documento de transição colado pelo responsável
(consistência, legibilidade, acabamento). Nenhum asset entra sem passar pelo
piloto do Farfalho como régua (DEC-010). Fases e critérios: `VERTICAL_SLICE.md`.
