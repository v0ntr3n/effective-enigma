local _P=require("packs.init") local _R=_P.r local _A=_P.a local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RU=_P.ru
_R("game/modules/job/GainJobSkillShowPanel",function(...) module(...,_SM"uiModule.GainSignalItemShowPanel",_PS)JobSkillIconEffect=_RM"job.component.JobSkillIconEffect"
function getName(a)return g.panelNameConst.gainJobSkillShowPanel end
function updateArmBigIcon(a)a:clearArmBigIcon()if not a._id then return end a._img_shadow:setVisible(true)local b=""local c=1 local d=g.databaseManager.jobSkillReader:getRowById(a._id)a._arm_big_icon=JobSkillIconEffect:new()a._arm_big_icon:setDbInfo(d,true)a._panel_arm_icon:addChild(a._arm_big_icon)b=d.jobSkill_name c=d.quality local e=ccc3(g.qualityColourConst.getColourByQualityId(c))a._quality=c a._lb_name:setText(b)a._lb_name:setColor(e)a._effectSoundId=AudioEngine.playEffectByID(g.soundConst.SOUND_ITEM_HECHENG)end
function playNormalItemShowEffect(a)a:updateArmBigIcon()if a._arm_big_icon and a._panel_arm_icon then a._panel_arm_icon:setScale(1)a._panel_bg:setVisible(false)end a:playNameEffect()end
function detailHandler(a)if not a._id then return end g.moduleManager.open(g.panelNameConst.jobSkillPanel,{item=g.mainData.jobData.jobSkillMap[a._id],type=0,is_other_view=true})end
function playNameEffect(a)a._img_arm_name:setVisible(true)a._img_arm_name:setScale(1)g.guideManager:register(a)if g.guideManager:getCurStepName()=="DialogPanel"then g.alertSuspend:showAlert(lang"qw_39")end a.btn_quit:setTouchEnabled(true)a:setOutSideClose(true,true)end
function playArmShowEffect(a)a:playNormalItemShowEffect()end
function showFinished(a)super.super.showFinished(a)a:playArmShowEffect()end
function clickOutSideHandler(a)AudioEngine.playEffectByID(g.soundConst.SOUND_SIDE_CLOSE_PANEL)a:quitHandler()end end)
_R("game/modules/job/GetJobSkillRewardTip",function(...) module(...,_SU"BasePanel",_PS)
DecomposeGainItemCell=_RM"decompose.getRewardTip.DecomposeGainItemCell"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
_B(_M,"ctor",5589)
function init(a)
a.panel=g.baseJsonUI:new("UI_JobUpgrade_skill_reset")
a.listview=a.panel:getUIByName("ListView_item")
a.lb_title=a.panel:getUIByName("Label_title")
a.lb_des=a.panel:getUIByName("Label_des")
a.panel_show=a.panel:getUIByName("Panel_show")
a.img_gold=a.panel:getUIByName("Image_gold")
a.lb_gold=a.panel:getUIByName("Label_goldNum")
a.bt_cancel=a.panel:getUIByName("Button_cancel")
a.bt_confirm=a.panel:getUIByName("Button_confirm")
a:addWidget(a.panel)
a.bt_cancel:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a.bt_confirm:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)
a:setOutSideClose(true)
a.bt_confirm:setTitleText(lang("decompose_sure"))
a.bt_cancel:setTitleText(lang("decompose_cancel"))
a.lb_des:setText(lang("decompose_spend_tip"))
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,DecomposeGainItemCell,130,0,4,110,20)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:setPanelData()
end
_B(_M,"setPanelData",6240,"setListViewPos",6295,"createTabEvent",4639,"createTabSound",3342,"dispose",2)
function getName(a)return g.panelNameConst.getJobSkillRewardTip end end)
_R("game/modules/job/JobMainPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
JobIconEffect=_RM"job.component.JobIconEffect"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
JobPreviewUIAdapter=_RM"job.component.JobPreviewUIAdapter"
JobLeftCell=_RM"job.component.JobLeftCell"
JobProxy=_RM"job.JobProxy"
JobMainDetailInfoCell=_RM"job.component.attr.JobMainDetailInfoCell"
JobHalidomSystemGift=_RM"job.component.attr.JobHalidomSystemGift"
JobAttrDetailCell=_RM"job.component.JobAttrDetailCell"
currentData=nil
function getName(a)return g.panelNameConst.jobMainPanel end
_B(_M,"dispose",4543)
function regNoter(a)regNotification(g.noteConst.JOB_UPGRADE_OK,a._update,a)end
function unregNoter(a)removeNotification(g.noteConst.JOB_UPGRADE_OK,a)end
function ctor(a,b,c)
super.ctor(a)
a.proxy=JobProxy:ins()
a.proxy:checkDataAvialable(function()
a.select_index=1
a.pos=c
a:_initLayout()
a:_initListView()
a:regNoter()
a:_update()
end)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_JobUpgrade_main")
a:addWidget(a.panel)
a.panel_progress=a.panel:getUIByName("Panel_progress")
a.listview_left=a.panel:getUIByName("ListView_halidom")
a.img_up=a.panel:getUIByName("Image_up")
a.img_down=a.panel:getUIByName("Image_down")
a.panel:getUIByName("ProgressBar_fragment"):setVisible(false)
a.lb_exp=a.panel:getUIByName("Label_exp")
a.lb_exp:setVisible(false)
a.bt_reinforce=a.panel:getUIByName("Button_qianghua")
a.bt_reinforce:enableTitleStroke(ccc3(0x39,0x0e,0x01),2,true)
a.bt_fragment=a.panel:getUIByName("Button_fragment")
a.lb_name=a.panel:getUIByName("Label_name")
a.panel_touch=a.panel:getUIByName("Panel_halidom_touch")
a.panel_touch:setVisible(false)
a.panel_progress:setVisible(false)
a.img_jobSkill_red=a.panel:getUIByName("Image_reddot1")
a.img_qianghua_red=a.panel:getUIByName("Image_qianghua_red")
a.panel_job_effect=a.panel:getUIByName("Panel_halidom_effect")
a.listView=a.panel:getUIByName("ListView_bgRight")
a.panelPreview=a.panel:getUIByName("Panel_overview")
a.panelPreviewOut=a.panel:getUIByName("Panel_5")
a.panelPreview:addChild(JobPreviewUIAdapter:new().panel)
a.panelPreviewOut:setVisible(false)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a._effect_util=ArmSucessEffectUtil:new()
a._effect_util:regPanel(a.panel)
end
function _update(a)
local b=g.databaseManager.jobListReader:getAllJobRanks()
local c=g.databaseManager.jobListReader:getRowById(g.mainData.jobData.jobLevel).jobtier
local d={}
local e={}
for f,h in ipairs(b)do
local i=g.databaseManager.jobListReader.jobFirstLevelPerRank[h]
local j=g.databaseManager.jobListReader:getRowById(i)
table.insert(e,{record=j,rank=h})
d[h]=f
end
a._listViewLeftAdapter:resetData(e)
local k=(90*(d[c]-1))/(90*#b-490)
k=k>1 and 1 or k
a._listViewLeftAdapter:jumpToPercent(k*100)
a:showInfo()
if not tolua.isnull(a.bigIcon)then
a.bigIcon:dispose()
a.bigIcon:removeFromParentAndCleanup(true)
a.bigIcon=nil
end
a.bigIcon=JobIconEffect:new()
a.bigIcon:setDbInfo({big_pic="jobmark"..c},true)
a.panel_job_effect:addChild(a.bigIcon)
a.lb_name:setText(string.format(lang("translate_2804"),lang("number_"..c)))
a.img_qianghua_red:setVisible(a.proxy:isCanUpJob())
a.img_jobSkill_red:setVisible(g.mainData.jobData:checkJobSkillRedPoint())
end
function _onPreView(a)a.panelPreviewOut:setVisible(true)end
function createTabEvent(a)
local b={}
b["Button_exit"]=function()a:close()end
b["Button_17"]=function()g.moduleManager.open(g.panelNameConst.bagJobSkillPanel)end
b["Button_qianghua"]=function()g.moduleManager.open(g.panelNameConst.jobUpPanel,2)end
b["Button_army"]=function()g.moduleManager.open(g.sceneNameConst.formationScene,nil,true)a:close()end
b["Button_5"]=function()g.moduleManager.open(g.panelNameConst.jobUpPanel,1)end
b["Panel_5"]=function()a.panelPreviewOut:setVisible(false)end
b["Button_introduction"]=function()g.moduleManager.open(g.panelNameConst.introductionPanel,78)end
return b
end
function createTabSound(a)
local b={}
b["Button_exit"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_17"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_qianghua"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_army"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_5"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_5"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_introduction"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function showInfo(a)
if a.listView then
a.listView:removeAllItems()
end
local b=JobAttrDetailCell:new()
b:setData(g.mainData.jobData:getAttrList())
a.listView:pushBackCustomItem(b)
local c=g.mainData.jobData:getJobDes()
if c then
a.item_des=JobMainDetailInfoCell:new()
a.item_des:setItem({dbItem={des=c}})
a.listView:pushBackCustomItem(a.item_des)
end
local d=#g.mainData.jobData:getJobHalidomGifts()
if d>0 then
a.item_gift=JobHalidomSystemGift:new()
a.item_gift:setItem(d)
a.listView:pushBackCustomItem(a.item_gift)
end
end
_B(_M,"checkStatus",2)
function upToTopLayer(a)a:_update()end
function _initListView(a)
a._listViewLeftAdapter=ListViewWithBaseCellAdapter:new()
a._listViewLeftAdapter:regUI(a.listview_left,JobLeftCell,90,0,0,125,0)
a._listViewLeftAdapter:regScorllViewEventCb(a.cellArrow,a)
end
_B(_M,"cellArrow",5557) end)
_R("game/modules/job/JobPreviewRankPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
JobLevelCell=_RM"job.component.JobLevelCell"
function getName(a)return g.panelNameConst.jobPreviewRankPanel end
_B(_M,"dispose",4065)
function ctor(a,b,c)
super.ctor(a)
a.rank=c
a:_initLayout()
a:setOutSideClose(true)
end
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_JobUpgrade_overviewcell")
a:addWidget(a.panel)
a._listView=a.panel:getUIByName("ListView_41")
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView,JobLevelCell,280,0,1,160,0)
local b=g.databaseManager.jobListReader:getAllRecordsByRank(a.rank)
local c={}
for d,e in ipairs(b)do
local f={record=e,max=#b,isPreview=true}
table.insert(c,f)
end
a._listViewAdapter:resetData(c)
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function createTabEvent(a)
local b={}
b["Button_42"]=function()a:close()end
return b
end
function createTabSound(a)
local b={}
b["Button_42"]=g.soundConst.SOUND_UI_NORMAL_BACK
return b
end end)
_R("game/modules/job/JobProxy",function(...) module(...,_SC"BaseProxy",_PS)
AttrCalculateUtil=_RM"heroFormation.AttrCalculateUtil"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
_ins=nil
_B(_M,"ins",951,"ctor",223)
function essentialData(a)return{g.mainData.jobData}end
function reinforceJobSkill(a,b,c)
g.network:sendMsg(g.netConst.CS_JOB_SKILL_LEVEL_UP,function(d,e)a:onReinforceJobSkill(d,e,b,c)end,{b.dbItem.id})
end
function onReinforceJobSkill(a,b,c,d,e)
local f=d.reinforce_level+1
d:setReinforceLevel(f)
FormationTipUtil:showFcTip()
if e then
e(b)
end
sendNotification(g.noteConst.JOB_SKILL_REINFORCE_OK,d)
end
function progressJobSkill(a,b,c,d)
local e=function(e,f)a:onProgressJobSkill(e,f,b,c,d)end
g.network:sendMsg(g.netConst.CS_JOB_SKILL_LEVEL_UP,e,{b.dbItem.id})
end
function onProgressJobSkill(a,b,c,d,e,f)
if b then
local h,i=d:getProgressMax()
local j=d.progress_rank*i+d.progress_level+1
d:setProgressLevel(math.floor(j/i),j%i)
g.spendManager:spendByInfo(g.priceTypeConst.COPPER,f)
FormationTipUtil:showFcTip()
if e then
e()
end
sendNotification(g.noteConst.JOB_SKILL_PROGRESS_OK,d)
end
end
function sendAddJobSkill(a,b,c)
g.network:sendMsg(g.netConst.CS_JOB_SKILL_EQUIP,
function(d,e)
a:onAddJobSkill(d,e,b,c)
end,
{b,c.dbItem["id"]})
end
function onAddJobSkill(a,b,c,d,e)
local f=g.mainData.heroFormationData:getHeroInfo(d)
local h=AttrCalculateUtil:getShowAttrMap(f)
local i=g.mainData.heroFormationData:getJobSkillInfo(d)
i:addItem(e)
sendNotification(g.noteConst.HERO_ADD_JOB_SKILL_OK,{e})
local j=FormationTipUtil:getHeroAttrChange(h,f)
g.tipsManager:showAttributeChangeTips({["attr"]=j,["gap"]=-50})
FormationTipUtil:showFcTip()
end
function sendRemoveJobSkill(a,b)
local c=b["formationPos"]
g.network:sendMsg(g.netConst.CS_JOB_SKILL_UNLOAD,
function(b,d)
a:onRemoveJobSkill(b,d,c)
end,
{c})
end
function onRemoveJobSkill(a,b,c,d)
local e=g.mainData.heroFormationData:getHeroInfo(d)
local f=AttrCalculateUtil:getShowAttrMap(e)
local h=g.mainData.heroFormationData:getJobSkillInfo(d)
h:removeItem()
sendNotification(g.noteConst.HERO_REMOVE_JOB_SKILL_OK,1)
local i=FormationTipUtil:getHeroAttrChange(f,e)
g.tipsManager:showAttributeChangeTips({["attr"]=i,["gap"]=-50})
FormationTipUtil:showFcTip()
end
function getJobSkillIconData(a,b)
local c=g.databaseManager.jobSkillReader:getAllIds()
if b then
local d={}
for e,f in ipairs(c)do
for h,i in ipairs(b)do
local j=g.mainData:getJobSkills()[f]
if j.dbItem.quality==i then
table.insert(d,f)
end
end
end
return d
else
return c
end
end
function getJobSkillDataById(a,b)return g.mainData.jobSkillData.jobSkillMap[b]end
function sort(a,b)
table.sort(b,function(b,c)
local d=a:getJobSkillDataById(b)
local e=a:getJobSkillDataById(c)
local f=d:getHeroInfo()
local g=e:getHeroInfo()
if f and g==nil then
return true
elseif f==nil and g then
return false
end
if d.dbItem.quality~=e.dbItem.quality then
return d.dbItem.quality>e.dbItem.quality
end
if d.dbItem.id~=e.dbItem.id then
return d.dbItem.id<e.dbItem.id
end
end
)
end
function activate(a,b,c)
if g.mainData.bagData:getNumByTempId(b.dbItem.fragments_id)<b.dbItem.combined_requirements then
g.alertSuspend:showAlert(lang("ui_771"))
return
end
g.network:sendMsg(g.netConst.CS_JOB_SKILL_COMPOSE,function(d,e)
a:onActivate(d,e,c,b)
end,{b.dbItem.id})
end
function onActivate(a,b,c,d,e)
if b then
e:setActivate(true)
if d then d()end
end
end
function getRebornReward(a,b)
local c={}
local d={}
local e=0
local f=b.reinforce_level
for h=1,f-1 do
local i=b.dbItem.cost_id[h]
local j=b.dbItem.cost_num[h]
for k,l in ipairs(i)do
if l~=0 and j[k]>0 then
if d[l]==nil then
d[l]=j[k]
else
d[l]=d[l]+j[k]
end
end
end
end
c=a:combineMap(d,c)
local m={}
for n,o in pairs(c)do
table.insert(m,{g.priceTypeConst.ITEM,n,o})
end
return m
end
function getJobSkillExpReward(a,b)
local c=a:getJobSkillExpGoods(b)
local d={}
local e=b.reinforce_exp
for f,g in ipairs(c)do
local h=math.floor(e/g["enhance_provide_exp"])
e=e%g["enhance_provide_exp"]
if h>0 then
d[g.id]=h
end
end
return d
end
function saveName(a,b,c)
g.network:sendMsg(g.netConst.CS_JOB_SETNAME,function(a,d)
g.mainData.jobData.jobName=b
if c then
c()
end
end,{b})
end
function isCanUpJob(a,b)
local c=tonumber(g.mainData.jobData and g.mainData.jobData.jobLevel)
if not c or c<=0 then return false end
local d=g.databaseManager.jobListReader:getAllIds()
if c>#d or g.mainData.jobData:checkSubLevel(#d)then
if b then
g.alertSuspend:showAlert(lang("translate_2798"))
end
return false
end
local e=g.databaseManager.jobListReader:getRowById(c)
if g.mainData.jobData:checkSubLevel()then
e=g.databaseManager.jobListReader:getRowById(c+1)
end
for f,h in ipairs(e.cost)do
local i=h[2]
local j=h[3]
local k=g.mainData.bagData:getNumByTempId(i)
if k<j then
if b then
g.alertSuspend:showAlert(lang("arm_advance_less_items"))
end
return false
end
end
return true
end
function upJob(a,b)
if not a:isCanUpJob(true)then
return
end
g.network:sendMsg(g.netConst.CS_JOB_UPGRADE,function(c,d)
a:onUpJob(c,d,b)
end)
end
function onUpJob(a,b,c,d)
if g.mainData.jobData:checkSubLevel()then
g.mainData.jobData.jobLevel=g.mainData.jobData.jobLevel+1
g.mainData.jobData.jobSubLevel=1
else
g.mainData.jobData.jobSubLevel=g.mainData.jobData.jobSubLevel+1
end
g.mainData.jobData:setCalculateFlag()
g.mainData.halidomData:setCalculateFlag()
FormationTipUtil:showFcTip()
if d then
d(b)
end
sendNotification(g.noteConst.JOB_UPGRADE_OK)
end
_B(_M,"combineMap",4814)
function reborn(a,b,c,d)
g.network:sendMsg(g.netConst.CS_JOB_SKILL_REBORN,function(e,f)a:onReborn(e,f,c,b,d)end,{b.dbItem.id})
end
function onReborn(a,b,c,d,e,f)
if b=="ok"then
local h=e.dbItem.jobskill_reset_price[1][1]
local i=e.dbItem.jobskill_reset_price[1][3]
g.spendManager:spendByInfo(h,i)
g.rewardManager:addRewardsByFixTb(f,false)
e:reborn()
FormationTipUtil:showFcTip()
if d then d()end
end
end end)
_R("game/modules/job/JobSkillItem",function(...) module(...,seeall("lib.Class"),_PS)
isActivate=nil
reinforce_level=nil
attrMap=nil
gift_attrMap=nil
attr_show_map=nil
formationPos=nil
_B(_M,"ctor",3427)
function initGiftMap(a)
a.giftMap_reinforce={}
for b,c in ipairs((a["dbItem"]and type(a["dbItem"]["all_attri_ids"])=="table")and a["dbItem"]["all_attri_ids"]or{})do
local d,e=c[1],c[2]
if e<100 then e=nil end
a.giftMap_reinforce[d]=e
end
end
function getLevelUpLimit(a,b)
if a.levelLimit then return a.levelLimit[b]end
a.levelLimit={}
for c,d in ipairs((a.dbItem and type(a.dbItem.skill_level_up_requirements)=="table")and a.dbItem.skill_level_up_requirements or{})do
a.levelLimit[d[1]]=d[2]
end
return a.levelLimit[b]
end
function setDBItem(a,b)
a.dbItem=b
a.reinforce_level=1
a:initGiftMap()
a:_calculateAttr()
end
_B(_M,"setActivate",1241)
function setData(a,b)
a.isActivate=true
a.reinforce_level=b["level"]
if b["pos"]then
a:bindFormationPos(b["pos"])
end
a:_calculateAttr()
end
_B(_M,"bindFormationPos",2994,"unbindFormationPos",2737,"getHeroInfo",2839,"getReinforceMax",663,"isReinforceLimit",880,"getReinforceAdd",5621)
function setReinforceLevel(a,b)
a.reinforce_level=b or 1
a:_calculateAttr()
a:_setCalculateFlag()
end
_B(_M,"setProgressLevel",3525)
function getNextProgressGift(a,b)
for c,d in ipairs(a:getAllGiftData())do
if(d.level==b+1)then
return d
end
end
end
function getNextProgressSkill(a,b)
for c,d in ipairs(a:getSkillData())do
if(d.require_level==b+1)then
return d
end
end
end
function getGiftData(a)
local b={}
for c,d in pairs(a.giftMap_reinforce)do
table.insert(b,{type=1,gift_id=d,level=c})
end
return b
end
_B(_M,"getCurrentSkill",4443)
function getSkillData(a)
local b={}
for c,d in ipairs(a.dbItem["jobSkill_linkId"]or{})do
local e,f=d[1],d[2]
local g=1
table.insert(b,{type=2,gift_id=f,require_level=e,skill_level=g})
end
table.sort(b,function(a,b)
if a.require_level~=b.require_level then
return a.require_level>b.require_level
end
end
)
return b
end
function getAllGiftData(a)
local b={}
for c,d in ipairs(a.dbItem.all_attri_ids)do
if d[2]>0 then
table.insert(b,{type=1,gift_id=d[2],level=c})
end
end
table.sort(b,function(a,b)
if a.level~=b.level then
return a.level<b.level
end
end
)
return b
end
_B(_M,"_calculateAttr",2,"_calculateAttrBase",6770,"_calculateGiftAttr",6328)
function _setCalculateFlag(a)
g.mainData.jobData:setCalculateFlag()
if(a.formationPos)then
local b=g.mainData.heroFormationData:getJobSkillInfo(a.formationPos)
b:setCalculateFlag()
g.mainData.heroFormationData:calculateArmAttrGiftAddAll()
end
end
_B(_M,"_calculateShowAttr",7373)
function checkCanActivate(a)
local b=a.dbItem.fragments_id
local c=a.dbItem.combined_requirements
local d=g.mainData.bagData:getNumByTempId(b)
return d>=c
end
function checkReinforceRedPoint(a)
if a.isActivate then
if a:isJobSkillCanLevelUp()then
return true
end
return false
else
return false
end
end
function checkRedPoint(a)
if a.isActivate then
if a:isJobSkillCanLevelUp()then
return true
end
return false
else
return a:checkCanActivate()
end
end
function reborn(a)a.reinforce_level=1 end
function isJobSkillCanLevelUp(a,b)
local c=a.reinforce_level
if(c>=a:getReinforceMax())then
if b then
g.alertSuspend:showAlert(lang("ui_1343"))
end
return false
end
local d=a:getLevelUpLimit(a.reinforce_level+1)
if not(g.mainData.jobData.jobLevel>d or g.mainData.jobData:checkSubLevel(d))then
if b then
g.alertSuspend:showAlert(lang("translate_2801"))
end
return false
end
local e=a.reinforce_level
local f,h=a.dbItem["cost_id"][1][1],a.dbItem["cost_id"][1][2]
f=a.dbItem["cost_id"][e]and a.dbItem["cost_id"][e][1]or f
h=a.dbItem["cost_id"][e]and a.dbItem["cost_id"][e][2]or h
local i,j=a.dbItem["cost_num"][e][1],a.dbItem["cost_num"][e][2]
local k=g.mainData.bagData:getNumByTempId(f)
if k<i then
if b then
g.alertSuspend:showAlert(lang("arm_advance_less_items"))
end
return false
end
if h>0 and g.mainData.bagData:getNumByTempId(h)<j then
if b then
g.alertSuspend:showAlert(lang("arm_advance_less_items"))
end
return false
end
return true
end end)
_R("game/modules/job/JobSkillPanel",function(...) module(...,_SU"BasePanel",_PS)
JobProxy=_RM"job.JobProxy"
JobSkillInfoUIAdapter=_RM"job.component.JobSkillInfoUIAdapter"
JobSkillStrengthUIAdapter=_RM"job.component.JobSkillStrengthUIAdapter"
JobSkillGuideUIAdapter=_RM"job.component.JobSkillGuideUIAdapter"
JobSkillIconEffect=_RM"job.component.JobSkillIconEffect"
ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"
FormationTipUtil=_RM"heroFormation.FormationTipUtil"
UIEffectUtil=_RU"UIEffectUtil"
TabButtonList=_RU"TabButtonList"
CircularQueue=require("lib.CircularQueue")
FormationUtil=_RM"heroFormation.FormationUtil"
TYPE_DEFAULT=0
TYPE_FORMATION=1
PAGE_INFO=1
PAGE_STRENGTH=2
PAGE_GUIDE=3
page=nil
currentAdapterClass=nil
adapterInsMap=nil
adapterMap={}
adapterMap[PAGE_INFO]=JobSkillInfoUIAdapter
adapterMap[PAGE_STRENGTH]=JobSkillStrengthUIAdapter
adapterMap[PAGE_GUIDE]=JobSkillGuideUIAdapter
resourcesUIMap={}
resourcesUIMap[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_STRENGTH]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
resourcesUIMap[PAGE_GUIDE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER,g.priceTypeConst.GOLD}
function clear(a)
a._is_play_effect=nil
if not tolua.isnull(a.jobSkillBg)then
a.jobSkillBg:dispose()
a.jobSkillBg:removeFromParentAndCleanup(true)
a.jobSkillBg=nil
end
a:removeNoter()
a:removeRes()
if(a._resourcesUI)then
a._resourcesUI:dispose()
a._resourcesUI=nil
end
a.currentAdapterClass=nil
a.uiAdapter=nil
for b,c in pairs(a.adapterInsMap)do
c:dispose()
end
a.adapterInsMap=nil
if a._effect_util then
a._effect_util:dispose()
a._effect_util=nil
end
a.proxy=nil
end
function ctor(a,b,c)
super.ctor(a,b,c)
a._resourcesUI=nil
a.adapterInsMap={}
a.page=1
c=type(c)=="table"and c or{}
a.item=c["item"]
a.type=c["type"]or TYPE_DEFAULT
a.is_other_view=c["is_other_view"]or false
a:initQueue(c["itemList"])
a.proxy=JobProxy:ins()
a.proxy:checkDataAvialable(function()a:dataReady()end)
end
_B(_M,"dataReady",3664,"addResourceUI",4650)
function addNoter(a)
regNotification(g.noteConst.HERO_REMOVE_JOB_SKILL_OK,a.close,a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.bagUpdate,a)
end
function removeNoter(a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.HERO_REMOVE_JOB_SKILL_OK,a)
end
function loadRes(a)
g.assetManager:loadRes("common/wujiangshengji_shengji_down")
g.assetManager:loadRes("common/wujiangshengji_shengji_up")
end
function removeRes(a)
g.assetManager:removeRes("common/wujiangshengji_shengji_down")
g.assetManager:removeRes("common/wujiangshengji_shengji_up")
end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_JobUpgrade_jobskillmain")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_name=a.panel:getUIByName("Label_name")
a.panel_jobSkill=a.panel:getUIByName("Panel_halidom")
a.image_level_redpoint=a.panel:getUIByName("Image_level_redpoint")
a.bt_left=a.panel:getUIByName("Button_left")
a.bt_right=a.panel:getUIByName("Button_right")
a.button_change=a.panel:getUIByName("Button_switch")
a.button_takeOff=a.panel:getUIByName("Button_unequip")
a.lb_equipDes=a.panel:getUIByName("Label_equip")
a.bt_reborn=a.panel:getUIByName("Button_reset")
a.bt_reborn:setVisible(not a.is_other_view)
a._effect_util=ArmSucessEffectUtil:new()
a._effect_util:regPanel(a.panel)
if not a.queue then
a.bt_left:setVisible(false)
a.bt_right:setVisible(false)
end
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_left"]=g.soundConst.SOUND_CHANGE_PAGE_BTN
b["Button_right"]=g.soundConst.SOUND_CHANGE_PAGE_BTN
b["Button_switch"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_unequip"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_reset"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function createEventTable(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_left"]=function()a:leftHandler()end
b["Button_right"]=function()a:rightHandler()end
b["Button_switch"]=function()a:onButtonChange()end
b["Button_unequip"]=function()a:onButtonTakeOff()end
b["Button_reset"]=function()a:reborn()end
return b
end
function onButtonChange(a)
if(a.type==TYPE_FORMATION)then
local b=a.item:getHeroInfo()
if b then
local c,d=FormationUtil:getToFitJobSkill(a.item["formationPos"])
if(#c>0 or#d)then
local e={}
e["formationPos"]=a.item["formationPos"]
e["pos"]=1
e["bagItems"]=c
e["heroItems"]=d
g.moduleManager.open(g.panelNameConst.jobSkillSelectPanel,e)
a:closeHandler()
else
g.alertSuspend:showAlert(lang("translate_2662"))
end
end
end
end
function onButtonTakeOff(a)
if(a.type==TYPE_FORMATION)then
a.proxy:sendRemoveJobSkill(a.item)
end
end
function setItem(a)
if(a.type==TYPE_DEFAULT)then
a.button_change:setVisible(false)
a.button_takeOff:setVisible(false)
else
a.button_change:setVisible(true)
a.button_takeOff:setVisible(true)
end
a:update_name()
a:_addJobSkillBg()
a:updateRedPoint()
end
_B(_M,"updateChangeRedPoint",1214)
function update_name(a)
a.label_name:setText(a.item["dbItem"]["jobSkill_name"])
local b=ccc3(g.qualityColourConst.getColourByQualityId(a.item["dbItem"]["quality"]))
a.label_name:setColor(b)
local c=a.item:getHeroInfo()
local d=nil
if(c)then
d=string.format(lang("hero_spirit_13"),c:getName())
else
d=" "
end
a.lb_equipDes:setText(d)
end
function _addJobSkillBg(a)
if not tolua.isnull(a.jobSkillBg)then
a.jobSkillBg:dispose()
a.jobSkillBg:removeFromParentAndCleanup(true)
a.jobSkillBg=nil
end
a.jobSkillBg=JobSkillIconEffect:new()
a.jobSkillBg:setDbInfo(a.item.dbItem,true)
a.panel_jobSkill:addChild(a.jobSkillBg)
end
_B(_M,"setPage",2913)
function initTabButtons(a,b)
local c=a.panel:getUIByName("Button_information")
local d=a.panel:getUIByName("Button_levelUp")
local e=a.panel:getUIByName("Button_huoqutujing")
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local f={c,d,btn3,e}
a.btnList=f
local g={}
g[c]=function()a:_tabBtnsHandler(1)end
g[d]=function()a:_tabBtnsHandler(2)end
g[e]=function()a:_tabBtnsHandler(3)end
a.tabButtons:setButtons(g)
a.tabButtons:setDefaultSelect(f[b])
a.tabButtons:setBtnList(f)
a:setTabBtnListVisible()
end
function _tabBtnsHandler(a,b)
a.page=b
a:showUIAdapter(b)
a:addResourceUI(b)
end
function setTabBtnListVisible(a)
a.tabButtons:resetBtnVisible()
local b={}
if(a.is_other_view)then
b[PAGE_STRENGTH]=true
b[PAGE_GUIDE]=true
end
if(not a.item.isActivate)then
b[PAGE_STRENGTH]=true
end
if(next(b))then
a.tabButtons:setBtnVisible(b)
end
end
_B(_M,"showUIAdapter",5126)
function getUIAdapter(a,b)
local c=a.adapterInsMap[b]
if(c==nil)then
local d=adapterMap[b]
c=d:new()
a.adapterInsMap[b]=c
a.panel:addChild(c.panel)
c:setItem(a.item)
c.jobSkillPanel=a
else
c:update(a.item)
end
c.panel:setVisible(true)
return c
end
_B(_M,"bagUpdate",188)
function updateRedPoint(a)
a.image_level_redpoint:setVisible(false)
if(not a.item.isActivate)then
return
end
local b=a.item:isJobSkillCanLevelUp()
a.image_level_redpoint:setVisible(b)
end
_B(_M,"closeHandler",1210,"initQueue",4117)
function leftHandler(a)
if a._is_play_effect then
return
end
if(a.queue)then
a.queue.currentItem=a.queue.currentItem["pre"]
a:touchChangeJobSkill()
end
end
function rightHandler(a)
if a._is_play_effect then
return
end
if(a.queue)then
a.queue.currentItem=a.queue.currentItem["next"]
a:touchChangeJobSkill()
end
end
function touchChangeJobSkill(a)
a.item=a.queue.currentItem["value"]
a:setItem()
if(a.currentAdapterPage==PAGE_STRENGTH or a.currentAdapterPage==PAGE_ADVANCE)and(not a.item.isActivate)then
a:showUIAdapter(PAGE_INFO)
a:addResourceUI(PAGE_INFO)
a.tabButtons:setDefaultSelect(a.btnList[1])
else
if(a.uiAdapter)then
a.uiAdapter:update(a.item)
end
end
a:setTabBtnListVisible()
end
_B(_M,"onLevelUp",2785)
function playLvUpEffect(a,b,c)
local d=function()
if a._effect_util then
local d=function()FormationTipUtil:showFcTip()end
local e=nil
if b>0 then
a._effect_util:playSucessEffect("shengji",b,c,d,nil,nil,e)
else
a._effect_util:playSucessEffect("shengji",b)
end
end
end
UIEffectUtil:playArmatureOnce("wujiangshengji_shengji_up",nil,ccp(0,-100),1,a.panel_jobSkill)
UIEffectUtil:playArmatureOnce("wujiangshengji_shengji_down",nil,ccp(0,-100),1,a.panel_jobSkill,-1,d)
end
_B(_M,"updateJobSkillAdvanceView",191)
function reborn(a)
if not a.item.isActivate then g.alertSuspend:showAlert(lang("translate_1740"))return end
if not(a.item.reinforce_level>1)then g.alertSuspend:showAlert(lang("translate_1741"))return end
if a.item:getHeroInfo()then g.alertSuspend:showAlert(lang("translate_2110"))return end
local b=a.proxy:getRebornReward(a.item)
local c=a.item.dbItem.jobskill_reset_price[1][1]
local d=a.item.dbItem.jobskill_reset_price[1][3]
local e=function()
local e=function()
a:setItem()
a:_tabBtnsHandler(a.page)
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,b)
end
if not g.spendManager:checkIsEnoughByInfo(c,d,true)then return end
a.proxy:reborn(a.item,e,b)
end
local f={hasMoney={type=c,price=d}}
g.moduleManager.open(g.panelNameConst.getJobSkillRewardTip,{b,e,f})
end
function getName(a)return g.panelNameConst.jobSkillPanel end end)
_R("game/modules/job/JobSkillSelectItem",function(...) module(...,_SU"BaseListViewCell",_PS)
JobSkillItemIcon=_RS"itemIcon.JobSkillItemIcon"
JobProxy=_RM"job.JobProxy"
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
formationPos=nil
pos=nil
function ctor(a,b)
super.ctor(a,b)
a.proxy=JobProxy:ins()
a:setSize(CCSize(457,160))
a:initLayout()
end
_B(_M,"initLayout",7461,"createEventTable",4196,"createTabSound",1319)
function onTouchIcon(a)
g.moduleManager.open(g.panelNameConst.jobSkillPanel,{item=a.item,["type"]=0,["is_other_view"]=true})
end
function addItemHandler(a)a.proxy:sendAddJobSkill(a.formationPos,a.item)end
_B(_M,"addProgressLevelStar",2)
function setData(a,b)
a.item=b
a.label_name:setText(b.dbItem.jobSkill_name)
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(b.dbItem.quality)))
a.label_level:setText(string.format("LV.%s",b["reinforce_level"]))
local c=b:getHeroInfo()
local d=nil
if(c)then
d=string.format(lang("hero_spirit_13"),c:getName())
else
d=" "
end
a.label_hero:setText(d)
if(a.item["formationPos"])then
a.button_equip:setTitleText(lang("hero_spirit_14"))
a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal.png")
else
a.button_equip:setTitleText(lang("hero_spirit_15"))
a.button_equip:loadTextureNormal(g.resPathConst.PublicSource.."button/public_button_normal_press.png")
end
a:addIcon()
a.label_skill_des:setText(a:getSkillDes())
end
_B(_M,"getSkillDes",1211)
function addIcon(a,b)
if(a._itemIcon)then
a._itemIcon:removeFromParentAndCleanup(true)
a._itemIcon=nil
end
local c=JobSkillItemIcon:new()
c:setItemInfo(a.item,100)
a._itemIcon=c
a.image_frame:addChild(c)
a:addProgressLevelStar()
end
_B(_M,"addAttr",3627,"createAttribute",6882,"createLabel",7671,"dispose",2,"createInstance",239) end)
_R("game/modules/job/JobSkillSelectPanel",function(...) module(...,_SU"BasePanel",_PS)
JobSkillSelectItem=_RM"job.JobSkillSelectItem"
ArmSelectTitleItem=_RM"arm.ArmSelectTitleItem"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
ListViewWithTitleLineAdapter=_RU"listViewAdapter.listViewWithTitleLineAdapter.ListViewWithTitleLineAdapter"
ListViewTitleDto=_RS"ListViewTitleDto"
cellClass=nil
cellHeight=nil
titleCellHeight=30
function ctor(a,b,c)
super.ctor(a,b,c)
a.formationPos=c["formationPos"]
a.pos=c["pos"]
a.bagItems=c["bagItems"]
a.heroItems=c["heroItems"]
a.cellClass=JobSkillSelectItem
a.cellHeight=160
a.heroInfo=g.mainData.heroFormationData:getHeroInfo(a.formationPos)
a:regNote()
a:initLayout()
a:setOutSideClose(true)
end
function regNote(a)regNotification(g.noteConst.HERO_ADD_JOB_SKILL_OK,a.close,a)end
function removeNote(a)removeNotification(g.noteConst.HERO_ADD_JOB_SKILL_OK,a)end
_B(_M,"initLayout",7425)
function cellCreater(a,b,c)
local d=a.listView:getCellByCellTypeFromPool("JobSkillSelectItem")
if d~=nil then
return d
end
d=a.cellClass:new()
d:setCellType("JobSkillSelectItem")
d.callback_close=function()a:close()end
d.formationPos=a.formationPos
d.pos=a.pos
return d
end
_B(_M,"getBagItems",3499)
function getItems(a)
local b={}
local c={}
local d={}
if(a.heroItems)then
for e,f in pairs(a.heroItems)do
table.insert(c,f)
end
end
if(a.bagItems)then
for g,h in pairs(a.bagItems)do
table.insert(d,h)
end
end
local i=function(a,b)
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.reinforce_level~=b.reinforce_level then
return a.reinforce_level>b.reinforce_level
end
if a.dbItem.id~=b.dbItem.id then
return a.dbItem.id>b.dbItem.id
end
end
table.sort(c,i)
table.sort(d,i)
local j=ListViewTitleDto:new()
j:setData(lang("hero_spirit_16"))
table.insert(b,j)
for k,l in ipairs(d)do
table.insert(b,l)
end
local m=ListViewTitleDto:new()
m:setData(lang("hero_spirit_17"))
table.insert(b,m)
for n,o in ipairs(c)do
table.insert(b,o)
end
return b
end
_B(_M,"createEventTable",2649,"createTabSound",1325,"onCheckBox",4773,"dispose",166)
function getName(a)return g.panelNameConst.jobSkillSelectPanel end end)
_R("game/modules/job/JobUpPanel",function(...) module(...,_SU"BasePanel",_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
TabButtonList=_RU"TabButtonList"
JobRankCell=_RM"job.component.JobRankCell"
JobLevelCell=_RM"job.component.JobLevelCell"
JobInfoCell=_RM"job.component.JobInfoCell"
JobProxy=_RM"job.JobProxy"
JobPreviewUIAdapter=_RM"job.component.JobPreviewUIAdapter"
BingFuAdvanceSlot=_RM"bingfu.ext.component.BingFuAdvanceSlot"
UIEffectUtil=_RU"UIEffectUtil"
function ctor(a,b,c)
super.ctor(a)
a.proxy=JobProxy:ins()
g.assetManager:loadRes("common/bingfuTX_tongyong_up_hong")
g.assetManager:loadRes("common/bingfuTX_tongyong_down_hong")
a:initLayout()
a._panel:addEvent(a:_createEventTab())
a:_initButtons()
local d=c
a:init(d)
a:update()
a:regNote()
a._panel:addTouchBeginSoundMap(a:_createTabSound())
end
function getName(a)return g.panelNameConst.jobUpPanel end
function regNote(a)
regNotification(g.noteConst.BAG_DATA_CHANGE,a.update,a)
regNotification(g.noteConst.JOB_UPGRADE_OK,a.update,a)
end
function removeNote(a)
removeNotification(g.noteConst.BAG_DATA_CHANGE,a)
removeNotification(g.noteConst.JOB_UPGRADE_OK,a)
end
function dispose(a)
a:removeNote()
a._listViewAdapterRank:dispose()
a._listViewAdapterRank=nil
a._listViewAdapter:dispose()
a._listViewAdapter=nil
a._listViewAdapterInfo:dispose()
a._listViewAdapterInfo=nil
g.assetManager:removeRes("common/bingfuTX_tongyong_up_hong")
g.assetManager:removeRes("common/bingfuTX_tongyong_down_hong")
a._panel:removeFromParentAndCleanup(true)
a.proxy=nil
super.dispose(a)
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_JobUpgrade_upgradein")
a:addWidget(a._panel)
a._listViewRank=a._panel:getUIByName("ListView_10")
a._listView=a._panel:getUIByName("ListView_detail")
a._panelInfo=a._panel:getUIByName("Panel_info")
a._listViewInfo=a._panel:getUIByName("ListView_info")
a._btnInfo=a._panel:getUIByName("Button_information")
a._btnLevelUp=a._panel:getUIByName("Button_levelUp")
a._labelPrev=a._panel:getUIByName("Label_previous")
a._labelNext=a._panel:getUIByName("Label_next")
a._btnPrev=a._panel:getUIByName("Button_previous")
a._btnNext=a._panel:getUIByName("Button_next")
a._red=a._panel:getUIByName("Image_level_redpoint")
a._panelEffect1=a._panel:getUIByName("Panel_effect1")
a._panelEffect2=a._panel:getUIByName("Panel_effect2")
a.effect1=UIEffectUtil:playArmature("bingfuTX_tongyong_up_hong",nil,ccp(0,50),0,a._panelEffect1,0,nil,nil,0.7)
a.effect2=UIEffectUtil:playArmature("bingfuTX_tongyong_down_hong",nil,ccp(0,50),0,a._panelEffect2,0,nil,nil,0.7)
a.lb_name1=a._panel:getUIByName("Label_frameelements1_name")
a.lb_name2=a._panel:getUIByName("Label_frameelements2_name")
a.lb_num1=a._panel:getUIByName("Label_frameelements1_num")
a.lb_num2=a._panel:getUIByName("Label_frameelements2_num")
g.util.addLabelStrokeHex(a.lb_name1,"000000",1)
g.util.addLabelStrokeHex(a.lb_name2,"000000",1)
g.util.addLabelStrokeHex(a.lb_num1,"000000",1)
g.util.addLabelStrokeHex(a.lb_num2,"000000",1)
a.panelPreview=a._panel:getUIByName("Panel_overview1")
a.panelPreviewOut=a._panel:getUIByName("Panel_8")
a.panelPreview:addChild(JobPreviewUIAdapter:new().panel)
a.panelPreviewOut:setVisible(false)
a._listViewAdapterRank=ListViewWithBaseCellAdapter:new()
a._listViewAdapterRank:regUI(a._listViewRank,JobRankCell,260,150,1,160,0)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a._listView,JobLevelCell,280,0,1,160,0)
a._listViewAdapterInfo=ListViewWithBaseCellAdapter:new()
a._listViewAdapterInfo:regUI(a._listViewInfo,JobInfoCell,41,9,2,330,30)
a._listViewAdapterInfo:regCellSelectedCallBack(a._onCellSelected,a)
a:initSlot()
end
function init(a,b)
local c=g.mainData.jobData.jobName
a.selectedRank=g.databaseManager.jobListReader:getRowById(c).jobtier
a.index=b
a.tabButtons:setDefaultSelect(a.btnIndex[b])
a.onBtnIndex[b](a)
end
function _initButtons(a)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local b={[a._btnInfo]=5,[a._btnLevelUp]=5}
a.tabButtons:setTouchBeginSoundMap(b)
local c={}
c[a._btnInfo]=function()a:_onBtnInfo()end
c[a._btnLevelUp]=function()a:_onBtnLevelUp()end
a.tabButtons:setButtons(c)
a.tabButtons:setDefaultSelect(a._btnInfo)
a.btnIndex={a._btnInfo,a._btnLevelUp}
a.onBtnIndex={a._onBtnInfo,a._onBtnLevelUp}
end
function _onCellSelected(a,b)
local c=a._listViewAdapterInfo._datas[b.index]
if c.record.id>g.mainData.jobData.jobLevel then
return
end
if b.index==a._chosenId then
return
end
AudioEngine.playEffectByID(2)
if a._chosenId and a._chosenId>0 then
local d=a._listViewAdapterInfo._datas[a._chosenId]
d.id=c.record.id
if a._listViewAdapterInfo:getCellByIndex(a._chosenId)then
a._listViewAdapterInfo:getCellByIndex(a._chosenId):setChosen(false)
end
end
a._chosenId=b.index
c.id=c.record.id
a._listViewAdapterInfo:getCellByIndex(b.index):setChosen(true)
a.newName=c.id
end
function _onBtnInfo(a)
a.index=1
a._panelInfo:setVisible(true)
a._listView:setVisible(false)
a:showSlot(false)
end
function _onBtnLevelUp(a)
a.index=2
a._panelInfo:setVisible(false)
a._listView:setVisible(true)
a:showSlot(true)
end
function _createEventTab(a)
local b={}
b["Button_back"]=function()a:close()end
b["Button_save"]=function()
if a.newName and a.newName~=g.mainData.jobData.jobName then
a.proxy:saveName(a.newName,function()
a:update()
end)
end
end
b["Image_frameelements1"]=function()a:onTouchSlot1()end
b["Image_frameelements2"]=function()a:onTouchSlot2()end
b["Panel_8"]=function()a.panelPreviewOut:setVisible(false)end
b["Button_overview"]=function()a.panelPreviewOut:setVisible(true)end
b["Button_previous"]=function()
local b=g.databaseManager.jobListReader:getAllJobRanks()[1]
if a.selectedRank<b then
a.selectedRank=a.selectedRank+1
a._chosenId=nil
a.newName=nil
a:update()
end
end
b["Button_next"]=function()
local b=g.databaseManager.jobListReader:getAllJobRanks()
if a.selectedRank>b[#b]then
a.selectedRank=a.selectedRank-1
a._chosenId=nil
a.newName=nil
a:update()
end
end
return b
end
function _createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
b["Button_save"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_frameelements1"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_frameelements2"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Panel_8"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_overview"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_previous"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_next"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end
function update(a)
local b=g.mainData.jobData.jobLevel
local c=g.mainData.jobData.jobName
local d=g.databaseManager.jobListReader:getAllRecordsByRank(a.selectedRank)
local e={}
for f,h in ipairs(d)do
table.insert(e,{record=h,available=b>=h.id,id=c})
end
a._listViewAdapterInfo:resetData(e)
if g.databaseManager.jobListReader:getRowById(g.mainData.jobData.jobName).jobtier==a.selectedRank then
a._chosenId=g.databaseManager.jobListReader:getLevelById(g.mainData.jobData.jobName)
local i=math.ceil(a._chosenId/2)
local j=math.ceil(#d/2)
local k=(i-1)*50/(j*50-9-157)*100
a._listViewAdapterInfo:jumpToPercent(k>100 and 100 or k)
end
local l=g.databaseManager.jobListReader:getRowById(b)
local m=l.jobtier
local n=g.databaseManager.jobListReader:getAllJobRanks()
local o=m+1<=n[1]and m+1 or nil
local p=m-1>=n[#n]and m-1 or nil
a._listViewAdapterRank:resetData({{rank=o},{rank=m},{rank=p}})
if l.EffectChange==1 then
a.effect1:setVisible(true)
a.effect2:setVisible(true)
else
a.effect1:setVisible(false)
a.effect2:setVisible(false)
end
local q=g.databaseManager.jobListReader:getAllRecordsByRank(m)
local r={}
local s=g.databaseManager.jobListReader:getLevelById(b)
for t,u in ipairs(q)do
local v={record=u,max=#q,index=s}
table.insert(r,v)
end
m=a.selectedRank
o=m+1<=n[1]and m+1 or nil
p=m-1>=n[#n]and m-1 or nil
if o then
a._labelPrev:setText(lang("number_"..o)..lang("translate_2805"))
a._btnPrev:setVisible(true)
else
a._labelPrev:setText("")
a._btnPrev:setVisible(false)
end
if p then
a._labelNext:setText(lang("number_"..p)..lang("translate_2805"))
a._btnNext:setVisible(true)
else
a._labelNext:setText("")
a._btnNext:setVisible(false)
end
a._listViewAdapter:resetData(r)
local w=s
if g.mainData.jobData:checkSubLevel()then w=s+1 end
local x=(w-1)*280/(#q*280-1136)*100
a._listViewAdapter:jumpToPercent(x>100 and 100 or x)
a._red:setVisible(a.proxy:isCanUpJob())
a:updateSlot()
a:showSlot(a.index==2)
end
_B(_M,"onTouchSlot1",2928,"onTouchSlot2",2929)
function initSlot(a)
local b=BingFuAdvanceSlot:new()
local c=a._panel:getUIByName("Image_frameelements1")
a.frame_1=c
b:regUi(c)
a["slot_1"]=b
local d=BingFuAdvanceSlot:new()
local e=a._panel:getUIByName("Image_frameelements2")
a.frame_2=e
d:regUi(e)
a["slot_2"]=d
end
function showSlot(a,b)
if a.isMax then b=false end
a.frame_1:setVisible(b)
a.frame_2:setVisible(a.item_id_2 and b)
a.lb_name1:setVisible(b)
a.lb_name2:setVisible(a.item_id_2 and b)
a.lb_num1:setVisible(b)
a.lb_num2:setVisible(a.item_id_2 and b)
end
function updateSlot(a)
local b=g.mainData.jobData.jobLevel
local c=g.databaseManager.jobListReader:getAllIds()
if b>#c or g.mainData.jobData:checkSubLevel(#c)then
a.isMax=true
a:showSlot(false)
return
end
local d=g.databaseManager.jobListReader:getRowById(b)
if g.mainData.jobData:checkSubLevel()then
d=g.databaseManager.jobListReader:getRowById(b+1)
end
local e=d.cost[1]
if e then
a.item_id_1=e[2]
local f=e[3]
a["slot_1"]:addContent(a.item_id_1)
a.lb_name1:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_1))
a.lb_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_1))))
local h=g.mainData.bagData:getNumByTempId(a.item_id_1)
a.lb_num1:setText(string.format("%s/%s",h,f))
local i=h<f
a["slot_1"]:setIconOpacity(i)
if(i)then
a.lb_num1:setColor(ccc3(0xdc,0x37,0x37))
else
a.lb_num1:setColor(ccc3(0xce,0xba,0xad))
end
end
local j=d.cost[2]
if j then
a.item_id_2=j[2]
local k=j[3]
a["slot_2"]:addContent(a.item_id_2)
a.lb_name2:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_2))
a.lb_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_2))))
local l=g.mainData.bagData:getNumByTempId(a.item_id_2)
a.lb_num2:setText(string.format("%s/%s",l,k))
local m=l<k
a["slot_2"]:setIconOpacity(m)
if(m)then
a.lb_num2:setColor(ccc3(0xdc,0x37,0x37))
else
a.lb_num2:setColor(ccc3(0xce,0xba,0xad))
end
else
a.item_id_2=nil
end
end end)
_R("game/modules/job/bag/BagJobSkillCell",function(...) module(...,_SU"BaseListViewCell",_PS)
JobSkillItemIcon=_RS"itemIcon.JobSkillItemIcon"
JobProxy=_RM"job.JobProxy"
_data=nil
function ctor(a)
super.ctor(a)
a.proxy=JobProxy:ins()
a.panel=g.baseJsonUI:new("UI_JobUpgrade_jobskillcell")
a.img_icon=a.panel:getUIByName("Image_icon")
a.img_icon:setTouchEnabled(true)
a.lb_name=a.panel:getUIByName("Label_name")
a.lb_des=a.panel:getUIByName("Label_des")
a.bt_go=a.panel:getUIByName("Button_go")
a.red=a.panel:getUIByName("Image_reddot")
a.bt_go:enableTitleStroke(ccc3(0x82,0x24,0x0f),1,true)
g.util.addLabelStroke(a.lb_name,ccc3(0,0,0))
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.panel:addEvent(a:createTabEvent())
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a.jobSkillId=b.dbItem.id
a.jobSkill=b
a.lb_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.jobSkill.dbItem.quality)))
local d=a.jobSkill.dbItem.jobSkill_name
if a.jobSkill.isActivate and a.jobSkill.reinforce_level>1 then
d=string.format("%s Lv%s",d,a.jobSkill.reinforce_level)
end
a.lb_name:setText(d)
a:addItemIcon()
a:updateDes()
end
function updateDes(a)
if a.jobSkill.isActivate then
a.lb_des:setText(a.jobSkill.dbItem.des)
a.lb_des:setFontSize(18)
a.bt_go:setTitleText(lang("ui_177"))
a.state=3
a.red:setVisible(a.jobSkill:isJobSkillCanLevelUp())
g.util:shader(a.itemIcon,0,true)
else
g.util:shader(a.itemIcon,1,true)
local b=lang("translate_2803")
local c=a.jobSkill.dbItem.combined_requirements
local d=g.mainData.bagData:getNumByTempId(a.jobSkill.dbItem.fragments_id)
b=b..d.."/"..c
a.lb_des:setText(b)
a.lb_des:setFontSize(22)
if d>=c then
a.bt_go:setTitleText(lang("ui_218"))
a.state=2
a.red:setVisible(true)
else
a.bt_go:setTitleText(lang("ui_203"))
a.state=1
a.red:setVisible(false)
end
end
end
function addItemIcon(a,b)
if a.itemIcon then
a.itemIcon:removeFromParentAndCleanup(true)
a.itemIcon=nil
end
a.itemIcon=JobSkillItemIcon:new()
a.itemIcon:setTempId(a.jobSkillId,100)
a.img_icon:addChild(a.itemIcon)
end
function createTabEvent(a)
local b={}
b["Button_go"]=function()a:selected()end
b["Image_icon"]=function()a:onIcon()end
return b
end
function createTabSound(a)
local b={}
b["Button_go"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_icon"]=58
return b
end
function selected(a)
if a.state==1 then
g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=a.jobSkill.dbItem.fragments_id})
elseif a.state==2 then
a.proxy:activate(a._data,function()
g.moduleManager.open(g.panelNameConst.gainJobSkillShowPanel,{id=a.jobSkill.dbItem.id,call_back=function()
a:updateDes()
end})
end)
elseif a.state==3 then
g.moduleManager.open(g.panelNameConst.jobSkillPanel,{item=a.jobSkill,type=0})
end
end
function onIcon(a)
if a.state==1 then
g.moduleManager.open(g.panelNameConst.jobSkillPanel,{item=a.jobSkill,type=0,is_other_view=true})
elseif a.state==2 then
g.moduleManager.open(g.panelNameConst.jobSkillPanel,{item=a.jobSkill,type=0,is_other_view=true})
elseif a.state==3 then
g.moduleManager.open(g.panelNameConst.jobSkillPanel,{item=a.jobSkill,type=0})
end
end
_B(_M,"setSelected",2,"cancelSelected",2) end)
_R("game/modules/job/bag/BagJobSkillPanel",function(...) module(...,_SM"bag.BaseBagPanel",_PS)
BagJobSkillProxy=_RM"job.bag.BagJobSkillProxy"
BagJobSkillCell=_RM"job.bag.BagJobSkillCell"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=BagJobSkillProxy:ins()
a._index=c and c.index or 1
a:initLayout()
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
_B(_M,"dispose",224)
function getName(a)return g.panelNameConst.bagJobSkillPanel end
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_JobUpgrade_jobskillrecycle")
a.listview=a.panel:getUIByName("ListView_show")
a.btnJobSkillFragment=a.panel:getUIByName("Button_halidom_fragment")
a:addWidget(a.panel)
a:setBlackBg()
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a:panelReady()
end
_B(_M,"createTabEvent",2599,"createTabSound",1920)
function initListView(a)
a._listViewAdapter=ListViewWithBaseCellAdapter:new()
a._listViewAdapter:regUI(a.listview,BagJobSkillCell,135,5,BagConsts.ROW_HAS_NUM,460,8)
end
function initBtnInfo(a)
a.btnJobSkillFragment:setTitleText(lang("translate_2802"))
a.btnJobSkillFragment:setTag(BagConsts.BUTTONJOBSKILLFRAGMENT)
a.tabButtons=TabButtonList:new()
a.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
a.tabButtons:setAllDefaultSound()
local b={}
b[a.btnJobSkillFragment]=function()a:onBtnCallback()end
a.tabButtons:setButtons(b)
a.tabButtons:setDefaultSelect(a.btnJobSkillFragment)
end
_B(_M,"onBtnCallback",1869,"update_Items",1063) end)
_R("game/modules/job/bag/BagJobSkillProxy",function(...) module(...,_SM"bag.BaseBagProxy",_PS)_ins=nil
_B(_M,"ins",951,"ctor",223,"getItemTbByBagType",4567)
function sortBingFuFragmentBagData(a,b)
table.sort(b,function(a,b)
if a.isActivate~=b.isActivate then
return a.isActivate
end
if not a.isActivate and not b.isActivate and
(g.mainData.bagData:getNumByTempId(a.dbItem.fragments_id)>=a.dbItem.combined_requirements)~=
(g.mainData.bagData:getNumByTempId(b.dbItem.fragments_id)>=b.dbItem.combined_requirements)then
return g.mainData.bagData:getNumByTempId(a.dbItem.fragments_id)>=a.dbItem.combined_requirements
end
if a.dbItem.quality~=b.dbItem.quality then
return a.dbItem.quality>b.dbItem.quality
end
if a.fragments_id~=b.fragments_id then
return a.fragments_id<b.fragments_id
end
end
)
end end)
_R("game/modules/job/component/JobAttrDetailCell",function(...) module(...,_SU"BaseUI",_PS)_labelHeight=24 _titleHeight=40
_B(_M,"createInstance",199,"ctor",1013,"init",3888,"setData",7661,"createLabel",7731) end)
_R("game/modules/job/component/JobIconEffect",function(...) module(...,_SU"BaseUI",_PS)UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"createInstance",199,"ctor",1532)
function setDbInfo(a,b,c)
if b["effect_down"]then
a:addEffectDown(b["effect_down"])
end
if b["spine_id"]then
a.icon=g.spineSpriteManager:getLihuiSprite(b["spine_id"])
a:setSize(a.icon:getContentSize())
else
a.icon=ImageView:create()
a.icon:loadTexture(string.format("%sjobrelevant/%s.png",g.resPathConst.UiSource,b["big_pic"]))
a:setSize(a.icon:getSize())
end
a:addChild(a.icon)
if b["effect_up"]then
a:addEffectUp(b["effect_up"])
end
if b["spine_other"]then
local d=b["spine_other"]
a.spine_other=g.spineSpriteManager:getEffectSprite(d,d)
a:addChild(a.spine_other)
a.spine_other:playAnimation(d,true)
end
a.info=b
end
_B(_M,"isActivate",7166,"isNotActivate",6658,"setScaleIcon",5392,"setOffect",7507,"playFloat",7295,"addEffectDown",5432,"addEffectUp",5433,"dispose",6642) end)
_R("game/modules/job/component/JobInfoCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1015)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_JobUpgrade_information_cell")
a:addChild(a._panel)
a:setSize(a._panel:getSize())
a._panel:setTouchEnabled(false)
a._labelName=a._panel:getUIByName("Label_1")
a._imgGrey=a._panel:getUIByName("Image_2")
a._imgSelect=a._panel:getUIByName("Image_outliner")
a._imgEquip=a._panel:getUIByName("Image_equip")
a._imgSelect:setVisible(false)
a._imgGrey:setVisible(false)
a._imgEquip:setVisible(false)
end
function setData(a,b,c)
super.setData(a,b,c)
a.data.index=c
local d=b.record.jobname
a._labelName:setText(d)
a.data=b
if b.id==b.record.id then
a._imgSelect:setVisible(true)
a._imgGrey:setVisible(false)
elseif b.available then
a._imgSelect:setVisible(false)
a._imgGrey:setVisible(false)
else
a._imgSelect:setVisible(false)
a._imgGrey:setVisible(true)
end
a._imgEquip:setVisible(b.record.id==g.mainData.jobData.jobName)
end
function setChosen(a,b)
if b then
a._imgSelect:setVisible(true)
a._imgGrey:setVisible(false)
elseif a.data.available then
a._imgSelect:setVisible(false)
a._imgGrey:setVisible(false)
else
a._imgSelect:setVisible(false)
a._imgGrey:setVisible(true)
end
end end)
_R("game/modules/job/component/JobLeftCell",function(...) module(...,_SU"BaseListViewCell",_PS)
ColorMap={
[g.itemQualityConst.ITEN_QUALITY_WHITE]="gameImage/frame/frame_1.png",
[g.itemQualityConst.ITEN_QUALITY_GREEN]="gameImage/frame/frame_2.png",
[g.itemQualityConst.ITEN_QUALITY_BLUE]="gameImage/frame/frame_3.png",
[g.itemQualityConst.ITEN_QUALITY_PURPLE]="gameImage/frame/frame_4.png",
[g.itemQualityConst.ITEN_QUALITY_ORANGE]="gameImage/frame/frame_5.png",
[g.itemQualityConst.ITEN_QUALITY_RED]="gameImage/frame/frame_6.png",
[g.itemQualityConst.ITEN_QUALITY_GOLD]="gameImage/frame/frame_7.png"
}
_data=nil
function ctor(a)
super.ctor(a)
a.panel=g.baseJsonUI:new("UI_JobUpgrade_listcell")
a.img_choose=a.panel:getUIByName("Image_current")
a.img_slot=a.panel:getUIByName("Image_select")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.img_choose:setVisible(false)
end
_B(_M,"createTabEvent",533)
function createTabSound(a)
local b={}
b["Image_select"]=g.soundConst.SOUND_CHAT_SEND_BTN
return b
end
function setData(a,b,c)
super.setData(a,b,c)
a._data=b
a:setStatus()
end
function setStatus(a,b)
local c=g.mainData.jobData.jobLevel
local d=g.databaseManager.jobListReader:getRowById(c).jobtier
local e=g.resPathConst.UiSource..string.format("jobrelevant/jobgrademark%s.png",a._data.record.jobtier)
a.img_slot:loadTexture(e)
a:setSelected(d==a._data.record.jobtier)
end
_B(_M,"checkRedPoint",651)
function setSelected(a,b)a.img_choose:setVisible(b)end
_B(_M,"dispose",954) end)
_R("game/modules/job/component/JobLevelCell",function(...) module(...,_SU"BaseListViewCell",_PS)
JobProxy=_RM"job.JobProxy"
function ctor(a)
super.ctor(a)
a.proxy=JobProxy:ins()
a:initLayout()
end
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_JobUpgrade_levelDisplay")
a:addChild(a._panel)
a._arrow=a._panel:getUIByName("Image_arrow")
a.labelName=a._panel:getUIByName("Label_2")
a.labelDes=a._panel:getUIByName("Label_4")
a.imgDone=a._panel:getUIByName("Image_done")
a.btn_upgrade=a._panel:getUIByName("Button_upgrade")
a.btn_upgrade:enableTitleStroke(ccc3(0x39,0x0e,0x01),2,true)
a.btn_advance=a._panel:getUIByName("Button_advance")
a.btn_advance:enableTitleStroke(ccc3(0x39,0x0e,0x01),2,true)
a._panel:addEvent(a:_createEventTab())
a._panel:addTouchBeginSoundMap(a:_createTabSound())
end
function setData(a,b,c)
super.setData(a,b,c)
a._arrow:setVisible(true)
if c==b.max then
a._arrow:setVisible(false)
end
a.isPreview=b.isPreview
local d=b.record.id
local e=b.record.jobname
if a.isPreview then
elseif d==g.mainData.jobData.jobLevel then
e=string.format("%s (%s/%s)",e,g.mainData.jobData.jobSubLevel,b.record.level)
elseif d>g.mainData.jobData.jobLevel then
e=string.format("%s (%s/%s)",e,0,b.record.level)
else
e=string.format("%s (%s/%s)",e,b.record.level,b.record.level)
end
a.labelName:setText(e)
if a.isPreview then
a.btn_upgrade:setVisible(false)
a.imgDone:setVisible(false)
a.btn_advance:setVisible(false)
else
if d==g.mainData.jobData.jobLevel and not g.mainData.jobData:checkSubLevel(d)or g.mainData.jobData:checkSubLevel(d-1)then
a.btn_upgrade:setVisible(true)
else
a.btn_upgrade:setVisible(false)
end
if c==b.max then
a.imgDone:setVisible(false)
elseif d<g.mainData.jobData.jobLevel or g.mainData.jobData:checkSubLevel(d)then
a.imgDone:setVisible(true)
else
a.imgDone:setVisible(false)
end
if c==b.max and g.mainData.jobData:checkSubLevel(d)then
a.btn_advance:setVisible(true)
else
a.btn_advance:setVisible(false)
end
end
local f=""
if a.isPreview then
local h=b.record.givenattr
local i=b.record.level
for j,k in ipairs(h)do
local l=g.databaseManager.affixReader:getRowById(k[1])["display_name"]..":"
local m=g.databaseManager.affixReader:getShowValue(k[1],k[2]*i)
f=f..l..m.."\n"
end
if b.record.gift_des1 then
f=f..b.record.gift_des1 .."\n"
end
if b.record.HalidomEffect then
f=f..g.databaseManager.halidomSystemGiftReader:getRowById(b.record.HalidomEffect).des
end
else
local n=b.record.givenattr
if d<g.mainData.jobData.jobLevel or g.mainData.jobData:checkSubLevel(d)then
local o=b.record.level
for p,q in ipairs(n)do
local r=g.databaseManager.affixReader:getRowById(q[1])["display_name"]..":"
local s=g.databaseManager.affixReader:getShowValue(q[1],q[2]*o)
f=f..r..s.."\n"
end
if b.record.gift_des1 then
f=f..b.record.gift_des1 .."\n"
end
if b.record.HalidomEffect then
f=f..g.databaseManager.halidomSystemGiftReader:getRowById(b.record.HalidomEffect).des
end
else
local t=1
if d==g.mainData.jobData.jobLevel then
t=g.mainData.jobData.jobSubLevel
end
for u,v in ipairs(n)do
local w=g.databaseManager.affixReader:getRowById(v[1])["display_name"]..":"
local x=g.databaseManager.affixReader:getShowValue(v[1],v[2]*t)
f=f..w..x.."\n"
end
end
end
a.labelDes:setText(f)
end
function _createEventTab(a)
local b={}
b["Button_upgrade"]=function()
a.proxy:upJob()
end
b["Button_advance"]=function()
a.proxy:upJob()
end
return b
end
function _createTabSound(a)
local b={}
b["Button_upgrade"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_advance"]=g.soundConst.SOUND_UI_NORMAL_CLICK
return b
end end)
_R("game/modules/job/component/JobPreviewUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"dispose",4065,"ctor",129)
function _initLayout(a)
a.panel=g.baseJsonUI:new("UI_JobUpgrade_overview")
a.panel:addEvent(a:createTabEvent())
a.panel:addTouchBeginSoundMap(a:createTabSound())
end
function _update(a)
local b=g.databaseManager.jobListReader:getAllJobRanks()
local c={}
for d,e in ipairs(b)do
local f=g.databaseManager.jobListReader.jobFirstLevelPerRank[e]
local h=g.databaseManager.jobListReader:getRowById(f)
table.insert(c,{record=h,rank=e})
end
a._listViewLeftAdapter:resetData(c)
a:showInfo()
end
function createTabEvent(a)
local b={}
b["Button_back"]=function()a:close()end
for c,d in ipairs(g.databaseManager.jobListReader:getAllJobRanks())do
b["Button_grade"..d]=function()
a:onPreview(d)
end
end
return b
end
function createTabSound(a)
local b={}
b["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK
for c,d in ipairs(g.databaseManager.jobListReader:getAllJobRanks())do
b["Button_grade"..d]=g.soundConst.SOUND_UI_NORMAL_CLICK
end
return b
end
function onPreview(a,b)g.moduleManager.open(g.panelNameConst.jobPreviewRankPanel,b)end end)
_R("game/modules/job/component/JobRankCell",function(...) module(...,_SU"BaseListViewCell",_PS)
_B(_M,"ctor",1015)
function initLayout(a)
a._panel=g.baseJsonUI:new("UI_JobUpgrade_levelDisplay")
a:addChild(a._panel)
a._arrow=a._panel:getUIByName("Image_arrow")
a.img=a._panel:getUIByName("Image_10")
a.labelName=a._panel:getUIByName("Label_2")
a.labelName:setVisible(false)
a.labelDes=a._panel:getUIByName("Label_4")
a.labelDes:setVisible(false)
a.imgDone=a._panel:getUIByName("Image_done")
a.imgDone:setVisible(false)
a._panel:getUIByName("Button_upgrade"):setVisible(false)
a._panel:getUIByName("Button_advance"):setVisible(false)
end
function setData(a,b,c)
super.setData(a,b,c)
a._arrow:setVisible(false)
if c==2 then
a.img:setSize(CCSize(503,476))
a.img:setScale(0.7)
a.img:setPositionY(180)
a._arrow:setPosition(ccp(129,30))
a._arrow:setScale(1.2)
else
a.img:setSize(CCSize(503,476))
a.img:setScale(0.5)
a.img:setPositionY(140)
a._arrow:setPosition(ccp(129,30))
end
if not b.rank then
a:setVisible(false)
return
else
a:setVisible(true)
end
a._arrow:setVisible(true)
local d=g.resPathConst.UiSource..string.format("jobrelevant/jobgrade%s.png",b.rank)
a._arrow:loadTexture(d)
d=g.resPathConst.UiSource..string.format("jobrelevant/jobmark%s.png",b.rank)
a.img:loadTexture(d)
end end)
_R("game/modules/job/component/JobSkillGuideUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
HeroFragmentGuideCell=_RU"itemsTipsUI.soul.components.HeroFragmentGuideCell"
copyInfoDataController=_RM("copy.copyPanel.CopyInfoDataController"):ins()
LinkDto=_RS"link.LinkDto"
_data=nil
_B(_M,"ctor",2800,"initLayout",6053,"regNote",2,"removeNote",2,"onNote",2,"onCopyNumChange",36)
function setItem(a,b)
a._data=b["dbItem"]
if a._listViewAdapter then
local c=g.itemFactory:getRecord(b.dbItem.fragments_id)
a._listViewAdapter:resetData(a:checkStronghLink(c))
end
end
function setDbItem(a,b)
if a._listViewAdapter then
local c=g.itemFactory:getRecord(b.fragments_id)
a._listViewAdapter:resetData(a:checkStronghLink(c))
end
end
_B(_M,"update",706,"cellCreater",5082,"checkStronghLink",5623,"dispose",3801) end)
_R("game/modules/job/component/JobSkillIconEffect",function(...) module(...,_SU"BaseUI",_PS)UIEffectUtil=_RU"UIEffectUtil"
_B(_M,"createInstance",199,"ctor",1532)
function setDbInfo(a,b,c)
if b["effect_down"]then
a:addEffectDown(b["effect_down"])
end
if b["spine_id"]then
a.icon=g.spineSpriteManager:getLihuiSprite(b["spine_id"])
a:setSize(a.icon:getContentSize())
else
a.icon=ImageView:create()
a.icon:loadTexture(string.format("%s%s%s.png",g.resPathConst.Icon,b["small_pic"],c and"round"or""))
a:setSize(a.icon:getSize())
end
a:addChild(a.icon)
if b["effect_up"]then
a:addEffectUp(b["effect_up"])
end
if b["spine_other"]then
local d=b["spine_other"]
a.spine_other=g.spineSpriteManager:getEffectSprite(d,d)
a:addChild(a.spine_other)
a.spine_other:playAnimation(d,true)
end
a.info=b
end
function changeSize(a,b)
if not a.icon then return end
a.icon:ignoreContentAdaptWithSize(false)
a.icon:setSize(b)
a:setSize(b)
end
_B(_M,"isActivate",7166,"isNotActivate",6658,"setScaleIcon",5392,"setOffect",7507,"playFloat",7295,"addEffectDown",5432,"addEffectUp",5433,"dispose",6642) end)
_R("game/modules/job/component/JobSkillInfoUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
JobSkillItemGift=_RM"job.component.attr.JobSkillItemGift"
JobSkillDetailInfoCell=_RM"job.component.attr.JobSkillDetailInfoCell"
JobSkillInfoItemSkill=_RM"job.component.attr.JobSkillInfoItemSkill"
_B(_M,"ctor",152,"initLayout",3885)
function setItem(a,b)
a:removeItem()
a.item_skill=JobSkillInfoItemSkill:new()
a.item_skill:setItem(b)
a.listView:pushBackCustomItem(a.item_skill)
a.item_gift=JobSkillItemGift:new()
a.item_gift:setItem(b)
a.listView:pushBackCustomItem(a.item_gift)
a.jobSkillDetailInfo=JobSkillDetailInfoCell:new()
a.jobSkillDetailInfo:setItem(b)
a.listView:pushBackCustomItem(a.jobSkillDetailInfo)
end
_B(_M,"setDbItem",592,"update",1346,"removeItem",1305,"dispose",1402) end)
_R("game/modules/job/component/JobSkillStrengthUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
JobProxy=_RM"job.JobProxy"
BingFuAdvanceSlot=_RM"bingfu.ext.component.BingFuAdvanceSlot"
JobSkillInfoItemSkillItem=_RM"job.component.attr.JobSkillInfoItemSkillItem"
function ctor(a,b,c)
super.ctor(a,b,c)
a.proxy=JobProxy:ins()
a.proxy:checkDataAvialable(function()a:dataReady()end)
end
_B(_M,"dataReady",820,"dispose",2917,"regNote",1430,"removeNote",841)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_JobUpgrade_progrssskill")
a.label_level1=a.panel:getUIByName("Label_pos1")
a.label_level2=a.panel:getUIByName("Label_pos2")
a.panel_attrs=a.panel:getUIByName("Panel_10")
a.lb_name1=a.panel:getUIByName("Label_name1")
a.lb_name2=a.panel:getUIByName("Label_name2")
a.lb_num1=a.panel:getUIByName("Label_num1")
a.lb_num2=a.panel:getUIByName("Label_num2")
a.lb_full=a.panel:getUIByName("Label_full")
a.img_gift=a.panel:getUIByName("Image_giftUnlock")
a.img_gift2=a.panel:getUIByName("Image_giftUnlock2")
a.lb_cost=a.panel:getUIByName("Label_wasteValue")
a.lb_waste=a.panel:getUIByName("Label_waste")
a.img_silver=a.panel:getUIByName("Image_silver")
a.img_point=a.panel:getUIByName("Image_point")
a.lb_require=a.panel:getUIByName("Label_condition")
a.lb_next=a.panel:getUIByName("Label_4")
a.lb_name1:setText(" ")
a.lb_num1:setText(" ")
a.lb_name2:setText(" ")
a.lb_num2:setText(" ")
a.lb_waste:setText(lang("translate_825"))
g.util.addLabelStrokeHex(a.lb_waste,"5c3320")
g.util.addLabelStrokeHex(a.lb_cost,"5c3320")
a.bt_progress=a.panel:getUIByName("Button_progress")
a.panel_herogift=a.panel:getUIByName("Panel_herogift")
a.lb_herogift=a.panel:getUIByName("Label_herogift")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.giftItem=JobSkillInfoItemSkillItem:new()
a.panel_attrs:addChild(a.giftItem)
a:initSlot()
end
function initSlot(a)
local b=BingFuAdvanceSlot:new()
local c=a.panel:getUIByName("Image_frame1")
b:regUi(c)
a["slot_1"]=b
local d=BingFuAdvanceSlot:new()
local e=a.panel:getUIByName("Image_frame2")
d:regUi(e)
a["slot_2"]=d
end
function createEventTable(a)
local b={}
b["Button_progress"]=function()a:onButtonLevelUp()end
b["Image_frame1"]=function()a:onTouchSlot1()end
b["Image_frame2"]=function()a:onTouchSlot2()end
return b
end
_B(_M,"createTabSound",3607,"onTouchSlot1",2928,"onTouchSlot2",2929)
function onButtonLevelUp(a)
if a.item:isJobSkillCanLevelUp(true)==false then
return
end
local b=function()
a:updateValue()
end
a.proxy:reinforceJobSkill(a.item,b)
end
function updateSkill(a,b)
if not b then
local c=a.item:getNextProgressSkill(a.item.reinforce_level)
a.giftItem:setSkillId(c.gift_id,0,0,0)
a.giftItem:setColor(ccc3(0xff,0xf8,0xd0))
a.giftItem:setPosition(ccp(-30,-10))
else
local d=a.item:getNextProgressSkill(a.item.reinforce_level-1)
a.giftItem:setSkillId(d.gift_id,0,0,0)
a.giftItem:setColor(ccc3(0x2f,0xf1,0x35))
a.giftItem:setPosition(ccp(-30,-10))
end
end
_B(_M,"setItem",1243,"update",1243)
function updateCopper(a,b)
a.lb_cost:setText(b)
a.cost_copper=b
if(b==0)then
a.lb_cost:setVisible(false)
a.img_silver:setVisible(false)
else
a.lb_cost:setVisible(true)
a.img_silver:setVisible(true)
end
end
function updateValue(a)
a.record=a.item.dbItem
a.isLevelMax=a.item:isReinforceLimit()
if a.isLevelMax then
a:updateValue_max()
else
a:updateValue_normal()
end
a:updateGift()
end
function updateValue_normal(a)
a.lb_full:setVisible(a.isLevelMax)
a.lb_cost:setVisible(not a.isLevelMax)
a.img_silver:setVisible(not a.isLevelMax)
local b=a.item.reinforce_level+1
if b>=a.item:getReinforceMax()then
b=a.item:getReinforceMax()
end
local c=a.item.reinforce_level
a.item_id_1,a.item_id_2=a.record["cost_id"][c][1],a.record["cost_id"][c][2]
local d,e=a.record["cost_num"][c][1],a.record["cost_num"][c][2]
a["slot_1"]:addContent(a.item_id_1)
a["slot_1"]._ui:setVisible(true)
a.lb_num1:setVisible(true)
a.lb_name1:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_1))
a.lb_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_1))))
local f=g.mainData.bagData:getNumByTempId(a.item_id_1)
a.lb_num1:setText(string.format("%s/%s",f,d))
local h=f<d
a["slot_1"]:setIconOpacity(h)
if(h)then
a.lb_num1:setColor(ccc3(0xdc,0x37,0x37))
else
a.lb_num1:setColor(ccc3(0xce,0xba,0xad))
end
if(a.item_id_2>0 and e>0)then
a["slot_2"]._ui:setVisible(true)
a["slot_2"]:addContent(a.item_id_2)
a.lb_name2:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_2))
a.lb_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_2))))
local i=g.mainData.bagData:getNumByTempId(a.item_id_2)
a.lb_num2:setText(string.format("%s/%s",i,e))
local j=i<e
a.lb_num2:setVisible(true)
a["slot_2"]:setIconOpacity(j)
a["slot_2"]._ui:setVisible(true)
if(j)then
a.lb_num2:setColor(ccc3(0xdc,0x37,0x37))
else
a.lb_num2:setColor(ccc3(0xce,0xba,0xad))
end
else
a["slot_2"]._ui:setVisible(false)
a.lb_num2:setVisible(false)
a.lb_name2:setText("")
end
a.label_level1:setText(a.item.reinforce_level)
a.label_level2:setText(b)
a:updateCopper(0)
a.img_point:setVisible(true)
a.lb_next:setVisible(true)
a:updateSkill()
local k=a.item:getLevelUpLimit(a.item.reinforce_level+1)
if g.mainData.jobData.jobLevel>k or g.mainData.jobData:checkSubLevel(k)then
a.lb_require:setColor(ccc3(0x2f,0xf1,0x35))
a.lb_require:setText("")
a.bt_progress:setVisible(true)
else
a.lb_require:setColor(ccc3(0xff,0x1e,0x1e))
local l=g.databaseManager.jobListReader:getRowById(k)
a.lb_require:setText(string.format(lang("translate_2820"),lang("number_"..l.jobtier),l.jobname))
a.bt_progress:setVisible(false)
end
end
function updateValue_max(a)
local b=a.item.reinforce_level
if a.item:getReinforceMax()==b then
a.lb_num1:setVisible(false)
a.lb_num2:setVisible(false)
a["slot_1"]._ui:setVisible(false)
a["slot_2"]._ui:setVisible(false)
end
a.label_level1:setText(a.item.reinforce_level)
a.label_level2:setText("Max")
a.lb_name1:setText(" ")
a.lb_name2:setText(" ")
a.lb_full:setVisible(a.isLevelMax)
a:updateCopper(0)
a.img_point:setVisible(true)
a.lb_next:setVisible(false)
a:updateSkill(true)
a.lb_require:setText("")
a.bt_progress:setVisible(false)
end
function onBagChange(a)
local b=a.item.reinforce_level
if a.item:getReinforceMax()==a.item.reinforce_level then
a.lb_num1:setVisible(false)
a["slot_1"]._ui:setVisible(false)
a.lb_num2:setVisible(false)
a["slot_2"]._ui:setVisible(false)
return
end
a.item_id_1,a.item_id_2=a.record["cost_id"][b][1],a.record["cost_id"][b][2]
local c,d=a.record["cost_num"][b][1],a.record["cost_num"][b][2]
a["slot_1"]:addContent(a.item_id_1)
a.lb_name1:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_1))
a.lb_name1:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_1))))
local e=g.mainData.bagData:getNumByTempId(a.item_id_1)
a.lb_num1:setText(string.format("%s/%s",e,c))
local f=e<c
a["slot_1"]:setIconOpacity(f)
if(f)then
a.lb_num1:setColor(ccc3(0xdc,0x37,0x37))
else
a.lb_num1:setColor(ccc3(0xce,0xba,0xad))
end
if(a.item_id_2>0 and d>0)then
a["slot_2"]:addContent(a.item_id_2)
a.lb_name2:setText(g.priceIconFactory:getPriceNameByTypeAndID(4,a.item_id_2))
a.lb_name2:setColor(ccc3(g.qualityColourConst.getColourByQualityId(g.priceIconFactory:getPriceQualityByTypeAndID(4,a.item_id_2))))
a["slot_2"]._ui:setVisible(true)
local h=g.mainData.bagData:getNumByTempId(a.item_id_2)
a.lb_num2:setText(string.format("%s/%s",h,d))
local i=h<d
a.lb_num2:setVisible(true)
a["slot_2"]:setIconOpacity(i)
a["slot_2"]._ui:setVisible(true)
if(i)then
a.lb_num2:setColor(ccc3(0xdc,0x37,0x37))
else
a.lb_num2:setColor(ccc3(0xce,0xba,0xad))
end
else
a["slot_2"]._ui:setVisible(false)
a.lb_num2:setVisible(false)
a.lb_name2:setText("")
end
end
function updateGift(a)
if(a.label_giftName==nil)then
a.label_giftName=Label:create()
a.label_giftName:setFontSize(22)
a.label_giftName:setAnchorPoint(ccp(0,0))
a.label_giftName:setPosition(ccp(75,-12))
a.img_gift:addChild(a.label_giftName)
end
if(a.isLevelMax)then
a.label_giftName:setText(" ")
a.panel_herogift:setVisible(false)
return
end
local b=a.item.reinforce_level+1
local c=a.item:getNextProgressGift(a.item.reinforce_level)
local d=""
local e=""
if(c)then
local f
if c.type==1 then
f=g.databaseManager.herogiftReader:getRowById(c.gift_id)
a.img_gift:loadTexture("jsonUI/publicSource/word/public_word_tianfujiesuo.png")
a.img_gift2:loadTexture("jsonUI/publicSource/word/public_word_tianfujiesuo.png")
a.lb_herogift:setText(f["des"])
else
f=g.databaseManager.skillReader:getRowById(c.gift_id)
a.img_gift:loadTexture("jsonUI/publicSource/word/public_word_jinengjiesuo.png")
a.img_gift2:loadTexture("jsonUI/publicSource/word/public_word_jinengjiesuo.png")
a.lb_herogift:setText(f["short_des"])
end
a.label_giftName:setText(e)
a.panel_herogift:setVisible(true)
else
a.label_giftName:setText(" ")
a.panel_herogift:setVisible(false)
end
end end)
_R("game/modules/job/component/attr/JobHalidomSystemGift",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
function ctor(a)a:initLayout()end
function ctor(a)a:initLayout()end
_B(_M,"initLayout",4911,"setItem",696,"_getColor",4515,"_getGiftNum",193,"_creatLabelName",4894,"_creatLabelDes",6127)
function _initGift(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=0
local d=10
local e=b
local f=g.databaseManager.jobListReader:getHalidomGiftList()
for h=e,1,-1 do
local i=f[h]
local j,k=a:_getColor(true)
local l=g.databaseManager.halidomSystemGiftReader:getRowById(i[2])
local m=l.des or lang("heroFormation_2")
local n=string.format("<tp=1,c=%s,fs=22,>%s@|",j,m)
local o=string.format("<tp=1,c=%s,fs=22,>%s  @|",j,l["name"])
n=o..n
n="<>"..n
local p=a:_creatLabelDes(n)
a._container:addChild(p)
c=c+p:getTextHeight()+7
p:setPosition(ccp(d,c))
end
c=c+3
a.titlePanel:setPositionY(c)
local q=10
a:setSize(CCSize(a.panel:getSize().width,c+a.titlePanel:getSize().height+q))
end
_B(_M,"update",2,"createInstance",239) end)
_R("game/modules/job/component/attr/JobMainDetailInfoCell",function(...) module(...,_SM"bingfu.ext.component.attr.BingFuDetailInfoCell",_PS)
function init(a)
a.panel=g.baseJsonUI:new("UI_JobUpgrade_des")
a.lb_desc=a.panel:getUIByName("Label_2")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
end
function setItem(a,b)
super.setItem(a,b)
a:setSize(a.lb_desc:getContentSize())
a.lb_desc:setSize(a.lb_desc:getContentSize())
a.lb_desc:setPositionY(a.lb_desc:getContentSize().height-10)
end end)
_A("game/modules/job/component/attr/JobSkillDetailInfoCell","game/modules/bingShu/component/attr/BingShuDetailInfoCell")
_R("game/modules/job/component/attr/JobSkillInfoItemSkill",function(...) module(...,_SU"BaseUI",_PS)
JobSkillInfoItemSkillItem=_RM"job.component.attr.JobSkillInfoItemSkillItem"
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_petDetail_skill")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.titlePanel=a.panel:getUIByName("Panel_4")
a._container=a.panel:getUIByName("Panel_container")
a.class=JobSkillInfoItemSkillItem
end
_B(_M,"createInstance",239,"setItem",2024)
function addSkillItem(a,b)
a._container:removeAllChildrenWithCleanup(true)
local c=0
for d,e in ipairs(b)do
local f=e["gift_id"]
local g=a.class:new()
local h=a.item.reinforce_level
local i=e["require_level"]
local j=e["skill_level"]
g:setSkillId(f,i,j,h)
g:setPosition(ccp(0,c))
c=c+135
a._container:addChild(g)
end
a.titlePanel:setPositionY(c)
local k=10
a:setSize(CCSize(a.panel:getSize().width,c+a.titlePanel:getSize().height+k))
end
_B(_M,"update",2) end)
_R("game/modules/job/component/attr/JobSkillInfoItemSkillItem",function(...) module(...,_SU"BaseUI",_PS)
_B(_M,"ctor",152)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_JobUpgrade_skillitem")
a:addChild(a.panel)
a:setSize(a.panel:getSize())
a.label_name=a.panel:getUIByName("Label_name")
a.label_name2=a.panel:getUIByName("Label_name2")
a.label_des=a.panel:getUIByName("Label_des")
a.panel_attr=a.panel:getUIByName("Panel_attr")
a.image_skill=a.panel:getUIByName("Image_skill")
for b=1,4 do
a["label_attr"..b]=a.panel:getUIByName("Label_attr"..b)
a["label_attr"..b]:setText(" ")
end
end
_B(_M,"creatStarLayer",7170)
function setSkillId(a,b,c,d,e)
a.record=g.databaseManager.skillReader:getRowById(b)
local f=ImageView:create()
f:ignoreContentAdaptWithSize(false)
f:loadTexture(string.format("%s%s.png",g.resPathConst.Icon,a.record["icon"]))
f:setSize(CCSize(80,80))
a.image_skill:addChild(f)
a.image_skill:loadTexture(string.format("gameImage/frame/frame_%s.png",a.record["quality"]or 1))
f:setAnchorPoint(ccp(0.5,0.5))
local h=nil
if(e>=c)then
h=ccc3(0x2f,0xf1,0x35)
else
h=ccc3(0xff,0xf8,0xd0)
f:setOpacity(150)
end
a.label_name:setColor(h)
a.label_des:setColor(h)
a.label_name2:setColor(h)
for i=1,4 do
a["label_attr"..i]:setColor(h)
end
if(e>=c)then
a.label_name:setText(string.format("%s",a.record["name"]))
a.label_name2:setText("")
else
a.label_name:setText(string.format("%s",a.record["name"]))
a.label_name2:setText(string.format(lang("translate_2800"),c))
local j=a.label_name:getSize().width
local k=0
a.label_name2:setPositionX(j+k+a.label_name:getPositionX())
end
a.label_des:setVisible(true)
a.label_des:setText(a:getSkillDes(a.record,e))
a.panel_attr:setVisible(false)
end
_B(_M,"createInstance",239,"getSkillValue",4143,"getSkillDes",6262)
function setColor(a,b)
a.label_name:setColor(b)
a.label_des:setColor(b)
a.label_name2:setColor(b)
end end)
_R("game/modules/job/component/attr/JobSkillItemGift",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
function ctor(a)a:initLayout()end
function ctor(a)a:initLayout()end
_B(_M,"initLayout",6798)
function setItem(a,b)
a.gift_data=b:getGiftData()
a.reinforce_level=b.reinforce_level
a.isActivate=b.isActivate
a:_initGift(2)
end
function setItem2(a,b)
a.gift_data=b:getGiftData2()
a.reinforce_level=b.reinforce_level
a.isActivate=b.isActivate
a:_initGift(2)
end
_B(_M,"_getColor",4515,"_getGiftNum",193,"_creatLabelName",4894,"_creatLabelDes",6129)
function _initGift(a,b)
b=b or 1
a._container:removeAllChildrenWithCleanup(true)
local c=a.gift_data
local d=-1
for e,f in ipairs(c)do
if a.reinforce_level>=f.level and a.reinforce_level>d then
d=f.level
end
end
local h=0
local i=150
local j=a:_getGiftNum()
if(j==0)then
local k=Label:create()
k:setColor(ccc3(0xec,0xd7,0xb7))
k:setFontSize(22)
k:setAnchorPoint(ccp(0.5,1))
a._container:addChild(k)
k:setText(lang("translate_2664"))
h=h+35
k:setPosition(ccp(225,h))
h=h+20
a.titlePanel:setPositionY(h)
local l=10
local m,n=a.panel:getSize().width,h+a.titlePanel:getSize().height
a:setSize(CCSize(m,n+l))
return
end
for o=j,1,-1 do
local p=c[o]
local q,r,s=p.level,p.gift_id,p.type
local t
if b==1 then
t=q==d and a.isActivate
else
t=q<=d and a.isActivate
end
local u,v=a:_getColor(t)
local w
if s==1 then
w=g.databaseManager.herogiftReader:getRowById(r)
elseif s==2 then
w=g.databaseManager.skillReader:getRowById(r)
end
local x=a:_creatLabelName(v,w["name"])
a._container:addChild(x)
local y=w.des or w["short_des"]
local z=string.format("<tp=1,c=%s,fs=22,>%s@|",u,y)
if(q>d)then
z=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("translate_2800").."@|",q)..z
elseif q==0 and(not a.isActivate)then
z=string.format("<tp=1,c=ffc85c,fs=22,>"..lang("translate_2107").."@|")..z
end
z="<>"..z
local A=a:_creatLabelDes(z)
a._container:addChild(A)
h=h+A:getTextHeight()+7
x:setPosition(ccp(35,h))
A:setPosition(ccp(i,h))
if(image_gift)then
image_gift:setPosition(ccp(-7,h+5))
end
end
h=h+3
a.titlePanel:setPositionY(h)
local B=10
a:setSize(CCSize(a.panel:getSize().width,h+a.titlePanel:getSize().height+B))
end
_B(_M,"update",2,"createInstance",239) end)
