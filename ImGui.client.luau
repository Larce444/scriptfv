local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

if not RunService:IsClient() then
    warn("[ImGui] Execute o painel como LocalScript no cliente.")
    return
end

local player = Players.LocalPlayer
if not player then
    warn("[ImGui] O jogador local ainda não está disponível.")
    return
end

local playerGui = player:WaitForChild("PlayerGui", 10)
if not playerGui or not playerGui:IsA("PlayerGui") then
    warn("[ImGui] PlayerGui não ficou disponível em 10 segundos.")
    return
end

local colors = {
    panel = Color3.fromRGB(24, 25, 30),
    header = Color3.fromRGB(35, 40, 55),
    control = Color3.fromRGB(47, 51, 64),
    accent = Color3.fromRGB(53, 91, 160),
    border = Color3.fromRGB(72, 76, 92),
    text = Color3.fromRGB(238, 240, 247),
    muted = Color3.fromRGB(175, 181, 198),
}

local function create(className, parent, properties)
    local object = Instance.new(className)
    for property, value in pairs(properties) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function textControl(className, parent, text, size, position)
    return create(className, parent, {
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

local screen = create("ScreenGui", playerGui, {
    Name = "ImGuiDemo",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local panel = create("Frame", screen, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(0, 360, 0, 286),
    BackgroundColor3 = colors.panel,
    BorderSizePixel = 0,
})
create("UIStroke", panel, { Color = colors.border, Thickness = 1 })

local header = create("Frame", panel, {
    BackgroundColor3 = colors.header,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 38),
})

local title = textControl("TextLabel", header, "Painel ImGui", UDim2.new(1, -56, 1, 0), UDim2.fromOffset(12, 0))
title.TextXAlignment = Enum.TextXAlignment.Left

local hide = textControl("TextButton", header, "−", UDim2.fromOffset(38, 38), UDim2.new(1, -38, 0, 0))
hide.BackgroundColor3 = colors.control
hide.BackgroundTransparency = 0

local content = create("Frame", panel, {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(12, 50),
    Size = UDim2.new(1, -24, 1, -62),
})
create("UIListLayout", content, {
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

local status = addRow("TextLabel", "Controles de teste", 1)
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

local inputConnection = UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.RightShift then
        setPanelVisible(not panel.Visible)
    end
end)

screen.Destroying:Once(function()
    inputConnection:Disconnect()
end)

local function getHumanoid()
    local character = player.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

local function addNumberInput(label, minimum, maximum, order, apply)
    local field = addRow("TextBox", "", order)
    field.PlaceholderText = string.format("%s (%d–%d)", label, minimum, maximum)
    field.PlaceholderColor3 = colors.muted
    field.BackgroundColor3 = colors.control
    field.BackgroundTransparency = 0
    field.ClearTextOnFocus = false
    field.MultiLine = false

    local function applyValue()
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
    end

    field.FocusLost:Connect(applyValue)

    local enterConnection
    field.Focused:Connect(function()
        enterConnection = UserInputService.InputBegan:Connect(function(input, processed)
            if processed then return end
            if input.KeyCode == Enum.KeyCode.Return then
                applyValue()
            end
        end)
    end)

    field.FocusLost:Connect(function()
        if enterConnection then
            enterConnection:Disconnect()
            enterConnection = nil
        end
    end)
end

addNumberInput("WalkSpeed", 1, 2000, 2, function(humanoid, value)
    humanoid.WalkSpeed = value
end)

addNumberInput("JumpPower", 0, 1000, 3, function(humanoid, value)
    humanoid.UseJumpPower = true
    humanoid.JumpPower = value
end)

local stamina = addRow("TextButton", "[ ] Stamina infinita", 4)
local staminaAttribute = "DebugInfiniteStamina"
stamina.Activated:Connect(function()
    local enabled = not player:GetAttribute(staminaAttribute)
    player:SetAttribute(staminaAttribute, enabled)
    stamina.Text = if enabled then "[x] Stamina infinita" else "[ ] Stamina infinita"
    stamina.BackgroundColor3 = if enabled then colors.accent else colors.control
end)

local fly = addRow("TextButton", "[ ] Voar", 5)
local flightConnection
local flightAttachment

local function stopFlight()
    if flightConnection then
        flightConnection:Disconnect()
        flightConnection = nil
    end

    local attachment = flightAttachment
    flightAttachment = nil
    if attachment and attachment.Parent then
        attachment:Destroy()
    end

    if fly.Parent then
        fly.Text = "[ ] Voar"
        fly.BackgroundColor3 = colors.control
    end
end

fly.Activated:Connect(function()
    if flightConnection then
        stopFlight()
        return
    end

    local humanoid = getHumanoid()
    local root = humanoid and humanoid.RootPart
    if not root or humanoid.Health <= 0 or humanoid.SeatPart then
        status.Text = "Entre em pé para ativar o voo."
        return
    end

    local attachment = create("Attachment", root, { Name = "DebugFlight" })
    flightAttachment = attachment
    local velocity = create("LinearVelocity", attachment, {
        Attachment0 = attachment,
        RelativeTo = Enum.ActuatorRelativeTo.World,
        ForceLimitsEnabled = false,
        VectorVelocity = Vector3.zero,
    })

    flightConnection = RunService.PreSimulation:Connect(function()
        if humanoid.Health <= 0 or humanoid.SeatPart or not root:IsDescendantOf(workspace)
            or attachment.Parent ~= root or velocity.Parent ~= attachment then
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
        velocity.VectorVelocity = humanoid.MoveDirection * 60 + Vector3.new(0, height * 45, 0)
    end)

    fly.Text = "[x] Voar"
    fly.BackgroundColor3 = colors.accent
end)

local characterConnection = player.CharacterRemoving:Connect(stopFlight)

screen.Destroying:Once(function()
    characterConnection:Disconnect()
    stopFlight()
    player:SetAttribute(staminaAttribute, nil)
end)

print("[ImGui] Painel carregado e visível. Use Shift direito para alternar.")
