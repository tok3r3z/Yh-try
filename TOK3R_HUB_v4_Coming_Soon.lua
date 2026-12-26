--[[ TOK3R HUB // v4 mobile-hardened for Delta ]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

local function ResolveParent()
	local candidates = {}
	pcall(function()
		local hui = gethui and gethui()
		if hui then table.insert(candidates, hui) end
	end)
	pcall(function()
		table.insert(candidates, game:GetService("CoreGui"))
	end)
	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
	if pg then table.insert(candidates, pg) end

	for _, c in ipairs(candidates) do
		local ok, good = pcall(function()
			local probe = Instance.new("Folder")
			probe.Name = "TOK3RProbe"
			probe.Parent = c
			local alive = probe.Parent == c
			probe:Destroy()
			return alive
		end)
		if ok and good then
			return c
		end
	end
	return nil
end

local UiParent = ResolveParent()
if not UiParent then
	warn("[TOK3R] No valid GUI parent.")
	return
end

print("[TOK3R] parent =", tostring(UiParent))

local function ShowFatal(err)
	pcall(function()
		local old = UiParent:FindFirstChild("TOK3RFatal")
		if old then old:Destroy() end
		local gui = Instance.new("ScreenGui")
		gui.Name = "TOK3RFatal"
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 1000009
		pcall(function() gui.IgnoreGuiInset = true end)
		gui.Parent = UiParent

		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, -24, 0, 132)
		f.Position = UDim2.new(0, 12, 0, 60)
		f.BackgroundColor3 = Color3.fromRGB(24, 8, 12)
		f.BorderSizePixel = 0
		f.Parent = gui
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 10)
		c.Parent = f
		local s = Instance.new("UIStroke")
		s.Color = Color3.fromRGB(248, 113, 113)
		s.Thickness = 1.4
		s.Parent = f

		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -20, 1, -20)
		t.Position = UDim2.new(0, 10, 0, 10)
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.Code
		t.TextSize = 10
		t.TextWrapped = true
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextYAlignment = Enum.TextYAlignment.Top
		t.TextColor3 = Color3.fromRGB(252, 165, 165)
		t.Text = "TOK3R CRASH\n\n" .. tostring(err)
		t.Parent = f

		local x = Instance.new("TextButton")
		x.Size = UDim2.new(0, 60, 0, 22)
		x.Position = UDim2.new(1, -70, 0, -26)
		x.BackgroundColor3 = Color3.fromRGB(248, 113, 113)
		x.BorderSizePixel = 0
		x.Font = Enum.Font.GothamBold
		x.TextSize = 10
		x.TextColor3 = Color3.fromRGB(255, 255, 255)
		x.Text = "CLOSE"
		x.Parent = gui
		local xc = Instance.new("UICorner")
		xc.CornerRadius = UDim.new(0, 7)
		xc.Parent = x
		x.MouseButton1Click:Connect(function()
			if gui.Parent then gui:Destroy() end
		end)
	end)
end

local INTRO_SOUND_ID = "rbxassetid://88250158083466"
local WINNER_IS_ME_SOUND_ID = "rbxassetid://6087705091"

local INTRO_SUBTITLE_CUES = {
	{ atRatio = 0.00, fallbackSec = 0.00, text = "Diego: \"'THE WORLD'!\"" },
	{ atRatio = 0.35, fallbackSec = 0.85, text = "Diego: \"GET AWAY!\"" },
	{ atRatio = 0.65, fallbackSec = 1.65, text = "Diego: \"STOP TIIIIIME—!\"" }
}

local CLOSE_SUBTITLE_CUES = {
	{ atRatio = 0.00, fallbackSec = 0.00, text = "Diego: \"The winner is me!\"" }
}

local FALLBACK_VIEWPORT = Vector2.new(844, 390)

local function GetCamera()
	return Workspace.CurrentCamera
end

local function GetViewportSize()
	local cam = GetCamera()
	local vp = cam and cam.ViewportSize or Vector2.zero
	if vp.X > 10 and vp.Y > 10 then
		return vp
	end
	return FALLBACK_VIEWPORT
end

local cleanupNames = {
	"TOK3RHubGui", "TOK3RHubEspGui", "TOK3RHubMusicSound", "TOK3RHubCloseSound",
	"TOK3RHubLoader", "TOK3RBootScreen", "TOK3RBiteIntroGui", "TOK3RBiteIntroSound",
	"TOK3RSubtitlesGui", "TOK3RFatal"
}

for _, name in ipairs(cleanupNames) do
	pcall(function()
		local oldGui = UiParent:FindFirstChild(name)
		if oldGui then oldGui:Destroy() end
	end)
	pcall(function()
		local oldSound = SoundService:FindFirstChild(name)
		if oldSound then oldSound:Destroy() end
	end)
end

local function NewScreenGui(name, displayOrder)
	local sg = Instance.new("ScreenGui")
	sg.Name = name
	sg.Enabled = true
	sg.ResetOnSpawn = false
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	if displayOrder then
		sg.DisplayOrder = displayOrder
	end
	pcall(function() sg.IgnoreGuiInset = true end)
	pcall(function() sg.Parent = UiParent end)

	if not sg.Parent then
		local backup = ResolveParent()
		if backup then
			UiParent = backup
			sg.Parent = backup
		end
	end
	return sg
end

local trackedCorners = {}
local currentCornerRadius = 8

local function Corner(obj, px)
	local c = Instance.new("UICorner")
	local r = px or currentCornerRadius
	c.CornerRadius = UDim.new(0, r)
	c.Parent = obj
	if r < 900 then
		table.insert(trackedCorners, { Corner = c, Base = r })
	end
	return c
end

local function Stroke(obj, color, thick, trans)
	local s = Instance.new("UIStroke")
	s.Color = color or Color3.fromRGB(44, 50, 68)
	s.Thickness = thick or 1
	s.Transparency = trans or 0.35
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = obj
	return s
end

local Palettes = {
	["Ultraviolet"] = { Accent = Color3.fromRGB(139, 92, 246), Alt = Color3.fromRGB(34, 211, 238) },
	["Crimson"] = { Accent = Color3.fromRGB(244, 63, 94), Alt = Color3.fromRGB(251, 146, 60) },
	["Emerald"] = { Accent = Color3.fromRGB(16, 185, 129), Alt = Color3.fromRGB(56, 189, 248) },
	["Gold"] = { Accent = Color3.fromRGB(245, 158, 11), Alt = Color3.fromRGB(253, 224, 71) }
}

local SurfacePresets = {
	["Midnight"] = { Window = Color3.fromRGB(12, 14, 20), Sidebar = Color3.fromRGB(9, 11, 16), Card = Color3.fromRGB(19, 22, 31), CardHover = Color3.fromRGB(26, 30, 42), Stroke = Color3.fromRGB(44, 50, 68), SwitchOff = Color3.fromRGB(35, 40, 54) },
	["Obsidian"] = { Window = Color3.fromRGB(8, 8, 11), Sidebar = Color3.fromRGB(5, 5, 8), Card = Color3.fromRGB(16, 16, 22), CardHover = Color3.fromRGB(24, 24, 33), Stroke = Color3.fromRGB(38, 38, 52), SwitchOff = Color3.fromRGB(28, 28, 38) },
	["Carbon"] = { Window = Color3.fromRGB(16, 17, 20), Sidebar = Color3.fromRGB(12, 13, 15), Card = Color3.fromRGB(24, 26, 30), CardHover = Color3.fromRGB(32, 35, 40), Stroke = Color3.fromRGB(52, 56, 64), SwitchOff = Color3.fromRGB(40, 44, 52) },
	["Abyss"] = { Window = Color3.fromRGB(7, 15, 24), Sidebar = Color3.fromRGB(5, 11, 18), Card = Color3.fromRGB(12, 24, 38), CardHover = Color3.fromRGB(18, 34, 52), Stroke = Color3.fromRGB(30, 58, 86), SwitchOff = Color3.fromRGB(22, 42, 64) }
}

local Theme = {
	Window = Color3.fromRGB(12, 14, 20),
	Sidebar = Color3.fromRGB(9, 11, 16),
	Card = Color3.fromRGB(19, 22, 31),
	CardHover = Color3.fromRGB(26, 30, 42),
	Stroke = Color3.fromRGB(44, 50, 68),
	Accent = Palettes["Ultraviolet"].Accent,
	AccentAlt = Palettes["Ultraviolet"].Alt,
	Text = Color3.fromRGB(248, 250, 252),
	Subtext = Color3.fromRGB(148, 163, 184),
	Muted = Color3.fromRGB(90, 102, 126),
	SwitchOff = Color3.fromRGB(35, 40, 54),
	Green = Color3.fromRGB(52, 211, 153),
	Red = Color3.fromRGB(248, 113, 113),
	Amber = Color3.fromRGB(251, 191, 36)
}

local function AddAccentGradient(obj, c1, c2, rotation)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(c1 or Theme.Accent, c2 or Theme.AccentAlt)
	g.Rotation = rotation or 0
	g.Parent = obj
	return g
end

local FX = {
	Master = true, RimAnim = true, NeonPulse = true, Scanlines = true,
	Particles = true, HoverShimmer = true, ClickRipple = true,
	EdgeGlow = true, Hud = true, Glitch = true, Intensity = 1
}

local fxLoopConn = nil
local fxClock = 0
local fxGradients = {}
local fxPulses = {}
local fxScans = {}
local fxParticles = {}
local fxGlows = {}
local fxFollows = {}

local function FxStartLoop()
	if fxLoopConn then return end
	fxLoopConn = RunService.RenderStepped:Connect(function(dt)
		if not FX.Master then return end
		fxClock += dt
		local inten = FX.Intensity or 1

		if FX.RimAnim then
			for i = #fxGradients, 1, -1 do
				local e = fxGradients[i]
				if not e.Gradient or not e.Gradient.Parent then
					table.remove(fxGradients, i)
				else
					e.Gradient.Rotation = (e.Base + fxClock * e.Speed * inten) % 360
				end
			end
		end

		if FX.NeonPulse then
			for i = #fxPulses, 1, -1 do
				local e = fxPulses[i]
				if not e.Stroke or not e.Stroke.Parent then
					table.remove(fxPulses, i)
				else
					e.Stroke.Transparency = math.clamp(e.Base + math.sin(fxClock * e.Speed + e.Phase) * e.Amp * inten, 0, 1)
				end
			end
		end

		if FX.Scanlines then
			for _, e in ipairs(fxScans) do
				local host = e.Frame
				if host and host.Parent then
					e.Offset = (e.Offset + dt * e.Speed * inten) % e.Span
					host.Position = UDim2.new(0, 0, 0, e.Offset - e.Span)
				end
			end
		end

		if FX.Particles then
			for i = #fxParticles, 1, -1 do
				local p = fxParticles[i]
				if not p.Dot or not p.Dot.Parent then
					table.remove(fxParticles, i)
				else
					p.Life += dt
					local y = p.Dot.Position.Y.Scale - p.Speed * dt * inten
					local x = p.X + math.sin(fxClock * p.Wobble + p.Phase) * 0.012
					if y <= -0.05 or p.Life > 14 then
						y = 1.02
						x = math.random() * 0.96
						p.Life = 0
					end
					p.Dot.Position = UDim2.new(x, 0, y, 0)
					p.Dot.BackgroundTransparency = 0.35 + math.abs(math.sin(p.Life * 0.9 + p.Phase)) * 0.55
				end
			end
		end

		if FX.EdgeGlow then
			local a = 0.4 + math.sin(fxClock * 1.1) * 0.15 * inten
			for _, g in ipairs(fxGlows) do
				if g and g.Parent then
					g.BackgroundTransparency = math.clamp(a, 0.05, 0.88)
				end
			end
		end

		for _, f in ipairs(fxFollows) do
			if f.A and f.A.Parent and f.B and f.B.Parent then
				f.B.Position = f.A.Position
				f.B.Size = UDim2.new(0, f.A.AbsoluteSize.X + f.Pad, 0, f.A.AbsoluteSize.Y + f.Pad)
				f.B.Visible = f.A.Visible and FX.Master and FX.EdgeGlow
			end
		end
	end)
end

local function FxRim(stroke, baseDeg, speed, pulseBase, pulseAmp)
	if not stroke or not stroke.Parent then return end
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(Theme.Accent, Theme.AccentAlt, Color3.fromRGB(120, 60, 240), Theme.Accent)
	g.Rotation = baseDeg or 0
	g.Parent = stroke
	table.insert(fxGradients, { Gradient = g, Base = baseDeg or 0, Speed = speed or 34 })
	if pulseBase then
		table.insert(fxPulses, { Stroke = stroke, Base = pulseBase, Amp = pulseAmp or 0.06, Speed = 2.1, Phase = math.random() * 6.2 })
	end
	FxStartLoop()
	return g
end

local function FxPulseStroke(stroke, base, amp, speed)
	if not stroke or not stroke.Parent then return end
	table.insert(fxPulses, { Stroke = stroke, Base = base or 0.1, Amp = amp or 0.07, Speed = speed or 2.4, Phase = math.random() * 6.2 })
	FxStartLoop()
end

local function FxScan(host, count, speed, col, span)
	if not host or not host.Parent then return end
	host.ClipsDescendants = true
	local holder = Instance.new("Frame")
	holder.Name = "FX_Scanlines"
	holder.ZIndex = 200
	holder.Size = UDim2.new(1, 0, 1, 0)
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.Parent = host

	local totalSpan = span or 240
	local gap = totalSpan / math.max(count, 1)
	for i = 1, count do
		local line = Instance.new("Frame")
		line.ZIndex = 200
		line.Size = UDim2.new(1, 0, 0, 1)
		line.Position = UDim2.new(0, 0, 0, (i - 1) * gap)
		line.BackgroundColor3 = col or Theme.AccentAlt
		line.BackgroundTransparency = 0.93
		line.BorderSizePixel = 0
		line.Parent = holder
	end

	table.insert(fxScans, { Frame = holder, Offset = 0, Speed = speed or 30, Span = totalSpan })
	FxStartLoop()
	return holder
end

local function FxDust(host, count, col)
	if not host or not host.Parent then return end
	host.ClipsDescendants = true
	local holder = Instance.new("Frame")
	holder.Name = "FX_Dust"
	holder.ZIndex = 190
	holder.Size = UDim2.new(1, 0, 1, 0)
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.Parent = host

	for _ = 1, count do
		local dot = Instance.new("Frame")
		dot.ZIndex = 190
		local sizePx = math.random(2, 3)
		dot.Size = UDim2.new(0, sizePx, 0, sizePx)
		dot.BackgroundColor3 = col or Theme.AccentAlt
		dot.BackgroundTransparency = 0.6
		dot.BorderSizePixel = 0
		dot.Parent = holder
		Corner(dot, 2)
		local startX = math.random() * 0.96
		dot.Position = UDim2.new(startX, 0, math.random(), 0)
		table.insert(fxParticles, {
			Dot = dot, X = startX, Speed = 0.02 + math.random() * 0.05,
			Wobble = 0.8 + math.random() * 1.4, Phase = math.random() * 6.2, Life = math.random() * 8
		})
	end

	FxStartLoop()
	return holder
end

local function FxCornerBrackets(host, col, len, thick, inset)
	if not host or not host.Parent then return end
	local spots = {
		{ UDim2.new(0, inset, 0, inset), Vector2.new(0, 0) },
		{ UDim2.new(1, -inset, 0, inset), Vector2.new(1, 0) },
		{ UDim2.new(0, inset, 1, -inset), Vector2.new(0, 1) },
		{ UDim2.new(1, -inset, 1, -inset), Vector2.new(1, 1) }
	}
	for _, spot in ipairs(spots) do
		local pos, anchor = spot[1], spot[2]
		local hBar = Instance.new("Frame")
		hBar.AnchorPoint = Vector2.new(anchor.X, anchor.Y)
		hBar.Position = pos
		hBar.Size = UDim2.new(0, len, 0, thick)
		hBar.BackgroundColor3 = col
		hBar.BorderSizePixel = 0
		hBar.ZIndex = 60
		hBar.Parent = host
		Corner(hBar, 1)

		local vBar = Instance.new("Frame")
		vBar.AnchorPoint = Vector2.new(anchor.X, anchor.Y)
		vBar.Position = pos
		vBar.Size = UDim2.new(0, thick, 0, len)
		vBar.BackgroundColor3 = col
		vBar.BorderSizePixel = 0
		vBar.ZIndex = 60
		vBar.Parent = host
		Corner(vBar, 1)
	end
end

local GLITCH_GLYPHS = { "#", "%", "&", "@", "*", "=", "+", "!", "0", "1", "Z", "X", "/", "\\" }

local function FxGlitchLabel(label, finalText)
	if not label or not label.Parent then return end
	local target = finalText or label.Text
	if not FX.Master or not FX.Glitch then
		label.Text = target
		return
	end
	task.spawn(function()
		for _ = 1, 4 do
			if not label.Parent then return end
			local out = ""
			for i = 1, #target do
				local c = string.sub(target, i, i)
				if c ~= " " and math.random() < 0.4 then
					out = out .. GLITCH_GLYPHS[math.random(#GLITCH_GLYPHS)]
				else
					out = out .. c
				end
			end
			label.Text = out
			task.wait(0.04)
		end
		if label.Parent then label.Text = target end
	end)
end

local function FxShimmer(btn)
	if not btn or btn:FindFirstChild("FX_Shimmer") then return end
	btn.ClipsDescendants = true

	local shine = Instance.new("Frame")
	shine.Name = "FX_Shimmer"
	shine.Size = UDim2.new(0, 54, 1, 0)
	shine.Position = UDim2.new(0, -70, 0, 0)
	shine.BackgroundColor3 = Theme.Text
	shine.BackgroundTransparency = 0.86
	shine.BorderSizePixel = 0
	shine.ZIndex = 5
	shine.Parent = btn

	local g = Instance.new("UIGradient")
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(1, 1)
	})
	g.Parent = shine

	btn.MouseEnter:Connect(function()
		if not FX.Master or not FX.HoverShimmer or not shine.Parent then return end
		shine.Position = UDim2.new(0, -70, 0, 0)
		TweenService:Create(shine, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.new(1, 20, 0, 0)
		}):Play()
	end)
	return shine
end

local function FxRipple(btn)
	if not btn then return end
	btn.ClipsDescendants = true
	btn.MouseButton1Down:Connect(function()
		if not FX.Master or not FX.ClickRipple or not btn.Parent then return end
		local rip = Instance.new("Frame")
		rip.Name = "FX_Ripple"
		rip.AnchorPoint = Vector2.new(0.5, 0.5)
		rip.Position = UDim2.new(0.5, 0, 0.5, 0)
		rip.Size = UDim2.new(0, 6, 0, 6)
		rip.BackgroundColor3 = Theme.AccentAlt
		rip.BackgroundTransparency = 0.55
		rip.BorderSizePixel = 0
		rip.ZIndex = math.max(btn.ZIndex + 1, 6)
		rip.Parent = btn
		Corner(rip, 999)
		local tw = TweenService:Create(rip, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, 160, 0, 160),
			BackgroundTransparency = 1
		})
		tw:Play()
		tw.Completed:Connect(function()
			if rip and rip.Parent then rip:Destroy() end
		end)
	end)
end

local function FxTouch(btn)
	if not btn then return end
	FxShimmer(btn)
	FxRipple(btn)
end

local BiteFrames = {
	table.concat({
		" ╔════╗     ╔════╗ ",
		" ║▓██▓║  ◈  ║▓██▓║ ",
		" ╚═▼══╝     ╚══▼═╝ ",
		" ╔═▲══╗     ╔══▲═╗ ",
		" ║▓██▓║  ◈  ║▓██▓║ ",
		" ╚════╝     ╚════╝ "
	}, "\n"),
	table.concat({
		"   ╔════╗   ╔════╗   ",
		"   ║▓██▓║ ◆ ║▓██▓║   ",
		"   ╚═▼══╝═══╚══▼═╝   ",
		"   ╔═▲══╗═══╔══▲═╗   ",
		"   ║▓██▓║ ◆ ║▓██▓║   ",
		"   ╚════╝   ╚════╝   "
	}, "\n"),
	table.concat({
		"     ╔════╗ ╔════╗   ",
		"     ║▓██▓║ ║▓██▓║   ",
		"     ╚═▼══╝ ╚══▼═╝   ",
		"     ╔═▲══╗ ╔══▲═╗   ",
		"     ║▓██▓║ ║▓██▓║   ",
		"     ╚════╝ ╚════╝   "
	}, "\n")
}

local subtitleToken = 0
local activeSubtitleConn = nil
local activeSubtitleHideTask = nil

local function StopActiveSubtitleTracker()
	if activeSubtitleConn then
		pcall(function() activeSubtitleConn:Disconnect() end)
		activeSubtitleConn = nil
	end
	if activeSubtitleHideTask then
		pcall(function() task.cancel(activeSubtitleHideTask) end)
		activeSubtitleHideTask = nil
	end
end

local function DestroySubtitleGui()
	subtitleToken += 1
	StopActiveSubtitleTracker()
	pcall(function()
		local g = UiParent:FindFirstChild("TOK3RSubtitlesGui")
		if g then g:Destroy() end
	end)
end

