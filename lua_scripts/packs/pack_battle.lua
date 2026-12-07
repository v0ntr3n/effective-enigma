local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/battle/ballistic/BasicBullet",function()return function(...) module(...,seeall("game.sprite.EffectSprite"),_PS)
local win_w=g.config.fixSize.width
local win_h=g.config.fixSize.height
function ctor(a,b)
a:tryLoadRes(b)
super.ctor(a,b)
a.fightLogic=_FIGHTLOGIC
a:initMissileAttribute(b)
local c=a.endPoint-a.startPoint
if(a.missiledata.frameTime)then
local d=a.missiledata.frameTime/60
a.speed=(c.x^2+c.y^2)^0.5/d
end
local e=math.atan2(c.y,c.x)
e=e/math.pi*180
if(not a.missiledata.no_rotation)then
a:setRotation(e*-1)
end
a:setPosition(a.startPoint.x,a.startPoint.y)
end
function tryLoadRes(a,b)
if(not g.isLoadRes)then
return
end
local c=b.missiledata
if((c.projectile_effect_type or 0)==1)then
effect=c.projectile_effect
for d=1,#effect do
if(not CCTextureCache:sharedTextureCache():textureForKey(table.concat({"ArmatureRes/MagicEffect/",effect[d],".pvr.ccz"})))then
g.assetManager:syncLoad(g.assetManager.getEffectPath(effect[d]))
end
end
end
end
function initMissileAttribute(a,b)
for c,d in pairs(b)do
a[c]=d
end
a.speed=a.missiledata.projectile_speed
if(a.missiledata.projectile_speed_float)then
local e=a.missiledata.projectile_speed_float
e=getDZJRandom(e*-1,e)
a.speed=a.speed+e
end
local f=a.fightLogic:getHeroByID(a.skill.skillData.atk)
a.startPoint=fightPoint(a.missiledata.projectile_begin_position[2]or 0,a.missiledata.projectile_begin_position[3]or 0)
a.startPoint.x=f.teamId~=g.fightConst.FTT_SELF and-1*a.startPoint.x or a.startPoint.x
local h=nil
if(a.missiledata.projectile_begin_position[1]==0)then
h=fightPoint(win_w*0.5,win_h*0.5)
elseif(a.missiledata.projectile_begin_position[1]==1)then
h=f:getconvertPosition("mode_bullet",true)
h=fightPoint(h.x,h.y)
elseif(a.missiledata.projectile_begin_position[1]==2)then
local i=fightPoint(0,0)
local j=#a.skill.skillData.arrReaction
for k=1,j do
local l=a:getPositionOfHit(a.skill.skillData.arrReaction[k].def)
i=i+fightPoint(l.x,l.y)
end
h=i*fightPoint(1/j,1/j)
elseif(a.missiledata.projectile_begin_position[1]==3)then
local m=fightPoint(0,0)
local n=#a.skill.skillData.arrReaction
for o=1,n do
local p=a:getPositionOfHit(a.skill.skillData.arrReaction[o].def)
m.y=m.y>p.y and m.y or p.y
end
m.x=f:getconvertPosition("mode_bullet",true).x
h=m
elseif(a.missiledata.projectile_begin_position[1]==4)then
local q=fightPoint(0,0)
local r=#a.skill.skillData.arrReaction
for s=1,r do
local t=a:getPositionOfHit(a.skill.skillData.arrReaction[s].def)
q.y=q.y<t.y and q.y or t.y
end
q.x=f:getconvertPosition("mode_bullet",true).x
h=q
end
a.startPoint=a.startPoint+h
if(#a.missiledata.projectile_begin_position_float>0)then
local u=a.missiledata.projectile_begin_position_float[1]
u=getDZJRandom(u*-1,u)
local v=a.missiledata.projectile_begin_position_float[2]
v=getDZJRandom(v*-1,v)
a.startPoint=a.startPoint+fightPoint(u,v)
end
if(a.missiledata.projectile_base_type==1)then
local w=a.target:getconvertPosition("mode_body",true)
a.endPoint=fightPoint(w.x,w.y)
elseif(a.missiledata.projectile_base_type==2)then
a.endPoint=fightPoint(0,0)
local x=#a.skill.skillData.arrReaction
for y=1,x do
local z=a:getPositionOfHit(a.skill.skillData.arrReaction[y].def)
a.endPoint=a.endPoint+fightPoint(z.x,z.y)
end
a.endPoint=a.endPoint*fightPoint(1/x,1/x)
elseif(a.missiledata.projectile_base_type==3)then
a.endPoint=fightPoint(0,0)
local A=#a.skill.skillData.arrReaction
for B=1,A do
local C=a:getPositionOfHit(a.skill.skillData.arrReaction[B].def)
a.endPoint=a.endPoint+fightPoint(C.x,C.y)
end
a.endPoint=a.endPoint*fightPoint(1/A,1/A)
local D=0
if f.teamId==g.fightConst.FTT_SELF then
D=win_w*1.2
else
D=-0.2*win_w
end
a.endPoint.y=(D-a.startPoint.x)*(a.endPoint.y-a.startPoint.y)/(a.endPoint.x-a.startPoint.x)+a.startPoint.y
a.endPoint.x=D
elseif(a.missiledata.projectile_base_type==4)then
local E=f:getconvertPosition("mode_bullet",true)
a.endPoint=fightPoint(E.x,E.y)
elseif(a.missiledata.projectile_base_type==5)then
local F=0
if f.teamId==g.fightConst.FTT_SELF then
F=win_w*1.2
else
F=-0.2*win_w
end
a.endPoint=fightPoint(F,a.startPoint.y)
end
end
function createHurtTimePoint(a,b,c)
local d=a.skill.skillData.arrReaction[c].def
local e=a.fightLogic:getHeroByID(d)
local f=a.skill.skillData.arrReaction[c]
a:DelayTime(function()
a.fightLogic:heroBeAttcked(e,f,a.skill,a.hurtNum)
local b=a.skill.record.target_move[a.hurtNum]and a.skill.record.target_move[a.hurtNum][3]
if(b)then
a.isDelay=b
a:sleepTime(b/30)
end
end,b)
end
function getPositionOfHit(a,b)
local c=a.fightLogic:getHeroByID(b)
return c:getconvertPosition("mode_body",true)
end
function removeBullet(a,b,c)
a:DelayTime(function()
g.ballisticManager.removeBullet(a,b,c)
end,0.001)
end end end,true)
_R("game/battle/ballistic/BounceTrack",function(...) module(...,seeall("game.battle.ballistic.BasicBullet"),_PS)
function ctor(a,b)
super.ctor(a,b)
local c=1
local d=nil
d=function()
local b=a:getPositionOfHit(a.skill.skillData.arrReaction[c].def)
b=fightPoint(b.x,b.y)
local e=b-a.startPoint
local f=math.atan2(e.y,e.x)
f=f/math.pi*180
if(not a.skill.record.no_rotation)then
a:setRotation(f*-1)
end
a:moveToPostion(b,a.speed,function()
a.startPoint=b
a:createHurtTimePoint(0,c)
if(c==#a.skill.skillData.arrReaction)then
a:removeBullet(false,0.25)
else
c=c+1
d()
end
end,true)
end
d()
end end)
_R("game/battle/ballistic/FlexibleTrack",function(...) module(...,seeall("game.battle.ballistic.BasicBullet"),_PS)
function ctor(a,b)super.ctor(a,b)a:updateTargetAndRotation()end
function updateTargetAndRotation(a)
local b=math.abs((a.endPoint.x-a.startPoint.x)/a.speed)
if(a.missiledata.projectile_base_type~=1)then
for c=1,#a.skill.skillData.arrReaction do
local d=a:getPositionOfHit(a.skill.skillData.arrReaction[c].def)
d=fightPoint(d.x,d.y)
d=d-a.startPoint
local e=math.abs((d.x-a.startPoint.x)/a.speed)
a:createHurtTimePoint(e,c)
end
else
a:createHurtTimePoint(b,a.indexNum)
end
a:doFlexibleAction(a.startPoint,a.endPoint,b,a.missiledata.missile_parameter[1],a.missiledata.missile_parameter[2],function()
a:removeBullet(false,0.25)
end)
end end)
_R("game/battle/ballistic/LineTrack",function(...) module(...,seeall("game.battle.ballistic.BasicBullet"),_PS)
function ctor(a,b)
super.ctor(a,b)
local c=a.endPoint-a.startPoint
local d=(c.x^2+c.y^2)^0.5/a.speed
if(a.missiledata.projectile_base_type~=1)then
for e=1,#a.skill.skillData.arrReaction do
local f=a:getPositionOfHit(a.skill.skillData.arrReaction[e].def)
f=fightPoint(f.x,f.y)
f=f-a.startPoint
local g=(f.x^2+f.y^2)^0.5/a.speed
a:createHurtTimePoint(g,e)
end
else
a:createHurtTimePoint(d,a.indexNum)
end
a:moveToPostion(a.endPoint,a.speed,function()
a:removeBullet(false,0.25)
end,true,d,false,a.missiledata.easeArg)
end end)
_R("game/battle/ballistic/ParabolaTrack",function(...) module(...,seeall("game.battle.ballistic.BasicBullet"),_PS)
function ctor(a,b)
super.ctor(a,b)
local c=a.endPoint-a.startPoint
local d=(c.x^2+c.y^2)^0.5/a.speed
if(a.missiledata.projectile_base_type~=1)then
for e=1,#a.skill.skillData.arrReaction do
a:createHurtTimePoint(d,e)
end
else
a:createHurtTimePoint(d,a.indexNum)
end
local f=a.missiledata.missile_parameter[1]
if(a.missiledata.missile_parameter[2])then
local g=a.missiledata.missile_parameter[2]
f=f+getDZJRandom(-1*g,g)
end
f=f/100
a:doParabolaAction(a.startPoint,a.endPoint,a.speed,function()
a:removeBullet(false,0.25)
end,f)
end end)
_R("game/battle/battleGuide/BattleGuideManager",function(...) module(...,seeall("lib.Class"),_PS)
function _getConfig(a,b)
local c={}
local d={}
d[1]={skillPower=0,round=1,attackRoundNum=6,headIndex={3},dialogId={52},statId={16000}}
d[2]={skillPower=0,round=1,attackRoundNum=8,headIndex={2},dialogId={53},statId={19000}}
d[3]={skillPower=0,round=1,attackRoundNum=10,headIndex={1},dialogId={63},statId={22000}}
c[100001]=d
return c[b]
end
function initByCopyId(a,b)
a._copyId=b
a._config=a:_getConfig(b)
a._step=nil
a._subStep=nil
a._isSetup=true
a:nextStep()
end
function getSubStep(a)return a._subStep end
function getDialogId(a)
if not a:hasGuide()then return nil end
local b=a:_getConfigByStep(a._step)
a:_stat()
return b.dialogId[a._subStep]
end
function _stat(a)
if not a:hasGuide()then return nil end
local b=a:_getConfigByStep(a._step)
local c=b.statId[a._subStep]
if c then
g.stat.sendStat(c)
end
end
function getHeadIndexArr(a)
if not a:hasGuide()then return nil end
local b=a:_getConfigByStep(a._step)
return b.headIndex
end
function getHeadIndex(a)
if not a:hasGuide()then return nil end
local b=a:_getConfigByStep(a._step)
return b.headIndex[a._subStep]
end
function checkSkillPower(a,b,c,d,e)
a._guideEndCb=c
if not a:hasGuide()then a:_guideEnd();return end
local f=a:getRound()
local g=a:getAttackNum()
if(not f or f==d)and b>=a:getSkillPower()and(not g or e==g)then
a:_continueGuide()
else
a:_guideEnd()
end
end
function _continueGuide(a)
if a._fightMenu then
a._fightMenu:guideProcess()
end
end
function _guideEnd(a)
if a._guideEndCb then
a._guideEndCb()
end
end
function getRound(a)
if not a:hasGuide()then return nil end
local b=a:_getConfigByStep(a._step)
return b.round
end
function getAttackNum(a)
if not a:hasGuide()then return nil end
local b=a:_getConfigByStep(a._step)
return b.attackRoundNum
end
function getSkillPower(a)
if not a:hasGuide()then return nil end
local b=a:_getConfigByStep(a._step)
return b.skillPower
end
function hasGuide(a)return a._isSetup end
function regFightMenu(a,b)a._fightMenu=b end
function _getConfigByStep(a,b)return a._config[b]end
function nextStep(a)
if not a:hasGuide()then return end
if a._step then
g.guideUIManager:closeGuideDialog()
g.guideUIManager:closeGuideFrame()
g.guideUIManager:unlockScreen()
g.guideUIManager:hideBlack()
local b=a:_getConfigByStep(a._step)
if#b.headIndex<=a._subStep then
a._step=a._step+1
a._subStep=1
if not a:_getConfigByStep(a._step)then
a._isSetup=false
a._step=nil
a._subStep=nil
if a._fightMenu then
a._fightMenu:guideEnd()
end
end
a:_guideEnd()
else
a._subStep=a._subStep+1
a:_continueGuide()
end
else
a._step=1
a._subStep=1
end
end
_ins=nil
_B(_M,"ins",951) end)
_R("game/battle/buffs/manualBuffs/BasicBuff",function()return function(...) module(...,seeall((not IS_SERVER or IS_CLIENTTEST)and"game.sprite.EffectSprite"or"lib.Class"),_PS)
UnitCalculator=require("game.battle.unit.UnitCalculator"):ins()
fightSkillManager=require("game.battle.fight.fightManager.FightSkillManager"):ins()
FightTeamAttrManager=require("game.battle.fight.fightManager.FightTeamAttrManager"):ins()
hero=nil
senterHero=nil
RunNum=0
key_id=nil
MAXNUM=999
last_rounds=MAXNUM
base_count=0
Scale=10000
damage_type_increased=UnitCalculator.DAMAGE_TYPE_TABLES.increased_key
damage_type_avoid=UnitCalculator.DAMAGE_TYPE_TABLES.avoid_key
damage_type_increased_sin=UnitCalculator.DAMAGE_TYPE_TABLES.increased_sin_key
damage_type_avoid_sin=UnitCalculator.DAMAGE_TYPE_TABLES.avoid_sin_key
local shaderMap={"DZJ_StoneShader_frag","DZJ_IceShader_frag","DZJ_VanishShader_frag","DZJ_Invisible_frag","DZJ_BanishShader_frag","DZJ_PoisonShader_frag","DZJ_ChangeColorShader_frag"}
function ctor(a,b,c)
a:tryLoadRes(c)
if(not IS_SERVER)then
super.ctor(a,c)
end
a.RunNum=0
a.hero=b
a.buffData=c.buffData
a:createMaxRoundNum()
a.base_count=a.buffData.base_count
a.roundLimitNum=a.buffData.period_rounds or 3
a.roundLimitArray={}
a.othenEffect={}
a.changeAttrNum={}
a.change_attr_id={}
if(a.buffData.effect_state~=nil)then
local d=g.databaseManager.buff_conditionReader:getInfoById(a.buffData.effect_state)
a.change_attr_id=clone(a.buffData.change_attr_id)
table.insert(a.change_attr_id,d.change_attr_id)
end
end
local function _ensureEffectTextureLoaded(a,b,c)
if((a.effect_format or 0)==1)then
if(not CCTextureCache:sharedTextureCache():textureForKey(table.concat({"ArmatureRes/MagicEffect/",a.effect,".pvr.ccz"})))then
local d=g.assetManager.getEffectPath(a.effect)
if(c or g.isEnvironmentSkill)then
table.insert(b.currentHeroSkillResArray,d)
g.assetManager:loadRes(d)
else
g.assetManager:syncLoad(d)
end
end
end
end
function tryLoadRes(a,b,c)
if((not g.isLoadRes and not g.isEnvironmentSkill)or IS_SERVER)then
return
end
local d=g.databaseManager.effectReader
local e=require("game.battle.fight.fightManager.FightResManager"):ins()
for f=1,#b.buffData.last_effect do
local h=d:getRowById(b.buffData.last_effect[f])
_ensureEffectTextureLoaded(h,e,c)
end
if(b.buffData.trigger_effect)then
local i=d:getRowById(b.buffData.trigger_effect)
_ensureEffectTextureLoaded(i,e,c)
end
end
function buffBegin(a)
if(not IS_SERVER)then
if(shaderMap[a.buffData.shader_type])then
a.hero:setShader(shaderMap[a.buffData.shader_type],a)
end
if(a.buffData.effect_text)then
a.hero:showDeclareCharacter({str=a.buffData.effect_text,sound=a.buffData.buffer_sound})
end
end
if(a.buffData.effect_trigger<1)then
if(a.buffData.trigger_lua)then
local b=a.hero:getAttrs()
local c=a.senterHero:getAttrs()
local d=_FIGHTLOGIC.lastAttacker and _FIGHTLOGIC.lastAttacker:getAttrs()
local e=_FIGHTLOGIC.currentTarget and _FIGHTLOGIC.currentTarget:getAttrs()
local f={currentSkillDemage=_FIGHTLOGIC.currentSkillDemage or 0,
skillLevel=a.skill.level,
level=a.level,
baseCount=a.base_count
}
if(a.buffData.trigger_lua(b,c,a.base_count,d,e,f)~=1)then
return
end
end
a:runBuff()
a:undateBuffCount(g.buffConst.BUFFFCOUNTTYPE_RUN)
end
if(a.buffData.buff_delete_trigger==0)then
g.buffManager.removeBuffByID(a.hero,a.key_id)
return
end
end
function undateRoundNum(a,b,c)
local d=(b-a.addRound)*50+c-a.skillPosition
d=math.modf(d/50)
if(d<1)then
return
end
a.addRound=a.addRound+1
a.last_rounds=a.last_rounds-1
if(a.last_rounds<=0)then
g.buffManager.removeBuffByID(a.hero,a.key_id)
end
end
function undateBuffCount(a,b)
if(b==a.buffData.count_increase)then
a.base_count=a.base_count+1
if(a.limit_count)then
a.base_count=a.base_count>a.limit_count and a.limit_count or a.base_count
end
end
if(a.buffData.effect_trigger and a.buffData.effect_trigger==g.buffConst.BUFFFIRE_DEATH_BEFORE)then
return
end
local c=a.hero.health<=0
if(c and a.hero.fightState~=g.fightConst.FST_DEATH)then
a.hero:isDeath()
_FIGHTLOGIC.fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_DEATH_BEFORE,a.hero)
_FIGHTLOGIC.fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_KILL_TIME,a.senterHero,a.senterHero,a.hero)
_FIGHTLOGIC.fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_DEATH_TIME,a.hero,a.senterHero,a.hero)
if(a.senterHero)then
a.senterHero:updataNumOfKill(1)
end
return
end
if(b==a.buffData.count_release)then
a.base_count=a.base_count-1
if(a.base_count==0)then
g.buffManager.removeBuffByID(a.hero,a.key_id)
end
end
end
function createMaxRoundNum(a)
local b=0
for c=1,#a.buffData.last_rounds do
b=b+a.buffData.last_rounds[c][2]
end
local d=fightRandomSeed:next(1,b,"R_4")
local e=0
for f=1,#a.buffData.last_rounds do
e=e+a.buffData.last_rounds[f][2]
if(d<=e)then
a.last_rounds=a.buffData.last_rounds[f][1]
a.last_rounds=a.last_rounds==0 and MAXNUM or a.last_rounds
a.last_MaxRounds=a.last_rounds
break
end
end
end
function removeAndCleanup(a)
a:removeBuff()
a.disabled=true
FightUtils:fightLog("remove buff",a.buffData.id,a.key_id,a.hero.hid)
FightUtils:fightTagLog("L71",a.buffData.id,a.key_id,a.hero.hid)
if((not IS_SERVER)and not a.buffData.autoRemove)then
a:weakRemove()
end
end
function fireBuff(a,b)
local c=nil
local d=nil
local e=nil
local f=nil
local h=nil
if(a.buffData.buff_delete_trigger==b or(a.buffData.effect_trigger>0 and a.buffData.effect_trigger==b))then
c=a.hero:getAttrs()
d=a.senterHero:getAttrs()
e=_FIGHTLOGIC.lastAttacker and _FIGHTLOGIC.lastAttacker:getAttrs()
f=_FIGHTLOGIC.currentTarget and _FIGHTLOGIC.currentTarget:getAttrs()
h={currentSkillDemage=_FIGHTLOGIC.currentSkillDemage or 0,
skillLevel=a.skill.level,
level=a.level,
baseCount=a.base_count
}
else
return
end
if(a.buffData.buff_delete_trigger==b)then
if(a.buffData.buff_end_lua and a.buffData.buff_end_lua(c,d,nil,e,f,h)~=1)then
return
end
g.buffManager.removeBuffByID(a.hero,a.key_id)
return
end
if(a.buffData.trigger_lua)then
if(a.buffData.trigger_lua(c,d,nil,e,f,h)~=1)then
FightUtils:fightLog("buff fire fail",a.buffData.id,a.key_id,b)
FightUtils:fightTagLog("L72",a.buffData.id,a.key_id,b)
return
end
end
if a:checkRoundLimit()then
return
end
FightUtils:fightTagLog("L73",a.buffData.id,a.key_id,b)
a.roundLimitArray[_FIGHTLOGIC.round]=(a.roundLimitArray[_FIGHTLOGIC.round]or 0)+1
a:runBuff()
a:undateBuffCount(g.buffConst.BUFFFCOUNTTYPE_RUN)
end
function fireBuffBeAttckEffect(a)
if(a.buffData.trigger_effect and(not IS_SERVER))then
local b=g.databaseManager.effectReader
local c=b:getRowById(a.buffData.trigger_effect)
a.hero:addEffect(c,true)
return true
end
return false
end
function runBuff(a)
FightUtils:fightLog("buffRun:",a.buffData.id,a.key_id,"buffLevel:",a.level)
FightUtils:fightTagLog("L74",a.buffData.id,a.key_id,a.level)
a.RunNum=a.RunNum+1
if(not IS_SERVER and a.buffData.gift_name and a.senterHero.health>0)then
local b={}
b.isEnemy=a.senterHero.isEnemy
b.skillName=a.buffData.gift_name
b.htid=a.senterHero.htid
a.senterHero:addChildSkillName(b)
end
if(a.RunNum==1)then
a:changeState(false)
if((not IS_SERVER))then
if(a.buffData.is_pet_buff)then
a.hero:adjustArmaturePosition(1)
end
if(a.motionArmature)then
a:playArmatureWithIndex(a.effectInfo.default_play or 0)
if(#a.buffData.last_effect>1)then
for c=2,#a.buffData.last_effect do
local d=g.databaseManager.effectReader:getRowById(a.buffData.last_effect[c])
local e=true
if(a.buffData.count_release==g.buffConst.BUFFFCOUNTTYPE_RUN and a.buffData.base_count==1)then
e=false
end
local f=a.hero:addEffect(d,nil,e)
if(e)then
table.insert(a.othenEffect,f)
end
f:playArmatureWithIndex(0)
end
end
end
end
end
a:changeAttribute(false)
return true
end
function removeBuffRes(a)
if(IS_SERVER)then
return
end
if(a.motionArmature)then
if(#a.buffData.last_effect>0)then
for b=1,#a.othenEffect do
if(not tolua.isnull(a.othenEffect[b]))then
a.othenEffect[b]:removeFromParentAndCleanup(true)
end
end
end
end
end
local function _cleanupClientShaderAndRes(a)
a:removeBuffRes()
if(a.buffData.is_pet_buff and a.RunNum>0)then
a.hero:adjustArmaturePosition(2)
end
if(shaderMap[a.buffData.shader_type])then
for b=1,#a.hero.shardersStack do
if(a.hero.shardersStack[b].id==a)then
table.remove(a.hero.shardersStack,b)
break
end
end
local c=a.hero.shardersStack[#a.hero.shardersStack]
if c then
local d=c.color
if(d and#d>1)then
a.hero:setColor(ccc3(d[1],d[2],d[3]))
else
a.hero:setColor(ccc3(255,255,255))
end
a.hero:setShader(c.shader)
end
end
end
function removeBuff(a)
if(a.RunNum==0)then
if(not IS_SERVER)then
_cleanupClientShaderAndRes(a)
end
return false
end
a:changeState(true)
if((a.buffData.is_restore or 0)==1)then
a:changeAttribute(true)
end
if(not IS_SERVER)then
_cleanupClientShaderAndRes(a)
end
return true
end
function changeState(a,b)
local c=b and-1 or 1
if(a.buffData.effect_state)then
local d=g.databaseManager.buff_conditionReader:getInfoById(a.buffData.effect_state)
for e,f in pairs(a.hero.buffStates)do
if(a.hero.buffStates[e]>=0 and d[e]~=nil and d[e]>0)then
a.hero.buffStates[e]=a.hero.buffStates[e]+d[e]*c
end
end
end
local h=a.buffData.prototype_id
if(h)then
a.hero.buffStates[h]=(a.hero.buffStates[h]or 0)+c
end
end
function getEffectData(a,b)
b=b or""
local c="effect_data"..b
if(a.buffData[c]==nil)then
FightUtils:fightLog("no buffEffectDataKey:",c)
FightUtils:fightTagLog("L75",c)
return nil
end
local d=a.hero.getAttrs and a.hero:getAttrs()
local e=a.senterHero.getAttrs and a.senterHero:getAttrs()
local f=_FIGHTLOGIC.lastAttacker and _FIGHTLOGIC.lastAttacker:getAttrs()
local g=_FIGHTLOGIC.currentTarget and _FIGHTLOGIC.currentTarget:getAttrs()
local h={currentSkillDemage=_FIGHTLOGIC.lastAttacker and _FIGHTLOGIC.lastAttacker.currentSkillDemageValue or _FIGHTLOGIC.currentSkillDemage or 0,
skillLevel=a.skill.level,
level=a.level,
baseCount=a.base_count
}
local i=math.modf(a.buffData[c](d,e,a.base_count,f,g,h))
FightUtils:fightLog("buffEffectData:",i,b)
FightUtils:fightTagLog("L76",i,b)
if(a.buffData.rand_data)then
i=i+fightRandomSeed:next(-1*a.buffData.rand_data,a.buffData.rand_data,"R_10")
end
local j=a.buffData.effect_state
if(j==16 or j==64 or j==65)and f and(not a.buffData.is_jingli_buff)then
local k=_FIGHTLOGIC:getSkillRateByTeamId(f.team_id)
i=math.modf(i*k/10000)
end
if a.buffData.damage_type then
if e and d then
local l=a:_getDamageTypeValue()
i=math.modf(i*l)
end
end
if a.buffData.damage_deep then
local m=1
if d then
m=1+((d[a.buffData.damage_deep]and d[a.buffData.damage_deep]/10000)or 0)
m=math.max(m,0.2)
m=math.min(m,4)
end
i=math.modf(i*m)
end
return i
end
function changeAttribute(a,b)
if(a.buffData.effect_state~=nil)then
local c=a.change_attr_id
if(#c>0)then
for d=1,#c do
local e=0;
if(b)then
e=-1*(a.changeAttrNum[d]or 0)
a.changeAttrNum[d]=0
else
e=a:getEffectData(d)
a.changeAttrNum[d]=(a.changeAttrNum[d]or 0)+e
end
a.hero.heroUnit:changeAttr(c[d],e)
end
end
end
end
function getAllEffectData(a)local b=a:getEffectData()return b*a.last_rounds end
function checkRoundLimit(a)
local b=a.roundLimitArray[_FIGHTLOGIC.round]or 0
if b>=a.roundLimitNum then
return true
end
return false
end
function clampMaxHpBuffDelta(a,b,c,d)
local e=c or a.buffData
local f=d or a.hero
if e and e.is_maxhp_buff and f then
local g=1-f:getIgnoreDeduction()/Scale
g=math.max(g,0.0001)
g=math.min(g,1)
b=math.floor(b*g)
end
return b
end
function applyHealthDeltaWithTriggers(a,b,c)
if(b>0)then
fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_BEFOREADDHEALTH_TIME,a.senterHero,a.senterHero,a.hero)
fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_BEFOREBEADDHEALTH_TIME,a.hero,a.senterHero,a.hero)
b=UnitCalculator:getBuffActualCure(b,a.senterHero.heroUnit,a.hero.heroUnit)
end
FightUtils:fightLog("buff changeHealth",b)
FightUtils:fightTagLog("L78",b)
if(a.hero:checkBuffStates("is_bless")and b and b<0)then
b=math.modf(b*(a.hero.is_bless or 1))
end
if(a.hero:checkBuffStates("is_curse")and b and b>0)then
b=math.modf(b*(a.hero.is_curse or 1))
end
if(b>0)then
fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_ADDHEALTH_TIME_IGNORESTATE,a.hero,a.senterHero,a.hero)
end
local d=b
local e=(c~=nil)and c or(a.buffData["effect_state"]==123)
b=a.hero:changeHealth(b,false,false,a.senterHero,false,e,true)
if(b>0)then
fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_ADDHEALTH_TIME,a.senterHero,a.senterHero,a.hero)
fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_BEADDHEALTH_TIME,a.hero,a.senterHero,a.hero)
end
if(b~=0)then
fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_HEALTH_CHANGE_TIME,a.hero,a.senterHero,a.hero)
end
if d<0 then
if a.hero:getChangeGildedEnergy()>0 then
fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_GILDEDENERGY_CHANGE_TIME,a.hero,a.senterHero,a.hero)
end
end
FightTeamAttrManager:checkAttrModifiedAndNotify("all_shield",a.hero,a.senterHero,a.hero)
return b
end
function clampRageRefusal(a,b,c)
local d=c or a.hero
if(d and d:checkBuffStates("is_nuqi_refu_per")and b and b<0)then
local e=math.max(0,math.min(d.is_nuqi_refu_per or 0,1))
b=math.modf(b*(1-e))
end
return b
end
function applyRageDeltaWithRefusal(a,b,c)
if c then
FightUtils:fightLog("buffChangeSavePower",b)
FightUtils:fightTagLog("L77",b)
local d=a:clampRageRefusal(-b,a.hero)
a.senterHero:changeSavePower(-a.hero:changeSavePower(d,true),true)
fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFF_ANGERPOWER_UP,a.senterHero,a.hero,a.hero)
fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFF_ANGERPOWER_DOWN,a.hero,a.senterHero,a.hero)
if(b~=0)then
fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_ANGER_POWER_CHANGE_TIME,a.hero,a.senterHero,a.hero)
end
return d
end
FightUtils:fightLog("buff changeSavePower",b)
FightUtils:fightTagLog("L79",b)
b=a:clampRageRefusal(b,a.hero)
a.hero:changeSavePower(b,true)
if b>0 then
fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFF_ANGERPOWER_UP,a.hero,a.senterHero,a.hero)
else
fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFF_ANGERPOWER_DOWN,a.hero,a.senterHero,a.hero)
end
if(b~=0)then
fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_ANGER_POWER_CHANGE_TIME,a.hero,a.senterHero,a.hero)
end
return b
end
function _getDamageTypeValue(a)
local b=a.buffData["damage_type"]or 0
local c=a.hero.getAttrs and a.hero:getAttrs()
local d=a.senterHero.getAttrs and a.senterHero:getAttrs()
return UnitCalculator.computeDamageTypeFactor(d,c,b,0.1)
end end end,true)
_R("game/battle/buffs/manualBuffs/BuffAbsorbPower",function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
function runBuff(a)
if(not super.runBuff(a))then
return false
end
if(a.buffData["effect_data"]~=nil)then
local b=a:getEffectData()
a:applyRageDeltaWithRefusal(b,true)
end
return true
end end)
_R("game/battle/buffs/manualBuffs/BuffChangeAttrLimit",function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
function runBuff(a)
if(not super.runBuff(a))then
return false
end
if(a.buffData["effect_data"]~=nil)then
local b=a:getEffectData()
a._changeCont=b
local c=a.buffData.change_limit_attr
if(a.buffData["effect_state"]==144)then
a.hero.heroUnit:setLimitAttrPer(c,b,a.key_id,false)
elseif a.buffData["effect_state"]==145 then
a.hero.heroUnit:setLimitAttrRu(c,b)
end
end
return true
end
function removeBuff(a)
local b=a.buffData.change_limit_attr
if(a.buffData["effect_state"]==144)then
a.hero.heroUnit:setLimitAttrPer(b,-1*a._changeCont,a.key_id,true)
elseif a.buffData["effect_state"]==145 then
a.hero.heroUnit:setLimitAttrRu(b,-1*a._changeCont)
end
super.removeBuff(a)
end end)
_R("game/battle/buffs/manualBuffs/BuffChangeAttrNum",function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
function runBuff(a)
if(not super.runBuff(a))then
return false
end
if(a.buffData["effect_data"]~=nil)then
local b=a:clampMaxHpBuffDelta(a:getEffectData())
local c=a.buffData["effect_state"]
if(c==16 or c==64 or c==65 or c==123 or c==132)then
a:applyHealthDeltaWithTriggers(b,c==123)
elseif c==103 then
if b>0 then
a.hero:changeHpMaxValue(b)
end
elseif c==122 then
FightUtils:fightLog("buff changeSaveGoldPower",b)
FightUtils:fightTagLog("L87",b)
a.hero:changeSaveGoldPower(b,true)
if(b~=0)then
fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_GOLD_ANGER_POWER_CHANGE_TIME,a.hero,a.senterHero,a.hero)
end
elseif c==138 then
a.hero:changeGildedEnergyPower(b,a.senterHero,true,b>=0)
if b<0 and a.hero:getChangeGildedEnergy()>0 then
fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_GILDEDENERGY_CHANGE_TIME,a.hero,a.senterHero,a.hero)
end
elseif c==142 then
a.hero:changeGildedEnergyAdd(b,a.senterHero,true,b>=0)
elseif c==152 then
a.hero:changeCurGildedEnergy(b,a.senterHero,true,b>=0)
if b~=0 and a.hero:getChangeGildedEnergy()>0 then
fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_GILDEDENERGY_CHANGE_TIME,a.hero,a.senterHero,a.hero)
end
else
a:applyRageDeltaWithRefusal(b,false)
end
end
return true
end end)
_R("game/battle/buffs/manualBuffs/BuffChangeTargetType",function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
function runBuff(a)
if(not super.runBuff(a))then
return false
end
local b=a:getEffectData()
a.hero.realCom_atk.target_id=b
FightUtils:fightLog("更改目标表",a.buffData.id,a.hero.realCom_atk.record.target_id,b)
FightUtils:fightTagLog("L80",a.buffData.id,a.hero.realCom_atk.record.target_id,b)
return true
end
function removeBuff(a)
if(a.RunNum==0)then
return false
end
a.hero.realCom_atk.target_id=nil
super.removeBuff(a)
end end)
_R("game/battle/buffs/manualBuffs/BuffClean",function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
function runBuff(a)
if(not super.runBuff(a))then
return false
end
local b=a.buffData["ban_buff_state"]
local c=a.hero.buffsArray
local d={}
local e={}
if b and#b>0 and c then
for f,h in pairs(c)do
if h.buffData.effect_state then
local i=g.databaseManager.buff_conditionReader:getInfoById(h.buffData.effect_state)
for j,k in pairs(b)do
if i[k]and i[k]>0 and not e[f]then
e[f]=true
table.insert(d,f)
end
end
end
end
end
if d and#d>0 then
for l,m in pairs(d)do
g.buffManager.removeBuffByID(a.hero,m)
end
end
return true
end end)
_R("game/battle/buffs/manualBuffs/BuffCosplay",function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
function runBuff(a)
if(not super.runBuff(a))then
return false
end
local b=g.databaseManager.mapingReader:getRowById(a:getEffectData())
a.mapdata=b
if(b.hero_mapping)then
a.origonModel=a.hero.record.motion_id
a.hero:changeRoleModle(b.model_mapping)
end
if(b.angry_atk_mapping)then
a.hero:resetTags()
end
if(#b.skill_lv_mapping>0)then
a:changeRoleSkillLevel(b.skill_lv_mapping)
end
return true
end
function changeRoleSkill(a,b)
a.skillCom=clone(a.hero.heroUnit.skillCom)
a.skillComAdd=clone(a.hero.heroUnit.skillComAdd)
a.skillAngry=clone(a.hero.heroUnit.skillAngry)
a.skillPassive=clone(a.hero.heroUnit.skillPassive)
for c=1,#b do
g.skillManager.replaceSkill(a.hero,unpack(b[c]))
end
end
function removeBuff(a)
if(a.RunNum==0)then
return false
end
if(a.origonModel)then
a:changeRoleModle(a.origonModel,a.origonSize)
end
if(#a.mapdata.skill_mapping>0)then
a:changeRoleSkillLevel(a.mapdata.skill_lv_mapping,true)
end
if(#a.mapdata.skill_mapping>0)then
g.assetManager:removeEffectRes(a.hero.heroUnit)
a.hero.heroUnit.skillCom=a.skillCom
a.hero.heroUnit.skillComAdd=a.skillComAdd
a.hero.heroUnit.skillAngry=a.skillAngry
a.hero.heroUnit.skillPassive=a.skillPassive
g.skillManager.reSetSkillCD(a.hero)
g.assetManager:loadEffectRes(a.hero.heroUnit)
end
super.removeBuff(a)
end end)
_R("game/battle/buffs/manualBuffs/BuffCurseAndBlessAndUndeadAndSuper",function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
function runBuff(a)
if(not super.runBuff(a))then
return false
end
a.buffKey=nil
a.cont=0
if(a.buffData["effect_state"]==48)then
a.buffKey="is_bless"
a.cont=a:getEffectData()
elseif(a.buffData["effect_state"]==49)then
a.buffKey="is_curse"
a.cont=a:getEffectData()
elseif(a.buffData["effect_state"]==11)then
a.buffKey="is_super"
elseif(a.buffData["effect_state"]==85)then
a.buffKey="is_ignore_shield"
elseif(a.buffData["effect_state"]==137)then
a.buffKey="is_ignore_super"
a.cont=a:getEffectData()
elseif(a.buffData["effect_state"]==143)then
a.buffKey="is_nuqi_refu_per"
a.cont=a:getEffectData()
else
a.buffKey="is_undead"
end
a.cont=a.cont/10000
a.hero.buffStates[a.buffKey]=a.hero.buffStates[a.buffKey]+1
a.hero[a.buffKey]=a.cont*a.hero.buffStates[a.buffKey]
return true
end
function removeBuff(a)
if(a.RunNum==0)then
return false
end
a.hero.buffStates[a.buffKey]=a.hero.buffStates[a.buffKey]-1*a.RunNum
a.hero[a.buffKey]=a.cont*a.hero.buffStates[a.buffKey]
super.removeBuff(a)
end end)
_R("game/battle/buffs/manualBuffs/BuffDamageOrCureLimit",function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
function runBuff(a)
if(not super.runBuff(a))then
return false
end
a.numLimit=a:getEffectData()
local b=a.buffData["effect_state"]==54 and"damageLimit"or"cureLimit"
table.insert(a.hero[b],a)
table.sort(a.hero[b],function(a,c)
return a[b]<c[b]
end)
return true
end
function removeBuff(a)
if(a.RunNum==0)then
return false
end
local b=a.buffData["effect_state"]==54 and"damageLimit"or"cureLimit"
for c=#a.hero[b],1,-1 do
if(a.hero[b][c]==a)then
table.remove(a.hero[b],c)
end
end
super.removeBuff(a)
end end)
_R("game/battle/buffs/manualBuffs/BuffDetonate",function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
function runBuff(a)
if(not super.runBuff(a))then
return false
end
a.numLimit=a:getEffectData()
local b=a.buffData["detonate_buff"]
local c=a.hero.buffsArray
if b and#b>0 and c then
local d=0
for e,f in pairs(b)do
for h,i in pairs(c)do
if i.buffData.prototype_id==f then
local j=a:clampMaxHpBuffDelta(i:getAllEffectData(),i.buffData,a.hero)
d=d+j
g.buffManager.removeBuffByID(a.hero,h)
end
end
end
a:applyHealthDeltaWithTriggers(d,false)
end
return true
end end)
_R("game/battle/buffs/manualBuffs/BuffFireOtherBuff",function()return function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
local function _addBuffToLivingTargets(a,b,c)
if b and not g.util:tableIsNil(b)then
for d,e in pairs(b)do
if e and e.health and e.health>0 then
g.buffManager.addBuff(e,a.hero,c,_FIGHTLOGIC.round,_FIGHTLOGIC.currentSkillPosition,a.skill,a.level)
end
end
return true
end
return false
end
function runBuff(a)
if(not super.runBuff(a))then
return false
end
local b=a:getEffectData()
if(not IS_SERVER)then
local c=g.databaseManager.bufferReader:getInfoById(b)
local d=g.isLoadRes
g.isLoadRes=true
a:tryLoadRes({buffData=c},true)
g.isLoadRes=d
end
FightUtils:fightLog("buff触发buff",a.buffData.id,a.buffData["effect_state"])
FightUtils:fightTagLog("L81",a.buffData.id,a.buffData["effect_state"])
if(a.buffData["effect_state"]==43)then
g.buffManager.addBuff(a.hero,a.hero,b,_FIGHTLOGIC.round,_FIGHTLOGIC.currentSkillPosition,a.skill,a.level)
elseif(a.buffData["effect_state"]==44)then
g.buffManager.addBuff(a.senterHero,a.hero,b,_FIGHTLOGIC.round,_FIGHTLOGIC.currentSkillPosition,a.skill,a.level)
elseif(a.buffData["effect_state"]==45)then
LuaAssert(a.hero.attacker,"触发目标错误，当前英雄无攻击者"..a.buffData.id)
_FIGHTLOGIC.lastAttacker,_FIGHTLOGIC.currentTarget=_FIGHTLOGIC.currentTarget,_FIGHTLOGIC.lastAttacker
g.buffManager.addBuff(a.hero.attacker,a.hero,b,_FIGHTLOGIC.round,_FIGHTLOGIC.currentSkillPosition,a.skill,a.level)
_FIGHTLOGIC.lastAttacker,_FIGHTLOGIC.currentTarget=_FIGHTLOGIC.currentTarget,_FIGHTLOGIC.lastAttacker
elseif(a.buffData["effect_state"]==86)then
local e=a.hero.isEnemy and _FIGHTLOGIC.enemyTable or _FIGHTLOGIC.heroTable
_addBuffToLivingTargets(a,e,b)
elseif(a.buffData["effect_state"]==121)then
local f=a.buffData["buff_target_id"]
local h=nil
if f then
local i=g.databaseManager.targetReader:getInfoById(f)
if i then
h=FightTargetsSelecter:getTargets(a.hero,f or 101,_FIGHTLOGIC.roleArray,_FIGHTLOGIC.corpseArray)
end
end
if not _addBuffToLivingTargets(a,h,b)then
FightUtils:fightLog("buff触发buff effect104,无目标")
end
else
LuaAssert(a.hero.target,"触发目标错误，当前英雄无目标"..a.buffData.id)
g.buffManager.addBuff(a.hero.target,a.hero,b,_FIGHTLOGIC.round,_FIGHTLOGIC.currentSkillPosition,a.skill,a.level)
end
return true
end end end,true)
_R("game/battle/buffs/manualBuffs/BuffFireOtherSkill",function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
function runBuff(a)
if(not super.runBuff(a))then
return false
end
local b=require("game.battle.skill.Skill"):new()
_G.self=a
local c=loadstring(a["effect_value_1"].." ".."return data")()
_G.self=nil
b:setData(c,a.hero.heroUnit.level,a.hero.heroUnit)
_FIGHTLOGIC:attck(a.hero,b)
return true
end end)
_R("game/battle/buffs/manualBuffs/BuffFreezeAndStone",function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
function runBuff(a)
if(not super.runBuff(a))then
return false
end
a.hero:freezeSelf()
return true
end
function removeBuff(a)
if(a.RunNum==0)then
return false
end
super.removeBuff(a)
a.hero:unFreezeSelf()
end end)
_R("game/battle/buffs/manualBuffs/BuffGildedEnergy",function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
function runBuff(a)
if(not super.runBuff(a))then
return false
end
a.buffKey=nil
a.cont=0
if(a.buffData["effect_state"]==139)then
a.buffKey="is_gilded_limit"
a.cont=a:getEffectData()
elseif(a.buffData["effect_state"]==140)then
a.buffKey="is_gilded_super"
a.cont=a:getEffectData()
elseif(a.buffData["effect_state"]==141)then
a.buffKey="is_gilded_super_ignore"
a.cont=a:getEffectData()
end
a.cont=a.cont/10000
if(a.buffData["effect_state"]==139)then
a.hero.buffStates[a.buffKey]=a.hero.buffStates[a.buffKey]+1
if a.hero.buffStates[a.buffKey]==1 then
a.hero[a.buffKey]=a.cont
else
a.hero[a.buffKey]=math.min(a.hero[a.buffKey],a.cont)
a.hero[a.buffKey]=math.min(a.hero[a.buffKey],1)
a.hero[a.buffKey]=math.max(a.hero[a.buffKey],0)
end
a.hero["is_gilded_limit_arr"][a.key_id]=a.cont
else
a.hero.buffStates[a.buffKey]=a.hero.buffStates[a.buffKey]+1
a.hero[a.buffKey]=a.cont*a.hero.buffStates[a.buffKey]
end
return true
end
function removeBuff(a)
if(a.RunNum==0)then
return false
end
if a.buffData["effect_state"]==139 then
a.hero.buffStates[a.buffKey]=a.hero.buffStates[a.buffKey]-1*a.RunNum
a.hero["is_gilded_limit_arr"][a.key_id]=nil
if a.hero.buffStates[a.buffKey]>0 then
local b=1
local c=0
for d,e in pairs(a.hero["is_gilded_limit_arr"])do
if b==1 then
c=e
end
if b>1 then
c=math.min(c,e)
end
b=b+1
end
a.hero[a.buffKey]=c
else
a.hero[a.buffKey]=1
end
else
a.hero.buffStates[a.buffKey]=a.hero.buffStates[a.buffKey]-1*a.RunNum
a.hero[a.buffKey]=a.cont*a.hero.buffStates[a.buffKey]
end
super.removeBuff(a)
end end)
_R("game/battle/buffs/manualBuffs/BuffImmune",function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
function runBuff(a)
if(not super.runBuff(a))then
return false
end
a.buffKey=nil
if(a.buffData["effect_state"]==50)then
a.buffKey="is_ImmuneBuff"
g.buffManager.removeAllDebuffs(a.hero,1)
elseif(a.buffData["effect_state"]==51)then
a.buffKey="is_ImmuneDebuff"
g.buffManager.removeAllDebuffs(a.hero,2)
elseif(a.buffData["effect_state"]==53)then
a.immunePrototypeIDArray=a.buffData.immune_buff_id
table.insert(a.hero.immuneBuffIds,a.immunePrototypeIDArray)
FightUtils:fightLog("添加buff到免疫列表")
for b=1,#a.buffData.immune_buff_id do
if not a.hero.immuneBuffTb[a.buffData.immune_buff_id[b]]then
a.hero.immuneBuffTb[a.buffData.immune_buff_id[b]]={}
end
table.insert(a.hero.immuneBuffTb[a.buffData.immune_buff_id[b]],a.buffData.id)
end
for c=1,#a.immunePrototypeIDArray do
g.buffManager.removeBuffsByState(a.hero,a.immunePrototypeIDArray[c])
end
FightUtils:fightLog("immuneBuff")
elseif(a.buffData["effect_state"]==135)then
a.immuneIDArray=a.buffData.immune_buff_reId
table.insert(a.hero.immuneBuffRealIds,a.immuneIDArray)
for d=1,#a.immuneIDArray do
g.buffManager.removeBuffByBuffID(a.hero,a.immuneIDArray[d])
end
end
if(a.buffData["effect_state"]~=53 and a.buffData["effect_state"]~=135)then
a.hero.buffStates["is_ImmuneBuff"]=a.hero.buffStates[a.buffKey]+1
end
return true
end
function removeBuff(a)
if(a.RunNum==0)then
return false
end
if(a.buffData["effect_state"]==53)then
for b=#a.hero.immuneBuffIds,1,-1 do
if(a.hero.immuneBuffIds[b]==a.immunePrototypeIDArray)then
table.remove(a.hero.immuneBuffIds,b)
end
end
elseif(a.buffData["effect_state"]==135)then
for c=#a.hero.immuneBuffRealIds,1,-1 do
if(a.hero.immuneBuffRealIds[c]==a.immuneIDArray)then
table.remove(a.hero.immuneBuffRealIds,c)
end
end
else
a.hero.buffStates[a.buffKey]=a.hero.buffStates[a.buffKey]-a.RunNum
end
super.removeBuff(a)
end end)
_R("game/battle/buffs/manualBuffs/BuffNumShield",function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
function runBuff(a)
if(not super.runBuff(a))then
return false
end
a.shieldNum=0
if(a.buffData["effect_data"]~=nil)then
a.shieldNum=a.shieldNum+a:getEffectData()
end
if(a.RunNum==1)then
a.hero:undataNumshield(a)
if((not IS_SERVER))then
a.numlabel=CCLabelTTF:create("","",20)
local b=ISFIGHTDEBUG and a.numlabel:setString(a.shieldNum)
a.numlabel:setColor(ccc3(255,0,0))
a.numlabel:setZOrder(999)
if(a.hero.isEnemy)then
a.numlabel:setScaleX(-1)
end
local c=a:getContentSize()
a.numlabel:setPosition(c.width*0.5+200,c.height*0.5)
a:addChild(a.numlabel);
end
end
return true
end
function updataShieldNum(a,b)
a.shieldNum=a.shieldNum+b
if(not IS_SERVER)then
local c=ISFIGHTDEBUG and a.numlabel:setString(a.shieldNum)
end
local d=0
if(a.shieldNum<=0)then
d=a.shieldNum;
g.buffManager.removeBuffByID(a.hero,a.key_id)
end
return d
end
function removeBuff(a)
if(a.RunNum==0)then
return false
end
a.hero:undataNumshield(a,true)
super.removeBuff(a)
a.hero.buffStates.is_numshield=0
end end)
_R("game/battle/buffs/manualBuffs/BuffReverse",function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
function runBuff(a)
if(not super.runBuff(a))then
return false
end
if(a.buffData["effect_data"]~=nil)then
local b=a:getEffectData()
if a.hero.health<=0 then
FightUtils:fightLog("buff reverse",b)
FightUtils:fightTagLog("L83",b)
a.hero:revive()
a.hero:changeHealth(b,false,false,nil,false)
if(not IS_SERVER)then
if(_FIGHTLOGIC.roleActionArray[a.hero.hid])then
_FIGHTLOGIC.roleActionArray[a.hero.hid]=nil
end
end
end
end
return true
end end)
_R("game/battle/buffs/manualBuffs/BuffTeamAttrChange",function(...) module(...,seeall('game.battle.buffs.manualBuffs.BasicBuff'),_PS)
UnitCalculator=require("game.battle.unit.UnitCalculator"):ins()
fightSkillManager=require("game.battle.fight.fightManager.FightSkillManager"):ins()
FightTeamAttrManager=require("game.battle.fight.fightManager.FightTeamAttrManager"):ins()
function runBuff(a)
if(not super.runBuff(a))then
return false
end
if(a.buffData["effect_data"]~=nil)then
local b=a:getEffectData()
if(a.buffData["effect_state"]==150)then
local c=FightTeamAttrManager:getTeamAttrByStr("maxHp",a.hero.teamId~=g.fightConst.FTT_SELF)*b/10000
FightTeamAttrManager:changeOwnTeamAttr("all_shield",c,a.hero,a.senterHero)
FightTeamAttrManager:checkAttrModifiedAndNotify("all_shield",a.hero,a.senterHero,a.hero)
elseif(a.buffData["effect_state"]==151)then
local d=FightTeamAttrManager:getTeamAttrByStr("maxHp",a.hero.teamId~=g.fightConst.FTT_SELF)*b/10000
FightTeamAttrManager:changeOwnTeamAttr("all_attack_damage",d,a.hero,a.senterHero)
FightTeamAttrManager:checkAttrModifiedAndNotify("all_attack_damage",a.hero,a.senterHero,a.hero)
end
end
return true
end
function removeBuff(a)super.removeBuff(a)end end)
_R("game/battle/fight/FightConfig",function()return function(...) if(IS_SERVER)then
sendNotification=function()end
end
if(not IS_SERVER or IS_CLIENTTEST)then
DZJShader=require("game.battle.fight.shaders")
end
FightUtils=require("game.battle.fight.FightUtils"):ins()
FightReportCreater=require("game.battle.fight.FightReportCreater"):ins()
FightTargetsSelecter=require("game.battle.fight.FightTargetsSelecter"):ins()
FightEffectBitTag={}
function isAllowByEffectType(a)return not FightEffectBitTag[a]end
function fightPoint(a,b)
local c={x=a,y=b}
local d={__sub=function(a,b)return fightPoint(a.x-b.x,a.y-b.y)end,
__add=function(a,b)return fightPoint(a.x+b.x,a.y+b.y)end,
__mul=function(a,b)return fightPoint(a.x*b.x,a.y*b.y)end
}
setmetatable(c,d)
return c
end
function fightSize(a,b)
local c={width=a,height=b}
local d={__sub=function(a,b)return fightSize(a.width-b.width,a.height-b.height)end,
__div=function(a,b)return fightSize(a.width/b,a.height/b)end,
__mul=function(a,b)return fightSize(a.width*b,a.height*b)end
}
setmetatable(c,d)
return c
end
fightPositionInGrid={}
for i=0,4 do
for j=0,4 do
local index=i*5+j
fightPositionInGrid[index]=fightPoint(5-i,5-j)
end
end
function fightRect(a,b)
local c={origin=a,size=b}
c.init=function(a)
a.minX=math.min(a.origin.x,a.origin.x+a.size.width)
a.maxX=math.max(a.origin.x,a.origin.x+a.size.width)
a.minY=math.min(a.origin.y,a.origin.y+a.size.height)
a.maxY=math.max(a.origin.y,a.origin.y+a.size.height)
end
c:init()
c.containsPoint=function(a,b)
a:init()
return b.x>=a.minX and b.x<=a.maxX and b.y>=a.minY and b.y<=a.maxY
end
c.intersectsRect=function(a,b)
a:init()
return not(a.maxX<b.minX or b.maxX<a.minX or a.maxY<b.minY or b.maxY<a.minY)
end
c.intersectsRectArea=function(a,b)
if(not a:intersectsRect(b))then
return 0
end
local c={a.minX,a.maxX,b.minX,b.maxX}
table.sort(c,function(a,b)return a<b end)
local d=c[3]-c[2]
c={a.minY,a.maxY,b.minY,b.maxY}
table.sort(c,function(a,b)return a<b end)
local e=c[3]-c[2]
return d*e
end
return c
end
function getDistance(a,b)local c=a-b return math.sqrt(c.x*c.x+c.y*c.y)end
function getDistancePriorityByX(a,b)local c=a-b return math.abs(c.x)*1000+math.abs(c.y)end
function getDistancePriorityByY(a,b)local c=a-b return math.abs(c.x)+math.abs(c.y)*1000 end
function getDZJRandom(...)
local a=0
local b=os.clock()
math.randomseed(b)
for c=1,3 do
n=math.random(...)
a=n
end
return a
end
function fightPerformWithDelay(a,b)
if(b==0)then
a()
return
end
if(not _FIGHTLOGIC)then
return
end
g.util:performWithDelay(_FIGHTLOGIC.fightScene.delayNode,a,b)
end
function stopFightDelay()
if(not _FIGHTLOGIC)then
return
end
if(_FIGHTLOGIC and _FIGHTLOGIC.fightScene.delayNode and tolua.isnull(_FIGHTLOGIC.fightScene.delayNode))then
return
end
_FIGHTLOGIC.fightScene.delayNode:stopAllActions()
end
function getRoleTableData(a)
local b=nil
if(g.heroConst.isHero(a))then
b=g.databaseManager.heroReader:getInfoById(a)
b.isHero=true
else
b=g.databaseManager.monsterReader:getRowById(a)
end
return b
end end end,true)
_R("game/battle/fight/FightOperateLogic",function()return function(...)
module(...,seeall("lib.Class"),package.seeall)FightProxy=require("game.battle.fight.FightProxy")FightRole=require("game.battle.fight.FightRole")
RandomSeed=require("lib.RandomSeed")UnitCalculator=require("game.battle.unit.UnitCalculator"):ins()config=g.databaseManager.battleConfigReader:getInfoById(1)
fightSkillManager=require("game.battle.fight.fightManager.FightSkillManager"):ins()GodAnimalSkillManager=require("game.battle.fight.fightManager.GodAnimalSkillManager")
BeautySkillManager=require("game.battle.fight.fightManager.BeautySkillManager")SchemeSkillManager=require("game.battle.fight.fightManager.SchemeSkillManager")
TopAnimalManager=require("game.battle.fight.fightManager.TopAnimalManager")MilitarySkillManager=require("game.battle.fight.fightManager.MilitarySkillManager")
FightTeamAttrManager=require("game.battle.fight.fightManager.FightTeamAttrManager"):ins()if(not IS_SERVER)then
fightDialogReader=g.databaseManager.fightDialogReader fightResManager=require("game.battle.fight.fightManager.FightResManager"):ins()
fightSituationManager=require("game.battle.fight.fightManager.FightSituationManager"):ins()end local win_w=g.config.fixSize.width
local win_h=g.config.fixSize.height local function undataRandomSeed(seed)_G.fightRandomSeed=RandomSeed:new()
fightRandomSeed:setSeed(seed)FightUtils:fightLog("随机数种子",seed)FightUtils:fightTagLog("L2",seed)end
function ctor(self)self.WaitingFuncsQueu={}self.roleArray={}self.corpseArray={}self.militaryCounsellor={}
self.skillFireInfo={}self.roleActionArray={}self.currentEnemyTeam=0 self.skillIndex=0 self.attackRoundNum=0
self.fireRageType=0 self.isOperateLogic=true self.autoAttack=true self.fight_over=true g.isEnvironmentSkill=false
self._godAnimalSkillManager=GodAnimalSkillManager:new()self._beautySkillManager=BeautySkillManager:new()
self._schemeSkillManager=SchemeSkillManager:new()self._topAnimalManager=TopAnimalManager:new()self._militarySkillManager=MilitarySkillManager:new()
fightSkillManager:initData()self.angrySkillQueue={}self.nomalSkillQueue={}self.statisticalDataInfo={}g.buffManager.setOperateType(true)
self.proxy=FightProxy:ins()if not FightUtils or not FightReportCreater then require("game.battle.fight.FightConfig")
end FightUtils:clearData()FightReportCreater:clearData()if(not IS_SERVER)then self.isWaitingRes=false
self:setTimeScale(1)fightResManager:initData()fightSituationManager:initData()g.ballisticManager.clearData()
self.stepDebugTag=self.proxy:getFightTestState()self.changeOperateArray=self.proxy:getFightOperateType()
self.autoAttack=false end end
function preLoadRes(self)if(self.proxy._fightBaseData.bgPic and self.proxy._fightBaseData.bgPic[1])then
local bgData=g.databaseManager.battleBackgroundReader:getRowById(self.proxy._fightBaseData.bgPic[1])
sendNotification(g.fightNote.FN_UPDATABG,{bgInfo=bgData,teamAppearanceType=1})end local extraMonsterArray={}
for k,v in pairs(self.teamArrayData.extraMonster)do table.insert(extraMonsterArray,v)end local temp=(#extraMonsterArray>0)and fightResManager:addRoleResAndAudio(extraMonsterArray,nil,true)
local teamArray=self.teamArrayData.arrTeam1[1].arrHero fightResManager:addRoleResAndAudio(teamArray,false)
self:_addGodAnimalSkillRes(1)self:_addBeautySkillRes(1)self:_addSchemeSkillRes(1)self:_addTopAnimalSkillRes(1)
self:_addMilitarySkillRes(1)end
function _addGodAnimalSkillRes(self,key)local skills={}local temp=self.teamArrayData.arrTeam1[key]["arrGodAnimalSkill"]or{}
for _,arrSkill in pairs(temp)do for _,skill in ipairs(arrSkill)do table.insert(skills,skill)end end local temp=self.teamArrayData.arrTeam2[key]["arrGodAnimalSkill"]or{}
for _,arrSkill in pairs(temp)do for _,skill in ipairs(arrSkill)do table.insert(skills,skill)end end
fightResManager:addGodAnimalSkillRes(skills)end
function _addTopAnimalSkillRes(self,key)local skills={}local temp=self.teamArrayData.arrTeam1[key]["arrTopAnimalSkill"]or{}
for _,arrSkill in pairs(temp)do for _,skill in ipairs(arrSkill)do table.insert(skills,skill)end end local temp=self.teamArrayData.arrTeam2[key]["arrTopAnimalSkill"]or{}
for _,arrSkill in pairs(temp)do for _,skill in ipairs(arrSkill)do table.insert(skills,skill)end end
fightResManager:addTopAnimalSkillRes(skills)end
function _addBeautySkillRes(self,key)local skills={}local temp=self.teamArrayData.arrTeam1[key]["beautySkill"]or{}
for _,skill in ipairs(temp)do table.insert(skills,skill)end local temp=self.teamArrayData.arrTeam2[key]["beautySkill"]or{}
for _,skill in ipairs(temp)do table.insert(skills,skill)end fightResManager:addBeautySkillRes(skills)end
function _addSchemeSkillRes(self,key)local skills={}local temp=self.teamArrayData.arrTeam1[key]["schemeSkill"]or{}
for _,skill in pairs(temp)do table.insert(skills,skill)end local temp=self.teamArrayData.arrTeam2[key]["schemeSkill"]or{}
for _,skill in pairs(temp)do table.insert(skills,skill)end fightResManager:addSchemeSkillRes(skills)end
function _addMilitarySkillRes(self,key)local skills={}local temp=self.teamArrayData.arrTeam1[key]["militarySkill"]or{}
for _,skill in pairs(temp)do table.insert(skills,skill)end local temp=self.teamArrayData.arrTeam2[key]["militarySkill"]or{}
for _,skill in pairs(temp)do table.insert(skills,skill)end fightResManager:addMilitarySkillRes(skills)end
function isExistHeroOnStart(self)if(#self.proxy._fightBaseData.appearance_type>0)then return true end
local heroArray=self.teamArrayData.arrTeam1[1].arrHero local enemyArray=self.teamArrayData.arrTeam2[1].arrHero
local roleArray={heroArray,enemyArray}for i=1,#roleArray do for j=1,#roleArray[i]do local hero=roleArray[i][j]
if(hero.record.appearance==0 or not hero.record.appearance_speed)then return true end end end return false
end function start(self)self.teamArrayData=self.proxy:getFightData()self.fightDataRecord=self.proxy:getFightDataRecord()
self.rageQueue=self.proxy:getAttackerQuene()self.skillRate=self.proxy:getSkillRate()self.round_limit=config.round_limit
if(self.rageQueue)then FightUtils:fightLog("exist rageQueue")FightReportCreater.isReport=true self.autoAttack=true
end local function startFight()LuaAssert(self.teamArrayData.ret.brid,"get brid fail")FightUtils:setFightLogKeyById(self.teamArrayData.ret.brid)
FightUtils:fightLog("brid:",self.teamArrayData.ret.brid)FightUtils:fightTagLog("L4",self.teamArrayData.ret.brid)
if(self.proxy._fightBaseData.isDialog)then FightUtils:fightLog("situation fight",g.util:tableToString(self.proxy._fightBaseData.dialog))
FightUtils:fightTagLog("L5")end FightReportCreater:insertServerData(self.teamArrayData.ret)
FightReportCreater:insertFightBaseData(self.proxy._fightBaseData)self:goNextBattle()end if(not IS_SERVER)then
self:addErrorListener()if(self.teamArrayData)then self:preLoadRes()local isNoDelay=self:isExistHeroOnStart()
if(isNoDelay)then startFight()return end fightPerformWithDelay(function()startFight()end,1/60)else
LuaAssert(self.teamArrayData,"未取到战斗队伍信息")end else startFight()while(self.nextServerFunc)do local func=self.nextServerFunc
self.nextServerFunc=nil func()end end end
function addErrorListener(self)if(g.openTest)then return end _G.oldErrorHandler=_G.oldErrorHandler or _G.__G__TRACKBACK__
_G.__G__TRACKBACK__=function(msg)_G.sendNotification=self.oldSendNotification or _G.sendNotification _G.__G__TRACKBACK__=_G.oldErrorHandler or _G.__G__TRACKBACK__
self.oldSendNotification=nil _G.IS_SERVER=false _G.IS_CLIENTTEST=false collectgarbage("restart")
collectgarbage("collect")__G__TRACKBACK__("FIGHT_ERROR:"..msg)if(g.isDebug)then FightUtils:upLoadErrorBR(self.isDefFight,g.timeManager:getServerTime(),msg)
end end end function stop(self)self.fight_over=true self.allfight_over=true self.isWaitingRes=false self.proxy:clearData()
self.roleArray={}self.militaryCounsellor={}self.WaitingFuncsQueu={}if(not IS_SERVER)then fightResManager:clearData()end
self:setTimeScale(1)if(not IS_SERVER)then _G.__G__TRACKBACK__=_G.oldErrorHandler or _G.__G__TRACKBACK__
end end function directToEnd(self)FightUtils:fightLog("user click jumpButton")FightUtils:fightTagLog("L6")
self.fight_over=true self.WaitingFuncsQueu={}self.roleActionArray={}self.isWaitingNextStep=false self.allfight_over=true
self.skillRate={}stopFightDelay()if(self.isFreezeWorld)then FightUtils:unFreezeWorld(self)end for k,v in pairs(self.roleArray)do
v:setPosition(v.standPosition.x,v.standPosition.y)g.buffManager.removeAllBuffs(v)v:removeEffect()v:stand()
end g.ballisticManager.removeAllBullet()if(not self.fightDataRecord)then local fightReport=FightReportCreater:getReport()
if fightReport.rageQueue and#fightReport.rageQueue>0 then fightReport.rageQueue[#fightReport.rageQueue].isUserJump=true
else local skillInfo={}skillInfo.attackRoundNum=self.attackRoundNum skillInfo.skillIndex=self.skillIndex
skillInfo.fireRageType=self.fireRageType skillInfo.isUserJump=true FightReportCreater:insertRageQueue(skillInfo)
fightReport=FightReportCreater:getReport()end fightReport.isUserJump=true _G.IS_SERVER=true _G.IS_CLIENTTEST=true
self.oldSendNotification=sendNotification _G.sendNotification=function()end self.proxy:clearData()self.proxy:decodeFightReport(fightReport,true)
local oldLog=FightUtils.FightLogInfo local fightlogic=require("game.battle.fight.FightOperateLogic"):new()
FightUtils.FightLogInfo=oldLog _G._FIGHTLOGIC=fightlogic collectgarbage("stop")fightlogic:start()
collectgarbage("restart")collectgarbage("collect")fightlogic:stop()_G._FIGHTLOGIC=self _G.IS_SERVER=false
_G.IS_CLIENTTEST=false _G.sendNotification=self.oldSendNotification sendNotification(g.fightNote.FN_HEALTHCHANGE,{isEnemy=true,percent=fightlogic:updataHealthPercent(true,0)})
sendNotification(g.fightNote.FN_HEALTHCHANGE,{isEnemy=false,percent=fightlogic:updataHealthPercent(false,0)})
self.fightDataRecord=FightReportCreater:getReport()self.proxy:setLoseData(amf3 .encode(FightReportCreater:getReport()))
end local heroResoultInfo=self.fightDataRecord.heroResoultInfo[self.currentEnemyTeam]for i=1,#heroResoultInfo.team1 do
local heroInfo=heroResoultInfo.team1[i]local hero=self.roleArray[heroInfo.hid]if(hero and heroInfo.curHp>0)then
hero:changeHealth(heroInfo.curHp-hero.health,false,false,nil,false)hero:changeSavePower(heroInfo.curRage-hero.SkillPower)
hero:victory()elseif(hero)then hero:deathAction()end if(hero)then hero:removeTotalDemegeLabel()end end
local deathNum=0 for i=1,#heroResoultInfo.team2 do local heroInfo=heroResoultInfo.team2[i]local hero=self.roleArray[heroInfo.hid]
if(hero and heroInfo.curHp>0)then hero:changeHealth(heroInfo.curHp-hero.health,false,false,nil,false)hero:changeSavePower(heroInfo.curRage-hero.SkillPower)
hero.barNode:stopAllActions()hero.barNode:setOpacity(255)elseif(hero)then hero:deathAction()deathNum=deathNum+1
end if(hero)then hero:removeTotalDemegeLabel()end end if(deathNum>1)then AudioEngine.playEffectByID(1000033)
end sendNotification(g.fightNote.FN_UPDATANUMOFBALLET,{string=self.fightDataRecord.round.."/"..self.round_limit,string2=self.currentEnemyTeam.."/"..#self.teamArrayData.arrTeam2,round=self.fightDataRecord.round})
local data={}data.type=self.fightDataRecord.appraisal data.lastAttackerId=self.fightDataRecord.lastAttackerId
data.heroInfo=self.fightDataRecord.heroPercentInfo data.statisticalDataInfo=self.fightDataRecord.statisticalDataInfo
data.fightReport=GameUtil:zipData(amf3 .encode({info=lang("translate_16")}))if(not self.rageQueue)then
local fightReport=FightReportCreater:getReport()fightReport.isUserJump=true data.fightReport=GameUtil:zipData(amf3 .encode(fightReport))
self:saveReport()end data.brid=self.teamArrayData.ret.brid self.proxy:setStatisticalDataInfo(data.statisticalDataInfo)
fightPerformWithDelay(function()self:setTimeScale(1)sendNotification(g.fightNote.FN_FIGHTOVER,data)end,config.end_delay/1000)
end function isFightOver(self)if(#self.heroTable==0 or not self.teamArrayData.arrTeam2[self.currentEnemyID+1]or self.round==self.round_limit)then
return true end self:undataTeamHeroAndEnemy()if(self.fightConditionInfo[1]==3)then if(#self.heroTable<self.fightConditionInfo[2])then
return true end end if(self.fightConditionInfo[1]==4)then local currentHP=0 local allHP=0 for k,v in pairs(self.heroTable)do
currentHP=currentHP+v.health allHP=allHP+v.hp_base end if(allHP>0 and currentHP/allHP*100<self.fightConditionInfo[2]/100)then
return true end end return false end
function isBattleOver(self,isNewRound)self:undataTeamHeroAndEnemy()local diff=isNewRound and 1 or 0 local realEnemyTable={}
local realHeroTable={}for k,v in pairs(self.enemyTable)do if not v.isMilitaryCounsellor then table.insert(realEnemyTable,v)
end end for k,v in pairs(self.heroTable)do if not v.isMilitaryCounsellor then table.insert(realHeroTable,v)
end end if(#realEnemyTable==0 or#realHeroTable==0)then return true end if(self.round+diff==self.round_limit+1)then
return true end return false end
function getFightResultData(self)local heroInfo={}local realHero={}local realEnemy={}for k,v in pairs(self.heroTable)do
if not v.isMilitaryCounsellor then table.insert(realHero,v)end end for k,v in pairs(self.enemyTable)do if not v.isMilitaryCounsellor then
table.insert(realEnemy,v)end end for k,v in pairs(self.roleArray)do if(#realHero>0 and#realEnemy==0)then
v:victory()end v:removeTotalDemegeLabel()local hp_percent=v.health/v.hp_base*100 local rage_percent=v.SkillPower/v.rage_base*100
local info={}info.hp_percent=hp_percent info.rage_percent=rage_percent info.hid=v.hid table.insert(heroInfo,info)
end local data={}if(#realHero>0 and#realEnemy==0)then data.type=50 FightUtils:fightLog("战斗胜利")FightUtils:fightTagLog("L7")
elseif(self.round==self.round_limit and#realHero>0)then data.type=10 if(self.proxy._isPVP and self.teamArrayData.ret.atkTurn~=2)then
data.type=50 end FightUtils:fightLog("平局")FightUtils:fightTagLog("L8")else data.type=10 FightUtils:fightLog("战斗失败")
FightUtils:fightTagLog("L9")end if(self.fightConditionInfo[1]==1 and self.round==self.round_limit)then if(#realEnemy>0)then
data.type=10 FightUtils:fightLog("战斗条件强制失败")FightUtils:fightTagLog("L10")end elseif(self.fightConditionInfo[1]==2 and self.round==self.round_limit)then
if(#realHero>0)then data.type=50 FightUtils:fightLog("战斗条件强制胜利")FightUtils:fightTagLog("L11")end end if(self.fightConditionInfo[1]==3)then
if(#realHero>=self.fightConditionInfo[2])then data.type=50 else data.type=10 end end if(self.fightConditionInfo[1]==4)then
local currentHP=0 local allHP=0 for k,v in pairs(realHero)do currentHP=currentHP+v.health allHP=allHP+v.hp_base
end if(allHP>0 and currentHP/allHP*100>=self.fightConditionInfo[2]/100)then data.type=50 else data.type=10 end end
data.heroInfo=heroInfo data.fightReport={info=lang("translate_17")}data.lastAttackerId=self.lastOurAttacker and self.lastOurAttacker.hid
data.statisticalDataInfo=self:getStatisticalDataInfo()self.proxy:setStatisticalDataInfo(data.statisticalDataInfo)
data.brid=self.teamArrayData.ret.brid if(not FightReportCreater.isReport or IS_SERVER)then local fightReport=FightReportCreater:getReport()
fightReport.round=self.round fightReport.appraisal=data.type fightReport.lastAttackerId=self.lastOurAttacker and self.lastOurAttacker.hid
fightReport.heroPercentInfo=heroInfo fightReport.statisticalDataInfo=data.statisticalDataInfo data.fightReport=fightReport
else self.statisticalDataInfo=self.fightDataRecord.statisticalDataInfo self.proxy:setStatisticalDataInfo(self.fightDataRecord.statisticalDataInfo)
end if(not IS_SERVER)then data.fightReport=GameUtil:zipData(amf3 .encode(data.fightReport))end return data
end function getStatisticalDataInfo(self)local team1={allCure=0,allDamage=0,info={}}local team2={allCure=0,allDamage=0,info={}}
for k,v in pairs(self.statisticalDataInfo)do if(not v.isEnemy)then team1 .allCure=team1 .allCure+v.numOfCure
team1 .allDamage=team1 .allDamage+v.numOfDamage table.insert(team1 .info,v)else team2 .allCure=team2 .allCure+v.numOfCure
team2 .allDamage=team2 .allDamage+v.numOfDamage table.insert(team2 .info,v)end end return{team1=team1,team2=team2}
end function saveReport(self)if not FightReportCreater.isReport then self.proxy:setLoseData(amf3 .encode(FightReportCreater:getReport()))
end if(not g.openTest and not FightReportCreater.isReport)then local file=io.open(CCFileUtils:sharedFileUtils():getWritablePath().."/log.json","wb")
if(file)then local fightReport=FightReportCreater:getReport()local fightamf3Data=amf3 .encode(fightReport)
file:write(fightamf3Data or"")file:close()FightUtils:fightLog("存储战报",CCFileUtils:sharedFileUtils():getWritablePath())
else FightUtils:fightLog("打开文件错误")end end end
function battleEnd(self)local delayFunc=function()fightSkillManager:addAngrySkillByRageQuene(self)self.fireRageType=0
self.fight_over=true if(self:isFightOver())then self.allfight_over=true local data=self:getFightResultData()
if(not IS_SERVER)then self:saveReport()self:setTimeScale(1)sendNotification(g.fightNote.FN_FIGHTOVER,data)
elseif(IS_SERVER)then end if(g.isDebug)then FightUtils:fightLog("战斗技能串",table.concat(self.skillFireInfo,"\n"))
end FightUtils:fightLog("一共调用多少次随机数：",fightRandomSeed:getNum())return end self.currentEnemyID=self.currentEnemyID+1
if(not IS_SERVER)then local teamAppearanceType=self.proxy._fightBaseData.appearance_type and self.proxy._fightBaseData.appearance_type[self.currentEnemyTeam]
if(teamAppearanceType==2)then self:goNextBattle()else if(teamAppearanceType==3)then local picData=self.proxy._fightBaseData.bgPic[self.currentEnemyTeam]
if(self.proxy._fightBaseData.bgPic[self.currentEnemyTeam+1])then picData=self.proxy._fightBaseData.bgPic[self.currentEnemyTeam+1]
end local bgData=g.databaseManager.battleBackgroundReader:getRowById(picData)self:removeUnavailHero(true)
sendNotification(g.fightNote.FN_UPDATABG,{bgInfo=bgData,teamAppearanceType=teamAppearanceType})local teamArray=self.teamArrayData.arrTeam2[self.currentEnemyID].arrHero
fightResManager:addRoleResAndAudio(teamArray,true)end FightUtils:walkToEdgeOfbattle(self,teamAppearanceType)
end else self:goNextBattle()end end for k,v in pairs(self.roleArray)do g.buffManager.removeAllBuffs(v)end
FightReportCreater:insertFightResult(self.roleArray,self.corpseArray,self.currentHeroID,self.currentEnemyID,self.statisticalDataInfo)
self.fireRageType=7 if(not IS_SERVER)then fightSituationManager:playFightSituations(self,clone(self.dialogInfo["end_events"]),function()
FightUtils:fightLog("situation fight,timeTag:",self.fireRageType)FightUtils:fightTagLog("L12",self.fireRageType)
delayFunc()end)else delayFunc()end end
function goNextBattle(self)FightUtils:fightLog("goNextbattle")FightUtils:fightTagLog("L13")self.round=0
self.currentSkillPosition=0 self.heroHealthPercentInfo={{0,0},{0,0}}self.currentSkillAarray={}self.currentTriggerMotionSkill={}
self.triggerSkillConditionMap={}self.currentEnemyTeam=self.currentEnemyTeam+1 self.isReamDirty=true self.curTrigerSkillHid=0
local _arrSeed=self.teamArrayData and self.teamArrayData.ret and self.teamArrayData.ret.arrSeed
undataRandomSeed((_arrSeed and _arrSeed[self.currentEnemyTeam])or self.currentEnemyTeam)if(self.proxy._fightBaseData.fightCondition)then
self.fightConditionInfo=self.proxy:getFightCondition()[self.currentEnemyTeam]or{}else self.fightConditionInfo={}
end if(self.fightConditionInfo[1]==1 or self.fightConditionInfo[1]==2)then self.round_limit=self.fightConditionInfo[2]
end if(not IS_SERVER)then self.WaitingFuncsQueu={}sendNotification(g.fightNote.FN_UPDATANUMOFBALLET,{string=1 .."/"..self.round_limit,string2=self.currentEnemyTeam.."/"..#self.teamArrayData.arrTeam2,round=1})
if(self.proxy._fightBaseData.bgPic and self.proxy._fightBaseData.bgPic[self.currentEnemyTeam]and self.currentEnemyTeam>1)then
local bgData=g.databaseManager.battleBackgroundReader:getRowById(self.proxy._fightBaseData.bgPic[self.currentEnemyTeam])
local teamAppearanceType=self.proxy._fightBaseData.appearance_type and self.proxy._fightBaseData.appearance_type[self.currentEnemyTeam-1]
if(teamAppearanceType==3)then teamAppearanceType=1 end sendNotification(g.fightNote.FN_UPDATABG,{bgInfo=bgData,teamAppearanceType=(teamAppearanceType or 1)})
end sendNotification(g.fightNote.FN_UPDATANUMOFSOULSTONE,{self.teamArrayData.arrTeam1[self.currentHeroID or 1],self.teamArrayData.arrTeam2[self.currentEnemyID or 1]})
sendNotification(g.fightNote.FN_UPDATANUMOFSOULJADE,{self.teamArrayData.arrTeam1[self.currentHeroID or 1],self.teamArrayData.arrTeam2[self.currentEnemyID or 1]})
if(self.changeOperateArray and self.changeOperateArray[self.currentEnemyTeam])then sendNotification(g.fightNote.FN_FORCEFIGHTTYPE,{type=self.changeOperateArray[self.currentEnemyTeam]})
end sendNotification(g.fightNote.FN_REFREHEROICON,{team={}})local dialogID=self.proxy._fightBaseData.dialog and self.proxy._fightBaseData.dialog[self.currentEnemyTeam]or 0
if(dialogID>0)then self.dialogInfo=fightDialogReader:getInfoById(dialogID)else self.dialogInfo={}end self.rage_dialogIndex=1
end self.currentHeroID=self.currentHeroID or 1 self.currentEnemyID=self.currentEnemyID or 1 if(self.currentEnemyTeam==1)then
self:addRoles(self.currentHeroID)elseif((self.teamArrayData.ret.battleInfo.replaceInfo[self.currentEnemyTeam]or 0)>0)then
self.currentHeroID=self.currentHeroID+1 self:removeUnavailHero(false)self:addRoles(self.currentHeroID)end
self:removeUnavailHero(true)self:removeUnavailHeroFromSkillQueue()self:addEnemyRoles(self.currentEnemyID)
self.pvpCondition=(self.proxy._isPVP and self.autoAttack)FightTeamAttrManager:resetHeroAllAttrs(self,self.currentHeroID,self.currentEnemyID)
self:resetHeroTags()self:undataTeamHeroAndEnemy()for i=1,#self.heroTable do FightUtils:fightLog("init hero passiveSkill and triggerMap",self.heroTable[i].hid)
FightUtils:fightTagLog("L14",self.heroTable[i].hid)local hero=self.heroTable[i]self.heroHealthPercentInfo[1][1]=self.heroHealthPercentInfo[1][1]+hero.hp_base
self.heroHealthPercentInfo[1][2]=self.heroHealthPercentInfo[1][2]+hero.health fightSkillManager:firePassiveSkills(self,hero)
hero.heroUnit:setTriggerRange(function(record)local rangeID=record.trigger_target_range self.triggerSkillConditionMap[(record.trigger_condition or-1)]=true
return FightTargetsSelecter:getTargets(hero,rangeID or 101,self.roleArray,self.corpseArray)end)end for i=1,#self.enemyTable do
FightUtils:fightLog("init enemy passiveSkill and triggerMap",self.enemyTable[i].hid)FightUtils:fightTagLog("L15",self.enemyTable[i].hid)
local hero=self.enemyTable[i]self.heroHealthPercentInfo[2][1]=self.heroHealthPercentInfo[2][1]+hero.hp_base
self.heroHealthPercentInfo[2][2]=self.heroHealthPercentInfo[2][2]+hero.health fightSkillManager:firePassiveSkills(self,hero)
hero.heroUnit:setTriggerRange(function(record)local rangeID=record.trigger_target_range self.triggerSkillConditionMap[(record.trigger_condition or-1)]=true
return FightTargetsSelecter:getTargets(hero,rangeID or 101,self.roleArray,self.corpseArray)end)end self.maxHeroNum=0
self.maxEnemyNum=0 for k,v in pairs(self.roleArray)do if(v.isEnemy)then self.maxEnemyNum=self.maxEnemyNum+1
else self.maxHeroNum=self.maxHeroNum+1 end end if(not IS_SERVER)then local delayFunc=function()FightUtils:resetHeroPosition(self)
FightUtils:Admission(self)local heroDataInfo={}heroDataInfo.team=clone(self.heroTable)heroDataInfo.callback=function()
end sendNotification(g.fightNote.FN_REFREHEROICON,heroDataInfo)end fightSituationManager:playFightSituations(self,clone(self.dialogInfo["begin_events"]),delayFunc)
else for i=1,#self.heroTable do fightSkillManager:sendTriggerEvent(self,g.buffConst.BUFFFIRE_ROLEADMISSION_TIME,self.heroTable[i])
end for i=1,#self.enemyTable do fightSkillManager:sendTriggerEvent(self,g.buffConst.BUFFFIRE_ROLEADMISSION_TIME,self.enemyTable[i])
end self.fight_over=false if(self.teamArrayData.ret.battleInfo.environmentSkill)then fightSkillManager:fireEnvironmentSkill(self,self.heroTable[1],self.teamArrayData.ret.battleInfo.environmentSkill)
end fightSkillManager:sendTriggerEvent(self,g.buffConst.BUFFFIRE_TIME_FIGHTBEGIN,nil)self:fightRound()end
end function resetHeroTags(self)for k,v in pairs(self.roleArray)do v:resetTags()v.fireNumOfAngerSkill=0 v.fireNumOfNomalSkill=0
end sendNotification(g.fightNote.FN_UPDATAHEROTAG)self.nomalSkillQueue={}end
function removeUnavailHeroFromSkillQueue(self)for i=#self.angrySkillQueue,1,-1 do if(self.angrySkillQueue[i].unavail)then
table.remove(self.angrySkillQueue,i)end end for i=#self.nomalSkillQueue,1,-1 do if(self.nomalSkillQueue[i].unavail)then
table.remove(self.nomalSkillQueue,i)end end end
function setVisibleForEnemy(self,isVisible)for k,v in pairs(self.enemyTable)do v:setVisible(isVisible)if(v.showTotalDemegeLabel)then
v.showTotalDemegeLabel:setVisible(isVisible)end end end
function removeUnavailHero(self,isEnemy)if(not isEnemy)then for k,v in pairs(self.roleArray)do if(not v.isEnemy)then
FightUtils:fightLog("remove hero",v.htid)g.buffManager.removeAllBuffs(v)v:removeEffect()v:weakRemove()v.unavail=true
self.roleArray[k]=nil end end for k,v in pairs(self.corpseArray)do if(not v.isEnemy)then FightUtils:fightLog("remove hero corpse",v.htid)
g.buffManager.removeAllBuffs(v)v:removeEffect()v:weakRemove()v.unavail=true self.corpseArray[k]=nil end
end else for k,v in pairs(self.roleArray)do if(v.isEnemy)then FightUtils:fightLog("remove enemy",v.htid)g.buffManager.removeAllBuffs(v)
v:removeEffect()v:weakRemove()v.unavail=true self.roleArray[k]=nil end end for k,v in pairs(self.corpseArray)do
if(v.isEnemy)then FightUtils:fightLog("remove enemy corpse",v.htid)g.buffManager.removeAllBuffs(v)v:removeEffect()
v:weakRemove()v.unavail=true self.corpseArray[k]=nil end end end end
function AdmissionComplete(self,hero)if(hero)then FightUtils:fightLog("admissionComplete",hero.hid,type(hero.hid))
FightUtils:fightTagLog("L16",hero.hid,type(hero.hid))end self.AdmissionCompleteNum=self.AdmissionCompleteNum+1
if(self.AdmissionCompleteNum==self.AdmissionNum)then local percent=self:updataHealthPercent(true,0)
sendNotification(g.fightNote.FN_HEALTHCHANGE,{isEnemy=true,percent=percent})percent=self:updataHealthPercent(false,0)
sendNotification(g.fightNote.FN_HEALTHCHANGE,{isEnemy=false,percent=percent})self.AdmissionNum=0 self.AdmissionCompleteNum=0
local delayFunc=function()self:undataTeamHeroAndEnemy()for i=1,#self.heroTable do fightSkillManager:sendTriggerEvent(self,g.buffConst.BUFFFIRE_ROLEADMISSION_TIME,self.heroTable[i])
end for i=1,#self.enemyTable do fightSkillManager:sendTriggerEvent(self,g.buffConst.BUFFFIRE_ROLEADMISSION_TIME,self.enemyTable[i])
end self.fight_over=false if(self.teamArrayData.ret.battleInfo.environmentSkill)then fightSkillManager:fireEnvironmentSkill(self,self.heroTable[1],self.teamArrayData.ret.battleInfo.environmentSkill)
end fightSkillManager:sendTriggerEvent(self,g.buffConst.BUFFFIRE_TIME_FIGHTBEGIN,nil)self:fightRound()end
if(self.currentEnemyTeam==1 and not self.proxy._fightBaseData.hideFightEffect)then CCDirector:sharedDirector():getScheduler():setTimeScale(1)
self.fightScene:showFightBeginIcon(function()if(self.allfight_over)then return end self:setTimeScale()
delayFunc()end)else delayFunc()end end end local _BATTLE_SLOT_TO_GRID={[0]=6,[1]=7,[2]=8,[3]=11,[4]=12,[5]=13}
local _BATTLE_GRID_SLOTS={6,7,8,11,12,13}local function _resolveBattleGridIndex(self,heroData,isEnemy)
local rawPos=tonumber(heroData and heroData.position)or 0 if not(heroData and heroData.isMilitaryCounsellor)and _BATTLE_SLOT_TO_GRID[rawPos]then
rawPos=_BATTLE_SLOT_TO_GRID[rawPos]end local idx=rawPos+1 if not(heroData and heroData.isMilitaryCounsellor)and self and self.roleArray and config and config.position and config.position[idx]then
local targetTeam=isEnemy and g.fightConst.FTT_ENEMY or g.fightConst.FTT_SELF local function _isOccupied(gridIdx)
local cp=config.position[gridIdx]if not cp then return true end local sx=isEnemy and(-cp[1]+win_w)or cp[1]
local sy=cp[2]for _,r in pairs(self.roleArray)do if r and r.teamId==targetTeam and r.standPosition and not r.isDead then
if math.abs(r.standPosition.x-sx)<15 and math.abs(r.standPosition.y-sy)<15 then return true end end end
return false end if _isOccupied(idx)then for _,gSlot in ipairs(_BATTLE_GRID_SLOTS)do if not _isOccupied(gSlot+1)then
return gSlot+1 end end end end return idx end
function addRoles(self,key)local teamArray=self.teamArrayData.arrTeam1[key].arrHero if(not IS_SERVER and key~=1)then
fightResManager:addRoleResAndAudio(teamArray,false)self:_addGodAnimalSkillRes(key)end for i=1,#teamArray do
teamArray[i].isHero=g.heroConst.isHero(teamArray[i].htid)local postionIndex=_resolveBattleGridIndex(self,teamArray[i],false)
local po=fightPoint(config.position[postionIndex][1]-win_w*0.5,config.position[postionIndex][2])local po2=fightPoint(config.position[postionIndex][1],config.position[postionIndex][2])
local hero=FightUtils:addSingleRole(self,teamArray[i],g.fightConst.FTT_SELF,po,po2)end end
function addEnemyRoles(self,key)local teamArray=self.teamArrayData.arrTeam2[key].arrHero if(not IS_SERVER)then
local teamAppearanceType=self.proxy._fightBaseData.appearance_type and self.proxy._fightBaseData.appearance_type[self.currentEnemyTeam]
if(teamAppearanceType~=3)then fightResManager:addRoleResAndAudio(teamArray,true)end end for i=1,#teamArray do
teamArray[i].isHero=g.heroConst.isHero(teamArray[i].htid)local postionIndex=_resolveBattleGridIndex(self,teamArray[i],true)
local po=fightPoint(-config.position[postionIndex][1]+win_w*1.5,config.position[postionIndex][2])
FightUtils:addSingleRole(self,teamArray[i],g.fightConst.FTT_ENEMY,po,po-fightPoint(win_w*0.5,0))end end
function createSingleRole(self,heroData,isEnemy)heroData.isHero=g.heroConst.isHero(heroData.htid)local postionIndex=_resolveBattleGridIndex(self,heroData,isEnemy)
local role=nil if(not isEnemy)then local po=fightPoint(config.position[postionIndex][1]-win_w*0.5,config.position[postionIndex][2])
local po2=fightPoint(config.position[postionIndex][1],config.position[postionIndex][2])role=FightUtils:addSingleRole(self,heroData,g.fightConst.FTT_SELF,po,po2)
else local po=fightPoint(-config.position[postionIndex][1]+win_w*1.5,config.position[postionIndex][2])
role=FightUtils:addSingleRole(self,heroData,g.fightConst.FTT_ENEMY,po,po-fightPoint(win_w*0.5,0))end
return role end function undataTeamHeroAndEnemy(self)if(not self.isReamDirty)then return end self.heroTable={}
self.enemyTable={}self.hasGildTable={}self.hasGildTable[1]={}self.hasGildTable[2]={}self.heroNum=0 self.enemyNum=0
for k,v in pairs(self.roleArray)do if(v.isEnemy)then if not v.isMilitaryCounsellor then self.enemyNum=self.enemyNum+1
end if v.maxGildedEnergy>0 then table.insert(self.hasGildTable[2],v)end table.insert(self.enemyTable,v)
else if not v.isMilitaryCounsellor then self.heroNum=self.heroNum+1 end if v.maxGildedEnergy>0 then table.insert(self.hasGildTable[1],v)
end table.insert(self.heroTable,v)end end table.sort(self.heroTable,function(t1,t2)return t1 .position<t2 .position end)
table.sort(self.enemyTable,function(t1,t2)return t1 .position<t2 .position end)self.isReamDirty=false end
function getHeroByID(self,id,isContainCorpse)return self.roleArray[id]or self.corpseArray[id]end
function getheroByPosition(self,pos,isEnemy)for k,v in pairs(self.roleArray)do if(v.position==pos and v.isEnemy==isEnemy)then
return v end end for k,v in pairs(self.corpseArray)do if(v.position==pos and v.isEnemy==isEnemy)then
return v end end return nil end
function getMilitaryCounsellor(self)local heros={}local num=0 for k,v in pairs(self.militaryCounsellor)do
table.insert(heros,v)num=num+1 end return heros end
function updataRoundData(self)local roundData={}for k,v in pairs(self.roleArray)do local info={}info.hid=v.hid
info.curHp=v.health table.insert(roundData,info)end return roundData end
function _checkGodAnimalSkill(self,triggerTime,cb)if(self.round~=0 and self:isBattleOver(false))then self:battleEnd()
return end self._beautySkillManager:checkBeautySkill(self,triggerTime,function()self._schemeSkillManager:checkSchemeSkill(self,triggerTime,function()
self._militarySkillManager:checkMilitarySkill(self,triggerTime,function()self._topAnimalManager:checkTopAnimalSkill(self,triggerTime,function()
self._godAnimalSkillManager:checkGodAnimalSkill(self,triggerTime,cb)end)end)end)end)end
function beforAllAttackRound(self)local skillInfo=self:getNextSkillFromArray()if(skillInfo)then
FightUtils:fightLog("fire triggerSkill:befor all attack round")FightUtils:fightTagLog("L17")self:sentSkill(skillInfo[1],skillInfo[2],function()self:beforAllAttackRound()end)
return else self:goNextRound()end end
function fightRound(self)self:checkCollec()if(self.round~=0 and self:isBattleOver(true))then self:battleEnd()
return end self._godAnimalSkillManager:nextFightRound()self._topAnimalManager:nextFightRound()local skillInfo=self:getNextSkillFromArray()
if(skillInfo)then FightUtils:fightLog("fire triggerSkill:fightRound")FightUtils:fightTagLog("L17")self:sentSkill(skillInfo[1],skillInfo[2],function()self:fightRound()end)
return end local delayFuncNextRound=function()self:beforAllAttackRound()end local delayFunc=function()if(self.round>0 and self.round<11 and self.proxy._fightBaseData.isNeedRoundData)then
local roundData=self:updataRoundData()FightReportCreater:insertRoundData(roundData)end fightSkillManager:addAngrySkillByRageQuene(self)
self.fireRageType=0 FightUtils:fightLog("fightRound,timeTag:",self.fireRageType)self:undataTeamHeroAndEnemy()
self:resetHeroTrigerCurRound()self.round=self.round+1 sendNotification(g.fightNote.FN_UPDATANUMOFBALLET,{string=self.round.."/"..self.round_limit,round=self.round})
if self.proxy._fightBaseData.jumpRound and(self.round>self.proxy._fightBaseData.jumpRound)then self.proxy._fightBaseData.isJumpRound=true
sendNotification(g.fightNote.FN_JUMP_ROUND)end local mixnum=math.max(#self.heroTable,#self.enemyTable)
local num=0 local heroTable=self.heroTable local enemyTable=self.enemyTable if(self.teamArrayData.ret.atkTurn==2)then
local temp=heroTable heroTable=enemyTable enemyTable=temp end for i=1,mixnum do if(heroTable[i]and heroTable[i].realCom_atk)then
local hero=heroTable[i]table.insert(self.nomalSkillQueue,hero)num=num+1 hero.attackIndex=num hero.numOfAngerSkill=hero.record.rage_skill_limit or 1
end if(enemyTable[i]and enemyTable[i].realCom_atk)then local enemy=enemyTable[i]table.insert(self.nomalSkillQueue,enemy)
num=num+1 enemy.attackIndex=num enemy.numOfAngerSkill=enemy.record.rage_skill_limit or 1 end end self.currentSkillRole=nil
self.currentSkillPosition=0 fightSkillManager:sendTriggerEvent(self,g.buffConst.BUFFFIRE_BEFORALLATTACKROUND_TIME,nil)
fightSkillManager.fireTeam=nil self:_checkGodAnimalSkill(g.buffConst.BUFFFIRE_BEFORALLATTACKROUND_TIME,delayFuncNextRound)
end local delayFunc2=function()if(self.allfight_over)then return end local info=self.proxy._fightBaseData.showHero[self.currentEnemyTeam]
if not info then delayFunc()return end local heroID=info[1]or 0 local hero=info[2]and self:getheroByPosition(info[2],true)
if(self.round==0 and heroID>0 and hero)then local pos=hero:getBodyPositionByType(0,true)sendNotification(g.fightNote.FN_SHOWBOSSINFO,{heroID,delayFunc,pos})
else delayFunc()end end self.fireRageType=1 if(not IS_SERVER)then fightSituationManager:roundDialogFunc(self,delayFunc2)
else delayFunc()end end function addAngrySkillToQueue(self,role)local skillInfo={}skillInfo.atk=role.hid
skillInfo.attackRoundNum=self.attackRoundNum skillInfo.skillIndex=self.skillIndex skillInfo.fireRageType=self.fireRageType
role.isWaiting=true role.angrySkillInfo=skillInfo FightReportCreater:insertRageQueue(skillInfo)table.insert(self.angrySkillQueue,role)
if(not role.isFakeShowFireEffect)then role:changeRageEffectType(true)sendNotification(g.fightNote.FN_UNDATAROLEEFFECT,role)
end FightUtils:fightLog("insertAngrySkillToQueue",role.hid,self.attackRoundNum,self.skillIndex,self.fireRageType)
FightUtils:fightTagLog("L18",role.hid,self.attackRoundNum,self.skillIndex,self.fireRageType)end
function removeFromAngrySkillToQueue(self)for i=#self.angrySkillQueue,1,-1 do local hero=self.angrySkillQueue[i]
if(not self:checkBuffStates(hero,hero.realAngry_atk)or hero.SkillPower<100)then sendNotification(g.fightNote.FN_BEGINCOOLDOWN,{hero.hid})
hero.isWaiting=false hero:changeRageEffectType(false)table.remove(self.angrySkillQueue,i)end end if(self.pvpCondition and not IS_SERVER)then
for k,v in pairs(self.roleArray)do local hero=v if(not self:checkBuffStates(hero,hero.realAngry_atk)or hero.SkillPower<100)then
sendNotification(g.fightNote.FN_BEGINCOOLDOWN,{hero.hid})hero:changeRageEffectType(false)hero.isFakeShowFireEffect=false
end end end end function getNextSkillRole(self,NoPop)local role=nil if(#self.angrySkillQueue>0)then role=self.angrySkillQueue[1]
if(not NoPop)then table.remove(self.angrySkillQueue,1)role.prepareSkill=role.realAngry_atk end end if(#self.nomalSkillQueue>0 and role==nil)then
role=self.nomalSkillQueue[1]if(not NoPop)then table.remove(self.nomalSkillQueue,1)role.prepareSkill=role.realCom_atk
end end return role end function reSortnomalSkillQueue(self,isEnemy)if(#self.nomalSkillQueue<2 or self.nomalSkillQueue[1].isEnemy==self.nomalSkillQueue[2].isEnemy or self.nomalSkillQueue[1].isEnemy==isEnemy)then
return end local num=math.modf(#self.nomalSkillQueue/2)for i=1,num do if(self.nomalSkillQueue[2*i-1].isEnemy~=self.nomalSkillQueue[2*i].isEnemy)then
local tempHero=self.nomalSkillQueue[2*i-1]self.nomalSkillQueue[2*i-1]=self.nomalSkillQueue[2*i]self.nomalSkillQueue[2*i]=tempHero
local tempIndex=self.nomalSkillQueue[2*i-1].attackIndex self.nomalSkillQueue[2*i-1].attackIndex=self.nomalSkillQueue[2*i].attackIndex
self.nomalSkillQueue[2*i].attackIndex=tempIndex else break end end end
function getSkillDialogID(self,hero,skill,dialogKey)if(not self.dialogInfo or not self.dialogInfo[dialogKey])then
return nil end for k,v in pairs(self.dialogInfo[dialogKey])do local target=self:getHeroByID(v[1])if(target==hero and v[2]==skill.record.type)then
local num=v[2]==1 and hero.fireNumOfAngerSkill or hero.fireNumOfNomalSkill if(num==v[3])then local skillSituations=clone(v)
table.remove(skillSituations,1)table.remove(skillSituations,1)table.remove(skillSituations,1)return skillSituations
end end end return nil end function attackRound(self)if(self:isBattleOver())then self:battleEnd()return
end FightUtils:fightLog("attackRound,timeTag:",self.fireRageType)FightUtils:fightTagLog("L19",self.fireRageType)
local delayFunc3=function()self.attackRoundNum=self.attackRoundNum+1 self.isAttacking=false if self.triggerBeforeSkillRole then
self.currentSkillRole=self.triggerBeforeSkillRole self.triggerBeforeSkillRole=nil else self.currentSkillRole=self:getNextSkillRole()
end if(self.currentSkillRole)then FightUtils:fightLog("attackRound hero",self.currentSkillRole.hid)
FightUtils:fightTagLog("L20",self.currentSkillRole.hid)if(self.currentSkillRole.prepareSkill==self.currentSkillRole.realCom_atk)then
self.currentSkillPosition=self.currentSkillRole.attackIndex end if(self.currentSkillRole:isDeath()or not self:checkBuffStates(self.currentSkillRole,self.currentSkillRole.prepareSkill)or(self.currentSkillRole.prepareSkill==self.currentSkillRole.realAngry_atk and self.currentSkillRole.SkillPower<100))then
if(self.currentSkillRole.prepareSkill==self.currentSkillRole.realAngry_atk)then sendNotification(g.fightNote.FN_BEGINCOOLDOWN,{self.currentSkillRole.hid})
if self.currentSkillRole.angrySkillInfo and self.currentSkillRole:isDeath()then FightReportCreater:deleteRageQueue(self.currentSkillRole.angrySkillInfo,true)
self.currentSkillRole.angrySkillInfo=nil end self.currentSkillRole.isWaiting=false end if(self.currentSkillRole.prepareSkill==self.currentSkillRole.realCom_atk)then
self:undataTeamHeroAndEnemy()g.buffManager.undateRoundNum(self.heroTable,self.round,self.currentSkillPosition)
g.buffManager.undateRoundNum(self.enemyTable,self.round,self.currentSkillPosition)if(self.currentSkillRole:isDeath())then
self:reSortnomalSkillQueue(self.currentSkillRole.isEnemy)end end self.currentSkillRole:changeRageEffectType(false)
self.currentSkillRole.isFireFail=true FightUtils:fightLog("attackRound fail,goNext")FightUtils:fightTagLog("L21")
self.skillIndex=self.skillIndex+1 FightUtils:fightLog("skillIndex",self.skillIndex)FightUtils:fightTagLog("L100",self.skillIndex)
if(self.currentSkillRole.prepareSkill==self.currentSkillRole.realAngry_atk or self.currentSkillRole.prepareSkill==self.currentSkillRole.realCom_atk)then
self.currentSkillRole.isWaiting=false self:goNextRound()else self:attackRound()end return end if(self.currentSkillRole.prepareSkill==self.currentSkillRole.realAngry_atk)then
self.currentSkillRole.numOfAngerSkill=self.currentSkillRole.numOfAngerSkill-1 self.currentSkillRole.fireNumOfAngerSkill=self.currentSkillRole.fireNumOfAngerSkill+1
else self.currentSkillRole.fireNumOfNomalSkill=self.currentSkillRole.fireNumOfNomalSkill+1 end self.isAttacking=true
self.currentSkillRole.isFireFail=false local skillSituations=self:getSkillDialogID(self.currentSkillRole,self.currentSkillRole.prepareSkill,"pre_skill_events")
self.fireRageType=4 if(skillSituations and(not IS_SERVER))then fightSituationManager:playFightSituations(self,clone(skillSituations),function()
fightSkillManager:addAngrySkillByRageQuene(self)self.fireRageType=0 FightUtils:fightLog("befor skill dialog,timeTag:",self.fireRageType)
self:sentSkill(self.currentSkillRole,self.currentSkillRole.prepareSkill)end)else fightSkillManager:addAngrySkillByRageQuene(self)
self.fireRageType=0 self:sentSkill(self.currentSkillRole,self.currentSkillRole.prepareSkill)end else
fightSkillManager:sendTriggerEvent(self,g.buffConst.BUFFFIRE_ALLATTACKROUND_TIME,nil)g.buffManager.undateBuffCount(self.previousSkillRole,g.buffConst.BUFFFCOUNTTYPE_ROUND)
self:_checkGodAnimalSkill(g.buffConst.BUFFFIRE_ALLATTACKROUND_TIME,function()self:fightRound()end)end end
local delayFunc=function()if self._isNeedCheckGodAnimalSkill then self._topAnimalManager:checkTriggerAllAngerInRoundSkill(self,function()
self._godAnimalSkillManager:checkTriggerAllAngerInRoundSkill(self,function()delayFunc3()end)end)self._isNeedCheckGodAnimalSkill=false
else delayFunc3()end end local delayFunc2=function()self.fireRageType=3 if(IS_SERVER)then
fightSkillManager:addAngrySkillByRageQuene(self)self.fireRageType=0 delayFunc()else fightSituationManager:rageDialogFunc(self,function()
fightSkillManager:addAngrySkillByRageQuene(self)self.fireRageType=0 FightUtils:fightLog("rageDialogFunc,timeTag:",self.fireRageType)
delayFunc()end)end end self.previousSkillRole=self.currentSkillRole if(self.previousSkillRole)then self.previousSkillRole.isWaiting=false
fightSkillManager:sendTriggerEvent(self,g.buffConst.BUFFFIRE_ATTCKROUND_TIME,self.currentSkillRole)if(self.currentSkillRole.prepareSkill==self.currentSkillRole.realCom_atk)then
if self.currentSkillRole.isFireFail~=true then fightSkillManager:sendTriggerEvent(self,g.buffConst.BUFFFIRE_NORMALATTCKROUND_TIME,self.currentSkillRole)
end else if self.currentSkillRole.isFireFail~=true then fightSkillManager:sendTriggerEvent(self,g.buffConst.BUFFFIRE_ANGERSKILLROUND_TIME,self.currentSkillRole)
end end if(not self.currentSkillRole.isFireFail)then if(self.currentSkillRole.prepareSkill.record.channel==1 or self.currentSkillRole.prepareSkill.record.channel==2)then
g.buffManager.undateBuffCount(self.currentSkillRole,g.buffConst.BUFFFCOUNTTYPE_ATTACK)end end local tempDelayFunc=function()
self.fireRageType=6 if(not IS_SERVER)then local skillSituations=self:getSkillDialogID(self.currentSkillRole,self.currentSkillRole.prepareSkill,"after_skill_events")
if(skillSituations)then fightSituationManager:playFightSituations(self,clone(skillSituations),function()
fightSkillManager:addAngrySkillByRageQuene(self)self.fireRageType=0 FightUtils:fightLog("after skill dialog,timeTag:",self.fireRageType)
delayFunc2()end)else delayFunc2()end else fightSkillManager:addAngrySkillByRageQuene(self)self.fireRageType=0
delayFunc2()end end local skillInfo=self:getNextSkillFromArray()if(skillInfo)then self.triggerBeforeSkillRole=self:getNextSkillRole()
FightUtils:fightLog("fire triggerSkill:attackRound")FightUtils:fightTagLog("L22")self:sentSkill(skillInfo[1],skillInfo[2],tempDelayFunc)
else tempDelayFunc()end else delayFunc2()end end
function goNextRound(self)FightUtils:fightLog("goNextRound")local delayFunc2=function()self._isNeedCheckGodAnimalSkill=#self.angrySkillQueue==0
self:attackRound()end local delayFunc=function()local nomalSkillNextHero=self.nomalSkillQueue[1]if(nomalSkillNextHero)then
self:undataTeamHeroAndEnemy()local currentSkillPosition=nomalSkillNextHero.attackIndex-1 g.buffManager.undateRoundNum(self.heroTable,self.round,currentSkillPosition)
g.buffManager.undateRoundNum(self.enemyTable,self.round,currentSkillPosition)end FightUtils:fightLog("addAngrySkill")
fightSkillManager:addAngrySkill(self)self.fireRageType=0 delayFunc2()end self.fireRageType=2 if(not IS_SERVER)then
if(self.currentSkillRole and self.roleArray[self.currentSkillRole.hid]and not self.currentSkillRole:isDeath())then
local func=function()self.currentSkillRole:walk(self.currentSkillRole.attkMoveSpeed,self.currentSkillRole.standPosition,function()
self.currentSkillRole:stand()self.currentSkillRole:updataZOrder()table.insert(self.WaitingFuncsQueu,{delayFunc})
FightUtils:checkIsSkillNeedCompleteHurt(self)end,nil,nil,true)end if(self.roleActionArray[self.currentSkillRole.hid])then
table.insert(self.WaitingFuncsQueu,{func})FightUtils:checkIsSkillNeedCompleteHurt(self)else func()end
else table.insert(self.WaitingFuncsQueu,{delayFunc})FightUtils:checkIsSkillNeedCompleteHurt(self)end else
delayFunc()end end function getSkillData(self,attacker,targetsTable,skill)local skillData={}for i=1,#targetsTable do
self.currentTarget=targetsTable[i]targetsTable[i].attacker=attacker attacker.target=targetsTable[i]
fightSkillManager:addBuff(self.round,self.currentSkillPosition,skill.pre_add_buffers,attacker,attacker,skill)
fightSkillManager:beforeBuffsEvents(self,attacker,targetsTable[i],skill)local finalDamageAddNum=0 local finalUndamageAdd=0
if skill.record["channel"]==1 or skill.record["channel"]==2 then finalDamageAddNum,finalUndamageAdd=self:addDamageFinalAttr(attacker.heroUnit,targetsTable[i].heroUnit)
end local result=UnitCalculator:determineAttack(attacker.heroUnit,targetsTable[i].heroUnit,skill,self.proxy._isPVP,#targetsTable)
if skill.record["channel"]==1 or skill.record["channel"]==2 then self:reduceDamageFinalAttr(attacker.heroUnit,targetsTable[i].heroUnit,finalDamageAddNum,finalUndamageAdd)
end FightUtils:fightTagLog("L23",attacker.hid,targetsTable[i].hid,result.damage,result.cure_value,result.attackerPower,result.targetPower,result.killPower)
if(result.targetPower and skill.record.is_special_atk and i~=1)then result.targetPower=0 end result.targetPower=(result.targetPower~=0 and result.targetPower*(targetsTable[i].angryFactor or 1)or nil)
FightReportCreater:createSkillData(skillData,result,attacker,targetsTable[i],skill)fightSkillManager:sendTriggerEvent(self,g.buffConst.BUFFFIRE_EACHDAMAGE_TIME,attacker,attacker,targetsTable[i])
targetsTable[i].attacker=nil attacker.target=nil targetsTable[i].angryFactor=nil end self.currentTarget=nil
sendNotification(g.fightNote.FN_REFREHESKILLPOWER)if(g.isDebug)then local str=g.util:tableToString(skillData,true)
FightUtils:fightLog("UnitCalculator:",str)end return skillData end
function addChildSkills(self,hero,skill)FightUtils:fightLog("addChildSkills",#skill.child_skills)
FightUtils:fightTagLog("L24",#skill.child_skills)for i=1,#skill.child_skills do local isCanAdd=true local childSkill=skill.child_skills[i]
if childSkill and childSkill.record.child_trigger_condition and childSkill.record.child_trigger_condition~=0 and
childSkill.record.child_trigger_condition_lua and childSkill.record.child_trigger_condition_lua~=""then
isCanAdd=self:checkChildSkillsAvailibel(hero,childSkill)end if isCanAdd and childSkill and childSkill.record and childSkill.record.is_childskill_judge then
isCanAdd=childSkill:getChildSkillSuccess()end if isCanAdd then local child_skill=skill.child_skills[i]
table.insert(self.currentSkillAarray,{hero,child_skill})end end end
function checkChildSkillsAvailibel(self,_hero,skill)local hero=_hero:getAttrs()local roleArray,corpseArray,currentHeroID,currentEnemyID,statisticalDataInfo=self.roleArray,self.corpseArray,self.currentHeroID,self.currentEnemyID,self.statisticalDataInfo
if skill.record.child_trigger_condition and skill.record.child_trigger_condition~=0 and skill.record.child_trigger_condition_lua then
local s="function fun(skill,hero,roleArray,corpseArray,currentHeroID,currentEnemyID,statisticalDataInfo) local data = true %s return data end return fun"
s=string.format(s,skill.record.child_trigger_condition_lua)local func=loadstring(s)()return func(skill,hero,roleArray,corpseArray,currentHeroID,currentEnemyID,statisticalDataInfo)
end end function getNextSkillFromArray(self)local num=#self.currentTriggerMotionSkill for i=1,num do
table.insert(self.currentSkillAarray,table.remove(self.currentTriggerMotionSkill,1))end local skillInfo=table.remove(self.currentSkillAarray,1)
while(skillInfo~=nil and skillInfo[1]:isDeath()and not skillInfo[2].record.is_dead_spell)do skillInfo=table.remove(self.currentSkillAarray,1)
end if(skillInfo)then FightUtils:fightLog("getNextSkillFromArray",skillInfo[2].record.id,#skillInfo[2].pre_add_buffers,#skillInfo[2].final_add_buffers)
FightUtils:fightTagLog("L25",skillInfo[2].record.id,#skillInfo[2].pre_add_buffers,#skillInfo[2].final_add_buffers)
end return skillInfo end function getDeathSkillFromArray(self)local num=#self.currentTriggerMotionSkill
for i=1,num do table.insert(self.currentSkillAarray,table.remove(self.currentTriggerMotionSkill,1))end
local num=#self.currentSkillAarray for i=num,1,-1 do local skillInfo=self.currentSkillAarray[i]if(not skillInfo[2].record.is_dead_spell)then
table.remove(self.currentSkillAarray,i)end end return self.currentSkillAarray[1]end
function sentSkill(self,hero,skill,nextFunc,nextFuncData)if(self:isBattleOver()and not self:getDeathSkillFromArray()and not skill.record.is_dead_spell)then
if(not IS_SERVER and self.currentSkillRole and not self.currentSkillRole:isDeath())then self.currentSkillRole:walk(self.currentSkillRole.attkMoveSpeed,self.currentSkillRole.standPosition,function()
self.currentSkillRole:stand()self.currentSkillRole:updataZOrder()self:battleEnd()end)return end self:battleEnd()
return end self.skillNeedCompleteHurtCountTable={}self.roleActionArray={}if(skill==hero.realAngry_atk)then
sendNotification(g.fightNote.FN_BEGINCOOLDOWN,{hero.hid})end self.lastSkill=skill self.lastAttacker=hero
if(not hero.isEnemy)then self.lastOurAttacker=hero end local can_fire=self:checkBuffStates(hero,skill)
local targetsTable,randomInfo=FightTargetsSelecter:getTargets(hero,(skill.target_id or skill.record.target_id),self.roleArray,self.corpseArray,skill)
if(#targetsTable>0 and can_fire)then if(fightSkillManager:isAddChild(skill))then self:addChildSkills(hero,skill)
end if skill.record.type==1 or skill.record.type==2 then hero.numOfHurt=#targetsTable end skill.skillData=self:getSkillData(hero,targetsTable,skill)
if(skill==hero.realAngry_atk)then local rage_cost=hero.realAngry_atk.record.rage_cost if hero["rage_cost"]and hero["rage_cost"]<rage_cost then
rage_cost=hero["rage_cost"]end hero:changeRageEffectType(false)hero:changeSavePower(-1*rage_cost)
sendNotification(g.fightNote.FN_REFREHESKILLPOWER)self:resetHeroTrigerCurSkill(hero)elseif(skill==hero.realCom_atk)then
self:resetHeroTrigerCurSkill(hero)end if(not IS_SERVER)then self.skillNeedCompleteHurtCountTable[skill]=#skill.skillData.arrReaction*(#skill.record.phase_coef>0 and#skill.record.phase_coef or 1)
if(#skill.record.phase_coef>0)then local str=table.concat({skill.record.id,"mult_Phase_Skill",self.skillNeedCompleteHurtCountTable[skill],#skill.record.phase_coef}," ")
FightUtils:fightLog(str)FightUtils:fightTagLog("L26",str)end else self.skillNeedCompleteHurtCountTable[skill]=#skill.skillData.arrReaction
end if(not IS_SERVER or IS_CLIENTTEST)then local skillstr=table.concat({"**hero fire skill**:","heroID:",hero.hid,"skillID:",skill.record.id,"skillType:",(skill.record.type or 0),"heroName:",(hero.record.motion_id or""),(skill.record.motion_id or lang("translate_18")),"effectNum:",#skill.record.EFFECT+#skill.record.PROCESS}," ")
FightUtils:fightLog(skillstr)FightUtils:fightTagLog("L27",skillstr)if(g.isDebug)then table.insert(self.skillFireInfo,skillstr)
end end self.fireRageType=5 if(skill.record.motion_id)then LuaAssert(g.fightConst.armatureAction[skill.record.motion_id],"技能动作ID不合法:"..skill.record.motion_id)
end if(not IS_SERVER and(g.fightConst.armatureAction[skill.record.motion_id]or#skill.record.EFFECT+#skill.record.PROCESS>0))then
if(self.lastAttacker~=self.currentSkillRole or nextFunc)then hero.WaitingFunc=function()if(hero:isDeath())then
FightUtils:checkIsSkillNeedCompleteHurt(self)return end hero:walk(hero.attkMoveSpeed,hero.standPosition,function()
hero:stand()hero:updataZOrder()FightUtils:checkIsSkillNeedCompleteHurt(self)end)end end FightUtils:sentMotionSkill(self,skill)
else FightUtils:endAttck(self,skill,1)end end local unFreezeWorld=function()if(self.isFreezeWorld)then
FightUtils:unFreezeWorld(self)end end local getNextSkill=function()if(skill==hero.realAngry_atk)then hero.isWaiting=false
end fightSkillManager:addAngrySkillByRageQuene(self)self.fireRageType=0 FightUtils:fightLog("try getNextSkill,timeTag:",self.fireRageType)
FightUtils:fightTagLog("L28")self.skillIndex=self.skillIndex+1 FightUtils:fightTagLog("L100",self.skillIndex)
FightUtils:fightLog("skillIndex",self.skillIndex)local skillInfo=self:getNextSkillFromArray()FightUtils:fightLog("try getNextSkill over")
FightUtils:fightTagLog("L29")if(skillInfo)then FightUtils:fightLog("fire nextSkill")FightUtils:fightTagLog("L30")
if(not IS_SERVER)then table.insert(self.WaitingFuncsQueu,{function()unFreezeWorld()self:sentSkill(skillInfo[1],skillInfo[2],nextFunc,nextFuncData)
end})FightUtils:checkIsSkillNeedCompleteHurt(self)else self:sentSkill(skillInfo[1],skillInfo[2],nextFunc,nextFuncData)
end else if(nextFunc)then if(not IS_SERVER)then table.insert(self.WaitingFuncsQueu,{function()
unFreezeWorld()nextFunc(nextFuncData)end})FightUtils:checkIsSkillNeedCompleteHurt(self)else nextFunc(nextFuncData)
end else FightUtils:fightLog("no skill goNextRound")FightUtils:fightTagLog("L31")unFreezeWorld()self:goNextRound()
end end end if(not IS_SERVER)then local delayFunc=function()table.insert(self.WaitingFuncsQueu,{getNextSkill,true})
FightUtils:checkIsSkillNeedCompleteHurt(self)end if(skill.record.type==3 and skill.record.name and can_fire)then
local dataInfo={}dataInfo.isEnemy=hero.isEnemy dataInfo.type=1 dataInfo.skillName=skill.record.name
dataInfo.htid=hero.htid dataInfo.bingfu_tid=hero.bingfu_tid dataInfo.isBingFuSkill=skill["is_bingfu_skill"]
hero:addChildSkillName(dataInfo)fightPerformWithDelay(delayFunc,1)else delayFunc()end else self.nextServerFunc=getNextSkill
end end function heroBeAttcked(self,hero,info,skill,hurtNum)if(not self.skillNeedCompleteHurtCountTable[skill]and g.openTest)then
return end if(not IS_SERVER and not hero.currentHurtNum)then hero:removeTotalDemegeLabel()end local isDuck=andBit(info.reType,1)==0 and true or false
if(isDuck)then hero:showDeclareCharacter("dodge")FightUtils:heroBeAttckedComplete(self,skill,function()fightSkillManager:handleFinalBuffer(self,skill)end)
return end local isImmune=andBit(info.reType,8)==8 and true or false if(isImmune)then hero:showDeclareCharacter("immune")
FightUtils:heroBeAttckedComplete(self,skill,function()fightSkillManager:handleFinalBuffer(self,skill)end)
return end if(not IS_SERVER)then if(isAllowByEffectType(g.fightConst.effectType_hit)and not g.isLoadRes and not hero.isPetDefend)then
FightUtils:addHitEffect(self,hero,skill,hurtNum)end if(skill.record.hit_sound)then if skill.record.hunshi_display then
if(skill.record.hit_sound and not hero.hasPlaySoulStone)then hero.hasPlaySoulStone=true AudioEngine.playEffectByID(skill.record.hit_sound)
end else AudioEngine.playEffectByID(skill.record.hit_sound)end end local isParry=andBit(info.reType,2)==2 and true or false
if(isParry)then local effectInfo=g.databaseManager.effectReader:getRowById(359)hero:addEffect(effectInfo)
end local target=self:getHeroByID(skill.skillData.atk)if(not hero:checkBuffStates("is_freezing")and not isParry and target~=hero and not hero.isPetDefend)then
FightUtils:beAttackAction(self,hero,skill,hurtNum)end end if(self.corpseArray[hero.hid])then hero:revive()
fightSkillManager:firePassiveSkills(self,hero)end hero.currentHurtNum=hero.currentHurtNum or(#skill.record.phase_coef>0 and#skill.record.phase_coef or 1)
hero.currentHurtNum=hero.currentHurtNum-1 hero.currentHurtNum=hero.currentHurtNum>0 and hero.currentHurtNum or nil
local isLastHurtNum=not hero.currentHurtNum hero.isLastHurtNum=isLastHurtNum FightUtils:damageCalculate(self,hero,skill,info,hurtNum)
if(not IS_SERVER)then if(isLastHurtNum)then hero.hasPlaySoulStone=nil if hero:isDeath()then else
fightSkillManager:removeBuff(hero,skill)end end else if not hero:isDeath()then fightSkillManager:removeBuff(hero,skill)
end end FightUtils:fightLog("英雄伤害结算完成",hero.hid,skill.id)FightUtils:heroBeAttckedComplete(self,skill,function()fightSkillManager:handleFinalBuffer(self,skill)end)
end function checkBuffStates(self,hero,skill)if(skill==hero.realAngry_atk)then local state=hero:checkBuffStates("is_ban_rage_atk")
return not state elseif(skill==hero.realCom_atk)then local state=hero:checkBuffStates("is_ban_com_atk")
return not state elseif(skill.record.type==3)then if(skill.record.is_oppose_debuff)then return true end
local state=hero:checkBuffStates("is_ban_trig_atk")return not state end return true end
function updataHealthPercent(self,isEnemy,num)local index=isEnemy and 2 or 1 num=num or 0 local info=self.heroHealthPercentInfo[index]
info[2]=info[2]+num return info[2]/info[1]*100,{info[1],info[2]}end
function setTimeScale(self,scale,force)self.timeScale=scale or self.timeScale if not IS_SERVER then local max=g.databaseManager.currentConfigReader:getQuickenMultipleMax()
local diff=(max-1)/g.databaseManager.currentConfigReader:getQuickenGearNum()local speedNum=g.localDataManager:getNumber(g.pid..g.noteConst.NOTE_TIME_SCALE)or 0
speedNum=speedNum<=0 and(1+diff)or speedNum local speed_open=CCUserDefault:sharedUserDefault():getBoolForKey(g.pid..g.noteConst.NOTE_QUICK_OPEN)
if not speed_open then speedNum=0 end if(force==2)then self.timeScaleForce=false end if(self.timeScaleForce)then
return end if(force==1)then self.timeScaleForce=true CCDirector:sharedDirector():getScheduler():setTimeScale(speedNum+1)
return end CCDirector:sharedDirector():getScheduler():setTimeScale(speedNum+self.timeScale)end end
function regBattleGuide(self,battleGuideManager)self._battleGuideManager=battleGuideManager if self._battleGuideManager then
self.autoAttack=false self:setTimeScale(1)end end
function addDamageFinalAttr(self,attacker,targets)local attackAbilityType=attacker:getAbilityType()local targetsAbilityType=targets:getAbilityType()
local attackDamage=nil if attackAbilityType==1 then attackDamage=7 elseif attackAbilityType==2 then
attackDamage=8 end local finalDamageAddNum=0 if attackDamage then if attacker:getAttr(attackDamage)>targets:getAttr(attackDamage)then
local addAttrs=attacker:getAbilityAttrs()if addAttrs and addAttrs[51]then finalDamageAddNum=finalDamageAddNum+addAttrs[51]
end end end local targetsDamage=nil if targetsAbilityType==1 then targetsDamage=7 elseif targetsAbilityType==2 then
targetsDamage=8 end local finalUndamageAdd=0 if targetsDamage then if targets:getAttr(targetsDamage)>attacker:getAttr(targetsDamage)then
local addAttrs=targets:getAbilityAttrs()if addAttrs and addAttrs[52]then finalUndamageAdd=finalUndamageAdd+addAttrs[52]
end end end attacker:changeAttr(51,finalDamageAddNum)targets:changeAttr(52,finalUndamageAdd)return finalDamageAddNum,finalUndamageAdd
end function reduceDamageFinalAttr(self,attacker,targets,finalDamageAddNum,finalUndamageAdd)attacker:changeAttr(51,-1*finalDamageAddNum)
targets:changeAttr(52,-1*finalUndamageAdd)end
function getSkillRateByTeamId(self,id)if id and self.skillRate and self.skillRate[id..""]then return self.skillRate[id..""]
end return 10000 end function checkCollec(self)local roundCheck=false if IS_SERVER then if self.round>1 then
roundCheck=true end end if roundCheck and not IS_CLIENTTEST then local memeryCount=collectgarbage("count")
if memeryCount/1024>=300 then collectgarbage("collect")local memeryCountNew=collectgarbage("count")end
end end function resetHeroTrigerCurSkill(self,attacker)local curSkillHid=attacker.hid if self.curTrigerSkillHid==curSkillHid then
return end self.curTrigerSkillHid=curSkillHid if#self.hasGildTable[1]>0 then for i=1,#self.hasGildTable[1]do
self.hasGildTable[1][i].hasTrigergildCurSkill=false end end if#self.hasGildTable[2]>0 then for i=1,#self.hasGildTable[2]do
self.hasGildTable[2][i].hasTrigergildCurSkill=false end end end
function resetHeroTrigerCurRound(self)self.curTrigerSkillHid=0 if#self.hasGildTable[1]>0 then for i=1,#self.hasGildTable[1]do
self.hasGildTable[1][i].hasTrigergildCurSkill=false end end if#self.hasGildTable[2]>0 then for i=1,#self.hasGildTable[2]do
self.hasGildTable[2][i].hasTrigergildCurSkill=false end end end
end end,true)
_R("game/battle/fight/FightProxy",function()return function(...) module(...,_SC"BaseProxy",_PS)
HeroUnit=require("game.battle.unit.HeroUnit")
SkillFactory=require("game.battle.skill.SkillFactory")
UnitFactory=require("game.battle.unit.UnitFactory")
_ins=nil
_fightData=nil
_fightData_record=nil
_fight_test_state=false
_fight_ui_visible=true
local boolKey={hideFightEffect=true,
isDialog=true,
isJump=true,
isHidePauseBtn=true,
isShowBarrage=true,
isShowBarrageBtn=true,
isNeedRoundData=true}
function ins(a)
_ins=_ins or a:new()
_ins._fightBaseData=_ins._fightBaseData or{}
return _ins
end
function setFightBaseData(a,b)
b=b or{}
a._fightBaseData=a._fightBaseData or{}
for c,d in pairs(b)do
if(boolKey[c])then
a._fightBaseData[c]=(d==true or d==1)
else
a._fightBaseData[c]=d
end
end
a._fightBaseData.bgPic=a._fightBaseData.bgPic or{}
a._fightBaseData.appearance_type=a._fightBaseData.appearance_type or{}
a._fightBaseData.fightCondition=a._fightBaseData.fightCondition or{}
a._fightBaseData.showHero=a._fightBaseData.showHero or{}
a._fightBaseData.isforceTimeScale1=((a._fightBaseData.isforceTimeScale1==true)and{true}or{false})[1]
end
function getFightCondition(a)
if(a._fightData_record)then
return a._fightData_record.fightBaseData.fightCondition
else
return a._fightBaseData.fightCondition
end
end
function setFightOperateType(a,b)a.operateTypeArray=b end
function getFightOperateType(a)return a.operateTypeArray end
function setFightTestState(a,b)a._fight_test_state=b end
function getFightTestState(a)return a._fight_test_state end
function setFightUIVisible(a,b)a._fight_ui_visible=b end
function getFightUIVisible(a)return a._fight_ui_visible end
function setFightData(a,b)a:parseBattleInfo(b)end
function getUserInfo(a)
if(a._fightData)then
return a._fightData.ret.userInfo
end
end
function getStatisticalDataInfo(a)return a.statisticalDataInfo end
function setStatisticalDataInfo(a,b)a.statisticalDataInfo=b end
function getIsDialog(a)return a._fightBaseData.isDialog end
function setLoseData(a,b)a.__loseTemp=b end
function getLoseData(a)return a.__loseTemp end
function parseBattleInfo(a,b)
local c=b["battleInfo"]
local d=b["userInfo"]
d=toarray(d)
local e={}
e["arrTeam1"],e["arrTeam2"],e["extraMonster"]={},{},{}
for f,g in pairs(c["arrTeam1"])do
f=tonumber(f)
e["arrTeam1"][f]=a:_creatTeamInfo(g,d[1],1)
end
for h,i in pairs(c["arrTeam2"])do
h=tonumber(h)
e["arrTeam2"][h]=a:_creatTeamInfo(i,d[2],2)
end
for j,k in pairs(c["arrTeam1"])do
j=tonumber(j)
local l=c["arrTeam2"]and c["arrTeam2"][j]
local m=nil
local n=nil
if l and k["morale"]and l["morale"]then
if k["morale"]>l["morale"]then
m=e["arrTeam1"][j]
elseif k["morale"]<l["morale"]then
m=e["arrTeam2"][j]
end
end
if m then
for o,p in pairs(m["arrHero"])do
for q,r in pairs(p:getMoraleAttrs())do
p:changeAttr(tonumber(q),r)
end
end
end
if l and k["purpleGold_morale"]and l["purpleGold_morale"]then
if k["purpleGold_morale"]>l["purpleGold_morale"]then
n=e["arrTeam1"][j]
elseif k["purpleGold_morale"]<l["purpleGold_morale"]then
n=e["arrTeam2"][j]
end
end
if n then
for s,t in pairs(n["arrHero"])do
for u,v in pairs(t:getPurpleGoldMoraleAttrs())do
t:changeAttr(tonumber(u),v)
end
end
end
local w=nil
local x=e["arrTeam1"][j]["soul_stone_power"]
local y=(e["arrTeam2"]and e["arrTeam2"][j]and e["arrTeam2"][j]["soul_stone_power"])or 0
if x and y then
if x>y then
w=e["arrTeam1"][j]
elseif x<y then
w=e["arrTeam2"][j]
end
end
if w then
for z,A in pairs(w["arrHero"])do
for B,C in pairs(A:getSoulStonePowAttrs())do
if B=="111"then
A.maxHp=A.maxHp+C
A.curHp=A.curHp+C
else
A:changeAttr(tonumber(B),C)
end
end
end
end
local D=nil
local E=e["arrTeam1"][j]["soulJadeQi"]
local F=e["arrTeam2"][j]["soulJadeQi"]or 0
if E and F then
if E>F then
D=e["arrTeam1"][j]
elseif E<F then
D=e["arrTeam2"][j]
end
end
if D then
for G,H in pairs(D["arrHero"])do
for I,J in pairs(H:getSoulJadePowAttrs())do
if I=="111"then
H.maxHp=H.maxHp+J
H.curHp=H.curHp+J
else
H:changeAttr(tonumber(I),J)
end
end
end
end
local K=nil
if k["jobLv"]and l["jobLv"]then
if k["jobLv"]>l["jobLv"]then
K=e["arrTeam1"][j]
elseif k["jobLv"]<l["jobLv"]then
K=e["arrTeam2"][j]
end
end
if K then
for L,M in pairs(K["arrHero"])do
for N,O in pairs(K["jobAttrs"])do
M:changeAttr(tonumber(N),O)
end
end
end
end
if(c["extraMonster"])then
for P,Q in pairs(c["extraMonster"])do
local R=UnitFactory:ins():creatUnit(Q)
e["extraMonster"][P]=R
R:setDressId(d[1]["dress_id"])
end
end
e["ret"]=b
a._isPVP=(b.battleInfo.isPVP==true or b.battleInfo.isPVP==1)
a._fightData=e
end
function _creatTeamInfo(a,b,c,d)
local e={}
local f={}
b["arrGodAnimalInfo"]=b["arrGodAnimalInfo"]or{}
for g,h in pairs(b["arrGodAnimalInfo"])do
f[tonumber(g)]=UnitFactory:ins():creatGodAnimalUnit(h,d,c["fight_force"])
end
b["arrGodAnimalSkill"]=b["arrGodAnimalSkill"]or{}
local i={}
for j,k in pairs(b["arrGodAnimalSkill"])do
i[tonumber(j)]={}
for l,m in pairs(k)do
if#m>1 then
local n=SkillFactory:ins():creatSkill(m,c["fight_force"])
i[tonumber(j)][l]=n
n["godAnimalUnit"]=f[tonumber(j)]
if(n["godAnimalUnit"]==nil)then
Logger.showFatal("godAnimalUnit不合法")
end
end
end
end
local o={}
b["arrTopAnimalInfo"]=b["arrTopAnimalInfo"]or{}
for p,q in pairs(b["arrTopAnimalInfo"])do
o[tonumber(p)]=UnitFactory:ins():creatTopAnimalUnit(q,d,c["fight_force"])
end
b["arrTopAnimalSkill"]=b["arrTopAnimalSkill"]or{}
local r={}
for s,t in pairs(b["arrTopAnimalSkill"])do
r[tonumber(s)]={}
for u,v in pairs(t)do
if#v>1 then
local w=SkillFactory:ins():creatSkill(v,c["fight_force"])
r[tonumber(s)][u]=w
w["topAnimalUnit"]=o[tonumber(s)]
if(w["topAnimalUnit"]==nil)then
Logger.showFatal("topAnimalUnit不合法")
end
end
end
end
b["beautySkill"]=b["beautySkill"]or{}
local x={}
for y,z in ipairs(b["beautySkill"])do
if z then
local A=SkillFactory:ins():creatSkill({z,1},c["fight_force"])
x[y]=A
end
end
e["beautySkill"]=x
b["schemeSkill"]=b["schemeSkill"]or{}
local B={}
for C,D in pairs(b["schemeSkill"])do
if D and D~=0 then
local E=SkillFactory:ins():creatSkill({D,1},c["fight_force"])
B[tonumber(C)]=E
end
end
e["schemeSkill"]=B
b["militarySkill"]=b["militarySkill"]or{}
local F={}
for G,H in pairs(b["militarySkill"])do
if H and H~=0 then
local I=SkillFactory:ins():creatSkill({H,1},c["fight_force"])
F[G]=I
end
end
e["militarySkill"]=F
e["arrGodAnimalSkill"]=i
e["arrTopAnimalSkill"]=r
e["jobAttrs"]=b["jobAttrs"]
e["arrHero"]={}
e["curRage"]=b["curRage"]
e["rageMax"]=b["rageMax"]
e["soul_stone_power"]=c["soul_stone_power"]or 0
e["soulJadeQi"]=c["soulJadeQi"]or 0
e["arrGodAnimalAngerPer"]=b["arrGodAnimalAngerPer"]or{}
e["allHeroAttr"]=b["allHeroAttr"]or{}
e["arrBingFuPer"]=b["arrBingFuPer"]or{}
for J,K in pairs(b["arrHero"])do
J=tonumber(J)
local L=UnitFactory:ins():creatUnit(K,d)
e["arrHero"][J]=L
L:setDressId(c["dress_id"])
end
if b["arrCounsellor"]then
for M,N in pairs(b["arrCounsellor"])do
local O=#e["arrHero"]+1
N.isMilitaryCounsellor=true
local P=UnitFactory:ins():creatUnit(N,d)
e["arrHero"][O]=P
end
end
return e
end
function getFightData(a)return a._fightData end
function getFightDataRecord(a)return a._fightData_record end
function getSkillRate(a,b)
if(a._fightData)then
return a._fightData.ret.battleInfo.skillRate or{}
end
end
function decodeFightReport(a,b,c)
g.svnversion=g.svnversion or{}
if(not IS_SERVER or IS_CLIENTTEST)then
if(not b)then
if(a._fightData_record.serverData)then
a:setFightData(a._fightData_record.serverData)
end
return
end
a._fightData_record=b
if(not c)then
a._fightData_record=amf3 .decode(GameUtil:unzipData(b))
end
a:setFightBaseData(a._fightData_record.fightBaseData)
a._fightBaseData.isJump=true
a._fightBaseData.jumpConditionStr=nil
if(a._fightData_record.serverData)then
a:setFightData(a._fightData_record.serverData)
end
if(not g.openTest)then
local d=io.open(CCFileUtils:sharedFileUtils():getWritablePath().."/log.json","wb")
if d then
local e=amf3 .encode(a._fightData_record)
d:write(e or"")
d:close()
end
end
a:setLoseData(amf3 .encode(a._fightData_record))
Logger.showInfo("后端战斗计算时间%f",a._fightData_record.runTime)
else
a._fightData_record=b
g.clientSvnVersion=b.svnVersion or 0
g.clientCsvSvnVersion=b.csvSvnVersion or 0
a._fightBaseData.bgPic=a._fightData_record.fightBaseData.bgPic
a._fightBaseData.appearance_type=a._fightData_record.fightBaseData.appearance_type or{}
a._fightBaseData.dialog=a._fightData_record.fightBaseData.dialog
a._fightBaseData.isDialog=a._fightData_record.fightBaseData.isDialog
a._fightBaseData.isJump=a._fightData_record.fightBaseData.isJump
a._fightBaseData.showHero=a._fightData_record.fightBaseData.showHero or{}
a._fightBaseData.hideFightEffect=a._fightData_record.fightBaseData.hideFightEffect
a._fightBaseData.isShowBarrage=a._fightData_record.fightBaseData.isShowBarrage
a._fightBaseData.isShowBarrageBtn=a._fightData_record.fightBaseData.isShowBarrageBtn
a._fightBaseData.isNeedRoundData=a._fightData_record.fightBaseData.isNeedRoundData
end
end
function isSuccessFight(a)return a._fightData_record.appraisal==50 end
function getAttackerQuene(a)
if(not a._fightData_record)then
return nil
end
return a._fightData_record.rageQueue
end
function clearData(a)
a._fightData=nil
a._fightData_record=nil
a._fightBaseData={}
a.operateTypeArray=nil
a.statisticalDataInfo=nil
end
function sendGetBattleInfoRequset(a,b,c)
g.network:sendMsg("battle.testGetTokenBattle",
function(b,d)
a:onGetBattleInfoResponse(b,d,c)
end,
{brid=b,token=g.network.mToken})
end
function onGetBattleInfoResponse(a,b,c,d)
local e=a:_creatBattleInfo(b)
if(d)then
d(e)
end
end
function _creatBattleInfo(a,b)
local c={}
for d,e in pairs(b)do
local f={}
f[1]={}
for h,i in pairs(e)do
local j=UnitFactory:ins():creatUnit(i)
f[1][h]=j
end
if(tonumber(d)==tonumber(g.mainData.userdata.uid))then
c["arrTeam1"]=f
else
c["arrTeam2"]=f
end
end
return c
end end end,true)
_R("game/battle/fight/FightReportCreater",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ins",951)
function clearData(a)a.isReport=nil a.report={}end
function getReport(a)
a.report.svnVersion="202109241747"
a.report.csvSvnVersion=g.csvSvnVersion or 0
return a.report
end
function insertServerData(a,b)
if(a.isReport and not IS_SERVER)then
return
end
a.report.serverData=b
a.report.rageQueue=a.report.rageQueue or{}
end
function insertFightBaseData(a,b)
if(a.isReport and not IS_SERVER)then
return
end
a.report.fightBaseData=clone(b,true)
end
_B(_M,"deleteRageQueue",103)
function _delLastSkillIndex(a,b,c)
local d
for e=#a.report.rageQueue,c,-1 do
d=a.report.rageQueue[e]
if d.skillIndex==b then
table.remove(a.report.rageQueue,e)
end
end
end
function insertRageQueue(a,b)
if(a.isReport and not IS_SERVER)then
return
end
table.insert(a.report.rageQueue,b)
end
function insertRoundData(a,b)
a.report.roundData=a.report.roundData or{}
table.insert(a.report.roundData,b)
end
function insertFightResult(a,b,c,d,e,f)
if(a.isReport and not IS_SERVER)then
return
end
a.report.heroResoultInfo=a.report.heroResoultInfo or{}
local g={}
g.team1={}
g.team2={}
table.insert(a.report.heroResoultInfo,g)
for h,i in pairs(a.report.serverData.battleInfo.arrTeam1[d].arrHero)do
local j=b[i.hid]or c[i.hid]
if(j and not j.isMilitaryCounsellor)then
local k={}
k.hid=j.hid
k.curHp=j.health
k.costHp=-1*(j.hpChangeCount or 0)
k.curRage=j.SkillPower
k.curGildedEnergy=j.curGildedEnergy or 0
local l=f[j.hid]or{}
l.isEnemy=j.isEnemy
l.hid=j.hid
l.numOfCure=j.numOfCure
l.numOfDamage=j.numOfDamage
l.numOfBeDamage=j.numOfBeDamage
l.numOfKill=j.numOfKill
l.htid=j.htid
l.dress_id=j.heroUnit.dress_id
l.awake_rank=j.heroUnit.awake_rank
l.awake_level=j.heroUnit.awake_level
table.insert(f,l)
table.insert(g.team1,k)
end
end
for m,n in pairs(a.report.serverData.battleInfo.arrTeam2[e].arrHero)do
local o=b[n.hid]or c[n.hid]
if(o and not o.isMilitaryCounsellor)then
local p={}
p.hid=o.hid
p.curHp=o.health
p.costHp=-1*(o.hpChangeCount or 0)
p.curRage=o.SkillPower
p.curGildedEnergy=o.curGildedEnergy or 0
local q=f[o.hid]or{}
q.isEnemy=o.isEnemy
q.hid=o.hid
q.numOfCure=o.numOfCure
q.numOfDamage=o.numOfDamage
q.numOfBeDamage=o.numOfBeDamage
q.numOfKill=o.numOfKill
q.htid=o.htid
q.dress_id=o.heroUnit.dress_id
q.awake_rank=o.heroUnit.awake_rank
q.awake_level=o.heroUnit.awake_level
table.insert(f,q)
table.insert(g.team2,p)
end
end
end
function createSkillData(a,b,c,d,e,f)
b.atk=d.hid
b.skill=f.record.id
b.arrReaction=b.arrReaction or{}
local g={}
g.phaseNum=#f.record.phase_coef
g.def=e.hid
g.reType=c.isHitTheTarget and 1 or 0
g.reType=g.reType+(c.isParry and 2 or 0)
g.reType=g.reType+(c.isCrit and 4 or 0)
g.hp=-1*(c.damage or 0)+(c.cure_value or 0)
if((f.record.channel==1 and e:checkBuffStates("is_def_melee_atk"))or(f.record.channel==2 and e:checkBuffStates("is_def_magic_atk")))then
if(f.record.type==1 or f.record.type==2)then
if d:checkBuffStates("is_ignore_super")then
local h=d.is_ignore_super or 1
h=math.max(0,h)
h=math.min(h,1)
g.hp=math.modf(g.hp*(h or 1))
else
g.hp=nil
g.reType=g.reType+8
end
else
g.hp=nil
g.reType=g.reType+8
end
end
if(e:checkBuffStates("is_bless")and g.hp and g.hp<0)then
g.hp=math.modf(g.hp*(e.is_bless or 1))
end
if(e:checkBuffStates("is_curse")and g.hp and g.hp>0)then
g.hp=math.modf(g.hp*(e.is_curse or 1))
end
e.numOfLastBeHurt=math.min((g.hp and-g.hp or 0),e.health)
g.rage=(c.targetPower~=0 and c.targetPower or nil)
g.killPower=c.killPower
b.rage=b.rage or c.attackerPower
b.suckBlood=(b.suckBlood or 0)+(c.suckBlood or 0)
b.totalVampirism=(b.totalVampirism or 0)+(c.vampirismNum or 0)
table.insert(b.arrReaction,g)
end end)
_R("game/battle/fight/FightRole",function()return function(...) module(...,seeall((not IS_SERVER)and"game.sprite.RoleSprite"or"lib.Class"),_PS)
FightTeamAttrManager=require("game.battle.fight.fightManager.FightTeamAttrManager"):ins()
config=g.databaseManager.battleConfigReader:getInfoById(1)
hp_base=0
health=hp_base
moveSpeed=config.speed
attkMoveSpeed=config.attack_speed
SkillPower=0
SkillGoldPower=0
buffStates=nil
shardersStack={}
fireNumOfAngerSkill=0
fireNumOfNomalSkill=0
numOfCure=0
numOfDamage=0
numOfBeDamage=0
numOfKill=0
numOfAngerSkill=1
numOfLastBeHurt=0
numShield=0
numOfHurt=0
maxGildedEnergy=0
curGildedEnergy=0
changeGildedEnergyArr={}
curBeAttackSkill=0
hasTrigerGild=false
hasTrigergildCurSkill=false
hasTrigerGildRound=0
_priBuffState=nil
local win_w=g.config.fixSize.width
local win_h=g.config.fixSize.height
function initConfig(a)
if(IS_SERVER)then
a.removeFromParentAndCleanup=function()end
a.weakRemove=function()end
a.setPosition=function()end
a.changeRageEffectType=function()end
a.showDeclareCharacter=function()end
a.addRageEffect=function()end
a.stand=function()end
a.changeRageEffectType=function()end
a.walk=function()end
a.beAttack=function()end
a.freezeActions=function()end
a.unFreezeActions=function()end
a.showDeleteBleedAndPowerAction=function()end
a.updataProgressBar=function()end
a.setShader=function()end
a.removeEffect=function()end
a.removeTotalDemegeLabel=function()end
a.addGoldRageEffect=function()end
a.changeGoldRageEffectType=function()end
a.checkAndPlayGoldAngerEff=function()end
a.checkGoldPower=function()end
a.checkGildedEnergy=function()end
a.changeMotionArmatureSC=function()end
a.changeGoastEffectType=function()end
end
end
function ctor(a,b)
a:initConfig()
if(not IS_SERVER)then
super.ctor(a,b.record)
a:createNode()
end
a:initHero(b)
a.heroUnit=b
a.positionInGrid=fightPositionInGrid[a.position]
a.positionInGrid=fightPoint(a.positionInGrid.x,a.positionInGrid.y)
if a.teamId==g.fightConst.FTT_SELF then
a.isEnemy=false
else
a.positionInGrid.x=11-a.positionInGrid.x
a.isEnemy=true
end
a:setHealthAndSkillPower(a.health,a.SkillPower,a.SkillGoldPower,a.curGildedEnergy)
a.buffsArray={}
a.buffsTypeArray={}
a.buffBakArray={}
a.changeGildedEnergyArr={}
a:initBodyEffect()
a:initMotionEffect()
a:stand()
end
function initMotionEffect(a)
if(not IS_SERVER)then
if a.record.motion_effect and#a.record.motion_effect>0 then
a.motion_effect_list={}
for b,c in ipairs(a.record.motion_effect)do
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=c[1]
d.path="MagicEffect/"
local e=g.actionDisplayManager:getActionSprite(d)
e:setZOrder(c[2])
e:play()
e:setScale(a.roleScale)
local f=a.motionArmature:convertToWorldSpace(ccp(0,0));
f=a:convertToNodeSpace(f)
e:setPosition(f)
a:addChild(e)
table.insert(a.motion_effect_list,e)
end
end
end
end
function initBodyEffect(a)
if(not IS_SERVER)then
if(a.heroUnit.dress_id and a.heroUnit.dress_id>0)then
return
end
if a.record.spine_effect and#a.record.spine_effect>0 then
a.body_effect_list={}
for b,c in ipairs(a.record.spine_effect)do
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id=c[1]
d.path="MagicEffect/"
local e=g.actionDisplayManager:getActionSprite(d)
e:setZOrder(c[2])
e:play()
e:setScale(a.roleScale)
local f=a.motionArmature:convertToWorldSpace(ccp(0,0));
f=a:convertToNodeSpace(f)
e:setPosition(f)
a:addChild(e)
table.insert(a.body_effect_list,e)
end
end
end
end
function createNode(a)a._effect_node=CCNode:create()a:addChild(a._effect_node)end
function addRageEffect(a)
local b=g.databaseManager.effectReader
a.readyAddEffect={}
for c,d in pairs(config.ready_add_effect)do
local e=b:getRowById(d)
local f=a:addEffect(e,nil,true,true)
table.insert(a.readyAddEffect,f)
f:setCallBack(function()f:setVisible(false)end)
f:setVisible(false)
f:setTag(9999)
end
for h,i in pairs(config.ready_last_effect)do
local j=b:getRowById(i)
local k=a:addEffect(j,nil,true,true)
table.insert(a.readyAddEffect,k)
k:setVisible(false)
k:setTag(9999)
end
a.isAddRageEffect=true
end
function changeRageEffectType(a,b)
if(a.record.is_not_show_wait_effect)then
return
end
if(not a.isAddRageEffect)then
a:addRageEffect()
end
for c,d in pairs(a.readyAddEffect)do
if(tolua.isnull(d))then
return
end
d:setVisible(b)
if(b)then
AudioEngine.playEffectByID(1000010)
end
d:play()
end
end
function addGoldRageEffect(a,b)
if not b then
b=3
end
if b==1 or b==3 then
local c=g.databaseManager.effectReader
a.readyAddGoldEffect1={}
for d,e in pairs(config.color_power_effect1)do
local f=c:getRowById(e)
local h=a:addEffect(f,nil,true,true)
table.insert(a.readyAddGoldEffect1,h)
h:setVisible(false)
h:setTag(9999)
end
a.isAddRageEffect1=true
end
if b==2 or b==3 then
local i=g.databaseManager.effectReader
a.readyAddGoldEffect2={}
for j,k in pairs(config.color_power_effect2)do
local l=i:getRowById(k)
local m=a:addEffect(l,nil,true,true)
table.insert(a.readyAddGoldEffect2,m)
m:setVisible(false)
m:setTag(9999)
end
a.isAddRageEffect2=true
end
end
function changeGoldRageEffectType(a,b,c)
if(a.record.is_not_show_wait_effect)then
return
end
if(not a["isAddRageEffect"..c])then
a:addGoldRageEffect(c)
end
for d,e in pairs(a["readyAddGoldEffect"..c])do
if(tolua.isnull(e))then
return
end
e:setVisible(b)
if(b)then
AudioEngine.playEffectByID(1000010)
end
e:play()
end
end
function addGoastEffect(a)
local b=g.databaseManager.effectReader
a._goastEffect={}
for c,d in pairs(config.hunshi_summon_effect)do
local e=b:getRowById(d)
local f=a:addEffect(e,nil,true,true)
table.insert(a._goastEffect,f)
f:setCallBack(function()
f:setVisible(false)
end)
f:setVisible(false)
f:setTag(9998)
end
a.isAddHunShiEffect=true
end
function changeGoastEffectType(a,b,c)
if(a.record.is_not_show_wait_effect)then
return
end
if(not a.isAddHunShiEffect)then
a:addGoastEffect()
end
for d,e in pairs(a._goastEffect)do
if(tolua.isnull(e))then
return
end
e:setVisible(b)
e:play()
end
end
function initHero(a,b)
FightUtils:fightLog(b.hid,"maxRage",b.maxRage,"curRage",b.curRage,"hero_name",b.record.name,b.position)
FightUtils:fightTagLog("L32",b.hid,b.maxRage,b.curRage)
a.hp_base=b.maxHp
a.rage_base=b.maxRage or 1
a.health=b.curHp or b.maxHp
a.SkillPower=b.curRage or 0
a.SkillPower=a.SkillPower>a.rage_base and a.rage_base or a.SkillPower
a.rage_gold_base=b.maxGoldRage or 0
a.SkillGoldPower=b.curGoldRage or 0
a.SkillGoldPower=a.SkillGoldPower>a.rage_gold_base and a.rage_gold_base or a.SkillGoldPower
a.maxGildedEnergy=tonumber(b.maxGildedEnergy)or 0
a.curGildedEnergy=tonumber(b.curGildedEnergy)or 0
for c,d in pairs(b)do
a[c]=d
end
a.shardersStack={}
a.shardersStack[#a.shardersStack+1]={id=-1,shader="DZJ_ShaderNormal_frag"}
a:initBuffStates()
a:initStateLimit()
a:checkGoldPower()
a:checkGildedEnergy()
end
function setHealthAndSkillPower(a,b,c,d,e)
a.health=(b or a.health)
a.SkillPower=(c or a.SkillPower)
a.SkillGoldPower=(d or a.SkillGoldPower)
a.curGildedEnergy=(e or a.curGildedEnergy)
local f=(a.hp_base and a.hp_base>0)and(a.health/a.hp_base*100)or 0
local g=(a.rage_gold_base and a.rage_gold_base>0)and(a.SkillGoldPower/a.rage_gold_base*100)or 0
local h=(a.maxGildedEnergy and a.maxGildedEnergy>0)and(a.curGildedEnergy/a.maxGildedEnergy*100)or 0
a:updataProgressBar("lifeProgressBar",f,true)
a:updataProgressBar("skillProgressBar",a.SkillPower/100*100,true)
a:updataProgressBar("skillGoldProgressBar",g,true)
a:updataProgressBar("skillGildedEnergyBar",h,true)
end
function resetTags(a)a.isChiefTarget=false end
function updataNumOfCure(a,b)a.numOfCure=a.numOfCure+b end
function updataNumOfDamage(a,b)a.numOfDamage=a.numOfDamage-b end
function updataNumOfBeDamage(a,b)a.numOfBeDamage=a.numOfBeDamage-b end
function updataNumOfKill(a,b)a.numOfKill=a.numOfKill+b a.heroUnit["numOfKill"]=a.numOfKill end
function initBuffStates(a)
a.buffIDsArray={}
a.buffsArray={}
a.buffConditions={}
a.numshields={}
a.immuneBuffIds={}
a.immuneBuffRealIds={}
a.damageLimit={}
a.cureLimit={}
a.immuneBuffTb={}
a.buffBakArray={}
a.is_gilded_limit_arr={}
a._priBuffState={}
setmetatable(a._priBuffState,{__index=function()return 0 end})
a.buffStates={
is_ban_com_atk=0,
is_ban_rage_atk=0,
is_ban_trig_atk=0,
is_ban_damage=0,
is_def_melee_atk=0,
is_def_magic_atk=0,
is_ban_add_rage=0,
is_ban_heal=0,
is_bless=0,
is_curse=0,
is_undead=0,
is_freezing=0,
is_super=0,
is_ImmuneBuff=0,
is_ImmuneDebuff=0,
is_aim_add_rage=0,
is_ignore_shield=0,
is_ban_shield=0,
is_ignore_super=0,
is_gilded_limit=0,
is_gilded_super=0,
is_gilded_super_ignore=0,
is_nuqi_refu_per=0,
}
end
function initStateLimit(a)
a.stateLimit={
is_hasTrigerGildRound=100,
}
end
function undataNumshield(a,b,c)
if(c)then
for d=#a.numshields,1,-1 do
if(a.numshields[d]==b)then
table.remove(a.numshields,d)
end
end
return
end
table.insert(a.numshields,b)
end
function checkBuffStates(a,b)
if((a.buffStates[b]or 0)>0)then
return a.buffStates[b]
end
return false
end
function changeStateLimit(a,b,c)
a.stateLimit[b]=(a.stateLimit[b]or 0)+c
if a.stateLimit[b]<0 then
a.stateLimit[b]=0
end
end
function checkStateLimit(a,b)return(a.stateLimit[b]or 0)>0 end
function Admission(a,b)
local c=1
local d=g.databaseManager.effectReader
local e=function()
c=c-1
if(c~=0 or a:isDeath())then
return
end
a:stand()
a:updataZOrder()
for e=1,#a.record.Initial_effects do
local f=d:getRowById(a.record.Initial_effects[e])
a:addEffect(f,false,true)
end
if(b)then
b()
end
end
a.record.appearance=a.record.appearance or 1
local f=function()
a:setVisible(true)
if(a.record.appearance==1)then
if(a.record.appearance_speed)then
local b=g.fightConst.armatureAction[a.record.appearance_motion_id]or g.fightConst.MOVE_
a:playArmature(b)
a:moveToPostion(a.standPosition,a.record.appearance_speed,e)
else
a:setPosition(a.standPosition.x,a.standPosition.y)
if(a.record.appearance_motion_id)then
a:setMovementEventCallFunc(e,1 ..g.fightConst.armatureAction[a.record.appearance_motion_id])
a:playArmature(g.fightConst.armatureAction[a.record.appearance_motion_id])
a:playArmature(g.fightConst.armatureAction[a.record.appearance_motion_id])
else
e()
end
end
elseif(a.record.appearance==0)then
a:setPosition(a.standPosition.x,a.standPosition.y)
if(a.record.appearance_motion_id)then
a:stop()
a:setMovementEventCallFunc(e,1 ..g.fightConst.armatureAction[a.record.appearance_motion_id])
a:playArmature(g.fightConst.armatureAction[a.record.appearance_motion_id])
a:playArmature(g.fightConst.armatureAction[a.record.appearance_motion_id])
else
e()
end
end
a:updataZOrder()
end
if(#a.record.appear_effect>0)then
a:setVisible(false)
a:updataZOrder()
a:setPosition(a.standPosition.x,a.standPosition.y)
for h=1,#a.record.appear_effect do
local i=d:getRowById(a.record.appear_effect[h])
c=c+1
local j=a:addEffect(i,true)
j:setCallBack(e)
end
if((a.record.appear_time or 0)>0)then
fightPerformWithDelay(f,a.record.appear_time/60)
else
f()
end
else
f()
end
end
function Admission2(a,b,c)
local d=function()
if(not a.isEnemy)then
a:stand()
end
a:updataZOrder()
if(b)then
b()
end
end
local e=math.abs((a.standPosition.x-a.startPosition.x)/a.moveSpeed)
if(a.isEnemy)then
if(c==3)then
a:moveToPostion(a.standPosition,a.moveSpeed,d)
else
a:DelayTime(function()
a:moveToPostion(a.standPosition,a.moveSpeed,d)
end,e)
end
else
if(c==3)then
a:DelayTime(function()
a:playArmature(g.fightConst.MOVE_)
a:moveToPostion(a.standPosition,a.moveSpeed,d)
end,e)
else
a:playArmature(g.fightConst.MOVE_)
a:DelayTime(d,e*2)
end
end
end
_B(_M,"playArmature",7617)
function stand(a)
if(a:checkBuffStates("is_freezing")and a.fightState==g.fightConst.FST_DEATH)then
return
end
a:playArmature(g.fightConst.STAND_)
a:stopAllActions()
if(a.teamId==g.fightConst.FTT_SELF)then
a:setScaleX(a:getScaleY())
else
a:setScaleX(-1*a:getScaleY())
end
end
function walk(a,b,c,d,e,f,h)
local i=ccp(a:getPosition())
if(math.abs(c.x-i.x)+math.abs(c.y-i.y)>3)then
a:playArmature(g.fightConst.MOVE_)
end
a:moveToPostion(c,b,d,e,f,h)
end
function walkAndPlayGoast(a,b,c,d,e,f,h,i)
local j=a:convertToNodeSpace(ccp(c.x,c.y))
if a.hunshiRole then
a.hunshiRole:dispose()
a.hunshiRole:removeFromParentAndCleanup(true)
a.hunshiRole=nil
end
a.hunshiRole=g.spineSpriteManager:getHeroLihuiSprite(a.record.hunshi_lihui)
a.hunshiRole:setPosition(ccp(568,320))
a.hunshiRole:getAnimationName():setVisible(false)
a.hunshiRole:setZOrder(100)
a.hunshiRole:_setSpineOrder()
a:addChild(a.hunshiRole)
a.hunshiRole:_addEffectByTb(config.hunshi_summon_effect_right,d,i)
a.hunshiRole:setPosition(ccp(j.x,j.y))
a.hunshiRole:setVisible(true)
a.hunshiRole:_setSpineOrder()
a.hunshiRole:_setEffectOrder(2,99)
a.hunshiRole:_setEffectOrder(3,101)
a.hunshiRole:_setEffectOrder(4,98)
a:changeGoastEffectType(true)
AudioEngine.playEffectByID(150001)
a.hunshiRole:_playEffect(1,11/60)
a.hunshiRole:_playEffect(2,11/60)
a.hunshiRole:_playEffect(3,45/60,"LIHUI",false)
a.hunshiRole:_playEffect(4,45/60)
end
function victory(a)
g.buffManager.removeAllBuffs(a)
if(not a.isEnemy and(not IS_SERVER))then
a:playArmature(g.fightConst.VICTORY_)
end
end
function beAttack(a,b)
a:setShader("DZJ_ChangeColorShader_frag")
a:setColor(ccc3(200,0,0))
g.util:performWithDelay(a._effect_node,function()
local b=a.shardersStack[#a.shardersStack].color
if(b and#b>1)then
a:setColor(ccc3(b[1],b[2],b[3]))
else
a:setColor(ccc3(255,255,255))
end
a:setShader(a.shardersStack[#a.shardersStack].shader)
end,12/60)
if(not b or a:checkBuffStates("is_freezing"))then
return
end
local c=a.record[b.."_sound"]
local d=#c
if(d>0)then
local e=c[getDZJRandom(1,d)]
AudioEngine.playEffectByID(e)
end
a:playArmature(b)
a:setMovementEventCallFunc(function()
if(not _FIGHTLOGIC.roleActionArray[a.hid])then
a:playArmature(g.fightConst.STAND_)
end
if(a.playActionOverFunc)then
a.playActionOverFunc()
end
end,1 ..b)
end
function freezeSelf(a)
a.buffStates["is_freezing"]=a.buffStates["is_freezing"]+1
a:freezeActions()
end
function unFreezeSelf(a)
a.buffStates["is_freezing"]=a.buffStates["is_freezing"]-1
if(not a:checkBuffStates("is_freezing"))then
a:unFreezeActions()
end
end
function changeHealth(a,b,c,d,e,f,h,i,j)
local k=false
if j then
if a.curBeAttackSkill~=j.record.id then
if a.hasTrigerGildRound~=_FIGHTLOGIC.round then
a.hasTrigerGild=false
end
else
k=true
end
a.curBeAttackSkill=j.record.id
end
if(b<0 and#a.damageLimit>0)then
if(math.abs(b)>a.damageLimit[1].numLimit)then
b=-1*a.damageLimit[1].numLimit
end
end
if(b>0 and#a.cureLimit>0)then
if(b>a.cureLimit[1].numLimit)then
b=a.cureLimit[1].numLimit
end
end
if(b<0 and a:checkBuffStates("is_super"))then
if i then
return 0
end
if(not e or(e and not e:checkBuffStates("is_ignore_super")))then
return 0
end
end
if(b<0 and a:checkBuffStates("is_bless"))then
b=b*-1
end
if(b>0 and a:checkBuffStates("is_curse"))then
b=b*-1
end
if(b<0 and a:checkBuffStates("is_ban_damage"))then
if i then
return 0
end
if(not e or(e and not e:checkBuffStates("is_ignore_super")))then
return 0
end
end
if(b>0 and a:checkBuffStates("is_ban_heal"))then
return 0
end
local l=b
if(b<0)then
a:updataNumOfBeDamage(b)
local m=e and e:updataNumOfDamage(b)
elseif(e)then
e:updataNumOfCure(b)
end
if b<0 then
local n=FightTeamAttrManager:getOwnTeamAllAttrByHero("all_shield",a)or 0
if n>0 then
b=FightTeamAttrManager:changeOwnTeamAttr("all_shield",b,a,e)
end
end
if(b<0 and a.numshields[1]and not a:checkBuffStates("is_ignore_shield"))then
if(not a.isPetDefend)then
a:showDeclareCharacter("absorb")
end
if(not IS_SERVER)then
AudioEngine.playEffectByID(1100016)
end
while(a.numshields[1]and b<0)do
b=a.numshields[1]:updataShieldNum(b)
end
end
b=a:changeGildedEnergyPower(b,e,true,false,k)
if(b<0 and a.health+b<=0)then
_FIGHTLOGIC.fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_BEFORE_DEAD,a,e,a)
end
if(b<0 and a:checkBuffStates("is_undead")and a.health+b<=0)then
b=1-a.health
end
if(f~=nil and not a.isPlayAction)then
if(b<0)then
a:beAttack(g.fightConst.armatureAction[5])
end
end
if not h then
a:showDeleteBleedAndPowerAction(b,c,d,false,false,f==nil)
end
a.health=a.health+b
local o=b
if(a.health<0)then
b=b-a.health
a.health=0
elseif(a.health>a.hp_base)then
b=b-a.health+a.hp_base
a.health=a.hp_base
end
a:updataProgressBar("lifeProgressBar",a.health/a.hp_base*100)
a.hpChangeCount=(a.hpChangeCount or 0)+b
FightUtils:fightLog(a.hid,"hp_base:",a.hp_base,"health:",a.health,"cont:",b,tostring(a.isEnemy))
FightUtils:fightTagLog("L33",a.hid,a.hp_base,a.health,b,tostring(a.isEnemy))
local p=_FIGHTLOGIC:updataHealthPercent(a.isEnemy,b)
sendNotification(g.fightNote.FN_HEALTHCHANGE,{isEnemy=a.isEnemy,percent=p})
return l
end
function changeSavePower(a,b,c)
if(b>0 and a:checkBuffStates("is_ban_add_rage"))then
return 0
end
if(c and b~=0)then
local d=b>0 and"nuqitisheng"or"nuqijiangdi"
a:showDeclareCharacter(d,b)
if(b<0)then
a:beAttack(g.fightConst.armatureAction[5])
end
end
if a.SkillPower+b<a.rage_base then
a.SkillPower=a.SkillPower+b
else
b=a.rage_base-a.SkillPower
a.SkillPower=a.rage_base
end
if(a.SkillPower<0)then
b=b-a.SkillPower
a.SkillPower=0
end
FightUtils:fightLog(a.hid,"rage_base:",a.rage_base,"SkillPower:",a.SkillPower,"cont:",b,tostring(a.isEnemy))
FightUtils:fightTagLog("L34",a.hid,a.rage_base,a.SkillPower,b,tostring(a.isEnemy))
a:updataProgressBar("skillProgressBar",a.SkillPower/100*100)
return b
end
function changeSaveGoldPower(a,b,c)
if(c and b~=0)then
local d=b>0 and"caijinnengliang"or"caijinnengliang"
a:showDeclareCharacter(d,b)
if(b<0)then
a:beAttack(g.fightConst.armatureAction[5])
end
end
if a.SkillGoldPower+b<a.rage_gold_base then
a.SkillGoldPower=a.SkillGoldPower+b
else
b=a.rage_gold_base-a.SkillGoldPower
a.SkillGoldPower=a.rage_gold_base
end
if(a.SkillGoldPower<0)then
b=b-a.SkillGoldPower
a.SkillGoldPower=0
end
FightUtils:fightLog(a.hid,"rage_gold_base:",a.rage_gold_base,"SkillGoldPower:",a.SkillGoldPower,"cont:",b,tostring(a.isEnemy))
FightUtils:fightTagLog("L87",a.hid,a.rage_gold_base,a.SkillGoldPower,b,tostring(a.isEnemy))
a:updataProgressBar("skillGoldProgressBar",a.SkillGoldPower/a.rage_gold_base*100)
a:checkAndPlayGoldAngerEff()
return b
end
function changeGildedEnergyPower(a,b,c,d,e,f)
if a.maxGildedEnergy<=0 then
return b
end
if b<0 then
if a.curGildedEnergy>0 then
local h=0
if a:checkBuffStates("is_gilded_limit")then
if a.hasTrigerGild then
local i=0
b,i=a:getHasGildedIgnore(b,h)
h=h+i
else
local j=0
b,j=a:getLeftGildEnergy(b,h,c)
h=h+j
end
else
if-b>a.curGildedEnergy then
a.changeGildedEnergyArr[_FIGHTLOGIC.round or 1]=(a.changeGildedEnergyArr[_FIGHTLOGIC.round or 1]or 0)+a.curGildedEnergy
h=h-a.curGildedEnergy
a.hasTrigergildCurSkill=true
else
a.changeGildedEnergyArr[_FIGHTLOGIC.round or 1]=(a.changeGildedEnergyArr[_FIGHTLOGIC.round or 1]or 0)-b
h=h+b
end
b=0
end
if(d and h~=0)then
local k=h>0 and"liujinnengliang"or"liujinnengliang"
a:showDeclareCharacter(k,h)
if(h<0)then
a:beAttack(g.fightConst.armatureAction[5])
end
if a.curGildedEnergy+h==0 then
a:showDeclareCharacter({str="liujinnengliangposui"})
end
end
a.curGildedEnergy=a.curGildedEnergy+h
FightUtils:fightLog(a.hid,"maxGildedEnergy:",a.maxGildedEnergy,"curGildedEnergy:",a.curGildedEnergy,"costTotal:",h,tostring(a.isEnemy))
FightUtils:fightTagLog("L87",a.hid,a.maxGildedEnergy,a.curGildedEnergy,b,tostring(a.isEnemy))
a:updataProgressBar("skillGildedEnergyBar",a.curGildedEnergy/a.maxGildedEnergy*100)
else
if a.hasTrigerGild then
b=0
end
if a.hasTrigergildCurSkill then
b=0
end
end
end
if e and b>0 then
local l=0
if a.curGildedEnergy+b>a.maxGildedEnergy then
l=a.maxGildedEnergy-a.curGildedEnergy
a.curGildedEnergy=a.maxGildedEnergy
else
l=b
a.curGildedEnergy=a.curGildedEnergy+b
end
if(d and l~=0)then
local m=l>0 and"liujinnengliang"or"liujinnengliang"
a:showDeclareCharacter(m,l)
if(l<0)then
a:beAttack(g.fightConst.armatureAction[5])
end
end
a:updataProgressBar("skillGildedEnergyBar",a.curGildedEnergy/a.maxGildedEnergy*100)
end
return math.modf(b)
end
function getLeftGildEnergy(a,b,c,d)
if a.curGildedEnergy<=0 then
return b,c
end
if a:checkBuffStates("is_gilded_limit")then
local e=a.changeGildedEnergyArr[_FIGHTLOGIC.round or 1]or 0
local f=a.maxGildedEnergy*a["is_gilded_limit"]
local g=math.abs(f-e)
if-b>=g and a.curGildedEnergy>=g and a:checkStateLimit("is_hasTrigerGildRound")then
a.changeGildedEnergyArr[_FIGHTLOGIC.round or 1]=(a.changeGildedEnergyArr[_FIGHTLOGIC.round or 1]or 0)+a.curGildedEnergy
b=b+g
c=c-g
a.hasTrigerGild=true
a.hasTrigerGildRound=_FIGHTLOGIC.round
a:changeStateLimit("is_hasTrigerGildRound",-1)
local h=0
b,h=a:getHasGildedIgnore(b,c,d)
c=c+h
else
if-b>a.curGildedEnergy then
a.changeGildedEnergyArr[_FIGHTLOGIC.round or 1]=(a.changeGildedEnergyArr[_FIGHTLOGIC.round or 1]or 0)+a.curGildedEnergy
b=0
c=c-a.curGildedEnergy
a.hasTrigergildCurSkill=true
else
a.changeGildedEnergyArr[_FIGHTLOGIC.round or 1]=(a.changeGildedEnergyArr[_FIGHTLOGIC.round or 1]or 0)-b
c=c+b
b=0
end
end
end
return math.modf(b),math.modf(c)
end
function getHasGildedIgnore(a,b,c,d)
if a.curGildedEnergy<=0 then
return b,c
end
if not d then
return 0,0
end
if d:checkBuffStates("is_gilded_super_ignore")then
local e=0
local f=math.min((d["is_gilded_super_ignore"]),1)
local g=math.modf(b*f)
if g+a.curGildedEnergy>0 then
e=-g
c=c+g
b=0
else
e=a.curGildedEnergy
b=g+a.curGildedEnergy
c=c-a.curGildedEnergy
a.hasTrigergildCurSkill=true
end
a.changeGildedEnergyArr[_FIGHTLOGIC.round or 1]=(a.changeGildedEnergyArr[_FIGHTLOGIC.round or 1]or 0)+e
return math.modf(b),c
else
return 0,0
end
end
function changeGildedEnergyAdd(a,b)
local c=b
a.maxGildedEnergy=a.maxGildedEnergy+b
if a.maxGildedEnergy<0 then
a.maxGildedEnergy=0
end
if a.curGildedEnergy>a.maxGildedEnergy then
c=a.maxGildedEnergy-a.curGildedEnergy
end
a:changeGildedEnergyPower(c,nil,true,c>=0)
_FIGHTLOGIC.isReamDirty=true
end
function changeGildedEnergyIgnoreLimit(a,b)
local c=b
a.maxGildedEnergy=a.maxGildedEnergy+b
if a.maxGildedEnergy<0 then
a.maxGildedEnergy=0
end
if a.curGildedEnergy>a.maxGildedEnergy then
a.curGildedEnergy=a.maxGildedEnergy
end
_FIGHTLOGIC.isReamDirty=true
end
function changeCurGildedEnergy(a,b)
a.curGildedEnergy=a.curGildedEnergy+b
if a.curGildedEnergy<0 then
a.curGildedEnergy=0
end
if a.curGildedEnergy>a.maxGildedEnergy then
a.curGildedEnergy=a.maxGildedEnergy
end
a:updataProgressBar("skillGildedEnergyBar",a.curGildedEnergy/a.maxGildedEnergy*100)
end
function checkAndPlayGoldAngerEff(a)
a:changeGoldRageEffectType(false,1)
a:changeGoldRageEffectType(false,2)
if a.SkillGoldPower<=0 then
return
end
if a.SkillGoldPower>a.rage_gold_base/2 and a.SkillGoldPower<a.rage_gold_base then
a:changeGoldRageEffectType(true,1)
elseif a.SkillGoldPower==a.rage_gold_base then
a:changeGoldRageEffectType(true,2)
end
end
function deathAction(a)
local function b()
if(not IS_SERVER)then
if(a.record.DEATH_sound)then
AudioEngine.playEffectByID(a.record.DEATH_sound)
end
a:stopAllActions()
a:updataZOrder()
a:changeRageEffectType(false)
a:resumeSchedulerAndAction()
if(not is_not_play_death)then
a:playArmature(g.fightConst.DEATH_)
end
if(_FIGHTLOGIC.roleActionArray[a.hid])then
_FIGHTLOGIC.roleActionArray[a.hid]=nil
FightUtils:checkIsSkillNeedCompleteHurt(_FIGHTLOGIC)
end
if(a.playActionOverFunc)then
a.playActionOverFunc()
end
end
end
FightUtils:fightLog(a.hid,"hero dead",a.hp_base,a.health,a.hpChangeCount)
FightUtils:fightTagLog("L35",a.hid,a.hp_base,a.health,a.hpChangeCount)
_FIGHTLOGIC.corpseArray[a.hid]=a
_FIGHTLOGIC.roleArray[a.hid]=nil
_FIGHTLOGIC.isReamDirty=true
a:checkHasDeathBuff()
g.buffManager.removeAllBuffs(a,true)
if(a.SkillPower>0)then
a:changeSavePower(-a.SkillPower)
end
if(a.SkillGoldPower>0)then
a:changeSaveGoldPower(-a.SkillGoldPower)
end
if(a.curGildedEnergy>0)then
a:changeGildedEnergyPower(-a.curGildedEnergy)
end
if(a.health>0)then
a:changeHealth(-a.health,false,false,nil,false)
end
a.fightState=g.fightConst.FST_DEATH
if(not a.isEnemy)then
sendNotification(g.fightNote.FN_HERODEATH,{hid=a.hid})
end
if((not IS_SERVER)and a:getActionByTag(11))then
a:moveWithGravity(fightPoint(0,0),{minX=80,maxX=win_w-80,minY=a.standPosition.y},b)
else
b()
end
end
function revive(a,b)
if(not IS_SERVER)then
super.revive(a)
a:setPosition(a.standPosition.x,a.standPosition.y)
a:updataZOrder()
a:stand()
end
a.fightState=nil
_FIGHTLOGIC.corpseArray[a.hid]=nil
_FIGHTLOGIC.roleArray[a.hid]=a
_FIGHTLOGIC.isReamDirty=true
a:initBuffStates()
if(not a.isEnemy)then
sendNotification(g.fightNote.FN_HEROREVIVE,{hid=a.hid})
end
a.health=1
if b then
a.health=b
end
end
function isDeath(a)
if(a.fightState~=g.fightConst.FST_DEATH and a.health<=0)then
a.fightState=g.fightConst.FST_DEATH
a:deathAction()
return true
end
if(a.fightState==g.fightConst.FST_DEATH)then
return true
end
return false
end
function checkIsDeath(a)
if(a.fightState~=g.fightConst.FST_DEATH and a.health<=0)then
return true
end
if(a.fightState==g.fightConst.FST_DEATH)then
return true
end
return false
end
function getAttrs(a)
_FIGHTLOGIC:undataTeamHeroAndEnemy()
local b=a.heroUnit:getAttrs()
b.curHp=a.health
b.orgHp=a.heroUnit.curHp
b.maxHp=a.heroUnit.maxHp
b.morale=a.heroUnit.morale
b.curMaxHp=a.hp_base
b.maxRage=a.rage_base
b.curRage=a.SkillPower
b.maxGoldRage=a.rage_gold_base
b.curGoldRage=a.SkillGoldPower
b.maxGildedEnergy=a.maxGildedEnergy
b.curGildedEnergy=a.curGildedEnergy
b.buffStates=a:getbuffStatesByProtoType()
b.isChiefTarget=a.isChiefTarget
b.angrySkillLevel=a.realAngry_atk and a.realAngry_atk.level
b.heroProtoType=a.record.prototype
b.ownerDemage=a.currentSkillDemage or 0
b.numShield=a:getAllShieldNum()
a.heroNum=a.isEnemy and _FIGHTLOGIC.enemyNum or _FIGHTLOGIC.heroNum
a.enemyNum=a.isEnemy and _FIGHTLOGIC.heroNum or _FIGHTLOGIC.enemyNum
b.heroNum=a.heroNum
b.enemyNum=a.enemyNum
a.maxHeroNum=a.isEnemy and _FIGHTLOGIC.maxEnemyNum or _FIGHTLOGIC.maxHeroNum
a.maxEnemyNum=a.isEnemy and _FIGHTLOGIC.maxHeroNum or _FIGHTLOGIC.maxEnemyNum
b.maxHeroNum=a.maxHeroNum
b.maxEnemyNum=a.maxEnemyNum
b.numOfLastBeHurt=math.abs(a.numOfLastBeHurt)or 0
b.numOfHurt=a.numOfHurt
b=a:addTeamAttr(b)
return b
end
function getbuffStatesByProtoType(a)return a._priBuffState end
function getAllShieldNum(a)
local b=0
if a.numshields and#a.numshields>0 then
for c,d in pairs(a.numshields)do
b=b+d.shieldNum
end
end
return b
end
function getHPPercentage(a)return a.health/a.hp_base*100 end
function getSkillPower(a)return a.SkillPower end
function getSkillGoldPower(a)return a.SkillGoldPower end
function getGildedEnergy(a)return a.curGildedEnergy end
function getChangeGildedEnergy(a)
if a.maxGildedEnergy>0 then
if not a._preGilded then
a._preGilded=a.maxGildedEnergy
end
local b=a._preGilded-a.curGildedEnergy
a._preGilded=a.curGildedEnergy
return b
end
return 0
end
function getHP(a)return a.health end
function getGeneralAtkBase(a)
return a.heroUnit:getAttr(9)*(1+a.heroUnit:getAttr(19)/10000)+a.heroUnit:getAttr(109)
end
function getMeleeDefBase(a)
return a.heroUnit:getAttr(114)+a.heroUnit:getAttr(115)+a.heroUnit:getAttr(4)*(1+a.heroUnit:getAttr(14)/10000)+a.heroUnit:getAttr(5)*(1+a.heroUnit:getAttr(15)/10000)
end
function getIgnoreDeduction(a)return a.heroUnit:getAttr(183)end
function getImmunedBuffIdById(a,b)
local c=nil
if a.immuneBuffTb then
if a.immuneBuffTb[b.special_immune_buff_id]and#a.immuneBuffTb[b.special_immune_buff_id]>0 then
for d,e in ipairs(a.immuneBuffTb[b.special_immune_buff_id])do
c=g.buffManager.getBuffByID(a,e)
break
end
end
if c==nil then
if a.immuneBuffTb[b.effect_state]and#a.immuneBuffTb[b.effect_state]>0 then
for f,h in ipairs(a.immuneBuffTb[b.effect_state])do
c=g.buffManager.getBuffByID(a,h)
break
end
end
end
end
return c
end
function resetImmuneBuffTbByBuffId(a,b)
if a.immuneBuffTb and g.util:getTblLen(a.immuneBuffTb)then
for c,d in pairs(a.immuneBuffTb)do
for e,f in pairs(d)do
if f==b then
if a.immuneBuffTb[c][e]then
a.immuneBuffTb[c][e]=nil
end
end
end
end
end
end
function setShader(a,b,c)
if(b~="DZJ_ShaderNormal_frag"and c~=nil)then
a.shardersStack[#a.shardersStack+1]={id=c,shader=b,color=c.buffData.shader_color}
if(#c.buffData.shader_color>0)then
local d=c.buffData.shader_color
a:setColor(ccc3(d[1],d[2],d[3]))
end
end
super.setShader(a,DZJShader.DZJ_Shader_vert,DZJShader[b])
end
function dispose(a)
if(not IS_SERVER)then
if a.body_effect_list and#a.body_effect_list>0 then
for b,c in ipairs(a.body_effect_list)do
c:removeFromParentAndCleanup(true)
end
a.body_effect_list={}
end
if a.motion_effect_list and#a.motion_effect_list>0 then
for d,e in ipairs(a.motion_effect_list)do
e:removeFromParentAndCleanup(true)
end
a.motion_effect_list={}
end
end
super.dispose(a)
end
function checkHasDeathBuff(a)
local b=false
for c,d in pairs(a.buffsArray)do
if d.buffData.effect_trigger==g.buffConst.BUFFFIRE_DEATH_BEFORE then
b=true
break
end
end
a.buffBakArray={}
if b then
a.buffBakArray["buffsTypeArray"]=clone(a.buffsTypeArray,true)
a.buffBakArray["buffConditions"]=clone(a.buffConditions,true)
end
return b
end
function resetBuffState(a)
if not g.util:tableIsNil(a.buffBakArray["buffsArray"])then
a.buffsTypeArray=clone(a.buffBakArray["buffsTypeArray"],true)
a.buffConditions=clone(a.buffBakArray["buffConditions"],true)
a.buffBakArray["buffConditions"]=nil
a.buffBakArray["buffsTypeArray"]=nil
a.buffBakArray={}
end
end
function changeHpMaxValue(a,b)
if a.health>b then
a.health=b
end
a.heroUnit.maxHp=b
a.hp_base=b
end
function changeMotionArmatureSC(a)
a.motionArmature:setScale(a.roleScale or(a.scale and a.scale or 640/720))
end
function changeBuffStateByProto(a,b,c,d)
if(a._priBuffState[b])then
a._priBuffState[b]=a._priBuffState[b]+c
else
a._priBuffState[b]=0+c
end
if a._priBuffState[b]<0 then
a._priBuffState[b]=0
end
if a._priBuffState[b]<=0 then
a._priBuffState[b]=nil
end
end
function addTeamAttr(a,b)
local c=FightTeamAttrManager:getOwnAllTeamAttrByHero(a)
for d,e in pairs(c)do
b[d]=(b[d]or 0)+e
end
return b
end end end,true)
_R("game/battle/fight/FightScene",function(...) module(...,_SU"BaseScene",_PS)
FightScene_fixer=require("fixer.FightScene_fixer")
FightConfig=require("game.battle.fight.FightConfig")
FightBg=require("game.battle.fight.components.FightBg")
FightMenu=require("game.battle.fight.components.FightMenu")
fightOperateLogic=require("game.battle.fight.FightOperateLogic")
BarrageProxy=_RM("barrage.BarrageProxy"):ins()
FightProxy=require("game.battle.fight.FightProxy"):ins()
FightTeamAttrManager=require("game.battle.fight.fightManager.FightTeamAttrManager"):ins()
config=g.databaseManager.battleConfigReader:getInfoById(1)
_fightScene=nil
function ctor(a)
FightScene_fixer:addFun_addBackKeyClickNote(a)
FightScene_fixer:addFun_removeBackKeyClickNote(a)
FightScene_fixer:add_keyBackHandler_fun(a)
FightScene_fixer:addFun_onBacktoGame(a)
_fightScene=a
a.fightlogic=fightOperateLogic:new()
_G._FIGHTLOGIC=a.fightlogic
a.fightlogic.fightScene=a
if(not IS_SERVER)then
a:removeAllNotification()
a:registerScriptHandler(function(b)
if b=="cleanup"then
a:clearFightSceneData()
end
end)
CCTextureCache:sharedTextureCache():removeUnusedTextures()
g.spineSpriteManager:clearSpineCache()
a:loadSpriteFrames()
a:loadCommonArmature(config.ready_add_effect)
a:loadCommonArmature(config.ready_last_effect)
a:loadCommonArmature(config.disappear_effect)
a:loadCommonArmature(config.color_power_effect1)
a:loadCommonArmature(config.color_power_effect2)
a:loadCommonArmature(config.hunshi_summon_effect)
a:loadCommonArmature({1000,324,325,333,334,346,359})
a:loadAllTeamEffect()
a:initLayer()
a:initBg()
g.loadingManager:hideSwitchLoading()
a:addLogicNotification()
a:showRedHeroEffect(false)
a.isShowBarrage=FightProxy._fightBaseData.isShowBarrage
if(a.isShowBarrage)then
BarrageProxy:enterRoom(1,function()end)
end
end
a.fightlogic:start()
end
_B(_M,"restart",2)
function loadSpriteFrames(a)
local function b(a)
local b=table.concat({"gameImage/fightImage/",a})
if(CCTextureCache:sharedTextureCache():textureForKey(table.concat({b,".pvr.ccz"})))then
return
end
CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(table.concat({b,".plist"}))
end
b("fightChar")
b("careerInfoIcon")
b("fightDefPic")
end
function loadCommonArmature(a,b)
local c=g.databaseManager.effectReader
for d,e in pairs(b)do
local f=c:getRowById(e)
g.assetManager:loadRes("MagicEffect/"..f.effect)
end
end
function removeAllNotification(a)
removeAllNotificationByKey(g.fightNote.FN_CREATEROLE)
removeAllNotificationByKey(g.fightNote.FN_CREATEBUFF)
removeAllNotificationByKey(g.fightNote.FN_SETBLACKVISIBLE)
removeAllNotificationByKey(g.fightNote.FN_FIGHTOVER)
removeAllNotificationByKey(g.fightNote.FN_FIGHTEXIT)
removeAllNotificationByKey(g.fightNote.FN_CREATEBULLET)
removeAllNotificationByKey(g.fightNote.FN_SHOWGOTOENDBTN)
removeAllNotificationByKey(g.fightNote.FN_UPDATANUMOFBALLET)
removeAllNotificationByKey(g.fightNote.FN_UPDATANUMOFSOULSTONE)
removeAllNotificationByKey(g.fightNote.FN_UPDATANUMOFSOULJADE)
removeAllNotificationByKey(g.fightNote.FN_UPDATABG)
removeAllNotificationByKey(g.fightNote.FN_ADDGLOBALEFFECT)
removeAllNotificationByKey(g.fightNote.FN_SHAKESCREEN)
removeAllNotificationByKey(g.fightNote.FN_WHITEBLINK)
removeAllNotificationByKey(g.fightNote.FN_SKILLICONADD)
removeAllNotificationByKey(g.fightNote.FN_FIGHTBEGIN)
removeAllNotificationByKey(g.fightNote.FN_UPDATAHEROTAG)
removeAllNotificationByKey(g.fightNote.FN_REFREHEROICON)
removeAllNotificationByKey(g.fightNote.FN_REFREHESKILLPOWER)
removeAllNotificationByKey(g.fightNote.FN_UNDATAROLEEFFECT)
removeAllNotificationByKey(g.fightNote.FN_BEGINCOOLDOWN)
removeAllNotificationByKey(g.fightNote.FN_HERODEATH)
removeAllNotificationByKey(g.fightNote.FN_HEROREVIVE)
removeAllNotificationByKey(g.fightNote.FN_FORCEFIGHTTYPE)
removeAllNotificationByKey(g.fightNote.FN_CAMERAADJUST)
removeAllNotificationByKey(g.fightNote.FN_SHOWDEMAGERESOULT)
removeAllNotificationByKey(g.fightNote.FN_MOVEBG)
removeAllNotificationByKey(g.fightNote.FN_MOVESKILLBG)
removeAllNotificationByKey(g.fightNote.FN_MOVESECONDBG)
removeAllNotificationByKey(g.fightNote.FN_ROLECHANGE)
removeAllNotificationByKey(g.fightNote.FN_SHOWPOPDIALOG)
removeAllNotificationByKey(g.fightNote.FN_SHOWBOSSINFO)
removeAllNotificationByKey(g.fightNote.FN_ADJUSTBUTTONPOSITION)
removeAllNotificationByKey(g.fightNote.FN_SKILL_WHITE_BLINK)
removeAllNotificationByKey(g.fightNote.FN_SKILL_BLACK_BLINK)
removeAllNotificationByKey(g.fightNote.FN_MOVELRBG)
removeAllNotificationByKey(g.fightNote.FN_ANGERSKILLROLECHANGE)
FightScene_fixer:fix_removeAllNotification()
end
function initLayer(a)
local b=CCSize(g.config.fixSize.width,g.config.fixSize.height)
a.menulayer=a:createFightMenu()
a.skill_bg_layer=a:createLayer()
a.skill_bg_layer:setContentSize(b)
a.skill_bg_layer:ignoreAnchorPointForPosition(false)
a.skill_bg_layer:setAnchorPoint(0.5,0.5)
a.skill_bg_layer:setPosition(ccp(568,320))
a.bg_layer1=a:createLayer()
a.bg_layer1:setContentSize(b)
a.bg_layer1:ignoreAnchorPointForPosition(false)
a.bg_layer1:setAnchorPoint(0.5,0.5)
a.bg_layer1:setPosition(ccp(568,320))
a.bg_layer2=a:createLayer()
a.bg_layer2:setContentSize(b)
a.bg_layer2:ignoreAnchorPointForPosition(false)
a.bg_layer2:setAnchorPoint(0.5,0.5)
a.bg_layer2:setPosition(ccp(568,320))
a.fm_backlayer=a:createLayer()
a.fm_backlayer:setContentSize(b)
a.fm_backlayer:ignoreAnchorPointForPosition(false)
a.fm_backlayer:setAnchorPoint(0.5,0.5)
a.fm_backlayer:setPosition(ccp(568,320))
if(g.layerManager.is_need_selfAdaptation_bg)then
a.fm_backlayer:setScaleX(g.layerManager.selfAdaptation_scaleX)
a.bg_layer1:setScaleX(g.layerManager.selfAdaptation_scaleX)
a.bg_layer2:setScaleX(g.layerManager.selfAdaptation_scaleX)
end
a.mainlayer=a:createLayer()
a.mainlayer:setContentSize(b)
a.mainlayer:ignoreAnchorPointForPosition(false)
a.mainlayer:setAnchorPoint(0.5,0.5)
a.mainlayer:setPosition(ccp(568,320))
a.shocklayer=a:createLayer()
a.shocklayer:setContentSize(b)
a.shocklayer:ignoreAnchorPointForPosition(false)
a.shocklayer:setAnchorPoint(0.5,0.5)
a.shocklayer:setPosition(ccp(568,320))
a.cameralayer=a:createLayer()
a.cameralayer:setContentSize(b)
a.cameralayer:ignoreAnchorPointForPosition(false)
a.cameralayer:setAnchorPoint(0.5,0.5)
a.cameralayer:setPosition(ccp(568,320))
a.fm_blacklayer=CCLayerColor:create(ccc4(0,0,0,155),1500,1000)
a.fm_blacklayer:ignoreAnchorPointForPosition(false)
a.fm_blacklayer:setAnchorPoint(0.5,0.5)
a.fm_blacklayer:setPosition(568,320)
a.mainlayer:addChild(a.fm_backlayer)
a.mainlayer:addChild(a.skill_bg_layer,1)
a.mainlayer:addChild(a.fm_blacklayer,g.fightConst.MAXZORDER-2)
a.fm_blacklayer:setVisible(false)
a.cameralayer:addChild(a.bg_layer1,1)
a.cameralayer:addChild(a.bg_layer2,2)
a.cameralayer:addChild(a.mainlayer,3)
a.shocklayer:addChild(a.cameralayer,-1)
a:addChild(a.shocklayer,-1)
a:addWidget(a.menulayer)
a.delayNode=CCNode:create()
a:addChild(a.delayNode)
end
function addLogicNotification(a)
regNotification(g.fightNote.FN_CREATEROLE,a.createRole,a)
regNotification(g.fightNote.FN_CREATEBUFF,a.createBuff,a)
regNotification(g.fightNote.FN_SETBLACKVISIBLE,a.setBlackVisible,a)
regNotification(g.fightNote.FN_FIGHTOVER,a.fightOver,a)
regNotification(g.fightNote.FN_FIGHTEXIT,a.closeHandler,a)
regNotification(g.fightNote.FN_CREATEBULLET,a.createBullet,a)
regNotification(g.fightNote.FN_SHOWGOTOENDBTN,a.showGotoEndBtn,a)
regNotification(g.fightNote.FN_UPDATANUMOFBALLET,a.updataNumOfBallet,a)
regNotification(g.fightNote.FN_UPDATANUMOFSOULSTONE,a.updateNumOfSoulStone,a)
regNotification(g.fightNote.FN_UPDATANUMOFSOULJADE,a.updateNumOfSoulJade,a)
regNotification(g.fightNote.FN_UPDATABG,a.updataBg,a)
regNotification(g.fightNote.FN_ADDGLOBALEFFECT,a.addGlobalEffect,a)
regNotification(g.fightNote.FN_SHAKESCREEN,a.shakeScreen,a)
regNotification(g.fightNote.FN_WHITEBLINK,a.whiteBlink,a)
regNotification(g.fightNote.FN_CAMERAADJUST,a.cameraAdjust,a)
regNotification(g.fightNote.FN_MOVEBG,a.moveBg,a)
regNotification(g.fightNote.FN_MOVESKILLBG,a.moveSkillBg,a)
regNotification(g.fightNote.FN_MOVESECONDBG,a.moveSecondBg,a)
regNotification(g.fightNote.FN_ROLECHANGE,a.roleChage,a)
regNotification(g.fightNote.FN_ANGERSKILLROLECHANGE,a.angerSkillRole,a)
regNotification(g.fightNote.FN_SHOWPOPDIALOG,a.showPopdialog,a)
regNotification(g.fightNote.FN_SHOWBOSSINFO,a.showBossInfo,a)
regNotification(g.fightNote.FN_SKILL_WHITE_BLINK,a.skillWhiteBlink,a)
regNotification(g.fightNote.FN_SKILL_BLACK_BLINK,a.skillBlackBlink,a)
regNotification(g.fightNote.FN_MOVELRBG,a.moveLRBg,a)
FightScene_fixer:fix_addLogicNotification(a)
end
function removeLogicNotification(a)
removeNotification(g.fightNote.FN_CREATEROLE,a)
removeNotification(g.fightNote.FN_CREATEBUFF,a)
removeNotification(g.fightNote.FN_SETBLACKVISIBLE,a)
removeNotification(g.fightNote.FN_FIGHTOVER,a)
removeNotification(g.fightNote.FN_FIGHTEXIT,a)
removeNotification(g.fightNote.FN_CREATEBULLET,a)
removeNotification(g.fightNote.FN_SHOWGOTOENDBTN,a)
removeNotification(g.fightNote.FN_UPDATANUMOFBALLET,a)
removeNotification(g.fightNote.FN_UPDATANUMOFSOULSTONE,a)
removeNotification(g.fightNote.FN_UPDATANUMOFSOULJADE,a)
removeNotification(g.fightNote.FN_UPDATABG,a)
removeNotification(g.fightNote.FN_ADDGLOBALEFFECT,a)
removeNotification(g.fightNote.FN_SHAKESCREEN,a)
removeNotification(g.fightNote.FN_WHITEBLINK,a)
removeNotification(g.fightNote.FN_CAMERAADJUST,a)
removeNotification(g.fightNote.FN_MOVEBG,a)
removeNotification(g.fightNote.FN_SHOWPOPDIALOG,a)
removeNotification(g.fightNote.FN_SHOWBOSSINFO,a)
removeNotification(g.fightNote.FN_SKILL_WHITE_BLINK,a)
removeNotification(g.fightNote.FN_SKILL_BLACK_BLINK,a)
removeNotification(g.fightNote.FN_MOVELRBG,a)
removeNotification(g.fightNote.FN_ROLECHANGE,a)
removeNotification(g.fightNote.FN_ANGERSKILLROLECHANGE,a)
removeNotification(g.fightNote.FN_MOVESKILLBG,a)
removeNotification(g.fightNote.FN_MOVESECONDBG,a)
FightScene_fixer:fix_removeLogicNotification(a)
end
function fightOver(a,b)
a.menulayer.view:clearJointSkillShow()
a.menulayer.view:clearSkillTxShow()
a.menulayer:clearOverTimer()
FightProxy._fightBaseData.isforceTimeScale1=false
local c=b.data.type
LuaAssert(b.data.fightReport,"未取到战报数据")
if(c==g.fightConst.FAILUREOVER)then
a:fightFailed(b.data)
elseif(c==g.fightConst.DRAWOVER)then
a:fightDraw(b.data)
else
a:fightSuccess(b.data)
end
end
_B(_M,"fightSuccess",36,"fightFailed",36,"fightDraw",36)
function createRole(a,b)local c=b.data a.mainlayer:addChild(c)end
function createBuff(a,b)
local c=b.data
local d=c.buffer
c.hero:addBuff(d)
end
function createBullet(a,b)
local c=b.data
a.mainlayer:addChild(c.bullet)
if(c.bullet.motionArmature)then
c.bullet:playArmatureWithIndex(0)
end
c.bullet:setZOrder(g.fightConst.MAXZORDER-1)
if(a.fm_blacklayer:isVisible())then
c.bullet:setZOrder(g.fightConst.MAXZORDER+c.bullet:getZOrder())
end
end
_B(_M,"removeGlobalEffect",36)
function addEffectEventListenerByTag(a,b,c,d)
local e=a.mainlayer:getChildByTag(b)
if(d)then
e=e.motionArmature:getBone(d):getChildArmature()
e.setCallBack=function(a,b)
a.callBack=b
a:getAnimation():setMovementEventCallFunc(function(b,c,d)
if(a.callBack and c>0)then
a.callBack()
end
end)
end
end
if(e)then
e:setCallBack(function()
e:setCallBack(nil)
c()
end)
else
c()
end
end
function addGlobalEffect(a,b)
local c=b.data
if(c.isRmoveEffect)then
a:removeGlobalEffect(c.Tag)
return
end
if(c.addEffectEventListener)then
a:addEffectEventListenerByTag(c.Tag,c.addEffectEventListener,c.childArmature)
return
end
local d=c.position
local e=c.effectData
local f={}
f.type=g.modelConst.MT_EFFECT
f.motion_id=e.effect
local h=g.actionDisplayManager:creatActionSprite(f)
if c.frameEventCb then
h:setFrameEventCallFunc(c.frameEventCb)
end
local i=c.hero
if(i)then
i.globalEffectArray[f.motion_id]=h
end
a.mainlayer:addChild(h)
a.globalEffect=a.globalEffect or{}
h.isEnemy=c.isEnemy
h:setEffectInfo(e.id)
h:updataZOrder()
LuaAssert(e.layer,"effect表里layer字段没填，effect id "..e.id)
if(e.layer<0)then
h:setZOrder(20+e.layer)
elseif(e.layer>0)then
h:setZOrder(g.fightConst.MAXZORDER+e.layer)
end
if(a.fm_blacklayer:isVisible())then
a.globalEffect[h]=true
h:setZOrder(g.fightConst.MAXZORDER+h:getZOrder())
end
h:setPosition(d.x,d.y)
local j=e.default_play or 0
if c.isEnemy and e.word_flip then
j=e.word_flip
end
if e.delay_play and e.delay_play>0 then
h:setVisible(false)
g.util:performWithDelay(h,function()
h:setVisible(true)
h:playArmatureWithIndex(j)
end,e.delay_play/60)
else
h:playArmatureWithIndex(j)
end
if(c.isEnemy)then
h:setScaleX(h:getScaleX()*-1)
end
if(e.invisible_enemy)then
a.fightlogic:setVisibleForEnemy(false)
end
h:setCallBack(function()
if(not c.isNoAutoRemove)then
if(i)then
i.globalEffectArray[f.motion_id]=nil
end
a.globalEffect[h]=nil
h:removeFromParentAndCleanup(true)
end
if(e.invisible_enemy)then
a.fightlogic:setVisibleForEnemy(true)
end
end)
local k=e.is_not_flip
if(c.isEnemy and k)then
h:setScaleX(h:getScaleX()*-1)
end
h:setTag(e.id)
if(c.callBack)then
c.callBack(h)
end
end
function viewAction(a,b)
local c=b.data
local d=a.avatarlist[c.id]
if(d and d[c.func])then
d[c.func](d,unpack(c.args))
end
end
function setBlackVisible(a,b)
local c=b.data
a.fm_blacklayer:setVisible(c.bool)
if(not c.skill or c.skill.record.red_hero_rage)then
a:showRedHeroEffect(c.bool)
end
if(not c.bool and a.globalEffect)then
for d,e in pairs(a.globalEffect)do
local f=d
if(not tolua.isnull(f))then
local h=f:getZOrder()
if(h>g.fightConst.MAXZORDER)then
f:setZOrder(h-g.fightConst.MAXZORDER)
end
end
end
end
end
_B(_M,"setRedVisible",36)
function showRedHeroEffect(a,b)
if(not a.redHeroEffectNode or tolua.isnull(a.redHeroEffectNode))then
a.redHeroEffectNode=CCLayer:create()
a.mainlayer:addChild(a.redHeroEffectNode)
a.redHeroEffectNode:ignoreAnchorPointForPosition(false)
a.redHeroEffectNode:setAnchorPoint(ccp(0.5,0))
a.redHeroEffectNode:setPosition(ccp(568,0))
a.redHeroEffectNode:setZOrder(g.fightConst.MAXZORDER)
local c=g.databaseManager.effectReader
local d=c:getRowById(1000)
local e={}
e.type=g.modelConst.MT_EFFECT
e.motion_id=d.effect
local f=g.actionDisplayManager:creatActionSprite(e)
local h=g.actionDisplayManager:creatActionSprite(e)
f:setEffectInfo(d.id)
h:setEffectInfo(d.id)
f:setPosition(ccp(568,320))
h:setPosition(ccp(568,320))
f:playArmature("yiciyuanbg_up")
h:playArmature("yiciyuanbg_down")
a.redHeroEffectNode:addChild(f)
a.redHeroEffectNode:addChild(h)
h:setScaleY(-1)
g.util:adapterNodePosition(f,true)
g.util:adapterNodePosition(h,false)
end
a.redHeroEffectNode:setVisible(b)
end
function shakeScreen(a,b)
if(a.isShake)then
return
end
local c=b.data
local d=c.type[1]
local e=c.type[2]or 1
local f=c.type[3]or 1
d=d or getDZJRandom(1,5)
local h=(c.type[4]or 1)/60
a.isShake=true
g.motionManager:shakeScreen(a.shocklayer,d,f,h,e,function()
a.isShake=false
end)
end
function initBg(a)
a.bg=FightBg:new()
a.fm_backlayer:addChild(a.bg)
a.skill_bg_img=CCSprite:create("gameImage/sceneBg/jinjiangxukong.jpg")
a.skill_bg_img:setPosition(ccp(568,320))
a.skill_bg_layer:addChild(a.skill_bg_img)
a.skill_bg_img:setVisible(false)
a.skill_bg_img1=CCSprite:create("gameImage/sceneBg/jinjiangciyuan.jpg")
a.skill_bg_img1:setPosition(ccp(568,320))
a.skill_bg_layer:addChild(a.skill_bg_img1)
a.skill_bg_img1:setVisible(false)
a.skill_bg_img2=CCSprite:create("gameImage/sceneBg/huoyanliedi.jpg")
a.skill_bg_img2:setPosition(ccp(568,320))
a.skill_bg_layer:addChild(a.skill_bg_img2)
a.skill_bg_img2:setVisible(false)
end
function createFightMenu(a)
local b=FightMenu:new()
b.is_before_login_fight=a.is_before_login_fight
b:render()
return b
end
function showGotoEndBtn(a,b)a.menulayer:undataGotoEndBtnVisible(b.data[1])end
function showDeclareCharacter(a,b,c)
for d=1,#_FIGHTLOGIC.heroTable do
local e=_FIGHTLOGIC.heroTable[d]
local f=e:showDeclareCharacter2(b,c)
end
end
function showBossInfo(a,b)
local c=b.data
local d={}
d.type=g.modelConst.MT_NORMALEFFECT
d.motion_id="Bossxz_fazhen"
d.path="MagicEffect/"
local e=g.actionDisplayManager:getActionSprite(d)
e:play()
e:dispose()
e:setPosition(ccp(c[3].x,c[3].y))
e:setCallBack(function()
e:removeFromParentAndCleanup(true)
end)
AudioEngine.playEffectByID(446)
a.mainlayer:addChild(e)
e:setZOrder(2*g.fightConst.MAXZORDER)
a.fm_blacklayer:setOpacity(0)
a.fm_blacklayer:setVisible(true)
local f=CCArray:create()
f:addObject(CCDelayTime:create(21/60))
f:addObject(CCFadeTo:create(38/60,200))
f:addObject(CCFadeTo:create(15/60,0))
f:addObject(CCCallFunc:create(function()
a.fm_blacklayer:setOpacity(127.5)
a.fm_blacklayer:setVisible(false)
g.moduleManager.open(g.panelNameConst.raffleHighHeroPanel,{c[1],nil,c[2],true})
end))
a.fm_blacklayer:runAction(CCSequence:create(f))
end
function updataBg(a,b)
if((b.data.teamAppearanceType or 0)>1)then
local c=a.bg
a.bg=FightBg:new(c.bgNum)
a.fm_backlayer:addChild(a.bg)
a.bg:setPosition(ccp(568+g.config.fixSize.width,320))
a.bg:render(b.data.bgInfo)
a.bg:moveInOut()
if a.bg.layer3 then
a.bg_layer1:addChild(a.bg.layer3)
end
if a.bg.layer1 then
a.bg_layer2:addChild(a.bg.layer1)
end
c:moveInOut(true)
else
a.bg:render(b.data.bgInfo)
if a.bg.layer3 then
a.bg_layer1:addChild(a.bg.layer3)
end
if a.bg.layer1 then
a.bg_layer2:addChild(a.bg.layer1)
end
end
CCTextureCache:sharedTextureCache():removeUnusedTextures()
end
function playBgMusic(a)a.bg:playBgMusic()end
function updataNumOfBallet(a,b)local c=b.data a.menulayer:undataBalletLabel(c)end
function updateNumOfSoulStone(a,b)local c=b.data a.menulayer:updateSoulStoneNum(c)end
function updateNumOfSoulJade(a,b)local c=b.data a.menulayer:updateSoulJadeNum(c)end
function cameraAdjust(a,b)
local c=b.data
local d=(c.time or 5)/60
local e=c.scale or 1
local f=c.easeType
if(a.bg:getScale()==1 and e<1)then
end
if c.awake then
a:awakeCameraAdjust(c)
else
a.cameralayer:stopAllActions()
if(c.recover)then
a.cameralayer:runAction(CCScaleTo:create(d,1))
a.cameralayer:runAction(CCMoveTo:create(d,ccp(568,320)))
return
else
a.cameralayer:setPosition(ccp(568,320))
a.cameralayer:runAction(CCMoveBy:create(d,ccp(-c.x,-c.y)))
if f then
a.cameralayer:runAction(CCEaseExponentialOut:create(CCScaleTo:create(d,e)))
else
a.cameralayer:runAction(CCScaleTo:create(d,e))
end
end
end
end
function awakeCameraAdjust(a,b)
local c=(b.time or 5)/60
local d={a.bg_layer1,a.bg_layer2,a.mainlayer}
local e=b.awake.scale2
local f=b.awake.scale3
for g,h in ipairs(d)do
h:stopAllActions()
if(b.recover)then
local i=CCArray:create()
i:addObject(CCScaleTo:create(c,1))
i:addObject(CCMoveTo:create(c,ccp(568,320)))
i:addObject(CCSequence:createWithTwoActions(CCDelayTime:create(c),CCCallFunc:create(function()end)))
h:runAction(CCSpawn:create(i))
else
h:setPosition(ccp(568,320))
local j=b.scale
local k=1
if g==1 then
k=j/e
j=e
elseif g==2 then
k=j/f
j=f
end
local l=CCArray:create()
l:addObject(CCMoveBy:create(c,ccp(-b.x*k,-b.y*k)))
l:addObject(CCScaleTo:create(c,j))
h:runAction(CCSpawn:create(l))
end
end
end
function moveBg(a,b)local c=b.data a.bg:moveBg(c[1],c[2])end
function moveLRBg(a,b)local c=b.data end
function moveSkillBg(a,b)
local c=b.data
local d=c[1]
local e=c[2]
local f=c[3]
a:setOtherRoleVisible(e,f)
end
function setOtherRoleVisible(a,b,c)
local d=b
for e,f in pairs(a.fightlogic.roleArray)do
if f.hid==c.hid then
f:setVisible(true)
else
f:setVisible(d)
end
end
end
function moveSecondBg(a,b)
local c=b.data
local d=c[1]
local e=c[2]
local f=c[3]
local g=d.record.second_bg
if g then
a["skill_bg_img"..g]:setVisible(e)
else
a.skill_bg_img:setVisible(e)
end
end
function roleChage(a,b)
local c=b.data
local d=c[1]
local e=c[2]
local f=c[3]
a:showQuadraticBg(e,f,d)
end
function showQuadraticBg(a,b,c,d)
for e,f in pairs(a.fightlogic.roleArray)do
if f.hid==c.hid then
f:setVisible(true)
else
if b==true then
f:setVisible(not b)
if d.record.anger_skill_role_show==2 then
for g=1,#d.skillData.arrReaction do
local h=a.fightlogic:getHeroByID(d.skillData.arrReaction[g].def)
h:setVisible(true)
end
end
else
if d.record.anger_skill_role_show==1 then
for i=1,#d.skillData.arrReaction do
local j=a.fightlogic:getHeroByID(d.skillData.arrReaction[i].def)
j:setVisible(true)
end
else
f:setVisible(not b)
end
end
end
end
end
function angerSkillRole(a,b)
local c=b.data
local d=c[1]
local e=c[2]
local f=c[3]
a:showQuadraticRoleBg(e,f,d)
end
function showQuadraticRoleBg(a,b,c,d)
for e,f in pairs(a.fightlogic.roleArray)do
if not tolua.isnull(f)then
if f.hid==c.hid then
f:setVisible(true)
else
f:setVisible(not b)
end
end
end
for g=1,#d.skillData.arrReaction do
local h=a.fightlogic:getHeroByID(d.skillData.arrReaction[g].def)
if not tolua.isnull(h)then
h:setVisible(true)
end
end
end
function showPopdialog(a,b)
local c=b.data
local d=c.dialog
local e=c.position
local f=g.resPathConst.PublicSource.."bg/public_bg_popdialog1.png"
if(d.pop_type==2)then
f=g.resPathConst.PublicSource.."bg/public_bg_popdialog2.png"
end
local h=CCSprite:create(f)
local i=h:getContentSize()
local j=CCLabelTTF:create(d.pop_dialog_1_text,"",26)
j:setColor(ccc3(0,0,0))
local k=d["pop_dialog_1_duration"]/1000
j:setPosition(i.width*0.5,i.height*0.5)
if(d.pop_type==1)then
h:setAnchorPoint(ccp(57/i.width,0))
else
h:setAnchorPoint(ccp(14/i.width,0))
j:setPosition(i.width*0.5,i.height*0.5+13)
end
if(c.isEnemy)then
j:setScaleX(-1)
h:setScaleX(-1)
end
h:addChild(j)
h:setZOrder(g.fightConst.MAXZORDER*2+4)
h:setPosition(e.x+(d.offset[1]or 0),e.y+(d.offset[2]or 0))
a.mainlayer:addChild(h)
local l=CCArray:create()
l:addObject(CCDelayTime:create(k))
l:addObject(CCCallFunc:create(function()h:removeFromParentAndCleanup(true)end))
h:runAction(CCSequence:create(l))
end
function dispose(a)
super.dispose(a)
if(a.isShowBarrage)then
BarrageProxy:leaveRoom(function()end)
end
a:clearFightSceneData()
end
function remove_bg_actions(a)
a.bg_layer1:stopAllActions()
a.bg_layer2:stopAllActions()
a.mainlayer:stopAllActions()
a.bg_layer1:setScale(1)
a.bg_layer2:setScale(1)
a.mainlayer:setScale(1)
a.bg_layer1:setPosition(ccp(568,320))
a.bg_layer2:setPosition(ccp(568,320))
a.mainlayer:setPosition(ccp(568,320))
end
function clearFightSceneData(a)
if(a.isClearFightSceneData)then
return
end
if a.fightlogic then
a.fightlogic:stop()
end
FightReportCreater:clearData()
a:removeLogicNotification()
g.numberUtil:killAllMotions()
a.isClearFightSceneData=true
a:setTouchEnabled(false)
stopFightDelay()
a.globalEffect={}
FightTeamAttrManager:clearAllEffect()
a.menulayer:removeFromParentAndCleanup(true);
a.fm_backlayer:retain()
a.mainlayer:removeAllChildrenWithCleanup(true);
a.mainlayer:addChild(a.fm_backlayer)
a.fm_backlayer:release()
_G._FIGHTLOGIC=nil
local b=g.databaseManager.currentConfigReader:getQuickenMultipleMax()
local c=(b-1)/g.databaseManager.currentConfigReader:getQuickenGearNum()
local d=g.localDataManager:getNumber(g.pid..g.noteConst.NOTE_TIME_SCALE)or 0
d=d<=0 and(1+c)or d
local e=CCUserDefault:sharedUserDefault():getBoolForKey(g.pid..g.noteConst.NOTE_QUICK_OPEN)
if e then
CCDirector:sharedDirector():getScheduler():setTimeScale(d)
else
CCDirector:sharedDirector():getScheduler():setTimeScale(1)
end
CCTextureCache:sharedTextureCache():removeUnusedTextures()
if(g.isDebug)then
CCTextureCache:sharedTextureCache():dumpCachedTextureInfo()
end
end
_B(_M,"createLayer",237)
function showFightBeginIcon(a,b)sendNotification(g.fightNote.FN_FIGHTBEGIN,b)end
function whiteBlink(a,b)
local c=(b.data or{}).delayTime or 0
local d=CCLayerColor:create(ccc4(255,0,0,175),1500,1000)
d:ignoreAnchorPointForPosition(false)
d:setAnchorPoint(0.5,0.5)
d:setPosition(568,320)
local e=ccBlendFunc()
e.src=GL_ONE
e.dst=GL_ONE_MINUS_SRC_COLOR
d:setColor(ccc3(0,0,0))
d:setBlendFunc(e)
local f=CCArray:create()
f:addObject(CCTintTo:create(0.1,255,255,255));
f:addObject(CCDelayTime:create(c));
f:addObject(CCTintTo:create(0.8,0,0,0));
f:addObject(CCCallFunc:create(function()d:removeFromParentAndCleanup(true)end))
d:runAction(CCSequence:create(f))
a:addChild(d)
end
function skillWhiteBlink(a,b)
local c=CCLayerColor:create(ccc4(0,0,0,175),1500,1000)
c:ignoreAnchorPointForPosition(false)
c:setAnchorPoint(0.5,0.5)
c:setPosition(568,320)
local d=CCArray:create()
d:addObject(CCDelayTime:create(5/60));
d:addObject(CCCallFunc:create(function()c:removeFromParentAndCleanup(true)end))
c:runAction(CCSequence:create(d))
a.fm_blacklayer:addChild(c)
end
function skillBlackBlink(a,b)
local c=CCLayerColor:create(ccc4(255,255,255,175),1500,1000)
c:ignoreAnchorPointForPosition(false)
c:setAnchorPoint(0.5,0.5)
c:setPosition(568,320)
local d=CCArray:create()
d:addObject(CCDelayTime:create(5/60));
d:addObject(CCCallFunc:create(function()c:removeFromParentAndCleanup(true)end))
c:runAction(CCSequence:create(d))
a.fm_blacklayer:addChild(c)
end
_B(_M,"closeHandler",2)
function updateOverTime(a,b)a.menulayer:undateOverTime(b)end
function updatePlayerName(a,b)a.menulayer:updatePlayerName(b)end
function loadAllTeamEffect(a)
local b={
["all_shield"]=392,
["all_attack_damage"]=393,
}
for c,d in pairs(b)do
local e=g.databaseManager.effectReader:getRowById(d)
if(not CCTextureCache:sharedTextureCache():textureForKey(table.concat({"ArmatureRes/MagicEffect/",e.effect,".pvr.ccz"})))then
local f=g.assetManager.getEffectPath(e.effect)
g.assetManager:loadRes(f)
end
end
end end)
_R("game/battle/fight/FightScene_h",function(...) module(...,seeall("game.battle.fight.FightScene"),_PS)
_B(_M,"ctor",223,"fightSuccess",36,"fightFailed",36,"fightDraw",36)
function showFightBeginIcon(a,b,c)super.showFightBeginIcon(a,b)end
_B(_M,"dispose",224)
function closeHandler(a)super.closeHandler(a)end end)
_R("game/battle/fight/FightTargetsSelecter",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ins",951)
function getTargets(a,b,c,d,e,f)
local h=g.databaseManager.targetReader:getInfoById(c)
local i=h.type
if(f)then
local j=f.targetsMap
a.randomNumInfo=nil
FightUtils:fightLog("target_id",c)
FightUtils:fightTagLog("L36",c)
if(i>2 and j and j[i])then
local k=j[i]
if(k:isDeath()and f.record.channel~=4)then
return{}
end
if k.isMilitaryCounsellor then
return{}
end
return{k}
elseif(i>2)then
return{}
end
end
local l=i==1 and d or e
targetsArray=a:getTargetsByBaseTargetArea(b,h,l)
a:sortTargets(targetsArray)
FightUtils:fightLog("base search",#targetsArray)
FightUtils:fightTagLog("L37",#targetsArray)
local m=h.special
if(#targetsArray>1 and m)then
local n=h.number
if((1<=m and m<=4)or(11<=m and m<=16))then
targetsArray=a:getTargetByHealthOrAnger(targetsArray,(m==2 or m==4 or m==11 or m==13 or m==15),m,n)
FightUtils:fightLog("health or rage search num",#targetsArray)
FightUtils:fightTagLog("L38",#targetsArray)
elseif(5==m or m==6 or 8==m)then
targetsArray=a:getTargetByDistance(b,targetsArray,(m==6),n,(5==m or m==6))
FightUtils:fightLog("distance search num",#targetsArray)
FightUtils:fightTagLog("L39",#targetsArray)
elseif(7==m)then
targetsArray=a:getTargetByRandom(targetsArray,m,n)
FightUtils:fightLog("random search num",#targetsArray)
FightUtils:fightTagLog("L40",#targetsArray)
elseif(9==m)then
targetsArray=a:getTargetByDistance2(b,targetsArray)
FightUtils:fightLog("9 search num",#targetsArray)
FightUtils:fightTagLog("L41",#targetsArray)
elseif(10==m)then
targetsArray=a:getTargetByRandomTowRow(targetsArray)
FightUtils:fightLog("10 search num",#targetsArray)
FightUtils:fightTagLog("L42",#targetsArray)
elseif(17==m)then
targetsArray=a:getTargetByFirstColumn(targetsArray)
FightUtils:fightLog("17 search num",#targetsArray)
if#targetsArray==0 then
local o=a:getTargetsByBaseTargetArea(b,h,l)
targetsArray=a:getTargetByDistance(b,o,false,n,true)
FightUtils:fightLog("5 search num",#targetsArray)
end
elseif(18==m)then
targetsArray=a:getTargetByDistance(b,targetsArray,true,n,true)
FightUtils:fightLog("18 search num",#targetsArray)
if#targetsArray>n then
targetsArray=a:getTargetByRandom(targetsArray,m,n)
FightUtils:fightLog("18 search random num",#targetsArray)
end
elseif(19==m)then
targetsArray=a:getTargetByBackColumn(targetsArray)
FightUtils:fightLog("19 search num",#targetsArray)
if#targetsArray==0 then
local p=a:getTargetsByBaseTargetArea(b,h,l)
targetsArray=a:getTargetByDistance(b,p,false,n,true)
FightUtils:fightLog("19 search num",#targetsArray)
end
elseif(20==m)then
targetsArray=a:getTargetByFirstColumn(targetsArray)
FightUtils:fightLog("20 search num",#targetsArray)
if#targetsArray==0 then
local q=a:getTargetsByBaseTargetArea(b,h,l)
targetsArray=a:getTargetByDistance(b,q,false,n,true)
FightUtils:fightLog("20 search num",#targetsArray)
end
targetsArray=a:getTargetByHealthOrAnger(targetsArray,false,m,n)
FightUtils:fightLog("health or rage search num",#targetsArray)
FightUtils:fightTagLog("L85",#targetsArray)
elseif(21==m)then
targetsArray=a:getTargetByFirstColumn(targetsArray)
FightUtils:fightLog("21 search num",#targetsArray)
if#targetsArray==0 then
local r=a:getTargetsByBaseTargetArea(b,h,l)
targetsArray=a:getTargetByDistance(b,r,false,n,true)
FightUtils:fightLog("21 search num",#targetsArray)
end
targetsArray=a:getTargetByRandom(targetsArray,m,n)
FightUtils:fightLog("21 random search num",#targetsArray)
FightUtils:fightTagLog("L86",#targetsArray)
elseif(22==m or 23==m)then
targetsArray=a:getMilitaryCounsellor(b,targetsArray,m,h)
FightUtils:fightLog("22 or 23 MilitaryCounsellor",#targetsArray)
FightUtils:fightTagLog("L87",#targetsArray)
elseif(24==m or 25==m)then
FightUtils:fightLog("24 or 25 replaceskill",#targetsArray)
local s=b.realCom_atk
if 25==m then
s=b.realAngry_atk
end
local t=s.record.target_id
local u=a:getTargets(b,t,d,e,s)
targetsArray={}
if u and#u>0 then
for v,w in pairs(u)do
if w.isEnemy then
table.insert(targetsArray,w)
end
end
end
end
end
for x=1,#targetsArray do
targetsArray[x].isChiefTarget=true
end
if(#targetsArray==1 and#h.range>0)then
local y={}
for z,A in pairs(l)do
if(targetsArray[1].isEnemy==A.isEnemy)then
y[A.position]=A
end
end
local B=f and f.record.defender_angry_add_percent or nil
targetsArray=a:getTargetByMatrix(targetsArray[1],y,h.range,B)
FightUtils:fightLog("Matrix search num",#targetsArray)
FightUtils:fightTagLog("L43",#targetsArray)
end
local C={}
if h.id~=101 then
if h.base_target_area~=7 and h.base_target_area~=8 then
for D,E in pairs(targetsArray)do
if not E.isMilitaryCounsellor then
table.insert(C,E)
end
end
else
C=targetsArray
end
else
C=targetsArray
end
return a:sortTargets(C),a.randomNumInfo
end
function sortTargets(a,b)
table.sort(b,function(a,b)
return a.position<b.position
end)
return b
end
function getTargetByRandomTowRow(a,b)
local c={}
local d=0
for e=1,#b do
local f=b[e]
if(c[f.positionInGrid.y]==nil)then
c[f.positionInGrid.y]={}
d=d+1
end
table.insert(c[f.positionInGrid.y],f)
end
if(d<3)then
return b
end
local g=fightRandomSeed:next(2,4,"R_1")
local h={}
for i,j in pairs(c)do
if(i~=g)then
FightUtils:fightLog("random search,row:",i)
FightUtils:fightTagLog("L44",i)
for k=1,#j do
table.insert(h,j[k])
end
end
end
return h
end
function getTargetByFirstColumn(a,b)
local c={}
for d=1,#b do
local e=b[d]
if(c[e.positionInGrid.x]==nil)then
c[e.positionInGrid.x]={}
end
table.insert(c[e.positionInGrid.x],e)
end
local f=4
local g=7
local h={}
for i,j in pairs(c)do
if(i==f or i==g)then
for k=1,#j do
table.insert(h,j[k])
end
end
end
return h
end
function getTargetByBackColumn(a,b)
local c={}
for d=1,#b do
local e=b[d]
if(c[e.positionInGrid.x]==nil)then
c[e.positionInGrid.x]={}
end
table.insert(c[e.positionInGrid.x],e)
end
local f=3
local g=8
local h={}
for i,j in pairs(c)do
if(i==f or i==g)then
for k=1,#j do
table.insert(h,j[k])
end
end
end
return h
end
function getTargetByMatrix(a,b,c,d,e)
FightUtils:fightLog("Matrix search referHero position",b.position)
FightUtils:fightTagLog("L45",b.position)
e=e or{}
local f={}
local g={}
local h=0
if(not b.isEnemy)then
for i=0,8 do
for j=1,9 do
h=h+1
if(d[i*9+j]==1)then
table.insert(f,h)
table.insert(g,e[i*9+j]or 1)
end
end
end
else
for k=0,8 do
for l=9,1,-1 do
h=h+1
if(d[k*9+l]==1)then
table.insert(f,h)
table.insert(g,e[k*9+l]or 1)
end
end
end
end
local m={}
local n=b.position/5+1
local o=b.position%5+1
for p=1,#f do
local q=math.modf((f[p]-1)/9)+1
local r=(f[p]-1)%9+1
local s=(q-5)
local t=r-5
if((n+s)>0 and(n+s)<6 and(o+t)>0 and(o+t)<6)then
local u=s*5+t
local v=b.position+u
local w=c[v]
if(w)then
w.angryFactor=g[p]
table.insert(m,w)
end
end
end
return m
end
function getTargetByHealthOrAnger(a,b,c,d,e)
local f=nil
if(d<3)then
f="getHPPercentage"
elseif(d<5)then
f="getSkillPower"
elseif(d<13)then
f="getGeneralAtkBase"
elseif(d<15)then
f="getMeleeDefBase"
else
f="getHP"
end
table.sort(b,function(a,b)
local d,e=a[f](a),b[f](b)
if(d==e)then
return a.position<b.position
end
if(c)then
return d>e
else
return d<e
end
end)
local g={}
local h=e and(e<#b and e or#b)or#b
for i=1,h do
table.insert(g,b[i]);
end
return g
end
function getTargetByDistance2(a,b,c)
local d=a:getTargetByDistance(b,c,true,1,true)[1]
local e={}
for f=1,#c do
if(c[f].positionInGrid.x==d.positionInGrid.x)then
table.insert(e,c[f]);
end
end
table.sort(e,function(a,c)
local d=math.abs(b.positionInGrid.y-a.positionInGrid.y)
local e=math.abs(b.positionInGrid.y-c.positionInGrid.y)
if(d~=e)then
return d<e
else
return a.position<c.position
end
end)
return{e[1]}
end
function getTargetByDistance(a,b,c,d,e,f)
FightUtils:fightLog("getTargetByDistance",b.position,b.positionInGrid.x,b.positionInGrid.y)
FightUtils:fightTagLog("L46",b.position,b.positionInGrid.x,b.positionInGrid.y)
local g=f and getDistancePriorityByX or getDistancePriorityByY
table.sort(c,function(a,c)
local e=a.positionInGrid
local f=c.positionInGrid
local h=b.positionInGrid
local i=g(h,e)
local j=g(h,f)
if(i==j)then
return a.position<c.position
end
if(d)then
return i>j
else
return i<j
end
end)
local h={}
local i=e and(e<#c and e or#c)or#c
for j=1,i do
FightUtils:fightLog("getTargetByDistance,target:",c[j].position,c[j].positionInGrid.x,c[j].positionInGrid.y)
FightUtils:fightTagLog("L47",c[j].position,c[j].positionInGrid.x,c[j].positionInGrid.y)
table.insert(h,c[j]);
end
return h
end
function getTargetByRandom(a,b,c,d)
if(d==nil or#b<=d)then
return b
end
local e={}
a.randomNumInfo={}
for f=1,d do
local g=fightRandomSeed:next(1,#b,"R_2")
e[#e+1]=b[g]
table.remove(b,g)
end
return e
end
function getTargetsByBaseTargetArea(a,b,c,d)
local e={}
if(c.base_target_area==1)then
e[1]=b
end
if(c.base_target_area==2)then
for f,g in pairs(d)do
if(b.isEnemy==g.isEnemy)then
table.insert(e,g)
end
end
end
if(c.base_target_area==3)then
for h,i in pairs(d)do
if(b.isEnemy~=i.isEnemy)then
table.insert(e,i)
end
end
end
if(c.base_target_area==4)then
e=clone(d)
end
local j=_FIGHTLOGIC:getMilitaryCounsellor()
if c.id~=101 then
if(c.base_target_area==7 or c.base_target_area==8)then
local k=c.base_target_area==8
for l,m in pairs(j)do
if(b.isEnemy==m.isEnemy and k==false)then
table.insert(e,m)
end
if(b.isEnemy~=m.isEnemy and k==true)then
table.insert(e,m)
end
end
else
if j and#j>0 then
for n=1,#j do
for o=#e,1,-1 do
if(e[o].isMilitaryCounsellor)then
table.remove(e,o)
break
end
end
end
end
end
end
if((c.is_remove_caster or 0)==1 and#e>0)then
for p=#e,1,-1 do
if(e[p]==b)then
table.remove(e,p)
break
end
end
end
return e
end
function getMilitaryCounsellor(a,b,c,d,e)
local f=e.num
if f==nil and d==22 then
f=1
end
if(#c<=f)then
return c
end
local g={}
if d==22 then
for h,i in pairs(c)do
if b.position==i.position then
table.insert(g,i)
end
end
if#g==0 then
table.insert(g,c[1])
end
return g
elseif d==23 then
return c
end
return g
end end)
_R("game/battle/fight/FightUtils",function()return function(...)
module(...,seeall("lib.Class"),package.seeall)FightTeamAttrManager=require("game.battle.fight.fightManager.FightTeamAttrManager"):ins()
config=g.databaseManager.battleConfigReader:getInfoById(1)local win_w=g.config.fixSize.width local win_h=g.config.fixSize.height
if(not IS_SERVER)then win_w=g.config.designSize.width win_h=g.config.designSize.height end _ins=nil
Amf3Util=require("utils.Amf3Util")
function ins(self)if(not _ins)then _ins=self:new()if(not IS_SERVER or IS_CLIENTTEST)then _ins:regPushCallback()
end end return _ins end function clearData(self)self.FightLogInfo={}self.fightLogKey=nil end
function setFightLogKeyById(self,id)if(IS_SERVER and not IS_CLIENTTEST)then return end self.fightLogKey=(g.mainData.userdata.server_id or g.server.groupid or"1111").."_"..id
end function regPushCallback(self)g.network:regPushCallback("re.battleCheckError",function(data)local key=data[2].."_"..data[1]
if(self.fightLogKey==key)then local fightlog=Amf3Util:amf2hex(GameUtil:zipData(amf3 .encode(self.FightLogInfo)))
self:fightLog("发送错误日志")g.SDKUtil.sendLog({name=key,trace=fightlog,env="fightLog",pid=g.pid.."_"..key})end
self:clearData()end)end function fightTagLog(self,...)if(IS_SERVER and not IS_CLIENTTEST)then return end
local logstr=table.concat({...}," ")table.insert(self.FightLogInfo,logstr)end
function fightLog(self,...)if((IS_SERVER and not IS_CLIENTTEST)or(g.openTest and g.loginHash.isFightLog~=1))and not IS_FORCELOG then
return end local logstr=table.concat({...}," ")if(IS_SERVER and not IS_CLIENTTEST)then log(2,lang("translate_807")..logstr)
else if(g.isDebug)then Logger.showTrace("战斗log:"..logstr)end end end
function upLoadErrorBR(self,isDefFight,brid,msg)if(isDefFight)then return end Logger.showTrace("上传战报")
local s=lang("translate_808")local updataData=table.concat({"brID=",brid,"_",g.host,"_",g.pid,"&content=",s,"&error=",tostring(msg),"\n",debug.traceback(),"\n",table.concat(self.FightLogInfo,"\n")})
local request=LuaHttpRequest:newRequest()request:setRequestType(CCHttpRequest.kHttpPost)request:setUrl("192.168.52.80/log/saveErrors.php")
request:setRequestData(updataData,string.len(updataData))request:setResponseScriptFunc(function(client,response)
Logger.showTrace(response:getResponseData())end)CCHttpClient:getInstance():send(request)request:release()
end function getAttckPostion(self,fightlogic,skill,argArray)local roleArray=fightlogic.roleArray local corpseArray=fightlogic.corpseArray
local position=fightPoint(0,0)local hero=roleArray[skill.skillData.atk]or corpseArray[skill.skillData.atk]
LuaAssert(argArray,"何歆未填技能的tps接口")if(argArray[2]==0)then position.x=hero.standPosition.x elseif(argArray[2]==1)then
local x=0 for i=1,#skill.skillData.arrReaction do local index=skill.skillData.arrReaction[i].def local target=roleArray[index]or corpseArray[index]
x=x+target:getPositionX()end position.x=x/#skill.skillData.arrReaction elseif(argArray[2]==2)then
position.x=568 elseif(argArray[2]==3)then position.x=hero.teamId==g.fightConst.FTT_SELF and 210 or win_w-210
elseif(argArray[2]==4)then position.x=hero.teamId==g.fightConst.FTT_SELF and 926 or win_w-926 end if(argArray[3])then
position.x=hero.teamId==g.fightConst.FTT_SELF and position.x+argArray[3]or position.x-argArray[3]end if(argArray[4]==0)then
position.y=hero.standPosition.y elseif(argArray[4]==1)then local y=0 for i=1,#skill.skillData.arrReaction do
local index=skill.skillData.arrReaction[i].def local target=roleArray[index]or corpseArray[index]y=y+target:getPositionY()
end position.y=y/#skill.skillData.arrReaction elseif(argArray[4]==2)then position.y=185 end if(argArray[5])then
position.y=position.y+argArray[5]end position.y=position.y-1 return position end
function getGoastPosition(self)return fightPoint(568,205)end
function getGlobalPostion(self,fightlogic,hero,posData,skill,index)local position=fightPoint(posData[2]or 0,posData[3]or 0)
local fixPosition=fightPoint(1136*0.5,640*0.5)position.x=hero.isEnemy and-1*position.x or position.x if(posData[1]==0)then
position=position+fixPosition elseif(posData[1]==1)then position=position+fightPoint(hero:getPosition())
elseif(posData[1]==2)then local y=0 local x=0 local num=#skill.skillData.arrReaction for i=1,num do local index=skill.skillData.arrReaction[i].def
local target=fightlogic:getHeroByID(index)y=y+target:getPositionY()x=x+target:getPositionX()end x=x/num y=y/num
position=position+fightPoint(x,y)elseif(posData[1]==3)then return self:getAttckPostion(fightlogic,skill,posData)
else local targetIndex=skill.skillData.arrReaction[index].def local target=fightlogic:getHeroByID(targetIndex)
position=position+fightPoint(target:getPosition())end return position end
function getOffsetSpeed(self,hero,skill,hurtNum)local scale=hero.teamId==g.fightConst.FTT_SELF and-1 or 1
local x=0 local y=0 if(skill.record.target_move[hurtNum])then x=skill.record.target_move[hurtNum][1]*scale/(hero.record.mass or 100)
y=skill.record.target_move[hurtNum][2]/(hero.record.mass or 100)end return fightPoint(x,y)end
function addSkillActionListener(self,fightlogic,skill,hero)local shakeNum=0 local hurtNum=0 local tps=0
local zoomNum=0 local missileNum=0 local effectReader=g.databaseManager.effectReader local hurtFunction=function(evType)
hurtNum=hurtNum+1 self:fightLog("hurtEvent,hurtNum:",hurtNum)if((skill.record.zoom_type or 0)==1 and hurtNum==1)then
self:moveAcmeraAction(hero,skill,fightlogic,true)end local DelayTime=skill.record.target_move[hurtNum]and skill.record.target_move[hurtNum][3]
if(DelayTime)then if(evType==1)then hero:sleepTime(DelayTime/30)else hero:sleepGlobalEffect(DelayTime/30)
end end self:endAttck(fightlogic,skill,hurtNum)end hero:setFrameEventCallFunc(function(key,type)self:fightLog("get effect Key:",key)
if(type==1 or type==2)then local index=0 if(type==1)then index=tonumber(string.sub(key,string.len("EFFECT")+1,string.len(key)))
key="EFFECT"else index=tonumber(string.sub(key,string.len("PROCESS")+1,string.len(key)))key="PROCESS"end
self:fightLog("effect index",index,skill.record.id,g.util:tableToString(skill.record[key]))index=tonumber(index)
local effectArray=skill.record[key][index]if(not effectArray and skill.record.alternatively)then return
end LuaAssert(effectArray,string.format("未找到特效标签%s对应数据,请何歆检查，技能id:%d",key..index,skill.record.id),hero.htid,hero.record.motion_id)
for i=1,#effectArray do if(effectArray[i]~=0)then local effectInfo=effectReader:getRowById(effectArray[i])
if(type==1)then if(isAllowByEffectType(g.fightConst.effectType_effect)and not g.isLoadRes)then hero:addEffect(effectInfo)
end elseif(isAllowByEffectType(g.fightConst.effectType_process)and not g.isLoadRes)then local num=effectInfo.reference==4 and#skill.skillData.arrReaction or 1
for i=1,num do local data={}local posData={effectInfo.reference,effectInfo.offset[1],effectInfo.offset[2],effectInfo.offset[3],effectInfo.offset[4]}
local position=self:getGlobalPostion(fightlogic,hero,posData,skill,i)data.isEnemy=hero.isEnemy data.position=position
data.effectData=effectInfo data.hero=hero sendNotification(g.fightNote.FN_ADDGLOBALEFFECT,data)end end if(effectInfo.effect_tag)then
self:fightLog("set effect_tag _mFile",effectInfo.effect_tag)hero:setHurtFrameEventCallFunc(function(hurtArmature,effectName)
hurtFunction(type)end,effectInfo.effect_tag,effectInfo.effect)end end end elseif(type==3)then if(not skill.record.missile_ids[missileNum+1]and skill.record.alternatively)then
return end LuaAssert(skill.record.missile_ids[missileNum+1],string.format("未发现对应的第%d段弹道数据,请何歆检查，技能id:%d",missileNum+1,skill.record.id),hero.htid,hero.record.motion_id)
hurtNum=hurtNum+1 missileNum=missileNum+1 if((skill.record.zoom_type or 0)==1 and hurtNum==1)then self:moveAcmeraAction(hero,skill,fightlogic,true)
end self:fightLog("addBullet，hurtNum:",hurtNum)g.ballisticManager.addBullet(skill,hurtNum,missileNum)
elseif(type==4)then LuaAssert(skill.record[key],"音效标签错误:",key)local audioArray=skill.record[key]local audioNumber=#audioArray
if(audioNumber>0)then local audio=audioArray[getDZJRandom(1,audioNumber)]AudioEngine.playEffectByID(audio)
end elseif(type==5)then tps=tps+1 if(not skill.record.tps[tps])then return end if tps>1 then local fix=self:getAttckPostion(fightlogic,skill,skill.record.tps[tps-1])
hero:setPosition(ccp(fix.x,fix.y))end local attackPosition=self:getAttckPostion(fightlogic,skill,skill.record.tps[tps])
hero:moveToPostion(attackPosition,skill.record.attack_speed,function()local targetHero=fightlogic:getHeroByID(skill.skillData.arrReaction[1].def)
if(skill.record.type==1)then hero:updataZOrder(g.fightConst.MAXZORDER)else hero:updataZOrder()end if((skill.record.zoom_type or 0)<3 and tps==1)then
self:moveAcmeraAction(hero,skill,fightlogic)end end,false,skill.record.tps[tps][1]/60,true)elseif(type==6)then
hurtFunction(type)elseif(type==7)then if(skill.record.jump_time)then if skill.record["change_bg"]then
sendNotification(g.fightNote.FN_MOVESKILLBG,{skill.record,(key=="DOWN"),hero})else sendNotification(g.fightNote.FN_MOVEBG,{skill.record,(key=="DOWN")})
end end elseif(type==8)then if(key=="ZOOMS")then zoomNum=zoomNum+1 end if((skill.record.zoom_type or 0)==3)then
self:moveAcmeraAction(hero,skill,fightlogic,key=="ZOOME",zoomNum)end elseif(type==9)then if key=="WHITE"then
sendNotification(g.fightNote.FN_SKILL_WHITE_BLINK)elseif key=="BLACK"then sendNotification(g.fightNote.FN_SKILL_BLACK_BLINK)
end elseif(type==10)then elseif(type==11)then local sys_scale=CCDirector:sharedDirector():getScheduler():getTimeScale()
local slow_speed=g.databaseManager.currentConfigReader:getSlowSpeed()if key=="SLOWJIN"then CCDirector:sharedDirector():getScheduler():setTimeScale(sys_scale/slow_speed)
elseif key=="SLOWCHU"then CCDirector:sharedDirector():getScheduler():setTimeScale(sys_scale*slow_speed)
end elseif type==12 then sendNotification(g.fightNote.FN_MOVESECONDBG,{skill,(key=="CGIN"),hero})elseif type==13 then
sendNotification(g.fightNote.FN_ROLECHANGE,{skill,(key=="ROLEIN"),hero})elseif type==14 then shakeNum=shakeNum+1
sendNotification(g.fightNote.FN_SHAKESCREEN,{type=skill.record.shake[shakeNum]})elseif type==15 then hero:setPosition(hero.standPosition.x,hero.standPosition.y)
elseif type==16 then local index=tonumber(string.sub(key,string.len("ANJINTX_TEXIE")+1,string.len(key)))
sendNotification(g.fightNote.FN_TX_SKILL,{index=index,darkGold_display=skill.record.darkGold_display,flip=hero.teamId==g.fightConst.FTT_SELF})
elseif type==17 then local index=tonumber(string.sub(key,string.len("TEXIE_JINGTOU")+1,string.len(key)))
sendNotification(g.fightNote.FN_TX_SKILL_JINGTOU,{index=index,darkGold_display=skill.record.darkGold_display,flip=hero.teamId==g.fightConst.FTT_SELF})
elseif type==18 then sendNotification(g.fightNote.FN_TX_SKILL_OUT)end end,g.fightConst.armatureAction[skill.record.motion_id])
end function heroBeAttckedComplete(self,fightlogic,skill,extraFunc)LuaAssert(fightlogic.skillNeedCompleteHurtCountTable[skill],string.format("技能%d出错了,策划所配段数少于美术设计段数,找策划查表",skill.record.id),tostring(g.openTest))
if(not fightlogic.skillNeedCompleteHurtCountTable[skill])then return end fightlogic.skillNeedCompleteHurtCountTable[skill]=fightlogic.skillNeedCompleteHurtCountTable[skill]-1
self:fightLog("skillNoComplete,id,num:",skill.record.id,fightlogic.skillNeedCompleteHurtCountTable[skill])
self:fightTagLog("L48",skill.record.id,fightlogic.skillNeedCompleteHurtCountTable[skill])if(fightlogic.skillNeedCompleteHurtCountTable[skill]==0)then
fightlogic.skillNeedCompleteHurtCountTable[skill]=nil self:fightLog("skill_Complete,id:",skill.record.id)
fightlogic.fightSkillManager:addAngrySkillByRageQuene(fightlogic)local hero=fightlogic:getHeroByID(skill.skillData.atk)
sendNotification(g.fightNote.FN_ANGERSKILLROLECHANGE,{skill,false,hero})if(not IS_SERVER and not hero.isEnemy and(skill.record.channel==1 or skill.record.channel==2))then
if((skill.skillData.realHp or 0)<=-1)then local hurtNum=#skill.record.phase_coef==0 and 2 or#skill.record.phase_coef+1
sendNotification(g.fightNote.FN_SHOWDEMAGERESOULT,{skill.skillData.realHp,hurtNum})end end if((skill.record.zoom_type or 0)==2 and(not IS_SERVER))then
self:moveAcmeraAction(hero,skill,fightlogic,true)end if((skill.skillData.suckBlood or 0)~=0)then skill.skillData.suckBlood=hero:changeHealth(skill.skillData.suckBlood,false,hero,false)
end if(skill.skillData.totalVampirism or 0)~=0 then skill.skillData.totalVampirism=hero:changeHealth(skill.skillData.totalVampirism,false,false,nil,false)
end if(extraFunc)then extraFunc()end fightlogic:undataTeamHeroAndEnemy()for i=1,#fightlogic.heroTable do
g.buffManager.undateBuffCount(fightlogic.heroTable[i],g.buffConst.BUFFFCOUNTTYPE_SKILLOVER)end for i=1,#fightlogic.enemyTable do
g.buffManager.undateBuffCount(fightlogic.enemyTable[i],g.buffConst.BUFFFCOUNTTYPE_SKILLOVER)end
fightlogic.fireRageType=8 if(not IS_SERVER)then if(skill.record.type==6 or skill.record.type==7)then
fightPerformWithDelay(function()self:checkIsSkillNeedCompleteHurt(fightlogic)end,0.5)else self:checkIsSkillNeedCompleteHurt(fightlogic)
end end end end function beAttackAction(self,fightlogic,hero,skill,hurtNum)if(#skill.record.target_motion_id>=hurtNum)then
local action=g.fightConst.armatureAction[skill.record.target_motion_id[hurtNum]]hero:beAttack(action)end
if((hero.record.mass or 100)>900)then return end if(#skill.record.target_move>0)then local speed=self:getOffsetSpeed(hero,skill,hurtNum)
local lastDownFun=function()hero:walk(hero.moveSpeed*4,hero.standPosition,function()hero:stand()hero:updataZOrder()
fightlogic.roleActionArray[hero.hid]=nil hero:showDelayDeclareCharacter()self:checkIsSkillNeedCompleteHurt(fightlogic)
end)end local moveFuncCall=function()if(fightlogic.roleActionArray[hero.hid]<=0)then hero:updataZOrder()
if((hero.currentMoveName or"")=="FALL")then hero:DelayTime(function()hero:playArmature("RISE")hero:DelayTime(lastDownFun,0.1)
end,0.2)else lastDownFun()end end end fightlogic.roleActionArray[hero.hid]=fightlogic.roleActionArray[hero.hid]or#skill.record.phase_coef
fightlogic.roleActionArray[hero.hid]=fightlogic.roleActionArray[hero.hid]-1 if(fightlogic.roleActionArray[hero.hid]+1==#skill.record.phase_coef)then
hero.currentPosition=hero:getPositionY()end hero:moveWithGravity(speed,{minX=80,maxX=win_w-80,minY=hero.currentPosition},moveFuncCall,skill.record.gravity[hurtNum])
end if(skill.record.target_move[hurtNum]and skill.record.target_move[hurtNum][3])then hero:sleepTime(skill.record.target_move[hurtNum][3]/30)
end end function damageCalculate(self,fightlogic,hero,skill,info,hurtNum)local hp=info.hp if(hp and(not IS_SERVER))then
if(#skill.record.phase_coef>0)then info.allHp=info.allHp or info.hp if(info.phaseNum>1)then hp=math.modf(skill.record.phase_coef[hurtNum]/skill["phase_coef_sum"]*info.allHp)
hp=hp or 0 info.hp=info.hp-hp else info.hp=0 end info.phaseNum=info.phaseNum-1 end end local isParry=andBit(info.reType,2)==2 and true or false
local isCritical=andBit(info.reType,4)==4 and true or false local shock=(skill.record.shock[hurtNum]or 0)
if((shock==1 and isCritical)or shock==2)then sendNotification(g.fightNote.FN_SHAKESCREEN,{type=skill.record.shock_type[hurtNum]})
end if(hp~=nil)then local attker=fightlogic:getHeroByID(skill.skillData.atk)local realHp=hero:changeHealth(hp,isCritical,isParry,attker,nil,nil,nil,skill)
info.realHp=(info.realHp or 0)+realHp skill.skillData.realHp=(skill.skillData.realHp or 0)+realHp if(not IS_SERVER and not attker.isEnemy and(skill.record.channel==1 or skill.record.channel==2))then
if(skill.skillData.realHp<=-1)then sendNotification(g.fightNote.FN_SHOWDEMAGERESOULT,{skill.skillData.realHp,hurtNum})
end end end end function endAttck(self,fightlogic,skill,hurtNum)if(not fightlogic.skillNeedCompleteHurtCountTable[skill]and g.openTest)then
return end if skill.record and(skill.record.channel==1 or skill.record.channel==2)and skill.skillData.arrReaction then
local attker=fightlogic:getHeroByID(skill.skillData.atk)if attker then attker.heroUnit:setLastSkillDamage(0)
local damage=0 for i=1,#skill.skillData.arrReaction do local hero=fightlogic:getHeroByID(skill.skillData.arrReaction[i].def)
local info=skill.skillData.arrReaction[i]local curatkHp=info.realHp or(info.hp or 0)if not IS_SERVER then
curatkHp=info.allHp or(info.hp or 0)end damage=damage+curatkHp end attker.heroUnit:setLastSkillDamage(math.abs(damage))
end end for i=1,#skill.skillData.arrReaction do local hero=fightlogic:getHeroByID(skill.skillData.arrReaction[i].def)
local info=skill.skillData.arrReaction[i]fightlogic:heroBeAttcked(hero,info,skill,hurtNum)end end
function addHitEffect(self,fightlogic,hero,skill,hurtNum)if(g.buffManager.fireBuffBeAttckEffect(hero))then
return end if(not skill.record.hit_effect[hurtNum]or(skill.record.hit_effect[hurtNum][1]or 0)==0)then
return end if(hero)then local hit_effect=skill.record.hit_effect local effectReader=g.databaseManager.effectReader
local attker=fightlogic:getHeroByID(skill.skillData.atk)local isFollowHero=skill.record.hit_effect_follow_hero
for i=1,#hit_effect[hurtNum]do if(hit_effect[hurtNum][i]>0)then local effectInfo=effectReader:getRowById(hit_effect[hurtNum][i])
local zorder=0 if(not isFollowHero)then if(effectInfo.layer<0)then zorder=math.min(attker:getZOrder(),hero:getZOrder())+effectInfo.layer
else zorder=math.max(attker:getZOrder(),hero:getZOrder())+effectInfo.layer end end effectInfo.layer=zorder
hero:addEffect(effectInfo,not isFollowHero)end end end end
function freezeWorld(self,fightlogic,skill)sendNotification(g.fightNote.FN_SETBLACKVISIBLE,{bool=true,skill=skill})
local attker=fightlogic:getHeroByID(skill.skillData.atk)attker.isFreezeWorld=false attker:updataZOrder(g.fightConst.MAXZORDER)
for k,v in pairs(fightlogic.roleArray)do if(attker~=v and not v.isFreezeWorld)then v.isFreezeWorld=true
end end local targetArray=skill.skillData.arrReaction for i=1,#targetArray do local target=fightlogic:getHeroByID(targetArray[i].def)
if(target.isFreezeWorld)then target:updataZOrder(g.fightConst.MAXZORDER)target.isFreezeWorld=false end
end fightlogic.isFreezeWorld=true end
function unFreezeWorld(self,fightlogic,skill)sendNotification(g.fightNote.FN_SETBLACKVISIBLE,{bool=false,skill=skill})
for k,v in pairs(fightlogic.roleArray)do if(v.isFreezeWorld)then v.isFreezeWorld=false end v:updataZOrder()
end fightlogic.isFreezeWorld=false end
function isExistShowDeclareHero(self)for k,v in pairs(_FIGHTLOGIC.roleArray)do if v.delayDeclareCharacter then
if(next(v.delayDeclareCharacter)~=nil)then return true end end end return false end
function isContinueNextAction(self,fightlogic)for k,v in pairs(fightlogic.skillNeedCompleteHurtCountTable or{})do
self:fightLog("skill no complete",k.id,v)return false end if(fightlogic.lastAttacker and fightlogic.lastAttacker.isPlayAction)then
self:fightLog("playAction no complete")return false end if(fightlogic.WaitingFuncsQueu[1]and fightlogic.WaitingFuncsQueu[1][2])then
if(#(fightlogic.currentTriggerMotionSkill or{})+#(fightlogic.currentSkillAarray or{})==0)then return true
end end for k,v in pairs(fightlogic.roleActionArray or{})do self:fightLog("roleAction no complete",k)
return false end if(self:isExistShowDeclareHero())then self:fightLog("ShowDeclare no complete")return false
end return true end function checkIsSkillNeedCompleteHurt(self,fightlogic)if(not self:isContinueNextAction(fightlogic))then
return end if(not fightlogic.stepDebugTag)then local delayFunc=table.remove(fightlogic.WaitingFuncsQueu,1)
if(delayFunc and not fightlogic.fight_over)then delayFunc[1]()end end end
function stepDebug(self,fightlogic)if(not self:isContinueNextAction(fightlogic))then return end local delayFunc=table.remove(fightlogic.WaitingFuncsQueu,1)
if(delayFunc)then delayFunc[1]()end end
function addSingleRole(self,fightlogic,heroData,teamId,startPosition,standPosition)LuaAssert(fightlogic:getHeroByID(heroData.hid)==nil,string.format("人物唯一ID重复,此ID英雄已经存在%d",heroData.hid))
heroData.startPosition=startPosition heroData.standPosition=standPosition heroData.teamId=teamId heroData.record.teamId=teamId
heroData.type=g.modelConst.MT_ROLE local scale=460/720 if heroData.record then if heroData.record.is_scale then
scale=400/720 end end heroData.roleScale=scale local role=fightlogic.FightRole:new(heroData)if(not IS_SERVER)then
role:changeMotionArmatureSC()end fightlogic.roleArray[heroData.hid]=role if heroData.isMilitaryCounsellor then
fightlogic.militaryCounsellor[heroData.hid]=role end _FIGHTLOGIC.isReamDirty=true sendNotification(g.fightNote.FN_CREATEROLE,role)
role:setPosition(startPosition.x,startPosition.y)return role end
function Admission(self,fightlogic)fightlogic.AdmissionNum=1 fightlogic.AdmissionCompleteNum=0 for k,v in pairs(fightlogic.roleArray)do
fightlogic.AdmissionNum=fightlogic.AdmissionNum+1 end for k,v in pairs(fightlogic.roleArray)do local AdmissionFun=v.Admission
local teamAppearanceType=fightlogic.proxy._fightBaseData.appearance_type and fightlogic.proxy._fightBaseData.appearance_type[fightlogic.currentEnemyTeam-1]
if(teamAppearanceType and teamAppearanceType>1)then AdmissionFun=v.Admission2 end if(v.record.appear_delay)then
fightPerformWithDelay(function()AdmissionFun(v,function()fightlogic:AdmissionComplete(v)end,teamAppearanceType)
end,v.record.appear_delay/1000)else AdmissionFun(v,function()fightlogic:AdmissionComplete(v)end,teamAppearanceType)
end end fightlogic:AdmissionComplete(nil)end
function resetHeroPosition(self,fightlogic)for k,v in pairs(fightlogic.roleArray)do v:setVisible(false)
local teamAppearanceType=fightlogic.proxy._fightBaseData.appearance_type and fightlogic.proxy._fightBaseData.appearance_type[fightlogic.currentEnemyTeam-1]
if(teamAppearanceType and teamAppearanceType==0 and not v.isEnemy)then v:setPosition(v.standPosition.x,v.standPosition.y)
elseif(teamAppearanceType and teamAppearanceType>1)then if(v.isEnemy)then v:setPosition(v.startPosition.x,v.startPosition.y)
elseif(teamAppearanceType==2)then v:setPosition(v.standPosition.x,v.standPosition.y)end else if(v.record.appearance==0)then
v:setPosition(v.standPosition.x,v.standPosition.y)else v:setPosition(v.startPosition.x,v.startPosition.y)
end end end end function walkToEdgeOfbattle(self,fightlogic,teamAppearanceType)local num=0 local distance=win_w
if(teamAppearanceType==3)then distance=-568 end for k,v in pairs(fightlogic.roleArray)do num=num+1 v:walk(v.moveSpeed,fightPoint(distance+v:getPositionX(),v:getPositionY()),function()
v:stand()num=num-1 if(num==0)then fightlogic:goNextBattle()end end)if(teamAppearanceType==3)then v:setScaleX(1)
v:playArmature(g.fightConst.STAND_)end end end
function directPlayEffectSkill(self,fightlogic,skill,hero)self:fightLog("directPlayEffectSkill")local hurtNum=0
local effectReader=g.databaseManager.effectReader local hurtFunction=function(evType)hurtNum=hurtNum+1 self:fightLog("hurtEvent,hurtNum:",hurtNum)
if((skill.record.zoom_type or 0)==1 and hurtNum==1)then self:moveAcmeraAction(hero,skill,fightlogic,true)
end local DelayTime=skill.record.target_move[hurtNum]and skill.record.target_move[hurtNum][3]if(DelayTime)then
if(evType==1)then hero:sleepTime(DelayTime/30)else hero:sleepGlobalEffect(DelayTime/30)end end self:endAttck(fightlogic,skill,hurtNum)
end local typeArray={"EFFECT","PROCESS"}for type=1,#typeArray do local effectArray1=skill.record[typeArray[type]]
for j=1,#effectArray1 do local effectArray=effectArray1[j]for i=1,#effectArray do if(effectArray[i]~=0)then
local effectInfo=effectReader:getRowById(effectArray[i])if(type==1)then if(isAllowByEffectType(g.fightConst.effectType_effect)and not g.isLoadRes)then
hero:addEffect(effectInfo)end elseif(isAllowByEffectType(g.fightConst.effectType_process)and not g.isLoadRes)then
local num=effectInfo.reference==4 and#skill.skillData.arrReaction or 1 for i=1,num do local data={}local posData={effectInfo.reference,effectInfo.offset[1],effectInfo.offset[2]}
local position=self:getGlobalPostion(fightlogic,hero,posData,skill,i)data.isEnemy=hero.isEnemy data.position=position
data.effectData=effectInfo data.hero=hero if(skill.record.jump_time)then data.frameEventCb=function(key)
if key=="DOWN"or key=="UP"then sendNotification(g.fightNote.FN_MOVEBG,{skill.record,(key=="DOWN")})end
end end sendNotification(g.fightNote.FN_ADDGLOBALEFFECT,data)end end if(effectInfo.effect_tag)then local temp=function()
hero:setHurtFrameEventCallFunc(function(hurtArmature,effectName)hurtFunction(type)end,effectInfo.effect_tag,effectInfo.effect)
end self:fightLog("set effect_tag _mFile",effectInfo.effect_tag)if effectInfo.delay_play and effectInfo.delay_play>0 then
g.util:performWithDelay(hero,function()temp()end,effectInfo.delay_play/60)else temp()end end end end end
end for missileNum=1,#skill.record.missile_ids do hurtNum=hurtNum+1 self:fightLog("addBullet，hurtNum:",hurtNum)
g.ballisticManager.addBullet(skill,hurtNum,missileNum,hero)end end
function sentMotionSkill(self,fightlogic,skill)local hero=fightlogic:getHeroByID(skill.skillData.atk)if not hero then
Logger.showFatal("动作技能没有找到对应的英雄，ID是："..skill.skillData.atk)end if(g.fightConst.armatureAction[skill.record.motion_id])then
hero.isPlayAction=true hero.playActionOverFunc=function()hero.isPlayAction=false hero.playActionOverFunc=nil
g.buffManager.setBuffVisible(hero,true)FightTeamAttrManager:setTeamBuffVisible(hero,true)self:fightLog("playAction over")
if(fightlogic.isFreezeWorld)then self:unFreezeWorld(fightlogic,skill)end if(hero.WaitingFunc)then local func=hero.WaitingFunc
hero.WaitingFunc=nil func()else self:checkIsSkillNeedCompleteHurt(fightlogic)end end hero:setMovementEventCallFunc(hero.playActionOverFunc,1 ..g.fightConst.armatureAction[skill.record.motion_id])
end hero:stand()local attackPosition=self:getAttckPostion(fightlogic,skill,skill.record.fore_cast_move)
hero.attkMoveSpeed=skill.record.attack_speed or config.attack_speed local function moveToAttack()if skill.record.change_bg_type==1 then
sendNotification(g.fightNote.FN_MOVESECONDBG,{skill,true,hero})end if skill.record.anger_skill_role_show==1 then
sendNotification(g.fightNote.FN_ANGERSKILLROLECHANGE,{skill,true,hero})end local _cb=function()hero:stand()
if skill.record.change_bg_type==2 then sendNotification(g.fightNote.FN_MOVESECONDBG,{skill,true,hero})end
if hero.heroUnit:checkNH()then sendNotification(g.fightNote.FN_MOVESKILLBG,{skill.record,true,hero})end
if(skill.record.type~=1 and skill.record.type~=7)then hero:updataZOrder()else if skill.record.type==7 then
hero:updataZOrder()local targetArray=skill.skillData.arrReaction for i=1,#targetArray do local target=fightlogic:getHeroByID(targetArray[i].def)
if(target==hero)then hero:updataZOrder(g.fightConst.MAXZORDER)break end end else hero:updataZOrder(g.fightConst.MAXZORDER)
end end if(#skill.record.tps==0 and(skill.record.zoom_type or 0)<3)then self:moveAcmeraAction(hero,skill,fightlogic)
end if(skill.record.skill_begin_sound)then AudioEngine.playEffectByID(skill.record.skill_begin_sound)end
if(g.fightConst.armatureAction[skill.record.motion_id])then self:addSkillActionListener(fightlogic,skill,hero)
g.buffManager.setBuffVisible(hero,false)FightTeamAttrManager:setTeamBuffVisible(hero,false)hero:playArmature(g.fightConst.armatureAction[skill.record.motion_id])
else self:directPlayEffectSkill(fightlogic,skill,hero)end end if skill.record.jointskill_display and#skill.record.jointskill_display>0 then
hero:setPosition(ccp(attackPosition.x,attackPosition.y))_cb()else if skill.record.hunshi_display and hero.record.hunshi_lihui then
local centerPos=self:getGoastPosition()hero:walkAndPlayGoast(hero.attkMoveSpeed,centerPos,function()_cb()
hero:changeGoastEffectType(false)end,nil,nil,true,skill.record.ani_sound)else hero:walk(hero.attkMoveSpeed,attackPosition,function()
_cb()end,nil,nil,true)end end end if(skill.record.type==1 or skill.record.type==7)then self:freezeWorld(fightlogic,skill)
end if(skill.record.jointskill_display and#skill.record.jointskill_display>0)then local dataInfo={}
dataInfo.type=1 dataInfo.display_id=skill.record.jointskill_display dataInfo.hero=hero dataInfo.attackPosition=self:getAttckPostion(fightlogic,skill,{0,2,-50,2,66})
dataInfo.cb=function()moveToAttack()end sendNotification(g.fightNote.FN_JOINTSKILL,dataInfo)
sendNotification(g.fightNote.FN_MOVESKILLBG,{skill.record,false,hero})return end if(tonumber(skill.record.rage_pic_id)and tonumber(skill.record.rage_pic_id)>0 and(hero.isHero or hero.record.is_show_rage_pic)and isAllowByEffectType(g.fightConst.effectType_rage_pic)and not g.isLoadRes)then
local ragePicInfo=g.databaseManager.ragePicReader:getInfoById(skill.record.rage_pic_id)if ragePicInfo and ragePicInfo.pic_id then
local picInfo=g.databaseManager.pictureOffsetReader:getPictureInfoById(ragePicInfo.pic_id)local dataInfo={}
dataInfo.picInfo=picInfo dataInfo.ragePicInfo=ragePicInfo dataInfo.isEnemy=hero.isEnemy dataInfo.type=1
sendNotification(g.fightNote.FN_SKILLICONADD,dataInfo)for i=1,#ragePicInfo.rage_sound do AudioEngine.playEffectByID(ragePicInfo.rage_sound[i])
end fightPerformWithDelay(moveToAttack,ragePicInfo.play_time/1000)else moveToAttack()end else
moveToAttack()end end function moveAcmeraAction(self,hero,skill,fightlogic,isRecover,zoomNum)zoomNum=zoomNum or 1
local is_awake=skill.record.is_awake local awake_info if is_awake then awake_info={scale2=skill.record.zoom_scale_2,scale3=skill.record.zoom_scale_2}
end if(isRecover)then sendNotification(g.fightNote.FN_CAMERAADJUST,{awake=awake_info,recover=true,time=skill.record.zoom_delay[zoomNum][2]or 0})
return end if(not skill.record.zoom_type)then return end local scale=skill.record.zoom_scale[zoomNum]or 1
local x,y=0,0 local xType=skill.record.zoom_focus[zoomNum][1]local yType=skill.record.zoom_focus[zoomNum][3]
if(xType==0)then x=hero:getconvertPosition("mode_body",true).x end if(yType==0)then y=hero:getconvertPosition("mode_body",true).y
end local averageX,averageY=0,0 if(xType==1 or yType==1)then local num=#skill.skillData.arrReaction for i=1,num do
local index=skill.skillData.arrReaction[i].def local target=fightlogic:getHeroByID(index)averageY=averageY+target:getconvertPosition("mode_body",true).y
averageX=averageX+target:getconvertPosition("mode_body",true).x end averageX=averageX/num averageY=averageY/num
end if(xType==1)then x=averageX end if(yType==1)then y=averageY end if(xType==2)then x=568 end if(yType==2)then
y=320 end x=x+(skill.record.zoom_focus[zoomNum][2]or 0)y=y+(skill.record.zoom_focus[zoomNum][4]or 0)local diffWidth=math.abs(win_w*(scale-1)*0.5)
local diffHeight=math.abs(768*(scale-1)*0.5)local xdiff=x-568 local ydiff=y-320 local is_not_limit=skill.record["zoom_no_limit"]and skill.record["zoom_no_limit"]>0
if not is_not_limit then if(math.abs(xdiff)>diffWidth)then xdiff=xdiff>0 and diffWidth or-1*diffWidth end
if(math.abs(ydiff)>diffHeight)then ydiff=ydiff>0 and diffHeight or-1*diffHeight end else xdiff=(hero.isEnemy and-1 or 1)*xdiff
end if is_awake then sendNotification(g.fightNote.FN_CAMERAADJUST,{awake=awake_info,recover=false,x=(hero.isEnemy and-1 or 1)*xdiff/scale,y=(hero.isEnemy and-1 or 1)*ydiff/scale,scale=scale,time=skill.record.zoom_delay[zoomNum][1]or 0,easeType=skill.record.zoom_action_type})
else sendNotification(g.fightNote.FN_CAMERAADJUST,{recover=false,x=xdiff/scale,y=ydiff/scale,scale=scale,time=skill.record.zoom_delay[zoomNum][1]or 0,easeType=skill.record.zoom_action_type})
end end
end end,true)
_R("game/battle/fight/components/FightBg",function(...) module(...,seeall("lib.Class"),_PS)
config=g.databaseManager.battleConfigReader:getInfoById(1)
layer3=nil
layer1=nil
layer2=nil
BG_PATH="gameImage/sceneBg/"
WIDTH=g.config.fixSize.width
HEIGHT=g.config.fixSize.height
_B(_M,"createInstance",198)
function ctor(a,b)
a:setContentSize(CCSize(g.config.fixSize.width,g.config.fixSize.height))
a:ignoreAnchorPointForPosition(false)
a:setAnchorPoint(0.5,0.5)
a:setPosition(ccp(568,320))
a.bgNum=b or 0
end
function createLayers(a,b)
a.layer3=CCSprite:create(string.format("%s%s.jpg",BG_PATH,b.pic))
local c=WIDTH*0.5
local d=HEIGHT*0.5
local e=ccp(c,d)
if(#b.pic_location>0)then
e.x=e.x+b.pic_location[1]
e.y=e.y+b.pic_location[2]
end
a.layer3:setPosition(e)
for f=1,2 do
local h="layer_"..f
local i,j
a["layer"..f]=nil
if(b[h])then
if(b[h.."_type"]==1)then
local k=g.databaseManager.backgroundEffectReader:getRowById(b[h])
i=a:createBgEffect(k.name)
else
j=b[h]..".png"
i=CCSprite:create(BG_PATH..j)
end
e=ccp(c,d)
if(#b[h.."_location"]>0)then
e.x=e.x+b[h.."_location"][1]
e.y=e.y+b[h.."_location"][2]
end
i:setPosition(e)
i:setZOrder(f)
a["layer"..f]=i
end
end
if a.layer2 then
a:addChild(a.layer2)
end
end
function render(a,b)
a.bgData=b
a.bgNum=a.bgNum+1
a:removeAllChildrenWithCleanup(true)
if a.layer1 then
a.layer1:removeFromParentAndCleanup(true)
a.layer1=nil
end
if a.layer3 then
a.layer3:removeFromParentAndCleanup(true)
a.layer3=nil
end
a:createLayers(b)
local c={a.layer3,a.layer1,a.layer2}
if(isAllowByEffectType(g.fightConst.effectType_bg)and not g.isLoadRes)then
for d=1,3 do
local e="bg_effect_"..d
local f=b[e]
for h=1,#f do
if(b[e][h][1])then
local i=g.databaseManager.backgroundEffectReader:getRowById(b[e][h][1])
local j=a:createBgEffect(i.name)
j:setPosition(ccp(b[e][h][2],b[e][h][3]))
j:setZOrder(5)
c[d]:addChild(j)
end
end
end
end
if(b.scale)then
a:setScale(b.scale[1]or 1)
a:getParent():getParent():setScale(b.scale[2]or 1)
end
if(a.bgNum~=1)then
a:playBgMusic()
end
local k=Label:create()
k:setFontSize(2)
k:setText("1")
a:addChild(k)
k:setPosition(ccp(-500,-500))
local l=1
local m=CCRepeatForever:create(CCSequence:createWithTwoActions(CCCallFunc:create(function()
l=l+1
k:setText(l)
if(l>=5)then
k:removeFromParentAndCleanup(true)
end
end),CCDelayTime:create(1/60)))
k:runAction(m)
end
function playBgMusic(a)
if(a.bgData and a.bgData.music)then
AudioEngine.playMusicByID(a.bgData.music,true)
end
end
function createBgEffect(a,b)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="MagicEffect/"
local d=g.actionDisplayManager:getActionSprite(c)
d:play()
d:dispose()
return d
end
function moveInOut(a,b)
local c=g.config.fixSize.width/config.speed
local d=CCMoveBy:create(c,ccp(-g.config.fixSize.width,0))
local e=CCArray:create()
e:addObject(d)
if(b)then
e:addObject(CCCallFunc:create(function()
a:removeFromParentAndCleanup(true)
end))
end
a:runAction(CCSequence:create(e))
if a.layer1 then
a.layer1:runAction(CCSequence:create(e))
end
a.layer3:runAction(CCSequence:create(e))
end
function moveBg(a,b,c)
local d={layer_3=a.layer3,layer_1=a.layer1}
local e=45
local f=e
local g=b.fall_time
if(not c)then
f=-1*e
g=b.jump_time
end
local h=_FIGHTLOGIC.fightScene.mainlayer
local i=a.bgData
for j,k in pairs(d)do
local l
if j=="layer_3"then
l=c and 15 or-15
elseif j=="layer_1"then
l=c and 25 or-25
end
local m=CCMoveBy:create(g/60,ccp(0,l))
if(not c)then
m=CCEaseOut:create(m,2.5)
else
m=CCEaseIn:create(m,2.5)
end
k:runAction(m)
end
local n=f
h:runAction(CCEaseOut:create(CCMoveBy:create(g/60,ccp(0,n)),2.5))
if(_FIGHTLOGIC.fightScene.redHeroEffectNode and not tolua.isnull(_FIGHTLOGIC.fightScene.redHeroEffectNode))then
_FIGHTLOGIC.fightScene.redHeroEffectNode:runAction(CCEaseOut:create(CCMoveBy:create(g/60,ccp(0,-n)),2.5))
end
end
_B(_M,"moveLrBg",519) end)
_R("game/battle/fight/components/FightMenu",function()return function(...) module(...,seeall("lib.Class"),_PS)
FightMenu_fixer=require("fixer.FightMenu_fixer")
local win_w=g.config.fixSize.width
local win_h=g.config.fixSize.height
FightMenuView=require("game.battle.fight.components.FightMenuView")
FightPauseView=require("game.battle.fight.components.FightPauseView")
HeroFightSkillIcon=require("game.battle.fight.components.HeroFightSkillIcon")
BattleGuideManager=require("game.battle.battleGuide.BattleGuideManager")
FightProxy=require("game.battle.fight.FightProxy"):ins()
config=g.databaseManager.battleConfigReader:getInfoById(1)
ARMATURE_URL_SKILL_HEAD1="MagicEffect/touxiangkuang_down"
ARMATURE_URL_SKILL_HEAD2="MagicEffect/touxiangkuang_up"
ARMATURE_URL_SKILL_HEAD3="MagicEffect/touxiangkuang_up2"
ARMATURE_URL_SKILL_HEAD4="MagicEffect/nuqiCDtx"
ARMATURE_URL_BEGINFIGHT="MagicEffect/kaizhanTX"
ARMATURE_URL_BOSS="MagicEffect/yuanquanTX"
local imagePath="gameImage/fightImage/"
_B(_M,"createInstance",199)
function ctor(a)
FightMenu_fixer:addFun_pauseHandler(a,FightPauseView)
a.currentPower=0
a.isJump=FightProxy._fightBaseData.isJump
a.isRepot=FightProxy._fightData_record or false
a.isHidePauseBtn=FightProxy._fightBaseData.isHidePauseBtn or false
a.isShowBarrage=FightProxy._fightBaseData.isShowBarrage
a.isShowBarrageBtn=FightProxy._fightBaseData.isShowBarrageBtn
a.jumpConditionStr=FightProxy._fightBaseData.jumpConditionStr
a.jumpRound=FightProxy._fightBaseData.jumpRound
a.isJumpRound=FightProxy._fightBaseData.isJumpRound
a.isforceTimeScale1=FightProxy._fightBaseData.isforceTimeScale1
a.isTimeMachineAtt=FightProxy._fightBaseData.isTimeMachineAtt
g.assetManager:loadRes(ARMATURE_URL_BOSS)
g.assetManager:loadRes(ARMATURE_URL_BEGINFIGHT)
g.assetManager:loadRes(ARMATURE_URL_SKILL_HEAD1)
g.assetManager:loadRes(ARMATURE_URL_SKILL_HEAD2)
g.assetManager:loadRes(ARMATURE_URL_SKILL_HEAD3)
g.assetManager:loadRes(ARMATURE_URL_SKILL_HEAD4)
a:registerScriptHandler(function(b)
if b=="cleanup"then
a:destructor()
end
end)
a:addNotification()
end
function addNotification(a)
regNotification(g.fightNote.FN_SKILLICONADD,a.updataSkillNameIcon,a)
regNotification(g.fightNote.FN_FIGHTBEGIN,a.fightBegin,a)
regNotification(g.fightNote.FN_SHOWDEMAGERESOULT,a.showDemageResult,a)
regNotification(g.fightNote.FN_UPDATAHEROTAG,a.updataHeroTag,a)
regNotification(g.fightNote.FN_REFREHEROICON,a.addHeroIcon,a)
regNotification(g.fightNote.FN_REFREHESKILLPOWER,a.updataSkillPower,a)
regNotification(g.fightNote.FN_UNDATAROLEEFFECT,a.updataRoleEffect,a)
regNotification(g.fightNote.FN_BEGINCOOLDOWN,a.skillToCD,a)
regNotification(g.fightNote.FN_HERODEATH,a._heroDeath,a)
regNotification(g.fightNote.FN_HEROREVIVE,a._heroRevive,a)
regNotification(g.fightNote.FN_FORCEFIGHTTYPE,a.changeOperateType,a)
regNotification(g.fightNote.FN_ADJUSTBUTTONPOSITION,a.adjustButtonPosition,a)
regNotification(g.fightNote.FN_JUMP_ROUND,a.updateJumpRound,a)
regNotification(g.fightNote.FN_JOINTSKILL,a._jointSkill,a)
regNotification(g.fightNote.FN_TX_SKILL,a._addSkillTx,a)
regNotification(g.fightNote.FN_TX_SKILL_JINGTOU,a._skillTxJingtou,a)
regNotification(g.fightNote.FN_TX_SKILL_OUT,a._skillTxOut,a)
end
function rmNotification(a)
removeNotification(g.fightNote.FN_SKILLICONADD,a)
removeNotification(g.fightNote.FN_FIGHTBEGIN,a)
removeNotification(g.fightNote.FN_SHOWDEMAGERESOULT,a)
removeNotification(g.fightNote.FN_UPDATAHEROTAG,a)
removeNotification(g.fightNote.FN_REFREHEROICON,a)
removeNotification(g.fightNote.FN_REFREHESKILLPOWER,a)
removeNotification(g.fightNote.FN_UNDATAROLEEFFECT,a)
removeNotification(g.fightNote.FN_BEGINCOOLDOWN,a)
removeNotification(g.fightNote.FN_HERODEATH,a)
removeNotification(g.fightNote.FN_HEROREVIVE,a)
removeNotification(g.fightNote.FN_FORCEFIGHTTYPE,a)
removeNotification(g.fightNote.FN_ADJUSTBUTTONPOSITION,a)
removeNotification(g.fightNote.FN_JUMP_ROUND,a)
removeNotification(g.fightNote.FN_JOINTSKILL,a)
removeNotification(g.fightNote.FN_TX_SKILL,a)
removeNotification(g.fightNote.FN_TX_SKILL_JINGTOU,a)
removeNotification(g.fightNote.FN_TX_SKILL_OUT,a)
end
function adjustButtonPosition(a,b)
local c=b.data.id
local d=b.data.position
if(c==1)then
a.view.pauseBtn:setPosition(d)
g.util:adapterNodePosition(a.view.pauseBtn,true)
elseif(c==2)then
a.jumpConditionStr=nil
a.view.gotoEndBtn.lockIcon:setVisible(false)
elseif(c==3)then
a.view.autoBtn:setVisible(false)
elseif(c==4)then
a.view.numLabelBg:setPosition(d)
g.util:adapterNodePosition(a.view.numLabelBg,true)
elseif(c==5)then
a.view.battleLabel:setPosition(d)
g.util:adapterNodePosition(a.view.battleLabel,true)
elseif(c==6)then
a.view.barrageBtn:setPosition(d)
g.util:adapterNodePosition(a.view.barrageBtn,true)
end
end
function fightBegin(a,b)
a.view.fightBeginEffect:setVisible(true)
local c=CCDirector:sharedDirector():getScheduler():getTimeScale()
a.view.fightBeginEffect.motionArmature:getAnimation():setSpeedScale(1/c)
a.view.fightBeginEffect.playOver=b.data
a.view.fightBeginEffect:play()
AudioEngine.playEffectByID(1000006)
end
function showDemageResult(a,b)a.view:showDemageResolt(b.data[1],b.data[2])end
function registerTouchEvent(a,b,c)
b:addTouchEventListener(function(b,d)
if d==TOUCH_EVENT_ENDED and not tolua.isnull(a)then
c()
end
end)
end
function getTimeScale(a)
local b=1
if not a.isTimeMachineAtt then
if(g.mainData.userdata.level>=config.rate_2_level or g.mainData.userdata.vip>=config.rate_2_vip_level)then
b=2
end
if(g.mainData.userdata.level>=config.rate_3_level or g.mainData.userdata.vip>=config.rate_3_vip_level)then
b=3
end
if(g.mainData.userdata.level>=config.rate_4_level or(config.rate_4_dayueka==1 and g.mainData.monthCardData:getIsOpenBigCard()))then
b=4
end
else
if(g.mainData_TM.userdata.level>=config.rate_2_level)then
b=2
end
if(g.mainData_TM.userdata.level>=config.rate_3_level)then
b=3
end
if(g.mainData_TM.userdata.level>=config.rate_4_level)then
b=4
end
end
return b
end
function render(a,b)
a.view=FightMenuView:new()
a.view.isJump=a.isJump
a.view.isRepot=a.isRepot
a.view.isHidePauseBtn=a.isHidePauseBtn
a.view.jumpConditionStr=a.jumpConditionStr
a.view.jumpRound=a.jumpRound
a.view.isJumpRound=a.isJumpRound
a.view.isShowBarrage=a.isShowBarrage
a.view.isShowBarrageBtn=a.isShowBarrageBtn
a.view.isTimeMachineAtt=a.isTimeMachineAtt
a:addChild(a.view)
a.view:renderCommonComponents(_FIGHTLOGIC.stepDebugTag,a.isTimeMachineAtt)
a:renderOperateComponents()
a.view:setVisible(false)
if(_FIGHTLOGIC.stepDebugTag)then
a:registerTouchEvent(a.view.debugBtn,function()
FightUtils:stepDebug(_FIGHTLOGIC)
end)
a:registerTouchEvent(a.view.debugBtn2,function()
if(_FIGHTLOGIC.stepDebugTag)then
_FIGHTLOGIC.stepDebugTag=false
FightUtils:stepDebug(_FIGHTLOGIC)
else
_FIGHTLOGIC.stepDebugTag=true
end
end)
a:registerTouchEvent(a.view.debugBtn3,function()
if(_FIGHTLOGIC.stepDebugTag)then
g.moduleManager.open(g.panelNameConst.fightNumberPanel)
end
end)
end
if(a.is_before_login_fight)then
return
end
local c=config.timeScale
local d=g.mainData.userdata.uid..g.fightConst.FIGHTSPEEDSCALEKEY
local e=g.mainData.userdata.uid..g.fightConst.FIGHTSPEEDLEVELKEY
local f=CCUserDefault:sharedUserDefault():getIntegerForKey(d)
local h=CCUserDefault:sharedUserDefault():getIntegerForKey(e)
local i=a:getTimeScale()
i=i>#c and#c or i
if(f>i)then
f=1
end
f=f>0 and f or 1
if(h<i)then
if(config.is_speed_up==1)then
f=i
end
CCUserDefault:sharedUserDefault():setIntegerForKey(e,i)
end
local j=i<3 and string.format(lang("dzj_str_1"),config["rate_"..i+1 .."_level"],config["rate_"..i+1 .."_vip_level"],i+1)or""
if a.view.isTimeMachineAtt then
j=i<3 and string.format(lang("translate_4279"),config["rate_"..i+1 .."_level"],i+1)or""
end
local k=function(b)
if a.isforceTimeScale1==true then
g.alertSuspend:showAlert(lang("translate_3264"))
_FIGHTLOGIC:setTimeScale(1,1)
a.view.speedUpBtn:loadTextureNormal("gameImage/fightImage/speed".. 1 ..".png")
return
end
if(not b)then
f=f%i+1
if f==1 then
if i<3 then
g.alertSuspend:showAlert(j)
elseif i==3 then
local e=string.format(lang("translate_2362"),config["rate_"..i+1 .."_level"],6)
if a.view.isTimeMachineAtt then
e=string.format(lang("translate_4280"),config["rate_"..i+1 .."_level"],6)
end
g.alertSuspend:showAlert(e)
end
end
end
local h=c[f]
local k=g.databaseManager.currentConfigReader:getQuickenMultipleMax()
local l=(k-1)/g.databaseManager.currentConfigReader:getQuickenGearNum()
local m=g.localDataManager:getNumber(g.pid..g.noteConst.NOTE_TIME_SCALE)or 0
m=m<=0 and(1+l)or m
_FIGHTLOGIC.speed=h
local n=CCUserDefault:sharedUserDefault():getBoolForKey(g.pid..g.noteConst.NOTE_QUICK_OPEN)
_FIGHTLOGIC:setTimeScale(h)
CCUserDefault:sharedUserDefault():setIntegerForKey(d,f)
CCUserDefault:sharedUserDefault():flush()
a.view.speedUpBtn:loadTextureNormal("gameImage/fightImage/speed"..f..".png")
end
a:registerTouchEvent(a.view.speedUpBtn,k)
k(true)
a:registerTouchEvent(a.view.gotoEndBtn,function()
if(a.jumpConditionStr)then
if not a.isJumpRound then
g.alertSuspend:showAlert(a.jumpConditionStr)
return
end
end
AudioEngine.playEffectByID(2)
a:gotoEndEvent()
end)
if not FightProxy._fight_ui_visible then
a.view.gotoEndBtn:setVisible(false)
a.view.speedUpBtn:setVisible(false)
a.view.numLabelBg:setVisible(false)
a.view.battleLabel:setVisible(false)
end
end
function gotoEndEvent(a)
if(not _FIGHTLOGIC or _FIGHTLOGIC.allfight_over or not _FIGHTLOGIC.currentEnemyTeam or _FIGHTLOGIC.currentEnemyTeam<1 or not _FIGHTLOGIC.roleArray or not next(_FIGHTLOGIC.roleArray))then
return
end
a.view.gotoEndBtn:setVisible(false)
a.view.fightBeginEffect:setVisible(false)
_FIGHTLOGIC:directToEnd()
sendNotification(g.fightNote.FN_JUMPFIGHT,nil)
end
function updateJumpRound(a)
a.isJumpRound=FightProxy._fightBaseData.isJumpRound
a.view.isJumpRound=a.isJumpRound
end
function undataHeroHead(a,b)
if(not b and a.skillBtnArray)then
for c,d in pairs(a.skillBtnArray)do
d:resetPower()
end
elseif(a.skillBtnArray and a.skillBtnArray[b.id])then
if(b.type==1)then
a.skillBtnArray[b.id]:resetHp()
elseif(b.type==3)then
a.skillBtnArray[b.id]:resetGoldPower()
elseif(b.type==4)then
a.skillBtnArray[b.id]:resetGildedEnergy()
else
a.skillBtnArray[b.id]:resetPower()
end
end
end
function _heroDeath(a,b)local c=b.data.hid a.skillBtnArray[c]:setDeath()end
function _heroRevive(a,b)local c=b.data.hid a.skillBtnArray[c]:revive()end
function updataSkillPower(a,b)local c=b.data a:undataHeroHead(c)end
function openFire(a,b)
if(IS_SERVER or a.operateType==1 or a.isRepot or _FIGHTLOGIC.fight_over or not a.heroInFoTable[b])then
return
end
local c=a.heroInFoTable[b]
local d=c.realAngry_atk
local e=_FIGHTLOGIC:checkBuffStates(c,c.realAngry_atk)
if(c.numOfAngerSkill<=0)then
g.alertSuspend:showAlert(lang("dzj_str_2"))
return
end
if(c.fightState==g.fightConst.FST_DEATH or c.isCD or c.isWaiting or not e)then
return
end
if(c.SkillPower>=100)then
AudioEngine.playEffectByID(1000005)
FightUtils:fightLog("user click fireButton",c.hid)
FightUtils:fightTagLog("L1",c.hid)
_FIGHTLOGIC:addAngrySkillToQueue(c)
end
end
function renderOperateComponents(a)
a.view:renderOperateComponents()
if(a.is_before_login_fight)then
return
end
if(a.isShowBarrage or a.isShowBarrageBtn)then
a:registerTouchEvent(a.view.barrageBtn,function()
AudioEngine.playEffectByID(2)
g.moduleManager.open(g.panelNameConst.barragePanel)
end)
end
a:registerTouchEvent(a.view.pauseBtn,function()
if(not _FIGHTLOGIC or _FIGHTLOGIC.allfight_over)then
return
end
AudioEngine.playEffectByID(2)
local a=CCDirector:sharedDirector():getRunningScene()
local b=CCDirector:sharedDirector():getRunningScene():getContentSize()
sendNotification(g.noteConst.TOP_VIEW_VISIBLE)
local c=g.util:screenShot(a,b.width,b.height)
c:setColor(ccc3(200,200,200))
local d=CCScene:create()
d:setPosition(CCDirector:sharedDirector():getRunningScene():getPosition())
local e=FightPauseView:new(c)
d:addChild(e)
CCDirector:sharedDirector():pushScene(d)
end)
local b=g.mainData.userdata.uid..g.fightConst.FIGHTAUTOEKEY
local c=CCUserDefault:sharedUserDefault():getBoolForKey(b)
local d=nil
local e=function()
if((a.operateType or 0)>0)then
return
end
if(d)then
d()
return
end
if(_FIGHTLOGIC.autoAttack)then
_FIGHTLOGIC.autoAttack=false
a.view.autoBtn:setTitleFontSize(28)
a.view.autoBtn:disableTitleStroke(true)
a.view.autoBtn:setTitleColor(ccc3(0xec,0xd7,0xb7))
a.view.autoBtn:loadTextureNormal(imagePath.."autoBtn_close.png")
else
_FIGHTLOGIC.autoAttack=true
a.view.autoBtn:setTitleFontSize(28)
a.view.autoBtn:setTitleColor(ccc3(0xff,0xff,0xff))
a.view.autoBtn:enableTitleStroke(ccc3(0x1b,0x55,0x00),2,true);
a.view.autoBtn:loadTextureNormal(imagePath.."autoBtn_open.png")
end
CCUserDefault:sharedUserDefault():setBoolForKey(b,_FIGHTLOGIC.autoAttack)
CCUserDefault:sharedUserDefault():flush()
end
a:registerTouchEvent(a.view.autoBtn,function()AudioEngine.playEffectByID(2)e()end)
if(not c and(a.operateType or 0)<=0)then
_FIGHTLOGIC.autoAttack=true
end
e()
if(config.auto_battle_lv>g.mainData.userdata.level)then
g.util:shader(a.view.autoBtn,1,true)
_FIGHTLOGIC.autoAttack=false
if FightProxy._fight_ui_visible then
a.view.autoBtn.lockIcon:setVisible(true)
end
d=function()
local a=string.format(lang("dzj_str_3"),config.auto_battle_lv)
g.alertSuspend:showAlert(a)
end
end
end
function transitionAction(a,b,c,d)
b:stopAllActions()
local e=CCArray:create()
local f=CCMoveBy:create(c,ccp(g.config.fixSize.width,0))
f=CCEaseElasticOut:create(f,0.5)
e:addObject(f)
e:addObject(CCCallFunc:create(d))
f=CCSequence:create(e)
b:runAction(f)
end
function heroIconMoveDownOrUp(a,b)local c=b>1 and true or false a:setVisible(c)end
function addHeroIcon(a,b)
a.view:setVisible(true)
if(b.data.moveByType)then
a:heroIconMoveDownOrUp(b.data.moveByType)
return
end
local c=1
a.heroInFoTable={}
for d,e in pairs(b.data.team)do
if not e.isMilitaryCounsellor then
table.insert(a.heroInFoTable,e)
end
end
table.sort(a.heroInFoTable,function(a,b)
if(a.record.arrange_priority==b.record.arrange_priority)then
return a.position>b.position
end
return a.record.arrange_priority<b.record.arrange_priority
end)
for f,h in pairs(a.skillBtnArray or{})do
h:setTouchEnabled(false)
if(b.data.callback)then
a:transitionAction(h,c,function()h:removeFromParentAndCleanup(true)end)
else
h:removeFromParentAndCleanup(true)
end
end
a.skillBtnArray={}
HeroFightSkillIcon.clearStaticStencil()
if(not a.heroIconNode)then
a.heroIconNode=Layout:create()
a:addChild(a.heroIconNode)
a.heroIconNodeBg=g.util:createScale9Sprite("gameImage/fightImage/heroIconbg.png",26,20,2,2,1,1)
a.heroIconNodeBg:setPosition(ccp(win_w*0.5,0))
a.heroIconNodeBg:setAnchorPoint(0.5,0)
a.heroIconNode:addNode(a.heroIconNodeBg)
g.util:adapterNodePosition(a.heroIconNodeBg,false)
if not FightProxy._fight_ui_visible then
a.heroIconNode:setVisible(false)
end
end
a.heroIconNodeBg:setContentSize(CCSizeMake(#a.heroInFoTable*120,140))
for i=#a.heroInFoTable,1,-1 do
local j=HeroFightSkillIcon:new()
local k=a.heroInFoTable[i]
j:setTouchEnabled(true)
a:registerTouchEvent(j,function()
if not a._isPauseKillTouch_guide then
if a._guideLockHeadIndex then
if a._guideLockHeadIndex==i then
a:openFire(i)
if a._battleGuideManager then
a._isPauseKillTouch_guide=true
a._battleGuideManager:nextStep()
end
end
else
a:openFire(i)
end
end
end)
local l=0.1
local m=g.config.fixSize.width*(0.5-l*0.5-l*0.5*#a.heroInFoTable+l*i)
j:setPosition(ccp(m,80))
g.util:adapterNodePosition(j,false)
j:resetData(k,i)
if a._battleGuideManager then
j:initGuide()
end
if a._normalLeadGuide and _FIGHTLOGIC.currentEnemyTeam==1 and i==2 then
j:initGuideFrame()
end
a.skillBtnArray[k.hid]=j
if not FightProxy._fight_ui_visible then
j:setVisible(false)
end
a.heroIconNode:addChild(j)
end
if(b.data.callback and a.heroIconNode)then
a.heroIconNode:setPosition(ccp(-g.config.fixSize.width,0))
a:transitionAction(a.heroIconNode,c,b.data.callback)
end
end
function updataRoleEffect(a,b)
local c=b.data
if(a.skillBtnArray[c.hid])then
a.skillBtnArray[c.hid]:showDelayArmature()
end
end
function skillToCD(a,b)
local c=b.data
local d=a.skillBtnArray[c[1]]
if(d)then
d:skillToCD()
end
end
function getStencil(a,b)
a.StencilSp=a.StencilSp or g.util:screenShot(b,b:getContentSize().width,b:getContentSize().height)
local c=CCProgressTimer:create(a.StencilSp)
c:setType(kCCProgressTimerTypeRadial)
c:setMidpoint(ccp(0.5,0.5))
c:setBarChangeRate(ccp(1,0))
c:setPercentage(0)
c:setScaleX(-1)
return c
end
function undataBalletLabel(a,b)
if(b.string)then
a.view.numLabel:setText(b.string)
end
if(b.string2)then
a.view.battleLabel:setText(b.string2)
end
end
function updateSoulStoneNum(a,b)
a.view.numSoul1:setText(b[1].soul_stone_power)
a.view.numSoul2:setText(b[2].soul_stone_power)
end
function updateSoulJadeNum(a,b)
a.view.numSoulJade1:setText(b[1].soulJadeQi)
a.view.numSoulJade2:setText(b[2].soulJadeQi)
end
function undataGotoEndBtnVisible(a,b)
a.view.gotoEndBtn:setVisible(b)
if not FightProxy._fight_ui_visible then
a.view.gotoEndBtn:setVisible(false)
end
end
function updataSkillNameIcon(a,b)local c=b.data a.view:addSkillName(c)end
function updataHeroTag(a,b)
for c,d in pairs(a.skillBtnArray or{})do
if(d)then
d:hideSkillArmature()
d:hideDelayArmature()
d:hideDelayArmature2()
end
end
end
function changeOperateType(a,b)
if(a.is_before_login_fight)then
return
end
local c=b.data.type
if(c==0)then
a.operateType=0
if(config.auto_battle_lv<=g.mainData.userdata.level)then
a.view.autoBtn.lockIcon:setVisible(false)
end
a.view.autoBtn:setTouchEnabled(true)
if(_FIGHTLOGIC.autoAttack)then
a.view.autoBtn:loadTextureNormal(imagePath.."autoBtn_open.png")
else
a.view.autoBtn:loadTextureNormal(imagePath.."autoBtn_close.png")
end
elseif(c==1)then
a.operateType=1
_FIGHTLOGIC.autoAttack=true
a.view.autoBtn:loadTextureNormal(imagePath.."autoBtn_open.png")
if FightProxy._fight_ui_visible then
a.view.autoBtn.lockIcon:setVisible(true)
end
a.view.autoBtn:setTouchEnabled(false)
elseif(c==2)then
a.operateType=2
_FIGHTLOGIC.autoAttack=false
a.view.autoBtn:loadTextureNormal(imagePath.."autoBtn_close.png")
if FightProxy._fight_ui_visible then
a.view.autoBtn.lockIcon:setVisible(true)
end
a.view.autoBtn:setTouchEnabled(false)
end
end
function destructor(a)a:rmNotification()end
function initGuide(a,b)
a._battleGuideManager=b
if a._battleGuideManager then
a.view.pauseBtn:setVisible(false)
a.view.autoBtn:setVisible(false)
a.view.speedUpBtn:setVisible(false)
a._battleGuideManager:regFightMenu(a)
a._isPauseKillTouch_guide=true
end
end
function setFirstPreySpiritFight(a)a.view.pauseBtn:setVisible(false)end
function initGuideCopyStatus(a)a.view.pauseBtn:setVisible(false)end
function guideProcess(a)
if not a._battleGuideManager then return end
local b=a._battleGuideManager:getSubStep()
if b==1 then
for c,d in ipairs(a.heroInFoTable)do
local e=a.skillBtnArray[d.hid]
e:guideReady(false)
end
for f,h in ipairs(a._battleGuideManager:getHeadIndexArr())do
local i=a.heroInFoTable[h]
local j=a.skillBtnArray[i.hid]
j:guideReady(true)
end
end
local k=a._battleGuideManager:getHeadIndex()
local l=a._battleGuideManager:getDialogId()
local m=a.heroInFoTable[k]
local n=a.skillBtnArray[m.hid]
n:guideReady(true)
if l then g.guideUIManager:showGuideDialog(l,1)end
local o,p=n:getPosition()
local q=n:getSize()
local r=n:getParent():convertToWorldSpace(ccp(o,p))
r=g.util:adapterPosition(r,false)
g.guideUIManager:lockScreen(r,q.width/2,q.height/2)
g.guideUIManager:showGuideFrame(r,q.width/2,q.height/2)
a._isPauseKillTouch_guide=false
a._guideLockHeadIndex=k
end
function guideEnd(a)a._battleGuideManager=nil a._isPauseKillTouch_guide=false end
function initNormalLeadGuide(a)a._normalLeadGuide=true end
function _jointSkill(a,b)
if a.view then
a.view:addJointSkillShow(b.data)
end
end
function _addSkillTx(a,b)
if a.view then
a.view:addSkillTx(b.data)
end
end
function _skillTxJingtou(a,b)
if a.view then
a.view:moveSkillTxJingtou(b.data)
end
end
function _skillTxOut(a)
if a.view then
a.view:skillTxOut()
end
end
function undateOverTime(a,b)
a.view.numLabel:setVisible(false)
a.view.battleLabel:setVisible(false)
a.view.numLabelBg:setVisible(false)
a.view.overTimeLabel:setVisible(true)
a._overTimeNum=b
a._overTimerId=g.timerManager:addTimer(1,function()
if a and a._overTimeLblChangeFunc then
a:_overTimeLblChangeFunc()
end
end,function()
if a and a._overTimeLblComplete then
a:_overTimeLblComplete()
end
end,a._overTimeNum,nil,a)
a.view.overTimeLabel:setText(a._overTimeNum)
end
function _overTimeLblChangeFunc(a)
a._overTimeNum=a._overTimeNum-1
if a._overTimeNum>=0 then
a.view.overTimeLabel:setText(a._overTimeNum)
end
end
function _overTimeLblComplete(a)a:clearOverTimer()a:gotoEndEvent()end
function clearOverTimer(a)
if a._overTimerId then
g.timerManager:removeTimer(a._overTimerId)
a._overTimerId=nil
end
end
function updatePlayerName(a,b)
a.view.nameLabelBg1:setVisible(true)
a.view.nameLabelBg2:setVisible(true)
a.view.nameLabel1:setText(b["playerName1"])
a.view.nameLabel2:setText(b["playerName2"])
local c=ccc3(0x2f,0xf1,0x35)
local d=ccc3(0xff,0x1e,0x1e)
local e,f=nil,nil
if b["oneSelf"]then
e=c
f=d
else
e=d
f=c
end
a.view.nameLabel1:setColor(e)
a.view.nameLabel2:setColor(f)
end end end,true)
_R("game/battle/fight/components/FightMenuView",function()return function(...) module(...,seeall("lib.Class"),_PS)
numberLabel=_RU"BaseNumberImage"
FrameRate=60
SCALE_CONST=4
local win_w=g.config.fixSize.width
local win_h=g.config.fixSize.height
local imagePath="gameImage/fightImage/"
_B(_M,"createInstance",199)
function renderCommonComponents(a,b,c)
if(b)then
a.debugBtn=require("ui.Button"):new{
bgs={imagePath.."nextStep.png",imagePath.."nextStep.png"},
title=lang("translate_809")}
a.debugBtn:setAnchorPoint(ccp(1,1))
a.debugBtn:setPosition(ccp(win_w*0.7,win_h*0.95))
a:addChild(a.debugBtn)
g.util:adapterNodePosition(a.debugBtn,true)
a.debugBtn2=require("ui.Button"):new{
bgs={imagePath.."pause.png",imagePath.."pause.png"},
title=lang("translate_810")}
a.debugBtn2:setAnchorPoint(ccp(1,1))
a.debugBtn2:setPosition(ccp(win_w*0.7,win_h*0.85))
a:addChild(a.debugBtn2)
g.util:adapterNodePosition(a.debugBtn2,true)
a.debugBtn3=require("ui.Button"):new{
bgs={imagePath.."rage_cover.png",imagePath.."rage_cover.png"},
title=lang("translate_2709")}
a.debugBtn3:setAnchorPoint(ccp(0,1))
a.debugBtn3:setPosition(ccp(win_w*0.8,win_h*0.95))
a:addChild(a.debugBtn3)
g.util:adapterNodePosition(a.debugBtn3,true)
end
local d=0
local e=0
a.debugBtn0=require("ui.Button"):new{
bgs={imagePath.."nextStep.png",imagePath.."nextStep.png"},
title=lang("translate_809"),
onClick=function()
d=(d or 0)+1
d=(d==8 and e==1)and sendNotification(g.noteConst.NOTE_SOURCE_COMPLETE)or d
end}
a.debugBtn0:setPosition(ccp(win_w*0.5,win_h-33))
a:addChild(a.debugBtn0)
g.util:adapterNodePosition(a.debugBtn0,true)
a.debugBtn00=require("ui.Button"):new{
bgs={imagePath.."nextStep.png",imagePath.."nextStep.png"},
title=lang("translate_809"),
onClick=function()
e=e+1
e=(d==8 and e==1)and sendNotification(g.noteConst.NOTE_SOURCE_COMPLETE)or e
end}
a.debugBtn00:setPosition(ccp(150,win_h-33))
a:addChild(a.debugBtn00)
g.util:adapterNodePosition(a.debugBtn00,true)
a.debugBtn00:setOpacity(0)
a.debugBtn0:setOpacity(0)
a.speedUpBtn=require("ui.Button"):new{
bgs={},
}
a.speedUpBtn:setPosition(ccp(70,50))
a:addChild(a.speedUpBtn)
g.util:adapterNodePosition(a.speedUpBtn,false)
a.gotoEndBtn=require("ui.Button"):new{
bgs={imagePath.."autoBtn_close.png",imagePath.."autoBtn_open.png"},
title=lang("ui_2840"),
}
a.gotoEndBtn:setTitleFontSize(28)
a.gotoEndBtn:setTitleColor(ccc3(0xff,0xff,0xff))
a.gotoEndBtn:enableTitleStroke(ccc3(0x1b,0x55,0x00),2,true);
a.gotoEndBtn:setPosition(ccp(a.isRepot and win_w-100 or win_w-60,50))
a:addChild(a.gotoEndBtn)
a.gotoEndBtn.lockIcon=CCSprite:create("publicSource/icon/public_icon_lock2.png")
a.gotoEndBtn:addNode(a.gotoEndBtn.lockIcon)
if(not a.jumpConditionStr)then
a.gotoEndBtn.lockIcon:setVisible(false)
end
if a.jumpRound then
a.gotoEndBtn.lockIcon:setVisible(false)
end
if(not a.isJump)then
a.gotoEndBtn:setVisible(false)
end
g.util:adapterNodePosition(a.gotoEndBtn,false)
local f=CCSprite:create("publicSource/icon/public_icon_hunli.png")
f:setPosition(ccp(win_w*0.5-205,win_h-33))
f:setAnchorPoint(ccp(0,0.5))
f:setZOrder(2)
g.util:adapterNodePosition(f,true)
a:addNode(f)
local h=CCSprite:create("publicSource/icon/public_icon_hunli.png")
h:setPosition(ccp(win_w*0.5+55,win_h-33))
h:setAnchorPoint(ccp(0,0.5))
h:setZOrder(2)
g.util:adapterNodePosition(h,true)
a:addNode(h)
local i=Label:create()
i:setFontSize(18)
i:setText(lang("translate_3826"))
i:setColor(ccc3(74,234,244))
i:setPosition(ccp(win_w*0.5-145,win_h-33))
i:setAnchorPoint(ccp(0.5,0.5))
g.util:adapterNodePosition(i,true)
a:addChild(i)
a.numSoul1=Label:create()
a.numSoul1:setFontSize(18)
a.numSoul1:setText(0)
a.numSoul1:setColor(ccc3(74,234,244))
a.numSoul1:setPosition(ccp(win_w*0.5-114,win_h-33))
a.numSoul1:setAnchorPoint(ccp(0,0.5))
g.util:adapterNodePosition(a.numSoul1,true)
a:addChild(a.numSoul1)
local j=Label:create()
j:setFontSize(18)
j:setText(lang("translate_3826"))
j:setColor(ccc3(220,157,102))
j:setPosition(ccp(win_w*0.5+115,win_h-33))
j:setAnchorPoint(ccp(0.5,0.5))
g.util:adapterNodePosition(j,true)
a:addChild(j)
a.numSoul2=Label:create()
a.numSoul2:setFontSize(18)
a.numSoul2:setText(0)
a.numSoul2:setColor(ccc3(220,157,102))
a.numSoul2:setPosition(ccp(win_w*0.5+147,win_h-33))
a.numSoul2:setAnchorPoint(ccp(0,0.5))
g.util:adapterNodePosition(a.numSoul2,true)
a:addChild(a.numSoul2)
local k=CCSprite:create("publicSource/icon/public_icon_hunli.png")
k:setPosition(ccp(win_w*0.5-355,win_h-33))
k:setAnchorPoint(ccp(0,0.5))
k:setZOrder(2)
g.util:adapterNodePosition(k,true)
a:addNode(k)
local l=CCSprite:create("publicSource/icon/public_icon_hunli.png")
l:setPosition(ccp(win_w*0.5+205,win_h-33))
l:setAnchorPoint(ccp(0,0.5))
l:setZOrder(2)
g.util:adapterNodePosition(l,true)
a:addNode(l)
local m=Label:create()
m:setFontSize(18)
m:setText(lang("translate_4152"))
m:setColor(ccc3(74,234,244))
m:setPosition(ccp(win_w*0.5-295,win_h-33))
m:setAnchorPoint(ccp(0.5,0.5))
g.util:adapterNodePosition(m,true)
a:addChild(m)
a.numSoulJade1=Label:create()
a.numSoulJade1:setFontSize(18)
a.numSoulJade1:setText(0)
a.numSoulJade1:setColor(ccc3(74,234,244))
a.numSoulJade1:setPosition(ccp(win_w*0.5-262,win_h-33))
a.numSoulJade1:setAnchorPoint(ccp(0,0.5))
g.util:adapterNodePosition(a.numSoulJade1,true)
a:addChild(a.numSoulJade1)
local n=Label:create()
n:setFontSize(18)
n:setText(lang("translate_4152"))
n:setColor(ccc3(220,157,102))
n:setPosition(ccp(win_w*0.5+255,win_h-33))
n:setAnchorPoint(ccp(0.5,0.5))
g.util:adapterNodePosition(n,true)
a:addChild(n)
a.numSoulJade2=Label:create()
a.numSoulJade2:setFontSize(18)
a.numSoulJade2:setText(0)
a.numSoulJade2:setColor(ccc3(220,157,102))
a.numSoulJade2:setPosition(ccp(win_w*0.5+288,win_h-33))
a.numSoulJade2:setAnchorPoint(ccp(0,0.5))
g.util:adapterNodePosition(a.numSoulJade2,true)
a:addChild(a.numSoulJade2)
if c then
f:setVisible(false)
h:setVisible(false)
i:setVisible(false)
j:setVisible(false)
a.numSoul1:setVisible(false)
a.numSoul2:setVisible(false)
k:setVisible(false)
l:setVisible(false)
m:setVisible(false)
n:setVisible(false)
a.numSoulJade1:setVisible(false)
a.numSoulJade2:setVisible(false)
end
local o=g.util:createScale9Sprite(imagePath.."roundbg.png",42,16,2,1,1,1)
o:setOpacity(255*0.8)
o:setContentSize(CCSizeMake(150,50))
o:setPosition(ccp(150,win_h-33))
g.util:adapterNodePosition(o,true)
a:addNode(o)
local p=o:getContentSize()
local q=10
local r=CCSprite:create(imagePath.."battle_count.png")
r:setPosition(ccp(20,p.height*0.5))
r:setAnchorPoint(ccp(0,0.5))
r:setZOrder(2)
o:addChild(r)
a.numLabel=Label:create()
a.numLabel:setFontSize(26)
a.numLabel:setText(q.."/10")
a.numLabel:setColor(ccc3(255,255,255))
g.util.addLabelStroke(a.numLabel,ccc3(0x5c,0x33,0x20),2)
a.numLabel:setPosition(ccp(100,p.height*0.5))
a.numLabel:setAnchorPoint(ccp(0.5,0.5))
o:addChild(a.numLabel)
a.numLabelBg=o
a.battleLabel=numberLabel:new("huihe")
a.battleLabel:setText("")
a.battleLabel:setPosition(ccp(win_w*0.5,win_h-33))
a.battleLabel:setAnchorPoint(ccp(0.5,0.5))
a.battleLabel:setZOrder(2)
a:addChild(a.battleLabel)
g.util:adapterNodePosition(a.battleLabel,true)
local s={}
s.type=g.modelConst.MT_NORMALEFFECT
s.motion_id="kaizhanTX"
local t=g.actionDisplayManager:creatActionSprite(s)
t:setCallBack(function()
t:setVisible(false)
t.playOver()
end)
a.fightBeginEffect=t
t:setVisible(false)
t:setPosition(ccp(568,320))
a:addNode(t)
a.overTimeLabel=numberLabel:new("nuqitisheng")
a.overTimeLabel:setText("")
a.overTimeLabel:setPosition(ccp(win_w*0.5,win_h-33))
a.overTimeLabel:setAnchorPoint(ccp(0.5,0.5))
a.overTimeLabel:setZOrder(2)
a.overTimeLabel:setVisible(false)
a:addChild(a.overTimeLabel)
g.util:adapterNodePosition(a.overTimeLabel,true)
a.nameLabelBg1=g.util:createScale9Sprite(imagePath.."roundbg.png",42,16,2,1,1,1)
a.nameLabelBg1:setOpacity(255*0.8)
a.nameLabelBg1:setContentSize(CCSizeMake(200,50))
a.nameLabelBg1:setPosition(ccp(win_w/2-150,win_h-33))
a.nameLabelBg1:setVisible(false)
g.util:adapterNodePosition(a.nameLabelBg1,true)
a:addNode(a.nameLabelBg1)
a.nameLabelBg2=g.util:createScale9Sprite(imagePath.."roundbg.png",42,16,2,1,1,1)
a.nameLabelBg2:setOpacity(255*0.8)
a.nameLabelBg2:setContentSize(CCSizeMake(200,50))
a.nameLabelBg2:setPosition(ccp(win_w/2+150,win_h-33))
a.nameLabelBg2:setVisible(false)
g.util:adapterNodePosition(a.nameLabelBg2,true)
a:addNode(a.nameLabelBg2)
a.nameLabel1=Label:create()
a.nameLabel1:setFontSize(26)
a.nameLabel1:setText("")
g.util.addLabelStroke(a.nameLabel1,ccc3(0,0,0),2)
a.nameLabel1:setPosition(ccp(100,p.height*0.5))
a.nameLabel1:setAnchorPoint(ccp(0.5,0.5))
a.nameLabelBg1:addChild(a.nameLabel1)
a.nameLabel2=Label:create()
a.nameLabel2:setFontSize(26)
a.nameLabel2:setText("")
g.util.addLabelStroke(a.nameLabel2,ccc3(0,0,0),2)
a.nameLabel2:setPosition(ccp(100,p.height*0.5))
a.nameLabel2:setAnchorPoint(ccp(0.5,0.5))
a.nameLabelBg2:addChild(a.nameLabel2)
end
function showDemageResolt(a,b,c)
a.hurtNumTag=a.hurtNumTag or 1
if(a.hurtNumTag==c)then
return
end
a.hurtNumTag=c
if(not a.demageResultLabel)then
a.demageResultLabel=numberLabel:new(g.numberImageConst.BATTLE_BIG_TYPE)
a.demageResultLabel:setText(0)
a.demageResultLabel:setPosition(ccp(win_w*0.5,win_h*0.5-150))
a.demageResultLabel:setAnchorPoint(ccp(0,0.5))
a.demageResultIcon=CCSprite:createWithSpriteFrameName("baojitotal.png")
a.demageResultIcon:setPosition(ccp(win_w*0.5,win_h*0.5-150))
a.demageResultIcon:setAnchorPoint(ccp(1,0.5))
a:addNode(a.demageResultIcon)
a:addChild(a.demageResultLabel)
local d=CCSprite:create(imagePath.."totaldamage_bg.png")
local e=a.demageResultIcon:getContentSize()
d:setPosition(ccp(e.width*1.6,e.height*0.5))
d:setZOrder(-1)
a.demageResultIcon:addChild(d)
end
a.demageResultLabel:setText(-1*b)
a.demageResultLabel:stopAllActions()
a.demageResultLabel:setVisible(true)
a.demageResultIcon:setVisible(true)
a.demageResultLabel:setScale(0.5)
local f=CCArray:create()
f:addObject(CCScaleTo:create(0.2,1.5,1.5))
f:addObject(CCScaleTo:create(0.1,1,1))
f:addObject(CCDelayTime:create(0.8))
f:addObject(CCCallFuncN:create(function()
a.demageResultLabel:setVisible(false)
a.demageResultIcon:setVisible(false)
end))
a.demageResultLabel:runAction(CCSequence:create(f))
end
function renderOperateComponents(a)
a.pauseBtn=require("ui.Button"):new{
bgs={imagePath.."pause.png",""}
}
a.pauseBtn:setPosition(ccp(35,win_h-33))
a:addChild(a.pauseBtn)
g.util:adapterNodePosition(a.pauseBtn,true)
a.autoBtn=require("ui.Button"):new{
bgs={imagePath.."autoBtn_open.png",""},
title=lang("translate_812")
}
a.autoBtn:setPosition(ccp(a.isJump and win_w-150 or win_w-100,50))
a:addChild(a.autoBtn)
g.util:adapterNodePosition(a.autoBtn,false)
a.autoBtn.lockIcon=CCSprite:create("publicSource/icon/public_icon_lock2.png")
a.autoBtn:addNode(a.autoBtn.lockIcon)
a.autoBtn.lockIcon:setVisible(false)
if(a.isRepot)then
a.autoBtn:setVisible(false)
a.pauseBtn:setVisible(false)
end
if(a.isHidePauseBtn)then
a.pauseBtn:setVisible(false)
end
a.barrageBtn=require("ui.Button"):new{
bgs={"publicSource/button/public_button_danmu.png",""}
}
a.barrageBtn:setPosition(ccp(1080,win_h-40))
a:addChild(a.barrageBtn)
g.util:adapterNodePosition(a.barrageBtn,true)
if not(a.isShowBarrage or a.isShowBarrageBtn)then
a.barrageBtn:setVisible(false)
end
end
function getMaskPic(a,b,c,d,e)
a.maskPic=a.maskPic or{}
if(a.maskPic[b])then
return a.maskPic[b]
end
local f=CCSprite:create(b)
f:setScaleX(d)
f:setScaleY(e)
local g=f:getContentSize()
g.width=g.width*d
g.height=g.height*e
f:setPosition(c[1]or 0,c[2]or 0)
local h=CCSprite:create("gameImage/fightImage/".."rage_cover.png")
local i=h:getContentSize()
h:setScale(5)
i.width=i.width*5
i.height=i.height*5
h:setPosition(c[3]or 0,c[4]or 0)
local j=(c[5]or 0)>0 and c[5]or math.min(i.width,g.width)
local k=math.min(i.height,g.height)
local l=CCRenderTexture:create(j,k,kCCTexture2DPixelFormat_RGBA4444)
local m=ccBlendFunc()
m.src=GL_ONE
m.dst=GL_ZERO
local n=ccBlendFunc()
n.src=GL_DST_ALPHA
n.dst=GL_ZERO
f:setBlendFunc(n)
l:begin();
h:visit();
f:visit()
l:endToLua();
if ax and ax.Director and ax.Director:getInstance():getRenderer()then ax.Director:getInstance():getRenderer():render()end
CCTextureCache:sharedTextureCache():removeTextureForKey(b)
local o=CCSprite:createWithTexture(l:getSprite():getTexture())
o:setFlipY(true)
a.maskPic[b]=o
return o
end
function getDisplayEffect(a,b,c)
local d=g.databaseManager.effectReader
local e=d:getRowById(b)
local f=e.layer or 0
local h=e.rand_offset
local i=e.offset or{}
local j=nil
local k={}
k.type=g.modelConst.MT_EFFECT
local l=nil
if(e.effect_format==1)then
k.motion_id=e.effect
l=g.actionDisplayManager:creatActionSprite(k)
l:playArmatureWithIndex(0)
else
local m=c and c or"gameImage/fightImage/"
k.path=c..e.effect
l=g.actionDisplayManager:creatActionSprite(k)
end
l:setEffectInfo(b)
l:setPosition(ccp(568,320))
l:setZOrder(f)
if(i[1])then
l:setPositionX(l:getPositionX()+i[1])
end
if(i[2])then
l:setPositionY(l:getPositionY()+i[2])
end
return l
end
function addSkillName(a,b)
if(not a.skillNameNode)then
a.skillNameNode=CCLayer:create()
a:addNode(a.skillNameNode)
a.skillNameNode:ignoreAnchorPointForPosition(false)
a.skillNameNode:setAnchorPoint(ccp(0.5,0))
a.skillNameNode:setPosition(ccp(568,0))
a.skillNameNode:setZOrder(-10)
end
if(b.isEnemy)then
a.skillNameNode:setScaleX(-1)
else
a.skillNameNode:setScaleX(1)
end
if(b.type==2)then
a:addChildSkillName(b)
return
end
local c=b.ragePicInfo.lihui_Pic and CCSprite:create("gameImage/lihuiPic/"..b.ragePicInfo.lihui_Pic..".png")or a:getMaskPic(b.picInfo.url,b.ragePicInfo.cut_offset,b.picInfo.scaleX,b.picInfo.scaleY)
local d=c:getContentSize()
if(not c:getParent())then
a.skillNameNode:addChild(c)
end
if(b.picInfo.anchorOffset)then
local e=ccp(b.picInfo.anchorOffset[1]/d.width,b.picInfo.anchorOffset[2]/d.height)
c:setAnchorPoint(e)
end
local f={}
for h=1,#b.ragePicInfo.play_effect do
local i=a:getDisplayEffect(b.ragePicInfo.play_effect[h])
a.skillNameNode:addChild(i)
table.insert(f,i)
end
if(b.ragePicInfo.skill_name)then
local j=a:getDisplayEffect(b.ragePicInfo.skill_name,"gameImage/skillName/")
local k=CCArray:create()
j:setPosition(ccp(568-482,320-12))
a.skillNameNode:addChild(j)
k:addObject(CCDelayTime:create(7/60))
k:addObject(CCMoveBy:create(2/60,ccp(297,0)))
k:addObject(CCMoveBy:create(36/60,ccp(92,0)))
k:addObject(CCMoveBy:create(7/60,ccp(208,0)))
j:runAction(CCSequence:create(k))
j:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(45/60),CCFadeOut:create(7/60)))
if(b.isEnemy)then
j:setScaleX(j:getScaleX()*-1)
end
end
local l=CCArray:create()
for m=1,#b.ragePicInfo.move_point do
local n=b.ragePicInfo.move_point[m]
if(m==1)then
c:setPosition(ccp(568+n[1],320+n[2]))
else
l:addObject(CCMoveBy:create(n[3]/60,ccp(n[1],n[2])))
end
end
c:setVisible(true)
c:setOpacity(255)
c:stopAllActions()
c:runAction(CCSequence:create(l))
c:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(b.ragePicInfo.alpha[1]/60),CCFadeOut:create(b.ragePicInfo.alpha[2]/60)))
g.util:performWithDelay(c,function()
for a=1,#f do
if(not tolua.isnull(f[a]))then
f[a]:removeFromParentAndCleanup(true)
end
end
c:setVisible(false)
end,b.ragePicInfo.play_time/1000)
end
function addChildSkillName(a,b)
a.childSkillName=a.childSkillName or g.util:createScale9Sprite("roundbg.png",42,16,2,1,2.6,60/35)
local c=a:getRoleIcon(b.htid,2)
a.childSkillName:addChild(c)
a.childSkillName:setPosition(ccp(13,win_h-150))
if(a.childSkillName.roleIcon)then
a.childSkillName.roleIcon:removeFromParentAndCleanup(true)
end
a.childSkillName.roleIcon=c
if(not a.childSkillName:getParent())then
a.childSkillName:setAnchorPoint(0,0)
g.util:adapterNodePosition(a.childSkillName,true)
a.skillNameNode:addChild(a.childSkillName)
a.childSkillName.nameLabel=Label:create()
a.childSkillName.nameLabel:setFontSize(26)
a.childSkillName.nameLabel:setColor(ccc3(255,255,255))
a.childSkillName.nameLabel:setPosition(ccp(135,30))
a.childSkillName.nameLabel:setAnchorPoint(ccp(0,0.5))
a.childSkillName:addChild(a.childSkillName.nameLabel)
local d=Label:create()
d:setText(lang("dzj_str_4"))
d:setFontSize(26)
d:setColor(ccc3(255,218,34))
d:setPosition(ccp(70,30))
d:setAnchorPoint(ccp(0,0.5))
a.childSkillName:addChild(d)
local e=a:getDisplayEffect(346)
a.skillNameNode:addChild(e)
g.util:adapterNodePosition(e,true)
a.childSkillName.effectSprite=e
e:setPosition(ccp(13,win_h-150))
e:setAnchorPoint(0,0.2)
end
a.childSkillName.effectSprite:play()
if(b.isEnemy)then
a.childSkillName:setScaleX(-1)
a.childSkillName:setAnchorPoint(1,0)
else
a.childSkillName:setScaleX(1)
a.childSkillName:setAnchorPoint(0,0)
end
a.childSkillName.nameLabel:setText(b.skillName)
local f=a.childSkillName.nameLabel:getContentSize()
a.childSkillName:setContentSize(CCSizeMake(f.width+160,60))
a.childSkillName:stopAllActions()
a.childSkillName:setVisible(true)
a.childSkillName:setOpacity(0)
a.childSkillName:runAction(CCFadeIn:create(0.15))
g.util:performWithDelay(a.childSkillName,function()
a.childSkillName:setVisible(false)
end,1.4)
end
function getRoleIcon(a,b,c)
local d=nil
local e=g.heroConst.isHero(b)
if(e)then
d=g.priceIconFactory:createIconById(g.priceTypeConst.HERO,b,nil,c)
else
d=g.priceIconFactory:createIconById(g.priceTypeConst.MONSTER,b,nil,c)
end
return d
end
function clearJointSkillShow(a)
if a.jointSkillShowNode then
a:stopAllActions()
end
end
function createShowData(a,b)
local c=b.hero
local d=g.databaseManager.jointSkillDisplay:getRowById(b.display_id[1])
local e=clone(d,true)
local f,h=c.heroUnit:checkNH()
if f then
local i=g.databaseManager.heroDressReader:getRowById(h)
local j=nil
if i["dress_type"]==1 then
j=g.databaseManager.jointSkillDisplay:getRowById(b.display_id[2])
elseif i["dress_type"]==2 then
j=g.databaseManager.jointSkillDisplay:getRowById(b.display_id[3])
elseif i["dress_type"]==3 then
j=g.databaseManager.jointSkillDisplay:getRowById(b.display_id[4])
end
for k,l in pairs(j)do
if type(l)=="table"then
for m,n in ipairs(l)do
if m==1 then
e[k][m]=n
end
end
else
e[k]=l
end
end
end
return e
end
function addJointSkillShow(a,b)
if(not a.jointSkillShowNode)then
a.jointSkillShowNode=CCLayer:create()
a:addNode(a.jointSkillShowNode)
a.jointSkillShowNode:ignoreAnchorPointForPosition(false)
a.jointSkillShowNode:setAnchorPoint(ccp(0.5,0))
a.jointSkillShowNode:setPosition(ccp(568,0))
a.jointSkillShowNode:setZOrder(-10)
end
local c=a:createShowData(b)
local d=b.hero
d:setPosition(ccp(-300,-300))
a:firstLiHui(c)
local e=function()
a:model_show(c,b)
end
g.util:performWithDelay(a,e,89/FrameRate)
local f=function()
a:secondLiHui(c,b.cb)
end
g.util:performWithDelay(a,f,137/FrameRate)
end
function firstLiHui(a,b)
local c={}
for d=1,#b.head_effect do
local e=a:getDisplayEffect(b.head_effect[d])
a.jointSkillShowNode:addChild(e)
table.insert(c,e)
end
AudioEngine.playEffectByID(1000043)
if b.head_sound then
AudioEngine.playEffectByID(b.head_sound)
end
a:lihui_layer(b)
local f=CCSprite:create(string.format("res/gameImage/skillName/%s.png",b.head_name))
f:setPosition(ccp(1138-f:getContentSize().width/2,200))
a.jointSkillShowNode:addChild(f,2)
g.uiEffectUtil:playFadeInAndMoveBy(f,6,11,-700,0)
g.uiEffectUtil:playFadeOutAndMoveTo(f,75,85,-1070,0,nil,function()
f:removeFromParentAndCleanup(true)
for a=1,#c do
if(not tolua.isnull(c[a]))then
c[a]:removeFromParentAndCleanup(true)
end
end
end)
end
function playMoveBy(a,b,c,d,e,f)
local g=CCArray:create()
g:addObject(CCDelayTime:create(c/FrameRate))
g:addObject(CCMoveBy:create((d-c)/FrameRate,e))
if(f)then
g:addObject(CCCallFunc:create(f))
end
b:runAction(CCSequence:create(g))
end
function lihui_layer(a,b)
a.lihuiNode=CCLayer:create()
local c=CCDrawNode:create()
c:setPosition(ccp(0,200))
local d={ccp(0,0),ccp(1136,0),ccp(1136,640),ccp(0,640)}
c:drawPolygon(d,4,ccc4f(1,0,0,0.5),1,ccc4f(0,0,1,1))
local e=CCClippingNode:create()
e:setStencil(c)
e:addChild(a.lihuiNode,2)
a.jointSkillShowNode:addChild(e)
local f=ImageView:create()
f:loadTexture(string.format("res/gameImage/jointSkill_blurry/%s.png",b.head_blurry[1]))
f:setAnchorPoint(ccp(0.5,0))
f:setScale(SCALE_CONST)
f:setPosition(ccp(b.head_blurry_pos[1][1],b.head_blurry_pos[1][2]))
a.lihuiNode:addChild(f,b.head_layer[1])
local h=ImageView:create()
h:loadTexture(string.format("res/gameImage/jointSkill_blurry/%s.png",b.head_blurry[2]))
h:setAnchorPoint(ccp(0.5,0))
h:setScale(SCALE_CONST)
h:setPosition(ccp(b.head_blurry_pos[2][1],b.head_blurry_pos[2][2]))
a.lihuiNode:addChild(h,b.head_layer[2])
local i=g.spineSpriteManager:getLihuiSpineSprite(b.spine_id[1])
a.lihuiNode:addChild(i,b.head_layer[1])
i:setScale(b.head_scale[1])
i:setFlipX(b.spine_flip[1]==1)
i:setPosition(ccp(b.spine_pos[1][1],b.spine_pos[1][2]))
i:setVisible(false)
a:playMoveBy(f,1,10,ccp(700,0),function()
f:setVisible(false)
i:setVisible(true)
end)
a:playMoveBy(i,11,76,ccp(60,0),function()
f:setVisible(true)
i:setVisible(false)
f:setPositionX(i:getPositionX())
end)
a:playMoveBy(f,77,89,ccp(1060,0),function()
i:removeFromParentAndCleanup(true)
f:removeFromParentAndCleanup(true)
end)
local j=g.spineSpriteManager:getLihuiSpineSprite(b.spine_id[2])
a.lihuiNode:addChild(j,b.head_layer[2])
j:setPosition(ccp(b.spine_pos[2][1],b.spine_pos[2][2]))
j:setScale(b.head_scale[2])
j:setFlipX(b.spine_flip[1]==1)
j:setVisible(false)
a:playMoveBy(h,4,13,ccp(700,0),function()
h:setVisible(false)
j:setVisible(true)
end)
a:playMoveBy(j,14,76,ccp(70,0),function()
h:setVisible(true)
j:setVisible(false)
h:setPositionX(j:getPositionX())
end)
a:playMoveBy(h,77,89,ccp(1060,0),function()
j:removeFromParentAndCleanup(true)
h:removeFromParentAndCleanup(true)
e:removeFromParentAndCleanup(true)
end)
end
function model_show(a,b,c)
local d=c.hero
local e=c.attackPosition
local f=c.cb
local h=d.isEnemy
local i=_FIGHTLOGIC.fightScene.mainlayer
local j={}
d:setPosition(ccp(e.x,e.y))
local k=function(a,c)
if(c==1)then
for e=1,#b.buff_effect do
local f=g.databaseManager.effectReader:getRowById(b.buff_effect[e])
d:addEffect(f)
end
end
end
d:setFrameEventCallFunc(k,"ENTRY")
d:playArmature("ENTRY")
g.util:performWithDelay(a,function()d:stand()end,60/FrameRate)
local l=ccp(e.x-200,e.y)
if h then
l=ccp(e.x+200,e.y)
end
local m=b.vice_name
local n=CCArmature:create(m)
n:setScale(640/720/1.38)
n:setPosition(l)
n:setZOrder(g.fightConst.MAXZORDER-1)
i:addChild(n)
n:setVisible(false)
if h then
n:setScaleX(n:getScaleX()*-1)
end
local o=n:getAnimation()
o:setFrameEventCallFunc(function(c,d,e,f)
if(string.find(d,"EFFECT"))then
for g=1,#b.vice_effect do
a:addEffect(b.vice_effect[g],n,h)
end
end
end)
local p=function()
n:setVisible(true)
n:getAnimation():play("ENTRY")
end
g.util:performWithDelay(a,p,5/FrameRate)
local q=function()
n:removeFromParentAndCleanup(true)
n=nil
end
g.util:performWithDelay(a,q,60/FrameRate)
end
function secondLiHui(a,b,c)
local d=CCLayerColor:create(ccc4(0,0,0,255),1500,1000)
d:ignoreAnchorPointForPosition(false)
d:setAnchorPoint(0.5,0.5)
d:setPosition(568,320)
a.jointSkillShowNode:addChild(d)
g.uiEffectUtil:playFadeIn(d,1,10)
local e=g.spineSpriteManager:getLihuiSpineSprite(b.spine_id[2])
a.jointSkillShowNode:addChild(e,b.show_layer[2])
e:setScale(b.show_scale[2])
e:setFlipX(b.show_spine_flip[2]==1)
e:setPosition(ccp(b.show_spine_pos[2][1],b.show_spine_pos[2][2]))
g.uiEffectUtil:playFadeIn(e,1,5)
a:playMoveBy(e,1,12,ccp(350,150))
a:playMoveBy(e,13,115,ccp(28,20))
local f=g.spineSpriteManager:getLihuiSpineSprite(b.spine_id[1])
a.jointSkillShowNode:addChild(f,b.show_layer[1])
f:setScale(b.show_scale[1])
f:setFlipX(b.show_spine_flip[1]==1)
f:setPosition(ccp(b.show_spine_pos[1][1],b.show_spine_pos[1][2]))
g.uiEffectUtil:playFadeIn(f,1,5)
a:playMoveBy(f,1,12,ccp(-230,-230))
a:playMoveBy(f,13,115,ccp(-45,-31))
local h={}
h.type=g.modelConst.MT_EFFECT
h.motion_id="nuqitouxiangTX_hetiji_zhanshi"
local i=g.actionDisplayManager:getActionSprite(h)
i:setCallBack(function()
i:removeFromParentAndCleanup(true)
d:removeFromParentAndCleanup(true)
e:removeFromParentAndCleanup(true)
f:removeFromParentAndCleanup(true)
c()
end)
i:play()
i:setPosition(ccp(1136/2,640/2))
a.jointSkillShowNode:addChild(i,10)
g.uiEffectUtil:playFadeIn(i,1,5)
AudioEngine.playEffectByID(1000044)
if b.show_sound then
AudioEngine.playEffectByID(b.show_sound)
end
end
function addEffect(a,b,c,d,e)
local f=g.databaseManager.effectReader:getRowById(b)
local h=f.effect
local i={}
i.type=g.modelConst.MT_EFFECT
i.motion_id=h
local j=g.actionDisplayManager:creatActionSprite(i)
j:setCallBack(function()
if(not e)then
j:removeFromParentAndCleanup(true)
end
end)
c:addChild(j)
if(f.id)then
j:setEffectInfo(f.id)
end
local k=nil
if(d)then
j:setScaleX(j:getScaleX()*-1)
end
local l=f.layer or 0
if l>0 then
j:setZOrder(l+c:getZOrder())
end
local m=j:convertToWorldSpace(ccp(0,0))
m=j:convertToNodeSpace(m)
j:setPosition(m)
j:play()
return j
end
function addSkillTx(a,b)
if(not a.skillTxNode)then
local c=CCSize(g.config.fixSize.width,g.config.fixSize.height)
a.skillTxNode=CCLayer:create()
a:addNode(a.skillTxNode)
a.skillTxNode:setContentSize(c)
a.skillTxNode:ignoreAnchorPointForPosition(false)
a.skillTxNode:setAnchorPoint(ccp(0.5,0.5))
a.skillTxNode:setPosition(ccp(g.config.fixSize.width/2,g.config.fixSize.height/2))
a.skillTxNode:setZOrder(g.fightConst.MAXZORDER)
end
local d=g.databaseManager.darkGoldSkillDisplay:getRowById(b.darkGold_display)
local e=-1
if b.flip then
e=1
end
if b.index==1 then
a.skillTxNode:setScaleX(1*e)
a.skillTxNode:setScaleY(1)
a.skillTxNode:setPosition(ccp(g.config.fixSize.width/2,g.config.fixSize.height/2))
if d.base_scale then
a.skillTxNode:setScaleX(d.base_scale*e)
a.skillTxNode:setScaleY(d.base_scale)
end
if d.base_move and#d.base_move>0 then
a.skillTxNode:setPosition(ccp(g.config.fixSize.width/2+d.base_move[1]*e,g.config.fixSize.height/2+d.base_move[2]))
end
a.spine_tx_list={}
end
local f="down_pic_res"..b.index
if d[f]and""~=d[f]then
local h=ImageView:create()
h:loadTexture(string.format("res/gameImage/skillBone/%s.png",d[f]))
a.skillTxNode:addChild(h)
end
local i="TEXIE_JINGTOU_SCENCE_EFFECT"..b.index
if d[i]and#d[i]>0 then
for j,k in ipairs(d[i])do
local l=a:_addSkillTxGlobalEffect(k[1])
l:setZOrder(k[2])
a.skillTxNode:addChild(l)
end
end
local m="up_effect"..b.index
if d[m]and#d[m]>0 then
for n,o in ipairs(d[m])do
local p=a:_addSkillTxEffect(o[1])
p:setZOrder(o[2])
a.skillTxNode:addChild(p)
end
end
if d.delete_camera==1 then
if a.spine_tx_list and#a.spine_tx_list>0 then
for q,r in ipairs(a.spine_tx_list)do
if not tolua.isnull(r)then
r:removeFromParentAndCleanup(true)
end
end
a.spine_tx_list={}
end
end
local s=d["ANJINTX_TEXIE"..b.index]
if s and#s>0 then
for t,u in pairs(s)do
local v=g.spineSpriteManager:getLihuiSpineSprite(u[1])
a.skillTxNode:addChild(v)
v:setZOrder(u[2])
v:getSprite():playAnimation(g.spineConst.LIHUI)
v:setPosition(ccp(g.config.fixSize.width/2,g.config.fixSize.height/2))
v:getSprite():setCompleteCb(function()
if not tolua.isnull(v)then
v:removeFromParentAndCleanup(true)
end
end)
table.insert(a.spine_tx_list,v)
end
end
end
function _addSkillTxGlobalEffect(a,b)
local c=g.databaseManager.effectReader:getRowById(b)
if g.is_run_developing_code then
LuaAssert(string.find(c.effect,"ciyuanCGTX"),string.format("这个不是场景特效！id：%d",b))
end
local d={}
d.type=g.modelConst.MT_EFFECT
d.motion_id=c.effect
local e=g.actionDisplayManager:creatActionSprite(d)
e:setEffectInfo(c.id)
e:setPosition(ccp(g.config.fixSize.width/2,g.config.fixSize.height/2))
e:playArmatureWithIndex(c.default_play)
e:setCallBack(function()
e:removeFromParentAndCleanup(true)
end)
return e
end
function _addSkillTxEffect(a,b)
local c={}
c.type=g.modelConst.MT_NORMALEFFECT
c.motion_id=b
c.path="MagicEffect/"
local d=g.actionDisplayManager:getActionSprite(c)
d:setPosition(ccp(g.config.fixSize.width/2,g.config.fixSize.height/2))
d:play()
d:setCallBack(function()
d:removeFromParentAndCleanup(true)
end)
return d
end
function clearSkillTxShow(a)
if a.skillTxNode then
a:stopAllActions()
end
end
function moveSkillTxJingtou(a,b)
if a.skillTxNode then
local c=g.databaseManager.darkGoldSkillDisplay:getRowById(b.darkGold_display)
local d=c["zoom_delay"][b.index]/60
local e=c["zoom_scale"][b.index]
local f=c["move"][b.index]
local h=-1
if b.flip then
h=1
end
a.skillTxNode:runAction(CCMoveBy:create(d,ccp(f[1]*h,f[2])))
a.skillTxNode:runAction(CCScaleTo:create(d,e*h,e))
end
end
function skillTxOut(a)
if a.skillTxNode then
if a.spine_tx_list and#a.spine_tx_list>0 then
for b,c in ipairs(a.spine_tx_list)do
if not tolua.isnull(c)then
c:removeFromParentAndCleanup(true)
end
end
a.spine_tx_list={}
end
end
end end end,true)
_R("game/battle/fight/components/FightPauseView",function()return function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"createInstance",198)
local win_w=g.config.fixSize.width
local win_h=g.config.fixSize.height
if(not IS_SERVER)then
local size=CCEGLView:sharedOpenGLView():getDesignResolutionSize()
win_w=size.width
win_h=size.height
end
local imagePath="gameImage/fightImage/"
function ctor(a,b)
a:addChild(b)
b:setPosition(ccp(win_w/2,win_h/2))
local c=imagePath.."back.png"
local d=imagePath.."exit.png"
local e=CCSprite:create(c)
local f=CCSprite:create(c)
f:setColor(ccc3(125,125,125))
local h=CCSprite:create(d)
local i=CCSprite:create(d)
i:setColor(ccc3(125,125,125))
local j=CCMenuItemSprite:create(e,f);
j:registerScriptTapHandler(function()AudioEngine.playEffectByID(2)CCDirector:sharedDirector():popScene()end)
local k=CCMenuItemSprite:create(h,i);
k:registerScriptTapHandler(function()AudioEngine.stopAllEffects()AudioEngine.playEffectByID(2)sendNotification(g.fightNote.FN_FIGHTEXIT,nil)CCDirector:sharedDirector():popToRootScene()end)
local l=CCArray:create()
l:addObject(k)
l:addObject(j)
local m=CCMenu:createWithArray(l)
a:addChild(m)
m:alignItemsHorizontallyWithPadding(60)
m:setPosition(ccp(win_w/2,win_h/2))
end end end,true)
_R("game/battle/fight/components/HeroFightSkillIcon",function(...) module(...,_SU"BaseUI",_PS)
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
_B(_M,"createInstance",239)
function clearStaticStencil()stencilSp=nil end
function resetData(a,b,c,d)
a._role=b
a.heroHead=a:getRoleIcon(b,g.priceTypeConst.TYPE_5)
a:addChild(a.heroHead)
local e=a.heroHead:getContentSize()
a.heroHead:ignoreAnchorPointForPosition(false)
a:_initPowerAndhpBar()
a:resetHp()
a:resetPower()
a:resetGoldPower()
a:resetGildedEnergy()
a.dataIndex=c
a:setSize(e)
a:setContentSize(e)
a:setAnchorPoint(ccp(0.5,0.5))
if(b.isWaiting)then
a:showDelayArmature()
end
a:_setChessStar()
end
function _initCareerImg(a)
local b=a._role.record.career
LuaAssert(b,"没有找到career，Id是"..a._role.record.id)
local c=g.util:createCareerImg(b)
c:setPosition(ccp(8,88))
a.heroHead:addNode(c)
end
function showSkillArmature(a)
if a._armatureSkillReach then
a._armatureSkillReach:setVisible(true)
else
a._armatureSkillReach=CCArmature:create("touxiangkuang_down")
local b=a._armatureSkillReach:getAnimation()
b:play("touxiangkuang_down",-1,-1,1)
a:addNode(a._armatureSkillReach,-1)
a._armatureSkillReach:setScale(1.1)
local c=a.heroHead:getContentSize()
a._armatureSkillReach:setPosition(ccp(c.width/2,c.height/2))
end
end
function hideSkillArmature(a)
if a._armatureSkillReach then
a._armatureSkillReach:setVisible(false)
end
end
function showCanSkillArmature(a)
if a._isUp then return end
if a._armatureCanSkill then
a._armatureCanSkill:setVisible(true)
else
a._armatureCanSkill=CCArmature:create("nuqiCDtx")
local b=a._armatureCanSkill:getAnimation()
b:setMovementEventCallFunc(function(b,c)
if tonumber(c)==1 then
a:hideCanSkillArmature()
end
end)
b:play("nuqiCDtx",-1,-1,0)
a:addNode(a._armatureCanSkill)
a._armatureCanSkill:setScale(0.75)
local c=a.heroHead:getContentSize()
a._armatureCanSkill:setPosition(ccp(c.width/2,c.height/2))
end
end
function hideCanSkillArmature(a)
if a._armatureCanSkill then
a._armatureCanSkill:removeFromParentAndCleanup(true)
a._armatureCanSkill=nil
end
end
function showDelayArmature(a)
if a._armatureDelay1 then
a._armatureDelay1:setVisible(true)
else
a._armatureDelay1=CCArmature:create("touxiangkuang_up")
local b=a._armatureDelay1:getAnimation()
b:play("touxiangkuang_up",-1,-1,1)
a:addNode(a._armatureDelay1)
local c=a.heroHead:getContentSize()
a._armatureDelay1:setPosition(ccp(c.width/2,c.height/2))
end
a:showDelayArmature2()
end
function hideDelayArmature(a)
if a._armatureDelay1 then
a._armatureDelay1:setVisible(false)
end
a:hideDelayArmature2()
end
function showDelayArmature2(a)
if a._armatureDelay2 then
a._armatureDelay2:setVisible(true)
else
a._armatureDelay2=CCArmature:create("touxiangkuang_up2")
local b=a._armatureDelay2:getAnimation()
b:play("touxiangkuang_up2",-1,-1,1)
a:addNode(a._armatureDelay2)
local c=a.heroHead:getContentSize()
a._armatureDelay2:setPosition(ccp(c.width/2,c.height/2))
end
local d=CCArray:create()
d:addObject(CCFadeOut:create(0.5))
a._armatureDelay2:runAction(CCSequence:create(d))
end
function hideDelayArmature2(a)
if a._armatureDelay2 then
a._armatureDelay2:setVisible(false)
end
end
function createProgressBar(a,b,c)
local d=nil
d=CCProgressTimer:create(b)
d:setType(kCCProgressTimerTypeBar)
d:setMidpoint(ccp(0,0))
d:setBarChangeRate(ccp(1,0))
d:setPercentage(c)
d:setAnchorPoint(ccp(0.5,0.5))
return d
end
function _initPowerAndhpBar(a)
local b=CCSprite:createWithSpriteFrameName("Iconbarbg.png")
b:setPosition(ccp(50,-15))
a:addNode(b)
local c=b:getContentSize()
local d=CCSprite:createWithSpriteFrameName("rageIconbar.png")
local e=CCSprite:createWithSpriteFrameName("rageIconbar.png")
e:setShaderWithVertexShaderByteArray(DZJShader.DZJ_Shader_vert,DZJShader.DZJ_ChangeColorShader_frag)
e:setColor(ccc3(255,0,0))
a.skillBar=a:createProgressBar(d,0)
a.skillBar2=a:createProgressBar(e,0)
a.skillBar:setPosition(ccp(c.width*0.5,c.height*0.5))
b:addChild(a.skillBar)
a.skillBar2:setPosition(ccp(c.width*0.5,c.height*0.5))
b:addChild(a.skillBar2)
b=CCSprite:createWithSpriteFrameName("Iconbarbg.png")
b:setPosition(ccp(50,-5))
a:addNode(b)
local f=CCSprite:createWithSpriteFrameName("hpIconbar.png")
a.hpBar=a:createProgressBar(f,0)
a.hpBar:setPosition(ccp(c.width*0.5,c.height*0.5))
b:addChild(a.hpBar)
a.goldPowerBarBg=CCSprite:createWithSpriteFrameName("power_bg.png")
a.goldPowerBarBg:setPosition(ccp(50,5))
a.goldPowerBarBg:setScale(1.12)
a:addNode(a.goldPowerBarBg)
local g=a.goldPowerBarBg:getContentSize()
local h=CCSprite:createWithSpriteFrameName("power.png")
a.skillGoldBar=a:createProgressBar(h,0)
a.skillGoldBar:setPosition(ccp(g.width*0.5,g.height*0.5))
a.skillGoldBar:setScale(1)
a.goldPowerBarBg:addChild(a.skillGoldBar)
a.gildedEnergyBarBg=CCSprite:createWithSpriteFrameName("power_bg.png")
a.gildedEnergyBarBg:setPosition(ccp(50,10))
a.gildedEnergyBarBg:setScale(1.12)
a:addNode(a.gildedEnergyBarBg)
local i=a.gildedEnergyBarBg:getContentSize()
local j=CCSprite:createWithSpriteFrameName("liujin_power.png")
a.gildedEnergyBar=a:createProgressBar(j,0)
a.gildedEnergyBar:setPosition(ccp(i.width*0.5,i.height*0.5))
a.gildedEnergyBar:setScale(1)
a.gildedEnergyBarBg:addChild(a.gildedEnergyBar)
end
function _refreshPowerBar(a)
local b=a.skillBar:getPercentage()
local c=a._power/100*100
local d=c>100 and 100 or c
a.skillBar:stopAllActions()
a.skillBar:runAction(CCProgressFromTo:create(math.abs(b-d)/200,b,d))
local e=a.skillBar2:getPercentage()
local f=c>100 and c-100 or 0
a.skillBar2:stopAllActions()
a.skillBar2:runAction(CCProgressFromTo:create(math.abs(e-f)/200,e,f))
end
function _refreshHpBar(a)
local b=a.hpBar:getPercentage()
local c=a._hp/a._maxhp*100
if(b==c)then
return
end
a.hpBar:stopAllActions()
a.hpBar:runAction(CCProgressFromTo:create(math.abs(b-c)/200,b,c))
end
function _refreshGoldPowerBar(a)
if tonumber(a._maxGoldPower)<=0 then
return
end
local b=a.skillGoldBar:getPercentage()
local c=a._goldPower/a._maxGoldPower*100
local d=c>100 and 100 or c
a.skillGoldBar:stopAllActions()
a.skillGoldBar:runAction(CCProgressFromTo:create(math.abs(b-d)/200,b,d))
end
function _refreshGildedEnergy(a)
if tonumber(a._maxGildedEnergy)<=0 then
return
end
a.gildedEnergyBar:setVisible(a._maxGildedEnergy>0)
a.gildedEnergyBarBg:setVisible(a._maxGildedEnergy>0)
local b=a.gildedEnergyBar:getPercentage()
local c=a._curGildedEnergy/a._maxGildedEnergy*100
local d=c>100 and 100 or c
a.gildedEnergyBar:stopAllActions()
a.gildedEnergyBar:runAction(CCProgressFromTo:create(math.abs(b-d)/200,b,d))
end
function resetPower(a)
if a._role.fightState==g.fightConst.FST_DEATH then
a:setDeath()
return
end
a._isDeadth=false
a._power=a._role.SkillPower
a._maxPower=a._role.rage_base
a:_backupPos()
a:_refreshPowerBar()
if a._isGuide and not a._guideReady then return end
local b=_FIGHTLOGIC:checkBuffStates(a._role,a._role.realAngry_atk)
if(a._power>=100 and not a._role.isCD and not a._role.isWaiting and b)then
a:showSkillArmature()
a:showCanSkillArmature()
a:_runMoveAction()
if a._guideFrmature then
a._guideFrmature:setVisible(true)
end
a._isUp=true
else
a._isUp=false
if a._isGuide then
a:guideReady(false)
end
a:hideCanSkillArmature()
a:hideSkillArmature()
a:setPosition(a._oldPos)
a._isMoveing=false
a:stopActionByTag(101)
if a._guideFrmature then
a._guideFrmature:setVisible(false)
end
end
end
function resetHp(a)
if a._role.fightState==g.fightConst.FST_DEATH then
a:setDeath()
return
end
a._isDeadth=false
a._hp=a._role.health
a._maxhp=a._role.hp_base
a:_refreshHpBar()
end
function resetGoldPower(a)
if a._role.fightState==g.fightConst.FST_DEATH then
a:setDeath()
return
end
a._isDeadth=false
a._goldPower=a._role.SkillGoldPower
a._maxGoldPower=a._role.rage_gold_base
local b=a._role.record.init_quality or 0
if a._maxGoldPower<=0 and b<g.itemQualityConst.ITEN_QUALITY_COLOR_GOLD then
a.goldPowerBarBg:setVisible(false)
end
a:_refreshGoldPowerBar()
end
function resetGildedEnergy(a)
if a._role.fightState==g.fightConst.FST_DEATH then
a:setDeath()
return
end
a._isDeadth=false
a._curGildedEnergy=a._role.curGildedEnergy
a._maxGildedEnergy=a._role.maxGildedEnergy
if a._maxGildedEnergy<=0 then
a.gildedEnergyBar:setVisible(false)
a.gildedEnergyBarBg:setVisible(false)
end
a:_refreshGildedEnergy()
end
function revive(a)
a._isDeadth=false
a:resetPower()
a:resetHp()
a:resetGoldPower()
a:resetGildedEnergy()
g.util:shader(a,0,true)
end
function setDeath(a)
if a._isDeadth then return end
a._isDeadth=true
a:setPosition(a._oldPos)
a._isMoveing=false
a:stopActionByTag(101)
g.util:shader(a,1,true)
a:hideSkillArmature()
a:hideCanSkillArmature()
a:hideDelayArmature()
a:hideDelayArmature2()
end
function _runMoveAction(a)
if true then return end
if a._isMoveing then return end
a._isMoveing=true
local b=CCArray:create()
local c=100/20
b:addObject(CCMoveTo:create(0.3,ccp(a._oldPos.x,a._oldPos.y+c)))
local d=CCSequence:create(b)
d:setTag(101)
a:runAction(d)
end
function _backupPos(a)
if a._oldPos then return end
a._oldPos=ccp(a:getPositionX(),a:getPositionY())
end
function getStencil(a,b)
a.stencilSp=g.util:screenShot(b,b:getContentSize().width,b:getContentSize().height)
a.stencilSp:setFlipX(true)
local c=CCProgressTimer:create(a.stencilSp)
c:setType(kCCProgressTimerTypeRadial)
c:setMidpoint(ccp(0.5,0.5))
c:setBarChangeRate(ccp(1,0))
c:setPercentage(0)
c:setScaleX(-1)
return c
end
function getRoleIcon(a,b,c)
local d=nil
if(b.isHero)then
d=BaseHeroIcon:new()
d:setRecord(b.record)
else
d=g.priceIconFactory:createIconById(g.priceTypeConst.MONSTER,b.htid,nil,c)
end
return d
end
function skillToCD(a,b)a:hideDelayArmature()end
function initGuide(a)a._isGuide=true end
function guideReady(a,b)
a._guideReady=b
if b then
a:resetPower()
else
end
end
GUIDE_ARMATURE_URL="guide/xinshouyindao"
function initGuideFrame(a)
if a._guideFrmature then return end
g.assetManager:loadRes(GUIDE_ARMATURE_URL)
a._guideFrmature=CCArmature:create("daiji")
local b=a._guideFrmature:getAnimation()
b:play("daiji",-1,-1,1)
a:addNode(a._guideFrmature)
a._guideFrmature:setVisible(false)
local c=a.heroHead:getContentSize()
a._guideFrmature:setPosition(ccp(c.width/2,c.height/2))
a._guideHand=ImageView:create()
a._guideHand:loadTexture(g.resPathConst.UI_GUIDE.."guideHand.png")
a._guideHand:setAnchorPoint(ccp(0,1))
a._guideFrmature:addChild(a._guideHand,999)
local d=6
local e=0.45
local f=a._guideHand
local h,i=f:getPosition()
local j=CCMoveTo:create(e,ccp(h+d,i-d))
local k=CCMoveTo:create(e,ccp(h,i))
f:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(j,k)))
end
function clearGuideFrame(a)
if a._guideFrmature then
g.assetManager:removeRes(GUIDE_ARMATURE_URL)
end
end
function _setChessStar(a)
if not a._role.record.chess_star then return end
local b=a._role.record.chess_star
local c=a.heroHead:getContentSize()
local d=0
if b%2==0 then
d=0.5
end
local e=math.floor(b/2)
local f=15
for h=1,a._role.record.chess_star do
local i=CCSprite:create(g.resPathConst.PublicSourceIcon.."public_icon_petStar2.png")
local j=c.width/2+f*(-e+h-1+d)
i:setPosition(ccp(j,c.height-5))
a.heroHead:addNode(i)
end
end end)
_R("game/battle/fight/fightManager/BeautySkillManager",function(...) module(...,seeall("game.battle.fight.fightManager.CompanionSkillManagerBase"),_PS)
function checkBeautySkill(a,b,c,d)
local e=_FIGHTLOGIC.round or 0
local f=b.teamArrayData.arrTeam1[b.currentHeroID]["beautySkill"]
local g=b.teamArrayData.arrTeam2[b.currentHeroID]["beautySkill"]
local h,i={},{}
if a._lastIsAngerSkill or e==1 then
if not a:checkHasTrigger()then
h=f
i=g
end
else
h,i=a:_collectTriggeredRoundSkills(f,g)
end
if not a._lastIsAngerSkill then
if(h==nil or next(h)==nil)and(i==nil or next(i)==nil)then
if d then d()end
return
end
end
a._lastIsAngerSkill=false
table.insert(a._hasTriggerRound,e)
a:_startCompanionSkillSequence(b,h,i,c,d)
end end)
_R("game/battle/fight/fightManager/CompanionSkillManagerBase",function(...) module(...,seeall("lib.Class"),_PS)
_useTriggerRoundHistory=true
_wrapSingleSkill=true
function ctor(a,...)
super.ctor(a,...)
if a._useTriggerRoundHistory then
a._hasTriggerRound={}
a:nextFightRound()
end
end
function nextFightRound(a)a._lastIsAngerSkill=true end
function checkHasTrigger(a)
local b=_FIGHTLOGIC.round or 0
for c,d in pairs(a._hasTriggerRound)do
if d==b then
return true
end
end
return false
end
function checkCanTriger(a,b)
local c=b or{}
local d=_FIGHTLOGIC.round or 0
if not a:checkHasTrigger()then
for e,f in pairs(c)do
if f==d then
return true
end
end
end
return false
end
function _collectTriggeredRoundSkills(a,b,c)
local d,e={},{}
for f,g in pairs(b)do
if a:checkCanTriger(g.record.trigger_round)then
table.insert(d,g)
end
end
for h,i in pairs(c)do
if a:checkCanTriger(i.record.trigger_round)then
table.insert(e,i)
end
end
return d,e
end
function _startCompanionSkillSequence(a,b,c,d,e,f)
local g=b.heroTable[1]
local h=b.enemyTable[1]
if b.teamArrayData.ret.atkTurn==2 then
g,h=h,g
c,d=d,c
end
a.skillIndex=0
a.maxSkillNum=(#d>#c)and#d or#c
a.arrSkill1=c
a.info1=g
a.arrSkill2=d
a.info2=h
a.logic=b
a.triggerTime=e
a.cb=f
a:_playNextGodAnimalSkill1()
end
function _playNextGodAnimalSkill1(a)
a.skillIndex=a.skillIndex+1
if a.skillIndex>a.maxSkillNum then
a.cb()
return
end
local b=a.arrSkill1[a.skillIndex]
local c=a._wrapSingleSkill and{b}or b
if c then
a:_playGodAnimationSkill(a.logic,a.info1,c,a.triggerTime,a._playNextGodAnimalSkill2)
else
a:_playNextGodAnimalSkill2()
end
end
function _playNextGodAnimalSkill2(a)
local b=a.arrSkill2[a.skillIndex]
local c=a._wrapSingleSkill and{b}or b
if c then
a:_playGodAnimationSkill(a.logic,a.info2,c,a.triggerTime,a._playNextGodAnimalSkill1)
else
a:_playNextGodAnimalSkill1()
end
end
function _playGodAnimationSkill(a,b,c,d,e,f)
local g=#d>2 and 2 or#d
if g>0 and d[1].record.trigger_condition==e then
b:sentSkill(c,d[1],f,a)
else
if f then f(a)end
end
end end)
_R("game/battle/fight/fightManager/FightResManager",function(...) module(...,seeall("lib.Class"),_PS)_ins=nil
_B(_M,"ins",951)
function initData(a)
a:clearData()
a.currentHeroResArray=a.currentHeroResArray or{}
a.currentEnemyResArray={}
a.extraMonsterResArray={}
a.currentHeroSkillResArray=a.currentHeroSkillResArray or{}
a.currentEnemySkillyResArray={}
a.extraMonsterSkillResArray={}
a.godAnimalSkillResArray={}
a.beautySkillResArray={}
a.schemeSkillResArray={}
a.militarySkillResArray={}
a.topAnimalSkillResArray={}
a.currentHeroAudioArray=a.currentHeroAudioArray or{}
a.currentEnemyAudioArray={}
a.extraMonsterAudioArray={}
a.godAnimalAudioArray={}
a.beautyAudioArray={}
a.schemeAudioArray={}
a.militaryAudioArray={}
a.topAnimalAudioArray={}
g.assetManager:stopLoadQueue()
end
function addRoleResOnly(a,b,c,d,e)
local f=c and"currentEnemyResArray"or"currentHeroResArray"
if(d)then
f="extraMonsterResArray"
end
a[f]=a:addRoleRes(b,function()
a:removeRoleRes(a[f])
end,{},1,e)
end
function addRoleSkillResOnly(a,b,c,d,e)
local f=c and"currentEnemySkillyResArray"or"currentHeroSkillResArray"
local g=c and"currentEnemyAudioArray"or"currentHeroAudioArray"
if(d)then
f="extraMonsterSkillResArray"
g="extraMonsterAudioArray"
end
local h=e
if(not c and not d)then
h=false
end
a[f]=a:addRoleRes(b,function()
a:removeRoleRes(a[f])
end,{},2,h)
a[g]=a:addRoleAudio(b,function()
a:removeRoleAudio(a[g])
end,{},h)
end
function addGodAnimalSkillRes(a,b)
local c="godAnimalSkillResArray"
local d="godAnimalAudioArray"
local e=a[c]
a[c]=g.assetManager:getEffectList(nil,{},b)
a:removeRoleRes(e)
g.assetManager:loadResFromList(a[c])
e=a[d]
a[d]=g.assetManager:getRoleSkillAudioPathList(nil,{},b)
a:removeRoleAudio(e)
g.assetManager:loadAudioFromList(a[d])
end
function addTopAnimalSkillRes(a,b)
local c="topAnimalSkillResArray"
local d="topAnimalAudioArray"
local e=a[c]
a[c]=g.assetManager:getEffectList(nil,{},b)
a:removeRoleRes(e)
g.assetManager:loadResFromList(a[c])
e=a[d]
a[d]=g.assetManager:getRoleSkillAudioPathList(nil,{},b)
a:removeRoleAudio(e)
g.assetManager:loadAudioFromList(a[d])
end
function addBeautySkillRes(a,b)
local c="beautySkillResArray"
local d="beautyAudioArray"
local e=a[c]
a[c]=g.assetManager:getEffectList(nil,{},b)
a:removeRoleRes(e)
g.assetManager:loadResFromList(a[c])
e=a[d]
a[d]=g.assetManager:getRoleSkillAudioPathList(nil,{},b)
a:removeRoleAudio(e)
g.assetManager:loadAudioFromList(a[d])
end
function addSchemeSkillRes(a,b)
local c="schemeSkillResArray"
local d="schemeAudioArray"
local e=a[c]
a[c]=g.assetManager:getEffectList(nil,{},b)
a:removeRoleRes(e)
g.assetManager:loadResFromList(a[c])
e=a[d]
a[d]=g.assetManager:getRoleSkillAudioPathList(nil,{},b)
a:removeRoleAudio(e)
g.assetManager:loadAudioFromList(a[d])
end
function addMilitarySkillRes(a,b)
local c="militarySkillResArray"
local d="militaryAudioArray"
local e=a[c]
a[c]=g.assetManager:getEffectList(nil,{},b)
a:removeRoleRes(e)
g.assetManager:loadResFromList(a[c])
e=a[d]
a[d]=g.assetManager:getRoleSkillAudioPathList(nil,{},b)
a:removeRoleAudio(e)
g.assetManager:loadAudioFromList(a[d])
end
function addRoleResAndAudio(a,b,c,d)
a:addRoleResOnly(b,c,d)
a:addRoleSkillResOnly(b,c,d,function()end)
end
function addRoleRes(a,b,c,d,e,f)
if(not b)then
return
end
for h=1,#b do
local i=b[h].arrSkill
local j=(e==1 and g.assetManager.getHeroResList or g.assetManager.getEffectList)
j(g.assetManager,b[h].record,d,i)
end
g.assetManager:loadResFromList(d,c,f)
return d
end
function addRoleAudio(a,b,c,d,e)
if(not b)then
return
end
for f=1,#b do
local h=b[f].arrSkill
g.assetManager:getRoleAudioPathList(b[f].record,d)
g.assetManager:getRoleSkillAudioPathList(b[f].record,d,h)
end
g.assetManager:loadAudioFromList(d,c,e)
return d
end
_B(_M,"removeRoleRes",2174)
function removeRoleAudio(a,b)
if(not b)then
return
end
g.assetManager:removeAudioResFromList(b)
end
function clearData(a)
a:removeRoleRes(a.currentEnemyResArray)
a:removeRoleRes(a.extraMonsterResArray)
a:removeRoleRes(a.currentEnemySkillyResArray)
a:removeRoleRes(a.extraMonsterSkillResArray)
a:removeRoleRes(a.godAnimalSkillResArray)
a:removeRoleRes(a.beautySkillResArray)
a:removeRoleRes(a.schemeSkillResArray)
a:removeRoleRes(a.militarySkillResArray)
a:removeRoleRes(a.topAnimalSkillResArray)
a:removeRoleAudio(a.currentEnemyAudioArray)
a:removeRoleAudio(a.extraMonsterAudioArray)
a:removeRoleAudio(a.godAnimalAudioArray)
a:removeRoleAudio(a.beautyAudioArray)
a:removeRoleAudio(a.schemeAudioArray)
a:removeRoleAudio(a.militaryAudioArray)
a:removeRoleAudio(a.topAnimalAudioArray)
a.currentEnemyResArray=nil
a.extraMonsterResArray=nil
a.currentEnemySkillyResArray=nil
a.extraMonsterSkillResArray=nil
a.godAnimalSkillResArray=nil
a.topAnimalSkillResArray=nil
a.beautySkillResArray=nil
a.militarySkillResArray=nil
a.schemeSkillResArray=nil
a.currentEnemyAudioArray=nil
a.extraMonsterAudioArray=nil
a.godAnimalAudioArray=nil
a.beautyAudioArray=nil
a.schemeAudioArray=nil
a.militaryAudioArray=nil
a.topAnimalAudioArray=nil
g.assetManager:stopLoadQueue()
if(g.isDebug)then
g.assetManager:info()
end
end end)
_R("game/battle/fight/fightManager/FightSituationManager",function(...) module(...,seeall("lib.Class"),_PS)
FightDialog=_RM("dialog.EnDialogProxy"):ins()
enStoryProxy=_RM("story.EnStoryProxy"):ins()
fightResManager=require("game.battle.fight.fightManager.FightResManager"):ins()
config=g.databaseManager.battleConfigReader:getInfoById(1)
_ins=nil
_B(_M,"ins",951)
function initData(a)a.isJump=false end
function showDialog(a,b,c)
local d=c
if(b and not a.isJump)then
FightUtils:fightLog("showDialogID",b)
sendNotification(g.fightNote.FN_REFREHEROICON,{moveByType=1})
FightDialog:showDialog(b,function(c)
if(c)then
a.isJump=true
end
FightUtils:fightLog("showDialog over",b)
if(d and _FIGHTLOGIC)then
sendNotification(g.fightNote.FN_REFREHEROICON,{moveByType=2})
d()
d=nil
end
end)
else
d()
end
end
function heroAdjust(a,b,c,d)
local e=1
local f=nil
local function h(a)
f=f or a
e=e-1
if(f and e<=0)then
c()
end
end
local i=1
local j=nil
j=function()
if(i>#d)then
h(true)
return
end
local c=d[i]
i=i+1
local f=nil
local k=b:getheroByPosition(c[2],c[1]==2)
if(k)then
e=e+1
k.unavail=true
if(not k:isDeath())then
g.buffManager.removeAllBuffs(k)
b.roleArray[k.hid]=nil
b.isReamDirty=true
local l=k.record.disappearance or 1
if(l==1)then
k:walk(k.moveSpeed,k.startPosition,function()
k:weakRemove()
h()
end)
else
local m=g.databaseManager.effectReader
for n=1,#k.record.disappear_effect do
local o=m:getRowById(k.record.disappear_effect[n])
k:addEffect(o,true)
end
fightPerformWithDelay(function()
k:weakRemove()
h()
end,(k.record.disappear_time or 0)/60)
end
else
b.corpseArray[k.hid]=nil
k:weakRemove()
h()
end
end
if(c[3]>0)then
e=e+1
if(c[3]==1)then
c[3]=g.mainData.herosData:getMajorHeroInfo().hid
end
local p=b.teamArrayData.extraMonster[tostring(c[3])]
LuaAssert(p,"加人未取到后端英雄数据,ID:",c[3],"去找策划",tostring(b.teamArrayData.ret.brid),tostring(g.server.groupid))
p.position=c[2]
local q=b:createSingleRole(p,c[1]==2)
f=q.record.appear_dialog
local function r()
if(f)then
a:showDialog(f,
function()
h()
j()
end)
else
h()
end
end
q:setVisible(false)
q:Admission(function()
b.fightSkillManager:firePassiveSkills(b,q)
q.heroUnit:setTriggerRange(function(a)
return FightTargetsSelecter:getTargets(q,a.trigger_target_range or 101,b.roleArray,b.corpseArray)
end)
r()
end)
end
if(not f)then
j()
end
end
j()
end
function changeBackgroundPic(a,b,c,d)
if(d)then
local e=g.databaseManager.battleBackgroundReader:getRowById(d[1])
if(d[2])then
local f=g.databaseManager.backgroundEffectReader:getRowById(d[2])
local h={}
h.type=g.modelConst.MT_NORMALEFFECT
h.motion_id=f.name
h.path="MagicEffect/"
local i=g.actionDisplayManager:getActionSprite(h)
i:setZOrder(g.fightConst.MAXZORDER)
i:setPosition(g.config.fixSize.width*0.5,g.config.fixSize.height*0.5)
b.fightScene.mainlayer:addChild(i)
i:setCallBack(function()
sendNotification(g.fightNote.FN_WHITEBLINK)
sendNotification(g.fightNote.FN_UPDATABG,{bgInfo=e})
fightPerformWithDelay(c,1)
i:removeFromParentAndCleanup(true)
end)
i:play()
i:dispose()
else
sendNotification(g.fightNote.FN_WHITEBLINK)
sendNotification(g.fightNote.FN_UPDATABG,{bgInfo=e})
fightPerformWithDelay(c,1)
end
else
c()
end
end
function roundDialogFunc(a,b,c)
local d=nil
d=function(c,d)
if(b.dialogInfo[c])then
local e=nil
for f=1,#b.dialogInfo[c]do
if(b.round==b.dialogInfo[c][f][1])then
e=b.dialogInfo[c][f]
break
end
end
if(e)then
e=clone(e)
table.remove(e,1)
a:playFightSituations(b,e,d)
else
d()
end
else
d()
end
end
if(next(b.dialogInfo))then
d("round_events",c)
else
c()
end
end
function checkGuide(a,b)
if a._battleGuideManager then
local c=a._battleGuideManager:getHeadIndex()
local d=a.heroTable[c]
if d then
local e=d.SkillPower
a._battleGuideManager:checkSkillPower(e,b,a.round,a.attackRoundNum)
else
b()
end
else
b()
end
end
function rageDialogFunc(a,b,c)b.rage_dialogIndex=b.rage_dialogIndex or 1 checkGuide(b,c)end
function playFightSituations(a,b,c,d)
if(not c)then
d()
return
end
local e=table.remove(c,1)
local f=nil
if(e)then
f=g.databaseManager.battleEventReader:getRowById(e)
else
d()
return
end
local h=function()
fightPerformWithDelay(function()
if(f.type==7)then
sendNotification(g.fightNote.FN_CAMERAADJUST,{recover=true})
end
a:playFightSituations(b,c,d)
end,(f.delay or 0)/1000)
end
local i=function()
if(f.type==1)then
a:showDialog(f.dialog_group_id,h)
elseif(f.type==2)then
for c=1,#f.pop_dialog do
local d=g.databaseManager.popDialogReader:getRowById(f.pop_dialog[c][3])
local e=b:getheroByPosition(f.pop_dialog[c][2],f.pop_dialog[c][1]==2)
if(e)then
e:showPopdialog(d)
else
local i=f.pop_dialog[c][2]+1
local j=fightPoint(config.position[i][1],config.position[i][2])
if(f.pop_dialog[c][1]==2)then
j=fightPoint(-config.position[i][1]+g.config.fixSize.width,config.position[i][2])
end
sendNotification(g.fightNote.FN_SHOWPOPDIALOG,{dialog=d,position=j,isEnemy=(f.pop_dialog[c][1]==2)})
end
end
h()
elseif(f.type==3)then
local k=false
local function l()
if(k)then
b:undataTeamHeroAndEnemy()
stopFightDelay()
for a,c in pairs(b.roleArray)do
c.isCD=false
end
local d={}
d.team=clone(b.heroTable)
d.callback=function()
end
sendNotification(g.fightNote.FN_REFREHEROICON,d)
sendNotification(g.fightNote.FN_REFREHESKILLPOWER)
h()
else
h()
end
end
a:heroAdjust(b,function()
for a,c in pairs(f.monster_change)do
if(c[1]==1)then
k=true
break
end
end
b:removeUnavailHeroFromSkillQueue()
l()
end,f.monster_change)
elseif(f.type==4)then
local m=g.databaseManager.effectReader
for n=1,#f.effect_id do
local o=m:getRowById(f.effect_id[n][3])
local p=g.assetManager.getEffectPath(o.effect)
g.assetManager:loadRes(p)
table.insert(fightResManager.currentEnemySkillyResArray,p)
if(f.effect_id[n][2]>0)then
local q=b:getheroByPosition(f.effect_id[n][2],f.effect_id[n][1]==2)
if(q)then
local r=q:addEffect(o,false,true)
r:setTag(f.effect_id[n][3])
end
else
local s={}
local t=fightPoint(o.offset[1]or 0,o.offset[2]or 0)+fightPoint(568,320)
s.position=t
s.effectData=o
s.isNoAutoRemove=true
s.Tag=f.effect_id[n][3]
sendNotification(g.fightNote.FN_ADDGLOBALEFFECT,s)
end
end
h()
elseif(f.type==5)then
for u=1,#f.sound_id do
AudioEngine.playEffectByID(f.sound_id[u])
end
h()
elseif(f.type==6)then
if(f.bgp_id)then
a:changeBackgroundPic(b,h,f.bgp_id)
else
h()
end
elseif(f.type==7)then
if(f.bgp_id)then
a:moveAcmeraAction(b,f.track_target,f.zoom_data)
end
h()
elseif(f.type==8)then
for v=1,#f.play_motion_id do
local w=b:getheroByPosition(f.play_motion_id[v][2],f.play_motion_id[v][1]==2)
if(w)then
w:playArmature(g.fightConst.armatureAction[f.play_motion_id[v][3]])
end
end
h()
elseif(f.type==9)then
enStoryProxy:playStoryByIdArr({f.plot_id},h)
elseif(f.type==10)then
local x={}
x.fightReport=GameUtil:zipData(amf3 .encode({info=lang("translate_41")}))
if(f.end_with==1)then
x.type=50
else
x.type=10
end
sendNotification(g.fightNote.FN_FIGHTOVER,x)
elseif(f.type==11)then
for y=1,#f.num_tuning do
local z=b:getheroByPosition(f.num_tuning[y][2],f.num_tuning[y][1]==2)
if(z)then
if(f.num_tuning[y][3]==1001)then
z.hp_base=f.num_tuning[y][4]
elseif(f.num_tuning[y][3]==1002)then
z.rage_base=f.num_tuning[y][4]
elseif(f.num_tuning[y][3]==1003)then
z:setHealthAndSkillPower(f.num_tuning[y][4],nil)
elseif(f.num_tuning[y][3]==1004)then
z:setHealthAndSkillPower(nil,f.num_tuning[y][4])
else
z.heroUnit:changeAttr(f.num_tuning[y][3],f.num_tuning[y][4])
end
end
end
h()
elseif(f.type==12)then
AudioEngine.stopAllEffects()
for A=1,#f.effect_id do
if(f.effect_id[A][2]>0)then
local B=b:getheroByPosition(f.effect_id[A][2],f.effect_id[A][1]==2)
if(B)then
B:removeEffectByTag(f.effect_id[A][3])
end
else
local C={}
C.isRmoveEffect=true
C.Tag=f.effect_id[A][3]
sendNotification(g.fightNote.FN_ADDGLOBALEFFECT,C)
end
end
h()
elseif(f.type==13)then
sendNotification(g.fightNote.FN_WHITEBLINK,{delayTime=0.5})
h()
elseif(f.type==14)then
if(f.effect_id[1][2]>0)then
local D=b:getheroByPosition(f.effect_id[1][2],f.effect_id[1][1]==2)
if(D)then
D:addEffectEventListenerByTag(f.effect_id[1][3],h,f.effect_id[1][4])
else
h()
end
else
local E={}
E.addEffectEventListener=h
E.Tag=f.effect_id[1][3]
E.childArmature=f.effect_id[1][4]
sendNotification(g.fightNote.FN_ADDGLOBALEFFECT,E)
end
elseif(f.type==15)then
for F=1,#f.showDesPic do
local G=b:getheroByPosition(f.showDesPic[F][2],f.showDesPic[F][1]==2)
if(G)then
G:showDeclareCharacter(f.showDesPic[F][3],nil,2)
if(f.showDesPic[F][4])then
AudioEngine.playEffectByID(f.showDesPic[F][4])
end
end
end
h()
elseif(f.type==16)then
b:setTimeScale(nil,f.timeForce)
h()
elseif(f.type==17)then
sendNotification(g.fightNote.FN_SHAKESCREEN,{type=f.shock_type})
h()
elseif(f.type==18)then
local H=b:getHeroByID(g.mainData.herosData:getMajorHeroInfo().hid)
if(H)then
local I=g.databaseManager.effectReader:getRowById(f.effect_id[1])
local J=g.assetManager.getEffectPath(I.effect)
g.assetManager:loadRes(J)
table.insert(fightResManager.currentEnemySkillyResArray,J)
local K=nil
local L={}
local M=fightPoint(g.config.fixSize.width*0.5,868)
L.position=M
L.effectData=I
L.isNoAutoRemove=true
L.Tag=f.effect_id[1]
L.callBack=function(a)K=a end
sendNotification(g.fightNote.FN_ADDGLOBALEFFECT,L)
local N=CCArray:create()
local O=CCMoveTo:create(50/60,ccp(g.config.fixSize.width*0.5,320))
O=CCEaseOut:create(O,2.5)
N:addObject(O)
N:addObject(CCDelayTime:create(85/60))
N:addObject(CCSpawn:createWithTwoActions(CCMoveTo:create(18/60,H:getconvertPosition("mode_body",true)),CCScaleTo:create(18/60,0.5)))
N:addObject(CCFadeOut:create(3/60))
N:addObject(CCCallFunc:create(function()
K:removeFromParentAndCleanup(true)
h()
end))
K:runAction(CCSequence:create(N))
else
h()
end
end
end
fightPerformWithDelay(i,(f.before_delay or 0)/1000)
end
function moveAcmeraAction(a,b,c,d)
if(not b)then
sendNotification(g.fightNote.FN_CAMERAADJUST,{recover=true})
return
end
d=d or 1
local e,f=0,0
local h=0
for i=1,#c do
local j=c[i]
local k=b:getHeroByID(j)
if(k)then
f=f+k:getconvertPosition("mode_body",true).y
e=e+k:getconvertPosition("mode_body",true).x
h=h+1
end
end
e=e/h
f=f/h
local l=g.config.fixSize.width*(d-1)*0.5
local m=g.config.fixSize.height*(d-1)*0.5
local n=e-568
local o=f-388
if(math.abs(n)>l)then
n=n>0 and l or-1*l
end
if(math.abs(o)>m)then
o=o>0 and m or-1*m
end
sendNotification(g.fightNote.FN_CAMERAADJUST,{recover=false,x=n/d,y=o/d,scale=d})
end end)
_R("game/battle/fight/fightManager/FightSkillManager",function(...) module(...,seeall("lib.Class"),_PS)
FightTeamAttrManager=require("game.battle.fight.fightManager.FightTeamAttrManager"):ins()
_ins=nil
_B(_M,"ins",951)
function initData(a)a.fireTeam=nil end
function fireEnvironmentSkill(a,b,c,d)
local e=nil
for f=1,#d do
if(d[f][1]==b.currentEnemyTeam)then
e=d[f]
break
end
end
if(e)then
g.isEnvironmentSkill=true
for h=2,#e do
b.skillIndex=b.skillIndex+1
local i=g.databaseManager.skillReader:getRecord(e[h])
local j,k=FightTargetsSelecter:getTargets(c,i.target_id,b.roleArray,b.corpseArray,{})
local l={}
for m=1,#j do
FightUtils:fightLog("hero beFire environmentSkill",i.id,j[m].htid,j[m].record.motion_id)
FightUtils:fightTagLog("L49",i.id,j[m].htid,j[m].record.motion_id)
a:addBuff(b.round,b.currentSkillPosition,i.final_add_buffers,j[m],c,i)
local n={isHitTheTarget=true}
end
end
g.isEnvironmentSkill=false
end
end
function firePassiveSkills(a,b,c)
FightUtils:fightLog("passiveSkills num",c.hid,#c.passive_skills)
FightUtils:fightTagLog("L50",c.hid,#c.passive_skills)
if(#c.passive_skills==0)then
return
end
for d=1,#c.passive_skills do
b.skillIndex=b.skillIndex+1
local e=c.passive_skills[d]
FightUtils:fightLog("fire passiveSkills",e.record.id,c.hid)
FightUtils:fightTagLog("L51",e.record.id,c.hid)
local f,g=FightTargetsSelecter:getTargets(c,(e.target_id or e.record.target_id),b.roleArray,b.corpseArray,e)
for h=1,#f do
FightUtils:fightLog("handle passiveSkills buff",e.id,#e.pre_add_buffers,#e.final_add_buffers)
FightUtils:fightTagLog("L52",#e.pre_add_buffers,#e.final_add_buffers)
a:addBuff(b.round,b.currentSkillPosition,e.pre_add_buffers,c,c,e)
a:addBuff(b.round,b.currentSkillPosition,e.final_add_buffers,f[h],c,e)
end
end
end
function addAngrySkillByRageQuene(a,b)
if(not b.rageQueue or FightReportCreater.report.fightErrorInfo or b.isUserJump)then
return false
end
local c=0
for d=1,#b.rageQueue do
local e=b.rageQueue[d]
if(e.skillIndex<b.skillIndex)then
FightReportCreater.report.fightErrorInfo=table.concat({lang("translate_813"),lang("translate_814"),tostring(g.clientSvnVersion),lang("translate_815"),tostring(g.clientCsvSvnVersion),lang("translate_816"),
tostring(g.svnversion["scripts"]),lang("translate_817"),tostring(g.svnversion["csv"]),e.skillIndex,b.skillIndex,"brid:",b.teamArrayData.ret.brid}," ")
FightUtils:fightLog(FightReportCreater.report.fightErrorInfo)
if((not IS_SERVER or IS_CLIENTTEST)and g.isDebug)then
LuaAssert(false,"*******战报校验越过了*******"..e.skillIndex..","..b.skillIndex)
end
return false
end
if(e.skillIndex==b.skillIndex)then
FightUtils:fightLog("rageQuene judge condition",e.attackRoundNum,b.attackRoundNum,e.skillIndex,b.skillIndex,e.fireRageType,b.fireRageType)
end
if(e.skillIndex==b.skillIndex and e.attackRoundNum==b.attackRoundNum and(e.fireRageType==b.fireRageType or e.fireRageType==0))then
if(e.isUserJump)then
b.isUserJump=true
return false
end
local f=b:getHeroByID(e.atk)
if(not f)then
FightReportCreater.report.fightErrorInfo="rageQuene no the hero:"..e.atk.."brid:"..b.teamArrayData.ret.brid
FightUtils:fightLog(FightReportCreater.report.fightErrorInfo)
if((not IS_SERVER or IS_CLIENTTEST)and g.isDebug)then
LuaAssert(false,"*******战报校验异常*******")
end
return false
end
local h=(f.realAngry_atk and not f.isWaiting and b:checkBuffStates(f,f.realAngry_atk)and f.SkillPower>=100)
if(not h and not f:isDeath())then
local i=table.concat({"skillInfo.skillIndex:",e.skillIndex,lang("translate_818"),tostring(f.realAngry_atk),
lang("translate_819"),g.util:tableToString(not f.isWaiting),
lang("translate_38"),g.util:tableToString(b:checkBuffStates(f,f.realAngry_atk)),
"hero.buffStates[\"is_ban_rage_atk\"]:",f.buffStates["is_ban_rage_atk"],
lang("translate_39"),g.util:tableToString(f.SkillPower>=100),f.hid,(f.record.tplname or""),
g.util:tableToString(f.SkillPower),g.util:tableToString(f.realAngry_atk.record.rage_cost),
lang("translate_40"),g.util:tableToString(not f:isDeath()),lang("translate_814"),g.util:tableToString(g.clientSvnVersion),
lang("translate_815"),g.util:tableToString(g.clientCsvSvnVersion),lang("translate_816"),g.util:tableToString(g.svnversion["scripts"]),
lang("translate_817"),g.util:tableToString(g.svnversion["csv"]),"brid:",b.teamArrayData.ret.brid}," ")
FightUtils:fightLog("释放条件",i)
FightReportCreater.report.fightErrorInfo=i
FightUtils:fightLog("*******战报校验异常*******")
if((not IS_SERVER or IS_CLIENTTEST)and g.isDebug)then
LuaAssert(false,"*******战报校验异常*******")
end
return false
end
c=c+1
if(not f:isDeath())then
b:addAngrySkillToQueue(f)
end
else
break
end
end
for j=1,c do
table.remove(b.rageQueue,1)
end
return true
end
function getFireHero(a,b)
local c={}
local d={}
local e={}
for f,g in pairs(b.heroTable)do
if not g.isMilitaryCounsellor then
table.insert(d,g)
end
end
for h,i in pairs(b.enemyTable)do
if not i.isMilitaryCounsellor then
table.insert(e,i)
end
end
local j=a:getRoleOfEffectSkillAndArgs(b,d)
local k=a:getRoleOfEffectSkillAndArgs(b,e)
local l=b:getMilitaryCounsellor()
local m=a:getRoleOfEffectSkillAndArgs(b,l)
if(b.teamArrayData.ret.atkTurn==2)then
local n=k
k=j
j=n
end
local o={}
local p={}
for q=1,#m do
if m[q].isEnemy then
table.insert(p,m[q])
else
table.insert(o,m[q])
end
end
if(b.teamArrayData.ret.atkTurn==2)then
local r=p
p=o
o=r
end
local s=math.max(#j,#k)
local t=math.max(#o,#p)
s=math.max(s,t)
if(b.pvpCondition)then
a.fakeFireHeroTable={}
if(IS_SERVER)then
s=1
end
end
local function u(d,e,f,g,h,i)
local j=f[d]
local k=g and g[d]
if((b.autoAttack or e)or(not b.autoAttack and k))
and(j or k)then
local l=j or k
FightUtils:fightLog(h,l.hid,"SkillPower",l.SkillPower,"rage_cost",l.realAngry_atk.record.rage_cost)
FightUtils:fightTagLog(i,l.hid,l.SkillPower,l.realAngry_atk.record.rage_cost)
if b.pvpCondition then
if d==1 then
table.insert(c,l)
end
if not l.isFakeShowFireEffect then
l.isFakeShowFireEffect=true
table.insert(a.fakeFireHeroTable,l)
end
elseif not b.autoAttack and k then
b:addAngrySkillToQueue(k)
else
b:addAngrySkillToQueue(l)
end
end
end
for v=1,s do
u(v,b.teamArrayData.ret.atkTurn==2,j,o,"L53 fire angrySkill","L53")
u(v,b.teamArrayData.ret.atkTurn~=2,k,p,"L54 fire angrySkill","L54")
end
return c
end
function addAngrySkill(a,b)
b:undataTeamHeroAndEnemy()
if(a:addAngrySkillByRageQuene(b))then
if(not IS_SERVER and b.pvpCondition)then
a:getFireHero(b)
a:changeRageEffectType(true)
end
return
end
if(not b.autoAttack and b.rageQueue)then
b.autoAttack=true
end
local c=a:getFireHero(b)
local d=not b.pvpCondition
if b.pvpCondition then
a:changeRageEffectType(true)
end
if b.pvpCondition or(b.militaryCounsellor and#b.militaryCounsellor>0)then
local function e(a)
return(not d)or a.isMilitaryCounsellor
end
local f=b.currentSkillRole and b.currentSkillRole.isEnemy
local g,h=c[1],c[2]
if#c>1 then
if a.fireTeam~=nil then
if b.currentSkillRole.isFireFail then
if f==g.isEnemy and e(g)then
b:addAngrySkillToQueue(g)
elseif e(h)then
b:addAngrySkillToQueue(h)
end
else
if f==g.isEnemy and e(h)then
a.fireTeam=h.isEnemy
b:addAngrySkillToQueue(h)
elseif e(g)then
a.fireTeam=g.isEnemy
b:addAngrySkillToQueue(g)
end
end
elseif e(g)then
a.fireTeam=g.isEnemy
b:addAngrySkillToQueue(g)
end
elseif#c>0 and e(g)then
a.fireTeam=g.isEnemy
b:addAngrySkillToQueue(g)
end
end
end
function changeRageEffectType(a,b)
for c=#a.fakeFireHeroTable or{},1,-1 do
local d=a.fakeFireHeroTable[c]
if(b)then
sendNotification(g.fightNote.FN_UNDATAROLEEFFECT,d)
else
sendNotification(g.fightNote.FN_BEGINCOOLDOWN,{d.hid})
end
d:changeRageEffectType(b)
end
end
function getRoleOfEffectSkillAndArgs(a,b,c)
local d={}
for e,f in pairs(c)do
if(f.realAngry_atk and a:isFireRangeCureSkill(b,f)and f.SkillPower>=100 and not f.isWaiting and b:checkBuffStates(f,f.realAngry_atk)and f.numOfAngerSkill>0)then
table.insert(d,f)
end
end
return d
end
function isFireRangeCureSkill(a,b,c)
if(c.realAngry_atk.record.channel==3)then
local d=c.isEnemy and true or false
if(b:updataHealthPercent(d,0)>80)then
return false
end
end
return true
end
function isAddChild(a,b)
if((b.record.exit_when_act_failed or 0)==0)then
return true
end
if(b.skillData.arrReaction)then
for c,d in pairs(b.skillData.arrReaction)do
if(andBit(d.reType,1)==1)then
return true
end
end
end
return false
end
function handleFinalBuffer(a,b,c)
b.fightSkillManager:addAngrySkillByRageQuene(b)
b.fireRageType=0
FightUtils:fightLog("handleFinalBuffer,timeTag:",b.fireRageType)
FightUtils:fightTagLog("L55")
local d=b:getHeroByID(c.skillData.atk)
if((c.skillData.rage or 0)~=0)then
FightUtils:fightLog("attacker changeSavePower:",c.skillData.rage,d.hid)
FightUtils:fightTagLog("L56",c.skillData.rage,d.hid)
d:changeSavePower(c.skillData.rage)
end
if(c.record.channel==1 or c.record.channel==2)then
if not c["is_pet_skill"]then
b.currentSkillDemage=c.skillData.realHp
d.currentSkillDemageValue=c.skillData.realHp
end
end
for e=1,#c.skillData.arrReaction do
local f=b:getHeroByID(c.skillData.arrReaction[e].def)
local g=c.skillData.arrReaction[e]
b.currentTarget=f
f.currentSkillDemage=g.realHp
f.attacker=d
d.target=f
FightUtils:fightLog("finalBuffer:",f.hid)
FightUtils:fightTagLog("L59",f.hid)
if(not f:isDeath()and andBit(g.reType,1)==1)then
a:addBuff(b.round,b.currentSkillPosition,c.final_add_buffers,f,b.lastAttacker,c)
end
if(f:isDeath())then
d:updataNumOfKill(1)
end
f.isChiefTarget=false
b.currentTarget=nil
f.currentSkillDemage=nil
f.attacker=nil
d.target=nil
end
for h=1,#c.skillData.arrReaction do
local i=b:getHeroByID(c.skillData.arrReaction[h].def)
local j=c.skillData.arrReaction[h]
local k=j.rage
if(not i:isDeath()and(k or 0)~=0 and not d:checkBuffStates("is_aim_add_rage"))then
FightUtils:fightLog("target changeSavePower:",k,i.hid)
FightUtils:fightTagLog("L57",k,i.hid)
i:changeSavePower(k)
end
b.currentTarget=i
i.currentSkillDemage=j.realHp
FightUtils:fightLog("buffsEvents:",i.hid)
FightUtils:fightTagLog("L58",i.hid)
a:buffsEvents(b,i,j,c,h==1)
b.currentTarget=nil
i.currentSkillDemage=nil
end
if#b.angrySkillQueue>0 and b.angrySkillQueue[1]:isDeath()then
FightUtils:fightTagLog("L99")
b:removeFromAngrySkillToQueue()
b.skillIndex=b.skillIndex+1
a:addAngrySkill(b)
b.fireRageType=0
else
b:removeFromAngrySkillToQueue()
end
FightUtils:fightLog("handleFinalBuffer over")
FightUtils:fightTagLog("L60")
end
function beforeBuffsEvents(a,b,c,d,e)
if(e~=c.realAngry_atk and e~=c.realCom_atk)then
return
end
d.attacker=c
c.target=d
a:triggerBeforAttackEvents(b,e,b.lastAttacker,d)
d.attacker=nil
c.target=nil
sendNotification(g.fightNote.FN_REFREHESKILLPOWER)
end
function _dispatchAttackChannelEvents(a,b,c,d,e,f,h)
local i=g.buffConst
local function j(c,g)
a:sendTriggerEvent(b,i[c],d,d,e)
local h=not f and a:sendTriggerEvent(b,i[g],e,d,e)
end
local k=c.record.channel
if k==1 or k==2 then
j("BUFFFIRE_"..h.."ATTCKLATER_TIME","BUFFFIRE_"..h.."BEATTCK_TIME")
if k==1 then
j("BUFFFIRE_"..h.."PHYSICALATTCK_TIME","BUFFFIRE_"..h.."BEPHYSICALATTCK_TIME")
end
if k==2 then
j("BUFFFIRE_"..h.."MAGICATTCK_TIME","BUFFFIRE_"..h.."BEMAGICATTCK_TIME")
end
end
if k==3 then
j("BUFFFIRE_"..h.."ADDHEALTH_TIME","BUFFFIRE_"..h.."BEADDHEALTH_TIME")
end
if c==d.realAngry_atk or c==d.realCom_atk then
j("BUFFFIRE_"..h.."FIRESKILL_TIME","BUFFFIRE_"..h.."BEFIRESKILL_TIME")
local l=(h~="")and(h.."_")or""
if c==d.realCom_atk then
j("BUFFFIRE_"..h.."NORMALATTCK_TIME","BUFFFIRE_"..h.."BENORMALATTCK_TIME")
if k==1 or k==2 then
j("BUFFFIRE_"..l.."NORMALATTCK_ATTCK_TIME","BUFFFIRE_"..l.."NORMALATTCK_BEATTCK_TIME")
end
else
j("BUFFFIRE_"..h.."ANGERSKILLATTCK_TIME","BUFFFIRE_"..h.."BEANGERSKILLATTCK_TIME")
if k==1 or k==2 then
j("BUFFFIRE_"..l.."ANGERSKILLATTCK_ATTCK_TIME","BUFFFIRE_"..l.."ANGERSKILLATTCK_BEATTCK_TIME")
end
end
end
end
function triggerBeforAttackEvents(a,b,c,d,e)
a:_dispatchAttackChannelEvents(b,c,d,e,false,"BEFORE")
end
function buffsEvents(a,b,c,d,e,f)
local h=b:getHeroByID(e.skillData.atk)
c.attacker=h
h.target=c
a:triggerAttackOverEvents(b,e,b.lastAttacker,c,d,f)
c.attacker=nil
h.target=nil
if((e.record.channel==1 or e.record.channel==2)and(e==h.realAngry_atk or e==h.realCom_atk))then
g.buffManager.undateBuffCount(c,g.buffConst.BUFFFCOUNTTYPE_BEATTACK)
end
sendNotification(g.fightNote.FN_REFREHESKILLPOWER)
end
function triggerAttackOverEvents(a,b,c,d,e,f,h)
local i=e:isDeath()
if(i)then
c.skillData.rage=c.skillData.rage+f.killPower
f.killPower=nil
a:sendTriggerEvent(b,g.buffConst.BUFFFIRE_DEATH_BEFORE,e,d,e)
a:sendTriggerEvent(b,g.buffConst.BUFFFIRE_KILL_TIME,b.lastAttacker,d,e)
a:sendTriggerEvent(b,g.buffConst.BUFFFIRE_DEATH_TIME,e,d,e)
end
if(c~=d.realAngry_atk and c~=d.realCom_atk)then
return
end
a:_dispatchAttackChannelEvents(b,c,d,e,i,"")
if(c==d.realAngry_atk or c==d.realCom_atk)then
local j=false
local k=false
local l=true
local m=true
for n=1,#c.skillData.arrReaction do
local o=c.skillData.arrReaction[n]
local p=andBit(o.reType,1)==1 and true or false
j=j or p
local q=andBit(o.reType,4)==4 and true or false
k=k or q
local r=andBit(o.reType,1)==0 and true or false
l=l and r
local s=andBit(o.reType,2)==2 and true or false
m=m and s
end
if(j and h)then
a:sendTriggerEvent(b,g.buffConst.BUFFFIRE_HIT_TIME,d,d,e)
end
if(k and h)then
a:sendTriggerEvent(b,g.buffConst.BUFFFIRE_CRITICAL_TIME,d,d,e)
elseif(not k and h)then
a:sendTriggerEvent(b,g.buffConst.BUFFFIRE_NONCRITICAL_TIME,d,d,e)
end
if(l and h)then
a:sendTriggerEvent(b,g.buffConst.BUFFFIRE_BEDUCK_TIME,d,d,e)
end
if(l and h)then
a:sendTriggerEvent(b,g.buffConst.BUFFFIRE_BEPARRY_TIME,d,d,e)
end
if(not i)then
local t=andBit(f.reType,1)==0 and true or false
if(t)then
a:sendTriggerEvent(b,g.buffConst.BUFFFIRE_DUCK_TIME,e,d,e)
else
a:sendTriggerEvent(b,g.buffConst.BUFFFIRE_BEHIT_TIME,e,d,e)
end
local u=andBit(f.reType,2)==2 and true or false
if(u)then
a:sendTriggerEvent(b,g.buffConst.BUFFFIRE_PARRY_TIME,e,d,e)
end
local v=andBit(f.reType,4)==4 and true or false
if(v)then
a:sendTriggerEvent(b,g.buffConst.BUFFFIRE_BECRITICAL_TIME,e,d,e)
end
end
if((f.realHp or 0)~=0)then
a:sendTriggerEvent(b,g.buffConst.BUFFFIRE_HEALTH_CHANGE_TIME,e,d,e)
end
if((f.allHp or f.hp)or 0)~=0 then
if e and e:getChangeGildedEnergy()>0 then
a:sendTriggerEvent(b,g.buffConst.BUFFFIRE_GILDEDENERGY_CHANGE_TIME,e,d,e)
end
FightTeamAttrManager:checkAttrModifiedAndNotify("all_shield",e,d,e)
end
a:sendTriggerEvent(b,g.buffConst.BUFFFIRE_ANGER_POWER_CHANGE_TIME,nil,d,e)
end
end
function sendTriggerEvent(a,b,c,d,e,f,h)
LuaAssert(c,"触发事件为nil")
FightUtils:fightLog("event:",c)
if c==g.buffConst.BUFFFIRE_DEATH_BEFORE and d~=nil then
d:resetBuffState()
end
if(d==nil)then
b:undataTeamHeroAndEnemy()
for i=1,#b.heroTable do
g.buffManager.fireBuff(b.heroTable[i],c)
end
for j=1,#b.enemyTable do
g.buffManager.fireBuff(b.enemyTable[j],c)
end
else
if h then
b:undataTeamHeroAndEnemy()
if d.teamId==g.fightConst.FTT_SELF then
for k=1,#b.heroTable do
g.buffManager.fireBuff(b.heroTable[k],c)
end
else
for l=1,#b.enemyTable do
g.buffManager.fireBuff(b.enemyTable[l],c)
end
end
else
g.buffManager.fireBuff(d,c)
end
end
if c==g.buffConst.BUFFFIRE_DEATH_BEFORE and d~=nil then
g.buffManager.removeAllBuffsAndDeath(d,true)
end
if(not b.triggerSkillConditionMap[c])then
return
end
if c~=g.buffConst.BUFFFIRE_BEFORALLATTACKROUND_TIME and c~=g.buffConst.BUFFFIRE_ALLATTACKROUND_TIME and(not d)then
return
end
local m={}
m[3]=e
m[4]=f
m[5]=d
m[7]=e
m[8]=f
local n={}
if(c==g.buffConst.BUFFFIRE_DEATH_TIME)then
local o=d.heroUnit:checkTriggerSkills(c,d,d,b.currentSkillRole,f,e,f)
if(#o>0)then
table.insert(n,{d,o})
end
end
b:undataTeamHeroAndEnemy()
local function p(a)
for h=1,#a do
local i=a[h]
local j=i.heroUnit:checkTriggerSkills(c,i,(c~=g.buffConst.BUFFFIRE_BEFORALLATTACKROUND_TIME or c~=g.buffConst.BUFFFIRE_ALLATTACKROUND_TIME)
and d or i,b.currentSkillRole,f,e,f)
if#j>0 then
table.insert(n,{i,j})
end
end
end
p(b.heroTable)
p(b.enemyTable)
for q=1,#n do
local r=clone(m)
local s=n[q]
r[6]=s[1]
for t=1,#s[2]do
local u=s[2][t]
u.targetsMap=r
local v={s[1],u}
if u.triggerRound~=b.round then
u.triggerExecutedNum=0
u.triggerAttackRound=0
end
if b.lastSkill and(b.lastSkill.record.type==6 or b.lastSkill.record.type==7)and u.record.is_revive_skill~=1 then
FightUtils:fightLog("神兽技能相关，不可触发")
break
end
local w=u.triggerExecutedNum
if((u.record.round_execute or 100000)>w and b:checkBuffStates(s[1],u))then
FightUtils:fightLog("trigger the skill",s[1].hid,u.record.id)
FightUtils:fightTagLog("L61",s[1].hid,u.record.id)
u.triggerRound=b.round
u.triggerAttackRound=b.attackRoundNum
u.triggerExecutedNum=u.triggerExecutedNum+1
u:delExecuteCount()
if(u.record.motion_id)then
table.insert(b.currentTriggerMotionSkill,v)
else
table.insert(b.currentSkillAarray,v)
end
end
end
end
end
function addBuff(a,b,c,d,e,f,h)
for i=1,#d do
local j=d[i]
local k=1
if(type(d[i])=="table")then
j=d[i][1]
k=d[i][2]
end
g.buffManager.addBuff(e,f,j,b,c,h,k)
end
end
function removeBuff(a,b,c)
for d=1,#c.record.del_buffers_type do
local e=c.record.del_buffers_type[d][1]
local f=c.record.del_buffers_type[d][2]
if(e==1)then
g.buffManager.removeAllDebuffs(b,f)
elseif(e==2)then
g.buffManager.removeBuffsByState(b,f)
elseif(e==3)then
g.buffManager.removeDebuffsByOriginalID(b,f)
end
end
end end)
_R("game/battle/fight/fightManager/FightTeamAttrManager",function(...) module(...,seeall("lib.Class"),_PS)
EFFECT_ID={
["all_shield"]=392,
["all_attack_damage"]=393,
}
_ins=nil
_B(_M,"ins",951)
function initConfig(a)
if(IS_SERVER)then
a.initAllTeamEffect=function()end
a.updateAllTeamEffect=function()end
a.addEffect=function()end
a.clearAllEffect=function()end
a.setTeamBuffVisible=function()end
end
end
function initTeamAllAttr(a,b)
local c={}
c["all_shield"]=b.all_shield or 0
c["all_attack_damage"]=b.all_attack_damage or 0
return c
end
function resetHeroAllAttrs(a,b,c,d)
a._ownTeamAttrs=a:initTeamAllAttr(b.teamArrayData.arrTeam1[c].allHeroAttr or{})
a._enemyTeamAttrs=a:initTeamAllAttr(b.teamArrayData.arrTeam2[d].allHeroAttr or{})
a._ownInitialAttrs={}
a._enemyInitialAttrs={}
for e,f in pairs(a._ownTeamAttrs)do
a._ownInitialAttrs[e]=f
end
for g,h in pairs(a._enemyTeamAttrs)do
a._enemyInitialAttrs[g]=h
end
a:initConfig()
a:initAllTeamEffect()
end
function getOwnAllTeamAttrByHero(a,b)
if b.teamId==g.fightConst.FTT_SELF then
return a._ownTeamAttrs
else
return a._enemyTeamAttrs
end
end
function getEnemyAllTeamAttrByHero(a,b)
if b.teamId~=g.fightConst.FTT_SELF then
return a._ownTeamAttrs
else
return a._enemyTeamAttrs
end
end
function getOwnTeamAllAttr(a,b)return a._ownTeamAttrs[b]or 0 end
function getEnemyTeamAllAttr(a,b)return a._enemyTeamAttrs[b]or 0 end
function getOwnTeamAllAttrByHero(a,b,c)
if c.teamId==g.fightConst.FTT_SELF then
return a:getOwnTeamAllAttr(b)
else
return a:getEnemyTeamAllAttr(b)
end
end
function getEnemyTeamAllAttrByHero(a,b,c)
if c.teamId==g.fightConst.FTT_SELF then
return a:getEnemyTeamAllAttr(b)
else
return a:getOwnTeamAllAttr(b)
end
end
function changeOwnTeamAttr(a,b,c,d,e)
local f=0
local h=a._ownTeamAttrs[b]or 0
if d.teamId==g.fightConst.FTT_SELF then
if(a._ownTeamAttrs[b]or 0)+c<=0 then
f=(a._ownTeamAttrs[b]or 0)+c
a._ownTeamAttrs[b]=0
else
a._ownTeamAttrs[b]=math.floor((a._ownTeamAttrs[b]or 0)+c)
end
else
if(a._enemyTeamAttrs[b]or 0)+c<=0 then
f=(a._enemyTeamAttrs[b]or 0)+c
a._enemyTeamAttrs[b]=0
else
a._enemyTeamAttrs[b]=math.floor((a._enemyTeamAttrs[b]or 0)+c)
end
end
a:updateAllTeamEffect(b,d.teamId~=g.fightConst.FTT_SELF)
return math.floor(f)
end
function changeEnemyTeamAttr(a,b,c,d)
local e=0
if d.teamId==g.fightConst.FTT_SELF then
if(a._enemyTeamAttrs[b]or 0)+c<=0 then
e=(a._enemyTeamAttrs[b]or 0)+c
a._enemyTeamAttrs[b]=0
else
a._enemyTeamAttrs[b]=math.floor((a._enemyTeamAttrs[b]or 0)+c)
end
else
if(a._ownTeamAttrs[b]or 0)+c<=0 then
e=(a._ownTeamAttrs[b]or 0)+c
a._ownTeamAttrs[b]=0
else
a._ownTeamAttrs[b]=math.floor((a._ownTeamAttrs[b]or 0)+c)
end
end
a:updateAllTeamEffect(b,d.teamId~=g.fightConst.FTT_SELF)
return math.floor(e)
end
function getTeamAttrByStr(a,b,c)
local d=0
local e=_FIGHTLOGIC.heroTable
if c then
e=_FIGHTLOGIC.enemyTable
end
for f,g in pairs(e)do
d=d+g.maxHp
end
return d
end
function initAllTeamEffect(a)
for b,c in pairs(EFFECT_ID)do
a:updateAllTeamEffect(b,false)
a:updateAllTeamEffect(b,true)
end
end
function updateAllTeamEffect(a,b,c)
if not c then
a._allTeamEffectSelf=a._allTeamEffectSelf or{}
if not a._allTeamEffectSelf[b]and a:getOwnTeamAllAttr(b)>0 then
a._allTeamEffectSelf[b]=a:addEffect(b,false)
end
if a:getOwnTeamAllAttr(b)<=0 and a._allTeamEffectSelf[b]then
a._allTeamEffectSelf[b]:removeFromParentAndCleanup(true)
a._allTeamEffectSelf[b]=nil
end
else
a._allTeamEffectEnemy=a._allTeamEffectEnemy or{}
if not a._allTeamEffectEnemy[b]and a:getEnemyTeamAllAttr(b)>0 then
a._allTeamEffectEnemy[b]=a:addEffect(b,true)
end
if a:getEnemyTeamAllAttr(b)<=0 and a._allTeamEffectEnemy[b]then
a._allTeamEffectEnemy[b]:removeFromParentAndCleanup(true)
a._allTeamEffectEnemy[b]=nil
end
end
end
function addEffect(a,b,c,d)
local e=g.databaseManager.effectReader:getRowById(EFFECT_ID[b])
local f=g.config.fixSize.width
local h=e.effect
local i={}
i.type=g.modelConst.MT_EFFECT
i.motion_id=h
local j=g.actionDisplayManager:creatActionSprite(i)
_FIGHTLOGIC.fightScene.mainlayer:addChild(j)
if(e.id)then
j:setEffectInfo(e.id)
end
local k=e.hanging_point
local l=e.is_not_flip
local m=e.rand_offset
local n={x=0,y=0}
if(c)then
j:setScaleX(j:getScaleX()*-1)
end
if(m)then
if(m~=0)then
n.x=n.x+getDZJRandom(-m,m)
n.y=n.y+getDZJRandom(-m,m)
end
end
if(e.offset)then
if(c)then
n.x=e.offset[1]and n.x-e.offset[1]+f or n.x
else
n.x=e.offset[1]and n.x+e.offset[1]or n.x
end
n.y=e.offset[2]and n.y+e.offset[2]or n.y
end
j:setPosition(ccp(n.x,n.y))
if(not isNoPlay)then
j:playArmatureWithIndex(e.default_play or 0)
end
j:setZOrder(g.fightConst.MAXZORDER+1)
return j
end
function clearAllEffect(a)
if a._allTeamEffectSelf and a._allTeamEffectSelf~={}then
for b,c in pairs(a._allTeamEffectSelf)do
c:removeFromParentAndCleanup(true)
end
a._allTeamEffectSelf=nil
end
if a._allTeamEffectEnemy and a._allTeamEffectEnemy~={}then
for d,e in pairs(a._allTeamEffectEnemy)do
e:removeFromParentAndCleanup(true)
end
a._allTeamEffectEnemy=nil
end
end
function setTeamBuffVisible(a,b,c)
if b.teamId==g.fightConst.FTT_SELF then
if a._allTeamEffectSelf and a._allTeamEffectSelf~={}then
for d,e in pairs(a._allTeamEffectSelf)do
e:setVisible(c)
end
end
else
if a._allTeamEffectEnemy and a._allTeamEffectEnemy~={}then
for f,h in pairs(a._allTeamEffectEnemy)do
h:setVisible(c)
end
end
end
end
function hasAttrModified(a,b,c)
local d=0
local e=0
if c.teamId==g.fightConst.FTT_SELF then
d=a._ownTeamAttrs[b]or 0
e=(a._ownInitialAttrs and a._ownInitialAttrs[b])or 0
else
d=a._enemyTeamAttrs[b]or 0
e=(a._enemyInitialAttrs and a._enemyInitialAttrs[b])or 0
end
return d~=e,d<e
end
function checkAttrModifiedAndNotify(a,b,c,d)
local e,f=a:hasAttrModified(b,c)
if e then
if f then
if b=="all_shield"then
_FIGHTLOGIC.fightSkillManager:sendTriggerEvent(_FIGHTLOGIC,g.buffConst.BUFFFIRE_TEAM_SHIELD_CHANGE,c,d,c,true)
end
end
if c.teamId==g.fightConst.FTT_SELF then
a._ownInitialAttrs[b]=a._ownTeamAttrs[b]or 0
else
a._enemyInitialAttrs[b]=a._enemyTeamAttrs[b]or 0
end
return true
end
return false
end end)
_R("game/battle/fight/fightManager/GodAnimalSkillManager",function(...) module(...,seeall("game.battle.fight.fightManager.CompanionSkillManagerBase"),_PS)
_useTriggerRoundHistory=false
_wrapSingleSkill=false
function checkTriggerAllAngerInRoundSkill(a,b,c)
if not a._lastIsAngerSkill then
if c then c()end
return
end
a._lastIsAngerSkill=false
a:checkGodAnimalSkill(b,g.buffConst.BUFFFIRE_ALL_ANGER_IN_ROUND_TIME,c)
end
function checkGodAnimalSkill(a,b,c,d)
local e=b.teamArrayData.arrTeam1[b.currentHeroID]["arrGodAnimalSkill"]
local f=b.teamArrayData.arrTeam2[b.currentHeroID]["arrGodAnimalSkill"]
a:_startCompanionSkillSequence(b,e,f,c,d)
end
function _playGodAnimationSkill(a,b,c,d,e,f)
local h=#d>2 and 2 or#d
if h>0 then
local i=d[1].record.trigger_condition
for j=2,h do
if d[j].record.trigger_condition~=i then
Logger.showFatal("神兽技能的触发条件不一致，ID是："..d[1].id..", "..d[j].id)
break
end
end
if i==e then
local k=1
local l,m
for n=2,h do
l=d[n]
local o=(c and c["attrs"])and c["attrs"][146]or 0
m=l:getSuccessPer(nil,nil,nil,nil,nil,nil,o)
local p=m
m=a:getSkillChangePer(b,c,m)
if _G.ISFIGHTDEBUG then
g.alertSuspend:showAlert(string.format(lang("translate_4520"),p,m))
end
if fightRandomSeed:next(0,10000,"R_5")<m then
k=n
end
end
local q={}
local r=#d-2
if#d>2 then
a._curTriggerSkillIndex=3
a._curCbIndex=#d-3
for s=#d,3,-1 do
if s==3 then
q[r]=function()
b:sentSkill(c,d[#d],f,a)
end
else
q[r]=function(e)
local f=d[e._curTriggerSkillIndex]
e._curTriggerSkillIndex=e._curTriggerSkillIndex+1
e._curCbIndex=e._curCbIndex-1
b:sentSkill(c,f,q[e._curCbIndex+1],a)
end
end
r=r-1
end
end
local t=d[k]
if t.record.type==7 and d[3]then
b:sentSkill(c,t,q[#q],a)
else
b:sentSkill(c,t,f,a)
end
else
if f then f(a)end
end
else
if f then f(a)end
end
end
function getSkillChangePer(a,b,c,d)
if not c then
return d
end
local e=0
local f=b.teamArrayData.arrTeam1[b.currentHeroID]
local g=b.teamArrayData.arrTeam2[b.currentHeroID]
local h=f.arrHero[1]
local i=g.arrHero[1]
local j=tostring(a.skillIndex)
if h and c.teamId~=h.teamId then
e=(10000-(f["arrGodAnimalAngerPer"][j]or 0))/10000
end
if i and c.teamId~=i.teamId then
e=(10000-(g["arrGodAnimalAngerPer"][j]or 0))/10000
end
return d*math.min(math.max(e,0),1)
end end)
_R("game/battle/fight/fightManager/MilitarySkillManager",function(...) module(...,seeall("game.battle.fight.fightManager.CompanionSkillManagerBase"),_PS)
function checkMilitarySkill(a,b,c,d)
local e=_FIGHTLOGIC.round or 0
local f=b.teamArrayData.arrTeam1[b.currentHeroID]["militarySkill"]
local g=b.teamArrayData.arrTeam2[b.currentHeroID]["militarySkill"]
local h,i=a:_collectTriggeredRoundSkills(f,g)
if(h==nil or next(h)==nil)and(i==nil or next(i)==nil)then
if d then d()end
return
end
table.insert(a._hasTriggerRound,e)
a:_startCompanionSkillSequence(b,h,i,c,d)
end end)
_R("game/battle/fight/fightManager/SchemeSkillManager",function(...) module(...,seeall("game.battle.fight.fightManager.CompanionSkillManagerBase"),_PS)
function checkSchemeSkill(a,b,c,d)
local e=_FIGHTLOGIC.round or 0
local f,g={},{}
local h=b.teamArrayData.arrTeam1[b.currentHeroID]["schemeSkill"][e]
local i=b.teamArrayData.arrTeam2[b.currentHeroID]["schemeSkill"][e]
if h then
table.insert(f,h)
end
if i then
table.insert(g,i)
end
if(f==nil or next(f)==nil)and(g==nil or next(g)==nil)then
if d then d()end
return
end
a:_startCompanionSkillSequence(b,f,g,c,d)
end end)
_R("game/battle/fight/fightManager/SkillPowerManager",function(...) module(...,seeall("lib.Class"),_PS)
IS_COMMUNAL_POWER=true
config=g.databaseManager.battleConfigReader:getInfoById(1)
_heroPower=nil
_enemyPower=nil
_heroPowerMap=nil
_enemyPowerMap=nil
_B(_M,"ctor",149)
function change2SinglePower(a,b)IS_COMMUNAL_POWER=not b a:initData()end
function initData(a)
a._maxPower=100000000
if IS_COMMUNAL_POWER then
a._heroPower=config.default_rage
a._enemyPower=config.default_rage
else
a._heroPowerMap={}
a._enemyPowerMap={}
end
a._maxPower=config.rage_max
end
function setMaxPower(a,b,c,d)
a:_checkHidIsValid(d)
if IS_COMMUNAL_POWER then
if c then
a._enemyMaxPower=b
else
a._heroMaxPower=b
end
else
if c then
a._enemyMaxPowerMap=a._enemyMaxPowerMap or{}
a._enemyMaxPowerMap[d]=b
else
a._heroMaxPowerMap=a._heroMaxPowerMap or{}
a._heroMaxPowerMap[d]=b
end
end
end
function getMaxPower(a,b,c)
a:_checkHidIsValid(c)if IS_COMMUNAL_POWER then
if b then
return a._enemyMaxPower
else
return a._heroMaxPower
end
else
if b then
a._enemyMaxPowerMap=a._enemyMaxPowerMap or{}
return a._enemyMaxPowerMap[c]
else
a._heroMaxPowerMap=a._heroMaxPowerMap or{}
return a._heroMaxPowerMap[c]
end
end
return a._maxPower
end
_ins=nil
_B(_M,"ins",951)
function _checkHidIsValid(a,b)
if not IS_COMMUNAL_POWER and not b then
Logger.showFatal("非公用怒气条模式，hid不能传nil")
end
end
function setPower(a,b,c,d)
a:_checkHidIsValid(d)
if c then
if IS_COMMUNAL_POWER then
a._enemyPower=b
a._enemyPower=a._enemyPower>a:getMaxPower(c,d)and a:getMaxPower(c,d)or a._enemyPower
else
a._enemyPowerMap[d]=b
a._enemyPowerMap[d]=a._enemyPowerMap[d]>a:getMaxPower(c,d)and a:getMaxPower(c,d)or a._enemyPowerMap[d]
end
else
if IS_COMMUNAL_POWER then
a._heroPower=b
a._heroPower=a._heroPower>a:getMaxPower(c,d)and a:getMaxPower(c,d)or a._heroPower
else
a._heroPowerMap[d]=b
a._heroPowerMap[d]=a._heroPowerMap[d]>a:getMaxPower(c,d)and a:getMaxPower(c,d)or a._heroPowerMap[d]
end
end
end
function changeSavePower(a,b,c,d)
a:_checkHidIsValid(d)
if c then
if IS_COMMUNAL_POWER then
a._enemyPower=a:getPower(c,d)+b
a._enemyPower=a._enemyPower>a:getMaxPower(c,d)and a:getMaxPower(c,d)or a._enemyPower
else
local e=a:getPower(c,d)
a._enemyPowerMap[d]=e+b
a._enemyPowerMap[d]=a._enemyPowerMap[d]>a:getMaxPower(c,d)and a:getMaxPower(c,d)or a._enemyPowerMap[d]
end
else
if IS_COMMUNAL_POWER then
a._heroPower=a:getPower(c,d)+b
a._heroPower=a._heroPower>a:getMaxPower(c,d)and a:getMaxPower(c,d)or a._heroPower
else
local f=a:getPower(c,d)
a._heroPowerMap[d]=f+b
a._heroPowerMap[d]=a._heroPowerMap[d]>a:getMaxPower(c,d)and a:getMaxPower(c,d)or a._heroPowerMap[d]
end
end
end
function getPower(a,b,c)
a:_checkHidIsValid(c)
if b then
if IS_COMMUNAL_POWER then
return a._enemyPower
else
if a._enemyPowerMap[c]==nil then
a._enemyPowerMap[c]=config.default_rage
end
return a._enemyPowerMap[c]or 0
end
else
if IS_COMMUNAL_POWER then
return a._heroPower
else
if a._heroPowerMap[c]==nil then
a._heroPowerMap[c]=config.default_rage
end
return a._heroPowerMap[c]or 0
end
end
end
function checkHasEnoughPower(a,b,c,d)local e=a:getPower(c,d)return e>=b end end)
_R("game/battle/fight/fightManager/TopAnimalManager",function(...) module(...,seeall("lib.Class"),_PS)
function nextFightRound(a)a._lastIsAngerSkill=true end
function checkTriggerAllAngerInRoundSkill(a,b,c)
if not a._lastIsAngerSkill then
if c then c()end
return
end
a._lastIsAngerSkill=false
a:checkTopAnimalSkill(b,g.buffConst.BUFFFIRE_ALL_ANGER_IN_ROUND_TIME,c)
end
function checkTopAnimalSkill(a,b,c,d)
local e=b.heroTable[1]
local f=b.enemyTable[1]
local g=b.teamArrayData.arrTeam1[b.currentHeroID]["arrTopAnimalSkill"]
local h=b.teamArrayData.arrTeam2[b.currentHeroID]["arrTopAnimalSkill"]
if b.teamArrayData.ret.atkTurn==2 then
local i
i=e
e=f
f=i
i=g
g=h
h=i
end
a.skillIndex=0
a.maxSkillNum=#g
if#h>#g then
a.maxSkillNum=#h
end
a.arrSkill1=g
a.info1=e
a.arrSkill2=h
a.info2=f
a.logic=b
a.triggerTime=c
a.cb=d
a:_playNextGodAnimalSkill1()
end
function _playNextGodAnimalSkill1(a)
a.skillIndex=a.skillIndex+1
if a.skillIndex>a.maxSkillNum then
a.cb()
return
end
local b=a.arrSkill1[a.skillIndex]
if b then
a:_playGodAnimationSkill(a.logic,a.info1,b,a.triggerTime,a._playNextGodAnimalSkill2)
else
a:_playNextGodAnimalSkill2()
end
end
function _playNextGodAnimalSkill2(a)
local b=a.arrSkill2[a.skillIndex]
if b then
a:_playGodAnimationSkill(a.logic,a.info2,b,a.triggerTime,a._playNextGodAnimalSkill1)
else
a:_playNextGodAnimalSkill1()
end
end
function _playGodAnimationSkill(a,b,c,d,e,f)
local g=#d>2 and 2 or#d
if g>0 then
local h=d[1].record.trigger_condition
for i=2,g do
if d[i].record.trigger_condition~=h then
Logger.showFatal("神兽技能的触发条件不一致，ID是："..d[1].id..", "..d[i].id)
break
end
end
if h==e then
local j=1
local k,l
for m=2,g do
k=d[m]
local n=0
if c and c["attrs"]then
n=c["attrs"][146]
end
l=k:getSuccessPer(nil,nil,nil,nil,nil,nil,n)
if fightRandomSeed:next(0,10000,"R_5")<l then
j=m
end
end
local o=function()
local e=d[3]
b:sentSkill(c,e,f,a)
end
local p=d[j]
if p.record.type==12 and d[3]then
b:sentSkill(c,p,o,a)
else
b:sentSkill(c,p,f,a)
end
else
if f then f(a)end
end
else
if f then f(a)end
end
end end)
_R("game/battle/fight/shaders",function()return function(...) module(...,_PS)
DZJ_Shader_vert="                                           \n\
attribute vec4 a_position;                  \n\
attribute vec2 a_texCoord;                  \n\
attribute vec4 a_color;                     \n\
\n\
#ifdef GL_ES                                \n\
varying lowp vec4 v_fragmentColor;          \n\
varying mediump vec2 v_texCoord;            \n\
#else                                       \n\
varying vec4 v_fragmentColor;               \n\
varying vec2 v_texCoord;                    \n\
#endif                                      \n\
\n\
void main()                                 \n\
{                                           \n\
gl_Position = CC_MVPMatrix * a_position;\n\
v_fragmentColor = a_color;              \n\
v_texCoord = a_texCoord;                \n\
}                                           \n\
";
DZJ_Shader_vert2="														\n\
attribute vec4 a_position;								\n\
attribute vec4 a_color;									\n\
#ifdef GL_ES											\n\
varying lowp vec4 v_fragmentColor;						\n\
#else													\n\
varying vec4 v_fragmentColor;							\n\
#endif													\n\
\n\
void main()												\n\
{														\n\
gl_Position = CC_MVPMatrix * a_position;			\n\
v_fragmentColor = a_color;							\n\
}														\n\
";
DZJ_ShaderNormal_frag="											\n\
#ifdef GL_ES								\n\
precision lowp float;						\n\
#endif										\n\
\n\
varying vec4 v_fragmentColor;				\n\
varying vec2 v_texCoord;					\n\
uniform sampler2D CC_Texture0;				\n\
\n\
void main()									\n\
{											\n\
gl_FragColor = v_fragmentColor * texture2D(CC_Texture0, v_texCoord);			\n\
gl_FragColor = vec4(gl_FragColor.rgb * v_fragmentColor.a,gl_FragColor.a);\n\
}											\n\
";
DZJ_ShaderPanRed_frag="													\n\
#ifdef GL_ES										\n\
precision lowp float;								\n\
#endif												\n\
\n\
varying vec4 v_fragmentColor;						\n\
\n\
void main()											\n\
{\n\
    \n\
        float sizeScale = "..g.config.screenSize.width/1136*0.9999 ..";\n\
        float width = 1136. * sizeScale;\n\
        float height = "..g.config.screenSize.height*0.9999 ..";\n\
        float redSize = 25. * sizeScale;\n\
        float blackSize = (height - "..g.config.designSize.height*0.9999 .."* sizeScale)/2.;\n\
        blackSize =  max(0.,blackSize);\n\
        float a = 0.;\n\
        if(gl_FragCoord.x > width - redSize){\n\
            a = abs(gl_FragCoord.x - width + redSize)/redSize;\n\
        }\n\
        if(gl_FragCoord.x < redSize)\n\
        {\n\
            a = max(a,abs(gl_FragCoord.x - redSize)/redSize);\n\
        }\n\
        if(gl_FragCoord.y > height - redSize - blackSize){\n\
            a = max(a,abs(gl_FragCoord.y - height + redSize + blackSize)/redSize);\n\
        }\n\
        if(gl_FragCoord.y < redSize + blackSize)\n\
        a = max(a,abs(gl_FragCoord.y - redSize - blackSize)/redSize);\n\
        a = min(1.,a);\n\
        gl_FragColor = v_fragmentColor*vec4(1.,1.,1.,a);\n\
}\n\
";
DZJ_StoneShader_frag="                                           \n\
#ifdef GL_ES                                \n\
precision mediump float;                    \n\
#endif                                      \n\
\n\
varying vec4 v_fragmentColor;               \n\
varying vec2 v_texCoord;                    \n\
uniform sampler2D u_texture;                \n\
\n\
void main()                                 \n\
{                                           \n\
vec4 color1 = texture2D(u_texture, v_texCoord);\n\
float brightness = (color1.r + color1.g + color1.b) * (1. / 3.);\n\
float gray = (0.8) * brightness;\n\
gl_FragColor = vec4(gray, gray, gray, color1.a) * v_fragmentColor;\n\
gl_FragColor = vec4(gl_FragColor.rgb * v_fragmentColor.a,gl_FragColor.a);\n\
}\n\
";
DZJ_GrayShader_frag="                                           \n\
#ifdef GL_ES                                \n\
precision mediump float;                    \n\
#endif                                      \n\
\n\
varying vec4 v_fragmentColor;               \n\
varying vec2 v_texCoord;                    \n\
uniform sampler2D u_texture;                \n\
\n\
void main()                                 \n\
{                                           \n\
vec4 color1 = texture2D(u_texture, v_texCoord);\n\
float gray = 0.2126*color1.r + 0.7152*color1.g + 0.0722*color1.b;\n\
gl_FragColor = vec4(gray, gray, gray, color1.a)* v_fragmentColor;\n\
gl_FragColor = gl_FragColor* v_fragmentColor.a;\n\
}\n\
";
DZJ_ChangeColorShader_frag="                                           \n\
#ifdef GL_ES                                \n\
precision mediump float;                    \n\
#endif                                      \n\
\n\
varying vec4 v_fragmentColor;               \n\
varying vec2 v_texCoord;                    \n\
uniform sampler2D u_texture;                \n\
\n\
void main()                                 \n\
{                                           \n\
vec4 color1 = texture2D(u_texture, v_texCoord);\n\
float gray = (color1.r + color1.g + color1.b);\n\
gl_FragColor = vec4(gray, gray, gray, color1.a)* v_fragmentColor*v_fragmentColor.a;\n\
}\n\
";
DZJ_AddBrightShader_frag="                                           \n\
#ifdef GL_ES                                \n\
precision mediump float;                    \n\
#endif                                      \n\
\n\
varying vec4 v_fragmentColor;               \n\
varying vec2 v_texCoord;                    \n\
uniform sampler2D u_texture;                \n\
\n\
void main()                                 \n\
{                                           \n\
vec4 color1 = texture2D(u_texture, v_texCoord);\n\
if(color1.r + color1.g + color1.b < 1. && color1.a < 1. && color1.a > 0.05){\n\
color1 = color1*color1.a;\n\
}\n\
gl_FragColor = vec4(color1.r, color1.g, color1.b, color1.a)*1.15* v_fragmentColor*v_fragmentColor.a;\n\
}\n\
";
DZJ_WhiteColorShader_frag="                                           \n\
#ifdef GL_ES                                \n\
precision mediump float;                    \n\
#endif                                      \n\
\n\
varying vec4 v_fragmentColor;               \n\
varying vec2 v_texCoord;                    \n\
uniform sampler2D u_texture;                \n\
\n\
void main()                                 \n\
{                                           \n\
vec4 color1 = texture2D(u_texture, v_texCoord);\n\
float gray = 0.0;\n\
if(color1.a > 0.0)\n\
{\n\
gray = 1.0;\n\
}\n\
gl_FragColor = vec4(gray, gray, gray, color1.a)* v_fragmentColor*v_fragmentColor.a;\n\
}\n\
";
DZJ_outlineLightShader_frag="                                           \n\
#ifdef GL_ES                                \n\
precision mediump float;                    \n\
#endif                                      \n\
\n\
varying vec4 v_fragmentColor;               \n\
varying vec2 v_texCoord;                    \n\
uniform sampler2D u_texture;                \n\
\n\
void main()                                 \n\
{                                           \n\
float radius = 0.01;\n\
vec4 accum = vec4(0.0);\n\
vec4 normal = vec4(0.0);\n\
normal = texture2D(u_texture, vec2(v_texCoord.x, v_texCoord.y));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - radius, v_texCoord.y - radius));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + radius, v_texCoord.y - radius));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + radius, v_texCoord.y + radius));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - radius, v_texCoord.y + radius));\n\
accum += normal;\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - radius, v_texCoord.y));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + radius, v_texCoord.y));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x, v_texCoord.y - radius));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x, v_texCoord.y + radius));\n\
accum.a *= 1.0/4.0;\n\
accum =  v_fragmentColor * accum.a;\n\
normal = ( accum * (1.0 - normal.a)) + (normal * normal.a);\n\
gl_FragColor = v_fragmentColor.a * normal;\n\
}\n\
";
DZJ_outlineLightShader2_frag="                                           \n\
#ifdef GL_ES                                \n\
precision mediump float;                    \n\
#endif                                      \n\
\n\
varying vec4 v_fragmentColor;               \n\
varying vec2 v_texCoord;                    \n\
uniform sampler2D u_texture;                \n\
\n\
void main()                                 \n\
{                                           \n\
float radius = 0.02;\n\
vec4 normal = texture2D(u_texture, vec2(v_texCoord.x, v_texCoord.y));\n\
vec4 accum = normal;\n\
int u_pnum = 10;\n\
float diffx = 0.0;\n\
float diffy = 0.0;\n\
float diff_x = radius/float(u_pnum);\n\
float diff_Y = radius/float(u_pnum);\n\
int i=1;\n\
for(i=1; i<=u_pnum && accum.a < 0.1; i++ ){\n\
diffx = diff_x*float(i);\n\
diffy = diff_Y*float(i);\n\
accum = normal;\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - diffx, v_texCoord.y));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + diffx, v_texCoord.y));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x, v_texCoord.y + diffy));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x, v_texCoord.y - diffy));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - diffx*0.707, v_texCoord.y - diffy*0.707));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + diffx*0.707, v_texCoord.y - diffy*0.707));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + diffx*0.707, v_texCoord.y + diffy*0.707));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - diffx*0.707, v_texCoord.y + diffy*0.707));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - diffx*0.924, v_texCoord.y - diffy*0.382));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + diffx*0.924, v_texCoord.y - diffy*0.382));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + diffx*0.924, v_texCoord.y + diffy*0.382));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - diffx*0.924, v_texCoord.y + diffy*0.382));\n\
\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - diffx*0.382, v_texCoord.y - diffy*0.924));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + diffx*0.382, v_texCoord.y - diffy*0.924));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + diffx*0.382, v_texCoord.y + diffy*0.924));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - diffx*0.382, v_texCoord.y + diffy*0.924));\n\
\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - diffx*0.98, v_texCoord.y - diffy*0.195));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + diffx*0.98, v_texCoord.y - diffy*0.195));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + diffx*0.98, v_texCoord.y + diffy*0.195));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - diffx*0.98, v_texCoord.y + diffy*0.195));\n\
\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - diffx*0.195, v_texCoord.y - diffy*0.98));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + diffx*0.195, v_texCoord.y - diffy*0.98));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + diffx*0.195, v_texCoord.y + diffy*0.98));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - diffx*0.195, v_texCoord.y + diffy*0.98));\n\
\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - diffx*0.831, v_texCoord.y - diffy*0.556));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + diffx*0.831, v_texCoord.y - diffy*0.556));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + diffx*0.831, v_texCoord.y + diffy*0.556));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - diffx*0.831, v_texCoord.y + diffy*0.556));\n\
\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - diffx*0.556, v_texCoord.y - diffy*0.831));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + diffx*0.556, v_texCoord.y - diffy*0.831));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x + diffx*0.556, v_texCoord.y + diffy*0.831));\n\
accum += texture2D(u_texture, vec2(v_texCoord.x - diffx*0.556, v_texCoord.y + diffy*0.831));\n\
}\n\
\n\
accum.a = 1.0 - float(i - 1)/float(u_pnum);\n\
accum.rgb =  v_fragmentColor.rgb * accum.a;\n\
normal = ( accum * (1.0 - normal.a)) + (normal * normal.a);\n\
gl_FragColor = v_fragmentColor.a * normal;\n\
}\n\
";
DZJ_lightShader_frag="                                           \n\
#ifdef GL_ES                                \n\
precision mediump float;                    \n\
#endif                                      \n\
\n\
varying vec4 v_fragmentColor;               \n\
varying vec2 v_texCoord;                    \n\
uniform sampler2D u_texture; \n\
const float blurSize = 1.0/512.0;\n\
const float intensity = 0.35;\n\
\n\
void main()                                 \n\
{                                           \n\
vec4 sum = vec4(0);\n\
vec2 texcoord = v_texCoord.xy;\n\
int j;\n\
int i;\n\
//thank you! http://www.gamerendering.com/2008/10/11/gaussian-blur-filter-shader/ for the\n\
//blur tutorial\n\
// blur in y (vertical)\n\
// take nine samples, with the distance blurSize between them\n\
sum += texture2D(u_texture, vec2(v_texCoord.x - 4.0*blurSize, v_texCoord.y)) * 0.05;\n\
sum += texture2D(u_texture, vec2(v_texCoord.x - 3.0*blurSize, v_texCoord.y)) * 0.09;\n\
sum += texture2D(u_texture, vec2(v_texCoord.x - 2.0*blurSize, v_texCoord.y)) * 0.12;\n\
sum += texture2D(u_texture, vec2(v_texCoord.x - blurSize, v_texCoord.y)) * 0.15;\n\
sum += texture2D(u_texture, vec2(v_texCoord.x, texcoord.y)) * 0.16;\n\
sum += texture2D(u_texture, vec2(v_texCoord.x + blurSize, v_texCoord.y)) * 0.15;\n\
sum += texture2D(u_texture, vec2(v_texCoord.x + 2.0*blurSize, v_texCoord.y)) * 0.12;\n\
sum += texture2D(u_texture, vec2(v_texCoord.x + 3.0*blurSize, v_texCoord.y)) * 0.09;\n\
sum += texture2D(u_texture, vec2(v_texCoord.x + 4.0*blurSize, v_texCoord.y)) * 0.05;\n\
// blur in y (vertical)\n\
// take nine samples, with the distance blurSize between them\n\
sum += texture2D(u_texture, vec2(v_texCoord.x, v_texCoord.y - 4.0*blurSize)) * 0.05;\n\
sum += texture2D(u_texture, vec2(v_texCoord.x, v_texCoord.y - 3.0*blurSize)) * 0.09;\n\
sum += texture2D(u_texture, vec2(v_texCoord.x, v_texCoord.y - 2.0*blurSize)) * 0.12;\n\
sum += texture2D(u_texture, vec2(v_texCoord.x, v_texCoord.y - blurSize)) * 0.15;\n\
sum += texture2D(u_texture, vec2(v_texCoord.x, v_texCoord.y)) * 0.16;\n\
sum += texture2D(u_texture, vec2(v_texCoord.x, v_texCoord.y + blurSize)) * 0.15;\n\
sum += texture2D(u_texture, vec2(v_texCoord.x, v_texCoord.y + 2.0*blurSize)) * 0.12;\n\
sum += texture2D(u_texture, vec2(v_texCoord.x, v_texCoord.y + 3.0*blurSize)) * 0.09;\n\
sum += texture2D(u_texture, vec2(v_texCoord.x, v_texCoord.y + 4.0*blurSize)) * 0.05;\n\
//increase blur with intensity!\n\
gl_FragColor = sum*intensity + texture2D(u_texture, v_texCoord);\n\
return;\n\
}\n\
";
DZJ_Invisible_frag="                                           \n\
#ifdef GL_ES                                \n\
precision mediump float;                    \n\
#endif                                      \n\
\n\
varying vec4 v_fragmentColor;               \n\
varying vec2 v_texCoord;                    \n\
uniform sampler2D u_texture;                \n\
\n\
void main()                                 \n\
{                                           \n\
gl_FragColor = texture2D(u_texture, v_texCoord);                          \n\
float gray = (gl_FragColor.r + gl_FragColor.g + gl_FragColor.b) * (1.0 / 3.0);              \n\
gl_FragColor = vec4(gray * 0.9, gray * 1.2, gray * 0.8, gl_FragColor.a * (gray + 0.1)) * v_fragmentColor;     \n\
gl_FragColor = vec4(gl_FragColor.rgb * v_fragmentColor.a,gl_FragColor.a);\n\
}                                                                                               \n\
";
DZJ_SoulShader_frag="                                           \n\
#ifdef GL_ES                                \n\
precision mediump float;                    \n\
#endif                                      \n\
\n\
varying vec4 v_fragmentColor;               \n\
varying vec2 v_texCoord;                    \n\
uniform sampler2D u_texture;                \n\
\n\
void main()                                 \n\
{                                           \n\
gl_FragColor = texture2D(u_texture, v_texCoord);                          \n\
float gray = (gl_FragColor.r + gl_FragColor.g + gl_FragColor.b) * (1.0 / 3.0)*1.5;              \n\
gl_FragColor = vec4(gray, gray, gray, gl_FragColor.a * (gray)*0.5) * v_fragmentColor;     \n\
gl_FragColor = vec4(gl_FragColor.rgb * v_fragmentColor.a,gl_FragColor.a);\n\
}                                                                                               \n\
";
DZJ_IceShader_frag="                                           \n\
#ifdef GL_ES                                \n\
precision mediump float;                    \n\
#endif                                      \n\
\n\
varying vec4 v_fragmentColor;               \n\
varying vec2 v_texCoord;                    \n\
uniform sampler2D u_texture;                \n\
\n\
void main()                                 \n\
{                                           \n\
vec4 color1 = texture2D(u_texture, v_texCoord);\n\
float brightness = (color1.r + color1.g + color1.b) * (1. / 3.);\n\
float gray = (1.1)*brightness;\n\
color1 = vec4(gray, gray, gray, color1.a)*vec4(0.8,1.2,1.4,1);\n\
gl_FragColor =color1 * v_fragmentColor;\n\
gl_FragColor = vec4(gl_FragColor.rgb * v_fragmentColor.a,gl_FragColor.a);\n\
}\n\
";
DZJ_PoisonShader_frag="                                           \n\
#ifdef GL_ES                                \n\
precision mediump float;                    \n\
#endif                                      \n\
\n\
varying vec4 v_fragmentColor;               \n\
varying vec2 v_texCoord;                    \n\
uniform sampler2D u_texture;                \n\
\n\
void main()                                 \n\
{                                           \n\
gl_FragColor = texture2D(u_texture, v_texCoord);  \n\
gl_FragColor.r *= 0.8;                                              \n\
gl_FragColor.r += 0.08 * gl_FragColor.a;                            \n\
gl_FragColor.g *= 0.8;                                              \n\
gl_FragColor.b *= 0.8;                                              \n\
gl_FragColor.g += 0.2 * gl_FragColor.a;                             \n\
gl_FragColor = vec4(gl_FragColor.rgb * v_fragmentColor.a,gl_FragColor.a) * v_fragmentColor;\n\
}\n\
";
DZJ_VanishShader_frag="                                           \n\
#ifdef GL_ES                                \n\
precision mediump float;                    \n\
#endif                                      \n\
\n\
varying vec4 v_fragmentColor;               \n\
varying vec2 v_texCoord;                    \n\
uniform sampler2D u_texture;                \n\
\n\
void main()                                 \n\
{                                           \n\
gl_FragColor = texture2D(u_texture, v_texCoord);\n\
float gray = (gl_FragColor.r + gl_FragColor.g + gl_FragColor.b) * (1.0 / 3.0);\n\
gl_FragColor = vec4(gray * 0.8, gray * 0.8, gray * 0.8, gl_FragColor.a * (gray + 0.1)) * v_fragmentColor;\n\
gl_FragColor = vec4(gl_FragColor.rgb * v_fragmentColor.a,gl_FragColor.a);\n\
}\n\
";
DZJ_BanishShader_frag="                                           \n\
#ifdef GL_ES                                \n\
precision mediump float;                    \n\
#endif                                      \n\
\n\
varying vec4 v_fragmentColor;               \n\
varying vec2 v_texCoord;                    \n\
uniform sampler2D u_texture;                \n\
\n\
void main()                                 \n\
{                                           \n\
gl_FragColor = vec4(0,0,0,0);\n\
}\n\
";
local registShader={{DZJ_Shader_vert,DZJ_ShaderNormal_frag},{DZJ_Shader_vert,DZJ_StoneShader_frag},{DZJ_Shader_vert,DZJ_GrayShader_frag},{DZJ_Shader_vert,DZJ_ChangeColorShader_frag},{DZJ_Shader_vert,DZJ_Invisible_frag},{DZJ_Shader_vert,DZJ_SoulShader_frag},{DZJ_Shader_vert,DZJ_IceShader_frag},{DZJ_Shader_vert,DZJ_PoisonShader_frag},{DZJ_Shader_vert,DZJ_VanishShader_frag},{DZJ_Shader_vert,DZJ_BanishShader_frag},{DZJ_Shader_vert2,DZJ_ShaderPanRed_frag},{DZJ_Shader_vert,DZJ_WhiteColorShader_frag},{DZJ_Shader_vert,DZJ_lightShader_frag},{DZJ_Shader_vert,DZJ_outlineLightShader_frag},{DZJ_Shader_vert,DZJ_outlineLightShader2_frag},{DZJ_Shader_vert,DZJ_AddBrightShader_frag}}
function loadCustomShader()
local a=CCNode:create()
for b=1,#registShader do
if a.setShaderWithVertexShaderByteArray then a:setShaderWithVertexShaderByteArray(registShader[b][1],registShader[b][2])end
end
end end end,true)
_R("game/battle/skill/BaseSkill",function(...) module(...,seeall("lib.Class"),_PS)
SecurityInt=_RS"security.SecurityInt"
record=nil
id=nil
level=nil
attrs=nil
jointSkill_angry_atk_addition={}
skill_damage_add={}
child_skills=nil
pre_add_buffers=nil
final_add_buffers=nil
is_pet_skill=nil
base_execute_count=nil
function init(a)a:initAttrs()a.base_execute_count=a.record["execute_count"]or 9999 end
function initAttrs(a)
a.attrs={}
for b=1,30 do
a.attrs[b]=0
end
for c,d in ipairs(a.record["attribute_init"])do
local e,f=d[1],d[2]
a.attrs[e]=f
end
for g,h in ipairs(a.record["attribute_grow"])do
local i,j=h[1],h[2]
local k=a.attrs[i]
a.attrs[i]=k+j*(a.level-1)
end
for l,m in pairs(a.jointSkill_angry_atk_addition)do
local n=tonumber(l)
if n then
local o=a.attrs[n]
a.attrs[n]=o+m
end
end
for p,q in pairs(a.skill_damage_add)do
local r=tonumber(p)
if r then
local s=a.attrs[r]
a.attrs[r]=s+q
end
end
end
function getAttr(a,b)return a.attrs[b]end
_B(_M,"setAttr",2)
function getSuccessPer(a,b,c,d,e,f,g,h)
if(a.record["act_success_lua"])then
return a.record["act_success_lua"](b,c,d,e,f,g,{["skillLevel"]=a.level},h)
end
return 10000
end
function getValid(a,b,c)
if(a.record["act_valid_lua"])then
return a.record["act_valid_lua"](b,c)
end
return true
end
_B(_M,"getTriggerSuccess",101)
function replaceRecordKeyBySkillDisplay(a,b)
if(a.record["is_use_self_display"]==1)then
return
end
local c=g.databaseManager.skillDisplayReader:getRowById(b)
local d=g.databaseManager.skillDisplayReader.columnNames
for e,f in pairs(d)do
if(f~="template_name"and f~="id"and f~="jointskill_display")then
a.record[f]=c[f]
end
if f=="jointskill_display"and c[f][1]==9999 then
a.record[f]={}
end
end
end
function getChildSkillSuccess(a)
if(a.base_execute_count<=0)then
return false
end
a:delChildExecuteCount()
return true
end
function delChildExecuteCount(a)
if(a.base_execute_count>0)then
a.base_execute_count=a.base_execute_count-1
end
end
function isReverseSkill(a)
local b=false
if a.record["is_revive_skill"]==1 then
if a.base_execute_count>0 then
b=true
end
end
return b
end end)
_R("game/battle/skill/SKillTrigger",function(...) module(...,seeall("game.battle.skill.BaseSkill"),_PS)
trigger_target_range_map=nil
execute_count=nil
TRIGGER_TYPE={
BINGFU=1,
SHENSHOU=2,
OTHER=3
}
function init(a)super.init(a)a.execute_count=a.record["execute_count"]or 9999 end
function delExecuteCount(a)
if(a.execute_count>0)then
a.execute_count=a.execute_count-1
end
end
function getTriggerSuccess(a,b,c,d,e,f,h,i)
if(a.execute_count<=0)then
return false
end
if(d==nil)then
return false
end
if(d and a.trigger_target_range_map[d]==nil)then
return false
end
if(a.record["trigger_condition"]==b)then
if(a.record["trigger_condition_lua"])then
return a.record["trigger_condition_lua"](c and c:getAttrs(),d and d:getAttrs(),
e and e:getAttrs(),f and f:getAttrs(),
h and h:getAttrs(),i and i:getAttrs())
end
local j=a:getSuccessPer(c and c:getAttrs(),f and f:getAttrs(),
e and e:getAttrs(),f and f:getAttrs(),h and h:getAttrs(),i and i:getAttrs())
local k=a:getExtraPerBySkill(c,d,e,f,h,i)
if _G.ISFIGHTDEBUG then
g.alertSuspend:showAlert(string.format(lang("translate_4540"),j,j-k))
end
local l=true and(fightRandomSeed:next(0,10000,"R_5")<(j-k))
return l
end
return false
end
function borrowKeys(a,b,c)
for d,e in ipairs(c)do
a.record[e]=b[e]
end
a:initAttrs()
end
function borrowInfo(a,b)
a.child_skills=b.child_skills
a.pre_add_buffers=b.pre_add_buffers
a.final_add_buffers=b.final_add_buffers
end
function getSkillType(a)
local b=a.record["damage_type"]or 0
if b>0 and b<=5 then
return TRIGGER_TYPE.BINGFU
elseif b==101 then
return TRIGGER_TYPE.OTHER
end
end
function getIndexByPosition(a,b)return(math.floor(b/5)-1)*3+b%5 end
function getExtraPerBySkill(a,b,c,d,e,f,g)
local h=0
if not b then
return h
end
if TRIGGER_TYPE.BINGFU==a:getSkillType()then
local i=_FIGHTLOGIC.teamArrayData.arrTeam1[_FIGHTLOGIC.currentHeroID]["arrBingFuPer"]
local j=_FIGHTLOGIC.teamArrayData.arrTeam2[_FIGHTLOGIC.currentHeroID]["arrBingFuPer"]
local k=_FIGHTLOGIC.teamArrayData.arrTeam1[_FIGHTLOGIC.currentHeroID].arrHero[1]
local l=_FIGHTLOGIC.teamArrayData.arrTeam2[_FIGHTLOGIC.currentHeroID].arrHero[1]
if k and b.teamId~=k.teamId then
h=i[tostring(a:getIndexByPosition(b.position))]or 0
end
if l and b.teamId~=l.teamId then
h=j[tostring(a:getIndexByPosition(b.position))]or 0
end
return h
else
return h
end
end end)
_R("game/battle/skill/SkillFactory",function(...) module(...,seeall("lib.Class"),_PS)
BaseSkill=require("game.battle.skill.BaseSkill")
SKillTrigger=require("game.battle.skill.SKillTrigger")
SkillGodAnimal=require("game.battle.skill.SkillGodAnimal")
SkillTopAnimal=require("game.battle.skill.SkillTopAnimal")
classMap={}
classMap[1]=BaseSkill
classMap[2]=BaseSkill
classMap[3]=SKillTrigger
classMap[5]=BaseSkill
classMap[6]=SkillGodAnimal
classMap[7]=SkillGodAnimal
classMap[8]=SkillGodAnimal
classMap[9]=BaseSkill
classMap[10]=BaseSkill
classMap[11]=SkillTopAnimal
classMap[12]=SkillTopAnimal
classMap[13]=SkillTopAnimal
classMap[14]=BaseSkill
_B(_M,"ins",951)
function creatSkill(a,b,c)
local d=b[1]
local e=b[2]
local f=g.databaseManager.skillReader:getRecord(d)
if(f["type"]==nil)then
Logger.showFatal("skill的type为nil")
end
local h=classMap[f["type"]]
local i=h:new()
i["id"]=d
i["record"]=f
i["level"]=e or 1
i["child_skills"]=a:_creatChildSkills(b[3]or{},f)
i["pre_add_buffers"]=a:_creatPreAddBuffers(b[4]or{},f,i["level"])
i["final_add_buffers"]=a:_creatFinalAddBuffers(b[5]or{},f,i["level"])
i["fight_force"]=c
i["jointSkill_angry_atk_addition"]=b[6]or{}
i["skill_damage_add"]=b[7]or{}
local j=0
if#f.phase_coef>0 then
for k,l in pairs(f.phase_coef)do
j=j+l
end
else
j=10000
end
i["phase_coef_sum"]=j
a:_checkSkillFatal(f)
i:init()
return i
end
function _checkSkillFatal(a,b)
if not g.openTest then
if#b.phase_coef>0 then
local c=0
for d,e in pairs(b.phase_coef)do
c=c+e
end
if c~=10000 then
Logger.showFatal("配置错误，skill 的 phase_coef的总和不为10000，id："..b.id.."，总和："..c)
end
end
end
end
function _creatPreAddBuffers(a,b,c,d)
local e={}
local f=a:getBuffDefaultLevel(c["type"],d)
for g,h in ipairs(c["pre_add_buffers"])do
table.insert(e,{h,f})
end
for i,j in ipairs(b)do
local k,l=j[1],j[2]
table.insert(e,{k,l})
end
return e
end
function _creatFinalAddBuffers(a,b,c,d)
local e={}
local f=a:getBuffDefaultLevel(c["type"],d)
for g,h in ipairs(c["final_add_buffers"])do
table.insert(e,{h,f})
end
for i,j in ipairs(b)do
local k,l=j[1],j[2]
table.insert(e,{k,l})
end
return e
end
function _creatChildSkills(a,b,c)
local d={}
for e,f in ipairs(c["child_skill_id"])do
table.insert(d,{f,1})
end
for h,i in ipairs(b)do
table.insert(d,i)
end
local j={}
for k,l in ipairs(d)do
local m,n=l[1],l[2]
local o=BaseSkill:new()
local p=g.databaseManager.skillReader:getRecord(m)
o["id"]=m
o["record"]=p
o["level"]=n
local q=o["level"]
local r={}
for s,t in ipairs(p["pre_add_buffers"])do
table.insert(r,{t,q})
end
local u={}
for v,w in ipairs(p["final_add_buffers"])do
table.insert(u,{w,q})
end
o["child_skills"]={}
o["pre_add_buffers"]=r
o["final_add_buffers"]=u
o:init()
table.insert(j,o)
end
return j
end
function getBuffDefaultLevel(a,b,c)
if(b==1 or b==2)then
return 1
else
return c
end
end end)
_R("game/battle/skill/SkillGodAnimal",function(...) module(...,seeall("game.battle.skill.BaseSkill"),_PS)godAnimalUnit=nil
_B(_M,"initAttrs",7346) end)
_R("game/battle/skill/SkillTopAnimal",function(...) module(...,seeall("game.battle.skill.BaseSkill"),_PS)topAnimalUnit=nil
_B(_M,"initAttrs",7346) end)
_R("game/battle/test/FightNumberCell",function(...) module(...,_SU"BaseListViewCell",_PS)
function setData(a,b,c)
super.setData(a,b,c)
if not a.label then
a.label=Label:create()
a.label:setFontSize(26)
a.label:setAnchorPoint(ccp(0,0))
a:addChild(a.label)
a.label:setPositionX(80)
a.label:setColor(ccc3(0xbf,0xa2,0x75))
g.util.addLabelStrokeHex(a.label,"000000")
end
local d=b[1]
if b[2]then
if b[1]>1000 then
d=b[2].."="..b[3]
else
d=g.databaseManager.affixReader:getRowById(b[1])["display_name"].."="..b[2]
end
end
a.label:setText(d)
end end)
_R("game/battle/test/FightNumberPanel",function()return function(...) module(...,_SU"BasePanel",_PS)
FightProxy=require("game.battle.fight.FightProxy"):ins()
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
FightNumberCell=require("game.battle.test.FightNumberCell")
FightTeamAttrManager=require("game.battle.fight.fightManager.FightTeamAttrManager"):ins()
local win_w=g.config.fixSize.width
local win_h=g.config.fixSize.height
local imagePath="gameImage/fightImage/"
LEFT=1
RIGHT=2
MAX_SCREEN=4
SCREEN_ARR={
[1]={1,111,4,5,114,115,9,109,156,157,6,7,8,11,14,15,19},
[2]={32,33,55,56,34,37,35,38,57,58,98,99,100,101,151,152,36,39,40,27,28,29,30,31},
[3]={51,52,53,54,47,48,140,141,49,50,138,139,59,60,61,62,63,64,65,66,149,154,158,160,161,162,163,168,159,164,165,166,167,169,155,150,9},
[4]={121,122,123,124,125,126,127,128,129,130,131,132,133,134,153}
}
SCREENNAME={
[1]="普通",
[2]="高级",
[3]="超级",
[4]="抗性"
}
function dispose(a)a.attrsListView:dispose(a)a.buffListView:dispose(a)end
function getName(a)return g.panelNameConst.fightNumberPanel end
_B(_M,"ctor",1599)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_test_main")
a:addWidget(a.panel)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.heroName=Label:create()
a.heroName:setFontSize(26)
a.heroName:setPosition(ccp(500,500))
a:addChild(a.heroName)
a.attrsListView=ListViewWithBaseCellAdapter:new()
a.attrsListView:regUI(a.panel:getUIByName("ListView_attrs"),FightNumberCell,30,3)
a.buffListView=ListViewWithBaseCellAdapter:new()
a.buffListView:regUI(a.panel:getUIByName("ListView_buff"),FightNumberCell,30,3)
a:createSortAffix()
a:createInputBox()
a:createStepBtn()
end
function createSortAffix(a)
a._curType=0
a._screen={}
a.screenName=Label:create()
a.screenName:setFontSize(26)
a.screenName:setPosition(ccp(500,300))
a:addChild(a.screenName)
for b=1,MAX_SCREEN do
a._screen[b]={}
for c,d in pairs(SCREEN_ARR[b])do
a._screen[b][d]=true
end
local e=Button:create()
e:loadTextureNormal(string.format("%sbutton/public_button_zhongqiu1.png",g.resPathConst.PublicSource))
local function f(c,d)
if d==TOUCH_EVENT_ENDED then
a:sortClickFunc(b)
end
end
e:addTouchEventListener(f)
e:setPosition(ccp(410+110*math.ceil(b/2),545+50*math.ceil(b%2)))
e:setTitleText(SCREENNAME[b])
e:setTitleFontSize(20)
e:setScale(0.6)
a.panel:addChild(e)
end
end
function createInputBox(a)
local b=CCSizeMake(400,30)
local c=CCSizeMake(b.width,b.height)
local d=g.resPathConst.PublicSource.."bg/public_bg_inputBg.png"
a.inputBox=CCEditBox:create(c,CCScale9Sprite:create(d))
a.inputBox:setAnchorPoint(CCPoint(0,0));
a.inputBox:setPlaceHolder("输入要查找buff的id")
a.inputBox:setPlaceholderFontColor(ccc3(0xce,0xba,0xad))
a.inputBox:setFontColor(ccc3(0xff,0xff,0xff))
a.inputBox:setMaxLength(50)
a.inputBox:setInputFlag(kEditBoxInputFlagInitialCapsWord)
a.inputBox:setReturnType(kKeyboardReturnTypeSend)
a.inputBox:setTouchPriority(-128)
a.inputBox:setPosition(ccp(500,370))
a.panel:addNode(a.inputBox)
local e=Button:create()
e:loadTextureNormal(string.format("%sbutton/public_button_zhongqiu1.png",g.resPathConst.PublicSource))
local function f(b,c)
if c==TOUCH_EVENT_ENDED then
a:findBuffId()
end
end
e:addTouchEventListener(f)
e:setPosition(ccp(600,320))
e:setTitleText("查找")
e:setTitleFontSize(20)
e:setScale(0.6)
a.panel:addChild(e)
end
function findBuffId(a)
local b=a.inputBox:getText()
local c,d,e="不存在","数量:0","护盾值:0"
for f,g in pairs(a._buffIdData)do
if tostring(g.buffDataId)==b then
c="存在"
end
end
for h,i in pairs(a._buffState)do
if tostring(i.buffid)==b then
d="数量:"..i.num
end
end
if a._curHero and a._curHero.numshields then
local j=a._curHero:getAllShieldNum()
e="护盾值:"..j
end
a.inputBox:setText(c..b..","..d..","..e)
end
function sortClickFunc(a,b)
if a._curType==b then
a._curType=0
else
a._curType=b
end
if a._curHero then
a:showAttr(a._curHero)
end
a.screenName:setText(SCREENNAME[a._curType])
end
function createStepBtn(a)
a.debugBtn=require("ui.Button"):new{
bgs={imagePath.."nextStep.png",imagePath.."nextStep.png"},
title="单步调试"}
a.debugBtn:setAnchorPoint(ccp(1,1))
a.debugBtn:setPosition(ccp(win_w*0.7,win_h*0.95))
a.panel:addChild(a.debugBtn)
a:registerTouchEvent(a.debugBtn,function()
FightUtils:stepDebug(_FIGHTLOGIC)
end)
end
function createTabEvent(a)
local b={}
b["Button_close"]=function()a:close()end
b["Button_1"]=function()a:showHeroInfo(6,LEFT)end
b["Button_2"]=function()a:showHeroInfo(7,LEFT)end
b["Button_3"]=function()a:showHeroInfo(8,LEFT)end
b["Button_4"]=function()a:showHeroInfo(11,LEFT)end
b["Button_5"]=function()a:showHeroInfo(12,LEFT)end
b["Button_6"]=function()a:showHeroInfo(13,LEFT)end
b["Button_7"]=function()a:showHeroInfo(6,RIGHT)end
b["Button_8"]=function()a:showHeroInfo(7,RIGHT)end
b["Button_9"]=function()a:showHeroInfo(8,RIGHT)end
b["Button_10"]=function()a:showHeroInfo(11,RIGHT)end
b["Button_11"]=function()a:showHeroInfo(12,RIGHT)end
b["Button_12"]=function()a:showHeroInfo(13,RIGHT)end
return b
end
_B(_M,"createTabSound",1930)
function showHeroInfo(a,b,c)
local d=a:getHeroInfo(b,c)
a._curHero=d
if not d then g.alertSuspend:showAlert("该位置无武将")return end
a.heroName:setText(d.data.name)
a:showAttr(d,c)
a:showBuff(d)
end
function getHeroInfo(a,b,c)
local d={}
if c==LEFT then
d=_FIGHTLOGIC.heroTable
elseif c==RIGHT then
d=_FIGHTLOGIC.enemyTable
end
for e,f in pairs(d)do
if b==f.heroUnit.position then
return f
end
end
end
function showAttr(a,b,c)
local d={}
local e={}
for f=67,80 do
e[f]=true
end
for g=102,108 do
e[g]=true
end
e[110]=true
for h=112,113 do
e[h]=true
end
for i=116,120 do
e[i]=true
end
for j,k in pairs(b.attrs)do
if not e[j]then
if a._curType==0 or(a._curType~=0 and a._screen[a._curType][j])then
table.insert(d,{
j,
k,
})
end
end
end
if a._curType==0 or a._curType==1 then
local l=b.attrs[9]*(1+b.attrs[19]/10000)+b.attrs[109]
local m=b.attrs[87]*(1+b.attrs[88]/10000)
local n=b.attrs[4]*(1+b.attrs[14]/10000)+b.attrs[114]
local o=b.attrs[5]*(1+b.attrs[15]/10000)+b.attrs[115]
table.insert(d,{1001,"通用攻击",l})
table.insert(d,{1002,"通用防御",m})
table.insert(d,{1003,"物理防御",n})
table.insert(d,{1004,"魔法防御",o})
table.insert(d,{1005,"最大生命",b.hp_base})
table.insert(d,{1005,"玄金护盾",c==1 and FightTeamAttrManager:getOwnTeamAllAttr("all_shield")or FightTeamAttrManager:getEnemyTeamAllAttr("all_shield")})
table.insert(d,{1005,"玄金伤害",c==1 and FightTeamAttrManager:getOwnTeamAllAttr("all_attack_damage")or FightTeamAttrManager:getEnemyTeamAllAttr("all_attack_damage")})
end
a.attrsListView:resetData(d)
end
function showBuff(a,b)
local c={}
a._buffIdData={}
for d,e in pairs(b.buffsArray)do
a._buffIdData[#a._buffIdData+1]={
buffid=d,
buffDataId=e.buffData.id,
buffProId=e.buffData.prototype_id,
}
end
if#a._buffIdData>0 then
table.sort(a._buffIdData,function(a,b)
return a.buffid<b.buffid
end)
end
for f,g in pairs(a._buffIdData)do
table.insert(c,{
g.buffDataId..","..g.buffid..","..g.buffProId
})
end
a._buffState={}
for h,i in pairs(b.buffStates)do
a._buffState[#a._buffState+1]={
buffid=h,
num=i
}
end
for j,k in pairs(b.buffStates)do
if tonumber(j)then
table.insert(c,{
j.."存在数量为"..k
})
end
end
a.buffListView:resetData(c)
end
function registerTouchEvent(a,b,c)
b:addTouchEventListener(function(b,d)
if d==TOUCH_EVENT_ENDED and not tolua.isnull(a)then
print('yxw -- print 11111111');
c()
end
end)
end end end,true)
_R("game/battle/unit/BaseUnit",function(...) module(...,seeall("lib.Class"),_PS)
SkillFactory=require("game.battle.skill.SkillFactory")
SecurityInt=_RS"security.SecurityInt"
PropertyKey=require("game.battle.unit.PropertyKey")
record=nil
attrs=nil
realAngry_atk=nil
realCom_atk=nil
trigger_skills=nil
passive_skills=nil
hid=nil
htid=nil
position=nil
level=nil
maxHp=nil
curHp=nil
immuneIds=nil
maxRage=nil
curRage=nil
maxGoldRage=nil
curGoldRage=nil
team_id=nil
morale=nil
rage_cost=nil
morale_attrs=nil
purpleGold_morale_attrs=nil
ability_type=nil
ability_attrs=nil
soul_stone_power_attr=nil
soul_jade_qi_attr=nil
numOfLastSkillDamage=nil
maxGildedEnergy=nil
curGildedEnergy=nil
initialAttrs=nil
realAttrs=nil
limitPer=nil
limitPerArr=nil
limitPerRu=nil
function _init(a)
a.attrs={}
for b=1,212 do
a.attrs[b]=0
end
end
function init(a,b)
a:_init()
for c,d in pairs(b)do
local e=a:getNewKey(c)
if(e)then
a.attrs[e]=d
end
end
a["hid"]=b["hid"]
a["htid"]=b["htid"]
a["position"]=b["position"]
a["level"]=b["level"]
a["maxHp"]=b["maxHp"]
a["curHp"]=b["curHp"]
a["country"]=b["country"]
a["maxRage"]=b["maxRage"]
a["curRage"]=b["curRage"]
a["maxGoldRage"]=b["maxGoldRage"]
a["curGoldRage"]=b["curGoldRage"]
a["dress_id"]=b["dress_id"]
a["awake_rank"],a["awake_level"]=b["awake_rank"],b["awake_level"]
a["gold_rank"]=b["gold_rank"]or 0
a["gold_level"]=b["gold_level"]or 0
a["bingfu_tid"]=b["bingfu_tid"]or 0
a["isMilitaryCounsellor"]=b["isMilitaryCounsellor"]or false
a["numOfKill"]=0
a["morale"]=0
a["purpleGold_morale"]=0
a["rage_cost"]=b["rage_cost"]or 99999
a["morale_attrs"]=b["morale_attrs"]or{}
a["purpleGold_morale_attrs"]=b["purpleGold_morale_attrs"]or{}
a["ability_type"]=b["ability_type"]or 0
a["soul_stone_power_attr"]=b["soul_stone_power_attr"]or{}
a["soul_jade_qi_attr"]=b["soul_jade_qi_attr"]or{}
a["ability_attrs"]={}
a["numOfLastSkillDamage"]=0
a["maxGildedEnergy"]=b["maxGildedEnergy"]or 0
a["curGildedEnergy"]=b["curGildedEnergy"]or 0
if b["ability_attrs"]then
for f,g in pairs(b["ability_attrs"])do
a["ability_attrs"][tonumber(f)]=g
end
end
a:initInitialAttr()
a:initRecord()
a:initSkill(b["arrSkill"])
a:initPetSkill(b["pet_skill"])
a:initImmuneIds(b["ImmuneIds"])
a:initBingfuSkill(b["bingfu_skill"])
a:dressReplaceSkillKeys()
a:triggerSkillsBorrowKeys()
a:changeHeroModel(b)
end
function initInitialAttr(a)
a.initialAttrs={}
a.limitPer={}
a.limitPerArr={}
a.limitPerRu={}
a.realAttrs={}
local b=g.databaseManager.battleConfigReader:getInfoById(1)["arr_limit_attr"]
for c,d in ipairs(b)do
a.initialAttrs[d]=a.attrs[d]
a.realAttrs[d]=a.attrs[d]
a.limitPer[d]=-1
a.limitPerRu[d]=0
end
end
function initSkill(a,b)
a.arrSkill={}
a.trigger_skills={}
a.passive_skills={}
for c,d in ipairs(b)do
local e=SkillFactory:ins():creatSkill(d)
a:updateArrSkill(e)
local f=e.record["type"]
if(f==1)then
a.realAngry_atk=e
elseif(f==2)then
a.realCom_atk=e
elseif(f==3)then
table.insert(a.trigger_skills,e)
elseif(f==5)then
table.insert(a.passive_skills,e)
end
end
end
function initBingfuSkill(a,b)
if(b)then
for c,d in pairs(b)do
local e={}
e[1]=tonumber(c)
e[2]=tonumber(d)
local f=SkillFactory:ins():creatSkill(e)
a:updateArrSkill(f)
local g=f.record["type"]
f["is_bingfu_skill"]=true
if(g==3)then
table.insert(a.trigger_skills,f)
elseif(g==5)then
table.insert(a.passive_skills,f)
end
end
end
end
function initPetSkill(a,b)
if(b)then
for c,d in pairs(b)do
local e={}
e[1]=tonumber(c)
e[2]=tonumber(d)
local f=SkillFactory:ins():creatSkill(e)
a:updateArrSkill(f)
local g=f.record["type"]
f["is_pet_skill"]=true
if(g==3)then
table.insert(a.trigger_skills,f)
elseif(g==5)then
table.insert(a.passive_skills,f)
end
end
end
end
function updateArrSkill(a,b)
table.insert(a.arrSkill,b)
for c,d in ipairs(b["child_skills"])do
table.insert(a.arrSkill,d)
end
end
function dressReplaceSkillKeys(a)
if(IS_SERVER)then return end
if(a.dress_id and a.dress_id>0)then
local b=g.databaseManager.heroDressReader:getRowById(a.dress_id)
local c=g.databaseManager.heroModelReader:getRowById(b["motion_id"])
a.realAngry_atk:replaceRecordKeyBySkillDisplay(c["angry_atk_display"])
a.realCom_atk:replaceRecordKeyBySkillDisplay(c["com_atk_display"])
end
end
function fashionReplaceSkillKeys(a,b)
if(IS_SERVER)then return end
local c=g.databaseManager.heroModelReader:getRowById(b)
a.realAngry_atk:replaceRecordKeyBySkillDisplay(c["angry_atk_display"])
a.realCom_atk:replaceRecordKeyBySkillDisplay(c["com_atk_display"])
end
function triggerSkillsBorrowKeys(a)
local b=g.databaseManager.battleConfigReader:getInfoById(1)["strikeskill_borrow_key"]
local c=g.databaseManager.battleConfigReader:getInfoById(1)["strikeskill_borrow_fight_key"]
for d,e in ipairs(a.trigger_skills)do
local f=e["record"]["is_use_other_skill"]
if(f==1)then
e:borrowKeys(a.realAngry_atk["record"],b)
elseif(f==2)then
e:borrowKeys(a.realCom_atk["record"],b)
end
local h=e["record"]["is_use_fight_skill"]
if(h==1)then
e:borrowKeys(a.realAngry_atk["record"],c)
e:borrowInfo(a.realAngry_atk)
elseif(h==2)then
e:borrowKeys(a.realCom_atk["record"],c)
e:borrowInfo(a.realCom_atk)
end
end
end
function initImmuneIds(a,b)a.immuneIds=b or{}end
function getNewKey(a,b)return PropertyKey.map_config[b]end
function checkIsLimitAttr(a,b)
local c=false
if a.limitPer[b]then
c=true
end
return c
end
function checkIsLimited(a,b)
local c=false
if a.limitPer[b]and a.limitPer[b]~=-1 then
c=true
end
return c
end
function getAttr(a,b)return a.attrs[b]end
function setLimitAttrRu(a,b,c)
for d,e in pairs(b)do
if not a.limitPerRu[e]then
return
end
a.limitPerRu[e]=a.limitPerRu[e]+c
a:updateAttrByLimit(e)
end
end
function setLimitAttrPer(a,b,c,d,e)
for f,g in pairs(b)do
local h=tonumber(g)
if not a.limitPer[h]then
return
end
if e then
a.limitPerArr[d]=nil
else
a.limitPerArr[d]=c
end
a.limitPer[h]=a:getMinLimitValue()
a:updateAttrByLimit(h)
end
end
function updateAttrByLimit(a,b)
if a.limitPer[b]and a.limitPer[b]~=-1 then
local c=math.min(a.initialAttrs[b]*((a.limitPer[b]+a.limitPerRu[b])/10000),a.realAttrs[b])
a.attrs[b]=c
else
a.attrs[b]=a.realAttrs[b]
end
end
function setAttr(a,b,c)
if a:checkIsLimited(b)then
local d=math.min(a.initialAttrs[b]*((a.limitPer[b]+a.limitPerRu[b])/10000),a.realAttrs[b])
a.attrs[b]=d
else
a.attrs[b]=c
end
end
function changeAttr(a,b,c)
local d=a:getAttr(b)+c
if a:checkIsLimitAttr(b)then
a.realAttrs[b]=a.realAttrs[b]+c
d=a.realAttrs[b]
end
a:setAttr(b,d)
end
function getAttrs(a)
local b={}
b.htid=a.htid
b.position=a.position
b.level=a.level
b.country=a.country
b.sex=a.record.sex
b.realSex=a.record.sex
b.team_id=a.team_id
b.numOfKill=a.numOfKill
b.gold_rank=a.gold_rank
b.rage_cost=a.rage_cost
if(a.record["isProtagonist"]==1)then
b.sex=3
end
local c={__index=function(b,c)
local d=PropertyKey.map_config[c]
if(d)then return a:getAttr(d)end
end}
setmetatable(b,c)
return b
end
function setTriggerRange(a,b)
for c,d in ipairs(a.trigger_skills)do
local e=b(d["record"])
local f={}
for g,h in ipairs(e)do
f[h]=true
end
d.trigger_target_range_map=f
end
end
function checkTriggerSkills(a,b,c,d,e,f,g,h)
local i={}
for j,k in ipairs(a.trigger_skills)do
if(k:getTriggerSuccess(b,c,d,e,f,g,h))then
table.insert(i,k)
end
end
return i
end
function setDressId(a,b)
if(IS_SERVER)then return end
if(b and b~=0)then
local c=(a.record["isProtagonist"]==1)
if(c)then
local d=g.databaseManager.fashionReader:getRowById(b)
a.record["motion_id"]=d["model"][a.record.sex]
a.record["head_pic"]=d["head_pic"][a.record.sex]
local e=g.databaseManager.heroModelReader:getRowById(a.record["motion_id"])
if e and e["motion_effect"]then
a.record["motion_effect"]=e["motion_effect"]
end
a:fashionReplaceSkillKeys(d["model"][a.record.sex])
end
end
end
function changeHeroModel(a,b)
if(IS_SERVER)then return end
if(a.dress_id and a.dress_id>0)then
local c=g.databaseManager.heroDressReader:getRowById(a.dress_id)
a.record["motion_id"]=c["motion_id"]
a.record["head_pic"]=c["head_pic"]
local d=g.databaseManager.heroModelReader:getRowById(c["motion_id"])
a.record["motion_effect"]=d["motion_effect"]
return
end
local e,f=b["gold_rank"],b["gold_level"]
if e and f then
local h=g.mainData.userdata.currentConfig["hero_gold_number"]
local i=(e>=h[1])
if i then
a.record["motion_id"]=a.record["motion_id"]
a.record["head_pic"]=a.record["head_pic"]
return
end
end
local j,k=b["awake_rank"],b["awake_level"]
if(j and k)then
local l=j>=g.mainData.userdata.currentConfig["awake_change_level"]
if(l)then
a.record["motion_id"]=a.record["awake_motion_id"]
a.record["head_pic"]=a.record["awake_head_pic"]
end
end
end
function checkNH(a)
local b=(a.record["isProtagonist"]==1)
local c=a.dress_id and a.dress_id or 0
if(not b)and c>0 then
return true,c
end
return false
end
function setMorale(a,b)
if(b)then
a["morale"]=b
end
end
function getMoraleAttrs(a)return a["morale_attrs"]end
function getPurpleGoldMoraleAttrs(a)return a["purpleGold_morale_attrs"]end
function getSoulStonePowAttrs(a)return a["soul_stone_power_attr"]end
function getSoulJadePowAttrs(a)return a["soul_jade_qi_attr"]end
function getAbilityType(a)return a["ability_type"]end
function getAbilityAttrs(a)return a["ability_attrs"]end
function setLastSkillDamage(a,b)
if b>0 then
a["numOfLastSkillDamage"]=b
end
end
function getLastSkillDamage(a)return a["numOfLastSkillDamage"]end
function getMinLimitValue(a)
local b=99999999
for c,d in pairs(a.limitPerArr)do
if d~=-1 and d<b then
b=d
end
end
return b
end end)
_R("game/battle/unit/GodAnimalUnit",function(...) module(...,seeall("game.battle.unit.BaseUnit"),_PS)
function init(a,b)
a:_init()
a.record=g.databaseManager.godAnimalInfoReader:getRowById(b["item_template_id"])
a:initAttrFightNumTimes()
for c,d in pairs(b)do
local e=a:getNewKey(c)
if(e)then
a.attrs[e]=d*a.attr_init_times
end
end
end
_B(_M,"initAttrFightNumTimes",7070) end)
_R("game/battle/unit/HeroUnit",function(...) module(...,seeall("game.battle.unit.BaseUnit"),_PS)
function initRecord(a)a.record=g.databaseManager.heroReader:getRowById(a.htid)end end)
_R("game/battle/unit/MonsterUnit",function(...) module(...,seeall("game.battle.unit.BaseUnit"),_PS)
function initRecord(a)a.record=g.databaseManager.monsterReader:getRowById(a.htid)end
function setDressId(a,b)
if(IS_SERVER)then return end
if(b)then
local c=a.record["isProtagonist"]
if(c==1)then
local d=g.databaseManager.fashionReader:getRowById(b)
a.record["motion_id"]=d["model"][a.record.sex]
a.record["head_pic"]=d["head_pic"][a.record.sex]
end
end
end end)
_R("game/battle/unit/PropertyKey",function(...) module(...,seeall("lib.Class"),_PS)
map_config={}
map_config["hpBase"]=1
map_config["meleeAtkBase"]=2
map_config["magicAtkBase"]=3
map_config["meleeDefBase"]=4
map_config["magicDefBase"]=5
map_config["leadBase"]=6
map_config["forceBase"]=7
map_config["intellectBase"]=8
map_config["generalAtkBase"]=9
map_config["speedBase"]=10
map_config["hpPercent"]=11
map_config["meleeAtkPercent"]=12
map_config["magicAtkPercent"]=13
map_config["meleeDefPercent"]=14
map_config["magicDefPercent"]=15
map_config["leadPercent"]=16
map_config["forcePercent"]=17
map_config["intellectPercent"]=18
map_config["generalAtkPercent"]=19
map_config["speedPercent"]=20
map_config["hpRestoreSpeed"]=21
map_config["rageRestoreSpeed"]=22
map_config["hpRecoveryRound"]=23
map_config["rageRecoveryRound"]=24
map_config["meleeExtractHpPercent"]=25
map_config["magicExtractHpPercent"]=26
map_config["initRage"]=27
map_config["rageTop"]=28
map_config["rageGetBase"]=29
map_config["rageGetAdd"]=30
map_config["rageGetPercent"]=31
map_config["finalDamage"]=32
map_config["finalUndamage"]=33
map_config["hit"]=34
map_config["crit"]=35
map_config["parry"]=36
map_config["dodge"]=37
map_config["critResist"]=38
map_config["parryResist"]=39
map_config["parryUndamageRatio"]=40
map_config["critDamageRatio"]=42
map_config["meleeDamageRatio"]=43
map_config["magicDamageRatio"]=44
map_config["meleeUndamageRatio"]=45
map_config["magicUndamageRatio"]=46
map_config["comAtkDamageAdd"]=47
map_config["comAtkUndamageAdd"]=48
map_config["rageAtkDamageAdd"]=49
map_config["rageAtkUndamageAdd"]=50
map_config["finalDamageAdd"]=51
map_config["finalUndamageAdd"]=52
map_config["systemDamageAdd"]=53
map_config["systemUndamageAdd"]=54
map_config["cureBase"]=55
map_config["beCureBase"]=56
map_config["curePercent"]=57
map_config["beCurePercent"]=58
map_config["antiWei"]=59
map_config["antiShu"]=60
map_config["antiWu"]=61
map_config["antiQun"]=62
map_config["unantiWei"]=63
map_config["unantiShu"]=64
map_config["unantiWu"]=65
map_config["unantiQun"]=66
map_config["infantryBonus"]=67
map_config["infantryReduce"]=68
map_config["riderBonus"]=69
map_config["riderReduce"]=70
map_config["archerBonus"]=71
map_config["archerReduce"]=72
map_config["strategistBonus"]=73
map_config["strategistReduce"]=74
map_config["hitPercent"]=81
map_config["critPercent"]=82
map_config["parryPercent"]=83
map_config["dodgePercent"]=84
map_config["critResistPercent"]=85
map_config["parryResistPercent"]=86
map_config["generalDefBase"]=87
map_config["generalDefPercent"]=88
map_config["critUndamageRatio"]=89
map_config["fireDamageAdd"]=94
map_config["fireUndamageAdd"]=95
map_config["poisonDamageAdd"]=96
map_config["poisonUndamageAdd"]=97
map_config["pvpDamageAdd"]=98
map_config["pvpUndamageAdd"]=99
map_config["pveDamageAdd"]=100
map_config["pveUndamageAdd"]=101
map_config["fireDamageAddpercent"]=104
map_config["fireUndamageAddpercent"]=105
map_config["poisonDamageAddpercent"]=106
map_config["poisonUndamageAddpercent"]=107
map_config["coma_resis"]=121
map_config["freeze_resis"]=122
map_config["stone_resis"]=123
map_config["silence_resis"]=124
map_config["lull_resis"]=125
map_config["angryness_resis"]=126
map_config["lure_resis"]=127
map_config["fear_resis"]=128
map_config["anger_resis"]=129
map_config["blindness_resis"]=130
map_config["soul_resis"]=131
map_config["seal_resis"]=132
map_config["fire_resis"]=133
map_config["poison_resis"]=134
map_config["finalAtk"]=109
map_config["finalHp"]=111
map_config["finalMeleeDef"]=114
map_config["finalMagicDef"]=115
map_config["petTriggerPromote_percent"]=135
map_config["petTriggerReduce_percent"]=136
map_config["cure_resis"]=137
map_config["newrageAtkDamageAdd"]=138
map_config["newrageAtkUndamageAdd"]=139
map_config["newcomAtkDamageAdd"]=140
map_config["newcomAtkUndamageAdd"]=141
map_config["angry_atk_probability"]=142
map_config["provocative_resis"]=143
map_config["curse_resis"]=144
map_config["ignore_seal_resis"]=145
map_config["godAnimal_angry_probability"]=146
map_config["godAnimal_angry_num"]=147
map_config["ignore_freeze_resis"]=148
map_config["antiFanmous"]=149
map_config["unantiFanmous"]=150
map_config["absolute_injury"]=151
map_config["unabsolute_injury"]=152
map_config["tiger_prison_resis"]=153
map_config["antiLeader"]=154
map_config["unantiLeader"]=155
map_config["curGoldRage"]=156
map_config["maxGoldRage"]=157
map_config["ignoreAntiLeader"]=158
map_config["ignoreUnantiLeader"]=159
map_config["ignoreAntiWei"]=160
map_config["ignoreAntiShu"]=161
map_config["ignoreAntiWu"]=162
map_config["ignoreAntiQun"]=163
map_config["ignoreUnantiWei"]=164
map_config["ignoreUnantiShu"]=165
map_config["ignoreUnantiWu"]=166
map_config["ignoreUnantiQun"]=167
map_config["ignoreAntiFamous"]=168
map_config["ignoreUnantiFamous"]=169
map_config["trueInjury"]=170
map_config["gridBlock"]=171
map_config["totalAttack"]=172
map_config["totalDefend"]=173
map_config["totalHp"]=174
map_config["critDamageReduce"]=175
map_config["strengthenCountry"]=176
map_config["CountryReduce"]=177
map_config["superDamageAdd"]=178
map_config["superDamageReduce"]=179
map_config["ignore_stone_resis"]=180
map_config["burning_blood"]=181
map_config["ignore_burning_blood"]=182
map_config["ignore_deduction_blood"]=183
map_config["damage_bingfu_increased"]=184
map_config["damage_bingfu_avoid"]=185
map_config["damage_bingfu_gold_increased"]=186
map_config["damage_bingfu_gold_avoid"]=187
map_config["damage_bingfu_darkgold_increased"]=188
map_config["damage_bingfu_darkgold_avoid"]=189
map_config["damage_bingfu_purgold_increased"]=190
map_config["damage_bingfu_purgold_avoid"]=191
map_config["buff_damage_deep_fire"]=192
map_config["maxGildedEnergy"]=193
map_config["curGildedEnergy"]=194
map_config["maxGildedEnergyPer"]=195
map_config["damage_goldAni_increased"]=196
map_config["damage_goldAni_avoid"]=197
map_config["damage_pet_increased"]=198
map_config["damage_pet_avoid"]=199
map_config["common_atk_per"]=200
map_config["anger_atk_per"]=201
map_config["ignore_hit"]=202
map_config["ignore_dodge"]=203
map_config["ignore_crit"]=204
map_config["ignore_critResist"]=205
map_config["damage_soul_resis"]=206
map_config["damage_pet_resis"]=207
map_config["damage_penetration"]=208
map_config["damage_resistance"]=209
map_config["all_shield"]=210
map_config["all_attack_damage"]=211
map_config["all_attack_damage_per"]=212 end)
_R("game/battle/unit/TopAnimalUnit",function(...) module(...,seeall("game.battle.unit.BaseUnit"),_PS)
function init(a,b)
a:_init()
a.record=g.databaseManager.topAnimalInfoReader:getRowById(b["item_template_id"])
a:initAttrFightNumTimes()
for c,d in pairs(b)do
local e=a:getNewKey(c)
if(e)then
a.attrs[e]=d*a.attr_init_times
end
end
end
_B(_M,"initAttrFightNumTimes",7070) end)
_R("game/battle/unit/UnitCalculator",function()return function(...) module(...,seeall("lib.Class"),_PS)
config=g.databaseManager.battleConfigReader:getInfoById(1)
FightTeamAttrManager=require("game.battle.fight.fightManager.FightTeamAttrManager"):ins()
Scale=10000
country_anti_map={}
country_anti_map[0]=154
country_anti_map[1]=59
country_anti_map[2]=60
country_anti_map[3]=61
country_anti_map[4]=62
country_anti_map[5]=149
country_unanti_map={}
country_unanti_map[0]=155
country_unanti_map[1]=63
country_unanti_map[2]=64
country_unanti_map[3]=65
country_unanti_map[4]=66
country_unanti_map[5]=150
ignore_country_anti_map={}
ignore_country_anti_map[0]=158
ignore_country_anti_map[1]=160
ignore_country_anti_map[2]=161
ignore_country_anti_map[3]=162
ignore_country_anti_map[4]=163
ignore_country_anti_map[5]=168
ignore_country_unanti_map={}
ignore_country_unanti_map[0]=159
ignore_country_unanti_map[1]=164
ignore_country_unanti_map[2]=165
ignore_country_unanti_map[3]=166
ignore_country_unanti_map[4]=167
ignore_country_unanti_map[5]=169
damage_type_increased={
[1]=184,
[2]=184,
[3]=184,
[4]=184,
[101]=196,
[102]=198,
}
damage_type_avoid={
[1]=185,
[2]=185,
[3]=185,
[4]=185,
[101]=197,
[102]=199,
}
damage_type_increased_sin={
[2]=186,
[3]=188,
[4]=190,
}
damage_type_avoid_sin={
[2]=187,
[3]=189,
[4]=191,
}
DAMAGE_TYPE_TABLES={
increased=damage_type_increased,
avoid=damage_type_avoid,
increased_sin=damage_type_increased_sin,
avoid_sin=damage_type_avoid_sin,
increased_key={
[1]="damage_bingfu_increased",
[2]="damage_bingfu_increased",
[3]="damage_bingfu_increased",
[4]="damage_bingfu_increased",
[101]="damage_goldAni_increased",
[102]="damage_pet_increased",
},
avoid_key={
[1]="damage_bingfu_avoid",
[2]="damage_bingfu_avoid",
[3]="damage_bingfu_avoid",
[4]="damage_bingfu_avoid",
[101]="damage_goldAni_avoid",
[102]="damage_pet_avoid",
},
increased_sin_key={
[2]="damage_bingfu_gold_increased",
[3]="damage_bingfu_darkgold_increased",
[4]="damage_bingfu_purgold_increased",
},
avoid_sin_key={
[2]="damage_bingfu_gold_avoid",
[3]="damage_bingfu_darkgold_avoid",
[4]="damage_bingfu_purgold_avoid",
},
}
damage_type_resis={}
damage_type_resis[102]=207
damage_type_resis[103]=206
is_pvp=nil
last_godActor=nil
_ins=nil
_B(_M,"ins",951)
local function _readDamageTypeAttr(a,b,c)
if a==nil then
return 0
end
if type(a.getAttr)=="function"then
return a:getAttr(b)or 0
end
local d=type(a)=="table"and rawget(a,"heroUnit")or nil
if type(d)=="table"and type(d.getAttr)=="function"then
return d:getAttr(b)or 0
end
if type(a)=="table"then
local e=a[b]
if e~=nil then
return e
end
if c~=nil then
return a[c]or 0
end
end
return 0
end
function computeDamageTypeFactor(a,b,c,d,e)
if a==_M or(a~=nil and a==_ins)then
a,b,c,d=b,c,d,e
end
local f=c
if type(f)=="table"then
f=(f.record and f.record.damage_type)or f.damage_type or 0
else
f=tonumber(f)or 0
end
local g=(d~=nil)and d or 0
local h=1
if a and b then
local i=DAMAGE_TYPE_TABLES.increased[f]
local j=DAMAGE_TYPE_TABLES.avoid[f]
if i and j then
local k=_readDamageTypeAttr(a,i,DAMAGE_TYPE_TABLES.increased_key[f])/Scale
local l=_readDamageTypeAttr(b,j,DAMAGE_TYPE_TABLES.avoid_key[f])/Scale
h=h+k-l
end
local m=DAMAGE_TYPE_TABLES.increased_sin[f]
local n=DAMAGE_TYPE_TABLES.avoid_sin[f]
if m and n then
local o=_readDamageTypeAttr(a,m,DAMAGE_TYPE_TABLES.increased_sin_key[f])/Scale
local p=_readDamageTypeAttr(b,n,DAMAGE_TYPE_TABLES.avoid_sin_key[f])/Scale
h=h+o-p
end
end
return math.max(h,g)
end
function determineAttack(a,b,c,d,e,f)
a.is_pvp=e or false
local g,h,i=0,0,0
local j,k,l=0,0,0
local m=0
local n=d.record["channel"]
if(d["record"]["type"]==6 or d["record"]["type"]==7 or d["record"]["type"]==8)then
if d["godAnimalUnit"]then
a.last_godActor=d["godAnimalUnit"]
end
b=d["godAnimalUnit"]or a.last_godActor
end
if(n==4)then
local o={
isCrit=false,
isParry=false,
isHitTheTarget=true,
damage=0,
cure_value=1,
attackerPower=0,
targetPower=0,
killPower=0,
vampirismNum=0
}
return o
end
local p=a:isCritical(b,c,d)
local q=a:isParry(b,c,d)
local r=a:isHitTheTarget(b,c,d)
if(r)then
if(n==1)then
g,h=a:_getActualPhysicalDamage(b,c,d,p,q,f)
elseif(n==2)then
g,h=a:_getActualSpellDamage(b,c,d,p,q,f)
elseif(n==3)then
i=a:_getActualCure(b,c,d)
elseif(n==5)then
else
Logger.showFatal("skill channel不合法")
end
l=a:_getKillPower(b,d)
if d:getAttr(21)>0 and g>0 then
m=g*d:getAttr(21)/Scale
end
end
j=a:_getAttackerPower(b,d)
k=a:_getTargetPower(c,d)
local s={
isCrit=p,
isParry=q,
isHitTheTarget=r,
damage=math.floor(g),
cure_value=math.floor(i),
attackerPower=j,
targetPower=k,
killPower=l,
vampirismNum=math.floor(m)
}
return s
end
function _finalDamageFix(a,b,c)
local d=fightRandomSeed:next(-config["floating_damage"],config["floating_damage"],"R_6")
local e=1+d/Scale
return b*e
end
function _getSkillValue(a,b,c,d,e,f)
local g=b:getAttr(2)*(1+b:getAttr(12)/Scale)
local h=b:getAttr(3)*(1+b:getAttr(13)/Scale)
local i=b:getAttr(9)*(1+b:getAttr(19)/Scale)+b:getAttr(109)
local j=b:getAttr(4)*(1+b:getAttr(14)/Scale)+b:getAttr(114)
local k=b:getAttr(5)*(1+b:getAttr(15)/Scale)+b:getAttr(115)
local l=c:getAttr(4)*(1+c:getAttr(14)/Scale)+c:getAttr(114)
local m=c:getAttr(5)*(1+c:getAttr(15)/Scale)+c:getAttr(115)
local n=c:getAttr(87)*(1+c:getAttr(88)/Scale)
local o=_FIGHTLOGIC:getSkillRateByTeamId(b.teamId)
local p=config["shatter_defense"]/Scale
local q=d:getAttr(1)
+d:getAttr(2)/Scale*o/Scale*(g+i-(l+n-d:getAttr(17))*(1-d:getAttr(19)/Scale))
+d:getAttr(3)/Scale*o/Scale*(h+i-(m+n-d:getAttr(18))*(1-d:getAttr(20)/Scale))
+d:getAttr(5)/Scale*o/Scale*j+d:getAttr(6)/Scale*o/Scale*k
q=math.floor(q)
local r=d:getAttr(1)+d:getAttr(2)/Scale*(g+i)+d:getAttr(3)/Scale*(h+i)+
d:getAttr(5)/Scale*j+d:getAttr(6)/Scale*k
local s,t=0,0
if(e)then s=1 end
if(f)then t=1 end
local u=r*p*(1+s*(15000/Scale-1))*(1+t*(5000/Scale-1))
if d.record.is_replace_baseNum and b.numOfLastSkillDamage and b.numOfLastSkillDamage>0 then
FightUtils:fightLog("fight log 伤害替换为上次技能伤害，id,damage",d.record["id"],b.numOfLastSkillDamage)
if d.record.channel==1 or d.record.channel==2 then
q=math.floor(b.numOfLastSkillDamage)
u=b.numOfLastSkillDamage
end
end
return q,math.floor(u)
end
function _getCureSkillValue(a,b,c,d)
local e=b:getAttr(2)*(1+b:getAttr(12)/Scale)
local f=b:getAttr(3)*(1+b:getAttr(13)/Scale)
local g=b:getAttr(9)*(1+b:getAttr(19)/Scale)+b:getAttr(109)
local h=b:getAttr(4)*(1+b:getAttr(14)/Scale)+b:getAttr(114)
local i=b:getAttr(5)*(1+b:getAttr(15)/Scale)+b:getAttr(115)
local j=d:getAttr(1)+d:getAttr(2)/Scale*(e+g)+d:getAttr(3)/Scale*(f+g)+
d:getAttr(5)/Scale*h+d:getAttr(6)/Scale*i
return j
end
function _getAttackerPower(a,b,c)
local d=(c:getAttr(11)+b:getAttr(29))*(1+b:getAttr(31)/Scale)*c:getAttr(13)/Scale+b:getAttr(30)+c:getAttr(12)
return math.floor(d)
end
function _getTargetPower(a,b,c)
local d=(c:getAttr(14)+b:getAttr(29))*(1+b:getAttr(31)/Scale)*c:getAttr(16)/Scale+b:getAttr(30)+c:getAttr(15)
return math.floor(d)
end
function _getKillPower(a,b,c)
local d=c:getAttr(10)*(1+b:getAttr(31)/Scale)+b:getAttr(30)
return math.floor(d)
end
function isHitTheTarget(a,b,c,d)
if(d.record["skip_dodge"]==1)then
return true
end
local e=(b:getAttr(34)+d:getAttr(7))/config["hit_arg2"]+b:getAttr(81)/Scale
local f=c:getAttr(37)/config["dodge_arg2"]+c:getAttr(84)/Scale
local h=(1+e-f-c:getAttr(202)/Scale+b:getAttr(203)/Scale)*Scale
h=g.mathUtil:getVauleInRange(config.hit_min,config.hit_max,h)
local i=fightRandomSeed:next(0,Scale,"R_7")
local j=i<h
return j
end
function isCritical(a,b,c,d)
if(d.record["skip_crit"]==1)then
return false
end
local e=(b:getAttr(35)+d:getAttr(8))/config["critical_arg2"]+b:getAttr(82)/Scale
local f=c:getAttr(38)/config["anticritical_arg2"]+c:getAttr(85)/Scale
local h=(e-f-c:getAttr(204)/Scale+b:getAttr(205)/Scale)*Scale
h=g.mathUtil:getVauleInRange(config.crtical_min,config.crtical_max,h)
local i=fightRandomSeed:next(0,Scale,"R_8")
local j=i<h
return j
end
function isParry(a,b,c,d)
if(d.record["skip_parry"]==1)then
return false
end
local e=c:getAttr(36)/config["parry_arg2"]+b:getAttr(83)/Scale
local f=(b:getAttr(39)+d:getAttr(9))/config["antiparry_arg2"]+c:getAttr(86)/Scale
local h=(e-f)*Scale
h=g.mathUtil:getVauleInRange(config.parry_min,config.parry_max,h)
local i=fightRandomSeed:next(0,Scale,"R_9")
local j=i<h
return j
end
function _getActualChannelDamage(a,b,c,d,e,f,g,h)
local i,j=a:_getSkillValue(c,d,e,f,g)
local k=tonumber(i)<=0
local l
if b==1 then
l=a:_getPhysicalDamage(c,d,e,i)
else
l=a:_getSpellDamage(c,d,e,i)
end
local m=a:_getfinalFactor(c,d,f,g,e)
m=a:_finalDamageFix(m,e)
local n=l*m+c:getAttr(32)-d:getAttr(33)
if e.record.is_replace_baseNum then
n=i
end
local o=a:_getAbsoluteValue(c,d,e)
local p=a:_getInjuryAndBlock(c,d,e)
local q=a:_getSuperDamageValue(c,d,e)
local r=a:_getDamageTypeValue(c,d,e)
local s=a:_getCommonAngerSkillAdd(c,d,e)
local t=a:_getDamageTypeResisValue(c,d,e)
local u=a:_getDamageResistance(c,d,e)
n=n*o*p*q*r*s*t*u
j=j*o*p*q*s*t*u
if k and not e.record.is_replace_baseNum then
n=j
end
n=math.max(n,j)
n=math.floor(n)
local v=a:_getTeamAttrAddValue(h,c,e)
n=n+v
i=i+v
return n,i
end
function _getActualPhysicalDamage(a,b,c,d,e,f,g)
return a:_getActualChannelDamage(1,b,c,d,e,f,g)
end
function _getActualSpellDamage(a,b,c,d,e,f,g)return a:_getActualChannelDamage(2,b,c,d,e,f,g)end
function _getActualCure(a,b,c,d)
local e=a:_getCureSkillValue(b,c,d)
local f=(e+b:getAttr(55)+c:getAttr(56))*(1+(b:getAttr(57)+c:getAttr(58))/Scale)
return f>=0 and f or 1
end
function getBuffActualCure(a,b,c,d)
local e=(b+c:getAttr(55)+d:getAttr(56))*(1+(c:getAttr(57)+d:getAttr(58))/Scale)
e=math.modf(e)
return e
end
function _getPhysicalDamage(a,b,c,d,e)
local f=(b:getAttr(7)*(1+b:getAttr(17)/Scale)-c:getAttr(7)*(1+c:getAttr(17)/Scale))*config["force_melee_arg"]
local g=(b:getAttr(6)*(1+b:getAttr(16)/Scale)-c:getAttr(6)*(1+c:getAttr(16)/Scale))*config["lead_melee_arg"]
local h=math.max(-5000,math.min(f+g,5000))/Scale
local i=e*(1+h)*math.max((1+(b:getAttr(43)-c:getAttr(45))/Scale),0)
i=math.floor(i)
return i
end
function _getSpellDamage(a,b,c,d,e)
local f=(b:getAttr(8)*(1+b:getAttr(18)/Scale)-c:getAttr(8)*(1+c:getAttr(18)/Scale))*config["intellect_magic_arg"]
local g=(b:getAttr(6)*(1+b:getAttr(16)/Scale)-c:getAttr(6)*(1+c:getAttr(16)/Scale))*config["lead_magic_arg"]
local h=math.max(-5000,math.min(f+g,5000))/Scale
local i=e*(1+h)*math.max((1+(b:getAttr(44)-c:getAttr(46))/Scale),0)
i=math.floor(i)
return i
end
function _getfinalFactor(a,b,c,d,e,f)
local g=1
if(a.is_pvp)then
g=1+a:getPVPEfloatFixValue(b:getAttr(98)-c:getAttr(99))/Scale+(b:getAttr(51)-c:getAttr(52))/Scale
g=g*a:_getSkillFactor(b,c,f)
g=math.max(g,0.5)
g=math.min(g,2)
else
g=1+a:getPVPEfloatFixValue(b:getAttr(100)-c:getAttr(101))/Scale+(b:getAttr(51)-c:getAttr(52))/Scale
g=math.max(g,0)
g=g*a:_getSkillFactor(b,c,f)
end
local h=d and(1+b:getAttr(42)/Scale-c:getAttr(175)/Scale)or 1
if d then
h=math.max(h,1)
end
local i=e and(1-c:getAttr(40)/Scale)or 1
i=math.max(i,0.25)
g=g*h*i*math.max((1+(b:getAttr(53)-c:getAttr(54))/Scale),0)*a:_getCountryFactor(b,c)
return g
end
function getPVPEfloatFixValue(a,b)
b=math.min(b,config["PVPEfloat"])
b=math.max(b,config["PVPEfloat"]*-1)
return b
end
function _getCountryFactor(a,b,c)
local d=b["record"]["isProtagonist"]
local e=c["record"]["isProtagonist"]
local f=d==1 and 0 or b["record"]["country"]
local g=e==1 and 0 or c["record"]["country"]
local h=0
local i=0
if(g and country_anti_map[g])then
h=b:getAttr(country_anti_map[g])/Scale
end
if(f and country_unanti_map[f])then
i=c:getAttr(country_unanti_map[f])/Scale
end
local j=0
local k=0
if f and ignore_country_anti_map[f]then
j=c:getAttr(ignore_country_anti_map[f])/Scale
j=math.min(j,h)
end
if(g and ignore_country_unanti_map[g])then
k=b:getAttr(ignore_country_unanti_map[g])/Scale
k=math.min(k,i)
end
local l=b:getAttr(176)/Scale
local m=c:getAttr(177)/Scale
local n=1+l-m
n=math.max(n,0.4)
n=math.min(n,2.5)
return(1+h-i+k-j)*n
end
function _getSkillFactor(a,b,c,d)
local e=1
if(d["record"]["type"]==1)then
e=1+(b:getAttr(138)-c:getAttr(139))/Scale+(b:getAttr(47)-c:getAttr(48))/Scale
else
e=1+(b:getAttr(140)-c:getAttr(141))/Scale+(b:getAttr(47)-c:getAttr(48))/Scale
end
e=math.max(e,0)
return e
end
function _getAbsoluteValue(a,b,c,d)
local e=b:getAttr(151)/Scale
local f=c:getAttr(152)/Scale
local g=1+e-f
g=math.max(g,0.1)
g=math.min(g,2)
return g
end
function _getInjuryAndBlock(a,b,c,d)
local e=b:getAttr(170)/Scale
local f=c:getAttr(171)/Scale
local g=1+e-f
g=math.max(g,0.5)
g=math.min(g,2)
return g
end
function _getSuperDamageValue(a,b,c,d)
local e=b:getAttr(178)/Scale
e=math.max(e,0)
e=math.min(e,1.5)
local f=c:getAttr(179)/Scale
f=math.min(f,0.8)
f=math.max(f,0)
local g=(1+e)*(1-f)
return g
end
function _getDamageTypeValue(a,b,c,d)
local e=(d and d.record and d.record.damage_type)or 0
return computeDamageTypeFactor(b,c,e,0)
end
function _getCommonAngerSkillAdd(a,b,c,d)
local e=1
if(d["record"]["type"]or 0)==1 then
e=1+b:getAttr(201)/Scale
elseif(d["record"]["type"]or 0)==2 then
e=1+b:getAttr(200)/Scale
else
return 1
end
e=math.max(e,0.1)
e=math.min(e,20)
return e
end
function _getDamageTypeResisValue(a,b,c,d)
local e=d["record"]["damage_type"]or 0
local f=1
if damage_type_resis[e]then
local g=c:getAttr(damage_type_resis[e])/Scale
g=math.max(g,0)
g=math.min(g,5)
f=f/(g+1)
end
return f
end
function _getDamageResistance(a,b,c,d)
local e=b:getAttr(208)/Scale
local f=c:getAttr(209)/Scale
local g=1
if e>f then
g=1+e-f
else
g=1/(1-e+f)
end
g=math.max(g,0)
g=math.min(g,5)
return g
end
function _getTeamAttrAddValue(a,b,c,d)
local e=0
local f=FightTeamAttrManager:getOwnTeamAllAttrByHero("all_attack_damage",c)or 0
if f>0 then
if(d["record"]["type"]or 0)==1 then
e=f*config["Absolute_Damage_nugong"][b]/Scale
elseif(d["record"]["type"]or 0)==2 then
e=f*config["Absolute_Damage_pugong"][b]/Scale
end
end
local g=1+c:getAttr(212)/Scale
g=math.max(g,0.0001)
g=math.min(g,2)
return math.floor(e*g)
end end end,true)
_R("game/battle/unit/UnitFactory",function(...) module(...,seeall("lib.Class"),_PS)
HeroUnit=require("game.battle.unit.HeroUnit")
MonsterUnit=require("game.battle.unit.MonsterUnit")
GodAnimalUnit=require("game.battle.unit.GodAnimalUnit")
TopAnimalUnit=require("game.battle.unit.TopAnimalUnit")
_B(_M,"ins",951)
function creatUnit(a,b,c)
local d=b["htid"]
local e=nil
if(g.heroConst.isHero(d))then
e=HeroUnit:new()
else
e=MonsterUnit:new()
end
e:init(b)
e.team_id=c
return e
end
function creatGodAnimalUnit(a,b,c,d)
local e=GodAnimalUnit:new()
e.fight_force=d
e:init(b)
e.team_id=c
return e
end
function creatTopAnimalUnit(a,b,c,d)
local e=TopAnimalUnit:new()
e.fight_force=d
e:init(b)
e.team_id=c
return e
end end)
