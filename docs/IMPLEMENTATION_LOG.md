# IMPLEMENTATION_LOG — O que foi feito e testado

União, em 2026-12-11, de `IMPLEMENTATION_LOG.md`, `ASSET_REGISTER.md`,
`AUDIO_REGISTER.md`, `ROADMAP.md` e `SESSION_LOG.md`. Os resumos de
sessão (`SESSION_LOG.md`) entram por último, para não duplicar o detalhe
que já está nas entradas de implementação acima.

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

## 2026-12-11 — Fase 2 (lote 1): jogador + vegetacao renderizados
### Implementado
- `build_player_2d.py` -> `player_2d.blend`, 30 frames 320px (16s, T0=1797032651); `compose_player_sheets.py` -> `player_idle.png` 512x384 (4 cols) + `player_walk.png` 768x384 (6 cols), celula 128, alfa 0-255, down distintos 3/4 idle e 5/6 walk (1s, T0=1797032667).
- `player.gd`: `AnimatedSprite2D` "SheetBody" idle/walk [down,up,side]+flip_h, escala 0.34, centro Y -15.9 (pe nos pes); sem bob/tilt procedural sobre a sheet. Fallback SVG preservado quando sheets ausentes (limitacao: preload exige arquivo presente no import).
- `build_vegetation_2d.py` -> `vegetation_2d.blend`, 10 frames 480px (11s, T0=1797032790); `compose_vegetation_props.py` -> 10 PNGs em `assets/sprites/` (celulas: tree 192x256, sapling 128x160, demais 128x128; alfa 0-255, sem tocar borda apos margem 16px; 1a execucao parou em tree com touches_edge=True, corrigido com margem e reexecutada exit 0).
- Integracao: `GatherData.prop_scale` + `HarvestNode._display_size/_anchor_sprite` (full/depleted mesma celula canvas; legacy SVG mantido proporcional); tres `arvore/rocha/arbusto.tres` apontam PNG (arvore prop_scale 0.40625 display ~78x104; rocha 0.375 display 48x48 vs SVG 48x38; arbusto 0.3125 display 40x40 vs SVG 40x34); `world.gd` decors fern/moss_stone/sapling/rock/glowshroom via `_prop_texture/_prop_scale` com fallback SVG (sapling e quarry debris com multiplicador 1.6 sobre a escala do canvas - conferir no shot).
### Testes (tempos crus, date +%s)
- Import headless exit 0 em 5s (T0=1797033217); smoke 2D exit 0 em 6s (T0=1797033226): **57/57** (50 da base pos-piloto + 7 novos checks Fase 2: jogador AnimatedSprite2D presente, idle/walk down/up/side, walk 6 frames/idle 4, walk_side ao mover, idle_side parado, arvore PNG tree.png, arvore prop_scale); grep error|warning = 0 nas saidas de import/smoke/shot/motion observadas.
- `--shot` exit 0 em 8s (T0=1797033237): shot_02_bosque inspecionada (arvores/rochas/arbusto/samambaias/cogumelos renderizados legiveis em cena); shot_01/03 geradas.
- `--motion` exit 0 em 14s (T0=1797033264): 7 cenarios, frames inspecionados walk_down/walk_right (jogador SheetBody visivel andando junto ao Farfalho). Temporarios apagados.
### Limitacoes
- Sem playtest humano (tempo humano jogado = 0); sem video/playback validado (frames sequenciais inspecionados, nao assistidos como video); sem zoom fino de pose.
- Tileset, construcoes e NPCs Nara/Ivo/Tala seguem fora deste lote (Fase 2 continua parcial); campfire/tenda/logs/flame seguem SVG.
- Glowshroom usa emissivo #8FE8D8 fora da paleta fechada de 16 cores (ART_DIRECTION) - desvio registrado para revisao de paleta.
- `--perf` nao rodado. Slice 3D e piloto Farfalho intocados.

## 2026-12-11 — Fase 2 (lote 2): acampamento e construcoes renderizados
### Implementado
- `build_camp_2d.py` -> `camp_2d.blend`, 6 props estaticos (tent/logs/campfire/flame/workbench/nest), orto frontal Cycles 16 amostras fundo transparente; `compose_camp_props.py` -> 6 PNGs (128x128; flame 64x128), alfa 0-255, sem tocar borda. Rodada final do Blender: exit 0 em 7s (T0=1797034148, 6 RENDERED); composicao exit 0 em 0s (T0=1797034159). Tenda reconstruida como prisma triangular (leitura triangular no frame e no shot) apos 2 rodadas fracas com laminas de caixa; chama em gotas (teardrop) empilhadas com cores saturadas apos descricoes automaticas palidas nas rodadas 1-2.
- Integracao: `world.gd` camp usa tent/logs/campfire/flame PNG quando existem com fallback SVG exato, escalas pela largura-alvo atual (tent 68/128, logs 42/128, campfire 34/128, flame 20/64) e `_flame_base = prop_scale*0.8` quando PNG presente (o `_process` sobrescreve a escala da chama, sem a correcao ela ficaria gigante). `BuildingData.prop_scale` (analogo ao `GatherData`) aplicado em `building.gd` (sprite escala + `_display_height()` para anel/icone/texto); `bancada.tres` -> workbench.png prop_scale 0.5; `ninho.tres` -> nest.png prop_scale 0.375.
- Desvios/ressalvas: flame_orange #D95F26 fora da paleta fechada (legibilidade, emissao 0.8) — nao aprovado como paleta nova. Patch da tenda aparece como esfera clara no flanco esquerdo (aceitavel no shot, candidato a ajuste fino futuro). Sem NPCs Nara/Ivo/Tala nem tileset/chao neste lote (chao continua GroundRenderer procedural).
### Testes (tempos crus, date +%s)
- Import headless exit 0 em 4s; smoke 2D exit 0 em 6s: **62/62** (57 do lote 1 + 5 novos: bancada PNG workbench.png, bancada prop_scale 0-1, ninho PNG nest.png, ninho prop_scale 0-1, chama instanciada); grep error|warning = 0 nas saidas de import/smoke/shot/motion observadas.
- `--shot` exit 0 em 9s: shot_01 e shot_04 inspecionadas + crop ampliado do acampamento gerado e apagado apos inspecao (tenda triangular legivel, chama laranja com escala correta, troncos/fogueira OK). `--motion` exit 0 em 14s: 7 cenarios/89 frames, walk_down/f05 inspecionado em tamanho real; frames apagados apos inspecao.
- Limitacoes: tempo humano jogado = 0 (sem playtest humano); sem video/playback validado (frames sequenciais nao sao video); sem zoom fino de pose; `--perf` nao rodado; save/load/audio/UI final permanecem limitacoes do prototipo 2D; fallback SVG sem PNG nao foi testado por remocao nesta sessao (codigo preservado, nao e defeito novo).

