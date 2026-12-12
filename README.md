# FAUNSTEAD

> Um lar em um mundo que ainda se recupera.

> **Direção restaurada (2026-12-11, DEC-012): o alvo canônico volta a ser
> 3D em terceira pessoa.** A trava 2D (DEC-008/011) foi revogada pelo
> responsável; o `prototype-2d/` fica preservado como histórico, sem apagar
> nada. O slice 3D da raiz volta a receber trabalho, começando pelo
> Farfalho-âncora 3D autoral (low-poly, rig e animação esquelética).
> Para rodar o jogo 3D canônico: `godot --path .` (slice na raiz; smoke
> 3D `--headless --path . -- --smoke`). O 2D preservado roda com
> `godot --path prototype-2d`.

**FAUNSTEAD** é um RPG 3D em terceira pessoa sobre *viver* — não apenas sobreviver — em uma pequena comunidade rural depois de uma catástrofe. O jogador tem uma casa, vizinhos com rotina própria, uma criatura que aprende a confiar nele e um mundo que muda de humor.

Este repositório contém:

| Caminho | O que é |
| --- | --- |
| raiz | **Jogo canônico atual** — slice 3D em terceira pessoa (base tag `v0.5.0`, direção restaurada pela DEC-012) |
| `prototype-2d/` | **Histórico preservado** — 2D top-down (DEC-008/011 revogadas pela DEC-012); rodar com `godot --path prototype-2d` |

---

## 1. Como executar

Requisitos: **Godot 4.7.x** (testado em 4.7.2). Nenhuma dependência externa, nenhum asset para importar.

```bash
# Jogo 3D
godot --path .

# Protótipo 2D preservado
godot --path prototype-2d

# Teste de integração headless (3D)
godot --headless --path . -- --smoke

# Capturas de referência em tests3d/*.png
godot --path . -- --shot

# Medição de desempenho (5 s, sem vsync)
godot --path . -- --perf
```

### Controles

| Tecla | Ação |
| --- | --- |
| `W A S D` | Movimentação relativa à câmera |
| Mouse | Rotação da câmera |
| Roda do mouse | Distância da câmera (terceira pessoa) |
| `Shift` | Correr (consome energia) |
| `E` | Interagir com o que estiver em foco |
| `Tab` / `I` | Inventário |
| `Esc` | Menu / fechar painel / encerrar conversa |
| `V` | Alternar primeira ↔ terceira pessoa |
| `1`–`4` | Opções de diálogo |
| `F3` | Sobreposição de depuração |
| `F9` | Velocidade do tempo (1× → 4× → 16×) |
| `F10` | Avançar o estágio do evento da vila |

Todos os comandos passam pelo `InputMap` do `project.godot` e podem ser remapeados.

---

## 2. A experiência

O jogador acorda na própria casa. A luz da manhã entra pela porta; a vila está lá fora. Nara abre a mercearia, Ivo martela na oficina, Tala cuida da horta. Um Farfalho observa da beira da floresta — e só se aproxima quando confia.

No segundo dia, o rádio fala de escassez. Os moradores comentam. A mercearia fecha. A vila se reúne na praça, a estrada da floresta é barricada e alguém precisa ajudar. Depois, aos poucos, tudo volta ao normal — mas não exatamente igual.

O loop não depende de combate nem de missões: caminhar, conversar, cuidar da casa, alimentar a criatura, observar o horário mudar.

---

## 3. O que está implementado

### Vila
Mapa artesanal de ~180 × 180 m com centro plano e colinas ao redor:

- **Casa do jogador** mobiliada (cama, baú, mesa, fogão, prateleira, tapete, lampião) e com quintal.
- **Praça** com poço, lajes de pedra, bancos, lampiões, mural e rádio comunitário.
- **Mercearia** mobiliada (balcão, prateleiras, caixotes) com placa e aviso de "FECHADO" na crise.
- **Oficina** mobiliada (bancada, forja acesa, rack de ferramentas, sucata).
- **Três casas de moradores** com varanda.
- **Fazenda** cercada com portão, canteiros e espantalho.
- **Caminho para a floresta**, clareira do Farfalho, árvores, arbustos, pedras, cercas, postes, carro abandonado e entulho.