local function GetOrCreateSubtitleBanner(accentCol)
	local subGui = UiParent:FindFirstChild("TOK3RSubtitlesGui")
	if not subGui then
		subGui = NewScreenGui("TOK3RSubtitlesGui", 1000010)
	end

	local banner = subGui:FindFirstChild("SubtitleBanner")
	if not banner then
		banner = Instance.new("Frame")
		banner.Name = "SubtitleBanner"
		banner.AnchorPoint = Vector2.new(0.5, 1)
		banner.Position = UDim2.new(0.5, 0, 1, -26)
		banner.Size = UDim2.new(0, 380, 0, 34)
		banner.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
		banner.BackgroundTransparency = 0.12
		banner.BorderSizePixel = 0
		banner.Parent = subGui
		Corner(banner, 8)
		local bStroke = Stroke(banner, accentCol or Theme.AccentAlt, 1.4, 0.15)
		bStroke.Name = "SubStroke"

		local lbl = Instance.new("TextLabel")
		lbl.Name = "SubLabel"
		lbl.Size = UDim2.new(1, -16, 1, 0)
		lbl.Position = UDim2.new(0, 8, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.TextColor3 = Theme.Text
		lbl.TextStrokeTransparency = 0.25
		lbl.TextWrapped = true
		lbl.Parent = banner
	end

	return banner, banner:FindFirstChild("SubLabel"), banner:FindFirstChild("SubStroke"), subGui
end

local function SetSubtitleTextNow(text, accentCol)
	local banner, lbl, bStroke = GetOrCreateSubtitleBanner(accentCol)
	if lbl then
		lbl.Text = tostring(text or "")
		lbl.TextTransparency = 0
	end
	if bStroke and accentCol then bStroke.Color = accentCol end
	if banner then
		banner.Visible = true
		banner.BackgroundTransparency = 0.12
	end
end

local function HideSubtitleAfter(delaySec, myToken, destroyGuiAfter)
	if activeSubtitleHideTask then
		pcall(function() task.cancel(activeSubtitleHideTask) end)
		activeSubtitleHideTask = nil
	end
	activeSubtitleHideTask = task.delay(math.max(0.15, tonumber(delaySec) or 0.5), function()
		if subtitleToken ~= myToken then return end
		local banner, lbl, _, subGui = GetOrCreateSubtitleBanner()
		if banner and banner.Parent then
			local fadeOut = TweenService:Create(banner, TweenInfo.new(0.22), { BackgroundTransparency = 1 })
			fadeOut:Play()
			if lbl then
				TweenService:Create(lbl, TweenInfo.new(0.22), { TextTransparency = 1 }):Play()
			end
			fadeOut.Completed:Wait()
			if subtitleToken == myToken then
				if destroyGuiAfter and subGui and subGui.Parent then
					subGui:Destroy()
				elseif banner and banner.Parent then
					banner.Visible = false
				end
			end
		elseif destroyGuiAfter and subGui and subGui.Parent then
			subGui:Destroy()
		end
	end)
end

local function FollowSoundWithCues(sound, cues, accentCol, defaultDuration, destroyGuiWhenDone)
	subtitleToken += 1
	local myToken = subtitleToken
	StopActiveSubtitleTracker()

	local sortedCues = {}
	for _, c in ipairs(cues or {}) do table.insert(sortedCues, c) end
	if #sortedCues == 0 then
		table.insert(sortedCues, { atRatio = 0, fallbackSec = 0, text = "" })
	end

	local firedIdx = 0
	local elapsedFallback = 0
	local hasRealLength = false

	local function GetCueTriggerTime(cue, idx)
		if hasRealLength and sound and sound.TimeLength > 0 then
			if type(cue.atSec) == "number" then
				return math.clamp(cue.atSec, 0, sound.TimeLength)
			end
			local ratio = tonumber(cue.atRatio) or ((idx - 1) / math.max(#sortedCues, 1))
			return math.clamp(ratio, 0, 1) * sound.TimeLength
		end
		if type(cue.fallbackSec) == "number" then return cue.fallbackSec end
		return (idx - 1) * 0.85
	end

	local function AdvanceToTime(currentSec)
		while firedIdx < #sortedCues do
			local nextIdx = firedIdx + 1
			local triggerSec = GetCueTriggerTime(sortedCues[nextIdx], nextIdx)
			if currentSec + 0.02 >= triggerSec then
				firedIdx = nextIdx
				SetSubtitleTextNow(sortedCues[firedIdx].text, accentCol)
			else
				break
			end
		end
	end

	local function RefreshLengthState()
		if sound and sound.Parent and sound.TimeLength and sound.TimeLength > 0 then
			hasRealLength = true
		end
	end

	RefreshLengthState()
	AdvanceToTime(0)

	local loadedConn = sound.Loaded:Connect(function()
		if subtitleToken ~= myToken then return end
		RefreshLengthState()
		AdvanceToTime(sound.TimePosition or 0)
	end)

	local endedConn = sound.Ended:Connect(function()
		if subtitleToken ~= myToken then return end
		AdvanceToTime(hasRealLength and sound.TimeLength or 999)
		StopActiveSubtitleTracker()
		HideSubtitleAfter(0.45, myToken, destroyGuiWhenDone)
	end)

	local destConn = sound.Destroying:Connect(function()
		if subtitleToken ~= myToken then return end
		HideSubtitleAfter(0.35, myToken, destroyGuiWhenDone)
	end)

	local stepConn = RunService.RenderStepped:Connect(function(dt)
		if subtitleToken ~= myToken then
			StopActiveSubtitleTracker()
			return
		end
		if not sound or not sound.Parent then
			StopActiveSubtitleTracker()
			HideSubtitleAfter(0.35, myToken, destroyGuiWhenDone)
			return
		end

		RefreshLengthState()
		if hasRealLength then
			if sound.IsPlaying or sound.TimePosition > 0 then
				AdvanceToTime(sound.TimePosition)
			end
			if (not sound.IsPlaying) and sound.TimePosition >= math.max(0, sound.TimeLength - 0.05) then
				AdvanceToTime(sound.TimeLength)
				StopActiveSubtitleTracker()
				HideSubtitleAfter(0.45, myToken, destroyGuiWhenDone)
			end
		else
			if sound.IsPlaying then
				elapsedFallback += dt * (sound.PlaybackSpeed or 1)
			else
				elapsedFallback += dt
			end
			AdvanceToTime(elapsedFallback)
			if elapsedFallback >= (defaultDuration or 1.8) then
				StopActiveSubtitleTracker()
				HideSubtitleAfter(0.35, myToken, destroyGuiWhenDone)
			end
		end
	end)

	activeSubtitleConn = {
		Disconnect = function()
			pcall(function() loadedConn:Disconnect() end)
			pcall(function() endedConn:Disconnect() end)
			pcall(function() destConn:Disconnect() end)
			pcall(function() stepConn:Disconnect() end)
		end
	}
end

local function SafePlaySound(soundId, name, volume, looped, cues, accentCol, dur, destroySubAfter)
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = soundId
	s.Volume = volume or 0.8
	s.Looped = looped and true or false
	s.Parent = SoundService

	if cues then
		FollowSoundWithCues(s, cues, accentCol or Theme.AccentAlt, dur or 2.0, destroySubAfter and true or false)
	end

	task.spawn(function() pcall(function() s:Play() end) end)

	task.delay(math.max(5.0, (dur or 2.0) + 2.5), function()
		if s and s.Parent then pcall(function() s:Destroy() end) end
	end)
	return s
end

local function PlayIntroSound()
	return SafePlaySound(INTRO_SOUND_ID, "TOK3RBiteIntroSound", 0.85, false, INTRO_SUBTITLE_CUES, Theme.AccentAlt, 2.6, false)
end

local function PlayWinnerIsMeCloseSound()
	pcall(function()
		local prev = SoundService:FindFirstChild("TOK3RHubCloseSound")
		if prev then prev:Destroy() end
	end)
	local s = SafePlaySound(WINNER_IS_ME_SOUND_ID, "TOK3RHubCloseSound", 0.9, false, CLOSE_SUBTITLE_CUES, Theme.Green, 1.5, true)
	task.delay(2.2, DestroySubtitleGui)
	return s
end

local function ShowBiteIntro(selectedMode, onComplete)
	local introGui = NewScreenGui("TOK3RBiteIntroGui", 1000001)

	local bg = Instance.new("Frame")
	bg.Size = UDim2.new(1, 0, 1, 0)
	bg.BackgroundColor3 = Color3.fromRGB(5, 6, 11)
	bg.BorderSizePixel = 0
	bg.Parent = introGui

	local flash = Instance.new("Frame")
	flash.Size = UDim2.new(1, 0, 1, 0)
	flash.BackgroundColor3 = Theme.AccentAlt
	flash.BackgroundTransparency = 1
	flash.BorderSizePixel = 0
	flash.Parent = bg

	local box = Instance.new("Frame")
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Size = UDim2.new(0, 300, 0, 190)
	box.Position = UDim2.new(0.5, 0, 0.5, 0)
	box.BackgroundColor3 = Color3.fromRGB(10, 12, 20)
	box.BorderSizePixel = 0
	box.ClipsDescendants = true
	box.Parent = bg
	Corner(box, 14)
	local boxStroke = Stroke(box, Theme.AccentAlt, 1.6, 0.12)
	FxRim(boxStroke, 35, 70, 0.12, 0.08)
	FxScan(box, 10, 46, Theme.AccentAlt, 120)
	FxCornerBrackets(box, Theme.AccentAlt, 10, 2, 5)

	local jawArt = Instance.new("TextLabel")
	jawArt.Size = UDim2.new(1, -16, 0, 96)
	jawArt.Position = UDim2.new(0, 8, 0, 30)
	jawArt.BackgroundTransparency = 1
	jawArt.Font = Enum.Font.Code
	jawArt.Text = BiteFrames[1]
	jawArt.TextColor3 = Theme.Text
	jawArt.TextSize = 10
	jawArt.ZIndex = 3
	jawArt.Parent = box

	local watermarkTag = Instance.new("TextLabel")
	watermarkTag.AnchorPoint = Vector2.new(0.5, 0.5)
	watermarkTag.Size = UDim2.new(0, 176, 0, 26)
	watermarkTag.Position = UDim2.new(0.5, 0, 0.82, 0)
	watermarkTag.BackgroundColor3 = Color3.fromRGB(16, 19, 30)
	watermarkTag.BorderSizePixel = 0
	watermarkTag.Font = Enum.Font.GothamBlack
	watermarkTag.Text = "★ ŦØ₭3Ɽ ★"
	watermarkTag.TextColor3 = Theme.Text
	watermarkTag.TextSize = 15
	watermarkTag.ZIndex = 5
	watermarkTag.Parent = box
	Corner(watermarkTag, 7)
	local tagStroke = Stroke(watermarkTag, Theme.AccentAlt, 1.2, 0.2)
	FxRim(tagStroke, 0, 90, 0.2, 0.1)

	local subLbl = Instance.new("TextLabel")
	subLbl.Size = UDim2.new(1, -24, 0, 18)
	subLbl.Position = UDim2.new(0, 12, 0, 8)
	subLbl.BackgroundTransparency = 1
	subLbl.Font = Enum.Font.GothamBold
	subLbl.Text = "OPENING JAW..."
	subLbl.TextColor3 = Theme.Green
	subLbl.TextSize = 10
	subLbl.ZIndex = 3
	subLbl.Parent = box

	PlayIntroSound()

	local done = false
	local function FinishIntro()
		if done then return end
		done = true
		if introGui and introGui.Parent then introGui:Destroy() end
		if onComplete then onComplete(selectedMode) end
	end

	task.spawn(function()
		local steps = {
			{ frame = 1, text = "OPENING JAW...", col = Theme.AccentAlt, scale = 1.0, wait = 0.22, flash = false },
			{ frame = 2, text = "BITING DOWN...", col = Theme.Amber, scale = 1.14, wait = 0.20, flash = false },
			{ frame = 3, text = "CHOMP!", col = Theme.Red, scale = 1.26, wait = 0.24, flash = true },
			{ frame = 2, text = "RE-OPENING...", col = Theme.AccentAlt, scale = 1.06, wait = 0.20, flash = false },
			{ frame = 3, text = "SNAP CUT -> " .. string.upper(selectedMode), col = Theme.Green, scale = 0.85, wait = 0.28, flash = false }
		}

		for _, st in ipairs(steps) do
			if not introGui.Parent or done then return end
			jawArt.Text = BiteFrames[st.frame]
			jawArt.TextColor3 = st.flash and Theme.Red or Theme.Text
			boxStroke.Color = st.col
			subLbl.Text = st.text
			subLbl.TextColor3 = st.col

			if st.flash then
				flash.BackgroundTransparency = 0.55
				TweenService:Create(flash, TweenInfo.new(0.28), { BackgroundTransparency = 1 }):Play()
			end

			TweenService:Create(watermarkTag, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				TextSize = math.clamp(math.floor(15 * st.scale), 11, 22)
			}):Play()

			task.wait(st.wait)
		end

		FinishIntro()
	end)
end

local applyLite = function() end
local bootShown = false

local function LaunchBootOverlay()
	if bootShown then return end
	bootShown = true

	pcall(function()
		local bootGui = NewScreenGui("TOK3RBootScreen", 1000000)
		local bg = Instance.new("Frame")
		bg.Size = UDim2.new(1, 0, 1, 0)
		bg.BackgroundColor3 = Color3.fromRGB(4, 5, 9)
		bg.BackgroundTransparency = 0.06
		bg.BorderSizePixel = 0
		bg.Parent = bootGui

		local tapCatcher = Instance.new("TextButton")
		tapCatcher.Size = UDim2.new(1, 0, 1, 0)
		tapCatcher.BackgroundTransparency = 1
		tapCatcher.Text = ""
		tapCatcher.AutoButtonColor = false
		tapCatcher.ZIndex = 2
		tapCatcher.Parent = bg

		for i = 1, 12 do
			local col = Instance.new("Frame")
			col.Size = UDim2.new(0, 1, 0, math.random(30, 90))
			col.Position = UDim2.new((i - 0.5) / 12, 0, math.random() * -1, 0)
			col.BackgroundColor3 = Theme.AccentAlt
			col.BackgroundTransparency = math.random(70, 92) / 100
			col.BorderSizePixel = 0
			col.ZIndex = 1
			col.Parent = bg
			task.spawn(function()
				while col.Parent do
					col.Position = UDim2.new(col.Position.X.Scale, 0, -0.3, 0)
					TweenService:Create(col, TweenInfo.new(1.4 + math.random() * 1.6, Enum.EasingStyle.Linear), {
						Position = UDim2.new(col.Position.X.Scale, 0, 1.2, 0)
					}):Play()
					task.wait(1.5 + math.random() * 1.8)
				end
			end)
		end

		local panel = Instance.new("Frame")
		panel.AnchorPoint = Vector2.new(0.5, 0.5)
		panel.Size = UDim2.new(0.92, 0, 0.8, 0)
		panel.Position = UDim2.new(0.5, 0, 0.53, 0)
		panel.BackgroundColor3 = Color3.fromRGB(9, 11, 18)
		panel.BackgroundTransparency = 1
		panel.BorderSizePixel = 0
		panel.ZIndex = 3
		panel.Parent = bg
		Corner(panel, 12)
		local panelStroke = Stroke(panel, Theme.AccentAlt, 1.5, 0.2)
		FxRim(panelStroke, 30, 48, 0.2, 0.1)
		FxScan(panel, 10, 26, Theme.AccentAlt, 160)

		local topBarBg = Instance.new("Frame")
		topBarBg.Size = UDim2.new(1, -16, 0, 22)
		topBarBg.Position = UDim2.new(0, 8, 0, 7)
		topBarBg.BackgroundColor3 = Color3.fromRGB(14, 17, 27)
		topBarBg.BorderSizePixel = 0
		topBarBg.ZIndex = 4
		topBarBg.Parent = panel
		Corner(topBarBg, 7)

		local topBar = Instance.new("TextLabel")
		topBar.Size = UDim2.new(1, -18, 1, 0)
		topBar.Position = UDim2.new(0, 10, 0, 0)
		topBar.BackgroundTransparency = 1
		topBar.Font = Enum.Font.Code
		topBar.Text = "TTY0 // TOK3R_BOOT_LOADER"
		topBar.TextColor3 = Theme.AccentAlt
		topBar.TextSize = 9
		topBar.TextXAlignment = Enum.TextXAlignment.Left
		topBar.Parent = topBarBg

		local biteBox = Instance.new("Frame")
		biteBox.Size = UDim2.new(1, -16, 0, 60)
		biteBox.Position = UDim2.new(0, 8, 0, 34)
		biteBox.BackgroundColor3 = Color3.fromRGB(6, 8, 13)
		biteBox.BorderSizePixel = 0
		biteBox.ClipsDescendants = true
		biteBox.ZIndex = 4
		biteBox.Parent = panel
		Corner(biteBox, 8)

		local biteArt = Instance.new("TextLabel")
		biteArt.Size = UDim2.new(1, -12, 1, -4)
		biteArt.Position = UDim2.new(0, 6, 0, 2)
		biteArt.BackgroundTransparency = 1
		biteArt.Font = Enum.Font.Code
		biteArt.Text = BiteFrames[1]
		biteArt.TextColor3 = Theme.Text
		biteArt.TextSize = 8
		biteArt.TextYAlignment = Enum.TextYAlignment.Center
		biteArt.Parent = biteBox

		local logFrame = Instance.new("ScrollingFrame")
		logFrame.Size = UDim2.new(1, -16, 0, 76)
		logFrame.Position = UDim2.new(0, 8, 0, 99)
		logFrame.BackgroundColor3 = Color3.fromRGB(6, 8, 13)
		logFrame.BorderSizePixel = 0
		logFrame.ScrollBarThickness = 2
		logFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
		logFrame.Parent = panel
		Corner(logFrame, 8)

		local logLayout = Instance.new("UIListLayout")
		logLayout.SortOrder = Enum.SortOrder.LayoutOrder
		logLayout.Padding = UDim.new(0, 2)
		logLayout.Parent = logFrame

		logLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			logFrame.CanvasSize = UDim2.new(0, 0, 0, logLayout.AbsoluteContentSize.Y + 8)
			logFrame.CanvasPosition = Vector2.new(0, math.max(0, logLayout.AbsoluteContentSize.Y - logFrame.AbsoluteSize.Y + 8))
		end)

		local barBg = Instance.new("Frame")
		barBg.Size = UDim2.new(1, -58, 0, 8)
		barBg.Position = UDim2.new(0, 8, 0, 182)
		barBg.BackgroundColor3 = Theme.SwitchOff
		barBg.BorderSizePixel = 0
		barBg.ClipsDescendants = true
		barBg.Parent = panel
		Corner(barBg, 4)

		local barFill = Instance.new("Frame")
		barFill.Size = UDim2.new(0.02, 0, 1, 0)
		barFill.BackgroundColor3 = Theme.Green
		barFill.BorderSizePixel = 0
		barFill.Parent = barBg
		Corner(barFill, 4)

		local pctLbl = Instance.new("TextLabel")
		pctLbl.Size = UDim2.new(0, 38, 0, 12)
		pctLbl.Position = UDim2.new(1, -46, 0, 180)
		pctLbl.BackgroundTransparency = 1
		pctLbl.Font = Enum.Font.Code
		pctLbl.Text = "0%"
		pctLbl.TextColor3 = Theme.Green
		pctLbl.TextSize = 9
		pctLbl.TextXAlignment = Enum.TextXAlignment.Right
		pctLbl.Parent = panel

		local statusLbl = Instance.new("TextLabel")
		statusLbl.Size = UDim2.new(1, -16, 0, 14)
		statusLbl.Position = UDim2.new(0, 8, 0, 194)
		statusLbl.BackgroundTransparency = 1
		statusLbl.Font = Enum.Font.Code
		statusLbl.Text = "> ready"
		statusLbl.TextColor3 = Theme.Text
		statusLbl.TextSize = 8.5
		statusLbl.TextXAlignment = Enum.TextXAlignment.Left
		statusLbl.Parent = panel

		local btnHolder = Instance.new("Frame")
		btnHolder.Size = UDim2.new(1, -16, 0, 32)
		btnHolder.Position = UDim2.new(0, 8, 1, -40)
		btnHolder.BackgroundTransparency = 1
		btnHolder.ZIndex = 6
		btnHolder.Parent = panel

		local function ModeBtn(txt, x, col)
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(0.485, 0, 1, 0)
			b.Position = UDim2.new(x, 0, 0, 0)
			b.BackgroundColor3 = Theme.Card
			b.BorderSizePixel = 0
			b.AutoButtonColor = false
			b.Font = Enum.Font.Code
			b.Text = txt
			b.TextColor3 = col
			b.TextSize = 9
			b.ZIndex = 7
			b.Parent = btnHolder
			Corner(b, 8)
			FxRim(Stroke(b, col, 1.2, 0.25), 0, 60, 0.25, 0.1)
			FxTouch(b)
			return b
		end

		local liteBtn = ModeBtn("[1] LITE", 0, Theme.AccentAlt)
		local heavyBtn = ModeBtn("[2] FULL", 0.515, Theme.Green)

		TweenService:Create(panel, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundTransparency = 0
		}):Play()

		local picked = false
		local keyConn = nil

		local function FinishPick(mode)
			if picked then return end
			picked = true
			if keyConn then
				keyConn:Disconnect()
				keyConn = nil
			end
			statusLbl.Text = "> launching " .. string.upper(mode)
			if mode == "Lightweight" then
				pcall(applyLite)
			end
			local fadeTween = TweenService:Create(panel, TweenInfo.new(0.14), { BackgroundTransparency = 1 })
			fadeTween:Play()
			fadeTween.Completed:Wait()
			if bootGui.Parent then bootGui:Destroy() end
			ShowBiteIntro(mode, nil)
		end

		task.spawn(function()
			local steps = {
				"[OK] parent bounded",
				"[OK] hub frame mounted",
				"[OK] nav + pages",
				"[OK] aim + ESP core",
				"[OK] auras + movement + music",
				"[READY] tap or press [1] / [2]"
			}
			for i, txt in ipairs(steps) do
				if not bootGui.Parent or picked then return end
				biteArt.Text = BiteFrames[((i - 1) % 3) + 1]
				local line = Instance.new("TextLabel")
				line.Size = UDim2.new(1, 0, 0, 12)
				line.BackgroundColor3 = Theme.Green
				line.BackgroundTransparency = 0.85
				line.Font = Enum.Font.Code
				line.Text = txt
				line.TextColor3 = Theme.Green
				line.TextSize = 8
				line.TextXAlignment = Enum.TextXAlignment.Left
				line.Parent = logFrame
				local p = i / #steps
				pctLbl.Text = math.floor(p * 100) .. "%"
				TweenService:Create(barFill, TweenInfo.new(0.2), { Size = UDim2.new(p, 0, 1, 0) }):Play()
				task.wait(0.12)
			end
		end)

		keyConn = UserInputService.InputBegan:Connect(function(input, processed)
			if processed or picked then return end
			if input.KeyCode == Enum.KeyCode.One then
				FinishPick("Lightweight")
			elseif input.KeyCode == Enum.KeyCode.Two then
				FinishPick("High Weight")
			end
		end)

		liteBtn.MouseButton1Click:Connect(function() FinishPick("Lightweight") end)
		heavyBtn.MouseButton1Click:Connect(function() FinishPick("High Weight") end)
		tapCatcher.MouseButton1Click:Connect(function() FinishPick("High Weight") end)
	end)
end

local function BuildHubFX(ctx)
	local sg = ctx.ScreenGui
	local main = ctx.MainFrame
	if not sg or not main then return { Cleanup = function() end } end

	local created = {}

	local halo = Instance.new("Frame")
	halo.Name = "FX_Halo"
	halo.AnchorPoint = Vector2.new(0.5, 0.5)
	halo.Position = main.Position
	halo.BackgroundColor3 = Theme.Accent
	halo.BackgroundTransparency = 0.45
	halo.BorderSizePixel = 0
	halo.ZIndex = 44
	halo.Visible = main.Visible and FX.Master and FX.EdgeGlow
	halo.Parent = sg
	Corner(halo, 20)
	table.insert(fxGlows, halo)
	table.insert(fxFollows, { A = main, B = halo, Pad = 26 })
	if ctx.accentFills then
		table.insert(ctx.accentFills, halo)
	end
	table.insert(created, halo)

	FxCornerBrackets(main, Theme.AccentAlt, 12, 2, 6)
	FxScan(main, 10, 34, Theme.AccentAlt, 260)
	FxDust(main, 12, Theme.AccentAlt)

	local hud = Instance.new("Frame")
	hud.Name = "FX_Hud"
	hud.Position = UDim2.new(0, 12, 0, 12)
	hud.Size = UDim2.new(0, 150, 0, 40)
	hud.BackgroundColor3 = Theme.Sidebar
	hud.BackgroundTransparency = 0.25
	hud.BorderSizePixel = 0
	hud.ZIndex = 70
	hud.Parent = sg
	Corner(hud, 8)
	FxRim(Stroke(hud, Theme.AccentAlt, 1, 0.3), 90, 40, 0.3, 0.1)

	local hudTitle = Instance.new("TextLabel")
	hudTitle.Size = UDim2.new(1, -12, 0, 14)
	hudTitle.Position = UDim2.new(0, 8, 0, 4)
	hudTitle.BackgroundTransparency = 1
	hudTitle.Font = Enum.Font.Code
	hudTitle.Text = "◈ TOK3R // LIVE"
	hudTitle.TextColor3 = Theme.AccentAlt
	hudTitle.TextSize = 9
	hudTitle.TextXAlignment = Enum.TextXAlignment.Left
	hudTitle.Parent = hud

	local hudStats = Instance.new("TextLabel")
	hudStats.Size = UDim2.new(1, -12, 0, 14)
	hudStats.Position = UDim2.new(0, 8, 0, 19)
	hudStats.BackgroundTransparency = 1
	hudStats.Font = Enum.Font.Code
	hudStats.Text = "0 FPS"
	hudStats.TextColor3 = Theme.Text
	hudStats.TextSize = 9.5
	hudStats.TextXAlignment = Enum.TextXAlignment.Left
	hudStats.Parent = hud
	table.insert(created, hud)

	local frames, lastSample, fps = 0, os.clock(), 0
	local fpsConn = RunService.RenderStepped:Connect(function()
		frames += 1
		local now = os.clock()
		if now - lastSample >= 0.5 then
			fps = math.floor(frames / (now - lastSample) + 0.5)
			frames = 0
			lastSample = now
		end
	end)

	local hudTask = task.spawn(function()
		while hud.Parent do
			local ping = 0
			pcall(function()
				ping = math.floor((LocalPlayer:GetNetworkPing() or 0) * 1000 + 0.5)
			end)
			hudStats.Text = string.format("%d FPS  •  %d ms  •  %s", fps, ping, os.date("%H:%M:%S"))
			task.wait(0.5)
		end
	end)

	local fxCtrls = {}

	local function SetGroupVisible(list, state, requireMainVisible)
		for _, item in ipairs(list) do
			local obj = item.Frame or item.Dot or item
			if obj and obj.Parent then
				if requireMainVisible then
					obj.Visible = state and main.Visible
				else
					obj.Visible = state
				end
			end
		end
	end

	local function RefreshAllVisibility()
		local master = FX.Master
		SetGroupVisible(fxScans, master and FX.Scanlines, false)
		SetGroupVisible(fxParticles, master and FX.Particles, false)
		SetGroupVisible(fxGlows, master and FX.EdgeGlow, true)
		if hud then hud.Visible = master and FX.Hud end
	end

	if ctx.SettingsPage and ctx.Toggle and ctx.Section then
		ctx.Section(ctx.SettingsPage, "Live FX Engine")

		local function FxRow(key, title, desc, col, apply)
			local ctrl = ctx.Track(ctx.Toggle(ctx.SettingsPage, title, desc, col, function(state)
				FX[key] = state
				if key == "Master" then
					RefreshAllVisibility()
				elseif apply then
					apply(state)
				end
			end))
			fxCtrls[key] = ctrl
			ctrl.Set(true, true)
			return ctrl
		end

		FxRow("Master", "Master FX Switch", "Kills or restores every effect", Theme.Green)
		FxRow("RimAnim", "Animated Neon Rims", "Colour-flowing rims on accents", Theme.Accent)
		FxRow("NeonPulse", "Neon Breathing", "Slow transparency pulse on strokes", Theme.AccentAlt)
		FxRow("Scanlines", "Scanline Overlay", "Rolling CRT lines", Theme.AccentAlt, function(state)
			SetGroupVisible(fxScans, state, false)
		end)
		FxRow("Particles", "Floating Dust", "Drifting accent motes", Theme.Text, function(state)
			SetGroupVisible(fxParticles, state, false)
		end)
		FxRow("HoverShimmer", "Hover Shimmer", "Light sweep on hover", Theme.Text)
		FxRow("ClickRipple", "Click Ripples", "Ripple on every press", Theme.AccentAlt)
		FxRow("EdgeGlow", "Edge Glow Halo", "Breathing halo behind window", Theme.Accent, function(state)
			SetGroupVisible(fxGlows, state, true)
		end)
		FxRow("Hud", "Telemetry HUD", "FPS, ping and clock watermark", Theme.Green, function(state)
			hud.Visible = state
		end)
		FxRow("Glitch", "Title Glitch Text", "Random scramble pass on titles", Theme.Accent)

		ctx.Slider(ctx.SettingsPage, "FX Intensity", 0, 200, 100, "%", function(v)
			FX.Intensity = v / 100
		end)

		if ctx.Action then
			ctx.Action(ctx.SettingsPage, "FX Preset: Overdrive", "Everything on at 180%", "Overdrive", Theme.Accent, function()
				for key, ctrl in pairs(fxCtrls) do
					ctrl.Set(true, false)
					FX[key] = true
				end
				FX.Intensity = 1.8
				RefreshAllVisibility()
			end)

			ctx.Action(ctx.SettingsPage, "FX Preset: Subtle", "Rims and glow only", "Subtle", Theme.AccentAlt, function()
				for key, ctrl in pairs(fxCtrls) do
					local keep = (key == "Master" or key == "RimAnim" or key == "EdgeGlow")
					ctrl.Set(keep, false)
					FX[key] = keep
				end
				FX.Intensity = 0.6
				RefreshAllVisibility()
			end)

			ctx.Action(ctx.SettingsPage, "FX Preset: Off", "Disables the whole engine", "FX Off", Theme.Red, function()
				for key, ctrl in pairs(fxCtrls) do
					ctrl.Set(false, false)
					FX[key] = false
				end
				RefreshAllVisibility()
			end)
		end
	end

	return {
		Cleanup = function()
			if fpsConn then fpsConn:Disconnect() end
			pcall(function() task.cancel(hudTask) end)
			for _, obj in ipairs(created) do
				if obj and obj.Parent then obj:Destroy() end
			end
			table.clear(fxGradients)
			table.clear(fxPulses)
			table.clear(fxScans)
			table.clear(fxParticles)
			table.clear(fxGlows)
			table.clear(fxFollows)
			if fxLoopConn then
				fxLoopConn:Disconnect()
				fxLoopConn = nil
			end
		end
	}
