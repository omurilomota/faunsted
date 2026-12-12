# ASSET_REGISTER — Registro de assets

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
