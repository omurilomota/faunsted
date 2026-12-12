# ART_DIRECTION — Direção de arte

União, em 2026-12-11, de `ART_DIRECTION.md`, `ART_BIBLE.md`,
`PIPELINE_2D.md` e `VERTICAL_SLICE.md`. A parte 2D é histórico: a direção
canônica atual é 3D em terceira pessoa (DEC-012). O que vale como regra
presente está marcado no início de cada seção.

## Direção de arte (conceito e paleta)

### De `ART_DIRECTION.md`
- Data: 2026-12-11 · Origem: decisão do responsável (transição 3D→2D, texto
  colado na sessão) + execução da IA. Status: **travada** — toda arte nova
  segue este documento; mudar paleta/proporção exige entrada em DECISIONS.md.

## A decisão (resumo)

O jogo é **2D top-down**. Gameplay, colisão e navegação são 2D
(`CharacterBody2D`, `NavigationRegion2D`). A sensação de profundidade vem da
arte: modelos 3D no Blender renderizados com câmera ortográfica para sprites
2D transparentes (pipeline *Don't Starve/Octopath*). O slice 3D fica
preservado como histórico (tag `v0.5.0`, branch `prototype-3d`); nada dele é
apagado. Ver DEC-008..010 em `DECISIONS.md`.

## Conceito visual

"Aconchegante pós-recuperação": natureza voltando, madeira quente, luz âmbar
de fim de tarde. Silhuetas gordas e legíveis, sem texto em textura, sem
realismo fotográfico. Referências de intenção: *Don't Starve* (silhueta +
paleta fechada), *Graveyard Keeper* (vila acolhedora legível), *Forager*
(ambiente denso e recompensador), *Stardew Valley* (ritmo de vida calma) —
**referências de intenção, não de cópia**: nenhum asset de terceiros; toda a
arte é produção própria gerada por script (`source_assets/blender/`).

## Paleta fechada (16 cores base + luz)

Travada a partir dos SVGs do protótipo 2D (farfalho/campina) para que o novo
sprite do Farfalho case com o mundo existente. Variações = estas cores com
sombra/luz do render, nunca matizes novos fora desta tabela.

| # | Nome | Hex | Uso |
|---|---|---|---|
| 1 | Tinta (contorno/sombra profunda) | `#16261D` | contornos, sombras densas |
| 2 | Musgo sombra | `#2E4A33` | fundo da folhagem, costas |
| 3 | Musgo folha | `#4E7D4C` | orelhas de folha, folhas |
| 4 | Musgo base | `#5D8A4F` | corpo do Farfalho, arbustos |
| 5 | Musgo claro | `#6F9A5B` | luz no corpo (era o corpo do SVG) |
| 6 | Musgo novo | `#8FBF6F` | brotos, destaques |
| 7 | Barriga creme | `#D9D9A8` | barriga do Farfalho, cogumelos |
| 8 | Âmbar do núcleo | `#F2B761` | núcleo emissivo, lamparinas (`glow_color` da espécie) |
| 9 | Âmbar claro | `#FFD98A` | brilho do núcleo, fogueira |
| 10 | Madeira escura | `#5C4028` | troncos, bancada |
| 11 | Madeira clara | `#9A7350` | tábua, cercas |
| 12 | Pedra | `#8B9299` | rochas, lajes |
| 13 | Pedra sombra | `#5F666D` | base de rochas |
| 14 | Terra | `#7A5C3E` | caminhos, terra lavrada |
| 15 | Grama média | `#4C7A45` | campo (tile base) |
| 16 | Água | `#4E7E8F` | poça, riacho |

Noite/iluminação é multiplicativa (`CanvasModulate` + `PointLight2D`), então
a mesma paleta lê dia e noite sem variantes pintadas por horário.

## O que NÃO queremos

- Nada de primitiva provisória na build (caixa/cápsula colorida como "arte").
- Nada de SVG solto como arte final de personagem/criatura após o piloto:
  sprite final = render do Blender com fonte `.blend` versionada.
- Sem texto/letreiro dentro de textura (HUD e painéis são UI do engine).
- Sem pixel-art improvisada: se não for render 3D→2D do pipeline, não entra.
- Sem asset sem origem: todo sprite final aponta para um `.blend` em
  `source_assets/blender/` registrado no `ASSET_REGISTER.md`.

