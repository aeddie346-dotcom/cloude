--[[
	ConstruirQuarto.lua
	--------------------------------------------------------------------------
	Monta um quarto completo dentro do Workspace do Roblox Studio.

	COMO USAR (jeito mais fácil):
	  1. Abra seu lugar no Roblox Studio.
	  2. View > Command Bar (Barra de Comando).
	  3. Copie TUDO deste arquivo, cole na barra de comando e aperte Enter.
	  4. O quarto aparece no Workspace dentro de um Model chamado "Quarto".
	  5. Salve o lugar (Ctrl+S). Pronto, o quarto fica salvo no place.

	Rodar de novo apaga o quarto antigo e constrói outro — então dá pra ficar
	mexendo na config aqui embaixo e reconstruindo até ficar do seu jeito.

	PERSONALIZAR: mexa só nas tabelas CONFIG e PALETA logo abaixo.
--]]

--==========================================================================
-- CONFIG — mexa aqui pra mudar o quarto
--==========================================================================

local CONFIG = {
	nomeDoModelo = "Quarto",

	-- Tamanho do quarto, em studs (1 personagem tem ~5 studs de altura)
	largura = 40, -- eixo X (esquerda <-> direita)
	profundidade = 30, -- eixo Z (frente <-> fundo)
	altura = 14, -- pé-direito
	espessura = 1, -- grossura das paredes/piso

	porta = { largura = 8, altura = 10 },
	janela = { largura = 14, altura = 7, base = 4 },

	-- true = constrói, false = não constrói
	moveis = {
		cama = true,
		escrivaninha = true,
		guardaRoupa = true,
		estante = true,
		tapete = true,
		tv = true,
		planta = true,
		abajur = true,
		rodape = true,
	},

	-- Ajusta a iluminação do jogo inteiro (clima de quarto à noite).
	-- Coloque false se não quiser que mexa no seu Lighting.
	ajustarIluminacao = true,
}

local PALETA = {
	parede = Color3.fromRGB(232, 226, 214),
	paredeDestaque = Color3.fromRGB(64, 82, 116), -- parede do fundo, cor diferente
	piso = Color3.fromRGB(126, 88, 58),
	teto = Color3.fromRGB(246, 244, 240),
	rodape = Color3.fromRGB(250, 250, 250),

	madeira = Color3.fromRGB(92, 62, 42),
	madeiraClara = Color3.fromRGB(172, 128, 88),
	metal = Color3.fromRGB(158, 163, 170),

	tecido = Color3.fromRGB(52, 88, 146),
	tecidoClaro = Color3.fromRGB(228, 228, 232),
	tapete = Color3.fromRGB(146, 62, 72),

	tela = Color3.fromRGB(20, 22, 28),
	planta = Color3.fromRGB(74, 134, 64),
	vaso = Color3.fromRGB(186, 106, 74),
	luz = Color3.fromRGB(255, 238, 206),
	vidro = Color3.fromRGB(198, 226, 236),
}

--==========================================================================
-- Daqui pra baixo é a construção. Só mexa se quiser mudar o layout.
--==========================================================================

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local L = CONFIG.largura
local P = CONFIG.profundidade
local A = CONFIG.altura
local E = CONFIG.espessura

-- Limites internos do quarto
local X_MIN, X_MAX = -L / 2, L / 2
local Z_MIN, Z_MAX = -P / 2, P / 2

local antigo = Workspace:FindFirstChild(CONFIG.nomeDoModelo)
if antigo then
	antigo:Destroy()
end

local quarto = Instance.new("Model")
quarto.Name = CONFIG.nomeDoModelo

local luzes = Instance.new("Folder")
luzes.Name = "Luzes"
luzes.Parent = quarto

--------------------------------------------------------------------------
-- Ajudantes
--------------------------------------------------------------------------

local function parte(nome, tamanho, posicao, cor, material, pai)
	local p = Instance.new("Part")
	p.Name = nome
	p.Size = tamanho
	p.Position = posicao
	p.Color = cor
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = pai or quarto
	return p
end

local function grupo(nome)
	local m = Instance.new("Model")
	m.Name = nome
	m.Parent = quarto
	return m
end

