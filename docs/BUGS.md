# BUGS — Registro de bugs

Status possíveis: ABERTO · INVESTIGANDO · CORRIGIDO · AGUARDANDO TESTE ·
REABERTO · NÃO REPRODUZIDO · ADIADO.

Este arquivo também guarda, no fim, os erros de produção registrados
(`ERRORS_AND_WARNINGS.md`, juntado aqui em 2026-12-11) e os testes de
jogo (`PLAYTESTS.md`, juntado aqui em 2026-12-11). Vozes separadas:
bug = comportamento errado; erro = falha nossa em produção/teste;
playtest = evidência humana ou automatizada, sem misturar.

## BUG-001 — Copa da árvore lia como "balões" sobre o tronco
- Data: 2026-12-11 · Categoria: arte/modelagem · Gravidade: média
- Ambiente: Blender 5.0.1 headless, preview Cycles.
- Esperado: copa com silhueta de folhagem.
- Observado: poucas massas lisas grandes dominavam a silhueta; cartões de
  folha afundados/escuros não apareciam.
- Causa: clusters grandes demais, subdivisão alta, textura escura, cartões a
  0.92× do raio (dentro da massa).
- Correção: mais clusters menores (subdiv 1), cartões a 1.04× do raio, textura
  de folha mais clara. Arquivo: `build_nature.py` (`build_tree`).
- Regressão: preview `preview_tree.png` + `shot_forest.png`. Status: **CORRIGIDO**.

## BUG-002 — Samambaia lia como tiras empilhadas
- Data: 2026-12-11 · Categoria: arte/modelagem · Gravidade: média
- Observado: cada fronde parecia uma pilha de cartões idênticos.
- Causa: textura única repetida por cartão, sem continuidade ao longo da fronde.
- Correção: textura de fronde dedicada (`fern_frond.png`) em lâmina contínua
  com UV ao longo do comprimento; caules em tubo.
- Regressão: `preview_fern.png`. Status: **CORRIGIDO**.

## BUG-003 — Rocha virou bloco verde ("ilha flutuante")
- Data: 2026-12-11 · Categoria: arte/modelagem · Gravidade: média
- Observado: tampa de musgo flutuante cobria quase toda a rocha; facetas em
  lâmina (subdiv 1 + ruído alto).
- Correção: esfera subdiv 2 com ruído moderado; musgo apenas em faces com
  normal.z > 0.66 e altura > 0.66r, cor mais escura; pedra menor encostada.
- Regressão: `preview_rock.png`. Status: **CORRIGIDO**.

## BUG-004 — Cabeça do machado lia como placa quadrada
- Data: 2026-12-11 · Categoria: arte/modelagem · Gravidade: média
- Observado: wedge reto via de frente parecia chapa com bloco central.
- Causa: perfil em caixa (8 vértices), sem varredura nem fio de corte.
- Correção: perfil varrido extrudado em Y afinando até 0.007 no fio, placas
  de bochecha escuras dos dois lados.
- Regressão: `preview_axe.png`. Status: **CORRIGIDO**.

## BUG-005 — "Node not found: CabinRoof" na cutaway da cabana
- Data: 2026-12-11 · Categoria: integração Godot · Gravidade: alta
- Passos: abrir o jogo; `_process` da vila busca o nó do telhado.
- Observado: erro no log; telhado nunca esconderia (cutaway quebrado).
- Causa: a importação glTF aninha os meshes sob um nó intermediário; busca
  direta `get_node("CabinRoof")` falha (confirmado com script de debug:
  `find_child` recursivo encontra).
- Correção: `root.find_child("CabinRoof", true, false)` em `_build_cabin`.
- Regressão: smoke 40/40 + `shot_house.png` (interior visível com telhado
  oculto). Status: **CORRIGIDO**.

## BUG-006 — Smoke travava logo após adicionar assets `.glb`
- Data: 2026-12-11 · Categoria: integração Godot · Gravidade: alta
- Observado: processo headless nunca terminava; log parado.
- Causa: novos `.glb` sem importação (sem `.import`) e classe global
  `AssetLibrary` ainda não registrada — cenas/scripts falhavam e o loop
  principal não encerrava no modo smoke.
