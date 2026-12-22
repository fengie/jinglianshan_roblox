-- Event-driven inspection of the existing local clone. No workspace camera or model writes.
local function bind(view, panel, resetPreset)
    local input = game:GetService("UserInputService")
    local camera = view.CurrentCamera
    local center, offset
    local yaw, pitch, zoom, pan
    local mouse, last
    local touches = {}
    local function cancel()
        mouse, last = nil, nil
        table.clear(touches)
    end
    local function clear()
        cancel()
        yaw, pitch, zoom, pan = 0, 0, 1, Vector2.zero
    end
    clear()

    local function render()
        if not offset then return end
        local bearing = math.atan2(offset.X,offset.Z) + yaw
        local elevation = math.asin(offset.Unit.Y)
        local limit = math.rad(89)
        pitch = math.clamp(pitch,-limit-elevation,limit-elevation)
        local orientation = CFrame.fromOrientation(-elevation-pitch,bearing,0)
        local target = center + (orientation.RightVector*pan.X + orientation.UpVector*pan.Y)*offset.Magnitude
        camera.CFrame = CFrame.new(target) * orientation * CFrame.new(0,0,zoom*offset.Magnitude)
    end
    local function frame(target, eye)
        if eye.Magnitude == 0 then return end
        center, offset = target, eye
        render()
    end
    local hint = Instance.new("TextLabel")
    hint.Name = "InspectionHelp"
    hint.BackgroundColor3 = Color3.fromHex("162E35")
    hint.BackgroundTransparency = .15
    hint.TextColor3 = Color3.fromHex("F6E9D0")
    hint.Font = Enum.Font.GothamMedium
    hint.TextSize = 13
    hint.Size = UDim2.new(1,-12,0,22)
    hint.Position = UDim2.new(0,6,1,-28)
    hint.Text = if input.TouchEnabled and not input.MouseEnabled then "Drag to rotate · Pinch to zoom"
        else "Drag to rotate · Scroll to zoom"
    hint.Visible = true
    hint.Parent = view
    local function move(delta, translate, scale)
        hint.Visible = false
        local height = math.max(1,view.AbsoluteSize.Y)
        if translate then
            local units = 2*zoom*math.tan(math.rad(camera.FieldOfView/2))/height
            pan += Vector2.new(-delta.X,delta.Y)*units
            if pan.Magnitude > 1 then pan = pan.Unit end
        else
            yaw -= delta.X*math.pi/height
            pitch += delta.Y*math.pi/height
        end
        zoom = math.clamp(zoom*scale,.06,5)
        render()
    end

    local reset = Instance.new("TextButton")
    reset.Name = "ResetView"
    reset.Size = UDim2.fromOffset(86,34)
    reset.Position = UDim2.new(1,-92,0,6)
    reset.BackgroundColor3 = Color3.fromHex("29444B")
    reset.TextColor3 = Color3.fromHex("F6E9D0")
    reset.TextSize = 14
    reset.Font = Enum.Font.GothamMedium
    reset.Text = "Reset view"
    reset.Parent = view
    reset.Activated:Connect(function()
        clear()
        resetPreset()
    end)
    local kind = Enum.UserInputType
    local function point(event)
        return Vector2.new(event.Position.X,event.Position.Y)
    end
    view.Active = true
    view.InputBegan:Connect(function(event)
        local key = event.UserInputType
        if key == kind.Touch and not mouse and #touches < 2 then
            table.insert(touches,{event=event,pos=point(event)})
        elseif #touches == 0 and not mouse and
            (key == kind.MouseButton1 or key == kind.MouseButton2 or key == kind.MouseButton3) then
            mouse, last = key, point(event)
        end
    end)
    view.InputChanged:Connect(function(event)
        if event.UserInputType == kind.MouseWheel then
            move(Vector2.zero,true,.85^event.Position.Z)
        end
    end)
    input.InputChanged:Connect(function(event)
        if mouse and event.UserInputType == kind.MouseMovement then
            local pos = point(event)
            move(pos-last,mouse ~= kind.MouseButton1,1)
            last = pos
        elseif event.UserInputType == kind.Touch then
            for i,touch in touches do
                if touch.event ~= event then continue end
                local pos = point(event)
                local other = touches[3-i]
                if other then
                    local before = math.max(4,(touch.pos-other.pos).Magnitude)
                    local after = math.max(4,(pos-other.pos).Magnitude)
                    move((pos-touch.pos)/2,true,before/after)
                else
                    move(pos-touch.pos,false,1)
                end
                touch.pos = pos
                break
            end
        end
    end)
    input.InputEnded:Connect(function(event)
        if event.UserInputType == mouse then
            -- Fast drags can finish between movement samples. Only consume the remainder.
            local delta = point(event)-last
            if delta.Magnitude > 0 then move(delta,mouse ~= kind.MouseButton1,1) end
            cancel()
        end
        for i,touch in touches do
            if touch.event == event then table.remove(touches,i) break end
        end
    end)
    input.WindowFocusReleased:Connect(cancel)
    panel:GetPropertyChangedSignal("Visible"):Connect(cancel)
    return frame, clear
end

return bind