### Personagem e câmera
- `CharacterBody3D` com movimento relativo à câmera, aceleração/desaceleração e gravidade.
- Câmera orbital em terceira pessoa com *spring arm* (não atravessa paredes), suavização, zoom e colisão.
- **Primeira pessoa** com a mesma câmera (tecla `V`), modelo oculto.
- Animação procedural: caminhada, corrida, respiração parada, olhar para o jogador, e atividades de NPC (martelar, capinar, atender, sentar, dormir).

### Tempo e atmosfera
- Relógio com dia, hora e quatro fases (manhã, tarde, noite, madrugada); dia de 14 minutos reais, configurável em `WorldClock.DAY_LENGTH_MINUTES`.
- Sol e lua com trajetória, cor e intensidade por horário; céu procedural, névoa e *tonemapping*.
- Janelas e lampiões acendem à noite; interiores têm luz própria.
- A crise escurece e esfria a luz da vila.

### Necessidades
Fome, sede, energia e fadiga decaem com o tempo **do jogo** (não com segundos reais). Correr consome energia e aumenta a fadiga. Os efeitos são graduais e nunca matam: no pior caso, a velocidade cai para 72%. Dormir restaura energia e zera a fadiga.

### Moradores
Três NPCs com identidade, ocupação, casa, local de trabalho e agenda própria:

| NPC | Papel | Rotina |
| --- | --- | --- |
| **Nara** | Merceeira | Abre a loja às 8h30, almoça na praça, fecha ao entardecer |
| **Ivo** | Mecânico | Trabalha na oficina de manhã e à tarde, descansa na praça |
| **Tala** | Agricultora | Cuida da horta, almoça na praça, recolhe-se ao anoitecer |

Eles caminham pela vila, olham para o jogador quando ele se aproxima, entram em casa para dormir e mudam de comportamento na crise. Conversas são contextuais (primeiro encontro, horário, estado da vila, amizade) e as escolhas afetam a confiança.

### Criatura
**Farfalho**: corpo de musgo, orelhas de folha e núcleo luminoso. Tem comportamento independente (vagar, observar, aproximar-se, comer, descansar, dormir), reage ao horário e ao jogador. A domesticação é por confiança: oferecer frutas ou cogumelos, com paciência. Ao chegar a 100%, ele passa a seguir o jogador.

### Evento de crise
Máquina de estados `CALM → TENSION → CRISIS → RECOVERY → CALM`, com linha do tempo no dia 2:

- **Tensão (13h):** rádio, mural e falas mudam; a vila comenta a escassez.
- **Crise (15h30):** mercearia fecha, Nara vai para a praça, Ivo protege a oficina, Tala protege a horta, a barricada sobe no caminho da floresta, caixotes tombam e a luz esfria.
- **Recuperação (18h30 ou ao ajudar):** o comércio reabre, a barricada desce, os moradores voltam.
- O jogador pode **ajudar** entregando 3 madeiras a Nara durante a crise, o que antecipa a recuperação e aumenta a confiança.

### Coleta, inventário e comércio
- Madeira, pedra, frutas, cogumelos, fibra, sucata, tecido, sementes, pão, água, chá, moedas.
- Nós de coleta com usos limitados e regeneração por tempo de jogo.
- Inventário com 16 espaços, ampliável em +8 com a mochila comprada de Nara.
- Comprar pão, vender sucata, comprar mochila; baú da casa guarda e devolve mantimentos.
- Consumíveis restauram fome/sede/energia pelo inventário.

### Progressão
Seis habilidades (sobrevivência, construção, domesticação, agricultura, culinária, artesanato) que sobem **pelo uso**, com níveis e bônus real (domesticação mais eficiente, por exemplo).

### Interface
Relógio e humor da vila, quatro barras de condição, prompt contextual, diálogo com opções numeradas, inventário em grade, pausa, notificações, faixa de evento e tela de sono. Painéis escuros com acento âmbar, tipografia legível, sem emojis.

