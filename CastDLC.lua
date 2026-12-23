--[[
	CastDLC — ПК-версия (Roblox)
	Версия: 1.2.2
	Без экранных кнопок и мобильных элементов: меню на Insert.
	Погода и молнии, чамсы, ноуклип с полётом и T-позой, видимый аим,
	зимний оверлей, клик-варп с 3D-рамкой, Dynamic Island и Target HUD,
	аура, искры, свечение, ESP игроков, атмосфера, цветокор,
	виньетка, графика, фрикам, HUD и свои бинды.
	Режимы HUD: STANDARD и DAHOOD (патроны, HP/броня, прицел, перезарядка).

	Запуск: вставить целиком в executor / LocalScript и выполнить.
	Управление:
		Insert — открыть / закрыть меню (бинды настраиваются во вкладке БИНДЫ)
		Кнопка «СБРОСИТЬ ВСЁ» — вернуть всё как было

	Безопасный старт: при загрузке НЕ трогаются Workspace, Lighting и персонаж.
	Все эффекты создаются лениво, только когда включены в меню.
	Весь код обёрнут в xpcall — при ошибке покажется красный экран с текстом.

	Большие блоки (визуал, меню, хвост) вынесены в отдельные функции:
	у Roblox лимит 200 локальных переменных на функцию, и без этого
	скрипт падал с «Out of local registers ... exceeded limit 200».
]]

-- ===================== ЭКРАН ОШИБКИ =====================
-- Определён ДО основного кода, чтобы поймать любую ошибку скрипта
-- и показать её текстом, а не молча уронить всё.

local function showErrorScreen(message)
	local okAll = pcall(function()
		local players = game:GetService("Players")
		local plr = players.LocalPlayer
		if not plr then
			error("no LocalPlayer")
		end

		local pg = plr:FindFirstChildOfClass("PlayerGui")
		if not pg then
			error("no PlayerGui")
		end

		local screen = Instance.new("ScreenGui")
		screen.Name = "GTCVisualsError"
		screen.ResetOnSpawn = false
		screen.DisplayOrder = 2000
		screen.Parent = pg

		local frame = Instance.new("Frame")
		frame.Size = UDim2.new(0, 560, 0, 260)
		frame.Position = UDim2.new(0.5, -280, 0.5, -130)
		frame.BackgroundColor3 = Color3.fromRGB(22, 12, 16)
		frame.BorderSizePixel = 0
		frame.Parent = screen

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 12)
		corner.Parent = frame

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(255, 110, 110)
		stroke.Thickness = 1
		stroke.Transparency = 0.2
		stroke.Parent = frame

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -32, 0, 30)
		title.Position = UDim2.fromOffset(16, 12)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBold
		title.TextSize = 15
		title.TextColor3 = Color3.fromRGB(255, 150, 150)
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Text = "GTC VISUALS — ошибка скрипта"
		title.Parent = frame

		local body = Instance.new("TextLabel")
		body.Size = UDim2.new(1, -32, 1, -70)
		body.Position = UDim2.fromOffset(16, 46)
		body.BackgroundTransparency = 1
		body.Font = Enum.Font.Code
		body.TextSize = 12
		body.TextColor3 = Color3.fromRGB(255, 225, 225)
		body.TextWrapped = true
		body.TextXAlignment = Enum.TextXAlignment.Left
		body.TextYAlignment = Enum.TextYAlignment.Top
		body.Text = tostring(message)
		body.Parent = frame

		task.delay(45, function()
			screen:Destroy()
		end)
	end)

	if not okAll then
		warn("[GTC VISUALS] " .. tostring(message))
	end
end

-- ===================== ОСНОВНОЙ КОД (под защитой) =====================

local okMain, mainErr = xpcall(function()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- Телефон/планшет: настоящей мыши нет. Этот флаг включает мобильные
-- элементы (экранные кнопки биндов) и отключает ПК-зависимые штуки.
local IS_TOUCH = false
pcall(function()
	IS_TOUCH = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
end)
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

-- Безопасный старт: на загрузке ничего не трогаем (ни Workspace, ни Lighting,
-- ни персонажа). Все эффекты включаются вручную в меню.
-- Если игра всё равно падает — дело не в эффектах.
local SAFE_START = true

-- Трассировка запуска. Если клиент вылетает при старте, в консоли раннера
-- останется последняя пройденная стадия — по ней видно, где именно падает.
-- Когда всё стабильно — можно поставить false, чтобы не спамить.
local DEBUG_BOOT = false
local function boot(stage)
	if DEBUG_BOOT then
		print("[GTC BOOT] " .. stage)
	end
end

boot("старт")

local player = Players.LocalPlayer
local waited = 0
while not player and waited < 15 do
	task.wait(0.2)
	waited = waited + 0.2
	player = Players.LocalPlayer
end
if not player then
	error("не дождался LocalPlayer")
end

local playerGui = player:WaitForChild("PlayerGui", 20)
if not playerGui then
	error("не дождался PlayerGui")
end

boot("игрок и PlayerGui готовы")

-- ===================== СТИЛЬ =====================

-- тёмная тема меню: почти чёрный фон и холодный белый акцент
local ACCENT = Color3.fromRGB(240, 244, 252)
local ACCENT2 = Color3.fromRGB(255, 208, 132)
local ACCENT_SOFT = Color3.fromRGB(236, 240, 248)
local BG = Color3.fromRGB(6, 6, 10)
local PANEL = Color3.fromRGB(11, 11, 17)
local ROW_BG = Color3.fromRGB(19, 19, 27)
local TEXT = Color3.fromRGB(240, 242, 248)
local DIM = Color3.fromRGB(146, 150, 166)
local TRACK_OFF = Color3.fromRGB(42, 42, 52)
local DANGER = Color3.fromRGB(255, 106, 138)
local CARD_W = 820
local CARD_H = 520

local initialClockTime = Lighting.ClockTime

-- ===================== СОСТОЯНИЕ =====================

local S = {
	rain = not SAFE_START,
	rainRate = 500,
	snow = false,
	chams = not SAFE_START,
	faceCam = false,
	freezeAnim = false,
	esp = false,
	espRange = 3000,
	espTags = true,
	espBox = true,
	espSkeleton = true,
	espHealth = true,
	espBox3d = true,
	espHeadCircle = true,
	espTeam = false,
	noclip = false,
	aim = false,
	aimSmooth = 14,
	aimPredict = 0,
	aimPriority = "angle",
	aimAlways = false,
	aimTrigger = false,
	aimTurnChar = false,
	aimFov = 120,
	aimDistance = 600,
	aimParts = {
		Head = true,
		UpperTorso = true,
		Torso = true,
		LowerTorso = true,
		HumanoidRootPart = true,
	},
	aimWallCheck = true,
	aimNpc = true,
	aimForceCam = false,
	-- invisible: тело далеко, камера летает (локальную прозрачность убрали)
	invisFar = true,
	-- старый байпасс без "анти-телепорта": держит позицию только когда сам включён,
	-- а репорты глушит через __namecall (этот режим снова включён по умолчанию)
	bypass = false,
	-- новый анти-телепорт по умолчанию выключен: он откатывал полёт и мешал
	bypassAnchor = false,
	-- 0 = авто по скорости; >0 = ручной порог в студах
	bypassThreshold = 0,
	-- старый рабочий режим: глушить античит-репорты через __namecall (включён)
	bypassReports = true,
	-- HUD байпасса справа сверху
	bypassHud = true,
	-- показывать «серверную» точку: где персонаж был до полёта/ноуклипа
	bypassServerBox = false,
	-- метка своего телепорта (клик-варп), чтобы байпасс его не откатывал
	selfWarpAt = 0,
	-- авто-перезапуск после «Перезайти»/«Новый сервер»
	autoReload = true,
	selfUrl = "",
	walkEnabled = false,
	jumpEnabled = false,
	walkSpeed = 16,
	jumpPower = 50,
	winter = false,
	clickWarp = false,
	warpColor = Color3.fromRGB(150, 216, 255),
	emoteId = "",
	targetHud = true,
	menuOpen = true,
	drawFov = true,
	aimHighlight = true,
	ring = false,
	scanlines = false,
	screenSnow = false,
	antiAfk = false,
	flySpeed = 60,
	capturing = nil,
	binds = nil,
	-- экранные кнопки биндов: на телефоне по умолчанию включены
	mobileBinds = IS_TOUCH,
	bindPos = {},
	sparks = false,
	vignette = false,
	vignetteStrength = 0.55,
	grade = false,
	gradeSat = 0,
	gradeContrast = 0,
	gradeBri = 0,
	gradeTint = Color3.fromRGB(255, 255, 255),
	uiGlow = true,
	lightning = false,
	charGlow = false,
	tpose = false,
	tposeGhost = true,
	-- принудительно рисовать T-позу копиями рук (для игр, где моторы игнорируются)
	tposeForceGhost = false,
	-- пользовательские настройки ноуклипа
	tposeEnabled = true,
	rmbUnfreeze = true,
	rmbUnfreezeActive = false,
	flyVel = nil,
	flyPos = nil,
	rig = "?",
	armAngle = 88,
	atmos = not SAFE_START,
	fullbright = false,
	bloom = not SAFE_START,
	bloomIntensity = 0.6,
	blur = 0,
	fov = 70,
	-- скин-ченджер / анимации
	skinName = "",
	animWalkId = "",
	aura = false,
	charSnow = false,
	goldTrail = false,
	freecam = false,
	freecamSpeed = 60,
	clockTime = initialClockTime,
	mode = "standard",
	ammo = true,
	crosshair = false,
	health = true,
	weaponName = true,
	reload = true,
}

local refreshers = {}

-- ===================== ЧИСТКА СТАРОГО ЗАПУСКА =====================

local function safeFind(parent, name)
	local ok, result = pcall(function()
		return parent:FindFirstChild(name)
	end)
	if ok then
		return result
	end
	return nil
end

local oldGui = safeFind(playerGui, "GTCVisuals")
if oldGui then
	oldGui:Destroy()
end

-- остатки ауры на персонаже от прошлого запуска: орбы и кольцо живут
-- в персонаже, а не в PlayerGui, поэтому их надо снести отдельно
local oldAuraChar = player.Character
if oldAuraChar then
	for _, d in ipairs(oldAuraChar:GetDescendants()) do
		local n = d.Name
		if n == "CastAura" or n == "CastAuraOrb" or n == "CastAuraSpark"
			or n == "CastAuraFx" or n == "CastAuraLight" or n == "GTC_Aura" then
			pcall(function()
				d:Destroy()
			end)
		end
	end
end

-- папка ауры теперь живёт в Workspace: убираем её от прошлого запуска
local oldAuraFolder = Workspace:FindFirstChild("CastAura")
if oldAuraFolder then
	pcall(function()
		oldAuraFolder:Destroy()
	end)
end

-- остатки прошлого запуска: HUD, фрикам, виньетка, вспышки, загрузка
for _, name in ipairs({
	"GTCVisualsHud",
	"GTCVisualsHood",
	"GTCFreecam",
	"GTCVignette",
	"GTCFlash",
	"GTCLoading",
	"GTC_RigProbe",
	"CastSnow",
	"CastScan",
	"CastFov",
	"CastAimTarget",
	"CastWinter",
	"CastClickWarpCross",
}) do
	local old = safeFind(playerGui, name)
	if old then
		pcall(function()
			old:Destroy()
		end)
	end
end

local oldWeather = safeFind(Workspace, "GTC_Weather")
if oldWeather then
	oldWeather:Destroy()
end

local oldRing = safeFind(Workspace, "CastRing")
if oldRing then
	pcall(function()
		oldRing:Destroy()
	end)
end

-- маркер «серверной» позиции от прошлого запуска
local oldServerAnchor = safeFind(Workspace, "GTC_ServerAnchor")
if oldServerAnchor then
	pcall(function()
		oldServerAnchor:Destroy()
	end)
end

-- ===================== ПОГОДА =====================

-- Всё создаётся только когда дождь/снег реально включили.
local weatherFolder = nil
local skyPart = nil
local rain = nil
local snow = nil

-- эмиттеры могли снести вместе с папкой: ресет плейса, чужая погода,
-- очистка мира. Раньше здесь стояло «return, если rain есть» — после такого
-- сноса погода ломалась навсегда: ссылка жива, а объекта в мире уже нет.
local weatherOn = { rain = nil, snow = nil, rate = nil }

local function ensureWeather()
	if rain and skyPart and rain.Parent and skyPart.Parent then
		return
	end

	rain = nil
	snow = nil
	skyPart = nil
	weatherOn.rain = nil
	weatherOn.snow = nil
	weatherOn.rate = nil

	local stale = safeFind(Workspace, "GTC_Weather")
	if stale then
		pcall(function()
			stale:Destroy()
		end)
	end

	weatherFolder = Instance.new("Folder")
	weatherFolder.Name = "GTC_Weather"
	weatherFolder.Parent = Workspace

	skyPart = Instance.new("Part")
	skyPart.Name = "WeatherEmitter"
	skyPart.Anchored = true
	skyPart.CanCollide = false
	skyPart.CanQuery = false
	skyPart.CanTouch = false
	skyPart.CastShadow = false
	skyPart.Transparency = 1
	skyPart.Size = Vector3.new(180, 1, 180)
	skyPart.Parent = weatherFolder

	rain = Instance.new("ParticleEmitter")
	rain.Name = "Rain"
	rain.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	rain.Color = ColorSequence.new(Color3.fromRGB(175, 212, 255))
	rain.LightEmission = 0.35
	rain.LightInfluence = 0.4
	rain.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.14),
		NumberSequenceKeypoint.new(1, 0.05),
	})
	rain.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(0.8, 0.55),
		NumberSequenceKeypoint.new(1, 0.9),
	})
	rain.Lifetime = NumberRange.new(0.8, 1.3)
	rain.Speed = NumberRange.new(0, 0)
	rain.Acceleration = Vector3.new(0, -170, 0)
	rain.SpreadAngle = Vector2.new(2, 2)
	rain.EmissionDirection = Enum.NormalId.Bottom
	rain.Parent = skyPart

	snow = Instance.new("ParticleEmitter")
	snow.Name = "Snow"
	snow.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	snow.Color = ColorSequence.new(Color3.fromRGB(240, 248, 255))
	snow.LightEmission = 0.2
	snow.LightInfluence = 0.6
	snow.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(1, 0.15),
	})
	snow.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 0.85),
	})
	snow.Lifetime = NumberRange.new(3, 5)
	snow.Rate = 260
	snow.Speed = NumberRange.new(0.4, 1.6)
	snow.SpreadAngle = Vector2.new(6, 6)
	snow.Acceleration = Vector3.new(0, -28, 0)
	snow.EmissionDirection = Enum.NormalId.Bottom
	snow.Parent = skyPart
end

-- что уже записано в партиклы: лишние записи каждый кадр заставляют
-- перезапускать эмиттеры и стоят времени

local function updateWeather()
	-- ссылки могли остаться от снесённых эмиттеров: обращение к свойствам
	-- уничтоженного Instance бросает ошибку прямо в кадровом цикле
	if rain and not rain.Parent then
		rain = nil
		weatherOn.rain = nil
	end
	if snow and not snow.Parent then
		snow = nil
		weatherOn.snow = nil
	end
	if skyPart and not skyPart.Parent then
		skyPart = nil
	end

	if not (S.rain or S.snow) then
		if rain and weatherOn.rain ~= false then
			weatherOn.rain = false
			rain.Enabled = false
		end
		if snow and weatherOn.snow ~= false then
			weatherOn.snow = false
			snow.Enabled = false
		end
		return
	end

	ensureWeather()

	local cam = Workspace.CurrentCamera
	if cam and skyPart then
		skyPart.CFrame = CFrame.new(cam.CFrame.Position + Vector3.new(0, 34, 0))
	end

	if weatherOn.rain ~= S.rain then
		weatherOn.rain = S.rain
		rain.Enabled = S.rain
	end

	if weatherOn.snow ~= S.snow then
		weatherOn.snow = S.snow
		snow.Enabled = S.snow
	end

	if weatherOn.rate ~= S.rainRate then
		weatherOn.rate = S.rainRate
		rain.Rate = S.rainRate
	end
end

-- ===================== ЧАМСЫ =====================

local highlight = nil

local function refreshChams()
	if highlight then
		highlight:Destroy()
		highlight = nil
	end

	local char = player.Character
	if not (S.chams and char) then
		return
	end

	highlight = Instance.new("Highlight")
	highlight.Name = "GTC_Chams"
	highlight.Adornee = char
	highlight.FillColor = ACCENT
	highlight.OutlineColor = ACCENT_SOFT
	highlight.FillTransparency = 0.62
	highlight.OutlineTransparency = 0
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = char
end

-- ===================== T-ПОЗА (только локально) =====================
--
-- Работает только копиями рук: настоящие руки прячем, рядом рисуем их клоны
-- в T-позе. Копии создаются на клиенте, другие игроки T-позу НЕ видят.
-- HumanoidRootPart и физика персонажа не трогаются.
--
-- Моторы (Motor6D) не используются вообще: в Brookhaven-ригах их просто нет
-- (руки держатся на BallSocketConstraint/AnimationConstraint), а запись в них
-- каждый кадр раскручивает модель.
--
-- Копии кладутся в Camera, а не в Workspace, и из них вычищаются все
-- Constraint'ы — иначе клон остаётся физической связкой с настоящим торсом
-- и тянет персонажа за собой (это и выглядело как «вентилятор»).

local tposeStatus = nil
local tposeDiag = nil
local lastStatusText = ""
local lastDiagKey = ""
local lastStatusKey = nil
local lastStatusRig = nil

local arms = nil      -- моторный вариант
local body = nil      -- мотор корпуса (HumanoidRootPart -> Torso)
local ghost = nil     -- запасной вариант: локальные копии рук
local retryAt = 0

local function normName(part)
	if not part then
		return ""
	end
	local n = part.Name:lower()
	return (n:gsub("%s", ""))
end

-- Свой обход дерева: GetDescendants() в некоторых раннерах ведёт себя странно
-- (в Brookhaven вернул 0 моторов при живом персонаже).
local function collectDescendants(root)
	local out = {}
	local stack = { root }
	local guard = 0

	while #stack > 0 and guard < 8000 do
		guard = guard + 1
		local node = table.remove(stack)

		for _, child in ipairs(node:GetChildren()) do
			table.insert(out, child)
			table.insert(stack, child)
		end
	end

	return out
end

local function isMotor(d)
	return d.ClassName == "Motor6D"
end

local function detectRig(char)
	if char:FindFirstChild("UpperTorso") or char:FindFirstChild("LowerTorso") then
		return "R15"
	end
	return "R6"
end

local function torsoPart(char)
	return char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("Torso")
		or char:FindFirstChild("LowerTorso")
end

-- Части руки от плеча к кисти: R6 — одна часть, R15 — три.
local function findArmParts(char)
	local function pick(names)
		local out = {}
		local seen = {}

		for _, name in ipairs(names) do
			local p = char:FindFirstChild(name)
			if p and p:IsA("BasePart") and not seen[p] then
				seen[p] = true
				table.insert(out, p)
			end
		end

		return out
	end

	local right = pick({
		"RightUpperArm", "Right Arm",
		"RightLowerArm",
		"RightHand",
	})

	local left = pick({
		"LeftUpperArm", "Left Arm",
		"LeftLowerArm",
		"LeftHand",
	})

	return right, left
end

-- мотор, который двигает конкретную часть (плечо/локоть/кисть).
-- Важно: сначала ищем мотор с Part1 == part (он и вращает эту часть),
-- иначе для R15 можно случайно взять локоть вместо плеча.
local function motorFor(part, all)
	if not part then
		return nil
	end

	for _, d in ipairs(part:GetChildren()) do
		if isMotor(d) and d.Part1 == part then
			return d
		end
	end
	for _, d in ipairs(all) do
		if isMotor(d) and d.Part1 == part then
			return d
		end
	end

	for _, d in ipairs(part:GetChildren()) do
		if isMotor(d) and d.Part0 == part then
			return d
		end
	end
	for _, d in ipairs(all) do
		if isMotor(d) and d.Part0 == part then
			return d
		end
	end

	return nil
end

local function collectArms(char)
	arms = nil
	if not char then
		return
	end

	S.rig = detectRig(char)

	local rightParts, leftParts = findArmParts(char)
	local all = collectDescendants(char)

	local right = motorFor(rightParts[1], all)
	local left = motorFor(leftParts[1], all)

	-- 1) по имени мотора
	if not right then
		local m = char:FindFirstChild("RightShoulder", true)
		if m and isMotor(m) then
			right = m
		end
	end
	if not left then
		local m = char:FindFirstChild("LeftShoulder", true)
		if m and isMotor(m) then
			left = m
		end
	end

	-- 2) по имени детали, которую двигает мотор
	local function scan(side, wantUpper)
		local best = nil

		for _, d in ipairs(all) do
			if isMotor(d) and d.Part1 then
				local n = normName(d.Part1)
				local isArm = n:find("upperarm", 1, true) ~= nil
					or n:find("lowerarm", 1, true) ~= nil
					or n:find("shoulder", 1, true) ~= nil
					or n == side .. "arm"

				if n:find(side, 1, true) and isArm then
					local upper = n:find("upper", 1, true) ~= nil
						or n:find("shoulder", 1, true) ~= nil
						or n == side .. "arm"

					if not wantUpper or upper then
						best = d
						if upper then
							break
						end
					end
				end
			end
		end

		return best
	end

	if not right then right = scan("right", true) end
	if not left then left = scan("left", true) end
	if not right then right = scan("right", false) end
	if not left then left = scan("left", false) end

	if not (right and left) then
		return
	end
	if not (right.Part0 and right.Part1 and left.Part0 and left.Part1) then
		return
	end

	-- моторы локтей и кистей: обнуляем им Transform, чтобы анимация не сгибала руки
	local extra = {}
	for _, d in ipairs(all) do
		if isMotor(d) and d.Part1 and d ~= right and d ~= left then
			local n = normName(d.Part1)
			if n:find("lowerarm", 1, true) or n:find("hand", 1, true) then
				table.insert(extra, d)
			end
		end
	end

	arms = {
		right = right,
		left = left,
		rightC0 = right.C0,
		leftC0 = left.C0,
		rightC1 = right.C1,
		leftC1 = left.C1,
		extra = extra,
	}
end

-- мотор между HumanoidRootPart и телом — через него крутим корпус к камере
local function collectBody(char)
	body = nil
	if not char then
		return
	end

	for _, d in ipairs(collectDescendants(char)) do
		if isMotor(d) and d.Part0 and d.Part1 then
			if d.Part0.Name == "HumanoidRootPart" then
				local n = normName(d.Part1)
				if n == "torso" or n == "lowertorso" then
					body = { joint = d, baseC0 = d.C0 }
					return
				end
			end
		end
	end
end

-- что вообще есть внутри персонажа — для диагностики
local function jointDump(char)
	local all = collectDescendants(char)
	local counts = {}
	local order = {}

	for _, d in ipairs(all) do
		local cls = d.ClassName
		if not counts[cls] then
			counts[cls] = 0
			table.insert(order, cls)
		end
		counts[cls] = counts[cls] + 1
	end

	local parts = 0
	for _, d in ipairs(char:GetChildren()) do
		if d:IsA("BasePart") then
			parts = parts + 1
		end
	end

	table.sort(order, function(a, b)
		return counts[a] > counts[b]
	end)

	local bits = {}
	for i = 1, math.min(#order, 6) do
		local cls = order[i]
		table.insert(bits, cls .. " " .. tostring(counts[cls]))
	end

	local lines = {
		char.Name .. " · частей " .. tostring(parts) .. " · Motor6D " .. tostring(counts["Motor6D"] or 0),
		table.concat(bits, " · "),
	}

	local arm = char:FindFirstChild("RightUpperArm") or char:FindFirstChild("Right Arm")
	if arm then
		local inner = {}
		for _, d in ipairs(arm:GetChildren()) do
			table.insert(inner, d.Name .. " (" .. d.ClassName .. ")")
		end
		table.insert(lines, "RUA: " .. table.concat(inner, ", "))
	end

	return table.concat(lines, "\n")
end

-- ===== запасной вариант: локальные копии рук =====

-- Копии рук не должны участвовать в физике вообще. Даже если CanCollide
-- почему-то не применится, отдельная группа столкновений не даст им
-- толкнуть персонажа.
local ghostCollisionGroup = false

local function ensureGhostCollisionGroup()
	if ghostCollisionGroup then
		return ghostCollisionGroup
	end

	pcall(function()
		local ps = game:GetService("PhysicsService")
		ps:RegisterCollisionGroup("GTCGhost")
		ps:CollisionGroupSetCollidable("GTCGhost", "Default", false)
		ghostCollisionGroup = "GTCGhost"
	end)

	if not ghostCollisionGroup then
		pcall(function()
			local ps = game:GetService("PhysicsService")
			if ps:IsCollisionGroupRegistered("GTCGhost") then
				ghostCollisionGroup = "GTCGhost"
			end
		end)
	end

	if not ghostCollisionGroup then
		ghostCollisionGroup = nil
	end

	return ghostCollisionGroup
end

local function ghostDestroy()
	if not ghost then
		return
	end

	for _, item in ipairs(ghost.parts) do
		local real = item.real
		if real and real.Parent then
			pcall(function()
				real.LocalTransparencyModifier = 0
				real.Transparency = item.origTransparency or 0
			end)
		end
	end

	if ghost.folder then
		pcall(function()
			ghost.folder:Destroy()
		end)
	end

	ghost = nil
end

local function ghostCreate(char)
	ghostDestroy()
	if not char then
		return
	end

	S.rig = detectRig(char)

	local rightParts, leftParts = findArmParts(char)
	if #rightParts == 0 and #leftParts == 0 then
		return
	end

	local torso = torsoPart(char)
	if not torso then
		return
	end

	-- плечевые моторы: Part0.CFrame * C0 — настоящая точка плеча.
	-- Для R6 это край торса, вокруг него рука и должна поворачиваться.
	local jointByPart = {}

	for _, d in ipairs(collectDescendants(char)) do
		if isMotor(d) and d.Part1 then
			jointByPart[d.Part1] = d
		end
	end

	local folder = Instance.new("Folder")
	folder.Name = "GTC_TPoseGhost"

	local g = {
		char = char,
		folder = folder,
		torso = torso,
		parts = {},
		right = {},
		left = {},
	}

	local function add(list, src)
		-- Берём визуальную копию настоящей руки, чтобы в T-позе она выглядела
		-- ровно как сама рука (та же модель/текстура), а не серый брусок.
		-- Копия живёт только на клиенте и не репликуется.
		local c = nil

		local okClone, cloned = pcall(function()
			return src:Clone()
		end)

		if okClone and cloned and cloned:IsA("BasePart") then
			c = cloned
			c.Name = "GTC_" .. src.Name

			-- ГЛАВНОЕ, из-за чего персонажа крутило как вентилятор:
			-- копия руки тащит на себе BallSocketConstraint / AnimationConstraint /
			-- NoCollisionConstraint. Внутри такого шарнира Attachment0/1 указывают
			-- на НАСТОЯЩИЕ части тела, поэтому копия остаётся физической связкой с
			-- торсом. Анкоренная копия перетягивает персонажа на себя, и модель
			-- начинает вертеться вокруг неё. Вычищаем из копии всё, что умеет
			-- двигать физику, — остаются только меш и Attachment'ы для позы.
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("Constraint")
					or d:IsA("JointInstance")
					or d:IsA("BodyMover")
					or d:IsA("Script")
					or d:IsA("LocalScript")
				then
					pcall(function()
						d:Destroy()
					end)
				end
			end

			pcall(function()
				c.Anchored = true
				c.CanCollide = false
				c.CanTouch = false
				c.CanQuery = false
				c.Massless = true
				c.Transparency = src.Transparency
				c.LocalTransparencyModifier = 0
			end)
		end

		if not c then
			-- запасной вариант: простой Part того же размера
			c = Instance.new("Part")
			c.Name = "GTC_" .. src.Name
			pcall(function()
				c.Size = src.Size
				c.Color = src.Color
				c.Material = src.Material
			end)
			c.Anchored = true
			c.CanCollide = false
			c.CanTouch = false
			c.CanQuery = false
			c.Massless = true
			c.Transparency = 0
			c.LocalTransparencyModifier = 0
		end

		c.Parent = folder

		-- страховка: копия не должна участвовать в физике ни при каких условиях
		pcall(function()
			c.Anchored = true
			c.CanCollide = false
			c.CanQuery = false
			c.CanTouch = false
		end)

		local group = ensureGhostCollisionGroup()
		if group then
			pcall(function()
				c.CollisionGroup = group
			end)
		end

		local item = {
			real = src,
			clone = c,
			origTransparency = src.Transparency,
			joint = jointByPart[src],
		}
		table.insert(g.parts, item)
		table.insert(list, item)

		-- Прячем настоящую руку двумя способами сразу: LocalTransparencyModifier
		-- (клиентская прозрачность) и обычная Transparency. Некоторые игры
		-- каждый кадр сбрасывают модификатор, и тогда настоящая рука остаётся
		-- видимой рядом с копией.
		pcall(function()
			src.LocalTransparencyModifier = 1
			src.Transparency = 1
		end)
	end

	for _, src in ipairs(rightParts) do
		add(g.right, src)
	end
	for _, src in ipairs(leftParts) do
		add(g.left, src)
	end

	if #g.parts == 0 then
		folder:Destroy()
		return
	end

	-- Копии кладём в камеру, а не в Workspace: всё, что лежит вне Workspace,
	-- физика не видит вообще. Даже если внутри копии что-то осталось, оно
	-- не может ни толкнуть, ни раскрутить персонажа.
	local cam = Workspace.CurrentCamera
	if cam then
		pcall(function()
			folder.Parent = cam
		end)
	end

	if not folder.Parent then
		folder.Parent = Workspace
	end

	ghost = g
end

-- точка плеча: attachment "shoulder", если он есть, иначе верх руки.
-- Важно не взять локоть/кисть: у R15 в руке лежат все три аттачмента сразу.
--
-- Аттачменты кэшируются по части: GetChildren() каждый кадр для каждой части
-- руки — это новые таблицы и работа сборщику мусора. Имена аттачментов у рига
-- не меняются, поэтому кэш живёт столько же, сколько сама часть (слабые ключи).
local attCache = setmetatable({}, { __mode = "k" })

local function partAtts(part)
	local c = attCache[part]

	if c then
		return c
	end

	c = {}

	local shoulder = nil
	local fallback = nil

	for _, d in ipairs(part:GetChildren()) do
		if d.ClassName == "Attachment" then
			local n = d.Name:lower()

			if not c[n] then
				c[n] = d
			end

			if not shoulder and not fallback then
				if n:find("shoulder", 1, true) then
					shoulder = d
				elseif not n:find("elbow", 1, true)
					and not n:find("wrist", 1, true)
					and not n:find("hand", 1, true)
					and not n:find("grip", 1, true)
					and not n:find("tool", 1, true)
					and d.Position.Y >= 0
				then
					fallback = d
				end
			end
		end
	end

	c.__shoulder = shoulder or fallback
	attCache[part] = c

	return c
end

local function shoulderPoint(item, side, torso)
	local src = item.real
	local joint = item.joint

	-- Настоящая точка плеча — это стык мотора (Part0.CFrame * C0).
	-- Для R6 она лежит на краю торса, поэтому рука в T-позе примыкает к
	-- телу без щели. Раньше здесь брался аттачмент, и у R6 это оказывался
	-- RightGripAttachment на кисти: рука поворачивалась вокруг кисти и
	-- висела двумя досками в стороне от торса.
	if joint and joint.Part0 and joint.Part1 then
		local ok, point = pcall(function()
			return (joint.Part0.CFrame * joint.C0).Position
		end)

		if ok and point then
			return point
		end
	end

	local best = partAtts(src).__shoulder

	if best then
		return src.CFrame * best.CFrame.Position
	end

	-- Моторов нет (кастомный/скалированный R6): берём край торса на высоте
	-- плеча. Так рука всё равно начинается от тела, а не висит в воздухе.
	if torso and torso.Parent and src then
		local thickness = math.min(src.Size.X, src.Size.Z)
		local offset = CFrame.new(
			(side or 1) * torso.Size.X / 2,
			torso.Size.Y / 2 - thickness / 2,
			0
		)

		return (torso.CFrame * offset).Position
	end

	return (src.CFrame * CFrame.new(0, src.Size.Y / 2, 0)).Position
end

-- аттачменты R15: плечо → локоть → кисть
local START_KEY = { "shoulder", "elbow", "wrist" }
local END_KEY = { "elbow", "wrist", nil }

local function attachmentByName(part, key)
	if not key then
		return nil
	end

	local c = partAtts(part)
	local exact = c[key]

	if exact then
		return exact
	end

	local bestName = nil
	local bestAtt = nil

	for n, att in pairs(c) do
		if n ~= "__shoulder" and n:find(key, 1, true) then
			-- из нескольких подходящих берём самое короткое имя:
			-- "elbow" раньше, чем "elbowrigattachment"
			if not bestName or #n < #bestName then
				bestName = n
				bestAtt = att
			end
		end
	end

	return bestAtt
end

-- поворот, который переводит направление fromDir в toDir
local function rotationFromTo(fromDir, toDir)
	if fromDir.Magnitude < 0.001 or toDir.Magnitude < 0.001 then
		return nil
	end

	local d = math.clamp(fromDir.Unit:Dot(toDir.Unit), -1, 1)

	if d > 0.99999 then
		return CFrame.identity
	end

	if d < -0.99999 then
		local axis = fromDir:Cross(Vector3.new(0, 1, 0))
		if axis.Magnitude < 0.001 then
			axis = fromDir:Cross(Vector3.new(1, 0, 0))
		end
		if axis.Magnitude < 0.001 then
			return nil
		end
		return CFrame.fromAxisAngle(axis.Unit, math.pi)
	end

	local axis = fromDir:Cross(toDir)
	if axis.Magnitude < 0.001 then
		return CFrame.identity
	end

	return CFrame.fromAxisAngle(axis.Unit, math.acos(d))
end

-- одна часть руки: жёсткий поворот вокруг плеча (R6 и риги без аттачментов)
local function poseRigidItem(item, pivot, armDir)
	local src = item.real
	local clone = item.clone

	if not (src and src.Parent and clone and clone.Parent) then
		return
	end

	-- Ось руки берём по геометрии: от верха части к низу. Так неважно,
	-- куда смотрит local Y у конкретного рига (у R6 он может быть развёрнут).
	local top = (src.CFrame * CFrame.new(0, src.Size.Y / 2, 0)).Position
	local bottom = (src.CFrame * CFrame.new(0, -src.Size.Y / 2, 0)).Position
	local axis = bottom - top

	if axis.Magnitude < 0.001 then
		axis = -src.CFrame.UpVector
	end

	local R = rotationFromTo(axis, armDir)
	if not R then
		return
	end

	clone.CFrame = CFrame.new(pivot) * R * CFrame.new(-pivot) * src.CFrame

	if src.LocalTransparencyModifier ~= 1 then
		src.LocalTransparencyModifier = 1
	end
	if src.Transparency ~= 1 then
		src.Transparency = 1
	end
end

-- R6: ставим руку жёстко от края торса и не смотрим на текущую анимацию.
-- У R6 одна часть на руку, а моторы/аттачменты в разных играх стоят
-- по-разному (иногда плечом оказывается кисть). Поэтому считаем позу
-- целиком от торса: так рука всегда примыкает к телу.
local function poseR6Item(item, side, torso)
	local src = item.real
	local clone = item.clone

	if not (src and src.Parent and clone and clone.Parent and torso and torso.Parent) then
		return
	end

	local tcf = torso.CFrame
	local outward = tcf.RightVector * side
	local back = -tcf.LookVector
	local thickness = math.min(src.Size.X, src.Size.Z)

	local pivot = tcf * CFrame.new(
		side * torso.Size.X / 2,
		torso.Size.Y / 2 - thickness / 2,
		0
	)

	local center = pivot.Position + outward * (src.Size.Y / 2)
	local rot = CFrame.fromMatrix(Vector3.zero, outward:Cross(back), outward, back)

	clone.CFrame = CFrame.new(center) * rot

	if src.LocalTransparencyModifier ~= 1 then
		src.LocalTransparencyModifier = 1
	end
	if src.Transparency ~= 1 then
		src.Transparency = 1
	end
end

-- рука по аттачментам: плечо → локоть → кисть
local function poseSideList(list, right, up, angle, side)
	if #list == 0 then
		return
	end

	local first = list[1]
	if not (first.real and first.real.Parent) then
		return
	end

	-- R6 — отдельный жёсткий путь, без моторов и аттачментов
	if S.rig == "R6" then
		poseR6Item(first, side, ghost and ghost.torso)
		return
	end

	local pivot = shoulderPoint(first, side, ghost and ghost.torso)

	if pivot.X ~= pivot.X or pivot.Y ~= pivot.Y or pivot.Z ~= pivot.Z then
		return
	end

	local sina = math.sin(angle)
	local cosa = math.cos(angle)

	local outward = right * side
	local raw = up * -cosa + outward * sina

	if raw.Magnitude < 0.001 then
		return
	end

	local armDir = raw.Unit

	if not attachmentByName(first.real, "shoulder") then
		poseRigidItem(first, pivot, armDir)
		return
	end

	local cursor = pivot
	local lastRestDir = nil
	local index = 1

	for _, item in ipairs(list) do
		local src = item.real
		local clone = item.clone

		if not (src and src.Parent and clone and clone.Parent) then
			return
		end

		local aStart = attachmentByName(src, START_KEY[index])
		local aEnd = attachmentByName(src, END_KEY[index])

		local localStart = Vector3.zero
		local restDir = nil

		if aStart then
			localStart = aStart.CFrame.Position
			local startPos = (src.CFrame * aStart.CFrame).Position

			if index == 1 then
				cursor = startPos
			end

			if aEnd then
				local endPos = (src.CFrame * aEnd.CFrame).Position
				local v = endPos - startPos

				if v.Magnitude > 0.001 then
					restDir = v.Unit
				end
			end
		end

		if not restDir then
			restDir = lastRestDir
		end
		if not restDir then
			restDir = -src.CFrame.UpVector
		end
		if restDir.Magnitude < 0.001 then
			return
		end

		local R = rotationFromTo(restDir, armDir)
		if not R then
			return
		end

		-- ставим так, чтобы start-аттачмент попал ровно в cursor
		local N = CFrame.new(cursor) * (R * src.CFrame.Rotation) * CFrame.new(-localStart)
		clone.CFrame = N

		if aEnd then
			cursor = (N * aEnd.CFrame).Position
		end

		lastRestDir = restDir
		index = index + 1

		if src.LocalTransparencyModifier ~= 1 then
			src.LocalTransparencyModifier = 1
		end
		if src.Transparency ~= 1 then
			src.Transparency = 1
		end
	end
end

-- Поза — чистая функция от поворота торса и угла руки. Если ни то, ни другое
-- не изменилось, пересчитывать нечего: раньше вся сборка рук считалась
-- 60 раз в секунду, даже когда персонаж стоял. Кэш лежит в самой таблице
-- ghost, поэтому при пересоздании рук он сбрасывается сам.
local function updateGhost()
	if not ghost then
		return
	end

	local char = player.Character
	local torso = ghost.torso

	if not (char and torso and torso.Parent and torso:IsDescendantOf(char)) then
		return
	end

	local cf = torso.CFrame
	local angle = S.armAngle or 88
	local now = os.clock()

	-- если торс и угол не менялись — пересчитывать нечего. Раз в 0.5 с
	-- всё равно освежаем: игра может дёрнуть настоящие руки анимацией.
	if ghost.poseCF == cf
		and ghost.poseAngle == angle
		and now - (ghost.poseAt or 0) < 0.5
	then
		return
	end

	ghost.poseCF = cf
	ghost.poseAngle = angle
	ghost.poseAt = now

	local up = cf.UpVector
	local right = cf.RightVector
	local a = math.rad(angle)

	poseSideList(ghost.right, right, up, a, 1)
	poseSideList(ghost.left, right, up, a, -1)
end

-- ===== моторный вариант =====

-- Поворачиваем руку вокруг плеча: из "вниз" в "в сторону".
-- Пишем в Transform, а не в C0 — так же, как это делает система анимаций.
-- Перезапись C0 каждый кадр ломает сборку персонажа в некоторых играх:
-- его начинает крутить как вентилятор.
local function poseMotor(joint, baseC0, baseC1, axis, angle)
	local p0 = joint.Part0
	if not (p0 and joint.Part1) then
		return
	end

	if axis.Magnitude < 0.001 then
		return
	end

	local pivot = (p0.CFrame * baseC0.Position)
	if pivot.X ~= pivot.X or pivot.Y ~= pivot.Y or pivot.Z ~= pivot.Z then
		return
	end

	local pivotCF = CFrame.new(pivot)
	local rot = pivotCF * CFrame.fromAxisAngle(axis.Unit, angle) * pivotCF:Inverse()
	local restCF = p0.CFrame * baseC0 * baseC1:Inverse()
	local desired = rot * restCF

	-- Part1.CFrame = Part0.CFrame * C0 * Transform * C1^-1  =>
	-- Transform = (Part0.CFrame * C0)^-1 * desired * C1
	local t = (p0.CFrame * baseC0):Inverse() * desired * baseC1

	if t.Position.X ~= t.Position.X or t.Position.Y ~= t.Position.Y or t.Position.Z ~= t.Position.Z then
		return
	end

	joint.Transform = t
end

-- трек эмоции: пока он играет, T-поза руки не перебивает,
-- иначе любая эмоция выглядела бы с раскинутыми руками
local EMOTE_TRACK = nil

local function applyArms()
	if ghost then
		updateGhost()
		return
	end

	if EMOTE_TRACK then
		return
	end

	if not arms then
		return
	end

	local right0 = arms.right.Part0
	local left0 = arms.left.Part0
	if not (right0 and left0) then
		return
	end

	for _, d in ipairs(arms.extra) do
		pcall(function()
			d.Transform = CFrame.identity
		end)
	end

	local torso = torsoPart(player.Character)
	local lookR = -right0.CFrame.LookVector
	local lookL = left0.CFrame.LookVector

	if torso then
		lookR = -torso.CFrame.LookVector
		lookL = torso.CFrame.LookVector
	end

	local a = math.rad(S.armAngle)
	poseMotor(arms.right, arms.rightC0, arms.rightC1, lookR, a)
	poseMotor(arms.left, arms.leftC0, arms.leftC1, lookL, a)
end

local function restoreArms()
	if not arms then
		return
	end

	pcall(function()
		arms.right.C0 = arms.rightC0
		arms.left.C0 = arms.leftC0
		arms.right.Transform = CFrame.identity
		arms.left.Transform = CFrame.identity
	end)

	for _, d in ipairs(arms.extra) do
		pcall(function()
			d.Transform = CFrame.identity
		end)
	end
end

local function restoreBody()
	if body then
		pcall(function()
			body.joint.C0 = body.baseC0
		end)
	end
end

-- если персонаж респавнился или игра подменила моторы — кэш протух
local function armsValid(char)
	if not arms then
		return false
	end

	local rp = arms.right.Parent
	local lp = arms.left.Parent
	if not rp or not lp then
		return false
	end
	if not rp:IsDescendantOf(char) or not lp:IsDescendantOf(char) then
		return false
	end

	return true
end

local function updateTPoseStatus(char)
	if not tposeStatus then
		return
	end

	-- сначала простой ключ состояния: строки собираем только при изменении,
	-- иначе 60 конкатенаций в секунду уходят в мусор
	local key = 1

	if S.tpose then
		if arms then
			key = 2
		elseif ghost then
			key = 3
		elseif not S.tposeGhost then
			key = 4
		else
			key = 5
		end
	end

	local rig = S.rig

	if key == lastStatusKey and rig == lastStatusRig then
		return
	end

	lastStatusKey = key
	lastStatusRig = rig

	local text
	local color

	if key == 1 then
		text = "T-поза: ВЫКЛ"
		color = DIM
	elseif key == 2 then
		text = "T-поза: " .. tostring(rig) .. " · ок (моторы)"
		color = ACCENT
	elseif key == 3 then
		text = "T-поза: " .. tostring(rig) .. " · ок (локальные руки)"
		color = ACCENT
	elseif key == 4 then
		text = "T-поза: " .. tostring(rig) .. " · копии рук выключены"
		color = DIM
	else
		text = "T-поза: " .. tostring(rig) .. " · руки не найдены"
		color = Color3.fromRGB(255, 150, 150)
	end

	lastStatusText = text
	tposeStatus.Text = text
	tposeStatus.TextColor3 = color

	if tposeDiag then
		local showDiag = (S.tpose and not arms and not ghost and char) and true or false
		local diagKey = showDiag and "on" or "off"

		if diagKey ~= lastDiagKey then
			lastDiagKey = diagKey

			if showDiag then
				pcall(function()
					tposeDiag.label.Text = jointDump(char)
				end)
				tposeDiag.root.Visible = true
			else
				tposeDiag.root.Visible = false
			end
		end
	end
end

local function setTPose(on)
	S.tpose = on
	local char = player.Character

	if on then
		if char then
			retryAt = 0

			local rig = detectRig(char)
			S.rig = rig

			-- R6: крутим НАСТОЯЩИЕ руки через моторы. Тогда остаются
			-- одежда, текстуры и нормальная форма рук — никаких копий.
			-- Копии оставляем для остальных ригов, где моторы могут быть
			-- нестандартными (Brookhaven и подобные).
			if rig == "R6" and not S.tposeForceGhost then
				ghostDestroy()
				collectArms(char)

				if not arms then
					pcall(ghostCreate, char)
				end
			elseif S.tposeGhost or S.tposeForceGhost then
				pcall(ghostCreate, char)
			end

			pcall(applyArms)
		end
	else
		restoreArms()
		restoreBody()
		ghostDestroy()
		arms = nil
		body = nil
		retryAt = 0
	end

	updateTPoseStatus(char)
end

local function updateTPose()
	if not S.tpose then
		return
	end

	local char = player.Character
	if not char then
		arms = nil
		body = nil
		ghostDestroy()
		return
	end

	-- ВАЖНО: анимации и AutoRotate не трогаем. Раньше скрипт выключал
	-- Animate и крутил AutoRotate=false — в некоторых играх (Da Hood и
	-- подобные) из-за этого персонажа начинало крутить. Для визуала это
	-- не нужно: руки рисуются отдельно.

	-- пересканируем персонажа не чаще раза в секунду
	local now = os.clock()
	if now >= retryAt then
		retryAt = now + 1

		local rig = detectRig(char)
		S.rig = rig

		if rig == "R6" and not S.tposeForceGhost then
			ghostDestroy()

			if not armsValid(char) then
				collectArms(char)
			end

			if not arms then
				pcall(ghostCreate, char)
			end
		elseif not (S.tposeGhost or S.tposeForceGhost) then
			ghostDestroy()
		elseif not ghost or ghost.char ~= char or not ghost.folder.Parent then
			pcall(ghostCreate, char)
		end
	elseif ghost and ghost.char ~= char and (S.tposeGhost or S.tposeForceGhost) then
		pcall(ghostCreate, char)
	end

	applyArms()
	updateTPoseStatus(char)
end

-- ===================== АУРА =====================
--
-- Три крупных орба на орбитах вокруг персонажа, вращающееся кольцо искр,
-- морозная пыль, золотая крошка и пульсирующий свет.
-- Эффект висит на отдельной невидимой части, приваренной к корню: так он
-- гарантированно едет за персонажем в любом плейсе, даже если игра
-- пересобирает модель. Ошибки сборки не ломают меню — они ловятся и пишутся
-- в консоль один раз.

local AURA = (function()

local holder = nil
local attachment = nil
local light = nil
local orbs = {}
local ring = {}
local time = 0
local lastTry = 0
local lastRoot = nil

local ICE = Color3.fromRGB(140, 214, 255)
local GOLD = Color3.fromRGB(255, 206, 126)

local function destroyAll()
	if holder then
		pcall(function()
			holder:Destroy()
		end)
	end

	if attachment then
		pcall(function()
			attachment:Destroy()
		end)
	end

	if light then
		pcall(function()
			light:Destroy()
		end)
	end

	holder = nil
	attachment = nil
	light = nil
	orbs = {}
	ring = {}
	time = 0
	lastRoot = nil
end

local function makeOrb(i, color)
	local part = Instance.new("Part")
	part.Name = "CastAuraOrb"
	part.Shape = Enum.PartType.Ball
	part.Material = Enum.Material.Neon
	part.Size = Vector3.new(0.62, 0.62, 0.62)
	part.Color = color
	part.Transparency = 0
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = holder

	local glow = Instance.new("PointLight")
	glow.Color = color
	glow.Brightness = 1.3
	glow.Range = 9
	glow.Decay = 2
	glow.Shadows = false
	glow.Parent = part

	orbs[i] = { part = part, glow = glow, phase = i * 2.1 }
end

local function build()
	destroyAll()

	if not S.aura then
		return
	end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (char and root) then
		return
	end

	-- Держим ауру в Workspace, а не в персонаже: игры и стандартные
	-- character-скрипты любят чистить лишних детей модели.
	holder = Instance.new("Folder")
	holder.Name = "CastAura"
	holder.Parent = Workspace

	for i = 1, 3 do
		makeOrb(i, (i == 2) and GOLD or ICE)
		orbs[i].part.CFrame = root.CFrame * CFrame.new(0, 1, 0)
	end

	-- кольцо искр вокруг ног
	for i = 1, 12 do
		local p = Instance.new("Part")
		p.Name = "CastAuraSpark"
		p.Shape = Enum.PartType.Ball
		p.Material = Enum.Material.Neon
		p.Size = Vector3.new(0.18, 0.18, 0.18)
		p.Color = (i % 3 == 0) and GOLD or ICE
		p.Transparency = 0
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Parent = holder
		p.CFrame = root.CFrame * CFrame.new(0, -0.4, 0)
		ring[i] = p
	end

	-- частицы вешаем на Attachment прямо в корне: они точно едут за телом
	attachment = Instance.new("Attachment")
	attachment.Name = "CastAuraFx"
	attachment.Parent = root

	local dust = Instance.new("ParticleEmitter")
	dust.Name = "CastAuraDust"
	dust.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	dust.Color = ColorSequence.new(ICE)
	dust.LightEmission = 1
	dust.LightInfluence = 0
	dust.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.26),
		NumberSequenceKeypoint.new(0.6, 0.18),
		NumberSequenceKeypoint.new(1, 0),
	})
	dust.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(1, 1),
	})
	dust.Lifetime = NumberRange.new(1.1, 2)
	dust.Rate = 30
	dust.Speed = NumberRange.new(0.3, 1.2)
	dust.SpreadAngle = Vector2.new(180, 180)
	dust.Acceleration = Vector3.new(0, 1.8, 0)
	dust.Parent = attachment

	local gold = dust:Clone()
	gold.Name = "CastAuraGold"
	gold.Color = ColorSequence.new(GOLD)
	gold.Lifetime = NumberRange.new(1.4, 2.6)
	gold.Rate = 16
	gold.Acceleration = Vector3.new(0, 2.4, 0)
	gold.Parent = attachment

	light = Instance.new("PointLight")
	light.Name = "CastAuraLight"
	light.Color = ICE
	light.Brightness = 1.1
	light.Range = 12
	light.Decay = 2
	light.Shadows = false
	light.Parent = root

	lastRoot = root
