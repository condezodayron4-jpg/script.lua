--[=[
    Advanced Mod Menu V8: ANTI-LAG & ANTI-FLING UPDATE
    Features: Silent Aim (Cámara Libre), Wall Bang Optimizado, Anti-Fling, Anti-Lag Switch, Top Lines ESP.
--]=]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = Workspace.CurrentCamera

-- // CONFIGURACIÓN DE ESTADOS
local MenuConfig = {
	ESP_Enabled = false,
	ESP_Boxes = false,
	ESP_Lines = false,
	ESP_Names = false,
	
	SilentAim_Enabled = false,
	AimTarget = "Head",
	WallBang_Enabled = false,
	
	Speed_Enabled = false,
	Speed_Value = 16,
	Jump_Enabled = false,
	Jump_Value = 50,
	NoClip_Enabled = false,

	-- Nuevas funciones solicitadas
	AntiLag_Enabled = false,
	AntiFling_Enabled = false
}

-- // PALETA DE COLORES CIBERNÉTICOS
local Colors = {
	Background = Color3.fromRGB(15, 15, 22),
	TopBar = Color3.fromRGB(25, 25, 35),
	NeonGlow = Color3.fromRGB(0, 180, 255),
	ButtonActive = Color3.fromRGB(0, 100, 200),
	ButtonInactive = Color3.fromRGB(35, 35, 45),
	Text = Color3.fromRGB(240, 240, 245),
	TextDim = Color3.fromRGB(140, 140, 150),
	ESP_Color = Color3.fromRGB(255, 255, 255)
}

local ESP_Storage = {}
local LastScanTime = 0
local CachedTarget = nil

-- // FUNCIÓN DE ARRASTRE DE INTERFAZ
local function MakeDraggable(uiFrame, dragHandle)
	local dragging = false
	local dragInput, dragStart, startPos

	local function update(input)
		local delta = input.Position - dragStart
		uiFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = uiFrame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then update(input) end
	end)
end

-- // GENERACIÓN DE UI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ModMenuGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local FloatingButton = Instance.new("TextButton")
FloatingButton.Size = UDim2.new(0, 60, 0, 60)
FloatingButton.Position = UDim2.new(0.1, 0, 0.4, 0)
FloatingButton.BackgroundColor3 = Colors.Background
FloatingButton.Text = "🎯"
FloatingButton.TextColor3 = Colors.NeonGlow
FloatingButton.TextSize = 24
FloatingButton.Font = Enum.Font.GothamBold
FloatingButton.Parent = ScreenGui

local FloatingCorner = Instance.new("UICorner")
FloatingCorner.CornerRadius = UDim.new(1, 0)
FloatingCorner.Parent = FloatingButton

local FloatingStroke = Instance.new("UIStroke")
FloatingStroke.Color = Colors.NeonGlow
FloatingStroke.Thickness = 2
FloatingStroke.Parent = FloatingButton

MakeDraggable(FloatingButton, FloatingButton)

local MainPanel = Instance.new("Frame")
MainPanel.Size = UDim2.new(0, 370, 0, 280)
MainPanel.Position = UDim2.new(0.5, -185, 0.5, -140)
MainPanel.BackgroundColor3 = Colors.Background
MainPanel.Visible = false
MainPanel.Parent = ScreenGui

local PanelCorner = Instance.new("UICorner")
PanelCorner.CornerRadius = UDim.new(0, 12)
PanelCorner.Parent = MainPanel

local PanelStroke = Instance.new("UIStroke")
PanelStroke.Color = Colors.NeonGlow
PanelStroke.Thickness = 2.5
PanelStroke.Parent = MainPanel

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Colors.TopBar
TopBar.Parent = MainPanel

local TopBarCorner = Instance.new("UICorner")
TopBarCorner.CornerRadius = UDim.new(0, 12)
TopBarCorner.Parent = TopBar

