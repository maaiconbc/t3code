# T3 Code Dev

Fork pessoal do [T3 Code](https://github.com/pingdotgg/t3code), instalado como o app **T3 Code Dev**, ao lado do T3 Code (Nightly).

## O que este fork muda

1. **Limites de todas as contas no cartão de detalhes da conversa.** Item novo "Limites de uso de todas as contas": mostra as janelas (5 horas, semanal) de cada provedor ativo ao mesmo tempo, como Codex Pessoal, Codex Business, Claude e Antigravity.
2. **Limites na barra de título.** Item novo "Limites de uso na barra de título": ícone do provedor e quanto resta da janela de 5 horas de cada conta, ao lado dos botões de painel. Contas com o mesmo ícone (duas do Codex) mostram as iniciais. Passar o mouse mostra todas as janelas, incluindo as semanais. Clicar abre a página de uso.
3. **Limites do Antigravity.** O Antigravity 1.5.25 guarda o login do Google no Chaves do macOS, não no arquivo que o T3 procurava, e o T3 mostrava "Sign in with Google to see Antigravity limits". O fork lê os limites pelo Chaves quando o arquivo não existe. Limite: com duas contas do Antigravity, as duas mostram os limites da mesma conta.

Os itens 1 e 2 vêm desligados. Para ligar ou desligar, clique com o botão direito no cartão de detalhes da conversa, ou use Configurações, na seção dos detalhes da conversa.

Código: `apps/web/src/components/chat/ThreadDetailsUsage.tsx`, `threadDetailsItems.ts`, `ChatView.tsx`, `apps/server/src/provider/antigravityUsageLimits.ts`.

## O app T3 Code Dev

|                                         | T3 Code Dev                     | T3 Code (Nightly)                     |
| --------------------------------------- | ------------------------------- | ------------------------------------- |
| App                                     | `/Applications/T3 Code Dev.app` | `/Applications/T3 Code (Nightly).app` |
| Identidade no macOS                     | `com.t3tools.t3code.forkdev`    | `com.t3tools.t3code`                  |
| Dados (contas, preferências, conversas) | `~/.t3/dev`                     | `~/.t3/userdata`                      |
| Atualização automática                  | desligada                       | ligada                                |

Os dois apps podem ficar abertos ao mesmo tempo, sem mexer nos dados um do outro.

Os ajustes que transformam o código no app "T3 Code Dev" (nome, identidade, pasta de dados, atualização desligada e ícone Titânio do macOS) ficam em `fork/t3code-dev-build.patch`. Eles entram só na hora do build e não ficam no código.

## Como atualizar

Peça **"atualiza o T3 Code Dev"** numa conversa do projeto t3code-dev, ou rode no Terminal:

```sh
~/Documents/t3code-dev/fork/update.sh
```

O script:

1. Traz as novidades do T3 oficial (`git rebase upstream/main`), mantendo os commits do fork por cima. Se der conflito, ele para sem mudar nada.
2. Se não há nada novo e o app já está nessa versão, ele avisa e para.
3. Instala as dependências e roda as verificações do projeto.
4. Envia a `main` para o GitHub (`--force-with-lease`).
5. Aplica `fork/t3code-dev-build.patch`, gera o app e desfaz os ajustes.
6. Em segundo plano, fecha o T3 Code Dev, troca o app em Aplicativos, assina com o certificado local e abre de novo. Isso funciona mesmo se o pedido veio de dentro do T3 Code Dev. Registro: `~/Library/Logs/t3code-dev-update.log`.

Depois de cada atualização, o macOS pede **uma vez** a senha para a chave "t3code Safe Storage". Clique em **Permitir Sempre**. Isso acontece porque o app não tem assinatura de desenvolvedor da Apple, e o macOS identifica a versão pela "impressão digital" do arquivo, que muda a cada build. O certificado local "T3 Code Dev Local" não evita esse pedido; só uma conta paga de desenvolvedor da Apple evitaria.

## Usar em outros computadores

Este Mac é o servidor. O PC com Windows e o Mac mini não instalam nada: abrem o T3 Code Dev deste Mac no navegador e recebem a interface do fork, já atualizada.

1. Neste Mac, no T3 Code Dev, abra **Settings → Sharing & access** e ligue **Network access** (o app reinicia).
2. Para acessar de outra rede, instale o Tailscale nos dois computadores, com a mesma conta, e ligue também **Tailscale HTTPS**.
3. Em **Sharing & access**, crie um link de pareamento. Cada link serve uma vez: gere um para cada computador.
4. No outro computador, abra o link no navegador. Não use `app.t3.codes` nem o T3 Code oficial, porque eles mostram a interface oficial, sem as mudanças do fork.
5. Ligue os itens do fork nesse navegador (botão direito no cartão de detalhes da conversa, ou Configurações). Essas opções e a ordem dos ícones ficam guardadas em cada navegador, então começam desligadas. Os limites na barra de título somem se a janela for estreita.

Depois de cada atualização deste Mac, recarregue a aba nos outros computadores. O T3 Code Dev precisa ficar aberto aqui e o Mac não pode dormir. Os agentes rodam neste Mac, nos arquivos dele.

## Requisitos da máquina

- `vp` (Vite+) em `~/.local/share/vite-plus/bin`, e Rust (`rustup`) em `~/.cargo/bin`. O script coloca os dois no PATH.
- Remotos do Git: `origin` (este fork) e `upstream` (`pingdotgg/t3code`).
- Para os limites do Antigravity: o runtime gerenciado em `~/.t3/dev/tools/antigravity-acp` e o login do Google feito no app.

## Duas contas do Codex

Cada conta é uma instância do Codex nas configurações do T3, com a pasta compartilhada `~/.codex` e uma pasta própria só com o login (`auth.json`): `~/.codex_personal` e `~/.codex_business`. Essas pastas devem conter apenas `auth.json` e links; o T3 recusa pastas com outros arquivos. Guia oficial: [Use multiple accounts](https://github.com/pingdotgg/t3code/blob/main/docs/user/providers-codex.md#use-multiple-accounts).

## Regras

- Nunca enviar dados pessoais ao repositório: chaves, tokens, `auth.json`, IDs de conta, e-mails ou caminhos da máquina (veja o `AGENTS.md`).
- Nada de PR para o T3 oficial a partir deste fork sem pedido explícito.