end

-- ==================== SHELL ====================

local function BuildShell()
	local ctx = {}

	ctx.alpha = 0
	ctx.conns = {}
	ctx.accentStrokes = {}
	ctx.accentFills = {}
	ctx.surfaceFrames = {}
	ctx.borderStrokes = {}
	ctx.searchable = {}
	ctx.pages = {}
	ctx.navButtons = {}
	ctx.toggles = {}
	ctx.sliders = {}
	ctx.cycles = {}
	ctx.currentPage = nil
	ctx.playerFontEnabled = false

	ctx.pageSubtitles = {
		["Combat & Aim"] = "Aim assist, FOV shape, preview, target HUD, whitelist and wall check.",
		["Visuals & ESP"] = "Box, corners, fill, skeleton, dots, tracers, bars, offscreen, preview & colors.",
		["Auras"] = "Particle auras, point lights, trails and orbiting cores.",
		["Movement"] = "Speed, flight, noclip, infinite jump and camera.",
		["Music"] = "Playlist and custom Sound ID player.",
		["Config"] = "Presets and reset controls.",
		["Settings"] = "Theme, surfaces, corners, opacity, fonts and FX."
	}

	local function TrackConn(conn)
		if conn then table.insert(ctx.conns, conn) end
		return conn
	end
	ctx.Track = TrackConn

	local function TrackedStroke(obj, color, thick, trans, trackAccent)
		local s = Stroke(obj, color, thick, trans)
		if trackAccent then
			table.insert(ctx.accentStrokes, s)
		else
			table.insert(ctx.borderStrokes, s)
		end
		return s
	end
	ctx.TrackedStroke = TrackedStroke

	local function RegisterSurface(frame, kind, baseTrans)
		table.insert(ctx.surfaceFrames, { Frame = frame, Kind = kind, BaseTrans = baseTrans or 0 })
		return frame
	end
	ctx.RegisterSurface = RegisterSurface

	local EspGui = NewScreenGui("TOK3RHubEspGui", 999990)
	local Esp2DCanvas = Instance.new("Frame")
	Esp2DCanvas.Name = "Esp2DCanvas"
	Esp2DCanvas.Size = UDim2.new(1, 0, 1, 0)
	Esp2DCanvas.BackgroundTransparency = 1
	Esp2DCanvas.BorderSizePixel = 0
	Esp2DCanvas.Parent = EspGui
	ctx.EspGui = EspGui
	ctx.Esp2DCanvas = Esp2DCanvas

	local ScreenGui = NewScreenGui("TOK3RHubGui", 999999)
	if not ScreenGui.Parent then
		ShowFatal("Hub ScreenGui could not be parented.")
		return nil
	end
	ctx.ScreenGui = ScreenGui

	local vp = GetViewportSize()
	local isPortrait = vp.Y > vp.X
	local winW = isPortrait and math.min(362, math.max(280, vp.X - 24)) or math.min(620, math.max(320, vp.X - 68))
	local winH = isPortrait and math.min(450, math.max(240, vp.Y * 0.58)) or math.min(340, math.max(200, vp.Y - 46))

	local MainFrame = Instance.new("Frame")
	MainFrame.Name = "MainFrame"
	MainFrame.Size = UDim2.new(0, winW, 0, winH)
	MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	MainFrame.BackgroundColor3 = Theme.Window
	MainFrame.BorderSizePixel = 0
	MainFrame.ClipsDescendants = true
	MainFrame.ZIndex = 45
	MainFrame.Parent = ScreenGui
	Corner(MainFrame, 13)
	local MainRim = TrackedStroke(MainFrame, Theme.Accent, 1.6, 0.1, true)
	FxRim(MainRim, 0, 42, 0.1, 0.05)
	RegisterSurface(MainFrame, "Window", 0)
	ctx.MainFrame = MainFrame
	ctx.MainRim = MainRim

	local Header = Instance.new("Frame")
	Header.Name = "Header"
	Header.Size = UDim2.new(1, 0, 0, 44)
	Header.BackgroundColor3 = Theme.Sidebar
	Header.BorderSizePixel = 0
	Header.ZIndex = 2
	Header.Parent = MainFrame
	RegisterSurface(Header, "Sidebar", 0)
	ctx.Header = Header

	local HeaderLine = Instance.new("Frame")
	HeaderLine.Size = UDim2.new(1, 0, 0, 1)
	HeaderLine.Position = UDim2.new(0, 0, 1, -1)
	HeaderLine.BackgroundColor3 = Theme.Accent
	HeaderLine.BackgroundTransparency = 0.55
	HeaderLine.BorderSizePixel = 0
	HeaderLine.Parent = Header
	local headerLineGradient = AddAccentGradient(HeaderLine, Theme.Accent, Theme.AccentAlt, 0)
	table.insert(fxGradients, { Gradient = headerLineGradient, Base = 0, Speed = 60 })
	ctx.HeaderLine = HeaderLine

	local LogoBadge = Instance.new("Frame")
	LogoBadge.Size = UDim2.new(0, 28, 0, 28)
	LogoBadge.Position = UDim2.new(0, 10, 0.5, -14)
	LogoBadge.BackgroundColor3 = Color3.fromRGB(32, 26, 68)
	LogoBadge.BorderSizePixel = 0
	LogoBadge.Parent = Header
	Corner(LogoBadge, 8)
	local logoStroke = TrackedStroke(LogoBadge, Theme.Accent, 1.3, 0.2, true)
	FxRim(logoStroke, 0, 110, 0.2, 0.12)

	local LogoLetter = Instance.new("TextLabel")
	LogoLetter.Size = UDim2.new(1, 0, 1, 0)
	LogoLetter.BackgroundTransparency = 1
	LogoLetter.Font = Enum.Font.GothamBlack
	LogoLetter.Text = "T"
	LogoLetter.TextColor3 = Theme.Text
	LogoLetter.TextSize = 14
	LogoLetter.Parent = LogoBadge

	local BrandTitle = Instance.new("TextLabel")
	BrandTitle.Size = UDim2.new(0, 150, 1, 0)
	BrandTitle.Position = UDim2.new(0, 44, 0, 0)
	BrandTitle.BackgroundTransparency = 1
	BrandTitle.Font = Enum.Font.GothamBlack
	BrandTitle.Text = "TOK3R HUB"
	BrandTitle.TextColor3 = Theme.Text
	BrandTitle.TextSize = 13
	BrandTitle.TextXAlignment = Enum.TextXAlignment.Left
	BrandTitle.TextTruncate = Enum.TextTruncate.AtEnd
	BrandTitle.Parent = Header
	ctx.BrandTitle = BrandTitle

	local searchW = math.clamp(winW - 290, 64, 126)
	local SearchBoxHolder = Instance.new("Frame")
	SearchBoxHolder.Size = UDim2.new(0, searchW, 0, 26)
	SearchBoxHolder.Position = UDim2.new(1, -(76 + searchW), 0.5, -13)
	SearchBoxHolder.BackgroundColor3 = Theme.Card
	SearchBoxHolder.BorderSizePixel = 0
	SearchBoxHolder.Parent = Header
	Corner(SearchBoxHolder, 7)
	local searchStroke = TrackedStroke(SearchBoxHolder, Theme.Stroke, 1, 0.4, false)
	RegisterSurface(SearchBoxHolder, "Card", 0)

	local SearchInput = Instance.new("TextBox")
	SearchInput.Size = UDim2.new(1, -12, 1, 0)
	SearchInput.Position = UDim2.new(0, 6, 0, 0)
	SearchInput.BackgroundTransparency = 1
	SearchInput.Font = Enum.Font.Gotham
	SearchInput.PlaceholderText = "Search..."
	SearchInput.PlaceholderColor3 = Theme.Muted
	SearchInput.Text = ""
	SearchInput.TextColor3 = Theme.Text
	SearchInput.TextSize = 11
	SearchInput.TextXAlignment = Enum.TextXAlignment.Left
	SearchInput.ClearTextOnFocus = false
	SearchInput.Parent = SearchBoxHolder

	TrackConn(SearchInput.Focused:Connect(function()
		TweenService:Create(searchStroke, TweenInfo.new(0.15), { Color = Theme.Accent, Transparency = 0.1 }):Play()
	end))
	TrackConn(SearchInput.FocusLost:Connect(function()
		TweenService:Create(searchStroke, TweenInfo.new(0.15), { Color = Theme.Stroke, Transparency = 0.4 }):Play()
	end))

	local function MakeWinButton(txt, xOffset, hoverColor)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(0, 26, 0, 26)
		btn.Position = UDim2.new(1, xOffset, 0.5, -13)
		btn.BackgroundColor3 = Theme.Card
		btn.BorderSizePixel = 0
		btn.AutoButtonColor = false
		btn.Font = Enum.Font.GothamBold
		btn.Text = txt
		btn.TextColor3 = Theme.Subtext
		btn.TextSize = txt == "-" and 16 or 11
		btn.ZIndex = 3
		btn.Parent = Header
		Corner(btn, 7)
		TrackedStroke(btn, Theme.Stroke, 1, 0.45, false)
		RegisterSurface(btn, "Card", 0)
		FxTouch(btn)

		TrackConn(btn.MouseEnter:Connect(function()
			TweenService:Create(btn, TweenInfo.new(0.14), { BackgroundColor3 = hoverColor, TextColor3 = Theme.Text }):Play()
		end))
		TrackConn(btn.MouseLeave:Connect(function()
			TweenService:Create(btn, TweenInfo.new(0.14), { BackgroundColor3 = Theme.Card, TextColor3 = Theme.Subtext }):Play()
		end))
		return btn
	end

	local MinBtn = MakeWinButton("-", -68, Theme.Accent)
	local CloseBtn = MakeWinButton("X", -36, Theme.Red)
	ctx.MinBtn = MinBtn
	ctx.CloseBtn = CloseBtn

	local Body = Instance.new("Frame")
	Body.Name = "Body"
	Body.Size = UDim2.new(1, 0, 1, -44)
	Body.Position = UDim2.new(0, 0, 0, 44)
	Body.BackgroundTransparency = 1
	Body.ZIndex = 2
	Body.Parent = MainFrame
	ctx.Body = Body

	local sidebarW = math.clamp(math.floor(winW * 0.25), 110, 148)
	local Sidebar = Instance.new("Frame")
	Sidebar.Name = "Sidebar"
	Sidebar.Size = UDim2.new(0, sidebarW, 1, 0)
	Sidebar.BackgroundColor3 = Theme.Sidebar
	Sidebar.BorderSizePixel = 0
	Sidebar.Parent = Body
	RegisterSurface(Sidebar, "Sidebar", 0)
	ctx.Sidebar = Sidebar

	local SideDivider = Instance.new("Frame")
	SideDivider.Size = UDim2.new(0, 1, 1, 0)
	SideDivider.Position = UDim2.new(1, -1, 0, 0)
	SideDivider.BackgroundColor3 = Theme.Stroke
	SideDivider.BackgroundTransparency = 0.45
	SideDivider.BorderSizePixel = 0
	SideDivider.Parent = Sidebar
	ctx.SideDivider = SideDivider

	local NavList = Instance.new("ScrollingFrame")
	NavList.Size = UDim2.new(1, -10, 1, -54)
	NavList.Position = UDim2.new(0, 5, 0, 6)
	NavList.BackgroundTransparency = 1
	NavList.BorderSizePixel = 0
	NavList.ScrollBarThickness = 2
	NavList.CanvasSize = UDim2.new(0, 0, 0, 0)
	NavList.Parent = Sidebar

	local NavLayout = Instance.new("UIListLayout")
	NavLayout.SortOrder = Enum.SortOrder.LayoutOrder
	NavLayout.Padding = UDim.new(0, 4)
	NavLayout.Parent = NavList

	TrackConn(NavLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		NavList.CanvasSize = UDim2.new(0, 0, 0, NavLayout.AbsoluteContentSize.Y + 6)
	end))

	local ProfileCard = Instance.new("Frame")
	ProfileCard.Size = UDim2.new(1, -10, 0, 42)
	ProfileCard.Position = UDim2.new(0, 5, 1, -47)
	ProfileCard.BackgroundColor3 = Theme.Card
	ProfileCard.BorderSizePixel = 0
	ProfileCard.Parent = Sidebar
	Corner(ProfileCard, 8)
	TrackedStroke(ProfileCard, Theme.Stroke, 1, 0.4, false)
	RegisterSurface(ProfileCard, "Card", 0)

	local PlayerNameLbl = Instance.new("TextLabel")
	PlayerNameLbl.Size = UDim2.new(1, -22, 0, 14)
	PlayerNameLbl.Position = UDim2.new(0, 10, 0, 6)
	PlayerNameLbl.BackgroundTransparency = 1
	PlayerNameLbl.Font = Enum.Font.GothamBold
	PlayerNameLbl.Text = LocalPlayer.DisplayName
	PlayerNameLbl.TextColor3 = Theme.Text
	PlayerNameLbl.TextSize = 10
	PlayerNameLbl.TextXAlignment = Enum.TextXAlignment.Left
	PlayerNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	PlayerNameLbl.Parent = ProfileCard

	local KeybindLbl = Instance.new("TextLabel")
	KeybindLbl.Size = UDim2.new(1, -22, 0, 12)
	KeybindLbl.Position = UDim2.new(0, 10, 0, 21)
	KeybindLbl.BackgroundTransparency = 1
	KeybindLbl.Font = Enum.Font.Gotham
	KeybindLbl.Text = "T button"
	KeybindLbl.TextColor3 = Theme.Muted
	KeybindLbl.TextSize = 8.5
	KeybindLbl.TextXAlignment = Enum.TextXAlignment.Left
	KeybindLbl.TextTruncate = Enum.TextTruncate.AtEnd
	KeybindLbl.Parent = ProfileCard

	local WorkspaceArea = Instance.new("Frame")
	WorkspaceArea.Name = "WorkspaceArea"
	WorkspaceArea.Size = UDim2.new(1, -sidebarW, 1, 0)
	WorkspaceArea.Position = UDim2.new(0, sidebarW, 0, 0)
	WorkspaceArea.BackgroundTransparency = 1
	WorkspaceArea.Parent = Body

	local PageBanner = Instance.new("Frame")
	PageBanner.Size = UDim2.new(1, -18, 0, 38)
	PageBanner.Position = UDim2.new(0, 9, 0, 6)
	PageBanner.BackgroundColor3 = Theme.Card
	PageBanner.BackgroundTransparency = 0.35
	PageBanner.BorderSizePixel = 0
	PageBanner.Parent = WorkspaceArea
	Corner(PageBanner, 8)
	RegisterSurface(PageBanner, "Card", 0.35)

	local PageTitle = Instance.new("TextLabel")
	PageTitle.Size = UDim2.new(0.68, 0, 0, 17)
	PageTitle.Position = UDim2.new(0, 10, 0, 3)
	PageTitle.BackgroundTransparency = 1
	PageTitle.Font = Enum.Font.GothamBold
	PageTitle.Text = "Combat & Aim"
	PageTitle.TextColor3 = Theme.Text
	PageTitle.TextSize = 13
	PageTitle.TextXAlignment = Enum.TextXAlignment.Left
	PageTitle.ZIndex = 2
	PageTitle.Parent = PageBanner
	ctx.PageTitle = PageTitle

	local PageSub = Instance.new("TextLabel")
	PageSub.Size = UDim2.new(1, -20, 0, 13)
	PageSub.Position = UDim2.new(0, 10, 0, 20)
	PageSub.BackgroundTransparency = 1
	PageSub.Font = Enum.Font.Gotham
	PageSub.TextColor3 = Theme.Subtext
	PageSub.TextSize = 9
	PageSub.TextXAlignment = Enum.TextXAlignment.Left
	PageSub.TextTruncate = Enum.TextTruncate.AtEnd
	PageSub.ZIndex = 2
	PageSub.Parent = PageBanner

	local ActiveCountBadge = Instance.new("TextLabel")
	ActiveCountBadge.Size = UDim2.new(0.28, -8, 0, 16)
	ActiveCountBadge.Position = UDim2.new(0.72, 0, 0, 4)
	ActiveCountBadge.BackgroundTransparency = 1
	ActiveCountBadge.Font = Enum.Font.GothamBold
	ActiveCountBadge.Text = "0 ACTIVE"
	ActiveCountBadge.TextColor3 = Theme.AccentAlt
	ActiveCountBadge.TextSize = 9
	ActiveCountBadge.TextXAlignment = Enum.TextXAlignment.Right
	ActiveCountBadge.ZIndex = 2
	ActiveCountBadge.Parent = PageBanner

	local PagesContainer = Instance.new("Frame")
	PagesContainer.Size = UDim2.new(1, -18, 1, -50)
	PagesContainer.Position = UDim2.new(0, 9, 0, 48)
	PagesContainer.BackgroundTransparency = 1
	PagesContainer.Parent = WorkspaceArea
	ctx.PagesContainer = PagesContainer

	local function ApplySearchFilter()
		local query = string.lower(SearchInput.Text:gsub("^%s*(.-)%s*$", "%1"))
		local searching = query ~= ""
		for _, entry in ipairs(ctx.searchable) do
			if entry.Frame and entry.Frame.Parent then
				if searching then
					entry.Frame.Visible = string.find(entry.SearchText, query, 1, true) ~= nil
				else
					entry.Frame.Visible = true
				end
			end
		end
	end
	TrackConn(SearchInput:GetPropertyChangedSignal("Text"):Connect(ApplySearchFilter))

	local function SwitchPage(name)
		if not ctx.pages[name] then return end
		ctx.currentPage = name
		PageTitle.Text = name
		PageSub.Text = ctx.pageSubtitles[name] or ""
		if FX.Master and FX.Glitch then
			FxGlitchLabel(PageTitle, name)
		end

		for pName, page in pairs(ctx.pages) do
			page.Visible = (pName == name)
		end

		for bName, item in pairs(ctx.navButtons) do
			local active = (bName == name)
			TweenService:Create(item.Btn, TweenInfo.new(0.14), {
				BackgroundColor3 = active and Color3.fromRGB(34, 30, 68) or Theme.Sidebar,
				BackgroundTransparency = active and math.clamp(ctx.alpha * 0.65, 0, 0.85) or 1
			}):Play()
			TweenService:Create(item.Bar, TweenInfo.new(0.14), {
				Size = active and UDim2.new(0, 3, 0, 14) or UDim2.new(0, 0, 0, 0),
				BackgroundTransparency = active and 0 or 1
			}):Play()
			item.Label.TextColor3 = active and Theme.Text or Theme.Subtext
			item.Stroke.Transparency = active and 0.25 or 1
		end
	end
	ctx.Switch = SwitchPage

	local function AddNavTab(name)
		local Btn = Instance.new("TextButton")
		Btn.Size = UDim2.new(1, 0, 0, 29)
		Btn.BackgroundColor3 = Color3.fromRGB(34, 30, 68)
		Btn.BackgroundTransparency = 1
		Btn.BorderSizePixel = 0
		Btn.AutoButtonColor = false
		Btn.Text = ""
		Btn.Parent = NavList
		Corner(Btn, 8)
		local bStroke = TrackedStroke(Btn, Theme.Accent, 1, 1, true)
		FxRim(bStroke, 0, 60, nil, nil)
		FxTouch(Btn)

		local Bar = Instance.new("Frame")
		Bar.Size = UDim2.new(0, 0, 0, 0)
		Bar.Position = UDim2.new(0, 5, 0.5, -7)
		Bar.BackgroundColor3 = Theme.AccentAlt
		Bar.BackgroundTransparency = 1
		Bar.BorderSizePixel = 0
		Bar.ZIndex = 3
		Bar.Parent = Btn
		Corner(Bar, 2)

		local Label = Instance.new("TextLabel")
		Label.Size = UDim2.new(1, -15, 1, 0)
		Label.Position = UDim2.new(0, 13, 0, 0)
		Label.BackgroundTransparency = 1
		Label.Font = Enum.Font.GothamMedium
		Label.Text = name
		Label.TextColor3 = Theme.Subtext
		Label.TextSize = 11
		Label.TextXAlignment = Enum.TextXAlignment.Left
		Label.TextTruncate = Enum.TextTruncate.AtEnd
		Label.ZIndex = 2
		Label.Parent = Btn

		local Page = Instance.new("ScrollingFrame")
		Page.Name = name .. "_Page"
		Page.Size = UDim2.new(1, 0, 1, 0)
		Page.BackgroundTransparency = 1
		Page.BorderSizePixel = 0
		Page.CanvasSize = UDim2.new(0, 0, 0, 0)
		Page.ScrollBarThickness = 2
		Page.ScrollBarImageColor3 = Theme.Accent
		Page.Visible = false
		Page.Parent = PagesContainer

		local Layout = Instance.new("UIListLayout")
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.Padding = UDim.new(0, 6)
		Layout.Parent = Page

		local Pad = Instance.new("UIPadding")
		Pad.PaddingLeft = UDim.new(0, 2)
		Pad.PaddingRight = UDim.new(0, 5)
		Pad.PaddingBottom = UDim.new(0, 8)
		Pad.Parent = Page

		TrackConn(Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			Page.CanvasSize = UDim2.new(0, 0, 0, Layout.AbsoluteContentSize.Y + 12)
		end))

		ctx.pages[name] = Page
		ctx.navButtons[name] = { Btn = Btn, Bar = Bar, Label = Label, Stroke = bStroke }
		TrackConn(Btn.MouseButton1Click:Connect(function() SwitchPage(name) end))

		if not ctx.currentPage then SwitchPage(name) end
		return Page
	end
	ctx.AddTab = AddNavTab

	local function CreateSectionHeader(page, titleText)
		local Sec = Instance.new("TextLabel")
		Sec.Size = UDim2.new(1, 0, 0, 16)
		Sec.BackgroundTransparency = 1
		Sec.Font = Enum.Font.GothamBold
		Sec.Text = string.upper(titleText)
		Sec.TextColor3 = Theme.AccentAlt
		Sec.TextSize = 9.5
		Sec.TextXAlignment = Enum.TextXAlignment.Left
		Sec.Parent = page
		return Sec
	end
	ctx.Section = CreateSectionHeader

	local function UpdateActiveBadge()
		local count = 0
		for _, t in ipairs(ctx.toggles) do
			if t.Get() then count += 1 end
		end
		ActiveCountBadge.Text = tostring(count) .. " ACTIVE"
	end
	ctx.UpdateBadge = UpdateActiveBadge

	local function TrackToggle(t)
		table.insert(ctx.toggles, t)
		UpdateActiveBadge()
		return t
	end
	ctx.TrackToggle = TrackToggle

	local function RegisterSearchable(frame, page, title, desc)
		table.insert(ctx.searchable, { Frame = frame, Page = page, SearchText = string.lower((title or "") .. " " .. (desc or "")) })
	end
	ctx.Reg = RegisterSearchable

	local function CreateToggleRow(page, title, desc, swatchColor, callback)
		local Row = Instance.new("Frame")
		Row.Size = UDim2.new(1, 0, 0, 44)
		Row.BackgroundColor3 = Theme.Card
		Row.BorderSizePixel = 0
		Row.Parent = page
		Corner(Row, 8)
		local rowStroke = TrackedStroke(Row, Theme.Stroke, 1, 0.4, false)
		RegisterSurface(Row, "Card", 0)
		FxShimmer(Row)

		local leftX = 10
		if swatchColor then
			local Swatch = Instance.new("Frame")
			Swatch.Size = UDim2.new(0, 10, 0, 10)
			Swatch.Position = UDim2.new(0, 10, 0.5, -5)
			Swatch.BackgroundColor3 = swatchColor
			Swatch.BorderSizePixel = 0
			Swatch.ZIndex = 2
			Swatch.Parent = Row
			Corner(Swatch, 5)
			leftX = 26
		end

		local Title = Instance.new("TextLabel")
		Title.Size = UDim2.new(1, -(leftX + 58), 0, 16)
		Title.Position = UDim2.new(0, leftX, 0, desc and 6 or 14)
		Title.BackgroundTransparency = 1
		Title.Font = Enum.Font.GothamMedium
		Title.Text = title
		Title.TextColor3 = Theme.Text
		Title.TextSize = 11
		Title.TextXAlignment = Enum.TextXAlignment.Left
		Title.TextTruncate = Enum.TextTruncate.AtEnd
		Title.ZIndex = 2
		Title.Parent = Row

		if desc then
			local Sub = Instance.new("TextLabel")
			Sub.Size = UDim2.new(1, -(leftX + 58), 0, 13)
			Sub.Position = UDim2.new(0, leftX, 0, 23)
			Sub.BackgroundTransparency = 1
			Sub.Font = Enum.Font.Gotham
			Sub.Text = desc
			Sub.TextColor3 = Theme.Subtext
			Sub.TextSize = 9
			Sub.TextXAlignment = Enum.TextXAlignment.Left
			Sub.TextTruncate = Enum.TextTruncate.AtEnd
			Sub.ZIndex = 2
			Sub.Parent = Row
		end

		local Switch = Instance.new("TextButton")
		Switch.Size = UDim2.new(0, 40, 0, 22)
		Switch.Position = UDim2.new(1, -48, 0.5, -11)
		Switch.BackgroundColor3 = Theme.SwitchOff
		Switch.BorderSizePixel = 0
		Switch.AutoButtonColor = false
		Switch.Text = ""
		Switch.ZIndex = 3
		Switch.Parent = Row
		Corner(Switch, 11)
		Stroke(Switch, Theme.SwitchOff, 1, 1)
		FxRipple(Switch)

		local Dot = Instance.new("Frame")
		Dot.Size = UDim2.new(0, 16, 0, 16)
		Dot.Position = UDim2.new(0, 3, 0.5, -8)
		Dot.BackgroundColor3 = Theme.Text
		Dot.BorderSizePixel = 0
		Dot.ZIndex = 4
		Dot.Parent = Switch
		Corner(Dot, 8)

		local active = false

		local function Set(state, silent)
			active = state and true or false
			UpdateActiveBadge()
			TweenService:Create(Switch, TweenInfo.new(0.14), {
				BackgroundColor3 = active and Theme.Accent or Theme.SwitchOff
			}):Play()
			TweenService:Create(Dot, TweenInfo.new(0.14), {
				Position = active and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
			}):Play()
			TweenService:Create(rowStroke, TweenInfo.new(0.14), {
				Color = active and Theme.Accent or Theme.Stroke,
				Transparency = active and 0.25 or 0.4
			}):Play()
			if not silent and callback then pcall(callback, active) end
		end

		TrackConn(Switch.MouseButton1Click:Connect(function()
			Set(not active, false)
		end))

		RegisterSearchable(Row, page, title, desc)
		return {
			Title = title,
			Set = Set,
			Get = function() return active end,
			RefreshColor = function()
				Switch.BackgroundColor3 = active and Theme.Accent or Theme.SwitchOff
				rowStroke.Color = active and Theme.Accent or Theme.Stroke
			end
		}
	end
	ctx.Toggle = CreateToggleRow

	local function CreateSliderRow(page, title, minVal, maxVal, defaultVal, suffix, callback)
		local Row = Instance.new("Frame")
		Row.Size = UDim2.new(1, 0, 0, 50)
		Row.BackgroundColor3 = Theme.Card
		Row.BorderSizePixel = 0
		Row.Parent = page
		Corner(Row, 8)
		TrackedStroke(Row, Theme.Stroke, 1, 0.4, false)
		RegisterSurface(Row, "Card", 0)

		local Title = Instance.new("TextLabel")
		Title.Size = UDim2.new(0.7, 0, 0, 16)
		Title.Position = UDim2.new(0, 10, 0, 6)
		Title.BackgroundTransparency = 1
		Title.Font = Enum.Font.GothamMedium
		Title.Text = title
		Title.TextColor3 = Theme.Text
		Title.TextSize = 11
		Title.TextXAlignment = Enum.TextXAlignment.Left
		Title.Parent = Row

		local ValLbl = Instance.new("TextLabel")
		ValLbl.Size = UDim2.new(0.26, 0, 0, 16)
		ValLbl.Position = UDim2.new(0.72, 0, 0, 6)
		ValLbl.BackgroundTransparency = 1
		ValLbl.Font = Enum.Font.GothamBold
		ValLbl.Text = tostring(defaultVal) .. (suffix or "")
		ValLbl.TextColor3 = Theme.AccentAlt
		ValLbl.TextSize = 10
		ValLbl.TextXAlignment = Enum.TextXAlignment.Right
		ValLbl.Parent = Row

		local Bar = Instance.new("Frame")
		Bar.Size = UDim2.new(1, -20, 0, 6)
		Bar.Position = UDim2.new(0, 10, 0, 32)
		Bar.BackgroundColor3 = Theme.SwitchOff
		Bar.BorderSizePixel = 0
		Bar.Parent = Row
		Corner(Bar, 3)

		local span = math.max(1, maxVal - minVal)
		local ratio = math.clamp((defaultVal - minVal) / span, 0, 1)

		local Fill = Instance.new("Frame")
		Fill.Size = UDim2.new(ratio, 0, 1, 0)
		Fill.BackgroundColor3 = Theme.Accent
		Fill.BorderSizePixel = 0
		Fill.Parent = Bar
		Corner(Fill, 3)
		local fillGradient = AddAccentGradient(Fill, Theme.Accent, Theme.AccentAlt, 0)
		table.insert(fxGradients, { Gradient = fillGradient, Base = 0, Speed = 46 })
		table.insert(ctx.accentFills, Fill)

		local Knob = Instance.new("TextButton")
		Knob.Size = UDim2.new(0, 14, 0, 14)
		Knob.Position = UDim2.new(ratio, -7, 0.5, -7)
		Knob.BackgroundColor3 = Theme.Text
		Knob.BorderSizePixel = 0
		Knob.AutoButtonColor = false
		Knob.Text = ""
		Knob.ZIndex = 3
		Knob.Parent = Bar
		Corner(Knob, 7)
		local knobStroke = Stroke(Knob, Theme.AccentAlt, 2, 0)
		FxPulseStroke(knobStroke, 0, 0.35, 3.2)

		local current = defaultVal
		local draggingSlider = false

		local function ApplyValue(v)
			v = math.clamp(math.floor(v + 0.5), minVal, maxVal)
			current = v
			local cr = (v - minVal) / span
			Fill.Size = UDim2.new(cr, 0, 1, 0)
			Knob.Position = UDim2.new(cr, -7, 0.5, -7)
			ValLbl.Text = tostring(v) .. (suffix or "")
			if callback then pcall(callback, current) end
		end

		local function SetFromX(x)
			local w = Bar.AbsoluteSize.X
			if w <= 0 then return end
			local r = math.clamp((x - Bar.AbsolutePosition.X) / w, 0, 1)
			ApplyValue(minVal + (maxVal - minVal) * r)
		end

		local function StartDrag(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				draggingSlider = true
				SetFromX(input.Position.X)
			end
		end

		TrackConn(Bar.InputBegan:Connect(StartDrag))
		TrackConn(Knob.InputBegan:Connect(StartDrag))

		TrackConn(UserInputService.InputChanged:Connect(function(input)
			if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				SetFromX(input.Position.X)
			end
		end))

		TrackConn(UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				draggingSlider = false
			end
		end))

		RegisterSearchable(Row, page, title, tostring(minVal) .. " " .. tostring(maxVal))
		local ctrl = { Title = title, Get = function() return current end, Set = ApplyValue }
		table.insert(ctx.sliders, ctrl)
		return ctrl
	end
	ctx.Slider = CreateSliderRow

	local function CreateCycleRow(page, title, desc, options, defaultIndex, callback)
		local Row = Instance.new("Frame")
		Row.Size = UDim2.new(1, 0, 0, 44)
		Row.BackgroundColor3 = Theme.Card
		Row.BorderSizePixel = 0
		Row.Parent = page
		Corner(Row, 8)
		TrackedStroke(Row, Theme.Stroke, 1, 0.4, false)
		RegisterSurface(Row, "Card", 0)
		FxShimmer(Row)

		local Title = Instance.new("TextLabel")
		Title.Size = UDim2.new(1, -118, 0, 16)
		Title.Position = UDim2.new(0, 10, 0, desc and 6 or 14)
		Title.BackgroundTransparency = 1
		Title.Font = Enum.Font.GothamMedium
		Title.Text = title
		Title.TextColor3 = Theme.Text
		Title.TextSize = 11
		Title.TextXAlignment = Enum.TextXAlignment.Left
		Title.TextTruncate = Enum.TextTruncate.AtEnd
		Title.ZIndex = 2
		Title.Parent = Row

		if desc then
			local Sub = Instance.new("TextLabel")
			Sub.Size = UDim2.new(1, -118, 0, 13)
			Sub.Position = UDim2.new(0, 10, 0, 23)
			Sub.BackgroundTransparency = 1
			Sub.Font = Enum.Font.Gotham
			Sub.Text = desc
			Sub.TextColor3 = Theme.Subtext
			Sub.TextSize = 9
			Sub.TextXAlignment = Enum.TextXAlignment.Left
			Sub.TextTruncate = Enum.TextTruncate.AtEnd
			Sub.ZIndex = 2
			Sub.Parent = Row
		end

		local idx = math.clamp(defaultIndex or 1, 1, #options)

		local CycleBtn = Instance.new("TextButton")
		CycleBtn.Size = UDim2.new(0, 100, 0, 25)
		CycleBtn.Position = UDim2.new(1, -108, 0.5, -12.5)
		CycleBtn.BackgroundColor3 = Color3.fromRGB(32, 30, 62)
		CycleBtn.BorderSizePixel = 0
		CycleBtn.AutoButtonColor = false
		CycleBtn.Font = Enum.Font.GothamBold
		CycleBtn.Text = options[idx]
		CycleBtn.TextColor3 = Theme.AccentAlt
		CycleBtn.TextSize = 10
		CycleBtn.TextTruncate = Enum.TextTruncate.AtEnd
		CycleBtn.ZIndex = 3
		CycleBtn.Parent = Row
		Corner(CycleBtn, 7)
		local cycleStroke = TrackedStroke(CycleBtn, Theme.Accent, 1, 0.35, true)
		FxRim(cycleStroke, 0, 70, 0.35, 0.12)
		FxTouch(CycleBtn)

		local function SetOption(val)
			for i, opt in ipairs(options) do
				if opt == val then
					idx = i
					CycleBtn.Text = opt
					if callback then pcall(callback, opt, i) end
					return
				end
			end
		end

		TrackConn(CycleBtn.MouseButton1Click:Connect(function()
			idx = (idx % #options) + 1
			CycleBtn.Text = options[idx]
			if callback then pcall(callback, options[idx], idx) end
		end))

		RegisterSearchable(Row, page, title, desc)
		local ctrl = { Title = title, SetOption = SetOption, Get = function() return options[idx] end }
		table.insert(ctx.cycles, ctrl)
		return ctrl
	end
	ctx.Cycle = CreateCycleRow

	local function CreateActionRow(page, title, desc, btnText, accentColor, callback)
		local Row = Instance.new("Frame")
		Row.Size = UDim2.new(1, 0, 0, 44)
		Row.BackgroundColor3 = Theme.Card
		Row.BorderSizePixel = 0
		Row.Parent = page
		Corner(Row, 8)
		TrackedStroke(Row, Theme.Stroke, 1, 0.4, false)
		RegisterSurface(Row, "Card", 0)
		FxShimmer(Row)

		local Title = Instance.new("TextLabel")
		Title.Size = UDim2.new(1, -104, 0, 16)
		Title.Position = UDim2.new(0, 10, 0, desc and 6 or 14)
		Title.BackgroundTransparency = 1
		Title.Font = Enum.Font.GothamMedium
		Title.Text = title
		Title.TextColor3 = Theme.Text
		Title.TextSize = 11
		Title.TextXAlignment = Enum.TextXAlignment.Left
		Title.TextTruncate = Enum.TextTruncate.AtEnd
		Title.ZIndex = 2
		Title.Parent = Row

		local ActionBtn = Instance.new("TextButton")
		ActionBtn.Size = UDim2.new(0, 86, 0, 25)
		ActionBtn.Position = UDim2.new(1, -94, 0.5, -12.5)
		ActionBtn.BackgroundColor3 = accentColor or Theme.Accent
		ActionBtn.BackgroundTransparency = 0.15
		ActionBtn.BorderSizePixel = 0
		ActionBtn.AutoButtonColor = false
		ActionBtn.Font = Enum.Font.GothamBold
		ActionBtn.Text = btnText
		ActionBtn.TextColor3 = Theme.Text
		ActionBtn.TextSize = 10
		ActionBtn.TextTruncate = Enum.TextTruncate.AtEnd
		ActionBtn.ZIndex = 3
		ActionBtn.Parent = Row
		Corner(ActionBtn, 7)
		FxTouch(ActionBtn)

		TrackConn(ActionBtn.MouseButton1Click:Connect(function()
			if callback then pcall(callback) end
		end))

		RegisterSearchable(Row, page, title, desc)
		local ctrl = { Title = title, Button = ActionBtn }
		return ctrl
	end
	ctx.Action = CreateActionRow

	return ctx
end

-- ==================== HUD OVERLAYS ====================

local function BuildHud(ctx)
	local gui = ctx.ScreenGui
	local hud = { touchHeld = false }

	local FovRing = Instance.new("Frame")
	FovRing.Name = "AimFovRing"
	FovRing.AnchorPoint = Vector2.new(0.5, 0.5)
	FovRing.Size = UDim2.new(0, 280, 0, 280)
	FovRing.Position = UDim2.new(0.5, 0, 0.5, 0)
	FovRing.BackgroundTransparency = 1
	FovRing.BorderSizePixel = 0
	FovRing.Visible = false
	FovRing.ZIndex = 20
	FovRing.Parent = gui
	local FovRingCorner = Corner(FovRing, 999)
	local FovRingStroke = Stroke(FovRing, Theme.AccentAlt, 1.8, 0.15)
	FxRim(FovRingStroke, 0, 80, 0.15, 0.08)
	hud.FovRing = FovRing
	hud.FovRingCorner = FovRingCorner
	hud.FovRingStroke = FovRingStroke

	local TargetHud = Instance.new("Frame")
	TargetHud.Name = "TargetHud"
	TargetHud.AnchorPoint = Vector2.new(0.5, 0)
	TargetHud.Size = UDim2.new(0, 220, 0, 26)
	TargetHud.Position = UDim2.new(0.5, 0, 0, 10)
	TargetHud.BackgroundColor3 = Theme.Sidebar
	TargetHud.BorderSizePixel = 0
	TargetHud.Visible = false
	TargetHud.ZIndex = 30
	TargetHud.Parent = gui
	Corner(TargetHud, 9)
	local targetStroke = Stroke(TargetHud, Theme.Green, 1.3, 0.15)
	FxRim(targetStroke, 45, 55, 0.15, 0.08)
	ctx.RegisterSurface(TargetHud, "Sidebar", 0)
	hud.TargetHud = TargetHud

	local TargetHudText = Instance.new("TextLabel")
	TargetHudText.Size = UDim2.new(1, -12, 1, 0)
	TargetHudText.Position = UDim2.new(0, 6, 0, 0)
	TargetHudText.BackgroundTransparency = 1
	TargetHudText.Font = Enum.Font.GothamBold
	TargetHudText.Text = "LOCKED: None"
	TargetHudText.TextColor3 = Theme.Text
	TargetHudText.TextSize = 10
	TargetHudText.Parent = TargetHud
	hud.TargetHudText = TargetHudText

	local FloatingMenuBtn = Instance.new("TextButton")
	FloatingMenuBtn.Name = "FloatingMenuBtn"
	FloatingMenuBtn.Size = UDim2.new(0, 44, 0, 44)
	FloatingMenuBtn.Position = UDim2.new(0, 14, 0.5, -54)
	FloatingMenuBtn.BackgroundColor3 = Theme.Sidebar
	FloatingMenuBtn.BorderSizePixel = 0
	FloatingMenuBtn.AutoButtonColor = false
	FloatingMenuBtn.Font = Enum.Font.GothamBlack
	FloatingMenuBtn.Text = "T"
	FloatingMenuBtn.TextColor3 = Theme.Text
	FloatingMenuBtn.TextSize = 16
	FloatingMenuBtn.ZIndex = 60
	FloatingMenuBtn.Parent = gui
	Corner(FloatingMenuBtn, 13)
	local floatStroke = ctx.TrackedStroke(FloatingMenuBtn, Theme.Accent, 1.6, 0.1, true)
	FxRim(floatStroke, 0, 90, 0.1, 0.08)
	FxTouch(FloatingMenuBtn)
	ctx.RegisterSurface(FloatingMenuBtn, "Sidebar", 0)
	hud.FloatBtn = FloatingMenuBtn

	local TouchAimBtn = Instance.new("TextButton")
	TouchAimBtn.Name = "TouchAimBtn"
	TouchAimBtn.Size = UDim2.new(0, 52, 0, 52)
	TouchAimBtn.Position = UDim2.new(1, -76, 0.55, 0)
	TouchAimBtn.BackgroundColor3 = Theme.Sidebar
	TouchAimBtn.BackgroundTransparency = 0.15
	TouchAimBtn.BorderSizePixel = 0
	TouchAimBtn.AutoButtonColor = false
	TouchAimBtn.Font = Enum.Font.GothamBold
	TouchAimBtn.Text = "AIM"
	TouchAimBtn.TextColor3 = Theme.AccentAlt
	TouchAimBtn.TextSize = 11
	TouchAimBtn.Visible = UserInputService.TouchEnabled
	TouchAimBtn.ZIndex = 60
	TouchAimBtn.Parent = gui
	Corner(TouchAimBtn, 16)
	local TouchAimStroke = Stroke(TouchAimBtn, Theme.AccentAlt, 1.6, 0.15)
	FxRim(TouchAimStroke, 0, 70, 0.15, 0.1)
	FxTouch(TouchAimBtn)
	ctx.RegisterSurface(TouchAimBtn, "Sidebar", 0.15)
	hud.AimBtn = TouchAimBtn
	hud.AimStroke = TouchAimStroke

	ctx.Track(TouchAimBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			hud.touchHeld = true
			TouchAimBtn.BackgroundColor3 = Theme.Accent
			TouchAimBtn.TextColor3 = Theme.Text
		end
	end))
	ctx.Track(TouchAimBtn.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			hud.touchHeld = false
			TouchAimBtn.BackgroundColor3 = Theme.Sidebar
			TouchAimBtn.TextColor3 = Theme.AccentAlt
		end
	end))

	return hud
