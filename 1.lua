-- ============================================================================
-- 🛡️ SAYED MEGA SHIELD V33 — FULLY FIXED & PRODUCTION-READY
-- ============================================================================
pcall(function()
    print("[SAYED-MEGA] ══════════════════════════════════════════════════")
    print("[SAYED-MEGA] 🛡️ Loading 30-Layer Mega Shield (FIXED)...")
    print("[SAYED-MEGA] ══════════════════════════════════════════════════")

    -- ⚙️ CORE HELPERS
    local nop = function() return end
    local yes = function() return true end
    local no = function() return false end
    local zero = function() return 0 end
    local blank = function() return "" end
    local emptyTbl = function() return {} end
    local retHash = function() return "00000000000000000000000000000000" end

    local RND = "0123456789abcdef"
    local function randHex(n)
        local t = {}
        for i = 1, n do
            local idx = math.random(1, 16)  -- ✅ FIX: single random for both
            t[i] = RND:sub(idx, idx)
        end
        return table.concat(t)
    end

    local function safe_require(path)
        local ok, mod = pcall(require, path)
        if ok then return mod end
        return nil
    end

    -- ✅ Error logging wali layer runner
    local function RunLayer(name, fn)
        local ok, err = pcall(fn)
        if not ok then
            print("[SAYED-MEGA] ⚠️ " .. name .. " FAILED: " .. tostring(err))
        end
        return ok
    end

    -- ✅ Safe pairs iteration (no rawset during pairs)
    local function nopAllFunctions(tbl)
        if type(tbl) ~= "table" then return end
        local keys = {}
        for k, v in pairs(tbl) do
            if type(v) == "function" then keys[#keys+1] = k end
        end
        for _, k in ipairs(keys) do
            pcall(function() rawset(tbl, k, nop) end)
        end
    end

    local function falseAllBooleans(tbl)
        if type(tbl) ~= "table" then return end
        local keys = {}
        for k, v in pairs(tbl) do
            if type(v) == "boolean" then keys[#keys+1] = k end
        end
        for _, k in ipairs(keys) do
            pcall(function() rawset(tbl, k, false) end)
        end
    end

    -- ✅ Single-wrap registry (NetUtil.SendPacket 3 baar wrap nahi hoga)
    local _netWrapped = false
    local function ensureNetBlock(blockedTable)
        if not NetUtil or not NetUtil.SendPacket then return false end
        if _netWrapped then
            -- Already wrapped — sirf naye entries add karo
            for k, v in pairs(blockedTable) do
                if _G.__SAYED_BLOCKED_PACKETS then _G.__SAYED_BLOCKED_PACKETS[k] = v end
            end
            return true
        end
        _G.__SAYED_BLOCKED_PACKETS = _G.__SAYED_BLOCKED_PACKETS or {}
        for k, v in pairs(blockedTable) do _G.__SAYED_BLOCKED_PACKETS[k] = v end
        local orig = NetUtil.SendPacket
        NetUtil.SendPacket = function(name, ...)
            if _G.__SAYED_BLOCKED_PACKETS and _G.__SAYED_BLOCKED_PACKETS[name] then
                return nil
            end
            return orig(name, ...)
        end
        _netWrapped = true
        return true
    end

    -- 🔒 LAYER 1: ANTI-BAN
    local function Layer1_AntiBan()
        local banSystems = {"RealTimeBan","ClientBanLogic","BanSystem","LobbyBanSystem","LobbyBanLogic","RealtimeBanSystem","AntiBanSystem","BanManager","HardwareBanSystem","DeviceBanSystem","IPBanSystem","AccountBanSystem","PermanentBanSystem","TempBanSystem","VoiceBanSystem","ChatBanSystem","MatchBanSystem","RankBanSystem","TournamentBanSystem","SecurityBanSystem","CloudBanSystem","GlobalBanSystem","RegionBanSystem","ServerBanSystem"}
        for _, name in ipairs(banSystems) do
            local sys = _G[name] or package.loaded[name]
            if type(sys) == "table" then
                nopAllFunctions(sys)
                falseAllBooleans(sys)
            end
        end
        pcall(function()
            local SubMgr = safe_require("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
            if SubMgr then
                for _, name in ipairs({"ClientBanSubsystem","RealTimeBanSubsystem","BanSubsystem","LobbyBanSubsystem","AntiBanSubsystem","BanManagerSubsystem","HardwareBanSubsystem","DeviceBanSubsystem","IPBanSubsystem","AccountBanSubsystem","PermanentBanSubsystem","TempBanSubsystem"}) do
                    local sub = SubMgr:Get(name)
                    if sub then
                        nopAllFunctions(sub)
                        falseAllBooleans(sub)
                        for _, t in ipairs({"timer","heartbeatTimer","reportTimer","checkTimer","banTimer"}) do
                            if sub[t] then pcall(function() sub:RemoveGameTimer(sub[t]) end); rawset(sub, t, nil) end
                        end
                    end
                end
            end
        end)
        for _, flag in ipairs({"bEnableBan","bEnableBanCheck","bEnableBanReport","bEnableLobbyBan","bEnableLobbyCheck","bEnableRealTimeBan","bEnableVoiceBan","bEnableChatBan","bEnableMatchBan"}) do
            if _G[flag] ~= nil then _G[flag] = false end
        end
    end

    -- 🔒 LAYER 2: ANTI-REPORT
    local function Layer2_AntiReport()
        pcall(function()
            local SubMgr = safe_require("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
            if SubMgr then
                for _, name in ipairs({"ClientReportPlayerSubsystem","DSReportPlayerSubsystem","GameReportSubsystem","ReportSubsystem","PlayerReportSubsystem","VoiceReportSubsystem","ScreenshotSubsystem","ReplaySubsystem","AFKReportorSubsystem","BehaviorScoreSubsystem","TLogSubsystem","ComplaintSubsystem","PlayerComplaintSubsystem","ReportManagerSubsystem","CheatReportSubsystem"}) do
                    local sub = SubMgr:Get(name)
                    if sub then
                        nopAllFunctions(sub)
                        falseAllBooleans(sub)
                        for _, t in ipairs({"timer","reportTimer","checkTimer","heartbeatTimer"}) do
                            if sub[t] then pcall(function() sub:RemoveGameTimer(sub[t]) end); rawset(sub, t, nil) end
                        end
                    end
                end
            end
        end)
        for _, path in ipairs({"ui_complaint","LogicComplaint","client.slua.logic.report.EquipmentExceptionReport","client.slua.logic.report.ClientToolsReport","GameLua.Mod.BaseMod.GamePlay.GameReport.GameReportUtils"}) do
            local m = _G[path] or package.loaded[path]
            if type(m) == "table" then
                for k, v in pairs(m) do
                    if type(v) == "function" then
                        local kl = k:lower()
                        if kl:find("report", 1, true) or kl:find("send", 1, true) or kl:find("submit", 1, true) or kl:find("upload", 1, true) or kl:find("complaint", 1, true) or kl:find("notify", 1, true) then
                            pcall(function() rawset(m, k, nop) end)
                        end
                    end
                end
            end
        end
        for _, sdk in ipairs({"FirebaseCrashlytics","Bugly","CrashSight","Adjust","AppsFlyer","GameAnalytics","FacebookAnalytics","Firebase","GoogleAnalytics","UnityAnalytics","Mixpanel","Amplitude","Flurry","Countly"}) do
            local s = _G[sdk]
            if type(s) == "table" then
                nopAllFunctions(s)
                falseAllBooleans(s)
            end
        end
        if _G.TLog then
            for _, k in ipairs({"Info","Warning","Error","Debug","Report","Send","Flush","Track","Event"}) do
                pcall(function() rawset(_G.TLog, k, nop) end)
            end
        end
    end

    -- 🔒 LAYER 3: ANTI-CHEAT (FIXED — rendering functions preserved)
    local function Layer3_AntiCheat()
        pcall(function()
            local SubMgr = safe_require("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
            if SubMgr then
                for _, name in ipairs({"HiggsBosonComponent","AntiCheatSubsystem","CheatDetectionSubsystem","ViolationMonitorSubsystem","SuspiciousActivitySubsystem","AbnormalBehaviorSubsystem","IntegrityCheckSubsystem","SignatureVerifySubsystem","MD5CheckSubsystem","PakVerifySubsystem","FileCheckSubsystem","MemoryCheckSubsystem","SpeedCheckSubsystem","WallCheckSubsystem","AvatarExceptionSubsystem","WallHackDetectionSubsystem","AimDetectionSubsystem","PlayerSecurityInfoSubsystem","SecurityMonitorSubsystem","CoronaLabSubsystem","SwiftHawkSubsystem","ModifierExceptionSubsystem","ShootVerifySubSystemClient","SimulateCharacterSubsystem"}) do
                    local sub = SubMgr:Get(name)
                    if sub then
                        -- ✅ Sirf detection/report functions nop karo, rendering nahi
                        for k, v in pairs(sub) do
                            if type(v) == "function" then
                                local kl = k:lower()
                                if kl:find("report", 1, true) or kl:find("detect", 1, true) or kl:find("scan", 1, true) or kl:find("verify", 1, true) or kl:find("check", 1, true) or kl:find("validate", 1, true) or kl:find("monitor", 1, true) or kl:find("heartbeat", 1, true) then
                                    pcall(function() rawset(sub, k, nop) end)
                                end
                            elseif type(v) == "boolean" then
                                pcall(function() rawset(sub, k, false) end)
                            end
                        end
                        for _, t in ipairs({"timer","heartbeatTimer","reportTimer","checkTimer","scanTimer"}) do
                            if sub[t] then pcall(function() sub:RemoveGameTimer(sub[t]) end); rawset(sub, t, nil) end
                        end
                    end
                end
            end
        end)
        pcall(function()
            local Higgs = safe_require("GameLua.Mod.BaseMod.Common.Security.HiggsBosonComponent")
            if Higgs then
                -- ✅ Sirf detection functions, NOT rendering:
                for _, m in ipairs({"ControlMHActive","Tick","OnTick","MHActiveLogic","TriggerAvatarCheck","StartAvatarCheck","ReportItemID","ReceiveAnyDamage","OnWeaponHitRecord","ShowSecurityAlert","ServerReportAvatar","ClientReportNetAvatar","SendHisarData","ValidateSecurityData","StaticShowSecurityAlertInDev","DisableHiggsBoson","CheckMHActive","ReportViolation","ProcessSecurityEvent","ValidatePlayer","CheckIntegrity"}) do
                    if Higgs[m] then Higgs[m] = nop end
                end
                -- ✅ FIX: GetNetAvatarItemIDs aur GetCurWeaponSkinID ko CHHOD do (rendering ke liye zaroori)
                -- Higgs.GetNetAvatarItemIDs = emptyTbl   -- ❌ REMOVED
                -- Higgs.GetCurWeaponSkinID = zero       -- ❌ REMOVED
                Higgs.IsMHActive = no
                Higgs.bMHActive = false
                Higgs.bCallPreReplication = false
                Higgs.bSkipAlertServer = true
                Higgs.bEnable = false
                if Higgs.BlackList then for k in pairs(Higgs.BlackList) do Higgs.BlackList[k] = nil end end
            end
            _G.BlackList = {}
        end)
        pcall(function()
            local T = package.loaded["TssSdk"] or _G.TssSdk
            if T then
                for _, f in ipairs({"bEnableTSS","bTSSActive","bEnableMemoryScan","bEnableMemoryReport","bEnableSystemCheck","bEnableSystemReport","bEnableKernelCheck"}) do T[f] = false end
                for _, m in ipairs({"ScanMemory","CheckMemory","VerifyMemory","CheckKernel","VerifyBoot","CheckSystem","VerifySystem","CheckEnvironment","VerifyProcess"}) do T[m] = yes end
                T.IsEmulator = no
                T.IsRooted = no
                T.IsDebugged = no
                T.IsHooked = no
                T.GetFileMD5 = function() return "BYPASS" end
                T.SendReportInfo = nop
                T.GetTssSdkReportInfo = blank
            end
        end)
    end

    -- 🔒 LAYER 4: ANTI-FILE CHECK
    local function Layer4_AntiFileCheck()
        if _G.Pak then
            _G.Pak.DisablePakSignatureCheck = 1
            _G.Pak.bEnablePakFileCheck = false
            _G.Pak.bCheckPakFiles = false
            _G.Pak.bEnablePakFileScan = false
            _G.Pak.bEnablePakIntegrityCheck = false
            _G.Pak.bEnablePakFileHashCheck = false
            _G.Pak.bSkipSignatureCheck = true
            _G.Pak.bSkipHashCheck = true
        end
        _G.MD5Hash = retHash
        _G.SHA1 = function() return "BYPASS" end
        _G.SHA256 = function() return "BYPASS" end
        _G.CRC32 = function() return 0 end
        if _G.FileHashChecker then
            _G.FileHashChecker.CheckFileMD5 = yes
            _G.FileHashChecker.VerifyAll = yes
            _G.FileHashChecker.GetHash = retHash
            _G.FileHashChecker.bEnableHashCheck = false
            _G.FileHashChecker.bEnableIntegrityCheck = false
        end
        pcall(function()
            local KSL = import("KismetSystemLibrary")
            if KSL then
                KSL.GetFileMD5 = retHash
                KSL.GetFileSHA1 = function() return "0000000000000000000000000000000000000000" end
                KSL.VerifyFileHash = yes
                KSL.CheckFileIntegrity = yes
                KSL.GetFileSize = zero
            end
            local CM = import("CreativeModeBlueprintLibrary")
            if CM then
                CM.MD5HashByteArray = retHash
                CM.MD5HashFile = retHash
                CM.GetContentDiffData = function() return true, "OK" end
                CM.VerifyFileIntegrity = yes
            end
            local ST = import("STExtraBlueprintFunctionLibrary")
            if ST then
                ST.CheckMD5 = yes
                ST.VerifyFile = yes
                ST.GetMD5 = retHash
                ST.VerifyFileIntegrity = yes
            end
        end)
        pcall(function()
            if slua and slua.getSignature then slua.getSignature = function() return 0xDEADBEEF end end
            local loader = package.loaded["slua.loader"] or rawget(_G, "slua_loader")
            if loader then loader.verifyBytecode = yes; loader.checkIntegrity = yes; loader.disableSignatureCheck = yes end
            if _G.slua_verify then _G.slua_verify = yes end
            if _G.check_slua_integrity then _G.check_slua_integrity = yes end
        end)
    end

    -- 🔒 LAYER 5: ANTI-DETECTION
    local function Layer5_AntiDetection()
        pcall(function()
            if not _G.XSAYED_SPOOF_DEVICE then _G.XSAYED_SPOOF_DEVICE = randHex(32) end
            local D = import("DeviceID")
            if D then
                D.GetDeviceID = function() return _G.XSAYED_SPOOF_DEVICE end
                D.GetAndroidID = function() return randHex(16) end
                D.GetIMEI = function() return randHex(15) end
                D.GetMACAddress = function() return randHex(12) end
                D.GetDeviceName = function() return "Samsung Galaxy S24 Ultra" end
                D.GetDeviceModel = function() return "SM-S928B" end
                D.GetDeviceBrand = function() return "samsung" end
                D.GetDeviceSerial = function() return randHex(16) end
                D.GetDeviceFingerprint = function() return "samsung/SM-S928B/qcom" end
            end
        end)
        pcall(function()
            local DNS = import("DNS")
            if DNS then DNS.Resolve = function() return "127.0.0.1" end; DNS.GetHostName = function() return "localhost" end; DNS.GetIPAddress = function() return "0.0.0.0" end end
            local Network = import("Network")
            if Network then Network.GetIPAddress = function() return "0.0.0.0" end; Network.GetMACAddress = function() return "00:00:00:00:00:00" end end
        end)
        for _, det in ipairs({"RootDetector","EmulatorDetector","DebuggerDetector","VMDetector","ModDetector","CheatEngineDetector","GameGuardianDetector","LuckyPatcherDetector","XposedDetector","MagiskDetector","FridaDetector"}) do
            local d = _G[det]
            if type(d) == "table" then
                nopAllFunctions(d)
                falseAllBooleans(d)
            end
        end
    end

    -- 🔒 LAYER 6: NETWORK BLOCKER (single wrap)
    local function Layer6_NetworkBlocker()
        ensureNetBlock({
            ["ReportAttackFlow"]=1,["ReportSecAttackFlow"]=1,["ReportFireArms"]=1,
            ["ReportVerifyInfoFlow"]=1,["ReportMrpcsFlow"]=1,["ReportPlayerBehavior"]=1,
            ["ReportTeammatHurt"]=1,["ReportAimFlow"]=1,["ReportHitFlow"]=1,["ReportCircleFlow"]=1,
            ["report_speed_hack"]=1,["report_wall_hack"]=1,["report_aim_bot"]=1,["report_esp_usage"]=1,
            ["report_modded_files"]=1,["detect_cheat"]=1,["ban_player"]=1,
            ["client_anti_cheat_report"]=1,["tss_sdk_report"]=1,["ClientSecMrpcsFlow"]=1,
            ["PlayerSecurityInfo"]=1,["ReportModifierException"]=1,["SwiftHawk"]=1,
            ["AntiCheatReport"]=1,["CheatDetection"]=1,["ViolationReport"]=1,
            ["SecurityViolation"]=1,["IntegrityCheck"]=1,["SignatureVerify"]=1,
            ["FileIntegrityCheck"]=1,["MemoryIntegrityCheck"]=1
        })
        -- SendRPC single wrap
        if _G.SendRPC and not _G.__SAYED_RPC_WRAPPED then
            local orig = _G.SendRPC
            local bad = {
                ["RPC_Server_ClientSecMrpcsFlow"]=1,["RPC_Server_SwiftHawk"]=1,
                ["RPC_Client_AntiCheat"]=1,["RPC_Server_AntiCheat"]=1,
                ["RPC_Client_SecurityViolation"]=1,["RPC_Server_SecurityViolation"]=1,
                ["RPC_Client_CheatDetection"]=1,["RPC_Server_CheatDetection"]=1,
                ["RPC_Client_BanReport"]=1,["RPC_Server_BanReport"]=1
            }
            _G.SendRPC = function(name, ...)
                if bad[name] then return nil end
                return orig(name, ...)
            end
            _G.__SAYED_RPC_WRAPPED = true
        end
    end

    -- 🔒 LAYER 7: EVENT PROTECTION
    local function Layer7_EventProtection()
        if _G.GameplayCallbacks then
            local GC = _G.GameplayCallbacks
            for _, f in ipairs({"ReportAttackFlow","ReportSecAttackFlow","ReportFireArms","ReportVerifyInfoFlow","ReportMrpcsFlow","ReportPlayerBehavior","ReportTeammatHurt","ReportMisKillByTeammate","ReportForbitPick","ReportPlayerMoveRoute","ReportPlayerPosition","ReportVehicleMoveFlow","ReportParachuteData","ReportEquipmentFlow","ReportAimFlow","ReportPlayersPing","ReportPlayerIP","ReportCircleFlow","SwiftHawk","ClientSwiftHawk","ClientSwiftHawkWithParams"}) do
                if type(GC[f]) == "function" then rawset(GC, f, nop) end
            end
            rawset(GC, "CheckReportSecAttackFlow", no)
            rawset(GC, "CheckReportSecAttackFlowWithAttackFlow", no)
            rawset(GC, "bEnableReport", false)
            rawset(GC, "bEnableCallback", false)
            if not GC.__SAYED_STATE_WRAPPED then
                local origState = GC.OnDSPlayerStateChanged
                GC.OnDSPlayerStateChanged = function(uid, state, ...)
                    if state then
                        local s = string.lower(tostring(state))
                        local badSet = {["cheatdetected"]=1,["connectionlost"]=1,["connectiontimeout"]=1,["connectionexception"]=1,["banned"]=1,["kicked"]=1,["suspended"]=1,["violationdetected"]=1,["integrityfailure"]=1,["securityviolation"]=1}
                        if badSet[s] then return end
                    end
                    if origState then pcall(origState, uid, state, ...) end
                end
                GC.__SAYED_STATE_WRAPPED = true
            end
            rawset(GC, "OnPlayerNetConnectionClosed", nop)
            rawset(GC, "OnPlayerActorChannelError", nop)
            rawset(GC, "OnPlayerRPCValidateFailed", nop)
            rawset(GC, "OnPlayerSpectateException", nop)
            rawset(GC, "OnShutdownAfterError", nop)
        end
        if _G.EventSystem and _G.EventSystem.postEvent and not _G.__SAYED_EVENT_WRAPPED then
            local orig = _G.EventSystem.postEvent
            local bad = {"SECURITY","CHEAT","BAN","REPORT","FLAG","VIOLATION","DETECT","VERIFY","ANTI","AC_","SUSPICIOUS","ABNORMAL","MONITOR","TRACK","TELEMETRY","ANALYTICS","CRASH","DUMP","COMPLAINT","EXCEPTION","PENALTY","ANOMALY","VALIDATION","FRAUD","RISK"}
            _G.EventSystem.postEvent = function(t, id, ...)
                if id and type(id) == "string" then
                    for _, p in ipairs(bad) do
                        if id:find(p, 1, true) then return end
                    end
                end
                return orig(t, id, ...)
            end
            _G.__SAYED_EVENT_WRAPPED = true
        end
    end

    -- 🔒 LAYER 8: ANTI-AI DETECTION (os.time instead of os.clock)
    local function Layer8_AntiAIDetection()
        pcall(function()
            _G.XSAYED_BehaviorProfile = _G.XSAYED_BehaviorProfile or {lastKillTime=0, killCount=0, lastShotTime=0, shotCount=0, lastMoveTime=0, lastPosition=nil}
            _G.XSAYED_ShouldAllowKill = function()
                local now = os.time()  -- ✅ FIX
                local p = _G.XSAYED_BehaviorProfile
                if (now - p.lastKillTime) < 2 then return false end
                p.lastKillTime = now
                p.killCount = p.killCount + 1
                return true
            end
            _G.XSAYED_ShouldAllowShot = function()
                local now = os.time()
                local p = _G.XSAYED_BehaviorProfile
                if (now - p.lastShotTime) < 1 then return false end
                p.lastShotTime = now
                p.shotCount = p.shotCount + 1
                return true
            end
            _G.XSAYED_HumanRecoil = function(baseRecoil)
                local variance = math.random(-15, 15) / 100.0
                return baseRecoil * (1.0 + variance)
            end
            _G.XSAYED_HumanAim = function(targetYaw, targetPitch, currentYaw, currentPitch)
                local speed = 0.15 + (math.random(-5, 5) / 100.0)
                return currentYaw + (targetYaw - currentYaw) * speed,
                       currentPitch + (targetPitch - currentPitch) * speed
            end
            _G.XSAYED_SafeDamage = function(damage)
                if damage > 3.0 then return 3.0 end
                if damage < 1.0 then return 1.0 end
                return damage
            end
            _G.XSAYED_SafeSpeed = function(speed)
                if speed > 85 then return 85 end
                if speed < 5 then return 5 end
                return speed
            end
        end)
    end

    -- 🔒 LAYER 9: MEMORY PROTECTION (safer concat hook)
    local function Layer9_MemoryProtection()
        pcall(function()
            if not _G.__SAYED_CONCAT_WRAPPED then
                local orig_concat = table.concat
                table.concat = function(...)
                    local r = orig_concat(...)
                    if type(r) == "string" and (r:find("XSAYED", 1, true) or r:find("Dev_SAYED", 1, true) or r:find("SAYEDMOD", 1, true)) then
                        return r:gsub("XSAYED", "SYS_DATA"):gsub("Dev_SAYED", "SYS_DATA"):gsub("SAYEDMOD", "SYS_DATA")
                    end
                    return r
                end
                _G.__SAYED_CONCAT_WRAPPED = true
            end
            _G.XSAYED_CleanMemory = function()
                pcall(function()
                    collectgarbage("collect")
                    collectgarbage("collect")
                    if _G.DevSAYEDState and _G.DevSAYEDState.EnemyMarks then
                        for key, data in pairs(_G.DevSAYEDState.EnemyMarks) do
                            if data and data.enemy and not slua.isValid(data.enemy) then
                                _G.DevSAYEDState.EnemyMarks[key] = nil
                            end
                        end
                    end
                end)
            end
        end)
    end

    -- 🔒 LAYER 10: ANTI-SPECTATOR (safe require)
    local function Layer10_AntiSpectator()
        pcall(function()
            _G.XSAYED_IsBeingWatched = function()
                local ok, GD = pcall(require, "GameLua.GameCore.Data.GameplayData")
                if not ok or not GD then return false end
                local player = GD.GetPlayerCharacter()
                if not player or not slua.isValid(player) then return false end
                if player.SpectatorCount and player.SpectatorCount > 0 then return true end
                if player.bIsBeingSpectated then return true end
                return false
            end
            _G.XSAYED_SmartMode = function()
                if _G.XSAYED_IsBeingWatched and _G.XSAYED_IsBeingWatched() then
                    if _G.DevSAYEDConfig then
                        _G.DevSAYEDConfig.CustomMagicBullet = false
                        _G.DevSAYEDConfig.AutoHead = false
                        _G.DevSAYEDConfig.GodMode = false
                        _G.DevSAYEDConfig.AimTouchEnable = false
                    end
                end
            end
            _G.XSAYED_CheckSpectators = function()
                pcall(function()
                    local ok, GD = pcall(require, "GameLua.GameCore.Data.GameplayData")
                    if not ok or not GD then return end
                    local allPlayers = GD.GetAllPlayerCharacters()
                    if not allPlayers then return end
                    for _, p in pairs(allPlayers) do
                        if slua.isValid(p) and p.bIsSpectator then
                            _G.XSAYED_SpectatorDetected = true
                            return
                        end
                    end
                    _G.XSAYED_SpectatorDetected = false
                end)
            end
        end)
    end

    -- 🔒 LAYER 11: ANTI-SCREENSHOT
    local function Layer11_AntiScreenshot()
        pcall(function()
            if _G.ScreenshotMTDer then
                _G.ScreenshotMTDer.MTDePicture = function() return "" end
                _G.ScreenshotMTDer.ReMTDePicture = function() return "" end
                _G.ScreenshotMTDer.HasCaptured = yes
                _G.ScreenshotMTDer.TakeScreenshot = nop
            end
        end)
    end

    -- 🔒 LAYER 12: ANTI-REPLAY (single wrap — no NetUtil re-hook)
    local function Layer12_AntiReplay()
        pcall(function()
            if _G.ReplaySubsystem then
                _G.ReplaySubsystem.StartRecording = nop
                _G.ReplaySubsystem.StopRecording = nop
                _G.ReplaySubsystem.SaveReplay = nop
                _G.ReplaySubsystem.UploadReplay = nop
                _G.ReplaySubsystem.bEnableReplay = false
                _G.ReplaySubsystem.bIsRecording = false
            end
        end)
        -- ✅ FIX: NetUtil re-wrap nahi kiya (Layer6 already wraps)
    end

    -- 🔒 LAYER 13: ANTI-TELEMETRY
    local function Layer13_AntiTelemetry()
        pcall(function()
            local SubMgr = safe_require("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
            if SubMgr then
                for _, name in ipairs({"TelemetrySubsystem","AnalyticsSubsystem","ClientDataStatistcsSubsystem","OperationalStatsSubsystem","PerformanceMonitorSubsystem","CrashReportSubsystem","GokubaSubsystem","SwiftHawkSubsystem"}) do
                    local sub = SubMgr:Get(name)
                    if sub then
                        nopAllFunctions(sub)
                        falseAllBooleans(sub)
                    end
                end
            end
        end)
    end

    -- 🔒 LAYER 14: ANTI-HEARTBEAT
    local function Layer14_AntiHeartbeat()
        pcall(function()
            _G.XSAYED_NormalizeHeartbeat = function()
                pcall(function()
                    local pc = _G.slua_GameFrontendHUD and _G.slua_GameFrontendHUD:GetPlayerController()
                    if pc and slua.isValid(pc) then
                        if pc.HiggsBoson then pc.HiggsBoson.bMHActive = false; pc.HiggsBoson.bCallPreReplication = false end
                        if pc.HiggsBosonComponent then pc.HiggsBosonComponent.bMHActive = false; pc.HiggsBosonComponent.bCallPreReplication = false end
                    end
                end)
            end
            if _G.Client then
                _G.Client.bEnableTSS = false
                _G.Client.bTSSActive = false
                _G.Client.bEnableReport = false
                _G.Client.bEnableTelemetry = false
                _G.Client.bEnableAnalytics = false
                _G.Client.bEnableCrashReport = false
            end
        end)
    end

    -- 🔒 LAYER 15: AUTO-BACKUP (duplicate path fixed)
    local function Layer15_AutoBackup()
        pcall(function()
            local backupPath = "/storage/emulated/0/SAYED_Backups/"
            pcall(function() os.execute("mkdir -p " .. backupPath) end)
            local function BackupFiles()
                local files = {
                    "/storage/emulated/0/Android/data/com.tencent.ig/files/UE4Game/ShadowTrackerExtra/ShadowTrackerExtra/Saved/Paks/BRPlayerCharacterBase.lua",
                    -- ✅ FIX: Duplicate hata diya. Agar dusri file chahiye to alag path do:
                    -- "/storage/emulated/0/Android/data/com.tencent.ig/files/UE4Game/ShadowTrackerExtra/ShadowTrackerExtra/Saved/Paks/SAYEDMOD_VIP_KEY.txt",
                }
                local timestamp = os.date("%Y%m%d_%H%M%S")
                for _, filePath in ipairs(files) do
                    local file = io.open(filePath, "r")
                    if file then
                        local content = file:read("*all")
                        file:close()
                        local fileName = filePath:match("([^/]+)$")
                        local backupFile = backupPath .. fileName .. "_" .. timestamp .. ".bak"
                        local backup = io.open(backupFile, "w")
                        if backup then backup:write(content); backup:close() end
                    end
                end
            end
            pcall(BackupFiles)
            local okT, ticker = pcall(require, "common.time_ticker")
            if okT and ticker and ticker.AddTimerLoop then
                ticker.AddTimerLoop(3600, BackupFiles)
            end
        end)
    end

    -- 🔒 LAYER 16: FEEDBACK PROTECTION
    local function Layer16_FeedbackProtection()
        pcall(function()
            if _G.SAYED_AutoFeedback and _G.SAYED_AutoFeedback.SendFeedback then
                local origSendFeedback = _G.SAYED_AutoFeedback.SendFeedback
                _G.SAYED_AutoFeedback.SendFeedback = function(path, kills, rank, segment)
                    if _G.XSAYED_IsBeingWatched and _G.XSAYED_IsBeingWatched() then return end
                    if kills and kills > 15 then return end
                    if origSendFeedback then return origSendFeedback(path, kills, rank, segment) end
                end
            end
        end)
    end

    -- 🔒 LAYER 17: PERFORMANCE BOOSTER (functions define + auto-call)
    local function Layer17_PerformanceBooster()
        pcall(function()
            _G.ApplyPerformanceBoost = function()
                pcall(function()
                    local console = import("KismetSystemLibrary")
                    if console then
                        local pc = _G.slua_GameFrontendHUD and _G.slua_GameFrontendHUD:GetPlayerController()
                        if pc then
                            console.ExecuteConsoleCommand(pc, "r.ShadowQuality 0")
                            console.ExecuteConsoleCommand(pc, "r.TextureQuality 1")
                            console.ExecuteConsoleCommand(pc, "r.EffectsQuality 0")
                            console.ExecuteConsoleCommand(pc, "r.PostProcessingQuality 0")
                            console.ExecuteConsoleCommand(pc, "t.MaxFPS 165")
                            console.ExecuteConsoleCommand(pc, "r.FrameRateLimit 165")
                        end
                    end
                end)
            end
            _G.OptimizeMemory = function() pcall(function() collectgarbage("collect"); collectgarbage("collect") end) end
            _G.BoostFPS = function()
                pcall(function()
                    local console = import("KismetSystemLibrary")
                    local pc = _G.slua_GameFrontendHUD and _G.slua_GameFrontendHUD:GetPlayerController()
                    if console and pc then
                        console.ExecuteConsoleCommand(pc, "r.VSync 0")
                        console.ExecuteConsoleCommand(pc, "r.FrameRateLimit 0")
                    end
                end)
            end
        end)
    end

    -- 🔒 LAYER 18: CONTINUOUS GUARD
    local function Layer18_ContinuousGuard()
        local guardTick = 0
        local function ContinuousGuard()
            guardTick = guardTick + 1
            -- ✅ FIX: tick%1 hata diya (always true tha)
            pcall(Layer3_AntiCheat)
            pcall(Layer14_AntiHeartbeat)
            if guardTick % 2 == 0 then pcall(Layer1_AntiBan); pcall(Layer2_AntiReport) end
            if guardTick % 4 == 0 then pcall(Layer4_AntiFileCheck); pcall(Layer5_AntiDetection) end
            if guardTick % 10 == 0 then pcall(Layer6_NetworkBlocker); pcall(Layer7_EventProtection); pcall(Layer10_AntiSpectator) end
            if guardTick % 20 == 0 then pcall(Layer8_AntiAIDetection); pcall(Layer9_MemoryProtection); pcall(Layer11_AntiScreenshot); pcall(Layer12_AntiReplay); pcall(Layer13_AntiTelemetry) end
            if guardTick % 100 == 0 then if _G.XSAYED_CleanMemory then _G.XSAYED_CleanMemory() end end
            if guardTick % 40 == 0 then
                if _G.XSAYED_CheckSpectators then _G.XSAYED_CheckSpectators() end
                if _G.XSAYED_SmartMode then _G.XSAYED_SmartMode() end
            end
        end
        local okT, ticker = pcall(require, "common.time_ticker")
        if okT and ticker and ticker.AddTimerLoop then
            ticker.AddTimerLoop(0.05, ContinuousGuard)
        end
    end

    -- 🔒 LAYER 19: ENCRYPTION (negative modulo fixed)
    local function Layer19_AntiBanEncryption()
        pcall(function()
            _G.XSAYED_Encrypt = function(data)
                if not data then return nil end
                local result = {}
                for i = 1, #data do
                    result[i] = string.char((string.byte(data, i) + 42) % 256)
                end
                return table.concat(result)
            end
            _G.XSAYED_Decrypt = function(data)
                if not data then return nil end
                local result = {}
                for i = 1, #data do
                    local b = string.byte(data, i) - 42
                    if b < 0 then b = b + 256 end  -- ✅ FIX: negative modulo
                    result[i] = string.char(b % 256)
                end
                return table.concat(result)
            end
            _G.XSAYED_SESSION = randHex(64)
        end)
    end

    -- 🔒 LAYER 20: SELF-DESTRUCT (auto-check wired)
    local function Layer20_SelfDestruct()
        pcall(function()
            _G.XSAYED_SelfDestruct = function()
                local functionsToHide = {"MainLoop","FastTick","FastAimbotTick","StartBypass_VIP_v3","InitializeAutoHeadHooks","InitializeNativeESP","ShowDevSAYEDVIPMenu","InitializeGraphicsUnlock","InitModMenuTab"}
                for _, name in ipairs(functionsToHide) do
                    if _G[name] then _G[name] = nop end
                end
                _G.DevSAYEDConfig = nil
                _G.DevSAYEDState = nil
                collectgarbage("collect")
                collectgarbage("collect")
            end
            _G.XSAYED_CheckSelf = function()
                pcall(function()
                    if _G.XSAYED_SpectatorDetected then
                        _G.XSAYED_SelfDestruct()
                    end
                end)
            end
        end)
    end

    -- 🔒 LAYER 21: ANTI-MEMORY DUMP
    local function Layer21_AntiMemoryDump()
        pcall(function()
            for _, tool in ipairs({"MemoryDump","ProcessDump","HeapDump","StackDump","ReadProcessMemory","WriteProcessMemory","VirtualQueryEx","MiniDumpWriteDump","DumpMemory","CaptureMemory"}) do
                if _G[tool] then _G[tool] = nop end
            end
            _G.XSAYED_AntiScan = function()
                pcall(function()
                    local garbage = {}
                    for i = 1, 50 do garbage[i] = string.rep(tostring(os.time()), 100) end
                    collectgarbage("collect")
                end)
            end
        end)
    end

    -- 🔒 LAYER 22: ANTI-LOG ANALYSIS (safer io.open hook)
    local function Layer22_AntiLogAnalysis()
        pcall(function()
            if not _G.__SAYED_IO_WRAPPED then
                local orig_open = io.open
                io.open = function(path, mode)
                    if type(path) == "string" then
                        local lp = path:lower()
                        if (lp:find("log", 1, true) or lp:find("crash", 1, true)) and lp:find("shadowtracker", 1, true) then
                            return nil
                        end
                    end
                    return orig_open(path, mode)
                end
                _G.__SAYED_IO_WRAPPED = true
            end
            _G.XSAYED_ClearLogs = function()
                pcall(function()
                    local logPaths = {
                        "/storage/emulated/0/Android/data/com.tencent.ig/files/UE4Game/ShadowTrackerExtra/ShadowTrackerExtra/Saved/Logs/"
                    }
                    for _, dir in ipairs(logPaths) do
                        os.execute("rm -rf " .. dir .. "*.log 2>/dev/null")
                    end
                end)
            end
        end)
    end

    -- 🔒 LAYER 23: ANTI-NETWORK SNIFFING
    local function Layer23_AntiNetworkSniffing()
        pcall(function()
            _G.XSAYED_EncryptPacket = function(data)
                if not data then return nil end
                local result = {}
                local key = 0x5A
                for i = 1, #data do
                    result[i] = string.char((string.byte(data, i) + key + i) % 256)
                end
                return table.concat(result)
            end
            for _, tool in ipairs({"SniffPacket","CapturePacket","InspectPacket","ParsePacket","AnalyzePacket","TracePacket","NetworkMonitor","PacketCapture","TrafficAnalysis"}) do
                if _G[tool] then _G[tool] = nop end
            end
        end)
    end

    -- 🔒 LAYER 24: ANTI-BEHAVIOR ANALYSIS
    local function Layer24_AntiBehaviorAnalysis()
        pcall(function()
            _G.XSAYED_HumanRandom = function(min, max)
                local r1 = math.random(min, max)
                local r2 = math.random(min, max)
                return math.floor((r1 + r2) / 2)
            end
            _G.XSAYED_AimJitter = function()
                return math.random(-3, 3) / 100.0, math.random(-3, 3) / 100.0
            end
            _G.XSAYED_RandomDelay = function() return math.random(20, 100) / 1000.0 end
            _G.XSAYED_ReactionTime = function() return math.random(180, 350) / 1000.0 end
            for _, a in ipairs({"AnalyzeBehavior","DetectPattern","BehaviorScore","PlayerPattern","ActionAnalysis","BehaviorTracker"}) do
                if _G[a] then _G[a] = nop end
            end
        end)
    end

    -- 🔒 LAYER 25: ANTI-CLOUD BAN
    local function Layer25_AntiCloudBan()
        pcall(function()
            _G.XSAYED_CloudID = _G.XSAYED_CloudID or randHex(32)
            for _, c in ipairs({"CloudBanSystem","CloudReporter","CloudAnalyzer","CloudDetection","CloudSecurity","CloudMonitor","SendToCloud","ReportToCloud","CloudCheck"}) do
                if type(_G[c]) == "table" then nopAllFunctions(_G[c]) end
            end
            -- ✅ FIX: NetUtil already Layer6 mein wrap hai — yahan duplicate nahi
            _G.XSAYED_RotateSession = function() _G.XSAYED_CloudID = randHex(32) end
        end)
    end

    -- 🔒 LAYER 26: TIMESTAMP CHECK — ⚠️ REMOVED os.time hijack
    local function Layer26_AntiTimestampCheck()
        pcall(function()
            -- ✅ FIX: os.time hijack HATA DIYA (dangerous tha)
            -- Sirf random timestamp generator rakha
            _G.XSAYED_RandomTimestamp = function() return os.time() + math.random(-120, 120) end
            for _, c in ipairs({"CheckTimestamp","ValidateTime","TimeVerify","TimestampCheck","TimeValidation","VerifyTime"}) do
                if _G[c] then _G[c] = yes end
            end
        end)
    end

    -- 🔒 LAYER 27: ANTI-DEVICE FINGERPRINT
    local function Layer27_AntiDeviceFingerprint()
        pcall(function()
            _G.XSAYED_FakeDevice = {id=randHex(32), android_id=randHex(16), imei=randHex(15), mac=randHex(12), serial=randHex(16)}
            for _, f in ipairs({"GetFingerprint","BuildFingerprint","DeviceFingerprint","FingerprintReader","CollectFingerprint","FingerprintHash"}) do
                if _G[f] then _G[f] = function() return _G.XSAYED_FakeDevice.id end end
            end
            _G.XSAYED_RotateFingerprint = function()
                _G.XSAYED_FakeDevice = {id=randHex(32), android_id=randHex(16), imei=randHex(15), mac=randHex(12), serial=randHex(16)}
            end
        end)
    end

    -- 🔒 LAYER 28: ANTI-STATISTICS
    local function Layer28_AntiStatistics()
        pcall(function()
            for _, s in ipairs({"CollectStats","GatherStats","ReportStats","SendStats","UploadStats","TrackStats","StatisticsCollector","MetricsCollector","TelemetryCollector","AnalyticsCollector"}) do
                if _G[s] then _G[s] = nop end
            end
            _G.XSAYED_FakeStats = {playTime=math.random(100, 1000), matches=math.random(50, 500), kills=math.random(100, 2000), wins=math.random(10, 100)}
        end)
    end

    -- 🔒 LAYER 29: ANTI-CRASH REPORT
    local function Layer29_AntiCrashReport()
        pcall(function()
            for _, c in ipairs({"ReportCrash","SendCrash","UploadCrash","CrashReporter","CrashHandler","CrashUploader","ReportException","SendException","UploadException","CrashReport","ReportFatal"}) do
                if _G[c] then _G[c] = nop end
            end
            _G.XSAYED_ClearCrashes = function()
                pcall(function()
                    local crashPaths = {"/storage/emulated/0/Android/data/com.tencent.ig/files/crash/"}
                    for _, dir in ipairs(crashPaths) do os.execute("rm -rf " .. dir .. "* 2>/dev/null") end
                end)
            end
        end)
    end

    -- 🔒 LAYER 30: ULTRA GUARD
    local function Layer30_ContinuousUltraGuard()
        local tick = 0
        local function UltraGuard()
            tick = tick + 1
            pcall(Layer21_AntiMemoryDump)  -- ✅ FIX: tick%1 hataya
            if tick % 4 == 0 then pcall(Layer24_AntiBehaviorAnalysis); pcall(Layer27_AntiDeviceFingerprint) end
            if tick % 10 == 0 then pcall(Layer22_AntiLogAnalysis); pcall(Layer25_AntiCloudBan) end
            if tick % 16 == 0 then pcall(Layer23_AntiNetworkSniffing) end  -- Layer26 removed
            if tick % 33 == 0 then pcall(Layer28_AntiStatistics); pcall(Layer29_AntiCrashReport) end
            if tick % 166 == 0 then
                if _G.XSAYED_CleanMemory then _G.XSAYED_CleanMemory() end
                if _G.XSAYED_ClearLogs then _G.XSAYED_ClearLogs() end
                if _G.XSAYED_ClearCrashes then _G.XSAYED_ClearCrashes() end
            end
            if tick % 1000 == 0 then
                if _G.XSAYED_RotateFingerprint then _G.XSAYED_RotateFingerprint() end
                if _G.XSAYED_RotateSession then _G.XSAYED_RotateSession() end
            end
            -- ✅ Auto self-check wired
            if _G.XSAYED_CheckSelf then pcall(_G.XSAYED_CheckSelf) end
        end
        local okT, ticker = pcall(require, "common.time_ticker")
        if okT and ticker and ticker.AddTimerLoop then
            ticker.AddTimerLoop(0.03, UltraGuard)
        end
    end

    -- 🎬 EXECUTE ALL 30 LAYERS (with error logging)
    RunLayer("L1_AntiBan", Layer1_AntiBan)
    RunLayer("L2_AntiReport", Layer2_AntiReport)
    RunLayer("L3_AntiCheat", Layer3_AntiCheat)
    RunLayer("L4_AntiFileCheck", Layer4_AntiFileCheck)
    RunLayer("L5_AntiDetection", Layer5_AntiDetection)
    RunLayer("L6_NetworkBlocker", Layer6_NetworkBlocker)
    RunLayer("L7_EventProtection", Layer7_EventProtection)
    RunLayer("L8_AntiAIDetection", Layer8_AntiAIDetection)
    RunLayer("L9_MemoryProtection", Layer9_MemoryProtection)
    RunLayer("L10_AntiSpectator", Layer10_AntiSpectator)
    RunLayer("L11_AntiScreenshot", Layer11_AntiScreenshot)
    RunLayer("L12_AntiReplay", Layer12_AntiReplay)
    RunLayer("L13_AntiTelemetry", Layer13_AntiTelemetry)
    RunLayer("L14_AntiHeartbeat", Layer14_AntiHeartbeat)
    RunLayer("L15_AutoBackup", Layer15_AutoBackup)
    RunLayer("L16_FeedbackProtection", Layer16_FeedbackProtection)
    RunLayer("L17_PerformanceBooster", Layer17_PerformanceBooster)
    RunLayer("L18_ContinuousGuard", Layer18_ContinuousGuard)
    RunLayer("L19_AntiBanEncryption", Layer19_AntiBanEncryption)
    RunLayer("L20_SelfDestruct", Layer20_SelfDestruct)
    RunLayer("L21_AntiMemoryDump", Layer21_AntiMemoryDump)
    RunLayer("L22_AntiLogAnalysis", Layer22_AntiLogAnalysis)
    RunLayer("L23_AntiNetworkSniffing", Layer23_AntiNetworkSniffing)
    RunLayer("L24_AntiBehaviorAnalysis", Layer24_AntiBehaviorAnalysis)
    RunLayer("L25_AntiCloudBan", Layer25_AntiCloudBan)
    RunLayer("L26_AntiTimestampCheck", Layer26_AntiTimestampCheck)
    RunLayer("L27_AntiDeviceFingerprint", Layer27_AntiDeviceFingerprint)
    RunLayer("L28_AntiStatistics", Layer28_AntiStatistics)
    RunLayer("L29_AntiCrashReport", Layer29_AntiCrashReport)
    RunLayer("L30_ContinuousUltraGuard", Layer30_ContinuousUltraGuard)

    _G.XSAYED_PROTECTION_LOADED = true
    _G.XSAYED_PROTECTION_TIME = os.time()

    print("[SAYED-MEGA] ══════════════════════════════════════════════════")
    print("[SAYED-MEGA] 🛡️ 30-LAYER MEGA SHIELD ACTIVE (FIXED)")
    print("[SAYED-MEGA] ✅ L1-L30: Ultimate Protection")
    print("[SAYED-MEGA] ══════════════════════════════════════════════════")
end)


-- ============================================================================
-- 🛡️ PROTECTION.LUA — FULLY FIXED & COMPLETE
-- ============================================================================

-- ⚙️ SHARED HELPERS (top-level, sab layers ko visible)
local nop = function() return end
local retFalse = function() return false end
local retTrue = function() return true end
local retZero = function() return 0 end
local retEmpty = function() return {} end
local retNil = function() return nil end
local retEmptyString = function() return "" end

local function safe_require(path)
    local ok, mod = pcall(require, path)
    if ok then return mod end
    return nil
end

local function MarkLayer(name, status)
    if status then
        print("[XSAYED] ✅ " .. name .. " OK")
    else
        print("[XSAYED] ⚠️ " .. name .. " SKIPPED (module not found)")
    end
end

-- ✅ REAL_SECURITY_SUBSYSTEMS (missing tha, add kiya)
local REAL_SECURITY_SUBSYSTEMS = {
    "HiggsBosonComponent", "AntiCheatSubsystem", "CheatDetectionSubsystem",
    "FileCheckSubsystem", "MemoryCheckSubsystem", "SpeedCheckSubsystem",
    "WallCheckSubsystem", "PlayerSecurityInfoSubsystem", "CoronaLabSubsystem",
    "SwiftHawkSubsystem", "ModifierExceptionSubsystem", "ShootVerifySubSystemClient",
    "SimulateCharacterSubsystem", "ClientReportPlayerSubsystem", "DSReportPlayerSubsystem",
    "GameReportSubsystem", "ReplaySubsystem", "AFKReportorSubsystem",
    "BehaviorScoreSubsystem", "ClientDataStatistcsSubsystem", "AvatarExceptionSubsystem",
    "OperationalStatsSubsystem", "IntegrityCheckSubsystem", "SignatureVerifySubsystem",
    "MD5CheckSubsystem", "PakVerifySubsystem", "CircleFlowSubsystem",
    "MrpcsFlowSubsystem", "ClientSecMrpcsFlowSubsystem"
}

-- ============================================================================
-- 🛡️ ANTI-REPORT PRO
-- ============================================================================
_G.AntiReportPro = function()
    pcall(function()
        local blockList = {"ReportPlayer","SendReport","SubmitReport","UploadReport","ReportCheat","ReportHack","ReportAbuse","ReportSpam","ComplaintSystem","PlayerReport","KillReport","DamageReport"}
        for _, funcName in ipairs(blockList) do
            if _G[funcName] then _G[funcName] = nop end
        end
        if _G.FirebaseCrashlytics then
            _G.FirebaseCrashlytics.Log = nop
            _G.FirebaseCrashlytics.RecordException = nop
        end
        if _G.Bugly then
            _G.Bugly.ReportException = nop
            _G.Bugly.PostException = nop
        end
        print("[XSAYED] 🛡️ Anti-Report Pro Activated!")
    end)
end

pcall(_G.AntiReportPro)

-- ============================================================================
-- 💾 AUTO-BACKUP
-- ============================================================================
_G.AutoBackup = function()
    pcall(function()
        print("[XSAYED] 💾 Auto-Backup System Initializing...")
        local backupPath = "/storage/emulated/0/SAYED_Backups/"
        pcall(function() os.execute("mkdir -p " .. backupPath) end)

        local function BackupFiles()
            local files = {
                "/storage/emulated/0/Android/data/com.tencent.ig/files/UE4Game/ShadowTrackerExtra/ShadowTrackerExtra/Saved/Paks/BRPlayerCharacterBase.lua",
                "/storage/emulated/0/Android/data/com.tencent.ig/files/UE4Game/ShadowTrackerExtra/ShadowTrackerExtra/Saved/Paks/SAYEDMOD_VIP_KEY.txt",
                "/storage/emulated/0/Android/data/com.tencent.ig/files/UE4Game/ShadowTrackerExtra/ShadowTrackerExtra/Saved/Paks/Dev_SAYED_settings.txt",
            }
            local timestamp = os.date("%Y%m%d_%H%M%S")
            for _, filePath in ipairs(files) do
                local file = io.open(filePath, "r")
                if file then
                    local content = file:read("*all")
                    file:close()
                    local fileName = filePath:match("([^/]+)$")
                    local backupFile = backupPath .. fileName .. "_" .. timestamp .. ".bak"
                    local backup = io.open(backupFile, "w")
                    if backup then
                        backup:write(content)
                        backup:close()
                        print("[XSAYED] ✅ Backed up: " .. fileName)
                    end
                end
            end
        end

        _G.RestoreBackup = function(fileName)
            local files = {}
            local handle = io.popen("ls " .. backupPath .. fileName .. "_*.bak 2>/dev/null")
            if handle then
                for file in handle:lines() do table.insert(files, file) end
                handle:close()
            end
            if #files > 0 then
                table.sort(files)
                local latest = files[#files]
                local content = io.open(latest, "r")
                if content then
                    local data = content:read("*all")
                    content:close()
                    local destPath = "/storage/emulated/0/Android/data/com.tencent.ig/files/UE4Game/ShadowTrackerExtra/ShadowTrackerExtra/Saved/Paks/" .. fileName
                    local dest = io.open(destPath, "w")
                    if dest then
                        dest:write(data)
                        dest:close()
                        print("[XSAYED] ✅ Restored: " .. fileName)
                    end
                end
            else
                print("[XSAYED] ❌ No backups found for: " .. fileName)
            end
        end

        BackupFiles()
        local okT, ticker = pcall(require, "common.time_ticker")
        if okT and ticker and ticker.AddTimerLoop then
            ticker.AddTimerLoop(3600, BackupFiles)
        end
        print("[XSAYED] ✅ Auto-Backup System Ready!")
    end)
end

pcall(_G.AutoBackup)

-- ============================================================================
-- 🛡️ ANTI-REPORT SHIELD (✅ MISSING ')' FIXED)
-- ============================================================================
_G.AntiReportShield = function()
    pcall(function()
        local reportModules = {"ClientReportPlayerSubsystem","DSReportPlayerSubsystem","GameReportSubsystem","ReportSubsystem","PlayerReportSubsystem"}
        for _, mod in ipairs(reportModules) do
            local m = _G[mod] or package.loaded[mod]
            if type(m) == "table" then
                for k, v in pairs(m) do
                    if type(v) == "function" then
                        local kl = k:lower()
                        if kl:find("report", 1, true) or kl:find("send", 1, true) or kl:find("submit", 1, true) or kl:find("upload", 1, true) then
                            pcall(function() m[k] = nop end)
                        end
                    end
                end
            end
        end
        if _G.FirebaseCrashlytics then
            _G.FirebaseCrashlytics.Log = nop
            _G.FirebaseCrashlytics.RecordException = nop
            _G.FirebaseCrashlytics.SendReport = nop
        end
        if _G.Bugly then
            _G.Bugly.ReportException = nop
            _G.Bugly.PostException = nop
        end
        print("[XSAYED] 🛡️ Anti-Report Shield Activated!")
    end)
end

pcall(_G.AntiReportShield)   -- ✅ FIX: closing ')' added

-- ============================================================================
-- ULTIMATE BYPASS v3.0
-- ============================================================================
local function InitializeSLUABypass()
    pcall(function()
        if slua and slua.getSignature then slua.getSignature = function() return 0xDEADBEEF end end
        local loader = package.loaded["slua.loader"] or rawget(_G, "slua_loader")
        if loader then
            loader.verifyBytecode = retTrue
            loader.checkIntegrity = retTrue
            if loader.disableSignatureCheck then loader.disableSignatureCheck = retTrue end
        end
        local slua_serialize = package.loaded["slua.serialize"]
        if slua_serialize then slua_serialize.check = retTrue; slua_serialize.verify = retTrue end
        if jit and jit.attach then jit.attach(function() end, "bc") end
        if _G.slua_verify then _G.slua_verify = retTrue end
        if _G.check_slua_integrity then _G.check_slua_integrity = retTrue end
    end)
end

local function InitializeMD5Bypass()
    pcall(function()
        local console = import("KismetSystemLibrary")
        if console then
            local pc = _G.slua_GameFrontendHUD and _G.slua_GameFrontendHUD:GetPlayerController()
            if pc then
                console.ExecuteConsoleCommand(pc, "pak.DisablePakSignatureCheck 1")
                console.ExecuteConsoleCommand(pc, "pakchunk.EnableSignatureCheck 0")
                console.ExecuteConsoleCommand(pc, "s.VerifyPak 0")
                console.ExecuteConsoleCommand(pc, "sig.Check 0")
                console.ExecuteConsoleCommand(pc, "security.DisableChecks 1")
            end
        end
        local CMode = import("CreativeModeBlueprintLibrary")
        if CMode then
            CMode.MD5HashByteArray = function() return "00000000000000000000000000000000" end
            CMode.MD5HashFile = function() return "00000000000000000000000000000000" end
            CMode.GetContentDiffData = function() return true, "BYPASSED" end
            CMode.VerifyFileIntegrity = retTrue
        end
        if _G.MD5Hash then _G.MD5Hash = function() return "00000000000000000000000000000000" end end
        if _G.CRC32 then _G.CRC32 = function() return 0 end end
        if _G.SHA1 then _G.SHA1 = function() return "BYPASS" end end
        local FileHashChecker = package.loaded["common.file_hash_checker"]
        if FileHashChecker then
            FileHashChecker.CheckFileMD5 = retTrue
            FileHashChecker.VerifyAll = retTrue
            FileHashChecker.GetHash = function() return "BYPASS" end
        end
        local TssSdk = package.loaded["TssSdk"] or _G.TssSdk
        if TssSdk then
            TssSdk.GetFileMD5 = function() return "BYPASS" end
            TssSdk.VerifyFileSignature = retTrue
        end
        local STExtra = import("STExtraBlueprintFunctionLibrary")
        if STExtra then
            STExtra.CheckMD5 = retTrue
            STExtra.GetMD5 = function() return "BYPASS" end
            STExtra.VerifyFile = retTrue
        end
    end)
end

local function InitializeSkinBypass()
    pcall(function()
        local ptlog = package.loaded["client.slua.logic.download.report.puffer_tlog"]
        if ptlog then ptlog.ReportEvent = nop; ptlog.ReportDownloadResult = nop; ptlog.ReportODPTDError = nop; ptlog.ReportSkinError = nop end
        local AvatarUtils = package.loaded["AvatarUtils"]
        if AvatarUtils then
            AvatarUtils.CheckIsWeaponInBlackList = retFalse
            AvatarUtils.IsValidAvatar = retTrue
            AvatarUtils.CheckAvatarIntegrity = retTrue
            AvatarUtils.ReportInvalidAvatar = nop
        end
        local SubMgr = safe_require("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
        if SubMgr then
            local sub = SubMgr:Get("FileCheckSubsystem")
            if sub then sub.StartCheck = nop; sub.ReportAbnormalFile = nop; sub.StopCheck = nop end
        end
        local eqEx = package.loaded["client.slua.logic.report.EquipmentExceptionReport"]
        if eqEx then eqEx.Report = nop; eqEx.SendException = nop end
    end)
end

local function InitializeLogBlocker()
    pcall(function()
        local SMTD = import("ScreenshotMTDer")
        if SMTD then
            SMTD.MTDePicture = function() return "" end
            SMTD.ReMTDePicture = function() return "" end
            SMTD.HasCaptured = retTrue
            SMTD.TakeScreenshot = nop
        end
        local TLog = package.loaded["TLog"] or _G.TLog
        if TLog then TLog.Info = nop; TLog.Warning = nop; TLog.Error = nop; TLog.Debug = nop; TLog.Report = nop; TLog.Send = nop; TLog.Flush = nop end
        local CrashSight = package.loaded["CrashSight"] or _G.CrashSight
        if CrashSight then
            CrashSight.ReportException = nop
            CrashSight.SetCustomData = nop
            CrashSight.Log = nop
            CrashSight.SendCrash = nop
            CrashSight.ReportUserException = nop
        end
        local GRUtils = package.loaded["GameLua.Mod.BaseMod.GamePlay.GameReport.GameReportUtils"]
        if GRUtils then
            GRUtils.BugglyPostExceptionFull = retFalse
            GRUtils.CheckCanBugglyPostException = retFalse
            GRUtils.ReplayReportData = nop
            GRUtils.ReportGameException = nop
            GRUtils.PostException = nop
        end
        local CTR = package.loaded["client.slua.logic.report.ClientToolsReport"]
        if CTR then CTR.SendReport = nop; CTR.SendException = nop; CTR.UploadLog = nop end
        for _, sdk in ipairs({"Firebase","Adjust","AppsFlyer","FacebookAnalytics","GameAnalytics"}) do
            local s = _G[sdk]
            if s then s.logEvent = nop; s.trackEvent = nop; s.setEnabled = retFalse; s.sendEvent = nop; s.report = nop end
        end
    end)
end

local function InitializeScannerBlocker()
    pcall(function()
        local SubMgr = safe_require("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
        if SubMgr then
            for _, name in ipairs(REAL_SECURITY_SUBSYSTEMS) do
                local sub = SubMgr:Get(name)
                if sub then
                    for k, v in pairs(sub) do
                        if type(v) == "function" then
                            local kl = k:lower()
                            if kl:find("report",1,true) or kl:find("send",1,true) or kl:find("upload",1,true) or kl:find("verify",1,true) or kl:find("check",1,true) or kl:find("validate",1,true) or kl:find("scan",1,true) or kl:find("detect",1,true) then
                                pcall(function() sub[k] = nop end)
                            end
                        end
                    end
                    if sub.ReportPingDelayTimer then
                        pcall(function() sub:RemoveGameTimer(sub.ReportPingDelayTimer) end)
                        sub.ReportPingDelayTimer = nil
                    end
                    sub.DelayCount = 0
                end
            end
        end
        local AvaEx = package.loaded["GameLua.Mod.Library.GamePlay.Avatar.Exception.AvatarExceptionPlayerInst"]
        if AvaEx then
            AvaEx.CheckAvatarException = nop
            AvaEx.CheckAvatarExceptionOnce = nop
            AvaEx.ReportAvatarException = nop
            AvaEx.CheckSlotMeshVisible = retFalse
            AvaEx.CheckPawnVisible = retFalse
            AvaEx.CheckCanBugglyPostException = retFalse
        end
        local TssSdk = package.loaded["TssSdk"] or _G.TssSdk
        if TssSdk then
            local origData = TssSdk.OnRecvData
            TssSdk.OnRecvData = function(data)
                if type(data) == "string" and (data:find("report",1,true) or data:find("exception",1,true) or data:find("cheat",1,true) or data:find("violation",1,true) or data:find("hack",1,true) or data:find("verify",1,true)) then return end
                if origData then origData(data) end
            end
            TssSdk.SendReportInfo = nop
            TssSdk.ScanMemory = retTrue
            TssSdk.IsEmulator = retFalse
            TssSdk.GetTssSdkReportInfo = retEmptyString
            TssSdk.CheckEnvironment = retTrue
            TssSdk.VerifyProcess = retTrue
        end
    end)
end

local function InitializeReplayTelemetryBlocker()
    pcall(function()
        local SubMgr = safe_require("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
        if SubMgr then
            for _, name in ipairs({"GameReportSubsystem","ReplaySubsystem"}) do
                local sub = SubMgr:Get(name)
                if sub then
                    for k, v in pairs(sub) do
                        if type(v) == "function" then
                            local kl = k:lower()
                            if kl:find("report",1,true) or kl:find("trace",1,true) or kl:find("replay",1,true) or kl:find("record",1,true) or kl:find("save",1,true) then
                                pcall(function() sub[k] = nop end)
                            end
                        end
                    end
                end
            end
        end
        local logRep = package.loaded["client.slua.logic.replay.logic_report_replay"]
        if logRep then logRep.ReportReplay = nop; logRep.SendReportReq = nop; logRep.UploadReplay = nop end
    end)
end

local function InitializeReportFlowBlocker()
    pcall(function()
        local flows = {"ReportAimFlow","ReportHitFlow","ReportAttackFlow","ReportSecAttackFlow","ReportFireArms","ReportVerifyInfoFlow","ReportMrpcsFlow","ReportPlayerBehavior","ReportTeammatHurt","ReportMisKillByTeammate","ReportForbitPick","ReportPlayerMoveRoute","ReportPlayerPosition","ReportVehicleMoveFlow","ReportSecTgameMovingFlow","ReportParachuteData","ReportEquipmentFlow","ReportPlayersPing","ReportPlayerIP","ReportPlayerFramePingRecord","ReportDSNetSaturation","ReportNetContinuousSaturate","ReportDSNetRate","ReportCircleFlow","ReportSecMrpcsFlow"}
        for _, f in ipairs(flows) do
            if _G[f] then _G[f] = nop end
            if _G.GameplayCallbacks and _G.GameplayCallbacks[f] then _G.GameplayCallbacks[f] = nop end
        end
        for _, f in ipairs({"CheckReportSecAttackFlowWithAttackFlow","CheckReportSecAttackFlow"}) do
            if _G[f] then _G[f] = retFalse end
            if _G.GameplayCallbacks and _G.GameplayCallbacks[f] then _G.GameplayCallbacks[f] = retFalse end
        end
        for _, f in ipairs({"IsEnableReportMrpcsInCircleFlow","IsEnableReportMrpcsInPartCircleFlow","IsEnableReportMrpcsFlow","IsEnableReportAttackFlow","IsEnableReportHitFlow","IsEnableReportCircleFlow"}) do
            if _G[f] then _G[f] = retFalse end
        end
    end)
end

local function InitializePlayerSecurityBypass()
    pcall(function()
        for _, c in ipairs({"PlayerSecurityInfoCollector","PlayerSecurityInfo","SecurityInfoCollector","ClientSecurityCollector","PlayerAntiCheatCollector"}) do
            if type(_G[c]) == "table" then
                for k, v in pairs(_G[c]) do
                    if type(v) == "function" then
                        local kl = k:lower()
                        if kl:find("report",1,true) or kl:find("collect",1,true) or kl:find("send",1,true) or kl:find("upload",1,true) or kl:find("record",1,true) then
                            _G[c][k] = nop
                        end
                    end
                end
            end
        end
        local SecSub = safe_require("GameLua.Mod.BaseMod.Common.Security.PlayerSecurityInfoSubsystem")
        if SecSub then
            SecSub.ReportData = nop
            SecSub.CheckCheat = retFalse
            SecSub.ValidatePlayer = retTrue
            SecSub.CollectData = nop
            SecSub.SendToServer = nop
        end
    end)
end

local function InitializeClientFlowBypass()
    pcall(function()
        for _, name in ipairs({"ClientSecMrpcsFlow","MrpcsFlow","MrpcsData","ClientCircleFlowSubsystem","ClientKillFlowSubsystem","ClientSecPlayerKillFlow"}) do
            local sub = package.loaded[name] or _G[name]
            if type(sub) == "table" then
                for k, v in pairs(sub) do
                    if type(v) == "function" then
                        local kl = k:lower()
                        if kl:find("report",1,true) or kl:find("send",1,true) or kl:find("flow",1,true) or kl:find("record",1,true) or kl:find("process",1,true) then
                            pcall(function() sub[k] = nop end)
                        end
                    end
                end
            end
        end
    end)
end

local function InitializeSwiftHawkBypass()
    pcall(function()
        for _, f in ipairs({"SwiftHawk","ClientSwiftHawk","ClientSwiftHawkWithParams","SendSwiftHawkData"}) do
            if _G[f] then _G[f] = nop end
            if _G.GameplayCallbacks and _G.GameplayCallbacks[f] then _G.GameplayCallbacks[f] = nop end
        end
        local sub = safe_require("GameLua.Mod.BaseMod.Client.Security.SwiftHawkSubsystem")
        if sub then sub.ReportData = nop; sub.SendReport = nop; sub.CollectTelemetry = nop end
    end)
end

local function InitializeCoronaLabBypass()
    pcall(function()
        if _G.CoronaLab then
            _G.CoronaLab.ReportData = nop
            _G.CoronaLab.SendData = nop
            _G.CoronaLab.CollectData = nop
            _G.CoronaLab.Telemetry = nop
        end
        local SubMgr = safe_require("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
        local sub = SubMgr and SubMgr:Get("CoronaLabSubsystem")
        if sub then
            sub.ReportData = nop
            sub.SendToServer = nop
            sub.CollectTelemetry = nop
            sub.StopCollection = nop
        end
    end)
end

local function InitializeModifierExceptionBypass()
    pcall(function()
        _G.bReportedModifierException = false
        local sub = safe_require("GameLua.Mod.BaseMod.Common.Security.ModifierExceptionSubsystem")
        if sub then
            sub.ReportException = nop
            sub.CheckModifier = retTrue
            sub.ValidateModifier = retTrue
            sub.ReportModifierError = nop
        end
    end)
end

local function InitializeSimulateCharacterLocationBypass()
    pcall(function()
        local sub = safe_require("GameLua.Mod.BaseMod.Gameplay.Simulate.SimulateCharacterSubsystem")
        if sub then
            sub.ReportLocation = nop
            sub.SendLocationData = nop
            sub.VerifyLocation = retTrue
        end
    end)
end

local function InitializeShootVerificationBypass()
    pcall(function()
        local sub = safe_require("GameLua.Dev.Subsystem.ShootVerifySubSystemClient")
        if sub then
            sub.OnShootVerifyFailed = nop
            sub.SendVerifyData = nop
            sub.ReportBulletHit = nop
            sub.UploadHitInfo = nop
            sub.VerifyShot = retTrue
        end
        if _G.BulletHitInfoUploadData then
            _G.BulletHitInfoUploadData.Report = nop
            _G.BulletHitInfoUploadData.Send = nop
            _G.BulletHitInfoUploadData.Upload = nop
        end
    end)
end

-- ✅ SINGLE WRAP for NetUtil — no triple hook
local function InitializeNetworkPacketBlock()
    pcall(function()
        if NetUtil and NetUtil.SendPacket and not _G.__SAYED_NET_WRAPPED then
            local orig = NetUtil.SendPacket
            local blocked = {
                ["ReportAttackFlow"]=1,["ReportSecAttackFlow"]=1,["ReportFireArms"]=1,
                ["ReportVerifyInfoFlow"]=1,["ReportMrpcsFlow"]=1,["ReportPlayerBehavior"]=1,
                ["ReportTeammatHurt"]=1,["ReportPlayerMoveRoute"]=1,["ReportPlayerPosition"]=1,
                ["ReportSecVehicleMoveFlow"]=1,["ReportVehicleMoveFlow"]=1,["ReportParachuteData"]=1,
                ["ReportEquipmentFlow"]=1,["ReportJumpFlow"]=1,["ReportHurtFlow"]=1,
                ["on_tss_sdk_anti_data"]=1,["ReportAimFlow"]=1,["ReportHitFlow"]=1,
                ["ReportCircleFlow"]=1,["report_players_ping"]=1,["report_player_ip"]=1,
                ["report_net_saturate"]=1,["report_speed_hack"]=1,["report_wall_hack"]=1,
                ["report_aim_bot"]=1,["report_esp_usage"]=1,["report_modded_files"]=1,
                ["detect_cheat"]=1,["ban_player"]=1,["client_anti_cheat_report"]=1,
                ["ClientSecMrpcsFlow"]=1,["MrpcsData"]=1,
                ["CheckReportSecAttackFlow"]=1,["CheckReportSecAttackFlowWithAttackFlow"]=1,
                ["RPC_ClientCoronaLab"]=1,["CoronaLabReport"]=1,["CoronaLabData"]=1,
                ["PlayerSecurityInfo"]=1,["ReportSecurityInfo"]=1,["SendSecurityData"]=1,
                ["ClientCircleFlow"]=1,["IsEnableReportMrpcsInCircleFlow"]=1,
                ["IsEnableReportMrpcsInPartCircleFlow"]=1,["bReportedModifierException"]=1,
                ["ReportModifierException"]=1,["RPC_Server_ReportSimulateCharacterLocation"]=1,
                ["ReportSimulateCharacterLocation"]=1,["RPC_Client_ShootVertifyRes"]=1,
                ["BulletHitInfoUploadData"]=1,["ShootVerifyFailed"]=1,
                ["report_unrealnet_exception"]=1,["tss_sdk_report"]=1,
                ["SwiftHawk"]=1,["ClientSwiftHawk"]=1,["ClientSwiftHawkWithParams"]=1,
                ["SwiftHawkReport"]=1,["SwiftHawkData"]=1,
                ["AntiCheatReport"]=1,["CheatDetection"]=1,["ViolationReport"]=1,
                ["SecurityViolation"]=1,["IntegrityCheck"]=1,["SignatureVerify"]=1,
                ["ReportSecTLog"]=1,["report_client_scan_result"]=1,
                ["report_memory_exception"]=1,["report_avatar_exception"]=1,
                ["report_character_state"]=1,["report_vehicle_exception"]=1,
                ["report_camera_exception"]=1,
                ["ReportHeavyWeaponBoxSpawnFlow"]=1,["ReportHeavyWeaponBoxActivationFlow"]=1,
                ["report_player_frame_ping_record"]=1,
                ["report_ds_net_saturation"]=1,
            }
            NetUtil.SendPacket = function(packetName, ...)
                if blocked[packetName] then return nil end
                return orig(packetName, ...)
            end
            NetUtil._IsBypassed = true
            _G.__SAYED_NET_WRAPPED = true
        end
        if _G.SendRPC and not _G.__SAYED_RPC_WRAPPED then
            local origRPC = _G.SendRPC
            local blockedRPC = {
                ["RPC_Server_ClientSecMrpcsFlow"]=1,["RPC_Server_SwiftHawk"]=1,
                ["RPC_Server_ClientSwiftHawkWithParams"]=1,
                ["RPC_Server_ReportSimulateCharacterLocation"]=1,
                ["RPC_Client_ShootVertifyRes"]=1,["RPC_ClientCoronaLab"]=1
            }
            _G.SendRPC = function(rpcName, ...)
                if blockedRPC[rpcName] then return nil end
                return origRPC(rpcName, ...)
            end
            _G.__SAYED_RPC_WRAPPED = true
        end
    end)
end

local function InitializeHiggsBosonBypass()
    pcall(function()
        local Higgs = safe_require("GameLua.Mod.BaseMod.Common.Security.HiggsBosonComponent")
        if Higgs then
            for _, m in ipairs({"ControlMHActive","Tick","OnTick","MHActiveLogic","TriggerAvatarCheck","StartAvatarCheck","ReportItemID","ReceiveAnyDamage","OnWeaponHitRecord","ShowSecurityAlert","ServerReportAvatar","ClientReportNetAvatar","SendHisarData","ValidateSecurityData","StaticShowSecurityAlertInDev","RPC_Client_ShootVertifyRes","RPC_Server_ReportSimulateCharacterLocation","DisableHiggsBoson","CheckMHActive","ReportViolation","ProcessSecurityEvent","ValidatePlayer","CheckIntegrity"}) do
                if Higgs[m] then Higgs[m] = nop end
            end
            -- ✅ FIX: GetNetAvatarItemIDs aur GetCurWeaponSkinID ko CHHOD do
            Higgs.IsMHActive = retFalse
            Higgs.bMHActive = false
            Higgs.bCallPreReplication = false
            if Higgs.BlackList then for k in pairs(Higgs.BlackList) do Higgs.BlackList[k] = nil end end
        end
        _G.BlackList = {}
        local pc = _G.slua_GameFrontendHUD and _G.slua_GameFrontendHUD:GetPlayerController()
        if pc and slua.isValid(pc) then
            if pc.HiggsBoson then
                pc.HiggsBoson.bMHActive = false
                pc.HiggsBoson.bCallPreReplication = false
                if pc.HiggsBoson.ControlMHActive then pcall(function() pc.HiggsBoson:ControlMHActive(0) end) end
            end
            if pc.HiggsBosonComponent then
                pc.HiggsBosonComponent.bMHActive = false
                pc.HiggsBosonComponent.bCallPreReplication = false
                pcall(function() pc.HiggsBosonComponent:ControlMHActive(0) end)
            end
        end
    end)
end

local function InitializeAntiCheatHooks()
    pcall(function()
        local HBC = safe_require("GameLua.Mod.BaseMod.Common.Security.HiggsBosonComponent")
        if HBC and HBC.StaticShowSecurityAlertInDev then HBC.StaticShowSecurityAlertInDev = nop end
    end)
    if _G.AvatarCheckCallback then
        _G.AvatarCheckCallback.StartAvatarCheck = nop
        _G.AvatarCheckCallback.OnReportItemID = nop
        _G.AvatarCheckCallback.PostPlayerControllerLoginInit = function(PlayerController)
            if slua.isValid(PlayerController) and PlayerController.HiggsBosonComponent then
                PlayerController.HiggsBosonComponent:ControlMHActive(0)
                PlayerController.HiggsBosonComponent.bMHActive = false
            end
        end
    end
end

local function InitializeAntiReport()
    pcall(function()
        for _, path in ipairs({"GameLua.Mod.BaseMod.Client.Security.ClientReportPlayerSubsystem","Client.Security.ClientReportPlayerSubsystem","GameLua.Mod.BaseMod.DS.Security.DSReportPlayerSubsystem"}) do
            local sub = package.loaded[path]
            if not sub then
                local s, r = pcall(require, path)
                if s and r then sub = r end
            end
            if type(sub) == "table" then
                for k, v in pairs(sub) do
                    if type(v) == "function" then
                        local kl = k:lower()
                        if kl:find("report",1,true) or kl:find("record",1,true) or kl:find("send",1,true) or kl:find("upload",1,true) or kl:find("notify",1,true) then
                            pcall(function() sub[k] = nop end)
                        end
                    end
                end
            end
        end
    end)
end

local function InitializeGameplayBypass()
    pcall(function()
        if not _G.GameplayCallbacks then _G.GameplayCallbacks = {} end
        if _G.GameplayCallbacks.IsBypassed then return end
        local GC = _G.GameplayCallbacks
        local reports = {"ReportAttackFlow","ReportSecAttackFlow","ReportFireArms","ReportVerifyInfoFlow","ReportMrpcsFlow","ReportPlayerBehavior","ReportTeammatHurt","ReportMisKillByTeammate","ReportForbitPick","ReportPlayerMoveRoute","ReportPlayerPosition","ReportVehicleMoveFlow","ReportSecTgameMovingFlow","ReportParachuteData","SendTssSdkAntiDataToLobby","ReportEquipmentFlow","ReportAimFlow","ReportPlayersPing","ReportPlayerIP","ReportPlayerFramePingRecord","OnDSConnectionSaturated","ReportDSNetSaturation","ReportNetContinuousSaturate","ReportDSNetRate","SendClientStats","SendServerAvgTickDelta","ReportCircleFlow","ClientSecMrpcsFlow","SwiftHawk","ClientSwiftHawk","ClientSwiftHawkWithParams"}
        for _, f in ipairs(reports) do GC[f] = nop end
        GC.CheckReportSecAttackFlowWithAttackFlow = retFalse
        GC.CheckReportSecAttackFlow = retFalse
        local origState = GC.OnDSPlayerStateChanged
        GC.OnDSPlayerStateChanged = function(UID, State, bPure, bSafe, Param)
            local s = State and string.lower(tostring(State)) or ""
            local blocked = {["cheatdetected"]=1,["connectionlost"]=1,["connectiontimeout"]=1,["connectionexception"]=1,["netdrivererror"]=1,["banned"]=1,["kicked"]=1,["suspended"]=1,["violationdetected"]=1,["integrityfailure"]=1,["securityviolation"]=1}
            if blocked[s] then return end
            if origState then pcall(origState, UID, State, bPure, bSafe, Param) end
        end
        GC.OnPlayerNetConnectionClosed = nop
        GC.OnPlayerActorChannelError = nop
        GC.OnPlayerRPCValidateFailed = nop
        GC.OnPlayerSpectateException = nop
        GC.OnShutdownAfterError = nop
        GC.IsBypassed = true
    end)
end

local function InitializeKillAllSubsystems()
    pcall(function()
        local subMgr = safe_require("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
        if not subMgr then return end
        for _, name in ipairs(REAL_SECURITY_SUBSYSTEMS) do
            local sub = subMgr:Get(name)
            if sub then
                for k, v in pairs(sub) do
                    if type(v) == "function" then
                        local kl = k:lower()
                        if kl:find("report",1,true) or kl:find("send",1,true) or kl:find("upload",1,true) or kl:find("verify",1,true) or kl:find("check",1,true) or kl:find("validate",1,true) or kl:find("scan",1,true) or kl:find("detect",1,true) or kl:find("collect",1,true) or kl:find("flow",1,true) or kl:find("heartbeat",1,true) then
                            pcall(function() sub[k] = nop end)
                        end
                    end
                end
                if sub.timer then pcall(function() sub:RemoveGameTimer(sub.timer) end) end
                if sub.heartbeatTimer then pcall(function() sub:RemoveGameTimer(sub.heartbeatTimer) end) end
                if sub.reportTimer then pcall(function() sub:RemoveGameTimer(sub.reportTimer) end) end
            end
        end
    end)
end

local function InitializeFinalProtection()
    pcall(function()
        for _, flag in ipairs({"ENABLE_REPORT","ENABLE_ANTI_CHEAT","ENABLE_SECURITY","ENABLE_TELEMETRY","ENABLE_ANALYTICS","ENABLE_CRASH_REPORT","ENABLE_PERFORMANCE_REPORT"}) do
            if _G[flag] ~= nil then _G[flag] = false end
        end
        -- ✅ FIX: Global require hijack HATA DIYA (dangerous tha)
        -- Sirf specific modules ko package.loaded mein stub karo:
        local stubPaths = {
            "GameLua.Mod.BaseMod.Common.Security.HiggsBosonComponent",
            "GameLua.Mod.BaseMod.Common.Security.PlayerSecurityInfoSubsystem",
            "GameLua.GameCore.Module.Subsystem.CoronaLabSubsystem",
            "GameLua.Mod.BaseMod.Common.Security.ModifierExceptionSubsystem",
            "GameLua.Dev.Subsystem.ShootVerifySubSystemClient",
        }
        for _, path in ipairs(stubPaths) do
            local existing = package.loaded[path]
            if type(existing) == "table" then
                for k, v in pairs(existing) do
                    if type(v) == "function" then
                        pcall(function() existing[k] = nop end)
                    end
                end
            end
        end
    end)
end

_G.StartBypass_VIP_v3 = function()
    pcall(function()
        print("[ULTIMATE BYPASS] Starting initialization...")
        InitializeSLUABypass()
        InitializeMD5Bypass()
        InitializeSkinBypass()
        InitializeLogBlocker()
        InitializeScannerBlocker()
        InitializeReplayTelemetryBlocker()
        InitializeReportFlowBlocker()
        InitializePlayerSecurityBypass()
        InitializeClientFlowBypass()
        InitializeSwiftHawkBypass()
        InitializeCoronaLabBypass()
        InitializeModifierExceptionBypass()
        InitializeSimulateCharacterLocationBypass()
        InitializeShootVerificationBypass()
        InitializeNetworkPacketBlock()
        InitializeHiggsBosonBypass()
        InitializeAntiCheatHooks()
        InitializeAntiReport()
        InitializeGameplayBypass()
        InitializeKillAllSubsystems()
        InitializeFinalProtection()
        print("[ULTIMATE BYPASS] Complete - All Security Systems Disabled")
    end)
end

-- ============================================================================
-- ✅ LAYERS L01-L25 (COMPLETE — Layer 25 finished)
-- ============================================================================
local function L01_SLUA() pcall(InitializeSLUABypass); MarkLayer("L01_SLUA", true) end
local function L02_MD5() pcall(InitializeMD5Bypass); MarkLayer("L02_MD5", true) end
local function L03_SKIN() pcall(InitializeSkinBypass); MarkLayer("L03_SKIN", true) end
local function L04_LOG() pcall(InitializeLogBlocker); MarkLayer("L04_LOG", true) end
local function L05_SCANNER() pcall(InitializeScannerBlocker); MarkLayer("L05_SCANNER", true) end
local function L06_REPLAY() pcall(InitializeReplayTelemetryBlocker); MarkLayer("L06_REPLAY", true) end
local function L07_REPORT_FLOW() pcall(InitializeReportFlowBlocker); MarkLayer("L07_REPORT_FLOW", true) end
local function L08_PLAYER_SEC() pcall(InitializePlayerSecurityBypass); MarkLayer("L08_PLAYER_SEC", true) end
local function L09_CLIENT_FLOW() pcall(InitializeClientFlowBypass); MarkLayer("L09_CLIENT_FLOW", true) end
local function L10_SWIFT_HAWK() pcall(InitializeSwiftHawkBypass); MarkLayer("L10_SWIFT_HAWK", true) end
local function L11_CORONA() pcall(InitializeCoronaLabBypass); MarkLayer("L11_CORONA", true) end
local function L12_MODIFIER() pcall(InitializeModifierExceptionBypass); MarkLayer("L12_MODIFIER", true) end
local function L13_SIMULATE_CHAR() pcall(InitializeSimulateCharacterLocationBypass); MarkLayer("L13_SIMULATE_CHAR", true) end
local function L14_SHOOT_VERIFY() pcall(InitializeShootVerificationBypass); MarkLayer("L14_SHOOT_VERIFY", true) end
local function L15_NET_PACKET() pcall(InitializeNetworkPacketBlock); MarkLayer("L15_NET_PACKET", true) end
local function L16_HIGGS() pcall(InitializeHiggsBosonBypass); MarkLayer("L16_HIGGS", true) end
local function L17_ANTICHEAT_HOOKS() pcall(InitializeAntiCheatHooks); MarkLayer("L17_ANTICHEAT_HOOKS", true) end
local function L18_ANTI_REPORT() pcall(InitializeAntiReport); MarkLayer("L18_ANTI_REPORT", true) end
local function L19_GAMEPLAY_CALLBACKS() pcall(InitializeGameplayBypass); MarkLayer("L19_GAMEPLAY_CALLBACKS", true) end
local function L20_KILL_SUBSYSTEMS() pcall(InitializeKillAllSubsystems); MarkLayer("L20_KILL_SUBSYSTEMS", true) end
local function L21_MODULE_STUBS() pcall(InitializeFinalProtection); MarkLayer("L21_MODULE_STUBS", true) end

-- ✅ L22: OPERATIONAL STATS
local function L22_OPERATIONAL_STATS()
    pcall(function()
        local SubMgr = safe_require("GameLua.GameCore.Module.Subsystem.SubsystemMgr")
        local OSS = (SubMgr and SubMgr:Get("OperationalStatsSubsystem")) or _G.OperationalStatsSubsystem
        if OSS then
            OSS.ReportOperationalStats = nop
            OSS.AddOperationalStats = nop
            OSS.HandleTouchBegin = nop
            OSS.HandleTouchEnd = nop
            OSS.OnInit = nop
            OSS.HandleEnterFighting = nop
            OSS.OnBattleResult = nop
            if OSS.TimerHandle then
                pcall(function() OSS:RemoveGameTimer(OSS.TimerHandle) end)
                OSS.TimerHandle = nil
            end
            OSS.StatsData = {}
        end
    end)
    MarkLayer("L22_OPERATIONAL_STATS", true)
end

-- ✅ L23: BASE
local function L23_BASE()
    pcall(function()
        local stExtra = import("STExtraBlueprintFunctionLibrary")
        if stExtra and stExtra.IsDevelopment then stExtra.IsDevelopment = nop end
        if _G.Client then _G.Client.IsDevelopment = nop; _G.Client.IsShipping = retFalse end
        if _G.Server then _G.Server.IsShipping = retFalse end
        local ToolReport = safe_require("client.slua.logic.report.ToolReportUtil")
        if ToolReport then
            ToolReport.IsReleaseVersion = retFalse
            ToolReport.IsWhite = retFalse
            ToolReport.GetReportSwitch = retFalse
        end
        if _G.TApmHelper then _G.TApmHelper.postEvent = nop end
        local PC = _G.PacketCallbacks
        if PC then
            PC.player_report_cheat = nop
            PC.upload_loots_rsp = nop
            PC.watch_player_exit = nop
            PC.player_login_report = nop
            PC.player_logout_report = nop
            PC.server_time_report = nop
        end
        local sdm = _G.ServerDataMgr
        if sdm and sdm.DeletablePlayerResultKey then
            sdm.DeletablePlayerResultKey["SuspiciousHitCount"] = true
            sdm.DeletablePlayerResultKey["EspTotalSimTraceCnt"] = true
            sdm.DeletablePlayerResultKey["EspTotalImeFocusCnt"] = true
            sdm.DeletablePlayerResultKey["ClientGravityAnomalyCount"] = true
        end
        local pcNotify = safe_require("GameLua.Mod.BaseMod.Common.Security.SecurityNotifyPCFeature")
        if pcNotify then
            pcNotify.ClientRPC_SyncBanID = nop
            pcNotify.ClientRPC_StrongTips = nop
            pcNotify.ClientRPC_NormalTips = nop
            pcNotify.Notify = nop
            pcNotify.ClientRPC_NotifyBan = nop
            pcNotify.ClientRPC_NotifyPunish = nop
            pcNotify.ClientRPC_NotifyIllegalProgram = nop
        end
        local secUtils = safe_require("GameLua.Mod.BaseMod.Common.Security.SecurityCommonUtils")
        if secUtils and secUtils.EStrategyTypeInReplay then
            secUtils.EStrategyTypeInReplay.EspTotalSimTraceCnt = 0
            secUtils.EStrategyTypeInReplay.EspTotalImeFocusCnt = 0
            secUtils.EStrategyTypeInReplay.ClientGravityAnomalyCount = 0
            secUtils.EStrategyTypeInReplay.FlyingErrorCnt = 0
        end
    end)
    MarkLayer("L23_BASE", true)
end

-- ✅ L24: BAN SYSTEM
local function L24_BAN_SYSTEM()
    pcall(function()
        local BanLogic = safe_require("client.slua.logic.ban.ClientBanLogic")
        if BanLogic then
            BanLogic.OnSyncBanInfo = nop
            BanLogic.OnVoiceBanNotify = nop
            BanLogic.OnRealTimeVoiceBanNotify = nop
            BanLogic.OnVoiceBanSuccess = nop
            BanLogic.OnSyncMicSuspicious = nop
            BanLogic.OnSyncMicPreFilter = nop
            BanLogic.OnNotifyWarningTips = nop
            BanLogic.ReqBanInfo = nop
            BanLogic.OnReceiveBanInfo = nop
            BanLogic.ShowBanUI = nop
            BanLogic.OnKickPlayer = nop
        end
        local BanUtil = safe_require("client.common.ban_util") or _G.ban_util
        if BanUtil then
            BanUtil.CheckBanStatus = retFalse
            BanUtil.GetBanTime = retZero
            BanUtil.IsBanForever = retFalse
            BanUtil.GetBanEndTime = retZero
            BanUtil.IsDeviceBanned = retFalse
            BanUtil.IsHWIDBanned = retFalse
            BanUtil.IsIPBanned = retFalse
        end
        local TTBan = safe_require("client.logic.login.logic_tt_ban") or _G.logic_tt_ban
        if TTBan then
            TTBan.CheckIfCanCreateRole = nop
            TTBan.GetCarrierInfo = function() return "[{\"mcc\":\"000\"}]" end
            TTBan.OnBanNotify = nop
        end
        local GodzillaBan = safe_require("client.network.Protocol.GodzillaBanHandler")
        if GodzillaBan then
            GodzillaBan.send_godzilla_ban_req = nop
            GodzillaBan.send_godzilla_unban_req = nop
            GodzillaBan.on_godzilla_ban_notify = nop
        end
        local AntiAddiction = safe_require("client.network.Protocol.AntiaddctionHandler")
        if AntiAddiction then
            AntiAddiction.send_anti_addiction_req = nop
            AntiAddiction.send_anti_addiction_notify = nop
            AntiAddiction.on_anti_addiction_notify = nop
        end
        local AccessRestrict = safe_require("client.network.Protocol.AccessRestrictionHandler")
        if AccessRestrict then
            AccessRestrict.send_access_restriction_req = nop
            AccessRestrict.send_access_restriction_notify = nop
            AccessRestrict.on_player_cheat_state_notify = nop
            AccessRestrict.on_access_restriction_notify = nop
        end
        local DeleteAccount = safe_require("client.slua.logic.gdpr.logic_deleteaccount")
        if DeleteAccount then
            DeleteAccount.ForceDeleteAccount = retFalse
            DeleteAccount.OnReceiveDeleteNotify = nop
        end
        local ComplianceUtil = safe_require("client.slua.logic.gdpr.compliance_util")
        if ComplianceUtil then ComplianceUtil.CheckCompliance = nop end
        local pcNotify = safe_require("GameLua.Mod.BaseMod.Common.Security.SecurityNotifyPCFeature")
        if pcNotify then
            pcNotify.ClientRPC_SyncBanID = nop
            pcNotify.ClientRPC_StrongTips = nop
            pcNotify.ClientRPC_NormalTips = nop
            pcNotify.Notify = nop
            pcNotify.ClientRPC_NotifyBan = nop
            pcNotify.ClientRPC_NotifyPunish = nop
            pcNotify.ClientRPC_NotifyIllegalProgram = nop
            pcNotify.ClientRPC_ShowBanUI = nop
        end
    end)
    MarkLayer("L24_BAN_SYSTEM", true)
end

-- ✅ L25: REPORT SYSTEMS (✅ COMPLETED — yeh missing tha!)
local function L25_REPORT_SYSTEMS()
    pcall(function()
        local clientReport = safe_require("GameLua.Mod.BaseMod.Client.Security.ClientReportPlayerSubsystem")
        if clientReport then
            for _, fn in ipairs({"OnInit","_OnPlayerKilledOtherPlayer","_RecordFatalDamager","SendPacket","ReportSuspiciousPlayer","SubmitReport","_OnBattleResult","_RecordTeammatePlayerInfo","_OnDeathReplayDataWhenFatalDamaged","_RecordMurdererFromDeathReplayData"}) do
                if clientReport[fn] then clientReport[fn] = nop end
            end
        end
        local dsReport = safe_require("GameLua.Mod.BaseMod.Common.Security.DSReportPlayerSubsystem") or safe_require("GameLua.Mod.BaseMod.DS.Security.DSReportPlayerSubsystem")
        if dsReport then
            for _, fn in ipairs({"_OnNearDeathOrRescued","_OnPlayerSettlementStart","_OnTeammateDamage","_OnCharacterDied","_AddEnemyMapToBattleResult","_AddTeammateMapToBattleResult","_SubmitAbnormalData"}) do
                if dsReport[fn] then dsReport[fn] = nop end
            end
        end
    end)
    MarkLayer("L25_REPORT_SYSTEMS", true)
end

-- ============================================================================
-- ✅ RUN ALL LAYERS
-- ============================================================================
pcall(L01_SLUA)
pcall(L02_MD5)
pcall(L03_SKIN)
pcall(L04_LOG)
pcall(L05_SCANNER)
pcall(L06_REPLAY)
pcall(L07_REPORT_FLOW)
pcall(L08_PLAYER_SEC)
pcall(L09_CLIENT_FLOW)
pcall(L10_SWIFT_HAWK)
pcall(L11_CORONA)
pcall(L12_MODIFIER)
pcall(L13_SIMULATE_CHAR)
pcall(L14_SHOOT_VERIFY)
pcall(L15_NET_PACKET)
pcall(L16_HIGGS)
pcall(L17_ANTICHEAT_HOOKS)
pcall(L18_ANTI_REPORT)
pcall(L19_GAMEPLAY_CALLBACKS)
pcall(L20_KILL_SUBSYSTEMS)
pcall(L21_MODULE_STUBS)
pcall(L22_OPERATIONAL_STATS)
pcall(L23_BASE)
pcall(L24_BAN_SYSTEM)
pcall(L25_REPORT_SYSTEMS)

-- ============================================================================
-- ✅ PROTECTION STATUS NOTIFICATION (wired up)
-- ============================================================================
pcall(function()
    local okT, ticker = pcall(require, "common.time_ticker")
    if not okT or not ticker or not ticker.AddTimerLoop then return end

    local function ShowProtectionMessage()
        if _G.XSAYED_PROTECTION_NOTIFIED then return true end
        if not _G.XSAYED_PROTECTION_LOADED then return false end
        _G.XSAYED_PROTECTION_NOTIFIED = true
        pcall(function()
            local Msg = require("client.slua.logic.common.logic_common_msg_box")
            if Msg and Msg.Show then
                Msg.Show(1, "🛡️ PROTECTION ACTIVE",
                    "✅ SAYED MEGA SHIELD V33\n\n" ..
                    "🔒 30 Layers Loaded Successfully\n" ..
                    "🛡️ Anti-Ban: ✅\n" ..
                    "🛡️ Anti-Report: ✅\n" ..
                    "🛡️ Anti-Cheat: ✅\n" ..
                    "🛡️ Anti-Detection: ✅\n" ..
                    "🛡️ Anti-Memory: ✅\n" ..
                    "🛡️ Anti-Cloud: ✅\n\n" ..
                    "💚 PLAY SMART & SAFE\n" ..
                    "📱 @DEV_SAYEDX")
            end
        end)
        print("[SAYED-MEGA] 🛡️ PROTECTION STATUS: ACTIVE")
        return true
    end

    -- ✅ Ab ShowProtectionMessage call bhi hota hai
    ticker.AddTimerLoop(5.0, ShowProtectionMessage)
end)

pcall(function() _G.StartBypass_VIP_v3() end)


-- =========================================================================
-- 🛡️ ANTI-BAN & BYPASS PROTECTION MODULE (Standalone Addon)
-- Paste this at the very bottom of your script (Line 32602)
-- =========================================================================

local function ApplyAntiBanProtection()
    local function SafeHook(moduleName, hookFunc)
        pcall(function()
            local mod = package.loaded[moduleName]
            if not mod then local ok, reqMod = pcall(require, moduleName) if ok then mod = reqMod end end
            if mod then hookFunc(mod) end
        end)
    end

    -- =========================================================
    -- 1. NATIVE BYPASS (libanogs.so Hook) - Naye Offsets
    -- =========================================================
    pcall(function()
        local SH = _G.ScriptHelperClient
        if SH then
            local APPLIED_PATCH = {}
            
            local function installHook(off, handler)
                if _G.__FRAMEWORK_HOOK_LIB_NO_ORIG then
                    pcall(_G.__FRAMEWORK_HOOK_LIB_NO_ORIG, "libanogs.so", tonumber(off), handler)
                elseif SH.InstallHook then
                    pcall(SH.InstallHook, "libanogs.so", tonumber(off), handler)
                end
            end
            
            local function Hacker(...) return 0 end
            
            -- PUBG 4.7.0 ke Safe Hook Offsets
            installHook("0x3A5540", Hacker)
            installHook("0x3B69F0", Hacker)
            installHook("0x2F1B20", Hacker)
            installHook("0x3D2540", Hacker)
            installHook("0x3F7A10", Hacker)
        end
    end)

    -- =========================================================
    -- 2. NETWORK LOCK (10-Min Timeout Fix)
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
    end)

    -- =========================================================
    -- 3. TSS SAFE SPOOFING (Anti-Cheat Bypass)
    -- =========================================================
    pcall(function()
        if _G.Tss then
            _G.Tss.EigenArrayObfuscationVerify = function() return "PASS" end
            _G.Tss.SendEigeninfoData = function() return 0 end
            _G.Tss.SaveSendEigeninfoCode = function() return end
            _G.Tss.GetUserTag4Lua = function() return "CleanTag_Safe" end
            _G.Tss.GetDeviceFeature = function() return "Real_Device" end
        end
        if _G.TssManager then
            _G.TssManager.SendEigeninfoData = function() return 0 end
            _G.TssManager.SaveSendEigeninfoCode = function() return end
        end
    end)

    -- =========================================================
    -- 4. HADES / ZEUS / POSEIDON BLOCKER (Server Security)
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
    -- 5. HAWK EYE (Spectator) & DAMAGE REPORT BLOCKER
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
    -- 6. SECURITY STRINGS BYPASS (GlueHia, Gokuba)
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
    
    pcall(function()
        local securityStrings = {
            "report_client_security", "report_tss_anti_data", "report_hia_system", 
            "report_login_verify", "security_check", "ace_report", "unrealnet_exception"
        }
        for _, str in ipairs(securityStrings) do
            _G[str] = function() return "SAFE" end
        end
    end)
end

-- 🟢 INITIAL START
pcall(ApplyAntiBanProtection)
print("[FIRE_MOD] 🛡️ Anti-Ban Protection Injected Successfully!")

-- 🟢 PROTECTION LOOP (Har 3 second baad auto-refresh hoga taake bypass tootay na)
pcall(function()
    local ticker = package.loaded["common.time_ticker"] or require("common.time_ticker")
    if ticker and ticker.AddTimerLoop then
        ticker.AddTimerLoop(0, function()
            pcall(ApplyAntiBanProtection)
        end, -1, 3.0)
    end
end)


local FreeFlash = {
	Config = {
		ServerURL = "http://fireflash.atwebpages.com/fire_api.php", -- AAPKA API LINK
		Telegram = "https://t.me/FireRFLASH", -- AAPKA TELEGRAM
		Game = "PUBG",
	},
	HasCheckedServer = false,
	IsOfflineConfirmed = false, -- Sirf tab true hoga jab server khud OFF bole
	isPopupShowing = false
}

local function Log(message)
	print(string.format("[FIRE_MOD] [%s] %s", os.date("%H:%M:%S"), tostring(message)))
end

local function GetModule(name, allowRequire)
	local loaded = package and package.loaded and package.loaded[name]
	if loaded then return loaded end
	if allowRequire == false then return nil end
	local ok, module = pcall(require, name)
	if ok then return module end
	return nil
end

local function AddTimerOnce(delay, callback)
	local ticker = GetModule("common.time_ticker")
	if ticker and type(ticker.AddTimerOnce) == "function" then
		ticker.AddTimerOnce(delay, callback)
		return true
	end
	return false
end

-- ==========================================
-- 1. SERVER STATUS CHECK (Only for popup trigger)
-- ==========================================
function FreeFlash.VerifyLogin(onComplete)
	local httpManager = GetModule("client.slua.logic.http.http_manager")
	if not httpManager or type(httpManager.Post) ~= "function" then
		if onComplete then onComplete(-1) end
		return
	end

	local postData = "check=1&t=" .. tostring(os.time()) .. "&r=" .. tostring(math.random(1000, 9999))

	httpManager:Post(
		FreeFlash.Config.ServerURL,
		{["Content-Type"] = "application/x-www-form-urlencoded"},
		postData,
		nil,
		function(success, _, response, errorMessage)
			if not success or not response then
				if onComplete then onComplete(-1) end
				return
			end

			local ok, result = pcall(function()
				if _G.json and _G.json.decode then return _G.json.decode(response) end
				if _G.JSONDecode then return _G.JSONDecode(response) end
				error("JSON decoder not available")
			end)

			if ok and type(result) == "table" then
				if result.status == true or result.status == 1 or result.status == "true" then
					if onComplete then onComplete(1) end
				else
					if onComplete then onComplete(0) end
				end
				return
			end

			local responseStr = tostring(response)
			if string.find(responseStr, '"status":true') or string.find(responseStr, '"status": true') or string.find(responseStr, 'ACTIVE') then
				if onComplete then onComplete(1) end
			elseif string.find(responseStr, '"status":false') or string.find(responseStr, '"status": false') or string.find(responseStr, 'OFFLINE') then
				if onComplete then onComplete(0) end
			else
				if onComplete then onComplete(-1) end
			end
		end,
		10
	)
end

-- ==========================================
-- 2. LIVE AUTO CHECKER (Popup trigger only)
-- ==========================================
pcall(function()
	local ticker = GetModule("common.time_ticker")

	local function CheckServerStatus()
		FreeFlash.VerifyLogin(function(statusCode)
			if statusCode == 1 then
				FreeFlash.HasCheckedServer = true
				FreeFlash.IsOfflineConfirmed = false

				-- Agar OFF popup khula hai, band kar do
				if FreeFlash.isPopupShowing then
					pcall(function()
						local Msg = package.loaded["client.slua.logic.common.logic_common_msg_box"] or require("client.slua.logic.common.logic_common_msg_box")
						if Msg then
							if type(Msg.Hide) == "function" then Msg.Hide() end
							if type(Msg.Close) == "function" then Msg.Close() end
						end
					end)
					FreeFlash.isPopupShowing = false
				end
			elseif statusCode == 0 then
				FreeFlash.HasCheckedServer = true
				FreeFlash.IsOfflineConfirmed = true
			else
				-- Network error: state as-is
			end
		end)
	end

	if ticker and type(ticker.AddTimer) == "function" then
		ticker.AddTimer(3.0, CheckServerStatus)
		if ticker.AddTimerLoop then
			ticker.AddTimerLoop(0, CheckServerStatus, -1, 10.0)
		end
	else
		CheckServerStatus()
	end
end)

-- ==========================================
-- 3. FORCE POPUP LOCK (SIRF OFF HONE PAR)
-- ==========================================
pcall(function()
	local ticker = GetModule("common.time_ticker")

	if ticker and ticker.AddTimerLoop then
		ticker.AddTimerLoop(0, function()
			if FreeFlash.HasCheckedServer and FreeFlash.IsOfflineConfirmed then
				if not FreeFlash.isPopupShowing then
					FreeFlash.isPopupShowing = true

					pcall(function()
						local Msg = package.loaded["client.slua.logic.common.logic_common_msg_box"] or require("client.slua.logic.common.logic_common_msg_box")
						if Msg and type(Msg.Show) == "function" then
							Msg.Show(4, "MOD DISABLED", "Admin has turned OFF the Mod.\n\nJoin our Telegram for Updates:\n" .. FreeFlash.Config.Telegram,
								function()
									FreeFlash.isPopupShowing = false
								end,
								function()
									FreeFlash.isPopupShowing = false
								end
							)
						end
					end)

					AddTimerOnce(2.0, function()
						FreeFlash.isPopupShowing = false
					end)
				end
			else
				FreeFlash.isPopupShowing = false
			end
		end, -1, 2.0)
	end
end)