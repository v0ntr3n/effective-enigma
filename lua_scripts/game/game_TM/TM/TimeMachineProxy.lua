module(...,seeall("core.BaseProxy"),package.seeall)
_ins=nil
function ins(a)
_ins=_ins or a:new()
return _ins
end
function ctor(a)
super.ctor(a)
end
function toString()
return"TimeMachineProxy"
end
function essentialData(a)
return{g.mainData_TM.openSwitchData}
end
