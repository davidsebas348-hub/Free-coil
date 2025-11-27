local Players = game:GetService("Players")  
local RunService = game:GetService("RunService")  
local ReplicatedStorage = game:GetService("ReplicatedStorage")  
  
local player = Players.LocalPlayer  
  
-- Lista de herramientas persistentes  
local toolsList = {  
    "SpeedCoil",  
    "GravityCoil",  
    "RegenCoil",  
    "FusionCoil"  
}  
  
-- Guardar referencias de clones para reaplicar al respawn  
local savedTools = {}  
  
-- Función de efectos  
local function applyEffect(tool)  
    local char = player.Character  
    if not char then return end  
    local humanoid = char:FindFirstChild("Humanoid")  
    local hrp = char:FindFirstChild("HumanoidRootPart")  
    if not humanoid or not hrp then return end  
  
    if tool.Name == "SpeedCoil" then  
        humanoid.WalkSpeed = 25  
    elseif tool.Name == "GravityCoil" then  
        humanoid.UseJumpPower = true  
        humanoid.JumpPower = 100  
  
        local connection  
        connection = RunService.Stepped:Connect(function()  
            local vel = hrp.Velocity  
            if humanoid:GetState() == Enum.HumanoidStateType.Freefall and vel.Y < 0 then  
                hrp.Velocity = Vector3.new(vel.X, vel.Y * 0.9, vel.Z) -- Cambio a 0.9  
            end  
        end)  
  
        -- Guardar desconexión para limpiar al desequipar  
        local connValue = Instance.new("BindableEvent")  
        connValue.Name = "DisconnectConnection"  
        connValue.Parent = tool  
        connValue.Event:Connect(function()  
            connection:Disconnect()  
        end)  
    end  
end  
  
-- Función para dar herramientas  
local function giveTool(toolName)  
    local char = player.Character  
    if not char then return end  
    local backpack = player:WaitForChild("Backpack")  
  
    local toolFolder = ReplicatedStorage:FindFirstChild("TemporaryToolFolder") or ReplicatedStorage.Tools  
    local tool = toolFolder:FindFirstChild(toolName)  
    if tool then  
        -- Evitar duplicados  
        if backpack:FindFirstChild(toolName) then  
            backpack:FindFirstChild(toolName):Destroy()  
        end  
  
        local clone = tool:Clone()  
        clone.Parent = backpack  
        savedTools[toolName] = clone  
  
        -- Activar remotes si tiene  
        for _, child in pairs(clone:GetChildren()) do  
            if child:IsA("RemoteEvent") then  
                pcall(function() child:FireServer() end)  
            end  
        end  
  
        -- Detectar equipamiento  
        clone.Equipped:Connect(function()  
            applyEffect(clone)  
        end)  
        clone.Unequipped:Connect(function()  
            local disconnectEvent = clone:FindFirstChild("DisconnectConnection")  
            if disconnectEvent then  
                disconnectEvent:Fire()  
                disconnectEvent:Destroy()  
            end  
        end)  
    end  
end  
  
-- Dar todas las herramientas al cargar el personaje  
local function giveAllTools()  
    for _, toolName in pairs(toolsList) do  
        giveTool(toolName)  
    end  
end  
  
-- Primero espera a que el personaje cargue  
if player.Character then  
    giveAllTools()  
end  
  
player.CharacterAdded:Connect(function(char)  
    -- Esperar a que cargue el Backpack  
    char:WaitForChild("Humanoid")  
    player:WaitForChild("Backpack")  
    giveAllTools()  
end)
