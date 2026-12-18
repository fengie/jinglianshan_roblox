local style=require("../bench/Attire")
local db=require("../bench/Ledger")
local store={}
function store:GetAsync(k) return self[k] end
function store:UpdateAsync(k,mutate)
    local row,ids=mutate(self[k])
    if row then
        assert(ids[1]==17)
        self[k]=row
    end
    if self.interrupt then error("reply dropped after commit") end
    return row
end
assert(style.valid(style.default) and style.valid("21112") and style.expand("21112")=="2111212112")
assert(not style.valid("2111212110"))
for _,bad in {"","00000","11199","111111","11a11",false,12345,{points=999}} do assert(not style.valid(bad)) end
for i,row in style.options do
    for choice=1,#row-1 do
        assert(style.valid(("1"):rep(i-1)..choice..("1"):rep(#style.options-i)))
    end
end
local a=db.read(store,"first",style)
a.look="34235"
a.practice,a.completed,a.points,a.herbs=2,4,9,1
a.proof,a.job=true,"Hunt"
local snapshot=db.snapshot(a,"one")
assert(not snapshot.job and not snapshot.proof)
store.interrupt=true
assert(db.commit(store,"first",17,style,nil,snapshot)=="Retrying")
store.interrupt=false
assert(db.commit(store,"first",17,style,nil,snapshot)=="Saved")
local b=db.read(store,"first",style)
assert(b.look==a.look and b.practice==2 and b.completed==4 and b.points==9 and b.herbs==1)
assert(db.read(store,"second",style).points==0)
b.points=2
assert(db.commit(store,"first",17,style,"one",db.snapshot(b,"two"))=="Saved")
assert(db.commit(store,"first",17,style,nil,snapshot)=="Conflict")
assert(db.commit(store,"first",17,style,"one",db.snapshot(a,"three"))=="Conflict")
assert(store.first.points==2)
for k,v in {schema=2,points=-1,completed=.2,herbs=2,look="00000",newField=1,practice=0/0} do
    store.bad=table.clone(snapshot)
    store.bad[k]=v
    assert(not db.read(store,"bad",style))
    assert(db.commit(store,"bad",17,style,"one",snapshot)=="Conflict")
end
assert(not db.read({},"first",style))
print("Attire bounds, isolated records, rejoin, dropped reply, stale sessions and invalid records passed")
