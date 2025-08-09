-- Fyy Hub (All-in-one) - Paste ke Delta Executor (Mobile/Desktop)
-- Author: generated helper
-- Features: Fly (analog-friendly), Godmode, NoClip, InfiniteJump, Invisible, AntiAFK, HideName
-- Floating ImageButton with changeable Asset ID via GUI

-- ===== Services =====
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer

-- ===== Load Orion (UI lib) =====
local success, OrionLib = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/shlexware/Orion/main/source"))()
end)
if not success or not OrionLib then
    warn("Gagal load Orion. Pastikan executor kamu mendukung HttpGet dan link Orion bisa diakses.")
    return
end

-- ===== Window =====
local Window = OrionLib:MakeWindow({
    Name = "Fyy",
    HidePremium = false,
    SaveConfig = true,
    ConfigFolder = "FyyConfig"
})

-- ===== Globals / Settings =====
_G.FyySettings = {
    FlyEnabled = false;
    FlySpeed = 50;
    Godmode = false;
    Noclip = false;
    InfiniteJump = false;
    Invisible = false;
    FloatAssetId = ""; -- rbxassetid://1234567890  (set lewat GUI)
}

-- ===== Utility helpers =====
local function getHumanoidChar()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        return hum, char
    end
    return nil, nil
end

-- reconnect safety
local connections = {}

local function DisconnectAll()
    for _, c in pairs(connections) do
        if c then pcall(function() c:Disconnect() end) end
    end
    connections = {}
end

-- ===== Floating Button UI =====
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FyyFloatingGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = game.CoreGui

local floatBtn = Instance.new("ImageButton")
floatBtn.Name = "FyyFloat"
floatBtn.Size = UDim2.new(0, 64, 0, 64)
floatBtn.Position = UDim2.new(0.9, 0, 0.8, 0)
floatBtn.AnchorPoint = Vector2.new(0.5, 0.5)
floatBtn.BackgroundTransparency = 1
floatBtn.Image = "" -- default kosong, set lewat GUI
floatBtn.Visible = false
floatBtn.Parent = screenGui
floatBtn.Active = true
floatBtn.Draggable = true
floatBtn.ZIndex = 10

-- small label when minimized (optional)
local floatLabel = Instance.new("TextLabel", floatBtn)
floatLabel.Size = UDim2.new(1,0,0.3,0)
floatLabel.Position = UDim2.new(0,0,0.7,0)
floatLabel.BackgroundTransparency = 1
floatLabel.Text = ""
floatLabel.TextColor3 = Color3.new(1,1,1)
floatLabel.TextScaled = true

-- show float button
local function ShowFloat()
    floatBtn.Visible = true
end
local function HideFloat()
    floatBtn.Visible = false
end

-- clicking float reopens Orion window
floatBtn.MouseButton1Click:Connect(function()
    -- re-init / open Orion window
    OrionLib:Init()
    HideFloat()
end)

