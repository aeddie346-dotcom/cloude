--[[
	ConstruirQuarto.lua — Quarto penthouse à noite
	--------------------------------------------------------------------------
	Monta um quarto escuro no alto de um prédio, com janela de canto do chão ao
	teto, cidade noturna acesa lá fora, chuva no vidro e céu nublado.

	COMO USAR:
	  1. Abra seu lugar no Roblox Studio.
	  2. View > Command Bar (Barra de Comando).
	  3. Copie TUDO deste arquivo, cole na barra de comando e aperte Enter.
	  4. Espere uns segundos (a cidade tem centenas de peças).
	  5. Ctrl+S pra salvar.

	Rodar de novo apaga o que foi construído e monta tudo outra vez — então dá
	pra ficar mexendo na CONFIG e reconstruindo até ficar do seu jeito.

	ATENÇÃO: com `removerBaseplate = true` (padrão), o Baseplate cinza que vem
	de fábrica no lugar é apagado — ele estragaria a vista da cidade. Coloque
	false se quiser manter o seu.
--]]

--==========================================================================
-- CONFIG — mexa aqui
--==========================================================================

local CONFIG = {
	nomeDoModelo = "Quarto",
	nomeDaCidade = "Cidade",
	seed = 2026, -- muda esse número = cidade diferente

	-- Altura do apartamento. Quanto maior, mais "lá em cima" fica a vista.
	alturaDoAndar = 320,

	-- Tamanho do quarto, em studs
	largura = 44, -- eixo X
	profundidade = 34, -- eixo Z
	altura = 15, -- pé-direito
	espessura = 1,

	-- O que existe dentro do quarto
	cama = true,
	mesaLateral = true,
	tapete = true,
	hall = true, -- corredorzinho atrás da porta (pra porta não abrir pro vazio)

	-- Luz do teto começa apagada, igual na foto. O interruptor acende.
	luzAcesaAoIniciar = false,

	chuva = true,

	cidade = {
		gerar = true,
		predios = 110,
		raioMin = 150,
		raioMax = 950,
		alturaMin = 70,
		alturaMax = 300,
		marcos = 5, -- arranha-céus grandes com antena acesa
		chao = true,
		removerBaseplate = true,
	},

	-- Mexe no Lighting do jogo inteiro (noite, neblina, bloom).
	-- false = deixa a sua iluminação em paz.
	ajustarIluminacao = true,
}

local PALETA = {
	-- Quarto: tudo escuro, quem ilumina é a cidade
	parede = Color3.fromRGB(38, 37, 40),
	teto = Color3.fromRGB(30, 29, 32),
	piso = Color3.fromRGB(28, 26, 28),
	caixilho = Color3.fromRGB(16, 16, 18), -- moldura preta das janelas
	vidro = Color3.fromRGB(120, 138, 160),

	-- Cama: o único ponto claro do quarto
	lencol = Color3.fromRGB(214, 206, 194),
	edredom = Color3.fromRGB(198, 189, 176),
	travesseiro = Color3.fromRGB(226, 220, 210),
	estruturaCama = Color3.fromRGB(34, 32, 34),

	tapete = Color3.fromRGB(34, 32, 34),
	madeira = Color3.fromRGB(42, 38, 36),
	metal = Color3.fromRGB(90, 92, 98),
	luzQuente = Color3.fromRGB(255, 226, 178),

	-- Cidade
	predio = Color3.fromRGB(20, 21, 26),
	predioClaro = Color3.fromRGB(28, 30, 36),
	chaoCidade = Color3.fromRGB(14, 14, 17),
	janelaQuente = Color3.fromRGB(255, 216, 150),
	janelaFria = Color3.fromRGB(186, 214, 255),
	antena = Color3.fromRGB(255, 238, 210),
}

--==========================================================================
-- Daqui pra baixo é a construção
--==========================================================================

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local RNG = Random.new(CONFIG.seed)

local L = CONFIG.largura
local P = CONFIG.profundidade
local A = CONFIG.altura
local E = CONFIG.espessura
local BASE = CONFIG.alturaDoAndar

