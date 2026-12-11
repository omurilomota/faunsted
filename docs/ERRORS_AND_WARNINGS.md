# ERRORS_AND_WARNINGS — Registro técnico

Nunca apagar entradas após corrigir; atualizar o status.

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
