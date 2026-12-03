local _P=require("packs.init") local _R=_P.r local _B=_P.b local _PS=package.seeall local _SU=_P.su local _SC=_P.sc local _RM=_P.rm local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/modules/celebrity/CelebrityConsts",function(...) module(...,const)
Open_Status_0=0
Open_Status_1=1
Open_Status_2=2
Open_Status_3=3 end)
_R("game/modules/celebrity/CelebrityPorxy",function(...) module(...,_SC"BaseProxy",_PS)
CopyChapterDto=_RS"copy.CopyChapterDto"
dbReader=g.databaseManager.celebrityReader
consts=_RM"celebrity.CelebrityConsts"
copyProxy=_RM("copy.CopyProxy"):ins()
CopyDto=_RS"copy.CopyDto"
fightProxy=require("game.battle.fight.FightProxy"):ins()
copyFightProxy=_RM("copy.CopyFightProxy"):ins()
CopyInfoDto=_RS"copy.CopyInfoDto"
CopyChapterInfoDto=_RS"copy.CopyChapterInfoDto"
CopyConsts=_RM"copy.CopyConsts"
CelebrityInfoDto=_RS"celebrity.CelebrityInfoDto";
visitList=nil
passCopys=nil
resetCopys=nil
_currHeroTid=nil
_selectCountry=nil
_celeDataMap=nil
_celeDataList=nil
_ins=nil
function ins(a)
print("celebrityProxy:ins",_ins)
_ins=_ins or a:new()
return _ins;
end
function essentialData(a)
return{g.mainData.userdata,g.mainData.herosData,g.mainData.copyData,g.mainData.bagData,g.mainData.formationData}
end
function _onModuleDataAvailable(a,b,c)
local function d()
super._onModuleDataAvailable(a,b,c);
end
if g.mainData.celebrityData.isOk~=true then
g.mainData.celebrityData:initdata(d);
else
super._onModuleDataAvailable(a,b,c);
end
end
function ctor(a)
super.ctor(a)
print("celebrityProxy")
a._selectCountry=0;
a._selectIndex=0;
a.passCopys={};
a.resetCopys={};
a.visitList={};
a._celeDataMap={};
a._celeDataList={};
end
function getCeleData(a,b)
local function c()
a:getCeleDataByCountry();
if b then
b();
end
end
a:_getVisitTimes(c)
end
function getCeleDataByCountry(a)return a:_assembleData();end
function getCurrCeleInfoDto(a)return a._celeDataMap[a._selectCountry][a._selectIndex];end
function getCeleListViewData(a)
local b={};
for c,d in pairs(a:getCeleDataByCountry())do
local e=d:getRecodeToListViewCell();
table.insert(b,c,e);
end
return b;
end
function getCelebrityInfoData(a)
local b=a:getCurrCeleInfoDto();
return b:getRecodeToCeleInfoPanel();
end
function _assembleData(a)
a._celeDataMap[a._selectCountry]={};
a._celeDataList[a._selectCountry]={};
local b={};
local c=dbReader:getDataIdsBycountryId(a._selectCountry);
for d,e in ipairs(c)do
local f=a:_packageInfoData(e);
if nil~=f then
b[d]=f;
a._celeDataList[a._selectCountry][d]=e;
end
end
a._celeDataMap[a._selectCountry]=clone(b,true);
return a._celeDataMap[a._selectCountry];
end
function _packageInfoData(a,b)
local c=CelebrityInfoDto:new();
local d=dbReader:getInfoById(b);
c.celeInfo=d;
print("lalala",d.show_fc_increase)
c:setHeroDBInfo();
c:setFragmentInfo();
a:checkIsOpenHero(c);
c:setPostInfo();
c:setCopyInfo();
return c;
end
function checkIsOpenHero(a,b)
local c=b.celeInfo.reputation_require
local d=consts.Open_Status_0;
if c<=g.mainData.userdata.post then
d=consts.Open_Status_3
else
d=consts.Open_Status_1
end
b.isOpen=d;
end
function getPositionInfo(a,b)
local c=b.celeInfo.reputation_require;
local d=g.databaseManager.postReader:getRowById(c);
if next(d)then
b.postName=d.name;
else
b.postName=lang("translate_43");
end
end
function getFragInfoByHeroId(a,b)
local c=b.celeInfo.hero_id;
local d={}
local e=g.databaseManager.heroFragmentInfoReader:getFragmentRowByHeroId(c);
local f=g.databaseManager.heroReader:getRowById(c);
if not next(e)then
Logger.showFatal(string.format("item_soul表没有配hid =%s的英雄记录",hid));
end
local h=e.id;
local i=f.frag_count;
local j=g.mainData.bagData:getNumByTempId(h);
local k={}
k.fragmentTid=h or-1;
k.frag_exchange_count=i or-1;
k.fragment_count=j or 0;
b.fragmentInfo=k;
end
function getHeroDBInfo(a,b)
local c=b.celeInfo.hero_id;
local d=g.databaseManager.heroReader:getInfoById(c);
if not next(d)then
Logger.showFatal(string.format("heroReader没有读到id =",c));
return nil
end
local e={}
e.name=d.name;
e.qualification=d.qualification;
b.heroInfo=e
end
function getCopyInfo(a,b)
local c=b.celeInfo.strongh_id;
local d=a:getCopyIdByChapterId(c);
local e=g.mainData.copyData:getCopyInfoDto(d);
print("getCopyInfo",c,d,e.canDefeatNum,e.resetNum)
local f={};
f.hasTimes=e.canDefeatNum;
f.resetNum=e.resetNum;
f.copyId=d;
f.chapterId=c;
b.copyInfo=f;
end
function getVisitReward(a)
local b=a:getCurrCeleInfoDto();
if a._selectCountry==g.mainData.userdata.country then
return b.celeInfo.same_contry_meet_reward;
else
return b.celeInfo.differ_contry_meet_reward;
end
end
function getChallengeReward(a)
local b=a:getCurrCeleInfoDto();
if a._selectCountry==g.mainData.userdata.country then
return b.celeInfo.same_contry_challenge_reward;
else
return b.celeInfo.differ_contry_challenge_reward;
end
end
_B(_M,"getCopyIdByChapterId",3748)
function _getVisitTimes(a,b)
local function c(c,d)
a.visitList={};
for e,f in pairs(c)do
a.visitList[f["htid"]]=f["visit_times"];
end
b()
end
g.network:sendMsg(g.netConst.CS_CELEBRITY_VISITTIMES,c,{});
end
function getVisitCostByTimes(a)
local b=a:getCurrCeleInfoDto();
local c=a.visitList[b.celeInfo.hero_id]+1;
local d,e=g.databaseManager.celebrityReader:getCostByTimes(b.celeInfo.id,c);
return d,e;
end
function sendVisitHero(a,b,c)
local function d(b,d)
if type(b)=="string"and b=="Ok"or b=="ok"then
a:addVisitTimes();
a:getFragment();
c(true);
end
end
local e=a:getCurrCeleInfoDto();
local f=e.celeInfo.hero_id;
local h,i=a:getVisitCostByTimes();
local j=g.spendManager:checkItemIsEnoughByInfo(h,i,true);
if not j then
c(false)
return;
end
g.network:sendMsg(g.netConst.CS_CELEBRITY_VISITHERO,d,{f})
end
function addVisitTimes(a)
local b=a:getCurrCeleInfoDto();
local c=b.celeInfo.hero_id;
a.visitList[c]=a.visitList[c]+1;
end
function challenge(a,b)
a._fightEndCb=b;
local c=a:getCurrCeleInfoDto();
local d=c.copyInfo.chapterId;
local e=c.copyInfo.copyId;
copyProxy.curCopyChapterId=d;
copyProxy.curCopyId=e;
copyProxy.degreeType=CopyConsts.COPY_DEGREE_TYPE_1;
local function f(b)
fightProxy:decodeFightReport(b["btc"])
if fightProxy:isSuccessFight()then
if not copyFightProxy._drops.item then
copyFightProxy._drops.item={}
end
local c=copyFightProxy._drops.item
local d=a:getChallengeReward()
local e={};
table.insert(c,d[1][2],d[1][3]);
print("self.drop",g.util:tableToString(copyFightProxy._drops))
a:getFragment();
end
g.battleManager:creatFight(g.fightConst.COPY_NORMAL,{id=copyProxy.curCopyId,report=b["btc"]})
end
copyFightProxy:getAttackDataFromServer(copyProxy.curCopyChapterId,copyProxy.curCopyId,f)
end
function onFightEnd(a)
print("_backHandlerE",a._selectCountry,a._selectIndex)
a:expendHasTimesToCopy()
if a._fightEndCb then
a._fightEndCb(true);
a._fightEndCb=nil
end
end
function getFragment(a)
local b=a:getCurrCeleInfoDto();
local c=a:getVisitReward()[1][3];
b:addFragmentNum(c);
end
function expendHasTimesToCopy(a)
print("expendHasTimesToCopy",a._selectCountry,a._selectIndex)
local b=a:getCurrCeleInfoDto();
local c=g.mainData.copyData:getCopyInfoDto(b.copyInfo.copyId);
b:delHasTimes();
end
function checkCanChallenge(a)
local b=a:getCurrCeleInfoDto();
local c=b.copyInfo.hasTimes;
if c>0 then
return true;
end
return false;
end
function checkCanBuyAtkNum(a)
local b=a:getCurrCeleInfoDto();
local c=b.copyInfo.resetTimes;
local d=g.databaseManager.vipReader:getCelebrityRefreshLimit(g.mainData.userdata.vip);
return c<d;
end
function getBugAtkNumPrice(a)
local b=a:getCurrCeleInfoDto();
local c=b.copyInfo.resetTimes+1;
local d=g.databaseManager.currentConfigReader:getCelebrityCopyBuyAtkNumPriceConfig()
for e=1,#d do
if d[e][1]>=c then return d[e][2]end
end
return 0
end
function buyAtkNum(a,b)
local c=a:getBugAtkNumPrice();
local d=a:getCurrCeleInfoDto();
local e=d.copyInfo.copyId;
local f=d.copyInfo.chapterId;
if not g.spendManager:checkIsEnoughByInfo(g.priceTypeConst.GOLD,c,true)then return end;
g.network:sendMsg(g.netConst.CS_COPY_RESET_ATK_NUM,function(d)a:_resetAtkNumCb(d,e,c,b)end,{f,e})
end
function _resetAtkNumCb(a,b,c,d,e)
g.mainData.userdata:delGoldRecharge(d)
local f=g.mainData.copyData:getCopyInfoDto(c)
f.canDefeatNum=f.canDefeatNum+1;
f.resetNum=f.resetNum+1;
local h=a:getCurrCeleInfoDto();
h:addResetTimes();
g.tipsManager:showTextTips(lang("dota_reset_ok"))
if e~=nil then e(true)end
end
function setSelectIndex(a,b)
a._selectIndex=b;
print("setSelectIndex",a._selectCountry,a._selectIndex)
end
function getSelectIndex(a)return a._selectIndex;end
function isHaveHtid(a,b,c)
if type(b)~="table"then return false end
if not next(b)then return false end
local d={};
d=b;
for e,f in pairs(d)do
if d[e].htid==c then
return true;
end
end
return false;
end
function getChanllengeTimesLimitByChapterId(a,b)
local c=a:getCopyIdByChapterId(b)
local d=g.databaseManager.copyReader:getCopyInfoById(c);
local e=d.chanllengeTimesLimit;
return e;
end
function _getPassTimes(a,b)
local function c(c,d)
a.passCopys={};
a.resetCopys={};
for e,f in pairs(c)do
local h=tonumber(e)
a.passCopys[h]=f["pass"];
a.resetCopys[h]=f["reset"];
end
print("passCopys:",g.util:tableToString(a.passCopys));
b()
end
g.network:sendMsg(g.netConst.CS_CELEBRITY_PASSTIMES,c,{});
end
function getCeleDataListByCountry(a)
if not a._celeDataList[a._selectCountry]then
a:_assembleData();
end
return a._celeDataList[a._selectCountry];
end end)
_R("game/modules/celebrity/CelebrityScene",function(...) module(...,_SU"BaseScene",_PS)
proxy=_RM"celebrity.CelebrityPorxy"
ListViewWithBaseCellAdapter=_RU"ListViewWithBaseCellAdapter"
CelebrityCell=_RM"celebrity.common.CelebrityCell";
CelebrityInfo=_RM"celebrity.common.CelebrityInfo";
CopyConst=_RM"copy.CopyConsts"
TabButtonList=_RU"TabButtonList"
HeroConst=_RC"HeroConst"
m_panel=nil
function ctor(a,b,c)
super.ctor(a)
a.proxy=proxy:ins();
a.proxy._selectCountry=b or HeroConst.country_wei;
a.index=c or 1;
a.proxy:checkDataAvialable(function(...)a:dataReady()end)
end
function dataReady(a)
local function b()
a.proxy:setSelectIndex(a.index);
a:_regNote();
a:_initLayout();
a:_bingData();
a:_addEvent();
end
a.proxy:getCeleData(b)
end
function _regNote(a)
regNotification(g.noteConst.CELEBRITY_ICON_CHECKED,a._onHeroIconBtnClick,a);
end
function _onHeroIconBtnClick(a,b)
local c=b.data;
a.proxy:setSelectIndex(c);
if a.m_info then
local d=a.proxy:getCelebrityInfoData();
a.m_info:refreshData(d,c);
end
end
function _removeNote(a)removeNotification(g.noteConst.CELEBRITY_ICON_CHECKED,a);end
function _initLayout(a)
a.m_panel=g.baseJsonUI:new("celebrity_visit");
a:addWidget(a.m_panel);
a.m_ListViewLeftBtn=a.m_panel:getUIByName("Button_listview_left");
a.m_ListViewRightBtn=a.m_panel:getUIByName("Button_listview_right");
a.m_info=CelebrityInfo:new();
a.m_info:setTouchEnabled(false);
a.m_info:setPosition(ccp(0,0))
a.m_panel:addChild(a.m_info);
a.m_listview=a.m_panel:getUIByName("ListView_heroicons");
a._listViewAdapter=a._listViewAdapter or ListViewWithBaseCellAdapter:new();
a._listViewAdapter:regUI(a.m_listview,CelebrityCell,90,10,1,90,10);
a:refreshListView()
a._tabButtons=TabButtonList:new()
a.m_btnWei=a.m_panel:getUIByName("Button_country1");
a.m_btnShu=a.m_panel:getUIByName("Button_country2");
a.m_btnWu=a.m_panel:getUIByName("Button_country3");
local b={}
b[a.m_btnWei]=function(...)a.proxy._selectCountry=HeroConst.country_wei;a:refreshListView();end;
b[a.m_btnShu]=function(...)a.proxy._selectCountry=HeroConst.country_shu;a:refreshListView();end;
b[a.m_btnWu]=function(...)a.proxy._selectCountry=HeroConst.country_wu;a:refreshListView();end;
a._tabButtons:setButtons(b)
a._tabButtons:setDefaultSelect(a.m_btnWei)
a.m_btnWei:enableTitleStroke(ccc3(0,0,0),2,true);
a.m_btnShu:enableTitleStroke(ccc3(0,0,0),2,true);
a.m_btnWu:enableTitleStroke(ccc3(0,0,0),2,true);
g.loadingManager:hideSwitchLoading()
end
function refreshListView(a)
local b=a.proxy:getCeleListViewData();
a._listViewAdapter:resetData(b);
a._listViewAdapter:selectedIndex(a.proxy:getSelectIndex());
end
function _bingData(a)g.mainData.userdata:bindSetter("post",a.bindPostChange,a);end
function bindPostChange(a)a:refreshListView();end
_B(_M,"bindCountryChange",2,"bindFragmentNumChange",2)
function _unbindData(a)g.mainData.userdata:unbindSetter("post",a);end
function _addEvent(a)
local b={}
b["Button_close"]=function(...)g.moduleManager.open(g.sceneNameConst.mainScene)end
a.m_panel:addEvent(b)
end
function dispose(a)
super.dispose(a);
a:_removeNote();
a:_unbindData();
a._listViewAdapter=nil;
a.m_panel=nil;
a.m_info=nil;
end
function getName(a)return g.sceneNameConst.celebrityScene end end)
_R("game/modules/celebrity/common/CelebrityCell",function(...) module(...,_SU"BaseListViewCell",_PS)
CelebrityHeroIcon=_RM"celebrity.common.CelebrityHeroIcon"
BaseHeroIcon=_RS"heroIcon.BaseHeroIcon"
function ctor(a)
super.ctor(a);
a.heroIcon=BaseHeroIcon:new();
a:addChild(a.heroIcon);
local b=string.format(g.resPathConst.UI_HERO_FRAME.."hero_select_a.png");
a.m_selectFrame=ImageView:create();
a.m_selectFrame:setScale(.7);
a.m_selectFrame:loadTexture(b);
a.m_selectFrame:setAnchorPoint(CCPoint(0,0))
a.m_selectFrame:setVisible(false);
a:addChild(a.m_selectFrame,1);
end
function setSelected(a)
super.setSelected(a)
sendNotification(g.noteConst.CELEBRITY_ICON_CHECKED,a.data.index);
a.m_selectFrame:setVisible(true);
end
function cancelSelected(a)super.cancelSelected(a);a.m_selectFrame:setVisible(false);end
function setData(a,b,c)
super.setData(a,b,c);
a.data.index=c;
a:refreshUI();
end
function refreshUI(a)
a.heroIcon:setHtid(a.data.htid);
a:setSize(a.heroIcon:getSize());
if 3<=a.data.isOpen then
a:unlockHero()
else
a:lockHero()
end
end
function unlockHero(a)
if nil~=a.heroIcon then
g.util:shader(a.heroIcon,0,true)
end
end
function lockHero(a)
if nil~=a.heroIcon then
g.util:shader(a.heroIcon,1,true)
end
end
function selectEffect(a)
a._frame=ImageView:create();
a._dot=ImageView:create();
a:addChild(a._frame)
a:addChild(a._dot)
print("point",a:getPositionX());
a:setPositionX(a:getPositionX()+15)
local b=CCMoveBy:create(.5,ccp(50,0));
local c=b:reverse();
a:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(b,c)));
end
function canelSelectEffect(a)
if a:isRunning()then
a:stopAllActions();
a:setPosition(a.pos)
end
end end)
_R("game/modules/celebrity/common/CelebrityHeroIcon",function(...) module(...,seeall("game.struct.heroIcon.BaseHeroIcon"),_PS)
function ctor(a,b,...)
super.ctor(a,b,...)
a.icon:setPosition(ccp(10,10));
a.m_frame=ImageView:create()
a.m_frame:setScale(.8);
a.m_frame:setAnchorPoint(CCPoint(0,0))
local c=string.format(g.resPathConst.UI_HERO_FRAME.."hero_select_a.png");
a.m_selectFrame=ImageView:create();
a.m_selectFrame:setScale(.7);
a.m_selectFrame:loadTexture(c);
a.m_selectFrame:setAnchorPoint(CCPoint(0,0))
a.m_selectFrame:setVisible(false);
a:addChild(a.m_selectFrame,1);
end
function setVisibleSelectFrame(a,b)a.m_selectFrame:setVisible(b);end
function _setIconPath(a,b)
super._setIconPath(a,b);
a.m_frame:loadTexture(a:_getHeroQualityPath(a.htid));
a:setSize(a.m_frame:getContentSize());
end
function _getIconPath(a,b)a.htid=b;return super._getIconPath(a,b);end
function _getHeroQualityPath(a,b)
local c=g.databaseManager.heroReader:getRowById(b)["init_quality"]
local d=string.format(g.resPathConst.UI_HERO_FRAME.."hero_frame_%d.png",c)
return d;
end end)
_R("game/modules/celebrity/common/CelebrityInfo",function(...) module(...,_SU"BaseUI",_PS)
celebrityInfoOpen=_RM"celebrity.common.CelebrityInfoOpen"
celebrityInfoClose=_RM"celebrity.common.CelebrityInfoClose"
function ctor(a)super.ctor(a);a:_initLayout();end
function _initLayout(a)
a.m_NameLab=a:getUIByName("Label_heroName");
a.m_whole=a:getUIByName("Image_hero_whole")
a.m_DesPanel=a:getUIByName("Panel_2");
a.openPanel=celebrityInfoOpen:new();
a.openPanel:setVisible(false);
a.m_DesPanel:addChild(a.openPanel);
a.closePanel=celebrityInfoClose:new();
a.closePanel:setVisible(false);
a.m_DesPanel:addChild(a.closePanel);
a.m_TalentLab=a:getUIByName("Label_talent")
a.m_FragmentLab=a:getUIByName("Label_fragment_num")
a.m_FragmentBar=a:getUIByName("ProgressBar_fragment");
a.m_FragmentBar:setAnchorPoint(ccp(0,.5));
a.m_HeroTypeLab=a:getUIByName("Label_hero_type_name");
a.m_HeroInfoSV=a:getUIByName("ScrollView_des");
local b=a.m_HeroInfoSV:getInnerContainerSize()
a.m_HeroInfoSV:setInnerContainerSize(CCSizeMake(b.width,b.height+150))
a.m_FightNumLab=a:getUIByName("Label_fightNum");
g.util.addLabelStroke(a.m_TalentLab,ccc3("0x81","0x0","0x0"));
g.util.addLabelStroke(a.m_HeroTypeLab,ccc3("0x3f","0x0","0x0"));
g.util.addLabelStroke(a.m_NameLab,ccc3("0x0","0x0","0x0"));
a._heroDes=a:getUIByName("Label_hero_des");
a._heroArr6=a:getUIByName("Label_heroArr_6");
a._heroArr7=a:getUIByName("Label_heroArr_7");
a._heroArr8=a:getUIByName("Label_heroArr_8");
a._heroSkillCom=a:getUIByName("Label_hero_com");
a._heroSkillAngry=a:getUIByName("Label_hero_angry");
local function c(b,c)
if c==0 then
local d=tolua.cast(b,"TextField")
local e=CCDirector:sharedDirector():getWinSize()
d:runAction(CCMoveBy:create(0.225,CCPoint(0,50)))
elseif c==1 then
local f=tolua.cast(b,"TextField")
local g=CCDirector:sharedDirector():getWinSize()
f:runAction(CCMoveBy:create(0.175,CCPoint(0,-50)))
local h=tonumber(f:getStringValue())
a.m_FragmentBar:setPercent(h);
elseif c==2 then
elseif c==3 then
end
end
local d=TextField:create()
d:setTouchEnabled(true)
d:setFontSize(30)
d:setPlaceHolder("0")
d:setPosition(ccp(100,100))
d:addEventListenerTextField(c)
a:addChild(d)
end
function createInstance(a)return g.baseJsonUI:new("celebrity_info");end
function refreshData(a,b,c)
a.isOpen=b.isOpen;
if a.m_NameLab~=nil then
a.m_NameLab:setText(b.heroInfo.name)
end
if a.m_DesLab~=nil then
a.m_DesLab:setText(b.celeInfo.des)
end
local d=string.format(g.resPathConst.HeroWhole.."%d.png",b.celeInfo.hero_id)
a.m_whole:loadTexture(d)
local e="";
if 1==b.heroInfo.heroAtkType then e=lang("translate_67")
else e=lang("translate_68")end
a.m_HeroTypeLab:setText(e);
a.m_FightNumLab:setText(b.copyInfo.fightCount)
if a.m_DesPanel~=nil then
if 3<=a.isOpen then
a.openPanel:setVisible(true);
a.closePanel:setVisible(false);
a.openPanel:refreshUI(b,c);
else
a.openPanel:setVisible(false);
a.closePanel:setVisible(true);
a.closePanel:refreshUI(b,c);
end
end
local f=string.format("%d",b.heroInfo.qualification);
a.m_TalentLab:setText(f);
local h=string.format("%d/%d",b.fragmentInfo.fragment_count,b.fragmentInfo.frag_exchange_count);
a.m_FragmentLab:setText(h);
local i=1;
if-1==b.fragmentInfo.frag_exchange_count then
else
i=b.fragmentInfo.fragment_count*100/b.fragmentInfo.frag_exchange_count;
end
a.m_FragmentBar:setPercent(i);
a:refreshHeroDes(b)
end
function refreshHeroDes(a,b)
a._heroDes:setText(b.celeInfo.des);
a._heroArr6:setText(b.heroInfo.baseAtts[6])
g.util:setLabelWidth(a._heroArr6,160)
a._heroArr7:setText(b.heroInfo.baseAtts[7])
g.util:setLabelWidth(a._heroArr7,160)
a._heroArr8:setText(b.heroInfo.baseAtts[8])
g.util:setLabelWidth(a._heroArr8,160)
a._heroSkillCom:setText(b.heroInfo.AtkCom);
a._heroSkillAngry:setText(b.heroInfo.AtkAngry);
end end)
_R("game/modules/celebrity/common/CelebrityInfoClose",function(...) module(...,_SU"BaseUI",_PS)
function ctor(a)super.ctor(a);a:_initLayout();end
function _initLayout(a)
a:setTouchEnabled(true);
a.m_Panel=g.baseJsonUI:new("celebrity_locked");
a:addChild(a.m_Panel);
a.m_OfficeLab=a.m_Panel:getUIByName("Label_position")
local b=a.m_Panel:getUIByName("Label_need")
g.util.addLabelStroke(b,ccc3(0x54,0x1f,0x19))
g.util.addLabelStroke(a.m_OfficeLab,ccc3(0x54,0x1f,0x19))
end
function refreshUI(a,b,c)
a.data=nil
a.data=b
a.m_OfficeLab:setText(b.postName);
end
function createInstance(a)return Layout:create();end end)
_R("game/modules/celebrity/common/CelebrityInfoOpen",function(...) module(...,_SU"BaseUI",_PS)
IconOuterNum=_RU"IconOuterNum"
TemplateItem=_RS"item.TemplateItem"
BaseItemIcon=_RS"itemIcon.BaseItemIcon"
proxy=_RM"celebrity.CelebrityPorxy"
copyProxy=_RM("copy.CopyProxy"):ins()
copyFightProxy=_RM("copy.CopyFightProxy"):ins()
function ctor(a)
super.ctor(a);
a.proxy=proxy:ins();
a:_initLayout();
a:_addEvent();
end
function _initLayout(a)
a:setTouchEnabled(true);
a.m_VisitPanel=g.baseJsonUI:new("celebrity_item_visit");
a:addChild(a.m_VisitPanel);
a._costLab=a.m_VisitPanel:getUIByName("Label_expend_num");
a._costLab:removeFromParentAndCleanup(true)
a._costLab=nil
a._expendIcon=a.m_VisitPanel:getUIByName("Image_expend_icon");
a._visitBtn=a.m_VisitPanel:getUIByName("Button_visit");
a._fragmentPanel_v=a.m_VisitPanel:getUIByName("Panel_item");
local b=a.m_VisitPanel:getSize();
a.m_BattlePanel=g.baseJsonUI:new("celebrity_item_challenge");
a.m_BattlePanel:setPosition(ccp(b.width+25,0));
a:addChild(a.m_BattlePanel);
a._fragmentPanel_b=a.m_BattlePanel:getUIByName("Panel_item");
a._countLab=a.m_BattlePanel:getUIByName("Label_challenge_times");
a._battleBtn=a.m_BattlePanel:getUIByName("Button_challenge");
a._fragmentPanel_v:removeAllChildren();
a._fragIMG_v=BaseItemIcon:new();
a._fragIMG_v:changeLabelNumColorAndStroke(ccc3(0x52,0xf9,0x1e),ccc3(0,0,0))
a._fragmentPanel_v:addChild(a._fragIMG_v);
a._fragmentPanel_b:removeAllChildren();
a._fragIMG_b=BaseItemIcon:new();
a._fragIMG_b:changeLabelNumColorAndStroke(ccc3(0x52,0xf9,0x1e),ccc3(0,0,0))
a._fragmentPanel_b:addChild(a._fragIMG_b);
local c={4,15002,0}
local d=g.priceIconFactory:createIconByTable(c,g.priceTypeConst.TYPE_1,true,g.priceTypeConst.TIPS_TYPE_CLICK,false,true)
a._costIcon=IconOuterNum:new()
a._costIcon:regInfo(d,c[3],ccc3(0x52,0xf9,0x1e))
a._costIcon:setPosition(ccp(-25,-20));
a._expendIcon:addChild(a._costIcon);
a._visitBtn:enableTitleStroke(ccc3(0,0,0),2,true);
a._battleBtn:enableTitleStroke(ccc3(0,0,0),2,true);
end
function _addEvent(a)
local b={}
local function c(b)
if not b then require("ui.Alert"):showPrompt(lang("translate_65"));return end;
sendNotification(g.noteConst.CELEBRITY_ICON_CHECKED,a.index);
end
local function d(b)
if b then
a.proxy:buyAtkNum(c);
end
end
local function e()
local b=a.proxy:checkCanChallenge();
if not b then
if not a.proxy:checkCanBuyAtkNum()then
g.alertSuspend:showAlert(lang("translate_66"));
return;
else
local e=a.proxy:getBugAtkNumPrice();
g.alertManager:showAlert(g.alertConst.ALERT_TYPE_QUERY,20,g.priceTypeConst.GOLD,lang("reset_Number"),d)
end
else
a.proxy:challenge(c)
end
end
b["Button_challenge"]=e;
a.m_BattlePanel:addEvent(b);
local f={}
local function h(b)
if b then
local c=a.proxy:getVisitReward();
g.moduleManager.open(g.panelNameConst.gainItemListInfoPanel,c);
sendNotification(g.noteConst.CELEBRITY_ICON_CHECKED,a.index);
end
end
local function i()
a.proxy:sendVisitHero(a,h)
end
f["Button_visit"]=i;
a.m_VisitPanel:addEvent(f);
end
function refreshUI(a,b,c)
a.data=nil
a.data=b;
a.index=c;
a.copyChapterId=b.celeInfo.strongh_id;
local d,e=a.proxy:getVisitCostByTimes();
a._costIcon:setNum(e);
local f=a.proxy:getVisitReward()
local g=a.proxy:getChallengeReward()
local h=TemplateItem:new(f[1][2],f[1][3]);
local i=TemplateItem:new(g[1][2],g[1][3]);
a._fragIMG_v:setItemInfo(h)
a._fragIMG_b:setItemInfo(i)
local j=string.format("%d",b.copyInfo.hasTimes);
a._countLab:setText(j)
print("refreshUI",a.proxy._selectCountry,a.proxy._selectIndex)
end
function createInstance(a)return Layout:create();end end)
