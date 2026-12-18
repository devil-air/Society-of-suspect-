-- language: Lua (Roblox executor), file: sos_hub.lua
-- Compact Mobile+PC Cheat Hub: ESP (Innocent White, Murderer Magenta, No Healthbar),
-- Speed, Noclip, JumpPower, Embedded Base64 Sun Logo ("MADE BY SATYAM"),
-- Click FX, ON/OFF Animations, Toast Notifications, Draggable Minimized Logo Pill.

-- ========== SERVICES / STATE ==========
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local LP = Players.LocalPlayer
local CAM = workspace.CurrentCamera
local task_wait = (task and task.wait) or wait
local task_delay = (task and task.delay) or delay
local task_spawn = (task and task.spawn) or function(fn, ...) return coroutine.wrap(fn)(...) end

local function get_safe_gui_parent()
    return LP:WaitForChild("PlayerGui")
end

local CFG = {
    esp_innocent  = false,
    esp_murderer  = false,
    speed_hack    = false,
    speed_value   = 100,
    noclip        = false,
    jump_hack     = false,
    jump_value    = 150,
    anti_blackout = false,
    anti_murderer = false,
    auto_kill     = false,
}

local murderer_set = {}
local recent_stab = {}
local esp_cache = {}
local saved_collide = {}
local saved_walkspeed = nil
local saved_jumppower = nil
local saved_use_jp = nil
local connections = {}
local results = {}
local destroyed = false
local in_intermission = false
local in_blackout_phase = false
local show_toast = nil -- assigned once UI is built

