# DECISIONS — Decisões aprovadas

Propostas da IA que ainda não foram aprovadas ficam em
`AGENT_ANALYSIS_AND_PROPOSALS.md` (abaixo, juntado aqui em 2026-12-11
como apêndice de propostas). Nada neste arquivo é decisão sem a data e
a origem do responsável.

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

## Apêndice — Propostas da IA (não aprovadas)

### De `AGENT_ANALYSIS_AND_PROPOSALS.md`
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

### De `PRODUCT_OWNER_INPUT.md`
> Este arquivo registra **somente** o que o responsável pediu/decidiu. Não contém
> opiniões da IA (essas ficam em `AGENT_ANALYSIS_AND_PROPOSALS.md`).

## 2026-12-11 — Master Development Prompt (FAUNSTEAD)

Formulação original resumida fielmente; o texto completo foi entregue pelo
responsável nesta sessão ("FAUNSTEAD — MASTER DEVELOPMENT PROMPT").

- **Filosofia:** "SONHAR É DE GRAÇA. NÃO TENHA MEDO DE PENSAR GRANDE." Visão
  grande, execução incremental. Nunca descartar ideias; registrá-las para
  etapas futuras. Não implementar tudo de uma vez.
- **Identidade:** RPG de vida aberto, pós-apocalíptico em recuperação. O jogador
  constrói uma vida (propriedade, criaturas, comunidade), não é um escolhido
  nem precisa ser guerreiro. Múltiplos estilos de jogo devem coexistir.
- **Mundo grande e explorável:** mapa muito maior que a vila atual, regiões
  interconectadas (florestas, campos, montanhas, lagos, pântanos, ruínas,
  áreas urbanas recuperadas...), cada bioma com vegetação, recursos, clima,
  criaturas e pontos de interesse próprios. Descoberta gradual: o mapa revela
  aos poucos. Tecnologias a avaliar: regiões/chunks/streaming, persistência,
  geração procedural controlada + lugares artesanais autorais.
- **Direção visual (prioridade elevada):** o blockout atual é provisório e não
  pode virar identidade final. **Usar Blender de verdade** (modelagem, UV,
  materiais, rigging, animação, baking, LOD, exportação glTF). Produzir
  `.blend` fonte + `.glb`. Árvores não podem parecer "esferas sobre cilindros";
  casas não podem parecer "caixas com telhados"; ferramentas não podem ser
  blocos improvisados. Criar uma **Art Bible** (proporções, paleta, materiais,
  iluminação, vegetação, arquitetura, criaturas, UI). Estilo 3D estilizado,
  não fotorrealista, sem exigir hardware poderoso.
- **Primeiro conjunto obrigatório de assets Blender:** uma árvore, uma rocha,
  uma casa, uma ferramenta, uma criatura, um elemento de vegetação — com
  fontes editáveis e exportações testadas na Godot (importação, materiais,
  colisões, escala, LOD, animação).
- **Gameplay:** rotina pessoal (fome, sede, energia, fadiga, sono) sem ser
  survival punitivo; progressão por uso com efeitos perceptíveis.
- **Ferramentas/coleta/fabricação:** machado (animação, som, partículas,
  feedback, tronco/toco restante), picareta, enxada, martelo; Ivo como papel
  na evolução de ferramentas. Cada receita com utilidade clara.
- **Criaturas como identidade central:** espécies por região/horário/clima,
  domesticação por confiança/alimentação/observação, personalidades
  individuais, utilidades coerentes por espécie, vínculo emocional. Farfalho:
  especialidade em matéria orgânica/musgo/fertilizante; composteira futura.
- **Propriedade/casa/construção:** casa evolutiva com módulos 3D do Blender,
  posicionamento visual de estruturas.
- **Agricultura:** preparar solo, plantar, regar, colher, cozinhar, fertilizar.
- **Vilas/NPCs/economia:** comunidades com identidade própria (moradores,
  ocupações, rotinas, estoques, necessidades, problemas); outras vilas além da
  inicial; cooperação sem obrigar governo/conquista.
- **Mundo pós-apocalíptico dinâmico:** eventos reais (escassez, migração,
  tempestades, fechamentos...) usando o sistema de eventos existente como
  fundação; comunidade pode ficar tranquila, entrar em crise e se recuperar.
