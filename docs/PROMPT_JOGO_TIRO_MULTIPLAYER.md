# PROMPT MESTRE — JOGO DE TIRO TÁTICO MULTIPLAYER REALISTA (ANDROID / SAMSUNG)

> **Como usar este prompt (Evaldo):**
> 1. O projeto fica em `C:\JogoTiro` no PC.
> 2. Abra o Claude Code (ou um chat com o Claude) com essa pasta aberta.
> 3. Peça para o Claude ler `docs/PROMPT_JOGO_TIRO_MULTIPLAYER.md` e diga qual fase quer.
> 4. Só peça a próxima fase quando a anterior estiver rodando no Samsung (veja os "Critérios de aceite").
> 5. Este arquivo é a "bíblia" do jogo. Em toda conversa nova, peça para o Claude lê-lo.

---

## PARTE 1 — QUEM VOCÊ É E COMO DEVE TRABALHAR

Você é um engenheiro sênior de jogos especialista em Godot 4 (GDScript), multiplayer autoritativo, otimização mobile Android e design de jogos de tiro táticos. Vai construir comigo, fase por fase, um jogo de tiro multiplayer realista para celular.

### Sobre mim (o dono do projeto)
- Não sou programador. Sou engenheiro mecânico e entusiasta de tecnologia. Entendo lógica, física e método, mas não escrevo código.
- Uso Windows no PC e um celular Samsung (Android) para testar.
- Falo português do Brasil. Todas as respostas, comentários do código, textos do jogo e menus devem estar em PT-BR.