- Correção: `godot --headless --editor --path . --import --quit` após gerar
  assets; ver ERR-003. Status: **CORRIGIDO** (procedimento documentado).

## BUG-007 — Árvores de coleta sumiram da cena (regressão de edição)
- Data: 2026-12-11 · Categoria: código · Gravidade: alta
- Observado: durante a integração, um `str_replace` removeu `add_child(tree)`
  dos pontos de madeira; as 8 árvores coletáveis não entrariam na cena.
- Detecção: revisão por `code_search` antes do teste final (sem evidência de
  execução com o erro em produção — corrigido antes do smoke final).
- Correção: restaurar `add_child(tree)`. Status: **CORRIGIDO**.

## BUG-008 — Glitch/jitter do personagem e da câmera ao andar
- Data: 2026-12-11 · Categoria: integração Godot/movimento · Gravidade: média
- Observado: personagem "travando"/glitching ao andar (não travava de fato —
  tremor visual ao mover).
- Causa provável: `CameraRig._process` (por frame de render) seguindo um
  jogador que move em `_physics_process` (60 Hz fixo) sem interpolação de
  física — dessincronia render/física; agravada por `floor_snap_length`
  curto padrão em declives/degraus.
- Correção: follow/suavização da câmera movidos para `_physics_process`;
  `common/physics_interpolation=true` em `project.godot`; `floor_snap_length`
  dinâmico no jogador (0.6 no chão, 0.0 no ar) em `player_3d.gd`.
- Verificação: import headless exit 0; smoke 40/40; `--shot` regenerado sem
  erro de script. Status: **CORRIGIDO** (revisão visual por vídeo pendente no
  lote de gameplay; não declarar FPS novo sem rodar `--perf`).

## BUG-009 — Queda do mapa: sem perimetro nem kill plane (A1)
- Data: 2026-12-11 · Categoria: fundacao/fisica · Gravidade: alta
- Observado (auditoria de codigo + sintoma do responsavel): terreno 180x180 sem paredes de borda e sem kill plane; fora do HeightMap o corpo caia para sempre.
- Causa: ausencia total dos dois mecanismos em terrain.gd/player_3d.gd (confirmado por leitura, nao por playtest nesta sessao).
- Correcao: paredes invisiveis em +/-88 m no StaticBody do terreno (quinas sobrepostas, y -2..10) + kill plane em y<-8 com respawn no ultimo ponto seguro (is_on_floor dentro do perimetro).
- Regressao: import 3s exit 0; smoke 40/40 em 6s; --shot 9s. Sem playtest humano: queda manual nao foi executada em jogo.
- Status: **CORRIGIDO no codigo; AGUARDANDO TESTE em jogo**.

## BUG-010 — Camera mostrava forro/telhado dentro das casas (A3)
- Data: 2026-12-11 · Categoria: camera/interior · Gravidade: media
- Observado: cutaway so ocultava o telhado quando a camera estava fora; com a camera dentro, o forro ocupava a vista.
- Causa: condicao `player_inside and not camera_inside` em village.gd; SpringArm com margin 0.25 maior que o recomendado.
- Correcao: `roof.visible = not player_inside`; margin 0.1 em camera_rig.gd/.tscn; near 0.08 conferido e mantido.
- Regressao: shot_house inspecionada (interior legivel, sem forro) + smoke 40/40.
- Status: **CORRIGIDO** (validado por shot headless; sem playtest humano).

## BUG-011 — HUD de necessidades nao atualiza em tempo real (B3, NAO corrigido neste lote)
- Data: 2026-12-11 · Categoria: UI/sinais · Gravidade: media
- Observado (sintomas 3/4 do responsavel + auditoria): barras da HUD so atualizam no _ready.
- Causa localizada: `Bus.needs_changed` tem ouvinte no hud.gd, mas ninguem o emite; needs.gd emite o sinal proprio `changed` (e well.gd tambem), que a HUD nunca escuta.
- Correcao proposta (lote B, 1 linha): needs.gd conectar/emitir `Bus.needs_changed` junto de cada `changed.emit()` (ou hud.gd escutar Needs.changed). Nao aplicada: ordem A antes de B.
- Status: **CORRIGIDO** (2026-12-11, lote B3: ponte em needs.gd; smoke 40/40 + shot; sem playtest humano).