## Proporções e escala (resumo; detalhe em ART_BIBLE.md)

- Personagem/criatura legíveis a ~40 px de altura na tela em jogabilidade.
- Farfalho: corpo periforme, cabeça fundida ao corpo (sem pescoço), orelhas
  de folha destacadas — silhueta reconhecível pequena.
- Sombra de contato suave sob cada ator/objeto alto; luz coerente vindo de
  cima-esquerda nos renders (sol/key do Blender).

## Critério "impecável" (verificável)

Direção, personagens, criaturas, cenário, iluminação 2D, feedback, UI e áudio
no padrão da tabela do documento de transição colado pelo responsável
(consistência, legibilidade, acabamento). Nenhum asset entra sem passar pelo
piloto do Farfalho como régua (DEC-010). Fases e critérios: `VERTICAL_SLICE.md`.

## Bible de execução (regras de asset)

### De `ART_BIBLE.md`
- Data: 2026-12-11 · Companion: `ART_DIRECTION.md`, `PIPELINE_2D.md`.
  Status: **travada no piloto**; ajustes só via DECISIONS.md com motivo.

## Silhueta e forma

- Leitura em 1 segundo: massa principal + 1 traço de identidade (Farfalho =
  corpo de musgo + orelhas de folha + núcleo âmbar no peito).
- Formas arredondadas (blobs/tubos do `blib.py`), zero cubo pelado visível;
  bevel onde houver madeira/pedra.
- Contorno: **sem outline pintado** — a separação vem de sombra/luz do render
  e da sombra de contato no engine. (Os SVGs antigos usavam stroke; os renders
  novos não precisam, e misturar os dois estilos no mesmo ator é proibido.)

## Proporções de referência (Farfalho)

Modelo Blender ~1,0 m de altura total (pés → ponta das orelhas):

| Parte | Regra |
|---|---|
| Corpo | periforme, mais largo embaixo (centro z≈0,40, raio 0,34) |
| Barriga | creme, deslocada para a frente do corpo (−Y Blender) |
| Orelhas | folhas alongadas (escala z 1,25), base z≈0,62, inclinadas ±22° |
| Olhos | esferas escuras + brilho; fechados quando "cansado" (pose, não textura) |
| Núcleo | esfera emissiva âmbar no peito z≈0,34 — única fonte de glow |
| Patas | 4 tubos curtos; em caminhada, pares diagonais alternam |

## Luz e sombra (no render)

- Câmera **ortográfica**, fundo transparente (`film_transparent`), Cycles.
- Luz-chave acompanha o azimute da câmera (sol + fill), elevação ~45°,
  coerente entre direções do mesmo asset.
- Sombra projetada **não** é assada no sprite: o engine desenha a sombra de
  contato (`Juice.make_shadow`) sob o ator. Props estáticos altos recebem
  sombra de contato no engine também.
- No engine: `CanvasModulate` para dia/noite; `PointLight2D` para núcleo do
  Farfalho, fogueira e lampiões (Fase 3 do plano de transição).

## Resolução, célula e enquadramento (contrato do sprite)

| Item | Valor travado |
|---|---|
| Célula | **128×128 px**, transparente |
| Render-fonte | 320×320 no Blender, reduzida para a célula (mesma câmera = mesmo enquadramento em todos os frames) |
| Criatura na célula | ~92 px de altura (pés na linha y=112, centro x=64) |
| Pivô no engine | pés na origem do nó → `AnimatedSprite2D.position.y` compensa (centro da célula fica ~48 px·escala acima dos pés) |
| Direções | 3 renders (frente, costas, perfil) × flip horizontal = **4 direções** |
| Ordem das linhas na sheet | linha 0 = frente (down), 1 = costas (up), 2 = perfil (side; flip = outro lado) |
| Colunas | frames da animação, em ordem |
| Arquivo | `assets/sprites/<asset>/<asset>_<anim>.png` (ex.: `farfalho_walk.png`) |

Props estáticos: célula única dimensionada pelo asset (árvore 192×256,
pedra 128×128), mesma regra de enquadramento (câmera ortográfica fixa,
fundo transparente), nome `assets/sprites/<asset>.png`.

