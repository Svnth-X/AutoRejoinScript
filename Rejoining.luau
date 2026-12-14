-- Moondiety + Auto-Rejoin + Auto-Config (combined)
-- Run this file in Frost. It queues itself across teleports, loads Moondiety
-- once, applies the embedded config, then rejoins the same server every 40 min.
-- (Inner script stored below so the file can also be pasted/run from the editor.)
local __INNER = [====[
-- Moondiety + Auto-Rejoin + Auto-Config (combined)
--   1) queues itself with queue_on_teleport (queue cleared first, so exactly
--      one entry), so it re-runs after every rejoin
--   2) loads Moondiety once (skipped if already loaded - no stacking)
--   3) a watcher applies the embedded config as soon as Moondiety appears,
--      however long auth/teleport loading takes, and re-applies it if game
--      objects finish registering afterwards
--   4) before each teleport: purges Moondiety (Unload disconnects its tracked
--      connections and frees its Lua heap, drawings are cleared, orphaned UI
--      instances stranded in nil are destroyed, and the table reference is
--      dropped so the old VM state can finally be collected)
--   5) teleports back to the same server every 40 minutes (warns 5 min before)
--   6) Anti-AFK on Idled

local CONFIG_NAME = "autorejoin_config"
local REJOIN_EVERY = 40 * 60
local WARN_BEFORE = 5 * 60
local SELF_FILE = "MoondietyAutoRejoin.luau"
local CONFIG_JSON = [==[{"CrosshairDotToggle":true,"AutoFarm":false,"ESPBoxToggle":true,"CharAntiAFK":true,"WalkspeedEnable_bind":"None","HighlightInnocent":true,"AutoThrowKnifeToggle":false,"AdvAimbotKey":"None","CleanCoinVisuals":true,"SmartHopQualityScoring":true,"CrosshairSizeSlider":10,"AvoidMurdererDist":35,"CustomClockTimeSlider":14,"FakeLagToggle":false,"AntiStabRepelToggle":false,"SendRoleWebhook":false,"TPWALKToggle":false,"CrosshairThicknessSlider":2,"AutoThrowVisibleOnly":true,"SilentAimFovSlider":280,"SmartHopNoRoundTimeout":120,"DualWieldGunsToggle":false,"TrollHeadSit":false,"GunAimbot":false,"WallHopBtn_bind":"None","RadioMuteOthers":false,"AutoSafezoneBagFull":false,"Gravity":196,"KillAll":false,"AdvFOVRadius":100,"HighlightHero_color":[255,215,0],"WallCheckToggle":false,"SmartHopMinHealthChecks":3,"SilentAimJumpCheck":true,"RadioSavedSongs":"Select Saved Song","CrosshairHideDefaultToggle":true,"AutoClaimBattlePassTiers":false,"LockCamera":false,"ShootGunManual_bind":"None","PrioritizeClusters":true,"ESPRainbowChams":false,"KillAuraSlider":10,"SpeedGlitchPower":2,"TrollStare":false,"ESPBoxFillOpacity":50,"InvisToggle_bind":"None","AdvSmoothness":1,"AutoPrestigeToggle":false,"NoclipToggle":false,"setting_ambience_color_color":[168,85,247],"DrawNames":true,"InvisToggle":false,"WallBangShootToggle":false,"AutoRejoinOnKick":false,"__island_position":{"y":0,"x":0.5,"xo":0,"yo":14},"AdvAimbot":true,"HighlightSheriff":true,"FlyToggle":false,"VisualSnowflakes":false,"AutoThrowMaxRange":150,"ShootOffset":0,"AntiAFK":true,"SmartHopAvoidVisited":true,"ClickTeleport_bind":"None","AutoExposeSheriff":false,"AutoGrabGunToggle":true,"AutoEmoteRoundEnd":false,"HighlightSheriff_color":[45,120,255],"CrosshairArmedOnlyToggle":false,"SkinChangerToggle":false,"SheriffAimbot":false,"SendCrateWebhook":false,"SpinbotSpeedSlider":30,"DrawCoinESP":true,"FilterSheriff":true,"DrawTracers":false,"FakeDead":false,"BoostFPS":false,"InfectAttackRangeSlider":20,"AutoWallHopToggle":false,"AutoCraftRecipeToggle":false,"DrawWeapon":false,"TimeOfDayPreset":"Night (Midnight 00:00)","ShaderSaturationSlider":35,"AutoShootVisOnly":false,"AntiTrapToggle":false,"AutoClaimFinalEventReward":false,"AdvAimbotFOV":false,"TrollBackpack":false,"JumpPowerEnable":false,"HighlightMurder":true,"CustomEmoteInput":"","Anim_AutoReapply":false,"FarmSpeedSlider":22,"SendRoundWebhook":false,"CloudFarmOptimization":false,"CustomCrosshairToggle":false,"RadioLocalLoop":false,"AutoHopBotServer":false,"SmartHopCooldown":60,"AutoClaimRewards":true,"FlySpeedSlider":50,"SilentFootstepsToggle":false,"VisualFogToggle":false,"NotifyGunToggle":true,"AutoShootZombiesToggle":false,"JumpPower":50,"ESPOffscreenArrows":true,"AutoRejoinPopulated":false,"AutoVoteBestCoinMaps":true,"__keybind_position":{"y":0.44999998807907107,"x":1,"xo":-238,"yo":-100},"FallingToggle":false,"BulletTracerDuration":1,"esp_device":true,"TriggerbotDelay":0.04,"InfiniteJumpToggle":false,"NoclipToggle_bind":"None","ESPMaxDist":2500,"FakeLagWait":5,"AutoCompleteEventQuests":false,"Walkspeed":25,"PreRoundSpawnSafety":true,"FakeLagDelay":4,"SpeedGlitchToggle":false,"AutoFarmV3":false,"SmartHopBlacklistMinutes":30,"AutoExposeMurderer":false,"AutoVoteCountSlider":15,"WallGlitchBtn_bind":"None","FOVEnable":false,"AvoidMurdererToggle":false,"CrosshairGapSlider":4,"InstaAutoGetGunToggle":true,"EmoteAnimSpeed":10,"ClickTPToggle":false,"DualWieldKnivesToggle":false,"VisualFogToggle_color":[190,200,220],"SmartHopFrozenTimerTimeout":45,"SurviveOnSafezoneToggle":false,"ClickTeleport":false,"HitboxSize":14,"StuckKnifeSkin":false,"FullBrightness":false,"BombJumpBtn_bind":"None","CharAntiFling":true,"Disable3DRendering":false,"ESPBoxFill":true,"AutoAvoidThreatFarm":false,"AutoOpenCrateDelay":2,"NotifyGunDropESP":true,"DrawDistance":false,"AutoOpenCrateToggle":false,"SendBagFullWebhook":false,"FilterMurderer":true,"HighlightInnocent_color":[45,255,100],"TrollOrbit":false,"SpinbotToggle":false,"BunnyHopToggle":false,"AntiVoidToggle":false,"FilterHero":true,"KnifeBehindWallsToggle":false,"ShaderContrastSlider":18,"SmartServerHop":false,"SpectateMode":false,"FlingSheriffOnRoundStart":false,"AutoFlingSelectedToggle":false,"SilentAimMaster":false,"RadioLocalVolume":50,"AutoResetBagFull":false,"StretchResolutionToggle":false,"AutoMapVoteToggle":true,"ESPChamsOutline":100,"hud_logo_toggle_size":40,"TPWALKSlider":1,"AirWalkToggle":false,"StretchResolutionScale":75,"ClearMapFogToggle":true,"RadioAudioId":"","CloudFarmOptChar":false,"MurderAimbot":false,"AutoPrestigeLevel":100,"WalkspeedEnable":true,"XRay":false,"BulletTracerToggle":false,"ESPHealthBar":true,"FakeDead_bind":"None","AutoWinBagFull":true,"AutoVoteMapPriority":["House 2","Hospital 3","Office 3","Mansion 2","Hotel 2","Bank 2","Police Station","Factory","Bio Lab","Research Facility","Workplace","Mil Base","Pier","Beach Resort","Manor","Farmhouse","Barn","Infection","Mineshaft 2","Vampire's Castle","Spaceship","Haunted House 2","Workshop","Log Cabin","Train Station","Ice Castle","Ski Lodge","Christmas in Italy","Ski Village","Yacht"],"SilentAimPrediction":true,"LockFOVToggle":true,"AutoInfectSurvivorsToggle":false,"BulletTracerToggle_color":[0,220,255],"UndergroundFarm":true,"AutoVotePanelToggle":true,"ESPArrowSize":32,"AutoPickGunFarm":true,"Flick180Btn_bind":"None","DrawTrapESP":false,"AutoFarmV2":true,"HighlightHero":true,"ESPTextSize":13,"AutoKillToggle":false,"FilterInnocent":true,"SmartHopMaxConsecutive":5,"AutoPrestigeConfirm":true,"TriggerbotFOV":55,"ShowAuraToggle":false,"DrawDroppedGun":true,"CrosshairSpinToggle":false,"AutoSalvageDuplicates":false,"esp_billboards":false,"ESPTracerThickness":1,"KnifeThrowSpeedSlider":96,"TriggerbotWallCheck":true,"KnifeDodgeToggle":false,"AutoBuyEventTiers":false,"AntiFling":true,"TrollDistractSpin":false,"WebhookLiveAlerts":true,"TriggerbotToggle":false,"ESPChamsFill":45,"__ui_position":{"y":0.5,"x":0.5,"xo":0,"yo":0},"HitboxExpander":false,"esp_distance":true,"AutoSyncToysToggle":false,"CinematicShadersToggle":false,"RadioSearchQuery":"","WebhookPeriodicReports":false,"BombJumpPower":62,"GravityEnable":false,"ESPHideDead":true,"ESPShowRoleTag":true,"BulletDodgeToggle":false,"FOV":70,"ShaderBloomSlider":65,"DiscordWebhookURL":"","AutoShootMur":false,"HighlightMurder_color":[255,45,45],"ThrowKnifeBtn_bind":"None","setting_ambience_color":false}]==]