local TopBarCover = Instance.new("Frame")
TopBarCover.Size = UDim2.new(1, 0, 0, 10)
TopBarCover.Position = UDim2.new(0, 0, 1, -10)
TopBarCover.BackgroundColor3 = Colors.TopBar
TopBarCover.BorderSizePixel = 0
TopBarCover.Parent = TopBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -50, 1, 0)
TitleLabel.Position = UDim2.new(0, 15, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "DUELOS ENGINE // V8"
TitleLabel.TextColor3 = Colors.Text
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 14
TitleLabel.Parent = TopBar

local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -35, 0, 5)
CloseButton.BackgroundTransparency = 1
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 70, 70)
CloseButton.TextSize = 16
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Parent = TopBar

MakeDraggable(MainPanel, TopBar)

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(0, 60, 1, -40)
TabBar.Position = UDim2.new(0, 0, 0, 40)
TabBar.BackgroundColor3 = Colors.TopBar
TabBar.Parent = MainPanel

local Tab1Btn = Instance.new("TextButton")
Tab1Btn.Size = UDim2.new(1, 0, 0, 50)
Tab1Btn.BackgroundTransparency = 1
Tab1Btn.Text = "👁️"
Tab1Btn.TextSize = 20
Tab1Btn.TextColor3 = Colors.NeonGlow
Tab1Btn.Parent = TabBar

local Tab2Btn = Instance.new("TextButton")
Tab2Btn.Size = UDim2.new(1, 0, 0, 50)
Tab2Btn.Position = UDim2.new(0, 0, 0, 50)
Tab2Btn.BackgroundTransparency = 1
Tab2Btn.Text = "🔫"
Tab2Btn.TextSize = 20
Tab2Btn.TextColor3 = Colors.TextDim
Tab2Btn.Parent = TabBar

local Tab3Btn = Instance.new("TextButton")
Tab3Btn.Size = UDim2.new(1, 0, 0, 50)
Tab3Btn.Position = UDim2.new(0, 0, 0, 100)
Tab3Btn.BackgroundTransparency = 1
Tab3Btn.Text = "⚙️"
Tab3Btn.TextSize = 20
Tab3Btn.TextColor3 = Colors.TextDim
Tab3Btn.Parent = TabBar

local Tab4Btn = Instance.new("TextButton")
Tab4Btn.Size = UDim2.new(1, 0, 0, 50)
Tab4Btn.Position = UDim2.new(0, 0, 0, 150)
Tab4Btn.BackgroundTransparency = 1
Tab4Btn.Text = "🛡️"
Tab4Btn.TextSize = 20
Tab4Btn.TextColor3 = Colors.TextDim
Tab4Btn.Parent = TabBar

local ContentContainer = Instance.new("Frame")
ContentContainer.Size = UDim2.new(1, -60, 1, -40)
ContentContainer.Position = UDim2.new(0, 60, 0, 40)
ContentContainer.BackgroundTransparency = 1
ContentContainer.Parent = MainPanel

local VisualsPage = Instance.new("ScrollingFrame")
VisualsPage.Size = UDim2.new(1, 0, 1, 0); VisualsPage.BackgroundTransparency = 1; VisualsPage.CanvasSize = UDim2.new(0, 0, 0, 240); VisualsPage.ScrollBarThickness = 2; VisualsPage.Parent = ContentContainer

local SilentPage = Instance.new("ScrollingFrame")
SilentPage.Size = UDim2.new(1, 0, 1, 0); SilentPage.BackgroundTransparency = 1; SilentPage.CanvasSize = UDim2.new(0, 0, 0, 240); SilentPage.ScrollBarThickness = 2; SilentPage.Visible = false; SilentPage.Parent = ContentContainer

local ConfigPage = Instance.new("ScrollingFrame")
ConfigPage.Size = UDim2.new(1, 0, 1, 0); ConfigPage.BackgroundTransparency = 1; ConfigPage.CanvasSize = UDim2.new(0, 0, 0, 240); ConfigPage.ScrollBarThickness = 2; ConfigPage.Visible = false; ConfigPage.Parent = ContentContainer

local DefensePage = Instance.new("ScrollingFrame")
DefensePage.Size = UDim2.new(1, 0, 1, 0); DefensePage.BackgroundTransparency = 1; DefensePage.CanvasSize = UDim2.new(0, 0, 0, 240); DefensePage.ScrollBarThickness = 2; DefensePage.Visible = false; DefensePage.Parent = ContentContainer