local X_MIN, X_MAX = -L / 2, L / 2
local Z_MIN, Z_MAX = -P / 2, P / 2

-- Posição dentro do quarto (y = 0 é o piso do quarto, não o chão do mundo)
local function v(x, y, z)
	return Vector3.new(x, BASE + y, z)
end

for _, nome in ipairs({ CONFIG.nomeDoModelo, CONFIG.nomeDaCidade }) do
	local antigo = Workspace:FindFirstChild(nome)
	if antigo then
		antigo:Destroy()
	end
end

local quarto = Instance.new("Model")
quarto.Name = CONFIG.nomeDoModelo

-- Só as luzes que o interruptor controla entram aqui.
-- A luz da cidade fica fora, pra continuar acesa com o quarto apagado.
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

local function grupo(nome, pai)
	local m = Instance.new("Model")
	m.Name = nome
	m.Parent = pai or quarto
	return m
end

--------------------------------------------------------------------------
-- Casca: piso, teto, duas paredes fechadas
--------------------------------------------------------------------------

do
	local pai = grupo("Casca")

	local piso = parte("Piso", Vector3.new(L, E, P), v(0, -E / 2, 0), PALETA.piso, Enum.Material.Wood, pai)
	piso.Reflectance = 0.08 -- o piso pega um pouco do brilho da cidade

	parte("Teto", Vector3.new(L, E, P), v(0, A + E / 2, 0), PALETA.teto, Enum.Material.Plaster, pai)

	-- Parede da frente (-Z): tem a porta
	local larguraPorta, alturaPorta = 7, 10
	local xPorta = -14
	local ladoEsq = (xPorta - larguraPorta / 2) - (X_MIN - E)
	local ladoDir = (X_MAX + E) - (xPorta + larguraPorta / 2)

	parte(
		"ParedeFrente_Esq",
		Vector3.new(ladoEsq, A, E),
		v(X_MIN - E + ladoEsq / 2, A / 2, Z_MIN - E / 2),
		PALETA.parede,
		Enum.Material.Plaster,
		pai
	)
	parte(
		"ParedeFrente_Dir",
		Vector3.new(ladoDir, A, E),
		v(X_MAX + E - ladoDir / 2, A / 2, Z_MIN - E / 2),
		PALETA.parede,
		Enum.Material.Plaster,
		pai
	)
	parte(
		"ParedeFrente_EmCima",
		Vector3.new(larguraPorta, A - alturaPorta, E),
		v(xPorta, alturaPorta + (A - alturaPorta) / 2, Z_MIN - E / 2),
		PALETA.parede,
		Enum.Material.Plaster,
		pai
	)

	-- Parede da esquerda (-X): fechada
	parte("ParedeEsquerda", Vector3.new(E, A, P), v(X_MIN - E / 2, A / 2, 0), PALETA.parede, Enum.Material.Plaster, pai)

	quarto:SetAttribute("PortaLargura", larguraPorta)
	quarto:SetAttribute("PortaAltura", alturaPorta)
	quarto:SetAttribute("PortaX", xPorta)
end

--------------------------------------------------------------------------
-- Janela de canto: vidro do chão ao teto em duas paredes
--------------------------------------------------------------------------

