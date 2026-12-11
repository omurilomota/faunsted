# DECISIONS — Registro de decisões

Formato: ID · Data · Contexto · Decisão · Origem · Alternativas ·
Justificativa · Consequências · Status.

## DEC-001 — Renderer Mobile (Vulkan) como padrão
- Data: sessão anterior (prototype-3d).
- Contexto: Compatibility gerava 2.229 draw calls / 268,1 FPS; Mobile
  596,6 FPS / 519 draw calls (RTX 4060, 1280×720, vsync off), mesma aparência.
- Decisão: usar Mobile; documentar Compatibility como fallback.
- Origem: IA (medição). Status: **aprovada na prática** (em uso).

## DEC-002 — Pipeline artística Blender → glTF é o caminho oficial de assets
- Data: 2026-12-11.
- Contexto: prompt do responsável exige Blender de verdade, `.blend` fonte +
  `.glb`, e proíbe tratar primitivas como arte final.
- Decisão: criar `source_assets/blender/` com biblioteca `blib.py` (bmesh,
  materiais Principled, UV smart project, export glTF com apply+Y-up) e um
  script gerador por conjunto (natureza, personagem/criatura, casa).
- Origem: responsável (exigência) + IA (implementação). Status: **aprovada**.

## DEC-003 — Primeiro conjunto de assets: árvore, rocha, casa, ferramenta, criatura, vegetação
- Data: 2026-12-11.
- Decisão: entregar `tree_temperate`, `rock_boulder`, `cabin`, `axe`,
  `farfalho`, `fern` (+ `bush` como vegetação extra), cada um com `.blend`,
  `.glb` e preview renderizado.
- Origem: responsável. Status: **aprovada e implemented** (ver ASSET_REGISTER).

## DEC-004 — Cabana do jogador em Blender; demais prédios seguem procedurais por ora
- Data: 2026-12-11.
- Contexto: a cabana precisa manter interior mobiliado, colisões e cutaway de
  telhado; trocar tudo de uma vez arrisca regressões.
- Decisão: cabana 7×6 m modelada com nós separados `CabinShell`/`CabinRoof`;
  interior continua usando o kit procedural `ModelKit._furnish`; mercearia,
  oficina e casas simples permanecem procedurais até seus próprios assets.
- Alternativas: trocar todos os prédios (rejeitada: escopo/risco);
  manter tudo procedural (rejeitada: viola o prompt).
- Origem: IA. Status: aprovada (experimental validada).

## DEC-005 — Folhagem como cartões com alpha-scissor (não alpha blend)
- Data: 2026-12-11.
- Contexto: glTF exporta folhas como BLEND; blend ordena mal e custa mais.
- Decisão: no loader (`AssetLibrary`), materiais com "leaf"/"fern" no nome
  viram `TRANSPARENCY_ALPHA_SCISSOR` (limiar 0.35) e double-sided.
- Origem: IA. Status: aprovada.

## DEC-006 — Texturas de folha/fronde geradas proceduralmente (numpy no Blender)
- Data: 2026-12-11.
- Decisão: gerar `leaf_atlas.png` e `fern_frond.png` por script no pipeline,
  versionadas em `assets/textures/nature/` (também extraídas pela importação
  do glTF como `<asset>_<material>.png`).
- Origem: IA. Status: aprovada.

## DEC-007 — Previews de assets via Cycles CPU headless
- Data: 2026-12-11.
- Contexto: Workbench/EEVEE não são confiáveis em background headless.
- Decisão: `render_preview()` usa Cycles CPU, 24 amostras, com flag
  `SKIP_PREVIEW=1` para rebuilds rápidos.
- Origem: IA. Status: aprovada.