## Animações mínimas (piloto)

| Anim | Frames | Uso no engine |
|---|---|---|
| `idle` | 4 (respiração: squash do tronco + balanço de orelhas) | parado |
| `walk` | 6 (bob + alternância de pares de patas + balanço) | andando/viajando |
| `happy` | 6 (salto curto com squash&stretch) | interação/recrutamento |
| `tired` | 4 (curvado, orelhas caídas, respiração lenta) | descanso/vigor baixo |

Timing é intencional: antecipação → ação → assentamento. Nada de bob
procedural por código sobre sprite já animado (dupla animação = robótica).

## Nomenclatura e fontes

- Gerador: `source_assets/blender/build_<asset>_2d.py` (reusa `blib.py`).
- Fonte: `source_assets/blender/<asset>_2d.blend` (com rig/câmera/ação).
- Frames brutos: `source_assets/blender/<asset>2d_frames/` (não versionar
  se forem só intermediários; versionar a sheet final e o `.blend`).
- Composição: `source_assets/blender/compose_<asset>_sheets.py` (PIL,
  determinístico) — sheet final versionada em `prototype-2d/assets/sprites/`.
- Registro obrigatório em `ASSET_REGISTER.md` (fonte, sheet, tempo medido).

## Pós-processamento permitido

Apenas composição/escala da sheet (PIL). Nada de repintar frame a frame por
fora do pipeline: se o frame está torto, corrige-se pose/câmera no Blender e
re-renderiza — a fonte manda no sprite.

## Pipeline 2D (histórico)

### De `PIPELINE_2D.md`
- Data: 2026-12-11 · Ferramentas: Blender 5.0.1 headless, Python+Pillow
  (composição), Godot 4.7 (`AnimatedSprite2D` + `AtlasTexture`/`SpriteFrames`
  montados em código). `blib.py` é a biblioteca-base (bmesh, materiais
  Principled com hex sRGB→linear, sem operadores de contexto frágeis).

## Fluxo por asset animado

1. **Modelar** (`source_assets/blender/build_<asset>_2d.py`):
   partes separadas sob raiz (`Root → BodyRig → {corpo, barriga, olhos,
   núcleo, orelhas, rabo} + 4 patas com pivô no quadril`). Materiais só com
   cores da paleta de `ART_DIRECTION.md`.
2. **Animar** com keyframes procedurais em Python: uma ação por clipe
   (`idle`, `walk`, `happy`, `tired`), poses por função do tempo
   `pose(clip, t)` — antecipação/assentamento incluídos.
3. **Renderizar** cada clipe em 3 azimutes (frente −Y, costas +Y, perfil +X),
   câmera ortográfica travada (mesmo `ortho_scale`/centro em tudo), fundo
   transparente, Cycles CPU, luz-chave que acompanha o azimute.
   Saída: `source_assets/blender/<asset>2d_frames/<clip>_<dir>_<frame>.png` (320×320).
4. **Compor** (`compose_<asset>_sheets.py`, Pillow): reduz cada frame para a
   célula 128×128 mantendo o enquadramento fixo e monta
   `prototype-2d/assets/sprites/<asset>/<asset>_<clip>.png` com linhas
   [frente, costas, perfil].
5. **Integrar** no Godot: `CreatureSpecies` (ou equivalente) recebe as sheets
   (`idle_sheet` etc.) + `sheet_cell=128`; o ator monta `SpriteFrames` em
   código fatiando a sheet em `AtlasTexture`s. Sem sheets → fallback para a
   arte antiga (SVG), para nunca quebrar a cena no meio de uma migração.
6. **Validar**: import headless do `prototype-2d` + smoke com checks do
   sprite (animações existem, troca walk/tired) + `--shot` inspecionado.
7. **Registrar**: `ASSET_REGISTER.md` (fonte `.blend`, sheets, tempo real por
   etapa medido no relógio), `IMPLEMENTATION_LOG.md`, e o `.blend` versionado.

## Comandos (valores reais desta máquina)

