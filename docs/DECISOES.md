# Registro de decisões — Operação Sertão

Toda escolha que o prompt mestre deixou em aberto e que o Claude tomou sozinho fica aqui,
para o Evaldo poder revisar.

| # | Data | Decisão | Motivo | Pode mudar depois? |
|---|---|---|---|---|
| 1 | 2026-12-18 | Godot **4.8-stable** (mais recente estável) | Regra da Parte 3 | Sim, com cuidado (testar antes) |
| 2 | 2026-12-18 | Ferramentas (Godot, JDK, SDK) instaladas **dentro de `C:\JogoTiro\ambiente\`**, Godot em modo autocontido | Nada mexe no sistema; apagar a pasta desinstala tudo; os .bat sabem onde está cada coisa | Sim |
| 3 | 2026-12-18 | Nome do pacote Android: `com.seekengenharia.operacaosertao` | Usa o domínio da Seek Engenharia | **Só até publicar na Play Store** — depois fica fixo para sempre |
| 4 | 2026-12-18 | APK só para **arm64-v8a** | Todos os Samsung da faixa-alvo são 64 bits; APK menor | Sim |
| 5 | 2026-12-18 | Exportação **sem Gradle** (template pronto) | Mais simples e rápido; Gradle só se precisarmos de plugin Android | Sim |
| 6 | 2026-12-18 | Histórico pelo Git (GitHub `vycanistar/jogo`) + tag por versão; `versoes\` local gerada por `.bat` | Cópias completas no Git deixariam o repositório pesado | Sim |
| 7 | 2026-12-18 | Textos dos `.bat` sem acento | O `cmd` do Windows exibe acentos errado | — |
| 8 | 2026-12-18 | Sons da Fase 1 **sintetizados por código** (`SoundFactory`) | Não há banco CC0 acessível no ambiente de build; zero risco de licença. Trocar por CC0 na Fase 8 | Sim (Fase 8) |
| 9 | 2026-12-18 | Testes com executor próprio (cenas em `testes/`) em vez do addon GUT, por enquanto | Sem dependência externa; roda em `rodar_testes.bat`. GUT pode entrar depois sem mudar o jogo | Sim |
| 10 | 2026-12-18 | Queda de dano em **degrau** (100% até o alcance, depois −X%) | Literal da tabela da Parte 6 | Sim (pode virar rampa) |
| 11 | 2026-12-18 | Dano de queda: **10 de vida por metro acima de 4 m** (14 m = morte) | Parte 5 diz "proporcional" sem número | Sim |
| 12 | 2026-12-18 | SR-90 com luneta **4×** na Fase 1 | Mais fácil de usar no celular; 2×/8× vêm com os acessórios (Fase 4) | Sim |
| 13 | 2026-12-18 | Na Fase 1 as 3 armas ficam juntas no botão ARMA (P9 → FA-7 → SR-90) | Para testar tudo; loadout primária/secundária vem na Fase 4 | Sim |
| 14 | 2026-12-18 | Tiro automático e assistência de mira **adiados** | Só fazem sentido com inimigos (Fase 2/5) | — |
