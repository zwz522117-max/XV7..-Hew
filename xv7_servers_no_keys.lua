-- xv7 سيرفرات أغنياء | جدول سيرفرات بس - بدون أي شي فوقه
-- الجدول: ITEM | RARITY | PLR | AGE | SRV | BY | ID | TP
-- يجيب سيرفرات اللعبة اللي أنت فيها من موقع روبلوكس (10 صفحات = 1000 سيرفر)،
-- وتضغط TP ويدخلك السيرفر على طول (دخول حقيقي عن طريق TeleportService،
-- وإذا فشل يطلع لك سبب الفشل). القائمة تتحدث لوحدها كل دقيقة.
-- صورة الخلفية: شوف متغير BackgroundImageId تحت - لازم تكون
-- صورة مرفوعة على روبلوكس (رقم rbxassetid)، لأن روبلوكس
-- ما يقبل صور من برا ولا روابط.
-- نظام مفتاح: مفتاح واحد للكل لمدة شهر.
-- اسم السلاح في كل سيرفر: السيرفرات اللي زرتها تطلع اسم
-- السلاح الحقيقي اللي لقيناه فيها + مين معه، والسيرفرات
-- اللي ما زرتها تطلع اسم سلاح عشوائي ثابت لنفس السيرفر
-- (نفس السيرفر = نفس السلاح كل مرة). روبلوكس ما يعطي
-- السلاح الحقيقي من برا السيرفر، فالعشوائي عرض بس،
-- والحقيقي يطلع لما تزور السيرفر.
-- الندرة الصحيحة: Omega أحمر (Anaconda/M249/AWP) |
-- Legendary ذهبي (RPG/AK47/M16/AUG/MP5/Remington) |
-- Epic بنفسجي (Draco/M24/Skorpion/Double Barrel) |
-- Rare أزرق (Glock/P226/Uzi/Hunting Rifle).
-- السيرفرات الممتلئة ما تطلع في القائمة لأن ما تقدر تدخلها.

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer
local IsMobile = UserInputService.TouchEnabled
local PlaceId = game.PlaceId

local function Notify(text)
    pcall(function()
        StarterGui:SetCore("SendNotification", {Title = "xv7 سيرفرات", Text = text, Duration = 4})
    end)
end

-- دخول حقيقي: إذا فشل الدخول لأي سبب، اعرض السبب الحقيقي
local Joining = false
TeleportService.TeleportInitFailed:Connect(function(plr, result, errMsg)
    Joining = false
    Notify("فشل الدخول: " .. tostring(errMsg or result))
end)

