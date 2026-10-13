--==============================================================
-- H4XDARLING009 Hub v3.0 (ĐÃ SỬA - GIỮ NGUYÊN MENU WINDUI)
-- 1. Menu giữ nguyên y hệt bản gốc (WindUI, sidebar)
-- 2. Bấm tên script -> cửa sổ HIỆN LUÔN CODE bên trong script đó
--    (có nút ▶ Chạy và 📋 Copy)
-- 3. Cửa sổ xem code tự tạo chạy TRƯỚC -> dù menu WindUI lỗi vẫn có
--    thông báo lỗi cụ thể trên màn hình
-- 4. TRANG CHỦ có nút Discord / TikTok / Roblox — bấm là copy link
--    (Roblox ko tự mở trang web được -> copy rồi dán vào trình duyệt)
-- 5. TRANG CHỦ có BẢNG GIÁ CÀY THUÊ bằng chữ (nút 📋 Copy)
-- 6. Ấn nút — trên menu -> menu thu nhỏ thành thanh nhỏ trên cùng,
--    bấm thanh đó mở lại menu (ĐÃ BỎ nút tròn hồng)
--==============================================================

-- ==================== XÓA MENU CŨ (chống đúp khi chạy lại) ====================
do
    local roots = {}
    pcall(function()
        if gethui then
            table.insert(roots, gethui())
        end
    end)
    pcall(function()
        table.insert(roots, game:GetService("CoreGui"))
    end)
    pcall(function()
        local pg = game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if pg then
            table.insert(roots, pg)
        end
    end)
    for _, root in ipairs(roots) do
        pcall(function()
            local old = root:FindFirstChild("H4XDARLING009_CodeViewer", true)
            if old then
                old:Destroy()
            end
        end)
        pcall(function()
            local oldPill = root:FindFirstChild("H4XDARLING009_Pill", true)
            if oldPill then
                oldPill:Destroy()
            end
        end)
        pcall(function()
            for _, sg in ipairs(root:GetChildren()) do
                if sg:IsA("ScreenGui") and sg.Name == "WindUI" then
                    sg:Destroy()
                end
            end
        end)
    end
end

-- ==================== HÀM BÁO THÔNG BÁO TRÊN MÀN HÌNH ====================
local function notify(title, text, dur)
    task.spawn(function()
        local okNotify = false
        for _ = 1, 6 do
            okNotify = pcall(function()
                game:GetService("StarterGui"):SetCore("SendNotification", {
                    Title = title,
                    Text = text,
                    Duration = dur or 5
                })
            end)
            if okNotify then
                break
            end
            task.wait(1)
        end
        if not okNotify then
            warn("[H4X Hub] " .. tostring(title) .. " | " .. tostring(text))
        end
    end)
end

-- ==================== TẢI WINDUI ====================
local ok, WindUI = pcall(function()
    local source = game:HttpGet(
        "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"
    )
    return loadstring(source)()
end)

if not ok or type(WindUI) ~= "table" then
    notify("Hub Lỗi", "Ko tải được WindUI. Kiểm tra mạng/executor rồi chạy lại.", 8)
    return
end

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- ==================== THEME HỒNG TÙY CHỈNH ====================
pcall(function()
    WindUI:AddTheme({
        Name = "PinkH4X",
        Accent = Color3.fromRGB(255, 105, 180),
        Dialog = Color3.fromRGB(40, 15, 28),
        Outline = Color3.fromRGB(255, 255, 255),
        Text = Color3.fromRGB(255, 255, 255),
        Placeholder = Color3.fromRGB(210, 170, 190),
        Background = Color3.fromRGB(16, 16, 16),
        Button = Color3.fromRGB(233, 95, 116),
        Icon = Color3.fromRGB(255, 105, 180),
        Toggle = Color3.fromRGB(51, 199, 89),
        Slider = Color3.fromRGB(255, 105, 180),
        Checkbox = Color3.fromRGB(255, 105, 180),
        PanelBackground = Color3.fromRGB(255, 255, 255),
        PanelBackgroundTransparency = 0.95,
        SliderIcon = Color3.fromRGB(255, 105, 180),
        Primary = Color3.fromRGB(255, 105, 180),
        LabelBackground = Color3.fromRGB(0, 0, 0),
        LabelBackgroundTransparency = 0.83,
        ElementBackground = Color3.fromRGB(45, 30, 40),
        ElementBackgroundTransparency = 0,
    })
end)

