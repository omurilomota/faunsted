# FAUNSTED

Protótipo jogável de um jogo 2D top-down de exploração, coleta, criaturas e
pequena colônia. Este é o primeiro build: ele existe para provar que o ciclo
**explorar → coletar → recrutar → construir → atribuir tarefa → produzir →
evoluir** funciona e diverte antes de expandir conteúdo.

> Estado: **0.1.0 — protótipo jogável**. Feito em Godot 4.7 / GDScript tipado.
> A arte é provisória, desenhada em SVG vetorial, e foi organizada para ser
> substituída sem tocar nos sistemas.

---

## 1. O que dá para jogar agora

Você acorda no **Acampamento de Orvalho**. A região tem quatro áreas com
identidade própria:

| Região | O que há |
| --- | --- |
| Acampamento de Orvalho | fogueira, barraca, lenha, árvores e pedras iniciais |
| Campina das Bagas | arbustos de fruta, árvores e flores |
| Pedreira de Ardósia | campo de rochas de pedra, ao norte |
| Bosque de Musgo | clareira com musgo bioluminescente, cogumelos, samambaias — casa do Farfalho |

O ciclo completo:

1. **Explore** a clareira e o acampamento.
2. **Colete** madeira (árvores), pedra (rochas) e frutas (arbustos). Cada nó
   entrega recursos por interação, esvazia e regenera sozinho depois de alguns
   segundos — o mundo não exige microgestão.
3. **Encontre o Farfalho** no Bosque de Musgo, a leste. Ele é desconfiado:
   ofereça 3 frutas (uma interação por fruta) para conquistar a confiança.
4. **Construa** uma Bancada de Trabalho com 5 Madeiras e 3 Pedras.
5. **Atribua o Farfalho** à bancada. Ele caminha até a estação sozinho.
6. **Observe a produção**: 2 Madeiras viram 1 Tábua a cada ~8 s, com anel de
   progresso no mundo e tarefa detalhada no HUD.
7. **Evolua**: a Tábua constrói um Ninho de Musgo, onde criaturas cansadas
   descansam mais rápido. Colete mais madeira para a bancada não parar.

O ciclo não depende de cliques repetitivos: depois de atribuída a tarefa, a
criatura trabalha, cansa, descansa e volta ao trabalho por conta própria.

---

## 2. Requisitos

- **Godot 4.7** (testado com 4.7.2 stable, renderizador *GL Compatibility*).
- Windows ou Linux, single-player.
- Resolução-base 1280×720; a interface usa âncoras e `stretch mode = canvas_items`,
  então acompanha outras resoluções e proporções.
- Nenhuma dependência externa, nenhum asset de terceiros. Todo o áudio está
  ausente de propósito nesta etapa.

## 3. Como executar

Pelo editor:

```bash
godot --editor --path .
# F6/F5 com res://scenes/main/main.tscn como cena principal
```

Direto pela linha de comando:

```bash
godot --path .
```

Ferramentas de desenvolvimento:

```bash
# Teste de integração do ciclo completo (headless, sem janela)
godot --headless --path . -- --smoke

# Quatro capturas em tests/ (acampamento, bosque, colônia, menu de construção)
godot --path . -- --shot
```

O teste `--smoke` imprime `PASS/FAIL` por verificação e sai com código 0 apenas
se tudo passar.

## 4. Controles

| Tecla | Ação |
| --- | --- |
| WASD / setas | andar em oito direções |
| E / Enter | interagir: coletar, oferecer fruta, atribuir/dispensar tarefa |
| B | abrir o menu de construção |
| 1 / 2 | escolher a estrutura no menu |
| Clique esquerdo ou E | confirmar a posição da estrutura |
| Esc | cancelar a construção |
| H | abrir/fechar a ajuda |

---

## 5. Os sistemas

### Jogador
`CharacterBody2D` com velocidade aplicada direto (sem aceleração artificial),
colisão com o mundo, troca de sprite por direção (frente/costas/perfil),
balanço de caminhada, poeira nos pés, câmera com suavização e margens de
arrasto. A sonda de interação (`Area2D` + máscara própria) escolhe o alvo mais
próximo a cada frame e alimenta o prompt do HUD por sinal.

### Recursos e inventário
`Inventory` (autoload) guarda contagens planas, com sinais de alteração, ganho e
gasto, além de `can_afford`, `missing` e `spend` recebendo dicionários de custo.
Os itens são `ItemData` (`resources/items/*.tres`), com ícone, nome, descrição e
categoria.

