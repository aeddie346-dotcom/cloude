# 04 — Personalização

**Status:** needs-human (é com você)
**Categoria:** enhancement

## Objetivo

Deixar o quarto do seu jeito sem precisar mexer no código de construção — só nas
duas tabelas do topo do arquivo.

## O que dá pra mexer

**`CONFIG`**

| Campo | Efeito |
| --- | --- |
| `seed` | muda a cidade inteira e o amassado do edredom |
| `alturaDoAndar` | mais alto = vista mais de cima |
| `largura` / `profundidade` / `altura` | tamanho do quarto |
| `luzAcesaAoIniciar` | começar com a luz do teto acesa |
| `chuva` | liga/desliga chuva e gotas no vidro |
| `cama`, `mesaLateral`, `tapete`, `hall` | o que existe dentro |
| `cidade.predios` / `raioMax` / `alturaMax` / `marcos` | densidade e escala da cidade |
| `cidade.removerBaseplate` | apagar ou não o Baseplate padrão |
| `ajustarIluminacao` | deixar o seu `Lighting` em paz |

**`PALETA`** — todas as cores em `Color3.fromRGB(r, g, b)`: paredes, piso,
caixilho, roupa de cama, cor das janelas da cidade, antena.

## Como testar

Muda um valor, cola de novo na barra de comando, olha o resultado. Repete até
gostar. Cada reconstrução apaga a anterior, então não acumula lixo no Workspace.

## Notas

- Se você editar peças na mão dentro do Studio depois de construir, rodar o
  script de novo apaga essas edições. Faça o ajuste fino **por último**, ou
  traga a mudança pra CONFIG/PALETA pra ela sobreviver.
