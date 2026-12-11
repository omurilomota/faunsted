# VERSIONS — Mapa de versões do FAUNSTEAD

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

## Próxima versão (prevista, ainda não entregue)

Candidata a **v0.5.0**: construções como sub-cenas próprias (começando pela
cabana, depois mercearia/oficina) e/ou personagens rigados em Blender —
somente quando implementado e testado. Ver `ROADMAP.md`.