-- ===== Main Tab / Features =====
local mainTab = Window:MakeTab({
    Name = "Main",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

-- Fly speed slider
mainTab:AddSlider({
    Name = "Fly Speed",
    Min = 10,
    Max = 200,
    Default = _G.FyySettings.FlySpeed,
    Color = Color3.fromRGB(255,255,255),
    Increment = 1,
    ValueName = "Speed",
    Callback = function(val)
        _G.FyySettings.FlySpeed = val
    end
})

-- Fly toggle
mainTab:AddToggle({
    Name = "Fly (Mobile analog supported)",
    Default = false,
    Callback = function(val)
        _G.FyySettings.FlyEnabled = val
    end
})

-- Godmode toggle
mainTab:AddToggle({
    Name = "Godmode",
    Default = false,
    Callback = function(val)
        _G.FyySettings.Godmode = val
        if val then
            local hum = getHumanoidChar()
            if hum then
                -- Set high max health and keep it
                hum.MaxHealth = math.huge
                hum.Health = hum.MaxHealth
            end
        end
    end
})

-- Invisible toggle
mainTab:AddToggle({
    Name = "Invisible (Local + attempt global)",
    Default = false,
    Callback = function(val)
        _G.FyySettings.Invisible = val
        local _, char = getHumanoidChar()
        if char then
            for _, part in pairs(char:GetChildren()) do
                if part:IsA("BasePart") or part:IsA("Decal") or part:IsA("Texture") then
                    if val then
                        if part:IsA("BasePart") then
                            part.Transparency = 1
                        end
                        if part:IsA("Decal") or part:IsA("Texture") then
                            part.Transparency = 1
                        end
                    else
                        -- reset to visible (best effort)
                        if part:IsA("BasePart") then
                            part.Transparency = 0
                        end
                        if part:IsA("Decal") or part:IsA("Texture") then
                            part.Transparency = 0
                        end
                    end
                end
            end
        end
    end
})

-- Godmode auto-keep health
connections[#connections+1] = RunService.Heartbeat:Connect(function()
    if _G.FyySettings.Godmode then
        local hum = getHumanoidChar()
        if hum then
            -- keep health maxed
            pcall(function()
                hum.MaxHealth = math.huge
                hum.Health = hum.MaxHealth
            end)
        end
    end
end)

-- ===== Misc Tab =====
local miscTab = Window:MakeTab({
    Name = "Misc",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

-- NoClip toggle
miscTab:AddToggle({
    Name = "No Clip",
    Default = false,
    Callback = function(val)
        _G.FyySettings.Noclip = val
    end
})

-- Infinite Jump
miscTab:AddToggle({
    Name = "Infinite Jump",
    Default = false,
    Callback = function(val)
        _G.FyySettings.InfiniteJump = val
    end
})

-- Anti AFK button
miscTab:AddButton({
    Name = "Enable Anti AFK",
    Callback = function()
        spawn(function()
            local vu = game:GetService("VirtualUser")
            LocalPlayer.Idled:Connect(function()
                vu:Button2Down(Vector2.new(0,0),workspace.CurrentCamera.CFrame)
                wait(1)
                vu:Button2Up(Vector2.new(0,0),workspace.CurrentCamera.CFrame)
            end)
        end)
    end
})

-- Hide name
miscTab:AddButton({
    Name = "Hide Name",
    Callback = function()
        local _, char = getHumanoidChar()
        if char and char:FindFirstChild("Head") then
            for _, gui in pairs(char.Head:GetChildren()) do
                if gui:IsA("BillboardGui") or gui:IsA("SurfaceGui") then
                    gui:Destroy()
                end
            end
        end
    end
})

-- Floating button image ID input
miscTab:AddParagraph("Floating Button", "Masukkan Asset ID Decal (contoh: rbxassetid://12345678) untuk mengganti gambar floating button.")

local assetBox = miscTab:AddTextbox({
    Name = "Float Asset ID",
    Default = "",
    TextDisappear = false,
    Callback = function(txt)
        _G.FyySettings.FloatAssetId = txt
        if txt and txt ~= "" then
            pcall(function()
                floatBtn.Image = txt
            end)
        end
    end
})

-- Button to show float now
miscTab:AddButton({
    Name = "Show Floating Button",
    Callback = function()
        ShowFloat()
    end
})

-- ===== Hide/Minimize behavior =====
-- OrionLib doesn't expose Minimize callback directly; create a small hack:
-- We will override OrionLib:Init to track visibility but rely on user pressing Orion's minimize if available.
-- Simpler: add a "Minimize to Float" button in GUI to simulate minimize.

mainTab:AddButton({
    Name = "Minimize to Float",
    Callback = function()
        OrionLib:Hide() -- call Orion's hide
        ShowFloat()
    end
})

-- ===== Fly Implementation (self-contained, mobile friendly) =====
do
    local flyConn
    local function startFly()
        flyConn = RunService.RenderStepped:Connect(function(dt)
            if not _G.FyySettings.FlyEnabled then return end
            local hum, char = getHumanoidChar()
            if not hum or not char then return end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end

            local move = hum.MoveDirection -- vector from analog / WASD
            local cam = workspace.CurrentCamera
            local camCFrame = cam and cam.CFrame or CFrame.new()
            local dir = Vector3.new(0,0,0)

            -- horizontal from move direction relative to camera
            if move.Magnitude > 0 then
                local worldMove = camCFrame:VectorToWorldSpace(move)
                dir = dir + Vector3.new(worldMove.X, 0, worldMove.Z)
            end

            -- vertical control: if humanoid.Jump is true (player pressed jump), ascend
            if hum and hum.Jump then
                dir = dir + Vector3.new(0, 1, 0)
            end
            -- also allow descend via crouch Key (LeftControl) on keyboard
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                dir = dir - Vector3.new(0, 1, 0)
            end

            if dir.Magnitude > 0 then
                local speed = _G.FyySettings.FlySpeed or 50
                local newCFrame = hrp.CFrame + (dir.Unit * speed * dt)
                -- preserve orientation (optional)
                hrp.CFrame = newCFrame
            end
        end)
        connections[#connections+1] = flyConn
    end

    local function stopFly()
        -- Nothing special besides toggling flag; connection persists but respects flag
    end

    -- Monitor toggle changes
    connections[#connections+1] = RunService.Heartbeat:Connect(function()
        if _G.FyySettings.FlyEnabled then
            -- ensure platformstand on to avoid physics interfering
            local hum, char = getHumanoidChar()
            if hum and char then
                pcall(function()
                    hum.PlatformStand = true
                end)
            end
        else
            local hum, char = getHumanoidChar()
            if hum and char then
                pcall(function()
                    hum.PlatformStand = false
                end)
            end
        end
    end)

    -- Start fly worker
    startFly()
end

-- ===== NoClip implementation =====
connections[#connections+1] = RunService.Stepped:Connect(function()
    if _G.FyySettings.Noclip then
        local _, char = getHumanoidChar()
        if char then
            for _, v in pairs(char:GetChildren()) do
                if v:IsA("BasePart") then
                    v.CanCollide = false
                end
            end
        end
    end
end)

-- ===== Infinite Jump implementation =====
connections[#connections+1] = UserInputService.JumpRequest:Connect(function()
    if _G.FyySettings.InfiniteJump then
        local hum = getHumanoidChar()
        if hum then
            local humanoid = hum
            if typeof(humanoid) == "Instance" then
                pcall(function()
                    humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                end)
            end
        end
    end
end)

-- ===== Invisible/Clean on respawn =====
-- Re-apply settings when character respawns
LocalPlayer.CharacterAdded:Connect(function(char)
    wait(0.5)
    if _G.FyySettings.Invisible then
        for _, part in pairs(char:GetChildren()) do
            if part:IsA("BasePart") then
                pcall(function() part.Transparency = 1 end)
            end
            if part:IsA("Decal") or part:IsA("Texture") then
                pcall(function() part.Transparency = 1 end)
            end
        end
    end
    if _G.FyySettings.Godmode then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                hum.MaxHealth = math.huge
                hum.Health = hum.MaxHealth
            end)
        end
    end
end)

-- ===== Clean up when script removed (best effort) =====
-- Provide a destroy button to stop everything
mainTab:AddButton({
    Name = "Destroy Fyy (cleanup)",
    Callback = function()
        DisconnectAll()
        -- reset hum properties
        local hum, char = getHumanoidChar()
        if hum then
            pcall(function()
                hum.PlatformStand = false
                if hum.MaxHealth == math.huge then
                    hum.MaxHealth = 100
                    hum.Health = 100
                end
            end)
        end
        -- remove gui
        pcall(function()
            OrionLib:Hide()
            screenGui:Destroy()
        end)
    end
})

-- Initialize Orion UI
OrionLib:Init()

-- If float asset is set from previous config, apply
if _G.FyySettings.FloatAssetId and _G.FyySettings.FloatAssetId ~= "" then
    pcall(function() floatBtn.Image = _G.FyySettings.FloatAssetId end)
end

-- By default, show UI and hide float until user minimizes with the provided button
HideFloat()

-- End of script
