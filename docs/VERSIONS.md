# VERSIONS — Versões e tags

Regra: tag só no commit que encerra uma grande entrega testada de ponta
a ponta. Correção pequena vira commit normal, sem versão nova.

Cada grande atualização entregue de verdade ganha uma versão explícita
(`vMAJOR.MINOR.PATCH`) com tag git anotada no commit correspondente e uma
entrada aqui. Não se cria versão para commit pequeno ou correção isolada:
isso continua sendo commit normal no histórico.

## Regra de versionamento

- **MINOR sobe** a cada grande entrega integrada e testada (nova cena,
  novo sistema, novo pipeline de arte).
- **PATCH sobe** para correções e ajustes dentro de uma entrega já versionada,
  quando valerem um novo marco.
- A tag aponta para o commit que **encerra** a entrega (o último commit
  testado dela), nunca para um commit intermediário.
- Toda entrada aqui registra: data, branch, commit, escopo entregue,
  testes executados de verdade e limitações conhecidas. Nada entra como
  “concluído” sem estar implementado e verificado.

## v0.1.0 — Protótipo 2D completo

- **Data:** 2026-12-11 · **Branch:** `main`/`develop` (tag já existente)
- **Commit:** `382bf7d` 📝 docs: documenta visão, controles, arquitetura, testes e limitações
- **Escopo:** mundo 2D em quatro regiões, jogador 8 direções + câmera + sonda
  de interação, criatura Farfalho com FSM/personalidade/recrutamento,
  construções (bancada, ninho, produção), HUD/card da criatura/objetivos/
  menu de construção, inventário e coleta, teste headless do ciclo completo.
- **Testes (registrados na época):** teste headless do ciclo completo.
- **Estado:** preservado em `prototype-2d/`; não evolui mais.

## v0.2.0 — Vertical slice 3D de vida, vila e sobrevivência

- **Data:** 2026-12-11 · **Branch:** `prototype-3d`
- **Commit:** `cf23380` ✨ feat(3d): entrega a vertical slice 3D de vida, vila e sobrevivência
- **Escopo:** vila 3D completa (casa mobiliada, praça, mercearia, oficina,
  fazenda, floresta), primeira pessoa com `V`, relógio dia/noite, necessidades,
  3 NPCs com rotina, Farfalho domesticável, evento CALM/TENSION/CRISIS/
  RECOVERY, coleta/inventário/comércio, progressão e HUD, áudio procedural.
- **Testes (registrados na época):** smoke 40/40; capturas em `tests3d/`.
- **Arquivamento do 2D:** `2d4ad41` 🚚 chore(2d): arquiva o protótipo 2D em prototype-2d/

## v0.3.0 — Pipeline Blender e assets-modelo integrados

- **Data:** 2026-12-11 · **Branch:** `prototype-3d`
- **Commit:** `4cbc587` ✨ feat(3d): pipeline Blender com 6 assets integrados à vila
- **Escopo:** pipeline Blender 5.0.1 headless (`blib.py`, geradores de
  natureza/personagem/cabana), assets com `.blend` fonte + `.glb` (árvore
  temperada, rocha, samambaia, arbusto, cabana Shell/Roof, machado, Farfalho),
  texturas procedurais de folha/fronde, `asset_library.gd` com correção
  alpha-scissor, documentação permanente em `docs/`.
- **Testes (registrados na época):** import Godot exit 0; smoke 40/40;
  `--shot` com 7 capturas inspecionadas.

## v0.4.0 — Cena principal real montada em main.tscn

- **Data:** 2026-12-11 · **Branch:** `prototype-3d`
- **Commit:** `8e387b0` 🏗️ main.tscn vira cena de jogo real: sub-cenas autorais instanciadas e main.gd reduzido a glue
- **Escopo:** `main.tscn` com árvore autoral instanciada (DayNight, Village
  com Terrain autoral e Actors, Player em Actors, CameraRig, HUD),
  sub-cenas `player/camera_rig/hud/day_night/village/villager/farfalho`,
  scripts adotando nós autorais com fallback, `main.gd` reduzido a glue.
