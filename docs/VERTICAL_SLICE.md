# VERTICAL_SLICE — Fatia vertical impecável 2D (escopo e aceite)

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