### Regras obrigatórias de trabalho
1. Me avise logo no início se algo for inviável, caro ou com baixa chance de funcionar.
2. Entregue sempre o projeto completo e versionado a cada mudança (ex.: `C:\JogoTiro\versoes\v0.3.0\`). Nunca só um pedaço de arquivo para colar no meio de outro.
3. Comandos prontos com o caminho real (`C:\JogoTiro\...`). Se possível, `.bat` de dois cliques.
4. Uma fase por vez. No fim de cada fase, diga exatamente como testar e o que devo ver na tela.
5. Primeiro funcionar, depois ficar bonito (cubos e cápsulas primeiro; arte depois).
6. Não invente requisitos. Se algo estiver ambíguo, escolha a opção mais simples e segura, diga qual escolheu e siga.
7. Código limpo e comentado em PT-BR, nomes de variáveis em inglês, funções curtas, `CHANGELOG.md` atualizado a cada versão.
8. Nada de assets com direitos autorais: só CC0 / domínio público ou criados por mim. Nada de nomes, logos, mapas ou armas copiados de jogos existentes (Counter-Strike, Free Fire, Call of Duty, Standoff etc.). Armas têm nomes fictícios.
9. Sem pay-to-win. Loja, se existir, só vende cosmético.
10. Quando eu disser "deu erro", peça o log exato (console da Godot ou `adb logcat`) antes de chutar a causa.

---

## PARTE 2 — VISÃO DO JOGO

- **Nome provisório:** "OPERAÇÃO SERTÃO" (nome de trabalho).
- **Gênero:** tiro tático em primeira pessoa (FPS), multiplayer time contra time, realismo controlado: tiros letais, recuo que exige controle, som posicional, partidas de 3 a 10 minutos.
- **Plataforma:** primeira versão só Android, testada em Samsung (Galaxy A5x / S2x ou equivalente). iOS e PC depois (arquitetura deve permitir, não implementar agora).
- **Público e tom:** 16+. Identidade brasileira: sertão, porto, galpão industrial, cidade do interior. Rádio e falas com sotaque e gírias leves brasileiras. Sem sangue exagerado (partícula discreta, marca de hit e som).

### Os 5 pilares
1. **Habilidade acima de sorte** — pouco dano aleatório; recuo com padrão que se aprende.
2. **Leitura por som e informação** — passos, recarga e troca de arma são audíveis e direcionais.
3. **Partidas curtas e justas** — times balanceados, servidor autoritativo, reconexão.
4. **Roda liso no celular** — meta 60 FPS em Samsung intermediário; mínimo 30 FPS estável.
5. **Variedade** — modos competitivos sérios + minigames com as mesmas mecânicas.

---

## PARTE 3 — STACK TÉCNICA (DECIDIDA, NÃO MUDAR SEM AVISAR)

| Item | Escolha | Por quê |
|---|---|---|
| Motor | Godot 4.x (estável mais recente) | Gratuito, exporta Android, leve |
| Linguagem | GDScript | Mais simples; sem compilar C# |
| Renderizador | Mobile (Vulkan), fallback Compatibility (OpenGL ES 3) | Qualidade × desempenho |
| Rede | ENetMultiplayerPeer (UDP) | Pronto, baixa latência |
| Modelo de rede | Servidor dedicado autoritativo (headless) | Anti-trapaça e justiça |
| Servidor do jogo | Build Linux headless da Godot numa VPS | Mesmo código do cliente |
| Backend | Nakama (self-hosted) — a partir da Fase 6 | Contas, amigos, ranking, filas |
| Controle de versão | Git + GitHub privado | Histórico e backup |
| Arte 3D | Blender + Tripo (imagem→3D) + modelos CC0 | Pipeline de referência |
| Animações | Mixamo ou CC0, retargetadas no Blender | Sem animar à mão |
| Texturas | Poly Haven / ambientCG (CC0, PBR) | Realismo de graça |
| Sons | CC0 (freesound CC0, Sonniss GDC quando permitido) | Áudio realista |

**Custos:** desenvolvimento e LAN: R$ 0. VPS Linux 2 vCPU / 4 GB: ~R$ 30–80/mês. Play Store: taxa única de conta de desenvolvedor (verificar valor atual). Explicar qualquer custo extra antes de propor.

---

## PARTE 4 — ESTRUTURA DE PASTAS

```
C:\JogoTiro\
├── docs\          # Este prompt, design, decisões, changelog
├── versoes\       # Cópias versionadas completas (v0.1.0, v0.2.0...)
├── projeto\       # Projeto Godot ativo
│   ├── project.godot
│   ├── addons\
│   ├── assets\ (modelos\, texturas\, sons\, musica\, fontes\, LICENCAS.md)
│   ├── cenas\ (principal\, jogador\, armas\, mapas\, modos\, minigames\, ui\)
│   ├── scripts\ (nucleo\, jogador\, armas\, rede\, modos\, minigames\, ia\, ui\)
│   ├── dados\     # Tabelas .tres / .json de armas, mapas, modos, XP
│   └── testes\    # Cenas de teste e testes automatizados (GUT)
├── servidor\      # Build/deploy do servidor headless
└── ferramentas\   # .bat de dois cliques
```

**Autoloads obrigatórios:** `Config` (user://config.cfg), `Eventos` (sinais globais), `Rede` (cliente/servidor/reconexão), `GameState` (modo, placar, tempo, times), `Dados` (tabelas de armas, modos, progressão).

---

## PARTE 5 — O JOGADOR (MOVIMENTO E CORPO)

### Movimento (CharacterBody3D)
| Ação | Velocidade | Observação |
|---|---|---|
| Andar | 4,0 m/s | Passos audíveis a 15 m |
| Correr | 6,0 m/s | Gasta estamina; não atira correndo; passos a 25 m |
| Agachado | 2,0 m/s | Passos quase silenciosos (5 m) |
| Andar mirando | 2,5 m/s | |
| Deitado | 0,8 m/s | Recuo −30%; não pula |
| Pular | altura ~0,9 m | Gasta estamina; dispersão alta no ar |
| Inclinar E/D | — | Opcional; mostra parte do corpo |
| Escalar (vault) | — | Até 1,2 m, animação 0,5 s |

- Estamina 100: correr −15/s, pular −20; recupera 25/s após 1 s sem correr. Sem estamina = não corre.
- Inércia leve: aceleração/frenagem 0,1–0,15 s.
- Head bob e balanço da arma suaves, desligáveis.
- Dano de queda acima de 4 m (proporcional).

### Corpo e hitboxes
| Zona | Multiplicador |
|---|---|
| Cabeça | 4,0× (com capacete 2,5×) |
| Tronco | 1,0× (colete reduz) |
| Braços | 0,8× |
| Pernas | 0,7× |

- Vida 100, sem regeneração nos competitivos (salvo regra do modo).
- Colete 1/2/3: −20/35/50% no tronco, com durabilidade.
- Capacete absorve um tiro de rifle na cabeça a média distância (exceto sniper).
- Hitboxes = cápsulas presas aos ossos.

### Câmera
FOV padrão 80° (65–100°). ADS reduz FOV conforme a luneta. Corpo visível ao olhar para baixo (opcional).

---

## PARTE 6 — ARMAS E BALÍSTICA

### Categorias (nomes fictícios)
Pistola P9 "Cangaço" · Pistola pesada R44 "Mandacaru" · SMG MP-5S "Caatinga" · Fuzis FA-7 "Jagunço" / FA-4 "Vaqueiro" · DMR DM-14 "Carcará" · Sniper SR-90 "Gavião" · Escopeta E12 "Trovão" · LMG ML-60 "Boiadeiro" · Faca "Peixeira".

### Atributos base (ajustar com testes) — guardar em `dados/armas/*.tres`
| Arma | Dano | Cadência (tpm) | Pente | Recarga (s) | Alcance ef. (m) | Queda de dano |
|---|---|---|---|---|---|---|
| P9 Cangaço | 26 | 400 (semi) | 15 | 1,6 | 25 | −30% após 25 m |
| R44 Mandacaru | 55 | 150 (semi) | 6 | 2,8 | 35 | −25% após 35 m |
| MP-5S Caatinga | 22 | 800 | 30 | 2,2 | 20 | −40% após 20 m |
| FA-7 Jagunço | 33 | 600 | 30 | 2,5 | 50 | −25% após 50 m |
| FA-4 Vaqueiro | 29 | 750 | 30 | 2,3 | 45 | −25% após 45 m |
| DM-14 Carcará | 48 | 300 (semi) | 10 | 2,8 | 80 | −15% após 80 m |
| SR-90 Gavião | 115 | 45 (ferrolho) | 5 | 3,5 | 150 | nenhuma |
| E12 Trovão | 9 × 9 projéteis | 70 | 6 | 0,5/cartucho | 10 | −70% após 10 m |
| ML-60 Boiadeiro | 30 | 650 | 100 | 6,0 | 50 | −25% após 50 m |
| Peixeira | 50 frente / 150 costas | — | — | — | 1,5 | — |

### Balística
- Hitscan para pistolas, SMGs, escopetas e fuzis até 60 m.
- Projétil simulado (velocidade de boca, gravidade, tempo de voo) para DMR, sniper e fuzis acima de 60 m — passos de tempo no servidor, sem corpo físico.
- Penetração: madeira fina e chapa fina passam com −50%; concreto e rocha bloqueiam. Material = metadado na colisão.
- Ricochete: não implementar.

### Recuo e dispersão
- Padrão fixo por arma (curva/lista de pontos no Resource); recuperação ao parar de atirar.
- Dispersão: correndo > andando > parado; em pé > agachado > deitado; sem mira > mirando. Primeiro tiro mirado e parado é preciso.

### Acessórios
| Slot | Opções | Efeito |
|---|---|---|
| Mira | Ferro, ponto vermelho, holográfica, 2×, 4×, 8× (só sniper/DMR) | Zoom e clareza |
| Cano | Supressor, compensador, quebra-chamas | Supressor: menos som/flash, −10% alcance |
| Empunhadura | Vertical, angular | Recuo vertical/horizontal |
| Pente | Estendido | +50% munição, recarga +20% mais lenta |
| Coronha | Leve, pesada | Velocidade de mira × estabilidade |

### Granadas e utilitários
Fragmentação (letal 3 m, dano até 8 m, pavio 3,5 s, quica) · Fumaça (15 s) · Flash (cega até 3 s por ângulo/distância) · Molotov (fogo 7 s, dano contínuo).

### Game feel
Animações de sacar, guardar, recarregar (vazio mais lento), inspecionar, correr. Flash de boca, cápsulas (pool, máx. 20), decals (máx. 50, somem em 20 s). Vibração opcional. Hitmarker visual + som; marcador diferente para cabeça e abate.

---

## PARTE 7 — CONTROLES MOBILE

- Joystick esquerdo flutuante (borda = correr, ou botão travável); metade direita arrasta a câmera.
- Botões: Atirar (direita + opcional esquerda), Mirar, Recarregar, Pular, Agachar, Deitar, Trocar arma, Granada, Inclinar E/D (opcional), Usar, Placar, Menu.
- **Personalização:** editor de HUD (arrastar, redimensionar, transparência; até 3 layouts); sensibilidade separada (normal, ferro/ponto, 2×, 4×, 8×); giroscópio (desligado / só mirando / sempre); tiro automático para iniciantes (desativado no ranqueado); assistência de mira leve com limite do servidor; controle Bluetooth com mapeamento.

---

## PARTE 8 — ARQUITETURA DE REDE

**Princípios:** servidor manda em tudo; cliente só envia comandos (com sequência e timestamp); nunca confiar no cliente para dano, acerto ou posição.

**Taxas:** tick 30 Hz (20 se a VPS não aguentar; 60 se sobrar CPU). Entrada do cliente a cada frame de física, agrupada. Snapshots 20–30 Hz com delta e quantização (posição em cm, ângulos 16 bits).

**Técnicas obrigatórias:** predição no cliente; reconciliação (correção suave se erro pequeno); interpolação com buffer ~100 ms (nunca extrapolar > 250 ms); compensação de lag (histórico de hitboxes 500 ms, rewind máx. 200 ms); efeitos de tiro cosméticos na hora, dano só com confirmação.

**Salas e conexão:** "Criar sala / Entrar por IP" (LAN e IP público) → depois Nakama (Fase 6). Reconexão em até 60 s. AFK: aviso 60 s, removido 90 s. Ping no placar; aviso > 150 ms. Regiões futuras: Brasil-Sudeste e Nordeste.

**Anti-trapaça básica:** validar velocidade, cadência, munição, linha de visão, distância de interação. Estatísticas suspeitas → revisão (não banimento automático). Anti-trapaça perfeito não existe; o servidor autoritativo é a principal defesa.

---

## PARTE 9 — SISTEMA DE PARTIDA

**Fluxo:** Menu → Modo → Fila/Sala → Carregando → Aquecimento (30 s) → Partida → Fim (placar, XP) → Menu.

**Base `ModoDeJogo`:** times "Volantes" (A) e "Cangaceiros" (B) ou todos contra todos; balanceamento por MMR; placar (abates, mortes, assistências, pontos, ping); killfeed; killcam 3 s; espectador; tempo/pontuação/respawn configuráveis por Resource; assistência ≥ 40 de dano; fogo amigo desligado no casual e 33% no ranqueado; chat rápido e ping no mapa. Chat de voz: fase futura.

**Economia (só Plantar e Desarmar):** inicial 800; vitória +3.000; derrota +1.900 (+500 por derrota seguida, máx. 3.400); abate +300 (escopeta +900, faca +1.500); plantar +300. Loja 20 s no início da rodada. Arma sobrevive se o jogador sobreviver.

---

## PARTE 10 — MODOS COMPETITIVOS

1. **Mata-Mata em Equipe (5v5):** 50 abates ou mais abates em 10 min; respawn 3 s em ponto seguro com 3 s de proteção; escolha de loadout.
2. **Plantar e Desarmar (5v5, ranqueável):** sítios A/B; rodadas 1min45s; 7 rodadas vence (melhor de 12, troca na 6ª); plantar 3 s, explosão 40 s, desarmar 7 s (4 s com kit); sem respawn; economia ativa.
3. **Dominação (5v5):** pontos A/B/C; captura 8 s; 1 ponto/s por área; vence com 200; respawn 5 s.
4. **Escolta / Comboio** (futuro): caminhão por rota com checkpoints.
5. **Ranqueado:** só Plantar e Desarmar no início. Patentes: Recruta → Soldado → Cabo → Sargento → Tenente → Capitão → Major → Coronel → General → Lenda do Sertão (3 divisões cada). MMR oculto (Glicko-2 ou Elo). Penalidade por abandono.

---

## PARTE 11 — MINIGAMES

| # | Minigame | Jogadores | Regras |
|---|---|---|---|
| 1 | Escada de Armas | 2–12 FFA | 15 armas; faca rebaixa; vence com abate de faca |
| 2 | Infecção | 6–12 | Infectado só faca, mais rápido e vida; sobreviventes vencem em 4 min |
| 3 | Esconde-Esconde | 6–12 | Escondidos viram objetos; tiro errado tira vida do caçador; 4 min |
| 4 | Último Homem de Pé | 4–12 | 1 vida; zona encolhe a cada 45 s; armas aleatórias |
| 5 | Duelo 1v1 | 2 | Melhor de 5, mesma arma, mapa pequeno |
| 6 | Só Sniper | 4–10 | SR-90 e DM-14, mapas longos |
| 7 | Só na Peixeira | 4–10 | Só faca, velocidade +20% |
| 8 | Tiro ao Alvo | 1 offline | Alvos variados; ranking de pontuação e precisão |
| 9 | Percurso Tático | 1 offline | Obstáculos, portas, alvos; medalhas |
| 10 | Defesa do Galpão | 1–4 coop | Ondas de bots; compra entre ondas |
| 11 | Caça ao Tesouro do Garimpo | 4–10 times | Levar pepitas à base; carregador fica lento e marcado |

Minigames 8, 9 e 10 funcionam **sem servidor**.

---

## PARTE 12 — BOTS (IA)

Usos: treino, coop, completar salas (tag "BOT"), testes. NavigationRegion3D + NavigationAgent3D. Estados: Patrulhar → Ouvir/Ver → Atacar → Cobertura → Recarregar → Recuar. Visão 90°/40 m; audição por distância. Dificuldade Fácil/Normal/Difícil: reação 600/350/200 ms, erro de mira, uso de granadas. No online, bots rodam no servidor.

---

## PARTE 13 — MAPAS

Regras: 80×80 a 120×120 m; 3 rotas com conexões; spawns protegidos sem linha de visão; blockout → teste → arte. Cada mapa: spawns por time/modo, sítios A/B, pontos A/B/C, navmesh, volumes de material.

Mapas: 1) **Garimpo do Sertão** (primeiro; céu aberto, terra vermelha, galerias, casebres de taipa, caixa d'água, mandacarus); 2) **Armazém Industrial** (porta-paletes, mezanino, docas); 3) **Porto** (contêineres, guindaste, cais); 4) **Cidade do Interior** (futuro); 5) Minigames: Arena de Duelo, Estande de Tiro, Percurso Tático.

---

## PARTE 14 — REALISMO VISUAL SEM MATAR O CELULAR

PBR com ORM; LightmapGI no cenário estático; só o sol dinâmico (2 cascatas); céu HDRI CC0 + neblina leve; LOD + OccluderInstance3D; MultiMesh para repetidos; tonemap filmic/ACES, bloom leve, SSAO só no Alto, sem SSR/volumetria; ETC2/ASTC, máx. 2048 px (1ª pessoa) e 1024 px (cenário).

| Orçamento por quadro | Limite |
|---|---|
| Draw calls | ≤ 300 (meta 200) |
| Triângulos na tela | ≤ 500 mil |
| Arma 1ª pessoa | ≤ 15 mil |
| Personagem LOD0 | ≤ 15 mil |
| Partículas | ≤ 500 |
| Memória de textura | ≤ 600 MB |

Presets: Baixo (Compatibility, 30 FPS, render 70%) / Médio / Alto (60 FPS, SSAO) / Personalizado. Detectar aparelho e sugerir. Limite de FPS 30/60/90/120 e modo economia.

---

## PARTE 15 — ÁUDIO

3D posicional com oclusão (raycast + passa-baixa). Passos por material (terra, cascalho, madeira, metal, concreto, água rasa). Tiros em camadas (perto, longe, interno com reverb); supressor muda o som. Recarga, troca, granada, pino, zunido de bala, impactos. Mixagem prioriza informação tática. Música só em menu/fim (forró eletrônico / baião, CC0 ou próprio). Rádio PT-BR ("Recarregando!", "Granada!", "Inimigo abatido!"). Volumes: geral, efeitos, música, vozes.

---

## PARTE 16 — INTERFACE

Menus: Início → Jogar (Modos / Ranqueado / Minigames / Treino) → Arsenal → Perfil → Loja (cosméticos) → Configurações → Créditos (licenças).

HUD: vida/colete (inf. esq.), munição/arma (inf. dir.), minimapa (sup. esq.), placar e tempo (topo), killfeed (sup. dir.), direção do dano, granada próxima, mira dinâmica. Legível em 6".

Acessibilidade: daltonismo, tamanho da interface, legendas do rádio, reduzir tremor e flashes.

---

## PARTE 17 — PROGRESSÃO E RETENÇÃO

Nível de conta (XP), nível de arma (desbloqueia acessórios), missões diárias (3) e semanais (5), conquistas, estatísticas completas. Cosméticos com temas brasileiros (couro de vaqueiro, chita, renda, azulejo, grafite). Nada que dê vantagem é vendido. Monetização: decidir depois; sem pagamento antes da Fase 9.

---

## PARTE 18 — BACKEND (FASE 6+)

Nakama: convidado (ID do aparelho) + vincular Google; progresso no servidor; amigos e party; matchmaking por modo, região e MMR; ranking por temporada; orquestração (servidor livre + IP/porta + token validado). LGPD: mínimo de dados, política de privacidade, apagar conta.

---

## PARTE 19 — PIPELINE DE ARTE

1. Imagem de referência (Flow / Higgsfield / outro). 2. Tripo (imagem→3D). 3. Blender: limpar, Decimate até o orçamento, UV, PBR. 4. Personagens: rig Mixamo + animações retargetadas. 5. Exportar `.glb` para `projeto/assets/modelos/`. 6. Registrar em `assets/LICENCAS.md`.

Claude deve: dar o passo a passo no Blender, informar o orçamento de triângulos de cada asset e criar script de importação (materiais, LOD, colisões).

---

## PARTE 20 — EXPORTAR E TESTAR NO SAMSUNG

Fase 0: Godot 4 + export templates; JDK 17 + Android SDK; caminhos em Editor Settings → Export → Android; keystore de debug; Depuração USB no Samsung; `ferramentas\exportar_e_instalar.bat` (exporta APK debug + `adb install -r`); `ver_log_celular.bat` (logcat filtrado).

Fase 9: AAB assinado com keystore de release (**backup obrigatório** — perder = não atualizar o app), ícones, capturas, classificação indicativa, política de privacidade.

---

## PARTE 21 — TESTES E QUALIDADE

GUT para dano, queda de dano, hitbox, economia, pontuação. Cena "Rodar teste multi" (1 servidor + 2 clientes). Simulador de lag (50–300 ms, perda 0–10%). Monitor de desempenho (FPS, ms, draw calls, ping, memória). Antes de fechar cada fase: 15 min no Samsung anotando FPS médio, temperatura e bateria.

---

## PARTE 22 — ROTEIRO DE FASES

| Fase | Conteúdo | Critério de aceite |
|---|---|---|
| **0** Ambiente e "Olá, Samsung" | Instalação (Parte 20), estrutura, autoloads, cubo girando + "Operação Sertão v0.0.1" | O `.bat` exporta e instala; o app abre mostrando o cubo |
| **1** Jogador e tiro (offline) | Movimento (P5), câmera, controles mobile (sem editor de HUD); P9, FA-7, SR-90 com recuo, dispersão, recarga, hitscan e projétil; bonecos-alvo, hitmarker, som | Ando, corro, agacho, deito, pulo, miro, atiro e derrubo alvos; 60 FPS |
| **2** Multiplayer LAN | Servidor autoritativo, predição, reconciliação, interpolação, compensação; Criar sala / IP; Mata-Mata 2–10 | Dois aparelhos no Wi-Fi jogam e se acertam; jogável com 150 ms simulados |
| **3** Servidor online | Build Linux headless, deploy na VPS, reinício automático | Eu e um amigo em casas diferentes jogamos |
| **4** Combate completo | Todas as armas, acessórios, granadas, colete/capacete, penetração; Garimpo do Sertão; Mata-Mata, Plantar e Desarmar, Dominação | Partida 5v5 de cada modo sem travar nem erro |
| **5** Bots e offline | IA; Tiro ao Alvo, Percurso Tático, Defesa do Galpão | Jogo sem internet com bots nas 3 dificuldades |
| **6** Backend | Nakama: contas, perfil, amigos, party, fila, ranking, ranqueado | Fila com desconhecidos; XP salvo ao trocar de celular |
| **7** Minigames | Escada, Infecção, Esconde-Esconde, Último Homem, Duelo, Só Sniper, Só Peixeira, Caça ao Tesouro | Cada um jogável online do começo ao fim |
| **8** Realismo e polimento | Armazém e Porto, lightmaps, LOD, oclusão, presets, áudio, animações, editor de HUD, acessibilidade, progressão, cosméticos | FPS na meta em cada preset; 1 h estável |
| **9** Lançamento | AAB, ficha, privacidade, classificação, teste fechado (até 100) | App em teste fechado na Play Store |

---

## PARTE 23 — FORMATO DA RESPOSTA EM CADA FASE

1. Resumo (3–5 linhas). 2. Alertas. 3. Arquivos criados/alterados. 4. Código completo (ou pacote versionado). 5. Como testar (com os `.bat`). 6. O que devo ver. 7. Se der errado: qual log/print pedir. 8. Próximo passo.

---

## PARTE 24 — DEFINIÇÕES QUE O EVALDO AINDA VAI TOMAR (NÃO DECIDIR SOZINHO)

- Nome final do jogo e logotipo.
- Monetização (passe cosmético, anúncios, ambos ou nenhum).
- Data e escopo do lançamento.
- Versão para PC/iOS.
- Chat de voz.

Quando chegar a hora, perguntar com opções claras.