do
	local pai = grupo("Janelas")

	local function vidro(nome, tamanho, posicao)
		local g = parte(nome, tamanho, posicao, PALETA.vidro, Enum.Material.Glass, pai)
		g.Transparency = 0.88
		g.Reflectance = 0.06
		g.CastShadow = false
		g.CanCollide = true -- 320 studs de queda lá fora, então o vidro segura
		return g
	end

	local function caixilho(nome, tamanho, posicao)
		return parte(nome, tamanho, posicao, PALETA.caixilho, Enum.Material.Metal, pai)
	end

	local yTransom = A - 3.2 -- travessa horizontal lá em cima, como na foto

	-- Vidro do fundo (+Z)
	local vidroFundo = vidro("Vidro_Fundo", Vector3.new(L, A, 0.3), v(0, A / 2, Z_MAX - 0.15))
	-- Vidro da direita (+X)
	local vidroDireita = vidro("Vidro_Direita", Vector3.new(0.3, A, P), v(X_MAX - 0.15, A / 2, 0))

	-- Molduras do fundo
	caixilho("Caixilho_Fundo_Base", Vector3.new(L, 1, 1), v(0, 0.5, Z_MAX - 0.5))
	caixilho("Caixilho_Fundo_Topo", Vector3.new(L, 1, 1), v(0, A - 0.5, Z_MAX - 0.5))
	caixilho("Caixilho_Fundo_Travessa", Vector3.new(L, 0.7, 0.7), v(0, yTransom, Z_MAX - 0.5))
	for i, x in ipairs({ -L / 6, L / 6 }) do
		caixilho("Caixilho_Fundo_Montante_" .. i, Vector3.new(0.7, A, 0.7), v(x, A / 2, Z_MAX - 0.5))
	end

	-- Molduras da direita
	caixilho("Caixilho_Dir_Base", Vector3.new(1, 1, P), v(X_MAX - 0.5, 0.5, 0))
	caixilho("Caixilho_Dir_Topo", Vector3.new(1, 1, P), v(X_MAX - 0.5, A - 0.5, 0))
	caixilho("Caixilho_Dir_Travessa", Vector3.new(0.7, 0.7, P), v(X_MAX - 0.5, yTransom, 0))
	for i, z in ipairs({ -P / 6, P / 6 }) do
		caixilho("Caixilho_Dir_Montante_" .. i, Vector3.new(0.7, A, 0.7), v(X_MAX - 0.5, A / 2, z))
	end

	-- Pilar do canto, o poste escuro no meio da vista
	caixilho("Pilar_Canto", Vector3.new(1.6, A, 1.6), v(X_MAX - 0.8, A / 2, Z_MAX - 0.8))

	-- Viga do teto correndo junto das janelas
	caixilho("Viga_Fundo", Vector3.new(L, 1.4, 1.6), v(0, A - 0.7, Z_MAX - 1.6))
	caixilho("Viga_Direita", Vector3.new(1.6, 1.4, P), v(X_MAX - 1.6, A - 0.7, 0))

	-- Luz azulada da cidade entrando. Fica FORA da pasta Luzes de propósito:
	-- o interruptor não apaga ela.
	local brilhoCidade = parte("BrilhoDaCidade", Vector3.new(1, 1, 1), v(X_MAX - 6, A - 5, Z_MAX - 6), PALETA.vidro, Enum.Material.SmoothPlastic, pai)
	brilhoCidade.Transparency = 1
	brilhoCidade.CanCollide = false
	brilhoCidade.CastShadow = false

	local luzCidade = Instance.new("PointLight")
	luzCidade.Name = "LuzDaCidade"
	luzCidade.Brightness = 1.1
	luzCidade.Range = 60
	luzCidade.Color = Color3.fromRGB(126, 156, 200)
	luzCidade.Shadows = false
	luzCidade.Parent = brilhoCidade

	if CONFIG.chuva then
		-- Chuva caindo lá fora, vista pelas duas janelas
		local function cortinaDeChuva(nome, tamanho, posicao)
			local emissor = parte(nome, tamanho, posicao, PALETA.vidro, Enum.Material.SmoothPlastic, pai)
			emissor.Transparency = 1
			emissor.CanCollide = false
			emissor.CastShadow = false

			local chuva = Instance.new("ParticleEmitter")
			chuva.Name = "Chuva"
			chuva.Rate = 260
			chuva.Lifetime = NumberRange.new(1.1, 1.6)
			chuva.Speed = NumberRange.new(58, 76)
			chuva.SpreadAngle = Vector2.new(3, 3)
			chuva.EmissionDirection = Enum.NormalId.Bottom
			chuva.Acceleration = Vector3.new(-4, -40, 0)
			chuva.Size = NumberSequence.new(0.16)
			chuva.Squash = NumberSequence.new(7)
			chuva.Transparency = NumberSequence.new(0.62)
			chuva.Color = ColorSequence.new(Color3.fromRGB(190, 205, 225))
			chuva.LightEmission = 0.35
			chuva.LightInfluence = 0
			chuva.Rotation = NumberRange.new(0)
			chuva.Parent = emissor
			return emissor
		end

		cortinaDeChuva("Chuva_Fundo", Vector3.new(L + 30, 1, 1), v(0, A + 12, Z_MAX + 9))
		cortinaDeChuva("Chuva_Direita", Vector3.new(1, 1, P + 30), v(X_MAX + 9, A + 12, 0))

		-- Gotas escorrendo no vidro
		for _, g in ipairs({ vidroFundo, vidroDireita }) do
			local gotas = Instance.new("ParticleEmitter")
			gotas.Name = "GotasNoVidro"
			gotas.Rate = 34
			gotas.Lifetime = NumberRange.new(2.4, 4)
			gotas.Speed = NumberRange.new(0.6, 2.2)
			gotas.EmissionDirection = Enum.NormalId.Top
			gotas.Acceleration = Vector3.new(0, -1.6, 0)
			gotas.Size = NumberSequence.new(0.22)
			gotas.Squash = NumberSequence.new(2.5)
			gotas.Transparency = NumberSequence.new(0.55)
			gotas.Color = ColorSequence.new(Color3.fromRGB(200, 214, 232))
			gotas.LightEmission = 0.5
			gotas.LightInfluence = 0
			gotas.Parent = g
		end
	end