local G = getgenv()
local gen = (G.__marc_gen or 0) + 1
G.__marc_gen = gen
local function alive()
    return G.__marc_gen == gen
end

local function queueSelf()
    if not queue_on_teleport then return end
    local src = nil
    if readfile then
        local ok, r = pcall(readfile, SELF_FILE)
        if ok and typeof(r) == "string" and #r > 100 then src = r end
    end
    if not src then src = G.__marc_source end
    if src then
        -- exactly one queued entry: without this, duplicates accumulate on
        -- every run/rejoin and executions supersede each other after teleport
        local ctq = clearteleportqueue or clear_teleport_queue
        if ctq then pcall(ctq) end
        pcall(queue_on_teleport, src)
    end
end
queueSelf()

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local player = Players.LocalPlayer

-- Anti-AFK (from Rejoining.luau)
if G.__marc_afk_conn then
    pcall(function() G.__marc_afk_conn:Disconnect() end)
end
G.__marc_afk_conn = player.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

-- Moondiety load + config apply. M is scoped inside this function (and the
-- watcher closure) so the long-lived rejoin loop below does not keep the
-- Moondiety table - and everything it references - alive forever.
local function startMoondiety()
    local M = G.Moondiety
    local function kickLoader()
        pcall(function()
            loadstring(game:HttpGet("https://moondiety.com/loader"))()
        end)
    end
    -- Cross-instance auth stagger. Instances cannot enumerate each other's
    -- processes from Luau, but they share this executor's workspace folder,
    -- so presence/auth claims are coordinated through slot files there:
    -- each instance heartbeat-writes slot_<UserId>.txt, and before kicking
    -- the loader it waits until no other live instance claimed auth in the
    -- last AUTH_GAP seconds. Without shared-workspace IPC (separate executor
    -- installs), falls back to a deterministic per-account delay.
    local SLOT_DIR = "MoondietyAutoRejoin"
    local AUTH_GAP = 60
    local myId = tostring(player.UserId)
    local myAuth = 0
    local function writeSlot()
        if not writefile then return end
        pcall(writefile, SLOT_DIR .. "/slot_" .. myId .. ".txt", "auth=" .. myAuth .. "\nbeat=" .. os.time())
    end
    local function readSlots()
        local res = {}
        if not listfiles then return res end
        local ok, files = pcall(listfiles, SLOT_DIR)
        if not ok or typeof(files) ~= "table" then return res end
        for _, f in ipairs(files) do
            local id = tostring(f):match("slot_(%d+)")
            if id and id ~= myId and readfile then
                local ok2, txt = pcall(readfile, f)
                if ok2 and typeof(txt) == "string" then
                    table.insert(res, {
                        id = id,
                        auth = tonumber(txt:match("auth=(%d+)")) or 0,
                        beat = tonumber(txt:match("beat=(%d+)")) or 0,
                    })
                end
            end
        end
        return res
    end
    local function staggerAuth()
        if not (writefile and readfile and listfiles) then
            local d = player.UserId % 300
            if d > 0 then
                print("[Combined] Staggering start by " .. d .. "s (per-account delay).")
                task.wait(d)
            end
            return
        end
        if makefolder then pcall(makefolder, SLOT_DIR) end
        local waitedTotal = 0
        local collisions = 0
        while alive() do
            local now = os.time()
            local conflictUntil = 0
            for _, s in ipairs(readSlots()) do
                if (now - s.beat) < 180 and s.auth > 0 and (now - s.auth) < AUTH_GAP then
                    conflictUntil = math.max(conflictUntil, s.auth + AUTH_GAP)
                end
            end
            if conflictUntil == 0 then
                myAuth = now
                writeSlot()
                task.wait(2)
                if not alive() then return end
                local lost = false
                local now2 = os.time()
                for _, s in ipairs(readSlots()) do
                    if (now2 - s.beat) < 180 and s.auth > 0 then
                        if s.auth == myAuth and s.id < myId then lost = true end
                        if s.auth < myAuth and (myAuth - s.auth) <= 3 then lost = true end
                    end
                end
                if not lost then
                    print("[Combined] Auth slot clear, loading Moondiety...")
                    return
                end
                myAuth = 0
                writeSlot()
                -- simultaneous execution penalty: collided claims wait extra
                collisions += 1
                local penalty = collisions * 15
                print("[Combined] Punished for simultaneous execution: +" .. penalty .. "s stagger penalty.")
                task.wait(penalty)
            end
            local waitSec = (conflictUntil > 0 and (conflictUntil - os.time())) or 5
            if waitSec <= 0 then waitSec = 5 end
            print("[Combined] Other instance authenticating - waiting " .. waitSec .. "s to stagger auth...")
            task.wait(math.min(waitSec, 10))
            waitedTotal += math.min(waitSec, 10)
            if waitedTotal > 900 then
                warn("[Combined] Auth stagger timed out, proceeding anyway.")
                myAuth = os.time()
                writeSlot()
                return
            end
        end
    end
    local authBusy = false
    local function kickStaggered()
        if authBusy then return end
        authBusy = true
        task.spawn(function()
            local ok = pcall(staggerAuth)
            authBusy = false
            if ok and alive() then kickLoader() end
        end)
    end
    -- presence heartbeat for other instances' stagger checks
    task.spawn(function()
        while alive() do
            writeSlot()
            task.wait(30)
        end
    end)

    if not M or M.Unloading then
        print("[Combined] Loading Moondiety (staggered)...")
        kickStaggered()
    end

    local function objectCount()
        local n = 0
        for _ in pairs((M and M.Objects) or {}) do n += 1 end
        return n
    end

    local function applyConfig(tag)
        if not M then return false end
        local folder = nil
        local ok1, v1 = pcall(function() return M.GetConfigFolder() end)
        if ok1 and typeof(v1) == "string" and v1 ~= "" then folder = v1 end
        if not folder then
            local ok2, v2 = pcall(function() return M:GetConfigFolder() end)
            if ok2 and typeof(v2) == "string" and v2 ~= "" then folder = v2 end
        end
        if not folder then
            warn("[Combined] GetConfigFolder failed")
            return false
        end
        if makefolder then pcall(makefolder, folder) end
        if writefile then
            pcall(writefile, folder .. "/" .. CONFIG_NAME .. ".json", CONFIG_JSON)
        end
        local ok3, err3 = pcall(function() return M:LoadConfig(CONFIG_NAME) end)
        if ok3 then
            print("[Combined] Config applied (" .. tag .. "): " .. CONFIG_NAME)
        else
            warn("[Combined] LoadConfig failed (" .. tag .. "): " .. tostring(err3))
        end
        return ok3
    end

    -- Config watcher: waits as long as it takes for a live Moondiety to
    -- appear (auth and teleport loading can run past any fixed deadline; a
    -- previous kick may also be eaten by the teleport itself, hence the
    -- periodic re-kick), applies the config exactly once per Moondiety
    -- instance, then re-applies if game objects register afterwards.
    task.spawn(function()
        local waited = 0
        while alive() do
            local m = G.Moondiety
            if m and not m.Unloading then
                if G.__marc_applied_for == m then return end
                M = m
                if applyConfig("watcher") then
                    G.__marc_applied_for = m
                    local before = objectCount()
                    local lastCount, stable, t = before, 0, 0
                    while t < 45 do
                        task.wait(1)
                        t += 1
                        local c = objectCount()
                        if c == lastCount then
                            stable += 1
                        else
                            stable = 0
                            lastCount = c
                        end
                        if stable >= 3 and t >= 5 then break end
                    end
                    if objectCount() > before then
                        applyConfig("after-game-load")
                    end
                    return
                end
            elseif waited > 0 and waited % 60 == 0 then
                -- Moondiety can take well over 20s to appear under
                -- multi-instance load; re-kicking too eagerly double-auths
                kickStaggered()
            end
            waited += 1
            task.wait(1)
        end
    end)