-- Constrói uma parede que pode ter um vão (porta ou janela) no meio.
--   eixo = "X" (parede corre no eixo X) ou "Z" (corre no eixo Z)
--   centro = Vector3 do centro da parede, na altura do chão (y = 0)
--   vao = { largura = n, base = n, altura = n } ou nil
local function parede(nome, comprimento, centro, eixo, cor, vao)
	local pai = grupo(nome)

	local function pedaco(sufixo, comp, alt, base, desloc)
		if comp <= 0 or alt <= 0 then
			return
		end
		local tamanho, posicao
		if eixo == "X" then
			tamanho = Vector3.new(comp, alt, E)
			posicao = centro + Vector3.new(desloc, base + alt / 2, 0)
		else
			tamanho = Vector3.new(E, alt, comp)
			posicao = centro + Vector3.new(0, base + alt / 2, desloc)
		end
		parte(nome .. sufixo, tamanho, posicao, cor, Enum.Material.Plaster, pai)
	end

	if not vao then
		pedaco("", comprimento, A, 0, 0)
		return pai
	end

	local lado = (comprimento - vao.largura) / 2
	local deslocLado = (vao.largura + lado) / 2
	pedaco("_Esquerda", lado, A, 0, -deslocLado)
	pedaco("_Direita", lado, A, 0, deslocLado)
	pedaco("_Embaixo", vao.largura, vao.base, 0, 0)
	pedaco("_EmCima", vao.largura, A - (vao.base + vao.altura), vao.base + vao.altura, 0)

	return pai
end

--------------------------------------------------------------------------
-- Casca do quarto: piso, teto e paredes
--------------------------------------------------------------------------

parte("Piso", Vector3.new(L, E, P), Vector3.new(0, -E / 2, 0), PALETA.piso, Enum.Material.WoodPlanks)
parte("Teto", Vector3.new(L, E, P), Vector3.new(0, A + E / 2, 0), PALETA.teto, Enum.Material.Plaster)

-- Fundo (+Z): parede de destaque, cor diferente
parede("ParedeFundo", L + E * 2, Vector3.new(0, 0, Z_MAX + E / 2), "X", PALETA.paredeDestaque, nil)

-- Frente (-Z): tem a porta
parede("ParedeFrente", L + E * 2, Vector3.new(0, 0, Z_MIN - E / 2), "X", PALETA.parede, {
	largura = CONFIG.porta.largura,
	base = 0,
	altura = CONFIG.porta.altura,
})

-- Direita (+X): tem a janela
parede("ParedeDireita", P, Vector3.new(X_MAX + E / 2, 0, 0), "Z", PALETA.parede, {
	largura = CONFIG.janela.largura,
	base = CONFIG.janela.base,
	altura = CONFIG.janela.altura,
})

-- Esquerda (-X): parede cheia
parede("ParedeEsquerda", P, Vector3.new(X_MIN - E / 2, 0, 0), "Z", PALETA.parede, nil)

if CONFIG.moveis.rodape then
	local pai = grupo("Rodape")
	local alturaRodape = 1
	parte("Rodape_Fundo", Vector3.new(L, alturaRodape, 0.3), Vector3.new(0, alturaRodape / 2, Z_MAX - 0.15), PALETA.rodape, Enum.Material.SmoothPlastic, pai)
	parte("Rodape_Esquerda", Vector3.new(0.3, alturaRodape, P), Vector3.new(X_MIN + 0.15, alturaRodape / 2, 0), PALETA.rodape, Enum.Material.SmoothPlastic, pai)
	parte("Rodape_Direita", Vector3.new(0.3, alturaRodape, P), Vector3.new(X_MAX - 0.15, alturaRodape / 2, 0), PALETA.rodape, Enum.Material.SmoothPlastic, pai)
end

--------------------------------------------------------------------------
-- Janela: vidro + moldura
--------------------------------------------------------------------------

