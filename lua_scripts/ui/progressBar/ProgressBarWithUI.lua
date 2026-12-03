module(...,seeall("ui.progressBar.BaseProgressBar"),package.seeall)
function ctor(self,barWidget,dotWidget)local path,insertX,insertY,insertWidth,insertHeight=self:_groupImgInfo(barWidget)
super.ctor(self,path,insertX,insertY,insertWidth,insertHeight)self:setDotWidget(dotWidget)local parent=barWidget:getParent()
local zorder=barWidget:getZOrder()if parent then local x,y=barWidget:getPosition()x=x-barWidget:getSize().width/2
y=y-barWidget:getSize().height/2 local pType=tolua.type(parent)if pType~="Layout"and pType~="ScrollView"and pType~="ListView"and pType~="PageView"
and parent.getAnchorPoint and parent.getContentSize then local pap=parent:getAnchorPoint()local psz=parent:getContentSize()
x=x-psz.width*pap.x y=y-psz.height*pap.y end self:setBarWidthAndHeight(barWidget:getSize().width,barWidget:getSize().height)
self:setPercent(0)self:setPosition(ccp(x,y))barWidget:removeFromParentAndCleanup(true)parent:addChild(self,zorder)
end end function _groupImgInfo(self,bar)local path=bar:getTexture()local rect=bar:getCapInsets()return path,rect.origin.x,rect.origin.y,rect.size.width,rect.size.height
end function _splitScale9(self,pathName)local pattern="x%d+y%d+w%d+h%d+"local str=string.match(pathName,pattern)
if str==nil then Logger.showTrace("ProgressBar中的参数pathName中没有找到九宫格，pathName为"..pathName)return 1,1,1,1
end str=string.gsub(str,"x","")str=string.gsub(str,"[%a.]","/")local tb=self:_split(str,"/")return tb[1],tb[2],tb[3],tb[4]
end function _split(self,str,split_char)local tb={}local index=1 local splitLeng=string.len(split_char)
while(true)do local pos=string.find(str,split_char,index)if(not pos)then local size_t=table.getn(tb)table.insert(tb,size_t+1,string.sub(str,index))
break end local sub_str=string.sub(str,index,pos-1)local size_t=table.getn(tb)table.insert(tb,size_t+1,sub_str)
index=pos+splitLeng end return tb end