end
startMoondiety()

local UI_CLASSES = {
    ScreenGui = true, Frame = true, TextLabel = true, TextButton = true,
    ImageLabel = true, ImageButton = true, UICorner = true, UIStroke = true,
    UIPadding = true, UIScale = true, CanvasGroup = true, ScrollingFrame = true,
    UIListLayout = true, UIGridLayout = true, UIGradient = true,
    UIAspectRatioConstraint = true, UISizeConstraint = true, TextBox = true,
}

-- Free what can be freed before teleporting. Unload alone is not enough: it
-- disconnects tracked connections and frees Lua heap, but strands its UI
-- instances in nil and leaves every Drawing object behind. Destroying the
-- orphaned UI and dropping the Moondiety reference lets the rest be collected.
local function purgeBeforeTeleport()
    local m = G.Moondiety
    if m and not m.Unloading then
        pcall(function() return m:Unload() end)
    end
    local cd = cleardrawcache or clear_draw_cache
    if cd then pcall(cd) end
    if getnilinstances then
        local ok, nils = pcall(getnilinstances)
        if ok and typeof(nils) == "table" then
            for _, inst in ipairs(nils) do
                local okp, par = pcall(function() return inst.Parent end)
                local okc, cn = pcall(function() return inst.ClassName end)
                if okp and okc and par == nil and UI_CLASSES[cn] then
                    pcall(function() inst:Destroy() end)
                end
            end
        end
    end
    G.Moondiety = nil
    G.__marc_applied_for = nil
    print("[Combined] Purged Moondiety state before rejoin (" .. tostring(gcinfo()) .. " KB heap).")
