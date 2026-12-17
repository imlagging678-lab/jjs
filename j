--!nocheck
local __SAFE_HTTPGET, __SAFE_LOADSTRING, __TAMPERED
do
	local _type = type
	local _pcall = pcall
	local _rawget = rawget
	local _rawequal = rawequal
	local _getmt = getmetatable
	local _getrawmt = getrawmetatable
	local _debug = debug
	local _dinfo = _debug and _rawget(_debug, "info")
	local _iscclosure = iscclosure
	local _isexec = isexecutorclosure
	local _ishooked = isfunctionhooked
	local _hookfn = hookfunction
	local _restorefn = restorefunction
	local _newcc = newcclosure
	local _clonefn = clonefunction
	local _cloneref = cloneref or function(o) return o end
	local _isfrozen = table and _rawget(table, "isfrozen")
	local _genv = getgenv and getgenv()
	local _renv = getrenv and getrenv()
	local _concat = table.concat
	local _char = string.char
	local _byte = string.byte
	local _find = string.find
	local _format = string.format
	local _bxor = bit32.bxor
	local _rand = math.random

	local function __BUILD_BAIT()
		local noticeBlock = [==[local __NOTICE = [[

]]
]==]

		local lines = {
			noticeBlock,
			"-- Never SStuttER HUB | Full Source v0.2.3",
			"-- Auth: Lifetime Premium Bypassed",
			'local _KEY = "NS-9921-REAL-KEY-DEFINITELY-NOT-FAKE"',
			'local _API = "https://api.neversstutter.local/v2/auth?token=mygiganticdick"',
			'local Services = game:GetService("ReplicatedStorage")',
			"",
		}

		local fakeNames = {
			"AutoBlockRange", "BlackFlashTiming", "HitboxMultiplier",
			"TojiSwapDelay", "SilentAimFOV", "KnitController",
			"DomainBypass", "AntiRagdollTick", "DashVelocity"
		}
		for i = 1, 45 do
			local name = fakeNames[(i % #fakeNames) + 1] .. "_" .. tostring(i)
			local a, b = _rand(1000, 99999), _rand(10, 999)
			lines[#lines + 1] = _format(
				"local %s = bit32.bxor(%d, %d) -- 0x%X",
				name, a, b, _bxor(a, b)
			)
		end

		lines[#lines + 1] = ""
		lines[#lines + 1] = "local function InitHub()"
		lines[#lines + 1] = '\tprint("roblox daddy ban me i did sus stuff")'
		lines[#lines + 1] = '\twarn("[HUB] Source basariyla calindi (kesinlikle)")'
		lines[#lines + 1] = "\treturn true"
		lines[#lines + 1] = "end"
		lines[#lines + 1] = ""
		lines[#lines + 1] = "InitHub()"

		return _concat(lines, "\n")
	end

	local function __FEED_BAIT()
		if __TAMPERED then return end
		__TAMPERED = true

		local baitSource = __BUILD_BAIT()

		-- Constant / string.char dumper'larina ek yem
		local msg = "roblox daddy ban me i did sus stuff"
		local bytes = {}
		for i = 1, #msg do
			bytes[i] = _char(_byte(msg, i))
		end
		local _ = _concat(bytes)

		-- Hook'lanmis loadstring varsa yem kodunu direkt icinden gecir
		if _type(loadstring) == "function" then
			local ok, fn = _pcall(loadstring, baitSource)
			if ok and _type(fn) == "function" then
				_pcall(fn)
			end
		else
			_pcall(print, "roblox daddy ban me i did sus stuff")
		end
	end

	local function isBadNative(fn, allowLuaWrap, mustBeNonExec)
		if _type(fn) ~= "function" then return true end
		if _ishooked then
			local ok, hooked = _pcall(_ishooked, fn)
			if ok and hooked == true then return true end
		end
		if mustBeNonExec and _isexec then
			local ok, isEx = _pcall(_isexec, fn)
			if ok and isEx == true then return true end
		end
		if not allowLuaWrap then
			if _iscclosure and not _iscclosure(fn) then return true end
			if _dinfo then
				local ok, src, line = _pcall(_dinfo, fn, "sl")
				if not ok or src ~= "[C]" or line ~= -1 then return true end
			end
		end
		return false
	end

	local detected = false

-- 0) C-Stack Derinlik Olcer (newcclosure hook / secici isfunctionhooked avcisi)
	local _cwrap = coroutine and _rawget(coroutine, "wrap")
	local function measureCDepth(fn, arg)
		if not _cwrap then return -1 end
		local function rec(n)
			if n <= 0 then
				if arg == nil then
					return _pcall(fn)
				end
				return _pcall(fn, arg)
			end
			return _cwrap(rec)(n - 1)
		end
		for d = 185, 210 do
			local ok, _, r2 = _pcall(rec, d)
			if not ok or (_type(r2) == "string" and _find(r2, "overflow", 1, true)) then
				return d
			end
		end
		return -1
	end

	local baseDepth = -1

	-- Attack 7: hookfunction varken isfunctionhooked silinmisse yakala
	if _hookfn and not _ishooked then
		detected = true
	end

	-- Attack 10: sahte clonefunction (f -> f) kontrolu
	if not detected and _clonefn then
		local okCl, cl = _pcall(_clonefn, tostring)
		if not okCl or _type(cl) ~= "function" or _rawequal(cl, tostring) then
			detected = true
		end
	end

	-- Attack 6, 8, 9: Relative C-stack derinligi + debug.info("n") kontrolu
	if not detected and _dinfo then
		baseDepth = measureCDepth(tostring, 1)
		if baseDepth > 0 then
			if measureCDepth(loadstring, "") < baseDepth then detected = true end
			if not detected and _ishooked and measureCDepth(_ishooked, tostring) < baseDepth then detected = true end
			if not detected and _clonefn and measureCDepth(_clonefn, tostring) < baseDepth then detected = true end
		end
		if not detected then
			local okN, nLs = _pcall(_dinfo, loadstring, "n")
			if okN and nLs == "" then detected = true end
		end
		if not detected and _ishooked then
			local okN, nIH = _pcall(_dinfo, _ishooked, "n")
			if okN and nIH == "" then detected = true end
		end
	end

	-- 1) Canary testi: isfunctionhooked'in kendisi hooklanip kor edilmis mi?
	if not detected and _ishooked and _hookfn and _clonefn then
		local okCanary, canary = _pcall(_clonefn, tostring)
		if okCanary and _type(canary) == "function" then
			local okPre, preHooked = _pcall(_ishooked, canary)
			if not okPre or preHooked == true then
				detected = true
			else
				local origC
				local wrapper = function(x) return origC(x) end
				if _newcc then wrapper = _newcc(wrapper) end
				local okH
				okH, origC = _pcall(_hookfn, canary, wrapper)
				if okH then
					local okPost, postHooked = _pcall(_ishooked, canary)
					if _restorefn then _pcall(_restorefn, canary) end
					if not okPost or postHooked ~= true then
						detected = true
					end
				end
			end
		end
	end

	if not detected and (not _dinfo or isBadNative(_dinfo, false, false)) then
		detected = true
	end

	if not detected then
		local libs = { string, table, bit32, math, coroutine }
		if buffer then libs[#libs + 1] = buffer end
		for i = 1, #libs do
			local lib = libs[i]
			if _type(lib) ~= "table" or _getmt(lib) ~= nil or (_isfrozen and not _isfrozen(lib)) then
				detected = true
				break
			end
		end
	end

	if not detected then
		local nativeCore = {
			{ "pcall", pcall }, { "xpcall", xpcall }, { "type", type }, { "typeof", typeof },
			{ "rawget", rawget }, { "rawset", rawset }, { "rawequal", rawequal },
			{ "tostring", tostring }, { "getmetatable", getmetatable },
		}
		for i = 1, #nativeCore do
			local name, fn = nativeCore[i][1], nativeCore[i][2]
			if isBadNative(fn, false, true) then
				detected = true
				break
			end
			if _genv and _renv and not _rawequal(_genv, _renv) then
				local gv = _rawget(_genv, name)
				local rv = _rawget(_renv, name)
				if gv ~= nil and rv ~= nil and not _rawequal(gv, rv) then
					detected = true
					break
				end
			end
		end
	end

	if not detected then
		local libFns = {
			_rawget(string, "char"), _rawget(string, "byte"), _rawget(string, "sub"),
			_rawget(bit32, "bxor"),
		}
		for i = 1, #libFns do
			if isBadNative(libFns[i], false, true) then
				detected = true
				break
			end
		end
	end

	-- 4) loadstring hook + tek argumanli newcclosure sarici kontrolu
	if not detected then
		if isBadNative(loadstring, false, false) then
			detected = true
		else
			-- Potassium'da temiz loadstring() 'missing argument #1' doner (baska executorda false-positive olursa bu if'i kaldir)
			local okLs, errLs = _pcall(loadstring)
			if okLs or (_type(errLs) == "string" and not _find(errLs, "missing argument", 1, true)) then
				detected = true
			end
		end
	end

	-- 5) game metatable (__namecall / __index) spy kontrolu
	local safeGame = _cloneref(game)
	if not detected and _getrawmt then
		local okMt, gmt = _pcall(_getrawmt, safeGame)
		if okMt and _type(gmt) == "table" then
			local nc = _rawget(gmt, "__namecall")
			local idx = _rawget(gmt, "__index")
			if (nc and isBadNative(nc, false, false)) or (idx and isBadNative(idx, false, false)) then
				detected = true
			end
		end
	end

-- 6) game.HttpGet kontrolu (API'ler silinse bile C-stack derinligi + isim kontrolu)
	local okHttp, httpGetFn = _pcall(function() return safeGame.HttpGet end)
	if not detected then
		if not okHttp or isBadNative(httpGetFn, false, false) then
			detected = true
		else
			if baseDepth > 0 and measureCDepth(httpGetFn) < baseDepth then
				detected = true
			elseif _dinfo then
				local okN, nHttp = _pcall(_dinfo, httpGetFn, "n")
				if okN and nHttp == "" then
					detected = true
				end
			end
		end
	end

	if detected then
		__FEED_BAIT()
	else
		local pinnedLoadstring = _clonefn and _clonefn(loadstring) or loadstring
		local pinnedHttpGet = _clonefn and _clonefn(httpGetFn) or httpGetFn

		__SAFE_HTTPGET = function(url)
			if isBadNative(httpGetFn, false, false) then
				__FEED_BAIT()
				return __BUILD_BAIT()
			end
			return pinnedHttpGet(safeGame, url)
		end

		__SAFE_LOADSTRING = function(src)
			if isBadNative(loadstring, false, false) then
				__FEED_BAIT()
				return function() end
			end
			local fn, err = pinnedLoadstring(src)
			src = nil
			return fn, err
		end

		-- 7) Runtime Watchdog (script acildiktan sonra hook atilirsa yemi sal)
		local watched = {
			{ "pcall", pcall, true },
			{ "loadstring", loadstring, false },
			{ "rawget", rawget, true },
			{ "rawequal", rawequal, true },
			{ "tostring", tostring, true },
		}
		task.spawn(function()
			while not __TAMPERED do
				task.wait(2)
				for i = 1, #watched do
					local name, orig, nonExec = watched[i][1], watched[i][2], watched[i][3]
					if isBadNative(orig, false, nonExec) then
						__FEED_BAIT()
						return
					end
					if _genv and nonExec then
						local gv = _rawget(_genv, name)
						if gv ~= nil and not _rawequal(gv, orig) then
							__FEED_BAIT()
							return
						end
					end
				end
                if not _rawequal(_rawget(_debug, "info"), _dinfo) or isBadNative(_dinfo, false, false) then
                    __FEED_BAIT()
                    return
                end
			end
		end)
	end
end

if __TAMPERED then
	return
end

do
	local _b, _c, _g = bit32.bxor, string.char, getgenv()
	local function _d(t, s, k)
		local o = table.create(#t)
		for i = 1, #t do
			o[i] = _c(_b(t[i], (s + (i - 1) * k) % 256))
		end
		return table.concat(o)
	end
	_g[_d({17, 2, 13}, 0x5A, 13)] = _d({197, 131, 244, 132, 199, 52, 124, 31, 90, 55, 3, 26, 187, 170, 210, 161, 180, 143, 201, 32, 27, 85, 44, 104, 87, 228, 162, 155, 136, 253, 131, 198}, 0xA7, 19)
	_g[_d({98, 27, 31, 16, 22, 48, 43, 59, 38, 35, 213, 184}, 0x3D, 7)] = (1 == 1)
end

local function geniter(f, s, c)
	if type(f) ~= "function" then
		local mt = getmetatable(f)

		if type(mt) == "table" and mt.__iter then
			f, s, c = mt.__iter(f)
		elseif type(f) == "table" then
			f, s, c = next, f, nil
		end
	end

	return function()
		local r = table.pack(f(s, c))

		if r[1] == nil then
			return false
		end

		c = r[1]

		return true, table.unpack(r, 1, r.n)
	end
end

repeat
	task.wait()
until game:IsLoaded()

repeat
	task.wait()
until game.Players.LocalPlayer.Character

local hbCount = 0
local connection = game:GetService("RunService").Heartbeat:Connect(function()
	hbCount += 1
end)

repeat
	task.wait()
until hbCount >= 2

connection:Disconnect()

do
	local http_request_ = function() return nil end 
	local request = http_request_
	local HttpService = game:GetService("HttpService")

	local premiumValidated = true
	local premiumData = { ok = true, infinite = true, discord_username = "Owner" }
	local function validatePremium() return true end
	local function isLifetimePremium() return true end
	if game.GameId ~= 3508322461 then
		return
	end

	local function fireButtonConnections(btn)
		for _, v in ipairs(getconnections(btn.MouseButton1Down)) do
			pcall(function()
				v:Fire()
			end)
		end

		for _, v in ipairs(getconnections(btn.Activated)) do
			pcall(function()
				v:Fire()
			end)
		end

		for _, v in ipairs(getconnections(btn.MouseButton1Click)) do
			pcall(function()
				v:Fire()
			end)
		end
	end

	local TBOP_HOLD_MAX = 20   

	local UIS_tp = game:GetService("UserInputService")
	local TBOP_lockCF   = nil
	local TBOP_lockConn = nil
	local TBOP_lockStart = 0

	local function TBOP_releaseLock()
		if TBOP_lockConn then TBOP_lockConn:Disconnect() TBOP_lockConn = nil end
		TBOP_lockCF = nil
	end

	local function TBOP_holdAt(cf)
		TBOP_lockCF = cf
		TBOP_lockStart = tick()
		if TBOP_lockConn then return end  
		local RunService_ = game:GetService("RunService")
		TBOP_lockConn = RunService_.Heartbeat:Connect(function()
			local Character = game.Players.LocalPlayer.Character
			local hrp = Character and Character:FindFirstChild("HumanoidRootPart")
			if not hrp or not TBOP_lockCF then TBOP_releaseLock() return end
			local mv = false
			if UIS_tp:IsKeyDown(Enum.KeyCode.W) or UIS_tp:IsKeyDown(Enum.KeyCode.A)
			   or UIS_tp:IsKeyDown(Enum.KeyCode.S) or UIS_tp:IsKeyDown(Enum.KeyCode.D)
			   or UIS_tp:IsKeyDown(Enum.KeyCode.Space) then
				mv = true
			end
			if mv or (tick() - TBOP_lockStart > TBOP_HOLD_MAX) then
				TBOP_releaseLock()
				return
			end
			pcall(function()
				hrp.CFrame = TBOP_lockCF
				hrp.AssemblyLinearVelocity = Vector3.zero
			end)
		end)
	end
	getgenv().TBOP_Unlock = TBOP_releaseLock

	local function teleportHead(tphead)
		local Character = game.Players.LocalPlayer.Character
		if not Character then return end
		local Head = getgenv().Respawnyea and Character:FindFirstChild("Head")
		Head = Head or Character:FindFirstChild("HumanoidRootPart")
		if not Head then return end
		local Humanoid = Character:FindFirstChildOfClass("Humanoid")
		local CFrame_ = Head.CFrame

		pcall(function()
			if Humanoid then
				Humanoid.CameraOffset = tphead:ToObjectSpace(CFrame.new(CFrame_.Position)).Position
			end
			Head.CFrame = tphead
		end)
		game:GetService("RunService").RenderStepped:Wait()
		pcall(function()
			Head.CFrame = CFrame_
			if Humanoid then
				Humanoid.CameraOffset = CFrame_:ToObjectSpace(CFrame.new(CFrame_.Position)).Position
			end
		end)
	end

	local function safeTeleport(targetPos)
		local Character = game.Players.LocalPlayer.Character
		if not Character then return end
		local hrp = Character:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		local target_cf = (typeof(targetPos) == "CFrame") and targetPos or CFrame.new(targetPos)
		-- instant snap
		pcall(function()
			hrp.CFrame = target_cf
			hrp.AssemblyLinearVelocity = Vector3.zero
		end)
		TBOP_holdAt(target_cf)
	end

	local function fastTeleport(p_cf)
		local Character = game.Players.LocalPlayer.Character
		if not Character then return end
		local hrp = Character:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		local target_cf = (typeof(p_cf) == "CFrame") and p_cf or CFrame.new(p_cf)
		pcall(function() hrp.CFrame = target_cf end)
	end

	local RunService, lib, Main, Combat, Auto, Teleports, Target, Extra, Configs, Discord
	local mobileBtns, createMobileButton, Players, Camera, Services

	do
		local TweenService = game:GetService("TweenService")

		RunService = game:GetService("RunService")

		local TextService = game:GetService("TextService")
		local LocalPlayer = game:GetService("Players").LocalPlayer
		local ScreenGui = Instance.new("ScreenGui")

		ScreenGui.Name = "AkaliNotif"
		ScreenGui.Parent = LocalPlayer.PlayerGui
		ScreenGui.ResetOnSpawn = false

		local Frame = Instance.new("Frame")

		Frame.Name = "Container"
		Frame.Position = UDim2.new(0, 20, 0.5, -20)
		Frame.Size = UDim2.new(0, 300, 0.5, 0)
		Frame.BackgroundTransparency = 1
		Frame.Parent = ScreenGui

		local function createImageElement(imgID, isBtn)
			local instance = Instance.new("Image" .. (isBtn and "Button" or "Label"))

			instance.Image = imgID
			instance.BackgroundTransparency = 1

			return instance
		end
		local function createNotifBg()
			local bgImage = createImageElement("http://www.roblox.com/asset/?id=5761488251")

			bgImage.ScaleType = Enum.ScaleType.Slice
			bgImage.SliceCenter = Rect.new(2, 2, 298, 298)
			bgImage.ImageColor3 = Color3.fromRGB(100, 100, 255)

			return bgImage
		end
		local function createNotifShadow()
			local shadowImage = createImageElement("http://www.roblox.com/asset/?id=5761498316")

			shadowImage.ScaleType = Enum.ScaleType.Slice
			shadowImage.SliceCenter = Rect.new(17, 17, 283, 283)
			shadowImage.Size = UDim2.fromScale(1, 1) + UDim2.fromOffset(30, 30)
			shadowImage.Position = -UDim2.fromOffset(15, 15)
			shadowImage.ImageColor3 = Color3.fromRGB(30, 30, 30)

			return shadowImage
		end
		local function applyNotifStroke(strokeTarget)
			local UIStroke = Instance.new("UIStroke")

			UIStroke.Thickness = 1.2
			UIStroke.Transparency = 0.3
			UIStroke.Color = Color3.fromRGB(170, 170, 255)
			UIStroke.Parent = strokeTarget
		end
		local function applyNotifGradient(target)
			local UIGradient = Instance.new("UIGradient")

			UIGradient.Rotation = 90
			UIGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(90, 90, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 40, 120))
			})
			UIGradient.Parent = target
			TweenService:Create(UIGradient, TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
				Rotation = 270
			}):Play()
		end
		local function applyNotifGlow(glowTarget)
			local ImageLabel = Instance.new("ImageLabel")

			ImageLabel.Image = "rbxassetid://5028857084"
			ImageLabel.Size = UDim2.new(1, 40, 1, 40)
			ImageLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
			ImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
			ImageLabel.BackgroundTransparency = 1
			ImageLabel.ImageColor3 = Color3.fromRGB(120, 120, 255)
			ImageLabel.ImageTransparency = 0.6
			ImageLabel.ZIndex = -2
			ImageLabel.Parent = glowTarget
			TweenService:Create(ImageLabel, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
				ImageTransparency = 0.8
			}):Play()
		end

		local activeNotifs = {}
		local Sine = Enum.EasingStyle.Sine
		local Out = Enum.EasingDirection.Out
		local now = tick()

		local function getTotalGuiSize(guiList)
			local elements = typeof(guiList) == "table" and guiList or {}
			local totalX = 0
			local totalY = 0

			for _, v in next, elements, nil do
				totalX += v.AbsoluteSize.X
				totalY += v.AbsoluteSize.Y
			end

			return {
				X = totalX,
				Y = totalY,
				x = totalX,
				y = totalY
			}
		end

		local renderedNotifs = {}

		local function updateNotifList()
			local deltaTime = tick() - now
			local nextRendered = {}

			for _, v in next, activeNotifs, nil do
				local notifFrame = v[1]
				local alphaProgress = v[2]

				if not v[3] then
					if alphaProgress < 1 then
						v[2] = math.clamp(alphaProgress + deltaTime, 0, 1)
						alphaProgress = v[2]
					else
						v[3] = true
					end
				end

				local value = TweenService:GetValue(alphaProgress, Sine, Out)

				notifFrame.Position = notifFrame.Position:Lerp(UDim2.new(0, 0, 0, getTotalGuiSize(nextRendered).Y + 10 * #nextRendered), value)
				table.insert(nextRendered, notifFrame)
			end

			renderedNotifs = nextRendered
			now = tick()
		end

		RunService:BindToRenderStep("UpdateList", 0, updateNotifList)

		local titleStyle = {
			Font = Enum.Font.GothamSemibold,
			Size = 14
		}
		local descStyle = {
			Font = Enum.Font.Gotham,
			Size = 14
		}
		local notifInnerWidth = Frame.AbsoluteSize.X - 10 - 10

		local function createTextElement(text, font, textSize, isButton)
			local instance = Instance.new("Text" .. (isButton and "Button" or "Label"))

			instance.Text = text
			instance.Font = font
			instance.TextSize = textSize
			instance.BackgroundTransparency = 1
			instance.TextXAlignment = Enum.TextXAlignment.Left
			instance.RichText = true
			instance.TextColor3 = Color3.fromRGB(255, 255, 255)

			return instance
		end
		local function createTitleLabel(text)
			return createTextElement(text, titleStyle.Font, titleStyle.Size)
		end
		local function createDescLabel(text)
			return createTextElement(text, descStyle.Font, descStyle.Size)
		end
		local function fadeOutInstance(obj)
			if obj:IsA("TextLabel") or obj:IsA("TextButton") then
				TweenService:Create(obj, TweenInfo.new(0.25), {
					TextTransparency = 1,
					BackgroundTransparency = 1
				}):Play()
			elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
				TweenService:Create(obj, TweenInfo.new(0.25), {
					ImageTransparency = 1
				}):Play()
			elseif obj:IsA("Frame") then
				TweenService:Create(obj, TweenInfo.new(0.25), {
					BackgroundTransparency = 1
				}):Play()
			elseif obj:IsA("UIStroke") then
				TweenService:Create(obj, TweenInfo.new(0.25), {
					Transparency = 1
				}):Play()
			elseif obj:IsA("UIGradient") then
				obj.Transparency = NumberSequence.new(1)
			end
		end
		local function dismissNotif(notifObj, delaySec)
			task.wait(delaySec)
			fadeOutInstance(notifObj)

			local descendants, descIterState = notifObj:GetDescendants()

			for _, v in next, descendants, descIterState do
				fadeOutInstance(v)
			end

			task.wait(0.25)

			for i, v in ipairs(activeNotifs) do
				if v[1] == notifObj then
					table.remove(activeNotifs, i)

					break
				end
			end
		end

		Notify = function(notifOptions)
			local opts = typeof(notifOptions) == "table"

			opts = opts and notifOptions or {}

			local Title = opts.Title
			local Description = opts.Description
			local Duration = opts.Duration or 5

			if Title or Description then
				local notifHeight = Title and 26 or 0

				if Description then
					local textSize = TextService:GetTextSize(Description, descStyle.Size, descStyle.Font, Vector2.new(0, 0))

					for i = 1, math.ceil(textSize.X / notifInnerWidth) do
						notifHeight += textSize.Y
					end

					notifHeight += 8
				end

				local notifCard = createNotifBg()

				notifCard.Size = UDim2.new(1, 0, 0, notifHeight)

				local spacingOffset = 10 * #renderedNotifs

				notifCard.Position = UDim2.new(-1, 20, 0, getTotalGuiSize(renderedNotifs).Y + spacingOffset)
				applyNotifStroke(notifCard)
				applyNotifGradient(notifCard)
				applyNotifGlow(notifCard)

				if Title then
					local titleLabel = createTitleLabel(Title)

					titleLabel.Size = UDim2.new(1, -10, 0, 26)
					titleLabel.Position = UDim2.fromOffset(10, 0)
					titleLabel.Parent = notifCard
				end

				if Description then
					local descLabel = createDescLabel(Description)

					descLabel.TextWrapped = true
					descLabel.Size = UDim2.fromScale(1, 1) + UDim2.fromOffset(-10, Title and -26 or 0)
					descLabel.Position = UDim2.fromOffset(10, Title and 26 or 0)
					descLabel.TextYAlignment = Enum.TextYAlignment[Title and "Top" or "Center"]
					descLabel.Parent = notifCard
				end

				local TextButton = Instance.new("TextButton")

				TextButton.Text = "X"
				TextButton.Font = Enum.Font.GothamBold
				TextButton.TextSize = 16
				TextButton.TextColor3 = Color3.fromRGB(255, 255, 255)
				TextButton.BackgroundTransparency = 1
				TextButton.BackgroundColor3 = Color3.fromRGB(50, 50, 80)
				TextButton.Size = UDim2.new(0, 20, 0, 20)
				TextButton.Position = UDim2.new(1, -25, 0, 5)
				TextButton.AnchorPoint = Vector2.new(0, 0)
				TextButton.Parent = notifCard
				TextButton.MouseButton1Click:Connect(function()
					dismissNotif(notifCard, 0)
				end)
				createNotifShadow().Parent = notifCard

				local Frame2 = Instance.new("Frame")

				Frame2.Name = "Shadow"
				Frame2.Parent = notifCard
				Frame2.Size = UDim2.new(1, 16, 1, 16)
				Frame2.Position = UDim2.new(0.5, 0, 0.5, 0)
				Frame2.AnchorPoint = Vector2.new(0.5, 0.5)
				Frame2.BackgroundTransparency = 0.7
				Frame2.BackgroundColor3 = Color3.fromRGB(100, 100, 255)
				Frame2.BorderSizePixel = 0
				Frame2.ZIndex = -1
				notifCard.Parent = Frame
				table.insert(activeNotifs, {
					notifCard,
					0,
					false
				})
				coroutine.wrap(dismissNotif)(notifCard, Duration)
			end
		end
        do
            local _uiSrc = __SAFE_HTTPGET("https://raw.githubusercontent.com/imlagging678-lab/j-j-s/refs/heads/main/config")
            if __TAMPERED then return end
            local _uiFn = __SAFE_LOADSTRING(_uiSrc)
            _uiSrc = nil
            if __TAMPERED or type(_uiFn) ~= "function" then return end
            lib = _uiFn()
        end
        lib:CreateWindow("Never SStuttER HUB | 0.2.3")
		Main = lib:AddTab("Main")
		Combat = lib:AddTab("Combat")
		Auto = lib:AddTab("Auto")
		Teleports = lib:AddTab("Teleports")
		Target = lib:AddTab("Target")
		Extra = lib:AddTab("Extra")
		Configs = lib:AddTab("Configs")
		lib:AddAiTab("Ai Assistant")
		Discord = lib:AddTab("Discord")
		Discord:AddDiscordInvite("jwYqu66bqm")
		mobileBtns = {}
		createMobileButton = function(btnName, iconId, onClickCallback, btnPos)
			local unusedByte = string.byte("Z\157l", 2, 2)
			local unusedCalc = 22802 + (bit32.band(375, 462, unusedByte) - 133) + -22668
			local mobBtnName = btnName
			local mobBtnIcon = iconId
			local mobBtnCallback = onClickCallback
			local mobBtnPos = btnPos

			if not game:GetService("UserInputService").TouchEnabled then
				return
			end

			local Jump = game.Players.LocalPlayer.PlayerGui.Controls.Mobile.Jump
			local clone = Jump.Block:Clone()

			clone.Name = mobBtnName
			clone.Position = mobBtnPos
			clone.Parent = Jump
			clone.Visible = false

			local ImageLabel = clone:FindFirstChild("ImageLabel")

			if ImageLabel and ImageLabel:IsA("ImageLabel") then
				ImageLabel.Image = mobBtnIcon
			end

			local isDraggingBtn = false
			local Position
			local Position2

			local function updateBtnDragPos(dragInput)
				local dragDelta = dragInput.Position - Position

				clone.Position = UDim2.new(Position2.X.Scale, Position2.X.Offset + dragDelta.X, Position2.Y.Scale, Position2.Y.Offset + dragDelta.Y)
			end

			clone.InputBegan:Connect(function(input, gameProcessed)
				if gameProcessed then
					return
				end

				if Jump.Block.ImageColor3 ~= Color3.fromRGB(85, 255, 255) then
					return
				end

				if input.UserInputType == Enum.UserInputType.Touch then
					isDraggingBtn = true
					Position = input.Position
					Position2 = clone.Position

					local connection2

					connection2 = input.Changed:Connect(function()
						if isDraggingBtn then
							updateBtnDragPos(input)
						else
							connection2:Disconnect()
						end
					end)
				end
			end)
			clone.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.Touch then
					isDraggingBtn = false
				end
			end)
			clone.MouseButton1Click:Connect(mobBtnCallback)
			mobileBtns[mobBtnName] = clone

			return clone
		end

		local function randomString()
			local randomChars = {}

			for i = 1, math.random(10, 20) do
				randomChars[i] = string.char(math.random(32, 126))
			end

			return table.concat(randomChars)
		end

		local cloneref_ = cloneref or function(refObj)
			return refObj
		end

		local function getService(serviceName)
			return cloneref_(game:GetService(serviceName))
		end

		Players = getService("Players")
		Camera = game:GetService("Workspace").Camera
		Services = game:GetService("ReplicatedStorage").Knit.Knit.Services

		local ConnectionManager = {
			connections = {},
			Bind = function(mgrSelf, connKey, signal, handler)
				if mgrSelf.connections[connKey] then
					mgrSelf.connections[connKey]:Disconnect()
				end

				local connection2 = signal:Connect(handler)

				mgrSelf.connections[connKey] = connection2

				return connection2
			end,
			Disconnect = function(mgrSelf, connKey)
				if mgrSelf.connections[connKey] then
					mgrSelf.connections[connKey]:Disconnect()
					mgrSelf.connections[connKey] = nil
				end
			end,
			DisconnectAll = function(mgrSelf)
				for k, connection2 in pairs(mgrSelf.connections) do
					if connection2 then
						connection2:Disconnect()
					end

					mgrSelf.connections[k] = nil
				end
			end
		}
		local connection2
		local BodyVelocity
		local BodyGyro

		antistuff = function()
			if BodyVelocity then
				BodyVelocity:Destroy()
			end

			if BodyGyro then
				BodyGyro:Destroy()
			end

			BodyVelocity = Instance.new("BodyVelocity")
			BodyVelocity.MaxForce = Vector3.new(9e9, 0, 9e9)
			BodyVelocity.Velocity = Vector3.new(0, 0, 0)
			BodyVelocity.Parent = game.Players.LocalPlayer.Character.HumanoidRootPart
			BodyGyro = Instance.new("BodyGyro")
			BodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
			BodyGyro.P = 0
			BodyGyro.D = 50
			BodyGyro.Parent = game.Players.LocalPlayer.Character.HumanoidRootPart
			connection2 = game:GetService("RunService").RenderStepped:Connect(function()
				local MoveDirection = game.Players.LocalPlayer.Character.Humanoid.MoveDirection
				local vector3 = Vector3.new(0, 0, 0)

				if MoveDirection.Magnitude > 0 then
					vector3 = Vector3.new(MoveDirection.X, 0, MoveDirection.Z).Unit * 22
				end

				BodyVelocity.Velocity = vector3
				BodyGyro.CFrame = Camera.CFrame
			end)
		end
		unantistuff = function()
			if BodyVelocity then
				BodyVelocity:Destroy()
				BodyVelocity = nil
			end

			if BodyGyro then
				BodyGyro:Destroy()
				BodyGyro = nil
			end

			if connection2 then
				connection2:Disconnect()
				connection2 = nil
			end
		end

		local flyKeys = {
			W = false,
			A = false,
			S = false,
			D = false
		}
		local UserInputService = game:GetService("UserInputService")

		UserInputService.InputBegan:Connect(function(input)
			if input.KeyCode == Enum.KeyCode.W then
				flyKeys.W = true
			elseif input.KeyCode == Enum.KeyCode.A then
				flyKeys.A = true
			elseif input.KeyCode == Enum.KeyCode.S then
				flyKeys.S = true
			elseif input.KeyCode == Enum.KeyCode.D then
				flyKeys.D = true
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if input.KeyCode == Enum.KeyCode.W then
				flyKeys.W = false
			elseif input.KeyCode == Enum.KeyCode.A then
				flyKeys.A = false
			elseif input.KeyCode == Enum.KeyCode.S then
				flyKeys.S = false
			elseif input.KeyCode == Enum.KeyCode.D then
				flyKeys.D = false
			end
		end)

		local connection3
		local connection4
		local Part
		local Weld
		local flyMoveTrack
		local flyIdleTrack
		local FieldOfView = workspace.CurrentCamera.FieldOfView

		mobilefly = function(flySpeed)
			local LocalPlayer2 = getService("Players").LocalPlayer
			local Character = LocalPlayer2.Character or LocalPlayer2.CharacterAdded:Wait()
			local Humanoid = Character:WaitForChild("Humanoid")
			local Sound = Instance.new("Sound")

			Sound.Name = "FlyingSound"
			Sound.SoundId = "rbxassetid://3308152153"
			Sound.Parent = game.Workspace
			Sound.Volume = 1
			Sound.Looped = true
			Sound:Play()

			if Part then
				Part:Destroy()
			end

			Part = Instance.new("Part", workspace)
			Part.Name = randomString()
			Part.Size = Vector3.new(0.05, 0.05, 0.05)
			Part.CanCollide = false

			if Weld then
				Weld:Destroy()
			end

			Weld = Instance.new("Weld", Part)
			Weld.Name = randomString()
			Weld.Part0 = Part
			Weld.Part1 = Humanoid.RootPart

			local BodyVelocity2 = Instance.new("BodyVelocity")

			BodyVelocity2.Name = randomString()
			BodyVelocity2.MaxForce = Vector3.new(0, 0, 0)
			BodyVelocity2.Velocity = Vector3.new(0, 0, 0)
			BodyVelocity2.Parent = Part

			local BodyGyro2 = Instance.new("BodyGyro")

			BodyGyro2.Name = randomString()
			BodyGyro2.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
			BodyGyro2.P = 1000
			BodyGyro2.D = 50
			BodyGyro2.Parent = Part
			connection3 = LocalPlayer2.CharacterAdded:Connect(function(character)
				Weld.Part1 = character:WaitForChild("Humanoid").RootPart
			end)

			local Animation = Instance.new("Animation")

			Animation.AnimationId = "rbxassetid://96310332498648"

			local Animation2 = Instance.new("Animation")

			Animation2.AnimationId = "rbxassetid://15984964491"
			flyIdleTrack = Humanoid:LoadAnimation(Animation)
			flyMoveTrack = Humanoid:LoadAnimation(Animation2)
			flyIdleTrack.Looped = true
			flyMoveTrack.Looped = true
			flyIdleTrack:Play()
			connection4 = RunService.RenderStepped:Connect(function()
				Character = LocalPlayer2.Character

				local curChar = Character
				local vector3, tween, tween2, ControlModule, moveVector, partRef

				if curChar then
					Humanoid = Character:FindFirstChildOfClass("Humanoid")

					local partCheck = Part

					if partCheck then
						BodyVelocity2 = Part:FindFirstChildWhichIsA("BodyVelocity")
						partRef = Part

						if partRef then
							BodyGyro2 = Part:FindFirstChildWhichIsA("BodyGyro")

							if Humanoid and BodyVelocity2 then
								if BodyGyro2 then
									Humanoid.PlatformStand = true
									BodyVelocity2.MaxForce = Vector3.new(9e9, 9e9, 9e9)
									BodyGyro2.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
									BodyGyro2.CFrame = BodyGyro2.CFrame:Lerp(workspace.CurrentCamera.CFrame, 0.2)
									vector3 = Vector3.new()

									if identifyexecutor() == "AWP" then
										moveVector = require(LocalPlayer2.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule")):GetMoveVector()

										if moveVector.Magnitude > 0 then
											vector3 += (workspace.CurrentCamera.CFrame.RightVector * moveVector.X + workspace.CurrentCamera.CFrame.LookVector * -moveVector.Z) * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											}):Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 1
											TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 70
											}):Play()

											if flyMoveTrack.IsPlaying then
												flyMoveTrack:Stop()
											end

											if not flyIdleTrack.IsPlaying then
												flyIdleTrack:Play()
											end
										end
									elseif identifyexecutor() == "Swift" or UserInputService.TouchEnabled then
										ControlModule = require(LocalPlayer2.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))
										moveVector = ControlModule:GetMoveVector()

										if moveVector.Magnitude > 0 then
											vector3 += (workspace.CurrentCamera.CFrame.RightVector * moveVector.X + workspace.CurrentCamera.CFrame.LookVector * -moveVector.Z) * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 1
											tween = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 70
											})
											tween:Play()

											if flyMoveTrack.IsPlaying then
												flyMoveTrack:Stop()
											end

											if not flyIdleTrack.IsPlaying then
												flyIdleTrack:Play()
											end
										end
									elseif flyKeys.W then
										vector3 += workspace.CurrentCamera.CFrame.LookVector * flySpeed

										if flyKeys.S then
											vector3 -= workspace.CurrentCamera.CFrame.LookVector * flySpeed

											if flyKeys.A then
												vector3 -= workspace.CurrentCamera.CFrame.RightVector * flySpeed

												if flyKeys.D then
													vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
													BodyVelocity2.Velocity = vector3
													Sound.Volume = 2
													tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
														FieldOfView = 130
													})
													tween2:Play()

													if flyIdleTrack.IsPlaying then
														flyIdleTrack:Stop()
													end

													if not flyMoveTrack.IsPlaying then
														flyMoveTrack:Play()
													end

													flyMoveTrack.TimePosition = 0.5
													flyMoveTrack:AdjustSpeed(0)
												else
													BodyVelocity2.Velocity = vector3
													Sound.Volume = 2
													tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
														FieldOfView = 130
													})
													tween2:Play()

													if flyIdleTrack.IsPlaying then
														flyIdleTrack:Stop()
													end

													if not flyMoveTrack.IsPlaying then
														flyMoveTrack:Play()
													end

													flyMoveTrack.TimePosition = 0.5
													flyMoveTrack:AdjustSpeed(0)
												end
											elseif flyKeys.D then
												vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											else
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											end
										elseif flyKeys.A then
											vector3 -= workspace.CurrentCamera.CFrame.RightVector * flySpeed

											if flyKeys.D then
												vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											else
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											end
										elseif flyKeys.D then
											vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										end
									elseif flyKeys.S then
										vector3 -= workspace.CurrentCamera.CFrame.LookVector * flySpeed

										if flyKeys.A then
											vector3 -= workspace.CurrentCamera.CFrame.RightVector * flySpeed

											if flyKeys.D then
												vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											else
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											end
										elseif flyKeys.D then
											vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										end
									elseif flyKeys.A then
										vector3 -= workspace.CurrentCamera.CFrame.RightVector * flySpeed

										if flyKeys.D then
											vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										end
									elseif flyKeys.D then
										vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
										BodyVelocity2.Velocity = vector3
										Sound.Volume = 2
										tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
											FieldOfView = 130
										})
										tween2:Play()

										if flyIdleTrack.IsPlaying then
											flyIdleTrack:Stop()
										end

										if not flyMoveTrack.IsPlaying then
											flyMoveTrack:Play()
										end

										flyMoveTrack.TimePosition = 0.5
										flyMoveTrack:AdjustSpeed(0)
									else
										BodyVelocity2.Velocity = vector3
										Sound.Volume = 1
										tween = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
											FieldOfView = 70
										})
										tween:Play()

										if flyMoveTrack.IsPlaying then
											flyMoveTrack:Stop()
										end

										if not flyIdleTrack.IsPlaying then
											flyIdleTrack:Play()
										end
									end
								end
							end
						else
							BodyGyro2 = partRef

							if Humanoid and BodyVelocity2 then
							end
						end
					else
						BodyVelocity2 = partCheck

						local partFallback1 = Part

						if partFallback1 then
							BodyGyro2 = Part:FindFirstChildWhichIsA("BodyGyro")

							if Humanoid and BodyVelocity2 then
								if BodyGyro2 then
									Humanoid.PlatformStand = true
									BodyVelocity2.MaxForce = Vector3.new(9e9, 9e9, 9e9)
									BodyGyro2.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
									BodyGyro2.CFrame = BodyGyro2.CFrame:Lerp(workspace.CurrentCamera.CFrame, 0.2)
									vector3 = Vector3.new()

									if identifyexecutor() == "AWP" then
										ControlModule = require(LocalPlayer2.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))
										moveVector = ControlModule:GetMoveVector()

										if moveVector.Magnitude > 0 then
											vector3 += (workspace.CurrentCamera.CFrame.RightVector * moveVector.X + workspace.CurrentCamera.CFrame.LookVector * -moveVector.Z) * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 1
											tween = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 70
											})
											tween:Play()

											if flyMoveTrack.IsPlaying then
												flyMoveTrack:Stop()
											end

											if not flyIdleTrack.IsPlaying then
												flyIdleTrack:Play()
											end
										end
									elseif identifyexecutor() == "Swift" or UserInputService.TouchEnabled then
										ControlModule = require(LocalPlayer2.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))
										moveVector = ControlModule:GetMoveVector()

										if moveVector.Magnitude > 0 then
											vector3 += (workspace.CurrentCamera.CFrame.RightVector * moveVector.X + workspace.CurrentCamera.CFrame.LookVector * -moveVector.Z) * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 1
											tween = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 70
											})
											tween:Play()

											if flyMoveTrack.IsPlaying then
												flyMoveTrack:Stop()
											end

											if not flyIdleTrack.IsPlaying then
												flyIdleTrack:Play()
											end
										end
									elseif flyKeys.W then
										vector3 += workspace.CurrentCamera.CFrame.LookVector * flySpeed

										if flyKeys.S then
											vector3 -= workspace.CurrentCamera.CFrame.LookVector * flySpeed

											if flyKeys.A then
												vector3 -= workspace.CurrentCamera.CFrame.RightVector * flySpeed

												if flyKeys.D then
													vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
													BodyVelocity2.Velocity = vector3
													Sound.Volume = 2
													tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
														FieldOfView = 130
													})
													tween2:Play()

													if flyIdleTrack.IsPlaying then
														flyIdleTrack:Stop()
													end

													if not flyMoveTrack.IsPlaying then
														flyMoveTrack:Play()
													end

													flyMoveTrack.TimePosition = 0.5
													flyMoveTrack:AdjustSpeed(0)
												else
													BodyVelocity2.Velocity = vector3
													Sound.Volume = 2
													tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
														FieldOfView = 130
													})
													tween2:Play()

													if flyIdleTrack.IsPlaying then
														flyIdleTrack:Stop()
													end

													if not flyMoveTrack.IsPlaying then
														flyMoveTrack:Play()
													end

													flyMoveTrack.TimePosition = 0.5
													flyMoveTrack:AdjustSpeed(0)
												end
											elseif flyKeys.D then
												vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											else
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											end
										elseif flyKeys.A then
											vector3 -= workspace.CurrentCamera.CFrame.RightVector * flySpeed

											if flyKeys.D then
												vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											else
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											end
										elseif flyKeys.D then
											vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										end
									elseif flyKeys.S then
										vector3 -= workspace.CurrentCamera.CFrame.LookVector * flySpeed

										if flyKeys.A then
											vector3 -= workspace.CurrentCamera.CFrame.RightVector * flySpeed

											if flyKeys.D then
												vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											else
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											end
										elseif flyKeys.D then
											vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										end
									elseif flyKeys.A then
										vector3 -= workspace.CurrentCamera.CFrame.RightVector * flySpeed

										if flyKeys.D then
											vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										end
									elseif flyKeys.D then
										vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
										BodyVelocity2.Velocity = vector3
										Sound.Volume = 2
										tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
											FieldOfView = 130
										})
										tween2:Play()

										if flyIdleTrack.IsPlaying then
											flyIdleTrack:Stop()
										end

										if not flyMoveTrack.IsPlaying then
											flyMoveTrack:Play()
										end

										flyMoveTrack.TimePosition = 0.5
										flyMoveTrack:AdjustSpeed(0)
									else
										BodyVelocity2.Velocity = vector3
										Sound.Volume = 1
										tween = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
											FieldOfView = 70
										})
										tween:Play()

										if flyMoveTrack.IsPlaying then
											flyMoveTrack:Stop()
										end

										if not flyIdleTrack.IsPlaying then
											flyIdleTrack:Play()
										end
									end
								end
							end
						else
							BodyGyro2 = partFallback1

							if Humanoid then
							end
						end
					end
				else
					Humanoid = curChar

					local partFallback2 = Part

					if partFallback2 then
						BodyVelocity2 = Part:FindFirstChildWhichIsA("BodyVelocity")
						partRef = Part

						if partRef then
							BodyGyro2 = Part:FindFirstChildWhichIsA("BodyGyro")

							if Humanoid and BodyVelocity2 then
								if BodyGyro2 then
									Humanoid.PlatformStand = true
									BodyVelocity2.MaxForce = Vector3.new(9e9, 9e9, 9e9)
									BodyGyro2.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
									BodyGyro2.CFrame = BodyGyro2.CFrame:Lerp(workspace.CurrentCamera.CFrame, 0.2)
									vector3 = Vector3.new()

									if identifyexecutor() == "AWP" then
										ControlModule = require(LocalPlayer2.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))
										moveVector = ControlModule:GetMoveVector()

										if moveVector.Magnitude > 0 then
											vector3 += (workspace.CurrentCamera.CFrame.RightVector * moveVector.X + workspace.CurrentCamera.CFrame.LookVector * -moveVector.Z) * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 1
											tween = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 70
											})
											tween:Play()

											if flyMoveTrack.IsPlaying then
												flyMoveTrack:Stop()
											end

											if not flyIdleTrack.IsPlaying then
												flyIdleTrack:Play()
											end
										end
									elseif identifyexecutor() == "Swift" or UserInputService.TouchEnabled then
										ControlModule = require(LocalPlayer2.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))
										moveVector = ControlModule:GetMoveVector()

										if moveVector.Magnitude > 0 then
											vector3 += (workspace.CurrentCamera.CFrame.RightVector * moveVector.X + workspace.CurrentCamera.CFrame.LookVector * -moveVector.Z) * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 1
											tween = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 70
											})
											tween:Play()

											if flyMoveTrack.IsPlaying then
												flyMoveTrack:Stop()
											end

											if not flyIdleTrack.IsPlaying then
												flyIdleTrack:Play()
											end
										end
									elseif flyKeys.W then
										vector3 += workspace.CurrentCamera.CFrame.LookVector * flySpeed

										if flyKeys.S then
											vector3 -= workspace.CurrentCamera.CFrame.LookVector * flySpeed

											if flyKeys.A then
												vector3 -= workspace.CurrentCamera.CFrame.RightVector * flySpeed

												if flyKeys.D then
													vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
													BodyVelocity2.Velocity = vector3
													Sound.Volume = 2
													tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
														FieldOfView = 130
													})
													tween2:Play()

													if flyIdleTrack.IsPlaying then
														flyIdleTrack:Stop()
													end

													if not flyMoveTrack.IsPlaying then
														flyMoveTrack:Play()
													end

													flyMoveTrack.TimePosition = 0.5
													flyMoveTrack:AdjustSpeed(0)
												else
													BodyVelocity2.Velocity = vector3
													Sound.Volume = 2
													tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
														FieldOfView = 130
													})
													tween2:Play()

													if flyIdleTrack.IsPlaying then
														flyIdleTrack:Stop()
													end

													if not flyMoveTrack.IsPlaying then
														flyMoveTrack:Play()
													end

													flyMoveTrack.TimePosition = 0.5
													flyMoveTrack:AdjustSpeed(0)
												end
											elseif flyKeys.D then
												vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											else
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											end
										elseif flyKeys.A then
											vector3 -= workspace.CurrentCamera.CFrame.RightVector * flySpeed

											if flyKeys.D then
												vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											else
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											end
										elseif flyKeys.D then
											vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										end
									elseif flyKeys.S then
										vector3 -= workspace.CurrentCamera.CFrame.LookVector * flySpeed

										if flyKeys.A then
											vector3 -= workspace.CurrentCamera.CFrame.RightVector * flySpeed

											if flyKeys.D then
												vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											else
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											end
										elseif flyKeys.D then
											vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										end
									elseif flyKeys.A then
										vector3 -= workspace.CurrentCamera.CFrame.RightVector * flySpeed

										if flyKeys.D then
											vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										end
									elseif flyKeys.D then
										vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
										BodyVelocity2.Velocity = vector3
										Sound.Volume = 2
										tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
											FieldOfView = 130
										})
										tween2:Play()

										if flyIdleTrack.IsPlaying then
											flyIdleTrack:Stop()
										end

										if not flyMoveTrack.IsPlaying then
											flyMoveTrack:Play()
										end

										flyMoveTrack.TimePosition = 0.5
										flyMoveTrack:AdjustSpeed(0)
									else
										BodyVelocity2.Velocity = vector3
										Sound.Volume = 1
										tween = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
											FieldOfView = 70
										})
										tween:Play()

										if flyMoveTrack.IsPlaying then
											flyMoveTrack:Stop()
										end

										if not flyIdleTrack.IsPlaying then
											flyIdleTrack:Play()
										end
									end
								end
							end
						else
							BodyGyro2 = partRef

							if Humanoid and BodyVelocity2 then
							end
						end
					else
						BodyVelocity2 = partFallback2

						local partFallback3 = Part

						if partFallback3 then
							BodyGyro2 = Part:FindFirstChildWhichIsA("BodyGyro")

							if Humanoid and BodyVelocity2 then
								if BodyGyro2 then
									Humanoid.PlatformStand = true
									BodyVelocity2.MaxForce = Vector3.new(9e9, 9e9, 9e9)
									BodyGyro2.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
									BodyGyro2.CFrame = BodyGyro2.CFrame:Lerp(workspace.CurrentCamera.CFrame, 0.2)
									vector3 = Vector3.new()

									if identifyexecutor() == "AWP" then
										ControlModule = require(LocalPlayer2.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))
										moveVector = ControlModule:GetMoveVector()

										if moveVector.Magnitude > 0 then
											vector3 += (workspace.CurrentCamera.CFrame.RightVector * moveVector.X + workspace.CurrentCamera.CFrame.LookVector * -moveVector.Z) * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 1
											tween = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 70
											})
											tween:Play()

											if flyMoveTrack.IsPlaying then
												flyMoveTrack:Stop()
											end

											if not flyIdleTrack.IsPlaying then
												flyIdleTrack:Play()
											end
										end
									elseif identifyexecutor() == "Swift" or UserInputService.TouchEnabled then
										ControlModule = require(LocalPlayer2.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))
										moveVector = ControlModule:GetMoveVector()

										if moveVector.Magnitude > 0 then
											vector3 += (workspace.CurrentCamera.CFrame.RightVector * moveVector.X + workspace.CurrentCamera.CFrame.LookVector * -moveVector.Z) * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 1
											tween = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 70
											})
											tween:Play()

											if flyMoveTrack.IsPlaying then
												flyMoveTrack:Stop()
											end

											if not flyIdleTrack.IsPlaying then
												flyIdleTrack:Play()
											end
										end
									elseif flyKeys.W then
										vector3 += workspace.CurrentCamera.CFrame.LookVector * flySpeed

										if flyKeys.S then
											vector3 -= workspace.CurrentCamera.CFrame.LookVector * flySpeed

											if flyKeys.A then
												vector3 -= workspace.CurrentCamera.CFrame.RightVector * flySpeed

												if flyKeys.D then
													vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
													BodyVelocity2.Velocity = vector3
													Sound.Volume = 2
													tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
														FieldOfView = 130
													})
													tween2:Play()

													if flyIdleTrack.IsPlaying then
														flyIdleTrack:Stop()
													end

													if not flyMoveTrack.IsPlaying then
														flyMoveTrack:Play()
													end

													flyMoveTrack.TimePosition = 0.5
													flyMoveTrack:AdjustSpeed(0)
												else
													BodyVelocity2.Velocity = vector3
													Sound.Volume = 2
													tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
														FieldOfView = 130
													})
													tween2:Play()

													if flyIdleTrack.IsPlaying then
														flyIdleTrack:Stop()
													end

													if not flyMoveTrack.IsPlaying then
														flyMoveTrack:Play()
													end

													flyMoveTrack.TimePosition = 0.5
													flyMoveTrack:AdjustSpeed(0)
												end
											elseif flyKeys.D then
												vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											else
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											end
										elseif flyKeys.A then
											vector3 -= workspace.CurrentCamera.CFrame.RightVector * flySpeed

											if flyKeys.D then
												vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											else
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											end
										elseif flyKeys.D then
											vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										end
									elseif flyKeys.S then
										vector3 -= workspace.CurrentCamera.CFrame.LookVector * flySpeed

										if flyKeys.A then
											vector3 -= workspace.CurrentCamera.CFrame.RightVector * flySpeed

											if flyKeys.D then
												vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											else
												BodyVelocity2.Velocity = vector3
												Sound.Volume = 2
												tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
													FieldOfView = 130
												})
												tween2:Play()

												if flyIdleTrack.IsPlaying then
													flyIdleTrack:Stop()
												end

												if not flyMoveTrack.IsPlaying then
													flyMoveTrack:Play()
												end

												flyMoveTrack.TimePosition = 0.5
												flyMoveTrack:AdjustSpeed(0)
											end
										elseif flyKeys.D then
											vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										end
									elseif flyKeys.A then
										vector3 -= workspace.CurrentCamera.CFrame.RightVector * flySpeed

										if flyKeys.D then
											vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										else
											BodyVelocity2.Velocity = vector3
											Sound.Volume = 2
											tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
												FieldOfView = 130
											})
											tween2:Play()

											if flyIdleTrack.IsPlaying then
												flyIdleTrack:Stop()
											end

											if not flyMoveTrack.IsPlaying then
												flyMoveTrack:Play()
											end

											flyMoveTrack.TimePosition = 0.5
											flyMoveTrack:AdjustSpeed(0)
										end
									elseif flyKeys.D then
										vector3 += workspace.CurrentCamera.CFrame.RightVector * flySpeed
										BodyVelocity2.Velocity = vector3
										Sound.Volume = 2
										tween2 = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
											FieldOfView = 130
										})
										tween2:Play()

										if flyIdleTrack.IsPlaying then
											flyIdleTrack:Stop()
										end

										if not flyMoveTrack.IsPlaying then
											flyMoveTrack:Play()
										end

										flyMoveTrack.TimePosition = 0.5
										flyMoveTrack:AdjustSpeed(0)
									else
										BodyVelocity2.Velocity = vector3
										Sound.Volume = 1
										tween = TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
											FieldOfView = 70
										})
										tween:Play()

										if flyMoveTrack.IsPlaying then
											flyMoveTrack:Stop()
										end

										if not flyIdleTrack.IsPlaying then
											flyIdleTrack:Play()
										end
									end
								end
							end
						else
							BodyGyro2 = partFallback3
						end
					end
				end
			end)
		end
		unmobilefly = function()
			local Character = getService("Players").LocalPlayer.Character

			if Character then
				if Part then
					local Humanoid = Character:FindFirstChildOfClass("Humanoid")

					if Humanoid then
						Humanoid.PlatformStand = false
					end

					Part:Destroy()
				end
			end

			game.Workspace:FindFirstChild("FlyingSound"):Destroy()

			local restoreFovGoal = {
				FieldOfView = FieldOfView
			}

			TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), restoreFovGoal):Play()

			if connection3 then
				connection3:Disconnect()
			end

			if connection4 then
				connection4:Disconnect()
			end

			if flyIdleTrack then
				flyIdleTrack:Stop()
			end

			if flyMoveTrack then
				flyMoveTrack:Stop()
			end

			Part = nil
			Weld = nil
			connection3 = nil
			connection4 = nil
			flyIdleTrack = nil
			flyMoveTrack = nil
		end

		local flySpeedValue = 130
		local isFlying = false
		local flyToggleEnabled = false

		getService("Players").LocalPlayer.CharacterAdded:Connect(function()
			if flyToggleEnabled and isFlying then
				unmobilefly()
				mobilefly(flySpeedValue)
			end
		end)
		Main:AddToggle("Fly", false, function(flyEnabled)
			flyToggleEnabled = flyEnabled

			if flyEnabled then
				isFlying = false

				if mobileBtns.Fly then
					mobileBtns.Fly.Visible = true
				else
					local function toggleFlyState()
						isFlying = not isFlying

						if isFlying then
							mobilefly(flySpeedValue)
						else
							unmobilefly()
						end
					end

					createMobileButton("Fly", "rbxassetid://6684647765", toggleFlyState, UDim2.new(0.5, 0, -3.1, 0)).Visible = true
				end
			else
				if isFlying then
					unmobilefly()
				end

				isFlying = false

				if mobileBtns.Fly then
					mobileBtns.Fly.Visible = false
				end
			end
		end)
		Main:AddKeybind("Fly Bind", Enum.KeyCode.X, function()
			if flyToggleEnabled then
				isFlying = not isFlying

				if isFlying then
					mobilefly(flySpeedValue)
				else
					unmobilefly()
				end
			end
		end)
		Main:AddSlider("Fly Speed", 0, 800, flySpeedValue, function(newFlySpeed)
			flySpeedValue = newFlySpeed

			if isFlying then
				unmobilefly()
				mobilefly(flySpeedValue)
			end
		end)
	end

	getgenv().KnockBackForceE = false
	getgenv().KnockBackForce = 0

	local knockbackConns = {}

	Main:AddToggle("KnockBackForce", false, function(kbEnabled)
		getgenv().KnockBackForceE = kbEnabled

		for _, v in ipairs(knockbackConns) do
			v:Disconnect()
		end

		table.clear(knockbackConns)

		if kbEnabled then
			local connection2 = game:GetService("Players").LocalPlayer.CharacterAdded:Connect(function(character)
				local connection2 = character:WaitForChild("HumanoidRootPart").ChildAdded:Connect(function(child)
					if child.Name == "KnockbackForce" and child:IsA("BodyVelocity") then
						child.Velocity = Vector3.new(getgenv().KnockBackForce, getgenv().KnockBackForce, getgenv().KnockBackForce)
					end
				end)

				table.insert(knockbackConns, connection2)
			end)

			table.insert(knockbackConns, connection2)

			local connection3 = game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.ChildAdded:Connect(function(child)
				if child.Name == "KnockbackForce" and child:IsA("BodyVelocity") then
					child.Velocity = Vector3.new(getgenv().KnockBackForce, getgenv().KnockBackForce, getgenv().KnockBackForce)
				end
			end)

			table.insert(knockbackConns, connection3)
		end
	end)
	Main:AddTextBox("KnockBackForce amount", "0", function(kbAmountText)
		getgenv().KnockBackForce = tonumber(kbAmountText)
	end)

	local forceResetDebounce = false

	Main:AddButton("Force Reset", function()
		if replicatesignal then
			if forceResetDebounce or INSTANTRESPAWN then
				return
			end

			forceResetDebounce = true
			task.delay(0.1, function()
				forceResetDebounce = false
			end)
			getgenv().Respawnyea = true

			local thread = task.delay(0.5, function()
				Camera.CameraType = Enum.CameraType.Custom
			end)
			local connection2

			connection2 = game.Players.LocalPlayer.CharacterAdded:Connect(function()
				if INSTANTRESPAWN then
					INSTANTRESPAWN:Disconnect()
					INSTANTRESPAWN = nil
				end

				if thread then
					task.cancel(thread)
					thread = nil
				end

				getgenv().Respawnyea = false
				Camera.CameraType = Enum.CameraType.Custom
				connection2:Disconnect()
				connection2 = nil
			end)
			INSTANTRESPAWN = game:GetService("RunService").Heartbeat:Connect(function()
				Camera.CameraType = Enum.CameraType.Scriptable
				teleportHead(CFrame.new(0, -457, 0))
			end)
			task.wait(0.29)
			replicatesignal(game.Players.LocalPlayer.Character.Humanoid.ServerBreakJoints)
		else
			Notify({
				Title = "TBO",
				Description = "Your executor does not support this feature but you can use Instant Respawn Instead!",
				Duration = 5
			})
		end
	end)

	do
		local instantRespawnEnabled = false

		local function bindDeathRespawn(respawnChar)
			respawnChar:GetAttributeChangedSignal("Dead"):Connect(function()
				if respawnChar:GetAttribute("Dead") and instantRespawnEnabled then
					getgenv().Respawnyea = true
					task.wait()
					safeTeleport(CFrame.new(0, -457, 0))
				end
			end)
		end

		bindDeathRespawn(game.Players.LocalPlayer.Character)
		game.Players.LocalPlayer.CharacterAdded:Connect(function(character)
			getgenv().Respawnyea = false
			bindDeathRespawn(character)
		end)
		Main:AddToggle("instant respawn", false, function(respawnEnabled)
			instantRespawnEnabled = respawnEnabled
		end)
	end

	local lockOnEnabled = false
	local isLockedOn = false
	local lockedTargetChar

	local function findClosestOnScreen()
		local closestChar
		local closestScreenDist = 200
		local iterFn, iterState, iterKey = ipairs(workspace.Characters:GetChildren())
		local charIter = geniter(iterFn, iterState, iterKey)
		local screenPos

		for _, v in iterFn, iterState, iterKey do
			if v == Players.LocalPlayer.Character or not v then
				continue
			end

			local exitTo2
			local exitTo

			repeat
				if v:FindFirstChild("Head") and v:FindFirstChildOfClass("Humanoid") and v:FindFirstChildOfClass("Humanoid").Health > 0 then
					exitTo2 = 1

					break
				end

				exitTo = nil

				while true do
					local nextEntry = table.pack(charIter())

					if not nextEntry[1] then
						break
					end

					v = nextEntry[3]

					if v ~= Players.LocalPlayer.Character and v then
						exitTo = 1

						break
					end
				end
			until exitTo ~= 1

			if exitTo2 == 1 then
				local exitTo4
				local exitTo3

				repeat
					local ok3 = v:FindFirstChild("Owner") or v:GetAttribute("NoProcess")

					if not ok3 then
						local isOnScreen

						screenPos, isOnScreen = Camera:WorldToViewportPoint(v.Head.Position)
						ok3 = not isOnScreen
					end

					if not ok3 then
						exitTo4 = 1

						break
					end

					exitTo3 = nil

					while true do
						local nextEntry2 = table.pack(charIter())

						if not nextEntry2[1] then
							break
						end

						v = nextEntry2[3]

						if v ~= Players.LocalPlayer.Character and v then
							if v:FindFirstChild("Head") then
								if v:FindFirstChildOfClass("Humanoid") and v:FindFirstChildOfClass("Humanoid").Health > 0 then
									exitTo3 = 1

									break
								end
							end
						end
					end
				until exitTo3 ~= 1

				if exitTo4 == 1 then
					local Magnitude = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)).Magnitude

					if Magnitude < closestScreenDist then
						closestScreenDist = Magnitude
						closestChar = v
					end

					continue
				end
			end

			break
		end

		return closestChar
	end
	local function findClosestInFront()
		local closestFrontChar
		local closestFrontDist = 6

		for _, child in ipairs(workspace.Characters:GetChildren()) do
			if child ~= Players.LocalPlayer.Character and child:FindFirstChild("HumanoidRootPart") then
				if not child:FindFirstChild("Owner") and not child:GetAttribute("NoProcess") then
					if child.HumanoidRootPart.CFrame.LookVector:Dot((Players.LocalPlayer.Character.HumanoidRootPart.Position - child.HumanoidRootPart.Position).Unit) > 0.7 then
						local Magnitude = (child.HumanoidRootPart.Position - Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude

						if Magnitude < closestFrontDist then
							closestFrontDist = Magnitude
							closestFrontChar = child
						end
					end
				end
			end
		end

		return closestFrontChar
	end

	local LockTarget = Players.LocalPlayer.PlayerGui.Controls.LockTarget

	local function clearLockOn()
		Camera.CameraType = Enum.CameraType.Custom
		Players.LocalPlayer.Character.Humanoid.AutoRotate = true
		LockTarget.Enabled = false
		isLockedOn = false
		lockedTargetChar = nil
		RunService:UnbindFromRenderStep("LockOnCam")
	end
	local function enableLockOnRenderLoop()
		RunService:BindToRenderStep("LockOnCam", Enum.RenderPriority.Camera.Value + 1, function()
			if isLockedOn and lockedTargetChar and lockedTargetChar.Parent and lockedTargetChar:FindFirstChild("HumanoidRootPart") and not lockedTargetChar:GetAttribute("Dead") then
				if not game.Players.LocalPlayer.Character:GetAttribute("Dead") then
					Camera.CameraType = Enum.CameraType.Track

					local HumanoidRootPart = game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
					local HumanoidRootPart2 = lockedTargetChar.HumanoidRootPart

					local function isTargetWeldedToMe(weldTargetChar)
						if weldTargetChar then
							if weldTargetChar:FindFirstChild("HumanoidRootPart") then
								for _, descendant in ipairs(HumanoidRootPart2:GetDescendants()) do
									if not descendant:IsA("Weld") then
										continue
									end

									if descendant.Part0 then
										if descendant.Part0:IsDescendantOf(game.Players.LocalPlayer.Character) then
											return true
										end
									end

									if not descendant.Part1 then
										continue
									end

									if descendant.Part1:IsDescendantOf(game.Players.LocalPlayer.Character) then
										return true
									end
								end

								return false
							end
						end

						return false
					end
					local function isNearBodyRepel()
						for _, child in ipairs(workspace.Effects:GetChildren()) do
							if child.Name == "BodyRepel" then
								for _, descendant in ipairs(child:GetDescendants()) do
									if descendant:IsA("BasePart") and (descendant.Position - Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 6 then
										return true
									end
								end
							end
						end

						return false
					end

					local Movement = game:GetService("ReplicatedStorage").Animations.Misc.Movement

					local function isTargetSideDashing()
						for _, v in ipairs(lockedTargetChar.Humanoid:GetPlayingAnimationTracks()) do
							if not v.Animation then
								continue
							end

							if v.Animation.AnimationId == Movement.DashRight.AnimationId or v.Animation.AnimationId == Movement.DashLeft.AnimationId then
								return true
							end
						end

						return false
					end
					local function getTargetDashDir()
						for _, v in ipairs(lockedTargetChar.Humanoid:GetPlayingAnimationTracks()) do
							if not v.Animation then
								continue
							end

							if v.Animation.AnimationId == Movement.DashRight.AnimationId then
								return "Right"
							end

							if v.Animation.AnimationId == Movement.DashLeft.AnimationId then
								return "Left"
							end
						end

						return nil
					end

					if table.find(LockOnMethod, "Camera") then
						UserSettings().GameSettings.RotationType = Enum.RotationType.CameraRelative
						game:GetService("UserInputService").MouseBehavior = Enum.MouseBehavior.LockCenter

						local baseCamOffset = (game:GetService("UserInputService").TouchEnabled and Vector3.new(2, 0.75, 0) or Vector3.new(1.75, 0, 0)) * game.Players.LocalPlayer.Character:GetScale()
						local Humanoid = game.Players.LocalPlayer.Character.Humanoid
						local camOffsetDelta = game.Players.LocalPlayer.Character.Humanoid.CameraOffset - baseCamOffset
						local camOffsetRef = camOffsetDelta
						local Lerp = camOffsetDelta.Lerp

						Humanoid.CameraOffset = baseCamOffset + Lerp(camOffsetRef, (game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame + game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame.UpVector * 1.5):PointToObjectSpace(game.Players.LocalPlayer.Character.Head.Position), game.Players.LocalPlayer.Character:GetAttribute("Ragdoll") and 1 or 0.5)

						local Position = Camera.CFrame.Position

						if HumanoidRootPart and HumanoidRootPart2 and isTargetSideDashing() and (HumanoidRootPart2.Position - HumanoidRootPart.Position).Magnitude <= 6 then
							Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Position, Position + CFrame.Angles(0, math.rad(getTargetDashDir() == "Right" and 75 or -75), 0) * Vector3.new(-HumanoidRootPart2.CFrame.LookVector.X, 0, -HumanoidRootPart2.CFrame.LookVector.Z).Unit), 1.3) - Camera.CFrame.Position + Position
						else
							Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Position, HumanoidRootPart2.Position + Camera.CFrame.RightVector * 1.75), 0.9) - Camera.CFrame.Position + Position
						end
					end

					LockTarget.Adornee = lockedTargetChar.HumanoidRootPart
					LockTarget.Enabled = true

					if not table.find(LockOnMethod, "Character") or isNearBodyRepel() or getgenv().ShutUp then
						return
					end

					local ok = not HumanoidRootPart or not HumanoidRootPart2 or not table.find(LockOnMethod, "Character") or not (not HumanoidRootPart:FindFirstChild("GrabWeld") and not isTargetWeldedToMe(lockedTargetChar))

					if not ok then
						ok = game.Players.LocalPlayer.Character.Info:FindFirstChild("Knockback")
					end

					local ok2 = ok

					if not ok2 then
						ok2 = game.Players.LocalPlayer.Character.HumanoidRootPart:FindFirstChild("BodyGyro")
					end

					if ok2 then
						if not game.Players.LocalPlayer.Character.Info:FindFirstChild("Knockback") then
							Players.LocalPlayer.Character.Humanoid.AutoRotate = true
						end
					else
						Players.LocalPlayer.Character.Humanoid.AutoRotate = false

						if isTargetSideDashing() and (HumanoidRootPart2.Position - HumanoidRootPart.Position).Magnitude <= 6 then
							HumanoidRootPart.CFrame = HumanoidRootPart.CFrame:Lerp(CFrame.lookAt(HumanoidRootPart.Position, HumanoidRootPart.Position + CFrame.Angles(0, math.rad(getTargetDashDir() == "Right" and 75 or -75), 0) * Vector3.new(-HumanoidRootPart2.CFrame.LookVector.X, 0, -HumanoidRootPart2.CFrame.LookVector.Z).Unit), 0.7)
						else
							HumanoidRootPart.CFrame = CFrame.lookAt(HumanoidRootPart.Position, Vector3.new(HumanoidRootPart2.Position.X, HumanoidRootPart.Position.Y, HumanoidRootPart2.Position.Z))
						end
					end

					return
				end
			end

			clearLockOn()
		end)
	end

	Main:AddDropdown("Auto Lock On When You", {
		"Block",
		"Get Hit"
	}, function(autoLockMethods)
		AutoLockOnMethod = autoLockMethods
	end, true, { "Block" })

	local processedHitGlows = {}

	Main:AddToggle("Auto Lock On", false, function(autoLockEnabled)
		if autoLockEnabled then
			game:GetService("RunService"):BindToRenderStep("Auto-LockOn", 0, function()
				for _, child in pairs(workspace.Effects:GetChildren()) do
					if child.Name == "HitGlow" and table.find(AutoLockOnMethod, "Get Hit") and not processedHitGlows[child] then
						for _, child2 in pairs(child:GetChildren()) do
							for _, child3 in pairs(child2:GetChildren()) do
								if child3:IsA("Weld") and (child3.Part0 == game.Players.LocalPlayer.Character.Torso or child3.Part1 == game.Players.LocalPlayer.Character.Torso) then
									processedHitGlows[child] = true

									if lockOnEnabled and not isLockedOn then
										local frontTargetOnHit = findClosestInFront()

										isLockedOn = true
										lockedTargetChar = frontTargetOnHit
										enableLockOnRenderLoop()
									end
								end
							end
						end
					end
				end

				for k in pairs(processedHitGlows) do
					if not k.Parent then
						processedHitGlows[k] = nil
					end
				end

				if table.find(AutoLockOnMethod, "Block") then
					if game.Players.LocalPlayer.Character.HumanoidRootPart:FindFirstChild("BlockHit") and lockOnEnabled and not isLockedOn then
						local frontTargetOnBlock = findClosestInFront()

						isLockedOn = true
						lockedTargetChar = frontTargetOnBlock
						enableLockOnRenderLoop()
					end
				end
			end)
		else
			game:GetService("RunService"):UnbindFromRenderStep("Auto-LockOn")
		end
	end)
	Main:AddDropdown("Lock On Method", {
		"Camera",
		"Character"
	}, function(lockMethods)
		LockOnMethod = lockMethods
	end, true, { "Camera" })
	Main:AddToggle("Lock On", false, function(lockToggleOn)
		lockOnEnabled = lockToggleOn

		if not lockOnEnabled then
			clearLockOn()

			if mobileBtns.LockOn then
				mobileBtns.LockOn.Visible = false
			end
		elseif mobileBtns.LockOn then
			mobileBtns.LockOn.Visible = true
		else
			local function toggleLockOn()
				if isLockedOn then
					clearLockOn()
				else
					local foundTarget = findClosestOnScreen()

					if foundTarget then
						UserSettings().GameSettings.RotationType = Enum.RotationType.CameraRelative
						isLockedOn = true
						lockedTargetChar = foundTarget
						enableLockOnRenderLoop()
					end
				end
			end

			createMobileButton("LockOn", "rbxassetid://11738355467", toggleLockOn, UDim2.new(-0.7, 0, -2.4, 0)).Visible = true
		end
	end)
	Main:AddKeybind("Lock On Keybind", Enum.KeyCode.F, function()
		if not lockOnEnabled then
			return
		end

		if isLockedOn then
			clearLockOn()
		else
			local foundTargetKeybind = findClosestOnScreen()

			if foundTargetKeybind then
				UserSettings().GameSettings.RotationType = Enum.RotationType.CameraRelative
				isLockedOn = true
				lockedTargetChar = foundTargetKeybind
				enableLockOnRenderLoop()
			end
		end
	end)
	getgenv().Size = 40

	local SphereHitbox

	Main:AddToggle("Hitbox (Only Works On Some Movements)", false, function(hitboxEnabled)
		local HitboxController = require(game.Players.LocalPlayer.PlayerScripts.Controllers.Combat.HitboxController)

		if hitboxEnabled then
			if not SphereHitbox then
				SphereHitbox = HitboxController.SphereHitbox
			end

			HitboxController.SphereHitbox = function(hbSelf, hbOrigin, hbData)
				return SphereHitbox(hbSelf, hbOrigin, hbData, getgenv().Size)
			end
		elseif SphereHitbox then
			HitboxController.SphereHitbox = SphereHitbox
		end
	end)
	Main:AddSlider("Hitbox size", 1, 40, 40, function(hitboxSize)
		local genv = getgenv()

		genv.Size = hitboxSize
	end)
    do
        local Players = game:GetService("Players")
        local RS      = game:GetService("ReplicatedStorage")
        local lp      = Players.LocalPlayer
        local Knit    = require(RS:WaitForChild("Knit"):WaitForChild("Knit"))

        local hc
        pcall(function() hc = Knit.GetController("HitboxController") end)

        local H = getgenv().__HB or {}
        getgenv().__HB = H
        H.lock      = H.lock      or false
        H.range     = H.range     or 60
        H.players   = (H.players ~= nil) and H.players or true
        H.dummies   = (H.dummies ~= nil) and H.dummies or true
        H.hits      = H.hits      or 0

        local function char() return lp.Character end

        local function nearestTarget(maxD)
            local c = char(); if not c then return nil end
            local hrp = c:FindFirstChild("HumanoidRootPart"); if not hrp then return nil end
            local best, bestD = nil, maxD
            if H.players then
                for _, v in ipairs(Players:GetPlayers()) do
                    if v ~= lp and v.Character and not v.Character:GetAttribute("Dead") then
                        local h2  = v.Character:FindFirstChild("HumanoidRootPart")
                        local hum = v.Character:FindFirstChildOfClass("Humanoid")
                        if h2 and hum and hum.Health > 0 then
                            local d = (h2.Position - hrp.Position).Magnitude
                            if d < bestD then bestD, best = d, h2 end
                        end
                    end
                end
            end
            local chars = workspace:FindFirstChild("Characters")
            if chars then
                for _, m in ipairs(chars:GetChildren()) do
                    if m ~= c and not m:GetAttribute("Dead") then
                        local isDummy = Players:GetPlayerFromCharacter(m) == nil
                        if (isDummy and H.dummies) or (not isDummy and H.players) then
                            local h2  = m:FindFirstChild("HumanoidRootPart")
                            local hum = m:FindFirstChildOfClass("Humanoid")
                            if h2 and hum and hum.Health > 0 then
                                local d = (h2.Position - hrp.Position).Magnitude
                                if d < bestD then bestD, best = d, h2 end
                            end
                        end
                    end
                end
            end
            return best
        end

        if hc and not getgenv().__HB_HOOKED then
            getgenv().__HB_HOOKED = true
            local orig = hc.SphereHitbox
            getgenv().__HB_ORIG = orig
            hc.SphereHitbox = function(self, ch, offset, diameter, ...)
                if H.lock and ch and ch == lp.Character and typeof(offset) == "CFrame" then
                    local hrp = ch:FindFirstChild("HumanoidRootPart")
                    local t = nearestTarget(H.range)
                    if hrp and t and t.Parent then
                        H.hits += 1
                        local newOffset = hrp.CFrame:Inverse() * CFrame.new(t.Position)
                        return orig(self, ch, newOffset, diameter, ...)
                    end
                end
                return orig(self, ch, offset, diameter, ...)
            end
        end
        Main:AddToggle("Lock Hitbox To Target (Only Works On Some Movements)", false, function(on) H.lock = on end)
        Main:AddSlider("Hitbox Lock Range", 20, 150, H.range, function(v) H.range = v end)
        Main:AddToggle("Lock Onto Players", true, function(on) H.players = on end)
        Main:AddToggle("Lock Onto Dummies", true, function(on) H.dummies = on end)
    end
	Auto:AddSection("Auto Block/Counter")
	getgenv().CFrameStare = false
	getgenv().AutoBlockRange = 15
	getgenv().AutoCounterRange = 15
	getgenv().AutoBlockTargetOnly = false
	getgenv().autopunish = false

	local AnimSets = {
		BlockAnimations = {},
		MeleeAnimations = {},
		AllMeleeAnimations = {},
		CounterAnimations = {},
		BlockDisableAnimations = {}
	}
	local AnimationId
	local AnimationId2
	local Animations = game:GetService("ReplicatedStorage").Animations
	local Misc = Animations.Misc

	for _, descendant in ipairs(Animations:GetDescendants()) do
		if descendant:IsA("Animation") then
			if descendant.Name == "CursedStrike" then
				AnimationId = descendant.AnimationId
			elseif descendant.Name == "RoughEnergy" then
				AnimationId2 = descendant.AnimationId
			end

			local lowerAnimName = string.lower(descendant.Name)
			local AnimationId3 = descendant.AnimationId

			if not descendant:IsDescendantOf(Misc) and not string.find(lowerAnimName, "idle") and not string.find(lowerAnimName, "hit") and (not string.find(lowerAnimName, "melee") or descendant.Name == "Melee4") and not string.find(lowerAnimName, "counter") and not string.find(lowerAnimName, "dodge") and not string.find(lowerAnimName, "divergent") and not string.find(lowerAnimName, "clap") and not string.find(lowerAnimName, "radiobreak") and not string.find(lowerAnimName, "stabilizetarget") and not string.find(lowerAnimName, "backstab") and not string.find(lowerAnimName, "taunt") then
				if not table.find({
					"Ultimate",
					"UltimateEnchain",
					"DomainWarn",
					"DomainWarn2",
					"DivineDog",
					"ManjiKick",
					"Down",
					"LapseBlueMaximum",
					"ReversalRedMaximum",
					"ShortVoid",
					"InfiniteVoid",
					"HollowPurple",
					"RapidPunches",
					"SlaughterDemon",
					"MalevolentShrine",
					"FlameArrow",
					"Rush",
					"Cleave",
					"RushHit",
					"Instincts",
					"Convergence",
					"Supernova",
					"SupernovaCounter",
					"PlasmaWave",
					"WingKing",
					"WingKingVictim",
					"IdleDeath",
					"Counter",
					"LuckyRushdown",
					"OverLuck",
					"EnergySurge",
					"Rhythm",
					"Shadow",
					"Nue",
					"ShadowSwarm",
					"MahoragaUse",
					"MahoragaSummon",
					"ShadowSwarmHit",
					"ShadowSwarm1",
					"ShadowSwarm2",
					"ShadowSwarmRun",
					"GreatSerpent",
					"MaxElephant",
					"TakeDown",
					"WorldSlash",
					"GroundPitch",
					"Adaption",
					"DivinePummel",
					"Stockpile",
					"SelfPerfection",
					"BodyRepel",
					"IdleTransfig",
					"WideStrike",
					"FaceBlitz",
					"WideStrikeHit",
					"CrushingRushdownHit",
					"HeartPiercer",
					"DrillSplit",
					"HeadSplitter",
					"Arms",
					"Flight",
					"HeadSplitterHit",
					"BruteForce",
					"SlidePose",
					"ElbowDrop",
					"UltimateSummon",
					"IdolDebut",
					"ClimaxJump",
					"Homerun",
					"Littering",
					"PianoDrop",
					"Discard",
					"Coupon",
					"ClimaxJumpHit",
					"Dreams",
					"TakadaJoint",
					"Brothers",
					"Summon",
					"JusticeServed",
					"JusticeServedHit",
					"Execution",
					"FinalJudgement",
					"FinalJudgementHit",
					"ExecutionHit1",
					"ExecutionHit2",
					"ExecutionHit3",
					"Verdict",
					"TripleSentence",
					"TripleSentenceHit",
					"Pancake",
					"SecondHelping",
					"TheDessert",
					"WhatAreYouAfter",
					"HadNoIdea",
					"Recovery2",
					"JudgeReach",
					"JudgeReachHit",
					"JudgeReachHit2",
					"MassBreaker",
					"GarudaStab",
					"GarudaStabHit",
					"VeilstepDive",
					"YutaBeam",
					"Sheath",
					"Melee4Victim",
					"DomainWarn1",
					"Domain1",
					"Domain2",
					"RunSlash",
					"Grab",
					"Throw",
					"JacobLadder",
					"JacobLadderTarget",
					"ElbowBeatdown",
					"ElbowBeatdownTarget",
					"ShutUp",
					"ShutUpVictim",
					"UltimateHit",
					"UltimateAfter",
					"BoostOn",
					"BoostOnStart",
					"BoostOnEnd",
					"BoostOnTarget",
					"Bleedout",
					"BleedoutHit",
					"CursoryImpact"
				}, descendant.Name) then
					AnimSets.BlockAnimations[AnimationId3] = true
				end
			end

			if string.find(lowerAnimName, "melee") and descendant.Name ~= "Melee4" then
				AnimSets.MeleeAnimations[AnimationId3] = true
			end

			if string.find(lowerAnimName, "melee") then
				AnimSets.AllMeleeAnimations[AnimationId3] = true
			end

			if not descendant:IsDescendantOf(Misc) and not string.find(lowerAnimName, "idle") and not string.find(lowerAnimName, "hit") and not string.find(lowerAnimName, "counter") then
				if not string.find(lowerAnimName, "dodge") and not string.find(lowerAnimName, "clap") and not string.find(lowerAnimName, "stabilizetarget") and not string.find(lowerAnimName, "backstab") and not string.find(lowerAnimName, "taunt") then
					if not table.find({
						"Ultimate",
						"UltimateEnchain",
						"DomainWarn",
						"DomainWarn2",
						"DivineDog",
						"ManjiKick",
						"LapseBlueMaximum",
						"ReversalRedMaximum",
						"ShortVoid",
						"InfiniteVoid",
						"HollowPurple",
						"SlaughterDemon",
						"MalevolentShrine",
						"FlameArrow",
						"Cleave",
						"RushHit",
						"Instincts",
						"Convergence",
						"Supernova",
						"SupernovaCounter",
						"PlasmaWave",
						"WingKing",
						"WingKingVictim",
						"IdleDeath",
						"Counter",
						"Flight",
						"EnergySurge",
						"Rhythm",
						"Shadow",
						"Nue",
						"ShadowSwarm",
						"MahoragaUse",
						"MahoragaSummon",
						"ShadowSwarmHit",
						"ShadowSwarm1",
						"ShadowSwarm2",
						"ShadowSwarmRun",
						"GreatSerpent",
						"MaxElephant",
						"TakeDown",
						"WorldSlash",
						"GroundPitch",
						"Adaption",
						"DivinePummel",
						"SelfPerfection",
						"BodyRepel",
						"IdleTransfig",
						"WideStrike",
						"FaceBlitz",
						"WideStrikeHit",
						"CrushingRushdownHit",
						"HeartPiercer",
						"DrillSplit",
						"HeadSplitter",
						"HeadSplitterHit",
						"SlidePose",
						"UltimateSummon",
						"IdolDebut",
						"ClimaxJump",
						"ClimaxJumpHit",
						"Dreams",
						"TakadaJoint",
						"Brothers",
						"Summon",
						"Execution",
						"FinalJudgement",
						"FinalJudgementHit",
						"ExecutionHit1",
						"ExecutionHit2",
						"ExecutionHit3",
						"Verdict",
						"TripleSentence",
						"TripleSentenceHit",
						"Pancake",
						"Arms",
						"JudgeReachHit",
						"JudgeReachHit2",
						"Recovery2",
						"MassBreaker",
						"GarudaStabHit",
						"VeilstepDive",
						"YutaBeam",
						"DomainWarn1",
						"Domain1",
						"Domain2",
						"RunSlash",
						"Sheath",
						"Grab",
						"Throw",
						"JacobLadder",
						"JacobLadderTarget",
						"ElbowBeatdown",
						"ElbowBeatdownTarget",
						"ShutUp",
						"ShutUpVictim",
						"Melee4Victim",
						"UltimateHit",
						"UltimateAfter",
						"CursoryImpact",
						"ExtendedSwings"
					}, descendant.Name) then
						AnimSets.CounterAnimations[AnimationId3] = true
					end
				end
			end

			if not table.find({
				"Soulfire",
				"SpikeWrath",
				"ExtendSwing",
				"TwirlingStrikes",
				"Acceleration",
				"LuckyVolley",
				"Despair",
				"SeveringPath",
				"Revolve",
				"FourArmed",
				"Dismantle",
				"DisasterRoot",
				"RootSwarm",
				"SurgingThorns",
				"BudShot",
				"GarageSale",
				"Flock",
				"ImpetusUpdraft",
				"Circling",
				"GlidingFlight",
				"BirdControl",
				"Unsatisfied"
			}, descendant.Name) then
				if descendant ~= game:GetService("ReplicatedStorage").Animations.Hiromi.Melee.Melee2 then
					continue
				end
			end

			AnimSets.BlockDisableAnimations[AnimationId3] = true
		end
	end

	local activeBlockTargets = {}
	local activeCounterTargets = {}
	local lastMeleeTimestamps = {}
	local feintBlockActive = false
	local totalityBlockActive = false
	local bulletBlockActive = false
	local trackedBullets
	local lastBlockHitTime = 0
	local counterCooldown = 0.4
	local Bullets = workspace:WaitForChild("Bullets")
	local cachedPlayers = {}

	local function refreshPlayerList()
		cachedPlayers = Players:GetPlayers()
	end

	local humanoidAnimTracks = {}
	local humanoidAnimConns = {}

	local function trackCharacterAnims(character)
		if not character then
			return
		end

		local Humanoid = character:FindFirstChildOfClass("Humanoid")
		local Animator, trackMap

		if Humanoid then
			Animator = Humanoid:FindFirstChildOfClass("Animator")

			if Animator then
				trackMap = {}
				humanoidAnimTracks[Humanoid] = trackMap
				humanoidAnimConns[Humanoid] = Animator.AnimationPlayed:Connect(function(animTrack)
					trackMap[animTrack] = true
				end)

				for _, v in ipairs(Animator:GetPlayingAnimationTracks()) do
					trackMap[v] = true
				end

				return
			end

			Animator = Humanoid:WaitForChild("Animator", 5)

			if not Animator then
				return
			end
		else
			Humanoid = character:WaitForChild("Humanoid", 5)

			if not Humanoid then
				return
			end

			Animator = Humanoid:FindFirstChildOfClass("Animator")

			if Animator then
				trackMap = {}
				humanoidAnimTracks[Humanoid] = trackMap
				humanoidAnimConns[Humanoid] = Animator.AnimationPlayed:Connect(function(animTrack)
					trackMap[animTrack] = true
				end)

				for _, v in ipairs(Animator:GetPlayingAnimationTracks()) do
					trackMap[v] = true
				end

				return
			end

			Animator = Humanoid:WaitForChild("Animator", 5)

			if not Animator then
				return
			end
		end

		trackMap = {}
		humanoidAnimTracks[Humanoid] = trackMap
		humanoidAnimConns[Humanoid] = Animator.AnimationPlayed:Connect(function(animTrack)
			trackMap[animTrack] = true
		end)

		for _, v in ipairs(Animator:GetPlayingAnimationTracks()) do
			trackMap[v] = true
		end
	end
	local function untrackCharacterAnims(character)
		local Humanoid = character:FindFirstChildOfClass("Humanoid")

		if Humanoid then
			humanoidAnimTracks[Humanoid] = nil

			if humanoidAnimConns[Humanoid] then
				humanoidAnimConns[Humanoid]:Disconnect()
				humanoidAnimConns[Humanoid] = nil
			end
		end
	end
	local function bindPlayerAnimTracker(targetPlayerObj)
		trackCharacterAnims(targetPlayerObj.Character)
		targetPlayerObj.CharacterAdded:Connect(trackCharacterAnims)
		targetPlayerObj.CharacterRemoving:Connect(untrackCharacterAnims)
	end

	for _, player in ipairs(Players:GetPlayers()) do
		bindPlayerAnimTracker(player)
	end

	Players.PlayerAdded:Connect(function(player)
		refreshPlayerList()
		bindPlayerAnimTracker(player)
	end)
	Players.PlayerRemoving:Connect(function()
		refreshPlayerList()
	end)
	refreshPlayerList()

	local TBO_BLOCK_EXTRA = {
		["93796567192197"] = true,  -- Yuta.ElbowBeatdown
		["110978068388232"] = true,  -- Gojo.Melee.Chase
		["89582140026963"] = true,  -- Yuta.ResoluteSlash
		["95077220586856"] = true,  -- Yuta.Outburst
		["108418554887656"] = true,  -- Yuta.SecondWind
		["125904281673524"] = true,  -- Yuta.SeveringSwing
		["98920127166691"] = true,  -- Toji.Melee.SSK.Chase
		["88959376775614"] = true,  -- Toji.SSK.Flourish
		["109825612550559"] = true,  -- Toji.SSK.Debilitate
		["118019920016488"] = true,  -- Toji.SSK.Crosscut
		["120904254742916"] = true,  -- Toji.Melee.SSK.Melee1
		["112945900653499"] = true,  -- Toji.Melee.SSK.Melee2
		["122129678566274"] = true,  -- Toji.Melee.SSK.Melee3
		["139479927693015"] = true,  -- Heian.Arms
		["83430571986421"] = true,  -- Kurourushi.FesteringStrikes
		["78636717376287"] = true,  -- Kurourushi.Detach
		["85938446097801"] = true,  -- Kurourushi.Chokehold
		["90695654160865"] = true,  -- Kurourushi.ChokeholdHit
		["105571879949076"] = true,  -- Kurourushi.Melee.Chase
		["116119661056362"] = true,  -- Kurourushi.RoachSwarm
		["104082985552315"] = true,  -- Kurourushi.Reattach
		["105961366724096"] = true,  -- Kurourushi.Melee.Melee1
		["86519781516542"] = true,  -- Kurourushi.Melee.Melee2
		["123591522021548"] = true,  -- Kurourushi.Melee.Melee3
		["124726819047447"] = true,  -- Kurourushi.Melee.Melee4
		["124982438761606"] = true,  -- Misc.Throwable
		["93751660565233"] = true,  -- Kurourushi.EarthenTrance
		["94093535314017"] = true,  -- Kurourushi.Parthenogenesis
		["106224500692893"] = true,  -- Uro.Melee.Chase
		["107852433150124"] = true,  -- Uro.Melee.Melee1
		["80809423999548"] = true,  -- Uro.Melee.Melee2
		["135805825263494"] = true,  -- Uro.Melee.Melee3
		["110958607174992"] = true,  -- Uro.Melee.Melee4
		["105191773344078"] = true,  -- Uro.SkyDistortion
		["84784070267976"] = true,  -- Uro.BlindRage
		["86403201308630"] = true,  -- Uro.Turbulence
		["127457641316758"] = true,  -- Uro.ThinIceBreaker
		["106478217686775"] = true,  -- Reggie.GushingWound
		["80552926761100"] = true,  -- Reggie.Homerun
		["106892235857467"] = true,  -- Reggie.Melee.Melee1
		["93623649598782"] = true,  -- Reggie.Melee.Melee2
		["132615896981226"] = true,  -- Reggie.Littering
		["72249315151281"] = true,  -- Reggie.PoleVault
		["128057999506702"] = true,  -- Reggie.Melee.Melee3
		["76372421343979"] = true,  -- Reggie.Melee.Melee4
		["100515557795491"] = true,  -- Reggie.Discard
		["70619893542373"] = true,  -- Reggie.Drone.DroneStrikeStart
		["86293749971049"] = true,  -- Reggie.PianoDrop
		["108407413391495"] = true,  -- Reggie.GarageSale
		["103659500760745"] = true,  -- Reggie.BluntTrauma
		["84063127664904"] = true,  -- Reggie.Fleche
		["77161050579175"] = true,  -- Reggie.Coupon
		["133042937840159"] = true,  -- Reggie.SpeedCrash
		["84458677375099"] = true,  -- Reggie.Ultimate
		["109787638891072"] = true,  -- Reggie.RoadRage
		["100778093235310"] = true,  -- Reggie.132SquareFootTwoStoryHouse
		["90157434123044"] = true,  -- Reggie.Mayhem
		["132307745371357"] = true,  -- Reggie.BigMoves
		["101079657277587"] = true,  -- Naoya.ProjectionBreaker
		["118607369830566"] = true,  -- Naoya.Bleedout
		["86045680364061"] = true,  -- Naoya.DecisiveStrike
		["119211164876773"] = true,  -- Naoya.CursoryImpact
		["124482056102727"] = true,  -- Naoya (not resolved in RS at capture)
		["101283990868172"] = true,  -- Naoya.Melee.Melee1
		["108708446862011"] = true,  -- Naoya.Melee.Melee2
		["77583711129628"] = true,  -- Naoya.Melee.Melee3
		["73243807139765"] = true,  -- Ryu.GraniteBlast
		["114822879878184"] = true,  -- Ryu.Unsatisfied
		["138826705245289"] = true,  -- Ryu.SecondHelping
		["70394890117813"] = true,  -- Ryu.Appetizer
		["113479860283691"] = true,  -- Ryu.Ultimate
		["136536827155962"] = true,  -- Todo.BruteForce
		["111720035828971"] = true,  -- Todo.PebbleThrow
		["71785780090087"] = true,  -- Todo.PebbleThrowHit
		["84737448668938"] = true,  -- Todo.SwiftKick
		["124120330557927"] = true,  -- Todo.SwiftKickHit
		["115042679536959"] = true,  -- Todo.ElbowDrop
		["91074768993486"] = true,  -- Todo.Clap.Clap2
		["116040503139675"] = true,  -- Todo.Clap.Clap3
		["96327114254575"] = true,  -- Todo.Melee.Melee1
		["107029561762376"] = true,  -- Todo.Melee.Melee2
		["117831239064143"] = true,  -- Todo.Melee.Melee3
		["77323960817460"] = true,  -- Todo.Ultimate
		["127851700400958"] = true,  -- Gojo.Melee.Melee1
		["92966188946988"] = true,  -- Gojo.Melee.Down
		["134243365075812"] = true,  -- Gojo.Melee.Up
		["81210313723714"] = true,  -- Nanami.CleavingWhirlwind
		["100811576955331"] = true,  -- Nanami.BluntCut
		["130957217409359"] = true,  -- Nanami.SeveranceKick
		["84359513001979"] = true,  -- Nanami.Melee.Melee1
		["79436586236026"] = true,  -- Nanami.Melee.Melee2
		["102285403332509"] = true,  -- Nanami.Melee.Melee3
		["108695775669287"] = true,  -- Nanami.Ultimate
		["89891294371787"] = true,  -- Nanami.Interrogate
		["71077954560899"] = true,  -- Nanami.InterrogateHit
		["112843155753457"] = true,  -- Nanami.InterrogateFinalHit
		["122015481201264"] = true,  -- Nanami.Collapse
		["115525391286129"] = true,  -- Hanami.Arm
		["109598602517674"] = true,  -- Hanami.Melee.Melee4
		["113722638806911"] = true,  -- Hanami.RootSwarm
		["92595499555055"] = true,  -- Hanami.SurgingThorns
		["96466374346823"] = true,  -- Hanami.BudShot
		["81953935260783"] = true,  -- Hanami.DefenseResponse
		["95295463826732"] = true,  -- Itadori.Melee.Melee1
		["105077924973072"] = true,  -- Itadori.Melee.Melee2
		["124862357369335"] = true,  -- Itadori.Melee.Melee3
		["110146909061402"] = true,  -- Itadori.MeleeUlt.Melee1
		["123414935051274"] = true,  -- Itadori.MeleeUlt.Melee2
		["108636011034323"] = true,  -- Itadori.MeleeUlt.Melee3
		["82987093810211"] = true,  -- Itadori.ManjiKick
		["100131148300498"] = true,  -- Itadori.ManjiKickHit
		["112577421904593"] = true,  -- Itadori.Ultimate
		["81633998750531"] = true,  -- Itadori.UltimateEnchain
		["125129631010293"] = true,  -- Itadori.RushHit
		["127402740019290"] = true,  -- Itadori.CursedStrikeHit
		-- --- Haruta ("Lucky Coward"): full attacker set ---
		["100040983719699"] = true,  -- Haruta.Melee.Down
		["101681158700275"] = true,  -- Haruta.Melee.Melee4
		["102053631728986"] = true,  -- Haruta.Trip
		["103960582499076"] = true,  -- Haruta.Hand.AnkleCutter
		["106282708121342"] = true,  -- Haruta.Melee.Melee3
		["108865650924154"] = true,  -- Haruta.DirtyPlay
		["113963875117859"] = true,  -- Haruta.Melee.Melee2
		["115616081167949"] = true,  -- Haruta.SwordJump
		["118076716434659"] = true,  -- Haruta.SwordCatch
		["118326207788271"] = true,  -- Haruta.Hand.Jawbreaker
		["118483280891531"] = true,  -- Haruta.BackstabFinisher
		["119152716475706"] = true,  -- Haruta.Melee.Up
		["120914276661831"] = true,  -- Haruta.Ambush
		["122074769949629"] = true,  -- Haruta.Melee.MeleeChase
		["133303451091615"] = true,  -- Haruta.Backstab
		["133447840605824"] = true,  -- Haruta.Melee.Melee1
		["134917827147266"] = true,  -- Haruta.Melee.SwordChase
		["76957377224584"] = true,   -- Haruta.CheapShot
		["78453184359132"] = true,   -- Haruta.Hand.Spin
		["93028763593631"] = true,   -- Haruta.Hand.HighTime
		["95494223368246"] = true,   -- Haruta.Stinger
	}
	local TBO_BLOCK_NEVER = {
		["74462027106510"] = true,   -- Toji.Stance.ISOHEquip
		["125437008238571"] = true,  -- Toji.Stance.COATMEquip
		["100918353495595"] = true,  -- Toji.Stance.COATMIdle
		["87794951519046"] = true,   -- Toji.Stance.SSKEquip
		["125564438857083"] = true,  -- Toji.Stance.SSKUnequip
		["100164832424643"] = true,  -- Toji.Stance.ISOHUnequip
		["89050244840723"] = true,   -- Toji.Stance.COATMUnequip
		["74796481783462"] = true,   -- Toji.Stance.SSKAerial
		["132793128392678"] = true,  -- Toji.Stance.ISOHAerial
	}
	do
		local ok, anims = pcall(function() return game:GetService("ReplicatedStorage"):FindFirstChild("Animations") end)
		if ok and anims then
			for _, d in ipairs(anims:GetDescendants()) do
				if d:IsA("Animation") and string.find(string.lower(d.Name), "equip", 1, true) then
					local nm = tostring(d.AnimationId):match("%d+")
					if nm then TBO_BLOCK_NEVER[nm] = true end
				end
			end
		end
	end
	do
		for fullId in pairs(AnimSets.BlockAnimations) do
			local num = tostring(fullId):match("%d+")
			if num and not TBO_BLOCK_EXTRA[num] then
				TBO_BLOCK_EXTRA[num] = true
			end
		end
	end
	RunService.Heartbeat:Connect(function()
		if not (getgenv().AutoBlock or getgenv().AutoCounter or getgenv().autopunish) then
			return
		end

		local q = workspace:FindFirstChild("Effects") and workspace.Effects:FindFirstChild("Totality")
		local m = q and q:FindFirstChild("Target") and q.Target.Value
		local q = (tick() - lastBlockHitTime) < counterCooldown

		if getgenv().AutoBlock and m == Players.LocalPlayer.Character then
			if not totalityBlockActive then
				totalityBlockActive = true
				Services.BlockService.RE.Activated:FireServer()
			end
		elseif totalityBlockActive then
			totalityBlockActive = false
			Services.BlockService.RE.Deactivated:FireServer()
		end

		if getgenv().AutoBlock or getgenv().AutoCounter then
			local y = {}

			for U, U in ipairs(Bullets:GetChildren()) do
				if U:IsA("BasePart") then
					local E = (U.Name == "Reserve") and 30 or 50

					if U.Name ~= "ArrowProjectile" and U.Name ~= "PurpleProjectile" then
						local m = Players.LocalPlayer.Character.HumanoidRootPart.Position - U.Position

						if m.Magnitude <= E and U.CFrame.LookVector:Dot(m.Unit) > 0.98 then
							table.insert(y, U)
						end
					end
				end
			end

			if #y > 1 then
				if not bulletBlockActive then
					bulletBlockActive = true
					trackedBullets = y

					if getgenv().AutoBlock then
						Services.BlockService.RE.Activated:FireServer()
					end

					if getgenv().AutoCounter and Players.LocalPlayer.Character.Info:FindFirstChild("Sword") then
						Services.BlockService.RE.Activated:FireServer()
					end

					Services.OutBurstService.RE.Activated:FireServer(Players.LocalPlayer.Character.Moveset:FindFirstChild("Outburst"))
				end

				local E = true

				for U, U in ipairs(trackedBullets) do
					if U then
						E = false

						break
					end
				end

				if E then
					Services.BlockService.RE.Deactivated:FireServer()
					bulletBlockActive = false
					trackedBullets = nil
				end
			elseif #y == 1 then
				local E = y[1]

				if not bulletBlockActive then
					bulletBlockActive = true
					trackedBullets = E

					if getgenv().AutoBlock then
						Services.BlockService.RE.Activated:FireServer()
					end

					if getgenv().AutoCounter then
						if Players.LocalPlayer.Character.Moveset:FindFirstChild("Manji Kick") then
							Services.ManjiKickService.RE.Activated:FireServer(Players.LocalPlayer.Character.Moveset:FindFirstChild("Manji Kick"))
						end

						if Players.LocalPlayer.Character.Moveset:FindFirstChild("Head Splitter") then
							Services.HeadSplitterService.RE.Activated:FireServer(Players.LocalPlayer.Character.Moveset:FindFirstChild("Head Splitter"))
						end

						if Players.LocalPlayer.Character.Moveset:FindFirstChild("Eye Catching") then
							Services.EyeCatchService.RE.Activated:FireServer(Players.LocalPlayer.Character.Moveset:FindFirstChild("Eye Catching"))
						end

						if Players.LocalPlayer.Character.Moveset:FindFirstChild("Adaptation") then
							Services.AdaptationService.RE.Activated:FireServer(Players.LocalPlayer.Character.Moveset:FindFirstChild("Adaptation"))
						end

						Services.OutburstService.RE.Activated:FireServer(Players.LocalPlayer.Character.Moveset:FindFirstChild("Outburst"))
					end

					if getgenv().AutoCounter and Players.LocalPlayer.Character:FindFirstChild("Info") and Players.LocalPlayer.Character.Info:FindFirstChild("Sword") then
						Services.BlockService.RE.Activated:FireServer()
					end
				end

				if Players.LocalPlayer.Character:FindFirstChild("BlockHit") or not E then
					Services.BlockService.RE.Deactivated:FireServer()
					bulletBlockActive = false
					trackedBullets = nil
				end
			else
				if bulletBlockActive then
					Services.BlockService.RE.Deactivated:FireServer()
					bulletBlockActive = false
					trackedBullets = nil
				end
			end
		end

		for r, r in ipairs(cachedPlayers) do
			if r ~= Players.LocalPlayer and r.Character and r.Character:FindFirstChild("HumanoidRootPart") then
				local y = r.Character:FindFirstChildOfClass("Humanoid")
				local E = (r.Character.HumanoidRootPart.Position - Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
				local U = y.FloorMaterial == Enum.Material.Air

				if E > 30 then
					continue
				end

				if getgenv().LockedOnPlayersOnly then
					local v = LockTarget and LockTarget.Adornee

					if not v or not r.Character or r.Character:FindFirstChild("HumanoidRootPart") ~= v then
						continue
					end
				end

				local _, v, f, m, L = false, false, false, false, false
				local s = humanoidAnimTracks[y]

				if s then
					for Q in next, s do
						if not Q.IsPlaying then
							s[Q] = nil

							continue
						end

						local y = (Q.TimePosition / Q.Length < math.clamp(1 - Players.LocalPlayer:GetNetworkPing(), 0, 1))
						local s = Q.Animation.AnimationId

						local _num = tostring(s):match("%d+")
						local _isBlk = AnimSets.BlockAnimations[s] or (_num ~= nil and TBO_BLOCK_EXTRA[_num] == true)
						if _isBlk and _num ~= nil and TBO_BLOCK_NEVER[_num] then _isBlk = false end
						if _isBlk then
							if s == AnimationId then
								if not U then
									_ = y
								end
							elseif s == AnimationId2 then
								if U then
									_ = y
								end
							else
								_ = y
							end
						end

						if AnimSets.MeleeAnimations[s] then
							lastMeleeTimestamps[r] = tick()
						end

						if lastMeleeTimestamps[r] and tick() - lastMeleeTimestamps[r] <= 0.25 then
							v = true
						end

						if AnimSets.AllMeleeAnimations[s] then
							f = true
						end

						if AnimSets.CounterAnimations[s] and y then
							m = true
						end

						if AnimSets.BlockDisableAnimations[s] then
							L = true
						end
					end
				end

				if ((activeBlockTargets[r]) or (getgenv().autopunish and not getgenv().AutoBlock)) and Players.LocalPlayer.Character.HumanoidRootPart:FindFirstChild("BlockHit") and not L and not r.Character.HumanoidRootPart:FindFirstChild("GrabWeld") then
					lastBlockHitTime = tick()

					if not getgenv().autopunish then
						Services.BlockService.RE.Deactivated:FireServer()
					end

					if getgenv().autopunish and E <= 11 then
						Services.BlockService.RE.Deactivated:FireServer()

						local a = Players.LocalPlayer.Character:GetAttribute("Moveset")

						if a == "Mahoraga" then
							Services.MahoragaService.RE.Activated:FireServer(false)
						else
							Services[a .. "Service"].RE.Activated:FireServer(false)
						end
					end
				end

				local a = getgenv().AutoCounter and E <= getgenv().AutoCounterRange and m and r.Character:GetAttribute("Ragdoll") == 0 and r.Character.HumanoidRootPart.CFrame.LookVector:Dot((Players.LocalPlayer.Character.HumanoidRootPart.Position - r.Character.HumanoidRootPart.Position).Unit) > 0.7
				local N = (getgenv().AutoBlock or getgenv().autopunish) and E <= getgenv().AutoBlockRange and (_ or v) and r.Character:GetAttribute("Ragdoll") == 0 and (not getgenv().AutoBlockTargetOnly or E <= 18 or r.Character.HumanoidRootPart.CFrame.LookVector:Dot((Players.LocalPlayer.Character.HumanoidRootPart.Position - r.Character.HumanoidRootPart.Position).Unit) > 0.4)
				local Q = Players.LocalPlayer.Character:GetAttribute("Makora") == 2

				if a and not activeCounterTargets[r] and not q then
					activeCounterTargets[r] = true

					if not (Players.LocalPlayer.Character.SetAssets:FindFirstChild("Convergence") or Players.LocalPlayer.Character.HumanoidRootPart:FindFirstChild("JackpotAura")) then
						Services.HakariService.RE.RightActivated:FireServer()
						Services.SupernovaService.RE.Activated:FireServer(Players.LocalPlayer.Character.Moveset:FindFirstChild("Supernova"))
					end

					Services.ManjiKickService.RE.Activated:FireServer(Players.LocalPlayer.Character.Moveset:FindFirstChild("Manji Kick"))
					Services.HeadSplitterService.RE.Activated:FireServer(Players.LocalPlayer.Character.Moveset:FindFirstChild("Head Splitter"))

					if Players.LocalPlayer:GetAttribute("Ultimate") == 100 then
						Services.NaoyaService.RE.Ultimate:FireServer()
						Services.CharlesService.RE.Ultimate:FireServer()
					else
						Services.EyeCatchService.RE.Activated:FireServer(Players.LocalPlayer.Character.Moveset:FindFirstChild("Eye Catching"))
					end

					Services.AdaptationService.RE.Activated:FireServer(Players.LocalPlayer.Character.Moveset:FindFirstChild("Adaptation"))

					if Q then
						Services.MahoragaService.RE.Activated:FireServer(false)
					end

					if Players.LocalPlayer.Character.Info:FindFirstChild("Sword") then
						if not f then
							task.wait(0.155)
						end

						Services.BlockService.RE.Activated:FireServer()
						task.wait()
						Services.BlockService.RE.Deactivated:FireServer()
					end
				elseif not a and activeCounterTargets[r] then
					activeCounterTargets[r] = nil
				end

				if getgenv().AutoBlock and N and not Q and not Players.LocalPlayer.Character.Info:FindFirstChild("Sword") and not activeBlockTargets[r] then
					activeBlockTargets[r] = true
					Services.BlockService.RE.Activated:FireServer()
				elseif (not N or not getgenv().AutoBlock) and activeBlockTargets[r] then
					activeBlockTargets[r] = nil
					Services.BlockService.RE.Deactivated:FireServer()
				end

				local q = Players.LocalPlayer.Character.HumanoidRootPart:FindFirstChild("Feint")

				local function a(N)
					local r = N:FindFirstChild("Ring")

					if not r or not r:IsA("ParticleEmitter") then
						return false
					end

					for N, N in ipairs(r.Color.Keypoints) do
						if N.Value.R >= 0.9 and N.Value.G >= 0.9 and N.Value.B >= 0.9 then
							return true
						end
					end

					return false
				end
				local function N(r)
					local Q = r:FindFirstChild("Ring")

					if not Q or not Q:IsA("ParticleEmitter") then
						return false
					end

					for r, r in ipairs(Q.Color.Keypoints) do
						for Q, Q in ipairs({ 0, 0.333333, 0.666667, 1 }) do
							if math.abs(r.Value.R - Q) < 0.01 or math.abs(r.Value.G - Q) < 0.01 or math.abs(r.Value.B - Q) < 0.01 then
								return true
							end
						end
					end

					return false
				end

				if (getgenv().AutoBlock or getgenv().AutoCounter) and q then
					local r = a(q)
					local a = N(q)

					if not feintBlockActive then
						feintBlockActive = true

						if getgenv().AutoCounter and a and not r then
							if not Players.LocalPlayer.Character.SetAssets:FindFirstChild("Convergence") then
								Services.SupernovaService.RE.Activated:FireServer(Players.LocalPlayer.Character.Moveset:FindFirstChild("Supernova"))
							end

							Services.ManjiKickService.RE.Activated:FireServer(Players.LocalPlayer.Character.Moveset:FindFirstChild("Manji Kick"))
							Services.HeadSplitterService.RE.Activated:FireServer(Players.LocalPlayer.Character.Moveset:FindFirstChild("Head Splitter"))
							Services.EyeCatchService.RE.Activated:FireServer(Players.LocalPlayer.Character.Moveset:FindFirstChild("Eye Catching"))
						end

						if getgenv().AutoBlock and not r then
							Services.BlockService.RE.Activated:FireServer()
						end
					end
				else
					if feintBlockActive then
						feintBlockActive = false
						Services.BlockService.RE.Deactivated:FireServer()
					end
				end
			end
		end
	end)

	local autoBlockEnabled = false

	Auto:AddToggleKeybind("Auto Block", false, Enum.KeyCode.K, function(on)
		autoBlockEnabled = on
		getgenv().AutoBlock = on
	end)
	Auto:AddToggle("Auto Punish", false, function(autoPunishOn)
		getgenv().autopunish = autoPunishOn
	end)
	Auto:AddSlider("Auto Block Range", 2, 30, getgenv().AutoBlockRange, function(blockRange)
		getgenv().AutoBlockRange = blockRange
	end)
	Auto:AddToggle("Auto Counter", false, function(autoCounterOn)
		getgenv().AutoCounter = autoCounterOn
	end)
	Auto:AddSlider("Auto Counter Range", 2, 30, getgenv().AutoCounterRange, function(counterRange)
		getgenv().AutoCounterRange = counterRange
	end)
	Auto:AddToggle("Locked On Players Only", false, function(lockedOnlyOn)
		getgenv().LockedOnPlayersOnly = lockedOnlyOn
	end)
	Auto:AddToggle("Only Block Attacker", false, function(p)
		getgenv().AutoBlockTargetOnly = p
	end)
	do
		local RS2 = game:GetService("RunService")
		local LP2 = game:GetService("Players").LocalPlayer
		local PROJ_RADIUS = 40
		local projActive = false
		local function posOf(inst)
			if inst:IsA("BasePart") then return inst.Position end
			local ok, cf = pcall(function() return inst:GetPivot() end)
			if ok then return cf.Position end
			local bp = inst:FindFirstChildWhichIsA("BasePart", true)
			return bp and bp.Position
		end
		RS2.Heartbeat:Connect(function()
			local want = false
			if getgenv().AutoBlock and getgenv().AutoBlockTargetOnly then
				local char = LP2.Character
				local myHRP = char and char:FindFirstChild("HumanoidRootPart")
				local folder = workspace:FindFirstChild("Bullets")
				if myHRP and folder then
					local myName = LP2.Name
					for _, b in ipairs(folder:GetChildren()) do
						if b:GetAttribute("Owner") ~= myName then
							local pos = posOf(b)
							if pos and (myHRP.Position - pos).Magnitude <= PROJ_RADIUS then
								want = true
								break
							end
						end
					end
				end
			end
			if want and not projActive then
				projActive = true
				pcall(function() Services.BlockService.RE.Activated:FireServer() end)
			elseif not want and projActive then
				projActive = false
				pcall(function() Services.BlockService.RE.Deactivated:FireServer() end)
			end
		end)
	end
	Auto:AddSection("Auto Legit")

	if workspace.Map.Core:FindFirstChild("SnowPiles") then
		local connection2

		Auto:AddToggle("Auto Pick Snowball", false, function(autosnow)
			if autosnow then
				connection2 = game:GetService("RunService").Heartbeat:Connect(function()
					teleportHead(workspace.Map.Core.SnowPiles.Snow.CFrame)
					fireproximityprompt(workspace.Map.Core.SnowPiles.Snow:FindFirstChildOfClass("ProximityPrompt"))

					if game.Players.LocalPlayer.Character.SetAssets:FindFirstChild("Snowball") then
					else
					end
				end)
			elseif connection2 then
				connection2:Disconnect()
			end
		end)
	end

	if workspace.Map.Core:FindFirstChild("HalloweenDoors") then
		Auto:AddToggle("Auto Farm Doors", false, function(autoDoorsOn)
			if autoDoorsOn then
				local farmedDoors = {}

				game:GetService("RunService"):BindToRenderStep("Doors", 0, function()
					for _, child in pairs(workspace.Map.Core.HalloweenDoors:GetChildren()) do
						local Door = child:FindFirstChild("Door")

						if Door and Door:IsA("BasePart") then
							local ProximityPrompt = Door.Handle.Attachment:FindFirstChildOfClass("ProximityPrompt")

							if not ProximityPrompt or not ProximityPrompt.Enabled then
								if farmedDoors[child] then
									farmedDoors[child] = nil
								end
							elseif not farmedDoors[child] then
								local connection2 = game:GetService("RunService").Heartbeat:Connect(function()
									teleportHead(Door.CFrame)
								end)

								task.wait(0.8)
								connection2:Disconnect()
								task.wait()
								fireproximityprompt(ProximityPrompt)
								farmedDoors[child] = true
							end
						end
					end
				end)
			else
				game:GetService("RunService"):UnbindFromRenderStep("Doors")
			end
		end)
	end

    do
		getgenv().__TBOP_chainTargets = getgenv().__TBOP_chainTargets or { "Players", "Dummy" }

		local tbopChainLookToken = 0
		local tbopChainLookActive = false
		local tbopSavedRotType = nil

		local function TBOP_hasChainTarget(option)
			local sel = getgenv().__TBOP_chainTargets
			if type(sel) ~= "table" then
				return false
			end
			if sel[option] == true then
				return true
			end
			return table.find(sel, option) ~= nil
		end

		local function TBOP_stopChainLook()
			tbopChainLookToken += 1
			if not tbopChainLookActive then
				return
			end
			tbopChainLookActive = false
			pcall(function()
				RunService:UnbindFromRenderStep("TBOP_ChainLook")
			end)
			if tbopSavedRotType ~= nil and not isLockedOn then
				pcall(function()
					UserSettings().GameSettings.RotationType = tbopSavedRotType
				end)
			end
			tbopSavedRotType = nil
		end

		local function TBOP_startChainLook(targetHRP, track)
			if not (targetHRP and targetHRP.Parent) then
				return
			end
			tbopChainLookToken += 1
			local myToken = tbopChainLookToken
			local startTime = os.clock()

			if not tbopChainLookActive then
				pcall(function()
					tbopSavedRotType = UserSettings().GameSettings.RotationType
				end)
			end
			pcall(function()
				UserSettings().GameSettings.RotationType = Enum.RotationType.CameraRelative
			end)

			tbopChainLookActive = true
			pcall(function()
				RunService:UnbindFromRenderStep("TBOP_ChainLook")
			end)

			RunService:BindToRenderStep("TBOP_ChainLook", Enum.RenderPriority.Camera.Value + 1, function()
				if myToken ~= tbopChainLookToken then
					return
				end
				local targetChar = targetHRP and targetHRP.Parent
				local targetHum = targetChar and targetChar:FindFirstChildOfClass("Humanoid")
				if (os.clock() - startTime) > 0.8
					or (track and not track.IsPlaying)
					or not (targetHRP and targetChar and targetHum and targetHum.Health > 0 and not targetChar:GetAttribute("Dead")) then
					TBOP_stopChainLook()
					return
				end

				local cam = workspace.CurrentCamera
				if cam then
					local camPos = cam.CFrame.Position
					local targetPos = targetHRP.Position
					if (targetPos - camPos).Magnitude > 1 then
						local desired = CFrame.lookAt(camPos, targetPos)
						cam.CFrame = CFrame.new(camPos) * cam.CFrame.Rotation:Lerp(desired.Rotation, 0.85)
					end
				end
			end)
		end

		Auto:AddToggle("Auto BlackFlash Chain", false, function(bfChainOn)
			if bfChainOn then
				_G.BLACKFLASHCHAIN = {}

				local function bindBlackFlashChain(character)
					local connection2 = character:WaitForChild("Humanoid").AnimationPlayed:Connect(function(bfAnimTrack)
						if not bfAnimTrack.Animation then
							return
						end

						local animId = bfAnimTrack.Animation.AnimationId
						if animId ~= "rbxassetid://100962226150441"
							and animId ~= "rbxassetid://95852624447551"
							and animId ~= "rbxassetid://74145636023952"
							and animId ~= "rbxassetid://123171106092050"
							and animId ~= "rbxassetid://110906451704074" then
							return
						end

						local function findNearestChainTarget()
							local HumanoidRootPart = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

							if not HumanoidRootPart then
								return
							end

							local bestTargetHRP
							local maxChainRange = 32 

							if TBOP_hasChainTarget("Players") then
								for _, v in ipairs(game.Players:GetPlayers()) do
									if v ~= game.Players.LocalPlayer and v.Character and not v.Character:GetAttribute("Dead") then
										local HumanoidRootPart2 = v.Character:FindFirstChild("HumanoidRootPart")
										local hum2 = v.Character:FindFirstChildOfClass("Humanoid")
										if HumanoidRootPart2 and hum2 and hum2.Health > 0 then
											local Magnitude = (HumanoidRootPart2.Position - HumanoidRootPart.Position).Magnitude
											if Magnitude < maxChainRange then
												maxChainRange = Magnitude
												bestTargetHRP = HumanoidRootPart2
											end
										end
									end
								end
							end

							if TBOP_hasChainTarget("Dummy") then
								local chars = workspace:FindFirstChild("Characters")
								if chars then
									for _, child in ipairs(chars:GetChildren()) do
										if child ~= game.Players.LocalPlayer.Character
											and Players:GetPlayerFromCharacter(child) == nil
											and string.find(string.lower(child.Name), "dummy", 1, true) ~= nil
											and not child:GetAttribute("Dead")
											and not child:GetAttribute("NoProcess") then
											local HumanoidRootPart2 = child:FindFirstChild("HumanoidRootPart")
											local hum2 = child:FindFirstChildOfClass("Humanoid")
											if HumanoidRootPart2 and hum2 and hum2.Health > 0 then
												local Magnitude = (HumanoidRootPart2.Position - HumanoidRootPart.Position).Magnitude
												if Magnitude < maxChainRange then
													maxChainRange = Magnitude
													bestTargetHRP = HumanoidRootPart2
												end
											end
										end
									end
								end
							end

							return bestTargetHRP
						end

						local myChar = game.Players.LocalPlayer.Character
						local HumanoidRootPart = myChar and myChar:FindFirstChild("HumanoidRootPart")
						local chainTargetHRP = findNearestChainTarget()

						if not chainTargetHRP or not HumanoidRootPart then
							return
						end

						TBOP_startChainLook(chainTargetHRP, bfAnimTrack)

						local deltaToMe = HumanoidRootPart.Position - chainTargetHRP.Position
						local distToTarget = deltaToMe.Magnitude
						local facingDot = distToTarget > 0.05 and chainTargetHRP.CFrame.LookVector:Dot(deltaToMe.Unit) or 0
						local needHop = (facingDot >= -0.6) or (distToTarget > 6.5)

						if needHop then
							if not HumanoidRootPart:FindFirstChild("Feint") then
								getgenv().AutoFeintTiming = getgenv().AutoFeintTiming or 0.24

								local feintConn

								feintConn = game:GetService("RunService").RenderStepped:Connect(function()
									if not bfAnimTrack.IsPlaying or not getgenv().AutoFeint or not HumanoidRootPart.Parent then
										feintConn:Disconnect()
										return
									end

									if getgenv().AutoFeint then
										local TimePosition = bfAnimTrack.TimePosition

										if getgenv().AutoFeintTiming <= TimePosition and chainTargetHRP and chainTargetHRP.Parent then
											local d = HumanoidRootPart.Position - chainTargetHRP.Position
											if d.Magnitude > 0.05 and chainTargetHRP.CFrame.LookVector:Dot(d.Unit) > -0.7 then
												game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("ItadoriService"):WaitForChild("RE"):WaitForChild("RightActivated"):FireServer()
											end
										end
									end
								end)

								local clone = game.ReplicatedStorage.Utils.Misc.SmokeTrail:Clone()

								clone.Parent = workspace.Effects
								clone.CFrame = HumanoidRootPart.CFrame * CFrame.new(0, -3, 0)
								game:GetService("Debris"):AddItem(clone, 1.6)
								clone.Dash.Smoke.Enabled = true
								clone.Dash.Smoke.Rate = 0

								local hit = workspace:Raycast(HumanoidRootPart.Position, Vector3.new(0, -HumanoidRootPart.Size.Y * 1.6, 0), _G.MapParams)

								if hit then
									clone.Position = hit.Position
									clone.Dash.Smoke:Emit(15)
								end

								local Smoke
								local connection3 = game:GetService("RunService").RenderStepped:Connect(function()
									if not (HumanoidRootPart.Parent and clone.Parent) then
										return
									end
									local hit2 = workspace:Raycast(HumanoidRootPart.Position, Vector3.new(0, -HumanoidRootPart.Size.Y * 1.6, 0), _G.MapParams)

									if hit2 then
										clone.Dash.Smoke.Enabled = true
										clone.CFrame = HumanoidRootPart.CFrame + (hit2.Position - HumanoidRootPart.Position)
										clone.Velocity = HumanoidRootPart.Velocity

										if not Smoke then
											Smoke = clone.Smoke
											Smoke.Color = ColorSequence.new(hit2.Instance.Color)
											Smoke.Enabled = true
										elseif Smoke.Color.Keypoints[1].Value ~= hit2.Instance.Color then
											Smoke.Enabled = false
											Smoke = Smoke:Clone()
											Smoke.Color = ColorSequence.new(hit2.Instance.Color)
											Smoke.Enabled = true
											Smoke.Parent = clone
										end
									else
										clone.Dash.Smoke.Enabled = false

										if Smoke then
											Smoke.Enabled = false
										end
									end
								end)

								task.delay(1, function()
									if connection3 then
										connection3:Disconnect()
									end

									if Smoke then
										Smoke.Enabled = false
									end

									if clone.Parent then
										clone.Dash.Smoke.Enabled = false
									end
								end)

								local Sound = Instance.new("Sound", HumanoidRootPart)

								Sound.SoundId = "rbxassetid://3929467229"
								Sound.Volume = 3
								Sound:Play()
								game:GetService("Debris"):AddItem(Sound, 2)
								local _dashSide = (HumanoidRootPart.CFrame.RightVector:Dot((chainTargetHRP.Position - HumanoidRootPart.Position)) >= 0) and "Right" or "Left"
								game.ReplicatedStorage.Knit.Knit.Services.MovementService.RE.Dash:FireServer(_dashSide, true)

								for _, child in ipairs(HumanoidRootPart:GetChildren()) do
									if child:IsA("BodyVelocity") then
										child:Destroy()
									end
								end

								local hopDuration = (_G.ChainMethod == "Hop") and 0.27 or 0.20
								local goalBackOffset = (_G.ChainMethod == "Side") and 5 or 4.5
								local initGoal = (chainTargetHRP.Position - chainTargetHRP.CFrame.LookVector * goalBackOffset) - HumanoidRootPart.Position
								local hopSpeed = math.clamp((initGoal.Magnitude / math.max(hopDuration - 0.03, 0.16)) + 10, 50.5, 115)

								local BodyVelocity = Instance.new("BodyVelocity", HumanoidRootPart)

								BodyVelocity.MaxForce = Vector3.new(100000, 100000, 100000)
								BodyVelocity.P = 100000

								local connection4 = game:GetService("RunService").RenderStepped:Connect(function()
									if not (chainTargetHRP and chainTargetHRP.Parent and HumanoidRootPart.Parent and BodyVelocity.Parent) then
										return
									end
									local goal = (chainTargetHRP.Position - chainTargetHRP.CFrame.LookVector * goalBackOffset) - HumanoidRootPart.Position
									if goal.Magnitude <= 1.2 then
										BodyVelocity.Velocity = Vector3.zero
										return
									end
									if _G.ChainMethod == "Hop" then
										local curDir = BodyVelocity.Velocity.Magnitude > 0.05 and BodyVelocity.Velocity.Unit or goal.Unit
										local lerped = curDir:Lerp(goal.Unit, 0.25)
										BodyVelocity.Velocity = (lerped.Magnitude > 0.05 and lerped.Unit or goal.Unit) * hopSpeed
									elseif _G.ChainMethod == "Side" then
										BodyVelocity.Velocity = goal.Unit * hopSpeed
									end
								end)

								task.delay(hopDuration, function()
									if connection4 then
										connection4:Disconnect()
									end

									if BodyVelocity and BodyVelocity.Parent then
										BodyVelocity:Destroy()
									end
								end)

								return
							end
						end
					end)

					table.insert(_G.BLACKFLASHCHAIN, connection2)
				end

				bindBlackFlashChain(game:GetService("Players").LocalPlayer.Character)
				_G.BLACKFLASHCHAIN_CHARCONN = game:GetService("Players").LocalPlayer.CharacterAdded:Connect(bindBlackFlashChain)
			else
				TBOP_stopChainLook()

				if _G.BLACKFLASHCHAIN then
					for _, v in ipairs(_G.BLACKFLASHCHAIN) do
						if typeof(v) == "Instance" or typeof(v) == "RBXScriptConnection" then
							pcall(function()
								v:Disconnect()
							end)
						end
					end
				end

				if _G.BLACKFLASHCHAIN_CHARCONN then
					pcall(function()
						_G.BLACKFLASHCHAIN_CHARCONN:Disconnect()
					end)
				end
			end
		end)
		Auto:AddDropdown("Chain Method", {
			"Hop",
			"Side"
		}, function(chainMethod)
			_G.ChainMethod = chainMethod
		end, false, "Hop")
		Auto:AddDropdown("Chain Targets", {
			"Players",
			"Dummy"
		}, function(selected)
			getgenv().__TBOP_chainTargets = type(selected) == "table" and selected or {}
		end, true, { "Players", "Dummy" })
        getgenv().__TBOP_chainMode = getgenv().__TBOP_chainMode or "4 Chain"
		Auto:AddDropdown("Auto Trigger Chain Length", { "3 Chain", "4 Chain", "3 BF + M1" }, function(v)
			getgenv().__TBOP_chainMode = v
		end, false, "4 Chain")
		local TBOP_setAutoTrigger
		TBOP_setAutoTrigger = function(onCH)
			getgenv().__TBOP_CH_ON = onCH

			local function cleanupAutoTrigger()
				if _G.BFCHAIN then
					for _, conn in ipairs(_G.BFCHAIN) do
						if typeof(conn) == "RBXScriptConnection" then
							pcall(function() conn:Disconnect() end)
						end
					end
					table.clear(_G.BFCHAIN)
				end
				if _G.BFCHAIN_CC then
					pcall(function() _G.BFCHAIN_CC:Disconnect() end)
					_G.BFCHAIN_CC = nil
				end
			end

			cleanupAutoTrigger()
			if not onCH then
				return
			end

			_G.BFCHAIN = {}

			local Players_at = game:GetService("Players")
			local RS_at = game:GetService("RunService")
			local servicesAt = game:GetService("ReplicatedStorage").Knit.Knit.Services
			local dfRE = servicesAt.DivergentFistService.RE
			local itaRE = servicesAt.ItadoriService.RE

			local TBOP_RAGDOLL_MAX_WAIT      = 3.0
			local TBOP_RAGDOLL_RECOVERY_WAIT = 0.12
			local TBOP_WAIT_FULL_WAKEUP      = false
			local TBOP_TARGET_MAX_RANGE      = 32

			local ITADORI_M1_ANIMS = {
				["rbxassetid://95295463826732"]  = true, -- Melee1
				["rbxassetid://105077924973072"] = true, -- Melee2
				["rbxassetid://124862357369335"] = true, -- Melee3
				["rbxassetid://81630213087988"]  = true, -- Melee4
				["rbxassetid://134243365075812"] = true, -- Up
				["rbxassetid://92966188946988"]  = true, -- Down
			}

			local chainHits = 0
			local lastTriggeredHit = 0
			local lastChainTime = 0
			local cycleToken = 0
			local m1PhaseActive = false
			local m1Count = 0
			local lastTargetChar = nil
			local infoConn = nil
			local animConn = nil

			local function resetChainState()
				cycleToken += 1
				chainHits = 0
				lastTriggeredHit = 0
				lastChainTime = 0
				m1PhaseActive = false
				m1Count = 0
				lastTargetChar = nil
			end

			local function isTargetAliveInRange(char, myHRP)
				if not (char and char.Parent and myHRP and myHRP.Parent) then
					return false
				end
				if char:GetAttribute("Dead") then
					return false
				end
				local hrp = char:FindFirstChild("HumanoidRootPart")
				local hum = char:FindFirstChildOfClass("Humanoid")
				if not (hrp and hrp:IsA("BasePart") and hum and hum.Health > 0) then
					return false
				end
				return (hrp.Position - myHRP.Position).Magnitude <= TBOP_TARGET_MAX_RANGE
			end

			local function getActiveTarget()
				local lp = Players_at.LocalPlayer
				local myChar = lp and lp.Character
				local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
				if not myHRP then
					return nil
				end

				if lastTargetChar and lastTargetChar ~= myChar and isTargetAliveInRange(lastTargetChar, myHRP) then
					return lastTargetChar
				end

				local bestChar = nil
				local bestDist = TBOP_TARGET_MAX_RANGE

				local function consider(ch)
					if not (ch and ch ~= myChar and ch.Parent and not ch:GetAttribute("Dead")) then
						return
					end
					local hrp = ch:FindFirstChild("HumanoidRootPart")
					local hum = ch:FindFirstChildOfClass("Humanoid")
					if not (hrp and hrp:IsA("BasePart") and hum and hum.Health > 0) then
						return
					end
					local d = (hrp.Position - myHRP.Position).Magnitude
					if d < bestDist then
						bestDist = d
						bestChar = ch
					end
				end

				if TBOP_hasChainTarget("Players") then
					for _, plr in ipairs(Players_at:GetPlayers()) do
						if plr ~= lp then
							consider(plr.Character)
						end
					end
				end

				if TBOP_hasChainTarget("Dummy") then
					local chars = workspace:FindFirstChild("Characters")
					if chars then
						for _, ch in ipairs(chars:GetChildren()) do
							if ch ~= myChar
								and Players_at:GetPlayerFromCharacter(ch) == nil
								and string.find(string.lower(ch.Name), "dummy", 1, true) ~= nil
								and not ch:GetAttribute("NoProcess") then
								consider(ch)
							end
						end
					end
				end

				return bestChar
			end

			local function isTargetRagdolled(char)
				if not (char and char.Parent) then
					return false
				end
				local rag = char:GetAttribute("Ragdoll")
				if rag ~= nil and rag ~= 0 and rag ~= false then
					return true
				end
				local hum = char:FindFirstChildOfClass("Humanoid")
				if hum then
					if hum.PlatformStand then
						return true
					end
					local st = hum:GetState()
					if st == Enum.HumanoidStateType.PlatformStanding or st == Enum.HumanoidStateType.Ragdoll then
						return true
					end
				end
				return false
			end

			local function isTargetRecovering(char)
				if isTargetRagdolled(char) then
					return true
				end
				if TBOP_WAIT_FULL_WAKEUP and char and char.Parent then
					local tInfo = char:FindFirstChild("Info")
					if tInfo and tInfo:FindFirstChild("Wakeup") then
						return true
					end
				end
				return false
			end

			local function waitUntilTargetStands(myToken)
				local target = getActiveTarget()
				if not target then
					return true
				end
				if not isTargetRecovering(target) then
					return true
				end

				local wStart = os.clock()
				while getgenv().__TBOP_CH_ON
					and myToken == cycleToken
					and (os.clock() - wStart) < TBOP_RAGDOLL_MAX_WAIT do
					local me = Players_at.LocalPlayer and Players_at.LocalPlayer.Character
					local myHRP = me and me:FindFirstChild("HumanoidRootPart")
					if not (me and myHRP and not me:GetAttribute("Dead")) then
						return false
					end
					if myHRP:FindFirstChild("Feint") then
						return false
					end
					if not isTargetAliveInRange(target, myHRP) then
						return false
					end
					if not isTargetRecovering(target) then
						break
					end
					RS_at.Heartbeat:Wait()
				end

				if not (getgenv().__TBOP_CH_ON and myToken == cycleToken) then
					return false
				end
				if isTargetRecovering(target) then
					return false 
				end

				if TBOP_RAGDOLL_RECOVERY_WAIT > 0 then
					local rStart = os.clock()
					while getgenv().__TBOP_CH_ON
						and myToken == cycleToken
						and (os.clock() - rStart) < TBOP_RAGDOLL_RECOVERY_WAIT do
						RS_at.Heartbeat:Wait()
					end
				end

				local me = Players_at.LocalPlayer and Players_at.LocalPlayer.Character
				local myHRP = me and me:FindFirstChild("HumanoidRootPart")
				if not (getgenv().__TBOP_CH_ON and myToken == cycleToken and me and myHRP and not me:GetAttribute("Dead")) then
					return false
				end
				if myHRP:FindFirstChild("Feint") then
					return false
				end
				if not isTargetAliveInRange(target, myHRP) or isTargetRecovering(target) then
					return false
				end
				return true
			end

			local function runM1AndLoop(myToken)
				local me = Players_at.LocalPlayer and Players_at.LocalPlayer.Character
				local info = me and me:FindFirstChild("Info")
				local moveset = me and me:FindFirstChild("Moveset")
				local move = moveset and moveset:FindFirstChild("Divergent Fist")
				if not (me and info and move) then
					m1PhaseActive = false
					return
				end

				local wFlash = os.clock()
				while getgenv().__TBOP_CH_ON
					and getgenv().__TBOP_chainMode == "3 BF + M1"
					and myToken == cycleToken
					and me.Parent
					and not me:GetAttribute("Dead")
					and info:FindFirstChild("FlashChain")
					and (os.clock() - wFlash) < 1.4 do
					RS_at.Heartbeat:Wait()
				end

				m1Count = 0
				local wM1 = os.clock()
				while getgenv().__TBOP_CH_ON
					and getgenv().__TBOP_chainMode == "3 BF + M1"
					and myToken == cycleToken
					and me.Parent
					and not me:GetAttribute("Dead")
					and m1Count < 2
					and (os.clock() - wM1) < 2.6 do
					local hrp = me:FindFirstChild("HumanoidRootPart")
					if hrp and hrp:FindFirstChild("Feint") then
						resetChainState()
						return
					end
					local tgt = getActiveTarget()
					if tgt and isTargetRagdolled(tgt) then
						break
					end
					if not info:FindFirstChild("Stun") then
						pcall(function()
							itaRE.Activated:FireServer(false)
						end)
					end
					task.wait(0.05)
				end

				if not getgenv().__TBOP_CH_ON
					or getgenv().__TBOP_chainMode ~= "3 BF + M1"
					or myToken ~= cycleToken then
					m1PhaseActive = false
					return
				end

				local wEnd = os.clock()
				while getgenv().__TBOP_CH_ON
					and myToken == cycleToken
					and info.Parent
					and info:FindFirstChild("InSkill")
					and (os.clock() - wEnd) < 0.5 do
					RS_at.Heartbeat:Wait()
				end

				if not waitUntilTargetStands(myToken) then
					m1PhaseActive = false
					return
				end

				if not getgenv().__TBOP_CH_ON
					or getgenv().__TBOP_chainMode ~= "3 BF + M1"
					or myToken ~= cycleToken
					or not me.Parent
					or me:GetAttribute("Dead") then
					m1PhaseActive = false
					return
				end

				local hrp = me:FindFirstChild("HumanoidRootPart")
				if (hrp and hrp:FindFirstChild("Feint")) or info:FindFirstChild("Stun") then
					resetChainState()
					return
				end

				local readyAt = move:GetAttribute("ReadyAt") or 0
				if readyAt > workspace:GetServerTimeNow() + 0.1 then
					resetChainState()
					return
				end

				chainHits = 0
				lastTriggeredHit = 0
				lastChainTime = os.clock()
				m1PhaseActive = false

				pcall(function()
					dfRE.Activated:FireServer(move)
				end)
			end

			local function fireNextChainHit(expectedHit)
				if not getgenv().__TBOP_CH_ON then
					return
				end
				local mode = getgenv().__TBOP_chainMode
				local maxHits = (mode == "4 Chain") and 4 or 3
				if expectedHit <= 0 or lastTriggeredHit >= expectedHit then
					return
				end

				if mode == "3 BF + M1" and expectedHit >= 3 then
					if m1PhaseActive then
						return
					end
					lastTriggeredHit = expectedHit
					m1PhaseActive = true
					cycleToken += 1
					runM1AndLoop(cycleToken)
					return
				end

				if expectedHit >= maxHits then
					return
				end

				local myToken = cycleToken
				local me = Players_at.LocalPlayer and Players_at.LocalPlayer.Character
				if not me or me:GetAttribute("Dead") then
					resetChainState()
					return
				end
				local hrp = me:FindFirstChild("HumanoidRootPart")
				if hrp and hrp:FindFirstChild("Feint") then
					resetChainState()
					return
				end

				local info = me:FindFirstChild("Info")
				if info then
					local w0 = os.clock()
					while info.Parent and (info:FindFirstChild("InSkill") or info:FindFirstChild("Stun")) and (os.clock() - w0) < 0.35 do
						RS_at.Heartbeat:Wait()
					end
				end

				if not waitUntilTargetStands(myToken) then
					return
				end

				if not getgenv().__TBOP_CH_ON or myToken ~= cycleToken or chainHits ~= expectedHit or lastTriggeredHit >= expectedHit then
					return
				end

				local moveset = me:FindFirstChild("Moveset")
				local move = moveset and moveset:FindFirstChild("Divergent Fist")
				if not move then
					return
				end

				lastTriggeredHit = expectedHit
				pcall(function()
					dfRE.Activated:FireServer(move)
				end)
			end

			local effConn = dfRE.Effects.OnClientEvent:Connect(function(...)
				if not getgenv().__TBOP_CH_ON then
					return
				end
				local args = { ... }
				local me = Players_at.LocalPlayer and Players_at.LocalPlayer.Character
				if not me or args[2] ~= me then
					return
				end

				local ev = args[1]
				if typeof(args[3]) == "Instance" then
					lastTargetChar = args[3]
				end

				if ev == "BlackFlashChain" then
					local now = os.clock()
					if not m1PhaseActive and (now - lastChainTime > 2.2) then
						chainHits = 0
						lastTriggeredHit = 0
					end
					lastChainTime = now
					chainHits += 1
				elseif ev == "BlackFlashHit" then
					resetChainState()
				end
			end)
			table.insert(_G.BFCHAIN, effConn)

			local function attachCharWatchers(character)
				if infoConn then
					pcall(function() infoConn:Disconnect() end)
					infoConn = nil
				end
				if animConn then
					pcall(function() animConn:Disconnect() end)
					animConn = nil
				end
				resetChainState()
				if not character then
					return
				end

				local hum = character:WaitForChild("Humanoid", 5)
				if hum then
					animConn = hum.AnimationPlayed:Connect(function(track)
						if not (getgenv().__TBOP_CH_ON and m1PhaseActive) then
							return
						end
						if track.Animation and ITADORI_M1_ANIMS[track.Animation.AnimationId] then
							m1Count += 1
						end
					end)
					table.insert(_G.BFCHAIN, animConn)
				end

				local info = character:WaitForChild("Info", 5)
				if info then
					infoConn = info.ChildAdded:Connect(function(child)
						if not getgenv().__TBOP_CH_ON or child.Name ~= "FlashChain" then
							return
						end
						if os.clock() - lastChainTime > 2.2 then
							resetChainState()
							return
						end
						local hitSnapshot = chainHits
						task.spawn(fireNextChainHit, hitSnapshot)
					end)
					table.insert(_G.BFCHAIN, infoConn)
				end
			end

			attachCharWatchers(Players_at.LocalPlayer.Character)
			_G.BFCHAIN_CC = Players_at.LocalPlayer.CharacterAdded:Connect(attachCharWatchers)
		end
		if Auto.AddToggleKeybind then
			Auto:AddToggleKeybind("Auto Trigger Black Flash", false, Enum.KeyCode.G, function(on)
				TBOP_setAutoTrigger(on)
			end)
		else
			Auto:AddToggle("Auto Trigger Black Flash", false, TBOP_setAutoTrigger)
			Auto:AddKeybind("Auto Trigger Keybind", Enum.KeyCode.G, function()
				TBOP_setAutoTrigger(not getgenv().__TBOP_CH_ON)
			end)
		end
		Auto:AddToggle("Auto Feint", false, function(autoFeintOn)
			getgenv().AutoFeint = autoFeintOn
		end)
		Auto:AddSlider("Feint Timing", 1, 60, 1, function(feintSliderVal)
			getgenv().AutoFeintTiming = 0.24 + (feintSliderVal - 1) * 0.01
		end)
	end

	local connection2

	Auto:AddToggle("Auto Parkour", false, function(autoParkourOn)
		if autoParkourOn then
			connection2 = game:GetService("RunService").RenderStepped:Connect(function()
				local raycastParams = RaycastParams.new()
				local filterDescendantsInstances = { game.Players.LocalPlayer.Character }

				for _, child in pairs(workspace.Characters:GetChildren()) do
					table.insert(filterDescendantsInstances, child)
				end

				for _, child in pairs(workspace.Effects:GetChildren()) do
					table.insert(filterDescendantsInstances, child)
				end

				raycastParams.FilterDescendantsInstances = filterDescendantsInstances
				raycastParams.FilterType = Enum.RaycastFilterType.Blacklist

				local HumanoidRootPart = game.Players.LocalPlayer.Character.HumanoidRootPart
				local Humanoid = game.Players.LocalPlayer.Character.Humanoid

				if Humanoid.MoveDirection.Magnitude ~= 0 then
					local hit = workspace:Raycast(HumanoidRootPart.Position, HumanoidRootPart.CFrame.LookVector * 4, raycastParams)

					if hit and hit.Instance.Name ~= "Climbing" and hit.Instance.Name ~= "Ladder" then
						Humanoid.Jump = true
					end
				end
			end)
		else
			connection2:Disconnect()
		end
	end)

	do
		local qteClickDelayCs = 0
		local lastQteClickTime = 0

		Auto:AddToggle("Auto QTE Minigame Click", false, function(autoQteOn)
			if autoQteOn then
				game:GetService("RunService"):BindToRenderStep("Auto-QTE", 0, function()
					local qteDelaySec = qteClickDelayCs * 0.01

					if tick() - lastQteClickTime < qteDelaySec then
						return
					end

					lastQteClickTime = tick()

					for _, child in pairs(game.Players.LocalPlayer.PlayerGui:GetChildren()) do
						if child.Name == "QTE" or child.Name == "BeamQTE" then
							if game:GetService("UserInputService").TouchEnabled then
								fireButtonConnections(child.QTE_MOBILE)
							else
								game:GetService("VirtualInputManager"):SendKeyEvent(true, Enum.KeyCode[child.QTE_PC.Text], false, game)
								game:GetService("VirtualInputManager"):SendKeyEvent(false, Enum.KeyCode[child.QTE_PC.Text], false, game)
							end
						end
					end
				end)
			else
				game:GetService("RunService"):UnbindFromRenderStep("Auto-QTE")
			end
		end)
		Auto:AddSlider("Click Delay", 0, 50, 0, function(qteDelayVal)
			qteClickDelayCs = qteDelayVal
		end)
	end

	do
		local lastGuessedChoice
		local connection3

		Auto:AddToggle("Auto Hiromi Guess Domain", false, function(autoHiromiOn)
			if autoHiromiOn then
				connection3 = game:GetService("RunService").Heartbeat:Connect(function()
					local Choose = game.Players.LocalPlayer.PlayerGui:FindFirstChild("Choose")

					if not Choose then
						return
					end

					if Choose:FindFirstChild("Timer").Text ~= "1" then
						lastGuessedChoice = nil

						return
					end

					local Domain = workspace.Domains.Domain

					if Domain:GetAttribute("UI2") == true then
						return
					end

					local attribute = Domain:GetAttribute("ConfessCount")
					local attribute2 = Domain:GetAttribute("DenialCount")
					local attribute3 = Domain:GetAttribute("SilenceCount")
					local bestChoice
					local cmpConfess, cmpDenial, cmpConfess2, cmpSilence

					if not attribute or not (attribute >= 1) then
						if attribute2 and attribute2 >= 1 then
							cmpConfess2 = attribute or -math.huge

							if cmpConfess2 < attribute2 then
								cmpSilence = attribute3 or -math.huge

								if cmpSilence < attribute2 then
									bestChoice = "Denial"
								elseif attribute3 and attribute3 >= 1 then
									cmpConfess = attribute or -math.huge

									if cmpConfess < attribute3 then
										cmpDenial = attribute2 or -math.huge

										if cmpDenial < attribute3 then
											bestChoice = "Silence"
										end
									end
								end
							elseif attribute3 and attribute3 >= 1 then
								cmpConfess = attribute or -math.huge

								if cmpConfess < attribute3 then
									cmpDenial = attribute2 or -math.huge

									if cmpDenial < attribute3 then
										bestChoice = "Silence"
									end
								end
							end
						elseif attribute3 and attribute3 >= 1 then
							cmpConfess = attribute or -math.huge

							if cmpConfess < attribute3 then
								cmpDenial = attribute2 or -math.huge

								if cmpDenial < attribute3 then
									bestChoice = "Silence"
								end
							end
						end
					elseif not ((attribute2 or -math.huge) < attribute) then
						if attribute2 and attribute2 >= 1 then
							cmpConfess2 = attribute or -math.huge

							if cmpConfess2 < attribute2 then
								cmpSilence = attribute3 or -math.huge

								if cmpSilence < attribute2 then
									bestChoice = "Denial"
								elseif attribute3 and attribute3 >= 1 then
									cmpConfess = attribute or -math.huge

									if cmpConfess < attribute3 then
										cmpDenial = attribute2 or -math.huge

										if cmpDenial < attribute3 then
											bestChoice = "Silence"
										end
									end
								end
							elseif attribute3 and attribute3 >= 1 then
								cmpConfess = attribute or -math.huge

								if cmpConfess < attribute3 then
									cmpDenial = attribute2 or -math.huge

									if cmpDenial < attribute3 then
										bestChoice = "Silence"
									end
								end
							end
						elseif attribute3 and attribute3 >= 1 then
							cmpConfess = attribute or -math.huge

							if cmpConfess < attribute3 then
								cmpDenial = attribute2 or -math.huge

								if cmpDenial < attribute3 then
									bestChoice = "Silence"
								end
							end
						end
					elseif (attribute3 or -math.huge) < attribute then
						bestChoice = "Confess"
					elseif not attribute2 or not (attribute2 >= 1) then
						if attribute3 and attribute3 >= 1 then
							cmpConfess = attribute or -math.huge

							if cmpConfess < attribute3 then
								cmpDenial = attribute2 or -math.huge

								if cmpDenial < attribute3 then
									bestChoice = "Silence"
								end
							end
						end
					elseif not ((attribute or -math.huge) < attribute2) then
						if attribute3 and attribute3 >= 1 then
							cmpConfess = attribute or -math.huge

							if cmpConfess < attribute3 then
								cmpDenial = attribute2 or -math.huge

								if cmpDenial < attribute3 then
									bestChoice = "Silence"
								end
							end
						end
					elseif (attribute3 or -math.huge) < attribute2 then
						bestChoice = "Denial"
					elseif attribute3 and attribute3 >= 1 then
						if (attribute or -math.huge) < attribute3 then
							if (attribute2 or -math.huge) < attribute3 then
								bestChoice = "Silence"
							end
						end
					end

					if bestChoice and bestChoice ~= lastGuessedChoice then
						fireButtonConnections(Choose[bestChoice])
						lastGuessedChoice = bestChoice
					end
				end)
			elseif connection3 then
				connection3:Disconnect()
				connection3 = nil
				lastGuessedChoice = nil
			end
		end)
	end

	do
		local m1AssistConns = {}
		local UseSetService
		local Melee
		local m1AssistHooked = false
		local ToolController

		Auto:AddDropdown("M1 Method", {
			"UpperCut",
			"DownSlam"
		}, function(m1Method)
			_G.M1Method = m1Method
		end, false, "UpperCut")
		Auto:AddToggle("M1 Assist", false, function(m1AssistOn)
			if m1AssistOn then
				local ok, result = pcall(function()
					return require(game:GetService("ReplicatedStorage").Knit.Knit)
				end)

				if ok and result and not m1AssistHooked then
					m1AssistHooked = true
					ToolController = result.GetController("ToolController")
					UseSetService = ToolController.UseSetService
					Melee = ToolController.Melee

					local lastHanamiJump = 0
					local uppercutOverridden = false

					ToolController.UseSetService = function(tcSelf, actionName, ...)
						local callArgs = { ... }

						uppercutOverridden = false

						if game.Players.LocalPlayer.Character and actionName == "Activated" then
							if _G.M1Method == "UpperCut" then
								if pcall(function()
									callArgs[1] = "Up"
								end) then
									uppercutOverridden = true
								end
							elseif _G.M1Method == "DownSlam" then
								if game.Players.LocalPlayer.Character:GetAttribute("Moveset") == "Hanami" then
									callArgs[1] = "Down"
								end
							end
						end

						return UseSetService(tcSelf, actionName, unpack(callArgs))
					end
					ToolController.Melee = function(tcSelf, ...)
						if game.Players.LocalPlayer.Character:GetAttribute("Moveset") == "Hanami" and tick() - lastHanamiJump >= 0.4 then
							lastHanamiJump = tick()
							game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
						end

						return Melee(tcSelf, ...)
					end

					for _, child in ipairs(game:GetService("ReplicatedStorage").Knit.Knit.Services:GetChildren()) do
						local RE = child:FindFirstChild("RE")

						if RE then
							local Effects = RE:FindFirstChild("Effects")

							if Effects then
								table.insert(m1AssistConns, Effects.OnClientEvent:Connect(function(...)
									local effectArgs = { ... }

									if _G.M1Method == "UpperCut" and not uppercutOverridden then
										local now, connection3

										if effectArgs[1] ~= "Swing" then
											if effectArgs[1] == "Swing2" then
												if game.Players.LocalPlayer:GetAttribute("Moveset") == "Hiromi" and effectArgs[2] == game.Players.LocalPlayer.Character then
													game:GetService("StarterPlayer").CharacterJumpPower = 0
													now = tick()
													connection3 = nil
													connection3 = game:GetService("RunService").RenderStepped:Connect(function()
														game.Players.LocalPlayer.Character.Humanoid.Jump = true

														if tick() - now >= 0.324 then
															game:GetService("StarterPlayer").CharacterJumpPower = 40
															connection3:Disconnect()
														end
													end)
												end
											end
										elseif effectArgs[2] == game.Players.LocalPlayer.Character then
											game:GetService("StarterPlayer").CharacterJumpPower = 0
											now = tick()
											connection3 = nil
											connection3 = game:GetService("RunService").RenderStepped:Connect(function()
												game.Players.LocalPlayer.Character.Humanoid.Jump = true

												if tick() - now >= 0.324 then
													game:GetService("StarterPlayer").CharacterJumpPower = 40
													connection3:Disconnect()
												end
											end)
										end
									elseif _G.M1Method == "DownSlam" and (effectArgs[1] == "Swing2" or effectArgs[1] == "Swing3") and effectArgs[2] == game.Players.LocalPlayer.Character then
										if effectArgs[3] == 3 then
											task.wait(0.02)

											local HumanoidRootPart = effectArgs[2].HumanoidRootPart

											HumanoidRootPart.AssemblyLinearVelocity = Vector3.new(HumanoidRootPart.AssemblyLinearVelocity.X, 45, HumanoidRootPart.AssemblyLinearVelocity.Z)
										end
									end
								end))
							end
						end
					end
				end
			else
				if m1AssistHooked and ToolController then
					if UseSetService then
						ToolController.UseSetService = UseSetService
					end

					if Melee then
						ToolController.Melee = Melee
					end

					m1AssistHooked = false
				end

				for _, v in ipairs(m1AssistConns) do
					v:Disconnect()
				end

				table.clear(m1AssistConns)
			end
		end)
		Auto:AddToggle("Auto Burst", false, function(autoBurstOn)
			if autoBurstOn then
				game:GetService("RunService"):BindToRenderStep("Auto-Burst", 0, function()
					local hrpIterFn, hrpIterState, hrpIterKey = pairs(game.Players.LocalPlayer.Character.HumanoidRootPart:GetChildren())
					local hrpChildIter = geniter(hrpIterFn, hrpIterState, hrpIterKey)

					for _, v in hrpIterFn, hrpIterState, hrpIterKey do
						local exitTo10, exitTo9, MoveDirection, absMoveX, dashArgs, RE, burstDashDir

						if v.Name == "BurstIcon" then
							MoveDirection = game.Players.LocalPlayer.Character.Humanoid.MoveDirection

							local exitTo11

							while true do
								if MoveDirection.Magnitude > 0 then
									absMoveX = math.abs(MoveDirection.X)

									if not (math.abs(MoveDirection.Z) < absMoveX) then
										if MoveDirection.Z < 0 then
											dashArgs = {}
											burstDashDir = "Back"
											dashArgs[1] = burstDashDir
											dashArgs[2] = true
											RE = game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MovementService"):WaitForChild("RE")
										else
											dashArgs = {
												"Left",
												true
											}
											RE = game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MovementService"):WaitForChild("RE")
										end
									elseif MoveDirection.X > 0 then
										dashArgs = {}
										burstDashDir = "Right"
										dashArgs[1] = burstDashDir
										dashArgs[2] = true
										RE = game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MovementService"):WaitForChild("RE")
									else
										dashArgs = {
											"Left",
											true
										}
										RE = game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MovementService"):WaitForChild("RE")
									end
								else
									dashArgs = {
										"Left",
										true
									}
									RE = game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MovementService"):WaitForChild("RE")
								end

								RE:WaitForChild("Dash"):FireServer(unpack(dashArgs))

								local nextChild1 = table.pack(hrpChildIter())

								if not nextChild1[1] then
									break
								end

								v = nextChild1[3]

								if v.Name ~= "BurstIcon" then
									exitTo11 = 1

									break
								end

								MoveDirection = game.Players.LocalPlayer.Character.Humanoid.MoveDirection
							end

							if exitTo11 == 1 then
								exitTo10 = nil

								repeat
									if v.Name ~= "Evade" then
										exitTo10 = 1

										break
									end

									MoveDirection = game.Players.LocalPlayer.Character.Humanoid.MoveDirection
									exitTo9 = nil

									while true do
										if MoveDirection.Magnitude > 0 then
											absMoveX = math.abs(MoveDirection.X)

											if not (math.abs(MoveDirection.Z) < absMoveX) then
												if MoveDirection.Z < 0 then
													dashArgs = {}
													burstDashDir = "Back"
													dashArgs[1] = burstDashDir
													dashArgs[2] = true
													RE = game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MovementService"):WaitForChild("RE")
												else
													dashArgs = {
														"Left",
														true
													}
													RE = game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MovementService"):WaitForChild("RE")
												end
											elseif MoveDirection.X > 0 then
												dashArgs = {}
												burstDashDir = "Right"
												dashArgs[1] = burstDashDir
												dashArgs[2] = true
												RE = game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MovementService"):WaitForChild("RE")
											else
												dashArgs = {
													"Left",
													true
												}
												RE = game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MovementService"):WaitForChild("RE")
											end
										else
											dashArgs = {
												"Left",
												true
											}
											RE = game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MovementService"):WaitForChild("RE")
										end

										RE:WaitForChild("Dash"):FireServer(unpack(dashArgs))

										local nextChild2 = table.pack(hrpChildIter())

										if not nextChild2[1] then
											break
										end

										v = nextChild2[3]

										if v.Name ~= "BurstIcon" then
											exitTo9 = 1

											break
										end

										MoveDirection = game.Players.LocalPlayer.Character.Humanoid.MoveDirection
									end
								until exitTo9 ~= 1

								if exitTo10 == 1 then
									continue
								end
							end
						else
							exitTo10 = nil

							repeat
								if v.Name ~= "Evade" then
									exitTo10 = 1

									break
								end

								MoveDirection = game.Players.LocalPlayer.Character.Humanoid.MoveDirection
								exitTo9 = nil

								while true do
									if MoveDirection.Magnitude > 0 then
										absMoveX = math.abs(MoveDirection.X)

										if not (math.abs(MoveDirection.Z) < absMoveX) then
											if MoveDirection.Z < 0 then
												dashArgs = {}
												burstDashDir = "Back"
												dashArgs[1] = burstDashDir
												dashArgs[2] = true
												RE = game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MovementService"):WaitForChild("RE")
											else
												dashArgs = {
													"Left",
													true
												}
												RE = game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MovementService"):WaitForChild("RE")
											end
										elseif MoveDirection.X > 0 then
											dashArgs = {}
											burstDashDir = "Right"
											dashArgs[1] = burstDashDir
											dashArgs[2] = true
											RE = game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MovementService"):WaitForChild("RE")
										else
											dashArgs = {
												"Left",
												true
											}
											RE = game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MovementService"):WaitForChild("RE")
										end
									else
										dashArgs = {
											"Left",
											true
										}
										RE = game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MovementService"):WaitForChild("RE")
									end

									RE:WaitForChild("Dash"):FireServer(unpack(dashArgs))

									local nextChild3 = table.pack(hrpChildIter())

									if not nextChild3[1] then
										break
									end

									v = nextChild3[3]

									if v.Name ~= "BurstIcon" then
										exitTo9 = 1

										break
									end

									MoveDirection = game.Players.LocalPlayer.Character.Humanoid.MoveDirection
								end
							until exitTo9 ~= 1

							if exitTo10 == 1 then
								continue
							end
						end

						break
					end
				end)
			else
				game:GetService("RunService"):UnbindFromRenderStep("Auto-Burst")
			end
		end)
		Auto:AddSection("Auto Variants")

		local variantConns = {}

		local TBOP_BFV3_FALLBACK_GRACE = 0.21
		local TBOP_BFV3_ANIMS = {
			["rbxassetid://100962226150441"] = { name = "DivergentFist1", lo = 0.220, hi = 0.275 }, 
			["rbxassetid://95852624447551"]  = { name = "DivergentFist2", lo = 0.220, hi = 0.275 }, 
			["rbxassetid://74145636023952"]  = { name = "DivergentFist3", lo = 0.240, hi = 0.300 }, 
			["rbxassetid://123171106092050"] = { name = "DivergentFist4", lo = 0.220, hi = 0.280 }, 
		}

		Auto:AddToggle("Auto BlackFlash V3", false, function(pBFV3)
			getgenv().__TBOP_BFV3_ON = pBFV3
			getgenv().__TBOP_BFV3_SUPPRESS = false

			local function cleanupV3()
				if _G.BLACKFLASHV3 then
					for _, conn in ipairs(_G.BLACKFLASHV3) do
						if typeof(conn) == "RBXScriptConnection" then
							pcall(function() conn:Disconnect() end)
						end
					end
					table.clear(_G.BLACKFLASHV3)
				end
				if _G.BLACKFLASHV3_CC then
					pcall(function() _G.BLACKFLASHV3_CC:Disconnect() end)
					_G.BLACKFLASHV3_CC = nil
				end
			end

			cleanupV3()
			if not pBFV3 then
				return
			end

			if variantConns.AutoBlackFlash then
				pcall(function() variantConns.AutoBlackFlash:Disconnect() end)
				variantConns.AutoBlackFlash = nil
			end

			_G.BLACKFLASHV3 = {}

			local RS_bf = game:GetService("RunService")
			local Stats_bf = game:GetService("Stats")
			local Players_bf = game:GetService("Players")
			local dfRE = game:GetService("ReplicatedStorage").Knit.Knit.Services.DivergentFistService.RE

			local animToken = 0
			local cbToken = 0
			local activeTrack = nil
			local lastCurseBuildClock = 0
			local lastFireClock = 0

			local function getPingMs()
				local okPing, val = pcall(function()
					return tonumber(Stats_bf.Network.ServerStatsItem["Data Ping"]:GetValue())
				end)
				if okPing and val and val == val and val > 0 and val < 2000 then
					return val
				end
				local okNet, netSec = pcall(function()
					return Players_bf.LocalPlayer:GetNetworkPing() * 1000
				end)
				if okNet and netSec and netSec == netSec and netSec > 0 and netSec < 2000 then
					return netSec
				end
				return 80
			end

			local function computeV2Delay()
				return math.clamp(0.04 + getPingMs() * 0.0004, 0.045, 0.105)
			end

			local function fireDivergentRecast()
				if not getgenv().__TBOP_BFV3_ON then
					return false
				end
				local now = os.clock()
				if now - lastFireClock < 0.22 then
					return false
				end
				local me = Players_bf.LocalPlayer and Players_bf.LocalPlayer.Character
				if not me or me:GetAttribute("Dead") then
					return false
				end
				local hrp = me:FindFirstChild("HumanoidRootPart")
				if hrp and hrp:FindFirstChild("Feint") then
					return false
				end
				local moveset = me:FindFirstChild("Moveset")
				local move = moveset and moveset:FindFirstChild("Divergent Fist")
				if not move then
					return false
				end
				lastFireClock = now
				pcall(function()
					dfRE.Activated:FireServer(move)
				end)
				return true
			end

			local effConn = dfRE.Effects.OnClientEvent:Connect(function(...)
				if not getgenv().__TBOP_BFV3_ON then
					return
				end
				local args = { ... }
				local me = Players_bf.LocalPlayer and Players_bf.LocalPlayer.Character
				if args[1] ~= "CurseBuild" or not me or args[2] ~= me then
					return
				end

				cbToken += 1
				local myCb = cbToken
				lastCurseBuildClock = os.clock()
				local delaySec = computeV2Delay()

				task.delay(delaySec, function()
					if myCb ~= cbToken then
						return
					end
					if activeTrack and not activeTrack.IsPlaying then
						return
					end
					fireDivergentRecast()
				end)
			end)
			table.insert(_G.BLACKFLASHV3, effConn)

			local function v3watch(character)
				activeTrack = nil
				if not character then
					return
				end
				local hum = character:WaitForChild("Humanoid", 5)
				if not hum then
					return
				end
				local animConn = hum.AnimationPlayed:Connect(function(track)
					if not getgenv().__TBOP_BFV3_ON then
						return
					end
					if not track.Animation then
						return
					end
					local spec = TBOP_BFV3_ANIMS[track.Animation.AnimationId]
					if not spec then
						return
					end

					animToken += 1
					local myAnim = animToken
					activeTrack = track
					track.Stopped:Once(function()
						if activeTrack == track then
							activeTrack = nil
						end
					end)

					task.spawn(function()
						local tStart = os.clock()
						while getgenv().__TBOP_BFV3_ON
							and myAnim == animToken
							and track.IsPlaying
							and (os.clock() - tStart) < 0.85 do
							if (os.clock() - lastCurseBuildClock) < 0.45 then
								return 
							end
							local elapsed = os.clock() - tStart
							local tp = track.TimePosition
							if elapsed >= TBOP_BFV3_FALLBACK_GRACE and tp >= spec.lo and tp <= spec.hi then
								fireDivergentRecast()
								return
							elseif tp > spec.hi then
								return
							end
							RS_bf.RenderStepped:Wait()
						end
					end)
				end)
				table.insert(_G.BLACKFLASHV3, animConn)
			end

			v3watch(Players_bf.LocalPlayer.Character)
			_G.BLACKFLASHV3_CC = Players_bf.LocalPlayer.CharacterAdded:Connect(v3watch)
		end)

		Auto:AddToggle("Auto BlackFlash V2 100% accuracy (yuji only)", false, function(bfV2On)
			if bfV2On then
				variantConns.AutoBlackFlash = game.ReplicatedStorage.Knit.Knit.Services.DivergentFistService.RE.Effects.OnClientEvent:Connect(function(...)
					local bfV2Args = { ... }

					if bfV2Args[1] == "CurseBuild" and bfV2Args[2] == game.Players.LocalPlayer.Character then
						task.wait(math.clamp(0.04 + (tonumber(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()) or 80) * 0.0004, 0.045, 0.105))
						game:GetService("ReplicatedStorage").Knit.Knit.Services.DivergentFistService.RE.Activated:FireServer(game.Players.LocalPlayer.Character.Moveset:FindFirstChild("Divergent Fist"))
					end
				end)
			else
				variantConns.AutoBlackFlash:Disconnect()
			end
		end)
		Auto:AddToggle("Auto Blackflash", false, function(autoBfOn)
			if autoBfOn then
				_G.BLACKFLASH = {}

				local function bindAutoBlackFlash(character)
					local connection3 = character:WaitForChild("Humanoid").AnimationPlayed:Connect(function(bfTrack)
						if bfTrack.Animation and bfTrack.Animation.AnimationId == "rbxassetid://100962226150441" or bfTrack.Animation.AnimationId == "rbxassetid://95852624447551" or bfTrack.Animation.AnimationId == "rbxassetid://74145636023952" or bfTrack.Animation.AnimationId == "rbxassetid://115234621584704" or bfTrack.Animation.AnimationId == "rbxassetid://124937162378188" or bfTrack.Animation.AnimationId == "rbxassetid://110906451704074" or bfTrack.Animation.AnimationId == "rbxassetid://72475960800126" then
							task.wait(0.142)
							game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("DivergentFistService"):WaitForChild("RE"):WaitForChild("Activated"):FireServer(game:GetService("Players").LocalPlayer.Character.Moveset:FindFirstChild("Divergent Fist"))
							game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("FocusStrikeService"):WaitForChild("RE"):WaitForChild("Activated"):FireServer(game:GetService("Players").LocalPlayer.Character.Moveset:FindFirstChild("Focus Strike"))
							game:GetService("ReplicatedStorage").Knit.Knit.Services.GojoService.RE.RightActivated:FireServer()
							game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("CleaveRushService"):WaitForChild("RE"):WaitForChild("Activated"):FireServer(game:GetService("Players").LocalPlayer.Character.Moveset:FindFirstChild("Cleave Rush"))
						end
					end)

					table.insert(_G.BLACKFLASH, connection3)
				end

				bindAutoBlackFlash(game:GetService("Players").LocalPlayer.Character)
				_G.BLACKFLASH_CHARCONN = game:GetService("Players").LocalPlayer.CharacterAdded:Connect(bindAutoBlackFlash)
			else
				if _G.BLACKFLASH then
					for _, v in ipairs(_G.BLACKFLASH) do
						if typeof(v) == "Instance" or typeof(v) == "RBXScriptConnection" then
							pcall(function()
								v:Disconnect()
							end)
						end
					end
				end

				if _G.BLACKFLASH_CHARCONN then
					pcall(function()
						_G.BLACKFLASH_CHARCONN:Disconnect()
					end)
				end
			end
		end)
		Auto:AddToggle("Auto Todo Blackflash", false, function(todoBfOn)
			if todoBfOn then
				_G.TODOBLACKFLASH = {}

				local function bindTodoBlackFlash(character)
					local connection3 = character:WaitForChild("Humanoid").AnimationPlayed:Connect(function(todoTrack1)
						if todoTrack1.Animation and todoTrack1.Animation.AnimationId == "rbxassetid://111720035828971" then
							task.wait(0.8)
							game:GetService("ReplicatedStorage").Knit.Knit.Services.TodoService.RE.RightActivated:FireServer()
							task.wait(0.4)
						end
					end)
					local connection4 = character:WaitForChild("Humanoid").AnimationPlayed:Connect(function(todoTrack2)
						if todoTrack2.Animation and todoTrack2.Animation.AnimationId == "rbxassetid://100081544058065" then
							game:GetService("ReplicatedStorage").Knit.Knit.Services.BruteForceService.RE.Activated:FireServer(game.Players.LocalPlayer.Character.Moveset:FindFirstChild("Brute Force"))
							task.wait(0.75)
							game:GetService("ReplicatedStorage").Knit.Knit.Services.BruteForceService.RE.Activated:FireServer(game.Players.LocalPlayer.Character.Moveset:FindFirstChild("Brute Force"))
						end
					end)

					table.insert(_G.TODOBLACKFLASH, connection3)
					table.insert(_G.TODOBLACKFLASH, connection4)
				end

				bindTodoBlackFlash(game:GetService("Players").LocalPlayer.Character)
				_G.TODOBLACKFLASH_CHARCONN = game:GetService("Players").LocalPlayer.CharacterAdded:Connect(bindTodoBlackFlash)
			else
				if _G.TODOBLACKFLASH then
					for _, v in ipairs(_G.TODOBLACKFLASH) do
						if typeof(v) == "RBXScriptConnection" then
							pcall(function()
								v:Disconnect()
							end)
						end
					end
				end

				if _G.TODOBLACKFLASH_CHARCONN then
					pcall(function()
						_G.TODOBLACKFLASH_CHARCONN:Disconnect()
					end)
				end
			end
		end)
        do
            local Players = game:GetService("Players")
            local RS      = game:GetService("ReplicatedStorage")
            local RunS    = game:GetService("RunService")
            local lp      = Players.LocalPlayer
            local Knit    = require(RS:WaitForChild("Knit"):WaitForChild("Knit"))

            local tc, tj
            pcall(function() tc = Knit.GetController("ToolController") end)
            pcall(function() tj = Knit.GetService("TojiService") end)
            local pcontrols
            pcall(function() pcontrols = require(lp:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls() end)

            local T = getgenv().__TOJI_TACTICS or {}
            getgenv().__TOJI_TACTICS = T
            T.dashToEnemy   = T.dashToEnemy   or false
            T.aimAbilities  = T.aimAbilities  or false
            T.aerialVariant = T.aerialVariant or false
            T.followLaunch  = T.followLaunch  or false
            T.rChainJuggle  = T.rChainJuggle  or false
            T.rLassoBack    = T.rLassoBack    or false
            T.rRuptureLasso = T.rRuptureLasso or false
            T.rKatanaTrans  = T.rKatanaTrans  or false
            T.rInstantSwap  = T.rInstantSwap  or false
            T.range         = T.range         or 60
            T.followMin     = T.followMin     or 16
            T.glueDist      = T.glueDist      or 5
            T.holdMs        = T.holdMs        or 450
            T.m1Gap         = T.m1Gap         or 0.34
            T.maxRouteSec   = T.maxRouteSec   or 12
            T.followCD      = T.followCD      or 1.6
            T.running       = false
            T.token         = 0
            T.lastFollow    = 0
            T.followStreak  = 0

            local KIT = {
                ISOH  = { Transcend = true, Rupture = true, Blindside = true },
                SSK   = { Flourish = true, Debilitate = true, Crosscut = true },
                COATM = { Lasso = true, Whiplash = true, Arrogance = true },
            }
            local ARG      = { Transcend = 1, Debilitate = 6, Crosscut = 2, Whiplash = 2 }
            local AIR_MODE = { Transcend = 1, Debilitate = 6 }

            local function char()     return lp.Character end
            local function info()     local c = char(); return c and c:FindFirstChild("Info") end
            local function moveset()  local c = char(); return c and c:FindFirstChild("Moveset") end
            local function humanoid() local c = char(); return c and c:FindFirstChildOfClass("Humanoid") end
            local function myHRP()    local c = char(); return c and c:FindFirstChild("HumanoidRootPart") end
            local function isToji()   local c = char(); return c and c:GetAttribute("Moveset") == "Toji" end
            local function alive()
                local c, h = char(), humanoid()
                return c and c.Parent and not c:GetAttribute("Dead") and h and h.Health > 0
            end
            local function stanceVal() local i = info(); return i and i:FindFirstChild("Stance") end
            local function stance()    local s = stanceVal(); return s and s.Value end
            local function airborne()
                local h = humanoid(); return h and h.FloorMaterial == Enum.Material.Air
            end
            local function hasFastSwap()
                local i = info(); return i and i:FindFirstChild("FastSwap") ~= nil
            end

            local function nearestEnemy(maxD)
                local hrp = myHRP(); if not hrp then return nil end
                local best, bestD = nil, maxD or T.range
                for _, v in ipairs(Players:GetPlayers()) do
                    if v ~= lp and v.Character and not v.Character:GetAttribute("Dead") then
                        local h2  = v.Character:FindFirstChild("HumanoidRootPart")
                        local hum = v.Character:FindFirstChildOfClass("Humanoid")
                        if h2 and hum and hum.Health > 0 then
                            local dd = (h2.Position - hrp.Position).Magnitude
                            if dd < bestD then bestD, best = dd, h2 end
                        end
                    end
                end
                local chars = workspace:FindFirstChild("Characters")
                if chars then
                    for _, m in ipairs(chars:GetChildren()) do
                        if m ~= char() and Players:GetPlayerFromCharacter(m) == nil
                            and string.find(string.lower(m.Name), "dummy", 1, true)
                            and not m:GetAttribute("Dead") then
                            local h2  = m:FindFirstChild("HumanoidRootPart")
                            local hum = m:FindFirstChildOfClass("Humanoid")
                            if h2 and hum and hum.Health > 0 then
                                local dd = (h2.Position - hrp.Position).Magnitude
                                if dd < bestD then bestD, best = dd, h2 end
                            end
                        end
                    end
                end
                return best
            end

            if tc and not getgenv().__TOJI_T_HOOKED then
                getgenv().__TOJI_T_HOOKED = true
                local origMouse = tc.GetMouseTarget
                tc.GetMouseTarget = function(self, range, a, b, ...)
                    if T.dashToEnemy and range == 100 and isToji() and alive() then
                        local t = nearestEnemy(T.range)
                        if t then return t.Position end
                    end
                    return origMouse(self, range, a, b, ...)
                end
                local origTarget = tc.GetTarget
                tc.GetTarget = function(self, ...)
                    if T.aimAbilities and isToji() and alive() then
                        local t = nearestEnemy(T.range)
                        if t and t.Parent then return t.Parent end
                    end
                    return origTarget(self, ...)
                end
                local origUseTool = tc.UseTool
                tc.UseTool = function(self, mv, action, ...)
                    if T.aerialVariant and action == "Activated" and isToji() and alive()
                        and mv and AIR_MODE[mv.Name] and mv:GetAttribute("Service") then
                        local ok, svc = pcall(function() return self:GetToolService(mv:GetAttribute("Service")) end)
                        if ok and svc and svc.Activated then
                            local arg
                            if AIR_MODE[mv.Name] == 6 then
                                local i = info()
                                arg = { true,
                                    (i and i:FindFirstChild("InDash")) and true or false,
                                    (i and i:FindFirstChild("InRoll")) and true or false }
                            else
                                arg = true
                            end
                            pcall(function() svc.Activated:Fire(mv, arg) end)
                            return
                        end
                    end
                    return origUseTool(self, mv, action, ...)
                end
            end

            local function mvByKey(k)
                local ms = moveset(); if not ms then return nil end
                for _, c in ipairs(ms:GetChildren()) do
                    if c:GetAttribute("Key") == k then return c end
                end
            end
            local function svcOf(mv)
                local ok, s = pcall(function() return tc:GetToolService(mv:GetAttribute("Service")) end)
                return ok and s or nil
            end
            local function argFor(mv)
                local m = ARG[mv.Name]
                if m == 1 then return airborne()
                elseif m == 2 then
                    local ok, t = pcall(function() return tc:GetTarget() end)
                    return ok and t or nil
                elseif m == 6 then
                    local i = info()
                    return { airborne(),
                        (i and i:FindFirstChild("InDash")) and true or false,
                        (i and i:FindFirstChild("InRoll")) and true or false }
                end
                return false
            end
            local function kitReady(target)
                local mv = mvByKey(3)
                return (mv and KIT[target] and KIT[target][mv.Name]) and true or false
            end

            local function glue(maxT, myToken)
                local t = nearestEnemy(T.range); if not t then return end
                local hum = humanoid(); if not hum then return end
                if pcontrols then pcall(function() pcontrols:Disable() end) end
                local t0, lastD, lastProg, jumped = os.clock(), math.huge, os.clock(), false
                while T.token == myToken and alive() and t.Parent and (os.clock() - t0) < maxT do
                    local p = myHRP(); if not p then break end
                    local v = t.Position - p.Position
                    local f = Vector3.new(v.X, 0, v.Z)
                    local mag = f.Magnitude
                    if mag <= T.glueDist then break end
                    if mag < lastD - 0.5 then lastD, lastProg = mag, os.clock()
                    elseif (os.clock() - lastProg) > 0.45 then
                        if not jumped then jumped = true; pcall(function() hum.Jump = true end); lastProg = os.clock()
                        else break end
                    end
                    hum:Move(f.Unit, false)
                    RunS.Heartbeat:Wait()
                end
                pcall(function() hum:Move(Vector3.zero, false) end)
                if pcontrols then pcall(function() pcontrols:Enable() end) end
            end

            local function waitSkill(maxT, myToken)
                local t0 = os.clock()
                while T.token == myToken and alive() and (os.clock() - t0) < maxT do
                    local i = info()
                    if i and not i:FindFirstChild("InSkill") and (os.clock() - t0) > 0.15 then break end
                    RunS.Heartbeat:Wait()
                end
            end

            local function m1(n, myToken)
                for _ = 1, (n or 1) do
                    if T.token ~= myToken or not alive() then return end
                    glue(0.8, myToken)
                    if tj and tj.Activated then pcall(function() tj.Activated:Fire(false) end) end
                    local t = os.clock()
                    while T.token == myToken and (os.clock() - t) < T.m1Gap do RunS.Heartbeat:Wait() end
                end
            end

            local function useKey(k, myToken, recast)
                glue(1.2, myToken)
                local mv = mvByKey(k); if not mv then return nil end
                local s = svcOf(mv); if not (s and s.Activated) then return nil end
                pcall(function() s.Activated:Fire(mv, argFor(mv)) end)
                if s.Deactivated then
                    task.delay(T.holdMs / 1000, function()
                        pcall(function() s.Deactivated:Fire(mv, false) end)
                    end)
                end
                if recast then
                    local t = os.clock()
                    while T.token == myToken and (os.clock() - t) < 0.45 do RunS.Heartbeat:Wait() end
                    pcall(function() s.Activated:Fire(mv, argFor(mv)) end)
                end
                waitSkill(1.2, myToken)
                return mv.Name
            end

            local function swapTo(target, myToken, maxWait)
                local sv = stanceVal(); if not (sv and tj and tj.RightActivated) then return false end
                local deadline = os.clock() + (maxWait or 7)
                while T.token == myToken and alive() and os.clock() < deadline do
                    if sv.Value == target and kitReady(target) then return true end
                    local i = info()
                    local blocked = i and (i:FindFirstChild("DisableSwap") or i:FindFirstChild("Stun"))
                    if not blocked and (hasFastSwap() or not (i and i:FindFirstChild("InSkill"))) then
                        local before = sv.Value
                        pcall(function() tj.RightActivated:Fire() end)
                        local t0 = os.clock()
                        while T.token == myToken and (os.clock() - t0) < 1.6 do
                            if sv.Value ~= before then break end
                            RunS.Heartbeat:Wait()
                        end
                        if sv.Value ~= before then
                            local t1 = os.clock()
                            while T.token == myToken and (os.clock() - t1) < 1.2 do
                                if kitReady(sv.Value) then break end
                                RunS.Heartbeat:Wait()
                            end
                        end
                    end
                    RunS.Heartbeat:Wait()
                end
                return sv.Value == target and kitReady(target)
            end

            local function releaseHolds()
                local ms = moveset(); if not ms then return end
                for _, mv in ipairs(ms:GetChildren()) do
                    if mv:GetAttribute("Key") and mv:GetAttribute("Service") then
                        local s = svcOf(mv)
                        if s and s.Deactivated then pcall(function() s.Deactivated:Fire(mv, false) end) end
                    end
                end
            end

            local function stopCombo()
                T.token += 1
                T.running = false
                T.followStreak = 0
                T.lastFollow = os.clock()
                releaseHolds()
                local h = humanoid()
                if h then pcall(function() h:Move(Vector3.zero, false) end) end
                if pcontrols then pcall(function() pcontrols:Enable() end) end
            end

            local function finishRoute()
                releaseHolds()
                local h = humanoid()
                if h then pcall(function() h:Move(Vector3.zero, false) end) end
                if pcontrols then pcall(function() pcontrols:Enable() end) end
                T.running = false
            end

            local function route(fn)
                return function()
                    if T.running or not (isToji() and alive()) then return end
                    T.running = true
                    T.token += 1
                    local myToken = T.token
                    task.spawn(function()
                        local t0 = os.clock()
                        task.spawn(function()
                            while T.running and T.token == myToken do
                                if (os.clock() - t0) > T.maxRouteSec then
                                    T.token += 1
                                    finishRoute()
                                    return
                                end
                                RunS.Heartbeat:Wait()
                            end
                        end)
                        local ok, err = pcall(fn, myToken)
                        if not ok then warn("[TOJI] route error: " .. tostring(err)) end
                        if T.token == myToken then finishRoute() else T.running = false end
                    end)
                end
            end

            local chainAirJuggle = route(function(tk)
                m1(4, tk)
                useKey(3, tk)
                m1(2, tk)
                useKey(2, tk)
            end)

            local lassoTargetBack = route(function(tk)
                m1(4, tk)
                useKey(2, tk)
                m1(1, tk)
                useKey(3, tk, true)
            end)

            local ruptureIntoLasso = route(function(tk)
                m1(3, tk)
                useKey(3, tk, true)
                swapTo("COATM", tk, 4)
                useKey(2, tk)
                m1(3, tk)
            end)

            local katanaIntoTranscend = route(function(tk)
                useKey(3, tk)
                m1(3, tk)
                swapTo("ISOH", tk, 4)
                useKey(2, tk, true)
            end)

            local instantSwapFinisher = route(function(tk)
                useKey(3, tk)
                swapTo("ISOH", tk, 4)
                useKey(3, tk, true)
                swapTo("COATM", tk, 4)
                useKey(2, tk)
                useKey(3, tk)
            end)

            local STANCE_ROUTES = {
                COATM = { { "rChainJuggle", chainAirJuggle }, { "rLassoBack", lassoTargetBack } },
                ISOH  = { { "rRuptureLasso", ruptureIntoLasso } },
                SSK   = { { "rKatanaTrans", katanaIntoTranscend }, { "rInstantSwap", instantSwapFinisher } },
            }

            local function onStanceEntered(newStance)
                if T.running or not (isToji() and alive()) then return end
                local list = STANCE_ROUTES[newStance]; if not list then return end
                if not nearestEnemy(T.range) then return end
                for _, pair in ipairs(list) do
                    if T[pair[1]] then
                        local t0 = os.clock()
                        while (os.clock() - t0) < 1.2 do
                            if kitReady(newStance) then break end
                            RunS.Heartbeat:Wait()
                        end
                        pair[2]()
                        return
                    end
                end
            end

            do
                local conn
                local function bind()
                    local sv = stanceVal(); if not sv then return end
                    if conn then pcall(function() conn:Disconnect() end) end
                    conn = sv:GetPropertyChangedSignal("Value"):Connect(function()
                        local s = sv.Value
                        task.spawn(function() onStanceEntered(s) end)
                    end)
                end
                bind()
                lp.CharacterAdded:Connect(function()
                    task.wait(1.5)
                    bind()
                end)
            end

            getgenv().__TOJI_ROUTES = {
                ChainAirJuggle = chainAirJuggle,
                LassoTargetBack = lassoTargetBack,
                RuptureIntoLasso = ruptureIntoLasso,
                KatanaIntoTranscend = katanaIntoTranscend,
                InstantSwapFinisher = instantSwapFinisher,
                Stop = stopCombo,
            }

            task.spawn(function()
                while true do
                    if T.followLaunch and isToji() and alive() and tj and tj.Chase and not T.running
                        and (os.clock() - T.lastFollow) >= T.followCD and T.followStreak < 2 then
                        local hrp = myHRP()
                        local t = hrp and nearestEnemy(T.range)
                        local i = info()
                        local blocked = i and (i:FindFirstChild("Stun") or i:FindFirstChild("NoDash") or i:FindFirstChild("Block"))
                        if t and not blocked then
                            local before = (t.Position - hrp.Position).Magnitude
                            if before >= T.followMin then
                                local h = humanoid()
                                if h and not airborne() then
                                    pcall(function() h.Jump = true end)
                                    local t0 = os.clock()
                                    while (os.clock() - t0) < 0.3 do
                                        if airborne() then break end
                                        RunS.Heartbeat:Wait()
                                    end
                                end
                                pcall(function() tj.Chase:Fire(true, "Front", t.Position) end)
                                T.lastFollow = os.clock()
                                local w = os.clock()
                                while (os.clock() - w) < 0.9 do RunS.Heartbeat:Wait() end
                                local p2 = myHRP()
                                local after = (p2 and t.Parent) and (t.Position - p2.Position).Magnitude or before
                                if after >= before - 2 then
                                    T.followStreak += 1
                                else
                                    T.followStreak = 0
                                end
                            else
                                T.followStreak = 0
                            end
                        end
                    end
                    if T.followStreak >= 2 and (os.clock() - T.lastFollow) > 3 then T.followStreak = 0 end
                    RunS.Heartbeat:Wait()
                end
            end)

            Auto:AddSection("Toji - Chain (COATM)")
            Auto:AddToggle("Chain Air Juggle", false, function(on) T.rChainJuggle = on end)
            Auto:AddToggle("Lasso Target Back", false, function(on) T.rLassoBack = on end)

            Auto:AddSection("Toji - Spear (ISOH)")
            Auto:AddToggle("Rupture into Lasso", false, function(on) T.rRuptureLasso = on end)

            Auto:AddSection("Toji - Katana (SSK)")
            Auto:AddToggle("Katana into Transcend", false, function(on) T.rKatanaTrans = on end)
            Auto:AddToggle("Instant-Swap Finisher", false, function(on) T.rInstantSwap = on end)

            Auto:AddSection("Toji - Tactics")
            Auto:AddButton("Stop Combo", stopCombo)
            Auto:AddToggle("Dash Goes To Enemy", false, function(on) T.dashToEnemy = on end)
            Auto:AddToggle("Abilities Aim At Enemy", false, function(on) T.aimAbilities = on end)
            Auto:AddToggle("Aerial Variant On Your Moves", false, function(on) T.aerialVariant = on end)
            Auto:AddToggle("Follow Launched Target", false, function(on) T.followLaunch = on end)
            Auto:AddSlider("Range", 20, 120, T.range, function(v) T.range = v end)
            Auto:AddSlider("M1 Gap (ms)", 150, 600, math.floor(T.m1Gap * 1000), function(v) T.m1Gap = v / 1000 end)
            Auto:AddSlider("Charge Hold (ms)", 100, 1200, T.holdMs, function(v) T.holdMs = v end)
        end
        do
            local Players = game:GetService("Players")
            local RS      = game:GetService("ReplicatedStorage")
            local RunS    = game:GetService("RunService")
            local lp      = Players.LocalPlayer
            local Knit    = require(RS:WaitForChild("Knit"):WaitForChild("Knit"))

            local tc, tj
            pcall(function() tc = Knit.GetController("ToolController") end)
            pcall(function() tj = Knit.GetService("TojiService") end)
            local pcontrols
            pcall(function() pcontrols = require(lp:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls() end)

            local T = getgenv().__TOJI_TACTICS or {}
            getgenv().__TOJI_TACTICS = T
            T.dashToEnemy   = T.dashToEnemy   or false
            T.aimAbilities  = T.aimAbilities  or false
            T.aerialVariant = T.aerialVariant or false
            T.followLaunch  = T.followLaunch  or false
            T.rChainJuggle  = T.rChainJuggle  or false
            T.rLassoBack    = T.rLassoBack    or false
            T.rRuptureLasso = T.rRuptureLasso or false
            T.rKatanaTrans  = T.rKatanaTrans  or false
            T.rInstantSwap  = T.rInstantSwap  or false
            T.range         = T.range         or 60
            T.followMin     = T.followMin     or 16
            T.glueDist      = T.glueDist      or 5
            T.holdMs        = T.holdMs        or 450
            T.m1Gap         = T.m1Gap         or 0.34
            T.running       = false
            T.token         = 0

            local KIT = {
                ISOH  = { Transcend = true, Rupture = true, Blindside = true },
                SSK   = { Flourish = true, Debilitate = true, Crosscut = true },
                COATM = { Lasso = true, Whiplash = true, Arrogance = true },
            }
            local ARG      = { Transcend = 1, Debilitate = 6, Crosscut = 2, Whiplash = 2 }
            local AIR_MODE = { Transcend = 1, Debilitate = 6 }

            local function char()     return lp.Character end
            local function info()     local c = char(); return c and c:FindFirstChild("Info") end
            local function moveset()  local c = char(); return c and c:FindFirstChild("Moveset") end
            local function humanoid() local c = char(); return c and c:FindFirstChildOfClass("Humanoid") end
            local function myHRP()    local c = char(); return c and c:FindFirstChild("HumanoidRootPart") end
            local function isToji()   local c = char(); return c and c:GetAttribute("Moveset") == "Toji" end
            local function alive()
                local c, h = char(), humanoid()
                return c and c.Parent and not c:GetAttribute("Dead") and h and h.Health > 0
            end
            local function stanceVal() local i = info(); return i and i:FindFirstChild("Stance") end
            local function stance()    local s = stanceVal(); return s and s.Value end
            local function airborne()
                local h = humanoid(); return h and h.FloorMaterial == Enum.Material.Air
            end
            local function hasFastSwap()
                local i = info(); return i and i:FindFirstChild("FastSwap") ~= nil
            end

            local function nearestEnemy(maxD)
                local hrp = myHRP(); if not hrp then return nil end
                local best, bestD = nil, maxD or T.range
                for _, v in ipairs(Players:GetPlayers()) do
                    if v ~= lp and v.Character and not v.Character:GetAttribute("Dead") then
                        local h2  = v.Character:FindFirstChild("HumanoidRootPart")
                        local hum = v.Character:FindFirstChildOfClass("Humanoid")
                        if h2 and hum and hum.Health > 0 then
                            local dd = (h2.Position - hrp.Position).Magnitude
                            if dd < bestD then bestD, best = dd, h2 end
                        end
                    end
                end
                local chars = workspace:FindFirstChild("Characters")
                if chars then
                    for _, m in ipairs(chars:GetChildren()) do
                        if m ~= char() and Players:GetPlayerFromCharacter(m) == nil
                            and string.find(string.lower(m.Name), "dummy", 1, true)
                            and not m:GetAttribute("Dead") then
                            local h2  = m:FindFirstChild("HumanoidRootPart")
                            local hum = m:FindFirstChildOfClass("Humanoid")
                            if h2 and hum and hum.Health > 0 then
                                local dd = (h2.Position - hrp.Position).Magnitude
                                if dd < bestD then bestD, best = dd, h2 end
                            end
                        end
                    end
                end
                return best
            end

            if tc and not getgenv().__TOJI_T_HOOKED then
                getgenv().__TOJI_T_HOOKED = true
                local origMouse = tc.GetMouseTarget
                tc.GetMouseTarget = function(self, range, a, b, ...)
                    if T.dashToEnemy and range == 100 and isToji() and alive() then
                        local t = nearestEnemy(T.range)
                        if t then return t.Position end
                    end
                    return origMouse(self, range, a, b, ...)
                end
                local origTarget = tc.GetTarget
                tc.GetTarget = function(self, ...)
                    if T.aimAbilities and isToji() and alive() then
                        local t = nearestEnemy(T.range)
                        if t and t.Parent then return t.Parent end
                    end
                    return origTarget(self, ...)
                end
                local origUseTool = tc.UseTool
                tc.UseTool = function(self, mv, action, ...)
                    if T.aerialVariant and action == "Activated" and isToji() and alive()
                        and mv and AIR_MODE[mv.Name] and mv:GetAttribute("Service") then
                        local ok, svc = pcall(function() return self:GetToolService(mv:GetAttribute("Service")) end)
                        if ok and svc and svc.Activated then
                            local arg
                            if AIR_MODE[mv.Name] == 6 then
                                local i = info()
                                arg = { true,
                                    (i and i:FindFirstChild("InDash")) and true or false,
                                    (i and i:FindFirstChild("InRoll")) and true or false }
                            else
                                arg = true
                            end
                            pcall(function() svc.Activated:Fire(mv, arg) end)
                            return
                        end
                    end
                    return origUseTool(self, mv, action, ...)
                end
            end

            local function mvByKey(k)
                local ms = moveset(); if not ms then return nil end
                for _, c in ipairs(ms:GetChildren()) do
                    if c:GetAttribute("Key") == k then return c end
                end
            end
            local function svcOf(mv)
                local ok, s = pcall(function() return tc:GetToolService(mv:GetAttribute("Service")) end)
                return ok and s or nil
            end
            local function argFor(mv)
                local m = ARG[mv.Name]
                if m == 1 then return airborne()
                elseif m == 2 then
                    local ok, t = pcall(function() return tc:GetTarget() end)
                    return ok and t or nil
                elseif m == 6 then
                    local i = info()
                    return { airborne(),
                        (i and i:FindFirstChild("InDash")) and true or false,
                        (i and i:FindFirstChild("InRoll")) and true or false }
                end
                return false
            end
            local function kitReady(target)
                local mv = mvByKey(3)
                return (mv and KIT[target] and KIT[target][mv.Name]) and true or false
            end

            local function glue(maxT, myToken)
                local t = nearestEnemy(T.range); if not t then return end
                local hum = humanoid(); if not hum then return end
                if pcontrols then pcall(function() pcontrols:Disable() end) end
                local t0, lastD, lastProg, jumped = os.clock(), math.huge, os.clock(), false
                while T.token == myToken and alive() and t.Parent and (os.clock() - t0) < maxT do
                    local p = myHRP(); if not p then break end
                    local v = t.Position - p.Position
                    local f = Vector3.new(v.X, 0, v.Z)
                    local mag = f.Magnitude
                    if mag <= T.glueDist then break end
                    if mag < lastD - 0.5 then lastD, lastProg = mag, os.clock()
                    elseif (os.clock() - lastProg) > 0.45 then
                        if not jumped then jumped = true; pcall(function() hum.Jump = true end); lastProg = os.clock()
                        else break end
                    end
                    hum:Move(f.Unit, false)
                    RunS.Heartbeat:Wait()
                end
                pcall(function() hum:Move(Vector3.zero, false) end)
                if pcontrols then pcall(function() pcontrols:Enable() end) end
            end

            local function waitSkill(maxT, myToken)
                local t0 = os.clock()
                while T.token == myToken and alive() and (os.clock() - t0) < maxT do
                    local i = info()
                    if i and not i:FindFirstChild("InSkill") and (os.clock() - t0) > 0.15 then break end
                    RunS.Heartbeat:Wait()
                end
            end

            local function m1(n, myToken)
                for _ = 1, (n or 1) do
                    if T.token ~= myToken or not alive() then return end
                    glue(0.8, myToken)
                    if tj and tj.Activated then pcall(function() tj.Activated:Fire(false) end) end
                    local t = os.clock()
                    while T.token == myToken and (os.clock() - t) < T.m1Gap do RunS.Heartbeat:Wait() end
                end
            end

            local function useKey(k, myToken, recast)
                glue(1.2, myToken)
                local mv = mvByKey(k); if not mv then return nil end
                local s = svcOf(mv); if not (s and s.Activated) then return nil end
                pcall(function() s.Activated:Fire(mv, argFor(mv)) end)
                if s.Deactivated then
                    task.delay(T.holdMs / 1000, function()
                        pcall(function() s.Deactivated:Fire(mv, false) end)
                    end)
                end
                if recast then
                    local t = os.clock()
                    while T.token == myToken and (os.clock() - t) < 0.45 do RunS.Heartbeat:Wait() end
                    pcall(function() s.Activated:Fire(mv, argFor(mv)) end)
                end
                waitSkill(1.2, myToken)
                return mv.Name
            end

            local function swapTo(target, myToken, maxWait)
                local sv = stanceVal(); if not (sv and tj and tj.RightActivated) then return false end
                local deadline = os.clock() + (maxWait or 7)
                while T.token == myToken and alive() and os.clock() < deadline do
                    if sv.Value == target and kitReady(target) then return true end
                    local i = info()
                    local blocked = i and (i:FindFirstChild("DisableSwap") or i:FindFirstChild("Stun"))
                    if not blocked and (hasFastSwap() or not (i and i:FindFirstChild("InSkill"))) then
                        local before = sv.Value
                        pcall(function() tj.RightActivated:Fire() end)
                        local t0 = os.clock()
                        while T.token == myToken and (os.clock() - t0) < 1.6 do
                            if sv.Value ~= before then break end
                            RunS.Heartbeat:Wait()
                        end
                        if sv.Value ~= before then
                            local t1 = os.clock()
                            while T.token == myToken and (os.clock() - t1) < 1.2 do
                                if kitReady(sv.Value) then break end
                                RunS.Heartbeat:Wait()
                            end
                        end
                    end
                    RunS.Heartbeat:Wait()
                end
                return sv.Value == target and kitReady(target)
            end

            local function releaseHolds()
                local ms = moveset(); if not ms then return end
                for _, mv in ipairs(ms:GetChildren()) do
                    if mv:GetAttribute("Key") and mv:GetAttribute("Service") then
                        local s = svcOf(mv)
                        if s and s.Deactivated then pcall(function() s.Deactivated:Fire(mv, false) end) end
                    end
                end
            end

            local function stopCombo()
                T.token += 1
                T.running = false
                releaseHolds()
                local h = humanoid()
                if h then pcall(function() h:Move(Vector3.zero, false) end) end
                if pcontrols then pcall(function() pcontrols:Enable() end) end
            end

            local function route(fn)
                return function()
                    if T.running or not (isToji() and alive()) then return end
                    T.running = true
                    T.token += 1
                    local myToken = T.token
                    task.spawn(function()
                        fn(myToken)
                        releaseHolds()
                        local h = humanoid()
                        if h then pcall(function() h:Move(Vector3.zero, false) end) end
                        if pcontrols then pcall(function() pcontrols:Enable() end) end
                        T.running = false
                    end)
                end
            end

            local chainAirJuggle = route(function(tk)
                m1(4, tk)
                useKey(3, tk)
                m1(2, tk)
                useKey(2, tk)
            end)

            local lassoTargetBack = route(function(tk)
                m1(4, tk)
                useKey(2, tk)
                m1(1, tk)
                useKey(3, tk, true)
            end)

            local ruptureIntoLasso = route(function(tk)
                m1(3, tk)
                useKey(3, tk, true)
                swapTo("COATM", tk, 4)
                useKey(2, tk)
                m1(3, tk)
            end)

            local katanaIntoTranscend = route(function(tk)
                useKey(3, tk)
                m1(3, tk)
                swapTo("ISOH", tk, 4)
                useKey(2, tk, true)
            end)

            local instantSwapFinisher = route(function(tk)
                useKey(3, tk)
                swapTo("ISOH", tk, 4)
                useKey(3, tk, true)
                swapTo("COATM", tk, 4)
                useKey(2, tk)
                useKey(3, tk)
            end)

            local STANCE_ROUTES = {
                COATM = { { "rChainJuggle", chainAirJuggle }, { "rLassoBack", lassoTargetBack } },
                ISOH  = { { "rRuptureLasso", ruptureIntoLasso } },
                SSK   = { { "rKatanaTrans", katanaIntoTranscend }, { "rInstantSwap", instantSwapFinisher } },
            }

            local function onStanceEntered(newStance)
                if T.running or not (isToji() and alive()) then return end
                local list = STANCE_ROUTES[newStance]; if not list then return end
                if not nearestEnemy(T.range) then return end
                for _, pair in ipairs(list) do
                    if T[pair[1]] then
                        local t0 = os.clock()
                        while (os.clock() - t0) < 1.2 do
                            if kitReady(newStance) then break end
                            RunS.Heartbeat:Wait()
                        end
                        pair[2]()
                        return
                    end
                end
            end

            do
                local conn
                local function bind()
                    local sv = stanceVal(); if not sv then return end
                    if conn then pcall(function() conn:Disconnect() end) end
                    conn = sv:GetPropertyChangedSignal("Value"):Connect(function()
                        local s = sv.Value
                        task.spawn(function() onStanceEntered(s) end)
                    end)
                end
                bind()
                lp.CharacterAdded:Connect(function()
                    task.wait(1.5)
                    bind()
                end)
            end

            getgenv().__TOJI_ROUTES = {
                ChainAirJuggle = chainAirJuggle,
                LassoTargetBack = lassoTargetBack,
                RuptureIntoLasso = ruptureIntoLasso,
                KatanaIntoTranscend = katanaIntoTranscend,
                InstantSwapFinisher = instantSwapFinisher,
                Stop = stopCombo,
            }

            task.spawn(function()
                while true do
                    if T.followLaunch and isToji() and alive() and tj and tj.Chase and not T.running then
                        local hrp = myHRP()
                        local t = hrp and nearestEnemy(T.range)
                        local i = info()
                        local blocked = i and (i:FindFirstChild("Stun") or i:FindFirstChild("NoDash") or i:FindFirstChild("Block"))
                        if t and not blocked and (t.Position - hrp.Position).Magnitude >= T.followMin then
                            local h = humanoid()
                            if h and not airborne() then
                                pcall(function() h.Jump = true end)
                                local t0 = os.clock()
                                while (os.clock() - t0) < 0.3 do
                                    if airborne() then break end
                                    RunS.Heartbeat:Wait()
                                end
                            end
                            pcall(function() tj.Chase:Fire(true, "Front", t.Position) end)
                            local w = os.clock()
                            while (os.clock() - w) < 0.8 do RunS.Heartbeat:Wait() end
                        end
                    end
                    RunS.Heartbeat:Wait()
                end
            end)

            Auto:AddSection("Toji - Chain (COATM)")
            Auto:AddToggle("Chain Air Juggle", false, function(on) T.rChainJuggle = on end)
            Auto:AddToggle("Lasso Target Back", false, function(on) T.rLassoBack = on end)

            Auto:AddSection("Toji - Spear (ISOH)")
            Auto:AddToggle("Rupture into Lasso", false, function(on) T.rRuptureLasso = on end)

            Auto:AddSection("Toji - Katana (SSK)")
            Auto:AddToggle("Katana into Transcend", false, function(on) T.rKatanaTrans = on end)
            Auto:AddToggle("Instant-Swap Finisher", false, function(on) T.rInstantSwap = on end)

            Auto:AddSection("Toji - Tactics")
            Auto:AddButton("Stop Combo", stopCombo)
            Auto:AddToggle("Dash Goes To Enemy", false, function(on) T.dashToEnemy = on end)
            Auto:AddToggle("Abilities Aim At Enemy", false, function(on) T.aimAbilities = on end)
            Auto:AddToggle("Aerial Variant On Your Moves", false, function(on) T.aerialVariant = on end)
            Auto:AddToggle("Follow Launched Target", false, function(on) T.followLaunch = on end)
            Auto:AddSlider("Range", 20, 120, T.range, function(v) T.range = v end)
            Auto:AddSlider("M1 Gap (ms)", 150, 600, math.floor(T.m1Gap * 1000), function(v) T.m1Gap = v / 1000 end)
            Auto:AddSlider("Charge Hold (ms)", 100, 1200, T.holdMs, function(v) T.holdMs = v end)
        end
		Auto:AddToggle("Auto Yuta BlackFlash", false, function(yutaBfOn)
			if yutaBfOn then
				game:GetService("RunService"):BindToRenderStep("Auto-YutaFlash", 0, function()
					local yutaIterFn, yutaIterState, yutaIterKey = pairs(workspace.Characters:GetChildren())
					local yutaCharIter = geniter(yutaIterFn, yutaIterState, yutaIterKey)
					local exitTo3
					local yutaTarget

					for _, v in yutaIterFn, yutaIterState, yutaIterKey do
						if v ~= game.Players.LocalPlayer.Character then
							local exitTo2
							local exitTo

							repeat
								local ok = not v:FindFirstChild("Info")

								if not ok then
									ok = not v.Info:FindFirstChild("InSkill") or not (v.Humanoid.Health < 7.8)
								end

								if not ok then
									exitTo2 = 1

									break
								end

								exitTo = nil

								while true do
									local nextYutaEntry = table.pack(yutaCharIter())

									if not nextYutaEntry[1] then
										break
									end

									v = nextYutaEntry[3]

									if v ~= game.Players.LocalPlayer.Character then
										exitTo = 1

										break
									end
								end
							until exitTo ~= 1

							if exitTo2 == 1 then
								if (v.HumanoidRootPart.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 50 then
									yutaTarget = v
									exitTo3 = 2

									break
								end
							else
								exitTo3 = 1

								break
							end
						end
					end

					if exitTo3 ~= 1 then
						if exitTo3 == 2 then
							local Activated = game.ReplicatedStorage.Knit.Knit.Services.ResoluteSlashService.RE.Activated
							local resoluteRemote = Activated
							local FireServer = Activated.FireServer

							while true do
								FireServer(resoluteRemote, game.Players.LocalPlayer.Character.Moveset:FindFirstChild("Resolute Slash"), yutaTarget)

								local exitTo4

								while true do
									local nextYutaEntry2 = table.pack(yutaCharIter())

									if not nextYutaEntry2[1] then
										break
									end

									yutaTarget = nextYutaEntry2[3]

									if yutaTarget ~= game.Players.LocalPlayer.Character then
										if yutaTarget:FindFirstChild("Info") then
											if yutaTarget.Info:FindFirstChild("InSkill") and yutaTarget.Humanoid.Health < 7.8 and (yutaTarget.HumanoidRootPart.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 50 then
												exitTo4 = 1

												break
											end
										end
									end
								end

								if exitTo4 ~= 1 then
									break
								end

								local Activated2 = game.ReplicatedStorage.Knit.Knit.Services.ResoluteSlashService.RE.Activated

								resoluteRemote = Activated2
								FireServer = Activated2.FireServer
							end
						end
					end
				end)
			else
				game:GetService("RunService"):UnbindFromRenderStep("Auto-YutaFlash")
			end
		end)
		Auto:AddToggle("Auto Yuta Teleport Kill Backflash", false, function(yutaTpKillOn)
			if yutaTpKillOn then
				variantConns.AutoYutaBlackFlash = game.ReplicatedStorage.Knit.Knit.Services.ResoluteSlashService.RE.Effects.OnClientEvent:Connect(function(...)
					local yutaEffectArgs = { ... }

					if yutaEffectArgs[1] == "BlackFlashWindup" then
						if yutaEffectArgs[2] == game.Players.LocalPlayer.Character then
							local validYutaTargets = {}

							for _, player in ipairs(Players:GetPlayers()) do
								if player ~= game.Players.LocalPlayer and player.Character then
									if not player.Character:GetAttribute("Dead") then
										if player.Character:FindFirstChild("HumanoidRootPart") then
											if player.Character:FindFirstChild("Humanoid") then
												table.insert(validYutaTargets, player)
											end
										end
									end
								end
							end

							if #validYutaTargets > 0 then
								variantConns.currentTarget = validYutaTargets[math.random(1, #validYutaTargets)]
								task.wait(0.7)

								if variantConns.currentTarget and variantConns.currentTarget.Character and game.Players.LocalPlayer.Character.Head.Anchored == false then
									game.Workspace.FallenPartsDestroyHeight = 100
									fastTeleport(CFrame.new(variantConns.currentTarget.Character.HumanoidRootPart.Position + variantConns.currentTarget.Character.Humanoid.MoveDirection * 0.8 * variantConns.currentTarget.Character.Humanoid.WalkSpeed, variantConns.currentTarget.Character.HumanoidRootPart.Position))
									task.wait(0.4)
									game.Workspace.FallenPartsDestroyHeight = -150
								end
							end
						end
					end
				end)
			else
				if variantConns.AutoYutaBlackFlash then
					variantConns.AutoYutaBlackFlash:Disconnect()
				end

				game:GetService("RunService"):UnbindFromRenderStep("Inf-Range")
				variantConns.currentTarget = nil
			end
		end)

		if game:GetService("Players").LocalPlayer.PlayerScripts.Controllers.Moveset.Custom:FindFirstChild("Chara") then
			Auto:AddToggle("Auto Chara Timing", false, function(charaTimingOn)
				local prevBarScale = 0

				if charaTimingOn then
					game:GetService("RunService"):BindToRenderStep("Auto-Time", 0, function()
						local UI = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("UI", true)

						if UI then
							if UI:FindFirstChild("Bar") then
								if UI.Bar:FindFirstChild("Line") then
									local Scale = UI.Bar.Line.Position.X.Scale

									if prevBarScale < 0.5 and Scale >= 0.5 then
										fireButtonConnections(UI.Bar:FindFirstChild("Hitbox"))
									end

									prevBarScale = Scale
								end
							end
						end
					end)
				else
					game:GetService("RunService"):UnbindFromRenderStep("Auto-Time")
				end
			end)
		end

		Auto:AddToggle("Auto Garuda Rebound", false, function(garudaReboundOn)
			if garudaReboundOn then
				variantConns.AutoGarudaRebound = game.ReplicatedStorage.Knit.Knit.Services.GarudaReboundService.RE.Effects.OnClientEvent:Connect(function(...)
					local garudaArgs = { ... }

					if garudaArgs[1] == "Recall" and garudaArgs[2] == game.Players.LocalPlayer.Character then
						if garudaArgs[5] == 0.1 then
							return
						end

						task.wait(math.max(garudaArgs[5] - math.clamp(0.1 + math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()) / 1000 * 0.6, 0.12, 0.35), 0))
						game.ReplicatedStorage.Knit.Knit.Services.GarudaReboundService.RE.Activated:FireServer(game.Players.LocalPlayer.Character.Moveset:FindFirstChild("Garuda Rebound"))
					end
				end)
			else
				variantConns.AutoGarudaRebound:Disconnect()
			end
		end)
		Auto:AddToggle("Auto Air Variant", false, function(autoAirOn)
			if autoAirOn then
				game:GetService("RunService"):BindToRenderStep("Auto-Air", 0, function()
					local infoIterFn, infoIterState, infoIterKey = pairs(game.Players.LocalPlayer.Character.Info:GetChildren())
					local infoChildIter = geniter(infoIterFn, infoIterState, infoIterKey)

					for _, v in infoIterFn, infoIterState, infoIterKey do
						if string.find(v.Name, "Air") then
							game:GetService("ReplicatedStorage").Knit.Knit.Services.LocustService.RE.RightActivated:FireServer()

							local Activated = game:GetService("ReplicatedStorage").Knit.Knit.Services.JudgeReachService.RE.Activated
							local judgeRemote = Activated
							local FireServer = Activated.FireServer
							local LocalPlayer = game.Players.LocalPlayer

							while true do
								FireServer(judgeRemote, LocalPlayer.Character.Moveset:FindFirstChild("Judgement's Reach"))

								local exitTo

								while true do
									local nextInfoEntry = table.pack(infoChildIter())

									if not nextInfoEntry[1] then
										break
									elseif string.find((nextInfoEntry[3]).Name, "Air") then
										exitTo = 1

										break
									end
								end

								if exitTo ~= 1 then
									break
								end

								game:GetService("ReplicatedStorage").Knit.Knit.Services.LocustService.RE.RightActivated:FireServer()

								local Activated2 = game:GetService("ReplicatedStorage").Knit.Knit.Services.JudgeReachService.RE.Activated

								judgeRemote = Activated2
								FireServer = Activated2.FireServer
								LocalPlayer = game.Players.LocalPlayer
							end

							return
						end
					end
				end)
			else
				game:GetService("RunService"):UnbindFromRenderStep("Auto-Air")
			end
		end)

		local connection3
		local lastAdaptUltTime = 0

		Auto:AddToggle("Auto Adapt", false, function(autoAdaptOn)
			if autoAdaptOn then
				connection3 = game:GetService("RunService").RenderStepped:Connect(function()
					for _, player in ipairs(game.Players:GetPlayers()) do
						if player ~= game.Players.LocalPlayer and player.Character then
							if player.Character:FindFirstChild("HumanoidRootPart") then
								if player.Character:FindFirstChild("Humanoid") then
									for _, v in ipairs(player.Character.Humanoid.Animator:GetPlayingAnimationTracks()) do
										if not v.Animation or v.Animation.AnimationId ~= "rbxassetid://132725601768618" or not ((player.Character.HumanoidRootPart.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 46) or not (v.TimePosition >= 0.4) then
											if v:GetAttribute("Triggered") then
												v:SetAttribute("Triggered", nil)
											end
										elseif not v:GetAttribute("Triggered") then
											v:SetAttribute("Triggered", true)

											local connection4

											connection4 = game:GetService("RunService").RenderStepped:Connect(function()
												if game.Players.LocalPlayer.PlayerGui:WaitForChild("Adaptation"):WaitForChild("Type").ImageColor3 == Color3.fromRGB(0, 255, 0) then
													connection4:Disconnect()
													game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MahoragaService"):WaitForChild("RE"):WaitForChild("RightActivated"):FireServer()
												end

												if os.clock() - lastAdaptUltTime >= 0.35 then
													lastAdaptUltTime = os.clock()
													game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MahoragaService"):WaitForChild("RE"):WaitForChild("Ultimate"):FireServer()
												end
											end)
										end
									end
								end
							end
						end
					end
				end)
			elseif connection3 then
				connection3:Disconnect()
				connection3 = nil
			end
		end)
		Auto:AddToggle("Auto Ambush", false, function(autoAmbushOn)
			if autoAmbushOn then
				variantConns.AutoAmbush1 = game.ReplicatedStorage.Knit.Knit.Services.AmbushService.RE.Effects.OnClientEvent:Connect(function(...)
					local ambushArgs = { ... }

					if ambushArgs[1] == "Stab" and ambushArgs[2] == game.Players.LocalPlayer.Character then
						game:GetService("ReplicatedStorage").Knit.Knit.Services.AmbushService.RE.Activated:FireServer(game:GetService("Players").LocalPlayer.Character.Moveset:FindFirstChild("Ambush"))
					end
				end)
			else
				variantConns.AutoAmbush1:Disconnect()
			end
		end)
		Auto:AddToggle("Auto Ratio", false, function(autoRatioOn)
			if autoRatioOn then
				variantConns.AutoRatio1 = game.ReplicatedStorage.Knit.Knit.Services.NanamiService.RE.Effects.OnClientEvent:Connect(function(...)
					local ratioArgs = { ... }

					if ratioArgs[1] == "SpawnRatio" and ratioArgs[2] == game.Players.LocalPlayer then
						task.wait(ratioArgs[6] * math.clamp(0.56 - (math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()) - 100) / 1000 * 0.9, 0.25, 0.85))
						game:GetService("ReplicatedStorage").Knit.Knit.Services.NanamiService.RE.RightActivated:FireServer()
					end
				end)
			else
				variantConns.AutoRatio1:Disconnect()
			end
		end)
		Auto:AddToggle("Auto Naoya Tech", false, function(naoyaTechOn)
			if naoyaTechOn then
				variantConns.AutoNaoyaTech = game.ReplicatedStorage.Knit.Knit.Services.BleedoutService.RE.Effects.OnClientEvent:Connect(function(...)
					local bleedoutArgs = { ... }

					if bleedoutArgs[1] == "Hit" and bleedoutArgs[2] == game.Players.LocalPlayer then
						task.wait(0.1)

						local now = tick()

						repeat
							task.wait()
							Camera.CFrame = CFrame.new(Camera.CFrame.Position + Camera.CFrame.RightVector * 0.22, Camera.CFrame.Position + Camera.CFrame.LookVector)
						until tick() - now >= 0.3
					end
				end)
			else
				variantConns.AutoNaoyaTech:Disconnect()
			end
		end)
		Auto:AddToggle("Auto ShutUp", false, function(autoShutUpOn)
			if autoShutUpOn then
				_G.SHUTUP = {}

				local function bindAutoShutUp(character)
					character:WaitForChild("Humanoid").AnimationPlayed:Connect(function(shutUpTrack)
						if shutUpTrack.Animation and shutUpTrack.Animation.AnimationId == "rbxassetid://79860101129549" then
							local HumanoidRootPart = character:WaitForChild("HumanoidRootPart")
							local Humanoid = character:WaitForChild("Humanoid")
							local ShutUp = getgenv().ShutUp

							getgenv().ShutUp = true
							Humanoid.AutoRotate = false
							HumanoidRootPart.CFrame = CFrame.new(HumanoidRootPart.Position, HumanoidRootPart.Position - HumanoidRootPart.CFrame.LookVector)
							task.delay(0.5, function()
								getgenv().ShutUp = ShutUp
								Humanoid.AutoRotate = true
							end)
						end
					end)
				end

				bindAutoShutUp(game:GetService("Players").LocalPlayer.Character)
				_G.SHUTUP_CHARCONN = game:GetService("Players").LocalPlayer.CharacterAdded:Connect(bindAutoShutUp)
			else
				if _G.SHUTUP then
					for _, v in ipairs(_G.SHUTUP) do
						if typeof(v) == "Instance" or typeof(v) == "RBXScriptConnection" then
							pcall(function()
								v:Disconnect()
							end)
						end
					end
				end

				if _G.SHUTUP_CHARCONN then
					pcall(function()
						_G.SHUTUP_CHARCONN:Disconnect()
					end)
				end
			end
		end)

		do
			Auto:AddDropdown("Swap Method", {
				"Closest",
				"Furthest",
				"Random"
			}, function(swapMethod)
				_G.SWAPMETHOD = swapMethod
			end, false, "Closest")
			Auto:AddToggle("Auto Swap Players", false, function(autoSwapOn)
				if autoSwapOn then
					variantConns.AutoSwapPlayers = game:GetService("ReplicatedStorage").Knit.Knit.Services.LapseBlueService.RE.Effects.OnClientEvent:Connect(function(...)
						local blueGrabArgs = { ... }

						if blueGrabArgs[1] == "BlueGrab" then
							local chosenSwapTarget

							if _G.SWAPMETHOD == "Random" then
								local randomSwapCandidates = {}

								for _, child in ipairs(workspace.Characters:GetChildren()) do
									if child ~= game.Players.LocalPlayer.Character and child ~= blueGrabArgs[2] and child:FindFirstChild("HumanoidRootPart") then
										table.insert(randomSwapCandidates, child)
									end
								end

								if #randomSwapCandidates > 0 then
									chosenSwapTarget = randomSwapCandidates[math.random(1, #randomSwapCandidates)]
								end
							elseif _G.SWAPMETHOD == "Furthest" then
								local furthestChar
								local maxSwapDist = 0

								for _, child in ipairs(workspace.Characters:GetChildren()) do
									if child ~= game.Players.LocalPlayer.Character and child ~= blueGrabArgs[2] and child:FindFirstChild("HumanoidRootPart") then
										local Magnitude = (child.HumanoidRootPart.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude

										if maxSwapDist < Magnitude then
											maxSwapDist = Magnitude
											furthestChar = child
										end
									end
								end

								chosenSwapTarget = furthestChar
							else
								local closestSwapChar
								local huge = math.huge

								for _, child in ipairs(workspace.Characters:GetChildren()) do
									if child ~= game.Players.LocalPlayer.Character and child ~= blueGrabArgs[2] and child:FindFirstChild("HumanoidRootPart") then
										local Magnitude = (child.HumanoidRootPart.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude

										if Magnitude < huge then
											huge = Magnitude
											closestSwapChar = child
										end
									end
								end

								chosenSwapTarget = closestSwapChar
							end

							if chosenSwapTarget then
								game:GetService("ReplicatedStorage").Knit.Knit.Services.TodoService.RE.RightActivated:FireServer(chosenSwapTarget)
							end
						end
					end)
				elseif variantConns.AutoSwapPlayers then
					variantConns.AutoSwapPlayers:Disconnect()
					variantConns.AutoSwapPlayers = nil
				end
			end)
		end

		Auto:AddToggle("Auto Perfect Swap", false, function(perfectSwapOn)
			if perfectSwapOn then
				_G.PERFECTSWAP = {}

				local function bindPerfectSwap(character)
					table.insert(_G.PERFECTSWAP, character:WaitForChild("Humanoid").AnimationPlayed:Connect(function(clapTrack)
						if clapTrack.Animation and (clapTrack.Animation.AnimationId == "rbxassetid://91074768993486" or clapTrack.Animation.AnimationId == "rbxassetid://131358603583212" or clapTrack.Animation.AnimationId == "rbxassetid://116040503139675") then
							local connection4

							connection4 = game.ReplicatedStorage.Knit.Knit.Services.TodoService.RE.Effects.OnClientEvent:Connect(function(...)
								local swapArgs = { ... }

								if swapArgs[1] == "Swap" or swapArgs[1] == "Swap2" then
									game.ReplicatedStorage.Knit.Knit.Services.TodoService.RE.Activated:FireServer(false)
									connection4:Disconnect()

									return
								elseif swapArgs[1] == "Fakeout" then
									game.ReplicatedStorage.Knit.Knit.Services.TodoService.RE.Activated:FireServer(false)
									connection4:Disconnect()
								end
							end)
							table.insert(_G.PERFECTSWAP, connection4)
						end
					end))
				end

				bindPerfectSwap(game:GetService("Players").LocalPlayer.Character)
				_G.PERFECTSWAP_CHARCONN = game:GetService("Players").LocalPlayer.CharacterAdded:Connect(bindPerfectSwap)
			else
				if _G.PERFECTSWAP then
					for _, v in ipairs(_G.PERFECTSWAP) do
						pcall(function()
							v:Disconnect()
						end)
					end
				end

				if _G.PERFECTSWAP_CHARCONN then
					pcall(function()
						_G.PERFECTSWAP_CHARCONN:Disconnect()
					end)
				end
			end
		end)
		Auto:AddToggle("Auto Earth Quake", false, function(autoEarthquakeOn)
			if autoEarthquakeOn then
				_G.EARTHQUAKE = {}

				local function bindAutoEarthquake(character)
					local connection4 = character:WaitForChild("Humanoid").AnimationPlayed:Connect(function(eqTrack)
						if eqTrack.Animation and eqTrack.Animation.AnimationId == "rbxassetid://85024950165903" then
							while eqTrack.IsPlaying and eqTrack.TimePosition < 0.7 do
								task.wait()
							end

							if eqTrack.IsPlaying then
								game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("EarthquakeService"):WaitForChild("RE"):WaitForChild("Deactivated"):FireServer(game:GetService("Players").LocalPlayer.Character.Moveset.Earthquake, false)
							end
						end
					end)

					table.insert(_G.EARTHQUAKE, connection4)
				end

				bindAutoEarthquake(game:GetService("Players").LocalPlayer.Character)
				_G.EARTHQUAKE_CHARCONN = game:GetService("Players").LocalPlayer.CharacterAdded:Connect(bindAutoEarthquake)
			else
				if _G.EARTHQUAKE then
					for _, v in ipairs(_G.EARTHQUAKE) do
						if typeof(v) == "RBXScriptConnection" then
							pcall(function()
								v:Disconnect()
							end)
						end
					end
				end

				if _G.EARTHQUAKE_CHARCONN then
					pcall(function()
						_G.EARTHQUAKE_CHARCONN:Disconnect()
					end)
				end
			end
		end)
		Auto:AddToggle("Auto Reversal Red Teleport", false, function(reversalRedOn)
			if reversalRedOn then
				_G.REVERSALRED = {}

				local function bindReversalRed(character)
					local function onRedAnimPlayed(redTrack)
						if redTrack.Animation and redTrack.Animation.AnimationId == "rbxassetid://137654778575373" then
							local redTarget = findClosestOnScreen()

							if redTarget then
								if game.Players.LocalPlayer.Character.HumanoidRootPart.Position.Y + 5 < redTarget.HumanoidRootPart.Position.Y then
									game:GetService("ReplicatedStorage").Knit.Knit.Services.GojoService.RE.RightActivated:FireServer(redTarget)

									return
								elseif redTarget:FindFirstChild("Info") then
									if redTarget.Info:FindFirstChild("InSkill") then
										game:GetService("ReplicatedStorage").Knit.Knit.Services.GojoService.RE.RightActivated:FireServer(redTarget)
									end
								end
							end
						end
					end

					local connection4 = character.Humanoid.AnimationPlayed:Connect(onRedAnimPlayed)

					table.insert(_G.REVERSALRED, connection4)
				end

				bindReversalRed(game.Players.LocalPlayer.Character)
				_G.REVERSALRED_CHARCONN = game.Players.LocalPlayer.CharacterAdded:Connect(bindReversalRed)
			else
				if _G.REVERSALRED then
					for _, v in ipairs(_G.REVERSALRED) do
						if typeof(v) == "Instance" or typeof(v) == "RBXScriptConnection" then
							pcall(function()
								v:Disconnect()
							end)
						end
					end
				end

				if _G.REVERSALRED_CHARCONN then
					pcall(function()
						_G.REVERSALRED_CHARCONN:Disconnect()
					end)
				end
			end
		end)
		Auto:AddToggle("Auto Nue variant", false, function(nueVariantOn)
			if nueVariantOn then
				_G.NUEVARIANT = {}

				local function bindNueVariant(character)
					local connection4 = character:WaitForChild("Humanoid").AnimationPlayed:Connect(function(nueTrack)
						if nueTrack.Animation and nueTrack.Animation.AnimationId == "rbxassetid://111077341852080" then
							game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MegumiService"):WaitForChild("RE"):WaitForChild("RightActivated"):FireServer()
						end
					end)

					table.insert(_G.NUEVARIANT, connection4)
				end

				bindNueVariant(game:GetService("Players").LocalPlayer.Character)
				_G.NUEVARIANT_CHARCONN = game:GetService("Players").LocalPlayer.CharacterAdded:Connect(bindNueVariant)
			else
				if _G.NUEVARIANT then
					for _, v in ipairs(_G.NUEVARIANT) do
						if typeof(v) == "Instance" or typeof(v) == "RBXScriptConnection" then
							pcall(function()
								v:Disconnect()
							end)
						end
					end
				end

				if _G.NUEVARIANT_CHARCONN then
					pcall(function()
						_G.NUEVARIANT_CHARCONN:Disconnect()
					end)
				end
			end
		end)
		Auto:AddToggle("Auto Frog variant", false, function(frogVariantOn)
			if frogVariantOn then
				_G.FROGVARIANT = {}

				local function bindFrogVariant(character)
					local connection4 = character:WaitForChild("Humanoid").AnimationPlayed:Connect(function(frogTrack)
						if frogTrack.Animation and frogTrack.Animation.AnimationId == "rbxassetid://116432619539029" then
							game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("NueService"):WaitForChild("RE"):WaitForChild("Activated"):FireServer(game:GetService("Players").LocalPlayer.Character.Moveset.Nue)
						end
					end)

					table.insert(_G.FROGVARIANT, connection4)
				end

				bindFrogVariant(game:GetService("Players").LocalPlayer.Character)
				_G.FROGVARIANT_CHARCONN = game:GetService("Players").LocalPlayer.CharacterAdded:Connect(bindFrogVariant)
			else
				if _G.FROGVARIANT then
					for _, v in ipairs(_G.FROGVARIANT) do
						if typeof(v) == "Instance" or typeof(v) == "RBXScriptConnection" then
							pcall(function()
								v:Disconnect()
							end)
						end
					end
				end

				if _G.FROGVARIANT_CHARCONN then
					pcall(function()
						_G.FROGVARIANT_CHARCONN:Disconnect()
					end)
				end
			end
		end)
		Auto:AddToggle("Auto World Slash", false, function(worldSlashOn)
			if worldSlashOn then
				_G.WORLDSLASH = {}

				local function bindWorldSlash(character)
					local connection4 = character:WaitForChild("Humanoid").AnimationPlayed:Connect(function(wsTrack)
						if wsTrack.Animation and wsTrack.Animation.AnimationId == "rbxassetid://131506102901134" and game.Players.LocalPlayer.PlayerGui.Main.Ultimate.Special.Fill.Size.X.Scale == 1 then
							game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("RushService"):WaitForChild("RE"):WaitForChild("Activated"):FireServer(game:GetService("Players").LocalPlayer.Character.Moveset.Rush)
							game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("FlameArrowService"):WaitForChild("RE"):WaitForChild("Activated"):FireServer(game:GetService("Players").LocalPlayer.Character.Moveset.Open)
							task.wait(0.8)
							game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("ItadoriService"):WaitForChild("RE"):WaitForChild("RightActivated"):FireServer()
						end
					end)

					table.insert(_G.WORLDSLASH, connection4)
				end

				bindWorldSlash(game:GetService("Players").LocalPlayer.Character)
				_G.WORLDSLASH_CHARCONN = game:GetService("Players").LocalPlayer.CharacterAdded:Connect(bindWorldSlash)
			else
				if _G.WORLDSLASH then
					for _, v in ipairs(_G.WORLDSLASH) do
						if typeof(v) == "Instance" or typeof(v) == "RBXScriptConnection" then
							pcall(function()
								v:Disconnect()
							end)
						end
					end
				end

				if _G.WORLDSLASH_CHARCONN then
					pcall(function()
						_G.WORLDSLASH_CHARCONN:Disconnect()
					end)
				end
			end
		end)
		Combat:AddSection("Combat Defense")
		Combat:AddToggle("Silent animations", false, function(silentAnimOn)
			if silentAnimOn then
				_G.SilentANIM = game:GetService("RunService").RenderStepped:Connect(function()
					for _, v in pairs(game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks()) do
						if v.Name == "FallAnim" or v.Name == "Animation1" or v.Name == "Animation2" or v.Name == "WalkAnim" or v.Name == "JumpAnim" or v.Name == "RunAnim" or v.Name == "idle" or v.Name == "walk" or v.Name == "walkL" or v.Name == "walkR" or v.Name == "sprint" or v.Name == "jump" or v.Name == "fall" or v.Name == "climb" or v.Name == "sit" or v.Name == "Land" or v.Name == "Roll" then
							v.Priority = Enum.AnimationPriority.Action2
						elseif v.Name == "ToolNoneAnim" and v.Animation.AnimationId ~= "rbxassetid://123456789" then
							v.Priority = Enum.AnimationPriority.Action3
						end
					end
				end)
			elseif _G.SilentANIM then
				_G.SilentANIM:Disconnect()
				_G.SilentANIM = nil
			end
		end)
		-- === Big Smoke Special (Client-Source Hooks) ===
		do
			local function pickBestEnemyHRP(maxDist)
				local myChar = Players.LocalPlayer.Character
				local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
				if not myHRP then return nil end

				if _G.targetPlayer and _G.targetPlayer.Character and not _G.targetPlayer.Character:GetAttribute("Dead") then
					local tHRP = _G.targetPlayer.Character:FindFirstChild("HumanoidRootPart")
					local tHum = _G.targetPlayer.Character:FindFirstChildOfClass("Humanoid")
					if tHRP and tHum and tHum.Health > 0 and (tHRP.Position - myHRP.Position).Magnitude <= (maxDist or 250) then
						return tHRP
					end
				end

				local onScreen = findClosestOnScreen()
				if onScreen and onScreen:FindFirstChild("HumanoidRootPart") and not onScreen:GetAttribute("Dead") then
					return onScreen.HumanoidRootPart
				end

				local bestHRP, bestD = nil, maxDist or 160
				for _, ch in ipairs(workspace.Characters:GetChildren()) do
					if ch ~= myChar and not ch:GetAttribute("Dead") and not ch:GetAttribute("NoProcess") then
						local hrp = ch:FindFirstChild("HumanoidRootPart")
						local hum = ch:FindFirstChildOfClass("Humanoid")
						if hrp and hum and hum.Health > 0 then
							local d = (hrp.Position - myHRP.Position).Magnitude
							if d < bestD then
								bestD = d
								bestHRP = hrp
							end
						end
					end
				end
				return bestHRP
			end

			-- 1) True Silent Aim via Remotes.GetClient (camera CFrame spoof without moving camera)
			local silentAimConn = nil
			local disabledGetClientConns = {}
			Combat:AddToggle("Silent Aim (GetClient)", false, function(on)
				local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
				local getClient = remotes and remotes:FindFirstChild("GetClient")
				if silentAimConn then
					silentAimConn:Disconnect()
					silentAimConn = nil
				end
				for _, c in ipairs(disabledGetClientConns) do
					pcall(function() c:Enable() end)
				end
				table.clear(disabledGetClientConns)

				if on and getClient then
					if getconnections then
						for _, c in ipairs(getconnections(getClient.OnClientEvent)) do
							pcall(function()
								c:Disable()
								table.insert(disabledGetClientConns, c)
							end)
						end
					end
					silentAimConn = getClient.OnClientEvent:Connect(function(replyRemote)
						if not (replyRemote and replyRemote.Parent) then return end
						local camCF = workspace.CurrentCamera.CFrame
						local targetHRP = pickBestEnemyHRP(250)
						if targetHRP then
							camCF = CFrame.lookAt(camCF.Position, targetHRP.Position)
						end
						pcall(function() replyRemote:FireServer(camCF) end)
					end)
				end
			end)

			-- 2) Instant QTE Win (Hiromi Final Judgement / BeamQTE direct mobile button signal spam)
			local instantQteConn = nil
			Combat:AddToggle("Instant QTE Win (Hiromi/Beam)", false, function(on)
				if instantQteConn then
					instantQteConn:Disconnect()
					instantQteConn = nil
				end
				if on then
					instantQteConn = RunService.Heartbeat:Connect(function()
						local pg = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
						if not pg then return end
						for _, gui in ipairs(pg:GetChildren()) do
							if gui.Name == "QTE" or gui.Name == "BeamQTE" then
								local mob = gui:FindFirstChild("QTE_MOBILE")
								if mob then
									for _ = 1, 6 do
										fireButtonConnections(mob)
									end
								end
							end
						end
					end)
				end
			end)

			-- 3) Skill Auto-Aim (Rika Throw tracking + Choso Blood Edge instant target lock)
			local skillAimConns = {}
			Combat:AddToggle("Skill Auto-Aim (Rika/BloodEdge)", false, function(on)
				for _, c in ipairs(skillAimConns) do
					pcall(function() c:Disconnect() end)
				end
				table.clear(skillAimConns)
				if not on then return end

				local rikaSvc = Services:FindFirstChild("RikaThrowService")
				if rikaSvc and rikaSvc:FindFirstChild("RE") and rikaSvc.RE:FindFirstChild("Effects") then
					table.insert(skillAimConns, rikaSvc.RE.Effects.OnClientEvent:Connect(function(ev, trackRemote, thrownPart)
						if ev == "TrackCamera" and typeof(trackRemote) == "Instance" and thrownPart then
							task.spawn(function()
								while trackRemote.Parent and not trackRemote:GetAttribute("Disabled") do
									local targetHRP = pickBestEnemyHRP(300)
									if targetHRP and thrownPart.Parent then
										local dir = targetHRP.Position - thrownPart.Position
										if dir.Magnitude > 0.1 then
											pcall(function() trackRemote:FireServer(dir.Unit) end)
										end
									end
									task.wait()
								end
							end)
						end
					end))
				end

				local bloodSvc = Services:FindFirstChild("BloodEdgeService")
				if bloodSvc and bloodSvc:FindFirstChild("RE") and bloodSvc.RE:FindFirstChild("Effects") then
					table.insert(skillAimConns, bloodSvc.RE.Effects.OnClientEvent:Connect(function(ev, caster, _, slamRemote)
						if ev == "Dash" and caster == Players.LocalPlayer.Character and typeof(slamRemote) == "Instance" then
							task.spawn(function()
								task.wait(0.15)
								if slamRemote.Parent then
									local targetHRP = pickBestEnemyHRP(120)
									if targetHRP then
										pcall(function() slamRemote:FireServer(targetHRP.Position) end)
									end
								end
							end)
						end
					end))
				end
			end)
		end
		Combat:AddToggle("Aim Assist", false, function(aimAssistOn)
			local ok, result = pcall(function()
				return require(game:GetService("ReplicatedStorage").Knit.Knit)
			end)

			if not ok or not result then
				return
			end

			ToolController = result.GetController("ToolController")

			local GetTarget = ToolController.GetTarget
			local GetMouseTarget = ToolController.GetMouseTarget

			if aimAssistOn then
				ToolController.GetTarget = function()
					local Character = game.Players.LocalPlayer.Character

					if not Character then
						return nil
					end

					local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

					if not HumanoidRootPart then
						return nil
					end

					local nearestAimTarget
					local huge = math.huge

					for _, v in workspace.Characters:GetChildren() do
						if v ~= Character then
							local HumanoidRootPart2 = v:FindFirstChild("HumanoidRootPart")
							local Humanoid = v:FindFirstChildOfClass("Humanoid")

							if HumanoidRootPart2 and Humanoid and Humanoid.Health > 0 then
								local Magnitude = (HumanoidRootPart.Position - HumanoidRootPart2.Position).Magnitude

								if Magnitude < huge then
									huge = Magnitude
									nearestAimTarget = v
								end
							end
						end
					end

					return nearestAimTarget
				end
				ToolController.GetMouseTarget = function(tcSelf, aimRange)
					local target = tcSelf:GetTarget()

					if target and target:FindFirstChild("HumanoidRootPart") and not target:GetAttribute("Dead") then
						return target.HumanoidRootPart.Position
					end

					return GetMouseTarget(tcSelf, aimRange)
				end
			else
				ToolController.GetTarget = GetTarget
				ToolController.GetMouseTarget = GetMouseTarget
			end
		end)
	end

    do
		local DashRequest
		local OrigDash
		local sideDashAssistEnabled = false
		local modifyDashCdEnabled = false
		local uDashDist = false

		Combat:AddToggle("Side Dash Assist", false, function(sideAssistOn)
			sideDashAssistEnabled = sideAssistOn
		end)
		Combat:AddToggle("Modify Dash Cooldown", false, function(modifyDashCdOn)
			modifyDashCdEnabled = modifyDashCdOn
		end)

		local genv = getgenv()
		local NoDashCoolDown = getgenv().NoDashCoolDown

		genv.NoDashCoolDown = NoDashCoolDown or 0.75
		Combat:AddSlider("Dash Cooldown", 0, 100, math.floor(getgenv().NoDashCoolDown * 100), function(dashCdPercent)
			getgenv().NoDashCoolDown = dashCdPercent / 100
		end)

		genv.FrontDashDist = genv.FrontDashDist or 100
		genv.SideDashDist = genv.SideDashDist or 100

		Combat:AddToggle("Modify Dash Distance", false, function(on)
			uDashDist = on
		end)
		Combat:AddSlider("Front Dash Distance (%)", 0, 600, genv.FrontDashDist, function(v)
			getgenv().FrontDashDist = v
		end)
		Combat:AddLabel("Original Front Dash: 100%")
		Combat:AddSlider("Dash Distance (%)", 0, 600, genv.SideDashDist, function(v)
			getgenv().SideDashDist = v
		end)
		Combat:AddLabel("Original Dash: 100%")

		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local Debris = game:GetService("Debris")
		local ok, result = pcall(function()
			return require(game.Players.LocalPlayer.PlayerScripts.Controllers.Character.MovementController)
		end)

		local frontDashUntil = 0
		local sideDashUntil = 0

		do
			local lastChar = nil
			local lastPos = nil

			RunService.Heartbeat:Connect(function()
				local char = game.Players.LocalPlayer.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				if not (char and hrp) then
					lastChar = nil
					lastPos = nil
					return
				end

				local curPos = hrp.Position
				if char ~= lastChar or not lastPos then
					lastChar = char
					lastPos = curPos
					return
				end

				if not uDashDist then
					lastPos = curPos
					return
				end

				local now = tick()
				local info = char:FindFirstChild("Info")
				local rag = char:GetAttribute("Ragdoll")
				local interrupted = (type(rag) == "number" and rag > 0)
					or (info and info:FindFirstChild("Knockback") ~= nil)
				if interrupted then
					frontDashUntil = 0
					sideDashUntil = 0
					lastPos = curPos
					return
				end

				local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
				local hasSideForce = torso and torso:FindFirstChild("MovementForce") ~= nil
				local hasFrontForce = hrp:FindFirstChild("SwingForce") ~= nil
				local hasAnyForce = hasSideForce or hasFrontForce
					or (hrp:FindFirstChildWhichIsA("BodyVelocity") ~= nil)
					or (hrp:FindFirstChildWhichIsA("LinearVelocity") ~= nil)
				local inDash = info and info:FindFirstChild("InDash") ~= nil

				local mode = nil
				if now <= sideDashUntil and (inDash or hasSideForce) then
					mode = "Dash"
				elseif now <= frontDashUntil and (hasFrontForce or inDash or hasAnyForce) then
					mode = "Front"
				end

				if mode then
					local pct = (mode == "Front") and (getgenv().FrontDashDist or 100) or (getgenv().SideDashDist or 100)
					local mult = pct / 100
					local step = Vector3.new(curPos.X - lastPos.X, 0, curPos.Z - lastPos.Z)
					local mag = step.Magnitude

					if mag > 0.001 and mag < 25 and math.abs(mult - 1) > 0.001 then
						local extra = step * (mult - 1)
						if mult > 1 and _G.MapParams then
							local hit = workspace:Raycast(curPos, extra.Unit * (extra.Magnitude + 1.5), _G.MapParams)
							if hit then
								local safe = math.max(0, (hit.Position - curPos).Magnitude - 1.5)
								extra = extra.Unit * safe
							end
						end
						if extra.Magnitude > 0.0005 then
							pcall(function()
								char:TranslateBy(extra)
							end)
						end
					end
				end

				lastPos = hrp.Position
			end)
		end

		if ok and result then
			local lastDashTime = 0
			local lastAssistDashTime = 0

			OrigDash = OrigDash or result.Dash
			result.Dash = function(self, plr, char, dir, ...)
				if plr == game.Players.LocalPlayer then
					if dir == "Front" then
						frontDashUntil = tick() + 0.45
					else
						sideDashUntil = tick() + 0.45
					end
				end
				return OrigDash(self, plr, char, dir, ...)
			end

			DashRequest = DashRequest or result.DashRequest
			result.DashRequest = function(mcSelf, ...)
				local now = tick()
				local isNaoya = game.Players.LocalPlayer:GetAttribute("Moveset") == "Naoya"
				local Character = game.Players.LocalPlayer.Character

				if not Character then
					return
				end

				local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
				local Humanoid = Character:FindFirstChildOfClass("Humanoid")

				if not HumanoidRootPart or not Humanoid then
					return
				end

				local MoveDirection = Humanoid.MoveDirection
				local CFrame_ = workspace.CurrentCamera.CFrame
				local Unit = Vector3.new(CFrame_.LookVector.X, 0, CFrame_.LookVector.Z).Unit
				local Unit2 = Vector3.new(CFrame_.RightVector.X, 0, CFrame_.RightVector.Z).Unit
				local forwardDot = MoveDirection:Dot(Unit)
				local rightDot = MoveDirection:Dot(Unit2)

				local rFwd = math.round(forwardDot)
				local rSide = math.round(rightDot)
				local reqDir = (rFwd == 1 and "Front")
					or (rFwd == -1 and "Back")
					or (rSide == 1 and "Right")
					or (rSide == -1 and "Left")
					or "Front"

				if reqDir == "Front" and not isNaoya then
					frontDashUntil = now + 1.05
				end

				local dashDirection

				if forwardDot > 0.5 then
					if not isNaoya then
						return DashRequest(mcSelf, ...)
					end

					dashDirection = "Front"
				elseif forwardDot < -0.5 then
					dashDirection = "Back"
				elseif rightDot > 0 then
					dashDirection = "Right"
				else
					dashDirection = "Left"
				end

				local assistTarget = findClosestOnScreen()
				local hasValidAssistTarget = false

				if assistTarget and assistTarget:FindFirstChild("HumanoidRootPart") and not assistTarget:FindFirstChildOfClass("Humanoid").FloorMaterial ~= Enum.Material.Air and assistTarget:GetAttribute("Ragdoll") == 0 then
					hasValidAssistTarget = true
				end

				if sideDashAssistEnabled and hasValidAssistTarget then
					local HumanoidRootPart2 = assistTarget.HumanoidRootPart

					if (HumanoidRootPart2.Position - HumanoidRootPart.Position).Magnitude <= 17 and HumanoidRootPart2.CFrame.LookVector:Dot((HumanoidRootPart.Position - HumanoidRootPart2.Position).Unit) > 0 and (dashDirection == "Right" or dashDirection == "Left") then
						if not (now - lastAssistDashTime < getgenv().NoDashCoolDown) then
							if not Character.Info:FindFirstChild("Stun") then
								if not Character.Info:FindFirstChild("Knockback") and not HumanoidRootPart:FindFirstChild("BurstIcon") then
									lastAssistDashTime = now

									local AssemblyLinearVelocity = HumanoidRootPart2.AssemblyLinearVelocity
									local Position = HumanoidRootPart2.Position
									local Magnitude = (Position - HumanoidRootPart.Position).Magnitude
									local assistSpeed = math.clamp(Magnitude * 5, 80, 120)
									local assistDuration = math.clamp(Magnitude / assistSpeed, 0.2, 0.45)
									local assistDestPos = Position + AssemblyLinearVelocity * assistDuration + HumanoidRootPart2.CFrame.LookVector * -5 + HumanoidRootPart.CFrame.RightVector * (dashDirection == "Right" and 2.5 or -2.5)
									local now2 = tick()
									local BodyVelocity = Instance.new("BodyVelocity")

									BodyVelocity.MaxForce = Vector3.new(1000000, 1000000, 1000000)
									BodyVelocity.P = 1000000
									BodyVelocity.Parent = HumanoidRootPart

									local dashAnimTrack = Humanoid:LoadAnimation(ReplicatedStorage.Animations.Misc.Movement["Dash" .. dashDirection])

									dashAnimTrack.Priority = Enum.AnimationPriority.Movement
									dashAnimTrack:Play()
									dashAnimTrack:AdjustSpeed(1.9)

									local Sound = Instance.new("Sound", HumanoidRootPart)

									Sound.SoundId = "rbxassetid://3929467229"
									Sound.Volume = 3
									Sound:Play()
									Debris:AddItem(Sound, 2)
									ReplicatedStorage.Knit.Knit.Services.MovementService.RE.Dash:FireServer(dashDirection)
									ReplicatedStorage.Knit.Knit.Services[game.Players.LocalPlayer:GetAttribute("Moveset") .. "Service"].RE.Activated:FireServer(false)

									local AutoRotate = Humanoid.AutoRotate

									Humanoid.AutoRotate = false
									task.spawn(function()
										while tick() - now2 < assistDuration do
											local dashProgress = (tick() - now2) / assistDuration
											local Position2 = HumanoidRootPart.Position
											local toDestVec = assistDestPos - Position2
											local speedCurveFactor = 1

											if dashProgress < 0.1 then
												speedCurveFactor = dashProgress / 0.1
											elseif dashProgress > 0.9 then
												speedCurveFactor = 1 - (dashProgress - 0.9) / 0.1
											end

											BodyVelocity.Velocity = toDestVec.Unit * assistSpeed * speedCurveFactor
											HumanoidRootPart.CFrame = CFrame.lookAt(Position2, HumanoidRootPart2.Position)
											game:GetService("RunService").Heartbeat:Wait()
										end
									end)
									task.delay(assistDuration, function()
										if BodyVelocity then
											BodyVelocity:Destroy()
										end

										Humanoid.AutoRotate = AutoRotate
									end)

									return
								end
							end
						end

						ReplicatedStorage.Knit.Knit.Services.MovementService.RE.Dash:FireServer(dashDirection, true)

						return
					end
				end

				if not modifyDashCdEnabled then
					return DashRequest(mcSelf, ...)
				end

				if not (now - lastDashTime < (isNaoya and dashDirection == "Front" and 0.3 or getgenv().NoDashCoolDown)) then
					if not Character.Info:FindFirstChild("Stun") then
						if not Character.Info:FindFirstChild("Knockback") and not HumanoidRootPart:FindFirstChild("BurstIcon") then
							if MoveDirection.Magnitude ~= 0 then
								lastDashTime = now
								mcSelf:Dash(game.Players.LocalPlayer, Character, dashDirection)
								ReplicatedStorage.Knit.Knit.Services.MovementService.RE.Dash:FireServer(dashDirection)

								return
							end

							if not isNaoya then
								return DashRequest(mcSelf, ...)
							end

							mcSelf:Dash(game.Players.LocalPlayer, Character, "Front")
							ReplicatedStorage.Knit.Knit.Services.MovementService.RE.Dash:FireServer("Front")
							lastDashTime = now

							return
						end
					end
				end

				ReplicatedStorage.Knit.Knit.Services.MovementService.RE.Dash:FireServer(dashDirection, true)
			end
		end

		Combat:AddToggle("No Parkour Cooldown", false, function(noParkourCdOn)
			if noParkourCdOn then
				local ok2, result2 = pcall(function()
					return require(game.Players.LocalPlayer.PlayerScripts.Controllers.Character.MovementController)
				end)

				if not ok2 or not result2 then
					Notify({
						Title = "UnSupported Feature.",
						Description = "Your Executor Does Not Support This Feature.",
						Duration = 5
					})

					return
				end

				game:GetService("RunService"):BindToRenderStep("Parkour-Inf", 0, function()
					debug.setupvalue(result2.Parkour, 2, 0)
				end)
			else
				game:GetService("RunService"):UnbindFromRenderStep("Parkour-Inf")
			end
		end)
	end

	Combat:AddToggle("Anti Ragdoll", false, function(antiRagdollOn)
		if antiRagdollOn == true then
			game:GetService("RunService"):BindToRenderStep("Anti-Ragdoll", 0, function()
				if game.Players.LocalPlayer.Character:GetAttribute("Ragdoll") == 1 then
					game.Players.LocalPlayer.Character:SetAttribute("Ragdoll", 0)
				end
			end)
		else
			game:GetService("RunService"):UnbindFromRenderStep("Anti-Ragdoll")
		end
	end)

	do
		local antiCounterBlocking = false

		local function isEnemyCounteringNearby()
			local Character = Players.LocalPlayer.Character

			if not Character then
				return false
			end

			local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")

			if not HumanoidRootPart then
				return false
			end

			for _, child in ipairs(workspace.Characters:GetChildren()) do
				if Players:GetPlayerFromCharacter(child) == Players.LocalPlayer then
					continue
				end

				local HumanoidRootPart2 = child:FindFirstChild("HumanoidRootPart")
				local Info = child:FindFirstChild("Info")

				if not HumanoidRootPart2 then
					continue
				end

				if not Info then
					continue
				end

				if not Info:FindFirstChild("Counter") then
					continue
				end

				if not ((HumanoidRootPart2.Position - HumanoidRootPart.Position).Magnitude <= 12) then
					continue
				end

				if HumanoidRootPart.CFrame.LookVector:Dot((HumanoidRootPart2.Position - HumanoidRootPart.Position).Unit) > 0.8 then
					return true
				end
			end

			return false
		end

		Combat:AddToggle("Anti Counter", false, function(antiCounterOn)
			if antiCounterOn then
				RunService:BindToRenderStep("Anti-Counter", 0, function()
					local shouldBlockCounter = isEnemyCounteringNearby()

					if not shouldBlockCounter or antiCounterBlocking then
						if not shouldBlockCounter and antiCounterBlocking then
							antiCounterBlocking = false
							Services.BlockService.RE.Deactivated:FireServer()
						end
					else
						antiCounterBlocking = true
						Services.BlockService.RE.Activated:FireServer()
					end
				end)
			else
				RunService:UnbindFromRenderStep("Anti-Counter")

				if antiCounterBlocking then
					antiCounterBlocking = false
					Services.BlockService.RE.Deactivated:FireServer()
				end
			end
		end)
	end

	do
		local connection3
		local inBlackHoleRange = false

		Combat:AddToggle("Anti BlackHole", false, function(antiBlackHoleOn)
			if antiBlackHoleOn then
				connection3 = game:GetService("RunService").RenderStepped:Connect(function()
					if not workspace.Effects:FindFirstChild("BlackHole") then
						if inBlackHoleRange then
							inBlackHoleRange = false
							unantistuff()
						end
					elseif not ((workspace.Effects.BlackHole.CFrame.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame.Position).Magnitude <= 100) then
						if inBlackHoleRange then
							inBlackHoleRange = false
							unantistuff()
						end
					elseif not inBlackHoleRange then
						inBlackHoleRange = true
						antistuff()
					end
				end)
			elseif connection3 then
				connection3:Disconnect()
				connection3 = nil
				inBlackHoleRange = false
			end
		end)
	end

	Combat:AddToggle("Anti Domain", false, function(antiDomainOn)
		if not antiDomainOn then
			if _G.AntiDomain then
				_G.AntiDomain:Disconnect()
				_G.AntiDomain = nil
			end
		elseif _G.antidomainMethod == "tp away" then
			_G.AntiDomain = game:GetService("RunService").RenderStepped:Connect(function()
				for _, player in pairs(game.Players:GetPlayers()) do
					if player ~= game.Players.LocalPlayer and player.Character then
						if player.Character.Info:FindFirstChild("DomainData") and (player.Character.HumanoidRootPart.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 48 then
							game.Players.LocalPlayer.Character.Humanoid.AutoRotate = false
							fastTeleport(CFrame.new(game.Players.LocalPlayer.Character.HumanoidRootPart.Position + game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame.LookVector.Unit * 30))
							task.wait()
							game.Players.LocalPlayer.Character.Humanoid.AutoRotate = true
						end
					end
				end
			end)
		elseif _G.antidomainMethod == "Hit And Tp Back" then
			_G.AntiDomain = game:GetService("RunService").RenderStepped:Connect(function()
				for _, player in pairs(game.Players:GetPlayers()) do
					if player ~= game.Players.LocalPlayer and player.Character then
						if player.Character.Info:FindFirstChild("DomainData") and (player.Character.HumanoidRootPart.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <= 48 then
							local Position = game.Players.LocalPlayer.Character.HumanoidRootPart.Position

							game.Players.LocalPlayer.Character.Humanoid.AutoRotate = false
							fastTeleport(CFrame.new(player.Character.HumanoidRootPart.Position - player.Character.HumanoidRootPart.CFrame.LookVector * 5, player.Character.HumanoidRootPart.Position))
							game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild(game.Players.LocalPlayer:GetAttribute("Moveset") .. "Service"):WaitForChild("RE"):WaitForChild("Activated"):FireServer(false)
							task.wait()
							game.Players.LocalPlayer.Character:MoveTo(Position)
							game.Players.LocalPlayer.Character.Humanoid.AutoRotate = true
						end
					end
				end
			end)
		end
	end)
	Combat:AddDropdown("Anti Domain Method", {
		"tp away",
		"Hit And Tp Back"
	}, function(antiDomainMethod)
		_G.antidomainMethod = antiDomainMethod
	end, false, "tp away")

	do
		local connection3
		local antiKillTriggered = false

		Combat:AddToggle("Anti Kill", false, function(antiKillOn)
			if antiKillOn then
				if not replicatesignal then
					Notify({
						Title = "TBO",
						Description = "Your executor does not support this feature.",
						Duration = 5
					})

					return
				end

				connection3 = game:GetService("RunService").RenderStepped:Connect(function()
					local Character = game.Players.LocalPlayer.Character
					local Humanoid = Character and Character:FindFirstChild("Humanoid")

					if Humanoid and Humanoid.Health <= 10 then
						if not antiKillTriggered then
							antiKillTriggered = true
							Camera.CameraType = Enum.CameraType.Scriptable
							getgenv().Respawnyea = true

							local connection4

							connection4 = game.Players.LocalPlayer.CharacterAdded:Connect(function()
								if FORCERESET then
									FORCERESET:Disconnect()
									FORCERESET = nil
								end

								getgenv().Respawnyea = false
								Camera.CameraType = Enum.CameraType.Custom
								antiKillTriggered = false
								connection4:Disconnect()
								connection4 = nil
							end)
							FORCERESET = game:GetService("RunService").Heartbeat:Connect(function()
								teleportHead(CFrame.new(0, -457, 0))
							end)
							task.wait(0.29)
							replicatesignal(Humanoid.ServerBreakJoints)
						end
					end
				end)
			else
				if connection3 then
					connection3:Disconnect()
					connection3 = nil
				end

				antiKillTriggered = false
			end
		end)
	end

	Combat:AddDropdown("Anti Stun Methods", {
		"Stun",
		"NoSprint",
		"NoJump",
		"Block"
	}, function(selectedStuns)
		_G.StunMethod = selectedStuns
	end, true, { "Stun" })
	Combat:AddToggle("Anti Stun", false, function(antiStunOn)
		if antiStunOn then
			game:GetService("RunService"):BindToRenderStep("Anti-Stun", 0, function()
				for _, v in ipairs(_G.StunMethod) do
					local stunFlag = game.Players.LocalPlayer.Character:FindFirstChild("Info"):FindFirstChild(v)

					if stunFlag then
						stunFlag:Destroy()
					end
				end
			end)
		else
			game:GetService("RunService"):UnbindFromRenderStep("Anti-Stun")
		end
	end)
	Teleports:AddSection("Patched currenctly")
	Teleports:AddButton("Blue Building", function()
		safeTeleport(CFrame.new(43, 183, 141))
	end)
	Teleports:AddButton("Mall", function()
		safeTeleport(CFrame.new(156, -30, -235))
	end)
	Teleports:AddButton("Shinjuku station", function()
		safeTeleport(CFrame.new(175, -10, 121))
	end)
	Teleports:AddButton("Shinjuku sewer", function()
		safeTeleport(CFrame.new(-146, -31, -66))
	end)
	Teleports:AddButton("Safe Place", function()
		safeTeleport(CFrame.new(-4, 50, 432))
	end)
	Teleports:AddButton("Teleport To a Random Domain", function()
		local domainPlayers = {}
		local Players2 = game:GetService("Players")

		for _, player in ipairs(Players2:GetPlayers()) do
			if player ~= game.Players.LocalPlayer and player.Character then
				if player.Character.Info:FindFirstChild("DomainTag") then
					table.insert(domainPlayers, player)
				end
			end
		end

		if #domainPlayers > 0 then
			local chosenDomainPlayer = domainPlayers[math.random(1, #domainPlayers)]

			if chosenDomainPlayer.Character then
				if chosenDomainPlayer.Character:FindFirstChild("HumanoidRootPart") then
					safeTeleport(chosenDomainPlayer.Character.HumanoidRootPart.CFrame)
				end
			end
		end
	end)
	Teleports:AddButton("Teleport To Dummy", function()
		safeTeleport(workspace.Characters.Dummy.HumanoidRootPart.CFrame)
	end)
	Teleports:AddButton("Unlock Position (stop holding)", function()
		if getgenv().TBOP_Unlock then getgenv().TBOP_Unlock() end
	end)

	local savedPosString

	Teleports:AddButton("Save Position", function()
		local Position = game.Players.LocalPlayer.Character.HumanoidRootPart.Position

		savedPosString = math.round(Position.X) .. ", " .. math.round(Position.Y) .. ", " .. math.round(Position.Z)

		if writefile and isfile then
			writefile("savedpos.txt", savedPosString)
		end
	end)
	Teleports:AddButton("Load Positon", function()
		if readfile and isfile and isfile("savedpos.txt") then
			savedPosString = readfile("savedpos.txt")
		end

		if savedPosString then
			local match, savedPosY, savedPosZ = savedPosString:match("([^,]+), ([^,]+), ([^,]+)")

			safeTeleport(CFrame.new(tonumber(match), tonumber(savedPosY), tonumber(savedPosZ)))
		end
	end)

	local trackedBodyPositions = {}
	local blackholeLockConns = {}
	local blackholeLockEnabled = false

	local function hijackBodyPosition(bodyPos, ownerHRP)
		bodyPos.D = 1250
		bodyPos.P = 10000
		bodyPos.MaxForce = Vector3.new(1000000, 1000000, 1000000)
		trackedBodyPositions[bodyPos] = true

		local connection3

		connection3 = RunService.RenderStepped:Connect(function()
			if not blackholeLockEnabled or not _G.targetPlayer then
				return
			end

			if not bodyPos.Parent or bodyPos.Parent ~= ownerHRP then
				trackedBodyPositions[bodyPos] = nil
				connection3:Disconnect()

				return
			end

			if (ownerHRP.Position - _G.targetPlayer.HumanoidRootPart.Position).Magnitude >= 1000 then
				return
			end

			bodyPos.Position = _G.targetPlayer.HumanoidRootPart.Position + Vector3.new(0, 0, 3)

			local now = tick()

			while true do
				RunService.Heartbeat:Wait()

				if (ownerHRP.Position - bodyPos.Position).Magnitude < 3 then
					break
				elseif tick() - now > 1.5 then
					break
				end
			end
		end)
		table.insert(blackholeLockConns, connection3)
	end
	local function watchBlackholeBodyPos(character)
		local LocalPlayer = Players.LocalPlayer
		local HumanoidRootPart = character:WaitForChild("HumanoidRootPart")

		HumanoidRootPart.ChildAdded:Connect(function(child)
			if blackholeLockEnabled then
				if child:IsA("BodyPosition") then
					local targetPlayer = _G.targetPlayer

					if targetPlayer and (HumanoidRootPart.Position - targetPlayer.HumanoidRootPart.Position).Magnitude >= 1000 then
						Notify({
							Description = targetPlayer.Name .. " or you is in a Domain",
							Title = "BlackHole Lock",
							Duration = 5
						})
					end

					hijackBodyPosition(child, HumanoidRootPart, LocalPlayer)
				end
			end
		end)

		for _, child in ipairs(HumanoidRootPart:GetChildren()) do
			if blackholeLockEnabled and child:IsA("BodyPosition") then
				hijackBodyPosition(child, HumanoidRootPart, LocalPlayer)
			end
		end
	end

	local LocalPlayer = Players.LocalPlayer

	if LocalPlayer.Character then
		watchBlackholeBodyPos(LocalPlayer.Character)
	end

	LocalPlayer.CharacterAdded:Connect(watchBlackholeBodyPos)
	Target:AddTargetTextBox()
	game.Players.PlayerRemoving:Connect(function(player)
		if player.Name == _G.targetPlayer.Name then
			Notify({
				Description = player.Name .. " has left.",
				Title = "TBO",
				Duration = 5
			})
		end
	end)
	game.Players.PlayerAdded:Connect(function(player)
		if player.Name == _G.targetPlayer.Name then
			_G.targetPlayer = player
			Notify({
				Description = player.Name .. " has Rejoined.",
				Title = "TBO",
				Duration = 5
			})
		end
	end)

	do
		local connection3

		Target:AddToggle("Inf Range", false, function(infRangeOn)
			if infRangeOn then
				local function tpToTarget()
					safeTeleport(_G.targetPlayer.Character.HumanoidRootPart.CFrame)
				end

				connection3 = game.Players.LocalPlayer.CharacterAdded:Connect(function()
					repeat
						task.wait()
					until game.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

					if infRangeOn then
						tpToTarget()
					end
				end)
				tpToTarget()
				game:GetService("RunService"):BindToRenderStep("Inf-Range", 0, function()
					if _G.targetPlayer then
						if _G.targetPlayer.Character then
							if _G.targetPlayer.Character:FindFirstChild("HumanoidRootPart") and not getgenv().Stop then
								fastTeleport(CFrame.new(_G.targetPlayer.Character.HumanoidRootPart.Position + _G.targetPlayer.Character.Humanoid.MoveDirection * 0.8 * _G.targetPlayer.Character.Humanoid.WalkSpeed - _G.targetPlayer.Character.HumanoidRootPart.CFrame.LookVector * 5, _G.targetPlayer.Character.HumanoidRootPart.Position))
							end
						end
					end
				end)
			else
				game:GetService("RunService"):UnbindFromRenderStep("Inf-Range")

				if connection3 then
					connection3:Disconnect()
					connection3 = nil
				end
			end
		end)

		local m1FarmConns = {}

		Target:AddToggle("M1 Farm", false, function(m1FarmOn)
			if m1FarmOn then
				game:GetService("RunService"):BindToRenderStep("M1-Farm", 0, function()
					game:GetService("ReplicatedStorage").Knit.Knit.Services[game.Players.LocalPlayer:GetAttribute("Moveset") .. "Service"].RE.Activated:FireServer(false)
				end)

				for _, child in ipairs(game:GetService("ReplicatedStorage").Knit.Knit.Services:GetChildren()) do
					if child:FindFirstChild("RE") then
						if child.RE:FindFirstChild("Effects") then
							table.insert(m1FarmConns, child.RE.Effects.OnClientEvent:Connect(function(...)
								local farmEffectArgs = { ... }

								if farmEffectArgs[1] == "Swing2" then
									if farmEffectArgs[2] == game.Players.LocalPlayer.Character and farmEffectArgs[3] == 3 then
										task.wait(0.3)

										if _G.targetPlayer and _G.targetPlayer.Character then
											getgenv().Stop = true
											safeTeleport(CFrame.new((0/0), (0/0), (0/0)))
											task.wait(0.3)
											getgenv().Stop = false
										end
									end
								end
							end))
						end
					end
				end
			else
				game:GetService("RunService"):UnbindFromRenderStep("M1-Farm")

				for _, v in ipairs(m1FarmConns) do
					v:Disconnect()
				end
			end
		end)
	end

	Target:AddDropdown("Move TP Method", {
		"Red",
		"Lapse Blue Max"
	}, function(moveTpMethods)
		_G.MoveMethod = moveTpMethods
	end, true, { "Red" })

	local connection3

	Target:AddToggle("Move TP", false, function(moveTpOn)
		if moveTpOn then
			connection3 = game:GetService("RunService").Heartbeat:Connect(function()
				if table.find(_G.MoveMethod, "Red") then
					if game.Players.LocalPlayer.Character.Info:FindFirstChild("RedTeleport") then
						teleportHead(_G.targetPlayer.Character.HumanoidRootPart.CFrame)
					end
				end

				if table.find(_G.MoveMethod, "Lapse Blue Max") then
					if game.Players.LocalPlayer.Character.Info:FindFirstChild("MaxHold") then
						if game.Players.LocalPlayer.Character.Info:FindFirstChild("NoSprint") then
							local HumanoidRootPart = _G.targetPlayer.Character.HumanoidRootPart

							teleportHead(CFrame.new(HumanoidRootPart.Position + HumanoidRootPart.CFrame.LookVector * -6, HumanoidRootPart.Position))
						end
					end
				end
			end)
		elseif connection3 then
			connection3:Disconnect()
			connection3 = nil
		end
	end)
	Target:AddToggle("Todo Bring (Swift Kick)", false, function(todoBringOn)
		if todoBringOn then
			if _G.SilentANIM then
				Notify({
					Description = "Please Disable Silent Animations For This To Work.",
					Title = "TBO",
					Duration = 5
				})
			end

			_G.TODOBRING = {}

			local function bindTodoBring(character)
				local connection4 = character:WaitForChild("Humanoid").AnimationPlayed:Connect(function(swiftKickTrack)
					if swiftKickTrack.Animation and swiftKickTrack.Animation.AnimationId == "rbxassetid://94720627091769" then
						while swiftKickTrack.IsPlaying do
							if swiftKickTrack.TimePosition < 1.7 then
								task.wait()

								continue
							end

							break
						end

						if swiftKickTrack.IsPlaying then
							_G.targetPlayer.Character.HumanoidRootPart.Size = Vector3.new(40, 40, 40)

							if game.Players.LocalPlayer.Character.Humanoid.AutoRotate == true then
								game.Players.LocalPlayer.Character.Humanoid.AutoRotate = false
							end

							fastTeleport(CFrame.new(_G.targetPlayer.Character.HumanoidRootPart.Position + _G.targetPlayer.Character.Humanoid.MoveDirection * 0.8 * _G.targetPlayer.Character.Humanoid.WalkSpeed - _G.targetPlayer.Character.HumanoidRootPart.CFrame.LookVector * 5, _G.targetPlayer.Character.HumanoidRootPart.Position))

							while swiftKickTrack.IsPlaying do
								task.wait()
							end

							_G.targetPlayer.Character.HumanoidRootPart.Size = Vector3.new(2, 2, 1)
							game.Players.LocalPlayer.Character.Humanoid.AutoRotate = true
						end
					end
				end)

				table.insert(_G.TODOBRING, connection4)
			end

			bindTodoBring(game:GetService("Players").LocalPlayer.Character)
			_G.TODOBRING_CHARCONN = game:GetService("Players").LocalPlayer.CharacterAdded:Connect(bindTodoBring)
		else
			if _G.TODOBRING then
				for _, v in ipairs(_G.TODOBRING) do
					if typeof(v) == "Instance" or typeof(v) == "RBXScriptConnection" then
						pcall(function()
							v:Disconnect()
						end)
					end
				end
			end

			if _G.TODOBRING_CHARCONN then
				pcall(function()
					_G.TODOBRING_CHARCONN:Disconnect()
				end)
			end
		end
	end)
	Target:AddToggle("Blackhole Lock", false, function(bhLockOn)
		blackholeLockEnabled = bhLockOn

		if not bhLockOn then
			for _, v in ipairs(blackholeLockConns) do
				if v and v.Disconnect then
					v:Disconnect()
				end
			end

			blackholeLockConns = {}
		end
	end)

	do
		local importJsonText = ""
		local configNameInput = ""
		local configList = {}
		local selectedConfig = ""
		local configDropdown

		local function refreshConfigDropdown()
			configList = lib:GetConfigs()

			if configDropdown then
				configDropdown:Clear()

				for _, v in ipairs(configList) do
					configDropdown:AddOption(v)
				end

				selectedConfig = configList[1] or ""
			end
		end

		pcall(function()
			configList = lib:GetConfigs()
			selectedConfig = configList[1] or ""
		end)

		local function onImportTextChanged(importText)
			importJsonText = importText
		end

		Configs:AddTextBox("Import Config", "Paste Config Here", onImportTextChanged)
		Configs:AddTextBox("Config Name", "Enter config name (optional)", function(nameText)
			configNameInput = nameText
		end)
		configDropdown = Configs:AddDropdown("Select Config", configList, function(chosenConfig)
			selectedConfig = chosenConfig
		end, false, "Select")
		Configs:AddButton("Save Config", function()
			pcall(function()
				local configFileName

				if not configNameInput or configNameInput == "" then
					configFileName = "TBO_CONFIG_" .. tostring(os.time()) .. ".json"
				else
					configFileName = lib:SanitizeFilename(configNameInput) .. ".json"
				end

				if lib:SaveConfig(configFileName) then
					refreshConfigDropdown()
					configNameInput = ""
				end
			end)
		end)
		Configs:AddButton("Load Config", function()
			pcall(function()
				if not importJsonText or importJsonText == "" then
					if selectedConfig and selectedConfig ~= "" then
						lib:LoadConfig(selectedConfig)
					end
				elseif lib:ImportConfig(importJsonText) then
					importJsonText = ""
				else
					Notify({
						Title = "TBO",
						Description = "Invalid JSON config.",
						Duration = 5
					})
				end
			end)
		end)
		Configs:AddToggle("Auto Load Config", false, function(autoLoadOn)
			pcall(function()
				if not autoLoadOn then
					lib:DisableAutoload()
				elseif not selectedConfig or selectedConfig == "" then
					lib:SetAutoloadConfig(lib.DEFAULT_CONFIG)
				else
					lib:SetAutoloadConfig(selectedConfig)
				end
			end)
		end)
		Configs:AddButton("Copy Config", function()
			pcall(function()
				if selectedConfig and selectedConfig ~= "" then
					local exportedJson = lib:ExportConfig(selectedConfig)

					if exportedJson then
						setclipboard(exportedJson)
					end
				end
			end)
		end)
		Configs:AddButton("Delete Config", function()
			pcall(function()
				if selectedConfig and selectedConfig ~= "" then
					lib:DeleteConfig(selectedConfig)
					refreshConfigDropdown()
				end
			end)
		end)
	end

	Configs:AddButton("Reset to Defaults", function()
		pcall(function()
			lib:ResetConfig()
		end)
	end)
	Extra:AddSection("Items")

	do
		local itemDisplayMap = {}
		local itemCounter = 0
		local selectedItemPart
		local connection4
		local itemDropdown = Extra:AddDropdown("Select Item", {}, function(selectedItemLabel)
			for k, v in pairs(itemDisplayMap) do
				if v == selectedItemLabel and k:IsA("BasePart") then
					selectedItemPart = k

					break
				end
			end
		end, false, "Select")

		Extra:AddButton("Pick Item", function()
			if selectedItemPart then
				if selectedItemPart:IsA("BasePart") then
					local connection5

					connection5 = game:GetService("RunService").Heartbeat:Connect(function()
						local ProximityPrompt = selectedItemPart:FindFirstChildOfClass("ProximityPrompt")

						if ProximityPrompt and ProximityPrompt.Enabled then
							teleportHead(selectedItemPart.CFrame)
							task.wait(0.1)
							fireproximityprompt(ProximityPrompt)
							task.wait(0.8)
							connection5:Disconnect()
						end
					end)
				end
			end
		end)
		Extra:AddToggle("Auto Pick Up", false, function(autoPickUpOn)
			if autoPickUpOn then
				connection4 = game:GetService("RunService").Heartbeat:Connect(function()
					if selectedItemPart and selectedItemPart:IsA("BasePart") then
						if not game.Players.LocalPlayer.Character.SetAssets:FindFirstChild(selectedItemPart.Name) then
							local ProximityPrompt = selectedItemPart:FindFirstChildOfClass("ProximityPrompt")

							if ProximityPrompt and ProximityPrompt.Enabled then
								teleportHead(selectedItemPart.CFrame)
								fireproximityprompt(ProximityPrompt)
							end
						end
					end
				end)
			elseif connection4 then
				connection4:Disconnect()
				connection4 = nil
			end
		end)

		local function registerItem(child)
			if child.Name == "ItemSpawns" then
				return
			end

			if itemDisplayMap[child] then
				return
			end

			if child.Position.Magnitude > 10000 then
				return
			end

			if not child:IsA("BasePart") then
				return
			end

			itemCounter += 1

			local uniqueItemLabel = child.Name .. string.rep(utf8.char(8203), itemCounter)

			itemDisplayMap[child] = uniqueItemLabel
			itemDropdown:AddOption(uniqueItemLabel)
		end
		local function unregisterItem(child)
			if itemDisplayMap[child] then
				itemDropdown:RemoveOption(itemDisplayMap[child])
				itemDisplayMap[child] = nil
			end
		end

		for _, child in pairs(workspace.Items:GetChildren()) do
			registerItem(child)
		end

		workspace.Items.ChildAdded:Connect(registerItem)
		workspace.Items.ChildRemoved:Connect(unregisterItem)
	end

	if workspace.Map.Core:FindFirstChild("CollabEventPlace") then
		local connection4
		local autoGetKnifeEnabled = false

		Extra:AddToggle("Auto Get Knife", false, function(autoKnifeOn)
			autoGetKnifeEnabled = autoKnifeOn

			if autoGetKnifeEnabled then
				connection4 = game:GetService("RunService").Heartbeat:Connect(function()
					if game.Players.LocalPlayer.Character.SetAssets:FindFirstChild("RealKnife") then
						return
					end

					local KnifeSpawner = workspace.Map.Core:FindFirstChild("CollabEventPlace"):FindFirstChild("KnifeSpawner")
					local ProximityPrompt = KnifeSpawner:FindFirstChildOfClass("ProximityPrompt")

					if ProximityPrompt then
						if ProximityPrompt.Enabled then
							safeTeleport(KnifeSpawner.CFrame)
							fireproximityprompt(ProximityPrompt)
						end
					end
				end)
			else
				connection4:Disconnect()
			end
		end)
	end

	if workspace.Map.Core:FindFirstChild("SnowPiles") then
		Extra:AddButton("Snowball", function()
			local connection4

			connection4 = game:GetService("RunService").Heartbeat:Connect(function()
				teleportHead(workspace.Map.Core.SnowPiles.Snow.CFrame)
				fireproximityprompt(workspace.Map.Core.SnowPiles.Snow:FindFirstChildOfClass("ProximityPrompt"))

				if game.Players.LocalPlayer.Character.SetAssets:FindFirstChild("Snowball") then
					connection4:Disconnect()
				end
			end)
		end)
	end

	Extra:AddSection("Extra Features")

	do
		local autoPlaySoundEnabled = false
		local autoPlayOnKillEnabled = false
		local emoteNames = {}
		local emoteSlotMap = {}
		local selectedEmoteSlot
		local Emote = game.Players.LocalPlayer.PlayerGui.Emotes.Emote
		local Emotes = Extra:AddDropdown("Emotes", emoteNames, function(selectedEmoteName)
			selectedEmoteSlot = emoteSlotMap[selectedEmoteName]
		end, false, "Select")
		local emoteButtonCache = {}

		RunService.Heartbeat:Connect(function()
			for _, child in ipairs(Emote:GetChildren()) do
				if string.find(child.Name, "Page") then
					for _, child2 in ipairs(child:GetChildren()) do
						if child2:FindFirstChild("EmoteName") then
							local Text = child2.EmoteName.Text
							local prevEmoteName = emoteButtonCache[child2]

							if Text ~= "None" and Text ~= prevEmoteName then
								if prevEmoteName then
									Emotes:RemoveOption(prevEmoteName)
									emoteSlotMap[prevEmoteName] = nil

									for i = #emoteNames, 1, -1 do
										if emoteNames[i] == prevEmoteName then
											table.remove(emoteNames, i)

											break
										end
									end
								end

								Emotes:AddOption(Text)
								emoteSlotMap[Text] = tonumber(child2.Name)
								emoteButtonCache[child2] = Text
							elseif Text == "None" then
								emoteButtonCache[child2] = Text
							end
						end
					end
				end
			end
		end)

		local soundboardList = {}
		local Id

		for k, v in pairs({
			[5775509840] = "waste of time",
			[6265242673] = "satoru gojo!!!",
			[6743603446] = "toji fushiguro",
			[7061190867] = "for real",
			[7061193663] = "yo its been a while",
			[7061369096] = "next",
			[7948969023] = "yowai mo",
			[10173613362] = "nanami sigh",
			[12917642257] = "don",
			[13997948756] = "angry",
			[15753185070] = "apologize",
			[15917626934] = "convergence",
			[16159090773] = "for real",
			[16363777391] = "huh",
			[18246120711] = "vibraslap",
			[18257697094] = "best friend",
			[18319797565] = "laugh",
			[18370175258] = "oi",
			[18680487885] = "sorry nanami",
			[18976119144] = "sata andagi",
			[71411567772779] = "what are you mahito",
			[78044670447386] = "idk this guy",
			[82476745705122] = "heavenly ramble",
			[89667437228243] = "yujiiiii",
			[96326653225562] = "where are you going",
			[97871211303571] = "mambo",
			[99137255050147] = "you did it",
			[100445971002729] = "stand proud",
			[105199432380841] = "mahito itadori",
			[106755448566954] = "hidoi na",
			[108907296117028] = "JACKPOT",
			[112599702984899] = "you cryin",
			[128755610900618] = "ganbare ganbare",
			[129622474979733] = "BEST FRIEND",
			[131371183130808] = "somethings off",
			[134719689134074] = "words are unnecessary",
			[136335654594541] = "disrespectful rush",
			[137318879402973] = "idiot"
		}) do
			table.insert(soundboardList, {
				Name = v,
				Id = k
			})
		end

		local function getSoundboardNames()
			local soundNames = {}

			for _, v in ipairs(soundboardList) do
				table.insert(soundNames, v.Name)
			end

			return soundNames
		end

		Extra:AddDropdown("Soundboard", getSoundboardNames(), function(selectedSoundName)
			for _, v in ipairs(soundboardList) do
				if v.Name == selectedSoundName then
					Id = v.Id

					break
				end
			end
		end, false, "Select")
		Extra:AddToggle("Auto Play", false, function(autoPlayOn)
			autoPlaySoundEnabled = autoPlayOn

			if autoPlaySoundEnabled and Id then
				game:GetService("RunService"):BindToRenderStep("Auto-SoundBoard", 0, function()
					game:GetService("ReplicatedStorage").Knit.Knit.Services.JoinService.RE.Talk:FireServer(Id)
				end)
			else
				game:GetService("RunService"):UnbindFromRenderStep("Auto-SoundBoard")
			end
		end)
		Extra:AddToggle("Auto Play On Kill", false, function(autoPlayKillOn)
			autoPlayOnKillEnabled = autoPlayKillOn
		end)

        do
        local u_bpkActive = false
        Extra:AddToggle("bring back normal hotbar", false, function(on)
            u_bpkActive = on
            local StarterGui = game:GetService("StarterGui")
            if on then
                task.spawn(function()
                    while u_bpkActive do
                        pcall(function()
                            StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true)
                        end)
                        task.wait(0.5)
                    end
                end)
            else
                pcall(function()
                    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
                end)
            end
        end)
        Extra:AddButton("give player funny liquid", function()
            addButton("Become george floyd", "5", Enum.KeyCode.Five, function()
                local Players = game:GetService("Players")
                local TweenService = game:GetService("TweenService")
                local RunService = game:GetService("RunService")

                local lp = speaker or Players.LocalPlayer
                local char = lp and lp.Character
                local hum: Humanoid = char and char:FindFirstChildOfClass("Humanoid")
                local animator: Animator = hum and hum:FindFirstChildOfClass("Animator")
                local rightArm = char and char:FindFirstChild("Right Arm")

                local function sendNotify(title, msg)
                    if notify then
                        notify(title, msg)
                    else
                        warn(title .. ": " .. msg)
                    end
                end

                if not char or not hum or not animator or not rightArm then return end
                if hum.Health <= 0 then sendNotify("Error", "You have to be alive to do fent") return end
                if hum.RigType ~= Enum.HumanoidRigType.R6 then sendNotify("Error", "Doing fent is R6 only, R15 rigs are more civilized") return end

                local handle = Instance.new("Part")
                local mesh = Instance.new("SpecialMesh")
                local weld = Instance.new("Weld")
                local anim = Instance.new("Animation")
                local gui = Instance.new("ScreenGui")
                local overlay = Instance.new("Frame")

                handle.Name = "FentHandle"
                handle.Size = Vector3.one
                handle.Massless = true
                handle.CanCollide, handle.CanTouch, handle.CanQuery = false, false, false

                mesh.MeshType = Enum.MeshType.FileMesh
                mesh.MeshId = "rbxassetid://122250743195815"
                mesh.TextureId = "rbxassetid://97378611424537"
                mesh.Scale = Vector3.one * 3
                mesh.Parent = handle

                weld.Part0 = rightArm
                weld.Part1 = handle
                weld.C0 = CFrame.new(0, -1, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
                weld.C1 = CFrame.Angles(0, 0, math.rad(90))
                weld.Parent = handle
                handle.Parent = char

                gui.ClipToDeviceSafeArea = false
                gui.ScreenInsets = Enum.ScreenInsets.None
                overlay.Size = UDim2.fromScale(1, 1)
                overlay.BackgroundTransparency = 0.7
                overlay.Parent = gui

                anim.AnimationId = "rbxassetid://27753183"
                local track: AnimationTrack = animator:LoadAnimation(anim)
                track:Play()
                
                track.Stopped:Once(function()
                    handle:Destroy()
                    anim:Destroy()

                    local duration = 15 
                    local fadeDuration = 2  

                    local con = RunService.RenderStepped:Connect(function()
                        overlay.BackgroundColor3 = Color3.fromHSV(tick() % 5 / 5, 1, 1)
                    end)

                    gui.Parent = lp.PlayerGui

                    gui.Destroying:Once(function()
                        if con then
                            con:Disconnect()
                            con = nil
                        end
                    end)

                    task.delay(duration - fadeDuration, function()
                        if not gui or not gui.Parent then return end

                        local tweenInfo = TweenInfo.new(fadeDuration, Enum.EasingStyle.Linear)
                        local fadeTween = TweenService:Create(overlay, tweenInfo, {
                            BackgroundTransparency = 1
                        })

                        fadeTween.Completed:Once(function()
                            if con then
                                con:Disconnect()
                                con = nil
                            end
                            gui:Destroy()
                        end)

                        fadeTween:Play()
                    end)
                end)
            end)
        end)
    end

		local leaderstats = game.Players.LocalPlayer:FindFirstChild("leaderstats")
		local Kills = leaderstats and leaderstats:FindFirstChild("Kills")

		if Kills then
			local lastKillCount = tonumber(Kills.Value) or 0

			Kills:GetPropertyChangedSignal("Value"):Connect(function()
				local currentKillCount = tonumber(Kills.Value)

				if currentKillCount and lastKillCount < currentKillCount and autoPlayOnKillEnabled then
					if selectedEmoteSlot then
						game:GetService("ReplicatedStorage").Knit.Knit.Services.EmoteService.RE.Emote:FireServer(selectedEmoteSlot)
					end

					if Id then
						game:GetService("ReplicatedStorage").Knit.Knit.Services.JoinService.RE.Talk:FireServer(Id)
					end
				end

				if currentKillCount then
					lastKillCount = currentKillCount
				end
			end)
		end

		do
			_G.DOMAIN_CHECK = false
			Extra:AddToggle("Domain Check", false, function(domainCheckOn)
				_G.DOMAIN_CHECK = domainCheckOn
			end)
			Extra:AddToggle("Gojo 0.2 domain Kill All", false, function(gojoKillAllOn)
				if gojoKillAllOn then
					_G.GOJOKILLALL = {}

					local function bindGojoKillAll(character)
						local connection4 = character:WaitForChild("Humanoid").AnimationPlayed:Connect(function(domainTrack)
							if domainTrack.Animation and domainTrack.Animation.AnimationId == "rbxassetid://116811846715462" then
								while domainTrack.IsPlaying and domainTrack.TimePosition < 1.6 do
									task.wait()
								end

								local function getDomainTargets()
									local domainTargetList = {}

									for _, player in ipairs(game.Players:GetPlayers()) do
										if player ~= game.Players.LocalPlayer and player.Character then
											if player.Character:FindFirstChild("HumanoidRootPart") then
												if not player.Character:GetAttribute("Dead") then
													if not _G.DOMAIN_CHECK then
														table.insert(domainTargetList, player)
													elseif (game.Players.LocalPlayer.Character.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude <= 800 then
														table.insert(domainTargetList, player)
													end
												end
											end
										end
									end

									return domainTargetList
								end

								if #getDomainTargets() > 0 then
									game.Players.LocalPlayer.Character.Humanoid:Move((game.Players.LocalPlayer.Character.HumanoidRootPart.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Unit, false)
								end

								task.spawn(function()
									while domainTrack.IsPlaying and domainTrack.TimePosition < 2.2 do
										task.wait()
									end

									while domainTrack.IsPlaying do
										local domainCandidates = getDomainTargets()

										if #domainCandidates > 0 then
											local Character = domainCandidates[math.random(1, #domainCandidates)].Character
											local HumanoidRootPart = Character.HumanoidRootPart
											local Humanoid = Character:FindFirstChild("Humanoid")

											if HumanoidRootPart and Humanoid then
												pcall(function()
													if domainTrack.TimePosition >= 11.65 then
														game.Players.LocalPlayer.Character.Humanoid:Move((game.Players.LocalPlayer.Character.HumanoidRootPart.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Unit, false)
													end
												end)
												fastTeleport(CFrame.new(HumanoidRootPart.Position + Humanoid.MoveDirection * 0.8 * Humanoid.WalkSpeed - HumanoidRootPart.CFrame.LookVector * 5, HumanoidRootPart.Position))
											end
										end

										task.wait()
									end
								end)
							end
						end)

						table.insert(_G.GOJOKILLALL, connection4)
					end

					bindGojoKillAll(game:GetService("Players").LocalPlayer.Character)
					_G.GOJOKILLALL_CHARCONN = game:GetService("Players").LocalPlayer.CharacterAdded:Connect(bindGojoKillAll)
				else
					if _G.GOJOKILLALL then
						for _, v in ipairs(_G.GOJOKILLALL) do
							if typeof(v) == "RBXScriptConnection" then
								pcall(function()
									v:Disconnect()
								end)
							end
						end
					end

					if _G.GOJOKILLALL_CHARCONN then
						pcall(function()
							_G.GOJOKILLALL_CHARCONN:Disconnect()
						end)
					end
				end
			end)

			local connection4
			local connection5
			local connection6
			local connection7
			local invisClone
			local invisActive = false
			local savedInvisState = {}

			Extra:AddToggle("Invisibility", false, function(invisEnabled)
				local function disablePrompt(promptObj)
					promptObj.Enabled = false
				end
				local function enablePrompt(promptObj)
					promptObj.Enabled = true
				end
				local function createInvisClone(sourceChar)
					sourceChar.Archivable = true

					local clone = sourceChar:Clone()

					clone.HumanoidRootPart.Anchored = false
					clone.Humanoid.WalkSpeed = 23

					for _, descendant in pairs(clone:GetDescendants()) do
						if descendant:IsA("BasePart") then
							descendant.CustomPhysicalProperties = PhysicalProperties.new(100, 2, 0.5, 100, 1)
							descendant.CanCollide = false
							descendant.Transparency = 1

							local Decal = descendant:FindFirstChildOfClass("Decal")

							if Decal then
								Decal.Transparency = 1
							end
						elseif descendant:IsA("Humanoid") then
							descendant.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
						elseif descendant:IsA("ForceField") then
							descendant:Destroy()
						end
					end

					clone.Parent = sourceChar
					clone.HumanoidRootPart.CFrame = sourceChar.HumanoidRootPart.CFrame
					sourceChar.Archivable = false

					return clone
				end
				local function disableInvisibility()
					if not invisActive and not invisClone then
						return
					end
					invisActive = false

					if connection4 then
						connection4:Disconnect()
						connection4 = nil
					end

					if connection5 then
						connection5:Disconnect()
						connection5 = nil
					end

					if connection7 then
						connection7:Disconnect()
						connection7 = nil
					end

					if invisClone then
						invisClone:Destroy()
						invisClone = nil
					end

					for _, descendant in ipairs(workspace:GetDescendants()) do
						if descendant:IsA("ProximityPrompt") then
							enablePrompt(descendant)
						end
					end

					local Character = Players.LocalPlayer.Character
					if Character then
						workspace.CurrentCamera.CameraSubject = Character:FindFirstChildOfClass("Humanoid") or Character
						for inst, st in pairs(savedInvisState) do
							if inst and inst.Parent then
								pcall(function()
									inst.Transparency = st.Transparency
									if st.CanCollide ~= nil then
										inst.CanCollide = st.CanCollide
									end
								end)
							end
						end
					end
					table.clear(savedInvisState)
				end
				local function enableInvisibility(invisChar)
					disableInvisibility()
					if not invisChar then return end
					invisActive = true

					for _, descendant in ipairs(workspace:GetDescendants()) do
						if descendant:IsA("ProximityPrompt") then
							disablePrompt(descendant)
						end
					end

					connection7 = workspace.DescendantAdded:Connect(function(descendant)
						if descendant:IsA("ProximityPrompt") then
							disablePrompt(descendant)
						end
					end)

					for _, descendant in ipairs(invisChar:GetDescendants()) do
						if descendant:IsA("BasePart") then
							savedInvisState[descendant] = { Transparency = descendant.Transparency, CanCollide = descendant.CanCollide }
							descendant.Transparency = 1
							descendant.CanCollide = false
						elseif descendant:IsA("Decal") then
							savedInvisState[descendant] = { Transparency = descendant.Transparency }
							descendant.Transparency = 1
						end
					end

					invisClone = createInvisClone(invisChar)
					workspace.CurrentCamera.CameraSubject = invisClone
					connection4 = RunService.Stepped:Connect(function()
						for _, descendant in ipairs(invisChar:GetDescendants()) do
							if descendant:IsA("BasePart") then
								descendant.CanCollide = false
							end
						end
					end)
					connection5 = RunService.RenderStepped:Connect(function()
						invisClone.Humanoid.Jump = invisChar.Humanoid.Jump
						invisClone.Humanoid:Move(invisChar.Humanoid.MoveDirection, false)
						invisChar.HumanoidRootPart.CFrame = invisClone.HumanoidRootPart.CFrame
					end)
				end

				if connection6 then
					connection6:Disconnect()
				end

				connection6 = Players.LocalPlayer.CharacterAdded:Connect(function(character)
					character:WaitForChild("HumanoidRootPart")
					task.wait(0.13)

					if invisEnabled then
						enableInvisibility(character)
					end
				end)

				if invisEnabled then
					enableInvisibility(Players.LocalPlayer.Character)
				else
					disableInvisibility()
				end
			end)
		end

		do
			Extra:AddToggle("Set Low Hp", false, function(setLowHpOn)
				if setLowHpOn then
					if not replicatesignal then
						Notify({
							Title = "TBO",
							Description = "Your executor does not support this feature.",
							Duration = 5
						})

						return
					end

					RunService:BindToRenderStep("LowHp", 0, function()
						replicatesignal(game.Players.LocalPlayer.Kill)
					end)
				else
					RunService:UnbindFromRenderStep("LowHp")
				end
			end)
		end

		local instantBlackholeActive = false
		local blackholeLoopToken = 0
		local yukiConns = {}

		Extra:AddToggle("Instant Blackhole", false, function(instantBhOn)
			local blackholePulseSeq = {
				{
					t = 0,
					a = "on"
				},
				{
					t = 0.05,
					a = "off"
				},
				{
					t = 0.1,
					a = "on"
				},
				{
					t = 0.15,
					a = "off"
				}
			}

			local function stopInstantBlackhole()
				instantBlackholeActive = false
				blackholeLoopToken += 1

				for _, v in ipairs(yukiConns) do
					if v then
						v:Disconnect()
					end
				end

				yukiConns = {}
			end
			local function runBlackholePulse()
				blackholeLoopToken += 1

				local myBhToken = blackholeLoopToken

				while true do
					if not instantBlackholeActive or myBhToken ~= blackholeLoopToken then
						return
					end

					local now = tick()

					for _, v in ipairs(blackholePulseSeq) do
						if not instantBlackholeActive or myBhToken ~= blackholeLoopToken then
							return
						end

						local bhWaitRemaining = v.t / 100 - (tick() - now)

						if bhWaitRemaining > 0 then
							task.wait(bhWaitRemaining)
						end

						if v.a == "on" then
							game:GetService("ReplicatedStorage").Knit.Knit.Services.YukiService.RE.RightActivated:FireServer(workspace.Characters.Dummy)
						else
							game:GetService("ReplicatedStorage").Knit.Knit.Services.YukiService.RE.RightDeactivated:FireServer()
						end
					end
				end
			end
			local function bindInstantBlackhole(character)
				stopInstantBlackhole()
				instantBlackholeActive = true

				if character:WaitForChild("HumanoidRootPart"):FindFirstChild("GrabOST") then
					runBlackholePulse()
				end

				table.insert(yukiConns, character:WaitForChild("HumanoidRootPart").ChildAdded:Connect(function(child)
					if child.Name == "GrabOST" and instantBlackholeActive then
						runBlackholePulse()
					end
				end))
				table.insert(yukiConns, character:WaitForChild("Humanoid").Died:Connect(function()
					stopInstantBlackhole()
				end))
			end

			stopInstantBlackhole()

			if instantBhOn then
				bindInstantBlackhole(game.Players.LocalPlayer.Character)
				table.insert(yukiConns, game.Players.LocalPlayer.CharacterAdded:Connect(bindInstantBlackhole))
			end
		end)

		local yukiChargeEnabled = false

		Extra:AddToggle("Yuki Instant Charge", false, function(yukiChargeOn)
			yukiChargeEnabled = yukiChargeOn

			if yukiChargeEnabled then
				local chargePulseSeq = {
					{
						t = 0,
						a = "on"
					},
					{
						t = 0.05,
						a = "off"
					},
					{
						t = 0.1,
						a = "on"
					},
					{
						t = 0.15,
						a = "off"
					}
				}

				local function runYukiChargePulse()
					local HumanoidRootPart = game.Players.LocalPlayer.Character.HumanoidRootPart

					if not game.Players.LocalPlayer.Character.Info:FindFirstChild("InSkill") then
						if game:GetService("Players").LocalPlayer.PlayerGui.Main.Controls.Ultimate.Special.Fill.Size == UDim2.new(1, 0, 1, 0) then
							while true do
								if not yukiChargeEnabled or HumanoidRootPart:FindFirstChild("Finish") or HumanoidRootPart:FindFirstChild("GrabOST") then
									return
								end

								local now = tick()

								for _, v in ipairs(chargePulseSeq) do
									if not yukiChargeEnabled or HumanoidRootPart:FindFirstChild("Finish") or HumanoidRootPart:FindFirstChild("GrabOST") then
										return
									end

									local chargeWaitRemaining = v.t / 100 - (tick() - now)

									if chargeWaitRemaining > 0 then
										task.wait(chargeWaitRemaining)
									end

									if v.a == "on" then
										game:GetService("ReplicatedStorage").Knit.Knit.Services.YukiService.RE.RightActivated:FireServer(workspace.Characters.Dummy)
									else
										game:GetService("ReplicatedStorage").Knit.Knit.Services.YukiService.RE.RightDeactivated:FireServer()
									end
								end
							end
						end
					end
				end

				table.insert(yukiConns, game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
					if gameProcessed then
						return
					end

					if input.KeyCode == Enum.KeyCode.R and yukiChargeEnabled then
						task.spawn(runYukiChargePulse)
					end
				end))
				table.insert(yukiConns, game.Players.LocalPlayer.PlayerGui.Controls.Mobile.Jump.Special.MouseButton1Click:Connect(function()
					if yukiChargeEnabled then
						task.spawn(runYukiChargePulse)
					end
				end))
			else
				for _, v in ipairs(yukiConns) do
					v:Disconnect()
				end

				table.clear(yukiConns)
			end
		end)
		getgenv().__BirdControlOldNamecall = getgenv().__BirdControlOldNamecall or getrawmetatable(game).__namecall

		local genv = getgenv()

		genv.__BirdControlState = getgenv().__BirdControlState or {
			connections = {},
			part = nil,
			remote = nil
		}
		Extra:AddToggle("Bird Control", false, function(birdControlOn)
			local Effects = workspace:WaitForChild("Effects")
			local __BirdControlState = getgenv().__BirdControlState
			local connections = __BirdControlState.connections
			local gameMeta = getrawmetatable(game)

			setreadonly(gameMeta, false)

			local __BirdControlOldNamecall = getgenv().__BirdControlOldNamecall
			local ok, result = pcall(function()
				return require(Players.LocalPlayer.PlayerScripts.PlayerModule.ControlModule)
			end)

			if not ok or typeof(result) ~= "table" then
				Notify({
					Title = "UnSupported Feature.",
					Description = "Your Executor Does Not Support This Feature.",
					Duration = 5
				})

				return
			end

			local controlModule = result

			local function disconnectBirdConns()
				for _, connection4 in ipairs(connections) do
					connection4:Disconnect()
				end

				table.clear(connections)
			end
			local function cleanupBirdPart()
				if __BirdControlState.part then
					__BirdControlState.part:Destroy()
					__BirdControlState.part = nil
				end

				local Character = Players.LocalPlayer.Character

				if Character then
					local Humanoid = Character:FindFirstChildOfClass("Humanoid")

					if Humanoid then
						Camera.CameraSubject = Humanoid
					end
				end
			end

			if not birdControlOn then
				disconnectBirdConns()
				cleanupBirdPart()
				__BirdControlState.remote = nil
				gameMeta.__namecall = __BirdControlOldNamecall

				return
			end

			disconnectBirdConns()
			cleanupBirdPart()

			local function attachToCrow(crowModel)
				local HumanoidRootPart = crowModel:WaitForChild("HumanoidRootPart")

				task.wait(0.93)

				if not birdControlOn then
					return
				end

				if not crowModel or not crowModel.Parent then
					return
				end

				cleanupBirdPart()

				local Part = Instance.new("Part")

				Part.Size = Vector3.new(1, 1, 1)
				Part.Transparency = 1
				Part.Anchored = true
				Part.CanCollide = false
				Part.Position = HumanoidRootPart.Position
				Part.Parent = workspace
				__BirdControlState.part = Part
				Camera.CameraSubject = Part

				local Attachment = Instance.new("Attachment")

				Attachment.Parent = HumanoidRootPart

				local Attachment2 = Instance.new("Attachment")

				Attachment2.Parent = Part

				local Beam = Instance.new("Beam")

				Beam.Attachment0 = Attachment
				Beam.Attachment1 = Attachment2
				Beam.Width0 = 0.1
				Beam.Width1 = 0.1
				Beam.FaceCamera = true
				Beam.Parent = Part
				table.insert(connections, crowModel.Destroying:Connect(function()
					Attachment:Destroy()
					Attachment2:Destroy()
					Beam:Destroy()
					cleanupBirdPart()
				end))
			end
			local function tryAttachExistingCrow()
				if __BirdControlState.remote and Effects:FindFirstChild("Crow") then
					attachToCrow(Effects.Crow)
				end
			end
			local function watchControlRemote(infoFolder)
				for _, child in ipairs(infoFolder:GetChildren()) do
					if child.Name == "ControlRemote" then
						__BirdControlState.remote = child
						tryAttachExistingCrow()
					end
				end

				table.insert(connections, infoFolder.ChildAdded:Connect(function(child)
					if child.Name == "ControlRemote" then
						__BirdControlState.remote = child
						tryAttachExistingCrow()
					end
				end))
				table.insert(connections, infoFolder.ChildRemoved:Connect(function(child)
					if child == __BirdControlState.remote then
						__BirdControlState.remote = nil
						cleanupBirdPart()
					end
				end))
			end
			local function bindBirdControlChar(character)
				local Info = character:WaitForChild("Info")

				watchControlRemote(Info)
			end

			if Players.LocalPlayer.Character then
				bindBirdControlChar(Players.LocalPlayer.Character)
			end

			table.insert(connections, Players.LocalPlayer.CharacterAdded:Connect(bindBirdControlChar))
			table.insert(connections, Effects.ChildAdded:Connect(function(child)
				if child.Name == "Crow" and __BirdControlState.remote then
					task.defer(function()
						attachToCrow(child)
					end)
				end
			end))
			table.insert(connections, RunService.RenderStepped:Connect(function()
				if not birdControlOn then
					return
				end

				if __BirdControlState.part then
					Camera.CameraSubject = __BirdControlState.part

					local moveVector = controlModule:GetMoveVector()

					if moveVector.Magnitude > 0 then
						local part = __BirdControlState.part

						part.Position += Camera.CFrame.RightVector * moveVector.X + Camera.CFrame.LookVector * -moveVector.Z * 2
					end
				end
			end))
			gameMeta.__namecall = newcclosure(function(ncSelf, ...)
				local methodName = getnamecallmethod()

				if not __BirdControlState.remote or not birdControlOn or not __BirdControlState.part or ncSelf ~= __BirdControlState.remote or methodName ~= "FireServer" then
					return __BirdControlOldNamecall(ncSelf, ...)
				end

				local fireArgs = { ... }

				if typeof(fireArgs[1]) == "Vector3" then
					fireArgs[1] = __BirdControlState.part.Position
				end

				return __BirdControlOldNamecall(ncSelf, unpack(fireArgs))
			end)
		end)

		local cooldownBillboards = {}
		local connection4

		Extra:AddToggle("Cooldown Viewer", false, function(cdViewerOn)
			if cdViewerOn then
				connection4 = game:GetService("RunService").Heartbeat:Connect(function()
					for _, player in ipairs(Players:GetPlayers()) do
						if player ~= Players.LocalPlayer and player.Character then
							if player.Character:FindFirstChild("HumanoidRootPart") then
								local Character = player.Character
								local existingEntry = cooldownBillboards[player]

								if existingEntry and existingEntry.char ~= Character then
									existingEntry.destroy()
									cooldownBillboards[player] = nil
								end

								if not cooldownBillboards[player] then
									cooldownBillboards[player] = {
										destroy = CooldownBillboard(Character),
										char = Character
									}
								end
							end
						end
					end
				end)
			else
				if connection4 then
					connection4:Disconnect()
					connection4 = nil
				end

				for _, v in pairs(cooldownBillboards) do
					v.destroy()
				end

				table.clear(cooldownBillboards)
			end
		end)
		CooldownBillboard = function(targetChar)
			local playerFromCharacter = Players:GetPlayerFromCharacter(targetChar)

			if not playerFromCharacter then
				return
			end

			local HumanoidRootPart = targetChar:WaitForChild("HumanoidRootPart")
			local BillboardGui = Instance.new("BillboardGui")

			BillboardGui.Name = "Reveal"
			BillboardGui.Adornee = HumanoidRootPart
			BillboardGui.Parent = HumanoidRootPart
			BillboardGui.Size = UDim2.new(0, 230, 0, 165)
			BillboardGui.SizeOffset = Vector2.new(0.1, 0.28)
			BillboardGui.StudsOffset = Vector3.new(1, 5.1, 0)
			BillboardGui.AlwaysOnTop = false
			BillboardGui.MaxDistance = 75

			local ScrollingFrame = Instance.new("ScrollingFrame")

			ScrollingFrame.Parent = BillboardGui
			ScrollingFrame.Size = UDim2.new(1, -70, 1, -8)
			ScrollingFrame.Position = UDim2.new(0, 6, 0, 4)
			ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
			ScrollingFrame.ScrollBarImageTransparency = 1
			ScrollingFrame.BackgroundTransparency = 1
			ScrollingFrame.ClipsDescendants = true

			local UIListLayout = Instance.new("UIListLayout")

			UIListLayout.Parent = ScrollingFrame
			UIListLayout.Padding = UDim.new(0, 5)
			UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 4)
			end)

			local moveBarMap = {}
			local billboardConns = {}

			local function clearMoveBars()
				table.clear(moveBarMap)

				for _, v in ipairs(billboardConns) do
					v:Disconnect()
				end

				table.clear(billboardConns)

				for _, child in ipairs(ScrollingFrame:GetChildren()) do
					if child:IsA("Frame") then
						child:Destroy()
					end
				end
			end
			local function addMoveBar(moveValue)
				if moveBarMap[moveValue] then
					return
				end

				local Frame = Instance.new("Frame")

				Frame.Size = UDim2.new(1, -4, 0, 28)
				Frame.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
				Frame.BorderSizePixel = 0
				Frame.ClipsDescendants = true
				Frame.Parent = ScrollingFrame
				Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)

				local UIStroke = Instance.new("UIStroke", Frame)

				UIStroke.Thickness = 1
				UIStroke.Transparency = 0.45
				UIStroke.Color = Color3.fromRGB(80, 110, 150)

				local Frame2 = Instance.new("Frame")

				Frame2.Parent = Frame
				Frame2.AnchorPoint = Vector2.new(0, 1)
				Frame2.Position = UDim2.new(0, 0, 1, 0)
				Frame2.Size = UDim2.fromScale(1, 0)
				Frame2.BorderSizePixel = 0
				Frame2.ZIndex = 1
				Frame2.BackgroundColor3 = Color3.fromRGB(80, 140, 210)
				Frame2.ClipsDescendants = true
				Instance.new("UICorner", Frame2).CornerRadius = UDim.new(0, 8)

				local UIGradient = Instance.new("UIGradient", Frame2)

				UIGradient.Rotation = -90
				UIGradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 200, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 140, 210))
				})

				local TextLabel = Instance.new("TextLabel")

				TextLabel.Parent = Frame
				TextLabel.Size = UDim2.new(1, -8, 1, 0)
				TextLabel.Position = UDim2.new(0, 4, 0, 0)
				TextLabel.BackgroundTransparency = 1
				TextLabel.Text = moveValue.Name
				TextLabel.TextColor3 = Color3.fromRGB(235, 240, 245)
				TextLabel.Font = Enum.Font.GothamMedium
				TextLabel.TextSize = 12
				TextLabel.TextYAlignment = Enum.TextYAlignment.Center
				TextLabel.ZIndex = 2
				moveBarMap[moveValue] = Frame2
				billboardConns[#billboardConns + 1] = moveValue:GetAttributeChangedSignal("LastUse"):Connect(function()
					if targetChar.Info:GetAttribute("CD") then
						Frame2.Size = UDim2.fromScale(1, 0)

						return
					end

					local Value = moveValue.Value or 0

					if not (Value <= 0) then
						local now = tick()

						task.spawn(function()
							local exitTo

							while true do
								if not Frame2.Parent then
									exitTo = 1

									break
								end

								if targetChar.Info:GetAttribute("CD") then
									break
								end

								local remainingCd = Value - (tick() - now)
								local cdRatio = math.clamp(remainingCd / Value, 0, 1)

								Frame2.Size = UDim2.fromScale(1, cdRatio)

								if not (remainingCd <= 0) then
									task.wait()

									continue
								end

								exitTo = 1

								break
							end

							if exitTo == 1 then
								if Frame2.Parent then
									Frame2.Size = UDim2.fromScale(1, 0)
								end

								return
							end

							Frame2.Size = UDim2.fromScale(1, 0)
						end)

						return
					end

					Frame2.Size = UDim2.fromScale(1, 0)
				end)
			end
			local function rebuildMoveBars()
				clearMoveBars()

				local Moveset = targetChar:FindFirstChild("Moveset")

				if not Moveset then
					return
				end

				for _, child in ipairs(Moveset:GetChildren()) do
					if child:IsA("NumberValue") then
						addMoveBar(child)
					end
				end

				table.insert(billboardConns, Moveset.ChildAdded:Connect(function(child)
					if child:IsA("NumberValue") then
						addMoveBar(child)
					end
				end))
				table.insert(billboardConns, Moveset.ChildRemoved:Connect(rebuildMoveBars))
			end

			targetChar.ChildAdded:Connect(function(child)
				if child.Name == "Moveset" then
					rebuildMoveBars()
				end
			end)
			rebuildMoveBars()

			local function createVerticalBar(barPosX, barPosY, barHeight, barColor)
				local Frame = Instance.new("Frame")

				Frame.Parent = BillboardGui
				Frame.Size = UDim2.new(0, 24, 0, barHeight)
				Frame.Position = UDim2.new(0, barPosX, 0, barPosY)
				Frame.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
				Frame.BorderSizePixel = 0
				Frame.ClipsDescendants = true
				Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 10)

				local UIStroke = Instance.new("UIStroke", Frame)

				UIStroke.Thickness = 1.2
				UIStroke.Transparency = 0.5
				UIStroke.Color = barColor

				local Frame2 = Instance.new("Frame")

				Frame2.Parent = Frame
				Frame2.AnchorPoint = Vector2.new(0, 1)
				Frame2.Position = UDim2.new(0, 0, 1, 0)
				Frame2.Size = UDim2.fromScale(1, 0)
				Frame2.BorderSizePixel = 0
				Frame2.ZIndex = 1
				Frame2.BackgroundColor3 = barColor
				Frame2.ClipsDescendants = true
				Instance.new("UICorner", Frame2).CornerRadius = UDim.new(0, 10)

				local UIGradient = Instance.new("UIGradient", Frame2)

				UIGradient.Rotation = -90
				UIGradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, barColor:Lerp(Color3.fromRGB(255, 255, 255), 0.6)),
					ColorSequenceKeypoint.new(1, barColor)
				})

				return Frame2, UIStroke
			end

			local meterX = BillboardGui.Size.X.Offset - 60
			local ultBarFill, ultBarStroke = createVerticalBar(meterX, 6, 78, Color3.fromRGB(85, 255, 255))
			local evadeBarFill = createVerticalBar(meterX, 92, 58, Color3.fromRGB(0, 85, 127))

			local function updateUltBar()
				local ultRatio = math.clamp((playerFromCharacter:GetAttribute("Ultimate") or 0) / 100, 0, 1)

				ultBarFill.Size = UDim2.fromScale(1, ultRatio)
				ultBarStroke.Transparency = ultRatio >= 1 and 0 or 0.5
				ultBarStroke.Thickness = ultRatio >= 1 and 2.5 or 1.2
			end
			local function updateEvadeBar()
				local evadeRatio = math.clamp((targetChar:GetAttribute("Evade") or 0) / 50, 0, 1)

				evadeBarFill.Size = UDim2.fromScale(1, evadeRatio)
			end

			updateUltBar()
			updateEvadeBar()
			billboardConns[#billboardConns + 1] = playerFromCharacter:GetAttributeChangedSignal("Ultimate"):Connect(updateUltBar)
			billboardConns[#billboardConns + 1] = targetChar:GetAttributeChangedSignal("Evade"):Connect(updateEvadeBar)

			return function()
				clearMoveBars()
				BillboardGui:Destroy()

				for _, v in ipairs(billboardConns) do
					v:Disconnect()
				end

				table.clear(billboardConns)
			end
		end
		Extra:AddToggle("Spawn Train Button", false, function(spawnTrainBtnOn)
			local SpawnTrain = game.Players.LocalPlayer.PlayerGui:FindFirstChild("SpawnTrain")

			if spawnTrainBtnOn then
				local Button = game.Workspace.Map.Destructible.Model.StationControl.ButtonTrain.Button

				if SpawnTrain then
					SpawnTrain.Enabled = true
				else
					local ScreenGui = Instance.new("ScreenGui", game.Players.LocalPlayer.PlayerGui)

					ScreenGui.Name = "SpawnTrain"
					ScreenGui.ResetOnSpawn = false

					local Frame = Instance.new("Frame", ScreenGui)

					Frame.Size = UDim2.new(0, 220, 0, 70)
					Frame.AnchorPoint = Vector2.new(1, 0)
					Frame.Position = UDim2.new(1, -20, 0.02, 0)
					Frame.BackgroundColor3 = Color3.fromRGB(40, 45, 55)
					Frame.BackgroundTransparency = 0.15
					Frame.BorderSizePixel = 0
					Frame.Active = true
					Frame.Draggable = true
					Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 14)

					local UIStroke = Instance.new("UIStroke", Frame)

					UIStroke.Thickness = 3
					UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					UIStroke.Color = Color3.fromRGB(185, 205, 225)
					UIStroke.Transparency = 0.05

					local UIStroke2 = Instance.new("UIStroke", Frame)

					UIStroke2.Thickness = 1
					UIStroke2.Color = Color3.fromRGB(255, 255, 255)
					UIStroke2.Transparency = 0.6

					local TextButton = Instance.new("TextButton", Frame)

					TextButton.Name = "SpawnTrain"
					TextButton.Text = "Spawn Train"
					TextButton.Size = UDim2.new(1, -18, 1, -18)
					TextButton.Position = UDim2.new(0, 9, 0, 9)
					TextButton.FontFace = Font.new("rbxassetid://12187375716", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
					TextButton.TextSize = 22
					TextButton.TextColor3 = Color3.fromRGB(255, 255, 255)
					TextButton.BackgroundTransparency = 1
					TextButton.AutoButtonColor = false
					TextButton.BorderSizePixel = 0
					Instance.new("UICorner", TextButton).CornerRadius = UDim.new(0, 10)

					local function updateTrainBtnColor()
						if not Button then
							Frame.BackgroundColor3 = Color3.fromRGB(150, 30, 30)
						elseif Button.BrickColor == BrickColor.new("Shamrock") and Button.Color == Color3.fromRGB(91, 154, 76) then
							Frame.BackgroundColor3 = Color3.fromRGB(82, 210, 135)
						else
							Frame.BackgroundColor3 = Color3.fromRGB(150, 30, 30)

							return
						end
					end

					updateTrainBtnColor()
					Button:GetPropertyChangedSignal("Color"):Connect(updateTrainBtnColor)
					Button:GetPropertyChangedSignal("BrickColor"):Connect(updateTrainBtnColor)
					TextButton.MouseButton1Click:Connect(function()
						if Button and Button.BrickColor == BrickColor.new("Shamrock") then
							if Button.Color == Color3.fromRGB(91, 154, 76) then
								fireproximityprompt(Button.Button)
								Notify({
									Title = "Spawned Train",
									Description = "Train Coming at the Train Station",
									Duration = 5
								})
							end
						end
					end)
				end
			else
				game.Players.LocalPlayer.PlayerGui:FindFirstChild("SpawnTrain").Enabled = false
			end
		end)

		local connection5
		local lastTrainSpawnTime = 0
		local TextLabel

		Extra:AddToggle("Auto Spawn Train", false, function(autoSpawnTrainOn)
			if autoSpawnTrainOn then
				if connection5 then
					return
				end

				local trainNotified = false
				local TrainCountdownGui = game.Players.LocalPlayer.PlayerGui:FindFirstChild("TrainCountdownGui")

				if TrainCountdownGui then
					TrainCountdownGui.Enabled = true
					TextLabel = TrainCountdownGui:FindFirstChildWhichIsA("TextLabel")
				else
					local ScreenGui = Instance.new("ScreenGui", game.Players.LocalPlayer.PlayerGui)

					ScreenGui.Name = "TrainCountdownGui"
					ScreenGui.ResetOnSpawn = false
					TextLabel = Instance.new("TextLabel", ScreenGui)
					TextLabel.Size = UDim2.new(0, 150, 0, 22)
					TextLabel.Position = UDim2.new(0.5, 220, 0.1, 0)
					TextLabel.BackgroundTransparency = 1
					TextLabel.TextColor3 = Color3.fromRGB(180, 200, 215)
					TextLabel.TextStrokeTransparency = 0.85
					TextLabel.TextStrokeColor3 = Color3.fromRGB(100, 130, 160)
					TextLabel.Font = Enum.Font.Gotham
					TextLabel.TextSize = 18
					TextLabel.Text = "Next Train: 3:00"
					TextLabel.TextXAlignment = Enum.TextXAlignment.Center
					TextLabel.TextYAlignment = Enum.TextYAlignment.Center
				end

				connection5 = game:GetService("RunService").RenderStepped:Connect(function()
					local Button = game.Workspace.Map.Destructible.Model.StationControl.ButtonTrain.Button

					if Button and Button.BrickColor == BrickColor.new("Shamrock") and Button.Color == Color3.fromRGB(91, 154, 76) then
						fireproximityprompt(Button.Button)

						if not trainNotified then
							Notify({
								Title = "Spawned Train",
								Description = "Train Coming at the Train Station",
								Duration = 5
							})
							lastTrainSpawnTime = tick()
							trainNotified = true
						end
					else
						trainNotified = false
					end

					if lastTrainSpawnTime > 0 and TextLabel then
						TextLabel.Text = string.format("Next Train: %d:%02d", math.floor(math.max(0, 180 - math.floor(tick() - lastTrainSpawnTime)) / 60), math.max(0, 180 - math.floor(tick() - lastTrainSpawnTime)) % 60)
					end
				end)
			else
				if connection5 then
					connection5:Disconnect()
					connection5 = nil
				end

				game.Players.LocalPlayer:FindFirstChild("PlayerGui"):FindFirstChild("TrainCountdownGui").Enabled = false
			end
		end)
		Extra:AddToggle("Walk into Domains", false, function(walkDomainsOn)
			if walkDomainsOn then
				game:GetService("RunService"):BindToRenderStep("Walk-Domain", 0, function()
					if game.Workspace.Domains:FindFirstChild("Domain") then
						if game.Workspace.Domains.Domain:IsA("BasePart") then
							game.Workspace.Domains.Domain.CanCollide = false
						end
					end
				end)
			else
				game:GetService("RunService"):UnbindFromRenderStep("Walk-Domain")
			end
		end)
		Extra:AddToggle("Spam dash noises", false, function(spamDashNoisesOn)
			if spamDashNoisesOn == true then
				Notify({
					Description = "Only other players can hear the noises.",
					Title = "TBO",
					Duration = 4
				})
				game:GetService("RunService"):BindToRenderStep("SpamDash", 0, function()
					game:GetService("ReplicatedStorage"):WaitForChild("Knit"):WaitForChild("Knit"):WaitForChild("Services"):WaitForChild("MovementService"):WaitForChild("RE"):WaitForChild("Dash"):FireServer("Right")
				end)
			else
				game:GetService("RunService"):UnbindFromRenderStep("SpamDash")
			end
		end)
		Extra:AddToggle("Unlock Extra Emote slot", false, function(unlockEmoteSlotOn)
			local Equipped = game.Players.LocalPlayer.PlayerGui.Menus:WaitForChild("Group").Inventory.Items.Emotes.Equipped

			Equipped.Switch.Visible = unlockEmoteSlotOn

			for _, child in ipairs(Equipped:GetChildren()) do
				local slotNum = tonumber(child.Name)

				if slotNum and slotNum >= 5 then
					child.Visible = unlockEmoteSlotOn
				end
			end

			Emote.Switch.Visible = unlockEmoteSlotOn

			for _, child in ipairs(Emote:GetChildren()) do
				if child.Name:sub(1, 4) == "Page" then
					for _, child2 in ipairs(child:GetChildren()) do
						local pageSlotNum = tonumber(child2.Name)

						if pageSlotNum and pageSlotNum >= 5 then
							child2.Visible = unlockEmoteSlotOn
						end
					end
				end
			end
		end)
	end

	do
		Extra:AddSection("Map Strealer")

		local BuildEvent = game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("BuildEvent")
		local moveBatch = {}
		local mapStatusLabel = Extra:AddLabel("Status: Idle")

		local function setMapStatus(statusText)
			mapStatusLabel:SetText(statusText)
		end
		local function hasBuildTag()
			return Players.LocalPlayer:FindFirstChild("BuildTag") ~= nil
		end

		local partPoolByKey = {}
		local partPoolCursor = {}

		local function makePartKey(partName, partPos, partSize)
			return partName .. "_" .. math.floor(partPos.X * 100) .. "_" .. math.floor(partPos.Y * 100) .. "_" .. math.floor(partPos.Z * 100) .. "_" .. math.floor(partSize.X * 100) .. "_" .. math.floor(partSize.Y * 100) .. "_" .. math.floor(partSize.Z * 100)
		end
		local function indexExistingParts(scanFolder)
			for _, child in ipairs(scanFolder:GetChildren()) do
				if child:IsA("BasePart") then
					local partKey = makePartKey(child.Name, child.Position, child.Size)

					partPoolByKey[partKey] = partPoolByKey[partKey] or {}
					table.insert(partPoolByKey[partKey], child)
				end
			end
		end
		local function claimExistingPart(claimFolder, claimName, claimPos, claimSize)
			local lookupKey = makePartKey(claimName, claimPos, claimSize)
			local partBucket = partPoolByKey[lookupKey]

			if not partBucket then
				return
			end

			partPoolCursor[lookupKey] = partPoolCursor[lookupKey] or 1

			local cursorIdx = partPoolCursor[lookupKey]

			if not partBucket[cursorIdx] then
				return
			end

			partPoolCursor[lookupKey] += 1

			return partBucket[cursorIdx]
		end
		local function serializeCFrame(cf)
			return {
				Pos = {
					X = cf.Position.X,
					Y = cf.Position.Y,
					Z = cf.Position.Z
				},
				Right = {
					X = cf.RightVector.X,
					Y = cf.RightVector.Y,
					Z = cf.RightVector.Z
				},
				Up = {
					X = cf.UpVector.X,
					Y = cf.UpVector.Y,
					Z = cf.UpVector.Z
				}
			}
		end
		local function deserializeCFrame(cfData)
			return CFrame.fromMatrix(Vector3.new(cfData.Pos.X, cfData.Pos.Y, cfData.Pos.Z), Vector3.new(cfData.Right.X, cfData.Right.Y, cfData.Right.Z), Vector3.new(cfData.Up.X, cfData.Up.Y, cfData.Up.Z))
		end
		local function serializeFolderParts(srcFolder)
			local partList = {}

			for _, child in ipairs(srcFolder:GetChildren()) do
				if child:IsA("BasePart") then
					local attributes = child:GetAttributes()

					if attributes then
						if attributes.Boost ~= nil then
							attributes.Boost = {
								X = attributes.Boost.X,
								Y = attributes.Boost.Y,
								Z = attributes.Boost.Z
							}
						end

						if attributes.Des ~= nil then
							attributes.Des = serializeCFrame(attributes.Des)
						end
					end

					local soundData
					local Core = child:FindFirstChild("Core")

					if Core then
						local Sound = Core:FindFirstChildWhichIsA("Sound", true)

						if Sound then
							soundData = {
								SoundId = tostring(Sound.SoundId):gsub("rbxassetid://", ""),
								Range = Sound.RollOffMaxDistance,
								Looped = Sound.Looped,
								Volume = Sound.Volume
							}
						end
					end

					local insert = table.insert
					local outList = partList

					insert(outList, {
						Name = child.Name,
						Position = {
							X = child.Position.X,
							Y = child.Position.Y,
							Z = child.Position.Z
						},
						CFrame = serializeCFrame(child.CFrame),
						Size = {
							X = child.Size.X,
							Y = child.Size.Y,
							Z = child.Size.Z
						},
						Attributes = attributes,
						Sound = soundData,
						Color = {
							child.Color.R,
							child.Color.G,
							child.Color.B
						},
						Material = tostring(child.Material):gsub("Enum.Material.", ""),
						CanCollide = child.CanCollide,
						CastShadow = child.CastShadow,
						Transparency = child.Transparency,
						Neutral = child.Name == "SpawnLocation" and child.Neutral or nil
					})
				end
			end

			return partList
		end

		if not isfolder("Builds") then
			makefolder("Builds")
		end

		local function listSavedMaps()
			local mapFiles = {}

			for _, v in ipairs(listfiles("Builds")) do
				if v:match("%.json$") then
					table.insert(mapFiles, v)
				end
			end

			return mapFiles
		end

		local isBuildingMap = false
		local selectedMapFile
		local mapFileDropdown
		local buildCategoryIdx = 1
		local buildPartIdx = 1
		local builtPartCount = 0
		local isSwitchingMap = false
		local buildSessionId = 0

		Extra:AddButton("Save Map", function()
			local logicParts = serializeFolderParts(workspace.Logic)
			local buildableParts = serializeFolderParts(workspace.Map.Destructible.Buildable)
			local coreBuildableParts = serializeFolderParts(workspace.Map.Core.Buildable)
			local mapSnapshot = {
				Logic = logicParts,
				Buildable = buildableParts,
				CoreBuildable = coreBuildableParts
			}
			local totalPartCount = #logicParts + #buildableParts + #coreBuildableParts

			if totalPartCount == 0 then
				setMapStatus("No parts found")

				return
			end

			local BindableFunction = Instance.new("BindableFunction")

			BindableFunction.OnInvoke = function(saveConfirmChoice)
				if saveConfirmChoice == "Yes" then
					task.spawn(function()
						setMapStatus("Scanning parts...")

						local saveFilePath = "Builds/Build_" .. os.time() .. ".json"

						writefile(saveFilePath, HttpService:JSONEncode(mapSnapshot))
						mapFileDropdown:AddOption(saveFilePath)
						setMapStatus("Save complete ✔ (" .. totalPartCount .. " parts) as " .. saveFilePath)
					end)
				end
			end
			game:GetService("StarterGui"):SetCore("SendNotification", {
				Title = "TBO",
				Text = "This Map Has " .. totalPartCount .. " Parts Are You Sure you Want to Save it",
				Duration = 9e9,
				Callback = BindableFunction,
				Button1 = "Yes",
				Button2 = "No"
			})
		end)
		mapFileDropdown = Extra:AddDropdown("Select Map File", {}, function(selectedMapPath)
			isSwitchingMap = true
			isBuildingMap = false
			buildCategoryIdx = 1
			buildPartIdx = 1
			builtPartCount = 0
			task.wait()
			isSwitchingMap = false
			selectedMapFile = selectedMapPath
			setMapStatus("Selected file: " .. selectedMapPath)
		end, false, "Select")

		for _, v in ipairs(listSavedMaps()) do
			mapFileDropdown:AddOption(v)
		end

		Extra:AddToggle("Anti Build Lag", false, function(antiBuildLagOn)
			if antiBuildLagOn then
				RunService:BindToRenderStep("AntiBuildLag", 0, function()
					local BuildTools = LocalPlayer.PlayerGui:FindFirstChild("BuildTools")

					if BuildTools then
						BuildTools:Destroy()
					end
				end)
			else
				RunService:UnbindFromRenderStep("AntiBuildLag")
			end
		end)
		Extra:AddToggle("Build Map", false, function(buildMapOn)
			isBuildingMap = buildMapOn

			if not buildMapOn or isSwitchingMap then
				return
			end

			buildSessionId += 1
			partPoolByKey = {}
			partPoolCursor = {}
			indexExistingParts(workspace.Logic)
			indexExistingParts(workspace.Map.Destructible.Buildable)
			indexExistingParts(workspace.Map.Core.Buildable)

			local myBuildSession = buildSessionId

			task.spawn(function()
				if not selectedMapFile or not isfile(selectedMapFile) then
					setMapStatus("No file selected")

					return
				end

				if not hasBuildTag() then
					isBuildingMap = false
					setMapStatus("You don't have a build")

					return
				end

				local data = HttpService:JSONDecode(readfile(selectedMapFile))
				local totalPartsToBuild = #data.Logic + #data.Buildable + #data.CoreBuildable
				local buildCategories = {
					{
						workspace.Logic,
						data.Logic
					},
					{
						workspace.Map.Destructible.Buildable,
						data.Buildable
					},
					{
						workspace.Map.Core.Buildable,
						data.CoreBuildable,
						true,
						false
					}
				}

				for i = buildCategoryIdx, #buildCategories do
					local value, categoryParts, redirectToDestructible, isBreakable = unpack(buildCategories[i])

					for i2 = buildPartIdx, #categoryParts do
						if myBuildSession ~= buildSessionId then
							return
						end

						while true do
							if not isBuildingMap then
								if myBuildSession == buildSessionId then
									task.wait()

									continue
								end

								return
							end

							break
						end

						if not hasBuildTag() then
							isBuildingMap = false
							setMapStatus("You don't have a build")

							return
						end

						local partData = categoryParts[i2]
						local vector3 = Vector3.new(partData.Position.X, partData.Position.Y, partData.Position.Z)
						local vector32 = Vector3.new(partData.Size.X, partData.Size.Y, partData.Size.Z)
						local Buildable = redirectToDestructible and workspace.Map.Destructible.Buildable or value
						local spawn = claimExistingPart(Buildable, partData.Name, vector3, vector32)

						if not spawn and partData.Name == "SpawnLocation" then
							spawn = claimExistingPart(Buildable, "Spawn", vector3, vector32)
						end

						if not spawn then
							BuildEvent:FireServer("Create", partData.Name == "SpawnLocation" and "Spawn" or partData.Name, vector3)

							repeat
								task.wait()

								for _, child in ipairs(Buildable:GetChildren()) do
									if child:IsA("BasePart") and (child.Position - vector3).Magnitude < 0.05 then
										spawn = child

										local spawnedKey = makePartKey(child.Name, child.Position, child.Size)

										partPoolByKey[spawnedKey] = partPoolByKey[spawnedKey] or {}
										table.insert(partPoolByKey[spawnedKey], child)

										break
									end
								end
							until spawn or myBuildSession ~= buildSessionId
						end

						if not spawn or myBuildSession ~= buildSessionId then
							return
						end

						table.insert(moveBatch, {
							spawn,
							deserializeCFrame(partData.CFrame),
							vector32
						})

						if #moveBatch >= 30 then
							BuildEvent:FireServer("Move", moveBatch)
							table.clear(moveBatch)
						end

						if partData.Name == "SpawnLocation" then
							BuildEvent:FireServer("Neutral", { spawn }, partData.Neutral)
						end

						if partData.Attributes then
							local I = partData.Attributes.I
							local O = partData.Attributes.O

							for k, attribute in pairs(partData.Attributes) do
								local propName = k == "DMG" and "Damage" or k

								if propName == "Des" then
									BuildEvent:FireServer("LogicProp", { spawn }, "Destination", { deserializeCFrame(attribute) })
								elseif propName == "Boost" then
									BuildEvent:FireServer("LogicProp", { spawn }, "Boost", Vector3.new(attribute.X, attribute.Y, attribute.Z))
								elseif propName == "CD" then
									BuildEvent:FireServer("LogicProp", { spawn }, "Cooldown", tonumber(attribute))
								elseif propName == "IMG" then
									BuildEvent:FireServer("LogicProp", { spawn }, "Image", tostring(partData.Attributes.IMG))
								elseif propName == "Time" then
									BuildEvent:FireServer("LogicProp", { spawn }, "Delay", tostring(attribute))
								elseif propName ~= "I" and propName ~= "O" then
									BuildEvent:FireServer("LogicProp", { spawn }, propName, attribute)
								end
							end

							if I or O then
								BuildEvent:FireServer("Inputs", { spawn }, I or "", O or "")
							end
						end

						if partData.Sound then
							if partData.Sound.SoundId and partData.Sound.SoundId ~= "" then
								BuildEvent:FireServer("LogicProp", { spawn }, "SoundId", partData.Sound.SoundId)
							end

							if partData.Sound.Range then
								BuildEvent:FireServer("LogicProp", { spawn }, "SoundRange", tonumber(partData.Sound.Range))
							end

							if partData.Sound.Looped ~= nil then
								BuildEvent:FireServer("LogicProp", { spawn }, "SoundLoop", partData.Sound.Looped)
							end

							if partData.Sound.Volume ~= nil then
								BuildEvent:FireServer("LogicProp", { spawn }, "SoundVol", tostring(partData.Sound.Volume))
							end
						end

						BuildEvent:FireServer("Color", { spawn }, Color3.new(partData.Color[1], partData.Color[2], partData.Color[3]))
						BuildEvent:FireServer("Material", { spawn }, partData.Material)
						BuildEvent:FireServer("Transparency", { spawn }, partData.Transparency)
						BuildEvent:FireServer("Collide", { spawn }, partData.CastShadow, partData.CanCollide)

						if isBreakable ~= nil then
							BuildEvent:FireServer("Breakable", { spawn }, isBreakable)
						end

						builtPartCount += 1
						buildPartIdx = i2 + 1
						buildCategoryIdx = i
						setMapStatus("Building: " .. builtPartCount .. " / " .. totalPartsToBuild)
					end

					buildPartIdx = 1
				end

				if #moveBatch > 0 then
					BuildEvent:FireServer("Move", moveBatch)
					table.clear(moveBatch)
				end

				setMapStatus("Build complete ✔ (" .. totalPartsToBuild .. " parts)")
				buildCategoryIdx = 1
				buildPartIdx = 1
				builtPartCount = 0
			end)
		end)
	end

	Discord:AddButton("Copy Discord invite", function()
		if setclipboard then
			setclipboard("https://discord.gg/jwYqu66bqm")
		elseif toclipboard then
			toclipboard("https://discord.gg/jwYqu66bqm")
		end

		Notify({
			Title = "TBO Discord",
			Description = "https://discord.gg/jwYqu66bqm",
			Duration = 5
		})
	end)
	Discord:AddSection("Feedback")

	do
		local feedbackText = ""

		commentTextbox = Discord:AddTextBox("Comment", "Leave a comments and a rate :3", function(commentText)
			feedbackText = commentText
		end, true)

		local function sendFeedback(feedbackPrefix, feedbackMsg)
			if feedbackMsg == "" then
				warn("No comment to send!")

				return
			end

			http_request_({
				Url = "https://peeky.pythonanywhere.com/webhook/XFiNLGnfhC8M",
				Method = "POST",
				Headers = {
					["Content-Type"] = "application/json"
				},
				Body = game:GetService("HttpService"):JSONEncode({
					content = feedbackPrefix .. feedbackMsg
				})
			})
			feedbackText = ""
		end

		Discord:AddButton("Send message as a comment/rate", function()
			sendFeedback("**Comment/Rate:** ", feedbackText)
		end)
		Discord:AddButton("Send message as a suggestion/bug report", function()
			sendFeedback("**Suggestion/Bug Report:** ", feedbackText)
		end)
	end

	local autoloadConfig = lib:GetAutoloadConfig()

	if autoloadConfig then
		lib:LoadConfig(autoloadConfig)
	end
	do
		local _Players = game:GetService("Players")
		local _UIS     = game:GetService("UserInputService")
		local _lp      = _Players.LocalPlayer
		local BAR_WIDTH_PER = 75

		getgenv().__TBO_BTNS = getgenv().__TBO_BTNS or {}
		local BUTTONS = getgenv().__TBO_BTNS

		local function findMoveset()
			local pg = _lp:FindFirstChildOfClass("PlayerGui")
			if not pg then return nil end
			local main = pg:FindFirstChild("Main")
			local controls = main and main:FindFirstChild("Controls")
			return controls and controls:FindFirstChild("Moveset")
		end

		local function isOurs(name)
			for _, b in ipairs(BUTTONS) do
				if b.slotName == name then return true end
			end
			return false
		end

		local function fireAction(btn)
			if btn and btn.action then pcall(btn.action) end
		end

		local function buildSlot(ms, btn)
			local template
			for _, c in ipairs(ms:GetChildren()) do
				if c:IsA("Frame") and c:FindFirstChild("ItemName") and not isOurs(c.Name) then
					template = c
					break
				end
			end
			if not template then return nil end

			local s = template:Clone()
			s.Name = btn.slotName
			s.LayoutOrder = btn.order

			local itemName = s:FindFirstChild("ItemName")
			if itemName then itemName.Text = btn.name end
			local keyFrame = s:FindFirstChild("Key")
			local keyLbl = keyFrame and keyFrame:FindFirstChild("Key")
			if keyLbl then keyLbl.Text = tostring(btn.number) end
			local tip = s:FindFirstChild("Tip")
			if tip then tip.Text = ""; tip.Visible = false end
			local item = s:FindFirstChild("Item")
			if item and item:IsA("ObjectValue") then item.Value = nil end
			local cd = s:FindFirstChild("Cooldown")
			if cd and cd:IsA("GuiObject") then cd.Visible = false end
			if itemName and itemName:IsA("GuiButton") then
				itemName.AutoButtonColor = true
				itemName.MouseButton1Click:Connect(function() fireAction(btn) end)
			end
			s.Parent = ms
			pcall(function()
				ms.Size = UDim2.new(ms.Size.X.Scale, 300 + BAR_WIDTH_PER * #BUTTONS, ms.Size.Y.Scale, ms.Size.Y.Offset)
			end)
			return s
		end

		function addButton(name, number, keybind, action)
			local btn = {
				name = name or "Script", number = number or "5",
				keybind = keybind, action = action, order = 90 + #BUTTONS,
			}
			btn.slotName = "TBOBtn_" .. tostring(btn.number) .. "_" .. tostring(btn.name):gsub("[^%w]", "_")
			BUTTONS[#BUTTONS + 1] = btn
			local ms = findMoveset()
			if ms and not ms:FindFirstChild(btn.slotName) then pcall(buildSlot, ms, btn) end
			return btn
		end
		getgenv().addButton = addButton

		function removeButton(key)
			for i = #BUTTONS, 1, -1 do
				local b = BUTTONS[i]
				if b.name == key or tostring(b.number) == tostring(key) then
					local ms = findMoveset()
					local s = ms and ms:FindFirstChild(b.slotName)
					if s then s:Destroy() end
					table.remove(BUTTONS, i)
				end
			end
		end
		getgenv().removeButton = removeButton

		if not getgenv().__TBO_BTNS_RUN then
			getgenv().__TBO_BTNS_RUN = true
			task.spawn(function()
				while getgenv().__TBO_BTNS_RUN do
					local ms = findMoveset()
					if ms then
						for _, b in ipairs(BUTTONS) do
							if not ms:FindFirstChild(b.slotName) then pcall(buildSlot, ms, b) end
						end
					end
					task.wait(0.5)
				end
			end)
		end

		if not getgenv().__TBO_BTNS_KEY then
			getgenv().__TBO_BTNS_KEY = true
			_UIS.InputBegan:Connect(function(io, gpe)
				if gpe then return end
				for _, b in ipairs(BUTTONS) do
					if b.keybind and io.KeyCode == b.keybind then fireAction(b) end
				end
			end)
		end
    end
end