local function CreateToggle(parent, labelText, configKey, yPos)
	local Frame = Instance.new("Frame")
	Frame.Size = UDim2.new(1, -20, 0, 40)
	Frame.Position = UDim2.new(0, 10, 0, yPos)
	Frame.BackgroundTransparency = 1
	Frame.Parent = parent

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(0.7, 0, 1, 0)
	Label.BackgroundTransparency = 1
	Label.Text = labelText
	Label.TextColor3 = Colors.Text
	Label.TextSize = 13
	Label.Font = Enum.Font.GothamSemibold
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = Frame

	local Button = Instance.new("TextButton")
	Button.Size = UDim2.new(0, 50, 0, 24)
	Button.Position = UDim2.new(1, -50, 0, 8)
	Button.BackgroundColor3 = MenuConfig[configKey] and Colors.ButtonActive or Colors.ButtonInactive
	Button.Text = MenuConfig[configKey] and "ON" or "OFF"
	Button.TextColor3 = Colors.Text
	Button.TextSize = 10
	Button.Font = Enum.Font.GothamBold
	Button.Parent = Frame

	local bCorner = Instance.new("UICorner"); bCorner.CornerRadius = UDim.new(0, 6); bCorner.Parent = Button
	local bStroke = Instance.new("UIStroke"); bStroke.Color = Colors.NeonGlow; bStroke.Thickness = 1; bStroke.Parent = Button

	Button.MouseButton1Click:Connect(function()
		MenuConfig[configKey] = not MenuConfig[configKey]
		Button.Text = MenuConfig[configKey] and "ON" or "OFF"
		Button.BackgroundColor3 = MenuConfig[configKey] and Colors.ButtonActive or Colors.ButtonInactive
		
		-- Efecto inmediato del Anti-Lag
		if configKey == "AntiLag_Enabled" and MenuConfig.AntiLag_Enabled then
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			for _, v in ipairs(Workspace:GetDescendants()) do
				if v:IsA("PostEffect") or v:IsA("Explosion") then v.Enabled = false end
			end
		end
	end)
end

local function CreateComplexInput(parent, labelText, valueKey, toggleKey, yPos)
	local Frame = Instance.new("Frame")
	Frame.Size = UDim2.new(1, -20, 0, 40)
	Frame.Position = UDim2.new(0, 10, 0, yPos)
	Frame.BackgroundTransparency = 1
	Frame.Parent = parent

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(0.4, 0, 1, 0)
	Label.BackgroundTransparency = 1
	Label.Text = labelText
	Label.TextColor3 = Colors.Text
	Label.TextSize = 13
	Label.Font = Enum.Font.GothamSemibold
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = Frame

	local TextBox = Instance.new("TextBox")
	TextBox.Size = UDim2.new(0, 60, 0, 24); TextBox.Position = UDim2.new(0.55, 0, 0, 8); TextBox.BackgroundColor3 = Colors.ButtonInactive; TextBox.Text = tostring(MenuConfig[valueKey]); TextBox.TextColor3 = Colors.NeonGlow; TextBox.Font = Enum.Font.GothamBold; TextBox.TextSize = 12; TextBox.PlaceholderText = "#"; TextBox.Parent = Frame
	local boxCorner = Instance.new("UICorner"); boxCorner.CornerRadius = UDim.new(0, 6); boxCorner.Parent = TextBox
	local boxStroke = Instance.new("UIStroke"); boxStroke.Color = Colors.NeonGlow; boxStroke.Thickness = 1; boxStroke.Parent = TextBox

	local ToggleBtn = Instance.new("TextButton")
	ToggleBtn.Size = UDim2.new(0, 50, 0, 24); ToggleBtn.Position = UDim2.new(1, -50, 0, 8); ToggleBtn.BackgroundColor3 = MenuConfig[toggleKey] and Colors.ButtonActive or Colors.ButtonInactive; ToggleBtn.Text = MenuConfig[toggleKey] and "ON" or "OFF"; ToggleBtn.TextColor3 = Colors.Text; ToggleBtn.TextSize = 10; ToggleBtn.Font = Enum.Font.GothamBold; ToggleBtn.Parent = Frame
	local tCorner = Instance.new("UICorner"); tCorner.CornerRadius = UDim.new(0, 6); tCorner.Parent = ToggleBtn
	local tStroke = Instance.new("UIStroke"); tStroke.Color = Colors.NeonGlow; tStroke.Thickness = 1; tStroke.Parent = ToggleBtn

	TextBox.FocusLost:Connect(function()
		local num = tonumber(TextBox.Text)
		if num then MenuConfig[valueKey] = num else TextBox.Text = tostring(MenuConfig[valueKey]) end
	end)

	ToggleBtn.MouseButton1Click:Connect(function()
		MenuConfig[toggleKey] = not MenuConfig[toggleKey]
		ToggleBtn.Text = MenuConfig[toggleKey] and "ON" or "OFF"
		ToggleBtn.BackgroundColor3 = MenuConfig[toggleKey] and Colors.ButtonActive or Colors.ButtonInactive
	end)