end

local function tryBuild(force)
	local now = os.clock()
	if not force and now - lastTry < 1 then
		return
	end
	lastTry = now

	local ok, err = pcall(build)
	if not ok then
		warn("[CastDLC] аура: " .. tostring(err))
	end
end

local function update(dt)
	if not S.aura then
		return
	end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if not (root and holder and holder.Parent == Workspace and lastRoot == root) then
		tryBuild()
		return
	end

	time = time + (dt or 0)
	local t = time

	for i = 1, #orbs do
		local o = orbs[i]
		local ang = t * (0.9 + i * 0.25) + o.phase
		local radius = 2.7 + math.sin(t * 1.3 + i) * 0.35
		local height = 0.9 + math.sin(t * 1.7 + i * 1.2) * 1.1

		o.part.CFrame = root.CFrame * CFrame.new(math.cos(ang) * radius, height, math.sin(ang) * radius)
		o.glow.Brightness = 1.2 + math.sin(t * 3.1 + i) * 0.45
	end

	for i = 1, #ring do
		local ang = -t * 1.3 + (i / #ring) * math.pi * 2
		local height = -0.5 + math.sin(t * 1.5 + i * 0.6) * 0.25

		ring[i].CFrame = root.CFrame * CFrame.new(math.cos(ang) * 2.1, height, math.sin(ang) * 2.1)
	end

	if light then
		light.Brightness = 1 + math.sin(t * 2.4) * 0.35
	end
end

return {
	refresh = function()
		if S.aura then
			tryBuild(true)
		else
			destroyAll()
		end
	end,
	update = update,
}
end)()
local refreshAura = AURA.refresh

-- ===================== АТМОСФЕРА =====================

local atmosphere = nil
local colorCorrection = nil
local fogCache = {
	start = Lighting.FogStart,
	finish = Lighting.FogEnd,
	color = Lighting.FogColor,
}

local function setAtmosphere(on)
	S.atmos = on

	if on then
		if not atmosphere then
			atmosphere = Instance.new("Atmosphere")
			atmosphere.Name = "GTC_Atmos"
			atmosphere.Density = 0.38
			atmosphere.Haze = 2.4
			atmosphere.Glare = 0.15
			atmosphere.Color = Color3.fromRGB(190, 205, 225)
			atmosphere.Decay = Color3.fromRGB(106, 112, 125)
			atmosphere.Parent = Lighting
		end
		if not colorCorrection then
			colorCorrection = Instance.new("ColorCorrectionEffect")
			colorCorrection.Name = "GTC_Color"
			colorCorrection.TintColor = Color3.fromRGB(205, 220, 255)
			colorCorrection.Contrast = 0.06
			colorCorrection.Saturation = -0.06
			colorCorrection.Brightness = 0.01
			colorCorrection.Parent = Lighting
		end
		Lighting.FogStart = 60
		Lighting.FogEnd = 320
		Lighting.FogColor = Color3.fromRGB(180, 195, 215)
	else
		if atmosphere then
			atmosphere:Destroy()
			atmosphere = nil
		end
		if colorCorrection then
			colorCorrection:Destroy()
			colorCorrection = nil
		end
		Lighting.FogStart = fogCache.start
		Lighting.FogEnd = fogCache.finish
		Lighting.FogColor = fogCache.color
	end
end

-- ===================== ГРАФИКА =====================

local lightCache = nil

local function setFullbright(on)
	S.fullbright = on

	if on then
		if not lightCache then
			lightCache = {
				brightness = Lighting.Brightness,
				ambient = Lighting.Ambient,
				outdoor = Lighting.OutdoorAmbient,
				shadows = Lighting.GlobalShadows,
			}
		end
		Lighting.Brightness = 2
		Lighting.Ambient = Color3.fromRGB(200, 200, 200)
		Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
		Lighting.GlobalShadows = false
	elseif lightCache then
		Lighting.Brightness = lightCache.brightness
		Lighting.Ambient = lightCache.ambient
		Lighting.OutdoorAmbient = lightCache.outdoor
		Lighting.GlobalShadows = lightCache.shadows
		lightCache = nil
	end
end

local bloom = nil
local blur = nil

local function setBloom(on)
	S.bloom = on
	if on then
		if not bloom then
			bloom = Instance.new("BloomEffect")
			bloom.Name = "GTC_Bloom"
			bloom.Size = 24
			bloom.Threshold = 0.9
			bloom.Parent = Lighting
		end
		bloom.Intensity = S.bloomIntensity
	elseif bloom then
		bloom:Destroy()
		bloom = nil
	end
end

local function setBlur(size)
	S.blur = size
	if size > 0.1 then
		if not blur then
			blur = Instance.new("BlurEffect")
			blur.Name = "GTC_Blur"
			blur.Parent = Lighting
		end
		blur.Size = size
	elseif blur then
		blur:Destroy()
		blur = nil
	end
end

local baseFov = nil

local function setFov(value)
	S.fov = value
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	if not baseFov then
		baseFov = cam.FieldOfView
	end
	cam.FieldOfView = value
end

-- ===================== ПЕРСОНАЖ =====================

local function onCharacter()
	arms = nil
	body = nil
	ghostDestroy()
	retryAt = 0
	refreshChams()
	refreshAura()
	if S.tpose then
		setTPose(true)
	end
end

player.CharacterAdded:Connect(onCharacter)
if player.Character then
	onCharacter()
end

-- ===================== DAHOOD HUD =====================

-- GUI кладём в обычный PlayerGui — это самое безопасное место.
-- Никаких CoreGui / gethui / скрытых контейнеров: меньше шансов, что игра
-- или античит на это среагируют.
local function getGuiParent()
	return playerGui
end

local guiParent = getGuiParent()

local hoodGui = Instance.new("ScreenGui")
hoodGui.Name = "GTCVisualsHood"
hoodGui.ResetOnSpawn = false
hoodGui.IgnoreGuiInset = true
hoodGui.DisplayOrder = 98
hoodGui.Parent = guiParent

-- название оружия (справа снизу, над хотбаром)
local weaponLabel = Instance.new("TextLabel")
weaponLabel.AnchorPoint = Vector2.new(1, 1)
weaponLabel.Position = UDim2.new(1, -18, 1, -106)
weaponLabel.Size = UDim2.fromOffset(280, 18)
weaponLabel.BackgroundTransparency = 1
weaponLabel.Font = Enum.Font.GothamMedium
weaponLabel.TextSize = 12
weaponLabel.TextColor3 = DIM
weaponLabel.TextXAlignment = Enum.TextXAlignment.Right
weaponLabel.Text = ""
weaponLabel.Visible = false
weaponLabel.Parent = hoodGui

-- патроны
local ammoLabel = Instance.new("TextLabel")
ammoLabel.AnchorPoint = Vector2.new(1, 1)
ammoLabel.Position = UDim2.new(1, -18, 1, -76)
ammoLabel.Size = UDim2.fromOffset(280, 34)
ammoLabel.BackgroundTransparency = 1
ammoLabel.Font = Enum.Font.GothamBold
ammoLabel.TextSize = 27
ammoLabel.TextColor3 = TEXT
ammoLabel.TextXAlignment = Enum.TextXAlignment.Right
ammoLabel.Text = ""
ammoLabel.Visible = false
ammoLabel.Parent = hoodGui

-- прицел
local crosshair = Instance.new("Frame")
crosshair.AnchorPoint = Vector2.new(0.5, 0.5)
crosshair.Position = UDim2.new(0.5, 0, 0.5, 0)
crosshair.Size = UDim2.fromOffset(26, 26)
crosshair.BackgroundTransparency = 1
crosshair.Visible = false
crosshair.Parent = hoodGui

local function crossPiece(size, pos)
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = pos
	f.Size = size
	f.BackgroundColor3 = ACCENT_SOFT
	f.BackgroundTransparency = 0.12
	f.BorderSizePixel = 0
	f.Parent = crosshair
	return f
end

crossPiece(UDim2.fromOffset(1, 8), UDim2.new(0.5, 0, 0, 3))
crossPiece(UDim2.fromOffset(1, 8), UDim2.new(0.5, 0, 1, -3))
crossPiece(UDim2.fromOffset(8, 1), UDim2.new(0, 3, 0.5, 0))
crossPiece(UDim2.fromOffset(8, 1), UDim2.new(1, -3, 0.5, 0))

-- HP и броня
local hpText = Instance.new("TextLabel")
hpText.AnchorPoint = Vector2.new(0, 1)
hpText.Position = UDim2.new(0, 20, 1, -82)
hpText.Size = UDim2.fromOffset(240, 16)
hpText.BackgroundTransparency = 1
hpText.Font = Enum.Font.GothamMedium
hpText.TextSize = 12
hpText.TextColor3 = TEXT
hpText.TextXAlignment = Enum.TextXAlignment.Left
hpText.Text = ""
hpText.Visible = false
hpText.Parent = hoodGui

local hpBg = Instance.new("Frame")
hpBg.AnchorPoint = Vector2.new(0, 1)
hpBg.Position = UDim2.new(0, 20, 1, -60)
hpBg.Size = UDim2.fromOffset(220, 8)
hpBg.BackgroundColor3 = Color3.fromRGB(30, 38, 48)
hpBg.BorderSizePixel = 0
hpBg.Visible = false
hpBg.Parent = hoodGui

local hpBgCorner = Instance.new("UICorner")
hpBgCorner.CornerRadius = UDim.new(1, 0)
hpBgCorner.Parent = hpBg

local hpFill = Instance.new("Frame")
hpFill.Size = UDim2.new(1, 0, 1, 0)
hpFill.BackgroundColor3 = Color3.fromRGB(90, 235, 140)
hpFill.BorderSizePixel = 0
hpFill.Parent = hpBg

local hpFillCorner = Instance.new("UICorner")
hpFillCorner.CornerRadius = UDim.new(1, 0)
hpFillCorner.Parent = hpFill

local armorBg = Instance.new("Frame")
armorBg.AnchorPoint = Vector2.new(0, 1)
armorBg.Position = UDim2.new(0, 20, 1, -47)
armorBg.Size = UDim2.fromOffset(220, 5)
armorBg.BackgroundColor3 = Color3.fromRGB(30, 42, 58)
armorBg.BorderSizePixel = 0
armorBg.Visible = false
armorBg.Parent = hoodGui

local armorBgCorner = Instance.new("UICorner")
armorBgCorner.CornerRadius = UDim.new(1, 0)
armorBgCorner.Parent = armorBg

local armorFill = Instance.new("Frame")
armorFill.Size = UDim2.new(1, 0, 1, 0)
armorFill.BackgroundColor3 = Color3.fromRGB(95, 175, 255)
armorFill.BorderSizePixel = 0
armorFill.Parent = armorBg

local armorFillCorner = Instance.new("UICorner")
armorFillCorner.CornerRadius = UDim.new(1, 0)
armorFillCorner.Parent = armorFill

-- чтение патронов
local ammoKeys = {
	"Ammo", "CurrentAmmo", "CurAmmo", "AmmoCount", "Mag", "Magazine", "Clip",
	"Bullets", "AmmoInMag", "CurrentMag", "AmmoValue",
}

local maxKeys = {
	"MaxAmmo", "MagSize", "MagazineSize", "MaxMag", "ClipSize", "AmmoMax", "MaxBullets",
}

local function numberish(v)
	local t = typeof(v)
	if t == "number" then
		return v
	end
	if t == "string" then
		return tonumber(v)
	end
	return nil
end

local function readValue(container, keys)
	for _, key in ipairs(keys) do
		local v = numberish(container:GetAttribute(key))
		if v then
			return v
		end
	end

	for _, d in ipairs(container:GetDescendants()) do
		if d:IsA("ValueBase") then
			local lower = d.Name:lower()
			for _, key in ipairs(keys) do
				if lower == key:lower() then
					local v = numberish(d.Value)
					if v then
						return v
					end
				end
			end
		end
	end

	return nil
end

local function getTool()
	local char = player.Character
	if not char then
		return nil
	end
	return char:FindFirstChildOfClass("Tool")
end

local function updateHoodHud()
	local active = S.mode == "dahood"

	if not active then
		weaponLabel.Visible = false
		ammoLabel.Visible = false
		crosshair.Visible = false
		hpText.Visible = false
		hpBg.Visible = false
		armorBg.Visible = false
		return
	end

	local tool = getTool()
	local cur = tool and readValue(tool, ammoKeys) or nil
	local max = tool and readValue(tool, maxKeys) or nil

	if S.weaponName and tool then
		weaponLabel.Text = tool.Name
		weaponLabel.Visible = true
	else
		weaponLabel.Visible = false
	end

	if S.ammo and tool and cur then
		if S.reload and cur <= 0 then
			ammoLabel.Text = "ПЕРЕЗАРЯДКА"
			ammoLabel.TextColor3 = Color3.fromRGB(255, 160, 90)
		else
			if max and max > 0 then
				ammoLabel.Text = tostring(math.floor(cur + 0.5)) .. " / " .. tostring(math.floor(max + 0.5))
			else
				ammoLabel.Text = tostring(math.floor(cur + 0.5))
			end

			if cur <= 3 then
				ammoLabel.TextColor3 = Color3.fromRGB(255, 110, 110)
			else
				ammoLabel.TextColor3 = TEXT
			end
		end
		ammoLabel.Visible = true
	else
		ammoLabel.Visible = false
	end

	crosshair.Visible = S.crosshair

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if S.health and hum then
		local armor = 0
		if char then
			local a = char:GetAttribute("Armor") or char:GetAttribute("Shield") or char:GetAttribute("Defense")
			if typeof(a) == "number" then
				armor = a
			end
		end

		hpText.Text = string.format("HP %d   ARM %d", math.floor(hum.Health + 0.5), math.floor(armor + 0.5))
		hpFill.Size = UDim2.new(math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1), 0, 1, 0)
		hpText.Visible = true
		hpBg.Visible = true

		if armor > 0 then
			armorBg.Visible = true
			armorFill.Size = UDim2.new(math.clamp(armor / 100, 0, 1), 0, 1, 0)
		else
			armorBg.Visible = false
		end
	else
		hpText.Visible = false
		hpBg.Visible = false
		armorBg.Visible = false
	end
end

local FX = (function()

-- ===================== ЗАМОРОЗКА АНИМАЦИЙ =====================
--
-- Останавливаем все треки и отключаем локальный Animate. Делается только на
-- клиенте: другие игроки анимации видят как обычно.
-- Раз в 0.2 с повторяем — игра может запустить трек заново.

local function stopAllTracks(char)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if not animator then
		return
	end

	local ok, tracks = pcall(function()
		return animator:GetPlayingAnimationTracks()
	end)

	if not ok or not tracks then
		return
	end

	for _, track in ipairs(tracks) do
		if track ~= EMOTE_TRACK then
			pcall(function()
				track:Stop(0.05)
			end)
		end
	end
end

local function applyFreezeAnim()
	local char = player.Character
	if not char then
		return
	end

	local animate = char:FindFirstChild("Animate")
	local freeze = S.freezeAnim and not S.rmbUnfreezeActive

	if freeze then
		if animate and not animate.Disabled then
			pcall(function()
				animate.Disabled = true
			end)
		end
		stopAllTracks(char)
	else
		if animate and animate.Disabled then
			pcall(function()
				animate.Disabled = false
			end)
		end
	end
end

local function setFreezeAnim(on)
	S.freezeAnim = on
	applyFreezeAnim()
end

-- ===================== ESP ИГРОКОВ =====================
--
-- ESP 1:1 из optimiesp.lua: 3D-коробка, 2D-коробка, скелетон линиями,
-- вертикальный HP-бар, дистанция, ник и круг на голове.
-- Цвета фиксированные: коробка и круг голубые, скелетон и текст белые.
-- Объекты Drawing создаются один раз на персонажа и переиспользуются.
-- На кадр — одна проекция корня и головы, кости кэшируются на персонажа.

local espPool = {}
local hasDrawing = false

pcall(function()
	hasDrawing = Drawing ~= nil
end)

local ESP_BOX_COLOR = Color3.fromRGB(0, 200, 255)
local ESP_SKEL_COLOR = Color3.fromRGB(255, 255, 255)
local ESP_TEXT_COLOR = Color3.fromRGB(255, 255, 255)
local ESP_OUTLINE = Color3.fromRGB(0, 0, 0)

local function espNew(kind, props)
	local ok, obj = pcall(function()
		return Drawing.new(kind)
	end)

	if not (ok and obj) then
		return nil
	end

	for k, v in pairs(props or {}) do
		pcall(function()
			obj[k] = v
		end)
	end

	pcall(function()
		obj.Visible = false
	end)

	return obj
end

local function espCreateElements()
	local e = {
		box3d = {},
		skeleton = {},
		all = {},
	}

	for i = 1, 12 do
		e.box3d[i] = espNew("Line", {
			Thickness = 1,
			Transparency = 0.6,
			Color = ESP_BOX_COLOR,
		})
	end

	for i = 1, 14 do
		e.skeleton[i] = espNew("Line", {
			Thickness = 1.5,
			Transparency = 0.8,
			Color = ESP_SKEL_COLOR,
		})
	end

	e.box2d = espNew("Square", {
		Thickness = 1,
		Filled = false,
		Transparency = 1,
		Color = ESP_BOX_COLOR,
	})
	e.healthBg = espNew("Square", {
		Thickness = 1,
		Filled = true,
		Transparency = 0.3,
		Color = ESP_OUTLINE,
	})
	e.healthFill = espNew("Square", {
		Thickness = 1,
		Filled = true,
		Transparency = 0.1,
		Color = Color3.new(0, 1, 0),
	})
	e.name = espNew("Text", {
		Size = 14,
		Center = true,
		Outline = true,
		OutlineColor = ESP_OUTLINE,
		Color = ESP_TEXT_COLOR,
	})
	e.distance = espNew("Text", {
		Size = 13,
		Center = true,
		Outline = true,
		OutlineColor = ESP_OUTLINE,
		Color = ESP_TEXT_COLOR,
	})
	e.headCircle = espNew("Circle", {
		Thickness = 1.5,
		Filled = false,
		NumSides = 30,
		Transparency = 0.8,
		Color = ESP_BOX_COLOR,
	})

	for _, l in ipairs(e.box3d) do
		if l then
			e.all[#e.all + 1] = l
		end
	end
	for _, l in ipairs(e.skeleton) do
		if l then
			e.all[#e.all + 1] = l
		end
	end
	for _, o in ipairs({ e.box2d, e.healthBg, e.healthFill, e.name, e.distance, e.headCircle }) do
		if o then
			e.all[#e.all + 1] = o
		end
	end

	return e
end

local function hideAll(e)
	for _, o in ipairs(e.all) do
		pcall(function()
			o.Visible = false
		end)
	end
end

local function destroyEntry(char)
	local e = espPool[char]
	if not e then
		return
	end

	for _, o in ipairs(e.all) do
		pcall(function()
			o:Remove()
		end)
	end

	espPool[char] = nil
end

local function clearEsp()
	for char in pairs(espPool) do
		destroyEntry(char)
	end

	espPool = {}
end

-- Части ищутся один раз на персонажа: пока жив тот же Character,
-- FindFirstChild каждый кадр не нужен.
local function espParts(e, char)
	if e.parts and e.char == char then
		return e.parts
	end

	local hrp = char:FindFirstChild("HumanoidRootPart")
	local head = char:FindFirstChild("Head")
	local hum = char:FindFirstChildOfClass("Humanoid")

	if not (hrp and head and hum) then
		return nil
	end

	local p = { Head = head, Hum = hum, HRP = hrp }

	-- R15
	p.UpperTorso = char:FindFirstChild("UpperTorso")
	p.LowerTorso = char:FindFirstChild("LowerTorso")
	p.LeftUpperArm = char:FindFirstChild("LeftUpperArm")
	p.RightUpperArm = char:FindFirstChild("RightUpperArm")
	p.LeftLowerArm = char:FindFirstChild("LeftLowerArm")
	p.RightLowerArm = char:FindFirstChild("RightLowerArm")
	p.LeftUpperLeg = char:FindFirstChild("LeftUpperLeg")
	p.RightUpperLeg = char:FindFirstChild("RightUpperLeg")
	p.LeftLowerLeg = char:FindFirstChild("LeftLowerLeg")
	p.RightLowerLeg = char:FindFirstChild("RightLowerLeg")
	p.LeftHand = char:FindFirstChild("LeftHand")
	p.RightHand = char:FindFirstChild("RightHand")
	p.LeftFoot = char:FindFirstChild("LeftFoot")
	p.RightFoot = char:FindFirstChild("RightFoot")

	-- R6 fallback
	if not p.UpperTorso then
		p.UpperTorso = char:FindFirstChild("Torso")
		p.LowerTorso = char:FindFirstChild("Torso")
		p.LeftUpperArm = char:FindFirstChild("Left Arm")
		p.RightUpperArm = char:FindFirstChild("Right Arm")
		p.LeftUpperLeg = char:FindFirstChild("Left Leg")
		p.RightUpperLeg = char:FindFirstChild("Right Leg")
		p.LeftLowerLeg = char:FindFirstChild("Left Leg")
		p.RightLowerLeg = char:FindFirstChild("Right Leg")
	end

	e.parts = p
	e.char = char
	return p
end

local function espAlive(char)
	if not char then
		return false
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	return hum and hum.Health > 0
end

-- 3D-коробка: 8 точек, 12 рёбер. Как в optimiesp.lua.
local function draw3DBox(e, parts, visible, distance)
	local lines = e.box3d

	if not visible or distance < 4 then
		for i = 1, 12 do
			if lines[i] then
				lines[i].Visible = false
			end
		end
		return
	end

	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end

	local hrp = parts.HRP
	local head = parts.Head

	local bottom = hrp.Position.Y - (hrp.Size.Y / 2) - 3
	local top = head.Position.Y + (head.Size.Y / 2)
	local heightY = top - bottom

	local widthX = math.max(hrp.Size.X, 2.2)
	local widthZ = math.max(hrp.Size.Z, 2.2)

	local pos = hrp.Position
	local center = Vector3.new(pos.X, (top + bottom) / 2, pos.Z)
	local sx, sy, sz = widthX / 2, heightY / 2, widthZ / 2

	local c = {}

	local function add(x, y, z)
		local sp, on = cam:WorldToViewportPoint(
			Vector3.new(center.X + x * sx, center.Y + y * sy, center.Z + z * sz)
		)
		c[#c + 1] = { v = Vector2.new(sp.X, sp.Y), on = on }
	end

	add(-1, -1, -1)
	add(1, -1, -1)
	add(1, -1, 1)
	add(-1, -1, 1)
	add(-1, 1, -1)
	add(1, 1, -1)
	add(1, 1, 1)
	add(-1, 1, 1)

	local edges = {
		{ 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 1 },
		{ 5, 6 }, { 6, 7 }, { 7, 8 }, { 8, 5 },
		{ 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 },
	}

	for i = 1, 12 do
		local edge = edges[i]
		local a, b = c[edge[1]], c[edge[2]]
		local line = lines[i]

		if line then
			if a and b and a.on and b.on then
				local v1, v2 = a.v, b.v

				if (v1 - v2).Magnitude > 2000 then
					line.Visible = false
				else
					line.From = v1
					line.To = v2
					line.Visible = true
				end
			else
				line.Visible = false
			end
		end
	end
end

-- Скелетон: 14 линий по костям, как в optimiesp.lua.
local function drawSkeleton(e, parts, visible, distance)
	local lines = e.skeleton

	if not visible or distance < 3 then
		for i = 1, 14 do
			if lines[i] then
				lines[i].Visible = false
			end
		end
		return
	end

	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end

	local head = parts.Head
	local ut = parts.UpperTorso
	local lt = parts.LowerTorso
	local lua_ = parts.LeftUpperArm
	local rua = parts.RightUpperArm
	local lla = parts.LeftLowerArm
	local rla = parts.RightLowerArm
	local lul = parts.LeftUpperLeg
	local rul = parts.RightUpperLeg
	local lll = parts.LeftLowerLeg
	local rll = parts.RightLowerLeg
	local lh = parts.LeftHand
	local rh = parts.RightHand
	local lf = parts.LeftFoot
	local rf = parts.RightFoot

	local neck = ut and ut.Position or (lt and lt.Position)
	local pelvis = lt and lt.Position or (ut and ut.Position - Vector3.new(0, ut.Size.Y / 2, 0))

	local luaPos = lua_ and lua_.Position
	local ruaPos = rua and rua.Position
	local lulPos = lul and lul.Position
	local rulPos = rul and rul.Position
	local llaPos = lla and lla.Position
	local rlaPos = rla and rla.Position
	local lllPos = lll and lll.Position
	local rllPos = rll and rll.Position

	local leftElbow = (luaPos and llaPos) and ((luaPos + llaPos) / 2) or luaPos
	local rightElbow = (ruaPos and rlaPos) and ((ruaPos + rlaPos) / 2) or ruaPos
	local leftKnee = (lulPos and lllPos) and ((lulPos + lllPos) / 2) or lulPos
	local rightKnee = (rulPos and rllPos) and ((rulPos + rllPos) / 2) or rulPos

	local leftHandP = lh and lh.Position or llaPos
	local rightHandP = rh and rh.Position or rlaPos
	local leftFootP = lf and lf.Position or lllPos
	local rightFootP = rf and rf.Position or rllPos

	local segments = {
		{ head.Position, neck },
		{ neck, pelvis },
		{ neck, luaPos },
		{ neck, ruaPos },
		{ luaPos, leftElbow },
		{ ruaPos, rightElbow },
		{ leftElbow, leftHandP },
		{ rightElbow, rightHandP },
		{ pelvis, lulPos },
		{ pelvis, rulPos },
		{ lulPos, leftKnee },
		{ rulPos, rightKnee },
		{ leftKnee, leftFootP },
		{ rightKnee, rightFootP },
	}

	for i = 1, 14 do
		local seg = segments[i]
		local line = lines[i]
		local p1, p2 = seg[1], seg[2]

		if line then
			if p1 and p2 then
				local s1, on1 = cam:WorldToViewportPoint(p1)
				local s2, on2 = cam:WorldToViewportPoint(p2)

				if on1 and on2 then
					local v1 = Vector2.new(s1.X, s1.Y)
					local v2 = Vector2.new(s2.X, s2.Y)

					if (v1 - v2).Magnitude < 2000 then
						line.From = v1
						line.To = v2
						line.Visible = true
					else
						line.Visible = false
					end
				else
					line.Visible = false
				end
			else
				line.Visible = false
			end
		end
	end
end

local function updatePlayerEsp(e, plr, camPos)
	local char = plr.Character

	if not (char and espAlive(char)) then
		hideAll(e)
		return
	end

	local parts = espParts(e, char)
	if not parts then
		hideAll(e)
		return
	end

	local distance = (parts.HRP.Position - camPos).Magnitude

	if distance > S.espRange then
		hideAll(e)
		return
	end

	local cam = Workspace.CurrentCamera
	if not cam then
		hideAll(e)
		return
	end

	local _, rootOn = cam:WorldToViewportPoint(parts.HRP.Position)
	if not rootOn then
		hideAll(e)
		return
	end

	local topPos = parts.Head.Position + Vector3.new(0, parts.Head.Size.Y / 2, 0)
	local botPos = parts.HRP.Position - Vector3.new(0, parts.HRP.Size.Y / 2 + 3, 0)
	local topScreen, topOn = cam:WorldToViewportPoint(topPos)
	local botScreen, botOn = cam:WorldToViewportPoint(botPos)

	if not (topOn and botOn) then
		hideAll(e)
		return
	end

	local height = math.abs(topScreen.Y - botScreen.Y)
	local width = height * 0.5
	local x = topScreen.X - width / 2
	local y = topScreen.Y

	local inRange = (height >= 5 and height <= 800)

	if not inRange then
		if e.box2d then
			e.box2d.Visible = false
		end
		for i = 1, 12 do
			if e.box3d[i] then
				e.box3d[i].Visible = false
			end
		end
		for i = 1, 14 do
			if e.skeleton[i] then
				e.skeleton[i].Visible = false
			end
		end
		if e.headCircle then
			e.headCircle.Visible = false
		end
	else
		-- 2D-коробка
		if e.box2d then
			e.box2d.Visible = S.espBox == true

			if S.espBox then
				e.box2d.Size = Vector2.new(width, height)
				e.box2d.Position = Vector2.new(x, y)
			end
		end

		draw3DBox(e, parts, S.espBox3d, distance)
		drawSkeleton(e, parts, S.espSkeleton, distance)

		-- круг на голове
		if e.headCircle then
			e.headCircle.Visible = S.espHeadCircle == true

			if S.espHeadCircle then
				local headScreen, headOn = cam:WorldToViewportPoint(parts.Head.Position)

				if headOn then
					e.headCircle.Position = Vector2.new(headScreen.X, headScreen.Y)
					e.headCircle.Radius = math.max(height * 0.13, 6)
				else
					e.headCircle.Visible = false
				end
			end
		end
	end

	-- вертикальный HP-бар слева
	if inRange and e.healthBg and e.healthFill then
		e.healthBg.Visible = S.espHealth == true
		e.healthFill.Visible = S.espHealth == true

		if S.espHealth then
			local hpPct = math.clamp(parts.Hum.Health / parts.Hum.MaxHealth, 0, 1)
			local barW = 5
			local barH = math.min(height, 400)
			local barX = x - barW - 5
			local barY = y

			e.healthBg.Size = Vector2.new(barW, barH)
			e.healthBg.Position = Vector2.new(barX, barY)

			e.healthFill.Color = Color3.fromRGB(
				math.floor(255 * (1 - hpPct)),
				math.floor(255 * hpPct),
				0
			)
			e.healthFill.Size = Vector2.new(barW - 2, barH * hpPct)
			e.healthFill.Position = Vector2.new(barX + 1, barY + (barH * (1 - hpPct)))
		end
	end

	-- ник и дистанция
	if e.name and e.distance then
		e.name.Visible = S.espTags == true
		e.distance.Visible = S.espTags == true

		if S.espTags then
			e.name.Text = plr.Name
			e.name.Position = Vector2.new(x + width / 2, y - 18)

			e.distance.Text = string.format("[%d]", math.floor(distance))
			e.distance.Position = Vector2.new(x + width / 2, y + math.min(height, 400) + 4)
		end
	end
end

local function updateEsp(dt)
	if not S.esp then
		if next(espPool) ~= nil then
			clearEsp()
		end
		return
	end

	if not hasDrawing then
		return
	end

	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end

	local camPos = cam.CFrame.Position
	local seen = {}

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			local sameTeam = S.espTeam and player.Team ~= nil and plr.Team == player.Team

			if not sameTeam then
				local char = plr.Character

				if char then
					local e = espPool[char]

					if not e then
						e = espCreateElements()
						espPool[char] = e
					end

					seen[char] = true
					updatePlayerEsp(e, plr, camPos)
				end
			end
		end
	end

	for char in pairs(espPool) do
		if not seen[char] or not char.Parent then
			destroyEntry(char)
		end
	end
end

local function setEsp(on)
	S.esp = on

	if not on then
		clearEsp()
	end
end

-- ===================== ИСКРЫ =====================

local sparks = nil

local charLight = nil

local function refreshCharLight()
	if charLight then
		pcall(function()
			charLight:Destroy()
		end)
		charLight = nil
	end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (S.charGlow and root) then
		return
	end

	charLight = Instance.new("PointLight")
	charLight.Name = "GTC_CharLight"
	charLight.Color = ACCENT
	charLight.Range = S.charGlowRange or 14
	charLight.Brightness = 2.4
	charLight.Shadows = false
	charLight.Parent = root
end

local function refreshSparks()
	if sparks then
		pcall(function()
			sparks:Destroy()
		end)
		sparks = nil
	end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (S.sparks and root) then
		return
	end

	sparks = Instance.new("ParticleEmitter")
	sparks.Name = "GTC_Sparks"
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(ACCENT2, ACCENT)
	sparks.LightEmission = 0.9
	sparks.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.28),
		NumberSequenceKeypoint.new(1, 0),
	})
	sparks.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	sparks.Lifetime = NumberRange.new(0.4, 0.9)
	sparks.Rate = 26
	sparks.Speed = NumberRange.new(1, 3)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Acceleration = Vector3.new(0, -8, 0)
	sparks.Parent = root
end

-- ===================== ВИНЬЕТКА =====================

local vignetteGui = nil
local vignetteFrames = nil

local function applyVignetteStrength()
	if not vignetteFrames then
		return
	end

	local strength = math.clamp(S.vignetteStrength, 0, 1)
	local edge = strength * 0.95

	for _, item in ipairs(vignetteFrames) do
		local gradient = item.gradient
		gradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, edge),
			NumberSequenceKeypoint.new(0.55, 0.85),
			NumberSequenceKeypoint.new(1, 1),
		})
	end
