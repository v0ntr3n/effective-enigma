local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su
_R("game/game_TM/modules_TM/formationBook/FormationBookAttrCell",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",2334,"initLayout",6389,"createInstance",199)
function setId(a,b,c,d)
c=c or 0
d=d or 1
local e=g.databaseManager_TM.formationBookReader:getRowById(b)
for f=1,6 do
for h=1,2 do
local i=e["base_attr"..f][h]
local j=" "
if(i)then
local k=e["grow_attr"..f][h]
local l=1
if g.mainData_TM.heroFormationData.formationBookInfo.master_ids_map[i[1]]then l=d end
local m,n=i[1],(i[2]+k[2]*c)*l
n=math.floor(n)
j=string.format("%s:%s",g.databaseManager.affixReader:getName(m),g.databaseManager.affixReader:getShowValue(m,n))
end
a["label_attr"..f..h]:setText(j)
end
end
end end)