end

-- Renderizar páginas
CreateToggle(VisualsPage, "Activar Master ESP", "ESP_Enabled", 10)
CreateToggle(VisualsPage, "ESP Cuadrado (Boxes)", "ESP_Boxes", 55)
CreateToggle(VisualsPage, "ESP Sogas (Lines)", "ESP_Lines", 100)
CreateToggle(VisualsPage, "ESP Nombres (Names)", "ESP_Names", 145)

CreateToggle(SilentPage, "Activar Auto-Apuntado", "SilentAim_Enabled", 10)
CreateToggle(SilentPage, "Wall Bang (Traspasar Paredes)", "WallBang_Enabled", 55)

local TargetFrame = Instance.new("Frame")
TargetFrame.Size = UDim2.new(1, -20, 0, 40); TargetFrame.Position = UDim2.new(0, 10, 0, 100); TargetFrame.BackgroundTransparency = 1; TargetFrame.Parent = SilentPage
local TargetLabel = Instance.new("TextLabel")
TargetLabel.Size = UDim2.new(0.5, 0, 1, 0); TargetLabel.BackgroundTransparency = 1; TargetLabel.Text = "Objetivo de Aim"; TargetLabel.TextColor3 = Colors.Text; TargetLabel.TextSize = 13; TargetLabel.Font = Enum.Font.GothamSemibold; TargetLabel.TextXAlignment = Enum.TextXAlignment.Left; TargetLabel.Parent = TargetFrame
local TargetBtn = Instance.new("TextButton")
TargetBtn.Size = UDim2.new(0, 80, 0, 24); TargetBtn.Position = UDim2.new(1, -80, 0, 8); TargetBtn.BackgroundColor3 = Colors.ButtonInactive; TargetBtn.Text = "Cabeza"; TargetBtn.TextColor3 = Colors.NeonGlow; TargetBtn.TextSize = 11; TargetBtn.Font = Enum.Font.GothamBold; TargetBtn.Parent = TargetFrame
local tgCorner = Instance.new("UICorner"); tgCorner.CornerRadius = UDim.new(0, 6); tgCorner.Parent = TargetBtn
local tgStroke = Instance.new("UIStroke"); tgStroke.Color = Colors.NeonGlow; tgStroke.Thickness = 1; tgStroke.Parent = TargetBtn

TargetBtn.MouseButton1Click:Connect(function()
	if MenuConfig.AimTarget == "Head" then MenuConfig.AimTarget = "Torso"; TargetBtn.Text = "Pecho"
	else MenuConfig.AimTarget = "Head"; TargetBtn.Text = "Cabeza" end
end)

CreateComplexInput(ConfigPage, "Velocidad (Speed)", "Speed_Value", "Speed_Enabled", 10)
CreateComplexInput(ConfigPage, "Salto Alto (Jump)", "Jump_Value", "Jump_Enabled", 55)
CreateToggle(ConfigPage, "Atravesar Paredes (NoClip)", "NoClip_Enabled", 100)