end

-- ==================== ESP CORE ====================

local function BuildVisualsCore(ctx, hud)
	local CV = {}
	local canvas = ctx.Esp2DCanvas

	CV.Config = {
		AimEnabled = false, AimMode = "Always On", AimPart = "Head", AimSmoothness = 0.25,
		FovRadius = 140, ShowFov = true, ShowTargetHud = true, WallCheck = false,
		TeamCheck = true, WhitelistEnabled = true, MaxAimDistance = 2000, FovShape = "Circle",

		EspEnabled = false, EspBox = true, EspCornerBox = true, EspBoxFill = false,
		EspTracers = false, EspSkeleton = true, EspHeadDot = true, EspThreatTag = true,
		EspOffscreen = true, EspChams = true, EspTags = true, EspHpBar = true,
		EspTeamCheck = false, MaxEspDistance = 3000, EspGlow = true,

		EspColorMode = "Accent", EspStaticColor = Color3.fromRGB(255, 255, 255),
		EspBoxThickness = 2, EspFillAlpha = 15, EspCornerScale = 26, EspCornerThickness = 2,
		EspSkelThickness = 1.8, EspSkelMode = "Full", EspDotSize = 5, EspJointDots = false,
		EspTracerOrigin = "Bottom", EspTracerThickness = 1.6,
		EspTagMode = "Name + Dist", EspTagScale = 100, EspUnits = "Studs",
		EspBarMode = "Bar", EspBarSide = "Left"
	}

	local cfg = CV.Config
	CV.WhiteList = {}
	local espStore = {}

	local function NewUiBox(filled, parent)
		local f = Instance.new("Frame")
		f.BackgroundColor3 = Theme.AccentAlt
		f.BackgroundTransparency = filled and 0.85 or 1
		f.BorderSizePixel = 0
		f.Visible = false
		f.Parent = parent or canvas
		local st = nil
		if not filled then
			st = Instance.new("UIStroke")
			st.Color = Theme.AccentAlt
			st.Thickness = 1.6
			st.Transparency = 0.1
			st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			st.Parent = f
		end
		return { Frame = f, Stroke = st }
	end

	local function UpdateUiBox(box, topLeft, sizeVec, col, fillTrans, outlineTrans)
		if not box or not box.Frame then return end
		if sizeVec.X < 2 or sizeVec.Y < 2 then
			box.Frame.Visible = false
			return
		end
		box.Frame.Visible = true
		box.Frame.Position = UDim2.new(0, math.floor(topLeft.X), 0, math.floor(topLeft.Y))
		box.Frame.Size = UDim2.new(0, math.floor(sizeVec.X), 0, math.floor(sizeVec.Y))
		box.Frame.BackgroundColor3 = col
		box.Frame.BackgroundTransparency = fillTrans or 1
		if box.Stroke then
			box.Stroke.Color = col
			box.Stroke.Transparency = outlineTrans or 0.1
		end
	end

	local function NewUiSegment(parent)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.BorderSizePixel = 0
		f.Visible = false
		f.Parent = parent or canvas
		return f
	end

	local function UpdateUiSegment(seg, p1, p2, col, thickness, transparency)
		if not seg then return end
		local dx = p2.X - p1.X
		local dy = p2.Y - p1.Y
		local dist = math.sqrt(dx * dx + dy * dy)
		if dist < 1.5 then
			seg.Visible = false
			return
		end
		seg.Visible = true
		seg.Size = UDim2.new(0, dist, 0, math.max(1.5, thickness or 1.6))
		seg.Position = UDim2.new(0, (p1.X + p2.X) * 0.5, 0, (p1.Y + p2.Y) * 0.5)
		seg.Rotation = math.deg(math.atan2(dy, dx))
		seg.BackgroundColor3 = col
		seg.BackgroundTransparency = transparency or 0.1
	end

	local function NewUiDot(parent)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.BorderSizePixel = 0
		f.Visible = false
		f.Parent = parent or canvas
		Corner(f, 999)
		return f
	end

	local function UpdateUiDot(dot, center2, radiusPx, col, transparency)
		if not dot then return end
		local d = math.clamp(math.floor((radiusPx or 5) * 2), 6, 22)
		dot.Visible = true
		dot.Position = UDim2.new(0, math.floor(center2.X), 0, math.floor(center2.Y))
		dot.Size = UDim2.new(0, d, 0, d)
		dot.BackgroundColor3 = col
		dot.BackgroundTransparency = transparency or 0.1
	end

	local function DestroyUiBox(box)
		if box and box.Frame and box.Frame.Parent then box.Frame:Destroy() end
	end

	local function DestroyUiFrame(fr)
		if fr and fr.Parent then fr:Destroy() end
	end

	local function NormalizeName(str)
		return string.lower((tostring(str or "")):gsub("^%s*(.-)%s*$", "%1"))
	end

	local function IsWhitelisted(player)
		if not cfg.WhitelistEnabled or not player then return false end
		local n1 = NormalizeName(player.Name)
		local n2 = NormalizeName(player.DisplayName)
		return (n1 ~= "" and CV.WhiteList[n1]) or (n2 ~= "" and CV.WhiteList[n2]) or false
	end

	local function SyncFovVisual(color3)
		local radius = tonumber(cfg.FovRadius) or 140
		local diameter = math.max(20, radius * 2)
		hud.FovRing.Size = UDim2.new(0, diameter, 0, diameter)
		hud.FovRing.Visible = (cfg.AimEnabled and cfg.ShowFov) == true
		if cfg.FovShape == "Square" then
			hud.FovRingCorner.CornerRadius = UDim.new(0, 6)
		else
			hud.FovRingCorner.CornerRadius = UDim.new(0, 999)
		end
		if color3 then hud.FovRingStroke.Color = color3 end
	end
	CV.SyncFovVisual = SyncFovVisual

	local function GetCharacterHealth(character)
		if not character then return 100, 100, true end
		local hum = character:FindFirstChildOfClass("Humanoid")
		if hum then
			local hp = tonumber(hum.Health)
			local maxHp = tonumber(hum.MaxHealth)
			if hp and maxHp and maxHp > 0 then
				return math.clamp(hp, 0, maxHp), maxHp, hp > 0
			elseif hp then
				return math.max(0, hp), math.max(100, hp), hp > 0
			end
		end
		local attrHp = character:GetAttribute("Health") or character:GetAttribute("HP")
		local attrMax = character:GetAttribute("MaxHealth") or character:GetAttribute("MaxHP") or 100
		if type(attrHp) == "number" then
			local m = (type(attrMax) == "number" and attrMax > 0) and attrMax or 100
			return math.clamp(attrHp, 0, m), m, attrHp > 0
		end
		return 100, 100, true
	end
	CV.Health = GetCharacterHealth

	local function IsTeammate(player)
		if not player or player == LocalPlayer then return false end
		local ok, result = pcall(function()
			local myTeam = LocalPlayer.Team
			local theirTeam = player.Team
			if myTeam and theirTeam then return myTeam == theirTeam end
			if LocalPlayer.TeamColor and player.TeamColor then return LocalPlayer.TeamColor == player.TeamColor end
			return false
		end)
		return ok and result or false
	end
	CV.Teammate = IsTeammate

	local function CastClearRay(origin, goalPos, targetCharacter, params)
		local delta = goalPos - origin
		if delta.Magnitude < 0.05 then return true end
		local ok, hit = pcall(function() return Workspace:Raycast(origin, delta, params) end)
		if not ok or not hit then return true end
		if targetCharacter and hit.Instance and hit.Instance:IsDescendantOf(targetCharacter) then return true end
		return false
	end

	local function HasLineOfSight(targetPart, targetCharacter)
		if not targetPart or not targetPart:IsA("BasePart") then return false end
		local cam = GetCamera()
		if not cam then return false end

		local origin = cam.CFrame.Position
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.IgnoreWater = true
		local ignoreList = { cam }
		if LocalPlayer and LocalPlayer.Character then
			table.insert(ignoreList, LocalPlayer.Character)
		end
		params.FilterDescendantsInstances = ignoreList

		local centerPos = targetPart.Position
		if CastClearRay(origin, centerPos, targetCharacter, params) then return true end

		local probes = {
			centerPos + Vector3.new(0, 0.45, 0),
			centerPos + Vector3.new(0, -0.45, 0),
			centerPos + cam.CFrame.RightVector * 0.45,
			centerPos - cam.CFrame.RightVector * 0.45
		}
		local clearCount = 0
		for _, p in ipairs(probes) do
			if CastClearRay(origin, p, targetCharacter, params) then clearCount += 1 end
		end
		return clearCount >= 2
	end
	CV.LOS = HasLineOfSight

	local function PickTargetPart(character, screenCenter)
		if not character then return nil end
		local cam = GetCamera()

		if cfg.AimPart == "Closest" and cam then
			local bestPart, bestDist = nil, math.huge
			for _, name in ipairs({ "Head", "UpperTorso", "Torso", "HumanoidRootPart" }) do
				local part = character:FindFirstChild(name)
				if part and part:IsA("BasePart") then
					local sp, onScreen = cam:WorldToViewportPoint(part.Position)
					if onScreen and sp.Z > 0 then
						local d = (Vector2.new(sp.X, sp.Y) - screenCenter).Magnitude
						if d < bestDist then
							bestDist = d
							bestPart = part
						end
					end
				end
			end
			if bestPart then return bestPart end
		end

		local chosen = character:FindFirstChild(cfg.AimPart)
		if chosen and chosen:IsA("BasePart") then return chosen end

		for _, fallbackName in ipairs({ "Head", "HumanoidRootPart", "UpperTorso", "Torso" }) do
			local p = character:FindFirstChild(fallbackName)
			if p and p:IsA("BasePart") then return p end
		end
		return character:FindFirstChildWhichIsA("BasePart")
	end

	function CV.GetClosestTarget()
		local cam = GetCamera()
		if not cam then return nil, nil end
		local curVp = cam.ViewportSize
		if curVp.X <= 0 or curVp.Y <= 0 then return nil, nil end

		local center = Vector2.new(curVp.X * 0.5, curVp.Y * 0.5)
		local myChar = LocalPlayer and LocalPlayer.Character
		local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChildWhichIsA("BasePart"))

		local bestPart, bestPlayer = nil, nil
		local bestFov = tonumber(cfg.FovRadius) or 140
		local maxDist = tonumber(cfg.MaxAimDistance) or 2000
		local square = cfg.FovShape == "Square"

		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local char = plr.Character
				local skipTeam = cfg.TeamCheck and IsTeammate(plr)
				local skipWhitelist = IsWhitelisted(plr)

				if (not skipTeam) and (not skipWhitelist) then
					local _, _, alive = GetCharacterHealth(char)
					local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart")
					local dist3D = (myRoot and root) and (root.Position - myRoot.Position).Magnitude or 0

					if alive and dist3D <= maxDist then
						local part = PickTargetPart(char, center)
						if part and part:IsA("BasePart") then
							local sp, vis = cam:WorldToViewportPoint(part.Position)
							if vis and sp.Z > 0 then
								local sp2 = Vector2.new(sp.X, sp.Y)
								local score = (sp2 - center).Magnitude
								local inFov = score <= bestFov
								if square then
									inFov = math.abs(sp2.X - center.X) <= bestFov and math.abs(sp2.Y - center.Y) <= bestFov
								end
								if inFov then
									if (not cfg.WallCheck) or HasLineOfSight(part, char) then
										bestFov = score
										bestPart = part
										bestPlayer = plr
									end
								end
							end
						end
					end
				end
			end
		end
		return bestPart, bestPlayer
	end

	local skeletonPairs = {
		{ "Head", "UpperTorso" }, { "Head", "Torso" },
		{ "UpperTorso", "HumanoidRootPart" }, { "Torso", "HumanoidRootPart" },
		{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" },
		{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" },
		{ "HumanoidRootPart", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" },
		{ "HumanoidRootPart", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" },
		{ "Torso", "Left Arm" }, { "Torso", "Right Arm" },
		{ "Torso", "Left Leg" }, { "Torso", "Right Leg" }
	}

	local skeletonJoints = { "Head", "UpperTorso", "Torso", "HumanoidRootPart", "LeftLowerLeg", "RightLowerLeg" }

	local function GetSkeletonPairs()
		local mode = cfg.EspSkelMode
		if mode == "Full" then return skeletonPairs end
		local list = {}
		for _, pair in ipairs(skeletonPairs) do
			local a = pair[1]
			local b = pair[2]
			local isArm = string.find(a, "Arm") ~= nil or string.find(b, "Arm") ~= nil
			local isLeg = string.find(a, "Leg") ~= nil or string.find(b, "Leg") ~= nil
			local keep = false
			if mode == "Upper Body" then
				keep = (not isLeg)
			elseif mode == "Limbs Only" then
				keep = isArm or isLeg
			elseif mode == "Arms Only" then
				keep = isArm and (not isLeg)
			end
			if keep then table.insert(list, pair) end
		end
		return list
	end

	local function FormatDist(studs)
		local n = math.max(0, tonumber(studs) or 0)
		if cfg.EspUnits == "Meters" then
			return tostring(math.floor(n * 0.28)) .. "m"
		end
		return tostring(math.floor(n)) .. " studs"
	end

	local function ResolveEspColor(plr, hpRatio, visible, slot)
		local mode = cfg.EspColorMode
		if mode == "Health" then
			local r = math.clamp(hpRatio or 1, 0, 1)
			return Color3.fromRGB(math.floor(255 * (1 - r)), math.floor(225 * r), 80)
		elseif mode == "Team" then
			local ok, teamCol = pcall(function()
				if plr and plr.TeamColor and plr.TeamColor ~= Enum.TeamColor.White then
					return plr.TeamColor.Color
				end
				if plr and plr.Team then
					return plr.Team.TeamColor.Color
				end
				return nil
			end)
			if ok and teamCol then return teamCol end
			return Theme.AccentAlt
		elseif mode == "Rainbow" then
			return Color3.fromHSV((fxClock * 0.06 + (slot or 0) * 0.09) % 1, 0.7, 1)
		elseif mode == "White" then
			return Color3.fromRGB(255, 255, 255)
		elseif mode == "Red" then
			return Color3.fromRGB(255, 86, 86)
		elseif mode == "Static" then
			return cfg.EspStaticColor
		end
		if not visible then return Theme.Accent end
		return Theme.AccentAlt
	end

	local function ClearPlayerESP(plr)
		local entry = espStore[plr]
		if not entry then return end
		pcall(function()
			if entry.Highlight and entry.Highlight.Parent then entry.Highlight:Destroy() end
			if entry.Billboard and entry.Billboard.Parent then entry.Billboard:Destroy() end
			DestroyUiFrame(entry.OffscreenTag)
			DestroyUiBox(entry.BoxFrame)
			DestroyUiBox(entry.FillFrame)
			DestroyUiBox(entry.GlowFrame)
			DestroyUiFrame(entry.TracerSeg)
			DestroyUiFrame(entry.HeadDot)
			DestroyUiFrame(entry.SideBarBg)
			if entry.CornerSegs then
				for _, seg in ipairs(entry.CornerSegs) do DestroyUiFrame(seg) end
			end
			if entry.BoneSegs then
				for _, seg in ipairs(entry.BoneSegs) do DestroyUiFrame(seg) end
			end
			if entry.JointDots then
				for _, dot in ipairs(entry.JointDots) do DestroyUiFrame(dot) end
			end
		end)
		espStore[plr] = nil
	end

	local function EnsurePlayerESP(plr)
		if espStore[plr] then return espStore[plr] end

		local hl = Instance.new("Highlight")
		hl.Name = "TOK3RChams_" .. plr.Name
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillTransparency = 0.55
		hl.OutlineTransparency = 0.1

		local bb = Instance.new("BillboardGui")
		bb.Name = "TOK3RTag_" .. plr.Name
		bb.Size = UDim2.new(0, 130, 0, 36)
		bb.StudsOffset = Vector3.new(0, 2.6, 0)
		bb.AlwaysOnTop = true
		bb.Parent = ctx.EspGui

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 0, 13)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 9.5
		lbl.TextStrokeTransparency = 0.25
		lbl.TextColor3 = Theme.Text
		lbl.Parent = bb

		local threatLbl = Instance.new("TextLabel")
		threatLbl.Size = UDim2.new(1, 0, 0, 11)
		threatLbl.Position = UDim2.new(0, 0, 0, 12)
		threatLbl.BackgroundTransparency = 1
		threatLbl.Font = Enum.Font.GothamBold
		threatLbl.TextSize = 8.5
		threatLbl.TextStrokeTransparency = 0.3
		threatLbl.TextColor3 = Theme.AccentAlt
		threatLbl.Parent = bb

		local hpBarBg = Instance.new("Frame")
		hpBarBg.AnchorPoint = Vector2.new(0.5, 0)
		hpBarBg.Size = UDim2.new(0, 44, 0, 3)
		hpBarBg.Position = UDim2.new(0.5, 0, 0, 24)
		hpBarBg.BackgroundColor3 = Color3.fromRGB(15, 18, 26)
		hpBarBg.BorderSizePixel = 0
		hpBarBg.Parent = bb
		Corner(hpBarBg, 2)

		local hpBarFill = Instance.new("Frame")
		hpBarFill.Size = UDim2.new(1, 0, 1, 0)
		hpBarFill.BackgroundColor3 = Theme.Green
		hpBarFill.BorderSizePixel = 0
		hpBarFill.Parent = hpBarBg
		Corner(hpBarFill, 2)

		local offscreenTag = Instance.new("TextLabel")
		offscreenTag.AnchorPoint = Vector2.new(0.5, 0.5)
		offscreenTag.Size = UDim2.new(0, 112, 0, 18)
		offscreenTag.BackgroundColor3 = Theme.Sidebar
		offscreenTag.BackgroundTransparency = 0.2
		offscreenTag.BorderSizePixel = 0
		offscreenTag.Font = Enum.Font.GothamBold
		offscreenTag.TextSize = 9.5
		offscreenTag.TextColor3 = Theme.Text
		offscreenTag.Visible = false
		offscreenTag.Parent = canvas
		Corner(offscreenTag, 6)
		Stroke(offscreenTag, Theme.AccentAlt, 1, 0.25)

		local glowFrame = NewUiBox(false)
		local boxFrame = NewUiBox(false)
		local fillFrame = NewUiBox(true)
		local tracerSeg = NewUiSegment()
		local headDot = NewUiDot()

		local sideBarBg = Instance.new("Frame")
		sideBarBg.BackgroundColor3 = Theme.Card
		sideBarBg.BorderSizePixel = 0
		sideBarBg.ClipsDescendants = true
		sideBarBg.Visible = false
		sideBarBg.Parent = canvas
		Corner(sideBarBg, 2)

		local sideBarFill = Instance.new("Frame")
		sideBarFill.AnchorPoint = Vector2.new(0, 1)
		sideBarFill.Position = UDim2.new(0, 0, 1, 0)
		sideBarFill.Size = UDim2.new(1, 0, 1, 0)
		sideBarFill.BackgroundColor3 = Theme.Green
		sideBarFill.BorderSizePixel = 0
		sideBarFill.Parent = sideBarBg

		local cornerSegs = {}
		for _ = 1, 8 do table.insert(cornerSegs, NewUiSegment()) end
		local boneSegs = {}
		for _ = 1, #skeletonPairs do table.insert(boneSegs, NewUiSegment()) end
		local jointDots = {}
		for _ = 1, #skeletonJoints do table.insert(jointDots, NewUiDot()) end

		local entry = {
			Highlight = hl, Billboard = bb, Label = lbl, ThreatLabel = threatLbl,
			HpBarBg = hpBarBg, HpBarFill = hpBarFill, OffscreenTag = offscreenTag,
			BoxFrame = boxFrame, FillFrame = fillFrame, GlowFrame = glowFrame,
			TracerSeg = tracerSeg, HeadDot = headDot, SideBarBg = sideBarBg,
			SideBarFill = sideBarFill, CornerSegs = cornerSegs, BoneSegs = boneSegs,
			JointDots = jointDots
		}
		espStore[plr] = entry
		return entry
	end

	local function HideEntry2D(entry)
		entry.OffscreenTag.Visible = false
		entry.SideBarBg.Visible = false
		if entry.BoxFrame and entry.BoxFrame.Frame then entry.BoxFrame.Frame.Visible = false end
		if entry.FillFrame and entry.FillFrame.Frame then entry.FillFrame.Frame.Visible = false end
		if entry.GlowFrame and entry.GlowFrame.Frame then entry.GlowFrame.Frame.Visible = false end
		if entry.TracerSeg then entry.TracerSeg.Visible = false end
		if entry.HeadDot then entry.HeadDot.Visible = false end
		if entry.CornerSegs then
			for _, seg in ipairs(entry.CornerSegs) do seg.Visible = false end
		end
		if entry.BoneSegs then
			for _, seg in ipairs(entry.BoneSegs) do seg.Visible = false end
		end
		if entry.JointDots then
			for _, dot in ipairs(entry.JointDots) do dot.Visible = false end
		end
	end

	function CV.StepESP()
		local cam = GetCamera()
		if not cam then return end
		local curVp = cam.ViewportSize
		if curVp.X <= 0 or curVp.Y <= 0 then return end

		local myChar = LocalPlayer and LocalPlayer.Character
		local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChildWhichIsA("BasePart"))
		local maxEspDist = tonumber(cfg.MaxEspDistance) or 3000
		local allPlayers = Players:GetPlayers()

		for slotIndex, plr in ipairs(allPlayers) do
			if plr ~= LocalPlayer then
				local char = plr.Character
				local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart"))
				local head = char and char:FindFirstChild("Head")
				local hp, maxHp, alive = GetCharacterHealth(char)

				local teamSkip = cfg.EspTeamCheck and IsTeammate(plr)
				local dist = (myRoot and root) and (root.Position - myRoot.Position).Magnitude or 0
				local show = cfg.EspEnabled and (not teamSkip) and (char ~= nil) and (root ~= nil) and alive and (dist <= maxEspDist)

				if show then
					local entry = EnsurePlayerESP(plr)
					local anchor = (head and head:IsA("BasePart")) and head or root
					local visible = HasLineOfSight(anchor, char)
					local hpRatio = math.clamp(hp / math.max(maxHp, 1), 0, 1)
					local col = ResolveEspColor(plr, hpRatio, visible, slotIndex)
					if hpRatio <= 0.25 and cfg.EspColorMode == "Accent" then
						col = Theme.Red
					end
					local hpColor = Color3.fromRGB(math.floor(255 * (1 - hpRatio)), math.floor(220 * hpRatio), 70)

					if cfg.EspChams then
						pcall(function()
							entry.Highlight.Adornee = char
							entry.Highlight.Parent = char
							entry.Highlight.FillColor = col
							entry.Highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
							entry.Highlight.Enabled = true
						end)
					else
						entry.Highlight.Enabled = false
					end

					local tagOn = cfg.EspTags and cfg.EspTagMode ~= "Off"
					local barOn = cfg.EspHpBar and cfg.EspBarMode ~= "Off"
					local showAnyTag = tagOn or barOn or cfg.EspThreatTag

					if showAnyTag and anchor then
						local distScale = math.clamp(1 - (math.max(dist - 40, 0) / 1400), 0.42, 1)
						local textScale = distScale * (cfg.EspTagScale / 100)
						entry.Billboard.Adornee = anchor
						entry.Billboard.StudsOffset = Vector3.new(0, 2.3 + (distScale * 0.5), 0)
						entry.Billboard.Enabled = true

						entry.Label.Visible = tagOn
						if tagOn then
							local distStr = FormatDist(dist)
							local tagText = plr.DisplayName
							if cfg.EspTagMode == "Name + Dist" then
								tagText = plr.DisplayName .. " [" .. distStr .. "]"
							elseif cfg.EspTagMode == "Name + HP" then
								tagText = plr.DisplayName .. "  " .. tostring(math.floor(hp)) .. " HP"
							elseif cfg.EspTagMode == "Dist Only" then
								tagText = distStr
							end
							if cfg.EspBarMode == "Text" then
								tagText = tagText .. "  " .. tostring(math.floor(hp)) .. " HP"
							end
							entry.Label.Text = tagText
							entry.Label.TextSize = math.max(7, math.floor(9.5 * textScale))
							entry.Label.TextColor3 = col
						end

						entry.ThreatLabel.Visible = cfg.EspThreatTag
						if cfg.EspThreatTag then
							local statusTag = (hpRatio <= 0.25) and "LOW HP" or (visible and "CLEAR LOS" or "COVER")
							entry.ThreatLabel.Text = statusTag
							entry.ThreatLabel.TextSize = math.max(7, math.floor(8.5 * distScale))
							entry.ThreatLabel.TextColor3 = (hpRatio <= 0.25) and Theme.Red or (visible and Theme.Green or Theme.Subtext)
						end

						local aboveBar = barOn and cfg.EspBarMode == "Bar" and cfg.EspBarSide == "Above"
						entry.HpBarBg.Visible = aboveBar
						if aboveBar then
							entry.HpBarBg.Size = UDim2.new(0, math.clamp(math.floor(44 * distScale), 16, 44), 0, 3)
							entry.HpBarBg.Position = UDim2.new(0.5, 0, 0, entry.ThreatLabel.Visible and 23 or 15)
							entry.HpBarFill.Size = UDim2.new(hpRatio, 0, 1, 0)
							entry.HpBarFill.BackgroundColor3 = hpColor
						end
					else
						entry.Billboard.Enabled = false
					end

					local rootSp, rootVis = cam:WorldToViewportPoint(root.Position)
					local inFront = rootVis and rootSp.Z > 0
					local withinBounds = inFront and rootSp.X >= -140 and rootSp.X <= (curVp.X + 140) and rootSp.Y >= -140 and rootSp.Y <= (curVp.Y + 140)

					if withinBounds and (cfg.EspBox or cfg.EspCornerBox or cfg.EspBoxFill) then
						local headPos = (head and head:IsA("BasePart")) and (head.Position + Vector3.new(0, 1.0, 0)) or (root.Position + Vector3.new(0, 2.8, 0))
						local botPos = root.Position - Vector3.new(0, 3.1, 0)
						local topSp = cam:WorldToViewportPoint(headPos)
						local botSp = cam:WorldToViewportPoint(botPos)
						local boxH = math.clamp(math.abs(botSp.Y - topSp.Y), 20, 440)
						local boxW = math.clamp(boxH * 0.58, 14, 260)
						local centerX = rootSp.X
						local centerY = (topSp.Y + botSp.Y) * 0.5
						local leftX = centerX - boxW * 0.5
						local topY = centerY - boxH * 0.5
						local rightX = leftX + boxW
						local bottomY = topY + boxH
						local thickness = math.clamp(tonumber(cfg.EspBoxThickness) or 2, 1, 5)

						if cfg.EspGlow then
							UpdateUiBox(entry.GlowFrame, Vector2.new(leftX - 2, topY - 2), Vector2.new(boxW + 4, boxH + 4), col, 1, 0.82)
							if entry.GlowFrame.Stroke then entry.GlowFrame.Stroke.Thickness = thickness + 2.4 end
						elseif entry.GlowFrame and entry.GlowFrame.Frame then
							entry.GlowFrame.Frame.Visible = false
						end

						if cfg.EspBoxFill then
							local fillTrans = math.clamp(1 - (cfg.EspFillAlpha / 100), 0, 1)
							UpdateUiBox(entry.FillFrame, Vector2.new(leftX, topY), Vector2.new(boxW, boxH), col, fillTrans, 1)
						elseif entry.FillFrame and entry.FillFrame.Frame then
							entry.FillFrame.Frame.Visible = false
						end

						if cfg.EspBox then
							UpdateUiBox(entry.BoxFrame, Vector2.new(leftX, topY), Vector2.new(boxW, boxH), col, 1, 0.1)
							if entry.BoxFrame.Stroke then entry.BoxFrame.Stroke.Thickness = thickness end
						elseif entry.BoxFrame and entry.BoxFrame.Frame then
							entry.BoxFrame.Frame.Visible = false
						end

						if cfg.EspCornerBox then
							local cScale = math.clamp(cfg.EspCornerScale / 100, 0.08, 0.6)
							local cThick = math.clamp(tonumber(cfg.EspCornerThickness) or 2, 1, 5)
							local segW = math.max(6, boxW * cScale)
							local segH = math.max(6, boxH * cScale)
							local cSegs = entry.CornerSegs
							UpdateUiSegment(cSegs[1], Vector2.new(leftX, topY), Vector2.new(leftX + segW, topY), col, cThick, 0.08)
							UpdateUiSegment(cSegs[2], Vector2.new(leftX, topY), Vector2.new(leftX, topY + segH), col, cThick, 0.08)
							UpdateUiSegment(cSegs[3], Vector2.new(rightX, topY), Vector2.new(rightX - segW, topY), col, cThick, 0.08)
							UpdateUiSegment(cSegs[4], Vector2.new(rightX, topY), Vector2.new(rightX, topY + segH), col, cThick, 0.08)
							UpdateUiSegment(cSegs[5], Vector2.new(leftX, bottomY), Vector2.new(leftX + segW, bottomY), col, cThick, 0.08)
							UpdateUiSegment(cSegs[6], Vector2.new(leftX, bottomY), Vector2.new(leftX, bottomY - segH), col, cThick, 0.08)
							UpdateUiSegment(cSegs[7], Vector2.new(rightX, bottomY), Vector2.new(rightX - segW, bottomY), col, cThick, 0.08)
							UpdateUiSegment(cSegs[8], Vector2.new(rightX, bottomY), Vector2.new(rightX, bottomY - segH), col, cThick, 0.08)
						else
							for _, seg in ipairs(entry.CornerSegs) do seg.Visible = false end
						end

						local sideBar = barOn and cfg.EspBarMode == "Bar" and cfg.EspBarSide ~= "Above"
						entry.SideBarBg.Visible = sideBar
						if sideBar then
							local barX = leftX - 5
							if cfg.EspBarSide == "Right" then barX = rightX + 3 end
							entry.SideBarBg.Position = UDim2.new(0, math.floor(barX), 0, math.floor(topY))
							entry.SideBarBg.Size = UDim2.new(0, 4, 0, math.floor(boxH))
							entry.SideBarFill.Size = UDim2.new(1, 0, hpRatio, 0)
							entry.SideBarFill.BackgroundColor3 = hpColor
						end
					else
						if entry.BoxFrame and entry.BoxFrame.Frame then entry.BoxFrame.Frame.Visible = false end
						if entry.FillFrame and entry.FillFrame.Frame then entry.FillFrame.Frame.Visible = false end
						if entry.GlowFrame and entry.GlowFrame.Frame then entry.GlowFrame.Frame.Visible = false end
						entry.SideBarBg.Visible = false
						for _, seg in ipairs(entry.CornerSegs) do seg.Visible = false end
					end

					if cfg.EspTracers and withinBounds then
						local ox = curVp.X * 0.5
						local oy = curVp.Y - 12
						if cfg.EspTracerOrigin == "Center" then oy = curVp.Y * 0.5 end
						if cfg.EspTracerOrigin == "Top" then oy = 14 end
						UpdateUiSegment(entry.TracerSeg, Vector2.new(ox, oy), Vector2.new(rootSp.X, rootSp.Y), col, cfg.EspTracerThickness, 0.15)
					elseif entry.TracerSeg then
						entry.TracerSeg.Visible = false
					end

					if cfg.EspHeadDot and head and head:IsA("BasePart") then
						local hSp, hVis = cam:WorldToViewportPoint(head.Position)
						if hVis and hSp.Z > 0 then
							local dotRad = (tonumber(cfg.EspDotSize) or 5) * math.clamp(60 / math.max(hSp.Z, 6), 0.6, 1.6)
							UpdateUiDot(entry.HeadDot, Vector2.new(hSp.X, hSp.Y), dotRad, col, 0.08)
						elseif entry.HeadDot then
							entry.HeadDot.Visible = false
						end
					elseif entry.HeadDot then
						entry.HeadDot.Visible = false
					end

					if cfg.EspSkeleton and inFront then
						local usePairs = GetSkeletonPairs()
						local skelThick = math.clamp(tonumber(cfg.EspSkelThickness) or 1.8, 1, 4)
						for idx, seg in ipairs(entry.BoneSegs) do
							local bonePair = usePairs[idx]
							if bonePair then
								local pA = char:FindFirstChild(bonePair[1])
								local pB = char:FindFirstChild(bonePair[2])
								if pA and pA:IsA("BasePart") and pB and pB:IsA("BasePart") then
									local spA, visA = cam:WorldToViewportPoint(pA.Position)
									local spB, visB = cam:WorldToViewportPoint(pB.Position)
									if visA and visB and spA.Z > 0 and spB.Z > 0 then
										UpdateUiSegment(seg, Vector2.new(spA.X, spA.Y), Vector2.new(spB.X, spB.Y), col, skelThick, 0.12)
									else
										seg.Visible = false
									end
								else
									seg.Visible = false
								end
							else
								seg.Visible = false
							end
						end

						if cfg.EspJointDots then
							for jIdx, jName in ipairs(skeletonJoints) do
								local dotObj = entry.JointDots[jIdx]
								local part = char:FindFirstChild(jName)
								if part and part:IsA("BasePart") then
									local jSp, jVis = cam:WorldToViewportPoint(part.Position)
									if jVis and jSp.Z > 0 then
										UpdateUiDot(dotObj, Vector2.new(jSp.X, jSp.Y), 2.4, col, 0.05)
									else
										dotObj.Visible = false
									end
								else
									dotObj.Visible = false
								end
							end
						else
							for _, dot in ipairs(entry.JointDots) do dot.Visible = false end
						end
					else
						for _, seg in ipairs(entry.BoneSegs) do seg.Visible = false end
						for _, dot in ipairs(entry.JointDots) do dot.Visible = false end
					end

					if cfg.EspOffscreen and (not withinBounds) then
						local rel = cam.CFrame:PointToObjectSpace(anchor.Position)
						local dir2 = Vector2.new(rel.X, -rel.Y)
						if dir2.Magnitude < 0.001 then
							dir2 = Vector2.new(0, 1)
						else
							dir2 = dir2.Unit
						end
						local arrow = "▲"
						if dir2.X > 0.4 and math.abs(dir2.Y) < 0.6 then
							arrow = "▶"
						elseif dir2.X < -0.4 and math.abs(dir2.Y) < 0.6 then
							arrow = "◀"
						elseif dir2.Y > 0 then
							arrow = "▼"
						end
						local margin = 32
						local cx2 = curVp.X * 0.5
						local cy2 = curVp.Y * 0.5
						local edgeX = math.clamp(cx2 + dir2.X * (cx2 - margin), margin + 32, curVp.X - margin - 32)
						local edgeY = math.clamp(cy2 + dir2.Y * (cy2 - margin), margin + 14, curVp.Y - margin - 14)
						entry.OffscreenTag.Position = UDim2.new(0, edgeX, 0, edgeY)
						entry.OffscreenTag.Text = string.format("%s %s %s", plr.DisplayName, arrow, FormatDist(dist))
						entry.OffscreenTag.TextColor3 = col
						entry.OffscreenTag.Visible = true
					else
						entry.OffscreenTag.Visible = false
					end
				else
					local entry = espStore[plr]
					if entry then
						entry.Highlight.Enabled = false
						entry.Billboard.Enabled = false
						HideEntry2D(entry)
					end
				end
			end
		end
	end

	ctx.Track(Players.PlayerRemoving:Connect(ClearPlayerESP))

	function CV.SetFovColor(color3) SyncFovVisual(color3) end

	function CV.Destroy()
		for plr in pairs(espStore) do ClearPlayerESP(plr) end
		hud.FovRing.Visible = false
	end

	function CV.MakeDummy(parent)
		local holder = Instance.new("Frame")
		holder.Name = "PreviewDummy"
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.Size = UDim2.new(0, 26, 0, 52)
		holder.BackgroundTransparency = 1
		holder.Position = UDim2.new(0.5, 0, 0.5, 4)
		holder.ZIndex = 4
		holder.Parent = parent

		local baseCol = Color3.fromRGB(226, 232, 240)
		local parts = {}

		local function NewPart(w, h, x, y, r)
			local f = Instance.new("Frame")
			f.AnchorPoint = Vector2.new(0.5, 0)
			f.Position = UDim2.new(0.5, x, 0, y)
			f.Size = UDim2.new(0, w, 0, h)
			f.BackgroundColor3 = baseCol
			f.BorderSizePixel = 0
			f.ZIndex = 4
			f.Parent = holder
			Corner(f, r or 2)
			table.insert(parts, f)
			return f
		end

		NewPart(10, 10, 0, 0, 3)
		NewPart(15, 20, 0, 11, 2)
		NewPart(5, 19, -9, 12, 2)
		NewPart(5, 19, 9, 12, 2)
		NewPart(6, 18, -4, 32, 2)
		NewPart(6, 18, 4, 32, 2)

		return { Holder = holder, Parts = parts }
	end

	function CV.TintDummy(dummy, col)
		for _, part in ipairs(dummy.Parts) do
			part.BackgroundColor3 = col
		end
	end

	function CV.MakePreviewCard(page, titleText, chipText, height)
		local Card = Instance.new("Frame")
		Card.Size = UDim2.new(1, 0, 0, height)
		Card.BackgroundColor3 = Theme.Card
		Card.BorderSizePixel = 0
		Card.Parent = page
		Corner(Card, 10)
		local cardStroke = ctx.TrackedStroke(Card, Theme.Accent, 1.2, 0.25, true)
		FxRim(cardStroke, 0, 40, nil, nil)
		ctx.RegisterSurface(Card, "Card", 0)

		local Title = Instance.new("TextLabel")
		Title.Size = UDim2.new(1, -150, 0, 13)
		Title.Position = UDim2.new(0, 10, 0, 8)
		Title.BackgroundTransparency = 1
		Title.Font = Enum.Font.GothamBold
		Title.Text = titleText
		Title.TextColor3 = Theme.Subtext
		Title.TextSize = 9
		Title.TextXAlignment = Enum.TextXAlignment.Left
		Title.TextTruncate = Enum.TextTruncate.AtEnd
		Title.Parent = Card

		local Chip = Instance.new("TextLabel")
		Chip.Size = UDim2.new(0, 58, 0, 16)
		Chip.Position = UDim2.new(1, -104, 0, 6)
		Chip.BackgroundColor3 = Theme.Sidebar
		Chip.BorderSizePixel = 0
		Chip.Font = Enum.Font.Code
		Chip.Text = chipText or ""
		Chip.TextColor3 = Theme.AccentAlt
		Chip.TextSize = 9
		Chip.Visible = (chipText ~= nil)
		Chip.Parent = Card
		Corner(Chip, 7)
		Stroke(Chip, Theme.Stroke, 1, 0.5)

		local Pill = Instance.new("TextButton")
		Pill.Size = UDim2.new(0, 34, 0, 16)
		Pill.Position = UDim2.new(1, -40, 0, 6)
		Pill.BackgroundColor3 = Theme.Accent
		Pill.BorderSizePixel = 0
		Pill.AutoButtonColor = false
		Pill.Font = Enum.Font.GothamBold
		Pill.Text = "on"
		Pill.TextColor3 = Theme.Text
		Pill.TextSize = 9
		Pill.Parent = Card
		Corner(Pill, 8)
		FxTouch(Pill)

		local Content = Instance.new("Frame")
		Content.Size = UDim2.new(1, -12, 1, -32)
		Content.Position = UDim2.new(0, 6, 0, 26)
		Content.BackgroundColor3 = Theme.Window
		Content.BorderSizePixel = 0
		Content.ClipsDescendants = true
		Content.Parent = Card
		Corner(Content, 8)
		Stroke(Content, Theme.Stroke, 1, 0.55)

		local Canvas = Instance.new("Frame")
		Canvas.Size = UDim2.new(1, 0, 1, 0)
		Canvas.BackgroundTransparency = 1
		Canvas.BorderSizePixel = 0
		Canvas.ClipsDescendants = true
		Canvas.Parent = Content

		local preview = { Card = Card, Content = Content, Canvas = Canvas, Chip = Chip, Pill = Pill, On = true }

		ctx.Track(Pill.MouseButton1Click:Connect(function()
			preview.On = not preview.On
			Pill.Text = preview.On and "on" or "off"
			Pill.BackgroundColor3 = preview.On and Theme.Accent or Theme.SwitchOff
			Pill.TextColor3 = preview.On and Theme.Text or Theme.Subtext
			Content.Visible = preview.On
		end))

		ctx.Reg(Card, page, titleText, "preview")
		return preview
	end

	function CV.BuildFovPreview(page)
		local pv = CV.MakePreviewCard(page, "FOV PREVIEW", "0 px", 176)
		local cv = pv.Canvas

		for i = 1, 5 do
			local vLine = Instance.new("Frame")
			vLine.Size = UDim2.new(0, 1, 1, 0)
			vLine.Position = UDim2.new(i / 6, 0, 0, 0)
			vLine.BackgroundColor3 = Theme.Stroke
			vLine.BackgroundTransparency = 0.75
			vLine.BorderSizePixel = 0
			vLine.Parent = cv
		end

		for i = 1, 3 do
			local hLine = Instance.new("Frame")
			hLine.Size = UDim2.new(1, 0, 0, 1)
			hLine.Position = UDim2.new(0, 0, i / 4, 0)
			hLine.BackgroundColor3 = Theme.Stroke
			hLine.BackgroundTransparency = 0.75
			hLine.BorderSizePixel = 0
			hLine.Parent = cv
		end

		local ring = Instance.new("Frame")
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Position = UDim2.new(0.5, 0, 0.52, 0)
		ring.Size = UDim2.new(0, 120, 0, 120)
		ring.BackgroundTransparency = 1
		ring.BorderSizePixel = 0
		ring.ZIndex = 5
		ring.Parent = cv
		local ringCorner = Corner(ring, 999)
		local ringStroke = Stroke(ring, Theme.AccentAlt, 1.6, 0.2)

		local cx = Instance.new("TextLabel")
		cx.AnchorPoint = Vector2.new(0.5, 0.5)
		cx.Position = UDim2.new(0.5, 0, 0.52, 0)
		cx.Size = UDim2.new(0, 26, 0, 26)
		cx.BackgroundTransparency = 1
		cx.Font = Enum.Font.Code
		cx.Text = "+"
		cx.TextColor3 = Theme.Text
		cx.TextSize = 16
		cx.ZIndex = 6
		cx.Parent = cv

		local dummy = CV.MakeDummy(cv)
		local status = Instance.new("TextLabel")
		status.Size = UDim2.new(1, -12, 0, 12)
		status.Position = UDim2.new(0, 8, 1, -16)
		status.BackgroundTransparency = 1
		status.Font = Enum.Font.Code
		status.Text = "aimbot off"
		status.TextColor3 = Theme.Muted
		status.TextSize = 9
		status.TextXAlignment = Enum.TextXAlignment.Left
		status.ZIndex = 7
		status.Parent = cv

		local t = 0
		local ang = 0
		ctx.Track(RunService.RenderStepped:Connect(function(dt)
			if not pv.On or not pv.Card.Parent then return end
			local size = cv.AbsoluteSize
			if size.X < 20 or size.Y < 20 then return end

			t += dt
			ang += dt * 0.85
			local fov = tonumber(cfg.FovRadius) or 140
			local r = 20 + math.clamp((fov - 40) / 360, 0, 1) * 46
			local span = 0.45 + 0.55 * (0.5 + 0.5 * math.sin(t * 0.6))
			local radiusPx = r * span

			ring.Size = UDim2.new(0, math.floor(r * 2), 0, math.floor(r * 2))
			if cfg.FovShape == "Square" then
				ringCorner.CornerRadius = UDim.new(0, 5)
			else
				ringCorner.CornerRadius = UDim.new(0, 999)
			end

			local offX = math.cos(ang) * radiusPx
			local offY = math.sin(ang) * radiusPx * 0.72
			dummy.Holder.Position = UDim2.new(0.5, math.floor(offX), 0.52, math.floor(offY))

			local inside = radiusPx <= r
			local aimOn = cfg.AimEnabled
			local col = (aimOn and inside) and Theme.Green or Theme.AccentAlt
			ringStroke.Color = col
			CV.TintDummy(dummy, (aimOn and inside) and Color3.fromRGB(190, 255, 225) or Color3.fromRGB(226, 232, 240))

			if not aimOn then
				status.Text = "aimbot off"
				status.TextColor3 = Theme.Muted
			elseif inside then
				status.Text = "LOCKED  " .. math.floor(fov) .. " px"
				status.TextColor3 = Theme.Green
			else
				status.Text = "target outside fov"
				status.TextColor3 = Theme.Subtext
			end
			pv.Chip.Text = math.floor(fov) .. " px"
		end))
	end

	function CV.BuildEspPreview(page)
		local pv = CV.MakePreviewCard(page, "ESP PREVIEW", nil, 200)
		local cv = pv.Canvas

		local ground = Instance.new("Frame")
		ground.Size = UDim2.new(1, 0, 0, 1)
		ground.Position = UDim2.new(0, 0, 1, -14)
		ground.BackgroundColor3 = Theme.Stroke
		ground.BackgroundTransparency = 0.6
		ground.BorderSizePixel = 0
		ground.Parent = cv

		local glowFrame = NewUiBox(false, cv)
		local fillFrame = NewUiBox(true, cv)
		local boxFrame = NewUiBox(false, cv)
		local dummy = CV.MakeDummy(cv)
		local headDot = NewUiDot(cv)
		local sideBarBg = Instance.new("Frame")
		sideBarBg.BackgroundColor3 = Theme.Window
		sideBarBg.BorderSizePixel = 0
		sideBarBg.ClipsDescendants = true
		sideBarBg.Parent = cv
		Corner(sideBarBg, 2)
		local sideBarFill = Instance.new("Frame")
		sideBarFill.AnchorPoint = Vector2.new(0, 1)
		sideBarFill.Position = UDim2.new(0, 0, 1, 0)
		sideBarFill.Size = UDim2.new(1, 0, 1, 0)
		sideBarFill.BackgroundColor3 = Theme.Green
		sideBarFill.BorderSizePixel = 0
		sideBarFill.Parent = sideBarBg

		local nameTag = Instance.new("TextLabel")
		nameTag.AnchorPoint = Vector2.new(0.5, 1)
		nameTag.BackgroundTransparency = 1
		nameTag.Font = Enum.Font.GothamBold
		nameTag.Text = "Enemy"
		nameTag.TextColor3 = Theme.AccentAlt
		nameTag.TextSize = 10
		nameTag.TextStrokeTransparency = 0.35
		nameTag.ZIndex = 8
		nameTag.Parent = cv

		local distTag = Instance.new("TextLabel")
		distTag.AnchorPoint = Vector2.new(0.5, 0)
		distTag.BackgroundTransparency = 1
		distTag.Font = Enum.Font.Code
		distTag.Text = "58 studs"
		distTag.TextColor3 = Theme.AccentAlt
		distTag.TextSize = 9
		distTag.ZIndex = 8
		distTag.Parent = cv

		local barBg = Instance.new("Frame")
		barBg.AnchorPoint = Vector2.new(0.5, 0)
		barBg.Size = UDim2.new(0, 40, 0, 3)
		barBg.BackgroundColor3 = Theme.Window
		barBg.BorderSizePixel = 0
		barBg.ZIndex = 8
		barBg.Parent = cv
		Corner(barBg, 2)
		local barFill = Instance.new("Frame")
		barFill.Size = UDim2.new(0.68, 0, 1, 0)
		barFill.BackgroundColor3 = Theme.Green
		barFill.BorderSizePixel = 0
		barFill.Parent = barBg
		Corner(barFill, 2)

		local bob = 0
		ctx.Track(RunService.RenderStepped:Connect(function(dt)
			if not pv.On or not pv.Card.Parent then return end
			local size = cv.AbsoluteSize
			if size.X < 30 or size.Y < 30 then return end

			bob += dt
			local centerX = size.X * 0.5 + 12
			local centerY = size.Y * 0.58 + math.sin(bob * 1.6) * 2
			local boxW = 40
			local boxH = 74
			local leftX = centerX - boxW * 0.5
			local topY = centerY - boxH * 0.5
			local col = Theme.AccentAlt

			dummy.Holder.Position = UDim2.new(0, math.floor(centerX), 0, math.floor(centerY))
			local thickness = math.clamp(tonumber(cfg.EspBoxThickness) or 2, 1, 5)

			if cfg.EspGlow then
				UpdateUiBox(glowFrame, Vector2.new(leftX - 2, topY - 2), Vector2.new(boxW + 4, boxH + 4), col, 1, 0.8)
				if glowFrame.Stroke then glowFrame.Stroke.Thickness = thickness + 2.4 end
			else
				glowFrame.Frame.Visible = false
			end

			if cfg.EspBoxFill then
				local fillTrans = math.clamp(1 - (cfg.EspFillAlpha / 100), 0, 1)
				UpdateUiBox(fillFrame, Vector2.new(leftX, topY), Vector2.new(boxW, boxH), col, fillTrans, 1)
			else
				fillFrame.Frame.Visible = false
			end

			if cfg.EspBox then
				UpdateUiBox(boxFrame, Vector2.new(leftX, topY), Vector2.new(boxW, boxH), col, 1, 0.1)
				if boxFrame.Stroke then boxFrame.Stroke.Thickness = thickness end
			else
				boxFrame.Frame.Visible = false
			end

			if cfg.EspHeadDot then
				UpdateUiDot(headDot, Vector2.new(centerX, centerY - 26), (cfg.EspDotSize or 5) * 0.8, col, 0.08)
			else
				headDot.Visible = false
			end

			local tagOn = cfg.EspTags and cfg.EspTagMode ~= "Off"
			nameTag.Visible = tagOn
			if tagOn then
				local label = "Enemy"
				if cfg.EspTagMode == "Name + HP" then label = "Enemy  68 HP" end
				if cfg.EspTagMode == "Dist Only" then label = "58 " .. (cfg.EspUnits == "Meters" and "m" or "studs") end
				nameTag.Text = label
				nameTag.TextSize = math.max(7, math.floor(10 * (cfg.EspTagScale / 100)))
				nameTag.TextColor3 = col
				nameTag.Position = UDim2.new(0, math.floor(centerX), 0, math.floor(topY) - 4)
			end

			local barOn = cfg.EspHpBar and cfg.EspBarMode == "Bar"
			local above = barOn and cfg.EspBarSide == "Above"
			barBg.Visible = above
			if above then
				barBg.Position = UDim2.new(0, math.floor(centerX), 0, math.floor(topY) - 12)
			end

			distTag.Visible = true
			distTag.Text = "58 " .. (cfg.EspUnits == "Meters" and "m" or "studs")
			distTag.Position = UDim2.new(0, math.floor(centerX), 0, math.floor(topY + boxH) + 3)

			local side = barOn and cfg.EspBarSide ~= "Above"
			sideBarBg.Visible = side
			if side then
				local bx = leftX - 6
				if cfg.EspBarSide == "Right" then bx = leftX + boxW + 2 end
				sideBarBg.Position = UDim2.new(0, math.floor(bx), 0, math.floor(topY))
				sideBarBg.Size = UDim2.new(0, 4, 0, math.floor(boxH))
			end
		end))
	end

	return CV
end

-- ==================== COMBAT TAB ====================

local function BuildCombatTab(ctx, CV, hud)
	local cfg = CV.Config
	local page = ctx.AddTab("Combat & Aim")
	local refs = ctx.refs

	ctx.Section(page, "Aim & Target Lock")

	refs.aimToggle = ctx.TrackToggle(ctx.Toggle(page, "Enable Aim Assist", "Locks camera toward the closest target inside the FOV", Theme.Accent, function(state)
		cfg.AimEnabled = state
		CV.SyncFovVisual()
		if not state then hud.TargetHud.Visible = false end
	end))

	refs.aimMode = ctx.Cycle(page, "Activation Mode", "Always On or hold input/touch button", { "Always On", "Hold Input" }, 1, function(val)
		cfg.AimMode = val
	end)

	refs.aimPart = ctx.Cycle(page, "Target Bone", "Head, root, or closest part", { "Head", "HumanoidRootPart", "Closest" }, 1, function(val)
		cfg.AimPart = val
	end)

	ctx.Section(page, "FOV Window")

	local showFov = ctx.TrackToggle(ctx.Toggle(page, "Show FOV Circle", "Displays the FOV targeting shape", Theme.AccentAlt, function(state)
		cfg.ShowFov = state
		CV.SyncFovVisual()
	end))
	showFov.Set(true, true)

	CV.BuildFovPreview(page)

	refs.fov = ctx.Slider(page, "FOV Radius", 40, 400, 140, " px", function(val)
		cfg.FovRadius = val
		CV.SyncFovVisual()
	end)

	refs.fovShape = ctx.Cycle(page, "FOV Shape", "Circle or square targeting window", { "Circle", "Square" }, 1, function()
		CV.SyncFovVisual()
	end)

	refs.smooth = ctx.Slider(page, "Aim Smoothness", 5, 100, 25, "%", function(val)
		cfg.AimSmoothness = val / 100
	end)

	ctx.Slider(page, "Max Aim Distance", 100, 4000, 2000, " m", function(val)
		cfg.MaxAimDistance = val
	end)

	ctx.Section(page, "Filtering")

	local team = ctx.TrackToggle(ctx.Toggle(page, "Team Check", "Skips teammates", Theme.Green, function(state)
		cfg.TeamCheck = state
	end))
	team.Set(true, true)

	local wlToggle = ctx.TrackToggle(ctx.Toggle(page, "Enable Aim Whitelist", "Never locks onto whitelisted players", Theme.AccentAlt, function(state)
		cfg.WhitelistEnabled = state
	end))
	wlToggle.Set(true, true)

	local wlCard = Instance.new("Frame")
	wlCard.Size = UDim2.new(1, 0, 0, 62)
	wlCard.BackgroundColor3 = Theme.Card
	wlCard.BorderSizePixel = 0
	wlCard.Parent = page
	Corner(wlCard, 8)
	ctx.TrackedStroke(wlCard, Theme.Stroke, 1, 0.4, false)
	ctx.RegisterSurface(wlCard, "Card", 0)
	FxShimmer(wlCard)

	local wlBox = Instance.new("TextBox")
	wlBox.Size = UDim2.new(1, -104, 0, 26)
	wlBox.Position = UDim2.new(0, 8, 0, 7)
	wlBox.BackgroundColor3 = Theme.Sidebar
	wlBox.BorderSizePixel = 0
	wlBox.Font = Enum.Font.Gotham
	wlBox.PlaceholderText = "Username or DisplayName..."
	wlBox.PlaceholderColor3 = Theme.Muted
	wlBox.Text = ""
	wlBox.TextColor3 = Theme.Text
	wlBox.TextSize = 10
	wlBox.TextXAlignment = Enum.TextXAlignment.Left
	wlBox.ClearTextOnFocus = false
	wlBox.ZIndex = 2
	wlBox.Parent = wlCard
	Corner(wlBox, 6)

	local wlAdd = Instance.new("TextButton")
	wlAdd.Size = UDim2.new(0, 86, 0, 26)
	wlAdd.Position = UDim2.new(1, -94, 0, 7)
	wlAdd.BackgroundColor3 = Theme.AccentAlt
	wlAdd.BackgroundTransparency = 0.15
	wlAdd.BorderSizePixel = 0
	wlAdd.AutoButtonColor = false
	wlAdd.Font = Enum.Font.GothamBold
	wlAdd.Text = "Add / Remove"
	wlAdd.TextColor3 = Theme.Text
	wlAdd.TextSize = 9.5
	wlAdd.ZIndex = 3
	wlAdd.Parent = wlCard
	Corner(wlAdd, 6)
	FxTouch(wlAdd)

	local wlStat = Instance.new("TextLabel")
	wlStat.Size = UDim2.new(1, -16, 0, 16)
	wlStat.Position = UDim2.new(0, 8, 0, 38)
	wlStat.BackgroundTransparency = 1
	wlStat.Font = Enum.Font.Gotham
	wlStat.Text = "Whitelisted (0): None"
	wlStat.TextColor3 = Theme.Subtext
	wlStat.TextSize = 9
	wlStat.TextXAlignment = Enum.TextXAlignment.Left
	wlStat.TextTruncate = Enum.TextTruncate.AtEnd
	wlStat.ZIndex = 2
	wlStat.Parent = wlCard

	local function RefreshWL()
		local names = {}
		for k, v in pairs(CV.WhiteList) do
			if v then table.insert(names, k) end
		end
		table.sort(names)
		wlStat.Text = string.format("Whitelisted (%d): %s", #names, (#names > 0 and table.concat(names, ", ") or "None"))
	end

	local function ToggleWL()
		local raw = string.lower((wlBox.Text:gsub("^%s*(.-)%s*$", "%1")))
		if raw == "" then return end
		CV.WhiteList[raw] = (not CV.WhiteList[raw]) or nil
		wlBox.Text = ""
		RefreshWL()
	end

	ctx.Track(wlAdd.MouseButton1Click:Connect(ToggleWL))
	ctx.Track(wlBox.FocusLost:Connect(function(enterPressed)
		if enterPressed then ToggleWL() end
	end))

	ctx.Action(page, "Clear Aim Whitelist", "Removes every whitelisted player", "Clear List", Theme.Red, function()
		for k in pairs(CV.WhiteList) do
			CV.WhiteList[k] = nil
		end
		RefreshWL()
	end)

	ctx.Section(page, "Target HUD & Walls")

	local tHud = ctx.TrackToggle(ctx.Toggle(page, "Target Lock HUD", "Shows locked player and HP at top", Theme.Green, function(state)
		cfg.ShowTargetHud = state
		if not state then hud.TargetHud.Visible = false end
	end))
	tHud.Set(true, true)

	refs.wall = ctx.TrackToggle(ctx.Toggle(page, "Wall Check (Multi-Ray)", "Cover blocks the lock cleanly", Theme.Amber, function(state)
		cfg.WallCheck = state
	end))

	return page
end

-- ==================== VISUALS TAB ====================

local function BuildVisualsTab(ctx, CV)
	local cfg = CV.Config
	local page = ctx.AddTab("Visuals & ESP")
	local refs = ctx.refs

	ctx.Section(page, "Master & Preview")

	refs.espMaster = ctx.TrackToggle(ctx.Toggle(page, "Master ESP Switch", "Turns the whole renderer on", Theme.AccentAlt, function(state)
		cfg.EspEnabled = state
		if not state then CV.StepESP() end
	end))

	CV.BuildEspPreview(page)

	ctx.Section(page, "Boxes & Shape")

	refs.espBox = ctx.TrackToggle(ctx.Toggle(page, "2D Bounding Box", "Full box around targets", Theme.AccentAlt, function(state)
		cfg.EspBox = state
	end))
	refs.espBox.Set(true, true)

	refs.espCorners = ctx.TrackToggle(ctx.Toggle(page, "Corner Brackets", "Corner segments only", Theme.Accent, function(state)
		cfg.EspCornerBox = state
	end))
	refs.espCorners.Set(true, true)

	refs.espFill = ctx.TrackToggle(ctx.Toggle(page, "Box Fill Tint", "Shades inside the box", Theme.AccentAlt, function(state)
		cfg.EspBoxFill = state
	end))

	refs.espGlow = ctx.TrackToggle(ctx.Toggle(page, "Outer Glow Pass", "Soft halo behind the box", Theme.Accent, function(state)
		cfg.EspGlow = state
	end))
	refs.espGlow.Set(true, true)

	ctx.Slider(page, "Box Thickness", 1, 5, 2, " px", function(val)
		cfg.EspBoxThickness = val
	end)

	ctx.Slider(page, "Fill Strength", 3, 60, 15, "%", function(val)
		cfg.EspFillAlpha = val
	end)

	ctx.Slider(page, "Corner Length", 8, 60, 26, "%", function(val)
		cfg.EspCornerScale = val
	end)

	ctx.Slider(page, "Corner Thickness", 1, 5, 2, " px", function(val)
		cfg.EspCornerThickness = val
	end)

	ctx.Section(page, "Skeleton, Dots & Tracers")

	refs.espSkel = ctx.TrackToggle(ctx.Toggle(page, "Skeleton ESP", "Connects character joints", Theme.Green, function(state)
		cfg.EspSkeleton = state
	end))
	refs.espSkel.Set(true, true)

	ctx.Cycle(page, "Skeleton Style", "Which bones to draw", { "Full", "Upper Body", "Limbs Only", "Arms Only" }, 1, function(val)
		cfg.EspSkelMode = val
	end)

	ctx.Slider(page, "Skeleton Thickness", 1, 4, 2, " px", function(val)
		cfg.EspSkelThickness = val
	end)

	ctx.TrackToggle(ctx.Toggle(page, "Joint Dots", "Small dots on key joints", Theme.AccentAlt, function(state)
		cfg.EspJointDots = state
	end))

	refs.espDot = ctx.TrackToggle(ctx.Toggle(page, "Head Dot ESP", "Scaling dot on the head", Theme.AccentAlt, function(state)
		cfg.EspHeadDot = state
	end))
	refs.espDot.Set(true, true)

	ctx.Slider(page, "Head Dot Size", 2, 12, 5, " px", function(val)
		cfg.EspDotSize = val
	end)

	refs.espTracers = ctx.TrackToggle(ctx.Toggle(page, "Tracer Lines", "Line from a screen origin to target", Theme.Accent, function(state)
		cfg.EspTracers = state
	end))

	ctx.Cycle(page, "Tracer Origin", "Where tracers start", { "Bottom", "Center", "Top" }, 1, function(val)
		cfg.EspTracerOrigin = val
	end)

	ctx.Slider(page, "Tracer Thickness", 1, 4, 2, " px", function(val)
		cfg.EspTracerThickness = val
	end)

	ctx.Section(page, "Colors")

	refs.espColor = ctx.Cycle(page, "Color Mode", "How target color is picked", { "Accent", "Health", "Team", "Rainbow", "White", "Red", "Static" }, 1, function(val)
		cfg.EspColorMode = val
	end)

	ctx.Cycle(page, "Static Color", "Used only by Static mode", { "White", "Cyan", "Violet", "Green", "Amber", "Red" }, 1, function(val)
		local map = {
			White = Color3.fromRGB(255, 255, 255),
			Cyan = Color3.fromRGB(34, 211, 238),
			Violet = Color3.fromRGB(167, 139, 250),
			Green = Color3.fromRGB(52, 211, 153),
			Amber = Color3.fromRGB(251, 191, 36),
			Red = Color3.fromRGB(255, 86, 86)
		}
		cfg.EspStaticColor = map[val] or Color3.fromRGB(255, 255, 255)
	end)

	ctx.Section(page, "Tags, Bars & Offscreen")

	refs.espTags = ctx.TrackToggle(ctx.Toggle(page, "Floating Name Tag", "Text above targets", Theme.Text, function(state)
		cfg.EspTags = state
	end))
	refs.espTags.Set(true, true)

	ctx.Cycle(page, "Tag Content", "What the tag shows", { "Name", "Name + Dist", "Name + HP", "Dist Only", "Off" }, 2, function(val)
		cfg.EspTagMode = val
	end)

	ctx.Slider(page, "Tag Size", 50, 160, 100, "%", function(val)
		cfg.EspTagScale = val
	end)

	ctx.Cycle(page, "Distance Units", "Studs or metres", { "Studs", "Meters" }, 1, function(val)
		cfg.EspUnits = val
	end)

	refs.espHp = ctx.TrackToggle(ctx.Toggle(page, "Health Bar", "Bar or numeric HP display", Theme.Green, function(state)
		cfg.EspHpBar = state
	end))
	refs.espHp.Set(true, true)

	ctx.Cycle(page, "Bar Style", "Side bar, above bar, or text only", { "Bar", "Text", "Off" }, 1, function(val)
		cfg.EspBarMode = val
	end)

	ctx.Cycle(page, "Bar Side", "Which side the bar sits on", { "Left", "Right", "Above" }, 1, function(val)
		cfg.EspBarSide = val
	end)

	refs.espThreat = ctx.TrackToggle(ctx.Toggle(page, "LOS / Threat Tag", "CLEAR LOS, COVER or LOW HP", Theme.Amber, function(state)
		cfg.EspThreatTag = state
	end))
	refs.espThreat.Set(true, true)

	refs.espOffscreen = ctx.TrackToggle(ctx.Toggle(page, "Offscreen Arrow Tags", "Edge arrows with direction", Theme.Accent, function(state)
		cfg.EspOffscreen = state
	end))
	refs.espOffscreen.Set(true, true)

	refs.espChams = ctx.TrackToggle(ctx.Toggle(page, "Wall Chams", "Always-on-top character highlight", Theme.AccentAlt, function(state)
		cfg.EspChams = state
	end))
	refs.espChams.Set(true, true)

	ctx.Section(page, "Range & Filtering")

	ctx.Slider(page, "Max ESP Distance", 250, 5000, 3000, " m", function(val)
		cfg.MaxEspDistance = val
	end)

	ctx.Toggle(page, "Ignore Teammates", "Skips same-team players", Theme.Green, function(state)
		cfg.EspTeamCheck = state
	end)

	return page
end

-- ==================== AURAS TAB ====================

local function BuildAurasTab(ctx)
	local page = ctx.AddTab("Auras")
	local A = { active = {}, controllers = {}, scale = 1, orbitEnabled = false, orbitConn = nil, orbs = {}, trailEnabled = false }

	local function Mount()
		local char = LocalPlayer.Character
		if not char then return nil end
		return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	end

	local function Layer(parent, a, sizeMult, rateMult, speedMin, speedMax, emissionVal, c1, c2)
		local emitter = Instance.new("ParticleEmitter")
		emitter.Color = ColorSequence.new(c1, c2)
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.42 * A.scale * sizeMult),
			NumberSequenceKeypoint.new(0.5, 1.35 * A.scale * sizeMult),
			NumberSequenceKeypoint.new(1, 0)
		})
		emitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(0.75, 0.45),
			NumberSequenceKeypoint.new(1, 1)
		})
		emitter.Lifetime = NumberRange.new(0.65, 1.3)
		emitter.Rate = math.max(12, math.floor(38 * A.scale * rateMult))
		emitter.Speed = NumberRange.new(speedMin, speedMax)
		emitter.RotSpeed = NumberRange.new(-135, 135)
		emitter.SpreadAngle = Vector2.new(360, 360)
		emitter.LightEmission = emissionVal
		emitter.Parent = parent
		return emitter
	end

	local function Spawn(mount, a)
		if not mount or not a then return end
		local old = mount:FindFirstChild("TOK3RAura_" .. a.Id)
		if old then old:Destroy() end
		local folder = Instance.new("Folder")
		folder.Name = "TOK3RAura_" .. a.Id
		folder.Parent = mount
		local att = Instance.new("Attachment")
		att.Name = "AuraCenterAtt"
		att.Parent = folder
		Layer(att, a, 1.0, 1.0, 2.2, 6.2, 0.65, a.C1, a.C2)
		Layer(att, a, 0.52, 0.65, 3.5, 8.0, 0.85, a.CoreColor or a.C2, a.C1)
		if a.Light then
			local pt = Instance.new("PointLight")
			pt.Color = a.LightColor or a.C1
			pt.Range = 12 * A.scale
			pt.Brightness = 2.2
			pt.Parent = att
		end
	end

	local function SyncTrail()
		local mount = Mount()
		if not mount then return end
		local old = mount:FindFirstChild("TOK3RRibbonTrailFolder")
		if old then old:Destroy() end
		if not A.trailEnabled then return end
		local folder = Instance.new("Folder")
		folder.Name = "TOK3RRibbonTrailFolder"
		folder.Parent = mount
		local a0 = Instance.new("Attachment")
		a0.Position = Vector3.new(0, 1.55 * A.scale, 0.25)
		a0.Parent = folder
		local a1 = Instance.new("Attachment")
		a1.Position = Vector3.new(0, -1.55 * A.scale, 0.25)
		a1.Parent = folder
		local trail = Instance.new("Trail")
		trail.Attachment0 = a0
		trail.Attachment1 = a1
		trail.Color = ColorSequence.new(Theme.Accent, Theme.AccentAlt)
		trail.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(1, 1)
		})
		trail.Lifetime = 0.65
		trail.LightEmission = 0.85
		trail.Parent = folder
	end

	A.Refresh = function()
		local mount = Mount()
		if not mount then return end
		for _, a in pairs(A.active) do
			Spawn(mount, a)
		end
		SyncTrail()
	end

	local function SetAura(a, state)
		A.active[a.Id] = state and a or nil
		local mount = Mount()
		if mount then
			local old = mount:FindFirstChild("TOK3RAura_" .. a.Id)
			if old then old:Destroy() end
			if state then Spawn(mount, a) end
		end
	end

	A.ClearOrbs = function()
		if A.orbitConn then
			A.orbitConn:Disconnect()
			A.orbitConn = nil
		end
		for _, orb in ipairs(A.orbs) do
			if orb and orb.Parent then orb:Destroy() end
		end
		A.orbs = {}
	end

	A.SyncOrbs = function()
		A.ClearOrbs()
		if not A.orbitEnabled then return end
		local colors = { Theme.Accent, Theme.AccentAlt, Theme.Green }
		for i = 1, 3 do
			local orb = Instance.new("Part")
			orb.Size = Vector3.new(0.95, 0.95, 0.95)
			orb.Shape = Enum.PartType.Ball
			orb.Material = Enum.Material.Neon
			orb.Color = colors[i]
			orb.CanCollide = false
			orb.Anchored = true
			orb.Parent = Workspace
			local pt = Instance.new("PointLight")
			pt.Color = colors[i]
			pt.Range = 7
			pt.Brightness = 1.6
			pt.Parent = orb
			table.insert(A.orbs, orb)
		end
		local t = 0
		A.orbitConn = RunService.RenderStepped:Connect(function(dt)
			local mount = Mount()
			if not mount then return end
			t += dt * 3.4
			for i, orb in ipairs(A.orbs) do
				local phase = t + ((i - 1) * (math.pi * 2 / 3))
				local r = 3.5 * A.scale
				orb.CFrame = CFrame.new(mount.Position + Vector3.new(math.cos(phase) * r, math.sin(t * 2 + i) * 0.5, math.sin(phase) * r))
			end
		end)
	end

	ctx.Section(page, "Auras, Orbs & Trails")

	ctx.Slider(page, "Aura Scale", 1, 3, 1, "x", function(val)
		A.scale = val
		A.Refresh()
	end)

	local list = {
		{ Id = "Solar", Name = "Solar Flare Aura", Desc = "Amber & crimson sparks", C1 = Color3.fromRGB(255, 130, 0), C2 = Color3.fromRGB(255, 40, 40), CoreColor = Color3.fromRGB(255, 220, 90), Light = true },
		{ Id = "Galaxy", Name = "Cosmic Nebula Aura", Desc = "Violet & cyan stardust", C1 = Color3.fromRGB(155, 65, 255), C2 = Color3.fromRGB(34, 211, 238), CoreColor = Color3.fromRGB(192, 132, 252), Light = true },
		{ Id = "Frost", Name = "Frostbite Aura", Desc = "Glacial blue shimmer", C1 = Color3.fromRGB(56, 189, 248), C2 = Color3.fromRGB(125, 211, 252), CoreColor = Color3.fromRGB(224, 242, 254), Light = true },
		{ Id = "Cyber", Name = "Cyber Neon Aura", Desc = "Mint & magenta pulses", C1 = Color3.fromRGB(52, 211, 153), C2 = Color3.fromRGB(236, 72, 153), CoreColor = Color3.fromRGB(110, 231, 183), Light = true },
		{ Id = "Void", Name = "Abyssal Void Aura", Desc = "Deep midnight core & neon crimson-violet rim", C1 = Color3.fromRGB(55, 20, 95), C2 = Color3.fromRGB(244, 63, 94), CoreColor = Color3.fromRGB(192, 38, 211), Light = true }
	}

	for _, a in ipairs(list) do
		A.controllers["Aura_" .. a.Id] = ctx.TrackToggle(ctx.Toggle(page, a.Name, a.Desc, a.C1, function(state)
			SetAura(a, state)
		end))
	end

	A.controllers.Orbit = ctx.TrackToggle(ctx.Toggle(page, "Tri-Orb Halo", "Three orbs orbiting you", Theme.AccentAlt, function(state)
		A.orbitEnabled = state
		A.SyncOrbs()
	end))

	A.controllers.Trail = ctx.TrackToggle(ctx.Toggle(page, "Neon Speed Trail", "Ribbon trail while moving", Theme.Accent, function(state)
		A.trailEnabled = state
		SyncTrail()
	end))

	return A
