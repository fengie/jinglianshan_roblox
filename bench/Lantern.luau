-- Optional visual adapter. The caller owns state and chooses client or server.
local Lantern = {}

function Lantern.setLit(model: Model, lit: boolean)
    assert(type(lit) == "boolean", "Expected a boolean light state")
    local paper = model:FindFirstChild("Paper")
    assert(paper and paper:IsA("BasePart"), "Lantern needs a Paper part")
    local glow = paper:FindFirstChild("Glow")
    assert(glow and glow:IsA("PointLight"), "Lantern needs Paper.Glow")
    -- Validate before changing any visuals. Never search neighboring models.
    paper.Color = Color3.fromHex(if lit then "fff0cf" else "876c58")
    paper.Material = if lit then Enum.Material.Neon else Enum.Material.Fabric
    glow.Enabled = lit
end

return Lantern