end

--------------------------------------------------------------------------
-- Cama, encostada na janela do fundo
--------------------------------------------------------------------------

if CONFIG.cama then
	local pai = grupo("Cama")

	local largCama, profCama = 15, 9.5
	local cx = -9
	local cz = Z_MAX - profCama / 2 - 0.8

	parte("Estrado", Vector3.new(largCama, 1.2, profCama), v(cx, 0.6, cz), PALETA.estruturaCama, Enum.Material.Wood, pai)
	parte("Colchao", Vector3.new(largCama - 0.6, 2, profCama - 0.4), v(cx, 2.2, cz), PALETA.lencol, Enum.Material.Fabric, pai)

	-- Travesseiros na ponta esquerda, do lado da parede
	for i = 0, 1 do
		local trav = parte(
			"Travesseiro_" .. i,
			Vector3.new(3.6, 1.4, 4.2),
			v(cx - largCama / 2 + 2.4, 3.9, cz - 2.2 + i * 4.4),
			PALETA.travesseiro,
			Enum.Material.Fabric,
			pai
		)
		trav.CFrame = trav.CFrame * CFrame.Angles(0, math.rad(RNG:NextNumber(-7, 7)), math.rad(RNG:NextNumber(-4, 4)))
	end

	-- Edredom amassado: várias faixas levemente tortas
	for i = 0, 5 do
		local largura = RNG:NextNumber(2.2, 3.4)
		local x = cx - 2.6 + i * 1.9
		local edredom = parte(
			"Edredom_" .. i,
			Vector3.new(largura, RNG:NextNumber(0.7, 1.15), profCama - RNG:NextNumber(0.4, 1.2)),
			v(x, 3.6, cz + RNG:NextNumber(-0.4, 0.4)),
			PALETA.edredom,
			Enum.Material.Fabric,
			pai
		)
		edredom.CFrame = edredom.CFrame
			* CFrame.Angles(math.rad(RNG:NextNumber(-3, 3)), math.rad(RNG:NextNumber(-5, 5)), math.rad(RNG:NextNumber(-3, 3)))
	end

	-- Ponta do edredom caindo no pé da cama
	local ponta = parte(
		"Edredom_Ponta",
		Vector3.new(6, 2.6, 1.4),
		v(cx + 4.5, 2.6, cz - profCama / 2 + 0.2),
		PALETA.edredom,
		Enum.Material.Fabric,
		pai
	)
	ponta.CFrame = ponta.CFrame * CFrame.Angles(math.rad(-8), 0, 0)