end

-- ==================== MOVEMENT TAB ====================

local function BuildMovementTab(ctx, hud)
	local page = ctx.AddTab("Movement")
	local M = { speedOn = false, speedVal = 36, jumpPowerOn = false, jumpPowerVal = 80, noclip = false, flyOn = false, flySpeed = 60 }
	M.flyConn = nil
	M.flyBV = nil
	M.flyBG = nil
	M.jumpConn = nil

	local function CleanRootMovers()
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then
			for _, obj in ipairs(root:GetChildren()) do
				if obj:IsA("BodyVelocity") or obj:IsA("BodyGyro") or obj:IsA("LinearVelocity") or obj:IsA("AlignOrientation") then
					obj:Destroy()
				end
			end
		end
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.PlatformStand = false end
	end
	M.CleanRootMovers = CleanRootMovers

	function M.Recover()
		M.flyOn = false
		if M.flyConn then
			M.flyConn:Disconnect()
			M.flyConn = nil
		end
		M.flyBV = nil
		M.flyBG = nil
		CleanRootMovers()
		local cam = GetCamera()
		if cam then
			cam.CameraType = Enum.CameraType.Custom
			local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then cam.CameraSubject = hum end
		end
	end

	M.SetFullBright = function(state)
		pcall(function()
			if state then
				Lighting.Brightness = 2
				Lighting.ClockTime = 14
				Lighting.GlobalShadows = false
			end
		end)
	end

	function M.StopFly()
		if M.flyConn then
			M.flyConn:Disconnect()
			M.flyConn = nil
		end
		if M.flyBV then M.flyBV:Destroy() M.flyBV = nil end
		if M.flyBG then M.flyBG:Destroy() M.flyBG = nil end
		CleanRootMovers()
	end

	function M.StartFly()
		M.StopFly()
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not root or not hum then return end

		M.flyBG = Instance.new("BodyGyro")
		M.flyBG.P = 45000
		M.flyBG.MaxTorque = Vector3.new(1e7, 1e7, 1e7)
		M.flyBG.Parent = root

		M.flyBV = Instance.new("BodyVelocity")
		M.flyBV.MaxForce = Vector3.new(1e7, 1e7, 1e7)
		M.flyBV.Velocity = Vector3.zero
		M.flyBV.Parent = root

		M.flyConn = RunService.RenderStepped:Connect(function()
			if not M.flyOn or not root.Parent or not hum.Parent then
				M.StopFly()
				return
			end
			local cam = GetCamera()
			local camCF = cam and cam.CFrame or CFrame.identity
			local moveDir = hum.MoveDirection
			local vertical = 0
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vertical += 1 end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vertical -= 1 end
			local v = (camCF.LookVector * (moveDir:Dot(camCF.LookVector)) + camCF.RightVector * (moveDir:Dot(camCF.RightVector)) + Vector3.new(0, vertical, 0))
			if v.Magnitude > 1 then v = v.Unit end
			M.flyBV.Velocity = v * M.flySpeed
			local lookFlat = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
			if lookFlat.Magnitude > 0.01 then
				M.flyBG.CFrame = CFrame.lookAt(root.Position, root.Position + lookFlat.Unit)
			end
		end)
	end

	ctx.Section(page, "Character & Camera")

	ctx.TrackToggle(ctx.Toggle(page, "Speed Boost", "Override WalkSpeed", Theme.Green, function(state)
		M.speedOn = state
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = state and M.speedVal or 16 end
	end))

	ctx.Slider(page, "WalkSpeed", 16, 150, 36, " ws", function(v) M.speedVal = v end)

	ctx.TrackToggle(ctx.Toggle(page, "High Jump", "Override JumpPower", Theme.AccentAlt, function(state)
		M.jumpPowerOn = state
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.UseJumpPower = true
			hum.JumpPower = state and M.jumpPowerVal or 50
		end
	end))

	ctx.Slider(page, "JumpPower", 50, 220, 80, " jp", function(v) M.jumpPowerVal = v end)

	ctx.TrackToggle(ctx.Toggle(page, "Infinite Jump", "Jump in mid-air", Theme.Accent, function(state)
		if state then
			if M.jumpConn then M.jumpConn:Disconnect() end
			M.jumpConn = UserInputService.JumpRequest:Connect(function()
				local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
			end)
		elseif M.jumpConn then
			M.jumpConn:Disconnect()
			M.jumpConn = nil
		end
	end))

	M.flyToggle = ctx.TrackToggle(ctx.Toggle(page, "Flight Mode", "Hover and fly", Theme.Amber, function(state)
		M.flyOn = state
		if M.flyOn then M.StartFly() else M.StopFly() end
	end))

	ctx.Slider(page, "Flight Speed", 20, 200, 60, " spd", function(v) M.flySpeed = v end)

	ctx.TrackToggle(ctx.Toggle(page, "NoClip", "Walk through walls", Theme.Red, function(state)
		M.noclip = state
	end))

	ctx.TrackToggle(ctx.Toggle(page, "FullBright", "Boosts lighting", Theme.Amber, function(state)
		M.SetFullBright(state)
	end))

	M.fovCam = ctx.Slider(page, "Camera Field of View", 70, 120, 70, "°", function(v)
		local cam = GetCamera()
		if cam then cam.FieldOfView = v end
	end)

	ctx.Action(page, "Fix Ground / Camera", "Unsticks camera and clears forces", "Fix Now", Theme.Green, function()
		if M.flyToggle then M.flyToggle.Set(false, true) end
		M.Recover()
	end)

	return M
