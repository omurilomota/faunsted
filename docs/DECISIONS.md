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

## DEC-008 — Alvo canônico é 2D top-down com sprites renderizados de 3D
- Data: 2026-12-11.
- Contexto: documento de transição colado pelo responsável trava o jogo como
  2D top-down (gameplay/colisão/navegação 2D) com peso/sombreado de 3D via
  render ortográfico no Blender; `prototype-2d/` já provava o loop completo
  (45/45 no smoke próprio) e o slice 3D era o desvio de escopo.
- Decisão: o desenvolvimento canônico passa a ser o 2D top-down; arte de
  personagem/criatura nasce no Blender e é renderizada para sprite sheets
  transparentes (3 azimutes + flip = 4 direções), integrada com
  `AnimatedSprite2D`. Alternativa vetorial/SVG fica como fallback de
  migração, não como arte final. Detalhe em `ART_DIRECTION.md`/
  `ART_BIBLE.md`/`PIPELINE_2D.md`; escopo e aceite em `VERTICAL_SLICE.md`.
- Origem: responsável (texto colado + 'voce decide tudo').
- Status: aprovada e em execução (Fase 0 feita; piloto Fase 1 em curso).
- Confirmação posterior: em 2026-12-11 o responsável reconfirmou nesta
  conversa que o 2D é o alvo e que o 3D fica como histórico (ver DEC-011).
  O status acima permanece aprovado, agora com confirmação direta e datada.

## DEC-009 — Slice 3D preservado como histórico; nada é apagado
- Data: 2026-12-11.
- Decisão: `scenes/main/main.tscn` 3D, `assets/models/`, histórico git e tags
  `v0.1.0`..`v0.5.0` ficam intocados como referência histórica. A branch
  `prototype-3d` continua sendo a branch de trabalho do repo nesta entrega —
  renomear/migrar branch é decisão de repo fora deste escopo e não será feita
  sozinho. O pipeline Blender 3D (`blib.py`, `build_*.py`, `.blend/.glb` da
  praça/natureza) segue reutilizável como biblioteca de modelagem para o
  pipeline 2D, sem reescrever o jogo 3D publicado.
- Origem: responsável (preservar protótipo/histórico) + IA. Status: aprovada.

## DEC-010 — O piloto do Farfalho 2D é a régua de qualidade para todo asset futuro
- Data: 2026-12-11.
- Contexto: o risco principal do documento de transição é consistência — um
  asset bom ao lado de um médio vira colagem. 'Impecável' é padrão verificável
  (paleta fechada, célula/pivô travados, fonte `.blend` versionada, validação
  por smoke+shot), não adjetivo.
- Decisão: nenhum asset novo entra na build 2D sem passar pelo mesmo
  pipeline e pela mesma régua do piloto (Fase 1). SVG/primitiva antiga só
  permanece onde ainda não houve migração, declarada como provisória nos
  docs — nunca como arte final. Se o piloto reprovar na validação
  (import/smoke/shot inspecionado), a alegação de viabilidade é rebaixada e
  registrada, não disfarçada.
- Origem: responsável (critério do documento colado) + IA (operacionalização).
- Status: aprovada; régua aplicada a partir do piloto Farfalho 2D.

## DEC-011 — Direção reconfirmada pelo responsável: 2D é o alvo; 3D é histórico
- Data: 2026-12-11.
- Contexto: um diagnóstico externo questionou se a transição para 2D tinha
  sido autorizada ou decidida pelo agente sozinho, porque o corpo do README
  ainda chamava o slice 3D de nova direção. O responsável revisou e decidiu
  nesta conversa, com registro separado de proposta e decisão.
- Decisão: o alvo oficial é o jogo 2D top-down em `prototype-2d/`. O slice 3D
  na raiz fica preservado como histórico (tag `v0.5.0`), sem trabalho novo.
  A correção desta decisão inclui tirar do README a frase que chamava o 3D
  de nova direção atual.
- Origem: responsável (escolha direta nesta conversa). Status: **aprovada**.
- Consequência prática: o próximo passo de arte é um asset-âncora bem feito
  no padrão final, para medir os demais assets; o asset concreto será
  escolhido com o responsável antes de produzir. DEC-008 segue aprovada e
  ganha a confirmação datada acima; esta DEC-011 não apaga o histórico.