end

local function refreshVignette()
	if not S.vignette then
		if vignetteGui then
			vignetteGui.Enabled = false
		end
		return
	end

	if not vignetteGui then
		vignetteGui = Instance.new("ScreenGui")
		vignetteGui.Name = "GTCVignette"
		vignetteGui.ResetOnSpawn = false
		vignetteGui.IgnoreGuiInset = true
		vignetteGui.DisplayOrder = 97
		vignetteGui.Parent = guiParent

		vignetteFrames = {}

		local specs = {
			{ size = UDim2.new(1, 0, 0, 170), pos = UDim2.fromOffset(0, 0), rotation = 90 },
			{ size = UDim2.new(1, 0, 0, 190), pos = UDim2.new(0, 0, 1, -190), rotation = 270 },
			{ size = UDim2.new(0, 150, 1, 0), pos = UDim2.fromOffset(0, 0), rotation = 0 },
			{ size = UDim2.new(0, 150, 1, 0), pos = UDim2.new(1, -150, 0, 0), rotation = 180 },
		}

		for _, spec in ipairs(specs) do
			local f = Instance.new("Frame")
			f.Size = spec.size
			f.Position = spec.pos
			f.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			f.BackgroundTransparency = 0
			f.BorderSizePixel = 0
			f.ZIndex = 1
			f.Parent = vignetteGui

			local g = Instance.new("UIGradient")
			g.Rotation = spec.rotation
			g.Parent = f

			table.insert(vignetteFrames, { frame = f, gradient = g })
		end
	end

	vignetteGui.Enabled = true
	applyVignetteStrength()
end

-- ===================== ЦВЕТОКОРРЕКЦИЯ =====================

local gradeEffect = nil

local function refreshGrade()
	if not S.grade then
		if gradeEffect then
			gradeEffect:Destroy()
			gradeEffect = nil
		end
		return
	end

	if not gradeEffect then
		gradeEffect = Instance.new("ColorCorrectionEffect")
		gradeEffect.Name = "GTC_Grade"
		gradeEffect.Parent = Lighting
	end

	gradeEffect.Saturation = S.gradeSat
	gradeEffect.Contrast = S.gradeContrast
	gradeEffect.Brightness = S.gradeBri
	gradeEffect.TintColor = S.gradeTint or Color3.fromRGB(255, 255, 255)
end

local function applyGradePreset(name)
	if name == "cinema" then
		S.grade = true
		S.gradeSat = -0.15
		S.gradeContrast = 0.14
		S.gradeBri = -0.02
		S.gradeTint = Color3.fromRGB(255, 242, 228)
	elseif name == "neon" then
		S.grade = true
		S.gradeSat = 0.35
		S.gradeContrast = 0.2
		S.gradeBri = 0.02
		S.gradeTint = Color3.fromRGB(228, 236, 255)
	elseif name == "night" then
		S.grade = true
		S.gradeSat = -0.35
		S.gradeContrast = 0.22
		S.gradeBri = -0.06
		S.gradeTint = Color3.fromRGB(176, 196, 255)
	elseif name == "matrix" then
		S.grade = true
		S.gradeSat = 0.4
		S.gradeContrast = 0.16
		S.gradeBri = 0
		S.gradeTint = Color3.fromRGB(180, 255, 200)
	else
		S.grade = false
		S.gradeSat = 0
		S.gradeContrast = 0
		S.gradeBri = 0
		S.gradeTint = Color3.fromRGB(255, 255, 255)
	end

	refreshGrade()

	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end

-- ===================== ВРЕМЯ СУТОК =====================

local function applySkyPreset(name)
	local time = 14

	if name == "sunset" then
		time = 18.1
	elseif name == "night" then
		time = 0.5
	elseif name == "neon" then
		time = 2
	end

	S.clockTime = time
	Lighting.ClockTime = time

	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end

-- ===================== МОЛНИИ =====================

local flashGui = nil
local flashFrame = nil

local function ensureFlash()
	if flashGui then
		return
	end

	flashGui = Instance.new("ScreenGui")
	flashGui.Name = "GTCFlash"
	flashGui.ResetOnSpawn = false
	flashGui.IgnoreGuiInset = true
	flashGui.DisplayOrder = 96
	flashGui.Enabled = false
	flashGui.Parent = guiParent

	flashFrame = Instance.new("Frame")
	flashFrame.Size = UDim2.new(1, 0, 1, 0)
	flashFrame.BackgroundColor3 = Color3.fromRGB(225, 235, 255)
	flashFrame.BackgroundTransparency = 1
	flashFrame.BorderSizePixel = 0
	flashFrame.Parent = flashGui
end

local function strike()
	ensureFlash()

	flashGui.Enabled = true
	flashFrame.BackgroundTransparency = 0.55

	TweenService:Create(
		flashFrame,
		TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ BackgroundTransparency = 1 }
	):Play()

	task.delay(0.35, function()
		if flashFrame and flashFrame.BackgroundTransparency > 0.99 then
			flashGui.Enabled = false
		end
	end)
end

local lightningTimer = 0

local function updateLightning(dt)
	if not S.lightning then
		return
	end

	lightningTimer = lightningTimer + dt
	if lightningTimer < 4 then
		return
	end

	lightningTimer = 0

	if math.random() < 0.35 then
		strike()
	end
end

-- ===================== ПЕРСОНАЖ: НОВЫЕ ЭФФЕКТЫ =====================

local function refreshCharacterVisuals()
	refreshSparks()
	refreshCharLight()
	applyFreezeAnim()
end

player.CharacterAdded:Connect(function()
	task.defer(function()
		pcall(refreshCharacterVisuals)
		pcall(refreshChams)
		pcall(refreshAura)
	end)
end)

	return {
		applyFreezeAnim = applyFreezeAnim,
		setFreezeAnim = setFreezeAnim,
		updateEsp = updateEsp,
		setEsp = setEsp,
		refreshSparks = refreshSparks,
		refreshCharLight = refreshCharLight,
		refreshVignette = refreshVignette,
		applyVignetteStrength = applyVignetteStrength,
		refreshGrade = refreshGrade,
		applyGradePreset = applyGradePreset,
		applySkyPreset = applySkyPreset,
		updateLightning = updateLightning,
		setCharLightRange = function(range)
			if charLight then
				charLight.Range = range
			end
		end,
		resetLightning = function()
			lightningTimer = 0
		end,
	}
end)()

local applyFreezeAnim = FX.applyFreezeAnim
local setFreezeAnim = FX.setFreezeAnim
local updateEsp = FX.updateEsp
local setEsp = FX.setEsp
local refreshSparks = FX.refreshSparks
local refreshCharLight = FX.refreshCharLight
local refreshVignette = FX.refreshVignette
local applyVignetteStrength = FX.applyVignetteStrength
local refreshGrade = FX.refreshGrade
local applyGradePreset = FX.applyGradePreset
local applySkyPreset = FX.applySkyPreset
local updateLightning = FX.updateLightning
local setCharLightRange = FX.setCharLightRange
local resetLightning = FX.resetLightning

-- ===================== ЗИМА (снегопад и сияние) =====================
--
-- Полностью экранная зима: снегопад в три слоя глубины, северное сияние
-- из пяти полос и морозные углы. Мир не трогаем, физику не грузим.

local WINTER = (function()

local gui = nil
local flakes = {}
local aurora = {}
local time = 0
local tick = 0

local FLAKES = 46

local function clear()
	if gui then
		gui:Destroy()
	end

	gui = nil
	flakes = {}
	aurora = {}
end

local function addFlake(i)
	local size = 2 + (i % 4)

	local f = Instance.new("Frame")
	f.Size = UDim2.fromOffset(size, size)
	f.BackgroundColor3 = Color3.fromRGB(240, 248, 255)
	f.BackgroundTransparency = 0.12 + (i % 5) * 0.12
	f.BorderSizePixel = 0
	f.ZIndex = 2
	f.Parent = gui

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = f

	flakes[i] = {
		frame = f,
		x = math.random(),
		y = math.random(),
		speed = 0.035 + (i % 7) * 0.014,
		drift = 0.008 + (i % 3) * 0.006,
		phase = i * 0.7,
	}
end

local function addAurora(i)
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0)
	f.Position = UDim2.fromScale(0.5, -0.18)
	f.Size = UDim2.fromScale(0.92, 0.26)
	f.Rotation = -18 + i * 9
	f.BackgroundColor3 = (i % 2 == 0)
		and Color3.fromRGB(120, 255, 205)
		or Color3.fromRGB(120, 190, 255)
	f.BorderSizePixel = 0
	f.ZIndex = 1
	f.Parent = gui

	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.45, 0.82),
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Parent = f

	aurora[i] = { frame = f, phase = i * 1.3 }
end

local function addEdge(x, y, sx, sy, rotation)
	local f = Instance.new("Frame")
	f.Position = UDim2.fromScale(x, y)
	f.Size = UDim2.fromScale(sx, sy)
	f.BackgroundColor3 = Color3.fromRGB(226, 242, 255)
	f.BorderSizePixel = 0
	f.ZIndex = 3
	f.Parent = gui

	local g = Instance.new("UIGradient")
	g.Rotation = rotation
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.45),
		NumberSequenceKeypoint.new(0.55, 0.88),
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Parent = f
end

local function build()
	clear()

	gui = Instance.new("ScreenGui")
	gui.Name = "CastWinter"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 90
	gui.Parent = guiParent

	-- холодный тон поверх плейса
	local tint = Instance.new("Frame")
	tint.Size = UDim2.fromScale(1, 1)
	tint.BackgroundColor3 = Color3.fromRGB(120, 170, 230)
	tint.BackgroundTransparency = 0.93
	tint.BorderSizePixel = 0
	tint.ZIndex = 0
	tint.Parent = gui

	for i = 1, 5 do
		addAurora(i)
	end

	for i = 1, FLAKES do
		addFlake(i)
	end

	addEdge(0, 0, 1, 0.18, 90)
	addEdge(0, 0.82, 1, 0.18, 270)
	addEdge(0, 0, 0.12, 1, 0)
	addEdge(0.88, 0, 0.12, 1, 180)
end

local function update(dt)
	if not S.winter then
		return
	end

	if not gui or not gui.Parent then
		build()
		return
	end

	-- 30 Гц хватает: снежинки всё равно мелкие
	tick = tick + (dt or 0)
	if tick < 0.033 then
		return
	end

	local step = tick
	tick = 0
	time = time + step

	for i = 1, #flakes do
		local fl = flakes[i]

		fl.y = fl.y + fl.speed * step
		if fl.y > 1.05 then
			fl.y = -0.05
			fl.x = math.random()
		end

		fl.x = fl.x + math.sin(time * 0.6 + fl.phase) * fl.drift * step
		if fl.x > 1.05 then
			fl.x = -0.05
		elseif fl.x < -0.05 then
			fl.x = 1.05
		end

		fl.frame.Position = UDim2.fromScale(fl.x, fl.y)
	end

	for i = 1, #aurora do
		local a = aurora[i]
		local x = 0.5 + math.sin(time * 0.08 + a.phase) * 0.2
		a.frame.Position = UDim2.fromScale(x, -0.18 + math.sin(time * 0.06 + i) * 0.02)
	end
end

local function setEnabled(on)
	S.winter = on

	if on then
		build()
	else
		clear()
	end
end

return {
	update = update,
	setEnabled = setEnabled,
	refresh = function()
		if S.winter then
			build()
		end
	end,
}
end)()

-- ===================== СНЕЖИНКИ + ЗОЛОТОЙ СЛЕД =====================
--
-- Всё локальное: чужие игроки этого не видят. Частица-носитель живёт
-- в персонаже и каждый кадр едет за корнем, поэтому эффект не отстаёт.

local ATMOS = (function()

local part = nil
local snowFx = nil
local goldFx = nil

local function destroy()
	if part then
		part:Destroy()
	end

	part = nil
	snowFx = nil
	goldFx = nil
end

local function build()
	destroy()

	local char = player.Character
	if not char then
		return
	end

	part = Instance.new("Part")
	part.Name = "CastCharFx"
	part.Size = Vector3.new(10, 1, 10)
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Massless = true
	part.Parent = char

	snowFx = Instance.new("ParticleEmitter")
	snowFx.Name = "CastFlakes"
	snowFx.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	snowFx.Color = ColorSequence.new(Color3.fromRGB(236, 248, 255))
	snowFx.LightEmission = 0.35
	snowFx.LightInfluence = 0.5
	snowFx.Size = NumberSequence.new(0.14)
	snowFx.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(0.7, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})
	snowFx.Lifetime = NumberRange.new(1.6, 2.8)
	snowFx.Rate = 24
	snowFx.Speed = NumberRange.new(0.4, 1.2)
	snowFx.SpreadAngle = Vector2.new(180, 180)
	snowFx.Acceleration = Vector3.new(0, -6, 0)
	snowFx.Enabled = S.charSnow and true or false
	snowFx.Parent = part

	goldFx = Instance.new("ParticleEmitter")
	goldFx.Name = "CastGold"
	goldFx.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	goldFx.Color = ColorSequence.new(Color3.fromRGB(255, 214, 140))
	goldFx.LightEmission = 0.9
	goldFx.LightInfluence = 0.2
	goldFx.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.22),
		NumberSequenceKeypoint.new(1, 0.02),
	})
	goldFx.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(1, 1),
	})
	goldFx.Lifetime = NumberRange.new(0.9, 1.6)
	goldFx.Rate = 16
	goldFx.Speed = NumberRange.new(0.2, 0.8)
	goldFx.SpreadAngle = Vector2.new(180, 180)
	goldFx.Acceleration = Vector3.new(0, 2.2, 0)
	goldFx.Enabled = S.goldTrail and true or false
	goldFx.Parent = part
end

local function refresh()
	if S.charSnow or S.goldTrail then
		build()
	else
		destroy()
	end
end

local function setSnow(on)
	S.charSnow = on
	refresh()
end

local function setGold(on)
	S.goldTrail = on
	refresh()
end

local function update(dt)
	if not (S.charSnow or S.goldTrail) then
		return
	end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if not root then
		if part then
			destroy()
		end
		return
	end

	if not part or not part.Parent then
		build()
		return
	end

	part.CFrame = CFrame.new(root.Position)
end

return {
	update = update,
	refresh = refresh,
	setSnow = setSnow,
	setGold = setGold,
}
end)()

-- ===================== ЭМОЦИИ =====================
--
-- Любая эмоция по ID анимации. Играем на своём Animator: для своего
-- персонажа Roblox реплицирует анимацию, так что её видят и другие.

local EMOTE = (function()

local LIST = {
	{ name = "Волна", id = 507770239 },
	{ name = "Указать", id = 507770453 },
	{ name = "Танец", id = 507771019 },
	{ name = "Танец 2", id = 507776043 },
	{ name = "Танец 3", id = 507777826 },
	{ name = "Смех", id = 507770818 },
	{ name = "Победа", id = 507770677 },
	{ name = "Честь", id = 507770365 },
	{ name = "Топот", id = 507777377 },
	{ name = "Dab", id = 248263260 },
	{ name = "Floss", id = 591597640 },
	{ name = "Orange Justice", id = 764297494 },
}

local function stop()
	if EMOTE_TRACK then
		pcall(function()
			EMOTE_TRACK:Stop(0.15)
		end)
		EMOTE_TRACK = nil
	end
end

local function play(id)
	local num = tonumber(id)

	if not num then
		local digits = tostring(id or ""):match("(%d+)")
		num = digits and tonumber(digits) or nil
	end

	if not num then
		return
	end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end

	local animator = hum:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = hum
	end

	local anim = Instance.new("Animation")
	anim.AnimationId = "rbxassetid://" .. tostring(num)

	local ok, loaded = pcall(function()
		return animator:LoadAnimation(anim)
	end)

	if not ok or not loaded then
		return
	end

	stop()

	EMOTE_TRACK = loaded
	EMOTE_TRACK.Priority = Enum.AnimationPriority.Action4
	EMOTE_TRACK.Looped = false

	pcall(function()
		EMOTE_TRACK:Play(0.15, 1, 1)
	end)

	-- когда эмоция доиграла — снимаем флаг, T-поза возвращается сама
	EMOTE_TRACK.Stopped:Connect(function()
		if EMOTE_TRACK == loaded then
			EMOTE_TRACK = nil
		end
	end)
end

return {
	play = play,
	stop = stop,
	list = LIST,
}
end)()


-- ===================== НОУКЛИП + T-ПОЗА =====================
--
-- Полёт сквозь стены. T-поза включается тумблером «T-поза в ноуклипе»
-- (по умолчанию включён) и живёт вместе с NoClip:
--   * у всех частей CanCollide = false — сквозь стены;
--   * PlatformStand + AutoRotate = false — игра не тащит и не крутит;
--   * T-поза — руки в стороны, персонаж смотрит в камеру;
--   * ПКМ (если включена разморозка) — анимации играют, персонаж смотрит
--     вперёд, пока кнопка зажата;
--   * движение плавное: скорость подтягивается к нужной, а не прыгает.

local noclipSaved = {}

-- Список частей кэшируется: GetDescendants() каждый кадр — это сотни
-- аллокаций в секунду и самая заметная просадка в полёте. Пересканируем
-- не чаще 4 раз в секунду (вдруг выдали инструмент или надели аксессуар),
-- в остальное время просто гасим коллизии по готовому списку.
local noclipCache = { char = nil, parts = nil, at = 0 }

local function updateNoclip()
	if not S.noclip then
		return
	end

	local char = player.Character
	if not char then
		return
	end

	local now = os.clock()
	local cache = noclipCache

	if char ~= cache.char or now >= cache.at then
		cache.char = char
		cache.at = now + 0.25

		local parts = cache.parts or {}
		local count = 0

		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") then
				count = count + 1
				parts[count] = d
			end
		end

		-- хвост старого списка не держим: он удерживал бы удалённые части
		for i = count + 1, #parts do
			parts[i] = nil
		end

		cache.parts = parts
	end

	local parts = cache.parts
	if parts then
		for _, p in ipairs(parts) do
			-- Запоминаем исходное состояние и для частей, появившихся уже
			-- во время ноуклипа (инструмент, аксессуар). Иначе после
			-- выключения они навсегда остались бы «сквозными».
			if noclipSaved[p] == nil then
				noclipSaved[p] = p.CanCollide
			end
			if p.CanCollide then
				p.CanCollide = false
			end
		end
	end
end

local function setNoclip(on)
	S.noclip = on

	-- T-поза живёт вместе с NoClip, но только если включён её тумблер
	S.rmbUnfreezeActive = false
	S.tpose = on and S.tposeEnabled and true or false
	S.freezeAnim = on and S.tposeEnabled and true or false

	local char = player.Character

	pcall(setTPose, S.tpose)
	pcall(applyFreezeAnim)

	if on then
		noclipSaved = {}

		if char then
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("BasePart") then
					noclipSaved[d] = d.CanCollide
					d.CanCollide = false
				end
			end
		end

		S.faceCam = true
		S.flyVel = Vector3.zero
		S.flyPos = nil

		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			pcall(function()
				hum.PlatformStand = true
				hum.AutoRotate = false
				hum.WalkSpeed = 0
			end)
		end
	else
		local restored = {}

		for part, value in pairs(noclipSaved) do
			if part.Parent then
				restored[part] = true
				pcall(function()
					part.CanCollide = value
				end)
			end
		end

		noclipSaved = {}

		-- если персонаж успел респавнуться, части новые и в таблице их нет;
		-- уже восстановленные не трогаем, иначе вернули бы «сквозной» хвост
		if char then
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("BasePart") and not restored[d] then
					pcall(function()
						d.CanCollide = true
					end)
				end
			end
		end

		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			pcall(function()
				hum.PlatformStand = false
				hum.AutoRotate = true
				hum.WalkSpeed = 16
			end)
		end

		S.faceCam = false
		S.flyVel = nil
		S.flyPos = nil
	end
end

-- ПКМ в ноуклипе: разморозить анимации и смотреть вперёд, пока держишь.
local function setRmbUnfreeze(active)
	active = active and true or false

	if S.rmbUnfreezeActive == active then
		return
	end

	S.rmbUnfreezeActive = active

	if not S.noclip then
		return
	end

	if active then
		if S.tpose then
			pcall(setTPose, false)
		end
	elseif S.tposeEnabled then
		pcall(setTPose, true)
	end

	pcall(applyFreezeAnim)
end

UserInputService.InputBegan:Connect(function(input, processed)
	if input.UserInputType ~= Enum.UserInputType.MouseButton2 then
		return
	end

	if processed or S.menuOpen then
		return
	end

	if S.noclip and S.rmbUnfreeze then
		setRmbUnfreeze(true)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		setRmbUnfreeze(false)
	end
end)

-- после респавна возвращаем ноуклип и T-позу на нового персонажа
player.CharacterAdded:Connect(function()
	task.defer(function()
		if S.noclip then
			pcall(setNoclip, true)
		end
	end)
end)

-- ===================== НОУКЛИП: ПОЛЁТ =====================
--
-- Управление: WASD (вперёд — куда смотрит камера), Space / Ctrl,
-- Shift быстрее, Alt медленнее.

local function updateFly(dt)
	if not S.noclip then
		return
	end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local cam = Workspace.CurrentCamera
	if not (root and cam) then
		return
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		if not hum.PlatformStand then
			hum.PlatformStand = true
		end
		if hum.AutoRotate then
			hum.AutoRotate = false
		end
	end

	local look = cam.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude > 0.001 then
		flat = flat.Unit
	else
		flat = Vector3.new(0, 0, -1)
	end

	local right = Vector3.new(-flat.Z, 0, flat.X)
	local move = Vector3.zero

	if UserInputService:IsKeyDown(Enum.KeyCode.W) then
		move = move + look
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then
		move = move - look
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then
		move = move + right
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then
		move = move - right
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		move = move + Vector3.new(0, 1, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
		move = move - Vector3.new(0, 1, 0)
	end

	local speed = S.flySpeed or 60
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
		speed = speed * 2
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) then
		speed = speed * 0.35
	end

	local desired = move.Magnitude > 0.01 and move.Unit * speed or Vector3.zero

	-- плавный разгон/торможение: без дёрганья на старте и остановке
	local vel = S.flyVel or Vector3.zero
	local k = math.clamp(dt * 10, 0, 1)
	vel = vel + (desired - vel) * k
	S.flyVel = vel

	-- Своя позиция вместо root.Position: физика успевает уронить персонажа
	-- на долю студы между кадрами, из-за этого в ноуклипе тянуло вниз.
	-- Если игру всё-таки телепортировало (спавн, скрипт плейса) — принимаем
	-- новую позицию, иначе персонажа унесло бы обратно.
	if S.flyPos and (root.Position - S.flyPos).Magnitude > 60 then
		S.flyPos = root.Position
	end

	local pos = (S.flyPos or root.Position) + vel * dt
	S.flyPos = pos

	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero

	-- Поворот: в T-позе смотрим в камеру, с ПКМ-разморозкой (или без
	-- T-позы) — вперёд, туда же, куда смотрит камера.
	local targetRot

	if S.tpose and not S.rmbUnfreezeActive then
		targetRot = cam.CFrame.Rotation * CFrame.Angles(0, math.pi, 0)
	else
		targetRot = cam.CFrame.Rotation
	end

	local curRot = root.CFrame - root.CFrame.Position
	local smooth = 1 - math.exp(-22 * math.clamp(dt, 0, 0.1))
	local newRot = curRot:Lerp(targetRot, smooth)

	root.CFrame = CFrame.new(pos) * newRot
end

-- ===================== ДОП. ВИЗУАЛ =====================
--
-- Кольцо под ногами, скан-линии, снег на экране и круг FOV для аима.
-- Всё чисто клиентское: части не сталкиваются и не запрашиваются физикой.

local EXTRA = (function()

local ring = nil

local function refreshRing()
	if ring then
		ring:Destroy()
		ring = nil
	end

	ringPos = nil

	if not S.ring then
		return
	end

	local part = Instance.new("Part")
	part.Name = "CastRing"
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(0.15, 7, 7)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = ACCENT
	part.Transparency = 0.25
	part.CFrame = CFrame.new(0, -500, 0)
	part.Parent = Workspace

	ring = part
end

local ringPos = nil

local function updateRing()
	if not ring then
		return
	end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if not root then
		ringPos = nil
		ring.CFrame = CFrame.new(0, -500, 0)
		return
	end

	local pos = root.Position - Vector3.new(0, 2.7, 0)

	if ringPos and ringPos == pos then
		return
	end

	ringPos = pos
	ring.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
end

local snowGui = nil
local snowFlakes = nil

local function refreshSnow()
	if snowGui then
		snowGui:Destroy()
		snowGui = nil
		snowFlakes = nil
	end

	if not S.screenSnow then
		return
	end

	local g = Instance.new("ScreenGui")
	g.Name = "CastSnow"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.DisplayOrder = 97
	g.Parent = guiParent
	snowGui = g
	snowFlakes = {}

	for _ = 1, 46 do
		local f = Instance.new("TextLabel")
		f.Size = UDim2.fromOffset(12, 12)
		f.BackgroundTransparency = 1
		f.Font = Enum.Font.GothamMedium
		f.TextSize = 10
		f.TextColor3 = Color3.fromRGB(238, 243, 255)
		f.TextTransparency = 0.3
		f.Text = "•"
		f.Position = UDim2.fromScale(math.random(), math.random())
		f.Parent = g

		table.insert(snowFlakes, {
			label = f,
			x = math.random(),
			y = math.random(),
			speed = 0.04 + math.random() * 0.12,
			drift = (math.random() - 0.5) * 0.04,
		})
	end
end

local snowAt = 0

local function updateSnow(dt)
	if not snowFlakes then
		return
	end

	-- 46 подписей поверх экрана: пересчитываем 30 раз в секунду, глазу
	-- этого хватает, а лишние 1380 записей в секунду уходят
	snowAt = snowAt + dt
	if snowAt < 0.033 then
		return
	end

	dt = snowAt
	snowAt = 0

	for _, f in ipairs(snowFlakes) do
		f.y = f.y + f.speed * dt
		f.x = f.x + f.drift * dt

		if f.y > 1.02 then
			f.y = -0.02
			f.x = math.random()
		end
		if f.x < -0.02 then
			f.x = 1.02
		elseif f.x > 1.02 then
			f.x = -0.02
		end

		f.label.Position = UDim2.fromScale(f.x, f.y)
	end
end

local scanGui = nil

local function refreshScanlines()
	if scanGui then
		scanGui:Destroy()
		scanGui = nil
	end

	if not S.scanlines then
		return
	end

	local g = Instance.new("ScreenGui")
	g.Name = "CastScan"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.DisplayOrder = 96
	g.Parent = guiParent

	for i = 0, 74 do
		local line = Instance.new("Frame")
		line.Size = UDim2.new(1, 0, 0, 1)
		line.Position = UDim2.new(0, 0, i / 74, 0)
		line.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		line.BackgroundTransparency = 0.9
		line.BorderSizePixel = 0
		line.Parent = g
	end

	scanGui = g
end

local fovGui = nil
local fovAimRing = nil
local fovAimLabel = nil
local fovAimPx = -1
local fovRetryAt = 0

local updateFov
local refreshFov

function updateFov()
	local showAim = S.drawFov and S.aim

	if not showAim then
		if fovGui then
			fovGui.Enabled = false
		end
		return
	end

	if fovGui and not fovGui.Enabled then
		fovGui.Enabled = true
	end

	if not fovAimRing then
		-- GUI мог снести респавн или сама игра — поднимаем заново
		local now = os.clock()
		if now >= fovRetryAt then
			fovRetryAt = now + 0.5
			refreshFov()
		end
		return
	end

	if not fovGui or not fovGui.Parent then
		fovAimRing = nil
		fovGui = nil
		return
	end

	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end

	local vp = cam.ViewportSize
	local vh = vp.Y

	if vh <= 0 then
		return
	end

	local aimDeg = math.clamp(S.aimFov or 120, 2, 179)
	local camFov = math.clamp(cam.FieldOfView, 1, 120)

	-- Если FOV больше FOV камеры (120° против 70°), честный радиус уезжает
	-- за границы экрана. Раньше он прижимался к краю — и слайдер «не работал»:
	-- круг стоял на месте на всём диапазоне. Теперь радиус честный до ~85%
	-- экрана, а дальше плавно сжимается к краю. Круг всегда в кадре.
	local maxR = math.min(vp.X, vh) / 2 - 8

	if maxR < 30 then
		maxR = 30
	end

	local function radiusPx(deg)
		-- радиус в пикселях: tan(aim/2) / tan(camFov/2) * (высота экрана / 2)
		local r = math.tan(math.rad(deg) / 2) / math.tan(math.rad(camFov) / 2) * (vh / 2)
		local soft0 = maxR * 0.85
		local span = maxR - soft0
		local rVis

		if r <= soft0 then
			rVis = r
		else
			rVis = soft0 + span * (1 - math.exp(-(r - soft0) / span))
		end

		return math.clamp(rVis, 14, maxR)
	end

	-- смена Size — это пересчёт раскладки GUI. 60 раз в секунду он не нужен:
	-- пишем только когда радиус реально сдвинулся хотя бы на пиксель
	local function applyRing(ring, label, deg, pxCache, tag)
		if not (ring and ring.Parent) then
			return pxCache
		end

		local px = math.floor(radiusPx(deg) + 0.5)

		if px ~= pxCache then
			pxCache = px
			ring.Size = UDim2.fromOffset(px * 2, px * 2)
		end

		if label then
			local text = tag .. " " .. math.floor(deg + 0.5) .. "°"

			if deg > camFov + 1 then
				text = text .. " · шире камеры"
			end

			if label.Text ~= text then
				label.Text = text
			end
		end

		return pxCache
	end

	if showAim and fovAimRing then
		fovAimRing.Visible = true
		fovAimPx = applyRing(fovAimRing, fovAimLabel, aimDeg, fovAimPx, "AIM FOV")
	elseif fovAimRing then
		fovAimRing.Visible = false
	end
end

function refreshFov()
	if fovGui then
		fovGui:Destroy()
		fovGui = nil
	end

	fovAimRing = nil
	fovAimLabel = nil
	fovAimPx = -1

	if not S.drawFov then
		return
	end

	local g = Instance.new("ScreenGui")
	g.Name = "CastFov"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.DisplayOrder = 95
	g.Parent = guiParent
	fovGui = g

	local function makeRing(name, color)
		local circle = Instance.new("Frame")
		circle.Name = name
		circle.AnchorPoint = Vector2.new(0.5, 0.5)
		circle.Position = UDim2.fromScale(0.5, 0.5)
		circle.BackgroundTransparency = 1
		circle.BorderSizePixel = 0
		circle.Visible = false
		circle.Parent = g

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = circle

		-- мягкое свечение: отдельный кадр-близнец, чтобы не зависеть от
		-- второго UIStroke (Roblox не всегда рисует несколько обводок сразу)
		local glowFrame = Instance.new("Frame")
		glowFrame.Size = UDim2.fromScale(1, 1)
		glowFrame.BackgroundTransparency = 1
		glowFrame.BorderSizePixel = 0
		glowFrame.Parent = circle

		local glowCorner = Instance.new("UICorner")
		glowCorner.CornerRadius = UDim.new(1, 0)
		glowCorner.Parent = glowFrame

		local glowStroke = Instance.new("UIStroke")
		glowStroke.Color = color
		glowStroke.Thickness = 7
		glowStroke.Transparency = 0.82
		glowStroke.Parent = glowFrame

		-- сама линия круга
		local stroke = Instance.new("UIStroke")
		stroke.Color = color
		stroke.Thickness = 2
		stroke.Transparency = 0
		stroke.Parent = circle

		local label = Instance.new("TextLabel")
		label.Name = "Caption"
		label.AnchorPoint = Vector2.new(0.5, 1)
		label.Position = UDim2.new(0.5, 0, 0, -8)
		label.Size = UDim2.fromOffset(200, 16)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 12
		label.TextColor3 = color
		label.TextTransparency = 0.1
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.Text = ""
		label.Parent = circle

		return circle, label
	end

	fovAimRing, fovAimLabel = makeRing("RingAim", ACCENT)

	updateFov()
end

local afkTimer = 0

-- Родные значения персонажа: пока тумблер выключен, скрипт не лезет
-- в WalkSpeed / JumpPower, а когда тумблер гасят — возвращает как было.
local moveState = setmetatable({}, { __mode = "k" })

local function moveSnapshot(hum)
	local st = moveState[hum]

	if not st then
		-- ноль в снимок не берём: это может быть наш же ноль из ноуклипа
		local w = hum.WalkSpeed
		local jp = hum.JumpPower
		local jh = hum.JumpHeight

		st = {
			walk = (w and w > 0) and w or 16,
			useJumpPower = hum.UseJumpPower,
			jumpPower = (jp and jp > 0) and jp or 50,
			jumpHeight = (jh and jh > 0) and jh or 7.2,
			walkDriven = false,
			jumpDriven = false,
		}
		moveState[hum] = st
	end

	return st
end

local function updateMovement(dt)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if hum and hum.Health > 0 then
		local st = moveSnapshot(hum)
		local zero = S.noclip or S.freecam

		-- Снимок родных значений. Пока мы сами держим скорость в нуле
		-- (ноуклип / фрикам), снимок НЕ обновляем: иначе в него попадёт
		-- наш же ноль и после выхода персонаж навсегда останется стоять —
		-- приходилось вручную включать «Скорость» в меню.
		if not st.walkDriven and not zero then
			st.walk = hum.WalkSpeed
		end
		if not st.jumpDriven and not zero then
			st.useJumpPower = hum.UseJumpPower
			st.jumpPower = hum.JumpPower
			st.jumpHeight = hum.JumpHeight
		end

		-- СКОРОСТЬ
		if zero then
			if hum.WalkSpeed ~= 0 then
				hum.WalkSpeed = 0
			end
			st.walkDriven = true
		elseif S.walkEnabled then
			local ws = S.walkSpeed or 16

			if math.abs(hum.WalkSpeed - ws) > 0.5 then
				hum.WalkSpeed = ws
			end

			st.walkDriven = true
		elseif st.walkDriven then
			local back = st.walk

			if not back or back <= 0 then
				back = 16
			end

			hum.WalkSpeed = back
			st.walkDriven = false
		end

		-- ПРЫЖОК
		if S.freecam then
			if hum.UseJumpPower then
				if hum.JumpPower ~= 0 then
					hum.JumpPower = 0
				end
			elseif hum.JumpHeight ~= 0 then
				hum.JumpHeight = 0
			end

			st.jumpDriven = true
		elseif S.jumpEnabled and not zero then
			local jp = S.jumpPower or 50

			if hum.UseJumpPower then
				if math.abs(hum.JumpPower - jp) > 0.5 then
					hum.JumpPower = jp
				end
			else
				local g = math.max(Workspace.Gravity, 1)
				local jh = (jp * jp) / (2 * g)

				if math.abs(hum.JumpHeight - jh) > 0.5 then
					hum.JumpHeight = jh
				end
			end

			st.jumpDriven = true
		elseif st.jumpDriven then
			local jp = st.jumpPower
			local jh = st.jumpHeight

			hum.UseJumpPower = st.useJumpPower
			hum.JumpPower = (jp and jp > 0) and jp or 50
			hum.JumpHeight = (jh and jh > 0) and jh or 7.2
			st.jumpDriven = false
		end
	end

	if S.antiAfk then
		afkTimer = afkTimer + dt
		if afkTimer >= 45 then
			afkTimer = 0
			pcall(function()
				local vu = game:GetService("VirtualUser")
				vu:CaptureController()
				vu:ClickButton2(Vector2.new())
			end)
		end
	else
		afkTimer = 0
	end
end

return {
	updateMovement = updateMovement,
	refreshRing = refreshRing,
	updateRing = updateRing,
	refreshSnow = refreshSnow,
	updateSnow = updateSnow,
	refreshScanlines = refreshScanlines,
	refreshFov = refreshFov,
	updateFov = updateFov,
}
end)()

