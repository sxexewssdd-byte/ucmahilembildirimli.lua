local players = game:GetService("Players")
local starterGui = game:GetService("StarterGui")
local lplayer = players.LocalPlayer

starterGui:SetCore("SendNotification", {
    Title = "Delta Executor",
    Text = "Fly successfully\nBy: king01umut6",
    Duration = 5
})

local ScreenGui = Instance.new("ScreenGui", lplayer:WaitForChild("PlayerGui"))
local Frame = Instance.new("Frame", ScreenGui)
Frame.Size = UDim2.new(0, 200, 0, 100)
Frame.Position = UDim2.new(0.1, 10, 0.1, 10)
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)

local UserInputService = game:GetService("UserInputService")
local dragging, dragInput, dragStart, startPos

local function update(input)
    local delta = input.Position - dragStart
    Frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

Frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Frame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

Frame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

local LevelText = Instance.new("TextLabel", Frame)
LevelText.Size = UDim2.new(1, 0, 0.3, 0)
LevelText.Text = "Lvl: 1"
LevelText.TextColor3 = Color3.fromRGB(255, 255, 255)
LevelText.BackgroundTransparency = 1

local FlyBtn = Instance.new("TextButton", Frame)
FlyBtn.Position = UDim2.new(0.1, 0, 0.4, 0)
FlyBtn.Size = UDim2.new(0.8, 0, 0.2, 0)
FlyBtn.Text = "FLY"
FlyBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
FlyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)

local PlusBtn = Instance.new("TextButton", Frame)
PlusBtn.Position = UDim2.new(0.7, 0, 0.7, 0)
PlusBtn.Size = UDim2.new(0.2, 0, 0.2, 0)
PlusBtn.Text = "+"
PlusBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
PlusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)

local MinusBtn = Instance.new("TextButton", Frame)
MinusBtn.Position = UDim2.new(0.1, 0, 0.7, 0)
MinusBtn.Size = UDim2.new(0.2, 0, 0.2, 0)
MinusBtn.Text = "-"
MinusBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
MinusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)

local flyLevel = 1
local flying = false
local plusHolding = false
local minusHolding = false

PlusBtn.MouseButton1Down:Connect(function()
    plusHolding = true
    while plusHolding and flyLevel < 10000 do
        flyLevel = flyLevel + 1
        LevelText.Text = "Lvl: " .. flyLevel
        task.wait(0.05)
    end
end)
PlusBtn.MouseButton1Up:Connect(function() plusHolding = false end)

MinusBtn.MouseButton1Down:Connect(function()
    minusHolding = true
    while minusHolding and flyLevel > 1 do
        flyLevel = flyLevel - 1
        LevelText.Text = "Lvl: " .. flyLevel
        task.wait(0.05)
    end
end)
MinusBtn.MouseButton1Up:Connect(function() minusHolding = false end)

FlyBtn.MouseButton1Click:Connect(function()
    flying = not flying
    
    local char = lplayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end
    
    if flying then
        FlyBtn.Text = "UNFLY"
        FlyBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        
        local bg = Instance.new("BodyGyro", hrp)
        bg.Name = "FlyGyro"
        bg.P = 4e4
        bg.D = 500
        bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
        bg.cframe = hrp.CFrame
        
        local bv = Instance.new("BodyVelocity", hrp)
        bv.Name = "FlyVelocity"
        bv.velocity = Vector3.new(0, 0, 0)
        bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
        
        task.spawn(function()
            while flying and char and hrp and hum and char.Parent do
                local cameraCFrame = workspace.CurrentCamera.CFrame
                local speed = flyLevel * 25
                
                bg.cframe = cameraCFrame
                
                local moveDirection = hum.MoveDirection
                
                if moveDirection.Magnitude > 0 then
                    local forwardSpace = cameraCFrame.LookVector
                    local rightSpace = cameraCFrame.RightVector
                    
                    local localJoystickDirection = cameraCFrame:VectorToObjectSpace(moveDirection)
                    
                    local finalVelocity = (forwardSpace * -localJoystickDirection.Z) + (rightSpace * localJoystickDirection.X)
                    
                    if finalVelocity.Magnitude > 0 then
                        bv.velocity = finalVelocity.Unit * speed
                    else
                        bv.velocity = Vector3.new(0, 0, 0)
                    end
                else
                    bv.velocity = Vector3.new(0, 0, 0)
                end
                
                hum.PlatformStand = true
                task.wait()
            end
            if bg then bg:Destroy() end
            if bv then bv:Destroy() end
            if hum then hum.PlatformStand = false end
        end)
    else
        FlyBtn.Text = "FLY"
        FlyBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        if hrp:FindFirstChild("FlyGyro") then hrp.FlyGyro:Destroy() end
        if hrp:FindFirstChild("FlyVelocity") then hrp.FlyVelocity:Destroy() end
        if hum then hum.PlatformStand = false end
    end
end)
