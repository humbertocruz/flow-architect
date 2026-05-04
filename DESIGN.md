# Flow Architect — Game Design Document

## Conceito
Adventure 2D com puzzles de infraestrutura urbana. Tom cômico e debochado estilo Monkey Island.
Estética blueprint — azul técnico, linhas de planta.

---

## Protagonista
- Nome e gênero definidos pelo jogador no início
- Perfil: morador comum (operário de fábrica ou estudante novo na cidade)
- Personalidade: O Pragmático — só quer resolver o problema, humor vem da frustração com burocracia absurda
- Não sabe nada de infraestrutura — aprende com os NPCs ao longo do jogo

## Narrativa
Acorda com problema simples em casa → vai resolver → descobre que a cidade inteira está em colapso → cada solução abre três problemas novos → por baixo de tudo: corrupção/sabotagem.

---

## Mecânicas

### Exploração (Adventure)
- Personagem anda pelo cenário, interage com objetos e NPCs
- Diálogos com caixas de texto estilo anos 90, retratos circulares em blueprint
- Murmúrio sonoro por personagem (estilo The Sims)

### Puzzles (Minigames)
- Conectar redes de infraestrutura: água, luz elétrica, gás, esgoto
- Ativados durante a exploração em pontos específicos
- Dificuldade cresce conforme a história avança
- Desbloqueados conforme o protagonista aprende com os NPCs

### Sistema de Skill
- Protagonista começa sem conhecimento
- Aprende com NPCs especialistas (Piper ensina encanamento, eletricista ensina elétrica, etc.)
- Cada skill aprendida desbloqueia puzzles mais complexos

---

## Personagens

| Personagem | Tipo | Status |
|---|---|---|
| Protagonista | Jogador | A criar |
| Piper | NPC — Técnica água/esgoto | Arte pronta (piper.png) |
| Eletricista | NPC — Técnico elétrica | A criar |
| Técnico de gás | NPC | A criar |
| Prefeito | NPC — Político | A criar |
| Policial | NPC | A criar |
| Moradores | NPCs genéricos | A criar |

---

## Roadmap

### Fase 1 — Fundação
- [ ] Estrutura de cenas do projeto
- [ ] Tela de criação de personagem (nome + gênero)
- [ ] Movimento do protagonista (top-down)
- [ ] Sistema de diálogo com retratos e murmúrio

### Fase 2 — Primeiro Minigame
- [ ] Minigame de conectar tubulações (água)
- [ ] Integração com a exploração (trigger no cenário)
- [ ] Sistema de skill básico

### Fase 3 — Primeiro Nível
- [ ] Cenário do apartamento/bairro
- [ ] NPCs com diálogos (Piper + 1 morador)
- [ ] Loop completo: exploração → diálogo → puzzle → progressão

### Fase 4 — Expansão
- [ ] Novos tipos de rede (elétrica, gás, esgoto)
- [ ] Mais personagens e diálogos
- [ ] Narrativa central (corrupção/sabotagem)
