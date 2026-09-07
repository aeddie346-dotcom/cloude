# Quarto — penthouse à noite (Roblox)

Um quarto escuro no alto de um prédio: janela de canto do chão ao teto, cidade
noturna acesa lá fora, chuva escorrendo no vidro, céu nublado e a cama sendo a
única coisa clara do ambiente.

Tudo é construído por script — você cola uma vez no Studio e o quarto **mais a
cidade inteira** aparecem prontos. Depois é só mexer na config pra deixar do seu jeito.

## Passo a passo

### 1. Construir

1. Abra seu lugar no **Roblox Studio**.
2. Menu **View → Command Bar** (a barra de comando aparece embaixo).
3. Abra `Studio/ConstruirQuarto.lua`, copie **tudo**, cole na barra de comando e aperte **Enter**.
4. Espera uns segundos — são centenas de peças (o quarto + ~110 prédios).
5. **Ctrl+S** pra salvar.

> ⚠️ O script apaga o **Baseplate** cinza padrão do lugar — ele estragaria a vista
> da cidade. Se quiser manter o seu, coloque `removerBaseplate = false` na CONFIG
> antes de colar.

Rodar de novo apaga o `Quarto` e a `Cidade` antigos e constrói tudo outra vez.

### 2. Ligar a porta e o interruptor

1. No **Explorer**, botão direito em **ServerScriptService → Insert Object → Script**.
2. Renomeie pra `InteracoesQuarto`.
3. Apague o conteúdo padrão e cole **tudo** de `ServerScriptService/InteracoesQuarto.server.lua`.
4. Aperte **Play**, chegue perto da porta ou do interruptor e aperte **E**.

Só precisa fazer isso uma vez — o script fica salvo no lugar.

## Personalizando

Está tudo no topo do `ConstruirQuarto.lua`:

**`CONFIG`** — o quarto e a cidade:

```lua
seed = 2026,            -- muda esse número = cidade completamente diferente
alturaDoAndar = 320,    -- mais alto = mais "penthouse", vista mais de cima

largura = 44,           -- tamanho do quarto
profundidade = 34,
altura = 15,

luzAcesaAoIniciar = false,  -- true = quarto começa iluminado
chuva = true,               -- false = tira a chuva

cidade = {
    predios = 110,      -- mais prédios = mais denso (e mais pesado)
    raioMax = 950,      -- até onde a cidade se espalha
    alturaMax = 300,
    marcos = 5,         -- arranha-céus grandes com antena acesa
},
```

**`PALETA`** — todas as cores, em `Color3.fromRGB(r, g, b)`:

```lua
janelaQuente = Color3.fromRGB(255, 216, 150),  -- luz das janelas da cidade
janelaFria   = Color3.fromRGB(186, 214, 255),
edredom      = Color3.fromRGB(198, 189, 176),
caixilho     = Color3.fromRGB(16, 16, 18),     -- moldura preta da janela
```

Mudou? Cola de novo na barra de comando e tudo é reconstruído.

## Como o quarto é montado

Visto de cima (X pra direita, Z pra cima):

```
        ╔════════ VIDRO (fundo) ════════╗
        ║  [cama encostada na janela]   ║
   par. ║ [mesa]                        ║ VIDRO
   esq. ║                               ║ (direita)
        ║          ( tapete )           ║
        ║              [spawn]          ║
        ╚═══[porta]═══[interruptor]═════╝
              │
           [hall]
```

- **Janela de canto**: dois vidros do chão ao teto se encontrando no canto,
  com montantes pretos e a travessa horizontal lá em cima, como na referência.
- **Cama** encostada no vidro do fundo, edredom amassado e travesseiros tortos.
- **Porta** na parede da frente: **E** pra abrir/fechar. Atrás dela tem um hall
  pequeno, senão ela abriria pro vazio a 320 studs de altura.
- **Interruptor** do lado da porta: **E** acende/apaga a sanca do teto.
  Começa **apagado** — a única luz é a da cidade.
- A luz azulada que entra pela janela **não** apaga com o interruptor (é a cidade).

## O clima noturno

O script mexe no `Lighting` do jogo (dá pra desligar com `ajustarIluminacao = false`):

| O quê | Pra quê |
| --- | --- |
| `ClockTime = 0.4`, `Brightness` baixo | madrugada |
| `Atmosphere` densa + `Haze` alto | a neblina que apaga os prédios distantes |
| `BloomEffect` | o brilho estourado das janelas e antenas |
| `ColorCorrectionEffect` | contraste alto, cor dessaturada |
| `Clouds` no Terrain | o céu carregado |

## Se algo der errado

| Problema | O que fazer |
| --- | --- |
| "Model 'Quarto' não encontrado" no Output | Rode o `ConstruirQuarto.lua` na barra de comando antes de dar Play. |
| A porta não abre com E | Confira se o script `InteracoesQuarto` está em **ServerScriptService**. |
| Nasci fora do quarto / caindo | Apague outros `SpawnLocation` do lugar — o Roblox escolhe qualquer um. |
| Está pesado / travando | Diminua `cidade.predios` (tente 60) e `cidade.raioMax`. |
| Escuro demais pra enxergar qualquer coisa | Aumente `Lighting.Brightness` ou ponha `luzAcesaAoIniciar = true`. |
| Não gostei da cidade | Troque o `seed` e reconstrua — sai um skyline diferente. |
| Quero a versão clarinha de antes | Use `Studio/alternativas/QuartoAconchegante.lua`, o quarto simples de dia. |

## Outros arquivos

- `Studio/alternativas/QuartoAconchegante.lua` — a primeira versão: quarto normal,
  iluminado, com escrivaninha, guarda-roupa, estante e TV. Mesmo esquema de uso.

## Próximos passos

Veja o `ROADMAP.md` na raiz. Ideias: TV ligada com brilho piscando no quarto,
som de chuva e trovão, relâmpagos iluminando o quarto, e um terraço.
