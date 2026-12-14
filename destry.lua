--[[
	 HELPER v2 - Auto Key + Inspeksi Hub
	Delta / mobile friendly.

	CARA PAKAI
	1. Simpan sebagai SpectrumHelper.lua
	2. Upload ke GitHub (repo PUBLIC), buka file, klik "Raw", copy URL-nya
	3. Di Delta jalankan:
	loadstring(game:HttpGet("https://raw.githubusercontent.com/USER/REPO/main/SpectrumHelper.lua"))()
]]

local Players   = game:GetService("Players")
local UIS       = game:GetService("UserInputService")
local player    = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")

local CFG = {
	Name         = "SpectrumHelper",
	Key          = "UGNfmXrWqipHDWPqNGWxKTNhiifrLasg",
	Hub          = "https://api.spectrumcheat.com/loader.lua",
	GetKey       = "https://spectrumcheat.com/getkey",
	BatasTunggu   = 90,
}

if type(_G) == "table" then
	if type(_G.SpectrumKey) == "string" then CFG.Key = _G.SpectrumKey end
	if type(_G.SpectrumHub) == "string" then CFG.Hub = _G.SpectrumHub end
end

local W = {
	Bg   = Color3.fromRGB(14, 14, 20),
	Bg2  = Color3.fromRGB(24, 24, 33),
	Bg3  = Color3.fromRGB(34, 34, 46),
	Text = Color3.fromRGB(240, 240, 248),
	Sub  = Color3.fromRGB(155, 155, 175),
	Ungu = Color3.fromRGB(124, 92, 255),
	Hijau = Color3.fromRGB(96, 225, 140),
	Merah = Color3.fromRGB(255, 92, 110),
	Kun  = Color3.fromRGB(255, 199, 92),
}