end

if CONFIG.mesaLateral then
	local pai = grupo("MesaLateral")
	local mx, mz = X_MIN + 3, Z_MAX - 5

	parte("Mesa", Vector3.new(4, 2.6, 4), v(mx, 1.3, mz), PALETA.madeira, Enum.Material.Wood, pai)

	-- Copo d'água pegando a luz da cidade
	local copo = parte("Copo", Vector3.new(1, 1.6, 1), v(mx + 0.6, 3.4, mz), PALETA.vidro, Enum.Material.Glass, pai)
	copo.Transparency = 0.6
	copo.Shape = Enum.PartType.Cylinder
	copo.CFrame = CFrame.new(copo.Position) * CFrame.Angles(0, 0, math.rad(90))

	parte("Celular", Vector3.new(0.9, 0.15, 1.8), v(mx - 1, 2.7, mz + 0.6), Color3.fromRGB(18, 18, 20), Enum.Material.SmoothPlastic, pai)
end

if CONFIG.tapete then
	local t = parte("Tapete", Vector3.new(20, 0.15, 14), v(2, 0.075, -3), PALETA.tapete, Enum.Material.Fabric)
	t.CanCollide = false
	t.CastShadow = false
end

--------------------------------------------------------------------------
-- Porta, hall e interruptor
--------------------------------------------------------------------------

do
	local larguraPorta = quarto:GetAttribute("PortaLargura")
	local alturaPorta = quarto:GetAttribute("PortaAltura")
	local xPorta = quarto:GetAttribute("PortaX")
	local z = Z_MIN - E / 2

	if CONFIG.hall then
		-- Um corredorzinho atrás da porta, senão ela abre pro vazio a 320 studs
		local pai = grupo("Hall")
		local largHall, profHall, altHall = 14, 13, alturaPorta + 1
		local hz = Z_MIN - profHall / 2 - E

		parte("Hall_Piso", Vector3.new(largHall, E, profHall), v(xPorta, -E / 2, hz), PALETA.piso, Enum.Material.Wood, pai)
		parte("Hall_Teto", Vector3.new(largHall, E, profHall), v(xPorta, altHall + E / 2, hz), PALETA.teto, Enum.Material.Plaster, pai)
		parte("Hall_Fundo", Vector3.new(largHall, altHall, E), v(xPorta, altHall / 2, hz - profHall / 2), PALETA.parede, Enum.Material.Plaster, pai)
		parte("Hall_Esq", Vector3.new(E, altHall, profHall), v(xPorta - largHall / 2, altHall / 2, hz), PALETA.parede, Enum.Material.Plaster, pai)
		parte("Hall_Dir", Vector3.new(E, altHall, profHall), v(xPorta + largHall / 2, altHall / 2, hz), PALETA.parede, Enum.Material.Plaster, pai)

		-- Luzinha fraca do hall, sempre acesa
		local plafon = parte("Hall_Plafon", Vector3.new(3, 0.3, 3), v(xPorta, altHall - 0.4, hz), PALETA.luzQuente, Enum.Material.Neon, pai)
		plafon.CastShadow = false
		local luzHall = Instance.new("PointLight")
		luzHall.Name = "LuzHall"
		luzHall.Brightness = 0.8
		luzHall.Range = 22
		luzHall.Color = PALETA.luzQuente
		luzHall.Parent = plafon
	end

	local pai = grupo("Porta")

	parte("Batente_Esq", Vector3.new(0.5, alturaPorta + 0.5, 1), v(xPorta - larguraPorta / 2 - 0.25, (alturaPorta + 0.5) / 2, z), PALETA.caixilho, Enum.Material.Metal, pai)
	parte("Batente_Dir", Vector3.new(0.5, alturaPorta + 0.5, 1), v(xPorta + larguraPorta / 2 + 0.25, (alturaPorta + 0.5) / 2, z), PALETA.caixilho, Enum.Material.Metal, pai)
	parte("Batente_Cima", Vector3.new(larguraPorta + 1, 0.5, 1), v(xPorta, alturaPorta + 0.25, z), PALETA.caixilho, Enum.Material.Metal, pai)

	local folha = parte("Folha", Vector3.new(larguraPorta, alturaPorta, 0.4), v(xPorta, alturaPorta / 2, z), PALETA.madeira, Enum.Material.Wood, pai)

	local macaneta = parte("Macaneta", Vector3.new(0.35, 0.35, 0.8), v(xPorta + larguraPorta / 2 - 1, alturaPorta / 2 - 0.5, z), PALETA.metal, Enum.Material.Metal, pai)
	macaneta.Shape = Enum.PartType.Cylinder
	macaneta.CFrame = CFrame.new(macaneta.Position) * CFrame.Angles(0, math.rad(90), 0)

	-- Posições que o script InteracoesQuarto usa pra abrir/fechar
	local dobradica = CFrame.new(v(xPorta - larguraPorta / 2, alturaPorta / 2, z))
	local fechado = dobradica * CFrame.new(larguraPorta / 2, 0, 0)
	local aberto = dobradica * CFrame.Angles(0, math.rad(-90), 0) * CFrame.new(larguraPorta / 2, 0, 0)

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