- **Testes (registrados nesta entrega):** import headless exit 0;
  smoke 40/40 (2011 nós); `--shot` 7 PNGs regeneradas e inspecionadas.
  `--perf` não rodado nesta versão.
- **Limitações conhecidas:** construções ainda geradas sob
  `Village/Generated`; interior do HUD em `hud.gd _build()`; ERR-007/008
  abertos (ver `ERRORS_AND_WARNINGS.md`).

## v0.5.0 — Praça em Blender + fix do glitch ao andar

- **Data:** 2026-12-11 · **Branch:** `prototype-3d`
- **Commit:** `1babe3d` ✨ feat(3d): praça em Blender e fix do glitch ao andar (v0.5)
- **Escopo:** modelos Blender reais da praça (`build_plaza.py` + `.blend` +
  `.glb` em `assets/models/plaza/`): poço de pedra com telhado/manivela/balde,
  banco de réguas com ferro, lampião com vidro via material compartilhado e
  luz no grupo `lamp_light`, quadro de avisos com papéis. Footprints,
  colisores e gameplay preservados; primitivas do `ModelKit` seguem como
  fallback. Fix BUG-008: follow da câmera em `_physics_process`,
  `physics_interpolation=true` e `floor_snap_length` dinâmico (0.6/0.0).
- **Testes (registrados nesta entrega):** previews Blender aprovados;
  import headless exit 0; smoke 40/40 (1965 nós, exit 0); `--shot` com
  `shot_plaza`/`shot_night` inspecionadas e aprovadas (modelos em cena,
  lampião aceso à noite). `--perf` NÃO rodado — sem FPS novo a declarar.
- **Limitações conhecidas:** personagens/NPCs e demais construções seguem
  procedurais (`model_kit.gd`); sem LODs; ERR-007 (lambda capture freed x2)
  e ERR-008 (ObjectDB leaked x8, subiu de 6) ABERTOS, não bloqueantes;
  vídeo/cenários scriptados das interações não cobertas pelo smoke ficam
  para o lote seguinte (ver SESSION_LOG).

## Transição 2D canônica — sem tag nova (decisão registrada)
- Data: 2026-12-11 · Branch: `prototype-3d` · Commit: o que encerra esta entrada (ver git log).
- Escopo: Fase 0 documental (DEC-008/009/010) + piloto Farfalho 2D renderizado do Blender integrado em `prototype-2d` (AnimatedSprite2D, fallback SVG).
- Testes: import exit 0; smoke 2D 50/50; --shot 4 PNGs (3 inspecionadas). Sem playtest humano/vídeo/save-load — por isso SEM tag nova (regra: tag só em entrega grande verificada de ponta a ponta; fatia 20–30min não validada).
- Limitações: resto da arte 2D provisória; Fases 2–7 plano em VERTICAL_SLICE.md.

## Fase 2 lote 1 — sem tag nova (lote parcial)
- Data: 2026-12-11 · Branch: `prototype-3d` · Commit: o que encerra esta entrada (ver git log).
- Escopo: jogador renderizado (sheets idle/walk) + 10 props de vegetacao no padrao do piloto, integrados com fallback SVG. Tileset, construcoes e NPCs Nara/Ivo/Tala seguem para lotes seguintes.
- Testes: import exit 0 (5s); smoke 57/57 exit 0 (6s); --shot exit 0 (8s) inspecionado; --motion exit 0 (14s) frames inspecionados; grep error|warning = 0 nas saidas observadas. Sem playtest humano/video/save-load/audio/UI final — por isso SEM tag nova.
- Limitacoes: Fase 2 continua parcial; glowshroom emissivo #8FE8D8 fora da paleta 16; --perf nao rodado.

## Próxima versão (prevista, ainda não entregue)

Candidatas: Fase 2 da transição 2D (base de arte no padrão do piloto); além disso, lote de gameplay/lacunas (loja, fazenda, coleta, baú, bancada,
rádio, mural, poço, diálogo/HUD — testar scriptado e implementar o que
estiver pela metade), construções como sub-cenas próprias (começando pela
cabana, depois mercearia/oficina) e/ou personagens rigados em Blender —
somente quando implementado e testado. Ver `ROADMAP.md`.

