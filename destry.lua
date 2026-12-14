--[[
	SPECTRUM MOBILE BYPASS
	Upload file ini ke GitHub, lalu loadstring lewat Delta.
]]

local PlayerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local CONFIG = {
	Key = "UGNfmXrWqipHDWPqNGWxKTNhiifrLasg",
	Loader = "https://api.spectrumcheat.com/loader.lua",
>NamaGUI = "SpectrumMobile",
}

local W = {
	Bg = Color3.fromRGB(14,14,20),
	Bg2 = Color3.fromRGB(24,24,33),
	Bg3 = Color3.fromRGB(34,34,46),
	Text = Color3.fromRGB(240,240,248),
	Sub = Color3.fromRGB(155,155,175),
	Ungu = Color3.fromRGB(124,92,255),
	Hijau = Color3.fromRGB(96,225,140),
	Merah = Color3.fromRGB(255,92,110),
}

local function buat(class, props, parent)
	local obj = Instance.new(class)
	for k,v in pairs(props or {}) do
		obj[k] = v
	end
	if parent then
		obj.Parent = parent
	end
	return obj
end

if PlayerGui:FindFirstChild(CONFIG>NamaGUI) then
	PlayerGui[CONFIG>NamaGUI]:Destroy()
end

local GUI = buat("ScreenGui", {
	Name = CONFIG>NamaGUI,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)

local Win = buat("Frame", {
	Position = UDim2.new(0, 20, 0, 80),
	Size = UDim2.new(0, 280, 0, 310),
	BackgroundColor3 = W.Bg,
	BorderSizePixel = 0,
	Active = true,
}, GUI)
buat("UICorner", { CornerRadius = UDim.new(0, 10) }, Win)

local Bar = buat("Frame", {
	Size = UDim2.new(1,0,0,34),
	BackgroundColor3 = W.Bg2,
	BorderSizePixel = 0,
	Active = true,
}, Win)
buat("UICorner", { CornerRadius = UDim.new(0, 10) }, Bar)

buat("TextLabel", {
	Text = "⚡ Spectrum Mobile",
	TextColor3 = W.Text,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	BackgroundTransparency = 1,
	TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.new(0,10,0,0),
	Size = UDim2.new(1,-70,1,0),
}, Bar)

local bKecil = buat("TextButton", {
	Text = "—",
	TextColor3 = W.Text,
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	BackgroundColor3 = W.Bg3,
	BorderSizePixel = 0,
	Position = UDim2.new(1,-34,0,4),
	Size = UDim2.new(0,26,0,26),
}, Bar)
buat("UICorner", { CornerRadius = UDim.new(0,6) }, bKecil)

local bTutup = buat("TextButton", {
	Text = "✕",
	TextColor3 = W.Merah,
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	BackgroundColor3 = W.Bg3,
	BorderSizePixel = 0,
	Position = UDim2.new(1,-64,0,4),
	Size = UDim2.new(0,26,0,26),
}, Bar)
buat("UICorner", { CornerRadius = UDim.new(0,6) }, bTutup)

local Log = buat("TextLabel", {
	Text = "Siap.\nTekan JALANKAN BYPASS.",
	TextColor3 = W.Sub,
	Font = Enum.Font.Code,
	TextSize = 12,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	BackgroundTransparency = 1,
	Position = UDim2.new(0,10,0,42),
	Size = UDim2.new(1,-20,1,-92),
}, Win)

local function tulis(teks)
	Log.Text = teks
end

local function ambil(url)
	local ok, hasil = pcall(function()
		return game:HttpGet(url, true)
	end)
	if ok and type(hasil) == "string" and #hasil > 20 then
		return hasil
	end

	if type(http_request) == "function" then
		local ok2, r = pcall(function()
			return http_request({ Url = url, Method = "GET" })
		end)
		if ok2 and type(r) == "table" and type(r.Body) == "string" then
			return r.Body
		end
	end

	return nil
end

local function cariGUIKey()
	for _, sg in ipairs(PlayerGui:GetChildren()) do
		if sg:IsA("ScreenGui") and sg.Name ~= CONFIG>NamaGUI then
			for _, d in ipairs(sg:GetDescendants()) do
				if d:IsA("TextBox") then
					return sg, d
				end
			end
		end
	end
	return nil, nil
end

local function klikTombolKey()
	for _, sg in ipairs(PlayerGui:GetChildren()) do
		if sg:IsA("ScreenGui") and sg.Name ~= CONFIG>NamaGUI then
			for _, d in ipairs(sg:GetDescendants()) do
				if d:IsA("TextButton") then
					local t = ((d.Text or "") .. " " .. d.Name):lower()
					if t:find("check") or t:find("cek") or t:find("submit") or t:find("confirm") or t:find("redeem") then
						d.MouseButton1Click:Fire()
						return d.Text
					end
				end
			end
		end
	end
	return nil
end

local function isiKey()
	local sg, tb = cariGUIKey()
	if tb then
		pcall(function()
			tb:CaptureFocus()
			tb.Text = CONFIG.Key
			tb.FocusLost:Fire(true)
		end)
		return true
	end
	return false
end

local function jalankan()
	tulis("Mengambil loader...")

	pcall(function()
		_G.Key = CONFIG.Key
		_G.key = CONFIG.Key
		_G.getkey = function() return CONFIG.Key end
		_G.getKey = function() return CONFIG.Key end
	end)

	local isi = ambil(CONFIG.Loader)
	if not isi then
		tulis("Loader gagal diambil.\nCek koneksi atau URL.")
		return
	end

	tulis("Loader terbaca: " .. #isi .. " byte\nMenjalankan...")

	task.spawn(function()
		local fn, err = loadstring(isi, "@SpectrumLoader")
		if fn then
			local ok, e = pcall(fn)
			if not ok then
				tulis("Loader error:\n" .. tostring(e))
			end
		else
			tulis("Loadstring error:\n" .. tostring(err))
		end
	end)

	for i = 1, 80 do
		task.wait(0.8)

		isiKey()

		local tombol = klikTombolKey()
		if tombol then
			tulis("Key terisi.\nTombol diklik: " .. tostring(tombol))
		end

		-- cek kalau GUI key sudah hilang
		local sg, tb = cariGUIKey()
		if not sg then
			tulis("Selesai.\nGUI key sudah hilang.\nCoba cek menu cheat-nya.")
			return
		end
	end

	tulis("Selesai, tapi GUI belum hilang.\nCek manual di layar.")
end

local function kecilkan()
	Win.Visible = false
	Bola.Visible = true
end

local function buka()
	Win.Visible = true
	Bola.Visible = false
end

local Bola = buat("TextButton", {
	Text = "⚡",
	TextColor3 = W.Text,
	Font = Enum.Font.GothamBold,
	TextSize = 18,
	BackgroundColor3 = W.Ungu,
	BorderSizePixel = 0,
	Position = UDim2.new(0, Win.Position.X.Offset, 0, Win.Position.Y.Offset),
	Size = UDim2.new(0, 46, 0, 46),
	Visible = false,
}, GUI)
buat("UICorner", { CornerRadius = UDim.new(1, 0) }, Bola)

local bJalankan = buat("TextButton", {
	Text = "▶  JALANKAN BYPASS",
	TextColor3 = W.Text,
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	BackgroundColor3 = W.Ungu,
	BorderSizePixel = 0,
	Position = UDim2.new(0,10,1,-76),
	Size = UDim2.new(1,-20,0,34),
}, Win)
buat("UICorner", { CornerRadius = UDim.new(0,8) }, bJalankan)

local bIsi = buat("TextButton", {
	Text = "🔑  ISI KEY MANUAL",
	TextColor3 = W.Text,
	Font = Enum.Font.GothamMedium,
	TextSize = 13,
	BackgroundColor3 = W.Bg2,
	BorderSizePixel = 0,
	Position = UDim2.new(0,10,1,-38),
	Size = UDim2.new(1,-20,0,30),
}, Win)
buat("UICorner", { CornerRadius = UDim.new(0,8) }, bIsi)

bJalankan.MouseButton1Click:Connect(jalankan)
bIsi.MouseButton1Click:Connect(function()
	if isiKey() then
		tulis("Key sudah dimasukkan ke textbox.")
	else
		tulis("Belum ada GUI/key textbox yang terlihat.")
	end
end)

bKecil.MouseButton1Click:Connect(kecilkan)
Bola.MouseButton1Click:Connect(buka)
bTutup.MouseButton1Click:Connect(function()
	GUI:Destroy()
end)

-- geser jendela
local dragging, dragStart, startPos
Bar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = Win.Position
	end
end)

UIS.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		Win.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

-- geser bola kecil
local draggingBall, ballStart, ballPos
Bola.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingBall = true
		ballStart = input.Position
		ballPos = Bola.Position
	end
end)

UIS.InputChanged:Connect(function(input)
	if draggingBall and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - ballStart
		Bola.Position = UDim2.new(
			ballPos.X.Scale,
			ballPos.X.Offset + delta.X,
			ballPos.Y.Scale,
			ballPos.Y.Offset + delta.Y
		)
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingBall = false
	end
end)