do
	local pai = grupo("Iluminacao")
	local xPorta = quarto:GetAttribute("PortaX")

	-- Sanca de luz no teto, junto das paredes fechadas
	local sancaFrente = parte("Sanca_Frente", Vector3.new(L - 4, 0.4, 0.6), v(0, A - 1.2, Z_MIN + 1.4), PALETA.luzQuente, Enum.Material.Neon, luzes)
	sancaFrente.CastShadow = false
	local sancaEsq = parte("Sanca_Esquerda", Vector3.new(0.6, 0.4, P - 4), v(X_MIN + 1.4, A - 1.2, 0), PALETA.luzQuente, Enum.Material.Neon, luzes)
	sancaEsq.CastShadow = false

	for _, faixa in ipairs({ sancaFrente, sancaEsq }) do
		local luz = Instance.new("PointLight")
		luz.Name = "Luz"
		luz.Brightness = 1.6
		luz.Range = 40
		luz.Color = PALETA.luzQuente
		luz.Enabled = CONFIG.luzAcesaAoIniciar
		luz.Parent = faixa

		-- Já nasce com a cara certa, senão fica parecendo acesa dentro do editor
		if not CONFIG.luzAcesaAoIniciar then
			faixa.Material = Enum.Material.SmoothPlastic
			faixa.Color = Color3.fromRGB(120, 118, 112)
		end
	end

	-- Interruptor ao lado da porta
	local x = xPorta + 6
	local z = Z_MIN + 0.15
	local base = parte("Interruptor", Vector3.new(1.6, 2.4, 0.4), v(x, 6, z), Color3.fromRGB(58, 56, 58), Enum.Material.SmoothPlastic, pai)
	parte("Interruptor_Botao", Vector3.new(0.9, 1.1, 0.5), v(x, 6, z), PALETA.metal, Enum.Material.SmoothPlastic, pai)

	base:SetAttribute("Ligado", CONFIG.luzAcesaAoIniciar)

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
-- Spawn dentro do quarto
--------------------------------------------------------------------------

do
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SpawnQuarto"
	spawn.Size = Vector3.new(6, 0.4, 6)
	spawn.Position = v(4, 0.2, Z_MIN + 6)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.CastShadow = false
	spawn.Parent = quarto
end

quarto.Parent = Workspace

--------------------------------------------------------------------------
-- Cidade noturna
--------------------------------------------------------------------------

