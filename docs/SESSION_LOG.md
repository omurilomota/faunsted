# SESSION_LOG — Diário de sessões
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
