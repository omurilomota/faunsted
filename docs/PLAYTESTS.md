# PLAYTESTS — Registro de testes e experiências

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