end

local function notify(text)
    local gui = Instance.new("ScreenGui")
    gui.Name = "RejoinNotice"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    gui.Parent = player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 340, 0, 64)
    frame.Position = UDim2.new(0.5, -170, 1, -100)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    frame.BackgroundTransparency = 0.25
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame

    local icon = Instance.new("ImageLabel")
    icon.Size = UDim2.new(0, 48, 0, 48)
    icon.Position = UDim2.new(0, 8, 0.5, -24)
    icon.BackgroundTransparency = 1
    icon.Image = "rbxassetid://6035047409"
    icon.Parent = frame

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -64, 1, 0)
    label.Position = UDim2.new(0, 64, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 18
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextWrapped = true
    label.Parent = frame

    task.delay(6, function()
        if gui and gui.Parent then
            gui:Destroy()
        end
    end)
end

local function rejoin()
    queueSelf()
    purgeBeforeTeleport()
    for attempt = 1, 3 do
        local ok, err = pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
        end)
        if ok then return true end
        warn("[Combined] Rejoin attempt " .. attempt .. " failed: " .. tostring(err))
        task.wait(5)
        if not alive() then return false end
    end
    notify("Auto-rejoin failed - will retry next cycle.")
    return false
end
G.__marc_rejoin_now = rejoin

local _curM = G.Moondiety
local configState = (_curM and not _curM.Unloading and G.__marc_applied_for == _curM) and "config applied" or "waiting to apply config when Moondiety loads"
print("[Combined] Active: rejoin every 40 minutes, " .. configState .. ".")

-- Stagger first rejoin per account (0-299s) so multi-instance setups do not
-- teleport + re-authenticate all clients at the same moment.
local firstCycleOffset = (player.UserId % 300) or 0
while alive() do
    task.wait(REJOIN_EVERY - WARN_BEFORE + firstCycleOffset)
    firstCycleOffset = 0
    if not alive() then break end
    notify("Rejoining in 5 minutes.")
    task.wait(WARN_BEFORE)
    if not alive() then break end
    rejoin()
end

]====]
getgenv().__marc_source = __INNER
local __fn, __err = loadstring(__INNER)
if not __fn then error(__err, 0) end
__fn()