local refreshRing = EXTRA.refreshRing
local updateRing = EXTRA.updateRing
local refreshSnow = EXTRA.refreshSnow
local updateSnow = EXTRA.updateSnow
local refreshScanlines = EXTRA.refreshScanlines
local refreshFov = EXTRA.refreshFov
local updateFov = EXTRA.updateFov
local updateMovement = EXTRA.updateMovement

-- заполняется ниже, когда создаются экранные кнопки биндов
local refreshMobileBinds = nil

local UI = (function()

-- ===================== МЕНЮ (GTC NEO) =====================
--
-- Новый вид: широкая тёмная карточка, слева три панели-рейла с иконками,
-- сверху по центру название вкладки с декоративными «крыльями», ниже —
-- строки в две колонки. Активный элемент белый, синего нет.

boot("перед созданием меню")

local gui = Instance.new("ScreenGui")
gui.Name = "GTCVisuals"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.Parent = guiParent

-- окно: тень + сама карточка, чтобы можно было красиво анимировать открытие
local window = Instance.new("Frame")
window.Name = "Window"
window.Size = UDim2.fromOffset(CARD_W, CARD_H + 10)
window.Position = UDim2.fromOffset(40, 40)
window.BackgroundTransparency = 1
window.Active = true
window.Parent = gui

local windowScale = Instance.new("UIScale")
windowScale.Scale = 1
windowScale.Parent = window

-- Подгоняем меню под экран: на телефоне 704 px не влезают, поэтому
-- масштаб считается от вьюпорта. На ПК обычно остаётся 1.
local function fitScale()
	local cam = Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local s = math.min((vp.X - 28) / CARD_W, (vp.Y - 28) / (CARD_H + 10))

	if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
		s = math.min(s, 0.88)
	end

	return math.clamp(s, 0.45, 1)
end

local baseScale = fitScale()
windowScale.Scale = baseScale

-- На телефоне ставим меню по центру: фиксированные 40,40 при уменьшенном
-- масштабе уводили низ карточки за экран.
local function centerWindowOnTouch()
	if not IS_TOUCH then
		return
	end

	local cam = Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local sw = CARD_W * baseScale
	local sh = (CARD_H + 10) * baseScale

	window.Position = UDim2.fromOffset(
		math.max(8, (vp.X - sw) * 0.5),
		math.max(8, (vp.Y - sh) * 0.5)
	)
end

centerWindowOnTouch()

-- На телефоне клавиши Insert нет: без экранной кнопки меню после закрытия
-- не открыть. Кнопка видна только на тач-устройствах и только когда меню
-- закрыто; на ПК её нет.
local setMenuOpen
local menuButton = nil

local shadow = Instance.new("Frame")
shadow.Size = UDim2.fromOffset(CARD_W, CARD_H)
shadow.Position = UDim2.fromOffset(0, 9)
shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
shadow.BackgroundTransparency = 0.55
shadow.BorderSizePixel = 0
shadow.Parent = window

local shadowCorner = Instance.new("UICorner")
shadowCorner.CornerRadius = UDim.new(0, 14)
shadowCorner.Parent = shadow

local card = Instance.new("Frame")
card.Name = "Card"
card.Size = UDim2.fromOffset(CARD_W, CARD_H)
card.BackgroundColor3 = BG
card.BackgroundTransparency = 0.03
card.BorderSizePixel = 0
card.ClipsDescendants = true
card.Active = true
card.Parent = window

local cardCorner = Instance.new("UICorner")
cardCorner.CornerRadius = UDim.new(0, 10)
cardCorner.Parent = card

local cardStroke = Instance.new("UIStroke")
cardStroke.Color = Color3.fromRGB(214, 232, 255)
cardStroke.Transparency = 0.55
cardStroke.Thickness = 1
cardStroke.Parent = card

local strokeGradient = Instance.new("UIGradient")
strokeGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(236, 244, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(132, 176, 224)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(236, 244, 255)),
})
strokeGradient.Rotation = 25
strokeGradient.Parent = cardStroke

-- лёгкий диагональный блик по фону
local sheen = Instance.new("Frame")
sheen.Name = "Sheen"
sheen.Size = UDim2.new(1, 0, 1, 0)
sheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sheen.BorderSizePixel = 0
sheen.ZIndex = 0
sheen.Parent = card

local sheenGradient = Instance.new("UIGradient")
sheenGradient.Rotation = 35
sheenGradient.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.82),
	NumberSequenceKeypoint.new(0.45, 0.94),
	NumberSequenceKeypoint.new(0.75, 1),
	NumberSequenceKeypoint.new(1, 1),
})
sheenGradient.Parent = sheen

-- тонкая градиентная полоска сверху
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 1)
topBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
topBar.BackgroundTransparency = 0.4
topBar.BorderSizePixel = 0
topBar.Parent = card

local topGradient = Instance.new("UIGradient")
topGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150, 150, 164)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
})
topGradient.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.5, 0),
	NumberSequenceKeypoint.new(1, 1),
})
topGradient.Parent = topBar

-- Логотип в шапке: геометрический знак «C» с золотой искрой.
-- Рисуется из Frame, поэтому не зависит от asset ID и шрифтов.
local logo = Instance.new("Frame")
logo.Name = "CastLogo"
logo.Size = UDim2.fromOffset(42, 42)
logo.Position = UDim2.fromOffset(13, 5)
logo.BackgroundTransparency = 1
logo.BorderSizePixel = 0
logo.Parent = card

local logoGlow = Instance.new("Frame")
logoGlow.Size = UDim2.fromOffset(40, 40)
logoGlow.Position = UDim2.fromOffset(1, 1)
logoGlow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
logoGlow.BackgroundTransparency = 0.93
logoGlow.BorderSizePixel = 0
logoGlow.Parent = logo

local logoGlowCorner = Instance.new("UICorner")
logoGlowCorner.CornerRadius = UDim.new(0, 14)
logoGlowCorner.Parent = logoGlow

local logoBadge = Instance.new("Frame")
logoBadge.Size = UDim2.fromOffset(36, 36)
logoBadge.Position = UDim2.fromOffset(3, 3)
logoBadge.BackgroundColor3 = Color3.fromRGB(10, 10, 16)
logoBadge.BackgroundTransparency = 0
logoBadge.BorderSizePixel = 0
logoBadge.Parent = logo

local logoBadgeCorner = Instance.new("UICorner")
logoBadgeCorner.CornerRadius = UDim.new(0, 11)
logoBadgeCorner.Parent = logoBadge

local logoBadgeStroke = Instance.new("UIStroke")
logoBadgeStroke.Color = Color3.fromRGB(255, 255, 255)
logoBadgeStroke.Transparency = 0.7
logoBadgeStroke.Thickness = 1
logoBadgeStroke.Parent = logoBadge

local logoRingGlow = Instance.new("Frame")
logoRingGlow.Size = UDim2.fromOffset(24, 24)
logoRingGlow.Position = UDim2.fromOffset(9, 9)
logoRingGlow.BackgroundTransparency = 1
logoRingGlow.BorderSizePixel = 0
logoRingGlow.Parent = logo

local logoRingGlowCorner = Instance.new("UICorner")
logoRingGlowCorner.CornerRadius = UDim.new(1, 0)
logoRingGlowCorner.Parent = logoRingGlow

local logoRingGlowStroke = Instance.new("UIStroke")
logoRingGlowStroke.Color = Color3.fromRGB(255, 255, 255)
logoRingGlowStroke.Transparency = 0.86
logoRingGlowStroke.Thickness = 5
logoRingGlowStroke.Parent = logoRingGlow

local logoRing = Instance.new("Frame")
logoRing.Size = UDim2.fromOffset(22, 22)
logoRing.Position = UDim2.fromOffset(10, 10)
logoRing.BackgroundTransparency = 1
logoRing.BorderSizePixel = 0
logoRing.Parent = logo

local logoRingCorner = Instance.new("UICorner")
logoRingCorner.CornerRadius = UDim.new(1, 0)
logoRingCorner.Parent = logoRing

local logoRingStroke = Instance.new("UIStroke")
logoRingStroke.Color = Color3.fromRGB(255, 255, 255)
logoRingStroke.Transparency = 0.02
logoRingStroke.Thickness = 2.4
logoRingStroke.Parent = logoRing

-- вырез справа превращает кольцо в «C»
local logoCut = Instance.new("Frame")
logoCut.Size = UDim2.fromOffset(11, 9)
logoCut.Position = UDim2.fromOffset(25, 16.5)
logoCut.BackgroundColor3 = Color3.fromRGB(10, 10, 16)
logoCut.BackgroundTransparency = 0
logoCut.BorderSizePixel = 0
logoCut.Parent = logo

local logoCutCorner = Instance.new("UICorner")
logoCutCorner.CornerRadius = UDim.new(0, 3)
logoCutCorner.Parent = logoCut

-- золотая искра в вырезе
local logoSpark = Instance.new("Frame")
logoSpark.Size = UDim2.fromOffset(5, 5)
logoSpark.Position = UDim2.fromOffset(28, 18.5)
logoSpark.Rotation = 45
logoSpark.BackgroundColor3 = Color3.fromRGB(255, 206, 126)
logoSpark.BorderSizePixel = 0
logoSpark.Parent = logo

local logoSparkCorner = Instance.new("UICorner")
logoSparkCorner.CornerRadius = UDim.new(0, 1)
logoSparkCorner.Parent = logoSpark

-- маленький блик сверху справа
local logoGlint = Instance.new("Frame")
logoGlint.Size = UDim2.fromOffset(3, 3)
logoGlint.Position = UDim2.fromOffset(32, 6)
logoGlint.Rotation = 45
logoGlint.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
logoGlint.BackgroundTransparency = 0.15
logoGlint.BorderSizePixel = 0
logoGlint.Parent = logo

local logoGlintCorner = Instance.new("UICorner")
logoGlintCorner.CornerRadius = UDim.new(1, 0)
logoGlintCorner.Parent = logoGlint

local title = Instance.new("TextLabel")
title.Size = UDim2.fromOffset(220, 18)
title.Position = UDim2.fromOffset(64, 9)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBlack
title.TextSize = 16
title.TextColor3 = TEXT
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "CastDLC"
title.Parent = card

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.fromOffset(240, 14)
subtitle.Position = UDim2.fromOffset(65, 27)
subtitle.BackgroundTransparency = 1
subtitle.Font = Enum.Font.GothamMedium
subtitle.TextSize = 9
subtitle.TextColor3 = DIM
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Text = "visuals · aim · flight"
subtitle.Parent = card

-- снежинка рядом с названием: единственный праздничный штрих в шапке
local titleFlake = Instance.new("TextLabel")
titleFlake.Name = "TitleFlake"
titleFlake.Size = UDim2.fromOffset(22, 22)
titleFlake.Position = UDim2.fromOffset(172, 8)
titleFlake.BackgroundTransparency = 1
titleFlake.Font = Enum.Font.GothamBold
titleFlake.TextSize = 16
titleFlake.TextColor3 = Color3.fromRGB(226, 240, 255)
titleFlake.TextTransparency = 0.05
titleFlake.Text = "❄"
titleFlake.Parent = card

-- режим HUD переключается в CONFIG, здесь только сам сеттер
local setMode = function(mode)
	S.mode = mode
	pcall(updateHoodHud)
end

-- чип Insert
local hint = Instance.new("TextLabel")
hint.Size = UDim2.fromOffset(42, 21)
hint.Position = UDim2.new(1, -58, 0, 14)
hint.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
hint.BackgroundTransparency = 0.1
hint.BorderSizePixel = 0
hint.Font = Enum.Font.GothamBold
hint.TextSize = 10
hint.TextColor3 = ACCENT_SOFT
hint.Text = "INS"
hint.ZIndex = 4
hint.Parent = card

local hintCorner = Instance.new("UICorner")
hintCorner.CornerRadius = UDim.new(0, 5)
hintCorner.Parent = hint

local hintStroke = Instance.new("UIStroke")
hintStroke.Color = Color3.fromRGB(255, 255, 255)
hintStroke.Transparency = 0.78
hintStroke.Thickness = 1
hintStroke.Parent = hint

-- перетаскивание за шапку
local headerDrag = Instance.new("Frame")
headerDrag.Name = "Drag"
headerDrag.Size = UDim2.new(1, -180, 0, 46)
headerDrag.BackgroundTransparency = 1
headerDrag.Active = true
headerDrag.ZIndex = 3
headerDrag.Parent = card

local dragging = false
local dragStart = nil
local startPos = nil

headerDrag.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = window.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not dragging then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
		local delta = input.Position - dragStart
		window.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

-- ===================== ЛЕВЫЙ РЕЙЛ =====================

local groupBar = Instance.new("Frame")
groupBar.Name = "GroupRail"
groupBar.Size = UDim2.new(0, 56, 1, -80)
groupBar.Position = UDim2.fromOffset(12, 68)
groupBar.BackgroundTransparency = 1
groupBar.Parent = card

local railStack = Instance.new("UIListLayout")
railStack.FillDirection = Enum.FillDirection.Vertical
railStack.Padding = UDim.new(0, 8)
railStack.SortOrder = Enum.SortOrder.LayoutOrder
railStack.HorizontalAlignment = Enum.HorizontalAlignment.Center
railStack.Parent = groupBar

local railPanels = {}

-- один общий рейл: все 7 иконок в одной колонке, ровно друг под другом
local railPanel = Instance.new("Frame")
railPanel.Name = "RailPanel"
railPanel.Size = UDim2.new(0, 56, 0, 0)
railPanel.AutomaticSize = Enum.AutomaticSize.Y
railPanel.BackgroundColor3 = Color3.fromRGB(13, 13, 19)
railPanel.BackgroundTransparency = 0.12
railPanel.BorderSizePixel = 0
railPanel.LayoutOrder = 1
railPanel.Parent = groupBar

local railPanelCorner = Instance.new("UICorner")
railPanelCorner.CornerRadius = UDim.new(0, 10)
railPanelCorner.Parent = railPanel

local railPanelStroke = Instance.new("UIStroke")
railPanelStroke.Color = Color3.fromRGB(255, 255, 255)
railPanelStroke.Transparency = 0.9
railPanelStroke.Thickness = 1
railPanelStroke.Parent = railPanel

local railPanelPad = Instance.new("UIPadding")
railPanelPad.PaddingTop = UDim.new(0, 6)
railPanelPad.PaddingBottom = UDim.new(0, 6)
railPanelPad.Parent = railPanel

local railPanelList = Instance.new("UIListLayout")
railPanelList.FillDirection = Enum.FillDirection.Vertical
railPanelList.Padding = UDim.new(0, 5)
railPanelList.SortOrder = Enum.SortOrder.LayoutOrder
railPanelList.HorizontalAlignment = Enum.HorizontalAlignment.Center
railPanelList.Parent = railPanel

railPanels[1] = railPanel

-- ===================== КОНТЕНТ =====================

local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, -80, 1, -58)
content.Position = UDim2.fromOffset(80, 50)
content.BackgroundTransparency = 1
content.Parent = card

-- Заголовок вкладки по центру + декоративные линии по бокам.
local groupTitle = Instance.new("TextLabel")
groupTitle.Size = UDim2.new(1, 0, 0, 20)
groupTitle.BackgroundTransparency = 1
groupTitle.Font = Enum.Font.GothamBold
groupTitle.TextSize = 11
groupTitle.TextColor3 = TEXT
groupTitle.TextXAlignment = Enum.TextXAlignment.Center
groupTitle.Text = "MOVEMENT"
groupTitle.Parent = content

local leftLine = Instance.new("Frame")
leftLine.AnchorPoint = Vector2.new(0, 0.5)
leftLine.Position = UDim2.new(0, 8, 0, 10)
leftLine.Size = UDim2.new(0.5, -86, 0, 1)
leftLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
leftLine.BackgroundTransparency = 0.78
leftLine.BorderSizePixel = 0
leftLine.Parent = content

local rightLine = Instance.new("Frame")
rightLine.AnchorPoint = Vector2.new(0, 0.5)
rightLine.Position = UDim2.new(0.5, 78, 0, 10)
rightLine.Size = UDim2.new(0.5, -86, 0, 1)
rightLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
rightLine.BackgroundTransparency = 0.78
rightLine.BorderSizePixel = 0
rightLine.Parent = content

-- маленькие косые штрихи у заголовка, как «крылья» на референсе
local leftWing = Instance.new("Frame")
leftWing.AnchorPoint = Vector2.new(1, 0.5)
leftWing.Position = UDim2.new(0.5, -74, 0, 10)
leftWing.Size = UDim2.fromOffset(7, 1)
leftWing.Rotation = -38
leftWing.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
leftWing.BackgroundTransparency = 0.7
leftWing.BorderSizePixel = 0
leftWing.Parent = content

local rightWing = Instance.new("Frame")
rightWing.AnchorPoint = Vector2.new(0, 0.5)
rightWing.Position = UDim2.new(0.5, 74, 0, 10)
rightWing.Size = UDim2.fromOffset(7, 1)
rightWing.Rotation = -38
rightWing.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
rightWing.BackgroundTransparency = 0.7
rightWing.BorderSizePixel = 0
rightWing.Parent = content

local groups = {}
local groupOrder = 0
local activeGroup = nil
local selectGroup

local function makePage()
	local page = Instance.new("ScrollingFrame")
	page.Name = "Page"
	page.Size = UDim2.new(1, 0, 1, -28)
	page.Position = UDim2.fromOffset(0, 28)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 2
	page.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
	page.ScrollBarImageTransparency = 0.55
	page.ScrollingDirection = Enum.ScrollingDirection.Y
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.Visible = false
	page.Parent = content

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.Size = UDim2.new(1, 0, 0, 0)
	root.AutomaticSize = Enum.AutomaticSize.Y
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.Parent = page

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = root

	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
	end)

	return page, root
end

-- ===================== ИКОНКИ РЕЙЛА =====================
-- Иконки собраны из Frame'ов, а не из текста: одинаково выглядят в любом
-- шрифте и не превращаются в квадратики, если символа нет в шрифте.

local function iconPart(parent, w, h, x, y, rot, round)
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Size = UDim2.fromOffset(w, h)
	f.Position = UDim2.fromOffset(x, y)
	f.Rotation = rot or 0
	f.BackgroundColor3 = DIM
	f.BorderSizePixel = 0
	f.Parent = parent

	if round then
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = f
	end

	return f
end

local function iconRing(parent, w, h, x, y, thickness)
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Size = UDim2.fromOffset(w, h)
	f.Position = UDim2.fromOffset(x, y)
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.Parent = parent

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = f

	local s = Instance.new("UIStroke")
	s.Color = DIM
	s.Thickness = thickness or 1.5
	s.Parent = f

	return f, s
end

local function makeIcon(parent, key)
	local canvas = Instance.new("Frame")
	canvas.Size = UDim2.fromOffset(24, 24)
	canvas.Position = UDim2.fromOffset(9, 9)
	canvas.BackgroundTransparency = 1
	canvas.Parent = parent

	local parts = {}
	local strokes = {}

	local function bar(w, h, x, y, rot, round)
		local f = iconPart(canvas, w, h, x, y, rot, round)
		parts[#parts + 1] = f
		return f
	end

	local function ring(w, h, x, y, thickness)
		local f, s = iconRing(canvas, w, h, x, y, thickness)
		strokes[#strokes + 1] = s
		return f
	end

	if key == "MOVEMENT" then
		-- стрелка движения + линии скорости
		bar(11, 2, 13, 12, 0, true)
		bar(6, 2, 17, 9.5, 45, true)
		bar(6, 2, 17, 14.5, -45, true)
		bar(4, 1.5, 5, 8, 0, true)
		bar(3, 1.5, 6.5, 16, 0, true)
	elseif key == "AIM" then
		ring(14, 14, 12, 12, 1.5)
		bar(3, 3, 12, 12, 0, true)
		bar(1.5, 6, 12, 3, 0, true)
		bar(1.5, 6, 12, 21, 0, true)
		bar(6, 1.5, 3, 12, 0, true)
		bar(6, 1.5, 21, 12, 0, true)
	elseif key == "ESP" then
		ring(20, 12, 12, 12, 1.5)
		bar(4, 4, 12, 12, 0, true)
	elseif key == "VISUALS" then
		bar(2, 18, 12, 12, 0, true)
		bar(18, 2, 12, 12, 0, true)
		bar(2, 9, 5.5, 5.5, 45, true)
		bar(2, 9, 18.5, 18.5, 45, true)
	elseif key == "WORLD" then
		ring(16, 16, 12, 12, 1.5)
		bar(16, 1.5, 12, 12, 0, true)
		bar(1.5, 16, 12, 12, 0, true)
	elseif key == "PLAYER" then
		ring(7, 7, 12, 6.5, 1.5)
		bar(9, 9, 12, 17.5, 0, true)
	elseif key == "SETTINGS" then
		-- три ползунка: понятнее, чем шестерёнка
		bar(14, 1.5, 12, 7, 0, true)
		bar(14, 1.5, 12, 12, 0, true)
		bar(14, 1.5, 12, 17, 0, true)
		bar(4, 4, 8, 7, 0, true)
		bar(4, 4, 16, 12, 0, true)
		bar(4, 4, 11, 17, 0, true)
	else
		ring(13, 13, 12, 12, 1.5)
		bar(4, 4, 12, 12, 0, true)
	end

	return function(color)
		for _, f in ipairs(parts) do
			f.BackgroundColor3 = color
		end

		for _, s in ipairs(strokes) do
			s.Color = color
		end
	end
end

local function addGroup(key, icon, name, desc)
	groupOrder = groupOrder + 1

	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(42, 42)
	b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	b.BackgroundTransparency = 1
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b.Text = ""
	b.LayoutOrder = groupOrder

	-- все иконки в одном рейле, ровной колонкой
	b.Parent = railPanels[1] or groupBar

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 9)
	c.Parent = b

	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(255, 255, 255)
	s.Transparency = 1
	s.Thickness = 1
	s.Parent = b

	local iconPaint = makeIcon(b, key)

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -34, 0, 15)
	t.Position = UDim2.fromOffset(30, 6)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold
	t.TextSize = 11
	t.TextColor3 = TEXT
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Visible = false
	t.Text = name
	t.Parent = b

	local d = Instance.new("TextLabel")
	d.Size = UDim2.new(1, -34, 0, 12)
	d.Position = UDim2.fromOffset(30, 21)
	d.BackgroundTransparency = 1
	d.Font = Enum.Font.GothamMedium
	d.TextSize = 8
	d.TextColor3 = DIM
	d.TextXAlignment = Enum.TextXAlignment.Left
	d.TextTruncate = Enum.TextTruncate.AtEnd
	d.Visible = false
	d.Text = desc
	d.Parent = b

	local page, root = makePage()

	local entry = {
		key = key,
		title = name,
		button = b,
		stroke = s,
		iconPaint = iconPaint,
		label = t,
		desc = d,
		page = page,
		root = root,
	}

	groups[key] = entry

	b.MouseEnter:Connect(function()
		if activeGroup ~= entry then
			TweenService:Create(b, TweenInfo.new(0.14), { BackgroundTransparency = 0.86 }):Play()
		end
	end)

	b.MouseLeave:Connect(function()
		if activeGroup ~= entry then
			TweenService:Create(b, TweenInfo.new(0.14), { BackgroundTransparency = 1 }):Play()
		end
	end)

	b.MouseButton1Click:Connect(function()
		if selectGroup then
			selectGroup(key)
		end
	end)

	return entry
end

selectGroup = function(key)
	local entry = groups[key]
	if not entry then
		return
	end

	activeGroup = entry
	groupTitle.Text = entry.title

	for k, g in pairs(groups) do
		local on = (k == key)
		g.button.BackgroundTransparency = on and 0 or 1
		g.stroke.Transparency = on and 0.35 or 1
		g.iconPaint(on and Color3.fromRGB(10, 10, 14) or DIM)
		g.label.TextColor3 = on and TEXT or DIM
		g.desc.TextColor3 = DIM
		g.page.Visible = on
	end
end

-- ===================== СЕКЦИИ И СТРОКИ =====================

local currentSection = nil
local currentGrid = nil
local currentPage = nil

local order = 0
local function nextOrder()
	order = order + 1
	return order
end

local function addSection(text, groupKey)
	local label = (text == nil or text == "") and "ЕЩЁ" or text

	local owner = groups[groupKey] or activeGroup
	if not owner then
		return
	end

	if not activeGroup then
		selectGroup(owner.key)
	end

	-- блок секции: заголовок + сетка строк в 2 колонки
	local block = Instance.new("Frame")
	block.Name = "Section"
	block.Size = UDim2.new(1, 0, 0, 0)
	block.AutomaticSize = Enum.AutomaticSize.Y
	block.BackgroundTransparency = 1
	block.BorderSizePixel = 0
	block.LayoutOrder = nextOrder()
	block.Parent = owner.root

	local blockLayout = Instance.new("UIListLayout")
	blockLayout.FillDirection = Enum.FillDirection.Vertical
	blockLayout.Padding = UDim.new(0, 6)
	blockLayout.SortOrder = Enum.SortOrder.LayoutOrder
	blockLayout.Parent = block

	local head = Instance.new("Frame")
	head.Size = UDim2.new(1, 0, 0, 16)
	head.BackgroundTransparency = 1
	head.LayoutOrder = 1
	head.Parent = block

	local headLabel = Instance.new("TextLabel")
	headLabel.Size = UDim2.new(0, 220, 1, 0)
	headLabel.Position = UDim2.fromOffset(2, 0)
	headLabel.BackgroundTransparency = 1
	headLabel.Font = Enum.Font.GothamBold
	headLabel.TextSize = 9
	headLabel.TextColor3 = Color3.fromRGB(196, 200, 214)
	headLabel.TextXAlignment = Enum.TextXAlignment.Left
	headLabel.Text = label
	headLabel.Parent = head

	local headLine = Instance.new("Frame")
	headLine.AnchorPoint = Vector2.new(0, 0.5)
	headLine.Position = UDim2.new(0, 232, 0.5, 0)
	headLine.Size = UDim2.new(1, -236, 0, 1)
	headLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	headLine.BackgroundTransparency = 0.88
	headLine.BorderSizePixel = 0
	headLine.Parent = head

	currentSection = block
	currentGrid = nil
	currentPage = owner.page
end

local function ensureGrid()
	if not currentSection then
		return nil
	end

	if currentGrid and currentGrid.Parent then
		return currentGrid
	end

	local grid = Instance.new("Frame")
	grid.Name = "Grid"
	grid.Size = UDim2.new(1, 0, 0, 0)
	grid.AutomaticSize = Enum.AutomaticSize.Y
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.LayoutOrder = nextOrder()
	grid.Parent = currentSection

	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.new(0.5, -5, 0, 34)
	layout.CellPadding = UDim2.new(0, 10, 0, 6)
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.FillDirectionMaxCells = 2
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.StartCorner = Enum.StartCorner.TopLeft
	layout.Parent = grid

	currentGrid = grid
	return grid
end

local function closeGrid()
	currentGrid = nil
end

-- контейнер во всю ширину, чтобы заметки и статусы не ломали сетку
local function addFull(parent)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.LayoutOrder = nextOrder()
	frame.Parent = currentSection

	closeGrid()
	return frame
end

local ROW_TRANS = 0.22

local function styleRow(row)
	row.BackgroundColor3 = ROW_BG
	row.BackgroundTransparency = ROW_TRANS
	row.BorderSizePixel = 0

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 4)
	c.Parent = row

	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(255, 255, 255)
	s.Transparency = 0.93
	s.Thickness = 1
	s.Parent = row

	return s
end

local function bindHover(row, stroke)
	row.MouseEnter:Connect(function()
		TweenService:Create(row, TweenInfo.new(0.12), { BackgroundTransparency = 0.06 }):Play()
		if stroke then
			TweenService:Create(stroke, TweenInfo.new(0.12), { Transparency = 0.78 }):Play()
		end
	end)
	row.MouseLeave:Connect(function()
		TweenService:Create(row, TweenInfo.new(0.12), { BackgroundTransparency = ROW_TRANS }):Play()
		if stroke then
			TweenService:Create(stroke, TweenInfo.new(0.12), { Transparency = 0.93 }):Play()
		end
	end)
end

local function addToggle(text, getValue, setValue)
	local grid = ensureGrid()
	if not grid then
		return
	end

	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, 0, 0, 34)
	row.AutoButtonColor = false
	row.Text = ""
	row.LayoutOrder = nextOrder()
	row.Parent = grid

	local stroke = styleRow(row)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -62, 1, 0)
	label.Position = UDim2.fromOffset(10, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 11
	label.TextColor3 = TEXT
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Text = text
	label.Parent = row

	local track = Instance.new("Frame")
	track.AnchorPoint = Vector2.new(1, 0.5)
	track.Position = UDim2.new(1, -9, 0.5, 0)
	track.Size = UDim2.fromOffset(34, 16)
	track.BackgroundColor3 = Color3.fromRGB(38, 38, 48)
	track.BorderSizePixel = 0
	track.Parent = row

	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(1, 0)
	trackCorner.Parent = track

	local trackStroke = Instance.new("UIStroke")
	trackStroke.Color = Color3.fromRGB(255, 255, 255)
	trackStroke.Thickness = 1
	trackStroke.Transparency = 0.55
	trackStroke.Parent = track

	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.Size = UDim2.fromOffset(11, 11)
	knob.Position = UDim2.new(0, 3, 0.5, 0)
	knob.BackgroundColor3 = Color3.fromRGB(132, 136, 152)
	knob.BorderSizePixel = 0
	knob.Parent = track

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	local function paint()
		local on = getValue()
		track.BackgroundColor3 = on and ACCENT or Color3.fromRGB(38, 38, 48)
		trackStroke.Transparency = on and 0.15 or 0.55
		knob.BackgroundColor3 = on and BG or Color3.fromRGB(132, 136, 152)

		local goal
		if on then
			goal = UDim2.new(1, -14, 0.5, 0)
		else
			goal = UDim2.new(0, 3, 0.5, 0)
		end

		TweenService:Create(
			knob,
			TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Position = goal }
		):Play()
	end

	bindHover(row, stroke)
	paint()
	table.insert(refreshers, paint)

	row.MouseButton1Click:Connect(function()
		setValue(not getValue())
		paint()
	end)
end

local function addSlider(text, minValue, maxValue, suffix, getValue, setValue)
	local grid = ensureGrid()
	if not grid then
		return
	end

	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 34)
	holder.LayoutOrder = nextOrder()
	holder.Parent = grid

	local stroke = styleRow(holder)
	local hover = Instance.new("TextButton")
	hover.Size = UDim2.fromScale(1, 1)
	hover.BackgroundTransparency = 1
	hover.Text = ""
	hover.AutoButtonColor = false
	hover.Parent = holder

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -86, 0, 16)
	label.Position = UDim2.fromOffset(10, 3)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 11
	label.TextColor3 = TEXT
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Text = text
	label.Parent = holder

	local valueLabel = Instance.new("TextLabel")
	valueLabel.Size = UDim2.fromOffset(64, 16)
	valueLabel.Position = UDim2.new(1, -72, 0, 3)
	valueLabel.BackgroundTransparency = 1
	valueLabel.Font = Enum.Font.GothamBold
	valueLabel.TextSize = 10
	valueLabel.TextColor3 = ACCENT_SOFT
	valueLabel.TextXAlignment = Enum.TextXAlignment.Right
	valueLabel.Text = ""
	valueLabel.Parent = holder

	local track = Instance.new("TextButton")
	track.Size = UDim2.new(1, -20, 0, 4)
	track.Position = UDim2.fromOffset(10, 25)
	track.BackgroundColor3 = Color3.fromRGB(38, 38, 48)
	track.BorderSizePixel = 0
	track.AutoButtonColor = false
	track.Text = ""
	track.Parent = holder

	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(1, 0)
	trackCorner.Parent = track

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = ACCENT
	fill.BorderSizePixel = 0
	fill.Parent = track

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = fill

	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Size = UDim2.fromOffset(8, 8)
	knob.Position = UDim2.new(0, 0, 0.5, 0)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.BorderSizePixel = 0
	knob.Parent = track

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	local function paint()
		local v = getValue()
		local rel = 0
		if maxValue > minValue then
			rel = (v - minValue) / (maxValue - minValue)
		end
		rel = math.clamp(rel, 0, 1)
		fill.Size = UDim2.new(rel, 0, 1, 0)
		knob.Position = UDim2.new(rel, 0, 0.5, 0)
		valueLabel.Text = tostring(math.floor(v + 0.5)) .. suffix
	end

	local sliderDragging = false

	local function applyAt(x)
		local width = math.max(track.AbsoluteSize.X, 1)
		local rel = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
		setValue(minValue + (maxValue - minValue) * rel)
		paint()
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			sliderDragging = true
			applyAt(input.Position.X)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not sliderDragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			applyAt(input.Position.X)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			sliderDragging = false
		end
	end)

	bindHover(hover, stroke)
	paint()
	table.insert(refreshers, paint)
end

local function addList()
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.LayoutOrder = nextOrder()
	frame.Parent = currentSection

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame

	closeGrid()
	return frame
end

local function addButton(text, onClick)
	local grid = ensureGrid()
	if not grid then
		return
	end

	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, 0, 0, 34)
	row.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
	row.BackgroundTransparency = 0.05
	row.AutoButtonColor = false
	row.BorderSizePixel = 0
	row.Text = ""
	row.LayoutOrder = nextOrder()
	row.Parent = grid

	local rowCorner = Instance.new("UICorner")
	rowCorner.CornerRadius = UDim.new(0, 4)
	rowCorner.Parent = row

	local rowStroke = Instance.new("UIStroke")
	rowStroke.Color = Color3.fromRGB(255, 255, 255)
	rowStroke.Transparency = 0.8
	rowStroke.Thickness = 1
	rowStroke.Parent = row

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -16, 1, 0)
	label.Position = UDim2.fromOffset(8, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 10
	label.TextColor3 = TEXT
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.Text = text
	label.Parent = row

	row.MouseEnter:Connect(function()
		TweenService:Create(row, TweenInfo.new(0.12), {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0,
		}):Play()
		label.TextColor3 = Color3.fromRGB(12, 12, 18)
	end)

	row.MouseLeave:Connect(function()
		TweenService:Create(row, TweenInfo.new(0.12), {
			BackgroundColor3 = Color3.fromRGB(24, 24, 32),
			BackgroundTransparency = 0.05,
		}):Play()
		label.TextColor3 = TEXT
	end)

	row.MouseButton1Click:Connect(onClick)
end

local function addPresetRow(items)
	local grid = ensureGrid()
	if not grid then
		return
	end

	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 34)
	row.BackgroundTransparency = 1
	row.LayoutOrder = nextOrder()
	row.Parent = grid

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Parent = row

	local width = 1 / math.max(#items, 1)

	for i, item in ipairs(items) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(width, -5, 0, 26)
		b.LayoutOrder = i
		b.BackgroundColor3 = ROW_BG
		b.BackgroundTransparency = ROW_TRANS
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.Font = Enum.Font.GothamMedium
		b.TextSize = 9
		b.TextColor3 = TEXT
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.Text = item.text
		b.Parent = row

		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 4)
		c.Parent = b

		local s = Instance.new("UIStroke")
		s.Color = Color3.fromRGB(255, 255, 255)
		s.Transparency = 0.9
		s.Thickness = 1
		s.Parent = b

		b.MouseEnter:Connect(function()
			TweenService:Create(b, TweenInfo.new(0.12), { BackgroundTransparency = 0.02 }):Play()
			TweenService:Create(s, TweenInfo.new(0.12), { Transparency = 0.6 }):Play()
		end)
		b.MouseLeave:Connect(function()
			TweenService:Create(b, TweenInfo.new(0.12), { BackgroundTransparency = ROW_TRANS }):Play()
			TweenService:Create(s, TweenInfo.new(0.12), { Transparency = 0.9 }):Play()
		end)

		b.MouseButton1Click:Connect(function()
			pcall(item.onClick)
			b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			b.TextColor3 = Color3.fromRGB(12, 12, 18)
			task.delay(0.16, function()
				if b.Parent then
					b.BackgroundColor3 = ROW_BG
					b.TextColor3 = TEXT
				end
			end)
		end)
	end
end

