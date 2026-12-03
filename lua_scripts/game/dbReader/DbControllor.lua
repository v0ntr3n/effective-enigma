module(...,seeall("lib.Class"),package.seeall)
function new(self,...)if _ins~=nil then Logger.showFatal("DbControllor 是一个单例，不能手动初始化")end return super.new(self,...)
end _ins=nil function ins(self)_ins=_ins or self:new()return _ins end
function ctor(self)self._tbMap={}self._missingMap={}super.ctor(self)end
function clearAllTb(self)self._tbMap={}self._missingMap={}CConfigurationManager:sharedConfigurationManager(true)
end local function _dbFileExists(dbRelPath)local kdb=rawget(_G,"KESTREL_DB_DIR")if type(kdb)=="string"and kdb~=""then local base=string.match(dbRelPath,"([^/\\]+)$")or dbRelPath local fh=io and io.open and io.open(kdb.."/"..base,"rb")if fh then fh:close()return true end return true end local fu=(CCFileUtils and type(CCFileUtils.sharedFileUtils)=="function"and CCFileUtils:sharedFileUtils())
or(ax and ax.FileUtils and type(ax.FileUtils.getInstance)=="function"and ax.FileUtils:getInstance())if fu and type(fu.isFileExist)=="function"then
local ok,exists=pcall(fu.isFileExist,fu,dbRelPath)if ok then return exists==true end end return true end
local function _warnMissingTable(databaseName,tableName,reason)local msg=string.format("数据表没有找到:%s.%s (%s)",tostring(databaseName),tostring(tableName),tostring(reason))
if Logger and type(Logger.showWarning)=="function"then Logger.showWarning(msg)elseif Logger and type(Logger.showTrace)=="function"then
Logger.showTrace(msg)else print(msg)end end
function getTable(self,databaseName,tableName)local key=string.format("%s_%s",databaseName,tableName)
local temp=self._tbMap[key]if temp then return temp end if self._missingMap and self._missingMap[key]then
return nil end local dbRelPath=string.format("database/%s.db",databaseName)if not _dbFileExists(dbRelPath)then
self._missingMap=self._missingMap or{}self._missingMap[key]=true _warnMissingTable(databaseName,tableName,"missing db file")
return nil end temp=CConfigurationManager:sharedConfigurationManager(false):getTable(dbRelPath,tableName)
if temp==nil then self:clearAllTb()temp=CConfigurationManager:sharedConfigurationManager(false):getTable(dbRelPath,tableName)
if temp==nil then self._missingMap=self._missingMap or{}self._missingMap[key]=true _warnMissingTable(databaseName,tableName,"missing table")
return nil end if g.isDebug then g.alertSuspend:showAlert("清理了一波数据库")end end self._tbMap[key]=temp return temp
end
