local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SU=_P.su local _RM=_P.rm local _RT=_P.rt local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/game_TM/modules_TM/legionBattle/BaseLegionRedManager",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"ctor",960,"dispose",167)
function addNoter(a)
for b,c in ipairs(a:_getNotes())do
regNotification(c,a.updateRedState,a)
end
end
function removeNoter(a)
for b,c in ipairs(a:_getNotes())do
removeNotification(c,a)
end
end
function updateRedState(a,b)
local c=b.data
local d=c["key"]
local e=c["isShow"]
if a._ignoreNilKey and not d then return end
a._red_states[d]=e
local f,g=a:_getMenuTarget()
if e then
sendNotification(f,{key=g,isShow=e})
else
local h=false
for i,j in pairs(a._red_states)do
h=h or j
end
sendNotification(f,{key=g,isShow=h})
end
end end)
_R("game/game_TM/modules_TM/legionBattle/fight/LegionBattleFightScene",function(...) module(...,_SU"BaseScene",_PS)
LegionBattleFightProxy=_RM"legionBattle.fight.LegionBattleFightProxy"
LegionBattleFightHeadCell=_RM"legionBattle.fight.LegionBattleFightHeadCell"
LegionBattleKillRankItem=_RM"legionBattle.fight.LegionBattleKillRankItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionBatttleFightUtil=_RM"legionBattle.fight.LegionBatttleFightUtil"
CopyAccountDto=_RS"copy.CopyAccountDto"
BarrageProxy=_RM("barrage.BarrageProxy"):ins()
LegionConst=_RC"LegionConst"
LegionBattleFightResManager=_RM"legionBattle.fight.manager.LegionBattleFightResManager"
LegionBattleSprite=require("game.sprite.LegionBattleSprite")
ProgressBarWithUI=_RU"progressBar.ProgressBarWithUI"
NationalWarBattleReportProxy=_RM"nationalWar.fight.NationalWarBattleReportProxy"
_proxy=nil
_effect_util=nil
_my_hero_sprite=nil
_enemy_hero_sprite=nil
_attack_info=nil
_cur_fight_num=nil
_lst_attack_is_end=nil
_cur_round_num=nil
_per_team_num=nil
_cur_my_team=nil
_cur_enemy_team=nil
_my_lst_num=nil
_my_lst_id=nil
_enemy_lst_num=nil
_enemy_lst_id=nil
_my_user_info=nil
_enemy_user_info=nil
_is_play_start=nil
_is_receive_end=nil
_end_info=nil
_my_is_attack=nil
_enemy_is_attack=nil
_is_all_finished=nil
_head_armature=nil
_bg_heros=nil
_kill_rank_items=nil
_is_report=nil
_my_team_sprite=nil
_enemy_team_sprite=nil
_lst_my_hero_list=nil
_lst_enemy_hero_list=nil
_fight_type=1
_B(_M,"dispose",8156,"removeNoter",2382,"addNoter",3461,"removeHeroSprite",2675,"removeBgHero",3692,"removeSpriteArray",4946)
function ctor(a,b,c)
super.ctor(a)
a._proxy=LegionBattleFightProxy:ins()
a._city_id=b["city_id"]
a._round=b["round"]
a._proxy:setCityId(a._city_id)
a._proxy:setRound(a._round)
a:loadRes()
a:dataReady()
end
function initData(a)
a._lst_attack_is_end=true
a._cur_round_num=0
a._per_team_num=3
a._my_hero_pos=ccp(250,160)
a._enemy_hero_pos=ccp(g.config.design_w-250,160)
a._my_fight_pos=ccp(g.config.design_w*0.5-25,160)
a._enemy_fight_pos=ccp(g.config.design_w*0.5+25,200)
a._hero_scale=0.75
fightResManager=LegionBattleFightResManager:ins()
fightResManager:initData()
a._max_enter_number=g.databaseManager.clanBattleCityReader:getMaxBattlePeople(a._city_id)
end
_B(_M,"dataReady",5500,"initEffectCache",3223)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_clanBattle_battle")
a._panel:addEvent(a:createEventTable())
a._panel:addTouchBeginSoundMap(a:createTabSound())
a:addWidget(a._panel)
a._panel_battle=a._panel:getUIByName("Panel_other")
a._jump_btn=a._panel:getUIByName("Button_jump")
a._img_my_head=a._panel:getUIByName("Image_head1")
a._img_enemy_head=a._panel:getUIByName("Image_head2")
a._progress_my=a._panel:getUIByName("ProgressBar_1")
a._progress_enemy=a._panel:getUIByName("ProgressBar_2")
a._progress_red_my=ProgressBarWithUI:new(a._panel:getUIByName("ProgressBar_red1"))
a._progress_red_enemy=ProgressBarWithUI:new(a._panel:getUIByName("ProgressBar_red2"))
a._progress_red_my:setZOrder(-1)
a._progress_red_my._bar:setMidpoint(ccp(1,0))
a._progress_red_my._bar:setBarChangeRate(ccp(1,0))
a._progress_red_enemy:setZOrder(-1)
a._progress_my:setPercent(0)
a._progress_enemy:setPercent(0)
a._progress_red_my:setPercent(0)
a._progress_red_enemy:setPercent(0)
a._lb_my_hp=a._panel:getUIByName("Label_hp1")
a._lb_enemy_hp=a._panel:getUIByName("Label_hp2")
a._lb_my_hp:setText("")
a._lb_enemy_hp:setText("")
a._img_my_info=a._panel:getUIByName("Image_nameBg1")
a._img_enemy_info=a._panel:getUIByName("Image_nameBg2")
a._lb_my_name=a._panel:getUIByName("Label_name1")
a._lb_my_vip=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE)
a._panel:getUIByName("Panel_vip1"):addChild(a._lb_my_vip)
a._lb_my_name:setText("")
a._lb_enemy_name=a._panel:getUIByName("Label_name2")
a._lb_enemy_vip=g.baseNumberImage:new(g.numberImageConst.VIP_TYPE)
a._panel:getUIByName("Panel_vip2"):addChild(a._lb_enemy_vip)
a._lb_enemy_name:setText("")
g.util.addLabelStroke(a._lb_my_name)
g.util.addLabelStroke(a._lb_enemy_name)
a._lb_my_level=a._panel:getUIByName("Label_level1")
a._lb_enemy_level=a._panel:getUIByName("Label_level2")
a._lb_my_level:setText("")
a._lb_enemy_level:setText("")
a._lb_my_legion=a._panel:getUIByName("Label_clanName1")
a._lb_enemy_legion=a._panel:getUIByName("Label_clanName2")
g.util.addLabelStroke(a._lb_my_legion)
g.util.addLabelStroke(a._lb_enemy_legion)
local b=a._panel:getUIByName("Panel_attack1")
a._lb_my_attack=g.baseNumberImage:new(g.numberImageConst.FIGHT_PUGONG)
a._lb_my_attack:setAnchorPoint(ccp(0.5,0))
b:addChild(a._lb_my_attack)
a._lb_my_zhilian=g.baseNumberImage:new(g.numberImageConst.FIGHT_ZHILIAO)
a._lb_my_zhilian:setAnchorPoint(ccp(0.5,0))
b:addChild(a._lb_my_zhilian)
local c=a._panel:getUIByName("Panel_attack2")
a._lb_enemy_attack=g.baseNumberImage:new(g.numberImageConst.FIGHT_PUGONG)
a._lb_enemy_attack:setAnchorPoint(ccp(0.5,0))
c:addChild(a._lb_enemy_attack)
a._lb_enemy_zhilian=g.baseNumberImage:new(g.numberImageConst.FIGHT_ZHILIAO)
a._lb_enemy_zhilian:setAnchorPoint(ccp(0.5,0))
c:addChild(a._lb_enemy_zhilian)
a._lb_my_force=a._panel:getUIByName("Label_zhanli1")
a._lb_my_force:setText("")
a._lb_enemy_force=a._panel:getUIByName("Label_zhanli2")
a._lb_enemy_force:setText("")
g.util.addLabelStroke(a._lb_my_force)
g.util.addLabelStroke(a._lb_enemy_force)
local d=a._panel:getUIByName("ListView_my")
a._list_adapter_my=ListViewWithBaseCellAdapter:new()
a._list_adapter_my:regUI(d,LegionBattleFightHeadCell,80,5,1,100)
local e=a._panel:getUIByName("ListView_enemy")
a._list_adapter_enemy=ListViewWithBaseCellAdapter:new()
a._list_adapter_enemy:regUI(e,LegionBattleFightHeadCell,80,5,1,100)
a._lb_my_num=a._panel:getUIByName("Label_num1")
a._lb_enemy_num=a._panel:getUIByName("Label_num2")
a._lb_my_num:setText("")
a._lb_enemy_num:setText("")
g.util.addLabelStroke(a._lb_my_num,ccc3(0x00,0x58,0x80))
g.util.addLabelStroke(a._lb_enemy_num,ccc3(0x00,0x58,0x80))
a._lb_cur_round=a._panel:getUIByName("Label_huihe")
g.util.addLabelStroke(a._lb_cur_round,ccc3(0x00,0x58,0x80))
a._panel_xiaoren=a._panel:getUIByName("Panel_xiaoren")
a._img_small_rank=a._panel:getUIByName("Image_rankBg")
a._img_big_rank=a._panel:getUIByName("Image_rankBg2")
a._img_big_rank:setVisible(false)
a._img_small_rank:setVisible(true)
local f=a._panel:getUIByName("ListView_11")
a._list_adapter_rank=ListViewWithBaseCellAdapter:new()
a._list_adapter_rank:regUI(f,LegionBattleKillRankItem,35,5)
a._base_kill_limit=g.databaseManager.clanBattleConfigReader:getKillLimit()
a._img_pop_name=a._panel:getUIByName("Image_namePop")
a._img_pop_name:setVisible(false)
a._lb_pop_name=a._panel:getUIByName("Label_name")
a._lb_pop_vip=g.baseNumberImage:new(g.numberImageConst.BIG_VIP)
a._panel:getUIByName("Panel_vip"):addChild(a._lb_pop_vip)
a._lb_pop_vip:setText("")
g.util.addLabelStroke(a._lb_pop_name)
a._front_pos={6,7,8}
a._back_pos={11,12,13}
end
_B(_M,"initBackGroundHero",2)
function getCurAttackUid(a,b)return a._attack_info["my_uid"],a._attack_info["enemy_uid"]end
function getTeamInfoByRound(a,b)
local c=a._attack_info["round_info"]
if not c then
return
end
local d=c[b]
if not d then
return
end
return d["my_pos_info"],d["enemy_pos_info"]
end
function getDeathInfoByRound(a,b)
local c=a._attack_info["round_info"]
if not c then
return{},{}
end
local d=c[b]
if not d then
return{},{}
end
return d["my_death_info"],d["enemy_death_info"]
end
function getHpInfoByRound(a,b)
local c=a._attack_info["round_info"]
if not c then
return{},{}
end
local d=c[b]
if not d then
return{},{}
end
return d["my_hp"],a._attack_info["my_max_hp"],d["enemy_hp"],a._attack_info["enemy_max_hp"]
end
function getHeroRecord(a,b,c,d,e,f)
if not b then
return
end
if d and a._is_awake_copy then
local h=g.databaseManager.monsterReader:getRowById(b)
local i=g.databaseManager.monsterTmplReader:getRowById(h["prototype_id"])
return i
else
local j=g.databaseManager.heroReader:getInfoById(b)
if j["isProtagonist"]then
if c then
local k=g.databaseManager.fashionReader:getRowById(c)
local l={}
for m,n in pairs(j)do
l[m]=n
end
l["motion_id"]=k["model"][j.sex]
l["head_pic"]=k["head_pic"][j.sex]
return l
else
return j
end
else
local o=j["awake_id"]
if f and f>0 then
local p=g.databaseManager.heroDressReader:getRowById(f)
j["motion_id"]=p["motion_id"]
elseif o then
return j
elseif e then
j["motion_id"]=j["awake_motion_id"]
end
return j
end
end
end
function getHeroSprite(a,b,c,d,e,f)
local h=a:getHeroRecord(b,c,d,e,f)
local i=h["motion_id"]
local j={type=g.modelConst.MT_LEGIONBATTLE,motion_id=i,npcData={},
is_scale=h["is_scale"]}
local k=LegionBattleSprite:new(j)
return k
end
function initTeamSprite(a,b,c,d,e,f)
local g=nil
for h,i in pairs(b)do
local j=i["htid"]
if g then
c["call_back"]=nil
end
local k=nil
local l=1
if f then
l=-1
k=string.format("%s%s","Panel_right",h)
else
k=string.format("%s%s","Panel_left",h)
end
local m=i["awake_rank"]
local n=i["awake_level"]
local o=a:checkIsAwakeUp(m,n)
local p=a:getHeroSprite(j,e,f,o,i["dress_id"])
local q=a._panel:getUIByName(k)
local r=ccp(q:getPosition())
r=q:getParent():convertToWorldSpace(r)
r=a._panel:convertToNodeSpace(r)
local s=ccp(0,0)
s.x=-r.x-p:getContentSize().width
if f then
s.x=r.x+p:getContentSize().width
end
p:setScaleX(l)
p:setPosition(s)
p:setVisible(true)
p.motionArmature:setVisible(true)
q:addNode(p)
c["start_pos"]=s
p:playChuchangEffect(c)
d[h]=p
g=true
end
end
function checkIsAwakeUp(a,b,c)
if(b and c)then
local d=(b>=g.mainData.userdata.currentConfig["awake_change_level"])
if(d)then
return true
end
end
end
_B(_M,"enterShow",6719,"playStartEffect",2061)
function updateBaseLayer(a)
local b=g.mainData.legionBattleData:getWarInfoByCityId(a._city_id)
if b and b[a._round]then
local c=b[a._round]
local d=c["attack_guildname"]
local e=c["defend_guildname"]
local f=g.mainData.legionData:getGuildID()
local h=g.mainData.legionBattleData:getIsAttackTeam(a._city_id,a._round,f)
local i=""
local j=""
if h then
i=d
j=e
else
i=e
j=d
end
a._lb_my_legion:setText(i)
a._lb_enemy_legion:setText(j)
end
end
function updateHeadLayer(a)
local b=a:getHeadPathByUtid(a._my_user_info["utid"],a._my_user_info["dress_id"])
a._img_my_head:loadTexture(b)
local c=a:getHeadPathByUtid(a._enemy_user_info["utid"],a._enemy_user_info["dress_id"])
a._img_enemy_head:loadTexture(c)
end
function updateUserHeadAndNum(a)
a:updateHeadLayer()
local b=a._my_user_info["rank"]
local c=a._proxy:getTeamNumber()
local d=math.min(c,a._max_enter_number)
if b==d then
a._is_all_finished=true
end
local e=d-b+1
a._lb_my_num:setText(string.format("%s",e))
if a._is_national_war then
local f=NationalWarBattleReportProxy:ins()
a._lb_my_num:setText(#f:getAttackTeamInfo().members)
end
local g=a._proxy:getTeamNumber(true)
b=a._enemy_user_info["rank"]
local h=math.min(g,a._max_enter_number)
if b==h then
a._is_all_finished=true
end
local i=h-b+1
a._lb_enemy_num:setText(string.format("%s",i))
if a._is_national_war then
local j=NationalWarBattleReportProxy:ins()
a._lb_enemy_num:setText(#j:getDefendTeamInfo().members)
end
local k=a._my_user_info["fight_force"]or 0
a._lb_my_force:setText(k)
local l=a._enemy_user_info["fight_force"]or 0
a._lb_enemy_force:setText(l)
a._lb_my_name:setText(a._my_user_info["uname"])
a._lb_enemy_name:setText(a._enemy_user_info["uname"])
a._lb_my_vip:setText(a._my_user_info["vip"])
a._lb_enemy_vip:setText(a._enemy_user_info["vip"])
a._lb_my_level:setText(string.format("%s%s",a._my_user_info["level"],lang("act_star_lv")))
a._lb_enemy_level:setText(string.format("%s%s",a._enemy_user_info["level"],lang("act_star_lv")))
end
function updateStreakLayer(a)
if not a._kill_rank_items then
a._kill_rank_items={}
end
if not a._my_user_info or not a._enemy_user_info then
return
end
local b=a._my_user_info["rank"]
local c=a._enemy_user_info["rank"]
local d=a._proxy:getShowStreakRankData(b,c)
if d then
a._list_adapter_rank:resetData(d)
local e=2
local f=ccp(-110,0)
for g=1,e do
local h=d[g]
if h then
local i=a._kill_rank_items[g]
if i then
i:setData(h,g)
else
local j=LegionBattleKillRankItem:new()
j:setData(h,g)
j:setPosition(f)
a._img_small_rank:addChild(j)
a._kill_rank_items[g]=j
end
f.y=f.y-30
end
end
end
end
function updatePopNameLayer(a,b)
a._img_pop_name:setVisible(true)
if b then
a._lb_pop_name:setText(a._enemy_user_info["uname"])
a._lb_pop_vip:setText(a._enemy_user_info["vip"])
else
a._lb_pop_name:setText(a._my_user_info["uname"])
a._lb_pop_vip:setText(a._my_user_info["vip"])
end
local c=a._lb_pop_name:getSize().width
local d=ccp(a._lb_pop_name:getPosition())
local e=a._panel:getUIByName("Image_dengchang")
e:setPositionX(d.x+c*0.5)
local f=a._panel:getUIByName("Image_v")
local g=a._lb_pop_vip:getWidth()
local h=f:getSize().width
f:setPositionX(d.x-c*0.5-g-5)
local i={}
i["effect_parent"]=a._panel
i["effect_name"]="zhanhunjiesuoTX"
i["zorder"]=3
i["pos"]=ccp(a._img_pop_name:getPosition())
i["call_back"]=function()
a._img_pop_name:setVisible(false)
end
a._effect_util:playPopNameAction(a._img_pop_name,i)
end
function updateHeroSprite(a)
if not a._attack_info then
return
end
local b=false
local c=0
local d,e=a:getCurAttackUid()
if not a._my_lst_id or a._my_lst_id~=d then
b=true
c=1
a._my_lst_id=d
end
local f=false
if not a._enemy_lst_id or a._enemy_lst_id~=e then
f=true
c=c+1
a._enemy_lst_id=e
end
if b or f then
a._lst_attack_is_end=false
end
local h=0
local i=function()
h=h+1
if h>=c then
a:updateUserHpInfo()
a:updateDamageInfo()
g.util:performWithDelay(a._panel,function()
a:playAttackEffect()
end,0.5)
end
end
local j,k=a:getTeamInfoByRound(a._cur_round_num)
if b then
a:removeSpriteArray(a._my_team_sprite)
local l=a._my_user_info["dress_id"]
local m={}
for n,o in pairs(j)do
local p=o["htid"]
local q=o["awake_rank"]
local r=o["awake_level"]
local s=a:checkIsAwakeUp(q,r)
table.insert(m,a:getHeroRecord(p,l,false,s,o["dress_id"]))
end
fightResManager:addRoleResOnly(m)
a._my_team_sprite={}
local t={}
t["is_left"]=true
t["call_back"]=i
a:initTeamSprite(j,t,a._my_team_sprite,l)
a:updatePopNameLayer()
end
a._img_my_info:setVisible(true)
if f then
a:removeSpriteArray(a._enemy_team_sprite)
local u=a._enemy_user_info["dress_id"]
local v={}
for w,x in pairs(k)do
local y=x["htid"]
local z=x["awake_rank"]
local A=x["awake_level"]
local B=a:checkIsAwakeUp(z,A)
table.insert(v,a:getHeroRecord(y,u,true,B,x["dress_id"]))
end
fightResManager:addRoleResOnly(v,true)
a._enemy_team_sprite={}
local C={}
C["is_left"]=false
C["call_back"]=i
a:initTeamSprite(k,C,a._enemy_team_sprite,u,true)
if not b then
a:updatePopNameLayer(true)
end
end
a._img_enemy_info:setVisible(true)
end
_B(_M,"updateNewFightInfo",3022)
function updateUserHpInfo(a)
if not a._attack_info then
return
end
local b,c,d,e=a:getHpInfoByRound(a._cur_round_num)
if b and c then
local f=b*100/c
a._lb_my_hp:setText(string.format("%s/%s",b,c))
a._progress_red_my:_removeTimer()
if a._cur_round_num==0 then
a._progress_red_my:setPercent(f-2)
else
local g=a._progress_my:getPercent()
a._progress_red_my:motionProgress(1,g-2,f-10)
end
a._progress_my:setPercent(f)
end
if d and e then
local h=math.floor(d*100/e)
a._progress_red_enemy:_removeTimer()
if a._cur_round_num==0 then
a._progress_red_enemy:setPercent(h-2)
else
local i=a._progress_enemy:getPercent()
a._progress_red_enemy:motionProgress(1,i-2,h-10)
end
a._progress_enemy:setPercent(h)
a._lb_enemy_hp:setText(string.format("%s/%s",d,e))
end
local j=a._attack_info["round_num"]
local k=10
if a._is_awake_copy then
k=1
elseif a._is_legion_cross or a._is_national_war then
k=2
end
local l=math.min(a._cur_round_num+1,j)
a._lb_cur_round:setText(string.format("%s/%s",l,k))
end
function updateDamageInfo(a)
if not a._attack_info then
return
end
local b,c,d,e=a:getHpInfoByRound(a._cur_round_num)
local f=a._attack_info["round_info"]or{}
local g=f[a._cur_round_num+1]
a._my_is_attack=true
a._enemy_is_attack=true
local h=0
if g then
local i,j,k,l=a:getHpInfoByRound(a._cur_round_num+1)
h=b-i
if h<0 then
a._lb_my_zhilian:setText(string.format("+%d",math.abs(-h)))
a._my_is_attack=false
else
a._lb_my_attack:setText(string.format("%d",h))
end
local m=d-k
if m<0 then
a._lb_enemy_zhilian:setText(string.format("+%d",math.abs(-m)))
a._enemy_is_attack=false
else
a._lb_enemy_attack:setText(string.format("%d",m))
end
end
a._lb_my_attack:setVisible(false)
a._lb_my_zhilian:setVisible(false)
a._lb_enemy_attack:setVisible(false)
a._lb_enemy_zhilian:setVisible(false)
end
function updateTeamInfo(a)
local b=false
local c=false
if not a._my_lst_num then
b=true
c=true
a._my_lst_num=a._my_user_info["rank"]
a._enemy_lst_num=a._enemy_user_info["rank"]
else
local d,e=a:getCurAttackUid()
if not a._cur_my_team[d]then
b=true
end
if not a._cur_enemy_team[e]then
c=true
end
end
if b then
a:initTeamHeadList()
a._my_lst_num=a._my_lst_num+a._per_team_num
end
if c then
a:initTeamHeadList(true)
a._enemy_lst_num=a._enemy_lst_num+a._per_team_num
end
end
function initTeamHeadList(a,b)
local c=1
local d=nil
local e=a._proxy:getTeamNumber(b)
local f=math.min(e,a._max_enter_number)
if b then
if a._is_national_war then
local g=NationalWarBattleReportProxy:ins()
f=#g:getDefendTeamInfo().members
end
d=a._enemy_lst_num
else
if a._is_national_war then
local h=NationalWarBattleReportProxy:ins()
f=#h:getAttackTeamInfo().members
end
d=a._my_lst_num
c=a._per_team_num
end
if not d then
return
end
local i={}
local j={}
local k=d+a._per_team_num-1
if k>f then
if not b then
c=f-d+1
end
k=f
end
for l=d,k do
local m=a._proxy:getUserInfoByIndex(l,b)
if m then
local n=m["uid"]
j[n]=c
i[c]=m
if b then
c=c+1
else
c=c-1
end
end
end
if b then
a._cur_enemy_team=j
else
a._cur_my_team=j
end
a:createHeadList(i,b)
end
_B(_M,"createHeadList",3870,"updateUserDeathInfo",4586,"updateDeathHead",6381)
function updateGuangEffect(a)
local b=a._attack_info["is_win"]
local c=false
local d=1
local e=a._attack_info["streak_num"]
local f=a._proxy:getStreakNumberByUid(lose_id)
local h=1
local i=0
local j=false
if e and e>=h then
c=true
i=e
j=true
elseif f and f>=h then
c=true
i=f
end
if c then
local k=1
if i>=a._base_kill_limit then
k=0.5
end
local l=function(a)
if a>=3 then
return"juntuanzhanTX_redfire",g.soundConst.SOUND_LEGION_BATTLE_RED_FIRE
else
return"juntuanzhanTX_bluefire",g.soundConst.SOUND_LEGION_BATTLE_BLUE_FIRE
end
end
local m=false
if j then
if b then
m=true
end
else
if not b then
m=true
end
end
local n=a._enemy_team_sprite
if m then
n=a._my_team_sprite
end
local o,p=l(i)
for q,r in pairs(n)do
r:playGuangEffect(o)
end
if p then
AudioEngine.playEffectByID(p)
end
if not a._is_awake_copy then
local s=a._img_my_head:getSize()
local t=-s.width*0.5
local u=a._img_enemy_head
if m then
u=a._img_my_head
t=s.width*0.5
end
local v=ccp(u:getPosition())
v=u:getParent():convertToWorldSpace(v)
v=a._panel:convertToNodeSpace(v)
v.x=v.x+t
v.y=v.y-s.height*0.5+10
a._head_armature=a._effect_util:createArmature("juntuanzhanTX_headfire",a._panel,v,2,
false,nil,k)
end
else
if a._head_armature then
a._head_armature:setVisible(false)
end
end
end
_B(_M,"playAttackEffect",1542)
function playRoundEffect(a)
local b=a._attack_info["round_num"]
local c=a._attack_info["is_win"]
local d=nil
local e=function()
if d then
return
end
d=true
if a._cur_round_num>=b then
a:playfightEnd()
else
g.util:performWithDelay(a._panel,function()
a._cur_round_num=a._cur_round_num+1
a:playRoundEffect()
end,1.2)
end
end
local f=function(a,b)
if not a or not b then
return
end
local c=nil
for d,e in pairs(b)do
local f=a[d]
if f and not tolua.isnull(f)then
f:playDeathEffect()
c=true
end
end
return c
end
local h=nil
local i=function()
if h then
return
end
h=true
local d,i=a:getDeathInfoByRound(a._cur_round_num)
local j=nil
if b==1 then
if c then
j=f(a._my_team_sprite,d)
else
j=f(a._enemy_team_sprite,i)
end
else
j=f(a._my_team_sprite,d)
local k=f(a._enemy_team_sprite,i)
j=j or k
end
if j then
AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BATTLE_DEATH)
g.util:performWithDelay(a,e,0.3)
else
g.util:performWithDelay(a,e,0.1)
end
end
local j={}
j["start_pos"]=ccp(0,0)
j["end_pos"]=ccp(250,0)
j["back_pos"]=ccp(-200,0)
j["is_left"]=true
j["is_win"]=c
j["call_back"]=i
local k={}
k["start_pos"]=ccp(0,0)
k["is_left"]=false
k["end_pos"]=ccp(-250,0)
k["back_pos"]=ccp(200,0)
k["is_win"]=not c
if b==1 then
j["end_pos"]=ccp(700,0)
k["end_pos"]=ccp(-700,0)
local l={}
l["pause_call"]=function()
a:stopActions()
end
l["resume_call"]=function()
a:resumeActions()
end
a._effect_util:playPauseAction()
end
for m,n in pairs(a._back_pos)do
local o=a._my_team_sprite[n]
if o then
o:playBehindAttackEffect(b,j)
end
local p=a._enemy_team_sprite[n]
if p and not tolua.isnull(p)then
p:playBehindAttackEffect(b,k)
end
end
for q,r in pairs(a._front_pos)do
local s=a._my_team_sprite[r]
if s then
s:playFrontAttackEffect(b,j)
end
local t=a._enemy_team_sprite[r]
if t and not tolua.isnull(t)then
t:playFrontAttackEffect(b,k)
end
end
local u={}
u["max_round"]=b
u["pos"]=ccp(g.config.design_w*0.5,g.config.design_h*0.5)
u["zorder"]=3
if b==1 and not c then
u["armature_scalex"]=-1
end
u["start_call"]=function()
a:updateUserHpInfo()
end
a._effect_util:plyRoundDaoGuangEffect(a._panel,u)
local v=a._lb_my_zhilian
if a._my_is_attack then
v=a._lb_my_attack
end
local w={}
w["mid_call"]=function()
a:updateDamageInfo()
end
w["max_round"]=b
a._effect_util:playDamageLabelEffect(v,w)
local x=a._lb_enemy_zhilian
if a._enemy_is_attack then
x=a._lb_enemy_attack
end
local y={}
y["max_round"]=b
a._effect_util:playDamageLabelEffect(x,y)
end
function playfightEnd(a)
local b=a._attack_info["is_win"]
local c=nil
if b then
c=true
end
local d=a._attack_info["loser"]
local e=a._attack_info["winner"]
local f=a._attack_info["streak_num"]
local h=a._attack_info["is_spike"]
local i=false
local j=function()
if i then
return
end
if a._attack_info["is_exit"]then
if a._head_armature then
a._head_armature:setVisible(false)
end
end
a._lst_attack_is_end=true
a._cur_fight_num=a._cur_fight_num+1
if not a._bgSound and not a._is_national_war and not a._is_world_team and not a._is_awake_copy and not a._is_legion_cross then
a._bgSound=AudioEngine.playEffectByID(111)
end
a:startNewFight()
i=true
end
local k=function()
if b then
a:removeSpriteArray(a._enemy_team_sprite)
else
a:removeSpriteArray(a._my_team_sprite)
end
a:updateUserDeathInfo(d,c)
if a._attack_info["is_exit"]then
if a._bgSound then
AudioEngine.stopEffect(a._bgSound)
a._bgSound=nil
end
local f=0.05
if not a._is_awake_copy and not a._is_legion_cross and not a._is_team_battle_cs then
local h={}
h["user_id"]=e
h["call_back"]=j
h["is_enemy"]=not c
h["is_report"]=a._is_report
h["worldTeam"]=a._is_world_team
h["nationWar"]=a._is_national_war
h["teamBattleCS"]=a._is_team_battle_cs
g.moduleManager.open(g.panelNameConst.legionBattleKillPanel,h)
f=0.18
end
local i=function()
if b then
a:removeSpriteArray(a._enemy_team_sprite)
else
a:removeSpriteArray(a._my_team_sprite)
end
a:updateUserDeathInfo(e,not c)
if a._is_awake_copy or a._is_legion_cross or a._is_team_battle_cs then
j()
end
end
g.util:performWithDelay(a._panel,i,f)
else
j()
end
end
local l=function()
local b={}
b["pos"]=ccp(g.config.design_w*0.5,g.config.design_h*0.5)
b["zorder"]=3
b["call_back"]=k
a._effect_util:playStopKillEffect(a._panel,b)
end
local m=function()
local b=a._proxy:getStreakNumberByUid(d)
if b and b>=a._base_kill_limit then
l()
else
g.util:performWithDelay(a,k,0.1)
end
end
local n=function()
local b=false
if f==1 then
if a._cur_round_num==1 then
b=true
if a._fight_type==2 then
if h then
b=true
else
b=false
end
end
end
else
b=true
end
if b then
local c={}
c["pos"]=ccp(g.config.design_w*0.5+30,g.config.design_h*0.5)
c["call_back"]=m
c["kill_number"]=f
c["zorder"]=3
a._effect_util:playStreakEffect(a._panel,c)
else
m()
end
end
n()
a:updateGuangEffect()
end
function showFightEndPanel(a)
if a._end_info then
local b=a._end_info["end_data"]
local c=function()
g.moduleManager.close(g.panelNameConst.legionBattleEndPanel)
a:closeHandler()
AudioEngine.resumeMusic()
end
if a._bgSound then
AudioEngine.stopEffect(a._bgSound)
a._bgSound=nil
end
AudioEngine.pauseMusic()
local d=b
d.backCb=c
g.moduleManager.open(g.panelNameConst.legionBattleEndPanel,{dto=d})
end
end
_B(_M,"startNewFight",6597)
function receiveNewFightNoter(a,b)
if not b then
return
end
local c=b["data"]
local d=c["num"]
if not a._cur_fight_num then
a._cur_fight_num=d
end
if a._lst_attack_is_end and not a._is_play_start then
if d==a._cur_fight_num then
a:startNewFight()
end
end
end
function getHeadPathByUtid(a,b,c)
if not b or not c then
return
end
local d=g.databaseManager.fashionReader:getRowById(tonumber(c))
local e=g.databaseManager.currentConfigReader:getHeroTypeByUtid(b)
local f=d["clan_battle_head"][e]
local h=string.format("%sclanBattle/%s.png",g.resPathConst.UiSource,f)
return h
end
function createHeroSpriteByUtid(a,b,c)
if not b then
return
end
local d=g.databaseManager.heroReader:getInfoById(b)
local e=nil
if c then
local f=d["sex"]
local h=g.databaseManager.fashionReader:getRowById(c)
e=h["lihui_id"][f]
else
e=d["lh_id"]
end
if e then
return g.spineSpriteManager:getLihuiSprite(e)
end
end
function receiveFightEnd(a,b)
if not b or not b["data"]then
return
end
local c=b["data"]
local d=c["city_id"]
local e=c["round"]
if d==a._city_id and e==a._round then
a._end_info=c
if a._is_all_finished and a._lst_attack_is_end and a._cur_round_num>0 then
a:showFightEndPanel()
else
a._is_receive_end=true
end
end
end
_B(_M,"stopActions",7680,"resumeActions",7495,"pauseActionByNode",2300,"resumeActionByNode",2301,"barrageHandler",1123,"closeHandler",5415)
function bigRankHandler(a)
local b=CCArray:create()
b:addObject(CCScaleTo:create(0.2,1,0.21))
b:addObject(CCCallFunc:create(function()
a._img_small_rank:setVisible(true)
a._img_big_rank:setVisible(false)
end))
a._img_big_rank:runAction(CCSequence:create(b))
end
function smallRankHandler(a)
a._img_small_rank:setVisible(false)
a._img_big_rank:setVisible(true)
a._img_big_rank:setScaleY(0.21)
local b=CCArray:create()
b:addObject(CCScaleTo:create(0.2,1,1))
a._img_big_rank:runAction(CCSequence:create(b))
end
_B(_M,"jumpHandler",3542)
function createEventTable(a)
local b={}
b["Button_back"]=function()a:closeHandler()end
b["Button_danmu"]=function()a:barrageHandler()end
b["Image_rankBg2"]=function()a:bigRankHandler()end
b["Image_rankBg"]=function()a:smallRankHandler()end
b["Image_rankTitle2"]=function()a:bigRankHandler()end
b["Image_rankTitle"]=function()a:smallRankHandler()end
b["Image_jiantou2"]=function()a:bigRankHandler()end
b["Button_jump"]=function()a:jumpHandler()end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_danmu"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_rankBg2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_rankBg"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_jump"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
_B(_M,"getName",506,"loadRes",2,"removeRes",2) end)
_R("game/game_TM/modules_TM/legionBattle/fight/LegionBatttleFightUtil",function(...) module(...,seeall("lib.Class"),_PS)
UIEffectUtil=_RU"UIEffectUtil"
_streak_name_talbe=nil
_red_color=ccc3(255,0,0)
_dark_red_color=ccc3(176,23,31)
FrameRate=60
_B(_M,"dispose",2512)
function removeRes(a)
g.assetManager:removeRes("common/juntuanzhandou_death_down")
g.assetManager:removeRes("common/juntuanzhandou_death_up")
g.assetManager:removeRes("common/juntuanzhanTX_bluefire")
g.assetManager:removeRes("common/juntuanzhanTX_headfire")
g.assetManager:removeRes("common/juntuanzhanTX_redfire")
g.assetManager:removeRes("common/juntuanzhanTX_liusha")
g.assetManager:removeRes("common/juntuanzhanTX_wusha")
g.assetManager:removeRes("common/juntuanzhanTX_sisha")
g.assetManager:removeRes("common/juntuanzhanTX_sansha")
g.assetManager:removeRes("common/juntuanzhanTX_shuangsha")
g.assetManager:removeRes("common/juntuanzhanTX_miaosha")
g.assetManager:removeRes("common/juntuanzhandouTX_zhongjieshalu")
g.assetManager:removeRes("common/juntuanzhandouTX_1")
g.assetManager:removeRes("common/juntuanzhandouTX_2")
g.assetManager:removeRes("common/juntuanzhandouTX_3")
g.assetManager:removeRes("common/zhanhunjiesuoTX")
end
_B(_M,"ctor",6235)
function loadRes(a)
g.assetManager:loadRes("common/juntuanzhandou_death_down")
g.assetManager:loadRes("common/juntuanzhandou_death_up")
g.assetManager:loadRes("common/juntuanzhanTX_bluefire")
g.assetManager:loadRes("common/juntuanzhanTX_headfire")
g.assetManager:loadRes("common/juntuanzhanTX_redfire")
g.assetManager:loadRes("common/juntuanzhanTX_liusha")
g.assetManager:loadRes("common/juntuanzhanTX_wusha")
g.assetManager:loadRes("common/juntuanzhanTX_sisha")
g.assetManager:loadRes("common/juntuanzhanTX_sansha")
g.assetManager:loadRes("common/juntuanzhanTX_shuangsha")
g.assetManager:loadRes("common/juntuanzhanTX_miaosha")
g.assetManager:loadRes("common/juntuanzhandouTX_zhongjieshalu")
g.assetManager:loadRes("common/juntuanzhandouTX_1")
g.assetManager:loadRes("common/juntuanzhandouTX_2")
g.assetManager:loadRes("common/juntuanzhandouTX_3")
g.assetManager:loadRes("common/zhanhunjiesuoTX")
end
_B(_M,"removeEffectCache",3693,"initEffectCache",5438)
function getAllCacheEffect(a)return a._effect_cache or{}end
function playChuchangEffect(a,b,c)
if not b or not c then
return
end
local d=c["start_pos"]or ccp(0,0)
local e=c["end_pos"]or ccp(0,0)
local f=c["call_back"]
local h=c["hero_scale"]or 1
b:setPosition(d)
local i=e.x-d.x
local j=ccp(d.x+i*0.25,d.y+150)
local k=ccBezierConfig()
k.controlPoint_1=d
k.controlPoint_2=j
k.endPosition=e
local l=0.3
local m=CCArray:create()
m:addObject(CCBezierTo:create(l,k))
m:addObject(CCScaleTo:create(0.08,h,0.9*h))
m:addObject(CCScaleTo:create(0.08,h,h))
m:addObject(CCCallFunc:create(function()
if f then
f()
end
end)
)
AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BATTLE_ENTER)
b:runAction(CCSequence:create(m))
end
function playRoundEffect(a,b,c,d)
if not b or not c then
return
end
local e=c["max_round"]
if e==1 then
a:playOneKillRoundEffect(b,c,d)
else
a:playNormalRoundEffect(b,c,d)
end
end
function playOneKillRoundEffect(a,b,c,d)
if not b or not c then
return
end
local e=c["effect_paras"]
local f=c["move_paras"]
local h=c["damage_paras"]
local i=c["max_round"]
local j=c["is_win"]
local k=f["attack_sprite"]
local l=f["attack_paras"]
local m=f["defend_sprite"]
local n=f["defend_paras"]
local o=function()
if d then
d()
end
end
local p=function()
k:setRotation(0)
m:setRotation(0)
if h then
local c=h["attack_label"]
local d=h["damage_call"]
local e=h["defend_label"]
local f=h["defend_call"]
local i=function()
if h["call_back"]then
h["call_back"]()
end
end
a:playDamageNumberEffect(c,d)
a:playDamageNumberEffect(e,f,i)
end
g.util:performWithDelay(b,o,0.2)
end
local q=nil
local r=nil
local s=nil
local t=nil
local u=1
local v=1
local w=ccp(668,320)
if j then
q=k
r=l
s=m
t=n
u=-1
else
q=m
r=n
s=k
t=l
v=-1
w=ccp(448,320)
end
local x={}
x["start_pos"]=r["start_pos"]
x["end_pos"]=t["start_pos"]
x["hero_scale"]=r["hero_scale"]
x["gap"]=u
a:playWinHeroAttackAction(q,x,p)
a:playLoseHeroAttackAction(s,t)
local y=e["effect_zorder"]
local z=function()
local a=c["stop_paras"]
if a then
local b=a["parent_panel"]
local d=a["stop_time"]or 1
local e=a["stop_call"]
local f=a["resume_call"]
if b and not tolua.isnull(b)then
if e then
e()
end
local h=function()
if f then
f()
end
end
g.util:performWithDelay(b,h,d)
end
end
end
local A=function()
local c=a:createArmature("juntuanzhandouTX_3",b,w,y)
c:setScaleX(v)
AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BATTLE_FIGHT_3)
local d=function()
g.motionManager:shakeScreen(b,5,4,nil,2)
end
g.util:performWithDelay(b,d,0.17)
end
g.util:performWithDelay(b,A,0.1)
end
function playWinHeroAttackAction(a,b,c,d)
if not b or not c then
return
end
local e=c["start_pos"]or ccp(0,0)
local f=c["end_pos"]or ccp(0,0)
local g=c["hero_scale"]or 1
local h=c["gap"]or 0
local i=b:getSize()
local j=f.x+h*i.width*g*0.5
local k=CCArray:create()
local l=CCArray:create()
l:addObject(CCMoveTo:create(0.25,ccp(j,f.y)))
local m=CCArray:create()
m:addObject(CCRotateTo:create(0.17,7))
m:addObject(CCRotateTo:create(0.17,0))
l:addObject(CCSequence:create(m))
k:addObject(CCSpawn:create(l))
k:addObject(CCScaleTo:create(0.1,g,0.9*g))
k:addObject(CCScaleTo:create(0.1,g,g))
k:addObject(CCMoveTo:create(0.15,e))
k:addObject(CCCallFunc:create(function()
if d then
d()
end
end))
b:runAction(CCSequence:create(k))
end
function playLoseHeroAttackAction(a,b,c,d)
if not b or not c then
return
end
local e=c["start_pos"]or ccp(0,0)
local f=c["end_pos"]or ccp(0,0)
local g=c["hero_scale"]or 1
local h=CCArray:create()
h:addObject(CCScaleTo:create(0.1,g,0.9*g))
local i=CCArray:create()
i:addObject(CCScaleTo:create(0.1,g,g))
i:addObject(CCRotateTo:create(0.1,7))
h:addObject(CCSpawn:create(i))
h:addObject(CCRotateTo:create(0.1,0))
h:addObject(CCEaseBounceOut:create(CCMoveBy:create(0.1,ccp(0,-20))))
h:addObject(CCCallFunc:create(function()
if d then
d()
end
end))
b:runAction(CCSequence:create(h))
end
function playNormalRoundEffect(a,b,c,d)
if not b or not c then
return
end
local e=c["effect_paras"]
local f=c["move_paras"]
local h=c["damage_paras"]
local i=c["max_round"]
local j=f["attack_sprite"]
local k=f["attack_paras"]
local l=f["defend_sprite"]
local m=f["defend_paras"]
local n=false
if i==2 then
n=true
end
local o=2
local p=0
local q=function()
p=p+1
if p>=o then
if d then
d()
end
end
end
local r=function()
if h["call_back"]then
h["call_back"]()
end
end
local s=function()
j:setRotation(0)
if h then
local c=h["attack_label"]
local d=h["damage_call"]
local e=h["defend_label"]
local f=h["defend_call"]
a:playDamageNumberEffect(e,f)
a:playDamageNumberEffect(c,d,r)
end
g.util:performWithDelay(b,q,0.2)
end
local t=function()
l:setRotation(0)
g.util:performWithDelay(b,q,0.2)
end
local u=function()
local b=function()
a:playHeroMoveBackAction(j,k,s)
end
local c=a:getHeroMoveEndCallBack(j,b,n)
j:runAction(c)
end
a:playHeroMoveToAttackAction(j,k,u)
local v=function()
local c=function()
local c=e["effect_pos"]
local d=e["effect_zorder"]
local f,h=a:getRoundEffectNameByMaxRound(i)
AudioEngine.playEffectByID(h)
local k=a:createArmature(f,b,c)
g.motionManager:shakeScreen(b,5,4,nil,2)
if not n then
j:setColor(a._dark_red_color)
l:setColor(a._red_color)
end
local o=function()
a:playHeroMoveBackAction(l,m,t,true)
end
local p=a:getHeroMoveEndCallBack(l,o,n,true)
l:runAction(p)
end
a:playHeroMoveToAttackAction(l,m,c)
end
g.util:performWithDelay(b,v,0.08)
end
function playHeroMoveToAttackAction(a,b,c,d)
if not b or not c then
return
end
local e=c["start_pos"]or ccp(0,0)
local f=c["end_pos"]or ccp(0,0)
local g=c["hero_scale"]or 1
b:setPosition(e)
local h=f.x-e.x
local i=ccp(e.x+h*0.25,e.y+200)
local j=ccBezierConfig()
j.controlPoint_1=e
j.controlPoint_2=i
j.endPosition=f
local k=0.2
local l=CCArray:create()
l:addObject(CCScaleTo:create(0.05,g,0.9*g))
local m=CCArray:create()
m:addObject(CCBezierTo:create(k,j))
m:addObject(CCScaleTo:create(0.1,g,g))
m:addObject(CCRotateTo:create(0.1,-7))
local n=CCArray:create()
n:addObject(CCDelayTime:create(0.05))
n:addObject(CCRotateTo:create(0.08,7))
n:addObject(CCScaleTo:create(0.08,g,0.9*g))
m:addObject(CCSequence:create(n))
l:addObject(CCSpawn:create(m))
l:addObject(CCScaleTo:create(0.05,g,g))
l:addObject(CCCallFunc:create(function()
if d then
d()
end
end))
b:runAction(CCSequence:create(l))
end
function getHeroMoveEndCallBack(a,b,c,d,e)
if not b then
return
end
b:setRotation(0)
if d then
local f=ccp(-30,-50)
local g=ccp(30,50)
local h=a._dark_red_color
if e then
f=ccp(30,50)
g=ccp(-30,-50)
h=a._red_color
end
local i=CCArray:create()
i:addObject(CCDelayTime:create(0.05))
i:addObject(CCEaseBounceOut:create(CCMoveBy:create(0.1,ccp(0,-50))))
local j=CCArray:create()
j:addObject(CCMoveBy:create(0.1,f))
local k=CCArray:create()
k:addObject(CCDelayTime:create(0.06))
k:addObject(CCCallFunc:create(function()
b:setColor(h)
end))
j:addObject(CCSequence:create(k))
i:addObject(CCSpawn:create(j))
i:addObject(CCCallFunc:create(function()
b:setColor(ccc3(255,255,255))
end))
i:addObject(CCMoveBy:create(0.1,g))
i:addObject(CCCallFunc:create(function()
b:setColor(h)
end))
i:addObject(CCScaleBy:create(0.1,0.75,0.75))
i:addObject(CCCallFunc:create(function()
c()
end))
return CCSequence:create(i)
else
local l=CCArray:create()
l:addObject(CCDelayTime:create(0.05))
l:addObject(CCCallFunc:create(function()
b:setColor(ccc3(255,255,255))
end))
local m=CCArray:create()
m:addObject(CCEaseBounceOut:create(CCMoveBy:create(0.1,ccp(0,-50))))
m:addObject(CCScaleBy:create(0.1,0.75,0.75))
l:addObject(CCSequence:create(m))
l:addObject(CCCallFunc:create(function()
c()
end))
return CCSequence:create(l)
end
end
function playHeroMoveBackAction(a,b,c,d,e)
if not b or not c then
return
end
local f=c["start_pos"]or ccp(0,0)
local g=c["end_pos"]or ccp(0,0)
local h=c["hero_scale"]or 1
b:setPosition(g)
local i=f.x-g.x
local j=ccp(g.x+i*0.25,g.y+150)
local k=ccBezierConfig()
k.controlPoint_1=g
k.controlPoint_2=j
k.endPosition=f
local l=0.2
local m=CCArray:create()
m:addObject(CCScaleTo:create(0.05,h,0.9*h))
local n=CCArray:create()
n:addObject(CCBezierTo:create(l,k))
n:addObject(CCScaleTo:create(0.1,h,h))
local o=CCArray:create()
o:addObject(CCDelayTime:create(0.1))
o:addObject(CCRotateTo:create(0.08,10))
o:addObject(CCScaleTo:create(0.08,h,0.9*h))
n:addObject(CCSequence:create(o))
m:addObject(CCSpawn:create(n))
m:addObject(CCCallFunc:create(function()
if e then
b:setColor(a._red_color)
else
b:setColor(a._dark_red_color)
end
end))
m:addObject(CCScaleTo:create(0.05,h,h))
m:addObject(CCCallFunc:create(function()
b:setColor(ccc3(255,255,255))
end))
m:addObject(CCCallFunc:create(function()
if d then
d()
end
end))
b:runAction(CCSequence:create(m))
end
_B(_M,"getRoundEffectNameByMaxRound",5174)
function playStreakEffect(a,b,c)
if not b or not c then
return
end
local d=c["kill_number"]
local e=c["pos"]or ccp(0,0)
local f=c["zorder"]
local h=c["call_back"]
local i=a:getStreakNameByKill(d)
local j=a:getStreakSoundId(d)
if j then
AudioEngine.playEffectByID(j)
end
if i then
a:createArmature(i,b,e,f,false,h)
g.motionManager:shakeScreen(b,5,4,nil,2)
else
if h then
h()
end
end
end
_B(_M,"getStreakNameByKill",1603,"getStreakSoundId",6253)
function playStopKillEffect(a,b,c)
if not b or not c then
return
end
local d="juntuanzhandouTX_zhongjieshalu"
local e=c["pos"]or ccp(0,0)
local f=c["zorder"]
local h=c["call_back"]
a:createArmature(d,b,e,f,nil,h)
AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BATTLE_ZHONGJIE)
end
function playDamageNumberEffect(a,b,c,d)
if not b then
return
end
b:setVisible(true)
local e=ccp(b:getPosition())
b:setScale(0.2)
b:setOpacity(0)
b:setPositionY(e.y-60)
local f=CCArray:create()
local g=CCArray:create()
g:addObject(CCScaleTo:create(0.1,1.5))
g:addObject(CCFadeTo:create(0.1,255))
g:addObject(CCMoveBy:create(0.1,ccp(0,60)))
f:addObject(CCSequence:create(g))
f:addObject(CCScaleTo:create(0.05,0.85))
f:addObject(CCScaleTo:create(0.05,1))
f:addObject(CCDelayTime:create(0.3))
local h=CCArray:create()
h:addObject(CCMoveBy:create(0.05,ccp(0,20)))
h:addObject(CCFadeTo:create(0.15,0))
h:addObject(CCScaleTo:create(0.15,0.8))
f:addObject(CCCallFunc:create(function()
if c then
c()
end
end))
f:addObject(CCSequence:create(h))
f:addObject(CCCallFunc:create(function()
b:setPosition(e)
if d then
d()
end
end))
b:runAction(CCSequence:create(f))
end
function playDeathEffect(a,b,c,d)
if not b or not c then
return
end
local e=c["call_back"]
local f=c["down_effect"]
local h=c["down_pos"]
local i=c["down_zorder"]
a:createArmature(f,b,h,down_zorder)
local j=c["up_effect"]
local k=c["up_pos"]
local l=c["up_zorder"]
a:createArmature(j,b,k,l,nil,e)
AudioEngine.playEffectByID(g.soundConst.SOUND_LEGION_BATTLE_DEATH)
if d then
local m=c["hero_scale"]or 1
local n=CCArray:create()
n:addObject(CCScaleTo:create(0.1,m,1.1*m))
n:addObject(CCMoveBy:create(0.1,ccp(0,30)))
n:addObject(CCFadeTo:create(0.1,0))
d:runAction(CCSpawn:create(n))
end
end
function plyRoundDaoGuangEffect(a,b,c)
if not b or not c then
return
end
local d=c["max_round"]
local e=c["pos"]or ccp(0,0)
local f=c["zorder"]
local h=c["call_back"]
local i=c["start_call"]
local j=c["armature_scalex"]or 1
local k,l,m=a:getDaoGuangEffectNameByRound(d)
local n=CCArray:create()
n:addObject(CCDelayTime:create(l/FrameRate))
n:addObject(CCCallFunc:create(function()
if i then
i()
end
g.motionManager:shakeScreen(b,5,4,nil,2)
local c=a:createArmature(k,b,e,f,nil,h)
c:setScaleX(j)
if m then
AudioEngine.playEffectByID(m)
end
end))
b:runAction(CCSequence:create(n))
end
function getDaoGuangEffectNameByRound(a,b)
if b==1 then
return"juntuanzhandouTX_3",30,g.soundConst.SOUND_LEGION_BATTLE_FIGHT_3
elseif b==2 then
return"juntuanzhandouTX_2",8,g.soundConst.SOUND_LEGION_BATTLE_FIGHT_2
elseif b>=3 then
return"juntuanzhandouTX_1",8,g.soundConst.SOUND_LEGION_BATTLE_FIGHT_1
end
end
function playDamageLabelEffect(a,b,c)
if not b then
return
end
local d=c["call_back"]
local e=c["max_round"]
local f=c["mid_call"]
local g=0
if e==1 then
g=46
else
g=41
end
b:setVisible(true)
b:setScale(0.2)
b:setOpacity(0)
local h=ccp(b:getPosition())
b:setPositionY(h.y-60)
local i=CCArray:create()
local j=CCArray:create()
j:addObject(CCScaleTo:create(0.1,1.5))
j:addObject(CCFadeTo:create(0.1,255))
j:addObject(CCMoveBy:create(0.1,ccp(0,60)))
i:addObject(CCDelayTime:create(g/FrameRate))
i:addObject(CCSequence:create(j))
i:addObject(CCScaleTo:create(0.05,0.85))
i:addObject(CCScaleTo:create(0.05,1))
i:addObject(CCDelayTime:create(0.3))
i:addObject(CCCallFunc:create(function()
if f then
f()
end
end))
local k=CCArray:create()
k:addObject(CCMoveBy:create(0.05,ccp(0,20)))
k:addObject(CCFadeTo:create(0.15,0))
k:addObject(CCScaleTo:create(0.15,0.8))
i:addObject(CCSequence:create(k))
i:addObject(CCCallFunc:create(function()
b:setPosition(h)
if d then
d()
end
end))
if b and not tolua.isnull(b)then
b:runAction(CCSequence:create(i))
end
end
function playPauseAction(a,b)
if not b or not effect_paras then
return
end
local c=effect_paras["pause_call"]
local d=effect_paras["resume_call"]
local e=CCArray:create()
e:addObject(CCDelayTime:create(32/FrameRate))
e:addObject(CCCallFunc:create(function()
g.motionManager:shakeScreen(a,5,8,2/FrameRate,2)
end))
e:addObject(CCDelayTime:create(4/FrameRate))
e:addObject(CCCallFunc:create(function()
if c then
c()
end
end))
e:addObject(CCDelayTime:create(7/FrameRate))
e:addObject(CCCallFunc:create(function()
if d then
d()
end
end))
a:runAction(CCSequence:create(e))
end
function playPopNameAction(a,b,c)
if not b or not c then
return
end
local d=c["effect_name"]
local e=c["effect_parent"]
local f=c["zorder"]
local g=c["call_back"]
local h=c["pos"]
b:setOpacity(255)
local i=ccp(b:getPosition())
b:setPositionX(i.x+200)
local j=CCArray:create()
local k=CCMoveTo:create(0.1,i)
local l=CCDelayTime:create(0.7)
local m=CCFadeOut:create(0.5)
local n=CCCallFunc:create(function()
if g then
g()
end
end)
j:addObject(k)
j:addObject(l)
j:addObject(m)
j:addObject(n)
b:runAction(CCSequence:create(j))
a:createArmature(d,e,h,f)
end
_B(_M,"createArmature",7868) end)
_R("game/game_TM/modules_TM/legionBattle/fight/report/LegionBattleReportScene",function(...) module(...,seeall("game.game_TM.modules_TM.legionBattle.fight.LegionBattleFightScene"),_PS)
LegionBattleReportProxy=_RT"legionBattle.fight.report.LegionBattleReportProxy"
LegionBattleFightHeadCell=_RT"legionBattle.fight.LegionBattleFightHeadCell"
LegionBattleKillRankItem=_RT"legionBattle.fight.LegionBattleKillRankItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
LegionBatttleFightUtil=_RT"legionBattle.fight.LegionBatttleFightUtil"
LegionConst=_RC"LegionConst"
_proxy=nil
_effect_util=nil
function dispose(a)a:clearAllState()super.dispose(a)end
_BT(_M,"removeNoter",858,"addNoter",1453)
_B(_M,"clearAllState",3654)
function ctor(a,b,c)
a:clearAllState()
a._proxy=LegionBattleReportProxy:ins()
a._city_id=b["city_id"]
a._round=b["round"]
a._lst_fight=b["lst_fight"]
a._proxy:setCityId(a._city_id)
a._proxy:setRound(a._round)
a._proxy:setLstFight(a._lst_fight)
a._is_report=true
local d=a._proxy:getAttackInfoByFightNum(1)
if d then
a:dataReady()
else
a._proxy:checkDataAvialable(function()a:dataReady()end)
end
end
function dataReady(a)
a:initData()
a:initLayout()
a:initBackGroundHero()
a:updateBaseLayer()
a:addNoter()
a:sceneReady()
a._effect_util=LegionBatttleFightUtil:new()
a:initEffectCache()
a._cur_fight_num=1
local b=false
if a._cur_fight_num then
local c=a._proxy:getAttackInfoByFightNum(a._cur_fight_num)
if c then
b=true
end
end
if b then
a._panel_battle:setVisible(true)
a:startNewFight()
else
a._panel_battle:setVisible(false)
a:playStartEffect()
end
if not a._is_national_war and not a._is_world_team and not a._is_awake_copy and not a._is_legion_cross and not a._is_team_battle_cs then
a._bgSound=AudioEngine.playEffectByID(111)
BarrageProxy:enterRoom(1,function()end)
end
if a._is_national_war and a._is_world_team or a._is_awake_copy or a._is_legion_cross or a._is_team_battle_cs then
a._panel:getUIByName("Image_v"):setVisible(false)
local d=a._lb_pop_name:getPositionX()
a._lb_pop_name:setPositionX(d-20)
end
if a._is_team_battle_cs or a._is_national_war then
a._panel:getUIByName("Button_jump"):setVisible(true)
else
a._panel:getUIByName("Button_jump"):setVisible(false)
end
end
_B(_M,"enterShow",2)
function playStartEffect(a)a._panel_battle:setVisible(true)end
function getCurAttackUid(a,b)
return a._attack_info["attack_uid"],a._attack_info["defend_uid"]
end
function getTeamInfoByRound(a,b)
local c=a._attack_info["round_info"]
if not c then
return
end
local d=c[b]
if not d then
return
end
return d["attack_pos_info"],d["defend_pos_info"]
end
function getDeathInfoByRound(a,b)
local c=a._attack_info["round_info"]
if not c then
return{},{}
end
local d=c[b]
if not d then
return{},{}
end
return d["attack_death_info"],d["defend_death_info"]
end
function getHpInfoByRound(a,b)
local c=a._attack_info["round_info"]
if not c then
return{},{}
end
local d=c[b]
if not d then
return{},{}
end
return d["attack_hp"],a._attack_info["attack_max_hp"],d["defend_hp"],a._attack_info["defend_max_hp"]
end
function updateBaseLayer(a)
local b=nil
if a._lst_fight then
b=g.mainData.legionBattleData:getLstWarInfoByCityId(a._city_id)
else
b=g.mainData.legionBattleData:getWarInfoByCityId(a._city_id)
end
if b and b[a._round]then
local c=b[a._round]
local d=c["attack_guildname"]
local e=c["defend_guildname"]
a._lb_my_legion:setText(d)
a._lb_enemy_legion:setText(e)
end
end
_B(_M,"startNewFight",7080)
_BT(_M,"showFightEndPanel",6824)
function recieveReportDataNoter(a,b)a:startNewFight()end
_B(_M,"receiveNewFightNoter",36,"receiveFightEnd",36,"closeHandler",531)
_BT(_M,"getName",507) end)
