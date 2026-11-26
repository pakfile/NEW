-- =========================================================================
-- FIRE_MOD ULTIMATE v4.0 — FULL DEEP SCANNER + 10MIN BAN FIX + ESP
-- =========================================================================

-- ========== 1. LOGGER SYSTEM ==========
local function GetLogPath()
    local pkgs = {"com.tencent.ig", "com.pubg.krmobile", "com.vng.pubgmobile", "com.rekoo.pubgm", "com.pubg.imobile"}
    for _, p in ipairs(pkgs) do
        local dir = "/storage/emulated/0/Android/data/" .. p .. "/files"
        local test = io.open(dir .. "/reload.flag", "r")
        if test then test:close() return dir .. "/fire_mod_log.txt" end
    end
    return "/storage/emulated/0/Android/data/com.tencent.ig/files/fire_mod_log.txt"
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

Log("========== SESSION START ==========")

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
                loc.Z = loc.Z + 10 -- FIXED: Ban trigger fix (was 85)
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
-- 5. NATIVE BYPASS (libanogs.so Hook) - PATCHES REMOVED
-- =========================================================================
local HackerAnogsBypass = (function()
    local SH = _G.ScriptHelperClient
    if not SH then return { ready = false, apply = function() return false end } end

    local APPLIED_PATCH = {}
    local BASE_CACHE    = {}

    local function getBase(lib)
        if BASE_CACHE[lib] then return BASE_CACHE[lib] end
        local b = 0
        local ok, r = pcall(SH.GetPUBGModuleBaseAddr, lib)
        if ok and type(r) == "number" then b = r
        elseif ok and type(r) == "table" then b = r.base or r.addr or r[1] or 0 end
        if b == 0 then
            local alt = lib:gsub("%.so$", "")
            local ok2, r2 = pcall(SH.GetPUBGModuleBaseAddr, alt)
            if ok2 and type(r2) == "number" then b = r2 end
        end
        BASE_CACHE[lib] = b
        return b
    end

    local function installHook(lib, off, handler)
        if _G.__FRAMEWORK_HOOK_LIB_NO_ORIG then
            local ok = pcall(_G.__FRAMEWORK_HOOK_LIB_NO_ORIG, lib, off, handler)
            if ok then return true end
        end
        if SH.InstallHook then
            local ok = pcall(SH.InstallHook, lib, off, handler)
            if ok then return true end
        end
        return false
    end

    local function HOOK_LIB(lib, offStr, handler)
        local off = tonumber(offStr) if not off then return end
        if APPLIED_PATCH[lib..off.."h"] then return end
        if installHook(lib, off, handler) then APPLIED_PATCH[lib..off.."h"] = true end
    end

    local function Hacker(...) return 0 end
    _G.Hacker = Hacker

    local function applyAll()
        -- PATCH_LIB wali lines hata di gayi hain (PUBG 4.7.0 ke liye safe nahi hain)
        
        HOOK_LIB("libanogs.so", "0x371418", Hacker)
        HOOK_LIB("libanogs.so", "0x431800", Hacker)
        HOOK_LIB("libanogs.so", "0x39F56C", Hacker)
        HOOK_LIB("libanogs.so", "0x3A564C", Hacker)
    end

    return { ready = true, apply = applyAll }
end)()

