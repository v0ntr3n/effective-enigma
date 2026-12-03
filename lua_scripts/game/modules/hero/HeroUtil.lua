module(...,seeall("lib.Class"),package.seeall)
function sortHeroInfo(a,b)
local c=a[1]
local d=b[1]
local e=a[2]
local f=b[2]
if(e==f)then
if(c["record"]["init_quality"]==d["record"]["init_quality"])then
if(c["evolve_level"]==d["evolve_level"])then
if(c["level"]==d["level"])then
if(c["hid"]>d["hid"])then
return true
else
return false
end
else return c["level"]>d["level"]end
else return c["evolve_level"]>d["evolve_level"]end
else return c["record"]["init_quality"]>d["record"]["init_quality"]end
else return e>f end
end
function getFormationAddUnionNum(a,b,c,d,e)
local f=0
local h={}
for i,j in pairs(b)do
h[j]=true
end
for k,l in pairs(c)do
h[l]=true
end
for m,n in pairs(e)do
local o=g.databaseManager.heroReader:getRowById(n)
for p,q in ipairs(o["union_hero_id"])do
local r=true
local s={}
local t=g.databaseManager.heroUnionReader:getRowById(q)
if t["type"]==g.heroUnionConst.UNION_TYPE_HERO_CONDITION then
local u=0
for v,w in ipairs(t["condition_ids"])do
s[w]=true
if h[w]then
u=u+1
end
end
if u>=t["condition_num"]then
if s[d]or t["group_user_id"]==d then
f=f+1
end
end
else
for x,y in ipairs(t["use_ids"])do
local z=h[y]or false
s[y]=true
if(z==false)then
r=false
break
end
end
if(r==true)then
if(s[d])then
f=f+1
end
end
end
end
end
return f
end
function getParinerAddUnionNum(a,b,c,d,e)
return a:getFormationAddUnionNum(b,c,d,e)
end
function getHeroUnionState(a,b,c)
c=c or g.mainData.heroFormationData.unionMap
if b["type"]==g.heroUnionConst.UNION_TYPE_HERO_CONDITION then
if not c[b["group_user_id"]]then
return false
end
local d=0
for e,f in ipairs(b["condition_ids"])do
if c[f]then
d=d+1
end
end
if d<b["condition_num"]then
return false
end
else
for h,i in ipairs(b["use_ids"])do
local j=c[i]or false
if(j==false)then
return false
end
end
end
return true
end
function getArmUnionState(a,b,c)
if(c==nil)then
return false
end
for d,e in ipairs(b["use_ids"])do
local f,h=g.mainData.heroFormationData:isFormationPosHaveArm(c,e)
if(f==true)then
if(h["type"]==9)then
local i=g.mainData.heroFormationData:getHeroInfo(c)
local j=i:getArmUnionIndex(b["id"])
if(h:isCanActivateUnion(j))then
return true
end
else
return true
end
end
end
return false
end
function getGodAnimalUnionState(a,b,c)
if not c then
return false
end
local d=true
local e=g.mainData.heroFormationData:getProtectionUnionMap()
for f,h in ipairs(b["use_ids"])do
if not e[h]and not g.mainData.bagData:checkGodAnimalByTempId(h)then
d=false
break
end
end
return d
end
function getHasHero(a,b)
if not b then
return false
end
local c=g.databaseManager.heroReader:getRowById(b)
if c["hero_ids"]then
for d,e in ipairs(c["hero_ids"])do
local f=g.mainData.herosData:getHtidNum(e)
if f>0 then
return true
end
if g.mainData.heroFormationData:isHtidOnFormation(e)then
return true
end
end
end
return false
end
function getConditionHasNum(a,b)
local c=g.databaseManager.heroUnionReader:getRowById(b)
local d=0
if c["type"]==g.heroUnionConst.UNION_TYPE_HERO_CONDITION then
for e,f in ipairs(c["condition_ids"])do
if a:getHasHero(f)then
d=d+1
end
if d>=c["condition_num"]then
break
end
end
end
return d
end
function getAuraAddNumByHtid(a,b)
local c=g.mainData.heroFormationData:updateAuraState()
local d=g.databaseManager.heroReader:getRowById(b)
local e=#c
local f={}
for h,i in ipairs(c)do
f[i]=true
end
if#d["aura_id"]>0 then
for j,k in ipairs(d["aura_id"])do
f[k]=true
end
end
for l,m in pairs(g.mainData.heroFormationData["position"])do
local n=g.mainData.herosData:getHeroInfo(m)
if#n["record"]["aura_id"]>0 then
for o,p in ipairs(n["record"]["aura_id"])do
f[p]=true
end
end
end
local q=0
for r,s in pairs(f)do
local t=g.databaseManager.heroAuraReader:getRowById(r)
local u=0
for v,w in ipairs(t["condition_ids"])do
if g.mainData.heroFormationData:isHtidOnFormation(w)or d["prototype"]==w then
u=u+1
end
if u>=t["condition_num"]then
q=q+1
break
end
end
end
return q-e
end