do
	local pai = grupo("Janela")
	local j = CONFIG.janela
	local x = X_MAX + E / 2
	local yCentro = j.base + j.altura / 2

	local vidro = parte("Vidro", Vector3.new(0.2, j.altura, j.largura), Vector3.new(x, yCentro, 0), PALETA.vidro, Enum.Material.Glass, pai)
	vidro.Transparency = 0.6
	vidro.Reflectance = 0.15

	-- Moldura
	parte("Moldura_Cima", Vector3.new(0.6, 0.8, j.largura + 1.6), Vector3.new(x, j.base + j.altura + 0.4, 0), PALETA.tecidoClaro, Enum.Material.Wood, pai)
	parte("Moldura_Baixo", Vector3.new(0.9, 0.8, j.largura + 1.6), Vector3.new(x, j.base - 0.4, 0), PALETA.tecidoClaro, Enum.Material.Wood, pai)
	parte("Moldura_Esq", Vector3.new(0.6, j.altura, 0.8), Vector3.new(x, yCentro, -(j.largura / 2 + 0.4)), PALETA.tecidoClaro, Enum.Material.Wood, pai)
	parte("Moldura_Dir", Vector3.new(0.6, j.altura, 0.8), Vector3.new(x, yCentro, j.largura / 2 + 0.4), PALETA.tecidoClaro, Enum.Material.Wood, pai)
	parte("Moldura_Meio", Vector3.new(0.5, j.altura, 0.5), Vector3.new(x, yCentro, 0), PALETA.tecidoClaro, Enum.Material.Wood, pai)
end

--------------------------------------------------------------------------
-- Porta que abre e fecha (o script InteracoesQuarto cuida do movimento)
--------------------------------------------------------------------------

do
	local pai = grupo("Porta")
	local pt = CONFIG.porta
	local z = Z_MIN - E / 2

	-- Batente
	parte("Batente_Esq", Vector3.new(0.6, pt.altura + 0.6, 1.2), Vector3.new(-(pt.largura / 2 + 0.3), (pt.altura + 0.6) / 2, z), PALETA.madeiraClara, Enum.Material.Wood, pai)
	parte("Batente_Dir", Vector3.new(0.6, pt.altura + 0.6, 1.2), Vector3.new(pt.largura / 2 + 0.3, (pt.altura + 0.6) / 2, z), PALETA.madeiraClara, Enum.Material.Wood, pai)
	parte("Batente_Cima", Vector3.new(pt.largura + 1.2, 0.6, 1.2), Vector3.new(0, pt.altura + 0.3, z), PALETA.madeiraClara, Enum.Material.Wood, pai)

	local folha = parte("Folha", Vector3.new(pt.largura, pt.altura, 0.5), Vector3.new(0, pt.altura / 2, z), PALETA.madeira, Enum.Material.Wood, pai)
	folha.CanCollide = true

	local macaneta = parte("Macaneta", Vector3.new(0.4, 0.4, 0.9), Vector3.new(pt.largura / 2 - 1, pt.altura / 2 - 0.5, z), PALETA.metal, Enum.Material.Metal, pai)
	macaneta.Shape = Enum.PartType.Cylinder
	macaneta.CFrame = CFrame.new(macaneta.Position) * CFrame.Angles(0, math.rad(90), 0)

	-- Guarda as duas posições pro script de interação usar
	local dobradica = CFrame.new(-pt.largura / 2, pt.altura / 2, z)
	local fechado = dobradica * CFrame.new(pt.largura / 2, 0, 0)
	local aberto = dobradica * CFrame.Angles(0, math.rad(-90), 0) * CFrame.new(pt.largura / 2, 0, 0)

	folha.CFrame = fechado
	folha:SetAttribute("CFrameFechado", fechado)
	folha:SetAttribute("CFrameAberto", aberto)
	folha:SetAttribute("Aberta", false)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PromptPorta"
	prompt.ActionText = "Abrir / Fechar"
	prompt.ObjectText = "Porta"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = folha
end

--------------------------------------------------------------------------
-- Luz do teto + interruptor
--------------------------------------------------------------------------

do
	local pai = grupo("Iluminacao")

	parte("Haste", Vector3.new(0.3, 2, 0.3), Vector3.new(0, A - 1, 0), PALETA.metal, Enum.Material.Metal, pai)

	local lampada = parte("LampadaTeto", Vector3.new(4, 1.6, 4), Vector3.new(0, A - 2.6, 0), PALETA.luz, Enum.Material.Neon, luzes)
	lampada.Shape = Enum.PartType.Ball

	local pointLight = Instance.new("PointLight")
	pointLight.Name = "Luz"
	pointLight.Brightness = 2.5
	pointLight.Range = 42
	pointLight.Color = PALETA.luz
	pointLight.Parent = lampada

	-- Interruptor na parede da frente, à esquerda da porta
	-- (a TV fica na direita da mesma parede, por isso é deste lado)
	local z = Z_MIN + 0.15
	local x = -(CONFIG.porta.largura / 2 + 2.5)
	local base = parte("Interruptor", Vector3.new(1.8, 2.6, 0.4), Vector3.new(x, 6, z), PALETA.tecidoClaro, Enum.Material.SmoothPlastic, pai)
	parte("Interruptor_Botao", Vector3.new(1, 1.2, 0.5), Vector3.new(x, 6, z), PALETA.metal, Enum.Material.SmoothPlastic, pai)

	base:SetAttribute("Ligado", true)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PromptInterruptor"
	prompt.ActionText = "Acender / Apagar"
	prompt.ObjectText = "Interruptor"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.Parent = base