-- ================= UTIL =================
local function buat(kelas, props, parent)
	local o = Instance.new(kelas)
	for k, v in pairs(props or {}) do
		o[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end

local function sudut(o, r)
	buat("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o)
	return o
end

local function buatTombol(teks, props, parent, warna)
	local o = buat("TextButton", props, parent)
	o.Text = teks
	o.TextColor3 = W.Text
	o.Font = Enum.Font.GothamMedium
	o.TextSize = 13
	o.BackgroundColor3 = warna or W.Bg2
	o.BorderSizePixel = 0
	return sudut(o, 8)
end

local function cariGlobal(nama)
	local obj = _G
	for bagian in string.gmatch(nama, "[^%.]+") do
		if obj == nil then return nil end
		local ok, hasil = pcall(function() return obj[bagian] end)
		if not ok then return nil end
		obj = hasil
	end
	return obj
end

-- ================= GUI =================
local lama = PlayerGui:FindFirstChild(CFG.Name)
if lama then lama:Destroy() end

local GUI = buat("ScreenGui", {
	Name = CFG.Name,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)

local Win = buat("Frame", {
	Position = UDim2.new(0, 12, 0, 90),
	Size = UDim2.new(0, 320, 0, 470),
	BackgroundColor3 = W.Bg,
	BorderSizePixel = 0,
	Active = true,
}, GUI)
sudut(Win, 10)

local Bar = buat("Frame", {
	Size = UDim2.new(1, 0, 0, 32),
	BackgroundColor3 = W.Bg2,
	BorderSizePixel = 0,
	Active = true,
}, Win)
sudut(Bar, 10)

buat("TextLabel", {
	Text = "SPECTRUM HELPER",
	TextColor3 = W.Text,
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	BackgroundTransparency = 1,
	TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.new(0, 10, 0, 0),
	Size = UDim2.new(1, -70, 1, 0),
}, Bar)

local bMin = buatTombol("-", {
	Position = UDim2.new(1, -34, 0, 4),
	Size = UDim2.new(0, 26, 0, 24),
}, Bar, W.Bg3)
bMin.TextColor3 = W.Text

local bClose = buatTombol("X", {
	Position = UDim2.new(1, -64, 0, 4),
	Size = UDim2.new(0, 26, 0, 24),
}, Bar, W.Bg3)
bClose.TextColor3 = W.Merah

local LogFrame = buat("ScrollingFrame", {
	Position = UDim2.new(0, 8, 0, 38),
	Size = UDim2.new(1, -16, 0, 150),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	CanvasSize = UDim2.new(0, 0, 0, 0),
}, Win)

local Log = buat("TextLabel", {
	Text = "Siap.",
	TextColor3 = W.Sub,
	Font = Enum.Font.Code,
	TextSize = 11,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 0),
}, LogFrame)

local listFrame = buat("ScrollingFrame", {
	Position = UDim2.new(0, 8, 0, 38),
	Size = UDim2.new(1, -16, 0, 150),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	Visible = false,
}, Win)

buat("UIListLayout", {
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, listFrame)

-- ================= LOG =================
local histori = {}

local function segarkanLog()
	pcall(function()
		local tinggi = Log.TextBounds.Y + 6
		Log.Size = UDim2.new(1, 0, 0, tinggi)
		LogFrame.CanvasSize = UDim2.new(0, 0, 0, tinggi)
	end)
end

local function tampilLog(b)
	LogFrame.Visible = b
	listFrame.Visible = not b
	if bFitur then
		bFitur.Text = b and "CARI FITUR" or "KEMBALI KE LOG"
	end
end

local function tulis(teks)
	histori[#histori + 1] = tostring(teks)
	while #histori > 40 do
		table.remove(histori, 1)
	end
	pcall(function()
		Log.Text = table.concat(histori, "\n")
	end)
	segarkanLog()
end

-- ================= RESPON PALSU =================
local MODE = { "json", "valid", "true", "ok" }
local idxMode = 1

local function bodySekarang()
	local mode = MODE[idxMode]
	local k = CFG.Key
	if mode == "valid" then
		return "Valid"
	elseif mode == "true" then
		return "true"
	elseif mode == "ok" then
		return "ok"
	end
	return '{"success":true,"valid":true,"status":"valid","whitelisted":true,"expired":false,'
		.. '"key":"' .. k .. '","token":"' .. k .. '","user":"' .. k .. '","message":"ok",'
		.. '"data":{"success":true,"valid":true,"key":"' .. k .. '"}}'
end

local POLA = {
	"getkey", "get_key", "/key", "key=", "?key", "validate", "verify",
	"checkkey", "whitelist", "hwid", "auth", "token", "activate", "redeem",
}

local function isKeyUrl(url)
	if type(url) ~= "string" then return false end
	local u = url:lower()
	if u:find("%.lua", 1, true) then return false end
	if u:find("rbxcdn", 1, true) or u:find("roblox", 1, true) then return false end
	for _, p in ipairs(POLA) do
		if u:find(p, 1, true) then return true end
	end
	return false
end

local function urlDari(a, b)
	if type(a) == "table" then
		return tostring(a.Url or a.url or a.URL or "")
	end
	if type(a) == "string" then
		return a
	end
	if type(b) == "string" then
		return b
	end
	return ""
end

local hooked = {}

local function hookSatu(nama, fn, pembungkus)
	if hooked[nama] then return end
	hooked[nama] = true
	local sibuk = false
	pcall(function()
		if hookfunction then
			hookfunction(fn, function(a, b, ...)
				if isKeyUrl(urlDari(a, b)) then
					return pembungkus(a, b)
				end
				if sibuk then
					return fn(a, b, ...)
				end
				sibuk = true
				local res = fn(a, b, ...)
				sibuk = false
				return res
			end)
		else
			_G[nama] = function(a, b, ...)
				if isKeyUrl(urlDari(a, b)) then
					return pembungkus(a, b)
				end
				return fn(a, b, ...)
			end
		end
	end)
end

local function pasangHook()
	local namaTbl = { "http_request", "request", "http.request", "http_request2",
		"syn.request", "fluxus.request", "delta.request", "krnl.request", "codex.request" }
	local ketemu = {}
	for _, nama in ipairs(namaTbl) do
		local ok, fn = pcall(cariGlobal, nama)
		if ok and type(fn) == "function" then
			ketemu[#ketemu + 1] = nama
			hookSatu(nama, fn, function(a, b)
				return {
					Body = bodySekarang(),
					StatusCode = 200,
					StatusMessage = "OK",
					Success = true,
					Headers = {},
				}
			end)
		end
	end

	if hookfunction then
		pcall(function()
			local asli = game.HttpGet
			hookfunction(game.HttpGet, function(_, url, ...)
				if isKeyUrl(url) then return bodySekarang() end
				return asli(game, url, ...)
			end)
		end)
		pcall(function()
			local asliA = game.HttpGetAsync
			hookfunction(game.HttpGetAsync, function(_, url, ...)
				if isKeyUrl(url) then return bodySekarang() end
				return asliA(game, url, ...)
			end)
		end)
		hooked.HttpGet = true
	end

	return ketemu
end

-- ================= AMBIL FILE =================
local function ambil(url)
	if type(url) ~= "string" or #url < 8 then
		return nil, "URL kosong."
	end
	local ok, res = pcall(function()
		return game:HttpGet(url, true)
	end)
	if ok and type(res) == "string" then
		local low = res:sub(1, 400):lower()
		if low:find("<!doctype", 1, true) or low:find("<html", 1, true) then
			return nil, "Membalas HTML, bukan .lua. Pakai link RAW + repo PUBLIC."
		end
		if #res > 20 then
			return res
		end
	end
	if type(http_request) == "function" then
		local ok2, r = pcall(function()
			return http_request({ Url = url, Method = "GET" })
		end)
		if ok2 and type(r) == "table" and type(r.Body) == "string" and #r.Body > 20 then
			return r.Body
		end
	end
	return nil, "HttpGet gagal atau kosong."
end

-- ================= CARI GUI =================
local function guiLain()
	local hasil = {}
	local roots = { PlayerGui }
	local okCg, cg = pcall(function() return game:GetService("CoreGui") end)
	if okCg and cg then
		roots[#roots + 1] = cg
	end
	for _, root in ipairs(roots) do
		local ok, kids = pcall(function() return root:GetChildren() end)
		if ok and type(kids) == "table" then
			for _, sg in ipairs(kids) do
				local oke = pcall(function() return sg:IsA("ScreenGui") end)
				if oke and sg:IsA("ScreenGui") and sg.Name ~= CFG.Name then
					hasil[#hasil + 1] = sg
				end
			end
		end
	end
	return hasil
end

local function dapatTextBox()
	for _, sg in ipairs(guiLain()) do
		local ok, kids = pcall(function() return sg:GetDescendants() end)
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

local KATA_OK = { "check", "cek", "submit", "confirm", "redeem", "verify",
	"continue", "lanjut", "proceed", "getkey", "get key", "ok", "unlock", "masuk" }
local KATA_NO = { "close", "tutup", "minimize", "info", "discord", "copy", "youtube" }

local function dapatSubmit()
	for _, sg in ipairs(guiLain()) do
		local ok, kids = pcall(function() return sg:GetDescendants() end)
		if ok and type(kids) == "table" then
			for _, d in ipairs(kids) do
				if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible then
					local teks = d:IsA("TextButton") and tostring(d.Text) or ""
					local t = (tostring(d.Name) .. " " .. teks):lower()
					local buang = false
					for _, k in ipairs(KATA_NO) do
						if t:find(k, 1, true) then buang = true break end
					end
					if not buang then
						for _, k in ipairs(KATA_OK) do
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

local function klikElemen(d)
	if not d or not d.Parent then
		return "elemen hilang"
	end
	local cara = {}
	local ok1 = pcall(function() d.MouseButton1Click:Fire() end)
	cara[#cara + 1] = "click" .. (ok1 and "" or "!")
	local ok2 = pcall(function()
		d.MouseButton1Down:Fire()
		d.MouseButton1Up:Fire()
	end)
	cara[#cara + 1] = "downup" .. (ok2 and "" or "!")
	local ok3 = pcall(function() d.Activated:Fire() end)
	cara[#cara + 1] = "activated" .. (ok3 and "" or "!")
	if fireclickdetector then
		local ok4, cd = pcall(function()
			return d:FindFirstChildWhichIsA("ClickDetector", true)
		end)
		if ok4 and cd then
			pcall(function() fireclickdetector(cd) end)
			cara[#cara + 1] = "detector"
		end
	end
	return table.concat(cara, "+")
end

local function isiKe(tb)
	local ok = true
	for _ = 1, 2 do
		pcall(function() tb:CaptureFocus() end)
		local oke = pcall(function() tb.Text = CFG.Key end)
		if not oke then ok = false end
	end
	pcall(function() tb.FocusLost:Fire(true) end)
	return ok
end

-- ================= PEMANTAU =================
local pemantau = false

local function mulaiPemantau()
	if pemantau then return end
	pemantau = true
	task.spawn(function()
		local pernah = false
		local klikTerakhir = 0
		local batas = tick() + CFG.BatasTunggu
		while tick() < batas do
			task.wait(0.5)
			local sg, tb = dapatTextBox()
			if tb then
				if not pernah then
					pernah = true
					tulis("GUI key: " .. tostring(sg.Name) .. "\nIsi key...")
				end
				if tb.Text ~= CFG.Key then
					local oke = isiKe(tb)
					tulis(oke and "Key ditulis." or "Gagal menulis key.")
				end
				if tick() - klikTerakhir > 1.5 then
					local btn, sg2 = dapatSubmit()
					if btn then
						klikTerakhir = tick()
						tulis("Submit (" .. tostring(btn.Name) .. "): " .. klikElemen(btn))
					end
				end
			elseif pernah then
				tulis("GUI key hilang.\nCek menu cheat-nya sekarang.")
				break
			end
		end
		if pemantau then
			tulis("Batas waktu habis.\nGunakan INSPEKSI HUB untuk lihat isinya.")
		end
		pemantau = false
	end)
end

-- ================= JALANKAN HUB =================
local function preset()
	pcall(function()
		_G.Key = CFG.Key
		_G.key = CFG.Key
		_G.KeyInput = CFG.Key
		_G.getkey = function() return CFG.Key end
		_G.getKey = function() return CFG.Key end
		_G.get_key = function() return CFG.Key end
	end)
end

local function jalankanHub()
	tampilLog(true)
	local ketemu = pasangHook()
	preset()
	tulis("Mode respon: " .. MODE[idxMode])
	tulis("HTTP: " .. (#ketemu > 0 and table.concat(ketemu, ", ") or "tidak terdeteksi"))

	tulis("Mengambil hub...")
	local isi, err = ambil(CFG.Hub)
	if not isi then
		tulis("Gagal: " .. tostring(err))
		return
	end
	tulis("Hub OK (" .. #isi .. " byte). Menjalankan...")

	local fn, e1 = loadstring(isi, "@SpectrumHub")
	if not fn then
		tulis("Loadstring error: " .. tostring(e1))
		return
	end
	task.spawn(function()
		local ok, e2 = pcall(fn)
		if not ok then
			tulis("Hub error: " .. tostring(e2))
		end
	end)
	mulaiPemantau()
end

local function pakaiKeyManual()
	tampilLog(true)
	local teks = ""
	pcall(function() teks = tbKey.Text end)
	if type(teks) == "string" and #teks > 8 then
		CFG.Key = teks
		preset()
		tulis("Key dipakai: " .. tostring(#teks) .. " karakter.")
	end
	pasangHook()
	local sg, tb = dapatTextBox()
	if tb then
		tulis("GUI key ada, mengisi...")
		isiKe(tb)
		local btn, sg2 = dapatSubmit()
		if btn then
			tulis("Submit: " .. klikElemen(btn))
		else
			tulis("Tombol submit tidak ketemu.\nTekan CARI FITUR.")
		end
		mulaiPemantau()
	else
		jalankanHub()
	end
end

-- ================= INSPEKSI =================
local function inspeksi()
	tampilLog(true)
	local daftar = guiLain()
	if #daftar == 0 then
		tulis("Belum ada GUI lain.\nTekan JALANKAN HUB dulu.")
		return
	end
	for _, sg in ipairs(daftar) do
		local hitung, contoh, nilai = {}, {}, {}
		local ok, kids = pcall(function() return sg:GetDescendants() end)
		if ok and type(kids) == "table" then
			for _, d in ipairs(kids) do
				hitung[d.ClassName] = (hitung[d.ClassName] or 0) + 1
				if (d:IsA("TextButton") or d:IsA("ImageButton")) and #contoh < 20 then
					local t = d:IsA("TextButton") and tostring(d.Text) or ""
					contoh[#contoh + 1] = d.Name .. (t ~= "" and (' "' .. t .. '"') or "")
				end
				if (d:IsA("BoolValue") or d:IsA("StringValue") or d:IsA("IntValue")) and #nilai < 15 then
					nilai[#nilai + 1] = d.Name .. " = " .. tostring(d.Value)
				end
			end
		end
		tulis("=== " .. sg.Name .. " ===")
		local ringkas = {}
		for kelas, n in pairs(hitung) do
			ringkas[#ringkas + 1] = kelas .. ":" .. n
		end
		tulis("Isi: " .. table.concat(ringkas, " "))
		if #contoh > 0 then
			tulis("Tombol: " .. table.concat(contoh, " | "))
		end
		if #nilai > 0 then
			tulis("State internal: " .. table.concat(nilai, " | "))
		end
	end
end

-- ================= CARI FITUR =================
local KATA_FITUR = {
	"fly", "speed", "jump", "esp", "aim", "farm", "noclip", "infinite", "walkspeed",
	"teleport", "god", "gravity", "hitbox", "silent", "trigger", "glow", "chams",
	"fullbright", "xray", "nametag", "tracer", "fov", "auto", "unlock", "skin",
	"vehicle", "damage", "headshot", "stamina", "swim", "size", "nofall",
}

local function miripFitur(teks)
	local t = tostring(teks):lower()
	for _, k in ipairs(KATA_FITUR) do
		if t:find(k, 1, true) then
			return true
		end
	end
	return false
end

local function kosongkan(daftarFrame)
	for _, child in ipairs(daftarFrame:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
end

local function cariFitur()
	kosongkan(listFrame)
	local daftar = guiLain()
	if #daftar == 0 then
		tampilLog(true)
		tulis("Belum ada GUI hub.\nJalankan hub dulu.")
		return
	end

	local jumlah = 0
	for _, sg in ipairs(daftar) do
		local ok, kids = pcall(function() return sg:GetDescendants() end)
		if ok and type(kids) == "table" then
			for _, d in ipairs(kids) do
				if jumlah >= 70 then break end
				if d:IsA("TextButton") or d:IsA("ImageButton") or d:IsA("TextBox") then
					local teks = d:IsA("TextBox") and d.Text or ""
					local label = d.ClassName .. " | " .. tostring(d.Name)
					if teks ~= "" then
						label = label .. ' | "' .. tostring(teks):sub(1, 40) .. '"'
					end
					if d:IsA("TextBox") then
						label = label .. " | isi=" .. tostring(#teks)
					end
					local warna = miripFitur(label) and W.Hijau or W.Sub

					local row = buat("TextButton", {
						Size = UDim2.new(1, -6, 0, 32),
						BackgroundColor3 = W.Bg2,
						BorderSizePixel = 0,
						Text = "",
					}, listFrame)
					sudut(row, 6)

					local lab = buat("TextLabel", {
						BackgroundTransparency = 1,
						Text = label,
						TextColor3 = warna,
						Font = Enum.Font.Code,
						TextSize = 10,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						Position = UDim2.new(0, 6, 0, 3),
						Size = UDim2.new(1, -12, 1, -6),
					}, row)

					local target = d
					row.MouseButton1Click:Connect(function()
						tampilLog(true)
						if target and target.Parent then
							tulis(tostring(target.Name) .. " -> " .. klikElemen(target))
							if target:IsA("TextBox") then
								isiKe(target)
								tulis("TextBox diisi key.")
							end
						else
							tulis("Elemen sudah hilang (hub ditutup/diubah).")
						end
					end)
					jumlah = jumlah + 1
				end
			end
		end
	end

	if jumlah == 0 then
		tampilLog(true)
		tulis("Tidak ada tombol/TextBox di GUI hub.")
		return
	end

	tampilLog(false)
	pcall(function()
		listFrame.CanvasSize = UDim2.new(0, 0, 0, jumlah * 38)
	end)
end

-- ================= DIAGNOSTIK =================
local function diagnostik()
	tampilLog(true)
	local ex = "tidak tahu"
	pcall(function()
		if identifyexecutor then
			ex = tostring(identifyexecutor())
		end
	end)
	tulis("Executor: " .. ex)

	local namaHttp = { "http_request", "request", "http.request", "syn.request",
		"fluxus.request", "delta.request", "krnl.request" }
	local ada = {}
	for _, n in ipairs(namaHttp) do
		local ok, fn = pcall(cariGlobal, n)
		if ok and type(fn) == "function" then
			ada[#ada + 1] = n
		end
	end
	tulis("HTTP ada: " .. (#ada > 0 and table.concat(ada, ", ") or "tidak ada"))

	local u, k = CFG.GetKey, CFG.Key
	local coba = { u, u .. "?key=" .. k, u .. "?k=" .. k, u .. "?" .. k, u .. "/" .. k }
	for _, url in ipairs(coba) do
		local ok, res = pcall(function()
			return game:HttpGet(url, true)
		end)
		local ringkas
		if ok and type(res) == "string" then
			local low = res:sub(1, 300):lower()
			if low:find("<!doctype", 1, true) or low:find("<html", 1, true) then
				ringkas = "HTML (" .. #res .. " byte) = halaman web"
			else
				ringkas = res:sub(1, 150)
			end
		else
			ringkas = "gagal: " .. tostring(res)
		end
		tulis(url .. "\n-> " .. ringkas)
	end
end

-- ================= KONTROL BAWAH =================
local tbKey = buat("TextBox", {
	Text = CFG.Key,
	PlaceholderText = "Tempel key di sini",
	ClearTextOnFocus = false,
	TextColor3 = W.Text,
	PlaceholderColor3 = W.Sub,
	Font = Enum.Font.Code,
	TextSize = 11,
	BackgroundColor3 = W.Bg3,
	BorderSizePixel = 0,
	Position = UDim2.new(0, 8, 0, 196),
	Size = UDim2.new(1, -16, 0, 28),
	TextXAlignment = Enum.TextXAlignment.Left,
}, Win)
sudut(tbKey, 8)

local Y = 230
local STEP = 32

local bKunci = buatTombol("PAKAI KEY + JALANKAN", {
	Position = UDim2.new(0, 8, 0, Y),
	Size = UDim2.new(1, -16, 0, 28),
}, Win, W.Ungu)
Y = Y + STEP

local bHub = buatTombol("JALANKAN HUB", {
	Position = UDim2.new(0, 8, 0, Y),
	Size = UDim2.new(1, -16, 0, 28),
}, Win, W.Ungu)
Y = Y + STEP

local bDiag = buatTombol("DIAGNOSTIK KEY", {
	Position
