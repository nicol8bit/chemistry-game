# Como publicar no itch.io

Arquivos usados (gerados em `build/`, fora do repositório):

| Arquivo | Para quê |
|---|---|
| `PifeQuimico-web.zip` | versão para jogar no navegador (~12 MB) |
| `PifeQuimico-windows.zip` | versão para baixar e jogar no Windows (~40 MB) |
| `itch/capa-630x500.png` | imagem de capa da página |
| `itch/tela-*.png` | prints para a galeria da página |

Para gerar esses arquivos de novo, veja a seção "Exportar" do [README](../README.md).

## 1. Criar o projeto

1. Entre no itch.io e clique em **Dashboard** → **Create new project**.
2. Preencha:
   - **Title:** `Pife das Combinações Químicas`
   - **Project URL:** por exemplo `pife-quimico` (o link fica `seu-usuario.itch.io/pife-quimico`)
   - **Short description:** `Forme 3 trincas de reações químicas antes do Computador!`
   - **Classification:** `Games`
   - **Kind of project:** `HTML` (isso faz o jogo rodar na própria página)
   - **Release status:** `Released` (ou `In development`)
   - **Pricing:** `No payments`

## 2. Enviar os arquivos

Em **Uploads**:

1. **Upload files** → escolha `PifeQuimico-web.zip`.
   Marque **"This file will be played in the browser"**.
2. **Upload files** de novo → escolha `PifeQuimico-windows.zip`.
   Marque o ícone do **Windows** (fica disponível para download).

## 3. Opções do jogo no navegador (Embed options)

- **Viewport dimensions:** `1152` × `648`
- Marque **Fullscreen button** (botão de tela cheia)
- **Mobile friendly:** deixe **desmarcado** (o jogo foi feito para mouse)
- **SharedArrayBuffer support:** deixe **desmarcado** (o jogo foi exportado sem threads e não precisa)

## 4. Página do jogo

- **Cover image:** `itch/capa-630x500.png`
- **Screenshots:** os arquivos `itch/tela-*.png`
- **Genre:** `Card Game` · **Tags:** `educational`, `chemistry`, `card-game`, `godot`, `singleplayer`
- **Description** (sugestão para colar e ajustar):

> **Pife das Combinações Químicas** é a versão digital de um jogo de cartas educativo, uma adaptação do Pife com tema de Química.
>
> Forme **3 trincas** antes do Computador. Uma trinca são 3 cartas da **mesma reação química** de **categorias diferentes**: Reagente, Produto, Representação ou Fique Sabendo. São 24 reações de síntese, decomposição, simples troca e dupla troca.
>
> Use as cartas especiais: o **Coringa** e as cartas de **Simples Troca** e **Dupla Troca**, que pegam cartas de qualquer posição do descarte.
>
> **Como jogar:** compre do monte ou do descarte, arraste as cartas para organizar a mão, descarte clicando numa carta e clique em **Bater!** quando tiver as 3 trincas. Passe o mouse sobre uma carta para ver ela ampliada.
>
> Jogo físico original: IFMaker Educador, IFMS Campus Coxim (Edital nº 047/2023).
> Versão digital: *(nomes do grupo)*. Feito com Godot Engine.

## 5. Visibilidade e teste

1. Em **Visibility & access**, comece com **Draft** e clique em **Save**.
2. Clique em **View page** e jogue uma partida para testar.
3. Quando estiver tudo certo, mude para:
   - **Restricted**, com senha ou só com o link, se for só para o professor e a turma; ou
   - **Public**, para qualquer pessoa encontrar.
4. Clique em **Save**.

## Avisos para quem for jogar

- **Navegador:** funciona no Chrome, no Edge e no Firefox. O primeiro carregamento baixa uns 12 MB.
- **Windows:** na primeira vez pode aparecer **"O Windows protegeu o computador"**, porque o programa não tem assinatura digital. Clique em **Mais informações** → **Executar assim mesmo**.
