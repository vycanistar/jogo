# FASE 1 — Jogador e tiro (offline) — como testar

Versão: **v0.1.0**. Tudo roda **sem internet**, no "Campo de Treino".

## Instalar no Samsung
- **Pelo PC:** `C:\JogoTiro\ferramentas\3_exportar_e_instalar.bat` (antes, `git pull` para baixar a versão nova).
- **Direto no celular:** abra o APK `OperacaoSertao_v0.1.0_debug.apk` enviado na conversa e toque em Instalar.
  Ele atualiza a v0.0.1 sem precisar desinstalar.

## Controles na tela (celular deitado)
| Onde | O quê |
|---|---|
| Metade **esquerda** (toque em qualquer lugar) | Joystick flutuante. Empurre **até a borda, para frente** = correr |
| Metade **direita** (arrastar) | Girar a câmera / mirar |
| ATIRAR (direita, grande) e ATIRAR (esquerda) | Atira enquanto segura |
| MIRAR | Liga/desliga a mira (ADS). Na SR-90 abre a luneta 4× |
| RECARR. / ARMA | Recarregar / trocar arma (P9 → FA-7 → SR-90) |
| PULAR | Pula. Na frente de obstáculo até 1,2 m: **escala (vault)**. Agachado/deitado: levanta |
| AGACHAR / DEITAR | Liga/desliga a postura |
| CORRER | Trava a corrida (desliga ao soltar o joystick) |
| `<` `>` (em cima) | Inclinar para a esquerda/direita (segure) |
| `II` | Pausa e configurações (sensibilidade, FOV, giroscópio, head bob, FPS, vibração) |

No PC (pela Godot): WASD, Shift correr, Espaço pular, C agachar, Z deitar, mouse esq./dir. atirar/mirar,
R recarregar, 1/2/3 ou roda do mouse trocar arma, Q/E inclinar, Esc pausa. Controle Bluetooth também funciona.

## Roteiro de teste (critério de aceite)
1. Menu → **CAMPO DE TREINO**.
2. **Andar, correr, agachar, deitar, pular**: a barra amarela (estamina) cai ao correr/pular e volta parada.
3. **Pista de movimento** (vire à esquerda): suba as caixas de 0,5 / 0,9 / 1,2 m com PULAR (a de 1,6 m não deixa);
   atravesse o túnel AGACHADO (1,4 m) e o túnel DEITADO (0,9 m).
4. Suba as **rampas até a torre de 6 m** e pule: deve perder ~20 de vida (aparece "Dano de queda!").
5. **Estande de tiro** (à frente): alvos a 10, 25, 50, 100 e 150 m, alguns andando.
   - **FA-7** no tronco a 10 m: aparece **33**; na cabeça: **132** (amarelo) e o alvo cai.
   - Segure ATIRAR: a mira sobe (recuo). Puxe o dedo para baixo para compensar.
   - **P9**: semiautomática (um toque = um tiro). 26 no tronco.
   - **SR-90**: MIRAR abre a luneta; a bala demora a chegar e cai um pouco a 100–150 m
     (use os risquinhos abaixo do centro). Um tiro no tronco derruba (115).
   - Acima de 50 m o FA-7 tira 25 em vez de 33 (queda de dano).
6. Atire até zerar o pente: recarrega sozinho. Com pente vazio a recarga é mais lenta.
7. **Desempenho**: jogue **15 minutos** e anote: FPS (canto superior esquerdo), se esquentou, e quanto de bateria gastou.

## O que me mandar
- FPS médio (ex.: "fica entre 55 e 60") e o modelo do Samsung.
- Sensação dos controles: sensibilidade, tamanho/posição dos botões, se algo é difícil de apertar.
- Se der erro ou fechar: `ferramentas\ver_log_celular.bat` → mande `build\log_celular.txt`.

## O que ainda NÃO tem (vem nas próximas fases)
Inimigos e multiplayer (Fase 2) · outras armas, acessórios, granadas, colete, penetração (Fase 4) ·
bots (Fase 5) · editor de HUD, sons e gráficos realistas, animações (Fase 8) · tiro automático e
assistência de mira (dependem de inimigos; entram com os bots/multiplayer).