- **Áudio/música obrigatórios:** trilha original própria, música dinâmica por
  contexto, SFX completos (passos, ferramentas, ambiente, criaturas, vila),
  buses separados (Master/Music/Ambience/SFX/UI/Dialogue/Creature), registro
  de origem/licença de cada asset. Sem música comercial protegida.
- **UI/UX:** identidade visual própria, sem dashboards genéricos nem dezenas
  de barras; inventário, ferramentas, relógio, mapa, diário de exploração,
  configurações de áudio/vídeo.
- **Técnica:** Godot 4 + GDScript (não trocar engine). Mundo aberto escalável:
  chunk streaming, LOD, instancing, simulação simplificada à distância;
  configurações gráficas Baixo/Médio/Alto/Personalizado; medir desempenho,
  nunca declarar leveza sem medição.
- **Documentação permanente obrigatória:** manter `PRODUCT_OWNER_INPUT`,
  `AGENT_ANALYSIS_AND_PROPOSALS`, `DECISIONS`, `BUGS`, `ERRORS_AND_WARNINGS`,
  `IMPLEMENTATION_LOG`, `ROADMAP`, `PLAYTESTS`, `ASSET_REGISTER`,
  `AUDIO_REGISTER`, `SESSION_LOG`. Separar voz do responsável da voz da IA.
  Nunca declarar funcionalidade não testada; registrar bugs/erros mesmo após
  correção; refletir o estado verdadeiro do projeto.
- **Primeira entrega desta missão:** auditoria completa + relatório de 12
  itens (estado real, qualidade visual, problemas gráficos, sistemas
  existentes/incompletos, pipeline Blender, arquitetura de mundo aberto,
  proposta de áudio/música, riscos, plano de evolução, primeiros assets,
  primeira região) **seguida** da primeira evolução concreta da pipeline
  artística integrada na Godot, com evidências visuais. Não encerrar só com
  plano.
- **Regras:** não apagar funcionalidades sem justificativa; não destruir
  histórico; não copiar assets protegidos; não usar soluções temporárias como
  definitivas; autonomia para refatorar/produzir assets sem pedir autorização
  a cada decisão técnica pequena.

## Pedidos anteriores (sessões anteriores)

