-- Date: 31/12/2025
-- 99% of people are here just to skid this, but if you are that 1%, enjoy reading this code and/or learning from it
-- if youre a Forsaken dev FUCK OFF!! talking to you voxov
function GetService(n)
    return game:GetService(n)
end

if gethui():FindFirstChild('CatLoadGui') then
    return warn('the script is loading')
end

local ok = Instance.new("ScreenGui")
ok.Name = "CatLoadGui"
ok.ResetOnSpawn = false
ok.IgnoreGuiInset = true
ok.Parent = gethui()

local femboy = Instance.new("TextLabel")
femboy.BackgroundTransparency = 1
femboy.AnchorPoint = Vector2.new(0.5, 0)
femboy.Position = UDim2.new(0.5, 0, 0, 0)
femboy.Size = UDim2.new(1, 0, 0, 20)
femboy.AutomaticSize = Enum.AutomaticSize.X
femboy.Font = Enum.Font.Gotham
femboy.TextColor3 = Color3.new(1, 1, 1)
femboy.TextStrokeColor3 = Color3.new(0, 0, 0)
femboy.TextStrokeTransparency = 0
femboy.TextScaled = true
femboy.Visible = true
femboy.Parent = ok
femboy.Text = 'Catsaken is loading. Be patient as this can freeze your screen for up to 10 seconds.'

do
    local e = identifyexecutor():lower()
    _G.SmoothScrollSupported = not (e:find('volt') or e:find('madium')) and not _G.DisableSmoothScroll
    print('smooth scrolling:', _G.SmoothScrollSupported)
end

if not workspace:GetAttribute('ClientLoaded') then
    warn('Catsaken is waiting for Forsaken to load')
    GetService("StarterGui"):SetCore("SendNotification", {
        Title = 'Catsaken';
        Text = 'Waiting for Forsaken to load',
        Duration = 10;
        Button1 = "ok";
    })
    repeat task.wait() until workspace:GetAttribute('ClientLoaded')
    print('Forsaken loaded ..')
end

local Env = setmetatable({}, {
    __index = function(_, k)
        return getgenv()[k]
    end,
    __newindex = function(_, k, v)
        getgenv()[k] = v
    end
})

local _Connections = {}
local function connect(rbxscriptsignal, k, f)
    if f == nil then
        f = k
        k = 'Connect'
    end
    local res = rbxscriptsignal[k](rbxscriptsignal, f)
    _Connections[#_Connections+1] = res
    return res
end

function newkVmode(p)
    return setmetatable(p or {}, {__mode = 'kv'})
end

function __SCRIPT()

local LOAD_START = tick()
-- patcher
function deepcopy(t)
    if type(t) ~= "table" then return t end
    local copy = {}
    for k, v in pairs(t) do
        copy[deepcopy(k)] = deepcopy(v)
    end
    return setmetatable(copy, getmetatable(t))
end
if isfile('catsakenconfigs.json') and not isfile("catsakenconfigfix.txt") then
    local newconfigs = deepcopy(GetService("HttpService"):JSONDecode(readfile('catsakenconfigs.json')))
    for i,v in pairs(newconfigs) do
        if v ~= "[]" then
            for ii,vv in pairs(v) do
                if vv.CurrentOption then
                    local updated = {}
                    for jj,ee in pairs(vv.CurrentOption) do
                        if ee == true then
                            updated[#updated+1] = jj
                        end
                    end
                    vv.CurrentOption = updated
                end
            end
        end
    end
    writefile("catsakenconfigs.json", GetService("HttpService"):JSONEncode(newconfigs))
end
writefile("catsakenconfigfix.txt", "")
if isfile('catsakenconfigs.json') and not isfile("catsakenconfigfix2.txt") then
    writefile("catsakenconfigs.json", readfile('catsakenconfigs.json')
        :gsub('"currentcfgname":{"CurrentOption"', '"currentcfgname":{"CurrentValue"')
        :gsub('"currentcfgname":{"CurrentValue":%[""%]', '"currentcfgname":{"CurrentValue":""')
    )
end
writefile("catsakenconfigfix2.txt", "")

function fixcolorpickers(f)
    for i, v in pairs(f) do
        if typeof(v) == 'table' and v.Color then
            v.Color = formatclr(v.Color)
        end
    end
    return f
end

_G.LUNAR_BACKGROUND = "https://github.com/aibabylaugh/catsaken/raw/main/ThisCat.jpg"
_G.LUNAR_TITLE = nil
_G.SINGLE_COLUMNS = false
_G.TAB_WIDTH = nil
_G.UNLOCK_TP_ALL = false
_G.UNLOCK_AC_DISABLER = false
_G.UNLOCK_AZURE_FEATUREZ = true
_G.ESP_HPBAR_MIN_MAGNITUDE = 100
local defaulttitle = 'Catsaken' .. (ShouldUseOldUI and '[V4.1]' or ' (but something is different)')

local ShouldUseOldUI = isfile("BOOL_CATSAKEN_OLDUI")
if Env.catsakenexecuted then
    Env.Rayfield:Notify({Title = "Catsaken", Content = "Already loaded, Reloading script...", Duration = 5})
    return Env.CATSAKEN_UNLOAD(), __SCRIPT()
end
Env.catsakenexecuted = true

local Hooks = {}
local rHookFunction = hookfunction
local fakehookfunc = newcclosure(function(Func, New)
    if not Func then
        return warn('hookfunction: missing function argument')
    end
    xpcall(function()
        print("[hooks] Replacing", debug.info(Func, "s") .. "/" .. tostring(debug.info(Func, "n")))
    end, function()
        print("[hooks] print failed (hookfunction)")
    end)
    Hooks[Func] = New
    return rHookFunction(Func, New)
end)
local hookfunction = fakehookfunc
local rRestoreFunction = restorefunction
local fakerestorefunc = newcclosure(function(Func)
    xpcall(function()
        print("[hooks] Restoring", debug.info(Func, "s") .. "/" .. tostring(debug.info(Func, "n")))
    end, function()
        print("[hooks] print failed (restorefunction)")
    end)
    Hooks[Func] = nil
    return rRestoreFunction(Func)
end)
local restorefunction = fakerestorefunc

-- Top variables (Why does ts have it's own section)
local Unloaded  = false
local UpdateRate = 0.3
local GET_UPVAL = debug.getupvalue
local SET_UPVAL = debug.setupvalue

-- Services
local LogService             = GetService("LogService")
local ContentProvider        = GetService('ContentProvider')
local Lighting               = GetService('Lighting')
local RunService             = GetService('RunService')
local HttpService            = GetService('HttpService')
local Players                = GetService('Players')
local ReplicatedStorage      = GetService('ReplicatedStorage')
local Stats                  = GetService('Stats')
local TweenService           = GetService('TweenService')
local VirtualInputManager    = GetService('VirtualInputManager')
local GuiService             = GetService('GuiService')
local UserInputService       = GetService('UserInputService')
local PathfindingService     = GetService("PathfindingService")
local ContextActionService   = GetService('ContextActionService')
local TextChatService        = GetService("TextChatService")
local ProximityPromptService = GetService('ProximityPromptService')
local LocalPlayer            = Players.LocalPlayer
local PlayerGui              = LocalPlayer:WaitForChild("PlayerGui")

-- Game module variables
local ForsakenAssets    = ReplicatedStorage.Assets
local ForsakenModules   = ReplicatedStorage.Modules
local PlayerSystems     = ReplicatedStorage.Systems.Player
local CharacterSystems  = ReplicatedStorage.Systems.Character
local Network           = ForsakenModules.Network.Network
local KillerSkinsPath   = ForsakenAssets.Skins.Killers
local MainKillersPath   = ForsakenAssets.Killers
local SurvivorSkinsPath = ForsakenAssets.Skins.Survivors
local MainSurvivorsPath = ForsakenAssets.Survivors

-- Player modules
local SprintModule         = require(CharacterSystems.Game.Sprinting)
local DirectionalSpeed     = require(CharacterSystems.QualityOfLife.DirectionalSpeed)
local ShiftLockModule      = require(PlayerSystems.Game.SmoothShiftLock)
local CharacterReplication = require(PlayerSystems.Game.CharacterReplication)
local GetMousePos          = require(PlayerSystems.Miscellaneous.GetPlayerMousePosition).GetMousePos
local SidebarHandler       = require(PlayerSystems.UI.SidebarHandler)
local PlayerControls       = require(LocalPlayer.PlayerScripts:WaitForChild("PlayerModule")):GetControls()

-- Minigame modules
local FlowInput        = require(PlayerSystems.Game.Minigames.FlowClientMinigame.FlowInput)
local ConnectInput     = require(PlayerSystems.Game.Minigames.ConnectClientMinigame.ConnectInput)
local GearInput        = require(PlayerSystems.Game.Minigames.GearClientMinigame.GearInput)
local GearClientModule = require(PlayerSystems.Game.Minigames.GearClientMinigame)
local LockBoardClient  = require(PlayerSystems.Game.Minigames.LockClientMinigame)
local GearClient       = require(PlayerSystems.Game.Minigames.GearClientMinigame)
local FlowBoard        = require(ForsakenModules.Minigames.FlowBoard)
local ConnectBoard     = require(ForsakenModules.Minigames.ConnectBoard)
local LockBoard        = require(ForsakenModules.Minigames.LockBoard)

-- Utility/Miscallenous modules
local DeviceModule      = require(ForsakenModules.Utilities.Device)
local PlayerlistHandler = require(ForsakenModules.Utilities.PlayerList)
local TopbarPlus        = require(ForsakenModules.Utilities.Icon)
local Util              = require(ForsakenModules.Utilities.Util)
local TableUtils        = require(ForsakenModules.Utilities.TableUtils)
local Ragdolls          = require(ForsakenModules.Rendering.Ragdolls)
local ActorsModule      = require(ForsakenModules.Gameplay.Actors)
local SoundsModule      = require(ForsakenModules.Rendering.Sounds)

-- Character modules
local VeeronicaConfig   = require(MainSurvivorsPath.Veeronica.Config)
local DusekkarBehavior  = require(MainSurvivorsPath.Dusekkar.Behavior)
local DusekkarConfig    = require(MainSurvivorsPath.Dusekkar.Config)
local GuestConfig       = require(MainSurvivorsPath.Guest1337.Config)
local ShedletskyConfig  = require(MainSurvivorsPath.Shedletsky.Config)
local JaneDoeConfig     = require(MainSurvivorsPath.JaneDoe.Config)
local TaphConfig        = require(MainSurvivorsPath.Taph.Config)
local NoliConfig        = require(MainKillersPath.Noli.Config)
local NosConfig         = require(MainKillersPath.Nosferatu.Config)
local SixerConfig       = require(MainKillersPath.Sixer.Config)
local c00lkiddConfig    = require(MainKillersPath.c00lkidd.Config)
local AzureConfig       = require(MainKillersPath.Azure.Config)
local AzureQTE          = require(MainKillersPath.Azure.Config.cl_WorkaroundModules.cl_ConstructQTE)
local DoeConfig         = require(MainKillersPath.JohnDoe.Config)
local VeeronicaBehavior = MainSurvivorsPath.Veeronica.Behavior

-- Assets
local ItemImages, DeviceImages = {
    require(ForsakenAssets.Items.BloxyCola.Config).Icon,
    require(ForsakenAssets.Items.Medkit.Config).Icon,
}, {
    PC = "rbxassetid://135066638879377",
    Mobile = "rbxassetid://89227325753198",
    Console = "rbxassetid://118447973769044",
    Unknown = "rbxassetid://89227325753198",
}

-- Effects
local StatusEffects         = ForsakenModules.Schematics.StatusEffects
local Effects_Slowness      = require(StatusEffects.Slowness)
local Effects_Subspace      = require(StatusEffects.SurvivorExclusive.Subspaced)
local Effects_Blindness     = require(StatusEffects.Blindness)
local Effects_Glitched      = require(StatusEffects.KillerExclusive.Glitched)
local Effects_Slateskin     = require(StatusEffects.Slateskin)
local Effects_Nausea        = require(StatusEffects.Nausea)
local Effects_Stunned       = require(StatusEffects.Stunned)
local Effects_Exhausted     = require(StatusEffects.Exhausted)
local Effects_Hallucination = require(StatusEffects.KillerExclusive.Hallucination)

-- Miscallenous vars
local TemporaryUI      = LocalPlayer.PlayerGui.TemporaryUI
local PlayerInfoUI     = TemporaryUI:FindFirstChild('PlayerInfo')
local Camera           = workspace.CurrentCamera
local IngamePlayers    = workspace.Players
local Survivors        = IngamePlayers.Survivors
local Killers          = IngamePlayers.Killers
local Spectators       = IngamePlayers.Spectating
local RealDevice       = _G.RealDevice or LocalPlayer:GetAttribute('Device')
local wait             = task.wait
local Images           = {}
local IsVelocity       = identifyexecutor():lower():find('velocity')
local IsPotass         = identifyexecutor():lower():find('potassium')
local OldWarn          = warn
local OldPrint         = print
local CoreGui          = GetService('CoreGui')
local IsMobile         = UserInputService.TouchEnabled == true and UserInputService.KeyboardEnabled == false
local JaneDoeDocMesh   = 'rbxassetid://116433898437270'
local JaneDoeRingMesh  = 'rbxassetid://81503280733693'
local rt               = PlayerGui:WaitForChild('RoundTimer'):WaitForChild('Main')
DoeConfig.CorruptEnergyWindup = 2
local function warn(...) return OldWarn('[Catsaken]', ...) end
local function print(...) return OldPrint('[Catsaken]', ...) end
local SFXDisabled = false
local NetworkModule = require(Network)
_G.RealDevice = RealDevice

if Env.CATSAKEN_SBS then
    SidebarHandler = Env.CATSAKEN_SBS
end

-- Debug rejoin
UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
    if gameProcessedEvent then return end
    if input.KeyCode == Enum.KeyCode.Backspace then
        if UserInputService:IsKeyDown(Enum.KeyCode.Delete) and UserInputService:IsKeyDown(Enum.KeyCode.KeypadMultiply) then
            GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer, GetService("TeleportService"):GetLocalPlayerTeleportData())
        end
    end
end)

function arePartsTouching(p7, p8) -- Line: 33
    local OverlapParams_new_ret = OverlapParams.new();
    OverlapParams_new_ret.FilterType = Enum.RaycastFilterType.Include;
    OverlapParams_new_ret.FilterDescendantsInstances = { p8 };

    for _, v in workspace:GetPartsInPart(p7, OverlapParams_new_ret) do
        if v == p8 then
            return true;
        end;

        warn("something is very wrong here");
    end;

    return false;
end;

function LineOfSight(localchar, target) -- this is p much stolen from Modules.Gameplay.Hitboxes
    local QueryHitbox = target:FindFirstChild("QueryHitbox");
    local RaycastParams_new_ret = RaycastParams.new();
    RaycastParams_new_ret.FilterType = Enum.RaycastFilterType.Exclude;
    RaycastParams_new_ret.FilterDescendantsInstances = { workspace.Players, target };
    RaycastParams_new_ret.CollisionGroup = target.PrimaryPart.CollisionGroup;

    local ray = workspace:Raycast(localchar.QueryHitbox.Position, target.QueryHitbox.Position - localchar.QueryHitbox.Position, RaycastParams_new_ret)
    if ray and ray.Instance then
        return false;
    end

    return true
end;

function formatclr(color)
    return table.concat({color:ToHSV()}, '/')
end

function PlaySound(...)
    if Unloaded or SFXDisabled then return end
    local old = getthreadidentity()
    setthreadidentity(2)
    SoundsModule:Play(...)
    setthreadidentity(old)
end

function safehttpget(url, retry)
    local n = tick()
    local result
    task.spawn(function()
        local s, r = pcall(function()
            return http.request({
                Url = url,
                Method = 'GET',
                Headers = {
                    ['content-type'] = 'application/json'
                }
            }).Body
        end)
        if not (s and type(r) == "string") then
            local s2, res = pcall(request, {Url = url, Method = "GET"})
            if s2 and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
                s, r = true, res.Body
            end
        end
        if not (s and type(r) == "string") then
            --[[if not LPH_OBFUSCATED then
                warn("link that failed:", url)
            end]]
            GetService("StarterGui"):SetCore("SendNotification", {
                Title = "Catsaken",
                Text = "errored when requesting! script may break, try reload\nTHIS IS NOT THE SCRIPTS FAULT",
                Duration = 15;
            })
        else
            result = r
        end
    end)
    repeat 
        if tick() - n >= 10 then
            --[[if not LPH_OBFUSCATED then
                warn("link that failed:", url)
            end]]
            if not Unloaded then --[[GetService("StarterGui"):SetCore("SendNotification", {
                Title = "Catsaken",
                Text = "failed to request!" .. (retry and ' retrying...' or ' if script breaks, try reload\nTHIS IS NOT THE SCRIPTS FAULT'),
                Duration = 7;
            })]] end
            return retry and safehttpget(url, retry) or nil
        end
        wait()
    until result or unloaded
    return result;
end

function randomstring(l)
    local str = ""
    local chars = ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"):split("")
    for i = 1, l or 16 do
        str = str .. chars[math.random(1, #chars)]
    end
    return str
end

local function onkick(msg)
    Unload()
end

local function errorcore(text)
    pcall(QUITLOADING)
    GetService("StarterGui"):SetCore("SendNotification", {
        Title = 'Error';
        Text = (tostring(text)) .. '\ntry reloading the script',
        Duration = 10;
        Button1 = "ok";
    })
end

local gotkicked = false
GuiService.ErrorMessageChanged:Connect(function(message)
    if Unloaded then return end
    if gotkicked then return end
    local text = CoreGui:WaitForChild("RobloxPromptGui"):WaitForChild("promptOverlay"):WaitForChild("ErrorPrompt"):WaitForChild("MessageArea"):WaitForChild("ErrorFrame"):WaitForChild("ErrorMessage").Text
    if text:lower():find("you have been kicked by this experience") then
        gotkicked = true
        if text:find('ForsakenCheatKiller') then
            onkick(msg)
        end
    end
end)

local FullbrightModule = (function()
    local Config = {
        Brightness = 1,
        ClockTime = 14,
        FogEnd = 100000,
        GlobalShadows = false,
        OutdoorAmbient = Color3.fromRGB(128, 128, 128),
    }
    local Fullbright = {}
    local enabled = false
    local orig = {}
    local stashed = {}
    local conns = {}

    local function stash(atm)
        if stashed[atm] then return end
        stashed[atm] = true
        pcall(function() atm.Parent = nil end)
    end

    function Fullbright.Enable()
        if enabled then return end
        enabled = true

        for prop, val in pairs(Config) do
            orig[prop] = Lighting[prop]
            Lighting[prop] = val
            table.insert(conns, Lighting:GetPropertyChangedSignal(prop):Connect(function()
                local cur = Lighting[prop]
                if cur ~= val then
                    orig[prop] = cur
                    Lighting[prop] = val
                end
            end))
        end

        for _, c in ipairs(Lighting:GetChildren()) do
            if c:IsA("Atmosphere") then stash(c) end
        end
        table.insert(conns, Lighting.ChildAdded:Connect(function(c)
            if c:IsA("Atmosphere") then stash(c) end
        end))
    end

    function Fullbright.Disable()
        if not enabled then return end
        enabled = false

        for _, c in ipairs(conns) do c:Disconnect() end
        table.clear(conns)

        for prop, val in pairs(orig) do
            Lighting[prop] = val
        end
        table.clear(orig)

        for atm in pairs(stashed) do
            pcall(function() atm.Parent = Lighting end)
        end
        table.clear(stashed)
    end

    function Fullbright.Toggle()
        if enabled then Fullbright.Disable() else Fullbright.Enable() end
        return enabled
    end

    function Fullbright.IsEnabled()
        return enabled
    end

    return Fullbright
end)()

if (not isfolder('Catsaken')) then
    warn("creating catsaken folder")
    makefolder('Catsaken')
end

if (not isfile('Catsaken/catsaken_bg.png')) then
    writefile("Catsaken/catsaken_bg.png", safehttpget("https://github.com/aibabylaugh/catsaken/raw/main/catsaken2.png"))
end

if (not isfile('Catsaken/catsaken_menuimg.png')) then
    writefile("Catsaken/catsaken_menuimg.png", safehttpget("https://github.com/aibabylaugh/catsaken/raw/main/1463865573845897269.png"))
end

if (not isfile('Catsaken/catsaken_mesh.png')) then
    writefile("Catsaken/catsaken_mesh.png", safehttpget("https://github.com/aibabylaugh/catsaken/raw/main/catsaken3.webp"))
end

local host = "https://github.com/lunar-repo/pic/raw/main/"
if not isfile("banner.png") then
    writefile("banner.png", safehttpget(host .. "banner.png"))
end

-- entire gui module
local SaveFileName = (isfile('catsakentemploadconfig.txt') and readfile('catsakentemploadconfig.txt')) or (isfile("catsakenautoload.txt") and readfile("catsakenautoload.txt")) or ("catsaken-default-" .. LocalPlayer.Name .. ".json")
local SaveTable = {}
local IconsLoadSuccess, Icons = (function()
    if isfile('Catsaken/LucideIcons_V1.lua') then
        return true, loadfile('Catsaken/LucideIcons_V1.lua')()
    else
        local Icons = safehttpget("https://raw.githubusercontent.com/aibabylaugh/catsaken-real-script-not-assets/refs/heads/main/lucide.lua", true)
        if Icons then
            writefile('Catsaken/LucideIcons_V1.lua', Icons)
            Icons = loadstring(Icons)()
            return true, Icons
        else
            Unloaded = true
            return false, errorcore("External module(3) failed to load") 
        end
    end
    return Icons
end)()
if not IconsLoadSuccess then return end

local function getIcon(name)
    if typeof(name) == 'number' then
        name = 'rbxassetid://' .. name
    end
    if tostring(name):find("rbxasset") then
        local asset = {
            id = name,
            imageRectSize = Vector2.new(0,0),
            imageRectOffset = Vector2.new(0,0),
        }

        return asset
    end
    name = string.match(string.lower(name), "^%s*(.*)%s*$")
    local sizedicons = Icons['48px']
    local r = sizedicons[name]

    if not r then return end

    local rirs = r[2]
    local riro = r[3]

    local irs = Vector2.new(rirs[1], rirs[2])
    local iro = Vector2.new(riro[1], riro[2])

    local asset = {
        id = "rbxassetid://" .. r[1],
        imageRectSize = irs,
        imageRectOffset = iro,
    }

    return asset
end
local ui_disconnectables = {}
local mainuimodule = not ShouldUseOldUI and (function() 
    if isfile("catsakenconfigs.json") then
        print("catsakenconfigs.json exists, loading " .. SaveFileName)
        SaveTable = HttpService:JSONDecode(readfile("catsakenconfigs.json"))[SaveFileName] or {}
    else
        warn("Creating a default config (" .. SaveFileName .. ")")
        writefile("catsakenconfigs.json", HttpService:JSONEncode({[SaveFileName] = {}}))
    end

    local Library = {
        AccentColorChanged = Instance.new("BindableEvent")
    }

    local accent = Color3.fromRGB(255, 190, 80)
    local accentShades = {}
    local accentBindings = {}

    do
        local baseH, baseS, baseV = accent:ToHSV()
        for name, color in pairs({
            alt = Color3.fromRGB(255, 173, 80),
            hover = Color3.fromRGB(255, 150, 30),
            mid = Color3.fromRGB(245, 159, 39),
            dark = Color3.fromRGB(140, 85, 15),
            dark2 = Color3.fromRGB(160, 100, 15),
            deep = Color3.fromRGB(110, 65, 5),
            light = Color3.fromRGB(255, 200, 110),
        }) do
            local h, s, v = color:ToHSV()
            accentShades[name] = {h - baseH, s / baseS, v / baseV}
        end
    end

    local accentOverrides = {}

    local function Accent(shade)
        local override = shade and accentOverrides[shade]
        if override then return override end
        local offset = shade and accentShades[shade]
        if not offset then return accent end
        local h, s, v = accent:ToHSV()
        return Color3.fromHSV((h + offset[1]) % 1, math.clamp(s * offset[2], 0, 1), math.clamp(v * offset[3], 0, 1))
    end

    local function onAccent(fn)
        fn()
        accentBindings[#accentBindings+1] = fn
    end

    local function bindAccent(instance, property, shade)
        onAccent(function()
            instance[property] = Accent(shade)
        end)
    end

    local function refreshAccent()
        for _, fn in ipairs(accentBindings) do
            pcall(fn)
        end
    end

    local function rgbString(color)
        return string.format("rgb(%d, %d, %d)", math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5))
    end

    -- Fire(color): new base accent, every shade that isn't overridden follows it
    ui_disconnectables[#ui_disconnectables+1] = Library.AccentColorChanged.Event:Connect(function(color)
        if typeof(color) ~= "Color3" then return end
        accent = color
        refreshAccent()
    end)

    -- Fire(shade, color): pin one shade to its own color, Fire(shade, nil) puts it back on auto
    Library.AccentVariantChanged = Instance.new("BindableEvent")
    Library.AccentShadeNames = {"alt", "hover", "mid", "dark", "dark2", "deep", "light"}
    ui_disconnectables[#ui_disconnectables+1] = Library.AccentVariantChanged.Event:Connect(function(shade, color)
        if not accentShades[shade] then return end
        accentOverrides[shade] = typeof(color) == "Color3" and color or nil
        refreshAccent()
    end)

    function Library:GetAccent(shade)
        return Accent(shade)
    end

    if RunService:IsStudio() then
        LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("debugUi"):Destroy()
    end

    local function addShadow(frame)
        local shadow = Instance.new("Frame")
        shadow.Size = UDim2.new(1, 0, 0, 80)
        shadow.Position = UDim2.new(0, 0, 1, -80)
        shadow.BackgroundColor3 = Color3.new(0, 0, 0)
        shadow.BackgroundTransparency = 0
        shadow.ZIndex = frame.ZIndex + 1
        shadow.Parent = frame.Parent
        
        local corner = Instance.new("UICorner")
        corner.Parent = shadow
        corner.CornerRadius = UDim.new(0, 5)
        
        local gradient = Instance.new("UIGradient")
        gradient.Rotation = 90
        gradient.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, 0.6),
        })
        gradient.Parent = shadow

        local function update()
            local atBottom = (frame.CanvasPosition.Y + frame.AbsoluteWindowSize.Y + 10)
                >= frame.AbsoluteCanvasSize.Y - 1
            TweenService:Create(shadow, TweenInfo.new(0.1, Enum.EasingStyle.Quad), {
                BackgroundTransparency = atBottom and 1 or 0
            }):Play()
        end

        ui_disconnectables[#ui_disconnectables+1] = frame:GetPropertyChangedSignal("CanvasPosition"):Connect(update)
        
        return shadow
    end

    local function createRipple(frame, x, y)
        local ripple = Instance.new("Frame")
        ripple.Name = "Ripple"
        ripple.AnchorPoint = Vector2.new(0.5, 0.5)
        ripple.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        ripple.BackgroundTransparency = 0.6
        ripple.BorderSizePixel = 0
        ripple.Position = UDim2.fromOffset(x, y)
        ripple.Size = UDim2.fromOffset(0, 0)
        ripple.ZIndex = frame.ZIndex + 1
        ripple.ClipsDescendants = false

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = ripple

        ripple.Parent = frame

        local absSize = frame.AbsoluteSize
        local maxDim = math.sqrt(absSize.X ^ 2 + absSize.Y ^ 2) * 0.2

        local TweenService = GetService("TweenService")
        local info = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

        local expandTween = TweenService:Create(ripple, info, {
            Size = UDim2.fromOffset(maxDim, maxDim),
            BackgroundTransparency = 1,
        })

        expandTween:Play()
        ui_disconnectables[#ui_disconnectables+1] = expandTween.Completed:Connect(function()
            ripple:Destroy()
        end)
    end

    local function addCustomScrollbar(Frame)
        Frame.ScrollBarThickness = 0

        local Track = Instance.new("TextButton")
        Track.Name = "CustomScrollTrack"
        Track.Parent = Frame.Parent
        Track.AnchorPoint = Vector2.new(1, 0)
        Track.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        Track.BackgroundTransparency = 0.450
        Track.BorderSizePixel = 0
        Track.ZIndex = Frame.ZIndex + 1
        Track.Text = ""

        local Bar = Instance.new("Frame")
        Bar.Name = "Bar"
        Bar.Parent = Track
        Bar.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        Bar.BackgroundTransparency = 0.2
        Bar.BorderSizePixel = 0
        Bar.Size = UDim2.new(1, 0, 1, 0)
        Bar.Position = UDim2.new(0, 0, 0, 0)

        local THICKNESS = 16

        local function updateTrackPosition()
            Track.Position = UDim2.new(1, -2, 0, 0)
            Track.Size = UDim2.new(0, THICKNESS, 1, 0)
        end
        updateTrackPosition()

        local dragging = false
        local dragStartY = 0
        local dragStartCanvasY = 0

        local function updateBar()
            local canvasY = Frame.AbsoluteCanvasSize.Y
            local windowY = Frame.AbsoluteWindowSize.Y

            if canvasY <= windowY + 1 then
                Track.Visible = false
                return
            end
            Track.Visible = true

            local trackHeight = Track.AbsoluteSize.Y
            local barHeightScale = math.clamp(windowY / canvasY, 0.05, 1)
            local barHeightPx = math.max(trackHeight * barHeightScale, 20)

            local maxCanvasPos = canvasY - windowY
            local scrollAlpha = maxCanvasPos > 0 and (Frame.CanvasPosition.Y / maxCanvasPos) or 0
            local maxBarTravel = trackHeight - barHeightPx

            Bar.Size = UDim2.new(1, 0, 0, barHeightPx)
            Bar.Position = UDim2.new(0, 0, 0, maxBarTravel * scrollAlpha)
        end

        ui_disconnectables[#ui_disconnectables+1] = Frame:GetPropertyChangedSignal("CanvasPosition"):Connect(updateBar)
        ui_disconnectables[#ui_disconnectables+1] = Frame:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(updateBar)
        ui_disconnectables[#ui_disconnectables+1] = Frame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(updateBar)
        ui_disconnectables[#ui_disconnectables+1] = Track:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateBar)
        ui_disconnectables[#ui_disconnectables+1] = Frame:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateTrackPosition)
        ui_disconnectables[#ui_disconnectables+1] = Frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateTrackPosition)

        local function setScrollFromBarCenter(inputY)
            local trackPos = Track.AbsolutePosition.Y
            local trackHeight = Track.AbsoluteSize.Y
            local barHeightPx = Bar.AbsoluteSize.Y

            local canvasY = Frame.AbsoluteCanvasSize.Y
            local windowY = Frame.AbsoluteWindowSize.Y
            local maxCanvasPos = math.max(canvasY - windowY, 0)
            local maxBarTravel = math.max(trackHeight - barHeightPx, 1)

            local relativeY = math.clamp(inputY - trackPos - (barHeightPx / 2), 0, maxBarTravel)
            local alpha = relativeY / maxBarTravel
            Frame.CanvasPosition = Vector2.new(Frame.CanvasPosition.X, maxCanvasPos * alpha)
        end

        ui_disconnectables[#ui_disconnectables+1] = UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local canvasY = Frame.AbsoluteCanvasSize.Y
                local windowY = Frame.AbsoluteWindowSize.Y
                local maxCanvasPos = math.max(canvasY - windowY, 0)
                local trackHeight = Track.AbsoluteSize.Y
                local barHeightPx = Bar.AbsoluteSize.Y
                local maxBarTravel = math.max(trackHeight - barHeightPx, 1)

                local deltaY = input.Position.Y - dragStartY
                local deltaCanvas = (deltaY / maxBarTravel) * maxCanvasPos
                Frame.CanvasPosition = Vector2.new(Frame.CanvasPosition.X, math.clamp(dragStartCanvasY + deltaCanvas, 0, maxCanvasPos))
            end
        end)

        ui_disconnectables[#ui_disconnectables+1] = UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)

        ui_disconnectables[#ui_disconnectables+1] = Track.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
                return
            end

            local barPos = Bar.AbsolutePosition.Y
            local barSize = Bar.AbsoluteSize.Y
            local clickedOnBar = input.Position.Y >= barPos and input.Position.Y <= barPos + barSize

            if clickedOnBar then
                dragging = true
                dragStartY = input.Position.Y
                dragStartCanvasY = Frame.CanvasPosition.Y
            else
                setScrollFromBarCenter(input.Position.Y)
            end
        end)

        updateBar()

        return Track
    end

    local SmoothScroll = (function()
        local RS, UIS, CAS = GetService("RunService"), GetService("UserInputService"), GetService("ContextActionService")

        if not RS:IsClient() then
            error("SmoothScroll can only be used on the client")
        end

        local PlayerGui = RunService:IsStudio() and LocalPlayer:WaitForChild("PlayerGui") or CoreGui
        local Mouse		= LocalPlayer:GetMouse()
        local ipairs,pairs	= ipairs,pairs

        wait()

        local DEFAULT_SENS,DEFAULT_FRICT = Mouse.ViewSizeY/27, 0.78


        local Objects = {}
        local ScrollBarHolder
        local DraggingBar = false
        if not UIS.TouchEnabled then

            ScrollBarHolder = Instance.new("ScreenGui")
            ScrollBarHolder.Name = "SmoothScroll"
            ScrollBarHolder.Parent = PlayerGui

            ui_disconnectables[#ui_disconnectables+1] = RS.Heartbeat:Connect(function()
                for Frame, Info in pairs(Objects) do
                    if Info.Velocity > 0.05 or Info.Velocity < -0.05 then
                        Info.Velocity = Info.Velocity*Info.Frict				
                        if Info.Axis == "X" then
                            Frame.CanvasPosition = Vector2.new(Frame.CanvasPosition.X+Info.Velocity,Frame.CanvasPosition.Y)

                            if math.abs(Info.LastPos-Frame.CanvasPosition.X) == 0 then
                                Info.Velocity = 0
                            end
                            Info.LastPos = Frame.CanvasPosition.X
                        else
                            Frame.CanvasPosition = Vector2.new(Frame.CanvasPosition.X,Frame.CanvasPosition.Y+Info.Velocity)

                            if math.abs(Info.LastPos-Frame.CanvasPosition.Y) == 0 then
                                Info.Velocity = 0
                            end
                            Info.LastPos = Frame.CanvasPosition.Y
                        end
                    end
                end
            end)

            ui_disconnectables[#ui_disconnectables+1] = UIS.PointerAction:Connect(function(Wheel,Pan,Pinch,GP)
                if not DraggingBar then
                    local HoveredObjects = PlayerGui:GetGuiObjectsAtPosition(Mouse.X, Mouse.Y)	
                    for i, Frame in ipairs(HoveredObjects) do
                        local Info = Objects[Frame]

                        if Info and Info.Visibility.Visible == true then
                            Info.Velocity = Info.Velocity - (Info.Sens * Pan.Y * (Info.Inverted and -1 or 1))
                            break
                        end
                    end
                end
            end)

            CAS:BindActionAtPriority("SmoothScroll", function(Name,State,Input)

                if DraggingBar then return Enum.ContextActionResult.Pass end

                local Processed = false

                local HoveredObjects = PlayerGui:GetGuiObjectsAtPosition(Mouse.X, Mouse.Y)	
                for i, Frame in ipairs(HoveredObjects) do
                    local Info = Objects[Frame]

                    if Info and Info.Visibility.Visible == true then
                        Info.Velocity = Info.Velocity - (Info.Sens * Input.Position.Z * (Info.Inverted and -1 or 1))
                        Processed = true
                        break
                    end
                end

                return Processed and Enum.ContextActionResult.Sink or Enum.ContextActionResult.Pass

            end, false, 8000, Enum.UserInputType.MouseWheel)

        end

        local OnScreenTracker = {}
        OnScreenTracker.__index = OnScreenTracker

        function OnScreenTracker.new(obj)

            assert(typeof(obj) == "Instance" and obj:IsA("GuiObject"), "Argument #1 expected GuiObject")
            local visibleChanged = Instance.new("BindableEvent")

            local self = setmetatable({
                GuiObject = obj;
                Visible = nil;
                Changed = visibleChanged.Event;
                _path = {};
                _conn = {};
                _root = nil;
                _visibleChanged = visibleChanged;
            }, OnScreenTracker)

            local function CheckVisible()
                local vis = (self._root and self._root.Enabled or false)
                if (vis) then
                    local path = self._path
                    for i, p in ipairs(path) do
                        if (not p.Visible) then
                            vis = false
                            break
                        end
                    end
                end
                if (vis ~= self.Visible) then
                    self.Visible = vis
                    visibleChanged:Fire(vis)
                end
            end

            local function BuildAncestryPath()
                for _,c in ipairs(self._conn) do c:Disconnect() end
                local path = {}
                local conn = {}
                local root = nil
                local parent = obj
                while (parent and (parent:IsA("GuiObject") or parent:IsA("Folder"))) do
                    if parent:IsA("GuiObject") then
                        conn[#conn + 1] = parent:GetPropertyChangedSignal("Visible"):Connect(CheckVisible)
                        ui_disconnectables[#ui_disconnectables+1] = conn[#conn]
                        path[#path + 1] = parent
                    end
                    parent = parent.Parent
                end
                if (parent and parent:IsA("LayerCollector")) then
                    conn[#conn + 1] = parent:GetPropertyChangedSignal("Enabled"):Connect(CheckVisible)
                    ui_disconnectables[#ui_disconnectables+1] = conn[#conn]
                    root = parent
                end
                self._path = path
                self._conn = conn
                self._root = root
                CheckVisible()
            end

            self._ancestry = obj.AncestryChanged:Connect(function(child, parent)
                BuildAncestryPath()
            end)
            ui_disconnectables[#ui_disconnectables+1] = self._ancestry
            BuildAncestryPath()

            return self

        end

        function OnScreenTracker:Destroy()
            self._visibleChanged:Fire(false)
            self._visibleChanged:Destroy()
            self._ancestry:Disconnect()
            for _,c in ipairs(self._conn) do c:Disconnect() end
        end


        local function CreateBar(Frame,Axis)
            Axis = Axis or "Y"
            if not (Frame and typeof(Frame) == "Instance" and Frame.ClassName == "ScrollingFrame") then
                warn("Invalid frame to create custom bar")
                return
            end

            local Bar = Instance.new("TextButton")
            Bar.Name = Frame.Name.."_Scroller_"..Axis
            Bar.Text = ""
            Bar.BackgroundTransparency = 1
            Bar.Visible = Objects[Frame].Visibility.Visible

            local absSize,absPos,scrollThick = Frame.AbsoluteSize,Frame.AbsolutePosition,Frame.ScrollBarThickness

            local BarDrag
            ui_disconnectables[#ui_disconnectables+1] = Bar.MouseButton1Down:Connect(function()
                if not DraggingBar and not BarDrag then
                    DraggingBar = true

                    local LastPos = Vector2.new(Mouse.X,Mouse.Y)
                    BarDrag = UIS.InputChanged:Connect(function(Input)
                        if Input.UserInputType == Enum.UserInputType.MouseMovement then

                            local Pos = Vector2.new(Input.Position.X,Input.Position.Y)
                            local Delta = Pos-LastPos
                            local DeltaPercent = (Axis == "Y" and Delta.Y or Delta.X)/(Axis == "Y" and Frame.AbsoluteWindowSize.Y or Frame.AbsoluteWindowSize.X)

                            local Parent = Frame:FindFirstAncestorWhichIsA("GuiBase2d")

                            local CanvasSize = Vector2.new(
                                (Frame.CanvasSize.X.Scale*Parent.AbsoluteSize.X)+Frame.CanvasSize.X.Offset,
                                (Frame.CanvasSize.Y.Scale*Parent.AbsoluteSize.Y)+Frame.CanvasSize.Y.Offset
                            )

                            Frame.CanvasPosition = Vector2.new(Frame.CanvasPosition.X+(Axis == "X" and CanvasSize.X*DeltaPercent or 0),Frame.CanvasPosition.Y+(Axis == "Y" and CanvasSize.Y*DeltaPercent or 0))

                            LastPos = Pos
                        end
                    end)
                end
            end)
            local DragEnded = UIS.InputEnded:Connect(function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 and BarDrag then
                    DraggingBar = false
                    BarDrag:Disconnect()
                    BarDrag = nil
                end
            end)
            ui_disconnectables[#ui_disconnectables+1] = DragEnded

            ui_disconnectables[#ui_disconnectables+1] = Objects[Frame].Visibility.Changed:Connect(function(Visible)
                Bar.Visible = Visible

                if not Visible and BarDrag then
                    DraggingBar = false
                    BarDrag:Disconnect()
                    BarDrag = nil
                end
            end)

            if Axis == "X" then
                Bar.Size = UDim2.new(0,absSize.X,0,scrollThick)
                Bar.Position = UDim2.new(
                    0,absPos.X,
                    0,absPos.Y+absSize.Y-scrollThick
                )
            else
                Bar.Size = UDim2.new(0,scrollThick,0,absSize.Y)
                Bar.Position = UDim2.new(
                    0,Frame.VerticalScrollBarPosition == Enum.VerticalScrollBarPosition.Right and absPos.X+absSize.X-scrollThick or absPos.X,
                    0,absPos.Y
                )
            end

            local Updater
            Updater = Frame.Changed:Connect(function(Prop)
                if Objects[Frame] then
                    if Frame:FindFirstAncestorWhichIsA("GuiBase2d") then
                        if Prop == "AbsoluteSize" or Prop == "AbsolutePosition" or Prop == "AbsolutePosition" or Prop == "CanvasSize" or Prop == "ScrollBarThickness" then
                            absSize,absPos,scrollThick = Frame.AbsoluteSize,Frame.AbsolutePosition,Frame.ScrollBarThickness

                            if Axis == "X" then
                                Bar.Size = UDim2.new(0,absSize.X,0,scrollThick)
                                Bar.Position = UDim2.new(
                                    0,absPos.X,
                                    0,absPos.Y+absSize.Y-scrollThick
                                )
                            else
                                Bar.Size = UDim2.new(0,scrollThick,0,absSize.Y)
                                Bar.Position = UDim2.new(
                                    0,Frame.VerticalScrollBarPosition == Enum.VerticalScrollBarPosition.Right and absPos.X+absSize.X-scrollThick or absPos.X,
                                    0,absPos.Y
                                )
                            end
                        end

                    end
                else
                    Bar:Destroy()
                    Updater:Disconnect()
                    DragEnded:Disconnect()
                    if BarDrag then
                        BarDrag:Disconnect()
                        BarDrag = nil
                    end
                end
            end)
            ui_disconnectables[#ui_disconnectables+1] = Updater

            Bar.Parent = ScrollBarHolder
        end

        local SmoothScroll = {}

        function SmoothScroll.Enable(Frame, Sensitivity, Friction, Inverted, Axis)
            if UIS.MouseEnabled and not UIS.TouchEnabled then

                if not (Frame and typeof(Frame) == "Instance" and Frame.ClassName == "ScrollingFrame") then
                    warn("Invalid frame to smooth")
                    return
                end

                if not Objects[Frame] then
                    Frame.ScrollingEnabled = false

                    local Actives,Connections = {},{}

                    for _,desc in ipairs(Frame:GetDescendants()) do
                        if desc:IsA("GuiObject") then
                            Actives[desc] = desc.Active
                            desc.Active = false
                            Connections[#Connections+1] = desc:GetPropertyChangedSignal("Active"):Connect(function()
                                desc.Active = false
                            end)
                            ui_disconnectables[#ui_disconnectables+1] = Connections[#Connections]
                        end
                    end

                    local parent = Frame
                    while (parent and (parent:IsA("GuiObject") or parent:IsA("Folder"))) do
                        if parent:IsA("GuiObject") then
                            Actives[parent] = parent.Active
                            parent.Active = false
                            Connections[#Connections+1] = parent:GetPropertyChangedSignal("Active"):Connect(function()
                                parent.Active = false
                            end)
                            ui_disconnectables[#ui_disconnectables+1] = Connections[#Connections]
                        end
                        parent = parent.Parent
                    end

                    Connections[#Connections+1] = Frame.DescendantAdded:Connect(function(desc)
                        if desc:IsA("GuiObject") then
                            Objects[Frame].Actives[desc] = desc.Active
                            desc.Active = false
                            Objects[Frame].Connections[#Objects[Frame].Connections+1] = desc:GetPropertyChangedSignal("Active"):Connect(function()
                                desc.Active = false
                            end)
                        end
                    end)
                    ui_disconnectables[#ui_disconnectables+1] = Connections[#Connections]


                    if Axis and (Axis == "X" or Axis == "Y") then
                    else
                        Axis = "Y" --Default to Y
                        if (Frame.CanvasSize.Y.Offset>0 or Frame.CanvasSize.Y.Scale>0) then
                            Axis = "Y"
                        elseif (Frame.CanvasSize.X.Offset>0 or Frame.CanvasSize.X.Scale>0) then
                            Axis = "X"
                        end
                    end

                    Objects[Frame] = {
                        Connections	= Connections;
                        Actives		= Actives;

                        Velocity	= 0;
                        LastPos		= 0;
                        Visibility	= OnScreenTracker.new(Frame);

                        Inverted	= Inverted;
                        Axis		= Axis;
                        Frict		= math.clamp(type(Friction)=="number" and Friction or DEFAULT_FRICT,0.2,0.99);
                        Sens		= math.clamp(type(Sensitivity)=="number" and Sensitivity or DEFAULT_SENS,0.01,99999999999999999);
                    }

                    CreateBar(Frame, "X")
                    CreateBar(Frame, "Y")
                else
                    Objects[Frame].Sens		= math.clamp(type(Sensitivity)=="number" and Sensitivity or DEFAULT_SENS,0.01,99999999999999999);
                    Objects[Frame].Frict	= math.clamp(type(Friction)=="number" and Friction or DEFAULT_FRICT,0.2,0.99);
                    Objects[Frame].Inverted	= Inverted
                end
            end
        end

        function SmoothScroll.Disable(Frame)

            if Objects[Frame] then
                Frame.ScrollingEnabled = true
                for i,c in ipairs(Objects[Frame].Connections) do
                    c:Disconnect()
                end
                Objects[Frame].Visibility:Destroy()
                for desc,a in pairs(Objects[Frame].Actives) do
                    desc.Active = a
                end

                Objects[Frame] = nil
            end

        end

        return SmoothScroll
    end)()

    local function AddDrag(Frame, DragBar)
        local dd = Instance.new("UIDragDetector")
        dd.Parent = DragBar
        dd.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
        local startInput, startPos
        dd.DragContinue:Connect(function(input)
            if not startInput then
                startInput, startPos = input, Frame.Position
                return
            end
            local d = input - startInput
            TweenService:Create(Frame, TweenInfo.new(0.05), {
                Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            }):Play()
        end)
        dd.DragEnd:Connect(function()
            startInput = nil
        end)
        --[[local dragToggle = nil
        local dragSpeed = 0.15
        local dragInput = nil
        local dragStart = nil
        local dragPos = nil
        local Delta
        local Position
        local startPos
        local function updateInput(input)
            Delta = input.Position - dragStart
            Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + Delta.X, startPos.Y.Scale, startPos.Y.Offset + Delta.Y)
            TweenService:Create(Frame, TweenInfo.new(0.05), {Position = Position}):Play()
        end
        ui_disconnectables[#ui_disconnectables+1] = DragBar.InputBegan:Connect(function(input)
            if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and UserInputService:GetFocusedTextBox() == nil then
                dragToggle = true
                dragStart = input.Position
                startPos = Frame.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragToggle = false
                    end
                end)
            end
        end)
        ui_disconnectables[#ui_disconnectables+1] = DragBar.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                dragInput = input
            end
        end)
        ui_disconnectables[#ui_disconnectables+1] = UserInputService.InputChanged:Connect(function(input)
            if input == dragInput and dragToggle then
                updateInput(input)
            end
        end)]]
    end

    function Library:CreateWindow(Properties)
        local translations = Properties.Translations
        if not ShouldUseOldUI and not translations then
            warn('no translations!')
        end
        local Window = {}
        local SpecialBackground = _G.LUNAR_BACKGROUND or getcustomasset("banner.png")
        local onimgupdate = function() end
        if isfolder("lunarbackgrounds") then
            delfolder("lunarbackgrounds")
        end
        makefolder("lunarbackgrounds")
        function _G.UpdGuiBackground()
            SpecialBackground = _G.LUNAR_BACKGROUND
            if SpecialBackground then
                local filename = "lunarbackgrounds/" .. randomstring(10)
                if (SpecialBackground:find("https://") or SpecialBackground:find("http://")) and not SpecialBackground:match("http?.://roblox%.com") then
                    local content = safehttpget(SpecialBackground)
                    if content and type(content) == "string" then
                        writefile(filename, content)
                        SpecialBackground = getcustomasset(filename) or getcustomasset("banner.png")
                    end
                end
            else
                SpecialBackground = getcustomasset("banner.png")
            end
            onimgupdate()
        end
        _G.UpdGuiBackground()
        local Name = Properties.Name
        local Icon = Properties.Icon
        if typeof(Icon) == "number" then
            Icon = "rbxassetid://" .. Icon
        end
        local uilibrary = Instance.new("ScreenGui")
        local MainFrame = Instance.new("Frame")
        local backgroundimagelabel = Instance.new("ImageLabel")
        local UICorner = Instance.new("UICorner")
        local Frame_2 = Instance.new("Frame")
        local UICorner_2 = Instance.new("UICorner")
        local ImageLabel = Instance.new("ImageLabel")
        local TextLabel = Instance.new("TextLabel")
        local search = Instance.new("Frame")
        local UICorner_3 = Instance.new("UICorner")
        local ImageLabel_2 = Instance.new("ImageLabel")
        local TextBox = Instance.new("TextBox")
        local UICorner_4 = Instance.new("UICorner")
        local Frame_3 = Instance.new("Frame")
        local NavigationBar = Instance.new("ScrollingFrame")
        local UIListLayout = Instance.new("UIListLayout")
        AddDrag(MainFrame, Frame_2)

        local uishadow = Instance.new("UIShadow")
        uishadow.Parent = MainFrame
        uishadow.BlurRadius = UDim.new(0, 10)

        uilibrary.Name = GetService("HttpService"):GenerateGUID()
        uilibrary.Parent = not RunService:IsStudio() and gethui() or LocalPlayer.PlayerGui
        uilibrary.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        uilibrary.ResetOnSpawn = false
        uilibrary.Enabled = false
        uilibrary.OnTopOfCoreBlur = true
        uilibrary.DisplayOrder = (2^31)-1
        _G.globaluilibrary = uilibrary

        ui_disconnectables[#ui_disconnectables+1] = UserInputService.InputBegan:Connect(function(k,Gpe)
            if Unloaded then return end
            if Gpe then return end
            if k.KeyCode == Enum.KeyCode.F4 then
                if Env.MobileToggle and Env.MobileToggle.isSelected then
                    Env.MobileToggle:deselect()
                elseif Env.MobileToggle then
                    Env.MobileToggle:select()
                end
            end
        end)

        local Tooltip = Instance.new("Frame")
        local TooltipCorner = Instance.new("UICorner")
        local TooltipStroke = Instance.new("UIStroke")
        local TooltipPadding = Instance.new("UIPadding")
        local TooltipText = Instance.new("TextLabel")
        local TooltipScale = Instance.new("UIScale")

        Tooltip.Name = "Tooltip"
        Tooltip.Parent = uilibrary
        Tooltip.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        Tooltip.BackgroundTransparency = 0.05
        Tooltip.BorderSizePixel = 0
        Tooltip.Size = UDim2.fromOffset(220, 0)
        Tooltip.AutomaticSize = Enum.AutomaticSize.Y
        Tooltip.Visible = false
        Tooltip.ZIndex = 1000

        TooltipCorner.CornerRadius = UDim.new(0, 7)
        TooltipCorner.Parent = Tooltip

        TooltipStroke.Color = Color3.fromRGB(65, 65, 65)
        TooltipStroke.Thickness = 1
        TooltipStroke.Transparency = 0.15
        TooltipStroke.Parent = Tooltip

        TooltipPadding.PaddingLeft = UDim.new(0, 10)
        TooltipPadding.PaddingRight = UDim.new(0, 10)
        TooltipPadding.PaddingTop = UDim.new(0, 7)
        TooltipPadding.PaddingBottom = UDim.new(0, 7)
        TooltipPadding.Parent = Tooltip

        TooltipText.Parent = Tooltip
        TooltipText.BackgroundTransparency = 1
        TooltipText.BorderSizePixel = 0
        TooltipText.Size = UDim2.new(1, 0, 0, 0)
        TooltipText.AutomaticSize = Enum.AutomaticSize.Y
        TooltipText.Font = Enum.Font.Gotham
        TooltipText.TextColor3 = Color3.fromRGB(220, 220, 220)
        TooltipText.TextSize = 12
        TooltipText.TextWrapped = true
        TooltipText.TextXAlignment = Enum.TextXAlignment.Left
        TooltipText.TextYAlignment = Enum.TextYAlignment.Top
        TooltipText.RichText = true
        TooltipText.ZIndex = 1001

        TooltipScale.Scale = 1
        TooltipScale.Parent = Tooltip

        local tooltipTarget = nil
        local tooltipText = nil
        local tooltipVisible = false
        local tooltipToken = 0
        local touchInput = nil

        local function getPointerPosition()
            if touchInput then
                return touchInput.Position
            end

            return UserInputService:GetMouseLocation()
        end

        local function positionTooltip()
            if not tooltipVisible then
                return
            end

            local camera = workspace.CurrentCamera
            if not camera then
                return
            end

            local viewport = camera.ViewportSize
            local mouse = getPointerPosition()

            local size = Tooltip.AbsoluteSize
            local padding = 14

            local x = mouse.X + padding
            local y = mouse.Y - size.Y - padding

            if x + size.X > viewport.X - 6 then
                x = mouse.X - size.X - padding
            end

            if y < 6 then
                y = mouse.Y + padding
            end

            x = math.clamp(x, 6, math.max(6, viewport.X - size.X - 6))
            y = math.clamp(y, 6, math.max(6, viewport.Y - size.Y - 6))

            Tooltip.Position = UDim2.fromOffset(x, y)
        end

        local function showTooltip(target, text)
            if not text or text == "" then
                return
            end

            tooltipToken += 1
            local token = tooltipToken

            tooltipTarget = target
            tooltipText = text
            tooltipVisible = true

            TooltipText.Text = text
            Tooltip.Visible = true

            TooltipScale.Scale = 0.96
            Tooltip.BackgroundTransparency = 0.05
            TooltipStroke.Transparency = 0.15

            task.defer(function()
                if token ~= tooltipToken or not tooltipVisible then
                    return
                end

                positionTooltip()

                TweenService:Create(
                    TooltipScale,
                    TweenInfo.new(0.12, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                    {Scale = 1}
                ):Play()
            end)
        end

        local function hideTooltip()
            tooltipToken += 1

            tooltipTarget = nil
            tooltipText = nil
            tooltipVisible = false
            touchInput = nil

            Tooltip.Visible = false
        end

        local function addToolTip(target, properties)
            if not target or not properties then
                return
            end

            local text = properties.ToolTip

            if not text or text == "" then
                return
            end

            target.Active = true

            ui_disconnectables[#ui_disconnectables+1] = target.MouseEnter:Connect(function()
                if IsMobile then
                    return
                end

                showTooltip(target, text)
            end)

            ui_disconnectables[#ui_disconnectables+1] = target.MouseLeave:Connect(function()
                if IsMobile then
                    return
                end

                if tooltipTarget == target then
                    hideTooltip()
                end
            end)

            ui_disconnectables[#ui_disconnectables+1] = target.InputBegan:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.Touch then
                    return
                end

                touchInput = input

                tooltipToken += 1
                local token = tooltipToken

                task.delay(0.28, function()
                    if token ~= tooltipToken then
                        return
                    end

                    if touchInput ~= input then
                        return
                    end

                    showTooltip(target, text)
                end)
            end)

            ui_disconnectables[#ui_disconnectables+1] = target.InputChanged:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch then
                    touchInput = input

                    if tooltipTarget == target then
                        positionTooltip()
                    end
                end
            end)

            ui_disconnectables[#ui_disconnectables+1] = target.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch then
                    if touchInput == input then
                        hideTooltip()
                    end
                end
            end)
        end

        ui_disconnectables[#ui_disconnectables+1] = UserInputService.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement then
                if tooltipVisible then
                    positionTooltip()
                end
            elseif input.UserInputType == Enum.UserInputType.Touch then
                if tooltipVisible then
                    touchInput = input
                    positionTooltip()
                end
            end
        end)

        uilibrary.IgnoreGuiInset = true
        MainFrame.Parent = uilibrary
        MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
        MainFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        MainFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
        MainFrame.BorderSizePixel = 0
        MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
        MainFrame.Size = (IsMobile or _G.SINGLE_COLUMNS) and UDim2.new(0, 570, 0, (IsMobile or _G.SINGLE_COLUMNS) and uilibrary.AbsoluteSize.Y / 1.4) or UDim2.new(0, 890, 0, 460)

        pcall(function()
            local w, h = readfile("CatsakenMenuSize.txt"):match("(%d+),(%d+)")
            MainFrame.Size = UDim2.fromOffset(math.max(420, tonumber(w)), math.max(260, tonumber(h)))
        end)

        UICorner.TopLeftRadius = UDim.new(0, 5)
        UICorner.TopRightRadius = UDim.new(0, 5)
        UICorner.BottomRightRadius = UDim.new(0, 5)
        UICorner.BottomLeftRadius = UDim.new(0, 5)
        UICorner.Parent = MainFrame

        local WinStroke = Instance.new("UIStroke")
        bindAccent(WinStroke, "Color")
        WinStroke.Transparency = 0.75
        WinStroke.Thickness = 1
        WinStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        WinStroke.Parent = MainFrame

        Frame_2.Parent = MainFrame
        Frame_2.BackgroundColor3 = Color3.fromRGB(13, 13, 13)
        Frame_2.BackgroundTransparency = 0.650
        Frame_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
        Frame_2.BorderSizePixel = 0
        Frame_2.Size = UDim2.new(1, 0, 0, 50)

        UICorner_2.TopLeftRadius = UDim.new(0, 5)
        UICorner_2.TopRightRadius = UDim.new(0, 5)
        UICorner_2.BottomRightRadius = UDim.new(0, 0)
        UICorner_2.BottomLeftRadius = UDim.new(0, 0)
        UICorner_2.Parent = Frame_2

        ImageLabel.Parent = Frame_2
        ImageLabel.AnchorPoint = Vector2.new(0, 0.5)
        ImageLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        ImageLabel.BackgroundTransparency = 1.000
        ImageLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
        ImageLabel.BorderSizePixel = 0
        ImageLabel.Position = UDim2.new(0, 3, 0.5, 0)
        ImageLabel.Size = UDim2.new(0, 36, 0, 36)
        ImageLabel.Image = Icon

        TextLabel.Parent = Frame_2
        TextLabel.AnchorPoint = Vector2.new(0, 0.5)
        TextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        TextLabel.BackgroundTransparency = 1.000
        TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
        TextLabel.BorderSizePixel = 0
        TextLabel.Position = UDim2.new(0, 50, 0.5, 0)
        TextLabel.Size = UDim2.new(0, 200, 0, 20)
        TextLabel.FontFace = Font.fromName("Arial", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
        TextLabel.Text = Name
        TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        TextLabel.TextSize = 14.000
        TextLabel.TextXAlignment = Enum.TextXAlignment.Left
        TextLabel.RichText = true

        local VersionLabel = TextLabel:Clone()
        VersionLabel.Parent = Frame_2
        VersionLabel.AnchorPoint = Vector2.new(1, 0.5)
        VersionLabel.Position = UDim2.new(1, -17, 0.5, 0)
        VersionLabel.Text = Properties.Version or 'V0.0'
        VersionLabel.TextColor3 = Color3.fromRGB(144, 144, 144)
        VersionLabel.Size = UDim2.new(0, 34, 0, 14)
        VersionLabel.TextXAlignment = Enum.TextXAlignment.Right

        local Gradient = Instance.new("UIGradient")
        onAccent(function()
            Gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Accent()),
                ColorSequenceKeypoint.new(1, Accent("alt"))
            })
        end)
        Gradient.Parent = TextLabel
        function _G.UpdGuiTitle()
            TextLabel.Text = type(_G.LUNAR_TITLE) == "string" and _G.LUNAR_TITLE or Name
        end

        local COLLAPSED, EXPANDED = 28, 139
        local GREY = Color3.fromRGB(150, 150, 150)
        local expandInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        local colorInfo = TweenInfo.new(0.15)
        local expanded, hovering = false, false

        RunService.RenderStepped:Wait()

        search.Name = "search"
        search.Parent = Frame_2
        search.AnchorPoint = Vector2.new(1, 0.5)
        bindAccent(search, "BackgroundColor3", "dark")
        search.BackgroundTransparency = 1
        search.BorderColor3 = Color3.fromRGB(0, 0, 0)
        search.BorderSizePixel = 0
        search.ClipsDescendants = true
        search.Position = UDim2.new(1, -(22 + VersionLabel.TextBounds.X + COLLAPSED * 2), 0.5, 0)
        search.Size = UDim2.new(0, COLLAPSED, 1, -24)

        UICorner_3.CornerRadius = UDim.new(0, 5)
        UICorner_3.Parent = search

        local searchasset = getIcon("search")
        ImageLabel_2.Parent = search
        ImageLabel_2.AnchorPoint = Vector2.new(1, 0.5)
        ImageLabel_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        ImageLabel_2.BackgroundTransparency = 1.000
        ImageLabel_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
        ImageLabel_2.BorderSizePixel = 0
        ImageLabel_2.Position = UDim2.new(1, -6, 0.5, 0)
        ImageLabel_2.Size = UDim2.new(0, 16, 0, 16)
        ImageLabel_2.Image = searchasset.id
        ImageLabel_2.ImageRectOffset = searchasset.imageRectOffset
        ImageLabel_2.ImageRectSize = searchasset.imageRectSize
        ImageLabel_2.ImageColor3 = GREY

        TextBox.Parent = search
        TextBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        TextBox.BackgroundTransparency = 1.000
        TextBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
        TextBox.BorderSizePixel = 0
        TextBox.ClipsDescendants = true
        TextBox.Position = UDim2.new(0, 4, 0, 0)
        TextBox.Size = UDim2.new(1, -34, 1, 0)
        TextBox.Font = Enum.Font.GothamMedium
        TextBox.PlaceholderText = "Search"
        TextBox.Text = ""
        TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
        TextBox.TextSize = 14.000
        TextBox.TextXAlignment = Enum.TextXAlignment.Left
        TextBox.Visible = false

        local hit = Instance.new("TextButton")
        hit.Name = "hit"
        hit.Parent = search
        hit.BackgroundTransparency = 1
        hit.BorderSizePixel = 0
        hit.Size = UDim2.new(1, 0, 1, 0)
        hit.Text = ""
        hit.AutoButtonColor = false
        hit.ZIndex = 5

        local function refreshIcon()
            TweenService:Create(ImageLabel_2, colorInfo, {
                ImageColor3 = (expanded or hovering) and Accent("hover") or GREY
            }):Play()
        end
        onAccent(refreshIcon)

        local function setExpanded(state)
            expanded = state
            hovering = false
            hit.Visible = not state
            TextBox.Visible = state
            TweenService:Create(search, expandInfo, {
                Size = UDim2.new(0, state and EXPANDED or COLLAPSED, 1, -24),
                BackgroundTransparency = state and 0.65 or 1,
            }):Play()
            refreshIcon()
            if state then
                TextBox:CaptureFocus()
            end
        end

        ui_disconnectables[#ui_disconnectables+1] = hit.MouseEnter:Connect(function()
            hovering = true
            refreshIcon()
        end)

        ui_disconnectables[#ui_disconnectables+1] = hit.MouseLeave:Connect(function()
            hovering = false
            refreshIcon()
        end)

        ui_disconnectables[#ui_disconnectables+1] = hit.MouseButton1Click:Connect(function()
            PlaySound("select")
            setExpanded(true)
        end)

        ui_disconnectables[#ui_disconnectables+1] = TextBox.FocusLost:Connect(function()
            if expanded and TextBox.Text == "" then
                setExpanded(false)
            end
        end)

        local settings = Instance.new("Frame")
        settings.Name = "settings"
        settings.Parent = Frame_2
        settings.AnchorPoint = Vector2.new(1, 0.5)
        settings.BackgroundTransparency = 1
        settings.BorderSizePixel = 0
        settings.ClipsDescendants = true
        settings.Position = UDim2.new(1, -(22 + VersionLabel.TextBounds.X), 0.5, 0)
        settings.Size = UDim2.new(0, COLLAPSED, 1, -24)

        local settingsCorner = Instance.new("UICorner")
        settingsCorner.CornerRadius = UDim.new(0, 5)
        settingsCorner.Parent = settings

        local settingsasset = getIcon("settings")
        local settingsIcon = Instance.new("ImageLabel")
        settingsIcon.Parent = settings
        settingsIcon.AnchorPoint = Vector2.new(1, 0.5)
        settingsIcon.BackgroundTransparency = 1
        settingsIcon.BorderSizePixel = 0
        settingsIcon.Position = UDim2.new(1, -6, 0.5, 0)
        settingsIcon.Size = UDim2.new(0, 16, 0, 16)
        settingsIcon.Image = settingsasset.id
        settingsIcon.ImageRectOffset = settingsasset.imageRectOffset
        settingsIcon.ImageRectSize = settingsasset.imageRectSize
        settingsIcon.ImageColor3 = GREY

        local settingsHit = Instance.new("TextButton")
        settingsHit.Name = "hit"
        settingsHit.Parent = settings
        settingsHit.BackgroundTransparency = 1
        settingsHit.BorderSizePixel = 0
        settingsHit.Size = UDim2.new(1, 0, 1, 0)
        settingsHit.Text = ""
        settingsHit.AutoButtonColor = false
        settingsHit.ZIndex = 5

        local function settingsColor(color)
            TweenService:Create(settingsIcon, colorInfo, {ImageColor3 = color}):Play()
        end

        ui_disconnectables[#ui_disconnectables+1] = settingsHit.MouseEnter:Connect(function()
            settingsColor(Accent("hover"))
        end)

        ui_disconnectables[#ui_disconnectables+1] = settingsHit.MouseLeave:Connect(function()
            settingsColor(GREY)
        end)

        ui_disconnectables[#ui_disconnectables+1] = settingsHit.MouseButton1Click:Connect(function()
            if not Library._SettingsTabIndex then warn('yo theres no settings tab wtf') end
            PlaySound("select")
            Window:SelectTab(Library._SettingsTabIndex)
        end)

        local theme = Instance.new("Frame")
        theme.Name = "theme"
        theme.Parent = Frame_2
        theme.AnchorPoint = Vector2.new(1, 0.5)
        theme.BackgroundTransparency = 1
        theme.BorderSizePixel = 0
        theme.ClipsDescendants = true
        theme.Position = UDim2.new(1, -(22 + VersionLabel.TextBounds.X + COLLAPSED), 0.5, 0)
        theme.Size = UDim2.new(0, COLLAPSED, 1, -24)

        local themeCorner = Instance.new("UICorner")
        themeCorner.CornerRadius = UDim.new(0, 5)
        themeCorner.Parent = theme

        local themeasset = getIcon("paintbrush")
        local themeIcon = Instance.new("ImageLabel")
        themeIcon.Parent = theme
        themeIcon.AnchorPoint = Vector2.new(1, 0.5)
        themeIcon.BackgroundTransparency = 1
        themeIcon.BorderSizePixel = 0
        themeIcon.Position = UDim2.new(1, -6, 0.5, 0)
        themeIcon.Size = UDim2.new(0, 16, 0, 16)
        themeIcon.Image = themeasset.id
        themeIcon.ImageRectOffset = themeasset.imageRectOffset
        themeIcon.ImageRectSize = themeasset.imageRectSize
        themeIcon.ImageColor3 = GREY

        local themeHit = Instance.new("TextButton")
        themeHit.Name = "hit"
        themeHit.Parent = theme
        themeHit.BackgroundTransparency = 1
        themeHit.BorderSizePixel = 0
        themeHit.Size = UDim2.new(1, 0, 1, 0)
        themeHit.Text = ""
        themeHit.AutoButtonColor = false
        themeHit.ZIndex = 5

        local function themeColor(color)
            TweenService:Create(themeIcon, colorInfo, {ImageColor3 = color}):Play()
        end

        ui_disconnectables[#ui_disconnectables+1] = themeHit.MouseEnter:Connect(function()
            themeColor(Accent("hover"))
        end)

        ui_disconnectables[#ui_disconnectables+1] = themeHit.MouseLeave:Connect(function()
            themeColor(GREY)
        end)

        ui_disconnectables[#ui_disconnectables+1] = themeHit.MouseButton1Click:Connect(function()
            if not Library._ThemeTabIndex then return warn('no theme tab, call Window:CreateThemeTab()') end
            PlaySound("select")
            Window:SelectTab(Library._ThemeTabIndex)
        end)

        backgroundimagelabel.Name = "backgroundimagelabel"
        backgroundimagelabel.Parent = MainFrame
        backgroundimagelabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        backgroundimagelabel.BackgroundTransparency = 1.00
        backgroundimagelabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
        backgroundimagelabel.BorderSizePixel = 0
        backgroundimagelabel.Size = UDim2.new(1, 0, 1, 0)
        backgroundimagelabel.ZIndex = 0
        backgroundimagelabel.Image = SpecialBackground
        backgroundimagelabel.ImageColor3 = Color3.fromRGB(116, 116, 116)
        backgroundimagelabel.ScaleType = Enum.ScaleType.Crop
        onimgupdate = function()
            backgroundimagelabel.Image = SpecialBackground or getcustomasset("banner.png")
        end

        UICorner_4.CornerRadius = UDim.new(0, 5)
        UICorner_4.Parent = backgroundimagelabel

        Frame_3.Parent = MainFrame
        Frame_3.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
        Frame_3.BackgroundTransparency = 0.650
        Frame_3.BorderColor3 = Color3.fromRGB(0, 0, 0)
        Frame_3.BorderSizePixel = 0
        Frame_3.Position = UDim2.new(0, 1, 0, 50)
        Frame_3.Size = UDim2.new(0, Properties.TabWidth or 160, 1, -50)

        NavigationBar.Parent = Frame_3
        NavigationBar.Active = true
        NavigationBar.AnchorPoint = Vector2.new(0, 0.5)
        NavigationBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        NavigationBar.BackgroundTransparency = 1.000
        NavigationBar.BorderColor3 = Color3.fromRGB(0, 0, 0)
        NavigationBar.BorderSizePixel = 0
        NavigationBar.Position = UDim2.new(0, 0, 0.5, 0)
        NavigationBar.Size = UDim2.new(1, 0, 1, -6)
        NavigationBar.ScrollBarThickness = 2
        bindAccent(NavigationBar, "ScrollBarImageColor3", "mid")
        NavigationBar.ScrollBarImageTransparency = 0.4
        NavigationBar.CanvasSize = UDim2.new(0, 0, 0, 0)
        NavigationBar.AutomaticCanvasSize = Enum.AutomaticSize.Y
        NavigationBar.ScrollingDirection = Enum.ScrollingDirection.Y
        NavigationBar.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
        NavigationBar.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
        NavigationBar.ClipsDescendants = true
        addShadow(NavigationBar)
        if _G.SmoothScrollSupported then SmoothScroll.Enable(NavigationBar, 2, 0.9) end

        UIListLayout.Parent = NavigationBar
        UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
        UIListLayout.Padding = UDim.new(0, 4)
        
        local PageHolder = Instance.new("Frame")
        PageHolder.Name = "PageHolder"
        PageHolder.Parent = MainFrame
        PageHolder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        PageHolder.BackgroundTransparency = 1.000
        PageHolder.BorderColor3 = Color3.fromRGB(0, 0, 0)
        PageHolder.BorderSizePixel = 0
        PageHolder.Position = UDim2.new(0, 161, 0, 50)
        PageHolder.Size = UDim2.new(1, -159, 1, -60)
        PageHolder.ClipsDescendants = true

        local Grip = Instance.new("TextButton")
        Grip.AnchorPoint, Grip.Position, Grip.Size = Vector2.zero, UDim2.new(1, 0, 1, 0), UDim2.fromOffset(22, 22)
        Grip.BackgroundTransparency, Grip.Text, Grip.ZIndex, Grip.Parent = 1, "", 50, MainFrame
        local rs, rp, sp
        local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
        local function stop()
            if not rs then return end
            rs = nil
            local s = MainFrame.AbsoluteSize
            pcall(writefile, "CatsakenMenuSize.txt", math.floor(s.X) .. "," .. math.floor(s.Y))
        end
        ui_disconnectables[#ui_disconnectables+1] = Grip.InputBegan:Connect(function(i)
            if isPress(i) then
                rs, rp, sp = MainFrame.AbsoluteSize, i.Position, MainFrame.Position
                local c; c = i.Changed:Connect(function()
                    if i.UserInputState == Enum.UserInputState.End then stop() c:Disconnect() end
                end)
            end
        end)
        ui_disconnectables[#ui_disconnectables+1] = UserInputService.InputChanged:Connect(function(i)
            if rs and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                if i.UserInputType == Enum.UserInputType.MouseMovement and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                    return stop()
                end
                local d = Vector2.new(i.Position.X - rp.X, i.Position.Y - rp.Y)
                local w, h = math.max(420, rs.X + d.X), math.max(260, rs.Y + d.Y)
                MainFrame.Size = UDim2.fromOffset(w, h)
                MainFrame.Position = UDim2.new(sp.X.Scale, sp.X.Offset + (w - rs.X) / 2, sp.Y.Scale, sp.Y.Offset + (h - rs.Y) / 2)
            end
        end)
        ui_disconnectables[#ui_disconnectables+1] = UserInputService.InputEnded:Connect(function(i)
            if isPress(i) then stop() end
        end)

        local EXPANDED_W, COLLAPSED_W = Properties.TabWidth or 160, 48
        local NavExpanded = false
        local NavListeners = {}
        local NavTInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

        local function navTween(obj, props, instant)
            if instant then
                for k, v in pairs(props) do obj[k] = v end
            else
                TweenService:Create(obj, NavTInfo, props):Play()
            end
        end

        UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

        -- hamburger
        local MenuButton = Instance.new("Frame")
        MenuButton.Name = "MenuButton"
        MenuButton.Parent = NavigationBar
        MenuButton.LayoutOrder = -2
        bindAccent(MenuButton, "BackgroundColor3", "deep")
        MenuButton.BackgroundTransparency = 1
        MenuButton.BorderSizePixel = 0
        MenuButton.ClipsDescendants = true

        local menuasset = getIcon("menu")
        local MenuIcon = Instance.new("ImageLabel")
        MenuIcon.Parent = MenuButton
        MenuIcon.AnchorPoint = Vector2.new(0, 0.5)
        MenuIcon.BackgroundTransparency = 1
        MenuIcon.BorderSizePixel = 0
        MenuIcon.Size = UDim2.fromOffset(16, 16)
        MenuIcon.Image = menuasset.id
        MenuIcon.ImageRectOffset = menuasset.imageRectOffset
        MenuIcon.ImageRectSize = menuasset.imageRectSize
        bindAccent(MenuIcon, "ImageColor3")
        MenuIcon.ScaleType = Enum.ScaleType.Fit

        local MenuText = Instance.new("TextLabel")
        MenuText.Parent = MenuButton
        MenuText.AnchorPoint = Vector2.new(0, 0.5)
        MenuText.BackgroundTransparency = 1
        MenuText.BorderSizePixel = 0
        MenuText.Position = UDim2.new(0, 30, 0.5, 0)
        MenuText.Size = UDim2.new(0, 200, 0, 20)
        MenuText.Font = Enum.Font.GothamMedium
        MenuText.Text = "Collapse"
        bindAccent(MenuText, "TextColor3")
        MenuText.TextSize = 13
        MenuText.TextXAlignment = Enum.TextXAlignment.Left
        MenuText.TextTransparency = 1

        local MenuClick = Instance.new("TextButton")
        MenuClick.Parent = MenuButton
        MenuClick.Text = ""
        MenuClick.ZIndex = 2
        MenuClick.BackgroundTransparency = 1
        MenuClick.BorderSizePixel = 0
        MenuClick.Size = UDim2.fromScale(1, 1)

        ui_disconnectables[#ui_disconnectables+1] = MenuClick.MouseEnter:Connect(function()
            TweenService:Create(MenuButton, TweenInfo.new(0.1), {BackgroundTransparency = 0.8}):Play()
        end)
        ui_disconnectables[#ui_disconnectables+1] = MenuClick.MouseLeave:Connect(function()
            TweenService:Create(MenuButton, TweenInfo.new(0.1), {BackgroundTransparency = 1}):Play()
        end)

        table.insert(NavListeners, function(expanded, instant)
            navTween(MenuButton, {Size = expanded and UDim2.new(1, -4, 0, 35) or UDim2.fromOffset(35, 35)}, instant)
            navTween(MenuIcon, {Position = UDim2.new(0, expanded and 7 or 10, 0.5, 0)}, instant)
            navTween(MenuText, {TextTransparency = expanded and 0 or 1}, instant)
        end)

        local MenuDivider = Instance.new("Frame")
        MenuDivider.Name = "MenuDivider"
        MenuDivider.Parent = NavigationBar
        MenuDivider.LayoutOrder = -1
        MenuDivider.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
        MenuDivider.BackgroundTransparency = 0.5
        MenuDivider.BorderSizePixel = 0

        table.insert(NavListeners, function(expanded, instant)
            navTween(MenuDivider, {Size = expanded and UDim2.new(1, -12, 0, 1) or UDim2.fromOffset(28, 1)}, instant)
        end)

        local function setNavExpanded(expanded, instant)
            NavExpanded = expanded
            local w = expanded and EXPANDED_W or COLLAPSED_W
            navTween(Frame_3, {Size = UDim2.new(0, w, 1, -50)}, instant)
            navTween(PageHolder, {
                Position = UDim2.new(0, w + 1, 0, 50),
                Size = UDim2.new(1, -(w - 1), 1, -60),
            }, instant)
            for _, f in ipairs(NavListeners) do
                f(expanded, instant)
            end
        end

        ui_disconnectables[#ui_disconnectables+1] = MenuClick.MouseButton1Click:Connect(function()
            setNavExpanded(not NavExpanded)
        end)

        setNavExpanded(true, true)
        
        local TabStore = {}

        local function scoreMatch(feature, query)
            local fl = feature:lower()
            local score = 0

            if fl == query then return 100 end

            -- Multi-word: all words must appear
            local queryWords = {}
            for w in query:gmatch("%S+") do table.insert(queryWords, w) end

            if #queryWords > 1 then
                for _, qw in ipairs(queryWords) do
                    if not fl:find(qw, 1, true) then return 0 end
                    score = score + 1
                end
                -- Bonus: feature contains exact full query as substring
                if fl:find(query, 1, true) then score = score + 3 end
                if fl == query then return 100 end
                score = score - (#fl / 20)
                return score
            end

            -- Single word path (your existing logic)
            local s = fl:find(query, 1, true)
            if not s then return 0 end
            score = score + 1
            if s == 1 then score = score + 4 end
            for word in fl:gmatch("%S+") do
                if word:sub(1, #query) == query then score = score + 3; break end
                if word == query then score = score + 5; break end
            end
            score = score - (#fl / 20)
            return score
        end

        local function search(query)
            query = query:lower()
            local bestScore = 0
            local bestTab = nil

            for i, v in pairs(TabStore) do
                if i == Library._SettingsTabIndex or i == Library._ThemeTabIndex then continue end
                local tabScore = 0
                for _, f in pairs(v.Features) do
                    tabScore = tabScore + scoreMatch(f, query)
                end
                v.Frame.Visible = tabScore > 0
                if tabScore > bestScore then
                    bestScore = tabScore
                    bestTab = i
                end
            end

            if bestTab then
                Window:SelectTab(bestTab)
            end
        end

        ui_disconnectables[#ui_disconnectables+1] = TextBox:GetPropertyChangedSignal("Text"):Connect(function()
            local text = TextBox.Text
            if text ~= "" then
                search(text)
            else
                for i, v in pairs(TabStore) do
                    if i == Library._SettingsTabIndex or i == Library._ThemeTabIndex then continue end
                    v.Frame.Visible = true
                end
            end
        end)
        
        function Window:CreateTab(Name, Icon)
            local _tempname = Name
            if Name == '#!SETTINGS' then
                Name = 'Settings'
            elseif Name == '#!THEME' then
                Name = 'Theme'
            end
            local TabButton = Instance.new("Frame")
            local Frame = Instance.new("Frame")
            local TextLabel = Instance.new("TextLabel")
            local ImageLabel = Instance.new("ImageLabel")
            local Asset = getIcon(Icon)
            local Page = Instance.new("Frame")
            local NFrame = Instance.new("Frame")
            local NTextLabel = Instance.new("TextLabel")
            local LeftScrolling = Instance.new("ScrollingFrame")
            local RightScrolling = Instance.new("ScrollingFrame")
            local LeftListLayout = Instance.new("UIListLayout")
            local RightListLayout = Instance.new("UIListLayout")
            local ScrollingFrame = LeftScrolling

            Page.Name = "Page"
            setthreadidentity(8)
            local storage = Env.CatsakenTabStorage or Instance.new("ScreenGui")
            Env.CatsakenTabStorage = storage
            Page.Parent = nil
            Page.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            Page.BackgroundTransparency = 1.000
            Page.BorderColor3 = Color3.fromRGB(0, 0, 0)
            Page.BorderSizePixel = 0
            Page.Position = UDim2.new(0, 0, 0, -30)
            Page.Size = UDim2.new(1, 0, 1, 0)
            Page.Visible = false

            NFrame.Parent = Page
            NFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            NFrame.BackgroundTransparency = 0.750
            NFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            NFrame.BorderSizePixel = 0
            NFrame.Size = UDim2.new(1, -1, 0, 28)
            NFrame.Position = UDim2.fromOffset(-1, 0)

            NTextLabel.Parent = NFrame
            NTextLabel.AnchorPoint = Vector2.new(0, 0.5)
            NTextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            NTextLabel.BackgroundTransparency = 1.000
            NTextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
            NTextLabel.BorderSizePixel = 0
            NTextLabel.Position = UDim2.new(0, 8, 0.5, 0)
            NTextLabel.Size = UDim2.new(1, 0, 1, 0)
            NTextLabel.Font = Enum.Font.GothamMedium
            NTextLabel.Text = Name .. ' <font color="rgb(144,144,144)"> | </font>0 elements'
            bindAccent(NTextLabel, "TextColor3")
            NTextLabel.TextSize = 12.000
            NTextLabel.RichText = true
            NTextLabel.TextXAlignment = Enum.TextXAlignment.Left

            for _, sf in ipairs({LeftScrolling, RightScrolling}) do
                sf.Parent = Page
                sf.Active = true
                sf.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                sf.BackgroundTransparency = 1.000
                sf.BorderColor3 = Color3.fromRGB(0, 0, 0)
                sf.BorderSizePixel = 0
                sf.ScrollBarThickness = 0
                sf.CanvasSize = UDim2.new(0, 0, 0, 0)
                sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
                sf.ScrollingDirection = Enum.ScrollingDirection.Y
                sf.ClipsDescendants = true
                if IsMobile then
                    --sf.ScrollingEnabled = false
                end
                if _G.SmoothScrollSupported then SmoothScroll.Enable(sf, 4, 0.9) end
            end

            LeftScrolling.Position = UDim2.new(0, 0, 0, 28)
            local padding = Instance.new("UIPadding")
            padding.PaddingLeft = UDim.new(0, 6)
            padding.Parent = LeftScrolling
            local padding = Instance.new("UIPadding")
            padding.PaddingLeft = UDim.new(0, 1)
            padding.Parent = RightScrolling
            if IsMobile or _G.SINGLE_COLUMNS then
                LeftScrolling.Size = UDim2.new(1, 0, 1, -28)
                RightScrolling.Visible = false
            else
                LeftScrolling.Size = UDim2.new(0.5, -4, 1, -28)
                RightScrolling.Position = UDim2.new(0.5, 4, 0, 28)
                RightScrolling.Size = UDim2.new(0.5, -4, 1, -28)
            end

            for _, pair in ipairs({{LeftListLayout, LeftScrolling}, {RightListLayout, RightScrolling}}) do
                local layout, sf = pair[1], pair[2]
                layout.Parent = sf
                layout.SortOrder = Enum.SortOrder.LayoutOrder
                if IsMobile or _G.SINGLE_COLUMNS then
                    layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
                end
                layout.Padding = UDim.new(0, 3)
            end

            TabButton.Name = "TabButton"
            TabButton.Parent = NavigationBar
            bindAccent(TabButton, "BackgroundColor3", "deep")
            TabButton.BackgroundTransparency = 1.000
            TabButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
            TabButton.BorderSizePixel = 0
            TabButton.Size = UDim2.new(1, -4, 0, 35)

            Frame.Parent = TabButton
            bindAccent(Frame, "BackgroundColor3")
            Frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            Frame.BorderSizePixel = 0
            Frame.AnchorPoint = Vector2.new(0, 0)
            Frame.Position = UDim2.new(0, 0, 0, 0)
            Frame.Size = UDim2.new(0, 1, 0, 0)

            TextLabel.Parent = TabButton
            TextLabel.AnchorPoint = Vector2.new(0, 0.5)
            TextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            TextLabel.BackgroundTransparency = 1.000
            TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
            TextLabel.BorderSizePixel = 0
            TextLabel.Position = UDim2.new(0, 30, 0.5, 0)
            TextLabel.Size = UDim2.new(0, 200, 0, 20)
            TextLabel.Font = Enum.Font.GothamMedium
            TextLabel.Text = Name
            TextLabel.TextColor3 = Color3.fromRGB(161, 161, 161)
            TextLabel.TextSize = 12.000
            TextLabel.TextXAlignment = Enum.TextXAlignment.Left

            ImageLabel.Parent = TabButton
            ImageLabel.AnchorPoint = Vector2.new(0, 0.5)
            ImageLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            ImageLabel.BackgroundTransparency = 1.000
            ImageLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
            ImageLabel.BorderSizePixel = 0
            ImageLabel.Position = UDim2.new(0, 7, 0.5, 0)
            ImageLabel.Size = UDim2.new(0, 16, 0, 16)
            ImageLabel.Image = Asset.id
            ImageLabel.ImageColor3 = Color3.fromRGB(161, 161, 161)
            ImageLabel.ImageRectOffset = Asset.imageRectOffset
            ImageLabel.ImageRectSize = Asset.imageRectSize
            ImageLabel.ScaleType = Enum.ScaleType.Fit

            TabButton.ClipsDescendants = true
            local function setNav(expanded, instant)
                navTween(TabButton, {Size = expanded and UDim2.new(1, -4, 0, 35) or UDim2.new(0, 36, 0, 35)}, instant)
                navTween(ImageLabel, {Position = UDim2.new(0, expanded and 7 or 10, 0.5, 0)}, instant)
                navTween(TextLabel, {TextTransparency = expanded and 0 or 1}, instant)
            end
            table.insert(NavListeners, setNav)
            setNav(NavExpanded, true)

            local TInfo = TweenInfo.new(0.1, Enum.EasingStyle.Linear)
            local sepTween = nil

            local function SetSepAnchor(anchorY)
                Frame.AnchorPoint = Vector2.new(0, anchorY)
                Frame.Position = UDim2.new(0, Frame.Position.X.Offset, anchorY, Frame.Position.Y.Offset)
            end

            local ptween
            local function DeselectDirectional(goingDown, callback)
                if ptween then
                    ptween = ptween:Cancel()
                end
                Page.Position = UDim2.new(0, 0, 0, -10)
                Page.Visible = false
                Page.Parent = storage
                TweenService:Create(TabButton, TInfo, {BackgroundTransparency = 1}):Play()
                TweenService:Create(TextLabel, TInfo, {TextColor3 = Color3.fromRGB(161, 161, 161)}):Play()
                TweenService:Create(ImageLabel, TInfo, {ImageColor3 = Color3.fromRGB(161, 161, 161)}):Play()
                SetSepAnchor(goingDown and 1 or 0)
                if sepTween then sepTween:Cancel() end
                sepTween = TweenService:Create(Frame, TInfo, {Size = UDim2.new(0, 1, 0, 0)})
                if callback then
                    ui_disconnectables[#ui_disconnectables+1] = sepTween.Completed:Connect(callback)
                end
                sepTween:Play()
            end

            local function SelectDirectional(goingDown)
                Page.Parent = PageHolder
                RunService.RenderStepped:Wait()
                Page.Visible = true
                ptween = TweenService:Create(Page, TweenInfo.new(0.2), {Position = UDim2.fromOffset(0, 0)})
                ptween:Play()
                TweenService:Create(TabButton, TInfo, {BackgroundTransparency = 0.65}):Play()
                TweenService:Create(TextLabel, TInfo, {TextColor3 = Accent()}):Play()
                TweenService:Create(ImageLabel, TInfo, {ImageColor3 = Accent()}):Play()
                SetSepAnchor(goingDown and 0 or 1)
                if sepTween then sepTween:Cancel() end
                Frame.Size = UDim2.new(0, 1, 0, 0)
                sepTween = TweenService:Create(Frame, TInfo, {Size = UDim2.new(0, 1, 1, 0)})
                sepTween:Play()
            end

            local this = {
                IsSelected = false,
                Frame = TabButton,
                Deselect = function() DeselectDirectional(true) end,
                Select = function() SelectDirectional(true) end,
                DeselectDirectional = DeselectDirectional,
                SelectDirectional = SelectDirectional,
                Index = #TabStore + 1,
                Features = {},
                NumSections = 0,
                AutoIndex = 0,
                NumElements = 0
            }
            TabStore[#TabStore+1] = this

            onAccent(function()
                if this.IsSelected then
                    TextLabel.TextColor3 = Accent()
                    ImageLabel.ImageColor3 = Accent()
                end
            end)

            if _tempname == '#!SETTINGS' then
                print('settings tab created')
                TabButton.Visible = false
                Library._SettingsTabIndex = #TabStore
            elseif _tempname == '#!THEME' then
                TabButton.Visible = false
                Library._ThemeTabIndex = #TabStore
            end

            local Click = Instance.new("TextButton")
            Click.Parent = TabButton
            Click.Text = ""
            Click.ZIndex = 2
            Click.BackgroundTransparency = 1
            Click.BorderSizePixel = 0
            Click.Size = UDim2.fromScale(1, 1)

            local function onClick()
                if this.IsSelected then return end

                PlaySound("select")

                local goingDown = true
                local prevTab = nil
                for _, v in pairs(TabStore) do
                    if v.IsSelected then
                        goingDown = this.Index > v.Index
                        prevTab = v
                        break
                    end
                end

                for _, v in pairs(TabStore) do
                    v.IsSelected = false
                end
                this.IsSelected = true

                if prevTab then
                    prevTab.DeselectDirectional(goingDown, function()
                        if this.IsSelected then
                            SelectDirectional(goingDown)
                        end
                    end)
                else
                    SelectDirectional(goingDown)
                end
            end

            ui_disconnectables[#ui_disconnectables+1] = Click.MouseEnter:Connect(function()
                this.IsHover = true
                if not this.IsSelected then
                    TweenService:Create(TabButton, TInfo, {BackgroundTransparency = 0.8}):Play()
                end
            end)

            ui_disconnectables[#ui_disconnectables+1] = Click.MouseLeave:Connect(function()
                this.IsHover = false
                if not this.IsSelected then
                    TweenService:Create(TabButton, TInfo, {BackgroundTransparency = 1}):Play()
                end
            end)
            
            ui_disconnectables[#ui_disconnectables+1] = Click.MouseButton1Down:Connect(function()
                if not this.IsSelected then
                    TweenService:Create(TabButton, TInfo, {BackgroundTransparency = 0.7}):Play()
                end
            end)
            
            ui_disconnectables[#ui_disconnectables+1] = Click.MouseButton1Up:Connect(function()
                if not this.IsSelected then
                    if this.IsHover then
                        TweenService:Create(TabButton, TInfo, {BackgroundTransparency = 0.8}):Play()
                    else
                        TweenService:Create(TabButton, TInfo, {BackgroundTransparency = 1}):Play()
                    end
                end
            end)
            
            ui_disconnectables[#ui_disconnectables+1] = Click.MouseButton1Click:Connect(onClick)
            
            local Tab = {}

            local HiddenHolder = Instance.new("Folder")
            HiddenHolder.Name = "HiddenElements"

            this.CurrentSection = nil
            this.CurrentSectionIndex = this.CurrentSectionIndex or 0
            this.SectionGroups = this.SectionGroups or {}
            this.Columns = this.Columns or {
                Left = {ScrollingFrame = LeftScrolling, Count = 0, LastSection = nil},
                Right = {ScrollingFrame = RightScrolling, Count = 0, LastSection = nil},
            }

            local function insertintosection(el,isdiv)
                this.NumElements = this.NumElements + (isdiv and 0 or 1)
                NTextLabel.Text = Name .. (' <font color="rgb(144,144,144)"> | </font>%d elements'):format(this.NumElements)
                if el.Name ~= "Frame" then
                    local s = Instance.new("UIStroke")
                    s.Color = Color3.fromRGB(255, 255, 255)
                    s.Transparency = 0.93
                    s.Thickness = 1
                    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                    s.Parent = el
                end
                local sec = this.CurrentSection
                if sec then
                    local group = this.SectionGroups[sec]
                    el.LayoutOrder = this.CurrentSectionIndex * 1000 + #group + 1
                    table.insert(group, el)
                else
                    el.LayoutOrder = this.CurrentSectionIndex * 1000
                end
            end
            
            if IsMobile then
                addCustomScrollbar(LeftScrolling)
            end

            function Tab:CreateSection(Name, PreferredColumn)
                this.NumSections = this.NumSections + 1
                local Column
                if IsMobile or _G.SINGLE_COLUMNS then
                    Column = "Left"
                elseif PreferredColumn then
                    Column = PreferredColumn
                else
                    this.AutoIndex = this.AutoIndex + 1
                    Column = (this.AutoIndex % 2 == 1) and "Left" or "Right"
                end
                local colData = this.Columns[Column]

                if colData.Count > 0 and colData.LastSection then
                    local prevGroup = this.SectionGroups[colData.LastSection]
                    local filler = Instance.new("Frame")
                    filler.Parent = colData.ScrollingFrame
                    filler.BackgroundTransparency = 1
                    filler.Size = UDim2.new(0, 0, 0, 10)
                    filler.LayoutOrder = colData.LastSection.LayoutOrder + #prevGroup + 1
                    table.insert(prevGroup, filler)
                end

                ScrollingFrame = colData.ScrollingFrame

                local Section = Instance.new("Frame")
                local TextButton = Instance.new("TextButton")

                Section.Name = "Section"
                Section.Parent = ScrollingFrame
                Section.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                Section.BackgroundTransparency = 1.000
                Section.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Section.BorderSizePixel = 0
                Section.Size = UDim2.new(1, 0, 0, 28)

                TextButton.Parent = Section
                TextButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                TextButton.BackgroundTransparency = 1.000
                TextButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
                TextButton.BorderSizePixel = 0
                TextButton.Position = UDim2.new(0, 30, 0, 0)
                TextButton.Size = UDim2.new(1, -40, 1, 0)
                TextButton.Font = Enum.Font.GothamMedium
                TextButton.Text = Name
                TextButton.TextColor3 = Color3.fromRGB(199, 199, 199)
                TextButton.TextSize = 12.000
                TextButton.TextXAlignment = Enum.TextXAlignment.Left
                TextButton.ZIndex = 2

                local tlc = TextButton:Clone()
                tlc.ZIndex = 1
                tlc.TextColor3 = Color3.fromRGB(0, 0, 0)
                tlc.Position = TextButton.Position + UDim2.fromOffset(1, 1)
                tlc.Parent = TextButton.Parent
                tlc.Active = false

                local Chevron = Instance.new("ImageLabel")
                Chevron.Name = "Chevron"
                Chevron.Parent = Section
                Chevron.BackgroundTransparency = 1
                Chevron.AnchorPoint = Vector2.new(0, 0.5)
                Chevron.Position = UDim2.new(0, 10, 0.5, 0)
                Chevron.Size = UDim2.fromOffset(14, 14)
                Chevron.ImageColor3 = Color3.fromRGB(199, 199, 199)
                Chevron.ZIndex = 2
                local Chevronasset = getIcon("chevron-down")
                Chevron.Image = Chevronasset.id
                Chevron.ImageRectSize = Chevronasset.imageRectSize
                Chevron.ImageRectOffset = Chevronasset.imageRectOffset

                this.CurrentSectionIndex = this.CurrentSectionIndex + 1
                Section.LayoutOrder = this.CurrentSectionIndex * 1000
                this.CurrentSection = Section
                this.SectionGroups[Section] = {}
                colData.Count = colData.Count + 1
                colData.LastSection = Section

                local Collapsed = false
                local Animating = false
                local COLLAPSE_TIME = 0.2
                local STAGGER = 0.06
                local COLLAPSE_TINFO = TweenInfo.new(COLLAPSE_TIME, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

                local ListLayout = colData.ScrollingFrame:FindFirstChildOfClass("UIListLayout")

                ui_disconnectables[#ui_disconnectables+1] = TextButton.MouseButton1Click:Connect(function()
                    if Animating then return end
                    Animating = true
                    PlaySound("click")
                    Collapsed = not Collapsed
                    TweenService:Create(Chevron, COLLAPSE_TINFO, {Rotation = Collapsed and -90 or 0}):Play()
                    local group = this.SectionGroups[Section]
                    local n = #group
                    local totalTime = COLLAPSE_TIME + (n > 0 and (n - 1) * STAGGER or 0)

                    if Collapsed then
                        local originals = {}
                        local origClips = {}
                        local origPos = {}
                        local origAutoSize = {}
                        for i = 1, n do
                            local el = group[i]
                            originals[el] = el.Size
                            origAutoSize[el] = el.AutomaticSize
                            if el.AutomaticSize ~= Enum.AutomaticSize.None then
                                el.AutomaticSize = Enum.AutomaticSize.None
                            end
                            origClips[el] = el.ClipsDescendants
                            origPos[el] = el.Position
                            el.ClipsDescendants = true
                        end
                        for i = n, 1, -1 do
                            local el = group[i]
                            local delay = (n - i) * STAGGER
                            local shrinkHeight = originals[el].Y.Offset
                            task.delay(delay, function()
                                TweenService:Create(el, COLLAPSE_TINFO, {
                                    Size = UDim2.new(el.Size.X.Scale, el.Size.X.Offset, 0, 0)
                                }):Play()
                                for j = i + 1, n do
                                    local below = group[j]
                                    local curPos = below.Position
                                    TweenService:Create(below, COLLAPSE_TINFO, {
                                        Position = UDim2.new(curPos.X.Scale, curPos.X.Offset, curPos.Y.Scale, curPos.Y.Offset - shrinkHeight)
                                    }):Play()
                                end
                            end)
                        end
                        task.delay(totalTime, function()
                            for i = 1, n do
                                local el = group[i]
                                el.Parent = HiddenHolder
                                el.Position = origPos[el]
                                el:SetAttribute("__restoreX", originals[el].X.Scale)
                                el:SetAttribute("__restoreXO", originals[el].X.Offset)
                                el:SetAttribute("__restoreY", originals[el].Y.Scale)
                                el:SetAttribute("__restoreYO", originals[el].Y.Offset)
                                el:SetAttribute("__clips", origClips[el])
                                el:SetAttribute("__autosize", origAutoSize[el].Name)
                            end
                            Animating = false
                        end)
                    else
                        for i = 1, n do
                            local el = group[i]
                            local rx = el:GetAttribute("__restoreX") or 0
                            local rxo = el:GetAttribute("__restoreXO") or 0
                            el.Size = UDim2.new(rx, rxo, 0, 0)
                            el.Parent = colData.ScrollingFrame
                        end
                        wait()
                        local restPositions = {}
                        for i = 1, n do
                            restPositions[group[i]] = group[i].Position
                        end
                        for i = 1, n do
                            local el = group[i]
                            el.Position = restPositions[el]
                        end
                        for i = 1, n do
                            local el = group[i]
                            local rx = el:GetAttribute("__restoreX") or 0
                            local rxo = el:GetAttribute("__restoreXO") or 0
                            local ry = el:GetAttribute("__restoreY") or 0
                            local ryo = el:GetAttribute("__restoreYO") or 0
                            local growHeight = ryo
                            local delay = (i - 1) * STAGGER
                            task.delay(delay, function()
                                TweenService:Create(el, COLLAPSE_TINFO, {
                                    Size = UDim2.new(rx, rxo, ry, ryo)
                                }):Play()
                                for j = i + 1, n do
                                    local below = group[j]
                                    local curPos = below.Position
                                    TweenService:Create(below, COLLAPSE_TINFO, {
                                        Position = UDim2.new(curPos.X.Scale, curPos.X.Offset, curPos.Y.Scale, curPos.Y.Offset + growHeight)
                                    }):Play()
                                end
                            end)
                        end
                        task.delay(totalTime, function()
                            for i = 1, n do
                                local el = group[i]
                                local clips = el:GetAttribute("__clips")
                                el.ClipsDescendants = (clips == nil) and false or clips
                                local autosizeName = el:GetAttribute("__autosize")
                                if autosizeName then
                                    el.AutomaticSize = Enum.AutomaticSize[autosizeName]
                                end
                            end
                            Animating = false
                        end)
                    end
                end)

                return {
                    Set = function(self, New)
                        TextButton.Text = New
                        tlc.Text = New
                    end
                }
            end

            function Tab:CreateLabel(Text)
                local Toggle = Instance.new("Frame")
                local TextLabel = Instance.new("TextLabel")
                local UICorner = Instance.new("UICorner")
                local UIPadding = Instance.new("UIPadding")

                Toggle.Name = "Toggle"
                Toggle.Parent = ScrollingFrame
                insertintosection(Toggle)
                Toggle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                Toggle.BackgroundTransparency = 0.450
                Toggle.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Toggle.BorderSizePixel = 0
                Toggle.AutomaticSize = Enum.AutomaticSize.Y
                Toggle.Size = UDim2.new(1, -((IsMobile or _G.SINGLE_COLUMNS) and 29 or 10), 0, 28)

                UIPadding.Parent = Toggle
                UIPadding.PaddingTop = UDim.new(0, 6)
                UIPadding.PaddingBottom = UDim.new(0, 6)

                TextLabel.Parent = Toggle
                TextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                TextLabel.BackgroundTransparency = 1.000
                TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
                TextLabel.BorderSizePixel = 0
                TextLabel.Position = UDim2.new(0, 10, 0, 0)
                TextLabel.Size = UDim2.new(1, -20, 0, 0)
                TextLabel.AutomaticSize = Enum.AutomaticSize.Y
                TextLabel.TextWrapped = true
                TextLabel.Font = Enum.Font.GothamMedium
                TextLabel.Text = Text
                TextLabel.TextColor3 = Color3.fromRGB(145, 145, 145)
                TextLabel.TextSize = 12.000
                TextLabel.TextXAlignment = Enum.TextXAlignment.Left
                TextLabel.RichText = true

                UICorner.CornerRadius = UDim.new(0, 5)
                UICorner.Parent = Toggle

                return {
                    Set = function(self, New)
                        TextLabel.Text = New
                    end
                }
            end

            function Tab:CreateParagraph(t)
                return Tab:CreateLabel(t.Content)
            end
            
            function Tab:CreateToggle(Properties)
                local Flag = Properties.Flag
                local CurrentValue = Properties.CurrentValue
                local Name = Properties.Name
                local Callback = Properties.Callback or function() end
                local TextMode = Properties.TextMode
                Window.Flags[Flag] = {CurrentValue = CurrentValue, __ISTOGGLE = true}
                table.insert(this.Features, Name)
                
                local Toggle = Instance.new("Frame")
                local TextLabel = Instance.new("TextButton")
                local UICorner = Instance.new("UICorner")
                local Switch, UICorner_2, ball, UICorner_3, StateLabel

                Toggle.Name = "Toggle"
                Toggle.Parent = ScrollingFrame
                insertintosection(Toggle)
                Toggle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                Toggle.BackgroundTransparency = 0.450
                Toggle.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Toggle.BorderSizePixel = 0
                Toggle.Size = UDim2.new(1, -((IsMobile or _G.SINGLE_COLUMNS) and 29 or 10), 0, 28)

                TextLabel.Parent = Toggle
                TextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                TextLabel.BackgroundTransparency = 1.000
                TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
                TextLabel.BorderSizePixel = 0
                TextLabel.Position = UDim2.new(0, 10, 0, 0)
                TextLabel.Size = UDim2.new(0.5, 0, 0, 28)
                TextLabel.Font = Enum.Font.GothamMedium
                TextLabel.Text = Name
                TextLabel.TextColor3 = Color3.fromRGB(199, 199, 199)
                TextLabel.TextSize = 12.000
                TextLabel.TextXAlignment = Enum.TextXAlignment.Left
                TextLabel.RichText = true
                addToolTip(TextLabel, Properties)

                UICorner.CornerRadius = UDim.new(0, 5)
                UICorner.Parent = Toggle

                local Click = Instance.new("TextButton")
                Click.Text = ""
                Click.ZIndex = 2
                Click.BackgroundTransparency = 1
                Click.BorderSizePixel = 0

                local animation

                if TextMode then
                    StateLabel = Instance.new("TextLabel")
                    StateLabel.Name = "StateLabel"
                    StateLabel.Parent = Toggle
                    StateLabel.AnchorPoint = Vector2.new(1, 0.5)
                    StateLabel.BackgroundTransparency = 1
                    StateLabel.Position = UDim2.new(1, -10, 0.5, 0)
                    StateLabel.Size = UDim2.new(0, 40, 0, 20)
                    StateLabel.Font = Enum.Font.GothamMedium
                    StateLabel.TextSize = 13
                    StateLabel.TextXAlignment = Enum.TextXAlignment.Right

                    Click.Parent = StateLabel
                    Click.Size = UDim2.fromScale(1, 1)

                    animation = function()
                        if CurrentValue then
                            StateLabel.Text = "ON"
                            StateLabel.TextColor3 = Color3.fromRGB(85, 170, 85)
                        else
                            StateLabel.Text = "OFF"
                            StateLabel.TextColor3 = Color3.fromRGB(170, 60, 60)
                        end

                        StateLabel.TextSize = 18
                        TweenService:Create(StateLabel, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {TextSize = 13}):Play()
                    end
                else
                    Switch = Instance.new("Frame")
                    UICorner_2 = Instance.new("UICorner")
                    ball = Instance.new("Frame")
                    UICorner_3 = Instance.new("UICorner")

                    Switch.Name = "Switch"
                    Switch.Parent = Toggle
                    Switch.AnchorPoint = Vector2.new(1, 0)
                    Switch.BackgroundColor3 = Color3.fromRGB(67, 67, 67)
                    Switch.BackgroundTransparency = 0.700
                    Switch.BorderColor3 = Color3.fromRGB(0, 0, 0)
                    Switch.BorderSizePixel = 0
                    Switch.Position = UDim2.new(1, -4, 0, 4)
                    Switch.Size = UDim2.new(0, 48, 0, 20)

                    UICorner_2.CornerRadius = UDim.new(1, 0)
                    UICorner_2.Parent = Switch

                    ball.Name = "ball"
                    ball.Parent = Switch
                    ball.AnchorPoint = Vector2.new(0, 0.5)
                    ball.BackgroundColor3 = Color3.fromRGB(62, 62, 62)
                    ball.BorderColor3 = Color3.fromRGB(0, 0, 0)
                    ball.BorderSizePixel = 0
                    ball.Position = UDim2.new(0, 2, 0.5, 0)
                    ball.Size = UDim2.new(0, 16, 0, 16)

                    UICorner_3.CornerRadius = UDim.new(1, 0)
                    UICorner_3.Parent = ball

                    Click.Parent = Switch
                    Click.Size = UDim2.fromScale(1, 1)

                    local TInfo = TweenInfo.new(0.3, Enum.EasingStyle.Sine)

                    animation = function()
                        task.spawn(function()
                            setthreadidentity(8)
                            if CurrentValue then
                                TweenService:Create(Switch, TInfo, {BackgroundColor3 = Accent("dark")}):Play()
                                TweenService:Create(ball, TInfo, {BackgroundColor3 = Color3.fromRGB(255, 255, 255)}):Play()
                                TweenService:Create(ball, TInfo, {Position = UDim2.new(0, 30, 0.5, 0)}):Play()
                            else
                                TweenService:Create(Switch, TInfo, {BackgroundColor3 = Color3.fromRGB(67, 67, 67)}):Play()
                                TweenService:Create(ball, TInfo, {BackgroundColor3 = Color3.fromRGB(62, 62, 62)}):Play()
                                TweenService:Create(ball, TInfo, {Position = UDim2.new(0, 2, 0.5, 0)}):Play()
                            end
                        end)
                    end

                    onAccent(function()
                        if CurrentValue then
                            Switch.BackgroundColor3 = Accent("dark")
                        end
                    end)

                    ui_disconnectables[#ui_disconnectables+1] = Click.InputBegan:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1
                            or input.UserInputType == Enum.UserInputType.Touch
                        then
                            TweenService:Create(ball, TweenInfo.new(0.15, Enum.EasingStyle.Sine), {Size = UDim2.new(0, 16, 0, 10)}):Play()
                        end
                    end)

                    ui_disconnectables[#ui_disconnectables+1] = Click.InputEnded:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1
                            or input.UserInputType == Enum.UserInputType.Touch
                        then
                            TweenService:Create(ball, TweenInfo.new(0.15, Enum.EasingStyle.Sine), {Size = UDim2.new(0, 16, 0, 16)}):Play()
                        end
                    end)
                end

                local F = Window.Flags[Flag]
                function F:Set(New, IsSave)
                    CurrentValue = New
                    Window.Flags[Flag].CurrentValue = CurrentValue
                    animation()
                    if not IsSave then
                        PlaySound("switch")
                    end
                    task.spawn(function()
                        Library:SafeCallback(Callback, Name, 'toggle', CurrentValue, IsSave)
                    end)
                end

                local toset

                if CurrentValue then
                    toset = (CurrentValue ~= nil and CurrentValue ~= false) and true or nil
                end
                if SaveTable[Flag] and SaveTable[Flag].CurrentValue ~= nil and not Properties.NoSave then
                    toset = SaveTable[Flag].CurrentValue
                end
                if toset ~= nil then
                    F:Set(toset, true)
                end
                
                ui_disconnectables[#ui_disconnectables+1] = Click.MouseButton1Click:Connect(function()
                    F:Set(not CurrentValue)
                end)

                if not CurrentValue and TextMode then
                    animation()
                end

                return F
            end
            
            function Tab:CreateButton(Properties)
                local Name = Properties.Name
                local Callback = Properties.Callback or function() end
                table.insert(this.Features, Name)
                
                local Button = Instance.new("Frame")
                local TextLabel = Instance.new("TextLabel")
                local UICorner = Instance.new("UICorner")
                local ImageLabel = Instance.new("ImageLabel")
                local HelpIcon = Instance.new("ImageLabel")

                Button.Name = "Button"
                Button.Parent = ScrollingFrame
                insertintosection(Button)
                Button.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                Button.BackgroundTransparency = 0.450
                Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Button.BorderSizePixel = 0
                Button.Size = UDim2.new(1, -((IsMobile or _G.SINGLE_COLUMNS) and 29 or 10), 0, 32)
                Button.ClipsDescendants = true

                TextLabel.Parent = Button
                TextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                TextLabel.BackgroundTransparency = 1.000
                TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
                TextLabel.BorderSizePixel = 0
                TextLabel.Position = UDim2.new(0, 10, 0, 0)
                TextLabel.Size = UDim2.new(0.5, 0, 0, 32)
                TextLabel.Font = Enum.Font.GothamMedium
                TextLabel.Text = Name
                TextLabel.TextColor3 = Color3.fromRGB(199, 199, 199)
                TextLabel.TextSize = 12.000
                TextLabel.TextXAlignment = Enum.TextXAlignment.Left
                addToolTip(HelpIcon, Properties)

                if Properties.ToolTip then
                    local infoasset = getIcon("info")
                    HelpIcon.Parent = Button
                    HelpIcon.AnchorPoint = Vector2.new(1, 0)
                    HelpIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    HelpIcon.BackgroundTransparency = 1.000
                    HelpIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
                    HelpIcon.BorderSizePixel = 0
                    HelpIcon.Position = UDim2.new(1, -30, 0, 6)
                    HelpIcon.Size = UDim2.new(0, 20, 0, 20)
                    HelpIcon.Image = infoasset.id
                    HelpIcon.ImageRectOffset = infoasset.imageRectOffset
                    HelpIcon.ImageRectSize = infoasset.imageRectSize
                end

                UICorner.CornerRadius = UDim.new(0, 5)
                UICorner.Parent = Button

                local mouseasset = getIcon("mouse-pointer-2")
                ImageLabel.Parent = Button
                ImageLabel.AnchorPoint = Vector2.new(1, 0)
                ImageLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                ImageLabel.BackgroundTransparency = 1.000
                ImageLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
                ImageLabel.BorderSizePixel = 0
                ImageLabel.Position = UDim2.new(1, -4, 0, 6)
                ImageLabel.Size = UDim2.new(0, 20, 0, 20)
                ImageLabel.Image = mouseasset.id
                ImageLabel.ImageRectOffset = mouseasset.imageRectOffset
                ImageLabel.ImageRectSize = mouseasset.imageRectSize

                local bigclicker = Instance.new("TextButton")
                bigclicker.Parent = Button
                bigclicker.Text = ""
                bigclicker.BackgroundTransparency = 1
                bigclicker.Size = UDim2.new(1, -(Properties.ToolTip and 57 or 31 ), 1, 0)

                local isdown = false
                ui_disconnectables[#ui_disconnectables+1] = bigclicker.MouseButton1Click:Connect(function()
                    task.spawn(function()
                        Library:SafeCallback(Callback, Name, 'button')
                    end)
                end)
                ui_disconnectables[#ui_disconnectables+1] = bigclicker.MouseButton1Down:Connect(function()
                    isdown = true
                end)
                ui_disconnectables[#ui_disconnectables+1] = bigclicker.MouseButton1Up:Connect(function()
                    isdown = false
                end)

                ui_disconnectables[#ui_disconnectables+1] = bigclicker.InputBegan:Connect(function(type)
                    if type.UserInputType == Enum.UserInputType.Touch or type.UserInputType == Enum.UserInputType.MouseButton1 then
                        local absPos = Button.AbsolutePosition
                        local localX = type.Position.X - absPos.X
                        local localY = type.Position.Y - absPos.Y
                        createRipple(Button, localX, localY)
                    end
                end)
            end
            
            function Tab:CreateSlider(Properties)
                local Name = Properties.Name
                local Range = Properties.Range
                local Min = Range[1]
                local Max = Range[2]
                local CurrentValue = Properties.CurrentValue
                local Flag = Properties.Flag
                Window.Flags[Flag] = {CurrentValue = CurrentValue}
                local Callback = Properties.Callback or function() end
                local Suffix = Properties.Suffix or ""
                local Increment = Properties.Increment
                local FormatType = Properties.FormatType
                table.insert(this.Features, Name)

                local Slider = Instance.new("Frame")
                local SliderName = Instance.new("TextLabel")
                local ValueBox = Instance.new("TextBox")
                local UICorner = Instance.new("UICorner")
                local Bar = Instance.new("Frame")
                local UICorner_2 = Instance.new("UICorner")
                local Ball = Instance.new("Frame")
                local UICorner_3 = Instance.new("UICorner")
                local Fill = Instance.new("Frame")
                local UICorner_4 = Instance.new("UICorner")
                Slider.Name = "Slider"
                Slider.Parent = ScrollingFrame
                insertintosection(Slider)
                Slider.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                Slider.BackgroundTransparency = 0.450
                Slider.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Slider.BorderSizePixel = 0
                Slider.Size = UDim2.new(1, -((IsMobile or _G.SINGLE_COLUMNS) and 29 or 10), 0, 32)
                SliderName.Name = "SliderName"
                SliderName.Parent = Slider
                SliderName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                SliderName.BackgroundTransparency = 1.000
                SliderName.BorderColor3 = Color3.fromRGB(0, 0, 0)
                SliderName.BorderSizePixel = 0
                SliderName.Position = UDim2.new(0, 10, 0, 0)
                SliderName.Size = UDim2.new(0.5, -40, 0, 32)
                SliderName.Font = Enum.Font.GothamMedium
                SliderName.Text = Name
                SliderName.TextColor3 = Color3.fromRGB(199, 199, 199)
                SliderName.TextSize = 12.000
                SliderName.TextXAlignment = Enum.TextXAlignment.Left
                SliderName.RichText = true
                addToolTip(SliderName, Properties)
                ValueBox.Name = "ValueBox"
                ValueBox.Parent = Slider
                ValueBox.BackgroundTransparency = 1
                ValueBox.BorderSizePixel = 0
                ValueBox.AutomaticSize = Enum.AutomaticSize.X
                ValueBox.Size = UDim2.new(0, 24, 0, 32)
                ValueBox.Font = Enum.Font.GothamMedium
                ValueBox.TextSize = 12.000
                ValueBox.TextColor3 = Color3.fromRGB(255, 255, 255)
                ValueBox.TextXAlignment = Enum.TextXAlignment.Left
                ValueBox.ClearTextOnFocus = false
                ValueBox.RichText = true
                ValueBox.Text = ""
                UICorner.CornerRadius = UDim.new(0, 5)
                UICorner.Parent = Slider
                Bar.Name = "Bar"
                Bar.Parent = Slider
                Bar.AnchorPoint = Vector2.new(1, 0)
                Bar.BackgroundColor3 = Color3.fromRGB(109, 109, 129)
                Bar.BackgroundTransparency = 0.500
                Bar.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Bar.BorderSizePixel = 0
                Bar.Position = UDim2.new(1, -16, 0, 13)
                Bar.Size = UDim2.new(0, 120, 0, 6)
                UICorner_2.CornerRadius = UDim.new(1, 0)
                UICorner_2.Parent = Bar
                Ball.Name = "Ball"
                Ball.Parent = Bar
                Ball.AnchorPoint = Vector2.new(0.5, 0.5)
                Ball.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                Ball.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Ball.BorderSizePixel = 0
                Ball.Position = UDim2.new(0.5, 0, 0.5, 0)
                Ball.Size = UDim2.new(0, 16, 0, 16)
                Ball.ZIndex = 2
                UICorner_3.CornerRadius = UDim.new(1, 0)
                UICorner_3.Parent = Ball
                Fill.Name = "Fill"
                Fill.Parent = Bar
                bindAccent(Fill, "BackgroundColor3", "mid")
                Fill.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Fill.BorderSizePixel = 0
                Fill.Size = UDim2.new(0.5, 0, 1, 0)
                UICorner_4.CornerRadius = UDim.new(1, 0)
                UICorner_4.Parent = Fill
                local dd = Instance.new("UIDragDetector")
                dd.Parent = Bar
                dd.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
                dd:Clone().Parent = Ball

                local BAR_DEFAULT_SIZE = UDim2.new(0, 120, 0, 6)
                local BAR_HOVER_SIZE = UDim2.new(0, 120, 0, 9)
                local BALL_DEFAULT_SIZE = UDim2.new(0, 16, 0, 16)
                local BALL_HOVER_SIZE = UDim2.new(0, 20, 0, 20)
                local TWEEN_INFO = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

                local allowNegative = Min < 0
                local allowDecimal = true

                local function reposition()
                    ValueBox.Position = UDim2.new(0, 10 + SliderName.TextBounds.X + 4, 0, 0)
                end
                reposition()
                ui_disconnectables[#ui_disconnectables+1] = SliderName:GetPropertyChangedSignal("TextBounds"):Connect(reposition)

                local function valueToAlpha(val)
                    return (val - Min) / (Max - Min)
                end

                local function alphaToValue(alpha)
                    local raw = alpha * (Max - Min) + Min
                    local stepped = math.round(raw / Increment) * Increment
                    local decimals = math.max(0, math.ceil(-math.log10(Increment)))
                    return tonumber(string.format("%." .. decimals .. "f", math.clamp(stepped, Min, Max)))
                end

                local function labelText(val)
                    return "<font color=\"" .. rgbString(Accent("mid")) .. "\">" .. (FormatType == "time" and truncatetime(val) or val) .. "<font color=\"rgb(141, 141, 141)\">" .. Suffix .. "</font></font>"
                end

                local function renderValue()
                    ValueBox.RichText = true
                    ValueBox.Text = labelText(Window.Flags[Flag].CurrentValue)
                end

                local function updateVisuals(alpha, tween)
                    if not ValueBox:IsFocused() then
                        renderValue()
                    end
                    local targetFill = UDim2.new(alpha, 0, 1, 0)
                    local targetBall = UDim2.new(alpha, 0, 0.5, 0)
                    if tween then
                        TweenService:Create(Fill, TWEEN_INFO, {Size = targetFill}):Play()
                        TweenService:Create(Ball, TWEEN_INFO, {Position = targetBall}):Play()
                    else
                        Fill.Size = targetFill
                        Ball.Position = targetBall
                    end
                end

                if SaveTable[Flag] then
                    CurrentValue = SaveTable[Flag].CurrentValue
                    Window.Flags[Flag] = {CurrentValue = CurrentValue}
                    task.spawn(function()
                        Library:SafeCallback(Callback, Name, 'slider', CurrentValue)
                    end)
                end

                updateVisuals(valueToAlpha(CurrentValue), false)

                local dragging = false

                local function setValue(newValue, bypassIncrement)
                    if bypassIncrement then
                        newValue = math.clamp(newValue, Min, Max)
                    else
                        newValue = alphaToValue(valueToAlpha(math.clamp(newValue, Min, Max)))
                    end
                    if newValue ~= Window.Flags[Flag].CurrentValue then
                        Window.Flags[Flag].CurrentValue = newValue
                        updateVisuals(valueToAlpha(newValue), true)
                        PlaySound("tick", {
                            Volume = 0.1
                        })
                        Library:SafeCallback(Callback, Name, 'slider', newValue)
                    end
                end

                local function onDrag(inputX)
                    local barPos = Bar.AbsolutePosition.X
                    local barSize = Bar.AbsoluteSize.X
                    local alpha = math.clamp((inputX - barPos) / barSize, 0, 1)
                    setValue(alphaToValue(alpha))
                end

                ui_disconnectables[#ui_disconnectables+1] = ValueBox.Focused:Connect(function()
                    ValueBox.RichText = false
                    ValueBox.Text = tostring(Window.Flags[Flag].CurrentValue)
                end)

                ui_disconnectables[#ui_disconnectables+1] = ValueBox:GetPropertyChangedSignal("Text"):Connect(function()
                    if not ValueBox:IsFocused() or ValueBox.RichText then return end
                    local t = ValueBox.Text
                    local neg = allowNegative and t:sub(1, 1) == "-"
                    t = t:gsub(allowDecimal and "[^%d%.]" or "[^%d]", "")
                    if allowDecimal then
                        local first = t:find(".", 1, true)
                        if first then
                            t = t:sub(1, first) .. t:sub(first + 1):gsub("%.", "")
                        end
                    end
                    if neg then t = "-" .. t end
                    if t ~= ValueBox.Text then
                        ValueBox.Text = t
                    end
                end)

                ui_disconnectables[#ui_disconnectables+1] = ValueBox.FocusLost:Connect(function()
                    local num = tonumber(ValueBox.Text)
                    if num then
                        setValue(num, not Properties.StrictIncrement)
                    end
                    renderValue()
                end)

                local Hover = false
                local Hover2 = false
                ui_disconnectables[#ui_disconnectables+1] = Bar.MouseEnter:Connect(function()
                    Hover = true
                    TweenService:Create(Bar, TWEEN_INFO, {Size = BAR_HOVER_SIZE}):Play()
                    TweenService:Create(Ball, TWEEN_INFO, {Size = BALL_HOVER_SIZE}):Play()
                end)
                ui_disconnectables[#ui_disconnectables+1] = Bar.MouseLeave:Connect(function()
                    Hover = false
                    if not Hover2 and not dragging then
                        TweenService:Create(Bar, TWEEN_INFO, {Size = BAR_DEFAULT_SIZE}):Play()
                        TweenService:Create(Ball, TWEEN_INFO, {Size = BALL_DEFAULT_SIZE}):Play()
                    end
                end)
                ui_disconnectables[#ui_disconnectables+1] = Ball.MouseEnter:Connect(function()
                    Hover2 = true
                    TweenService:Create(Bar, TWEEN_INFO, {Size = BAR_HOVER_SIZE}):Play()
                    TweenService:Create(Ball, TWEEN_INFO, {Size = BALL_HOVER_SIZE}):Play()
                end)
                ui_disconnectables[#ui_disconnectables+1] = Ball.MouseLeave:Connect(function()
                    Hover2 = false
                    if not Hover and not dragging then
                        TweenService:Create(Bar, TWEEN_INFO, {Size = BAR_DEFAULT_SIZE}):Play()
                        TweenService:Create(Ball, TWEEN_INFO, {Size = BALL_DEFAULT_SIZE}):Play()
                    end
                end)

                ui_disconnectables[#ui_disconnectables+1] = Ball.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        onDrag(input.Position.X)
                    end
                end)

                ui_disconnectables[#ui_disconnectables+1] = Bar.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        onDrag(input.Position.X)
                    end
                end)

                ui_disconnectables[#ui_disconnectables+1] = UserInputService.InputChanged:Connect(function(input)
                    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        onDrag(input.Position.X)
                    end
                end)

                ui_disconnectables[#ui_disconnectables+1] = UserInputService.InputEnded:Connect(function(input)
                    if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                        dragging = false
                        if input.UserInputType == Enum.UserInputType.Touch or (not Hover and not Hover2) then
                            TweenService:Create(Bar, TWEEN_INFO, {Size = BAR_DEFAULT_SIZE}):Play()
                            TweenService:Create(Ball, TWEEN_INFO, {Size = BALL_DEFAULT_SIZE}):Play()
                        end
                    end
                end)

                onAccent(function()
                    if not ValueBox:IsFocused() then
                        renderValue()
                    end
                end)
            end
            
            function Tab:CreateDropdown(Properties)
                local Name = Properties.Name
                local Flag = Properties.Flag
                local CurrentOption = deepcopy(Properties.CurrentOption)
                local Options = deepcopy(Properties.Options)
                local MultipleOptions = Properties.MultipleOptions
                local Searchable = Properties.Searchable == true
                local SearchOffset = Searchable and 28 or 0
                local Callback = Properties.Callback or function() end
                table.insert(this.Features, Name)
                
                local Dropdown = Instance.new("Frame")
                local DropdownName = Instance.new("TextLabel")
                local UICorner = Instance.new("UICorner")
                local ImageLabel = Instance.new("ImageLabel")
                local ScrollingFrame2 = Instance.new("ScrollingFrame")
                local UIListLayout = Instance.new("UIListLayout")

                Dropdown.Name = "Dropdown"
                Dropdown.Parent = ScrollingFrame
                insertintosection(Dropdown)
                Dropdown.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                Dropdown.BackgroundTransparency = 0.450
                Dropdown.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Dropdown.BorderSizePixel = 0
                Dropdown.ClipsDescendants = true
                Dropdown.Size = UDim2.new(1, -((IsMobile or _G.SINGLE_COLUMNS) and 29 or 10), 0, 32)
                Dropdown.ClipsDescendants = true

                DropdownName.Name = "SliderName"
                DropdownName.Parent = Dropdown
                DropdownName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                DropdownName.BackgroundTransparency = 1.000
                DropdownName.BorderColor3 = Color3.fromRGB(0, 0, 0)
                DropdownName.BorderSizePixel = 0
                DropdownName.Position = UDim2.new(0, 10, 0, 0)
                DropdownName.Size = UDim2.new(0.5, 0, 0, 32)
                DropdownName.Font = Enum.Font.GothamMedium
                DropdownName.TextColor3 = Color3.fromRGB(199, 199, 199)
                DropdownName.TextSize = 12.000
                DropdownName.TextXAlignment = Enum.TextXAlignment.Left
                DropdownName.RichText = true
                addToolTip(DropdownName, Properties)

                UICorner.CornerRadius = UDim.new(0, 5)
                UICorner.Parent = Dropdown

                ImageLabel.Parent = Dropdown
                ImageLabel.AnchorPoint = Vector2.new(1, 0)
                ImageLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                ImageLabel.BackgroundTransparency = 1.000
                ImageLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
                ImageLabel.BorderSizePixel = 0
                ImageLabel.Position = UDim2.new(1, -4, 0, 6)
                ImageLabel.Size = UDim2.new(0, 20, 0, 20)
                ImageLabel.Image = "rbxassetid://130996747355335"

                ScrollingFrame2.Parent = Dropdown
                ScrollingFrame2.Active = true
                ScrollingFrame2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                ScrollingFrame2.BackgroundTransparency = 1.000
                ScrollingFrame2.BorderColor3 = Color3.fromRGB(0, 0, 0)
                ScrollingFrame2.BorderSizePixel = 0
                ScrollingFrame2.Position = UDim2.new(0, 10, 0, 32 + SearchOffset)
                ScrollingFrame2.Size = UDim2.new(1, -20, 1, -(42 + SearchOffset))
                ScrollingFrame2.ScrollBarThickness = 8
                ScrollingFrame2.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
                ScrollingFrame2.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
                ScrollingFrame2.AutomaticCanvasSize = Enum.AutomaticSize.Y
                ScrollingFrame2.CanvasSize = UDim2.new(0, 0, 0, 0)
                ScrollingFrame2.Visible = false

                UIListLayout.Parent = ScrollingFrame2
                UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
                UIListLayout.Padding = UDim.new(0, 4)
                UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left

                local function ValuesToTable(vals)
                    local a = {}
                    for i, _ in pairs(vals) do
                        if _ == true then
                            table.insert(a, i)
                        end
                    end
                    return a
                end

                local function TableToValues(vals)
                    local a = {}
                    for _, v in pairs(vals) do
                        a[v] = true
                    end
                    return a
                end

                local function DeepEqual(a, b)
                    if type(a) ~= type(b) then return false end
                    if type(a) ~= "table" then return a == b end
                    for k, v in pairs(a) do
                        if not DeepEqual(v, b[k]) then return false end
                    end
                    for k in pairs(b) do
                        if a[k] == nil then return false end
                    end
                    return true
                end

                if (SaveTable[Flag] or {}).CurrentOption and not DeepEqual(SaveTable[Flag].CurrentOption, Options) then
                    CurrentOption = SaveTable[Flag].CurrentOption
                    task.spawn(function()
                        Library:SafeCallback(Callback, Name, 'dropdown', CurrentOption,true)
                    end)
                end
                local Values = {}
                for i, v in pairs(Options) do
                    Values[v] = false
                end
                for i, v in pairs(CurrentOption) do
                    Values[v] = true
                end
                Window.Flags[Flag] = {CurrentOption = ValuesToTable(Values)}
                
                local Click = Instance.new("TextButton")
                Click.Parent = Dropdown
                Click.Text = ""
                Click.ZIndex = 2
                Click.BackgroundTransparency = 1
                Click.BorderSizePixel = 0
                Click.Size = UDim2.new(1, 0, 0, 32)
                
                local shadow
                if #Options > 3 then
                    shadow = addShadow(ScrollingFrame2)
                    shadow.Visible = false
                end

                local SearchFrame, SearchBox, SearchStroke
                local function ApplyFilter()
                    if not SearchBox then return end
                    local words = {}
                    for w in SearchBox.Text:lower():gmatch("%S+") do
                        words[#words + 1] = w
                    end
                    for _, o in pairs(ScrollingFrame2:GetChildren()) do
                        if o.Name == "Option" then
                            local text = o.OName.Text:lower()
                            local ok = true
                            for _, w in ipairs(words) do
                                if not text:find(w, 1, true) then
                                    ok = false
                                    break
                                end
                            end
                            o.Visible = ok
                        end
                    end
                    ScrollingFrame2.CanvasPosition = Vector2.new(0, 0)
                end

                if Searchable then
                    SearchFrame = Instance.new("Frame")
                    SearchFrame.Name = "SearchFrame"
                    SearchFrame.Parent = Dropdown
                    SearchFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                    SearchFrame.BackgroundTransparency = 0.5
                    SearchFrame.BorderSizePixel = 0
                    SearchFrame.Position = UDim2.new(0, 10, 0, 36)
                    SearchFrame.Size = UDim2.new(1, -20, 0, 22)
                    SearchFrame.ZIndex = 2
                    SearchFrame.Visible = false

                    local SCorner = Instance.new("UICorner")
                    SCorner.CornerRadius = UDim.new(0, 5)
                    SCorner.Parent = SearchFrame

                    SearchStroke = Instance.new("UIStroke")
                    SearchStroke.Color = Color3.fromRGB(70, 70, 70)
                    SearchStroke.Thickness = 1
                    SearchStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                    SearchStroke.Parent = SearchFrame

                    SearchBox = Instance.new("TextBox")
                    SearchBox.Name = "SearchBox"
                    SearchBox.Parent = SearchFrame
                    SearchBox.BackgroundTransparency = 1
                    SearchBox.BorderSizePixel = 0
                    SearchBox.Position = UDim2.new(0, 8, 0, 0)
                    SearchBox.Size = UDim2.new(1, -16, 1, 0)
                    SearchBox.ZIndex = 3
                    SearchBox.ClearTextOnFocus = false
                    SearchBox.Font = Enum.Font.GothamMedium
                    SearchBox.PlaceholderText = "Search..."
                    SearchBox.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
                    SearchBox.Text = ""
                    SearchBox.TextColor3 = Color3.fromRGB(199, 199, 199)
                    SearchBox.TextSize = 12.000
                    SearchBox.TextXAlignment = Enum.TextXAlignment.Left

                    ui_disconnectables[#ui_disconnectables+1] = SearchBox:GetPropertyChangedSignal("Text"):Connect(ApplyFilter)
                    ui_disconnectables[#ui_disconnectables+1] = SearchBox.Focused:Connect(function()
                        TweenService:Create(SearchStroke, TweenInfo.new(0.15), {Color = Accent("mid")}):Play()
                    end)
                    ui_disconnectables[#ui_disconnectables+1] = SearchBox.FocusLost:Connect(function()
                        TweenService:Create(SearchStroke, TweenInfo.new(0.15), {Color = Color3.fromRGB(70, 70, 70)}):Play()
                    end)
                    onAccent(function()
                        if SearchBox:IsFocused() then
                            SearchStroke.Color = Accent("mid")
                        end
                    end)
                end
                
                local Opened = false
                ui_disconnectables[#ui_disconnectables+1] = Click.MouseButton1Click:Connect(function(input)
                    Opened = not Opened
                    PlaySound("click")
                    if shadow then
                        shadow.Visible = Opened
                    end
                    ScrollingFrame2.Visible = Opened
                    if SearchFrame then
                        SearchFrame.Visible = Opened
                    end
                    if Opened then
                        local NewY = math.clamp(38 + (#Options * (28 + UIListLayout.Padding.Offset)), 0, 38 + (3 * (28 + UIListLayout.Padding.Offset))) + SearchOffset
                        TweenService:Create(Dropdown, TweenInfo.new(0.3), {Size = UDim2.new(Dropdown.Size.X.Scale, Dropdown.Size.X.Offset, Dropdown.Size.Y.Scale, NewY)}):Play()
                    else
                        if SearchBox then
                            SearchBox:ReleaseFocus()
                            SearchBox.Text = ""
                        end
                        ScrollingFrame2.CanvasPosition = Vector2.new(0, 0)
                        TweenService:Create(Dropdown, TweenInfo.new(0.3), {Size = UDim2.new(Dropdown.Size.X.Scale, Dropdown.Size.X.Offset, Dropdown.Size.Y.Scale, 32)}):Play()
                    end
                end)
                
                local DropdownData = {
                    __DropdownOptions = {}
                }
                local function GetGoodstring(tbl)
                    local John = {}
                    
                    for i, v in pairs(tbl) do
                        if v == true then
                            table.insert(John, tostring(i))
                        end
                    end
                    
                    return #John == 1 and John[1] or ((#John == 0 and "no" or #John) .. " options")
                end
                
                function DropdownData:SetTitle(NewTitle)
                    Name = NewTitle
                    DropdownName.Text = Name .. " <font color=\"rgb(100, 100, 100)\">" .. GetGoodstring(Values) .. "</font>"
                end
                
                DropdownData:SetTitle(Name)
                            
                local function RefreshDropdown(List)
                    Options = List
                    for i, v in pairs(ScrollingFrame2:GetChildren()) do
                        if v.Name == "Option" then
                            v:Destroy()
                        end
                    end
                    for i, v in pairs(List) do
                        local Option = Instance.new("Frame")
                        local UICorner_2 = Instance.new("UICorner")
                        local OName = Instance.new("TextLabel")
                        local ONameShadow = Instance.new("TextLabel")
                        
                        Option.Name = "Option"
                        Option.Parent = ScrollingFrame2
                        Option.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
                        Option.BackgroundTransparency = 0.800
                        Option.BorderColor3 = Color3.fromRGB(0, 0, 0)
                        Option.BorderSizePixel = 0
                        Option.Size = UDim2.new(1, 0, 0, 28)
                        Option.ClipsDescendants = true

                        UICorner_2.CornerRadius = UDim.new(0, 5)
                        UICorner_2.Parent = Option

                        OName.Name = "OName"
                        OName.Parent = Option
                        OName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                        OName.BackgroundTransparency = 1.000
                        OName.BorderColor3 = Color3.fromRGB(0, 0, 0)
                        OName.BorderSizePixel = 0
                        OName.Position = UDim2.new(0, 10, 0, 0)
                        OName.Size = UDim2.new(1, -20, 1, 0)
                        OName.ZIndex = 2
                        OName.Font = Enum.Font.GothamMedium
                        OName.Text = tostring(v)
                        OName.TextColor3 = Color3.fromRGB(199, 199, 199)
                        OName.TextSize = 12.000
                        OName.TextXAlignment = Enum.TextXAlignment.Left

                        ONameShadow.Name = "ONameShadow"
                        ONameShadow.Parent = Option
                        ONameShadow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                        ONameShadow.BackgroundTransparency = 1.000
                        ONameShadow.BorderColor3 = Color3.fromRGB(0, 0, 0)
                        ONameShadow.BorderSizePixel = 0
                        ONameShadow.Position = UDim2.new(0, 11, 0, 1)
                        ONameShadow.Size = UDim2.new(1, -20, 1, 0)
                        ONameShadow.Font = Enum.Font.GothamMedium
                        ONameShadow.Text = tostring(v)
                        ONameShadow.TextColor3 = Color3.fromRGB(0, 0, 0)
                        ONameShadow.TextSize = 12.000
                        ONameShadow.TextXAlignment = Enum.TextXAlignment.Left
                        
                        local Click = Instance.new("TextButton")
                        Click.Parent = Option
                        Click.Text = ""
                        Click.ZIndex = 2
                        Click.BackgroundTransparency = 1
                        Click.BorderSizePixel = 0
                        Click.Size = UDim2.fromScale(1, 1)
                        
                        table.insert(DropdownData.__DropdownOptions, {
                            Title = setmetatable({}, {
                                __newindex = function(a, b, c)
                                    if b == "Text" then
                                        OName.Text = c
                                        ONameShadow.Text = c
                                    end
                                end,
                            })
                        })
                        
                        local TInfo = TweenInfo.new(0.1, Enum.EasingStyle.Linear)
                        
                        ui_disconnectables[#ui_disconnectables+1] = Click.MouseButton1Click:Connect(function()
                            if Values[v] == true and not MultipleOptions then -- stop being able to unselect the selected option if multiple options if off, always have 1 selected
                                return
                            end
                            Values[v] = not Values[v]
                            if not MultipleOptions then
                                for e, b in pairs(Values) do
                                    if e ~= v then
                                        Values[e] = false
                                    end
                                end
                                for i, v in pairs(ScrollingFrame2:GetChildren()) do
                                    if v.Name == "Option" then
                                        TweenService:Create(v, TInfo, {BackgroundColor3 = Color3.fromRGB(100, 100, 100)}):Play()
                                        TweenService:Create(v.OName, TInfo, {TextColor3 = Color3.fromRGB(199, 199, 199)}):Play()
                                    end
                                end
                            end
                            if Values[v] then
                                TweenService:Create(Option, TInfo, {BackgroundColor3 = Accent("mid")}):Play()
                                TweenService:Create(OName, TInfo, {TextColor3 = Accent("mid")}):Play()
                            else
                                TweenService:Create(Option, TInfo, {BackgroundColor3 = Color3.fromRGB(100, 100, 100)}):Play()
                                TweenService:Create(OName, TInfo, {TextColor3 = Color3.fromRGB(199, 199, 199)}):Play()
                            end
                            
                            DropdownData:SetTitle(Name)
                            
                            Window.Flags[Flag] = {CurrentOption = ValuesToTable(Values)}
                            task.spawn(function()
                                Library:SafeCallback(Callback, Name, 'dropdown', ValuesToTable(Values))
                            end)
                        end)
                        
                        ui_disconnectables[#ui_disconnectables+1] = Click.InputBegan:Connect(function(input)
                            if input.UserInputType == Enum.UserInputType.MouseButton1
                                or input.UserInputType == Enum.UserInputType.Touch
                            then
                                local absPos = Option.AbsolutePosition
                                local localX = input.Position.X - absPos.X
                                local localY = input.Position.Y - absPos.Y
                                createRipple(Option, localX, localY)
                            end
                        end)
                        
                        onAccent(function()
                            if Values[v] then
                                Option.BackgroundColor3 = Accent("mid")
                                OName.TextColor3 = Accent("mid")
                            end
                        end)
                    end
                    ApplyFilter()
                end
                RefreshDropdown(Options)
                function DropdownData:Refresh(new)
                    RefreshDropdown(new)
                end
                
                return DropdownData
            end

            function Tab:CreateKeybind(Properties)
                local CurrentKeybind = Properties.CurrentKeybind
                local Name = Properties.Name
                local Flag = Properties.Flag
                local Callback = Properties.Callback or function() end
                table.insert(this.Features, Name)

                if Flag then
                    local saved = SaveTable[Flag]
                    if saved and saved.CurrentValue ~= nil and not Properties.NoSave then
                        local v = saved.CurrentValue
                        if v == "" then
                            CurrentKeybind = nil
                        elseif Enum.KeyCode:FromName(v) then
                            CurrentKeybind = v
                        end
                    end
                    Window.Flags[Flag] = {CurrentValue = CurrentKeybind or ""}
                end

                local Keybind = Instance.new("Frame")
                local KeybindName = Instance.new("TextLabel")
                local UICorner = Instance.new("UICorner")
                local Frame = Instance.new("Frame")
                local UICorner_2 = Instance.new("UICorner")
                local TextLabel = Instance.new("TextButton")
                local ImageLabel = Instance.new("ImageLabel")
                Keybind.Name = "Keybind"
                Keybind.Parent = ScrollingFrame
                insertintosection(Keybind)
                Keybind.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                Keybind.BackgroundTransparency = 0.450
                Keybind.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Keybind.BorderSizePixel = 0
                Keybind.ClipsDescendants = true
                Keybind.Size = UDim2.new(1, -((IsMobile or _G.SINGLE_COLUMNS) and 29 or 10), 0, 32)
                KeybindName.Name = "KeybindName"
                KeybindName.Parent = Keybind
                KeybindName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                KeybindName.BackgroundTransparency = 1.000
                KeybindName.BorderColor3 = Color3.fromRGB(0, 0, 0)
                KeybindName.BorderSizePixel = 0
                KeybindName.Position = UDim2.new(0, 10, 0, 0)
                KeybindName.Size = UDim2.new(0.5, 0, 0, 32)
                KeybindName.Font = Enum.Font.GothamMedium
                KeybindName.Text = Name
                KeybindName.TextColor3 = Color3.fromRGB(199, 199, 199)
                KeybindName.TextSize = 12.000
                KeybindName.TextXAlignment = Enum.TextXAlignment.Left
                addToolTip(KeybindName, Properties)
                UICorner.CornerRadius = UDim.new(0, 5)
                UICorner.Parent = Keybind
                Frame.Parent = Keybind
                Frame.AnchorPoint = Vector2.new(1, 0)
                Frame.BackgroundColor3 = Color3.fromRGB(53, 53, 53)
                Frame.BackgroundTransparency = 0.700
                Frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Frame.BorderSizePixel = 0
                Frame.Position = UDim2.new(1, -4, 0, 4)
                Frame.Size = UDim2.new(0, 30, 0, 20)
                Frame.ClipsDescendants = true
                UICorner_2.CornerRadius = UDim.new(0, 5)
                UICorner_2.Parent = Frame
                TextLabel.Parent = Frame
                TextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                TextLabel.BackgroundTransparency = 1.000
                TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
                TextLabel.BorderSizePixel = 0
                TextLabel.Size = UDim2.new(1, 0, 1, 0)
                TextLabel.Font = Enum.Font.GothamMedium
                TextLabel.Text = CurrentKeybind or ""
                TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                TextLabel.TextSize = 14.000
                TextLabel.ClipsDescendants = true

                ImageLabel.Parent = Frame
                ImageLabel.AnchorPoint = Vector2.new(0.5, 0)
                ImageLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                ImageLabel.BackgroundTransparency = 1.000
                ImageLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
                ImageLabel.BorderSizePixel = 0
                ImageLabel.Position = UDim2.new(0.5, 0, 0, 2)
                ImageLabel.Size = UDim2.new(0, 16, 0, 16)
                ImageLabel.Image = "rbxassetid://121142147574111"
                ImageLabel.Visible = false

                if CurrentKeybind == nil then
                    ImageLabel.Visible = true
                end

                local KeyInfo = {KeyCode = CurrentKeybind, Callback = Callback, Pressable = true}
                table.insert(Window.Keybinds, KeyInfo)

                local function persist()
                    if Flag then
                        Window.Flags[Flag] = {CurrentValue = KeyInfo.KeyCode or ""}
                    end
                end

                local Debounce = false
                local Awaiting = false
                local PulseThread = nil

                local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                local tweenInfoBounce = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

                local function SetAwaiting()
                    if PulseThread then task.cancel(PulseThread) end
                    TweenService:Create(Frame, tweenInfo, {BackgroundColor3 = Accent("dark2"), BackgroundTransparency = 0.3}):Play()
                    TweenService:Create(TextLabel, tweenInfo, {TextColor3 = Accent("mid")}):Play()
                    PulseThread = task.spawn(function()
                        while Awaiting do
                            TweenService:Create(Frame, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {BackgroundTransparency = 0.1}):Play()
                            wait(0.5)
                            TweenService:Create(Frame, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {BackgroundTransparency = 0.4}):Play()
                            wait(0.5)
                        end
                    end)
                end

                local function SetKeybind(keyName)
                    if PulseThread then task.cancel(PulseThread) PulseThread = nil end
                    TweenService:Create(Frame, tweenInfo, {BackgroundColor3 = Color3.fromRGB(60, 180, 80), BackgroundTransparency = 0.2}):Play()
                    TweenService:Create(TextLabel, tweenInfo, {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()

                    wait()
                    local targetWidth = math.max(30, TextLabel.TextBounds.X + 16)
                    local bigSize = UDim2.new(0, targetWidth + 8, 0, 24)
                    local normalSize = UDim2.new(0, targetWidth, 0, 20)

                    TweenService:Create(Frame, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = bigSize}):Play()
                    task.delay(0.1, function()
                        TweenService:Create(Frame, tweenInfoBounce, {Size = normalSize}):Play()
                    end)
                    task.delay(0.4, function()
                        TweenService:Create(Frame, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
                            BackgroundColor3 = Color3.fromRGB(53, 53, 53), BackgroundTransparency = 0.700
                        }):Play()
                    end)
                end

                local function SetEmpty()
                    if PulseThread then task.cancel(PulseThread) PulseThread = nil end
                    TweenService:Create(Frame, tweenInfo, {BackgroundColor3 = Color3.fromRGB(53, 53, 53), BackgroundTransparency = 0.700}):Play()
                    TweenService:Create(TextLabel, tweenInfo, {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
                end

                ui_disconnectables[#ui_disconnectables+1] = TextLabel.MouseButton1Click:Connect(function()
                    if Debounce then return end
                    Debounce = true
                    KeyInfo.Pressable = false
                    ImageLabel.Visible = false
                    TextLabel.Text = "..."
                    Awaiting = true
                    SetAwaiting()
                    wait(0.1)
                    Debounce = false
                end)

                ui_disconnectables[#ui_disconnectables+1] = UserInputService.InputBegan:Connect(function(Input, Gpe)
                    RunService.Heartbeat:Wait()
                    if Unloaded then return end
                    if Gpe then return end
                    if Awaiting and Input.KeyCode.Name ~= "Unknown" then
                        local Previous = KeyInfo.KeyCode
                        KeyInfo.KeyCode = Input.KeyCode.Name
                        Awaiting = false
                        if Previous == KeyInfo.KeyCode then
                            KeyInfo.KeyCode = nil
                            ImageLabel.Visible = true
                            TextLabel.Text = ""
                            SetEmpty()
                            persist()
                            KeyInfo.Pressable = true
                            return
                        end
                        TextLabel.Text = KeyInfo.KeyCode
                        persist()
                        SetKeybind(KeyInfo.KeyCode)
                    end
                    
                    KeyInfo.Pressable = true
                end)
                
                local function UpdateFrameSize()
                    local textWidth = math.max(30, TextLabel.TextBounds.X + 16)
                    TweenService:Create(Frame, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Size = UDim2.new(0, textWidth, 0, 20)
                    }):Play()
                end
                
                ui_disconnectables[#ui_disconnectables+1] = RunService.RenderStepped:Connect(UpdateFrameSize)
            end
            
            function Tab:CreateInput(Properties)
                local Name = Properties.Name
                local Flag = Properties.Flag
                local RemoveTextAfterFocusLost = Properties.RemoveTextAfterFocusLost
                local CurrentValue = Properties.CurrentValue
                local PlaceholderText = Properties.PlaceholderText
                local Callback = Properties.Callback or function() end
                table.insert(this.Features, Name)
                Window.Flags[Flag] = {CurrentValue = CurrentValue}
                
                local Input = Instance.new("Frame")
                local KeybindName = Instance.new("TextLabel")
                local UICorner = Instance.new("UICorner")
                local Frame = Instance.new("Frame")
                local UICorner_2 = Instance.new("UICorner")
                local TextLabel = Instance.new("TextLabel")
                local ImageLabel = Instance.new("ImageLabel")
                local TextBox = Instance.new("TextBox")

                Input.Name = "Input"
                Input.Parent = ScrollingFrame
                insertintosection(Input)
                Input.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                Input.BackgroundTransparency = 0.450
                Input.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Input.BorderSizePixel = 0
                Input.ClipsDescendants = true
                Input.Size = UDim2.new(1, -((IsMobile or _G.SINGLE_COLUMNS) and 29 or 10), 0, 32)

                KeybindName.Name = "KeybindName"
                KeybindName.Parent = Input
                KeybindName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                KeybindName.BackgroundTransparency = 1.000
                KeybindName.BorderColor3 = Color3.fromRGB(0, 0, 0)
                KeybindName.BorderSizePixel = 0
                KeybindName.Position = UDim2.new(0, 10, 0, 0)
                KeybindName.Size = UDim2.new(0.5, 0, 0, 32)
                KeybindName.Font = Enum.Font.GothamMedium
                KeybindName.Text = Name
                KeybindName.TextColor3 = Color3.fromRGB(199, 199, 199)
                KeybindName.TextSize = 12.000
                KeybindName.TextXAlignment = Enum.TextXAlignment.Left
                addToolTip(KeybindName, Properties)

                UICorner.CornerRadius = UDim.new(0, 5)
                UICorner.Parent = Input

                Frame.Parent = Input
                Frame.AnchorPoint = Vector2.new(1, 0)
                Frame.BackgroundColor3 = Color3.fromRGB(53, 53, 53)
                Frame.BackgroundTransparency = 0.700
                Frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Frame.BorderSizePixel = 0
                Frame.ClipsDescendants = true
                Frame.Position = UDim2.new(1, -4, 0, 4)
                Frame.Size = UDim2.new(0, 0, 0, 20)

                UICorner_2.CornerRadius = UDim.new(0, 5)
                UICorner_2.Parent = Frame

                TextLabel.Parent = Frame
                TextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                TextLabel.BackgroundTransparency = 1.000
                TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
                TextLabel.BorderSizePixel = 0
                TextLabel.Size = UDim2.new(1, 0, 1, 0)
                TextLabel.Font = Enum.Font.GothamMedium
                TextLabel.Text = ""
                TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                TextLabel.TextSize = 14.000

                ImageLabel.Parent = Frame
                ImageLabel.AnchorPoint = Vector2.new(1, 0)
                ImageLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                ImageLabel.BackgroundTransparency = 1.000
                ImageLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
                ImageLabel.BorderSizePixel = 0
                ImageLabel.Position = UDim2.new(1, -8, 0, 2)
                ImageLabel.Size = UDim2.new(0, 16, 0, 16)
                ImageLabel.Image = "rbxassetid://76137750753739"
                bindAccent(ImageLabel, "ImageColor3", "light")

                TextBox.Parent = Frame
                TextBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                TextBox.BackgroundTransparency = 1.000
                TextBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
                TextBox.BorderSizePixel = 0
                TextBox.ClipsDescendants = true
                TextBox.Position = UDim2.new(0, 7, 0, 0)
                TextBox.Size = UDim2.new(1, -40, 1, 0)
                TextBox.Font = Enum.Font.GothamMedium
                TextBox.PlaceholderColor3 = Color3.fromRGB(127, 127, 127)
                TextBox.PlaceholderText = PlaceholderText or "Input Text"
                TextBox.Text = CurrentValue or ""
                bindAccent(TextBox, "TextColor3", "light")
                TextBox.TextSize = 12.000
                TextBox.TextXAlignment = Enum.TextXAlignment.Left
                TextBox.ClearTextOnFocus = Properties.ClearTextOnFocus
                
                ui_disconnectables[#ui_disconnectables+1] = TextBox.FocusLost:Connect(function()
                    local Text = TextBox.Text
                    Window.Flags[Flag] = {CurrentValue = Text}
                    if Properties.RemoveTextAfterFocusLost then
                        TextBox.Text = ""
                    end
                    task.spawn(function()
                        Library:SafeCallback(Callback, Name, 'input', Text)
                    end)
                end)

                if SaveTable[Flag] and not Properties.DontSave then
                    Window.Flags[Flag] = SaveTable[Flag]
                    TextBox.Text = tostring(SaveTable[Flag].CurrentValue)
                    task.spawn(function()
                        Library:SafeCallback(Callback, Name, 'input', TextBox.Text, true)
                    end)
                end
                
                ui_disconnectables[#ui_disconnectables+1] = RunService.RenderStepped:Connect(function()
                    local textWidth = math.max(30, TextBox.TextBounds.X + 50)
                    TweenService:Create(Frame, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Size = UDim2.new(0, math.clamp(textWidth, 0, 160), 0, 20)
                    }):Play()
                end)

                return {
                    Set = function(self, text)
                        TextBox.Text = tostring(text or "")
                        Window.Flags[Flag] = {CurrentValue = TextBox.Text}
                    end
                }
            end
            
            function Tab:CreateColorPicker(Properties)
                local Name = Properties.Name
                local Color = Properties.Color
                local Flag = Properties.Flag
                local Callback = Properties.Callback or function() end
                local function deformatclr(color)
                    local h,s,v = unpack(color:split('/'))
                    return Color3.fromHSV(tonumber(h),tonumber(s),tonumber(v))
                end
                if SaveTable[Flag] and SaveTable[Flag].Color and not Properties.DontSave then
                    Color = deformatclr(SaveTable[Flag].Color)
                end
                Window.Flags[Flag] = {Color = Color}
                table.insert(this.Features, Name)
                
                local Colorpicker = Instance.new("Frame")
                local ColorpickerName = Instance.new("TextLabel")
                local UICorner = Instance.new("UICorner")
                local ColorIndicatorBackground = Instance.new("Frame")
                local UICorner_2 = Instance.new("UICorner")
                local ColorIndicator = Instance.new("Frame")
                local UICorner_3 = Instance.new("UICorner")
                local ColorSlider = Instance.new("Frame")
                local UIGradient = Instance.new("UIGradient")
                local UICorner_5 = Instance.new("UICorner")
                local Base = Instance.new("Frame")
                local UICorner_6 = Instance.new("UICorner")
                local UIGradient_2 = Instance.new("UIGradient")
                local Overlay = Instance.new("Frame")
                local UICorner_7 = Instance.new("UICorner")
                local UIGradient_3 = Instance.new("UIGradient")
                local HexValue = Instance.new("Frame")
                local UICorner_8 = Instance.new("UICorner")
                local HexValueText = Instance.new("TextBox")
                local FormatIndication = Instance.new("TextLabel")
                local RgbValue = Instance.new("Frame")
                local UICorner_9 = Instance.new("UICorner")
                local RgbValueText = Instance.new("TextBox")
                local FormatIndication_2 = Instance.new("TextLabel")
                local HsvValue = Instance.new("Frame")
                local UICorner_10 = Instance.new("UICorner")
                local HsvValueText = Instance.new("TextBox")
                local FormatIndication_3 = Instance.new("TextLabel")

                Colorpicker.Name = "Colorpicker"
                Colorpicker.Parent = ScrollingFrame
                insertintosection(Colorpicker)
                Colorpicker.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                Colorpicker.BackgroundTransparency = 0.450
                Colorpicker.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Colorpicker.BorderSizePixel = 0
                Colorpicker.ClipsDescendants = true
                Colorpicker.Size = UDim2.new(1, -((IsMobile or _G.SINGLE_COLUMNS) and 29 or 10), 0, 32)

                ColorpickerName.Name = "SliderName"
                ColorpickerName.Parent = Colorpicker
                ColorpickerName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                ColorpickerName.BackgroundTransparency = 1.000
                ColorpickerName.BorderColor3 = Color3.fromRGB(0, 0, 0)
                ColorpickerName.BorderSizePixel = 0
                ColorpickerName.Position = UDim2.new(0, 10, 0, 0)
                ColorpickerName.Size = UDim2.new(0.5, 0, 0, 32)
                ColorpickerName.Font = Enum.Font.GothamMedium
                ColorpickerName.Text = Name
                ColorpickerName.TextColor3 = Color3.fromRGB(199, 199, 199)
                ColorpickerName.TextSize = 12.000
                ColorpickerName.TextXAlignment = Enum.TextXAlignment.Left
                addToolTip(ColorpickerName, Properties)

                UICorner.CornerRadius = UDim.new(0, 5)
                UICorner.Parent = Colorpicker

                ColorIndicatorBackground.Name = "ColorIndicatorBackground"
                ColorIndicatorBackground.Parent = Colorpicker
                ColorIndicatorBackground.AnchorPoint = Vector2.new(1, 0.5)
                ColorIndicatorBackground.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                ColorIndicatorBackground.BackgroundTransparency = 0.300
                ColorIndicatorBackground.BorderColor3 = Color3.fromRGB(0, 0, 0)
                ColorIndicatorBackground.BorderSizePixel = 0
                ColorIndicatorBackground.Position = UDim2.new(1, -4, 0, 16)
                ColorIndicatorBackground.Size = UDim2.new(0, 50, 0, 20)

                UICorner_2.CornerRadius = UDim.new(0, 5)
                UICorner_2.Parent = ColorIndicatorBackground

                ColorIndicator.Name = "ColorIndicator"
                ColorIndicator.Parent = Colorpicker
                ColorIndicator.AnchorPoint = Vector2.new(1, 0.5)
                ColorIndicator.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                ColorIndicator.BorderColor3 = Color3.fromRGB(0, 0, 0)
                ColorIndicator.BorderSizePixel = 0
                ColorIndicator.Position = UDim2.new(1, -6, 0, 16)
                ColorIndicator.Size = UDim2.new(0, 46, 0, 16)

                UICorner_3.CornerRadius = UDim.new(0, 4)
                UICorner_3.Parent = ColorIndicator

                ColorSlider.Name = "ColorSlider"
                ColorSlider.Parent = Colorpicker
                ColorSlider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                ColorSlider.BorderColor3 = Color3.fromRGB(27, 42, 53)
                ColorSlider.ClipsDescendants = true
                ColorSlider.Position = UDim2.new(0, 10, 0, 120)
                ColorSlider.Size = UDim2.new(0, 173, 0, 12)

                UIGradient.Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)), ColorSequenceKeypoint.new(0.06, Color3.fromRGB(255, 85, 0)), ColorSequenceKeypoint.new(0.11, Color3.fromRGB(255, 170, 0)), ColorSequenceKeypoint.new(0.17, Color3.fromRGB(254, 255, 0)), ColorSequenceKeypoint.new(0.22, Color3.fromRGB(169, 255, 0)), ColorSequenceKeypoint.new(0.28, Color3.fromRGB(83, 255, 0)), ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 1)), ColorSequenceKeypoint.new(0.39, Color3.fromRGB(0, 255, 86)), ColorSequenceKeypoint.new(0.45, Color3.fromRGB(0, 255, 171)), ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 252, 255)), ColorSequenceKeypoint.new(0.56, Color3.fromRGB(0, 167, 255)), ColorSequenceKeypoint.new(0.61, Color3.fromRGB(0, 82, 255)), ColorSequenceKeypoint.new(0.67, Color3.fromRGB(2, 0, 255)), ColorSequenceKeypoint.new(0.72, Color3.fromRGB(88, 0, 255)), ColorSequenceKeypoint.new(0.78, Color3.fromRGB(173, 0, 255)), ColorSequenceKeypoint.new(0.84, Color3.fromRGB(255, 0, 251)), ColorSequenceKeypoint.new(0.89, Color3.fromRGB(255, 0, 166)), ColorSequenceKeypoint.new(0.95, Color3.fromRGB(255, 0, 80)), ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0))}
                UIGradient.Parent = ColorSlider

                UICorner_5.CornerRadius = UDim.new(0, 6)
                UICorner_5.Parent = ColorSlider

                Base.Name = "Base"
                Base.Parent = Colorpicker
                Base.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                Base.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Base.BorderSizePixel = 0
                Base.Position = UDim2.new(0, 10, 0, 33)
                Base.Size = UDim2.new(0, 173, 0, 80)

                UICorner_6.CornerRadius = UDim.new(0, 6)
                UICorner_6.Parent = Base
                
                local HueThumb                = Instance.new("Frame")
                local HueThumbCorner          = Instance.new("UICorner")
                
                HueThumb.Name               = "HueThumb"
                HueThumb.Parent             = ColorSlider
                HueThumb.AnchorPoint        = Vector2.new(0.5, 0.5)
                HueThumb.BackgroundColor3       = Color3.fromRGB(255, 255, 255)
                HueThumb.BorderSizePixel    = 0
                HueThumb.Size               = UDim2.new(0, 6, 0, 6)
                HueThumb.ZIndex             = 10
                HueThumb.ClipsDescendants   = false

                HueThumbCorner.CornerRadius = UDim.new(1, 0)
                HueThumbCorner.Parent       = HueThumb
                
                local Stroke = Instance.new("UIStroke")
                Stroke.Color = Color3.fromRGB(0, 0, 0)
                Stroke.Thickness = 1
                Stroke.Parent = HueThumb
                
                local ColorThumb                = Instance.new("Frame")
                local ColorThumbCorner          = Instance.new("UICorner")

                ColorThumb.Name               = "ColorThumb"
                ColorThumb.Parent             = Overlay
                ColorThumb.AnchorPoint        = Vector2.new(0.5, 0.5)
                ColorThumb.BackgroundColor3   = Color3.fromRGB(255, 255, 255)
                ColorThumb.BorderColor3       = Color3.fromRGB(0, 0, 0)
                ColorThumb.BorderSizePixel    = 0
                ColorThumb.Size               = UDim2.fromOffset(6, 6)
                ColorThumb.ZIndex             = 10
                ColorThumb.ClipsDescendants   = false

                ColorThumbCorner.CornerRadius = UDim.new(1, 0)
                ColorThumbCorner.Parent       = ColorThumb
                
                local Stroke = Instance.new("UIStroke")
                Stroke.Color = Color3.fromRGB(0, 0, 0)
                Stroke.Thickness = 1
                Stroke.Parent = ColorThumb
                
                local function OnHTDrag(inputX)
                    local barPos = ColorSlider.AbsolutePosition.X
                    local barSize = ColorSlider.AbsoluteSize.X
                    local alpha = math.clamp((inputX - barPos) / barSize, 0, 1)
                    return alpha
                end

                local function OnCTDrag(inputX, inputY)
                    local barPos = Overlay.AbsolutePosition.X
                    local barSize = Overlay.AbsoluteSize.X
                    local x = math.clamp((inputX - barPos) / barSize, 0, 1)
                    local barPos = Overlay.AbsolutePosition.Y
                    local barSize = Overlay.AbsoluteSize.Y
                    local y = math.clamp((inputY - barPos) / barSize, 0, 1)
                    return x, y
                end


                local HueThumbPos

                local H, S, V = Color:ToHSV()
                ColorThumb.Position = UDim2.fromScale(1-V, 1-S)
                S = 1
                V = 1
                UIGradient_2.Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1.00, Color3.fromHSV(H, S, V))}
                UIGradient_2.Rotation = 270
                UIGradient_2.Parent = Base
                
                HueThumbPos = H
                HueThumb.Position = UDim2.fromScale(H, 0.5)
                
                local OldHex
                local OldRgb
                local OldHsv
                
                local function UpdateEverything(InputX, InputY, X, Y, CallbackYes)
                    if not (X and Y) then 
                        X, Y = OnCTDrag(InputX, InputY)
                    end
                    TweenService:Create(ColorThumb, TweenInfo.new(0.1), {Position = UDim2.fromScale(X, Y)}):Play()
                    local RealColor = Color3.fromHSV(HueThumbPos, 1-Y, 1-X)
                    ColorIndicatorBackground.BackgroundColor3 = RealColor
                    ColorIndicator.BackgroundColor3 = RealColor
                    local ColorStr = tostring(RealColor)
                    HsvValueText.Text = string.format("%s, %s, %s", 
                        math.floor(tonumber(ColorStr:split(", ")[1]) * 360),
                        math.floor(tonumber(ColorStr:split(", ")[2]) * 255),
                        math.floor(tonumber(ColorStr:split(", ")[3]) * 255)
                    )
                    local R, G, B = math.floor((RealColor.R*255)+0.5),math.floor((RealColor.G*255)+0.5),math.floor((RealColor.B*255)+0.5)
                    RgbValueText.Text = string.format("%s, %s, %s", R, G, B)
                    HexValueText.Text = string.format("#%02x%02x%02x", R, G, B)
                    OldHex = HexValueText.Text
                    OldRgb = RgbValueText.Text
                    OldHsv = HsvValueText.Text
                    Window.Flags[Flag] = {Color = RealColor}
                    
                    if not CallbackYes then
                        task.spawn(function()
                            Library:SafeCallback(Callback, Name, 'colorpicker', RealColor)
                        end)
                    end
                end
                
                local DraggingHueThumb = false
                local DraggingColorThumb = false
                local HueThumbDragInput
                local ColorThumbbDragInput
                ui_disconnectables[#ui_disconnectables+1] = ColorSlider.InputBegan:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                        DraggingHueThumb = true
                        HueThumbDragInput = Input
                        while DraggingHueThumb and wait() do
                            local P = OnHTDrag(HueThumbDragInput.Position.X)
                            HueThumbPos = P
                            TweenService:Create(HueThumb, TweenInfo.new(0.1), {Position = UDim2.fromScale(P, 0.5)}):Play()
                            local CLR = Color3.fromHSV(P, 1, 1)
                            UIGradient_2.Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1.00, CLR)}
                            UpdateEverything(nil, nil, ColorThumb.Position.X.Scale, ColorThumb.Position.Y.Scale)
                        end
                    end
                end)
                ui_disconnectables[#ui_disconnectables+1] = ColorSlider.InputChanged:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                        HueThumbDragInput = Input
                    end
                end)
                
                ui_disconnectables[#ui_disconnectables+1] = ColorSlider.InputEnded:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                        DraggingHueThumb = false
                    end
                end)
                
                UpdateEverything(nil, nil, ColorThumb.Position.X.Scale, ColorThumb.Position.Y.Scale, true)

                -- a saved color should apply on load, same as saved toggles and sliders
                if SaveTable[Flag] and SaveTable[Flag].Color and not Properties.DontSave then
                    local savedColor = Window.Flags[Flag].Color
                    task.spawn(function()
                        Library:SafeCallback(Callback, Name, 'colorpicker', savedColor)
                    end)
                end
                
                ui_disconnectables[#ui_disconnectables+1] = Overlay.InputBegan:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                        DraggingColorThumb = true
                        ColorThumbbDragInput = Input
                        while DraggingColorThumb and wait() do
                            UpdateEverything(ColorThumbbDragInput.Position.X, ColorThumbbDragInput.Position.Y)
                        end
                    end
                end)
                ui_disconnectables[#ui_disconnectables+1] = Overlay.InputChanged:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                        ColorThumbbDragInput = Input
                    end
                end)

                ui_disconnectables[#ui_disconnectables+1] = Overlay.InputEnded:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                        DraggingColorThumb = false
                    end
                end)

                Overlay.Name = "Overlay"
                Overlay.Parent = Colorpicker
                Overlay.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                Overlay.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Overlay.BorderSizePixel = 0
                Overlay.Position = UDim2.new(0, 10, 0, 33)
                Overlay.Size = UDim2.new(0, 173, 0, 80)

                UICorner_7.CornerRadius = UDim.new(0, 6)
                UICorner_7.Parent = Overlay

                UIGradient_3.Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 0, 0)), ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 0, 0))}
                UIGradient_3.Transparency = NumberSequence.new{NumberSequenceKeypoint.new(0.00, 1.00), NumberSequenceKeypoint.new(1.00, 0.00)}
                UIGradient_3.Parent = Overlay

                HexValue.Name = "HexValue"
                HexValue.Parent = Colorpicker
                HexValue.AnchorPoint = Vector2.new(1, 1)
                HexValue.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                HexValue.BackgroundTransparency = 0.500
                HexValue.BorderColor3 = Color3.fromRGB(0, 0, 0)
                HexValue.BorderSizePixel = 0
                HexValue.Position = UDim2.new(1, -10, 0, 130)

                HexValue.Size = UDim2.new(0, 100, 0, 26)

                UICorner_8.Parent = HexValue

                HexValueText.Name = "HexValueText"
                HexValueText.Parent = HexValue
                HexValueText.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                HexValueText.BackgroundTransparency = 1.000
                HexValueText.BorderColor3 = Color3.fromRGB(0, 0, 0)
                HexValueText.BorderSizePixel = 0
                HexValueText.Size = UDim2.new(1, 0, 1, 0)
                HexValueText.Font = Enum.Font.GothamMedium
                HexValueText.TextColor3 = Color3.fromRGB(255, 255, 255)
                HexValueText.TextSize = 14.000
                HexValueText.ClearTextOnFocus = false
                ui_disconnectables[#ui_disconnectables+1] = HexValueText.FocusLost:Connect(function()
                    local text = HexValueText.Text
                    if text:sub(1, 1) == "#" then
                        text = text:sub(2)
                    end
                    if not text:match("%x+%x+%x+") then
                        HexValueText.Text = OldHex
                        return
                    end
                    local seg1 = text:sub(1, 2)
                    local seg2 = text:sub(3, 4)
                    local seg3 = text:sub(5, 6)
                    local r, g, b = tonumber(seg1, 16), tonumber(seg2, 16), tonumber(seg3, 16)
                    local h, s, v = Color3.fromRGB(r, g, b):ToHSV()
                    HueThumbPos = h
                    TweenService:Create(HueThumb, TweenInfo.new(0.1), {Position = UDim2.fromScale(h, 0.5)}):Play()
                    UIGradient_2.Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1.00, Color3.fromHSV(h, 1, 1))}
                    UpdateEverything(nil, nil, 1-v, 1-s)
                end)

                FormatIndication.Name = "FormatIndication"
                FormatIndication.Parent = HexValue
                FormatIndication.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                FormatIndication.BackgroundTransparency = 1.000
                FormatIndication.BorderColor3 = Color3.fromRGB(0, 0, 0)
                FormatIndication.BorderSizePixel = 0
                FormatIndication.Position = UDim2.new(-1, -7, 0, 0)
                FormatIndication.Size = UDim2.new(1, 0, 1, 0)
                FormatIndication.Font = Enum.Font.GothamMedium
                FormatIndication.Text = "HEX"
                FormatIndication.TextColor3 = Color3.fromRGB(141, 141, 141)
                FormatIndication.TextSize = 14.000
                FormatIndication.TextWrapped = true
                FormatIndication.TextXAlignment = Enum.TextXAlignment.Right

                RgbValue.Name = "RgbValue"
                RgbValue.Parent = Colorpicker
                RgbValue.AnchorPoint = Vector2.new(1, 1)
                RgbValue.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                RgbValue.BackgroundTransparency = 0.500
                RgbValue.BorderColor3 = Color3.fromRGB(0, 0, 0)
                RgbValue.BorderSizePixel = 0
                RgbValue.Position = UDim2.new(1, -10, 0, 100)
                RgbValue.Size = UDim2.new(0, 100, 0, 26)

                UICorner_9.Parent = RgbValue

                RgbValueText.Name = "RgbValueText"
                RgbValueText.Parent = RgbValue
                RgbValueText.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                RgbValueText.BackgroundTransparency = 1.000
                RgbValueText.BorderColor3 = Color3.fromRGB(0, 0, 0)
                RgbValueText.BorderSizePixel = 0
                RgbValueText.Size = UDim2.new(1, 0, 1, 0)
                RgbValueText.Font = Enum.Font.GothamMedium
                RgbValueText.TextColor3 = Color3.fromRGB(255, 255, 255)
                RgbValueText.TextSize = 14.000
                RgbValueText.ClearTextOnFocus = false
                ui_disconnectables[#ui_disconnectables+1] = RgbValueText.FocusLost:Connect(function()
                    local text = RgbValueText.Text
                    text = text:gsub(" ", "")
                    if not text:match("%d+,%d+,%d+") then
                        RgbValueText.Text = OldRgb
                        return
                    end
                    local seg1 = text:split(",")[1]
                    local seg2 = text:split(",")[2]
                    local seg3 = text:split(",")[3]
                    local r, g, b = tonumber(seg1), tonumber(seg2), tonumber(seg3)
                    if not (r and g and b) then
                        RgbValueText.Text = OldRgb
                        return
                    end
                    if (r < 0 or r > 255) or (g < 0 or g > 255) or (b < 0 or b > 255) then
                        RgbValueText.Text = OldRgb
                        return
                    end
                    local h, s, v = Color3.fromRGB(r, g, b):ToHSV()
                    HueThumbPos = h
                    TweenService:Create(HueThumb, TweenInfo.new(0.1), {Position = UDim2.fromScale(h, 0.5)}):Play()
                    UIGradient_2.Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1.00, Color3.fromHSV(h, 1, 1))}
                    UpdateEverything(nil, nil, 1-v, 1-s)
                end)

                FormatIndication_2.Name = "FormatIndication"
                FormatIndication_2.Parent = RgbValue
                FormatIndication_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                FormatIndication_2.BackgroundTransparency = 1.000
                FormatIndication_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
                FormatIndication_2.BorderSizePixel = 0
                FormatIndication_2.Position = UDim2.new(-1, -7, 0, 0)
                FormatIndication_2.Size = UDim2.new(1, 0, 1, 0)
                FormatIndication_2.Font = Enum.Font.GothamMedium
                FormatIndication_2.Text = "RGB"
                FormatIndication_2.TextColor3 = Color3.fromRGB(141, 141, 141)
                FormatIndication_2.TextSize = 14.000
                FormatIndication_2.TextWrapped = true
                FormatIndication_2.TextXAlignment = Enum.TextXAlignment.Right

                HsvValue.Name = "HsvValue"
                HsvValue.Parent = Colorpicker
                HsvValue.AnchorPoint = Vector2.new(1, 1)
                HsvValue.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                HsvValue.BackgroundTransparency = 0.500
                HsvValue.BorderColor3 = Color3.fromRGB(0, 0, 0)
                HsvValue.BorderSizePixel = 0
                HsvValue.Position = UDim2.new(1, -10, 0, 70)
                HsvValue.Size = UDim2.new(0, 100, 0, 26)

                UICorner_10.Parent = HsvValue

                HsvValueText.Name = "HsvValueText"
                HsvValueText.Parent = HsvValue
                HsvValueText.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                HsvValueText.BackgroundTransparency = 1.000
                HsvValueText.BorderColor3 = Color3.fromRGB(0, 0, 0)
                HsvValueText.BorderSizePixel = 0
                HsvValueText.Size = UDim2.new(1, 0, 1, 0)
                HsvValueText.Font = Enum.Font.GothamMedium
                HsvValueText.TextColor3 = Color3.fromRGB(255, 255, 255)
                HsvValueText.TextSize = 14.000
                ui_disconnectables[#ui_disconnectables+1] = HsvValueText.FocusLost:Connect(function()
                    local text = HsvValueText.Text
                    text = text:gsub(" ", "")
                    if not text:match("%d+,%d+,%d+") then
                        HsvValueText.Text = OldRgb
                        return
                    end
                    local seg1 = text:split(",")[1]
                    local seg2 = text:split(",")[2]
                    local seg3 = text:split(",")[3]
                    local h, s, v = tonumber(seg1), tonumber(seg2), tonumber(seg3)
                    if not (h and s and v) then
                        HsvValueText.Text = OldRgb
                        return
                    end
                    if (h < 0 or h > 360) or (s < 0 or s > 255) or (v < 0 or v > 255) then
                        HsvValueText.Text = OldRgb
                        return
                    end
                    h, s, v = h / 360, s / 255, v / 255
                    h, s, v = Color3.fromHSV(h, s, v):ToHSV()
                    HueThumbPos = h
                    TweenService:Create(HueThumb, TweenInfo.new(0.1), {Position = UDim2.fromScale(h, 0.5)}):Play()
                    UIGradient_2.Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1.00, Color3.fromHSV(h, 1, 1))}
                    UpdateEverything(nil, nil, 1-v, 1-s)
                end)


                FormatIndication_3.Name = "FormatIndication"
                FormatIndication_3.Parent = HsvValue
                FormatIndication_3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                FormatIndication_3.BackgroundTransparency = 1.000
                FormatIndication_3.BorderColor3 = Color3.fromRGB(0, 0, 0)
                FormatIndication_3.BorderSizePixel = 0
                FormatIndication_3.Position = UDim2.new(-1, -7, 0, 0)
                FormatIndication_3.Size = UDim2.new(1, 0, 1, 0)
                FormatIndication_3.Font = Enum.Font.GothamMedium
                FormatIndication_3.Text = "HSV"
                FormatIndication_3.TextColor3 = Color3.fromRGB(141, 141, 141)
                FormatIndication_3.TextSize = 14.000
                FormatIndication_3.TextWrapped = true
                FormatIndication_3.TextXAlignment = Enum.TextXAlignment.Right
                
                local Click = Instance.new("TextButton")
                Click.Parent = Colorpicker
                Click.Text = ""
                Click.ZIndex = 2
                Click.BackgroundTransparency = 1
                Click.BorderSizePixel = 0
                Click.Size = UDim2.new(1, 0, 0, 32)
                
                local IsOpen = false
                local Token = 0
                local SizeTween

                local function SizeFor(h)
                    return UDim2.new(1, -((IsMobile or _G.SINGLE_COLUMNS) and 29 or 10), 0, h)
                end

                local function SetVisible(v)
                    HexValue.Visible = v
                    RgbValue.Visible = v
                    HsvValue.Visible = v
                    ColorSlider.Visible = v
                    Overlay.Visible = v
                    Base.Visible = v
                end

                -- group = items, stagger delay, slide offset (px) when hidden
                local Groups = {
                    {Items = {Base, Overlay}, Delay = 0,    Offset = Vector2.new(0, 14)},
                    {Items = {ColorSlider},   Delay = 0.06, Offset = Vector2.new(0, 14)},
                    {Items = {HsvValue},      Delay = 0.10, Offset = Vector2.new(24, 0)},
                    {Items = {RgbValue},      Delay = 0.15, Offset = Vector2.new(24, 0)},
                    {Items = {HexValue},      Delay = 0.20, Offset = Vector2.new(24, 0)},
                }

                local function Capture(inst)
                    local list = {}
                    local function add(o)
                        if o:IsA("GuiObject") then
                            table.insert(list, {o, "BackgroundTransparency", o.BackgroundTransparency})
                            if o:IsA("TextLabel") or o:IsA("TextBox") then
                                table.insert(list, {o, "TextTransparency", o.TextTransparency})
                            end
                        elseif o:IsA("UIStroke") then
                            table.insert(list, {o, "Transparency", o.Transparency})
                        end
                    end
                    add(inst)
                    for _, d in ipairs(inst:GetDescendants()) do add(d) end
                    return list
                end

                for _, g in ipairs(Groups) do
                    g.Data = {}
                    for _, item in ipairs(g.Items) do
                        local p = item.Position
                        g.Data[item] = {
                            Rest = p,
                            Hidden = UDim2.new(p.X.Scale, p.X.Offset + g.Offset.X, p.Y.Scale, p.Y.Offset + g.Offset.Y),
                            Fade = Capture(item),
                        }
                    end
                end

                local function SetGroupsInstant(open)
                    for _, g in ipairs(Groups) do
                        for item, d in pairs(g.Data) do
                            item.Position = open and d.Rest or d.Hidden
                            for _, f in ipairs(d.Fade) do
                                f[1][f[2]] = open and f[3] or 1
                            end
                        end
                    end
                end

                local function Animate(open)
                    Token += 1
                    local my = Token
                    if SizeTween then SizeTween:Cancel() end

                    if open then SetVisible(true) end

                    SizeTween = TweenService:Create(
                        Colorpicker,
                        TweenInfo.new(open and 0.45 or 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                        {Size = SizeFor(open and 140 or 32)}
                    )
                    SizeTween:Play()

                    local dur = open and 0.4 or 0.18
                    local info = TweenInfo.new(dur, open and Enum.EasingStyle.Quint or Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

                    for _, g in ipairs(Groups) do
                        task.delay(open and g.Delay or 0, function()
                            if my ~= Token then return end
                            for item, d in pairs(g.Data) do
                                TweenService:Create(item, info, {Position = open and d.Rest or d.Hidden}):Play()
                                for _, f in ipairs(d.Fade) do
                                    TweenService:Create(f[1], info, {[f[2]] = open and f[3] or 1}):Play()
                                end
                            end
                        end)
                    end

                    if not open then
                        task.delay(0.3, function()
                            if my == Token and not IsOpen then SetVisible(false) end
                        end)
                    end
                end

                ui_disconnectables[#ui_disconnectables+1] = Click.MouseButton1Click:Connect(function()
                    IsOpen = not IsOpen
                    PlaySound("click")
                    Animate(IsOpen)
                end)

                -- initial closed state
                Colorpicker.Size = SizeFor(32)
                SetGroupsInstant(false)
                SetVisible(false)

                return {
                    Set = function(self, color)
                        local h, s, v = color:ToHSV()
                        HueThumbPos = h
                        HueThumb.Position = UDim2.fromScale(h, 0.5)
                        UIGradient_2.Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1.00, Color3.fromHSV(h, 1, 1))}
                        UpdateEverything(nil, nil, 1-v, 1-s, true)
                    end
                }
            end

            function Tab:CreateDivider()
                local space = Instance.new("Frame")
                space.Parent = ScrollingFrame
                insertintosection(space,true)
                space.BackgroundTransparency = 1
                space.Size = UDim2.new(1, 0, 0, 18)
                space.ClipsDescendants = true
                local bar = Instance.new("Frame")
                bar.Parent = space
                bar.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
                bar.Size = UDim2.new(1, -4, 0, 1)
                bar.Position = UDim2.new(0.5, -2, 0.5, 0)
                bar.AnchorPoint = Vector2.new(0.5, 0.5)
                bar.BorderSizePixel = 0
                bar.BackgroundTransparency = 0.5
            end
            
            return Tab
        end
        
        function Window:CreateThemeTab()
            local ThemeTab = Window:CreateTab('#!THEME', 'paintbrush')

            local THEME_DIR = 'Catsaken/themes'
            local AUTOLOAD_FILE = THEME_DIR .. '/_autoload.txt'
            pcall(function()
                if not isfolder('Catsaken') then makefolder('Catsaken') end
                if not isfolder(THEME_DIR) then makefolder(THEME_DIR) end
            end)

            local PRESET_ORDER = {'Default Catsaken', 'Purplesaken', 'Greensaken', 'Bluesaken'}
            local PRESETS = {
                Purplesaken = {
                    title = '',
                    background = 'https://i.pinimg.com/236x/3f/f6/d6/3ff6d6f8e37e18859575e453bd434eb9.jpg',
                    accent = 'ae59ff',
                    shades = {
                        alt = 'c900ff',
                        hover = 'b81eff',
                        mid = '9e27f5',
                        dark = 'c900ff',
                        dark2 = '7c0fa0',
                        deep = '84009b',
                        light = 'c76eff',
                    },
                },
                Greensaken = {
                    title = '',
                    background = 'https://img.pixers.pics/pho_wat(s3:700/FO/47/10/76/97/700_FO47107697_297131ab14cff90a0d8e3fe6e39e5b9b.jpg,700,700,cms:2018/10/5bd1b6b8d04b8_220x50-watermark.png,over,480,650,jpg)/wall-murals-green-eco-leaves-seamless-background-pattern.jpg.jpg',
                    accent = '59ff5b',
                    shades = {
                        alt = '00ff0c',
                        hover = '1eff57',
                        mid = '27f53f',
                        dark = '20ff00',
                        dark2 = '0fa034',
                        deep = '00ff4a',
                        light = '6eff70',
                    },
                },
                ['Default Catsaken'] = {
                    title = '',
                    background = 'https://github.com/aibabylaugh/catsaken/raw/main/patterns.jpg',
                    accent = 'ffbe50',
                },
                Bluesaken = {
                    title = '',
                    background = 'https://w.wallhaven.cc/full/eo/wallhaven-eod8ew.png',
                    accent = '0088ff',
                    shades = {
                        alt = '00a1ff',
                        hover = '00a0ff',
                        mid = '008ef5',
                        dark = '00548c',
                        dark2 = '005ca0',
                        deep = '00416e',
                        light = '2b9eff',
                    },
                },
            }

            local pickers = {}
            local titleInput, backgroundInput

            local function toHex(color)
                return string.format('%02x%02x%02x', math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5))
            end

            local function fromHex(hex)
                hex = tostring(hex):gsub('#', '')
                local r, g, b = tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
                if r and g and b then
                    return Color3.fromRGB(r, g, b)
                end
            end

            local function sanitize(text)
                text = tostring(text or ''):gsub('[^%w _%-]', '')
                return text:match('^%s*(.-)%s*$')
            end

            local function themePath(name)
                return THEME_DIR .. '/' .. name .. '.json'
            end

            local function currentTheme()
                local theme = {
                    title = type(_G.LUNAR_TITLE) == 'string' and _G.LUNAR_TITLE or '',
                    background = type(_G.LUNAR_BACKGROUND) == 'string' and _G.LUNAR_BACKGROUND or '',
                    accent = toHex(Accent()),
                    shades = {},
                }
                for _, shade in ipairs(Library.AccentShadeNames) do
                    theme.shades[shade] = toHex(Accent(shade))
                end
                return theme
            end

            local function savedThemeNames()
                local names = {}
                local ok, files = pcall(listfiles, THEME_DIR)
                if ok then
                    for _, file in ipairs(files) do
                        local name = file:match('([^/\\]+)%.json$')
                        if name then
                            table.insert(names, name)
                        end
                    end
                end
                table.sort(names, function(a, b) return a:lower() < b:lower() end)
                return names
            end

            local function allThemeNames()
                local names = {unpack(PRESET_ORDER)}
                for _, name in ipairs(savedThemeNames()) do
                    if not PRESETS[name] then
                        table.insert(names, name)
                    end
                end
                return names
            end

            local function getTheme(name)
                if PRESETS[name] then return PRESETS[name] end
                local path = themePath(name)
                if isfile(path) then
                    local ok, theme = pcall(function()
                        return HttpService:JSONDecode(readfile(path))
                    end)
                    if ok and type(theme) == 'table' then
                        return theme
                    end
                end
            end

            local function getAutoload()
                if isfile(AUTOLOAD_FILE) then
                    local name = readfile(AUTOLOAD_FILE):match('^%s*(.-)%s*$')
                    return name ~= '' and name or nil
                end
            end

            local function applyTheme(theme)
                local base = theme.accent and fromHex(theme.accent)
                if base then
                    accent = base
                end
                for _, shade in ipairs(Library.AccentShadeNames) do
                    local hex = theme.shades and theme.shades[shade]
                    accentOverrides[shade] = hex and fromHex(hex) or nil
                end
                refreshAccent()

                if pickers.accent then pickers.accent:Set(Accent()) end
                for _, shade in ipairs(Library.AccentShadeNames) do
                    if pickers[shade] then pickers[shade]:Set(Accent(shade)) end
                end

                if theme.title ~= nil then
                    _G.LUNAR_TITLE = theme.title ~= '' and theme.title or defaulttitle
                    _G.UpdGuiTitle()
                    if titleInput then titleInput:Set(theme.title) end
                end
                if theme.background ~= nil then
                    _G.LUNAR_BACKGROUND = theme.background ~= '' and theme.background or nil
                    _G.UpdGuiBackground()
                    if backgroundInput then backgroundInput:Set(theme.background) end
                end
            end

            ThemeTab:CreateSection('Colors', 'Left')
            pickers.accent = ThemeTab:CreateColorPicker({
                Name = 'Accent',
                Color = Accent(),
                Flag = '__ThemeAccent',
                DontSave = true,
                Callback = function(clr)
                    accent = clr
                    refreshAccent()
                    for _, shade in ipairs(Library.AccentShadeNames) do
                        if not accentOverrides[shade] and pickers[shade] then
                            pickers[shade]:Set(Accent(shade))
                        end
                    end
                end
            })
            local shadeNames = {
                alt = 'Title gradient end',
                hover = 'Icon hover',
                mid = 'Slider, dropdown, scrollbar',
                dark = 'Toggle on, search box',
                dark2 = 'Keybind waiting',
                deep = 'Tab hover',
                light = 'Input text',
            }
            for _, shade in ipairs(Library.AccentShadeNames) do
                pickers[shade] = ThemeTab:CreateColorPicker({
                    Name = shadeNames[shade],
                    Color = Accent(shade),
                    Flag = '__ThemeShade_' .. shade,
                    DontSave = true,
                    Callback = function(clr)
                        accentOverrides[shade] = clr
                        refreshAccent()
                    end
                })
            end

            ThemeTab:CreateSection('Themes', 'Right')
            local selectedTheme = PRESET_ORDER[1]
            local saveName = ''
            local statusLabel

            local function setStatus(message)
                statusLabel:Set('Auto-load: ' .. (getAutoload() or 'none') .. (message and ('\n' .. message) or ''))
            end

            statusLabel = ThemeTab:CreateLabel('')
            setStatus()

            local themeDropdown = ThemeTab:CreateDropdown({
                Name = 'Theme',
                Flag = '__ThemeSelect',
                Options = allThemeNames(),
                CurrentOption = {selectedTheme},
                MultipleOptions = false,
                Callback = function(chosen)
                    selectedTheme = chosen[1]
                end
            })
            ThemeTab:CreateButton({
                Name = 'Load theme',
                Callback = function()
                    local theme = selectedTheme and getTheme(selectedTheme)
                    if not theme then return setStatus('Pick a theme first') end
                    applyTheme(theme)
                    setStatus('Loaded ' .. selectedTheme)
                end
            })
            ThemeTab:CreateButton({
                Name = 'Set as auto-load',
                Callback = function()
                    if not (selectedTheme and getTheme(selectedTheme)) then return setStatus('Pick a theme first') end
                    writefile(AUTOLOAD_FILE, selectedTheme)
                    setStatus('Auto-load set to ' .. selectedTheme)
                end
            })
            ThemeTab:CreateButton({
                Name = 'Clear auto-load',
                Callback = function()
                    pcall(delfile, AUTOLOAD_FILE)
                    setStatus('Auto-load cleared')
                end
            })
            ThemeTab:CreateButton({
                Name = 'Delete theme',
                Callback = function()
                    if not selectedTheme then return setStatus('Pick a theme first') end
                    if PRESETS[selectedTheme] then return setStatus("Presets can't be deleted") end
                    local removed = selectedTheme
                    pcall(delfile, themePath(removed))
                    if getAutoload() == removed then
                        pcall(delfile, AUTOLOAD_FILE)
                    end
                    selectedTheme = nil
                    themeDropdown:Refresh(allThemeNames())
                    setStatus('Deleted ' .. removed)
                end
            })
            ThemeTab:CreateInput({
                Name = 'Save current as',
                Flag = '__ThemeSaveName',
                PlaceholderText = 'Theme name',
                RemoveTextAfterFocusLost = false,
                DontSave = true,
                Callback = function(text)
                    saveName = sanitize(text)
                end
            })
            ThemeTab:CreateButton({
                Name = 'Save theme',
                Callback = function()
                    if saveName == '' then return setStatus('Type a theme name first') end
                    if PRESETS[saveName] then return setStatus(saveName .. ' is a preset name') end
                    writefile(themePath(saveName), HttpService:JSONEncode(currentTheme()))
                    themeDropdown:Refresh(allThemeNames())
                    setStatus('Saved ' .. saveName)
                end
            })

            ThemeTab:CreateSection('Preview', 'Right')
            ThemeTab:CreateLabel('Everything here uses your colors live.')
            ThemeTab:CreateToggle({
                Name = 'Example toggle',
                Flag = '__ThemePreviewToggle',
                CurrentValue = true,
                NoSave = true,
                ToolTip = 'Example tooltip',
                Callback = NULL
            })
            ThemeTab:CreateToggle({
                Name = 'Example text toggle',
                Flag = '__ThemePreviewTextToggle',
                CurrentValue = true,
                TextMode = true,
                NoSave = true,
                Callback = NULL,
                ToolTip = 'Used to easily differentiate setting/configurations and actual features'
            })
            ThemeTab:CreateSlider({
                Name = 'Example slider',
                Flag = '__ThemePreviewSlider',
                Range = {0, 100},
                Increment = 1,
                Suffix = '%',
                CurrentValue = 50,
                Callback = NULL
            })
            ThemeTab:CreateDropdown({
                Name = 'Example dropdown',
                Flag = '__ThemePreviewDropdown',
                Options = {'Option 1', 'Option 2', 'Option 3'},
                CurrentOption = {'Option 1'},
                MultipleOptions = false,
                Callback = NULL
            })
            ThemeTab:CreateKeybind({
                Name = 'Example keybind',
                Callback = NULL
            })
            ThemeTab:CreateInput({
                Name = 'Example textbox',
                Flag = '__ThemePreviewInput',
                PlaceholderText = 'Type here',
                DontSave = true,
                Callback = NULL
            })
            ThemeTab:CreateColorPicker({
                Name = 'Example color picker',
                Color = Color3.fromRGB(255, 255, 255),
                Flag = '__ThemePreviewColor',
                DontSave = true,
                Callback = NULL
            })
            ThemeTab:CreateButton({
                Name = 'Example button',
                Callback = NULL
            })

            ThemeTab:CreateSection('Window', 'Left')
            backgroundInput = ThemeTab:CreateInput({
                Name = "Background (URL)",
                CurrentValue = isfile('Catsaken/backgroundimg') and readfile('Catsaken/backgroundimg'),
                PlaceholderText = "URL",
                RemoveTextAfterFocusLost = false,
                Flag = "backgroundimg",
                DontSave = true,
                Callback = function(s,is)
                    if is then return end
                    writefile('Catsaken/backgroundimg', s)
                    if s == "" or not s:match("http?.://") then
                        s = "https://github.com/aibabylaugh/catsaken/raw/main/patterns.jpg"
                    end
                    _G.LUNAR_BACKGROUND = s
                    _G.UpdGuiBackground()
                end
            })
            titleInput = ThemeTab:CreateInput({
                Name = "Window title (html supported)",
                CurrentValue = isfile('Catsaken/windowtitle') and readfile('Catsaken/windowtitle'),
                PlaceholderText = "Text",
                RemoveTextAfterFocusLost = false,
                Flag = "windowtitle",
                DontSave = true,
                Callback = function(s,is)
                    if is then return end
                    writefile('Catsaken/windowtitle', s)
                    _G.LUNAR_TITLE = s ~= "" and s or defaulttitle
                    _G.UpdGuiTitle()
                end
            })
            if (isfile('Catsaken/backgroundimg')) then
                local s = readfile('Catsaken/backgroundimg')
                if s == "" or not s:match("http?.://") then
                    s = "https://github.com/aibabylaugh/catsaken/raw/main/patterns.jpg"
                end
                _G.LUNAR_BACKGROUND = s
                _G.UpdGuiBackground()
            end
            if (isfile('Catsaken/windowtitle')) then
                local s = readfile('Catsaken/windowtitle')
                _G.LUNAR_TITLE = s ~= "" and s or defaulttitle
                _G.UpdGuiTitle()
            end

            local autoload = getAutoload()
            local autoTheme = autoload and getTheme(autoload)
            if autoTheme then
                task.spawn(applyTheme, autoTheme)
            end

            return ThemeTab
        end

        Window.Keybinds = {}
        ui_disconnectables[#ui_disconnectables+1] = UserInputService.InputBegan:Connect(function(Input, Gpe)
            if (Unloaded) then return end
            if Gpe then return end
            for i, v in pairs(Window.Keybinds) do
                if v.Pressable and v.KeyCode and Input.KeyCode == Enum.KeyCode[v.KeyCode] then
                    v.Callback()
                end
            end
        end)
        
        function Window:SelectTab(Num)
            for i,v in pairs(TabStore) do
                if v ~= TabStore[Num] then
                    v.IsSelected = false
                    v.Deselect()
                end
            end
            TabStore[Num].IsSelected = true
            TabStore[Num].Select()
        end
        
        Window.Flags = setmetatable({}, {
            __index = function(t, k)
                if not rawget(t, k) then
                    --warn("flag", k, "not yet created, but you accessed it")
                    return {
                        CurrentValue = false,
                        Color = Color3.fromRGB(0, 0, 0),
                        CurrentOption = {}
                    }
                end
                return rawget(t, k)
            end
        })
        Library.__Window__ = MainFrame

        return Window
    end

    function Library:Destroy()
        pcall(function()
            Library.__Window__.Parent:Destroy()
        end)
    end

    function Library:SafeCallback(Callback, Name, Type, ...)
        assert(typeof(Callback) == 'function', 'SafeCallback: Callback is not a function')
        assert(typeof(Name) == 'string', 'SafeCallback: Name is not a string')
        assert(typeof(Type) == 'string', 'SafeCallback: Type is not a string')
        xpcall(Callback, function(e)
            warn(string.format('[UI] error in %s "%s"! threw: %s', tostring(Type), tostring(Name), tostring(e)))
        end, ...)
    end

    return Library
end)()
local RayfieldReq = ShouldUseOldUI and safehttpget('https://raw.githubusercontent.com/aibabylaugh/catsaken/refs/heads/main/rayfield.lua')
local Rayfield
if ShouldUseOldUI then
    if RayfieldReq then
        Rayfield = loadstring(RayfieldReq)()
    else 
        Unloaded = true; 
        return errorcore("External module(4) failed to load")
    end
else
    Rayfield = mainuimodule
end
local NotifQueue = {}
local NotifHolder
local NotifList
local Layout
do
    NotifHolder = Instance.new("ScreenGui")
    NotifHolder.Name = "NotifHolder"
    NotifHolder.Parent = not RunService:IsStudio() and gethui() or LocalPlayer.PlayerGui
    NotifHolder.ResetOnSpawn = false
    NotifHolder.IgnoreGuiInset = true

    local List = Instance.new("Frame")
    List.Name = "List"
    List.Parent = NotifHolder
    List.AnchorPoint = Vector2.new(1, 1)
    List.Position = UDim2.new(1, -20, 1, -20)
    List.Size = UDim2.new(0, 300, 1, -40)
    List.BackgroundTransparency = 1

    Layout = Instance.new("UIListLayout")
    Layout.Parent = List
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    Layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    Layout.Padding = UDim.new(0, 8)

    NotifList = List

    function Rayfield:ChangeNotificationLayout(new)
        Layout.VerticalAlignment = Enum.VerticalAlignment[new]
    end
end

function Rayfield:DeleteNotifications()
    for i, v in pairs(NotifList:GetChildren()) do
        if v.Name == 'Notif' then
            v:Destroy()
        end
    end
    NotifQueue = {}
end

function Rayfield:Notify(stuff)
    local Title = stuff.Title or ""
    local Content = stuff.Content or ""
    local Duration = stuff.Duration or 5
    local Icon = stuff.Image
    local NoQueue = stuff.NoQueue

    if NotifQueue[Content] then return end
    if not NoQueue then NotifQueue[Content] = true end
    task.delay(Duration, function()
        NotifQueue[Content] = nil
    end)

    local List = NotifList

    local Notif = Instance.new("Frame")
    Notif.Name = "Notif"
    Notif.Parent = List
    Notif.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    Notif.BorderSizePixel = 0
    Notif.Size = UDim2.new(1, 0, 0, 0)
    Notif.AutomaticSize = Enum.AutomaticSize.Y
    Notif.ClipsDescendants = true
    Notif.LayoutOrder = Layout.VerticalAlignment == Enum.VerticalAlignment.Bottom and -os.clock() or os.clock()
    Notif.BackgroundTransparency = 0.5

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = Notif

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(55, 55, 55)
    Stroke.Thickness = 1
    Stroke.Parent = Notif

    local Pad = Instance.new("UIPadding")
    Pad.PaddingTop = UDim.new(0, 12)
    Pad.PaddingBottom = UDim.new(0, 12)
    Pad.PaddingLeft = UDim.new(0, 12)
    Pad.PaddingRight = UDim.new(0, 12)
    Pad.Parent = Notif

    local IconLabel
    local TextLeftOffset = 0
    if Icon then
        local Asset = getIcon(Icon)
        IconLabel = Instance.new("ImageLabel")
        IconLabel.Name = "Icon"
        IconLabel.Parent = Notif
        IconLabel.BackgroundTransparency = 1
        IconLabel.Position = UDim2.new(0, 0, 0, 1)
        IconLabel.Size = UDim2.new(0, 18, 0, 18)
        IconLabel.Image = Asset.id
        IconLabel.ImageRectOffset = Asset.imageRectOffset
        IconLabel.ImageRectSize = Asset.imageRectSize
        IconLabel.ImageColor3 = Color3.fromRGB(230, 230, 230)
        TextLeftOffset = 26
    end

    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Name = "Close"
    CloseBtn.Parent = Notif
    CloseBtn.AnchorPoint = Vector2.new(1, 0)
    CloseBtn.Position = UDim2.new(1, 0, 0, 0)
    CloseBtn.Size = UDim2.new(0, 18, 0, 18)
    CloseBtn.BackgroundTransparency = 1
    CloseBtn.Text = ""
    CloseBtn.ZIndex = 3

    local CloseAsset = getIcon("x")
    local CloseIcon = Instance.new("ImageLabel")
    CloseIcon.Parent = CloseBtn
    CloseIcon.BackgroundTransparency = 1
    CloseIcon.Size = UDim2.new(1, 0, 1, 0)
    CloseIcon.Image = CloseAsset.id
    CloseIcon.ImageRectOffset = CloseAsset.imageRectOffset
    CloseIcon.ImageRectSize = CloseAsset.imageRectSize
    CloseIcon.ImageColor3 = Color3.fromRGB(150, 150, 150)

    CloseBtn.MouseEnter:Connect(function()
        setthreadidentity(8)
        TweenService:Create(CloseIcon, TweenInfo.new(0.15), {ImageColor3 = Color3.fromRGB(255, 255, 255)}):Play()
    end)
    CloseBtn.MouseLeave:Connect(function()
        setthreadidentity(8)
        TweenService:Create(CloseIcon, TweenInfo.new(0.15), {ImageColor3 = Color3.fromRGB(150, 150, 150)}):Play()
    end)

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Name = "Title"
    TitleLabel.Parent = Notif
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Position = UDim2.new(0, TextLeftOffset, 0, 0)
    TitleLabel.Size = UDim2.new(1, -TextLeftOffset - 22, 0, 18)
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.Text = Title
    TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    TitleLabel.TextSize = 14
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.TextYAlignment = Enum.TextYAlignment.Top

    local ContentLabel = Instance.new("TextLabel")
    ContentLabel.Name = "Content"
    ContentLabel.Parent = Notif
    ContentLabel.BackgroundTransparency = 1
    ContentLabel.Position = UDim2.new(0, TextLeftOffset, 0, 22)
    ContentLabel.Size = UDim2.new(1, -TextLeftOffset, 0, 0)
    ContentLabel.AutomaticSize = Enum.AutomaticSize.Y
    ContentLabel.Font = Enum.Font.Gotham
    ContentLabel.Text = Content
    ContentLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    ContentLabel.TextSize = 13
    ContentLabel.TextWrapped = true
    ContentLabel.TextXAlignment = Enum.TextXAlignment.Left
    ContentLabel.TextYAlignment = Enum.TextYAlignment.Top
    ContentLabel.RichText = true

    local Bar = Instance.new("Frame")
    Bar.Name = "Bar"
    Bar.Parent = Notif
    Bar.AnchorPoint = Vector2.new(0, 1)
    Bar.Position = UDim2.new(0, 8, 1, 12)
    Bar.Size = UDim2.new(1, -16, 0, 2)
    Bar.BackgroundColor3 = Color3.fromRGB(245, 159, 39)
    Bar.BorderSizePixel = 0

    Notif.Size = UDim2.new(1, 0, 0, 0)
    Notif.BackgroundTransparency = 1
    Notif.Position = UDim2.new(0, 40, 0, 0)
    for _, obj in ipairs(Notif:GetDescendants()) do
        if obj:IsA("TextLabel") then obj.TextTransparency = 1 end
        if obj:IsA("ImageLabel") then obj.ImageTransparency = 1 end
    end
    Stroke.Transparency = 1
    Bar.BackgroundTransparency = 1

    wait()
    local EnterInfo = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    TweenService:Create(Notif, EnterInfo, {BackgroundTransparency = 0.15, Position = UDim2.new(0, 0, 0, 0)}):Play()
    TweenService:Create(Stroke, TweenInfo.new(0.35), {Transparency = 0}):Play()
    for _, obj in ipairs(Notif:GetDescendants()) do
        if obj:IsA("TextLabel") then
            TweenService:Create(obj, TweenInfo.new(0.35), {TextTransparency = obj == ContentLabel and 0.3 or 0}):Play()
        elseif obj:IsA("ImageLabel") then
            TweenService:Create(obj, TweenInfo.new(0.35), {
                ImageTransparency = 0
            }):Play()
        end
    end
    TweenService:Create(Bar, TweenInfo.new(0.35), {BackgroundTransparency = 0.3}):Play()
    TweenService:Create(
        Bar,
        TweenInfo.new(Duration, Enum.EasingStyle.Linear),
        {Size = UDim2.new(0, 0, 0, 2)}
    ):Play()

    local closed = false
    local function CloseNotif()
        if closed then return end
        closed = true
        NotifQueue[Content] = nil

        local ExitInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        TweenService:Create(Notif, ExitInfo, {BackgroundTransparency = 1, Position = UDim2.new(0, 40, 0, 0)}):Play()
        TweenService:Create(Stroke, ExitInfo, {Transparency = 1}):Play()
        for _, obj in ipairs(Notif:GetDescendants()) do
            if obj:IsA("TextLabel") then
                TweenService:Create(obj, ExitInfo, {TextTransparency = 1}):Play()
            elseif obj:IsA("ImageLabel") then
                TweenService:Create(obj, ExitInfo, {ImageTransparency = 1}):Play()
            end
        end
        TweenService:Create(Bar, ExitInfo, {BackgroundTransparency = 1}):Play()

        wait(0.2)
        local shrink = TweenService:Create(Notif, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(1, 0, 0, 0)})
        shrink:Play()
        shrink.Completed:Wait()
        Notif:Destroy()
    end

    CloseBtn.MouseButton1Click:Connect(CloseNotif)

    if not stuff.Sticky then
        task.delay(Duration+1, function()
            Notif:Destroy()
        end)
        task.delay(Duration, CloseNotif)
    end

    return {
        Close = CloseNotif,
    }
end
Env.Rayfield = Rayfield

local PrettyPrint = nil--loadstring(safehttpget('https://raw.githubusercontent.com/78n/DataToCode/refs/heads/main/main.lua'))().print

local READYTOSHOWUI = ShouldUseOldUI
local LOADSTEP2 = ShouldUseOldUI
local LOADSTEP3 = ShouldUseOldUI
local CHANGELOADSTATE
local translations 
xpcall(function()
    function downloadIcons(f)
        local downloaded = 0
        local todownload = {
            'shield.png',
            'app-window.png'
        }
        for i, v in pairs(todownload) do
            if not isfile('Catsaken/' .. v) then
                local suc, data = pcall(function()
                    return safehttpget('https://github.com/aibabylaugh/catsaken/raw/main/' .. v, true)
                end)
                if not suc then
                    warn("cannot download img", v, tostring(data))
                else
                    if CHANGELOADSTATE then
                        CHANGELOADSTATE('Downloading Icons (' .. downloaded .. '/' .. #todownload .. ')')
                    end
                    print('writing image:', v, data)
                    writefile('Catsaken/' .. v, data)
                    if f then
                        table.insert(f, getcustomasset('Catsaken/' .. v))
                    end
                end
            end
            downloaded = downloaded + 1
        end
    end
    if not ShouldUseOldUI then
        task.spawn(function()
            local LoadingScreen = (function()
                local BG = Color3.fromRGB(33, 33, 33)
                local STROKE = Color3.fromRGB(60, 60, 60)
                local TRACK = Color3.fromRGB(55, 55, 55)
                local ACCENT = Color3.fromRGB(255, 182, 46)
                local SUBTEXT = Color3.fromRGB(170, 170, 170)
                local TEXT = Color3.fromRGB(235, 235, 235)
                local TITLE = "Catsaken"
                local SPOKES = 13

                local Loader = {}
                Loader.__index = Loader

                local function make(class, props, parent)
                    local inst = Instance.new(class)
                    for k, v in pairs(props) do
                        inst[k] = v
                    end
                    inst.Parent = parent
                    return inst
                end

                local function transition(self, show)
                    local dir = show and Enum.EasingDirection.Out or Enum.EasingDirection.In
                    local info = TweenInfo.new(0.3, Enum.EasingStyle.Quad, dir)
                    local t = show and 0 or 1
                    TweenService:Create(self._content, info, { GroupTransparency = t }):Play()
                    TweenService:Create(self._card, info, { BackgroundTransparency = t }):Play()
                    TweenService:Create(self._stroke, info, { Transparency = t }):Play()
                    local s = TweenService:Create(self._scale, info, { Scale = show and 1 or 0.9 })
                    s:Play()
                    return s
                end

                function Loader.new(parent)
                    local self = setmetatable({}, Loader)

                    local card = make("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.5, 0.5),
                        Size = UDim2.fromOffset(340, 116),
                        BackgroundColor3 = BG,
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                    })
                    make("UIDragDetector", {}, card)
                    make("UICorner", { CornerRadius = UDim.new(0, 14) }, card)
                    local stroke = make("UIStroke", { Color = STROKE, Thickness = 1, Transparency = 1 }, card)
                    local scale = make("UIScale", { Scale = 0.9 }, card)

                    local content = make("CanvasGroup", {
                        Size = UDim2.fromScale(1, 1),
                        BackgroundTransparency = 1,
                        GroupTransparency = 1,
                    }, card)

                    local spinner = make("Frame", {
                        AnchorPoint = Vector2.new(1, 0),
                        Position = UDim2.new(1, -24, 0, 16),
                        Size = UDim2.fromOffset(34, 34),
                        BackgroundTransparency = 1,
                    }, content)
                    local spokes = {}
                    for i = 1, SPOKES do
                        local a = (i - 1) / SPOKES * math.pi * 2 - math.pi / 2
                        local spoke = make("Frame", {
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Position = UDim2.fromScale(0.5 + math.cos(a) * 0.385, 0.5 + math.sin(a) * 0.385),
                            Size = UDim2.fromOffset(5, 5),
                            BackgroundColor3 = ACCENT,
                            BorderSizePixel = 0,
                        }, spinner)
                        make("UICorner", { CornerRadius = UDim.new(1, 0) }, spoke)
                        spokes[i] = spoke
                    end

                    make("TextLabel", {
                        Position = UDim2.fromOffset(24, 16),
                        Size = UDim2.new(1, -90, 0, 34),
                        BackgroundTransparency = 1,
                        Font = Enum.Font.GothamBold,
                        Text = TITLE,
                        TextColor3 = TEXT,
                        TextSize = 22,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                    }, content)

                    local status = make("TextLabel", {
                        Position = UDim2.fromOffset(24, 56),
                        Size = UDim2.new(1, -110, 0, 22),
                        BackgroundTransparency = 1,
                        Font = Enum.Font.GothamMedium,
                        Text = "Loading...",
                        TextColor3 = SUBTEXT,
                        TextSize = 15,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                    }, content)

                    local percent = make("TextLabel", {
                        AnchorPoint = Vector2.new(1, 0),
                        Position = UDim2.new(1, -24, 0, 56),
                        Size = UDim2.fromOffset(56, 22),
                        BackgroundTransparency = 1,
                        Font = Enum.Font.GothamBold,
                        Text = "0%",
                        TextColor3 = TEXT,
                        TextSize = 15,
                        TextXAlignment = Enum.TextXAlignment.Right,
                    }, content)

                    local track = make("Frame", {
                        Position = UDim2.fromOffset(24, 88),
                        Size = UDim2.new(1, -48, 0, 8),
                        BackgroundColor3 = TRACK,
                        BorderSizePixel = 0,
                    }, content)
                    make("UICorner", { CornerRadius = UDim.new(1, 0) }, track)

                    local fill = make("Frame", {
                        Size = UDim2.fromScale(0, 1),
                        BackgroundColor3 = ACCENT,
                        BorderSizePixel = 0,
                    }, track)
                    make("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)

                    local root = make("ScreenGui", {
                        Name = "LoadingScreen",
                        IgnoreGuiInset = true,
                        ResetOnSpawn = false,
                        DisplayOrder = 999,
                        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
                    })
                    card.Parent = root
                    root.Parent = parent or (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")

                    self._root = root
                    self._card = card
                    self._stroke = stroke
                    self._scale = scale
                    self._content = content
                    self._status = status
                    self._target = 0
                    self._shown = 0
                    self._done = false

                    self._conn = RunService.Heartbeat:Connect(function(dt)
                        local head = (os.clock() * 10) % SPOKES -- spin speed
                        for i, spoke in ipairs(spokes) do
                            spoke.BackgroundTransparency = (((head - i) % SPOKES) / SPOKES) * 0.85
                        end

                        self._shown = self._shown + (self._target - self._shown) * math.min(1, dt * 8)
                        fill.Size = UDim2.fromScale(self._shown / 100, 1)
                        percent.Text = math.floor(self._shown + 0.5) .. "%"
                    end)

                    transition(self, true)
                    return self
                end


                function Loader:setProgress(percent, statusText)
                    if self._done then
                        return
                    end
                    self._target = math.clamp(percent, 0, 100)
                    if statusText then
                        self._status.Text = statusText
                    end
                end

                function Loader:setStatus(text)
                    if self._done then
                        return
                    end
                    self._status.Text = text
                end

                function Loader:finished()
                    if self._done then
                        return
                    end
                    self._done = true
                    self._target = 100

                    while self._shown < 99.5 and self._root.Parent do
                        wait()
                    end
                    self._shown = 100
                    wait(0.25)
                    if not self._root.Parent then
                        return
                    end

                    transition(self, false)
                    wait(0.3)
                    self:destroy()
                end

                function Loader:destroy()
                    self._done = true
                    self._conn:Disconnect()
                    self._root:Destroy()
                end

                return Loader
            end)()

            local loader
            loader = LoadingScreen.new()

            function QUITLOADING()
                loader:destroy()
                Env.catsakenexecuted = false
            end

            function CHANGELOADSTATE(n)
                loader:setStatus(n)
            end
            print('[status] Preparing Translations')
            loader:setStatus("Preparing Translations")
            translations = safehttpget("https://raw.githubusercontent.com/aibabylaugh/catsaken/refs/heads/main/translations.lua", true)
            if translations then translations = loadstring(translations)() else Unloaded = true; return errorcore("External module(5) failed to load") end
            local loaded = 0
            print('[status] Downloading Icons')
            loader:setStatus("Downloading Icons")
            local f = {}
            downloadIcons(f)
            LOADSTEP3 = true
            print('[status] Initiating')
            local startsinceinit = tick()
            repeat
                if Env.LOADING_ERROR then return end
                CHANGELOADSTATE(string.format('Initiating (%.1fs)', tick() - startsinceinit))
                wait()
            until LOADSTEP2
            local k = _G.globaluilibrary:GetDescendants()
            for i = 1, #k do
                if k[i]:IsA("ImageLabel") or k[i]:IsA("ImageButton") then
                    f[#f+1] = k[i].Image
                end
            end
            print('[status] Preparing UI')
            CHANGELOADSTATE("Preparing UI (0/" .. #f .. ")")
            local loadedimgs = {}
            task.spawn(function()
                for i = 1, #f do
                    if loadedimgs[f[i]] then
                        loaded = loaded + 1
                        continue
                    end
                    local done = false
                    task.spawn(function()
                        pcall(ContentProvider.PreloadAsync, ContentProvider, {f[i]})
                        done = true
                    end)
                    local t = tick()
                    repeat wait() until done or tick() - t > 2
                    loaded = loaded + 1
                    loadedimgs[f[i]] = true
                end
            end)
            while wait() do
                CHANGELOADSTATE("Preparing UI (" .. loaded .. "/" .. #f .. ")")
                loader:setProgress(#f == 0 and 100 or loaded / #f * 100)
                if loaded == #f then
                    break
                end
            end
            pcall(function()
                gethui().CatLoadGui:Destroy()
            end)
            loader:finished()
            READYTOSHOWUI = true
        end)
    else
        print('skipping loader, using old gui')
        pcall(function()
            gethui().CatLoadGui:Destroy()
        end)
        downloadIcons()
    end
    if ShouldUseOldUI then
        translations = safehttpget("https://raw.githubusercontent.com/aibabylaugh/catsaken/refs/heads/main/translations.lua", true)
        if translations then translations = loadstring(translations)() else Unloaded = true; return errorcore("External module(6) failed to load") end
    end
    warn("translations init")
    repeat wait() until LOADSTEP3
    warn("icons init")
end, function(err)
    warn('load error:\n', tostring(err))
    errorcore("loader errored - this should NOT happen")
end)

xpcall(function()
    local Catsaken = Rayfield:CreateWindow({
        Name = defaulttitle,
        Version = 'v69',
        TabWidth = _G.TAB_WIDTH,
        Icon = getcustomasset('Catsaken/catsaken_menuimg.png'),
        LoadingTitle = 'Catsaken Remastered',
        LoadingSubtitle = 'v69',
        ShowText = 'catsaken',
        Theme = 'AmberGlow',
        ToggleUIKeybind = 'F4',
        DisableRayfieldPrompts = true,
        DisableBuildWarnings = true,
        Translations = translations,
        ConfigurationSaving = {
            Enabled = true,
            FolderName = 'CatsakenRemastered',
            FileName = 'Forsaken'
        },
        Discord = {
            Enabled = false,
            Invite = '',
            RememberJoins = true
        },
        SizeSettings = {750, 480}
    })
    _G.CATSAKENX = Catsaken
    if ShouldUseOldUI then
        Catsaken.Flags = setmetatable(Rayfield.Flags, {
            __index = function(t, k)
                if not rawget(t, k) then
                    --warn("flag", k, "not yet created, but you accessed it")
                    return {
                        CurrentValue = false,
                        Color = Color3.fromRGB(0, 0, 0),
                        CurrentOption = {}
                    }
                end
                return rawget(t, k)
            end
        })
    end
    if (IsVelocity) then
        Rayfield:Notify({Title = 'Dear velocity user', Content = 'Your executor is very unstable. Script may crash randomly or if certain features are enabled', Duration = 30, Image = 'bug'})
        --[[fireproximityprompt = newcclosure(function()
            warn('fireproximityprompt called but executor does not support it')
        end)]]
    end

    local MobileToggle
    setthreadidentity(2)
    MobileToggle = TopbarPlus.new():setImage(getcustomasset('Catsaken/app-window.png')):setLabel('Catsaken'):setCaption('Toggle Menu'):autoDeselect(false):select()
    Env.MobileToggle = MobileToggle
    if ShouldUseOldUI then
        MobileToggle:setEnabled(false)
    end
    setthreadidentity(8)

    function FindAnimationAsset(ConfigModule, Name)
        local Module = require(ConfigModule)
        if (not Module.Animations) then return end
        local Tbl = Module.Animations
        local Path = Name:split('/')
        if #Path > 1 then
            print(Path[1], Path[2])
            Tbl = Tbl[Path[1]]
            Name = Path[2]
            if not Tbl then return end
        end
        if (not Tbl[Name]) then return end
        return Tbl[Name]
    end

    function FindSoundAsset(ConfigModule, Name)
        local Module = require(ConfigModule)
        if (not Module.Sounds) then return end
        local Tbl = Module.Sounds
        local Path = Name:split('/')
        if #Path > 1 then
            Tbl = Tbl[Path[1]]
            Name = Path[2]
            if not Tbl then return end
        end
        if (not Tbl[Name]) then return end
        return Tbl[Name]
    end

    function get_translated_tab(n)
        local tr = translations.Tabs[n] or {['en-us'] = n}
        return tr[LocalPlayer.LocaleId] or tr['en-us']
    end
    function CreateTab(name,icon)
        name = get_translated_tab(name)
        setthreadidentity(8)
        return Catsaken:CreateTab(name,icon)
    end

    do
        local AboutTab = CreateTab('About', 'info')
        AboutTab:CreateSection('Changelog')
        AboutTab:CreateParagraph({Title = 'Changelog', Content = [[Fixed error when loading
Fixed toggle sprint for the 10th time
unfortunately some features patched due to getting leaked :(
break match, bring items, delete items, bypass item limit, and maybe more i didnt find (report on github if you see)]]})
        AboutTab:CreateSection('Script Help')
        AboutTab:CreateLabel("The keybind to the GUI is F4" .. (ShouldUseOldUI and "." or ", or press the button in the top bar. Hold/Hover over features to show help"))
        AboutTab:CreateLabel("As a reminder, there aren't any execution logs or linkable information.")
        local workingexecs, exec_name = {'Potassium', 'Delta', 'Arceus X'}, identifyexecutor()
        AboutTab:CreateParagraph({Title = 'Executor', Content = string.format('You are using %s (%s)', exec_name, table.find(workingexecs, exec_name) and 'Supported' or 'Untested')})
        AboutTab:CreateSection('Notice (10th dec 2026)')
        AboutTab:CreateLabel("There is NO discord server and there never will be one.")
        AboutTab:CreateLabel("Catsaken is NOT discontinued (and wont ever be)")
        AboutTab:CreateLabel("If you need to report a bug or suggest something, use the github page")
        AboutTab:CreateButton({
            Name = 'https://github.com/aibabylaugh/catsaken (Copy)',
            Callback = function()
                setclipboard("https://github.com/aibabylaugh/catsaken")
            end
        })
    end

    local NULL = function() end
    local MinigamesTab = CreateTab('Minigames', 'joystick')
    local VisualsTab = CreateTab('ESP', 'scan-eye')
    local StaminaTab = CreateTab('Stamina', 'footprints')
    local SilentTab = CreateTab('Aimbot', 'crosshair')
    local HitboxTab = CreateTab('Hitboxes', 'sword')
    local CharacterTab = CreateTab('Character', 'star')
    local AutoblockTab = CreateTab('Autoblock', 'shield')
    local PlayerTab = CreateTab('Self', 'user')
    local AnimationTab = CreateTab('Animations', 'square-play')
    local EditorTab = CreateTab('Editor', 'wand-sparkles')
    local AutoplayTab = CreateTab('Autoplay', 'bot')
    local MapTab = CreateTab('Game', 'gamepad-2')
    local AntisTab = CreateTab('Antis', 'ban')
    local MiscTab = CreateTab('Miscallenous', 'dices')
    local AudioTab = CreateTab('Audio', 'music')
    local ConfigsTab = CreateTab('Configs', 'cog')
    local SettingsTab = ShouldUseOldUI and MiscTab or Catsaken:CreateTab('#!SETTINGS', 'cog')
    if not ShouldUseOldUI then
        Catsaken:CreateThemeTab()
    end
    local RenderStepped = {
        indexes = {},
        funcs = {},
        intervals = {},
        adding = 0,
        removing = 0
    }
    function RenderStepped.add(name, func, interval)
        assert(name, 'RenderStepped.add: missing name')
        assert(func, 'RenderStepped.add: missing func')
        print('[RenderStepped] adding', name)
        local adding = RenderStepped.adding
        if adding > 0 then
            repeat
                warn('RenderStepped.add is already processing something')
                wait()
            until adding == 0 or Unloaded
            if Unloaded then
                RenderStepped.funcs = {}
            end
        end
        RenderStepped.adding += 1
        local nidx = #RenderStepped.funcs+1
        RenderStepped.indexes[name]=nidx
        if interval then
            local i = 0
            RenderStepped.funcs[nidx] = function(dt, Char)
                if tick() - i >= interval then
                    i = tick()
                    func(dt, Char)
                end
            end
        else
            RenderStepped.funcs[nidx] = func
        end
        RenderStepped.adding -= 1
    end
    function RenderStepped.disconnect(name)
        assert(name, 'RenderStepped.disconnect: missing name')
        local removing = RenderStepped.removing
        if removing > 0 then
            repeat
                warn('RenderStepped.disconnect is already processing something')
                wait()
            until removing == 0 or Unloaded
            if Unloaded then
                RenderStepped.funcs = {}
            end
        end
        RenderStepped.removing += 1
        local nidx = RenderStepped.indexes[name]
        if not nidx then
            RenderStepped.removing -= 1
            return
        end
        print('[RenderStepped] removing', name)
        RenderStepped.indexes[name]=nil
        table.remove(RenderStepped.funcs, nidx)
        RenderStepped.removing -= 1
    end
    -- hitbox expander should theoretically fill all these up 
    local __AttackIdToNameLookup = {}
    local __AttackIdToWindupLookup = {}
    local __AttackIdToLingerLookup = {}

    local __IdSearchCache = {
        Animations = {},
        Sounds = {}
    }

    function NewSearch(KillerName, Attacks, Kind, role)
        local cache = __IdSearchCache[Kind]
        local results = {}
        for _, AttackData in Attacks do
            local AttackName = AttackData[1]
            local Windup = AttackData[2] or 0
            local Linger = AttackData[3] or 0.36
            local SearchFunc = FindAnimationAsset
            if Kind ~= 'Animations' then
                SearchFunc = FindSoundAsset
            end
            local SkinsPath = KillerSkinsPath
            if role ~= 'Killer' then
                SkinsPath = SurvivorSkinsPath
            end
            for _, Folder in SkinsPath[KillerName]:GetChildren() do
                if (not Folder:FindFirstChild("Config")) then continue end
                local cachedSkin = cache[Folder.Name]
                if not cachedSkin then
                    cachedSkin = {}
                    cache[Folder.Name] = cachedSkin
                end
                local Asset = cachedSkin[AttackName] or SearchFunc(Folder.Config, AttackName)
                if (Asset) then
                    results[#results+1] = Asset
                    if cachedSkin[AttackName] then
                        continue
                    end
                    __AttackIdToNameLookup[Asset] = AttackName
                    __AttackIdToWindupLookup[Asset] = Windup
                    __AttackIdToLingerLookup[Asset] = Linger
                    cachedSkin[AttackName] = Asset
                end
            end

            local cachedKiller = cache[KillerName]
            if not cachedKiller then
                cachedKiller = {}
                cache[KillerName] = cachedKiller
            end
            local MainPath = MainKillersPath
            if role ~= 'Killer' then
                MainPath = MainSurvivorsPath
            end
            local Asset = cachedKiller[AttackName] or SearchFunc(MainPath[KillerName].Config, AttackName)
            if (Asset) then
                results[#results+1] = Asset
                if not cachedKiller[AttackName] then
                    __AttackIdToNameLookup[Asset] = AttackName
                    __AttackIdToWindupLookup[Asset] = AttackData[2] or 0
                    __AttackIdToLingerLookup[Asset] = AttackData[3] or 0.36
                    cachedKiller[AttackName] = Asset
                end
            else
                warn(AttackName .. ' doesnt exist in ' .. KillerName)
            end
        end
        return results
    end
    function MassIdSearch(lookup, kind, role)
        local results = {}
        for i, v in pairs(lookup) do
            local r = NewSearch(i, v, kind, role)
            for _, j in pairs(r) do
                results[#results+1] = j
            end
        end
        print('Mass Id Search results :', #results, 'unique', kind:lower())
        return results
    end
    local GeneralAttacks = TableUtils.Extend(
        MassIdSearch({
            Slasher = {
                {'Slash', 0.2, 0.25},
                {'Behead', 0.45, 0.15},
                {'EnragedSlash', 0.2},
                {'EnragedBehead', 0.45},
                {'GashingWoundStart', 0.36},
            },
            c00lkidd = {
                {'Attack', 0.1, 0.3}
            },
            JohnDoe = {
                {'Slash', 0.4, 0.25}
            },
            Sixer = {
                {'Slash/Slash', 0.3, 0.25}
            },
            Noli = {
                {'Stab', 0.35, 0.25}
            },
            ['1x1x1x1'] = {
                {'Slash', 0.4, 0.25}
            },
            Nosferatu = {
                {'Slash', 0.3, 0.3}
            },
            Azure = {
                {'Slash', 0.22, 0.25},
                {'GolemSlash', 0.35, 0.25}
            }
        }, 'Animations', 'Killer'),
        MassIdSearch({
            Shedletsky = {
                {'Slash', 0.5},
            },
        }, 'Animations', 'Survivor')
    )
    local SixerAnims = {}
    for i, v in ipairs(SixerConfig.Sounds.Swing) do
        SixerAnims[i] = v
        __AttackIdToNameLookup[v] = 'Swing'
        __AttackIdToWindupLookup[v] = 0.3
        __AttackIdToLingerLookup[v] = 0.25
    end
    for i, v in ipairs(KillerSkinsPath.Sixer:GetChildren()) do
        local SixerConfig = v:FindFirstChild('Config') and require(v.Config)
        if SixerConfig and SixerConfig.Sounds and SixerConfig.Sounds.Swing then
            for ii, vv in ipairs(SixerConfig.Sounds.Swing) do
                if not table.find(SixerAnims, vv) then
                    SixerAnims[ii] = vv
                    __AttackIdToNameLookup[v] = 'Swing'
                    __AttackIdToWindupLookup[v] = 0.3
                    __AttackIdToLingerLookup[v] = 0.25
                end
            end
        end
    end
    print('inserted', #SixerAnims, 'sixer animations')
    local __unpackBufferForTable
    do
        local t = tick()
        print('Attempting to locate __unpackBufferForTable')
        __unpackBufferForTable = filtergc('function', {
            IgnoreExecutor = true,
            Name = '__unpackBufferForTable'
        }, true)
        print(("__unpackBufferForTable found in %.2fs"):format(tick() - t))
    end
    local Forsaken = {
        __unpackBufferForTable = __unpackBufferForTable,
        ---- Forsaken Vars ----
        GameState = 0,
        RoundStart = 0,
        HitboxesDuration = 0.36,
        FixSprinting = function()
            hookfunction(SprintModule.IsSprintKeyHeld, function(...)
                return SprintModule.IsSprinting
            end)
        end,
        HasHitReg = function()
            return LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('FOVMultipliers') and LocalPlayer.Character.FOVMultipliers:FindFirstChild('HitRegistered')
        end,
        AI = {
            FurthestSpawn = nil,
            ClosestGenerator = nil,
            ClosestGear = nil,
            GeneratorModel = nil,
            GearModel = nil,
            KillerDist = 9e9,
        },
        Has007n7Clone = nil,
        JaneDoeDoc = nil,
        JaneDoeRing = nil,
        RoundGenerators = {},
        Killers = {},
        Survivors = {},
        Items = {},
        RoundTools = {},
        Gingerbread = {},
        TaphDebris = {},
        BuildermanDebris = {},
        DoeDebris = {},
        DoeTrailDebris = {},
        VeeDebris = {},
        GearsDebris = {},
        AzureDebris = {},
        Spikes = {},
        ChaseThemesCategorized = {},
        ChaseThemesRaw = {},
        CurrentChaseTheme = nil,
        CurrentLms = nil,
        CurrentLobbyMusic = nil,
        DusekkarActive = false,
        NoliActive = false,
        CoolkidActive = false,
        CurrentPuzzle = nil,
        NetworkConnections = _G.Catsaken_NetworkConnections or GET_UPVAL(NetworkModule.SetConnection, 1), -- _G thing for delta shitsploit :(
        AttackHitboxes = setmetatable({
            Noli = {
                size = Vector3.new(4.5, 6, 7.5),
                offset = Vector3.new(0, 0, 2.25)
            },
            Slasher = {
                size = Vector3.new(4.5, 6, 7.5),
                offset = Vector3.new(0, 0, 1.75)
            },
            c00lkidd = {
                size = Vector3.new(4.5, 6, 5),
                offset = Vector3.new(0, 0, 2)
            },
            JohnDoe = {
                size = Vector3.new(4.5, 6, 7.5),
                offset = Vector3.new(-0.5, 0.5, 2.25)
            },
            ['1x1x1x1'] = {
                size = Vector3.new(4.5, 6, 7.5),
                offset = Vector3.new(0, 0, 1.75)
            },
            Sixer = {
                size = Vector3.new(5, 7, 9.25),
                offset = Vector3.new(0, 1, 3.75)
            },
            Nosferatu = {
                size = Vector3.new(4.5, 6, 7.5),
                offset = Vector3.new(0, 0, 2.25)
            },
            Azure = {
                size = Vector3.new(4.5, 6, 8.5),
                offset = Vector3.new(0, 0, 2.25)
            },
            Shedletsky = {
                size = Vector3.new(4, 6, 5),
                offset = Vector3.new(0, 0, 2.75)
            },
            CalculateVelocity = function(self, PointA, PointB)
                local NetworkPing = Players.LocalPlayer:GetNetworkPing()
                local PingPrediction = math.clamp(NetworkPing, 0, 0.12) / 1.4 + 0.06
                local Prediction = (PingPrediction + math.clamp(0.15, 0, 0.15)) / 4
                return (PointB - PointA) / (Prediction * 2)
            end,
            Predict = function(self, R, Q)
                local Velocity, CF = R.AssemblyLinearVelocity, Q.CFrame
                local Ping
                local NetworkPing = LocalPlayer:GetNetworkPing()
                Ping = math.clamp(NetworkPing, 0, 0.12) / 1.4 + 0.06

                local Predicted = CF + Velocity * (Ping + 0.15) / 4
                return CFrame.new(Predicted.Position.X, Predicted.Position.Y, Predicted.Position.Z, select(4, Q.CFrame:GetComponents()))
            end,
        }, {
            __index = function()
                -- this is for when forsaken will add a new killer and that it wont completely go insane
                return {
                    size = Vector3.new(4.5, 6, 7.5),
                    offset = Vector3.new(0, 0, 2.75),
                    fake = true
                }
            end
        }),
        Sprint = function(self,bool)
            if typeof(self) ~= 'table' then
                return warn('expected \':\' not \'.\' calling Forsaken:Sprint()')
            end
            if typeof(bool) ~= 'boolean' then
                return warn('that is not a fucking bool')
            end
            if SprintModule.IsSprinting == bool then return end
            SprintModule.IsSprinting = bool
            SprintModule.__sprintedEvent:Fire(bool)
        end,
        GetPlayerRolePath = function(self, Char)
            local role = Char and Char.Parent and Char.Parent ~= Spectators and Char.Parent.Name
            return role and (role == 'Killers' and MainKillersPath or MainSurvivorsPath)
        end,
        GetPlayerRolePathSkin = function(self, Char, SkinName)
            if not SkinName or SkinName == '' then
                return
            end
            local role = Char and Char.Parent and Char.Parent ~= Spectators and Char.Parent.Name
            local skinpath = role and (role == 'Killers' and KillerSkinsPath or SurvivorSkinsPath)[Char.Name]
            return skinpath
        end,
        GetConfig = function(self, Char)
            local Char = Char or LocalPlayer.Character
            local p = self:GetPlayerRolePath(Char)
            return p and p:FindFirstChild(Char.Name) and require(p[Char.Name].Config)
        end,
        GetSkinConfig = function(self, Char)
            local Char = Char or LocalPlayer.Character
            local p = self:GetPlayerRolePathSkin(Char, Char:GetAttribute('SkinName'))
            if not p then return end
            return p:FindFirstChild(Char.Name) and require(p[Char.Name].Config)
        end,
        ---- Metas -----
        -- This is basically just a store for a load of tables with nowhere else to be put
        Metas = {
            AnimationMetas = {
                GeneralAttacks = GeneralAttacks,
                TwoTimeStuff = MassIdSearch({
                    TwoTime = {
                        {'LungeStart'}, {'Stab'}
                    }
                }, 'Animations', 'Survivor'),
                AutoblockAnimations = MassIdSearch({
                    Slasher = {{'Slash', 'EnragedSlash'}},
                    JohnDoe = {{'Slash'}},
                    Noli = {{'Stab'}},
                    ['1x1x1x1'] = {{'Slash'}},
                    Sixer = {{'Slash/Slash'}},
                    Nosferatu = {{'Slash'}},
                    Azure = {{'Slash'}, {'GolemSlash'}},
                    c00lkidd = {{'Attack'}},
                }, 'Animations', 'Killer'),
                RevealTrajectory = MassIdSearch({
                    JohnDoe = {{'CorruptEnergy'}},
                    ['1x1x1x1'] = {{'Entanglement'}, {'MassInfection'}},
                    Nosferatu = {{'Uppercut'}},
                }, 'Animations', 'Killer'),
                SentinelAnimations = MassIdSearch({
                    Guest1337 = {{'Punch'}, {'ParryPunch'}},
                    Shedletsky = {{'Slash'}},
                    TwoTime = {{'LungeStart'}, {'Stab'}},
                    JaneDoe = {{'Axe'}}
                }, 'Animations', 'Survivor')
            },
            SoundMetas = {
                AutoblockSounds = MassIdSearch({
                    Slasher = {{'Swing', 0.2}},
                    c00lkidd = {{'Swing', 0.1}},
                    Nosferatu = {{'SlashGround', 0.3}},
                    Noli = {{'Swing', 0.35}},
                    JohnDoe = {{'Swing', 0.4}},
                    Azure = {{'Slash', 0.22}},
                    ['1x1x1x1'] = {{'Swing', 0.4, 0.25}}
                }, 'Sounds', 'Killer'),
                AutoCloneSounds = MassIdSearch({
                    Slasher = {
                        {'Swing', 0.2},
                        {'Behead', 0.45},
                        {'GashingWoundSwing', 0.36}
                    },
                    c00lkidd = {
                        {'Swing', 0.1},
                        {'WalkspeedOverrideLunge', 0.5}
                    },
                    Nosferatu = {{'SlashGround', 0.3}},
                    Noli = {{'Swing', 0.35}},
                    JohnDoe = {{'Swing', 0.4}},
                    Azure = {{'Slash', 0.22}},
                    ['1x1x1x1'] = {{'Swing', 0.4, 0.25}}
                }, 'Sounds', 'Killer'),
            },
            GhostAnimations = {
                -- survivorssss! >w<
                Shedletsky = {
                    { AnimationKeys = {'Slash'}, Flag = 'ShedletskySlash', Method = 'Stop' },
                    { AnimationKeys = {'FriedChicken'}, Flag = 'ShedletskyFried Chicken', Method = 'Stop' },
                },
                Chance = {
                    { AnimationKeys = {'AimGun', 'GunFire', 'GunFail', 'GunExplode'}, Flag = 'ChanceOne Shot', Method = 'Stop' },
                    { AnimationKeys = {'FlipCoinHeads', 'FlipCoinTails'}, Flag = 'ChanceCoin Flip', Method = 'Stop' },
                    { AnimationKeys = {'HatFix'}, Flag = 'ChanceHat Fix', Method = 'Stop' },
                },
                TwoTime = {
                    { AnimationKeys = {'CrouchStart', 'CrouchIdle', 'CrouchWalk', 'CrouchRun'}, Flag = 'TwoTimeCrouch', Method = 'Stop' },
                    { AnimationKeys = {'Stab', 'LungeStart', 'LungeLoop', 'LungeEnd'}, Flag = 'TwoTimeDagger', Method = 'Stop' },
                    { AnimationKeys = {'PrayStart', 'PrayLoop', 'PrayEnd'}, Flag = 'TwoTimePray', Method = 'Stop' },
                    { AnimationKeys = {'Ritual'}, Flag = 'TwoTimeRitual', Method = 'Stop' },
                },
                Noob = {
                    { AnimationKeys = {'Drinking1'}, Flag = 'NoobBloxy Cola', Method = 'Stop' },
                    { AnimationKeys = {'Drinking2'}, Flag = 'NoobSlateskin Potion', Method = 'Stop' },
                    { AnimationKeys = {'Eating'}, Flag = 'NoobGhostburger', Method = 'Stop' },
                },
                -- KWILLERSSS OwO!!!
                ['1x1x1x1'] = {
                    { AnimationKeys = {'Entanglement'}, Flag = '1x1x1x1Entanglement', Method = 'Stop' },
                    { AnimationKeys = {'MassInfection'}, Flag = '1x1x1x1Mass Infection', Method = 'Stop' },
                    { AnimationKeys = {'RejuvenateTheRotten'}, Flag = '1x1x1x1Rejuvenate The Rotten', Method = 'Stop' },
                    { AnimationKeys = {'UnstableEye'}, Flag = '1x1x1x1Unstable Eye', Method = 'Stop' },
                },
                Sixer = {
                    { AnimationKeys = {'DemonicPursuitStart', 'DemonicPursuitLoop', 'DemonicPursuitLunge'}, Flag = 'SixerDemonic Pursuit', Method = 'Stop' },
                    { AnimationKeys = {'EcholocationActivate'}, Flag = 'SixerBlood Rush', Method = 'Stop' },
                    { AnimationKeys = {'BloodHuntActivate'}, Flag = 'SixerBlood Hunt', Method = 'Stop' },
                    { AnimationKeys = {'Cry'}, Flag = 'SixerInfernal Cry', Method = 'Stop' },
                },
                Slasher = {
                    { AnimationKeys = {'Behead', 'EnragedBehead'}, Flag = 'SlasherBehead', Method = 'Stop' },
                    { AnimationKeys = {'GashingWoundStart'}, Flag = 'SlasherGashing Wound', Method = 'Stop' },
                    { AnimationKeys = {'EnragedStart'}, Flag = 'SlasherRaging Pace', Method = 'Stop' },
                },
                c00lkidd = {
                    { AnimationKeys = {'WalkspeedOverrideStart', 'WalkspeedOverrideLoop', 'WalkspeedOverrideHit', 'WalkspeedOverrideMiss'}, Flag = 'c00lkiddWalkspeed Override', Method = 'Stop' },
                    { AnimationKeys = {'CorruptNature'}, Flag = 'c00lkiddCorrupt Nature', Method = 'Stop' },
                    { AnimationKeys = {'SummonPizzaDelivery'}, Flag = 'c00lkiddPizza Delivery', Method = 'Stop' },
                },
                Noli = {
                    { AnimationKeys = {'NovaThrow', 'NovaDet'}, Flag = 'NoliNova', Method = 'Stop' },
                    { AnimationKeys = {
                        'VoidRush/StartCharge',
                        'VoidRush/LoopCharge',
                        'VoidRush/CancelCharge',
                        'VoidRush/StartDashInit',
                        'VoidRush/LoopDashInit',
                        'VoidRush/EndDash',
                        'VoidRush/EndDashCrashed',
                        'VoidRush/EndDashNonChar',
                        'VoidRush/WeakHit'
                    }, Flag = 'NoliVoid Rush', Method = 'Stop' },
                    { AnimationKeys = {'ObservantStart', 'ObservantLoop', 'ObservantTeleport'}, Flag = 'NoliObservant', Method = 'Stop' },
                },
                JohnDoe = {
                    { AnimationKeys = {'CorruptEnergy'}, Flag = 'JohnDoeCorrupt Energy', Method = 'Stop' },
                    { AnimationKeys = {'DigitalFootprint'}, Flag = 'JohnDoeDigital Footprint', Method = 'Stop' },
                },
                Azure = {
                    { AnimationKeys = {
                        'GrabWindup',
                        'GrabWindupIdle',
                        'GrabShoot',
                        'GrabPullingLoop',
                        'GrabVictimHooked',
                        'GrabShootFailed',
                        'GrabShootSuccess',
                        'GrabIdle',
                        'GrabWalk',
                        'GrabRun',
                        'GrabThrow',
                        'GrabVictimSuccess',
                        'GrabVictimIdle',
                        'GrabVictimWalk',
                        'GrabVictimRun',
                        'GrabVictimThrow',
                    }, Flag = 'AzureEnstrangle', Method = 'Stop' },
                    { AnimationKeys = {'Sow'}, Flag = 'AzureSeeker Bulb', Method = 'Stop' },
                    { AnimationKeys = {'Stigmatize'}, Flag = 'AzureStigmatize', Method = 'Stop' },
                    { AnimationKeys = {'GolemShockwave'}, Flag = 'AzureBlooming', Method = 'Stop' },
                    { AnimationKeys = {'GolemFissure'}, Flag = 'AzureUnearthing', Method = 'Stop' },
                }
            },
            GhostAnimationsOrder = {
                'Shedletsky',
                'Chance',
                'TwoTime',
                'Noob',
                '1x1x1x1',
                'Sixer',
                'Slasher',
                'c00lkidd',
                'Noli',
                'JohnDoe',
                'Azure'
            },
            HitboxSizesMeta = {
                SlasherGashingWoundSwing = {
                    size = Vector3.new(8, 4, 8),
                    offset = Vector3.new(0, 0, 2.25)
                },
                SlasherBehead = {
                    size = Vector3.new(8, 2, 7),
                    offset = Vector3.new(0, 0, 2)
                }
            }
        },
        ---- Temp Store ----
        EspAppliedToGenerators = {},
        EspAppliedToItems = {},
        EspAppliedToGingerbread = {},
        EspAppliedToTaphDebris = {},
        EspAppliedToBuildermanDebris = {},
        EspAppliedToDoeDebris = {},
        EspAppliedToVeeDebris = {},
        EspAppliedToAzureDebris = {},
        EspAppliedToGearsDebris = {},
        EspAppliedToKillers = {},
        EspAppliedToSurvivors = {},
        UsingWalkspeedOverride = false,
        LungingWalkspeedOverride = false,
        WalkspeedOverrideAnimations = {},
        WalkspeedOverrideEndedAnims = {},
        WalkspeedOverrideLoopAnims = {},
        GearHighlightsStore = {},
        PursuitTracker = nil,
        IsCharging = false,
        TargetTwoTime = nil,
        PuzzleContainer = nil,
        BackgroundUI = nil,
        Disconnectables = {}
    }

    xpcall(Forsaken.FixSprinting, function(err)
        warn('Could not call Forsaken.FixSprinting due to', err)
    end)

    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = LocalPlayer.Idled:Connect(function()
        local VirtualInputManager = Instance.new("VirtualInputManager")
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
        VirtualInputManager:Destroy()
    end)

    Forsaken.OldProjectileCreate = clonefunction(Forsaken.NetworkConnections.CreateProjectile.Callback)
    Forsaken.NetworkConnections.CreateProjectile.Callback = function(projectile, servertime)
        -- used for projectile esp
        Forsaken.OldProjectileCreate(projectile, servertime)
        print('Projectile created:', projectile.Model:GetFullName())
        xpcall(function()
            local connection;
            connection = RunService.Heartbeat:Connect(function()
                if not projectile.Model or not projectile.Model.Parent or not projectile.Running then
                    connection:Disconnect()
                    print('Projectile destroyed:', projectile.Model and projectile.Model:GetFullName())
                    return
                end
                local primarypart = projectile.Model:IsA('BasePart') and projectile.Model or projectile.Model.PrimaryPart
                if not primarypart or typeof(primarypart) ~= 'Instance' then
                    return connection:Disconnect(), warn('why does this projectile have no primary part??')
                end
            end)
            Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = connection
        end, function(e)
            warn('error in projectile hook:', tostring(e))
        end)
    end

    local DoingAllGenerators = false
    local IsGrabbingItems = false
    local IsGrabbingGears = false
    Forsaken.Metas.AttackIdToWindup = __AttackIdToWindupLookup
    Forsaken.Metas.AttackIdToName = __AttackIdToNameLookup
    Forsaken.Metas.AttackidToLinger = __AttackIdToLingerLookup
    _G.Catsaken_NetworkConnections = Forsaken.NetworkConnections

    function NotifyAutofarmMinigame(type, icon)
        if not DoingAllGenerators then return end
        if not Catsaken.Flags.AutofarmNotifications.CurrentValue then return end
        local oldThread = getthreadidentity()
        setthreadidentity(8)
        Rayfield:Notify({
            Title = 'Autofarm',
            Content = 'Minigame: ' .. type,
            Image = icon,
            Duration = 5
        })
        setthreadidentity(oldThread)
    end

    function GhostAnim(track, method)
        if method == 'Stop' then return track:Stop() end
        local start = tick()
        local stopped
        local function _stopped() stopped = true end
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = track.Stopped:Once(_stopped)
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = track.Destroying:Once(_stopped)
        track:AdjustSpeed(0)
        track.TimePosition = 0
        while tick() - start <= track.Length and not stopped do
            wait()
        end
        if not stopped and track.IsPlaying then
            track:Stop()
        end
    end

    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = LocalPlayer.PlayerGui.TemporaryUI.ChildAdded:Connect(function(Object)
        Check()
        if (Object.Name == 'PlayerInfo') then
            Object:WaitForChild('PlayerIcon')
            PlayerInfoUI = Object
            if (Catsaken.Flags.NameHider.CurrentValue) then
                local function upd()
                    for _, Instance in pairs(PlayerInfoUI:GetDescendants()) do
                        if Instance:IsA('TextLabel') or Instance:IsA('TextButton') or Instance:IsA('TextBox') then
                            Instance.Text = Instance.Text:gsub(LocalPlayer.Name, Catsaken.Flags.NameHiderText.CurrentValue)
                        elseif Instance.Name == 'PlayerIcon' and Instance.Image == 'rbxthumb://type=AvatarHeadShot&id=' .. LocalPlayer.UserId .. '&w=420&h=420' then
                            Instance.Image = getcustomasset(Catsaken.Flags.NameHiderIcon.CurrentValue)
                        end
                    end
                end
                upd()
                Object.PlayerIcon:GetPropertyChangedSignal('Image'):Once(upd)
            end
        elseif (Object.Name == 'BackgroundUI') then
            Forsaken.BackgroundUI = Object
            if (Catsaken.Flags.AutoGeneratorNoUI.CurrentValue and DoingAllGenerators) then
                Object.Enabled = false
            end
        elseif (Object.Name == LocalPlayer.Name and Catsaken.Flags.NameHider.CurrentValue) then
            Object:WaitForChild('PlayerIconHolder'):WaitForChild('Player')
            local function upd()
                for _, Instance in pairs(Object:GetDescendants()) do
                    if Instance:IsA('TextLabel') or Instance:IsA('TextButton') or Instance:IsA('TextBox') then
                        Instance.Text = Instance.Text:gsub(LocalPlayer.Name, Catsaken.Flags.NameHiderText.CurrentValue)
                    elseif Instance:IsA('ImageLabel') and Instance.Name == 'Player' then
                        Instance.Image = getcustomasset(Catsaken.Flags.NameHiderIcon.CurrentValue)
                    end
                end
            end
            upd()
            Object.PlayerIconHolder.Player:GetPropertyChangedSignal('Image'):Once(upd)
        end
    end)

    for _, killer in pairs(MainKillersPath:GetChildren()) do
        --if string.match(killer.Name, '^[%w]+$') then
            local skins = KillerSkinsPath:FindFirstChild(killer.Name)
            if skins then
                for _, skin in pairs(skins:GetChildren()) do
                    local cfg = skin:FindFirstChild('Config') and require(skin.Config)
                    local terrorism = cfg and cfg.Sounds and cfg.Sounds.TerrorRadiusThemes
                    if terrorism then
                        for _, sound in pairs(terrorism) do
                            if sound.Chase and not table.find(Forsaken.ChaseThemesRaw, sound.ID) then
                                table.insert(Forsaken.ChaseThemesCategorized, {
                                    Name = string.format('%s (%s) - %d BPM', killer.Name, cfg.DisplayName or skin.Name, sound.BPM),
                                    Asset = sound.ID
                                })
                                table.insert(Forsaken.ChaseThemesRaw, sound.ID)
                            end
                        end
                    end
                end
            end
            local cfg = killer:FindFirstChild('Config') and require(killer.Config)
            local terrorism = cfg and cfg.Sounds and cfg.Sounds.TerrorRadiusThemes
            if terrorism then
                for _, sound in pairs(terrorism) do
                    if sound.Chase and not table.find(Forsaken.ChaseThemesRaw, sound.ID) then
                        table.insert(Forsaken.ChaseThemesCategorized, {
                            Name = string.format('%s %d BPM', cfg.DisplayName or killer.Name, sound.BPM),
                            Asset = sound.ID
                        })
                        table.insert(Forsaken.ChaseThemesRaw, sound.ID)
                    end
                end
            end
        --end
    end
    table.sort(Forsaken.ChaseThemesCategorized, function(a, b)
        return a.Name < b.Name
    end)

    -- Insert coolkids animations
    do
        local Anims = Forsaken.WalkspeedOverrideAnimations
        local Anims2 = Forsaken.WalkspeedOverrideEndedAnims
        local Anims3 = Forsaken.WalkspeedOverrideLoopAnims
        table.insert(Anims, require(MainKillersPath.c00lkidd.Config).Animations.WalkspeedOverrideStart)
        table.insert(Anims2, require(MainKillersPath.c00lkidd.Config).Animations.WalkspeedOverrideHit)
        table.insert(Anims2, require(MainKillersPath.c00lkidd.Config).Animations.WalkspeedOverrideMiss)
        table.insert(Anims3, require(MainKillersPath.c00lkidd.Config).Animations.WalkspeedOverrideLoop)
        for i, v in KillerSkinsPath['c00lkidd']:GetChildren() do
            if (not v:FindFirstChild('Config')) then continue end
            local Module = require(v:FindFirstChild('Config'))
            if (not Module.Animations) then continue end
            if (Module.Animations.WalkspeedOverrideStart) then
                if (not table.find(Anims, Module.Animations.WalkspeedOverrideStart)) then
                    table.insert(Anims, Module.Animations.WalkspeedOverrideStart)
                end
            end
            if (Module.Animations.WalkspeedOverrideHit) then
                if (not table.find(Anims2, Module.Animations.WalkspeedOverrideHit)) then
                    table.insert(Anims2, Module.Animations.WalkspeedOverrideHit)
                end
            end
            if (Module.Animations.WalkspeedOverrideMiss) then
                if (not table.find(Anims2, Module.Animations.WalkspeedOverrideMiss)) then
                    table.insert(Anims2, Module.Animations.WalkspeedOverrideMiss)
                end
            end
            if (not Module.Animations.WalkspeedOverrideLoop) then continue end
            if (not table.find(Anims3, Module.Animations.WalkspeedOverrideLoop)) then
                table.insert(Anims3, Module.Animations.WalkspeedOverrideLoop)
            end
        end
    end
    xpcall(function()
        print("inserted", #Forsaken.WalkspeedOverrideAnimations, 'walkspeed override start animations')
        print("inserted", #Forsaken.WalkspeedOverrideEndedAnims, 'walkspeed override end animations')
        print("inserted", #Forsaken.WalkspeedOverrideLoopAnims, 'walkspeed override loop animations')
        print("inserted", #Forsaken.Metas.AnimationMetas.AutoblockAnimations, 'M1 animations')
        print("inserted", #Forsaken.Metas.SoundMetas.AutoblockSounds, 'M1 sounds')
        print("inserted", #Forsaken.ChaseThemesRaw, 'chase theme sounds')
    end, function() warn('oh') end)

    function IsRoundLoaded()
        return GetGameMap() ~= nil and #Forsaken.RoundGenerators >= 5 and Forsaken.GameState == 1
    end

    local GSC_Fns = {}
    function GameStateChanged(...)
        GSC_Fns[#GSC_Fns+1] = {...}
    end
    function GetGameState()
        local ms = LocalPlayer:GetAttribute('MatchState')
        assert(ms, 'awkward')
        return ms == 'Playing' and 1 or 0
    end
    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = LocalPlayer:GetAttributeChangedSignal('MatchState'):Connect(function()
        Forsaken.GameState = GetGameState()
        for i = 1, #GSC_Fns do
            local tbl = GSC_Fns[i];
            if Forsaken.GameState == 1 then
                (tbl[1] or NULL)();
            else
                (tbl[2] or NULL)();
            end
        end
    end)
    Forsaken.GameState = GetGameState()

    GameStateChanged(function()
        local HlStore = Instance.new('Folder')
        HlStore.Parent = ReplicatedStorage
        HlStore.Name = 'GearsHighlightStorage'
    end, function()
        if ReplicatedStorage:FindFirstChild('GearsHighlightStorage') then
            ReplicatedStorage.GearsHighlightStorage:Destroy()
        end
        table.clear(Forsaken.GearHighlightsStore)
    end)

    function WaitAndReset(Key, Time)
        Forsaken[Key] = true
        task.spawn(function()
            wait(Time or 3)
            Forsaken[Key] = false
        end)
    end

    function GetClosestGenerator(ReturnNum)
        local Root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
        if (not Root) then return end
        local Gen, Num
        for i, Generator in Forsaken.RoundGenerators do
            if (Generator:FindFirstChild('Positions') and Generator.Positions:FindFirstChild('Center') and (Generator.Positions.Center.Position - Root.Position).Magnitude <= 7) then
                Gen = Generator
                Num = i
                break
            end
        end
        if (ReturnNum) then
            return Num
        else
            return Gen
        end
    end

    function IsPlayerNearGenerator(Generator)
        local NewTable = {}
        for i = 1, #Forsaken.Survivors do NewTable[#NewTable+1] = Forsaken.Survivors[i] end
        NewTable[#NewTable+1] = Forsaken.MainKiller
        for i, Player in NewTable do
            local Root = Player:FindFirstChild('HumanoidRootPart')
            if (not Root) then continue end
            if (Player:GetAttribute('Username') == LocalPlayer.Name) then continue end
            -- how much is like 40 studs? maybe a few metres or something?
            if (Generator:FindFirstChild('Positions') and Generator.Positions:FindFirstChild('Center') and (Generator.Positions.Center.Position - Root.Position).Magnitude <= 40) then
                return true
            end
        end
        return false
    end

    function GetGameMap()
        return workspace.Map:FindFirstChild('Ingame') and workspace.Map.Ingame:FindFirstChild('Map')
    end

    function GetGameMapObjects()
        return GetGameMap():GetChildren()
    end

    function PressKeycode(Code)
        for i = 1, 2 do
            VirtualInputManager:SendKeyEvent(i<2, Code, false, game)
            wait()
        end
    end

    function GetClosestToMouse(SurvivorOrKiller)
        if SurvivorOrKiller == 'Killer' then
            if (not Forsaken.MainKiller) then return nil end
            local Root = Forsaken.MainKiller and Forsaken.MainKiller:FindFirstChild('HumanoidRootPart')
            if (not Root) then return nil end
            local _, OnScreen = Camera:WorldToViewportPoint(Root.Position)
            return OnScreen and Forsaken.MainKiller or nil
        end
        if (#Forsaken.Survivors == 0) then return nil end
        local BestDistance = 1/0
        local Closest
        for i, Player in Forsaken.Survivors do
            local Root = Player:FindFirstChild('HumanoidRootPart')
            if (not Root) then continue end
            if IsMobile then
                local Position, OnScreen = Camera:WorldToViewportPoint(Root.Position)
                if (not OnScreen) then continue end
                local ScreenCenter = Camera.ViewportSize / 2
                local Magnitude = (Vector2.new(Position.X, Position.Y) - ScreenCenter).Magnitude
                if (Magnitude < BestDistance) then
                    BestDistance = Magnitude
                    Closest = Player
                end
            else
                local Mouse = LocalPlayer:GetMouse()
                local Position, OnScreen = Camera:WorldToViewportPoint(Root.Position)
                if (not OnScreen) then continue end
                local MousePosition = Vector2.new(Mouse.X, Mouse.Y)
                local RootPosition = Vector2.new(Position.X, Position.Y)
                local Magnitude = (MousePosition - RootPosition).Magnitude
                if (Magnitude < BestDistance) then
                    BestDistance = Magnitude
                    Closest = Player
                end
            end
        end
        return Closest
    end

    function GetClosestSurvivor(MaxDistance,Pos)
        local Tbl = {}
        for i, v in Forsaken.Survivors do
            if ((Pos or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('HumanoidRootPart'))) and v:FindFirstChild('HumanoidRootPart') and v ~= LocalPlayer.Character) then
                local Mag = ((Pos or LocalPlayer.Character.HumanoidRootPart.Position) - v.HumanoidRootPart.Position).Magnitude
                if (Mag <= MaxDistance) then
                    table.insert(Tbl, {Distance = Mag, Player = v})
                end
            end
        end
        table.sort(Tbl, function(a, b)
            return a.Distance < b.Distance
        end)
        return Tbl[1] and Tbl[1].Player
    end

    function GetClosestKiller(MaxDistance)
        --[[local Tbl = {}
        for i, v in Forsaken.Killers do
            if (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('HumanoidRootPart') and v:FindFirstChild('HumanoidRootPart') and v ~= LocalPlayer.Character) then
                local Mag = (LocalPlayer.Character.HumanoidRootPart.Position - v.HumanoidRootPart.Position).Magnitude
                if (Mag <= MaxDistance) then
                    table.insert(Tbl, {Distance = Mag, Player = v})
                end
            end
        end
        table.sort(Tbl, function(a, b)
            return a.Distance < b.Distance
        end)
        return Tbl[1] and Tbl[1].Player]]
        local v = Forsaken.MainKiller
        return (v and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
            and v:FindFirstChild('HumanoidRootPart') and v ~= LocalPlayer.Character
            and (LocalPlayer.Character.HumanoidRootPart.Position - v.HumanoidRootPart.Position).Magnitude
                <= MaxDistance 
            and not v:GetAttribute('Invincible'))
            and v or nil
    end

    function Predict(Char)
        return (Char.HumanoidRootPart.Position) + (Char.Humanoid.MoveDirection * (Char.Humanoid:GetMoveVelocity() / 3.5))
    end

    function GetKillerUsername()
        return Forsaken.MainKiller and Forsaken.MainKiller:GetAttribute("Username")
    end

    function IsKiller()
        if (not LocalPlayer.Character) then return end
        if (not LocalPlayer.Character.Parent) then return end
        return LocalPlayer.Character.Parent == Killers
    end
    function HasAbility(name)
        return PlayerGui.MainUI:FindFirstChild("AbilityContainer") and PlayerGui.MainUI.AbilityContainer:FindFirstChild(name)
    end

    function HasAbilityReady(name)
        local Ability = HasAbility(name)
        if (not Ability) then
            return false
        end
        if Ability:FindFirstChild('NoCharges') or Ability:FindFirstChild('Helpless') then
            return false
        end
        return Ability.CooldownTime.Text == ""
    end

    function GetM1Name()
        local Default = 'Slash'
        if (not LocalPlayer.Character) then return Default end
        if (LocalPlayer.Character.Parent ~= Killers) then return Default end
        local KillerName = LocalPlayer.Character.Name
        if (KillerName == 'c00lkidd') then
            return 'Tag'
        elseif (KillerName == 'Noli') then
            return 'Stab'
        elseif (KillerName == 'Sixer') then
            return 'Carving Slash'
        end
        return Default
    end

    function GetMaxM1Reach()
        local Hitbox = Forsaken.AttackHitboxes[LocalPlayer.Character.Name]
        return Hitbox.offset.Z + Hitbox.size.Z
    end

    function StartAimbotting(Char, CheckFunc, PresetPos, Timeout, LegacyAim)
        local Now = tick()
        local ShiftLockState = ShiftLockModule.Enabled
        setthreadidentity(2)
        while wait() and (tick() - Now <= (Timeout or 6) and not Unloaded) do
            if (Char and Char.Parent and CheckFunc()) then
                if LegacyAim then
                    if not ShiftLockModule.Enabled then
                        ShiftLockModule:ToggleShiftLock()
                    end
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, Char.HumanoidRootPart.Position)
                else
                    if ShiftLockModule.Enabled then
                        ShiftLockModule:ToggleShiftLock()
                    end
                    if PresetPos then
                        LocalPlayer.Character.HumanoidRootPart.CFrame = PresetPos()
                    else
                        stareFunc(Char)
                    end
                end
            else
                -- If shift lock was previously on we dont want to disable it
                if (ShiftLockState and not ShiftLockModule.Enabled) then
                    ShiftLockModule:ToggleShiftLock()
                end
                break
            end
        end
    end

    function HasNotification(text)
        for i, v in pairs(LocalPlayer.PlayerGui.Notis:GetChildren()) do
            if string.find(v.Text:lower(), text) then
                return true
            end
        end
    end

    local UpdateCompleted

    local BoxesToEsp = {}
    local HighlightEsp = {}
    local RangesEsp = {}
    local LabelsEsp = {}

    function CreateRangeCircle(Object, RangeX, RangeZ)
        local Circle = Instance.new("Part")
        Circle.Name = "RANGEVIS"
        Circle.Anchored = true
        Circle.CanCollide = false
        Circle.CanQuery = false
        Circle.CanTouch = false
        Circle.Transparency = 0.5
        Circle.Color = Color3.fromRGB(255, 0, 0)
        Circle.Material = Enum.Material.ForceField
        Circle.Shape = Enum.PartType.Cylinder

        Circle.Parent = Object

        RangesEsp[#RangesEsp+1] = {
            Circle = Circle,
            RangeX = RangeX,
            RangeZ = RangeZ,
            Object = Object
        }

        return Circle
    end

    local __ToolCreated = Instance.new('BindableEvent')
    task.spawn((function() 
        while wait(UpdateRate) and not Unloaded do
            xpcall(function()
                local ForsakenCopy = {}
                ForsakenCopy.Survivors = {}
                ForsakenCopy.MainKiller = nil
                local wpc = workspace:GetChildren()
                local klc = Killers:GetChildren()
                for i = 1, #klc do
                    local Killer = klc[i]
                    if (Killer:GetAttribute("Username") ~= nil and Players:GetPlayerFromCharacter(Killer) ~= nil) then
                        Forsaken.MainKiller = Killer
                        break
                    end
                end
                local slc = Survivors:GetChildren()
                for i = 1, #slc do
                    local Survivor = slc[i]
                    if Survivor:GetAttribute("InvisibilityTransparency") then
                        Survivor:SetAttribute("LastInvisibilityTime", tick())
                    end
                    if (not table.find(ForsakenCopy.Survivors, Survivor)) then
                        table.insert(ForsakenCopy.Survivors, Survivor)
                    end
                end
                if (GetGameMap()) then
                    ForsakenCopy.RoundGenerators = {}
                    ForsakenCopy.Items = {}
                    ForsakenCopy.RoundTools = {}
                    ForsakenCopy.Gingerbread = {}
                    ForsakenCopy.TaphDebris = {}
                    ForsakenCopy.BuildermanDebris = {}
                    ForsakenCopy.DoeDebris = {}
                    ForsakenCopy.DoeTrailDebris = {}
                    ForsakenCopy.NosDebris = {}
                    ForsakenCopy.VeeDebris = {}
                    ForsakenCopy.AzureDebris = {}
                    ForsakenCopy.GearsDebris = {}
                    ForsakenCopy.Spikes = {}
                    ForsakenCopy.JaneDoeDoc = nil
                    ForsakenCopy.JaneDoeRing = nil

                    for i = 1, #Forsaken.Items do
                        local Item = Forsaken.Items[i]
                        if (Item and ((Item.Parent and (Item.Parent.Parent == Survivors or Item.Parent.Name == 'Backpack')) or not Item.Parent)) then
                            table.remove(Forsaken.Items, i)
                        end
                    end
                    local gmo = GetGameMapObjects()
                    for i = 1, #gmo do
                        local Object = gmo[i]
                        if (Object.Name == 'Generator' and not table.find(ForsakenCopy.RoundGenerators, Object)) then
                            table.insert(ForsakenCopy.RoundGenerators, Object)
                        elseif (Object:IsA('Tool')) then
                            local fired = false
                            if table.find({'bloxycola', 'medkit'}, Object.Name:lower()) and not table.find(Forsaken.Items, Object) then
                                table.insert(ForsakenCopy.Items, Object)
                                fired = true
                                __ToolCreated:Fire(Object)
                            end
                            if not table.find(Forsaken.RoundTools, Object) then
                                table.insert(ForsakenCopy.RoundTools, Object)
                                if not fired then
                                    __ToolCreated:Fire(Object)
                                end
                            end
                        elseif (Object.Name == 'GearsTest') then
                            local Gears = Object:GetChildren()
                            for i = 1, #Gears do
                                local v = Gears[i]
                                if v.Name == 'Gear' then
                                    if not table.find(ForsakenCopy.GearsDebris, v) then
                                        table.insert(ForsakenCopy.GearsDebris, v)
                                    end
                                end
                            end
                        end
                    end
                    for i = 1, #wpc do -- some items appear in workspace and not ingame folder for some reason. bad coding i guess?
                        local Object = wpc[i]
                        if (Object:IsA('Tool') and (Object.Name == 'BloxyCola' or Object.Name == 'Medkit') and not table.find(ForsakenCopy.Items, Object)) then
                            table.insert(ForsakenCopy.Items, Object)
                        elseif Object.Name == 'Model' and Object:IsA('MeshPart') then
                            if Object.MeshId == JaneDoeRingMesh then
                                ForsakenCopy.JaneDoeRing = Object
                            elseif Object.MeshId == JaneDoeDocMesh then
                                ForsakenCopy.JaneDoeDoc = Object
                            end
                        end
                    end
                    local mic = workspace.Map.Ingame:GetChildren()
                    for i = 1, #mic do
                        local Object = mic[i]
                        if ((string.find(Object.Name, 'TaphTripwire') or Object.Name == 'SubspaceTripmine') and not table.find(ForsakenCopy.TaphDebris, Object)) and Object:FindFirstChild('SubspaceBox') then
                            table.insert(ForsakenCopy.TaphDebris, Object)
                        elseif ((Object.Name == 'BuildermanSentry' or Object.Name == 'BuildermanDispenser') and not table.find(ForsakenCopy.BuildermanDebris, Object)) then
                            table.insert(ForsakenCopy.BuildermanDebris, Object)
                        elseif (Object.Name:sub(-7) == 'Shadows' and Object.Name:sub(1, -8) == GetKillerUsername()) then
                            for _, ChildObject in pairs(Object:GetChildren()) do
                                if (not table.find(ForsakenCopy.DoeDebris, ChildObject)) then
                                    table.insert(ForsakenCopy.DoeDebris, ChildObject)
                                end
                            end
                        elseif (Object.Name:sub(-12) == 'JohnDoeTrail' and Object.Name:sub(1, -13) == GetKillerUsername()) then
                            for _, ChildObject in pairs(Object:GetChildren()) do
                                if (not table.find(ForsakenCopy.DoeTrailDebris, ChildObject)) then
                                    table.insert(ForsakenCopy.DoeTrailDebris, ChildObject)
                                end
                            end
                        elseif (Object.Name:sub(-6) == 'Puddle' and Object.Name:sub(1, -7) == GetKillerUsername() and not table.find(ForsakenCopy.NosDebris, Object)) then
                            table.insert(ForsakenCopy.NosDebris, Object)
                        elseif (Object.Name:sub(-5) == 'Spray' and Players:FindFirstChild(Object.Name:sub(1, -6)) and not table.find(ForsakenCopy.VeeDebris, Object)) then
                            table.insert(ForsakenCopy.VeeDebris, Object)
                        elseif (Object.Name == 'SpikeCollision' and not table.find(ForsakenCopy.Spikes, Object)) then
                            if (Catsaken.Flags.SpikeNoclip.CurrentValue) then
                                Object:Destroy()
                            else
                                table.insert(ForsakenCopy.Spikes, Object)
                            end
                        elseif ((Object.Name == 'VineModel' or Object.Name == 'GroundBulbModel') and Object:FindFirstChild('RootPart') and not table.find(ForsakenCopy.AzureDebris, Object)) then
                            table.insert(ForsakenCopy.AzureDebris, Object)
                        elseif (Object:IsA('Tool') and not table.find(ForsakenCopy.Items, Object)) then
                            table.insert(ForsakenCopy.Items, Object)
                        end
                    end
                    if (workspace.Map.Ingame:FindFirstChild('CurrencyLocations')) then
                        local clc = workspace.Map.Ingame.CurrencyLocations:GetChildren()
                        for i = 1, #clc do
                            local Object = clc[i]
                            if Object.Name == 'C00lCandy' then
                                table.insert(ForsakenCopy.Gingerbread, Object)
                            end
                        end
                    end
                    if (UpdateCompleted) then
                        -- Esp generators
                        FuckingTable = Forsaken.EspAppliedToGenerators
                        for i = 1, #Forsaken.RoundGenerators do
                            local Generator = Forsaken.RoundGenerators[i]
                            if (Unloaded) then return end
                            if (not Catsaken.Flags.GeneratorEsp.CurrentValue) then
                                if (not Generator:FindFirstChildOfClass('Highlight')) then continue end
                                Generator:FindFirstChildOfClass('Highlight'):Destroy()
                                FuckingTable[Generator] = false
                                continue
                            end
                            if (FuckingTable[Generator]) then continue end
                            FuckingTable[Generator] = true
                            AddHighlightEsp(Generator, 'GeneratorEspColor'--[[, true]])
                            local AttributeToName = {
                                GearServerMinigame = 'Gears',
                                ConnectServerMinigame = 'Dots Connect',
                                FlowServerMinigame = 'Flow Game',
                                LockServerMinigame = 'Lockpick'
                            }
                            AddTextLabel(Generator.Main, 'GeneratorEspColor', 'GeneratorEsp', {Text = function()
                                local Root = GetGeneratorProgress(Generator) and LocalPlayer.Character and Forsaken.GameState == 1 and LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
                                if Root then
                                    local prog = GetGeneratorProgress(Generator)
                                    return ('%s • %dm • %s\n%s'):format('Generator', math.round((Generator.Main.Position - Root.Position).magnitude / 3.57), prog >= 100 and 'Done' or (prog .. '%'), AttributeToName[Generator:GetAttribute('Puzzle')] or 'Unknown minigame')
                                elseif GetGeneratorProgress(Generator) then
                                    local prog = GetGeneratorProgress(Generator)
                                    return ('%s • %s'):format('Generator', prog >= 100 and 'Done' or (prog .. '%'))
                                else
                                    return 'Generator'
                                end
                            end, TextSize = 10, Font = Enum.Font.RobotoMono}, Color3.fromRGB(0, 0, 0))
                        end
                        -- Esp items
                        FuckingTable = Forsaken.EspAppliedToItems
                        for i = 1, #Forsaken.Items do
                            local Item = Forsaken.Items[i]
                            local ItemRoot = Item:FindFirstChild('ItemRoot')
                            if (Unloaded) then return end
                            if ItemRoot then
                                local prompt = ItemRoot:FindFirstChild('ProximityPrompt')
                                if prompt then
                                    local wallbang = Catsaken.Flags.ItemPromptWallbang.CurrentValue
                                    prompt.RequiresLineOfSight = not wallbang
                                    if Catsaken.Flags.PickupReachExtend.CurrentValue then
                                        prompt.MaxActivationDistance = 24
                                    else
                                        prompt.MaxActivationDistance = prompt:GetAttribute('OriginalActivationDistance') or 12
                                    end
                                end
                            end
                            if (not Catsaken.Flags.ItemEsp.CurrentValue) then
                                if (not Item:FindFirstChildOfClass('Highlight')) then continue end
                                Item:FindFirstChildOfClass('Highlight'):Destroy()
                                FuckingTable[Item] = false
                                continue
                            end
                            if (FuckingTable[Item]) then continue end
                            FuckingTable[Item] = true
                            AddHighlightEsp(Item, 'ItemEspColor')
                            if ItemRoot then
                                AddTextLabel(ItemRoot, 'ItemEspColor', 'ItemEsp', {Text = function()
                                    local Root = LocalPlayer.Character and Forsaken.GameState == 1 and LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
                                    if Root then
                                        return ('%s • %dm'):format(Item.Name == 'BloxyCola' and 'Bloxy Cola' or Item.Name, math.round((ItemRoot.Position - Root.Position).magnitude / 3.57))
                                    else
                                        return Item.Name == 'BloxyCola' and 'Bloxy Cola' or Item.Name
                                    end
                                end, TextSize = 10, Font = Enum.Font.RobotoMono}, Color3.fromRGB(0, 0, 0))
                            end
                        end
                        -- Esp gingerbread
                        FuckingTable = Forsaken.EspAppliedToGingerbread
                        for i = 1, #Forsaken.Gingerbread do
                            local Gingerbread = Forsaken.Gingerbread[i]
                            if (Unloaded) then return end
                            if (not Catsaken.Flags.GingerbreadEsp.CurrentValue) then
                                if (not Gingerbread:FindFirstChildOfClass('Highlight')) then continue end
                                Gingerbread:FindFirstChildOfClass('Highlight'):Destroy()
                                FuckingTable[Gingerbread] = false
                                continue
                            end
                            if (FuckingTable[Gingerbread]) then continue end
                            FuckingTable[Gingerbread] = true
                            AddHighlightEsp(Gingerbread, 'GingerbreadEspColor')
                        end
                        -- Esp taph
                        FuckingTable = Forsaken.EspAppliedToTaphDebris
                        for i = 1, #Forsaken.TaphDebris do
                            local Debris = Forsaken.TaphDebris[i]
                            if (Unloaded) then return end
                            if (Catsaken.Flags.TripmineRanges.CurrentValue and Debris.Name == 'SubspaceTripmine' and Debris:FindFirstChild('SubspaceBox') and not Debris.SubspaceBox:FindFirstChild('RANGEVIS')) then
                                CreateRangeCircle(
                                    Debris.SubspaceBox,
                                    TaphConfig.SubspaceRange,
                                    TaphConfig.SubspaceRange
                                )
                            end
                            if (not Catsaken.Flags.TaphEsp.CurrentValue) then
                                if (not Debris:FindFirstChildOfClass('Highlight')) then continue end
                                if (not IsKiller()) then continue end
                                Debris:FindFirstChildOfClass('Highlight'):Destroy()
                                FuckingTable[Debris] = false
                                continue
                            end
                            if (FuckingTable[Debris]) then continue end
                            FuckingTable[Debris] = true
                            AddHighlightEsp(Debris, 'TaphEspColor')
                        end
                        -- Esp builderman
                        FuckingTable = Forsaken.EspAppliedToBuildermanDebris
                        for i = 1, #Forsaken.BuildermanDebris do
                            local Debris = Forsaken.BuildermanDebris[i]
                            if (Unloaded) then return end
                            if (not Catsaken.Flags.BuildermanEsp.CurrentValue) then
                                if (not Debris:FindFirstChildOfClass('Highlight')) then continue end
                                if (not IsKiller()) then continue end
                                Debris:FindFirstChildOfClass('Highlight'):Destroy()
                                FuckingTable[Debris] = false
                                continue
                            end
                            if (FuckingTable[Debris]) then continue end
                            FuckingTable[Debris] = true
                            AddHighlightEsp(Debris, 'BuildermanEspColor')
                        end
                        -- Esp jd (note to myself dont copy this in later esp)
                        FuckingTable = Forsaken.EspAppliedToDoeDebris
                        for i = 1, #Forsaken.DoeDebris do
                            local Debris = Forsaken.DoeDebris[i]
                            if (Unloaded) then return end
                            if (not Catsaken.Flags.JohnDoeEsp.CurrentValue) then
                                if (not Debris:FindFirstChild('Highlight')) then continue end
                                Debris:FindFirstChild('Highlight'):Destroy()
                                FuckingTable[Debris] = false
                                continue
                            end
                            if (Debris:FindFirstChild("PlayerAura")) then
                                Debris.PlayerAura:Destroy()
                            end
                            if (FuckingTable[Debris]) then continue end
                            FuckingTable[Debris] = true
                            Debris.Transparency = 0
                            AddHighlightEsp(Debris, 'JohnDoeEspColor')
                        end
                        -- Esp vee
                        FuckingTable = Forsaken.EspAppliedToVeeDebris
                        for i = 1, #Forsaken.VeeDebris do
                            local Debris = Forsaken.VeeDebris[i]
                            if (Unloaded) then return end
                            if (not Catsaken.Flags.VeeronicaEsp.CurrentValue) then
                                if (not Debris:FindFirstChildOfClass('Highlight')) then continue end
                                Debris:FindFirstChildOfClass('Highlight'):Destroy()
                                FuckingTable[Debris] = false
                                continue
                            end
                            if (FuckingTable[Debris]) then continue end
                            FuckingTable[Debris] = true
                            AddHighlightEsp(Debris, 'VeeronicaEspColor')
                        end
                        -- Esp azure
                        FuckingTable = Forsaken.EspAppliedToAzureDebris
                        for i = 1, #Forsaken.AzureDebris do
                            local Debris = Forsaken.AzureDebris[i]
                            if (Unloaded) then return end
                            if (Catsaken.Flags.AzureEspRange.CurrentValue and Debris:FindFirstChild('RootPart') and not Debris.RootPart:FindFirstChild('RANGEVIS')) then
                                if Debris.Name == 'GroundBulbModel' then
                                    CreateRangeCircle(
                                        Debris.RootPart,
                                        AzureConfig.ConstructConfigs.GroundBulb.Radius,
                                        AzureConfig.ConstructConfigs.GroundBulb.Radius
                                    )
                                elseif Debris.Name == 'VineModel' then
                                    CreateRangeCircle(
                                        Debris.RootPart,
                                        AzureConfig.ConstructConfigs.Vine.Radius,
                                        AzureConfig.ConstructConfigs.Vine.Radius
                                    )
                                end
                            end
                            if (not Catsaken.Flags.AzureEsp.CurrentValue) then
                                if (Debris:FindFirstChild('AZUREHIGHLIGHT')) then
                                    Debris.AZUREHIGHLIGHT:Destroy()
                                end
                                FuckingTable[Debris] = false
                                continue
                            end
                            if (FuckingTable[Debris]) then continue end
                            FuckingTable[Debris] = true
                            AddHighlightEsp(Debris, 'AzureEspColor', 'AZUREHIGHLIGHT')
                        end
                        -- Esp jane
                        if (Unloaded) then return end
                        local TheThing = Forsaken.JaneDoeDoc or Forsaken.JaneDoeRing
                        if TheThing then
                            if (not TheThing:FindFirstChildOfClass('EspTL')) then
                                AddTextLabel(TheThing, 'JaneDoeQuestEspColor', 'JaneDoeQuestEsp', {Text = function()
                                    local Root = LocalPlayer.Character and Forsaken.GameState == 1 and LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
                                    if Root then
                                        return ('%s • %dm'):format(TheThing == Forsaken.JaneDoeDoc and 'Document' or 'Ring', math.round((TheThing.Position - Root.Position).magnitude / 3.57))
                                    else
                                        return TheThing == Forsaken.JaneDoeDoc and 'Document' or 'Ring'
                                    end
                                end, TextSize = 10, Font = Enum.Font.RobotoMono}, Color3.fromRGB(0, 0, 0))
                            end
                        end
                        -- Esp gears
                        FuckingTable = Forsaken.EspAppliedToGearsDebris
                        local GearsEsp = Catsaken.Flags.GearsEsp.CurrentValue
                        if (not GearsEsp and ReplicatedStorage:FindFirstChild('GearsHighlightStorage')) then
                            for _, v in pairs(ReplicatedStorage.GearsHighlightStorage:GetChildren()) do
                                v.Parent = Forsaken.GearHighlightsStore[v]
                                Forsaken.GearHighlightsStore[v] = nil
                            end
                        end
                        for i = 1, #Forsaken.GearsDebris do
                            local Debris = Forsaken.GearsDebris[i]
                            if (Unloaded) then return end
                            local prompt = Debris:FindFirstChild('ProximityPrompt')
                            if prompt then
                                if Catsaken.Flags.GearPickupReachExtend.CurrentValue then
                                    prompt.MaxActivationDistance = 16
                                else
                                    prompt.MaxActivationDistance = prompt:GetAttribute('OriginalActivationDistance') or 8
                                end
                            end
                            if not Debris:GetAttribute('labelAdded') and Debris:FindFirstChild('Root') then
                                labelshit(Debris.Root, 'GearsEspColor', 'GearsEsp')
                                Debris:SetAttribute('labelAdded', true)
                            end
                            if (not GearsEsp) then
                                if (not Debris:FindFirstChild('NewGearHighlight')) then continue end
                                Debris:FindFirstChild('NewGearHighlight'):Destroy()
                                FuckingTable[Debris] = false
                                continue
                            end
                            if (FuckingTable[Debris]) then continue end
                            FuckingTable[Debris] = true
                            pcall(function()
                                Forsaken.GearHighlightsStore[Debris.GearHighlight] = Debris
                                Debris.GearHighlight.Parent = ReplicatedStorage.GearsHighlightStorage
                            end)
                            AddHighlightEsp(Debris, 'GearsEspColor', 'NewGearHighlight')
                        end
                    end
                end
                for i, v in pairs(ForsakenCopy) do
                    Forsaken[i] = v
                end
                UpdateCompleted = true
            end, function(err)
                if Unloaded then return end
                warn('error in an extremely important loop:', tostring(err))
            end)
        end
    end))

    repeat
        warn('waiting for initial state update')
        wait(.1)
    until UpdateCompleted

    function GetSpectators()
        local names = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr:GetAttribute("SpectateTargetUserId") == LocalPlayer.UserId then
                table.insert(names, plr.Name)
            end
        end
        return table.concat(names, ", ")
    end

    MinigamesTab:CreateSection('Generators')

    local function CheckOccupance(Generator, Pos)
        if GetGameMap():GetAttribute('MapName') == 'PirateBay' and Pos == Generator.Positions.Right.Position then
            return true
        end
        for _, Survivor in Forsaken.Survivors do
            if (Survivor:FindFirstChild("HumanoidRootPart") and (Survivor.HumanoidRootPart.Position - Pos).Magnitude <= 6 and Survivor ~= LocalPlayer.Character) then
                return true
            end
        end
        return false
    end

    function GetAutoDotsVar()
        return Catsaken.Flags.AutoCompleteDotsConnect.CurrentValue
            or (LocalPlayer.Character and LocalPlayer.Character.Parent == Survivors and Catsaken.Flags.AI_Survivor_Toggle.CurrentValue)
            or DoingAllGenerators
    end

    function GetAutoFlowGameVar()
        return Catsaken.Flags.AutoCompleteFlowGame.CurrentValue
            or (LocalPlayer.Character and LocalPlayer.Character.Parent == Survivors and Catsaken.Flags.AI_Survivor_Toggle.CurrentValue)
            or DoingAllGenerators
    end

    function GetAutoLockpickVar()
        return Catsaken.Flags.AutoCompleteLockpick.CurrentValue
            or (LocalPlayer.Character and LocalPlayer.Character.Parent == Survivors and Catsaken.Flags.AI_Survivor_Toggle.CurrentValue)
            or DoingAllGenerators
    end

    function GetAutoGearsVar()
        return Catsaken.Flags.AutoCompleteGear.CurrentValue
            or (LocalPlayer.Character and LocalPlayer.Character.Parent == Survivors and Catsaken.Flags.AI_Survivor_Toggle.CurrentValue)
            or DoingAllGenerators
    end

    function GetPairs(Board)
        local by, out = {}, {}
        for i, c in Board.Blobs do
            local t = by[c]
            if not t then t = {} by[c] = t out[#out + 1] = t end
            t[#t + 1] = i
        end
        return out
    end

    function GetGeneratorProgress(gen)
        local suc, res = pcall(function()
            local size = gen.Instances.Generator.Progress.BarUI.Bar.Size.X.Scale * 100
            return math.floor(math.clamp(size, 0, 100) / 20) * 20
        end)
        if suc then return res end
    end

    function AutoGenerator(Input)
        local Board, Renderer = Input.Board, Input.Renderer
        local LMI = 0
        local started = tick()
        Input.Dragging = nil
        for i in Board.Blobs do Board:Disconnect(i) end
        Renderer:Render()
        for _, P in GetPairs(Board) do
            local a, b = P[1], P[2]
            if Input.Ended then return end
            if not Force and not GetAutoDotsVar() then return end
            local GMC = Catsaken.Flags.DotsMistakeChance.CurrentValue
            if GMC == 0 or (math.random(0, 100) >= GMC or tick() - LMI <= 1.5) then
                local ShouldLegit = false
                if GetClosestGenerator() and IsPlayerNearGenerator(GetClosestGenerator()) then
                    ShouldLegit = true
                else
                    ShouldLegit = GetSpectators() ~= ''
                end
                if Catsaken.Flags.DotsLegitPuzzles.CurrentValue and ShouldLegit then
                    wait(Catsaken.Flags.DotsDelayLegit.CurrentValue)
                else
                    wait(Catsaken.Flags.DotsDelay.CurrentValue)
                end
            else
                LMI = tick()
                wait(math.random(20, 50) / 100)
            end
            if Board:Connect(a, b) then
                Renderer:Render()
                Renderer:Pulse(b)
            end
            if Board:IsSolved() then
                if tick() - started <= 1.4 then
                    local time = 1.4 - (tick() - started)
                    warn('finished puzzle too fast (', tick() - started, ') waiting', time, 'seconds to be careful')
                    wait(time)
                end
                Input:__finish()
                Input.Callbacks.OnSolved()
                return
            end
        end
    end

    function DrawSolutions(Input)
        local Board, Renderer = Input.Board, Input.Renderer
        local Lines = {}
        for _, P in GetPairs(Board) do
            local Line = Renderer:__newLine(Renderer.Colors[Board:GetColor(P[1])], 0.7)
            Lines[#Lines + 1] = { Line, P[1], P[2] }
        end
        local function Place()
            for _, L in Lines do
                Renderer:__placeLine(L[1], Renderer:ScreenCenter(L[2]), Renderer:ScreenCenter(L[3]))
            end
        end
        Place()
        Renderer.Grid:GetPropertyChangedSignal("AbsoluteSize"):Connect(Place)
    end

    task.spawn(function()
        local generation
        local OldNew
        OldNew = hookfunction(GearInput.new, newcclosure(function(getCenter, callbacks, enabled)
            local object = OldNew(getCenter, callbacks, enabled)
            task.spawn(function()
                if not GetAutoGearsVar() then return end
                NotifyAutofarmMinigame('Gears', 'settings')
                local OnTurn = clonefunction(callbacks.OnTurn)
                for i, v in pairs(object.__connections) do
                    print('destroying gear:', v)
                    v:Disconnect()
                end
                wait(0.55)
                while not object.Ended and not Unloaded and (LocalPlayer:GetAttribute('Gears') or 0) > 0 do
                    OnTurn(Catsaken.Flags.GearTurnDegrees.CurrentValue)
                    wait(Catsaken.Flags.GearTurnDelay.CurrentValue / 1000)
                end
                if not object.Ended and not Unloaded and (LocalPlayer:GetAttribute('Gears') or 0) < 1 then
                    -- exit puzzle thing
                    Forsaken:Sprint(true)
                    Forsaken:Sprint(false)
                end
            end)
            return object
        end))
        local StartFunc
        for i, v in pairs(GearClientModule) do
            if tostring(i) == 'MinigameKey(ClassValues)' then
                StartFunc = v.Start
                break
            end
        end
        local OldStart
        OldStart = hookfunction(StartFunc, newcclosure(function(GearClient)
            if GearClient.Network.Properties:Get("FixerUserId") ~= LocalPlayer.UserId then
                return
            end
            task.spawn(function()
                local Renderer = GearClient.__renderer
                if not Renderer then
                    local start = tick()
                    repeat 
                        print('waiting for __renderer')
                        Renderer = GearClient.__renderer
                        wait() 
                    until Renderer or Unloaded or tick() - start >= 0.2
                end
                if not Renderer then return warn('Unable to get the renderer') end
                if Unloaded then return end
                local Input = GearClient.__input
                if not Input then
                    local start = tick()
                    repeat 
                        print('waiting for GearClient.__input')
                        Input = GearClient.__input
                        wait() 
                    until Input or Unloaded or tick() - start >= 0.2
                end
                if not Input then return warn('Unable to get the input') end
                if Unloaded then return end
                Forsaken.CurrentPuzzle = Renderer
                Forsaken.PuzzleContainer = Renderer.Container
                task.spawn(function()
                    repeat RunService.RenderStepped:Wait() until Input.Ended or not Renderer.UI.Parent
                    if Forsaken.CurrentPuzzle == Renderer then
                        Forsaken.CurrentPuzzle = nil
                        Forsaken.PuzzleContainer = nil
                    end
                end)
                if not GetAutoGearsVar() then return end
                if Catsaken.Flags.AutoGeneratorNoUI.CurrentValue and DoingAllGenerators then
                    Renderer.UI.Enabled = false
                end
            end)
            return OldStart(GearClient)
        end))
    end)

    task.spawn(function()
        local OldPress
        OldPress = hookfunction(LockBoard.Press, newcclosure(function(self, ServerTime)
            if Catsaken.Flags.LockpickAntiMiss.CurrentValue then
                local OnTarg = self:IsOnTarget(self:AngleAt(math.max(ServerTime, self.State.AnchorTime)))
                if not OnTarg then
                    return warn('prevented misclick cause you\'re so trash')
                end
            end
            return OldPress(self, ServerTime)
        end))
        local StartFunc
        for i, v in pairs(LockBoardClient) do
            if tostring(i) == 'MinigameKey(ClassValues)' then
                StartFunc = v.Start
                break
            end
        end
        local OldStart
        OldStart = hookfunction(StartFunc, newcclosure(function(LockClient)
            if LockClient.Network.Properties:Get("FixerUserId") ~= LocalPlayer.UserId then
                return
            end
            task.spawn(function()
                local Renderer = LockClient.__renderer
                if not Renderer then
                    local start = tick()
                    repeat 
                        print('waiting for __renderer')
                        Renderer = LockClient.__renderer
                        wait() 
                    until Renderer or Unloaded or tick() - start >= 0.2
                end
                if not Renderer then return warn('Unable to get the renderer') end
                if Unloaded then return end
                local Board = Renderer.Board
                if not Board then
                    local start = tick()
                    repeat 
                        print('waiting for Renderer.Board')
                        Board = Renderer.Board
                        wait() 
                    until Board or Unloaded or tick() - start >= 0.2
                end
                if not Board then return warn('Unable to get the board') end
                if Unloaded then return end
                local Input = LockClient.__input
                if not Input then
                    local start = tick()
                    repeat 
                        print('waiting for LockClient.__input')
                        Input = LockClient.__input
                        wait() 
                    until Input or Unloaded or tick() - start >= 0.2
                end
                if not Input then return warn('Unable to get the input') end
                if Unloaded then return end
                Forsaken.CurrentPuzzle = Board
                Forsaken.PuzzleContainer = Renderer.Container
                task.spawn(function()
                    repeat RunService.RenderStepped:Wait() until Input.Ended or not Renderer.UI.Parent
                    if Forsaken.CurrentPuzzle == Board then
                        Forsaken.CurrentPuzzle = nil
                        Forsaken.PuzzleContainer = nil
                    end
                end)
                if not GetAutoLockpickVar() then return end
                NotifyAutofarmMinigame('Lockpick', 'lock-keyhole-open')
                if Catsaken.Flags.AutoGeneratorNoUI.CurrentValue and DoingAllGenerators then
                    Renderer.UI.Enabled = false
                end
                local Connection
                local Close = clonefunction(Renderer.Close)
                Renderer.Close = function(self)
                    print('Lockpicker closed')
                    Connection:Disconnect()
                    Close(self)
                end
                local startSinceCall = tick()
                Connection = RunService.RenderStepped:Connect((function() 
                    if tick() - startSinceCall <= 0.75 then return end
                    if LockClient and LockClient.Network and LockClient.__renderer then
                        if Board:IsBroken() then
                            print('Broke lock')
                            Connection:Disconnect()
                        end
                        local ServerTime = workspace:GetServerTimeNow()
                        local OnTarg = Board:IsOnTarget(Board:AngleAt(math.max(ServerTime, Board.State.AnchorTime)))
                        if OnTarg then
                            local PressResult = Board:Press(ServerTime)
                            if PressResult then
                                LockClient.Network:FireServer("Press", ServerTime);
                                LockClient.__renderer:Play(v10);
                            end
                        end
                    else
                        print('hey that is nil!', LockClient, LockClient and LockClient.Network, LockClient and LockClient.__renderer)
                        Connection:Disconnect()
                    end
                end))
                Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = Connection
            end)
            return OldStart(LockClient)
        end))
    end)

    task.spawn(function()
        local OldNew
        OldNew = hookfunction(ConnectBoard.new, newcclosure(function(Blobs, ...)
            local Real = OldNew(Blobs, ...)
            if not Catsaken.Flags.DotsGridChanger.CurrentValue then
                return Real
            end

            for _, P in GetPairs(Real) do
                Real:Connect(P[1], P[2])
            end

            local Want = Catsaken.Flags.DotsGridModNum.CurrentValue
            local Seen, Count, Out = {}, 0, {}
            for _, Color in Blobs do
                if not Seen[Color] then
                    if Count >= Want then continue end
                    Seen[Color] = true
                    Count += 1
                end
                Out[#Out + 1] = Color
            end

            local Fake = OldNew(Out, ...)
            Fake.RealBoard = Real
            Fake.Export = function() return Real:Export() end

            return Fake
        end))
    end)

    task.spawn(function()
        local OldConnect
        OldConnect = hookfunction(ConnectInput.new, newcclosure(function(...)
            local Input = OldConnect(...)
            local Board, Renderer = Input.Board, Input.Renderer
            Forsaken.CurrentPuzzle = Board
            Forsaken.PuzzleContainer = Renderer.Container
            task.spawn(function()
                repeat RunService.RenderStepped:Wait() until Input.Ended or not Renderer.UI.Parent
                if Forsaken.CurrentPuzzle == Board then
                    Forsaken.CurrentPuzzle = nil
                    Forsaken.PuzzleContainer = nil
                end
            end)
            if Catsaken.Flags.AutoGeneratorNoUI.CurrentValue and DoingAllGenerators then
                Renderer.UI.Enabled = false
            end
            if Catsaken.Flags.DotsConnectDrawLines.CurrentValue then
                xpcall(DrawSolutions, function(Res) warn('Failed to draw puzzle - ' .. tostring(Res)) end, Input)
            end
            if GetAutoDotsVar() then
                NotifyAutofarmMinigame('Dots Connect', 'workflow')
                task.spawn(function()
                    local Now = tick()
                    xpcall(AutoGenerator, function(Res) warn('Failed to complete generator - ' .. tostring(Res)) end, Input)
                    local End = math.round((tick() - Now) * 100) / 100
                    task.spawn(function()
                        setthreadidentity(8)
                        if Catsaken.Flags.GeneratorNotifications.CurrentValue then
                            Rayfield:Notify({Title = 'Dots connected', Content = `completed in {End}s`, Duration = 2, Image = 'puzzle', NoQueue = true})
                        end
                    end)
                end)
            end
            return Input
        end))
    end)

    SolveFlow = (function(Board, CanYield) 
        local N, Pairs, Dots = Board.Size, Board.Pairs, Board.Dots
        local nb = {}
        for c = 1, N * N do
            local r, col, t = (c - 1) // N + 1, (c - 1) % N + 1, {}
            if r > 1 then t[#t + 1] = c - N end
            if r < N then t[#t + 1] = c + N end
            if col > 1 then t[#t + 1] = c - 1 end
            if col < N then t[#t + 1] = c + 1 end
            nb[c] = t
        end
        local function dist(a, b)
            return math.abs((a - 1) // N - (b - 1) // N) + math.abs((a - 1) % N - (b - 1) % N)
        end

        local function route(a, b, used)
            local parent, q, h = { [a] = false }, { a }, 1
            while h <= #q do
                local c = q[h]; h += 1
                if c == b then
                    local path = {}
                    while c do table.insert(path, 1, c) c = parent[c] end
                    return path
                end
                local t = nb[c]
                local off = math.random(#t)
                for k = 0, #t - 1 do
                    local n = t[(k + off) % #t + 1]
                    if parent[n] == nil and not used[n] and (Dots[n] == nil or n == b) then
                        parent[n] = c
                        q[#q + 1] = n
                    end
                end
            end
            return nil
        end

        local order = {}
        for i in Pairs do order[#order + 1] = i end
        table.sort(order, function(x, y)
            return dist(Pairs[x][1], Pairs[x][2]) < dist(Pairs[y][1], Pairs[y][2])
        end)

        for attempt = 1, 3000 do
            if CanYield and attempt % 200 == 0 then wait() end
            if attempt > 1 then
                for i = #order, 2, -1 do
                    local j = math.random(i)
                    order[i], order[j] = order[j], order[i]
                end
            end
            local used, result, ok = {}, {}, true
            for _, i in order do
                local path = route(Pairs[i][1], Pairs[i][2], used)
                if not path then ok = false break end
                for _, c in path do used[c] = true end
                result[i] = path
            end
            if ok then return result end
            if attempt % 200 == 0 then wait() end
        end
        return nil
    end)

    function AutoGeneratorFlow(Input, Solution)
        local Board, Renderer = Input.Board, Input.Renderer
        local LMI = 0
        local started = tick()
        for i in Board.Pairs do Board.Paths[i] = {} end
        Board:__rebuild()
        Renderer:Render()
        NotifyAutofarmMinigame('Flow Game', 'puzzle')
        for i = 1, #Board.Pairs do
            local Path = Solution[i]
            Board:Begin(Path[1])
            Renderer:Render()
            for n = 2, #Path do
                if Input.Ended then return end
                if not Force and not GetAutoFlowGameVar() then Board:Release(i, false) Renderer:Render() return end
                local Res = Board:Step(i, Path[n], 0)
                Renderer:Render()
                if Res == "connected" then Renderer:Pulse(Path[n]) end
                local GMC = Catsaken.Flags.GeneratorMistakeChance.CurrentValue
                if GMC == 0 or (math.random(0, 100) >= GMC or tick() - LMI <= 1.5) then
                    local ShouldLegit = false
                    if GetClosestGenerator() and IsPlayerNearGenerator(GetClosestGenerator()) then
                        ShouldLegit = true
                    else
                        ShouldLegit = GetSpectators() ~= ''
                    end
                    if Catsaken.Flags.LegitPuzzles.CurrentValue and ShouldLegit then
                        wait(Catsaken.Flags.GeneratorLegitPuzzleDelay.CurrentValue)
                    else
                        wait(Catsaken.Flags.GeneratorPuzzleDelay.CurrentValue)
                    end
                else
                    LMI = tick()
                    wait(math.random(20, 50) / 100)
                end
            end
            Board:Release(i, false)
            Renderer:Render()
        end
        if Board:IsSolved() and not Input.Ended then
             if tick() - started <= 1.4 then
                local time = 1.4 - (tick() - started)
                warn('finished flow too fast (', tick() - started, ') waiting', time, 'seconds to be careful')
                wait(time)
            end
            Input:__finish()
            Input.Callbacks.OnSolved()
        end
    end

    function DrawSolutionsFlow(Input, Solution)
        local Renderer, Board = Input.Renderer, Input.Board
        local Grid = Renderer.Grid
        local NewGrid = Instance.new('Frame')
        NewGrid.Parent = Grid.Parent
        NewGrid.ZIndex = 6
        NewGrid.BackgroundTransparency = 1
        NewGrid.Size = Grid.Size
        NewGrid.AnchorPoint = Vector2.new(0.5, 0.5)
        NewGrid.Position = UDim2.fromScale(0.5, 0.5)
        local scale = 1 / Board.Size
        for i, Path in Solution do
            local OriginalColor = Renderer.Colors[i]
            for _, Cell in Path do
                local r, c = (Cell - 1) // Board.Size + 1, (Cell - 1) % Board.Size + 1
                local Block = Instance.new('Frame')
                Block.Parent = NewGrid
                Block.BorderSizePixel = 0
                Block.BackgroundTransparency = 0.7
                Block.BackgroundColor3 = Color3.new(OriginalColor.R / 1.2, OriginalColor.G / 1.2, OriginalColor.B / 1.2)
                Block.Size = UDim2.fromScale(scale, scale)
                Block.ZIndex = 7
                Block.Position = UDim2.fromScale(scale * (c - 1), scale * (r - 1))
            end
        end
    end

    task.spawn(function()
        -- FORSAKENNN what the fuck are we doing making every module 10x more complicated  for no fucking reason . old grid changer was just changing a single parameter in a hook, now this?
        local function GenPairs(N, Count)
            local used, out, tries = {}, {}, 0
            while #out < Count and tries < 500 do
                tries += 1
                local start = math.random(N * N)
                if not used[start] then
                    local path, seen, cur = { start }, { [start] = true }, start
                    local len = math.random(2, math.max(2, N))
                    while #path < len do
                        local r, c = FlowBoard.ToRowCol(N, cur)
                        local opts = {}
                        for _, d in { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } } do
                            local nr, nc = r + d[1], c + d[2]
                            if nr >= 1 and nr <= N and nc >= 1 and nc <= N then
                                local n = FlowBoard.ToIndex(N, nr, nc)
                                if not used[n] and not seen[n] then opts[#opts + 1] = n end
                            end
                        end
                        if #opts == 0 then break end
                        cur = opts[math.random(#opts)]
                        path[#path + 1] = cur
                        seen[cur] = true
                    end
                    if #path >= 2 then
                        for _, n in path do used[n] = true end
                        out[#out + 1] = { path[1], path[#path] }
                    end
                end
            end
            return out
        end
        local OldBoardNew
        OldBoardNew = hookfunction(FlowBoard.new, newcclosure(function(Size, Pairs, ...)
            -- good anticheat forsaken (jk fuck you nigga)
            local Real = OldBoardNew(Size, Pairs, ...)
            if not Catsaken.Flags.GeneratorGridMod.CurrentValue then
                return Real
            end

            local Sol = SolveFlow(Real)
            if not Sol then
                warn('Flow: real board unsolvable, using real board')
                return Real
            end
            for i, Path in Sol do Real.Paths[i] = table.clone(Path) end
            Real:__rebuild()

            local New = Catsaken.Flags.GeneratorGridModNum.CurrentValue
            local Count = math.max(2, math.round(#Pairs * (New * New) / (Size * Size)))
            local Fake = OldBoardNew(New, GenPairs(New, Count), ...)
            Fake.RealBoard = Real
            Fake.Export = function() return Real:Export() end
            return Fake
        end))
    end)

    task.spawn(function()
        local OldFlow
        OldFlow = hookfunction(FlowInput.new, newcclosure(function(...)
            local Input = OldFlow(...)
            local Board, Renderer = Input.Board, Input.Renderer
            Forsaken.CurrentPuzzle = Board
            Forsaken.PuzzleContainer = Renderer.Container
            task.spawn(function()
                repeat RunService.RenderStepped:Wait() until Input.Ended or not Renderer.UI.Parent
                if Forsaken.CurrentPuzzle == Board then
                    Forsaken.CurrentPuzzle = nil
                    Forsaken.PuzzleContainer = nil
                end
            end)
            if Catsaken.Flags.AutoGeneratorNoUI.CurrentValue and DoingAllGenerators then
                Renderer.UI.Enabled = false
            end
            local Helper, Auto = Catsaken.Flags.GeneratorHelper.CurrentValue, GetAutoFlowGameVar()
            if Helper or Auto then
                task.spawn(function()
                    local Solution = SolveFlow(Board)
                    if not Solution then
                        warn('Flow: no solution found')
                        Forsaken:Sprint(true)
                        return Forsaken:Sprint(false)
                    end
                    if Helper then
                        xpcall(DrawSolutionsFlow, function(Res) warn('Failed to draw puzzle - ' .. tostring(Res)) end, Input, Solution)
                    end
                    if Auto then
                        local Now = tick()
                        xpcall(AutoGeneratorFlow, function(Res) warn('Failed to complete flow game - ' .. tostring(Res)) end, Input, Solution)
                        local End = math.round((tick() - Now) * 100) / 100
                        task.spawn(function()
                            setthreadidentity(8)
                            if Catsaken.Flags.GeneratorNotifications.CurrentValue then
                                Rayfield:Notify({Title = 'Flow solved', Content = `flow game completed in {End}s`, Duration = 2, Image = 'puzzle', NoQueue = true})
                            end
                        end)
                    end
                end)
            end
            return Input
        end))
    end)

    function YoinkGears(yEA, autofarm)
        if (IsKiller()) then return end
        if (Forsaken.GameState ~= 1) then return end
        if IsGrabbingGears or IsGrabbingGears or (DoingAllGenerators and not autofarm) then return end
        if (LocalPlayer:GetAttribute('Gears') or 9e9) >= 5 then return end
        if (Catsaken.Flags.AutoGetGears.CurrentValue or yEA) then
            IsGrabbingGears = true
            xpcall(function()
                local t = tick()
                repeat wait() until (GetGameMap():FindFirstChild('GearsTest') and #GetGameMap().GearsTest:GetChildren() >= 5) or tick() - t >= 10
                if tick() - t >= 10 then
                    return warn('timed out waiting for gears')
                end
                for i, v in ipairs(Forsaken.GearsDebris) do
                    local gears = LocalPlayer:GetAttribute('Gears')
                    if (gears or 9e9) >= 5 then return end
                    local r = LocalPlayer.Character.HumanoidRootPart
                    repeat
                        r.CFrame = CFrame.new(v.Root.Position, r.CFrame.LookVector)
                        fireproximityprompt(v.ProximityPrompt)
                        wait()
                    until LocalPlayer:GetAttribute('Gears') ~= gears or Unloaded or not LocalPlayer.Character.Parent.Parent == IngamePlayers
                end
            end, function(e)
                warn('error when grabbing gears:', tostring(e))
            end)
            IsGrabbingGears = false
        end
    end

    function IsGearGenerator(gen)
        return gen:GetAttribute('Puzzle') == 'GearServerMinigame'
    end

    function CompleteGenerators(Retry)
        if (Catsaken.Flags.DisableAnticheat.CurrentValue or LocalPlayer.Character:GetAttribute('acbypass')) then return warn('Anticheat disabler is enabled.') end
        if (Forsaken.GameState ~= 1) then return warn('You are not a player.') end
        if (not IsRoundLoaded()) then
            repeat warn('waiting for load') wait(1) until IsRoundLoaded() or Unloaded
        end
        if (Unloaded) then return warn('The script is unloaded.') end
        if (DoingAllGenerators and not Retry) then return warn('You are already doing all generators.') end
        if (IsKiller()) then return warn('You are killer.') end
        local iscallfromautofarm = Catsaken.Flags.AutoGeneratorFarm.CurrentValue

        local OldCF = LocalPlayer.Character.HumanoidRootPart.CFrame

        YoinkGears(true,true)

        DoingAllGenerators = true

        local suc, res = pcall(function()
            for _, Generator in Forsaken.RoundGenerators do
                if IsGearGenerator(Generator) and (LocalPlayer:GetAttribute('Gears') or 0) < 1 then
                    warn('no gears to do generators.', LocalPlayer:GetAttribute('Gears'), 'current gears')
                    if #Forsaken.GearsDebris > 0 then
                        warn('collecting gears to do generator')
                        YoinkGears(true,true)
                    else
                        continue
                    end
                end

                if iscallfromautofarm and not Catsaken.Flags.AutoGeneratorFarm.CurrentValue then return warn('Autofarm has been disabled.') end
                if (not GetGeneratorProgress(Generator)) then continue end
                if (GetGeneratorProgress(Generator) == 100) then continue end

                local Prompt = Generator:FindFirstChild('Main') and Generator.Main:FindFirstChild('Prompt')
                if (not Prompt) then continue end
                if (not (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))) then return warn('root got destroyed while doing gens') end
                if (not IsRoundLoaded()) then return warn('round unloaded while doing gens') end

                wait(0.3)
                if iscallfromautofarm and not Catsaken.Flags.AutoGeneratorFarm.CurrentValue then return end

                local Now = tick()
                local CenterOccupied, RightOccupied, LeftOccupied =
                    CheckOccupance(Generator, Generator.Positions.Center.Position),
                    CheckOccupance(Generator, Generator.Positions.Right.Position),
                    CheckOccupance(Generator, Generator.Positions.Left.Position)

                if (CenterOccupied and RightOccupied and LeftOccupied) then continue end

                if (not CenterOccupied) then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = Generator.Positions.Center.CFrame
                elseif (not RightOccupied) then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = Generator.Positions.Right.CFrame
                elseif (not LeftOccupied) then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = Generator.Positions.Left.CFrame
                else
                    warn('get y\'all fat assess off the generator what the fuck')
                    continue
                end

                LocalPlayer.Character.Humanoid:MoveTo(Generator.Main.Position)

                repeat
                    fireproximityprompt(Prompt)
                    if LocalPlayer.Character.Parent == Spectators then
                        return
                    end
                    if iscallfromautofarm and not Catsaken.Flags.AutoGeneratorFarm.CurrentValue then return end
                    wait(0.5)
                until tick() - Now >= 7 or (Forsaken.CurrentPuzzle and LocalPlayer.PlayerGui:FindFirstChild('PuzzleUI')) or (GetGeneratorProgress(Generator) and GetGeneratorProgress(Generator) >= 100)

                if (tick() - Now >= 7) then
                    warn('timed out waiting for response')
                    continue
                end

                wait(0.4)
                if iscallfromautofarm and not Catsaken.Flags.AutoGeneratorFarm.CurrentValue then return end

                if not (Forsaken.CurrentPuzzle and LocalPlayer.PlayerGui:FindFirstChild('PuzzleUI')) then
                    warn('currentpuzzle or puzzleui is missing:', Forsaken.CurrentPuzzle, LocalPlayer.PlayerGui:FindFirstChild('PuzzleUI'))
                    continue
                end

                repeat
                    if iscallfromautofarm and not Catsaken.Flags.AutoGeneratorFarm.CurrentValue then return end
                    wait()
                until not (
                    GetGeneratorProgress(Generator) 
                    and GetGeneratorProgress(Generator) ~= 100 
                    and (not IsGearGenerator(Generator) or ((LocalPlayer:GetAttribute('Gears') or 0) > 0)) 
                    and LocalPlayer.PlayerGui:FindFirstChild('PuzzleUI')
                )
                warn('Autofarm: generator finished')
            end

            local AllDone = true

            for _, Generator in Forsaken.RoundGenerators do
                if IsGearGenerator(Generator) and (LocalPlayer:GetAttribute('Gears') or 0) < 1 then
                    continue
                end
                if (GetGeneratorProgress(Generator) and GetGeneratorProgress(Generator) ~= 100) then
                    AllDone = false
                    break
                end
            end

            if iscallfromautofarm and not Catsaken.Flags.AutoGeneratorFarm.CurrentValue then return end

            if (not AllDone) then
                CompleteGenerators(true)
                return 'Retry'
            else
                LocalPlayer.Character.HumanoidRootPart.CFrame = OldCF
            end
        end)

        if not suc then
            warn('Error in le autofarm :flushed:\n', res)
            return Rayfield:Notify({
                Title = "Error",
                Content = "Autofarm errored",
                Duration = 6,
                Image = 'circle-x'
            })
        end

        if res == 'Retry' then
            return warn('Autofarm: Retrying generators')
        end

        DoingAllGenerators = false

        if Catsaken.Flags.GeneratorNotifications.CurrentValue then
            Rayfield:Notify({
                Title = "Complete every generator",
                Content = "All generators have been checked",
                Duration = 6
            })
        end
    end

    MinigamesTab:CreateToggle({
        Name = 'Autofarm generators',
        CurrentValue = false,
        Flag = 'AutoGeneratorFarm',
        Callback = function(Callback)
            if (Callback) then
                CompleteGenerators()
            end
        end
    })

    MinigamesTab:CreateToggle({
        Name = '└── Hide puzzle ui',
        CurrentValue = false,
        Flag = 'AutoGeneratorNoUI',
        Callback = NULL,
        TextMode = true
    })

    -- Autofarm loop
    GameStateChanged(function()
        local Now = tick()
        repeat
            wait()
        until tick() - Now >= 10 or #Forsaken.RoundGenerators == 5
        if (tick() - Now >= 10) then
            return warn("timed out waiting for generators")
        end
        if (Catsaken.Flags.AutoGeneratorFarm.CurrentValue) then
            warn("doing autofarm generators")
            CompleteGenerators()
        end
    end)

    function RandomNumber(a,b)
        return Random.new():NextNumber(math.min(a,b),math.max(a,b))
    end

    do
        local pressedproxim
        MinigamesTab:CreateToggle({
            Name = 'Instantly enter generator',
            CurrentValue = false,
            Flag = 'InstantlyEnterGenerator',
            Callback = function(State)
                if State then
                    pressedproxim = ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt)
                        if prompt.Parent.Name == 'Main' and prompt.Parent.Parent.Name == 'Generator' then
                            fireproximityprompt(prompt)
                        end
                    end)
                elseif pressedproxim then
                    pressedproxim:Disconnect()
                end
            end
        })
    end

    MinigamesTab:CreateButton({
        Name = 'Complete every generator',
        Callback = function()
            CompleteGenerators()
        end
    })

    MinigamesTab:CreateSection('Flow Game')

    MinigamesTab:CreateToggle({
        Name = 'Draw solution',
        CurrentValue = false,
        Flag = 'GeneratorHelper',
        Callback = NULL,
        ToolTip = 'Draws the solution to the puzzle on the gui'
    })

    MinigamesTab:CreateToggle({
        Name = 'Auto solve flow game',
        CurrentValue = false,
        Flag = 'AutoCompleteFlowGame',
        Callback = NULL
    })

    MinigamesTab:CreateToggle({
        Name = 'Grid size changer',
        CurrentValue = false,
        Flag = 'GeneratorGridMod',
        Callback = NULL,
        ToolTip = 'Default = 7x7'
    })

    MinigamesTab:CreateSlider({
        Name = '└── Grid Size',
        Range = {2, 30},
        Increment = 1,
        Suffix = ' cols and rows',
        CurrentValue = 7,
        Flag = 'GeneratorGridModNum',
        Callback = NULL
    })

    MinigamesTab:CreateSlider({
        Name = 'Puzzle speed',
        Range = {0.02, 1},
        Increment = 0.01,
        Suffix = 's',
        CurrentValue = 0.08,
        Flag = 'GeneratorPuzzleDelay',
        Callback = NULL
    })

    MinigamesTab:CreateToggle({
        Name = 'Use legit speed',
        CurrentValue = false,
        Flag = 'LegitPuzzles',
        Callback = NULL,
        TextMode = true,
        ToolTip = 'Uses a different speed when somebody is nearby or you are being spectated'
    })

    MinigamesTab:CreateSlider({
        Name = '└── Puzzle speed',
        Range = {0.1, 2},
        Increment = 0.01,
        Suffix = 's',
        CurrentValue = 0.08,
        Flag = 'GeneratorLegitPuzzleDelay',
        Callback = NULL
    })

    MinigamesTab:CreateSlider({
        Name = 'Mistake chance',
        Range = {0, 95},
        Increment = 5,
        Suffix = '%',
        CurrentValue = 0,
        Flag = 'GeneratorMistakeChance',
        Callback = NULL,
    })

    MinigamesTab:CreateSection('Dots Connect')

    MinigamesTab:CreateToggle({
        Name = 'Draw lines',
        CurrentValue = false,
        Flag = 'DotsConnectDrawLines',
        Callback = NULL,
        ToolTip = 'Draws lines on the generator gui to solve the puzzle'
    })

    MinigamesTab:CreateToggle({
        Name = 'Auto connect lines',
        CurrentValue = false,
        Flag = 'AutoCompleteDotsConnect',
        Callback = NULL
    })

    MinigamesTab:CreateToggle({
        Name = 'Pairs amount changer',
        CurrentValue = false,
        Flag = 'DotsGridChanger',
        Callback = NULL,
        ToolTip = 'No default amount, normal amount of pairs is random'
    })

    MinigamesTab:CreateSlider({
        Name = '└── Pairs',
        Range = {2, 11},
        Increment = 1,
        Suffix = '',
        CurrentValue = 7,
        Flag = 'DotsGridModNum',
        Callback = NULL
    })

    MinigamesTab:CreateSlider({
        Name = 'Delay between lines',
        Range = {0.2, 2},
        Increment = 0.01,
        Suffix = 's',
        CurrentValue = 0.08,
        Flag = 'DotsDelay',
        Callback = NULL
    })

    MinigamesTab:CreateToggle({
        Name = 'Use legit speed',
        CurrentValue = false,
        Flag = 'DotsLegitPuzzles',
        Callback = NULL,
        TextMode = true,
        ToolTip = 'Uses a different speed when somebody is nearby or you are being spectated'
    })

    MinigamesTab:CreateSlider({
        Name = '└── Delay between lines',
        Range = {0.2, 2},
        Increment = 0.01,
        Suffix = 's',
        CurrentValue = 0.2,
        Flag = 'DotsDelayLegit',
        Callback = NULL
    })

    MinigamesTab:CreateSlider({
        Name = 'Mistake chance',
        Range = {0, 95},
        Increment = 5,
        Suffix = '%',
        CurrentValue = 0,
        Flag = 'DotsMistakeChance',
        Callback = NULL,
    })

    MinigamesTab:CreateSection('Lockpick')

    MinigamesTab:CreateToggle({
        Name = 'Auto complete',
        CurrentValue = false,
        Flag = 'AutoCompleteLockpick',
        Callback = NULL,
    })

    MinigamesTab:CreateToggle({
        Name = 'Anti miss',
        CurrentValue = false,
        Flag = 'LockpickAntiMiss',
        Callback = NULL,
        ToolTip = 'If you press at the wrong time it wont reset the progress basically'
    })

    MinigamesTab:CreateSection('Gears')

    MinigamesTab:CreateToggle({
        Name = 'Auto turn gears',
        CurrentValue = false,
        Flag = 'AutoCompleteGear',
        Callback = NULL,
    })
    
    MinigamesTab:CreateSlider({
        Name = '└── Turn degrees',
        Range = {1, 90},
        Increment = 1,
        Suffix = '°',
        CurrentValue = 10,
        Flag = 'GearTurnDegrees',
        Callback = NULL
    })

    MinigamesTab:CreateSlider({
        Name = '└── Turn delay',
        Range = {0, 200},
        Increment = 1,
        Suffix = ' ms',
        CurrentValue = 6,
        Flag = 'GearTurnDelay',
        Callback = NULL
    })

    MinigamesTab:CreateSection('Nosferatu')

    MinigamesTab:CreateToggle({
        Name = 'Auto reel',
        CurrentValue = false,
        Flag = 'AutoNosferatuReel',
        Callback = NULL
    })

    MinigamesTab:CreateToggle({
        Name = 'Auto escape',
        CurrentValue = false,
        Flag = 'NosferatuMinigame',
        Callback = NULL
    })

    MinigamesTab:CreateSlider({
        Name = 'Minimum press delay',
        Range = {0, 800},
        Increment = 10,
        Suffix = 'ms',
        CurrentValue = 0,
        Flag = 'AutoNosEscapeTimeMin',
        Callback = NULL
    })

    MinigamesTab:CreateSlider({
        Name = 'Maximum press delay',
        Range = {0, 800},
        Increment = 10,
        Suffix = 'ms',
        CurrentValue = 0,
        Flag = 'AutoNosEscapeTimeMax',
        Callback = NULL
    })


    MinigamesTab:CreateSection('Azure')

    MinigamesTab:CreateToggle({
        Name = 'Auto disarm minigame',
        CurrentValue = false,
        Flag = 'AutoDisarmMinigame',
        Callback = NULL
    })

    MinigamesTab:CreateSlider({
        Name = '└── Minimum time',
        Range = {0.5, 30},
        Increment = 0.1,
        Suffix = 's',
        CurrentValue = 2.5,
        Flag = 'AutoDisarmTimeMin',
        Callback = NULL
    })

    MinigamesTab:CreateSlider({
        Name = '└── Maximum time',
        Range = {0.5, 30},
        Increment = 0.1,
        Suffix = 's',
        CurrentValue = 2.5,
        Flag = 'AutoDisarmTimeMax',
        Callback = NULL
    })

    MinigamesTab:CreateToggle({
        Name = 'Infinite disarm attempts',
        CurrentValue = false,
        Flag = 'InfiniteDisarmAttempts',
        Callback = NULL,
        ToolTip = 'Gives you infinite attempts in the minigame when disarming a vine or bulb from azure'
    })

    MinigamesTab:CreateSection('Teleports')

    local GeneratorSelected
    local GeneratorDropdown = MinigamesTab:CreateDropdown({
        Name = 'Select generator',
        Options = {'1', '2', '3', '4', '5'},
        CurrentOption = {'1'},
        Flag = 'GeneratorSelected',
        Callback = function(Options)
            GeneratorSelected = tonumber(Options[1]:sub(1, 1))
        end
    })

    MinigamesTab:CreateButton({
        Name = 'Teleport to generator',
        Callback = function()
            if (Forsaken.RoundGenerators[GeneratorSelected] and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('HumanoidRootPart')) then
                LocalPlayer.Character.HumanoidRootPart.CFrame = Forsaken.RoundGenerators[GeneratorSelected].Positions.Center.CFrame
            end
        end
    })

    task.spawn(function()
        while wait(0.2) do
            local NewList = {'1', '2', '3', '4', '5'}
            for i, Generator in Forsaken.RoundGenerators do
                if (GetGeneratorProgress(Generator)) then
                    NewList[i] = `{i} ({GetGeneratorProgress(Generator)}%)`
                end
            end
            for i, v in NewList do
                GeneratorDropdown.__DropdownOptions[i].Title.Text = v
            end
            local ClosestGenerator = GetClosestGenerator(true)
            if (not ClosestGenerator) then
                GeneratorDropdown:SetTitle("Select generator")
            else
                GeneratorDropdown:SetTitle(`Select generator (you are at #{ClosestGenerator})`)
            end
        end
    end)

    MinigamesTab:CreateSection('Generator Settings')

    MinigamesTab:CreateToggle({
        Name = 'Minigame Notifications',
        CurrentValue = false,
        Flag = 'GeneratorNotifications',
        Callback = NULL,
        TextMode = true,
        ToolTip = 'For flow game and dots connect, will notify you how fast you completed the minigame (when auto is on)'
    })

    MinigamesTab:CreateToggle({
        Name = 'Autofarm Notifications',
        CurrentValue = true,
        Flag = 'AutofarmNotifications',
        Callback = NULL,
        TextMode = true
    })

    local LabelEspGui = Instance.new('ScreenGui')
    LabelEspGui.Parent = gethui()
    LabelEspGui.ResetOnSpawn = false
    LabelEspGui.DisplayOrder = 100001
    LabelEspGui.OnTopOfCoreBlur = true
    LabelEspGui.Name = 'LabelEspGui'

    local PlayerEspGui = Instance.new('ScreenGui')
    PlayerEspGui.Parent = gethui()
    PlayerEspGui.ResetOnSpawn = false
    PlayerEspGui.DisplayOrder = 10000
    PlayerEspGui.OnTopOfCoreBlur = true
    PlayerEspGui.Name = 'PlayerEspGui'

    function AddBoxEsp(Character, ColorFlag, ToggleFlag, ShowItems)
        local HealthBarOutline = Instance.new("Frame")
        HealthBarOutline.Parent = PlayerEspGui
        HealthBarOutline.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        HealthBarOutline.BorderSizePixel = 0
        HealthBarOutline.Visible = false

        local PlayerFlags = Instance.new("Frame")
        PlayerFlags.Parent = PlayerEspGui
        PlayerFlags.Visible = false
        PlayerFlags.BackgroundTransparency = 1

        local Layout = Instance.new("UIListLayout")
        Layout.Parent = PlayerFlags
        Layout.Padding = UDim.new(0, 5)
        Layout.SortOrder = Enum.SortOrder.LayoutOrder

        local ItemBackground = Instance.new("ImageLabel")
        ItemBackground.Image = 'rbxassetid://18818586848'
        ItemBackground.Size = UDim2.new(1, 0, 0.3, 0)
        ItemBackground.BackgroundTransparency = 1
        ItemBackground.Parent = PlayerFlags
        ItemBackground.Name = 'BloxyCola'
        ItemBackground.Visible = false
        ItemBackground.LayoutOrder = 1

        local BloxyCola = Instance.new("ImageLabel")
        BloxyCola.Parent = ItemBackground
        BloxyCola.BackgroundTransparency = 1
        BloxyCola.Image = ItemImages[1]
        BloxyCola.Size = UDim2.fromScale(1, 1)
        BloxyCola.AnchorPoint = Vector2.new(0.5, 0.5)
        BloxyCola.Position = UDim2.fromScale(0.5, 0.5)

        local Medkit = ItemBackground:Clone()
        Medkit.Parent = PlayerFlags
        Medkit.ImageLabel.Image = ItemImages[2]
        Medkit.Name = 'Medkit'
        Medkit.LayoutOrder = 2

        local Device = BloxyCola:Clone()
        Device.Parent = PlayerFlags
        Device.Name = 'Device'
        Device.Size = UDim2.new(1, 0, 0.3, 0)
        Device.LayoutOrder = 3

        local Stroke  = Instance.new("UIStroke")
        Stroke.Parent = HealthBarOutline
        Stroke.Color = Color3.fromRGB(0, 0, 0)

        local HealthBar = Instance.new("Frame")
        HealthBar.Parent = HealthBarOutline
        HealthBar.BorderSizePixel = 0
        HealthBar.Size = UDim2.fromScale(0, 0)
        HealthBar.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
        HealthBar.ZIndex = 2

        local HealthBarGradientFill = Instance.new("Frame")
        HealthBarGradientFill.Parent = HealthBarOutline
        HealthBarGradientFill.BorderSizePixel = 0
        HealthBarGradientFill.Size = UDim2.fromScale(1, 1)
        HealthBarGradientFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

        local UIGradient = Instance.new("UIGradient")
        UIGradient.Parent = HealthBarGradientFill
        UIGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0,    Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(0.66, Color3.fromRGB(255, 128, 0)),
            ColorSequenceKeypoint.new(1,    Color3.fromRGB(255, 0, 0)),
        })
        UIGradient.Rotation = 90

        local HPText = Instance.new("TextLabel")
        HPText.Parent = HealthBarOutline
        HPText.TextSize = 12
        HPText.Text = '100%'
        HPText.Font = Enum.Font.Gotham
        HPText.TextColor3 = Color3.fromRGB(255, 255, 255)
        HPText.AnchorPoint = Vector2.new(0.5, 1)
        HPText.Position = UDim2.new(0.5, 0, 1, 12)
        HPText.TextStrokeTransparency = 0
        HPText.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)

        table.insert(BoxesToEsp, {
            Character = Character,
            ColorFlag = ColorFlag,
            ToggleFlag = ToggleFlag,
            ShowItems = ShowItems,

            HealthBarOutline = HealthBarOutline,
            HealthBar = HealthBar,
            HealthBarGradientFill = HealthBarGradientFill,
            HPText = HPText,
            PlayerFlagsFrame = PlayerFlags,
            Items = Items
        })
    end

    function AddHighlightEsp(Model, ColorFlag, Name, OnlyOutline)
        local Highlight = Instance.new('Highlight')
        Highlight.Name = Name or 'HIFORSAKEN'
        Highlight.Parent = Model
        Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        Highlight.Enabled = false

        local funny; funny = Highlight:GetPropertyChangedSignal('Parent'):Connect(function()
            if Highlight:GetAttribute('DESTROYED') then
                return funny:Disconnect()
            end
            pcall(function()
                Highlight.Parent = Model
            end)
        end)

        if not Highlight.Parent then return end
        Highlight.Parent.Destroying:Once(function()
            funny:Disconnect()
        end)

        table.insert(HighlightEsp, {
            Model = Model,
            ColorFlag = ColorFlag,
            Flag = ColorFlag:match('(.+)Color'), -- i didnt have time for that shit
            Highlight = Highlight,
            OnlyOutline = OnlyOutline,
        })
    end

    StaminaTab:CreateSection('Main')

    function UpdateStamina(sm)
        local SprintModule = sm or SprintModule
        if (Forsaken.GameState ~= 1) then return end
        if not SprintModule.__staminaChangedEvent then return end
        SprintModule.__staminaChangedEvent:Fire()
    end

    local Values = {
        MaxStamina = tostring(SprintModule.DefaultConfig.MaxStamina),
        StaminaLoss = tostring(SprintModule.DefaultConfig.StaminaLoss),
        StaminaGain = tostring(SprintModule.DefaultConfig.StaminaGain)
    }
    local Defaults = {
        MaxStamina = 100,
        StaminaLoss = 10,
        StaminaGain = 20
    }
    local K_Values = {
        MaxStamina = tostring(SprintModule.DefaultConfig.MaxStamina),
        StaminaLoss = tostring(SprintModule.DefaultConfig.StaminaLoss),
        StaminaGain = tostring(SprintModule.DefaultConfig.StaminaGain)
    }
    local K_Defaults = {
        MaxStamina = 110,
        StaminaLoss = 9.5,
        StaminaGain = 21
    }
    local function UpdateStaminas()
        local Changed
        local Stbl = (LocalPlayer.Character and LocalPlayer.Character.Parent == Killers) and K_Values or Values
        for Name, Val in pairs(Stbl) do
            if (SprintModule[Name] ~= tonumber(Val)) then
                Changed = true
                SprintModule[Name] = tonumber(Val)
            end
        end
        if Changed then
            SprintModule.__staminaChangedEvent:Fire()
        end
    end
    do
        function GetInfStamMethod()
            return Catsaken.Flags.InfiniteStaminaMethod.CurrentOption[1]
        end
        StaminaTab:CreateToggle({
            Name = 'Infinite stamina',
            CurrentValue = false,
            Flag = 'UnlimitedRunning',
            Callback = function(State)
                if State then
                    RenderStepped.add('InfiniteStamina', (function() 
                        if (GetInfStamMethod() == 'Disable stamina loss') then
                            SprintModule.Stamina = SprintModule.MaxStamina
                        end
                    end))
                else
                    RenderStepped.disconnect('InfiniteStamina')
                end
            end
        })
        StaminaTab:CreateDropdown({
            Name = '└── Method',
            Options = {'Sprint while at 0 stamina (legit)', 'Disable stamina loss'},
            CurrentOption = {'Sprint while at 0 stamina (legit)'},
            Flag = 'InfiniteStaminaMethod',
            Callback = function(Options)
                if Options[1] ~= 'Disable stamina loss' and Catsaken.Flags.UnlimitedRunning.CurrentValue then
                    SprintModule.StaminaLossDisabled = false
                end
            end
        })
        function canstartsprintzero()
            return SprintModule.CanSprint and SprintModule.BindsEnabled and not SprintModule.IsSprinting and SprintModule.Stamina <= SprintModule.MinStamina
        end
        if SprintModule.MobileButton then
            Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = SprintModule.MobileButton.MouseButton1Down:Connect(function()
                if Catsaken.Flags.UnlimitedRunning.CurrentValue and GetInfStamMethod() ~= 'Disable stamina loss' then
                    task.defer(function()
                        if canstartsprintzero() then
                            Forsaken:Sprint(true)
                        end
                    end)
                end
            end)
        end
        local lastSprint, lastPenalty = 0, false
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = RunService.Heartbeat:Connect(function()
            if not (Catsaken.Flags.UnlimitedRunning.CurrentValue and GetInfStamMethod() ~= 'Disable stamina loss') then return end
            local char = LocalPlayer.Character
            if not char then
                return
            end
            if SprintModule.IsSprinting then
                lastSprint = os.clock()
            end
            local penalty = char:GetAttribute('StaminaPenaltyActive')
            if penalty and not lastPenalty and not SprintModule.IsSprinting and SprintModule.CanSprint and os.clock() - lastSprint < 0.15 then
                Forsaken:Sprint(true)
            end
            lastPenalty = penalty
        end)
        do
            local origHeld = SprintModule.IsSprintKeyHeld
            local real = SprintModule.Stamina
            local spoof = false
            rawset(SprintModule, 'Stamina', nil)
            setmetatable(SprintModule, {
                __index = function(t, k)
                    if k == 'Stamina' then
                        if spoof then
                            spoof = false
                            return math.max(real, rawget(t, 'MinStamina') + 1)
                        end
                        return real
                    end
                end,
                __newindex = function(t, k, v)
                    if k == 'Stamina' then real = v else rawset(t, k, v) end
                end,
            })
            SprintModule.IsSprintKeyHeld = function(self)
                local unlimited = Catsaken.Flags.UnlimitedRunning.CurrentValue and GetInfStamMethod() ~= 'Disable stamina loss'
                local scripted = unlimited or Catsaken.Flags.AutoSprint.CurrentValue or Forsaken._SprintDuringSk8
                if not scripted then return origHeld(self) end
                if self.IsSprinting then
                    if unlimited and self.CanSprint then spoof = true end
                    return true
                end
                return origHeld(self)
            end
        end
    end

    StaminaTab:CreateToggle({
        Name = 'Enable stamina settings',
        CurrentValue = false,
        Flag = 'StaminaSettingsEnabled',
        Callback = function(Callback)
            if Forsaken:GetConfig() and not Callback then
                for Name, _ in Values do
                    SprintModule[Name] = Forsaken:GetConfig()[Name] or Defaults[Name]
                end
            end
            if Callback then
                RenderStepped.add('StaminaSettings', UpdateStaminas, 1.5)
            else
                RenderStepped.disconnect('StaminaSettings')
            end
        end
    })

    for i = 1, 2 do
        local Values = i>1 and K_Values or Values
        local DValues = i>1 and K_Defaults or Defaults
        StaminaTab:CreateSection((i>1 and 'Killer' or 'Survivor') .. ' stamina settings')
        StaminaTab:CreateInput({
            Name = 'Max Stamina',
            CurrentValue = DValues.MaxStamina,
            PlaceholderText = 'Number',
            RemoveTextAfterFocusLost = false,
            Flag = 'StaminaOptions_MaxStamina',
            Callback = function(Text)
                if (not tonumber(Text)) then
                    return Rayfield:Notify({Title = 'Please enter a number', Content = 'to change your max stamina', Duration = 6.5})
                end
                Values.MaxStamina = Text
            end
        })

        StaminaTab:CreateInput({
            Name = 'Stamina Loss',
            CurrentValue = DValues.StaminaLoss,
            PlaceholderText = 'Number',
            RemoveTextAfterFocusLost = false,
            Flag = 'StaminaOptions_StaminaLoss',
            Callback = function(Text)
                if (not tonumber(Text)) then
                    return Rayfield:Notify({Title = 'Please enter a number', Content = 'to change your stamina loss', Duration = 6.5})
                end
                Values.StaminaLoss = Text
            end
        })

        StaminaTab:CreateInput({
            Name = 'Stamina Gain',
            CurrentValue = DValues.StaminaGain,
            PlaceholderText = 'Number',
            RemoveTextAfterFocusLost = false,
            Flag = 'StaminaOptions_StaminaGain',
            Callback = function(Text)
                if (not tonumber(Text)) then
                    return Rayfield:Notify({Title = 'Please enter a number', Content = 'to change your stamina gain', Duration = 6.5})
                end
                Values.StaminaGain = Text
            end
        })
    end

    StaminaTab:CreateSection('Sprinting')

    StaminaTab:CreateToggle({
        Name = "Fast sprint (kick warning)",
        CurrentValue = false,
        Callback = NULL,
        Flag = "FastSprint",
        ToolTip = 'Super high chance of speedhack anticheat kick. Use if you want to, but expect to get kicked after a while',
        Callback = function(Callback)
            if (Callback and Catsaken.Flags.SprintSpeed.CurrentValue) then
                SprintModule.SprintSpeed = Catsaken.Flags.SprintSpeed.CurrentValue
            elseif (not Callback) then
                SprintModule.SprintSpeed = (Forsaken:GetConfig() and Forsaken:GetConfig().SprintSpeed) or 26
            end
            if Callback then
                RenderStepped.add('FastSprint', (function(_, Char) 
                    SprintModule.SprintSpeed = (Char and Char:FindFirstChild('Skateboard') and Char.Skateboard.Transparency ~= 1) and 26 or Catsaken.Flags.SprintSpeed.CurrentValue
                end))
            else
                RenderStepped.disconnect('FastSprint')
            end
        end
    })

    StaminaTab:CreateSlider({
        Name = "└── Speed",
        Range = {26, 30},
        Increment = 1,
        Suffix = '',
        CurrentValue = 26,
        Flag = 'SprintSpeed',
        Callback = function(val)
            if Catsaken.Flags.FastSprint.CurrentValue then
                SprintModule.SprintSpeed = val
                if SprintModule.IsSprinting then
                    Forsaken:Sprint(false)
                    Forsaken:Sprint(true)
                end
            end
        end
    })

    StaminaTab:CreateToggle({
        Name = "Instant stamina recovery",
        CurrentValue = false,
        Callback = function(State)
            if State then
                RenderStepped.add('InstantStaminaRecover', (function() 
                    if SprintModule.timeUntilStaminaRecovers > 0 and not SprintModule.IsSprinting and not SprintModule:IsSprintKeyHeld() then
                        SprintModule.timeUntilStaminaRecovers = 0
                    end
                end))
            else
                RenderStepped.disconnect('InstantStaminaRecover')
            end
        end,
        Flag = "InstantStaminaRecover",
    })

    StaminaTab:CreateSlider({
        Name = "Maximum penalty time",
        Range = {0, 2},
        Increment = 0.01,
        Suffix = 's',
        CurrentValue = 2,
        Flag = 'MaxPenaltyTime',
        Callback = NULL
    })

    function MapHealthColor(value, value2)
        local t = math.clamp(value / value2, 0, 1)
        return Color3.new( 1 - t, t, 0 )
    end

    local UnloadedEsp
    local Box = Instance.new("Part") 
    Box.Anchored = true 
    Box.CanCollide = false 
    Box.Transparency = 0.8 
    Box.Material = Enum.Material.Neon 
    Box.CFrame = CFrame.new(99999, 99999999, 9999)
    Box.Parent = workspace
    Box:SetAttribute("in", false) 
    local HPart = Instance.new("Part") 
    HPart.Anchored = true 
    HPart.Size = Vector3.zero 
    HPart.CanCollide = false 
    HPart.Transparency = 0.8 
    HPart.Material = Enum.Material.Neon
    HPart.CFrame = CFrame.new(99999, 99999999, 9999) 
    HPart.Parent = workspace
    local AiDangerZone = Instance.new("Part")
    AiDangerZone.Name = "DangerZone"
    AiDangerZone.Shape = Enum.PartType.Cylinder
    AiDangerZone.Anchored = true
    AiDangerZone.CanCollide = false
    AiDangerZone.Transparency = 0.8
    AiDangerZone.Material = Enum.Material.Neon
    AiDangerZone.Color = Color3.fromRGB(255, 0, 0)
    Instance.new("PathfindingModifier", AiDangerZone).Label = "Danger"
    AiDangerZone.Parent = workspace
    HPart:SetAttribute("in", false)
    local m1parts = {}
    function GetLocalHitboxes(size)
        local Num = 0
        local hb = workspace.Hitboxes:GetChildren()
        for i = 1, #hb do
            local Hitbox = hb[i]
            if (Hitbox.Name:sub(1, -7) == LocalPlayer.Name and Hitbox.Size == size) then
                Num += 1
            end
        end
        return Num
    end
    function createm1part(char)
        local hitbox = Forsaken.AttackHitboxes[char.Name]
        if hitbox.fake then return end
        local m1part = Instance.new("Part") 
        m1part.Anchored = true 
        m1part.Size = hitbox.size
        m1part.CanCollide = false 
        m1part.Parent = workspace
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = char:GetPropertyChangedSignal("Parent"):Once(function()
            m1part:Destroy()
            m1parts[char] = nil
        end)
        m1parts[char] = m1part
        task.spawn(function()
            local query, root = char:FindFirstChild('QueryHitbox'), char:FindFirstChild('HumanoidRootPart')
            while char.Parent and m1parts[char] and not Unloaded and RunService.RenderStepped:Wait() do
                if not query or not root then
                    query, root = char:FindFirstChild('QueryHitbox'), char:FindFirstChild('HumanoidRootPart')
                end
                if query and root then
                    local shouldShow = true
                    if not Catsaken.Flags.M1Visualizer.CurrentValue then
                        shouldShow = false
                    elseif Catsaken.Flags.M1VisualizerRequireReady.CurrentValue and not HasAbilityReady(GetM1Name()) then
                        shouldShow = false
                    elseif Catsaken.Flags.M1VisualizerNoHitboxes.CurrentValue and GetLocalHitboxes(hitbox.size) > 0 then
                        shouldShow = false
                    end
                    local qcf = Catsaken.Flags.M1VisualizerTrackQuery.CurrentValue and Forsaken.AttackHitboxes:Predict(root, query) or root.CFrame
                    m1part.CFrame = qcf:ToWorldSpace(CFrame.new(-hitbox.offset))
                    m1part.Material = Catsaken.Flags.M1VisualizerMaterial.CurrentOption[1]
                    m1part.Transparency = shouldShow and Catsaken.Flags.M1VisualizerTransparency.CurrentValue or 1
                    m1part.Color = Catsaken.Flags.M1VisualizerColor.Color
                end
            end
            m1part:Destroy()
            m1parts[char] = nil
        end)
    end
    local rsf = RenderStepped.funcs
    local rsi = RenderStepped.indexes
    RenderStepped.add('c00lkiddChecker', (function() 
        if (not Killers:FindFirstChild('c00lkidd')) then
            Forsaken.UsingWalkspeedOverride = false
        end
    end), 0.25)
    RenderStepped.add('GuiVisManager', (function() 
        if _G.globaluilibrary then
            _G.globaluilibrary.Enabled = (READYTOSHOWUI and MobileToggle.isSelected)
        end
    end))
    RenderStepped.add('EspUnloader', (function() 
        local ShouldShow = (not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild('Humanoid')) or (Forsaken.GameState == 1 or workspace.CurrentCamera.CameraSubject ~= LocalPlayer.Character.Humanoid)
        if Unloaded then
            for Index, ESP in pairs(BoxesToEsp) do
                ESP.HealthBarOutline:Destroy()
                ESP.PlayerFlagsFrame:Destroy()
            end

            for Index, ESP in pairs(HighlightEsp) do
                ESP.Highlight:Destroy()
            end

            for Index, ESP in pairs(RangesEsp) do
                ESP.Circle:Destroy()
            end

            for Index, ESP in pairs(LabelsEsp) do
                ESP.Label:Destroy()
            end

            table.clear(BoxesToEsp)
            table.clear(HighlightEsp)
            table.clear(RangesEsp)
            table.clear(LabelsEsp)
            UnloadedEsp = true
            return true
        end
        PlayerEspGui.Enabled = ShouldShow
        LabelEspGui.Enabled = ShouldShow
    end))
    local MainRenderStepped = RunService.RenderStepped:Connect((function(deltatime) 
        local Char = LocalPlayer.Character
        setthreadidentity(8)
        
        for i = 1, #rsf do
            local res = rsf[i](deltatime, Char)
            setthreadidentity(8)
            if res ~= nil then
                return
            end
        end

        if (not rsi.InstantStaminaRecover) then
            local mpt = Catsaken.Flags.MaxPenaltyTime.CurrentValue
            if mpt < 2 then
                SprintModule.timeUntilStaminaRecovers = math.min(SprintModule.timeUntilStaminaRecovers, mpt)
            end
        end

        (function()
            if not Char then return end
            if (SprintModule.Stamina ~= SprintModule.MaxStamina or not Catsaken.Flags.AutoSprint.CurrentValue) and not Forsaken._SprintDuringSk8 then return end
            if (Char.Parent == Killers and Catsaken.Flags.AI_Killer_Toggle.CurrentValue) or Forsaken._SprintDuringSk8 or ((not SprintModule.IsSprinting and tick() - Forsaken.RoundStart >= 6) and not (Catsaken.Flags.AI_Survivor_Toggle.CurrentValue and LocalPlayer.Character.Parent == Survivors) and SprintModule.CanSprint and SprintModule.BindsEnabled) then
                Forsaken:Sprint(true)
            end
        end)()

        -- ESP
        for Index = #BoxesToEsp, 1, -1 do
            xpcall(function()
                local ESP = BoxesToEsp[Index]
                local Character = ESP.Character

                if not Character or not Character.Parent then
                    ESP.HealthBarOutline:Destroy()
                    ESP.PlayerFlagsFrame:Destroy()
                    table.remove(BoxesToEsp, Index)
                    return
                end

                local HealthBar = ESP.HealthBar
                local HealthBarOutline = ESP.HealthBarOutline
                local HPText = ESP.HPText
                local Flags = ESP.PlayerFlagsFrame

                local Root = Character:FindFirstChild('HumanoidRootPart')
                local Humanoid = Character:FindFirstChild('Humanoid')
                local Player = Players:GetPlayerFromCharacter(Character)
                if not (Root and Root.Parent and Humanoid and Humanoid.Parent) then
                    HealthBar:Destroy()
                else
                    local RootPosition, OnScreen = Camera:WorldToScreenPoint(Root.Position)
                    if Catsaken.Flags[ESP.ToggleFlag].CurrentValue and OnScreen and (Camera.CFrame.Position - Root.Position).Magnitude <= _G.ESP_HPBAR_MIN_MAGNITUDE then
                        local Scale = (Camera.ViewportSize.Y / 2) / (RootPosition.Z * math.tan(math.rad(Camera.FieldOfView) / 2))
                        local Height = 5 * Scale
                        HealthBarOutline.Visible = Catsaken.Flags.EspShowHealth.CurrentValue
                        HealthBar.Size = UDim2.fromScale(1, 1 - (Humanoid.Health / Humanoid.MaxHealth))
                        HealthBarOutline.Size = UDim2.fromOffset(3, Height)
                        HealthBarOutline.Position = UDim2.fromOffset(RootPosition.X - 1.8 * Scale, RootPosition.Y - Height / 2)
                        HPText.Text = (Catsaken.Flags.HealthBarStyle.CurrentOption[1] == 'Percent') and math.ceil((Humanoid.Health / Humanoid.MaxHealth) * 100) .. '%' or tostring(math.ceil(Humanoid.Health))
                        if Player then
                            Flags.Visible = true
                            Flags.Size = UDim2.fromOffset(Height/3, Height)
                            Flags.Position = UDim2.fromOffset(RootPosition.X + 1.8 * Scale, RootPosition.Y - Height / 2)
                            if Catsaken.Flags.EspShowItems.CurrentValue then
                                Flags.BloxyCola.Visible = Player.Backpack:FindFirstChild('BloxyCola') ~= nil
                                Flags.Medkit.Visible = Player.Backpack:FindFirstChild('Medkit') ~= nil
                            else
                                Flags.BloxyCola.Visible = false
                                Flags.Medkit.Visible = false
                            end
                            if Catsaken.Flags.EspShowDevice.CurrentValue then
                                Flags.Device.Visible = true
                                Flags.Device.Image = DeviceImages[Player:GetAttribute('Device')] or DeviceImages.Unknown
                            else
                                Flags.Device.Visible = false
                            end
                        else
                            Flags.Visible = false
                        end
                    else
                        HealthBarOutline.Visible = false
                        Flags.Visible = false
                    end
                end
            end, function(err)
                warn('error in box esp:', tostring(err))
            end)
        end

        -- HIGHLIGHTS
        for Index = #HighlightEsp, 1, -1 do
            xpcall(function()
                local ESP = HighlightEsp[Index]
                local Model = ESP.Model
                local Highlight = ESP.Highlight

                Highlight.Enabled = Catsaken.Flags[ESP.Flag].CurrentValue

                if Model:FindFirstChild('Highlight') then
                    Model.Highlight:Destroy()
                end

                if Model:FindFirstChild('PlayerAura') then
                    Model.PlayerAura:Destroy()
                end

                if not Model or not Model.Parent then
                    Highlight:Destroy()
                    table.remove(HighlightEsp, Index)
                    return
                end
                
                local OutlineOnly = Catsaken.Flags.OutlineOnlyESP.CurrentValue or ESP.OnlyOutline
                Highlight.FillTransparency = OutlineOnly and 1 or 0

                local Color = Catsaken.Flags[ESP.ColorFlag].Color
                local H, S, V = Color:ToHSV()

                if not OutlineOnly then
                    local w = Catsaken.Flags.OutlineWhiteness.CurrentValue / 100
                    V = V + (1 - V) * w
                    S = S * (1 - w)
                end

                Highlight.OutlineColor = Color3.fromHSV(H, S, V)
                Highlight.FillColor = Color

                if Catsaken.Flags.NoOutlineESP.CurrentValue and not ESP.OnlyOutline then
                    Highlight.OutlineTransparency = 1
                else
                    Highlight.OutlineTransparency = 0
                end
            end, function(err)
                warn('error in chams esp:', tostring(err))
            end)
        end

        -- RANGES
        for Index = #RangesEsp, 1, -1 do
            xpcall(function()
                local ESP = RangesEsp[Index]
                ESP.Circle.Size = Vector3.new(0.2, ESP.RangeX*2, ESP.RangeZ*2)
                ESP.Circle.CFrame = CFrame.new(
                    ESP.Object.Position.X,
                    ESP.Object.Position.Y + 0.2,
                    ESP.Object.Position.Z
                ) * CFrame.Angles(0, 0, math.rad(90))
            end, function(err)
                warn('error in range esp:', tostring(err))
            end)
        end

        -- LABELS
        for Index = #LabelsEsp, 1, -1 do
            xpcall(function()
                local ESP = LabelsEsp[Index]
                local Obj = ESP.Object
                local Label = ESP.Label
                local OptionFlag = ESP.Flag
                local TagFlag = ESP.TagFlag
                if Obj and Obj.Parent then
                    if Obj:IsDescendantOf(workspace) then
                        local Position, Visible = Camera:WorldToScreenPoint(Obj.Position)
                        if Visible and Catsaken.Flags[OptionFlag].CurrentValue and (not TagFlag or not rawget(Catsaken.Flags, TagFlag) or Catsaken.Flags[TagFlag].CurrentValue) then
                            local PixelOffset = 0
                            if ESP.Display.Offset then
                                local Scale = (Camera.ViewportSize.Y / 2) / (Position.Z * math.tan(math.rad(Camera.FieldOfView) / 2))
                                PixelOffset = ESP.Display.Offset * Scale
                            end
                            Label.Position = UDim2.fromOffset(Position.X, Position.Y - PixelOffset)
                            Label.Visible = true
                        else
                            Label.Visible = false
                        end
                    else
                        Label.Visible = false
                    end
                else
                    Label:Destroy()
                    table.remove(LabelsEsp, Index)
                end
            end, function(err)
                warn('error in label esp:', tostring(err))
            end)
        end
    end))

    VisualsTab:CreateSection('Player Esp')

    VisualsTab:CreateToggle({
        Name = 'Killer Esp',
        CurrentValue = false,
        Flag = 'KillerEsp',
        Callback = NULL
    })

    VisualsTab:CreateToggle({
        Name = 'Survivor Esp',
        CurrentValue = false,
        Flag = 'SurvivorEsp',
        Callback = NULL
    })

    VisualsTab:CreateToggle({
        Name = 'Zombie/Minion Esp',
        CurrentValue = false,
        Flag = 'EntityEsp',
        Callback = NULL
    })

    VisualsTab:CreateToggle({
        Name = '007n7 Clone Esp',
        CurrentValue = false,
        Flag = 'CloneEsp',
        Callback = NULL
    })

    VisualsTab:CreateSection('Ability/Object Esp')

    VisualsTab:CreateToggle({
        Name = 'Generator Esp',
        CurrentValue = false,
        Flag = 'GeneratorEsp',
        Callback = NULL
    })

    VisualsTab:CreateToggle({
        Name = 'Item Esp',
        CurrentValue = false,
        Flag = 'ItemEsp',
        Callback = NULL
    })

    VisualsTab:CreateToggle({
        Name = 'Jane Doe Quest Esp',
        CurrentValue = false,
        Flag = 'JaneDoeQuestEsp',
        Callback = NULL
    })

    VisualsTab:CreateToggle({
        Name = 'Taph Esp',
        CurrentValue = false,
        Flag = 'TaphEsp',
        Callback = NULL
    })

    VisualsTab:CreateToggle({
        Name = 'Tripmine ranges Esp',
        CurrentValue = false,
        Flag = 'TripmineRanges',
        Callback = function(Callback)
            if not Callback then
                for i = 1, #Forsaken.TaphDebris do
                    pcall(function()
                        Forsaken.TaphDebris[i].SubspaceBox.RANGEVIS:Destroy()
                    end)
                end
            end
        end
    })

    VisualsTab:CreateToggle({
        Name = 'Builderman Esp',
        CurrentValue = false,
        Flag = 'BuildermanEsp',
        Callback = NULL
    })

    VisualsTab:CreateToggle({
        Name = 'John Doe Esp',
        CurrentValue = false,
        Flag = 'JohnDoeEsp',
        Callback = NULL
    })

    VisualsTab:CreateToggle({
        Name = 'Veeronica Esp',
        CurrentValue = false,
        Flag = 'VeeronicaEsp',
        Callback = NULL
    })

    VisualsTab:CreateToggle({
        Name = 'Azure Esp',
        CurrentValue = false,
        Flag = 'AzureEsp',
        Callback = NULL
    })

    VisualsTab:CreateToggle({
        Name = 'Bulb/Vine ranges Esp',
        CurrentValue = false,
        Flag = 'AzureEspRange',
        Callback = function(Callback)
            if not Callback then
                for i = 1, #Forsaken.AzureDebris do
                    pcall(function()
                        Forsaken.AzureDebris[i].RootPart.RANGEVIS:Destroy()
                    end)
                end
            end
        end
    })

    VisualsTab:CreateToggle({
        Name = 'Gears Esp',
        CurrentValue = false,
        Flag = 'GearsEsp',
        Callback = NULL
    })

    if _G.UNLOCK_CD_ESP then
        VisualsTab:CreateToggle({
            Name = 'Cooldown Esp',
            CurrentValue = false,
            Flag = 'CooldownEsp',
            Callback = NULL,
            ToolTip = 'Shows you other people\'s cooldown of abilities like block, mass infection, plasma beam, etc'
        })
    end

    VisualsTab:CreateSection('Esp Colors')

    VisualsTab:CreateColorPicker({
        Name = 'Generator Color',
        Color = Color3.fromRGB(221, 51, 255),
        Flag = 'GeneratorEspColor',
        Callback = NULL
    })

    VisualsTab:CreateColorPicker({
        Name = 'Killer Color',
        Color = Color3.fromRGB(255, 0, 0),
        Flag = 'KillerEspColor',
        Callback = NULL
    })

    VisualsTab:CreateColorPicker({
        Name = 'Survivor Color',
        Color = Color3.fromRGB(0, 0, 255),
        Flag = 'SurvivorEspColor',
        Callback = NULL
    })

    VisualsTab:CreateColorPicker({
        Name = 'Item Color',
        Color = Color3.fromRGB(0, 255, 255),
        Flag = 'ItemEspColor',
        Callback = NULL
    })
    VisualsTab:CreateColorPicker({
        Name = 'Zombie/Minion Color',
        Color = Color3.fromRGB(255, 159, 0),
        Flag = 'EntityEspColor',
        Callback = NULL
    })

    VisualsTab:CreateColorPicker({
        Name = '007n7 Clone Color', -- 007n7's clone OBVIOUSLYWWWW >w<
        Color = Color3.fromRGB(157, 255, 0),
        Flag = 'CloneEspColor',
        Callback = NULL
    })

    VisualsTab:CreateColorPicker({
        Name = 'Taph Color', -- Tripmines and subspaces
        Color = Color3.fromRGB(75, 255, 145),
        Flag = 'TaphEspColor',
        Callback = NULL
    })

    VisualsTab:CreateColorPicker({
        Name = 'Builderman Color', -- Sentries and healing machines
        Color = Color3.fromRGB(157, 255, 0),
        Flag = 'BuildermanEspColor',
        Callback = NULL
    })

    VisualsTab:CreateColorPicker({
        Name = 'John Doe Color', -- Digital Footprint
        Color = Color3.fromRGB(0, 0, 0),
        Flag = 'JohnDoeEspColor',
        Callback = NULL
    })

    VisualsTab:CreateColorPicker({
        Name = 'Veeronica Color', -- Graffiti
        Color = Color3.fromRGB(255, 0, 242),
        Flag = 'VeeronicaEspColor',
        Callback = NULL
    })

    VisualsTab:CreateColorPicker({
        Name = 'Azure Color', -- Bulbs, and vines thing
        Color = Color3.fromRGB(255, 255, 255),
        Flag = 'AzureEspColor',
        Callback = NULL
    })

    VisualsTab:CreateColorPicker({
        Name = 'Quest Color', -- doc/ring
        Color = Color3.fromRGB(186, 119, 52),
        Flag = 'JaneDoeQuestEspColor',
        Callback = NULL
    })

    VisualsTab:CreateColorPicker({
        Name = 'Gears Color',
        Color = Color3.fromRGB(255, 159, 0),
        Flag = 'GearsEspColor',
        Callback = NULL
    })

    VisualsTab:CreateSection('Esp Settings')

    VisualsTab:CreateToggle({
        Name = 'Outlines only',
        CurrentValue = false,
        Flag = 'OutlineOnlyESP',
        Callback = NULL,
        TextMode = true
    })

    VisualsTab:CreateToggle({
        Name = 'No outlines',
        CurrentValue = false,
        Flag = 'NoOutlineESP',
        Callback = NULL,
        TextMode = true
    })

    VisualsTab:CreateToggle({
        Name = 'Show items in Player Esp',
        CurrentValue = false,
        Flag = 'EspShowItems',
        Callback = NULL,
        TextMode = true
    })

    VisualsTab:CreateToggle({
        Name = 'Show device in Player Esp',
        CurrentValue = false,
        Flag = 'EspShowDevice',
        Callback = NULL,
        TextMode = true
    })

    VisualsTab:CreateToggle({
        Name = 'Show health in Player Esp',
        CurrentValue = true,
        Flag = 'EspShowHealth',
        Callback = NULL,
        TextMode = true
    })

    VisualsTab:CreateSlider({
        Name = 'Outline whiteness',
        Range = {0, 100},
        Increment = 5,
        Suffix = '%',
        CurrentValue = 50,
        Flag = 'OutlineWhiteness',
        Callback = NULL,
        ToolTip = 'Determines how much lighter the outline is compared to the main color of the highlight'
    })

    VisualsTab:CreateDropdown({
        Name = 'HP Bar style',
        Options = {'Percent', 'Number'},
        CurrentOption = {'Percent'},
        MultipleOptions = false,
        Flag = 'HealthBarStyle',
        Callback = NULL
    })

    VisualsTab:CreateButton({
        Name = 'Enable all Esp',
        Callback = function()
            local flags = {
                'GeneratorEsp',
                'KillerEsp',
                'SurvivorEsp',
                'ItemEsp',
                'EntityEsp',
                'CloneEsp',
                'TaphEsp',
                'BuildermanEsp',
                'JohnDoeEsp',
                'VeeronicaEsp',
                'AzureEsp',
                'JaneDoeQuestEsp',
                'GearsEsp',
                'TripmineRanges',
                'AzureEspRange'
            }
            for i = 1, #flags do
                local f = Catsaken.Flags[flags[i]]
                if not f.CurrentValue then
                    f:Set(true)
                end
            end
        end
    })

    VisualsTab:CreateSection('Tag Settings')

    do
        local tagEspList = {
            Generator = 'Generator',
            Killer = 'Killer',
            Survivor = 'Survivor',
            Item = 'Item',
            Entity = 'Zombie/Minion',
            Gears = 'Gears',
        }
        for i, v in pairs(tagEspList) do
            VisualsTab:CreateToggle({
                Name = v .. ' tags',
                CurrentValue = true,
                Flag = i .. 'Esp' .. 'Tags',
                Callback = NULL,
                TextMode = true
            })
        end
    end

    function AddTextLabel(Object, ColorFlag, OptionFlag, Display, StrokeColor)
        local tl = Instance.new('TextLabel')
        tl.Parent = LabelEspGui
        tl.Size = UDim2.new(0, 0, 0, 0)
        tl.Font = Enum.Font.GothamMedium
        tl.BackgroundTransparency = 1
        tl.Visible = false
        LabelsEsp[#LabelsEsp+1] = {
            Object = Object,
            Label = tl,
            Display = Display,
            Flag = OptionFlag,
            TagFlag = OptionFlag .. 'Tags'
        }
        task.spawn(function()
            while Object.Parent do
                if (Unloaded) then warn('ending text esp because unload') break end
                if (Catsaken.Flags[OptionFlag].CurrentValue) then
                    if (typeof(Display) == 'table') then
                        if tl.Text then
                            xpcall(function() tl.Text = Display.Text() end, function(err)
                                warn('failed to set esp text of', tostring(Object:GetFullName()), ' erorr:', tostring(err))
                            end)
                        end
                        if Display.Font then tl.Font = Display.Font end
                        if Display.TextSize then tl.TextSize = Display.TextSize end
                    else
                        tl.Text = Display
                    end
                    if (StrokeColor) then
                        tl.TextStrokeTransparency = 0
                        tl.TextStrokeColor3 = StrokeColor
                    end
                    tl.TextColor3 = Catsaken.Flags[ColorFlag].Color
                end
                wait(0.1)
            end
            tl:Destroy()
        end)
    end

    function AddAbilitiesContainer(HRP)
        local bb = Instance.new("BillboardGui")
        bb.Parent = HRP
        bb.AlwaysOnTop = false
        bb.StudsOffset = Vector3.new(0, 6, 0)
        bb.Size = UDim2.new(0, 240, 0, 50)
        bb.Name = 'Abilities'
        bb.MaxDistance = 80
        bb.ResetOnSpawn = false

        local frame = Instance.new("Frame")
        frame.Parent = bb
        frame.Size = UDim2.new(1, 0, 1, 0)
        frame.BackgroundTransparency = 1

        local list = Instance.new("UIListLayout")
        list.Parent = bb
        list.FillDirection = Enum.FillDirection.Horizontal
        list.HorizontalAlignment = Enum.HorizontalAlignment.Center
        list.VerticalAlignment = Enum.VerticalAlignment.Center
        list.Padding = UDim.new(0, 42)
        list.SortOrder = Enum.SortOrder.LayoutOrder
        return frame
    end

    function AddAbilityIntoContainer(name, bb, img, cd, lo)
        if bb:FindFirstChild(name) then
            return warn(name, 'already in container')
        end
        local ability = Instance.new('ImageLabel')
        ability.Parent = bb
        ability.Size = UDim2.new(0, 50, 0, 50)
        ability.BackgroundTransparency = 1
        ability.Image = img
        ability.LayoutOrder = lo
        ability.Name = name

        local tl = Instance.new("TextLabel")
        tl.Parent = ability
        tl.Size = UDim2.new(1, 0, 1, 0)
        tl.TextSize = 12
        tl.Font = Enum.Font.RobotoMono
        tl.BackgroundTransparency = 1
        tl.TextColor3 = Color3.fromRGB(255, 255, 255)
        tl.TextStrokeTransparency = 0
        tl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        tl.AnchorPoint = Vector2.new(0.5, 0)
        tl.Position = UDim2.new(0.5, 0, 1, - 4)

        task.spawn(function()
            local start = tick()
            while tick() - start <= cd do
                if (Unloaded) then
                    return bb:Destroy()
                end
                local fname = name:gsub('Walkspeed Override', 'WS Override')
                tl.Text = ('%s\n%.1fs'):format(fname, cd - (tick() - start))
                wait(0.1)
            end
            ability:Destroy()
        end)
    end

    function labelshit(char1, flag1, flag2)
        AddTextLabel(char1, flag1, flag2, {Text = function()
            local Root = LocalPlayer.Character and Forsaken.GameState == 1 and LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
            local nem = char1.Parent.Name
            if nem == 'PizzaDeliveryRig' then
                nem = 'Minion'
            elseif nem == '1x1x1x1Zombie' then
                nem = 'Zombie'
            elseif nem == '007n7' and char1.Parent:GetAttribute('clone') then
                nem = 'Clone'
            end
            local showHP = Catsaken.Flags.EspShowHealth.CurrentValue and char1.Name == 'HumanoidRootPart' and char1.Parent:FindFirstChild('Humanoid') and (Camera.CFrame.Position - char1.Position).Magnitude >= _G.ESP_HPBAR_MIN_MAGNITUDE
            if Root then
                return ('%s • %dm%s'):format(nem, math.floor((char1.Position - Root.Position).magnitude / 3.57), showHP and (' • %dHP'):format(char1.Parent.Humanoid.Health) or '')
            else
                return ('%s%s'):format(nem, showHP and (' • %dHP'):format(char1.Parent.Humanoid.Health) or '')
            end
        end, TextSize = 15, Font = Enum.Font.Gotham, Color3.fromRGB(0, 0, 0), Offset = tostring(char1) ~= 'Sixer' and 3 or 5.5}, Color3.fromRGB(0, 0, 0))
    end

    function InterceptAudio(v, newid)
        print('replacing', v, 'with', newid)
        v.SoundId = newid
    end

    local SilentAimValues = {}
    local AimbotValues = {}

    SilentTab:CreateSection('Silent Aim')

    SilentTab:CreateToggle({
        Name = 'Enable silent aim',
        CurrentValue = false,
        Flag = 'SilentAimToggle',
        Callback = NULL
    })

    SilentTab:CreateDropdown({
        Name = 'Ability to use silent aim',
        Options = {'Plasma beam - Dusekkar', 'Void Star - Noli', 'Corrupt Nature - Coolkid', 'Crystal - Jane Doe', 'Enstrangle - Azure', 'Infernal Cry - Sixer'},
        CurrentOption = {},
        MultipleOptions = true,
        Flag = 'SilentAimValues',
        Callback = function(Options)
            SilentAimValues = {}
            for _, Option in Options do
                SilentAimValues[Option:match("^(.-)%s*%-")] = true
            end
        end,
        Searchable = true
    })

    SilentTab:CreateToggle({
        Name = 'Dusekkar target survivor',
        CurrentValue = false,
        Flag = 'DusekkarSurvivor',
        Callback = NULL,
        TextMode = true
    })

    local function getT()
        local C = JaneDoeConfig.Crystal
        local minT = C.MinChargeTime / C.MaxChargeTime
        for _, ui in ipairs(TemporaryUI:GetChildren()) do
            local bar = ui:FindFirstChild("Bar")
            local pct = bar and bar:FindFirstChild("Percent")
            if pct then
                local n = tonumber(pct.Text:match("%d+"))
                if n then return math.clamp(n / 100, minT, 1) end
            end
        end
        return minT
    end

    -- Silent aim for dusekkar
    local OldGMP OldGMP = hookfunction(GetMousePos, newcclosure(function(...)
        setthreadidentity(2)
        local Killer = GetClosestToMouse('Killer')
        local Survivor = GetClosestToMouse('Survivor')
        if (Forsaken.DusekkarActive and Catsaken.Flags.SilentAimToggle.CurrentValue) then
            if (SilentAimValues['Plasma beam']) then
                if (Catsaken.Flags.DusekkarSurvivor.CurrentValue and Survivor) then
                    return Predict(Survivor)
                elseif (Killer) then
                    return Predict(Killer)
                end
            end
        elseif (Forsaken.NoliActive and Catsaken.Flags.SilentAimToggle.CurrentValue) then
            if (SilentAimValues['Void Star'] and Survivor) then
                local Root = Survivor:FindFirstChild("HumanoidRootPart")
                local Hit = workspace:Raycast(Root.Position, Vector3.new(0,-1000,0), RaycastParams.new())
                return (Hit and Hit.Position) or Root.Position
            end
        elseif (Forsaken.CoolkidActive and Catsaken.Flags.SilentAimToggle.CurrentValue) then
            if (SilentAimValues['Corrupt Nature'] and Survivor) then
                -- Prediction on corrupt nature is LITERALLY USELESS because of how slow this ability is!
                return Predict(Survivor)
            end
        elseif (Forsaken.Has007n7Clone and Catsaken.Flags['007n7CloneFollow'].CurrentValue) then
            local suc, res = pcall(getN7player)
            if suc and res then
                local suc, res = pcall(calcN7position, res, Forsaken.Has007n7Clone)
                if suc and res then
                    return res
                else
                    if not suc then
                        warn('bodyblock calc err:', tostring(res))
                    else
                        print('no res for bodyblock clc')
                    end
                end
            else
                if not suc then
                    warn('bodyblock err:', tostring(res))
                else
                    print('no target for bodyblock')
                end
            end
        elseif (tostring(LocalPlayer.Character) == 'JaneDoe' and Catsaken.Flags.SilentAimToggle.CurrentValue) then
            if (SilentAimValues['Crystal'] and Killer) then
                local args = {...}
                local suc, res = xpcall(function()
                    local C = JaneDoeConfig.Crystal
                    local kroot = Killer.HumanoidRootPart
                    local khum = Killer.Humanoid
                    local TARGET = kroot.Position - Vector3.new(0, 3, 0)
                    local char = LocalPlayer.Character
                    local root = char and char:FindFirstChild('HumanoidRootPart')
                    local hum = char and char:FindFirstChildOfClass('Humanoid')
                    if not (root and hum) then warn('no root or hum') return OldGMP(unpack(args)) end
                    local v = math.lerp(C.MinSpeed, C.MaxSpeed, getT())
                    local g = C.ProjectileArc
                    local k = (hum.HipHeight + root.Size.Y / 2) / 2
                    local p0 = root.Position + Vector3.new(0, k, 0)
                    local d = TARGET - p0
                    local flat = Vector3.new(d.X, 0, d.Z)
                    local R, h = flat.Magnitude, d.Y
                    local v2 = v * v
                    local disc = math.max(v2 * v2 - g * (g * R * R + 2 * h * v2), 0)
                    local s = math.sqrt(disc)
                    local th = math.atan((v2 + -s) / (g * R))
                    local u = flat.Unit * math.cos(th) + Vector3.new(0, math.sin(th), 0)
                    local c = -k * u.Y + math.sqrt(k * k * u.Y * u.Y - k * k + 250000)
                    local dir = (u * c + Vector3.new(0, k, 0)) / 500
                    return root.Position + dir * 1000
                end, function(res)
                    warn('[silent aim] jane doe error:', tostring(res))
                end)
                if suc then
                    return res
                end
            end
        elseif (tostring(LocalPlayer.Character) == 'Sixer' and Catsaken.Flags.SilentAimToggle.CurrentValue and SilentAimValues['Infernal Cry']) then
            local closesttomouse = GetClosestToMouse('Survivor')
            if closesttomouse then
                return closesttomouse.HumanoidRootPart.Position
            end
        end
        return OldGMP(...)
    end))

    SilentTab:CreateSection('Aimbot')

    SilentTab:CreateToggle({
        Name = 'Enable aimbots',
        CurrentValue = false,
        Flag = 'AimbotToggle',
        Callback = NULL
    })

    SilentTab:CreateDropdown({
        Name = 'Ability to use aimbot',
        Options = {'Entanglement - 1x1x1x1', 'Mass Infection - 1x1x1x1', 'Throw Pizza - Elliot', 'Blood Hook - Nosferatu', 'One Shot - Chance', 'Corrupt Energy - John Doe', 'Enstrangle - Azure', 'Hatchet - Jane Doe', 'WS Override - Coolkidd', 'Void Rush - Noli', 'Charge - Guest1337'},
        CurrentOption = {},
        MultipleOptions = true,
        Flag = 'AimbotValues',
        Callback = function(Options)
            AimbotValues = {}
            for _, Option in Options do
                AimbotValues[Option:match("^(.-)%s*%-")] = true
            end
        end,
        Searchable = true
    })

    SilentTab:CreateToggle({
        Name = 'M1 assist',
        CurrentValue = false,
        Flag = 'Mouse1Aimbot',
        Callback = NULL
    })

    SilentTab:CreateToggle({
        Name = 'Chance 360 no-scope',
        CurrentValue = false,
        Flag = 'Chance360',
        Callback = NULL,
        ToolTip = 'It does a 360 when you shoot with chance aimbot on'
    })

    SilentTab:CreateSlider({
        Name = 'Void Rush range',
        Range = {10, 130},
        Increment = 1,
        Suffix = '',
        CurrentValue = 60,
        Flag = 'VoidRushThreshold',
        Callback = NULL
    })

    SilentTab:CreateSlider({
        Name = 'Walkspeed Override range',
        Range = {10, 100},
        Increment = 1,
        Suffix = '',
        CurrentValue = 50,
        Flag = 'WalkspeedOverrideThreshold',
        Callback = NULL
    })

    SilentTab:CreateSlider({
        Name = 'Charge range',
        Range = {3, 30},
        Increment = 1,
        Suffix = '',
        CurrentValue = 14,
        Flag = 'ChargeAimbotThreshold',
        Callback = NULL
    })

    SilentTab:CreateDropdown({
        Name = 'Aimbot mode',
        Options = {'Camera', 'Character'},
        CurrentOption = {'Character'},
        MultipleOptions = false,
        Flag = 'AimbotLookMode',
        Callback = NULL,
    })

    function MassInfectionActive()
        return LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('SpeedMultipliers') and LocalPlayer.Character:FindFirstChild('SpeedMultipliers'):FindFirstChild('MassInfection')
    end

    function EntanglementActive()
        return LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('SpeedMultipliers') and LocalPlayer.Character:FindFirstChild('SpeedMultipliers'):FindFirstChild("Entanglement")
    end

    function ElliotHasPizza()
        return LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('Pizza') and LocalPlayer.Character:FindFirstChild('Pizza').Transparency == 0
    end

    function AzureAimingEnstrangle()
        local beam
        local ch = workspace.Map.Ingame:GetChildren()
        for i = 1, #ch do
            local c = ch[i]
            if c.Name == 'Beam' and c.Texture == 'rbxassetid://4955566540' and c.CurveSize0 == 0 and c.CurveSize1 == 0 then
                beam = ch[i]
                break
            end
        end
        return LocalPlayer.Character and LocalPlayer.Character.Name == 'Azure' and beam
    end

    task.spawn(function()
        while wait() do
            if AimbotValues['Enstrangle'] and not SilentAimValues['Enstrangle'] and Catsaken.Flags.AimbotToggle.CurrentValue and AzureAimingEnstrangle() then
                local SurvivorClose = GetClosestSurvivor(60)
                if SurvivorClose then
                    StartAimbotting(SurvivorClose, function()
                        return AzureAimingEnstrangle()
                    end, nil, math.huge, true)
                    wait(1.6)
                end
            end
        end
    end)

    local stareFuncCalled -- idk man i just gotta put it there no questions alr
    function stareFunc(target,bypass)
        if Forsaken.TargetTwoTime and not bypass then return end
        local chr = LocalPlayer.Character
        local hrp = chr and chr:FindFirstChild('HumanoidRootPart')
        local troot = target and target:FindFirstChild('HumanoidRootPart')
        if not (hrp and troot) then return end
        if hrp.Anchored or troot.Anchored then return end
        if stareFuncCalled then return end
        stareFuncCalled = true
        local p = hrp.Position
        hrp.CFrame = CFrame.new(p, Vector3.new(troot.Position.X, p.Y, troot.Position.Z))
        stareFuncCalled = false
    end

    function Turn360(LocalPlayerRoot, StartCFrame)
        local Start = tick()

        while tick() - Start < 0.5 do
            LocalPlayerRoot.CFrame = StartCFrame * CFrame.Angles(0, math.rad((tick() - Start) / 0.5 * 252), 0)
            RunService.RenderStepped:Wait()
        end

        Start = tick()

        while tick() - Start < 0.3 do
            LocalPlayerRoot.CFrame = StartCFrame * CFrame.Angles(0, math.rad(252 + (tick() - Start) / 0.3 * 108), 0)
            RunService.RenderStepped:Wait()
        end

        LocalPlayerRoot.CFrame = StartCFrame * CFrame.Angles(0, math.rad(360), 0)
    end

    function Turn360Static(LocalPlayerRoot, StartCFrame, Duration)
        local Hum = LocalPlayerRoot.Parent:FindFirstChildOfClass("Humanoid")
        local OldAuto = Hum and Hum.AutoRotate
        if Hum then Hum.AutoRotate = false end

        local Start = tick()
        local Last = 0

        while tick() - Start < Duration do
            local Progress = math.clamp((tick() - Start) / Duration, 0, 1)
            local Angle = math.rad(360 * Progress)

            LocalPlayerRoot.CFrame = LocalPlayerRoot.CFrame * CFrame.Angles(0, Angle - Last, 0)
            Last = Angle

            wait()
        end

        LocalPlayerRoot.CFrame = LocalPlayerRoot.CFrame * CFrame.Angles(0, math.rad(360) - Last, 0)

        if Hum then Hum.AutoRotate = OldAuto end
    end

    local ChanceDid360 = false
    local ChanceFirstAim = false
    if Forsaken.__unpackBufferForTable then
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = Network.RemoteEvent.OnClientEvent:Connect(function(...)
            if (Unloaded) then return end
            local Args = Forsaken.__unpackBufferForTable({...})
            if rawget(Args, 1) == 'UseActorAbility' then
                local Arg = rawget(Args, 2)
                local abilityName = rawget(Arg, 1)
                local Survivor = GetClosestSurvivor(130)
                local Killer = GetClosestKiller(90)
                local KillerClose = GetClosestKiller(13)
                local AnyKiller = Forsaken.MainKiller
                local SurvivorClose = GetClosestSurvivor(25)
                local SurvivorMedium = GetClosestSurvivor(95)
                local BloodHookTarget = GetClosestSurvivor(111.346+2.5)
                if IsKiller() and Catsaken.Flags.AutoFarmSurvivors.CurrentValue then
                    M1Target = nil
                end
                local LocalPlayerRoot = LocalPlayer.Character.HumanoidRootPart
                local Now = tick()
                local Old = LocalPlayerRoot.CFrame
                local UseCamera = table.find(Catsaken.Flags.AimbotLookMode.CurrentOption, 'Camera') ~= nil

                if abilityName:find('PlasmaBeam') then
                    WaitAndReset('DusekkarActive')
                elseif abilityName:find('Nova') then
                    WaitAndReset('NoliActive')
                elseif abilityName:find('CorruptNature') then
                    WaitAndReset('CoolkidActive')
                elseif (abilityName:find('MassInfection') and (AimbotValues['Mass Infection'] and Catsaken.Flags.AimbotToggle.CurrentValue) and Survivor) then
                    StartAimbotting(Survivor, MassInfectionActive, nil, nil, UseCamera)
                elseif (abilityName:find('Entanglement') and (AimbotValues['Entanglement'] and Catsaken.Flags.AimbotToggle.CurrentValue) and Survivor) then
                    StartAimbotting(Survivor, EntanglementActive, nil, nil, UseCamera)
                elseif (abilityName:find('Uppercut') and (AimbotValues['Blood Hook'] and Catsaken.Flags.AimbotToggle.CurrentValue) and BloodHookTarget) then
                    StartAimbotting(BloodHookTarget, function()
                        return (tick() - Now <= 2) and IsKiller()
                    end, nil, nil, UseCamera)
                elseif (abilityName:find('Axe') and (AimbotValues['Hatchet'] and Catsaken.Flags.AimbotToggle.CurrentValue) and KillerClose) then
                    StartAimbotting(KillerClose, function()
                        return (tick() - Now <= 1) and LocalPlayer.Character and Forsaken.GameState == 1
                    end, nil, nil, true)
                elseif (abilityName:find('ThrowPizza') and (AimbotValues['Throw Pizza'] and Catsaken.Flags.AimbotToggle.CurrentValue) and SurvivorClose) then
                    StartAimbotting(SurvivorClose, ElliotHasPizza, function()
                        local TargetRoot = SurvivorClose.HumanoidRootPart
                        local ArmWorldPosition = LocalPlayerRoot.CFrame * Vector3.new(-1, 0, 0)
                        local AimDirection = (TargetRoot.Position - ArmWorldPosition).Unit
                        return CFrame.lookAt(LocalPlayerRoot.Position, LocalPlayerRoot.Position + AimDirection)
                    end, nil, UseCamera)
                elseif (abilityName:find('Shoot') and ((AimbotValues['One Shot'] and Catsaken.Flags.AimbotToggle.CurrentValue) or Catsaken.Flags.TPOneShot.CurrentValue) and LocalPlayer.Character.Name == 'Chance') then
                    local TargetRoot = (Catsaken.Flags.TPOneShot.CurrentValue and AnyKiller) and AnyKiller or Killer
                    TargetRoot = TargetRoot and TargetRoot:FindFirstChild('HumanoidRootPart')
                    print(TargetRoot)
                    if Catsaken.Flags.TPOneShot.CurrentValue and TargetRoot then
                        xpcall(function()
                            Now = tick()
                            while tick() - Now <= 1.669 and LocalPlayerRoot.Parent do
                                local dt = RunService.Heartbeat:Wait()
                                if HasNotification('stunned') or HasNotification('you tried') or workspace.Hitboxes:FindFirstChild(LocalPlayer.Name .. 'Hitbox') then
                                    return print('chance shot ended')
                                end
                                local old = LocalPlayerRoot.CFrame
                                LocalPlayerRoot.CFrame = AnyKiller.HumanoidRootPart.CFrame
                                local co = coroutine.running()
                                RunService:BindToRenderStep('ChanceShoot', Enum.RenderPriority.First.Value, function()
                                    RunService:UnbindFromRenderStep('ChanceShoot')
                                    LocalPlayerRoot.CFrame = old + (old.LookVector * dt)
                                    task.spawn(co)
                                end)
                                coroutine.yield()
                            end
                        end, function(err)
                            warn('chance tp shoot failure:', tostring(err))
                        end)
                    elseif TargetRoot and AnyKiller and Killer then
                        local ShiftLockState = ShiftLockModule.Enabled
                        if Catsaken.Flags.Chance360.CurrentValue then
                            if ShiftLockState then
                                setthreadidentity(2)
                                ShiftLockModule:ToggleShiftLock()
                                setthreadidentity(8)
                            end
                            local ArmWorldPosition = LocalPlayerRoot.CFrame * Vector3.new(-1, 0, 0)
                            local AimDirection = (TargetRoot.Position - ArmWorldPosition).Unit
                            Turn360(LocalPlayerRoot, CFrame.lookAt(LocalPlayerRoot.Position, LocalPlayerRoot.Position + AimDirection))
                            if ShiftLockState and not ShiftLockModule.Enabled then
                                setthreadidentity(2)
                                ShiftLockModule:ToggleShiftLock()
                                setthreadidentity(8)
                            end
                        end
                        StartAimbotting(Killer, function()
                            return (tick() - Now <= 2) and not (HasNotification('stunned') or HasNotification('you tried') or workspace.Hitboxes:FindFirstChild(LocalPlayer.Name .. 'Hitbox'))
                        end, function()
                            local Range = math.clamp((60 - (LocalPlayerRoot.Position - TargetRoot.Parent.QueryHitbox.Position).magnitude) / 60, 0, math.huge)
                            print(Range)
                            local ArmWorldPosition = LocalPlayerRoot.CFrame * Vector3.new(-1, 0, 0)
                            local AimDirection = ((TargetRoot.Parent.QueryHitbox.Position + (TargetRoot.Parent.Humanoid:GetMoveVelocity() * Range)) - ArmWorldPosition).Unit
                            return CFrame.lookAt(LocalPlayerRoot.Position, LocalPlayerRoot.Position + AimDirection)
                        end, nil, true)
                    end
                elseif (abilityName:find('Punch') and LocalPlayer.Character.Name == 'Guest1337' and Catsaken.Flags.SuperPunch.CurrentValue) then
                    wait(0.62)
                    local LV = Instance.new("LinearVelocity")
                    LV.Attachment0 = LocalPlayerRoot.RootAttachment
                    LV.RelativeTo = Enum.ActuatorRelativeTo.World
                    LV.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
                    LV.PrimaryTangentAxis = Vector3.xAxis
                    LV.SecondaryTangentAxis = Vector3.zAxis
                    LV.MaxForce = math.huge
                    local P = Catsaken.Flags.SuperPunchPower.CurrentValue
                    LV.PlaneVelocity = Vector2.new(LocalPlayerRoot.CFrame.LookVector.X * P, LocalPlayerRoot.CFrame.LookVector.Z * P) * 5
                    LV.Parent = LocalPlayerRoot
                    task.delay(0.22, function()
                        LV:Destroy()
                    end)
                    task.spawn(function()
                        while tick() - Now <= 0.79 and RunService.Heartbeat:Wait() do
                            LV.PlaneVelocity = Vector2.new(LocalPlayerRoot.CFrame.LookVector.X * P, LocalPlayerRoot.CFrame.LookVector.Z * P) * 5
                        end
                    end)
                elseif (abilityName:find('Slash') and LocalPlayer.Character.Parent == Survivors) then
                    if (Catsaken.Flags.TPSlash.CurrentValue and AnyKiller) then
                        wait(0.1)
                        local Now = tick()
                        while tick() - Now <= Forsaken.HitboxesDuration do
                            local dt = RunService.Heartbeat:Wait()
                            local old = LocalPlayerRoot.CFrame
                            LocalPlayerRoot.CFrame = AnyKiller.HumanoidRootPart.CFrame
                            local co = coroutine.running()
                            RunService:BindToRenderStep('TpSlash', Enum.RenderPriority.First.Value, function()
                                RunService:UnbindFromRenderStep('TpSlash')
                                LocalPlayerRoot.CFrame = old + (old.LookVector * dt)
                                task.spawn(co)
                            end)
                            coroutine.yield()
                        end
                    elseif (Catsaken.Flags.ShedLunge.CurrentValue) then
                        wait(0.57)
                        local LV = Instance.new("LinearVelocity")
                        LV.Attachment0 = LocalPlayerRoot.RootAttachment
                        LV.RelativeTo = Enum.ActuatorRelativeTo.World
                        LV.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
                        LV.PrimaryTangentAxis = Vector3.xAxis
                        LV.SecondaryTangentAxis = Vector3.zAxis
                        LV.MaxForce = math.huge
                        local P = Catsaken.Flags.ShedLungePower.CurrentValue
                        LV.PlaneVelocity = Vector2.new(LocalPlayerRoot.CFrame.LookVector.X * P, LocalPlayerRoot.CFrame.LookVector.Z * P) * 5
                        LV.Parent = LocalPlayerRoot
                        task.delay(0.22, function()
                            LV:Destroy()
                        end)
                        task.spawn(function()
                            while tick() - Now <= 0.79 and RunService.Heartbeat:Wait() do
                                LV.PlaneVelocity = Vector2.new(LocalPlayerRoot.CFrame.LookVector.X * P, LocalPlayerRoot.CFrame.LookVector.Z * P) * 5
                            end
                        end)
                    elseif (Catsaken.Flags.Shed360.CurrentValue) then
                        wait(Catsaken.Flags.Shed360Wait.CurrentValue/1000)
                        Turn360Static(LocalPlayerRoot, Old, Catsaken.Flags.Shed360Duration.CurrentValue/1000)
                    end
                elseif (abilityName:find('CorruptEnergy') and (AimbotValues['Corrupt Energy'] and Catsaken.Flags.AimbotToggle.CurrentValue) and SurvivorMedium) then
                    if PlayerGui.MainUI.AbilityContainer.CorruptEnergy.AbilityName.Text == 'Retract' then return end
                    StartAimbotting(SurvivorMedium, function()
                        return (tick() - Now <= (DoeConfig.DelayBetweenSpikeSummons * DoeConfig.SpikeAmount) + DoeConfig.CorruptEnergyWindup) and IsKiller()
                    end, nil, nil, UseCamera)
                elseif (abilityName:find(GetM1Name()) and Catsaken.Flags.Mouse1Aimbot.CurrentValue) then
                    local M1Reach = GetMaxM1Reach()
                    while tick() - Now <= 0.66 and (LocalPlayer.Character and (LocalPlayer.Character.Parent == Killers or LocalPlayer.Character.Parent == Survivors)) and wait() do
                        M1Target = LocalPlayer.Character and (
                            (IsKiller() and GetClosestSurvivor(M1Reach)) or (LocalPlayer.Character.Name == 'Shedletsky' and GetClosestKiller(M1Reach))
                        )
                        if M1Target then
                            stareFunc(M1Target)
                        end
                        if Forsaken:HasHitReg() then
                            break
                        end
                    end
                elseif (abilityName:find('WalkspeedOverride') and Catsaken.Flags.OverrideAutoHit.CurrentValue) then
                    task.delay(c00lkiddConfig.WalkspeedOverrideWindup, function()
                        local Target
                        local NearestDist = 9e9
                        function scanGroup(group, sortmode)
                            local SortMode = Catsaken.Flags.OverrideAutoHitMode.CurrentOption[1]
                            local BestScore = math.huge
                            local Look = LocalPlayerRoot.CFrame.LookVector

                            for _, obj in ipairs(group) do
                                local hrp = obj:FindFirstChild("HumanoidRootPart")
                                local hum = obj:FindFirstChild("Humanoid")
                                if obj ~= Character and hrp and hum and hum.Health > 0 then
                                    local offset = hrp.Position - LocalPlayerRoot.Position
                                    local dist = offset.Magnitude
                                    if dist > 0 and dist <= NearestDist then
                                        local score
                                        if SortMode == "Facing" then
                                            score = -Look:Dot(offset.Unit)
                                        elseif SortMode == "Nearest" then
                                            score = dist
                                        else
                                            score = hum.Health
                                        end
                                        if score < BestScore then
                                            BestScore = score
                                            Target = obj
                                        end
                                    end
                                end
                            end
                        end
                        scanGroup(Forsaken.Survivors)
                        if Target then
                            while tick() - Now <= 0.66 and IsKiller() and LocalPlayerRoot.Parent and Target and Target.Parent and Target:FindFirstChild('Humanoid') and Target:FindFirstChild('HumanoidRootPart') and Target.Humanoid.Health > 0 and RunService.Heartbeat:Wait() do
                                if Target.HumanoidRootPart:FindFirstChild('BurningStatusSFX') then
                                    return print('ws tp hit: Success')
                                end
                                if LocalPlayerRoot:FindFirstChild('LinearVelocity') then
                                    print('deleting lv')
                                    LocalPlayerRoot.LinearVelocity:Destroy()
                                end
                                local old = LocalPlayerRoot.CFrame
                                local Dir = Target.Humanoid:GetMoveVelocity() / 3.5
                                LocalPlayerRoot.CFrame = Target.HumanoidRootPart.CFrame + Dir
                                local co = coroutine.running()
                                RunService:BindToRenderStep('WalkspeedOverrideAutoHit', Enum.RenderPriority.First.Value, function()
                                    RunService:UnbindFromRenderStep('WalkspeedOverrideAutoHit')
                                    LocalPlayerRoot.CFrame = old
                                    task.spawn(co)
                                end)
                                coroutine.yield()
                            end
                        end
                    end)
                end
            end
        end)
    else
        warn('unable to track clientevents because __unpackBufferForTable is nil, this is a serious issue' .. (MainGame and '' or '... unless its because you are in a fan-game'))
    end

    HitboxTab:CreateSection('Hitbox Expander')

    HitboxTab:CreateToggle({
        Name = 'Enable hitbox expander',
        CurrentValue = false,
        Flag = 'HitboxExpander',
        Callback = NULL
    })

    HitboxTab:CreateSlider({
        Name = 'Range',
        Range = {8, 200},
        Increment = 1,
        Suffix = '',
        CurrentValue = 15,
        Flag = 'HitboxExpanderRange',
        Callback = NULL
    })

    HitboxTab:CreateDropdown({
        Name = 'Target',
        Options = {'Facing', 'Nearest', 'Lowest HP'},
        CurrentOption = {'Facing'},
        MultipleOptions = false,
        Flag = 'HitboxExpanderMode',
        Callback = NULL
    })

    HitboxTab:CreateDropdown({
        Name = 'Expand mode',
        Options = {'Dynamic', 'Static'},
        CurrentOption = {'Dynamic'},
        MultipleOptions = false,
        Flag = 'HitboxExpandMode',
        Callback = NULL
    })

    HitboxTab:CreateToggle({
        Name = '(Dynamic) auto rotate',
        CurrentValue = true,
        Flag = 'HitboxExpanderAutoRotate',
        Callback = NULL,
        ToolTip = 'Automatically faces your hitbox to the character increasing chance of hit',
        TextMode = true
    })

    HitboxTab:CreateLabel('!! This feature got heavily screwed up by recent update !!\nAutomatically guarantees your hitbox to land on targetted player\nStatic: Increases your hitbox distance X amount infront of you\nHIGHER RANGE = MORE GAPS AND MORE OBVIOUS')
    HitboxTab:CreateSection('Hitbox Visualiser (PERFORMANCE INTENSIVE)')
    HitboxTab:CreateToggle({
        Name = 'Enable visualiser modifications',
        CurrentValue = false,
        Flag = 'HitboxModifications',
        Callback = NULL
    })

    local Materials = {}
    for i, v in Enum.Material:GetEnumItems() do
        Materials[i] = tostring(v):split('.')[3]
    end
    table.sort(Materials)

    HitboxTab:CreateDropdown({
        Name = 'Material',
        Options = Materials,
        CurrentOption = {'Plastic'},
        MultipleOptions = false,
        Flag = 'HitboxMaterialValue',
        Callback = NULL,
        Searchable = true
    })

    HitboxTab:CreateColorPicker({
        Name = 'Hitbox color',
        Color = Color3.new(1, 0.25, 0.25),
        Flag = 'HitboxColor',
        Callback = NULL
    })
    HitboxTab:CreateColorPicker({
        Name = 'Hitbox color (Hit)',
        Color = Color3.new(0.5, 1, 0.5),
        Flag = 'HitboxHitColor',
        Callback = NULL
    })

    HitboxTab:CreateSlider({
        Name = 'Hitbox transparency',
        Range = {0, 1},
        Increment = 0.02,
        Suffix = '',
        CurrentValue = 0.98,
        Flag = 'HitboxTransparency',
        Callback = NULL
    })

    HitboxTab:CreateSlider({
        Name = 'Hitbox transparency (Hit)',
        Range = {0, 1},
        Increment = 0.02,
        Suffix = '',
        CurrentValue = 0.7,
        Flag = 'HitboxHitTransparency',
        Callback = NULL
    })

    HitboxTab:CreateSection('M1 Visualizer', 'Left')

    HitboxTab:CreateToggle({
        Name = 'Enable M1 Hitbox visualizer',
        CurrentValue = false,
        Flag = 'M1Visualizer',
        Callback = NULL
    })

    HitboxTab:CreateDropdown({
        Name = 'Material',
        Options = Materials,
        CurrentOption = {'Plastic'},
        MultipleOptions = false,
        Flag = 'M1VisualizerMaterial',
        Callback = NULL,
        Searchable = true
    })

    HitboxTab:CreateColorPicker({
        Name = 'Hitbox color',
        Color = Color3.new(1, 0.25, 0.25),
        Flag = 'M1VisualizerColor',
        Callback = NULL
    })

    HitboxTab:CreateSlider({
        Name = 'Hitbox transparency',
        Range = {0, 1},
        Increment = 0.02,
        Suffix = '',
        CurrentValue = 0.7,
        Flag = 'M1VisualizerTransparency',
        Callback = NULL
    })

    HitboxTab:CreateToggle({
        Name = 'Dont show if M1 not ready',
        CurrentValue = false,
        Flag = 'M1VisualizerRequireReady',
        Callback = NULL
    })

    HitboxTab:CreateToggle({
        Name = 'Track query position',
        CurrentValue = false,
        Flag = 'M1VisualizerTrackQuery',
        Callback = NULL,
        ToolTip = 'Shows you accurately where your M1 hitbox is actually going to land, rather than a client-sided static result <b>Recommended to enable</b>'
    })

    HitboxTab:CreateToggle({
        Name = 'Dont show if M1 hitboxes',
        CurrentValue = true,
        Flag = 'M1VisualizerNoHitboxes',
        Callback = NULL,
        ToolTip = 'Do not show if there are hitboxes from your M1 attack lingering on the map'
    })

    -- Modify hitboxes
    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = workspace.Hitboxes.ChildAdded:Connect(function(Hitbox)
        if (not Catsaken.Flags.HitboxModifications.CurrentValue) then return end
        local Mat = Enum.Material[Catsaken.Flags.HitboxMaterialValue.CurrentOption[1]]
        local OriginalColor = Hitbox.Color
        while Hitbox.Parent and wait() do
            Hitbox.Material = Mat
            if (OriginalColor.R ~= 1) then -- Hit
                Hitbox.Color = Catsaken.Flags.HitboxHitColor.Color
                Hitbox.Transparency = Catsaken.Flags.HitboxHitTransparency.CurrentValue
            else
                Hitbox.Color = Catsaken.Flags.HitboxColor.Color
                Hitbox.Transparency = Catsaken.Flags.HitboxTransparency.CurrentValue
            end
        end
    end)

    -- editor tab stuff (yes we put it here so the default vals dont get fucked by features)
    do
        EditorTab:CreateSection('Editor')
        EditorTab:CreateLabel('If a value does nothing after changing then it means that value is only used by the server and changing it on client affects nothing')

        local function recursiveget(t, path)
            for key in string.gmatch(path, "[^%.]+") do
                t = rawget(t, key)

                if t == nil then
                    return nil
                end
            end

            return t
        end

        local function recursivecheck(value, t)
            if value == t then
                return true
            end

            for _, child in pairs(t) do
                if type(child) == "table" then
                    if recursivecheck(value, child) then
                        return true
                    end
                end
            end

            return false
        end

        local function recursiveset(t, path, value)
            local keys = {}

            for key in string.gmatch(path, "[^%.]+") do
                table.insert(keys, key)
            end

            local current = t

            for i = 1, #keys - 1 do
                local next = rawget(current, keys[i])

                if type(next) ~= "table" then
                    next = {}
                    rawset(current, keys[i], next)
                end

                current = next
            end

            rawset(current, keys[#keys], value)
        end

        local stats2edit = {
            [{'Sixer', true}] = {
                'PursuitMaxSpeed',
                'PursuitLength',
                'PursuitBaseSpeed'
            },

            [{'Nosferatu', true}] = {
                'AscentFlight.Duration',
            },

            [{'Noli', true}] = {
                'VoidRushChargeLength',
                'VoidRushTurnSpeed',
                'VoidRushInitialTurnMult',
                'VoidRushChargingSpeed',
                'VoidRushDashSpeed',
                'VoidRushInitialTurnDuration'
            },

            [{'JaneDoe'}] = {
                'Crystal.MaxChargeTime',
                'Crystal.ChargeSpeedMult',
                'Crystal.MinChargeTime',
                'Crystal.MaximumHoldTime',
                'Axe.DashSpeed'
            },

            [{'TwoTime'}] = {
                'CrouchRunSpeed',
                'CrouchSpeed',
                'DaggerUncrouchedLungeForce',
                'DaggerLungeForce',
            },

            [{'Guest1337'}] = {
                'ChargingSpeed',
                'ChargingTurnSpeed',
            },

            [{'Veeronica'}] = {
                'Sk8BumpPower',
                'Sk8TurnControl',
                'Sk8TrickStamina',
                'Sk8TrickCooldown',
                'Sk8TrickTurnControl',
                'Sk8TrickPower',
                'Sk8Speed',
                'Sk8TrickGravity',
                'Sk8TrickJump'
            }
        }

        local editedvals = {}
        local name2edit = {}
        local killernames = {}
        local allnames = {}

        local defaultvalues = Env.FORSAKEN_defaultvalues or {}
        Env.FORSAKEN_defaultvalues = defaultvalues

        local editing = 'Sixer'
        local initededitgui
        local selectedkey
        local valueslabel
        local selectkeydropdown
        local curvalue

        local savefolder = 'Catsaken/Editor'
        if not isfolder(savefolder) then
            makefolder(savefolder)
        end
        if not isfolder(savefolder .. '/Configs') then
            makefolder(savefolder .. '/Configs')
        end
        savefolder = savefolder .. '/Configs'

        local function getSaveFiles()
            local files = {}
            for _, file in ipairs(listfiles(savefolder)) do
                table.insert(files, file:match("[^/]+$"))
            end
            table.sort(files)
            return files
        end

        local function getSavePath(name)
            return savefolder .. '/' .. name
        end

        local function deepcopy(t)
            if type(t) ~= 'table' then
                return t
            end

            local copy = {}

            for k, v in pairs(t) do
                if type(v) == 'table' then
                    copy[deepcopy(k)] = deepcopy(v)
                else
                    copy[deepcopy(k)] = v
                end
            end

            return setmetatable(copy, getmetatable(t))
        end

        local function saveChanges(name)
            if not name or name:gsub('%s+', '') == '' then
                return Rayfield:Notify({Title = 'Editor', Content = 'Enter a save name.', Duration = 5})
            end
            name = name:gsub('[\\/:*?"<>|]', '_')
            local success, encoded = pcall(function()
                return GetService('HttpService'):JSONEncode(editedvals)
            end)
            if not success then
                return Rayfield:Notify({Title = 'Editor', Content = 'Failed to encode the changes.', Duration = 5})
            end
            local success2, err = pcall(function()
                writefile(getSavePath(name), encoded)
            end)
            if not success2 then
                return Rayfield:Notify({Title = 'Editor', Content = 'Failed to save: ' .. tostring(err), Duration = 5})
            end
            Rayfield:Notify({Title = 'Editor', Content = 'Saved "' .. name .. '".', Duration = 5})

            if saveDropdown then
                saveDropdown:Refresh(getSaveFiles())
            end
        end

        for data, editables in pairs(stats2edit) do
            local name = data[1]
            if not defaultvalues[name] then
                defaultvalues[name] = {}
            end
            name2edit[name] = editables
            killernames[name] = data[2]
            allnames[name] = true
            for _, v in pairs(editables) do
                local config = require(ForsakenAssets[data[2] and 'Killers' or 'Survivors'][name].Config)
                recursiveset(defaultvalues[name], v, recursiveget(config, v))
            end
        end

        function updateeditgui()
            if not allnames[editing] then
                return
            end

            local valuesstring = 'D = Default\n' .. editing .. ':'

            local config = require(ForsakenAssets[killernames[editing] and 'Killers' or 'Survivors'][editing].Config)

            for _, v in pairs(name2edit[editing]) do
                valuesstring = valuesstring .. '\n' .. v .. ': ' .. tostring(recursiveget(config, v)) .. ' (D=' .. tostring(recursiveget(defaultvalues[editing], v)) .. ')'
            end

            valueslabel:Set(valuesstring)

            if initededitgui then
                selectkeydropdown:Refresh(name2edit[editing])
            end
        end

        local editablenames = {}

        for data in pairs(stats2edit) do
            table.insert(editablenames, data[1])
        end

        EditorTab:CreateDropdown({
            Name = 'Select character',
            Options = editablenames,
            CurrentOption = {'Sixer'},
            Flag = 'SelectedEditCharacter',
            NoSave = true,

            Callback = function(Options)
                editing = Options[1]
                if initededitgui then
                    updateeditgui()
                end
            end
        })

        selectkeydropdown = EditorTab:CreateDropdown({
            Name = 'Select key',
            Options = name2edit[editing] or {},
            CurrentOption = {},
            Flag = 'SelectedEditKey',
            NoSave = true,
            Callback = function(Options)
                selectedkey = Options[1]
                if selectedkey then
                    local value = recursiveget(defaultvalues[editing], selectedkey)
                    curvalue = value
                end
            end
        })

        EditorTab:CreateInput({
            Name = 'Select value',
            CurrentValue = '',
            PlaceholderText = 'Value',
            RemoveTextAfterFocusLost = false,
            Flag = 'SelectedEditValue',
            Callback = function(Text)
                curvalue = tonumber(Text) or Text
            end
        })

        EditorTab:CreateButton({
            Name = 'Update key to value',
            Callback = function()
                if not selectedkey then
                    return Rayfield:Notify({
                        Title = 'Editor',
                        Content = 'Select a key.',
                        Duration = 5
                    })
                end
                if not recursiveget(defaultvalues[editing], selectedkey) then
                    return Rayfield:Notify({Title = 'Editor', Content = 'Select the correct character.', Duration = 5})
                end
                local config = require(ForsakenAssets[killernames[editing] and 'Killers' or 'Survivors'][editing].Config)
                if not editedvals[editing] then
                    editedvals[editing] = {}
                end
                editedvals[editing][selectedkey] = curvalue
                for _, v in getgc(true) do
                    if type(v) == 'table' and recursiveget(v, selectedkey) ~= nil and not recursivecheck(v, defaultvalues) then
                        warn('updated', editing, selectedkey, curvalue)
                        recursiveset(v, selectedkey, curvalue)
                    end
                end

                updateeditgui()
            end
        })
        
        local function resetEditedValues()
            for character, changes in pairs(editedvals) do
                for key in pairs(changes) do
                    local default = recursiveget(defaultvalues[character], key)

                    if default ~= nil then
                        for _, v in getgc(true) do
                            if type(v) == 'table'
                                and recursiveget(v, key) ~= nil
                                and not recursivecheck(v, defaultvalues) then

                                recursiveset(v, key, default)
                            end
                        end
                    end
                end
            end

            -- Clear the tracked changes
            editedvals = {}

            updateeditgui()
        end
        Env.resetEditedValues = resetEditedValues

        EditorTab:CreateButton({
            Name = 'Reset all values',
            Callback = resetEditedValues
        })


        EditorTab:CreateSection('Saves')

        function loadChanges(cfgname)
            if cfgname == '' then return end
            if not isfile(savefolder .. '/' .. cfgname) then warn("no exist") return end
            local success, data = pcall(function()
                return GetService('HttpService'):JSONDecode(readfile(savefolder .. '/' .. cfgname))
            end)
            if success then
                resetEditedValues()
                editedvals = data
                for _, changes in pairs(editedvals) do
                    for _, v in getgc(true) do
                        for key, value in pairs(changes) do
                            if type(v) == 'table' and recursiveget(v, key) ~= nil and not recursivecheck(v, defaultvalues) then
                                recursiveset(v, key, value)
                            end
                        end
                    end
                end
            else
                warn("no read json")
            end
            updateeditgui()
        end

        local ToLoad = ''
        local saveDropdown = EditorTab:CreateDropdown({
            Name = 'Load save',
            Options = getSaveFiles(),
            CurrentOption = {},
            Flag = 'EditorLoadSave',
            NoSave = true,
            Callback = function(Options)
                if Options[1] then
                    ToLoad = Options[1]
                end
            end
        })

        EditorTab:CreateButton({
            Name = 'Load selected',
            Callback = function()
                loadChanges(ToLoad)
            end
        })

        EditorTab:CreateButton({
            Name = 'Delete selected',
            Callback = function()
                local path = savefolder .. '/' .. ToLoad
                local hasfile = isfile(path)
                if hasfile then
                    pcall(delfile, path)
                    Rayfield:Notify({Title = 'Editor', Content = '"' .. ToLoad .. '" has been deleted.', Duration = 5})
                else
                    Rayfield:Notify({Title = 'Editor', Content = '"' .. ToLoad .. '" doesn\'t exist.', Duration = 5})
                end
            end
        })

        EditorTab:CreateInput({
            Name = 'Save name',
            PlaceholderText = 'Enter a name',
            RemoveTextAfterFocusLost = false,
            Flag = 'EditorSaveName',
            DontSave = true
        })

        EditorTab:CreateButton({
            Name = 'Save',
            Callback = function()
                saveChanges(Catsaken.Flags.EditorSaveName.CurrentValue)
            end
        })

        EditorTab:CreateButton({
            Name = 'Refresh saves',
            Callback = function()
                saveDropdown:Refresh(getSaveFiles())
            end
        })

        EditorTab:CreateButton({
            Name = 'Set auto-load',
            Callback = function()
                local selected = Catsaken.Flags.EditorLoadSave.CurrentOption
                if not selected or not selected[1] then
                    return Rayfield:Notify({Title = 'Editor', Content = 'Select a save first.', Duration = 5})
                end
                local name = selected[1]
                local success, err = pcall(function()
                    writefile('Catsaken/editorautoload.txt', name)
                end)
                if not success then
                    return Rayfield:Notify({Title = 'Editor', Content = 'Failed to set auto-load: ' .. tostring(err), Duration = 5})
                end
                Rayfield:Notify({Title = 'Editor', Content = '"' .. name .. '" is now set to auto-load.', Duration = 5})
            end
        })

        EditorTab:CreateButton({
            Name = 'Remove current auto-load',
            Callback = function()
                local name = isfile('Catsaken/editorautoload.txt') and readfile('Catsaken/editorautoload.txt')
                if name then
                    pcall(delfile, 'Catsaken/editorautoload.txt')
                    Rayfield:Notify({Title = 'Editor', Content = '"' .. name .. '" is removed from auto-load.', Duration = 5})
                else
                    Rayfield:Notify({Title = 'Editor', Content = 'There is no auto-load.', Duration = 5})
                end
            end
        })

        EditorTab:CreateSection('Values')
        valueslabel = EditorTab:CreateLabel('')
        initededitgui = true
        updateeditgui()
        task.defer(function()
            local selected = isfile('Catsaken/editorautoload.txt') and readfile('Catsaken/editorautoload.txt')
            if selected then
                loadChanges(selected)
            end
        end)
    end

    CharacterTab:CreateSection('Global')

    CharacterTab:CreateLabel('Kick warning for all noclip features!, if you get stuck you will probably get kicked')

    CharacterTab:CreateToggle({
        Name = 'Disable directional speed',
        CurrentValue = false,
        Flag = 'DisableDirectionalSpeed',
        Callback = function(Callback)
            setthreadidentity(2)
            if (Callback) then
                DirectionalSpeed:Destroy()
            else
                DirectionalSpeed:Start()
            end
        end
    })

    CharacterTab:CreateToggle({
        Name = 'Disable directional movement',
        CurrentValue = false,
        Flag = 'DisableDirectionalMovement',
        Callback = function(Callback)
            if LocalPlayer.Character then
                LocalPlayer.Character:SetAttribute('DirectionalMovementDisabled', Callback)
            end
        end
    })

    if _G.UNLOCK_AC_DISABLER then
        local function getroot()
            local s, r = pcall(function()
                local root = LocalPlayer.Character.HumanoidRootPart
                return root
            end)
            if s then return r else return nil end
        end

        local function acStop()
            RunService:UnbindFromRenderStep('AnticheatDisabler')
            pcall(function() LocalPlayer.Character.HumanoidRootPart.Anchored = false end)
        end

        CharacterTab:CreateToggle({
            Name = 'Anticheat disabler (Read tooltip)',
            CurrentValue = false,
            Flag = 'DisableAnticheat',
            Callback = function(Callback)
                acStop()
                if not Callback then return end
                task.spawn(function()
                    while RunService.Heartbeat:Wait() and Catsaken.Flags.DisableAnticheat.CurrentValue do
                        local co = coroutine.running()
                        local r = getroot()
                        if r then
                            r.Anchored = true
                            RunService:BindToRenderStep('AnticheatDisabler', Enum.RenderPriority.First.Value, function()
                                RunService:UnbindFromRenderStep('AnticheatDisabler')
                                r.Anchored = false
                                RunService.PostSimulation:Wait()
                                task.spawn(co)
                            end)
                            coroutine.yield()
                        end
                    end
                end)
            end,
            ToolTip = '1. BREAKS picking up items, doing generators, and projectile abilities and ONLY prevents movement kicks (fly/speed/noclip)'
        })
    end

    CharacterTab:CreateToggle({
        Name = 'Speed boost',
        CurrentValue = false,
        Flag = 'SmallSpeedBoost',
        Callback = function(State)
            if State then
                RenderStepped.add('SpeedBoost', (function(deltatime, Char) 
                    local Hum = Char and Char:FindFirstChild('HumanoidRootPart') and Char:FindFirstChild('Humanoid')
                    if (Forsaken.GameState == 1 and Hum and Char.HumanoidRootPart.Velocity.Magnitude > 1) then
                        Char:TranslateBy(Hum.MoveDirection * (Catsaken.Flags.SpeedBoostPercent and (Catsaken.Flags.SpeedBoostPercent.CurrentValue/10) or 7) * deltatime)
                    end
                end))
            else
                RenderStepped.disconnect('SpeedBoost')
            end
        end
    })

    CharacterTab:CreateSlider({
        Name = '└── Percent',
        Range = {10, 70},
        Increment = 1,
        Suffix = '%',
        CurrentValue = 70,
        Flag = 'SpeedBoostPercent',
        Callback = NULL
    })

    CharacterTab:CreateSection('Sixer', 'Left')

    local cachedParts = {}
    function EnableNoclip()
        if LocalPlayer.Character then
            for _, v in pairs(LocalPlayer.Character:GetChildren()) do
                if v:IsA("BasePart") then
                    cachedParts[v] = v
                    v.CanCollide = false
                end
            end
        end
    end

    function DisableNoclip()
        for _, v in pairs(cachedParts) do
            v.CanCollide = true
        end
    end

    CharacterTab:CreateToggle({
        Name = 'Demonic pursuit noclip',
        CurrentValue = false,
        Flag = 'DemonicPursuitNoclip',
        Callback = NULL
    })

    CharacterTab:CreateToggle({
        Name = 'Demonic pursuit anti-crash',
        CurrentValue = false,
        Flag = 'DemonicPursuitAntiCrash',
        Callback = NULL
    })

    CharacterTab:CreateToggle({
        Name = 'Infinite hitbox trail',
        CurrentValue = false,
        Flag = 'DemonicPursuitHitboxTrail',
        Callback = NULL,
        ToolTip = 'For demonic pursuit, use and you will walk around with hitboxes forever until you hit someone'
    })

    CharacterTab:CreateSection('Noli', 'Left')

    CharacterTab:CreateToggle({
        Name = 'Void rush noclip',
        CurrentValue = false,
        Flag = 'VoidRushNoclip',
        Callback = NULL
    })

    CharacterTab:CreateToggle({
        Name = 'Void rush anti-crash',
        CurrentValue = false,
        Flag = 'VoidRushAntiCrash',
        Callback = NULL
    })

    do
        local rInitialTurnDur = NoliConfig.VoidRushInitialTurnDuration
        local rInitialTurnMult = NoliConfig.VoidRushInitialTurnMult
        CharacterTab:CreateToggle({
            Name = 'Void rush control',
            CurrentValue = false,
            Flag = 'VoidRushControl',
            Callback = function(Bool,is)
                if (Bool) then
                    for i, v in getgc(true) do
                        if type(v) == 'table' and rawget(v, 'VoidRushInitialTurnDuration') then
                            rawset(v, 'VoidRushInitialTurnDuration', 9999)
                            rawset(v, 'VoidRushInitialTurnMult', 9999)
                        end
                    end
                else
                    for i, v in getgc(true) do
                        if type(v) == 'table' and rawget(v, 'VoidRushInitialTurnDuration') then
                            rawset(v, 'VoidRushInitialTurnDuration', rInitialTurnDur)
                            rawset(v, 'VoidRushInitialTurnMult', rInitialTurnMult)
                        end
                    end
                end
            end
        })

        CharacterTab:CreateToggle({
            Name = 'Auto detonate nova',
            CurrentValue = false,
            Flag = 'AutoNova',
            Callback = NULL,
            ToolTip = 'Auto detonate void star when a player is in the explosion radius'
        })
    end
--[[ accidentally left in as placeholder for future update
    CharacterTab:CreateToggle({
        Name = 'Void rush pilot',
        CurrentValue = false,
        Flag = 'VoidRushPilot',
        Callback = NULL
    })
]]
    CharacterTab:CreateSection('Guest 1337', 'Right')

    CharacterTab:CreateToggle({
        Name = 'Charge anti-crash',
        CurrentValue = false,
        Flag = 'ChargeAntiCrash',
        Callback = NULL
    })

    do
        local rTurnSpeed = GuestConfig.ChargingTurnSpeed
        CharacterTab:CreateToggle({
            Name = 'Charge turn control',
            CurrentValue = false,
            Flag = 'ChargeControl',
            Callback = function(Bool,is)
                if (Bool) then
                    for i, v in getgc(true) do
                        if type(v) == 'table' and rawget(v, 'ChargingTurnSpeed') then
                            rawset(v, 'ChargingTurnSpeed', 9999)
                        end
                    end
                else
                    for i, v in getgc(true) do
                        if type(v) == 'table' and rawget(v, 'ChargingTurnSpeed') then
                            rawset(v, 'ChargingTurnSpeed', rTurnSpeed)
                        end
                    end
                end
            end
        })
    end

    CharacterTab:CreateToggle({
        Name = 'Charge pilot',
        CurrentValue = false,
        Flag = 'Gen1337StopsDoingGeneratorsAndGetsInTheCockpit',
        Callback = NULL,
        ToolTip = 'Lets you fly when using the charge ability'
    })

    CharacterTab:CreateToggle({
        Name = 'Charge noclip',
        CurrentValue = false,
        Flag = 'GuestNoclip',
        Callback = NULL
    })

    CharacterTab:CreateToggle({
        Name = 'Change punch distance',
        CurrentValue = false,
        Flag = 'SuperPunch',
        Callback = NULL
    })

    CharacterTab:CreateSlider({
        Name = '└── Power',
        Range = {5, 40},
        Increment = 1,
        Suffix = '',
        CurrentValue = 20,
        Flag = 'SuperPunchPower',
        Callback = NULL
    })

    CharacterTab:CreateSection('Nosferatu', 'Left')

    do
        local rFlightDur = NosConfig.AscentFlight.Duration
        CharacterTab:CreateToggle({
            Name = 'Infinite flight duration',
            CurrentValue = false,
            Flag = 'InfiniteNosFly',
            Callback = function(Bool,is)
                if (Bool) then
                    for i, v in getgc(true) do
                        if type(v) == 'table' and rawget(v, 'AscentFlight') then
                            rawset(rawget(v, 'AscentFlight'), 'Duration', math.huge)
                        end
                    end
                else
                    for i, v in getgc(true) do
                        if type(v) == 'table' and rawget(v, 'AscentFlight') then
                            rawset(rawget(v, 'AscentFlight'), 'Duration', rFlightDur)
                        end
                    end
                end
            end
        })
        CharacterTab:CreateToggle({
            Name = 'Infinite hitbox trail',
            CurrentValue = false,
            Flag = 'NosHitboxTrail',
            Callback = NULL,
            ToolTip = 'After diving with the ascent ability, you will walk with hitboxes forever until you hit somebody (Essentially the same as the one for sixer)'
        })
    end

    CharacterTab:CreateSection('c00lkidd', 'Left')

    CharacterTab:CreateToggle({
        Name = 'Walkspeed override pilot',
        CurrentValue = false,
        Flag = 'FlyOverride',
        Callback = NULL,
        ToolTip = 'Lets you fly when using walkspeed override'
    })

    CharacterTab:CreateToggle({
        Name = 'Walkspeed override noclip',
        CurrentValue = false,
        Flag = 'NoclipOverride',
        Callback = NULL
    })

    CharacterTab:CreateToggle({
        Name = 'Walkspeed override TP hit',
        CurrentValue = false,
        Flag = 'OverrideAutoHit',
        Callback = NULL
    })

    CharacterTab:CreateDropdown({
        Name = '└── Target',
        Options = {'Facing', 'Nearest', 'Lowest HP'},
        CurrentOption = {'Facing'},
        MultipleOptions = false,
        Flag = 'OverrideAutoHitMode',
        Callback = NULL
    })

    if _G.UNLOCK_AZURE_FEATUREZ then
        CharacterTab:CreateSection('Azure', 'Left')
        CharacterTab:CreateToggle({
            Name = 'Azure tentacles exploit',
            CurrentValue = false,
            Flag = 'AzureTentacleKick',
            Callback = NULL,
            ToolTip = 'Can either destroy the player\'s character making them unable to play for the whole round and counting them as dead, or kicks them in rare cases'
        })
        CharacterTab:CreateSlider({
            Name = 'Throw velocity',
            Range = {1, 20},
            Increment = 0.1,
            Suffix = 'x',
            CurrentValue = 1,
            Flag = 'AzureThrowVelocity',
            Callback = NULL,
            ToolTip = 'Changes how far your throw goes, 1x = Disabled'
        })
    end

    CharacterTab:CreateSection('Jane Doe', 'Right')

    do
        local rMNCT = JaneDoeConfig.Crystal.MinChargeTime
        local rMXCT = JaneDoeConfig.Crystal.MaxChargeTime
        CharacterTab:CreateToggle({
            Name = 'Instant crystal charge',
            CurrentValue = false,
            Flag = 'JaneDoeInstantCharge',
            Callback = function(Bool)
                if (Bool) then
                    for i, v in getgc(true) do
                        if type(v) == 'table' and rawget(v, 'Crystal') and typeof(v.Crystal) == 'table' then
                            rawset(rawget(v, 'Crystal'), 'MinChargeTime', 0)
                            rawset(rawget(v, 'Crystal'), 'MaxChargeTime', 0.1)
                        end
                    end
                else
                    for i, v in getgc(true) do
                        if type(v) == 'table' and rawget(v, 'Crystal') and typeof(v.Crystal) == 'table' then
                            rawset(rawget(v, 'Crystal'), 'MinChargeTime', rMNCT)
                            rawset(rawget(v, 'Crystal'), 'MaxChargeTime', rMXCT)
                        end
                    end
                end
            end
        })
    end

    do
        local rHoldTime = JaneDoeConfig.Crystal.MaximumHoldTime
        CharacterTab:CreateToggle({
            Name = 'Infinite crystal hold time',
            CurrentValue = false,
            Flag = 'JaneDoeInfHold',
            Callback = function(Bool)
                if (Bool) then
                    for i, v in getgc(true) do
                        if type(v) == 'table' and rawget(v, 'Crystal') and typeof(v.Crystal) == 'table' then
                            rawset(rawget(v, 'Crystal'), 'MaximumHoldTime', math.huge)
                        end
                    end
                else
                    for i, v in getgc(true) do
                        if type(v) == 'table' and rawget(v, 'Crystal') and typeof(v.Crystal) == 'table' then
                            rawset(rawget(v, 'Crystal'), 'MaximumHoldTime', rHoldTime)
                        end
                    end
                end
            end
        })
    end

    CharacterTab:CreateSection('007n7', 'Right')

    function getN7player()
        local Target = Catsaken.Flags['007n7CloneFollowTarget'].CurrentOption[1]
        if Target == "Yourself" then
            return LocalPlayer.Character
        end

        if Target == "Killer" then
            return Forsaken.MainKiller
        end

        if Target == "Nearest survivor" then
            local character = LocalPlayer.Character
            if not character or not character:FindFirstChild("HumanoidRootPart") then
                return nil
            end
            local position = character.HumanoidRootPart.Position
            local huge = math.huge
            local v8 = nil

            for _, v9 in ipairs(Forsaken.Survivors) do
                if v9 ~= character then
                    local magnitude = (v9.HumanoidRootPart.Position - position).Magnitude

                    if magnitude < huge then
                        huge = magnitude
                        v8 = v9
                    end
                end
            end

            return v8
        end

        if Target == "Lowest health" then
            local huge = math.huge
            local v11 = nil

            for _, v12 in ipairs(Forsaken.Survivors) do
                local health = v12.Humanoid.Health

                if health < huge then
                    huge = health
                    v11 = v12
                end
            end

            return v11
        end

        print('no target, fallback to lplr')
        return LocalPlayer.Character
    end

    function calcN7position(plr,clone)
        local root = plr and plr:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local asmlinearvelocity = root.AssemblyLinearVelocity
        local unit = asmlinearvelocity.Magnitude > 1 and asmlinearvelocity.Unit or root.CFrame.LookVector
        local n = root.Position + asmlinearvelocity * Catsaken.Flags['007n7CloneFollowPrediction'].CurrentValue / 100
        local distance = Catsaken.Flags['007n7CloneFollowDistance'].CurrentValue
        local now = tick()
        local Behavior = Catsaken.Flags['007n7CloneFollowMode'].CurrentOption[1]
        if Behavior == 'Normal' then
            return n
        end

        if Behavior == 'Front' then
            return n + unit * distance
        end

        if Behavior == 'Back' then
            return n - unit * distance
        end

        if Behavior == 'Orbit' then
            return n + Vector3.new(math.sin(now * 4) * distance, 0, math.cos(now * 4) * distance)
        end

        if Behavior == 'Strafe' then
            return n + unit * distance + root.CFrame.RightVector * math.sin(now * 6) * distance / 1.5
        end

        if Behavior == 'Run away' then
            local lroot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
            if not lroot then return n end
            return lroot.Position + lroot.CFrame.LookVector * distance * 1.5
        end

        return n
    end

    CharacterTab:CreateToggle({
        Name = 'Clone follow/bodyblock',
        CurrentValue = false,
        Flag = '007n7CloneFollow',
        ToolTip = 'Must set "inject" ability to "cursor"',
        Callback = NULL
    })

    CharacterTab:CreateDropdown({
        Name = '└── Mode',
        Options = {'Normal', 'Orbit', 'Front', 'Back', 'Run away', 'Strafe'},
        CurrentOption = {'Front'},
        MultipleOptions = false,
        Flag = '007n7CloneFollowMode',
        Callback = NULL
    })

    CharacterTab:CreateDropdown({
        Name = '└── Target',
        Options = {'Killer', 'Nearest survivor', 'Lowest health', 'Yourself'},
        CurrentOption = {'Killer'},
        MultipleOptions = false,
        Flag = '007n7CloneFollowTarget',
        Callback = NULL
    })

    CharacterTab:CreateSlider({
        Name = '└── Prediction',
        Range = {0, 30},
        Increment = 1,
        Suffix = '',
        CurrentValue = 15,
        Flag = '007n7CloneFollowPrediction',
        Callback = NULL
    })

    CharacterTab:CreateSlider({
        Name = '└── Distance',
        Range = {0, 14},
        Increment = 1,
        Suffix = '',
        CurrentValue = 6,
        Flag = '007n7CloneFollowDistance',
        Callback = NULL
    })

    do
        local startedc00lgui = 9e9
        local detectedc00lgui = false
        local droptemplate = ReplicatedStorage.Systems.Player.UI.CustomBackpack.HotbarItemContainer.DropButton
        local iscancelling = false
        local function Cancelc00lgui(b)
            if iscancelling then return warn('Cancelc00lgui: already cancelling') end
            iscancelling = true
            local LastPos
            startedc00lgui = tick()
            detectedc00lgui = false
            local Conn; 
            local function disconnect()
                iscancelling = false
                Conn:Disconnect()
            end
            Conn = RunService.Heartbeat:Connect(function()
                local char = LocalPlayer.Character
                local root = char and char:FindFirstChild('Humanoid') and char:FindFirstChild('HumanoidRootPart')
                if not root or char.Humanoid.Health <= 0 then
                    return disconnect(), warn('Cancelc00lgui: died while doing troll gui')
                end
                if not detectedc00lgui then
                    if char:FindFirstChild('c00lgui') then
                        detectedc00lgui = true
                        if b then
                            xpcall(function() TemporaryUI:WaitForChild('ProgressBar'):Destroy() end, function() warn('Cancelc00lgui: fail to delete progress bar') end)
                            xpcall(function() Env.c00lguiAnimationTrack:Stop() end, function() warn('Cancelc00lgui: fail to stop c00lgui animation') end)
                            xpcall(function() char.SpeedMultipliers.c00lgui:Destroy() end, function() warn('Cancelc00lgui: fail to stop c00lgui slowdown') end)
                            SprintModule.CanSprint = true
                            Rayfield:Notify({Title = b, Content = 'c00lgui cancelled', Duration = 4})
                        end
                        print('Cancelc00lgui: c00lgui ability detected')
                    else
                        if tick() - startedc00lgui >= 1 then
                            return disconnect(), warn('Cancelc00lgui: c00lgui never appeared; aborting troll gui')
                        end
                        return
                    end
                end
                if not LastPos then
                    LastPos = root.CFrame
                end
                if (root.Position - LastPos.Position).magnitude >= 40 then
                    print('Cancelc00lgui: c00lgui teleport detected')
                    root.CFrame = LastPos
                    return disconnect()
                end
                if tick() - startedc00lgui >= 6.5 then
                    warn('Cancelc00lgui: well thats not normal')
                    return disconnect()
                end
                RunService.RenderStepped:Wait()
                LastPos = root.CFrame
            end)
        end
        local TrollGui
        local TrollGuiPress
        local DropButton
        local DropButtonPress
        local RecreateGuiConnection
        local RecreateDropConnection
        local function DisableAll()
            if TrollGui then
                TrollGui = TrollGui:Destroy()
            end
            if TrollGuiPress then
                TrollGuiPress = TrollGuiPress:Disconnect()
            end
        end
        local function DisableAll_2()
            if DropButton then
                DropButton = DropButton:Destroy()
            end
            if DropButtonPress then
                DropButtonPress = DropButtonPress:Disconnect()
            end
        end
        local function CreateTrollGui()
            local char = LocalPlayer.Character
            if not char or char.Name ~= '007n7' or char.Parent ~= Survivors then return end
            local oldAC = PlayerGui.MainUI:WaitForChild('AbilityContainer', 3)
            if not oldAC then
                return warn('CreateTrollGui: ability container is nil')
            end
            local c00lgui = oldAC:WaitForChild('c00lgui', 3)
            if not c00lgui then
                return warn('CreateTrollGui: c00lgui doesnt exist in abilities')
            end
            local troll = c00lgui:Clone()
            troll.Name = 'tr0llgui'
            troll.AbilityName.Text = 'tr0llgui'
            troll.KeybindName:Destroy()
            troll.Parent = c00lgui.Parent
            TrollGui = troll
            TrollGuiPress = troll.MouseButton1Click:Connect(function()
                if not HasAbilityReady('c00lgui') then warn('CreateTrollGui: you aint supposed to click that yet') return end
                NetworkModule:FireServerConnection('UseActorAbility', 'REMOTE_EVENT', 'c00lgui')
                Cancelc00lgui()
            end)
            task.spawn(function()
                while c00lgui.Parent and TrollGui and troll.Parent do
                    if TrollGui:FindFirstChild('DropButton') then
                        TrollGui.DropButton:Destroy()
                    end
                    troll.CooldownTime.Text = c00lgui.CooldownTime.Text
                    troll.Clipping.Size = c00lgui.Clipping.Size
                    troll.Clipping.Top.Size = c00lgui.Clipping.Top.Size
                    wait()
                end
                DisableAll()
            end)
        end
        local function CreateCancelGui()
            local char = LocalPlayer.Character
            if not char or char.Name ~= '007n7' or char.Parent ~= Survivors then return end
            local oldAC = PlayerGui.MainUI:WaitForChild('AbilityContainer', 3)
            if not oldAC then
                return warn('CreateCancelGui: ability container is nil')
            end
            local c00lgui = oldAC:WaitForChild('c00lgui', 3)
            if not c00lgui then
                return warn('CreateCancelGui: c00lgui doesnt exist in abilities')
            end
            local drop = droptemplate:Clone()
            drop.Parent = c00lgui
            DropButton = drop
            DropButtonPress = drop.MouseButton1Click:Connect(function()
                if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild('c00lgui') then
                    return warn('CreateCancelGui: there is literally no reason to press the button')
                end
                Cancelc00lgui('Catsaken')
            end)
        end
        CharacterTab:CreateToggle({
            Name = 'Troll c00lgui',
            CurrentValue = false,
            Flag = '007n7TrollGui',
            Callback = function(State)
                if State then
                    CreateTrollGui()
                    RecreateGuiConnection = LocalPlayer.CharacterAdded:Connect(function(char)
                        if char.Name == '007n7' and char.Parent == Survivors then
                            local newAC
                            repeat
                                newAC = PlayerGui.MainUI:FindFirstChild('AbilityContainer')
                                wait()
                            until (newAC and newAC.Parent and not newAC:FindFirstChild('tr0llgui')) or not char.Parent
                            if not char.Parent then return end
                            print('recreating troll gui')
                            CreateTrollGui()
                        end
                    end)
                else
                    DisableAll()
                    if RecreateGuiConnection then
                        RecreateGuiConnection = RecreateGuiConnection:Disconnect()
                    end
                end
            end,
            ToolTip = 'Will not actually teleport you after c00lgui is finished loading\n\nNOTE: there will be a really short teleportation other players see (for like 100ms) when the c00lgui teleport happens for real'
        })
        CharacterTab:CreateToggle({
            Name = 'Cancellable c00lgui',
            CurrentValue = false,
            Flag = 'c00lguiCancelButton',
            Callback = function(State)
                if State then
                    CreateCancelGui()
                    RecreateDropConnection = LocalPlayer.CharacterAdded:Connect(function(char)
                        if char.Name == '007n7' and char.Parent == Survivors then
                            local newAC
                            repeat
                                newAC = PlayerGui.MainUI:FindFirstChild('AbilityContainer')
                                wait()
                            until (newAC and newAC.Parent and newAC:FindFirstChild('c00lgui') and not newAC.c00lgui:FindFirstChild('DropButton')) or not char.Parent
                            if not char.Parent then return end
                            print('recreating cancel button')
                            CreateCancelGui()
                        end
                    end)
                else
                    DisableAll_2()
                    if RecreateDropConnection then
                        RecreateDropConnection = RecreateDropConnection:Disconnect()
                    end
                end
            end,
            ToolTip = 'Adds a cancel button to your c00lgui\n\nNOTE: there will be a really short teleportation other players see (for like 100ms) when the c00lgui teleport happens for real'
        })
    end

    CharacterTab:CreateSection('Veeronica', 'Right')

    function VerronicaIsSkating()
        if (Forsaken.GameState ~= 1) then return false end
        if (LocalPlayer.Character.Name ~= 'Veeronica') then return false end
        if (not VeeronicaBehavior:FindFirstChild('Highlight')) then return false end
        if (VeeronicaBehavior.Highlight.Adornee ~= LocalPlayer.Character) then return false end
        return true
    end

    CharacterTab:CreateToggle({
        Name = 'Sk8 auto trick',  
        CurrentValue = false,
        Flag = 'AutoTrick',
        Callback = function(Callback)
            if Callback then
                while wait() and Catsaken.Flags.AutoTrick.CurrentValue do
                    if (VerronicaIsSkating()) then
                        if IsMobile then
                            firesignal(PlayerGui.MainUI.SprintingButton.MouseButton1Down)
                        else
                            PressKeycode(Enum.KeyCode.Space)
                        end
                    end
                end
            end
        end
    })

    do
        local rTurnControl = VeeronicaConfig.Sk8TurnControl
        CharacterTab:CreateToggle({
            Name = 'Sk8 turn control',
            CurrentValue = false,
            Flag = 'SkateTurningControl',
            Callback = function(Bool,is)
                if (Bool) then
                    for i, v in getgc(true) do
                        if type(v) == 'table' and rawget(v, 'Sk8TurnControl') then
                            rawset(v, 'Sk8TurnControl', 10)
                        end
                    end
                else
                    for i, v in getgc(true) do
                        if type(v) == 'table' and rawget(v, 'Sk8TurnControl') then
                            rawset(v, 'Sk8TurnControl', rTurnControl)
                        end
                    end
                end
            end
        })
        CharacterTab:CreateToggle({
            Name = 'Sk8 anti-crash',
            CurrentValue = false,
            Flag = 'Sk8AntiCrash',
            Callback = NULL,
            ToolTip = 'Can be blatant if used incorrectly'
        })
        CharacterTab:CreateToggle({
            Name = 'Sk8 forever',
            CurrentValue = false,
            Flag = 'Sk8Forever',
            Callback = NULL,
            ToolTip = 'Lets you skate even when you are out of stamina'
        })
        CharacterTab:CreateToggle({
            Name = 'Sk8 trick anywhere',
            CurrentValue = false,
            Flag = 'Sk8TrickAnywhere',
            Callback = NULL,
            ToolTip = 'Allows you to do a trick anywhere'
        })
        CharacterTab:CreateToggle({
            Name = 'Sk8 autofarm',
            CurrentValue = false,
            Flag = 'Sk8Autofarm',
            Callback = NULL
        })
        CharacterTab:CreateToggle({
            Name = 'Sk8 movement control',
            CurrentValue = false,
            Flag = 'Sk8Freewalk',
            Callback = NULL,
            ToolTip = 'Allow to move start/stop moving while using skate'
        })
    end

    CharacterTab:CreateSection('Dusekkar', 'Right')

    CharacterTab:CreateToggle({
        Name = 'Anti protection break',
        CurrentValue = false,
        Flag = 'ProtectionBreak',
        Callback = NULL
    })

    CharacterTab:CreateToggle({
        Name = 'Use protection through walls',
        CurrentValue = false,
        Flag = 'ProtectionBreakWall',
        Callback = NULL
    })

    do
        local rMaxDist = DusekkarConfig.SpawnProtectionEffectMaxDistance
        CharacterTab:CreateToggle({
            Name = 'Unlimited protect range',
            Callback = function(Bool)
                if (Bool) then
                    for i, v in getgc(true) do
                        if type(v) == 'table' and rawget(v, 'SpawnProtectionEffectMaxDistance') then
                            rawset(v, 'SpawnProtectionEffectMaxDistance', math.huge)
                        end
                    end
                else
                    for i, v in getgc(true) do
                        if type(v) == 'table' and rawget(v, 'ChargingTurnSpeed') then
                            rawset(v, 'SpawnProtectionEffectMaxDistance', rMaxDist)
                        end
                    end
                end
            end,
            CurrentValue = false,
            Flag = 'InfiniteProtectDistance'
        })
    end

    CharacterTab:CreateSection('Shedletsky', 'Right')

    CharacterTab:CreateToggle({
        Name = 'Auto slash 360',
        CurrentValue = false,
        Flag = 'Shed360',
        Callback = function(C)
            if C and Catsaken.Flags.ShedLunge.CurrentValue then
                Rayfield:Notify({Title = 'Auto slash 360', Content = 'Slash lunge is enabled, this feature will not do anything.'})
            end
        end,
        ToolTip = 'Could be blatant in some cases, user discretion is advised'
    })

    CharacterTab:CreateSlider({
        Name = '└── 360 duration',
        Range = {100, 400},
        Increment = 10,
        Suffix = 'ms',
        CurrentValue = 200,
        Flag = 'Shed360Duration',
        Callback = NULL
    })

    CharacterTab:CreateSlider({
        Name = '└── 360 delay',
        Range = {100, 700},
        Increment = 10,
        Suffix = 'ms',
        CurrentValue = 500,
        Flag = 'Shed360Wait',
        Callback = NULL,
        ToolTip = 'Time to wait before doing the 360\nForsaken default windup = 0.55s (500ms)'
    })

    CharacterTab:CreateToggle({
        Name = 'Slash lunge',
        CurrentValue = false,
        Flag = 'ShedLunge',
        Callback = function(C)
            if C and Catsaken.Flags.Shed360.CurrentValue then
                Rayfield:Notify({Title = 'Slash lunge', Content = '360 is enabled, this feature will make it disabled.'})
            end
        end
    })

    CharacterTab:CreateSlider({
        Name = '└── Power',
        Range = {5, 40},
        Increment = 1,
        Suffix = '',
        CurrentValue = 20,
        Flag = 'ShedLungePower',
        Callback = NULL
    })

    CharacterTab:CreateSection('Two Time', 'Right')

    CharacterTab:CreateToggle({
        Name = 'Auto backstab',
        CurrentValue = false,
        Flag = 'AutoBackstab',
        Callback = NULL
    })

    CharacterTab:CreateToggle({
        Name = 'Glidestab helper',
        CurrentValue = false,
        Flag = 'GlidestabHelper',
        Callback = NULL,
        ToolTip = 'Automatically aims at killer back when in range after lunging'
    })

    CharacterTab:CreateSlider({
        Name = 'Lunge hitbox distance multi',
        Range = {1, 4.5},
        Increment = 0.1,
        Suffix = 'x',
        CurrentValue = 1,
        Flag = 'DaggerLungeMul',
        Callback = NULL,
        ToolTip = 'Increases the distance of your dagger to hit.\n1x = Disabled'
    })

    CharacterTab:CreateSlider({
        Name = 'Crouch hitbox distance multi',
        Range = {1, 2},
        Increment = 0.1,
        Suffix = 'x',
        CurrentValue = 1,
        Flag = 'DaggerCrouchLungeMul',
        Callback = NULL,
        ToolTip = 'Same thing as lunge hitbox distance multi, just applies only when crouched'
    })

    CharacterTab:CreateToggle({
        Name = 'Backstab exploit',
        CurrentValue = false,
        Flag = 'BackstabExploit',
        Callback = NULL,
    })

    local AttributeTrackers = {}
    function TrackAttributes(Character)
        if not Character then return end
        local pursuitstatetrack = Character:GetAttributeChangedSignal('PursuitState'):Connect(function()
            if (Character:GetAttribute('PursuitState') == 'Dashing') then
                Forsaken.PursuitTracker = tick()
                if (IsKiller() and Catsaken.Flags.DemonicPursuitNoclip.CurrentValue) then
                    EnableNoclip()
                    repeat wait() until not LocalPlayer.Character or LocalPlayer.Character:GetAttribute('PursuitState') ~= 'Dashing' or not IsKiller()
                    DisableNoclip()
                end
            end
        end)
        local voidrushstatetrack = Character:GetAttributeChangedSignal('VoidRushState'):Connect(function()
            if (Character:GetAttribute('VoidRushState') == 'Dashing') then
                Forsaken.VoidRushTracker = tick()
                task.spawn(function()
                    while (LocalPlayer.Character:GetAttribute('VoidRushState') == 'Dashing' and wait()) do
                        if (IsKiller() and AimbotValues['Void Rush']) then
                            local closest = GetClosestSurvivor(Catsaken.Flags.VoidRushThreshold.CurrentValue)
                            if closest then
                                StartAimbotting(closest, function()
                                    return IsKiller() and LocalPlayer.Character:GetAttribute('VoidRushState') == 'Dashing'
                                end, nil, nil, true)
                            end
                            StartAimbotting()
                        end
                    end
                end)
                if (IsKiller() and Catsaken.Flags.VoidRushNoclip.CurrentValue) then
                    EnableNoclip()
                    repeat wait() until not LocalPlayer.Character or LocalPlayer.Character:GetAttribute('VoidRushState') ~= 'Dashing' or not IsKiller()
                    DisableNoclip()
                end
            end
        end)
        local dmdtracker = Character:GetAttributeChangedSignal('DirectionalMovementDisabled'):Connect(function()
            if Catsaken.Flags.DisableDirectionalMovement.CurrentValue then
                Character:SetAttribute('DirectionalMovementDisabled', true)
            end
        end)
        if Catsaken.Flags.DisableDirectionalMovement.CurrentValue then
            Character:SetAttribute('DirectionalMovementDisabled', true)
        end
        local footstepstracker = Character:GetAttributeChangedSignal('FootstepsMuted'):Connect(function()
            if Catsaken.Flags.AntiFootsteps.CurrentValue then
                Character:SetAttribute('FootstepsMuted', true)
            end
        end)
        if Catsaken.Flags.AntiFootsteps.CurrentValue then
            Character:SetAttribute('FootstepsMuted', true)
        end
        local fallslowtracker = Character:GetAttributeChangedSignal('NoFallSlow'):Connect(function()
            if Catsaken.Flags.AntiSlowOnLanding.CurrentValue then
                Character:SetAttribute('NoFallSlow', true)
            end
        end)
        if Catsaken.Flags.AntiSlowOnLanding.CurrentValue then
            Character:SetAttribute('NoFallSlow', true)
        end
        local conn
        local hrp = Character:WaitForChild('HumanoidRootPart', 7)
        local hum = Character:WaitForChild('Humanoid', 7)
        assert(hrp, 'TrackAttributes: no root')
        assert(hum, 'TrackAttributes: no humanoid')
        conn = hrp.ChildAdded:Connect(function(child)
            if child:IsA("LinearVelocity") then
                if (Unloaded) then return end
                if (Character.Name ~= 'c00lkidd' or not Catsaken.Flags.FlyOverride.CurrentValue) then
                    return
                end
                child.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
                local updateConn
                updateConn = RunService.Heartbeat:Connect(function()
                    local lookVec = Camera.CFrame.LookVector
                    if not child.Parent then
                        updateConn:Disconnect()
                        return
                    end
                    if Forsaken.UsingWalkspeedOverride then
                        child.VectorVelocity = lookVec * c00lkiddConfig.WalkspeedOverrideSpeed
                        hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + lookVec)
                    else
                        child:Destroy()
                    end
                end)
                Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = updateConn

                Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = child.AncestryChanged:Connect(function(_, parent)
                    if not parent then
                        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    end
                end)
            end
        end)
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = pursuitstatetrack
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = voidrushstatetrack
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = dmdtracker
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = footstepstracker
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = fallslowtracker
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = conn
        AttributeTrackers[#AttributeTrackers+1] = voidrushstatetrack
        AttributeTrackers[#AttributeTrackers+1] = pursuitstatetrack
        AttributeTrackers[#AttributeTrackers+1] = dmdtracker
        AttributeTrackers[#AttributeTrackers+1] = footstepstracker
        AttributeTrackers[#AttributeTrackers+1] = fallslowtracker
        AttributeTrackers[#AttributeTrackers+1] = conn
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = hum.Died:Once(function()
            print('TrackAttributes: clearing trackers')
            for i = 1, #AttributeTrackers do
                local f = AttributeTrackers[i]
                if not f then
                    warn('Something strange is happening in track attributes FOR SURE!!')
                    continue
                end
                f:Disconnect()
                local idx = table.find(Forsaken.Disconnectables, f)
                if not idx then
                    warn('OMG how does that not exist')
                    continue
                end
                table.remove(Forsaken.Disconnectables, idx)
            end
        end)
    end
    TrackAttributes(LocalPlayer.Character)
    LocalPlayer.CharacterAdded:Connect(TrackAttributes)

    do
        local F = filtergc('function', {
            Name = 'selectProtectionTarget'
        }, true)
        if F and #debug.getupvalues(F) >= 3 then
            print('selectProtectionTarget', F)
            local IsCharWithinRadius = GET_UPVAL(F, 3)
            if typeof(IsCharWithinRadius) == 'function' then
                print('IsCharWithinRadius', IsCharWithinRadius)
                local Old
                Old = hookfunction(IsCharWithinRadius, newcclosure(function(...)
                    if (not Catsaken.Flags.ProtectionBreak.CurrentValue) then return Old(...) end
                    setthreadidentity(2)
                    if not TemporaryUI:FindFirstChild('MouseRadius') then
                        return Old(...)
                    end
                    local _, range = Old(...)
                    if not range then return end
                    return true, range
                end))
            end
        end
    end

    -- Auto block
    AutoblockTab:CreateSection('Auto Block')
    RenderStepped.add('NoliCoolkidDetector', (function(_, Char) 
        -- voidrush/wso
        if (VoidRushIsDangerous and OverrideIsDangerous and Forsaken.MainKiller) then
            --nolivoidrush_ckwalkspeed
            if Catsaken.Flags.AutoBlockToggle.CurrentValue then
                if Forsaken.MainKiller.Name == 'Noli' and Catsaken.Flags.AutoBlockVoidRush.CurrentValue then
                    local Dangerous, Noli = VoidRushIsDangerous()
                    if (Dangerous and Noli) then
                        if HasAbilityReady('Block') then
                            Block()
                        end
                    end
                elseif Forsaken.MainKiller.Name == 'c00lkidd' and Catsaken.Flags.AutoBlockOverride.CurrentValue then
                    local Dangerous, Coolkid = OverrideIsDangerous()
                    if (Dangerous and Coolkid) then
                        if HasAbilityReady('Block') then
                            Block()
                        end
                    end
                end
            end
        end
    end))
    AutoblockTab:CreateToggle({
        Name = 'Auto block',
        CurrentValue = false,
        Flag = 'AutoBlockToggle',
        Callback = function(S)
            if S then
                RenderStepped.add('AutoBlockHitbox', (function(_, Char) 
                    xpcall(function()
                        setthreadidentity(8)
                        local k = Forsaken.MainKiller 
                        local ShouldShowHitbox = true
                        if (tostring(Char) ~= 'Guest1337' and not Catsaken.Flags.AutoBlockVisualizerAlways.CurrentValue) or not Catsaken.Flags.AutoBlockVisualizer.CurrentValue then
                            ShouldShowHitbox = false
                        end
                        if Forsaken.GameState ~= 1 then
                            ShouldShowHitbox = false
                        end
                        if not k then
                            ShouldShowHitbox = false
                        end
                        if ShouldShowHitbox then 
                            --Box:SetAttribute("in", false) 
                            --HPart:SetAttribute("in", false) 
                            Box.Transparency = 0.8
                            HPart.Transparency = 0.8
                        else
                            Box.Transparency = 1
                            HPart.Transparency = 1
                        end
                        if not k then return end

                        local khitboxoffset = Forsaken.AttackHitboxes[k.Name].offset
                        local scanpart = Catsaken.Flags.QueryAutoblock.CurrentValue and Char:FindFirstChild('QueryHitbox') or Char:FindFirstChild('HumanoidRootPart')  
                        local r = Catsaken.Flags.QueryAutoblock.CurrentValue and k:FindFirstChild('QueryHitbox') or k:FindFirstChild('HumanoidRootPart') 
                            
                        if not (Catsaken.Flags.HitboxDragTech.CurrentValue and Catsaken.Flags.HDTVisualizer.CurrentValue) then 
                            HPart.Transparency = 1
                        else
                            HPart.Transparency = 0.8
                        end 

                        if not k or tostring(Char) ~= 'Guest1337' then
                            return
                        end
                        

                        if (r and scanpart) then 
                            local front = Catsaken.Flags.VisualizerFront.CurrentValue + ((Catsaken.Flags.VisualizerFrontPlus.CurrentValue * (k.Humanoid:GetMoveVelocity().magnitude / k.Humanoid.WalkSpeed)) or 0) 
                            local left, right, back = Catsaken.Flags.VisualizerLeft.CurrentValue, Catsaken.Flags.VisualizerRight.CurrentValue, Catsaken.Flags.VisualizerBack.CurrentValue 
                            Box.CFrame = (r.CFrame * CFrame.new((right - left) / 2, 0, -(front - back) / 2)):ToWorldSpace(CFrame.new(-khitboxoffset)) 
                            Box.Size = Vector3.new(left + right, 10, front + back) 
                            local hdtfront = Catsaken.Flags.HDTFront.CurrentValue 
                            local hdtleft, hdtright, hdtback = Catsaken.Flags.HDTLeft.CurrentValue, Catsaken.Flags.HDTRight.CurrentValue, Catsaken.Flags.HDTBack.CurrentValue 
                            HPart.CFrame = (r.CFrame * CFrame.new((hdtright - hdtleft) / 2, 0, -(hdtfront - hdtback) / 2)):ToWorldSpace(CFrame.new(-khitboxoffset)) 
                            HPart.Size = Vector3.new(hdtleft + hdtright, 10, hdtfront + hdtback) 
                        else 
                            Box:SetAttribute("in", false) 
                            HPart:SetAttribute("in", false) 
                            Box.CFrame = CFrame.new(99999, 99999999, 9999) 
                            HPart.CFrame = CFrame.new(99999, 99999999, 9999) 
                        end 

                        xpcall(function() 
                            Box:SetAttribute("in", LineOfSight(k, Char) and arePartsTouching(Box, scanpart)) 
                        end, function(e) 
                            Box:SetAttribute("in", false) 
                        end)

                        xpcall(function() 
                            HPart:SetAttribute("in", LineOfSight(k, Char) and arePartsTouching(HPart, scanpart)) 
                        end, function(e) 
                            HPart:SetAttribute("in", false) 
                        end)

                        Box.Color = Catsaken.Flags["Visualizer" .. (Box:GetAttribute("in") and "In" or "Out") .. "Color"].Color 
                        HPart.Color = Catsaken.Flags["HDT" .. (HPart:GetAttribute("in") and "In" or "Out") .. "Color"].Color
                    end, function(r)
                        warn("error in auto-block hitbox:", tostring(r))
                    end)
                end))
            else
                RenderStepped.disconnect('AutoBlockHitbox')
            end
        end
    })

    AutoblockTab:CreateToggle({
        Name = 'Auto clone 007n7',
        CurrentValue = false,
        Flag = 'AutoCloneToggle',
        Callback = NULL,
        ToolTip = 'Uses 007n7\'s clone ability when killer hits you to make the killer\'s attack hit the clone instead of you'
    })

    AutoblockTab:CreateToggle({
        Name = 'Auto raging pace',
        CurrentValue = false,
        Flag = 'AutoParryToggle',
        Callback = NULL,
        ToolTip = 'Uses slasher\'s raging pace ability when it detects shedletsky slash, jane doe axe, two time backstab, or guest1337 punch to parry them and avoid stun'
    })

    AutoblockTab:CreateToggle({
        Name = 'Auto 404 Error',
        CurrentValue = false,
        Flag = 'AutoUse404Error',
        Callback = NULL
    })

    local PingLabel = AutoblockTab:CreateLabel("Ping: 0ms")
    task.spawn(function()
        while wait() do
            local val = Stats.PerformanceStats.Ping:GetValue()
            local rank = ""
            if val <= 40 then
                rank = "Best"
            elseif val <= 70 then
                rank = "Good"
            elseif val <= 100 then
                rank = "Decent"
            else
                rank = "Bad, try finding a new server"
            end
            PingLabel:Set(`Your ping is {string.format('%.2f', val/1000)}s ({rank})`)
        end
    end)
    AutoblockTab:CreateSection('Settings')
    AutoblockTab:CreateToggle({
        Name = 'Auto punch',
        CurrentValue = true,
        Flag = 'AutoBlockPunch',
        Callback = NULL
    })
    AutoblockTab:CreateToggle({
        Name = 'Hitbox shake',
        CurrentValue = false,
        Flag = 'AntiBait',
        Callback = NULL,
        ToolTip = 'This is not legit. This feature teleports your character to the killer to get parries'
    })

    AutoblockTab:CreateToggle({
        Name = 'Hitbox drag tech',
        CurrentValue = true,
        Flag = 'HitboxDragTech',
        Callback = NULL,
        ToolTip = 'Walks into the killer\'s old attack hitboxes to get a free parry'
    })

    AutoblockTab:CreateLabel('Detection range and face/hitbox check apply to auto raging pace/404 error/clone, not auto block')

    AutoblockTab:CreateSlider({
        Name = 'Detection range',
        Range = {4, 12},
        Increment = 1,
        Suffix = '',
        CurrentValue = 10,
        Flag = 'RagingPaceRange',
        Callback = NULL
    })

    AutoblockTab:CreateToggle({
        Name = 'Face check',
        CurrentValue = false,
        Flag = 'RagingPaceFaceCheck',
        Callback = NULL,
        TextMode = true
    })

    AutoblockTab:CreateToggle({
        Name = 'Hitbox check',
        CurrentValue = true,
        Flag = 'NGAutoBlockHitboxCheck',
        Callback = NULL,
        TextMode = true
    })

    AutoblockTab:CreateToggle({
        Name = 'Detect slasher sounds',
        CurrentValue = false,
        Flag = 'DetectSlasherSounds',
        Callback = NULL,
        TextMode = true,
        ToolTip = 'Autoblock ignores slashers sounds even when sound detection is on because Slasher\'s M1 and Behead use the same IDs. If you enable this, it will detect sounds BUT will block behead and nothing can be done about it.'
    })

    AutoblockTab:CreateDropdown({
        Name = 'Aim on',
        Options = {'Block', 'Punch'},
        CurrentOption = {'Block', 'Punch'},
        MultipleOptions = true,
        Flag = 'AutoBlockAims',
        Callback = NULL,
    })

    AutoblockTab:CreateSlider({
        Name = 'Wait delay before blocking',
        Range = {0, 300},
        Increment = 1,
        Suffix = 'ms',
        CurrentValue = 0,
        Flag = 'AutoBlockMS',
        Callback = NULL,
        ToolTip = 'You might aswell just keep this at 0, but if you want it to look more like a real react block or drag tech, set it higher'
    })

    AutoblockTab:CreateToggle({
        Name = 'Sound detection',
        CurrentValue = true,
        Flag = 'AutoBlockSounds',
        Callback = NULL,
        ToolTip = 'Sounds replicate before animations do, which offers a faster detection and can easily block coolkidd M1 and more'
    })

    AutoblockTab:CreateToggle({
        Name = 'Query based detection',
        CurrentValue = true,
        Flag = 'QueryAutoblock',
        Callback = NULL,
        ToolTip = 'Detects wether to block based on your/their replicated position instead of client position.'
    })

    AutoblockTab:CreateSection('Hitbox/Visualizer')
    AutoblockTab:CreateToggle({
        Name = 'Show hitbox',
        CurrentValue = true,
        Flag = 'AutoBlockVisualizer',
        Callback = NULL
    })
    AutoblockTab:CreateToggle({
        Name = '└── Always show',
        CurrentValue = false,
        Flag = 'AutoBlockVisualizerAlways',
        Callback = NULL
    })
    AutoblockTab:CreateSlider({
        Name = 'Left size',
        Range = {0, 9},
        Increment = 1,
        Suffix = '',
        CurrentValue = 5,
        Flag = 'VisualizerLeft',
        Callback = NULL
    })
    AutoblockTab:CreateSlider({
        Name = 'Right size',
        Range = {0, 9},
        Increment = 1,
        Suffix = '',
        CurrentValue = 5,
        Flag = 'VisualizerRight',
        Callback = NULL
    })
    AutoblockTab:CreateSlider({
        Name = 'Front size',
        Range = {0, 18},
        Increment = 1,
        Suffix = '',
        CurrentValue = 17,
        Flag = 'VisualizerFront',
        Callback = NULL
    })
    AutoblockTab:CreateSlider({
        Name = 'Back size',
        Range = {-5, 11},
        Increment = 1,
        Suffix = '',
        CurrentValue = 5,
        Flag = 'VisualizerBack',
        Callback = NULL
    })
    AutoblockTab:CreateSlider({
        Name = 'Z-Expansion',
        Range = {0, 9},
        Increment = 1,
        Suffix = '',
        CurrentValue = 0,
        Flag = 'VisualizerFrontPlus',
        Callback = NULL,
        ToolTip = 'Adds length to front when the killer is moving'
    })

    AutoblockTab:CreateColorPicker({
        Name = 'Color (In hitbox)',
        Color = Color3.fromRGB(0, 255, 0),
        Flag = 'VisualizerInColor',
        Callback = NULL
    })

    AutoblockTab:CreateColorPicker({
        Name = 'Color (Not in hitbox)',
        Color = Color3.fromRGB(255, 0, 0),
        Flag = 'VisualizerOutColor',
        Callback = NULL
    })

    AutoblockTab:CreateDivider()

    AutoblockTab:CreateToggle({
        Name = 'Show HDT hitbox',
        CurrentValue = true,
        Flag = 'HDTVisualizer',
        Callback = NULL
    })
    AutoblockTab:CreateSlider({
        Name = 'HDT left size',
        Range = {0, 9},
        Increment = 1,
        Suffix = '',
        CurrentValue = 5,
        Flag = 'HDTLeft',
        Callback = NULL
    })
    AutoblockTab:CreateSlider({
        Name = 'HDT right size',
        Range = {0, 9},
        Increment = 1,
        Suffix = '',
        CurrentValue = 5,
        Flag = 'HDTRight',
        Callback = NULL
    })
    AutoblockTab:CreateSlider({
        Name = 'HDT front size',
        Range = {0, 18},
        Increment = 1,
        Suffix = '',
        CurrentValue = 10,
        Flag = 'HDTFront',
        Callback = NULL
    })
    AutoblockTab:CreateSlider({
        Name = 'HDT back size',
        Range = {-5, 11},
        Increment = 1,
        Suffix = '',
        CurrentValue = 5,
        Flag = 'HDTBack',
        Callback = NULL
    })

    AutoblockTab:CreateColorPicker({
        Name = 'HDT Color (In hitbox)',
        Color = Color3.fromRGB(0, 255, 0),
        Flag = 'HDTInColor',
        Callback = NULL
    })

    AutoblockTab:CreateColorPicker({
        Name = 'HDT Color (Not in hitbox)',
        Color = Color3.fromRGB(255, 0, 0),
        Flag = 'HDTOutColor',
        Callback = NULL
    })

    AutoblockTab:CreateSection('Block Settings')
    AutoblockTab:CreateToggle({
        Name = 'Block void rush',
        CurrentValue = false,
        Flag = 'AutoBlockVoidRush',
        Callback = NULL,
        TextMode = true
    })
    AutoblockTab:CreateToggle({
        Name = 'Block walkspeed override',
        CurrentValue = false,
        Flag = 'AutoBlockOverride',
        Callback = NULL,
        TextMode = true
    })
    AutoblockTab:CreateToggle({
        Name = 'Enable sprint after block',
        CurrentValue = true,
        Flag = 'AutoParrySprint',
        Callback = NULL,
        TextMode = true
    })
    AutoblockTab:CreateToggle({
        Name = 'Notifications',
        CurrentValue = true,
        Flag = 'AutoBlockNotifications',
        Callback = NULL,
        TextMode = true
    })

    function IsFacing(localRoot, targetRoot, rdot)
        local dir = (localRoot.Position - targetRoot.Position).Unit
        local dot = targetRoot.CFrame.LookVector:Dot(dir)
        return dot > (rdot or 0.6)
    end

    function Block()
        NetworkModule:FireServerConnection("UseActorAbility", "REMOTE_EVENT", 'Block')
    end

    function Punch()
        NetworkModule:FireServerConnection("UseActorAbility", "REMOTE_EVENT", 'Punch')
    end

    function Clone()
        NetworkModule:FireServerConnection("UseActorAbility", "REMOTE_EVENT", 'Clone')
    end

    local IsBlocking = false
    local IsReacting
    local LastPunch = 0
    local function MoveToAlign(pos)
        local c = LocalPlayer.Character
        local hum, hrp = c.Humanoid, c.HumanoidRootPart
        if not pos then return end
        local d = (pos - hrp.Position) * Vector3.new(1, 0, 1)
        if d.Magnitude <= 1 then return end
        local v = d.Unit * hum.WalkSpeed
        hrp.AssemblyLinearVelocity = Vector3.new(v.X, hrp.AssemblyLinearVelocity.Y, v.Z)
        if hum:GetState() ~= Enum.HumanoidStateType.Running then
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end
    end

    local function waitFor(cond, timeout)
        local s = tick()
        while not cond() and tick() - s < timeout do RunService.RenderStepped:Wait() end
        return cond()
    end

    function Counter(KillerModel, Root, track, t)
        if IsReacting or KillerModel:GetAttribute('Invincible') == 1 then return end
        local Flags = Catsaken.Flags
        local function hdtIn() return Flags.HitboxDragTech.CurrentValue and HPart:GetAttribute('in') end
        if not (hdtIn() or Box:GetAttribute("in")) then return end

        IsReacting = true
        if hdtIn() and not Flags.AntiBait.CurrentValue then PlayerControls:Disable() end

        local RNG = Random.new()
        local ShiftLockState = ShiftLockModule.Enabled
        local Success, loopDone, blockStarted, blockDone
        local KRoot = KillerModel.HumanoidRootPart
        local Dur = Forsaken.HitboxesDuration + .2

        local function unlockShift()
            if ShiftLockModule.Enabled then
                setthreadidentity(2)
                ShiftLockModule:ToggleShiftLock()
                setthreadidentity(8)
            end
        end

        local function sprint()
            if SprintModule.Stamina >= 0 and SprintModule.CanSprint and SprintModule.BindsEnabled then
                Forsaken:Sprint(true)
            end
        end

        local Aims = Flags.AutoBlockAims.CurrentOption
        local BlockAimbot, PunchAimbot = table.find(Aims, 'Block'), table.find(Aims, 'Punch')

        local function blockFlow()
            xpcall(function()
                if Flags.AutoBlockMS.CurrentValue > 0 then
                    task.wait(Flags.AutoBlockMS.CurrentValue / 1000)
                end
                if not Box:GetAttribute("in") and not Flags.AntiBait.CurrentValue then return end
                task.spawn(Block)

                local SN = LocalPlayer.Character:GetAttribute("SkinName")
                if SN == "" then SN = nil end
                local DefaultGuest = require(MainSurvivorsPath.Guest1337.Config)
                local GuestInfo = SN and require(SurvivorSkinsPath.Guest1337[SN].Config) or DefaultGuest
                local function snd(name)
                    return (GuestInfo.Sounds and GuestInfo.Sounds[name]) or DefaultGuest.Sounds[name]
                end

                if not waitFor(function() return IsBlocking end, 1) then return end

                local BlockSuccess = snd('BlockSuccess')
                local Start = tick()
                while IsBlocking and tick() - Start < Dur do
                    unlockShift()
                    if BlockAimbot then stareFunc(KillerModel) end
                    if LocalPlayer.Character.HumanoidRootPart:FindFirstChild(BlockSuccess) then
                        Success = true
                        IsBlocking = false
                        if Flags.AutoBlockNotifications.CurrentValue then
                            Rayfield:Notify({Title = 'Auto Block', Content = 'Successful Block', Duration = 7, Image = 'shield'})
                        end
                        if Flags.AutoParrySprint.CurrentValue then sprint() end
                        break
                    end
                    RunService.RenderStepped:Wait()
                end
                if not Success then IsBlocking = false return end

                if not Flags.AutoBlockPunch.CurrentValue then return end
                if not waitFor(function() return HasAbilityReady('Punch') end, 1) then return end

                local s = tick()
                local CritPunch, Parry = snd('CriticalPunch'), snd('Parry')
                while tick() - s <= 1 do
                    if tick() - LastPunch >= 1 then -- For private servers with no cooldown
                        Punch()
                        LastPunch = tick()
                    end
                    if PunchAimbot then stareFunc(KillerModel) end
                    if Flags.AntiBait.CurrentValue then
                        local MyPos = LocalPlayer.Character.HumanoidRootPart.Position
                        Forsaken.SpoofedVelocity = (Forsaken.AttackHitboxes:CalculateVelocity(MyPos, KRoot.Position) * 1.25) + Vector3.new(RNG:NextNumber(-1.5, 1.5), 0, RNG:NextNumber(-1.5, 1.5))
                    end
                    MoveToAlign(KRoot.Position)

                    if KRoot:FindFirstChild(CritPunch) or KRoot:FindFirstChild(Parry) then
                        if Flags.AutoBlockNotifications.CurrentValue then
                            Rayfield:Notify({Title = 'Auto Punch', Content = 'Successful Punch', Duration = 7, Image = 'flame'})
                        end
                        if Flags.AutoParrySprint.CurrentValue then sprint() end
                        break
                    end
                    RunService.RenderStepped:Wait()
                end
            end, function(r) warn('Counter() error:', tostring(r)) end)
            blockDone = true
        end

        task.spawn(function()
            local Start = tick()
            while tick() - Start < Dur do
                xpcall(function()
                    if not blockStarted and (Flags.AntiBait.CurrentValue or Box:GetAttribute("in")) and HasAbilityReady('Block') then
                        blockStarted = true
                        task.spawn(blockFlow)
                    end
                    if hdtIn() and not Success then
                        PlayerControls:Disable()
                        sprint()
                        unlockShift()
                        MoveToAlign(KRoot.Position)
                    end
                    if BlockAimbot then stareFunc(KillerModel) end
                    if blockStarted and IsBlocking and not Success and Flags.AntiBait.CurrentValue then
                        MoveToAlign()
                        local MyPos = LocalPlayer.Character.HumanoidRootPart.Position
                        Forsaken.SpoofedVelocity = (Forsaken.AttackHitboxes:CalculateVelocity(MyPos, KRoot.Position) * 1.25) + Vector3.new(RNG:NextNumber(-1.5, 1.5), 0, RNG:NextNumber(-1.5, 1.5))
                    elseif not Flags.AntiBait.CurrentValue then
                        Forsaken.SpoofedVelocity = nil
                        if hdtIn() and not Success then
                            PlayerControls:Disable()
                            sprint()
                            unlockShift()
                            MoveToAlign(KRoot.Position)
                        else
                            MoveToAlign()
                        end
                    end
                end, function(err) warn('error in loop:', tostring(err)) end)
                RunService.Heartbeat:Wait()
            end
            Forsaken.SpoofedVelocity = nil
            MoveToAlign()
            loopDone = true
        end)

        repeat RunService.Heartbeat:Wait() until loopDone and (not blockStarted or blockDone)
        Forsaken.SpoofedVelocity = nil
        MoveToAlign()
        PlayerControls:Enable()
        if ShiftLockState and not ShiftLockModule.Enabled then
            setthreadidentity(2)
            ShiftLockModule:ToggleShiftLock()
            setthreadidentity(8)
        end
        IsReacting = false
        return true
    end

    function TableFindThatWorks(Haystack, Needle)
        for i, v in Haystack do
            if v == Needle then
                return v
            end
        end
        return false
    end

    function IsFacing2(localRoot, targetRoot, fDot, rDot)
        local offset = localRoot.Position - targetRoot.Position
        local dist = offset.Magnitude
        if dist > 30 then
            return false
        end
        local forward = targetRoot.CFrame.LookVector
        local dir = offset.Unit
        local forwardDot = forward:Dot(dir)
        local rightDot = math.abs(targetRoot.CFrame.RightVector:Dot(dir))
        return forwardDot > (fDot or 0.7) and rightDot < (rDot or 0.4)
    end

    local BlockAnims = {}
    local ChargeAnims = {}

    function GetTrackLength(animator, assetId)
        local animation = Instance.new("Animation")
        animation.AnimationId = assetId
        local track = animator:LoadAnimation(animation)
        wait() 
        local length = track.Length
        track:Destroy()
        animation:Destroy()
        return length
    end

    function GetSelectedGhostAnims()
        local results = {}
        for i, v in pairs(Forsaken.Metas.GhostAnimations) do
            for ii, vv in ipairs(v) do
                local opts = Catsaken.Flags[i .. 'GhostAnimation'].CurrentOption
                local keu = table.find(opts, vv.Flag:sub(#i+1, #vv.Flag))
                if keu then
                    results[#results+1] = i .. vv.Flag
                end
            end
        end
        return results
    end

    ---the holy function that carries everything in this script, you name it, and it does it
    local AnimPlayedConnections = {}
    TrackAnimations = (function(Char,IsSurvivor) 
        local Root = Char and Char:WaitForChild('HumanoidRootPart', 7)
        if (not Root) then return end
        local Hum = Root and Char:WaitForChild("Humanoid", 7)
        if (not Hum) then return end
        local Animator = Hum:WaitForChild('Animator', 5)
        if (not Animator) then return end

        local IsSelf = Char == LocalPlayer.Character

        local SN = Char:GetAttribute('SkinName')
        if SN == '' then SN = nil end
        local defaultcharconfig = Forsaken:GetConfig(Char)
        local skincharconfig = Forsaken:GetSkinConfig(Char)
        local charbehavior = require(ForsakenAssets[Char.Parent.Name][Char.Name].Behavior)

        local cfg = defaultcharconfig

        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = Animator.AnimationPlayed:Connect(function(track)
            local AttackName = Forsaken.Metas.AttackIdToName[track.Animation.AnimationId]
            -- ghost animations
            task.spawn(function()
                local function ResolveAnim(tbl, key)
                    if not tbl then return nil end
                    local cur = tbl
                    for part in string.gmatch(key, "[^/]+") do
                        if type(cur) ~= "table" then return nil end
                        cur = cur[part]
                    end
                    return type(cur) == "string" and cur or nil
                end
                if IsSelf and Catsaken.Flags.GhostAnims.CurrentValue then
                    for CharName, Animations in pairs(Forsaken.Metas.GhostAnimations) do
                        if Char.Name == CharName then
                            for _, GhostData in ipairs(Animations) do
                                if table.find(GetSelectedGhostAnims(), CharName .. GhostData.Flag) then
                                    for _, AnimKey in ipairs(GhostData.AnimationKeys) do
                                        local AnimAsset = ResolveAnim(skincharconfig and skincharconfig.Animations, AnimKey) or ResolveAnim(cfg.Animations, AnimKey)
                                        if not AnimAsset then
                                            warn('Ghost animations:', AnimKey, 'nil in', GhostData.Flag)
                                            continue
                                        end
                                        if AnimAsset == track.Animation.AnimationId then
                                            GhostAnim(track, GhostData.Method)
                                        end
                                    end
                                end
                            end
                        end
                    end
                    if IsKiller() and Catsaken.Flags.GhostM1.CurrentValue then
                        local M1Animtion
                        local Animations = (skincharconfig and skincharconfig.Animations) and skincharconfig.Animations or cfg.Animations
                        local M1Key = 'Slash'
                        if Char.Name == 'Noli' then
                            M1Key = 'Stab'
                        elseif Char.Name == 'c00lkidd' then
                            M1Key = 'Attack'
                        elseif Char.Name == 'Azure' then
                            M1Key = (Char:GetAttribute('FootstepOverride') == 'GolemFootsteps') and 'GolemSlash' or 'Slash'
                        end
                        local AnimAsset = Animations[M1Key]
                        if not AnimAsset then
                            return warn('Ghost animations: M1 nil in', Char.Name .. ' (skin: "' .. tostring(Char:GetAttribute('SkinName')) .. '")')
                        end
                        if AnimAsset == track.Animation.AnimationId then
                            track:Stop()
                        end
                    end
                end
            end)
            -- anti repair anim
            local _gens = {
                'rbxassetid://127802146383565', 'rbxassetid://82691533602949',
                'rbxassetid://128943791000974', 'rbxassetid://122604262087779',
                'rbxassetid://139901321415812', 'rbxassetid://130355934640695'
            }
            if IsSelf and DoingAllGenerators and table.find(_gens, track.Animation.AnimationId) then
                warn('stopping generator animation')
                return track:Stop()
            end

            if IsSelf and track.Animation.AnimationId == require(MainSurvivorsPath['007n7'].Config).Animations.c00lguiStart then
                Env.c00lguiAnimationTrack = track
                return print('c00lgui track!')
            end

            -- hitbox expander
            task.spawn(function()
                local Character = LocalPlayer.Character
                if IsSelf and table.find(Forsaken.Metas.AnimationMetas.GeneralAttacks, track.Animation.AnimationId) then
                    local TimePosition = 0
                    local StartedPlaying = tick()
                    local function CheckTime(track, windup)
                        return TimePosition >= windup and TimePosition <= windup + Forsaken.HitboxesDuration
                    end
                    local DIST = 10
                    local prev = 0
                    while Character.Parent and tick() - StartedPlaying <= track.Length and Catsaken.Flags.HitboxExpander.CurrentValue and RunService.Heartbeat:Wait() do
                        local HumanoidRootPart = Character:FindFirstChild('HumanoidRootPart')
                        if HumanoidRootPart and (tostring(Character) == 'Shedletsky' or IsKiller()) then
                            local windup = Forsaken.Metas.AttackIdToWindup[track.Animation.AnimationId] or -0.01
                            if windup < 0 then
                                warn('that aint supposed to happen')
                            end
                            TimePosition = tick() - StartedPlaying
                            local playing = CheckTime(track, windup) and not Character.FOVMultipliers:FindFirstChild('HitRegistered')
                            if not playing then
                                local ang = math.atan((math.random() * 2 - 1) * 0.2 / 10)
                                HumanoidRootPart.CFrame = HumanoidRootPart.CFrame * CFrame.Angles(0, ang - prev, 0)
                                prev = ang
                                continue
                            end
                            local Target
                            local NearestDist = Catsaken.Flags.HitboxExpanderRange.CurrentValue
                            local ExpandMode = Catsaken.Flags.HitboxExpandMode.CurrentOption[1]
                            function scanGroup(group, sortmode)
                                local SortMode = Catsaken.Flags.HitboxExpanderMode.CurrentOption[1]
                                local BestScore = math.huge
                                local Look = HumanoidRootPart.CFrame.LookVector

                                for _, obj in ipairs(group) do
                                    local hrp = obj:FindFirstChild("HumanoidRootPart")
                                    local hum = obj:FindFirstChild("Humanoid")
                                    if obj ~= Character and hrp and hum and hum.Health > 0 then
                                        local offset = hrp.Position - HumanoidRootPart.Position
                                        local dist = offset.Magnitude
                                        if dist > 0 and dist <= NearestDist then
                                            local score
                                            if SortMode == "Facing" then
                                                score = -Look:Dot(offset.Unit)
                                            elseif SortMode == "Nearest" then
                                                score = dist
                                            else
                                                score = hum.Health
                                            end
                                            if score < BestScore then
                                                BestScore = score
                                                Target = obj
                                            end
                                        end
                                    end
                                end
                            end
                            if IsKiller() then
                                scanGroup(Forsaken.Survivors)
                            else
                                Target = Forsaken.MainKiller
                            end
                            if Target or ExpandMode ~= 'Dynamic' then
                                local ZO = Forsaken.AttackHitboxes[Character.Name].offset.Z
                                local ZS = Forsaken.AttackHitboxes[Character.Name].size.Z
                                NearestDist = NearestDist / ZS
                                local old = HumanoidRootPart.CFrame
                                local p = (TimePosition - windup) / Forsaken.HitboxesDuration
                                local newcf
                                if ExpandMode == 'Dynamic' then
                                    local tcf = Target.QueryHitbox.CFrame
                                    local Dir = Target.Humanoid:GetMoveVelocity() / 3.5
                                    local rotate = Catsaken.Flags.HitboxExpanderAutoRotate.CurrentValue
                                    local base = rotate and tcf or (old.Rotation + tcf.Position)
                                    newcf = base + Dir - base.LookVector * (ZO / 2)
                                else
                                    newcf = old + ((old.LookVector * (NearestDist)) * (p * ZS))
                                end
                                HumanoidRootPart.CFrame = newcf
                                local co = coroutine.running()
                                RunService:BindToRenderStep('HitboxExpander', Enum.RenderPriority.First.Value, function()
                                    RunService:UnbindFromRenderStep('HitboxExpander')
                                    local ang = math.atan((math.random() * 2 - 1) * 0.2 / 10)
                                    HumanoidRootPart.CFrame = old * CFrame.Angles(0, ang - prev, 0)
                                    prev = ang
                                    task.spawn(co)
                                end)
                                coroutine.yield()
                            end
                        end
                    end
                end
            end)

            local abilities = charbehavior.Abilities
            -- lil anti backstab
            task.spawn(function()
                if table.find(Forsaken.Metas.AnimationMetas.TwoTimeStuff, track.Animation.AnimationId) and Char.Name == 'TwoTime' then
                    local TimePosition = 0
                    local StartedPlaying = tick()
                    if Catsaken.Flags.Antibackstab.CurrentValue and IsKiller() and not Forsaken.TargetTwoTime then
                        while track.IsPlaying and RunService.RenderStepped:Wait() do
                            if (LocalPlayer.Character.HumanoidRootPart.Position - Char.HumanoidRootPart.Position).magnitude <= 23 then
                                Rayfield:Notify({Title = 'Anti backstab', Content = 'TwoTime tried to stab you', Duration = 6, Image = 'shield'})
                                Forsaken.TargetTwoTime = Char
                                task.delay(2.381, function()
                                    Forsaken.TargetTwoTime = nil
                                end)
                                task.spawn(function()
                                    while Forsaken.TargetTwoTime and LocalPlayer.Character and Forsaken.GameState == 1 and wait() do
                                        stareFunc(Char,true)
                                    end
                                    Forsaken.TargetTwoTime = nil
                                end)
                            end
                        end
                        return
                    elseif IsSelf then
                        local function glidestabthingyWOW(me, target)
                            local origin = me.HumanoidRootPart.Position
                            local cf = target.HumanoidRootPart.CFrame
                            local n = cf.LookVector * -1

                            local p = RaycastParams.new()
                            p.FilterType = Enum.RaycastFilterType.Exclude
                            p.FilterDescendantsInstances = {me, target}

                            for x = -1, 1 do
                                for y = -2, 2 do
                                    local pt = cf * Vector3.new(x, y, 0.55)
                                    if n:Dot(origin - pt) > math.cos(math.rad(90)) then
                                        if not workspace:Raycast(origin, pt - origin, p) then
                                            return true
                                        end
                                    end
                                end
                            end
                            return false
                        end
                        task.spawn(function()
                            xpcall(function()
                                local isFirst = true
                                while tick() - StartedPlaying <= track.Length and RunService.Heartbeat:Wait() do
                                    TimePosition = tick() - StartedPlaying
                                    local KM = Forsaken.MainKiller
                                    if Catsaken.Flags.GlidestabHelper.CurrentValue and KM and KM:FindFirstChild('HumanoidRootPart') then
                                        local LRoot = LocalPlayer.Character.HumanoidRootPart
                                        local magic = glidestabthingyWOW(LocalPlayer.Character, KM)
                                        if magic and isFirst then return end
                                        isFirst = false
                                        if magic and (LRoot.Position - KM.HumanoidRootPart.Position).magnitude <= 14 then
                                            local old = LRoot.CFrame
                                            local oldv = LRoot.Velocity
                                            local kcf = KM.QueryHitbox.CFrame
                                            local mv = KM.Humanoid:GetMoveVelocity()
                                            local Dir = mv / 3.5
                                            if not Forsaken:HasHitReg() then
                                                LRoot.Velocity = Vector3.zero
                                                LRoot.CFrame = (kcf + Dir) - (kcf.LookVector * 5)
                                                local co = coroutine.running()
                                                RunService:BindToRenderStep('BackstabAim', Enum.RenderPriority.First.Value, function()
                                                    RunService:UnbindFromRenderStep('BackstabAim')
                                                    LRoot.Velocity = oldv
                                                    LRoot.CFrame = CFrame.new(old.Position, kcf.LookVector)
                                                    task.spawn(co)
                                                end)
                                                coroutine.yield()
                                            end
                                        end
                                    end
                                end
                            end, function(e)
                                warn('error in backstab aim:', tostring(e))
                            end)
                        end)
                        local Mul = Catsaken.Flags.DaggerLungeMul.CurrentValue
                        local CMul = Catsaken.Flags.DaggerCrouchLungeMul.CurrentValue
                        local HumanoidRootPart = Char.HumanoidRootPart
                        if Catsaken.Flags.BackstabExploit.CurrentValue and Forsaken.MainKiller then
                            while tick() - StartedPlaying <= track.Length and not Forsaken:HasHitReg() and Forsaken.MainKiller and Forsaken.MainKiller.Parent and RunService.Heartbeat:Wait() do
                                if TimePosition > (0.45 + LocalPlayer:GetNetworkPing())then break end
                                if TimePosition >= (0.2 - LocalPlayer:GetNetworkPing()) then
                                    local old = HumanoidRootPart.CFrame
                                    local oldv = HumanoidRootPart.AssemblyLinearVelocity
                                    local kcf = Forsaken.MainKiller.QueryHitbox.CFrame
                                    local mv = Forsaken.MainKiller.Humanoid:GetMoveVelocity() * (1 + LocalPlayer:GetNetworkPing())
                                    local Dir = mv / 3.5
                                    HumanoidRootPart.CFrame = (kcf + Dir) - (kcf.LookVector * 7)
                                    HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
                                    local co = coroutine.running()
                                    RunService:BindToRenderStep('BackstabExploit', Enum.RenderPriority.First.Value, function()
                                        RunService:UnbindFromRenderStep('BackstabExploit')
                                        HumanoidRootPart.CFrame = old
                                        HumanoidRootPart.AssemblyLinearVelocity = oldv
                                        task.spawn(co)
                                    end)
                                    coroutine.yield()
                                end
                            end
                            return
                        end
                        if (AttackName == 'Stab' and Mul > 1) or CMul > 1 then
                            local p = 0
                            while tick() - StartedPlaying <= track.Length and p < 1 and RunService.Heartbeat:Wait() do
                                local div = AttackName == 'Stab' and (track.Length - (0.25 + Forsaken.HitboxesDuration)) or 0.6
                                if TimePosition >= 0.25 then
                                    p = TimePosition / div
                                    if not xpcall(function()
                                        local V3_1 = HumanoidRootPart.Position
                                        local Mult = ((AttackName == 'Stab' and Mul or CMul) * p) * (AttackName == 'Stab' and 10 or 30)
                                        local Lv = HumanoidRootPart.CFrame.LookVector
                                        local V3_2 = V3_1 + (Lv * Mult)
                                        local old = HumanoidRootPart.CFrame
                                        HumanoidRootPart.CFrame = old + (Lv * Mult)
                                        local co = coroutine.running()
                                        RunService:BindToRenderStep('LungeRestore', Enum.RenderPriority.First.Value, function()
                                            RunService:UnbindFromRenderStep('LungeRestore')
                                            HumanoidRootPart.CFrame = old
                                            task.spawn(co)
                                        end)
                                        coroutine.yield()
                                    end, function(err)
                                        warn('error in dagger lunge multiplier:', tostring(err))
                                    end) then
                                        break
                                    end
                                end
                            end
                            return
                        end
                    end
                end
            end)
            -- stun detector
            task.spawn(function()
                if Char.Parent ~= Killers then return end
                if not Catsaken.Flags.StunSpy.CurrentValue then return end
                local stunnedanim = (skincharconfig and skincharconfig.Animations and skincharconfig.Animations.Stunned and skincharconfig.Animations.Stunned.Start) and skincharconfig.Animations.Stunned.Start or defaultcharconfig.Animations.Stunned.Start
                local stunnedanimend = (skincharconfig and skincharconfig.Animations and skincharconfig.Animations.Stunned and skincharconfig.Animations.Stunned.End) and skincharconfig.Animations.Stunned.End or defaultcharconfig.Animations.Stunned.End
                local stun_end_length = GetTrackLength(Animator, stunnedanimend)
                if track.Animation.AnimationId == stunnedanim then
                    local timestunned = 0
                    local attackerchar = Players[Char:GetAttribute("RecentAttacker")].Character
                    if attackerchar.Name == "Shedletsky" then
                        timestunned = ShedletskyConfig.SlashStunTime
                    elseif attackerchar.Name == "TwoTime" then
                        timestunned = (tick() - (attackerchar:GetAttribute("LastInvisibilityTime") or 0) <= 3) and nil or 2
                    elseif attackerchar.Name == "Guest1337" and (Char.HumanoidRootPart:FindFirstChild("rbxassetid://13471740561") or Char.HumanoidRootPart:FindFirstChild("rbxassetid://116900970230089")) then
                        timestunned = GuestConfig.ParryStunTime
                    end
                    if timestunned == 0 then warn("cant figure out what stunned") end
                    if timestunned and Char.Name == 'Sixer' then
                        timestunned = timestunned * 0.75 -- hellforged will
                    end
                    timestunned = timestunned + stun_end_length -- recovery animation, got to wait
                    local bb = Instance.new("BillboardGui")
                    bb.Parent = Char.Head
                    bb.AlwaysOnTop = true
                    bb.StudsOffset = Vector3.new(0, 3, 0)
                    bb.Size = UDim2.new(1, 40, 1, 0)
                    bb.Name = "stunspybb"
                    bb.ResetOnSpawn = false
                    local tl = Instance.new("TextLabel")
                    tl.Parent = bb
                    tl.Size = UDim2.new(1, 0, 1, 0)
                    tl.TextSize = 18
                    tl.Font = Enum.Font.RobotoMono
                    tl.BackgroundTransparency = 1
                    tl.TextColor3 = Color3.fromRGB(212, 0, 0)
                    tl.TextStrokeTransparency = 0
                    tl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
                    local start = tick()
                    while Char:GetAttribute('Stunned') and (not timedstunned or (timestunned - (tick() - start) > 0)) do
                        if timestunned then
                            tl.Text = string.format("[STUNNED] %.2fs", timestunned - (tick() - start))
                        else
                            tl.Text = "[STUNNED]"
                        end
                        wait()
                    end
                    bb:Destroy()
                    return
                end
            end)
            -- raging pace detector
            if AttackName == 'EnragedStart' then
                Char:SetAttribute('enraged', true)
                warn('slasher enraged')
                task.spawn(function()
                    local tse = tick()
                    while Char:GetAttribute('enraged') and not Unloaded and wait() do
                        if tick() - tse >= defaultcharconfig.EnragedTime then
                            warn('slasher stopped enraged naturally')
                            Char:SetAttribute('enraged', false)
                        end
                    end
                end)
            elseif AttackName == 'EnragedBehead' or AttackName == 'EnragedSlash' or AttackName == 'GashingWoundStart' then
                Char:SetAttribute('enraged', false)
            end
            -- guest stuff
            local validblockanim = (skincharconfig and skincharconfig.Animations and skincharconfig.Animations.Block) and skincharconfig.Animations.Block or defaultcharconfig.Animations.Block
            local validchargeanim = (skincharconfig and skincharconfig.Animations and skincharconfig.Animations.Charge) and skincharconfig.Animations.Charge or defaultcharconfig.Animations.Charge
            local validparrysound = (skincharconfig and skincharconfig.Sounds and skincharconfig.Sounds.Parry) and skincharconfig.Sounds.Parry or defaultcharconfig.Sounds.Parry
            if validchargeanim == track.Animation.AnimationId and IsSelf then
                Forsaken.IsCharging = true
                Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = track.Destroying:Once(function()
                    Forsaken.IsCharging = false
                end)
                Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = track.Stopped:Once(function()
                    Forsaken.IsCharging = false
                end)
                task.spawn(function()
                    if Catsaken.Flags.GuestNoclip.CurrentValue then
                        EnableNoclip()
                        repeat wait() until not Forsaken.IsCharging or Forsaken.GameState ~= 1
                        DisableNoclip()
                    end
                end)
                task.spawn(function()
                    if AimbotValues['Charge'] then
                        while (Forsaken.IsCharging and Forsaken.GameState == 1 and wait()) do
                            local closest = GetClosestKiller(Catsaken.Flags.ChargeAimbotThreshold.CurrentValue)
                            if closest then
                                StartAimbotting(closest, function()
                                    return Forsaken.IsCharging and Forsaken.GameState == 1
                                end, nil, nil, true)
                            end
                        end
                    end
                end)
                task.spawn(function()
                    if Catsaken.Flags.Gen1337StopsDoingGeneratorsAndGetsInTheCockpit.CurrentValue then
                        workspace.Gravity = 0
                        LocalPlayer.Character.HumanoidRootPart.Velocity = Vector3.zero
                        local linevelo = Instance.new("LinearVelocity")
                        linevelo.Parent = LocalPlayer.Character.HumanoidRootPart
                        linevelo.RelativeTo = Enum.ActuatorRelativeTo.World
                        linevelo.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
                        --linevelo.LineVelocity = defaultcharconfig.ChargingSpeed
                        linevelo.Attachment0 = LocalPlayer.Character.HumanoidRootPart.RootAttachment
                        linevelo.ForceLimitsEnabled = false
                        repeat
                            linevelo.VectorVelocity = Camera.CFrame.LookVector * defaultcharconfig.ChargingSpeed
                            wait()
                        until not Forsaken.IsCharging or Forsaken.GameState ~= 1
                        linevelo:Destroy()
                        workspace.Gravity = 196.2
                    end
                end)
            end
            task.spawn(function()
                if Char.Name == 'Guest1337' then
                    if TableFindThatWorks(BlockAnims, track.Animation.AnimationId) then
                        if IsSelf then
                            IsBlocking = true
                        end
                        Char:SetAttribute('isblocking', true)
                        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = track.Stopped:Once(function()
                            Char:SetAttribute('isblocking', false)
                            if IsSelf then
                                IsBlocking = false
                            end
                        end)
                        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = track.Destroying:Once(function()
                            Char:SetAttribute('isblocking', false)
                            if IsSelf then
                                IsBlocking = false
                            end
                        end)
                        wait(track.Length)
                        Char:SetAttribute('isblocking', false)
                        if IsSelf then
                            IsBlocking = false
                        end
                    end
                end
            end)
            -- auto 404/pace
            if IsSurvivor and IsKiller() and (LocalPlayer.Character.Name == 'Slasher' or LocalPlayer.Character.Name == 'JohnDoe') then
                if not table.find(Forsaken.Metas.AnimationMetas.SentinelAnimations, track.Animation.AnimationId) then return end
                local LRoot = LocalPlayer.Character.HumanoidRootPart
                local TRoot = Char.HumanoidRootPart
                if Catsaken.Flags.QueryAutoblock.CurrentValue then
                    LRoot = LocalPlayer.Character.QueryHitbox
                    TRoot = Char.QueryHitbox
                end
                local testvisualizething = Instance.new("Part")
                testvisualizething.Parent = workspace
                testvisualizething.Anchored = true
                testvisualizething.CanCollide = false
                testvisualizething.Transparency = 0.5
                testvisualizething.Color = Color3.fromRGB(255, 0, 0)
                testvisualizething.Material = Enum.Material.Air
                while track.IsPlaying do
                    if (Catsaken.Flags.AutoParryToggle.CurrentValue or Catsaken.Flags.AutoUse404Error.CurrentValue) and (HasAbilityReady('RagingPace') or HasAbilityReady('404Error')) then
                        if LocalPlayer.Character.Name == 'Slasher' and not Catsaken.Flags.AutoParryToggle.CurrentValue then
                            return
                        end
                        if LocalPlayer.Character.Name == 'JohnDoe' and not Catsaken.Flags.AutoUse404Error.CurrentValue then
                            return
                        end
                        local mag = (LRoot.Position - TRoot.Position).Magnitude
                        local hcheck = Catsaken.Flags.NGAutoBlockHitboxCheck.CurrentValue
                        if (hcheck or mag <= Catsaken.Flags.RagingPaceRange.CurrentValue) and (not Catsaken.Flags.RagingPaceFaceCheck.CurrentValue or IsFacing2(LRoot, TRoot, 0.707, 1)) and (not hcheck or (function()
                            local hitbox = Forsaken.AttackHitboxes[Char.Name]
                            if not hitbox.fake then
                                local qcf = (Catsaken.Flags.QueryAutoblock.CurrentValue and Char.QueryHitbox or Char.HumanoidRootPart).CFrame
                                local hlv = qcf:ToWorldSpace(CFrame.new(-hitbox.offset))
                                local lroot = LocalPlayer.Character.HumanoidRootPart
                                local scanpart = Catsaken.Flags.QueryAutoblock.CurrentValue and LocalPlayer.Character.QueryHitbox or lroot
                                local size = hitbox.size + ((lroot.Size / 2) * (lroot.AssemblyLinearVelocity.magnitude / 10))
                                testvisualizething.Size = size
                                testvisualizething.CFrame = qcf + (qcf.LookVector * (size.Z / 2))
                                return arePartsTouching(testvisualizething, scanpart)
                            end
                        end)()) then
                            if Catsaken.Flags.AutoBlockMS.CurrentValue > 0 then
                                wait(Catsaken.Flags.AutoBlockMS.CurrentValue)
                            end
                            NetworkModule:FireServerConnection("UseActorAbility", "REMOTE_EVENT", LocalPlayer.Character.Name == 'JohnDoe' and '404Error' or 'RagingPace')
                        end
                    end
                    RunService.RenderStepped:Wait()
                end
                testvisualizething:Destroy()
                return
            end
            -- coolkid stuff
            local iswso
            local iswsofe
            if (table.find(Forsaken.WalkspeedOverrideAnimations, track.Animation.AnimationId)) then
                Forsaken.UsingWalkspeedOverride = true
                iswso = true
                iswsofe = true
                task.spawn(function()
                    if (IsKiller() and Catsaken.Flags.NoclipOverride.CurrentValue) then
                        EnableNoclip()
                        repeat wait() until not IsKiller() or not Forsaken.UsingWalkspeedOverride
                        DisableNoclip()
                    end
                end)
                task.spawn(function()
                    if (IsKiller() and AimbotValues['WS Override']) then
                        while (Forsaken.UsingWalkspeedOverride and wait()) do
                            local closest = GetClosestSurvivor(Catsaken.Flags.WalkspeedOverrideThreshold.CurrentValue)
                            if closest then
                                StartAimbotting(closest, function()
                                    return IsKiller() and Forsaken.UsingWalkspeedOverride
                                end, nil, nil, true)
                            end
                        end
                    end
                end)
            end
            if (table.find(Forsaken.WalkspeedOverrideEndedAnims, track.Animation.AnimationId)) then
                Forsaken.UsingWalkspeedOverride = false
                Forsaken.LungingWalkspeedOverride = false
            end
            if (table.find(Forsaken.WalkspeedOverrideLoopAnims, track.Animation.AnimationId)) then
                Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = track.Destroying:Once(function()
                    Forsaken.UsingWalkspeedOverride = false
                    Forsaken.LungingWalkspeedOverride = false
                end)
                Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = track.Stopped:Once(function()
                    Forsaken.UsingWalkspeedOverride = false
                    Forsaken.LungingWalkspeedOverride = false
                end)
                Forsaken.LungingWalkspeedOverride = true
            end
            -- ability trajectorys
            task.spawn(function()
                if Catsaken.Flags.RevealTrajectory.CurrentValue then
                    local swordsname = 'Swords'
                    local shockwavename = 'Shockwave'
                    if (Char.Name == '1x1x1x1') then
                        local instances = (Forsaken:GetSkinConfig(Char) or Forsaken:GetConfig(Char)).Instances or {}
                        swordsname = instances.SwordsTemplate and instances.SwordsTemplate.Name or swordsname
                        shockwavename = instances.ShockwaveTemplate and instances.ShockwaveTemplate.Name or shockwavename
                    end
                    if (table.find(Forsaken.Metas.AnimationMetas.RevealTrajectory, track.Animation.AnimationId) or iswso) then
                        local Box = Instance.new("Part")
                        Box.Parent = workspace
                        Box.Anchored = true
                        Box.CanCollide = false
                        Box.Transparency = 0.7
                        Box.Material = Enum.Material.Neon
                        Box.Color = Color3.fromRGB(255, 0, 0)
                        local _1xspawned1 = false
                        local _1xspawned2 = false
                        local time = (AttackName == 'MassInfection' and 5) or 2
                        local broken
                        local totalTraveled = 0
                        local lastPos = Char.HumanoidRootPart.Position
                        local lastUnit = Char.HumanoidRootPart.CFrame.LookVector
                        local sonnypos 
                        local canmove = true
                        task.spawn(function()
                            local t = tick()
                            local left, right, back, front = 6, 6, 0, 1000
                            while tick() - t <= time do
                                local shockwave = workspace.Map.Ingame:FindFirstChild(shockwavename)
                                local swords = workspace.Map.Ingame:FindFirstChild(swordsname)
                                local model = shockwave or swords
                                if (Char.Name == '1x1x1x1' and model) then
                                    if not sonnypos then
                                        sonnypos = Char.HumanoidRootPart.Position
                                    end
                                    local piv = model:GetPivot()
                                    broken = true
                                    if (AttackName == 'MassInfection' and shockwave) then
                                        Box.CFrame = CFrame.new(sonnypos, piv.Position) * CFrame.new((right - left) / 2, 0, -(front - back) / 2)
                                        _1xspawned1 = true
                                    end
                                    if (AttackName == 'Entanglement' and swords) then
                                        Box.CFrame = CFrame.new(sonnypos, piv.Position) * CFrame.new((right - left) / 2, 0, -(front - back) / 2)
                                        _1xspawned1 = true
                                    end
                                    if (_1xspawned1 and not shockwave) then
                                        print('shockwave deleted')
                                        break
                                    end
                                    if (_1xspawned2 and not swords) then
                                        print('swords deleted')
                                        break
                                    end
                                end
                                RunService.RenderStepped:Wait()
                            end
                        end)
                        task.delay(1, function()
                            if AttackName == 'Uppercut' then
                                canmove = false
                            end
                        end)
                        while (track.IsPlaying or Forsaken.UsingWalkspeedOverride) and not broken do
                            local baseFront = iswsofe and (c00lkiddConfig.WalkspeedOverrideSpeed) or 1000
                            local left, right, back = 6, 6, 0
                            if (AttackName == 'Entanglement' or AttackName == 'Uppercut') then
                                left, right = 3, 3
                            end
                            if (AttackName == 'CorruptEnergy') then
                                baseFront = DoeConfig.DistanceBetweenSpikes * DoeConfig.SpikeAmount
                            end
                            if (AttackName == 'Uppercut') then
                                baseFront = 111.346+2.5
                            end
                            if (iswsofe) then
                                left, right = 4, 4
                            end

                            local currentPos = Char.HumanoidRootPart.Position
                            local delta = currentPos - lastPos
                            local unit = delta.Magnitude > 0.01 and Vector3.new(delta.X, 0, delta.Z).Unit or lastUnit
                            lastUnit = unit

                            if (iswsofe and Forsaken.LungingWalkspeedOverride) then
                                totalTraveled = totalTraveled + Vector3.new(delta.X, 0, delta.Z).Magnitude
                            end
                            lastPos = currentPos

                            local front = math.max(baseFront - totalTraveled, 0)

                            if (canmove) then
                                if (iswsofe and Forsaken.LungingWalkspeedOverride) then
                                    local lookCFrame = CFrame.new(currentPos, currentPos + unit)
                                    Box.CFrame = lookCFrame * CFrame.new((right - left) / 2, 0, -(front - back) / 2)
                                    Box.Size = Vector3.new(left + right, 10, front + back)
                                else
                                    Box.CFrame = Char.HumanoidRootPart.CFrame * CFrame.new((right - left) / 2, 0, -(baseFront - back) / 2)
                                    Box.Size = Vector3.new(left + right, 10, baseFront + back)
                                end
                            end
                            if (iswso and not Forsaken.UsingWalkspeedOverride) then
                                break
                            end
                            if (AttackName == 'Uppercut' and not Char.HookModel.Beam.Enabled) then
                                break
                            end
                            RunService.RenderStepped:Wait()
                        end
                        Box.Color = Color3.fromRGB(0, 0, 255)
                        TweenService:Create(Box, TweenInfo.new(time, Enum.EasingStyle.Linear), {Transparency = 1}):Play()
                        if (not iswsofe and AttackName ~= 'Uppercut') then
                            wait(time)
                        end
                        Box:Destroy()
                    end
                end
            end)
            -- auto block (anim)
            local KillerModel = GetClosestKiller(999)
            -- we detected sixer because her animation is faster than her sound, and we detect slasher because of behead using the same sound id
            if (KillerModel and not IsKiller() and table.find(Forsaken.Metas.AnimationMetas.AutoblockAnimations, track.Animation.AnimationId) and (not Catsaken.Flags.AutoblockSounds.CurrentValue or (KillerModel.Name == 'Slasher' and not Catsaken.Flags.DetectSlasherSounds.CurrentValue) or KillerModel.Name == 'Sixer') and LocalPlayer.Character.Name == 'Guest1337') then
                local TRoot = KillerModel:FindFirstChild('HumanoidRootPart')
                local LRoot = LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
                if Catsaken.Flags.QueryAutoblock.CurrentValue then
                    LRoot = LocalPlayer.Character:FindFirstChild('QueryHitbox')
                    TRoot = KillerModel:FindFirstChild('QueryHitbox')
                end
                if not LRoot or not TRoot then return end
                local mag = (LRoot.Position - TRoot.Position).Magnitude
                local startedtime = tick()
                while track.IsPlaying and tick() - startedtime <= Forsaken.HitboxesDuration do -- this is roughly the time that hitboxes stop working
                    if (HasAbilityReady("Block") and Catsaken.Flags.AutoBlockToggle.CurrentValue) then
                        if Counter(KillerModel, Root, track, tick()) then break end
                        wait()
                    end
                    RunService.RenderStepped:Wait()
                end
            end
        end)
    end)
    do
        local Killer = Forsaken.MainKiller
        if (Killer) then
            TrackAnimations(Killer)
            if (Killer:GetAttribute("Username") ~= LocalPlayer.Name) then
                AddBoxEsp(Killer, 'KillerEspColor', 'KillerEsp')
                AddHighlightEsp(Killer, 'KillerEspColor', 'HIFORSAKEN', true)
                labelshit(Killer:FindFirstChild('HumanoidRootPart'), 'KillerEspColor', 'KillerEsp')
            end
        end
    end
    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = Killers.ChildAdded:Connect(function(Killer)
        local w = tick()
        local fn = Killer:GetFullName()
        repeat task.wait() until Players:GetPlayerFromCharacter(Killer) or tick() - w >= 5
        if not Killer.Parent then return end
        if not Players:GetPlayerFromCharacter(Killer) then return warn(fn, 'is probably not a real killer') end
        TrackAnimations(Killer)
        if (not Killer:GetAttribute("Username") or Killer:GetAttribute("Username") == LocalPlayer.Name) then return end
        AddBoxEsp(Killer, 'KillerEspColor', 'KillerEsp')
        AddHighlightEsp(Killer, 'KillerEspColor', 'HIFORSAKEN', true)
        labelshit(Killer:WaitForChild('HumanoidRootPart'), 'KillerEspColor', 'KillerEsp')
    end)
    for _, Survivor in Forsaken.Survivors do
        TrackAnimations(Survivor,true)
        if (Survivor:GetAttribute("Username") == LocalPlayer.Name) then continue end
        AddBoxEsp(Survivor, 'SurvivorEspColor', 'SurvivorEsp', true)
        AddHighlightEsp(Survivor, 'SurvivorEspColor', 'HIFORSAKEN', true)
        labelshit(Survivor:FindFirstChild('HumanoidRootPart'), 'SurvivorEspColor', 'SurvivorEsp')
    end
    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = Survivors.ChildAdded:Connect(function(Survivor)
        TrackAnimations(Survivor,true)
        if (Survivor:GetAttribute("Username") == LocalPlayer.Name) then return end
        AddBoxEsp(Survivor, 'SurvivorEspColor', 'SurvivorEsp', true)
        AddHighlightEsp(Survivor, 'SurvivorEspColor', 'HIFORSAKEN', true)
        labelshit(Survivor:WaitForChild('HumanoidRootPart'), 'SurvivorEspColor', 'SurvivorEsp')
    end)
    for _, Entity in workspace.Map.Ingame:GetChildren() do
        if (Entity.Name ~= 'PizzaDeliveryRig' and Entity.Name ~= '1x1x1x1Zombie') then continue end
        AddBoxEsp(Entity, 'EntityEspColor', 'EntityEsp')
        if Catsaken.Flags.EntityEsp.CurrentValue then
            AddHighlightEsp(Entity, 'EntityEspColor', 'HIFORSAKEN', true)
        end
        labelshit(Entity:FindFirstChild('HumanoidRootPart'), 'EntityEspColor', 'EntityEsp')
    end
    local lastdetonate = 0
    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = workspace.Map.Ingame.ChildAdded:Connect((function(v)
        (function()
            if v.Name == '007n7' then
                local r = v:WaitForChild('HumanoidRootPart')
                if not r then return warn('OMFG', v.PrimaryPart) end
                AddBoxEsp(v, 'CloneEspColor', 'CloneEsp')
                if Catsaken.Flags.CloneEsp.CurrentValue then
                    AddHighlightEsp(v, 'CloneEspColor', 'HIFORSAKEN', true)
                end
                labelshit(r, 'CloneEspColor', 'CloneEsp')
                v:SetAttribute('clone', true)
                local caller = v:GetAttribute('Username')
                local Root = Players[caller].Character.HumanoidRootPart
                if _G.UNLOCK_CD_ESP and Catsaken.Flags.CooldownEsp.CurrentValue then
                    -- nothing to add here :)
                end
                if caller == LocalPlayer.Name then
                    Forsaken.Has007n7Clone = v
                    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = v.Destroying:Once(function()
                        Forsaken.Has007n7Clone = nil
                    end)
                else
                    if (Catsaken.Flags.AntiClone007n7.CurrentValue) then
                        v:Destroy()
                        warn('destroyed a fake clone')
                        if not Catsaken.Flags.Antis_EnableNotifications.CurrentValue or Forsaken.GameState ~= 1 then return end
                        Rayfield:Notify({Title = `Anti Clone`, Content = `Deleted a 007n7 clone`, Duration = 6, Image = 'ban'})
                    end
                end
            end
        end)();
        (function()
            if (IsKiller() and v.Name == 'Voidstar') then
                local connection; connection = RunService.Heartbeat:Connect(function()
                    if (Catsaken.Flags.AutoNova.CurrentValue and tick() - lastdetonate >= 1 and (function()
                        for _, s in ipairs(Forsaken.Survivors) do
                            if (s:FindFirstChild('HumanoidRootPart') and s ~= LocalPlayer.Character) then
                                if ((v.Position - s.HumanoidRootPart.Position).Magnitude <= (NoliConfig.NovaExplosionRadius / 2)-3) then
                                    return true
                                end
                            end
                        end
                    end)()) then
                        print('triggering nova')
                        lastdetonate = tick()
                        NetworkModule:FireServerConnection("UseActorAbility", "REMOTE_EVENT", 'Nova')
                    end
                end)
                Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = v:GetPropertyChangedSignal("Parent"):Once(function()
                    connection:Disconnect()
                end)
            end
        end)();
        if (v.Name ~= 'PizzaDeliveryRig' and v.Name ~= '1x1x1x1Zombie') then return end
        AddBoxEsp(v, 'EntityEspColor', 'EntityEsp')
        if Catsaken.Flags.EntityEsp.CurrentValue then
            AddHighlightEsp(Entity, 'EntityEspColor', 'HIFORSAKEN', true)
        end
        labelshit(v:WaitForChild('HumanoidRootPart'), 'EntityEspColor', 'EntityEsp')
    end))

    function IsAiming(origin, look, target, tol)
        local unit = look.Unit:Dot((target - origin).Unit)
        return unit >= tol
    end

    function VoidRushIsDangerous()
        if Forsaken.GameState ~= 1 then return end
        local Killer = Forsaken.MainKiller
        if (Killer and Killer:GetAttribute("VoidRushState") == 'Dashing') then
            local LRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
            local Root = Killer:FindFirstChild('HumanoidRootPart')
            if Catsaken.Flags.QueryAutoblock.CurrentValue then
                LRoot = LocalPlayer.Character.QueryHitbox
                Root = Killer.QueryHitbox
            end
            if (Root and LRoot) then
                return IsFacing2(LRoot, Root), Killer
            end
        end
    end

    function OverrideIsDangerous()
        if (Forsaken.GameState ~= 1) then return end
        local LRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
        if (not LRoot) then return end
        local k = Forsaken.MainKiller
        local Root = k and k:FindFirstChild('HumanoidRootPart')
        local RealRoot = Root
        if (not Root) then return end
        if Catsaken.Flags.QueryAutoblock.CurrentValue then
            LRoot = LocalPlayer.Character:FindFirstChild('QueryHitbox')
            Root = k:FindFirstChild('QueryHitbox')
        end
        if (not Root or not LRoot) then return end
        if (k and Forsaken.UsingWalkspeedOverride and k.Name == 'c00lkidd' and (Root.Position - LRoot.Position).magnitude <= 30) then
            if (not Root) then return end
            if IsFacing2(LRoot, Root) then
                return true, k
            else
                local lv = RealRoot:FindFirstChild('LinearVelocity')
                local ld = lv and lv.LineDirection
                if ld then
                    return IsAiming(Root.Position, ld, LRoot.Position, 0.906), k
                end
            end
        end
    end

    PlayerTab:CreateSection('Player related settings')

    function NeedToEscapeOrReel()
        local UI = TemporaryUI:FindFirstChild("QTE")
        return UI ~= nil and UI:FindFirstChild('Zone3') == nil
    end

    function Check()
        for _, Object in TemporaryUI:GetChildren() do
            if (Object.Name == '1x1x1x1Popup') then
                Object:Destroy()
            end
        end
    end

    function SuperSpecialFemboyNotifyOWO(...)
        if not Catsaken.Flags.SpectateDetectorNotifications.CurrentValue then return end
        return Rayfield:Notify(...)
    end

    do
        local gui = Instance.new("ScreenGui")
        gui.Name = "SpectatorsGui"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.Parent = gethui()

        local label = Instance.new("TextLabel")
        label.BackgroundTransparency = 1
        label.AnchorPoint = Vector2.new(0.5, 1)
        label.Position = UDim2.new(0.5, 0, 1, -20)
        label.Size = UDim2.new(0, 0, 0, 20)
        label.AutomaticSize = Enum.AutomaticSize.X
        label.Font = Enum.Font.Gotham
        label.TextSize = 14
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextStrokeColor3 = Color3.new(0, 0, 0)
        label.TextStrokeTransparency = 0
        label.Visible = false
        label.Parent = gui

        function UpdateSpectators()
            local names = GetSpectators()
            label.Visible = Catsaken.Flags.SpectateDetector.CurrentValue and names ~= ""
            label.Text = "Spectators: " .. names
        end

        PlayerTab:CreateToggle({
            Name = 'Spectate detector',
            CurrentValue = true,
            Flag = 'SpectateDetector',
            Callback = UpdateSpectators()
        })
        PlayerTab:CreateToggle({
            Name = '└── Notify',
            CurrentValue = true,
            Flag = 'SpectateDetectorNotifications',
            Callback = NULL,
            TextMode = true
        })
    end

    local playerspectatenotifs = {}
    function track_spectate(plr)
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = plr:GetAttributeChangedSignal('SpectateTargetUserId'):Connect(function()
            UpdateSpectators()
            local is_spectating
            if playerspectatenotifs[plr] then
                playerspectatenotifs[plr].Close()
            end
            if plr:GetAttribute('SpectateTargetUserId') == LocalPlayer.UserId then
                is_spectating = true
                task.spawn(function()
                    if not is_spectating then return end
                    while plr:GetAttribute('SpectateTargetUserId') == LocalPlayer.UserId do wait() end
                    if not Catsaken.Flags.SpectateDetector.CurrentValue then return end
                    playerspectatenotifs[plr] = SuperSpecialFemboyNotifyOWO({Title = 'Spectate detector', Content = string.format('<font color=%s>%s</font> stopped spectating you', "\"rgb(0, 255, 0)\"", plr.Name), Duration = 12, Image = 'triangle-alert', NoQueue = true})
                end)
                if Catsaken.Flags.SpectateDetector.CurrentValue then
                    playerspectatenotifs[plr] = SuperSpecialFemboyNotifyOWO({Title = 'Spectate detector', Content = string.format('<font color=%s>%s</font> is spectating you!', "\"rgb(255, 0, 0)\"", plr.Name), Duration = 12, Image = 'triangle-alert', NoQueue = true})
                end
            end
        end)
    end
    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = Players.PlayerAdded:Connect(track_spectate)
    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = Players.PlayerRemoving:Connect(function()
        task.defer(UpdateSpectators)
    end)
    for i, plr in ipairs(Players:GetPlayers()) do
        track_spectate(plr)
        if plr:GetAttribute('SpectateTargetUserId') == LocalPlayer.UserId and Catsaken.Flags.SpectateDetector.CurrentValue then
            SuperSpecialFemboyNotifyOWO({Title = 'Spectate detector', Content = string.format('<font color=%s>%s</font> is spectating you!', "\"rgb(255, 0, 0)\"", plr.Name), Duration = 12, Image = 'triangle-alert', NoQueue = true})
        end
    end
    UpdateSpectators()

    PlayerTab:CreateToggle({
        Name = 'Auto remove popups',
        CurrentValue = false,
        Flag = 'AutoClearPopups',
        Callback = function(Callback)
            if (Callback) then
                Check()
            end
        end
    })

    PlayerTab:CreateToggle({
        Name = 'Auto unsprint',
        CurrentValue = false,
        Flag = 'AutoUnsprint',
        Callback = function(State)
            if State then
                RenderStepped.add('AutoUnsprint', (function(_, Char) 
                    if not Char then return end
                    if ((Char.Parent == Killers and Catsaken.Flags.AI_Killer_Toggle.CurrentValue) or (not Catsaken.Flags.AI_Survivor_Toggle.CurrentValue or LocalPlayer.Character.Parent ~= Survivors)) and not Catsaken.Flags.UnlimitedRunning.CurrentValue then
                        if SprintModule.Stamina <= 1 then
                            Forsaken:Sprint(false)
                        end
                    end
                end))
            else
                RenderStepped.disconnect('AutoUnsprint')
            end
        end,
        ToolTip = 'Unsprints at 1 stamina to avoid the penalty. Does nothing if infinite stamina is enabled'
    })

    PlayerTab:CreateToggle({
        Name = 'Always sprint',
        CurrentValue = false,
        Flag = 'AutoSprint',
        Callback = NULL
    })

    PlayerTab:CreateToggle({
        Name = 'No sprint tweening',
        CurrentValue = false,
        Flag = 'NoSprintTween',
        Callback = function(state)
            if state then
                RenderStepped.add('NoSprintTween', function(_, char)
                    if SprintModule.__currentSpeedTween and char and char:FindFirstChild('Humanoid') and SprintModule.IsSprinting then
                        SprintModule.__currentSpeedTween:Cancel()
                        SprintModule.__currentSpeedTween = nil
                        SprintModule.__speedMultiplier.Value = (SprintModule.CurrentSprintSpeed or SprintModule.SprintSpeed) / (char.Humanoid:GetAttribute('BaseSpeed') or 16)
                    end
                end)
            else
                RenderStepped.disconnect('NoSprintTween')
            end
        end,
        ToolTip = 'Makes it so you when you sprint you immediately have full sprint speed instead of gradually getting faster'
    })

    PlayerTab:CreateToggle({
        Name = 'Togglable sprint',
        CurrentValue = false,
        Flag = 'ToggleSprintPC',
        Callback = NULL,
        ToolTip = 'Allows you to toggle sprint on/off instead of holding, For PC/Console users'
    })

    PlayerTab:CreateToggle({
        Name = 'No slowdown',
        CurrentValue = false,
        Flag = 'NoSlowdown',
        Callback = function()
            task.spawn(function()
                while wait() and Catsaken.Flags.NoSlowdown.CurrentValue do
                    if (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('SpeedMultipliers')) then
                        for _, Mul in ipairs(LocalPlayer.Character.SpeedMultipliers:GetChildren()) do
                            if (not HasAbility(Mul.Name) and Mul.Value < 1) then
                                warn("Changing slowness effect: ", Mul)
                                Mul.Value = 1
                                if not Mul:GetAttribute('gaveconnection') then
                                    Mul:SetAttribute('gaveconnection', true)
                                    local con; con = Mul:GetPropertyChangedSignal('Value'):Connect(function()
                                        Mul.Value = 1
                                    end)
                                    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = Mul.Destroying:Once(function()
                                        con:Disconnect()
                                        print('the slowness affect has been destroyed')
                                    end)
                                    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = con
                                end
                            end
                        end
                    end
                end
            end)
        end
    })

    PlayerTab:CreateToggle({
        Name = 'No slowdown from abilitys',
        CurrentValue = false,
        Flag = 'NoAbilitySlowdown',
        Callback = function()
            task.spawn(function()
                while wait() and Catsaken.Flags.NoAbilitySlowdown.CurrentValue do
                    if (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('SpeedMultipliers')) then
                        for _, Mul in LocalPlayer.Character.SpeedMultipliers:GetChildren() do
                            if (HasAbility(Mul.Name) and Mul.Value < 1) then
                                warn("Changing ability slowness effect: ", Mul)
                                Mul.Value = 1
                                if not Mul:GetAttribute('gaveconnection') then
                                    Mul:SetAttribute('gaveconnection', true)
                                    local con; con = Mul:GetPropertyChangedSignal('Value'):Connect(function()
                                        Mul.Value = 1
                                    end)
                                    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = Mul.Destroying:Once(function()
                                        con:Disconnect()
                                        print('the slowness affect has been destroyed')
                                    end)
                                    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = con
                                end
                            end
                        end
                    end
                end
            end)
        end
    })

    PlayerTab:CreateToggle({
        Name = 'Device spoofer',
        CurrentValue = false,
        Flag = 'DeviceSpoofer',
        Callback = function(Callback)
            if Callback and Catsaken.Flags.ServerDeviceSpooferValue.CurrentOption[1] then
                NetworkModule:FireServerConnection("SetDevice", "REMOTE_EVENT", Catsaken.Flags.ServerDeviceSpooferValue.CurrentOption[1])
            else
                NetworkModule:FireServerConnection("SetDevice", "REMOTE_EVENT", RealDevice)
            end
        end,
        ToolTip = 'It is normal that your real device will show in the player list, but only to you; to everyone else, it appears as the "Server device", and the game treats you as if you are on "Client device"'
    })

    PlayerTab:CreateDropdown({
        Name = '└── Server device',
        Options = {'PC', 'Mobile', 'Console', 'Unknown'},
        CurrentOption = {RealDevice},
        MultipleOptions = false,
        Flag = 'ServerDeviceSpooferValue',
        Callback = function(Options)
            if Catsaken.Flags.DeviceSpoofer.CurrentValue then
                NetworkModule:FireServerConnection("SetDevice", "REMOTE_EVENT", Options[1])
            end
        end
    })

    PlayerTab:CreateDropdown({
        Name = '└── Client device',
        Options = {'PC', 'Mobile', 'Console'},
        CurrentOption = {RealDevice},
        MultipleOptions = false,
        Flag = 'ClientDeviceSpooferValue',
        Callback = NULL
    })

    do
        local OldGetDevice; OldGetDevice = hookfunction(DeviceModule.GetPlayerDevice, newcclosure(function(self)
            if Catsaken.Flags.ToggleSprintPC.CurrentValue then
                local trace = debug.traceback()
                if trace:find('Sprinting:251') then
                    return SprintModule.IsSprinting and 'Mobile' or OldGetDevice(self)
                end
            end
            if Catsaken.Flags.DeviceSpoofer.CurrentValue then
                return Catsaken.Flags.ClientDeviceSpooferValue.CurrentOption[1]
            end
            return OldGetDevice(self)
        end))
    end

    PlayerTab:CreateToggle({
        Name = 'Always show sidebar',
        CurrentValue = false,
        Flag = 'SidebarVisibility',
        Callback = function(Callback)
            if Callback then
                RenderStepped.add('SidebarVisibility', (function() 
                    if (SidebarHandler.MenusHidden) then
                        if (PlayerInfoUI) then
                            PlayerInfoUI.Position = UDim2.new(0, 100, 1, -70)
                        end
                        SidebarHandler:ToggleSidebarButtons(true)
                    end
                end), 0.5)
            else
                RenderStepped.disconnect('SidebarVisibility')
                if Forsaken.GameState == 1 then
                    if (PlayerInfoUI) then
                        PlayerInfoUI.Position = UDim2.new(0, 20, 1, -20)
                        SidebarHandler:ToggleSidebarButtons(false)
                    end
                end
            end
        end
    })

    do
        PlayerTab:CreateToggle({
            Name = 'Always show chat',
            CurrentValue = false,
            Flag = 'AlwaysShowChat',
            Callback = function(State)
                if State then
                    RenderStepped.add('AlwaysShowChat', (function() 
                        TextChatService:FindFirstChildOfClass("ChatWindowConfiguration").Enabled = true
                    end), 0.5)
                else
                    RenderStepped.disconnect('AlwaysShowChat')
                    if Forsaken.GameState == 1 then
                        TextChatService:FindFirstChildOfClass("ChatWindowConfiguration").Enabled = false
                    end
                end
            end
        })
    end

    PlayerTab:CreateToggle({
        Name = 'Always show player list',
        CurrentValue = false,
        Flag = 'PlayerlistVisibility',
        Callback = function(Callback)
            if Callback then
                RenderStepped.add('PlayerlistVisibility', (function() 
                    if not PlayerlistHandler.ListEnabled then
                        PlayerlistHandler:TogglePlayerList(true,true)
                    end
                end), 0.5)
            else
                RenderStepped.disconnect('PlayerlistVisibility')
                if Forsaken.GameState == 1 then
                    return PlayerlistHandler:TogglePlayerList(false,true)
                end
            end
        end
    });

    ((function() 
        local toggleState = false
        local originalValues = {}
        local paths = {
            "HideKillerWins",
            "HidePlaytime",
            "HideSurvivorWins"
        }
        local function saveOriginals(player)
            if not originalValues[player.UserId] then
                originalValues[player.UserId] = {}
            end;
            for _, key in ipairs(paths) do
                local value = player:WaitForChild('PlayerData'):WaitForChild('Settings'):WaitForChild('Privacy'):FindFirstChild(key)
                originalValues[player.UserId][key] = value.Value
            end
        end;
        local function reveal(player)
            for _, key in ipairs(paths) do
                local value = player:WaitForChild('PlayerData'):WaitForChild('Settings'):WaitForChild('Privacy'):FindFirstChild(key)
                value.Value = false
            end
        end;
        local function restore(player)
            if originalValues[player.UserId] then
                for key, val in pairs(originalValues[player.UserId]) do
                    local value = player:WaitForChild('PlayerData'):WaitForChild('Settings'):WaitForChild('Privacy'):FindFirstChild(key)
                    value.Value = val
                end
            end
        end;
        local function hiddenStatsFunc(disable)
            for _, player in ipairs(Players:GetPlayers()) do
                if disable then
                    saveOriginals(player)
                    reveal(player)
                else
                    restore(player)
                end
            end
        end;
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = Players.PlayerAdded:Connect(function(player)
            if toggleState == true then
                saveOriginals(player)
                reveal(player)
            end
        end)
        PlayerTab:CreateToggle({
            Name = 'Privacy bypass',
            CurrentValue = false,
            Flag = 'PrivacyBypass',
            Callback = function(value)
                toggleState = value;
                hiddenStatsFunc(value)
            end,
            ToolTip = 'Let\'s you see players stats, even when they are hidden'
        })
    end))()

    do
        local PWC = Forsaken.NetworkConnections.PlayWinnerCutscene
        local RealPWCFunc = clonefunction(PWC.Callback)
        PlayerTab:CreateToggle({
            Name = 'Disable winner cutscene',
            CurrentValue = false,
            Flag = 'AutoLobby',
            Callback = function(Callback)
                if Callback then
                    PWC.Callback = function()
                        print('skipped cutscene of winner')
                    end
                else
                    PWC.Callback = RealPWCFunc
                end
            end
        })

        local StatusContainer = PlayerGui.MainUI.StatusContainer
        PlayerTab:CreateToggle({
            Name = 'Reveal hallucination status',
            CurrentValue = false,
            Flag = 'RevealHallucinationStatus',
            Callback = function(Bool)
                if StatusContainer:FindFirstChild('Hallucination') then
                    StatusContainer.Hallucination.Visible = Bool
                end
            end
        })
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = StatusContainer.ChildAdded:Connect(function(v)
            if v.Name == 'Hallucination' and Catsaken.Flags.RevealHallucinationStatus.CurrentValue then
                v.Visible = true
            end
        end)
    end

    PlayerTab:CreateSection('Player abilitys')

    task.spawn(function()
        local MagicVar
        while (wait(.1)) do
            if Unloaded then return end
            xpcall((function() 
                if (Catsaken.Flags.NosferatuMinigame.CurrentValue or Catsaken.Flags.AutoNosferatuReel.CurrentValue) then
                    if (NeedToEscapeOrReel()) then
                        if (IsKiller()) then
                            if (not Catsaken.Flags.AutoNosferatuReel.CurrentValue) then
                                return
                            end
                        else
                            if (not Catsaken.Flags.NosferatuMinigame.CurrentValue) then
                                return
                            end
                        end
                        local Arg = (IsKiller() and LocalPlayer.Name or GetKillerUsername()) .. 'NosHookQTE'
                        NetworkModule:FireServerConnection(Arg, "REMOTE_EVENT", true) -- voidsaken my beloved
                        local w1 = Catsaken.Flags.AutoNosEscapeTimeMin.CurrentValue/100
                        local w2 = Catsaken.Flags.AutoNosEscapeTimeMax.CurrentValue/100
                        local r1 = (w1 > 0 and w2 > 0) and (RandomNumber(w1, w2)/10) or 0
                        if r1 ~= 0 then
                            wait(r1)
                        else
                            RunService.RenderStepped:Wait()
                        end
                        if (not MagicVar) then
                            task.spawn(function()
                                MagicVar = true -- prevent multiple notifications
                                repeat wait() until not NeedToEscapeOrReel()
                                if (IsKiller()) then
                                    Rayfield:Notify({Title = 'Blood Hook', Content = 'Automatically reeled survivor', Duration = 6, Image = 'droplet'})
                                else
                                    Rayfield:Notify({Title = 'Blood Hook', Content = 'Successfully escaped', Duration = 5, Image = 'droplet'})
                                end
                                MagicVar = false
                            end)
                        end
                    else
                        wait(0.05)
                    end
                end
            end), function(err)
                warn('error in nos auto qte:', tostring(err))
                wait()
            end)
        end
    end)

    function GetCharges()
        local Suc, Res = pcall(function() if (HasAbility('Shoot')) then
            return tonumber(PlayerGui.MainUI.AbilityContainer.Shoot.Charges.Text)
        end end)
        if not Suc then return 9e9 end
        return Res or 9e9
    end

    do
        local LastFlip = 0
        PlayerTab:CreateToggle({
            Name = 'Auto flip coin',
            CurrentValue = false,
            Flag = 'AutoCoinFlip',
            Callback = function()
                task.spawn((function() 
                    while wait() and (Catsaken.Flags.AutoCoinFlip.CurrentValue) do
                        if (GetCharges() < Catsaken.Flags.MaxCharges.CurrentValue and HasAbilityReady('CoinFlip') and (tick() - LastFlip >= 2.5)) then
                            NetworkModule:FireServerConnection("UseActorAbility", "REMOTE_EVENT", 'CoinFlip')
                            LastFlip = tick()
                        end
                    end
                end))
            end
        })
    end

    PlayerTab:CreateSlider({
        Name = '└── Max charges',
        Range = {1, 3},
        Increment = 1,
        StrictIncrement = true,
        Suffix = '',
        CurrentValue = 1,
        Flag = 'MaxCharges',
        Callback = NULL
    })

    local OldAzureQTE; OldAzureQTE = hookfunction(AzureQTE.new, newcclosure(function(self, vine)
        local QTE = OldAzureQTE(self, vine)
        task.spawn(function()
            if Catsaken.Flags.InfiniteDisarmAttempts.CurrentValue then
                QTE.FailedAttempts = -math.huge
                warn("patched FailedAttempts")
            end
            if Catsaken.Flags.AutoDisarmMinigame.CurrentValue then
                local wt = RandomNumber(Catsaken.Flags.AutoDisarmTimeMin.CurrentValue*10, Catsaken.Flags.AutoDisarmTimeMax.CurrentValue*10)/10
                task.spawn(function()
                    setthreadidentity(8)
                    Rayfield:Notify({Title = 'Auto Disarm', Content = string.format('Disarm time: %1.fs', wt), Duration = wt-0.1, Image = 'loader-circle'})
                end)
                wait(wt)
                QTE.Progress = 100
                QTE:Destroy()
                task.spawn(function()
                    setthreadidentity(8)
                    Rayfield:Notify({Title = 'Auto Disarm', Content = 'The disarm minigame was skipped successfully.', Duration = 7, Image = 'check'})
                end)
            end
        end)
        return QTE
    end))

    PlayerTab:CreateToggle({
        Name = 'TP Slash',
        CurrentValue = false,
        Flag = 'TPSlash',
        Callback = NULL,
        ToolTip = 'Teleports you behind the killer when slashing as shedletsky (no visible teleport on your screen, but others do see it)'
    })

    PlayerTab:CreateToggle({
        Name = 'TP One Shot',
        CurrentValue = false,
        Flag = 'TPOneShot',
        Callback = NULL,
        ToolTip = 'Teleports you behind the killer when shooting (no visible teleport on your screen, but others do see it)'
    })

    PlayerTab:CreateToggle({
        Name = 'Auto chicken',
        CurrentValue = false,
        Flag = 'AutoChicken',
        Callback = function(state)
            if state then
                RenderStepped.add('AutoChicken', (function() 
                    if (HasAbilityReady("FriedChicken") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")) then
                        if (LocalPlayer.Character.Humanoid.Health <= Catsaken.Flags.AutoChickenHealth.CurrentValue) then
                            local ClosestKiller = GetClosestKiller(5000)
                            if ((not Catsaken.Flags.AutoChickenFar.CurrentValue or not ClosestKiller) or (LocalPlayer.Character.HumanoidRootPart.Position - ClosestKiller.HumanoidRootPart.Position).magnitude >= 100) then
                                NetworkModule:FireServerConnection("UseActorAbility", "REMOTE_EVENT", 'FriedChicken')
                            end
                        end
                    end
                end), 0.4)
            else
                RenderStepped.disconnect('AutoChicken')
            end
        end
    })

    PlayerTab:CreateSlider({
        Name = '└── Health limit',
        Range = {1, 99},
        Increment = 1,
        Suffix = '',
        CurrentValue = 40,
        Flag = 'AutoChickenHealth',
        Callback = NULL
    })

    PlayerTab:CreateToggle({
        Name = '└── Only when far from killer',
        CurrentValue = false,
        Flag = 'AutoChickenFar',
        Callback = NULL,
        TextMode = true
    })

    PlayerTab:CreateToggle({
        Name = 'Stun spy',
        CurrentValue = false,
        Flag = 'StunSpy',
        Callback = NULL
    })

    PlayerTab:CreateToggle({
        Name = 'Reveal ability trajectory',
        CurrentValue = false,
        Flag = 'RevealTrajectory',
        ToolTip = 'Shows you the path of abilities like mass infection, entanglement, walkspeed override, etc. so you can dodge it easier',
        Callback = NULL
    })

    PlayerTab:CreateToggle({
        Name = 'Walk over digital footprint',
        CurrentValue = false,
        Flag = 'WalkOverDF',
        Callback = NULL
    })

    PlayerTab:CreateToggle({
        Name = 'Walk over trails',
        CurrentValue = false,
        Flag = 'WalkOverTrail',
        Callback = NULL
    })

    PlayerTab:CreateToggle({
        Name = 'Walk over nos puddles',
        CurrentValue = false,
        Flag = 'WalkOverPuddles',
        Callback = NULL
    })

    PlayerTab:CreateToggle({
        Name = 'Anti block',
        CurrentValue = false,
        Flag = 'Antiblock',
        ToolTip = 'Physically prevents your M1 from being sent if catsaken detects it\'s going to hit a player that IS CURRENTLY blocking',
        Callback = NULL
    })

    PlayerTab:CreateToggle({
        Name = 'Anti backstab',
        CurrentValue = false,
        Flag = 'Antibackstab',
        Callback = NULL
    })

    PlayerTab:CreateToggle({
        Name = 'Azure trap spoof',
        Callback = function(state)
            local GBR = AzureConfig.ConstructConfigs.GroundBulb.Radius
            local VR = AzureConfig.ConstructConfigs.Vine.Radius
            if state then
                while GUI.Toggles.AzureSpoof.Value and RunService.Heartbeat:Wait() do
                    if Forsaken.GameState == 1 then
                        local Char = LocalPlayer.Character
                        if not Char then continue end
                        local Root = Char:FindFirstChild('HumanoidRootPart')
                        if not Root then continue end
                        local Hum = Char:FindFirstChild('Humanoid')
                        if not Hum or Hum.Health <= 0 then continue end
                        local IsTrapped = false
                        for _, v in ipairs(Forsaken.AzureDebris) do
                            if v:FindFirstChild('RootPart') then
                                local Mag = (Root.Position - v.RootPart.Position).magnitude
                                local RequiredMag = (((v.Name == 'GroundBulb' or v.Name == 'GroundBulbModel') and GBR) or VR) + 5
                                if Mag <= RequiredMag then
                                    IsTrapped = true
                                    break
                                end
                            end
                        end
                        if IsTrapped then
                            local old = Root.Velocity
                            Root.Velocity = (Hum.MoveDirection * 12) * Vector3.new(1, 0, 1)
                            local co = coroutine.running()
                            Forsaken.AltSpoofedVelocity = old
                            RunService:BindToRenderStep('AzureSpoof', Enum.RenderPriority.First.Value, function()
                                RunService:UnbindFromRenderStep('AzureSpoof')
                                Forsaken.AltSpoofedVelocity = nil
                                Root.Velocity = old
                                task.spawn(co)
                            end)
                            coroutine.yield()
                        end
                    end
                end
            end
        end,
        ToolTip = 'Run over azure traps like vines and bulbs when <b>sprinting</b>',
        Flag = 'AzureSpoof',
        CurrentValue = false,
    })

    task.spawn((function() 
        while wait(0.1) do
            pcall(function()
                if Catsaken.Flags.WalkOverDF.CurrentValue then
                    for i, v in pairs(Forsaken.DoeDebris) do
                        if v:FindFirstChild('TouchInterest') then v.TouchInterest:Destroy() end
                    end
                end
            end)
            pcall(function()
                if Catsaken.Flags.WalkOverTrail.CurrentValue then
                    for i, v in pairs(Forsaken.DoeTrailDebris) do
                        if v:FindFirstChild('TouchInterest') then v.TouchInterest:Destroy() end
                    end
                end
            end)
            pcall(function()
                if Catsaken.Flags.WalkOverPuddles.CurrentValue then
                    for i, v in pairs(Forsaken.NosDebris) do
                        if v:FindFirstChild('TouchInterest') then v.TouchInterest:Destroy() end
                    end
                end
            end)
        end
    end))

    do
        local oldIsOnScreen
        oldIsOnScreen = hookfunction(Util.IsOnScreen, newcclosure(function(...)
            if (Catsaken.Flags.ProtectionBreakWall.CurrentValue) then
                if not LocalPlayer.Character or Forsaken.GameState ~= 1 or LocalPlayer.Character.Name ~= 'Dusekkar' then
                    return oldIsOnScreen(...)
                end
                return true
            end
            return oldIsOnScreen(...)
        end))
    end

    local oldFireserver
    local azureFiring = -9e9
    oldFireserver = hookfunction(NetworkModule.FireServerConnection, newcclosure(function(self, ...)
        if Unloaded then return oldFireserver(self, ...) end
        local args = {...}
        if args[1] == 'UpdateHeartbeatAsync' then
            return warn('yeah, no...')
        end
        if args[1] == 'SetDevice' and Catsaken.Flags.DeviceSpoofer.CurrentValue then
            args[3] = Catsaken.Flags.ServerDeviceSpooferValue.CurrentOption[1]
        elseif args[1] == (LocalPlayer.Name .. 'DusekkarCancel') and (Catsaken.Flags.ProtectionBreakWall.CurrentValue or Catsaken.Flags.ProtectionBreak.CurrentValue) then
            return
        elseif args[1] == 'SetSpectateTarget' and Catsaken.Flags.AntiDetectSpectate.CurrentValue and args[3] ~= nil then
            return
        elseif (args[1] == (LocalPlayer.Name .. '666Crashed') and Forsaken.PursuitTracker) then
            if (Catsaken.Flags.DemonicPursuitAntiCrash.CurrentValue) then
                repeat wait() until (tick() - Forsaken.PursuitTracker >= SixerConfig.PursuitLength)
            end
            if (Catsaken.Flags.DemonicPursuitHitboxTrail.CurrentValue) then
                return RunService:UnbindFromRenderStep('666PursuitCharge')
            else
                return oldFireserver(self, unpack(args))
            end
        elseif (args[1] == (LocalPlayer.Name .. 'NosAirDiveLand') and Catsaken.Flags.NosHitboxTrail.CurrentValue) then
            return warn('nos hitbox trail thing')
        elseif (Catsaken.Flags.VoidRushAntiCrash.CurrentValue and args[1] == (LocalPlayer.Name .. 'VoidRushCollision') and Forsaken.VoidRushTracker) then
            repeat wait() until (tick() - Forsaken.VoidRushTracker >= NoliConfig.VoidRushDashLength)
            return oldFireserver(self, unpack(args))
        elseif (args[1] == (LocalPlayer.Name .. 'C00lkiddCollision')) then
            return Catsaken.Flags.FlyOverride.CurrentValue and nil or oldFireserver(self, unpack(args))
        elseif (Catsaken.Flags.ChargeAntiCrash.CurrentValue and args[1] == (LocalPlayer.Name .. 'Guest1337Collision')) then
            return
        elseif (Catsaken.Flags.Antiblock.CurrentValue and args[1] == 'UseActorAbility') then
            local abilityName = args[3]
            if (abilityName == GetM1Name()) then
                local someoneblocking
                for i, v in pairs(Forsaken.Survivors) do
                    if v:GetAttribute('isblocking') and IsFacing(v.HumanoidRootPart, LocalPlayer.Character.HumanoidRootPart, 0.73) then
                        someoneblocking = true
                        warn("fucking guests...")
                    end
                end
                if someoneblocking then
                    setthreadidentity(8)
                    return Rayfield:Notify({Title = 'Anti block', Content = 'Prevented an attack against a block', Duration = 6, Image = 'shield'})
                end
            end
        end
        if (SilentAimValues['Enstrangle'] and tostring(LocalPlayer.Character) == 'Azure' and Catsaken.Flags.SilentAimToggle.CurrentValue and args[1] == (LocalPlayer.Name .. 'AzureUpdateCameraLookVector')) then
            local AzuresCuteFemboySurvivor = GetClosestSurvivor(60)
            local pos = AzuresCuteFemboySurvivor and AzuresCuteFemboySurvivor:FindFirstChild('HumanoidRootPart') and AzuresCuteFemboySurvivor.HumanoidRootPart.Position
            if pos then args[3] = pos end
        end
        if tostring(LocalPlayer.Character) == 'Azure' and args[1] == (LocalPlayer.Name .. 'AzureUpdateMouse') and _G.UNLOCK_AZURE_FEATUREZ then
            if Catsaken.Flags.AzureTentacleKick.CurrentValue then
                LocalPlayer.Character.HumanoidRootPart.Anchored = true
                task.spawn(function()
                    wait(2)
                    if tick() - azureFiring >= 1 then
                        LocalPlayer.Character.HumanoidRootPart.Anchored = false
                    end
                end)
                azureFiring = tick()
                args[3] = LocalPlayer.Character.HumanoidRootPart.Position - Vector3.new(0, 7000, 0)
            elseif Catsaken.Flags.AzureThrowVelocity.CurrentValue > 1 then
                args[3] = args[3] * (1 + (Catsaken.Flags.AzureThrowVelocity.CurrentValue / 10))
            end
        end
        return oldFireserver(self, unpack(args))
    end))

    local OldReplicate
    OldReplicate = hookfunction(CharacterReplication.Serialize, newcclosure(function(...)
        if (Forsaken.GameState ~= 1) then
            return OldReplicate(...)
        end
        if (tick() - Forsaken.RoundStart < 3) then
            return OldReplicate(...)
        end
        local Args = {...}
        if (typeof(Args[1]) ~= 'CFrame') then
            return OldReplicate(...)
        end
        if (typeof(Args[2]) ~= 'Vector3') then
            return OldReplicate(...)
        end
        if Forsaken.SpoofedVelocity then
            return OldReplicate(Args[1], Forsaken.SpoofedVelocity)
        end
        if Forsaken.AltSpoofedVelocity then
            return OldReplicate(Args[1], Forsaken.AltSpoofedVelocity)
        end
        return OldReplicate(...)
    end))

    function IsFacingBack(localRoot, targetRoot)
        local offset = localRoot.Position - targetRoot.Position
        local backDir = -targetRoot.CFrame.LookVector
        local backDist = offset:Dot(backDir)
        if (backDist <= 0 or backDist > 7) then
            return false
        end
        local closestPoint = backDir * backDist
        local sideDist = (offset - closestPoint).Magnitude
        return sideDist <= 3.5
    end

    task.spawn((function() 
        while wait() do
            if (Catsaken.Flags.AutoBackstab.CurrentValue) then
                local Root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
                local Killer = GetClosestKiller(15)
                if (Killer and Killer:FindFirstChild('HumanoidRootPart') and Root and HasAbilityReady('Dagger')) then
                    if (IsFacingBack(Root, Killer.HumanoidRootPart)) then
                        local Now = tick()
                        StartAimbotting(Killer, function()
                            NetworkModule:FireServerConnection("UseActorAbility", "REMOTE_EVENT", 'Dagger')
                            local Hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('Humanoid')
                            Hum:MoveTo(Killer.HumanoidRootPart.Position)
                            stareFunc(Killer)
                            return (tick() - Now <= 2) and (LocalPlayer.Character and LocalPlayer.Character.Parent == Survivors) and not HasNotification('stabbed')
                        end)
                    end
                end
            end
        end
    end))

    PlayerTab:CreateSection('Auto M1', 'Right')

    PlayerTab:CreateToggle({
        Name = 'Auto Slash/M1',
        CurrentValue = false,
        Flag = 'AutoUseM1',
        Callback = function()
            task.spawn((function() 
                while wait() and (Catsaken.Flags.AutoUseM1.CurrentValue) do
                    if HasAbilityReady(GetM1Name()) then
                        local M1Reach = Catsaken.Flags.AutoAutoM1Radius.CurrentValue and GetMaxM1Reach() or Catsaken.Flags.AutoM1Radius.CurrentValue
                        local M1Target = LocalPlayer.Character and (
                            (IsKiller() and GetClosestSurvivor(M1Reach)) or 
                            (LocalPlayer.Character.Name == 'Shedletsky' and GetClosestKiller(M1Reach))
                        )
                        if (M1Target and M1Target:GetAttribute('Invincible') ~= 1 and M1Target:FindFirstChild('HumanoidRootPart') and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('HumanoidRootPart') and not Forsaken:HasHitReg()) then
                            if ((not Catsaken.Flags.AutoM1FaceCheck.CurrentValue or Catsaken.Flags.Mouse1Aimbot.CurrentValue) or IsFacing(M1Target.HumanoidRootPart, LocalPlayer.Character.HumanoidRootPart, 0.73)) then
                                NetworkModule:FireServerConnection("UseActorAbility", "REMOTE_EVENT", GetM1Name())
                            end
                        end
                    end
                end
            end))
        end
    })

    PlayerTab:CreateToggle({
        Name = 'Face check',
        CurrentValue = true,
        Flag = 'AutoM1FaceCheck',
        Callback = NULL,
        TextMode = true,
        ToolTip = 'BYPASSED if M1 Assist is enabled because it automatically faces the survivor anyway'
    })

    PlayerTab:CreateSlider({
        Name = 'Radius',
        Range = {6, 15},
        Increment = 1,
        Suffix = '',
        CurrentValue = 10,
        Flag = 'AutoM1Radius',
        Callback = NULL
    })

    PlayerTab:CreateToggle({
        Name = 'Auto radius',
        CurrentValue = true,
        Flag = 'AutoAutoM1Radius',
        Callback = NULL,
        TextMode = true,
        ToolTip = 'Automatically get the reach of your M1 that changes for each killer, instead of one static setting'
    })

    -- animations!!!! everyones faavourite!!! <3333
    xpcall((function() 
        AnimationTab:CreateSection('Movement animations')
        local raw_walk_anims = {}
        local raw_run_anims = {}
        local raw_idle_anims = {}
        local raw_injured_walk_anims = {}
        local raw_injured_run_anims = {}
        local raw_injured_idle_anims = {}
        local killers = MainKillersPath
        local survivors = MainSurvivorsPath
        local formattedlookup = {}
        local categorized = {}
        local function yhwgd(fbd)
            fbd.Walk = {}
            fbd.Run = {}
            fbd.Idle = {}
            fbd.InjuredWalk = {}
            fbd.InjuredRun = {}
            fbd.InjuredIdle = {}
        end
        yhwgd(formattedlookup)
        yhwgd(categorized)
        function scan_runwalkidle(path,is_skin)
            local ch = path:GetChildren()
            for i = 1, #ch do
                local v = ch[i]
                if v.Name == 'Sixer' or v.Parent.Name == 'Sixer' then continue end
                if is_skin and v.Parent.Parent.Name == 'Skins' then
                    scan_runwalkidle(v,true)
                elseif v:IsA('Folder') and v:FindFirstChild('Config') then
                    local cfg = require(v.Config)
                    local formatted
                    if is_skin then
                        local thing = (v.Parent.Parent.Name == 'Killers' and killers or survivors)[v.Parent.Name]
                        local cfg2 = require(thing.Config)
                        formatted = string.format('%s (%s)', cfg2.DisplayName or thing.Name, cfg.DisplayName)
                    else
                        formatted = string.format('%s', cfg.DisplayName or v.Name)
                    end
                    local anims = cfg.Animations
                    if anims then
                        if anims.Walk and not table.find(raw_walk_anims, anims.Walk) then
                            formattedlookup.Walk[formatted] = anims.Walk
                            categorized.Walk[#categorized.Walk+1] = formatted
                        end
                        if anims.Run and not table.find(raw_run_anims, anims.Run) then
                            formattedlookup.Run[formatted] = anims.Run
                            categorized.Run[#categorized.Run+1] = formatted
                        end
                        if anims.Idle and not table.find(raw_idle_anims, anims.Idle) then
                            formattedlookup.Idle[formatted] = anims.Idle
                            categorized.Idle[#categorized.Idle+1] = formatted
                        end
                        if anims.InjuredWalk and not table.find(raw_injured_walk_anims, anims.InjuredWalk) then
                            formattedlookup.InjuredWalk[formatted] = anims.InjuredWalk
                            categorized.InjuredWalk[#categorized.InjuredWalk+1] = formatted
                        end
                        if anims.InjuredRun and not table.find(raw_injured_run_anims, anims.InjuredRun) then
                            formattedlookup.InjuredRun[formatted] = anims.InjuredRun
                            categorized.InjuredRun[#categorized.InjuredRun+1] = formatted
                        end
                        if anims.InjuredIdle and not table.find(raw_injured_idle_anims, anims.InjuredIdle) then
                            formattedlookup.InjuredIdle[formatted] = anims.InjuredIdle
                            categorized.InjuredIdle[#categorized.InjuredIdle+1] = formatted
                        end
                    end
                end
            end
        end
        scan_runwalkidle(killers)
        scan_runwalkidle(survivors)
        scan_runwalkidle(KillerSkinsPath,true)
        scan_runwalkidle(SurvivorSkinsPath,true)
        print(string.format(
            '[Animations] inserted: %d walk anims, %d run anims, %d idle anims, %d injured walk anims, %d injured run anims, %d injured idle anims',
            #categorized.Walk,
            #categorized.Run,
            #categorized.Idle,
            #categorized.InjuredWalk,
            #categorized.InjuredRun,
            #categorized.InjuredIdle
        ))
        local function okiedokie(n)
            local list = {'Default'}
            local tbl = categorized[n]
            for i = 1, #tbl do
                list[#list+1] = tbl[i]
            end
            return list
        end
        local function cachecallback(f)
            f = f[1]
            ContentProvider:PreloadAsync({formattedlookup[f]})
            print('cached', f)
        end
        AnimationTab:CreateLabel('Animations are FE — Everyone can see them like you do ' .. utf8.char(0x2705))
        AnimationTab:CreateToggle({
            Name = 'Replace run animations',
            CurrentValue = false,
            Flag = 'ReplaceRunAnims',
            Callback = NULL
        })
        AnimationTab:CreateDropdown({
            Name = 'Basic run',
            Options = okiedokie('Run'),
            CurrentOption = {'Default'},
            Flag = 'SelectedRunAnimation',
            Callback = cachecallback,
            Searchable = true
        })
        AnimationTab:CreateDropdown({
            Name = 'Injured run',
            Options = okiedokie('InjuredRun'),
            CurrentOption = {'Default'},
            Flag = 'SelectedInjuredRunAnimation',
            Callback = cachecallback,
            Searchable = true
        })
        AnimationTab:CreateToggle({
            Name = 'Replace walk animations',
            CurrentValue = false,
            Flag = 'ReplaceWalkAnims',
            Callback = NULL
        })
        AnimationTab:CreateDropdown({
            Name = 'Basic walk',
            Options = okiedokie('Walk'),
            CurrentOption = {'Default'},
            Flag = 'SelectedWalkAnimation',
            Callback = cachecallback,
            Searchable = true
        })
        AnimationTab:CreateDropdown({
            Name = 'Injured walk',
            Options = okiedokie('InjuredWalk'),
            CurrentOption = {'Default'},
            Flag = 'SelectedInjuredWalkAnimation',
            Callback = cachecallback,
            Searchable = true
        })
        AnimationTab:CreateToggle({
            Name = 'Replace idle animations',
            CurrentValue = false,
            Flag = 'ReplaceIdleAnims',
            Callback = NULL
        })
        AnimationTab:CreateDropdown({
            Name = 'Basic idle',
            Options = okiedokie('Idle'),
            CurrentOption = {'Default'},
            Flag = 'SelectedIdleAnimation',
            Callback = cachecallback,
            Searchable = true
        })
        AnimationTab:CreateDropdown({
            Name = 'Injured idle',
            Options = okiedokie('InjuredIdle'),
            CurrentOption = {'Default'},
            Flag = 'SelectedInjuredIdleAnimation',
            Callback = cachecallback,
            Searchable = true
        })
        AnimationTab:CreateToggle({
            Name = 'Fake injured animations',
            CurrentValue = false,
            Flag = 'FakeInjuredAnims',
            Callback = NULL
        })
        AnimationTab:CreateSection('Ghost animations')
        AnimationTab:CreateToggle({
            Name = 'Enable ghost animations',
            CurrentValue = false,
            Flag = 'GhostAnims',
            Callback = NULL
        })
        AnimationTab:CreateDivider()
        AnimationTab:CreateToggle({
            Name = 'Ghost M1 Animation',
            CurrentValue = false,
            Flag = 'GhostM1',
            Callback = NULL
        })
        local GhostValues = {}
        for i = 1, #Forsaken.Metas.GhostAnimationsOrder do
            local j = Forsaken.Metas.GhostAnimationsOrder[i]
            local v = Forsaken.Metas.GhostAnimations[j]
            local options = {}
            for ii, vv in ipairs(v) do
                options[ii] = vv.Flag:sub(#j+1, #vv.Flag)
            end
            AnimationTab:CreateDropdown({
                Name = j,
                Options = options,
                CurrentOption = {},
                Flag = j .. 'GhostAnimation',
                MultipleOptions = true,
                Callback = NULL,
                Searchable = true
            })
        end
        AnimationTab:CreateLabel('This section is not finished.')
        -- anim cache to not create new ones
        local ReplaceAnims = Env.CATSAKEN_ANIMS or {}
        Env.CATSAKEN_ANIMS = ReplaceAnims
        for _, name in ipairs({'Walk', 'Run', 'Idle'}) do
            local NewAnim = Instance.new("Animation")
            ReplaceAnims[name] = NewAnim
            ReplaceAnims['Injured' .. name] = NewAnim
        end
        function getselanim(n)
            return Catsaken.Flags['Selected' .. n .. 'Animation'].CurrentOption[1]
        end
        function uwubitch(Char)
            xpcall(function()
                local Root = Char and Char:WaitForChild('HumanoidRootPart', 7)
                if (not Root) then return end
                local Hum = Root and Char:WaitForChild("Humanoid", 7)
                if (not Hum) then return end
                local Animator = Hum:WaitForChild('Animator', 5)
                if (not Animator) then return end
                if not Char.Parent or Char.Parent == Spectators then return end
                local animations = (Forsaken:GetSkinConfig(Char) or {}).Animations
                if not animations then
                    animations = Forsaken:GetConfig(Char) and Forsaken:GetConfig(Char).Animations
                end
                if not animations then
                    return
                end
                local base_anims = table.clone(GET_UPVAL(ActorsModule.ApplySkinDataToActorInfo, 2))
                local local_run_anim = animations.Run or base_anims.Run
                local local_walk_anim = animations.Walk or base_anims.Walk
                local local_idle_anim = animations.Idle or base_anims.Idle
                -- currently no character has custom injured anims
                local local_injured_run_anim = base_anims.InjuredRun
                local local_injured_walk_anim = base_anims.InjuredWalk
                local local_injured_idle_anim = base_anims.InjuredIdle
                local function MakeConnection()
                    return Animator.AnimationPlayed:Connect(function(track)
                        if ReplaceAnims[track.Animation] then return end
                        local kind = nil
                        local replacement
                        if track.Animation.AnimationId == local_injured_run_anim  then
                            kind = 'InjuredRun'
                        end
                        if track.Animation.AnimationId == local_injured_walk_anim  then
                            kind = 'InjuredWalk'
                        end
                        if track.Animation.AnimationId == local_injured_idle_anim  then
                            kind = 'InjuredIdle'
                        end
                        if track.Animation.AnimationId == local_run_anim then
                            kind = 'Run'
                        end
                        if track.Animation.AnimationId == local_walk_anim then
                            kind = 'Walk'
                        end
                        if track.Animation.AnimationId == local_idle_anim then
                            kind = 'Idle'
                        end
                        if not kind then return end
                        local fakeinjure = Catsaken.Flags.FakeInjuredAnims.CurrentValue and (kind == 'Run' or kind == 'Walk' or kind == 'Idle')
                        if (
                        (kind:find('Idle') and not Catsaken.Flags.ReplaceIdleAnims.CurrentValue) or 
                        (kind:find('Run') and not Catsaken.Flags.ReplaceRunAnims.CurrentValue) or 
                        (kind:find('Walk') and not Catsaken.Flags.ReplaceWalkAnims.CurrentValue)) and not fakeinjure then
                            return
                        end
                        replacement = getselanim(kind)
                        if fakeinjure then
                            replacement = (kind == 'Run' and local_injured_run_anim) or (kind == 'Walk' and local_injured_walk_anim) or local_injured_idle_anim
                        else
                            if replacement == 'Default' then return end
                            if not replacement then return warn('hey!', track.Animation.AnimationId) end
                            replacement = formattedlookup[kind][replacement]
                        end
                        local oldp = track.Priority
                        track.Priority = Enum.AnimationPriority.Core
                        local NewAnim = ReplaceAnims[kind]
                        NewAnim.AnimationId = replacement
                        local Track = Hum:LoadAnimation(NewAnim)
                        Track.Priority = kind:find('Idle') and Enum.AnimationPriority.Idle or Enum.AnimationPriority.Movement
                        TrackingConnection:Disconnect()
                        Track:Play(0.15)
                        task.spawn(function()
                            while track.IsPlaying do
                                if kind:find('Run') then
                                    Track:AdjustSpeed(Hum.WalkSpeed / SprintModule.SprintSpeed)
                                elseif kind:find('Idle') then
                                    Track:AdjustSpeed(1)
                                elseif kind:find('Walk') then
                                    Track:AdjustSpeed(Hum.WalkSpeed / Hum:GetAttribute('BaseSpeed') or 12)
                                end
                                RunService.RenderStepped:Wait()
                            end
                            track.Priority = oldp
                            Track:Stop(0.15)
                        end)
                        TrackingConnection = MakeConnection()
                        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = TrackingConnection
                    end)
                end
                TrackingConnection = MakeConnection()
                Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = TrackingConnection
            end, function(err)
                warn('error in animations tracker func:', tostring(err))
            end)
        end
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = LocalPlayer.CharacterAdded:Connect(function(char)
            uwubitch(char)
        end)
        uwubitch(LocalPlayer.Character)
    end), function(err)
        warn('error in animation tab:', tostring(err))
    end);

    -- Map/World Shit
    MapTab:CreateSection('Map')

    MapTab:CreateToggle({
        Name = 'Spike noclip',
        CurrentValue = false,
        Flag = 'SpikeNoclip',
        Callback = function()
            task.spawn(function()
                for i, Spike in Forsaken.Spikes do
                    table.remove(Forsaken.Spikes, i)
                    Spike:Destroy()
                end
            end)
        end
    })

    if _G.UNLOCK_TP_ALL then
        MapTab:CreateButton({
            Name = 'Break match',
            ToolTip = 'Attempts to cause a loop teleport by deleting map tools. (requires non-dropped tools on ground)',
            Callback = function()
                if #Forsaken.Items > 0 then
                    local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
                    local hrp = character:WaitForChild("HumanoidRootPart")
                    local activeItems = {}

                    for _, item in ipairs(Forsaken.Items) do
                        if item and item.Parent and item:FindFirstChild('ItemRoot') and not item.ItemRoot.Anchored then
                            hrp.CFrame = item.ItemRoot.CFrame + Vector3.new(0, 1.5, 0)
                            wait(0.1)
                            table.insert(activeItems, item)
                            wait(0.3)
                        end
                    end

                    RunService.Heartbeat:Connect(function()
                        for _, item in ipairs(activeItems) do
                            if item and item.Parent and item:FindFirstChild('ItemRoot') and not item.ItemRoot.Anchored then
                                item.ItemRoot.AssemblyLinearVelocity = Vector3.new(99999, 99999, 99999)
                                item.ItemRoot.AssemblyAngularVelocity = Vector3.new(99999, 99999, 99999)
                            end
                        end
                    end)
                end
            end
        })
    end

    -- fullbright thingy
    MapTab:CreateToggle({
        Name = "Fullbright",
        CurrentValue = false,
        Flag = "Fullbright",
        Callback = function(state)
            FullbrightModule[state and 'Enable' or 'Disable']()
        end
    })
    MapTab:CreateToggle({
        Name = "Disable lobby blur",
        CurrentValue = false,
        Flag = "DisableLobbyBlur",
        Callback = function(state)
            if Forsaken.GameState == 0 then
                if not Lighting:FindFirstChild('DepthOfField') then
                    return warn('DisableLobbyBlur: hmmmmm')
                end
                Lighting.DepthOfField.Enabled = not state
            end
        end,
        ToolTip = 'Disable the depth of field effect in the lobby that forsaken added for no reason'
    })
    Forsaken.Disconnectables[#Forsaken.Disconnectables] = Lighting.ChildAdded:Connect(function(v)
        if Catsaken.Flags.DisableLobbyBlur.CurrentValue and v.Name == 'DepthOfField' then
            v.Enabled = false
        end
    end)
    -- Gb autofarm

    function SearchTool(Name)
        for _, Tool in Forsaken.Items do
            if (Tool.Name == Name and Tool.ItemRoot.Velocity.Magnitude <= 2) then
                return Tool
            end
        end
        return nil
    end

    function GrabTool(Tool,All)
        if (Forsaken.GameState ~= 1) then return end
        if (not Tool) then return end
        local Root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
        if (Catsaken.Flags.DisableAnticheat.CurrentValue or LocalPlayer.Character:GetAttribute('acbypass')) then return end
        if (not Root) then return end
        local ContainsItem = #LocalPlayer.Character:QueryDescendants("Tool#" .. Tool.Name) > 0
        if (LocalPlayer.Backpack:FindFirstChild(Tool.Name) or ContainsItem) then return end
        pcall(function()
            if (Root and Tool:FindFirstChild('ItemRoot')) then
                local OldCF = Root.CFrame
                Root.CFrame = Tool.ItemRoot.CFrame
                local Now = tick()
                repeat
                    local Prompt = Tool:FindFirstChild('ItemRoot') and Tool.ItemRoot:FindFirstChild('ProximityPrompt')
                    if (not Prompt) then return end
                    fireproximityprompt(Prompt)
                    wait()
                until tick() - Now >= 4 or Tool.Parent == LocalPlayer.Backpack or not Tool.Parent
                if (tick() - Now >= 4) then
                    return warn("timed out while picking up item")
                end
                Root.CFrame = OldCF
            end
        end)
    end

    function YoinkLoot(yEA)
        if (IsKiller()) then return end
        if (Forsaken.GameState ~= 1) then return end
        if IsGrabbingItems or IsGrabbingGears or DoingAllGenerators then return end
        if (Catsaken.Flags.AutoRomania.CurrentValue or yEA) then
            IsGrabbingItems = true
            xpcall(function()
                GrabTool(SearchTool('BloxyCola'),true)
                GrabTool(SearchTool('Medkit'),true)
            end, function(e)
                warn('error when grabbing items:', tostring(e))
            end)
            IsGrabbingItems = false
        end
    end

    GameStateChanged(function()
        if (Forsaken.GameState == 1 and not DoingAllGenerators) then
            pcall(YoinkLoot)
            pcall(YoinkGears)
        end
    end)

    -- Item related stuff
    MapTab:CreateSection('Items')

    function GrabMedkit()
        local Medkit = SearchTool('Medkit')
        if (not Medkit) then
            return warn('no medkit found')
        end
        GrabTool(Medkit)
    end

    function GrabCola()
        local Cola = SearchTool('BloxyCola')
        if (not Cola) then
            return warn('no bloxy cola found')
        end
        GrabTool(Cola)
    end

    local IsBringing
    local IsDeleting
    function BringItems()
        if (IsBringing or IsDeleting) then return end
        if (Forsaken.GameState ~= 1) then return end
        if (DoingAllGenerators) then return end
        IsBringing = true
        print('BringItems() result:', pcall(function()
            local mypos = LocalPlayer.Character.HumanoidRootPart.CFrame

            if #Forsaken.Items > 0 then
                local character = LocalPlayer.Character
                if not character then return end
                local hrp = character:WaitForChild("HumanoidRootPart", 2)
                if not hrp then return end
                local activeItems = {}

                for _, item in ipairs(Forsaken.Items) do
                    if item and item.Parent and item:FindFirstChild('ItemRoot') and not item.ItemRoot.Anchored then
                        local start = tick()
                        local connection; connection = RunService.Heartbeat:Connect(function()
                            if tick() - start >= 1 then
                                connection:Disconnect()
                            end
                            for _, item in ipairs(activeItems) do
                                if item and item.Parent and item:FindFirstChild('ItemRoot') and not item.ItemRoot.Anchored then
                                    item.ItemRoot.CFrame = mypos
                                    item.ItemRoot.Velocity = Vector3.zero
                                else
                                    connection:Disconnect()
                                end
                            end
                        end)
                        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = connection
                        hrp.CFrame = item.ItemRoot.CFrame + Vector3.new(0, 1.5, 0)
                        wait(0.1)
                        table.insert(activeItems, item)
                        wait(0.3)
                    end
                end
            else
                return Rayfield:Notify({Title = 'No', Content = 'There are not any items on the map to bring'})
            end
            LocalPlayer.Character.HumanoidRootPart.CFrame = mypos
        end))
        IsBringing = false
    end
    function DeleteItems()
        if (IsDeleting or IsBringing) then return end
        if (Forsaken.GameState ~= 1) then return end
        if (DoingAllGenerators) then return end
        IsDeleting = true
        print('DeleteItems() result:', pcall(function()
            local mypos = LocalPlayer.Character.HumanoidRootPart.CFrame

            if #Forsaken.Items > 0 then
                local character = LocalPlayer.Character
                if not character then return end
                local hrp = character:WaitForChild("HumanoidRootPart", 2)
                if not hrp then return end
                local activeItems = {}

                for _, item in ipairs(Forsaken.Items) do
                    if item and item.Parent and item:FindFirstChild('ItemRoot') and not item.ItemRoot.Anchored then
                        local start = tick()
                        local connection; connection = RunService.Heartbeat:Connect(function()
                            if tick() - start >= 1 then
                                connection:Disconnect()
                            end
                            for _, item in ipairs(activeItems) do
                                if item and item.Parent and item:FindFirstChild('ItemRoot') and not item.ItemRoot.Anchored then
                                    item.ItemRoot.CFrame = CFrame.new(0, -1000, 0)
                                    item.ItemRoot.Velocity = Vector3.zero
                                else
                                    connection:Disconnect()
                                end
                            end
                        end)
                        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = connection
                        hrp.CFrame = item.ItemRoot.CFrame + Vector3.new(0, 1.5, 0)
                        wait(0.1)
                        table.insert(activeItems, item)
                        wait(0.3)
                    end
                end
            else
                return Rayfield:Notify({Title = 'No', Content = 'There are not any items on the map to delete'})
            end
            LocalPlayer.Character.HumanoidRootPart.CFrame = mypos
        end))
        IsDeleting = false
    end

    MapTab:CreateButton({
        Name = 'Grab medkit',
        Callback = GrabMedkit
    })

    MapTab:CreateButton({
        Name = 'Grab bloxy cola',
        Callback = GrabCola
    })

    --[[MapTab:CreateButton({
        Name = 'Bring items',
        Callback = BringItems,
        ToolTip = 'It takes ahold of it, then teleports it. You can use this as killer. Works on all items that are on the map (not in inventory).'
    })

    MapTab:CreateButton({
        Name = 'Delete items',
        Callback = DeleteItems,
        ToolTip = 'It takes ahold of it, then deletes it. You can use this as killer. Works on all items that are on the map (not in inventory).'
    })]]

    MapTab:CreateToggle({
        Name = 'Auto pickup all items',
        CurrentValue = false,
        Flag = 'AutoRomania',
        Callback = function(State)
            if State then
                pcall(YoinkLoot)
            end
        end
    })

    MapTab:CreateToggle({
        Name = 'Auto pickup near items',
        CurrentValue = false,
        Flag = 'AutoPickCloseItems',
        Callback = function(State)
            if State then
                RenderStepped.add('AutoPickCloseItems', (function(_, Char) 
                    local Root = Char and Char:FindFirstChild('HumanoidRootPart')
                    if (Root) then
                        for _, Item in ipairs(Forsaken.Items) do
                            if (Item:FindFirstChild('ItemRoot') and Item.ItemRoot:FindFirstChild('ProximityPrompt')) then
                                if ((Item.ItemRoot.Position - Root.Position).Magnitude <= Item.ItemRoot.ProximityPrompt.MaxActivationDistance) then
                                    fireproximityprompt(Item.ItemRoot.ProximityPrompt)
                                end
                            end
                        end
                    end
                end), 0.1)
            else
                RenderStepped.disconnect('AutoPickCloseItems')
            end
        end
    })

    MapTab:CreateToggle({
        Name = 'Pickup items through walls',
        CurrentValue = false,
        Flag = 'ItemPromptWallbang',
        Callback = NULL
    })

    MapTab:CreateToggle({
        Name = 'Pickup items from further',
        CurrentValue = false,
        Flag = 'PickupReachExtend',
        Callback = NULL,
        ToolTip = 'Doubles how far you can pick up items from'
    })

    MapTab:CreateToggle({
        Name = 'Pickup gears from further',
        CurrentValue = false,
        Flag = 'GearPickupReachExtend',
        Callback = NULL,
        ToolTip = 'Doubles how far you can pick up gears from'
    })

    MapTab:CreateToggle({
        Name = 'Auto pickup all gears',
        CurrentValue = false,
        Flag = 'AutoGetGears',
        Callback = function(State)
            if State then
                pcall(YoinkGears)
            end
        end
    })

    MapTab:CreateToggle({
        Name = 'Auto pickup near gears',
        CurrentValue = false,
        Flag = 'AutoPickCloseGears',
        Callback = function(State)
            if State then
                RenderStepped.add('AutoPickCloseGears', (function(_, Char) 
                    if (LocalPlayer:GetAttribute('Gears') or 0) >= 5 then return end
                    local Root = Char and Char:FindFirstChild('HumanoidRootPart')
                    if (Root) then
                        for _, Gear in ipairs(Forsaken.GearsDebris) do
                            if (Gear:FindFirstChild('Root') and Gear:FindFirstChild('ProximityPrompt')) then
                                if ((Gear.Root.Position - Root.Position).Magnitude <= Gear.ProximityPrompt.MaxActivationDistance) then
                                    fireproximityprompt(Gear.ProximityPrompt)
                                end
                            end
                        end
                    end
                end), 0.1)
            else
                RenderStepped.disconnect('AutoPickCloseGears')
            end
        end
    })

    if (not IsMobile) then
        -- rayfield ur so shit haha
        MapTab:CreateKeybind({
            Name = 'Bring items',
            CurrentKeybind = (ShouldUseOldUI and '') or nil,
            HoldToInteract = false,
            CallOnChange = false,
            Flag = 'BringItemsKeybind',
            Callback = BringItems
        })
        MapTab:CreateKeybind({
            Name = 'Delete items',
            CurrentKeybind = (ShouldUseOldUI and '') or nil,
            HoldToInteract = false,
            CallOnChange = false,
            Flag = 'DeleteItemsKeybind',
            Callback = DeleteItems
        })
    end

    do
        MapTab:CreateSection('Killer')
        local KillerInfoLabel = MapTab:CreateLabel('Killer: @null [Skin]')
        MapTab:CreateButton({
            Name = 'Spectate killer',
            Callback = function()
                if IsKiller() then return end
                local Killer = Forsaken.MainKiller
                if Killer and Killer:FindFirstChild("Humanoid") then
                    if workspace.CurrentCamera.CameraSubject == Killer.Humanoid then
                        Rayfield:Notify({Title = `Spectate`, Content = 'Stopped spectating ' .. tostring(Killer), Duration = 6, Image = 'eye'})
                        workspace.CurrentCamera.CameraSubject = LocalPlayer.Character
                    elseif LocalPlayer.Character then
                        Rayfield:Notify({Title = `Spectate`, Content = 'Spectating ' .. tostring(Killer) .. ' click again to stop', Duration = 6, Image = 'eye'})
                        workspace.CurrentCamera.CameraSubject = Killer.Humanoid
                    end
                end
            end
        })

        MapTab:CreateButton({
            Name = 'Teleport to killer',
            Callback = function()
                local Killer = Forsaken.MainKiller
                if Killer and Killer:FindFirstChild("HumanoidRootPart") then
                    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                        LocalPlayer.Character.HumanoidRootPart.CFrame = Killer.HumanoidRootPart.CFrame
                    end
                end
            end
        })

        MapTab:CreateToggle({
            Name = 'Farm survivors',
            CurrentValue = false,
            Flag = 'AutoFarmSurvivors',
            Callback = function(Callback)
                task.spawn((function() 
                    while wait() do
                        pcall(function()
                            if (not Catsaken.Flags.AutoFarmSurvivors.CurrentValue) then
                                return
                            elseif (IsKiller()) then
                                local TargetSurvivor = Forsaken.Survivors[math.random(1, #Forsaken.Survivors)]
                                while TargetSurvivor.Parent and TargetSurvivor:FindFirstChild("Humanoid") and TargetSurvivor:FindFirstChild("HumanoidRootPart") and TargetSurvivor.Humanoid.Health > 0 do
                                    local rootcf = TargetSurvivor.HumanoidRootPart.CFrame
                                    LocalPlayer.Character.HumanoidRootPart.CFrame = rootcf
                                    NetworkModule:FireServerConnection("UseActorAbility", "REMOTE_EVENT", GetM1Name())
                                    wait()
                                    if (not Catsaken.Flags.AutoFarmSurvivors.CurrentValue) then
                                        return
                                    end
                                end
                            end
                        end)
                    end
                end))
            end,
            ToolTip = 'Fair warning - This is not an AI auto-hunt. It teleports to all players and slams the m1 key until it kills them.'
        })

        MapTab:CreateToggle({
            Name = 'Bypass killer walls',
            CurrentValue = false,
            Flag = 'BypassKillerWalls',
            Callback = (function(Callback) 
                if IsKiller() then return end
                for i, v in ipairs(workspace.Map:QueryDescendants("BasePart[CollisionGroup=Killers]")) do
                    v.CanCollide = not Callback
                end
            end),
            ToolTip = 'stand in a killer door for 3 seconds = KICK'
        })

        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = workspace.Map.DescendantAdded:Connect(function(v)
            if v:IsA('BasePart') and v.CollisionGroup == 'Killers' and Catsaken.Flags.BypassKillerWalls.CurrentValue then
                v.CanCollide = false
                if not v:FindFirstChild('PathfindingModifier') then
                    local modifier = Instance.new("PathfindingModifier")
                    modifier.Label = "Impassable"
                    modifier.Parent = v
                end
            end
        end)
        for i, v in ipairs(workspace.Map:QueryDescendants("BasePart[CollisionGroup=Killers]")) do
            if not v:FindFirstChild('PathfindingModifier') then
                local modifier = Instance.new("PathfindingModifier")
                modifier.Label = "Impassable"
                modifier.Parent = v
            end
        end

        MapTab:CreateSection('Survivors', 'Right')
        local SurvivorsNumLabel = MapTab:CreateLabel('Survivors: ' .. #Forsaken.Survivors)
        task.spawn((function() 
            while wait(0.5) do
                SurvivorsNumLabel:Set('Survivors: ' .. #Forsaken.Survivors)
                local K = Forsaken.MainKiller
                if K then
                    KillerInfoLabel:Set('Killer: @' .. K:GetAttribute('Username') .. ' [' .. K.Name .. ']')
                else
                    KillerInfoLabel:Set('Killer: None')
                end
            end
        end))
    end
    MapTab:CreateButton({
        Name = 'Teleport To Random Survivor',
        Callback = function()
            if #Forsaken.Survivors == 0 then return end
            local Target = #Forsaken.Survivors == 1 and Forsaken.Survivors[1].HumanoidRootPart
            if not Target then
                repeat
                    local Test = Forsaken.Survivors[math.random(1, #Forsaken.Survivors)]
                    if Test and Test ~= LocalPlayer.Character then
                        Target = Test:FindFirstChild("HumanoidRootPart")
                    end
                    wait()
                until Target or #Forsaken.Survivors < (IsKiller() and 1 or 2) or Unloaded
            end
            if Target then
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = Target.CFrame
                end
            end
        end
    })

    MapTab:CreateSection('Emotes', 'Left')
    do
        local emoteTable = {}
        local nameToModule = {}
        for _, v in pairs(ForsakenAssets.Emotes:GetChildren()) do
            local j = require(v)
            nameToModule[j.DisplayName] = j
            table.insert(emoteTable, j.DisplayName)
        end;
        table.sort(emoteTable)
        local emoteTrack
        MapTab:CreateDropdown({
            Name = 'Select emote',
            Options = emoteTable,
            CurrentOption = {emoteTable[1]},
            Flag = 'SelectedEmote',
            Callback = NULL,
            Searchable = true
        })
        MapTab:CreateButton({
            Name = 'Fake emote start/stop (NO vfx, NO sfx)',
            Callback = function()
                if emoteTrack and emoteTrack.IsPlaying then
                    emoteTrack:Stop()
                    emoteTrack:Destroy()
                    emoteTrack = nil
                else
                    local anim = Instance.new("Animation")
                    local emote = nameToModule[Catsaken.Flags.SelectedEmote.CurrentOption[1]]
                    local acid = emote.AssetID
                    anim.AnimationId = typeof(acid) == 'table' and acid[math.random(1, #acid)] or acid
                    local anim = LocalPlayer.Character.Humanoid:LoadAnimation(anim)
                    anim:Play()
                    emoteTrack = anim
                end
            end
        })
    end

    -- antis
    AntisTab:CreateSection('Anti affects')

    function HookEffect(Module, Name)
        xpcall(function()
            setthreadidentity(2)
            Forsaken.NetworkConnections.StatusRemoved.Callback(Name)
            setthreadidentity(9)
        end, function(err)
            warn('error removing effect', Name, 'in HookEffect')
        end)
        local Old
        Old = hookfunction(Module.Applied, newcclosure(function(...)
            setthreadidentity(2)
            task.spawn(function()
                setthreadidentity(8)
                if not Catsaken.Flags.Antis_EnableNotifications.CurrentValue then return end
                Rayfield:Notify({Title = `Anti {Name}`, Content = `Blocked a {Name} effect from happening`, Duration = 3, Image = 'ban'})
            end)
            setthreadidentity(2)
            coroutine.yield()
        end))
    end

    function RestoreEffect(Module, Name)
        if isfunctionhooked(Module.Applied) then
            restorefunction(Module.Applied)
        end
    end

    function CreateAntiFeatureCallback(Module, DisplayName, InternalName)
        return function(State)
            if State then
                HookEffect(Module, DisplayName)
            else
                RestoreEffect(Module, DisplayName, InternalName)
            end
        end
    end

    AntisTab:CreateToggle({
        Name = 'Anti slowness',
        CurrentValue = false,
        Flag = 'AntiSlowness',
        Callback = CreateAntiFeatureCallback(Effects_Slowness, 'slowness', 'Slowness')
    })

    AntisTab:CreateToggle({
        Name = 'Anti subspace',
        CurrentValue = false,
        Flag = 'AntiSubspace',
        Callback = CreateAntiFeatureCallback(Effects_Subspace, 'subspace', 'Subspaced')
    })

    AntisTab:CreateToggle({
        Name = 'Anti blindness',
        CurrentValue = false,
        Flag = 'AntiBlindness',
        Callback = CreateAntiFeatureCallback(Effects_Blindness, 'blindness', 'Blindness')
    })

    AntisTab:CreateToggle({
        Name = 'Anti glitched',
        CurrentValue = false,
        Flag = 'AntiGlitched',
        Callback = CreateAntiFeatureCallback(Effects_Glitched, 'glitched', 'Glitched')
    })

    AntisTab:CreateToggle({
        Name = 'Anti slatekin slow/fov',
        CurrentValue = false,
        Flag = 'AntiSlateskin',
        Callback = CreateAntiFeatureCallback(Effects_Slateskin, 'slateskin', 'Slateskin')
    })

    AntisTab:CreateToggle({
        Name = 'Anti nausea',
        CurrentValue = false,
        Flag = 'AntiNausea',
        Callback = CreateAntiFeatureCallback(Effects_Nausea, 'nausea', 'Nausea')
    })

    AntisTab:CreateToggle({
        Name = 'Anti stun',
        CurrentValue = false,
        Flag = 'AntiStun',
        Callback = CreateAntiFeatureCallback(Effects_Stunned, 'stun', 'Stunned')
    })

    AntisTab:CreateToggle({
        Name = 'Anti exhaust',
        CurrentValue = false,
        Flag = 'AntiExhaust',
        Callback = CreateAntiFeatureCallback(Effects_Exhausted, 'exhaust', 'Exhausted')
    })

    AntisTab:CreateSection('Antis misc')

    AntisTab:CreateToggle({
        Name = 'Anti clone 007n7',
        CurrentValue = false,
        Flag = 'AntiClone007n7',
        Callback = function(Callback)
            if Forsaken.GameState ~= 1 then return end
            for i, v in pairs(workspace.Map.Ingame:GetChildren()) do
                if v.Name == '007n7' and v:GetAttribute('Username') ~= LocalPlayer.Name then
                    v:Destroy()
                    warn("destroying a fake 007n7")
                    if Catsaken.Flags.Antis_EnableNotifications.CurrentValue then
                        Rayfield:Notify({Title = `Anti Clone`, Content = `Deleted a 007n7 clone`, Duration = 3, Image = 'ban'})
                    end
                end
            end
        end
    })

    AntisTab:CreateToggle({
        Name = 'Anti hallucinations',
        CurrentValue = false,
        Flag = 'AntiHallu',
        Callback = function(State)
            if State then
                for i, v in ipairs(StatusEffects.KillerExclusive.Hallucination.HallucinationClass:GetChildren()) do
                    local Old; Old = hookfunction(require(v).Init, newcclosure(function(...)
                        setthreadidentity(2)
                        if (Catsaken.Flags.AntiHallu.CurrentValue) then
                            task.spawn(function()
                                setthreadidentity(8)
                                if not Catsaken.Flags.Antis_EnableNotifications.CurrentValue then return end
                                Rayfield:Notify({Title = `Anti Hallucinations`, Content = `Blocked a hallucination ({v}) from happening`, Duration = 3.5, Image = 'ban'})
                            end)
                            setthreadidentity(2)
                            coroutine.yield()
                        else
                            return Old(...)
                        end
                    end))
                end
            else
                for i, v in ipairs(StatusEffects.KillerExclusive.Hallucination.HallucinationClass:GetChildren()) do
                    local f = require(v).Init
                    if isfunctionhooked(f) then
                        restorefunction(f)
                    end
                end
            end
        end,
        ToolTip = 'Fake noli, incorrect timer, fake dispenser, etc'
    })

    AntisTab:CreateToggle({
        Name = 'Anti void star pull',
        CurrentValue = false,
        Flag = 'AntiNoliPull',
        Callback = NULL,
        ToolTip = 'Removes the pulling affect when you get hit by the gayish void star'
    })

    AntisTab:CreateToggle({
        Name = 'Anti azure vine pull',
        CurrentValue = false,
        Flag = 'AntiVinePull',
        Callback = NULL,
        ToolTip = 'Lets you walk freely when you get trapped by a vine from azure'
    })

    AntisTab:CreateToggle({
        Name = 'Anti AFK kill',
        CurrentValue = false,
        Flag = 'AntiKillAFK',
        Callback = NULL,
        ToolTip = 'Prevents you dying after being afk for 60 seconds'
    })

    AntisTab:CreateToggle({
        Name = 'Anti slow on landing',
        CurrentValue = false,
        Flag = 'AntiSlowOnLanding',
        Callback = function(Callback)
            if LocalPlayer.Character then
                LocalPlayer.Character:SetAttribute('NoFallSlow', Callback)
            end
        end,
        ToolTip = 'Makes you not slow when you fall from any height'
    })

    AntisTab:CreateToggle({
        Name = 'Anti footsteps',
        CurrentValue = false,
        Flag = 'AntiFootsteps',
        Callback = function(Callback)
            if LocalPlayer.Character then
                LocalPlayer.Character:SetAttribute('FootstepsMuted', Callback)
            end
        end
    })

    do
        local KB = Forsaken.NetworkConnections.KB
        local RealKBFunc = clonefunction(KB.Callback)
        AntisTab:CreateToggle({
            Name = 'Anti knockback',
            CurrentValue = false,
            Flag = 'AntiKB',
            Callback = function(Callback)
                if Callback then
                    KB.Callback = function()
                        setthreadidentity(8)
                        if not Catsaken.Flags.Antis_EnableNotifications.CurrentValue then return end
                        return Rayfield:Notify({Title = `Anti Knockback`, Content = `Voided some knockback`, Duration = 2, Image = 'ban'})
                    end
                else
                    KB.Callback = RealKBFunc
                end
            end
        })
    end

    do
        local OldHit
        AntisTab:CreateToggle({
            Name = 'Anti infernal cry',
            CurrentValue = false,
            Flag = 'AntiInfernalCry',
            Callback = function(Callback)
                local Username = Killers:FindFirstChild('Sixer') and Killers.Sixer:GetAttribute('Username')
                if Username then
                    local Hit = Forsaken.NetworkConnections[Username .. '666ShockwaveHit']
                    if Hit then
                        if Callback then
                            OldHit = clonefunction(Hit.Callback)
                            Hit.Callback = function()
                                setthreadidentity(2)
                                Forsaken.NetworkConnections.StatusRemoved.Callback('Blindness')
                                setthreadidentity(8)
                                if not Catsaken.Flags.Antis_EnableNotifications.CurrentValue then return end
                                return Rayfield:Notify({Title = `Anti infernal cry`, Content = `Blocked infernal cry effect`, Duration = 3, Image = 'ban'})
                            end
                        elseif OldHit then
                            Hit.Callback = OldHit
                        end
                    end
                end
            end
        })

        local Old; Old = hookfunction(NetworkModule.SetConnection, newcclosure(function(self, ...)
            local Args = {...}
            if Args[1]:find('666ShockwaveHit') then
                print('hey', Args[1])
                local Old; Old = hookfunction(Args[3], newcclosure(function()
                    if Catsaken.Flags.AntiInfernalCry.CurrentValue then
                        setthreadidentity(2)
                        Forsaken.NetworkConnections.StatusRemoved.Callback('Blindness')
                        setthreadidentity(8)
                        if not Catsaken.Flags.Antis_EnableNotifications.CurrentValue then return end
                        return Rayfield:Notify({Title = `Anti infernal cry`, Content = `Blocked infernal cry effect`, Duration = 6, Image = 'ban'})
                    end
                    setthreadidentity(2)
                    return Old()
                end))
            end
            return Old(self, unpack(Args))
        end))
    end

    do
        AntisTab:CreateToggle({
            Name = 'Anti invisible players',
            CurrentValue = false,
            Flag = 'AntiInvisPlayers',
            Callback = NULL
        })
        local function UnInvis(Character)
            for _, Descendant in pairs(Character:GetDescendants()) do
                local IsBasePart = Descendant:IsA("BasePart")
                local IsDecalOrTexture = Descendant:IsA("Decal") or Descendant:IsA("Texture")
                local IsParticleEmitter = Descendant:IsA("ParticleEmitter")
                local IsTrail = Descendant:IsA("Trail")

                if IsBasePart or IsDecalOrTexture then
                    local ColorProperty = IsBasePart and "Color" or IsDecalOrTexture and "Color3"

                    if Descendant.Transparency < 1 and (ColorProperty and Descendant[ColorProperty]) then
                        if IsBasePart then
                            Descendant.CastShadow = true
                        end

                        if not Descendant:FindFirstAncestorOfClass("Accessory") then
                            local Color = Descendant[ColorProperty]
                            local Average = (Color.R + Color.G + Color.B) / 3
                            local Grayscale = 1 - (math.abs(Color.R - Average) + math.abs(Color.G - Average) + math.abs(Color.B - Average)) / 3
                        end

                        Descendant.Transparency = 0
                    end
                elseif IsParticleEmitter then
                    Descendant.Transparency = NumberSequence.new(0)
                elseif IsTrail and Descendant.Enabled == false then
                    Descendant.Enabled = true
                end
            end
            if not Catsaken.Flags.Antis_EnableNotifications.CurrentValue then return end
            Rayfield:Notify({Title = 'Anti invisible players', Content = string.format('Revealed %s (%s)', tostring(Character:GetAttribute('Username')), Character.Name), Image = 'ghost'})
        end

        local function TrackPlayer(Player)
            local function TrackCharacter(Character)
                local Connection = Character:GetAttributeChangedSignal("InvisibilityTransparency"):Connect(function()
                    if Player == LocalPlayer and not Catsaken.Flags.AntiInvisSelf.CurrentValue then return end
                    if Catsaken.Flags.AntiInvisPlayers.CurrentValue and Character:GetAttribute("InvisibilityTransparency") ~= nil then
                        UnInvis(Character)
                    end
                end)

                Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = Connection

                if Catsaken.Flags.AntiInvisPlayers.CurrentValue and Character:GetAttribute("InvisibilityTransparency") ~= nil then
                    if Player ~= LocalPlayer or Catsaken.Flags.AntiInvisSelf.CurrentValue then
                        UnInvis(Character)
                    end
                end
            end

            if Player.Character then
                TrackCharacter(Player.Character)
            end

            local Connection = Player.CharacterAdded:Connect(TrackCharacter)
            Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = Connection
        end

        for _, Player in pairs(Players:GetPlayers()) do
            TrackPlayer(Player)
        end

        local Connection = Players.PlayerAdded:Connect(TrackPlayer)
        Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = Connection
    end

    local function Connectionstuff(char,added)
        if not char then return end
        if char.Parent == Spectators then return end
        if char.PrimaryPart then
            Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = char.PrimaryPart.ChildAdded:Connect(function(v)
                if v:IsA('BodyPosition') then
                    if v.MaxForce == Vector3.new(10000, 7000, 10000) and Catsaken.Flags.AntiNoliPull.CurrentValue and Forsaken.MainKiller.Name == 'Noli' then
                        v:Destroy()
                        if not Catsaken.Flags.Antis_EnableNotifications.CurrentValue then return end
                        Rayfield:Notify({Title = `Anti Void Star Pull`, Content = `Deleted noli pull affect`, Duration = 6, Image = 'ban'})
                    elseif v.D == 1250 and Catsaken.Flags.AntiVinePull.CurrentValue and Forsaken.MainKiller.Name == 'Azure' then
                        v:Destroy()
                        if not Catsaken.Flags.Antis_EnableNotifications.CurrentValue then return end
                        Rayfield:Notify({Title = `Anti Azure Vine Pull`, Content = `Deleted vine pull affect`, Duration = 6, Image = 'ban'})
                    end
                end
            end)
            local oldPos, afkTime = char.HumanoidRootPart.Position, tick()
            task.spawn(function()
                while char.Parent and wait(1) and char:FindFirstChild('HumanoidRootPart') do
                    if char.HumanoidRootPart.Position ~= oldPos then
                        afkTime = tick()
                        oldPos = char.HumanoidRootPart.Position
                    elseif tick() - afkTime >= 55 and Catsaken.Flags.AntiKillAFK.CurrentValue then
                        warn('youre gonna die of afk bubba')
                        char.Humanoid:MoveTo(char.HumanoidRootPart.Position + Vector3.new(0, 0, 0.1))
                        afkTime = tick()
                    end
                end
            end)
        end
        createm1part(char)
    end

    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = LocalPlayer.CharacterAdded:Connect(function(char)
        Connectionstuff(char,true)
    end)
    Connectionstuff(LocalPlayer.Character)

    AntisTab:CreateSection('Antis Settings', 'Left')
    AntisTab:CreateToggle({
        Name = 'Notify on block',
        CurrentValue = true,
        Flag = 'Antis_EnableNotifications',
        Callback = NULL,
        TextMode = true
    });
    AntisTab:CreateToggle({
        Name = 'Apply anti invis to self',
        CurrentValue = false,
        Flag = 'AntiInvisSelf',
        Callback = NULL,
        ToolTip = 'When anti invisible players is on, this will make your character visible as well',
        TextMode = true
    })

    -- ai (not the chatgpt type)
    do
        local AI_DEBUG = true
        local aiPath, aiPathRig, aiDest, aiWaypoints, aiConn
        local aiLastRun, aiLastError, aiToken = 0, nil, 0
        local aiVisFolder, aiVisParts = nil, {}

        local function AI_ClearVis()
            if aiVisFolder then aiVisFolder:Destroy() aiVisFolder = nil end
            table.clear(aiVisParts)
        end

        local function AI_DrawVis(waypoints)
            AI_ClearVis()
            if not Catsaken.Flags.AI_Waypoints_Vis.CurrentValue then return end
            aiVisFolder = Instance.new('Folder')
            aiVisFolder.Name = 'AIWaypoints'
            aiVisFolder.Parent = workspace.CurrentCamera
            for i, wp in ipairs(waypoints) do
                local p = Instance.new('Part')
                p.Shape = Enum.PartType.Ball
                p.Size = Vector3.new(0.9, 0.9, 0.9)
                p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
                p.Material = Enum.Material.Neon
                p.Color = wp.Action == Enum.PathWaypointAction.Jump and Color3.fromRGB(255, 170, 0) or Color3.fromRGB(0, 255, 120)
                p.Position = wp.Position + Vector3.new(0, 0.5, 0)
                p.Parent = aiVisFolder
                aiVisParts[i] = p
            end
        end

        local function AI_RemoveVis(i)
            local p = aiVisParts[i]
            if p then p:Destroy() aiVisParts[i] = nil end
        end

        local function AI_Stop()
            aiToken += 1
            if aiConn then aiConn:Disconnect() aiConn = nil end
            aiWaypoints, aiDest = nil, nil
            AI_ClearVis()
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChild('Humanoid')
            local root = char and char:FindFirstChild('HumanoidRootPart')
            if hum and root then hum:MoveTo(root.Position) end
        end

        local function AI_Follow(waypoints, hum, root, token)
            for i = 2, #waypoints do
                local wp = waypoints[i]
                hum:MoveTo(wp.Position)
                local t0, lastCheck, lastPos = tick(), tick(), root.Position
                while true do
                    if token ~= aiToken or Unloaded or hum.Health <= 0 then return end
                    local d = root.Position - wp.Position
                    if Vector3.new(d.X, 0, d.Z).Magnitude < 3.5 and math.abs(d.Y) < 5 then break end
                    local now = tick()
                    if now - lastCheck >= 0.5 then
                        if (root.Position - lastPos).Magnitude < 0.5 then
                            hum.Jump = true
                            hum:MoveTo(wp.Position)
                        end
                        lastCheck, lastPos = now, root.Position
                    end
                    if now - t0 > 2.5 then
                        aiLastError, aiDest, aiLastRun = 'Timeout', nil, 0
                        if AI_DEBUG then warn('[AI] waypoint', i, 'timed out') end
                        return
                    end
                    wait()
                end
                AI_RemoveVis(i)
            end
            if token == aiToken then
                aiDest, aiWaypoints = nil, nil
                AI_ClearVis()
            end
        end

        local function AI_Walk(dest, char)
            local hum = char:FindFirstChild('Humanoid')
            local root = char:FindFirstChild('HumanoidRootPart')
            if not (hum and root) then return end
            if aiPathRig ~= char then
                AI_Stop()
                aiPath = PathfindingService:CreatePath({
                    AgentRadius = 2,
                    AgentHeight = 5,
                    AgentCanJump = false,
                    AgentCanClimb = false,
                    WaypointSpacing = 3,
                })
                aiPathRig = char
            end
            local now = tick()
            if now - aiLastRun < 0.2 then return end
            if aiDest and (dest - aiDest).Magnitude < 3 and now - aiLastRun < 2 then return end
            aiLastRun = now

            local ok, err = pcall(aiPath.ComputeAsync, aiPath, root.Position, dest)
            local waypoints = ok and aiPath.Status == Enum.PathStatus.Success and aiPath:GetWaypoints()

            if waypoints and #waypoints >= 2 then
                aiToken += 1
                local token = aiToken
                if aiConn then aiConn:Disconnect() end
                aiConn = aiPath.Blocked:Connect(function(blockedIdx)
                    if token == aiToken then
                        aiLastError, aiDest, aiLastRun = 'Blocked', nil, 0
                        if AI_DEBUG then warn('[AI] path blocked at', blockedIdx) end
                    end
                end)
                aiDest, aiWaypoints, aiLastError = dest, waypoints, nil
                AI_DrawVis(waypoints)
                task.spawn(AI_Follow, waypoints, hum, root, token)
                return
            end

            aiDest = nil
            aiLastError = (ok and #(waypoints or {}) < 2 and aiPath.Status == Enum.PathStatus.Success) and 'NoWaypoints' or 'ComputationError'
            if AI_DEBUG then warn('[AI] Run failed', aiLastError, ok and aiPath.Status or err) end
            if aiLastError == 'ComputationError' then
                local what = Catsaken.Flags.OnPathFailedAI.CurrentOption[1]
                if what == 'Reset character' and tick() - Forsaken.RoundStart >= 10 then
                    hum.Health = 0
                elseif what == 'Walk in random direction' then
                    local a = math.random() * math.pi * 2
                    hum:MoveTo(root.Position + Vector3.new(math.cos(a), 0, math.sin(a)) * 8)
                end
            else
                hum:MoveTo(dest)
            end
        end

        function autoplaymgr()
            AutoplayTab:CreateSection('Survivor AI')

            AutoplayTab:CreateToggle({
                Name = 'Autoplay survivor',
                CurrentValue = false,
                Flag = 'AI_Survivor_Toggle',
                Callback = function(callback)
                    if not callback and not IsKiller() then AI_Stop() end
                end,
                ToolTip = 'Does gens automatically and walks to random places when in range of killer. Don\'t expect to win by using this, its just something'
            })

            AutoplayTab:CreateSlider({
                Name = 'Killer avoidance range',
                Range = {10, 100},
                Increment = 1,
                Suffix = '',
                CurrentValue = 20,
                Flag = 'AI_Survivor_KillerRange',
                Callback = NULL
            })

            AutoplayTab:CreateDropdown({
                Name = 'Generator priority',
                Options = {'Lowest progress', 'Highest progress', 'Closest'},
                CurrentOption = {'Closest'},
                Flag = 'GeneratorPriority',
                Callback = NULL
            })

            AutoplayTab:CreateDropdown({
                Name = 'When to sprint',
                Options = {'Running from killer', 'Always'},
                CurrentOption = {'Running from killer'},
                Flag = 'WhenToSprint',
                Callback = NULL
            })

            AutoplayTab:CreateSection('Killer AI')

            AutoplayTab:CreateToggle({
                Name = 'Autoplay killer',
                CurrentValue = false,
                Flag = 'AI_Killer_Toggle',
                Callback = function(callback)
                    if not callback and IsKiller() then AI_Stop() end
                end,
                ToolTip = 'Hunts survivors automatically and tries to kill them with M1'
            })

            AutoplayTab:CreateSection('Settings')

            AutoplayTab:CreateToggle({
                Name = 'Show pathfinding waypoints',
                CurrentValue = true,
                Flag = 'AI_Waypoints_Vis',
                Callback = function(v)
                    if not v then AI_ClearVis()
                    elseif aiWaypoints then AI_DrawVis(aiWaypoints) end
                end,
            })

            AutoplayTab:CreateToggle({
                Name = 'Collect gears',
                CurrentValue = true,
                Flag = 'AI_CollectGears',
                Callback = NULL,
            })

            AutoplayTab:CreateDropdown({
                Name = 'On failed path',
                Options = {'Hope for miracle (do nothing)', 'Reset character', 'Walk in random direction'},
                CurrentOption = {'Walk in random direction'},
                Flag = 'OnPathFailedAI',
                Callback = NULL
            })

            local lastTask, fleeDest, fleeExpire = nil, nil, 0
            while (not Unloaded) do
                xpcall(function()
                    local char = LocalPlayer.Character
                    if (char and char.Parent == Survivors and Catsaken.Flags.AI_Survivor_Toggle.CurrentValue and tick() - Forsaken.RoundStart >= 7) then
                        local hum = char:FindFirstChild('Humanoid')
                        if not hum or hum.Health <= 0 then
                            return warn('[AI] either youre dead, or your character doesnt exist')
                        end
                        local AI = Forsaken.AI
                        if fleeDest and ((char.HumanoidRootPart.Position - fleeDest).Magnitude <= 7 or tick() > fleeExpire) then
                            fleeDest = nil
                        end
                        local ttask = 'ClosestGenerator'
                        if #Forsaken.GearsDebris > 0 and AI.ClosestGear then
                            ttask = 'ClosestGear'
                        end
                        if fleeDest or (AI.KillerDist and AI.KillerDist <= Catsaken.Flags.AI_Survivor_KillerRange.CurrentValue) then
                            ttask = 'FurthestSpawn'
                        end
                        local destin = AI[ttask]
                        if ttask == 'FurthestSpawn' then
                            if not fleeDest then fleeDest, fleeExpire = destin, tick() + 12 end
                            destin = fleeDest
                        end
                        if not destin then
                            AI_Stop()
                            if lastTask ~= 'None' then
                                lastTask = 'None'
                                Rayfield:Notify({Title = 'Autoplay', Content = `No tasks detected`, Duration = 3, Image = 'bot'})
                            end
                            return
                        end

                        if ttask == 'ClosestGear' and (char.HumanoidRootPart.Position - destin).Magnitude <= 5 then
                            fireproximityprompt(AI.GearModel.ProximityPrompt)
                        elseif ttask == 'ClosestGenerator' and (char.HumanoidRootPart.Position - destin).Magnitude <= 4 then
                            local Generator = AI.GeneratorModel
                            AI_Stop()
                            hum:MoveTo(Generator.Main.Position)
                            wait(0.5)
                            fireproximityprompt(Generator.Main.Prompt)
                            wait(0.3)
                            repeat
                                if GetGeneratorProgress(Generator) >= 100 then
                                    warn("[AI] done generator");
                                    break
                                end
                                if IsGearGenerator(Generator) then
                                    if (LocalPlayer:GetAttribute('Gears') or 0) < 1 then
                                        warn('no gears to do this generator')
                                        Forsaken:Sprint(true)
                                        Forsaken:Sprint(false)
                                    end
                                end
                                wait()
                            until not LocalPlayer.PlayerGui:FindFirstChild('PuzzleUI') or Unloaded or (AI.KillerDist and AI.KillerDist <= Catsaken.Flags.AI_Survivor_KillerRange.CurrentValue)
                            lastTask = nil
                            return
                        end

                        if ttask ~= lastTask then
                            lastTask = ttask
                            Rayfield:Notify({
                                Title = 'Autoplay',
                                Content = (ttask == 'FurthestSpawn' and 'Running from the killer') or (ttask == 'ClosestGear' and 'Collecting a gear') or 'Walking to a generator',
                                Duration = ttask == 'FurthestSpawn' and 8 or 6,
                                Image = 'bot',
                                NoQueue = true
                            })
                        end

                        if ttask == 'FurthestSpawn' and not SprintModule.IsSprinting and SprintModule.Stamina >= 1 then
                            SprintModule.IsSprinting = true
                            SprintModule.__sprintedEvent:Fire(true)
                        end

                        AI_Walk(destin, char)
                    end
                end, function(r)
                    warn('[AI] autoplaymgr error:', tostring(r))
                end)
                wait(0.1)
            end

            AI_Stop()
            aiPath, aiPathRig = nil, nil
        end

        function autoplaymgr2()
            while (not Unloaded) do
                xpcall(function()
                    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
                    if (root and (LocalPlayer.Character and LocalPlayer.Character.Parent == Survivors) and (Catsaken.Flags.AI_Survivor_Toggle.CurrentValue)) then
                        local AI = Forsaken.AI
                        local p = root.Position
                        local k = Forsaken.MainKiller
                        if (k and k:FindFirstChild('HumanoidRootPart')) then
                            AI.KillerDist = (k.HumanoidRootPart.Position - p).Magnitude
                        else
                            AI.KillerDist = 9e9
                        end

                        AI.FurthestSpawn = (function()
                            local BestDistance = -math.huge
                            local FurthestSpawn = nil
                            local Spawns = GetGameMap() and GetGameMap():FindFirstChild('SpawnPoints')
                            Spawns = Spawns and Spawns:FindFirstChild('Survivors')
                            if (Spawns) then
                                for _, Spawn in ipairs(Spawns:GetChildren()) do
                                    local Mag = (p - Spawn.Position).magnitude
                                    if (Mag >= BestDistance) then
                                        BestDistance = Mag
                                        FurthestSpawn = Spawn.Position
                                    end
                                end
                            end
                            return FurthestSpawn
                        end)()

                        AI.ClosestGear = (function()
                            if (LocalPlayer:GetAttribute('Gears') or 0) >= 5 or not Catsaken.Flags.AI_CollectGears.CurrentValue then return end
                            local BestGear = nil
                            local BestDistance = 9e9
                            for _, Gear in ipairs(Forsaken.GearsDebris) do
                                if not Gear:FindFirstChild('Root') then continue end
                                local mag = (Gear.Root.Position - p).magnitude
                                if mag <= BestDistance then
                                    BestDistance = mag
                                    BestGear = Gear.Root.Position
                                    AI.GearModel = Gear
                                end
                            end
                            return BestGear
                        end)()

                        AI.ClosestGenerator = (function()
                            local PrMode = Catsaken.Flags.GeneratorPriority.CurrentOption[1]
                            local BestDistance = math.huge
                            local BestGenerator = nil
                            local BestProgress = PrMode == 'Lowest progress' and math.huge or -math.huge
                            for _, Generator in ipairs(Forsaken.RoundGenerators) do
                                if IsGearGenerator(Generator) and (LocalPlayer:GetAttribute('Gears') or 0) < 1 then
                                    continue
                                end
                                if not Generator:FindFirstChild('Main') then continue end
                                local forbiddencframes = {
                                    CFrame.new(2017.17578, 150.863174, 10131.9375, -1, 0, 0, 0, 1, 0, 0, 0, -1),
                                    CFrame.new(2037.89233, 150.86322, 10120.5713, -1.1920929e-07, 0, -1.00000012, 0, 1, 0, 1.00000012, 0, -1.1920929e-07)
                                }
                                if not Generator:GetAttribute('good') then
                                    if GetGameMap():GetAttribute('MapName') == 'HorrorHotel' and table.find(forbiddencframes, Generator.Main.CFrame) then
                                        continue
                                    else
                                        Generator:SetAttribute('good', true)
                                    end
                                end
                                local Mag = Generator:FindFirstChild('Positions') and Generator.Positions:FindFirstChild('Center') and not CheckOccupance(Generator, Generator.Positions.Center.Position) and (Generator.Positions.Center.Position - p).Magnitude
                                local Prog = GetGeneratorProgress(Generator)
                                local IsSafe = not Forsaken.MainKiller or (Mag and (Forsaken.MainKiller.HumanoidRootPart.Position - Generator.Positions.Center.Position).magnitude >= Catsaken.Flags.AI_Survivor_KillerRange.CurrentValue)
                                if Mag and not IsSafe then
                                    --Rayfield:Notify({Title = 'Autoplay', Content = `The generator is near the killer`, Duration = 3, Image = 'bot'})
                                end
                                if (IsSafe and Prog and (Prog < 100)) then
                                    if (PrMode == 'Closest') then
                                        if (Mag and Mag <= BestDistance) then
                                            BestDistance = Mag
                                            BestGenerator = Generator.Positions.Center.Position
                                            AI.GeneratorModel = Generator
                                        end
                                    elseif (PrMode == 'Lowest progress') then
                                        if (Prog == BestProgress) then
                                            if (BestGenerator - p).magnitude > (Generator.Positions.Center.Position - p).magnitude then
                                                BestGenerator = Generator.Positions.Center.Position
                                                AI.GeneratorModel = Generator
                                            end
                                        elseif (Prog <= BestProgress) then
                                            BestProgress = Prog
                                            BestGenerator = Generator.Positions.Center.Position
                                            AI.GeneratorModel = Generator
                                        end
                                    else
                                        if (Prog == BestProgress) then
                                            if (BestGenerator - p).magnitude > (Generator.Positions.Center.Position - p).magnitude then
                                                BestGenerator = Generator.Positions.Center.Position
                                                AI.GeneratorModel = Generator
                                            end
                                        elseif (Prog >= BestProgress) then
                                            BestProgress = Prog
                                            BestGenerator = Generator.Positions.Center.Position
                                            AI.GeneratorModel = Generator
                                        end
                                    end
                                end
                            end
                            return BestGenerator
                        end)()
                    end
                end, function(r)
                    warn('[AI] autoplaymgr2 error:', tostring(r))
                end)
                wait(0.4)
            end
        end

        function autoplaymgr3()
            local function KillerAlive(m)
                if typeof(m) ~= 'Instance' then return end
                if m:IsA('Player') then m = m.Character end
                if not m or not m.Parent or m == LocalPlayer.Character then return end
                local h, r = m:FindFirstChild('Humanoid'), m:FindFirstChild('HumanoidRootPart')
                if h and r and h.Health > 0 then return m, r end
            end

            local function KillerPick(root, current)
                local list = Forsaken.Survivors
                if not list then return end
                local best, bestDist = nil, math.huge
                local function consider(x)
                    local m, r = KillerAlive(x)
                    if not m then return end
                    local d = (r.Position - root.Position).Magnitude
                    if d < bestDist then best, bestDist = m, d end
                end
                if typeof(list) == 'Instance' then
                    for _, v in ipairs(list:GetChildren()) do consider(v) end
                else
                    for k, v in pairs(list) do consider(typeof(v) == 'Instance' and v or k) end
                end
                -- keep current unless new one clearly closer (anti-flip-flop)
                local cm, cr = KillerAlive(current)
                if cm and best ~= cm and (cr.Position - root.Position).Magnitude <= bestDist + 8 then
                    return cm
                end
                return best
            end
            local target, active = nil, false
            local lastCheck, lastPos = tick(), Vector3.zero
            while not Unloaded do
                xpcall(function()
                    local char = LocalPlayer.Character
                    local hum = char and char:FindFirstChild('Humanoid')
                    local root = char and char:FindFirstChild('HumanoidRootPart')
                    if not (Catsaken.Flags.AI_Killer_Toggle.CurrentValue and IsKiller() and hum and root and hum.Health > 0) then
                        if active then active, target = false, nil AI_Stop() end
                        return
                    end

                    target = KillerPick(root, target)
                    if not target then
                        if active then active = false AI_Stop() end
                        return
                    end
                    active = true

                    local tr = target:FindFirstChild('HumanoidRootPart')
                    local dist = (tr.Position - root.Position).Magnitude
                    local reach = GetMaxM1Reach()

                    if reach and dist <= reach and IsKiller() and HasAbilityReady(GetM1Name()) then
                        NetworkModule:FireServerConnection("UseActorAbility", "REMOTE_EVENT", GetM1Name())
                    end

                    -- stuck check: not moving, not in reach -> jump + force repath
                    local now = tick()
                    if now - lastCheck >= 0.5 then
                        if dist > (reach or 6) and (root.Position - lastPos).Magnitude < 0.5 then
                            hum.Jump = true
                            aiDest, aiLastRun = nil, 0
                        end
                        lastCheck, lastPos = now, root.Position
                    end

                    AI_Walk(tr.Position, char)
                end, function(r)
                    warn('[AI] autoplaymgr3 error:', tostring(r))
                end)
                wait()
            end
            AI_Stop()
        end
    end
    
    task.spawn(function()
        while not Unloaded do
            if LocalPlayer.Character and LocalPlayer.Character.Parent == Survivors and Catsaken.Flags.AI_Survivor_Toggle.CurrentValue and Forsaken.GameState == 1 then
                local k = Forsaken.MainKiller
                local r = k and k:FindFirstChild('HumanoidRootPart')
                if r then
                    local d = Catsaken.Flags.AI_Survivor_KillerRange.CurrentValue * 2
                    AiDangerZone.Size = Vector3.new(3, d, d)
                    AiDangerZone.CFrame = CFrame.new(r.Position) * CFrame.Angles(0, 0, math.rad(90))
                else
                    AiDangerZone.CFrame = CFrame.new(0, -5000, 0) * CFrame.Angles(0, 0, math.rad(90))
                end
                local sprintMode = Catsaken.Flags.WhenToSprint.CurrentOption[1]
                local shouldUnsprint
                local threatened = Forsaken.AI.KillerDist and Forsaken.AI.KillerDist <= Catsaken.Flags.AI_Survivor_KillerRange.CurrentValue
                local shouldSprint
                if SprintModule.Stamina <= 1 then
                    shouldUnsprint = true
                else
                    if sprintMode == 'Always' then
                        shouldSprint = SprintModule.Stamina == SprintModule.MaxStamina
                    else
                        shouldSprint = threatened and SprintModule.Stamina == SprintModule.MaxStamina
                    end
                end
                if shouldSprint and not SprintModule.IsSprinting then
                    Forsaken:Sprint(true)
                elseif shouldUnsprint then
                    Forsaken:Sprint(false)
                end
            else
                AiDangerZone.CFrame = CFrame.new(0, -5000, 0) * CFrame.Angles(0, 0, math.rad(90))
            end
            wait(0.2)
        end
        print("ai loop unloaded")
        AiDangerZone:Destroy()
    end)

    task.spawn(autoplaymgr)
    task.spawn(autoplaymgr2)
    task.spawn(autoplaymgr3)

    -- unloader
    SettingsTab:CreateSection('GUI')

    function CATSAKEN_panic(unload)
        table.foreach(Catsaken.Flags, function(i)
            local flag = Catsaken.Flags[i]
            pcall(function()
                if flag.__ISTOGGLE and flag.CurrentValue then
                    flag:Set(false)
                end
            end)
            flag.CurrentOption = unload and {} or flag.CurrentOption
            flag.Set = unload and NULL or flag.Set
        end)
    end

    function Unload()
        if Unloaded then return end
        Unloaded = true
        warn("Destroying ..!")
        xpcall(function()
            Env.CatsakenTabStorage:Destroy()
        end, function(err)
            warn('failed to destroy tabs:', tostring(err))
        end)
        xpcall(function()
            LabelEspGui:Destroy()
            PlayerEspGui:Destroy()
        end, function(err)
            warn('failed to destroy esp gui:', tostring(err))
        end)
        pcall(function()
            coroutine.close(Env.sigmataskspawn)
        end)
        if (ReplicatedStorage:FindFirstChild('GearsHighlightStorage')) then
            for _, v in pairs(ReplicatedStorage.GearsHighlightStorage:GetChildren()) do
                pcall(function()
                    v.Parent = Forsaken.GearHighlightsStore[v]
                    Forsaken.GearHighlightsStore[v] = nil
                end)
            end
        end
        for i, v in pairs(Forsaken.GearsDebris) do
            v:SetAttribute('labelAdded', nil)
        end
        table.clear(Forsaken.GearHighlightsStore)
        Forsaken.NetworkConnections.CreateProjectile.Callback = Forsaken.OldProjectileCreate
        rt.Position = UDim2.new(0.5, 0, -0.018, 0)
        rt.ImageTransparency = 0
        rt.Title.TextTransparency = 0
        repeat wait() until UnloadedEsp
        MainRenderStepped:Disconnect()
        pcall(Env.resetEditedValues)
        local FDC_A = #Forsaken.Disconnectables
        print('Disconnecting', FDC_A, 'connections from the script')
        for i = 1, FDC_A do
            pcall(function()
                Forsaken.Disconnectables[i]:Disconnect()
            end)
        end
        local UIDC_A = #ui_disconnectables
        print('Disconnecting', UIDC_A, 'connections from lunar')
        for i = 1, UIDC_A do
            pcall(function()
                ui_disconnectables[i]:Disconnect()
            end)
        end
        if Forsaken.MainKiller then
            pcall(function()
                Forsaken.MainKiller.HumanoidRootPart.Abilities:Destroy()
            end)
        end
        for i = 1, #Forsaken.Survivors do
            pcall(function()
                Forsaken.Survivors[i].HumanoidRootPart.Abilities:Destroy()
            end)
        end
        for i = 1, #Forsaken.AzureDebris do
            pcall(function()
                Forsaken.AzureDebris[i].RootPart.RANGEVIS:Destroy()
            end)
        end
        for i = 1, #Forsaken.TaphDebris do
            pcall(function()
                Forsaken.TaphDebris[i].SubspaceBox.RANGEVIS:Destroy()
            end)
        end
        Box:Destroy()
        HPart:Destroy()
        Rayfield:Destroy()
        _G.globaluilibrary = nil
        Env.catsakenexecuted = false
        local players = Players:GetPlayers()
        pcall(function()
            if Env.BlockButton then
                Env.BlockButton:setEnabled(false)
                Env.BlockButton = nil
            end

            if Env.RagButton then
                Env.RagButton:setEnabled(false)
                Env.RagButton = nil
            end

            if Env.MobileToggle then
                Env.MobileToggle:setEnabled(false)
                Env.MobileToggle = nil
            end
        end)
        for Hook, _ in pairs(Hooks) do
            pcall(restorefunction, Hook)
        end
        table.foreach(Forsaken, function(TableName, Tbl)
            if (tostring(TableName):find('EspAppliedTo')) then
                print('clearing highlights for', TableName)
                for obj, v in pairs(Tbl) do
                    if (obj:FindFirstChildOfClass('Highlight')) then
                        --warn("destroying highlight because unload")
                        obj:FindFirstChildOfClass('Highlight'):Destroy()
                    end
                end
            end
        end)
        CATSAKEN_panic(true)
        walk_coroutine = walk_coroutine and coroutine.close(walk_coroutine) and nil
    end
    Env.CATSAKEN_UNLOAD = Unload
    SettingsTab:CreateButton({
        Name = 'Unload',
        Callback = function()
            Unload()
        end
    })

    SettingsTab:CreateButton({
        Name = 'Reload (local)',
        Callback = function()
            Unload()
            __SCRIPT()
        end,
        ToolTip = 'Unload and reloads the entire script functionality'
    })

    SettingsTab:CreateButton({
        Name = 'Reload (github)',
        Callback = function()
            Unload()
            loadstring(safehttpget('https://raw.githubusercontent.com/aibabylaugh/catsaken-real-script-not-assets/refs/heads/main/obfuscated-1448974601077002340.lua'))()
        end,
        ToolTip = 'Unload the script then executes the catsaken script from github'
    })

    SettingsTab:CreateButton({
        Name = (ShouldUseOldUI and 'Disable' or '') .. ' Old GUI',
        Callback = function()
            Unload()
            if ShouldUseOldUI then
                pcall(delfile, "BOOL_CATSAKEN_OLDUI")
            else
                writefile("BOOL_CATSAKEN_OLDUI", "")
            end
            wait(1)
            __SCRIPT()
        end
    })

    SettingsTab:CreateButton({
        Name = 'Clear all notifications',
        Callback = function()
            Rayfield:DeleteNotifications()
        end,
        ToolTip = 'Press this is the notifications are bugged and wont dissapear'
    })

    -- clear notifs on round change (wierd bug idk)
    GameStateChanged(Rayfield.DeleteNotifications, Rayfield.DeleteNotifications)

    if not IsMobile and not ShouldUseOldUI then
        SettingsTab:CreateToggle({
            Name = 'Mobile toggle',
            CurrentValue = true,
            Flag = 'MobileMenuToggle',
            Callback = function(Callback)
                if Env.MobileToggle then Env.MobileToggle:setEnabled(Callback) end
            end
        })
    end

    --[[MiscTab:CreateToggle({
        Name = 'Disable update notifications',
        CurrentValue = false,
        Flag = 'DisableGitHubNotifications',
        Callback = NULL
    })]]

    local oldnotif
    SettingsTab:CreateDropdown({
        Name = 'Notifications position',
        Options = {'Bottom', 'Top'},
        CurrentOption = {'Bottom'},
        Flag = 'NotificationLayout',
        Callback = function(Options,is)
            pcall(function()
                oldnotif.Close()
            end)
            Rayfield:ChangeNotificationLayout(Options[1])
            if not is then
                oldnotif = Rayfield:Notify({Title = 'Example', Content = 'Changed the notification position to ' .. Options[1], Duration = 6, Image = 'info'})
            end
        end
    })

    local function seticonsall(n,n2)
        if Env.BlockToggle then Env.BlockButton:setImage(n) end
        if Env.MobileToggle then Env.MobileToggle:setImage(n2 or n) end
    end

    local function restoreicons()
        seticonsall(getcustomasset('Catsaken/shield.png'), getcustomasset('Catsaken/app-window.png'))
    end

    SettingsTab:CreateDropdown({
        Name = 'Topbar mode',
        Options = {'Icon + Name', 'Icon', 'Name only'},
        CurrentOption = {'Icon + Name'},
        Flag = 'TopbarMode',
        Callback = function(Options,is)
            repeat wait() until Env.BlockButton
            if Options[1] == 'Icon' then
                if Env.MobileToggle then Env.MobileToggle:setLabel('') end
                if Env.BlockButton then Env.BlockButton:setLabel('') end
                restoreicons()
            elseif Options[1] == 'Icon + Name' then
                if Env.MobileToggle then Env.MobileToggle:setLabel('Catsaken') end
                if Env.BlockButton then Env.BlockButton:setLabel('Block') end
                restoreicons()
            elseif Options[1] == 'Name only' then
                if Env.MobileToggle then Env.MobileToggle:setLabel('Catsaken') end
                if Env.BlockButton then Env.BlockButton:setLabel('Block') end
                seticonsall('')
            end
        end
    })

    if not ShouldUseOldUI then
        SettingsTab:CreateToggle({
            Name = 'SFX',
            Flag = 'GUISFX',
            Callback = function(S)
                SFXDisabled = not S
            end,
            CurrentValue = true
        })
    end

    --[[MiscTab:CreateButton({
        Name = (Env.DarkMode and 'Disable' or 'Enable') .. ' dark mode GUI',
        Callback = function()
            Unload()
            Env.DarkMode = not Env.DarkMode
            if Env.DarkMode then
                writefile("Catsaken/DarkMode", "")
            else
                pcall(delfile, "Catsaken/DarkMode")
            end
            loadstring(safehttpget('https://raw.githubusercontent.com/aibabylaugh/catsaken-real-script-not-assets/refs/heads/main/obfuscated-1448974601077002340.lua'))()
        end
    })]]

    -- fake block yayaya
    MiscTab:CreateSection('Fake block')

    local TheAnimReal = nil
    function FakeBlockCallback()
        local Humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('Humanoid')
        if (not Humanoid) then return end
        local Anim = Instance.new("Animation")
        Anim.AnimationId = TheAnimReal
        local Track = Humanoid:LoadAnimation(Anim)
        Track:Play(0.175)
    end
    do
        setthreadidentity(2)
        local BlockButton = TopbarPlus.new():setImage(getcustomasset('Catsaken/shield.png')):setLabel("Block"):setCaption('Fake block'):oneClick():bindEvent('deselected', FakeBlockCallback):setEnabled(false)
        Env.BlockButton = BlockButton
        setthreadidentity(8)
        BlockAnims = {
            Normal = require(MainSurvivorsPath.Guest1337.Config).Animations.Block,
        }
        TheAnimReal = BlockAnims.Normal
        local Options = {'Normal'}
        for i, v in SurvivorSkinsPath.Guest1337:GetChildren() do
            if (v:FindFirstChild("Config") and (require(v.Config).Animations or {}).Block ~= nil) then
                local M = require(v.Config)
                local DN = M.DisplayName
                table.insert(Options, DN)
                BlockAnims[DN] = M.Animations.Block
                task.spawn(function()
                    ContentProvider:PreloadAsync({M.Animations.Block})
                end)
            end
        end
        local function truelen(tbl)
            local c = 0
            for i, v in pairs(tbl) do
                c = c + 1
            end
            return c
        end
        print("inserted", truelen(BlockAnims), " block animations")
        MiscTab:CreateToggle({
            Name = 'Fake block (animation)',
            CurrentValue = false,
            Flag = 'FakeBlockUIToggle',
            Callback = function(Callback)
                BlockButton:setEnabled(Callback)
            end
        })

        if (not IsMobile) then
            MiscTab:CreateKeybind({
                Name = 'Keybind',
                CurrentKeybind = 'B',
                HoldToInteract = false,
                CallOnChange = false,
                Flag = 'FakeBlockKeybind',
                Callback = function()
                    FakeBlockCallback()
                end
            })
        end

        MiscTab:CreateDropdown({
            Name = 'Block animation',
            Options = Options,
            CurrentOption = {'Normal'},
            Flag = 'FakeBlockAnimation',
            Callback = function(Options)
                TheAnimReal = BlockAnims[Options[1]]
            end,
            Searchable = true
        })

        MiscTab:CreateToggle({
            Name = 'Change block animation',
            CurrentValue = false,
            Flag = 'BlockAnimationChanger',
            Callback = NULL
        })

        MiscTab:CreateLabel('If you enable block animation changer <b>autoblock might not work properly</b> (fake block is fine)')
    end

    local BlockChangerAnim = Instance.new("Animation")
    local TrackingConnection
    function Track(Char)
        local Root = Char and Char:WaitForChild('HumanoidRootPart', 7)
        if (not Root) then return end
        local Hum = Root and Char:WaitForChild("Humanoid", 7)
        if (not Hum) then return end
        local Animator = Hum:WaitForChild('Animator', 5)
        if (not Animator) then return end
        local function MakeConnection()
            return Animator.AnimationPlayed:Connect(function(track)
                if (not TableFindThatWorks(BlockAnims, track.Animation.AnimationId)) then return end
                if (not Catsaken.Flags.BlockAnimationChanger.CurrentValue) then return end
                track:Stop()
                local NewAnim = BlockChangerAnim
                NewAnim.AnimationId = TheAnimReal
                local Track = Hum:LoadAnimation(NewAnim)
                TrackingConnection:Disconnect() -- prevents crashing since it would be an infinite loop
                Track:Play()
                TrackingConnection = MakeConnection()
            end)
        end
        TrackingConnection = MakeConnection()
    end
    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = LocalPlayer.CharacterAdded:Connect(function(Char)
        if (Unloaded) then return end
        repeat wait() until (not Char) or (not Char.Parent) or (Char.Parent ~= Spectators)
        Track(Char)
    end)
    if (LocalPlayer.Character) then
        Track(LocalPlayer.Character)
    end

    -- fake die / ragdoll yayayaya
    MiscTab:CreateSection('Fake die', 'Right')

    local IsRagdolled = false
    function RagdollEnable()
        IsRagdolled = true
        local Humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('Humanoid')
        if (not Humanoid) then return end
        Humanoid.PlatformStand = true
        Ragdolls.EnableRagdoll(LocalPlayer.Character)
    end

    function RagdollDisable()
        IsRagdolled = false
        local Humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('Humanoid')
        if (not Humanoid) then return end
        Humanoid.PlatformStand = false
        Ragdolls.DisableRagdoll(LocalPlayer.Character)
    end

    do
        setthreadidentity(2)
        local RagButton = TopbarPlus.new():setLabel("Ragdoll"):setCaption('Fake die / Ragdoll'):bindEvent('selected',RagdollEnable):bindEvent('deselected', RagdollDisable):autoDeselect(false):setEnabled(false)
        Env.RagButton = RagButton
        setthreadidentity(8)
        MiscTab:CreateToggle({
            Name = 'Ragdoll button (NOT FE)',
            CurrentValue = false,
            Flag = 'RagdollButtonToggle',
            Callback = function(Callback)
                RagButton:setEnabled(Callback)
            end
        })

        if (not IsMobile) then
            MiscTab:CreateKeybind({
                Name = 'Keybind',
                CurrentKeybind = 'Z',
                HoldToInteract = false,
                CallOnChange = false,
                Flag = 'RagdollKeybind',
                Callback = function()
                    if (not IsRagdolled) then
                        setthreadidentity(2)
                        RagButton:select()
                        RagdollEnable()
                        setthreadidentity(8)
                    else
                        setthreadidentity(2)
                        RagButton:deselect()
                        RagdollDisable()
                        setthreadidentity(8)
                    end
                end
            })
        end
    end

    MiscTab:CreateSection('Round Timer', 'Right')
    MiscTab:CreateSlider({
        Name = 'Round timer X',
        Range = {-100, 200},
        Increment = 1,
        Suffix = '%',
        CurrentValue = 50,
        Flag = 'RoundTimerX',
        Callback = function(num)
            rt.Position = UDim2.new(num/100, rt.Position.X.Offset, rt.Position.Y.Scale, rt.Position.Y.Offset)
        end
    })
    MiscTab:CreateSlider({
        Name = 'Round timer Y',
        Range = {-100, 200},
        Increment = 1,
        Suffix = '%',
        CurrentValue = 0,
        Flag = 'RoundTimerY',
        Callback = function(num)
            rt.Position = UDim2.new(rt.Position.X.Scale, rt.Position.X.Offset, (num/100)-0.018, rt.Position.Y.Offset)
        end
    })
    MiscTab:CreateToggle({
        Name = 'Only show time',
        CurrentValue = false,
        Flag = 'RoundTimerHideBG',
        Callback = function(bool)
            rt.ImageTransparency = bool and 1 or 0
            rt.Title.TextTransparency = (bool and Catsaken.Flags.RoundTimerHideTitle.CurrentValue) and 1 or 0
        end
    })
    MiscTab:CreateToggle({
        Name = '└── Hide status',
        CurrentValue = false,
        Flag = 'RoundTimerHideTitle',
        Callback = function(bool)
            if Catsaken.Flags.RoundTimerHideBG.CurrentValue then
                rt.Title.TextTransparency = bool and 1 or 0
            end
        end
    })

    MiscTab:CreateSection('Miscallenous', 'Left')
    do
        local sbs, data = Env.CATSAKEN_SBS, Env.CATSAKEN_SBS_DATA
        MiscTab:CreateToggle({
            Name = 'Old forsaken menu',
            CurrentValue = isfile('BOOL_OldForsakenMenu'),
            Flag = 'OldForsakenMenu',
            Callback = function(Callback, Is)
                if Unloaded then return end
                if Callback and Env.OFM_IsDisabled then
                    return Catsaken.Flags.OldForsakenMenu:Set(false)
                end
                if not Callback and Env.OFM_IsEnabled and not Env.OFM_IsDisabled then
                    return Catsaken.Flags.OldForsakenMenu:Set(true)
                end
                if Callback and not Env.OFM_IsEnabled and not Env.OFM_IsDisabled then
                    writefile('BOOL_OldForsakenMenu', '')
                    setthreadidentity(8)
                    Env.OFM_IsEnabled = true
                    if not Is then Rayfield:Notify({Title = 'Catsaken', Content = 'Loading old forsaken menu.. Do not disable the toggle until loaded'}) end
                    data = data or tostring(
                        ({pcall(function() return http.request({Url='https://raw.githubusercontent.com/aibabylaugh/catsaken/refs/heads/main/sidebarscript.lua',Method='GET',Headers={['content-type']='application/json'}}).Body end)})[2]
                    )
                    if not data:find('--this watermark is used to confirm that the script by catsaken has been retrieved without failure') then
                        Env.OFM_IsEnabled = false
                        return Rayfield:Notify({Title = 'old forsaken menu', Content = 'error while loading'}), print('load err on sidebar:', data)
                    end
                    Env.CATSAKEN_SBS_DATA = data
                    if not sbs then
                        sbs = loadstring(data)()
                        SidebarHandler = sbs
                        Env.CATSAKEN_SBS = sbs
                        sbs:Run()
                    end
                end
            end,
            NoSave = true
        })
        MiscTab:CreateButton({
            Name = 'Disable old forsaken (One-Time press)',
            ToolTip = 'Old menu cannot be re-enabled without rejoining after being disabled',
            Callback = function()
                if Env.OFM_IsDisabled or not sbs then return end
                pcall(delfile, 'BOOL_OldForsakenMenu')
                Env.OFM_IsDisabled = true
                Catsaken.Flags.OldForsakenMenu:Set(false)
                sbs:Stop()
            end
        })
        MiscTab:CreateToggle({
            Name = 'Anti detect spectate',
            CurrentValue = false,
            Flag = 'AntiDetectSpectate',
            Callback = function(Callback)
                if Callback then
                    NetworkModule:FireServerConnection('SetSpectateTarget', 'REMOTE_EVENT')
                end
            end,
            ToolTip = 'Prevent hackers with a spectate detector (like catsaken) from seeing you are spectating them'
        })
        MiscTab:CreateButton({
            Name = utf8.char(0x26A0) .. ' PANIC ' .. utf8.char(0x26A0),
            ToolTip = 'Will disable ALL your features immediately after pressing INCLUDING settings like your autoblock, auto m1, stamina, etc!',
            Callback = function()
                xpcall(CATSAKEN_panic, function(err)
                    warn('error in PANIC:', tostring(err))
                end)
            end
        })
        MiscTab:CreateSlider({
            Name = 'Script update rate',
            Range = {0, 2},
            Increment = 0.01,
            Suffix = 's',
            CurrentValue = 0.3,
            Flag = 'ScriptUpdateRate',
            Callback = function(s) UpdateRate = s end,
            ToolTip = 'This is how fast the script checks the game for things like killers, items, taph traps, azure traps, gears, etc. Higher could potentially reduce lag by a tiny bit, but increases latency within the script overall'
        })
    end

    MiscTab:CreateSection('Streamer mode', 'Right')
    do
        MiscTab:CreateInput({
            Name = "Icon (FILE NAME ONLY)",
            CurrentValue = 'Catsaken/catsaken_mesh.png',
            PlaceholderText = "Text",
            RemoveTextAfterFocusLost = false,
            Flag = "NameHiderIcon",
            Callback = NULL
        })
        MiscTab:CreateInput({
            Name = "Name",
            CurrentValue = 'Catsaken Protection',
            PlaceholderText = "Text",
            RemoveTextAfterFocusLost = false,
            Flag = "NameHiderText",
            Callback = NULL
        })
        local lword = Catsaken.Flags.NameHiderText.CurrentValue or 'Catsaken Protection'
        MiscTab:CreateToggle({
            Name = 'Name hider (client)',
            CurrentValue = false,
            Flag = 'NameHider',
            Callback = function(Value)
                if Value then
                    lword = Catsaken.Flags.NameHiderText.CurrentValue
                    -- ^ because we are all gay and love twinks ^
                end
                local PlayerName = game.Players.LocalPlayer.Name

                local function ReplaceName(Instance)
                    if Instance:IsA('TextLabel') or Instance:IsA('TextButton') or Instance:IsA('TextBox') then
                        if Value then
                            Instance.Text = Instance.Text:gsub(PlayerName, lword)
                        else
                            Instance.Text = Instance.Text:gsub(lword, PlayerName)
                        end
                    elseif Instance.Name == 'PlayerIcon' then
                        if Value then
                            Instance.Image = getcustomasset(Catsaken.Flags.NameHiderIcon.CurrentValue)
                        else
                            Instance.Image = 'rbxthumb://type=AvatarHeadShot&id=' .. LocalPlayer.UserId .. '&w=420&h=420'
                        end
                    elseif Instance.Name == 'Player' and Instance:IsA('ImageLabel') then
                        if Value then
                            Instance.Image = getcustomasset(Catsaken.Flags.NameHiderIcon.CurrentValue)
                        else
                            Instance.Image = 'rbxthumb://type=AvatarHeadShot&id=' .. LocalPlayer.UserId .. '&w=420&h=420'
                        end
                    end
                end

                for _, Instance in pairs(PlayerInfoUI:GetDescendants()) do
                    ReplaceName(Instance)
                end

                if TemporaryUI:FindFirstChild(LocalPlayer.Name) then
                    for _, Instance in pairs(TemporaryUI[LocalPlayer.Name]:GetDescendants()) do
                        ReplaceName(Instance)
                    end
                end
            end,
            ToolTip = 'If you are recording a video/clip, enable this so people do not see your name'
        })
        MiscTab:CreateLabel('Re-Enable after changing setting')
    end


    task.spawn(function()
        if ShouldUseOldUI then
            Rayfield:LoadConfiguration()
        else
            while not Unloaded do
                local Old = HttpService:JSONEncode(Catsaken.Flags)
                wait(1)
                if Unloaded then return end
                local New = HttpService:JSONEncode(Catsaken.Flags)
                if New ~= Old then
                    warn("AutoSaving ...")
                    local configs = HttpService:JSONDecode(readfile("catsakenconfigs.json"))
                    local newconfigs = deepcopy(configs)
                    newconfigs[SaveFileName] = fixcolorpickers(deepcopy(Catsaken.Flags))
                    configs = newconfigs
                    writefile("catsakenconfigs.json", HttpService:JSONEncode(newconfigs))
                end
            end
        end
    end)

    function cfgmanager()
        if not isfile("catsakenautoload.txt") then
            writefile("catsakenautoload.txt", SaveFileName)
        end
        local configs
        local function refreshcfgs()
            configs = HttpService:JSONDecode(readfile("catsakenconfigs.json"))
        end
        local function fixcolorpickers(faggies)
            for i, v in pairs(faggies) do
                if typeof(v) == 'table' and v.Color then
                    v.Color = formatclr(v.Color)
                end
            end
            return faggies
        end
        refreshcfgs()
        ConfigsTab:CreateSection('Configurations')
        local current = (isfile('catsakentemploadconfig.txt') and readfile('catsakentemploadconfig.txt')) or readfile("catsakenautoload.txt")
        local cfgname = "NewConfig"
        local cfgdropdown = ConfigsTab:CreateDropdown({
            Name = 'Selected Config',
            Options = (function()
                local names = {}
                for i, v in pairs(configs) do
                    names[#names+1] = i
                end
                return names
            end)(),
            CurrentOption = {current},
            Flag = 'currentcfgselect',
            Callback = function(Options)
                current = Options[1]
            end
        })

        ConfigsTab:CreateButton({
            Name = 'Overwrite Selected',
            Callback = function()
                --if current == ("catsaken-default-"..LocalPlayer.Name..".json") then
                --    return Rayfield:Notify({Title = 'Error', Content = 'You cannot overwrite the default config for an account.', Duration = 15, Image = 'scroll'})
                --end
                Catsaken.Flags.currentcfgname = {CurrentValue = ""}
                Catsaken.Flags.currentcfgselect = {CurrentOption = {current}}
                local newconfigs = deepcopy(configs)
                newconfigs[current] = fixcolorpickers(deepcopy(Catsaken.Flags))
                configs = newconfigs
                writefile("catsakenconfigs.json", HttpService:JSONEncode(newconfigs))
                Rayfield:Notify({Title = 'Done', Content = 'Config saved.', Duration = 15, Image = 'scroll'})
            end
        })

        ConfigsTab:CreateButton({
            Name = 'Set Selected As Autoload',
            Callback = function()
               writefile('catsakenautoload.txt', current)
               Rayfield:Notify({Title = 'Done', Content = 'Config set to autoload.', Duration = 15, Image = 'scroll'})
            end
        })

        ConfigsTab:CreateInput({
            Name = "Config Name",
            CurrentValue = cfgname,
            PlaceholderText = "Text",
            RemoveTextAfterFocusLost = false,
            Flag = "currentcfgname",
            DontSave = true,
            Callback = function(Text)
                cfgname = Text .. '.json'
            end
        })

        ConfigsTab:CreateButton({
            Name = 'Save Config',
            Callback = function()
                local newconfigs = deepcopy(configs)
                if newconfigs[cfgname] then
                    return Rayfield:Notify({Title = 'Fail', Content = 'Config already exists. Refresh list, then overwrite it.', Duration = 15, Image = 'scroll'})
                end
                Catsaken.Flags.currentcfgname = {CurrentValue = ""}
                Catsaken.Flags.currentcfgselect = {CurrentOption = {cfgname}}
                newconfigs[cfgname] = fixcolorpickers(deepcopy(Catsaken.Flags))
                configs = newconfigs
                writefile("catsakenconfigs.json", HttpService:JSONEncode(newconfigs))
                Rayfield:Notify({Title = 'Done', Content = 'Config saved.', Duration = 15, Image = 'scroll'})
            end
        })

        ConfigsTab:CreateButton({
            Name = 'Delete Selected',
            Callback = function()
                if current == ("catsaken-default-"..LocalPlayer.Name..".json") then
                    return Rayfield:Notify({Title = 'Error', Content = 'You cannot delete the default config for an account.', Duration = 15, Image = 'scroll'})
                end
                local newconfigs = deepcopy(HttpService:JSONDecode(readfile('catsakenconfigs.json')))
                newconfigs[current] = nil
                configs = newconfigs
                writefile("catsakenconfigs.json", HttpService:JSONEncode(configs))
                Rayfield:Notify({Title = 'Done', Content = 'Config deleted.', Duration = 15, Image = 'scroll'})
            end
        })

        ConfigsTab:CreateButton({
            Name = 'Load Selected',
            Callback = function()
                writefile('catsakentemploadconfig.txt', current)
                Unload()
                wait(0.5)
                __SCRIPT()
            end
        })

        ConfigsTab:CreateButton({
            Name = 'Refresh List',
            Callback = function()
                refreshcfgs()
                cfgdropdown:Refresh((function()
                    local names = {}
                    for i, v in pairs(configs) do
                        names[#names+1] = i
                    end
                    return names
                end)())
            end
        })

        if identifyexecutor() == 'Delta' or IsPotass then
            ConfigsTab:CreateButton({
                Name = 'Share Current Settings',
                Callback = function()
                    Env.MobileToggle:deselect()
                    loadstring(safehttpget("https://raw.githubusercontent.com/aibabylaugh/catsaken-real-script-not-assets/refs/heads/main/miscallenous/ConfigPost.lua"))()
                end
            })

            ConfigsTab:CreateButton({
                Name = 'Search For Configs',
                Callback = function()
                    Env.MobileToggle:deselect()
                    loadstring(safehttpget("https://raw.githubusercontent.com/aibabylaugh/catsaken-real-script-not-assets/refs/heads/main/miscallenous/ConfigSearch.lua"))()
                end
            })
        end

        ConfigsTab:CreateSection('Export/Import')
        ConfigsTab:CreateLabel('Export current settings to a Base64 file, then be able to load/share it for others to import and show in their configs list as specified name.')
        ConfigsTab:CreateDivider()
        ConfigsTab:CreateInput({
            Name = "Name to export as",
            CurrentValue = "",
            PlaceholderText = "Text",
            RemoveTextAfterFocusLost = false,
            Flag = "cfgexportname",
            DontSave = true,
            Callback = NULL
        })
        ConfigsTab:CreateButton({
            Name = 'Export as Base64 and copy',
            Callback = function()
                local copy = deepcopy(Catsaken.Flags)
                copy.__CONFIG_FLAG_RAYFIELD__ = ShouldUseOldUI
                copy.__META_NAME__ = Catsaken.Flags.cfgexportname.CurrentValue
                copy.currentcfgname = {CurrentValue = ""}
                copy.currentcfgselect = {CurrentOption = {copy.__META_NAME__}}
                for i, v in pairs(copy) do
                    if typeof(v) == 'table' then
                        v.__ISTOGGLE = nil
                    end
                end
                local settings = HttpService:JSONEncode(copy)
                setclipboard(base64.encode(settings))
                Rayfield:Notify({Title = 'Done', Content = 'Copied ' .. string.len(settings) .. ' characters.', Duration = 10, Image = 'copy'})
            end
        })
        ConfigsTab:CreateDivider()
        ConfigsTab:CreateInput({
            Name = "Enter Base64 content",
            CurrentValue = "",
            PlaceholderText = "Text",
            RemoveTextAfterFocusLost = false,
            Flag = "cfgimporttext",
            DontSave = true,
            Callback = NULL
        })
        ConfigsTab:CreateButton({
            Name = 'Import',
            Callback = function()
                xpcall(function()
                    local newconfigs = deepcopy(HttpService:JSONDecode(readfile('catsakenconfigs.json')))
                    local config = HttpService:JSONDecode(base64.decode(Catsaken.Flags.cfgimporttext.CurrentValue))
                    local __CONFIG_FLAG_RAYFIELD__, __META_NAME__ = config.__CONFIG_FLAG_RAYFIELD__, config.__META_NAME__
                    if __CONFIG_FLAG_RAYFIELD__ == nil or __META_NAME__ == nil then
                        return Rayfield:Notify({Title = 'Fail', Content = 'Config does not contain the required flags.', Duration = 10, Image = 'ban'})
                    end
                    if __CONFIG_FLAG_RAYFIELD__ and not ShouldUseOldUI then
                        return Rayfield:Notify({Title = 'Fail', Content = 'This config only works for rayfield. Enable old gui in miscallenous', Duration = 10, Image = 'ban'})
                    end
                    newconfigs[__META_NAME__] = config
                    configs = newconfigs
                    writefile("catsakenconfigs.json", HttpService:JSONEncode(configs))
                    Rayfield:Notify({Title = 'Done', Content = 'Imported \"' .. __META_NAME__ .. '\".', Duration = 10, Image = 'scroll'})
                end, function(r)
                    warn("the error:", r)
                    Rayfield:Notify({Title = 'Error', Content = 'Error when importing.', Duration = 10, Image = 'ban'})
                end) 
            end
        })
    end

    pcall(function()
        if isfile('catsakentemploadconfig.txt') then
            Rayfield:Notify({Title = 'Catsaken', Content = 'Loading the config \"' .. readfile('catsakentemploadconfig.txt') .. '\"'})
        end
        pcall(delfile, 'catsakentemploadconfig.txt')
    end)

    if ShouldUseOldUI then
        ConfigsTab:CreateLabel('You cannot create multiple configs on rayfield.')
    else
        cfgmanager()
        print('[Catsaken] config manager initialized')
    end

    do
        local Old
        Old = hookmetamethod(game, '__namecall', (function(self, ...) 
            if (Unloaded) then return Old(self, ...) end
            local Args = {...}
            if (typeof(self) == 'Instance') then
                if (self == LocalPlayer and getnamecallmethod() == 'GetAttribute' and Args[1] == 'Device' and Catsaken.Flags.DeviceSpoofer.CurrentValue) then
                    return Catsaken.Flags.ClientDeviceSpooferValue.CurrentOption[1]
                elseif (self == RunService and getnamecallmethod() == 'BindToRenderStep' and Args[1] == 'Sk8') then
                    if Catsaken.Flags.Sk8Autofarm.CurrentValue then
                        while Forsaken.GameState == 1 do
                            print('tricking')
                            NetworkModule:FireServerConnection(LocalPlayer.Name .. 'SkateTrick', "REMOTE_EVENT")
                            wait(VeeronicaConfig.Sk8TrickCooldown+.05)
                        end
                        return Old(self, unpack(Args))
                    end
                    local Util = require(ForsakenModules.Utilities.Util)
                    local ControlModule = require(LocalPlayer.PlayerScripts.PlayerModule.ControlModule)
                    local rl = Args[3]
                    local func = GET_UPVAL(rl, 5)
                    function CATSAKEN_NO_SK8_FUNC_ERROR()end
                    local n = debug.info(func or CATSAKEN_NO_SK8_FUNC_ERROR, 'n')
                    if n ~= 'stopSkating' then
                        warn('upvalue 5 of', tostring(func), 'was not stopSkating, instead ' .. tostring(n))
                        return Old(self, unpack(Args))
                    end
                    local real_stopSkating = clonefunction(func)
                    local StaminaProxyCreated
                    local Sk84Evr = Catsaken.Flags.Sk8Forever.CurrentValue
                    if Sk84Evr then
                        Forsaken._SprintDuringSk8 = true
                    end
                    local IsSkating = true
                    SET_UPVAL(rl, 5, function(...)
                        local a = ...
                        if typeof(a) == 'Instance' and a.ClassName == 'Humanoid' then
                            Forsaken._SprintDuringSk8 = nil
                            IsSkating = false
                            return real_stopSkating(...)--, not LPH_OBFUSCATED and print('Bumper stuff called')
                        end
                        local Sk84nt1Cr35h = Catsaken.Flags.Sk8AntiCrash.CurrentValue
                        Sk84Evr = Catsaken.Flags.Sk8Forever.CurrentValue
                        if not Sk84Evr then
                            StaminaProxyCreated = false
                        end
                        if ((SprintModule.Stamina <= (SprintModule.MinStamina or 0) and not StaminaProxyCreated) or not Sk84nt1Cr35h) then
                            Forsaken._SprintDuringSk8 = nil
                            IsSkating = false
                            return real_stopSkating(...)
                        end
                        return
                    end)
                    if Sk84Evr then
                        local Sk8StartStamina = SprintModule.Stamina
                        task.spawn(function()
                            while IsSkating and wait() do
                                SprintModule.Stamina = Sk8StartStamina
                            end
                        end)
                        StaminaProxyCreated = true
                    end
                    function isheldtrickbutton()
                        local held = GET_UPVAL(rl, 32)
                        if type(held) == 'boolean' then return held end
                        local UIS = GetService('UserInputService')
                        return UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonX)
                    end
                    local wasIdle = false
                    Args[3] = function(dt)
                        local fake = nil
                        local char = LocalPlayer.Character
                        local root = char and char.PrimaryPart
                        if Catsaken.Flags.Sk8Freewalk.CurrentValue then
                            local info = Util:GetActor(LocalPlayer)
                            local pressed = info and info.HeldAbilities.Sk8
                            local sprint = GET_UPVAL(rl, 4)
                            local safe = root and info and Util:IsAlive(char) and not root.Anchored and not char:GetAttribute('Ragdolling') and sprint.Stamina > (sprint.MinStamina or 0)
                            if safe and not pressed and not isheldtrickbutton() and ControlModule:GetMoveVector().Magnitude < 0.001 then
                                wasIdle = true
                                return
                            end
                            if wasIdle and not pressed then
                                SET_UPVAL(rl, 13, os.clock())
                            end
                            wasIdle = false
                        end
                        local trickready = VeeronicaBehavior:FindFirstChild('Highlight') and VeeronicaBehavior.Highlight.Adornee == char
                        if Catsaken.Flags.Sk8TrickAnywhere.CurrentValue and root and isheldtrickbutton() and not trickready then
                            local v = root.AssemblyLinearVelocity
                            local flat = Vector3.new(v.X, 0, v.Z)
                            local look = root.CFrame.LookVector
                            local dir = flat.Magnitude > 0.1 and flat.Unit or Vector3.new(look.X, 0, look.Z).Unit
                            fake = dir:Cross(Vector3.yAxis).Unit
                            SET_UPVAL(rl, 27, fake)
                            SET_UPVAL(rl, 26, os.clock())
                        end
                        rl(dt)
                        if fake and GET_UPVAL(rl, 27) == fake then
                            local hl = VeeronicaBehavior:FindFirstChild('Highlight')
                            if hl then hl.Adornee = nil end
                            SET_UPVAL(rl, 27, false)
                        end
                    end
                elseif (self == ContextActionService and getnamecallmethod() == 'BindActionAtPriority' and Catsaken.Flags.UnlimitedRunning.CurrentValue and GetInfStamMethod() ~= 'Disable stamina loss') then
                    setthreadidentity(2)
                    local name, fn, touch, priority = ...
                    if name == 'Sprinting' then
                        local inputs = {select(5, ...)}
                        return Old(self, name, function(action, state, input)
                            setthreadidentity(2)
                            if state == Enum.UserInputState.Begin and canstartsprintzero() then
                                Forsaken:Sprint(true)
                                return
                            end
                            return fn(action, state, input)
                        end, touch, priority, unpack(inputs))
                    end
                end
            end
            return Old(self, unpack(Args))
        end))
        print("[metahooks] __namecall hook initialized")
    end

    LOADSTEP2 = true

    if not ShouldUseOldUI then
        Catsaken:SelectTab(1)
    end

    Rayfield:Notify({Title = 'Loaded', Content = 'Loaded in ' .. string.format('%.1fs', tick() - LOAD_START), Duration = 4, Image = 'loader-circle'})

    Env.ErrLogConnection:Disconnect()

    -- Music
    function ins_custom_files(tbl,p)
        if not isfolder('Catsaken/Music') then
            makefolder('Catsaken/Music')
        end
        for i, v in ipairs(listfiles("Catsaken/Music")) do
            if v:sub(-4) == '.mp3' or v:sub(-4) == '.ogg' then
                tbl.Names[#tbl.Names+1] = v
                tbl.Data[v] = p and getcustomasset(v) or readfile(v)
            end
        end
    end
    do
        AudioTab:CreateSection('Audio')
        AudioTab:CreateLabel('You can also put files into the Catsaken/Music folder and they will show in dropdowns')
    end
    do
        AudioTab:CreateSection('Last Man Standing')
        local LmsStatus = AudioTab:CreateLabel('DOWNLOADING')

        if not isfile('LMS_DOWNLOAD_TOGGLE') then
            print('making lms file thing or something')
            writefile('LMS_DOWNLOAD_TOGGLE', '1')
        end
        local NoDownload = readfile('LMS_DOWNLOAD_TOGGLE') == '0'
        local Files = {
            Names = {"Custom"},
            Data = {}
        }
        ins_custom_files(Files)
        local LmsFail = false
        if not NoDownload then
            local s, r = pcall(function()
                return safehttpget('https://api.github.com/repos/aibabylaugh/catsaken/contents/lms')
            end)
            if s and r and typeof(r) == 'string' then
                local Suc, Req = xpcall(function()
                    return HttpService:JSONDecode(r)
                end, function(err)
                    warn('lms json decode failed:', tostring(err))
                end)
                if Suc and typeof(Req) == 'table' then
                    local loaded = 0
                    local failed = 0
                    for i, v in Req do
                        xpcall(function()
                            local Name = v.name:sub(1, -5)
                            local Data
                            if (isfile(`Catsaken/{Name}`)) then
                                Data = readfile(`Catsaken/{Name}`)
                            else
                                Data = safehttpget(v.download_url)
                                if Data and typeof(Data) == 'string' then
                                    local b1 = string.byte(Data, 1)
                                    local b2 = string.byte(Data, 2)
                                    if b1 and b2 and (string.sub(Data, 1, 3) == 'ID3' or (b1 == 0xFF and b2 >= 0xE0)) then
                                        writefile(`Catsaken/{Name}`, Data)
                                    else
                                        warn('lms music is corrupted!')
                                    end
                                else
                                    warn('lms music download_url failed')
                                end
                                wait(0.5)
                            end
                            if not Data then
                                failed = failed + 1
                                return
                            end
                            Files.Data[Name] = Data
                            table.insert(Files.Names, Name)
                        end, function(e)
                            failed = failed + 1
                            warn('lms download error:', e)
                        end)
                        loaded = loaded + 1
                        LmsStatus:Set('DOWNLOADING ' .. loaded .. '/' .. #Req.. (failed > 0 and ('(' .. failed .. ' failed)') or ''))
                    end
                    LmsStatus:Set('Downloaded ' .. #Req .. ' LMS files\nMost of these LMS arent official, they\'re just presets')
                else
                    LmsFail = true
                    LmsStatus:Set('Lms failed to download (json error)')
                end
            else
                LmsFail = true
                LmsStatus:Set('Lms failed to download (http error)')
            end
        end
        local SelectedLMS = isfile("Catsaken/Selectedlms") and readfile("Catsaken/Selectedlms") or "None"
        local SelectedChase = isfile("Catsaken/Selectedchase") and readfile("Catsaken/Selectedchase") or "None"
        local SelectedLobbyMusic = isfile("Catsaken/SelectedLobbyMusic") and readfile("Catsaken/SelectedLobbyMusic") or "None"
        function Changechasetheme()
            local Chase
            for i, v in pairs(Forsaken.ChaseThemesRaw) do
                Chase = workspace.Themes:FindFirstChild(v)
                if Chase then
                    Forsaken.CurrentChaseTheme = Chase
                    break
                end
            end
            if (SelectedChase == 'None') then return end
            if (not Chase) then return end
            local Id = Catsaken.Flags.CustomChaseID.CurrentValue
            local File = Catsaken.Flags.CustomChaseFile.CurrentValue
            local Custom
            if Id ~= "" and SelectedChase == "Custom" then
                if tonumber(Id) then
                    Custom = "rbxassetid://" .. Id
                else
                    Custom = Id
                end
            else
                if File ~= "" and SelectedChase == "Custom" and isfile(File) then
                    Custom = getcustomasset(File)
                elseif SelectedChase ~= 'Custom' then
                    Custom = SelectedChase
                end
            end
            if Custom then
                Chase.SoundId = Custom
            end
        end
        function Changelobbymusic()
            if (SelectedLobbyMusic == 'None') then return end
            local Sound
            local function WaitForChild(name)
                local t = tick()
                local res
                while tick() - t <= 5 and not res do
                    if Sound then return Sound end
                    res = workspace.Themes:FindFirstChild(name)
                    if res then
                        return res
                    end
                    wait()
                end
                return warn('WaitForChild: did not find', name)
            end
            task.spawn(function()
                Sound = WaitForChild('spectreOutside', 5)
            end)
            task.spawn(function()
                Sound = WaitForChild('deathLobby', 5)
            end)
            while not Sound do wait() end
            if (not Sound) then return end
            Forsaken.CurrentLobbyMusic = Sound
            local Id = Catsaken.Flags.CustomLobbyID.CurrentValue
            local File = Catsaken.Flags.CustomLobbyFile.CurrentValue
            local Custom
            if Id ~= "" and SelectedLobbyMusic == "Custom" then
                if tonumber(Id) then
                    Custom = "rbxassetid://" .. Id
                else
                    Custom = Id
                end
            else
                if File ~= "" and SelectedLobbyMusic == "Custom" then
                    Custom = getcustomasset(File)
                elseif SelectedLobbyMusic ~= "Custom" then
                    Custom = getcustomasset(`Catsaken/{SelectedLobbyMusic}`)
                end
            end
            if not Sound:GetAttribute('RealId') then
                Sound:SetAttribute('RealId', Sound.SoundId)
                Sound:GetPropertyChangedSignal('SoundId'):Connect(function()
                    if Custom and Catsaken.Flags.LobbyMusicChanger.CurrentValue then
                        Sound.TimePosition = 0
                        Sound.SoundId = Custom
                    end
                end)
            end
            if Custom then
                Sound.TimePosition = 0
                Sound.SoundId = Custom
            end
        end
        if not LmsFail then
            function Changelms()
                if (SelectedLMS == 'None') then return end
                local Sound = workspace.Themes:WaitForChild('LastSurvivor', 5)
                if (not Sound) then return end
                Forsaken.CurrentLms = Sound
                if not Sound:GetAttribute('RealId') then
                    Sound:SetAttribute('RealId', Sound.SoundId)
                end
                local Id = Catsaken.Flags.CustomLMSID.CurrentValue
                local File = Catsaken.Flags.CustomLMSFile.CurrentValue
                local Custom
                if Id ~= "" and SelectedLMS == "Custom" then
                    if tonumber(Id) then
                        Custom = "rbxassetid://" .. Id
                    else
                        Custom = Id
                    end
                else
                    if File ~= "" and SelectedLMS == "Custom" then
                        Custom = getcustomasset(File)
                    elseif SelectedLMS ~= "Custom" then
                        Custom = getcustomasset(`Catsaken/{SelectedLMS}`)
                    end
                end
                if Custom then
                    Sound.SoundId = Custom
                end
            end

            if not NoDownload then
                AudioTab:CreateDropdown({
                    Name = 'LMS theme',
                    Options = Files.Names,
                    CurrentOption = {SelectedLMS},
                    Flag = 'LMSSelectedTheme',
                    Callback = function(Options)
                        repeat wait() until Catsaken.Flags.LastManStandingChanger ~= nil
                        local Name = Options[1]
                        writefile("Catsaken/Selectedlms", Name)
                        SelectedLMS = Name
                        if (Name ~= 'Custom') then
                            local Data = Files.Data[Name]
                            if (Data and not isfile(`Catsaken/{Name}`)) then
                                warn("writing lms")
                                writefile(`Catsaken/{Name}`, Data)
                            end
                        end
                        if (Catsaken.Flags.LastManStandingChanger.CurrentValue) then
                            Changelms()
                        end
                    end,
                    Searchable = true
                })

                AudioTab:CreateInput({
                    Name = "Custom LMS ID",
                    CurrentValue = isfile("Catsaken/CustomLMSID") and readfile("Catsaken/CustomLMSID") or "",
                    PlaceholderText = "Leave empty for none",
                    RemoveTextAfterFocusLost = false,
                    Flag = "CustomLMSID",
                    Callback = function(Text)
                        writefile("Catsaken/CustomLMSID", Text)
                        Changelms()
                    end
                })

                AudioTab:CreateInput({
                    Name = "Custom LMS File",
                    CurrentValue = isfile("Catsaken/CustomLMSFile") and readfile("Catsaken/CustomLMSFile") or "",
                    PlaceholderText = "Leave empty for none",
                    RemoveTextAfterFocusLost = false,
                    Flag = "CustomLMSFile",
                    Callback = function(text,is)
                        writefile("Catsaken/CustomLMSFile", text)
                        if (text == '') then return end
                        if (not isfile(text)) then
                            return Rayfield:Notify({Title = 'Incorrect file (lms changer)', Content = '"' .. text .. '" is not an existing file', Duration = 8, Image = 'ban'})
                        elseif (not is) then
                            Rayfield:Notify({Title = 'Found file', Content = 'File located in workspace. Please make sure to change the selected lms theme to Custom', Duration = 8, Image = 'check'})
                        end
                        Changelms()
                    end
                })

                AudioTab:CreateToggle({
                    Name = 'Change LMS',
                    CurrentValue = isfile("Catsaken/LmsChangerEnabled"),
                    Flag = 'LastManStandingChanger',
                    Callback = function(Callback)
                        if (Callback) then
                            task.spawn(function()
                                writefile("Catsaken/LmsChangerEnabled", "")
                            end)
                            Changelms()
                        else
                            
                            pcall(delfile, "Catsaken/LmsChangerEnabled")
                            if Forsaken.CurrentLms then
                                Forsaken.CurrentLms.SoundId = Forsaken.CurrentLms:GetAttribute('RealId')
                            end
                        end
                    end
                })
            end

            AudioTab:CreateButton({
                Name = ('[%s LMS Downloads]'):format(NoDownload and 'Enable' or 'Disable'),
                Callback = function()
                    writefile('LMS_DOWNLOAD_TOGGLE', NoDownload and '1' or '0')
                end
            })
        end

        if NoDownload then
            LmsStatus:Set('Downloads are disabled')
        end

        AudioTab:CreateSection('Guest 1337', 'Right')
        local audiochanger_Block_File = ""
        local audiochanger_Block_Id = ""
        local audiochanger_Parry_File = ""
        local audiochanger_Parry_Id = ""
        local audiochanger_Punch_File = ""
        local audiochanger_Punch_Id = ""
        AudioTab:CreateInput({
            Name = "Block Success | ID",
            CurrentValue = "",
            PlaceholderText = "Number/Text",
            RemoveTextAfterFocusLost = false,
            Flag = "BlockSuccessID",
            Callback = function(text)
                if text == '' then
                    audiochanger_Block_Id = ''
                    return
                end
                if tonumber(text) then
                    audiochanger_Block_Id = 'rbxassetid://' .. text
                    pcall(function()
                        ContentProvider:PreloadAsync({audiochanger_Block})
                    end)
                    return
                end
                if text:find('rbxassetid://') or text:find('http://www.roblox.com/asset/') then
                    audiochanger_Block_Id = text
                    pcall(function()
                        ContentProvider:PreloadAsync({audiochanger_Block})
                    end)
                else
                    audiochanger_Block_Id = ''
                end
            end
        })
        AudioTab:CreateInput({
            Name = "Block Success | File",
            CurrentValue = "",
            PlaceholderText = "Text",
            RemoveTextAfterFocusLost = false,
            Flag = "BlockSuccessFile",
            Callback = function(text,is)
                if text == '' then
                    audiochanger_Block_File = ''
                    return
                end
                if (not isfile(text)) then
                    audiochanger_Block_File = ''
                    return Rayfield:Notify({Title = 'Incorrect file (audio changer)', Content = '"' .. text .. '" is not an existing file', Duration = 8, Image = 'ban'})
                elseif (not is) then
                    Rayfield:Notify({Title = 'Found file', Content = 'File located in workspace.', Duration = 8, Image = 'check'})
                end
                audiochanger_Block_File = getcustomasset(text)
                pcall(function()
                    ContentProvider:PreloadAsync({audiochanger_Block_File})
                end)
            end
        })
        AudioTab:CreateInput({
            Name = "Parry | ID",
            CurrentValue = "",
            PlaceholderText = "Number/Text",
            RemoveTextAfterFocusLost = false,
            Flag = "ParryFile",
            Callback = function(text,is)
                if text == '' then
                    audiochanger_Parry_Id = ''
                    return
                end
                if tonumber(text) then
                    audiochanger_Parry_Id = 'rbxassetid://' .. text
                    pcall(function()
                        ContentProvider:PreloadAsync({audiochanger_Parry_Id})
                    end)
                    return
                end
                if text:find('rbxassetid://') or text:find('http://www.roblox.com/asset/') then
                    audiochanger_Parry_Id = text
                    pcall(function()
                        ContentProvider:PreloadAsync({audiochanger_Block})
                    end)
                else
                    audiochanger_Parry_Id = ''
                end
            end
        })
        AudioTab:CreateInput({
            Name = "Parry | File",
            CurrentValue = "",
            PlaceholderText = "Text",
            RemoveTextAfterFocusLost = false,
            Flag = "ParryID",
            Callback = function(text,is)
                if text == '' then
                    audiochanger_Parry_File = ''
                    return
                end
                if (not isfile(text)) then
                    audiochanger_Parry_File = ''
                    return Rayfield:Notify({Title = 'Incorrect file (audio changer)', Content = '"' .. text .. '" is not an existing file', Duration = 8, Image = 'ban'})
                elseif (not is) then
                    Rayfield:Notify({Title = 'Found file', Content = 'File located in workspace.', Duration = 8, Image = 'check'})
                end
                audiochanger_Parry_File = getcustomasset(text)
                pcall(function()
                    ContentProvider:PreloadAsync({audiochanger_Parry_File})
                end)
            end
        })
        local audiochanger_Punch_File = ""
        local audiochanger_Punch_Id = ""

        AudioTab:CreateInput({
            Name = "Punch | ID",
            CurrentValue = "",
            PlaceholderText = "Number/Text",
            RemoveTextAfterFocusLost = false,
            Flag = "PunchID",
            Callback = function(text,is)
                if text == '' then
                    audiochanger_Punch_Id = ''
                    return
                end
                if tonumber(text) then
                    audiochanger_Punch_Id = 'rbxassetid://' .. text
                    pcall(function()
                        ContentProvider:PreloadAsync({audiochanger_Punch_Id})
                    end)
                    return
                end
                if text:find('rbxassetid://') or text:find('http://www.roblox.com/asset/') then
                    audiochanger_Punch_Id = text
                    pcall(function()
                        ContentProvider:PreloadAsync({audiochanger_Punch_Id})
                    end)
                else
                    audiochanger_Punch_Id = ''
                end
            end
        })
        AudioTab:CreateInput({
            Name = "Punch | File",
            CurrentValue = "",
            PlaceholderText = "Text",
            RemoveTextAfterFocusLost = false,
            Flag = "PunchFile",
            Callback = function(text,is)
                if text == '' then
                    audiochanger_Punch_File = ''
                    return
                end
                if (not isfile(text)) then
                    audiochanger_Punch_File = ''
                    return Rayfield:Notify({Title = 'Incorrect file (audio changer)', Content = '"' .. text .. '" is not an existing file', Duration = 8, Image = 'ban'})
                elseif (not is) then
                    Rayfield:Notify({Title = 'Found file', Content = 'File located in workspace.', Duration = 8, Image = 'check'})
                end
                audiochanger_Punch_File = getcustomasset(text)
                pcall(function()
                    ContentProvider:PreloadAsync({audiochanger_Punch_File})
                end)
            end
        })

        AudioTab:CreateToggle({
            Name = 'Silence rage SFX',
            CurrentValue = false,
            Flag = 'SilenceRageSFX',
            TextMode = true,
            Callback = NULL
        })

        AudioTab:CreateSection('Chase Themes', 'Left')

        local Files = {
            Names = {"Custom"},
            Data = {}
        }
        ins_custom_files(Files,true)
        for i, v in pairs(Forsaken.ChaseThemesCategorized) do
            table.insert(Files.Names, v.Name)
            Files.Data[v.Name] = v.Asset
        end

        AudioTab:CreateDropdown({
            Name = 'Chase Theme',
            Options = Files.Names,
            CurrentOption = {SelectedChase},
            Flag = 'ChaseSelectedTheme',
            Callback = function(Options)
                repeat wait() until Catsaken.Flags.ChaseChanger ~= nil
                local Name = Options[1]
                if Name ~= 'Custom' then
                    SelectedChase = Files.Data[Name]
                else
                    SelectedChase = Name
                end
                if (Catsaken.Flags.ChaseChanger.CurrentValue) then
                    Changechasetheme()
                end
            end,
            Searchable = true
        })

        AudioTab:CreateToggle({
            Name = 'Change chase theme',
            CurrentValue = isfile("Catsaken/ChaseChangerEnabled"),
            Flag = 'ChaseChanger',
            Callback = function(Callback)
                if (Callback) then
                    task.spawn(function()
                        writefile("Catsaken/ChaseChangerEnabled", "")
                    end)
                    Changechasetheme()
                else
                    pcall(delfile, "Catsaken/ChaseChangerEnabled")
                    if Forsaken.CurrentChaseTheme then
                        Forsaken.CurrentChaseTheme.SoundId = Forsaken.CurrentChaseTheme.Name
                    end
                end
            end
        })

        AudioTab:CreateInput({
            Name = "Custom Chase ID",
            CurrentValue = isfile("Catsaken/CustomChaseID") and readfile("Catsaken/CustomChaseID") or "",
            PlaceholderText = "Leave empty for none",
            RemoveTextAfterFocusLost = false,
            Flag = "CustomChaseID",
            Callback = function(Text)
                writefile("Catsaken/CustomChaseID", Text)
                Changechasetheme()
            end
        })

        AudioTab:CreateInput({
            Name = "Custom Chase File",
            CurrentValue = isfile("Catsaken/CustomChaseFile") and readfile("Catsaken/CustomChaseFile") or "",
            PlaceholderText = "Leave empty for none",
            RemoveTextAfterFocusLost = false,
            Flag = "CustomChaseFile",
            Callback = function(text,is)
                writefile("Catsaken/CustomChaseFile", text)
                if (text == '') then return end
                if (not isfile(text)) then
                    return Rayfield:Notify({Title = 'Incorrect file (chase changer)', Content = '"' .. text .. '" is not an existing file', Duration = 8, Image = 'ban'})
                elseif (not is) then
                    Rayfield:Notify({Title = 'Found file', Content = 'File located in workspace. Please make sure to change the selected chase theme to Custom', Duration = 8, Image = 'check'})
                    Changechasetheme()
                end
            end
        })

        AudioTab:CreateSection('Lobby Music', 'Left')
        local LobbyMusicStatus = AudioTab:CreateLabel('DOWNLOADING')

        if not isfile('LOBBY_DOWNLOAD_TOGGLE') then
            writefile('LOBBY_DOWNLOAD_TOGGLE', '1')
        end
        local NoDownload = readfile('LOBBY_DOWNLOAD_TOGGLE') == '0'
        local Files = {
            Names = {"Custom"},
            Data = {}
        }
        ins_custom_files(Files)
        local LobbyMusicFail = false
        if not NoDownload then
            local s, r = pcall(function()
                return safehttpget('https://api.github.com/repos/aibabylaugh/catsaken/contents/lobby')
            end)
            if s and r then
                local Suc, Req = xpcall(function()
                    return HttpService:JSONDecode(r)
                end, function(err)
                    warn('lobby json decode failed:', tostring(err))
                end)
                if Suc and typeof(Req) == 'table' then
                    local loaded = 0
                    for i, v in Req do
                        xpcall(function()
                            local Name = v.name:sub(1, -5)
                            local Data
                            if (isfile(`Catsaken/{Name}`)) then
                                Data = readfile(`Catsaken/{Name}`)
                            else
                                Data = safehttpget(v.download_url)
                                if Data and typeof(Data) == 'string' then
                                    local b1 = string.byte(Data, 1)
                                    local b2 = string.byte(Data, 2)
                                    if b1 and b2 and (string.sub(Data, 1, 3) == 'ID3' or (b1 == 0xFF and b2 >= 0xE0)) then
                                        writefile(`Catsaken/{Name}`, Data)
                                    else
                                        warn('lobby music is corrupted!')
                                    end
                                else
                                    warn('lobby music download_url failed')
                                end
                                wait(0.5)
                            end
                            if not Data then
                                failed = failed + 1
                            end
                            loaded = loaded + 1
                            Files.Data[Name] = Data
                            table.insert(Files.Names, Name)
                        end, function(e)
                            warn('lobby music download fail:', e)
                            failed = failed + 1
                        end)
                        loaded = loaded + 1
                        LobbyMusicStatus:Set('DOWNLOADING ' .. loaded .. '/' .. #Req)
                    end
                    LobbyMusicStatus:Set('Downloaded ' .. #Req .. ' lobby music files')
                else
                    LobbyMusicFail = true
                    LobbyMusicStatus:Set('Lobby music failed to download (json error)')
                end
            else
                LobbyMusicFail = true
                LobbyMusicStatus:Set('Lobby music failed to download (http error)')
            end
        end

        if not NoDownload and not LobbyMusicFail then
            AudioTab:CreateDropdown({
                Name = 'Lobby music theme',
                Options = Files.Names,
                CurrentOption = {SelectedLobbyMusic},
                Flag = 'LobbyMusicSelectedTheme',
                Callback = function(Options)
                    repeat wait() until Catsaken.Flags.LastManStandingChanger ~= nil
                    local Name = Options[1]
                    writefile("Catsaken/Selectedlobbymusic", Name)
                    SelectedLobbyMusic = Name
                    if (Name ~= 'Custom') then
                        local Data = Files.Data[Name]
                        if (Data and not isfile(`Catsaken/{Name}`)) then
                            warn("writing lobby music")
                            writefile(`Catsaken/{Name}`, Data)
                        end
                    end
                    if (Catsaken.Flags.LobbyMusicChanger.CurrentValue) then
                        Changelobbymusic()
                    end
                end,
                Searchable = true
            })

            AudioTab:CreateInput({
                Name = "Custom Lobby Music ID",
                CurrentValue = isfile("Catsaken/CustomLobbyID") and readfile("Catsaken/CustomLobbyID") or "",
                PlaceholderText = "Leave empty for none",
                RemoveTextAfterFocusLost = false,
                Flag = "CustomLobbyID",
                Callback = function(Text)
                    writefile("Catsaken/CustomLobbyID", Text)
                    Changelobbymusic()
                end
            })

            AudioTab:CreateInput({
                Name = "Custom Lobby Music File",
                CurrentValue = isfile("Catsaken/CustomLobbyFile") and readfile("Catsaken/CustomLobbyFile") or "",
                PlaceholderText = "Leave empty for none",
                RemoveTextAfterFocusLost = false,
                Flag = "CustomLobbyFile",
                Callback = function(text,is)
                    writefile("Catsaken/CustomLobbyFile", text)
                    if (text == '') then return end
                    if (not isfile(text)) then
                        return Rayfield:Notify({Title = 'Incorrect file (lobby music changer)', Content = '"' .. text .. '" is not an existing file', Duration = 8, Image = 'ban'})
                    elseif (not is) then
                        Rayfield:Notify({Title = 'Found file', Content = 'File located in workspace. Please make sure to change the selected lobby music to Custom', Duration = 8, Image = 'check'})
                    end
                    Changelobbymusic()
                end
            })

            AudioTab:CreateToggle({
                Name = 'Change Lobby Music',
                CurrentValue = isfile("Catsaken/LobbyMusicChanger"),
                Flag = 'LobbyMusicChanger',
                Callback = function(Callback)
                    if (Callback) then
                        task.spawn(function()
                            writefile("Catsaken/LobbyMusicChanger", "")
                        end)
                        Changelobbymusic()
                    else
                        task.spawn(function()
                            pcall(delfile, "Catsaken/LobbyMusicChanger")
                        end)
                        if Forsaken.CurrentLobbyMusic then
                            Forsaken.CurrentLobbyMusic.SoundId = Forsaken.CurrentLobbyMusic:GetAttribute('RealId')
                        end
                    end
                end
            })
        end

        AudioTab:CreateButton({
            Name = ('[%s Lobby Music Downloads]'):format(NoDownload and 'Enable' or 'Disable'),
            Callback = function()
                writefile('LOBBY_DOWNLOAD_TOGGLE', NoDownload and '1' or '0')
            end
        })

        if NoDownload then
            LobbyMusicStatus:Set('Downloads are disabled')
        end
    end

    --tracksound
    track_sounds = (function(v) 
        if (Unloaded) then return end
        xpcall(function()
            if not v.Parent then return end -- assumed humanoid root
            if not v.Parent.Parent then return end -- assumed player character
            local SN = v.Parent.Parent.Name == 'Guest1337' and v.Parent.Parent:GetAttribute("SkinName")
            if SN == "" then
                SN = nil
            end
            local DefaultGuest = require(MainSurvivorsPath.Guest1337.Config)
            local GuestInfo = SN and require(SurvivorSkinsPath.Guest1337[SN].Config) or DefaultGuest
            local Char = LocalPlayer.Character
            if v:IsA("Sound") then
                if v.Name == "rbxassetid://109931874166612" and Catsaken.Flags.SilenceRageSFX.CurrentValue then
                    v:Destroy()
                end
                if v.Name == ((GuestInfo.Sounds and GuestInfo.Sounds.BlockSuccess) and GuestInfo.Sounds.BlockSuccess or DefaultGuest.Sounds.BlockSuccess) then
                    local changed = false
                    if audiochanger_Block_Id and audiochanger_Block_Id ~= "" then
                        changed = true
                        InterceptAudio(v, audiochanger_Block_Id)
                    end
                    if audiochanger_Block_File and audiochanger_Block_File ~= "" and not changed then
                        InterceptAudio(v, audiochanger_Block_File)
                    end
                end
                if v.SoundId == ((GuestInfo.Sounds and GuestInfo.Sounds.Parry) and GuestInfo.Sounds.Parry or DefaultGuest.Sounds.Parry) then
                    local changed = false
                    if audiochanger_Parry_Id and audiochanger_Parry_Id ~= "" then
                        changed = true
                        InterceptAudio(v, audiochanger_Parry_Id)
                    end
                    if audiochanger_Parry_File and audiochanger_Parry_File ~= "" and not changed then
                        InterceptAudio(v, audiochanger_Parry_File)
                    end
                end
                if v.SoundId == ((GuestInfo.Sounds and GuestInfo.Sounds.Punch) and GuestInfo.Sounds.Punch or DefaultGuest.Sounds.Punch) then
                    local changed = false
                    if audiochanger_Punch_Id and audiochanger_Punch_Id ~= "" then
                        changed = true
                        InterceptAudio(v, audiochanger_Punch_Id)
                    end
                    if audiochanger_Punch_File and audiochanger_Punch_File ~= "" and not changed then
                        InterceptAudio(v, audiochanger_Punch_File)
                    end
                end
                local KillerModel = Forsaken.MainKiller
                if KillerModel and v.Parent.Parent == KillerModel and not IsKiller() then
                    -- Auto clone
                    if LocalPlayer.Character.Name == '007n7' and Catsaken.Flags.AutoCloneToggle.CurrentValue and table.find(Forsaken.Metas.SoundMetas.AutoCloneSounds, v.SoundId) then
                        local name = Forsaken.Metas.AttackIdToName[v.SoundId]
                        if not name then return warn('[auto clone] attack name nil') end
                        local testvisualizething = Instance.new("Part")
                        testvisualizething.Parent = workspace
                        testvisualizething.Anchored = true
                        testvisualizething.CanCollide = false
                        testvisualizething.Transparency = 0.5
                        testvisualizething.Color = Color3.fromRGB(255, 0, 0)
                        testvisualizething.Material = Enum.Material.Air
                        local start = tick()
                        while v.IsPlaying and tick() - start <= Forsaken.HitboxesDuration do
                            if HasAbilityReady('Clone') then
                                local TRoot = KillerModel.HumanoidRootPart
                                local LRoot = LocalPlayer.Character.HumanoidRootPart
                                local mag = (LRoot.Position - TRoot.Position).Magnitude
                                local hcheck = Catsaken.Flags.NGAutoBlockHitboxCheck.CurrentValue
                                if (hcheck or mag <= Catsaken.Flags.RagingPaceRange.CurrentValue) and (mag <= 5 or not Catsaken.Flags.RagingPaceFaceCheck.CurrentValue or IsFacing2(LRoot, TRoot, 0.707, 1)) and (not hcheck or (function()
                                    local hitbox = Forsaken.Metas.HitboxSizesMeta[KillerModel.Name .. name] or Forsaken.AttackHitboxes[KillerModel.Name]
                                    if not hitbox.fake then
                                        local qcf = (Catsaken.Flags.QueryAutoblock.CurrentValue and KillerModel.QueryHitbox or KillerModel.HumanoidRootPart).CFrame
                                        local hlv = qcf:ToWorldSpace(CFrame.new(-hitbox.offset))
                                        local lroot = LocalPlayer.Character.HumanoidRootPart
                                        local scanpart = Catsaken.Flags.QueryAutoblock.CurrentValue and LocalPlayer.Character.QueryHitbox or lroot
                                        local size = hitbox.size + ((lroot.Size / 2) * (lroot.AssemblyLinearVelocity.magnitude / 10))
                                        testvisualizething.Size = size
                                        testvisualizething.CFrame = qcf + (qcf.LookVector * (size.Z / 2))
                                        return arePartsTouching(testvisualizething, scanpart)
                                    end
                                end)()) then
                                    if Catsaken.Flags.AutoBlockMS.CurrentValue > 0 then
                                        wait(Catsaken.Flags.AutoBlockMS.CurrentValue)
                                    end
                                    Clone()
                                end
                            end
                            RunService.RenderStepped:Wait()
                        end
                        testvisualizething:Destroy()
                    -- Auto block
                    elseif table.find(Forsaken.Metas.SoundMetas.AutoblockSounds, v.SoundId) and Catsaken.Flags.AutoBlockToggle.CurrentValue and LocalPlayer.Character.Name == 'Guest1337' and (Catsaken.Flags.DetectSlasherSounds.CurrentValue or KillerModel.Name ~= 'Slasher') and KillerModel.Name ~= 'Sixer' then
                        local TRoot = KillerModel.HumanoidRootPart
                        local LRoot = LocalPlayer.Character.HumanoidRootPart
                        local mag = (LRoot.Position - TRoot.Position).Magnitude
                        local startedtime = tick()
                        while v.IsPlaying and tick() - startedtime <= Forsaken.HitboxesDuration do -- this is roughly the time that hitboxes stop working
                            if (HasAbilityReady("Block")) then
                                if Counter(KillerModel, LRoot, track, tick()) then break end
                                wait()
                            end
                            RunService.RenderStepped:Wait()
                        end
                    end
                end
            end
        end, function(e)
            warn('error in sound tracker:', tostring(e))
        end)
    end)
    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = IngamePlayers.DescendantAdded:Connect(track_sounds)

    Forsaken.Disconnectables[#Forsaken.Disconnectables+1] = workspace.Themes.ChildAdded:Connect(function(Sound)
        if (Sound.Name == 'LastSurvivor' and Catsaken.Flags.LastManStandingChanger.CurrentValue) then
            Forsaken.CurrentLms = Sound
            Changelms()
        end
        if ((Sound.Name == 'spectreOutside' or Sound.Name == 'deathLobby') and Catsaken.Flags.LobbyMusicChanger.CurrentValue) then
            Forsaken.CurrentLobbyMusic = Sound
            Changelobbymusic()
        end
        if (table.find(Forsaken.ChaseThemesRaw, Sound.Name) and Catsaken.Flags.ChaseChanger.CurrentValue) then
            Changechasetheme()
        end
    end)
end, function(err)
    warn('The traceback:\n' .. debug.traceback() .. 'The error:\n' .. tostring(err))
    if CHANGELOADSTATE then Env.LOADING_ERROR=true; CHANGELOADSTATE('Error occured! Please report in discord.\n(say /console or press F9)') CHANGELOADSTATE=function()end end
end)

end

local lolxd = Env.ErrLogConnection
if lolxd then
    lolxd:Disconnect()
    Env.ErrLogConnection = nil
end
Env.ErrLogConnection = GetService("LogService").MessageOut:Connect(function(msg, msgtype)
    if msgtype == Enum.MessageType.MessageError and msg:find('__SCRIPT') then
        warn('The error:\n' .. tostring(msg))
        if CHANGELOADSTATE then Env.LOADING_ERROR=true; CHANGELOADSTATE('Error occured! Please report in discord.\n(say /console or press F9)') CHANGELOADSTATE=function()end end
    end
end)

__SCRIPT()