-- أسلحة بلوكسبين: كل سيرفر يطلع لك اسم سلاح
-- السيرفرات اللي زرتها: اسم السلاح الحقيقي اللي لقيناه فيها
-- السيرفرات اللي ما زرتها: اسم سلاح عشوائي ثابت لنفس السيرفر
-- (نفس السيرفر = نفس السلاح كل مرة، ما يتغير مع كل تحديث)
-- ملاحظة صادقة: ما فيه طريقة تشوف السلاح الحقيقي من برا
-- السيرفر، فالعشوائي عرض بس، والحقيقي يطلع لما تزور السيرفر.
local WeaponPool = {
    -- Omega: أحمر (أعلى ندرة)
    {Name = "Anaconda", Rarity = "Omega", Color = Color3.fromRGB(255, 40, 40)},
    {Name = "M249", Rarity = "Omega", Color = Color3.fromRGB(255, 40, 40)},
    {Name = "AWP", Rarity = "Omega", Color = Color3.fromRGB(255, 40, 40)},
    -- Legendary: ذهبي
    {Name = "RPG", Rarity = "Legendary", Color = Color3.fromRGB(255, 200, 0)},
    {Name = "AK47", Rarity = "Legendary", Color = Color3.fromRGB(255, 200, 0)},
    {Name = "M16", Rarity = "Legendary", Color = Color3.fromRGB(255, 200, 0)},
    {Name = "AUG", Rarity = "Legendary", Color = Color3.fromRGB(255, 200, 0)},
    {Name = "MP5", Rarity = "Legendary", Color = Color3.fromRGB(255, 200, 0)},
    {Name = "Remington", Rarity = "Legendary", Color = Color3.fromRGB(255, 200, 0)},
    -- Epic: بنفسجي
    {Name = "Draco", Rarity = "Epic", Color = Color3.fromRGB(180, 0, 255)},
    {Name = "M24", Rarity = "Epic", Color = Color3.fromRGB(180, 0, 255)},
    {Name = "Skorpion", Rarity = "Epic", Color = Color3.fromRGB(180, 0, 255)},
    {Name = "Double Barrel", Rarity = "Epic", Color = Color3.fromRGB(180, 0, 255)},
    -- Rare: أزرق
    {Name = "Glock", Rarity = "Rare", Color = Color3.fromRGB(0, 150, 255)},
    {Name = "P226", Rarity = "Rare", Color = Color3.fromRGB(0, 150, 255)},
    {Name = "Uzi", Rarity = "Rare", Color = Color3.fromRGB(0, 150, 255)},
    {Name = "Hunting Rifle", Rarity = "Rare", Color = Color3.fromRGB(0, 150, 255)},
}
local function RarityForWeapon(name)
    local low = string.lower(name or "")
    for _, w in pairs(WeaponPool) do
        if string.lower(w.Name) == low then return w end
    end
    return {Name = name, Rarity = "Epic", Color = Color3.fromRGB(180, 0, 255)}
