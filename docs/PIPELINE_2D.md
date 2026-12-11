# PIPELINE_2D — Blender → sprite sheet → Godot (passo a passo literal)

- Data: 2026-12-11 · Ferramentas: Blender 5.0.1 headless, Python+Pillow
  (composição), Godot 4.7 (`AnimatedSprite2D` + `AtlasTexture`/`SpriteFrames`
  montados em código). `blib.py` é a biblioteca-base (bmesh, materiais
  Principled com hex sRGB→linear, sem operadores de contexto frágeis).

## Fluxo por asset animado

1. **Modelar** (`source_assets/blender/build_<asset>_2d.py`):
   partes separadas sob raiz (`Root → BodyRig → {corpo, barriga, olhos,
   núcleo, orelhas, rabo} + 4 patas com pivô no quadril`). Materiais só com
   cores da paleta de `ART_DIRECTION.md`.
2. **Animar** com keyframes procedurais em Python: uma ação por clipe
   (`idle`, `walk`, `happy`, `tired`), poses por função do tempo
   `pose(clip, t)` — antecipação/assentamento incluídos.
3. **Renderizar** cada clipe em 3 azimutes (frente −Y, costas +Y, perfil +X),
   câmera ortográfica travada (mesmo `ortho_scale`/centro em tudo), fundo
   transparente, Cycles CPU, luz-chave que acompanha o azimute.
   Saída: `source_assets/blender/<asset>2d_frames/<clip>_<dir>_<frame>.png` (320×320).
4. **Compor** (`compose_<asset>_sheets.py`, Pillow): reduz cada frame para a
   célula 128×128 mantendo o enquadramento fixo e monta
   `prototype-2d/assets/sprites/<asset>/<asset>_<clip>.png` com linhas
   [frente, costas, perfil].
5. **Integrar** no Godot: `CreatureSpecies` (ou equivalente) recebe as sheets
   (`idle_sheet` etc.) + `sheet_cell=128`; o ator monta `SpriteFrames` em
   código fatiando a sheet em `AtlasTexture`s. Sem sheets → fallback para a
   arte antiga (SVG), para nunca quebrar a cena no meio de uma migração.
6. **Validar**: import headless do `prototype-2d` + smoke com checks do
   sprite (animações existem, troca walk/tired) + `--shot` inspecionado.
7. **Registrar**: `ASSET_REGISTER.md` (fonte `.blend`, sheets, tempo real por
   etapa medido no relógio), `IMPLEMENTATION_LOG.md`, e o `.blend` versionado.

## Comandos (valores reais desta máquina)

```bash
BLENDER="/c/Program Files/Blender Foundation/Blender 5.0/blender.exe"
GODOT="/c/Users/muril/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"

"$BLENDER" --background --factory-startup --python source_assets/blender/build_farfalho_2d.py
python source_assets/blender/compose_farfalho_sheets.py
"$GODOT" --headless --editor --path prototype-2d --import --quit
"$GODOT" --headless --path prototype-2d -- --smoke
"$GODOT" --path prototype-2d -- --shot
```

Após qualquer `.png` novo em `prototype-2d/assets/`, rodar o import antes de
executar (ver ERR-003/BUG-006 nos docs do slice 3D: headless trava sem import).

## Regras que não se negociam

- Mesma câmera ortográfica para todos os frames/direções do asset (senão o
  sprite "dança" no engine).
- Fonte `.blend` e script gerador versionados **junto** da sheet; sprite sem
  fonte não entra.
- Medição de tempo por etapa com relógio do sistema (`date +%s`), registrada
  no `ASSET_REGISTER.md` — nada de estimativa inventada.
- Erro de pipeline vira entrada em `ERRORS_AND_WARNINGS.md` no mesmo dia;
  alegação rebaixada, nunca disfarçada.
- O slice 3D (`assets/models/`, `scenes/main/main.tscn` 3D) **não** é tocado
  por este pipeline: ele é histórico preservado (DEC-009).