local function track_conn(conn)
    connections[#connections + 1] = conn
    return conn
end

local function log(m)
    results[#results + 1] = m
    print("[hub]", m)
end

-- ========== EMBEDDED BASE64 LOGO ("MADE BY SATYAM") ==========
local LOGO_B64 = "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"

local B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64_LOOKUP = {}
for i = 1, #B64_CHARS do
    B64_LOOKUP[string.byte(B64_CHARS, i)] = i - 1
end

local PNG_SIG = "\137PNG\r\n\026\n"
local function b64_decode(data)
    if crypt and type(crypt) == "table" then
        local fn = crypt.base64decode or crypt.base64_decode
        if type(fn) == "function" then
            local ok, res = pcall(fn, data)
            if ok and type(res) == "string" and res:sub(1, 8) == PNG_SIG then return res end
        end
    end
    if base64 and type(base64) == "table" and type(base64.decode) == "function" then
        local ok, res = pcall(base64.decode, data)
        if ok and type(res) == "string" and res:sub(1, 8) == PNG_SIG then return res end
    end
    if syn and type(syn) == "table" and syn.crypt and syn.crypt.base64 and type(syn.crypt.base64.decode) == "function" then
        local ok, res = pcall(syn.crypt.base64.decode, data)
        if ok and type(res) == "string" and res:sub(1, 8) == PNG_SIG then return res end
    end
    local out = {}
    local idx = 0
    local buf, bits = 0, 0
    for i = 1, #data do
        local b = string.byte(data, i)
        if b == 61 then break end
        local v = B64_LOOKUP[b]
        if v ~= nil then
            buf = buf * 64 + v
            bits = bits + 6
            if bits >= 8 then
                bits = bits - 8
                local shift = 2 ^ bits
                local byte_val = math.floor(buf / shift)
                buf = buf - byte_val * shift
                idx = idx + 1
                out[idx] = string.char(byte_val)
            end
        end
    end
    return table.concat(out)
end

local LOGO_ASSET = nil
do
    local get_asset = getcustomasset or getsynasset
    if type(writefile) == "function" and type(get_asset) == "function" then
        local ok, asset_id = pcall(function()
            local fname = "sos_satyam_sun_logo.png"
            local raw = b64_decode(LOGO_B64)
            writefile(fname, raw)
            return get_asset(fname)
        end)
        if ok and type(asset_id) == "string" and #asset_id > 0 then
            LOGO_ASSET = asset_id
        end
    end
end

-- ========== RESOLVE + KNIFE DETECT ==========
local shared = ReplicatedStorage:FindFirstChild("Shared")
local function resolve(path)
    local obj = shared
    local start = 1
    while true do
        local dot = string.find(path, ".", start, true)
        local part = dot and string.sub(path, start, dot - 1) or string.sub(path, start)
        obj = obj and obj:FindFirstChild(part)
        if not obj then return nil end
        if not dot then break end
        start = dot + 1
    end
    return obj
end

local SKIP_HINTS = { "holstered" }
local KNIFE_HINTS = { "knifeaccessory", "knife" }
local function is_knife_accessory(obj)
    if not obj then return false end
    if not (obj:IsA("Accessory") or obj:IsA("Accoutrement")) then return false end
    local n = (obj.Name or ""):lower()
    for _, s in ipairs(SKIP_HINTS) do if n:find(s) then return false end end
    for _, h in ipairs(KNIFE_HINTS) do if n:find(h) then return true end end
    return false
end

local function get_visible_name(plr, char)
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and hum.DisplayName and hum.DisplayName ~= "" then return hum.DisplayName end
    end
    if plr.DisplayName and plr.DisplayName ~= "" then return plr.DisplayName end
    return plr.Name
end

-- ========== ESP ELEMENTS (NO HEALTH BAR, INNOCENT = WHITE) ==========
local WHITE_COL = Color3.fromRGB(255, 255, 255)
local MURDER_COL = Color3.fromRGB(255, 0, 255)

local function mk_frame(parent, color, z)
    local f = Instance.new("Frame")
    f.BackgroundColor3 = color
    f.BorderSizePixel = 0
    f.ZIndex = z
    f.Parent = parent
    return f
end

local function mk_label(parent, color, size, z)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.TextColor3 = color
    l.TextStrokeTransparency = 0.35
    l.TextStrokeColor3 = Color3.new(0, 0, 0)
    l.Font = Enum.Font.GothamBold
    l.TextSize = size
    l.ZIndex = z
    l.Parent = parent
    return l
end

local function w2s(world)
    if not CAM then return Vector2.zero, false end
    local s, on = CAM:WorldToViewportPoint(world)
    return Vector2.new(s.X, s.Y), on
end

local function get_char_parts(char)
    local head = char:FindFirstChild("Head") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char.PrimaryPart
    local hrp  = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char.PrimaryPart
    return head, hrp
end

local function get_bounds(char)
    local head, hrp = get_char_parts(char)
    if not head or not hrp then return nil end
    local top_y = (head.Name == "Head") and 0.6 or 1.8
    local bot_y = (hrp.Name == "HumanoidRootPart") and 3.2 or 3.0
    local t2, ton = w2s(head.Position + Vector3.new(0, top_y, 0))
    local b2, bon = w2s(hrp.Position - Vector3.new(0, bot_y, 0))
    if not ton or not bon then return nil end
    local h = math.max(12, math.abs(b2.Y - t2.Y))
    local w = h * 0.52
    return t2.X - w * 0.5, t2.Y, w, h
end

local esp_root = Instance.new("ScreenGui")
esp_root.Name = "SOS_ESP_Layer"
esp_root.ResetOnSpawn = false
esp_root.IgnoreGuiInset = true
esp_root.DisplayOrder = 900
esp_root.Parent = get_safe_gui_parent()

local function make_esp(color)
    local root = Instance.new("Frame")
    root.BackgroundTransparency = 1
    root.BorderSizePixel = 0
    root.ZIndex = 2
    root.Parent = esp_root
    local h, v = {}, {}
    for i = 1, 4 do
        h[i] = mk_frame(root, color, 4)
        v[i] = mk_frame(root, color, 4)
    end
    local line = mk_frame(esp_root, color, 1)
    line.AnchorPoint = Vector2.new(0.5, 0)
    local name = mk_label(esp_root, WHITE_COL, 12, 5)
    name.AnchorPoint = Vector2.new(0.5, 1)
    local dist = mk_label(esp_root, Color3.fromRGB(230, 230, 230), 10, 5)
    dist.AnchorPoint = Vector2.new(0, 0.5)
    local role = mk_label(esp_root, color, 11, 5)
    role.AnchorPoint = Vector2.new(0.5, 0)
    return { root = root, h = h, v = v, line = line, name = name, dist = dist, role = role }
end

local function hide_esp(e)
    e.root.Visible = false
    e.line.Visible = false
    e.name.Visible = false
    e.dist.Visible = false
    e.role.Visible = false
end

local function destroy_esp(plr)
    local e = esp_cache[plr]
    if not e then return end
    pcall(function()
        e.root:Destroy()
        e.line:Destroy()
        e.name:Destroy()
        e.dist:Destroy()
        e.role:Destroy()
    end)
    esp_cache[plr] = nil
end

local function draw_esp(plr, char, is_murderer)
    local col = is_murderer and MURDER_COL or WHITE_COL
    local e = esp_cache[plr]
    if not e then
        e = make_esp(col)
        esp_cache[plr] = e
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then hide_esp(e); return end
    local x, y, w, h = get_bounds(char)
    if not x then hide_esp(e); return end
    local head = get_char_parts(char)
    if not head then hide_esp(e); return end
    local dist = (head.Position - CAM.CFrame.Position).Magnitude
    if dist > 3500 then hide_esp(e); return end

    e.root.Visible = true
    e.root.Position = UDim2.new(0, x, 0, y)
    e.root.Size = UDim2.new(0, w, 0, h)

    local bl = math.min(12, w * 0.4)
    local bh = math.min(12, h * 0.25)
    local t = 2
    e.h[1].Position = UDim2.new(0, 0, 0, 0);          e.h[1].Size = UDim2.new(0, bl, 0, t)
    e.h[2].Position = UDim2.new(0, w - bl, 0, 0);     e.h[2].Size = UDim2.new(0, bl, 0, t)
    e.h[3].Position = UDim2.new(0, 0, 0, h - t);      e.h[3].Size = UDim2.new(0, bl, 0, t)
    e.h[4].Position = UDim2.new(0, w - bl, 0, h - t); e.h[4].Size = UDim2.new(0, bl, 0, t)
    e.v[1].Position = UDim2.new(0, 0, 0, 0);          e.v[1].Size = UDim2.new(0, t, 0, bh)
    e.v[2].Position = UDim2.new(0, w - t, 0, 0);      e.v[2].Size = UDim2.new(0, t, 0, bh)
    e.v[3].Position = UDim2.new(0, 0, 0, h - bh);     e.v[3].Size = UDim2.new(0, t, 0, bh)
    e.v[4].Position = UDim2.new(0, w - t, 0, h - bh); e.v[4].Size = UDim2.new(0, t, 0, bh)
    for i = 1, 4 do
        e.h[i].BackgroundColor3 = col
        e.v[i].BackgroundColor3 = col
    end

    local sc = Vector2.new(CAM.ViewportSize.X * 0.5, CAM.ViewportSize.Y)
    local tb = Vector2.new(x + w * 0.5, y + h)
    local dx, dy = tb.X - sc.X, tb.Y - sc.Y
    local len = math.sqrt(dx * dx + dy * dy)
    local ang = math.deg(math.atan2(dy, dx)) - 90
    e.line.Visible = true
    e.line.Position = UDim2.new(0, sc.X, 0, sc.Y)
    e.line.Size = UDim2.new(0, 1, 0, len)
    e.line.Rotation = ang
    e.line.BackgroundColor3 = col

    e.name.Visible = true
    e.name.Position = UDim2.new(0, x + w * 0.5, 0, y - 3)
    e.name.Text = get_visible_name(plr, char)
    e.name.TextColor3 = WHITE_COL
    e.name.TextStrokeColor3 = is_murderer and col or Color3.new(0, 0, 0)

    e.dist.Visible = true
    e.dist.Position = UDim2.new(0, x + w + 4, 0, y + h * 0.5)
    e.dist.Text = string.format("%dm", math.floor(dist))
    e.dist.TextColor3 = col

    if is_murderer then
        e.role.Visible = true
        e.role.Position = UDim2.new(0, x + w * 0.5, 0, y + h + 3)
        e.role.Text = "MURDERER"
        e.role.TextColor3 = col
    else
        e.role.Visible = false
    end
end

-- ========== INTERMISSION / GAME-OVER AUTO-DETECT & ESP RESET ==========
local INTERMISSION_TEXT_PATTERNS = {
    "intermission",
    "game over",
    "round over",
    "round ended",
    "waiting for players",
    "returning to lobby",
    "murderer win",
    "innocent win",
    "innocents win",
    "sheriff win",
    "suspect win",
    "suspects win",
}

local function matches_intermission_text(raw)
    if type(raw) ~= "string" or #raw == 0 or #raw > 64 then return false end
    local s = raw:lower():gsub("^%s+", ""):gsub("%s+$", "")
    if s == "" then return false end
    for _, pat in ipairs(INTERMISSION_TEXT_PATTERNS) do
        if s:find(pat, 1, true) then return true end
    end
    return false
end

local function is_gui_visible(obj, root_gui)
    local cur = obj
    while cur and cur ~= root_gui do
        if cur:IsA("ScreenGui") then
            if cur.Enabled == false then return false end
        else
            local ok, vis = pcall(function() return cur.Visible end)
            if ok and vis == false then return false end
        end
        cur = cur.Parent
    end
    return true
end

local SKIP_GUIS = {
    SOS_HUB = true,
    SOS_ESP_Layer = true,
    Chat = true,
    ExperienceChat = true,
    BubbleChat = true,
    Freecam = true,
}

local STATUS_VALUE_NAMES = {
    status = true,
    gamestatus = true,
    state = true,
    gamestate = true,
    phase = true,
    roundphase = true,
    roundstate = true,
    roundstatus = true,
    timertext = true,
}

local function check_value_container(container)
    if not container then return false end
    for _, obj in ipairs(container:GetDescendants()) do
        if obj:IsA("StringValue") then
            local nl = (obj.Name or ""):lower()
            if STATUS_VALUE_NAMES[nl] and matches_intermission_text(obj.Value) then
                return true
            end
        end
    end
    return false
end

local INTERMISSION_PHASES = {
    intermission = true,
    matchend = true,
    match_end = true,
    ["match end"] = true,
    lobby = true,
}

local match_state_mod = nil
local match_state_tried = false
local function get_match_holder()
    if not match_state_tried then
        match_state_tried = true
        pcall(function()
            local m = resolve("Match.MatchStateAttribute")
            if m and type(require) == "function" then
                match_state_mod = require(m)
            end
        end)
    end
    if match_state_mod and type(match_state_mod.GetHolder) == "function" then
        local ok, h = pcall(match_state_mod.GetHolder)
        if ok and h then return h end
    end
    return nil
end

local function detect_intermission()
    in_blackout_phase = false
    local holder = get_match_holder()
    if holder then
        local ok_p, ph = pcall(function() return holder:GetAttribute("Phase") end)
        if ok_p and type(ph) == "string" and ph ~= "" then
            local pl = ph:lower()
            if pl == "blackout" then in_blackout_phase = true end
            if INTERMISSION_PHASES[pl] then return true end
        end
    end

    if check_value_container(ReplicatedStorage) then return true end
    local pg = LP and LP:FindFirstChild("PlayerGui")
    if pg then
        -- Check Society of Suspects MatchTopBar ONLY for Game Over / Intermission (NOT Table/Round change!)
        local mtb = pg:FindFirstChild("MatchTopBar")
        if mtb and mtb:IsA("ScreenGui") and mtb.Enabled ~= false then
            local tb = mtb:FindFirstChild("TopBar")
            local ph = tb and tb:FindFirstChild("Phase")
            local tile = ph and ph:FindFirstChild("Tile")
            local inner = tile and tile:FindFirstChild("Inner")
            local cap = inner and inner:FindFirstChild("Caption")
            local val = inner and inner:FindFirstChild("Value")
            if cap and cap:IsA("TextLabel") then
                local ct = cap.Text or ""
                local cl = ct:lower()
                if matches_intermission_text(ct) or INTERMISSION_PHASES[cl] then return true end
            end
            if val and val:IsA("TextLabel") then
                local vt = val.Text or ""
                local vl = vt:lower()
                if vl == "blackout" then in_blackout_phase = true end
                if matches_intermission_text(vt) or INTERMISSION_PHASES[vl] then return true end
            end
        end

        for _, sg in ipairs(pg:GetChildren()) do
            if sg:IsA("ScreenGui") and sg.Enabled ~= false and not SKIP_GUIS[sg.Name] then
                for _, obj in ipairs(sg:GetDescendants()) do
                    if obj:IsA("TextLabel") and matches_intermission_text(obj.Text) and is_gui_visible(obj, pg) then
                        local ok_tr, tr = pcall(function() return obj.TextTransparency end)
                        if not ok_tr or tr == nil or tr < 0.95 then
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
end

local function reset_esp_round_state()
    murderer_set = {}
    recent_stab = {}
    for plr in pairs(esp_cache) do
        destroy_esp(plr)
    end
end

-- ========== KNIFE LATCH (TAG STAYS THROUGH THE MATCH, CLEARED AT GAME OVER) ==========
local function player_has_knife(plr, char)
    local ok_ke, ke = pcall(function() return plr:GetAttribute("KnifeEnabled") end)
    -- Sirf TRUE matlab live murderer. false/nil purane game ka stale attribute hai.
    if ok_ke and ke == true then return true end
    if char then
        for _, c in ipairs(char:GetChildren()) do
            if is_knife_accessory(c) then return true end
        end
    end
    return false
end

local function clear_stale_murderers(active_plr)
    for m_plr in pairs(murderer_set) do
        if m_plr ~= active_plr then
            local ok, has = pcall(player_has_knife, m_plr, m_plr.Character)
            if not ok or not has then
                -- Purane game/round ka murderer: ab knife nahi hai, tag hatana hai
                murderer_set[m_plr] = nil
                recent_stab[m_plr] = nil
                local e = esp_cache[m_plr]
                if e then hide_esp(e) end
            end
        end
    end
end

local function check_knife(plr, char)
    if not char then return end
    if player_has_knife(plr, char) then
        murderer_set[plr] = true
        -- Naye murderer ke saath purane, knife-rahit latched players clean karo
        clear_stale_murderers(plr)
    end
    -- Knife na hone par kuch nahi: current murderer ka tag match tak preserved
end

local ak_active = false

-- ========== SPEED / NOCLIP / JUMP / ANTI-BLACKOUT / ANTI-MURDERER ==========
local function apply_speed()
    if ak_active then return end
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        if CFG.speed_hack then
            if not saved_walkspeed then saved_walkspeed = hum.WalkSpeed end
            hum.WalkSpeed = CFG.speed_value
        elseif CFG.anti_blackout and hum.WalkSpeed < 16 then
            hum.WalkSpeed = 16
        else
            if saved_walkspeed then
                hum.WalkSpeed = saved_walkspeed
                saved_walkspeed = nil
            end
        end
    end
end

local noclip_scan_tick = 0
local function apply_noclip_tick()
    if not CFG.noclip then return end
    local char = LP.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.CanCollide then
            part.CanCollide = false
        end
    end
    local now = os.clock()
    if now - noclip_scan_tick < 0.08 then return end
    noclip_scan_tick = now
    local myhrp = char:FindFirstChild("HumanoidRootPart")
    local mypos = myhrp and myhrp.Position or CAM.CFrame.Position
    local ok, nearby = pcall(function()
        return workspace:GetPartBoundsInRadius(mypos, 12)
    end)
    if ok and nearby then
        for _, obj in ipairs(nearby) do
            if obj:IsA("BasePart") and obj.CanCollide and not obj:IsDescendantOf(char) then
                if saved_collide[obj] == nil then saved_collide[obj] = true end
                obj.CanCollide = false
            end
        end
    else
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.CanCollide and not obj:IsDescendantOf(char) then
                local d = (obj.Position - mypos).Magnitude
                if d <= 12 then
                    if saved_collide[obj] == nil then saved_collide[obj] = true end
                    obj.CanCollide = false
                end
            end
        end
    end
end

local function restore_noclip()
    for part in pairs(saved_collide) do
        pcall(function()
            if part and part.Parent then part.CanCollide = true end
        end)
    end
    saved_collide = {}
end

local function apply_jump()
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        if CFG.jump_hack then
            if not saved_jumppower then
                saved_jumppower = hum.JumpPower
                saved_use_jp = hum.UseJumpPower
            end
            hum.JumpPower = CFG.jump_value
            hum.UseJumpPower = true
        elseif CFG.anti_blackout and hum.JumpPower < 50 then
            hum.JumpPower = 50
            hum.UseJumpPower = true
        else
            if saved_jumppower then
                hum.JumpPower = saved_jumppower
                if saved_use_jp ~= nil then hum.UseJumpPower = saved_use_jp end
                saved_jumppower = nil
                saved_use_jp = nil
            end
        end
    end
end

local saved_lighting = nil
local saved_room_mood = nil
local disabled_fx = {}
local saved_fade_frames = {}
local last_ctrl_enable = -1
local cached_controls = nil
local last_bo_move = -1

local function restore_blackout()
    if saved_lighting and Lighting then
        pcall(function()
            Lighting.Brightness = saved_lighting.Brightness
            Lighting.Ambient = saved_lighting.Ambient
            Lighting.OutdoorAmbient = saved_lighting.OutdoorAmbient
            Lighting.FogEnd = saved_lighting.FogEnd
        end)
        saved_lighting = nil
    end
    if saved_room_mood and saved_room_mood.obj and saved_room_mood.obj.Parent then
        pcall(function()
            saved_room_mood.obj.Brightness = saved_room_mood.Brightness
            saved_room_mood.obj.Contrast = saved_room_mood.Contrast
            saved_room_mood.obj.Saturation = saved_room_mood.Saturation
            saved_room_mood.obj.TintColor = saved_room_mood.TintColor
        end)
        saved_room_mood = nil
    end
    for fx in pairs(disabled_fx) do
        pcall(function()
            if fx and fx.Parent then fx.Enabled = true end
        end)
    end
    disabled_fx = {}
    saved_fade_frames = {}
end

local function apply_blackout_tick()
    if not CFG.anti_blackout then return end
    local pg = LP and LP:FindFirstChild("PlayerGui")
    local blackout_active = in_blackout_phase
    if pg then
        for _, sg in ipairs(pg:GetChildren()) do
            if sg:IsA("ScreenGui") and not SKIP_GUIS[sg.Name] then
                if sg.Name == "Blackout" or sg.Name == "SceneFade" then
                    for _, d in ipairs(sg:GetDescendants()) do
                        if d:IsA("GuiObject") then
                            pcall(function()
                                if d.Visible and (sg.Name == "Blackout" or d.Name == "Fade") then
                                    blackout_active = true
                                    saved_fade_frames[d] = true
                                    d.Visible = false
                                end
                            end)
                        end
                    end
                    if sg.Name == "Blackout" and sg.Enabled ~= false then
                        blackout_active = true
                        sg.Enabled = false
                    end
                end
                -- Clear any Modal input blockers inside game HUDs during blackout
                if blackout_active then
                    for _, d in ipairs(sg:GetDescendants()) do
                        if d:IsA("TextButton") or d:IsA("ImageButton") then
                            pcall(function()
                                if d.Modal then d.Modal = false end
                            end)
                        end
                    end
                end
            end
        end
        local tg = pg:FindFirstChild("TouchGui")
        if tg and tg:IsA("ScreenGui") and tg.Enabled == false then
            tg.Enabled = true
        end
    end
    pcall(function()
        if UserInputService.ModalEnabled then UserInputService.ModalEnabled = false end
    end)

    if Lighting then
        if not saved_lighting then
            pcall(function()
                saved_lighting = {
                    Brightness = Lighting.Brightness,
                    Ambient = Lighting.Ambient,
                    OutdoorAmbient = Lighting.OutdoorAmbient,
                    FogEnd = Lighting.FogEnd,
                }
            end)
        end
        pcall(function()
            if Lighting.Brightness < 2.5 then Lighting.Brightness = 3.0 end
            Lighting.FogEnd = 100000
            Lighting.Ambient = Color3.fromRGB(165, 165, 175)
            Lighting.OutdoorAmbient = Color3.fromRGB(165, 165, 175)
        end)
        local rm = Lighting:FindFirstChild("RoomMood")
        if rm and rm:IsA("ColorCorrectionEffect") then
            if not saved_room_mood then
                pcall(function()
                    saved_room_mood = {
                        obj = rm,
                        Brightness = rm.Brightness,
                        Contrast = rm.Contrast,
                        Saturation = rm.Saturation,
                        TintColor = rm.TintColor,
                    }
                end)
            end
            pcall(function()
                rm.Brightness = 0
                rm.Contrast = 0
                rm.Saturation = 0
                rm.TintColor = Color3.fromRGB(255, 255, 255)
            end)
        end
        for _, fx in ipairs(Lighting:GetChildren()) do
            if fx:IsA("ColorCorrectionEffect") or fx:IsA("BlurEffect") then
                local nl = (fx.Name or ""):lower()
                if (nl:find("black", 1, true) or nl:find("blind", 1, true) or nl:find("dark", 1, true)) and fx.Enabled then
                    disabled_fx[fx] = true
                    fx.Enabled = false
                end
            end
        end
    end

    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hum and hum.Health > 0 then
        if hum.PlatformStand then hum.PlatformStand = false end
        if hrp and hrp.Anchored and not hum.Sit and not in_intermission then
            local ok_sv, sv = pcall(function() return LP:GetAttribute("SidelineVenue") end)
            if not ok_sv or sv == nil then
                hrp.Anchored = false
            end
        end
    end

    local now = os.clock()
    if (blackout_active or (hum and hum.WalkSpeed < 4)) and (now - last_ctrl_enable >= 0.25) then
        last_ctrl_enable = now
        pcall(function()
            if not cached_controls then
                local ps = LP:FindFirstChild("PlayerScripts")
                local pm = ps and ps:FindFirstChild("PlayerModule")
                if pm and type(require) == "function" then
                    cached_controls = require(pm):GetControls()
                end
            end
            if cached_controls and type(cached_controls.Enable) == "function" then
                cached_controls:Enable()
            end
        end)
    end

    -- Fallback WASD move during Blackout if server/InputBlocker still freezes MoveDirection
    if hrp and hum and hum.Health > 0 and not hum.Sit and (blackout_active or hum.WalkSpeed < 4) then
        local dt_m = (last_bo_move > 0) and math.min(0.05, now - last_bo_move) or 0.016
        last_bo_move = now
        local md = hum.MoveDirection
        if md.Magnitude < 0.05 and UserInputService.IsKeyDown and not (UserInputService.GetFocusedTextBox and UserInputService:GetFocusedTextBox()) and CAM then
            local fwd = Vector3.new(CAM.CFrame.LookVector.X, 0, CAM.CFrame.LookVector.Z)
            local rgt = Vector3.new(CAM.CFrame.RightVector.X, 0, CAM.CFrame.RightVector.Z)
            local dir = Vector3.new(0, 0, 0)
            pcall(function()
                if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) then dir = dir + fwd end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) then dir = dir - fwd end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then dir = dir + rgt end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then dir = dir - rgt end
            end)
            if dir.Magnitude > 0.05 then
                local spd = CFG.speed_hack and CFG.speed_value or math.max(hum.WalkSpeed, 18)
                hrp.CFrame = hrp.CFrame + (dir.Unit * spd * dt_m)
            end
        end
    end