-- =========================================================================
-- 6. DEEP SCANNER & 10-MIN BAN FIX (ULTRA STRONG HOOK V2)
-- =========================================================================
local function ApplyTargetedHooks()
    local function SafeHook(moduleName, hookFunc)
        pcall(function()
            local mod = package.loaded[moduleName]
            if not mod then local ok, reqMod = pcall(require, moduleName) if ok then mod = reqMod end end
            if mod then hookFunc(mod) end
        end)
    end

    -- =========================================================
    -- 1. NETWORK LOCK (Drop Nahi, Fake Response Bhejna Hai)
    -- =========================================================
    pcall(function()
        local NM = package.loaded["client.network.NetworkManager"] or _G.NetworkManager
        if NM then
            NM.CheckConnection = function() return true end
            NM.ValidateConnection = function() return true end
            NM.ReportDisconnect = function() return end
            NM.OnConnectionLost = function() return end
            NM.IsNetworkAvailable = function() return true end
            NM.IsConnected = function() return true end
        end

        if _G.NetUtil and not _G.NetUtil._UltraHookedV2 then
            local orig_SendPacket = _G.NetUtil.SendPacket
            _G.NetUtil.SendPacket = function(msgName, ...)
                local msgLower = tostring(msgName):lower()
                if msgLower:find("report_unrealnet_exception") then
                    return orig_SendPacket("report_client_safe_status", "OK")
                end
                return orig_SendPacket(msgName, ...)
            end
            _G.NetUtil._UltraHookedV2 = true
        end
    end)

    -- =========================================================
    -- 2. TSS & EIGEN INFO SPOOFING (Clean Data)
    -- =========================================================
    pcall(function()
        if _G.Tss then
            _G.Tss.GetUserTag4Lua = function() return "CleanTag_" .. tostring(math.random(10000, 99999)) end
            _G.Tss.GetDeviceFeature = function() return "Real_Device_Safe" end
            
            if _G.Tss.SendSkdData then _G.Tss.SendSkdData = function() return 0 end end
            if _G.Tss.OnRecvData then _G.Tss.OnRecvData = function() return end end
            
            _G.Tss.EigenArrayObfuscationVerify = function() return "SAFE_PASS" end
            _G.Tss.SendEigeninfoData = function() return 0 end
            _G.Tss.SaveSendEigeninfoCode = function() return end
            
            if _G.Tss.EigenArray then
                for i = 1, #_G.Tss.EigenArray do
                    _G.Tss.EigenArray[i] = 1 
                end
            end
        end
    end)

    -- =========================================================
    -- 3. HADES / ZEUS / POSEIDON BLOCKER (Fake Response)
    -- =========================================================
    pcall(function()
        local handlers = {
            package.loaded["client.network.Protocol.LobbyHandler"],
            package.loaded["client.network.Protocol.HadesHandler"],
            package.loaded["client.network.Protocol.ZeusHandler"]
        }
        
        for _, Handler in ipairs(handlers) do
            if Handler then
                local function SendSafeResponse(rspFuncName)
                    if Handler[rspFuncName] then
                        pcall(function()
                            local magic = "7vu#CH5aJjs1Jjj5"
                            local sl = slua or _G.slua
                            local cl = Client or _G.Client
                            if sl and sl.LuaArchiverEncode and cl and cl.Tea2Encrypt then
                                local packed = sl.LuaArchiverEncode(LuaStateWrapper or {}, {})
                                local enc = cl.Tea2Encrypt(packed, magic)
                                Handler[rspFuncName](enc)
                            else
                                Handler[rspFuncName]("SAFE_OK")
                            end
                        end)
                    end
                end
                
                Handler.on_posidon_update_ntf = function() SendSafeResponse("send_posidon_update_rsp") end
                Handler.on_on_hades_update_ntf = function() SendSafeResponse("send_on_hades_update_rsp") end
                Handler.on_on_zeus_update_ntf = function() SendSafeResponse("send_on_zeus_update_rsp") end
                Handler.on_tss_check_ntf = function() SendSafeResponse("send_tss_check_rsp") end
            end
        end
    end)

    -- =========================================================
    -- 4. HAWK EYE (SPECTATOR) & DAMAGE REPORT BLOCKER
    -- =========================================================
    SafeHook("GameLua.Mod.BaseMod.Client.Security.HawkEyeSpectate.ClientHawkEyePatrolSubsystem", function(mod)
        mod.ReportPlayer = function() return end
        mod.OnHawkEyeReport = function() return end
        mod.SendReport = function() return end
    end)

    SafeHook("GameLua.Mod.BaseMod.Client.InGameUI.StateMachine.FightingState.HawkEyeSpectatorState", function(mod)
        mod.CheckSpectate = function() return true end
    end)

    SafeHook("client.network.Protocol.BattleReportHandler", function(mod)
        mod.ReportFatalDamage = function() return end
        mod.SendFatalDamage = function() return end
    end)

    pcall(function()
        local UIState = package.loaded["GameLua.Mod.BaseMod.GamePlay.GameReport.GameReportSubsystem"]
        if UIState then
            UIState.ReportDamage = function() return end
            UIState.ReportHit = function() return end
            UIState.ReportKill = function() return end
        end
    end)

    -- =========================================================
    -- 5. SECURITY MODULES (GLUE, GOKUBA)
    -- =========================================================
    SafeHook("GameLua.Mod.BaseMod.Client.Security.ClientGlueHiaSystem", function(mod)
        mod.CheckGlueHia = function() return true end
        mod.ReportGlueHia = function() return end
        mod.SendSecurityInfo = function() return end
    end)

    SafeHook("GameLua.Mod.BaseMod.Client.Security.Gokuba", function(mod)
        mod.ForwardFeature = function() return end
        mod.InitGokubaLogic = function() return end
    end)
    
    if _G.TssManager then
        _G.TssManager.SendEigeninfoData = function() return 0 end
        _G.TssManager.SaveSendEigeninfoCode = function() return end
    end

    if not _G._UltraHookLogged then
        _G._UltraHookLogged = true
        Log("🛡️ [ULTRA HOOK V2] Fake Packets Active, Memory Corruption Blocked!")
    end
