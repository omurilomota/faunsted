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

## 2026-12-11 — v0.5: praça em Blender + fix do glitch ao andar

### Implementado
- `source_assets/blender/build_plaza.py` (pipeline `blib.py`, Blender 5.0.1
  headless, bmesh sem operadores de contexto): poço de pedra com telhado,
  manivela e balde; banco de réguas com estrutura de ferro; lampião com vidro
  `LampGlass`; quadro de avisos com papéis. Cada um com `.blend` fonte,
  preview Cycles (24 amostras) e `.glb` exportado em `assets/models/plaza/`
  (UV smart project, materiais Principled) + `.import` via import headless.
- `scripts/art/asset_library.gd`: preloads `WELL/BENCH/LAMP_POST/NOTICE_BOARD`
  e métodos `well()/bench()/notice_board()/lamp_post()` com colisores
  equivalentes aos primitivos antigos (well cilindro r=1.2 h=1.0; bench caixa
  1.8×0.5×0.5; notice caixa 2.0×1.1×0.2; lamp cilindro r=0.14 h=3.0) + luz
  `OmniLight3D` no grupo `lamp_light`; `_apply_lamp_glass()` troca o vidro do
  GLB pelo material compartilhado `ModelKit.lamp_material()` controlado por
  `day_night._apply_lights()` (emissão dia/noite preservada).
- `scripts/world/village.gd _build_plaza()`: poço, quadro, bancos e lampiões
  agora instanciam `AssetLibrary.*` (footprints/posições/gameplay inalterados;
  primitivas do `ModelKit` permanecem como fallback).
- Fix BUG-008 (glitch ao andar): `camera_rig.gd` follow/suavização de
  `_process` para `_physics_process`; `project.godot` com
  `common/physics_interpolation=true`; `player_3d.gd` com `floor_snap_length`
  dinâmico (0.6 no chão, 0.0 no ar).

### Arquivos criados
`source_assets/blender/{build_plaza.py,well.blend,bench.blend,lamp_post.blend,notice_board.blend,preview_well.png,preview_bench.png,preview_lamp_post.png,preview_notice_board.png}`;
`assets/models/plaza/{well,bench,lamp_post,notice_board}.glb` (+`.import`).

### Arquivos modificados
`scripts/art/asset_library.gd`, `scripts/world/village.gd`,
`scripts/player/camera_rig.gd`, `scripts/player/player_3d.gd`,
`project.godot`, capturas `tests3d/shot_*.png`.

### Testes realizados
- Blender: builds completos + previews aprovados visualmente (poço, lampião
  aceso, banco, quadro com papéis).
- Godot import headless: exit 0 (4 `.glb` importados).
- Smoke headless: **40/40**, exit 0, 1965 nós. Restam só ERR-007 (lambda
  capture freed x2) e ERR-008 (ObjectDB leaked x8 — subiu de 6; ver
  ERRORS_AND_WARNINGS.md, ABERTOS, não bloqueantes).
- `--shot`: 7 PNGs regenerados; `shot_plaza`/`shot_night` inspecionados —
  modelos Blender visíveis em cena e vidro do lampião aceso à noite.
- Não rodado nesta entrega: `--perf` (sem FPS novo a declarar); vídeo de
  gameplay (lote seguinte, com cenários scriptados das interações não
  cobertas pelo smoke).

### Limitações conhecidas
- Personagens/NPCs e demais construções seguem procedurais (`model_kit.gd`).
- Sem LODs exportados; lamp glass depende do material compartilhado em runtime.
- ERR-007/ERR-008 abertos (não declarar sucesso limpo).

### Commit correspondente
Ver VERSIONS.md (tag v0.5.0 no commit que encerra esta entrega).

## 2026-12-11 — Transição 2D canônica: Fase 0 + piloto Farfalho
### Implementado
- Fase 0: ART_DIRECTION/ART_BIBLE/PIPELINE_2D/VERTICAL_SLICE + DEC-008/009/010 + README.
- Piloto: build_farfalho_2d.py (poses idle4/walk6/happy6/tired4, 3 direções+flip, transparente), compose_farfalho_sheets.py, 4 sheets; integração AnimatedSprite2D com fallback SVG (creature.gd, creature_species.gd, farfalho.tres); 5 checks aditivos no smoke 2D.
### Testes: import exit 0 (4s); smoke 2D 50/50 exit 0 (5s), grep error|warning = 0 ocorrências nas saídas observadas; --shot exit 0 (9s), shot_01/02/03 inspecionadas, shot_04 gerada sem inspeção visual nesta sessão.
### Limitações: jogador/NPCs/cenário 2D ainda SVG provisório; sem vídeo/playtest humano/save/áudio/UI final; --perf não rodado.

## 2026-12-11 — Harness --motion (evidencia em movimento, nao video)
- `prototype-2d/scripts/main.gd`: modo `--motion` dirige o input real (action_press) em loop walk_down/right/up/left + idle + happy (interact pos-recrutamento) + tired (vigor=0.05), capturando a viewport a cada 0.12s em `user://motion/<cenario>/fNN.png` (fora do repo; exige janela, nao --headless).
- Execucao: exit 0 em 12s; animacoes finais por cenario: walk_down/walk_side/walk_up/tired_side; happy expirou para idle_side ao fim da janela (timer 0.75s) — frames intermediarios capturados.
- Inspecao: frames individuais em tamanho real + folha de contato PIL; card confirma `Descansando/Vigor 20%` no tired. Temporarios apagados apos inspecao; nada de video versionado.
- Correcao de tipagem: primeira execucao falhou com parse error (inferencia Variant tratada como erro, main.gd:154) e timeout 90s; corrigido com tipo explicito e reexecutado com sucesso.