### Nós de coleta
Um único script (`HarvestNode`) desenha e comporta árvore, rocha e arbusto a
partir de `GatherData`: textura, textura esgotada, tamanho de colisor,
capacidade, tempo de regeneração, item e quantidade. Novos recursos naturais não
exigem código.

### Criatura e IA
`Creature` (CharacterBody2D) + `CreatureSpecies`/`CreatureTrait` em data. A
máquina de estados tem oito estados:

`IDLE → WANDER → FOLLOW → TO_WORK → WORK → TO_REST → REST → RETURNING`

- **Selvagem**: vagueia perto de casa, encara o jogador, pede fruta com emote.
- **Companheira**: segue com distância confortável, acompanha a corrida do
  jogador e reconhece quando é atribuída a uma estação.
- **Trabalho**: caminha até o posto, trabalha com animação própria, consome
  vigor, e quando o vigor baixa procura descanso.
- **Descanso**: vai ao Ninho se existir; se não existir, senta onde está (sem
  atravessar o mapa). Ao recuperar, retoma a tarefa anterior.

Robustez de navegação: `NavigationRegion2D` com malha assada em tempo de
execução a partir dos colisores do mundo (76 polígonos), mais detecção de
travamento — se a criatura não avança, ela tenta um desvio lateral; se falhar
três vezes, desiste, avisa no HUD e volta a seguir o jogador. Nenhum laço
infinito contra geometria.

Cada indivíduo sorteia uma **personalidade** (Guloso, Curioso, Calmo) que altera
velocidade de trabalho, consumo de vigor e falas. O primeiro Farfalho se chama
**Pingo**; novos indivíduos usam outros nomes da espécie.

### Construção
`BuildingData` descreve custo, footprint, colisor, textura, receita opcional e se
o local é ponto de descanso. O controlador de posicionamento mostra o fantasma
seguindo o mouse (grade de 8 px), valida com `intersect_shape` contra mundo e
criaturas, pinta verde/vermelho e só debita o custo ao confirmar. A mesma cena e
o mesmo script servem para bancada e ninho.

### Produção
`RecipeData` define custo, saída, quantidade e duração. A estação inicia um ciclo
quando há trabalhador presente e recursos; se faltar material, avisa com o que
está faltando em vez de falhar em silêncio. O progresso vai para o anel no mundo,
para o card da criatura e para o inventário ao concluir.

### Interface
Construída em código com um tema único (`UiTheme`) — painéis escuros, borda fina,
raio pequeno, acento âmbar. Componentes:

- barra de suprimentos com piscada e "+1" ao ganhar recurso;
- card da criatura (nome, espécie, personalidade, estado, vigor, tarefa e %);
- card de objetivo com dica e progresso;
- prompt de interação dinâmico;
- pilha de mensagens (máx. 4, com cor por tipo);
- banner de região com fade;
- menu de construção com custo e estado de "faltam";
- ajuda completa (H) e linha de controles sempre visível.

A introdução é gradual: objetivos um por vez, dicas curtas e mensagens contextuais
— nada de despejar todos os sistemas na tela.

---

## 6. Organização

```
project.godot
scenes/
  main/          main.tscn (mundo + HUD + controlador de construção)
  world/         world.tscn
  player/        player.tscn
  creatures/     farfalho.tscn
  buildings/     building.tscn
scripts/
  data/          Resources: ItemData, CreatureSpecies, CreatureTrait,
                 BuildingData, RecipeData, GatherData
  systems/       Registry, Bus, Inventory, Objectives (autoloads)
  world/         world, ground_renderer, harvest_node, interactable
  player/        player
  creatures/     creature (máquina de estados)
  buildings/     building, progress_ring, placement_controller
  ui/            hud, build_menu, toast_layer, ui_theme
  fx/            juice (texturas, luzes, partículas, texto flutuante)
resources/
  items/ creatures/ creatures/traits/ buildings/ gathering/
assets/
  sprites/ icons/  (SVG provisório, autoral)
tests/
  smoke.gd        teste de integração headless
  shot_*.png      capturas de referência
```

**Autoloads** (`Registry`, `Bus`, `Inventory`, `Objectives`): dados estáticos,
barramento de sinais, estado do inventário e onboarding. Nenhum deles conhece
cenas de gameplay, e nenhum script de gameplay importa outro por caminho — só
Resources e sinais do `Bus`.

### Como estender

- **Nova espécie**: criar `resources/creatures/nova.tres` (texturas, velocidade,
  item de recrutamento, nomes, personalidades) e adicionar em
  `Registry.SPECIES`. Nenhuma mudança na IA.