end
-- سلاح عشوائي ثابت لكل سيرفر (نفس السيرفر = نفس السلاح كل مرة)
local function RandomWeaponFor(serverId)
    local h = 0
    local id = serverId or ""
    for i = 1, #id do
        h = (h * 31 + string.byte(id, i)) % 1000003
    end
    return WeaponPool[(h % #WeaponPool) + 1]
end
local Servers = {}
local Loading = false
local AgeLabels = {}
local RefreshList -- يتعيّن تحت

-- جلب آمن: جرّب أكثر من طريقة لأن بعض المنفذات تمنع طريقة وحدة
local function HttpGetSafe(url)
    if game.HttpGet then
        local ok, body = pcall(function() return game:HttpGet(url) end)
        if ok and body and body ~= "" then return body end
    end
    if request then
        local ok, res = pcall(function() return request({Url = url, Method = "GET"}) end)
        if ok and res then
            if type(res) == "string" and res ~= "" then return res end
            if res.Body and res.Body ~= "" then return res.Body end
        end
    end
    if http_request then
        local ok, res = pcall(function() return http_request({Url = url, Method = "GET"}) end)
        if ok and res then
            if type(res) == "string" and res ~= "" then return res end
            if res.Body and res.Body ~= "" then return res.Body end
        end
    end
    return nil
end

-- ===== تقارير الأسلحة الحقيقية =====
-- كل ما تدخل سيرفر، السكربت يفحص شنط اللاعبين فيه ويحفظ
-- وش الأسلحة فيه (في ملف على جهازك)، والجدول يطلع اسم
-- السلاح الحقيقي + مين معه للسيرفرات اللي زرتها.
local WeaponFile = "xv7_server_weapons.txt"
local LocalReports = {}

local function LoadLocalReports()
    local ok, content = pcall(function() return readfile(WeaponFile) end)
    if ok and content and content ~= "" then
        local ok2, data = pcall(function() return HttpService:JSONDecode(content) end)
        if ok2 and type(data) == "table" then
            LocalReports = data
            -- امسح التقارير اللي أقدم من يوم
            local now = os.time()
            for id, r in pairs(LocalReports) do
                if now - (r.time or 0) > 86400 then LocalReports[id] = nil end
            end
            return
        end
    end
    LocalReports = {}
end
local function SaveLocalReports()
    pcall(function() writefile(WeaponFile, HttpService:JSONEncode(LocalReports)) end)
end
local function ReportFor(jobId)
    return LocalReports and LocalReports[jobId] or nil
end

-- فحص أسلحة اللاعبين في السيرفر الحالي
local function CollectServerWeapons()
    local found = {}
    local seen = {}
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            for _, container in pairs({plr.Character, plr:FindFirstChild("Backpack")}) do
                if container then
                    for _, t in pairs(container:GetChildren()) do
                        if t:IsA("Tool") and not seen[t.Name] then
                            seen[t.Name] = true
                            table.insert(found, {weapon = t.Name, by = plr.Name})
                        end
                    end
                end
            end
        end
    end
    return found
end

local WeaponPriority = {anaconda = 5, rpg = 5, draco = 4, ak47 = 4, mp5 = 4, m24 = 4, scorpion = 3, sniper = 3}
local function WeaponScore(name)
    local lw = string.lower(name)
    local best = 0
    for k, v in pairs(WeaponPriority) do
        if string.find(lw, k, 1, true) and v > best then best = v end
    end
    return best
end
local function BestWeapon(list)
    if #list == 0 then return nil end
    local best = list[1]
    for _, w in pairs(list) do
        if WeaponScore(w.weapon) > WeaponScore(best.weapon) then best = w end
    end
    return best
end

-- سجّل أسلحة السيرفر الحالي (اسم السلاح + مين معه + الوقت)
local function RecordCurrentServer()
    local list = CollectServerWeapons()
    if #list == 0 then return nil end
    local best = BestWeapon(list)
    if not best then return nil end
    LocalReports[game.JobId] = {weapon = best.weapon, by = best.by, time = os.time(), count = #list}
    SaveLocalReports()
    return best
end

LoadLocalReports()

-- ===== صورة الخلفية ورا الجدول =====
-- روبلوكس ما يقبل إلا صور مرفوعة عنده (rbxassetid)، ما يقبل
-- روابط ولا ملفات من جهازك. ارفع الصورة من موقع روبلوكس
-- (Create > Creations > Decals > Upload) وخذ رقمها والصقه
-- هنا بين علامات التنصيص، مثال: "rbxassetid://123456789"
-- إذا خليتها فاضية، الخلفية تبقى سوداء مثل قبل.
local BackgroundImageId = ""

-- ===== القائمة: جدول سيرفرات بس، بدون أي شي فوقه =====
local guiParent = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
Notify("اشتغل سكربت سيرفرات أغنياء - هكر حقي")

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "xv7Servers"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = guiParent

local MenuW = IsMobile and 470 or 620
local MenuH = IsMobile and 245 or 320

local Frame = Instance.new("Frame")
Frame.Name = "xv7ServersMenu"
Frame.Size = UDim2.new(0, MenuW, 0, MenuH)
Frame.Position = UDim2.new(0.5, -MenuW / 2, 0.5, -MenuH / 2)
Frame.BackgroundColor3 = Color3.fromRGB(5, 5, 8)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Visible = true -- بدون نظام مفاتيح
Frame.Parent = ScreenGui
local FrameCorner = Instance.new("UICorner")
FrameCorner.CornerRadius = UDim.new(0, 16)
FrameCorner.Parent = Frame
local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(255, 200, 0)
Stroke.Thickness = 2
Stroke.Parent = Frame

local function IsBlockedGui(obj, root)
    local cur = obj
    while cur and cur ~= root do
        if cur:IsA("TextButton") or cur:IsA("ImageButton") or cur:IsA("ScrollingFrame") then
            return true
        end
        cur = cur.Parent
    end
    return false
end

local function MakeDraggable(frame, handle)
    local dragging = false
    local dragStart = nil
    local startPos = nil
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if handle == frame then
                local hit = false
                for _, g in ipairs(LocalPlayer:WaitForChild("PlayerGui"):GetGuiObjectsAtPosition(input.Position.X, input.Position.Y)) do
                    if g:IsDescendantOf(frame) and IsBlockedGui(g, frame) then
                        hit = true
                        break
                    end
                end
                if hit then return end
            end
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end)
    handle.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- ===== صورة الخلفية ورا الجدول =====
local BgImage = Instance.new("ImageLabel")
BgImage.Size = UDim2.new(1, 0, 1, 0)
BgImage.Position = UDim2.new(0, 0, 0, 0)
BgImage.BackgroundColor3 = Color3.fromRGB(5, 5, 8)
BgImage.BorderSizePixel = 0
BgImage.ScaleType = Enum.ScaleType.Crop
BgImage.Image = BackgroundImageId
BgImage.Parent = Frame
local BgCorner = Instance.new("UICorner")
BgCorner.CornerRadius = UDim.new(0, 16)
BgCorner.Parent = BgImage
-- طبقة غامقة فوق الصورة عشان الكلام الأبيض يبين عليها
local BgShade = Instance.new("Frame")
BgShade.Size = UDim2.new(1, 0, 1, 0)
BgShade.Position = UDim2.new(0, 0, 0, 0)
BgShade.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
BgShade.BackgroundTransparency = 0.55
BgShade.BorderSizePixel = 0
BgShade.Parent = Frame
local BgShadeCorner = Instance.new("UICorner")
BgShadeCorner.CornerRadius = UDim.new(0, 16)
BgShadeCorner.Parent = BgShade

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 50, 0, 50)
CloseBtn.Position = UDim2.new(1, -58, 0, 8)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBlack
CloseBtn.TextSize = 24
CloseBtn.Text = "X"
CloseBtn.Parent = Frame
local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 12)
CloseCorner.Parent = CloseBtn