### Áudio
Tudo sintetizado em runtime (`AudioSystem`): vento em loop, passos, pássaros, cliques, coleta, porta, rádio, criatura e sono. Sem arquivos de áudio externos.

---

## 4. Arquitetura

```
scenes/
  main/main.tscn          # bootstrap da cena
  player/player.tscn      # CharacterBody3D + colisão
scripts/
  main.gd                 # monta mundo, jogador, câmera, HUD
  art/                    # palette, model_kit, character_rig
  player/                 # player_3d, camera_rig
  world/                  # terrain, village_layout, village, day_night
  npc/                    # villager (agenda + diálogo)
  creatures/              # farfalho
  interactables/          # base + cama, baú, bancada, poço, rádio, mural, horta, recursos
  systems/                # autoloads: registry, bus, inventory, clock, needs, village_state,
                          # progression, relationships, audio
  ui/                     # hud
tests3d/smoke.gd          # teste de integração headless
prototype-2d/             # protótipo anterior completo
```

**Autoloads** (nesta ordem): `Registry`, `Bus`, `Inventory`, `WorldClock`, `Needs`, `Village`, `Progression`, `Relationships`, `Audio`.

Princípios:

- **Dados separados de lógica.** Itens, NPCs, agendas, falas, criatura e preços vivem em `Registry`; os sistemas são genéricos.
- **Simulação separada de apresentação.** `WorldClock`, `Needs`, `Village` e `Relationships` não conhecem a cena; a HUD e o mundo reagem por sinais do `Bus`.
- **Arte procedural e modular.** `ModelKit` monta casas, árvores, móveis, personagens e props a partir de primitivas com paleta e materiais compartilhados; `Terrain` gera malha, cores de vértice e colisão a partir do mesmo campo de altura.
- **Sem navmesh.** Os NPCs seguem waypoints autorais com sonda curta de obstáculo e detecção de travamento; a criatura usa *steering* direto. Trade-off consciente: menos custo e nenhum bake, ao preço de rotas menos flexíveis.

---

## 5. Renderização e desempenho

A escolha foi feita com medição, não por hábito. Ambas as configurações rodam a mesma cena, no mesmo PC (RTX 4060, 1280×720, vsync desligado, média de 5 s):

| Renderizador | FPS médio | Draw calls | Objetos |
| --- | --- | --- | --- |
| GL Compatibility | 268,1 | 2.229 | 2.274 |
| **Mobile (Vulkan)** | **596,6** | **519** | **564** |

**Decisão: Mobile.** A imagem é equivalente (mesma paleta, mesmas sombras, mesmo céu), com 2,2× mais FPS e 4× menos draw calls graças ao agrupamento. O custo é exigir Vulkan 1.0 — presente em GPUs de 2012 em diante. Para máquinas sem Vulkan, basta trocar `renderer/rendering_method` para `gl_compatibility` no `project.godot`; a cena foi validada nos dois modos.

Otimizações já aplicadas: terreno sem auto-sombra (evita acne), sombras direcionais com distância limitada e *bias* calibrado, limite de visibilidade com *fade* em árvores e grama, grama e flores em `MultiMesh` (1 draw call cada), colisão do terreno em `HeightMapShape3D` de 1 m por célula, sem navmesh e sem IA pesada.

---

## 6. Testes executados

```bash
godot --headless --path . -- --smoke
```

**Resultado: 40/40 verificações, 0 falhas.** Cobre: construção do mundo, seis edificações, jogador, câmera, três moradores, criatura, relógio e fases, decaimento de fome, sono (energia e fadiga), inventário (adicionar, remover, recusar item inexistente, consumir), deslocamento dos moradores com a mudança de horário, presença de Ivo na oficina às 10h, sonda de interação encontrando a cama, sono avançando o relógio e devolvendo o controle, alimentar e domesticar o Farfalho, os quatro estados do evento (mercearia, barricada, clima), alternância de câmera, resposta do `InputMap` a pressionar/soltar tecla e contagem de nós.

