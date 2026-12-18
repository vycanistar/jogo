# Changelog — Operação Sertão

Formato: [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/). Versões: `MAIOR.MENOR.CORREÇÃO`.

## [0.0.1] — 2026-12-18 — Fase 0: ambiente e "Olá, Samsung"

### Adicionado
- Estrutura de pastas completa (Parte 4 do prompt mestre).
- Projeto Godot 4.8 com renderizador Mobile (Vulkan), orientação paisagem e tela cheia.
- 5 autoloads: `Config`, `Eventos`, `Rede`, `GameState`, `Dados` (esqueleto funcional).
- Cena de boot: cubo girando, texto "Operação Sertão v0.0.1", contador de FPS, modelo do aparelho e renderizador.
- Preset de exportação Android (arm64, pacote `com.seekengenharia.operacaosertao`).
- Ferramentas de dois cliques: `1_instalar_ambiente.bat`, `2_abrir_godot.bat`,
  `3_exportar_e_instalar.bat`, `ver_log_celular.bat`, `rodar_testes.bat`, `criar_versao.bat`.
- Teste de fumaça automático (`projeto/testes/teste_fumaca.gd`).