local function addKeybind(text, getText, onClick)
	local grid = ensureGrid()
	if not grid then
		return
	end

	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, 0, 0, 34)
	row.AutoButtonColor = false
	row.Text = ""
	row.LayoutOrder = nextOrder()
	row.Parent = grid

	local stroke = styleRow(row)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -94, 1, 0)
	label.Position = UDim2.fromOffset(10, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 11
	label.TextColor3 = TEXT
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Text = text
	label.Parent = row

	local keyBox = Instance.new("Frame")
	keyBox.AnchorPoint = Vector2.new(1, 0.5)
	keyBox.Position = UDim2.new(1, -9, 0.5, 0)
	keyBox.Size = UDim2.fromOffset(76, 20)
	keyBox.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
	keyBox.BorderSizePixel = 0
	keyBox.Parent = row

	local keyCorner = Instance.new("UICorner")
	keyCorner.CornerRadius = UDim.new(0, 4)
	keyCorner.Parent = keyBox

	local keyStroke = Instance.new("UIStroke")
	keyStroke.Color = Color3.fromRGB(255, 255, 255)
	keyStroke.Thickness = 1
	keyStroke.Transparency = 0.88
	keyStroke.Parent = keyBox

	local keyLabel = Instance.new("TextLabel")
	keyLabel.Size = UDim2.fromScale(1, 1)
	keyLabel.BackgroundTransparency = 1
	keyLabel.Font = Enum.Font.GothamMedium
	keyLabel.TextSize = 9
	keyLabel.TextColor3 = ACCENT_SOFT
	keyLabel.Text = ""
	keyLabel.Parent = keyBox

	local function paint()
		local t = getText()
		local listening = (t == "нажми клавишу")
		keyLabel.Text = t
		keyBox.BackgroundColor3 = listening and ACCENT or Color3.fromRGB(30, 54, 48)
		keyLabel.TextColor3 = listening and Color3.fromRGB(10, 10, 16) or ACCENT_SOFT
	end

	bindHover(row, stroke)
	paint()

	row.MouseButton1Click:Connect(function()
		onClick()
		paint()
	end)

	return paint
end

-- Подсказки в ПК-версии скрыты: меню должно быть коротким и без текста.
local function addNote(text)
	return
end

local function addDivider()
	if not currentSection then
		return
	end

	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 9)
	row.BackgroundTransparency = 1
	row.LayoutOrder = nextOrder()
	row.Parent = currentSection

	local line = Instance.new("Frame")
	line.AnchorPoint = Vector2.new(0, 0.5)
	line.Position = UDim2.new(0, 2, 0.5, 0)
	line.Size = UDim2.new(1, -4, 0, 1)
	line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	line.BackgroundTransparency = 0.9
	line.BorderSizePixel = 0
	line.Parent = row

	closeGrid()
end

local function addDiag()
	if not currentSection then
		return { root = nil, label = nil }
	end

	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 92)
	holder.BackgroundColor3 = PANEL
	holder.BackgroundTransparency = 0.15
	holder.LayoutOrder = nextOrder()
	holder.Visible = false
	holder.Parent = currentSection

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 4)
	c.Parent = holder

	local s = Instance.new("UIStroke")
	s.Color = DANGER
	s.Transparency = 0.7
	s.Thickness = 1
	s.Parent = holder

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -16, 1, -10)
	label.Position = UDim2.fromOffset(8, 5)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Code
	label.TextSize = 9
	label.TextColor3 = Color3.fromRGB(255, 190, 200)
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.Text = ""
	label.Parent = holder

	closeGrid()
	return { root = holder, label = label }
end

local function addStatus()
	if not currentSection then
		return nil
	end

	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, 0, 0, 16)
	holder.BackgroundTransparency = 1
	holder.LayoutOrder = nextOrder()
	holder.Parent = currentSection

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -20, 1, 0)
	label.Position = UDim2.fromOffset(10, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Code
	label.TextSize = 9
	label.TextColor3 = DIM
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Text = ""
	label.Parent = holder

	closeGrid()
	return label
end

local function addTextBox(placeholder, getValue, setValue, height)
	if not currentSection then
		return nil
	end

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, 0, 0, height or 34)
	box.BackgroundColor3 = ROW_BG
	box.BackgroundTransparency = 0.12
	box.BorderSizePixel = 0
	box.Font = Enum.Font.Gotham
	box.TextSize = 11
	box.TextColor3 = TEXT
	box.PlaceholderText = placeholder
	box.PlaceholderColor3 = DIM
	box.Text = getValue() or ""
	box.TextWrapped = true
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.TextYAlignment = Enum.TextYAlignment.Top
	box.MultiLine = (height or 0) > 40
	box.ClearTextOnFocus = false
	box.LayoutOrder = nextOrder()
	box.Parent = currentSection

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 4)
	c.Parent = box

	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(255, 255, 255)
	s.Transparency = 0.9
	s.Thickness = 1
	s.Parent = box

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.PaddingTop = UDim.new(0, 7)
	pad.PaddingBottom = UDim.new(0, 7)
	pad.Parent = box

	box.FocusLost:Connect(function()
		setValue(box.Text)
	end)

	refreshers[#refreshers + 1] = function()
		if not box:IsFocused() then
			local now = getValue()
			if box.Text ~= (now or "") then
				box.Text = now or ""
			end
		end
	end

	closeGrid()
	return box
end

-- снег внутри карточки поверх контента: декоративный слой, ввод не перехватывает
local menuSnow = {}
local menuSnowLayer = Instance.new("Frame")
menuSnowLayer.Name = "MenuSnow"
menuSnowLayer.Size = UDim2.fromOffset(CARD_W, CARD_H)
menuSnowLayer.BackgroundTransparency = 1
menuSnowLayer.BorderSizePixel = 0
menuSnowLayer.ZIndex = 20
menuSnowLayer.Parent = card

-- лёгкий морозный градиент у верхней кромки карточки
local frostBand = Instance.new("Frame")
frostBand.Name = "Frost"
frostBand.Size = UDim2.new(1, 0, 0, 92)
frostBand.BackgroundColor3 = Color3.fromRGB(150, 200, 255)
frostBand.BorderSizePixel = 0
frostBand.ZIndex = 0
frostBand.Parent = card

local frostGradient = Instance.new("UIGradient")
frostGradient.Rotation = 90
frostGradient.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.88),
	NumberSequenceKeypoint.new(0.55, 0.95),
	NumberSequenceKeypoint.new(1, 1),
})
frostGradient.Parent = frostBand

for i = 1, 36 do
	local flake = Instance.new("TextLabel")
	flake.Name = "Flake"
	flake.Size = UDim2.fromOffset(16, 16)
	flake.BackgroundTransparency = 1
	flake.Font = Enum.Font.GothamBold
	flake.TextSize = (i % 4 == 0) and 14 or 9
	flake.TextColor3 = (i % 6 == 0) and Color3.fromRGB(255, 224, 160) or Color3.fromRGB(226, 240, 255)
	flake.TextTransparency = (i % 4 == 0) and 0.5 or 0.66
	flake.Text = (i % 4 == 0) and "❄" or "•"
	flake.ZIndex = 20
	flake.Parent = menuSnowLayer

	local item = {
		label = flake,
		x = math.random(0, CARD_W),
		y = math.random(0, CARD_H),
		speed = math.random(14, 36),
		sway = math.random(5, 11) / 10,
		drift = math.random(4, 12),
		phase = math.random() * 6.28,
	}
	flake.Position = UDim2.fromOffset(item.x, item.y)
	table.insert(menuSnow, item)
end

local menuSnowTime = 0
RunService.RenderStepped:Connect(function(dt)
	if not window.Visible or not card.Parent then
		return
	end
	dt = math.min(dt, 0.05)
	menuSnowTime = menuSnowTime + dt
	for _, f in ipairs(menuSnow) do
		f.y = f.y + f.speed * dt
		f.x = f.x + math.sin(menuSnowTime * f.sway + f.phase) * f.drift * dt
		if f.y > CARD_H + 6 then
			f.y = -6
			f.x = math.random(0, CARD_W)
		end
		if f.x < -6 then
			f.x = CARD_W + 6
		elseif f.x > CARD_W + 6 then
			f.x = -6
		end
		f.label.Position = UDim2.fromOffset(f.x, f.y)
	end
end)

-- открытие/закрытие меню
local menuOpen = true

function setMenuOpen(open)
	menuOpen = open
	window.Visible = open
	S.menuOpen = open

	if menuButton then
		menuButton.Visible = not open
	end

	if refreshMobileBinds then
		refreshMobileBinds()
	end

	if open then
		windowScale.Scale = baseScale * 0.94
		TweenService:Create(
			windowScale,
			TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = baseScale }
		):Play()
	end
end

-- при повороте телефона / смене окна пересчитываем масштаб
pcall(function()
	Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		baseScale = fitScale()
		windowScale.Scale = baseScale
		centerWindowOnTouch()
	end)
end)

return {
	window = window,
	card = card,
	topGradient = topGradient,
	strokeGradient = strokeGradient,
	setMenuOpen = setMenuOpen,
	toggleMenu = function()
		setMenuOpen(not menuOpen)
	end,
	addSection = addSection,
	addToggle = addToggle,
	addSlider = addSlider,
	addButton = addButton,
	addList = addList,
	addPresetRow = addPresetRow,
	addNote = addNote,
	addDivider = addDivider,
	addStatus = addStatus,
	addTextBox = addTextBox,
	addDiag = addDiag,
	addKeybind = addKeybind,
	addGroup = addGroup,
	selectGroup = selectGroup,
	setMode = setMode,
}
end)()

local window = UI.window
local card = UI.card
local topGradient = UI.topGradient
local strokeGradient = UI.strokeGradient
local toggleMenu = UI.toggleMenu
local addSection = UI.addSection
local addToggle = UI.addToggle
local addSlider = UI.addSlider
local addButton = UI.addButton
local addList = UI.addList
local addPresetRow = UI.addPresetRow
local addNote = UI.addNote
local addDivider = UI.addDivider
local addStatus = UI.addStatus
local addTextBox = UI.addTextBox
local addDiag = UI.addDiag
local addKeybind = UI.addKeybind
local addGroup = UI.addGroup
local selectGroup = UI.selectGroup
local setMode = UI.setMode

-- ===================== СИСТЕМА БИНДОВ =====================
--
-- Каждое действие можно переназначить: вкладка БИНДЫ -> клик по строке ->
-- нужная клавиша. Пока идёт захват, S.capturing хранит id действия.
-- Клавиши живут в S.binds до перезапуска игры.

S.binds = { menu = Enum.KeyCode.Insert }

local BINDS = {
	handlers = {},
	paints = {},
}

function BINDS.refresh()
	for _, paint in pairs(BINDS.paints) do
		pcall(paint)
	end
end

local function addBindRow(title, id)
	BINDS.paints[id] = addKeybind(title, function()
		if S.capturing == id then
			return "нажми клавишу"
		end
		local key = S.binds[id]
		return key and key.Name or "—"
	end, function()
		S.capturing = id
		BINDS.refresh()
	end)
end

-- ===================== ФРИКАМ + ТЕЛЕПОРТ =====================
--
-- Камера отвязывается от персонажа, персонаж стоит на месте.
-- ПКМ — обзор, WASD / Space / Ctrl — полёт, ЛКМ — телепорт в точку камеры.
-- После телепорта фрикам НЕ выключается: камера остаётся на месте, можно
-- лететь дальше и телепортироваться ещё. Позиция персонажа реплицируется
-- (сетевой владелец — клиент), поэтому в играх с анти-читом телепорт может
-- откатить.

local freecam = {
	active = false,
	pos = Vector3.zero,
	yaw = 0,
	pitch = 0,
	looking = false,
	dx = 0,
	dy = 0,
	savedType = nil,
	frozen = nil,
}

local freecamHint = nil

-- подсказка внизу экрана, отдельно от меню (чтобы работала и в любой момент)
do
	local fg = Instance.new("ScreenGui")
	fg.Name = "GTCFreecam"
	fg.ResetOnSpawn = false
	fg.IgnoreGuiInset = true
	fg.DisplayOrder = 98
	fg.Parent = guiParent

	local fcHint = Instance.new("TextLabel")
	fcHint.AnchorPoint = Vector2.new(0.5, 1)
	fcHint.Position = UDim2.new(0.5, 0, 1, -14)
	fcHint.Size = UDim2.fromOffset(640, 22)
	fcHint.BackgroundTransparency = 1
	fcHint.Font = Enum.Font.GothamMedium
	fcHint.TextSize = 13
	fcHint.TextColor3 = ACCENT
	fcHint.TextXAlignment = Enum.TextXAlignment.Center
	fcHint.Text = "ФРИКАМ · WASD — полёт · Space / Ctrl — вверх и вниз · мышь — обзор (курсор в центре) · Shift быстрее · Alt медленнее · телепорт — клик-варп"
	fcHint.Visible = false
	fcHint.Parent = fg

	freecamHint = nil
end

-- пока фрикам включён, персонаж не должен бегать под камерой
local function freezeCharacter(on)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if on then
		if freecam.frozen and freecam.frozen.hum == hum then
			return
		end
		freecam.frozen = nil
		if hum then
			-- 0 в снимок не берём: он мог остаться от ноуклипа
			local w = hum.WalkSpeed
			freecam.frozen = { hum = hum, walk = (w and w > 0) and w or 16 }
			hum.WalkSpeed = 0
		end
	else
		local f = freecam.frozen
		freecam.frozen = nil
		if f and f.hum and f.hum.Parent and f.walk and f.walk > 0 then
			pcall(function()
				f.hum.WalkSpeed = f.walk
			end)
		end
	end
end

local function freecamStart()
	local cam = Workspace.CurrentCamera
	if not cam then
		return false
	end

	freecam.pos = cam.CFrame.Position
	freecam.savedType = cam.CameraType

	local look = cam.CFrame.LookVector
	freecam.yaw = math.atan2(-look.X, -look.Z)
	freecam.pitch = math.asin(math.clamp(look.Y, -1, 1))

	freecam.active = true
	freecam.dx = 0
	freecam.dy = 0
	freecam.looking = true

	pcall(function()
		cam.CameraType = Enum.CameraType.Scriptable
	end)

	-- курсор сразу запираем в центре: обзор мышью работает без зажатия ЛКМ
	pcall(function()
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	end)

	freezeCharacter(true)

	if freecamHint then
		freecamHint.Visible = true
	end

	return true
end

local function freecamStop()
	freecam.active = false
	freecam.looking = false

	pcall(function()
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end)

	freezeCharacter(false)

	local cam = Workspace.CurrentCamera
	if cam then
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")

		pcall(function()
			if hum then
				cam.CameraSubject = hum
			end
		end)

		local t = freecam.savedType
		if t == nil or t == Enum.CameraType.Scriptable then
			t = Enum.CameraType.Custom
		end
		pcall(function()
			cam.CameraType = t
		end)
	end

	if freecamHint then
		freecamHint.Visible = false
	end
end

local function setFreecam(on)
	if on == freecam.active then
		return
	end

	if on then
		if not freecamStart() then
			S.freecam = false
			for _, f in ipairs(refreshers) do
				f()
			end
			return
		end
	else
		freecamStop()
	end

	S.freecam = freecam.active
	for _, f in ipairs(refreshers) do
		f()
	end
end

local function updateFreecam(dt)
	if not freecam.active then
		return
	end

	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end

	-- некоторые игры сами переключают тип камеры — возвращаем своё
	if cam.CameraType ~= Enum.CameraType.Scriptable then
		cam.CameraType = Enum.CameraType.Scriptable
	end

	-- Обзор мышью: курсор заперт в центре, камера крутится сразу, без ЛКМ.
	-- Когда открыто меню или чат — курсор отпускаем, иначе туда не попасть.
	local menuVisible = window and window.Visible
	local textFocus = UserInputService:GetFocusedTextBox()

	if menuVisible or textFocus then
		if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
			pcall(function()
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			end)
		end
	else
		if UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
			pcall(function()
				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			end)
		end

		local sens = 0.0026
		freecam.yaw = freecam.yaw - freecam.dx * sens
		freecam.pitch = math.clamp(
			freecam.pitch - freecam.dy * sens,
			math.rad(-85),
			math.rad(85)
		)
	end

	freecam.dx = 0
	freecam.dy = 0

	-- страховка от мусора: NaN/бесконечность в углах ломают камеру
	if freecam.yaw ~= freecam.yaw or freecam.pitch ~= freecam.pitch then
		freecam.yaw = 0
		freecam.pitch = 0
	end

	if freecam.yaw > math.pi or freecam.yaw < -math.pi then
		freecam.yaw = (freecam.yaw + math.pi) % (2 * math.pi) - math.pi
	end

	local rot = CFrame.Angles(0, freecam.yaw, 0) * CFrame.Angles(freecam.pitch, 0, 0)

	local speed = S.freecamSpeed
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
		speed = speed * 3
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) then
		speed = speed / 4
	end

	local move = Vector3.zero

	if UserInputService:IsKeyDown(Enum.KeyCode.W) then
		move = move + rot.LookVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then
		move = move - rot.LookVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then
		move = move + rot.RightVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then
		move = move - rot.RightVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		move = move + Vector3.new(0, 1, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
		move = move - Vector3.new(0, 1, 0)
	end

	if move.Magnitude > 0 then
		freecam.pos = freecam.pos + move.Unit * speed * dt
	end

	local newCF = CFrame.new(freecam.pos) * rot

	if newCF.Position.X == newCF.Position.X
		and newCF.Position.Y == newCF.Position.Y
		and newCF.Position.Z == newCF.Position.Z
	then
		cam.CFrame = newCF
	end

	-- персонаж стоит на месте, пока летаем
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		if freecam.frozen and freecam.frozen.hum == hum and hum.WalkSpeed ~= 0 then
			hum.WalkSpeed = 0
		end
		if hum.Jump then
			hum.Jump = false
		end
	end
end

-- ===== персонаж постоянно смотрит на камеру =====
--
-- Пишем только поворот: модель разворачивается к камере целиком — и вверх,
-- и вниз, и в любую сторону. Раньше здесь был ранний выход по движению,
-- из-за него поза сбрасывалась на ходу. Теперь не сбрасывается.
-- Позицию, моторы и физику не трогаем.
local faceCamAt = 0

local function updateFaceCam()
	if not S.faceCam or freecam.active or S.noclip then
		return
	end

	local now = os.clock()
	if now - faceCamAt < 0.03 then
		return
	end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local cam = Workspace.CurrentCamera
	if not (root and cam) then
		return
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health <= 0 then
		return
	end

	local pos = root.Position
	local camPos = cam.CFrame.Position
	local delta = camPos - pos

	-- камера внутри головы (вид от первого лица) — не крутим, иначе дёргает
	if delta.Magnitude < 0.8 then
		return
	end

	faceCamAt = now

	-- тот же приём, что и в полёте: поворот камеры на 180°, без lookAt
	local targetRot = cam.CFrame.Rotation * CFrame.Angles(0, math.pi, 0)
	local curRot = root.CFrame - root.CFrame.Position
	local newRot = curRot:Lerp(targetRot, 0.35)

	root.CFrame = CFrame.new(pos) * newRot
end

UserInputService.InputChanged:Connect(function(input)
	if not freecam.active then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseMovement then
		freecam.dx = freecam.dx + input.Delta.X
		freecam.dy = freecam.dy + input.Delta.Y
	end
end)

-- после респавна персонаж новый — снова его замораживаем
player.CharacterAdded:Connect(function()
	if not freecam.active then
		return
	end
	freecam.frozen = nil
	freezeCharacter(true)
end)


-- ===================== КЛИК-ВАРП =====================
--
-- Луч из центра экрана находит поверхность, и на ней появляется 3D-прицел:
-- объёмная рамка-параллелепипед из двенадцати тонких неоновых рёбер (без
-- заливки). Она «едет» по полу, стенам и крышам, а по бинду персонаж
-- телепортируется в неё. Цвет прицела меняется в меню.

local CLICKWARP = (function()

local holder = nil
local bars = {}
local params = nil

-- ширина, глубина в плоскости, высота вдоль нормали, толщина ребра
local W, D, H, T = 1.5, 1.0, 1.9, 0.06

local function tint()
	return S.warpColor or Color3.fromRGB(150, 216, 255)
end

local function clear()
	if holder then
		pcall(function()
			for _, child in ipairs(holder:GetChildren()) do
				child:Destroy()
			end
			holder:Destroy()
		end)
	end

	holder = nil
	bars = {}
end

local function makeBar(size)
	local p = Instance.new("Part")
	p.Name = "CastWarpEdge"
	p.Size = size
	p.Color = tint()
	p.Material = Enum.Material.Neon
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
	p.Transparency = 1
	p.Parent = holder

	bars[#bars + 1] = p
	return p
end

local function build()
	clear()

	holder = Instance.new("Folder")
	holder.Name = "CastClickWarp"
	holder.Parent = Workspace

	-- нижнее кольцо
	makeBar(Vector3.new(W, T, T))
	makeBar(Vector3.new(W, T, T))
	makeBar(Vector3.new(T, D, T))
	makeBar(Vector3.new(T, D, T))

	-- верхнее кольцо
	makeBar(Vector3.new(W, T, T))
	makeBar(Vector3.new(W, T, T))
	makeBar(Vector3.new(T, D, T))
	makeBar(Vector3.new(T, D, T))

	-- четыре стойки
	for _ = 1, 4 do
		makeBar(Vector3.new(T, T, H))
	end
end

local function ensureParams()
	if params then
		return params
	end

	local rp = RaycastParams.new()
	rp.IgnoreWater = true

	local ok, mode = pcall(function()
		return Enum.RaycastFilterType.Exclude
	end)

	-- в старых сборках Roblox это поле называется Blacklist
	rp.FilterType = (ok and mode) or Enum.RaycastFilterType.Blacklist
	params = rp

	return rp
end

local function cast()
	local cam = Workspace.CurrentCamera
	if not cam then
		return nil
	end

	local rp = ensureParams()
	local ignore = {}

	local char = player.Character
	if char then
		ignore[#ignore + 1] = char
	end
	if holder then
		ignore[#ignore + 1] = holder
	end

	rp.FilterDescendantsInstances = ignore

	return Workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 2000, rp)
end

local function update(dt)
	if not S.clickWarp then
		if holder then
			clear()
		end

		return
	end

	if not holder or not holder.Parent then
		build()
	end

	local hit = cast()

	if not hit then
		for i = 1, #bars do
			bars[i].Transparency = 1
		end
		return
	end

	-- локальные оси: X — ширина, Y — глубина в плоскости, Z — нормаль
	local pos = hit.Position
	local cf = CFrame.lookAt(pos, pos + hit.Normal)
	local hw, hd = W / 2, D / 2

	bars[1].CFrame = cf * CFrame.new(0, -hd, 0)
	bars[2].CFrame = cf * CFrame.new(0, hd, 0)
	bars[3].CFrame = cf * CFrame.new(-hw, 0, 0)
	bars[4].CFrame = cf * CFrame.new(hw, 0, 0)

	bars[5].CFrame = cf * CFrame.new(0, -hd, H)
	bars[6].CFrame = cf * CFrame.new(0, hd, H)
	bars[7].CFrame = cf * CFrame.new(-hw, 0, H)
	bars[8].CFrame = cf * CFrame.new(hw, 0, H)

	bars[9].CFrame = cf * CFrame.new(-hw, -hd, H / 2)
	bars[10].CFrame = cf * CFrame.new(hw, -hd, H / 2)
	bars[11].CFrame = cf * CFrame.new(-hw, hd, H / 2)
	bars[12].CFrame = cf * CFrame.new(hw, hd, H / 2)

	for i = 1, #bars do
		if bars[i].Transparency ~= 0 then
			bars[i].Transparency = 0
		end
	end
end

local function warp()
	local hit = cast()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if not (hit and root) then
		return
	end

	-- встаём чуть в стороне от поверхности, чтобы не застрять внутри неё
	local dest = hit.Position + hit.Normal * 3

	if hit.Normal.Y > 0.6 then
		dest = dest + Vector3.new(0, 0.6, 0)
	end

	-- в ноуклипе персонаж живёт по своей позиции — её тоже переносим
	if S.noclip then
		S.flyPos = dest
	end

	local target = CFrame.new(dest) * root.CFrame.Rotation

	local ok = pcall(function()
		root.CFrame = target
	end)

	if not ok then
		pcall(function()
			char:PivotTo(target)
		end)
	end

	pcall(function()
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end)

	S.selfWarpAt = os.clock()
end

local function setColor(c)
	S.warpColor = c

	local col = tint()
	for i = 1, #bars do
		bars[i].Color = col
	end
end

-- Единая точка включения/выключения: гасит 3D-рамку.
local function setEnabled(on)
	on = on and true or false
	S.clickWarp = on

	if not on then
		clear()
	end

	return on
end

-- ПКМ в режиме клик-варпа = телепорт в точку под прицелом.
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not S.clickWarp or S.menuOpen then
		return
	end

	-- в ноуклипе ПКМ занята разморозкой анимаций — не телепортим
	if S.noclip and S.rmbUnfreeze then
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		warp()
	end
end)

return {
	update = update,
	warp = warp,
	setColor = setColor,
	setEnabled = setEnabled,
	refresh = function()
		clear()
	end,
}
end)()

local updateClickWarp = CLICKWARP.update

-- ===================== СПЕКТЕЙТ + СПИСОК ИГРОКОВ =====================
--
-- Страница со списком игроков: дистанция, «СПЕК» — камера следит за
-- игроком, «ТП» — телепорт к нему. Список обновляется сам раз в секунду.
-- Спектейт работает через CameraSubject: игра продолжает рисовать камеру,
-- поэтому в большинстве плейсов всё выглядит как обычно, только следит
-- за чужим персонажем.

local SPECTATE = (function()

local holder = nil
local rows = {}
local active = nil
local listAt = 0
local refreshList

local function stop()
	if not freecam.active then
		local cam = Workspace.CurrentCamera
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")

		if cam then
			if hum then
				pcall(function()
					cam.CameraSubject = hum
				end)
			end

			pcall(function()
				cam.CameraType = Enum.CameraType.Custom
			end)
		end
	end

	active = nil
end

local function start(plr)
	local char = plr and plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local cam = Workspace.CurrentCamera

	if not (hum and cam) then
		return
	end

	-- фрикам держит камеру за собой — сначала выключаем его
	if freecam.active then
		setFreecam(false)
	end

	pcall(function()
		cam.CameraSubject = hum
		cam.CameraType = Enum.CameraType.Custom
	end)

	active = plr
end

local function toggle(plr)
	if active == plr then
		stop()
	else
		start(plr)
	end

	refreshList()
end

local function teleportTo(plr)
	local char = plr and plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local cam = Workspace.CurrentCamera

	if not (root and myRoot) then
		return
	end

	-- встаём рядом, со стороны камеры, чтобы не залезть внутрь игрока
	local pos = root.Position
	local dir = Vector3.zero

	if cam then
		local d = cam.CFrame.Position - pos
		dir = Vector3.new(d.X, 0, d.Z)
	end

	if dir.Magnitude < 0.5 then
		dir = Vector3.new(0, 0, 2.5)
	end

	pos = pos + dir.Unit * 2.5 + Vector3.new(0, 0.4, 0)

	if S.noclip then
		S.flyPos = pos
	end

	local ok = pcall(function()
		myRoot.CFrame = CFrame.new(pos) * myRoot.CFrame.Rotation
	end)

	if not ok then
		pcall(function()
			myChar:PivotTo(CFrame.new(pos))
		end)
	end

	pcall(function()
		myRoot.AssemblyLinearVelocity = Vector3.zero
		myRoot.AssemblyAngularVelocity = Vector3.zero
	end)
end

local function smallButton(parent, text, x)
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(1, 0.5)
	b.Position = UDim2.new(1, x, 0.5, 0)
	b.Size = UDim2.fromOffset(54, 22)
	b.BackgroundColor3 = ROW_BG
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamMedium
	b.TextSize = 10
	b.TextColor3 = TEXT
	b.Text = text
	b.Parent = parent

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 7)
	c.Parent = b

	local s = Instance.new("UIStroke")
	s.Color = ACCENT
	s.Transparency = 0.45
	s.Thickness = 1
	s.Parent = b

	b.MouseEnter:Connect(function()
		b.BackgroundTransparency = 0.25
	end)

	b.MouseLeave:Connect(function()
		b.BackgroundTransparency = 0
	end)

	return b
end

local function makeRow(plr)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 30)
	row.BackgroundColor3 = ROW_BG
	row.BackgroundTransparency = 0.55
	row.BorderSizePixel = 0
	row.Parent = holder

	local rowCorner = Instance.new("UICorner")
	rowCorner.CornerRadius = UDim.new(0, 8)
	rowCorner.Parent = row

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -136, 1, 0)
	label.Position = UDim2.fromOffset(10, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 12
	label.TextColor3 = TEXT
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Text = plr.Name
	label.Parent = row

	local tp = smallButton(row, "ТП", -4)
	local spec = smallButton(row, "СПЕК", -62)

	spec.MouseButton1Click:Connect(function()
		toggle(plr)
	end)

	tp.MouseButton1Click:Connect(function()
		teleportTo(plr)
	end)

	return { row = row, label = label, spec = spec }
end

function refreshList()
	if not holder then
		return
	end

	local seen = {}
	local cam = Workspace.CurrentCamera
	local myPos = cam and cam.CFrame.Position or Vector3.zero

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")

			if root then
				local entry = rows[plr]

				if not entry or not entry.row.Parent then
					entry = makeRow(plr)
					rows[plr] = entry
				end

				local dist = math.floor((root.Position - myPos).Magnitude)
				local on = (active == plr)

				entry.label.Text = plr.Name .. "   ·   " .. tostring(dist) .. " м"
				entry.label.TextColor3 = on and ACCENT2 or TEXT
				entry.spec.Text = on and "СТОП" or "СПЕК"

				seen[plr] = true
			end
		end
	end

	for plr, entry in pairs(rows) do
		if not seen[plr] or not plr.Parent then
			entry.row:Destroy()
			rows[plr] = nil
		end
	end
end

local function attach(frame)
	holder = frame
	rows = {}
	refreshList()
end

local function tick(dt)
	if not holder or not holder.Parent then
		return
	end

	-- камеру могли забрать (фрикам, смерть цели) — снимаем статус сами
	if active then
		local cam = Workspace.CurrentCamera
		local char = active.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")

		if not hum or (cam and cam.CameraSubject ~= hum) then
			active = nil
		end
	end

	listAt = listAt + dt

	if listAt >= 1 then
		listAt = 0
		refreshList()
	end
end

Players.PlayerRemoving:Connect(function(plr)
	if active == plr then
		stop()
	end
end)

return {
	attach = attach,
	tick = tick,
	stop = stop,
	refresh = refreshList,
}
end)()


-- ===================== АИМ (ВИДИМЫЙ) =====================
--
-- Лучи и выстрелы не подменяются: наводка видна целиком.
-- Настоящая мышь двигается через mousemoverel — камера игры сама плавно
-- доворачивается, и видно, как прицел уезжает на цель. Если раннер не даёт
-- mousemoverel, остаётся прямое вращение Camera.CFrame (уже без сглаживания:
-- игра каждый кадр перезаписывает камеру своей).
--
-- Три фишки:
--   * предикция движения — целимся туда, где цель будет;
--   * триггер-бот — сам жмёт ЛКМ, когда прицел уже на цели;
--   * приоритет цели: угол / дистанция / HP.

local AIM = (function()

local aim = {
	enabled = false,
	fov = 120,
	distance = 600,
	wallCheck = true,
	npc = true,
	partNames = { "Head" },
	targetChar = nil,
	targetPos = nil,
	targetPart = nil,
	triggerAt = 0,
}

local statusLabel = nil
local targetHighlight = nil

local mouseMoveRel = mousemoverel or (getgenv and getgenv().mousemoverel)
local mouseClick = mouse1click or (getgenv and getgenv().mouse1click)
local mousePress = mouse1press or (getgenv and getgenv().mouse1press)
local mouseRelease = mouse1release or (getgenv and getgenv().mouse1release)

-- Телефон / планшет: настоящей мыши нет, IsMouseButtonPressed всегда false,
-- поэтому на тач-устройствах аим работает без ЛКМ.
local touchOnly = false
pcall(function()
	touchOnly = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
end)

local mouseFails = 0
local mouseProbe = { pending = false, wanted = false, look = nil }

-- Двигать мышью или крутить камеру напрямую.
local function useMouseAim()
	if S.aimForceCam then
		return false
	end
	if touchOnly then
		return false
	end
	return type(mouseMoveRel) == "function"
end

-- части тела: ключ в S.aimParts -> возможные имена у R15 / R6 / кастомных ригов
local AIM_GROUPS = {
	{ key = "Head", names = { "Head" } },
	{ key = "UpperTorso", names = { "UpperTorso" } },
	{ key = "Torso", names = { "Torso" } },
	{ key = "LowerTorso", names = { "LowerTorso" } },
	{ key = "HumanoidRootPart", names = { "HumanoidRootPart" } },
	{ key = "Arms", names = { "LeftUpperArm", "RightUpperArm", "Left Arm", "Right Arm" } },
	{ key = "Hands", names = { "LeftHand", "RightHand", "Left Hand", "Right Hand" } },
	{ key = "Legs", names = { "LeftUpperLeg", "RightUpperLeg", "Left Leg", "Right Leg" } },
	{ key = "Feet", names = { "LeftFoot", "RightFoot", "Left Foot", "Right Foot" } },
}

local function updateStatus()
	if not statusLabel then
		return
	end

	local name = (aim.targetChar and aim.targetChar.Name) or "нет цели"

	if not aim.enabled then
		statusLabel.Text = "аим: выкл"
		statusLabel.TextColor3 = DIM
		return
	end

	if S.menuOpen or S.freecam then
		statusLabel.Text = "аим: ВКЛ · ждёт закрытия меню"
		statusLabel.TextColor3 = DIM
		return
	end

	-- Видимый аим без «Работать без ЛКМ» включается только на зажатой кнопке.
	-- Раньше это было не видно, и казалось, что аим сломался.
	if not S.aimAlways and not touchOnly then
		local held = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
			or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)

		if not held then
			statusLabel.Text = "аим: ВКЛ · зажми ЛКМ или ПКМ"
			statusLabel.TextColor3 = DIM
			return
		end
	end

	local mode = useMouseAim() and "мышь · видно" or "камера · видно"

	statusLabel.Text = "аим: ВКЛ · " .. mode .. " · цель: " .. name
	statusLabel.TextColor3 = ACCENT
end

local function refreshHighlight(char)
	if not (S.aimHighlight and char) then
		if targetHighlight and targetHighlight.Enabled then
			targetHighlight.Enabled = false
		end
		return
	end

	if not targetHighlight then
		local h = Instance.new("Highlight")
		h.Name = "CastAimTarget"
		h.FillColor = ACCENT
		h.FillTransparency = 0.7
		h.OutlineColor = ACCENT2
		h.OutlineTransparency = 0
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.Parent = guiParent
		targetHighlight = h
	end

	if targetHighlight.Adornee ~= char then
		targetHighlight.Adornee = char
	end
	if not targetHighlight.Enabled then
		targetHighlight.Enabled = true
	end
end

-- видно ли цель из точки стрельбы. Никаких хуков: обычный луч движка.
local function isClear(origin, targetPos, tChar, selfChar, cam)
	if not aim.wallCheck then
		return true
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.IgnoreWater = true

	local ignore = {}
	if cam then
		table.insert(ignore, cam)
	end
	if selfChar then
		table.insert(ignore, selfChar)
	end
	if tChar then
		table.insert(ignore, tChar)
	end
	params.FilterDescendantsInstances = ignore

	local ok, hit = pcall(function()
		return Workspace:Raycast(origin, targetPos - origin, params)
	end)

	if ok and hit and hit.Instance then
		return false
	end

	return true
end

-- ===================== ЦЕЛИ: ЛЮБЫЕ МОДЕЛИ =====================
--
-- Игроки, NPC и кастомные риги. Части — по выбранным галочкам; если у модели
-- нет ни одного стандартного имени, берутся любые видимые BasePart (до 24).

local NPC_LIMIT = 400
local npcCache = { at = 0, list = {} }

local function gatherNpcs()
	local now = os.clock()
	local c = npcCache

	if now - c.at < 1 then
		return c.list
	end

	c.at = now

	local list = c.list
	local n = 0
	local selfChar = player.Character
	local visited = 0

	local function consider(inst)
		if visited > NPC_LIMIT then
			return
		end

		visited = visited + 1

		if not inst:IsA("Model") or inst == selfChar then
			return
		end

		local hum = inst:FindFirstChildOfClass("Humanoid")
		if not (hum and hum.Health > 0) then
			return
		end

		if Players:GetPlayerFromCharacter(inst) then
			return
		end

		n = n + 1
		list[n] = inst
	end

	for _, ch in ipairs(Workspace:GetChildren()) do
		if visited > NPC_LIMIT then
			break
		end

		if ch:IsA("Model") then
			consider(ch)
		elseif ch:IsA("Folder") then
			for _, sub in ipairs(ch:GetChildren()) do
				if visited > NPC_LIMIT then
					break
				end
				consider(sub)
			end
		end
	end

	for i = n + 1, #list do
		list[i] = nil
	end

	return list
end

local pointCache = setmetatable({}, { __mode = "k" })

local function aimPoints(char)
	local now = os.clock()
	local e = pointCache[char]

	if e and now - e.at < 0.5 then
		return e.parts
	end

	local parts = {}
	local names = aim.partNames
	local n = 0

	for i = 1, #names do
		local p = char:FindFirstChild(names[i])

		if p and p:IsA("BasePart") then
			n = n + 1
			parts[n] = p
		end
	end

	-- риг без стандартных имён: берём всё видимое, но без фанатизма
	if n == 0 then
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = (hum and hum.RootPart) or char.PrimaryPart

		if root and root:IsA("BasePart") then
			n = 1
			parts[1] = root
		end

		for _, d in ipairs(char:GetDescendants()) do
			if n >= 24 then
				break
			end

			if d:IsA("BasePart") and d ~= root and d.Transparency < 1 then
				n = n + 1
				parts[n] = d
			end
		end
	end

	pointCache[char] = { at = now, parts = parts }

	return parts
end

-- Держим 8 лучших кандидатов и только по ним пускаем лучи на стены.
local CAND_MAX = 8
local candScore = {}
local candPos = {}
local candChar = {}
local candPart = {}
local candCount = 0

local function pushCandidate(score, pos, char, part)
	local i

	if candCount < CAND_MAX then
		candCount = candCount + 1
		i = candCount
	elseif score < candScore[CAND_MAX] then
		i = CAND_MAX
	else
		return
	end

	while i > 1 and candScore[i - 1] > score do
		candScore[i] = candScore[i - 1]
		candPos[i] = candPos[i - 1]
		candChar[i] = candChar[i - 1]
		candPart[i] = candPart[i - 1]
		i = i - 1
	end

	candScore[i] = score
	candPos[i] = pos
	candChar[i] = char
	candPart[i] = part
end