end

-- ==================== MUSIC TAB ====================

local function BuildMusicTab(ctx)
	local page = ctx.AddTab("Music")

	ctx.Section(page, "Audio Player")

	local ModSound = Instance.new("Sound")
	ModSound.Name = "TOK3RHubMusicSound"
	ModSound.Volume = 0.45
	ModSound.Looped = true
	ModSound.Parent = SoundService

	local tracks = {
		{ Title = "Babydoll", Artist = "Dominic Fike", Id = "127012181396114", Skip = false },
		{ Title = "Kiss Me Again", Artist = "Roblox Audio", Id = "136303346026290", Skip = false },
		{ Title = "BrooklynBloodPop! x Vacation Bible", Artist = "SyKo Mashup", Id = "96414211708215", Skip = false },
		{ Title = "I Don't Want That Many Friends In The First Place", Artist = "Roblox Audio", Id = "133234872285639", Skip = false },
		{ Title = "Resonance", Artist = "Home / Synth", Id = "103790587009828", Skip = false },
		{ Title = "Memory Reboot", Artist = "VOJ x Narvent", Id = "105158334993991", Skip = false },
		{ Title = "Stereo Love", Artist = "Edward Maya", Id = "83491169165872", Skip = false },
		{ Title = "Phonk't Out", Artist = "Roblox Audio", Id = "14145625743", Skip = false }
	}

	local idx = 1

	local nowCard = Instance.new("Frame")
	nowCard.Size = UDim2.new(1, 0, 0, 48)
	nowCard.BackgroundColor3 = Theme.Card
	nowCard.BorderSizePixel = 0
	nowCard.Parent = page
	Corner(nowCard, 8)
	ctx.RegisterSurface(nowCard, "Card", 0)

	local nowTitle = Instance.new("TextLabel")
	nowTitle.Size = UDim2.new(1, -20, 0, 18)
	nowTitle.Position = UDim2.new(0, 10, 0, 6)
	nowTitle.BackgroundTransparency = 1
	nowTitle.Font = Enum.Font.GothamBold
	nowTitle.Text = "#1 Babydoll"
	nowTitle.TextColor3 = Theme.Text
	nowTitle.TextSize = 11
	nowTitle.TextXAlignment = Enum.TextXAlignment.Left
	nowTitle.Parent = nowCard

	local nowMeta = Instance.new("TextLabel")
	nowMeta.Size = UDim2.new(1, -20, 0, 14)
	nowMeta.Position = UDim2.new(0, 10, 0, 25)
	nowMeta.BackgroundTransparency = 1
	nowMeta.Font = Enum.Font.Gotham
	nowMeta.Text = "Stopped"
	nowMeta.TextColor3 = Theme.Subtext
	nowMeta.TextSize = 9
	nowMeta.TextXAlignment = Enum.TextXAlignment.Left
	nowMeta.Parent = nowCard

	local idCard = Instance.new("Frame")
	idCard.Size = UDim2.new(1, 0, 0, 40)
	idCard.BackgroundColor3 = Theme.Card
	idCard.BorderSizePixel = 0
	idCard.Parent = page
	Corner(idCard, 8)
	ctx.RegisterSurface(idCard, "Card", 0)

	local idBox = Instance.new("TextBox")
	idBox.Size = UDim2.new(1, -20, 1, -8)
	idBox.Position = UDim2.new(0, 10, 0, 4)
	idBox.BackgroundColor3 = Theme.Sidebar
	idBox.BorderSizePixel = 0
	idBox.Font = Enum.Font.Code
	idBox.PlaceholderText = "Custom Roblox Sound ID..."
	idBox.PlaceholderColor3 = Theme.Muted
	idBox.Text = ""
	idBox.TextColor3 = Theme.AccentAlt
	idBox.TextSize = 10
	idBox.TextXAlignment = Enum.TextXAlignment.Left
	idBox.ClearTextOnFocus = false
	idBox.ZIndex = 2
	idBox.Parent = idCard
	Corner(idBox, 6)

	local function ActiveId()
		local cleaned = idBox.Text:gsub("%D", "")
		if cleaned ~= "" then return cleaned end
		local tr = tracks[idx]
		return tr and tr.Id or ""
	end

	local function RefreshNow(note)
		local tr = tracks[idx] or tracks[1]
		local aid = ActiveId()
		nowTitle.Text = string.format("#%d %s%s", idx, tr.Title, tr.Skip and " [SKIP]" or "")
		nowMeta.Text = string.format("%s • ID: %s • %s", tr.Artist, aid, note or "Stopped")
	end

	local function Play()
		local aid = ActiveId()
		if aid == "" then return end
		ModSound.SoundId = "rbxassetid://" .. aid
		task.spawn(function() pcall(function() ModSound:Play() end) end)
		RefreshNow("Playing")
	end

	local function Step(delta)
		local total = #tracks
		local i = idx
		for _ = 1, total do
			i = ((i - 1 + delta) % total) + 1
			if not tracks[i].Skip then
				idx = i
				idBox.Text = ""
				if ModSound.IsPlaying then Play() else RefreshNow("Selected") end
				return
			end
		end
	end

	ctx.Action(page, "Play / Stop", "Toggle playback", "Play / Stop", Theme.Green, function()
		if ModSound.IsPlaying then
			ModSound:Stop()
			RefreshNow("Stopped")
		else
			Play()
		end
	end)

	ctx.Action(page, "Next Track", "Skips tracks marked SKIP", "Next", Theme.AccentAlt, function() Step(1) end)
	ctx.Action(page, "Previous Track", "Steps backward past SKIP", "Prev", Theme.Accent, function() Step(-1) end)

	ctx.Action(page, "Play All / Reset Skips", "Sets every song back to PLAY", "Play All", Theme.Green, function()
		for _, tr in ipairs(tracks) do
			tr.Skip = false
			if tr.Btn then
				tr.Btn.Text = "PLAY"
				tr.Btn.BackgroundColor3 = Theme.Green
			end
		end
		RefreshNow("All tracks set to PLAY")
	end)

	ctx.Slider(page, "Music Volume", 0, 100, 45, "%", function(val) ModSound.Volume = val / 100 end)
	ctx.Slider(page, "Playback Speed", 50, 200, 100, "%", function(val) ModSound.PlaybackSpeed = val / 100 end)

	ctx.TrackToggle(ctx.Toggle(page, "Loop Track", "Repeats current song continuously", Theme.AccentAlt, function(state)
		ModSound.Looped = state
	end)).Set(true, true)

	ctx.Section(page, "Playlist (Play Now or Toggle PLAY/SKIP)")

	for i, tr in ipairs(tracks) do
		local Row = Instance.new("Frame")
		Row.Size = UDim2.new(1, 0, 0, 44)
		Row.BackgroundColor3 = Theme.Card
		Row.BorderSizePixel = 0
		Row.Parent = page
		Corner(Row, 8)
		ctx.TrackedStroke(Row, Theme.Stroke, 1, 0.4, false)
		ctx.RegisterSurface(Row, "Card", 0)

		local Title = Instance.new("TextLabel")
		Title.Size = UDim2.new(1, -156, 0, 16)
		Title.Position = UDim2.new(0, 10, 0, 6)
		Title.BackgroundTransparency = 1
		Title.Font = Enum.Font.GothamMedium
		Title.Text = string.format("%d. %s", i, tr.Title)
		Title.TextColor3 = Theme.Text
		Title.TextSize = 11
		Title.TextXAlignment = Enum.TextXAlignment.Left
		Title.TextTruncate = Enum.TextTruncate.AtEnd
		Title.ZIndex = 2
		Title.Parent = Row

		local Sub = Instance.new("TextLabel")
		Sub.Size = UDim2.new(1, -156, 0, 13)
		Sub.Position = UDim2.new(0, 10, 0, 23)
		Sub.BackgroundTransparency = 1
		Sub.Font = Enum.Font.Gotham
		Sub.Text = string.format("%s (ID: %s)", tr.Artist, tr.Id)
		Sub.TextColor3 = Theme.Subtext
		Sub.TextSize = 9
		Sub.TextXAlignment = Enum.TextXAlignment.Left
		Sub.TextTruncate = Enum.TextTruncate.AtEnd
		Sub.ZIndex = 2
		Sub.Parent = Row

		local SkipBtn = Instance.new("TextButton")
		SkipBtn.Size = UDim2.new(0, 50, 0, 24)
		SkipBtn.Position = UDim2.new(1, -146, 0.5, -12)
		SkipBtn.BackgroundColor3 = Theme.Green
		SkipBtn.BackgroundTransparency = 0.15
		SkipBtn.BorderSizePixel = 0
		SkipBtn.AutoButtonColor = false
		SkipBtn.Font = Enum.Font.GothamBold
		SkipBtn.Text = "PLAY"
		SkipBtn.TextColor3 = Theme.Text
		SkipBtn.TextSize = 9
		SkipBtn.ZIndex = 3
		SkipBtn.Parent = Row
		Corner(SkipBtn, 6)
		FxTouch(SkipBtn)
		tr.Btn = SkipBtn

		local PlayNow = Instance.new("TextButton")
		PlayNow.Size = UDim2.new(0, 82, 0, 24)
		PlayNow.Position = UDim2.new(1, -90, 0.5, -12)
		PlayNow.BackgroundColor3 = Theme.AccentAlt
		PlayNow.BackgroundTransparency = 0.15
		PlayNow.BorderSizePixel = 0
		PlayNow.AutoButtonColor = false
		PlayNow.Font = Enum.Font.GothamBold
		PlayNow.Text = "Play ID"
		PlayNow.TextColor3 = Theme.Text
		PlayNow.TextSize = 10
		PlayNow.ZIndex = 3
		PlayNow.Parent = Row
		Corner(PlayNow, 6)
		FxTouch(PlayNow)

		ctx.Track(SkipBtn.MouseButton1Click:Connect(function()
			tr.Skip = not tr.Skip
			SkipBtn.Text = tr.Skip and "SKIP" or "PLAY"
			SkipBtn.BackgroundColor3 = tr.Skip and Theme.Red or Theme.Green
		end))

		ctx.Track(PlayNow.MouseButton1Click:Connect(function()
			idx = i
			idBox.Text = ""
			Play()
		end))

		ctx.Reg(Row, page, Title.Text, Sub.Text)
	end

	return ModSound