--==============================================================
-- 📜 CỬA SỔ XEM CODE (tự tạo, ko phụ thuộc WindUI -> chạy trước)
--==============================================================
local COLOR_PRIMARY = Color3.fromRGB(255, 105, 180) -- hồng
local COLOR_WHITE   = Color3.fromRGB(255, 255, 255)
local COLOR_GRAY    = Color3.fromRGB(60, 60, 60)
local COLOR_BG      = Color3.fromRGB(30, 30, 36)
local COLOR_CODE_BG = Color3.fromRGB(22, 22, 27)

local ViewerGui = Instance.new("ScreenGui")
ViewerGui.Name = "H4XDARLING009_CodeViewer"
ViewerGui.ResetOnSpawn = false
ViewerGui.DisplayOrder = 1000000 -- hiện trên tất cả
ViewerGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

do
    local guiParent = nil
    pcall(function()
        if gethui then
            guiParent = gethui()
        else
            guiParent = game:GetService("CoreGui")
        end
    end)
    local parented = false
    if guiParent then
        parented = pcall(function()
            ViewerGui.Parent = guiParent
        end)
    end
    if not parented then
        ViewerGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
end

local Viewer = Instance.new("Frame")
Viewer.Name = "CodeViewer"
Viewer.Size = UDim2.new(0, 620, 0, 420)
Viewer.Position = UDim2.new(0.5, -310, 0.5, -210)
Viewer.BackgroundColor3 = COLOR_BG
Viewer.BorderSizePixel = 0
Viewer.Active = true
Viewer.Draggable = true
Viewer.Visible = false
Viewer.Parent = ViewerGui

local ViewerCorner = Instance.new("UICorner")
ViewerCorner.CornerRadius = UDim.new(0, 14)
ViewerCorner.Parent = Viewer

local ViewerStroke = Instance.new("UIStroke")
ViewerStroke.Color = COLOR_PRIMARY
ViewerStroke.Thickness = 2
ViewerStroke.Parent = Viewer

-- Nút đóng
local CloseViewerBtn = Instance.new("TextButton")
CloseViewerBtn.Size = UDim2.new(0, 90, 0, 32)
CloseViewerBtn.Position = UDim2.new(0, 12, 0, 10)
CloseViewerBtn.BackgroundColor3 = COLOR_GRAY
CloseViewerBtn.Text = "← Đóng"
CloseViewerBtn.TextColor3 = COLOR_WHITE
CloseViewerBtn.Font = Enum.Font.SourceSansBold
CloseViewerBtn.TextSize = 14
CloseViewerBtn.Parent = Viewer
local CloseViewerCorner = Instance.new("UICorner")
CloseViewerCorner.CornerRadius = UDim.new(0, 6)
CloseViewerCorner.Parent = CloseViewerBtn

-- Tiêu đề
local ViewerTitle = Instance.new("TextLabel")
ViewerTitle.Size = UDim2.new(1, -230, 0, 32)
ViewerTitle.Position = UDim2.new(0, 112, 0, 10)
ViewerTitle.BackgroundTransparency = 1
ViewerTitle.Text = "📜 Script"
ViewerTitle.TextColor3 = COLOR_WHITE
ViewerTitle.Font = Enum.Font.SourceSansBold
ViewerTitle.TextSize = 16
ViewerTitle.TextXAlignment = Enum.TextXAlignment.Left
ViewerTitle.TextTruncate = Enum.TextTruncate.AtEnd
ViewerTitle.Parent = Viewer

-- Nút chạy
local RunBtn = Instance.new("TextButton")
RunBtn.Size = UDim2.new(0, 80, 0, 32)
RunBtn.Position = UDim2.new(1, -182, 0, 10)
RunBtn.BackgroundColor3 = Color3.fromRGB(60, 170, 90)
RunBtn.Text = "▶ Chạy"
RunBtn.TextColor3 = COLOR_WHITE
RunBtn.Font = Enum.Font.SourceSansBold
RunBtn.TextSize = 14
RunBtn.Parent = Viewer
local RunCorner = Instance.new("UICorner")
RunCorner.CornerRadius = UDim.new(0, 6)
RunCorner.Parent = RunBtn

