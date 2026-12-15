--!strict
-- ZOTHX UNIVERSAL — Loader
-- Delta executor (Android)
-- Entry point: loadstring(game:HttpGet("https://raw.githubusercontent.com/USERNAME/zothx-universal/main/Loader.luau"))()

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local CONFIG = {
    USERNAME = "anonimm2211o-sys",        -- ganti dengan username GitHub lu
    REPO = "ZothXploit",     -- ganti dengan nama repo lu
    BRANCH = "refs/head/main",
}

local BASE_URL = `https://raw.githubusercontent.com/{CONFIG.USERNAME}/{CONFIG.REPO}/{CONFIG.BRANCH}`

local function notify(title: string, text: string)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = 4,
        })
    end)
end

local function fetchAndRun(path: string, label: string): boolean
    local url = `{BASE_URL}/{path}`
    local ok, response = pcall(function()
        return game:HttpGet(url)
    end)

    if not ok then
        warn(`[ZOTHX] Fetch failed for {label}: {tostring(response)}`)
        return false
    end

    local fn, compileErr = loadstring(response)
    if not fn then
        warn(`[ZOTHX] Compile failed for {label}: {tostring(compileErr)}`)
        return false
    end

    local ran, runtimeErr = pcall(fn)
    if not ran then
        warn(`[ZOTHX] Runtime failed for {label}: {tostring(runtimeErr)}`)
        return false
    end

    return true
end

-- 1. Shared helpers dulu (module lain butuh ini)
local helpersOk = fetchAndRun("Shared/Helpers.luau", "Helpers")

-- 2. GUI (harus sebelum module, karena module butuh tabFrames)
local guiOk = fetchAndRun("ZothxGui.luau", "ZothxGui")

if not guiOk then
    notify("ZOTHX", "GUI load failed. Aborting.")
    return
end

-- 3. Tunggu GUI siap (intro animation selesai)
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local gui = playerGui:WaitForChild("ZothxGui", 15)

if not gui then
    notify("ZOTHX", "GUI not found after load.")
    return
end

-- Tunggu Main visible (intro selesai)
local main = gui:WaitForChild("Main", 30)
if main then
    local startTime = os.clock()
    while not main.Visible and os.clock() - startTime < 30 do
        task.wait(0.2)
    end
end

-- 4. Load modules satu per satu
local MODULES = {
    { path = "Modules/CombatMenu.luau", label = "Combat" },
    { path = "Modules/VisualMenu.luau", label = "Visual" },
    { path = "Modules/ExploitMenu.luau", label = "Exploit" },
    { path = "Modules/BypassMenu.luau", label = "Bypass" },
    { path = "Modules/SettingMenu.luau", label = "Setting" },
    { path = "Modules/DashboardMenu.luau", label = "Dashboard" },
    { path = "Modules/CreditMenu.luau", label = "Credit" },
}

local loadedCount = 0
local failedModules: { string } = {}

for _, mod in MODULES do
    local ok = fetchAndRun(mod.path, mod.label)
    if ok then
        loadedCount += 1
    else
        table.insert(failedModules, mod.label)
    end
    task.wait(0.1) -- kasih jeda antar module biar gak spike
end

-- 5. Notifikasi hasil
if #failedModules == 0 then
    notify("ZOTHX", `Loaded {loadedCount}/{#MODULES} modules.`)
else
    notify("ZOTHX", `Loaded {loadedCount}/{#MODULES}. Failed: {table.concat(failedModules, ", ")}`)
end

warn(`[ZOTHX] Loader done. Helpers: {helpersOk}, GUI: {guiOk}, Modules: {loadedCount}/{#MODULES}`)
