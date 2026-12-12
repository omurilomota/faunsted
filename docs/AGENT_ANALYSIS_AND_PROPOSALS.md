# AGENT_ANALYSIS_AND_PROPOSALS — Voz da IA

> Somente análises/propostas da IA. Nada aqui é decisão aprovada pelo
> responsável até constar em `DECISIONS.md` como aprovada.

## Auditoria 2026-12-11 (resumo)

- O vertical slice 3D está funcional (smoke 40/40), mas **toda** a arte do
  mundo era procedural por primitivas em `model_kit.gd` — correto como
  blockout, insuficiente como identidade final.
- O renderer Mobile (Vulkan) mediu muito melhor que Compatibility na máquina
  de desenvolvimento (596,6 vs 268,1 FPS), com draw calls ~4x menores.
- Personagens/NPCs ainda são blockout procedurais animados por código
  (bob/escala), sem rig nem clips esqueléticos. É o maior déficit visual
  restante depois desta entrega.

## Propostas (pendentes de aprovação)

1. **Pipeline Blender permanente** — IMPLEMENTADA nesta sessão como
   experimento validado: `source_assets/blender/blib.py` (helpers bmesh sem
   operadores dependentes de contexto) + scripts `build_nature.py`,
   `build_character.py`, `build_house.py`, previews Cycles CPU. Recomendo
   torná-la o caminho padrão para novos assets.
2. **LOD real para árvores** — a árvore temperada atual tem ~20 massas de
   copa + ~160 cartões de folha num único mesh (~86 KB glb). Antes de
   multiplicar árvores únicas no mundo aberto, gerar LOD1/LOD2 (menos
   cartões, copa fundida) e usar visibility range já existente.
3. **Personagem do jogador e NPCs em Blender com rig** — próximo maior ganho
   visual. Começar pelo jogador (idle/walk/run/attack/collect) e reaproveitar
   o rig nos NPCs com variações de paleta/proporção.
4. **Texturas procedurais via Material Maker/Blender** — casca, pedra e
   madeira com mapas de rugosidade/normal baked dariam mais profundidade que
   cor sólida sem custo de modelagem alto.
5. **Mundo aberto por regiões** — propor: `World` dividido em cenas de região
   carregadas sob demanda (ResourceLoader async), fronteiras com colisões
   temporárias, persistência por região (inventário de nós coletados), e
   geração procedural apenas para vegetação/rochas dispersas (MultiMesh),
   mantendo vilas/POIs artesanais. Validar com 2 regiões conectadas antes de
   escalar (Fase E do prompt).
6. **Áudio** — substituir síntese runtime por produção própria gravada/
   sintetizada offline (Audacity/LMMS), organizada em buses
   Master/Music/Ambience/SFX/UI/Creature; começar por ambiência de floresta,
   passos por superfície e tema principal calmo. Registrar tudo em
   `AUDIO_REGISTER.md`.
7. **UI com identidade** — trocar painéis escuros genéricos por linguagem
   "caderno de campo" (papel, tinta, ícones desenhados), mantendo HUD mínimo.

## Riscos identificados

- **Escala de assets únicos**: cada árvore/casa Blender é única; sem LOD e
  sem biblioteca de variações, um mundo grande vira pesado e repetitivo.
- **Consistência de estilo** entre assets procedurais antigos (NPCs,
  mercearia, oficina) e os novos do Blender — transição gradual necessária.
- **Headless e operadores**: `bpy.ops` dependentes de contexto quebram em
  background; a biblioteca usa `bmesh` diretamente — manter essa regra.
- **Importação Godot**: `.glb` novo sem importar trava o jogo headless;
  sempre rodar `--editor --import` após gerar assets (ver ERRORS).

## Proposta B3 (pendente, nao aprovada) — HUD de necessidades
- Causa provada em auditoria 2026-12-11: `Bus.needs_changed` sem emissor; `Needs.changed` nao chega a HUD (ver BUG-011).
- Proposta de lote B: needs.gd emite `Bus.needs_changed` junto de cada `changed.emit()` (1 linha por ponto, ou um helper `_emit()`), sem tocar hud.gd. Ciclo de dia ja emite `Bus.phase_changed`/`time_changed` e o HUD ja escuta — a parte de relogio esta ligada; falta so a ponte das necessidades.
- Status: proposta registrada; implementar apenas no lote B, apos A estavel.