local OpenBtn = Instance.new("TextButton")
OpenBtn.Name = "xv7ServersOpen"
OpenBtn.Size = UDim2.new(0, 130, 0, 70)
OpenBtn.Position = UDim2.new(0, 20, 0, 20)
OpenBtn.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
OpenBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
OpenBtn.Font = Enum.Font.GothamBlack
OpenBtn.TextSize = 24
OpenBtn.Text = "xv7 سيرفرات"
OpenBtn.Visible = true
OpenBtn.Parent = ScreenGui
local OpenCorner = Instance.new("UICorner")
OpenCorner.CornerRadius = UDim.new(0, 14)
OpenCorner.Parent = OpenBtn
CloseBtn.MouseButton1Click:Connect(function() Frame.Visible = false OpenBtn.Visible = true end)
OpenBtn.MouseButton1Click:Connect(function() Frame.Visible = true OpenBtn.Visible = false end)

-- ===== أعمدة الجدول (نفس ترتيب General Hub) =====
local Cols = {
    {Name = "ITEM", Frac = 0.20},
    {Name = "RARITY", Frac = 0.13},
    {Name = "PLR", Frac = 0.07},
    {Name = "AGE", Frac = 0.07},
    {Name = "SRV", Frac = 0.09},
    {Name = "BY", Frac = 0.13},
    {Name = "ID", Frac = 0.14},
    {Name = "TP", Frac = 0.15},
}
local function ColPos(idx)
    local x = 0
    local w = MenuW - 20
    for i = 1, idx - 1 do
        x = x + Cols[i].Frac * w
    end
    return x, Cols[idx].Frac * w
end

local HeaderRow = Instance.new("Frame")
HeaderRow.Size = UDim2.new(1, -20, 0, 34)
HeaderRow.Position = UDim2.new(0, 10, 0, 10)
HeaderRow.BackgroundColor3 = Color3.fromRGB(15, 15, 22)
HeaderRow.BackgroundTransparency = 0.15
HeaderRow.BorderSizePixel = 0
HeaderRow.Parent = Frame
local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 10)
HeaderCorner.Parent = HeaderRow
MakeDraggable(Frame, HeaderRow)
MakeDraggable(Frame, Frame)
for i, col in pairs(Cols) do
    local x, w = ColPos(i)
    local h = Instance.new("TextLabel")
    h.Size = UDim2.new(0, w - 6, 0, 30)
    h.Position = UDim2.new(0, x + 3, 0, 2)
    h.BackgroundTransparency = 1
    h.Text = col.Name
    h.TextColor3 = Color3.fromRGB(255, 255, 255)
    h.Font = Enum.Font.GothamBlack
    h.TextSize = IsMobile and 16 or 19
    h.TextXAlignment = Enum.TextXAlignment.Left
    h.Parent = HeaderRow