## DEC-012 — Direção revogada: volta ao 3D em terceira pessoa; 2D fica preservado
- Data: 2026-12-11.
- Contexto: o responsável colou um diagnóstico externo que questiona a trava
  2D (DEC-008/011). Conferido no repo antes de perguntar: o topo do README
  trava o 2D como alvo canônico, a DEC-011 registra confirmação do 2D em
  conversa anterior, e o slice 3D está preservado na tag v0.5.0 sem trabalho
  novo. A afirmação do texto de que o agente decidiu sozinho não está provada
  pelo repo (a DEC-011 diz o contrário); o que o repo confirma é o diagnóstico
  de produção: o Farfalho 3D usa modelo Blender com bob/squash procedural no
  corpo (`scripts/creatures/farfalho.gd`) e os humanoides usam o
  `CharacterRig` procedural (`scripts/art/character_rig.gd`), sem animação
  esquelética importada — blockout + procedural = "massinha".
- Decisão: revogar a trava 2D da DEC-008/011. O alvo canônico volta a ser o
  3D em terceira pessoa (slice na raiz). O `prototype-2d/` fica preservado
  como histórico, sem apagar nada. O primeiro passo é um Farfalho-âncora 3D
  autoral: modelo low-poly estilizado com flat shading, rig e animação
  esquelética (idle/walk/interact/tired), na paleta fechada do slice 3D
  (`scripts/art/palette.gd`). Esse asset vira a régua; o que não bater não
  entra. DEC-008/010/011 ficam registrados como histórico desta decisão.
- Origem: responsável (escolha direta nesta conversa, "Voltar ao 3D" +
  "Farfalho-âncora 3D"). Status: **aprovada**.

## DEC-013 — Lote amplo B2/B4/C1/C2/D parcial (pulo, ferramentas, objetivo diário)
- Data: 2026-12-11.
- Contexto: o responsável pediu fazer "literalmente tudo o que tem de pendente", quebrando a regra de lote único pequeno. Escopo máximo seguro em código Godot foi executado; B1 (humanoides esqueléticos Blender) e C3 (chunking do terreno) seguem adiados por exigirem pipeline/malha própria sem ganho medido, e playtest humano/vídeo seguem pendentes.
- Decisão: pulo (Space, `JUMP_VELOCITY=6.0`, pose `jump` no rig), ferramentas equipáveis (R cicla machado/picaretas possuídas; machado inicial; picareta craftável na bancada após o martelo por 2 sucata + 2 madeira; bônus +2 em madeira/pedra com swing de 0,55 s), objetivo diário rotativo (madeira 8 → pedra 6 → fruta 6, recompensa 5 moedas + XP survival 15 uma vez/dia), HUD com objetivo/ferramenta/fase, aceno do morador parado a <3,5 m, juntas visíveis no rig humanoide, variação de tilt/escala nas árvores GLB e `visibility_range` em fern (55 m)/bush (65 m)/rock (70 m).
- Origem: responsável ("faça literalmente tudo" + verificação padrão atual). Status: **aprovada; implementada e validada por import/smoke 52/52/`--shot`/`--perf` (644 FPS, 1995 nós nesta máquina); sem playtest humano**. Sem tag nova (lote parcial).

## DEC-014 — Correções pós-feedback: HUD clara, tutorial, placas/forja externas e machado para frente
- Data: 2026-12-11.
- Contexto: feedback literal do responsável: "O jogo está péssimo ainda, não tem um tutorial, a HUD com fundo preto que não combina com o jogo, as placas entram dentro das casas tipo oficina, mercearia. Tem uma forja que nunca achei, o machado está equipado de lado no personagem."
- Decisão: HUD em painéis creme/pergaminho na paleta da vila (texto escuro legível, borda de madeira); tutorial "COMO JOGAR" visível na abertura do jogo normal e reabrível com H, com controles e onde fica cada lugar; placas MERCEARIA/OFICINA no jardim da frente, olhando para a praça, nunca dentro da parede; forja externa do lado de fora da oficina, com chaminé, brasa e luz, sinalizada no tutorial; `ToolHolder` girado 90° em X em todo `set_tool`, com o cabo +Y apontando para frente em vez de para o cotovelo.
- Origem: responsável (feedback direto nesta conversa). Status: **aprovada; implementada e validada por import exit 0, smoke 62/62 e shots `shot_workshop`/`shot_help`/`shot_plaza`/`shot_forest` inspecionadas; sem playtest humano**. Sem tag nova (lote pontual parcial).
