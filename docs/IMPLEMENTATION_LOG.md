# IMPLEMENTATION_LOG — Registro de implementação

## 2026-12-11 — Cena principal real montada em main.tscn

### Implementado
- `scenes/main/main.tscn` deixou de ser um único nó `Main`: árvore autoral
  com `DayNight` (day_night.tscn), `Village` (village.tscn),
  `Actors/Player` (player.tscn, grupo `player`, spawn autoral (-12, 0, 8.6)
  = waypoint "start"), `CameraRig` (camera_rig.tscn) e `HUD` (hud.tscn).
- Sub-cenas instanciadas de verdade: `player.tscn` (Rig, InteractionProbe
  com esfera autoral), `camera_rig.tscn` (Pitch/Spring/Camera, fov 62),
  `hud.tscn` (CanvasLayer + Root full-rect), `day_night.tscn`
  (WorldEnvironment/Environment/Sky/Sun/Moon autorais), `village.tscn`
  (Generated/Terrain autoral + Actors com Villager_nara/ivo/tala por
  `npc_id` e Farfalho instanciados já posicionáveis no editor),
  `villager.tscn` (Collision/Rig/Talk autorais), `farfalho.tscn`
  (Collision, Model/Body com o .glb, CoreLight, Interact autorais).
- Scripts de infra adotam esses nós via `get_node_or_null` com fallback de
  criação por código preservado (player, camera_rig, hud, villager,
  farfalho, village Generated/Actors/Terrain, day_night, interactable
  sem shape duplicado quando a cena já traz CollisionShape3D). Valores de
  gameplay autorais (layers/máscaras/cápsulas/esferas) idênticos aos antigos.
- `scripts/main.gd` reduzido a glue: resolve os nós por `get_node`, liga
  `village.day_night`, `camera_rig.set_target(player)`, `player.camera_rig`,
  `snap_behind`, e mantém inventário inicial, toast/mouse capturado e os
  modos `--smoke/--shot/--perf`. Ordem de _ready (filhos antes do pai)
  preserva o sinal `Bus.player_spawned`: Village conecta antes de Player emitir.

### Arquivos criados
`scenes/player/camera_rig.tscn`, `scenes/npc/villager.tscn`,
`scenes/creatures/farfalho.tscn`, `scenes/ui/hud.tscn`,
`scenes/world/village.tscn`, `scenes/world/day_night.tscn`.

### Arquivos modificados
`scenes/main/main.tscn`, `scenes/player/player.tscn`, `scripts/main.gd`,
`scripts/player/{player_3d,camera_rig}.gd`, `scripts/ui/hud.gd`,
`scripts/npc/villager.gd`, `scripts/creatures/farfalho.gd`,
`scripts/world/{village,day_night}.gd`,
`scripts/interactables/interactable.gd`; capturas `tests3d/shot_*.png`.

### Testes realizados
- Import headless do editor: exit 0.
- Smoke (headless): **40/40**, 0 falhas, 2011 nós (terreno, 6 construções,
  jogador, câmera, 3 moradores, Farfalho, relógio/necessidades, inventário,
  cama/interação, criatura, evento crise→recuperação, input W, câmera 1ª/3ª).
- `--shot`: 7 PNGs regeneradas e inspecionadas (praça com poço e HUD,
  interior com cutaway e fogão, noite com banner Recuperação, Farfalho na
  floresta, prompt "Conversar com Ivo" na varanda, floresta, 1ª pessoa).
- Não rodado nesta sessão: `--perf` (sem FPS novo a declarar).

### O que segue gerado por código (honesto)
- `village.gd` ainda constrói construções/caminhos/vegetação/interativos sob
  `Village/Generated` no `_ready` (Terrain adotado já vem da cena).
- O interior completo do HUD continua em `hud.gd _build()` sob o `Root` autoral.
"{}": null, 
## 2026-12-11 — Pipeline Blender + integração (branch `prototype-3d`)

### Implementado
- Pipeline Blender real (headless, bmesh): `source_assets/blender/blib.py`
  (reset, materiais Principled, folha com alpha, primitivas construir/juntar,
  UV smart project, export glTF, save `.blend`, preview Cycles CPU).
- Geradores: `build_nature.py` (árvore, rocha, samambaia, arbusto + texturas
  `leaf_atlas.png`/`fern_frond.png` via numpy), `build_character.py`
  (Farfalho, machado), `build_house.py` (cabana Shell/Roof).
- Assets exportados com `.blend` fonte: árvore temperada, rocha, samambaia,
  arbusto, cabana, machado, Farfalho (ver `ASSET_REGISTER.md`).
- Integração Godot: `scripts/art/asset_library.gd` (preload, correção de
  materiais para alpha-scissor/doble-sided, colisões e visibility range).
- `village.gd`: cabana Blender na casa do jogador (móveis/cutaway mantidos),
  natureza Blender em floresta/vila/coleta, 90 samambaias, machado na varanda.
- `farfalho.gd`: modelo Blender com wrapper de facing + corpo animado por
  código (bob/squash), luz do núcleo; FSM/confiança inalteradas.

### Arquivos criados
`source_assets/blender/{blib,build_nature,build_character,build_house}.py`,
7×`.blend`, 7×`preview_*.png`; `assets/models/{nature,buildings,creatures,tools}/*.glb`
(+`.import` e texturas extraídas); `assets/textures/nature/{leaf_atlas,fern_frond}.png`;
`scripts/art/asset_library.gd` (+`.uid`); `docs/*.md` (11 arquivos);
capturas `tests3d/shot_*.png` atualizadas.

### Arquivos modificados
`scripts/world/village.gd`, `scripts/creatures/farfalho.gd`.

### Testes realizados
- Blender: builds completos + previews; inspeção visual dos 7 assets
  (correções BUG-001..004 aplicadas e re-renderizadas).
- Godot import: `--headless --editor --import --quit` (exit 0).
- Smoke: **40/40**, exit 0, sem SCRIPT ERROR (log limpo também sem
  "Node not found" após o fix de `find_child` — ver BUG-005).
- Shots: `--path . --rendering-method mobile -- --shot` regenerou 7 capturas;
  inspeção de house/forest/creature confirmou integração.

### Limitações conhecidas
- NPCs/jogador e prédios secundários seguem procedurais (ver ASSET_REGISTER).
- Sem LOD exportados; folhas via alpha-scissor em material único compartilhado.
- Machado é prop decorativo (sem uso equipável ainda).
- Desempenho: não re-medido com os novos assets nesta sessão (ver ROADMAP).

### Problemas conhecidos
Ver `BUGS.md` (todos corrigidos) e `ERRORS_AND_WARNINGS.md`.

### Commit correspondente
Sessão 2026-12-11 (hash registrado em `SESSION_LOG.md` ao commitar).