end

-- ==================== CONFIG TAB ====================

local function BuildConfigTab(ctx, M, A)
	local page = ctx.AddTab("Config")
	local refs = ctx.refs

	ctx.Section(page, "Presets")

	ctx.Action(page, "Legit Config", "Soft FOV, wall check on", "Load Legit", Theme.Green, function()
		refs.aimToggle.Set(true, false)
		refs.aimMode.SetOption("Hold Input")
		refs.aimPart.SetOption("Closest")
		refs.fov.Set(110)
		refs.smooth.Set(22)
		refs.wall.Set(true, false)
		refs.espMaster.Set(true, false)
		refs.espTracers.Set(false, false)
		refs.espChams.Set(false, false)
		refs.espColor.SetOption("Accent")
	end)

	ctx.Action(page, "Aggressive Config", "Wide FOV, head lock, full visuals", "Load Rage", Theme.Accent, function()
		refs.aimToggle.Set(true, false)
		refs.aimMode.SetOption("Always On")
		refs.aimPart.SetOption("Head")
		refs.fov.Set(220)
		refs.smooth.Set(60)
		refs.wall.Set(false, false)
		refs.espMaster.Set(true, false)
		refs.espTracers.Set(true, false)
		refs.espChams.Set(true, false)
		refs.espColor.SetOption("Health")
	end)

	ctx.Action(page, "Reset All", "Turns off every toggle", "Reset All", Theme.Red, function()
		for _, t in ipairs(ctx.toggles) do t.Set(false, false) end
		for _, ctrl in pairs(A.controllers) do ctrl.Set(false, false) end
		M.fovCam.Set(70)
		M.Recover()
	end)

	return page
