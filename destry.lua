--[[
	SPECTRUM MOBILE - BYPASS LOADER (versi perbaikan)

	CARA PAKAI
	1. Simpan file ini sebagai: SpectrumMobile.lua
	2. Upload ke GitHub (repo harus PUBLIC)
	3. Di GitHub buka file itu -> klik "Raw" -> copy URL-nya
	   (wajib berawalan https://raw.githubusercontent.com/...)
	4. Di Delta jalankan:
	   loadstring(game:HttpGet("https://raw.githubusercontent.com/USER/REPO/main/SpectrumMobile.lua"))()
]]

local Players   = game:GetService("Players")
local UserInput = game:GetService("UserInputService")

local player    = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")

-- ==================== KONFIGURASI ====================
local CONFIG = {
	Key        = "UGNfmXrWqipHDWPqNGWxKTNhiifrLasg",
	Loader     = "https://api.spectrumcheat.com/loader.lua",
	Name       = "SpectrumMobile",
	WaktuBatas = 45,   -- detik maksimal menunggu GUI key
	JedaKlik   = 1.5,  -- jeda antar klik tombol submit
}

local WARNA = {
	Bg    = Color3.fromRGB(14, 14, 20),
	Bg2   = Color3.fromRGB(24, 24, 33),
	Bg3   = Color3.fromRGB(34, 34, 46),
	Text  = Color3.fromRGB(240, 240, 248),
	Sub   = Color3.fromRGB(155, 155, 175),
	Ungu  = Color3.fromRGB(124, 92, 255),
	Hijau = Color3.fromRGB(96, 225, 140),
	Merah = Color3.fromRGB(255, 92, 110),
}

-- ==================== UTIL ====================
local function buat(kelas, props, parent)
	local obj = Instance.new(kelas)
	for k, v in pairs(props or {}) do
		obj[k] = v
	end
	if parent then
		obj.Parent = parent
	end
	return obj
end

-- Ambil isi file .lua dari URL. Bedakan "gagal koneksi" vs "salah link".
local function ambilIsi(url)
	if type(url) ~= "string" or #url < 8 then
		return nil, "URL loader kosong / salah."
	end

	local teks, e = pcall(function()
		teks = game:HttpGet(url, true)
	end)

	if teks ~= nil and type(teks) == "string" then
		local kepala = teks:sub(1, 400):lower()
		if kepala:find("<!doctype") or kepala:find("<html") then
			return nil, "URL membalas HTML, bukan file .lua.\nPakai link RAW, dan pastikan repo PUBLIC."
		end
		if kepala:find("404") then
			return nil, "404 dari GitHub: cek username / nama repo / nama branch, atau repo privat."
		end
		if #teks > 20 then
			return teks
		end
	end

	-- fallback executor yang pakai http_request
	if type(http_request) == "function" then
		local ok2, r = pcall(function()
			return http_request({ Url = url, Method = "GET" })
		end)
		if ok2 and type(r) == "table" and type(r.Body) == "string" and #r.Body > 20 then
			return r.Body
		end
	end

	return nil, "HttpGet gagal: " .. tostring(e)
end

-- ==================== GUI ====================
local lama = PlayerGui:FindFirstChild(CONFIG.Name)
if lama then lama:Destroy() end

local GUI = buat("ScreenGui", {
	Name            = CONFIG.Name,
	ResetOnSpawn    = false,
	ZIndexBehavior  = Enum.ZIndexBehavior.Sibling,
	DisplayOrder    = 1000,
}, PlayerGui)

local Win = buat("Frame", {
	Position          = UDim2.new(0, 16, 0, 90),
	Size              = UDim2.new(0, 300, 0, 344),
	BackgroundColor3 = WARNA.Bg,
	BorderSizePixel   = 0,
	Active            = true,
	Draggable         = false,
}, GUI)
buat("UICorner", { CornerRadius = UDim.new(0, 10) }, Win)

local Bar = buat("Frame", {
	Size              = UDim2.new(1, 0, 0, 34),
	BackgroundColor3  = WARNA.Bg2,
	BorderSizePixel   = 0,
	Active            = true,
}, Win)
buat("UICorner", { CornerRadius = UDim.new(0, 10) }, Bar)

buat("TextLabel", {
	Text               = "SPECTRUM MOBILE",
	TextColor3         = WARNA.Text,
	Font               = Enum.Font.GothamBold,
	TextSize           = 14,
	BackgroundTransparency = 1,
	TextXAlignment     = Enum.TextXAlignment.Left,
	Position           = UDim2.new(0, 10, 0, 0),
	Size               = UDim2.new(1, -70, 1, 0),
}, Bar)

local bKecil = buat("TextButton", {
	Text               = "-",
	TextColor3         = WARNA.Text,
	Font               = Enum.Font.GothamBold,
	TextSize           = 18,
	BackgroundColor3   = WARNA.Bg3,
	BorderSizePixel    = 0,
	Position           = UDim2.new(1, -34, 0, 4),
	Size               = UDim2.new(0, 26, 0, 26),
}, Bar)
buat("UICorner", { CornerRadius = UDim.new(0, 6) }, bKecil)

local bTutup = buat("TextButton", {
	Text               = "X",
	TextColor3         = WARNA.Merah,
	Font               = Enum.Font.GothamBold,
	TextSize           = 15,
	BackgroundColor3   = WARNA.Bg3,
	BorderSizePixel    = 0,
	Position           = UDim2.new(1, -64, 0, 4),
	Size               = UDim2.new(0, 26, 0, 26),
}, Bar)
buat("UICorner", { CornerRadius = UDim.new(0, 6) }, bTutup)

local Log = buat("TextLabel", {
	Text               = "Siap. Tekan JALANKAN BYPASS.",
	TextColor3         = WARNA.Sub,
	Font               = Enum.Font.Code,
	TextSize           = 12,
	TextWrapped        = true,
	TextXAlignment     = Enum.TextXAlignment.Left,
	TextYAlignment     = Enum.TextYAlignment.Top,
	BackgroundTransparency = 1,
	Position           = UDim2.new(0, 10, 0, 40),
	Size               = UDim2.new(1, -20, 1, -118),
}, Win)

-- ==================== LOG ====================
local histori = {}

local function tulis(teks)
	histori[#histori + 1] = tostring(teks)
	while #histori > 3 do
		table.remove(histori, 1)
	end
	pcall(function()
		Log.Text = table.concat(histori, "\n\n")
	end)
end

-- ==================== DETEKSI GUI KUNCI ====================
-- Scanner PlayerGui DAN CoreGui, karena tiap executor taruh GUI-nya beda.
local function semuaScreenGui()
	local hasil = {}
	local roots = { PlayerGui }

	local okCG, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCG and typeof(coreGui) == "Instance" then
		roots[#roots + 1] = coreGui
	end

	for _, root in ipairs(roots) do
		local ok, list = pcall(function()
			return root:GetChildren()
		end)
		if ok and type(list) == "table" then
			for _, sg in ipairs(list) do
				if typeof(sg) == "Instance" and sg:IsA("ScreenGui")
					and sg.Name ~= CONFIG.Name and sg.Enabled then
					hasil[#hasil + 1] = sg
				end
			end
		end
	end
	return hasil
end

local function cariKeyBox()
	for _, sg in ipairs(semuaScreenGui()) do
		local ok, kids = pcall(function()
			return sg:GetDescendants()
		end)
		if ok and type(kids) == "table" then
			for _, d in ipairs(kids) do
				if d:IsA("TextBox") and d.Visible then
					return sg, d
				end
			end
		end
	end
	return nil, nil
end

local KATA_MASUK = {
	"check", "cek", "submit", "confirm", "redeem", "verify",
	"continue", "lanjut", "proceed", "getkey", "get key", "ok",
}
local KATA_BUANG = { "close", "tutup", "minimize", "info", "discord", "copy" }

local function cariTombolSubmit()
	for _, sg in ipairs(semuaScreenGui()) do
		local ok, kids = pcall(function()
			return sg:GetDescendants()
		end)
		if ok and type(kids) == "table" then
			for _, d in ipairs(kids) do
				if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible then
					local teks = d:IsA("TextButton") and tostring(d.Text) or ""
					local t = (tostring(d.Name) .. " " .. teks):lower()

					local buang = false
					for _, k in ipairs(KATA_BUANG) do
						if t:find(k, 1, true) then buang = true break end
					end

					if not buang then
						for _, k in ipairs(KATA_MASUK) do
							if t:find(k, 1, true) then
								return d, sg
							end
						end
					end
				end
			end
		end
	end
	return nil, nil
end

local function isiKey()
	local sg, tb = cariKeyBox()
	if not tb then
		return false, nil
	end
	-- CaptureFocus dibungkus sendiri supaya gagal-nya tidak membatalkan pengisian teks
	pcall(function() tb:CaptureFocus() end)
	local okSet = pcall(function()
		tb.Text = CONFIG.Key
	end)
	pcall(function() tb:CaptureFocus() end)
	pcall(function() tb.FocusLost:Fire(true) end) -- beberapa executor tak punya :Fire, aman
	return okSet, sg
end

-- ==================== EKSEKUSI ====================
local function jalankan()
	histori = {}
	tulis("Menyiapkan loader...")

	-- some loaders baca key dari _G dengan nama beda-beda
	pcall(function()
		_G.Key       = CONFIG.Key
		_G.key       = CONFIG.Key
		_G.KeyInput  = CONFIG.Key
		_G.getkey    = function() return CONFIG.Key end
		_G.getKey    = function() return CONFIG.Key end
		_G.get_key   = function() return CONFIG.Key end
	end)

	local isi, err = ambilIsi(CONFIG.Loader)
	if not isi then
		tulis("Loader gagal diambil.\n" .. tostring(err))
		return
	end

	tulis("Loader OK (" .. #isi .. " byte).\nMenjalankan...")

	local fn, eLoad = loadstring(isi, "@SpectrumLoader")
	if not fn then
		tulis("Loadstring error:\n" .. tostring(eLoad))
		return
	end

	task.spawn(function()
		local okRun, eRun = pcall(fn)
		if not okRun then
			tulis("Loader error:\n" .. tostring(eRun))
		end
	end)

	-- pemantau: isi key, klik submit, tahu kapan selesai
	task.spawn(function()
		local pernahAdaKey   = false
		local klikTerakhir   = 0
		local batas          = tick() + CONFIG.WaktuBatas

		while tick() < batas and GUI.Parent do
			task.wait(0.5)

			local sg, tb = cariKeyBox()

			if tb then
				if not pernahAdaKey then
					pernahAdaKey = true
					tulis("GUI key ketemu (" .. sg.Name .. ").\nMengisi key...")
				end

				if tb.Text ~= CONFIG.Key then
					local okSet = isiKey()
					if not okSet then
						tulis("Gagal menulis ke textbox.")
					end
				end

				if tick() - klikTerakhir > CONFIG.JedaKlik then
					local btn = cariTombolSubmit()
					if btn then
						klikTerakhir = tick()
						pcall(function() btn.MouseButton1Click:Fire() end)
						tulis("Submit diklik (" .. tostring(btn.Name) .. ").")
					end
				end

			elseif pernahAdaKey then
				tulis("Selesai. GUI key sudah hilang.\nBuka menu cheat-nya sekarang.")
				return
			end
		end

		if not pernahAdaKey then
			tulis("GUI key tidak muncul sama sekali.\nTekan CEK GUI untuk diagnostic.")
		else
			tulis("Waktu habis. Cek manual di layar.")
		end
	end)
end

local function laporanGUI()
	local daftar = semuaScreenGui()
	if #daftar == 0 then
		tulis("Tidak ada ScreenGui lain.\nLoader belum bikin GUI.")
		return
	end
	local baris = {}
	for _, sg in ipairs(daftar) do
		local nTB, nBTN = 0, 0
		pcall(function()
			for _, d in ipairs(sg:GetDescendants()) do
				if d:IsA("TextBox") then nTB = nTB + 1
				elseif d:IsA("TextButton") then nBTN = nBTN + 1 end
			end
		end)
		baris[#baris + 1] = sg.Name .. " [TB:" .. nTB .. " BTN:" .. nBTN .. "]"
	end
	tulis("GUI terdeteksi:\n- " .. table.concat(baris, "\n- "))
end

-- ==================== TOMBOL ====================
local bJalankan = buat("TextButton", {
	Text               = "JALANKAN BYPASS",
	TextColor3         = WARNA.Text,
	Font               = Enum.Font.GothamBold,
	TextSize           = 14,
	BackgroundColor3   = WARNA.Ungu,
	BorderSizePixel    = 0,
	Position           = UDim2.new(0, 10, 1, -100),
	Size               = UDim2.new(1, -20, 0, 32),
}, Win)
buat("UICorner", { CornerRadius = UDim.new(0, 8) }, bJalankan)

local bIsi = buat("TextButton", {
	Text               = "ISI KEY MANUAL",
	TextColor3         = WARNA.Text,
	Font               = Enum.Font.GothamMedium,
	TextSize           = 13,
	BackgroundColor3   = WARNA.Bg2,
	BorderSizePixel    = 0,
	Position           = UDim2.new(0, 10, 1, -64),
	Size               = UDim2.new(1, -20, 0, 28),
}, Win)
buat("UICorner", { CornerRadius = UDim.new(0, 8) }, bIsi)

local bCek = buat("TextButton", {
	Text               = "CEK GUI",
	TextColor3         = WARNA.Sub,
	Font               = Enum.Font.GothamMedium,
	TextSize           = 13,
	BackgroundColor3   = WARNA.Bg2,
	BorderSizePixel    = 0,
	Position           = UDim2.new(0, 10, 1, -32),
	Size               = UDim2.new(1, -20, 0, 26),
}, Win)
buat("UICorner", { CornerRadius = UDim.new(0, 8) }, bCek)

-- Bola floating: DIDEKLARASI dulu, baru diisi (fix bug nil)
local Bola
local function kecilkan()
	Win.Visible = false
	if Bola then Bola.Visible = true end
end
local function buka()
	Win.Visible = true
	if Bola then Bola.Visible = false end
end

Bola = buat("TextButton", {
	Text               = "S",
	TextColor3         = WARNA.Text,
	Font               = Enum.Font.GothamBold,
	TextSize           = 20,
	BackgroundColor3   = WARNA.Ungu,
	BorderSizePixel    = 0,
	Position           = UDim2.new(0, Win.Position.X.Offset, 0, Win.Position.Y.Offset),
	Size               = UDim2.new(0, 46, 0, 46),
	Visible            = false,
	Active             = true,
}, GUI)
buat("UICorner", { CornerRadius = UDim.new(1, 0) }, Bola)

bJalankan.MouseButton1Click:Connect(jalankan)

bIsi.MouseButton1Click:Connect(function()
	local okSet, sg = isiKey()
	if okSet then
		tulis("Key ditulis ke textbox (" .. tostring(sg and sg.Name) .. ").\nSekarang klik tombol cek/submit di GUI itu.")
	else
		tulis("Belum ada textbox key yang terlihat.\nJalankan bypass dulu.")
	end
end)

bCek.MouseButton1Click:Connect(laporanGUI)
bKecil.MouseButton1Click:Connect(kecilkan)
Bola.MouseButton1Click:Connect(buka)
bTutup.MouseButton1Click:Connect(function()
	GUI:Destroy()
end)

-- ==================== DRAG (mouse + touch) ====================
local function bikinDrag(target, objek)
	local aktif, start, awal = false, nil, nil

	target.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			aktif, start, awal = true, input.Position, objek.Position
		end
	end)

	UserInput.InputChanged:Connect(function(input)
		if not aktif then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			local d = input.Position - start
			objek.Position = UDim2.new(
				awal.X.Scale, awal.X.Offset + d.X,
				awal.Y.Scale, awal.Y.Offset + d.Y
			)
		end
	end)

	UserInput.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			aktif = false
		end
	end)
end

bikinDrag(Bar, Win)
bikinDrag(Bola, Bola)