end

--------------------------------------------------------------------------
-- Móveis
--------------------------------------------------------------------------

if CONFIG.moveis.cama then
	local pai = grupo("Cama")
	-- Encostada na parede esquerda, no canto do fundo
	local cx, cz = X_MIN + 6.5, Z_MAX - 5.5

	parte("Estrutura", Vector3.new(11, 1.6, 7), Vector3.new(cx, 0.8, cz), PALETA.madeira, Enum.Material.Wood, pai)
	parte("Colchao", Vector3.new(10.4, 1.6, 6.6), Vector3.new(cx, 2.4, cz), PALETA.tecidoClaro, Enum.Material.Fabric, pai)
	parte("Cabeceira", Vector3.new(0.8, 6, 7), Vector3.new(X_MIN + 0.6, 3, cz), PALETA.madeira, Enum.Material.Wood, pai)
	parte("Travesseiro", Vector3.new(2.6, 1.2, 5), Vector3.new(X_MIN + 3.6, 3.8, cz), Color3.fromRGB(250, 250, 250), Enum.Material.Fabric, pai)
	parte("Coberta", Vector3.new(6.6, 0.6, 6.8), Vector3.new(cx + 2.2, 3.4, cz), PALETA.tecido, Enum.Material.Fabric, pai)

	-- Criado-mudo com abajur
	local mx, mz = X_MIN + 2.5, Z_MAX - 11
	parte("CriadoMudo", Vector3.new(4, 4, 4), Vector3.new(mx, 2, mz), PALETA.madeiraClara, Enum.Material.Wood, pai)
	parte("CriadoMudo_Gaveta", Vector3.new(0.3, 1.2, 3), Vector3.new(mx + 2.05, 2.6, mz), PALETA.metal, Enum.Material.Metal, pai)

	if CONFIG.moveis.abajur then
		parte("Abajur_Base", Vector3.new(0.6, 1.6, 0.6), Vector3.new(mx, 4.8, mz), PALETA.metal, Enum.Material.Metal, pai)
		local cupula = parte("Abajur", Vector3.new(2.4, 1.8, 2.4), Vector3.new(mx, 6.4, mz), PALETA.luz, Enum.Material.Neon, luzes)
		local luzAbajur = Instance.new("PointLight")
		luzAbajur.Name = "Luz"
		luzAbajur.Brightness = 1.4
		luzAbajur.Range = 18
		luzAbajur.Color = PALETA.luz
		luzAbajur.Parent = cupula
	end
end