-- NUEVA PESTAÑA DE DEFENSA (Anti-Lag y Anti-Fling)
CreateToggle(DefensePage, "100% Anti-Lag (FPS Boost)", "AntiLag_Enabled", 10)
CreateToggle(DefensePage, "Anti-Fling (Inmune a Empujones)", "AntiFling_Enabled", 55)

-- Navegación
FloatingButton.MouseButton1Click:Connect(function() MainPanel.Position = FloatingButton.Position; FloatingButton.Visible = false; MainPanel.Visible = true end)
CloseButton.MouseButton1Click:Connect(function() FloatingButton.Position = MainPanel.Position; MainPanel.Visible = false; FloatingButton.Visible = true end)
Tab1Btn.MouseButton1Click:Connect(function() VisualsPage.Visible = true; SilentPage.Visible = false; ConfigPage.Visible = false; DefensePage.Visible = false; Tab1Btn.TextColor3 = Colors.NeonGlow; Tab2Btn.TextColor3 = Colors.TextDim; Tab3Btn.TextColor3 = Colors.TextDim; Tab4Btn.TextColor3 = Colors.TextDim end)
Tab2Btn.MouseButton1Click:Connect(function() VisualsPage.Visible = false; SilentPage.Visible = true; ConfigPage.Visible = false; DefensePage.Visible = false; Tab1Btn.TextColor3 = Colors.TextDim; Tab2Btn.TextColor3 = Colors.NeonGlow; Tab3Btn.TextColor3 = Colors.TextDim; Tab4Btn.TextColor3 = Colors.TextDim end)
Tab3Btn.MouseButton1Click:Connect(function() VisualsPage.Visible = false; SilentPage.Visible = false; ConfigPage.Visible = true; DefensePage.Visible = false; Tab1Btn.TextColor3 = Colors.TextDim; Tab2Btn.TextColor3 = Colors.TextDim; Tab3Btn.TextColor3 = Colors.NeonGlow; Tab4Btn.TextColor3 = Colors.TextDim end)
Tab4Btn.MouseButton1Click:Connect(function() VisualsPage.Visible = false; SilentPage.Visible = false; ConfigPage.Visible = false; DefensePage.Visible = true; Tab1Btn.TextColor3 = Colors.TextDim; Tab2Btn.TextColor3 = Colors.TextDim; Tab3Btn.TextColor3 = Colors.TextDim; Tab4Btn.TextColor3 = Colors.NeonGlow end)

-- // MOTOR ESP NATIVO
local function CreateESPElement(player)
	if ESP_Storage[player] then return end
	local Box = Instance.new("Frame")
	Box.BackgroundTransparency = 1; Box.BorderSizePixel = 0; Box.Visible = false; Box.Parent = ScreenGui
	local Stroke = Instance.new("UIStroke")
	Stroke.Color = Colors.ESP_Color; Stroke.Thickness = 1; Stroke.Parent = Box
	local NameTag = Instance.new("TextLabel")
	NameTag.BackgroundTransparency = 1; NameTag.Size = UDim2.new(1, 200, 0, 20); NameTag.AnchorPoint = Vector2.new(0.5, 1); NameTag.Position = UDim2.new(0.5, 0, 0, -5); NameTag.TextColor3 = Colors.ESP_Color; NameTag.TextSize = 12; NameTag.Font = Enum.Font.SourceSansBold; NameTag.TextStrokeTransparency = 0.2; NameTag.TextStrokeColor3 = Color3.fromRGB(0, 0, 0); NameTag.Visible = false; NameTag.Parent = Box
	local LineFrame = Instance.new("Frame")
	LineFrame.BackgroundColor3 = Colors.ESP_Color; LineFrame.BorderSizePixel = 0; LineFrame.AnchorPoint = Vector2.new(0.5, 0.5); LineFrame.Visible = false; LineFrame.Parent = ScreenGui
	ESP_Storage[player] = {Box = Box, NameTag = NameTag, Line = LineFrame}
end

local function RemoveESP(player) if ESP_Storage[player] then ESP_Storage[player].Box:Destroy(); ESP_Storage[player].Line:Destroy(); ESP_Storage[player] = nil end end
Players.PlayerAdded:Connect(CreateESPElement)
Players.PlayerRemoving:Connect(RemoveESP)
for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer then CreateESPElement(p) end end

