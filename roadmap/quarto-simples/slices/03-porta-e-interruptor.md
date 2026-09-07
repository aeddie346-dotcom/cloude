# 03 — Porta e interruptor

**Status:** needs-human (construído; falta o playtest no Studio)
**Categoria:** enhancement

## Objetivo

Duas coisas que respondem ao jogador, pra o quarto não ser só cenário parado.

## Escopo

- **Porta** na parede da frente, com batente escuro e maçaneta. `ProximityPrompt`
  com **E** pra abrir/fechar, animada com `TweenService` (0.55s).
  As duas posições (aberta/fechada) são calculadas no construtor e guardadas como
  atributos `CFrameFechado` / `CFrameAberto` na peça — o script de interação só lê.
- **Hall** de 14 x 13 studs atrás da porta, com plafon fraco sempre aceso.
  Sem ele a porta abriria pro vazio a 320 studs de altura.
- **Interruptor** ao lado da porta, `ProximityPrompt` com **E**, controlando as
  duas sancas de luz do teto (pasta `Luzes` do model).
- A luz **começa apagada** (`luzAcesaAoIniciar = false`), como na referência.
  As sancas já são construídas com material apagado pra não parecerem acesas
  dentro do editor.

## Onde está

- Construção: `src/Studio/ConstruirQuarto.lua`, blocos "Porta, hall e interruptor"
  e "Iluminação".
- Comportamento: `src/ServerScriptService/InteracoesQuarto.server.lua`.

## Como testar

1. Colar o `InteracoesQuarto` em **ServerScriptService** e dar Play.
2. Chegar perto da porta → aparece "Abrir / Fechar" → **E** abre e fecha, sem
   travar se apertar várias vezes seguidas.
3. Atravessar a porta e chegar ao hall sem cair.
4. Chegar perto do interruptor → **E** acende a sanca do teto; **E** de novo apaga.
5. Com a luz apagada, a claridade azul da janela deve continuar — ela não é
   controlada pelo interruptor.

## Notas

- O script tolera peça faltando: se a porta ou o interruptor não existirem
  (porque você desligou na CONFIG), ele avisa no Output e segue com o resto.
