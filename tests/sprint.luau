local s={stamina=100,qi=100,mode=0,want=true}
advanceSprint(s,0,true,false)
advanceSprint(s,1,true,false)
assert(s.mode==1 and s.stamina==90 and s.qi==100)
advanceSprint(s,0,true,true)
advanceSprint(s,5,true,true)
assert(s.mode==1 and s.qi==0 and s.stamina==40)
advanceSprint(s,4,true,true)
assert(s.mode==0 and s.stamina==0)
advanceSprint(s,2,true,true)
assert(s.mode==0)
s.save=true
advanceSprint(s,1,true,true)
assert(s.mode==1)
s.want=false
advanceSprint(s,0,true,true)
advanceSprint(s,10,false,true)
assert(s.mode==0 and s.stamina==100 and s.qi==100)
