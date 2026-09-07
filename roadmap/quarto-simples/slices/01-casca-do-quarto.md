# 01 — Casca do quarto e janela de canto

**Status:** needs-human (construído; falta o playtest no Studio)
**Categoria:** enhancement

## Objetivo

Um quarto escuro e fechado, no alto de um prédio, onde a janela de canto do chão
ao teto é o elemento principal — como na foto de referência.

## Escopo

- Quarto de 44 x 34 x 15 studs, posicionado a **320 studs de altura**.
- Piso, teto e duas paredes fechadas (frente e esquerda), em tons quase pretos.
  Piso com `Reflectance = 0.08` pra pegar o brilho da cidade.
- **Janela de canto**: vidro do chão ao teto nas paredes do fundo (+Z) e da
  direita (+X), se encontrando num pilar escuro no canto.
- Caixilharia preta: base, topo, travessa horizontal a 11.8 studs e dois
  montantes verticais por janela; viga de teto correndo junto das duas janelas.
- Vidro com `CanCollide = true` — são 320 studs de queda lá fora.
- `PointLight` azulada perto da janela simulando a luz da cidade entrando.
  **Fica fora da pasta `Luzes`** de propósito: o interruptor não apaga ela.
- `SpawnLocation` invisível dentro do quarto.

## Onde está

`src/Studio/ConstruirQuarto.lua` — blocos "Casca" e "Janela de canto".

## Como testar

1. Colar o script na barra de comando do Studio.
2. Play: nascer dentro do quarto, no escuro, com a cidade visível pelas janelas.
3. Andar contra cada vidro — não deve dar pra atravessar nem cair.
4. Olhar pro canto: os dois vidros devem se encontrar sem fresta.

## Notas

- A geometria foi conferida no papel (paredes fecham nos cantos, nada de móvel
  invade parede nas medidas padrão), mas **não foi rodada dentro do Studio** —
  o Studio MCP não está conectado nesta sessão.
- Mudar `largura`/`profundidade` pra muito menos aperta a cama e a mesa.
