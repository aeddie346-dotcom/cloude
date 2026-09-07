# Roadmap — Quarto penthouse à noite (Roblox)

Índice das fatias. Legenda:

- `[ ]` não começou
- `[~]` construído, esperando você aprovar no Studio
- `[x]` construído, testado no Studio e aprovado (com a data)

O código Luau fica em `src/` só como cópia pra colar no Studio — a fonte da
verdade é o seu lugar no Roblox. Planejamento fica aqui.

## quarto-simples

PRD: [`roadmap/quarto-simples/PRD.md`](roadmap/quarto-simples/PRD.md)
Referência visual: quarto escuro no alto de um prédio, janela de canto, cidade
noturna com chuva.

- [~] [01 — Casca do quarto e janela de canto](roadmap/quarto-simples/slices/01-casca-do-quarto.md)
- [~] [02 — Cama e móveis](roadmap/quarto-simples/slices/02-moveis.md)
- [~] [03 — Porta e interruptor](roadmap/quarto-simples/slices/03-porta-e-interruptor.md)
- [~] [05 — Cidade noturna e clima](roadmap/quarto-simples/slices/05-cidade-e-clima.md)
- [ ] [04 — Personalização](roadmap/quarto-simples/slices/04-personalizacao.md) — é com você, mexendo na CONFIG/PALETA

Estão todas em `[~]` porque foram construídas mas **ainda não foram testadas
dentro do Studio** — o Studio MCP não está conectado nesta sessão, então o
playtest é com você. Assim que rodar e gostar, marcamos `[x]` com a data.

## Ideias pra depois

- [ ] TV ligada, com o brilho piscando e batendo no quarto escuro
- [ ] Som de chuva e trovão (`SoundService`, som mais alto perto da janela)
- [ ] Relâmpagos: clarão rápido no `Lighting` sincronizado com o trovão
- [ ] Terraço acessível, saindo pela porta em vez do hall
- [ ] Rádio/vitrola tocando música com um `ProximityPrompt`
