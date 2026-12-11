# ART_BIBLE — Regras de execução da arte 2D (render 3D→sprite)

- Data: 2026-12-11 · Companion: `ART_DIRECTION.md`, `PIPELINE_2D.md`.
  Status: **travada no piloto**; ajustes só via DECISIONS.md com motivo.

## Silhueta e forma

- Leitura em 1 segundo: massa principal + 1 traço de identidade (Farfalho =
  corpo de musgo + orelhas de folha + núcleo âmbar no peito).
- Formas arredondadas (blobs/tubos do `blib.py`), zero cubo pelado visível;
  bevel onde houver madeira/pedra.
- Contorno: **sem outline pintado** — a separação vem de sombra/luz do render
  e da sombra de contato no engine. (Os SVGs antigos usavam stroke; os renders
  novos não precisam, e misturar os dois estilos no mesmo ator é proibido.)

## Proporções de referência (Farfalho)

Modelo Blender ~1,0 m de altura total (pés → ponta das orelhas):

| Parte | Regra |
|---|---|
| Corpo | periforme, mais largo embaixo (centro z≈0,40, raio 0,34) |
| Barriga | creme, deslocada para a frente do corpo (−Y Blender) |
| Orelhas | folhas alongadas (escala z 1,25), base z≈0,62, inclinadas ±22° |
| Olhos | esferas escuras + brilho; fechados quando "cansado" (pose, não textura) |
| Núcleo | esfera emissiva âmbar no peito z≈0,34 — única fonte de glow |
| Patas | 4 tubos curtos; em caminhada, pares diagonais alternam |

## Luz e sombra (no render)

- Câmera **ortográfica**, fundo transparente (`film_transparent`), Cycles.
- Luz-chave acompanha o azimute da câmera (sol + fill), elevação ~45°,
  coerente entre direções do mesmo asset.
- Sombra projetada **não** é assada no sprite: o engine desenha a sombra de
  contato (`Juice.make_shadow`) sob o ator. Props estáticos altos recebem
  sombra de contato no engine também.
- No engine: `CanvasModulate` para dia/noite; `PointLight2D` para núcleo do
  Farfalho, fogueira e lampiões (Fase 3 do plano de transição).

## Resolução, célula e enquadramento (contrato do sprite)

| Item | Valor travado |
|---|---|
| Célula | **128×128 px**, transparente |
| Render-fonte | 320×320 no Blender, reduzida para a célula (mesma câmera = mesmo enquadramento em todos os frames) |
| Criatura na célula | ~92 px de altura (pés na linha y=112, centro x=64) |
| Pivô no engine | pés na origem do nó → `AnimatedSprite2D.position.y` compensa (centro da célula fica ~48 px·escala acima dos pés) |
| Direções | 3 renders (frente, costas, perfil) × flip horizontal = **4 direções** |
| Ordem das linhas na sheet | linha 0 = frente (down), 1 = costas (up), 2 = perfil (side; flip = outro lado) |
| Colunas | frames da animação, em ordem |
| Arquivo | `assets/sprites/<asset>/<asset>_<anim>.png` (ex.: `farfalho_walk.png`) |

Props estáticos: célula única dimensionada pelo asset (árvore 192×256,
pedra 128×128), mesma regra de enquadramento (câmera ortográfica fixa,
fundo transparente), nome `assets/sprites/<asset>.png`.

## Animações mínimas (piloto)

| Anim | Frames | Uso no engine |
|---|---|---|
| `idle` | 4 (respiração: squash do tronco + balanço de orelhas) | parado |
| `walk` | 6 (bob + alternância de pares de patas + balanço) | andando/viajando |
| `happy` | 6 (salto curto com squash&stretch) | interação/recrutamento |
| `tired` | 4 (curvado, orelhas caídas, respiração lenta) | descanso/vigor baixo |

Timing é intencional: antecipação → ação → assentamento. Nada de bob
procedural por código sobre sprite já animado (dupla animação = robótica).

## Nomenclatura e fontes

- Gerador: `source_assets/blender/build_<asset>_2d.py` (reusa `blib.py`).
- Fonte: `source_assets/blender/<asset>_2d.blend` (com rig/câmera/ação).
- Frames brutos: `source_assets/blender/<asset>2d_frames/` (não versionar
  se forem só intermediários; versionar a sheet final e o `.blend`).
- Composição: `source_assets/blender/compose_<asset>_sheets.py` (PIL,
  determinístico) — sheet final versionada em `prototype-2d/assets/sprites/`.
- Registro obrigatório em `ASSET_REGISTER.md` (fonte, sheet, tempo medido).

## Pós-processamento permitido

Apenas composição/escala da sheet (PIL). Nada de repintar frame a frame por
fora do pipeline: se o frame está torto, corrige-se pose/câmera no Blender e
re-renderiza — a fonte manda no sprite.