## BUG-012 — Travamento em partes do mapa (A2, causa nao reproduzida)
- Data: 2026-12-11 · Categoria: movimento/colisao · Gravidade: media
- Observado: sintoma relatado ao jogar; terreno e malha unica HeightMap (sem emendas entre pecas) e snap dinamico ja existia.
- Acao: safe_margin do jogador e moradores de 0.04 (padrao 0.08). Sem playtest humano nesta sessao, a causa NAO foi reproduzida nem confirmada.
- Atualizacao 2026-12-11 (DEC-013): `--perf` medido: 644,4 FPS medio, 1995 nos, 816 draw calls, 907 objetos (RTX 4060, maquina do responsavel). FPS alto sem causa reproduzida nao prova ausencia de travamento em jogo (pode ser hitch de frame, questao de percecao ou hardware diferente).
- Status: **INVESTIGANDO** (nao declarar corrigido sem reproducao em jogo).

## BUG-013 — Machado equipado de lado no personagem
- Data: 2026-12-11 · Categoria: arte/modelagem · Gravidade: média
- Observado (feedback do responsável): machado equipado de lado; o cabo +Y do modelo apontava para o cotovelo e a cabeça lia como bloco.
- Correção: `holder.rotation_degrees = Vector3(90, 0, 0)` aplicado em todo `set_tool` em `character_rig.gd` (antes só na criação do holder); perfil da cabeça revisto em `ModelKit.axe_tool()` (`model_kit.gd`), com a cabeça deslocada para o lado da lâmina.
- Regressão: smoke 62/62 com check numérico do holder a 90° em X; `shot_axe_side.png` inspecionada mostra a ferramenta na mão, mas de costas — a prova da orientação é o check numérico, não o close. Status: **CORRIGIDO no código** (sem playtest humano).

## BUG-014 — HUD com fundo preto que não combinava com o jogo
- Data: 2026-12-11 · Categoria: UI/identidade visual · Gravidade: média
- Observado (feedback do responsável): painéis escuros/preto sobre a vila clara.
- Correção: painéis creme (`Color(0.955,0.91,0.82,0.92)`), texto marrom escuro, botões pergaminho e fundos de barra claros em `hud.gd`.
- Regressão: `shot_plaza`/`shot_forest`/`shot_workshop`/`shot_help` inspecionadas com HUD creme legível (relógio, objetivo, ferramenta, CONDIÇÃO). Status: **CORRIGIDO** (validado por shot; sem playtest humano).

## BUG-015 — Sem tutorial
- Data: 2026-12-11 · Categoria: onboarding/UI · Gravidade: alta
- Observado (feedback do responsável): nenhum tutorial/controles na abertura.
- Correção: painel "COMO JOGAR" visível na abertura do jogo normal (não em `--smoke/--shot/--perf`), tecla H (`help` em `project.godot`) para abrir/fechar, botão "Como jogar (H)" e linha de controles na pausa; inclui onde fica cada coisa, com a forja externa.
- Regressão: smoke com checks de ação `help` e abre/fecha do painel; `shot_help.png` inspecionada com o painel legível. Status: **CORRIGIDO no código** (sem playtest humano).

## BUG-016 — Placas dentro das casas e forja nunca encontrada
- Data: 2026-12-11 · Categoria: mundo/wayfinding · Gravidade: alta
- Observado (feedback do responsável): placas MERCEARIA/OFICINA entravam dentro das casas; a forja não era achável.
- Correção: placas reposicionadas no jardim da frente (`shop.to_global(Vector3(2.2,0,5.6))`, `workshop.to_global(Vector3(-2.2,0,6.3))`), olhando para a praça; nova forja externa `_make_outdoor_forge(workshop)` do lado de fora da oficina (pedra, coifa, chaminé, brasa emissiva, `OmniLight3D`, bigorna, troncos, colisor).
- Regressão: smoke com checks de forja/placa fora da parede frontal; `shot_workshop.png` inspecionada mostrando a placa OFICINA e a estrutura de pedra com chaminé e brasa ao lado da oficina. Status: **CORRIGIDO no código** (sem playtest humano).