-- // MOTOR 2: BUSCADOR DE OBJETIVOS CON BALANCE DE COOLDOWN (ANTI-LAG SYSTEM)
local function GetClosestPlayer()
	local now = os.clock()
	-- Si el Anti-Lag está encendido, solo busca enemigos cada 0.1 segundos en vez de cada frame para ahorrar CPU
	local scanDelay = MenuConfig.AntiLag_Enabled and 0.1 or 0.02
	if now - LastScanTime < scanDelay and CachedTarget then
		return CachedTarget
	end
	LastScanTime = now

	local closestPlayer = nil
	local shortestDistance = math.huge

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character then
			local targetPartName = (MenuConfig.AimTarget == "Head") and "Head" or "HumanoidRootPart"
			local targetPart = player.Character:FindFirstChild(targetPartName)
			local humanoid = player.Character:FindFirstChildOfClass("Humanoid")

			if targetPart and humanoid and humanoid.Health > 0 then
				if not MenuConfig.WallBang_Enabled then
					local rayOrigin = Camera.CFrame.Position
					local rayDirection = (targetPart.Position - rayOrigin).Unit * 500
					local raycastParams = RaycastParams.new()
					raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
					raycastParams.FilterType = Enum.RaycastFilterType.Exclude

					local result = Workspace:Raycast(rayOrigin, rayDirection, raycastParams)
					if result and not result.Instance:IsDescendantOf(player.Character) then continue end
				end

				local pos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
				if onScreen or MenuConfig.WallBang_Enabled then
					local mousePos = UserInputService:GetMouseLocation()
					local screenDistance = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude

					if screenDistance < shortestDistance then
						closestPlayer = player
						shortestDistance = screenDistance
					end
				end
			end
		end
	end
	CachedTarget = closestPlayer
	return closestPlayer
end

-- // MOTOR PRINCIPAL RUNSERVICE (RENDERING Y CONTROL FISICO)
RunService.RenderStepped:Connect(function()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if hum and char then
		if MenuConfig.Speed_Enabled then hum.WalkSpeed = MenuConfig.Speed_Value else hum.WalkSpeed = 16 end
		if MenuConfig.Jump_Enabled then hum.JumpPower = MenuConfig.Jump_Value; hum.UseJumpPower = true else hum.JumpPower = 50 end
		if MenuConfig.NoClip_Enabled then
			for _, part in ipairs(char:GetChildren()) do if part:IsA("BasePart") then part.CanCollide = false end end
		end
	end

	-- SISTEMA ANTI-FLING NATIVO Y SEGURO (Mantiene tu personaje estable contra scripts de empuje)
	if root and MenuConfig.AntiFling_Enabled then
		local velocity = root.AssemblyLinearVelocity
		local rotVelocity = root.AssemblyAngularVelocity
		-- Si otro script intenta hacernos salir volando a velocidades absurdas, forzamos el anclaje vectorial
		if velocity.Magnitude > 80 or rotVelocity.Magnitude > 80 then
			root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
		end
		-- Remueve la fricción forzada que usan los flings para colisionar
		for _, part in ipairs(char:GetChildren()) do
			if part:IsA("BasePart") then
				part.Velocity = Vector3.new(0, 0, 0)
				part.RotVelocity = Vector3.new(0, 0, 0)
			end
		end
	end

	-- CONTROL ESP OPTIMIZADO PARA PREVENIR EL LAG
	for player, elements in pairs(ESP_Storage) do
		if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChildOfClass("Humanoid") and player.Character.Humanoid.Health > 0 then
			local enemyChar = player.Character
			local hrp = enemyChar.HumanoidRootPart
			local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)

			if onScreen and MenuConfig.ESP_Enabled then
				local distance = (Camera.CFrame.Position - hrp.Position).Magnitude
				local sizeX = math.clamp(450 / distance, 15, 160)
				local sizeY = math.clamp(680 / distance, 25, 230)
				local boxX = pos.X - (sizeX / 2)
				local boxY = pos.Y - (sizeY / 2)

				if MenuConfig.ESP_Boxes then elements.Box.Visible = true; elements.Box.Size = UDim2.new(0, sizeX, 0, sizeY); elements.Box.Position = UDim2.new(0, boxX, 0, boxY) else elements.Box.Visible = false end
				if MenuConfig.ESP_Names then
					elements.NameTag.Visible = true; elements.NameTag.Text = "[ " .. string.upper(player.Name) .. " | " .. math.floor(distance) .. "M ]"
					if not MenuConfig.ESP_Boxes then elements.Box.Visible = true; elements.Box.Size = UDim2.new(0, 0, 0, 0); elements.Box.Position = UDim2.new(0, pos.X, 0, pos.Y - 20) end
				else elements.NameTag.Visible = false end

				if MenuConfig.ESP_Lines then
					elements.Line.Visible = true
					local startPoint = Vector2.new(Camera.ViewportSize.X / 2, 0)
					local endPoint = Vector2.new(pos.X, boxY)
					local delta = endPoint - startPoint
					local lineDist = delta.Magnitude
					local angle = math.atan2(delta.Y, delta.X)
					elements.Line.Size = UDim2.new(0, lineDist, 0, 1)
					elements.Line.Position = UDim2.new(0, (startPoint.X + endPoint.X) / 2, 0, (startPoint.Y + endPoint.Y) / 2)
					elements.Line.Rotation = math.deg(angle)
				else elements.Line.Visible = false end
			else elements.Box.Visible = false; elements.Line.Visible = false end
		else elements.Box.Visible = false; elements.Line.Visible = false end
	end
