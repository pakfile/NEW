-- =========================================================================
-- FIRE_MOD ULTIMATE v5.0 (ESP + AKMOD HOOKS + DEEP SCANNER + BAN TRACKER)
-- =========================================================================

-- ========== 1. LOGGER SYSTEM ==========
local function GetLogPath()
    local pkgs = {"com.tencent.ig", "com.pubg.krmobile", "com.vng.pubgmobile", "com.rekoo.pubgm", "com.pubg.imobile"}
    for _, p in ipairs(pkgs) do
        local dir = "/storage/emulated/0/Android/data/" .. p .. "/files"
        local test = io.open(dir .. "/reload.flag", "r")
        if test then test:close() return dir .. "/fire_mod_log.txt" end
    end
    return "/storage/emulated/0/Android/data/com.pubg.imobile/files/fire_mod_log.txt"
end

local LOG_FILE = GetLogPath()
local function Log(message)
    local line = string.format("[FIRE_MOD] [%s] %s", os.date("%H:%M:%S"), tostring(message))
    print(line)
    pcall(function()
        local f = io.open(LOG_FILE, "a")
        if f then f:write(line .. "\n"); f:close() end
    end)
end

Log("========== SESSION START (v5.0) ==========")

-- ========== 2. UTILS & CONFIG ==========
local function GetModule(name, allowRequire)
    local loaded = package and package.loaded and package.loaded[name]
    if loaded then return loaded end
    if allowRequire == false then return nil end
    local ok, module = pcall(require, name)
    if ok then return module end
    return nil
end

local _ReqCache = {}
local function CR(name)
    local m = _ReqCache[name] if m ~= nil then return m ~= false and m or nil end
    local ok, mod = pcall(require, name) _ReqCache[name] = ok and mod or false return ok and mod or nil
end

local _tickerCached = nil
local function GetTicker() 
    if _tickerCached then return _tickerCached end 
    local ok, t = pcall(require, "common.time_ticker") 
    _tickerCached = ok and t or nil 
    return _tickerCached 
end

local function Valid(o) 
    if not o then return false end 
    if slua and slua.isValid then local ok, v = pcall(slua.isValid, o) return ok and v end 
    return true 
end

_G.AK_Features = {
    { id="ESP_LOAI9", val=0 }, { id="ESP9_COUNT", val=0 }, { id="ESP9_NAME", val=0 },
    { id="ESP9_DISTANCE", val=0 }, { id="IPAD_VIEW", val=0 }, { id="IPAD_FOV", val=120 },
}
local _AK_Lookup = {}
for _, f in ipairs(_G.AK_Features) do _AK_Lookup[f.id] = f end

function _G.AK_GetVal(id) local f = _AK_Lookup[id] return f and f.val or 0 end
function _G.GetConfigPath() return "/storage/emulated/0/Android/data/com.tencent.ig/files/SKIN_OP_MENU.ini" end

function _G.AK_LoadINI()
    local file = io.open(_G.GetConfigPath(), "r")
    if not file then return false end
    for line in file:lines() do
        local k, v = line:match('^([%w_]+)%s*=%s*(%d+)$')
        if k and v and _AK_Lookup[k] then _AK_Lookup[k].val = tonumber(v) end
    end
    file:close()
    if _G.g_Fire4flas_MasterShotESP then
        local on = (_G.AK_GetVal("ESP_LOAI9") == 1)
        _G.g_Fire4flas_MasterShotESP.Enabled = on
        _G.g_Fire4flas_MasterShotESP.ShowCounter = (_G.AK_GetVal("ESP9_COUNT") == 1)
        _G.g_Fire4flas_MasterShotESP.ShowName = (_G.AK_GetVal("ESP9_NAME") == 1)
        _G.g_Fire4flas_MasterShotESP.ShowDistance = (_G.AK_GetVal("ESP9_DISTANCE") == 1)
        _G.g_Fire4flas_MasterShotESP.ShowLine = on
    end
    return true
end

-- ========== 3. ESP SYSTEM ==========
_G.g_Fire4flas_MasterShotESP = {
    Enabled = false, ShowCounter = false, ShowName = false, ShowDistance = false, ShowLine = true,
    MaxRangeMeters = 400.0, ScanInterval = 0.55, UpdateInterval = 0.033, TransformInterval = 0.50,
    MaxRendered = 24, CounterY = 36.0, NameFontSize = 10, TracerThickness = 1.80
}