if CONFIG.moveis.escrivaninha then
	local pai = grupo("Escrivaninha")
	-- Encostada na parede do fundo
	local cx, cz = -2, Z_MAX - 3
	local alturaMesa = 4

	parte("Tampo", Vector3.new(12, 0.5, 5), Vector3.new(cx, alturaMesa, cz), PALETA.madeiraClara, Enum.Material.Wood, pai)
	for i, dx in ipairs({ -5.5, 5.5 }) do
		for j, dz in ipairs({ -2, 2 }) do
			parte(
				string.format("Pe_%d_%d", i, j),
				Vector3.new(0.5, alturaMesa, 0.5),
				Vector3.new(cx + dx, alturaMesa / 2, cz + dz),
				PALETA.metal,
				Enum.Material.Metal,
				pai
			)
		end
	end

	-- Computador
	parte("Monitor_Pe", Vector3.new(1.6, 1.2, 1.6), Vector3.new(cx, alturaMesa + 0.85, cz + 1), PALETA.tela, Enum.Material.SmoothPlastic, pai)
	local tela = parte("Monitor", Vector3.new(6, 3.6, 0.3), Vector3.new(cx, alturaMesa + 3.4, cz + 1), PALETA.tela, Enum.Material.SmoothPlastic, pai)
	local brilho = parte("Monitor_Tela", Vector3.new(5.6, 3.2, 0.1), Vector3.new(cx, alturaMesa + 3.4, cz + 0.8), Color3.fromRGB(90, 160, 230), Enum.Material.Neon, pai)
	brilho.CanCollide = false
	tela.CanCollide = false
	parte("Teclado", Vector3.new(4.5, 0.3, 1.6), Vector3.new(cx, alturaMesa + 0.4, cz - 1.4), PALETA.tela, Enum.Material.SmoothPlastic, pai)

	-- Cadeira: dá pra sentar de verdade (Seat)
	local cadeiraZ = cz - 4.5
	local assento = Instance.new("Seat")
	assento.Name = "Cadeira"
	assento.Size = Vector3.new(4, 0.6, 4)
	assento.Position = Vector3.new(cx, 3, cadeiraZ)
	assento.Color = PALETA.tecido
	assento.Material = Enum.Material.Fabric
	assento.Anchored = true
	assento.TopSurface = Enum.SurfaceType.Smooth
	assento.Parent = pai

	parte("Cadeira_Encosto", Vector3.new(4, 4.5, 0.6), Vector3.new(cx, 5.4, cadeiraZ - 1.7), PALETA.tecido, Enum.Material.Fabric, pai)
	parte("Cadeira_Pe", Vector3.new(0.8, 3, 0.8), Vector3.new(cx, 1.5, cadeiraZ), PALETA.metal, Enum.Material.Metal, pai)
	parte("Cadeira_Base", Vector3.new(3.6, 0.4, 3.6), Vector3.new(cx, 0.2, cadeiraZ), PALETA.metal, Enum.Material.Metal, pai)
end

if CONFIG.moveis.guardaRoupa then
	local pai = grupo("GuardaRoupa")
	local cx, cz = X_MAX - 6, Z_MAX - 2.5

	parte("Corpo", Vector3.new(11, 11, 4), Vector3.new(cx, 5.5, cz), PALETA.madeira, Enum.Material.Wood, pai)
	parte("Porta_Esq", Vector3.new(5.2, 10.4, 0.3), Vector3.new(cx - 2.7, 5.5, cz - 2.1), PALETA.madeiraClara, Enum.Material.Wood, pai)
	parte("Porta_Dir", Vector3.new(5.2, 10.4, 0.3), Vector3.new(cx + 2.7, 5.5, cz - 2.1), PALETA.madeiraClara, Enum.Material.Wood, pai)
	parte("Puxador_Esq", Vector3.new(0.3, 1.8, 0.3), Vector3.new(cx - 0.5, 5.5, cz - 2.35), PALETA.metal, Enum.Material.Metal, pai)
	parte("Puxador_Dir", Vector3.new(0.3, 1.8, 0.3), Vector3.new(cx + 0.5, 5.5, cz - 2.35), PALETA.metal, Enum.Material.Metal, pai)
end

