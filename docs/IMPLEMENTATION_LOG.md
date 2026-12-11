# IMPLEMENTATION_LOG — Registro de implementação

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