## Fase 2 lote 2 — sem tag nova (lote parcial)
- Data: 2026-12-11 · Branch: `prototype-3d` · Commit: o que encerra esta entrada (ver git log).
- Escopo: acampamento e construcoes renderizados (tent/logs/campfire/flame/workbench/nest) integrados com fallback SVG. Tileset/chao e NPCs Nara/Ivo/Tala seguem para lotes seguintes.
- Testes: import exit 0 (4s); smoke 62/62 exit 0 (6s); --shot exit 0 (9s) inspecionado; --motion exit 0 (14s) frames inspecionados; grep error|warning = 0 nas saidas observadas. Sem playtest humano/video/save-load/audio/UI final — por isso SEM tag nova. Tags v0.1.0..v0.5.0 preservadas.
- Limitacoes: Fase 2 continua parcial; flame_orange #D95F26 fora da paleta 16 (desvio de legibilidade registrado); --perf nao rodado.

## Jogador ancora — sem tag nova (lote parcial)
- Data: 2026-12-11 · Branch: `prototype-3d` · Commit: o que encerra esta entrada (ver git log).
- Escopo: jogador refeito como ancora visual no padrao do piloto (proporcao, paleta fechada, sheets regeneradas), sem criar NPCs nem tileset. Direcao 2D reconfirmada na DEC-011 (commit anterior b161f0e).
- Testes: Blender 15s exit 0; composicao 0s exit 0; import exit 0 (3s); smoke 62/62 exit 0 (6s); --shot exit 0 (9s) inspecionado; --motion exit 0 (14s) frames inspecionados; grep error|warning = 0 nas saidas observadas. Sem playtest humano/video/save-load/audio/UI final — por isso SEM tag nova. Tags v0.1.0..v0.5.0 preservadas.
- Limitacoes: Fase 2 continua parcial (tileset/chao e NPCs pendentes); rosto pequeno em tamanho de jogo permanece ressalva visual; --perf nao rodado.

## Jogador correcao de membros — sem tag nova (lote parcial)
- Data: 2026-12-11 · Branch: `prototype-3d` · Commit: o que encerra esta entrada (ver git log).
- Escopo: jogador com membros ligados ao corpo + detalhe (ombreiras, solas, fivela/botoes, aba da mochila), mesma paleta e contrato; `player.gd` intocado. Arvores e travamento ao jogar pendentes por ordem do responsavel.
- Testes: Blender 14s exit 0 (T0=1797035963); composicao 0s exit 0; import exit 0 (3s); smoke 62/62 exit 0 (6s); --shot exit 0 (9s); --motion exit 0 (15s, 89 frames); grep error|warning = 0 nas saidas observadas. Sem playtest humano/video — por isso SEM tag nova. Tags v0.1.0..v0.5.0 preservadas.
- Limitacoes: Fase 2 parcial; travamento nao diagnosticado (causa nao localizada); `--perf` nao rodado.

## Farfalho-ancora 3D — sem tag nova (lote parcial)
- Data: 2026-12-11 · Branch: `prototype-3d` · Commit: o que encerra esta entrada (ver git log).
- Escopo: Farfalho-ancora 3D autoral rigado (4 clipes esqueleticos) integrado com fallback ao modelo legado; DEC-012 restaurada a direcao 3D na entrega anterior. Humanoides e demais assets na regua: pendentes.
- Testes: Blender 4s exit 0; GLB por JSON (anims/skins); import exit 0 (5s); smoke 3D 40/40 exit 0 (7s); --shot exit 0 (10s) inspecionado (criatura fora do enquadramento). Sem playtest humano — por isso SEM tag nova. Tags v0.1.0..v0.5.0 preservadas.
- Limitacoes: ancora nao visto em close no jogo; playback nao confirmado em movimento; CharacterRig procedural nos humanoides intocado.