end

local last_murd_warn = -10
local last_murd_dodge = -10
local function apply_anti_murderer_tick()
    if not CFG.anti_murderer or in_intermission then return end
    local ok_el, el = pcall(function() return LP:GetAttribute("MatchEliminated") end)
    local ok_sv, sv = pcall(function() return LP:GetAttribute("SidelineVenue") end)
    if (ok_el and el == true) or (ok_sv and sv ~= nil) then return end

    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end

    local nearest_d = math.huge
    local nearest_pos = nil
    for m_plr, is_m in pairs(murderer_set) do
        if is_m and m_plr ~= LP and m_plr.Parent and m_plr.Character then
            local m_hum = m_plr.Character:FindFirstChildOfClass("Humanoid")
            local m_hrp = m_plr.Character:FindFirstChild("HumanoidRootPart")
            if m_hum and m_hum.Health > 0 and m_hrp then
                local d = (m_hrp.Position - hrp.Position).Magnitude
                if d < nearest_d then
                    nearest_d = d
                    nearest_pos = m_hrp.Position
                end
            end
        end
    end

    if not nearest_pos then return end
    local now = os.clock()
    if nearest_d <= 30 and now - last_murd_warn >= 3.5 then
        last_murd_warn = now
        if show_toast then
            show_toast("MURDERER NEAR!", string.format("%dm", math.floor(nearest_d)), Color3.fromRGB(255, 85, 105))
        end
    end

    if nearest_d <= 13 and now - last_murd_dodge >= 1.5 then
        last_murd_dodge = now
        local flat = Vector3.new(hrp.Position.X - nearest_pos.X, 0, hrp.Position.Z - nearest_pos.Z)
        local away = (flat.Magnitude > 0.1) and flat.Unit or Vector3.new(1, 0, 0)
        local perp = Vector3.new(-away.Z, 0, away.X)
        local dirs = { away, perp, -perp, -away }
        local safe_pos = nil

        if workspace.Raycast then
            for _, dir in ipairs(dirs) do
                local cand = hrp.Position + dir * 28
                local ok_rc, hit = pcall(function()
                    return workspace:Raycast(cand + Vector3.new(0, 8, 0), Vector3.new(0, -45, 0))
                end)
                if ok_rc and hit and hit.Position then
                    safe_pos = hit.Position + Vector3.new(0, 3.5, 0)
                    break
                end
            end
        end

        if not safe_pos then
            local best_d = 24
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and not murderer_set[p] and p.Character then
                    local ph = p.Character:FindFirstChild("HumanoidRootPart")
                    local phum = p.Character:FindFirstChildOfClass("Humanoid")
                    if ph and phum and phum.Health > 0 then
                        local dm = (ph.Position - nearest_pos).Magnitude
                        if dm > best_d and dm < 260 then
                            best_d = dm
                            safe_pos = ph.Position + Vector3.new(0, 3, 0)
                        end
                    end
                end
            end
        end

        if not safe_pos then
            safe_pos = hrp.Position + away * 26 + Vector3.new(0, 4, 0)
        end

        hrp.CFrame = CFrame.new(safe_pos)
        if show_toast then
            show_toast("AUTO DODGE!", "SAFE", Color3.fromRGB(255, 195, 65))
        end
    end
end

-- ========== SILENT KILL HELPER (THROW REMOTE + OPTIONAL BLINK STAB) ==========
local blink_stab_enabled = true

local function silent_kill_player(target_plr)
    if not target_plr or not target_plr.Parent then
        if show_toast then show_toast("Kill Failed", "NO TARGET", Color3.fromRGB(255, 85, 105)) end
        return false
    end
    local t_char = target_plr.Character
    if not t_char then
        if show_toast then show_toast("Kill Failed", "NO CHAR", Color3.fromRGB(255, 85, 105)) end
        return false
    end
    local t_hum = t_char:FindFirstChildOfClass("Humanoid")
    if not t_hum or t_hum.Health <= 0 then
        if show_toast then show_toast("Kill Failed", "DEAD", Color3.fromRGB(255, 85, 105)) end
        return false
    end
    local t_hrp = t_char:FindFirstChild("HumanoidRootPart") or t_char:FindFirstChild("Head") or t_char.PrimaryPart
    local t_head = t_char:FindFirstChild("Head") or t_hrp
    if not t_head then
        if show_toast then show_toast("Kill Failed", "NO PART", Color3.fromRGB(255, 85, 105)) end
        return false
    end

    local my_char = LP.Character
    local my_hum = my_char and my_char:FindFirstChildOfClass("Humanoid")
    local my_hrp = my_char and my_char:FindFirstChild("HumanoidRootPart")
    local bp = LP:FindFirstChildOfClass("Backpack")
    if my_hum and bp then
        for _, tool in ipairs(bp:GetChildren()) do
            if tool:IsA("Tool") and tool.Name:lower():find("knife", 1, true) then
                pcall(function() my_hum:EquipTool(tool) end)
                break
            end
        end
    end

    local aim_ev = resolve("Combat.UpdateKnifeThrowAim")
    local throw_fn = resolve("Combat.RequestKnifeThrow")
    local stab_fn = resolve("Combat.RequestKnifeStab")

    local function fire_remotes()
        local t_pos = t_head.Position
        local my_head = my_char and (my_char:FindFirstChild("Head") or my_hrp)
        local origin = my_head and my_head.Position or t_pos
        if aim_ev and aim_ev:IsA("RemoteEvent") then
            pcall(function() aim_ev:FireServer(t_pos) end)
            pcall(function() aim_ev:FireServer(origin, t_pos) end)
        end
        if throw_fn and throw_fn:IsA("RemoteFunction") then
            local dir = (t_pos - origin)
            local unit = (dir.Magnitude > 0.01) and dir.Unit or Vector3.new(0, 0, -1)
            task_spawn(function() pcall(function() throw_fn:InvokeServer(t_pos) end) end)
            task_spawn(function() pcall(function() throw_fn:InvokeServer(origin, unit) end) end)
            task_spawn(function() pcall(function() throw_fn:InvokeServer(origin, t_pos, t_head) end) end)
        end
        if stab_fn and stab_fn:IsA("RemoteFunction") then
            task_spawn(function() pcall(function() stab_fn:InvokeServer(t_char) end) end)
            task_spawn(function() pcall(function() stab_fn:InvokeServer(target_plr) end) end)
            task_spawn(function() pcall(function() stab_fn:InvokeServer(t_head, t_pos) end) end)
            task_spawn(function() pcall(function() stab_fn:InvokeServer() end) end)
        end
    end

    if blink_stab_enabled and my_hrp and t_hrp then
        task_spawn(function()
            local orig_cf = my_hrp.CFrame
            pcall(function()
                my_hrp.CFrame = t_hrp.CFrame * CFrame.new(0, 0, 2.2)
            end)
            fire_remotes()
            task_wait(0.12)
            if my_hrp and my_hrp.Parent and orig_cf then
                pcall(function() my_hrp.CFrame = orig_cf end)
            end
        end)
    else
        fire_remotes()
    end

    if show_toast then
        show_toast("KILL SENT", get_visible_name(target_plr, t_char), Color3.fromRGB(255, 105, 140))
    end
    return true
end

-- ========== SMART AUTO KILL (200 SPEED + FLOOR-SAFE NOCLIP + EASIEST TARGET + FLEE + ALIBI) ==========
local ak_state = "IDLE" -- IDLE, CHASE, FLEE, ALIBI_WAIT
local ak_kill_pos = nil
local ak_flee_start = 0
local ak_alibi_until = 0
local ak_last_stab = -10
local ak_last_pos = nil
local ak_stuck_t = 0
local ak_saved_walkspeed = nil
local ak_scan_tick = 0
local selected_target = nil

local function lp_has_knife_equipped()
    local ok_ke, ke = pcall(function() return LP:GetAttribute("KnifeEnabled") end)
    if ok_ke and ke == true then return true end
    local char = LP.Character
    if not char then return false end
    for _, c in ipairs(char:GetChildren()) do
        if is_knife_accessory(c) then return true end
        if c:IsA("Tool") and c.Name:lower():find("knife", 1, true) then return true end
    end
    return false
end

