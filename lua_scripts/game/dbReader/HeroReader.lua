module(...,seeall("game.dbReader.BaseDBReader"),package.seeall)
function getInfoById(a,b)
local c=a:getRowById(b)
return c
end
function getPictureOffsetId(a,b)
local c=a:getRowById(b)
return c.picture_offset_id
end
function getRecordExtra(a,b)
local c=b["id"]
if(a.record_ext_map==nil)then
a.record_ext_map={}
end
local d=a.record_ext_map[c]
if(d==nil)then
d={}
local e={}
local f={}
local g={}
local h={}
local i={}
for j,k in ipairs(b["base_attrs"])do
e[k[1]]=k[2]
end
for l,m in ipairs(b["grow_attrs"])do
f[m[1]]=m[2]
end
for n,o in ipairs(b["progress_attrs"])do
g[o[1]]=o[2]
end
for p,q in ipairs(b["hero_upgrade_base"])do
h[q[1]]=q[2]
end
for r,s in ipairs(b["hero_upgrade_grow"])do
i[s[1]]=s[2]
end
d["base_attrs_map"]=e
d["grow_attrs_map"]=f
d["progress_attrs_map"]=g
d["upgrade_base_attrs_map"]=h
d["upgrade_grow_attrs_map"]=i
a.record_ext_map[c]=d
end
return d
end
function getRowById(a,b)
local c=super.getRowById(a,b)
local d=a:getRecordExtra(c)
for e,f in pairs(d)do
c[e]=f
end
return c
end
function getShowSkills(a,b)
local c={}
local d=b["angry_atk"]
local e=b["com_atk_add"]
local f=b["passive_ids"]
table.insert(c,d)
for g,h in ipairs(e)do
table.insert(c,h)
end
for i,j in ipairs(f)do
table.insert(c,j)
end
return c
end
function getHeroRecords(a)
local b={}
local c=a:getAllIds()
for d,e in ipairs(c)do
local f=a:getRowById(e)
if(f["is_show"]==1)then
b[e]=f
end
end
return b
end
function getHeroProgressTotalCostHero(a,b,c)
if not b or not c then
return
end
local d=math.max(c-1,1)
local e=a:getRowById(b)
local f=e["progress_id"]
if f then
local h={}
for i=1,c do
local j=f[i]
local k=g.databaseManager.heroProgressReader:getRowById(j)
local l=k["progress_hero_cost"]
for m,n in ipairs(l)do
local o=n[1]
local p=n[2]
if p and p>0 then
if not h[o]then
h[o]=0
end
h[o]=h[o]+p
end
end
end
return h
end
end
function getDBNameConfig(a)
return{databaseName="hero",tableName="hero"}
end