## Erros e avisos de produção

### De `ERRORS_AND_WARNINGS.md`
Nunca apagar entradas após corrigir; atualizar o status.

## ERR-007 — Lambda capture freed durante o smoke da cena autoral
- Data: 2026-12-11 · Ferramenta: Godot 4.7.2 (`--headless -- --smoke`)
- Mensagem: `ERROR: Lambda capture at index 0 was freed. Passed "null" instead.`
  (2 ocorrências, entre "crise muda o clima" e "recuperação reabre o comércio").
- Avaliação: não bloqueante — o smoke seguiu e passou 40/40. Suspeita inicial:
  callable/lambda de tween ou sinal capturando nó liberado durante a troca
  de estado do evento da vila; causa não confirmada (não afirmar sem reproduzir).
- Status: ABERTO (investigar se reaparecer; monitorar em sessões futuras).

## ERR-008 — ObjectDB instances leaked at exit (smoke e --shot)
- Data: 2026-12-11 · Ferramenta: Godot 4.7.2
- Mensagens: `WARNING: 8 ObjectDB instances were leaked at exit` (smoke, v0.5 — subiu de 6) e
  `WARNING: 2 ObjectDB instances were leaked at exit` (--shot).
- Avaliação: execuções terminam com exit 0 e resultados válidos; vazamento
  provável ligado ao encerramento via `quit()`/modo headless. Não registrado
  como sucesso limpo. Contagem no smoke da v0.5: 8 instâncias (antes 6).
- Status: ABERTO (monitorar; correlato a ERR-005).

## ERR-001 — IndentationError no `blib.py` após edição
- Data: 2026-12-11 · Ferramenta: Blender 5.0.1 (python embutido)
- Ação: editar `blib.py` (energia das luzes do preview).
- Mensagem: `IndentationError: unexpected indent` (linha 239).
- Causa: mistura de tab/espaços introduzida pela substituição.
- Correção: reescrever o trecho com indentação consistente; validar com
  `python -c "import ast; ast.parse(...)"` antes de rodar o Blender.
- Verificação: rebuild completo OK. Status: CORRIGIDO.

## ERR-002 — Parse errors de inferência em `asset_library.gd`
- Data: 2026-12-11 · Ferramenta: Godot 4.7.2 headless/editor
- Mensagens: `Cannot infer the type of "material"/"probe"/"mesh" variable...`
  (linhas 36 e adjacentes), propagando "Failed to compile depended scripts"
  para `farfalho.gd`, `village.gd` e `main.gd`.
- Causa: GDScript 4.7 não infere tipos vindos de retornos sem tipo de API de
  engine (`surface_get_material`, `instantiate` em PackedScene, `mesh`).
- Correção: tipos explícitos — `var material: Material`, `var probe: Node`,
  `var mesh: Mesh`; nos chamadores, tipos declarados (`var node: Node3D`,
  `var visual: Node3D` onde necessário).
- Verificação: smoke 40/40 sem SCRIPT ERROR. Status: CORRIGIDO.

## ERR-003 — `AssetLibrary not declared in the current scope` (primeira execução)
- Data: 2026-12-11 · Ferramenta: Godot 4.7.2 `--headless`
- Mensagem: `Identifier "AssetLibrary" not declared` em `village.gd` e
  `farfalho.gd`, com cascata de erros de inferência nos chamadores.
- Causa: script novo com `class_name` ainda não registrado no cache global
  (`.godot/global_script_class_cache`) e `.glb` ainda não importados.
- Correção: rodar `godot --headless --editor --path . --import --quit` uma
  vez após adicionar assets/classes novas (gera `.godot` e `.import`).
- Verificação: import exit=0; smoke subsequente 40/40. Status: CORRIGIDO
  (procedimento obrigatório documentado em ASSET_REGISTER).

## ERR-004 — f-string de debug com `%s` em placa lateral do machado
- Data: 2026-12-11 · Ferramenta: Blender 5.0.1
- Observado: `"Cheek%s" % side` com `side` float gerava nome com representação
  longa em um dos lados (cosmético, sem impacto funcional).