local function is_valid_prey(p)
    if not p or p == LP or not p.Parent or not p.Character then return false end
    local ok_el, el = pcall(function() return p:GetAttribute("MatchEliminated") end)
    local ok_sv, sv = pcall(function() return p:GetAttribute("SidelineVenue") end)
    if (ok_el and el == true) or (ok_sv and sv ~= nil) then return false end
    local ch = p.Character
    local hum = ch:FindFirstChildOfClass("Humanoid")
    local hrp = ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso") or ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Head")
    if not hum or hum.Health <= 0 or not hrp then return false end
    return true, ch, hrp
end

local function ak_restore_motion(hum, hrp)
    if not CFG.noclip then restore_noclip() end
    if not CFG.speed_hack and ak_saved_walkspeed ~= nil then
        if hum then hum.WalkSpeed = ak_saved_walkspeed end
        ak_saved_walkspeed = nil
    end
    if hum and hrp and hum.MoveTo then
        pcall(function() hum:MoveTo(hrp.Position) end)
    end
    apply_speed()
end

local function stop_auto_kill()
    if ak_active then
        ak_active = false
        ak_state = "IDLE"
        ak_last_pos = nil
        ak_stuck_t = 0
        ak_kill_pos = nil
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        ak_restore_motion(hum, hrp)
    end
end

local function rotate_y(v, deg)
    local r = math.rad(deg)
    local cs, sn = math.cos(r), math.sin(r)
    return Vector3.new(v.X * cs - v.Z * sn, 0, v.X * sn + v.Z * cs)
end

local function clear_body_obstacles(char, hrp)
    local now = os.clock()
    if now - ak_scan_tick < 0.05 then return end
    ak_scan_tick = now

    local foot_y = hrp.Position.Y - 1.6
    local head_y = hrp.Position.Y + 4.8
    local function handle_part(obj)
        if not obj:IsA("BasePart") or not obj.CanCollide or obj:IsDescendantOf(char) then return end
        local nl = (obj.Name or ""):lower()
        if nl:find("floor", 1, true) or nl:find("ground", 1, true) or nl:find("baseplate", 1, true)
            or nl:find("stair", 1, true) or nl:find("step", 1, true) then
            return
        end
        local top_y = obj.Position.Y + obj.Size.Y * 0.5
        local bot_y = obj.Position.Y - obj.Size.Y * 0.5
        -- Only disable CanCollide on objects at body height (keep floors solid!)
        if top_y > foot_y and bot_y < head_y then
            if saved_collide[obj] == nil then saved_collide[obj] = true end
            obj.CanCollide = false
        end
    end

    local ok_nb, nearby = pcall(function()
        return workspace:GetPartBoundsInRadius(hrp.Position, 12)
    end)
    if ok_nb and nearby then
        for _, obj in ipairs(nearby) do handle_part(obj) end
    end
end

local function steer_and_move(char, hum, hrp, dest_pos)
    if ak_saved_walkspeed == nil and not CFG.speed_hack then
        ak_saved_walkspeed = hum.WalkSpeed
    end
    hum.WalkSpeed = 200
    clear_body_obstacles(char, hrp)

    local flat = Vector3.new(dest_pos.X - hrp.Position.X, 0, dest_pos.Z - hrp.Position.Z)
    if flat.Magnitude < 0.5 then return end
    local base_dir = flat.Unit
    local chosen_dir = base_dir

    -- Raycast obstacle steering + low-object jump assist
    if workspace.Raycast then
        local rp = nil
        pcall(function()
            if RaycastParams then
                rp = RaycastParams.new()
                rp.FilterType = Enum.RaycastFilterType.Exclude
                rp.FilterDescendantsInstances = { char }
            end
        end)
        local function cast(dir, dist)
            local ok, hit = pcall(function()
                return workspace:Raycast(hrp.Position + Vector3.new(0, 0.5, 0), dir * dist, rp)
            end)
            if ok then return hit end
            return nil
        end

        local front_hit = cast(base_dir, 9)
        if front_hit and front_hit.Instance then
            local cleared = false
            for _, ang in ipairs({ 45, -45, 85, -85 }) do
                local cand = rotate_y(base_dir, ang)
                if not cast(cand, 9) then
                    chosen_dir = cand
                    cleared = true
                    break
                end
            end
            if front_hit.Position and front_hit.Position.Y <= hrp.Position.Y + 1.6 then
                hum.Jump = true
            end
            if not cleared and front_hit.Instance:IsA("BasePart") and front_hit.Instance.CanCollide then
                local nl = (front_hit.Instance.Name or ""):lower()
                if not (nl:find("floor", 1, true) or nl:find("ground", 1, true)) then
                    if saved_collide[front_hit.Instance] == nil then
                        saved_collide[front_hit.Instance] = true
                    end
                    front_hit.Instance.CanCollide = false
                end
            end
        end
    end

    -- Multi-story / anti-stuck fallback
    local now = os.clock()
    if ak_last_pos then
        if (hrp.Position - ak_last_pos).Magnitude < 1.0 then
            if now - ak_stuck_t >= 0.22 then
                hum.Jump = true
                if math.abs(dest_pos.Y - hrp.Position.Y) > 6 then
                    pcall(function()
                        hrp.CFrame = hrp.CFrame + Vector3.new(0, math.clamp(dest_pos.Y - hrp.Position.Y, -10, 10), 0)
                    end)
                end
                ak_stuck_t = now
            end
        else
            ak_stuck_t = now
        end
    else
        ak_stuck_t = now
    end
    ak_last_pos = hrp.Position

    if hum.MoveTo then
        pcall(function() hum:MoveTo(hrp.Position + chosen_dir * 16) end)
    else
        pcall(function() hum:Move(chosen_dir, false) end)
    end
end

