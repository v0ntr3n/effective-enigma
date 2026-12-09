module(...,seeall("lib.Class"),package.seeall)DbControllor=require("game.dbReader.DbControllor")
SecurityInt=require("game.struct.security.SecurityInt")ServerCsvLuaReader=require("game.dbReader.serverCsvLuaReader.ServerCsvLuaReader")
columnNames=nil columnNameForKey=nil cacheMap=nil dealFuncNames=nil encryptKeyMap=nil is_encryptKeyMap_ok=nil
local function isServerMode()return(_G.IS_SERVER and not _G.IS_CLIENTTEST)and true or false end local function copyArray(arr)
local out={}if arr then for i=1,#arr do out[i]=arr[i]end end return out end local function pushBucket(map,key,id)
local b=map[key]if not b then b={};map[key]=b end b[#b+1]=id end local function compareIdsAsc(id1,id2)if type(id1)=="number"and type(id2)=="number"then return id1<id2 end
local n1,n2=tonumber(id1),tonumber(id2)if n1~=nil and n2~=nil and n1~=n2 then return n1<n2 end return tostring(id1)<tostring(id2)
end local function serializeForLike(val,depth)if val==nil then return""end local tv=type(val)if tv=="string"then return val end
if tv~="table"then return tostring(val)end local d=(depth or 0)+1 if d>4 then return""end local parts={}
if#val>0 then for i=1,#val do parts[#parts+1]=serializeForLike(val[i],d)end else for k,v in pairs(val)do parts[#parts+1]=tostring(k).."|"..serializeForLike(v,d)end
end return table.concat(parts,(d==1)and","or"|")end local LUA_MAGIC={["^"]="%^",["$"]="%$",["("]="%(",[")"]="%)",["%"]="%%",
["."]="%.",["["]="%[",["]"]="%]",["*"]="%*",["+"]="%+",["-"]="%-",["?"]="%?",}local function sqlLikeToPattern(sqlPat)
local s=string.lower(tostring(sqlPat or""))local out={"^"}for i=1,#s do local c=string.sub(s,i,i)out[#out+1]=(c=="%"and".*")or(c=="_"and".")or LUA_MAGIC[c]or c
end out[#out+1]="$"return table.concat(out)end local function evalEq(rowVal,rawLit)if rowVal==nil or rawLit==nil then return rowVal==rawLit end
if rowVal==rawLit then return true end local nLit,nRow=tonumber(rawLit),tonumber(rowVal)if nLit~=nil and nRow~=nil then return nRow==nLit end
return tostring(rowVal)==tostring(rawLit)end local function evalCmp(op,rowVal,rawLit)if op=="="or op=="=="then return evalEq(rowVal,rawLit)end
if op=="!="or op=="<>"then return not evalEq(rowVal,rawLit)end if rowVal==nil or rawLit==nil then return false end
local a,b=tonumber(rowVal),tonumber(rawLit)if a==nil or b==nil then a,b=tostring(rowVal),tostring(rawLit)end
if op=="<"then return a<b end if op=="<="then return a<=b end if op==">"then return a>b end if op==">="then return a>=b end
return false end local SQL_KEYWORDS={AND=true,OR=true,NOT=true,LIKE=true,IS=true,NULL=true}local function tokenizeCondition(condStr)
local tokens,i,n={},1,#condStr while i<=n do local ch=string.sub(condStr,i,i)if string.match(ch,"%s")then
i=i+1 elseif ch=="("or ch==")"then tokens[#tokens+1]={kind=ch}i=i+1 elseif ch=='"'or ch=="'"then local j,buf=i+1,{}
while j<=n do local cj=string.sub(condStr,j,j)if cj==ch then if string.sub(condStr,j+1,j+1)==ch then buf[#buf+1]=ch;j=j+2
else j=j+1;break end else buf[#buf+1]=cj;j=j+1 end end tokens[#tokens+1]={kind="VAL",val=table.concat(buf)}
i=j else local two=string.sub(condStr,i,i+1)if two=="=="or two=="!="or two=="<>"or two=="<="or two==">="then
tokens[#tokens+1]={kind="OP",val=two};i=i+2 elseif ch=="="or ch=="<"or ch==">"then tokens[#tokens+1]={kind="OP",val=ch};i=i+1
else local s,e,word=string.find(condStr,"^([%w_%+%-%.%%]+)",i)if not s then return nil end local up=string.upper(word)
if SQL_KEYWORDS[up]then tokens[#tokens+1]={kind=up}elseif tonumber(word)~=nil then tokens[#tokens+1]={kind="VAL",val=word}
else tokens[#tokens+1]={kind="IDENT",val=word}end i=e+1 end end end return tokens end local function parseConditionAst(condStr)
local tokens=tokenizeCondition(condStr)if not tokens or#tokens==0 then return nil end local pos,parseOr=1,nil
local function peek()return tokens[pos]end local function nextTok()local t=tokens[pos];pos=pos+1;return t end
local function parsePrimary()local t=peek()if not t then return nil end if t.kind=="NOT"then nextTok()
local inner=parsePrimary()return inner and{kind="NOT",expr=inner}or nil elseif t.kind=="("then nextTok()
local inner=parseOr()local close=nextTok()return(inner and close and close.kind==")")and inner or nil
elseif t.kind=="IDENT"or t.kind=="VAL"then local col=nextTok().val local nxt=peek()if not nxt then return nil end
if nxt.kind=="OP"then local op=nextTok().val local vt=nextTok()if not vt or(vt.kind~="VAL"and vt.kind~="IDENT"and vt.kind~="NULL")then return nil end
return{kind="CMP",col=col,op=op,val=(vt.kind~="NULL")and vt.val or nil}elseif nxt.kind=="LIKE"or(nxt.kind=="NOT"and tokens[pos+1]and tokens[pos+1].kind=="LIKE")then
local neg=(nxt.kind=="NOT")if neg then nextTok()end nextTok()local pt=nextTok()return pt and{kind="LIKE",col=col,pat=sqlLikeToPattern(pt.val),negated=neg}or nil
elseif nxt.kind=="IS"then nextTok()local neg=false if peek()and peek().kind=="NOT"then nextTok();neg=true end
local nt=nextTok()return(nt and nt.kind=="NULL")and{kind="IS_NULL",col=col,negated=neg}or nil end end
return nil end local function parseAnd()local left=parsePrimary()while left and peek()and peek().kind=="AND"do
nextTok()local right=parsePrimary()if not right then return nil end left={kind="AND",left=left,right=right}
end return left end parseOr=function()local left=parseAnd()while left and peek()and peek().kind=="OR"do
nextTok()local right=parseAnd()if not right then return nil end left={kind="OR",left=left,right=right}end
return left end local ast=parseOr()return(ast and pos>#tokens)and ast or nil end local function evalAstOnRow(node,row,rowId)
local k=node.kind if k=="CMP"then local rv=(node.col=="id"and row[node.col]==nil)and rowId or row[node.col]
return evalCmp(node.op,rv,node.val)elseif k=="LIKE"then local rv=row[node.col]if rv==nil then return node.negated end
local ok=(string.find(string.lower(serializeForLike(rv,0)),node.pat)~=nil)return node.negated and(not ok)or ok
elseif k=="IS_NULL"then local isNull=(row[node.col]==nil or row[node.col]=="")return node.negated and(not isNull)or isNull
elseif k=="NOT"then return not evalAstOnRow(node.expr,row,rowId)elseif k=="AND"then return evalAstOnRow(node.left,row,rowId)and evalAstOnRow(node.right,row,rowId)
elseif k=="OR"then return evalAstOnRow(node.left,row,rowId)or evalAstOnRow(node.right,row,rowId)end
return false end function ctor(self,...)super.ctor(self,...)self._dataTable=nil self.columnNames=nil self.columnNameForKey=nil
self.cacheMap=nil self.dealFuncNames=nil self._isInited=false self._backendMode=nil self._allIds=nil self._singletonId=nil
self._fieldIndex=nil self._condCache=nil if not isServerMode()then self._dbControllor=DbControllor:ins()
end self.encryptKeyMap={}self.is_encryptKeyMap_ok=nil end
function attr_map(str)local d={}if not str or str==""then return d end for kv in string.gmatch(str,"[^~]+")do
for k,v in string.gmatch(kv,"(%w+)|(%w+)")do d[tonumber(k)]=tonumber(v)end end return d end
function array_1(str)local d={}if not str or str==""then return d end for kv in string.gmatch(str,"[^~]+")do
table.insert(d,tonumber(kv))end return d end
function array_2(str)local tb={}if not str or str==""then return tb end for k in string.gmatch(str,"[^,]+")do
local temp={}for kv in string.gmatch(k,"[^|]+")do table.insert(temp,kv)end table.insert(tb,(#temp==1)and convert(temp[1])or convert(temp))
end return tb end function script(str)if not str or str==""then return nil end return(loadstring or load)(str)
end function array(str)if str==nil or str==""then return{}end local tb2=split(str,",")local tb={}for _,v in ipairs(tb2)do
if v~=""then local temp=split(v,"|")if#temp==1 then table.insert(tb,convert(v))else table.insert(tb,convert(temp))
end end end return tb end function array3(str)if str==nil or str==""then return nil end local tb2=split(str,";")
local tb={}for _,v in pairs(tb2)do table.insert(tb,array(v))end return tb end
function array2(str)if str==nil or str==""then return{}end local tb2=split(str,",")local tb={}for _,v in pairs(tb2)do
table.insert(tb,convert(split(v,"|")))end return tb end
function split(str,split_char)local tb,index,splitLeng={},1,string.len(split_char)while true do local pos=string.find(str,split_char,index)
if not pos then tb[#tb+1]=string.sub(str,index)break end tb[#tb+1]=string.sub(str,index,pos-1)index=pos+splitLeng
end return tb end function convert(data)if data==nil or data==""then return nil end if type(data)=="table"then
local temp={}for _,var in ipairs(data)do table.insert(temp,convert(var))end return temp end return tonumber(data)or data
end function getTable(self)local serverMode=isServerMode()if self._backendMode~=nil and self._backendMode~=serverMode then
self._dataTable=nil self._isInited=false self.cacheMap=nil self._allIds=nil self._singletonId=nil self._fieldIndex=nil
self._condCache=nil self.encryptKeyMap={}self.is_encryptKeyMap_ok=nil end self._backendMode=serverMode
local dbNameConfig=self:getDBNameConfig()if serverMode then if self._dataTable then return self._dataTable end
self._dataTable=ServerCsvLuaReader:new(dbNameConfig)if self._dataTable==nil then Logger.showFatal(string.format("数据表没有找到:%s.%s",dbNameConfig.databaseName,dbNameConfig.tableName))
return nil end self.columnNames=self._dataTable:getColumnNames()self.columnNameForKey=self._dataTable:getKeyTables()
self._isInited=true if self:isCacheData()then self.cacheMap=self.cacheMap or{}end return self._dataTable
else self._dbControllor=self._dbControllor or DbControllor:ins()local temp=self._dbControllor:getTable(dbNameConfig.databaseName,dbNameConfig.tableName)
if temp==nil then self._isMissingTable=true if not self._isInited then self._isInited=true self.columnNames=self.columnNames or{}
self.columnNameForKey=self.columnNameForKey or{}self.dealFuncNames=self.dealFuncNames or{}if self:isCacheData()then self.cacheMap=self.cacheMap or{}end
end return nil end self._isMissingTable=false if not self._isInited then self._isInited=true self:initColNameAndDealFunc(temp)
if self:isCacheData()then self.cacheMap=self.cacheMap or{}end end return temp end end
function initColNameAndDealFunc(self,tbl)local tb=tbl or self:getTable()if tb==nil then return end local ddd=tolua.cast(tb:getColumnName(),"CCArray")
self.columnNames={}self.columnNameForKey={}self.dealFuncNames={}local keyChange={order_="order",index_="index",limit_="limit"}
for i=0,ddd:count()-1 do local str=tolua.cast(ddd:objectAtIndex(i),"CCString"):getCString()str=keyChange[str]or str
if str~="babeltime"then self.columnNames[i]=str self.columnNameForKey[str]=i self.dealFuncNames[i]=""end
end local arr=tolua.cast(tb:getRowById("0"),"CCArray")local leng=arr:count()-1 for i=1,leng do self.dealFuncNames[i]=tolua.cast(arr:objectAtIndex(i),"CCString"):getCString()
end local parts=split(tolua.cast(arr:objectAtIndex(leng),"CCString"):getCString(),"\\~")local nameArr=split(parts[1],",")
local dealArr=split(parts[2],",")if#nameArr~=#dealArr then print("error : nameLeng ~= dealLeng")end local oldCount=#self.columnNames
for i=1,#nameArr do local str=keyChange[nameArr[i]]or nameArr[i]local index=oldCount+i self.columnNames[index]=str
self.columnNameForKey[str]=index self.dealFuncNames[index]=dealArr[i]end end
function cacheData(self,id,data)if self:isCacheData()and id~=nil and data~=nil then self.cacheMap=self.cacheMap or{}
self.cacheMap[id]=data end end
function clearCacheData(self)self.cacheMap=self:isCacheData()and{}or nil self._fieldIndex=nil self._condCache=nil
self._singletonId=nil end function getOriginalDataFromCacheById(self,id)if not self.cacheMap or id==nil then return nil end
local data=self.cacheMap[id]if data==nil then local numId=tonumber(id)if numId~=nil then data=self.cacheMap[numId]end
end return data end function getRowById(self,id,isNotCheckZero)if id==nil then Logger.showFatal(self:getDBNameConfig().tableName.."表中没有找到记录，记录id是：nil")
return end if not isNotCheckZero and tonumber(id)==0 then Logger.showFatal("别闹，你外部获取ID为0的记录干啥用？表名是："..self:getDBNameConfig().tableName)
return end local data=self:getOriginalDataFromCacheById(id)local temp={}if data~=nil then self:setReocrdMetatable(temp,data)
return temp end local cache=self:createCache(id)if cache==nil then return nil end self:cacheData(id,cache)
self:setReocrdMetatable(temp,cache)return temp end
function createCache(self,id)local tb=self:getTable()if tb==nil then return nil end if isServerMode()then
local lookupId=id if tb._csvTb and tb._csvTb.cfg and tb._csvTb.cfg[lookupId]==nil then local numId=tonumber(id)
if numId~=nil and tb._csvTb.cfg[numId]~=nil then lookupId=numId elseif type(id)=="number"and tb._csvTb.cfg[tostring(id)]~=nil then lookupId=tostring(id)end
end local rawRow=tb:getRowById(lookupId)if rawRow==nil then return nil end local data=clone(rawRow,false)
for key,var in pairs(data)do if tb:getConverType(key)=="script"then data[key]=self.script(var,lookupId)
end end return data else local arr=tolua.cast(tb:getRowById(id),"CCArray")if arr==nil then local cfg=self:getDBNameConfig()if cfg and type(cfg.tableName)=="string"and string.sub(cfg.tableName,1,12)=="timeMachine_"then local fbDb=string.gsub(tostring(cfg.databaseName or""),"^timeMachine_","")local fbTb=string.sub(cfg.tableName,13)self._dbControllor=self._dbControllor or DbControllor:ins()local mainTbl=self._dbControllor:getTable(fbDb,fbTb)if mainTbl~=nil then arr=tolua.cast(mainTbl:getRowById(id),"CCArray")end end if arr==nil then Logger.showFatal(self:getDBNameConfig().tableName.."表中没有找到记录，记录id是："..tostring(id))
return nil end end local function dealStr(i,str)str=string.gsub(str,"\\~",",")local func=self.dealFuncNames[i]
if func and func~=""and func~="0"then if self[func]==nil then Logger.showFatal(self:getDBNameConfig().tableName.."表中没有找到解析CSV列的方法‘"..func.."’，请找策划")
end return self[func](str,id)end local ob=convert(str)if self:isEncryptNumber()and type(ob)=="number"then
self:updateEncryptKeyMap(i)ob=self:encryptNumber(ob)end return ob end local cache={}local maxNum=arr:count()
for i=0,maxNum-2 do cache[i]=dealStr(i,tolua.cast(arr:objectAtIndex(i),"CCString"):getCString())end local tailArr=split(tolua.cast(arr:objectAtIndex(maxNum-1),"CCString"):getCString(),",")
local baseIdx=maxNum-2 for i=1,#tailArr do cache[baseIdx+i]=dealStr(baseIdx+i,tailArr[i])end self.is_encryptKeyMap_ok=true
return cache end end function isEncryptNumber(self)return false end
function updateEncryptKeyMap(self,index)if self.is_encryptKeyMap_ok==true then return end self.encryptKeyMap[self.columnNames[index]]=true
end function encryptNumber(self,value)local temp=SecurityInt:new()temp:setValue(value)return temp end
function recordCopyValue(self,temp,cache)if isServerMode()then for k,v in pairs(cache)do temp[k]=v end
else for i=0,#self.columnNames do temp[self.columnNames[i]]=cache[i]end end end
function setReocrdMetatable(self,temp,cache)if not isServerMode()and self:isEncryptNumber()then
setmetatable(temp,{__index=function(_,k)local idx=self.columnNameForKey[k]if idx==nil then return nil end
return self.encryptKeyMap[k]and cache[idx]:getValue()or cache[idx]end,})else self:recordCopyValue(temp,cache)
end end function checkHasId(self,id)if id==nil then Logger.showFatal(self:getDBNameConfig().tableName.."表中没有找到记录，记录id是：nil")
return false end if tonumber(id)==0 then return false end if self:getOriginalDataFromCacheById(id)~=nil then
self:getTable()return true end local tb=self:getTable()if tb==nil then return false end if isServerMode()then
if tb._csvTb and tb._csvTb.cfg~=nil then if tb._csvTb.cfg[id]~=nil then return true end local numId=tonumber(id)
if numId~=nil and tb._csvTb.cfg[numId]~=nil then return true end return(type(id)=="number"and tb._csvTb.cfg[tostring(id)]~=nil)or false
end local ok,row=pcall(tb.getRowById,tb,id)return(ok and row~=nil)and true or false else if tolua.cast(tb:getRowById(id),"CCArray")~=nil then return true end local cfg=self:getDBNameConfig()if cfg and type(cfg.tableName)=="string"and string.sub(cfg.tableName,1,12)=="timeMachine_"then local fbDb=string.gsub(tostring(cfg.databaseName or""),"^timeMachine_","")local fbTb=string.sub(cfg.tableName,13)self._dbControllor=self._dbControllor or DbControllor:ins()local mainTbl=self._dbControllor:getTable(fbDb,fbTb)if mainTbl~=nil and tolua.cast(mainTbl:getRowById(id),"CCArray")~=nil then return true end end return false
end end local function ensureColumnIndex(self,col)self._fieldIndex=self._fieldIndex or{}if self._fieldIndex[col]then return self._fieldIndex[col]end
local numBuckets,strBuckets,nilBucket={},{},{}local allIds=self:getAllIds()for i=1,#allIds do local id=allIds[i]
local row=self:getRowById(id)if row~=nil then local v=row[col]if v==nil or v==""then nilBucket[#nilBucket+1]=id
if v==""then pushBucket(strBuckets,"",id)end elseif type(v)=="number"then pushBucket(numBuckets,v,id)else
pushBucket(strBuckets,tostring(v),id)local nv=tonumber(v)if nv~=nil then pushBucket(numBuckets,nv,id)end
end end end local colIdx={numBuckets=numBuckets,strBuckets=strBuckets,nilBucket=nilBucket}if self:isCacheData()then self._fieldIndex[col]=colIdx end
return colIdx end local function lookupIndexedBucket(self,col,val)if col=="id"then if val==nil or tonumber(val)==0 then return{}end
local cand=tonumber(val)or val if self:checkHasId(cand)then return{cand}end if cand~=val and self:checkHasId(val)then return{val}end
return{}end local colIdx=ensureColumnIndex(self,col)if val==nil then return colIdx.nilBucket end if type(val)=="number"then
return colIdx.numBuckets[val]or colIdx.strBuckets[tostring(val)]or{}end local nVal=tonumber(val)if nVal~=nil and colIdx.numBuckets[nVal]~=nil then return colIdx.numBuckets[nVal]end
return colIdx.strBuckets[tostring(val)]or{}end local function evalServerConditionIds(self,conditionStr)if self._condCache and self._condCache[conditionStr]then
return copyArray(self._condCache[conditionStr])end local trimmed=string.match(conditionStr,"^%s*(.-)%s*$")
local neqCol,neqVal=string.match(trimmed,'^([%w_]+)%s*[!<>]=?%s*"?\'?([^"\'%s]+)"?\'?$')if neqCol=="id"and tonumber(neqVal)==0 and(string.find(trimmed,"!=",1,true)or string.find(trimmed,"<>",1,true))then
return copyArray(self:getAllIds())end local eqCol,eqVal=string.match(trimmed,'^([%w_]+)%s*==?%s*"([^"]*)"$')
if not eqCol then eqCol,eqVal=string.match(trimmed,"^([%w_]+)%s*==?%s*'([^']*)'$")end if not eqCol then eqCol,eqVal=string.match(trimmed,"^([%w_]+)%s*==?%s*([%+%-]?%d+%.?%d*)$")end
if eqCol and not SQL_KEYWORDS[string.upper(eqCol)]then local matched=copyArray(lookupIndexedBucket(self,eqCol,eqVal))
if self:isCacheData()then self._condCache=self._condCache or{};self._condCache[conditionStr]=matched end
return copyArray(matched)end local ast=parseConditionAst(trimmed)if not ast then Logger.showTrace(self:getDBNameConfig().tableName.."表中无法解析查询条件："..tostring(conditionStr))
return{}end local candidateIds if ast.kind=="AND"and ast.left.kind=="CMP"and(ast.left.op=="="or ast.left.op=="==")then
candidateIds=lookupIndexedBucket(self,ast.left.col,ast.left.val)ast=ast.right elseif ast.kind=="CMP"and(ast.op=="="or ast.op=="==")then
local matched=copyArray(lookupIndexedBucket(self,ast.col,ast.val))if self:isCacheData()then self._condCache=self._condCache or{};self._condCache[conditionStr]=matched end
return copyArray(matched)else candidateIds=self:getAllIds()end local out={}for i=1,#candidateIds do local id=candidateIds[i]
local row=self:getRowById(id)if row~=nil and evalAstOnRow(ast,row,id)then out[#out+1]=id end end if self:isCacheData()then self._condCache=self._condCache or{};self._condCache[conditionStr]=out end
return copyArray(out)end function getIdsByConditionStr(self,conditionStr)if conditionStr==nil or conditionStr==""then
Logger.showFatal("conditionStr不能为nil或空字符串，查询失败")return nil end local tb=self:getTable()if isServerMode()then
return tb and evalServerConditionIds(self,conditionStr)or{}end if tb==nil then return{}end local arr=tolua.cast(tb:getIdsByConditionStr(conditionStr),"CCArray")
local out={}if arr==nil then Logger.showFatal(self:getDBNameConfig().tableName.."表中没有找到记录，查询条件是："..conditionStr)
return out end for i=0,arr:count()-1 do out[#out+1]=tonumber(tolua.cast(arr:objectAtIndex(i),"CCString"):getCString())
end return out end function getAllIds(self)self:getTable()if self._allIds==nil then if isServerMode()then
self._allIds=copyArray(self._dataTable and self._dataTable:getAllIds()or{})else self._allIds=self:getIdsByConditionStr('id != "0"')or{}
end table.sort(self._allIds,compareIdsAsc)end return self._allIds end
function getValueByIdAndKey(self,id,columnName)local tb=self:getTable()if not isServerMode()and tb==nil then
return nil end if columnName==nil then Logger.showFatal(self:getDBNameConfig().tableName.."表中没有找到字段：nil")
return nil end if not isServerMode()and self.columnNameForKey[columnName]==nil then local str=self:getDBNameConfig().tableName..lang("translate_55")..columnName
Logger.showFatal(str)return str end local row=self:getRowById(id)return row and row[columnName]or nil end
function whereEq(self,col,val)if col==nil then return{},{}end self:getTable()local ids=copyArray(lookupIndexedBucket(self,col,val))
local rows={}for i=1,#ids do local row=self:getRowById(ids[i])if row~=nil then rows[#rows+1]=row end end
return rows,ids end function whereEqIds(self,col,val)if col==nil then return{}end self:getTable()return copyArray(lookupIndexedBucket(self,col,val))
end function findFirst(self,col,val)if col==nil then return nil,nil end self:getTable()local firstId=lookupIndexedBucket(self,col,val)[1]
if firstId==nil then return nil,nil end return self:getRowById(firstId),firstId end
function getField(self,id,col,default)if id==nil or col==nil then return default end self:getTable()if not self:checkHasId(id)then return default end
if self.getRowById==getRowById then local cached=self:getOriginalDataFromCacheById(id)if cached~=nil then
if isServerMode()then local v=cached[col]return(v~=nil)and v or default end local idx=self.columnNameForKey and self.columnNameForKey[col]
if idx~=nil and cached[idx]~=nil then return(self:isEncryptNumber()and self.encryptKeyMap[col])and cached[idx]:getValue()or cached[idx]
end return default end end local row=self:getRowById(id)if row==nil or row[col]==nil then return default end
return row[col]end function getSingletonField(self,col,default)if col==nil then return default end local sid=self._id or self._singletonId
if sid==nil then sid=self:checkHasId(1)and 1 or(self:getAllIds()[1]or nil)self._singletonId=sid end if sid==nil then return default end
return self:getField(sid,col,default)end
function isCacheData(self)return true end
function getDBNameConfig(self)Logger.showFatal("BaseDBReader的getDBNameConfig必须自己重写")end
