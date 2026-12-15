-- State is per pilgrim. The caller validates physical presence.
local Trial = {}
Trial.steps = {
    shore = { take = "fork" },
    fork = { carry = "pines", spend = "alone" },
    pines = { shelter = "falls" },
    falls = { shelter = "together" },
    alone = { ring = "ash" },
    together = { ring = "bloom" },
    ash = { again = "shore" },
    bloom = { again = "shore" },
}
Trial.checkpoints = {
    shore = "Take", fork = "Fork", pines = "Fork", falls = "Pines",
    alone = "Summit", together = "Falls", ash = "Summit", bloom = "Summit",
}
-- Derive the journey from the replicated checkpoint, including after a reset.
local kindled = {shore=0, fork=0, pines=0, falls=1, together=2, bloom=2, alone=0, ash=0}
function Trial.lightCount(state)
    return assert(kindled[state], "Unknown pilgrimage stage")
end
Trial.prompts = {
    Take = {"take", "Lift the flame", "River lantern"},
    Carry = {"carry", "Carry the flame", "Walk the ridge"},
    Spend = {"spend", "Burn the flame", "Ride the wind to the bell"},
    Pines = {"shelter", "Kindle", "Pine lantern"},
    Falls = {"shelter", "Kindle", "Waterfall lantern"},
    Bell = {"ring", "Ring", "Summit bell"},
    Return = {"again", "Walk again", "Return to the river"},
}
function Trial.step(state, action)
    return Trial.steps[state][action]
end
function Trial.accepts(state, station)
    local prompt = Trial.prompts[station]
    if not prompt or (station == "Pines" and state ~= "pines")
        or (station == "Falls" and state ~= "falls") then return nil end
    return Trial.step(state, prompt[1])
end
return Trial