-- Nút copy
local CopyBtn = Instance.new("TextButton")
CopyBtn.Size = UDim2.new(0, 80, 0, 32)
CopyBtn.Position = UDim2.new(1, -94, 0, 10)
CopyBtn.BackgroundColor3 = COLOR_PRIMARY
CopyBtn.Text = "📋 Copy"
CopyBtn.TextColor3 = COLOR_WHITE
CopyBtn.Font = Enum.Font.SourceSansBold
CopyBtn.TextSize = 14
CopyBtn.Parent = Viewer
local CopyCorner = Instance.new("UICorner")
CopyCorner.CornerRadius = UDim.new(0, 6)
CopyCorner.Parent = CopyBtn

-- Khung cuộn code
local CodeScroll = Instance.new("ScrollingFrame")
CodeScroll.Size = UDim2.new(1, -24, 1, -54)
CodeScroll.Position = UDim2.new(0, 12, 0, 48)
CodeScroll.BackgroundColor3 = COLOR_CODE_BG
CodeScroll.BorderSizePixel = 0
CodeScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
CodeScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
CodeScroll.ScrollBarThickness = 6
CodeScroll.ScrollBarImageColor3 = COLOR_PRIMARY
CodeScroll.Parent = Viewer
local CodeScrollCorner = Instance.new("UICorner")
CodeScrollCorner.CornerRadius = UDim.new(0, 8)
CodeScrollCorner.Parent = CodeScroll

-- Hộp code (chỉ đọc, bôi đen copy tay được)
local CodeBox = Instance.new("TextBox")
CodeBox.Size = UDim2.new(1, -16, 0, 0)
CodeBox.Position = UDim2.new(0, 8, 0, 6)
CodeBox.AutomaticSize = Enum.AutomaticSize.Y
CodeBox.BackgroundTransparency = 1
CodeBox.Text = ""
CodeBox.TextColor3 = Color3.fromRGB(220, 225, 235)
CodeBox.Font = Enum.Font.Code
CodeBox.TextSize = 13
CodeBox.TextWrapped = false
CodeBox.MultiLine = true
CodeBox.TextEditable = false
CodeBox.ClearTextOnFocus = false
CodeBox.TextXAlignment = Enum.TextXAlignment.Left
CodeBox.TextYAlignment = Enum.TextYAlignment.Top
CodeBox.Parent = CodeScroll

local viewerUrl = nil
local viewerSource = nil
local viewerBeforeRun = nil
local viewerCopyText = nil -- dùng cho link / bảng giá (copy text thay vì code)

local function OpenViewer(name, url, beforeRun)
    viewerUrl = url
    viewerSource = nil
    viewerBeforeRun = beforeRun
    viewerCopyText = nil
    RunBtn.Visible = true
    CopyBtn.Visible = true
    ViewerTitle.Text = "⏳ " .. name .. " (đang tải...)"
    CodeBox.Text = "-- Đang tải script, đợi nha..."
    Viewer.Visible = true

    task.spawn(function()
        local fetchOk, src = pcall(function()
            return game:HttpGet(url, true)
        end)
        if viewerUrl ~= url then return end -- user đã bấm script khác
        if not fetchOk then
            ViewerTitle.Text = "❌ " .. name
            CodeBox.Text = "-- KHÔNG TẢI ĐƯỢC SCRIPT\n-- Lỗi: " .. tostring(src)
                .. "\n-- Kiểm tra lại link hoặc executor có hỗ trợ HttpGet không."
            return
        end
        viewerSource = src
        ViewerTitle.Text = "📜 " .. name .. "  (" .. #src .. " ký tự)"
        if #src > 16000 then
            CodeBox.Text = src:sub(1, 16000)
                .. "\n\n-- ⚠️ SCRIPT QUÁ DÀI: chỉ hiện 16000 ký tự đầu."
                .. "\n-- Bấm nút [📋 Copy] để lấy TOÀN BỘ code."
        else
            CodeBox.Text = src
        end
    end)