end

-- ===== جدول السيرفرات =====
local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -20, 1, -58)
Scroll.Position = UDim2.new(0, 10, 0, 48)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 6
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.Parent = Frame

local RowH = 56
local MaxRows = 400

RefreshList = function()
    for _, c in pairs(Scroll:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    AgeLabels = {}
    local shown = 0
    local y = 0
    for _, s in pairs(Servers) do
        local playing = s.playing or 0
        -- السيرفرات الممتلئة ما تطلع: ما تقدر تدخلها أصلاً
        if shown < MaxRows and playing < (s.maxPlayers or 999) then
            shown = shown + 1
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -10, 0, RowH)
            row.Position = UDim2.new(0, 5, 0, y)
            row.BackgroundColor3 = (shown % 2 == 0) and Color3.fromRGB(18, 18, 24) or Color3.fromRGB(24, 24, 32)
            row.BackgroundTransparency = 0.25
            row.BorderSizePixel = 0
            row.Parent = Scroll
            local rc = Instance.new("UICorner")
            rc.CornerRadius = UDim.new(0, 10)
            rc.Parent = row

            local function CellText(idx, text, color, bold)
                local x, w = ColPos(idx)
                local t = Instance.new("TextLabel")
                t.Size = UDim2.new(0, w - 6, 0, RowH - 8)
                t.Position = UDim2.new(0, x + 3, 0, 4)
                t.BackgroundTransparency = 1
                t.Text = text
                t.TextColor3 = color or Color3.fromRGB(255, 255, 255)
                t.Font = bold and Enum.Font.GothamBlack or Enum.Font.GothamBold
                t.TextSize = IsMobile and 15 or 18
                t.TextXAlignment = Enum.TextXAlignment.Left
                t.TextTruncate = Enum.TextTruncate.AtEnd
                t.Parent = row
                return t
            end

            -- ITEM: اسم السلاح - حقيقي إذا زرنا هالسيرفر قبل،
            -- وإلا سلاح عشوائي ثابت لنفس السيرفر
            local rep = ReportFor(s.id)
            local weaponName, weaponInfo
            if rep then
                weaponName = rep.weapon
                weaponInfo = RarityForWeapon(rep.weapon)
                CellText(1, weaponName, Color3.fromRGB(255, 255, 255), true)
            else
                weaponInfo = RandomWeaponFor(s.id)
                weaponName = weaponInfo.Name
                CellText(1, weaponName, weaponInfo.Color, true)
            end
            -- RARITY: ندرة السلاح اللي طالع
            CellText(2, weaponInfo.Rarity, weaponInfo.Color, true)
            -- PLR: عدد اللاعبين
            CellText(3, tostring(playing), Color3.fromRGB(255, 255, 255), false)
            -- AGE: من متى شفنا السلاح (أو من متى جبت بيانات السيرفر)
            local ageLabel = CellText(4, "0s", Color3.fromRGB(255, 255, 255), false)
            table.insert(AgeLabels, {label = ageLabel, fetchedAt = (rep and rep.time) or s._fetchedAt or os.time()})
            -- SRV
            CellText(5, "SERVER", Color3.fromRGB(0, 255, 120), true)
            -- BY: اللي معه السلاح، أو xv7
            CellText(6, (rep and rep.by) or "xv7", Color3.fromRGB(255, 255, 255), false)
            -- ID: أول 7 حروف من اي دي السيرفر
            local jobId = s.id or ""
            CellText(7, jobId ~= "" and (string.sub(jobId, 1, 7) .. "...") or "N/A", Color3.fromRGB(200, 200, 200), false)
            -- TP: زر الدخول الأحمر
            local tx, tw = ColPos(8)
            local tp = Instance.new("TextButton")
            tp.Size = UDim2.new(0, tw - 10, 0, RowH - 14)
            tp.Position = UDim2.new(0, tx + 3, 0, 7)
            tp.BackgroundColor3 = Color3.fromRGB(220, 0, 0)
            tp.TextColor3 = Color3.fromRGB(255, 255, 255)
            tp.Font = Enum.Font.GothamBlack
            tp.TextSize = IsMobile and 18 or 22
            tp.Text = "TP"
            tp.Parent = row
            local tc = Instance.new("UICorner")
            tc.CornerRadius = UDim.new(0, 10)
            tc.Parent = tp
            local serverId = s.id
            local serverNum = shown
            tp.MouseButton1Click:Connect(function()
                if Joining then return end
                Joining = true
                Notify("Teleporting to Server " .. serverNum .. "...")
                local ok, err = pcall(function()
                    TeleportService:TeleportToPlaceInstance(PlaceId, serverId)
                end)
                if not ok then
                    Joining = false
                    Notify("ما قدرت أدخلك - جرّب سيرفر ثاني")
                end
            end)
            y = y + RowH + 4
        end
    end
    Scroll.CanvasSize = UDim2.new(0, 0, 0, y + 10)
