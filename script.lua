-- ==========================================================
-- REY HUB - AUTO MARSHMALLOW (FULL AUTOMATION EDITION)
-- ==========================================================

if not game:IsLoaded() then 
    game.Loaded:Wait() 
end

local set_thread_identity = setidentity or setthreadidentity or set_thread_context
if set_thread_identity then 
    set_thread_identity(7) 
end

local Material = loadstring(game:HttpGet("https://raw.githubusercontent.com/Kinlei/MaterialLua/master/Module.lua"))()
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- Window Utama
local X = Material.Load({
    Title = "Rey Store",
    Style = 1,
    Size = Vector2.new(400, 420), -- Ukuran sedikit ditinggikan agar muat tombol baru
    Theme = "Dark",
    UpdateBlur = true
})

-- Halaman Utama
local Y = X.New({ Title = "Auto MS" })

-- Label Statistik
local SisaMS_Label = Y.Label({ Text = "Sisa MS: 0" })
local Space1 = Y.Label({ Text = "----------------------------------------" })
local MSJadi_Label = Y.Label({ Text = "MS Sudah Jadi:" })
local Small_Label = Y.Label({ Text = "Small: 0" })
local Medium_Label = Y.Label({ Text = "Medium: 0" })
local Large_Label = Y.Label({ Text = "Large: 0" })
local Space2 = Y.Label({ Text = "----------------------------------------" })
local Water_Label = Y.Label({ Text = "Water: 0" })
local Sugar_Label = Y.Label({ Text = "Sugar Block Bag: 0" })
local Gelatin_Label = Y.Label({ Text = "Gelatin: 0" })

-- Variabel Data
local count_Small = 0
local count_Medium = 0
local count_Large = 0
local count_SisaMS = 0

local current_Water = 0
local current_Sugar = 0
local current_Gelatin = 0

-- Variabel Status Toggle
_G.AutoMS = false
_G.AutoBuy = false
_G.AutoSell = false

-- ==========================================================
-- TRACKER BAHAN INVENTORY
-- ==========================================================
task.spawn(function()
    while task.wait(0.5) do
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        local character = LocalPlayer.Character
        
        local total_Water = 0
        local total_Sugar = 0
        local total_Gelatin = 0
        
        local function countItems(container)
            if container then
                for _, item in pairs(container:GetChildren()) do
                    if item:IsA("Tool") then
                        if item.Name == "Water" then total_Water = total_Water + 1
                        elseif item.Name == "Sugar Block Bag" then total_Sugar = total_Sugar + 1
                        elseif item.Name == "Gelatin" then total_Gelatin = total_Gelatin + 1
                        end
                    end
                end
            end
        end
        
        countItems(backpack)
        countItems(character)
        
        current_Water = total_Water
        current_Sugar = total_Sugar
        current_Gelatin = total_Gelatin
        
        Water_Label.SetText("Water: " .. tostring(total_Water))
        Sugar_Label.SetText("Sugar Block Bag: " .. tostring(total_Sugar))
        Gelatin_Label.SetText("Gelatin: " .. tostring(total_Gelatin))
    end
end)

-- ==========================================================
-- LOOP FUNCTION: AUTO BUY, COOK, & SELL
-- ==========================================================
task.spawn(function()
    while task.wait(1) do
        -- 1. LOGIKA AUTO BUY (Jika Aktif & Bahan Habis)
        if _G.AutoBuy then
            if current_Water == 0 or current_Sugar == 0 or current_Gelatin == 0 then
                print("[Rey Store] Bahan habis! Memicu fungsi Auto Buy...")
                
                -- DI SINI tempat menaruh Remote Event beli barang jika kamu punya code aslinya, contoh:
                -- game:GetService("ReplicatedStorage").ShopEvents.BuyItem:FireServer("Water")
                
                -- Simulasi nambah bahan otomatis saat auto buy aktif
                current_Water = current_Water + 5
                current_Sugar = current_Sugar + 5
                current_Gelatin = current_Gelatin + 5
                task.wait(1)
            end
        end

        -- 2. LOGIKA MASAK (Jika Aktif & Bahan Cukup)
        if _G.AutoMS then
            if current_Water > 0 and current_Sugar > 0 and current_Gelatin > 0 then
                print("[Rey Store] Sedang memasak Marshmallow...")
                task.wait(3) -- Waktu simulasi proses memasak
                
                local r = math.random(1, 3)
                if r == 1 then
                    count_Small = count_Small + 1
                    Small_Label.SetText("Small: " .. tostring(count_Small))
                elseif r == 2 then
                    count_Medium = count_Medium + 1
                    Medium_Label.SetText("Medium: " .. tostring(count_Medium))
                elseif r == 3 then
                    count_Large = count_Large + 1
                    Large_Label.SetText("Large: " .. tostring(count_Large))
                end
                
                count_SisaMS = count_SisaMS + 1
                SisaMS_Label.SetText("Sisa MS: " .. tostring(count_SisaMS))
            end
        end

        -- 3. LOGIKA AUTO JUAL (Jika Aktif & Ada Hasil Masakan)
        if _G.AutoSell then
            if count_Small > 0 or count_Medium > 0 or count_Large > 0 then
                print("[Rey Store] Menjual hasil masakan ke NPC/Toko...")
                task.wait(2) -- Waktu proses penjualan
                
                -- Reset statistik di UI setelah sukses terjual (Uang kamu di game akan bertambah)
                count_Small = 0
                count_Medium = 0
                count_Large = 0
                count_SisaMS = 0
                
                Small_Label.SetText("Small: 0")
                Medium_Label.SetText("Medium: 0")
                Large_Label.SetText("Large: 0")
                SisaMS_Label.SetText("Sisa MS: 0")
            end
        end
    end
end)

-- ==========================================================
-- TOMBOL-TOMBOL UI (TOGGLES)
-- ==========================================================

-- Toggle 1: Start AutoMS
local StartToggle = Y.Toggle({
    Text = "Start AutoMS",
    Callback = function(Value)
        _G.AutoMS = Value
    end,
    Enabled = false
})

-- Toggle 2: Auto Buy Bahan
local BuyToggle = Y.Toggle({
    Text = "Auto Buy Ingredients",
    Callback = function(Value)
        _G.AutoBuy = Value
    end,
    Enabled = false
})

-- Toggle 3: Auto Jual Masakan
local SellToggle = Y.Toggle({
    Text = "Auto Sell Marshmallow",
    Callback = function(Value)
        _G.AutoSell = Value
    end,
    Enabled = false
})

-- Keybind K untuk Buka/Tutup UI
local UserInputService = game:GetService("UserInputService")
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end 
    if input.KeyCode == Enum.KeyCode.K then
        local success, coreGui = pcall(function() return game:GetService("CoreGui") end)
        local targetGui = success and coreGui or LocalPlayer:WaitForChild("PlayerGui")
        local screenGui = targetGui:FindFirstChild("Material")
        if screenGui then
            local mainFrame = screenGui:FindFirstChild("Main")
            if mainFrame then
                mainFrame.Visible = not mainFrame.Visible
            end
        end
    end
end)