end

-- Hiện 1 đoạn thông tin (link, bảng giá...) + copy được, KHÔNG có nút Chạy
local function ShowInfo(name, text)
    viewerUrl = nil
    viewerSource = nil
    viewerBeforeRun = nil
    viewerCopyText = text
    RunBtn.Visible = false
    CopyBtn.Visible = true
    ViewerTitle.Text = "ℹ️ " .. name
    CodeBox.Text = text
    Viewer.Visible = true
end

CloseViewerBtn.MouseButton1Click:Connect(function()
    Viewer.Visible = false
end)

RunBtn.MouseButton1Click:Connect(function()
    if not viewerUrl then return end
    task.spawn(function()
        local src = viewerSource
        if not src then
            local fetchOk, err = pcall(function()
                src = game:HttpGet(viewerUrl, true)
            end)
            if not fetchOk then
                warn("[Hub] Không tải được script: " .. tostring(err))
                return
            end
        end
        if viewerBeforeRun then
            pcall(viewerBeforeRun)
        end
        local runOk, err = pcall(function()
            loadstring(src)()
        end)
        if not runOk then
            warn("[Hub] Lỗi chạy script: " .. tostring(err))
        end
    end)
end)

CopyBtn.MouseButton1Click:Connect(function()
    task.spawn(function()
        local src = viewerCopyText
        if not src and viewerUrl then
            src = viewerSource
            if not src then
                local fetchOk = pcall(function()
                    src = game:HttpGet(viewerUrl, true)
                end)
                if not fetchOk then return end
            end
        end
        if not src then return end
        pcall(function()
            if setclipboard then
                setclipboard(src)
            end
        end)
        CopyBtn.Text = "✔ Đã copy"
        task.wait(1.2)
        CopyBtn.Text = "📋 Copy"
    end)
end)

local function collectRoots()
    local roots = {}
    pcall(function()
        if gethui then
            table.insert(roots, gethui())
        end
    end)
    pcall(function()
        table.insert(roots, game:GetService("CoreGui"))
    end)
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pg then
        table.insert(roots, pg)
    end
    return roots
end

--==============================================================
-- 🪟 MENU WINDUI + CÁC NÚT (trong lồng xpcall: lỗi sẽ báo lên màn hình)
--==============================================================
local WindWindow = nil -- giữ tham chiếu cửa sổ

