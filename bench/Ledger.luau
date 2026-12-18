-- Profiles use one atomic record. A retry can acknowledge its own uncertain write
-- but cannot replace a newer session's revision. Never serialize the mission state.
local Ledger={}
local fields={points=1e9,herbs=1,practice=1e9,completed=1e9}
local function valid(row,style)
    if type(row)~="table" or row.schema~=1 or type(row.revision)~="string"
        or #row.revision==0 or (row.look~="" and not style.valid(row.look)) then return false end
    for key,limit in fields do
        local n=row[key]
        if type(n)~="number" or n%1~=0 or n<0 or n>limit then return false end
    end
    for key in row do
        if not fields[key] and key~="schema" and key~="revision" and key~="look" then return false end
    end
    return true
end

function Ledger.read(store,key,style,options)
    local ok,row=pcall(function() return store:GetAsync(key,options) end)
    if not ok then return nil,"Unavailable" end
    if row==nil then return {look="",points=0,herbs=0,practice=0,completed=0} end
    if not valid(row,style) then return nil,"Incompatible" end
    return table.clone(row)
end

function Ledger.snapshot(a,revision)
    local row={schema=1,revision=revision,look=a.look}
    for key in fields do row[key]=a[key] end
    return row
end

function Ledger.commit(store,key,userId,style,previous,row)
    if not valid(row,style) then return "Incompatible" end
    local ok,result=pcall(function()
        return store:UpdateAsync(key,function(old)
            if old==nil then
                if previous~=nil then return nil end
            elseif not valid(old,style) or (old.revision~=previous and old.revision~=row.revision) then
                return nil
            end
            return row,{userId}
        end)
    end)
    if not ok then return "Retrying" end
    return if result and result.revision==row.revision then "Saved" else "Conflict"
end
return Ledger
