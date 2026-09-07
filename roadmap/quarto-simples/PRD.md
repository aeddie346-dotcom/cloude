# PRD — Quarto penthouse à noite

**Status:** ready-to-build (fatias 01–03 e 05 construídas)
**Data:** 2026-09-07 (revisado — a referência visual mudou o conceito)

## O que é

Um mapa de um quarto no Roblox, feito pra diversão pessoal do dono do projeto —
não é um jogo pra publicar e escalar. Não tem economia, DataStore, monetização
nem multiplayer competitivo.

## Referência visual

Foto passada pelo dono: quarto escuro no alto de um prédio, **janela de canto do
chão ao teto** com moldura preta, **skyline noturno** de uma cidade grande lá
fora (prédios com janelas acesas, um arranha-céu com o topo iluminado), **chuva
no vidro**, céu nublado, e a **cama com roupa de cama clara e amassada** encostada
na janela sendo a única coisa clara do ambiente.

O que define o clima, em ordem de importância:

1. O quarto é **escuro**. A luz vem de fora, não de dentro.
2. A janela de canto é o elemento principal — ela ocupa duas paredes inteiras.
3. A cidade precisa ter profundidade: prédios de alturas diferentes, sumindo na
   neblina, com um ou dois arranha-céus se destacando.
4. A cama é o contraste: tecido claro, amassado, humano.

## Pra quem

O próprio dev (e amigos que ele convidar pra entrar).

## O que precisa ter

1. Quarto fechado no alto (320 studs), com escala coerente pro personagem Roblox.
2. Janela de canto do chão ao teto em duas paredes, com montantes e travessa pretos.
3. Cidade noturna procedural lá fora, com janelas acesas e arranha-céus de destaque.
4. Clima: noite, neblina, bloom, nuvens carregadas, chuva.
5. Cama clara e amassada encostada na janela.
6. Duas coisas interativas, pra não ser só cenário: porta que abre e interruptor
   que acende a luz (começa apagada).
7. **Fácil de personalizar**: cores, tamanho, densidade da cidade e seed mudando
   só as tabelas `CONFIG` e `PALETA` no topo do arquivo.

## O que NÃO faz parte

- Salvar customização por jogador (DataStore) — todo mundo vê o mesmo quarto.
- Catálogo de móveis in-game, moeda, game passes, missões.
- Interior da cidade: os prédios são cenário, não dá pra entrar.

Se um dia virar um jogo de verdade ("cada jogador tem seu quarto e salva"),
isso é outro PRD — começaria por `roblox-datastore-persistence` e
`roblox-security-economy`.

## Como é entregue

O Studio MCP não está conectado nesta sessão, então o Luau vem como arquivo em
`src/` pra colar no Studio:

- `src/Studio/ConstruirQuarto.lua` — roda uma vez na barra de comando e monta quarto + cidade + clima.
- `src/ServerScriptService/InteracoesQuarto.server.lua` — Script que faz porta e interruptor funcionarem.
- `src/Studio/alternativas/QuartoAconchegante.lua` — a versão anterior, quarto claro de dia.
- `src/README.md` — passo a passo.

## Como saber se deu certo

Entrar no Play e: nascer no quarto escuro, ver a cidade acesa pelas duas janelas,
ver a chuva caindo e escorrendo no vidro, andar sem atravessar parede nem cair,
abrir a porta com E, acender a luz com E, e trocar o `seed` + reconstruir vendo
um skyline diferente.