- Primeira pessoa e terceira pessoa jogáveis ("Poderia ter primeira pessoa e
  terceira pessoa do jeito que está hoje") — implementado (tecla `V`).
- Push autorizado ao final de cada entrega ("pode dar push toda vez que
  terminar").

### De `AUDIT_2026-12-11.md`
> Auditoria pedida no Master Development Prompt (item 22). Evidências:
> `tests3d/smoke.gd` (headless), capturas `tests3d/shot_*.png`, previews
> Cycles em `source_assets/blender/preview_*.png`, medição de renderer das
> sessões anteriores.

## 1. Estado verdadeiro do projeto
Vertical slice 3D jogável e estável na branch `prototype-3d`: vila com praça,
mercearia, oficina, fazenda e floresta; casa do jogador mobiliada; relógio e
ciclo dia/noite; necessidades; 3 NPCs com rotina; Farfalho domesticável;
evento dinâmico CALM/TENSION/CRISIS/RECOVERY; coleta, inventário, comércio e
mochila; progressão por uso; HUD; áudio procedural. Protótipo 2D preservado
em `prototype-2d/` (teste 45/45). Teste automatizado 3D: **40/40** (suíte
`--smoke`, reexecutada nesta sessão após a integração, exit 0, sem SCRIPT ERROR).

## 2. Qualidade visual atual
Blockout funcional e legível (silhuetas claras, paleta consistente), mas
claramente provisório: superfícies lisas sem textura, geometria de
primitivas, personagens sem rosto/rig. Nesta sessão, o primeiro salto real:
árvores/rochas/arbustos/samambaias Blender no mundo, cabana com telhas e
varanda, Farfalho modelado e machado com fio de corte (ver capturas "depois").

## 3. Problemas gráficos e artísticos
- Personagens (jogador/NPCs) procedurais: sem expressões, mãos ou roupas;
  animação por bob/escala, não esquelética.
- Prédios secundários (mercearia, oficina, casas simples) ainda de primitivas.
- Sem mapas de textura (cor sólida em tudo); sem variação de cor por
  instância nas árvores (mesma copa repetida, variando escala/rotação).
- Vegetação de chão (grama MultiMesh) continua procedural simples.

## 4. Sistemas existentes
Mundo/terreno com heightmap e colisão; jogador 1ª/3ª pessoa; ciclo dia/noite
e clima visual; necessidades; inventário/comércio; coleta por nós de
recurso; NPCs com agenda/waypoints/diálogo; criatura com FSM de confiança;
evento de vila (CALM→CRISIS→RECOVERY) com barricada e efeitos; progressão por
uso; relacionamentos; HUD/diálogo/inventário/pausa; áudio sintetizado;
cutaway de interiores; testes headless e capturas automatizadas.

## 5. Sistemas incompletos ou ausentes
Construção/reforma da casa; agricultura completa (plantar/regar/colher/
cozinhar); ferramentas equipáveis com uso real (machado é prop por ora);
mapa/mundo aberto por regiões e persistência; múltiplas comunidades;
diário de exploração; configurações de áudio/vídeo; música original;
variantes de criaturas; salvamento/carregamento de mundo persistente.

## 6. Necessidades da pipeline Blender
Validado nesta sessão: modelagem bmesh headless, UV smart project, materiais
Principled, textura procedural (numpy), folhas em cartões, export glTF
(apply + Y-up), previews Cycles CPU. Falta: rigging/animações esqueléticas,
baking de textura, LODs exportados, biblioteca de variações (pinheiro,
carvalho vermelho, pedras), e rotina de importação documentada
(`--editor --import` — ver ASSET_REGISTER).

## 7. Proposta de arquitetura para mundo aberto
Regiões como cenas carregadas sob demanda (async) com fronteiras livres,
persistência por região (nós coletados, construções), detalhes procedurais
somente para dispersão natural (MultiMesh/visible ranges já usados), POIs e
vilas artesanais. Validar com 2 regiões conectadas (Fase E) antes de escalar.
Simulação simplificada para NPCs/criaturas distantes (snapshots de rotina).

## 8. Proposta de áudio e música
Produção offline original (Audacity/LMMS); buses Master/Music/Ambience/SFX/
UI/Dialogue/Creature; camadas musicais por contexto (vila, floresta, noite,
crise/recuperação, descoberta); SFX por superfície/ferramenta/criatura.
Registro obrigatório em `AUDIO_REGISTER.md` (hoje: tudo sintetizado em
runtime, sem arquivos—ver tabela).

## 9. Principais riscos
Custo de assets únicos sem LOD em mundo grande; inconsistência de estilo na
transição procedural→Blender; rig/animação de personagens (maior déficit);
headless/importação (assets novos quebram execução sem `--import`);
desempenho em hardware modesto (Mobile mitiga, mas exige medição contínua).

## 10. Plano de evolução
Fase A (auditoria) ✓ → B (visão/Art Bible/docs) ✓ parcial → C (pipeline
Blender + 6 assets) ✓ nesta sessão → D (vertical slice de qualidade:
personagens rigados, prédios restantes, textura nos materiais) → E (2
regiões + persistência + mapa) → F (conteúdo: biomas, comunidades, espécies).

## 11. Primeiros assets produzidos (esta entrega)
Árvore temperada, rocha, cabana (casa), machado, Farfalho (criatura),
samambaia (+ arbusto). Todos com `.blend`, `.glb`, preview e integração
funcional (colisões, cutaway, FSM da criatura, coleta sobre os nós).
Ver `ASSET_REGISTER.md` e `IMPLEMENTATION_LOG.md`.

## 12. Primeira região a receber qualidade próxima da final
A propriedade do jogador + floresta adjacente (já recebeu cabana, machado,
Farfalho e vegetação nova). É o coração emocional do primeiro dia de jogo e
serve de referência de escala/estilo para as demais regiões.

## Evidências ("depois" vs blockout)
- `tests3d/shot_house.png` — interior da cabana Blender com móveis/cutaway.
- `tests3d/shot_forest.png` — floresta com árvores Blender e sub-bosque.
- `tests3d/shot_creature.png` — Farfalho Blender no mundo.
- `source_assets/blender/preview_*.png` — cada asset isolado (Cycles).
Diferença central: silhuetas modeladas (copa com cartões de folha, telhas,
perfil de machado, criatura com orelhas-núcleo-fissuras) substituindo
esferas/cilindros/caixas, mantendo os mesmos sistemas, colisões e testes.

