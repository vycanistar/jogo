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