local function pick_easiest_target(hrp, now)
    if selected_target then
        local ok_v, ch, phrp = is_valid_prey(selected_target)
        if ok_v and (not recent_stab[selected_target] or now - recent_stab[selected_target] >= 6.0) then
            return selected_target, ch, phrp
        end
    end

    local candidates = {}
    for _, p in ipairs(Players:GetPlayers()) do
        local ok_v, ch, phrp = is_valid_prey(p)
        if ok_v then
            candidates[#candidates + 1] = { plr = p, char = ch, hrp = phrp }
        end
    end

    local best_c, best_score = nil, math.huge
    for _, c in ipairs(candidates) do
        if not recent_stab[c.plr] or (now - recent_stab[c.plr] >= 6.0) then
            -- Count nearby witnesses within 28 studs
            local witnesses = 0
            for _, other in ipairs(candidates) do
                if other.plr ~= c.plr and (other.hrp.Position - c.hrp.Position).Magnitude <= 28 then
                    witnesses = witnesses + 1
                end
            end
            local ok_ge, ge = pcall(function() return c.plr:GetAttribute("GunEnabled") end)
            local has_gun = (c.char:FindFirstChild("GunAccessory") ~= nil) or (ok_ge and ge == true)
            local dist = (c.hrp.Position - hrp.Position).Magnitude
            local score = (witnesses * 120) + (has_gun and 50 or 0) + (dist * 0.4)
            if score < best_score then
                best_score = score
                best_c = c
            end
        end
    end

    if best_c then
        return best_c.plr, best_c.char, best_c.hrp
    end
    return nil
end

local function apply_auto_kill_tick()
    if not CFG.auto_kill or in_intermission or not lp_has_knife_equipped() then
        stop_auto_kill()
        return
    end
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp or hum.Health <= 0 then
        stop_auto_kill()
        return
    end

    ak_active = true
    local now = os.clock()

    if ak_state == "ALIBI_WAIT" then
        ak_restore_motion(hum, hrp)
        if now >= ak_alibi_until then
            ak_state = "IDLE"
        else
            return
        end
    end

    if ak_state == "FLEE" then
        local kill_origin = ak_kill_pos or hrp.Position
        local flee_pos = nil
        local best_d = -1
        for _, p in ipairs(Players:GetPlayers()) do
            local ok_v, _, phrp = is_valid_prey(p)
            if ok_v and (not recent_stab[p] or now - recent_stab[p] >= 6.0) then
                local d = (phrp.Position - kill_origin).Magnitude
                if d > best_d then
                    best_d = d
                    flee_pos = phrp.Position
                end
            end
        end
        if not flee_pos or best_d < 45 then
            local away = Vector3.new(hrp.Position.X - kill_origin.X, 0, hrp.Position.Z - kill_origin.Z)
            away = (away.Magnitude > 0.1) and away.Unit or Vector3.new(1, 0, 0)
            flee_pos = kill_origin + away * 75
        end

        local dist_from_kill = (hrp.Position - kill_origin).Magnitude
        local dist_to_flee = (hrp.Position - flee_pos).Magnitude
        if (dist_from_kill >= 55 and (dist_to_flee <= 16 or now - ak_flee_start >= 1.6)) or (now - ak_flee_start >= 2.8) then
            ak_state = "ALIBI_WAIT"
            ak_alibi_until = now + 3.0
            ak_kill_pos = nil
            ak_restore_motion(hum, hrp)
            if show_toast then
                show_toast("SAFE ALIBI", "WAIT 3s", Color3.fromRGB(55, 225, 145))
            end
            return
        else
            steer_and_move(char, hum, hrp, flee_pos)
            return
        end
    end

    -- CHASE: pick easiest isolated unarmed target
    local target_plr, target_char, target_hrp = pick_easiest_target(hrp, now)
    if not target_plr then
        ak_restore_motion(hum, hrp)
        ak_state = "IDLE"
        return
    end

    ak_state = "CHASE"
    local dist = (target_hrp.Position - hrp.Position).Magnitude
    if dist > 5.2 then
        steer_and_move(char, hum, hrp, target_hrp.Position)
    elseif now - ak_last_stab >= 0.65 then
        ak_last_stab = now
        recent_stab[target_plr] = now
        -- Face target and strike
        pcall(function()
            local look_pt = Vector3.new(target_hrp.Position.X, hrp.Position.Y, target_hrp.Position.Z)
            if CFrame.lookAt then
                hrp.CFrame = CFrame.lookAt(hrp.Position, look_pt)
            end
        end)
        for _, t in ipairs(char:GetChildren()) do
            if t:IsA("Tool") and t.Name:lower():find("knife", 1, true) and t.Activate then
                pcall(function() t:Activate() end)
            end
        end
        local stab_fn = resolve("Combat.RequestKnifeStab")
        local t_head = target_char:FindFirstChild("Head") or target_hrp
        if stab_fn and stab_fn:IsA("RemoteFunction") then
            task_spawn(function() pcall(function() stab_fn:InvokeServer(target_char) end) end)
            task_spawn(function() pcall(function() stab_fn:InvokeServer(target_plr) end) end)
            task_spawn(function() pcall(function() stab_fn:InvokeServer(t_head, t_head.Position) end) end)
            task_spawn(function() pcall(function() stab_fn:InvokeServer() end) end)
        end

        ak_kill_pos = target_hrp.Position
        ak_flee_start = now
        ak_state = "FLEE"
        if show_toast then
            show_toast("STAB -> FLEE!", get_visible_name(target_plr, target_char), Color3.fromRGB(255, 195, 65))
        end
    end
end

-- ========== MAIN LOOP ==========
local sun_spin_targets = {}
local last_tick = -1
local last_state_scan = -1
local function main_tick(dt)
    if destroyed then return end
    CAM = workspace.CurrentCamera or CAM

    for _, spin in ipairs(sun_spin_targets) do
        if spin and spin.Parent then
            spin.Rotation = ((spin.Rotation or 0) + (dt or 0.016) * 24) % 360
        end
    end

    local now = os.clock()
    if now - last_tick < 1 / 60 then return end
    last_tick = now

    if now - last_state_scan >= 0.25 then
        last_state_scan = now
        local ok_det, new_inter = pcall(detect_intermission)
        if ok_det and new_inter ~= in_intermission then
            in_intermission = new_inter
            reset_esp_round_state()
            if show_toast and (CFG.esp_innocent or CFG.esp_murderer) then
                if in_intermission then
                    show_toast("Intermission", "ESP OFF", Color3.fromRGB(255, 195, 65))
                else
                    show_toast("New Game", "ESP ON", Color3.fromRGB(55, 225, 145))
                end
            end
        end
    end

    if in_intermission then
        if next(murderer_set) ~= nil or next(esp_cache) ~= nil then
            reset_esp_round_state()
        end
    else
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and plr.Character then
                pcall(check_knife, plr, plr.Character)
            end
        end

        if CFG.esp_innocent or CFG.esp_murderer then
            for plr in pairs(esp_cache) do
                if not plr or not plr.Parent then destroy_esp(plr) end
            end
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LP and plr.Character then
                    local is_m = murderer_set[plr] == true
                    local show = (is_m and CFG.esp_murderer) or ((not is_m) and CFG.esp_innocent)
                    if show then
                        pcall(draw_esp, plr, plr.Character, is_m)
                    else
                        local e = esp_cache[plr]
                        if e then hide_esp(e) end
                    end
                end
            end
        else
            for plr in pairs(esp_cache) do destroy_esp(plr) end
        end
    end

    pcall(apply_auto_kill_tick)
    pcall(apply_speed)
    pcall(apply_noclip_tick)
    pcall(apply_jump)
    pcall(apply_blackout_tick)
    pcall(apply_anti_murderer_tick)
end

track_conn(RunService.Heartbeat:Connect(function(dt)
    pcall(main_tick, dt)
end))

if RunService.Stepped then
    track_conn(RunService.Stepped:Connect(function()
        if destroyed or (not CFG.noclip and not ak_active) then return end
        local char = LP.Character
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end))
end

track_conn(Players.PlayerRemoving:Connect(function(plr)
    destroy_esp(plr)
    murderer_set[plr] = nil
end))

track_conn(LP.CharacterAdded:Connect(function()
    task_wait(0.5)
    saved_walkspeed = nil
    saved_jumppower = nil
    saved_use_jp = nil
end))

-- ========== COMPACT STYLISH SOLAR-VIOLET UI ==========
local gui = Instance.new("ScreenGui")
gui.Name = "SOS_HUB"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 1000
gui.Parent = get_safe_gui_parent()

local BG          = Color3.fromRGB(12, 13, 20)
local BG2         = Color3.fromRGB(20, 22, 33)
local BG3         = Color3.fromRGB(29, 32, 48)
local ACCENT      = Color3.fromRGB(145, 85, 255)
local SOLAR_GOLD  = Color3.fromRGB(255, 195, 65)
local SOLAR_CORAL = Color3.fromRGB(255, 105, 140)
local TXT         = Color3.fromRGB(245, 247, 255)
local MUTED       = Color3.fromRGB(145, 154, 180)
local GREEN       = Color3.fromRGB(55, 225, 145)
local RED         = Color3.fromRGB(255, 85, 105)

local function tween(obj, dur, props, style, dir)
    local tw = TweenService:Create(
        obj,
        TweenInfo.new(dur, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props
    )
    tw:Play()
    return tw
end

-- Click Ripple FX (lightweight, never blocks button clicks or uses UIScale)
local function add_ripple_fx(btn, ripple_host)
    local host = ripple_host or btn
    host.ClipsDescendants = true
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local ripple = Instance.new("Frame")
            ripple.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            ripple.BackgroundTransparency = 0.74
            ripple.BorderSizePixel = 0
            ripple.ZIndex = (host.ZIndex or 1) + 4
            ripple.AnchorPoint = Vector2.new(0.5, 0.5)
            local rx = input.Position.X - host.AbsolutePosition.X
            local ry = input.Position.Y - host.AbsolutePosition.Y
            ripple.Position = UDim2.new(0, rx, 0, ry)
            ripple.Size = UDim2.new(0, 6, 0, 6)
            ripple.Parent = host
            local rc = Instance.new("UICorner")
            rc.CornerRadius = UDim.new(1, 0)
            rc.Parent = ripple
            local max_d = math.max(host.AbsoluteSize.X, host.AbsoluteSize.Y, 36) * 1.6
            local tw = tween(ripple, 0.3, {
                Size = UDim2.new(0, max_d, 0, max_d),
                BackgroundTransparency = 1
            })
            tw.Completed:Connect(function()
                if ripple and ripple.Parent then ripple:Destroy() end
            end)
        end
    end)
end

-- Logo Builder: Uses decoded Base64 PNG via getcustomasset if supported, with geometric Sun fallback
local function create_logo_badge(parent, px)
    local box = Instance.new("Frame")
    box.Size = UDim2.new(0, px, 0, px)
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Parent = parent

    if LOGO_ASSET then
        local img = Instance.new("ImageLabel")
        img.Size = UDim2.new(1, 0, 1, 0)
        img.BackgroundTransparency = 1
        img.Image = LOGO_ASSET
        img.ScaleType = Enum.ScaleType.Fit
        img.ZIndex = box.ZIndex + 2
        img.Parent = box
        sun_spin_targets[#sun_spin_targets + 1] = img
        return box
    end

    -- Fallback geometric Sun Icon if executor lacks getcustomasset
    box.BackgroundTransparency = 0
    box.BackgroundColor3 = Color3.fromRGB(22, 20, 36)
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = box
    local bstroke = Instance.new("UIStroke"); bstroke.Thickness = 1.4; bstroke.Color = SOLAR_GOLD; bstroke.Parent = box

    local rays = Instance.new("Frame")
    rays.Size = UDim2.new(1, 0, 1, 0)
    rays.BackgroundTransparency = 1
    rays.Parent = box
    sun_spin_targets[#sun_spin_targets + 1] = rays
    for deg = 0, 135, 45 do
        local rbar = Instance.new("Frame")
        rbar.AnchorPoint = Vector2.new(0.5, 0.5)
        rbar.Position = UDim2.new(0.5, 0, 0.5, 0)
        rbar.Size = UDim2.new(0.76, 0, 0.11, 0)
        rbar.Rotation = deg
        rbar.BackgroundColor3 = SOLAR_GOLD
        rbar.BorderSizePixel = 0
        rbar.ZIndex = box.ZIndex + 1
        rbar.Parent = rays
        local rrc = Instance.new("UICorner"); rrc.CornerRadius = UDim.new(1, 0); rrc.Parent = rbar
    end
    local core = Instance.new("Frame")
    core.AnchorPoint = Vector2.new(0.5, 0.5)
    core.Position = UDim2.new(0.5, 0, 0.5, 0)
    core.Size = UDim2.new(0.46, 0, 0.46, 0)
    core.BackgroundColor3 = SOLAR_CORAL
    core.BorderSizePixel = 0
    core.ZIndex = box.ZIndex + 2
    core.Parent = box
    local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(1, 0); cc.Parent = core
    return box
end

-- Executor-Safe Mobile+PC Draggable (no InputObject == equality dependency)
local function make_draggable(handle, target, on_click)
    local dragging = false
    local drag_type = nil
    local start_pos = nil
    local last_pos = nil
    local target_start = nil
    local moved = false

    handle.InputBegan:Connect(function(input)
        local ut = input.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
            dragging = true
            drag_type = ut
            start_pos = input.Position
            last_pos = input.Position
            target_start = target.Position
            moved = false
        end
    end)

    track_conn(UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        local ut = input.UserInputType
        if drag_type == Enum.UserInputType.MouseButton1 then
            if ut ~= Enum.UserInputType.MouseMovement then return end
        elseif drag_type == Enum.UserInputType.Touch then
            if ut ~= Enum.UserInputType.Touch then return end
            if (input.Position - last_pos).Magnitude > 140 then return end
        else
            return
        end

        last_pos = input.Position
        local delta = input.Position - start_pos
        if delta.Magnitude >= 6 then
            moved = true
        end
        local vp = CAM and CAM.ViewportSize or Vector2.new(800, 480)
        local sz = target.AbsoluteSize
        local new_x = math.clamp(target_start.X.Offset + delta.X, 4, math.max(4, vp.X - sz.X - 4))
        local new_y = math.clamp(target_start.Y.Offset + delta.Y, 4, math.max(4, vp.Y - sz.Y - 4))
        target.Position = UDim2.new(0, new_x, 0, new_y)
    end))

    track_conn(UserInputService.InputEnded:Connect(function(input)
        if not dragging then return end
        local ut = input.UserInputType
        if drag_type == Enum.UserInputType.MouseButton1 then
            if ut ~= Enum.UserInputType.MouseButton1 then return end
        elseif drag_type == Enum.UserInputType.Touch then
            if ut ~= Enum.UserInputType.Touch then return end
            if (input.Position - last_pos).Magnitude > 140 then return end
        else
            return
        end

        dragging = false
        drag_type = nil
        if not moved and on_click then
            on_click()
        end
    end))

    if UserInputService.WindowFocusReleased then
        track_conn(UserInputService.WindowFocusReleased:Connect(function()
            dragging = false
            drag_type = nil
        end))
    end
end

-- ========== TOAST NOTIFICATIONS ==========
local toast_holder = Instance.new("Frame")
toast_holder.Name = "ToastHolder"
toast_holder.AnchorPoint = Vector2.new(0.5, 0)
toast_holder.Position = UDim2.new(0.5, 0, 0, 8)
toast_holder.Size = UDim2.new(0, 196, 0, 140)
toast_holder.BackgroundTransparency = 1
toast_holder.ZIndex = 50
toast_holder.Parent = gui

local toast_layout = Instance.new("UIListLayout")
toast_layout.SortOrder = Enum.SortOrder.LayoutOrder
toast_layout.Padding = UDim.new(0, 4)
toast_layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
toast_layout.VerticalAlignment = Enum.VerticalAlignment.Top
toast_layout.Parent = toast_holder

local toast_order = 0
show_toast = function(title, status_txt, accent_col)
    if destroyed then return end
    toast_order = toast_order + 1
    local col = accent_col or ACCENT

    local card = Instance.new("Frame")
    card.LayoutOrder = toast_order
    card.Size = UDim2.new(0, 190, 0, 0)
    card.BackgroundColor3 = BG
    card.BackgroundTransparency = 0.06
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.ZIndex = 51
    card.Parent = toast_holder

    local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 9); cc.Parent = card
    local cs = Instance.new("UIStroke"); cs.Color = col; cs.Thickness = 1.2; cs.Transparency = 0.3; cs.Parent = card

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 1, -8)
    bar.Position = UDim2.new(0, 5, 0, 4)
    bar.BackgroundColor3 = col
    bar.BorderSizePixel = 0
    bar.ZIndex = 52
    bar.Parent = card
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = bar

    local t_lbl = Instance.new("TextLabel")
    t_lbl.BackgroundTransparency = 1
    t_lbl.Text = title
    t_lbl.TextColor3 = TXT
    t_lbl.Font = Enum.Font.GothamBold
    t_lbl.TextSize = 10
    t_lbl.TextXAlignment = Enum.TextXAlignment.Left
    t_lbl.Size = UDim2.new(1, -66, 1, 0)
    t_lbl.Position = UDim2.new(0, 13, 0, 0)
    t_lbl.ZIndex = 52
    t_lbl.Parent = card

    local badge = Instance.new("Frame")
    badge.AnchorPoint = Vector2.new(1, 0.5)
    badge.Position = UDim2.new(1, -6, 0.5, 0)
    badge.Size = UDim2.new(0, 44, 0, 16)
    badge.BackgroundColor3 = col
    badge.BackgroundTransparency = 0.8
    badge.BorderSizePixel = 0
    badge.ZIndex = 52
    badge.Parent = card
    local brc = Instance.new("UICorner"); brc.CornerRadius = UDim.new(1, 0); brc.Parent = badge

    local s_lbl = Instance.new("TextLabel")
    s_lbl.BackgroundTransparency = 1
    s_lbl.Size = UDim2.new(1, 0, 1, 0)
    s_lbl.Text = status_txt
    s_lbl.TextColor3 = col
    s_lbl.Font = Enum.Font.GothamBlack
    s_lbl.TextSize = 8
    s_lbl.ZIndex = 53
    s_lbl.Parent = badge

    tween(card, 0.18, { Size = UDim2.new(0, 190, 0, 26) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    task_delay(1.35, function()
        if not card or not card.Parent then return end
        local tw = tween(card, 0.18, { Size = UDim2.new(0, 190, 0, 0), BackgroundTransparency = 1 })
        tween(cs, 0.18, { Transparency = 1 })
        tw.Completed:Connect(function()
            if card and card.Parent then card:Destroy() end
        end)
    end)
end

-- ========== ULTRA-COMPACT MAIN WINDOW (214 x 248) ==========
local BASE_W, BASE_H = 214, 248

local main = Instance.new("Frame")
main.Name = "MainHub"
main.Size = UDim2.new(0, BASE_W, 0, BASE_H)
main.BackgroundColor3 = BG
main.BorderSizePixel = 0
main.Active = true
main.Draggable = false
main.ClipsDescendants = true
main.ZIndex = 10
main.Parent = gui

local mc = Instance.new("UICorner"); mc.CornerRadius = UDim.new(0, 12); mc.Parent = main

local mstroke = Instance.new("UIStroke")
mstroke.Color = Color3.fromRGB(255, 255, 255)
mstroke.Thickness = 1.4
mstroke.Transparency = 0.25
mstroke.Parent = main
local msgrad = Instance.new("UIGradient")
msgrad.Color = ColorSequence.new(SOLAR_GOLD, ACCENT)
msgrad.Rotation = 35
msgrad.Parent = mstroke

local top_bar = Instance.new("Frame")
top_bar.Size = UDim2.new(1, 0, 0, 3)
top_bar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
top_bar.BorderSizePixel = 0
top_bar.ZIndex = 12
top_bar.Parent = main
local tbg = Instance.new("UIGradient")
tbg.Color = ColorSequence.new(SOLAR_GOLD, ACCENT)
tbg.Parent = top_bar

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 38)
header.Position = UDim2.new(0, 0, 0, 3)
header.BackgroundColor3 = BG
header.BorderSizePixel = 0
header.ZIndex = 11
header.Parent = main

local header_sep = Instance.new("Frame")
header_sep.Size = UDim2.new(1, -16, 0, 1)
header_sep.Position = UDim2.new(0, 8, 1, -1)
header_sep.BackgroundColor3 = Color3.fromRGB(36, 40, 60)
header_sep.BorderSizePixel = 0
header_sep.ZIndex = 11
header_sep.Parent = header

-- Embedded Sun Logo inside Header
local header_logo = create_logo_badge(header, 24)
header_logo.Position = UDim2.new(0, 8, 0.5, -12)
header_logo.ZIndex = 12

local title_lbl = Instance.new("TextLabel")
title_lbl.BackgroundTransparency = 1
title_lbl.Text = "SOS HUB"
title_lbl.TextColor3 = TXT
title_lbl.Font = Enum.Font.GothamBlack
title_lbl.TextSize = 12
title_lbl.TextXAlignment = Enum.TextXAlignment.Left
title_lbl.Size = UDim2.new(1, -104, 0, 15)
title_lbl.Position = UDim2.new(0, 37, 0, 5)
title_lbl.ZIndex = 12
title_lbl.Parent = header

local sub_lbl = Instance.new("TextLabel")
sub_lbl.BackgroundTransparency = 1
sub_lbl.Text = "MADE BY SATYAM"
sub_lbl.TextColor3 = SOLAR_GOLD
sub_lbl.Font = Enum.Font.GothamBold
sub_lbl.TextSize = 8
sub_lbl.TextXAlignment = Enum.TextXAlignment.Left
sub_lbl.Size = UDim2.new(1, -104, 0, 11)
sub_lbl.Position = UDim2.new(0, 37, 0, 20)
sub_lbl.ZIndex = 12
sub_lbl.Parent = header

-- Dedicated invisible TextButton drag handle on left side of header (leaves buttons untouched!)
local drag_btn = Instance.new("TextButton")
drag_btn.Name = "DragHandle"
drag_btn.Size = UDim2.new(1, -64, 1, 0)
drag_btn.Position = UDim2.new(0, 0, 0, 0)
drag_btn.BackgroundTransparency = 1
drag_btn.Text = ""
drag_btn.AutoButtonColor = false
drag_btn.ZIndex = 16
drag_btn.Parent = header

local function icon_btn(text, x, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 24, 0, 24)
    b.Position = UDim2.new(1, x, 0.5, -12)
    b.BackgroundColor3 = BG2
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = color or MUTED
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.AutoButtonColor = false
    b.ZIndex = 20
    b.Parent = header
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = b
    local bs = Instance.new("UIStroke"); bs.Color = Color3.fromRGB(52, 56, 80); bs.Thickness = 1; bs.Parent = b
    b.MouseEnter:Connect(function() tween(b, 0.12, { BackgroundColor3 = BG3 }) end)
    b.MouseLeave:Connect(function() tween(b, 0.12, { BackgroundColor3 = BG2 }) end)
    add_ripple_fx(b)
    return b
end

local min_btn = icon_btn("-", -58, SOLAR_GOLD)
local close_btn = icon_btn("X", -30, RED)

-- Compact Tab Bar (MAIN | KILL)
local tab_bar = Instance.new("Frame")
tab_bar.Name = "TabBar"
tab_bar.Size = UDim2.new(1, -16, 0, 20)
tab_bar.Position = UDim2.new(0, 8, 0, 42)
tab_bar.BackgroundColor3 = BG2
tab_bar.BorderSizePixel = 0
tab_bar.ZIndex = 12
tab_bar.Parent = main
local tbc = Instance.new("UICorner"); tbc.CornerRadius = UDim.new(0, 6); tbc.Parent = tab_bar

local function mk_tab_btn(text, x_scale)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.5, -2, 1, -2)
    b.Position = UDim2.new(x_scale, 1, 0, 1)
    b.BackgroundColor3 = BG2
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = MUTED
    b.Font = Enum.Font.GothamBlack
    b.TextSize = 9
    b.AutoButtonColor = false
    b.ZIndex = 13
    b.Parent = tab_bar
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 5); c.Parent = b
    return b
