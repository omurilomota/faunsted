# BUGS — Registro de bugs

Status possíveis: ABERTO · INVESTIGANDO · CORRIGIDO · AGUARDANDO TESTE ·
REABERTO · NÃO REPRODUZIDO · ADIADO.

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