if CONFIG.cidade.gerar then
	local C = CONFIG.cidade
	local cidade = Instance.new("Model")
	cidade.Name = CONFIG.nomeDaCidade

	if C.removerBaseplate then
		local baseplate = Workspace:FindFirstChild("Baseplate")
		if baseplate and baseplate:IsA("BasePart") then
			baseplate:Destroy()
		end
	end

	if C.chao then
		local chao = parte("ChaoDaCidade", Vector3.new(2600, 4, 2600), Vector3.new(0, -2, 0), PALETA.chaoCidade, Enum.Material.Asphalt, cidade)
		chao.CastShadow = false
	end

	-- Janelinhas acesas na face do prédio virada pro quarto
	local function acenderJanelas(predio, largura, profundidade, altura, pai, densidade)
		local viradoParaX = math.abs(predio.Position.X) > math.abs(predio.Position.Z)
		local sinal = viradoParaX and -math.sign(predio.Position.X) or -math.sign(predio.Position.Z)
		if sinal == 0 then
			sinal = 1
		end

		local faixas = RNG:NextInteger(3, 7)
		for i = 1, faixas do
			if RNG:NextNumber() > densidade then
				continue
			end

			local y = RNG:NextNumber(10, math.max(12, altura - 8))
			local quente = RNG:NextNumber() < 0.72
			local cor = quente and PALETA.janelaQuente or PALETA.janelaFria

			local tamanho, posicao
			if viradoParaX then
				tamanho = Vector3.new(0.4, RNG:NextNumber(1.2, 2.4), profundidade * RNG:NextNumber(0.4, 0.8))
				posicao = predio.Position + Vector3.new(sinal * (largura / 2 + 0.1), 0, RNG:NextNumber(-profundidade / 5, profundidade / 5))
			else
				tamanho = Vector3.new(largura * RNG:NextNumber(0.4, 0.8), RNG:NextNumber(1.2, 2.4), 0.4)
				posicao = predio.Position + Vector3.new(RNG:NextNumber(-largura / 5, largura / 5), 0, sinal * (profundidade / 2 + 0.1))
			end
			posicao = Vector3.new(posicao.X, y, posicao.Z)

			local janela = parte("Janelas_" .. i, tamanho, posicao, cor, Enum.Material.Neon, pai)
			janela.Transparency = RNG:NextNumber(0.1, 0.45)
			janela.CanCollide = false
			janela.CastShadow = false
		end
	end

	local function novoPredio(x, z, largura, profundidade, altura, densidade)
		local pai = grupo("Predio", cidade)
		local cor = RNG:NextNumber() < 0.3 and PALETA.predioClaro or PALETA.predio

		local corpo = parte("Corpo", Vector3.new(largura, altura, profundidade), Vector3.new(x, altura / 2, z), cor, Enum.Material.Concrete, pai)
		corpo.CanCollide = false
		corpo.CastShadow = false

		acenderJanelas(corpo, largura, profundidade, altura, pai, densidade)
		return pai
	end

	-- Prédios comuns, espalhados em volta
	for _ = 1, C.predios do
		local angulo = RNG:NextNumber(0, math.pi * 2)
		-- raiz quadrada distribui parelho pela área, senão fica tudo amontoado perto
		local raio = C.raioMin + (C.raioMax - C.raioMin) * math.sqrt(RNG:NextNumber())
		local x = math.cos(angulo) * raio
		local z = math.sin(angulo) * raio

		novoPredio(
			x,
			z,
			RNG:NextNumber(26, 62),
			RNG:NextNumber(26, 62),
			RNG:NextNumber(C.alturaMin, C.alturaMax),
			RNG:NextNumber(0.55, 1)
		)
	end

	-- Arranha-céus grandes, com topo em degraus e antena acesa.
	-- Ficam no quadrante que as janelas olham (+X / +Z).
	for i = 1, C.marcos do
		local angulo = math.rad(10 + (i - 1) * (70 / math.max(1, C.marcos - 1)))
		local raio = RNG:NextNumber(260, 620)
		local x = math.cos(angulo) * raio
		local z = math.sin(angulo) * raio

		local pai = grupo("Marco", cidade)
		local altura = RNG:NextNumber(330, 430)
		local largura = RNG:NextNumber(48, 66)

		local corpo = parte("Corpo", Vector3.new(largura, altura, largura), Vector3.new(x, altura / 2, z), PALETA.predio, Enum.Material.Concrete, pai)
		corpo.CanCollide = false
		corpo.CastShadow = false
		acenderJanelas(corpo, largura, largura, altura, pai, 1)

		-- Topo em degraus
		local yTopo = altura
		local largTopo = largura
		for degrau = 1, 4 do
			local h = RNG:NextNumber(14, 26)
			largTopo = largTopo * 0.72
			local d = parte(
				"Degrau_" .. degrau,
				Vector3.new(largTopo, h, largTopo),
				Vector3.new(x, yTopo + h / 2, z),
				PALETA.predioClaro,
				Enum.Material.Concrete,
				pai
			)
			d.CanCollide = false
			d.CastShadow = false
			yTopo = yTopo + h
		end

		-- Antena acesa, que é o que dá o brilho no topo
		local antena = parte("Antena", Vector3.new(2, 44, 2), Vector3.new(x, yTopo + 22, z), PALETA.antena, Enum.Material.Neon, pai)
		antena.CanCollide = false
		antena.CastShadow = false

		local coroa = parte("Coroa", Vector3.new(largTopo * 1.1, 3, largTopo * 1.1), Vector3.new(x, yTopo + 1.5, z), PALETA.antena, Enum.Material.Neon, pai)
		coroa.CanCollide = false
		coroa.CastShadow = false
		coroa.Transparency = 0.25
	end

	cidade.Parent = Workspace