end

local tab_main_btn = mk_tab_btn("MAIN", 0)
local tab_kill_btn = mk_tab_btn("KILL", 0.5)

-- Scrollable Body (MAIN tab)
local body = Instance.new("ScrollingFrame")
body.Name = "Body"
body.Size = UDim2.new(1, 0, 1, -82)
body.Position = UDim2.new(0, 0, 0, 64)
body.BackgroundTransparency = 1
body.BorderSizePixel = 0
body.ScrollBarThickness = 2
body.ScrollBarImageColor3 = ACCENT
body.CanvasSize = UDim2.new(0, 0, 0, 0)
body.AutomaticCanvasSize = Enum.AutomaticSize.Y
body.ZIndex = 11
body.Parent = main

local body_pad = Instance.new("UIPadding")
body_pad.PaddingTop = UDim.new(0, 5)
body_pad.PaddingBottom = UDim.new(0, 6)
body_pad.PaddingLeft = UDim.new(0, 8)
body_pad.PaddingRight = UDim.new(0, 8)
body_pad.Parent = body

local body_list = Instance.new("UIListLayout")
body_list.SortOrder = Enum.SortOrder.LayoutOrder
body_list.Padding = UDim.new(0, 4)
body_list.Parent = body

-- Footer
local footer = Instance.new("Frame")
footer.Size = UDim2.new(1, 0, 0, 18)
footer.Position = UDim2.new(0, 0, 1, -18)
footer.BackgroundColor3 = Color3.fromRGB(16, 17, 26)
footer.BorderSizePixel = 0
footer.ZIndex = 12
footer.Parent = main

local footer_dot = Instance.new("Frame")
footer_dot.Size = UDim2.new(0, 5, 0, 5)
footer_dot.Position = UDim2.new(0, 8, 0.5, -2)
footer_dot.BackgroundColor3 = GREEN
footer_dot.BorderSizePixel = 0
footer_dot.ZIndex = 13
footer_dot.Parent = footer
local fdc = Instance.new("UICorner"); fdc.CornerRadius = UDim.new(1, 0); fdc.Parent = footer_dot

local footer_status = Instance.new("TextLabel")
footer_status.BackgroundTransparency = 1
footer_status.Text = "READY"
footer_status.TextColor3 = MUTED
footer_status.Font = Enum.Font.GothamBold
footer_status.TextSize = 7
footer_status.TextXAlignment = Enum.TextXAlignment.Left
footer_status.Size = UDim2.new(0.4, -14, 1, 0)
footer_status.Position = UDim2.new(0, 16, 0, 0)
footer_status.ZIndex = 13
footer_status.Parent = footer

local watermark = Instance.new("TextLabel")
watermark.BackgroundTransparency = 1
watermark.Text = "MADE BY SATYAM"
watermark.TextColor3 = SOLAR_GOLD
watermark.Font = Enum.Font.GothamBold
watermark.TextSize = 7
watermark.TextXAlignment = Enum.TextXAlignment.Right
watermark.Size = UDim2.new(0.6, -8, 1, 0)
watermark.Position = UDim2.new(0.4, 0, 0, 0)
watermark.ZIndex = 13
watermark.Parent = footer

-- ========== COMPACT CONTROLS ==========
local layout_order = 0
local function next_order()
    layout_order = layout_order + 1
    return layout_order
end

local function section(title)
    local lbl = Instance.new("TextLabel")
    lbl.LayoutOrder = next_order()
    lbl.BackgroundTransparency = 1
    lbl.Text = " " .. string.upper(title)
    lbl.TextColor3 = SOLAR_GOLD
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = 8
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Size = UDim2.new(1, 0, 0, 12)
    lbl.ZIndex = 12
    lbl.Parent = body
    return lbl
end