Verificações visuais: capturas em `tests3d/` (casa, praça, floresta, NPC, criatura, primeira pessoa e noite) geradas por `-- --shot`, revisadas durante o desenvolvimento. As capturas em `tests3d/mobile/` confirmam a paridade visual do renderizador Mobile.

Desempenho: `-- --perf` imprime FPS médio, nós, draw calls e objetos.

O protótipo 2D mantém seu próprio teste: `godot --headless --path prototype-2d -- --smoke` → **45/45**.

---

## 7. Limitações conhecidas

- **Sem persistência.** Fechar o jogo reinicia o dia; não há save/load.
- **Sem combate.** A crise é social e ambiental, não violenta.
- **Sem navmesh.** NPCs usam waypoints; em trajetos longos podem contornar obstáculos de forma simples.
- **Arte em evolução.** Natureza (árvores, rochas, arbustos, samambaias), cabana, machado e Farfalho já são assets Blender (`.blend` em `source_assets/blender/` → `.glb`); personagens, NPCs e prédios secundários ainda são blockout procedural — ver `docs/IMPLEMENTATION_LOG.md` (seção de registro de assets) e `docs/DECISIONS.md` (apêndice de auditoria/propostas).
- **Animação procedural**, sem clipes esqueléticos ou *blend trees*.
- **Interiores limitados** a casa, mercearia e oficina; as demais casas são fachadas.
- **Equipamentos parcialmente implementados**: a mochila amplia o inventário; casaco e botas existem como dados, sem efeito ainda.
- **Uma espécie de criatura** e **um evento** — a arquitetura permite mais, mas o escopo foi contido de propósito.
- **Áudio procedural simples**, sem trilha.
- **Sem clima dinâmico** (chuva, estações).

---

## 8. Assets e licenças

**Produção própria, sem assets de terceiros.** A arte tem duas camadas:

- **Pipeline Blender** (`source_assets/blender/`): scripts `blib.py`, `build_nature.py`, `build_character.py`, `build_house.py` geram os `.blend` fonte e os `.glb` em `assets/models/` (árvore temperada, rocha, samambaia, arbusto, cabana, machado, Farfalho), com texturas procedurais em `assets/textures/nature/`. Para adicionar um asset novo: gerar o `.glb` e rodar `godot --headless --editor --path . --import --quit` antes de executar o jogo.
- **Blockout procedural** (`scripts/art/model_kit.gd`): usado ainda em personagens, NPCs, prédios secundários, móveis e props; terreno em `scripts/world/terrain.gd`; áudio sintetizado em runtime em `scripts/systems/audio_system.gd`. O ícone é um SVG original.

Registro completo de assets, decisões, bugs e erros: pasta `docs/` com 5 arquivos (`DECISIONS.md`, `BUGS.md`, `IMPLEMENTATION_LOG.md`, `VERSIONS.md`, `ART_DIRECTION.md`).

---

## 9. Próximos passos

1. **Persistência** de estado (dia, necessidades, inventário, confiança, relações, evento).
2. **Rotas e navegação** melhores para NPCs (grafo de waypoints ou navmesh assada).
3. **Construção e decoração** da propriedade com móveis posicionáveis.
4. **Mais interiores** e uma segunda área abandonada para exploração.
5. **Mais espécies** de criatura usando o mesmo contrato de comportamento.
6. **Eventos encadeados** com consequências persistentes (preços, estoque, relações).
7. **Animações esqueléticas** e *blend* de locomoção.
8. **Otimização**: merge de malhas estáticas por edificação para reduzir draw calls.

---

## 10. Protótipo 2D anterior

O primeiro protótipo — mundo top-down em quatro regiões, coleta, inventário, Farfalho com máquina de estados de 8 comportamentos, bancada, ninho, produção automática, HUD e objetivos — está preservado em [`prototype-2d/`](prototype-2d/README.md), com histórico e testes próprios (45/45). Ele continua servindo como referência de design para criaturas, coleta e produção, mas a experiência 3D foi construída do zero, não adaptada do 2D.
