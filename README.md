# Operação Sertão (nome de trabalho)

Tiro tático multiplayer em primeira pessoa para Android — Godot 4.8 + GDScript.
Versão atual: **v0.1.0 — Fase 1 (jogador e tiro offline)**. Guia de teste: [docs/FASE1_TESTE.md](docs/FASE1_TESTE.md)

## Começo rápido (Windows)
1. Clonar/extrair este repositório em `C:\JogoTiro` → ver [docs/FASE0_INSTALACAO.md](docs/FASE0_INSTALACAO.md)
2. `ferramentas\1_instalar_ambiente.bat` — baixa Godot, JDK 17 e Android SDK (uma vez)
3. `ferramentas\3_exportar_e_instalar.bat` — gera o APK e instala no Samsung
4. `ferramentas\2_abrir_godot.bat` — abre o editor

## Pastas
| Pasta | Conteúdo |
|---|---|
| `docs/` | Prompt mestre (a "bíblia"), guias, decisões, changelog |
| `projeto/` | Projeto Godot ativo |
| `ferramentas/` | `.bat` de dois cliques |
| `servidor/` | Build/deploy do servidor dedicado (Fase 3+) |
| `versoes/` | Cópias locais de cada versão (não sobem ao GitHub) |
| `ambiente/` | Godot/JDK/SDK baixados (não sobe ao GitHub) |
| `build/` | APKs gerados e logs (não sobe ao GitHub) |

Documento mestre do jogo: [docs/PROMPT_JOGO_TIRO_MULTIPLAYER.md](docs/PROMPT_JOGO_TIRO_MULTIPLAYER.md)
