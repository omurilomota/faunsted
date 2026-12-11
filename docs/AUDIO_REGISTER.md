# AUDIO_REGISTER — Registro de áudio

## Estado atual (2026-12-11)

Todo o áudio do jogo é **sintetizado em runtime** (procedural, sem arquivos):
sons de UI, passos, coleta, interações, criatura e ambiências são gerados por
código no autoload de áudio (`Audio.play_at(...)` etc.). Não há músicas nem
gravações externas versionadas — portanto não há problemas de licença hoje,
mas também não há a identidade sonora final desejada pelo responsável.

## Inventário atual (runtime)

| Som | Origem | Arquivo-fonte | Licença | Estado |
|---|---|---|---|---|
| Passos, coleta, UI, interações | Síntese procedural GDScript | — (código) | Própria | Em uso (protótipo) |
| Vocalizações do Farfalho ("creature", "creature_happy") | Síntese procedural | — (código) | Própria | Em uso (protótipo) |
| Ambiente/sonhos sonoros do mundo | Síntese procedural | — (código) | Própria | Em uso (protótipo) |

## Plano (proposta da IA — ver AGENT_ANALYSIS)

- Produzir offline (Audacity/LMMS/Reaper) e versionar em `assets/audio/`:
  música (tema principal, vila, floresta, noite, tensão/crise, recuperação),
  ambiência (vento, pássaros, insetos, água, fogo), SFX por superfície e por
  ferramenta, vocalizações por criatura.
- Buses: Master, Music, Ambience, SFX, UI, Dialogue, Creature, com volumes
  configuráveis e áudio espacial 3D onde couber.
- Cada arquivo novo entra nesta tabela com origem, software, licença e estado
  antes de ser usado. Nenhuma música comercial protegida.
