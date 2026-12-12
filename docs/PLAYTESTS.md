# PLAYTESTS — Registro de testes e experiências

> Até 2026-12-11, as verificações foram automatizadas (headless) e por
> inspeção visual de capturas — **não** houve playtest com jogadores humanos.
> Não confundir os dois tipos de evidência.

## 2026-12-11 — Smoke automatizado pós-integração Blender
- Versão: `prototype-3d` (pós-integração, pré-commit desta sessão).
- Cenário: suíte headless `tests3d/smoke.gd` via `--smoke`.
- Resultado: **40/40, 0 falhas**, exit 0, sem SCRIPT ERROR.
- Problemas encontrados durante o processo: BUG-005 (nó do telhado),
  BUG-006/ERR-002/ERR-003 (import/tipagem) — todos corrigidos e re-testados.

## 2026-12-11 — Inspeção visual por capturas automatizadas
- Método: `--shot` (renderer Mobile) gerou 7 imagens; inspeção de
  `shot_house.png`, `shot_forest.png`, `shot_creature.png`.
- Observado: interior da cabana funciona (cutaway esconde o telhado com a
  câmera fora e o jogador dentro); floresta usa as árvores Blender com
  sub-bosque; criatura Blender presente no mundo com HUD de estado.
- Limitação: inspeção de imagens, não jogo contínuo — animações, colisões de
  coleta e sensação de movimento precisam de playtest humano/manual.

## Sessões anteriores (registradas no histórico)
- Renderer comparado por medição: Mobile 596,6 FPS/519 draw calls vs
  Compatibility 268,1 FPS/2.229 (RTX 4060, 1280×720, vsync off).
- Protótipo 2D: suíte própria 45/45.

## Próximos playtests (planejados)
- Manual: coletar madeira/bagas/pedra sobre os nós Blender; entrar/sair da
  cabana (cutaway nos dois modos de câmera); domesticar o Farfalho com o
  modelo novo; performance com a floresta cheia em máquina modesta.
- Com jogadores: primeira sessão (chegar, explorar, voltar para casa) e
  sessão longa de rotina (coleta→fabricação→cozinha→descanso).

## 2026-12-11 — Impressão do agente: piloto 2D Farfalho (NÃO playtest humano)
- Método: smoke 2D headless 50/50 + inspeção de frames Blender e de shot_01/02/03.
- Observado: Farfalho renderizado legível (frente/perfil/cansado/feliz), integrado no Bosque e trabalhando na bancada.
- Limitação: tempo humano jogado = 0; vídeo NÃO gravado (sem ferramenta de captura configurada); não é playtest de 20–30 min nem valida ritmo/sensação.

## 2026-12-11 — Inspecao em movimento via --motion (impressao do agente, nao playtest humano)
- Harness novo captura sequencias do Farfalho andando nas 4 direcoes, idle, happy e tired; inspecionados frames soltos em tamanho real.
- Observado: trocas de direcao/clip coerentes com o log `[motion]`; criatura pequena na tela (1280x720) — leitura fina da pose exige zoom de frame, nao foi feita nesta passada.
- Limitacoes: tempo humano jogado continua 0; sem video; nao valida ritmo/sensacao de jogador.

## 2026-12-11 — Impressao do agente: Fase 2 lote 1 jogador+vegetacao (NAO playtest humano)
- Metodo: smoke 2D 57/57 + inspecao de shot_02_bosque e frames --motion walk_down/walk_right em tamanho real.
- Observado: jogador renderizado andando (SheetBody walk_side/walk_down) junto ao Farfalho; arvores, rochas, arbusto, samambaias e cogumelos renderizados legiveis no Bosque; prompts de coleta seguem funcionando (smoke).
- Limitacoes: tempo humano jogado = 0; frames inspecionados, nao video assistido; sem zoom fino de pose; ritmo/sensacao nao validados.

## 2026-12-11 — Fase 2 lote 2 (revisao por frames, nao playtest humano)
- Tempo humano jogado: 0. Nenhuma sessao humana de jogo; evidencia visual apenas do harness (--shot/--motion com frames sequenciais inspecionados; nao e video/playback validado).
- Frames inspecionados no lote 2: shot_01_acampamento.png, shot_04_construir.png, crop ampliado temporario do acampamento (apagado apos inspecao), motion walk_down/f05.png. Leitura: tenda triangular legivel, chama laranja em escala correta sobre a fogueira, bancada/ninho legiveis; patch claro no flanco da tenda e ponto de refinamento futuro.

## 2026-12-11 — Jogador ancora (revisao por frames, nao playtest humano)
- Tempo humano jogado: 0. Nenhuma sessao humana; evidencia visual apenas do harness (--shot/--motion com frames sequenciais inspecionados; nao e video/playback validado).
- Frames inspecionados: sheets novas player_idle/player_walk em tamanho real, shot_01_acampamento.png, crop ampliado temporario do jogador no shot (apagado apos inspecao) e motion walk_down/f05.png. Leitura: jogador mais distinguivel (peito creme, calca marrom, botas, cabeca maior); rosto continua pequeno em tamanho de jogo, ressalva registrada para refinamento futuro.

## Jogador corrigido — membros ligados (revisao por frames, nao playtest humano)
- Tempo humano jogado: 0. Evidencia: harness --shot/--motion (frames sequenciais, nao video/playback validado).
- Frames inspecionados: shot_01_acampamento.png, motion walk_down/f05.png, walk_up/f05.png, idle/f03.png e crop ampliado temporario (apagado). Leitura: bracos/pernas encostados no tronco, sem separacao visivel; peito creme/calca marrom/botas legiveis. Frames nao provam fluidez nem sensacao de jogo.

## Farfalho-ancora 3D (revisao por frames/preview, nao playtest humano)
- Tempo humano jogado: 0. Evidencia: preview Blender do ancora (frente: nucleo emissivo, olhos com glint, bochechas, pes, orelhas) + shot 3D do jogo (criatura fora do enquadramento; jogador/paisagem/prompt legiveis).
- Nao verificado: clipes em movimento no jogo (walk/interact/tired), escala percebida em close, quao bem o flat shading le na cena real. Frames nao sao video nem playtest.
