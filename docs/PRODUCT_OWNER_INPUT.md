# PRODUCT_OWNER_INPUT — Voz do responsável pelo projeto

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
