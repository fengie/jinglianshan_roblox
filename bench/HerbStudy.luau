-- One instance per visit. The gallery disconnects links and destroys detail on exit.
return function(court, home, detail, links)
    local player = game.Players.LocalPlayer
    local storage = game:GetService("ReplicatedStorage")
    local recipe = game:GetService("HttpService"):JSONDecode(storage:WaitForChild("SunLoom").Value)
    local axle = CFrame.new(home+Vector3.new(0,176,-438))
    local wheel = Instance.new("Model")
    wheel.Name = "SunLoom"
    local pivot = Instance.new("Part")
    pivot.Name,pivot.Size,pivot.CFrame,pivot.Transparency = "Origin",Vector3.new(.1,.1,.1),axle,1
    pivot.Anchored,pivot.CanCollide,pivot.CanTouch,pivot.CanQuery = true,false,false,false
    pivot.Parent = wheel
    wheel.PrimaryPart = pivot
    for i,row in recipe do
        local x,y,z,w,h,d,angle,tint = table.unpack(row)
        local beam = Instance.new("Part")
        beam.Name = "Halo"..i
        beam.Anchored,beam.CanCollide,beam.CanTouch,beam.CanQuery,beam.CastShadow = true,false,false,false,false
        beam.Color = Color3.fromHex(tint)
        beam.Material = if tint=="ffe395" then Enum.Material.Neon elseif tint=="ab3423" then Enum.Material.Wood else Enum.Material.Metal
        beam.Size = Vector3.new(w,h,d)*104
        beam.CFrame = axle*CFrame.new(x*104,y*104,z*104)*CFrame.Angles(0,0,angle)
        beam.Parent = wheel
    end
    wheel.Parent = detail
    -- Keep the stalk on the bridge when another traveller takes the flower.
    -- The replicated station supplies the location and the server owns the harvest.
    local field = court:FindFirstChild("DutyField")
    if not field or not court:FindFirstChild("DutyBuy") then return end
    local plant = Instance.new("Model")
    plant.Name = "Cloudwort"
    local base = CFrame.new(field.WorldPosition + Vector3.new(0,-3,3))
    local petals = {}
    local function leaf(cf, size, color, bloom)
        local part = Instance.new("Part")
        part.Shape = Enum.PartType.Ball
        part.Size, part.CFrame, part.Color = size, cf, color
        part.Material = if bloom then Enum.Material.Neon else Enum.Material.SmoothPlastic
        part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
        part.Parent = plant
        if bloom then table.insert(petals, part) end
    end
    for i=1,7 do
        local turn = base * CFrame.Angles(0,i*math.pi*2/7,0)
        leaf(turn*CFrame.new(0,.62,1)*CFrame.Angles(-.52,0,0),
            Vector3.new(.68,.19,2.8),Color3.fromRGB(51,142,115))
        leaf(turn*CFrame.new(0,2.15,.63)*CFrame.Angles(-.65,0,0),
            Vector3.new(.65,.24,1.85),Color3.fromRGB(140,240,228),true)
    end
    leaf(base*CFrame.new(0,.9,0),Vector3.new(.28,2.1,.28),Color3.fromRGB(70,151,118))
    leaf(base*CFrame.new(0,2.3,0),Vector3.new(.82,1.35,.82),Color3.fromRGB(255,191,78),true)
    plant.Parent = detail

    local function available()
        return (court:GetAttribute("CloudwortReturns") or 0) - workspace:GetServerTimeNow()
    end
    local function showAction(prompt)
        if not prompt:IsA("ProximityPrompt") then return end
        local action = prompt.Parent.Name:match("^Duty(%a+)$")
        local duty = player:GetAttribute("SectDuty") or "Choose"
        if action=="Hunt" or action=="Gather" then
            prompt.Enabled = duty=="Choose"
        elseif action=="Report" then
            prompt.Enabled = duty=="Report"
        elseif action=="Practice" then
            prompt.Enabled = player:GetAttribute("HasHerb")==true
        elseif action=="Field" then
            prompt.Enabled = duty=="Hunt" or duty=="Gather"
            prompt.ActionText = if duty=="Hunt" then "Hunt (trial)"
                elseif available()>0 then "Check regrowth" else "Pick cloudwort"
        end
    end
    local function prompts()
        for _, anchor in court:GetChildren() do
            if anchor:IsA("Attachment") then
                local prompt = anchor:FindFirstChildOfClass("ProximityPrompt")
                if prompt then showAction(prompt) end
            end
        end
    end
    local function bloom()
        local delaySeconds = available()
        for _, petal in petals do petal.Transparency = if delaySeconds>0 then 1 else 0 end
        prompts()
        if delaySeconds>0 then
            task.delay(delaySeconds+.05,function()
                if plant.Parent then bloom() end
            end)
        end
    end
    table.insert(links,court.DescendantAdded:Connect(showAction))
    table.insert(links,player:GetAttributeChangedSignal("SectDuty"):Connect(prompts))
    table.insert(links,player:GetAttributeChangedSignal("HasHerb"):Connect(prompts))
    table.insert(links,court:GetAttributeChangedSignal("CloudwortReturns"):Connect(bloom))
    bloom()

    -- Local folded silk at the herb counter. No contacts or replicated animation.
    local counter = court:FindFirstChild("DutyBuy")
    local lamp = Instance.new("Model")
    lamp.Name = "Dispensary"
    local origin = CFrame.new(counter.WorldPosition + Vector3.new(5,-3,0))
    local function fitting(name, size, frame, color, material)
        local piece = Instance.new("Part")
        piece.Name, piece.Size, piece.CFrame = name, size, origin*frame
        piece.Anchored, piece.CanCollide, piece.CanTouch, piece.CanQuery = true, false, false, false
        piece.Color, piece.Material = Color3.fromHex(color), material
        piece.Parent = lamp
        return piece
    end
    local wood, metal = Enum.Material.Wood, Enum.Material.Metal
    fitting("Post",Vector3.new(.42,9,.42),CFrame.new(0,4.5,0),"72262a",wood)
    fitting("Bracket",Vector3.new(4,.38,.55),CFrame.new(-1,8.5,0),"293942",wood)
    fitting("Brace",Vector3.new(2.4,.23,.3),CFrame.new(-.86,7.55,0)*CFrame.Angles(0,0,-.78),"bc8147",metal)
    for _,height in {1,6.5,8.8} do
        fitting("Band",Vector3.new(.54,.18,.54),CFrame.new(0,height,0),"e5b65c",metal)
    end
    for _,height in {5.15,7.85} do
        fitting("Cap",Vector3.new(1.18,.2,1.18),CFrame.new(-2.5,height,0),"a06c32",metal)
    end
    local silk = fitting("Silk",Vector3.new(1.95,2.65,1.95),CFrame.new(-2.5,6.5,0),"8fdccc",Enum.Material.Neon)
    silk.Shape = Enum.PartType.Ball
    for i=1,6 do
        local angle = math.pi*i/3
        fitting("Tassel",Vector3.new(.09,1.05,.09),CFrame.new(-2.5+.34*math.cos(angle),4.56,.34*math.sin(angle)),"bf3420",Enum.Material.Fabric)
    end
    lamp.Parent = detail
    local tween = game:GetService("TweenService")
    local function illuminate()
        local lit = (court:GetAttribute("HerbsInStock") or 0)>0
        silk.Material = if lit then Enum.Material.Neon else Enum.Material.Fabric
        tween:Create(silk,TweenInfo.new(.42,Enum.EasingStyle.Sine),{
            Color=Color3.fromHex(if lit then "85efd5" else "633c3c"),
            Size=Vector3.new(if lit then 1.95 else .62,2.65,if lit then 1.95 else .62)
        }):Play()
    end
    table.insert(links,court:GetAttributeChangedSignal("HerbsInStock"):Connect(illuminate))
    illuminate()

    -- Wind crosses the spawn and duty approaches. Local, bounded and camera independent.
    for _,anchor in {home,field.WorldPosition,counter.WorldPosition} do
        local branch = Instance.new("Attachment")
        branch.Position = anchor-court.Position+Vector3.new(-13,17,0)
        branch.Parent = court
        detail.Destroying:Once(function() branch:Destroy() end)
        local drift = Instance.new("ParticleEmitter")
        drift.Texture = "rbxasset://textures/particles/SquareParticle.png"
        drift.Color = ColorSequence.new(Color3.fromHex("ffe5ac"),Color3.fromHex("cc4a2a"))
        drift.Size = NumberSequence.new(.21,.08)
        drift.Rate, drift.Lifetime = 5,NumberRange.new(4,6)
        drift.Rotation, drift.RotSpeed = NumberRange.new(0,180),NumberRange.new(-125,110)
        drift.EmissionDirection = Enum.NormalId.Right
        drift.Speed, drift.SpreadAngle = NumberRange.new(4,7),Vector2.new(25,35)
        drift.Acceleration = Vector3.new(.6,-1.45,0)
        drift.Parent = branch
    end
end
