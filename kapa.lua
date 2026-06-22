task.spawn(function() 

local Fluent = loadstring(game:HttpGet("https://raw.githubusercontent.com/discoart/FluentPlus/refs/heads/main/Beta.lua"))() 
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"))() 
local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"))() 

local Window = Fluent:CreateWindow({ 
    Title = "GLÃ“RIUS", 
    SubTitle = "by JV", 
    TabWidth = 160, 
    Size = UDim2.fromOffset(480, 380), 
    Acrylic = true, 
    Theme = "Dark", 
    MinimizeKey = Enum.KeyCode.RightControl 
}) 

local Tabs = { 
    Rage = Window:AddTab({Title = "Autoparry", Icon = "shield"}), 
    Detection = Window:AddTab({Title = "Detection", Icon = "eye"}), 
    Spam = Window:AddTab({Title = "Spam", Icon = "skull"}), 
    Player = Window:AddTab({Title = "Player", Icon = "user"}), 
    Visuals = Window:AddTab({Title = "Visuals", Icon = "monitor"}), 
    Misc = Window:AddTab({Title = "Misc", Icon = "settings"}), 
    Exclusive = Window:AddTab({Title = "Exclusive", Icon = "star"}), 
    Settings = Window:AddTab({Title = "Settings", Icon = "sliders"}) 
} 

local Options = Fluent.Options 

repeat task.wait() until game:IsLoaded() 

local Players = cloneref(game:GetService('Players')) 
local ReplicatedStorage = cloneref(game:GetService('ReplicatedStorage')) 
local UserInputService = cloneref(game:GetService('UserInputService')) 
local RunService = cloneref(game:GetService('RunService')) 
local TweenService = cloneref(game:GetService('TweenService')) 
local Stats = cloneref(game:GetService('Stats')) 
local Debris = cloneref(game:GetService('Debris')) 
local CoreGui = cloneref(game:GetService('CoreGui')) 

local LocalPlayer = Players.LocalPlayer 
local Mouse = LocalPlayer:GetMouse() 

if not LocalPlayer.Character then 
    LocalPlayer.CharacterAdded:Wait() 
end 

local Alive = workspace:FindFirstChild("Alive") or workspace:WaitForChild("Alive") 
local Runtime = workspace.Runtime 

local System = { 
    __properties = { 
        __autoparry_enabled = false, 
        __triggerbot_enabled = false, 
        __manual_spam_enabled = false,
        __auto_spam_enabled = false, 
        __play_animation = false, 
        __curve_mode = 1, 
        __accuracy = 1, 
        __divisor_multiplier = 1.1,
        __parried = false, 
        __training_parried = false, 
        __spam_threshold = 1.5, 
        __parries = 0, 
        __parry_key = nil, 
        __grab_animation = nil, 
        __tornado_time = tick(), 
        __first_parry_done = false, 
        __connections = {}, 
        __reverted_remotes = {}, 
        __spam_accumulator = 0, 
        __spam_rate = 240, 
        __infinity_active = false, 
        __deathslash_active = false, 
        __timehole_active = false, 
        __slashesoffury_active = false, 
        __slashesoffury_count = 0, 
        __is_mobile = UserInputService.TouchEnabled dan bukan UserInputService.MouseEnabled, 
        __mobile_guis = {} 
    }, 
    
    __config = { 
        __curve_names = {'Camera', 'Acak', 'Dipercepat', 'Terbalik', 'Lambat', 'Tinggi'}, 
        __detections = { 
            __infinity = false, 
            __deathslash = false, 
            __timehole = false, 
            __slashesoffury = false, 
            __phantom = false 
        } 
    }, 
    
    __triggerbot = { 
        __enabled = false, 
        __is_parrying = false, 
        __parries = 0, 
        __max_parries = 10000, 
        __parry_delay = 0.5 
    } 
} 

local revertedRemotes = {} 
local originalMetatables = {} 
local Parry_Key = nil 
local PF = nil 
local SC = nil 

if ReplicatedStorage:FindFirstChild("Controllers") then 
    for _, child in ipairs(ReplicatedStorage.Controllers:GetChildren()) do 
        if jika child.Name:match("^SwordsController%s*$") maka 
            SC = child 
        end 
    end 
end 

local function update_divisor() 
    System.__properties.__divisor_multiplier = 0.59 + (System.__properties.__accuracy - 1) * (3 / 99) 
end 

local function update_randomized_accuracy() 
    jika System.__properties.__randomized_accuracy_enabled tidak diaktifkan maka kembalikan end 
    
    local ping_str = Stats.Network.ServerStatsItem["Data Ping"]:GetValueString() 
    local ping = tonumber(ping_str:match("%d+")) or 0 
    
    local new_accuracy 
    jika ping >= 90 maka 
        new_accuracy = 4 
    elseif ping <= 50 maka 
        new_accuracy = math.random(70, 100) 
    else 
        new_accuracy = System.__properties.__akurasi 
    berakhir 
    
    jika akurasi baru maka
        System.__properties.__accuracy = new_accuracy 
        update_divisor() 
    end 
end 

task.spawn(function() 
    while task.wait(1) do 
        if System.__properties.__randomized_accuracy_enabled then 
            update_randomized_accuracy() 
        end 
    end 
end) 

local DualBypassSystem = { 
    __properties = { 
        __captured_data = nil, 
        __first_parry_done = false, 
        __test_bypass_enabled = true, 
        __use_virtual_input_once = true, 
        __virtual_input_used = false, 
        __original_metatables = {}, 
        __active_hooks = {} 
    } 
} 

function DualBypassSystem.isValidRemoteArgs(args) 
    return #args == 7 and 
        type(args[2]) == "string" and 
        type(args[3]) == "number" and 
        typeof(args[4]) == "CFrame" dan 
        type(args[5]) == "table" dan 
        type(args[6]) == "table" dan 
        type(args[7]) == "boolean" 
end 

function DualBypassSystem.hookRemote(remote) 
    if not DualBypassSystem.__properties.__original_metatables[getrawmetatable(remote)] then 
        DualBypassSystem.__properties.__original_metatables[getrawmetatable(remote)] = true 
        local meta = getrawmetatable(remote) 
        setreadonly(meta, false) 

        local oldIndex = meta.__index 
        meta.__index = function(self, key) 
            if (key == "FireServer" and self:IsA("RemoteEvent")) or 
               (key == "InvokeServer" and self:IsA("RemoteFunction")) then 
                return function(obj, ...) 
                    local args = {...} 
                    if Jika DualBypassSystem.isValidRemoteArgs(args) tidak valid dan DualBypassSystem.__properties.__captured_data tidak valid maka 
                        DualBypassSystem.__properties.__captured_data = { 
                            remote = obj, 
                            args = args 
                        } 
                    end 
                    
                    jika DualBypassSystem.isValidRemoteArgs(args) tidak valid dan revertedRemotes[obj] tidak valid maka 
                        revertedRemotes[obj] = args 
                        Parry_Key = args[2] 
                    end 
                    
                    return oldIndex(self, key)(obj, unpack(args)) 
                end 
            end 
            return oldIndex(self,kunci) 
        akhir 
        setreadonly(meta, true) 
    akhir
akhir 

untuk _, remote dalam pasangan(ReplicatedStorage:GetChildren()) lakukan 
    jika remote:IsA("RemoteEvent") atau remote:IsA("RemoteFunction") maka 
        DualBypassSystem.hookRemote(remote) 
    akhir 
akhir 

ReplicatedStorage.ChildAdded:Connect(fungsi(anak) 
    jika anak:IsA("RemoteEvent") atau anak:IsA("RemoteFunction") maka 
        DualBypassSystem.hookRemote(anak) 
    akhir 
akhir) 

fungsi DualBypassSystem.execute_test_bypass() 
    jika tidak DualBypassSystem.__properties.__captured_data atau tidak DualBypassSystem.__properties.__test_bypass_enabled maka 
        kembali 
    akhir 

    lokal captured = DualBypassSystem.__properties.__captured_data 
    lokal remote = captured.remote 
    lokal original_args = captured.args 
    
    lokal camera = workspace.CurrentCamera 
    lokal event_data = {} 
    
    jika Alive maka 
        untuk _, entity in pairs(Alive:GetChildren()) do 
            if entity.PrimaryPart then 
                local success, screen_point = pcall(function() 
                    return camera:WorldToScreenPoint(entity.PrimaryPart.Position) 
                end) 
                if success then 
                    event_data[entity.Name] = screen_point 
                end 
            end 
        end 
    end 
    
    local is_mobile = UserInputService.TouchEnabled and not UserInputService.MouseEnabled 
    local final_aim_target 
    
    if is_mobile then 
        local viewport = camera.ViewportSize 
        final_aim_target = {viewport.X / 2, viewport.Y / 2} 
    else 
        local success, mouse = pcall(function() 
            return UserInputService:GetMouseLocation() 
        end) 
        if success then 
            final_aim_target = {mouse.X, mouse.Y} 
        else 
            final_aim_target = {0, 0} 
        end 
    end 
    
    local modified_args = { 
        original_args[1], 
        original_args[2], 
        original_args[3], 
        camera.CFrame, 
        event_data, 
        final_aim_target, 
        original_args[7] 
    } 
    
    pcall(function() 
        if remote:IsA('RemoteEvent') then 
            remote:FireServer(unpack(modified_args)) 
        elseif remote:IsA('RemoteFunction') then 
            remote:InvokeServer(unpack(modified_args)) 
        end 
    end) 
end

System.animation = {} 

function System.animation.play_grab_parry() 
    if not System.__properties.__play_animation then 
        return 
    end 
    
    local character = LocalPlayer.Character 
    if not character then return end 
    
    local humanoid = character:FindFirstChildOfClass('Humanoid') 
    local animator = humanoid and humanoid:FindFirstChildOfClass('Animator') 
    if not humanoid or not animator then return end 
    
    local sword_name 
    if getgenv().skinChangerEnabled then 
        sword_name = getgenv().swordAnimations 
    else 
        sword_name = character:GetAttribute('CurrentlyEquippedSword') 
    end 
    if not sword_name then return end 
    
    local sword_api = ReplicatedStorage.Shared.SwordAPI.Collection 
    local parry_animation = sword_api.Default:FindFirstChild('GrabParry') 
    if not parry_animation then return end 
    
    local sword_data = ReplicatedStorage.Shared.ReplicatedInstances.Swords.GetSword:Invoke(sword_name) 
    if not sword_data or not sword_data['AnimationType'] then return end 
    
    for _, object in pairs(sword_api:GetChildren()) do 
        if object.Name == sword_data['AnimationType'] then 
            if object:FindFirstChild('GrabParry') or object:FindFirstChild('Grab') then 
                local animation_type = object:FindFirstChild('GrabParry') and 'GrabParry' or 'Grab' 
                parry_animation = object[animation_type] 
            end 
        end 
    end 
    
    if System.__properties.__grab_animation and System.__properties.__grab_animation.IsPlaying then 
        System.__properties.__grab_animation:Stop() 
    end 
    
    System.__properties.__grab_animation = animator:LoadAnimation(parry_animation) 
    System.__properties.__grab_animation.Priority = Enum.AnimationPriority.Action4 
    System.__properties.__grab_animation:Play() 
end 

System.ball = {} 

function System.ball.get() 
    local balls = workspace:FindFirstChild('Balls') 
    if not balls then return nil end 
    
    for _, ball in pairs(balls:GetChildren()) do 
        if ball:GetAttribute('realBall') then 
            ball.CanCollide = false 
            return ball 
        end 
    end 
    return nil 
end 

function System.ball.get_all() 
    local balls_table = {} 
    local balls = workspace:FindFirstChild('Balls') 
    if not balls then return balls_table end
    
    for _, ball in pairs(balls:GetChildren()) do 
        if ball:GetAttribute('realBall') then 
            ball.CanCollide = false 
            table.insert(balls_table, ball) 
        end 
    end 
    return balls_table 
end 

System.player = {} 

local Closest_Entity = nil 

function System.player.get_closest() 
    local max_distance = math.huge 
    local closest_entity = nil 
    
    if not Alive then return nil end 
    
    for _, entity in pairs(Alive:GetChildren()) do 
        if entity ~= LocalPlayer.Character then 
            if entity.PrimaryPart then 
                local distance = LocalPlayer:DistanceFromCharacter(entity.PrimaryPart.Position) 
                if distance < max_distance then 
                    max_distance = distance 
                    closest_entity = entity 
                end 
            end 
        end 
    end 
    
    Closest_Entity = closest_entity 
    return closest_entity 
end 

function System.player.get_closest_to_cursor() 
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild('HumanoidRootPart') then 
        return nil 
    end 
    
    local closest_player = nil 
    local minimal_dot = -math.huge 
    local camera = workspace.CurrentCamera 
    
    if not Alive then return nil end 
    
    local success, mouse_location = pcall(function() 
        return UserInputService:GetMouseLocation() 
    end) 
    
    if not success then return nil end 
    
    local ray = camera:ScreenPointToRay(mouse_location.X, mouse_location.Y) 
    local pointer = CFrame.lookAt(ray.Origin, ray.Origin + ray.Direction) 
    
    for _, player in pairs(Alive:GetChildren()) do 
        if player == LocalPlayer.Character then continue end 
        if not player:FindFirstChild('HumanoidRootPart') then continue end 
        
        local direction = (player.HumanoidRootPart.Position - camera.CFrame.Position).Unit 
        local dot = pointer.LookVector:Dot(direction) 
        
        if dot > minimal_dot then 
            minimal_dot = dot 
            closest_player = player 
        end 
    end 
    
    return closest_player 
end 

System.curve = {} 

function System.curve.get_cframe() 
    local camera = workspace.CurrentCamera 
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
    jika bukan root maka kembalikan camera.CFrame end 
    
    local targetPart 
    local closest = System.player.get_closest_to_cursor() 
    if closest and closest:FindFirstChild('HumanoidRootPart') then 
        targetPart = closest.HumanoidRootPart 
    end 
    
    local target_pos = targetPart and targetPart.Position or (root.Position + camera.CFrame.LookVector * 100) 
    
    local curve_functions = { 
        function() return camera.CFrame end, 
        
        function() 
            local direction = (target_pos - root.Position).Unit 
            local random_offset 
            local attempts = 0 
            repeat 
                random_offset = Vector3.new( 
                    math.random(-4000, 4000), 
                    math.random(-4000, 4000), 
                    math.random(-4000, 4000) 
                ) 
                local curve_direction = (target_pos + random_offset - root.Position).Unit 
                local dot = arah:Dot(curve_direction) 
                attempts = attempts + 1 
            sampai dot < 0.95 atau attempts > 10 
            return CFrame.new(root.Position, target_pos + random_offset) 
        end, 
        
        function() 
            return CFrame.new(root.Position, target_pos + Vector3.new(0, 5, 0)) 
        end, 
        
        function() 
            local direction = (root.Position - target_pos).Unit 
            local backwards_pos = root.Position + direction * 10000 + Vector3.new(0, 1000, 0) 
            return CFrame.new(camera.CFrame.Position, backwards_pos) 
        end, 
        
        function() 
            return CFrame.new(root.Position, target_pos + Vector3.new(0, -9e18, 0)) 
        end, 
        
        function() 
            return CFrame.new(root.Position, target_pos + Vector3.new(0, 9e18, 0)) 
        end 
    } 
    
    return curve_functions[System.__properties.__curve_mode]() 
end 

System.parry = {} 

function System.parry.execute() 
    if System.__properties.__parries > 10000 or not LocalPlayer.Character then 
        return 
    end 
    
    local camera = workspace.CurrentCamera 
    local success, mouse = pcall(function() 
        return UserInputService:GetMouseLocation() 
    end) 
    
    if not success then return end 
    
    local vec2_mouse = {mouse.X, mouse.Y} 
    local is_mobile = System.__properties.__is_mobile 
    
    local event_data = {} 
    if Alive then
        untuk _, entitas dalam pasangan(Alive:GetChildren()) lakukan 
            jika entitas.PrimaryPart maka 
                lokal success2, screen_point = pcall(function() 
                    return camera:WorldToScreenPoint(entity.PrimaryPart.Position) 
                end) 
                jika success2 maka 
                    event_data[entity.Name] = screen_point 
                end 
            end 
        end 
    end 
    
    lokal curve_cframe = System.curve.get_cframe() 
    
    jika System.__properties.__first_parry_done tidak ada maka 
        untuk _, koneksi dalam pasangan(getconnections(LocalPlayer.PlayerGui.Hotbar.Block.Activated)) lakukan 
            koneksi:Fire() 
        end 
        System.__properties.__first_parry_done = true 
        return 
    end 

    lokal final_aim_target 
    jika is_mobile maka 
        lokal viewport = camera.ViewportSize 
        final_aim_target = {viewport.X / 2, viewport.Y / 2} 
    else 
        final_aim_target = vec2_mouse 
    end 
    
    untuk remote, original_args di pairs(revertedRemotes) do 
        local modified_args = { 
            original_args[1], 
            original_args[2], 
            original_args[3], 
            curve_cframe, 
            event_data, 
            final_aim_target, 
            original_args[7] 
        } 
        
        pcall(function() 
            if remote:IsA('RemoteEvent') then 
                remote:FireServer(unpack(modified_args)) 
            elseif remote:IsA('RemoteFunction') then 
                remote:InvokeServer(unpack(modified_args)) 
            end 
        end) 
    end 
    
    if System.__properties.__parries > 10000 then return end 
    
    System.__properties.__parries = System.__properties.__parries + 1 
    task.delay(0.5, function() 
        if System.__properties.__parries > 0 then 
            System.__properties.__parries = System.__properties.__parries - 1 
        end 
    end) 
end 

function System.parry.keypress() 
    jika System.__properties.__parries > 10000 atau bukan LocalPlayer.Character maka 
        kembalikan 
    akhir 

    PF() 

    jika System.__properties.__parries > 10000 maka kembalikan akhir 
    
    System.__properties.__parries = System.__properties.__parries + 1 
    task.delay(0.5, function() 
        jika System.__properties.__parries > 0 maka
            System.__properties.__parries = System.__properties.__parries - 1 
        end 
    end) 
end 

-- // aqqqqq 

function System.parry.execute_action() 
    System.animation.play_grab_parry() 
    System.parry.execute() 
end 

local function linear_predict(a, b, time_volume) 
    return a + (b - a) * time_volume 
end 

System.detection = { 
    __ball_properties = { 
        __aerodynamic_time = tick(), 
        __last_warping = tick(), 
        __lerp_radians = 0, 
        __curving = tick() 
    } 
} 

function System.detection.is_curved() 
    local ball_properties = System.detection.__ball_properties 
    local ball = System.ball.get() 
    
    if not ball then return false end 
    
    local zoomies = ball:FindFirstChild('zoomies') 
    if not zoomies then return false end 
    
    local velocity = zoomies.VectorVelocity 
    local ball_direction = velocity.Unit 
    
    local direction = (LocalPlayer.Character.PrimaryPart.Position - ball.Position).Unit 
    local dot = direction:Dot(ball_direction) 
    
    local speed = velocity.Magnitude 
    local speed_threshold = math.min(speed / 100, 40) 
    
    local direction_difference = (ball_direction - velocity).Un