end

--------------------------------------------------------------------------
-- Iluminação: noite nublada
--------------------------------------------------------------------------

if CONFIG.ajustarIluminacao then
	Lighting.ClockTime = 0.4
	Lighting.Brightness = 0.6
	Lighting.Ambient = Color3.fromRGB(22, 24, 32)
	Lighting.OutdoorAmbient = Color3.fromRGB(38, 44, 58)
	Lighting.EnvironmentDiffuseScale = 0.25
	Lighting.EnvironmentSpecularScale = 0.35
	Lighting.GlobalShadows = true
	Lighting.ExposureCompensation = 0.25

	local function efeito(classe, nome)
		local existente = Lighting:FindFirstChild(nome)
		if existente and existente:IsA(classe) then
			return existente
		end
		if existente then
			existente:Destroy()
		end
		local novo = Instance.new(classe)
		novo.Name = nome
		novo.Parent = Lighting
		return novo
	end

	-- Atmosphere é procurada pela classe: o Roblox só respeita uma por Lighting,
	-- então reaproveita a que já existir em vez de criar uma segunda
	local atmosfera = Lighting:FindFirstChildOfClass("Atmosphere")
	if not atmosfera then
		atmosfera = Instance.new("Atmosphere")
		atmosfera.Parent = Lighting
	end
	atmosfera.Density = 0.42
	atmosfera.Offset = 0.1
	atmosfera.Haze = 2.6
	atmosfera.Glare = 0.4
	atmosfera.Color = Color3.fromRGB(150, 158, 172)
	atmosfera.Decay = Color3.fromRGB(70, 80, 100)

	local bloom = efeito("BloomEffect", "BrilhoDaCidade")
	bloom.Intensity = 0.9
	bloom.Size = 26
	bloom.Threshold = 1.05

	local cor = efeito("ColorCorrectionEffect", "CorNoturna")
	cor.Brightness = -0.04
	cor.Contrast = 0.16
	cor.Saturation = -0.12
	cor.TintColor = Color3.fromRGB(226, 232, 245)

	local terreno = Workspace:FindFirstChildOfClass("Terrain")
	if terreno then
		local nuvens = terreno:FindFirstChildOfClass("Clouds")
		if not nuvens then
			nuvens = Instance.new("Clouds")
			nuvens.Parent = terreno
		end
		nuvens.Cover = 0.86
		nuvens.Density = 0.72
		nuvens.Color = Color3.fromRGB(96, 100, 116)
	end
end

print(string.format("[Quarto] Pronto — quarto a %d studs de altura, %d peças no total.", BASE, #quarto:GetDescendants() + (Workspace:FindFirstChild(CONFIG.nomeDaCidade) and #Workspace[CONFIG.nomeDaCidade]:GetDescendants() or 0)))