local V2 = import("Vector2D")
local LinearColor = import("LinearColor")
local LINE_COL_VISIBLE = LinearColor(1.0, 0.0, 0.0, 1.0)

local g_Fire4flas_ShotESP = { Canvas = nil, Enemies = {}, Lines = {}, Names = {}, LastScanClock = -999.0, LastWorld = nil }

local function ESPGetCanvas()
    if Valid(g_Fire4flas_ShotESP.Canvas) then return g_Fire4flas_ShotESP.Canvas end
    local root = nil
    pcall(function() local U = CR("GameLua.Mod.BaseMod.Common.UI.InGameUITools") if U and U.GetMainControlBaseUI then root = U.GetMainControlBaseUI() end end)
    if not Valid(root) then return nil end
    local c = nil
    pcall(function() if Valid(root.CanvasPanel_0) then c = root.CanvasPanel_0 end end)
    if Valid(c) then g_Fire4flas_ShotESP.Canvas = c return c end
    return nil
end

local function ESPGetCanvasSize()
    local c = ESPGetCanvas() 
    if not Valid(c) then return 1920, 1080 end
    local cw, ch = 1920, 1080
    pcall(function() 
        local geo = c:GetCachedGeometry() 
        if geo then
            local s = geo:GetLocalSize() 
            if s and s.X > 0 then cw, ch = s.X, s.Y end 
        end 
    end)
    return cw, ch
end

local function ESPProject(pc, wl)
    if not pc or not wl then return nil end
    local pix = V2(0, 0) local ok = false
    pcall(function() ok = pc:ProjectWorldLocationToScreen(wl, pix, true) end)
    if not ok then return nil end
    return V2(pix.X, pix.Y)
end

local function ESPDrawLine(data, x1, y1, x2, y2, thickness, color)
    if not data or not Valid(data.Widget) then return false end
    local dx, dy = x2 - x1, y2 - y1
    local len = math.sqrt(dx * dx + dy * dy) if len < 1 then return false end
    local angle = math.deg(math.atan(dy, dx))
    pcall(function()
        data.Widget:SetBrushColor(color)
        data.Slot:SetPosition(V2(x1, y1 - thickness * 0.5))
        data.Slot:SetSize(V2(len, thickness))
        data.Widget:SetRenderAngle(angle)
    end)
    return true
end

local function ESPUpdateNameTag(key, ch, hs, dist, isBot)
    local cfg = _G.g_Fire4flas_MasterShotESP
    if not cfg.ShowName and not cfg.ShowDistance then return end
    local d = g_Fire4flas_ShotESP.Names[key]
    
    if not hs or dist < 3.0 then 
        if d and Valid(d.Widget) then pcall(function() d.Widget:SetWidgetVisibility(UEnums.ESlateVisibility.Collapsed) end) end 
        return 
    end
    
    if not d or not Valid(d.Widget) then
        local c = ESPGetCanvas()
        local cont = CGame:NewObjectFromPath("/Script/UMG.CanvasPanel", c)
        local nt = CGame:NewObjectFromPath("/Script/UMG.TextBlock", cont)
        pcall(function() nt:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible) end)
        local ns = cont:AddChildToCanvas(nt)
        local ms = c:AddChildToCanvas(cont)
        pcall(function() ns:SetAutoSize(true); ms:SetAutoSize(false); ms:SetZOrder(35) end)
        d = {Widget=cont, Text=nt, Slot=ms, TextSlot=ns}
        g_Fire4flas_ShotESP.Names[key] = d
    end
    
    local di = math.floor(dist + 0.5)
    local combined = ""
    if cfg.ShowName then combined = isBot and "BOT" or "Enemy" end
    if cfg.ShowDistance then combined = combined .. (combined ~= "" and " " or "") .. "[" .. di .. "m]" end
    
    pcall(function()
        if d.LastName ~= combined then d.Text:SetText(combined); d.LastName = combined end
        d.Slot:SetPosition(V2(hs.X - 50, hs.Y - 25))
        d.Slot:SetSize(V2(100, 20))
        d.TextSlot:SetPosition(V2(50, 10))
        d.Widget:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
    end)