end)

-- // MOTOR 3: INTERCEPCIÓN SILENCIOSA DE HITBOXES (CÁMARA TOTALMENTE LIBRE)
local MetaTable = getrawmetatable(game)
if MetaTable and makewriteable then
	makewriteable(MetaTable)
	local oldIndex = MetaTable.__index
	local oldNamecall = MetaTable.__namecall

	MetaTable.__index = newcclosure(function(self, key)
		if self == Mouse and MenuConfig.SilentAim_Enabled then
			local targetPlayer = GetClosestPlayer()
			if targetPlayer and targetPlayer.Character then
				local targetPartName = (MenuConfig.AimTarget == "Head") and "Head" or "HumanoidRootPart"
				local targetPart = targetPlayer.Character:FindFirstChild(targetPartName)
				if targetPart then
					if key == "Hit" then return targetPart.CFrame
					elseif key == "Target" then return targetPart end
				end
			end
		end
		return oldIndex(self, key)
	end)

	MetaTable.__namecall = newcclosure(function(self, ...)
		local method = getnamecallmethod()
		if (method == "Raycast" or method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList") and MenuConfig.WallBang_Enabled then
			local targetPlayer = GetClosestPlayer()
			if targetPlayer and targetPlayer.Character then
				local targetPartName = (MenuConfig.AimTarget == "Head") and "Head" or "HumanoidRootPart"
				local targetPart = targetPlayer.Character:FindFirstChild(targetPartName)
				
				if targetPart then
					local mockResult = {
						Instance = targetPart,
						Position = targetPart.Position,
						Normal = Vector3.new(0, 1, 0),
						Material = Enum.Material.Plastic
					}
					return mockResult
				end
			end
		end
		return oldNamecall(self, ...)
	end)
	if makereadonly then makereadonly(MetaTable) end
else
	-- EMULACIÓN SEGURA EN BACKGROUND EN CASO DE EXPLOITS LIMITADOS
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if MenuConfig.SilentAim_Enabled and MenuConfig.WallBang_Enabled then
				local targetPlayer = GetClosestPlayer()
				if targetPlayer and targetPlayer.Character then
					local targetPartName = (MenuConfig.AimTarget == "Head") and "Head" or "HumanoidRootPart"
					local targetPart = targetPlayer.Character:FindFirstChild(targetPartName)
					local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
					if tool and targetPart then
						task.spawn(function()
							if tool:FindFirstChild("RemoteEvent") then tool.RemoteEvent:FireServer(targetPart.Position) end
						end)
					end
				end
			end
		end
	end)
end