local function toggle_row(label, initial, callback)
    local row = Instance.new("Frame")
    row.LayoutOrder = next_order()
    row.Size = UDim2.new(1, 0, 0, 28)
    row.BackgroundColor3 = BG2
    row.BorderSizePixel = 0
    row.ZIndex = 12
    row.Parent = body
    local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 7); rc.Parent = row
    local rstroke = Instance.new("UIStroke"); rstroke.Color = Color3.fromRGB(40, 44, 64); rstroke.Thickness = 1; rstroke.Parent = row

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 4, 0, 12)
    dot.Position = UDim2.new(0, 6, 0.5, -6)
    dot.BackgroundColor3 = Color3.fromRGB(55, 60, 84)
    dot.BorderSizePixel = 0
    dot.ZIndex = 13
    dot.Parent = row
    local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(1, 0); dc.Parent = dot

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = TXT
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Size = UDim2.new(1, -56, 1, 0)
    lbl.Position = UDim2.new(0, 15, 0, 0)
    lbl.ZIndex = 13
    lbl.Parent = row

    local sw = Instance.new("Frame")
    sw.Size = UDim2.new(0, 32, 0, 16)
    sw.Position = UDim2.new(1, -38, 0.5, -8)
    sw.BackgroundColor3 = BG3
    sw.BorderSizePixel = 0
    sw.ZIndex = 13
    sw.Parent = row
    local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(1, 0); sc.Parent = sw

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 12, 0, 12)
    knob.Position = UDim2.new(0, 2, 0.5, -6)
    knob.BackgroundColor3 = TXT
    knob.BorderSizePixel = 0
    knob.ZIndex = 14
    knob.Parent = sw
    local kc = Instance.new("UICorner"); kc.CornerRadius = UDim.new(1, 0); kc.Parent = knob

    local state = initial
    local function apply(instant)
        local target_pos = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
        local target_sw  = state and ACCENT or BG3
        local target_dot = state and GREEN or Color3.fromRGB(55, 60, 84)
        local target_str = state and ACCENT or Color3.fromRGB(40, 44, 64)
        local target_bg  = state and Color3.fromRGB(27, 25, 44) or BG2
        if instant then
            knob.Position = target_pos
            sw.BackgroundColor3 = target_sw
            dot.BackgroundColor3 = target_dot
            rstroke.Color = target_str
            row.BackgroundColor3 = target_bg
        else
            tween(knob, 0.16, { Position = target_pos }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            tween(sw, 0.16, { BackgroundColor3 = target_sw })
            tween(dot, 0.16, { BackgroundColor3 = target_dot })
            tween(rstroke, 0.16, { Color = target_str })
            tween(row, 0.16, { BackgroundColor3 = target_bg })
        end
    end
    apply(true)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.ZIndex = 15
    btn.Parent = row
    add_ripple_fx(btn, row)

    btn.MouseButton1Click:Connect(function()
        state = not state
        apply(false)
        if callback then callback(state) end
        show_toast(label, state and "ON" or "OFF", state and GREEN or RED)
    end)

    return state
end

local function slider_row(label, min_v, max_v, initial, callback)
    local row = Instance.new("Frame")
    row.LayoutOrder = next_order()
    row.Size = UDim2.new(1, 0, 0, 34)
    row.BackgroundColor3 = BG2
    row.BorderSizePixel = 0
    row.ZIndex = 12
    row.Parent = body
    local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 7); rc.Parent = row
    local rstroke = Instance.new("UIStroke"); rstroke.Color = Color3.fromRGB(40, 44, 64); rstroke.Thickness = 1; rstroke.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = TXT
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Size = UDim2.new(1, -50, 0, 14)
    lbl.Position = UDim2.new(0, 8, 0, 4)
    lbl.ZIndex = 13
    lbl.Parent = row

    local val_lbl = Instance.new("TextLabel")
    val_lbl.BackgroundTransparency = 1
    val_lbl.Text = tostring(initial)
    val_lbl.TextColor3 = SOLAR_GOLD
    val_lbl.Font = Enum.Font.GothamBlack
    val_lbl.TextSize = 10
    val_lbl.TextXAlignment = Enum.TextXAlignment.Right
    val_lbl.Size = UDim2.new(0, 42, 0, 14)
    val_lbl.Position = UDim2.new(1, -48, 0, 4)
    val_lbl.ZIndex = 13
    val_lbl.Parent = row

    local bar_track = Instance.new("Frame")
    bar_track.Size = UDim2.new(1, -16, 0, 4)
    bar_track.Position = UDim2.new(0, 8, 0, 23)
    bar_track.BackgroundColor3 = BG3
    bar_track.BorderSizePixel = 0
    bar_track.ZIndex = 13
    bar_track.Parent = row
    local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(1, 0); tc.Parent = bar_track

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    fill.BorderSizePixel = 0
    fill.ZIndex = 14
    fill.Parent = bar_track
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = fill
    local fg = Instance.new("UIGradient"); fg.Color = ColorSequence.new(SOLAR_GOLD, ACCENT); fg.Parent = fill

    local thumb = Instance.new("Frame")
    thumb.AnchorPoint = Vector2.new(0.5, 0.5)
    thumb.Position = UDim2.new(1, 0, 0.5, 0)
    thumb.Size = UDim2.new(0, 10, 0, 10)
    thumb.BackgroundColor3 = TXT
    thumb.BorderSizePixel = 0
    thumb.ZIndex = 15
    thumb.Parent = fill
    local thc = Instance.new("UICorner"); thc.CornerRadius = UDim.new(1, 0); thc.Parent = thumb

    local current = initial
    local function set_ui(v)
        local alpha = (v - min_v) / (max_v - min_v)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        val_lbl.Text = tostring(math.floor(v + 0.5))
    end
    set_ui(current)

    local dragging = false
    local drag_type = nil
    local last_pos = nil
    local function update_from_pos(x)
        local abs_x = bar_track.AbsolutePosition.X
        local abs_w = bar_track.AbsoluteSize.X
        if abs_w <= 0 then return end
        local alpha = math.clamp((x - abs_x) / abs_w, 0, 1)
        current = min_v + alpha * (max_v - min_v)
        set_ui(current)
        if callback then callback(current) end
    end

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.new(1, 0, 1, 0)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.AutoButtonColor = false
    hit.ZIndex = 16
    hit.Parent = row

    hit.InputBegan:Connect(function(input)
        local ut = input.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
            dragging = true
            drag_type = ut
            last_pos = input.Position
            body.ScrollingEnabled = false
            tween(thumb, 0.1, { Size = UDim2.new(0, 13, 0, 13) })
            update_from_pos(input.Position.X)
        end
    end)

    track_conn(UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        local ut = input.UserInputType
        if drag_type == Enum.UserInputType.MouseButton1 then
            if ut ~= Enum.UserInputType.MouseMovement then return end
        elseif drag_type == Enum.UserInputType.Touch then
            if ut ~= Enum.UserInputType.Touch then return end
            if (input.Position - last_pos).Magnitude > 140 then return end
        else
            return
        end
        last_pos = input.Position
        update_from_pos(input.Position.X)
    end))

    track_conn(UserInputService.InputEnded:Connect(function(input)
        if not dragging then return end
        local ut = input.UserInputType
        if drag_type == Enum.UserInputType.MouseButton1 then
            if ut ~= Enum.UserInputType.MouseButton1 then return end
        elseif drag_type == Enum.UserInputType.Touch then
            if ut ~= Enum.UserInputType.Touch then return end
            if (input.Position - last_pos).Magnitude > 140 then return end
        else
            return
        end
        dragging = false
        drag_type = nil
        body.ScrollingEnabled = true
        tween(thumb, 0.12, { Size = UDim2.new(0, 10, 0, 10) })
    end))

    if UserInputService.WindowFocusReleased then
        track_conn(UserInputService.WindowFocusReleased:Connect(function()
            if dragging then
                dragging = false
                drag_type = nil
                body.ScrollingEnabled = true
            end
        end))
    end

    return current
end

-- All original options kept
section("Visuals")
toggle_row("ESP Innocent", CFG.esp_innocent, function(v) CFG.esp_innocent = v end)
toggle_row("ESP Murderer", CFG.esp_murderer, function(v) CFG.esp_murderer = v end)

section("Movement")
toggle_row("Speed Hack", CFG.speed_hack, function(v) CFG.speed_hack = v end)
slider_row("Speed", 16, 300, CFG.speed_value, function(v) CFG.speed_value = v end)
toggle_row("Noclip", CFG.noclip, function(v)
    CFG.noclip = v
    if not v then restore_noclip() end
end)
toggle_row("Jump Power", CFG.jump_hack, function(v) CFG.jump_hack = v end)
slider_row("Jump", 50, 500, CFG.jump_value, function(v) CFG.jump_value = v end)

section("Defense")
toggle_row("Anti-Blackout", CFG.anti_blackout, function(v)
    CFG.anti_blackout = v
    if not v then restore_blackout() end
end)
toggle_row("Anti-Murderer", CFG.anti_murderer, function(v) CFG.anti_murderer = v end)

-- ========== KILL TAB (SELECT PLAYER & SILENT KILL) ==========
local kill_page = Instance.new("Frame")
kill_page.Name = "KillPage"
kill_page.Size = UDim2.new(1, 0, 1, -82)
kill_page.Position = UDim2.new(0, 0, 0, 64)
kill_page.BackgroundTransparency = 1
kill_page.Visible = false
kill_page.ZIndex = 11
kill_page.Parent = main

local sel_bar = Instance.new("Frame")
sel_bar.Size = UDim2.new(1, -16, 0, 24)
sel_bar.Position = UDim2.new(0, 8, 0, 3)
sel_bar.BackgroundColor3 = BG2
sel_bar.BorderSizePixel = 0
sel_bar.ZIndex = 12
sel_bar.Parent = kill_page
local sbc = Instance.new("UICorner"); sbc.CornerRadius = UDim.new(0, 6); sbc.Parent = sel_bar

local sel_lbl = Instance.new("TextLabel")
sel_lbl.BackgroundTransparency = 1
sel_lbl.Text = "Target: None"
sel_lbl.TextColor3 = SOLAR_GOLD
sel_lbl.Font = Enum.Font.GothamBold
sel_lbl.TextSize = 9
sel_lbl.TextXAlignment = Enum.TextXAlignment.Left
sel_lbl.Size = UDim2.new(1, -60, 1, 0)
sel_lbl.Position = UDim2.new(0, 8, 0, 0)
sel_lbl.ZIndex = 13
sel_lbl.Parent = sel_bar

local refresh_btn = Instance.new("TextButton")
refresh_btn.Size = UDim2.new(0, 48, 0, 18)
refresh_btn.Position = UDim2.new(1, -51, 0.5, -9)
refresh_btn.BackgroundColor3 = BG3
refresh_btn.BorderSizePixel = 0
refresh_btn.Text = "REFRESH"
refresh_btn.TextColor3 = TXT
refresh_btn.Font = Enum.Font.GothamBlack
refresh_btn.TextSize = 7
refresh_btn.AutoButtonColor = false
refresh_btn.ZIndex = 14
refresh_btn.Parent = sel_bar
local rfc = Instance.new("UICorner"); rfc.CornerRadius = UDim.new(0, 5); rfc.Parent = refresh_btn

local plr_scroll = Instance.new("ScrollingFrame")
plr_scroll.Name = "PlayerList"
plr_scroll.Size = UDim2.new(1, -16, 1, -86)
plr_scroll.Position = UDim2.new(0, 8, 0, 30)
plr_scroll.BackgroundTransparency = 1
plr_scroll.BorderSizePixel = 0
plr_scroll.ScrollBarThickness = 2
plr_scroll.ScrollBarImageColor3 = SOLAR_CORAL
plr_scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
plr_scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
plr_scroll.ZIndex = 12
plr_scroll.Parent = kill_page

local plr_list_layout = Instance.new("UIListLayout")
plr_list_layout.SortOrder = Enum.SortOrder.LayoutOrder
plr_list_layout.Padding = UDim.new(0, 3)
plr_list_layout.Parent = plr_scroll

local auto_kill_btn = Instance.new("TextButton")
auto_kill_btn.Name = "AutoKillToggleBtn"
auto_kill_btn.Size = UDim2.new(1, -16, 0, 22)
auto_kill_btn.Position = UDim2.new(0, 8, 1, -54)
auto_kill_btn.BackgroundColor3 = BG2
auto_kill_btn.BorderSizePixel = 0
auto_kill_btn.Text = "AUTO KILL (KNIFE): OFF"
auto_kill_btn.TextColor3 = MUTED
auto_kill_btn.Font = Enum.Font.GothamBlack
auto_kill_btn.TextSize = 8
auto_kill_btn.AutoButtonColor = false
auto_kill_btn.ZIndex = 14
auto_kill_btn.Parent = kill_page
local akc = Instance.new("UICorner"); akc.CornerRadius = UDim.new(0, 6); akc.Parent = auto_kill_btn
local aks = Instance.new("UIStroke"); aks.Color = Color3.fromRGB(45, 49, 70); aks.Thickness = 1; aks.Parent = auto_kill_btn
add_ripple_fx(auto_kill_btn)

auto_kill_btn.MouseButton1Click:Connect(function()
    CFG.auto_kill = not CFG.auto_kill
    auto_kill_btn.Text = CFG.auto_kill and "AUTO KILL (KNIFE): ON" or "AUTO KILL (KNIFE): OFF"
    tween(auto_kill_btn, 0.14, {
        BackgroundColor3 = CFG.auto_kill and Color3.fromRGB(48, 28, 56) or BG2,
        TextColor3 = CFG.auto_kill and GREEN or MUTED,
    })
    aks.Color = CFG.auto_kill and SOLAR_CORAL or Color3.fromRGB(45, 49, 70)
    if not CFG.auto_kill then stop_auto_kill() end
    show_toast("Auto Kill", CFG.auto_kill and "ON" or "OFF", CFG.auto_kill and GREEN or RED)
end)

local blink_btn = Instance.new("TextButton")
blink_btn.Name = "BlinkToggleBtn"
blink_btn.Size = UDim2.new(0, 62, 0, 26)
blink_btn.Position = UDim2.new(0, 8, 1, -29)
blink_btn.BackgroundColor3 = ACCENT
blink_btn.BorderSizePixel = 0
blink_btn.Text = "BLINK: ON"
blink_btn.TextColor3 = TXT
blink_btn.Font = Enum.Font.GothamBlack
blink_btn.TextSize = 8
blink_btn.AutoButtonColor = false
blink_btn.ZIndex = 14
blink_btn.Parent = kill_page
local blkc = Instance.new("UICorner"); blkc.CornerRadius = UDim.new(0, 7); blkc.Parent = blink_btn
add_ripple_fx(blink_btn)

