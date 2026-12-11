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