local function findTarget(origin, fovDeg, maxDist)
	local cam = Workspace.CurrentCamera
	if not cam then
		return nil, nil, nil
	end

	local selfChar = player.Character
	local camPos = cam.CFrame.Position
	local look = cam.CFrame.LookVector
	local fovCos = math.cos(math.rad(math.clamp(fovDeg or aim.fov, 10, 180) * 0.5))
	maxDist = maxDist or aim.distance
	local maxDist2 = maxDist * maxDist
	local priority = S.aimPriority or "angle"

	candCount = 0

	local function consider(char)
		if not char or char == selfChar then
			return
		end

		local hum = char:FindFirstChildOfClass("Humanoid")

		if hum and hum.Health <= 0 then
			return
		end

		local hp = hum and hum.Health or 1000
		local parts = aimPoints(char)

		for i = 1, #parts do
			local part = parts[i]

			if part and part.Parent then
				local delta = part.Position - camPos
				local d2 = delta.X * delta.X + delta.Y * delta.Y + delta.Z * delta.Z

				if d2 > 0.25 and d2 <= maxDist2 then
					local dist = math.sqrt(d2)
					local dot = delta:Dot(look) / dist

					if dot >= fovCos then
						local score

						if priority == "distance" then
							score = dist
						elseif priority == "hp" then
							score = hp
						else
							score = math.acos(math.clamp(dot, -1, 1)) + dist * 0.0005
						end

						pushCandidate(score, part.Position, char, part)
					end
				end
			end
		end
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			consider(plr.Character)
		end
	end

	if aim.npc then
		local list = gatherNpcs()

		for i = 1, #list do
			consider(list[i])
		end
	end

	for i = 1, candCount do
		if isClear(origin, candPos[i], candChar[i], selfChar, cam) then
			return candPos[i], candChar[i], candPart[i]
		end
	end

	return nil, nil, nil
end

local lastSearch = 0

local function isAiming()
	if not aim.enabled then
		return false
	end
	if S.menuOpen or S.freecam then
		return false
	end
	-- на телефоне ЛКМ нет — иначе аим никогда не включался бы
	if S.aimAlways or touchOnly then
		return true
	end
	-- многие игры на ПК целятся по ПКМ (ADS), поэтому держим ЛКМ или ПКМ
	if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
		return true
	end
	return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
end

local function aimStepImpl(dt)
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end

	local now = os.clock()
	local pos

	if isAiming() then
		if now - lastSearch >= 0.06 then
			lastSearch = now
			local p, char, part = findTarget(cam.CFrame.Position)
			aim.targetPos = p
			aim.targetChar = char
			aim.targetPart = part
		end

		pos = aim.targetPos
	end

	if not pos then
		if not aim.enabled and aim.targetChar then
			aim.targetChar = nil
		end

		return
	end

	-- предикция: целимся туда, где цель будет через N сотых секунды
	local lead = (S.aimPredict or 0) / 100

	if lead > 0 then
		local part = aim.targetPart
		if part and part.Parent then
			pos = pos + part.AssemblyLinearVelocity * lead
		end
	end

	local screen, visible = cam:WorldToViewportPoint(pos)
	if not visible then
		return
	end

	local vp = cam.ViewportSize
	local dx = screen.X - vp.X * 0.5
	local dy = screen.Y - vp.Y * 0.5

	if dx * dx + dy * dy < 9 then
		dx = 0
		dy = 0
	end

	local smooth = math.clamp(S.aimSmooth or 14, 2, 40)
	local k = 1 - math.exp(-smooth * (dt or 0.016))

	-- шаг ограничен: за один кадр прицел не телепортируется.
	local stepLimit = 170
	local stepX = math.clamp(dx * k, -stepLimit, stepLimit)
	local stepY = math.clamp(dy * k, -stepLimit, stepLimit)

	if useMouseAim() then
		-- mousemoverel отправляет ввод, камера поворачивается уже на следующем
		-- кадре. Поэтому проверяем на кадр позже: если за ~0.5 с камера ни разу
		-- не сдвинулась, значит раннер/игра игнорирует mousemoverel и надо
		-- переходить на прямое вращение камеры.
		if mouseProbe.pending then
			if mouseProbe.wanted then
				local d = (cam.CFrame.LookVector - mouseProbe.look).Magnitude

				if d < 0.00002 then
					mouseFails = mouseFails + 1
				else
					mouseFails = 0
				end
			end

			mouseProbe.pending = false
		end

		pcall(mouseMoveRel, stepX, stepY)

		if math.abs(stepX) + math.abs(stepY) > 1 then
			mouseProbe.look = cam.CFrame.LookVector
			mouseProbe.wanted = true
			mouseProbe.pending = true
		end

		if mouseFails > 60 then
			mouseFails = 0
			mouseMoveRel = nil
			updateStatus()
		end
	else
		-- камера напрямую, но с тем же смузом, чтобы не дёргалось
		local goal = CFrame.lookAt(cam.CFrame.Position, pos)
		cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(k * 1.2, 0.08, 0.9))
	end

	-- поворот персонажа — для плейсов, где сервер смотрит на торс
	if S.aimTurnChar and not S.noclip then
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")

		if root then
			local flat = Vector3.new(pos.X, root.Position.Y, pos.Z)

			if (flat - root.Position).Magnitude > 0.35 then
				root.CFrame = CFrame.lookAt(root.Position, flat)
			end
		end
	end

	-- триггер-бот: прицел уже на цели — жмём ЛКМ
	if S.aimTrigger then
		local origin = cam.CFrame.Position
		local dir = pos - origin

		if dir.Magnitude > 0.5 and cam.CFrame.LookVector:Dot(dir.Unit) > 0.9986 then
			if now - aim.triggerAt >= 0.18 then
				aim.triggerAt = now

				if mouseClick then
					pcall(mouseClick)
				elseif mousePress and mouseRelease then
					pcall(mousePress)
					task.delay(0.045, function()
						pcall(mouseRelease)
					end)
				end
			end
		end
	end
end

local statusTick = 0

-- Ошибку внутри шага аима показываем в статусе, иначе она просто молча
-- убивает наводку каждый кадр и выглядит как «аим сломался».
local aimErrAt = 0

local function aimStep(dt)
	local okStep, errStep = pcall(aimStepImpl, dt)

	if not okStep then
		local nowErr = os.clock()

		if nowErr - aimErrAt > 3 then
			aimErrAt = nowErr

			if statusLabel then
				statusLabel.Text = "аим: ошибка — " .. tostring(errStep)
				statusLabel.TextColor3 = Color3.fromRGB(255, 120, 120)
			end

			warn("CastDLC aim error: " .. tostring(errStep))
		end
	end
end

local function updateTick(dt)
	if not aim.enabled then
		if targetHighlight and targetHighlight.Enabled then
			refreshHighlight(nil)
		end
		return
	end

	statusTick = statusTick + (dt or 0)
	if statusTick < 0.2 then
		return
	end
	statusTick = 0

	if not aim.targetChar then
		local cam = Workspace.CurrentCamera
		if cam then
			local _, char = findTarget(cam.CFrame.Position)
			aim.targetChar = char
		end
	end

	refreshHighlight(aim.targetChar)
	updateStatus()
end

local function rebuildPartNames()
	local out = {}
	local chosen = S.aimParts

	if chosen then
		for _, group in ipairs(AIM_GROUPS) do
			if chosen[group.key] then
				for _, n in ipairs(group.names) do
					out[#out + 1] = n
				end
			end
		end
	end

	-- ничего не выбрано — бьём в голову, чтобы аим не отключался сам
	if #out == 0 then
		out[1] = "Head"
	end

	aim.partNames = out
end

local function syncSettings()
	aim.fov = S.aimFov or 120
	aim.distance = S.aimDistance or 600
	aim.wallCheck = S.aimWallCheck and true or false
	aim.npc = S.aimNpc and true or false

	rebuildPartNames()

	lastSearch = 0
	pointCache = setmetatable({}, { __mode = "k" })
end

local function setEnabled(on)
	aim.enabled = on
	S.aim = on

	aim.targetChar = nil
	aim.targetPos = nil
	aim.targetPart = nil
	lastSearch = 0

	if not on then
		refreshHighlight(nil)
	end

	updateStatus()
end

pcall(syncSettings)

-- Доворот камеры — после камеры игры (Camera = 200), иначе кадр отрисуется
-- со старой камерой. С mousemoverel порядок не важен, но пусть будет честно.
local bound = pcall(function()
	RunService:BindToRenderStep("CastAimStep", 201, aimStep)
end)

if not bound then
	RunService.RenderStepped:Connect(aimStep)
end

return {
	aim = aim,
	setEnabled = setEnabled,
	syncSettings = syncSettings,
	updateStatus = updateStatus,
	updateTick = updateTick,
	refreshHighlight = refreshHighlight,
	bindStatus = function(label)
		statusLabel = label
	end,
}
end)()

-- ===================== ФРИКАМ / ТЕЛО ДАЛЕКО =====================
--
-- Персонаж физически уезжает далеко от мира (бездна/убийцы его не видят),
-- а камера летает отдельно, как фрикам. На выстрел персонаж мгновенно
-- телепортируется под камеру (и на секунду перестаёт быть anchored, чтобы
-- сервер увидел новую позицию), стреляет и уезжает обратно.
--
-- Камера Scriptable: крутим её сами мышью, игра её не перезаписывает.
-- Управление: WASD, Space/Ctrl — вверх/вниз, Shift — быстрее.

local INVIS = (function()

local state = {
	enabled = false,
	height = 400,
	-- скорость полёта камеры; 0 = висит на месте
	speed = 60,
	sens = 0.0035,
	returnOnAction = true,
	-- сколько держать тело у камеры после клика. Если пули не попадают —
	-- увеличивай: серверу нужно время, чтобы увидеть новую позицию.
	returnMs = 200,
	-- насколько тело ниже камеры в момент выстрела (чтобы камера не была
	-- внутри головы и ствол не упирался в себя)
	shootDrop = 4,
	pos = nil,
	yaw = 0,
	pitch = 0,
	burstUntil = 0,
	lastBurstAt = 0,
	savedCFrame = nil,
}

-- GetMouseDelta читает движение мыши напрямую и не зависит от того,
-- пометила ли игра событие как processed. Именно из-за processed камера
-- раньше не крутилась в инвизе.
local mouseDeltaOk = pcall(function()
	return UserInputService:GetMouseDelta()
end)

local statusLabel = nil

local function getParts()
	local char = player.Character

	if not char then
		return nil, nil, nil
	end

	return char, char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart")
end

local function setStatus(text, color)
	if statusLabel then
		statusLabel.Text = text
		statusLabel.TextColor3 = color or ACCENT
	end
end

-- «На месте»: прячем только свою модель. Сервер позицию не меняет,
-- камера остаётся обычной и привязана к персонажу.
--
-- LocalTransparencyModifier одного мало: движок пересчитывает его каждый
-- кадр и возвращает модель. Поэтому ставим ещё и настоящий Transparency —
-- это свойство движок не трогает, и модель реально исчезает.
local hidden = {}
local hiddenParts = {}
local unhideChar

local function applyHide(d)
	if d:IsA("BasePart") then
		hidden[d] = { t = d.Transparency, l = d.LocalTransparencyModifier }
		d.Transparency = 1
		d.LocalTransparencyModifier = 1
		hiddenParts[#hiddenParts + 1] = d
	elseif d:IsA("Decal") or d:IsA("Texture") then
		hidden[d] = { t = d.Transparency }
		d.Transparency = 1
	elseif d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
		hidden[d] = { e = d.Enabled }
		d.Enabled = false
	elseif d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") then
		hidden[d] = { e = d.Enabled }
		d.Enabled = false
	end
end

local function hideChar(char)
	unhideChar()

	if not char then
		return
	end

	for _, d in ipairs(char:GetDescendants()) do
		applyHide(d)
	end
end

unhideChar = function()
	for obj, v in pairs(hidden) do
		if obj and obj.Parent then
			if obj:IsA("BasePart") then
				obj.Transparency = v.t
				obj.LocalTransparencyModifier = v.l
			elseif obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then
				obj.Enabled = v.e
			elseif obj:IsA("Decal") or obj:IsA("Texture") then
				obj.Transparency = v.t
			elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
				obj.Enabled = v.e
			end
		end
	end

	hidden = {}
	hiddenParts = {}
end

-- доскрыть новое: аксессуары, неймтаг и прочее, что игра добавила позже
local function refreshHide(char)
	if not char then
		return
	end

	for _, d in ipairs(char:GetDescendants()) do
		if not hidden[d] then
			applyHide(d)
		end
	end
end

-- на всякий случай каждый кадр держим и LTM, и Transparency
local function rehide()
	for _, part in ipairs(hiddenParts) do
		if part and part.Parent then
			part.Transparency = 1
			part.LocalTransparencyModifier = 1
		end
	end
end

local function restore()
	local _, hum, root = getParts()

	unhideChar()

	if state.farActive and root then
		root.Anchored = false

		if state.pos then
			local rot = state.savedCFrame and (state.savedCFrame - state.savedCFrame.Position) or CFrame.new()
			root.CFrame = CFrame.new(state.pos) * rot
		end

		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end

	state.farActive = false
	S.invisActive = false

	local cam = Workspace.CurrentCamera

	if cam then
		cam.CameraType = Enum.CameraType.Custom

		if hum then
			cam.CameraSubject = hum
		end
	end
end

local function setEnabled(on)
	on = on and true or false

	local _, hum, root = getParts()

	if on then
		if not (root and hum) then
			state.enabled = false
			setStatus("INVISIBLE: нет персонажа", Color3.fromRGB(255, 140, 140))
			return false
		end

		state.enabled = true
		state.pos = root.Position
		state.savedCFrame = root.CFrame
		state.burstUntil = 0
		-- этот режим всегда «тело далеко»: локальную прозрачность убрали
		state.farActive = true
		S.invisActive = true
		S.invisFar = true

		local cam = Workspace.CurrentCamera

		if cam then
			local look = cam.CFrame.LookVector
			state.yaw = math.atan2(-look.X, -look.Z)
			state.pitch = math.asin(math.clamp(look.Y, -1, 1))
		end

		root.Anchored = true
		setStatus("INVISIBLE: тело уведено · высота " .. math.floor(state.height), ACCENT)
	else
		if not state.enabled then
			return false
		end

		state.enabled = false
		S.invisActive = false
		restore()
		setStatus("INVISIBLE: выключен", Color3.fromRGB(150, 150, 150))
	end

	return state.enabled
end

-- Куда поставить тело в момент выстрела: чуть ниже камеры, чтобы камера
-- не была внутри головы, а ствол смотрел туда же, куда прицел.
local function shootTarget()
	local drop = math.clamp(state.shootDrop or 4, 0, 20)
	return state.pos + Vector3.new(0, 2.5 - drop, 0)
end

-- Возврат на выстрел: делаем это СРАЗУ в InputBegan, а не на следующем
-- кадре. Иначе игра успевает обработать клик, пока тело ещё далеко.
-- Anchored на время выстрела снимаем: иначе клиент не репликует позицию
-- на сервер и попадания не засчитываются.
local function burst()
	if not state.enabled or not state.farActive or not state.returnOnAction then
		return
	end

	local now = os.clock()

	if now - state.lastBurstAt < 0.02 then
		return
	end

	state.lastBurstAt = now
	state.burstUntil = now + math.clamp(state.returnMs or 200, 20, 600) / 1000

	local _, hum, root = getParts()
	if not (root and hum) then
		return
	end

	root.Anchored = false
	root.CFrame = CFrame.new(shootTarget()) * CFrame.Angles(0, state.yaw or 0, 0)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

-- Заспавниться там, где сейчас камера: тело переезжает под камеру,
-- фрикам выключается, камера возвращается к персонажу.
local function spawnHere()
	if not state.enabled then
		setStatus("INVISIBLE: сначала включи режим", Color3.fromRGB(255, 140, 140))
		return false
	end

	local cam = Workspace.CurrentCamera
	local _, hum, root = getParts()

	if not (cam and root and hum) then
		return false
	end

	local pos = cam.CFrame.Position - Vector3.new(0, 3, 0)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character }
	params.IgnoreWater = true

	local okHit, hit = pcall(function()
		return Workspace:Raycast(cam.CFrame.Position, Vector3.new(0, -500, 0), params)
	end)

	if okHit and hit then
		pos = hit.Position + Vector3.new(0, 3.2, 0)
	end

	state.pos = pos
	state.savedCFrame = CFrame.new(pos) * CFrame.Angles(0, state.yaw or 0, 0)

	-- restore() поставит тело в state.pos и вернёт обычную камеру
	setEnabled(false)
	setStatus("INVISIBLE: заспавнился у камеры", ACCENT)
	return true
end

local lastHide = 0

local function update(dt)
	if not state.enabled then
		return
	end

	local char, hum, root = getParts()

	if not root then
		return
	end

	-- этот режим всегда «тело далеко»
	if not state.farActive then
		return
	end

	local cam = Workspace.CurrentCamera

	if not state.pos then
		state.pos = root.Position
		state.savedCFrame = root.CFrame
	end

	-- поворот камеры мышью: каждый кадр читаем дельту напрямую
	if mouseDeltaOk and not S.menuOpen and not UserInputService:GetFocusedTextBox() then
		local okDelta, md = pcall(function()
			return UserInputService:GetMouseDelta()
		end)

		if okDelta and md then
			local sens = state.sens or 0.0035
			state.yaw = state.yaw - md.X * sens
			state.pitch = math.clamp(state.pitch - md.Y * sens, -1.5, 1.5)
		end
	end

	-- движение якоря (камера летит, персонаж остаётся далеко)
	local fwd, side, up = 0, 0, 0

	if not S.menuOpen and not UserInputService:GetFocusedTextBox() then
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then
			fwd = fwd + 1
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then
			fwd = fwd - 1
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then
			side = side + 1
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then
			side = side - 1
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			up = up + 1
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
			or UserInputService:IsKeyDown(Enum.KeyCode.RightControl) then
			up = up - 1
		end
	end

	if fwd ~= 0 or side ~= 0 or up ~= 0 then
		local yawCF = CFrame.Angles(0, state.yaw, 0)
		local move = yawCF.LookVector * fwd + yawCF.RightVector * side + Vector3.new(0, up, 0)

		if move.Magnitude > 0 then
			local speed = (state.speed or 60) * ((UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and 3) or 1)
			state.pos = state.pos + move.Unit * speed * dt
		end
	end

	local now = os.clock()
	-- тело возвращается и пока зажата ЛКМ: тогда выстрел гарантированно
	-- уходит из правильной точки, даже если игра обработала клик раньше нас
	local lmb = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
	local firing = state.returnOnAction and lmb
	local bursting = state.returnOnAction and (now < state.burstUntil or firing)
	local target = bursting and shootTarget() or (state.pos + Vector3.new(0, state.height, 0))

	-- держим персонажа в безопасной точке. Во время выстрела снимаем
	-- Anchored: иначе клиент не репликует позицию на сервер и пули
	-- не засчитываются.
	if bursting then
		if root.Anchored then
			root.Anchored = false
		end
	elseif not root.Anchored then
		root.Anchored = true
	end

	root.CFrame = CFrame.new(target) * CFrame.Angles(0, state.yaw or 0, 0)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero

	if not S.freecam and cam then
		if cam.CameraType ~= Enum.CameraType.Scriptable then
			cam.CameraType = Enum.CameraType.Scriptable
		end

		cam.CFrame = CFrame.new(state.pos + Vector3.new(0, 2.5, 0))
			* CFrame.fromEulerAnglesYXZ(state.pitch, state.yaw, 0)
	end
end

-- запасной путь, если в этой сборке Roblox нет GetMouseDelta
if not mouseDeltaOk then
	UserInputService.InputChanged:Connect(function(input, processed)
		if not state.enabled or S.menuOpen then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseMovement then
			local sens = state.sens or 0.0035
			state.yaw = state.yaw - input.Delta.X * sens
			state.pitch = math.clamp(state.pitch - input.Delta.Y * sens, -1.5, 1.5)
		end
	end)
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not state.enabled then
		return
	end

	local t = input.UserInputType
	local k = input.KeyCode

	if t == Enum.UserInputType.MouseButton1
		or t == Enum.UserInputType.MouseButton2
		or t == Enum.UserInputType.Touch
		or k == Enum.KeyCode.E
		or k == Enum.KeyCode.F
		or k == Enum.KeyCode.R
		or k == Enum.KeyCode.Q then
		burst()
	end
end)

player.CharacterAdded:Connect(function(char)
	if not state.enabled then
		return
	end

	if not state.farActive then
		--新模式: просто заново прячем новую модель
		task.wait(0.35)

		if state.enabled and not state.farActive then
			hideChar(char)
		end

		return
	end

	local root = char:WaitForChild("HumanoidRootPart", 6)

	if root and state.enabled then
		state.pos = root.Position
		state.savedCFrame = root.CFrame
	end
end)

pcall(function()
	RunService:UnbindFromRenderStep("CastInvisStep")
end)

local invisBound = pcall(function()
	RunService:BindToRenderStep("CastInvisStep", 2003, function(dt)
		pcall(update, dt)
	end)
end)

-- если движок не принял приоритет — хотя бы обычный RenderStepped
if not invisBound then
	RunService.RenderStepped:Connect(function(dt)
		pcall(update, dt)
	end)
end

return {
	state = state,
	enabled = function()
		return state.enabled
	end,
	setEnabled = setEnabled,
	burst = burst,
	spawnHere = spawnHere,
	bindStatus = function(label)
		statusLabel = label
	end,
	update = update,
}
end)()

-- ===================== БАЙПАСС · АНТИ-ТЕЛЕПОРТ =====================
--
-- Два слоя, оба выключаются:
--   1) АНТИ-ТЕЛЕПОРТ (всегда без хуков) — запоминает безопасную точку,
--      а если персонажа резко сдвинуло больше порога, возвращает его
--      назад и гасит скорость. Именно это держит тело в ноуклипе/фрикаме.
--   2) БЛОКИРОВКА РЕПОРТОВ (по желанию) — старый режим: хук __namecall
--      глушит исходящие вызовы на ремоуты с anticheat / detect / report /
--      ban / kick в имени и считает, сколько репортов не ушло. Хук
--      заметен для namecallinstance, поэтому по умолчанию ВЫКЛЮЧЕН.
--
-- Серверный телепорт или кик это не отменяет — из клиента невозможно.
-- Счётчики и последнее событие видны в HUD справа сверху.

local BYPASS = (function()

local state = {
	enabled = false,
	anchor = S.bypassAnchor ~= false,
	threshold = S.bypassThreshold or 0,
	restored = 0,
	blocked = 0,
	kicks = 0,
	lastBlocked = 0,
	lastEvent = "",
	lastEventAt = 0,
	hookOn = S.bypassReports == true,
	hooked = false,
	showServer = S.bypassServerBox == true,
	why = "",
}

local statusLabel = nil
local lastStatus = 0
local safeCF = nil
local safeChar = nil
local cooldownUntil = 0

local function setStatus(text, color)
	if statusLabel then
		statusLabel.Text = text
		statusLabel.TextColor3 = color or ACCENT
	end
end

local function noteEvent(text)
	state.lastEvent = text
	state.lastEventAt = os.clock()
end

-- ===================== СТАРЫЙ БЛОК РЕПОРТОВ =====================
-- Возвращён по просьбе: считает и глушит античит-вызовы. Работает
-- только когда включён отдельный тумблер «Блокировать репорты».

local KEYS = {
	"anticheat",
	"anti-cheat",
	"detect",
	"flag",
	"report",
	"violation",
	"cheat",
	"exploit",
	"ban",
	"kick",
	"suspicious",
	"hack",
}

local verdict = setmetatable({}, { __mode = "k" })
local oldNamecall = nil
local inHook = false

local function remotePath(obj)
	local names = {}
	local node = obj

	for _ = 1, 4 do
		if not node then
			break
		end

		local name = node.Name
		if type(name) ~= "string" then
			break
		end

		table.insert(names, 1, name)
		node = node.Parent
	end

	return table.concat(names, "/"):lower()
end

local function isAnticheatRemote(obj)
	local cached = verdict[obj]

	if cached ~= nil then
		return cached
	end

	local path = remotePath(obj)
	local hit = false

	for _, key in ipairs(KEYS) do
		if path:find(key, 1, true) then
			hit = true
			break
		end
	end

	verdict[obj] = hit
	return hit
end

local function hookNamecall(self, ...)
	if not state.enabled or not state.hookOn or inHook then
		return oldNamecall(self, ...)
	end

	if type(getnamecallmethod) ~= "function" then
		return oldNamecall(self, ...)
	end

	local method = getnamecallmethod()

	if method ~= "FireServer" and method ~= "InvokeServer" and method ~= "Kick" then
		return oldNamecall(self, ...)
	end

	-- вызовы нашего же скрипта не трогаем
	if type(checkcaller) == "function" then
		local ok, ours = pcall(checkcaller)

		if ok and ours then
			return oldNamecall(self, ...)
		end
	end

	inHook = true

	local okCheck, blocked, label = pcall(function()
		if method == "Kick" then
			if typeof(self) == "Instance" and self:IsA("Player") then
				state.kicks = state.kicks + 1
				return true, "локальный кик заблокирован"
			end

			return false
		end

		if typeof(self) == "Instance"
			and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction"))
			and isAnticheatRemote(self)
		then
			state.blocked = state.blocked + 1
			return true, "репорт заблокирован: " .. tostring(self.Name)
		end

		return false
	end)

	inHook = false

	if okCheck and blocked then
		if label then
			noteEvent(label)
		end

		return nil
	end

	return oldNamecall(self, ...)
end

local function hookReady()
	if state.hooked then
		return true
	end

	local previous = nil

	if type(hookmetamethod) == "function" then
		local ok, prev = pcall(function()
			return hookmetamethod(game, "__namecall", hookNamecall)
		end)

		if ok and type(prev) == "function" then
			previous = prev
		end
	end

	if not previous and type(getrawmetatable) == "function" then
		local okMt, mt = pcall(getrawmetatable, game)

		if okMt and type(mt) == "table" then
			local prev = rawget(mt, "__namecall")

			if type(prev) == "function" then
				local okSet = pcall(function()
					if type(setreadonly) == "function" then
						setreadonly(mt, false)
					end

					mt.__namecall = hookNamecall

					if type(setreadonly) == "function" then
						setreadonly(mt, true)
					end
				end)

				if okSet then
					previous = prev
				end
			end
		end
	end

	if not previous then
		state.why = "хук не поставился (нет hookmetamethod)"
		return false
	end

	oldNamecall = previous
	state.hooked = true
	state.why = ""
	return true
end

-- ===================== АНТИ-ТЕЛЕПОРТ =====================

local function moveActive()
	return S.noclip or S.freecam or INVIS.enabled()
end

local lastPos = nil
local lastAt = 0

-- «Серверная» точка: последняя спокойная позиция без ноуклипа/фрикама/
-- инвиза. Именно её сервер видел до того, как ты начал летать сквозь стены.
-- Рисуется отдельным тумблером, чтобы видеть разницу с реальным телом.
local serverPos = nil

-- Любой скачок позиции сверх обычного шага сразу откатывается.
-- Порог больше не раздувается текущей скоростью: сразу после серверного
-- телепорта тело разгоняется, и старый расчёт пропускал такой скачок.
local function sample()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if not (char and hum and root) or hum.Health <= 0 then
		safeCF, safeChar, lastPos = nil, nil, nil
		return
	end

	local now = os.clock()

	-- свой клик-варп: полсекунды после него не считаем скачок аномалией
	if S.selfWarpAt and now - S.selfWarpAt < 0.5 then
		safeCF = root.CFrame
		lastPos = root.Position
		lastAt = now
		return
	end

	if safeChar ~= char then
		safeChar = char
		safeCF = root.CFrame
		lastPos = root.Position
		lastAt = now
		serverPos = root.Position
		return
	end

	if not state.enabled or not state.anchor then
		safeCF = root.CFrame
		lastPos = root.Position
		lastAt = now

		if not moveActive() then
			serverPos = root.Position
		end

		return
	end

	-- в транспорте/на сиденье позицию меняет игра — не трогаем
	if hum.Sit or hum.SeatPart then
		safeCF = root.CFrame
		lastPos = root.Position
		lastAt = now
		return
	end

	-- Ноуклип, Invisible и фрикам двигают тело сами. Байпасс в это не лезет:
	-- иначе откат перебивает полёт, сервер не получает новую позицию,
	-- и залёт получается визуальным — при выключении байпасса тепает назад.
	if moveActive() then
		safeCF = root.CFrame
		lastPos = root.Position
		lastAt = now
		return
	end

	if not lastPos then
		lastPos = root.Position
		lastAt = now
		safeCF = root.CFrame
		return
	end

	local dt = math.clamp(now - lastAt, 0.001, 0.35)
	local moved = (root.Position - lastPos).Magnitude

	-- нормальный шаг: скорость ходьбы/падения, но физику режем, чтобы
	-- серверный телепорт не мог сам себе поднять порог
	local speed = math.max(hum.WalkSpeed or 16, 16)
	local vel = math.min(root.AssemblyLinearVelocity.Magnitude, 250)

	if vel > speed then
		speed = vel
	end

	-- «Порог, студ»: 0 — авто по скорости, >0 — ручной максимум скачка.
	local allowed = (state.threshold and state.threshold > 0)
		and state.threshold
		or (speed * dt * 2 + 8)

	if moved > allowed then
		root.CFrame = safeCF
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero

		state.restored = state.restored + 1
		state.lastBlocked = moved
		noteEvent("телепорт отменён: " .. math.floor(moved) .. " студ")
		lastPos = root.Position
		lastAt = os.clock()
		return
	end

	safeCF = root.CFrame
	lastPos = root.Position
	lastAt = now

	if not moveActive() then
		serverPos = root.Position
	end
end

-- ===================== HUD СПРАВА СВЕРХУ =====================

local hudGui = nil
local hudDot = nil
local hudState = nil
local hudCounts = nil
local hudRestored = nil
local hudEvent = nil
local hudLast = 0

local function buildHud()
	if hudGui and hudGui.Parent then
		return
	end

	local g = Instance.new("ScreenGui")
	g.Name = "CastBypassHud"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.DisplayOrder = 98
	g.Parent = guiParent
	hudGui = g

	local card = Instance.new("Frame")
	card.Name = "BypassCard"
	card.AnchorPoint = Vector2.new(1, 0)
	card.Position = UDim2.new(1, -12, 0, 12)
	card.Size = UDim2.fromOffset(206, 88)
	card.BackgroundColor3 = PANEL
	card.BackgroundTransparency = 0.12
	card.BorderSizePixel = 0
	card.Parent = g

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = card

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.Transparency = 0.72
	stroke.Thickness = 1
	stroke.Parent = card

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 12)
	pad.PaddingRight = UDim.new(0, 12)
	pad.PaddingTop = UDim.new(0, 9)
	pad.PaddingBottom = UDim.new(0, 9)
	pad.Parent = card

	local head = Instance.new("TextLabel")
	head.Size = UDim2.new(1, -18, 0, 14)
	head.BackgroundTransparency = 1
	head.Font = Enum.Font.GothamBold
	head.TextSize = 11
	head.TextColor3 = ACCENT
	head.TextXAlignment = Enum.TextXAlignment.Left
	head.Text = "БАЙПАСС"
	head.Parent = card

	hudDot = Instance.new("Frame")
	hudDot.AnchorPoint = Vector2.new(1, 0.5)
	hudDot.Position = UDim2.new(1, 0, 0, 7)
	hudDot.Size = UDim2.fromOffset(7, 7)
	hudDot.BackgroundColor3 = Color3.fromRGB(120, 120, 132)
	hudDot.BorderSizePixel = 0
	hudDot.Parent = card

	local dotCorner = Instance.new("UICorner")
	dotCorner.CornerRadius = UDim.new(1, 0)
	dotCorner.Parent = hudDot

	hudState = Instance.new("TextLabel")
	hudState.Size = UDim2.new(1, -4, 0, 16)
	hudState.Position = UDim2.fromOffset(0, 16)
	hudState.BackgroundTransparency = 1
	hudState.Font = Enum.Font.GothamMedium
	hudState.TextSize = 11
	hudState.TextColor3 = DIM
	hudState.TextXAlignment = Enum.TextXAlignment.Left
	hudState.Text = "выключен"
	hudState.Parent = card

	hudCounts = Instance.new("TextLabel")
	hudCounts.Size = UDim2.new(1, -4, 0, 14)
	hudCounts.Position = UDim2.fromOffset(0, 33)
	hudCounts.BackgroundTransparency = 1
	hudCounts.Font = Enum.Font.GothamMedium
	hudCounts.TextSize = 10
	hudCounts.TextColor3 = TEXT
	hudCounts.TextXAlignment = Enum.TextXAlignment.Left
	hudCounts.Text = "репортов 0 · киков 0"
	hudCounts.Parent = card

	hudRestored = Instance.new("TextLabel")
	hudRestored.Size = UDim2.new(1, -4, 0, 14)
	hudRestored.Position = UDim2.fromOffset(0, 48)
	hudRestored.BackgroundTransparency = 1
	hudRestored.Font = Enum.Font.GothamMedium
	hudRestored.TextSize = 10
	hudRestored.TextColor3 = DIM
	hudRestored.TextXAlignment = Enum.TextXAlignment.Left
	hudRestored.Text = "возвратов 0"
	hudRestored.Parent = card

	hudEvent = Instance.new("TextLabel")
	hudEvent.Size = UDim2.new(1, -4, 0, 13)
	hudEvent.Position = UDim2.fromOffset(0, 64)
	hudEvent.BackgroundTransparency = 1
	hudEvent.Font = Enum.Font.GothamMedium
	hudEvent.TextSize = 9
	hudEvent.TextColor3 = Color3.fromRGB(150, 150, 162)
	hudEvent.TextXAlignment = Enum.TextXAlignment.Left
	hudEvent.TextTruncate = Enum.TextTruncate.AtEnd
	hudEvent.Text = "ждёт событий"
	hudEvent.Parent = card
end

local function updateHud()
	-- Экранный лог байпасса убран: на экране остаётся только хитлог.
	if hudGui then
		hudGui:Destroy()
		hudGui = nil
	end
	return
end

-- ===================== ХИТБОКС «СЕРВЕРНОЙ» ПОЗИЦИИ =====================
--
-- Красная коробка на последней спокойной точке: там персонаж был до
-- ноуклипа/фрикама. Если полёт сквозь стену сервер не признаёт, коробка
-- остаётся за стеной — видно, где тебя на самом деле держит сервер.

local serverLines = nil

local SERVER_BOX_SIZE = Vector3.new(4.2, 6, 3)
local SERVER_CORNERS = {
	{ -1, -1, -1 }, { 1, -1, -1 }, { 1, -1, 1 }, { -1, -1, 1 },
	{ -1, 1, -1 }, { 1, 1, -1 }, { 1, 1, 1 }, { -1, 1, 1 },
}
local SERVER_EDGES = {
	{ 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 1 },
	{ 5, 6 }, { 6, 7 }, { 7, 8 }, { 8, 5 },
	{ 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 },
}

local function hideServerBox()
	if not serverLines then
		return
	end

	for _, line in ipairs(serverLines) do
		pcall(function()
			line.Visible = false
		end)
	end
end

local function ensureServerBox()
	if serverLines then
		return
	end

	if Drawing == nil then
		return
	end

	serverLines = {}

	for i = 1, 12 do
		local ok, line = pcall(function()
			return Drawing.new("Line")
		end)

		if ok and line then
			pcall(function()
				line.Thickness = 1.5
				line.Color = Color3.fromRGB(255, 90, 90)
				line.Transparency = 0.2
				line.Visible = false
			end)

			serverLines[i] = line
		end
	end
end

local function updateServerBox()
	local show = state.showServer and serverPos ~= nil

	if not show then
		hideServerBox()
		return
	end

	ensureServerBox()

	if not serverLines then
		return
	end

	local cam = Workspace.CurrentCamera
	if not cam then
		hideServerBox()
		return
	end

	local sx = SERVER_BOX_SIZE.X / 2
	local sy = SERVER_BOX_SIZE.Y / 2
	local sz = SERVER_BOX_SIZE.Z / 2
	local points = {}

	for i = 1, 8 do
		local off = SERVER_CORNERS[i]
		local sp, on = cam:WorldToViewportPoint(
			serverPos + Vector3.new(off[1] * sx, off[2] * sy, off[3] * sz)
		)

		points[i] = { v = Vector2.new(sp.X, sp.Y), on = on }
	end

	for i = 1, 12 do
		local line = serverLines[i]
		local edge = SERVER_EDGES[i]
		local a, b = points[edge[1]], points[edge[2]]

		if line then
			if a and b and a.on and b.on and (a.v - b.v).Magnitude < 2000 then
				line.From = a.v
				line.To = b.v
				line.Visible = true
			else
				line.Visible = false
			end
		end
	end
end

-- ===================== СТАТУС / API =====================

local function statusText()
	if not state.enabled then
		return "БАЙПАСС: выключен · репортов " .. state.blocked, DIM
	end

	if not state.anchor then
		return "БАЙПАСС: ВКЛ · возврат позиции выкл · репортов " .. state.blocked, DIM
	end

	local hook = state.hookOn and (" · анти-репорт" .. (state.hooked and "" or " (нет хука)")) or ""

	return "БАЙПАСС: ВКЛ · репортов " .. state.blocked
		.. " · киков " .. state.kicks
		.. " · возвратов " .. state.restored .. hook, ACCENT
end

local function refreshStatus(force)
	local now = os.clock()

	if not force and now - lastStatus < 0.35 then
		return
	end

	lastStatus = now
	setStatus(statusText())
	updateHud()
end

local function setEnabled(on)
	state.enabled = on and true or false
	state.anchor = S.bypassAnchor ~= false
	state.threshold = S.bypassThreshold or 0
	state.hookOn = S.bypassReports == true
	S.bypass = state.enabled
	safeCF, safeChar = nil, nil

	if state.enabled and state.hookOn then
		hookReady()
	end

	noteEvent(state.enabled and "включён" or "выключен")
	refreshStatus(true)
	return state.enabled
end

local function setAnchor(on)
	state.anchor = on and true or false
	S.bypassAnchor = state.anchor
	safeCF, safeChar = nil, nil
	refreshStatus(true)
	return state.anchor
end

local function setThreshold(value)
	local v = tonumber(value) or 0

	if v < 0 then
		v = 0
	end

	state.threshold = v
	S.bypassThreshold = v
	refreshStatus(true)
	return v
end

local function setReports(on)
	state.hookOn = on and true or false
	S.bypassReports = state.hookOn

	if state.hookOn and state.enabled then
		hookReady()
	end

	noteEvent(state.hookOn and "анти-репорт включён" or "анти-репорт выключен")
	refreshStatus(true)
	return state.hookOn
end

local function setHud(on)
	S.bypassHud = on and true or false
	refreshStatus(true)
end

local function setServerBox(on)
	state.showServer = on and true or false
	S.bypassServerBox = state.showServer

	if not state.showServer then
		hideServerBox()
	end

	refreshStatus(true)
	return state.showServer
end

RunService.Heartbeat:Connect(function()
	pcall(sample)
	pcall(updateServerBox)
	pcall(refreshStatus)
end)