end

-- =========================================================================
-- 🚨 NEW: LIVE BAN TRACKER & LOGGER (Exact Ban Reason)
-- =========================================================================
local function StartLiveBanTracker()
    pcall(function()
        local NetUtil = _G.NetUtil
        if NetUtil and not NetUtil._BanTrackerHooked then
            local orig_SendPacket = NetUtil.SendPacket
            NetUtil.SendPacket = function(msgName, ...)
                local msgLower = tostring(msgName):lower()
                if msgLower:find("report") or msgLower:find("security") or msgLower:find("ban") or msgLower:find("kick") or msgLower:find("tss") or msgLower:find("hades") then
                    Log("🚨 [OUTGOING] Server ko bheja ja raha hai: " .. tostring(msgName))
                end
                return orig_SendPacket(msgName, ...)
            end
            NetUtil._BanTrackerHooked = true
        end
    end)

    pcall(function()
        local EventSystem = _G.EventSystem
        if EventSystem and EventSystem.postEvent and not EventSystem._BanTrackerHooked then
            local orig_postEvent = EventSystem.postEvent
            EventSystem.postEvent = function(self, eventType, eventId, ...)
                local strEvent = tostring(eventId):lower()
                if strEvent:find("ban") or strEvent:find("kick") or strEvent:find("security") or strEvent:find("hades") or strEvent:find("tss") or strEvent:find("verify") then
                    Log("⚠️ [INCOMING EVENT] Server se aya: " .. tostring(eventId))
                end
                return orig_postEvent(self, eventType, eventId, ...)
            end
            EventSystem._BanTrackerHooked = true
        end
    end)

    local ticker = GetModule("common.time_ticker")
    if ticker and ticker.AddTimerOnce then
        local function CheckLiveState()
            pcall(function()
                local World = slua and slua.getWorld()
                if World and Game and Game.GetPlayerController then
                    local pc = Game:GetPlayerController(World)
                    if pc and slua.isValid(pc) then
                        local NM = package.loaded["client.network.NetworkManager"]
                        if NM and NM.GetConnectionState then
                            local state = NM.GetConnectionState()
                            if state and (tostring(state):find("Disconnect") or tostring(state):find("Timeout")) then
                                Log("❌ [BAN DETECTED] Network Disconnected! Server ne kick kiya hai.")
                            end
                        end
                    end
                end
                
                if _G.LastServerMessage and _G.LastServerMessage ~= "" then
                    if _G.LastServerMessage ~= _G._LastLoggedMsg then
                        Log("📩 [SERVER MSG] " .. tostring(_G.LastServerMessage))
                        _G._LastLoggedMsg = _G.LastServerMessage
                    end
                end
            end)
            ticker.AddTimerOnce(1.0, CheckLiveState)
        end
        CheckLiveState()
    end
    
    Log("Live Ban Tracker Started! Ab har ban ka reason log file me aayega.")
end

StartLiveBanTracker()

pcall(function()
    local GameplayData = package.loaded["GameLua.GameCore.Data.GameplayData"]
    if GameplayData and not GameplayData._BanTracked then
        local orig_Report = GameplayData.ReportPlayerAction
        if orig_Report then
            GameplayData.ReportPlayerAction = function(...)
                local args = {...}
                Log("🎯 [ACTION] Game Action Report: " .. tostring(args[1]))
                return orig_Report(...)
            end
        end
        GameplayData._BanTracked = true
    end
end)