end

local function ESPScanEnemies()
    local G = CR("GameLua.GameCore.Data.GameplayData")
    if not G then return nil end
    local pc = G.GetPlayerController()
    local me = G.GetPlayerCharacter()
    if not Valid(pc) or not Valid(me) then return nil end
    
    local myLoc = me:K2_GetActorLocation()
    if not myLoc then return nil end
    local myTeam = 0
    pcall(function() myTeam = me:GetTeamID() end)

    local list = {}
    local pawns = nil
    pcall(function() if Game and Game.GetAllPlayerPawns then pawns = Game:GetAllPlayerPawns() end end)
    
    if pawns then
        for _, ch in pairs(pawns) do
            if Valid(ch) and ch ~= me then
                local hp = 100
                pcall(function() hp = ch.Health or ch:GetHealth() end)
                if hp > 0 then
                    local isEnemy = true
                    pcall(function()
                        if ch.GetTeamID then
                            local et = ch:GetTeamID()
                            if et == myTeam then isEnemy = false end
                        end
                    end)
                    if isEnemy then
                        local loc = ch:K2_GetActorLocation()
                        if loc then
                            local dx, dy, dz = loc.X-myLoc.X, loc.Y-myLoc.Y, loc.Z-myLoc.Z
                            local dm = math.sqrt(dx*dx+dy*dy+dz*dz) / 100.0
                            if dm <= (_G.g_Fire4flas_MasterShotESP.MaxRangeMeters or 400.0) then
                                list[#list+1] = {Character=ch, Key=tostring(ch), Distance=dm, IsBot=false}
                            end
                        end
                    end
                end
            end
        end
    end
    table.sort(list, function(a,b) return (a.Distance or 99999) < (b.Distance or 99999) end)
    g_Fire4flas_ShotESP.Enemies = list
    return pc
end

local function ESPUpdate()
    local world = nil
    pcall(function() if slua and slua.getWorld then world = slua.getWorld() end end)
    if world ~= g_Fire4flas_ShotESP.LastWorld then
        g_Fire4flas_ShotESP.Lines = {}; g_Fire4flas_ShotESP.Names = {}
        g_Fire4flas_ShotESP.LastWorld = world
    end
    
    local pc = ESPScanEnemies()
    if not pc or not ESPGetCanvas() then return end
    if not _G.g_Fire4flas_MasterShotESP.Enabled then return end

    local cw, ch = ESPGetCanvasSize()
    local startX, startY = cw * 0.5, 0.0

    for i, item in ipairs(g_Fire4flas_ShotESP.Enemies) do
        if i > 24 then break end
        local c, k = item.Character, item.Key
        if Valid(c) then
            local loc = c:K2_GetActorLocation()
            if loc then
                loc.Z = loc.Z + 85 
                local hs = ESPProject(pc, loc)
                if hs then
                    local line = g_Fire4flas_ShotESP.Lines[k]
                    if not line or not Valid(line.Widget) then
                        local b = CGame:NewObjectFromPath("/Script/UMG.Border", ESPGetCanvas())
                        if Valid(b) then
                            b:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
                            local s = ESPGetCanvas():AddChildToCanvas(b)
                            s:SetAutoSize(false); s:SetZOrder(30)
                            line = {Widget=b, Slot=s}
                            g_Fire4flas_ShotESP.Lines[k] = line
                        end
                    end
                    if line then ESPDrawLine(line, startX, startY, hs.X, hs.Y, 1.8, LINE_COL_VISIBLE) end
                    ESPUpdateNameTag(k, c, hs, item.Distance, item.IsBot)
                end
            end
        end
    end
end

local function ESPTick()
    pcall(ESPUpdate)
    local t = GetTicker()
    if t and t.AddTimerOnce then t.AddTimerOnce(0.033, ESPTick) end
end
ESPTick()

-- ========== 4. MAIN LOOP & IPAD VIEW ==========
local function MainLoop()
    if not _G._mainLoopLogged then 
        _G._mainLoopLogged = true 
        Log("MainLoop Started - Mod fully active!") 
    end

    if not _G._lastIniCheck or (os.clock() - _G._lastIniCheck > 1.0) then
        _G._lastIniCheck = os.clock()
        _G.AK_LoadINI()
    end

    pcall(function()
        local G = CR("GameLua.GameCore.Data.GameplayData")
        if not G then return end
        local pc = G.GetPlayerController()
        if not Valid(pc) then return end
        local lp = pc:GetPlayerCharacterSafety()
        if not Valid(lp) then return end
        
        if lp.bIsWeaponAiming or lp.bIsGunADS then return end
        
        local uTPPCam = lp.ThirdPersonCameraComponent
        if _G.AK_GetVal("IPAD_VIEW") == 1 then
            local targetTPP = _G.AK_GetVal("IPAD_FOV") or 120
            if Valid(uTPPCam) and uTPPCam.FieldOfView ~= targetTPP then
                pcall(function() uTPPCam.FieldOfView = targetTPP end)
            end
        else
            if Valid(uTPPCam) and uTPPCam.FieldOfView ~= 90 then
                pcall(function() uTPPCam.FieldOfView = 90 end)
            end
        end
    end)

    local t = GetTicker()
    if t and t.AddTimerOnce then t.AddTimerOnce(0.1, MainLoop) end
end
MainLoop()

-- =========================================================================
-- 5. TARGETED HOOKS (AKMOD 10-MIN BAN FIX)
-- =========================================================================
local function ApplyTargetedHooks()
    local function SafeHook(moduleName, hookFunc)
        pcall(function()
            local mod = package.loaded[moduleName]
            if not mod then local ok, reqMod = pcall(require, moduleName) if ok then mod = reqMod end end
            if mod then hookFunc(mod) end
        end)
    end

    -- Hades / Zeus Network Fix
    pcall(function()
        local Lobby = package.loaded["client.network.Protocol.LobbyHandler"] or _G.LobbyHandler
        if Lobby then
            Lobby.on_posidon_update_ntf = function() end
            Lobby.on_on_hades_update_ntf = function() pcall(function() Lobby.send_on_hades_update_rsp("SAFE_DATA") end) end
            Lobby.on_on_zeus_update_ntf = function(_, reason) pcall(function() Lobby.send_on_zeus_update_rsp("SAFE_DATA", reason) end) end
        end

        local NM = package.loaded["client.network.NetworkManager"] or _G.NetworkManager
        if NM then
            NM.CheckConnection = function() return true end
            NM.ValidateConnection = function() return true end
            NM.ReportDisconnect = function() return end
            NM.OnConnectionLost = function() return end
        end
    end)

    -- Puffer & File Checks
    SafeHook("client.slua.logic.download.puffer.logic_puffer_common", function(mod)
        mod._GetKickOutList = function() return {} end
        mod.HandleKickOutList = function() return end
    end)
    SafeHook("client.slua.logic.download.puffer.puffer_manager", function(mod)
        mod.CheckDownloadEnvironment = function() return true end
        mod.CheckAndDownload = function() return end
    end)
    SafeHook("client.slua.logic.download.delete.logic_download_delete", function(mod)
        mod.AsyCheckResource = function() return end
    end)

    pcall(function()
        if _G.Client then
            _G.Client.IsFileExistsWithPakCheck = function() return true end
            _G.Client.CheckFilesInPak = function() return true end
            _G.Client.CheckLocalPakContentHash = function() return true end
            _G.Client.OnPakFileCRCCheck = function() return true end
        end
    end)

    -- Security Modules
    SafeHook("GameLua.Mod.BaseMod.Client.Security.ClientGlueHiaSystem", function(mod)
        mod.CheckGlueHia = function() return true end
        mod.ReportGlueHia = function() return end
    end)
    SafeHook("GameLua.Mod.BaseMod.Client.Security.Gokuba", function(mod)
        mod.ForwardFeature = function() return end
        mod.InitGokubaLogic = function() return end
    end)
    SafeHook("client.slua.logic.security.logic_security", function(mod)
        for k in pairs(mod) do
            if type(mod[k]) == "function" then
                if k:find("Can") or k:find("Check") then mod[k] = function() return false end
                else mod[k] = function() return end end
            end
        end
    end)

    -- Emulator Check
    SafeHook("client.logic.login.logic_emulator", function(mod)
        mod.IsEmulator = function() return false end
        mod.BeEmulator = function() return false end
    end)

    -- Reports & Ping
    SafeHook("client.slua.logic.match.logic_lobby_ping_report", function(mod)
        mod.SendConnectReport = function() return end
        mod.SendHeartbeatReport = function() return end
    end)
    SafeHook("client.slua.logic.report.ClientToolsReport", function(mod)
        mod.SendReport = function() return end
    end)

    -- TSS
    pcall(function()
        if _G.Tss then
            _G.Tss.GetUserTag4Lua = function() return "" end
            _G.Tss.GetDeviceFeature = function() return "VALID_DEVICE" end
            _G.Tss.EigenArrayObfuscationVerify = function() return "VALID" end
            _G.Tss.SendEigeninfoData = function() return 0 end
        end
        if _G.GameplayCallbacks then
            local GC = _G.GameplayCallbacks
            GC.ReportPlayerIP = function() return end
            GC.SendClientStats = function() return end
            GC.ReportNetContinuousSaturate = function() return end
            GC.SendDSErrorLogToLobby = function() return end
        end
    end)

    -- NetUtil Blacklist
    pcall(function()
        if _G.NetUtil and not _G.NetUtil._TargetedHooked then
            local orig_SendPacket = _G.NetUtil.SendPacket
            local Blacklist = {
                ["report_unrealnet_exception"] = true, ["report_client_net_continuous_saturate"] = true,
                ["shutdown_after_error"] = true, ["report_client_security"] = true,
                ["report_hia_system"] = true, ["report_tss_anti_data"] = true
            }
            _G.NetUtil.SendPacket = function(msgName, ...)
                if Blacklist[msgName] then return nil end
                return orig_SendPacket(msgName, ...)
            end
            _G.NetUtil._TargetedHooked = true
        end
    end)
end

-- =========================================================================
-- 6. LIVE BAN TRACKER (Detects exactly what causes the ban)
-- =========================================================================
local function SetupLiveBanTracker()
    local function LogBanTrace(reason, extraInfo)
        if _G._LiveBanCaught then return end
        _G._LiveBanCaught = true
        local trace = debug.traceback("", 2)
        Log("==================================================")
        Log("[BAN_TRACKER] !!! BAN/KICK TRIGGERED !!!")
        Log("[BAN_TRACKER] Cause: " .. tostring(reason))
        if extraInfo then Log("[BAN_TRACKER] Raw: " .. tostring(extraInfo)) end
        Log("[BAN_TRACKER] Trace:\n" .. tostring(trace))
        Log("==================================================")
    end

    pcall(function()
        local NU = package.loaded["client.network.NetUtil"] or _G.NetUtil
        if NU and not NU._BanTrackerHooked then
            local orig_SendPacket = NU.SendPacket
            NU.SendPacket = function(msgName, ...)
                if type(msgName) == "string" then
                    local l = msgName:lower()
                    if l:find("report") or l:find("kick") or l:find("saturate") or l:find("shutdown") or l:find("error") then
                        LogBanTrace("NetUtil.SendPacket", msgName)
                    end
                end
                return orig_SendPacket(msgName, ...)
            end
            NU._BanTrackerHooked = true
        end
    end)

    pcall(function()
        local puffer = package.loaded["client.slua.logic.download.puffer.logic_puffer_common"]
        if puffer and not puffer._BanTrackerHooked then
            puffer.HandleKickOutList = function(hashList)
                LogBanTrace("Puffer.KickOut", "HashList received")
            end
            puffer._BanTrackerHooked = true
        end
    end)

    pcall(function()
        local MsgBox = package.loaded["client.slua.logic.common.logic_common_msg_box"]
        if MsgBox and MsgBox.Show and not MsgBox._BanTrackerHooked then
            local orig_Show = MsgBox.Show
            MsgBox.Show = function(self, t, title, content, ...)
                if type(content) == "string" then
                    local l = content:lower()
                    if l:find("client-side error") or l:find("network") or l:find("banned") then
                        LogBanTrace("UI Popup", title .. ": " .. content)
                    end
                end
                return orig_Show(self, t, title, content, ...)
            end
            MsgBox._BanTrackerHooked = true
        end
    end)
end

-- =========================================================================
-- 7. DEEP SCANNER (Logs Security Modules)
-- =========================================================================
if not _G._DeepScanDone then
    _G._DeepScanDone = true
    local ticker = GetTicker()
    local scanned = {}

    local function RunScanner()
        pcall(function()
            local keywords = {
                "security", "anti", "hades", "zeus", "tss", "report", 
                "puffer", "detect", "emulator", "check", "verify", "monitor"
            }
            local newCount = 0

            for modName, mod in pairs(package.loaded) do
                if type(modName) == "string" and not scanned[modName] then
                    for _, kw in ipairs(keywords) do
                        if modName:lower():find(kw, 1, true) then
                            scanned[modName] = true
                            newCount = newCount + 1
                            Log("[SCAN] Found: " .. modName)
                            break
                        end
                    end
                end
            end

            if newCount > 0 then Log("[SCAN] Found " .. newCount .. " new modules.") end
        end)
    end

    if ticker and ticker.AddTimerOnce then
        ticker.AddTimerOnce(5.0, RunScanner)
        ticker.AddTimerOnce(20.0, RunScanner)
    end
    if ticker and ticker.AddTimerLoop then
        ticker.AddTimerLoop(0, RunScanner, -1, 30.0)
    end
end

-- =========================================================================
-- 8. INITIALIZATION & LOOPS
-- =========================================================================
pcall(ApplyTargetedHooks)
pcall(SetupLiveBanTracker)
Log("AKMOD Hooks & Ban Tracker Activated Successfully")

-- Keep Hooks alive every 3 seconds
pcall(function()
    local ticker = GetTicker()
    if ticker and ticker.AddTimerLoop then
        ticker.AddTimerLoop(0, function()
            pcall(ApplyTargetedHooks)
            pcall(SetupLiveBanTracker)
        end, -1, 3.0)
    end
end)

-- ========== 9. DECLARE FEATURE HOOKS ==========
pcall(function()
    local combine_class = require("combine_class")
    local CBRPlayerCharacterBase = CBRPlayerCharacterBase or {}
    
    if combine_class and combine_class.DeclareFeature then
        combine_class.DeclareFeature(CBRPlayerCharacterBase, {
            { SkyTransition = "GameLua.Mod.BaseMod.Gameplay.Feature.SkyControl.PlayerCharacterSkyTransitionFeature" },
            { CarryDeadBoxFeature = "GameLua.Mod.Library.GamePlay.Feature.CarryDeadBoxFeature" },
            { SpecialSuitFeature = "GameLua.Mod.Library.GamePlay.Feature.SpecialSuitFeature" },
            { TeleportPawnFeature = "GameLua.Mod.Library.GamePlay.Feature.TeleportPawnFeature" },
            { LifterControl = "GameLua.Mod.BaseMod.Gameplay.Feature.Player.CharacterLifterControlFeature" },
            { FinalKillEffect = "GameLua.Mod.BaseMod.Gameplay.Feature.Player.PlayerCharacterFinalKillEffectFeature" },
            { CampFeature = "GameLua.Mod.BaseMod.GamePlay.Feature.Camp.PlayerCharacterCampFeature" },
            { BuildSkateFeature = "GameLua.Mod.BaseMod.GamePlay.Feature.PlayerCharacterBuildVehicleFeature" },
            { CommonBornlandTransformFeature = "GameLua.Mod.BaseMod.GamePlay.Feature.HeroFeature.CommonBornlandTransformFeature" },
            { ParachuteFormation = "GameLua.Mod.BaseMod.Gameplay.Feature.ParachuteFormationFeature" },
            { SpiderSenseFootprintFeature = "GameLua.Mod.Library.GamePlay.Feature.SpiderSenseFootprintFeature" },
            { GeneralShowSpotFeature = "GameLua.Mod.BRMod.Gameplay.Feature.PlayerCharacterGeneralShowSpotFeature" }
        }, "BRPlayerCharacterBase")
        Log("DeclareFeature Hooks Loaded Successfully!")
    end
end)