return {
	state = state,
	enabled = function()
		return state.enabled
	end,
	setEnabled = setEnabled,
	setAnchor = setAnchor,
	setThreshold = setThreshold,
	setReports = setReports,
	setHud = setHud,
	setServerBox = setServerBox,
	refresh = function()
		refreshStatus(true)
	end,
	bindStatus = function(label)
		statusLabel = label
		refreshStatus(true)
	end,
}
end)()

-- ===================== СКИН-ЧЕНДЖЕР =====================
--
-- Визуальная смена вида: берём HumanoidDescription любого игрока по нику/ID
-- и применяем на своего персонажа. Это клиентская операция, чужие игроки
-- видят твой обычный скин.

local SKINS = (function()

local statusLabel = nil
local saved = nil
local busy = false

local function setStatus(text, color)
	if statusLabel then
		statusLabel.Text = text
		statusLabel.TextColor3 = color or ACCENT
	end
end

local function getHumanoid()
	local char = player.Character
	return char and char:FindFirstChildOfClass("Humanoid") or nil
end

local function apply(userId)
	userId = tonumber(userId)

	if not userId or userId <= 0 then
		setStatus("скин: впиши ник или ID", DANGER)
		return false
	end

	if busy then
		return false
	end

	local hum = getHumanoid()

	if not hum then
		setStatus("скин: нет персонажа", DANGER)
		return false
	end

	busy = true
	setStatus("скин: загружаю…", ACCENT)

	task.spawn(function()
		local okDesc, desc = pcall(function()
			return Players:GetHumanoidDescriptionFromUserIdAsync(userId)
		end)

		if not okDesc or not desc then
			busy = false
			setStatus("скин: не нашёл такого игрока", DANGER)
			return
		end

		if saved == nil then
			local okSave, original = pcall(function()
				return hum:GetAppliedDescription()
			end)

			if okSave then
				saved = original
			end
		end

		local okApply, err = pcall(function()
			hum:ApplyDescription(desc)
		end)

		busy = false

		if okApply then
			setStatus("скин применён · ID " .. tostring(userId), ACCENT)
		else
			setStatus("скин: игра не дала применить", DANGER)
			warn("CastDLC skin error: " .. tostring(err))
		end
	end)

	return true
end

local function applyName(name)
	name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")

	if name == "" then
		setStatus("скин: впиши ник", DANGER)
		return false
	end

	local asId = tonumber(name)

	if asId then
		return apply(asId)
	end

	setStatus("скин: ищу ник…", ACCENT)

	task.spawn(function()
		local okId, userId = pcall(function()
			return Players:GetUserIdFromNameAsync(name)
		end)

		if not okId or not userId then
			setStatus("скин: ник не найден", DANGER)
			return
		end

		apply(userId)
	end)

	return true
end

-- Взять скин прямо у игрока из сервера (без ввода ника)
local function applyPlayer(p)
	if not p or not p.UserId then
		setStatus("скин: игрок не найден", DANGER)
		return false
	end

	S.skinName = p.Name
	setStatus("скин: беру у " .. tostring(p.DisplayName or p.Name) .. "…", ACCENT)
	return apply(p.UserId)
end

local function applyNearest()
	local char = player.Character
	local myRoot = char and char:FindFirstChild("HumanoidRootPart")
	local best = nil
	local bestD = math.huge

	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then
			local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")

			if root then
				local d = myRoot and (root.Position - myRoot.Position).Magnitude or 0

				if d < bestD then
					bestD = d
					best = p
				end
			end
		end
	end

	if not best then
		setStatus("скин: в игре нет других игроков", DANGER)
		return false
	end

	return applyPlayer(best)
end

local function applyAimed()
	local cam = Workspace.CurrentCamera

	if not cam then
		return false
	end

	local vp = cam.ViewportSize
	local best = nil
	local bestD = math.huge

	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and p.Character then
			local part = p.Character:FindFirstChild("Head")
				or p.Character:FindFirstChild("HumanoidRootPart")

			if part then
				local screen, onScreen = cam:WorldToViewportPoint(part.Position)

				if onScreen then
					local dx = screen.X - vp.X * 0.5
					local dy = screen.Y - vp.Y * 0.5
					local d = dx * dx + dy * dy

					if d < bestD then
						bestD = d
						best = p
					end
				end
			end
		end
	end

	-- 180 px от центра прицела — «тот, на кого смотришь»
	if best and bestD <= 180 * 180 then
		return applyPlayer(best)
	end

	setStatus("скин: наведись на игрока", DANGER)
	return false
end

local function reset()
	local hum = getHumanoid()

	if not hum or not saved then
		setStatus("скин: нечего сбрасывать", DIM)
		return false
	end

	local ok = pcall(function()
		hum:ApplyDescription(saved)
	end)

	if ok then
		saved = nil
		setStatus("скин: исходный вид возвращён", ACCENT)
	else
		setStatus("скин: сброс не удался", DANGER)
	end

	return ok
end

player.CharacterAdded:Connect(function()
	saved = nil
end)

return {
	apply = apply,
	applyName = applyName,
	applyPlayer = applyPlayer,
	applyNearest = applyNearest,
	applyAimed = applyAimed,
	reset = reset,
	bindStatus = function(label)
		statusLabel = label
	end,
}
end)()

-- ===================== АНИМАЦИИ =====================
--
-- Подменяем анимации ходьбы/бега. «Ложная анимация» ставит на walk/run
-- стойку idle — со стороны персонаж скользит в стойке, пока реально
-- двигается. Можно вписать свой ID ходьбы.

local ANIM = (function()

local state = {
	fake = false,
	-- что проигрывать вместо walk/run: "idle" / "walk" / "run"
	fakeMode = "idle",
	walkId = "",
}

local clean = nil
local statusLabel = nil

local function setStatus(text, color)
	if statusLabel then
		statusLabel.Text = text
		statusLabel.TextColor3 = color or ACCENT
	end
end

local function getChar()
	return player.Character
end

-- Стандартные анимации Roblox. Нужны как «маски»: настоящая ходьба
-- остаётся, а модель проигрывает другую анимацию.
local R15_ANIM = {
	idle = "rbxassetid://507766666",
	walk = "rbxassetid://507777826",
	run = "rbxassetid://507767714",
}

local R6_ANIM = {
	idle = "rbxassetid://180435571",
	walk = "rbxassetid://180426354",
	run = "rbxassetid://180426354",
}

local function animId(hum, mode)
	local list = (hum and hum.RigType == Enum.HumanoidRigType.R6) and R6_ANIM or R15_ANIM
	return list[mode] or list.idle
end

local function modeLabel(mode)
	if mode == "walk" then
		return "ходьба"
	elseif mode == "run" then
		return "бег"
	end

	return "стойка"
end

local function normalizeId(text)
	text = tostring(text or ""):gsub("%s+", "")

	if text == "" then
		return nil
	end

	if text:match("^%d+$") then
		return "rbxassetid://" .. text
	end

	if text:match("^rbxassetid://%d+$") then
		return text
	end

	return nil
end

local function setTrackId(container, id)
	if not container then
		return
	end

	local anim = container:FindFirstChildWhichIsA("Animation", true)

	if anim then
		anim.AnimationId = id
	end
end

local function rebuild()
	local char = getChar()

	if not char then
		setStatus("анимации: нет персонажа", DANGER)
		return false
	end

	local old = char:FindFirstChild("Animate")

	if not clean and old then
		clean = old:Clone()
	end

	if not clean then
		-- игра могла ещё не создать Animate — попробуем чуть позже
		task.delay(0.6, function()
			if player.Character == char and (state.fake or state.walkId ~= "") then
				rebuild()
			end
		end)

		setStatus("анимации: жду Animate…", DIM)
		return false
	end

	local clone = clean:Clone()
	clone.Name = "Animate"

	local hum = char:FindFirstChildOfClass("Humanoid")
	local custom = normalizeId(state.walkId)

	if state.fake then
		local shown = animId(hum, state.fakeMode)
		pcall(function()
			setTrackId(clone:FindFirstChild("walk", true), shown)
			setTrackId(clone:FindFirstChild("run", true), shown)
		end)
	elseif custom then
		pcall(function()
			setTrackId(clone:FindFirstChild("walk", true), custom)
			setTrackId(clone:FindFirstChild("run", true), custom)
		end)
	end

	if old then
		old:Destroy()
	end

	clone.Parent = char
	return true
end

local function setFake(on)
	state.fake = on and true or false

	if rebuild() then
		if state.fake then
			setStatus("анимации: чужие видят " .. modeLabel(state.fakeMode), ACCENT)
		else
			setStatus("анимации: обычные", DIM)
		end
	end
end

-- Выбрать, какую анимацию видят другие. Движение, позиция и хитбокс
-- при этом настоящие — меняется только то, что проигрывает модель.
local function setFakeMode(mode)
	if mode ~= "idle" and mode ~= "walk" and mode ~= "run" then
		return false
	end

	state.fakeMode = mode
	state.fake = true

	if rebuild() then
		setStatus("анимации: чужие видят " .. modeLabel(mode), ACCENT)
	end

	return true
end

local function applyWalk(text)
	state.walkId = tostring(text or "")

	if state.walkId ~= "" and not normalizeId(state.walkId) then
		setStatus("анимации: нужен ID вида 507777826", DANGER)
		return false
	end

	if rebuild() then
		if state.walkId == "" then
			setStatus("анимации: обычная ходьба", DIM)
		else
			setStatus("анимации: своя ходьба", ACCENT)
		end
	end

	return true
end

local function reset()
	state.fake = false
	state.fakeMode = "idle"
	state.walkId = ""

	if rebuild() then
		setStatus("анимации: сброшено", DIM)
	end
end

player.CharacterAdded:Connect(function(char)
	if not (state.fake or state.walkId ~= "") then
		return
	end

	task.wait(0.6)

	if player.Character == char and (state.fake or state.walkId ~= "") then
		rebuild()
	end
end)

return {
	state = state,
	setFake = setFake,
	setFakeMode = setFakeMode,
	applyWalk = applyWalk,
	reset = reset,
	rebuild = rebuild,
	bindStatus = function(label)
		statusLabel = label
	end,
}
end)()

-- ===================== DESYNC (СЕТЕВОЙ) =====================
--
-- Сервер продолжает получать настоящую позицию, а другие клиенты
-- перестают: для них ты стоишь на старом месте. Делается через скрытое
-- свойство NetworkIsSleeping у HumanoidRootPart — движковый трюк.
-- В части сборок/игр может быть уже закрыт.

local DESYNC = (function()

local state = {
	enabled = false,
	sleep = true,
	debounce = 0,
	offset = Vector3.new(555, 0, 5),
	ok = 0,
	fail = 0,
	method = nil,
	lastError = nil,
	lastStatus = 0,
}

local statusLabel = nil
local lastStep = 0

-- Экзекьюторы называют функцию по-разному; пробуем все доступные.
local hideMethods = {}

if type(sethiddenproperty) == "function" then
	table.insert(hideMethods, { name = "sethiddenproperty", fn = sethiddenproperty })
end
if type(set_hidden_property) == "function" then
	table.insert(hideMethods, { name = "set_hidden_property", fn = set_hidden_property })
end

local function pushHidden(root, value)
	for _, m in ipairs(hideMethods) do
		local ok, err = pcall(m.fn, root, "NetworkIsSleeping", value)

		if ok then
			state.method = m.name
			return true
		end

		state.lastError = tostring(err)
	end

	return false
end

local function setStatus(text, color)
	if statusLabel then
		statusLabel.Text = text
		statusLabel.TextColor3 = color or ACCENT
	end
end

local function getRoot()
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart") or nil
end

local function step()
	if not state.enabled or #hideMethods == 0 then
		return
	end

	local root = getRoot()
	if not root then
		return
	end

	local now = os.clock()
	if now - lastStep < 0.012 then
		return
	end
	lastStep = now

	local saved = root.CFrame

	-- порядок как в рабочем desync: сначала сдвиг, потом сон/пробуждение,
	-- затем возврат. Пока стоит «сон», другие клиенты сдвиг не получают.
	if not state.sleep then
		root.CFrame = saved + state.offset
	end

	local ok = pushHidden(root, state.sleep)
	root.CFrame = saved

	if ok then
		state.ok = state.ok + 1
	else
		state.fail = state.fail + 1
	end

	if now - state.lastStatus >= 0.8 then
		state.lastStatus = now

		if state.ok == 0 and state.fail > 0 then
			setStatus("десинк: метод не даёт NetworkIsSleeping — " .. tostring(state.lastError), DANGER)
		else
			setStatus("десинк: ВКЛ · " .. tostring(state.method or "?") .. " · шагов " .. tostring(state.ok), ACCENT)
		end
	end

	state.debounce = state.debounce + 1

	if state.debounce >= 3 then
		state.debounce = 0
		state.sleep = false
	else
		state.sleep = true
	end
end

local function setEnabled(on)
	on = on and true or false

	if on and #hideMethods == 0 then
		state.enabled = false
		setStatus("десинк: экзекьютор без sethiddenproperty", DANGER)
		return false
	end

	state.enabled = on
	state.sleep = true
	state.debounce = 0
	state.ok = 0
	state.fail = 0
	state.lastStatus = 0

	local root = getRoot()

	if not on then
		if root and #hideMethods > 0 then
			pushHidden(root, false)
		end

		setStatus("десинк: выключен", DIM)
	else
		-- разовая проверка: реально ли экзекьютор даёт менять это свойство
		if root then
			local okTrue = pushHidden(root, true)
			local okFalse = pushHidden(root, false)

			if not okTrue and not okFalse then
				state.enabled = false
				setStatus("десинк: экзекьютор не даёт NetworkIsSleeping", DANGER)
				return false
			end
		end

		setStatus("десинк: ВКЛ · проверь другим аккаунтом", ACCENT)
	end

	return state.enabled
end

pcall(function()
	RunService.RenderStepped:Connect(function()
		pcall(step)
	end)
end)

player.CharacterAdded:Connect(function()
	if state.enabled then
		state.sleep = true
		state.debounce = 0
	end
end)

return {
	state = state,
	enabled = function()
		return state.enabled
	end,
	setEnabled = setEnabled,
	bindStatus = function(label)
		statusLabel = label
	end,
}
end)()

-- ===================== НАПОЛНЕНИЕ =====================

addGroup("MOVEMENT", "➤", "MOVEMENT", "движение")
addGroup("AIM", "◎", "AIM", "аим")
addGroup("ESP", "◉", "ESP", "визуал")
addGroup("VISUALS", "✦", "VISUALS", "визуал")
addGroup("WORLD", "◈", "WORLD", "мир · байпасс")
addGroup("PLAYER", "☺", "PLAYER", "игрок")
addGroup("SETTINGS", "⚙", "SETTINGS", "настройки")
selectGroup("MOVEMENT")

addSection("ПОГОДА", "VISUALS")

addToggle("Дождь", function()
	return S.rain
end, function(v)
	S.rain = v
	updateWeather()
end)

addSlider("Сила дождя", 100, 2000, "", function()
	return S.rainRate
end, function(v)
	S.rainRate = v
	updateWeather()
end)

addToggle("Снег", function()
	return S.snow
end, function(v)
	S.snow = v
	updateWeather()
end)

addToggle("Молнии", function()
	return S.lightning
end, function(v)
	S.lightning = v
	resetLightning()
end)

addNote("Молнии вспыхивают на экране раз в несколько секунд. С дождём выглядит лучше, но работают и отдельно.")

addSection("ЭФФЕКТЫ", "VISUALS")

addToggle("Чамсы на себя", function()
	return S.chams
end, function(v)
	S.chams = v
	refreshChams()
end)

addToggle("Аура", function()
	return S.aura
end, function(v)
	S.aura = v
	refreshAura()
end)

addToggle("Искры под ногами", function()
	return S.sparks
end, function(v)
	S.sparks = v
	refreshSparks()
end)

addToggle("Свечение персонажа", function()
	return S.charGlow
end, function(v)
	S.charGlow = v
	refreshCharLight()
end)

addSlider("Радиус свечения", 4, 40, "", function()
	return S.charGlowRange or 14
end, function(v)
	S.charGlowRange = v
	setCharLightRange(v)
end)

addToggle("Кольцо под ногами", function()
	return S.ring
end, function(v)
	S.ring = v
	refreshRing()
end)

addNote("Кольцо — неоновая окружность под персонажем. Видно только тебе, физику не трогает.")

addSection("ЗИМА", "VISUALS")

addToggle("Зимний оверлей", function()
	return S.winter
end, function(v)
	WINTER.setEnabled(v)
end)

addToggle("Снежинки вокруг персонажа", function()
	return S.charSnow
end, function(v)
	ATMOS.setSnow(v)
end)

addToggle("Золотой след", function()
	return S.goldTrail
end, function(v)
	ATMOS.setGold(v)
end)

addPresetRow({
	{ text = "ЗИМА", onClick = function()
		S.snow = true
		S.winter = true
		S.bloom = true
		WINTER.setEnabled(true)
		updateWeather()
		setBloom(true)

		for _, f in ipairs(refreshers) do
			pcall(f)
		end
	end },
	{ text = "ВЫКЛ", onClick = function()
		S.snow = false
		S.winter = false
		S.bloom = false
		WINTER.setEnabled(false)
		updateWeather()
		setBloom(false)

		for _, f in ipairs(refreshers) do
			pcall(f)
		end
	end },
})

addNote("ЗИМА включает снег в мире, экранный снегопад с сиянием и Bloom.")

addSection("NOCLIP", "MOVEMENT")

addToggle("NoClip", function()
	return S.noclip
end, function(v)
	setNoclip(v)
end)

addToggle("T-поза в ноуклипе", function()
	return S.tposeEnabled
end, function(v)
	S.tposeEnabled = v

	if S.noclip then
		S.tpose = v
		S.freezeAnim = v
		pcall(setTPose, v)
	end

	pcall(applyFreezeAnim)
	pcall(updateTPoseStatus, player.Character)
end)

addSlider("Скорость полёта", 10, 300, "", function()
	return S.flySpeed
end, function(v)
	S.flySpeed = v
end)

addToggle("ПКМ: разморозить анимации и смотреть вперёд", function()
	return S.rmbUnfreeze
end, function(v)
	S.rmbUnfreeze = v

	if not v then
		setRmbUnfreeze(false)
	end
end)

tposeStatus = addStatus()
updateTPoseStatus()

addNote("Полёт сквозь стены. Тумблер «T-поза в ноуклипе» включает позу вместе с полётом; выключи его, если хочешь летать с обычной анимацией.")
addNote("ПКМ в ноуклипе — разморозка: пока держишь, анимации играют и персонаж смотрит вперёд. Отпустил — снова заморозка и T-поза, если тумблер включён.")
addNote("WASD — полёт, Space / Ctrl — вверх и вниз, Shift — быстрее, Alt — медленнее.")

addSection("INVISIBLE", "MOVEMENT")

addToggle("Invisible", function()
	return INVIS.enabled()
end, function(v)
	S.invisFar = true
	INVIS.setEnabled(v)

	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end)

addSlider("Высота тела", 50, 4000, "", function()
	return INVIS.state.height
end, function(v)
	INVIS.state.height = v
end)

addSlider("Скорость камеры", 0, 300, "", function()
	return INVIS.state.speed
end, function(v)
	INVIS.state.speed = v
end)

addSlider("Тело ниже камеры при выстреле", 2, 12, "", function()
	return INVIS.state.shootDrop
end, function(v)
	INVIS.state.shootDrop = v
end)

addToggle("Возврат на выстрел / действие", function()
	return INVIS.state.returnOnAction
end, function(v)
	INVIS.state.returnOnAction = v
end)

addSlider("Возврат, мс", 20, 400, "мс", function()
	return INVIS.state.returnMs
end, function(v)
	INVIS.state.returnMs = v
end)

addPresetRow({
	{ text = "ЗАСПАВНИТЬСЯ У КАМЕРЫ", onClick = function()
		INVIS.spawnHere()
	end },
	{ text = "СТОП", onClick = function()
		INVIS.setEnabled(false)
	end },
})

invisStatus = addStatus()
INVIS.bindStatus(invisStatus)

addNote("Invisible: тело уезжает далеко и висит там, а камера летает отдельно. WASD — полёт, Space / Ctrl — вверх и вниз, Shift — быстрее, мышь — обзор.")
addNote("На ЛКМ тело мгновенно телепортируется под камеру, стреляет и уезжает обратно. Если пули не попадают — подними «Возврат, мс» до 250–300 и «Тело ниже камеры» до 5–6: серверу нужно время увидеть новую позицию.")
addNote("«ЗАСПАВНИТЬСЯ У КАМЕРЫ» — выйти из фрикама и встать туда, куда смотришь. Другие игроки всё равно видят твою модель: полного инвиза клиентским скриптом нет.")

addSection("АНИМАЦИИ", "PLAYER")

addToggle("Ложная анимация (что видят другие)", function()
	return ANIM.state.fake
end, function(v)
	ANIM.setFake(v)
end)

addPresetRow({
	{ text = "ВИДНО: СТОЙКА", onClick = function()
		ANIM.setFakeMode("idle")
	end },
	{ text = "БЕГ", onClick = function()
		ANIM.setFakeMode("run")
	end },
	{ text = "ХОДЬБА", onClick = function()
		ANIM.setFakeMode("walk")
	end },
})

addTextBox("ID анимации ходьбы: 507777826 или rbxassetid://…", function()
	return S.animWalkId
end, function(value)
	S.animWalkId = value
end)

addPresetRow({
	{ text = "ПРИМЕНИТЬ АНИМАЦИЮ", onClick = function()
		ANIM.applyWalk(S.animWalkId)
	end },
	{ text = "СБРОСИТЬ АНИМАЦИИ", onClick = function()
		ANIM.reset()
	end },
})

local animStatus = addStatus()
ANIM.bindStatus(animStatus)

addNote("ЛОЖНАЯ АНИМАЦИЯ — это только вид: позиция и хитбокс настоящие для всех. Модель проигрывает выбранную анимацию, но двигается по-настоящему. Выбери «СТОЙКА», «БЕГ» или «ХОДЬБА» — что увидят другие.")
addNote("В играх, где анимациями управляет серверный скрипт, подмена может не сработать. Свой ID ходьбы можно вписать в поле ниже. Стандартная ходьба R15: 507777826, R6: 180426354.")

addSection("АИМ", "AIM")

addToggle("Аимбот (видимый)", function()
	return S.aim
end, function(v)
	AIM.setEnabled(v)

	-- включил аим — круг FOV показываем сразу
	if v and not S.drawFov then
		S.drawFov = true
		refreshFov()

		for _, f in ipairs(refreshers) do
			pcall(f)
		end
	end
end)

addToggle("Аим: крутить камеру напрямую", function()
	return S.aimForceCam
end, function(v)
	S.aimForceCam = v
	AIM.updateStatus()
end)

addSlider("Смуз", 2, 30, "", function()
	return S.aimSmooth
end, function(v)
	S.aimSmooth = v
	AIM.syncSettings()
end)

addSlider("Предикция", 0, 30, "%", function()
	return S.aimPredict
end, function(v)
	S.aimPredict = v
end)

addToggle("Работать без ЛКМ", function()
	return S.aimAlways
end, function(v)
	S.aimAlways = v
end)

addToggle("Триггер-бот", function()
	return S.aimTrigger
end, function(v)
	S.aimTrigger = v
end)

addToggle("Крутить персонажа", function()
	return S.aimTurnChar
end, function(v)
	S.aimTurnChar = v
end)

addNote("Приоритет цели:")
addPresetRow({
	{ text = "ПО УГЛУ", onClick = function()
		S.aimPriority = "angle"
		AIM.syncSettings()
	end },
	{ text = "ПО ДИСТАНЦИИ", onClick = function()
		S.aimPriority = "distance"
		AIM.syncSettings()
	end },
	{ text = "ПО HP", onClick = function()
		S.aimPriority = "hp"
		AIM.syncSettings()
	end },
})

addSlider("FOV аима", 10, 180, "°", function()
	return S.aimFov
end, function(v)
	S.aimFov = v
	AIM.syncSettings()
	updateFov()
end)

addSlider("Дистанция аима", 50, 1000, "", function()
	return S.aimDistance
end, function(v)
	S.aimDistance = v
	AIM.syncSettings()
end)

addToggle("Не бить сквозь стены", function()
	return S.aimWallCheck
end, function(v)
	S.aimWallCheck = v
	AIM.syncSettings()
end)

addToggle("Рисовать круг FOV", function()
	return S.drawFov
end, function(v)
	S.drawFov = v
	refreshFov()
end)

addToggle("Подсветка цели", function()
	return S.aimHighlight
end, function(v)
	S.aimHighlight = v

	if not v then
		AIM.refreshHighlight(nil)
	end
end)

addToggle("Target HUD", function()
	return S.targetHud
end, function(v)
	S.targetHud = v
end)

AIM.bindStatus(addStatus())
AIM.updateStatus()

addToggle("Целиться в NPC и модели", function()
	return S.aimNpc
end, function(v)
	S.aimNpc = v
	AIM.syncSettings()
end)

addNote("Наводка видимая: скрипт двигает настоящую мышь (mousemoverel), камера доворачивается сама. Если mousemoverel нет или игра его игнорирует — аим сам перейдёт на поворот камеры.")
addNote("Держи ЛКМ, чтобы аим работал. «Работать без ЛКМ» — то же самое, но постоянно.")
addNote("Триггер-бот жмёт ЛКМ сам, когда прицел уже на цели. Предикция — упреждение по скорости цели, для бегущих и летящих.")

addSection("ЧАСТИ ТЕЛА", "AIM")

addNote("Можно включить несколько частей — аим будет искать ближайшую к прицелу из них. Если у модели нет этих имён, берутся любые видимые части модели. Если выключить всё, останется голова.")

addToggle("Голова", function()
	return S.aimParts.Head
end, function(v)
	S.aimParts.Head = v
	AIM.syncSettings()
end)

addToggle("Верх торса", function()
	return S.aimParts.UpperTorso
end, function(v)
	S.aimParts.UpperTorso = v
	AIM.syncSettings()
end)

addToggle("Торс", function()
	return S.aimParts.Torso
end, function(v)
	S.aimParts.Torso = v
	AIM.syncSettings()
end)

addToggle("Низ торса", function()
	return S.aimParts.LowerTorso
end, function(v)
	S.aimParts.LowerTorso = v
	AIM.syncSettings()
end)

addToggle("Корень", function()
	return S.aimParts.HumanoidRootPart
end, function(v)
	S.aimParts.HumanoidRootPart = v
	AIM.syncSettings()
end)

addToggle("Руки (плечи)", function()
	return S.aimParts.Arms
end, function(v)
	S.aimParts.Arms = v
	AIM.syncSettings()
end)

addToggle("Кисти", function()
	return S.aimParts.Hands
end, function(v)
	S.aimParts.Hands = v
	AIM.syncSettings()
end)

addToggle("Ноги", function()
	return S.aimParts.Legs
end, function(v)
	S.aimParts.Legs = v
	AIM.syncSettings()
end)

addToggle("Стопы", function()
	return S.aimParts.Feet
end, function(v)
	S.aimParts.Feet = v
	AIM.syncSettings()
end)

addSection("СПЕКТЕЙТ", "PLAYER")

addNote("Список игроков с дистанцией. «СПЕК» — камера следит за игроком, «СПЕК» ещё раз (или «Остановить») — назад к себе. «ТП» — телепорт к нему. Список обновляется сам.")

addButton("Остановить спектейт", function()
	SPECTATE.stop()
	SPECTATE.refresh()
end)

SPECTATE.attach(addList())

addSection("ФРИКАМ", "MOVEMENT")

addToggle("Фрикам", function()
	return freecam.active
end, function(v)
	setFreecam(v)
end)

addSlider("Скорость полёта", 10, 400, "", function()
	return S.freecamSpeed
end, function(v)
	S.freecamSpeed = v
end)

addNote("ЛКМ во фрикаме — телепорт в точку камеры. ПКМ — обзор. Shift — быстрее, Alt — медленнее. После телепорта камера остаётся на месте, фрикам не выключается.")

addSection("ГРАФИКА", "VISUALS")

addToggle("Атмосфера", function()
	return S.atmos
end, function(v)
	setAtmosphere(v)
end)

addToggle("Полная яркость", function()
	return S.fullbright
end, function(v)
	setFullbright(v)
end)

addToggle("Bloom", function()
	return S.bloom
end, function(v)
	setBloom(v)
end)

addSlider("Сила Bloom", 0, 2, "", function()
	return S.bloomIntensity
end, function(v)
	S.bloomIntensity = v
	if bloom then
		bloom.Intensity = v
	end
end)

addSlider("Размытие", 0, 20, "", function()
	return S.blur
end, function(v)
	setBlur(v)
end)

addSlider("FOV", 50, 120, "", function()
	return S.fov
end, function(v)
	setFov(v)
end)

addDivider()

addSlider("Время суток", 0, 24, " ч", function()
	return S.clockTime
end, function(v)
	S.clockTime = v
	Lighting.ClockTime = v
end)

addPresetRow({
	{ text = "День", onClick = function() applySkyPreset("day") end },
	{ text = "Закат", onClick = function() applySkyPreset("sunset") end },
	{ text = "Ночь", onClick = function() applySkyPreset("night") end },
	{ text = "Неон", onClick = function() applySkyPreset("neon") end },
})

addDivider()

addToggle("Виньетка", function()
	return S.vignette
end, function(v)
	S.vignette = v
	refreshVignette()
end)

addSlider("Сила виньетки", 0, 100, "%", function()
	return S.vignetteStrength * 100
end, function(v)
	S.vignetteStrength = v / 100
	applyVignetteStrength()
end)

addSection("ЦВЕТ", "VISUALS")

addToggle("Цветокоррекция", function()
	return S.grade
end, function(v)
	S.grade = v
	refreshGrade()
end)

addPresetRow({
	{ text = "Кино", onClick = function() applyGradePreset("cinema") end },
	{ text = "Неон", onClick = function() applyGradePreset("neon") end },
	{ text = "Ночь", onClick = function() applyGradePreset("night") end },
	{ text = "Матрица", onClick = function() applyGradePreset("matrix") end },
})

addSlider("Насыщенность", -100, 100, "%", function()
	return S.gradeSat * 100
end, function(v)
	S.gradeSat = v / 100
	refreshGrade()
end)

addSlider("Контраст", -50, 50, "%", function()
	return S.gradeContrast * 100
end, function(v)
	S.gradeContrast = v / 100
	refreshGrade()
end)

addSlider("Яркость", -30, 30, "%", function()
	return S.gradeBri * 100
end, function(v)
	S.gradeBri = v / 100
	refreshGrade()
end)

addPresetRow({
	{ text = "Сброс цвета", onClick = function() applyGradePreset("default") end },
})

addSection("ESP", "ESP")

addToggle("ESP игроков", function()
	return S.esp
end, function(v)
	setEsp(v)
end)

addToggle("2D-коробка", function()
	return S.espBox
end, function(v)
	S.espBox = v
end)

addToggle("3D-коробка (линии)", function()
	return S.espBox3d
end, function(v)
	S.espBox3d = v
end)

addToggle("Круг на голове", function()
	return S.espHeadCircle
end, function(v)
	S.espHeadCircle = v
end)

addToggle("Скелетон", function()
	return S.espSkeleton
end, function(v)
	S.espSkeleton = v
end)

addToggle("Не рисовать своих по команде", function()
	return S.espTeam
end, function(v)
	S.espTeam = v
end)

addToggle("Ники и дистанция", function()
	return S.espTags
end, function(v)
	S.espTags = v
end)

addToggle("HP-бар", function()
	return S.espHealth
end, function(v)
	S.espHealth = v
end)

addSlider("Дистанция ESP", 50, 3000, "", function()
	return S.espRange
end, function(v)
	S.espRange = v
end)

addNote("3D-коробка линиями по реальным габаритам персонажа, 2D-коробка вокруг модели, скелетон по костям, вертикальный HP-бар слева от цели.")
addNote("Ник рисуется над головой, дистанция — под коробкой, круг — на голове. Всё видно сквозь стены.")
addNote("Цвета фиксированные, как в исходном ESP: коробка и круг голубые, скелетон и текст белые.")
addNote("Объекты Drawing создаются один раз на персонажа и переиспользуются, поэтому ESP не нагружает кадр.")
addNote("Дистанция по умолчанию 3000 — дальше цели просто не рисуются. Свои по команде скрываются галкой выше.")

addSection("ИНФО", "WORLD")

addToggle("Живой градиент", function()
	return S.uiGlow
end, function(v)
	S.uiGlow = v
end)

addSection("ДАХУД", "PLAYER")

addToggle("Патроны", function()
	return S.ammo
end, function(v)
	S.ammo = v
	updateHoodHud()
end)

addToggle("Прицел", function()
	return S.crosshair
end, function(v)
	S.crosshair = v
	updateHoodHud()
end)

addToggle("HP / броня", function()
	return S.health
end, function(v)
	S.health = v
	updateHoodHud()
end)

addToggle("Название оружия", function()
	return S.weaponName
end, function(v)
	S.weaponName = v
	updateHoodHud()
end)

addToggle("Индикатор перезарядки", function()
	return S.reload
end, function(v)
	S.reload = v
	updateHoodHud()
end)

addNote("Патроны берутся из Tool: атрибуты Ammo / Mag / Clip или NumberValue с похожим именем. Если у оружия другой формат — патроны просто не покажутся.")

addSection("БИНДЫ", "SETTINGS")

BINDS.handlers.menu = function()
	toggleMenu()
end

BINDS.handlers.noclip = function()
	setNoclip(not S.noclip)
end

BINDS.handlers.bypass = function()
	BYPASS.setEnabled(not BYPASS.enabled())

	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end

BINDS.handlers.aim = function()
	AIM.setEnabled(not S.aim)
	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end

BINDS.handlers.esp = function()
	setEsp(not S.esp)
	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end

BINDS.handlers.freecam = function()
	setFreecam(not freecam.active)
	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end

BINDS.handlers.clickwarp = function()
	CLICKWARP.setEnabled(not S.clickWarp)

	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end

BINDS.handlers.invis = function()
	S.invisFar = true
	INVIS.setEnabled(not INVIS.enabled())

	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end

BINDS.handlers.spawnhere = function()
	INVIS.spawnHere()

	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end

BINDS.handlers.fakeanim = function()
	ANIM.setFake(not ANIM.state.fake)

	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end

BINDS.handlers.animwalk = function()
	ANIM.applyWalk(S.animWalkId)
end

BINDS.handlers.animreset = function()
	ANIM.reset()
end

addBindRow("Меню", "menu")
addBindRow("NoClip", "noclip")
addBindRow("Байпасс (анти-телепорт)", "bypass")
addBindRow("Аимбот", "aim")
addBindRow("ESP", "esp")
addBindRow("Фрикам", "freecam")
addBindRow("Клик-варп: вкл/выкл", "clickwarp")
addBindRow("Invisible", "invis")
addBindRow("Invisible: заспавниться у камеры", "spawnhere")
addBindRow("Ложная анимация (вид)", "fakeanim")
addBindRow("Анимация ходьбы: применить", "animwalk")
addBindRow("Анимации: сбросить", "animreset")

addPresetRow({
	{ text = "Сбросить бинды", onClick = function()
		S.binds = { menu = Enum.KeyCode.Insert }
		S.capturing = nil
		BINDS.refresh()
	end },
})

addSection("ЭКРАН", "VISUALS")

addToggle("Снег на экране", function()
	return S.screenSnow
end, function(v)
	S.screenSnow = v
	refreshSnow()
end)

addToggle("Скан-линии", function()
	return S.scanlines
end, function(v)
	S.scanlines = v
	refreshScanlines()
end)

addNote("Экранные эффекты: только GUI, в мире ничего не трогают.")

addSection("ДВИЖЕНИЕ", "MOVEMENT")

addToggle("Скорость — включить", function()
	return S.walkEnabled
end, function(v)
	S.walkEnabled = v
end)

addSlider("Скорость ходьбы", 16, 220, "", function()
	return S.walkSpeed or 16
end, function(v)
	S.walkSpeed = v
end)

addToggle("Прыжок — включить", function()
	return S.jumpEnabled
end, function(v)
	S.jumpEnabled = v
end)

addSlider("Сила прыжка", 50, 320, "", function()
	return S.jumpPower or 50
end, function(v)
	S.jumpPower = v
end)

addToggle("Анти-АФК", function()
	return S.antiAfk
end, function(v)
	S.antiAfk = v
end)

addNote("Скорость и прыжок — как функции: пока тумблер выключен, скрипт их вообще не трогает, и в игре остаются родные значения. Включил — работает слайдер, выключил — вернулось как было. В ноуклипе и фрикаме скорость всё равно 0.")
addNote("Анти-АФК шлёт клик по Idle-таймауту.")

addSection("БАЙПАСС · АНТИ-ТЕЛЕПОРТ", "WORLD")

addToggle("Байпасс (анти-телепорт)", function()
	return BYPASS.enabled()
end, function(v)
	BYPASS.setEnabled(v)

	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end)

addToggle("Держать позицию (анти-телепорт)", function()
	return S.bypassAnchor
end, function(v)
	BYPASS.setAnchor(v)

	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end)

addSlider("Порог, студ (0 = авто)", 0, 300, "", function()
	return S.bypassThreshold or 0
end, function(v)
	BYPASS.setThreshold(v)
end)

addToggle("Блокировать репорты (старый __namecall)", function()
	return S.bypassReports
end, function(v)
	BYPASS.setReports(v)

	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end)

addToggle("HUD байпасса справа сверху", function()
	return S.bypassHud
end, function(v)
	BYPASS.setHud(v)

	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end)

addToggle("Хитбокс серверной позиции", function()
	return S.bypassServerBox
end, function(v)
	BYPASS.setServerBox(v)

	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end)

local bypassStatus = addStatus()
BYPASS.bindStatus(bypassStatus)

addNote("По умолчанию включён старый рабочий байпасс: хук __namecall глушит исходящие античит-репорты и локальный Player:Kick. Анти-телепорт («Держать позицию») выключен, чтобы не откатывать полёт и не ломать ноуклип.")
addNote("«Держать позицию» — тумблер отката анти-телепорта. Включи, если игра сама телепортит; выключено — байпасс только глушит репорты и ничего не двигает.")
addNote("«Порог, студ» — максимальный скачок за кадр, который считается нормальным. 0 — авто по скорости (ходьба, падение, лаг). Поставь вручную, если авто ловит лишнее или пропускает телепорт.")
addNote("В ноуклипе, Invisible и фрикаме байпасс специально не вмешивается: иначе откат перебивает полёт, сервер не получает новую позицию, и залёт становится визуальным. Полёт должен уходить на сервер как есть.")
addNote("«Хитбокс серверной позиции» рисует красную коробку на последней спокойной точке — там, где тебя видел сервер до полёта сквозь стены.")
addNote("«Блокировать репорты (старый __namecall)» — тот самый удачный байпасс, теперь включён по умолчанию: хук __namecall глушит вызовы на ремоуты с anticheat / detect / report / ban / kick и локальный Player:Kick, считает, сколько репортов не ушло. Хитбокс серверной позиции остался ниже.")
addNote("HUD справа сверху показывает: включён ли байпасс, сколько репортов и киков заблокировано, сколько телепортов отменено и последнее событие.")
addNote("Серверные кики и телепорты это не отменяет — из клиента нельзя. Если игра часто телепортит по сюжету, выключи байпасс.")