- **Nova estrutura**: criar `BuildingData` em `resources/buildings/` e listar em
  `Registry.BUILDINGS`. Receita opcional. Se precisar de comportamento novo,
  estender `Building`.
- **Novo recurso**: `.tres` de `ItemData`, ícone SVG, entrada no `Registry`.
- **Nova personalidade**: `.tres` de `CreatureTrait` e o id nas espécies.
- **Novo nó de coleta**: `.tres` de `GatherData` e uma linha em
  `Registry.GATHER_NODES`.
- **Novo mundo**: `World` concentra layout e ligação; o resto do sistema é
  agnóstico de nível.

---

## 7. Testes executados

`godot --headless --path . -- --smoke` — **45/45 verificações**, código de saída 0:

- jogador e criatura instanciados; malha de navegação gerada (76 polígonos);
- movimento real por input (67 px no teste);
- sonda de interação encontra árvore, bancada e a criatura (via proxy);
- coleta adiciona recursos; 3 madeiras, 2 pedras e frutas coletadas;
- recrutamento com 3 frutas, grupo `companion`, nome próprio e personalidade;
- criatura segue o jogador até perto dele;
- card da criatura aparece no HUD;
- construção: modo ativo, local válido, custo de 5/3 debitado, estrutura registrada;
- atribuição: criatura vinculada, reconhece a estação, entra em WORK;
- produção automática entrega 1 Tábua e continua sozinha; vigor consumido;
- descanso: procura descanso com vigor baixo e retoma a tarefa em seguida;
- ninho construído e registrado como ponto de descanso (estrutura data-driven);
- objetivos concluídos (7/7);
- HUD construído, prompt existente, 4 recursos, chips dentro da tela e banner
  de posicionamento oculto.

Verificação visual: capturas em `tests/shot_*.png` revisadas (acampamento,
bosque, colônia produzindo, menu de construção). Elas revelaram e motivaram
correções reais: câmera muito aberta, caminhos largos demais, ícones de emote
creme sobre balão creme, controles inicialmente ocultos nascem com tamanho zero
(corrigido com `reset_size`), prompt vazando atrás do menu e o HUD nunca
recebendo a referência do jogador.

Custo observado no protótipo: ~10 luzes 2D, ~70 nós na cena, chão desenhado uma
única vez e cacheado. Não há geração procedural nem física por frame além do
necessário.

## 8. Limitações e problemas conhecidos

- **Sem salvamento.** O estado vive só em memória; fechar o jogo reinicia tudo.
- **Sem áudio.** Nenhum som ou música foi adicionado nesta etapa.
- **Uma espécie, duas estruturas, quatro itens.** É o recorte necessário para
  validar o ciclo; a arquitetura já aceita mais.
- **Sem dia/noite, clima ou combate.**
- **Arte provisória.** Silhuetas e paleta são consistentes, mas feitas para
  substituição — não há animação quadro a quadro, só animação procedural.
- **Fontes**: usa a fonte padrão da Godot. Legível e neutra, porém ainda não é a
  tipografia final do jogo.
- **Navegação**: a malha é assada no início a partir dos colisores; estruturas
  construídas depois não recortam o mapa. Construções têm colisor, e a criatura
  contorna por desvio + desistência, mas não recalcula caminho ao redor delas.
- **Um único companheiro.** O sistema aceita vários (`group companion`), mas a UI
  e os testes cobrem apenas um.
- **Sem distribuição de tarefas automática** — o jogador atribui uma criatura por
  estação manualmente.
- **Objetivos** reiniciam a cada sessão e não são configuráveis por arquivo.
- O botão de construção aceita apenas os atalhos 1 e 2 (mouse cobre o resto).

## 9. Próximos passos recomendados

1. **Salvamento local** (JSON em `user://`): inventário, estruturas, criaturas e
   progresso de objetivos. É o que mais falta para sessões reais.
2. **Loop de progressão curto**: uma segunda receita (ex.: corda de fibra) e uma
   terceira estrutura que consuma Tábua, criando escolha de prioridade.
3. **Segunda espécie** com outra função (ex.: transportar pedra) para validar de
   verdade a extensibilidade de criaturas e a atribuição de tarefas.
4. **Recálculo de malha** ao construir e um pequeno sistema de filas por estação.
5. **Áudio mínimo**: passos, fogueira, coleta, produção e vocalizações da
   criatura. Barato e muda muito a percepção de qualidade.
6. **Tipografia e ícones definitivos**, mantendo a escala e o tema atuais.
7. Só depois: novas regiões, progressão de ferramentas e mais colônia.
