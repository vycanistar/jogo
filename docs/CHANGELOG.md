# Changelog — Operação Sertão

Formato: [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/). Versões: `MAIOR.MENOR.CORREÇÃO`.

## [0.1.0] — 2026-12-18 — Fase 1: jogador e tiro (offline)

### Adicionado
- Jogador em primeira pessoa: andar 4 m/s, correr 6 m/s (estamina 15/s), agachado 2 m/s, mirando 2,5 m/s,
  deitado 0,8 m/s, pulo 0,9 m (20 de estamina), inércia de 0,12 s, vault até 1,2 m em 0,5 s, inclinar,
  dano de queda acima de 4 m, head bob desligável, FOV 80° ajustável.
- Armas P9 "Cangaço", FA-7 "Jagunço" e SR-90 "Gavião" em `dados/armas/*.tres`: recuo com padrão fixo e
  recuperação, dispersão por movimento/postura/mira, primeiro tiro mirado preciso, recarga normal e vazia,
  troca com tempo de saque, ferrolho na sniper, munição reserva infinita no treino.
- Balística: hitscan (P9 inteira; FA-7 até 60 m) e projétil simulado com gravidade (SR-90 e FA-7 após 60 m).
- Dano por zona (cabeça 4×, tronco 1×, braço 0,8×, perna 0,7×) e queda de dano por distância.
- Campo de Treino em blockout: estande com alvos a 10/25/50/100/150 m (fixos e móveis), pista de movimento,
  túneis, rampas, torre de 6 m e coberturas.
- Bonecos-alvo com hitboxes, vida, número de dano flutuante, queda e retorno após 3 s.
- HUD: mira dinâmica, hitmarker (normal/cabeça/abate), luneta, vida, estamina, munição, arma, postura, recarga, FPS.
- Controles de toque multitoque, teclado/mouse e controle Bluetooth.
- Menu principal e menu de pausa com sensibilidade (normal/mira/luneta), FOV, giroscópio, head bob, FPS, vibração.
- Sons provisórios sintetizados por código (tiros, hitmarker, recarga, ferrolho, passos).
- Autoload `Audio` (pool de players de som).
- Teste automático de jogabilidade (28 verificações).

### Corrigido
- Trocar de arma logo após o tiro da sniper fazia a nova arma esperar o ferrolho.

 — 2026-12-18 — Fase 0: ambiente e "Olá, Samsung"

### Adicionado
- Estrutura de pastas completa (Parte 4 do prompt mestre).
- Projeto Godot 4.8 com renderizador Mobile (Vulkan), orientação paisagem e tela cheia.
- 5 autoloads: `Config`, `Eventos`, `Rede`, `GameState`, `Dados` (esqueleto funcional).
- Cena de boot: cubo girando, texto "Operação Sertão v0.0.1", contador de FPS, modelo do aparelho e renderizador.
- Preset de exportação Android (arm64, pacote `com.seekengenharia.operacaosertao`).
- Ferramentas de dois cliques: `1_instalar_ambiente.bat`, `2_abrir_godot.bat`,
  `3_exportar_e_instalar.bat`, `ver_log_celular.bat`, `rodar_testes.bat`, `criar_versao.bat`.
- Teste de fumaça automático (`projeto/testes/teste_fumaca.gd`).
