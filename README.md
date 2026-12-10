# Pife das Combinações Químicas

Versão digital do jogo de cartas educativo **Pife das Combinações Químicas**, do IFMaker Educador do IFMS Campus Coxim. Você joga contra o computador: vence quem formar primeiro **3 trincas**, cada uma com 3 cartas da mesma reação química e de categorias diferentes.

Feito com **Godot 4.7** (GDScript).

## Como abrir

1. Instale o Godot 4.7 (pela Steam ou em godotengine.org).
2. No Godot, clique em **Importar** e escolha o arquivo `project.godot` desta pasta.
3. Aperte **F5** para jogar.

## Estrutura

| Pasta/arquivo | O que tem |
|---|---|
| `scripts/Baralho.gd` | as 104 cartas: 24 reações × 4 categorias, 2 coringas, 3 Simples Troca e 3 Dupla Troca |
| `scripts/Regras.gd` | validação de trincas e da batida |
| `scripts/GameManager.gd` | turnos, compra, descarte, trocas, batida e fim de jogo |
| `scripts/IA.gd` | decisões do computador |
| `scripts/Carta.gd` | visual da carta, clique, arrastar e soltar |
| `scripts/SeletorDescarte.gd` | janela para escolher cartas do descarte (trocas) |
| `scripts/ZoomCarta.gd` | carta ampliada ao passar o mouse |
| `scripts/Menu.gd`, `PainelRegras.gd`, `TelaFim.gd` | menu inicial, regras e tela de fim de jogo |
| `scenes/` | `Menu.tscn` (tela inicial), `Main.tscn` (mesa) e `Card.tscn` (carta) |
| `tests/` | testes automáticos |
| `docs/PUBLICAR_ITCH.md` | passo a passo para publicar no itch.io |

## Regras da versão digital (resumo)

- Cada jogador começa com 9 cartas.
- **Turno:** comprar do monte ou do descarte, **ou** usar uma carta de troca no lugar da compra. Depois, descartar uma carta.
- **Simples Troca:** pega 1 carta de qualquer posição do descarte, e o turno acaba.
- **Dupla Troca:** pega 2 cartas de qualquer posição do descarte e depois descarta 1.
- Cada troca funciona uma vez só. Usada ou descartada, ela perde a habilidade.
- Uma carta pega do descarte não pode ser descartada no mesmo turno.
- **Batida:** pode ser declarada a qualquer momento do turno. Uma Batida falsa faz o jogador perder o próximo turno.

## Testes

Para rodar os testes pelo terminal, na pasta do projeto, com o executável do Godot:

```
godot --headless --path . -s res://tests/teste_regras.gd
godot --headless --path . -s res://tests/teste_trocas.gd
godot --headless --path . -s res://tests/teste_batida.gd
godot --headless --path . -s res://tests/teste_ia.gd
godot --headless --path . -s res://tests/teste_interface.gd
```

Na Steam, o executável fica em `C:\Program Files (x86)\Steam\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe`.

## Exportar

As configurações já estão em `export_presets.cfg`, com dois perfis, **Windows** e **Web**. A pasta `tests/` fica de fora do jogo exportado.

- **Pelo editor:** Projeto → Exportar → escolha o perfil → **Exportar Projeto**.
- **Pelo terminal:**

```
godot --headless --path . --export-release "Windows" ../build/windows/PifeQuimico.exe
godot --headless --path . --export-release "Web" ../build/web/index.html
```

Os arquivos são gerados em `../build/`, fora do repositório. Para exportar é preciso ter os *export templates* do Godot 4.7.2: Editor → Gerenciar Modelos de Exportação.
