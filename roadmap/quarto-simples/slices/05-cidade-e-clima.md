# 05 — Cidade noturna e clima

**Status:** needs-human (construído; falta o playtest no Studio)
**Categoria:** enhancement

## Objetivo

O que está do lado de fora da janela é metade da cena. Sem a cidade acesa e a
neblina, o quarto escuro é só um quarto escuro.

## Escopo

### Cidade procedural

- ~110 prédios espalhados num anel de raio 150 a 950 studs em volta do prédio
  do quarto, alturas de 70 a 300 studs — **abaixo** dos 320 do quarto, então a
  vista é de cima, como na foto.
- A distribuição usa `raio = min + (max-min) * sqrt(aleatório)`; sem a raiz
  quadrada os prédios amontoam perto do centro.
- **Janelas acesas**: faixas `Neon` finas com transparência sorteada, ~72% em
  luz quente e o resto em luz fria. São construídas **só na face virada pro
  quarto** — o resto não é visível e só custaria peça.
- **5 arranha-céus de destaque** no quadrante que as janelas olham (+X/+Z), de
  330 a 430 studs, com topo em 4 degraus que vão afinando e antena `Neon` acesa
  — o papel do Empire State na foto de referência.
- Todas as peças da cidade com `CanCollide = false` e `CastShadow = false`.
- Chão escuro de 2600 x 2600 studs, e o `Baseplate` cinza padrão é apagado
  (`removerBaseplate`, desligável).

### Clima

- `ClockTime = 0.4`, `Brightness = 0.6`, ambiente quase preto.
- `Atmosphere` com `Density = 0.42` e `Haze = 2.6` — é o que faz os prédios
  distantes sumirem no cinza.
- `BloomEffect` (threshold 1.05) pro estouro de luz das janelas e antenas.
- `ColorCorrectionEffect`: contraste alto, saturação baixa.
- `Clouds` no Terrain com `Cover = 0.86` — o céu carregado.
- **Chuva**: dois emissores fora das janelas com partículas esticadas por
  `Squash`, mais gotas escorrendo coladas em cada vidro.

Tudo isso mexe no `Lighting` do jogo inteiro e pode ser desligado com
`ajustarIluminacao = false`.

## Onde está

`src/Studio/ConstruirQuarto.lua` — blocos "Cidade noturna" e "Iluminação".

## Como testar

1. Play e olhar pelas duas janelas: prédios acesos, sumindo na neblina ao longe.
2. Achar pelo menos um arranha-céu com a antena acesa acima da linha do horizonte.
3. Ver a chuva caindo do lado de fora e as gotas escorrendo no vidro.
4. Trocar o `seed` e reconstruir: skyline completamente diferente.
5. Conferir o FPS. Se travar, baixar `cidade.predios`.

## Notas

- Estimativa de ~700 a 900 peças no total. Não foi medido dentro do Studio.
- A cidade é cenário: não dá pra entrar nos prédios nem pousar neles
  (`CanCollide = false` de propósito, pra aliviar a física).
