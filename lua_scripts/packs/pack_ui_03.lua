local _P=require("packs.init")local _R=_P.r local _B=_P.b local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local
_RM=_P.rm local _RS=_P.rs local _RU=_P.ru _R("ui/itemsTipsUI/spirit/components/SpiritDetailInfo",function(...)module(...
,_SU"itemsTipsUI.arm.components.ArmDetailInfoCell",_PS)_jsonName="UI_Tips_spiritDesCell"end)_R(
"ui/itemsTipsUI/topAnimal/TopAnimalPanel",function(...)module(...,_SU"itemsTipsUI.BaseCompanionAnimalInfoTips",_PS)
TopAnimalGuideUIAdapter=_RM"topAnimal.component.TopAnimalGuideUIAdapter"TopAnimalInfoUIAdapter=_RM
"topAnimal.component.TopAnimalInfoUIAdapter"TopAnimalAdvanceStarView=_RM"topAnimal.component.TopAnimalAdvanceStarView"
TopAnimalArmatureView=_RM"topAnimal.component.TopAnimalArmatureView"TAG_GODANIMALINFO=102 _topAnimalId=nil
_topAnimalData=nil _panelJsonName="UI_topLevelAnimal_info"_isFragmentMode=false _infoBtnTag=TAG_GODANIMALINFO
_infoBtnField="bt_topAnimalInfo"_posPanelNodeName="Panel_mythicalAnimal"_posPanelField="panel_topAnimalPos"
_infoPanelField="panel_topAnimal"_armatureField="topAnimalArmatrueView"_starNum=0 _nameExtraStroke=ccc3(0x88,0x34,0x32)
_panelNameKey="topAnimalPanel"function _parseArgs(a,b)a._topAnimalId=b.topAnimalId a._isNotOpenOtherModule=b.
isNotOpenOtherModule return b end function _loadAnimalData(a)a._topAnimalData=g.itemFactory:getRecord(a._topAnimalId)end
function _getAnimalDbItem(a)return a._topAnimalData end _B(_M,"_createStarView",646,"_createArmatureView",647,
"_createGuideAdapter",648,"_createInfoAdapter",649)function _clearSubclassRefs(a)a._isNotOpenOtherModule=nil a.
_topAnimalData=nil end end)_R("ui/itemsTipsUI/topAnimalFragment/TopAnimalFragmentPanel",function(...)module(...,_SU
"itemsTipsUI.BaseCompanionAnimalInfoTips",_PS)TopAnimalGuideUIAdapter=_RM"topAnimal.component.TopAnimalGuideUIAdapter"
TopAnimalInfoUIAdapter=_RM"topAnimal.component.TopAnimalInfoUIAdapter"TopAnimalAdvanceStarView=_RM
"topAnimal.component.TopAnimalAdvanceStarView"TopAnimalArmatureView=_RM"topAnimal.component.TopAnimalArmatureView"
TAG_GODANIMALINFO=102 _topAnimalFragmentId=nil _topAnimalFragmentData=nil _panelJsonName="UI_mythicalAnimal_info"
_isFragmentMode=true _infoBtnTag=TAG_GODANIMALINFO _infoBtnField="bt_topAnimalInfo"_posPanelNodeName=
"Panel_mythicalAnimal"_posPanelField="panel_topAnimalPos"_infoPanelField="panel_topAnimal"_armatureField=
"topAnimalArmatrueView"_starNum=0 _panelNameKey="topAnimalFragmentPanel"function _parseArgs(a,b)a._topAnimalFragmentId=b
.topAnimalFragmentId a._isNotOpenOtherModule=b.isNotOpenOtherModule return b end function _loadAnimalData(a)a.
_topAnimalFragmentData=g.itemFactory:getRecord(a._topAnimalFragmentId)a._topAnimalData=g.itemFactory:getRecord(a.
_topAnimalFragmentData.composit_id)end function _getAnimalDbItem(a)return a._topAnimalData end function _getGuideDbItem(
a)return a._topAnimalFragmentData end _B(_M,"_createStarView",646,"_createArmatureView",647,"_createGuideAdapter",648,
"_createInfoAdapter",649)function _clearSubclassRefs(a)a._topAnimalFragmentId=nil a._isNotOpenOtherModule=nil a.
_topAnimalFragmentData=nil a._topAnimalData=nil end end)_R("ui/lihui/LihuiOffsetSprite",function(...)module(...,_SU
"BaseUI",_PS)function setId(a,b)if a._id==b then return end a._id=b a:_clearSpine()a:_clearImg()a:
removeAllChildrenWithCleanup(true)a._isSpine=false a:setScale(1)a:_initLayout()end function setFlipX(a,b)if a._spine
then a._spine:setFlipX(b)if b then a._offsetX=a._offsetX or 0 a._spine:setPositionX(-a._offsetX)else a._offsetX=a.
_offsetX or 0 a._spine:setPositionX(a._offsetX)end end if a._img then a._img:setFlipX(b)end end function getLeftX(a)
return a._leftX or 0 end function setColor(a,b)if a._spine then a._spine:setColor(b)end if a._img then a._img:setColor(b
)end end function isSpine(a)return a._isSpine end function _initLayout(a)if g.databaseManager.spineOffsetReader:
checkHasId(a._id)then a._info=g.databaseManager.spineOffsetReader:getRowById(a._id)local b=a._info["spine_id"]if b then
a:_initSpine(b)else a:_initImg()end else a:_initImg()end end function isSpine(a)return a._isSpine end function
_initSpine(a,b)a._isSpine=true a._spine=g.spineSpriteManager:getLihuiSprite(b)local c=a._spine:getSprite():
getContentSize()a:addChild(a._spine)local d=a._info["scale"][1]or 1 local e=a._info["scale"][2]or 1 a:setScaleX(d)a:
setScaleY(e)a._leftX=-a._spine:getSprite():getOriginPosition().x*d local f=a._info["offset"][1]or 0 a._offsetX=f local h
=a._info["offset"][2]or 0 a._spine:setPosition(ccp(f,h))if a._info["spine_flip"]==2 then a._spine:setFlipX(true)else a.
_spine:setFlipX(false)end end function setBgVisible(a,b)if a._spine then a._spine:setBgVisible(b)end end function
getContentSize(a)if a._spine then return a._spine:getContentSize()end if a._img then return a._img:getContentSize()end
return CCSize(0,0)end function _initImg(a)a._img=ImageView:create()a:addChild(a._img)local b=g.databaseManager.
pictureOffsetReader:getPictureInfoById(a._id)local c=a._img:getContentSize()a._img:setTextureRect(CCRect(0,0,c.width,c.
height))a._img:loadTexture(b.url)local d=a._img:getContentSize()a._img:setTextureRect(CCRect(b.x,0,d.width-b.x,d.height-
b.y))local e=ccp(0.5,0)if b.anchorOffset then e=ccp(b.anchorOffset[1]/d.width,b.anchorOffset[2]/d.height)end a._img:
setAnchorPoint(e)local f=b.scaleX local h=b.scaleY if f==0 then f=1 end if h==0 then h=1 end a:setScaleX(f)a:setScaleY(h
)if b.flip==2 then a._img:setFlipX(true)else a._img:setFlipX(false)end a._leftX=(d.width*f-b.x)/2 end _B(_M,
"_clearSpine",4261)function _clearImg(a)if a._img then if a._img:getParent()then a._img:removeFromParentAndCleanup(true)
end a._img=nil end end function dispose(a)a._id=nil a:_clearSpine()a:_clearImg()super.dispose(a)end _B(_M,
"createInstance",239)end)_R("ui/listViewAdapter/listViewUnfixedHeightAdapter/ListViewUnfixedHeightAdapter",function(...)
module(...,_SU"ListViewWithBaseCellAdapter",_PS)_M=getfenv(1)_adapterName="ListViewUnfixedHeightAdapter"_hasBoundaries=
false _notifyResetCellMessage=false _useLastScrollPercentOnStop=false _jumpWhenReselected=false function regUI(a,b,c,d,e
,f)if not a:_validateListViewAndCell(b,c)then return end a:_bindListViewCore(b,c,nil,d,e,nil,f)end function
_calcSelectedJumpTarget(a,b,c)local d=a:_createPosByIndex(b)return c and d.x or d.y end function _caleCanShowIndex(a)
return a:_scanUnfixedVisibleIndices(function(a)return a:getCellHeight()end)end function _createPosByIndex(a,b,c)local d,
e=0,0 local f=a._cellContainer:getSize()if a._scorllDir~=SCROLL_DIR_HORIZONTAL then local g=0 local h=0 for i,j in
ipairs(a._datas)do local k=j:getCellHeight()if i==b then if c==true then e=(g==1)and(h-a._gap)or(h+k)else e=(g==1)and(f.
height-h+a._gap)or(f.height-h-k)end g=g+1 d=(g-1)*(k+a._fixGap)break end g=g+1 if g==1 then h=h+k+a._gap end if g==a.
_fixNum then g=0 end end end return ccp(d,e)end function _computeUnfixedContainerSize(a,b)if a._scorllDir==
SCROLL_DIR_HORIZONTAL then return CCSize(math.max(a:_createPosByIndex(#a._datas,true).x,b.width),b.height)end return
CCSize(b.width,math.max(a:_createPosByIndex(#a._datas,true).y,b.height))end function _updateContainerSize(a)if a._datas
then a:_applyContainerSize(a:_computeUnfixedContainerSize(a._listView:getSize()))else a._listView:refreshView()end end
end)_R("ui/listViewAdapter/listViewUnfixedWidthAdapter/ListViewUnfixedWidthAdapter",function(...)module(...,_SU
"listViewAdapter.listViewUnfixedHeightAdapter.ListViewUnfixedHeightAdapter",_PS)_M=getfenv(1)_adapterName=
"ListViewUnfixedWidthAdapter"function getPercent(a)return a:getCurrentScrollPercent()end function _caleCanShowIndex(a)
return a:_scanUnfixedVisibleIndices(function(a)return a:getCellWidth()end)end function _createPosByIndex(a,b,c)local d,e
=0,0 if a._scorllDir~=SCROLL_DIR_VERTICAL then for f,g in ipairs(a._datas)do if f==b then break end d=d+g:getCellWidth()
+a._gap end end return ccp(d,e)end function _getTotalWidth(a)local b=0 for c,d in ipairs(a._datas)do b=b+d:getCellWidth(
)+a._gap end if#a._datas>0 then b=b-a._gap end return b end function _computeUnfixedContainerSize(a,b)if a._scorllDir==
SCROLL_DIR_HORIZONTAL then return CCSize(math.max(a:_getTotalWidth(),b.width),b.height)end return CCSize(b.width,math.
max(a:_createPosByIndex(#a._datas,true).y,b.height))end end)_R(
"ui/listViewAdapter/listViewWithPageNavigatorAdapter/ListViewWithPageNavigatorAdapter",function()return function(...)
module(...,seeall("lib.Class"),_PS)_M=getfenv(1)WithPageNavigatorAdapterList=_RU
"listViewAdapter.listViewWithPageNavigatorAdapter.WithPageNavigatorAdapterList"local BaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"BaseCellAdapter._bindDelegatedMethods(_M,"_list",{"getShowAllCell","setTouchEndSmoothMove",
"getCurShowFirstIndex","unabledTouchMovedAndEndMovedDist","setTouchMovedEnabled","getCellByIndex",})function
getCurShowFirstIndex(a)return a._list:getListCurrentScrollToIndex()end function ctor(a,...)super.ctor(a,...)a._data=nil
a._pageNavigator=nil a._list=nil a._perPageShowNum=nil a._moveEndCbFunc=nil a._scrollingCbFunc=nil a._moveTime=0.3 end
function regInfo(a,b,c,d,e,f,g)a._pageNavigator=c a._perPageShowNum=d or 1 a._list=WithPageNavigatorAdapterList:new()
local function h(b)return function()a:_moveCb()if a[b]then a[b]()end end end a._list:regUI(b,h("_moveEndCbFunc"),a.
_perPageShowNum,h("_scrollingCbFunc"),e,f,g)a._pageNavigator:addPageChangeCb(function(b)a:_chapterChage(b)end)end
function scrollToPage(a,b)a._pageNavigator:setCurrentPage(b)a:_chapterChage(b)end function selectedIndex(a,b,c)if c==nil
then c=true end a._list:getListViewWithBaseCellAdapter():selectedIndex(b,c)end function regCb(a,b,c)a._moveEndCbFunc=b a
._scrollingCbFunc=c end function resetMoveTime(a,b)a._moveTime=b end function _chapterChage(a,b)if a._moveTime~=0 then a
._list:scrollToIndex(b,a._moveTime)else a._list:jumpToIndex(b)a:_moveCb()end end function _moveCb(a)a._pageNavigator:
setCurrentPage(a._list:getListCurrentScrollToIndex())end function refreshData(a,b)a._pageNavigator:regPageInfo(#b-a.
_perPageShowNum+1)a._list:refreshData(b)end function addData(a,b)a._list:addData(b)a._pageNavigator:regPageInfo(a.
_pageNavigator:getCurrentPage()+1)end function resetPage(a,b)local c=b-a._perPageShowNum+1 a._list:jumpToIndex(c)a.
_pageNavigator:setCurrentPage(c)end function setDataAndJumpToIndex(a,b,c)local d=c-a._perPageShowNum+1 a._pageNavigator:
regPageInfo(#b-a._perPageShowNum+1)a._pageNavigator:setCurrentPage(d)a._list:setDataAndJumpToIndex(b,d,function()a:
_moveCb()end)end function dispose(a)a._data=nil a._pageNavigator=nil if a._list then a._list:dispose()end a._list=nil a.
_perPageShowNum=nil a._moveEndCbFunc=nil a._scrollingCbFunc=nil super.dispose(a)end end end,true)_R(
"ui/listViewAdapter/listViewWithPageNavigatorAdapter/WithPageNavigatorAdapterList",function()return function(...)module(
...,seeall("lib.Class"),_PS)_M=getfenv(1)ListViewAdapter=_RU"ListViewScrollByGapAdapter"local BaseCellAdapter=_RU
"ListViewWithBaseCellAdapter"_perPageShowNum=0 BaseCellAdapter._bindDelegatedMethods(_M,"_listAdapter",{"getShowAllCell"
,"setTouchEndSmoothMove","getListViewWithBaseCellAdapter","unabledTouchMovedAndEndMovedDist","setTouchMovedEnabled",
"getCellByIndex",})function ctor(a,...)super.ctor(a,...)a._list=nil a._data=nil a._perPageShowNum=0 a._listAdapter=
ListViewAdapter:new()end function regUI(a,b,c,d,e,f,g,h)a._perPageShowNum=d a._list=b a._listAdapter:regListInfo(a._list
,a._perPageShowNum,a._list:getDirection(),c,e,f,g,h)end function getListCurrentScrollToIndex(a)return a._listAdapter:
getListCurrentScrollToIndex()+1 end function refreshData(a,b)if b==nil then return end a._data=b or{}a._listAdapter:
refreshData(b)end function addData(a,b)a._listAdapter:addData(b)table.insert(a._data,b)end local function
_indexToPercent(a,b)local denom=(a._data and#a._data or 0)-(a._perPageShowNum or 0)if denom<=0 then return 0 end local
pct=((b or 1)-1)/denom*100 if pct<0 then return 0 elseif pct>100 then return 100 end return pct end function
scrollToIndex(a,b,c)a._listAdapter:scrollToPercent(_indexToPercent(a,b),c or 1,false)end function jumpToIndex(a,b)if#a.
_data<=a._perPageShowNum then return end a._listAdapter:jumpToPercent(_indexToPercent(a,b))end function
setDataAndJumpToIndex(a,b,c,d)a._data=b or{}a._listAdapter:setDataAndJumpToPercent(b,_indexToPercent(a,c),d)end function
dispose(a)a._list=nil if a._listAdapter then a._listAdapter:dispose()end a._listAdapter=nil a._perPageShowNum=0 end end
end,true)_R("ui/listViewAdapter/listViewWithTitleLineAdapter/BaseListViewTitleCell",function(...)module(...,_SU
"BaseListViewCell",_PS)IsListViewTitleCell=true _B(_M,"setData",575)function clearData(a)a.data=nil end _B(_M,
"setSelected",2,"cancelSelected",2)function dispose(a)a.data=nil end _B(_M,"createInstance",199)end)_R(
"ui/listViewAdapter/listViewWithTitleLineAdapter/ListViewWithTitleLineAdapter",function(...)module(...,_SU
"listViewAdapter.listViewUnfixedHeightAdapter.ListViewUnfixedHeightAdapter",_PS)_M=getfenv(1)_adapterName=
"ListViewWithTitleLineAdapter"function ctor(a)super.ctor(a)a._titleCellWorH=nil a._titleCellFile=nil end function regUI(
a,b,c,d,e,f,g,h,i,j)if not a:_validateListViewAndCell(b,c)then return end if e==nil then Logger.showFatal(
"ListViewWithTitleLineAdapter中不能注册为nil的titleCellFile")return end if e.IsListViewTitleCell~=true then Logger.showFatal(
"ListViewWithTitleLineAdapter中注册的titleCellFile必须继承自BaseListViewTitleCell")return end a:_bindListViewCore(b,c,d or 1,g,h,
i or 0,j,e)a._titleCellWorH=tonumber(f)or 1 end function _createCell(a,b)local c=a._datas[b]if type(c)=="table"and c.
IsTitleData then if a._titleCellFile==nil then Logger.showFatal("创建的TitleCell是nil，没有注册titleCellFile")return nil end
return a._titleCellFile:new()end return super._createCell(a,b)end function _caleCanShowIndex(a)local b,c=a:
_getVisibleRangeBounds(false)local d=0 local e=#a._datas local f=0 local g=0 local h=false for i,j in ipairs(a._datas)do
if type(j)=="table"and j.IsTitleData then if h then break end g=g+a._titleCellWorH+a._gap f=0 else if f==0 then g=g+a.
_cellWorH+a._gap end f=f+1 if f==a._fixNum then f=0 end end if g>=b and d==0 then d=i end if g>=c then e=i h=true if f==
0 then break end end end return a:_clampVisibleIndices(d,e)end function _createPosByIndex(a,b,c)local d,e=0,0 local f=a.
_cellContainer:getSize()if a._scorllDir~=SCROLL_DIR_HORIZONTAL then local g=0 local h=0 for i,j in ipairs(a._datas)do
local k=(type(j)=="table"and j.IsTitleData)if i==b then if k then e=c and(h+a._titleCellWorH)or(f.height-h-a.
_titleCellWorH)d=0 else g=g+1 if c==true then e=(g>1)and(h-a._gap)or(h+a._cellWorH)else e=(g>1)and(f.height-h+a._gap)or(
f.height-h-a._cellWorH)end d=(g-1)*(a._fixWorH+a._fixGap)end break end if k then h=h+a._titleCellWorH+a._gap g=0 else g=
g+1 if g==1 then h=h+a._cellWorH+a._gap end if g==a._fixNum then g=0 end end end end return ccp(d,e)end end)_R(
"ui/progressBar/ProgressBarAdapter",function(...)module(...,seeall("lib.Class"),_PS)_timerId=nil label_level=nil bar=nil
label_per=nil callback=nil function regUI(a,b)a.label_level=b["label_level"]a.bar=b["bar"]a.label_per=b["label_per"]end
function updateCallback(a,b,c,d,e)if(a.callback)then a.callback(b,c,d,e)end end function play(a,b,c,d)local e=b["lv"]
local f=b["exp"]/b["total_exp"]*100 local h=c["lv"]local i=c["exp"]/c["total_exp"]*100 a.label_level:setText(e)a.bar:
setPercent(f)f=math.floor(f)i=math.floor(i)if(c["total_exp"]==0)then i=0 end local j=5 local k=function()local b=false
if(h>e)then f=f+j if(f>=100)then e=e+1 f=0 a.label_level:setText(e)end elseif(h==e)then f=f+j if(f>=i)then f=i a:
removeTimer()b=true end end a.bar:setPercent(f)if(b)then a.label_per:setText(string.format("%s/%s",c["exp"],c[
"total_exp"]))else a.label_per:setText(string.format("%s/%s",math.floor(d[e]*f/100),d[e]))end a:updateCallback(b,math.
floor(d[e]*f/100),d[e],e)end a:removeTimer()a._timerId=g.timerManager:addTimer(1/60,k)end _B(_M,"removeTimer",3590)
function dispose(a)a:removeTimer()a.callback=nil end end)_R("ui/rotateList/BaseRotateList",function(...)module(...,_SU
"BaseUI",_PS)INIT_ANGLE=-90 function ctor(a,b,c)super.ctor(a)a._fixedCells={}a._container=Layout:create()a:addChild(a.
_container)a._minScale=1 a._maxScale=1 a._reSpeed=20 a._minAlpha=0 a._maxAlpha=1 a._scrollingMoveMultipleAngleTime=0.2 a
._leftVisibleAngle=-270 a._rightVisibleAngle=90 a._leftAlphaAngle=-270 a._rightAlphaAngle=90 a._isCirculation=false a:
_setTouchLayer(b,c)end function regUI(a,b,c,d,e)a:_clearAll()a._cellPool={}a._cells={}a._fixedCells={}a._cellFile=b a.
_angleGap=c a._a=d a._b=e end function setIsCirculation(a,b)a._isCirculation=b end function setScrollingScale(a,b,c)b=b
or 1 c=c or 1 if b>c then local d=b b=c c=d end a._minScale=b a._maxScale=c end function setPerspective(a,b)a.
_isPerspective=true a._perspectiveAngle=b or 30 end function _calePerspectiveAngle(a,b)local c=b%360 local d=1 if c>90
and c<270 then d=-1 else d=1 end c=c%90 if c>45 then c=90-c end c=b+d*a._perspectiveAngle*math.sin(c*math.pi/180)return
c end function setScrollingReSpeed(a,b)a._reSpeed=b or 10 end function setVisibleAngle(a,b,c,d,e)b=b or 0 c=c or 0 d=d
or 0 e=e or 0 a._leftVisibleAngle=(-270)+b a._rightVisibleAngle=90-c a._leftAlphaAngle=a._leftVisibleAngle+d a.
_rightAlphaAngle=a._rightVisibleAngle-e end function setCanScrollMaxIndex(a,b)if b then if b<1 then Logger.showFatal(
"maxIndex小于1，我依然不想说话。。。。我就静静的看着你")return end if math.mod(b,1)~=0 then Logger.showFatal(
"maxIndex不为整数，我依然不想说话。。。。我就静静的看着你")return end end a._maxScrollIndex=b local c=a._maxScrollIndex if a._data then if c
then if c>#a._data then c=#a._data end else c=#a._data end end if not c then return end a._minAngle=INIT_ANGLE-(c-1)*a.
_angleGap end function resetData(a,b)if type(b)~="table"then Logger.showFatal("BaseRotateList中的resetData只支持table")return
end for c,d in ipairs(a._cells)do a:_pushCell2Pool(d)end a._baseAngle=INIT_ANGLE a._data=a:_cloneDatas(b)local e=#a.
_data if a._maxScrollIndex and a._maxScrollIndex>e then a._maxScrollIndex=e end a._minAngle=INIT_ANGLE-(e-1)*a._angleGap
a._cells={}for f,g in ipairs(a._data)do local h=a:_createCell(f)h:setData(g)end a:_refreshCellsStatus(true)end function
setScrollingMoveMultipleAngle(a,b,c)a._isScrollingMoveMultipleAngle=b a._scrollingMoveMultipleAngleTime=c or 0.2 end
function scorllToIndex(a,b,c)a._scrollToIndexEndCb=c local d=-(b-1)*a._angleGap+INIT_ANGLE if a:_motionToAngle(d)then a:
_setCellMoveState()end end function jumpToIndex(a,b)a._baseAngle=-(b-1)*a._angleGap+INIT_ANGLE a:_refreshCellsStatus(
true)end function getCellByIndex(a,b)if a._cells then return a._cells[b]end return nil end function regCb(a,b,c,d,e)a.
_moveCb=b a._moveCbInstance=c a._moveEndCb=d a._moveEndCbInstance=e end function _setTouchLayer(a,b,c)c=type(c)=="table"and c or{0,0,0,0}a._touchRect=c a.
_priority=b a._clickEventControllerLayer=CCLayerColor:create()a:addNode(a._clickEventControllerLayer)a.
_clickEventControllerLayer:setTouchEnabled(true)a._clickEventControllerLayer:setTouchMode(kCCTouchesOneByOne)a.
_clickEventControllerLayer:setPosition(ccp(-c[3],-c[2]))a._clickEventControllerLayer:setCascadeOpacityEnabled(true)a.
_clickEventControllerLayer:setColor(ccc3(0xff,0,0))a._clickEventControllerLayer:updateDisplayedColor(ccc3(0xff,0,0))a:
_setLayerTouchHandler()end function _setLayerTouchHandler(a)local b=a._touchRect local c=nil local d=nil local e=nil
local f=CCSize(b[3]+b[4],b[1]+b[2])local g=false local function h(b,h,i)local j={h,i}if b=="began"then local k=a.
_clickEventControllerLayer:convertToNodeSpace(ccp(h,i))if k.x<0 or k.x>f.width or k.y<0 or k.y>f.height then return
false end g=false a:_removeTimer()if not e then e=a._baseAngle end local l=j[1]c=l d=l return true elseif b=="moved"then
local m=j[1]if not g then if math.abs(d-m)<2 then return end a:_setCellMoveState()g=true end if math.abs(d-m)>5 and a.
_selectedCell then a._selectedCell:cancelSelected()a._selectedCell=nil end if c then local n=m-c a._baseAngle=n/a.
_reSpeed+a._baseAngle a:_refreshCellsStatus()end c=m elseif b=="ended"then a:_fixScrollingAngle(e)e=nil c=nil else a:
_fixScrollingAngle(e)e=nil c=nil end end a._clickEventControllerLayer:setContentSize(f)a._clickEventControllerLayer:
registerScriptTouchHandler(h,false,a._priority,false)end function setTouchEnabled(a,b)a._clickEventControllerLayer:
setTouchEnabled(b)end function getSelectedIndex(a)return a._selectedIndex end function _fixScrollingAngle(a,b)if not b
then return end if not a._isScrollingMoveMultipleAngle then return end local c=a._baseAngle if a._isCirculation then
local d=a._baseAngle-INIT_ANGLE local e=math.mod(d,a._angleGap)local f=b-a._baseAngle local g=0.2*a._angleGap local h=
0.2 if f<0 and e<0 then h=1-h end if math.abs(e)<h*a._angleGap then c=a._baseAngle-e else if f<0 then if e<0 then c=a.
_baseAngle-e else c=a._baseAngle-e+a._angleGap end else if e<0 then c=a._baseAngle-e-a._angleGap else c=a._baseAngle-e
end end end a:_motionToAngle(c)return end if(not a._isCirculation)and c<a._minAngle then c=a._minAngle elseif(not a.
_isCirculation)and c>INIT_ANGLE then c=INIT_ANGLE else local i=a._baseAngle-INIT_ANGLE local j=math.mod(i,a._angleGap)
local k=b-a._baseAngle local l=0.2 if k<0 then l=1-l end if math.abs(j)<a._angleGap*l then c=a._baseAngle-j else c=a.
_baseAngle-j-a._angleGap end end a:_motionToAngle(c)end function _motionToAngle(a,b)a:_removeTimer()local c=b-a.
_baseAngle if c==0 then if a._selectedCell then a._selectedCell:setSelected()if a._moveEndCb then a._moveEndCb(a.
_moveEndCbInstance)end if a._scrollToIndexEndCb then local d=a._scrollToIndexEndCb a._scrollToIndexEndCb=nil d()end else
a:_refreshCellsStatus(true)end return false end local e=c/math.abs(c)*a._angleGap/(a._scrollingMoveMultipleAngleTime*60)
local f=a._baseAngle local g=a._baseAngle>b local h=false local function i()f=f+e if(g and f<b)or((not g)and f>b)then f=
b a:_removeTimer()h=true end a._baseAngle=f a:_refreshCellsStatus(h)end local j=CCDelayTime:create(1/60)local k=
CCCallFunc:create(function()i()end)a._container:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(j,k)))
return true end function _setCellMoveState(a)for b,c in ipairs(a._cells)do c:startMove_RotateList()end if a._moveCb then
a._moveCb(a._moveCbInstance)end end function _removeTimer(a)a._container:stopAllActions()end function
_refreshCellsStatus(a,b)a:_refreshPos(b)a:_orderCells()a:_setCellScale()end function _setCellScale(a)local b=a._maxScale
-a._minScale local c=a._b*2 local d=b/c for e,f in ipairs(a._cells)do local g=a._minScale+d*(a._b-f:getPositionY())f:
setScale(g)end end function setMinAndMaxAlpha(a,b,c)a._minAlpha=b or 0 a._maxAlpha=c or 1 end function _refreshPos(a,b)
for c,d in ipairs(a._cells)do local e=(c-1)*a._angleGap+a._baseAngle if a._isPerspective then e=a:_calePerspectiveAngle(
e)end if not a._isCirculation then if e<a._leftVisibleAngle or e>a._rightVisibleAngle then d:setVisible(false)else d:
setVisible(true)if e>=a._leftVisibleAngle and e<a._leftAlphaAngle then d:setOpacity(math.abs((e-a._leftVisibleAngle)/(a.
_leftAlphaAngle-a._leftVisibleAngle)*255))elseif e<=a._rightVisibleAngle and e>a._rightAlphaAngle then d:setOpacity(math
.abs((e-a._rightVisibleAngle)/(a._rightAlphaAngle-a._rightVisibleAngle)*255))else d:setOpacity(255)end end else local f=
math.mod(e,360)if f>90 then f=f-360 elseif f<-270 then f=f+360 end d:setVisible(true)local g=0 if f>=a._leftVisibleAngle
and f<a._leftAlphaAngle then g=math.abs((f-a._leftVisibleAngle)/(a._leftAlphaAngle-a._leftVisibleAngle)*255)elseif f<=a.
_rightVisibleAngle and f>a._rightAlphaAngle then g=math.abs((f-a._rightVisibleAngle)/(a._rightAlphaAngle-a.
_rightVisibleAngle)*255)else g=255 end d:setOpacity(g*(a._maxAlpha-a._minAlpha)+a._minAlpha*255)end if b==true then d:
moveEnd_RotateList()local h=false if e==-90 or(e>-90.00000001 and e<-89.00000001)then h=true elseif a._isCirculation
then local i,j=math.modf((e+90)/360)h=(j<0.00000001 and j>-0.00000001)end if h then if a._selectedCell and a.
_selectedCell~=d then a._selectedCell:cancelSelected()end d:setSelected()a._selectedIndex=c a._selectedCell=d else d:
cancelSelected()end end local k=e*math.pi/180 d:setPosition(ccp(a._a*math.cos(k),a._b*math.sin(k)))end if b then if a.
_moveEndCb then a._moveEndCb(a._moveEndCbInstance)end if a._scrollToIndexEndCb then local l=a._scrollToIndexEndCb a.
_scrollToIndexEndCb=nil l()end end end function _orderCells(a)local b={}local c=0 for d,e in pairs(a._cells)do if e and(not tolua or not tolua.isnull(e))then c=c+1 b[c
]=e end end local dead={}for f in pairs(a._fixedCells)do if f and(not tolua or not tolua.isnull(f))then c=c+1 b[c]=f else dead[#dead+1]=f end end for _,f in ipairs(dead)do a._fixedCells[f]=nil end local g=function(a,b)local c=0 if a and(not tolua or not tolua.isnull(a))and a.getPositionY then c=a
:getPositionY()end local d=0 if b and(not tolua or not tolua.isnull(b))and b.getPositionY then d=b:getPositionY()end return c>d end table.sort(b,g)for h,i in
ipairs(b)do i:setZOrder(h)end end function insertFixedCellByArr(a,b)if b==nil then Logger.showFatal(
"insertFixedCellByArr传递的cells为空，逗我呢");return end for c,d in ipairs(b)do a:insertFixedCell(d,true)end a:_orderCells()end
function insertFixedCell(a,b,c)if b==nil then Logger.showFatal("insertFixedCell传递的cell为空，大胸弟，表闹");return end if b:
getParent()then Logger.showFatal("insertFixedCell传递的cell已经被添加到界面上了，大胸弟，表闹");return end c=c or false a._container:
addChild(b)a._fixedCells[b]=true if not c then a:_orderCells()end end function removeFixedCellByArr(a,b)if b==nil then
Logger.showFatal("removeFixedCellByArr传递的cells为空，逗我呢");return end for c,d in ipairs(b)do a:removeFixedCell(d,true)end a:
_orderCells()end function removeFixedCell(a,b,c)if b==nil then Logger.showFatal("removeFixedCell传递的cell为空，大胸弟，表闹");
return end if b:getParent()then b:removeFromParent()end c=c or false a._fixedCells[b]=nil if not c then a:_orderCells()
end end _B(_M,"createInstance",239,"_cloneDatas",3260)function _createCell(a,b)local c=nil local d=#a._cellPool if d>1
then c=a._cellPool[d]table.remove(a._cellPool,d)else if a._cellFile==nil then Logger.showFatal(
"创建的Cell是nil，没有注册cellFile");return nil end c=a._cellFile:new()a._container:addChild(c)end a._cells[b]=c return c end
function _pushCell2Pool(a,b)if b==nil then return end table.insert(a._cellPool,b)if b==a._selectedCell then b:
cancelSelected();a._selectedCell=nil end b:clearData()b:setPosition(ccp(-2000,-2000))end function _clearAll(a)a.
_fixedCells=nil a:_removeTimer()local b=nil local c=nil local d=nil if a._cells then c=#a._cells d=1 while d<=c do b=a.
_cells[d]b:dispose()if b:getParent()then b:removeFromParentAndCleanup(true)end d=d+1 end end a._cells=nil if a._cellPool
then c=#a._cellPool d=1 while d<=c do b=a._cellPool[d]b:dispose()if b:getParent()then b:removeFromParentAndCleanup(true)
end d=d+1 end end a._cellPool=nil a._selectedCell=nil end function dispose(a)a:_clearAll()super.dispose(a)end end)_R(
"ui/rotateList/RotateListNoOpa",function(...)module(...,_SU"rotateList.BaseRotateList",_PS)function _refreshPos(a,b)
print('yxw -- print 11111');for c,d in ipairs(a._cells)do local e=(c-1)*a._angleGap+a._baseAngle if a._isPerspective
then e=a:_calePerspectiveAngle(e)end if not a._isCirculation then if e<a._leftVisibleAngle or e>a._rightVisibleAngle
then d:setVisible(false)else d:setVisible(true)end else local f=math.mod(e,360)if f>90 then f=f-360 elseif f<-270 then f
=f+360 end d:setVisible(true)local g=0 end if b==true then d:moveEnd_RotateList()local h=false if e==-90 or(e>-
90.00000001 and e<-89.00000001)then h=true elseif a._isCirculation then local i,j=math.modf((e+90)/360)h=(j<0.00000001
and j>-0.00000001)end if h then if a._selectedCell and a._selectedCell~=d then a._selectedCell:cancelSelected()end d:
setSelected()a._selectedIndex=c a._selectedCell=d else d:cancelSelected()end end local k=e*math.pi/180 d:setPosition(
ccp(a._a*math.cos(k),a._b*math.sin(k)))end if b then if a._moveEndCb then a._moveEndCb(a._moveEndCbInstance)end if a.
_scrollToIndexEndCb then local l=a._scrollToIndexEndCb a._scrollToIndexEndCb=nil l()end end end end)_R(
"ui/slot/BaseItemSlot",function(...)module(...,_SU"BaseSlotAdapter",_PS)BaseItemIcon=_RS"itemIcon.BaseItemIcon"
SpiritItemIcon=_RS"itemIcon.SpiritItemIcon"function _createIcon(a)local b if g.itemFactory:getItemTypeByTid(a._data)==g.
itemConsts.ITEM_TYPE_SPIRIT then b=g.priceIconFactory:createIconById(g.priceTypeConst.ITEM,a._data,1,g.priceTypeConst.
TYPE_5,false)else b=BaseItemIcon:new()b:setTemplateId(a._data,80)end return b end end)_R(
"ui/tierPromotion/BaseHeroTierGoldPanel",function(...)module(...,_SU"BasePanel",_PS)heroInfo=nil is_level_up=nil
select_level=nil _heroMode="ctg"POSITION8={ccp(63.88,65.67),ccp(65.24,69.60),ccp(71.68,70.04),ccp(73.91,68.74),ccp(74.64
,62.07),ccp(70.63,61.19),ccp(67.52,60.87),ccp(64.93,61.31),}POSITION_BURST8={ccp(47,55),ccp(65,109),ccp(41,91),ccp(34,73
),ccp(85,48),ccp(108,64),ccp(99,92),ccp(74,66),}POSITION_BURST8_DARK={ccp(53,102),ccp(84,102),ccp(105,79),ccp(107,49),
ccp(84,24),ccp(51,24),ccp(31,49),ccp(31,79),}function loadRes(a)for b,c in ipairs(a._resList or{})do g.assetManager:
loadRes(c)end end function removeRes(a)for b,c in ipairs(a._resList or{})do g.assetManager:removeRes(c)end end _B(_M,
"regNote",5029,"removeNote",4437,"removeLihuiSprite",4263)function dispose(a)a:removeNote()a:removeRes()if a.
_effect_util then a._effect_util:dispose()a._effect_util=nil end if a._spine_bg then a._spine_bg:dispose()end a.
_spine_bg=nil a.select_level=nil a.is_level_up=nil a:removeLihuiSprite()if a.heroInfo and a.heroInfo["formationPos"]~=
nil then sendNotification(g.noteConst.HERO_AWAKE_PANEL_CLOSE)end if a._dimMusicVolume then AudioEngine.setMusicVolume(1)
end if a._invokeCallbackOnDispose and a.callback then a.callback()end super.dispose(a)end function ctor(a,b,c)super.
ctor(a,b,c)if type(c)~="table"or(a._argsIsTable and type(c[1])~="table")then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._proxy=a.HeroProxy:ins()a:regNote()a:loadRes()if a._argsIsTable then a.heroInfo=c[1]a.callback=c[2]or a.
callback else a.heroInfo=c end a:initLayout()if a._hasBottle then a:initBottle()end a._effect_util=a.ArmSucessEffectUtil
:new()a._effect_util:regPanel(a._panel)a:hideUI()if a._callPanelReady~=false then a:panelReady()end if a._dimMusicVolume
then AudioEngine.setMusicVolume(0.35)end end function initLayout(a)a._panel=g.baseJsonUI:new(a:getJsonName())a:
addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:createTabSound())a.
_panel_hero=a._panel:getUIByName("Panel_wujianglihui")a._lb_heroname=a._panel:getUIByName("Label_heroname")if a.
_hasAcceptBtn then a._btn_accept=a._panel:getUIByName("Button_achievement")a._btn_accept:enableTitleStroke(ccc3(0x5c,
0x33,0x20),1,true)a._btn_accept:setVisible(false)end a._btn_complete=a._panel:getUIByName("Button_achievement_finish")a.
_btn_complete:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._btn_complete:setVisible(false)a.label_num1=a._panel:
getUIByName("Label_num1")a.label_num2=a._panel:getUIByName("Label_num2")a.panel_item1=a._panel:getUIByName("Panel_item1"
)a.panel_item2=a._panel:getUIByName("Panel_item2")a.label_level_before=a._panel:getUIByName("Label_level_before")a.
label_level_after=a._panel:getUIByName("Label_level_after")a.label_gold_condition=a._panel:getUIByName("Label_tipe")a.
panel_attr_after=a._panel:getUIByName("Panel_attr_after")a.panel_attr_before=a._panel:getUIByName("Panel_attr_befor")a.
label_attr_all=a._panel:getUIByName("Label_attrs_all")local b=a._attrRowCount or 5 for c=1,b do a["label_attr_name"..c]=
a._panel:getUIByName("Label_attr_name"..c)a["label_attr_before"..c]=a._panel:getUIByName("Label_attr_before"..c)a[
"label_attr_after"..c]=a._panel:getUIByName("Label_attr_after"..c)if a._strokeAttrLabels then g.util.addLabelStroke(a[
"label_attr_name"..c])g.util.addLabelStroke(a["label_attr_before"..c])g.util.addLabelStroke(a["label_attr_after"..c])end
end if a._heroMode=="ctg"then a._btn_type=a._panel:getUIByName("Button_yulan")a._btn_type:enableTitleStroke(ccc3(0x5c,
0x33,0x20),1,true)if a._open2RecordField then a._btn_type:setVisible(a.heroInfo.record[a._open2RecordField]~=1)end a.
image_itemBg=a._panel:getUIByName("Image_item_bg")a.img_bottleEnd=a._panel:getUIByName("Image_bottleend")a.label_num3=a.
_panel:getUIByName("Label_num3")a._lb_copper=a._panel:getUIByName("Label_num4")a._img_copper=a._panel:getUIByName(
"Image_coin")a.panel_bottle=a._panel:getUIByName("Button_level")a.button_back=a._panel:getUIByName("Button_back")a.
_lb_class=a._panel:getUIByName("Label_pinji")a._lb_gift=UIHelper:seekWidgetByName(a._panel,"Label_attr_name_gift")a.
_lb_giftNum=UIHelper:seekWidgetByName(a._panel,"Label_attr_after_gift")a.panelThree=UIHelper:seekWidgetByName(a._panel,"Panel_3")a.
giftRedPoint=UIHelper:seekWidgetByName(a._panel,"Image_redpoint")a.labelUp=UIHelper:seekWidgetByName(a._panel,"Label_up")if a.labelUp then g.util.addLabelStroke(a.
labelUp,ccc3(0x9e,0x29,0x1b))end g.util.addLabelStroke(a.label_level_before)g.util.addLabelStroke(a.label_level_after)if a.
_lb_gift then g.util.addLabelStroke(a._lb_gift)end if a._lb_giftNum then g.util.addLabelStroke(a._lb_giftNum)end g.util.
addLabelStroke(a.label_attr_all)for d=1,6 do a["panel_rank"..d]=a._panel:getUIByName("Panel_effect"..d)a["image_rankBg2"
..d]=a._panel:getUIByName("Image_heartbg2_stone"..d)a["image_rankIcon2"..d]=a._panel:getUIByName("Image_"..d.."l")a[
"image_rankBg3"..d]=a._panel:getUIByName("Image_heartbg3_stone"..d)a["image_rankIcon3"..d]=a._panel:getUIByName("Image_"
..d.."g")if a._floatPanelThree and a.panelThree then a.UIEffectUtil:playFloat(a.panelThree,ccp(0,-5),ccp(0,5),2)end end
a:_initModeExtraUI()if a._rankEffectName then local e=a._rankEffectPos or ccp(70,70)local f=a._rankEffectScale or 1 for
h=1,a.heroInfo[a._rankField]do a.UIEffectUtil:playArmature(a._rankEffectName,nil,e,1,a["panel_rank"..h],0,nil,nil,f)end
end else a.panel_gold_gift=a._panel:getUIByName("Panel_awake_gift")a.label_gift_name=a._panel:getUIByName(
"Label_gift_name")a.label_gift_des=a._panel:getUIByName("Label_gift_des")a:_initModeExtraUI()end local qbSrc=(a._heroMode=="ctg")and a.panel_bottle or a._btn_complete if qbSrc and qbSrc.clone then local qb=qbSrc:clone()local px,py=qbSrc:getPosition()qbSrc:setPosition(ccp(px-95,py))qb:setName("Button_quickTier")qb:setPosition(ccp(px+95,py))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickTierUp()end end)qbSrc:getParent():addChild(qb,10)qb:setVisible(false)a.btn_quickTier=qb end end _B(_M,
"_initModeExtraUI",2,"initBottle",6960,"setSmokeScale",3731,"updateSmoke",7211)function hideUI(a)a.select_level=a.
heroInfo[a._levelField]+1 a:initSlot()if a._heroMode~="ctg"then a:initJieItem()end a:updateMaterials()a:updateValue()if
a._heroMode~="ctg"then a:updateJieItem()end end _B(_M,"reOpen",827)function showFinished(a)super.showFinished(a)if a.
_hasResourceUI then a:addResourceUI()end a:addLihuiSprite()if a._hasMoWang then a:addMoWangTX(a)end end _B(_M,"initSlot"
,4345)function initJieItem(a)local b=a.HeroPurpleGoldJieItem or a.HeroGoldJieItem if not b then return end for c=1,3 do
local d=b:new()a["panel_rank"..c]:addChild(d,0)local e=a["panel_rank"..c]:getSize()d:setAnchorPoint(ccp(0.5,0.5))d:
setPosition(ccp(e.width/2,e.height/2))if a._jieItemScale then d:setScale(a._jieItemScale)end a["item_jie"..c]=d end end
function addLihuiSprite(a)a.armature=a.LihuiSprite:new()a.armature:addFazhen()a.armature.fazhen:setPosition(ccp(0,29))a.
armature:setId(a.heroInfo:getLihuiId())if a._lihuiFixedScale then a.armature:setPositionY(-20)a.armature:setScale(a.
_lihuiFixedScale)else a.armature:setScale(a.heroInfo.record.zoom or 1)end a._panel_hero:addChild(a.armature)end function
_isTierMax(a)return a.heroInfo[a._isMaxMethod](a.heroInfo)end function _getRankAndLevel(a)return a.heroInfo[a.
_getRankLevelMethod](a.heroInfo)end function _getNextRankAndLevel(a)return a.heroInfo[a._getNextRankLevelMethod](a.
heroInfo)end function updateLihuiSprite(a,b)local c=(a._heroMode=="ctg")and(b or a:_isTierMax())or a:_isTierMax()if c
then if a.armature then a.armature:dispose()a.armature:removeFromParentAndCleanup(true)a.armature=nil end a.armature=nil
a:addLihuiSprite()end end function _getUpReader(a)return g.databaseManager[a._upReaderKey]end function _getUpReaderRow(a
,b)return a:_getUpReader():getRowById(b)end function _getCurReaderId(a)local b=g.mainData.userdata.currentConfig[a.
_configNumKey]return a.heroInfo[a._rankField]*b[2]+a.select_level end function updateMaterials(a)if a:_isTierMax()then a
.panel_item1:setVisible(false)a.label_num1:setVisible(false)a.panel_item2:setVisible(false)a.label_num2:setVisible(false
)if a._lb_copper then a._lb_copper:setVisible(false)end if a._img_copper then a._img_copper:setVisible(false)end return
end local b=a:_getCurReaderId()a.is_less=false if b then local c=a:_getUpReaderRow(b)local d=c["cost1"]and c["cost1"][1]
or nil local e=a._cost1BaseColor or ccc3(0xce,0xba,0xad)local f=a._cost2BaseColor or ccc3(0xce,0xba,0xad)local h=d and((
a._heroMode=="ctg")and(d[2]and d[3]>0)or(d[1]==g.priceTypeConst.ITEM))if h then local i=ccc3(e.r,e.g,e.b)local j,k=d[2],
d[3]a["slot_item1"]:addContent(j)local l=g.mainData.bagData:getNumByTempId(j)if l<k then i=ccc3(0xdc,0x37,0x37)a.is_less
=true end a.label_num1:setText(string.format("%s/%s",l,k))if a._hasBottle then a.label_bottle:setText(string.format(
"%s/%s",l,k))a.label_bottle:setColor(ccc3(0xff,0xd8,0x20))a:setSmokeScale(l/k)end a["panel_item1"]:setVisible(true)a.
label_num1:setVisible(true)a.label_num1:setColor(i)else a.panel_item1:setVisible(false)a.label_num1:setVisible(false)end
local m=c["cost2"]and c["cost2"][1]or nil local n=m and((a._heroMode=="ctg")and(m[2]and m[3]>0)or true)if n then local o
=ccc3(f.r,f.g,f.b)local p,q=m[2],m[3]a["slot_item2"]:addContent(p)local r=g.mainData.bagData:getNumByTempId(p)if r<q
then o=ccc3(0xdc,0x37,0x37)a.is_less=true end a.label_num2:setText(string.format("%s/%s",r,q))a["panel_item2"]:
setVisible(true)a.label_num2:setVisible(true)a.label_num2:setColor(o)else a.panel_item2:setVisible(false)a.label_num2:
setVisible(false)end if a._coinField and a._img_copper and a._lb_copper then local s=c[a._coinField]if s and s>0 then a.
_img_copper:setVisible(true)a._lb_copper:setVisible(true)a._lb_copper:setText(s)else a._img_copper:setVisible(false)a.
_lb_copper:setVisible(false)end end else a.panel_item1:setVisible(false)a.label_num1:setVisible(false)a.panel_item2:
setVisible(false)a.label_num2:setVisible(false)if a._img_copper then a._img_copper:setVisible(false)end if a._lb_copper
then a._lb_copper:setVisible(false)end end if a.select_level==a.heroInfo[a._levelField]+1 then if a.is_less then a.
_btn_complete:setTitleText(lang("ui_203"))else a._btn_complete:setTitleText(lang(a._upBtnLangKey or"translate_3164"))end
end if a._setCanUpMethod and a[a._setCanUpMethod]then a[a._setCanUpMethod](a,true)end end function _setCanTierUp(a,b)if
a._hasBottle then if b then local c=g.mainData.userdata.currentConfig[a._configNumKey]local d=a.select_level==c[2]a.
_btn_complete:setVisible(d)a.panel_item1:setVisible(d)a.panel_item2:setVisible(d)a.image_itemBg:setVisible(d)a.
panel_bottle:setVisible(not d)a.label_bottle:setVisible(not d)a.img_bottleEnd:setVisible(not d)else a._btn_complete:
setVisible(false)a.panel_item1:setVisible(false)a.panel_item2:setVisible(false)a.image_itemBg:setVisible(false)a.
panel_bottle:setVisible(false)a.label_bottle:setVisible(false)a.img_bottleEnd:setVisible(false)end else if b then a.
panel_item1:setVisible(true)a.image_itemBg:setVisible(true)a.label_num3:setVisible(false)else a._btn_complete:
setVisible(false)a.panel_item1:setVisible(false)a.panel_item2:setVisible(false)a.image_itemBg:setVisible(false)a.
panel_bottle:setVisible(false)a.label_num3:setVisible(false)end end end function updateValue(a)a._lb_heroname:setText(a.
heroInfo:getName())if a._lb_class then a._lb_class:setText("")end local b=a.heroInfo.record["init_quality"]local c=ccc3(
g.qualityColourConst.getColourByQualityId(b))a._lb_heroname:setColor(c)if a._strokeQualityThreshold then local d=a.
_strokeQualityColor or ccc3(0x66,0x2f,0x03)if b==a._strokeQualityThreshold then g.util.addLabelStroke(a._lb_heroname,d,2
)elseif a._heroMode=="ctg"then g.util.addLabelStroke(a._lb_heroname,d,0)end end local e,f=a:_getRankAndLevel()local h,i=
a:_getNextRankAndLevel()a.is_level_up=i>f if a:_isTierMax()then a.label_level_before:setText(lang(a._maxLevelLangKey))
else a.label_level_before:setText(string.format(lang(a._levelFmtLangKey),e,f))end if a._heroMode=="ctg"then for j=1,6 do
if e<j-1 then a["image_rankBg3"..j]:setOpacity(255)elseif e==j-1 then a["image_rankBg3"..j]:setOpacity(255*(1-f/12))else
a["image_rankBg3"..j]:setOpacity(0)end end a:updateAttrValue()a:updateDes()if a.giftRedPoint and a._giftRedPointMethod
then a.giftRedPoint:setVisible(a._proxy[a._giftRedPointMethod](a._proxy,a.heroInfo))end else a:_updateNonCtgRankIcons(e)
a:updateAttrValue()a:updateDes()a:updateGift()end end _B(_M,"_updateNonCtgRankIcons",36)function updateGift(a)if a:
_isTierMax()then a.panel_gold_gift:setVisible(false)return end local b,c=a.heroInfo[a._getNextGiftMethod](a.heroInfo)if
b then local d=g.databaseManager.herogiftReader:getRowById(b)a.panel_gold_gift:setVisible(true)a.label_gift_name:
setText(string.format(lang(a._giftFmtLangKey),d["name"],c))a.label_gift_des:setText(d["des"])else a.panel_gold_gift:
setVisible(false)end end function _getHeroTierAttr(a,b,c)return a[a._utilField]:getAttr(a.heroInfo,b,c)end function
_formatExtraAllAttrSuffix(a,b,c,d)return"",""end function updateAttrValue(a)if a:_isTierMax()then a:updateAttrLayer()a.
label_attr_all:setText("")if a._lb_gift then a._lb_gift:setText("")end if a._lb_giftNum then a._lb_giftNum:setText("")
end return end local b=g.mainData.userdata.currentConfig[a._configNumKey]local c=a:_getNextRankAndLevel()local d,e=b[1],
b[2]if c>=d then a.label_level_after:setText(lang(a._maxLevelLangKey))elseif a.select_level==e then a.label_level_after:
setText(string.format(lang(a._levelFmtLangKey),a.heroInfo[a._rankField]+1,0))else a.label_level_after:setText(string.
format(lang(a._levelFmtLangKey),c,a.select_level))end local f=a:_getCurReaderId()local h=a:_getUpReaderRow(f)if a.
_giftPointField and a._lb_giftNum then local i=h[a._giftPointField]a._lb_giftNum:setText(i and("+"..i)or"")if a._lb_gift
then a._lb_gift:setVisible(i and true)end end local j=h[a._allAttrsField or"gold_attrs_all"]or{}if#j>0 then a.
panel_attr_before:setVisible(false)a.panel_attr_after:setVisible(false)local k,l=a:_formatExtraAllAttrSuffix(f,b,h)local
m=k..lang("translate_1773")local n=#j for o,p in pairs(j)do local q=g.databaseManager.affixReader:getName(p[1])m=m..q..
": "..p[2]if o<n then m=m.."\n"end end a.label_attr_all:setText(m..l)local r,s=a:_getRankAndLevel()local t,u=a:
_getHeroTierAttr(r,s)a.attrMap_before=u local v,w=a:_getNextRankAndLevel()a.attrMap_after=a:_getHeroTierAttr(v,w)else a:
updateAttrLayer()end end function updateAttrLayer(a)a.panel_attr_before:setVisible(true)a.label_attr_all:setText("")
local b,c=a:_getRankAndLevel()local d,e=a:_getHeroTierAttr(b,c)a.attrMap_before=e local f=a._attrRowCount or 5 local h=a
._specialAttrLangKey if a:_isTierMax()then a.label_level_after:setText(" ")a.panel_attr_after:setVisible(false)a._panel:
getUIByName("Image_jiantou1"):setVisible(false)for i=1,f do local j=d[i]if j then local k,l=j[1],j[2]local m,n if h and
k==9999999 then m=lang(h)n=l else m=g.databaseManager.affixReader:getName(k)n=g.databaseManager.affixReader:
getShowValue(k,l)end a["label_attr_name"..i]:setText(m)a["label_attr_before"..i]:setText(n)else a["label_attr_name"..i]:
setText("")a["label_attr_before"..i]:setText("")end end return end a.panel_attr_after:setVisible(true)local o=a:
_getHeroTierAttr(b,a.select_level)a.attrMap_after=o for p=1,f do local q=o[p]local r=a._panel:getUIByName(
"Image_jiantou2_"..p)if q then local s,t=q[1],q[2]if h and s==9999999 then a["label_attr_after"..p]:setText(t)a[
"label_attr_name"..p]:setText(lang(h))local u=e[s]a["label_attr_before"..p]:setText(u and u or"0")else a[
"label_attr_after"..p]:setText(g.databaseManager.affixReader:getShowValue(s,t))a["label_attr_name"..p]:setText(g.
databaseManager.affixReader:getName(s))local v=e[s]if v then a["label_attr_before"..p]:setText(g.databaseManager.
affixReader:getShowValue(s,v))else a["label_attr_before"..p]:setText("0")end end r:setVisible(true)else a[
"label_attr_name"..p]:setText("")a["label_attr_before"..p]:setText("")a["label_attr_after"..p]:setText("")r:setVisible(
false)end end end function updateDes(a)local b=function(b)if a._setCanUpMethod and a[a._setCanUpMethod]then a[a.
_setCanUpMethod](a,b)else a._btn_complete:setVisible(b)end if a.btn_quickTier then a.btn_quickTier:setVisible(b)end end if a:_isTierMax()then a.label_gold_condition:setText(
lang(a._condMaxLangKey))b(false)if a._img_manjie then a._img_manjie:setVisible(true)end else local c=a._prereqMaxMethod
or"isDarkGoldMax"if a.heroInfo[c](a.heroInfo)then if a.select_level>a.heroInfo[a._levelField]+1 then b(false)elseif a:
_checkEvolveLimit(b)then a.label_gold_condition:setText("")b(true)end else a.label_gold_condition:setText(lang(a.
_condPrereqLangKey))b(false)end if a._img_manjie then a._img_manjie:setVisible(false)end end end _B(_M,
"_checkEvolveLimit",102)function updateJieItem(a)if a:_isTierMax()then if a._amature then a._amature:getAnimation():
stop()a._amature:removeFromParentAndCleanup(true)a._amature=nil end return end local b=g.mainData.userdata.currentConfig
[a._configNumKey]local c=a.heroInfo[a._rankField]*b[2]for d=1,8 do local e=a["item_jie"..(a.heroInfo[a._rankField]+1)]
local f=a:_getUpReaderRow(c+d)if d<=a.heroInfo[a._levelField]then e:setImageBallGray(false,d)e:setData({},d)elseif d==a.
select_level then local h=f["gold_attrs"]local i=false if#h<=0 then h=f["gold_attrs_all"]i=true end e:setData(h,d,i)e:
setImageBallGray(true,d)if a._amature then a._amature:getAnimation():stop()a._amature:removeFromParentAndCleanup(true)a.
_amature=nil end if a._jieHintEffectName then a._amature=a.UIEffectUtil:playArmature(a._jieHintEffectName,nil,POSITION8[
d],1,a["panel_rank"..(a.heroInfo[a._rankField]+1)],5)a._amature:setAnchorPoint(ccp(1,1))a._amature:setRotation(d*45+90)
elseif e.setChosen then e:setChosen(false)e:setChosen(true,d)end else e:setData({},d)e:setImageBallGray(true,d)end end
end function onBagChange(a)a:updateMaterials()if a._bagChangeSyncOperate then a:setCanOperate(a.isCanOperate)end end
function setCanOperate(a,b)if a.btn_quickTier and b~=nil then a.btn_quickTier:setTouchEnabled(b)end if a._simpleOperate then a._btn_complete:setTouchEnabled(b)return end if b==nil then return
end a.isCanOperate=b if a._hasBottle and a._btn_complete then a._btn_complete:setTouchEnabled(b)end if a.button_back
then a.button_back:setTouchEnabled(b)end if a.panel_bottle then a.panel_bottle:setTouchEnabled(b)end end function
playUpLevelEffect(a,b)local c=a.heroInfo[a._levelField]local d=a.heroInfo[a._rankField]local e=(c==0)and a["panel_rank"
..d]or a["panel_rank"..(d+1)]local f,g if a._heroMode=="ctg"then f=a._levelEffectPos or ccp(70,70)g=1.8 else local h=a.
_useDarkBurst and POSITION_BURST8_DARK or POSITION_BURST8 f=(c==0)and h[8]or h[c]end AudioEngine.playEffectByID(540)a.
UIEffectUtil:playArmatureOnce("anjinTX_dianliang1",nil,f,1,e,1,nil,nil,g)a.UIEffectUtil:delayDoCallback(e,10,function()a
.FormationTipUtil:showFcTip()a:setCanOperate(true)if b then b()end end)end function playUpRankEffect(a,b)local c=a[
"panel_rank"..a.heroInfo[a._rankField]]local d=a._useDarkBurst and POSITION_BURST8_DARK or POSITION_BURST8 local e=(a.
_heroMode=="ctg")and(a._levelEffectPos or ccp(70,70))or d[8]local f=a._rankBurstPos or ccp(70,70)local g=(a._heroMode==
"ctg")and 1.2 or nil AudioEngine.playEffectByID(541)a.UIEffectUtil:playArmatureOnce("anjinTX_dianliang1",nil,e,1,c,0,
function()local d=a["panel_rank"..a.heroInfo[a._rankField]]AudioEngine.playEffectByID(542)a.UIEffectUtil:
playArmatureOnce("anjinTX_dianliang2",nil,f,1,d,0,function()if b then b()end end)a.UIEffectUtil:delayDoCallback(c,45,
function()a:_onRankEffectAfter45(d)end)end,nil,g)a.UIEffectUtil:delayDoCallback(c,10,function()if a._heroMode~="ctg"then
local b=a["item_jie"..a.heroInfo[a._rankField]]if b and b.setImageBallGray then b:setImageBallGray(false,8)end end end)
end function _onRankEffectAfter45(a,b)if a._heroMode=="ctg"and a._rankEffectName then a.UIEffectUtil:playArmature(a.
_rankEffectName,nil,a._rankEffectPos or ccp(70,70),1,b,0,nil,nil,a._rankEffectScale or 1)end end function
_showUpTierOkPanel(a)local b={heroInfo=a.heroInfo,attr_before=a.attrMap_before_temp,attr_after=a.attrMap_after_temp,}g.
moduleManager.open(g.panelNameConst[a._okPanelNameKey],b)a:setCanOperate(true)end function onButtonYulan(a)g.
moduleManager.open(g.panelNameConst[a._yulanPanelNameKey],a.heroInfo)end function _onButtonTierUp(a)if a.
_open2RecordField and a._open3RecordField then local b=a:_getCurReaderId()if a.heroInfo.record[a._open2RecordField]==1
and a.heroInfo.record[a._open3RecordField]<b then g.alertSuspend:showAlert(lang("ui_666"))return end end a.
attrMap_before_temp=a.attrMap_before a.attrMap_after_temp=a.attrMap_after local c=function(b)a:updateValue()if a.
_heroMode~="ctg"then a:updateJieItem()end if a._heroMode=="ctg"then a:updateLihuiSprite(b)else a:updateLihuiSprite()end
if a._refreshMaterialsAfterUp~=false then a:updateMaterials()end if a._bagChangeSyncOperate then a:setCanOperate(a.
isCanOperate)end end local d if a.is_level_up then d=function()a.select_level=a.heroInfo[a._levelField]+1 a:
playUpLevelEffect(c)end else d=function()a.select_level=a.heroInfo[a._levelField]+1 a:playUpRankEffect(function()if a.
_showOkMethod and a[a._showOkMethod]then a[a._showOkMethod](a)else a:_showUpTierOkPanel()end c(true)end)end end if a.
_proxy[a._sendUpMethod](a._proxy,a.heroInfo,d)then a:setCanOperate(false)elseif not a._simpleOperate then a:
setCanOperate(true)end end function onQuickTierUp(a)if a._quickTier then return end if not a.heroInfo or a:_isTierMax()then return end a._quickTier=true a._quickTierSteps=0 a:setCanOperate(false)local function done()local n=a._quickTierSteps or 0 a._quickTier=false if not tolua.isnull(a._panel)then a:setCanOperate(true)a.select_level=a.heroInfo[a._levelField]+1 a:updateValue()if a._heroMode~="ctg"then a:updateJieItem()end if a._heroMode=="ctg"then a:updateLihuiSprite(true)else a:updateLihuiSprite()end if a._refreshMaterialsAfterUp~=false then a:updateMaterials()end end if n>0 then g.alertSuspend:showAlert("Đã tăng cấp nhanh +"..n.." bậc!")end end local function step()if tolua.isnull(a._panel)or not a.heroInfo or a:_isTierMax()or a._quickTierSteps>=50 then done()return end a.select_level=a.heroInfo[a._levelField]+1 if a._open2RecordField and a._open3RecordField then local b=a:_getCurReaderId()if a.heroInfo.record[a._open2RecordField]==1 and a.heroInfo.record[a._open3RecordField]<b then if a._quickTierSteps==0 then g.alertSuspend:showAlert(lang("ui_666"))end done()return end end local ok=a._proxy[a._sendUpMethod](a._proxy,a.heroInfo,function()a._quickTierSteps=(a._quickTierSteps or 0)+1 if not tolua.isnull(a._panel)then a.select_level=a.heroInfo[a._levelField]+1 a:updateValue()if a._heroMode~="ctg"then a:updateJieItem()end if a._refreshMaterialsAfterUp~=false then a:updateMaterials()end end step()end)if not ok then done()end end step()end function _openItemGuideByCostKey(a,b)local c=a:_getCurReaderId()if c then local d=a:
_getUpReaderRow(c)local e=d[b]or{}if e[1]and e[1][2]and(a._heroMode=="ctg"or e[1][1]==g.priceTypeConst.ITEM)then g.
moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=e[1][2]})end end end function onPanelItem1(a)a:
_openItemGuideByCostKey("cost1")end function onPanelItem2(a)a:_openItemGuideByCostKey("cost2")end function onPanelAttr(a
,b)local c={rank=b,heroInfo=a.heroInfo}if a._attrGiftMapField then c.gift_id=a.heroInfo.heroAttrInfo[a._attrGiftMapField
][b]end g.moduleManager.open(g.panelNameConst[a._attrPanelNameKey],c)end function createTabSound(a)local b={Button_back=
g.soundConst.SOUND_UI_NORMAL_BACK,Button_achievement_finish=g.soundConst.SOUND_UI_NORMAL_CLICK,Button_yulan=g.soundConst
.SOUND_UI_NORMAL_CLICK,Panel_item1=g.soundConst.SOUND_CHAT_SEND_BTN,Panel_item2=g.soundConst.SOUND_CHAT_SEND_BTN,}local
c=(a._heroMode=="ctg")and 6 or 3 for d=1,c do b["Panel_effect"..d]=g.soundConst.SOUND_CHAT_SEND_BTN end if a._heroMode==
"ctg"then b["Button_gift"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Panel_item3"]=g.soundConst.SOUND_CHAT_SEND_BTN end
return b end function createEventTable(a)local b={Button_back=function()a:close()end,Button_yulan=function()a:
onButtonYulan()end,Panel_item1=function()a:onPanelItem1()end,Panel_item2=function()a:onPanelItem2()end,}local c=(a.
_heroMode=="ctg")and 6 or 3 for d=1,c do b["Panel_effect"..d]=function()a:onPanelAttr(d)end end if a._heroMode=="ctg"
then b["Button_level"]=function()a[a._onButtonUpMethod](a)end b["Button_gift"]=function()g.moduleManager.open(g.
panelNameConst[a._giftPanelNameKey],{a.heroInfo})end else b["Button_achievement_finish"]=function()a[a._onButtonUpMethod
](a)end end return b end end)_R("ui/tierPromotion/BasePurpleDarkGoldPanel",function(...)module(...,_SU"BasePanel",_PS)
arm=nil is_level_up=nil select_level=nil _tierMode="purple"POSITION8={ccp(63.88,65.67),ccp(65.24,69.60),ccp(71.68,70.04)
,ccp(73.91,68.74),ccp(74.64,62.07),ccp(70.63,61.19),ccp(67.52,60.87),ccp(64.93,61.31),}POSITION_BURST8={ccp(47,55),ccp(
65,109),ccp(41,91),ccp(34,73),ccp(85,48),ccp(108,64),ccp(99,92),ccp(74,66),}POSITION_BURST8_DARK={ccp(53,102),ccp(84,102
),ccp(105,79),ccp(107,49),ccp(84,24),ccp(51,24),ccp(31,49),ccp(31,79),}function _getProxy(a)local b=a._proxyField if b
and a[b]then return a[b]:ins()end return nil end function _getResList(a)if a._resList then return a._resList end if a.
_tierMode=="purple"then return{"common/zijin_baoshiTX","common/zijin_xuanwoTX","common/zijinpingTX_yan",
"common/zijin_mowangTX1","common/anjinTX_dianliang2","common/anjinTX_dianliang1","common/fushi_xin",}end return{}end
function loadRes(a)for b,c in ipairs(a:_getResList())do g.assetManager:loadRes(c)end end function removeRes(a)for b,c in
ipairs(a:_getResList())do g.assetManager:removeRes(c)end end _B(_M,"regNote",5029,"removeNote",4437)function
removeLihuiSprite(a)local b=a._useArmatureField and a.armature or a.armBg if b then b:dispose()if b:getParent()then b:
removeFromParentAndCleanup(true)end if a._useArmatureField then a.armature=nil else a.armBg=nil end end end function
dispose(a)a:removeNote()a:removeRes()if a._effect_util then a._effect_util:dispose()a._effect_util=nil end if a.
_tierMode=="dark_gold"then if a.armBg then a.armBg:dispose()a.armBg:removeFromParentAndCleanup(true)a.armBg=nil end if a
._spine_bg then a._spine_bg:dispose()a._spine_bg:removeFromParentAndCleanup(true)a._spine_bg=nil end a.is_level_up=nil a
.arm=nil a.callback=nil if a._canUpField then a[a._canUpField]=nil end super.dispose(a)return end if a._spine_bg then a.
_spine_bg:dispose()end a._spine_bg=nil a.select_level=nil a.is_level_up=nil a:removeLihuiSprite()if a.arm and a.arm[
"formationPos"]~=nil and a._closeFormationNoteKey then sendNotification(g.noteConst[a._closeFormationNoteKey])end if a.
callback then a.callback()end super.dispose(a)end function clear(a)a:removeNote()a:removeRes()if a.armBg then a.armBg:
dispose()a.armBg:removeFromParentAndCleanup(true)end a.armBg=nil if a._spine_bg then a._spine_bg:dispose()a._spine_bg:
removeFromParentAndCleanup(true)end a._spine_bg=nil a.is_level_up=nil a.arm=nil a.callback=nil if a._canUpField then a[a
._canUpField]=nil end super.clear(a)end function ctor(a,b,c)super.ctor(a,b,c)if type(c)~="table"or type(c[1])~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end a._proxy=a:_getProxy()if a._tierMode==
"dark_gold"then a.arm=c[1]a.callback=c[2]a:_preInitState(c)a:loadRes()a:initLayout()a:initData()a:regNote()if a.
_useMasterLevel then a.master_level=a:getMasterLevel()end if a._callPanelReady~=false then a:panelReady()end return end
a:regNote()a:loadRes()a.arm=c[1]a.callback=c[2]or a.callback a:initLayout()if a._hasBottle then a:initBottle()end if a.
_hasSuitStar then a:initSuitStar()end if a._useEffectUtil~=false and a.ArmSucessEffectUtil then a._effect_util=a.
ArmSucessEffectUtil:new()a._effect_util:regPanel(a._panel)end a:hideUI()a:panelReady()end _B(_M,"_preInitState",36)
function _getHeroMountNode(a)return a._usePanelHero and a._panel_hero or a.panel_arm end function initLayout(a)a._panel=
g.baseJsonUI:new(a:getJsonName())a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:
addTouchBeginSoundMap(a:createTabSound())if a._tierMode=="dark_gold"then a:_initDarkGoldLayout()return end if a.
_usePanelHero then a._panel_hero=a._panel:getUIByName("Panel_wujianglihui")else a.panel_arm=a._panel:getUIByName(
"Panel_wujianglihui")end a._lb_heroname=a._panel:getUIByName("Label_heroname")a._btn_complete=a._panel:getUIByName(
"Button_achievement_finish")a._btn_complete:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._btn_complete:setVisible(
false)if a._typeBtnName then a._btn_type=a._panel:getUIByName(a._typeBtnName)if a._btn_type then a._btn_type:
enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)end end a.label_num1=a._panel:getUIByName("Label_num1")a.label_num2=a.
_panel:getUIByName("Label_num2")a.panel_item1=a._panel:getUIByName("Panel_item1")a.panel_item2=a._panel:getUIByName(
"Panel_item2")if a._slotCount==3 then a.panel_item3=a._panel:getUIByName("Panel_item3")end a.image_itemBg=a._panel:
getUIByName("Image_item_bg")a.label_level_before=a._panel:getUIByName("Label_level_before")a.label_level_after=a._panel:
getUIByName("Label_level_after")a.label_gold_condition=a._panel:getUIByName("Label_tipe")if a._tierMode=="purple"then a.
panel_gold_gift=a._panel:getUIByName("Panel_awake_gift")a.label_gift_name=a._panel:getUIByName("Label_gift_name")a.
label_gift_des=a._panel:getUIByName("Label_gift_des")end a.panel_attr_after=a._panel:getUIByName("Panel_attr_after")a.
panel_attr_before=a._panel:getUIByName("Panel_attr_befor")a.label_attr_all=a._panel:getUIByName("Label_attrs_all")a.
img_bottleEnd=a._panel:getUIByName("Image_bottleend")a.label_num3=a._panel:getUIByName("Label_num3")a._lb_copper=a.
_panel:getUIByName("Label_num4")a._img_copper=a._panel:getUIByName(a._copperImgName or"Image_coin")a.panel_bottle=a.
_panel:getUIByName(a._bottleWidgetName or"Image_panel")a.button_back=a._panel:getUIByName("Button_back")if a._hasImgType
then a.imgType=a._panel:getUIByName("Image_typenow")end a._lb_class=a._panel:getUIByName("Label_pinji")for b=1,5 do a[
"label_attr_name"..b]=a._panel:getUIByName("Label_attr_name"..b)a["label_attr_before"..b]=a._panel:getUIByName(
"Label_attr_before"..b)a["label_attr_after"..b]=a._panel:getUIByName("Label_attr_after"..b)if a._strokeAttrLabels then g
.util.addLabelStroke(a["label_attr_name"..b])g.util.addLabelStroke(a["label_attr_before"..b])g.util.addLabelStroke(a[
"label_attr_after"..b])end end if a._tierMode=="purple"then g.util.addLabelStroke(a.label_num3,ccc3(0x89,0x38,0x10))for
c=1,3 do a._panel:getUIByName("Image_stone"..c):setVisible(false)a["panel_rank"..c]=a._panel:getUIByName("Panel_effect"
..c)a["image_rankBg"..c]=a.UIEffectUtil:playArmature("zijin_xuanwoTX",nil,ccp(74,70),1,a["panel_rank"..c],0,nil,nil,0.8)
a["image_rankBg2"..c]=a._panel:getUIByName("Image_heartbg2_stone"..c)a["image_rankBg3"..c]=a._panel:getUIByName(
"Image_heartbg3_stone"..c)a["image_rank"..c]=a.UIEffectUtil:playArmature("fushi_xin",nil,ccp(74,70),1,a["panel_rank"..c]
,0,nil,nil,0.9)end for d=1,a.arm["purpleGold_rank"]do local e=a["panel_rank"..d]a.UIEffectUtil:playArmature(
"zijin_baoshiTX",nil,ccp(74,75),1,e,0,nil,nil,0.9)end else a._lb_gift=a._panel:getWidgetByName("Label_attr_name_gift")
and a._panel:getUIByName("Label_attr_name_gift")or nil a._lb_giftNum=(a._panel:getWidgetByName("Label_attr_after_gift")
and a._panel:getUIByName("Label_attr_after_gift"))or(a._panel:getWidgetByName("Label_attr_gift")and a._panel:
getUIByName("Label_attr_gift"))or nil a.panelThree=(a._panel:getWidgetByName("Panel_3")and a._panel:getUIByName(
"Panel_3"))or(a._panel:getWidgetByName("Panel_three")and a._panel:getUIByName("Panel_three"))or nil a.giftRedPoint=a.
_panel:getWidgetByName("Image_redpoint")and a._panel:getUIByName("Image_redpoint")or nil a.labelUp=a._panel:getUIByName(
"Label_up")g.util.addLabelStroke(a.labelUp,ccc3(0x9e,0x29,0x1b))g.util.addLabelStroke(a.label_level_before)g.util.
addLabelStroke(a.label_level_after)if a._lb_gift then g.util.addLabelStroke(a._lb_gift)end if a._lb_giftNum then g.util.
addLabelStroke(a._lb_giftNum)end g.util.addLabelStroke(a.label_attr_all)a:_initCtgExtraUI()for f=1,3 do a["panel_rank"..
f]=a._panel:getUIByName("Panel_effect"..f)a["image_rankBg2"..f]=a._panel:getUIByName("Image_heartbg2_stone"..f)if a.
_hasRankIcon2~=false then a["image_rankIcon2"..f]=a._panel:getUIByName("Image_"..f.."l")end a["image_rankBg3"..f]=a.
_panel:getUIByName("Image_heartbg3_stone"..f)a["image_rankIcon3"..f]=a._panel:getUIByName("Image_"..f.."g")if a.
_floatPanelThree then a.UIEffectUtil:playFloat(a.panelThree,ccp(0,-5),ccp(0,5),2)end end if a._rankEffectName then local
h=a._rankEffectPos or ccp(70,70)local i=a._rankEffectScale or 1 for j=1,a.arm[a._rankField]do a.UIEffectUtil:
playArmature(a._rankEffectName,nil,h,1,a["panel_rank"..j],0,nil,nil,i)end end if a._bgEffectName and a.panelBgEffect
then a.UIEffectUtil:playArmature(a._bgEffectName,nil,ccp(362,247),1,a.panelBgEffect)end end local qbSrc=(a._tierMode=="ctg")and a.panel_bottle or a._btn_complete if qbSrc and qbSrc.clone then local qb=qbSrc:clone()local px,py=qbSrc:getPosition()qbSrc:setPosition(ccp(px-95,py))qb:setName("Button_quickTier")qb:setPosition(ccp(px+95,py))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickTierUp()end end)qbSrc:getParent():addChild(qb,10)qb:setVisible(false)a.btn_quickTier=qb end end _B(_M,"_initCtgExtraUI",
2,"_initDarkGoldLayout",2,"initBottle",6960)function initSuitStar(a)a.starOn1=a._panel:getUIByName("Image_skill_light_1"
)a.starOff1=a._panel:getUIByName("Image_skill_dark_1")a.starOn2=a._panel:getUIByName("Image_skill_light_2")a.starOff2=a.
_panel:getUIByName("Image_skill_dark_2")a:updateSuitSkillStar()end function updateSuitSkillStar(a)local b=a.
_suitAfterField or"after_purpleGold"local c=a._suitSkillIdField or"purpleGoldsuit_skill_id"local d=a._suitMinQuality or
9 local e=g.itemFactory:getRecord(a.arm.dbItem[b])local f={}if a.arm.formationPos then local h=g.mainData.
heroFormationData:getArmInfo(a.arm.formationPos)for i=1,4 do local j=h:getArm(i)if j then table.insert(f,{dbItem=j.
dbItem})end end end local k=e[c]local l=0 for m,n in ipairs(f)do if n.dbItem[c]==k and n.dbItem.quality>=d then l=l+1
end end local o=g.databaseManager.suitReader:getRowById(k)for p,q in ipairs(o.lock_num)do a["starOn"..p]:setVisible(q<=l
)a["starOff"..p]:setVisible(q>l)end end _B(_M,"setSmokeScale",3731,"updateSmoke",7211)function onBottle(a)AudioEngine.
playEffectByID(564)a.bottleState=2 a:setCanOperate(false)a.effect:playAnimation(a.doudongName,false)if a.smokeScale*100
>=20 then a.smoke:setVisible(true)a.smoke:playAnimation("zijinpingTX_yanwu"..a.smokeId.."_doudong",false)else a.smoke:
setVisible(false)end local b=function()local b=function()a.bottleState=1 a:updateSmoke()AudioEngine.playEffectByID(561)a
.UIEffectUtil:playArmature("zijinpingTX_yan",nil,ccp(-360,200),1,a.panel_bottle,1,function()a:onButtonPurpleGold()end,
nil,1,1,0.8)end if a.smokeScale*100>=100 then a.effect:playAnimation("pen",false)a.UIEffectUtil:delayDoCallback(a.
panel_bottle,30,b)a.bottleState=3 else a:setCanOperate(true)a.bottleState=1 a:onButtonPurpleGold()a.effect:
playAnimation("daiji",true)if a.smokeScale*100<20 then a.smoke:setVisible(false)else a.smoke:setVisible(true)a.smoke:
playAnimation("zijinpingTX_yanwu"..a.smokeId.."_changtai",true)end end end a.UIEffectUtil:delayDoCallback(a.panel_bottle
,30,b)end function hideUI(a)a.select_level=a.arm[a._levelField]+1 a:initSlot()if a._tierMode=="purple"then a:
initJieItem()end a:updateMaterials()a:updateValue()if a._tierMode=="purple"then a:updateJieItem()end end function
reOpen(a)a:updateMaterials()a:updateValue()if a._tierMode=="purple"then a:updateJieItem()end end function showFinished(a
)super.showFinished(a)a:addArmBg()if a._tierMode=="purple"then a:addMoWangTX(a)end end function initJieItem(a)local b=a.
HeroPurpleGoldJieItem or a.HeroDarkGoldJieItem or a.HeroGoldJieItem if not b then return end for c=1,3 do local d=b:new(
)a["panel_rank"..c]:addChild(d,0)local e=a["panel_rank"..c]:getSize()d:setAnchorPoint(ccp(0.5,0.5))d:setPosition(ccp(e.
width/2,e.height/2))if a._jieItemScale then d:setScale(a._jieItemScale)end a["item_jie"..c]=d end end function initSlot(
a)local b=a._slotCount or 2 for c=1,b do local d=a.HeroProgressItemSlot:new()d:regUi(a["panel_item"..c])a["slot_item"..c
]=d end end function addArmBg(a)a.armBg=a.BaseItemBigIcon:new()if a._armBgUseTemplateId then a.armBg:setTemplateId(a.arm
["dbItem"]["id"])else a.armBg:setItemInfo(a.arm)end local b=a:_getHeroMountNode()or UIHelper:seekWidgetByName(a._panel,
"Panel_peishi")or UIHelper:seekWidgetByName(a._panel,"Panel_icon")or UIHelper:seekWidgetByName(a._panel,"Panel_treasure"
)or a._panel if b then b:addChild(a.armBg,1)end if a._armBgPosY~=nil then a.armBg:setPosition(ccp(0,a._armBgPosY))end a.
armBg:playFloat()end function addMoWangTX(a)local b=a:_getHeroMountNode()a.UIEffectUtil:delayDoCallback(b,60*5,function(
)local c=a.arm:getPurpleGoldRankAndLevel()local d=c+1 if d>3 then d=3 end a.UIEffectUtil:playArmature("zijin_mowangTX1",
"zijin_mowangTX"..d,ccp(0,200),1,b,1,function()local function c()a.UIEffectUtil:delayDoCallback(b,60*15,function()local
d=a.arm:getPurpleGoldRankAndLevel()local e=d+1 if e>3 then e=3 end a.UIEffectUtil:playArmature("zijin_mowangTX1",
"zijin_mowangTX"..e,ccp(0,200),1,b,1,c)AudioEngine.playEffectByID(563)end)a.UIEffectUtil:delayDoCallback(b,60*11,
function()AudioEngine.playEffectByID(562)end)a.UIEffectUtil:delayDoCallback(b,60*13,function()AudioEngine.
playEffectByID(562)end)end c()end)AudioEngine.playEffectByID(563)end)a.UIEffectUtil:delayDoCallback(b,60*1,function()
AudioEngine.playEffectByID(562)end)a.UIEffectUtil:delayDoCallback(b,60*3,function()AudioEngine.playEffectByID(562)end)
end function _isTierMax(a)return a.arm[a._isMaxMethod](a.arm)end function _getRankAndLevel(a)return a.arm[a.
_getRankLevelMethod](a.arm)end function _getNextRankAndLevel(a)return a.arm[a._getNextRankLevelMethod](a.arm)end
function updateLihuiSprite(a,b)if b and a._lihuiOkNoteKey then sendNotification(g.noteConst[a._lihuiOkNoteKey],a.arm)end
if b or a:_isTierMax()then if a.armBg then a.armBg:dispose()a.armBg:removeFromParentAndCleanup(true)a.armBg=nil end a.
armBg=nil a:addArmBg()end end function updateArmBg(a)if a:_isTierMax()then if a.armBg and not tolua.isnull(a.armBg)then
a.armBg:dispose()a.armBg:removeFromParentAndCleanup(true)end a.armBg=nil a:addArmBg()end end function _getBagNumSlot2(a,
b)return g.mainData.bagData:getNumByTempId(b)end function _resolveMaterialsSpec(a,b)return nil,nil,nil,nil,nil end
function updateMaterials(a)if a:_isTierMax()then a.panel_item1:setVisible(false)if a.label_num1 then a.label_num1:
setVisible(false)end a.panel_item2:setVisible(false)if a.label_num2 then a.label_num2:setVisible(false)end a._lb_copper:
setVisible(false)a._img_copper:setVisible(false)return end local b=g.mainData.userdata.currentConfig[a._configNumKey]
local c=a.arm[a._rankField]*b[2]+a.select_level a.is_less=false if c then local d,e,f,h,i=a:_resolveMaterialsSpec(c)
local j=a._cost1BaseColor or ccc3(0xce,0xba,0xad)local k=a._cost2BaseColor or ccc3(0xce,0xba,0xad)if d and e and e>0
then local l=ccc3(j.r,j.g,j.b)a["slot_item1"]:addContent(d)local m=g.mainData.bagData:getNumByTempId(d)if m<e then l=
ccc3(0xdc,0x37,0x37)a.is_less=true end a.label_num1:setText(string.format("%s/%s",m,e))if a._slotCount==3 and a[
"slot_item3"]then a["slot_item3"]:addContent(d)a.label_num3:setText(string.format("%s/%s",m,e))a.label_num3:setColor(l)
end if a._hasBottle then a:setSmokeScale(m/e)end a["panel_item1"]:setVisible(true)a.label_num1:setVisible(true)a.
label_num1:setColor(l)else a.panel_item1:setVisible(false)a.label_num1:setVisible(false)end if f and h and h>0 then
local n=ccc3(k.r,k.g,k.b)a["slot_item2"]:addContent(f)local o=a:_getBagNumSlot2(f)if o<h then n=ccc3(0xdc,0x37,0x37)a.
is_less=true end a.label_num2:setText(string.format("%s/%s",o,h))a["panel_item2"]:setVisible(true)a.label_num2:
setVisible(true)a.label_num2:setColor(n)else a.panel_item2:setVisible(false)a.label_num2:setVisible(false)end if i and i
>0 then a._img_copper:setVisible(true)a._lb_copper:setVisible(true)a._lb_copper:setText(i)else a._img_copper:setVisible(
false)a._lb_copper:setVisible(false)end else a.panel_item1:setVisible(false)a.label_num1:setVisible(false)a.panel_item2:
setVisible(false)a.label_num2:setVisible(false)a._img_copper:setVisible(false)a._lb_copper:setVisible(false)end if a.
select_level==a.arm[a._levelField]+1 then if a.is_less then a._btn_complete:setTitleText(lang("ui_203"))else a.
_btn_complete:setTitleText(lang(a._upBtnLangKey or"ui_3399"))end end a:_callSetCanUp(true)end function _callSetCanUp(a,b
)if a._setCanUpMethod and a[a._setCanUpMethod]then a[a._setCanUpMethod](a,b)else a:_setCanTierUp(b)end if a.btn_quickTier then a.btn_quickTier:setVisible(b)end end function
_setCanTierUp(a,b)if a._tierMode=="purple"then if b then local c=g.mainData.userdata.currentConfig[a._configNumKey]local
d=a.select_level==c[2]a._btn_complete:setVisible(d)a.panel_item1:setVisible(d)a.panel_item2:setVisible(d)if a.
panel_item3 then a.panel_item3:setVisible(not d)end a.image_itemBg:setVisible(d)a.panel_bottle:setVisible(not d)a.
label_num3:setVisible(not d)a.img_bottleEnd:setVisible(not d)else a._btn_complete:setVisible(false)a.panel_item1:
setVisible(false)a.panel_item2:setVisible(false)if a.panel_item3 then a.panel_item3:setVisible(false)end a.image_itemBg:
setVisible(false)a.panel_bottle:setVisible(false)a.label_num3:setVisible(false)a.img_bottleEnd:setVisible(false)if a.
_hideCopperWhenCannotUp then a._lb_copper:setVisible(false)a._img_copper:setVisible(false)end end else if b then a.
panel_item1:setVisible(true)a.image_itemBg:setVisible(true)a.label_num3:setVisible(false)else a._btn_complete:
setVisible(false)a.panel_item1:setVisible(false)a.panel_item2:setVisible(false)a.image_itemBg:setVisible(false)a.
panel_bottle:setVisible(false)a.label_num3:setVisible(false)end end end function updateValue(a)a._lb_heroname:setText(a.
arm["dbItem"]["name"])a._lb_class:setText(string.format("%s",a.arm["dbItem"]["item_class"]))local b=ccc3(g.
qualityColourConst.getColourByQualityId(a.arm.dbItem["quality"]))a._lb_heroname:setColor(b)if a._strokeQuality9~=false
and a.arm.dbItem["quality"]==9 then g.util.addLabelStroke(a._lb_heroname,ccc3(0x66,0x2f,0x03),2)end local c,d=a:
_getRankAndLevel()local e,f=a:_getNextRankAndLevel()a.is_level_up=f>d if a:_isTierMax()then a.label_level_before:
setText(lang(a._maxLevelLangKey))else a.label_level_before:setText(string.format(lang(a._levelFmtLangKey),c,d))end if a.
_tierMode=="purple"then for h=1,3 do if c<h then a["image_rank"..h]:setOpacity(0)else a["image_rank"..h]:setOpacity(255)
end a["item_jie"..h]:setVisible(c==h-1)a["image_rankBg"..h]:setOpacity(c<h-1 and 255 or 0)a["image_rankBg2"..h]:
setVisible(c>=h)a["image_rankBg3"..h]:setVisible(c==h-1)end a:updateAttrValue()a:updateDes()a:updateGift()if a._hasRoute
then a:updateRoute()end if a._hasSuitStar then a:updateSuitSkillStar()end else for i=1,3 do if c<i-1 then a[
"image_rankBg3"..i]:setOpacity(255)elseif c==i-1 then a["image_rankBg3"..i]:setOpacity(255*(1-d/8))else a[
"image_rankBg3"..i]:setOpacity(0)end end a:updateAttrValue()a:updateDes()if a.giftRedPoint and a._giftRedPointMethod
then a.giftRedPoint:setVisible(a._proxy[a._giftRedPointMethod](a._proxy,a.arm))end end end _B(_M,"updateRoute",2)
function updateGift(a)if a:_isTierMax()then a.panel_gold_gift:setVisible(false)return end local b=a._getNextGiftMethod
or"getNextPurpleGoldGift"local c,d=a.arm[b](a.arm)if c then local e=g.databaseManager.herogiftReader:getRowById(c)a.
panel_gold_gift:setVisible(true)a.label_gift_name:setText(string.format(lang(a._giftFmtLangKey or"translate_2705"),e[
"name"],d))a.label_gift_des:setText(e["des"])else a.panel_gold_gift:setVisible(false)end end function _getAttrReaderRow(
a,b)local c=a._upReaderKey return g.databaseManager[c]:getRowById(b)end function _getAllAttrsFromRow(a,b)if a.
_allAttrsByRoute then return b[(a._allAttrsPrefix or"purpleGold_all_atts")..(a.arm.route or 0)]or{}end return b[a.
_allAttrsField or"purpleGold_all_atts"]or{}end function _getTierAttr(a,b,c)local d=a._utilField and a[a._utilField]or
nil if d then return d:getAttr(a.arm,b,c)end local e=a._proxyAttrMethod or"getAttr"return a._proxy[e](a._proxy,a.arm,b,c
)end function updateAttrValue(a)if a:_isTierMax()then a:updateAttrLayer()a.label_attr_all:setText("")if a._lb_gift then
a._lb_gift:setText("")end if a._lb_giftNum then a._lb_giftNum:setText("")end return end local b=g.mainData.userdata.
currentConfig[a._configNumKey]local c,d=a:_getNextRankAndLevel()local e=b[1]local f=b[2]if c>=e then a.label_level_after
:setText(lang(a._maxLevelLangKey))elseif a.select_level==f then a.label_level_after:setText(string.format(lang(a.
_levelFmtLangKey),a.arm[a._rankField]+1,0))else a.label_level_after:setText(string.format(lang(a._levelFmtLangKey),c,a.
select_level))end local h=a.arm[a._rankField]*f+a.select_level local i=a:_getAttrReaderRow(h)if a._giftPointField and a.
_lb_giftNum then local j=i[a._giftPointField]if a._giftPointOptional then a._lb_giftNum:setText(j and("+"..j)or"")if a.
_lb_gift then a._lb_gift:setVisible(j and true)end else a._lb_giftNum:setText("+"..j)end end local k=a:
_getAllAttrsFromRow(i)if#k>0 then a.panel_attr_before:setVisible(false)a.panel_attr_after:setVisible(false)local l=lang(
"translate_1773")if a._moraleLangKey then local m=i[a._moraleField or"purpleGold_morale"]if a._checkMoraleFlag==nil or a
[a._checkMoraleFlag]then l=string.format(lang(a._moraleLangKey),m)..l end end local n=#k for o,p in pairs(k)do local q=g
.databaseManager.affixReader:getName(p[1])l=l..q..": "..p[2]if o<n then l=l.."\n"end end a.label_attr_all:setText(l)
local r,s=a:_getRankAndLevel()local t,u=a:_getTierAttr(r,s)a.attrMap_before=u local v,w=a:_getNextRankAndLevel()a.
attrMap_after=a:_getTierAttr(v,w)else a:updateAttrLayer()end end function updateAttrLayer(a)a.panel_attr_before:
setVisible(true)a.label_attr_all:setText("")local b,c=a:_getRankAndLevel()local d,e=a:_getTierAttr(b,c)a.attrMap_before=
e local f=a._attrRowCount or 5 local h=a._specialAttrLangKey or"ui_3583"if a:_isTierMax()then a.label_level_after:
setText(" ")a.panel_attr_after:setVisible(false)a._panel:getUIByName("Image_jiantou1"):setVisible(false)for i=1,f do
local j=d[i]if j then local k,l=j[1],j[2]local m,n if k~=9999999 then m=g.databaseManager.affixReader:getName(k)n=g.
databaseManager.affixReader:getShowValue(k,l)else m=lang(h)n=l end a["label_attr_name"..i]:setText(m)a[
"label_attr_before"..i]:setText(n)else a["label_attr_name"..i]:setText("")a["label_attr_before"..i]:setText("")end end
return end a.panel_attr_after:setVisible(true)local o=a:_getTierAttr(b,a.select_level)a.attrMap_after=o for p=1,f do
local q=o[p]local r=a._panel:getUIByName("Image_jiantou2_"..p)if q then local s,t=q[1],q[2]if s==9999999 then a[
"label_attr_after"..p]:setText(t)a["label_attr_name"..p]:setText(lang(h))local u=e[s]a["label_attr_before"..p]:setText(u
and u or"0")else local v=g.databaseManager.affixReader:getShowValue(s,t)a["label_attr_after"..p]:setText(v)local w=g.
databaseManager.affixReader:getName(s)a["label_attr_name"..p]:setText(w)local x=e[s]if x then a["label_attr_before"..p]:
setText(g.databaseManager.affixReader:getShowValue(s,x))else a["label_attr_before"..p]:setText("0")end end r:setVisible(
true)else a["label_attr_name"..p]:setText("")a["label_attr_before"..p]:setText("")a["label_attr_after"..p]:setText("")r:
setVisible(false)end end end _B(_M,"_checkExtraUpLimit",8)function updateDes(a)if a:_isTierMax()then a.
label_gold_condition:setText(lang(a._condMaxLangKey))a:_callSetCanUp(false)else local b=a._prereqMaxMethod or
"isDarkGoldMax"if a.arm[b](a.arm)then if a.select_level>a.arm[a._levelField]+1 then a:_callSetCanUp(false)else if a:
_checkExtraUpLimit()then a.label_gold_condition:setText("")a:_callSetCanUp(true)end end else if a._fallbackCanUpMethod
then if a.select_level>a.arm[a._levelField]+1 then a:_callSetCanUp(false)elseif a.arm[a._fallbackCanUpMethod](a.arm)then
a.label_gold_condition:setText("")a:_callSetCanUp(true)else a.label_gold_condition:setText(lang(a._condPrereqLangKey))a:
_callSetCanUp(false)end else a.label_gold_condition:setText(lang(a._condPrereqLangKey))a:_callSetCanUp(false)end end end
end function updateJieItem(a)if a:_isTierMax()then if a._amature and not tolua.isnull(a._amature)then a._amature:getAnimation():stop()a._amature:
removeFromParentAndCleanup(true)end a._amature=nil return end local b=g.mainData.userdata.currentConfig[a._configNumKey]local c=a.arm[a
._rankField]*b[2]for d=1,8 do local e=a["item_jie"..(a.arm[a._rankField]+1)]local f=a:_getAttrReaderRow(c+d)if d<=a.arm[
a._levelField]then if e then e:setImageBallGray(false,d)e:setData({},d)end else if d==a.select_level then local h=a.
_singleAttrsByRoute and((a._singleAttrsPrefix or"purpleGold_atts")..(a.arm.route or 0))or(a._singleAttrsField or
"purpleGold_atts")local i=f[h]or{}local j=false if#i<=0 then i=a:_getAllAttrsFromRow(f)j=true end if e then e:setData(i,
d,j)e:setImageBallGray(true,d)end if a._amature and not tolua.isnull(a._amature)then a._amature:getAnimation():stop()a._amature:
removeFromParentAndCleanup(true)end a._amature=nil if a._jieHintEffectName and e then a._amature=a.UIEffectUtil:playArmature(a.
_jieHintEffectName,nil,POSITION8[d],1,a["panel_rank"..(a.arm[a._rankField]+1)],5)a._amature:setAnchorPoint(ccp(1,1))a.
_amature:setRotation(d*45+90)elseif e and e.setChosen then e:setChosen(false)e:setChosen(true,d)end elseif e then e:
setData({},d)e:setImageBallGray(true,d)end end end end function onBagChange(a)a:updateMaterials()if a._tierMode~=
"dark_gold"then a:setCanOperate(a.isCanOperate)end end function setCanOperate(a,b)if a.btn_quickTier and b~=nil then a.btn_quickTier:setTouchEnabled(b)end if a._tierMode=="dark_gold"then local
c=a._btn_darkGold or a._btn_gold if c then c:setTouchEnabled(b)end return end if b==nil then return end a.isCanOperate=b
if a._tierMode=="purple"and a._btn_complete then a._btn_complete:setTouchEnabled(b)end if a.button_back then a.
button_back:setTouchEnabled(b)end if a.panel_bottle then a.panel_bottle:setTouchEnabled(b)end end function
playUpLevelEffect(a,b)local c=a.arm[a._levelField]local d=a.arm[a._rankField]local e=(c==0)and a["panel_rank"..d]or a[
"panel_rank"..(d+1)]local f,g if a._tierMode=="ctg"then f=a._levelEffectPos or ccp(70,70)g=1.8 else local h=(a._tierMode
=="dark_gold")and POSITION_BURST8_DARK or POSITION_BURST8 f=(c==0)and h[8]or h[c]end AudioEngine.playEffectByID(540)a.
UIEffectUtil:playArmatureOnce("anjinTX_dianliang1",nil,f,1,e,1,nil,nil,g)local i=function()a.FormationTipUtil:showFcTip(
)a:setCanOperate(true)if b then b()end end a.UIEffectUtil:delayDoCallback(e,10,i)end function playUpRankEffect(a,b)local
c=a["panel_rank"..a.arm[a._rankField]]local d=(a._tierMode=="dark_gold")and POSITION_BURST8_DARK or POSITION_BURST8
local e=(a._tierMode=="ctg")and(a._levelEffectPos or ccp(70,70))or d[8]local f=(a._tierMode=="ctg")and 1.2 or nil
AudioEngine.playEffectByID(541)a.UIEffectUtil:playArmatureOnce("anjinTX_dianliang1",nil,e,1,c,0,function()local d=a[
"panel_rank"..a.arm[a._rankField]]AudioEngine.playEffectByID(542)a.UIEffectUtil:playArmatureOnce("anjinTX_dianliang2",
nil,ccp(70,70),1,d,0,function()if b then b()end end)a.UIEffectUtil:delayDoCallback(c,45,function()a:
_onRankEffectAfter45(d)end)end,nil,f)a.UIEffectUtil:delayDoCallback(c,10,function()if a._tierMode~="ctg"then local b=a[
"item_jie"..a.arm[a._rankField]]if b and b.setImageBallGray then b:setImageBallGray(false,8)end end end)end function
_onRankEffectAfter45(a,b)local c=a.arm[a._rankField]if a._tierMode=="purple"then a["item_jie"..c]:setVisible(false)a[
"image_rank"..c]:setOpacity(255)a.UIEffectUtil:playArmature("zijin_baoshiTX",nil,ccp(74,75),1,b,0,nil,nil,0.9)elseif a.
_tierMode=="dark_gold"then a["item_jie"..c]:setVisible(false)a["image_rank"..c]:setVisible(true)a.UIEffectUtil:
playArmature("anjinTX_dianliangxunhuan",nil,ccp(70,70),1,b)elseif a._rankEffectName and a._playRankEffectOnUp then a.
UIEffectUtil:playArmature(a._rankEffectName,nil,a._rankEffectPos or ccp(70,70),1,b,0,nil,nil,a._rankEffectScale or 1)end
end function _showUpTierOkPanel(a)local b={arm=a.arm,attr_before=a.attrMap_before_temp,attr_after=a.attrMap_after_temp,
id_before=a.arm["dbItem"][a._beforeIdField]or a.arm["dbItem"]["id"],}if a._okPanelCallbackMode then b["callback"]=
function()if not a:_isTierMax()then a:setCanOperate(true)end end g.moduleManager.open(g.panelNameConst[a._okPanelNameKey
],b)else g.moduleManager.open(g.panelNameConst[a._okPanelNameKey],b)a:setCanOperate(true)end end function onButtonYulan(
a)g.moduleManager.open(g.panelNameConst[a._yulanPanelNameKey],a.arm)end function _onButtonTierUp(a)a.attrMap_before_temp
=a.attrMap_before a.attrMap_after_temp=a.attrMap_after local b=function(b)a:updateValue()if a._tierMode=="purple"then a:
updateJieItem()end a:updateLihuiSprite(b)a:updateMaterials()a:setCanOperate(a.isCanOperate)end local c if a.is_level_up
then c=function()a.select_level=a.arm[a._levelField]+1 a:playUpLevelEffect(b)end else c=function()a.select_level=a.arm[a
._levelField]+1 a:playUpRankEffect(function()if a._showOkMethod and a[a._showOkMethod]then a[a._showOkMethod](a)else a:
_showUpTierOkPanel()end b(true)end)end end if a._proxy[a._sendUpMethod](a._proxy,a.arm,c)then a:setCanOperate(false)else
a:setCanOperate(true)end end function onQuickTierUp(a)if a._quickTier then return end if not a.arm or a:_isTierMax()then return end a._quickTier=true a._quickTierSteps=0 a:setCanOperate(false)local function done()local n=a._quickTierSteps or 0 a._quickTier=false if not tolua.isnull(a._panel)then a:setCanOperate(true)a.select_level=a.arm[a._levelField]+1 a:updateValue()if a._tierMode=="purple"then a:updateJieItem()end a:updateLihuiSprite(true)a:updateMaterials()end if n>0 then g.alertSuspend:showAlert("Đã tăng cấp nhanh +"..n.." bậc!")end end local function step()if tolua.isnull(a._panel)or not a.arm or a:_isTierMax()or a._quickTierSteps>=50 then done()return end a.select_level=a.arm[a._levelField]+1 local ok=a._proxy[a._sendUpMethod](a._proxy,a.arm,function()a._quickTierSteps=(a._quickTierSteps or 0)+1 if not tolua.isnull(a._panel)then a.select_level=a.arm[a._levelField]+1 a:updateValue()if a._tierMode=="purple"then a:updateJieItem()end a:updateMaterials()end step()end)if not ok then done()end end step()end function _getGuideItemId(a,b)local c=g.mainData.userdata.currentConfig[a._configNumKey]
local d=a.arm[a._rankField]*c[2]+a.select_level local e,f,h=a:_resolveMaterialsSpec(d)return(b==1)and e or h end
function onPanelItem1(a)local b=a:_getGuideItemId(1)if b then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type=
"item",data=b})end end function onPanelItem2(a)local b=a:_getGuideItemId(2)if b then g.moduleManager.open(g.
panelNameConst.bagGuidePanel,{type="item",data=b})end end function onPanelAttr(a,b)local c=g.mainData.userdata.
currentConfig[a._configNumKey]local d={rank=b,arm=a.arm}if a._attrGiftMapField and a._attrGiftArgKey then d[a.
_attrGiftArgKey]={b,a.arm[a._attrGiftMapField][b]}end if a._attrUnionField and a._attrUnionArgKey and b==c[1]then d[a.
_attrUnionArgKey]=a.arm.dbItem[a._attrUnionField]end g.moduleManager.open(g.panelNameConst[a._attrPanelNameKey],d)end
_B(_M,"onButtonExit",1775)function createTabSound(a)local b={Button_back=g.soundConst.SOUND_UI_NORMAL_BACK,Button_yulan=
g.soundConst.SOUND_UI_NORMAL_CLICK,Panel_item1=g.soundConst.SOUND_CHAT_SEND_BTN,Panel_item2=g.soundConst.
SOUND_CHAT_SEND_BTN,Panel_effect1=g.soundConst.SOUND_CHAT_SEND_BTN,Panel_effect2=g.soundConst.SOUND_CHAT_SEND_BTN,
Panel_effect3=g.soundConst.SOUND_CHAT_SEND_BTN,}if a._slotCount==3 then b["Panel_item3"]=g.soundConst.
SOUND_CHAT_SEND_BTN end if a._tierMode=="purple"then b["Button_achievement_finish"]=g.soundConst.SOUND_UI_NORMAL_CLICK
if a._typeBtnName=="Button_type"then b["Button_type"]=g.soundConst.SOUND_UI_NORMAL_CLICK end elseif a._tierMode=="ctg"
then b["Button_achievement_finish"]=g.soundConst.SOUND_UI_NORMAL_CLICK b["Button_gift"]=g.soundConst.
SOUND_UI_NORMAL_CLICK end return b end function createEventTable(a)local b={Button_back=function()a:close()end,
Button_yulan=function()a:onButtonYulan()end,Panel_item1=function()a:onPanelItem1()end,Panel_item2=function()a:
onPanelItem2()end,Panel_effect1=function()a:onPanelAttr(1)end,Panel_effect2=function()a:onPanelAttr(2)end,Panel_effect3=
function()a:onPanelAttr(3)end,}if a._slotCount==3 then b["Panel_item3"]=function()a:onPanelItem1()end end if a._tierMode
=="purple"then b["Button_achievement_finish"]=function()a:onButtonPurpleGold()end b["Image_panel"]=function()a:onBottle(
)end if a._routePanelNameKey then b["Button_type"]=function()g.moduleManager.open(g.panelNameConst[a._routePanelNameKey]
,{a.arm,a.callback})end end elseif a._tierMode=="ctg"then b["Button_level"]=function()a[a._onButtonUpMethod](a)end b[
"Button_gift"]=function()local b=a.arm[a._routeValField]if b==0 then g.moduleManager.open(g.panelNameConst[a.
_routePanelNameKey],a.arm)else g.moduleManager.open(g.panelNameConst[a._giftPanelNameKey],{a.arm})end end end return b
end function getMasterFun(a)local b=nil local c=a:getMasterLevel()if c>a.master_level then b=function()g.moduleManager.
open(g.panelNameConst.armMasterOk,{["level"]=c-1,["id"]=5})end end return b end function getMasterLevel(a)local b=a.arm:
getArmInfo()if b then return b:getMasterLevel(5)end return 0 end end)_R("ui/tierPromotion/BaseTierPromotionPanel",
function()return function(...)module(...,_SU"BasePanel",_PS)_M=getfenv(1)arm=nil is_level_up=nil select_level=nil
ResourcesUI=_RM"uiModule.ResourcesFreeCombineUI"BaseItemBigIcon=_RS"itemIcon.BaseItemBigIcon"HeroProgressItemSlot=_RM
"heroFormation.component.HeroProgressItemSlot"ArmSucessEffectUtil=_RM"arm.ArmSucessEffectUtil"FormationTipUtil=_RM
"heroFormation.FormationTipUtil"UIEffectUtil=_RU"UIEffectUtil"local function _makePosition8()return{ccp(63.88,65.67),
ccp(65.24,69.60),ccp(71.68,70.04),ccp(73.91,68.74),ccp(74.64,62.07),ccp(70.63,61.19),ccp(67.52,60.87),ccp(64.93,61.31),}
end local function _makePositionBurst8()return{ccp(47,55),ccp(65,109),ccp(41,91),ccp(34,73),ccp(85,48),ccp(108,64),ccp(
99,92),ccp(74,66),}end local function _setCanTierUp(a,b)local c=a._tierCfg if b then local d=g.mainData.userdata.
currentConfig[c.configNumberKey]local e=true a.panel_item1:setVisible(e)a.image_itemBg:setVisible(e)a.label_num3:
setVisible(not e)if c.togglePanelItem4 and a.panel_item4 then a.panel_item4:setVisible(e)end else a._btn_complete:
setVisible(false)a.panel_item1:setVisible(false)a.panel_item2:setVisible(false)if c.togglePanelItem4 and a.panel_item4
then a.panel_item4:setVisible(false)end a.image_itemBg:setVisible(false)a.panel_bottle:setVisible(false)a.label_num3:
setVisible(false)if c.hideCopperOnCannotUp then if a.item2Bg then a.item2Bg:setVisible(false)end a._lb_copper:
setVisible(false)a._img_copper:setVisible(false)if a.coinBg then a.coinBg:setVisible(false)end end end if a.btn_quickTier then a.btn_quickTier:setVisible(b)end end local
function _showUpTierOkPanel(a)local b=a._tierCfg local c={}c["arm"]=a.arm c["attr_before"]=a.attrMap_before_temp c[
"attr_after"]=a.attrMap_after_temp c["id_before"]=a.arm["dbItem"][b.beforeIdField]or a.arm["dbItem"]["id"]if b.
formationMaxCallback and a.arm.formationPos then c["callback"]=function()if a.arm[b.isMaxMethod](a.arm)then local c=a.
FormationProxy or _RM"formation.FormationProxy"local d=c:ins()local e=a.arm.formationPos local f=d.currentArms d:
getCurrentArms(e)if b.suitAddMethod then local h,i=d[b.suitAddMethod](d,f,d.currentArms)g.moduleManager.open(g.
panelNameConst[b.suitTipsPanelKey],{attrAdd=h,skillAdd=i})end end end end g.moduleManager.open(g.panelNameConst[b.
okPanelKey],c)a:setCanOperate(true)end local function _onButtonTierUp(a)local b=a._tierCfg a.attrMap_before_temp=a.
attrMap_before a.attrMap_after_temp=a.attrMap_after local c=function(b)a:updateValue()a:updateLihuiSprite(b)a:
updateMaterials()a:setCanOperate(a.isCanOperate)end local d=nil if a.is_level_up then d=function()a.select_level=a.arm[b
.levelField]+1 a:playUpLevelEffect(c)end else d=function()a.select_level=a.arm[b.levelField]+1 a:playUpRankEffect(
function()a[b.showOkMethodName](a)c(true)end)end end if a._proxy[b.rpcMethodName](a._proxy,a.arm,d)then a:setCanOperate(
false)else a:setCanOperate(true)end end local function _initBottle(a)a.effect=g.spineSpriteManager:getEffectSprite(
"zijinping","zijinping")a.smoke=g.spineSpriteManager:getEffectSprite("zijinpingTX_yanwu","zijinpingTX_yanwu")a.
panel_bottle:addChild(a.smoke)a.panel_bottle:addChild(a.effect)a.effect:setPosition(ccp(-12,-75))a.smoke:setPosition(
ccp(-12,-75))a.effect:setScale(0.7)a.smoke:setScale(0.7)a.bottleState=1 end local function _initSuitStar(a)a.starOn1=a.
_panel:getUIByName("Image_skill_light_1")a.starOff1=a._panel:getUIByName("Image_skill_dark_1")a.starOn2=a._panel:
getUIByName("Image_skill_light_2")a.starOff2=a._panel:getUIByName("Image_skill_dark_2")a:updateSuitSkillStar()end local
function _initJieItem(a)local b=a._tierCfg local c=a[b.jieItemGlobalName]or _G[b.jieItemGlobalName]for d=1,3 do local e=
c:new()a["panel_rank"..d]:addChild(e,0)local f=a["panel_rank"..d]:getSize()e:setAnchorPoint(ccp(0.5,0.5))e:setPosition(
ccp(f.width/2,f.height/2))e:setScale(0.8)a["item_jie"..d]=e end end local function _updateJieItem(a)local b=a._tierCfg
if a.arm[b.isMaxMethod](a.arm)then if a._amature and not tolua.isnull(a._amature)then a._amature:getAnimation():stop()a._amature:
removeFromParentAndCleanup(true)end a._amature=nil return end local c=g.mainData.userdata.currentConfig[b.configNumberKey]local d=a.arm
[b.rankField]*c[2]local e=g.databaseManager[b.upReaderName]for f=1,b.maxStage do local h=d+f local i=e:getRowById(h)
local j=i[b.attsField]or{}if#j<=0 then j=i[b.allAttsField]or{}end if a._amature and not tolua.isnull(a._amature)then a._amature:getAnimation():stop()a.
_amature:removeFromParentAndCleanup(true)end a._amature=nil end end local function _updateSuitSkillStar(a)local b=a._tierCfg local c=g.
itemFactory:getRecord(a.arm.dbItem[b.afterIdField])local d={}if a.arm.formationPos then local e=g.mainData.
heroFormationData:getArmInfo(a.arm.formationPos)for f=1,4 do local h=e:getArm(f)if h then table.insert(d,{dbItem=h.
dbItem})end end end local i=c[b.suitSkillField]local j=0 for k,l in ipairs(d)do if l.dbItem[b.suitSkillField]==i and l.
dbItem.quality>=9 then j=j+1 end end local m=g.databaseManager.suitReader:getRowById(i)local n=m.lock_num for o,p in
ipairs(n)do a["starOn"..o]:setVisible(p<=j)a["starOff"..o]:setVisible(p>j)end end local function _configureSubclass(a,b)
rawset(a,"_tierCfg",b)rawset(a,b.canUpMethodName,_setCanTierUp)rawset(a,b.showOkMethodName,_showUpTierOkPanel)rawset(a,b
.onButtonMethodName,_onButtonTierUp)if b.includeLegacyJieHelpers then rawset(a,"POSITION8",_makePosition8())rawset(a,
"POSITION_BURST8",_makePositionBurst8())rawset(a,"initBottle",_initBottle)rawset(a,"initSuitStar",_initSuitStar)rawset(a
,"initJieItem",_initJieItem)rawset(a,"updateJieItem",_updateJieItem)rawset(a,"updateSuitSkillStar",_updateSuitSkillStar)
end end rawset(_RU"tierPromotion.BaseTierPromotionUtil","configurePanel",_configureSubclass)function getJsonName(a)
return a._tierCfg.jsonName end function dispose(a)local b=a._tierCfg a:removeNote()a:removeRes()if a._effect_util then a
._effect_util:dispose()a._effect_util=nil end if a._spine_bg then a._spine_bg:dispose()end a._spine_bg=nil a.
select_level=nil a.is_level_up=nil a:removeLihuiSprite()if b.sendCloseNote and a.arm and a.arm["formationPos"]~=nil then
sendNotification(g.noteConst.HERO_ARM_PANEL_CLOSE)end if a.callback then a.callback()end super.dispose(a)end function
regNote(a)local b=a._tierCfg regNotification(g.noteConst.BAG_DATA_CHANGE,a.onBagChange,a)regNotification(g.noteConst[b.
giftChangeNoteKey],a.updateValue,a)end function removeNote(a)local b=a._tierCfg removeNotification(g.noteConst.
BAG_DATA_CHANGE,a)removeNotification(g.noteConst[b.giftChangeNoteKey],a)end function loadRes(a)local b=a._tierCfg.
resList for c=1,#b do g.assetManager:loadRes(b[c])end end function removeRes(a)local b=a._tierCfg.resList for c=1,#b do
g.assetManager:removeRes(b[c])end end function removeLihuiSprite(a)if a.armBg then a.armBg:dispose()if a.armBg:
getParent()then a.armBg:removeFromParentAndCleanup(true)end a.armBg=nil end if a.armature then a.armature:dispose()if a.
armature:getParent()then a.armature:removeFromParentAndCleanup(true)end a.armature=nil end end function ctor(a,b,c)super
.ctor(a,b,c)if type(c)~="table"or type(c[1])~="table"then if a.abortCtor then a:abortCtor()else a._closedDuringCtor=true end return end local d=a._tierCfg a._proxy=a[d.proxyDepField]:ins()a:regNote()a:loadRes()a.arm=c[1]a.callback=c[2]or a.
callback a:initLayout()a._effect_util=a.ArmSucessEffectUtil:new()a._effect_util:regPanel(a._panel)a:hideUI()a:
panelReady()end function initLayout(a)local b=a._tierCfg local c=a.UIEffectUtil or UIEffectUtil a._panel=g.baseJsonUI:
new(a:getJsonName())a:addWidget(a._panel)a._panel:addEvent(a:createEventTable())a._panel:addTouchBeginSoundMap(a:
createTabSound())a.panel_arm=a._panel:getUIByName("Panel_wujianglihui")a._panel_hero=a.panel_arm a._lb_heroname=a._panel
:getUIByName("Label_heroname")a._btn_complete=a._panel:getUIByName("Button_achievement_finish")a._btn_complete:
enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a._btn_complete:setVisible(false)a._btn_type=a._panel:getUIByName(
"Button_yulan")a._btn_type:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)a.label_num1=a._panel:getUIByName("Label_num1")
a.label_num2=a._panel:getUIByName("Label_num2")a.panel_item1=a._panel:getUIByName("Panel_item1")a.panel_item2=a._panel:
getUIByName("Panel_item2")a.image_itemBg=a._panel:getUIByName("Image_item_bg")if b.togglePanelItem4 or b.initGildStyle
then a.panel_item4=a._panel:getUIByName("Panel_item4")if b.initGildStyle and a.panel_item4 then a.panel_item4:
setVisible(true)end end a.label_level_before=a._panel:getUIByName("Label_level_before")a.label_level_after=a._panel:
getUIByName("Label_level_after")a.label_gold_condition=a._panel:getUIByName("Label_tipe")a.panel_attr_after=a._panel:
getUIByName("Panel_attr_after")a.panel_attr_before=a._panel:getUIByName("Panel_attr_befor")a.label_attr_all=a._panel:
getUIByName("Label_attrs_all")a.img_bottleEnd=a._panel:getUIByName("Image_bottleend")a.label_bottle=a._panel:
getUIByName("Label_exp")a.label_bottle:setVisible(false)a.label_num3=a._panel:getUIByName("Label_num3")a._lb_copper=a.
_panel:getUIByName("Label_num4")a._img_copper=a._panel:getUIByName("Image_coin")a.panel_bottle=a._panel:getUIByName(
"Button_level")a.button_back=a._panel:getUIByName("Button_back")a._lb_class=a._panel:getUIByName("Label_pinji")a.
_lb_gift=a._panel:getUIByName("Label_attr_name_gift")a._lb_giftNum=a._panel:getUIByName("Label_attr_gift")a.panelThree=a
._panel:getUIByName("Panel_three")a.giftRedPoint=a._panel:getUIByName("Image_redpoint")if b.hasItem2Bg then a.item2Bg=a.
_panel:getUIByName("Image_item_bg2")end if b.hasImgItem2 then a.img_item2=a._panel:getUIByName("Image_item_bg2")end if b
.hasCoinBg then a.coinBg=a._panel:getUIByName("Image_8")end a.labelUp=a._panel:getUIByName("Label_up")if b.initGildStyle
then a._label_pinji_title=a._panel:getUIByName("Label_pinji_title")a.panelBgEffect=a._panel:getUIByName("Panel_3_effect"
)g.util.addLabelStroke(a._lb_heroname,ccc3(0x83,0x1c,0x78),2)g.util.addLabelStroke(a._label_pinji_title,ccc3(0x83,0x1c,
0x78),2)g.util.addLabelStroke(a._lb_class)end g.util.addLabelStroke(a.labelUp,ccc3(0x9e,0x29,0x1b))g.util.
addLabelStroke(a.label_level_before)g.util.addLabelStroke(a.label_level_after)if b.strokeGiftAndAttrRows then g.util.
addLabelStroke(a._lb_gift)g.util.addLabelStroke(a._lb_giftNum)end g.util.addLabelStroke(a.label_attr_all)for d=1,5 do a[
"label_attr_name"..d]=a._panel:getUIByName("Label_attr_name"..d)a["label_attr_before"..d]=a._panel:getUIByName(
"Label_attr_before"..d)a["label_attr_after"..d]=a._panel:getUIByName("Label_attr_after"..d)if b.strokeGiftAndAttrRows
then g.util.addLabelStroke(a["label_attr_name"..d])g.util.addLabelStroke(a["label_attr_before"..d])g.util.
addLabelStroke(a["label_attr_after"..d])end end for e=1,3 do if b.hideStoneImage then a._panel:getUIByName("Image_stone"
..e):setVisible(false)end a["panel_rank"..e]=a._panel:getUIByName("Panel_effect"..e)a["image_rankBg2"..e]=a._panel:
getUIByName("Image_heartbg2_stone"..e)if b.hasRankIconL then a["image_rankIcon2"..e]=a._panel:getUIByName("Image_"..e..
"l")end a["image_rankBg3"..e]=a._panel:getUIByName("Image_heartbg3_stone"..e)a["image_rankIcon3"..e]=a._panel:
getUIByName("Image_"..e.."g")if b.floatPanelThree then c:playFloat(a.panelThree,ccp(0,-5),ccp(0,5),2)end if b.
loadPiecePicIcons and a.arm and a.arm.dbItem and a.arm.dbItem.piece_pic then a["image_rankIcon2"..e]:loadTexture(string.
format("%sarmColorGold/%s.png",g.resPathConst.Icon,a.arm.dbItem.piece_pic[e][1]))a["image_rankIcon3"..e]:loadTexture(
string.format("%sarmColorGold/%s.png",g.resPathConst.Icon,a.arm.dbItem.piece_pic[e][2]))end end if b.
playRankEffectOnInit and b.rankEffectName then local f=b.rankEffectPos for h=1,a.arm[b.rankField]do local i=a[
"panel_rank"..h]c:playArmature(b.rankEffectName,nil,ccp(f[1],f[2]),1,i,0,nil,nil,b.rankEffectScale)end end if b.
bgEffectName and a.panelBgEffect then local j=b.bgEffectPos c:playArmature(b.bgEffectName,nil,ccp(j[1],j[2]),1,a.
panelBgEffect)end if a.panel_bottle and a.panel_bottle.clone then local qb=a.panel_bottle:clone()local px,py=a.panel_bottle:getPosition()a.panel_bottle:setPosition(ccp(px-95,py))qb:setName("Button_quickTier")qb:setPosition(ccp(px+95,py))qb:setTitleText("Tăng nhanh")qb:enableTitleStroke(ccc3(0x5c,0x33,0x20),1,true)qb:addTouchEventListener(function(_,et)if et==TOUCH_EVENT_ENDED then a:onQuickTierUp()end end)a.panel_bottle:getParent():addChild(qb,10)qb:setVisible(false)a.btn_quickTier=qb end end function onQuickTierUp(a)if a._quickTier then return end local b=a._tierCfg if not a.arm or a.arm[b.isMaxMethod](a.arm)then return end a._quickTier=true a._quickTierSteps=0 a:setCanOperate(false)local function done()local n=a._quickTierSteps or 0 a._quickTier=false if not tolua.isnull(a._panel)then a:setCanOperate(true)a.select_level=a.arm[b.levelField]+1 a:updateValue()a:updateLihuiSprite(true)a:updateMaterials()end if n>0 then g.alertSuspend:showAlert("Đã tăng cấp nhanh +"..n.." bậc!")end end local function step()if tolua.isnull(a._panel)or not a.arm or a.arm[b.isMaxMethod](a.arm)or a._quickTierSteps>=50 then done()return end a.select_level=a.arm[b.levelField]+1 local ok=a._proxy[b.rpcMethodName](a._proxy,a.arm,function()a._quickTierSteps=(a._quickTierSteps or 0)+1 if not tolua.isnull(a._panel)then a.select_level=a.arm[b.levelField]+1 a:updateValue()a:updateMaterials()end step()end)if not ok then done()end end step()end function hideUI(a)local b=a._tierCfg a.select_level=a.arm[b.levelField]+1 a:initSlot()a:
updateMaterials()a:updateValue()end _B(_M,"reOpen",827,"showFinished",1030,"initSlot",4345)function addArmBg(a)local b=a
._tierCfg a.armBg=a.BaseItemBigIcon:new()a.armBg:setItemInfo(a.arm)if b.armBgAnchor then a.armBg:setAnchorPoint(ccp(b.
armBgAnchor[1],b.armBgAnchor[2]))end if b.armBgPos then a.armBg:setPosition(ccp(b.armBgPos[1],b.armBgPos[2]))end a.
panel_arm:addChild(a.armBg,1)a.armBg:playFloat()end function updateLihuiSprite(a,b)local c=a._tierCfg if b then
sendNotification(g.noteConst.ARM_TO_GOLD_OK,a.arm)end if b or a.arm[c.isMaxMethod](a.arm)then if a.armBg then a.armBg:
dispose()a.armBg:removeFromParentAndCleanup(true)a.armBg=nil end a:addArmBg()end end function updateMaterials(a)local b=
a._tierCfg if a.arm[b.isMaxMethod](a.arm)then if a.item2Bg then a.item2Bg:setVisible(false)end a.panel_item1:setVisible(
false)a.label_num1:setVisible(false)a.panel_item2:setVisible(false)a.label_num2:setVisible(false)if a.img_item2 then a.
img_item2:setVisible(false)end a._lb_copper:setVisible(false)a._img_copper:setVisible(false)if a.coinBg then a.coinBg:
setVisible(false)end return end local c=g.mainData.userdata.currentConfig[b.configNumberKey]local d=a.arm[b.rankField]*c
[2]+a.select_level a.is_less=false if d then local e=a.arm.dbItem local f=e[b.costItemField]local h,i,j,k if b.costMode
=="pet"then h=f i=e[b.costNumField][d]local l=e[b.costItem2Field][d]j=l[1]k=l[2]else h=f[1][1]i=e[b.costNumField][d][1]j
=f[1][2]k=e[b.costNumField][d][2]end local m=b.sufficientColor if h and i>0 then local n=ccc3(m[1],m[2],m[3])a[
"slot_item1"]:addContent(h)local o=g.mainData.bagData:getNumByTempId(h)if o<i then n=ccc3(0xdc,0x37,0x37)a.is_less=true
end a.label_num1:setText(string.format("%s/%s",o,i))a["panel_item1"]:setVisible(true)a.label_num1:setVisible(true)a.
label_num1:setColor(n)else a.panel_item1:setVisible(false)a.label_num1:setVisible(false)end if j and k>0 then local p=
ccc3(m[1],m[2],m[3])a["slot_item2"]:addContent(j)local q if b.costMode=="pet"and b.tierKey=="gildGold"then q=a._proxy:
getPetItemMaterialNum(j,a.arm)else q=g.mainData.bagData:getNumByTempId(j)if b.costMode=="pet"and g.itemFactory:
getItemTypeByTid(j)==g.itemConsts.ITEM_TYPE_PET then q=require("game.modules.pet.PetProxy"):ins():getPetItemMaterialNum(
j,a.arm)end end if q<k then p=ccc3(0xdc,0x37,0x37)a.is_less=true end a.label_num2:setText(string.format("%s/%s",q,k))a[
"panel_item2"]:setVisible(true)a.label_num2:setVisible(true)a.label_num2:setColor(p)else a.panel_item2:setVisible(false)
a.label_num2:setVisible(false)end local r=e[b.costCoinField]if r and r>0 then a._img_copper:setVisible(true)a._lb_copper
:setVisible(true)if a.coinBg then a.coinBg:setVisible(true)end a._lb_copper:setText(r)else a._img_copper:setVisible(
false)a._lb_copper:setVisible(false)if a.coinBg then a.coinBg:setVisible(false)end end else if a.item2Bg then a.item2Bg:
setVisible(false)end if a.coinBg then a.coinBg:setVisible(false)end a.panel_item1:setVisible(false)a.label_num1:
setVisible(false)a.panel_item2:setVisible(false)a.label_num2:setVisible(false)a._img_copper:setVisible(false)a.
_lb_copper:setVisible(false)end if a.select_level==a.arm[b.levelField]+1 then if a.is_less then a._btn_complete:
setTitleText(lang("ui_203"))else a._btn_complete:setTitleText(lang(b.completeTitleLang))end end a[b.canUpMethodName](a,
true)end function updateValue(a)local b=a._tierCfg a._lb_heroname:setText(a.arm["dbItem"]["name"])a._lb_class:setText(
string.format("%s",a.arm["dbItem"]["item_class"]))local c=ccc3(g.qualityColourConst.getColourByQualityId(a.arm.dbItem[
"quality"]))a._lb_heroname:setColor(c)if b.qualityNameStroke and a.arm.dbItem["quality"]==b.qualityNameStroke.quality
then local d=b.qualityNameStroke.color g.util.addLabelStroke(a._lb_heroname,ccc3(d[1],d[2],d[3]),b.qualityNameStroke.
size)end local e,f=a.arm[b.getRankLevelMethod](a.arm)local h,i=a.arm[b.getNextRankLevelMethod](a.arm)a.is_level_up=i>f
if a.arm[b.isMaxMethod](a.arm)then a.label_level_before:setText(lang(b.maxLang))else a.label_level_before:setText(string
.format(lang(b.stageFmtLang),e,f))end for j=1,3 do if e<j-1 then a["image_rankBg3"..j]:setOpacity(255)elseif e==j-1 then
a["image_rankBg3"..j]:setOpacity(255*(1-f/b.maxStage))else a["image_rankBg3"..j]:setOpacity(0)end end a:updateAttrValue(
)a:updateDes()a.giftRedPoint:setVisible(a._proxy:isGiftRedPoint(a.arm))end function updateAttrValue(a)local b=a._tierCfg
local c=a[b.utilDepField]if a.arm[b.isMaxMethod](a.arm)then a:updateAttrLayer()a.label_attr_all:setText("")a._lb_gift:
setText("")a._lb_giftNum:setText("")else local d,e=a.arm[b.getNextRankLevelMethod](a.arm)local f=g.mainData.userdata.
currentConfig[b.configNumberKey]if d>=f[1]then a.label_level_after:setText(lang(b.maxLang))elseif a.select_level==b.
maxStage then a.label_level_after:setText(string.format(lang(b.stageFmtLang),a.arm[b.rankField]+1,0))else a.
label_level_after:setText(string.format(lang(b.stageFmtLang),d,a.select_level))end local h=a.arm[b.rankField]*f[2]+a.
select_level local i=g.databaseManager[b.upReaderName]:getRowById(h)local j=i[b.giftPointField]if b.optionalGiftPoint
then a._lb_giftNum:setText(j and("+"..j)or"")a._lb_gift:setVisible(j and true)else a._lb_giftNum:setText("+"..j)end
local k=i[b.allAttsField]or{}if#k>0 then a.panel_attr_before:setVisible(false)a.panel_attr_after:setVisible(false)local
l=lang("translate_1773")local m=#k for n,o in pairs(k)do local p=g.databaseManager.affixReader:getName(o[1])l=l..p..": "
..o[2]if n<m then l=l.."\n"end end a.label_attr_all:setText(l)local q,r=a.arm[b.getRankLevelMethod](a.arm)local s,t=c:
getAttr(a.arm,q,r)a.attrMap_before=t local u,v=a.arm[b.getNextRankLevelMethod](a.arm)local w=c:getAttr(a.arm,u,v)a.
attrMap_after=w else a:updateAttrLayer()end end end function updateAttrLayer(a)local b=a._tierCfg local c=a[b.
utilDepField]a.panel_attr_before:setVisible(true)a.label_attr_all:setText("")local d,e=a.arm[b.getRankLevelMethod](a.arm
)local f,h=c:getAttr(a.arm,d,e)a.attrMap_before=h if a.arm[b.isMaxMethod](a.arm)then a.label_level_after:setText(" ")a.
panel_attr_after:setVisible(false)a._panel:getUIByName("Image_jiantou1"):setVisible(false)for i=1,5 do local j=f[i]if j
then local k=j[1]local l=j[2]local m,n if k~=9999999 then m=g.databaseManager.affixReader:getName(k)n=g.databaseManager.
affixReader:getShowValue(k,l)else m=lang(b.specialAttrLang)n=l end a["label_attr_name"..i]:setText(m)a[
"label_attr_before"..i]:setText(n)else a["label_attr_name"..i]:setText("")a["label_attr_before"..i]:setText("")end end
return end a.panel_attr_after:setVisible(true)local o=c:getAttr(a.arm,d,a.select_level)a.attrMap_after=o for p=1,5 do
local q=o[p]local r=a._panel:getUIByName("Image_jiantou2_"..p)if q then local s=q[1]local t=q[2]if s==9999999 then a[
"label_attr_after"..p]:setText(t)a["label_attr_name"..p]:setText(lang(b.specialAttrLang))local u=h[s]a[
"label_attr_before"..p]:setText(u or"0")else local v=g.databaseManager.affixReader:getShowValue(s,t)a["label_attr_after"
..p]:setText(v)local w=g.databaseManager.affixReader:getName(s)a["label_attr_name"..p]:setText(w)local x=h[s]if x then a
["label_attr_before"..p]:setText(g.databaseManager.affixReader:getShowValue(s,x))else a["label_attr_before"..p]:setText(
"0")end end r:setVisible(true)else a["label_attr_name"..p]:setText("")a["label_attr_before"..p]:setText("")a[
"label_attr_after"..p]:setText("")r:setVisible(false)end end end function updateDes(a)local b=a._tierCfg local c=a[b.
canUpMethodName]if a.arm[b.isMaxMethod](a.arm)then a.label_gold_condition:setText(lang(b.maxCondLang))c(a,false)else if
a.arm[b.prereqMaxMethod](a.arm)then if a.select_level>a.arm[b.levelField]+1 then c(a,false)else local d=g.mainData.
userdata.currentConfig if b.reinforceLimitKey and a.arm.reinforce_level<d[b.reinforceLimitKey]then c(a,false)a.
label_gold_condition:setText(string.format(lang(b.reinforceLimitLang),d[b.reinforceLimitKey]))elseif b.progressLimitKey
and a.arm.progress_level<d[b.progressLimitKey]then c(a,false)a.label_gold_condition:setText(string.format(lang(b.
progressLimitLang),d[b.progressLimitKey]))else a.label_gold_condition:setText("")c(a,true)end end else a.
label_gold_condition:setText(lang(b.prereqFailLang))c(a,false)end end end _B(_M,"onBagChange",1289,"setCanOperate",3741)
function playUpLevelEffect(a,b)local c=a._tierCfg local d=a.UIEffectUtil or UIEffectUtil local e=a.arm[c.levelField]
local f=e==0 and a["panel_rank"..a.arm[c.rankField]]or a["panel_rank"..a.arm[c.rankField]+1]AudioEngine.playEffectByID(
540)d:playArmatureOnce("anjinTX_dianliang1",nil,ccp(70,70),1,f,1,nil,nil,1.8)local g=function()a.FormationTipUtil:
showFcTip()a:setCanOperate(true)if b then b()end end d:delayDoCallback(f,10,g)end function playUpRankEffect(a,b)local c=
a._tierCfg local d=a.UIEffectUtil or UIEffectUtil local e=a["panel_rank"..a.arm[c.rankField]]AudioEngine.playEffectByID(
541)d:playArmatureOnce("anjinTX_dianliang1",nil,ccp(70,70),1,e,0,function()local f=a["panel_rank"..a.arm[c.rankField]]
AudioEngine.playEffectByID(542)d:playArmatureOnce("anjinTX_dianliang2",nil,ccp(70,70),1,f,0,function()if b then b()end
end)d:delayDoCallback(e,45,function()if c.playRankEffectOnRankUp and c.rankEffectName then local a=c.rankEffectPos d:
playArmature(c.rankEffectName,nil,ccp(a[1],a[2]),1,f,0,nil,nil,c.rankEffectScale)end end)end,nil,1.2)d:delayDoCallback(e
,10,function()end)end function onButtonYulan(a)local b=a._tierCfg g.moduleManager.open(g.panelNameConst[b.newArmPanelKey
],a.arm)end function onPanelItem1(a)local b=a._tierCfg local c=a.arm.dbItem local d=c[b.costItemField]or{}if b.costMode
=="pet"then if c[b.costItemField]then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d})end else
if d[1]and d[1][1]then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=d[1][1]})end end end
function onPanelItem2(a)local b=a._tierCfg local c=g.mainData.userdata.currentConfig[b.configNumberKey]local d=a.arm[b.
rankField]*c[2]+a.select_level local e=a.arm.dbItem if b.costMode=="pet"then local f=e[b.costItem2Field]or{}if f[d]and f
[d][1]then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=f[d][1]})end else local h=e[b.
costItemField]or{}if h[1]and h[1][2]then g.moduleManager.open(g.panelNameConst.bagGuidePanel,{type="item",data=h[1][2]})
end end end function onPanelAttr(a,b)local c=a._tierCfg local d=g.mainData.userdata.currentConfig[c.configNumberKey]
local e=nil if b==d[1]then e=a.arm.dbItem[c.unionField]end g.moduleManager.open(g.panelNameConst[c.attrPanelKey],{rank=b
,arm=a.arm,[c.unionField]=e,})end function createTabSound(a)local b=a._tierCfg local c={}c["Button_back"]=g.soundConst.
SOUND_UI_NORMAL_BACK if b.includeExtraSoundKeys then c["Button_achievement_finish"]=g.soundConst.SOUND_UI_NORMAL_CLICK c
["Panel_item3"]=g.soundConst.SOUND_CHAT_SEND_BTN end c["Button_gift"]=g.soundConst.SOUND_UI_NORMAL_CLICK c["Panel_item1"
]=g.soundConst.SOUND_CHAT_SEND_BTN c["Panel_item2"]=g.soundConst.SOUND_CHAT_SEND_BTN c["Panel_effect1"]=g.soundConst.
SOUND_CHAT_SEND_BTN c["Panel_effect2"]=g.soundConst.SOUND_CHAT_SEND_BTN c["Panel_effect3"]=g.soundConst.
SOUND_CHAT_SEND_BTN c["Button_yulan"]=g.soundConst.SOUND_UI_NORMAL_CLICK return c end function createEventTable(a)local
b=a._tierCfg local c={}c["Button_back"]=function()a:close()end c["Button_level"]=function()a[b.onButtonMethodName](a)end
c["Button_gift"]=function()if a.arm[b.routeField]==0 then g.moduleManager.open(g.panelNameConst[b.routePanelKey],a.arm)
else g.moduleManager.open(g.panelNameConst[b.giftPanelKey],{a.arm})end end c["Button_yulan"]=function()a:onButtonYulan()
end c["Panel_item1"]=function()a:onPanelItem1()end c["Panel_item2"]=function()a:onPanelItem2()end c["Panel_effect1"]=
function()a:onPanelAttr(1)end c["Panel_effect2"]=function()a:onPanelAttr(2)end c["Panel_effect3"]=function()a:
onPanelAttr(3)end return c end function getName(a)return g.panelNameConst[a._tierCfg.panelNameKey]end end end,true)_R(
"ui/tierPromotion/BaseTierPromotionUtil",function(...)module(...,_SU"BasePanel",_PS)_M=getfenv(1)_activateJsonName=
"UI_arm_purpleGold_activate"_skillJsonName="UI_arm_purpleGold_skill"_skillItemField=nil _attrItemField=nil _panelNameKey
=nil COMMON_EFFECT_RES={"common/zijin_xuanwoTX","common/zijinpingTX_yan","common/zijin_mowangTX1",
"common/anjinTX_dianliang2","common/anjinTX_dianliang1","common/fushi_xin",}TIER_SPECS={colorGold={tierKey="colorGold",
tierCap="ColorGold",proxyDepField="ArmColorGoldProxy",utilDepField="ArmColorGoldUtil",giftChangeNoteKey=
"COLOR_GOLD_GIFT_CHANGE",sendCloseNote=true,maxStage=8,maxLang="ui_4383",stageFmtLang="translate_3133",specialAttrLang=
"translate_3134",maxCondLang="translate_3135",prereqFailLang="translate_3136",prereqMaxMethod="isDarkGoldMax",okPanelKey
="armColorGoldOkPanel",newArmPanelKey="armColorGoldNewArmPanel",attrPanelKey="armColorGoldAttrPanel",suitTipsPanelKey=
"armColorGoldSuitTipsPanel",suitAddMethod="getColorGoldSuitAdd",canUpMethodName="setCanColorGoldUp",showOkMethodName=
"showUpColorGoldOkPanel",onButtonMethodName="onButtonColorGold",jieItemGlobalName="HeroColorGoldJieItem",rankEffectName=
"hero_colorgold_effect",rankEffectPos={75,76},rankEffectScale=1.1,includeLegacyJieHelpers=true,includeExtraSoundKeys=
true,optionalGiftPoint=false,hasRankIconL=true,floatPanelThree=true,},trayGold={tierKey="trayGold",tierCap="TrayGold",
proxyDepField="ArmTrayGoldProxy",utilDepField="ArmTrayGoldUtil",giftChangeNoteKey="TRAY_GOLD_GIFT_CHANGE",sendCloseNote=
true,maxStage=8,maxLang="ui_4800",stageFmtLang="translate_3722",specialAttrLang="translate_3723",maxCondLang=
"translate_3724",prereqFailLang="translate_3789",prereqMaxMethod="isColorGoldMax",okPanelKey="armTrayGoldOkPanel",
newArmPanelKey="armTrayGoldNewArmPanel",attrPanelKey="armTrayGoldAttrPanel",suitTipsPanelKey="armTrayGoldSuitTipsPanel",
canUpMethodName="setCanTrayGoldUp",showOkMethodName="showUpTrayGoldOkPanel",onButtonMethodName="onButtonTrayGold",
jieItemGlobalName="HeroTrayGoldJieItem",rankEffectName="hero_traygold_effect",rankEffectPos={70,62},rankEffectScale=1.0,
includeLegacyJieHelpers=true,includeExtraSoundKeys=true,optionalGiftPoint=false,hasRankIconL=true,floatPanelThree=true,}
,gildGold={tierKey="gildGold",tierCap="GildGold",proxyDepField="AwakeGildGoldProxy",utilDepField="AwakeGildUtil",
giftChangeNoteKey="GILD_GOLD_GIFT_CHANGE",sendCloseNote=false,maxStage=8,maxLang="translate_4241",stageFmtLang=
"translate_4242",specialAttrLang="translate_4243",maxCondLang="translate_4244",prereqFailLang="translate_4245",
prereqMaxMethod="isDarkGoldMax",okPanelKey="awakeGildGoldOkPanel",newArmPanelKey="awakeGildGoldNewArmPanel",attrPanelKey
="awakeGildGoldAttrPanel",suitTipsPanelKey="armGildGoldSuitTipsPanel",canUpMethodName="setCanGildGoldUp",
showOkMethodName="showUpGildGoldOkPanel",onButtonMethodName="onButtonGildGold",rankEffectName="hero_gildGold_effect",
rankEffectPos={70,70},rankEffectScale=1.0,bgEffectName="liujinUI_bg_effect",bgEffectPos={362,247},
includeLegacyJieHelpers=false,includeExtraSoundKeys=false,optionalGiftPoint=true,hasRankIconL=false,floatPanelThree=
false,initGildStyle=true,},}SLOT_SPECS={arm={slotKey="arm",slotCap="Arm",configPrefix="arm",readerPrefix="arm",costMode=
"pair",},awake={slotKey="awake",slotCap="Awake",configPrefix="jewel",readerPrefix="awake",costMode="pair",},pet={slotKey
="pet",slotCap="Pet",configPrefix="pet",readerPrefix="pet",costMode="pet",},treasure={slotKey="treasure",slotCap=
"Treasure",configPrefix="treasure",readerPrefix="treasure",costMode="pair",},}function buildTierPanelConfig(a,b,c)local
d=assert(TIER_SPECS[a],"Unknown tierKey: "..tostring(a))local e=assert(SLOT_SPECS[b],"Unknown slotKey: "..tostring(b))
local f={}for g,h in pairs(d)do f[g]=h end for i,j in pairs(e)do f[i]=j end local k=f.tierKey local l=f.tierCap local m=
f.slotKey local n=f.slotCap f.rankField=k.."_rank"f.levelField=k.."_level"f.routeField=k.."Route"f.costItemField=k..
"_cost_item"f.costItem2Field=k.."_cost_item2"f.costNumField=k.."_cost_num"f.costCoinField=k.."_cost_coin"f.beforeIdField
="before_"..k f.afterIdField="after_"..k f.suitSkillField=k.."suit_skill_id"f.unionField=k.."_union1"f.giftPointField=k
.."_gift_point"f.allAttsField=k.."_all_atts"f.attsField=k.."_atts"f.isMaxMethod="is"..l.."Max"f.getRankLevelMethod="get"
..l.."RankAndLevel"f.getNextRankLevelMethod="getNext"..l.."RankAndLevel"f.rpcMethodName="send"..n.."To"..l f.
configNumberKey=f.configPrefix.."_"..k.."_number"f.upReaderName=f.readerPrefix..l.."UpReader"f.panelNameKey=m..l..
"Panel"f.routePanelKey=m..l.."RoutePanel"f.giftPanelKey=m..l.."GiftPanel"f.sufficientColor={0xff,0xff,0xff}f.
completeTitleLang="translate_3164"f.strokeGiftAndAttrRows=true f.playRankEffectOnInit=true f.playRankEffectOnRankUp=true
f.armBgPos={0,150}local o=f.rankEffectName and("common/"..f.rankEffectName)or"common/zijin_baoshiTX"local p={o}for q=1,#
COMMON_EFFECT_RES do p[#p+1]=COMMON_EFFECT_RES[q]end if f.bgEffectName then p[#p+1]="common/"..f.bgEffectName end f.
resList=p if type(c)=="table"then for r,s in pairs(c)do f[r]=s end end return f end _B(_M,"ctor",5435)function
initLayout(a)a.panel=g.baseJsonUI:new(a._activateJsonName)a:addWidget(a.panel)a.listView=a.panel:getUIByName(
"ListView_head")a.bg1=a.panel:getUIByName("Image_bg_left")a.bg2=a.panel:getUIByName("Image_bg_right")a.title=a.panel:
getUIByName("Image_active")a.listViewSize=CCSize(a.listView:getSize().width,a.listView:getSize().height)a.itemHeight=0
end function initData(a)local b=a[a._skillItemField]local c=a[a._attrItemField]local d=false if a.skillAdd and next(a.
skillAdd)then for e,f in pairs(a.skillAdd)do for h,i in ipairsByKey(f)do for j,k in ipairs(i)do if not d then local l=g.
baseJsonUI:new(a._skillJsonName)a.listView:pushBackCustomItem(l)a.itemHeight=a.itemHeight+l:getSize().height d=true end
local m=b:new()m:setData({record=g.databaseManager.herogiftReader:getRowById(k),suitNum=h})a.listView:
pushBackCustomItem(m)a.itemHeight=a.itemHeight+m:getSize().height end end end end if a.attrAdd and next(a.attrAdd)then
local n=c:new()n:setDataTips(a.attrAdd)a.listView:pushBackCustomItem(n)a.itemHeight=a.itemHeight+n:getSize().height end
if a.itemHeight<=0 then a.itemHeight=10 end a.listView:setSize(CCSize(a.listViewSize.width,a.itemHeight))local o=(a.bg1:
getSize().height*a.bg1:getScaleY()+a.itemHeight-a.listViewSize.height)/a.bg1:getSize().height local p=(a.bg2:getSize().
height*a.bg2:getScaleY()+a.itemHeight-a.listViewSize.height)/a.bg2:getSize().height local q=1.2 local r=q*o+(1-q)*a.bg1:
getScaleY()local s=q*p+(1-q)*a.bg2:getScaleY()a.bg1:setScaleY(r>0 and r or 0.1)a.bg2:setScaleY(s>0 and s or 0.1)a.title:
setPositionY(a.title:getPositionY()+(a.itemHeight-a.listViewSize.height)/2)a.listView:setPositionY(a.listView:
getPositionY()-(a.itemHeight-a.listViewSize.height)/2)end _B(_M,"play",4223,"getName",740)end)_R(
"ui/tierPromotion/BaseUpgradeOkPanel",function(...)module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
function loadRes(a)if a._extraRes then for b,c in ipairs(a._extraRes)do g.assetManager:loadRes(c)end end super.loadRes(a
)end function removeRes(a)if a._extraRes then for b,c in ipairs(a._extraRes)do g.assetManager:removeRes(c)end end super.
removeRes(a)end function initLayout(a)if not a._uiJson then super.initLayout(a)if a._afterInitLayout then a:
_afterInitLayout()end return end a.panel=g.baseJsonUI:new(a._uiJson)a:addWidget(a.panel)a.title=a.panel:getUIByName(
"Image_title")a.image_bg_attr=a.panel:getUIByName("Image_bg_attr")a.image_shadow=a.panel:getUIByName("Image_shadow")a.
label_unlock=a.panel:getUIByName("Label_unlock")a.image_bg_des=a.panel:getUIByName("Image_bg_des")a.label_des=a.panel:
getUIByName("Label_des")a.panel_hero=a.panel:getUIByName("Panel_hero")a.panel_up=a.panel:getUIByName("Panel_up")a.
panel_gift=a.panel:getUIByName("Panel_gift")g.util.addLabelStrokeHex(a.label_unlock,"5c3320")if a._starMode=="bingfu"
then a.pl_star1=a.panel:getUIByName("Panel_pos1")a.pl_star2=a.panel:getUIByName("Panel_pos2")a.lb_note=a.panel:
getUIByName("Label_des1")a.img_note=a.panel:getUIByName("Image_jiantou")a.star1=a.PetAdvanceStarView:new()a.star2=a.
PetAdvanceStarView:new()a.star1:regUI(a.pl_star1,100)a.star2:regUI(a.pl_star2,100)elseif a._starMode=="pet"then a.
labelName1=a.panel:getUIByName("Label_name1")a.pl_star2=a.panel:getUIByName("Panel_star2")a.pl_star1=a.panel:
getUIByName("Panel_star1")a.img_pointBig=a.panel:getUIByName("Image_pointBig")a.pl_star1_out=a.panel:getUIByName(
"Panel_panelStar1_out")a.panel_skill=a.panel:getUIByName("Panel_skill")g.util.addLabelStrokeHex(a.labelName1,"000000")a.
panel_skill:setVisible(false)a.star1=a.PetAdvanceStarView:new()a.star2=a.PetAdvanceStarView:new()a.star1:regUI(a.
pl_star2,200)a.star2:regUI(a.pl_star1,200)else a.labelName1=a.panel:getUIByName("Label_name1")a.labelName2=a.panel:
getUIByName("Label_name2")g.util.addLabelStrokeHex(a.labelName1,"000000")g.util.addLabelStrokeHex(a.labelName2,"000000")
end local b=a.DialogTyper or DialogTyper a._dialogLbl=b:new()a._dialogLbl:regLabel(a.label_des)local c=a._attrCount or 4
for d=1,c do a[string.format("label_attrName%s",d)]=a.panel:getUIByName(string.format("Label_attrName%s",d))a[string.
format("label_attrBefore%s",d)]=a.panel:getUIByName(string.format("Label_attrBefore%s",d))a[string.format(
"label_attrAfter%s",d)]=a.panel:getUIByName(string.format("Label_attrAfter%s",d))a[string.format("image_point%s",d)]=a.
panel:getUIByName(string.format("Image_point%s",d))a[string.format("label_num%s",d)]=a.panel:getUIByName(string.format(
"Label_num%s",d))a[string.format("image_add%s",d)]=a.panel:getUIByName(string.format("Image_add%s",d))a[string.format(
"panel_attr%s",d)]=a.panel:getUIByName(string.format("Panel_attr%s",d))end a.panel_add=a.panel:getUIByName("Panel_add")
if a._heroPosY then a.panel_hero:setPositionY(a._heroPosY)end if a._titleWord then a.title:loadTexture(string.format(
"%s%s.png",g.resPathConst.PublicWordSource,a._titleWord))elseif a._titlePublicSource then a.title:loadTexture(string.
format("%s%s.png",g.resPathConst.PublicSource,a._titlePublicSource))end if a._afterInitLayout then a:_afterInitLayout()
end end function _applyNameColors(a,b,c)local d,e,f=g.qualityColourConst.getColourByQualityId(b)a.labelName1:setColor(
ccc3(d,e,f))local h,i,j=g.qualityColourConst.getColourByQualityId(c or b)a.labelName2:setColor(ccc3(h,i,j))end function
_applyHeroGift(a,b,c,d)if b then a.haveGift=true local e=g.databaseManager.herogiftReader:getRowById(b)a.label_unlock:
setText(e["name"])a.label_des:setText(d and e["des"]or" ")a.des=e["des"]or c else a.haveGift=false a.panel_gift:
setVisible(false)end end function _applyTypedGift(a,b,c,d)if b then a.haveGift=true local e=(b.type==1)and g.
databaseManager.herogiftReader or g.databaseManager[c]local f=e:getRowById(b.gift_id)a.label_unlock:setText(f["name"])a.
label_des:setText(" ")a.des=f["des"]or(d and f[d])or"des"else a.panel_gift:setVisible(false)end end function
_setAttrRow(a,b,c,d,e,f,g)local h=a[string.format("label_attrName%s",b)]local i=a[string.format("label_attrBefore%s",b)]
local j=a[string.format("label_attrAfter%s",b)]local k=a[string.format("label_num%s",b)]if c~=nil then h:setText(c)i:
setText(d)j:setText(e)k:setText(g or 0)a.attr_add[b]=f~=nil and f or(e-d)else h:setVisible(false)i:setVisible(false)j:
setVisible(false)k:setVisible(false)a[string.format("image_point%s",b)]:setVisible(false)a[string.format("image_add%s",b
)]:setVisible(false)end end function _updateBingfuStyleValue(a,b,c,d)a:_applyTypedGift(a.item:getNextProgressGift(b),
"skillReader",c)a.star1:setStarNum(b)a.star2:setStarNum(b+1)a.attr_add={}local e=g.databaseManager.affixReader local f=d
and a.item.attrMap or a.item.attrMapShow local h=d and a.item:getProgressAdd(1)or nil for i=1,6 do local j=f[i]if j then
local k=j[1]local l=d and j[2]or a.attr_before[k]local m=d and(j[2]+h[i][2])or j[2]a:_setAttrRow(i,e:getName(k),l,m)else
a:_setAttrRow(i,nil)end end end _B(_M,"_playPanelAddBounce",7713)function playActionAttr(a)local b=a.UIEffectUtil or
UIEffectUtil b:playFadeInAndMoveTo(a.panel_attr1,0,13,-40,nil,function()end)b:playFadeInAndMoveTo(a.panel_attr2,8,21,-40
)b:playFadeInAndMoveTo(a.panel_attr3,16,29,-40)b:playFadeInAndMoveTo(a.panel_attr4,24,37,-40)a:_playPanelAddBounce(37)
end function playAction(a)if not a._uiJson then super.playAction(a)return end local b=a.UIEffectUtil or UIEffectUtil b:
playScaleToAndFadeIn(a.title,134,143,2.7)if a._starMode~="pet"then b:playFadeIn(a.image_shadow,122,125)end if a.haveGift
then b:playFadeIn(a.image_bg_des,316,321)b:playFadeIn(a.label_unlock,316,321)b:delayDoCallback(a.label_des,321,function(
)a._dialogLbl:setText(a.des)end)end b:playFadeIn(a.image_bg_attr,146,175,nil)if a._starMode=="pet"then b:playFadeIn(a.
labelName1,160,166)a.pl_star2:setVisible(false)a.img_pointBig:setVisible(false)a.pl_star1_out:setVisible(false)b:
delayDoCallback(a.pl_star2,160,function()a.pl_star2:setVisible(true)local c=function()b:playArmatureOnce(
"chongwushengxingTX_bomb",nil,ccp(0,-10),23,a.pl_star1_out)b:playScaleTo2(a.pl_star1_out,0.1,2.7,1,0,12,24)AudioEngine.
playEffectByID(488)a:playActionAttr()end a.star1:playScaleTo(function()b:playFadeIn(a.img_pointBig,1,5,c)end)AudioEngine
.playEffectByID(487)end)for c=1,4 do a["panel_attr"..c]:setVisible(false)end a.panel_add:setVisible(false)local d,e=a.
panel_add:getPosition()a.panel_add:setPosition(ccp(d,e-40))b:delayDoCallback(a.panel,112,function()g.motionManager:
shakeScreen(a.panel)end)return end if a._starMode=="bingfu"then b:playFadeIn(a.lb_note,158,162)b:playFadeIn(a.pl_star1,
162,166)b:playFadeIn(a.img_note,166,170)b:playFadeIn(a.pl_star2,170,174)else b:playFadeIn(a.labelName1,160,166)b:
playFadeIn(a.labelName2,160,166)end local f=a._attrCount or 4 for h=1,f do local i=175+(h-1)*5 local j=(h==1)and
function()AudioEngine.playEffectByID(413)end or nil b:playFadeInAndMoveTo(a["panel_attr"..h],i,i+7,-40,nil,j)end a.
panel_add:setVisible(false)local k,l=a.panel_add:getPosition()a.panel_add:setPosition(ccp(k,l-40))a:_playPanelAddBounce(
206)b:delayDoCallback(a.panel,112,function()g.motionManager:shakeScreen(a.panel:getParent(),2,1,2/60,1,nil)end)end
function playAction12(a)a:setBlackBg(true)a:setOutSideClose(true)end function playLabelRoll(a)if a._isClosing then return end local eff=a.UIEffectUtil or UIEffectUtil local inst=eff and eff.isInstant and eff.isInstant()local mt=math.max(0.05,0.5/((eff and eff.getSpeedScale and eff.getSpeedScale())or 3))local b=a.
_rollCount or 4 for c=1,b do if a.attr_add and a.attr_add[c]then local lbl=a["label_num"..c]if lbl and not tolua.isnull(lbl)then if inst then lbl:setText(a.attr_add[c])else g.numberUtil:numberMotion({["label"]=lbl,
["startNumber"]=0,["endNumber"]=a.attr_add[c],["motionTime"]=mt,["motionSection"]=10,["maxScale"]=1.3,})end end end end end
function _playCommonSwirlEffects(a)local b=a.UIEffectUtil or UIEffectUtil AudioEngine.playEffectByID(10)b:
playArmatureOnce("jinjiechenggong_xuanwoTX_1",nil,ccp(g.config.fixSize.width/2,768/2),1,a.panel,1)b:playArmatureOnce(
"jinjiechenggong_xuanwoTX_2",nil,ccp(g.config.fixSize.width/2-402,768/2-356),1,a.panel_hero,-1)b:playArmatureOnce(
"baowuhuodeTX_up",nil,ccp(160,20),62,a.panel_up)b:playArmatureOnce("baowuhuodeTX_down",nil,ccp(160,50),126,a.panel_up)b:
playArmature("jinjiechenggong_guangTX",nil,ccp(160,100),113,a.panel_hero)b:playArmatureOnce(
"jinjiechenggong_hengfuguangTX_1",nil,ccp(0,0),140,a.title)local c=b:playArmatureOnce("jinjiechenggong_hengfuguangTX_2",
nil,ccp(0,0),140,a.title,-100)c:setScale(1.4)return b end function playEffect(a)if not a._giftEffectMode then super.
playEffect(a)return end local b=a:_playCommonSwirlEffects()if a._giftEffectMode=="no_gift"then return elseif a.
_giftEffectMode=="bingfu_gift"then local c=a.item:getNextProgressGift(a.item.progress_level-1)local d=function()if c.
type==1 then b:playArmature("tianfujiesuoTX","tianfujiesuoTX_changtai",ccp(167,90),0,a.panel_gift)end end local e=
function()if a.haveGift then AudioEngine.playEffectByID(411)end end if c.type==1 then b:playArmatureOnce(
"tianfujiesuoTX","tianfujiesuoTX_dongtai",ccp(167,90),241,a.panel_gift,nil,d,e)else b:playArmature("jinengjiesuoTX",
"jinengjiesuoTX_dongtai",ccp(167,90),241,a.panel_gift,nil,d,e)end end end function _creatImage(a)if a._useHeroArmature
then return super._creatImage(a)elseif a._iconEffectKey then local b=a[a._iconEffectKey]:new()b:setDbInfo(a.item.dbItem)
b:setScaleIcon(0.7)return b elseif a._bigIconField then local c=a.BaseItemBigIcon:new()c:setItemInfo(a[a._bigIconField])
return c end return super._creatImage(a)end function _creatArmture(a)if a._useHeroArmature then return super.
_creatArmture(a)end return a:_creatImage()end function addArmatureFirst(a)if a._useHeroArmature then super.
addArmatureFirst(a)return end local eff=a.UIEffectUtil or UIEffectUtil local b=a:_creatArmture()a.armature=b if a._brochureArmatureMode then b:setPosition(ccp(
300,240))b:setAnchorPoint(ccp(0.5,0.5))else b:setPosition(ccp(160,120))b:setScale(1.15)end a.panel_hero:addChild(b)local
c=CCArray:create()c:addObject(CCDelayTime:create(eff.effSec(62)))c:addObject(CCCallFunc:create(function()if b and not tolua.isnull(b)then b:setVisible(false)end end))
b:runAction(CCSequence:create(c))end function addArmatureShadow(a)if a._brochureArmatureMode then return end super.
addArmatureShadow(a)end function addArmature(a)if not a._brochureArmatureMode then super.addArmature(a)return end local eff=a.UIEffectUtil or UIEffectUtil local
b=a:_creatImage()b:setPosition(ccp(300,180))b:setAnchorPoint(ccp(0.5,0.5))a.panel_hero:addChild(b)b:setVisible(false)
local c=CCArray:create()c:addObject(CCDelayTime:create(eff.effSec(62)))c:addObject(CCCallFunc:create(function()if b and not tolua.isnull(b)then b:setVisible(true)
b:setScale(0.52)end end))c:addObject(CCScaleTo:create(eff.effSec(3),1))c:addObject(CCScaleTo:create(eff.effSec(43),1.3))c:addObject(CCScaleTo:
create(eff.effSec(4),0.52))c:addObject(CCCallFunc:create(function()if b and not tolua.isnull(b)then b:setVisible(false)end if a.armature and not tolua.isnull(a.armature)then a.armature:setVisible(true)end end))b:
runAction(CCSequence:create(c))end function dispose(a)if a._disposeStarsInDispose then a.star1:dispose()a.star2:dispose(
)end super.dispose(a)end function close(a)if a._disposeStarsInClose then a.star1:dispose()a.star2:dispose()a.haveGift=
nil super.close(a)return end if a.effect_bg then a.effect_bg:removeFromParentAndCleanup(true)a.effect_bg=nil end local b
=a._closeCallbackField local c=b and a[b]or nil super.close(a)if c then c()end end end)_R("ui/tiledMap/AStarUtil",
function()return function(...)module(...,_PS)local INF=1/0 local cachedPaths=nil local debugEnabled=false local
lastDebugInfo=nil local function record_debug(a,b,c,d,e)if not a then return end lastDebugInfo={found=b,visitedCount=#d,
openCount=#e,pathLength=c and#c or 0}if type(a)=="function"then a(lastDebugInfo,c,d,e)end end function dist(a,b,c,d)
return math.sqrt(math.pow(c-a,2)+math.pow(d-b,2))end function dist_between(a,b)return dist(a.x,a.y,b.x,b.y)end function
heuristic_cost_estimate(a,b)return dist(a.x,a.y,b.x,b.y)end _B(_M,"is_valid_node",102)function lowest_f_score(a,b)local
c,d=INF,nil for e,f in ipairs(a)do local g=b[f]if g<c then c,d=g,f end end return d end function neighbor_nodes(a,b)
local c={}for d,e in ipairs(b)do if a~=e and is_valid_node(a,e)then table.insert(c,e)end end return c end function
not_in(a,b)for c,d in ipairs(a)do if d==b then return false end end return true end function remove_node(a,b)for c,d in
ipairs(a)do if d==b then a[c]=a[#a]a[#a]=nil break end end end function unwind_path(a,b,c)if b[c]then table.insert(a,1,b
[c])return unwind_path(a,b,b[c])else return a end end function a_star(a,b,c,d,e)local f={}local g={a}local h={}local i=(
e~=nil)and e or debugEnabled if d then d=d end local j,k={},{}j[a]=0 k[a]=j[a]+heuristic_cost_estimate(a,b)while#g>0 do
local l=lowest_f_score(g,k)if l==b then local m=unwind_path({},h,b)table.insert(m,b)record_debug(i,true,m,f,g)return m
end remove_node(g,l)table.insert(f,l)local n={}if d then n=d(l)end for o,p in ipairs(n)do if not_in(f,p)then local q=j[l
]+dist_between(l,p)if not_in(g,p)or q<j[p]then h[p]=l j[p]=q k[p]=j[p]+heuristic_cost_estimate(p,b)if not_in(g,p)then
table.insert(g,p)end end end end end record_debug(i,false,nil,f,g)return nil end function set_debug(a)debugEnabled=not
not a end function get_last_debug_info()return lastDebugInfo end function clear_cached_paths()cachedPaths=nil end
function distance(a,b,c,d)return dist(a,b,c,d)end function path(a,b,c,d,e,f)if not cachedPaths then cachedPaths={}end if
not cachedPaths[a]then cachedPaths[a]={}elseif cachedPaths[a][b]and not d then return cachedPaths[a][b]end return
a_star(a,b,c,e,f)end end end,true)_R("ui/tiledMap/CollisionUtil",function(...)module(...,_PS)function getDis(a,b)local c
=a.x or a[1]local d=a.y or a[2]local e=b.x or b[1]local f=b.y or b[2]local g=c-e local h=d-f local i=math.sqrt(g*g+h*h)
return i end function normalize(a)local b=a[1]or a.x local c=a[2]or a.y local d=math.sqrt(b*b+c*c)if type(a)=="table"
then a[1]=b/d a[2]=c/d end a.x=b/d a.y=c/d end function dot(a,b)local c=a.x or a[1]local d=a.y or a[2]local e=b.x or b[1
]local f=b.y or b[2]return c*e+d*f end function floatAccurateN(a,b)if type(a)~="number"then return a;end b=b or 0;b=math
.floor(b)if b<0 then b=0;end local c=10^b local d=math.floor(a*c);local e=d/c;return e;end function vectorProduct(a,b)
local c=a.x or a[1]local d=a.y or a[2]local e=b.x or b[1]local f=b.y or b[2]return c*f-e*d end function add(a,b)return{x
=a.x+b.x,y=a.y+b.y}end function sub(a,b)return{x=a.x-b.x,y=a.y-b.y}end function calCirclePos(a,b,c)return add(a,{x=math.
cos(c)*b,y=math.sin(c)*b}),sub(a,{x=math.cos(c)*b,y=math.sin(c)*b})end function changeRotationToInverse(a)a=a or 0 if a<
0 then a=a+360 end return a or 0 end function polyon(a,b,c,d)local e={}e.name=a or"polyon"e.offset={b.x or b[1]or 0,b.y
or b[2]or 0}e.rotation=math.rad(changeRotationToInverse(d))e._tempVertices={}for f,g in ipairs(c)do local h=c[f][1]local
i=c[f][2]table.insert(e._tempVertices,{x=h,y=i})end e._vertices={}for j,k in ipairs(c or{})do local l=(c[j][1]*math.cos(
e.rotation))-(c[j][2]*math.sin(e.rotation))local m=(c[j][1]*math.sin(e.rotation))+(c[j][2]*math.cos(e.rotation))table.
insert(e._vertices,{x=l,y=m})end e._edges={}for n=1,#e._vertices do table.insert(e._edges,createSegment(e._vertices[n],e
._vertices[1+n%(#e._vertices)]))end e.centerPoint={x=0,y=0}e._centerToAnchorDistance=getDis({0,0},e.offset)e.
_centerToAnchorRadian=math.atan2(e.offset[2],e.offset[1])return e end function createSegment(a,b)local c={pointA=a,
pointB=b,dir={b.x-a.x,b.y-a.y}}return c end function printPolygon(a)print(a.name.." offset ",a.offset[1],a.offset[2])
print(a.name.." centerPoint ",a.centerPoint.x,a.centerPoint.y)print(a.name..
"模板顶点信息：===========================================")for b,c in ipairs(a._tempVertices)do print(string.format(
"x = %f, y = %f",a._tempVertices[b].x,a._tempVertices[b].y))end print(a.name..
"模板顶点信息：===========================================")print(a.name.."实际顶点信息：===========================================")
for d,e in ipairs(a._vertices)do print(string.format("x = %f, y = %f",a._vertices[d].x,a._vertices[d].y))end print(a.
name.."实际顶点信息：=======================================")print(a.name.."边信息：===========================================")
for f,g in ipairs(a._edges)do print(string.format("dir = (%f,%f)",a._edges[f].dir[1],a._edges[f].dir[2]))end print(a.
name.."边信息：=======================================")end function setPolyon(a,b,c,d)d=changeRotationToInverse(d)or 0
local e=math.rad(d)a.rotation=e local f=a._centerToAnchorRadian+e local g=a._centerToAnchorDistance*math.cos(f)local h=a
._centerToAnchorDistance*math.sin(f)a.centerPoint.x=b+g a.centerPoint.y=c+h for i,j in ipairs(a._vertices)do local k=a.
_tempVertices[i].x local l=a._tempVertices[i].y a._vertices[i].x=a.centerPoint.x+(k*math.cos(a.rotation))-(l*math.sin(a.
rotation))a._vertices[i].y=a.centerPoint.y+(k*math.sin(a.rotation))+(l*math.cos(a.rotation))end for m=1,#a._vertices do
local n=a._vertices[m]local o=a._vertices[1+m%(#a._vertices)]a._edges[m].pointA=n a._edges[m].pointB=o a._edges[m].dir[1
]=o.x-n.x a._edges[m].dir[2]=o.y-n.y end end function detectorPolygonvsPolygon(a,b)local c={}local d={}local e={}for f,g
in ipairs(a._edges)do e[1]=g.dir[2]e[2]=-g.dir[1]c[1],c[2]=getProjectionWithAxis(a,e)d[1],d[2]=getProjectionWithAxis(b,e
)if not projectionContains(c,d)then return false end end for h,i in ipairs(b._edges)do e[1]=i.dir[2]e[1]=-i.dir[1]c[1],c
[2]=getProjectionWithAxis(a,e)d[1],d[2]=getProjectionWithAxis(b,e)if not projectionContains(c,d)then return false end
end return true end function getProjectionWithAxis(a,b)normalize(b)local c=dot(a._vertices[1],b)local d=c for e,f in
ipairs(a._vertices)do local g=dot(f,b)if g<c then c=g end if g>d then d=g end end return floatAccurateN(c,3),
floatAccurateN(d,3)end function projectionContains(a,b)local c=a[1]local d=a[2]local e=b[1]local f=b[2]if d<c then c=d d
=a[1]end if f<e then e=f f=b[1]end return not(c>f or d<e)end function detectorPolygonvsPoint(a,b)local c=b.x or b[1]
local d=b.y or b[2]local e=0 for f,g in ipairs(a._edges)do local h=g.pointA local i={c-h.x,d-h.y}local j=floatAccurateN(
vectorProduct(g.dir,i),3)if j==0 then return true end if f==1 then e=j else if e*j<0 then return false end end end
return true end function test()local a=polyon("polyonA",{0,0},{{-48,68.5},{48,68.5},{95,0},{48,-68.5},{-48,-68.5},{-95,0
}},0)setPolyon(a,0,0,0)local b={x=94,y=10}print("多边形A与点B碰撞 ： ",detectorPolygonvsPoint(a,b))end function
createHexagonPolyon(a,b,c,d,e)local f={-c/2,b/2}local g={c/2,b/2}local h={a/2,0}local i={c/2,-b/2}local j={-c/2,-b/2}
local k={-a/2,0}e=e or 0 local l={f,g,h,i,j,k}local m=polyon("polyon",{0,0},l,e)setPolyon(m,d.x,d.y,e)return m end end)
_R("ui/tiledMap/TiledMap",function(...)module(...,_SU"BaseUI",_PS)TiledMapFactory=require("ui.tiledMap.TiledMapFactory")
:ins()TiledMapCamera=_RU"tiledMap.TiledMapCamera"TiledMapTouchControl=_RU"tiledMap.TiledMapTouchControl"TiledUtil=_RU
"tiledMap.TiledUtil"TileObjectDto=_RU"tiledMap.mapDto.TileObjectDto"MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
FindPathNodeDto=_RU"tiledMap.mapDto.FindPathNodeDto"MapObjectsDto=_RU"tiledMap.mapDto.MapObjectsDto"
_shouldDealBigItemInPath=true function ctor(a)super.ctor(a)a._mapItems={}a._mapItemsHash={}end function regMapData(a,b,c
,d,e,f)a._mapDataDto=b a._sightPanel=c a._eventType=d a._priority=e if f~=nil then a.mapScene=f end a._map=a.
TiledMapFactory:createMap(b)a:addChild(a._map)end function initMapTiles(a,b)local c=CCDirector:getCurrentTime()a._map:
initTiles(function(a,b,c)end)Logger.showInfo("创建大地图-初始化地块时间消耗initMapTiles--创建地块:"..(CCDirector:getCurrentTime()-c))c=
CCDirector:getCurrentTime()a:_initMapObjectsDto(b)Logger.showInfo("创建大地图-初始化地块时间消耗initMapTiles--itemdata:"..(CCDirector:
getCurrentTime()-c))c=CCDirector:getCurrentTime()a._map:initMapObjects(function(b,c,d)a:setBrightTileInfo(b,c,d)end)
Logger.showInfo("创建大地图-初始化地块时间消耗initMapTiles--itemui:"..(CCDirector:getCurrentTime()-c))end _B(_M,"setBrightTileInfo",
519)function getMap(a)return a._map end function getMapId(a)return a._mapDataDto.mapId end function getEventType(a)
return a._eventType end _B(_M,"_onTouchHandler",36)function addTouchCamera(a)if a._tiledCamera then return end a.
_tiledCamera=a.TiledMapCamera:new()a:addToTouchCamera(a,false,1,ccp(a:getPosition()))end function addToTouchCamera(a,b,c
,d,e)a._tiledCamera:addToCamera(b,c,d,e)end function addTouchesEvent(a)if a._touchControl then return end a._touchObj=
CCLayer:create()a._touchObj:setAnchorPoint(ccp(0,0))a._touchObj:setPosition(ccp(0,0))a._touchObj:setContentSize(a.
_sightPanel:getContentSize())a._touchObj:setTouchEnabled(true)a:addChild(a._touchObj,2)a._touchControl=a.
TiledMapTouchControl:new()a._touchControl:regTouchObject(a._touchObj,a:getMoveScaObj(),a._priority)a._touchControl:
regTouchEventCall(a,a.onTouchesBegan,a.onTouchesMoved,a.onTouchesEnded)a._touchControl:regTouchAct(a,a._onMovingAct,a.
_onScaleAct,a._onTouchPoint)a._touchControl:regBoundAct(a,a.getAdaptMapBound)end function getMoveScaObj(a)return a end
function getMapScaRatio(a)return a:getMoveScaObj():getScale()end function setClickSwitch(a,b)if a._touchControl then a._touchControl.isClick=b end
end _B(_M,"getAdaptMapBound",2)function setNoTouchPoint(a,b)a._noTouchPointFlag=b end function setIsNoStopMoving(a,b)a.
_isNoStopMoving=b if a._touchControl then a._touchControl:setIsNoStopMoving(b)end end _B(_M,"onTouchesBegan",103,
"onTouchesMoved",103)function onTouchesEnded(a,b,c)a._tiledCamera:resetCameraStartPos()end function _onMovingAct(a,b,c)a
._tiledCamera:updateCameraPosForTouch(c)end function setScaleAct(a,b)if a._touchControl then a._touchControl:setScaleAct(b)end if a._tiledCamera then a._tiledCamera:
resetCameraStartPos()end end function _onScaleAct(a,b,c,d,e)a:_pinWorldToScreen(b,c,d,e)a:onMapScaling(d,e)end function
_pinWorldToScreen(a,b,c,d,e)local f=d-e local g=ccp(a:getPosition())a._bound=a:getAdaptMapBound()local h,i,j,k=a._bound.
maxBound_x,a._bound.minBound_x,a._bound.maxBound_y,a._bound.minBound_y local l=ccp(g.x+b.x*f,g.y+b.y*f)if l.x>h then l.x
=h end if l.x<i then l.x=i end if l.y>j then l.y=j end if l.y<k then l.y=k end a:setPosition(l)a:onMapMoving()end _B(_M,
"onMapScaling",103,"onMapMoving",2)function _onTouchPoint(a,b)print("==============================_onTouchPoint")if a.
_noTouchPointFlag then return end local c=a:getMapCoorDtoOfPCoor(b)if c then sendNotification(a:getEventType(),c)a:
_onTouchHandler(c)end end function centerTile(a,b,c,d,e,f,g)c=c or 61 local h=a:centerPCoor(b,f)if g then a._tiledCamera
:focusToPoint(h,true)else a._tiledCamera:focusToPoint(h,false,c,d,e)end end function centerPCoor(a,b,c)local d=g.config.
designSize local e=ccp(d.width/2,d.height/2)local f=a._map:convertCoorGToP(b,ccp(0,0),true)local h=a:getMapScaRatio()or
1 local i=-(f.x*h-e.x)local j=-(f.y*h-e.y)local k=a:getAdaptMapBound()if c then if i>k.maxBound_x then i=k.maxBound_x
elseif i<k.minBound_x then i=k.minBound_x end if j>k.maxBound_y then j=k.maxBound_y elseif j<k.minBound_y then j=k.
minBound_y end end return ccp(i,j)end function getTiledPosByCoor(a,b)a._map:convertCoorGToP(b,a._mapDataDto.mapInitPos)
end function getMapCoorDtoOfPCoor(a,b)local c=a._map:convertCoorPToG(b,a._mapDataDto.mapInitPos)if c then return a.
MapCoorDto:new(c,nil)end return nil end function addItemToMap(a,b,c)local d=c.mapCoorDto a._map:addChildToTileCoor(b,d.
coor,true)b:setMapCoorDto(d)a:_addItemToIndex(b,d)end function _addItemToIndex(a,b,c)if a._mapItemsHash[b]then return
end local d=c.coorId a._mapItems[d]=a._mapItems[d]or{}table.insert(a._mapItems[d],b)a._mapItemsHash[b]=1 end function
removeItemFromMap(a,b)b:getTileObjectDto()a:_removeItemFromIndex(b)end function removeItemsFormMapForItem(a,b)if not a.
_mapItemsHash[b]then return end a._mapItemsHash[b]=nil local c=a._mapItems[b:getCoorId()]for d,e in pairs(c)do table.
remove(c,d)e:dispose()e:removeFromParent()end end function _removeItemFromIndex(a,b)if not a._mapItemsHash[b]then return
end a._mapItemsHash[b]=nil local c=a._mapItems[b:getCoorId()]for d,e in pairs(c)do if e==b then table.remove(c,d)return
end end b:dispose()b:removeFromParent()end _B(_M,"getAllBigItemDto",36)function getBigItemFromMap(a,b)local c=a.
bigBuildDto:getObjectsTable()or{}for d,e in pairs(c)do if e:isBigItemConfig()and e:checkInclude(b)then return a:
getItemFromMap(e.mapCoorDto.coor)end end end function getItemByCityBuildId(a,b)local c=a.mapObjectsDto:
getTileObjectDtoByCityBuildId(b)return a:getItemFromMap(c.mapCoorDto.coor)end function getItemFromMap(a,b)local c=g.
tiledUtil:simplreCoorToKey(b)return a._mapItems[c]or nil end function getAllItems(a)local b={}for c,d in pairs(a.
_mapItemsHash)do table.insert(b,c)end return b end function getTileItems(a)return a._mapItems end function
_initMapObjectsDto(a,b)a.mapObjectsDto=b local c=a._map:getTileObjectsConfigs()a.bigBuildDto=a.MapObjectsDto:new()for d=
0,c:count()-1 do local e=c:objectAtIndex(d)local f,g,h=a._map:parseObjectConfig(e)local i=a.MapCoorDto:new(f,nil)local j
=a.TileObjectDto:new(i,g,h)if j:isBigItemConfig()then local k=a.MapCoorDto:new(f,nil)local l=a.TileObjectDto:new(k,g,h)a
.bigBuildDto:insertTileObject(l)end if not j:canInterface()and not j:isServerObject()then a.mapObjectsDto:
insertTileObject(j)end end end _B(_M,"getCanInterFaceObjects",2)function dealBigItemCenterCoor(a,b,c)local d=a.
bigBuildDto:getObjectsTable()or{}local e=a.MapCoorDto:new(b)local f=a.MapCoorDto:new(c)for g,h in pairs(d)do if h:
isBigItemConfig()then if h:checkInclude(e)then b=h.mapCoorDto.coor end if h:checkInclude(f)then c=h.mapCoorDto.coor end
end end return b,c end function _finalizePathGraph(a,b,c,d,e,f,g,h,i)local j=a:getItemFromMap(d.coor)local k=a:
getItemFromMap(e.coor)if not j or not j[1]or not j[1].isSelfGuild then Logger.showFatal(string.format(
"getPath--请检查坐标start_coor(%s,%s)",b.x,b.y))end if not k or not k[1]or not k[1].isSelfGuild then Logger.showFatal(string.
format("getPath--请检查坐标dest_coor(%s,%s)",c.x,c.y))end if j[1]:isSelfGuild()or k[1]:isSelfGuild()then g[d.coorId].noAcross
=false g[e.coorId].noAcross=false end local l=a.bigBuildDto:getObjectsTable()or{}for m,n in pairs(l)do if n:
isBigItemConfig()then local o=g[n.mapCoorDto.coorId]if not o then o={coor=n.mapCoorDto.coor,x=n.mapCoorDto.coor.x,y=n.
mapCoorDto.coor.y,noAcross=false}local p=a:getItemByCityBuildId(n.citybuildID)a:_dealPnFunc(b,c,o,n.mapCoorDto.coor,p,i)
g[n.mapCoorDto.coorId]=o f[h]=o h=h+1 end local q=n:getSubMapCoorDto()for r,s in ipairs(q)do if s.coorId~=n.mapCoorDto.
coorId then local t=g[s.coorId]if t then t.noAcross=o.noAcross else t={coor=n.mapCoorDto.coor,x=n.mapCoorDto.coor.x,y=n.
mapCoorDto.coor.y,noAcross=o.noAcross}g[s.coorId]=t f[h]=t h=h+1 end end end end end end function getPath(a,b,c,d,e)d=d
or a._map:getMapGRect()if not d:containsPoint(c)then return false,lang("translate_3594")end if a.
_shouldDealBigItemInPath then b,c=a:dealBigItemCenterCoor(b,c)end local f,h={},{}local i,j local k=1 g.tiledUtil:
gridTraversal(d,function(d)if a._map:getMapGRect():containsPoint(d)then local l=a:getItemFromMap(d)local m={coor=d,x=d.x
,y=d.y,noAcross=false}a:_dealPnFunc(b,c,m,d,l,e)if not i and d.x==b.x and d.y==b.y then i=m end if not j and d.x==c.x
and d.y==c.y then j=m end local n=g.tiledUtil:simplreCoorToKey(d)h[n]=m f[k]=m k=k+1 end end)local l=a.MapCoorDto:new(b,
nil)local m=a.MapCoorDto:new(c,nil)a:_finalizePathGraph(b,c,l,m,f,h,k,e)return a._map:getMapPath(i,j,f,h)end function
_dealPnFunc(a,b,c,d,e,f)Logger.showFatal("派生类必须实现这个方法 _dealPnFunc")end function dispose(a)if a._touchControl then a.
_touchControl:dispose()a._touchControl=nil end if a._tiledCamera then a._tiledCamera:dispose()a._tiledCamera=nil end for
b,c in pairs(a._mapItemsHash)do b:dispose()end if a._map then a._map:dispose()a._map=nil end super.dispose(a)end end)_R(
"ui/tiledMap/TiledMapCamera",function(...)module(...,seeall("lib.Class"),_PS)function ctor(a,b)super.ctor(a,b)a.options=
b a:_initData()end function _initData(a)a._cameraSpeed=0 a.camera_nodes={}end function addToCamera(a,b,c,d,e)if not a.
camera_nodes[b]then a.camera_nodes[b]={}end a.camera_nodes[b].node=b a.camera_nodes[b].isReverse=c a.camera_nodes[b].sca
=d a.camera_nodes[b].start_pos=e if e then a:setCameraPos(b,e)end end function setCameraPos(a,b,c)local d=a.camera_nodes
[b]if d and d.node then local e,f if c.x==0 then e=0 else e=c.x/math.abs(c.x)end if c.y==0 then f=0 else f=c.y/math.abs(
c.y)end if d.isReverse then c=ccp(math.abs(c.x)*(-e),math.abs(c.y)*(-f))end if d.sca then c=ccp(c.x*d.sca,c.y*d.sca)end
d.node:setPosition(c)d.start_pos=c end end function removeFromCamera(a,b)a.camera_nodes[b]=nil end function
updateCameraPosForTouch(a,b)a:onCameraPosChange(b,true)end function updateCameraPosForOffest(a,b)a:onCameraPosChange(b)
end function onCameraPosChange(a,b,c)for d,e in pairs(a.camera_nodes)do local f=ccp(b.x,b.y)if e.node then local g=ccp(e
.node:getPosition())if c then g=e.start_pos end local h,i if f.x==0 then h=0 else h=f.x/math.abs(f.x)end if f.y==0 then
i=0 else i=f.y/math.abs(f.y)end if e.isReverse then f=ccp(math.abs(f.x)*(-h),math.abs(f.y)*(-i))end if e.sca then f=ccp(
f.x*e.sca,f.y*e.sca)end e.node:setPosition(ccpAdd(g,f))end end end function focusToPoint(a,b,c,d,e,f)for h,i in pairs(a.
camera_nodes)do local j=ccp(b.x,b.y)if i.node then local k=ccp(i.node:getPosition())local l,m if j.x==0 then l=0 else l=
j.x/math.abs(j.x)end if j.y==0 then m=0 else m=j.y/math.abs(j.y)end if i.isReverse then j=ccp(math.abs(j.x)*(-l),math.
abs(j.y)*(-m))end if i.sca then j=ccp(j.x*i.sca,j.y*i.sca)end local n=j if c then i.node:setPosition(n)i.start_pos=j
else local o=function()i.node:setPosition(n)i.start_pos=j if e then e()end end g.uiEffectUtil:playMoveTo(i.node,1,d,n,o,
f)end end end end function resetCameraStartPos(a)for b,c in pairs(a.camera_nodes)do if c and c.node then c.start_pos=
ccp(c.node:getPosition())end end end function dispose(a)for b,c in pairs(a.camera_nodes)do if c.node then c.node:
stopAllActions()end end super.dispose(a)end end)_R("ui/tiledMap/TiledMapConst",function(...)module(...,const)
HEXAGONAL_MAP=2 end)_R("ui/tiledMap/TiledMapFactory",function(...)module(...,seeall("lib.Class"),_PS)HexagonalTiledMap=
_RU"tiledMap.mapType.HexagonalTiledMap"_ins=nil function ins(a)local b=a or _M if not rawget(b,"_ins")then rawset(b,
"_ins",b:new())end return rawget(b,"_ins")end _B(_M,"ctor",1014)function initData(a)a._tiledMapTypeMap={[g.tiledMapConst
.HEXAGONAL_MAP]=a.HexagonalTiledMap,}end function _createByTypeMap(a,b,c,d,e)local f=b[c]if not f then Logger.showFatal(
e..c)return end return f:new(d)end function createMap(a,b)return a:_createByTypeMap(a._tiledMapTypeMap,b.mapType,b,
"没有找到这种类型的地图类 类型为:")end end)_R("ui/tiledMap/TiledMapTouchControl",function(...)module(...,seeall("lib.Class"),_PS)
SCALE_SPEED=0.35 SCALE_MAX=1 SCALE_MIN=0.4 MOVE_SPEED=2 function regTouchObject(a,b,c,d)a._touchObj=b a._moveScaleObj=c
a._priority=d a:_addTouchesEvent()end function regTouchAct(a,b,c,d,e)a._instance=b a._moveCall=c a._scaleCall=d a.
_touchCall=e end function regTouchEventCall(a,b,c,d,e)a._eventIns=b a._touchBeganCall=c a._touchMoveCall=d a.
_touchEndCall=e end function regBoundAct(a,b,c)a._boundObj=b a._boundCall=c end function setIsNoStopMoving(a,b)a.
_isNoStopMoving=b end function _addTouchesEvent(a)local function b(b,c)local d={}for e=1,#b/3 do d[b[e*3]]=ccp(b[e*3-2],
b[e*3-1])end if(a._isNoStopMoving)then return end for f,g in pairs(d)do a:_addToTouchMap(f,g)end a:_onTouchesBegan(d,c)
if a._touchBeganCall then a._touchBeganCall(a._instance,d,c)end end local function c(b,c)local d={}for e=1,#b/3 do d[b[e
*3]]=ccp(b[e*3-2],b[e*3-1])end a:_onTouchesMoved(d,c)if a._touchMoveCall then a._touchMoveCall(a._instance,d,c)end end
local function d(b,c)local d={}for e=1,#b/3 do d[b[e*3]]=ccp(b[e*3-2],b[e*3-1])end for f,g in pairs(d)do a:
_rmFromTouchMap(f)end a:_onTouchesEnded(d,c)if a._touchEndCall then a._touchEndCall(a._instance,d,c)end end local
function e(e,f)if a.isDispose==true then return end if not a.isClick then return end if e=="began"then sendNotification(
g.noteConst.NOTE_TOUCH_FODDER_MAP)b(f)return true elseif e=="moved"then c(f)elseif e=="ended"then d(f)elseif e==
"cancelled"then d(f)end end a._touchObj:setTouchEnabled(true)local f=a._priority-2 a._touchObj:setTouchEnabled(true)a.
_touchObj:registerScriptTouchHandler(e,true,f,false)a._touchObj:setTouchPriority(f)end function _addToTouchMap(a,b,c)a.
_touchMap=a._touchMap or{}if(a:getTouchNum()>=2)then return end if(a._touchMap[b])then return end a._touchMap[b]=c end
function _rmFromTouchMap(a,b,c)if(not a._touchMap)then return end if(not a._touchMap[b])then return end a._touchMap[b]=
nil end function getTouchNum(a)if(a._touchMap==nil)then return 0 end local b=0 for c,d in pairs(a._touchMap)do b=b+1 end
return b end function getOneTouch(a)return a._touchMap[0]end function getTwoTouch(a)if(a:getTouchNum()~=2)then Logger.
showFatal("_touchMap 里并没有两个touch 有的个数为 "..a:getTouchNum())return end return a._touchMap[0],a._touchMap[1]end function
_onTouchesBegan(a,b,c)a:stopAutoMove()local d=a:getTouchNum()if(d==1)then a:_startMovingAct(a:getOneTouch())elseif(d==2)
then a:_startScaleAct(a:getTwoTouch())end end function _onTouchesMoved(a,b,c)a:stopAutoMove()a:_onTouchActions(b)end
function _onTouchesEnded(a,b,c)a:stopAutoMove()local d=a:getTouchNum()if(d==1)then a:_startMovingAct(a:getOneTouch())
elseif(d==0)then a:_stopMovingAct()a:_stopScaleAct()end end function _startMovingAct(a,b)a:_stopScaleAct()a._movingFlag=
true a._movingTouch=b a._startMovingPos=b a._startMovingMapPos=ccp(a._moveScaleObj:getPosition())end function
_startScaleAct(a,b,c)a._isScaled=true a:_stopMovingAct()a._scaleFlag=true a._scaleTouch1=b a._scaleTouch2=c a._oriScale=
a._moveScaleObj:getScale()a._scaleMidPointWorld=ccpMidpoint(b,c)a._scaleStartDis=ccpDistance(b,c)end function
convertTouchToNodeSpace(a,b)return a._touchObj:convertTouchToNodeSpace(b)end function _onTouchActions(a,b)if(a.
_movingFlag and not a._scaleFlag)then for c,d in pairs(b)do if(c==0)then a:_onMovingAct(d)break end end elseif(not a.
_movingFlag and a._scaleFlag)then a:_onScaleAct(b)end end function _dealMovingBound(a,b,c)a._bound=a._boundCall(a.
_boundObj)local d,e,f,g=a._bound.maxBound_x,a._bound.minBound_x,a._bound.maxBound_y,a._bound.minBound_y c=ccp(c.x*
MOVE_SPEED,c.y*MOVE_SPEED)local h=ccpAdd(b,c)if h.x>d then h.x=d c.x=d-b.x end if h.x<e then h.x=e c.x=e-b.x end if h.y>
f then h.y=f c.y=f-b.y end if h.y<g then h.y=g c.y=g-b.y end return c end function _onMovingAct(a,b)if(a._startMovingPos
)then local c=ccpSub(b,a._startMovingPos)c=a:_dealMovingBound(a._startMovingMapPos,c)a._isMoved=ccpLength(c)>10 if a.
_moveCall then a._moveCall(a._instance,newPosition,c)end end end function setScaleAct(a,b)local c=g.config.designSize
local d=a._moveScaleObj:convertToNodeSpace(ccp(c.width/2,c.height/2))local e=a._moveScaleObj:getScale()local f=e+b f=
math.max(math.min(f,SCALE_MAX),SCALE_MIN)a._moveScaleObj:setScale(f)local h=a._moveScaleObj:convertToNodeSpace(ccp(c.
width/2,c.height/2))if a._scaleCall then a._scaleCall(a._instance,d,h,e,f)end end function _onScaleAct(a,b)local c,d for
e,f in pairs(b)do if(e==0)then c=f end if(e==1)then d=f end if(c and d)then local h=ccpDistance(c,d)local i=a._oriScale*
(1+(h/a._scaleStartDis-1)*SCALE_SPEED)i=math.max(math.min(i,SCALE_MAX),SCALE_MIN)local j=g.config.designSize local k=a.
_moveScaleObj:convertToNodeSpace(ccp(j.width/2,j.height/2))local l=a._moveScaleObj:getScale()a._moveScaleObj:setScale(i)
local m=l-i local n=a._moveScaleObj:convertToNodeSpace(ccp(j.width/2,j.height/2))if a._scaleCall then a._scaleCall(a.
_instance,k,n,l,i)end break end end end function stopAutoMove(a)if(a._isNoStopMoving)then return end a._moveScaleObj:
stopAllActions()end function _stopMovingAct(a)if(not a._movingFlag)then return end a._movingFlag=false if(a._movingTouch
)then local b=a._movingTouch if(not a._isMoved and not a._isScaled)then local c=a._moveScaleObj:convertToNodeSpace(b)if
a._touchCall then a._touchCall(a._instance,c)end end end a._movingTouch=nil a._startMovingPos=nil a._startMovingMapPos=
nil a._isMoved=false if(a:getTouchNum()==0)then a._isScaled=false end end function _stopScaleAct(a)if(not a._scaleFlag)
then return end a._scaleFlag=false a._scaleTouch1=nil a._scaleTouch2=nil a._oriScale=nil a._scaleMidPointWorld=nil a.
_scaleMidPointScreen=nil a._scaleStartDis=nil end function dispose(a)a.isDispose=true a._touchObj=nil a._moveScaleObj=
nil a._priority=nil a._bound=nil a._instance=nil a._moveCall=nil a._scaleCall=nil a._touchCall=nil a._eventIns=nil a.
_touchBeganCall=nil a._touchMoveCall=nil a._touchEndCall=nil end end)_R("ui/tiledMap/TiledUtil",function(...)module(...,
_PS)toKeyRate=1000 function simplreCoorToKey(a,b)return toKeyRate*b.x+b.y end function simplreKeyToCoor(a,b)local c=math
.floor(b/toKeyRate)local d=b-toKeyRate*c return ccp(c,d)end function gridTraversal(a,b,c)local d=b for e=d:getMinX(),d:
getMaxX()do for f=d:getMinY(),d:getMaxY()do c(ccp(e,f))end end end function createRadiumRect(a,b,c,d,e)d=d or 8 e=e or 1
local f=math.max(math.abs(b.x-c.x),d)local g=math.max(math.abs(b.y-c.y),d)local h=math.min(b.x,c.x)local i=math.min(b.y,
c.y)return CCRect(h-e,i-e,f,g)end end)_R("ui/tiledMap/mapDto/FindPathNodeDto",function(...)module(...,seeall("lib.Class"
),_PS)function ctor(a,b,c,d)super.ctor(a)a.coor=b a.x=b.x a.y=b.y a.noAcross=d or false end function setAcross(a,b)a.
noAcross=b end function getAcross(a)return a.noAcross end end)_R("ui/tiledMap/mapDto/MapCoorDto",function(...)module(...
,seeall("lib.Class"),_PS)function ctor(a,b,c)super.ctor(a)a:initData(b,c)end function getClassType(a)return"MapCoorDto"
end function initData(a,b,c)a.coor=b a.coorId=c or g.tiledUtil:simplreCoorToKey(a.coor)end end)_R(
"ui/tiledMap/mapDto/MapDataDto",function(...)module(...,seeall("lib.Class"),_PS)function ctor(a,b)super.ctor(a)a.mapType
=b.mapType a.filePath=b.filePath a.mapInitPos=b.mapInitPos a.mapId=b.mapId a.buildPath=b.buildPath end function
getClassType(a)return"MapDataDto"end end)_R("ui/tiledMap/mapDto/MapObjectsDto",function(...)module(...,seeall(
"lib.Class"),_PS)_B(_M,"ctor",1014)function initData(a)a.mapObjectsTable={}a.buildIdWithCoorPair={}end function
getObjectsTable(a)return a.mapObjectsTable end _B(_M,"getTileObjectDtoByMapCoorDto",2867,"getTileObjectDtoByMapCoorId",
2867)function insertTileObject(a,b)local c=b.mapCoorDto.coorId a.mapObjectsTable[c]=b if not b.citybuildID then local d=
1 end if b.citybuildID then a.buildIdWithCoorPair[b.citybuildID]=c end end function removeTileObjectByCoorId(a,b)if(a.
mapObjectsTable)then local c=a.mapObjectsTable[b]a.buildIdWithCoorPair[c.citybuildID]=nil a.mapObjectsTable[b]=nil end
end function getCoorIdByBuildId(a,b)return a.buildIdWithCoorPair[b]end function getTileObjectDtoByCityBuildId(a,b)local
c=a:getCoorIdByBuildId(b)return a.mapObjectsTable[c]end end)_R("ui/tiledMap/mapDto/TileObjectDto",function(...)module(
...,seeall("lib.Class"),_PS)MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"_classType="TileObjectDto"_superMapConstKey=
"superMapConst"_homeBuildConstKey="superMapBrawlConst"_bigItemConstKey="superMapConst"_dbManagerKey="databaseManager"
_builderReaderKey="superMapBuilderReader"_cityReaderKey="superMapCityReader"_B(_M,"ctor",2798)function getClassType(a)
return a._classType end _B(_M,"initData",3014,"setId1",2466)function getCityBuildId(a)return a.citybuildID end _B(_M,
"getId1",537,"getPlaceItemId",537)function getConfigCoor(a)return a.mapCoorDto.coor end function getConfigCoorId(a)
return a.mapCoorDto.coorId end function canInterface(a)local b=a:getBuildDb()local c=g[a._superMapConstKey].CC_ITEM_TYPE
for d,e in pairs(a.objectIds)do if b.build_type~=c.barrier and b.build_type~=c.barrier_tile then return true end end
return false end function isServerObject(a)local b=a:getBuildDb()local c=g[a._superMapConstKey].CC_ITEM_TYPE for d,e in
pairs(a.objectIds)do if b.build_type==c.base_camp then return true end end return false end function getBuildDb(a)a.
buildDb=a.buildDb or g[a._dbManagerKey][a._builderReaderKey]:getRowById(a:getId1())return a.buildDb end function
getCityDb(a)if a.citybuildID then a.cityDb=a.cityDb or g[a._dbManagerKey][a._cityReaderKey]:getRowById(a.citybuildID)
return a.cityDb end end function isBigItemConfig(a)local b=a:getBuildDb()if b.specialBuild_type==g[a._bigItemConstKey].
CC_ITEM_SPE_TYPE.big_item then return true end end function isHomeBuild(a)local b=a:getBuildDb()if b.build_type==g[a.
_homeBuildConstKey].CC_ITEM_TYPE.base_camp then return true end return false end function getSubMapCoorDto(a)a.
subCoorDto={}if a:isBigItemConfig()then local b=a:getBuildDb()for c,d in ipairs(b.sub_coors)do table.insert(a.subCoorDto
,a.MapCoorDto:new(ccp(d[1],d[2])))end return a.subCoorDto end return nil end _B(_M,"checkInclude",4951)function
getAllIds(a)return a.objectIds end function getNumOfIds(a)return table.nums(a.objectIds)end end)_R(
"ui/tiledMap/mapDto/mapDtoAdapter/MapObjectsFodderDto",function(...)module(...,_SU"tiledMap.mapDto.MapObjectsDto",_PS)
function insertTileObject(a,b)local c=b.mapCoorDto.coorId a.mapObjectsTable[c]=b end function removeTileObjectByCoorId(a
,b)if a.mapObjectsTable then a.mapObjectsTable[b]=nil end end function getTileObjectDtoByCoorId(a,b)return a.
mapObjectsTable[b]end end)_R("ui/tiledMap/mapDto/mapDtoAdapter/TileObjectEmperDto",function(...)module(...,_SU
"tiledMap.mapDto.TileObjectDto",_PS)_classType="TileObjectScuffleDto"_builderReaderKey="superMapRobBuilderReader"
_cityReaderKey="superMapRobCityReader"function isRandomBuild(a)local b=a:getCityDb()if b and b.random_build and b.
random_build==1 then return true end return false end function setShowOfRandomBuild(a,b)a.isShowOfRandom=b end function
getShowOfRandomBuild(a)if a:isRandomBuild()then return a.isShowOfRandom end return true end end)_R(
"ui/tiledMap/mapDto/mapDtoAdapter/TileObjectFodderDto",function(...)module(...,_SU"tiledMap.mapDto.TileObjectDto",_PS)
_classType="TileObjectFodderDto"_homeBuildConstKey="superMapFodderConst"_bigItemConstKey="superMapFodderConst"
_builderReaderKey="superMapFodderBuilderReader"_cityReaderKey="superMapFodderCityReader"function initData(a,b,c,d)super.
initData(a,b,c,d)a.isTile=#a.objectIds==0 a.isBarrier=not a.citybuildID end function isBranchBuild(a)local b=a:
getBuildDb()return b.build_type==g.superMapFodderConst.CC_ITEM_TYPE.fix_point end function isItemBuild(a)local b=a:
getBuildDb()return b.build_type==g.superMapFodderConst.CC_ITEM_TYPE.item_point end end)_R(
"ui/tiledMap/mapDto/mapDtoAdapter/TileObjectScuffleDto",function(...)module(...,_SU
"tiledMap.mapDto.mapDtoAdapter.TileObjectEmperDto",_PS)end)_R("ui/tiledMap/mapDto/mapDtoAdapter/TileObjectTmDto",
function(...)module(...,_SU"tiledMap.mapDto.TileObjectDto",_PS)_classType="TileObjectTmDto"_superMapConstKey=
"superMapConst_TM"_homeBuildConstKey="superMapConst_TM"_bigItemConstKey="superMapConst_TM"_dbManagerKey=
"databaseManager_TM"_B(_M,"isShowEffect",662,"getShowEffectName",662)end)_R("ui/tiledMap/mapItems/BaseMapItem",function(
...)module(...,seeall("lib.Class"),_PS)function createInstance(a)return CCNode:create()end function ctor(a,b)super.ctor(
a)a._tileObjectDto=b.tileObjectDto a._isSamll=b.isSmall end function setMapCoorDto(a,b)a._mapCoorDto=b end _B(_M,
"setPOffset",36)function getCoor(a)return a._mapCoorDto.coor end function getCoorId(a)return a._mapCoorDto.coorId end
function getMapCoorDto(a)return a._mapCoorDto end _B(_M,"getTileObjectDto",74)function getFirstId(a)if(not a.
_tileObjectDto)then Logger.showFatal("没有找到tileObjectDto")return end return a._tileObjectDto:getId1()end function
getPOffset(a)a._pOffset=a._pOffset or cc.p(0,0)return a._pOffset end function baseCanInterface(a)if a._tileObjectDto
then return a._tileObjectDto:canInterface()end return false end _B(_M,"canWalk",2)end)_R(
"ui/tiledMap/mapType/BaseTiledMap",function(...)module(...,seeall("lib.Class"),_PS)TiledUtil=_RU"tiledMap.TiledUtil"
toKeyRate=100000 function createInstance(a)return CCTMXTiledMap:create(a.filePath)end function ctor(a,b)a.mapDataDto=b a
:_initData()a:_initLayer()end function _initLayer(a)a._tilesLayerName=a._tilesLayerName or"base_layer"a.
_objectsLayerName=a._objectsLayerName or"base_object_layer"a._tilesLayer=a:layerNamed(a._tilesLayerName)a._objectGroup=a
:objectGroupNamed(a._objectsLayerName)a:createItemParent()end function _initData(a)a._maxItem=1 a._sinkEnd=true end
function getMaxItemCount(a)return a._maxItem end function getTileObjectsConfigs(a)return a._objectGroup:getObjects()end
function getFixedOffset(a)return ccp(0,23)end function getTilesLayerName(a)return a._tilesLayerName end function
getObjectsLayerName(a)return a._objectsLayerName end function getMapPath(a,b,c,d,e)local f=function(b)return a:
getRoundNodes(b,e)end local h=g.astarUtil.path(b,c,d,true,f)return h end _B(_M,"getRoundNodes",103)function getMapGSize(
a)a._gMapSize=a._gMapSize or a:getMapSize()return a._gMapSize end function getMapGridNum(a)a._gGridNum=a._gGridNum or a:
getMapGSize().width*a:getMapGSize().height return a._gGridNum end function getMapGRect(a)a._gRect=a._gRect or CCRect(0,0
,a:getMapGSize().width-1,a:getMapGSize().height-1)return a._gRect end function getMapWidth(a)a._mapW=a._mapW or a:
countMapWidth()return a._mapW end function getMapHeight(a)a._mapH=a._mapH or a:countMapHeight()return a._mapH end
function getTileSet(a)return a._tilesLayer:getTileSet()end function setTileSet(a,b)a._tilesLayer:getTileSet()end
function initTiles(a,b)a._tiledPosDict={}a:applyFuncOnAllGrids(function(c)local d=a:getTileOnCoor(c)if(d)then local e=a:
getCoorId(c)local f=a:getTileZOrder(c)d:setZOrder(f)local g=ccp(d:getPosition())a._tiledPosDict[e]=ccp(d:getPosition())
if b then b(d,c,e)end end end)end function createItemParent(a)local b=string.format("%s%s",g.resPathConst.
superMapBuildPath,"tileBuild")if a.mapDataDto and a.mapDataDto.buildPath then b=a.mapDataDto.buildPath end
CCTextureCache:sharedTextureCache():addImage(string.format("%s.png",b))a.batchNode=CCNode:create()local c=a:
getContentSize()a.batchNode:setContentSize(c)a:addChild(a.batchNode)local d=a:getTileMaxZOrder()+g.superMapConst.
ITEM_ZORDR_LV.builder a.batchNode:getParent():reorderChild(a.batchNode,d)end function addChildToTileCoor(a,b,c,d)local e
=a:getTileOnCoor(c)if(e)then a.batchNode:addChild(b)local f=a:_getTileCenterPos(c,true)b:setPosition(f.x,f.y)local g=a:
getTileMaxZOrder()+a:getTileZOrder(c)+b:getItemParticularZOrder()b:getParent():reorderChild(b,g)b:resetInstance()b:
setVisible(d)end end function changeToNewTileRelated(a,b,c)b:getParent(b,a:getTileZOrder(c)+b:getItemParticularZOrder())
end function setTilePicIdOnCoor(a,b,c)a._tilesLayer:setTileGID(b,c)end function getTilePicIdOnCoor(a,b)return a.
_tilesLayer:tileGIDAt(b)end function getTilePos(a,b)return a._tiledPosDict[b]end function getTilePSize(a)a._pTileSize=a.
_pTileSize or a:getTileSize()return a._pTileSize end function getTileOnCoor(a,b)if(not a:getMapGRect():containsPoint(b))
then Logger.showTrace(string.format("getTileOnCoor试图获取超出边界的图块 坐标 x %s y %s",b.x,b.y))return nil end local c=a.
_tilesLayer:tileAt(b)if(not c)then Logger.showTrace(string.format("getTileOnCoor没有在地图上找到图块 坐标 x %s y %s",b.x,b.y))return
nil end return c end function _getTileCenterPos(a,b,c)if not b then local d=1 end a._tileCenterPos=a._tileCenterPos or
ccp(a:getTilePSize().width*0.5,a:getTilePSize().height*0.5)local e=a:getTilePos(a:getCoorId(b))local f=a:getFixedOffset(
)if not e then local g=1 end if c then e=ccpAdd(e,f)end return ccpAdd(a._tileCenterPos,e)end _B(_M,
"getTileOpenGlCenterPos",36)function sinkTileOnCoor(a,b,c,d)if not a._sinkEnd then return end a._sinkEnd=false local e=a
:getTileOnCoor(b)if(e)then local f=function()a._sinkEnd=true end g.uiEffectUtil:playMoveToThenBackWithCb(e,10,0,0,10,0,
10,f)if d then local h=a:getTilePicIdOnCoor(b)local i=g.databaseManager.superMapBuilderReader:getRowById(h)local j=i.
audio_reaction or 786 AudioEngine.playEffectByID(j)end end end function getCoorId(a,b)return g.tiledUtil:
simplreCoorToKey(b)end function applyFuncOnAllGrids(a,b)for c=0,a:getMapGSize().width-1 do for d=0,a:getMapGSize().
height-1 do b(ccp(c,d))end end end _B(_M,"parseObjectConfig",36,"convertCoorPToG",103,"convertCoorGToP",103,
"countMapWidth",2,"countMapHeight",2,"countItemZOrderBase",36,"getTileZOrder",36,"getTileMaxZOrder",2)end)_R(
"ui/tiledMap/mapType/HexagonalTiledMap",function(...)module(...,_SU"tiledMap.mapType.BaseTiledMap",_PS)function
initTiles(a,b)a._tiledPosDict={}a._tiledZorderDict={}a:applyFuncOnAllGrids(function(c,d)local e=a:getTileOnCoor(c)local
f=a:getCoorId(c)local g=a:getMapGridNum()-d+1 local h=g*a:getMaxItemCount()if(e)then e:getParent():reorderChild(e,h)
local i=ccp(e:getPosition())a._tiledPosDict[f]=ccp(e:getPosition())a._tiledZorderDict[f]=h local j=i.x local k=i.y if b
then b(e,c,f)end end end)end function initMapObjects(a,b)a:applyFuncOnAllGrids(function(c,d)local e=a:getTileOnCoor(c)
local f=a:getCoorId(c)if(e)then if b then b(e,c,f)end end end)end function applyFuncOnAllGrids(a,b)local c=a:
getTilesGcoorsForOdd()for d,e in ipairs(c)do b(e,d)end end function getFixedOffset(a)return ccp(0,32)end function
parseObjectConfig(a,b)b=tolua.cast(b,"CCDictionary")local c={}local d={"buildtID","citybuildID","coorX","coorY"}for e,f
in ipairs(d)do if b:objectForKey(f)then local g=tolua.cast(b:objectForKey(f),"CCString"):getCString()if not g or g==""
then g=0 end c[f]=g end end local h=ccp(0,0)if c.coorX and c.coorY then h=ccp(c.coorX,c.coorY)end if not h then Logger.
showFatal(string.format("对象层的对象没有放在对应的地块上x:%s y:%s",pos.x,pos.y))return end local i={}table.insert(i,tonumber(c.buildtID
))local j=2 while(b:objectForKey("buildtID"..j))do local k=tolua.cast(b:objectForKey("buildtID"..j),"CCString"):
getCString()if value or value~=""then table.insert(i,tonumber(k))end j=j+1 end local l=c.citybuildID if l then l=
tonumber(l)end return h,i,l end function leftTopPToLeftBottomP(a,b)local c=a:countMapHeight()local d=c-b.y local e=b.x
return ccp(e,d)end function getTileOpenGlCenterPos(a,b)local c=a:_getTileCenterPos(b)local d=a:leftTopPToLeftBottomP(c)
return d end function getRectCoors(a,b)local c,d=a:getTilePSize().width,a:getTilePSize().height local e,f=a:getMapGSize(
).width,a:getMapGSize().height local g=a:getHexSideLength()local h=(c-g)/2 local i,j=b.x,b.y local k,l={},{}for m=0,e-1
do local n=m*h local o=c*(m+1)if i<(o-n)then if m~=e-1 then k={m,m+1}else k={m}end break end end for p=f,1,-1 do local q
=d*(f-p+1)if j<=(q)then if p~=0 then l={p,p-1,p-2}break else l={p}end end end local r={}for s,t in ipairs(k)do for u,v
in ipairs(l)do table.insert(r,ccp(t,v))end end return r end function convertCoorPToG(a,b,c)if not c then c=ccp(0,0)end
local d=ccpAdd(b,c)local e,f=a:getTilePSize().width,a:getTilePSize().height local h=a:getHexSideLength()local i=a:
getRectCoors(d)if not next(i)then Logger.showTrace(string.format("没有点击到图块 触摸点为x:%s y:%s",d.x,d.y))return end for j,k in
ipairs(i)do local l=a:getTileOnCoor(k)if(l)then local m=a:_getTileCenterPos(k,true)local n=g.collisionUtil.
createHexagonPolyon(e,f,h,m)local o=d local p=g.collisionUtil.detectorPolygonvsPoint(n,o)if p then Logger.showTrace(
string.format("点ccp(%s,%s)与六边形格子gCoor(%s,%s)碰撞了!!!",o.x,o.y,k.x,k.y))return k end end end end function convertCoorGToP(a
,b,c,d)if not c then c=ccp(0,0)end local e=a:_getTileCenterPos(b,d)if not e then local f=1 end if not c then local g=1
end e=ccpAdd(e,c)return e end function countMapWidth(a)local b=a:getMapGSize()local c=a:getTilePSize()local d=a:
getHexSideLength()local e=(c.width-d)/2 a.mapWidth=a.mapWidth or(d+e)*(b.width-1)+c.width return a.mapWidth end function
countMapHeight(a)local b=a:getMapGSize()local c=a:getTilePSize()a.mapHight=a.mapHight or b.height*c.height return a.
mapHight end function getTileZOrder(a,b)local c=a:getCoorId(b)local d=a._tiledZorderDict[c]return d or 1 end function
getTileMaxZOrder(a)a.tileMaxZOrder=a.tileMaxZOrder or a:getMapGridNum()*a:getMaxItemCount()+a:getMaxItemCount()return a.
tileMaxZOrder end function getTileSetUpOrder(a,b)local c=a:getTilesGcoorsForOdd()for d,e in ipairs(c)do if e.x==b.x and
e.y==b.y then return d end end return 1 end function getTilesGcoorsForOdd(a)if a._gCoors then return a._gCoors end local
b,c=a:getMapGSize().width-1,a:getMapGSize().height-1 local d=a:getMapGSize().width-2 if a:getMapGSize().width%2==0 then
d=a:getMapGSize().width-1 end local e=a:getMapGSize().height-1 local f=nil local g=nil local h={}g=function(c,d)table.
insert(h,ccp(c,d))local f,i=a:getRightUpGid(c,d)if f==nil or f>b or i<0 then e=e-1 if e<0 then return end g(0,e)return
end g(f,i)end f=function(i,j)table.insert(h,ccp(i,j))local k,l=a:getRightUpGid(i,j)if k==nil or k>b or l>c then d=d-2 if
d<=0 then g(0,e)return end f(d,e)return end f(k,l)end if not a._gCoors then f(d,e)a._gCoors=h end return a._gCoors end
function getRightUpGid(a,b,c)if b%2==1 then return b+1,c end if b%2==0 then return b+1,c-1 end end function
getHexSideLength(a)return 69 end function getRoundNodes(a,b,c)local d={{0,-1},{1,-1},{1,0},{0,1},{-1,0},{-1,-1}}local e=
{{0,-1},{1,0},{1,1},{0,1},{-1,1},{-1,0}}local f=(b.coor.x+1)local h=((f%2==0)and{e}or{d})[1]local i={}for j,k in ipairs(
h)do local l,m=b.coor.x+k[1],b.coor.y+k[2]if(a:getMapGRect():containsPoint(ccp(l,m)))then local n=g.tiledUtil:
simplreCoorToKey(ccp(l,m))local o=c[n]if o and not o.noAcross then table.insert(i,o)else end end end return i end end)
_R("ui/tiledMap/tiledMapAdapter/TiledMapFodder",function(...)module(...,_SU"tiledMap.TiledMap",_PS)TileObjectDto=_RU
"tiledMap.mapDto.mapDtoAdapter.TileObjectFodderDto"_shouldDealBigItemInPath=false function getClickSwitch(a)return a.
_touchControl.isClick end function getTiledPosByCoor(a,b)return a._map:convertCoorGToP(b,a._mapDataDto.mapInitPos)end
function _initMapObjectsDto(a,b)a.mapObjectsDto=b local c=a._map:getTileObjectsConfigs()for d=0,c:count()-1 do local e=c
:objectAtIndex(d)local f,g,h=a._map:parseObjectConfig(e)local i=a.MapCoorDto:new(f,nil)local j=a.TileObjectDto:new(i,g,h
)a.mapObjectsDto:insertTileObject(j)end end _B(_M,"getExclusiveCoorArr",2)function _finalizePathGraph(a,b,c,d,e,f,h)h[d.
coorId].noAcross=false h[e.coorId].noAcross=false local i=a:getExclusiveCoorArr()for j,k in ipairs(i)do local l=g.
tiledUtil:simplreCoorToKey(k)h[l].noAcross=true end end end)_R("ui/tiledMap/tiledMapAdapter/TiledMapScuffle",function(
...)module(...,_SU"tiledMap.TiledMap",_PS)TiledMapFactory=require("ui.tiledMap.TiledMapFactory"):ins()TiledMapCamera=_RU
"tiledMap.TiledMapCamera"TiledMapTouchControl=_RU"tiledMap.TiledMapTouchControl"TiledUtil=_RU"tiledMap.TiledUtil"
TileObjectDto=_RU"tiledMap.mapDto.mapDtoAdapter.TileObjectScuffleDto"MapCoorDto=_RU"tiledMap.mapDto.MapCoorDto"
FindPathNodeDto=_RU"tiledMap.mapDto.FindPathNodeDto"MapObjectsDto=_RU"tiledMap.mapDto.MapObjectsDto"_B(_M,"ctor",223)
function addItemToMap(a,b,c)local d=c:getShowOfRandomBuild()local e=c.mapCoorDto a._map:addChildToTileCoor(b,e.coor,d)b:
setMapCoorDto(e)a:_addItemToIndex(b,e)end _B(_M,"dispose",224)end)_R("ui/touchSprite/SpriteTouchEvent",function()return
function(...)module("SpriteTouchEvent",_PS)registers={}local TouchBeganSprite=nil function setTouchLayer(a,b)local
function c(a,b,c)if a=="began"then TouchBegan(b,c)return true elseif a=="moved"then TouchMove(b,c)elseif a=="ended"then
TouchEnded(b,c)elseif a=="cancelled"then TouchCancell(b,c)end end a:setTouchEnabled(true)registers={}a:
registerScriptTouchHandler(c,false,b or-128,false)end function resortTouchSprite()if(#registers<2)then return end table.
sort(registers,function(a,b)return a:getTouchSpritePriority()<b:getTouchSpritePriority()end)end function
registerScriptTapHandler(a)cleanUnusefulSprite()table.insert(registers,1,a)resortTouchSprite()end function
cleanUnusefulSprite()local a=false for b=#registers,1,-1 do local c=registers[b]if(c and tolua.isnull(c))then table.
remove(registers,b)end a=true end if(a)then resortTouchSprite()end end function TouchBegan(a,b)TouchBeganSprite=nil
cleanUnusefulSprite()for c=1,#registers do local d=registers[c]if(not TouchBeganSprite and isContain(d,ccp(a,b)))then if
(d:TouchBegan(a,b))then TouchBeganSprite=d return true end end end end function TouchMove(a,b)cleanUnusefulSprite()for c
=1,#registers do local d=registers[c]if(d and tolua.isnull(d))then table.remove(registers,c)return true end if(d==
TouchBeganSprite)then if(isContain(d,ccp(a,b)))then d:TouchMove(a,b)else d:TouchCancell(a,b)end return end if(not
TouchBeganSprite and isContain(d,ccp(a,b)))then if(isContain(d,ccp(a,b)))then d:TouchMove(a,b)else d:TouchCancell(a,b)
end d:TouchMove(a,b)end end end function TouchEnded(a,b)cleanUnusefulSprite()for c=1,#registers do local d=registers[c]
if(not TouchBeganSprite and isContain(d,ccp(a,b)))then d:TouchEnded(a,b)end if(d==TouchBeganSprite and isContain(d,ccp(a
,b)))then TouchBeganSprite=nil d:TouchEnded(a,b)return end end end function TouchCancell(a,b)cleanUnusefulSprite()for c=
1,#registers do local d=registers[c]if(not TouchBeganSprite and isContain(d,ccp(a,b)))then d:TouchCancell(a,b)end if(d==
TouchBeganSprite and isContain(d,ccp(a,b)))then TouchBeganSprite=nil d:TouchCancell(a,b)return end end end function
isContain(a,b)local c=a:getParent():convertToNodeSpace(b)local d=a:boundingBox()return a:boundingBox():containsPoint(c)
end end end,true)_R("ui/touchSprite/TouchSprite",function(...)module(...,seeall("lib.Class"),_PS)_RU
"touchSprite.SpriteTouchEvent"function ctor(a,b)super.ctor(a,b)a.touchSpritePriority=0 SpriteTouchEvent.
registerScriptTapHandler(a)end function getTouchSpritePriority(a)return a.touchSpritePriority end function
setTouchSpritePriority(a,b)a.touchSpritePriority=b SpriteTouchEvent.resortTouchSprite()end function createInstance(a)
return a.creater()end _B(_M,"registerTouchEvent",573)function TouchBegan(a,b,c)if(a.callBack)then a.callBack(1,b,c,a)end
return true end function TouchMove(a,b,c)if(a.callBack)then a.callBack(2,b,c,a)end end function TouchEnded(a,b,c)if(a.
callBack)then a.callBack(3,b,c,a)end end function TouchCancell(a,b,c)if(a.callBack)then a.callBack(4,b,c,a)end end end)
