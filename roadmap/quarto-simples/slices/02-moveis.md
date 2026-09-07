# 02 — Cama e móveis

**Status:** needs-human (construído; falta o playtest no Studio)
**Categoria:** enhancement

## Objetivo

A cama é o único ponto claro do quarto e o contraste com todo o resto escuro —
é ela que faz a cena parecer habitada em vez de um cenário vazio.

## Escopo

| Móvel | Onde fica |
| --- | --- |
| Cama (estrado escuro + colchão claro) | encostada no vidro do fundo |
| 2 travesseiros, cada um com rotação levemente diferente | ponta esquerda da cama |
| Edredom amassado: 6 faixas de largura, altura e rotação sorteadas | em cima do colchão |
| Ponta do edredom caindo, inclinada -8° | no pé da cama |
| Mesa de cabeceira + copo de vidro + celular | ao lado da cama, junto da parede esquerda |
| Tapete escuro | centro do quarto |

O amassado do edredom e dos travesseiros vem do `Random.new(CONFIG.seed)` — o
mesmo seed sempre gera a mesma cama, e trocar o seed reamassa tudo.

## Onde está

`src/Studio/ConstruirQuarto.lua` — blocos "Cama" e seguintes.

## Como testar

1. Play e olhar a cama contra a janela: o tecido claro tem que se destacar do
   quarto escuro.
2. Conferir que nada atravessa parede, vidro ou outro móvel.
3. Trocar o `seed` e reconstruir: o edredom deve amassar diferente.

## Notas

- Sem guarda-roupa, estante ou TV de propósito: a foto de referência é um quarto
  minimalista, e móvel demais tira o foco da janela.
- A versão cheia de móveis continua em `src/Studio/alternativas/QuartoAconchegante.lua`.
