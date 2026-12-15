local trial = require("../src/Trial")
local function run(path, expected)
    local state = "shore"
    for i, name in path do
        state = trial.accepts(state, name)
        assert(state == expected[i], name)
        assert(trial.checkpoints[state])
    end
end
run({"Take","Carry","Pines","Falls","Bell","Return"}, {"fork","pines","falls","together","bloom","shore"})
run({"Take","Spend","Bell","Return"}, {"fork","alone","ash","shore"})
for state, count in {shore=0, fork=0, pines=0, falls=1, together=2, bloom=2, alone=0, ash=0} do
    assert(trial.lightCount(state)==count, state)
end
local valid = {shore={Take=true},fork={Carry=true,Spend=true},pines={Pines=true},falls={Falls=true},
    together={Bell=true},alone={Bell=true},ash={Return=true},bloom={Return=true}}
for state, allowed in valid do
    for station in trial.prompts do
        assert((trial.accepts(state,station) ~= nil) == (allowed[station] == true), state .. station)
    end
end
print("Two endings, restart and all 56 state / station pairs passed")