addSection("СЕРВЕР", "WORLD")

local function teleportService()
	return game:GetService("TeleportService")
end

-- Авто-перезапуск после перезайти/сервер-хопа.
-- queue_on_teleport принимает исходник скрипта. Если executor отдаёт
-- getscriptsource — берём его, иначе собираем loadstring по ссылке из
-- настроек. Без ссылки авто-запуск невозможен, об этом честно пишем.
local function autoReloadCode()
	local src = nil

	if type(getscriptsource) == "function" then
		local ok, res = pcall(getscriptsource)

		if ok and type(res) == "string" and #res > 100 then
			src = res
		end
	end

	if not src then
		local url = tostring(S.selfUrl or "")

		if url ~= "" then
			src = "loadstring(game:HttpGet(" .. string.format("%q", url) .. "))()"
		end
	end

	return src
end

local function queueRejoin()
	if S.autoReload == false then
		return false, "авто-запуск выключен"
	end

	local code = autoReloadCode()

	if not code then
		return false, "нет ссылки на скрипт"
	end

	local candidates = {
		queue_on_teleport,
		queueonteleport,
		syn and syn.queue_on_teleport,
		fluxus and fluxus.queue_on_teleport,
	}

	for _, fn in ipairs(candidates) do
		if type(fn) == "function" then
			local ok = pcall(fn, code)

			if ok then
				return true, "авто-запуск готов"
			end
		end
	end

	return false, "executor не умеет queue_on_teleport"
end

local reloadStatus = addStatus()

local function doRejoin(kind)
	local ok, why = queueRejoin()

	if reloadStatus then
		reloadStatus.Text = ok and "перезаход: скрипт запустится сам" or ("перезаход: " .. why)
		reloadStatus.TextColor3 = ok and ACCENT_SOFT or DANGER
	end

	local okTp, err = pcall(function()
		if kind == "same" then
			teleportService():TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
		else
			teleportService():Teleport(game.PlaceId, player)
		end
	end)

	if not okTp then
		warn("CastDLC: телепорт не вышел — " .. tostring(err))
	end
end

addPresetRow({
	{ text = "ПЕРЕЗАЙТИ", onClick = function()
		doRejoin("same")
	end },
	{ text = "НОВЫЙ СЕРВЕР", onClick = function()
		doRejoin("new")
	end },
})

addPresetRow({
	{ text = "КОПИРОВАТЬ JOB ID", onClick = function()
		if type(setclipboard) == "function" then
			pcall(setclipboard, tostring(game.JobId))
		elseif type(toclipboard) == "function" then
			pcall(toclipboard, tostring(game.JobId))
		end
	end },
	{ text = "БЫСТРЫЙ РЕСПАВН", onClick = function()
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")

		if hum and hum.Health > 0 then
			hum.Health = 0
		end
	end },
})

addToggle("Авто-запуск после перезайти", function()
	return S.autoReload
end, function(v)
	S.autoReload = v
end)

addTextBox("Ссылка на raw-скрипт: https://.../CastDLC.lua", function()
	return S.selfUrl or ""
end, function(v)
	S.selfUrl = v
end)

addNote("«Перезайти» возвращает в этот же сервер, «Новый сервер» кидает в случайный по этой же игре. Job ID пригодится, чтобы позвать друзей или вернуться позже. Быстрый респавн просто обнуляет здоровье — дальше решает игра.")
addNote("После перезайти скрипт запускается сам, если executor умеет queue_on_teleport и знает исходник: из getscriptsource или из ссылки выше. Вставь прямую ссылку на .lua (raw), и меню вернётся автоматически.")

addSection("КЛИК-ВАРП", "WORLD")

addToggle("Клик-варп (ПКМ — телепорт)", function()
	return S.clickWarp
end, function(v)
	CLICKWARP.setEnabled(v)

	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end)

addNote("Цвет прицела:")
addPresetRow({
	{ text = "ЛЁД", onClick = function() CLICKWARP.setColor(Color3.fromRGB(150, 216, 255)) end },
	{ text = "ЗОЛОТО", onClick = function() CLICKWARP.setColor(Color3.fromRGB(255, 206, 126)) end },
	{ text = "НЕОН", onClick = function() CLICKWARP.setColor(Color3.fromRGB(255, 96, 210)) end },
	{ text = "ЛАЙМ", onClick = function() CLICKWARP.setColor(Color3.fromRGB(150, 255, 120)) end },
	{ text = "БЕЛЫЙ", onClick = function() CLICKWARP.setColor(Color3.fromRGB(240, 246, 255)) end },
	{ text = "КРАСНЫЙ", onClick = function() CLICKWARP.setColor(Color3.fromRGB(255, 92, 92)) end },
})

addNote("Бинд клик-варпа включает/выключает режим: нажал — появилась только 3D-рамка в мире, на ПКМ — телепорт в точку под прицелом. Ещё раз нажал бинд — режим выключился. Тумблер здесь делает то же самое. Работает пешком, в ноуклипе и во фрикаме.")

addSection("ПРОФИЛЬ", "SETTINGS")

addPresetRow({
	{ text = "STANDARD", onClick = function() setMode("standard") end },
	{ text = "DAHOOD", onClick = function() setMode("dahood") end },
})

addButton("СБРОСИТЬ ВСЁ", function()
	S.rain = false
	S.snow = false
	S.lightning = false
	S.chams = false
	S.tpose = false
	S.tposeEnabled = true
	S.tposeForceGhost = false
	S.rmbUnfreeze = true
	S.rmbUnfreezeActive = false
	S.atmos = false
	S.fullbright = false
	S.bloom = false
	S.blur = 0
	S.aura = false
	S.sparks = false
	S.charGlow = false
	S.esp = false
	S.ring = false
	S.scanlines = false
	S.screenSnow = false
	S.drawFov = true
	S.antiAfk = false
	S.walkSpeed = 16
	S.jumpPower = 50
	S.walkEnabled = false
	S.jumpEnabled = false
	S.espTags = true
	S.espBox = true
	S.espSkeleton = true
	S.espHealth = true
	S.espBox3d = true
	S.espHeadCircle = true
	S.espTeam = false
	S.aim = false
	S.aimFov = 120
	S.aimDistance = 600
	S.aimSmooth = 14
	S.aimPredict = 0
	S.aimPriority = "angle"
	S.aimAlways = false
	S.aimTrigger = false
	S.aimTurnChar = false
	S.aimNpc = true
	S.aimForceCam = false
	S.bypass = false
	S.bypassAnchor = false
	S.bypassThreshold = 0
	S.bypassReports = true
	S.bypassHud = true
	S.bypassServerBox = false
	S.selfWarpAt = 0
	S.autoReload = true
	S.invisFar = true
	S.winter = false
	S.clickWarp = false
	S.warpColor = Color3.fromRGB(150, 216, 255)
	S.emoteId = ""
	S.targetHud = true
	S.charSnow = false
	S.goldTrail = false
	S.flyPos = nil
	S.aimParts = {
		Head = true,
		UpperTorso = true,
		Torso = true,
		LowerTorso = true,
		HumanoidRootPart = true,
	}
	S.vignette = false
	S.grade = false
	S.freezeAnim = false
	S.faceCam = false
	S.flySpeed = 60
	S.capturing = nil
	S.armAngle = 88
	S.bloomIntensity = 0.6
	S.fov = baseFov or 70
	S.clockTime = initialClockTime
	S.gradeSat = 0
	S.gradeContrast = 0
	S.gradeBri = 0
	S.gradeTint = Color3.fromRGB(255, 255, 255)
	Lighting.ClockTime = initialClockTime

	S.ammo = false
	S.crosshair = false
	S.health = false
	S.weaponName = false
	S.reload = false
	updateHoodHud()

	updateWeather()
	refreshChams()
	refreshAura()
	setNoclip(false)
	AIM.setEnabled(false)
	INVIS.setEnabled(false)
	BYPASS.setEnabled(false)
	AIM.syncSettings()
	WINTER.setEnabled(false)
	ATMOS.setSnow(false)
	ATMOS.setGold(false)
	EMOTE.stop()
	setFreecam(false)
	setAtmosphere(false)
	setFullbright(false)
	setBloom(false)
	setBlur(0)
	setFov(S.fov)
	applyFreezeAnim()
	refreshSparks()
	refreshCharLight()
	refreshVignette()
	refreshGrade()
	refreshRing()
	refreshSnow()
	refreshScanlines()
	refreshFov()
	setEsp(false)
	CLICKWARP.refresh()
	SPECTATE.stop()

	for _, f in ipairs(refreshers) do
		pcall(f)
	end
end)

-- стартовая группа: MOVEMENT, первый подраздел
selectGroup("MOVEMENT")


-- хвост: HUD, кадровый цикл, ввод, старт, загрузка — в своей функции,
-- чтобы не упираться в лимит 200 локальных на функцию.
local function tailBlock()

-- ===================== HUD =====================

local hudGui = Instance.new("ScreenGui")
hudGui.Name = "GTCVisualsHud"
hudGui.ResetOnSpawn = false
hudGui.IgnoreGuiInset = true
hudGui.DisplayOrder = 99
hudGui.Parent = guiParent

boot("меню и HUD созданы")

local fps = 60
local hudTimer = 0
local hoodTimer = 0
local animTimer = 0
local glow = 0
local frameErrorShown = false

-- ===================== DYNAMIC ISLAND =====================
--
-- Пилюля сверху: в свёрнутом виде — имя и FPS, при наведении раскрывается
-- в карточку с состоянием аима, ноуклипа и ESP. Клик закрепляет.

local island = Instance.new("Frame")
island.Name = "CastIsland"
island.AnchorPoint = Vector2.new(0.5, 0)
island.Position = UDim2.new(0.5, 0, 0, 8)
island.Size = UDim2.fromOffset(132, 30)
island.BackgroundColor3 = Color3.fromRGB(12, 15, 24)
island.BackgroundTransparency = 0.1
island.BorderSizePixel = 0
island.ClipsDescendants = true
island.Active = true
island.Parent = hudGui

local islandCorner = Instance.new("UICorner")
islandCorner.CornerRadius = UDim.new(0, 15)
islandCorner.Parent = island

local islandStroke = Instance.new("UIStroke")
islandStroke.Color = ACCENT
islandStroke.Transparency = 0.55
islandStroke.Thickness = 1
islandStroke.Parent = island

local islandDot = Instance.new("Frame")
islandDot.AnchorPoint = Vector2.new(0, 0.5)
islandDot.Position = UDim2.new(0, 12, 0, 15)
islandDot.Size = UDim2.fromOffset(6, 6)
islandDot.BackgroundColor3 = DIM
islandDot.BorderSizePixel = 0
islandDot.Parent = island

local islandDotCorner = Instance.new("UICorner")
islandDotCorner.CornerRadius = UDim.new(1, 0)
islandDotCorner.Parent = islandDot

local islandTitle = Instance.new("TextLabel")
islandTitle.Size = UDim2.new(1, -26, 0, 30)
islandTitle.Position = UDim2.fromOffset(20, 0)
islandTitle.BackgroundTransparency = 1
islandTitle.Font = Enum.Font.GothamBold
islandTitle.TextSize = 11
islandTitle.TextColor3 = ACCENT_SOFT
islandTitle.TextXAlignment = Enum.TextXAlignment.Center
islandTitle.Text = "CastDLC"
islandTitle.Parent = island

local islandBody = Instance.new("TextLabel")
islandBody.Size = UDim2.new(1, -24, 0, 76)
islandBody.Position = UDim2.fromOffset(12, 32)
islandBody.BackgroundTransparency = 1
islandBody.Font = Enum.Font.Code
islandBody.TextSize = 10
islandBody.TextColor3 = TEXT
islandBody.TextXAlignment = Enum.TextXAlignment.Left
islandBody.TextYAlignment = Enum.TextYAlignment.Top
islandBody.Text = ""
islandBody.Visible = false
islandBody.Parent = island

local islandOpen = false
local islandPinned = false

local function setIslandOpen(open)
	islandOpen = open
	islandBody.Visible = open
	islandTitle.Visible = not open
	islandStroke.Transparency = open and 0.25 or 0.55

	TweenService:Create(
		island,
		TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{ Size = UDim2.fromOffset(open and 292 or 132, open and 118 or 30) }
	):Play()
end

island.MouseEnter:Connect(function()
	setIslandOpen(true)
end)

island.MouseLeave:Connect(function()
	if not islandPinned then
		setIslandOpen(false)
	end
end)

island.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		islandPinned = not islandPinned
		setIslandOpen(islandPinned)
	end
end)

-- ===================== TARGET HUD =====================
--
-- Карточка цели аима: ник, полоса HP и дистанция. Живёт внизу по центру,
-- появляется только когда аим включён и цель есть.

local targetHud = Instance.new("Frame")
targetHud.AnchorPoint = Vector2.new(0.5, 1)
targetHud.Position = UDim2.new(0.5, 0, 1, -128)
targetHud.Size = UDim2.fromOffset(262, 62)
targetHud.BackgroundColor3 = Color3.fromRGB(10, 13, 21)
targetHud.BackgroundTransparency = 0.12
targetHud.BorderSizePixel = 0
targetHud.Visible = false
targetHud.Parent = hudGui

local thCorner = Instance.new("UICorner")
thCorner.CornerRadius = UDim.new(0, 10)
thCorner.Parent = targetHud

local thStroke = Instance.new("UIStroke")
thStroke.Color = ACCENT2
thStroke.Transparency = 0.45
thStroke.Thickness = 1
thStroke.Parent = targetHud

local thName = Instance.new("TextLabel")
thName.Position = UDim2.fromOffset(12, 7)
thName.Size = UDim2.new(1, -84, 0, 18)
thName.BackgroundTransparency = 1
thName.Font = Enum.Font.GothamBold
thName.TextSize = 13
thName.TextColor3 = ACCENT_SOFT
thName.TextXAlignment = Enum.TextXAlignment.Left
thName.TextTruncate = Enum.TextTruncate.AtEnd
thName.Text = ""
thName.Parent = targetHud

local thDist = Instance.new("TextLabel")
thDist.AnchorPoint = Vector2.new(1, 0)
thDist.Position = UDim2.new(1, -12, 0, 7)
thDist.Size = UDim2.fromOffset(74, 18)
thDist.BackgroundTransparency = 1
thDist.Font = Enum.Font.Code
thDist.TextSize = 11
thDist.TextColor3 = DIM
thDist.TextXAlignment = Enum.TextXAlignment.Right
thDist.Text = ""
thDist.Parent = targetHud

local thBarBack = Instance.new("Frame")
thBarBack.Position = UDim2.fromOffset(12, 34)
thBarBack.Size = UDim2.new(1, -24, 0, 7)
thBarBack.BackgroundColor3 = Color3.fromRGB(38, 46, 62)
thBarBack.BorderSizePixel = 0
thBarBack.Parent = targetHud

local thBarCorner = Instance.new("UICorner")
thBarCorner.CornerRadius = UDim.new(1, 0)
thBarCorner.Parent = thBarBack

local thBar = Instance.new("Frame")
thBar.Size = UDim2.new(1, 0, 1, 0)
thBar.BackgroundColor3 = ACCENT2
thBar.BorderSizePixel = 0
thBar.Parent = thBarBack

local thBarFill = Instance.new("UICorner")
thBarFill.CornerRadius = UDim.new(1, 0)
thBarFill.Parent = thBar

local thHp = Instance.new("TextLabel")
thHp.Position = UDim2.fromOffset(12, 44)
thHp.Size = UDim2.new(1, -24, 0, 14)
thHp.BackgroundTransparency = 1
thHp.Font = Enum.Font.Code
thHp.TextSize = 10
thHp.TextColor3 = TEXT
thHp.TextXAlignment = Enum.TextXAlignment.Left
thHp.Text = ""
thHp.Parent = targetHud

local GOOD = Color3.fromRGB(126, 255, 176)
local BAD = Color3.fromRGB(255, 96, 118)

local function updateTargetHud()
	local char = (S.targetHud and S.aim) and AIM.aim.targetChar or nil
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if not (hum and hum.Health > 0) then
		targetHud.Visible = false
		return
	end

	local maxHp = math.max(hum.MaxHealth, 1)
	local pct = math.clamp(hum.Health / maxHp, 0, 1)

	local cam = Workspace.CurrentCamera
	local root = char:FindFirstChild("HumanoidRootPart") or hum.RootPart
	local dist = 0

	if cam and root then
		dist = math.floor((cam.CFrame.Position - root.Position).Magnitude)
	end

	targetHud.Visible = true
	thName.Text = char.Name
	thBar.Size = UDim2.new(pct, 0, 1, 0)
	thBar.BackgroundColor3 = BAD:Lerp(GOOD, pct)
	thDist.Text = tostring(dist) .. " м"
	thHp.Text = "HP " .. tostring(math.ceil(hum.Health)) .. " / " .. tostring(math.ceil(maxHp))
end

local function updateIsland()
	local ping = 0

	pcall(function()
		ping = math.floor(player:GetNetworkPing() * 1000)
	end)

	local tChar = AIM.aim.targetChar
	local aimOn = S.aim
	local aimMode = S.aim and "ВКЛ" or "выкл"
	local aimName = aimOn and (tChar and tChar.Name or "нет цели") or "выкл"

	islandDot.BackgroundColor3 = aimOn and ACCENT2 or DIM
	islandTitle.Text = "CastDLC"

	islandBody.Text = "АИМ      " .. aimMode .. "   " .. aimName
		.. "\nНОУКЛИП  " .. (S.noclip and "ВКЛ" or "выкл")
		.. "\nESP      " .. (S.esp and "ВКЛ" or "выкл")
		.. "\nPING " .. tostring(ping) .. " мс"
end

RunService.RenderStepped:Connect(function(dt)
	-- Каждый кадр под pcall: если что-то сломается, игра не умрёт
	-- и лог не будет спамиться.
	local okFrame, frameErr = pcall(function()
		updateWeather()
		updateFreecam(dt)
		updateFaceCam()
		updateEsp(dt)
		updateLightning(dt)
		updateNoclip()
		updateRing()
		updateSnow(dt)
		updateFov()
		updateMovement(dt)
		AIM.updateTick(dt)
		WINTER.update(dt)
		ATMOS.update(dt)
		AURA.update(dt)
		updateClickWarp(dt)
		SPECTATE.tick(dt)

		-- анимации держим остановленными: игра может запустить трек заново
		if S.freezeAnim then
			animTimer = animTimer + dt
			if animTimer >= 0.2 then
				animTimer = 0
				applyFreezeAnim()
			end
		end

		-- живой градиент в шапке меню
		if S.uiGlow then
			glow = (glow + dt * 45) % 360
			if topGradient then
				topGradient.Rotation = glow
			end
			if strokeGradient then
				strokeGradient.Rotation = (glow * 0.5) % 360
			end
		end

		hoodTimer = hoodTimer + dt
		if hoodTimer >= 0.1 then
			hoodTimer = 0
			updateHoodHud()
		end

		if dt > 0 then
			fps = fps + ((1 / dt) - fps) * 0.05
		end

		hudTimer = hudTimer + dt
		if hudTimer >= 0.25 then
			hudTimer = 0
			updateIsland()
			updateTargetHud()
		end
	end)

	if not okFrame and not frameErrorShown then
		frameErrorShown = true
		warn("[GTC VISUALS] ошибка в кадре: " .. tostring(frameErr))
	end
end)

-- T-поза применяется в самом конце кадра — после скриптов игры и анимаций,
-- чтобы её никто не перебивал. Всё через C0, значит только локально.
pcall(function()
	RunService:BindToRenderStep("GTC_TPose", 2001, function(dt)
		-- в самом конце кадра, после скриптов игры и анимаций:
		-- сначала двигаем персонажа, потом пересобираем позу по новым CFrame
		pcall(updateFly, dt)
		pcall(updateFaceCam)
		pcall(updateTPose)
	end)
end)

-- ===================== ВВОД =====================
--
-- Один универсальный обработчик: сначала захват клавиши для вкладки БИНДЫ,
-- потом обычные действия по назначенным клавишам.

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	-- захват новой клавиши
	if S.capturing then
		local id = S.capturing

		if input.KeyCode == Enum.KeyCode.Escape then
			S.capturing = nil
		elseif input.KeyCode ~= Enum.KeyCode.Unknown then
			S.binds[id] = input.KeyCode
			S.capturing = nil
		end

		BINDS.refresh()
		return
	end

	if gameProcessed then
		return
	end

	for id, key in pairs(S.binds) do
		if key and key == input.KeyCode then
			local fn = BINDS.handlers[id]
			if fn then
				pcall(fn)
			end
		end
	end
end)

-- ===================== СТАРТ =====================
-- Всё стартовое — только если эффект реально включён.
-- При SAFE_START = true здесь не выполняется НИЧЕГО опасного.

if S.atmos then
	setAtmosphere(true)
end
if S.bloom then
	setBloom(true)
end
if S.chams then
	refreshChams()
end
if S.aura then
	refreshAura()
end
if S.freezeAnim then
	applyFreezeAnim()
end
if S.noclip then
	setNoclip(true)
end
refreshSparks()
refreshCharLight()
refreshVignette()
refreshGrade()
refreshRing()
refreshSnow()
refreshScanlines()
refreshFov()
updateWeather()
updateHoodHud()

-- ===================== ЭКРАН ЗАГРУЗКИ =====================

local loadGui = Instance.new("ScreenGui")
loadGui.Name = "GTCLoading"
loadGui.ResetOnSpawn = false
loadGui.IgnoreGuiInset = true
loadGui.DisplayOrder = 1000
loadGui.Parent = guiParent

local backdrop = Instance.new("Frame")
backdrop.Size = UDim2.new(1, 0, 1, 0)
backdrop.BackgroundColor3 = Color3.fromRGB(6, 6, 11)
backdrop.BorderSizePixel = 0
backdrop.Parent = loadGui

local glowA = Instance.new("Frame")
glowA.Size = UDim2.fromOffset(520, 520)
glowA.AnchorPoint = Vector2.new(0.5, 0.5)
glowA.Position = UDim2.new(0.5, -180, 0.5, -120)
glowA.BackgroundColor3 = ACCENT
glowA.BackgroundTransparency = 0.86
glowA.BorderSizePixel = 0
glowA.Parent = backdrop

local glowACorner = Instance.new("UICorner")
glowACorner.CornerRadius = UDim.new(1, 0)
glowACorner.Parent = glowA

local glowB = Instance.new("Frame")
glowB.Size = UDim2.fromOffset(380, 380)
glowB.AnchorPoint = Vector2.new(0.5, 0.5)
glowB.Position = UDim2.new(0.5, 200, 0.5, 60)
glowB.BackgroundColor3 = ACCENT2
glowB.BackgroundTransparency = 0.88
glowB.BorderSizePixel = 0
glowB.Parent = backdrop

local glowBCorner = Instance.new("UICorner")
glowBCorner.CornerRadius = UDim.new(1, 0)
glowBCorner.Parent = glowB

local center = Instance.new("Frame")
center.AnchorPoint = Vector2.new(0.5, 0.5)
center.Position = UDim2.new(0.5, 0, 0.5, 0)
center.Size = UDim2.fromOffset(420, 260)
center.BackgroundTransparency = 1
center.Parent = backdrop

local loadLogo = Instance.new("Frame")
loadLogo.AnchorPoint = Vector2.new(0.5, 0)
loadLogo.Position = UDim2.new(0.5, 0, 0, 10)
loadLogo.Size = UDim2.fromOffset(64, 64)
loadLogo.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
loadLogo.BorderSizePixel = 0
loadLogo.Parent = center

local loadLogoCorner = Instance.new("UICorner")
loadLogoCorner.CornerRadius = UDim.new(0, 16)
loadLogoCorner.Parent = loadLogo

local loadLogoGradient = Instance.new("UIGradient")
loadLogoGradient.Color = ColorSequence.new(ACCENT, ACCENT2)
loadLogoGradient.Rotation = 45
loadLogoGradient.Parent = loadLogo

local loadLogoText = Instance.new("TextLabel")
loadLogoText.Size = UDim2.new(1, 0, 1, 0)
loadLogoText.BackgroundTransparency = 1
loadLogoText.Font = Enum.Font.GothamBlack
loadLogoText.TextSize = 34
loadLogoText.TextColor3 = Color3.fromRGB(10, 9, 16)
loadLogoText.Text = "C"
loadLogoText.Parent = loadLogo

local loadTitle = Instance.new("TextLabel")
loadTitle.AnchorPoint = Vector2.new(0.5, 0)
loadTitle.Position = UDim2.new(0.5, 0, 0, 88)
loadTitle.Size = UDim2.fromOffset(420, 28)
loadTitle.BackgroundTransparency = 1
loadTitle.Font = Enum.Font.GothamBlack
loadTitle.TextSize = 22
loadTitle.TextColor3 = TEXT
loadTitle.Text = "CastDLC"
loadTitle.Parent = center

local loadSub = Instance.new("TextLabel")
loadSub.AnchorPoint = Vector2.new(0.5, 0)
loadSub.Position = UDim2.new(0.5, 0, 0, 118)
loadSub.Size = UDim2.fromOffset(420, 16)
loadSub.BackgroundTransparency = 1
loadSub.Font = Enum.Font.GothamMedium
loadSub.TextSize = 11
loadSub.TextColor3 = DIM
loadSub.Text = "visuals · aim · flight · загрузка"
loadSub.Parent = center

local barTrack = Instance.new("Frame")
barTrack.AnchorPoint = Vector2.new(0.5, 0)
barTrack.Position = UDim2.new(0.5, 0, 0, 154)
barTrack.Size = UDim2.fromOffset(320, 4)
barTrack.BackgroundColor3 = Color3.fromRGB(38, 38, 56)
barTrack.BorderSizePixel = 0
barTrack.Parent = center

local barTrackCorner = Instance.new("UICorner")
barTrackCorner.CornerRadius = UDim.new(1, 0)
barTrackCorner.Parent = barTrack

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
barFill.BorderSizePixel = 0
barFill.Parent = barTrack

local barFillCorner = Instance.new("UICorner")
barFillCorner.CornerRadius = UDim.new(1, 0)
barFillCorner.Parent = barFill

local barGradient = Instance.new("UIGradient")
barGradient.Color = ColorSequence.new(ACCENT, ACCENT2)
barGradient.Parent = barFill

local loadPercent = Instance.new("TextLabel")
loadPercent.AnchorPoint = Vector2.new(0.5, 0)
loadPercent.Position = UDim2.new(0.5, 0, 0, 168)
loadPercent.Size = UDim2.fromOffset(320, 16)
loadPercent.BackgroundTransparency = 1
loadPercent.Font = Enum.Font.Code
loadPercent.TextSize = 11
loadPercent.TextColor3 = ACCENT_SOFT
loadPercent.Text = "0%"
loadPercent.Parent = center

local loadTip = Instance.new("TextLabel")
loadTip.AnchorPoint = Vector2.new(0.5, 0)
loadTip.Position = UDim2.new(0.5, 0, 0, 204)
loadTip.Size = UDim2.fromOffset(400, 18)
loadTip.BackgroundTransparency = 1
loadTip.Font = Enum.Font.GothamMedium
loadTip.TextSize = 11
loadTip.TextColor3 = DIM
loadTip.Text = "Insert — меню"
loadTip.Parent = center

TweenService:Create(barFill, TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
	Size = UDim2.new(1, 0, 1, 0),
}):Play()

task.spawn(function()
	for i = 0, 100, 2 do
		if not loadPercent.Parent then
			return
		end
		loadPercent.Text = tostring(i) .. "%"
		task.wait(0.024)
	end
end)

task.spawn(function()
	local tips = {
		"Insert — открыть / закрыть меню",
		"NoClip = полёт + T-поза вместе, ПКМ — разморозка",
		"Меню таскается за шапку",
		"Invisible — MOVEMENT → INVISIBLE",
		"Группы: MOVEMENT · AIM · ESP · VISUALS · WORLD · PLAYER · SETTINGS",
	}
	local index = 1

	while loadTip.Parent do
		task.wait(0.85)
		index = index % #tips + 1

		TweenService:Create(loadTip, TweenInfo.new(0.15), { TextTransparency = 1 }):Play()
		task.wait(0.16)
		loadTip.Text = tips[index]
		TweenService:Create(loadTip, TweenInfo.new(0.15), { TextTransparency = 0 }):Play()
	end
end)

task.delay(1.5, function()
	local fade = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	TweenService:Create(backdrop, fade, { BackgroundTransparency = 1 }):Play()
	TweenService:Create(center, fade, { BackgroundTransparency = 1 }):Play()
	TweenService:Create(glowA, fade, { BackgroundTransparency = 1 }):Play()
	TweenService:Create(glowB, fade, { BackgroundTransparency = 1 }):Play()

	for _, obj in ipairs(center:GetDescendants()) do
		if obj:IsA("TextLabel") then
			TweenService:Create(obj, fade, { TextTransparency = 1 }):Play()
		elseif obj:IsA("Frame") then
			TweenService:Create(obj, fade, { BackgroundTransparency = 1 }):Play()
		end
	end

	task.delay(0.6, function()
		loadGui:Destroy()
	end)
end)

-- ===================== ПРЕДУПРЕЖДЕНИЕ О ПОДДЕЛКАХ =====================
-- Показывается поверх игры после экрана загрузки: размытый фон и карточка
-- по центру в стиле меню. Закрыть можно только после отсчёта.

task.delay(2.0, function()
	if not guiParent then
		return
	end

	local warnBlur = nil

	local warnGui = Instance.new("ScreenGui")
	warnGui.Name = "GTCWarning"
	warnGui.ResetOnSpawn = false
	warnGui.IgnoreGuiInset = true
	warnGui.DisplayOrder = 3000
	warnGui.Parent = guiParent

	local backdrop = Instance.new("Frame")
	backdrop.Size = UDim2.new(1, 0, 1, 0)
	backdrop.BackgroundColor3 = Color3.fromRGB(4, 4, 8)
	backdrop.BackgroundTransparency = 1
	backdrop.BorderSizePixel = 0
	backdrop.Parent = warnGui
	TweenService:Create(backdrop, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.18 }):Play()

	local card = Instance.new("Frame")
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.new(0.5, 0, 0.5, 0)
	card.Size = UDim2.fromOffset(760, 560)
	card.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	card.BackgroundTransparency = 1
	card.BorderSizePixel = 0
	card.ClipsDescendants = true
	card.Parent = backdrop

	local cardCorner = Instance.new("UICorner")
	cardCorner.CornerRadius = UDim.new(0, 18)
	cardCorner.Parent = card

	local cardStroke = Instance.new("UIStroke")
	cardStroke.Color = ACCENT2
	cardStroke.Thickness = 2
	cardStroke.Transparency = 0.2
	cardStroke.Parent = card

	local header = Instance.new("Frame")
	header.Position = UDim2.fromOffset(0, 0)
	header.Size = UDim2.new(1, 0, 0, 106)
	header.BackgroundColor3 = ACCENT2
	header.BorderSizePixel = 0
	header.Parent = card

	local headerCorner = Instance.new("UICorner")
	headerCorner.CornerRadius = UDim.new(0, 18)
	headerCorner.Parent = header

	local warnBadge = Instance.new("Frame")
	warnBadge.Position = UDim2.fromOffset(26, 27)
	warnBadge.Size = UDim2.fromOffset(52, 52)
	warnBadge.BackgroundColor3 = Color3.fromRGB(232, 70, 94)
	warnBadge.BorderSizePixel = 0
	warnBadge.Parent = header

	local badgeCorner = Instance.new("UICorner")
	badgeCorner.CornerRadius = UDim.new(1, 0)
	badgeCorner.Parent = warnBadge

	local badgeStroke = Instance.new("UIStroke")
	badgeStroke.Color = Color3.fromRGB(255, 255, 255)
	badgeStroke.Thickness = 2
	badgeStroke.Transparency = 0.15
	badgeStroke.Parent = warnBadge

	local badgeText = Instance.new("TextLabel")
	badgeText.Size = UDim2.new(1, 0, 1, 0)
	badgeText.BackgroundTransparency = 1
	badgeText.Font = Enum.Font.GothamBlack
	badgeText.TextSize = 32
	badgeText.TextColor3 = Color3.fromRGB(255, 255, 255)
	badgeText.Text = "!"
	badgeText.Parent = warnBadge

	local title = Instance.new("TextLabel")
	title.Position = UDim2.fromOffset(100, 26)
	title.Size = UDim2.new(1, -128, 0, 34)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 25
	title.TextColor3 = Color3.fromRGB(14, 12, 20)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextYAlignment = Enum.TextYAlignment.Center
	title.Text = "Предупреждение от разработчика CastDLC"
	title.Parent = header

	local subtitle = Instance.new("TextLabel")
	subtitle.Position = UDim2.fromOffset(101, 62)
	subtitle.Size = UDim2.new(1, -128, 0, 24)
	subtitle.BackgroundTransparency = 1
	subtitle.Font = Enum.Font.GothamMedium
	subtitle.TextSize = 15
	subtitle.TextColor3 = Color3.fromRGB(58, 46, 24)
	subtitle.TextXAlignment = Enum.TextXAlignment.Left
	subtitle.TextYAlignment = Enum.TextYAlignment.Center
	subtitle.Text = "Проверьте источник файла перед запуском"
	subtitle.Parent = header

	local body = Instance.new("TextLabel")
	body.Position = UDim2.fromOffset(32, 128)
	body.Size = UDim2.new(1, -64, 0, 260)
	body.BackgroundTransparency = 1
	body.Font = Enum.Font.Gotham
	body.TextSize = 17
	body.LineHeight = 1.18
	body.TextColor3 = TEXT
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.TextWrapped = true
	body.RichText = true
	body.Text = table.concat({
		"Привет, пользователь. Вы запустили официальную версию чита CastDLC.",
		"",
		"Поскольку проект молодой и распространяется бесплатно, уже появились люди, которые могут выдавать его за свой или подсовывать «модифицированные» сборки с вирусами и стилерами.",
		"",
		"Если вы скачали этот скрипт с подозрительного сайта, из Telegram-канала или вам его скинули в Discord — не запускайте его, пока не проверите. Оригинал всегда лежит только здесь:",
		"",
		"Официальный CastDLC полностью бесплатный.",
		"<font color=\"#FF6A8A\">Если вы купили этот чит — вы еблан.</font>",
	}, "\n")
	body.Parent = card

	local siteUrl = "https://castdlc.github.io/CastDLCScript/"

	local linkBtn = Instance.new("TextButton")
	linkBtn.Position = UDim2.fromOffset(32, 404)
	linkBtn.Size = UDim2.new(1, -64, 0, 44)
	linkBtn.BackgroundColor3 = Color3.fromRGB(40, 35, 25)
	linkBtn.BorderSizePixel = 0
	linkBtn.AutoButtonColor = true
	linkBtn.Font = Enum.Font.GothamBold
	linkBtn.TextSize = 16
	linkBtn.TextColor3 = ACCENT2
	linkBtn.Text = "Открыть официальный сайт"
	linkBtn.Parent = card

	local linkCorner = Instance.new("UICorner")
	linkCorner.CornerRadius = UDim.new(0, 9)
	linkCorner.Parent = linkBtn

	local linkStroke = Instance.new("UIStroke")
	linkStroke.Color = ACCENT2
	linkStroke.Thickness = 1
	linkStroke.Transparency = 0.35
	linkStroke.Parent = linkBtn

	linkBtn.MouseButton1Click:Connect(function()
		local opened = pcall(function()
			game:GetService("GuiService"):OpenBrowserWindow(siteUrl)
		end)
		if not opened and setclipboard then
			pcall(setclipboard, siteUrl)
		end
		linkBtn.Text = "Ссылка открыта / скопирована"
		task.delay(1.8, function()
			if linkBtn.Parent then
				linkBtn.Text = "Открыть официальный сайт"
			end
		end)
	end)

	local skip = Instance.new("TextButton")
	skip.Position = UDim2.fromOffset(32, 466)
	skip.Size = UDim2.new(1, -64, 0, 58)
	skip.BackgroundColor3 = Color3.fromRGB(28, 28, 39)
	skip.BorderSizePixel = 0
	skip.AutoButtonColor = false
	skip.Font = Enum.Font.GothamBold
	skip.TextSize = 17
	skip.TextColor3 = DIM
	skip.Text = "Продолжить через 5 с"
	skip.Parent = card

	local skipCorner = Instance.new("UICorner")
	skipCorner.CornerRadius = UDim.new(0, 10)
	skipCorner.Parent = skip

	local skipStroke = Instance.new("UIStroke")
	skipStroke.Color = ACCENT2
	skipStroke.Thickness = 1
	skipStroke.Transparency = 0.65
	skipStroke.Parent = skip

	TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.02 }):Play()

	local canSkip = false
	local closing = false

	local function closeWarning()
		if not canSkip or closing then
			return
		end
		closing = true

		local fade = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(backdrop, fade, { BackgroundTransparency = 1 }):Play()

		for _, obj in ipairs(card:GetDescendants()) do
			if obj:IsA("TextLabel") or obj:IsA("TextButton") then
				TweenService:Create(obj, fade, { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
			elseif obj:IsA("Frame") then
				TweenService:Create(obj, fade, { BackgroundTransparency = 1 }):Play()
			elseif obj:IsA("UIStroke") then
				TweenService:Create(obj, fade, { Transparency = 1 }):Play()
			end
		end
		TweenService:Create(card, fade, { BackgroundTransparency = 1 }):Play()

		if warnBlur and warnBlur.Parent then
			TweenService:Create(warnBlur, fade, { Size = 0 }):Play()
		end

		task.delay(0.35, function()
			if warnBlur and warnBlur.Parent then
				warnBlur:Destroy()
			end
			if warnGui and warnGui.Parent then
				warnGui:Destroy()
			end
		end)
	end

	skip.MouseButton1Click:Connect(closeWarning)

	task.spawn(function()
		for i = 5, 1, -1 do
			if not warnGui.Parent then
				return
			end
			skip.Text = "Продолжить через " .. tostring(i) .. " с"
			task.wait(1)
		end

		if not warnGui.Parent then
			return
		end

		canSkip = true
		skip.Text = "Продолжить"
		skip.TextColor3 = Color3.fromRGB(10, 9, 16)
		skip.BackgroundColor3 = ACCENT2
		skip.AutoButtonColor = true

		task.delay(0.05, function()
			if canSkip and not closing then
				TweenService:Create(skip, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					BackgroundColor3 = Color3.fromRGB(255, 220, 150),
				}):Play()
			end
		end)
	end)
end)

boot("всё готово")

end

tailBlock()

-- ===================== КОНЕЦ ЗАЩИЩЁННОГО БЛОКА =====================

end, function(e)
	local text = tostring(e)
	pcall(function()
		local trace = debug and debug.traceback and debug.traceback()
		if trace then
			text = text .. "\n\n" .. tostring(trace)
		end
	end)
	return text
end)

if not okMain then
	warn("[GTC VISUALS] ошибка: " .. tostring(mainErr))
	showErrorScreen(mainErr)
end
