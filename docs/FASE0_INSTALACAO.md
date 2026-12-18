# FASE 0 — Guia de instalação e "Olá, Samsung"

Tempo estimado: **40–90 min** (a maior parte é download, ~2 GB).
Espaço em disco: **~4 GB** livres no `C:`.

---

## Passo 1 — Trazer o projeto para `C:\JogoTiro`

O projeto está no GitHub privado **vycanistar/jogo**, branch **`claude/festive-tesla-usaon5`**.

### Opção A (recomendada) — com Git
1. Instale o Git for Windows: <https://git-scm.com/download/win> (tudo padrão, "Next" até o fim).
2. Abra o **Prompt de Comando** (tecla Windows → digite `cmd` → Enter) e cole:
   ```
   git clone -b claude/festive-tesla-usaon5 https://github.com/vycanistar/jogo.git C:\JogoTiro
   ```
   Na primeira vez vai abrir uma janela de login do GitHub — entre com sua conta.
3. Para pegar atualizações das próximas fases:
   ```
   cd /d C:\JogoTiro && git pull
   ```

### Opção B — sem Git (ZIP)
1. No navegador, abra o repositório `vycanistar/jogo`, troque o branch para
   `claude/festive-tesla-usaon5`, clique em **Code → Download ZIP**.
2. Extraia e **renomeie a pasta extraída para `C:\JogoTiro`** (a pasta que contém `ferramentas`, `projeto`, `docs`).

> Se você já tinha criado `C:\JogoTiro` vazia, apague-a antes da Opção A (o `git clone` exige pasta vazia ou inexistente).

---

## Passo 2 — Instalar as ferramentas (dois cliques)

Dê dois cliques em:
```
C:\JogoTiro\ferramentas\1_instalar_ambiente.bat
```
Ele baixa e configura sozinho, **tudo dentro de `C:\JogoTiro\ambiente\`** (nada é instalado no Windows):

| Item | Versão | Para quê |
|---|---|---|
| Godot | 4.8-stable (Windows 64 bits) | Motor do jogo |
| Export templates | 4.8.stable (só Android) | Gerar o APK |
| Java JDK | 17 (Eclipse Temurin) | Exigido pelo Android |
| Android SDK | platform-tools, build-tools 36.1.0, android-36 | adb e assinatura do APK |
| Keystore de debug | `ambiente\debug.keystore` | Assinar o APK de teste |

Se o Windows mostrar "O Windows protegeu o computador" → **Mais informações → Executar assim mesmo**.
No fim deve aparecer: `=== Ambiente pronto! ===`.
Se falhar, rode de novo (ele continua de onde parou). Se falhar outra vez, copie o texto da janela e me mande.

> **Configuração da Godot (Editor Settings → Export → Android):** não precisa fazer à mão.
> Os `.bat` informam à Godot onde estão o Java (`JAVA_HOME`), o SDK (`ANDROID_HOME`) e a keystore.
> Por isso, **abra a Godot sempre pelo `2_abrir_godot.bat`**.

---

## Passo 3 — Preparar o Samsung (só uma vez)

1. **Configurações → Sobre o telefone → Informações do software**.
2. Toque **7 vezes** em **Número de compilação** → digite o PIN → aparece "Modo do desenvolvedor ativado".
3. Volte em **Configurações → Opções do desenvolvedor** (fica no final da lista) e ligue **Depuração USB**.
4. Ligue o celular no PC com um **cabo USB de dados** (alguns cabos só carregam!).
5. No celular aparece "Permitir depuração USB?" → marque **Sempre permitir deste computador** → **Permitir**.

Se a janela não aparecer, puxe a barra de notificações, toque na notificação USB e escolha **Transferir arquivos**.

---

## Passo 4 — Exportar e instalar (dois cliques)

```
C:\JogoTiro\ferramentas\3_exportar_e_instalar.bat
```
Ele faz: [1/4] importa o projeto → [2/4] gera `C:\JogoTiro\build\OperacaoSertao_debug.apk`
→ [3/4] encontra o celular → [4/4] instala e abre o jogo.
A primeira vez demora mais (~1–3 min).

---

## O que você deve ver (critério de aceite da Fase 0)

No Samsung, em paisagem e tela cheia:
- Céu azul degradê com horizonte cor de terra;
- Um **cubo vermelho-terra girando** no centro, com sombra/iluminação;
- No topo: **"Operação Sertão v0.0.1"**;
- Embaixo: **"60 FPS | SM-XXXX | mobile"** (o modelo do seu Samsung e o renderizador).

✅ Se apareceu isso, a Fase 0 está aceita. Me mande uma foto/print e o FPS que apareceu.

---

## Outras ferramentas

| Arquivo | Faz o quê |
|---|---|
| `2_abrir_godot.bat` | Abre o editor da Godot no projeto (já configurado) |
| `ver_log_celular.bat` | Mostra e salva o log do jogo no celular em `build\log_celular.txt` |
| `rodar_testes.bat` | Testes automáticos no PC (sem celular) |
| `criar_versao.bat` | Copia projeto+docs para `versoes\v0.0.1\` |

## Se der errado — o que me mandar

| Sintoma | Mande |
|---|---|
| Erro no `1_instalar_ambiente.bat` | Texto da janela (selecione, Ctrl+C) |
| "O APK NAO FOI GERADO" | Texto da janela do `3_exportar_e_instalar.bat` |
| "Nenhum celular encontrado" | Print das Opções do desenvolvedor + qual cabo/porta |
| App abre e fecha / tela preta | Rode `ver_log_celular.bat`, abra o jogo, espere 10 s, feche a janela e mande `C:\JogoTiro\build\log_celular.txt` |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Desinstale "Operação Sertão" do celular e rode o .bat de novo |
