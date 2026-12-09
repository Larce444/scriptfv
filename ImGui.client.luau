local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- Verificação de Cliente
if not RunService:IsClient() then return end

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Paleta de Cores
local colors = {
    panel = Color3.fromRGB(24, 25, 30),
    header = Color3.fromRGB(35, 40, 55),
    control = Color3.fromRGB(47, 51, 64),
    accent = Color3.fromRGB(53, 91, 160),
    border = Color3.fromRGB(72, 76, 92),
    text = Color3.fromRGB(238, 240, 247),
    muted = Color3.fromRGB(175, 181, 198),
}

-- Helper: Criar Instância com Proteção
local function safeCreate(className, parent, properties)
    local object = Instance.new(className)
    for property, value in pairs(properties) do
        pcall(function() object[property] = value end)
    end
    object.Parent = parent
    return object
end

-- Helper: Criar Controle de Texto
local function textControl(className, parent, text, size, position)
    return safeCreate(className, parent, {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Font = Enum.Font.Code,
        Position = position,
        Size = size,
        Text = text,
        TextColor3 = colors.text,
        TextSize = 15,
    })
end

-- Setup da UI
local screen = safeCreate("ScreenGui", playerGui, {
    Name = "ImGuiDemo",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local panel = safeCreate("Frame", screen, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(1, -32, 0, 286),
    BackgroundColor3 = colors.panel,
    BorderSizePixel = 0,
})
safeCreate("UISizeConstraint", panel, { MaxSize = Vector2.new(360, 286) })
safeCreate("UIStroke", panel, { Color = colors.border, Thickness = 1 })

local header = safeCreate("Frame", panel, {
    BackgroundColor3 = colors.header,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 38),
})

local title = textControl("TextLabel", header, "Painel ImGui", UDim2.new(1, -56, 1, 0), UDim2.fromOffset(12, 0))
title.TextXAlignment = Enum.TextXAlignment.Left

local hide = textControl("TextButton", header, "−", UDim2.fromOffset(38, 38), UDim2.new(1, -38, 0, 0))
hide.BackgroundColor3 = colors.control
hide.BackgroundTransparency = 0

