# Flow Architect — Game Design Document

## Conceito
Adventure 2D com puzzles de infraestrutura urbana. Tom cômico e debochado estilo Monkey Island.
Estética blueprint — azul técnico, linhas de planta.
Lançamento em episódios — permite ajustar a história conforme reação dos jogadores.

---

## Protagonista
- Nome e gênero definidos pelo jogador no início
- Perfil: morador comum (operário de fábrica ou estudante novo na cidade)
- Personalidade: O Pragmático — só quer resolver o problema, humor vem da frustração com burocracia absurda
- Não sabe nada de infraestrutura — aprende com os NPCs ao longo do jogo
- Ao longo da história conhece alguém (subplot romântico)

---

## Narrativa

**Tema central:** quando as pessoas finalmente se falam, os problemas se resolvem.
Os puzzles de conectar redes são uma metáfora literal do enredo.

Não há vilão — apenas uma cidade onde cada departamento olha só pro próprio quintal e nunca se comunicou.

### Ato 1 — "Só quero tomar banho"
- Protagonista acorda sem água
- Vai reclamar, encontra a Piper na rua — ela sabia do problema mas ninguém quis ouvir
- Entra na prefeitura, conhece o Burocrata que bloqueia tudo com formulários
- Primeiro puzzle: conserta algo sozinho na base da tentativa

### Ato 2 — "Como isso ainda funciona?"
- Descobre que água, luz e gás são departamentos completamente isolados — nunca se falaram
- Protagonista vira mensageiro involuntário entre eles
- Conhece o Morador Idoso que explica como tudo funcionava décadas atrás
- Em algum momento na bagunça, conhece alguém (subplot romântico)
- Surpresas ao longo do caminho:
  - Piper sabia do problema há meses mas ninguém ouviu
  - O Burocrata que bloqueia tudo no início vira o maior aliado no final
  - O Prefeito não é corrupto — só completamente alienado, nunca teve um problema prático
  - O Morador Idoso guarda o segredo de como a cidade funcionava antes
  - Os departamentos nunca realizaram uma reunião conjunta na história da cidade

### Ato 3 — "Peraí, eu sei fazer isso"
- Protagonista percebe que aprendeu mais sobre a cidade do que qualquer funcionário
- Organiza sem querer a primeira reunião conjunta de todos os departamentos
- Prefeito aparece — bem-intencionado mas alienado, nunca tinha descido do gabinete
- Burocrata, sem formulário para a situação, finalmente age por conta própria
- Grande puzzle final: todas as redes conectadas ao mesmo tempo
- Final feliz: as pessoas se entendem, as coisas funcionam, protagonista finalmente toma banho

---

## Mecânicas

### Exploração (Adventure)
- Personagem anda pelo cenário top-down, interage com objetos e NPCs
- Diálogos com caixas de texto estilo anos 90, retratos circulares em blueprint
- Murmúrio sonoro por personagem (estilo The Sims) — tom/pitch/ritmo único por personagem

### Sistema de Itens
Parte central do adventure — o jogador precisa obter componentes antes de resolver os puzzles.
Cada item vira pretexto para explorar a cidade e conhecer personagens.

**Exemplo de cadeia:**
```
Bomba d'água quebrada
 → Precisa de bomba nova
 → Loja exige nota fiscal da prefeitura
 → Burocrata exige formulário X
 → Formulário X só existe no departamento Y
 → ... (cadeia cômica)
 → Consegue a bomba → minigame de instalação
```

| Rede | Itens | Personagens envolvidos |
|---|---|---|
| Água | Bombas, canos, registros | Piper, loja hidráulica, síndico |
| Elétrica | Postes, disjuntores, cabos | Eletricista, concessionária |
| Gás | Válvulas, medidores | Técnico de gás, bombeiro |
| Esgoto | Tubos, tampas, selos | (alto potencial cômico — alguém desce ao esgoto) |

### Puzzles (Minigames)
- Conectar redes de infraestrutura: água, luz elétrica, gás, esgoto
- Ativados após obter os itens necessários
- Dificuldade cresce conforme a história avança
- Desbloqueados conforme o protagonista aprende com os NPCs

### Sistema de Skill
- Protagonista começa sem conhecimento
- Aprende com NPCs especialistas (Piper → encanamento, eletricista → elétrica, etc.)
- Cada skill aprendida desbloqueia puzzles mais complexos

---

## Personagens

| Personagem | Tipo | Personalidade | Status |
|---|---|---|---|
| Protagonista | Jogador | Pragmático, frustrado, aprende rápido | A criar |
| Piper | NPC — Técnica água/esgoto | Competente, ignorada, direta | Arte pronta (piper.png) |
| Burocrata | NPC — Prefeitura | Obstrução involuntária, vira aliado | A criar |
| Morador Idoso | NPC — Vizinho | Nostálgico, guarda segredos da cidade | A criar |
| Prefeito | NPC — Político | Bem-intencionado, completamente alienado | A criar |
| Interesse Romântico | NPC | A definir | A criar |
| Eletricista | NPC — Técnico elétrica | A definir | A criar |
| Técnico de gás | NPC | A definir | A criar |
| Policial | NPC | A definir | A criar |
| Moradores | NPCs genéricos | A definir | A criar |

---

## Estrutura de Episódios

**Episódio 1 — "Sem Água"** (Ato 1 completo + início do Ato 2)
- Apartamento, prédio, rua, prefeitura
- Personagens: Protagonista, Piper, Burocrata, 1-2 moradores
- Puzzle: rede de água
- Termina com: luz caindo na cidade

**Episódio 2 — "No Escuro"** (Ato 2)
- Subestação elétrica, loja de materiais, casa do Morador Idoso
- Personagens: Eletricista, Morador Idoso, interesse romântico aparece
- Puzzle: rede elétrica
- Revela: os departamentos nunca se falaram

**Episódio 3 — "Cheiro Estranho"** (Ato 2 continuação)
- Rua com vazamento de gás, bombeiros, técnico de gás
- Puzzle: rede de gás + esgoto
- Alguém desce ao esgoto

**Episódio 4 — "Finalmente"** (Ato 3)
- Reunião dos departamentos, gabinete do prefeito
- Puzzle final: todas as redes
- Desfecho: tudo funciona, protagonista toma banho

---

## Roadmap Técnico

### Fase 1 — Fundação
- [ ] Estrutura de cenas do projeto
- [ ] Tela de criação de personagem (nome + gênero)
- [ ] Movimento do protagonista (top-down)
- [ ] Sistema de diálogo com retratos e murmúrio

### Fase 2 — Sistemas Core
- [ ] Sistema de inventário (itens)
- [ ] Minigame de conectar tubulações (água)
- [ ] Integração exploração → item → puzzle
- [ ] Sistema de skill básico

### Fase 3 — Episódio 1
- [ ] Cenários: apartamento, prédio, rua, prefeitura
- [ ] NPCs: Piper + Burocrata + moradores com diálogos completos
- [ ] Loop completo do Episódio 1

### Fase 4 — Expansão
- [ ] Episódios 2, 3 e 4
- [ ] Novos tipos de rede e puzzles
- [ ] Subplot romântico
- [ ] Arte de todos os personagens
