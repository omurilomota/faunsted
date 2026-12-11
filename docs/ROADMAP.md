# ROADMAP

Legenda: Ideia → Planejado → Em desenvolvimento → Implementado → Testado →
Validado por jogadores.

## Visão de longo prazo (do responsável)
Mundo aberto pós-apocalíptico em recuperação: múltiplos biomas e comunidades,
criaturas como identidade central, propriedade evolutiva, rotina de vida,
economia entre vilas, eventos dinâmicos, áudio/música originais,
"sonhar é de graça" com execução incremental e inteligente.

## Sistemas fundamentais
- [x] Vertical slice jogável (vila, casa, floresta, NPCs, criatura, evento) — Testado
- [x] Pipeline Blender → glTF com fontes `.blend` — Testado (6 assets + arbusto)
- [ ] Personagem/NPCs rigados com animações esqueléticas — Planejado (Fase D)
- [ ] Prédios restantes em Blender (mercearia, oficina, casas) — Planejado
- [ ] Texturas procedurais/baked (casca, pedra, madeira, telha) — Planejado
- [ ] LODs e variações de vegetação (pinheiro etc.) — Planejado
- [ ] Ferramentas equipáveis com uso (machado corta árvore) — Planejado
- [ ] Construção/reforma da propriedade — Planejado
- [ ] Agricultura (solo→plantar→regar→colher→cozinhar; Farfalho/fertilizante) — Planejado
- [ ] Áudio/música originais com buses e registro — Planejado (ver AUDIO_REGISTER)
- [ ] UI com identidade própria + mapa/diário — Planejado

## Próximos protótipos
1. **Fase D — Vertical slice de qualidade:** jogador/NPC rigados; prédios
   restantes; texturas; clique: medição de FPS/draw calls com assets novos.
2. **Fase E — Expansão tecnológica:** 2 regiões conectadas, streaming,
   persistência e mapa de descoberta.
3. **Fase F — Conteúdo:** novos biomas/comunidades/espécies sobre a pipeline
   validada (sem conteúdo em massa antes disso).

## Experimentos
- LOD por visibility range com 2–3 meshes da mesma árvore.
- Variação de cor por instância (uniformes de material) para quebrar repetição.
- Samambaia/pinheiro como segunda espécie de floresta.

## Riscos
Ver `AGENT_ANALYSIS_AND_PROPOSALS.md` §Riscos e auditoria item 9.

## Marcos de produção
- M1 (2026-12-11): pipeline Blender validada + 6 assets integrados + docs.
- M2: vertical slice de qualidade (personagens/prédios/texturas).
- M3: duas regiões conectadas com persistência.
- M4: áudio original completo + UI final.