local content = safeCreate("Frame", panel, {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(12, 50),
    Size = UDim2.new(1, -24, 1, -62),
})
safeCreate("UIListLayout", content, {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local function addRow(className, text, order)
    local row = textControl(className, content, text, UDim2.new(1, 0, 0, 30), UDim2.fromOffset(0, 0))
    row.LayoutOrder = order
    if className == "TextButton" then
        row.BackgroundColor3 = colors.control
        row.BackgroundTransparency = 0
    end
    return row
end

local status = addRow("TextLabel", "Sistema ativo. WalkSpeed 2000 aplicado.", 1)
status.TextXAlignment = Enum.TextXAlignment.Left

local hint = addRow("TextLabel", "Voo: movimento + E/Q para subir/descer", 6)
hint.TextColor3 = colors.muted
hint.TextSize = 13

local open = textControl("TextButton", screen, "Abrir painel", UDim2.fromOffset(130, 38), UDim2.fromOffset(16, 16))
open.BackgroundColor3 = colors.header
open.BackgroundTransparency = 0
open.Visible = false

local function setPanelVisible(visible)
    panel.Visible = visible
    open.Visible = not visible
end

hide.Activated:Connect(function()
    setPanelVisible(false)
end)

open.Activated:Connect(function()
    setPanelVisible(true)
end)

-- Toggle com Right Shift
UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.RightShift and not UserInputService:GetFocusedTextBox() then
        setPanelVisible(not panel.Visible)
    end
end)

-- Helpers de Personagem
local function getHumanoid()
    local character = player.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
    local character = player.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function applyDefaultStats()
    local humanoid = getHumanoid()
    if humanoid then
        humanoid.WalkSpeed = 2000
        humanoid.JumpPower = 50
        humanoid.UseJumpPower = true
    end
end

-- Auto-aplicar stats
local function onCharacterAdded()
    -- Usa task.defer para não bloquear o carregamento
    task.defer(applyDefaultStats)
end

player.CharacterAdded:Connect(onCharacterAdded)
if player.Character then
    onCharacterAdded()
end

-- Inputs Numéricos
local function addNumberInput(label, minimum, maximum, order, apply)
    local field = addRow("TextBox", "", order)
    field.PlaceholderText = string.format("%s (%d–%d)", label, minimum, maximum)
    field.PlaceholderColor3 = colors.muted
    field.BackgroundColor3 = colors.control
    field.BackgroundTransparency = 0
    field.ClearTextOnFocus = false

    field.FocusLost:Connect(function()
        local value = tonumber(field.Text)
        if not value or value ~= value or value < minimum or value > maximum then
            status.Text = string.format("Digite um valor de %d a %d.", minimum, maximum)
            return
        end

        local humanoid = getHumanoid()
        if not humanoid then
            status.Text = "Aguarde o personagem carregar."
            return
        end

        apply(humanoid, value)
        status.Text = string.format("%s = %g", label, value)
    end)
end

addNumberInput("WalkSpeed", 1, 2000, 2, function(humanoid, value)
    humanoid.WalkSpeed = value
end)

addNumberInput("JumpPower", 0, 1000, 3, function(humanoid, value)
    humanoid.UseJumpPower = true
    humanoid.JumpPower = value
end)

-- Toggle Stamina
local stamina = addRow("TextButton", "[ ] Stamina infinita", 4)
local staminaAttribute = "DebugInfiniteStamina"
stamina.Activated:Connect(function()
    local enabled = not player:GetAttribute(staminaAttribute)
    player:SetAttribute(staminaAttribute, enabled)
    stamina.Text = if enabled then "[x] Stamina infinita" else "[ ] Stamina infinita"
    stamina.BackgroundColor3 = if enabled then colors.accent else colors.control
end)

-- Lógica de Voo (Otimizada e Estável)
local fly = addRow("TextButton", "[ ] Voar", 5)
local flightActive = false
local flightConnection = nil
local velocityConstraint = nil
local flightAttachment = nil

local function stopFlight()
    if flightConnection then
        flightConnection:Disconnect()
        flightConnection = nil
    end
    if velocityConstraint then
        velocityConstraint:Destroy()
        velocityConstraint = nil
    end
    if flightAttachment then
        flightAttachment:Destroy()
        flightAttachment = nil
    end
    flightActive = false
    fly.Text = "[ ] Voar"
    fly.BackgroundColor3 = colors.control
end

fly.Activated:Connect(function()
    if flightActive then
        stopFlight()
        return
    end

    local humanoid = getHumanoid()
    local root = getRoot()
    
    if not root or not humanoid or humanoid.Health <= 0 or humanoid.SeatPart then
        status.Text = "Entre em pé para ativar o voo."
        return
    end

    flightAttachment = safeCreate("Attachment", root, { Name = "DebugFlight" })
    velocityConstraint = safeCreate("LinearVelocity", flightAttachment, {
        Attachment0 = flightAttachment,
        RelativeTo = Enum.ActuatorRelativeTo.World,
        ForceLimitsEnabled = false,
        VectorVelocity = Vector3.zero,
    })
    
    flightActive = true
    fly.Text = "[x] Voar"
    fly.BackgroundColor3 = colors.accent

    flightConnection = RunService.PreSimulation:Connect(function()
        -- Verificações de Segurança
        if not flightActive then return end
        if not root or not root:IsDescendantOf(workspace) or humanoid.Health <= 0 or humanoid.SeatPart then
            stopFlight()
            return
        end

        local height = 0
        if not UserInputService:GetFocusedTextBox() then
            if UserInputService:IsKeyDown(Enum.KeyCode.E) then
                height += 1
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Q) then
                height -= 1
            end
        end
        
        local moveDir = humanoid.MoveDirection
        velocityConstraint.VectorVelocity = moveDir * 60 + Vector3.new(0, height * 45, 0)
    end)
end)

-- Limpeza ao sair
player.CharacterRemoving:Connect(stopFlight)