local buildOk, buildErr = xpcall(function()
    local Window = WindUI:CreateWindow({
        Title = "H4XDARLING009 Hub",
        Icon = "rbxassetid://10723345633",
        Author = "H4XDARLING009",
        Folder = "H4X9 Settings",
        Size = UDim2.fromOffset(580, 460),
        Transparent = true,
        Theme = "Dark",
        SideBarWidth = 170,
        HasOutline = true
    })
    WindWindow = Window

    -- Áp theme hồng sau khi cửa sổ đã tạo (an toàn, lỗi thì giữ Dark)
    pcall(function()
        WindUI:SetTheme("PinkH4X")
    end)
    pcall(function()
        local current = WindUI:GetCurrentTheme()
        if current ~= "PinkH4X" then
            WindUI:SetTheme("Rose")
        end
    end)

    local HomeTab = Window:Tab({
        Title = "Trang chủ",
        Icon = "house"
    })

    HomeTab:Paragraph({
        Title = "Cách dùng",
        Desc = "Bấm tên script ở các tab bên trái, cửa sổ mới sẽ hiện TOÀN BỘ CODE bên trong script đó."
            .. " Trong cửa sổ code có nút ▶ Chạy (chạy luôn script) và 📋 Copy (copy toàn bộ code)."
            .. " Nút — trên cửa sổ menu để thu nhỏ thành thanh nhỏ trên cùng, bấm thanh đó để mở lại menu."
            .. " Trang này luôn có nút Discord / TikTok / Roblox và bảng giá cày thuê."
    })

    --==============================================================
    -- DỮ LIỆU CÁC SCRIPT (giữ nguyên danh sách gốc)
    --==============================================================
    local sections = {
        {
            title = "Blox Fruit",
            icon = "swords",
            buttons = {
                {"RealKid Hub", "https://raw.githubusercontent.com/realkidhub/realkid/refs/heads/main/main.lua"},
                {"Redz Hub", "https://raw.githubusercontent.com/fakekuri/idk-hub/refs/heads/main/RedzHub.luau"},
                {"Teedy Hub", "https://raw.githubusercontent.com/teddyhubdev/diepvy/refs/heads/main/TeddyHub.lua"},
                {"Quantum Onyx", "https://raw.githubusercontent.com/flazhy/QuantumOnyx/refs/heads/main/QuantumOnyx.lua"},
                {"Hermanos Hub (PVP)", "https://raw.githubusercontent.com/hermanos-dev/hermanos-hub/refs/heads/main/Loader.lua"},
                {"HoHo Hub (Freemium)", "https://raw.githubusercontent.com/acsu123/HohoV2/main/ScriptLoad.lua"},
                {"OMG Hub", "https://raw.githubusercontent.com/Omgshit/Scripts/main/MainLoader.lua"},
            },
        },
        {
            title = "Steal an Egg",
            icon = "egg",
            buttons = {
                {"Lemon Hub", "https://raw.githubusercontent.com/kadit9999/stealanegg/refs/heads/main/lemonhub.lua"},
                {"Chilli Hub", "https://raw.githubusercontent.com/tienkhanh1/spicy/main/Chilli.lua"},
                {"Ajian Hub (Luarmor)", "https://api.luarmor.net/files/v4/loaders/359e97f8618e9008afe5f496184ebb7c.lua"},
                {"Void Hub", "https://raw.githubusercontent.com/VoidShell-null/VoidShell-Hub/refs/heads/main/Scripts/StealAnEgg.luau"},
                {"Zeroin Hub", "https://zeroinhub.com/api/script"},
            },
        },
        {
            title = "TSB",
            icon = "swords",
            buttons = {
                {"Auto farm", "https://gitlab.com/zkay404-group/ProjectYielding/-/raw/main/ZKPublicFarm"},
                {"Jnkie API Script (TSB)", "https://api.jnkie.com/api/v1/luascripts/public/52276846a0d8e73f3208d9206b7be7c8ea031f62e5707d45d0ec9abfdca35467/download"},
                {"Legends Battlegrounds", "https://raw.githubusercontent.com/solarastuff/legendsbattlegrounds/refs/heads/main/legendary.lua"},
                {"Phantasm Hub (TSB)", "https://raw.githubusercontent.com/ATrainz/Phantasm/refs/heads/main/Games/TSB.lua"},
            },
        },
        {
            title = "AOTR",
            icon = "swords",
            buttons = {
                {"Eclipse Hub", "https://api.luarmor.net/files/v4/loaders/1f179b0ee06c80b8ce8fdc93ccc55d16.lua"},
                {"Kira Hub", "https://raw.githubusercontent.com/ans974829-star/KiraScripts/refs/heads/main/Attack%20On%20Titan%20%3A%20Revolution"},
            },
        },
        {
            title = "Fisch",
            icon = "fish",
            buttons = {
                {"Space Hub", "https://raw.githubusercontent.com/ago106/SpaceHub/refs/heads/main/Multi"},
                {"Speed Hub X", "https://raw.githubusercontent.com/AhmadV99/Speed-Hub-X/main/Speed%20Hub%20X.lua"},
                {"Zenith Hub", "https://raw.githubusercontent.com/Zenith-Devs/Zenith-Hub/main/loader"},
                {"Disch Script V2", "https://raw.githubusercontent.com/hakariqScripts/disch2/refs/heads/main/disch%20script"},
                {"Nat Hub", "https://raw.githubusercontent.com/ArdyBotzz/NatHub/refs/heads/master/NatHub.lua"},
            },
        },
        {
            title = "King Legacy",
            icon = "crown",
            buttons = {
                {"Tsuo Hub", "https://raw.githubusercontent.com/Tsuo7/TsuoHub/main/king%20legacy"},
                {"Genesis Hub", "https://raw.githubusercontent.com/mainloadergg/GenesisHub/refs/heads/main/KingLegacy.lua"},
                {"OMG Hub", "https://raw.githubusercontent.com/Omgshit/Scripts/main/MainLoader.lua"},
                {"Wukong Hub", "https://raw.githubusercontent.com/duymanhm6-cyber/wukonghud/refs/heads/main/wukonghud"},
            },
        },
    }

    for _, section in ipairs(sections) do
        local tab = Window:Tab({
            Title = section.title,
            Icon = section.icon
        })

        for _, item in ipairs(section.buttons) do
            local name = item[1]
            local url = item[2]
            local beforeRun = item[3]

            tab:Button({
                Title = name,
                Desc = "Bấm để xem code bên trong script",
                Callback = function()
                    OpenViewer(name, url, beforeRun)
                end
            })
        end
    end

    --==============================================================
    -- 📞 NÚT LIÊN HỆ (Discord / TikTok / Roblox) — trong Trang chủ
    -- Roblox KHÔNG tự mở được trang web -> bấm nút là COPY link,
    -- link cũng hiện lên để m dán vào trình duyệt.
    --==============================================================
    -- Tra ID thật của acc Roblox (để làm link profile thẳng, lỗi thì dùng link tìm kiếm)
    local ROBLOX_PROFILE_LINK = "https://www.roblox.com/search/users?keyword=bjxjxha"
    task.spawn(function()
        pcall(function()
            local uid = Players:GetUserIdFromNameAsync("bjxjxha")
            if uid then
                ROBLOX_PROFILE_LINK = "https://www.roblox.com/users/" .. tostring(uid) .. "/profile"
            end
        end)
    end)

    local function ContactButton(tab, title, link, extraDesc)
        tab:Button({
            Title = title,
            Desc = extraDesc,
            Callback = function()
                pcall(function()
                    if setclipboard then
                        setclipboard(link)
                    end
                end)
                ShowInfo(title, link
                    .. "\n\n----------------------------------------"
                    .. "\n✔ Link đã được COPY vào clipboard."
                    .. "\n👉 Dán vào trình duyệt (Ctrl+V rồi Enter) để mở."
                    .. "\n(Roblox không tự mở được trang web nên phải copy thế này.)")
            end
        })
    end

    HomeTab:Paragraph({
        Title = "📞 Liên hệ",
        Desc = "Bấm nút bên dưới là link được copy, dán vào trình duyệt để mở."
    })

    ContactButton(HomeTab, "🎮 Discord Server", "https://discord.gg/4RGnAWArb", "Vào máy chủ Discord của t")
    ContactButton(HomeTab, "📱 TikTok: playercodon009", "https://www.tiktok.com/@playercodon009", "Xem TikTok của t")

    -- Nút Roblox: link profile thật (tra ID ở trên, tra xong thì link thẳng vào profile)
    HomeTab:Button({
        Title = "🧱 Roblox: bjxjxha",
        Desc = "Xem acc Roblox của t",
        Callback = function()
            local link = ROBLOX_PROFILE_LINK
            pcall(function()
                if setclipboard then
                    setclipboard(link)
                end
            end)
            ShowInfo("🧱 Roblox: bjxjxha", link
                .. "\n\n----------------------------------------"
                .. "\n✔ Link đã được COPY vào clipboard."
                .. "\n👉 Dán vào trình duyệt (Ctrl+V rồi Enter) để mở."
                .. "\n(Roblox không tự mở được trang web nên phải copy thế này.)")
        end
    })

    --==============================================================
    -- 💰 BẢNG GIÁ CÀY THUÊ (chữ) — trong Trang chủ
    --==============================================================
    local PRICE_TEXT = [[
💰 BẢNG GIÁ dịch vụ — H4XDARLING009 💰

🔹 lưu ý khi  sử dụng dịch vụ
•giá là bank không phải card /card thì sẽ đắt hơn bank nhé 

🔹 VŨ KHÍ / VẬT PHẨM:
• CDK ................. 15K
• YAMA ................ 15K
• TUSHITA ............. 15K
• SCT ................. 20K
• FOX LAMP ............ 30K
• TAM KIEM ............ 8K/1
• TTK ................. 30K
• MO NEO .............. 30K
• DRA STORM ........... 20K
• DRA HEART ........... 15K
• TIM VE TIKI ......... 30K
• TIM VE HYDRA ........ 35K
• FULL ĐẠI (Belt) ..... 25K

🔹 GIÁ NGUYÊN LIỆU (tùy độ hiếm):
• THƯỜNG .............. 10K-15K
• HIẾM ................ 15K-20K
• RẤT HIẾM ............ 20K-25K
• HUYỀN THOẠI ......... 25K
• 99 .................. 10K-25K

🔹 FIGHTING STYLE:
• Melle V2 ............ 10K/1
• Godhuman ............ 25K

🔹 BELI - FRAG:
• 10K = 10M Beli
• 10K = 15K Frag

🔹 UP RARE:
• V1 - V3 ............. 10K
• Cyborg .............. 15K
• Lấy Cyborg .......... 15K
• Up Gear Hóa Hình .... 5K
• Gear 1 .............. 5K
• Gear 2 .............. 10K
• Gear 3 .............. 15K

🔹 DRACO:
• Up Full Gear Draco .. 15K/1 Gear

🔹 LEVEL HAKI (đánh Indra):
• 1K = 70 level
• 1 Haki đánh rip ..... 10K
• 3 Haki đánh rip ..... 30K
• Màu: ĐỎ / HỒNG / TRẮNG

⚠️ LƯU Ý QUAN TRỌNG:
Trong thờI gian cày, AC vui lòng KHÔNG VÔ ACC.
Nếu vô sẽ bị HỦY ĐƠN và KHÔNG HOÀN TIỀN.

💵gamepass và perm fruit 
🔹 gamepass blox fruit
•ai cần mua ib discord hoặc tiktok tôi nha 
•giá tham khảo có nhu cầu thì mua 
•Boats=70k 
•x2 Boss Drops=
•+1Fruit Storage=80k 
•x2 Mastery=
•x2 Money=90k 
•Dark Blade=240k
•Fruit Notifier=530k

🔹perm fruit 
•shop đang fix chưa có giá cần thì ib

💵robux 120h
•10k bank=60 robux gamepass
•sau thuế thì còn 42 robux 
•lưu ý khi mua phải tạo sẵn gamepass đúng giá mua 

📩 Liên hệ đặt đơn:
• Discord: https://discord.gg/4RGnAWArb
• Tiktok: playercodon009
]]

    HomeTab:Button({
        Title = "💰 Bảng giá cày thuê",
        Desc = "Xem toàn bộ giá bằng chữ (bấm 📋 Copy để copy)",
        Callback = function()
            ShowInfo("Bảng giá cày thuê", PRICE_TEXT)
        end
    })
end, function(e)
    return e
end)