if CONFIG.moveis.estante then
	local pai = grupo("Estante")
	local cx, cz = X_MIN + 2.5, Z_MIN + 6
	local largura, alturaEstante, profundidadeEstante = 3.5, 9, 8

	parte("Lateral_Frente", Vector3.new(largura, alturaEstante, 0.4), Vector3.new(cx, alturaEstante / 2, cz - profundidadeEstante / 2), PALETA.madeira, Enum.Material.Wood, pai)
	parte("Lateral_Fundo", Vector3.new(largura, alturaEstante, 0.4), Vector3.new(cx, alturaEstante / 2, cz + profundidadeEstante / 2), PALETA.madeira, Enum.Material.Wood, pai)
	parte("Fundo", Vector3.new(0.4, alturaEstante, profundidadeEstante), Vector3.new(cx - largura / 2, alturaEstante / 2, cz), PALETA.madeira, Enum.Material.Wood, pai)

	local coresLivros = {
		Color3.fromRGB(198, 72, 66),
		Color3.fromRGB(226, 176, 68),
		Color3.fromRGB(76, 142, 196),
		Color3.fromRGB(120, 176, 92),
		Color3.fromRGB(158, 92, 178),
	}

	for prateleira = 0, 3 do
		local y = 0.4 + prateleira * (alturaEstante / 4)
		parte(
			"Prateleira_" .. prateleira,
			Vector3.new(largura, 0.4, profundidadeEstante),
			Vector3.new(cx, y, cz),
			PALETA.madeiraClara,
			Enum.Material.Wood,
			pai
		)

		if prateleira < 3 then
			for livro = 0, 5 do
				local altura = 1.8 + (livro % 3) * 0.35
				local cor = coresLivros[((prateleira * 6 + livro) % #coresLivros) + 1]
				parte(
					string.format("Livro_%d_%d", prateleira, livro),
					Vector3.new(2, altura, 0.7),
					Vector3.new(cx, y + 0.2 + altura / 2, cz - profundidadeEstante / 2 + 1.2 + livro * 0.95),
					cor,
					Enum.Material.SmoothPlastic,
					pai
				)
			end
		end
	end
end

if CONFIG.moveis.tv then
	local pai = grupo("TV")
	local z = Z_MIN + 0.3
	local cx, cy = X_MAX - 9, 8.5

	parte("Suporte", Vector3.new(1.6, 1.6, 0.6), Vector3.new(cx, cy, z + 0.3), PALETA.tela, Enum.Material.Metal, pai)
	parte("Moldura", Vector3.new(12, 7, 0.5), Vector3.new(cx, cy, z), PALETA.tela, Enum.Material.SmoothPlastic, pai)
	local tela = parte("Tela", Vector3.new(11.2, 6.2, 0.2), Vector3.new(cx, cy, z - 0.2), Color3.fromRGB(58, 118, 176), Enum.Material.Neon, pai)
	tela.CanCollide = false
end

if CONFIG.moveis.tapete then
	local t = parte("Tapete", Vector3.new(18, 0.2, 13), Vector3.new(1, 0.1, -2), PALETA.tapete, Enum.Material.Fabric)
	t.CanCollide = false
	local borda = parte("Tapete_Borda", Vector3.new(20, 0.1, 15), Vector3.new(1, 0.05, -2), Color3.fromRGB(220, 208, 190), Enum.Material.Fabric)
	borda.CanCollide = false
end

if CONFIG.moveis.planta then
	local pai = grupo("Planta")
	local cx, cz = X_MAX - 3, Z_MIN + 4

	parte("Vaso", Vector3.new(3, 3, 3), Vector3.new(cx, 1.5, cz), PALETA.vaso, Enum.Material.Slate, pai)
	parte("Tronco", Vector3.new(0.6, 3, 0.6), Vector3.new(cx, 4.5, cz), PALETA.madeira, Enum.Material.Wood, pai)
	for i, dados in ipairs({
		{ tamanho = Vector3.new(5, 1.6, 5), y = 6.4 },
		{ tamanho = Vector3.new(3.8, 1.4, 3.8), y = 7.6 },
		{ tamanho = Vector3.new(2.4, 1.2, 2.4), y = 8.6 },
	}) do
		local folha = parte("Folhagem_" .. i, dados.tamanho, Vector3.new(cx, dados.y, cz), PALETA.planta, Enum.Material.Grass, pai)
		folha.Shape = Enum.PartType.Ball
		folha.CanCollide = false
	end
end

--------------------------------------------------------------------------
-- Spawn: nasce dentro do quarto, perto da porta
--------------------------------------------------------------------------

do
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SpawnQuarto"
	spawn.Size = Vector3.new(6, 0.4, 6)
	spawn.Position = Vector3.new(0, 0.2, Z_MIN + 5)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.Parent = quarto
end

quarto.Parent = Workspace

--------------------------------------------------------------------------
-- Iluminação do jogo
--------------------------------------------------------------------------

if CONFIG.ajustarIluminacao then
	Lighting.Ambient = Color3.fromRGB(70, 70, 80)
	Lighting.OutdoorAmbient = Color3.fromRGB(90, 95, 110)
	Lighting.Brightness = 2
	Lighting.ClockTime = 18.5
	Lighting.GlobalShadows = true
	Lighting.EnvironmentDiffuseScale = 0.4

	local atmosfera = Lighting:FindFirstChildOfClass("Atmosphere")
	if not atmosfera then
		atmosfera = Instance.new("Atmosphere")
		atmosfera.Parent = Lighting
	end
	atmosfera.Density = 0.28
	atmosfera.Haze = 1.2
end

print(string.format("[Quarto] Construído: %d x %d studs, %d peças.", L, P, #quarto:GetDescendants()))