## 2026-12-11 — Jogador ancora refeito no padrao final (DEC-011)
### Decisao de processo anotada pelo responsavel
- O responsavel aprovou a abordagem de perguntar com opcoes claras em decisoes ambiguas de direcao/producao antes de editar codigo, e pediu para anotar. Regra de trabalho desta sessao: divergencia de direcao ou de asset principal vira pergunta curta com opcoes e recomendacao; a resposta do responsavel vira DECISIONS.md antes da execucao ampla. Isso nao substitui autonomia tecnica em detalhes menores ja cobertos por decisoes aprovadas.
### Implementado
- Direcao reconfirmada (DEC-011, commit b161f0e): 2D e o alvo, 3D historico. Asset ancora escolhido pelo responsavel: o jogador.
- `build_player_2d.py` remodelado no mesmo pipeline (sem pipeline paralelo): cabeca e olhos maiores, tufo de cabelo, peito creme (#D9D9A8 da paleta) sobre o casaco #2E4A33, cachecol maior, calca em madeira escura #5C4028 separando as pernas do casaco, pernas/botas/bracos/maos mais grossos, bracos afastados do tronco, mochila e lamparina maiores. Nenhuma cor fora da paleta fechada de 16. Contrato intacto: celula 128, idle 4 frames, walk 6, linhas [down,up,side]+flip, escala 0.34 e centro Y -15.9 no engine sem mudanca de codigo (player.gd intocado); fallback SVG preservado.
- Tempos crus: Blender exit 0 em 15s (T0=1797035181, 30 RENDERED); composicao exit 0 em 0s (idle distinct 3/4, walk distinct 5/6, alfa 0-255).
### Testes (tempos crus, date +%s)
- Import headless exit 0 em 3s; smoke 2D exit 0 em 6s: **62/62** (mesma contagem do lote 2; nenhum check novo porque o contrato do SheetBody nao mudou); grep error|warning = 0 em import/smoke/shot/motion.
- `--shot` exit 0 em 9s e `--motion` exit 0 em 14s (7 cenarios/89 frames): inspecionados shot_01, crop ampliado temporario do jogador (apagado apos inspecao) e motion walk_down/f05.png. Leitura no jogo: cabeca, peito creme, calca marrom e botas distinguiveis contra grama/caminho; ressalva: em tamanho de jogo o rosto continua pequeno (olhos de poucos pixels), refinamento futuro possivel sem bloquear o uso como ancora de proporcao/processo.
- Limitacoes: tempo humano jogado = 0 (sem playtest humano); sem video/playback validado (frames sequenciais nao sao video); sem zoom fino de pose alem do inspecionado; `--perf` nao rodado; NPCs Nara/Ivo/Tala e tileset/chao continuam pendentes como lotes seguintes; save/load/audio/UI final intocados.

## 2026-12-11 — Jogador: membros ligados + detalhe (feedback do responsavel)
### Pedido
- Responsavel: membros separados do corpo nao agradaram; pediu ligar ao corpo e mais detalhe. Ordem escolhida: jogador, arvores, travamento. Travamento ocorre ao jogar (jogo normal).
### Implementado
- `build_player_2d.py` (mesmo pipeline, sem pipeline paralelo): pernas com topo dentro do volume do tronco/quadril; bracos com ombro embutido no tronco; ombreiras `ShoulderL/R` parentadas no braco; peito creme embutido; fivela ambar e botoes de madeira; solas `SoleL/R` parentadas nas botas; mochila encostada com aba `PackFlap`; lanterna assentada na mao/quadril. Mesma paleta fechada de 16, mesmo contrato (celula 128, idle 4, walk 6, [down,up,side]+flip, escala 0.34, centro Y -15.9); `player.gd` intocado, fallback SVG preservado.
- Tempos crus: Blender exit 0 em 14s (T0=1797035963, 30 RENDERED); composicao exit 0 em 0s (idle distinct 3/4, walk distinct 5/6, alfa 0-255, hashes idle 0d19eaa2/ba6e68a4/0d19eaa2/bbf9a7ba).
### Testes (tempos crus, date +%s)
- Import headless exit 0 em 3s; smoke exit 0 em 6s: **62/62**; grep error|warning = 0 em smoke/shot/motion.
- `--shot` exit 0 em 9s; `--motion` exit 0 em 15s (7 cenarios/89 frames): inspecionados shot_01, walk_down/f05, walk_up/f05, idle/f03 e crop ampliado temporario do jogador em walk_down (apagado apos inspecao). Leitura: ombros/quadris sem separacao visivel do tronco em tamanho de jogo; ombreiras, peito creme, calca marrom escuros e botas/solas legiveis; mochila encostada. Rostinho segue pequeno em tamanho de jogo (ressalva herdada, nao bloqueia).
- Limitacoes: tempo humano jogado = 0; sem video/playback validado; `--perf` nao rodado. Arvores "massinha" e travamento ao jogar seguem pendentes (proximos itens da ordem escolhida); nenhuma causa do travamento foi localizada ou afirmada ainda.

## 2026-12-11 — Direcao revogada (DEC-012): volta ao 3D, Farfalho ancora
### Pedido
- Responsavel colou diagnostico externo pedindo revogar a trava 2D e voltar ao 3D terceira pessoa, com Farfalho-ancora autoral (low-poly flat + rig + animacao esqueletica idle/walk/interact/tired). Conferido no repo antes de executar: DEC-008 trava o 2D, DEC-011 registra reconfirmacao anterior do 2D, README contraditorio corrigido; `farfalho.gd` usa bob/squash procedural e `character_rig.gd` e procedural sem clipes importados (confirma o diagnostico de producao, nao a afirmacao de decisao unilateral).
- Perguntado com opcoes: resposta "Voltar ao 3D" + "Farfalho-ancora 3D".
### Implementado (registro)
- DEC-012 em DECISIONS.md revoga DEC-008/011 sem apagar historico; README raiz: topo e tabela invertidos (raiz = canonico, prototype-2d/ = historico preservado). Nenhum codigo tocado ainda.
- Inspecao da base 3D: `assets/models/creatures/farfalho.glb` existe; carregado por AssetLibrary.farfalho() em farfalho.gd (`Visual` escala 0.78 dentro de `Body`, luz `CoreLight`). Animacao atual: `_animate` procedural (bob por `_hop`, squash ao dormir). Humanoides: CharacterRig procedural (ModelKit.character), sem clipes.
### Pendente
- Validar base 3D (smoke/shot da raiz) e construir o Farfalho-ancora: novo gerador Blender com rig + 4 clipes esqueleticos exportados em glTF, flat shading, paleta de `scripts/art/palette.gd`; integracao em farfalho.gd trocando bob/squash procedural por AnimationPlayer quando o clipe existir, com fallback se ausente.

## 2026-12-11 — Farfalho-ancora 3D rigado (DEC-012)
### Implementado
- Novo gerador `build_farfalho_3d_anchor.py` (mesmo pipeline `blib.py`, sem pipeline paralelo): criatura autoral low-poly (icosferas subdiv 1-2, flat shading `smooth=False` em todas as partes; o modelo antigo usava `smooth=True` nas esferas), rig proprio `FarfalhoRig` (hips->chest->head, ear/leg/foot/tail; 10 ossos), partes separadas pesadas 100% no osso, 4 clipes esqueleticos `idle` (48f) `walk` (24f) `interact` (36f) `tired` (72f), paleta fechada do slice 3D (musgo #527443/#3c5a31/#31503a, barriga #e2d6bd, nucleo ambar #ffb45a emissivo, bochecha #c9553f). Saidas: `farfalho_anchor.blend`, `assets/models/creatures/farfalho_anchor.glb` (125.740 bytes), `preview_farfalho_anchor.png`.
- Integracao: `asset_library.gd` ganha `FARFALHO_ANCHOR` + `farfalho_anchor()` (preparado junto aos demais). `farfalho.gd`: tenta o ancora primeiro; so usa se houver `AnimationPlayer` com clipe `idle`; mapeia estado->clip (EAT=interact, SLEEP/REST=tired, movendo=walk, resto=idle) sem tocar `_body` procedural; senao volta ao `farfalho()` legado com bob/squash intactos. Escala 0.78 e luz `CoreLight` preservadas nos dois caminhos.
### Erros de producao resolvidos (medidos, nao escondidos)
- Rodada 1 (4s, exit 0): GLB com 4 anims mas `skins: 0` — malhas parentadas em osso exportam como nos hierarquicos, nao skinnadas. Correcao: partes sem parent em osso (so pesos + modifier).
- Rodada 2: com skin (1 skin/10 juntas) as anims sumiram — acoes da rodada 1 nao tinham fake user e nao persistiam no `.blend` (sonda: `ACTIONS_BEFORE []`). Correcao: clipes com `use_fake_user=True` e `frame_range` propria; gerador reescrito com essa forma.
- Rodada 3 (limpa, 4s): GLB final com 4 anims x 30 canais, 1 skin, 18 nos skinnados; `walk` input max=1s, count 24.
- No engine: 1a tentativa de smoke travou 300s com `SCRIPT ERROR: There is already a variable named "moving"` em `farfalho.gd:258` (var duplicada no `_animate`); corrigido renomeando para `is_moving` e reexecutado.
### Testes (tempos crus, date +%s)
- Blender final exit 0 em 4s; sonda JSON do GLB: anims [idle, interact, tired, walk], skins 1/10 juntas, 18 skinnados, 10 materiais.
- Import 3D exit 0 em 5s; smoke 3D exit 0 em 7s: **40/40** (WARNING pre-existente de ObjectDB vazado mantido, nao e defeito novo); `--shot` 3D exit 0 em 10s, `shot_creature.png` inspecionada: jogador de costas na clareira, prompt "E · Oferecer fruta ao Farfalho" — a criatura nao esta no enquadramento; portanto NAO afirmo o ancora em jogo (preview Blender + JSON do GLB sao a evidencia atual). Shots regeneradas revertidas via `git checkout`.
- Limitacoes: tempo humano jogado = 0; sem playtest humano; playback dos clipes no jogo nao foi visto em movimento (frames do harness 3D nao cobrem close da criatura); humanoides seguem com `CharacterRig` procedural (proximo lote apos aprovar o ancora); `farfalho.glb` antigo permanece como fallback. Sem tag nova (lote parcial).

## 2026-12-11 — Fundacao A1-A4 (prompt externo) — auditoria + correcoes
### Auditoria (codigo real, nao README)
- README/DECISIONS desatualizados ignorados como fonte neste lote (DEC-012 vigente no repo: 3D canonico, prototype-2d historico). README.md e DECISIONS.md NAO tocados neste lote.
- A1: terreno SIZE 180 unico (HeightMapShape3D 181x181, 1m/celula, sem emendas de malha). Sem paredes de perimetro e sem kill plane: alem de +/-90 m o jogador caia sem retorno (sintoma 2 confirmado no codigo).
- A2: `safe_margin` nao configurado (padrao Godot 0.08, acima da faixa 0.001-0.01 do prompt). Snap dinamico ja existia (0.6 chao/0.0 ar).
- A3: SpringArm3D ja existia (mask layer 1, shape esfera 0.22, margin 0.25, near 0.08). Telhado so era oculto quando jogador dentro E camera fora; com camera dentro, o forro aparecia (sintoma 11).
- A4: terreno ja usava roughness 0.95 + vertex color com ruido; faltava especular baixo explicito e variacao facetada. Env: tonemap ACES ja ativo.
- B3 (auditado, NAO implementado neste lote): `Bus.needs_changed` e HUD (`_update_needs` conectado) existem, mas ninguem emite `Bus.needs_changed` — o sinal `Needs.changed` e emitido por needs.gd/well.gd e nunca chega a HUD (sintomas 3/4). Correcao proposta de 1 linha registrada em AGENT_ANALYSIS; fica para o lote B.
- B1/B2/B4/C1-C3/D: auditados como pendentes (humanoides CharacterRig procedural sem clipes; sem pulo: player_3d.gd so gravidade/snap; machado e prop decorativo; sem sistema de objetivos no slice 3D; mapa 180 m). Farfalho-ancora 3D ja tem rig+4 clipes (lote anterior), close em jogo segue nao verificado.
### Correcoes aplicadas (fallback-safe, sem flags de engine)
- A1 `terrain.gd`: constantes PERIMETER=88, KILL_Y=-8; 4 paredes invisiveis BoxShape no mesmo StaticBody do terreno (span 178, altura 12 de y=-2 a 10, quinas sobrepostas). `player_3d.gd`: `_safe_ground` atualizado so `is_on_floor()` dentro do perimetro; abaixo de KILL_Y, `teleport()` para o ultimo ponto seguro (ou spawn).
- A2: `safe_margin = 0.04` no jogador e nos moradores (villager.gd). Causa do travamento NAO reproduzida em playtest humano; registrada como parcial em BUGS.md.
- A3: `camera_rig.gd`/`camera_rig.tscn` margin 0.25 -> 0.1 (near 0.08 conferido, mantido); `village.gd _process`: `roof.visible = not player_inside` (telhado+forro ocultos sempre que o jogador esta dentro, com camera dentro ou fora). Erro de edicao proprio corrigido antes de validar: texto `reginha` inserido por engano em village.gd substituido pela correcao final (ver ERRORS ERR-011).
- A4 `terrain.gd`: variacao quantizada em patches de 2 m + speckle fino; `metallic=0`, `metallic_specular=0.18`. `model_kit.gd mat()`: `metallic_specular=0.18` (vidros/janelas mantem material proprio). SSAO tentado e REMOVIDO: renderer Mobile nao suporta (ERR-010); tonemap ACES ja estava ativo.
### Testes (tempos crus, date +%s)
- Baseline pre-edicao: HEAD 576679a; import exit 0 em 3s; smoke exit 0 em 6s, **40/40**.
- Final: import exit 0 em 3s; smoke exit 0 em 6s, **40/40** (grep error|warning = 3 ocorrencias, todas herdadas ERR-007 lambda x2 + ERR-008 ObjectDB 6; 1a rodada com SSAO tinha 4, removida). `--shot` exit 0 em 9s, grep = 0; inspecionadas shot_plaza (chao com variacao, sem reflexo plastico), shot_house (interior legivel, sem forro), shot_forest (terreno/caminho). Demais shots geradas sem inspecao individual declarada.
- Limites honestos: tempo humano jogado = 0 (sem playtest humano); travamento ao jogar nao reproduzido; kill plane/paredes validados por codigo+smoke, nao por queda manual em jogo; close do Farfalho-ancora em jogo segue pendente; `--perf` nao rodado. Sem tag nova (lote parcial). Sujeira pre-existente declarada: `source_assets/blender/*.import` nao versionados, fora do commit.


## 2026-12-11 — B3: HUD de necessidades em tempo real (lote B, item 1)
### Implementado
- `needs.gd _ready()`: `changed.connect(func(): Bus.needs_changed.emit())`. A HUD ja escutava `Bus.needs_changed` -> `_update_needs()`; faltava o emissor (BUG-011). O relogio ja emitia `Bus.time_changed`/`phase_changed` e a HUD ja atualizava (parte de ciclo de dia ligada).
### Testes (tempos crus)
- Import exit 0 em 4s; smoke exit 0 em 6s, **40/40** (grep error|warning = 3, herdados ERR-007 x2 + ERR-008). `--shot` exit 0 em 9s (grep = 1, so ERR-008); shot_plaza inspecionada (barras CONDIÇÃO presentes). Atualizacao em tempo real nao e visivel em foto estatica: validada por smoke + ligacao de sinais no codigo, sem playtest humano.
### Limites
- Tempo humano jogado = 0. HUD com identidade nova (Theme/painel por fase do dia) segue pendente; esta correcao e so a ponte de sinais.

## 2026-12-11 — Lote amplo B2/B4/C1/C2/D parcial (DEC-013)
### Implementado
- B2 pulo: acao `jump` (Space, physical 32) em project.godot; `player_3d.gd` com `JUMP_VELOCITY=6.0` (altura ~1 m com gravidade 18), `try_jump()` extraido para smoke determinista, pose `jump` no rig (CharacterRig).
- B4 ferramentas: itens `axe`/`pickaxe` no Registry (kind tool); acao `toggle_tool` (R, physical 82); `player_3d.cycle_tool()` cicla none->axe->pickaxe->none so entre as possuídas; `CharacterRig.set_tool()` cria `ToolHolder` no braco direito com builders `ModelKit.axe_tool()/pickaxe_tool()`; swing `play_tool_swing` 0,55 s; bonus em `resource_node.gd` (axe em madeira +2, pickaxe em pedra +2, fruta sem bonus); picareta craftavel na bancada apos o martelo (2 sucata + 2 madeira, XP crafting 30); `main.gd` da machado inicial e equipa.
- C1 objetivo diario: autoload `Objectives` (novo `scripts/systems/objectives.gd`); rotacao madeira 8 -> pedra 6 -> fruta 6; progresso por delta de inventario com guard `_busy` e flag `done` antes de recompensar 5 moedas + XP survival 15 (1x/dia); sinal `Bus.objective_changed`.
- C2 parcial: morador parado acena (`wave`) quando o jogador esta a <3,5 m, nunca durante dialogo.
- D parcial: juntas visiveis no `ModelKit.character()` (quadril/joelho/ombro/cotovelo/pescoço ligando membros ao tronco); variacao de tilt (±3°) e escala Y (0,9–1,15) nas arvores GLB dos loops de natureza; `visibility_range` em fern 55 m, bush 65 m, rock 70 m (`asset_library.gd`).
- HUD: labels de objetivo e ferramenta sempre visiveis (topo esquerdo, sob o relogio), conectados a `Bus.objective_changed`/`Bus.tool_changed`; cor da fase por periodo (manha ambar, tarde creme, noite azul).
### Testes (tempos crus)
- Import headless exit 0 (apos corrigir ERR-012); smoke 3D exit 0: **52/52** (40 anteriores + 12 novos: acoes jump/toggle_tool, itens no Registry, machado equipado, objetivo ativo/completa/paga 1x, holder no braco, try_jump sobe e aterrissa, bonus +2); 0 SCRIPT ERROR.
- `--shot` exit 0: shot_plaza e shot_forest inspecionadas (HUD com "Objetivo: coletar 0/8 Madeira" e "Ferramenta: Machado (R)"); `--perf` exit 0: 644,4 FPS medio, 1995 nos, 816 draw calls, 907 objetos (maquina do responsavel). Contagem de nos abaixo de 4000 mantida.
### Limites honestos
- Tempo humano jogado = 0: sem playtest humano; pulo/ferramenta/objetivo validados por smoke determinista + shot, nao por jogo manual.
- B1 humanoide esqueletico Blender completo adiado (pipeline propria, lote seguinte); C3 chunking do terreno 180 m adiado (malha unica sem emendas, sem ganho medido); video/playback nao validado.
- Limitacao conhecida: se o inventario estiver cheio no momento da recompensa, `Inventory.add` retorna leftover ignorado e as 5 moedas podem nao ser entregues (registrado, sem correcao neste lote).
- BUG-012 segue INVESTIGANDO: FPS alto nao reproduz nem prova ausencia do travamento relatado.
- Sem tag nova (lote parcial, DEC-013).

## 2026-12-11 — Junção de documentos: 17 arquivos viram 5
### Pedido
- Responsável aprovou reduzir o excesso de docs: "voce acha que necessitamos de tantos docs assim que nem temos hoje ?" / "pode ser, faremos isso."
### Feito
- `DECISIONS.md` + apêndice de propostas (`AGENT_ANALYSIS_AND_PROPOSALS.md`, `PRODUCT_OWNER_INPUT.md`, `AUDIT_2026-12-11.md`).
- `BUGS.md` + erros de produção (`ERRORS_AND_WARNINGS.md`) + testes de jogo (`PLAYTESTS.md`), com vozes separadas.
- `IMPLEMENTATION_LOG.md` + registro de assets (`ASSET_REGISTER.md`), áudio (`AUDIO_REGISTER.md`), roadmap (`ROADMAP.md`) e resumos de sessão (`SESSION_LOG.md`).
- `ART_DIRECTION.md` + bible (`ART_BIBLE.md`), pipeline 2D e fatia vertical (histórico). `VERSIONS.md` só ganhou a regra no topo.
- README e 4 comentários em `prototype-2d/` atualizados para os novos caminhos. Nenhum texto foi perdido: o conteúdo antigo segue nos 5 arquivos e no histórico do git.
### Testes
- Junção feita por script a partir dos arquivos originais; conferência por `head`/`tail` de cada arquivo final (início, junções e fim) e por `grep` de referências quebradas.
- Smoke 3D e 2D rodados para confirmar que os comentários trocados não quebraram nada.
### Limites
- Sem tag nova (mudança de organização, não de jogo). O histórico completo dos 17 arquivos continua no git.

## 2026-12-11 — Correções pós-feedback: tutorial, HUD clara, placas/forja e machado (DEC-014)
### Pedido
- Responsável: "O jogo está péssimo ainda, não tem um tutorial, a HUD com fundo preto que não combina com o jogo, as placas entram dentro das casas tipo oficina, mercearia. Tem uma forja que nunca achei, o machado está equipado de lado no personagem."
### Implementado
- `scripts/ui/hud.gd`: painéis creme/pergaminho na paleta da vila (`PANEL_BG` creme, texto `3b2d1e`, `MUTED` `7a6748`, `AMBER` `96600e`, borda de madeira em `_panel_style`, botões pergaminho em `_make_button`); toasts/banner/diálogo/inventário/pausa claros.
- Tutorial: painel `_help` "COMO JOGAR" visível na abertura do jogo normal (não em `--smoke/--shot/--perf`), ação `help` (H, physical 72) em `project.godot`, `_toggle_panel("help")`/`show_help_panel()`/`hide_help_panel()`, botão "Como jogar (H)" + linha de controles na pausa. Inclui onde fica cada coisa (praça, mercearia, oficina/forja externa, horta, floresta/Farfalho).
- `scripts/world/village.gd`: placas MERCEARIA/OFICINA no jardim da frente olhando para a praça; nova `_make_outdoor_forge(workshop)` externa (pedra, coifa, chaminé, brasa emissiva, `ForgeLight`, bigorna, troncos, colisor).
- Machado: `character_rig.gd` aplica `holder.rotation_degrees = Vector3(90, 0, 0)` em todo `set_tool`; `model_kit.gd axe_tool()` com perfil da cabeça revisto (BUG-013).
- `scripts/main.gd`: shots de revisão `shot_workshop`/`shot_help`/`shot_axe_side` em `_take_shots` (só `--shot`).
- `tests3d/smoke.gd`: checks novos (holder 90°, ação `help`, tutorial abre/fecha, forja externa fora da parede, placa da mercearia fora da parede) + espera robusta até o chão antes do `try_jump`.
### Testes
- Import headless exit 0; smoke **62/62** exit 0, 2048 nós, 0 falhas (após corrigir a espera do teste de pulo; ver abaixo).
- `--shot` exit 0 sem SCRIPT ERROR: `shot_workshop.png` (placa OFICINA + forja externa ao lado da oficina), `shot_help.png` (painel COMO JOGAR legível), `shot_plaza.png`/`shot_forest.png` (HUD creme) e `shot_axe_side.png` inspecionadas. Limite honesto: `shot_axe_side` mostra o jogador de costas, não um close do machado — a orientação vale pelo check numérico do holder no smoke.
### Limites
- Tempo humano jogado = 0: sem playtest humano; tutorial/HUD/placas/forja validados por smoke+shots, não por jogo manual. BUG-012 segue INVESTIGANDO; sem tag nova (DEC-014, lote pontual parcial).
### Erro de teste corrigido
- O check do pulo falhou em corridas intermitentes (`try_jump sobe quando no chão`, `jogador aterrissa após o pulo`) porque `is_on_floor()` podia estar desatualizado após teletransportes dos passos anteriores. Correção só no teste: esperar até grounded (máx. 30 frames de física) antes de pular e até aterrissar (máx. 120). Nenhum SCRIPT ERROR novo; nenhuma mudança no `player_3d.gd` por isso.

## Registro de assets (artes e modelos)

### De `ASSET_REGISTER.md`
Convenções: fontes em `source_assets/blender/` (`.blend` + scripts geradores),
exportados em `assets/models/<categoria>/`, texturas em `assets/textures/`.
Licença: produção própria do projeto (sem assets de terceiros).

**Procedimento obrigatório após gerar `.glb` novo:**
`godot --headless --editor --path . --import --quit` (gera `.import` e registra
classes). Sem isso, o jogo headless trava (ver ERRORS ERR-003/BUG-006).

| Nome | Tipo | Origem/Software | Fonte (.blend + script) | Exportado | Estado |
|---|---|---|---|---|---|
| Tree_Temperate | árvore | Blender 5.0.1 (bmesh, cartões de folha) | `tree_temperate.blend`, `build_nature.py` | `assets/models/nature/tree_temperate.glb` (~86 KB) | Integrado (floresta, vila, coleta de madeira) |
| Rock_Boulder | rocha | Blender (icosfera ruidosa, musgo por faces) | `rock_boulder.blend`, `build_nature.py` | `assets/models/nature/rock_boulder.glb` | Integrado (rochas + coleta de pedra) |
| Fern | vegetação (samambaia) | Blender (lâminas contínuas UV, textura fronde) | `fern.blend`, `build_nature.py` | `assets/models/nature/fern.glb` | Integrado (sub-bosque, 90 instâncias) |
| Bush | vegetação (arbusto c/ bagas) | Blender (talos + cartões de folha + bagas) | `bush.blend`, `build_nature.py` | `assets/models/nature/bush.glb` | Integrado (arbustos + coleta de bagas) |
| Cabin (Shell+Roof) | construção (casa do jogador) | Blender (frame de madeira, telhas, varanda) | `cabin.blend`, `build_house.py` | `assets/models/buildings/cabin.glb` | Integrado (nós CabinShell/CabinRoof; cutaway via find_child) |
| Axe | ferramenta | Blender (perfil varrido, cabo curvo) | `axe.blend`, `build_character.py` | `assets/models/tools/axe.glb` | Integrado (apoiado na varanda da cabana; versão equipável é proposta) |
| Farfalho | criatura | Blender (massas orgânicas, núcleo emissivo) | `farfalho.blend`, `build_character.py` | `assets/models/creatures/farfalho.glb` | Integrado (modelo da criatura; animação squash/bob por código) |

| Well/Bench/Lamp_Post/Notice_Board | props da praça | Blender 5.0.1 (bmesh, `build_plaza.py`) | `well.blend`, `bench.blend`, `lamp_post.blend`, `notice_board.blend` | `assets/models/plaza/*.glb` | Integrado (v0.5; colisores equivalentes + vidro do lampião via material compartilhado) |

## Texturas

| Nome | Origem | Arquivo | Uso |
|---|---|---|---|
| leaf_atlas | numpy no Blender (folha pintada procedural) | `assets/textures/nature/leaf_atlas.png` | Cartões de folha (árvore, arbusto) |
| fern_frond | numpy no Blender (fronde com folíolos) | `assets/textures/nature/fern_frond.png` | Lâminas da samambaia |

Nota: a importação do Godot também extrai cópias `assets/models/nature/
<asset>_<material>.png`; são derivados dos `.glb`, não fontes.

## Previews (evidência visual, Cycles CPU)

`source_assets/blender/preview_tree.png`, `preview_rock.png`, `preview_fern.png`,
`preview_bush.png`, `preview_cabin.png`, `preview_farfalho.png`, `preview_axe.png`, `preview_well.png`, `preview_bench.png`, `preview_lamp_post.png`, `preview_notice_board.png` (v0.5).

## Ainda procedurais (blockout consciente)

Personagem do jogador, NPCs, mercearia, oficina, casas simples, poço, cercas,
móveis restantes: `scripts/art/model_kit.gd`. Migração gradual planejada (ver ROADMAP). (Na v0.5, poço/banco/lampião/quadro da praça migraram para Blender.)

## Piloto 2D — Farfalho (render 3D→2D, 2026-12-11)
| Farfalho 2D (sheets) | criatura 2D | Blender 5.0.1 ortográfico + Cycles CPU 16 amostras; composição PIL | `farfalho_2d.blend`, `build_farfalho_2d.py`, `compose_farfalho_sheets.py` | `prototype-2d/assets/sprites/farfalho/farfalho_{idle,walk,happy,tired}.png` (128px/célula, 3 linhas down/up/side+flip) | Piloto integrado em `AnimatedSprite2D`; SVG antigo fallback quando sheets ausentes |
Tempos crus medidos: modelagem+animação+render 28s (T0=1797006853→1797006881, 60 frames 320px, incl. startup); composição PIL 1s (1797006895→1797006896); import Godot 4s. Integração Godot não medida separadamente.

## Fase 2 lote 1 — jogador + vegetacao 2D (parcial, 2026-12-11)

| Nome | Tipo | Origem | Fonte (.blend + script) | Exportado | Estado |
|---|---|---|---|---|---|
| Jogador 2D | personagem | Blender 5.0.1 Cycles ortografico transparente | `player_2d.blend`, `build_player_2d.py` (16s, T0=1797032651, 30 frames 320px) + `compose_player_sheets.py` (1s, T0=1797032667) | `prototype-2d/assets/sprites/player/player_idle.png` 512x384 (4 cols) + `player_walk.png` 768x384 (6 cols), celula 128 | Integrado (SheetBody idle/walk [down,up,side]+flip_h, escala 0.34; fallback SVG). Smoke 57/57, shot+motion inspecionados |
| Vegetacao 2D (10 props) | props estaticos | Blender 5.0.1 Cycles ortografico transparente | `vegetation_2d.blend`, `build_vegetation_2d.py` (11s, T0=1797032790, 10 frames 480px) + `compose_vegetation_props.py` (margem 16px apos touches_edge na 1a execucao) | `prototype-2d/assets/sprites/{tree,tree_stump,rock,rock_depleted,bush,bush_depleted,fern,moss_stone,sapling,glowshroom}.png` (tree 192x256, sapling 128x160, demais 128x128; alfa 0-255) | Integrado (gather via GatherData.prop_scale; decors world.gd com fallback SVG). Tileset/construcoes/NPCs pendentes |

Licenca: producao propria. Frames brutos (player2d_frames/, vegetation2d_frames/) NAO versionados.

## Fase 2 lote 2 — acampamento e construcoes 2D (parcial, 2026-12-11)

| Nome | Tipo | Origem | Fonte (.blend + script) | Exportado | Estado |
|---|---|---|---|---|---|
| Acampamento 2D (6 props) | props estaticos | Blender 5.0.1 Cycles ortografico transparente | `camp_2d.blend`, `build_camp_2d.py` (rodada final 7s T0=1797034148, 6 frames 480px; composicao 0s T0=1797034159) + `compose_camp_props.py` | `prototype-2d/assets/sprites/{tent,logs,campfire,workbench,nest}.png` 128x128 + `flame.png` 64x128; alfa 0-255, sem tocar borda, pes ancorados (base em y=124) | Integrado (camp world.gd com fallback SVG e escalas tent 68/128, logs 42/128, campfire 34/128, flame 20/64 com _flame_base corrigido; bancada/ninho via BuildingData.prop_scale 0.5/0.375 em building.gd). Smoke 62/62, shot+motion inspecionados. Tileset/chao e NPCs pendentes |
Licenca: producao propria. Frames brutos camp2d_frames/ NAO versionados (apagados apos inspecao). Desvio de paleta registrado: flame_orange #D95F26 (emissao 0.8) fora da paleta fechada de 16, usado por legibilidade da chama; nao e paleta nova aprovada. Amostragem de pixels da flame.png final: laranja saturado presente (ex. 184,88,32).

## Jogador ancora — revisao do modelo (2026-12-11, decisao DEC-011)
| Nome | Tipo | Origem | Fonte (.blend + script) | Exportado | Estado |
|---|---|---|---|---|---|
| Jogador 2D ancora | personagem | Blender 5.0.1 Cycles ortografico transparente | `player_2d.blend` regenerado por `build_player_2d.py` (15s T0=1797035181, 30 frames 320px) + `compose_player_sheets.py` (0s) | `prototype-2d/assets/sprites/player/player_idle.png` 512x384 + `player_walk.png` 768x384, celula 128, alfa 0-255 | Revisado como ancora visual: cabeca maior com tufo de cabelo, peito creme, cachecol maior, calca marrom, pernas/botas mais grossas, bracos afastados do tronco, mochila e lanterna maiores. Mesma paleta fechada, sem cor nova. Smoke 62/62, shot+motion inspecionados (crop temporario apagado). NPCs futuros devem seguir esta proporcao; nenhum NPC foi criado neste lote |
Licenca: producao propria. Frames brutos player2d_frames/ NAO versionados (apagados apos inspecao).

## Jogador — correção de membros ligados (2026-12-11)
| Nome | Tipo | Origem | Fonte (.blend + script) | Exportado | Estado |
|---|---|---|---|---|---|
| Jogador 2D (correção) | personagem | Blender 5.0.1 Cycles ortografico transparente | `player_2d.blend` regenerado por `build_player_2d.py` (14s T0=1797035963, 30 frames 320px) + `compose_player_sheets.py` (0s) | `prototype-2d/assets/sprites/player/player_idle.png` 512x384 + `player_walk.png` 768x384, celula 128, alfa 0-255 | Membros ligados ao corpo: pernas nascem dentro do quadril, ombros embutidos no tronco com ombreiras, peito creme embutido, fivela e botoes, solas nas botas, mochila encostada com aba, lanterna assentada na mao/quadril. Mesma paleta fechada, mesmo contrato de sheet, `player.gd` intocado. Smoke 62/62, shot+motion inspecionados (incl. crop temporario apagado) |
Licenca: producao propria. Frames brutos player2d_frames/ NAO versionados (apagados apos inspecao). Pendente por ordem do responsavel: arvores menos "massinha" e diagnostico do travamento ao jogar.

## Farfalho-ancora 3D (DEC-012, 2026-12-11)
| Nome | Tipo | Origem | Fonte (.blend + script) | Exportado | Estado |
|---|---|---|---|---|---|
| Farfalho ancora 3D | criatura rigada | Blender 5.0.1, low-poly flat shading, paleta fechada do slice 3D (`palette.gd`) | `farfalho_anchor.blend`, `build_farfalho_3d_anchor.py` (execucao limpa 4s; script contem as correcoes medidas de skin/persistencia de animacao) + `preview_farfalho_anchor.png` | `assets/models/creatures/farfalho_anchor.glb` (+`.import`): 18 malhas skinnadas, 1 skin/10 juntas (hips/chest/head/ear_L/R/leg_L/R/foot_L/R/tail), 4 clipes esqueleticos `idle/walk/interact/tired` (30 canais cada), 10 materiais | Integrado PRELIMINAR: `AssetLibrary.farfalho_anchor()`; `farfalho.gd` usa os clipes por estado (EAT->interact, SLEEP/REST->tired, andando->walk, senao idle) com fallback para `farfalho()` + bob/squash legacy quando o AnimationPlayer/clipes faltam. Smoke 3D 40/40 (7s). `--shot` 3D exit 0 (10s): a criatura NAO apareceu no enquadramento da captura inspecionada — leitura em jogo do ancora segue nao verificada; verificado: preview Blender de frente (nucleo emissivo, olhos/glint, bochechas, pes) + GLB por JSON (anims/skins) |
Licenca: producao propria. Modelo antigo `farfalho.glb` preservado como fallback (nao apagado). Frames/previews temporarios nao versionados alem do preview nomeado.

## Registro de áudio

### De `AUDIO_REGISTER.md`
## Estado atual (2026-12-11)

Todo o áudio do jogo é **sintetizado em runtime** (procedural, sem arquivos):
sons de UI, passos, coleta, interações, criatura e ambiências são gerados por
código no autoload de áudio (`Audio.play_at(...)` etc.). Não há músicas nem
gravações externas versionadas — portanto não há problemas de licença hoje,
mas também não há a identidade sonora final desejada pelo responsável.

## Inventário atual (runtime)

| Som | Origem | Arquivo-fonte | Licença | Estado |
|---|---|---|---|---|
| Passos, coleta, UI, interações | Síntese procedural GDScript | — (código) | Própria | Em uso (protótipo) |
| Vocalizações do Farfalho ("creature", "creature_happy") | Síntese procedural | — (código) | Própria | Em uso (protótipo) |
| Ambiente/sonhos sonoros do mundo | Síntese procedural | — (código) | Própria | Em uso (protótipo) |

## Plano (proposta da IA — ver AGENT_ANALYSIS)

- Produzir offline (Audacity/LMMS/Reaper) e versionar em `assets/audio/`:
  música (tema principal, vila, floresta, noite, tensão/crise, recuperação),
  ambiência (vento, pássaros, insetos, água, fogo), SFX por superfície e por
  ferramenta, vocalizações por criatura.
- Buses: Master, Music, Ambience, SFX, UI, Dialogue, Creature, com volumes
  configuráveis e áudio espacial 3D onde couber.
- Cada arquivo novo entra nesta tabela com origem, software, licença e estado
  antes de ser usado. Nenhuma música comercial protegida.

## Roadmap e próximos passos

### De `ROADMAP.md`
Legenda: Ideia → Planejado → Em desenvolvimento → Implementado → Testado →
Validado por jogadores.

## Visão de longo prazo (do responsável)
Mundo aberto pós-apocalíptico em recuperação: múltiplos biomas e comunidades,
criaturas como identidade central, propriedade evolutiva, rotina de vida,
economia entre vilas, eventos dinâmicos, áudio/música originais,
"sonhar é de graça" com execução incremental e inteligente.

## Sistemas fundamentais
- [x] Vertical slice jogável (vila, casa, floresta, NPCs, criatura, evento) — Testado
- [x] Pipeline Blender → glTF com fontes `.blend` — Testado (6 assets + arbusto)
- [ ] Personagem/NPCs rigados com animações esqueléticas — Planejado (Fase D)
- [ ] Prédios restantes em Blender (mercearia, oficina, casas) — Planejado
- [ ] Texturas procedurais/baked (casca, pedra, madeira, telha) — Planejado
- [ ] LODs e variações de vegetação (pinheiro etc.) — Planejado
- [ ] Ferramentas equipáveis com uso (machado corta árvore) — Planejado
- [ ] Construção/reforma da propriedade — Planejado
- [ ] Agricultura (solo→plantar→regar→colher→cozinhar; Farfalho/fertilizante) — Planejado
- [ ] Áudio/música originais com buses e registro — Planejado (ver AUDIO_REGISTER)
- [ ] UI com identidade própria + mapa/diário — Planejado

## Próximos protótipos
1. **Fase D — Vertical slice de qualidade:** jogador/NPC rigados; prédios
   restantes; texturas; clique: medição de FPS/draw calls com assets novos.
2. **Fase E — Expansão tecnológica:** 2 regiões conectadas, streaming,
   persistência e mapa de descoberta.
3. **Fase F — Conteúdo:** novos biomas/comunidades/espécies sobre a pipeline
   validada (sem conteúdo em massa antes disso).

## Experimentos
- LOD por visibility range com 2–3 meshes da mesma árvore.
- Variação de cor por instância (uniformes de material) para quebrar repetição.
- Samambaia/pinheiro como segunda espécie de floresta.

## Riscos
Ver `AGENT_ANALYSIS_AND_PROPOSALS.md` §Riscos e auditoria item 9.

## Marcos de produção
- M1 (2026-12-11): pipeline Blender validada + 6 assets integrados + docs.
- M2: vertical slice de qualidade (personagens/prédios/texturas).
- M3: duas regiões conectadas com persistência.
- M4: áudio original completo + UI final.

## Resumo de sessões (SESSION_LOG)

### De `SESSION_LOG.md`
## 2026-12-11 — v0.5: praça em Blender + fix do glitch ao andar (push GitHub)
- Branch: `prototype-3d` · Remote: `origin` github.com/omurilomota/faunsted.
- Objetivo desta sessão: fechar a v0.5 (praça Blender + fix BUG-008),
  validar com capturas/import/smoke e atualizar o GitHub.
- Mudanças: `build_plaza.py` + 4 `.blend`/`.glb` em `assets/models/plaza/`
  (poço, banco, lampião, quadro); `asset_library.gd` com colisores
  equivalentes + luz no grupo `lamp_light` + vidro via material compartilhado;
  `village.gd _build_plaza()` usando `AssetLibrary.*`; câmera em
  `_physics_process`, `physics_interpolation=true`, snap dinâmico 0.6/0.0.
- Testes: previews Blender aprovados; import headless exit 0; smoke 40/40
  (1965 nós, exit 0); `--shot` com shot_plaza/shot_night inspecionadas e
  aprovadas (modelos em cena, lampião aceso à noite). `--perf` NÃO rodado —
  sem FPS novo a declarar. Vídeo de gameplay segue pendente (lote seguinte).
- Erros: ERR-007 (lambda capture freed x2) e ERR-008 (ObjectDB leaked x8,
  subiu de 6) seguem ABERTOS/não bloqueantes, registrados honestamente.
- Pendências: lote de gameplay (vídeo curto apagado depois + cenários
  scriptados loja/fazenda/coleta/baú/bancada/rádio/mural/poço/diálogo/HUD) e
  implementação das lacunas encontradas; personagens rigados em Blender.
- Commit/tag: ver VERSIONS.md (v0.5.0 anotada no commit de encerramento).


Datas ISO; horário America/Sao_Paulo.

## 2026-12-11 — Versionamento explícito (v0.1.0–v0.4.0)
- Criado `docs/VERSIONS.md` com o mapa de versões e a regra de tagging.
- Tags anotadas: `v0.2.0` em `cf23380`, `v0.3.0` em `4cbc587`,
  `v0.4.0` em `8e387b0` (`v0.1.0` já existia em `382bf7d`).
- Regra: tag só no commit que encerra uma grande entrega testada;
  correções isoladas seguem como commit normal.

## 2026-12-11 — Cena principal real em main.tscn (árvore autoral)
- Branch: `prototype-3d`.
- Objetivo: transformar `main.tscn` em cena de jogo real e jogável, aberta
  no editor com a estrutura montada (não só nós criados por código).
- Mudanças: `main.tscn` instância DayNight/Village/Actors-Player/CameraRig/
  HUD; sub-cenas autorais player/camera_rig/hud/day_night/village/villager/
  farfalho; scripts adotam nós com fallback; `main.gd` vira glue; nó Terrain
  autoral em `village.tscn` adotado por `_build_terrain()`.
- Testes: import headless exit 0; smoke 40/40 (2011 nós); `--shot` 7 PNGs
  regeneradas e inspecionadas. `--perf` NÃO rodado nesta sessão.
- Erros: ERR-007 (lambda capture freed x2, não bloqueante) e ERR-008
  (ObjectDB leaked at exit) registrados como ABERTOS.
- Pendências: construções continuam geradas sob `Village/Generated`; HUD
  interno em `_build()`; extrair prédios para sub-cenas; rodar `--perf`.

## 2026-12-11 — Auditoria + pipeline Blender + integração + documentação
- Branch: `prototype-3d` · Commit inicial: `ba4d079`.
- Objetivo: executar a primeira entrega do Master Prompt (auditoria de 12
  itens + primeira evolução concreta de arte no Blender integrada à Godot,
  com evidências visuais e documentação permanente).
- Investigações: estado do repo e testes; viabilidade Blender headless
  (5.0.1); previews Cycles; importação glTF na Godot.
- Mudanças:
  - Criada a pipeline em `source_assets/blender/` (blib + 3 geradores) e
    gerados árvore, rocha, samambaia, arbusto, cabana, machado e Farfalho
    (`.blend` + `.glb` + previews + 2 texturas procedurais).
  - Integração: `scripts/art/asset_library.gd`; `village.gd` (cabana,
    natureza Blender, samambaias, machado na varanda); `farfalho.gd`
    (modelo novo com wrappers de animação).
  - Documentação completa em `docs/` (auditoria de 12 itens, decisões, bugs,
    erros, assets, áudio, roadmap, playtests, logs) e capturas `tests3d/`
    atualizadas.
- Testes: import Godot (exit 0); smoke **40/40** exit 0 sem SCRIPT ERROR;
  `--shot` regenerou 7 capturas e a inspeção confirmou a integração.
  Desempenho com assets novos **não** re-medido nesta sessão (pendente).
- Erros relevantes: ERR-001..006; bugs BUG-001..007 (todos corrigidos).
- Pendências: personagens rigados; prédios restantes; LODs/_texturas de
  material; machado equipável; áudio original; medição de performance;
  playtest humano (registrar em PLAYTESTS).
- Commit final: registrado no corpo da mensagem de encerramento da sessão.
- Próximo passo: Fase D — vertical slice de qualidade (personagens em
  Blender com rig, prédios restantes, re-medir FPS/draw calls).

## 2026-12-11 — Transição canônica 2D (Fase 0 + piloto Farfalho)
- Branch prototype-3d sobre ec34337. 3D preservado como histórico (DEC-009); tags v0.1.0..v0.5.0 intocadas, nenhuma nova.
- Feito/verificado: docs Fase 0, Blender 28s/60 frames, PIL 1s, import/smoke 50/50/shot com inspeção.
- Não validado: vídeo (limitação declarada), playtest humano 20-30min, save/load, áudio, UI final, outras criaturas.
- Próxima ação única: Fase 2 — base de arte no padrão do piloto (tileset/vegetação + jogador renderizado).

## 2026-12-11 — Fase 2 lote 1: jogador + vegetacao no padrao do piloto
- Branch prototype-3d sobre ce5958e (harness --motion). 3D preservado; tags v0.1.0..v0.5.0 intocadas; sem tag nova (lote parcial).
- Feito/verificado: geradores Blender jogador (16s/30 frames) + vegetacao 10 props (11s), composicao PIL com celulas travadas e checagem de alfa/borda, integracao player.gd (SheetBody idle/walk + flip, fallback SVG) e props PNG via GatherData.prop_scale/HarvestNode/world.gd decors com fallback SVG; import exit 0 (5s), smoke 57/57 exit 0 (6s), --shot exit 0 (8s) inspecionado shot_02, --motion exit 0 (14s) frames walk inspecionados; grep error|warning = 0 nas saidas observadas.
- Limitacoes: sem playtest humano; sem video; tileset/construcoes/NPCs fora do lote; glowshroom emissivo fora da paleta 16; --perf nao rodado.
- Proxima acao unica: continuar Fase 2 nos lotes seguintes (tileset/construcoes/NPCs) ou validar escala fina de sapling/debris em zoom antes de declarar base de arte completa.

## 2026-12-11 — Fase 2 lote 2 (acampamento + construcoes)
- Pedido do usuario: "continue com tudo." Autonomia total dentro da direcao travada (2D top-down, Blender e a fonte, fallback SVG sem regressao).
- Entregue: 6 props do acampamento renderizados no Blender e integrados (tenda, troncos, fogueira, chama, bancada, ninho); validacao import 4s exit 0, smoke 62/62 exit 0 (6s), shot 9s e motion 14s inspecionados, grep error|warning = 0.
- Erros no caminho registrados em ERRORS_AND_WARNINGS.md (ERR-009): SyntaxError de parenteses na tenda corrigido; laminas de caixa da tenda ilegíveis em 2 rodadas — substituidas por prisma triangular; chama palida nas descricoes automaticas — refeita em gotas saturadas e confirmados pixels laranja por amostragem.
- Nao feito de proposito: NPCs e tileset/chao (lotes seguintes), playtest humano (tempo jogado 0), video, --perf, tag nova (lote parcial).

## 2026-12-11 — Conversa de direcao, DEC-011 e jogador ancora
- O responsavel colou um diagnostico externo que questionava se a transicao 2D tinha sido autorizada. Conferido no repo: main/develop no 2D, prototype-3d com slice 3D historico e README contraditorio (topo 2D, corpo chamando o 3D de nova direcao). Perguntado com opcoes claras: alvo (2D), problema visual (asset ancora) e registro (corrigir ja). Respostas do responsavel: "2D e o alvo", "Um asset-ancora bem feito", "Corrigir ja". Depois, asset concreto escolhido: o jogador.
- Registrado: DEC-011 em DECISIONS.md + tabela do README corrigida (commit b161f0e pushado, tag v0.5.0 intacta, sem tag nova). DEC-008 ganhou confirmacao datada sem apagar o historico.
- Nota de processo do responsavel: aprovou a abordagem de perguntas com opcoes em casos ambiguos ("Gostei dessa abordagem cheia de perguntas sempre em casos assim, foi muito boa, anotar."). A regra anotada em IMPLEMENTATION_LOG: direcao ou asset principal ambiguo vira pergunta curta com opcoes e recomendacao; a resposta vira DECISIONS.md antes da execucao ampla. Detalhes menores dentro de decisoes ja aprovadas seguem autonomos.
- Entregue em seguida: jogador refeito como ancora no mesmo pipeline Blender (cabeca/tufo, peito creme, calca marrom, membros mais grossos, mochila/lamparina maiores), paleta fechada mantida, sem mudanca de codigo no engine. Validacao: Blender 15s, import 3s, smoke 62/62 6s, shot 9s e motion 14s inspecionados, grep limpo. Limites: tempo humano jogado 0, sem video validado, sem --perf; NPCs e tileset seguem como lotes seguintes.

## 2026-12-11 — Correcao do jogador: membros ligados
- Pedido do responsavel apos a ancora: membros separados do corpo; ligar ao corpo + mais detalhe. Ordem: jogador, arvores, travamento (ao jogar).
- Feito/verificado: `build_player_2d.py` com ombros/quadris sobrepostos ao tronco, ombreiras, solas, fivela/botoes, aba da mochila; Blender 14s (T0=1797035963, 30 frames), composicao 0s; import 3s exit 0; smoke 62/62 exit 0 (6s); shot 9s e motion 15s (89 frames) inspecionados, incl. crop temporario apagado; grep error|warning = 0. `player.gd` intocado, fallback SVG preservado, sem tag nova.
- Limitacoes: tempo humano jogado 0, sem video validado, `--perf` nao rodado. Proxima acao unica: lote das arvores menos "massinha" no mesmo pipeline; depois diagnostico medido do travamento ao jogar.

## 2026-12-11 — DEC-012: direcao volta ao 3D
- Responsavel colou diagnostico externo contra a trava 2D. Conferido no repo: DEC-008 trava 2D, DEC-011 registra reconfirmacao anterior, slice 3D preservado em v0.5.0; farfalho.gd/character_rig.gd confirmam animacao procedural sem clipes (diagnostico de producao procede; afirmacao de decisao unilateral nao esta provada no repo).
- Perguntas com opcoes: "Voltar ao 3D" + "Farfalho-ancora 3D". Registrado DEC-012 (revoga DEC-008/011 sem apagar historico) e README invertido. prototype-2d/ preservado como historico, sem apagar nada.
- Proxima acao unica: validar a base 3D (smoke/shot da raiz) e modelar o Farfalho-ancora 3D autoral com rig + animacao esqueletica; trocar o bob procedural so com clipe presente e fallback.

## 2026-12-11 — Farfalho-ancora 3D entregue (DEC-012)
- Depois da DEC-012: gerador novo `build_farfalho_3d_anchor.py` com rig (10 ossos) + 4 clipes esqueleticos, flat shading, paleta do slice 3D. Dois erros de exportacao medidos e corrigidos (malha em osso sem skin; acoes sem fake user sumiam) — forma final no gerador, reproduzivel em 4s.
- Integracao com fallback: `farfalho.gd` usa o ancora so com AnimationPlayer+clipes; senao volta ao modelo legado + bob/squash. Validacao: Blender 4s exit 0; GLB conferido por JSON; import 5s; smoke 40/40 em 7s (apos corrigir var duplicada `moving`); shot 10s inspecionado — criatura fora do enquadramento, leitura em jogo nao verificada (preview Blender sim).
- Proxima acao unica: ver o ancora em jogo (capturar a criatura em close) antes de declarar a regua aprovada; depois humanoides com rig/clipes.

## 2026-12-11 — Fundacao A1-A4 (prompt externo)
- Pedido: prompt colado pede ordem A1-A4 -> B -> C/D, auditoria antes de agir, sem avancar para B sem A estavel. Tratado como: auditoria + lote A1-A4 apenas. README/DECISIONS desatualizados ignorados como fonte (DEC-012 vigente); nenhum dos dois tocado. B/C/D auditados e registrados como pendentes, sem codigo novo.
- Hashes de controle: HEAD inicial `576679ad45409c1a0ef7346d3308d75f1e64c04d`; tag v0.5.0 presente e intacta; nenhuma tag nova criada. Sujeira pre-existente: `source_assets/blender/*.import` untracked, fora do commit.
- Feito/verificado: A1 paredes perimetro 88 m + kill plane/respawn no ultimo ponto seguro; A2 safe_margin 0.04 jogador/moradores; A3 SpringArm margin 0.1 + near 0.08 conferido + telhado oculto sempre com jogador dentro; A4 roughness/specular 0.18 + variacao facetada do chao. SSAO tentado e removido (Mobile nao suporta, ERR-010). Erro proprio de edicao (`reginha` em village.gd) corrigido antes da validacao (ERR-011).
- Testes: baseline import 3s/smoke 40/40 6s; final import 3s exit 0, smoke 40/40 em 6s (grep error|warning = 3 herdados ERR-007/008), shot 9s exit 0 grep 0 com plaza/house/forest inspecionadas.
- Limites: tempo humano jogado = 0; sem playtest; travamento nao reproduzido; close do Farfalho em jogo pendente; `--perf` nao rodado.
- Proxima acao unica: lote B na ordem do prompt (B3 HUD 1 linha ja diagnosticada, depois B1/B2) ou captura do Farfalho em close — decisao do responsavel antes de escalar arte.

## 2026-12-11 — B3: ponte Needs -> HUD
- Continuacao apos o lote A1-A4 (89fe14e). Correcao de 1 linha em needs.gd ligando Needs.changed a Bus.needs_changed (BUG-011 CORRIGIDO no codigo). Validacao: import 4s, smoke 40/40 6s, shot 9s com plaza inspecionada; grep so herdados ERR-007/008. Sem playtest humano. Proxima acao unica: B2 pulo (pequeno, isolado) ou B1 humanoides com rig — decisao do responsavel.

## 2026-12-11 — Lote amplo: tudo o pendente possivel (DEC-013)
- Pedido do responsavel: fazer literalmente tudo o pendente, quebrando a regra de lote unico; escopo maximo seguro em codigo Godot. B1 (humanoides Blender completos), C3 (chunking 180 m), playtest humano e video adiados com registro honesto.
- Feito: B2 pulo (Space) + pose jump; B4 machado/picaretas equipaveis (R), bonus +2, swing, picareta na bancada; C1 objetivo diario rotativo com recompensa 1x/dia; HUD objetivo/ferramenta/cor de fase; C2 aceno do morador perto; D juntas visiveis + tilt/escala de arvores + visibility_range fern/bush/rock.
- Testes: import exit 0 apos ERR-012 (tholder) corrigido; smoke 52/52 exit 0, 0 SCRIPT ERROR; shot exit 0 com plaza/forest inspecionadas (HUD objetivo/ferramenta visivel); perf: 644,4 FPS, 1995 nos, 816 draw calls. Sem playtest humano (tempo jogado = 0).
- Limites: BUG-012 segue INVESTIGANDO; objetivo pode nao pagar se inventario cheio no momento (registrado); sem tag nova (lote parcial).
- Proxima acao unica: playtest humano curto no jogo real (ou B1 humanoides Blender) — decisao do responsavel.

## 2026-12-11 — Correções pós-feedback: tutorial/HUD/placas/forja/machado (DEC-014)
- Pedido do responsável: sem tutorial, HUD preta fora da paleta, placas dentro das casas (oficina/mercearia), forja nunca achada e machado equipado de lado.
- Feito: HUD creme/pergaminho; painel "COMO JOGAR" na abertura + H + pausa; placas no jardim da frente olhando para a praça; forja externa ao lado da oficina (chaminé, brasa, luz); `ToolHolder` a 90° em todo `set_tool` + perfil do machado revisto (BUG-013..016).
- Testes: import exit 0; smoke **62/62** exit 0 (2048 nós) após tornar a espera do pulo robusta no teste; `--shot` exit 0 com `shot_workshop`/`shot_help`/`shot_plaza`/`shot_forest`/`shot_axe_side` inspecionadas (limite: machado visto de costas, orientação provada pelo check numérico). Shots não inspecionadas revertidas via `git checkout`.
- Limites: tempo humano jogado = 0; sem playtest humano; BUG-012 segue INVESTIGANDO; sem tag nova (lote pontual parcial). Lixo local fora do commit: `source_assets/blender/*.import` untracked pré-existentes.
- Próxima ação única: playtest humano curto no jogo real (tutorial H, HUD clara, placas/forja, machado na mão e travamento BUG-012) — decisão do responsável.

