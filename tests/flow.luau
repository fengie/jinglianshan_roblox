-- FLOW RULES
assert(weight(4.99)==0 and weight(5)>0 and weight(8)<weight(32) and weight(500)==1)
assert(form(0)==0 and form(.18)<-.49 and form(.31)==1 and form(.67)==0)
local b={time=0,left=3}
assert(not spend(b,0,151))
for i=1,128 do assert(spend(b,0,100)==(i<=3)) end
assert(not spend(b,.19,1) and spend(b,.21,1))
assert(spend(b,999,1) and b.left==2)
print("Landing thresholds, palm timing, camera cull, burst limit and recovery passed")
