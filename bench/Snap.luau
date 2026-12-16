-- Work only inside a fresh assembly. The source kit never moves.
local Snap = {}
local kinds = {Clear=true, Bay=true, Roof=true, Patch=true}

function Snap.new(parent, origin)
    local assembly = Instance.new("Model")
    assembly.Name = "Assembly"
    assembly.Parent = parent
    local cells, clear = {}, {}
    local function key(x, z, level)
        return x .. ":" .. z .. ":" .. level
    end
    local function integer(n)
        return type(n) == "number" and math.abs(n) < 100000 and n % 1 == 0
    end
    local api = {model=assembly}

    function api.reserve(x, z, radius)
        assert(integer(x) and integer(z) and integer(radius) and radius >= 0 and radius <= 32)
        for a=x-radius,x+radius do
            for b=z-radius,z+radius do
                if cells[key(a,b,0)] then return nil, "occupied" end
            end
        end
        for a=x-radius,x+radius do
            for b=z-radius,z+radius do clear[key(a,b,0)] = true end
        end
        return true
    end

    function api.put(source, x, z, level, turns)
        level, turns = level or 0, turns or 0
        assert(integer(x) and integer(z) and integer(level) and level >= 0 and integer(turns))
        local id = key(x,z,level)
        local kind = source.Kind.Value
        if not kinds[kind] or not source.PrimaryPart then return nil, "invalid piece" end
        if cells[id] then return nil, "occupied" end
        if clear[key(x,z,0)] and kind ~= "Clear" then return nil, "reserved" end
        if level == 0 then
            if kind == "Roof" then return nil, "unsupported" end
        elseif (kind ~= "Roof" and kind ~= "Bay") or cells[key(x,z,level-1)] ~= "Bay" then
            return nil, "unsupported"
        end
        local copy = source:Clone()
        copy:PivotTo(origin * CFrame.new(x*32,level*16,z*32) * CFrame.Angles(0,turns*math.pi/2,0))
        copy.Parent = assembly
        cells[id] = kind
        return copy
    end
    return api
end

return Snap