end

-- ==================== SETTINGS TAB ====================

local function BuildSettingsTab(ctx, CV, hud, M, A, refs)
	local page = ctx.AddTab("Settings")

	ctx.Section(page, "Theme & Layout")

	local CustomFonts = {
		["Default"] = nil, ["Gotham"] = Enum.Font.Gotham, ["GothamBold"] = Enum.Font.GothamBold,
		["Code"] = Enum.Font.Code, ["SourceSans"] = Enum.Font.SourceSans, ["Arcade"] = Enum.Font.Arcade,
		["SciFi"] = Enum.Font.SciFi, ["FredokaOne"] = Enum.Font.FredokaOne, ["Creepster"] = Enum.Font.Creepster
	}
	local HubFonts = {
		["Gotham"] = Enum.Font.Gotham, ["GothamBold"] = Enum.Font.GothamBold, ["Code"] = Enum.Font.Code,
		["SourceSans"] = Enum.Font.SourceSans, ["Arcade"] = Enum.Font.Arcade, ["SciFi"] = Enum.Font.SciFi,
		["FredokaOne"] = Enum.Font.FredokaOne, ["Creepster"] = Enum.Font.Creepster
	}

	local selectedFontName = "Default"
	local savedFonts = setmetatable({}, { __mode = "k" })
	local playerFontEnabled = false
	local watcher = nil
	local countLbl = nil
	ctx.playerFontEnabled = false

	local function IsOwnGui(obj)
		if ctx.ScreenGui and obj:IsDescendantOf(ctx.ScreenGui) then return true end
		if ctx.EspGui and obj:IsDescendantOf(ctx.EspGui) then return true end
		return false
	end

	local function ApplyFontToTextObject(obj, chosenFont)
		if not obj or not obj.Parent then return end
		if not (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then return end

		if chosenFont then
			local rec = savedFonts[obj]
			if rec == nil then
				rec = { Font = obj.Font, Face = nil }
				pcall(function() rec.Face = obj.FontFace end)
				savedFonts[obj] = rec
			end
			pcall(function() obj.Font = chosenFont end)
		else
			local rec = savedFonts[obj]
			if rec then
				pcall(function() obj.Font = rec.Font end)
				if rec.Face then
					pcall(function() obj.FontFace = rec.Face end)
				end
			end
		end
	end

	local function GameGui()
		return LocalPlayer:FindFirstChildOfClass("PlayerGui")
	end

	local function ApplyPlayerSideFont()
		local pg = GameGui()
		if not pg then return end
		local chosenFont = playerFontEnabled and CustomFonts[selectedFontName] or nil
		local n = 0
		for _, desc in ipairs(pg:GetDescendants()) do
			if not IsOwnGui(desc) then
				ApplyFontToTextObject(desc, chosenFont)
				n += 1
			end
		end
		if countLbl then
			if chosenFont then
				countLbl.Text = string.format("Applied to %d game objects", n)
				countLbl.TextColor3 = Theme.Green
			else
				countLbl.Text = string.format("Restored %d game objects", n)
				countLbl.TextColor3 = Theme.Subtext
			end
		end
	end
	ctx.ApplyPlayerFont = ApplyPlayerSideFont

	local function SyncWatcher()
		if watcher then
			watcher:Disconnect()
			watcher = nil
		end
		local pg = GameGui()
		if playerFontEnabled and pg and CustomFonts[selectedFontName] then
			local chosenFont = CustomFonts[selectedFontName]
			watcher = pg.DescendantAdded:Connect(function(desc)
				if IsOwnGui(desc) then return end
				ApplyFontToTextObject(desc, chosenFont)
			end)
		end
		ApplyPlayerSideFont()
	end
	ctx.SyncFontWatcher = SyncWatcher

	local function ApplyHubFont(fontName)
		local chosen = HubFonts[fontName]
		if not chosen then return end
		for _, desc in ipairs(ctx.ScreenGui:GetDescendants()) do
			if desc:IsA("TextLabel") or desc:IsA("TextButton") or desc:IsA("TextBox") then
				pcall(function() desc.Font = chosen end)
			end
		end
	end

	local function RefreshSurfacesAndOpacity()
		for _, entry in ipairs(ctx.surfaceFrames) do
			local fr = entry.Frame
			if fr and fr.Parent then
				if entry.Kind == "Window" then
					fr.BackgroundColor3 = Theme.Window
				elseif entry.Kind == "Sidebar" then
					fr.BackgroundColor3 = Theme.Sidebar
				elseif entry.Kind == "Card" then
					fr.BackgroundColor3 = Theme.Card
				end
				fr.BackgroundTransparency = math.clamp((entry.BaseTrans or 0) + ctx.alpha, 0, 0.85)
			end
		end
		ctx.SideDivider.BackgroundColor3 = Theme.Stroke
		for _, st in ipairs(ctx.borderStrokes) do
			if st and st.Parent then st.Color = Theme.Stroke end
		end
		if ctx.currentPage then ctx.Switch(ctx.currentPage) end
	end

	local function ApplyCornerRadius(px)
		currentCornerRadius = math.clamp(tonumber(px) or 8, 0, 18)
		for _, item in ipairs(trackedCorners) do
			if item.Corner and item.Corner.Parent then
				item.Corner.CornerRadius = UDim.new(0, math.clamp(math.floor((item.Base / 8) * currentCornerRadius + 0.5), 0, 20))
			end
		end
	end

	local function ApplyPalette(paletteName)
		local p = Palettes[paletteName]
		if not p then return end
		Theme.Accent = p.Accent
		Theme.AccentAlt = p.Alt
		for _, s in ipairs(ctx.accentStrokes) do
			if s and s.Parent then s.Color = Theme.Accent end
		end
		for _, f in ipairs(ctx.accentFills) do
			if f and f.Parent then f.BackgroundColor3 = Theme.Accent end
		end
		for _, t in ipairs(ctx.toggles) do t.RefreshColor() end
		ctx.MainRim.Color = Theme.Accent
		ctx.HeaderLine.BackgroundColor3 = Theme.Accent
		hud.FovRingStroke.Color = Theme.AccentAlt
		hud.AimStroke.Color = Theme.AccentAlt
		A.Refresh()
	end

	local function ApplySurfacePreset(presetName)
		local sp = SurfacePresets[presetName]
		if not sp then return end
		Theme.Window = sp.Window
		Theme.Sidebar = sp.Sidebar
		Theme.Card = sp.Card
		Theme.CardHover = sp.CardHover
		Theme.Stroke = sp.Stroke
		Theme.SwitchOff = sp.SwitchOff
		RefreshSurfacesAndOpacity()
		for _, t in ipairs(ctx.toggles) do t.RefreshColor() end
	end

	ctx.Cycle(page, "Accent Theme", "Menu highlight palette", { "Ultraviolet", "Crimson", "Emerald", "Gold" }, 1, function(val)
		ApplyPalette(val)
	end)

	ctx.Cycle(page, "Surface Style", "Window and card tones", { "Midnight", "Obsidian", "Carbon", "Abyss" }, 1, function(val)
		ApplySurfacePreset(val)
	end)

	ctx.Slider(page, "Corner Roundness", 0, 18, 8, " px", function(val) ApplyCornerRadius(val) end)

	ctx.Slider(page, "UI Transparency", 0, 65, 0, "%", function(val)
		ctx.alpha = val / 100
		RefreshSurfacesAndOpacity()
	end)

	ctx.Cycle(page, "Hub Font", "Font inside TOK3R", { "Gotham", "GothamBold", "Code", "SourceSans", "Arcade", "SciFi" }, 1, function(val)
		ApplyHubFont(val)
	end)

	ctx.Section(page, "Player Fonts & Buttons")

	ctx.Cycle(page, "Player Font", "Font forced onto the game's own UI", { "Default", "Gotham", "GothamBold", "Code", "SourceSans", "Arcade", "SciFi", "FredokaOne", "Creepster" }, 1, function(val)
		selectedFontName = val
		if playerFontEnabled then SyncWatcher() end
	end)

	local fontCtrl = ctx.TrackToggle(ctx.Toggle(page, "Player-Side Font Changer", "Applies the player font to every game menu", Theme.AccentAlt, function(state)
		playerFontEnabled = state
		ctx.playerFontEnabled = state
		SyncWatcher()
	end))

	ctx.Action(page, "Re-Apply Game Fonts", "Re-runs the font pass on game UI right now", "Re-Apply", Theme.Green, function()
		if not playerFontEnabled then
			fontCtrl.Set(true, true)
			playerFontEnabled = true
			ctx.playerFontEnabled = true
			SyncWatcher()
		else
			ApplyPlayerSideFont()
		end
	end)

	ctx.Action(page, "Restore Game Fonts", "Puts every game label back to normal", "Restore", Theme.Amber, function()
		playerFontEnabled = false
		ctx.playerFontEnabled = false
		fontCtrl.Set(false, true)
		SyncWatcher()
	end)

	local statusCard = Instance.new("Frame")
	statusCard.Size = UDim2.new(1, 0, 0, 26)
	statusCard.BackgroundColor3 = Theme.Card
	statusCard.BorderSizePixel = 0
	statusCard.Parent = page
	Corner(statusCard, 8)
	ctx.RegisterSurface(statusCard, "Card", 0)

	countLbl = Instance.new("TextLabel")
	countLbl.Size = UDim2.new(1, -16, 1, 0)
	countLbl.Position = UDim2.new(0, 8, 0, 0)
	countLbl.BackgroundTransparency = 1
	countLbl.Font = Enum.Font.Code
	countLbl.Text = "Pick a font, then switch the changer on"
	countLbl.TextColor3 = Theme.Subtext
	countLbl.TextSize = 9
	countLbl.TextXAlignment = Enum.TextXAlignment.Left
	countLbl.TextTruncate = Enum.TextTruncate.AtEnd
	countLbl.Parent = statusCard

	ctx.TrackToggle(ctx.Toggle(page, "Floating [T] Menu Button", "Draggable open/close button", Theme.Accent, function(state)
		hud.FloatBtn.Visible = state
	end)).Set(true, true)

	ctx.TrackToggle(ctx.Toggle(page, "On-Screen Aim Button", "Hold-to-lock touch button", Theme.AccentAlt, function(state)
		hud.AimBtn.Visible = state
	end)).Set(UserInputService.TouchEnabled, true)

	ctx.Action(page, "Recover Camera", "Restores camera and clears movers", "Recover", Theme.Amber, function()
		if M.flyToggle then M.flyToggle.Set(false, true) end
		M.Recover()
	end)

	ctx.Track(LocalPlayer.CharacterAdded:Connect(function(char)
		char:WaitForChild("HumanoidRootPart", 5)
		task.wait(0.15)
		M.Recover()
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			if M.speedOn then hum.WalkSpeed = M.speedVal end
			if M.jumpPowerOn then
				hum.UseJumpPower = true
				hum.JumpPower = M.jumpPowerVal
			end
		end
		if M.flyToggle and M.flyToggle.Get() then
			M.flyOn = true
			M.StartFly()
		end
		A.Refresh()
		if playerFontEnabled then
			task.delay(0.4, ApplyPlayerSideFont)
		end
	end))

	return page
end

-- ==================== COMING SOON TAB ====================

local function BuildComingSoonTab(ctx)
	local page = ctx.AddTab("Coming Soon")
	ctx.Section(page, "In Development")

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 116)
	card.BackgroundColor3 = Theme.Card
	card.BorderSizePixel = 0
	card.Parent = page
	Corner(card, 9)
	ctx.RegisterSurface(card, "Card", 0)
	ctx.TrackedStroke(card, Theme.Stroke, 1, 0.4, false)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -20, 0, 24)
	title.Position = UDim2.new(0, 10, 0, 13)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.Text = "NEW FEATURES COMING SOON"
	title.TextColor3 = Theme.AccentAlt
	title.TextSize = 12
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = card

	local message = Instance.new("TextLabel")
	message.Size = UDim2.new(1, -20, 0, 48)
	message.Position = UDim2.new(0, 10, 0, 43)
	message.BackgroundTransparency = 1
	message.Font = Enum.Font.Gotham
	message.Text = "This section is being worked on. Check back in a future update for new TOK3R HUB features."
	message.TextColor3 = Theme.Subtext
	message.TextSize = 10
	message.TextWrapped = true
	message.TextXAlignment = Enum.TextXAlignment.Left
	message.TextYAlignment = Enum.TextYAlignment.Top
	message.Parent = card

	ctx.Section(page, "Status")
	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(1, 0, 0, 24)
	status.BackgroundTransparency = 1
	status.Font = Enum.Font.Code
	status.Text = "> STATUS: UNDER DEVELOPMENT"
	status.TextColor3 = Theme.Subtext
	status.TextSize = 9
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Parent = page

	return page
end

-- ==================== MAIN ====================

local function Main()
	local ctx = BuildShell()
	if not ctx then return end
	ctx.refs = {}

	local hud = BuildHud(ctx)
	local CV = BuildVisualsCore(ctx, hud)

	BuildCombatTab(ctx, CV, hud)
	BuildVisualsTab(ctx, CV)
	BuildComingSoonTab(ctx)

	local A = nil
	local M = nil
	local ModSound = nil

	if not ctx.lightweight then
		A = BuildAurasTab(ctx)
		M = BuildMovementTab(ctx, hud)
		ModSound = BuildMusicTab(ctx)
		BuildConfigTab(ctx, M, A)
		BuildSettingsTab(ctx, CV, hud, M, A, ctx.refs)
	end

	local HubFX = BuildHubFX({
		ScreenGui = ctx.ScreenGui,
		MainFrame = ctx.MainFrame,
		BrandTitle = ctx.BrandTitle,
		PageTitle = ctx.PageTitle,
		SettingsPage = ctx.pages["Settings"],
		Toggle = ctx.Toggle,
		Slider = ctx.Slider,
		Action = ctx.Action,
		Section = ctx.Section,
		Track = ctx.TrackToggle,
		accentFills = ctx.accentFills
	})

	if M then
		ctx.Track(RunService.Stepped:Connect(function()
			if M.noclip and LocalPlayer.Character then
				for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
					if part:IsA("BasePart") then part.CanCollide = false end
				end
			end
		end))
	end

	ctx.Track(RunService.RenderStepped:Connect(function()
		local cam = GetCamera()
		if not cam then return end

		if M then
			local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				if M.speedOn then hum.WalkSpeed = M.speedVal end
				if M.jumpPowerOn then
					hum.UseJumpPower = true
					hum.JumpPower = M.jumpPowerVal
				end
			end
		end

		CV.SyncFovVisual()
		CV.StepESP()

		if CV.Config.AimEnabled then
			local active = (CV.Config.AimMode == "Always On")
				or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
				or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
				or hud.touchHeld

			if active then
				local part, plr = CV.GetClosestTarget()
				if part and plr then
					CV.SetFovColor(Theme.Green)
					if CV.Config.ShowTargetHud then
						local hp, maxHp = CV.Health(plr.Character)
						hud.TargetHudText.Text = string.format("LOCKED: %s (%d/%d HP)", plr.DisplayName, math.floor(hp), math.floor(maxHp))
						hud.TargetHud.Visible = true
					end
					pcall(function()
						cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, part.Position), math.clamp(CV.Config.AimSmoothness, 0.05, 1))
					end)
				else
					CV.SetFovColor(Theme.AccentAlt)
					hud.TargetHud.Visible = false
				end
			else
				CV.SetFovColor(Theme.AccentAlt)
				hud.TargetHud.Visible = false
			end
		else
			hud.TargetHud.Visible = false
		end
	end))

	local function MakeDraggable(handle, targetObj, onClick)
		local dragging, moved = false, false
		local origin = Vector3.zero
		local objOrigin = UDim2.new()

		ctx.Track(handle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				moved = false
				origin = input.Position
				objOrigin = targetObj.Position
			end
		end))

		ctx.Track(UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local d = input.Position - origin
				if d.Magnitude > 5 then moved = true end
				targetObj.Position = UDim2.new(objOrigin.X.Scale, objOrigin.X.Offset + d.X, objOrigin.Y.Scale, objOrigin.Y.Offset + d.Y)
			end
		end))

		ctx.Track(UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				if dragging and not moved and onClick then onClick() end
				dragging = false
			end
		end))
	end

	MakeDraggable(ctx.Header, ctx.MainFrame, nil)
	MakeDraggable(hud.FloatBtn, hud.FloatBtn, function()
		ctx.MainFrame.Visible = not ctx.MainFrame.Visible
	end)

	local collapsed = false
	local expandedSize = ctx.MainFrame.Size

	ctx.Track(ctx.MinBtn.MouseButton1Click:Connect(function()
		collapsed = not collapsed
		ctx.MinBtn.Text = collapsed and "+" or "-"
		if not collapsed then ctx.Body.Visible = true end
		TweenService:Create(ctx.MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = collapsed and UDim2.new(0, expandedSize.X.Offset, 0, 44) or expandedSize
		}):Play()
		if collapsed then
			task.delay(0.18, function()
				if collapsed and ctx.MainFrame.Parent then ctx.Body.Visible = false end
			end)
		end
	end))

	local closed = false
	local function UnloadHub()
		if closed then return end
		closed = true
		PlayWinnerIsMeCloseSound()
		HubFX.Cleanup()
		for _, c in ipairs(ctx.conns) do pcall(function() c:Disconnect() end) end
		table.clear(ctx.conns)
		if M then
			M.StopFly()
			if M.jumpConn then pcall(function() M.jumpConn:Disconnect() end) end
		end
		CV.Destroy()
		if M then M.Recover() end
		if A then A.ClearOrbs() end
		if ModSound then pcall(function() ModSound:Destroy() end) end
		if ctx.playerFontEnabled then
			ctx.playerFontEnabled = false
			if ctx.ApplyPlayerFont then pcall(ctx.ApplyPlayerFont) end
		end
		local cam = GetCamera()
		if cam then cam.FieldOfView = 70 end
		if ctx.ScreenGui and ctx.ScreenGui.Parent then ctx.ScreenGui:Destroy() end
		if ctx.EspGui and ctx.EspGui.Parent then ctx.EspGui:Destroy() end
	end

	ctx.Track(ctx.CloseBtn.MouseButton1Click:Connect(UnloadHub))

	applyLite = function()
		for _, n in ipairs({ "Auras", "Movement", "Music", "Config" }) do
			if ctx.pages[n] then
				ctx.pages[n]:Destroy()
				ctx.pages[n] = nil
			end
			if ctx.navButtons[n] then
				ctx.navButtons[n].Btn:Destroy()
				ctx.navButtons[n] = nil
			end
			ctx.pageSubtitles[n] = nil
		end
		if A then A.ClearOrbs() end
		if ModSound then pcall(function() ModSound:Destroy() end) end
		ctx.Switch("Combat & Aim")
	end

	ctx.Switch("Combat & Aim")
	print("[TOK3R] hub built OK")
end

local ok, err = xpcall(Main, function(e)
	return tostring(e) .. "\n" .. debug.traceback()
end)

if not ok then
	warn("[TOK3R] BUILD FAILED:\n" .. tostring(err))
	ShowFatal(err)
	return
end

task.delay(0.3, LaunchBootOverlay)