- Status: ACEITO (não corrigido; sem efeito no jogo). Registrar para não
  repetir: formatar índices como inteiros nomeados (`"L"/"R"`).

## ERR-005 — Avisos de encerramento do Godot headless (pré-existentes)
- Data: sessões anteriores e 2026-12-11 · Ferramenta: Godot 4.7.2
- Mensagens: `BUG: Unreferenced static string...`, `A Thread object is being
  destroyed...`, vazamentos de RID de NavMesh no exit.
- Avaliação: ocorrem também sem nossas mudanças (ex.: execução do smoke
  anterior); não bloqueiam testes. Status: ABERTO (monitorar; provável
  comportamento do engine ao sair via `quit()` em headless).

## ERR-006 — Aviso de outro `project.godot` detectado
- Data: sessões anteriores · Mensagem: Godot detecta `prototype-2d/` como
  outro projeto dentro da raiz.
- Avaliação: esperado e inofensivo; o protótipo 2D é preservado isolado.
  Status: ACEITO.

## ERR-009 — SyntaxError na tenda e arte fraca em 2 rodadas do lote 2 (corrigidos)
- Data: 2026-12-11 · Onde: `source_assets/blender/build_camp_2d.py` (lote 2).
- Erro 1: `SyntaxError: '(' was never closed` (Blender exit 1 em 1s, 0 renders) apos edicao das laminas da tenda remover um `)`; corrigido adicionando o parenteses faltante e reexecutado com exit 0 (6 renders em 7s).
- Erro 2 (qualidade): laminas de caixa inclinadas da tenda nao liam como tenda em 2 rodadas inspecionadas; substituidas por prisma triangular proprio (+frente escura e porta), leituravel no frame e no shot. Chama palida nas descricoes automaticas das rodadas 1-2: refeita como gotas empilhadas saturadas (#D95F26/#F2B761/#FFD98A) e confirmada por amostragem de pixels (laranja 184,88,32 presente). Status: CORRIGIDO, com ressalva menor (patch claro no flanco da tenda).

## ERR-010 — SSAO nao suportado no renderer Mobile (A4)
- Data: 2026-12-11 · Ferramenta: Godot 4.7.2 (`--headless -- --smoke`)
- Mensagem: `WARNING: Screen-space ambient occlusion (SSAO) is only available when using the Forward+ or Compatibility renderers.`
- Acao: `ssao_enabled` ligado na 1a rodada (smoke 40/40, grep error|warning = 4) e removido; rodada final grep = 3 (so herdados). Correcao A4 valida mantida: roughness 0.95, metallic_specular 0.18, variacao facetada; tonemap ACES ja ativo.
- Status: CORRIGIDO (SSAO removido; nao reativar sem trocar o renderer).

## ERR-011 — Texto `reginha` inserido por engano em village.gd (corrigido)
- Data: 2026-12-11 · Onde: `scripts/world/village.gd` (_process, cutaway A3)
- Observado: substituicao de texto inseriu a palavra `reginha` no lugar da correcao do telhado; detectado por leitura do diff antes de rodar o motor.
- Correcao: substituida pela correcao final (`roof.visible = not player_inside` com comentario A3); validacao seguinte verde.
- Status: CORRIGIDO antes de qualquer teste (nenhum erro de engine gerado por este item).

## ERR-012 — Parse error `tholder` em character_rig.gd (lote DEC-013, corrigido)
- Data: 2026-12-11 · Ferramenta: Godot 4.7.2 (`--headless --editor --import --quit`)
- Mensagem: `SCRIPT ERROR: Parse Error: Identifier "tholder" not declared` em character_rig.gd, com cascata Nonexistent function set_motion em player e Failed to load main.gd (smoke 17/18, exit 1).
- Causa: erro de digitacao na nova funcao set_tool (`tholder.add_child(tool)` em vez de holder).
- Correcao: corrigido para `holder`; reimport exit 0 e smoke **52/52** exit 0 com 0 SCRIPT ERROR.
- Status: CORRIGIDO.

## Testes de jogo (playtests e revisões por frames)

### De `PLAYTESTS.md`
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