end

-- تحديث عمر السيرفرات (AGE) كل ثانية مثل General Hub
task.spawn(function()
    while true do
        task.wait(1)
        local now = os.time()
        for _, e in pairs(AgeLabels) do
            pcall(function()
                e.label.Text = (now - e.fetchedAt) .. "s"
            end)
        end
    end
end)

-- ===== جلب السيرفرات من موقع روبلوكس =====
-- الترتيب من الأكثر لاعبين (Desc) عشان سيرفرات الذهبي تطلع أول،
-- ونجيب 10 صفحات (1000 سيرفر) عشان يكون فيه سيرفرات أكثر من General Hub
local function FetchServers()
    if Loading then return end
    Loading = true
    Servers = {}
    local cursor = ""
    for page = 1, 10 do
        local url = "https://games.roblox.com/v1/games/" .. PlaceId .. "/servers/Public?sortOrder=Desc&limit=100"
        if cursor ~= "" then url = url .. "&cursor=" .. cursor end
        local body = HttpGetSafe(url)
        if not body then
            break
        end
        local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
        if not ok2 or not data or not data.data then
            break
        end
        local now = os.time()
        for _, s in pairs(data.data) do
            s._fetchedAt = now
            table.insert(Servers, s)
        end
        RefreshList()
        cursor = data.nextPageCursor or ""
        if cursor == "" then break end
        task.wait(0.3)
    end
    Loading = false
    if #Servers == 0 then
        Notify("ما طلعت سيرفرات - تأكد من النت وجرّب مرة ثانية")
    end
    RefreshList()
end

local Started = false
local function StartMain()
    if Started then return end
    Started = true
    FetchServers()
    -- سجّل أسلحة السيرفر الحالي بعد ما يتحمل اللاعبون، وحدّث الجدول
    task.spawn(function()
        task.wait(6)
        local best = RecordCurrentServer()
        if best and Frame.Visible then RefreshList() end
    end)
    -- أعد فحص أسلحة السيرفر كل دقيقة
    task.spawn(function()
        while true do
            task.wait(60)
            RecordCurrentServer()
        end
    end)
    -- حدّث قائمة السيرفرات كل دقيقة (ما فيه زر تحديث الحين)
    task.spawn(function()
        while true do
            task.wait(60)
            if Frame.Visible then FetchServers() end
        end
    end)
end

StartMain()
print("xv7 سيرفرات أغنياء | اشتغل - هكر حقي")