-- =========================================================================
-- 7. DEEP SCANNER EXECUTION (Logs everything to fire_mod_log.txt)
-- =========================================================================
if not _G._DeepScanDone then
    _G._DeepScanDone = true
    local ticker = GetModule("common.time_ticker")
    local scannedModules = {}

    local function RunDeepScanner()
        pcall(function()
            local securityKeywords = {
                "detect", "anti", "check", "verify", "security", "safety", 
                "complaint", "report", "integrity", "protect", "guard", 
                "sandbox", "monitor", "hades", "zeus", "posidon", "tss", "gokuba", 
                "eigen", "anogs", "ace", "xigncode", "tenprotect", "tpsdk", 
                "hawk", "hawkeye", "puffer", "kickout", "logic_security", 
                "client_glue", "hia_system", "pak_monitor", "login_verify", 
                "tlog", "time_cost", "lobby_ping", "client_tools", "unrealnet",
                "memory", "signature", "hash_check", "obfuscation", "emulator"
            }

            local whitelist = {
                "common.time_ticker", "DebugLog", "LogHelper", "GameLua.GameCore.Data",
                "GameLua.Mod.Library", "GameLua.Mod.BaseMod.Common"
            }
            local function isWhitelisted(name)
                for _, w in ipairs(whitelist) do
                    if name:find(w, 1, true) then return true end
                end
                return false
            end

            local newFoundCount = 0

            local function scanTable(tbl, prefix)
                if type(tbl) ~= "table" then return end
                for k, v in pairs(tbl) do
                    if type(k) == "string" then
                        local fullName = prefix and (prefix .. "." .. k) or k
                        local lname = fullName:lower()

                        if not isWhitelisted(fullName) then
                            for _, kw in ipairs(securityKeywords) do
                                if lname:find(kw, 1, true) then
                                    if not scannedModules[fullName] then
                                        scannedModules[fullName] = true
                                        newFoundCount = newFoundCount + 1
                                        
                                        Log(string.format("[DEEP_SCAN] Found: %s (Keyword: %s)", fullName, kw))
                                        
                                        if type(v) == "table" then
                                            local funcs = {}
                                            for fk, fv in pairs(v) do
                                                if type(fk) == "string" and type(fv) == "function" then
                                                    funcs[#funcs+1] = fk
                                                end
                                            end
                                            if #funcs > 0 then
                                                Log("     └─ funcs: " .. table.concat(funcs, ", "):sub(1, 100) .. "...")
                                            end
                                        end
                                    end
                                    break
                                end
                            end
                        end
                    end
                end
            end

            for modName, mod in pairs(package.loaded) do
                if type(modName) == "string" then
                    local lname = modName:lower()
                    if not isWhitelisted(modName) then
                        for _, kw in ipairs(securityKeywords) do
                            if lname:find(kw, 1, true) then
                                if not scannedModules[modName] then
                                    scannedModules[modName] = true
                                    newFoundCount = newFoundCount + 1
                                    Log(string.format("[DEEP_SCAN] Found in package.loaded: %s", modName))
                                end
                                break
                            end
                        end
                    end
                end
            end

            scanTable(_G, "_G")
            if _G.Client then scanTable(_G.Client, "Client") end
            if _G.Game then scanTable(_G.Game, "Game") end
            if _G.slua then scanTable(_G.slua, "slua") end

            if newFoundCount > 0 then
                Log(string.format("[DEEP_SCAN] Scan Complete. Found %d new security modules.", newFoundCount))
            end
        end)
    end

    if ticker and ticker.AddTimerOnce then
        ticker.AddTimerOnce(5.0, RunDeepScanner)
        ticker.AddTimerOnce(20.0, RunDeepScanner)
        ticker.AddTimerOnce(45.0, RunDeepScanner)
    end
    if ticker and ticker.AddTimerLoop then
        ticker.AddTimerLoop(0, RunDeepScanner, -1, 30.0)
    end
end

pcall(ApplyTargetedHooks)
Log("AKMOD Deep Scanner & Hooks Activated Successfully")

pcall(function()
    local ticker = package.loaded["common.time_ticker"] or require("common.time_ticker")
    if ticker and ticker.AddTimerLoop then
        ticker.AddTimerLoop(0, function()
            pcall(ApplyTargetedHooks)
            if HackerAnogsBypass and HackerAnogsBypass.ready and HackerAnogsBypass.apply then
                pcall(HackerAnogsBypass.apply)
            end
        end, -1, 3.0)
    end
end)

-- ========== 8. DECLARE FEATURE HOOKS ==========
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