if not buildOk then
    -- Dọn cửa sổ WindUI bị dở (nếu có) để khỏi treo cái khung đen
    pcall(function()
        for _, root in ipairs(collectRoots()) do
            for _, sg in ipairs(root:GetChildren()) do
                if sg:IsA("ScreenGui") and sg.Name == "WindUI" then
                    sg:Destroy()
                end
            end
        end
    end)
    notify("Hub bị lỗi", "Chụp dòng này gửi t: " .. tostring(buildErr):sub(1, 140), 15)
    warn("[H4X Hub] LOI: " .. tostring(buildErr))
    return
end

-- Mọi thứ ok: nút — hoặc X ẩn menu -> hiện THANH NHỎ bo góc trên cùng, bấm thanh đó mở lại menu
-- (WindUI trên PC ko tự hiện nút mở lại, nên tự tạo thanh pill)
local PillGui = Instance.new("ScreenGui")
PillGui.Name = "H4XDARLING009_Pill"
PillGui.ResetOnSpawn = false
PillGui.DisplayOrder = 999999
PillGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
do
    local guiParent = nil
    pcall(function()
        if gethui then
            guiParent = gethui()
        else
            guiParent = game:GetService("CoreGui")
        end
    end)
    local parented = false
    if guiParent then
        parented = pcall(function()
            PillGui.Parent = guiParent
        end)
    end
    if not parented then
        PillGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
