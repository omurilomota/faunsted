# ERRORS_AND_WARNINGS — Registro técnico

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
