--[[
	InteracoesQuarto.server.lua
	--------------------------------------------------------------------------
	Faz a porta abrir/fechar e o interruptor acender/apagar a luz.

	COMO USAR:
	  1. No Studio, clique com o botão direito em ServerScriptService > Insert Object > Script.
	  2. Renomeie para "InteracoesQuarto".
	  3. Apague o conteúdo padrão e cole TUDO deste arquivo.
	  4. Aperte Play. Chegue perto da porta ou do interruptor e aperte E.

	Precisa que o quarto já tenha sido construído com ConstruirQuarto.lua.
--]]

local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local NOME_DO_QUARTO = "Quarto"
local TEMPO_DA_PORTA = 0.55

local quarto = Workspace:WaitForChild(NOME_DO_QUARTO, 30)
if not quarto then
	warn("[Quarto] Model '" .. NOME_DO_QUARTO .. "' não encontrado no Workspace. Rode o ConstruirQuarto.lua primeiro.")
	return
end

--------------------------------------------------------------------------
-- Porta
--------------------------------------------------------------------------

local function ligarPorta()
	local grupoPorta = quarto:FindFirstChild("Porta")
	local folha = grupoPorta and grupoPorta:FindFirstChild("Folha")
	local prompt = folha and folha:FindFirstChild("PromptPorta")

	if not (folha and prompt) then
		warn("[Quarto] Porta não encontrada — pule esta parte ou reconstrua o quarto.")
		return
	end

	local fechado = folha:GetAttribute("CFrameFechado")
	local aberto = folha:GetAttribute("CFrameAberto")
	if not (fechado and aberto) then
		warn("[Quarto] A porta não tem as posições salvas. Reconstrua com a versão nova do ConstruirQuarto.lua.")
		return
	end

	local animando = false

	prompt.Triggered:Connect(function()
		if animando then
			return
		end
		animando = true

		local vaiAbrir = not folha:GetAttribute("Aberta")
		local destino = vaiAbrir and aberto or fechado

		local tween = TweenService:Create(
			folha,
			TweenInfo.new(TEMPO_DA_PORTA, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ CFrame = destino }
		)
		tween:Play()
		tween.Completed:Wait()

		folha:SetAttribute("Aberta", vaiAbrir)
		animando = false
	end)
end

--------------------------------------------------------------------------
-- Interruptor
--------------------------------------------------------------------------

local function ligarInterruptor()
	local iluminacao = quarto:FindFirstChild("Iluminacao")
	local interruptor = iluminacao and iluminacao:FindFirstChild("Interruptor")
	local prompt = interruptor and interruptor:FindFirstChild("PromptInterruptor")
	local luzes = quarto:FindFirstChild("Luzes")

	if not (interruptor and prompt and luzes) then
		warn("[Quarto] Interruptor ou pasta de Luzes não encontrados — reconstrua o quarto.")
		return
	end

	local function aplicar(ligado)
		for _, lampada in ipairs(luzes:GetChildren()) do
			if lampada:IsA("BasePart") then
				lampada.Material = ligado and Enum.Material.Neon or Enum.Material.SmoothPlastic
				lampada.Color = ligado and Color3.fromRGB(255, 238, 206) or Color3.fromRGB(120, 118, 112)

				local luz = lampada:FindFirstChildWhichIsA("Light")
				if luz then
					luz.Enabled = ligado
				end
			end
		end

		local botao = iluminacao:FindFirstChild("Interruptor_Botao")
		if botao then
			botao.Color = ligado and Color3.fromRGB(158, 163, 170) or Color3.fromRGB(90, 92, 96)
		end
	end

	local function estaLigado()
		return interruptor:GetAttribute("Ligado") ~= false
	end

	aplicar(estaLigado())

	prompt.Triggered:Connect(function()
		local ligado = not estaLigado()
		interruptor:SetAttribute("Ligado", ligado)
		aplicar(ligado)
	end)
end

ligarPorta()
ligarInterruptor()

print("[Quarto] Interações prontas: porta e interruptor.")