end

local Pill = Instance.new("Frame")
Pill.Name = "OpenPill"
Pill.Size = UDim2.new(0, 300, 0, 44)
Pill.Position = UDim2.new(0.5, 0, 0, 28)
Pill.AnchorPoint = Vector2.new(0.5, 0.5)
Pill.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Pill.BackgroundTransparency = 0.25
Pill.BorderSizePixel = 0
Pill.Visible = false
Pill.Parent = PillGui

-- bo tròn hết cỡ giống nút gốc của WindUI
local PillCorner = Instance.new("UICorner")
PillCorner.CornerRadius = UDim.new(1, 0)
PillCorner.Parent = Pill

-- viền mảnh có gradient xanh -> hồng giống nút gốc
local PillStroke = Instance.new("UIStroke")
PillStroke.Color = Color3.fromRGB(255, 255, 255)
PillStroke.Thickness = 1
PillStroke.Parent = Pill
local StrokeGrad = Instance.new("UIGradient")
StrokeGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(64, 201, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(232, 28, 255)),
})
StrokeGrad.Parent = PillStroke

-- nút bấm trong suốt phủ kín pill (bấm mở menu + kéo thả)
local PillBtn = Instance.new("TextButton")
PillBtn.Name = "Hit"
PillBtn.Size = UDim2.new(1, 0, 1, 0)
PillBtn.BackgroundTransparency = 1
PillBtn.Text = "H4XDARLING009 Hub"
PillBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
PillBtn.Font = Enum.Font.GothamMedium
PillBtn.TextSize = 17
PillBtn.AutoButtonColor = false
PillBtn.Parent = Pill