```bash
BLENDER="/c/Program Files/Blender Foundation/Blender 5.0/blender.exe"
GODOT="/c/Users/muril/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"

"$BLENDER" --background --factory-startup --python source_assets/blender/build_farfalho_2d.py
python source_assets/blender/compose_farfalho_sheets.py
"$GODOT" --headless --editor --path prototype-2d --import --quit
"$GODOT" --headless --path prototype-2d -- --smoke
"$GODOT" --path prototype-2d -- --shot
```

Após qualquer `.png` novo em `prototype-2d/assets/`, rodar o import antes de
executar (ver ERR-003/BUG-006 nos docs do slice 3D: headless trava sem import).

## Regras que não se negociam

- Mesma câmera ortográfica para todos os frames/direções do asset (senão o
  sprite "dança" no engine).
- Fonte `.blend` e script gerador versionados **junto** da sheet; sprite sem
  fonte não entra.
- Medição de tempo por etapa com relógio do sistema (`date +%s`), registrada
  no `ASSET_REGISTER.md` — nada de estimativa inventada.
- Erro de pipeline vira entrada em `ERRORS_AND_WARNINGS.md` no mesmo dia;
  alegação rebaixada, nunca disfarçada.
- O slice 3D (`assets/models/`, `scenes/main/main.tscn` 3D) **não** é tocado
  por este pipeline: ele é histórico preservado (DEC-009).

## Fatia vertical 2D (histórico e critérios)

### De `VERTICAL_SLICE.md`
- Data: 2026-12-11 · Fonte do escopo: documento de transição colado pelo
  responsável (Fases 0–7). Este arquivo estratifica o que está **feito e
  verificado**, o que está **em execução** e o que é **plano** — nada aqui
  declara concluído o que não foi executado e testado.

## Escopo fixo da fatia (Fase 6 do plano)

20–30 minutos jogáveis de ponta a ponta, sem nada provisório: um bioma,
uma vila com 3 NPCs, 2 criaturas (Farfalho + segunda com função distinta),
3 estações construíveis com bifurcação de progressão, ferramentas com golpe
e desgaste, save/load JSON versionado em `user://`, dia/noite integrado à
iluminação e ao áudio, UI final, áudio completo mixado (buses Master/Music/
SFX/Ambient/UI), recálculo de navegação ao construir, rotina diária + diálogo
contextual dos NPCs.

## Critérios de aceite (verificáveis)

1. Jogador externo completa a fatia em 20–30 min sem travar (playtest humano
   registrado em `PLAYTESTS.md`).
2. Save/load preserva inventário, estruturas, criaturas, objetivos e posição.
3. Nenhum asset provisório na build (zero SVG/primitiva como arte final).
4. Smoke headless verde cobrindo o loop completo + capturas inspecionadas.
5. Áudio mixado sem estourar/inaudível, licenças em `AUDIO_REGISTER.md`.

## Estado estratificado (2026-12-11)

| Fase do plano | Estado | Evidência |
|---|---|---|
| 0 — Travar a arte | **Feita nesta sessão** | `ART_DIRECTION.md`, `ART_BIBLE.md`, `PIPELINE_2D.md`, DEC-008..010, este arquivo |
| 1 — Piloto Farfalho | **Feito e verificado (piloto)** | `.blend`+sheets+integração; import exit 0, smoke 50/50, shots inspecionadas; vídeo/playtest humano NÃO feitos |
| 2 — Base de arte | **Parcial: lotes 1 e 2 feitos e verificados** (jogador + vegetação + acampamento/construções renderizados; tileset/chão/NPCs pendentes) | jogador sheets idle/walk + 10 props vegetação + 6 props acampamento Blender integrados com fallback SVG; import exit 0, smoke 62/62, shot+motion inspecionados; vídeo/playtest humano NÃO feitos |
| 3 — Animação/feedback | Plano (parcial no piloto: animações do Farfalho) | juice de coleta/construção, `PointLight2D`/`CanvasModulate`, paralaxe |
| 4 — UI/UX | Plano | tipografia, ícones finais, HUD refeito, acessibilidade |
| 5 — Áudio | Plano | buses, passos por superfície, ambiente, trilha — `AUDIO_REGISTER.md` |
| 6 — Fatia vertical | Plano | segunda criatura, 3ª receita/estrutura, save/load, playtest 20–30 min |
| 7 — Expansão | Plano | segundo bioma, tiers, tarefas automáticas, evento comunitário |

