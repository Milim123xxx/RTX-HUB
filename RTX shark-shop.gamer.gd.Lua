local Lighting = game:GetService("Lighting")

-- เคลียร์เอฟเฟกต์เดิม
for _,v in pairs(Lighting:GetChildren()) do
	if v:IsA("PostEffect") then v:Destroy() end
end

Lighting.Technology = Enum.Technology.Future
Lighting.GlobalShadows = true
Lighting.EnvironmentDiffuseScale = 1
Lighting.EnvironmentSpecularScale = 1
Lighting.Brightness = 1.8
Lighting.ClockTime = 16
Lighting.GeographicLatitude = 85
Lighting.OutdoorAmbient = Color3.fromRGB(130,130,140)
Lighting.Ambient = Color3.fromRGB(100,100,110)
Lighting.ColorShift_Top = Color3.fromRGB(230,230,240)
Lighting.ColorShift_Bottom = Color3.fromRGB(80,80,90)
Lighting.FogEnd = 999999 -- ❌ ปิดหมอกขาวที่บังจอ
Lighting.FogStart = 0
Lighting.FogColor = Color3.fromRGB(255,255,255)

-- 🌤️ Sky ครึ้มมีแดดลอด
if Lighting:FindFirstChild("Sky") then Lighting.Sky:Destroy() end
local sky = Instance.new("Sky")
sky.SkyboxBk = "rbxassetid://600830446"
sky.SkyboxDn = "rbxassetid://600831635"
sky.SkyboxFt = "rbxassetid://600832720"
sky.SkyboxLf = "rbxassetid://600886090"
sky.SkyboxRt = "rbxassetid://600833862"
sky.SkyboxUp = "rbxassetid://600835177"
sky.SunAngularSize = 10
sky.SunTextureId = "rbxassetid://18922764"
sky.MoonTextureId = "rbxassetid://6444320596"
sky.Parent = Lighting

-- 🎨 Color tone แบบภาพยนตร์หลังฝนตก
local color = Instance.new("ColorCorrectionEffect", Lighting)
color.TintColor = Color3.fromRGB(240,245,255)
color.Saturation = -0.05
color.Contrast = 0.25
color.Brightness = 0.05
color.Parent = Lighting

-- 💡 แสงนุ่ม ไม่แสบตา
local bloom = Instance.new("BloomEffect", Lighting)
bloom.Intensity = 0.25
bloom.Size = 30
bloom.Threshold = 0.85
bloom.Parent = Lighting

-- ☀️ SunRays นุ่ม
local sun = Instance.new("SunRaysEffect", Lighting)
sun.Intensity = 0.12
sun.Spread = 0.9
sun.Parent = Lighting

-- 🌫️ Depth of Field (เบลอระยะไกลเล็กน้อย)
local depth = Instance.new("DepthOfFieldEffect", Lighting)
depth.InFocusRadius = 30
depth.FocusDistance = 25
depth.FarIntensity = 0.07
depth.Parent = Lighting

-- 💧 พื้นสะท้อนน้ำแบบหลังฝน
for _, part in pairs(workspace:GetDescendants()) do
	if part:IsA("BasePart") then
		if part.Material == Enum.Material.SmoothPlastic or part.Material == Enum.Material.Metal then
			part.Reflectance = 0.3
			part.Color = part.Color:Lerp(Color3.fromRGB(90,90,100), 0.1)
		end
	end
end

-- 👣 เอฟเฟกต์น้ำกระเด็นตอนเดิน
local Players = game:GetService("Players")

local function onCharacterAdded(char)
	local root = char:WaitForChild("HumanoidRootPart", 10)
	if not root then return end

	local splash = Instance.new("ParticleEmitter")
	splash.Texture = "rbxassetid://4844363385"
	splash.Lifetime = NumberRange.new(0.25,0.4)
	splash.Speed = NumberRange.new(1.5,2)
	splash.Rate = 0
	splash.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0)})
	splash.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)})
	splash.Color = ColorSequence.new(Color3.fromRGB(180,220,255))
	splash.VelocitySpread = 90
	splash.Parent = root

	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Running:Connect(function(speed)
			if speed > 1 then splash:Emit(5) end
		end)
	end
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(onCharacterAdded)
end)

for _,player in pairs(Players:GetPlayers()) do
	if player.Character then onCharacterAdded(player.Character) end
end

-- 🌈 เอฟเฟกต์แสงสะท้อนพื้น (เลียนแบบ puddle shader)
task.spawn(function()
	while task.wait(0.05) do
		local time = tick()
		bloom.Intensity = 0.22 + math.sin(time * 0.5) * 0.03
		color.Contrast = 0.23 + math.sin(time * 0.3) * 0.02
	end
end)