blink_btn.MouseButton1Click:Connect(function()
    blink_stab_enabled = not blink_stab_enabled
    blink_btn.Text = blink_stab_enabled and "BLINK: ON" or "BLINK: OFF"
    tween(blink_btn, 0.14, { BackgroundColor3 = blink_stab_enabled and ACCENT or BG3 })
    show_toast("Blink Stab", blink_stab_enabled and "ON" or "OFF", blink_stab_enabled and GREEN or RED)
end)

local kill_btn = Instance.new("TextButton")
kill_btn.Name = "SilentKillBtn"
kill_btn.Size = UDim2.new(1, -82, 0, 26)
kill_btn.Position = UDim2.new(0, 74, 1, -29)
kill_btn.BackgroundColor3 = SOLAR_CORAL
kill_btn.BorderSizePixel = 0
kill_btn.Text = "KILL TARGET"
kill_btn.TextColor3 = Color3.fromRGB(15, 16, 24)
kill_btn.Font = Enum.Font.GothamBlack
kill_btn.TextSize = 10
kill_btn.AutoButtonColor = false
kill_btn.ZIndex = 14
kill_btn.Parent = kill_page
local kbc = Instance.new("UICorner"); kbc.CornerRadius = UDim.new(0, 7); kbc.Parent = kill_btn
add_ripple_fx(kill_btn)

local function rebuild_kill_list()
    for _, ch in ipairs(plr_scroll:GetChildren()) do
        if ch:IsA("TextButton") then ch:Destroy() end
    end
    local idx = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            idx = idx + 1
            local ok_el, el = pcall(function() return p:GetAttribute("MatchEliminated") end)
            local ok_sv, sv = pcall(function() return p:GetAttribute("SidelineVenue") end)
            local ch = p.Character
            local hm = ch and ch:FindFirstChildOfClass("Humanoid")
            local alive = (not ok_el or el ~= true) and (not ok_sv or sv == nil) and hm and hm.Health > 0
            local disp = get_visible_name(p, ch)
            local is_sel = (selected_target == p)

            local pb = Instance.new("TextButton")
            pb.LayoutOrder = idx
            pb.Size = UDim2.new(1, 0, 0, 24)
            pb.BackgroundColor3 = is_sel and Color3.fromRGB(48, 28, 56) or BG2
            pb.BorderSizePixel = 0
            pb.Text = string.format(" %s  [%s]", disp, alive and "ALIVE" or "OUT")
            pb.TextColor3 = alive and TXT or MUTED
            pb.Font = Enum.Font.GothamBold
            pb.TextSize = 9
            pb.TextXAlignment = Enum.TextXAlignment.Left
            pb.AutoButtonColor = false
            pb.ZIndex = 13
            pb.Parent = plr_scroll
            local pbc = Instance.new("UICorner"); pbc.CornerRadius = UDim.new(0, 6); pbc.Parent = pb
            local pbs = Instance.new("UIStroke"); pbs.Color = is_sel and SOLAR_CORAL or Color3.fromRGB(40, 44, 64); pbs.Thickness = 1; pbs.Parent = pb

            pb.MouseButton1Click:Connect(function()
                if selected_target == p then
                    selected_target = nil
                    sel_lbl.Text = "Target: Auto"
                else
                    selected_target = p
                    sel_lbl.Text = "Target: " .. disp
                end
                rebuild_kill_list()
            end)
        end
    end
    if selected_target and not selected_target.Parent then
        selected_target = nil
        sel_lbl.Text = "Target: Auto"
    end
end

refresh_btn.MouseButton1Click:Connect(rebuild_kill_list)
kill_btn.MouseButton1Click:Connect(function()
    silent_kill_player(selected_target)
end)

local function switch_tab(which)
    local is_main = (which == "MAIN")
    body.Visible = is_main
    kill_page.Visible = not is_main
    tween(tab_main_btn, 0.14, { BackgroundColor3 = is_main and ACCENT or BG2, TextColor3 = is_main and TXT or MUTED })
    tween(tab_kill_btn, 0.14, { BackgroundColor3 = (not is_main) and SOLAR_CORAL or BG2, TextColor3 = (not is_main) and Color3.fromRGB(15, 16, 24) or MUTED })
    if not is_main then
        rebuild_kill_list()
    end
end

tab_main_btn.MouseButton1Click:Connect(function() switch_tab("MAIN") end)
tab_kill_btn.MouseButton1Click:Connect(function() switch_tab("KILL") end)
switch_tab("MAIN")

track_conn(Players.PlayerAdded:Connect(function()
    if kill_page.Visible then rebuild_kill_list() end
end))
track_conn(Players.PlayerRemoving:Connect(function(p)
    if selected_target == p then
        selected_target = nil
        sel_lbl.Text = "Target: None"
    end
    if kill_page.Visible then rebuild_kill_list() end
end))

-- ========== FLOATING MINIMIZED LOGO PILL ("MADE BY SATYAM") ==========
local MINI_W, MINI_H = 118, 34

local mini_logo = Instance.new("Frame")
mini_logo.Name = "MiniLogo"
mini_logo.Size = UDim2.new(0, MINI_W, 0, MINI_H)
mini_logo.Position = UDim2.new(0, 14, 0, 14)
mini_logo.BackgroundColor3 = BG
mini_logo.BorderSizePixel = 0
mini_logo.Visible = false
mini_logo.Active = true
mini_logo.ZIndex = 30
mini_logo.Parent = gui

local mlc = Instance.new("UICorner"); mlc.CornerRadius = UDim.new(1, 0); mlc.Parent = mini_logo
local mlstroke = Instance.new("UIStroke"); mlstroke.Color = Color3.fromRGB(255, 255, 255); mlstroke.Thickness = 1.5; mlstroke.Parent = mini_logo
local mlsgrad = Instance.new("UIGradient"); mlsgrad.Color = ColorSequence.new(SOLAR_GOLD, ACCENT); mlsgrad.Rotation = 25; mlsgrad.Parent = mlstroke

local mini_sun = create_logo_badge(mini_logo, 24)
mini_sun.Position = UDim2.new(0, 5, 0.5, -12)
mini_sun.ZIndex = 31

local mini_title = Instance.new("TextLabel")
mini_title.BackgroundTransparency = 1
mini_title.Text = "SOS HUB"
mini_title.TextColor3 = TXT
mini_title.Font = Enum.Font.GothamBlack
mini_title.TextSize = 10
mini_title.TextXAlignment = Enum.TextXAlignment.Left
mini_title.Size = UDim2.new(1, -36, 0, 12)
mini_title.Position = UDim2.new(0, 33, 0, 4)
mini_title.ZIndex = 31
mini_title.Parent = mini_logo

local mini_sub = Instance.new("TextLabel")
mini_sub.BackgroundTransparency = 1
mini_sub.Text = "MADE BY SATYAM"
mini_sub.TextColor3 = SOLAR_GOLD
mini_sub.Font = Enum.Font.GothamBold
mini_sub.TextSize = 7
mini_sub.TextXAlignment = Enum.TextXAlignment.Left
mini_sub.Size = UDim2.new(1, -36, 0, 10)
mini_sub.Position = UDim2.new(0, 33, 0, 18)
mini_sub.ZIndex = 31
mini_sub.Parent = mini_logo

local mini_hit = Instance.new("TextButton")
mini_hit.Size = UDim2.new(1, 0, 1, 0)
mini_hit.BackgroundTransparency = 1
mini_hit.Text = ""
mini_hit.AutoButtonColor = false
mini_hit.ZIndex = 40
mini_hit.Parent = mini_logo
add_ripple_fx(mini_hit, mini_logo)

-- ========== POSITION CLAMPING & INIT ==========
local function clamp_positions()
    local vp = CAM and CAM.ViewportSize or Vector2.new(800, 480)
    local cx = math.clamp(main.Position.X.Offset, 4, math.max(4, vp.X - BASE_W - 4))
    local cy = math.clamp(main.Position.Y.Offset, 4, math.max(4, vp.Y - BASE_H - 4))
    main.Position = UDim2.new(0, cx, 0, cy)

    local mx = math.clamp(mini_logo.Position.X.Offset, 4, math.max(4, vp.X - MINI_W - 4))
    local my = math.clamp(mini_logo.Position.Y.Offset, 4, math.max(4, vp.Y - MINI_H - 4))
    mini_logo.Position = UDim2.new(0, mx, 0, my)
end

do
    local vp = CAM and CAM.ViewportSize or Vector2.new(800, 480)
    main.Position = UDim2.new(0, math.floor((vp.X - BASE_W) * 0.5), 0, math.floor((vp.Y - BASE_H) * 0.5))
    clamp_positions()
end

if CAM then
    track_conn(CAM:GetPropertyChangedSignal("ViewportSize"):Connect(clamp_positions))
end

-- ========== MINIMIZE / RESTORE / DRAG / CLOSE ==========
local minimized = false
local function set_minimized(state)
    minimized = state
    if minimized then
        local vp = CAM and CAM.ViewportSize or Vector2.new(800, 480)
        local mx = math.clamp(main.Position.X.Offset, 6, math.max(6, vp.X - MINI_W - 6))
        local my = math.clamp(main.Position.Y.Offset, 6, math.max(6, vp.Y - MINI_H - 6))
        mini_logo.Position = UDim2.new(0, mx, 0, my)

        local tw = TweenService:Create(main, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(0, BASE_W, 0, 0) })
        tw.Completed:Connect(function()
            if minimized and main and main.Parent then
                main.Visible = false
                main.Size = UDim2.new(0, BASE_W, 0, BASE_H)
            end
        end)
        tw:Play()
        mini_logo.Size = UDim2.new(0, 34, 0, MINI_H)
        mini_logo.Visible = true
        tween(mini_logo, 0.2, { Size = UDim2.new(0, MINI_W, 0, MINI_H) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        show_toast("Hub Minimized", "MIN", SOLAR_GOLD)
    else
        mini_logo.Visible = false
        main.Size = UDim2.new(0, BASE_W, 0, 0)
        main.Visible = true
        clamp_positions()
        tween(main, 0.2, { Size = UDim2.new(0, BASE_W, 0, BASE_H) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        show_toast("Hub Opened", "OPEN", ACCENT)
    end
end

make_draggable(drag_btn, main, nil)

make_draggable(mini_hit, mini_logo, function()
    if minimized then
        set_minimized(false)
    end
end)

min_btn.MouseButton1Click:Connect(function()
    if not minimized then
        set_minimized(true)
    end
end)

close_btn.MouseButton1Click:Connect(function()
    destroyed = true
    gui.Enabled = false
    esp_root.Enabled = false
    CFG.esp_innocent = false
    CFG.esp_murderer = false
    CFG.speed_hack = false
    CFG.noclip = false
    CFG.jump_hack = false
    CFG.anti_blackout = false
    CFG.anti_murderer = false
    CFG.auto_kill = false
    pcall(stop_auto_kill)
    pcall(apply_speed)
    pcall(apply_jump)
    pcall(restore_noclip)
    pcall(restore_blackout)
    for plr in pairs(esp_cache) do destroy_esp(plr) end
    for _, c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end
    connections = {}
    pcall(function() gui:Destroy() end)
    pcall(function() esp_root:Destroy() end)
end)

-- Smooth Opening Animation + Welcome Toast
main.Size = UDim2.new(0, BASE_W, 0, 0)
tween(main, 0.24, { Size = UDim2.new(0, BASE_W, 0, BASE_H) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
task_delay(0.1, function()
    show_toast("MADE BY SATYAM", "READY", SOLAR_GOLD)
end)

print("[hub] loaded — MADE BY SATYAM")