-- CHUỘT PHẢI vào pill = TẮT HẲN hub (xóa menu + pill + cửa sổ code)
local function shutdownHub()
    pcall(function()
        PillGui:Destroy()
    end)
    pcall(function()
        ViewerGui:Destroy()
    end)
    for _, root in ipairs(collectRoots()) do
        pcall(function()
            for _, sg in ipairs(root:GetChildren()) do
                if sg:IsA("ScreenGui") and sg.Name == "WindUI" then
                    sg:Destroy()
                end
            end
        end)
    end
    notify("H4XDARLING009 Hub", "Đã tắt hub", 3)
end

-- bấm trái mở lại menu + kéo thả pill (kéo ra chỗ khác cho đỡ vướng)
do
    local dragging = false
    local dragMoved = false
    local dragStart = nil
    local startPos = nil

    PillBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton2 then
            shutdownHub()
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragMoved = false
            dragStart = input.Position
            startPos = Pill.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    PillBtn.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            if math.abs(delta.X) + math.abs(delta.Y) > 6 then
                dragMoved = true -- đã kéo, lần thả này ko tính là bấm
            end
            Pill.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)

    PillBtn.MouseButton1Click:Connect(function()
        if dragMoved then
            return
        end
        Pill.Visible = false
        pcall(function()
            if WindWindow and type(WindWindow.Open) == "function" then
                WindWindow:Open()
            end
        end)
    end)
end

-- Ghi đè Open/Close/Destroy của WindUI để đồng bộ thanh pill:
-- nút — gọi Close -> menu ẩn + pill hiện
-- bấm pill -> Open -> menu hiện + pill ẩn
-- nút X -> WindUI hỏi "Close Window?" (giữ nguyên) -> bấm Close Window = TẮT HẲN TẤT CẢ
if WindWindow and type(WindWindow.Close) == "function" and type(WindWindow.Open) == "function" then
    local origClose = WindWindow.Close
    local origOpen = WindWindow.Open
    pcall(function()
        WindWindow.Close = function(self)
            origClose(self)
            Pill.Visible = true
        end
        WindWindow.Open = function(self)
            origOpen(self)
            Pill.Visible = false
        end
        if type(WindWindow.Destroy) == "function" then
            WindWindow.Destroy = function(self)
                -- tắt hẳn hub: đóng cửa sổ rồi xóa hết (menu WindUI + pill + cửa sổ code)
                pcall(origClose, self)
                shutdownHub()
            end
        end
    end)
end

-- Mọi thứ ok: báo phiên bản
notify("H4XDARLING009 Hub", "v3.0", 4)
print("[H4X Hub] v3.0")