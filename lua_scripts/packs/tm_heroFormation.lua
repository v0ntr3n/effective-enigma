local _P=require("packs.init") local _R=_P.r local _B=_P.b local _BT=_P.bt local _PS=package.seeall local _SM=_P.sm local _SU=_P.su local _RM=_P.rm local _RT=_P.rt local _RS=_P.rs local _RC=_P.rc local _RU=_P.ru
_R("game/game_TM/modules_TM/heroFormation/AttrCalculateUtil",function()return function(...) module(...,seeall"lib.Class",_PS)AttrConst=_RC"AttrConst"key_list={1,2,3,4,5,9,32,33,55,56,94,95,96,97,98,99,100,101,170,171,175,176,177,178,179}
function getAttr(a,b,c)local d if b.formationPos then d=g.mainData_TM.heroFormationData:getArmInfo(b.formationPos)end local e=AttrConst.per_add_map[c]local f=b:getAttr(c)f=f+g.mainData_TM.heroTitleData:getEquipAttr(b.record.prototype,c)if d then f=f+d:getAttr(c)+a:getGiftAddAllAttr(c,b.record)local h=a._teamAttrCache and a._teamAttrCache.base[c]if h==nil then h=g.mainData_TM.astrolabeData:getAttr(c)h=h+a:getMasterGongMingAttr(c)h=h+a:getCollectionUnlockAttr(c,b)h=h+g.mainData_TM.playerTitleData:getAttr(c)h=h+g.mainData_TM.heroFormationData:getAttrPetGiftAddAll(c)h=h+g.mainData_TM.heroFormationData:getHeroGoldAttrAddAll(c)h=h+g.mainData_TM.heroFormationData:getHeroDarkGoldAttrAddAll(c)h=h+g.mainData_TM.heroFormationData:getHeroPurpleGoldAttrAddAll(c)h=h+g.mainData_TM.heroFormationData:getHeroColorGoldAttrAddAll(c)h=h+g.mainData_TM.heroFormationData:getHeroTrayGoldAttrAddAll(c)h=h+g.mainData_TM.heroFormationData:getHeroGildGoldAttrAddAll(c)h=h+g.mainData_TM.heroFormationData:getArmGoldAttrAddAll(c)h=h+g.mainData_TM.heroFormationData:getArmDarkGoldAttrAddAll(c)h=h+g.mainData_TM.heroFormationData:getArmPurpleGoldAttrAddAll(c)h=h+g.mainData_TM.heroFormationData:getArmColorGoldAttrAddAll(c)h=h+g.mainData_TM.heroFormationData:getArmTrayGoldAttrAddAll(c)h=h+g.mainData_TM.heroFormationData:getArmPurpleGoldSuitAttrAddAll(c)h=h+a:getHeroTitleAttr(b,c)h=h+a:getHunshiTechAttr(c)h=h+g.mainData_TM.ployData:getAttr(c)h=h+g.mainData_TM.greatSealData:getAttr(c)if a._teamAttrCache then a._teamAttrCache.base[c]=h end end f=f+h end if b.isProtagonist then f=f+g.mainData_TM.astrolabeData:getMajorAttr(c)+a:getFashionAttr(c)+g.mainData_TM.playerTitleData:getMainHeroAttr(c)end local i=1 if e then i=b:getAttr(e)/10000+1 i=i+g.mainData_TM.heroTitleData:getEquipAttr(b.record.prototype,e)/10000 if d then i=i+d:getAttr(e)/10000+a:getGiftAddAllAttr(e,b.record)/10000 local j=a._teamAttrCache and a._teamAttrCache.per[e]if j==nil then j=g.mainData_TM.astrolabeData:getAttr(e)/10000 j=j+a:getMasterGongMingAttr(e)/10000 j=j+a:getCollectionUnlockAttr(e,b)/10000 j=j+g.mainData_TM.playerTitleData:getAttr(e)/10000 j=j+g.mainData_TM.heroFormationData:getAttrPetGiftAddAll(e)/10000 j=j+g.mainData_TM.heroFormationData:getHeroGoldAttrAddAll(e)/10000 j=j+g.mainData_TM.heroFormationData:getHeroDarkGoldAttrAddAll(e)/10000 j=j+g.mainData_TM.heroFormationData:getHeroPurpleGoldAttrAddAll(e)/10000 j=j+g.mainData_TM.heroFormationData:getHeroColorGoldAttrAddAll(e)/10000 j=j+g.mainData_TM.heroFormationData:getHeroTrayGoldAttrAddAll(e)/10000 j=j+g.mainData_TM.heroFormationData:getHeroGildGoldAttrAddAll(e)/10000 j=j+g.mainData_TM.heroFormationData:getArmGoldAttrAddAll(e)/10000 j=j+g.mainData_TM.heroFormationData:getArmDarkGoldAttrAddAll(e)/10000 j=j+g.mainData_TM.heroFormationData:getArmPurpleGoldAttrAddAll(e)/10000 j=j+g.mainData_TM.heroFormationData:getArmColorGoldAttrAddAll(e)/10000 j=j+g.mainData_TM.heroFormationData:getArmTrayGoldAttrAddAll(e)/10000 j=j+g.mainData_TM.heroFormationData:getArmPurpleGoldSuitAttrAddAll(e)/10000 j=j+a:getHeroTitleAttr(b,e)/10000 j=j+a:getHunshiTechAttr(e)/10000 j=j+g.mainData_TM.ployData:getAttr(e)/10000 j=j+g.mainData_TM.greatSealData:getAttr(e)/10000 if a._teamAttrCache then a._teamAttrCache.per[e]=j end end i=i+j end if b.isProtagonist then i=i+g.mainData_TM.astrolabeData:getMajorAttr(e)/10000+a:getFashionAttr(e)/10000+g.mainData_TM.playerTitleData:getMainHeroAttr(e)/10000 end end local k=0 local l=AttrConst.per_final_map[c]if l then k=b:getAttr(l)k=k+g.mainData_TM.heroTitleData:getEquipAttr(b.record.prototype,l)if d then k=k+d:getAttr(l)+a:getGiftAddAllAttr(l,b.record)k=k+g.mainData_TM.heroFormationData.formationBookInfo:getAttr(b.hid,l)local m=a._teamAttrCache and a._teamAttrCache.final[l]if m==nil then m=a:getCollectionUnlockAttr(l,b)m=m+g.mainData_TM.heroFormationData:getAttrProtectionAddall(l)m=m+g.mainData_TM.playerTitleData:getAttr(l)m=m+a:getMasterGongMingAttr(l)m=m+g.mainData_TM.heroFormationData:getAttrPetGiftAddAll(l)m=m+g.mainData_TM.heroFormationData:getHeroGoldAttrAddAll(l)m=m+g.mainData_TM.heroFormationData:getHeroDarkGoldAttrAddAll(l)m=m+g.mainData_TM.heroFormationData:getHeroPurpleGoldAttrAddAll(l)m=m+g.mainData_TM.heroFormationData:getHeroColorGoldAttrAddAll(l)m=m+g.mainData_TM.heroFormationData:getHeroTrayGoldAttrAddAll(l)m=m+g.mainData_TM.heroFormationData:getHeroGildGoldAttrAddAll(l)m=m+g.mainData_TM.heroFormationData:getArmGoldAttrAddAll(l)m=m+g.mainData_TM.heroFormationData:getArmDarkGoldAttrAddAll(l)m=m+g.mainData_TM.heroFormationData:getArmPurpleGoldAttrAddAll(l)m=m+g.mainData_TM.heroFormationData:getArmColorGoldAttrAddAll(l)m=m+g.mainData_TM.heroFormationData:getArmTrayGoldAttrAddAll(l)m=m+g.mainData_TM.heroFormationData:getArmPurpleGoldSuitAttrAddAll(l)m=m+a:getHeroTitleAttr(b,l)m=m+a:getHunshiTechAttr(l)m=m+g.mainData_TM.ployData:getAttr(l)m=m+g.mainData_TM.greatSealData:getAttr(l)if a._teamAttrCache then a._teamAttrCache.final[l]=m end end k=k+m end if b.isProtagonist then k=k+g.mainData_TM.playerTitleData:getMainHeroAttr(l)end end local n=1 local o=AttrConst.percent_final_map[c]if o then n=b:getAttr(o)/10000+1 n=n+g.mainData_TM.heroTitleData:getEquipAttr(b.record.prototype,o)/10000 if d then n=n+d:getAttr(o)/10000+a:getGiftAddAllAttr(o,b.record)/10000 local p=a._teamAttrCache and a._teamAttrCache.per_final[o]if p==nil then p=g.mainData_TM.astrolabeData:getAttr(o)/10000 p=p+a:getMasterGongMingAttr(o)/10000 p=p+a:getCollectionUnlockAttr(o,b)/10000 p=p+g.mainData_TM.playerTitleData:getAttr(o)/10000 p=p+g.mainData_TM.heroFormationData:getAttrPetGiftAddAll(o)/10000 p=p+g.mainData_TM.heroFormationData:getHeroGoldAttrAddAll(o)/10000 p=p+g.mainData_TM.heroFormationData:getHeroDarkGoldAttrAddAll(o)/10000 p=p+g.mainData_TM.heroFormationData:getHeroPurpleGoldAttrAddAll(o)/10000 p=p+g.mainData_TM.heroFormationData:getHeroColorGoldAttrAddAll(o)/10000 p=p+g.mainData_TM.heroFormationData:getHeroTrayGoldAttrAddAll(o)/10000 p=p+g.mainData_TM.heroFormationData:getHeroGildGoldAttrAddAll(o)/10000 p=p+g.mainData_TM.heroFormationData:getArmGoldAttrAddAll(o)/10000 p=p+g.mainData_TM.heroFormationData:getArmDarkGoldAttrAddAll(o)/10000 p=p+g.mainData_TM.heroFormationData:getArmPurpleGoldAttrAddAll(o)/10000 p=p+g.mainData_TM.heroFormationData:getArmColorGoldAttrAddAll(o)/10000 p=p+g.mainData_TM.heroFormationData:getArmTrayGoldAttrAddAll(o)/10000 p=p+g.mainData_TM.heroFormationData:getArmPurpleGoldSuitAttrAddAll(o)/10000 p=p+a:getHeroTitleAttr(b,o)/10000 p=p+a:getHunshiTechAttr(o)/10000 p=p+g.mainData_TM.ployData:getAttr(o)/10000 p=p+g.mainData_TM.greatSealData:getAttr(o)/10000 if a._teamAttrCache then a._teamAttrCache.per_final[o]=p end end n=n+p end if b.isProtagonist then n=n+g.mainData_TM.astrolabeData:getMajorAttr(o)/10000+a:getFashionAttr(o)/10000+g.mainData_TM.playerTitleData:getMainHeroAttr(o)/10000 end end local q=(f*i+k)*n return math.floor(q),q,f,i end
function getHunshiTechAttr(a,b)if not g.mainData_TM.legionCrossServerData:getGuildID()then return 0 end return g.mainData_TM.hunshiTechData:getAttr(b)end
function getHeroLegendBookAttr(a,b)local c=g.mainData.heroLegendBookData:getAttr(b)local d=g.mainData.heroLegendBookData:getPercentAttr(b)+g.mainData.heroLegendBookData:getMasterAttr(b)+g.mainData.heroLegendBookData:getHalidomAddPer(b)return c*(1+d/10000)end
function getMasterGongMingAttr(a,b)return g.mainData_TM.heroFormationData.masterInfo:getAttr(b)or 0 end
function getGodAnimalBookAttr(a,b)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_102)==false then return 0 end return g.mainData.godAnimalBookData:getAttr(b)end
function getFashionAttr(a,b)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_67)==false then return 0 end return g.mainData_TM.userdata.dress_attrMap[b]or 0 end
function getHeroDressBookAttr(a,b,c)return g.mainData_TM.heroDressData:getAttr(b,c)end
function getStoryHeroDressBookAttr(a,b,c)return g.mainData_TM.heroDressData:getAttrStory(b,c)end
function getFamousHeroBookAttr(a,b,c)return g.famousHeroBookManager:getFamousHeroAttr(b,c)end
function getCollectionUnlockAttr(a,b,c)if not g.mainData_TM or not g.mainData_TM.openSwitchData or g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_235)==false then return 0 end local d=g.mainData_TM.collectionData if not d or not d.getCollectionAttr then return 0 end local e,f=pcall(d.getCollectionAttr,d,b,c)return(e and type(f)=="number"and f)or 0 end
function getQuarterAttr(a,b,c)return g.mainData.actQuarterData:getQuarterAttr(b,c)end
function getFashionBookAttr(a,b)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_67)==false then return 0 end return g.mainData_TM.fashionData:getAttr(b)end
function getPetBookAttr(a,b)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_74)==false then return 0 end return g.mainData.petBookData:getAttr(b)end
function getGodArmBookAttr(a,b)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_94)==false then return 0 end return g.mainData.godArmBookData:getAttr(b)end
function getBingFuBookAttr(a,b)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_128)==false then return 0 end return g.mainData.bingFuBookData:getAttr(b)end
function getBuddyAddAllAttr(a,b)local c=g.mainData_TM.heroFormationData:getAttrBuddyAddAll()return c[b]or 0 end
function getAttrBrochureGiftAddAll(a,b)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_117)==false then return 0 end local c=g.mainData_TM.heroFormationData:getAttrBrochureGiftAddAll()return c[b]or 0 end
function isGiftAddAllAttrValid(a,b,c)if b==1 then return true elseif b==2 then if c.country==1 then return true end elseif b==3 then if c.country==2 then return true end elseif b==4 then if c.country==3 then return true end elseif b==5 then if c.country==4 then return true end elseif b==6 then if c.sex==2 then return true end elseif b==7 then if c.sex==1 then return true end end return false end
function getEquipmentStoreAttr(a,b)local c=g.mainData.equipmentStoreData:getAttr(b)return c end
function getGodArmWashGroupAttr(a,b)if a._teamAttrCache and a._teamAttrCache.wash then local c=a._teamAttrCache.wash[b]if c~=nil then return c end end local d=0 for e,f in ipairs(g.mainData_TM.heroFormationData.arming)do local h=f:getArm(9)if h then d=d+(h.wash_group_attrMap[b]or 0)end end if a._teamAttrCache and a._teamAttrCache.wash then a._teamAttrCache.wash[b]=d end return d end
function getBrochureUpgradeAttr(a,b)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_117)==false then return 0 end return g.mainData.brochureUpgradeData:getAttr(b)or 0 end
function getHalidomAttr(a,b)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_120)==false then return 0 end return g.mainData.halidomData:getAttr(b)or 0 end
function getStatueAttr(a,b)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_154)==false then return 0 end if not g.mainData.statueData.isok then g.mainData.statueData:parseData{}g.mainData.statueData.isok=true end return g.mainData.statueData:getAttr(b)or 0 end
function getHeroTitleAttr(a,b,c)return g.mainData_TM.heroTitleData:getAttr(c)end
function getJobAttr(a,b)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_163)==false then return 0 end if not g.mainData.jobData.isok then g.mainData.jobData:init1()end return g.mainData.jobData:getAttr(b)end
function getPureAttr(a,b,c)local d local e local f local h local i local j local k local l local m if b.formationPos then d=g.mainData_TM.heroFormationData:getArmInfo(b.formationPos)m=g.mainData_TM.heroFormationData:getMoraleCalculateData()end local n=b:getAttr(c)n=n+g.mainData_TM.heroTitleData:getEquipAttr(b.record.prototype,c)if d then n=n+d:getAttr(c)+g.mainData_TM.astrolabeData:getAttr(c)+a:getGiftAddAllAttr(c,b.record)n=n+a:getMasterGongMingAttr(c)n=n+a:getCollectionUnlockAttr(c,b)n=n+g.mainData_TM.heroFormationData.formationBookInfo:getAttr(b.hid,c)n=n+g.mainData_TM.heroFormationData:getAttrProtectionAddall(c)n=n+g.mainData_TM.playerTitleData:getAttr(c)n=n+g.mainData_TM.heroFormationData:getAttrPetGiftAddAll(c)n=n+g.mainData_TM.heroFormationData:getHeroGoldAttrAddAll(c)n=n+g.mainData_TM.heroFormationData:getHeroDarkGoldAttrAddAll(c)n=n+g.mainData_TM.heroFormationData:getHeroPurpleGoldAttrAddAll(c)n=n+g.mainData_TM.heroFormationData:getHeroColorGoldAttrAddAll(c)n=n+g.mainData_TM.heroFormationData:getHeroTrayGoldAttrAddAll(c)n=n+g.mainData_TM.heroFormationData:getHeroGildGoldAttrAddAll(c)n=n+g.mainData_TM.heroFormationData:getArmGoldAttrAddAll(c)n=n+g.mainData_TM.heroFormationData:getArmDarkGoldAttrAddAll(c)n=n+g.mainData_TM.heroFormationData:getArmPurpleGoldAttrAddAll(c)n=n+g.mainData_TM.heroFormationData:getArmColorGoldAttrAddAll(c)n=n+g.mainData_TM.heroFormationData:getArmTrayGoldAttrAddAll(c)n=n+g.mainData_TM.heroFormationData:getArmPurpleGoldSuitAttrAddAll(c)n=n+a:getHeroTitleAttr(b,c)n=n+a:getHunshiTechAttr(c)n=n+g.mainData_TM.ployData:getAttr(c)n=n+g.mainData_TM.greatSealData:getAttr(c)end if b.isProtagonist then n=n+g.mainData_TM.astrolabeData:getMajorAttr(c)+a:getFashionAttr(c)+g.mainData_TM.playerTitleData:getMainHeroAttr(c)end if c==49 then return n+a:getPureAttr(b,138)elseif c==50 then return n+a:getPureAttr(b,139)elseif c==47 then return n+a:getPureAttr(b,140)elseif c==48 then return n+a:getPureAttr(b,141)end return n end
function getFc(a,b)local c=0 local d={}for e,f in ipairs(key_list)do local h,i=a:getAttr(b,f)local j=i*(g.databaseManager.heroInterfaceReader:getCombatMultiValue(f)or 0)c=c+j d[f]=h end return c,d end
function getGodAnimalFc(a)local b=0 local c=g.mainData_TM and g.mainData_TM.heroFormationData and g.mainData_TM.heroFormationData.godAnimalData if type(c)~="table"then return 0 end for d,e in pairs(c)do for f,h in ipairs(key_list)do local i=e:getAttr(h)local j=1 local k=0 local l=AttrConst.per_add_map[h]local m=AttrConst.per_final_map[h]if l then j=j+e:getAttr(l)/10000 end if m then k=k+e:getAttr(m)end local n=i*j+k local o=n*(g.databaseManager.heroInterfaceReader:getCombatMultiValue(h)or 0)b=b+o end end return b end
function getShowAttrMap(a,b)local c={}local d={1,4,5,9,32,33,55,56,94,95,96,97,2,3}for e,f in ipairs(d)do c[f]=a:getAttr(b,f)end return c end
function getAttrMapDis(a,b,c,d)local e={}for f,g in ipairs(d)do local h=b[g]or 0 local i=c[g]or 0 local j=i-h if j~=0 then table.insert(e,{g,j})end end return e end
function getTotalFc(a)a._teamAttrCache={base={},per={},final={},per_final={},wash={},gift={}}local b=0 local c={}local d,e=pcall(function()local d=g.mainData_TM and g.mainData_TM.heroFormationData if d and type(d.position)=="table"then for e,f in pairs(d.position)do local h=d:getHeroInfo(e)if h then local i,j=a:getFc(h)b=b+i a:_saveAttr(c,j)end end end end)a._teamAttrCache=nil if not d and Logger and Logger.showError then pcall(Logger.showError,tostring(e))end local f,h=pcall(a.getGodAnimalFc,a)if f and type(h)=="number"then b=b+h end return math.floor(b/10000),c end
function _saveAttr(a,b,c)for d=1,9 do local e=b[d]or 0 local f=c[d]or 0 b[d]=e+f end end
function getAttrMapFc(a,b)local c=0 for d,e in ipairs(key_list)do local f=b[e]or 0 local h=AttrConst.per_final_map[e]if h then f=f+(b[h]or 0)end local i=f*(g.databaseManager.heroInterfaceReader:getCombatMultiValue(e)or 0)c=c+i end return c/10000 end
if not _patchedCrash6AttrCalcTmV2 then _patchedCrash6AttrCalcTmV2=true function getGiftAddAllAttr(a,b,c)if type(c)~="table"then return 0 end local d=0 local e=g.mainData_TM if not e then return 0 end local f=e.heroFormationData local h={f and f.attrList_giftAddAll,e.userdata and e.userdata.dress_attrList_giftAddAll,e.starSoulData and e.starSoulData.attrList_giftAddAll,f and f.arm_attrList_giftAddAll,f and f.spirit_attrList_giftAddAll,f and f.yanWu_attrList_giftAddAll,e.heroDressData and e.heroDressData.attrList_giftAddAll,e.fashionData and e.fashionData.attrList_giftAddAll,f and f.skin_attrList_giftAddAll}for i=1,9 do local j=h[i]if type(j)=="table"then for k,l in ipairs(j)do if type(l)=="table"and type(l.attrs)=="table"and a:isGiftAddAllAttrValid(l.type,c)then d=(l.attrs[b]or 0)+d end end end end return d end local d=getHalidomAttr function getHalidomAttr(a,b)if not d then return 0 end local c,e=pcall(d,a,b)return(c and type(e)=="number"and e)or 0 end local e=getStatueAttr function getStatueAttr(a,b)if not e then return 0 end local c,d=pcall(e,a,b)return(c and type(d)=="number"and d)or 0 end local n=getJobAttr function getJobAttr(a,b)local c=g.mainData_TM if not c or not c.openSwitchData or c.openSwitchData:isAlreadyOpen((g.openSwitchConst_TM and"g.mainData_TM"=="g.mainData_TM"and g.openSwitchConst_TM.NODE_163)or g.openSwitchConst.NODE_163)==false then return 0 end local d=c.jobData if not d then return 0 end if not d.isok then if d.init1 then pcall(d.init1,d)end d.attrMap=d.attrMap or{}d.isok=true end d.attrMap=d.attrMap or{}if d.getAttr then local e,f=pcall(d.getAttr,d,b)return(e and type(f)=="number"and f)or 0 end return 0 end local h=getAttr function getAttr(a,b,c)if type(b)~="table"and type(b)~="userdata"then return 0,0,0,1 end local d,e,f,g,i=pcall(h,a,b,c)if d and type(e)=="number"then return e,f or e,g or e,i or 1 end local j=(b.getAttr and select(2,pcall(b.getAttr,b,c)))or 0 j=tonumber(j)or 0 return math.floor(j),j,j,1 end local f=getPureAttr function getPureAttr(a,b,c)if type(b)~="table"and type(b)~="userdata"then return 0 end local d,e=pcall(f,a,b,c)if d and type(e)=="number"then return e end local g=(b.getAttr and select(2,pcall(b.getAttr,b,c)))or 0 return tonumber(g)or 0 end local i=getFc function getFc(a,b)if type(b)~="table"and type(b)~="userdata"then return 0,{}end local c,d,e=pcall(i,a,b)if c and type(d)=="number"then return d,type(e)=="table"and e or{}end return 0,{}end local a=getShowAttrMap function getShowAttrMap(b,c)if not a then return{}end local d,e=pcall(a,b,c)if d and type(e)=="table"then return e end return{}end end end end,true)
_R("game/game_TM/modules_TM/heroFormation/FormationDetailView",function(...) module(...,_SM"heroFormation.FormationDetailView",_PS)
_M=getfenv(1)
HeroArmSlotGroup=_RT"heroFormation.component.HeroArmSlotGroup"
FormationProxy=_RT"formation.FormationProxy"
ArmProxy=_RT"arm.ArmProxy"
AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"
BaseItemIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemIcon")
HeroProxy=_RT"hero.HeroProxy"
FormationDetailViewUIEffectUtil=_RT"heroFormation.FormationDetailViewUIEffectUtil"
AutoStrengthenUIEffectUtil=_RT"heroFormation.AutoStrengthenUIEffectUtil"
FormationUtil=_RT"heroFormation.FormationUtil"
HeroSpiritSlotGroup=_RT"heroFormation.component.HeroSpiritSlotGroup"
HeroYanWuSlotGroup=_RT"heroFormation.component.HeroYanWuSlotGroup"
HeroBrochureSlotGroup=_RT"heroFormation.component.HeroBrochureSlotGroup"
HeroBingFuSlotGroup=_RT"heroFormation.component.HeroBingFuSlotGroup"
HeroBingShuSlotGroup=_RT"heroFormation.component.HeroBingShuSlotGroup"
HeroJobSkillSlotGroup=_RT"heroFormation.component.HeroJobSkillSlotGroup"
PlayerTitleIcon=require("game.game_TM.ui_TM.PlayerTitleIcon")
FormationDetailUnionView=_RT"heroFormation.FormationDetailUnionView"
FormationDetailViewRightCell=_RT"heroFormation.FormationDetailViewRightCell"
HeroFormationDetailAuraItem=_RT"heroFormation.component.HeroFormationDetailAuraItem"
HeroSoulStoneSlotGroup=_RT"heroFormation.component.HeroSoulStoneSlotGroup"
HeroSoulJadeSlotGroup=_RT"heroFormation.component.HeroSoulJadeSlotGroup"
function dispose(a)
g.guideManager:unregister(a)
a.formationScene=nil
a:clearArmatureRes()
a.armSlotGroup:dispose()
a.autoStrengthenUIEffectUti:dispose()
a:removeHeroSound()
a.ui:removeFromParentAndCleanup(true)
end
function initLayout(a)
a.ui=g.baseJsonUI:new("UI_timeMachine_heroFormation_hero")
a.listView_right=a.ui:getUIByName("ListView_right_attrs")
local b=FormationDetailViewRightCell:new()
a.listView_right:pushBackCustomItem(b)
b:setData({parent=a})
a.ui:addEvent(a:createEventTable())
a.ui:addTouchBeginSoundMap(a:createTabSound())
a.panel_hero=a.ui:getUIByName("Panel_touch")
a.label_name=a.ui:getUIByName("Label_heroName")
a.button_equip=a.ui:getUIByName("Button_equip")
a.button_fashion=a.ui:getUIByName("Button_fashion")
a.button_morale=a.ui:getUIByName("Button_morale")
a.label_job=a.ui:getUIByName("Label_jobname")
a.image_job=a.ui:getUIByName("Image_2")
a.button_soulSkill=a.ui:getUIByName("Button_soulSkill")
a.button_equip_spirit=a.ui:getUIByName("Button_equip_spirit")
a.button_hero=a.ui:getUIByName("Button_hero")
a.image_bgRight=a.ui:getUIByName("Image_bgRight")
a.panel_brochure=a.ui:getUIByName("Panel_brochure")
a.panel_bingfu=a.ui:getUIByName("Panel_bingfu")
a.panel_bingShu=a.ui:getUIByName("Panel_bingshu")
a.panel_jobSkill=a.ui:getUIByName("Panel_jobskill")
a.panel_hunshi=a.ui:getUIByName("Panel_hunshi")
a.panel_hunyu=a.ui:getUIByName("Panel_hunyu")
a.img_pill=a.ui:getUIByName("Image_pill")
a.img_pill:setVisible(false)
a.panel_career=a.ui:getUIByName("Panel_career")
a.panel_country=a.ui:getUIByName("Panel_country")
a.panel_cut=a.ui:getUIByName("Panel_cut")
a.image_arrow_levelUp=a.ui:getUIByName("Image_arrow_levelUp")
a.image_arrow_progress=a.ui:getUIByName("Image_arrow_progress")
a.image_arrow_awake=a.ui:getUIByName("Image_arrow_awake")
a.moraleBg=a.ui:getUIByName("Image_moraleBg")
a.moraleLab=a.ui:getUIByName("Label_morale")
a.moraleBg:setVisible(false)
a.image_arrow_levelUp:setScale(0.8)
a.image_arrow_progress:setScale(0.8)
a.image_arrow_awake:setScale(0.8)
UIEffectUtil:playFloat(a.image_arrow_levelUp,ccp(0,-10),ccp(0,10),0.5)
UIEffectUtil:playFloat(a.image_arrow_progress,ccp(0,-10),ccp(0,10),0.5)
UIEffectUtil:playFloat(a.image_arrow_awake,ccp(0,-10),ccp(0,10),0.5)
a.panel_pet=a.ui:getUIByName("Panel_pet")
a.petArmatrueView=PetArmatureView:new()
a.panel_pet:addChild(a.petArmatrueView)
a:setLabelStroke()
a:addEventPanelHero()
a.formationDetailUnionView=FormationDetailUnionView:new()
a.listView_union:pushBackCustomItem(a.formationDetailUnionView.panel)
a:initArmSlotGroup()
a.autoStrengthenUIEffectUti=AutoStrengthenUIEffectUtil:new()
a.autoStrengthenUIEffectUti:regUI(a.ui)
a.skill_slot_armature=UIEffectUtil:playArmature("touxiangkuang_up",nil,ccp(0,0),0,a.skill_slot3,10)
a.skill_slot_armature:setScale(0.6)
a.skill_slot_armature:setVisible(false)
if(g.SDKUtil.getAppleReviewState())then
a.ui:getUIByName("Button_fashionChange"):setVisible(false)
end
a.image_fashionRed=a.ui:getUIByName("Image_fashionRed")
a.panel_arm=a.ui:getUIByName("Panel_arm")
a.panel_spirit=a.ui:getUIByName("Panel_spirit")
a.panel_yanwu=a.ui:getUIByName("Panel_yanwu")
a.image_spiritRed=a.ui:getUIByName("Image_spiritRed")
a.image_moraleRed=a.ui:getUIByName("Image_moraleRed")
a.image_yanwuRed=a.ui:getUIByName("Image_yanwuRed")
a.image_yanwuRed:setVisible(false)
a.is_show_panel_spirit=false
a.is_show_panel_yanwu=false
a.button_yanwu=a.ui:getUIByName("Button_yanwu")
a.button_spirit=a.ui:getUIByName("Button_spirit")
a.button_yanwu:setVisible(false)
a.button_spirit:setVisible(false)
a.button_morale=a.ui:getUIByName("Button_morale")
if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_139)then
a.button_morale:setVisible(true)
a:updateMoraleRed()
else
a.button_morale:setVisible(false)
a.ui:getUIByName("Button_fashionChange"):setPositionX(a.button_morale:getPositionX())
end
if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_151)then
a.button_soulSkill:setVisible(false)
else
a.button_soulSkill:setVisible(false)
end
a:initImageFc()
a.panel_playerTitle=a.ui:getUIByName("Panel_playerTitle")
a.image_equip_xuanzhong=a.ui:getUIByName("Image_equip_xuanzhong")
a.image_train_xuanzhong=a.ui:getUIByName("Image_train_xuanzhong")
a.image_equip_xuanzhong:setVisible(false)
a.image_train_xuanzhong:setVisible(false)
a.button_train=a.ui:getUIByName("Button_train")
end
function createEventTable(a)
local b={}
b["Button_fashion"]=function()a:onButtonChange()end
b["Panel_career"]=function()a:onTouchCareerPanel()end
b["Button_hero"]=function()a:onButtonHero()end
b["Button_equip"]=function()a:onButtonEquip()end
b["Button_fashionChange"]=function()a:onButtonFashionChange()end
b["Button_yanwu"]=function()a:onButtonYanWu()end
b["Button_spirit"]=function()a:onButtonSpirit()end
b["Button_equip_spirit"]=function()a:onButtonAddSpirits()end
b["Button_train"]=function()a:onButtonTrain()end
b["Button_morale"]=function()a:onButtonMorale()end
b["Button_soulSkill"]=function()g.moduleManager.open(g.panelNameConst_TM.soulSkillPanel,a.heroInfo and a.heroInfo["formationPos"])end
return b
end
function createTabSound(a)
local b={}
b["Button_equip"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_fashion"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_hero"]=2
b["Button_fashionChange"]=2
b["Button_yanwu"]=2
b["Button_spirit"]=2
b["Button_equip_spirit"]=2
b["Button_train"]=2
b["Button_morale"]=2
b["Button_soulSkill"]=2
return b
end
function onButtonSpirit(a)
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_68,true)==false)then
return
end
a.is_show_panel_spirit=not a.is_show_panel_spirit
a.panel_arm:setVisible(not a.is_show_panel_spirit)
a.panel_spirit:setVisible(a.is_show_panel_spirit)
a.button_equip_spirit:setVisible(a.is_show_panel_spirit)
a.button_equip:setVisible(not a.is_show_panel_spirit)
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_117)==false)then
a.panel_brochure:setVisible(false)
else
a.panel_brochure:setVisible(false)
end
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_128)==false)then
a.panel_bingfu:setVisible(false)
else
a.panel_bingfu:setVisible(true)
end
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_155)==false)then
a.panel_bingShu:setVisible(false)
else
a.panel_bingShu:setVisible(true)
end
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_163)==false)then
a.panel_jobSkill:setVisible(false)
else
a.panel_jobSkill:setVisible(true)
end
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_213)==false)then
a.panel_hunshi:setVisible(false)
else
a.panel_hunshi:setVisible(true)
end
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_235)==false)then
a.panel_hunyu:setVisible(false)
else
a.panel_hunyu:setVisible(true)
end
if(a.is_show_panel_spirit)then
a.button_spirit:loadTextureNormal("jsonUI/publicSource/button/public_button_zhuangbei_new.png")
else
a.button_spirit:loadTextureNormal("jsonUI/publicSource/button/public_button_zhanhun_new.png")
end
a:updateYanWuRed()
a:updateButtonYanWu()
a:updateSpiritRed()
a:updateButtonFashionChange()
a:updateButtonHero()
a:updateButtonEquip()
a:updateButtonTrain()
a:updateButtonMorale()
a:updateLabelJob()
end
function onButtonYanWu(a)
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_195,true)==false)then
return
end
a.is_show_panel_yanwu=not a.is_show_panel_yanwu
a.panel_arm:setVisible(not a.is_show_panel_yanwu)
a.panel_yanwu:setVisible(a.is_show_panel_yanwu)
a.button_equip:setVisible(not a.is_show_panel_yanwu)
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_117)==false)then
a.panel_brochure:setVisible(false)
else
a.panel_brochure:setVisible(false)
end
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_128)==false)then
a.panel_bingfu:setVisible(false)
else
a.panel_bingfu:setVisible(false)
end
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_155)==false)then
a.panel_bingShu:setVisible(false)
else
a.panel_bingShu:setVisible(false)
end
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_163)==false)then
a.panel_jobSkill:setVisible(false)
else
a.panel_jobSkill:setVisible(false)
end
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_213)==false)then
a.panel_hunshi:setVisible(false)
else
a.panel_hunshi:setVisible(false)
end
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_235)==false)then
a.panel_hunyu:setVisible(false)
else
a.panel_hunyu:setVisible(false)
end
if(a.is_show_panel_yanwu)then
a.button_yanwu:loadTextureNormal("jsonUI/publicSource/button/public_button_zhuangbei_new.png")
else
a.button_yanwu:loadTextureNormal("jsonUI/uiSource/yanwu/yanwu_in.png")
end
a:updateYanWuRed()
a:updateButtonSpirit()
a:updateSpiritRed()
a:updateButtonFashionChange()
a:updateButtonHero()
a:updateButtonEquip()
a:updateButtonTrain()
a:updateButtonMorale()
a:updateLabelJob()
end
function onButtonAddSpirits(a)
if(g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_68,true)==false)then
return
end
if(a.heroInfo)then
local b=require("game.modules.heroSpirit.SpiritProxy")
b:ins():sendAddMultiSpirit(a.currentPosition)
else
g.alertSuspend:showAlert(lang("hero_formation_alert_1"))
end
end
function setCurrentPosition(a,b)
a.currentPosition=b
a.armSlotGroup:setCurrentPosition(b)
a:setButtonChangeName(b)
local c=g.mainData_TM.heroFormationData["position"][b]
a:setHid(c)
end
function updateButtonMorale(a)a.button_morale:setVisible(false)end
function updateLabelJob(a)a.label_job:setVisible(false)a.image_job:setVisible(false)end
function updateButtonSoulSkill(a)
if(not a.is_show_panel_yanwu)and(not a.is_show_panel_spirit)and g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_151)and a.heroInfo then
a.button_soulSkill:setVisible(false)
else
a.button_soulSkill:setVisible(false)
end
end
function updateButtonTrain(a)
if((not a.is_show_panel_yanwu)and(not a.is_show_panel_spirit)and a.heroInfo)then
a.button_train:setVisible(false)
else
a.button_train:setVisible(false)
end
end
function updateLabelUpgradeLevel(a)
if(a.heroInfo and a.heroInfo["quality"]>=5 and(#a.heroInfo["record"]["hero_upgrade_ids"]>0))then
if a.heroInfo:isUpGildGold()then
a.label_upgrade_level:setVisible(true)
a.label_upgrade_level:setText(string.format(lang("translate_4242"),a.heroInfo["gildGold_rank"],a.heroInfo["gildGold_level"]))
return
elseif a.heroInfo:isUpTrayGold()then
a.label_upgrade_level:setVisible(true)
a.label_upgrade_level:setText(string.format(lang("translate_3722"),a.heroInfo["trayGold_rank"],a.heroInfo["trayGold_level"]))
return
elseif a.heroInfo:isUpColorGold()then
a.label_upgrade_level:setVisible(true)
a.label_upgrade_level:setText(string.format(lang("translate_3133"),a.heroInfo["colorGold_rank"],a.heroInfo["colorGold_level"]))
return
elseif a.heroInfo:isUpPurpleGold()then
a.label_upgrade_level:setVisible(true)
a.label_upgrade_level:setText(string.format(lang("translate_2704"),a.heroInfo["purpleGold_rank"],a.heroInfo["purpleGold_level"]))
return
elseif a.heroInfo:isUpDarkGold()then
a.label_upgrade_level:setVisible(true)
a.label_upgrade_level:setText(string.format(lang("translate_2307"),a.heroInfo["darkGold_rank"],a.heroInfo["darkGold_level"]))
return
elseif a.heroInfo:isUpGold()then
a.label_upgrade_level:setVisible(true)
a.label_upgrade_level:setText(string.format(lang("translate_1728"),a.heroInfo["gold_rank"],a.heroInfo["gold_level"]))
return
end
local b=lang("translate_1577")
if(a.heroInfo["quality"]==5)then
b=lang("translate_863")
elseif(a.heroInfo["quality"]==6)then
b=lang("translate_864")
end
a.label_upgrade_level:setVisible(true)
a.label_upgrade_level:setText(string.format(b,a.heroInfo["upgrade_level"]))
else
a.label_upgrade_level:setVisible(false)
end
end
function addHeroView(a)
a:removeHeroView()
if(a.heroInfo)then
if(a.heroInfo["record"]["lh_id"]and g.mainData_TM.configData:getConfig("hero_show_lihui"))then
a:addLihuiSprite()
else
a:addArmature()
end
else
a:_addDefaultArmature()
end
a:updateButtonHero()
if(g.SDKUtil.getAppleReviewState()==false)then
a:updateButtonFashionChange()
end
end
function updateButtonFashionChange(a)
if((not a.is_show_panel_yanwu)and(not a.is_show_panel_spirit)and a.heroInfo and a.heroInfo["isProtagonist"])then
a.ui:getUIByName("Button_fashionChange"):setVisible(true)
a:updateFashionRed()
else
a.ui:getUIByName("Button_fashionChange"):setVisible(false)
end
if g.mainData_TM.heroSkinData:isOpen()and a.heroInfo and a.heroInfo.record.heroSkin_dress_open==1 then
end
end
function updateValue(a)
if(a.heroInfo==nil)then
return
end
a.label_name:setText(a.heroInfo:getNameWitheEvolveLevel())
a.label_name:setColor(ccc3(g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())))
if a.heroInfo:getQuality()==12 then
g.util.addLabelStrokeHex(a.label_name,"831c78",3)
else
g.util.addLabelStrokeHex(a.label_name,"11223b")
end
a.label_level:setText(a.heroInfo["level"])
a.label_ziZhi:setText(a.heroInfo["record"]["qualification"])
a.attr_last={}
local b=a.heroInfo:getShowBaseAttr()
for c=1,4 do
local d=a[string.format("label_name%s",c)]
local e=a[string.format("label_attr%s",c)]
local f=b[c]
local h=g.databaseManager.affixReader:getName(f)
local i=a:_getAttr(f)
d:setText(h)
e:setText(i)
a.attr_last[c]=i
end
a:updateUnion()
a:updateRemindArrow()
a:updateArmAwakeSkillIcon()
a:updateAngrySkillIcon()
a:updateFashionRed()
a:updateYanWuRed()
a:updateFc()
a:updatePetView()
a:updateLabelUpgradeLevel()
a:updateAwakeLevel()
a:updatePillIcon()
end
function guideProcess(a,b)
a._guideDto=b
local function c()
Logger.showInfo("guideDto.subFlag == 18--next")
g.guideManager:nextStep(a._guideDto)
end
local d=nil
if b.subFlag==2 then
d=a.panel_hero
elseif b.subFlag==4 then
local e=a.heroInfo
if e.evolve_level and e.evolve_level>0 then
g.guideManager:jump(a._guideDto)
return
end
d=a.panel_hero
elseif b.subFlag==3 then
d=a.panel_union
sendNotification(g.noteConst_TM.HERO_SELECT_HERO_BY_INDEX,{index=3})
elseif b.subFlag==5 or b.subFlag==6 then
local f=1;
Logger.showInfo("g.mainData_TM.heroFormationData:isFormationHaveArm()--%s",g.mainData_TM.heroFormationData:isFormationHaveArm())
if g.mainData_TM.heroFormationData:isFormationHaveArm()==true and b.subFlag==5 then
g.guideManager:jump(a._guideDto)
return
end
Logger.showInfo("#(g.mainData_TM.bagData:getEquipsByType(index) ) --%s",#(g.mainData_TM.bagData:getEquipsByType(f)))
if#(g.mainData_TM.bagData:getEquipsByType(f))==0 and b.subFlag==5 then
g.guideManager:jump(a._guideDto)
return
end
if g.mainData_TM.heroFormationData:getArmInfo(1):getArm(1)==nil and b.subFlag==6 then
Logger.showInfo("位置上没装备")
g.guideManager:jump(a._guideDto)
return
end
g.guideManager:checkSave(a._guideDto)
sendNotification(g.noteConst_TM.HERO_SELECT_HERO_BY_INDEX,{index=2})
a.armSlotGroup:regNextStep(c)
d=a.armSlotGroup:getSlot(2):getUI()
elseif b.subFlag==18 then
a.is_show_panel_spirit=false
Logger.showInfo("guideDto.subFlag == 18--")
a:onButtonSpirit()
a.spiritSlotGroup:regNextStep(c)
d=a.armSlotGroup:getSlot(1):getUI()
else
return
end
local h,i=d:getPosition()
local j=d:getSize()
local k=d:getParent():convertToWorldSpace(ccp(h+j.width/2,i+j.height/2))
if b.subFlag==2 then
k=d:getParent():convertToWorldSpace(ccp(h+j.width/2,i+j.height/4))
end
k=g.util:adapterPosition(k,false)
if b.isLock then
g.guideUIManager:lockScreen(k,j.width/2,j.height/2)
if b.isBlackBg then
g.guideUIManager:setBlack(k,j.width/2,j.height/2)
end
end
g.guideUIManager:showGuideFrame(k,j.width/2,j.height/2)
end end)
_R("game/game_TM/modules_TM/heroFormation/FormationDetailViewTrainPanel",function(...) module(...,_SU"BasePanel",_PS)
HeroProxy=_RT"hero.HeroProxy"
_B(_M,"ctor",4728)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroFormation_hero3_train_cell")
a:addWidget(a.panel)
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.button_starsoul=a.panel:getUIByName("Button_starSoul")
a.button_herobreach=a.panel:getUIByName("Button_herobreach")
a.image_breachRed=a.panel:getUIByName("Image_breachRed")
a.button_awake=a.panel:getUIByName("Button_awake")
a.image_awakeRed=a.panel:getUIByName("Image_awakeRed")
a.button_pill=a.panel:getUIByName("Button_pill")
a.image_pillRed=a.panel:getUIByName("Image_pillRed")
a.pos_x_list={}
a.pos_x_list[4]=a.button_starsoul:getPositionX()
a.pos_x_list[1]=a.button_herobreach:getPositionX()
a.pos_x_list[2]=a.button_awake:getPositionX()
a.pos_x_list[3]=a.button_pill:getPositionX()
a.button_index=0
a:updateButtonStarsoul()
a:updateButtonBreach()
a:updateButtonAwake()
a:updateButtonPill()
end
_B(_M,"updateButtonPos",2981)
function updateButtonStarsoul(a)a.button_starsoul:setVisible(false)end
_B(_M,"updateButtonBreach",6749)
function updateButtonPill(a)a.button_pill:setVisible(false)end
_BT(_M,"updateButtonAwake",7138)
_B(_M,"createEventTable",5898,"createTabSound",3837)
_BT(_M,"onButtonStarSoul",1176,"onButtonHerobreach",4628,"onButtonAwake",4081,"onButtonPill",2546)
_B(_M,"close",961)
_BT(_M,"getName",402) end)
_R("game/game_TM/modules_TM/heroFormation/FormationDetailViewUIEffectUtil",function(...) module(...,seeall("lib.Class"),_PS)
UIEffectUtil=_RU"UIEffectUtil"
isReady=nil
jsonUI=nil
function regUI(a,b)a.jsonUI=b a:initLayout()end
function initLayout(a)
for b=1,8 do
a[string.format("image_slot%s",b)]=a.jsonUI:getUIByName(string.format("Image_slot%s",b))
a[string.format("image_slot_red%s",b)]=a.jsonUI:getUIByName(string.format("Image_slot_red%s",b))
end
for c=5,6 do
a[string.format("image_frame%s",c)]=a.jsonUI:getUIByName(string.format("Image_frame%s",c))
end
a["panel_title"]=a.jsonUI:getUIByName("Panel_title")
a["panel_bottom"]=a.jsonUI:getUIByName("Panel_bottom")
a["image_bgRight"]=a.jsonUI:getUIByName("ListView_right_attrs")
a["panel_touch"]=a.jsonUI:getUIByName("Panel_touch")
end
function play(a)
UIEffectUtil:playMoveToThenBack(a["image_slot1"],31,38,-97,0,6,-20,0)
UIEffectUtil:playMoveToThenBack(a["image_slot2"],31,38,97,0,6,20,0)
UIEffectUtil:playMoveToThenBack(a["image_slot3"],36,43,-97,0,6,-20,0)
UIEffectUtil:playMoveToThenBack(a["image_slot4"],36,43,97,0,6,20,0)
UIEffectUtil:playMoveToThenBack(a["image_slot5"],41,48,-97,0,6,-20,0)
UIEffectUtil:playMoveToThenBack(a["image_frame5"],41,48,-97,0,6,-20,0)
UIEffectUtil:playMoveToThenBack(a["image_slot6"],41,48,97,0,6,20,0)
UIEffectUtil:playMoveToThenBack(a["image_frame6"],41,48,97,0,6,20,0)
UIEffectUtil:playFadeInAndMoveTo(a["panel_title"],21,28,0,230)
UIEffectUtil:playMoveToThenBack(a["panel_bottom"],41,48,0,-117,3,0,-20)
local b,c=a["image_bgRight"]:getPosition()
a["image_bgRight"]:setPosition(ccp(b+280,c))
UIEffectUtil:playMoveTo(a["image_bgRight"],21,28,ccp(b,c))
UIEffectUtil:playFadeIn(a["panel_touch"],11,16)
end end)
_R("game/game_TM/modules_TM/heroFormation/FormationScene",function()return function(...)
module(...,seeall("game.modules.heroFormation.FormationScene"),package.seeall)FormationDetailView=require("game.game_TM.modules_TM.heroFormation.FormationDetailView")
HeroUnionView=require("game.game_TM.modules_TM.heroUnion.HeroUnionView")FormationProxy=require("game.game_TM.modules_TM.formation.FormationProxy")
FormationSlotItem=require("game.game_TM.modules_TM.heroFormation.component.FormationSlotItem")
FormationView=require("game.game_TM.modules_TM.formation.FormationView")ResourcesUI=require("game.game_TM.modules_TM.uiModule.ResourcesFreeCombineUI")
function regNote(self)regNotification(g.noteConst_TM.FORMATION_HERO_ON,self.sendHeroOn,self)
regNotification(g.noteConst_TM.FORMATION_HERO_ON_OK,self.onHeroOnOK,self)regNotification(g.noteConst_TM.FORMATION_GODANIMAL_CHG_OK,self.updateFormationGodAnimal,self)
regNotification(g.noteConst_TM.FORMATION_COUNSELLOR_CHG_OK,self.refreshCounsellorRedPDelay,self)
regNotification(g.noteConst_TM.COUNSELLOR_PANEL_CLOSE,self.refreshCounsellorRedP,self)regNotification(g.noteConst_TM.HERO_DETAIL_CLOSE,self.onHeroDetailClose,self)
regNotification(g.noteConst_TM.ARM_ATTR_CHANGE,self.onHeroDetailClose,self)regNotification(g.noteConst_TM.HERO_PILL_CLOSE,self.onUpdatePillIcon,self)
regNotification(g.noteConst_TM.HERO_SELECT_HERO_BY_INDEX,self.onHeroSelectByIndex,self)regNotification(g.noteConst_TM.NOTE_FC_AND_ATTR_ADD,self.onFcAndAttrAdd,self)
regNotification(g.noteConst_TM.ARM_EXT_MAIN_PANEL_CLOSE,self.onHeroDetailClose,self)regNotification(g.noteConst_TM.NOTE_FASHION_CHANGE,self.onFashionChange,self)
regNotification(g.noteConst_TM.NOTE_FASHION_STRENGTH_OK,self.onFashionStrengthOk,self)regNotification(g.noteConst_TM.HERO_UPGRADE_PANEL_CLOSE,self.onHeroDetailClose,self)
regNotification(g.noteConst_TM.HERO_AWAKE_PANEL_CLOSE,self.onHeroAwakeClose,self)regNotification(g.noteConst_TM.NOTE_HEROSKIN_UP_SECCESS,self.onSkinStrengthOk,self)
regNotification(g.noteConst_TM.NOTE_HEROSKIN_SET_SKIN,self.onSkinStrengthOk,self)regNotification(g.noteConst_TM.NOTE_HEROSKIN_REBORN_SECCESS,self.onSkinStrengthOk,self)
end function removeNote(self)removeNotification(g.noteConst_TM.FORMATION_HERO_ON,self)removeNotification(g.noteConst_TM.FORMATION_HERO_ON_OK,self)
removeNotification(g.noteConst_TM.FORMATION_GODANIMAL_CHG_OK,self)removeNotification(g.noteConst_TM.FORMATION_COUNSELLOR_CHG_OK,self)
removeNotification(g.noteConst_TM.COUNSELLOR_PANEL_CLOSE,self)removeNotification(g.noteConst_TM.HERO_DETAIL_CLOSE,self)
removeNotification(g.noteConst_TM.ARM_ATTR_CHANGE,self)removeNotification(g.noteConst_TM.HERO_PILL_CLOSE,self)
removeNotification(g.noteConst_TM.HERO_SELECT_HERO_BY_INDEX,self)removeNotification(g.noteConst_TM.NOTE_FC_AND_ATTR_ADD,self)
removeNotification(g.noteConst_TM.ARM_EXT_MAIN_PANEL_CLOSE,self)removeNotification(g.noteConst_TM.NOTE_FASHION_CHANGE,self)
removeNotification(g.noteConst_TM.NOTE_FASHION_STRENGTH_OK,self)removeNotification(g.noteConst_TM.HERO_UPGRADE_PANEL_CLOSE,self)
removeNotification(g.noteConst_TM.HERO_AWAKE_PANEL_CLOSE,self)removeNotification(g.noteConst_TM.NOTE_HEROSKIN_UP_SECCESS,self)
removeNotification(g.noteConst_TM.NOTE_HEROSKIN_SET_SKIN,self)removeNotification(g.noteConst_TM.NOTE_HEROSKIN_REBORN_SECCESS,self)
end function initLayout(self)local cell=self:_creatFormationSlotItem()self.ui_effect_flag=true self.detailView=self:_creatFormationDetailView()
self._resourcesUI=ResourcesUI:new()self.broadcastView=BroadcastView:new({scene=g.sceneNameConst_TM.formationScene})
self._scene=g.baseJsonUI:new("UI_heroFormation_main")self:addWidget(self._scene)self._scene:addEvent(self:createEventTable())
self._scene:addTouchBeginSoundMap(self:createTabSound())self.button_back=self._scene:getUIByName("Button_exit")
self.image_bg=self._scene:getUIByName("Image_heroFormation_l2")self.listView=self._scene:getUIByName("ListView_hero")
self.formationSlotItem=cell cell.onTouchPosition=function(index)if self._resourcesUI then self._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER,})end self:setIndex(index)end
cell.onTouchUnion=function()if self._resourcesUI then self._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER})end self:showUnionView()self.formationSlotItem:setSelect(7)end
cell.onTouchBuddy=function()local require_level=g.databaseManager_TM.currentConfigReader:getBuddyLevelLimit()
if g.mainData_TM.userdata.level>=require_level then self:showBuddyView()self.formationSlotItem:setSelect(8)
if self._resourcesUI then self._resourcesUI:regInfo({{g.priceTypeConst.ITEM,19010},g.priceTypeConst.FC,g.priceTypeConst.COPPER})
end else g.alertSuspend:showAlert(string.format(lang("translate_1026"),require_level))end end cell.onTouchGodAnimal=function()
if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_102,true)then self:showGodAnimalView()
self.formationSlotItem:setSelect(9)if self._resourcesUI then self._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER})
end end end cell.onTouchCounsellor=function()if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_204,true)then
self:showCounsellorView()self.formationSlotItem:setSelect(10)if self._resourcesUI then self._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER})
end end end self.listView:pushBackCustomItem(cell)if self.detailView and self.detailView.ui then self:addWidget(self.detailView.ui)
end self:showDetailView()if self._resourcesUI then self:addChild(self._resourcesUI)self._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER})
else self:addResourceUI()end self:partnerShowUiPoint()self:refreshGodAnimalRedP()self:refreshCounsellorRedP()
self.playSkillMap={}self.broadcastView=self.broadcastView or BroadcastView:new({scene=g.sceneNameConst_TM.formationScene})
self.broadcastView:setPosition(ccp(218,475))self:addWidget(self.broadcastView)UIEffectUtil:playFadeIn(self["image_bg"],1,6)
if self["button_back"]then self["button_back"]:setVisible(true)end UIEffectUtil:playFadeInAndMoveTo(self.formationSlotItem.panel,21,28,-164,0)
if(self._resourcesUI)then UIEffectUtil:playFadeInAndMoveTo(self._resourcesUI._container,21,28,0,210)end
end function addResourceUI(self)self._resourcesUI=ResourcesUI:new()self:addChild(self._resourcesUI)self._resourcesUI:regInfo({g.priceTypeConst.FC,g.priceTypeConst.COPPER})
end function showDetailView(self)self:hideUnionView()self:hideBuddyView()self:hideGodAnimalView()self:hideCounsellorView()
self:clearFormationView()self:updateBg(bg2_path)if(self.detailView==nil)then self.detailView=self:_creatFormationDetailView()
self.ui_effect_flag=true self:addWidget(self.detailView.ui)else self.detailView.ui:setVisible(true)end
end function showUnionView(self)self.currentPosition=nil self:hideDetailView()self:hideBuddyView()self:hideGodAnimalView()
self:hideCounsellorView()self:clearFormationView()self:updateBg(bg2_path)if(self.unionView==nil)then self.unionView=self:_creatHeroUnionView()
self.unionView.formationScene=self self:addWidget(self.unionView.ui)elseif(self.unionView.ui:isVisible()==false)then
self.unionView:update()self.unionView.ui:setVisible(true)end end
function showBuddyView(self)self.currentPosition=nil self:hideDetailView()self:hideUnionView()self:hideGodAnimalView()
self:hideCounsellorView()self:clearFormationView()self:updateBg(bg2_path)if(self.buddyView==nil)then self.buddyView=self:_creatHeroBuddyView()
self.buddyView.formationScene=self self:addWidget(self.buddyView.ui)elseif(self.buddyView.ui:isVisible()==false)then
self.buddyView:update()self.buddyView.ui:setVisible(true)end end
function showGodAnimalView(self)self.currentPosition=nil self:hideDetailView()self:hideUnionView()self:hideBuddyView()
self:hideCounsellorView()self:clearFormationView()self:updateBg(bg2_path)if(self.godAnimalView==nil)then
self.godAnimalView=self:_creatGodAnimalView()self.godAnimalView.formationScene=self self:addWidget(self.godAnimalView.ui)
elseif(self.godAnimalView.ui:isVisible()==false)then self.godAnimalView:update()self.godAnimalView.ui:setVisible(true)
end self.godAnimalView:playChooseSound()end
function showCounsellorView(self)self.currentPosition=nil self:hideGodAnimalView()self:hideDetailView()
self:hideUnionView()self:hideBuddyView()self:clearFormationView()self:updateBg(bg2_path)if(self.counsellorView==nil)then
self.counsellorView=self:_creatCounsellorView()self.counsellorView.formationScene=self self:addWidget(self.counsellorView.ui)
elseif(self.counsellorView.ui:isVisible()==false)then self.counsellorView:update()self.counsellorView.ui:setVisible(true)
end self.counsellorView:playChooseSound()end
function clear(self)g.fcChangeMotionItem_TM:remove()g.tipsManager:removeAttributeChangeTips()g.guideManager:unregister(self)
self:removeRes()g.assetManager:removeSpriteFrame("jsonUI/uiSourcePkg/heroFormation")self.currentPosition=nil
self:clearResourcesUI()self:removeNote()self:clearDetailView()self:clearUnionView()self:clearFormationView()
self:clearFormationSlotItem()self:clearBuddyView()self:clearGodAnimalView()self:clearCounsellorView()if(self.broadcastView)then
self.broadcastView:dispose()end end
end end,true)
_R("game/game_TM/modules_TM/heroFormation/FormationTipUtil",function(...) module(...,seeall("lib.Class"),_PS)
AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"
function showFcTip(a)g.mainData_TM.userdata:updateFc()g.fcChangeMotionItem_TM:show()end
function showLastFcTip(a)g.fcChangeMotionItem_TM:show()end
function showAttrChange(a,b,c)
local d=AttrCalculateUtil:getShowAttrMap(c)
local e=AttrCalculateUtil:getAttrMapDis(b,d,c:getShowBaseAttr())
for f,h in ipairs(e)do
local i=""
local j=nil
if(h[2]>0)then
i="%s +%s"
else
i="%s %s"
j=ccc3(0xdc,0x37,0x37)
end
local k=string.format(i,g.databaseManager.affixReader:getAffixNameById(h[1]),g.databaseManager.affixReader:getShowValue(h[1],h[2]))
g.tipsManager:showTextTips(k,nil,nil,j)
end
end
function getHeroAttrChange(a,b,c)
local d=AttrCalculateUtil:getShowAttrMap(c)
local e=AttrCalculateUtil:getAttrMapDis(b,d,{1,4,5,9,32,33,55,56,94,95,96,97,2,3})
return e
end end)
_R("game/game_TM/modules_TM/heroFormation/FormationUtil",function(...) module(...,seeall("lib.Class"),_PS)
HeroConst=_RC"HeroConst"
ArmUtil=_RT"arm.ArmUtil"
HeroProxy=_RT"hero.HeroProxy"
ArmProxy=_RT"arm.ArmProxy"
ArmConst=_RC"ArmConst"
SpiritUtil=_RM"heroSpirit.SpiritUtil"
BrochureUtil=_RM"brochure.BrochureUtil"
BingFuUtil=_RM"bingfu.BingFuUtil"
PetProxy=_RM"pet.PetProxy"
ArmRedProxy=_RT"armRed.ArmRedProxy"
GodArmProxy=_RT"godArm.GodArmProxy"
ArmEvolveProxy=_RT"armEvolve.ArmEvolveProxy"
_BT(_M,"isHaveBetterArm",8011,"getEquipsByType",6031,"getPositionRpState",7536,"getPositionRpStateByPos",7320)
_B(_M,"getPositionArmRpState",6535)
_BT(_M,"_getPositionHaveHeroToFit",6406,"isFormationHaveArmToFit",6441)
_B(_M,"_getPositionHaveArmToFit",5587,"_compareOldArmWithNewArms",5529)
_BT(_M,"getToFitArms",6626)
_B(_M,"isHeroCanProgress",5424,"isHeroCanLevelUp",4881,"isArmCanProgress",7624)
_BT(_M,"isArmCanToRed",7886)
function getHeroSkinState(a,b)
if not b or not g.mainData_TM or not g.mainData_TM.heroSkinData or not g.mainData_TM.heroSkinData:isOpen()then
return false
end
local c=b.formationPos and g.mainData_TM.heroFormationData:getSkinInfo(b.formationPos)or nil
if c and c.id and c.id>0 and c:getItem()and c:getItem():isSkinCanLevelUp()then
return true
end
local d=g.mainData_TM.heroSkinData:getSkinsNew()or{}
for e,f in ipairs((b.record and b.record.heroSkin_dress_id)or{})do
if d[f]then
return true
end
end
return false
end
function getFashionState(a,b)
if(b==1)then
if(g.mainData_TM.userdata.dress_id==1)then
local c=0
for d,e in pairs(g.mainData_TM.userdata.dress_info)do
c=c+1
end
if(c>1)then return true end
end
end
return false
end
_BT(_M,"getToFitBrochure",6976)
_BT(_M,"getToFitBingFu",6223,"getToFitBingShu",6224)
_BT(_M,"getToFitPloy",6226)
_BT(_M,"getToFitJobSkill",6225)
function getToFitSpirits(a,b,c)
local d={}
local e={}
local f=g.mainData_TM.heroFormationData:getSpiritInfo(b)
local h=g.mainData_TM.userdata.slot2Spirit
local i=h[c]
local j=f:getItem(c)
g.util.dump(f,"getToFitSpiritsgetToFitSpiritsgetToFitSpirits")
local k=nil
if(j)then
k=j["type"]
end
for l,m in pairs(g.mainData_TM.bagData.bagSpiritMap)do
if(m["dbItem"]["if_exp"]~=1)then
if(i[m["affix_type"]])then
if(f:isHaveType(m["dbItem"]["type"])==false)then
table.insert(d,m)
elseif(m["type"]==k)then
table.insert(d,m)
end
end
end
end
local n=g.mainData_TM.heroFormationData:getAllSpirits()
for o,p in pairs(n)do
if(p["formationPos"]~=b)then
if(i[p["affix_type"]])then
if(f:isHaveType(p["dbItem"]["type"])==false)then
table.insert(e,p)
elseif(p["type"]==k)then
table.insert(e,p)
end
end
end
end
return d,e
end
_BT(_M,"getToFitYanWu",6632)
_B(_M,"isHaveBetterYanWu",517)
_BT(_M,"getToFitSoulStone",6586,"getToFitSoulJade",6585,"isHaveBetterSoulStone",7095)
_B(_M,"_compareOldSoulStoneWithNewBrochures",3767)
_BT(_M,"isHaveBetterSoulJade",7094)
_B(_M,"_compareOldSoulJadeWithNewBrochures",3766)
_BT(_M,"isHaveBetterSpirit",8033)
_B(_M,"_compareOldSpiritWithNewSpirits",3765)
_BT(_M,"getPositionSpiritRpState",4559,"isFormationHaveSpiritToFit",5383,"_getPositionHaveSpiritToFit",5520)
_B(_M,"isSpiritCanProgress",2866)
_BT(_M,"_getPositionHaveSpiritToProgress",5908,"isCanOpenUnionByIndex",6126,"isCanOpenUnion",6522,"isHaveBetterBrochure",7093)
_B(_M,"_compareOldBrochureWithNewBrochures",3764)
function isHaveBetterBingFu(a,b)
local c={}
local d=g.mainData_TM.heroFormationData:getBingFuInfo(b)
local e=d:getItem()
for f,h in pairs(g.mainData.bingFuData.bingFuMap)do
if(h.isActivate and(not h.formationPos))then
table.insert(c,h)
end
end
if(e==nil)then
return#c>0
else
if(#c>0)then
return a:_compareOldBingFuWithNewBingFus(e,c)
else
return false
end
end
end
function isHaveBetterBingShu(a,b)
local c={}
local d=g.mainData_TM.heroFormationData:getBingShuInfo(b)
local e=d:getItem()
for f,h in pairs(g.mainData.bingShuData.bingShuMap)do
if(h.isActivate and(not h.formationPos))then
table.insert(c,h)
end
end
if(e==nil)then
return#c>0
end
return false
end
function isHaveBetterJobSkill(a,b)
local c={}
local d=g.mainData_TM.heroFormationData:getJobSkillInfo(b)
local e=d:getItem()
for f,h in pairs(g.mainData.jobData.jobSkillMap)do
if(h.isActivate and(not h.formationPos))then
table.insert(c,h)
end
end
if(e==nil)then
return#c>0
end
return false
end
_B(_M,"_compareOldBingFuWithNewBingFus",3763,"isArmCanEvolve",5708) end)
_R("game/game_TM/modules_TM/heroFormation/HeroDetailPanel",function()return function(...)
module(...,seeall("game.modules.heroFormation.HeroDetailPanel"),package.seeall)HeroAttrUIAdapter=require("game.game_TM.modules_TM.heroFormation.component.attr.HeroAttrUIAdapter")
HeroLvUpUIAdapter=require("game.game_TM.modules_TM.heroFormation.component.HeroLvUpUIAdapter")
HeroProgressUIAdapter=require("game.game_TM.modules_TM.heroFormation.component.HeroProgressUIAdapter")
HeroStarUpUIAdapter=require("game.game_TM.modules_TM.heroFormation.component.HeroStarUpUIAdapter")
HeroGuideUIAdapter=require("game.game_TM.modules_TM.heroFormation.component.HeroGuideUIAdapter")
HeroEvaluateUIAdapter=require("game.game_TM.modules_TM.heroFormation.component.HeroEvaluateUIAdapter")
HeroWashUIAdapter=require("game.game_TM.modules_TM.heroFormation.component.HeroWashUIAdapter")ResourcesUI=require("game.game_TM.modules_TM.uiModule.ResourcesFreeCombineUI")
ArmSucessEffectUtil=require("game.game_TM.modules_TM.arm.ArmSucessEffectUtil")HeroProxy=require("game.game_TM.modules_TM.hero.HeroProxy")
FormationProxy=require("game.game_TM.modules_TM.formation.FormationProxy")FormationTipUtil=require("game.game_TM.modules_TM.heroFormation.FormationTipUtil")
AttrCalculateUtil=require("game.game_TM.modules_TM.heroFormation.AttrCalculateUtil")adapterMap={[PAGE_INFO]=HeroAttrUIAdapter,
[PAGE_LEVELUP]=HeroLvUpUIAdapter,[PAGE_PROGRESS]=HeroProgressUIAdapter,[PAGE_DENSITY]=HeroStarUpUIAdapter,
[PAGE_GUIDE]=HeroGuideUIAdapter,[PAGE_EVALUATE]=HeroEvaluateUIAdapter,[PAGE_WASH]=HeroWashUIAdapter,}
resourcesUIMap={[PAGE_INFO]={g.priceTypeConst.FC,g.priceTypeConst.COPPER},[PAGE_LEVELUP]={g.priceTypeConst.FC,g.priceTypeConst.COPPER},
[PAGE_PROGRESS]={g.priceTypeConst.COPPER,{g.priceTypeConst.ITEM,10010}},[PAGE_DENSITY]={g.priceTypeConst.COPPER,{g.priceTypeConst.ITEM,g.priceTypeConst.ITEM_STAR_ID}},
[PAGE_GUIDE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER},[PAGE_EVALUATE]={g.priceTypeConst.FC,g.priceTypeConst.COPPER},
[PAGE_WASH]={15,{g.priceTypeConst.ITEM,10030},{g.priceTypeConst.ITEM,19070}},}
function updateButtonJointSkill(self)self.button_jointSkill:setVisible(false)self.image_jointSkillRed:setVisible(false)
if not self.heroInfo then return end if self.currentAdapterPage==PAGE_WASH then return end local jointSkill_open=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_131)
if jointSkill_open and self.heroInfo.quality>=7 and self.heroInfo.record["jointskill_open"]then self.button_jointSkill:setVisible(false)
local jointSkillMgr=g.mainData and g.mainData.jointSkillData if jointSkillMgr then local jointSkillItem=jointSkillMgr:getJointSkillItem(self.heroInfo.htid)
if jointSkillItem then self.image_jointSkillRed:setVisible(false)end end end end
function updateButtonDarkGold(self)self.button_darkGold:setVisible(false)self.image_darkGoldRed:setVisible(false)
if not self.heroInfo then return end if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_139)then return end
if self.currentAdapterPage==PAGE_WASH then return end if self.heroInfo:isCanUpDarkGold()then self.button_darkGold:setVisible(true)
else self.button_darkGold:setVisible(false)end if self.heroInfo:isCanUpDarkGold()then local b=HeroProxy:ins():isCanUpDarkGold(self.heroInfo)
self.image_darkGoldRed:setVisible(b)end end
function updateButtonPurpleGold(self)self.button_purpleGold:setVisible(false)self.image_purpleGoldRed:setVisible(false)
if not self.heroInfo then return end if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_156)then return end
if self.currentAdapterPage==PAGE_WASH then return end if self.heroInfo:isCanUpPurpleGold()then self.button_purpleGold:setVisible(true)
else self.button_purpleGold:setVisible(false)end if self.heroInfo:isCanUpPurpleGold()then local b=HeroProxy:ins():isCanUpPurpleGold(self.heroInfo)
self.image_purpleGoldRed:setVisible(b)end end
function updateButtonColorGold(self)self.button_colorGold:setVisible(false)self.image_colorGoldRed:setVisible(false)
if not self.heroInfo then return end if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_187)then return end
if self.currentAdapterPage==PAGE_WASH then return end if self.heroInfo:isCanUpColorGold()then self.button_colorGold:setVisible(true)
else self.button_colorGold:setVisible(false)end if self.heroInfo:isCanUpColorGold()then local b=HeroProxy:ins():isCanToColorGold(self.heroInfo)or HeroProxy:ins():isColorGoldGiftRedPoint(self.heroInfo)
self.image_colorGoldRed:setVisible(b)end end
function updateButtonTrayGold(self)self.button_trayGold:setVisible(false)self.image_trayGoldRed:setVisible(false)
if not self.heroInfo then return end if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_217)then return end
if self.currentAdapterPage==PAGE_WASH then return end if self.heroInfo:isCanUpTrayGold()then self.button_trayGold:setVisible(true)
else self.button_trayGold:setVisible(false)end if self.heroInfo:isCanUpTrayGold()then local b=HeroProxy:ins():isCanToTrayGold(self.heroInfo)or HeroProxy:ins():isTrayGoldGiftRedPoint(self.heroInfo)
self.image_trayGoldRed:setVisible(b)end end
function updateButtonGildGold(self)self.button_gildGold:setVisible(false)self.image_gildGoldRed:setVisible(false)
if not self.heroInfo then return end if not g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_245)then return end
if self.currentAdapterPage==PAGE_WASH then return end if self.heroInfo:isCanUpGildGold()then self.button_gildGold:setVisible(true)
else self.button_gildGold:setVisible(false)end if self.heroInfo:isCanUpGildGold()then local b=HeroProxy:ins():isCanToGildGold(self.heroInfo)or HeroProxy:ins():isGildGoldGiftRedPoint(self.heroInfo)
self.image_gildGoldRed:setVisible(b)end end
function setHid(self,hid)local heroInfo=self:_getHeroInfo(hid)if(heroInfo==nil)then return end self.heroInfo=self:_getHeroInfo(hid)
self:updateSomeButtons()self:updateButtonDarkGold()self:updateButtonPurpleGold()self:updateButtonColorGold()
self:updateButtonBreach()if(self.type==TYPE_DEFAULT)then self.button_change:setVisible(false)self.button_takeOff:setVisible(false)
else if(self.heroInfo["isProtagonist"])then self.button_change:setVisible(false)self.button_takeOff:setVisible(false)
else self.button_change:setVisible(true)self.button_takeOff:setVisible(true)end end self.label_name:setText(self.heroInfo:getNameWitheEvolveLevel())
self.label_ziZhi:setText(self.heroInfo["record"]["qualification"])self.label_level:setText(self.heroInfo["level"])
local r,g,b=g.qualityColourConst.getColourByQualityId(self.heroInfo:getQuality())self.label_name:setColor(ccc3(r,g,b))
self:addHeroView()self:setCareerIcon()self:setCountryIcon()self:setRedPoint()self:setFc()self.button_evaluate:setVisible(false)
end function updateSomeButtons(self)if self.currentAdapterPage==PAGE_WASH then self.button_awake:setVisible(false)
self.button_gold:setVisible(false)self.button_pill:setVisible(false)self.button_dress:setVisible(false)
self.button_story_dress:setVisible(false)else if(g.mainData_TM.userdata:isOpenHeroAwake()and self.heroInfo["record"]["hero_awake_open"]==1)then
self.button_awake:setVisible(true)else self.button_awake:setVisible(false)end if self.heroInfo:isCanUpGold()then
self.button_gold:setVisible(true)else self.button_gold:setVisible(false)end if self.heroInfo:isCanUpPill()then
self.button_pill:setVisible(true)else self.button_pill:setVisible(false)end self.button_story_dress:setVisible(self.heroInfo["record"]["heroStory_dress_open"]==1)
local is_show_button_dress=false self.button_dress:setVisible(is_show_button_dress)local is_dress_red=false
for _,id in ipairs(self.heroInfo["record"]["dress_id"])do is_dress_red=is_dress_red or g.mainData_TM.heroDressData.dress_new[id]
end self.image_dressRed:setVisible(is_dress_red)end end
function setTabBtnListVisible(self)self.tabButtons:resetBtnVisible()local is_hide_evaluate=true local indexMap={}
indexMap[PAGE_DENSITY]=true indexMap[PAGE_WASH]=true if(self.is_show_only_page_info)then indexMap[PAGE_LEVELUP]=true
indexMap[PAGE_DENSITY]=true indexMap[PAGE_PROGRESS]=true indexMap[PAGE_GUIDE]=true indexMap[PAGE_WASH]=true
is_hide_evaluate=true else if(self.heroInfo["isProtagonist"])then indexMap[PAGE_LEVELUP]=true indexMap[PAGE_GUIDE]=true
end local hero_star_open=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_29)if(not hero_star_open or self.heroInfo["record"]["hero_destiny_ids"]==nil)then
indexMap[PAGE_DENSITY]=true end if(self.heroInfo:isCanProgress()==false)then indexMap[PAGE_PROGRESS]=true
end if(self.heroInfo["isProtagonist"]or self.heroInfo["quality"]<5)then is_hide_evaluate=true end if(HeroProxy:ins():checkOpenWash(self.heroInfo)==false)then
indexMap[PAGE_WASH]=true end end if(next(indexMap))then self.tabButtons:setBtnVisible(indexMap)end self.button_evaluate:setVisible(not is_hide_evaluate)
end function setRedPoint(self)self.image_level_redpoint:setVisible(false)self.image_jinjie_redpoint:setVisible(false)
self.image_star_redpoint:setVisible(false)if(self.heroInfo["isProtagonist"]==false)then local b=HeroProxy:ins():isHeroCanLevelUp(self.heroInfo)
self.image_level_redpoint:setVisible(b)end if(self.heroInfo:isCanProgress())then local b=HeroProxy:ins():isHeroCanProgress(self.heroInfo)
self.image_jinjie_redpoint:setVisible(b)end local hero_star_open=g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_29)
if(hero_star_open and self.heroInfo["record"]["hero_destiny_ids"])then local can_up_star=HeroProxy:ins():isHeroCanUpStar(self.heroInfo)
self.image_star_redpoint:setVisible(can_up_star)end self.image_awakeRed:setVisible(false)if(g.mainData_TM.userdata:isOpenHeroAwake()and self.heroInfo["record"]["hero_awake_open"]==1)then
local b=HeroProxy:ins():isCanAwake(self.heroInfo)self.image_awakeRed:setVisible(b)end self.image_goldRed:setVisible(false)
if self.heroInfo:isCanUpGold()then local b=HeroProxy:ins():isCanUpGold(self.heroInfo)self.image_goldRed:setVisible(b)
end self.image_pillRed:setVisible(false)if self.heroInfo:isCanUpPill()then local b=HeroPillProxy:ins():checkRedPoint(self.heroInfo)
self.image_pillRed:setVisible(b)end self:updateButtonBreach()self:updateButtonDarkGold()self:updateButtonPurpleGold()
self:updateButtonColorGold()end
function initLayout(self)self.panel=g.baseJsonUI:new("UI_timeMachine_heroDetail_main")self:addWidget(self.panel)
self.panel:addEvent(self:createEventTable())self.panel:addTouchBeginSoundMap(self:createTabSound())self.label_name=self.panel:getUIByName("Label_name")
self.label_ziZhi=self.panel:getUIByName("Label_ziZhiValue")self.label_level=self.panel:getUIByName("Label_levelValue")
self.button_change=self.panel:getUIByName("Button_change")self.button_takeOff=self.panel:getUIByName("Button_takeOff")
self.panel_hero=self.panel:getUIByName("Panel_hero")self.panel_career=self.panel:getUIByName("Panel_career")
self.button_back=self.panel:getUIByName("Button_back")self.button_hero=self.panel:getUIByName("Button_hero")
self.button_left=self.panel:getUIByName("Button_left")self.button_right=self.panel:getUIByName("Button_right")
self.image_level_redpoint=self.panel:getUIByName("Image_level_redpoint")self.image_jinjie_redpoint=self.panel:getUIByName("Image_jinjie_redpoint")
self.image_star_redpoint=self.panel:getUIByName("Image_jiangxing_redpoint")self.img_star_gift=self.panel:getUIByName("Image_bg_star")
self.label_star_gift_level=self.panel:getUIByName("Label_star_level")self.label_star_gift_des=self.panel:getUIByName("Label_star_attr")
self.image_bg=self.panel:getUIByName("Image_bg")self.image_country=self.panel:getUIByName("Image_country")
self.image_career=self.panel:getUIByName("Image_career")self.image_zhanli=self.panel:getUIByName("Image_zhanli")
self.panel_zhanli=self.panel:getUIByName("Panel_zhanli")self.image_num_fc=g.baseNumberImage:new(g.numberImageConst.BATTLE_TYPE,0)
self.panel_zhanli:addChild(self.image_num_fc)self.button_evaluate=self.panel:getUIByName("Button_evaluate")
self.button_evaluate:setVisible(false)self.button_awake=self.panel:getUIByName("Button_awake")self.button_awake:setVisible(false)
self.image_awakeRed=self.panel:getUIByName("Image_awakeRed")self.button_dress=self.panel:getUIByName("Button_dress")
self.button_dress:setVisible(false)self.image_dressRed=self.panel:getUIByName("Image_dressRed")self.button_story_dress=self.panel:getUIByName("Button_storyDress")
self.button_story_dress:setVisible(false)self.image_story_dress_red=self.panel:getUIByName("Image_storyDressRed")
self.image_story_dress_red:setVisible(false)self.button_gold=self.panel:getUIByName("Button_gold")self.button_gold:setVisible(false)
self.button_darkGold=self.panel:getUIByName("Button_darkGold")self.button_darkGold:setVisible(false)self.button_purpleGold=self.panel:getUIByName("Button_purpleGold")
self.button_purpleGold:setVisible(false)self.button_colorGold=self.panel:getUIByName("Button_colorGold")
self.button_colorGold:setVisible(false)self.button_trayGold=self.panel:getUIByName("Button_trayGold")self.button_trayGold:setVisible(false)
self.button_gildGold=self.panel:getUIByName("Button_gilding")self.button_gildGold:setVisible(false)self.image_goldRed=self.panel:getUIByName("Image_goldRed")
self.image_goldRed:setVisible(false)self.image_darkGoldRed=self.panel:getUIByName("Image_darkGoldRed")
self.image_darkGoldRed:setVisible(false)self.image_purpleGoldRed=self.panel:getUIByName("Image_purpleGoldRed")
self.image_purpleGoldRed:setVisible(false)self.image_colorGoldRed=self.panel:getUIByName("Image_colorGoldRed")
self.image_colorGoldRed:setVisible(false)self.image_trayGoldRed=self.panel:getUIByName("Image_trayGoldRed")
self.image_trayGoldRed:setVisible(false)self.image_gildGoldRed=self.panel:getUIByName("Image_gildingRed")
self.image_gildGoldRed:setVisible(false)self.button_herobreach=self.panel:getUIByName("Button_herobreach")
self.button_herobreach:setVisible(false)self.image_breachRed=self.panel:getUIByName("Image_breachRed")
self.image_breachRed:setVisible(false)self.button_pill=self.panel:getUIByName("Button_pill")self.button_pill:setVisible(false)
self.image_pillRed=self.panel:getUIByName("Image_pillRed")self.image_pillRed:setVisible(false)self.button_jointSkill=self.panel:getUIByName("Button_jointskill")
self.button_jointSkill:setVisible(false)self.image_jointSkillRed=self.panel:getUIByName("Image_jointskillRed")
self.image_jointSkillRed:setVisible(false)if(self.bg_path)then self.image_bg:loadTexture(self.bg_path)end
if(self.queue==nil)then self.button_left:setVisible(false)self.button_right:setVisible(false)end if(self.type==TYPE_DEFAULT)then
end self:setStroke()self._effect_util=ArmSucessEffectUtil:new()self._effect_util:regPanel(self.panel)end
function createEventTable(self)local t={}t["Button_back"]=function()local shouldGoMain=(self.guideToMainScene==true)
g.guideManager:nextStep(self._guideDto);self:close()if shouldGoMain then g.moduleManager.open("game.game_TM.modules_TM.main.MainScene")
end end t["Button_change"]=function()self:onButtonChange()end t["Button_takeOff"]=function()self:onButtonTakeOff()end
t["Button_left"]=function()self:onTouchLeft()end t["Button_right"]=function()self:onTouchRight()end t["Button_hero"]=function()self:onButtonHero()end
t["Button_awake"]=function()self:onButtonAwake()end t["Button_dress"]=function()self:onButtonDress()end t["Button_storyDress"]=function()self:onButtonStoryDress()end
t["Button_gold"]=function()self:onButtonGold()end t["Button_darkGold"]=function()self:onButtonDarkGold()end
t["Button_purpleGold"]=function()self:onButtonPurpleGold()end t["Button_colorGold"]=function()self:onButtonColorGold()end
t["Button_trayGold"]=function()self:onButtonTrayGold()end t["Button_gilding"]=function()self:onButtonGildGold()end
t["Button_pill"]=function()self:onButtonPill()end t["Button_jointskill"]=function()self:onButtonJointSkill()end
t["Button_herobreach"]=function()self:onButtonBreach()end return t end
function createTabSound(self)local tab={}tab["Button_back"]=g.soundConst.SOUND_UI_NORMAL_BACK tab["Button_change"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_takeOff"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_left"]=72 tab["Button_right"]=72 tab["Button_awake"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_dress"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_storyDress"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_gold"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_darkGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_purpleGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_colorGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_trayGold"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_gilding"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_pill"]=g.soundConst.SOUND_UI_NORMAL_CLICK tab["Button_jointskill"]=g.soundConst.SOUND_UI_NORMAL_CLICK
tab["Button_herobreach"]=2 return tab end
function _tabBtnsHandler(self,page)self:showUIAdapter(page)self:addResourceUI(page)self:updateSomeButtons()
self:updateButtonBreach()self:updateButtonJointSkill()self:updateButtonDarkGold()self:updateButtonPurpleGold()
self:updateButtonColorGold()self:updateButtonTrayGold()self:updateButtonGildGold()end
end end,true)
_R("game/game_TM/modules_TM/heroFormation/MoraleCalculateData",function(...) module(...,seeall("lib.Class"),_PS)_morale=nil _dirty=nil _ins=nil
_B(_M,"ins",951,"setRedDirty",794) _BT(_M,"ctor",7315)
function setDirty(a)a._dirty=true end
function refreshData(a)
local b
if a._shouldShowRed then
b=#a.giftTb
lastPurpleGoldGiftNum=#a.purpleGoldGiftTb
end
a.giftTb={}
a.purpleGoldGiftTb={}
a.giftAttrMap={}
local c=0
local d=0
local e=g.mainData_TM.heroFormationData
for f,h in pairs(e.position)do
local i=e:getHeroInfo(f)
if(i)then
c=c+i:getMorale()
d=d+i:getPurpleGoldMorale()
end
end
local j=e:getAllArms()
for k,l in ipairs(j)do
c=c+l:getMorale()
d=d+l:getPurpleGoldMorale()
end
local m=e:getAllAwakes()
for n,o in ipairs(m)do
c=c+o:getMorale()
d=d+o:getPurpleGoldMorale()
end
local p=e:getAllTreasures()
for q,r in ipairs(p)do
c=c+r:getMorale()
d=d+r:getPurpleGoldMorale()
end
local s=e:getAllGodArms()
for t,u in ipairs(s)do
c=c+u:getMorale()
d=d+u:getPurpleGoldMorale()
end
local v=e:getAllPets()
for w,x in ipairs(v)do
c=c+x:getMorale()
d=d+x:getPurpleGoldMorale()
end
local y=e:getAllBrochures()
for z,A in ipairs(y)do
c=c+A:getMorale()
d=d+A:getPurpleGoldMorale()
end
local B=e:getGodAnimalData()
for C,D in pairs(B)do
c=c+D:getMorale()
d=d+D:getPurpleGoldMorale()
end
a._morale=c
a._purpleGoldMorale=d
for E,F in ipairs(a.allGiftTb)do
if c<F.morale then
break
else
a.giftTb[E]=F
end
end
if a._shouldShowRed then
if b~=#a.giftTb then
a._isRed=true
if not g.mainData_TM.configData:getConfig("showMoraleGiftRed")then
g.mainData_TM.configData:setConfig("showMoraleGiftRed",true)
end
end
end
for G,H in ipairs(a.giftTb)do
local I=g.databaseManager.herogiftReader:getRowById(H.gift)
g.attrUtil:addAttrs(a.giftAttrMap,I["attri_ids"])
end
for J,K in ipairs(a.allPurpleGoldGiftTb)do
if d<K.morale then
break
else
a.purpleGoldGiftTb[J]=K
end
end
if a._shouldShowRed then
if lastPurpleGoldGiftNum~=#a.purpleGoldGiftTb then
a._isRedPurpleGold=true
if not g.mainData_TM.configData:getConfig("showPurpleGoldMoraleGiftRed")then
g.mainData_TM.configData:setConfig("showPurpleGoldMoraleGiftRed",true)
end
end
end
for L,M in ipairs(a.purpleGoldGiftTb)do
local N=g.databaseManager.herogiftReader:getRowById(M.gift)
g.attrUtil:addAttrs(a.giftAttrMap,N["attri_ids"])
end
a._dirty=false
end
_B(_M,"getRed",655)
_BT(_M,"resetRed",6344)
_B(_M,"getAttr",2773,"getAttrMap",1575,"getGiftTb",1576,"getPurpleGoldGiftTb",1577) end)
_R("game/game_TM/modules_TM/heroFormation/component/FormationSlotItem",function(...) module(...,_SU"BaseListViewCell",_PS)HeroSlot=_RT"heroFormation.component.HeroSlot"GodAnimalSlot=_RM"godAnimal.component.GodAnimalSlot"HeroSlotLock=_RT"heroUnion.component.HeroSlotLock"FormationUtil=_RT"heroFormation.FormationUtil"GodAnimalProxy=_RM("godAnimal.GodAnimalProxy"):ins()UIEffectUtil=require"ui.UIEffectUtil"onTouchPosition=nil onTouchUnion=nil onTouchGodAnimal=nil onTouchCounsellor=nil
function ctor(a,b)super.ctor(a,b)a:setSize(CCSize(125,655))a:init()a:regNote()end
function init(a)a.heroFormationData=g.mainData_TM.heroFormationData a.panel=g.baseJsonUI:new"UI_timeMachine_heroFormation_mainItem"a:addChild(a.panel)a:initRedPoint()a.panel:addEvent(a:createEventTable())a.panel:addTouchBeginSoundMap(a:createTabSound())a:initSlot()a:initSelectImage()a:updateHero()end
_BT(_M,"regNote",7653,"removeNote",7165)
_B(_M,"onBuddyOnOk",1558)
function onOpenPartnerOk(a)a:checkPartnerRedPoint()end
function onOpenBuddyOk(a)a:checkBuddyRedPoint()end
_B(_M,"checkPartnerRedPoint",2,"checkBuddyRedPoint",2)
function onFormationHeroOnOk(a)a:checkPartnerRedPoint()a:checkHeroRedPoint()a:checkBuddyRedPoint()end
_B(_M,"dispose",166,"checkHeroRedPointByPos",2307,"_doCheckHeroRedPointNow",5376,"checkHeroRedPoint",7140,"refreshGodAnimalRedP",2,"refreshCounsellorRedP",2)
function initRedPoint(a)a._ui_point=a.panel:getUIByName"Image_red"a.img_buddy=a.panel:getUIByName"Image_red8"a.img_buddy:setVisible(false)a.godAnimalRedP=a.panel:getUIByName"Image_red9"a.godAnimalRedP:setVisible(false)a.counsellorRedP=a.panel:getUIByName"Image_red10"a.counsellorRedP:setVisible(false)for b=1,6 do local c="_ui_point"..b a[c]=a.panel:getUIByName("Image_red"..b)a[c]:setVisible(false)end end
_B(_M,"showUiPoint",36,"showUiPointByIndex",3002)
function createEventTable(a)local b={}b.Image_slot1=function()a:onTouchPos(1)a:playTouchEffect(1)end b.Image_slot2=function()a:onTouchPos(2)a:playTouchEffect(2)end b.Image_slot3=function()a:onTouchPos(3)a:playTouchEffect(3)end b.Image_slot4=function()a:onTouchPos(4)a:playTouchEffect(4)end b.Image_slot5=function()a:onTouchPos(5)a:playTouchEffect(5)end b.Image_slot6=function()a:onTouchPos(6)a:playTouchEffect(6)end return b end
_B(_M,"playTouchEffect",36)
function createTabSound(a)local b={}b.Image_slot1=55 b.Image_slot2=55 b.Image_slot3=55 b.Image_slot4=55 b.Image_slot5=55 b.Image_slot6=55 return b end
function initSlot(a)for b=1,6 do a[string.format("slot_%s",b)]=a:_creatSlot(b)end a.godAnimalSlot=a:_creatGodAnimalSlot()a.counsellorSlot=a:_creatCounsellorSlot()end
function initSelectImage(a)for b=1,10 do a[string.format("select_%s",b)]=a.panel:getUIByName(string.format("Image_select%s",b))a:playSelectImage(a[string.format("select_%s",b)])end end
_B(_M,"playSelectImage",5761)
function setSelect(a,b)for c=1,10 do local d=a[string.format("select_%s",c)]d:setVisible(c==b)end end
function cancelSelect(a)for b=1,10 do local c=a[string.format("select_%s",b)]c:setVisible(false)end end
_B(_M,"_creatSlot",4799,"_creatGodAnimalSlot",2868,"_creatCounsellorSlot",6152,"_creatHeroSlot",872,"onTouchPos",5068)
_BT(_M,"showFormationPanel",1144)
function updateHero(a)for b=1,6 do a:addHero(b)end end
function addHero(a,b)local c=a.heroFormationData:getHeroInfo(b)local d=a[string.format("slot_%s",b)]if c then d:addHero(c)else d:removeHero()end end
_BT(_M,"updateGodAnimal",5696,"updateCounsellor",5641)
_B(_M,"getSlotItemByIndex",2180,"regGuideNextStepCb",557) end)
_R("game/game_TM/modules_TM/heroFormation/component/HeroArmSlot",function(...) module(...,_SM"heroFormation.component.HeroArmSlot",_PS)
ArmIcon=_RT"heroFormation.component.ArmIcon"
ArmPurpleGoldConst=_RT"armPurpleGold.ArmPurpleGoldConst"
_gildGoldSuitScaleDivisor=120 end)
_R("game/game_TM/modules_TM/heroFormation/component/HeroArmSlotGroup",function(...) module(...,seeall"lib.Class",_PS)ArmUtil=_RT"arm.ArmUtil"HeroArmSlot=_RT"heroFormation.component.HeroArmSlot"HeroAwakeArmSlot=_RT"heroFormation.component.HeroAwakeArmSlot"HeroPetArmSlot=_RT"heroFormation.component.HeroPetArmSlot"HeroGodArmSlot=_RT"heroFormation.component.HeroGodArmSlot"slot2Arm=_RC"HeroConst".slot2Arm arm2Slot=_RC"HeroConst".arm2Slot HeroConst=_RC"HeroConst"FormationUtil=_RT"heroFormation.FormationUtil"UIEffectUtil=require"ui.UIEffectUtil"currentPosition=nil jsonUI=nil updateCallback=nil SLOT_NUM=9
_BT(_M,"regNote",8192,"removeNote",7933)
_B(_M,"onPetBreakOk",4714,"onArmToRedOk",4714,"onRuneChangeOk",4714,"onArmEvolveOk",4714,"onArmToGoldOk",4714,"onGodArmToRedOk",4714,"onGodArmToGoldOk",4714,"onGodArmToDarkGoldOk",4714,"onHeroOnOK",4220,"update",1566,"updateSlot",3310)
_BT(_M,"onBagChange",7633,"checkSlots",5274)
_B(_M,"onAddArming",4722,"onRemoveArming",3256,"onTransferArming",1345,"ctor",7757,"dispose",7758)
_BT(_M,"initLayout",4930)
function fixLayout(a)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_94)==false then a.jsonUI:getUIByName"Image_slot9":setVisible(false)a.jsonUI:getUIByName"Image_slot1":setPosition(ccp(238,396))a.jsonUI:getUIByName"Image_slot2":setPosition(ccp(720,396))a.jsonUI:getUIByName"Image_slot3":setPosition(ccp(238,261))a.jsonUI:getUIByName"Image_slot4":setPosition(ccp(720,261))a.jsonUI:getUIByName"Image_slot5":setPosition(ccp(238,113))a.jsonUI:getUIByName"Image_slot6":setPosition(ccp(720,113))a.jsonUI:getUIByName"Image_frame5":setPosition(ccp(238,113))a.jsonUI:getUIByName"Image_frame6":setPosition(ccp(720,113))a.jsonUI:getUIByName"Panel_image_slot7":setPosition(ccp(638,413))a.jsonUI:getUIByName"Panel_image_slot8":setPosition(ccp(348,413))a.jsonUI:getUIByName"Image_slot7":loadTexture"jsonUI/publicSource/icon/public_icon_toumingtu.png"a.jsonUI:getUIByName"Image_slot8":loadTexture"jsonUI/publicSource/icon/public_icon_toumingtu.png"for b=1,6 do a.jsonUI:getUIByName("Image_slot"..b):setScale(100/80)end a.jsonUI:getUIByName"Image_slot7":setScale(70/80)a.jsonUI:getUIByName"Image_slot8":setScale(70/80)end local c=g.databaseManager_TM.openSwitchReader:getRowById(g.openSwitchConst_TM.NODE_55)local d=g.databaseManager_TM.openSwitchReader:getRowById(g.openSwitchConst_TM.NODE_74)a.jsonUI:getUIByName"Panel_image_slot7":setVisible(g.mainData_TM.userdata:getButtonShowPreLevel()>=c.require_lv)end
_B(_M,"regSlot",8025,"_creatArmSlot",5189,"createEventTable",4708,"createTabSound",3941)
_BT(_M,"checkSlot",6812,"setCurrentPosition",7250)
_B(_M,"slotClear",3066,"getSlot",1519,"slotAddArm",2325,"slotRemoveArm",1852)
_BT(_M,"onTouchSlot",8020,"showGodArmView",7422)
function showPetView(a,b)local c=g.mainData_TM.heroFormationData:getArmInfo(a.currentPosition):getArm(b)local d,e=FormationUtil:getToFitArms(b)local f={a.currentPosition,d,e,c,type=b}if c==nil then if#d>0 or#e>0 then g.moduleManager.open(g.panelNameConst_TM.armSelect,f)else a:showArmGuide(b)end else local h=g.mainData_TM.heroFormationData:getAllPets()g.moduleManager.open(g.panelNameConst.petMainPanel,{item=c,type=1,itemList=h})end end
_BT(_M,"showArmView",7754,"showArmGuide",4018,"getGuideArm",7465)
_B(_M,"setHeroInfo",5127)
_BT(_M,"checkCanGuideByIndex",5521)
_B(_M,"_nextGuideStep",1772,"regNextStep",561) end)
_R("game/game_TM/modules_TM/heroFormation/component/HeroAwakeArmSlot",function(...) module(...,_SM"heroFormation.component.HeroAwakeArmSlot",_PS)
ArmIcon=_RT"heroFormation.component.ArmIcon"
ArmPurpleGoldConst=_RT"armPurpleGold.ArmPurpleGoldConst"
function _createIcon(a,b)
local c=ArmIcon:new()
c:addLabelName()
c.labelName:setPosition(ccp(40,-24))
c:setItemInfo(b,80)
if(ArmConst.isAwake(b["type"]))then
if(b["dbItem"]["quality"]==11)then
armature_tubiao=UIEffectUtil:playArmature("panjinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
UIEffectUtil:playArmature("panjinzhuangbeiTX_kuang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==10)then
UIEffectUtil:playArmature("caijinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
UIEffectUtil:playArmature("caijinzhuangbeiTX_kuang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==9)then
UIEffectUtil:playArmature("zhuangbeiTX_zi_tubiao",nil,ccp(40,40),0,c,1,nil,nil,0.80)
armature_tubiao=UIEffectUtil:playArmature("touxiangkuangTX_WJmohua",nil,ccp(40,40),0,c,1,nil,nil,0.85)
elseif(b["dbItem"]["quality"]==8)then
UIEffectUtil:playArmature("anjinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==7)then
UIEffectUtil:playArmature("zhuangbeiTX_jinse_tubiao",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==6)then
UIEffectUtil:playArmature("zhuangbeiTX_hong_tubiao",nil,ccp(40,40),0,c,1,nil,nil,0.80)
else
UIEffectUtil:playArmature("zhenbaoTX",nil,ccp(40,40),0,c)
end
end
if b.route and b.route>0 then
a:addRouteIcon(c,b.route)
local d=g.databaseManager.runeArmReader:getRowById(b.route)
end
return c
end end)
_R("game/game_TM/modules_TM/heroFormation/component/HeroChooseItem",function(...) module(...,_SU"BaseListViewCell",_PS)
BaseHeroIcon=require("game.game_TM.struct_TM.heroIcon.BaseHeroIcon")
PetAdvanceStarView=_RM"pet.component.PetAdvanceStarView"
heroInfo=nil
onButtonCallback=nil
type=nil
pos=nil
_B(_M,"ctor",3231,"init",7797,"createEventTable",4199,"createTabSound",2276)
_BT(_M,"onTouchIcon",3562)
_B(_M,"addAwakeLevelStar",5600)
function setData(a,b)
a:clearData()
a.heroInfo=b[1]
local c=b[2]
local d=b[3]or 0
a.item=BaseHeroIcon:new()
a.item:setHeroInfo(b[1])
a.item:showNewTip()
a.image_frame:addChild(a.item)
a.label_name:setText(a.heroInfo:getNameWitheEvolveLevel())
a.label_level:setText("LV."..a.heroInfo["level"])
local e,f,h=g.qualityColourConst.getColourByQualityId(a.heroInfo:getQuality())
a.label_name:setColor(ccc3(e,f,h))
if(c>0)then
a.lable_des:setText(string.format(lang("heroFormation_7"),c))
else
a.lable_des:setText(" ")
end
if d>0 then
a.label_aura:setText(string.format(lang("translate_2864"),d))
else
a.label_aura:setText(" ")
end
if c>0 and d<=0 then
a.lable_des:setPosition(a.des_pos)
end
if d>0 and c<=0 then
a.label_aura:setPosition(a.des_pos)
end
if d>0 and c>0 then
a.lable_des:setPosition(a.des_pos)
a.label_aura:setPosition(a.aura_pos)
end
if(a.heroInfo["quality"]>=5)then
a.label_upgrade_level:setVisible(true)
if a.heroInfo:isUpGildGold()then
a.label_upgrade_level:setText(string.format(lang("translate_4246"),a.heroInfo["gildGold_rank"]))
elseif a.heroInfo:isUpTrayGold()then
a.label_upgrade_level:setText(string.format(lang("translate_3726"),a.heroInfo["trayGold_rank"]))
elseif a.heroInfo:isUpColorGold()then
a.label_upgrade_level:setText(string.format(lang("translate_3131"),a.heroInfo["colorGold_rank"]))
elseif a.heroInfo:isUpPurpleGold()then
a.label_upgrade_level:setText(string.format(lang("translate_2702"),a.heroInfo["purpleGold_rank"]))
elseif a.heroInfo:isUpDarkGold()then
a.label_upgrade_level:setText(string.format(lang("translate_2303"),a.heroInfo["darkGold_rank"]))
elseif a.heroInfo:isUpGold()then
a.label_upgrade_level:setText(string.format(lang("translate_1726"),a.heroInfo["gold_rank"]))
else
local i=lang("translate_1577")
if(a.heroInfo["quality"]==5)then
i=lang("translate_863")
elseif(a.heroInfo["quality"]==6)then
i=lang("translate_864")
end
a.label_upgrade_level:setText(string.format(i,a.heroInfo["upgrade_level"]))
end
else
a.label_upgrade_level:setVisible(false)
end
a:addAwakeLevelStar()
end
_B(_M,"clearData",2584,"createInstance",239,"dispose",1275,"getInBtn",54) end)
_R("game/game_TM/modules_TM/heroFormation/component/HeroLvUpUIAdapter",function(...) module(...,seeall"lib.Class",_PS)BaseItemIcon=_RT"heroFormation.component.HeroLvUpItemIcon"HeroProxy=_RT"hero.HeroProxy"AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"UIEffectUtil=require"ui.UIEffectUtil"ProgressBarAdapter=require"ui.progressBar.ProgressBarAdapter"itemList=nil isBtnAvailable=nil
_B(_M,"ctor",4427,"initLayout",8247)
_BT(_M,"regNote",3455,"removeNote",2378,"onBagChange",5958)
_B(_M,"playEffect",1859,"update",2464,"setHeroInfo",2156,"getProgressExpMap",3965) _BT(_M,"updateValue",8220)
_BT(_M,"initItem",7543)
_B(_M,"createEventTable",7007,"createTabSound",4995)
_BT(_M,"onTouchSlot",4017)
_B(_M,"onButtonLvUp",4718,"onLvUp",7196)
_BT(_M,"checkHeroLevelUpRequest",5939)
function checkHeroAvailable(a,b)return not b.isProtagonist end
_B(_M,"dispose",3980,"regGuide",634)
function getGuideName(a)return"HeroLvUpUIAdapter"end
_B(_M,"guideProcess",7537,"guideClear",108)
if not _patchedRecheck4LoadRes_scripts_game_game_TM_modules_TM_heroFormation_component_HeroLvUpUIAdapter_lua_V1 then _patchedRecheck4LoadRes_scripts_game_game_TM_modules_TM_heroFormation_component_HeroLvUpUIAdapter_lua_V1=true function loadRes(a)g.assetManager:loadRes"common/wujiangshengji_bao"end function removeRes(a)g.assetManager:removeRes"common/wujiangshengji_bao"end end end)
_R("game/game_TM/modules_TM/heroFormation/component/HeroPetArmSlot",function()return function(...) module(...,_SM"heroFormation.component.HeroPetArmSlot",_PS)
_M=getfenv(1)
local _MainBase=_RM"heroFormation.component.HeroPetArmSlot"
local _MainArmSlot=_RM"heroFormation.component.HeroArmSlot"
local _TMArmSlot=_RT"heroFormation.component.HeroArmSlot"
for _k,_v in pairs(_TMArmSlot)do
if _k~="_M"and _k~="_NAME"and _k~="_PACKAGE"and _k~="super"then
if rawget(_MainBase,_k)==nil or rawget(_MainBase,_k)==rawget(_MainArmSlot,_k)then
_M[_k]=_v
end
end
end
function _createIcon(a,b)
local c=ArmIcon:new()
c:addLabelName()
c.labelName:setPosition(ccp(40,-24))
c:setItemInfo(b,80)
c:addLevel()
if(ArmConst.isPet(b["type"]))then
if(b["dbItem"]["quality"]==6)then
UIEffectUtil:playArmature("zhuangbeiTX_hong_tubiao",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==7)then
UIEffectUtil:playArmature("zhuangbeiTX_jinse_tubiao",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==8)then
UIEffectUtil:playArmature("anjinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==9)then
UIEffectUtil:playArmature("zhuangbeiTX_zi_tubiao",nil,ccp(40,40),0,c,1,nil,nil,0.80)
armature_tubiao=UIEffectUtil:playArmature("touxiangkuangTX_WJmohua",nil,ccp(40,40),0,c,1,nil,nil,0.85)
elseif(b["dbItem"]["quality"]==10)then
UIEffectUtil:playArmature("caijinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
UIEffectUtil:playArmature("caijinzhuangbeiTX_kuang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
elseif(b["dbItem"]["quality"]==11)then
UIEffectUtil:playArmature("panjinzhuangbeiTX_saoguang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
UIEffectUtil:playArmature("panjinzhuangbeiTX_kuang",nil,ccp(40,40),0,c,1,nil,nil,0.80)
else
UIEffectUtil:playArmature("zhenbaoTX",nil,ccp(40,40),0,c)
end
end
if b.route and b.route>0 then
local d
if b["type"]==5 then
d=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,ArmPurpleGoldConst["ICON_MA_ROUTE_"..b.route])
elseif b["type"]==6 then
d=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,ArmPurpleGoldConst["ICON_YIN_ROUTE_"..b.route])
else
d=string.format("%sjewel_purpleGold/%s.png",g.resPathConst.UiSource,ArmPurpleGoldConst["ICON_ROUTE_"..b.route])
end
local e=ImageView:create()
e:setAnchorPoint(ccp(0.5,0.5))
e:setPosition(ccp(70,70))
e:loadTexture(d)
e:setScale(0.8)
c:addChild(e,2)
end
return c
end end end,true)
_R("game/game_TM/modules_TM/heroFormation/component/HeroProgressItemSlot",function(...) module(...,_SU"BaseSlotAdapter",_PS)
BaseItemIcon=require("game.game_TM.struct_TM.itemIcon.BaseItemIcon")
FragmentItemIcon=require("game.game_TM.struct_TM.itemIcon.FragmentItemIcon")
function _createIcon(a)
local b=nil
if g.itemFactory_TM:getItemTypeByTid(a._data)==g.itemConsts.ITEM_TYPE_HEROFRAGMENT then
b=FragmentItemIcon:new()
else
b=BaseItemIcon:new()
end
b:setTemplateId(a._data,80)
return b
end
_B(_M,"setIconOpacity",3116) end)
_R("game/game_TM/modules_TM/heroFormation/component/HeroProgressOkPanel",function(...) module(...,_SM"heroFormation.component.HeroProgressOkPanel",_PS)
_M=getfenv(1)
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"
function parseArgs(a,b)
a.heroInfo=b.heroInfo
a.upLevel=b.newLevel and(b.newLevel-a.heroInfo.evolve_level)or 1
end end)
_R("game/game_TM/modules_TM/heroFormation/component/HeroProgressUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
HeroProgressItemSlot=_RT"heroFormation.component.HeroProgressItemSlot"
HeroProgressHeroSlot=_RT"heroFormation.component.HeroProgressHeroSlot"
HeroProxy=_RT"hero.HeroProxy"
AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"
progress_record=nil
isProtagonist=nil
label_waste_x=nil
label_waste_y=nil
_B(_M,"ctor",2200)
function initLayout(a)
a.panel=g.baseJsonUI:new("UI_heroDetail_progress")
a.panel:addEvent(a:createEventTable())
a.panel:addTouchBeginSoundMap(a:createTabSound())
a.label_level1=a.panel:getUIByName("Label_levelBefore")
a.label_level2=a.panel:getUIByName("Label_levelAfter")
a.label_name1=a.panel:getUIByName("Label_name1")
a.label_num1=a.panel:getUIByName("Label_num1")
a.label_name2=a.panel:getUIByName("Label_name2")
a.label_num2=a.panel:getUIByName("Label_num2")
a.label_name3=a.panel:getUIByName("Label_name3")
a.label_num3=a.panel:getUIByName("Label_num3")
a.label_des=a.panel:getUIByName("Label_full")
a.image_gift=a.panel:getUIByName("Image_giftUnlock")
a.label_cost=a.panel:getUIByName("Label_wasteValue")
a.label_waste=a.panel:getUIByName("Label_waste")
a.image_silver=a.panel:getUIByName("Image_silver")
a.buttonAuto=a.panel:getUIByName("Button_auto")
a.buttonAuto:setVisible(true)
a.panel_attr_after=a.panel:getUIByName("Panel_attr_after")
a.label_waste_x,a.label_waste_y=a.label_waste:getPosition()
a.image_plus1=a.panel:getUIByName("Image_plus1")
a.image_plus2=a.panel:getUIByName("Image_plus2")
a.image_plus3=a.panel:getUIByName("Image_plus3")
a.label_name1:setText(" ")
a.label_name2:setText(" ")
a.label_name3:setText(" ")
a.label_num1:setText(" ")
a.label_num2:setText(" ")
a.label_num3:setText(" ")
g.util.addLabelStrokeHex(a.label_waste,"5c3320")
g.util.addLabelStrokeHex(a.label_cost,"5c3320")
for b=1,4 do
a[string.format("label_attrName%s",b)]=a.panel:getUIByName(string.format("Label_attrName%s",b))
a[string.format("label_attr%s",b)]=a.panel:getUIByName(string.format("Label_attr%s",b))
a[string.format("label_attrAdd%s",b)]=a.panel:getUIByName(string.format("Label_attrAdd%s",b))
end
a:initSlot()
a.button_progress=a.panel:getUIByName("Button_progress")
a.panel_herogift=a.panel:getUIByName("Panel_herogift")
a.label_herogift=a.panel:getUIByName("Label_herogift")
end
function createEventTable(a)
local b={}
b["Button_auto"]=function()a:onButtonProgressAuto()end
b["Button_progress"]=function()g.guideManager:nextStep(a._guideDto);a:onButtonProgress()end
b["Image_frame1"]=function()a:onTouchSlot1()end
b["Image_frame2"]=function()a:onTouchSlot2()end
b["Image_frame3"]=function()a:onTouchSlot3()end
return b
end
function createTabSound(a)
local b={}
b["Button_auto"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Button_progress"]=g.soundConst.SOUND_UI_NORMAL_CLICK
b["Image_frame1"]=58
b["Image_frame2"]=58
b["Image_frame3"]=58
return b
end
_BT(_M,"regNote",1430,"removeNote",841,"onBagChange",8423)
_BT(_M,"updateGift",7944)
_BT(_M,"onTouchSlot1",4991,"onTouchSlot2",6499,"onTouchSlot3",7366)
function showProgressOk(a,b)
g.moduleManager.open(g.panelNameConst_TM.heroProgressOk,{heroInfo=a.heroInfo,newLevel=b})
end
_B(_M,"onButtonProgress",7081)
function onButtonProgressAuto(a)
if(a.proxy:isHeroCanProgress(a.heroInfo,true)==false)then
return
end
local b=a.progress_record["progress_copper_cost"]
local c,d=a.progress_record["progress_item_cost"][1][1],a.progress_record["progress_item_cost"][1][2]
a.proxy:sendEvolveRequestQuick(a.heroInfo,a.progress_record["progress_new_hero_id"],b,
function()a:updateValue()a.heroDetailPanel:onProgressOk()end,function(b)a:showProgressOk(b)end)
end
_B(_M,"update",705)
function setHeroInfo(a,b)a.heroInfo=b a:updateValue()end
_B(_M,"updateValue",5206)
function updateValue_normal(a)
local b=a.heroInfo
local c=b:getProgressId()
a.progress_record=g.databaseManager_TM.heroProgressReader:getRowById(c)
a.isProtagonist=b.isProtagonist
if(b.level<a.progress_record["require_hero_lv"])then
a.label_des:setVisible(true)
a.label_des:setText(string.format(lang("heroFormation_14"),a.progress_record["require_hero_lv"]))
a.label_des:setColor(ccc3(0xdc,0x37,0x37))
elseif a.progress_record["require_red_upgrade_level"]and(b["quality"]<6 or(b["upgrade_level"]<a.progress_record["require_red_upgrade_level"]))then
a.label_des:setVisible(true)
a.label_des:setText(string.format(lang("translate_1424"),a.progress_record["require_red_upgrade_level"]))
a.label_des:setColor(ccc3(0xdc,0x37,0x37))
elseif a.progress_record["require_gold_rank"]and(b["gold_rank"]<a.progress_record["require_gold_rank"])then
a.label_des:setVisible(true)
a.label_des:setText(string.format(lang("translate_2182"),a.progress_record["require_gold_rank"]))
a.label_des:setColor(ccc3(0xdc,0x37,0x37))
elseif a.progress_record["require_awake_rank"]and(b["awake_rank"]<a.progress_record["require_awake_rank"])then
a.label_des:setVisible(true)
a.label_des:setText(string.format(lang("translate_2183"),a.progress_record["require_awake_rank"]))
a.label_des:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_des:setVisible(false)
end
local d,e=a.progress_record["progress_item_cost"][1][1],a.progress_record["progress_item_cost"][1][2]
local f=a.progress_record["progress_hero_cost"][1]
a["slot_1"]:addContent(d)
a.label_name1:setText(" ")
local h=g.mainData_TM.bagData:getNumByTempId(d)
a.label_num1:setText(string.format("%s/%s",h,e))
local i=h<e
a.image_plus1:setVisible(i)
a["slot_1"]:setIconOpacity(i)
if(i)then
a.label_num1:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num1:setColor(ccc3(0xce,0xba,0xad))
end
if(f)then
a["slot_2"]._ui:setVisible(true)
a["slot_2"]:addContent(f[1])
a.label_name2:setText(" ")
local j=g.mainData_TM.herosData:getProgressHeroNum(f[1])
a.label_num2:setText(string.format("%s/%s",j,f[2]))
local k=j<f[2]
a.image_plus2:setVisible(k)
a.label_num2:setVisible(true)
a["slot_2"]:setIconOpacity(k)
a["slot_2"]._ui:setVisible(true)
if(k)then
a.label_num2:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num2:setColor(ccc3(0xce,0xba,0xad))
end
else
a["slot_2"]._ui:setVisible(false)
a.image_plus2:setVisible(false)
a.label_num2:setVisible(false)
end
if(a.isProtagonist and a.progress_record["progress_item_cost"][2])then
local l,m=a.progress_record["progress_item_cost"][2][1],a.progress_record["progress_item_cost"][2][2]
a["slot_3"]._ui:setVisible(true)
a.image_plus3:setVisible(true)
a.label_num3:setVisible(true)
a["slot_3"]:addContent(l)
a.label_name3:setText(" ")
local n=g.mainData_TM.bagData:getNumByTempId(l)
a.label_num3:setText(string.format("%s/%s",n,m))
local o=n<m
a.image_plus3:setVisible(o)
a["slot_3"]:setIconOpacity(o)
if(o)then
a.label_num3:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num3:setColor(ccc3(0xce,0xba,0xad))
end
elseif a.progress_record["progress_new_item_id"]and#a.progress_record["progress_new_item_id"]>0 then
local p,q=a.progress_record["progress_new_item_id"][1][1],a.progress_record["progress_new_item_id"][1][2]
a["slot_3"]._ui:setVisible(true)
a.image_plus3:setVisible(true)
a.label_num3:setVisible(true)
a["slot_3"]:addContent(p)
a.label_name3:setText(" ")
local r=g.mainData_TM.bagData:getNumByTempId(p)
a.label_num3:setText(string.format("%s/%s",r,q))
local s=r<q
a.image_plus3:setVisible(s)
a["slot_3"]:setIconOpacity(s)
if(s)then
a.label_num3:setColor(ccc3(0xdc,0x37,0x37))
else
a.label_num3:setColor(ccc3(0xce,0xba,0xad))
end
else
a["slot_3"]._ui:setVisible(false)
a.image_plus3:setVisible(false)
a.label_num3:setVisible(false)
end
a.label_level1:setText(b["evolve_level"])
a.label_level2:setText(b["evolve_level"]+1)
local t=b:getShowBaseAttr()
local u=nil
if(a.progress_record["progress_new_hero_id"])then
u=g.databaseManager_TM.heroReader:getRowById(a.progress_record["progress_new_hero_id"])
end
for v=1,4 do
local w=a[string.format("label_attrName%s",v)]
local x=a[string.format("label_attr%s",v)]
local y=a[string.format("label_attrAdd%s",v)]
local z=t[v]
local A=g.databaseManager.affixReader:getName(z)
local B=AttrCalculateUtil:getAttr(b,z)
local C=0
if(u)then
C=b:getAttr_newHero(z,u)
else
C=B+(b["record"]["progress_attrs_map"][z]or 0)
end
w:setText(A)
x:setText(B)
y:setText(C)
end
a:updateCopper(a.progress_record["progress_copper_cost"]or 0)
end
_B(_M,"updateCopper",6665,"initSlot",7000,"checkHeroAvailable",102,"dispose",2543,"regGuide",634) _BT(_M,"updateValue_max",7682)
function getGuideName(a)return"HeroProgressUIAdapter"end
_B(_M,"guideProcess",7538,"guideClear",108) end)
_R("game/game_TM/modules_TM/heroFormation/component/HeroSoulJadeSlotGroup",function(...) module(...,seeall"lib.Class",_PS)FormationUtil=_RT"heroFormation.FormationUtil"HunYuSlot=_RT"heroFormation.component.HeroSoulJadeSlot"SoulStoneItem=_RS"item.SoulStoneItem"ItemFactory=require"game.game_TM.struct_TM.item.ItemFactory":ins()SLOT_NUM=1 currentPosition=nil jsonUI=nil updateCallback=nil
_B(_M,"ctor",983,"dispose",990)
_BT(_M,"regNote",6938,"removeNote",6187)
_B(_M,"onHeroOnOK",4220,"update",826)
_BT(_M,"onBagChange",7633)
_B(_M,"onAddItem",4723,"onRemoveItem",2309,"onTransferItem",703)
_BT(_M,"regSlot",7400)
_B(_M,"createSlot",5723,"createEventTable",4707,"createTabSound",3940,"checkSlots",1473)
_BT(_M,"checkSlot",5710,"setCurrentPosition",7215)
_B(_M,"slotClear",3067,"getSlot",1520,"slotAddItem",2326,"slotRemoveItem",1854)
function onTouchSlot(a,b)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_213,true)==false then return end local c=g.mainData_TM.heroFormationData.position[a.currentPosition]if c==nil then return end local d=g.mainData_TM.heroFormationData:getSoulJadeInfo(a.currentPosition)local e=d:getItem(b)if e then g.moduleManager.open(g.panelNameConst.soulJadeMainPanel,{item=e,type=1})else local f,h=FormationUtil:getToFitSoulJade(a.currentPosition,b)if#f>0 or#h>0 then local i={}i.formationPos=a.currentPosition i.pos=b i.bagItems=f i.heroItems=h g.moduleManager.open(g.panelNameConst_TM.soulJadeSelectPanel,i)else local j=g.databaseManager_TM.currentConfigReader:getConfig().hunyu_guide[b]g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=j})end end end
function checkShowSlot(a,b)local c=a.jsonUI:getUIByName"Image_hunyu_slot1"local d=g.mainData_TM.heroFormationData.position[a.currentPosition]if not d then c:setVisible(false)return end local e=g.mainData_TM.herosData:getHeroInfo(d)if e then local f=require"game.modules.heroSoulStone.SoulStoneProxy":ins():checkCanAddSoulStone(e.htid)or false if not f then a:slotRemoveItem()end c:setVisible(f)else c:setVisible(false)end end end)
_R("game/game_TM/modules_TM/heroFormation/component/HeroSoulStoneSlotGroup",function(...) module(...,seeall"lib.Class",_PS)FormationUtil=_RT"heroFormation.FormationUtil"HunShiSlot=_RT"heroFormation.component.HeroSoulStoneSlot"SoulStoneItem=_RS"item.SoulStoneItem"ItemFactory=require"game.game_TM.struct_TM.item.ItemFactory":ins()SLOT_NUM=1 currentPosition=nil jsonUI=nil updateCallback=nil
_B(_M,"ctor",983,"dispose",990)
_BT(_M,"regNote",6937,"removeNote",6186)
_B(_M,"onHeroOnOK",4220,"update",826)
_BT(_M,"onBagChange",7633)
_B(_M,"onAddItem",4723,"onRemoveItem",2309,"onTransferItem",703)
_BT(_M,"regSlot",7399)
_B(_M,"createSlot",5722,"createEventTable",4706,"createTabSound",3939,"checkSlots",1473)
_BT(_M,"checkSlot",5711,"setCurrentPosition",7216)
_B(_M,"slotClear",3067,"getSlot",1520,"slotAddItem",2326,"slotRemoveItem",1854)
function onTouchSlot(a,b)if g.mainData_TM.openSwitchData:isAlreadyOpen(g.openSwitchConst_TM.NODE_213,true)==false then return end local c=g.mainData_TM.heroFormationData.position[a.currentPosition]if c==nil then return end local d=g.mainData_TM.heroFormationData:getSoulStoneInfo(a.currentPosition)local e=d:getItem(b)if e then g.moduleManager.open(g.panelNameConst.soulStoneMainPanel,{item=e,type=1})else local f,h=FormationUtil:getToFitSoulStone(a.currentPosition,b)if#f>0 or#h>0 then local i={}i.formationPos=a.currentPosition i.pos=b i.bagItems=f i.heroItems=h g.moduleManager.open(g.panelNameConst_TM.soulStoneSelectPanel,i)else local j=g.databaseManager_TM.currentConfigReader:getConfig().hunshi_guide[b]g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=j})end end end
function checkShowSlot(a,b)local c=a.jsonUI:getUIByName"Image_hunshi_slot1"local d=g.mainData_TM.heroFormationData.position[a.currentPosition]if not d then c:setVisible(false)return end local e=g.mainData_TM.herosData:getHeroInfo(d)if e then local f=require"game.modules.heroSoulStone.SoulStoneProxy":ins():checkCanAddSoulStone(e.htid)or false if not f then a:slotRemoveItem()end c:setVisible(f)else c:setVisible(false)end end end)
_R("game/game_TM/modules_TM/heroFormation/component/HeroSpiritSlotGroup",function(...) module(...,seeall"lib.Class",_PS)SLOT_NUM=6 HeroConst=_RC"HeroConst"FormationUtil=_RT"heroFormation.FormationUtil"UIEffectUtil=require"ui.UIEffectUtil"HeroSpiritSlot=_RT"heroFormation.component.HeroSpiritSlot"currentPosition=nil jsonUI=nil updateCallback=nil
_BT(_M,"regNote",7205,"removeNote",6495)
_B(_M,"onToRedOk",4724,"onAdvanceOk",824,"onBagChange",7172,"onHeroOnOK",4220,"update",804,"updateSlot",3311,"onAddSpirit",6123,"onRemoveSpirit",2308)
function onTransferSpirit(a,b)a:onAddSpirit(b)end
_BT(_M,"ctor",2702)
_B(_M,"dispose",991,"regSlot",7088,"createEventTable",4709,"createTabSound",3942)
_BT(_M,"checkSlots",3602,"checkSlot",5941,"setCurrentPosition",7037)
_B(_M,"slotClear",3067,"getSlot",1521,"slotAddItem",2326,"slotRemoveItem",1853)
function onTouchSlot(a,b)a:_nextGuideStep()local c=a:getSlot(b)if c:isOpen()==false then return end local d=g.mainData_TM.heroFormationData.position[a.currentPosition]if d==nil then g.alertSuspend:showAlert(lang"hero_formation_alert_1")return end local e=g.mainData_TM.heroFormationData:getSpiritInfo(a.currentPosition)local f=g.mainData_TM.heroFormationData:getSpiritInfo(a.currentPosition):getItem(b)if f then g.moduleManager.open(g.panelNameConst.spiritMainPanel,{item=f,type=1})else local h,i=FormationUtil:getToFitSpirits(a.currentPosition,b)if#h>0 or#i>0 then local j={}j.formationPos=a.currentPosition j.spiritPos=b j.bagItems=h j.heroItems=i g.moduleManager.open(g.panelNameConst_TM.spiritSelect,j)else local k=g.databaseManager_TM.currentConfigReader:getConfig().spirit_guide[b]g.moduleManager.open(g.panelNameConst_TM.bagGuidePanel,{type="item",data=k})end end end
_B(_M,"setHeroInfo",5128,"_nextGuideStep",1772,"regNextStep",561) end)
_R("game/game_TM/modules_TM/heroFormation/component/HeroStarUpUIAdapter",function(...) module(...,_SM"heroFormation.component.HeroStarUpUIAdapter",_PS)
HeroProxy=_RT"hero.HeroProxy"
FormationTipUtil=_RT"heroFormation.FormationTipUtil"
HeroStarAttr=_RT"heroFormation.component.attr.HeroStarAttr"
BaseHeroIcon=require("game.game_TM.struct_TM.heroIcon.BaseHeroIcon")
function cacluteCurStarPos(a)
a._cur_star_id=nil
a._cur_star_level=nil
if not a._hero_info then
return
end
local b=a._hero_info["record"]["hero_destiny_ids"]
Logger.showTrace("\thero_destiny_ids = "..b)
a._hero_destiny_data=g.databaseManager_TM.heroDestintyReader:getHeroDestinyDataByIds(b)
if not a._hero_destiny_data then
return
end
local c=a._hero_info["star_pos"]or 0
c=c+1
local d=a._hero_info["star_level"]or 0
for e,f in ipairs(a._hero_destiny_data)do
local h=f["id"]
if c==e then
a._cur_star_id=h
a._cur_star_level=d
a._cur_star_pos=c
break
end
end
Logger.showTrace("\tCur Star Level Info")
g.util.dump({["Next Star Id"]=a._cur_star_id,["Cur Star Level"]=a._cur_star_level})
end end)
_R("game/game_TM/modules_TM/heroFormation/component/HeroWashUIAdapter",function()return function(...)
module(...,seeall("lib.Class"),package.seeall)HeroProxy=require("game.game_TM.modules_TM.hero.HeroProxy")
HeroWashNowAttrItem=require("game.game_TM.modules_TM.heroFormation.component.HeroWashNowAttrItem")
HeroWashAttrItem=require("game.game_TM.modules_TM.heroFormation.component.HeroWashAttrItem")TabButtonList=require("ui.TabButtonList")
select_attr_index=nil is_ban_button=nil select_oneKeyIndex_map=nil oneKeyIndex_quality_map={{3,4},{4,5},{5,6},{6,7}}
oneKeyIndex_des_map={{lang("translate_1022"),lang("translate_1023")},{lang("translate_1023"),lang("ui_2098")},{lang("ui_2098"),lang("translate_2812")},{lang("translate_2812"),lang("translate_2813")}}
_select_cost_type=nil COST_ITEM=1 COST_GOLD=2
function ctor(self)self.proxy=HeroProxy:ins()self.select_oneKeyIndex_map={}g.assetManager:loadRes("common/baoxiangTX_A_1")
self:initLayout()self:loadRes()self:regNote()self.is_ban_button=nil self.select_attr_index=nil self._select_cost_type=nil
end function dispose(self)self:removeRes()self:removeNote()g.assetManager:removeRes("common/baoxiangTX_A_1")
super.dispose(self)end function initLayout(self)self.panel=g.baseJsonUI:new("UI_heroDetail_herowash")self.panel:addEvent(self:createEventTable())
self.panel:addTouchBeginSoundMap(self:createTabSound())self.label_cost=self.panel:getUIByName("Label_cost1")
self.image_cost=self.panel:getUIByName("Image_cost1")self.image_attr1=self.panel:getUIByName("Image_attr1_name")
self.image_attr2=self.panel:getUIByName("Image_attr2_name")self.panel_attr1=self.panel:getUIByName("Panel_attr1")
self.panel_attr2=self.panel:getUIByName("Panel_attr2")self.panel_attr3=self.panel:getUIByName("Panel_attr3")
self.label_explain=self.panel:getUIByName("Label_explain")self.button_cancel=self.panel:getUIByName("Button_cancel")
self.button_wash=self.panel:getUIByName("Button_wash")self.button_replace=self.panel:getUIByName("Button_replace")
self.image_bg_attrwash=self.panel:getUIByName("Image_bg_attrwash")self.button_lock=self.panel:getUIByName("Button_lock")
self.label_desc1=self.panel:getUIByName("Label_desc1")self.img_cost2=self.panel:getUIByName("Image_cost2")
self.label_cost2=self.panel:getUIByName("Label_cost2")self.btnWashNormal=self.panel:getUIByName("Button_hero_wash1")
self.btnWashPro=self.panel:getUIByName("Button_hero_wash2")self.proWashItems=self.panel:getUIByName("Image_luckyReward_bg")
self.label_goldTip=self.panel:getUIByName("Label_useGold_tips")self.img_cost_on1=self.panel:getUIByName("Image_attr_dian1")
self.img_cost_on2=self.panel:getUIByName("Image_attr_dian2")self.box1=self.panel:getUIByName("Button_luckyReward1")
self.box2=self.panel:getUIByName("Button_luckyReward2")self.lb_box1=self.panel:getUIByName("Label_luckyReward1")
self.lb_box2=self.panel:getUIByName("Label_luckyReward2")self.bar=self.panel:getUIByName("ProgressBar_luckyValue")
self.label_lucky=self.panel:getUIByName("Label_luckyValue_num")self.img_cost_on1:setVisible(true)self.img_cost_on2:setVisible(false)
self._select_cost_type=COST_ITEM self.boxEffect1=g.uiEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,5),1,self.box1,-1,nil,nil,0.8)
self.boxEffect2=g.uiEffectUtil:playArmature("baoxiangTX_A_1",nil,ccp(0,5),1,self.box2,-1,nil,nil,0.8)self.boxEffect2:getAnimation():play("baoxiangTX_A_1",-1,-1,1)
self:_initButtons()self:initAttrItem()self:initOneKeyIndex()end
function _initButtons(self)self.tabButtons=TabButtonList:new()self.tabButtons:setButtonTitleColorAndStroke(ccc3(0xbf,0xa2,0x75),ccc3(0x26,0x17,0x17),ccc3(0xff,0xff,0xff),ccc3(0x5c,0x33,0x20))
local soundMap={[self.btnWashNormal]=5,[self.btnWashPro]=5}self.tabButtons:setTouchBeginSoundMap(soundMap)
local btnMap={}btnMap[self.btnWashNormal]=function()self:onBtnNormal()end btnMap[self.btnWashPro]=function()self:onBtnPro()end
self.tabButtons:setButtons(btnMap)end
function initOneKeyIndex(self)for i=1,2 do self["image_autowash_bg"..i]=self.panel:getUIByName("Image_autowash_bg"..i)
self["image_autowash_on"..i]=self.panel:getUIByName("Image_autowash_on"..i)self["label_autowash_des"..i]=self.panel:getUIByName("Label_autowash_des"..i)
end end function updateOneKeyIndex(self)local select_oneKeyIndex=self.select_oneKeyIndex_map[self.select_attr_index]
for i=1,2 do self["image_autowash_on"..i]:setVisible(false)self["label_autowash_des"..i]:setText(oneKeyIndex_des_map[self.select_attr_index][i])
local color=ccc3(g.qualityColourConst.getColourByQualityId(oneKeyIndex_quality_map[self.select_attr_index][i]))
self["label_autowash_des"..i]:setColor(color)end if(select_oneKeyIndex)then self["image_autowash_on"..select_oneKeyIndex]:setVisible(true)
end end function regNote(self)regNotification(g.noteConst_TM.BAG_DATA_CHANGE,self.onBagChange,self)
regNotification(g.noteConst_TM.HERO_WASH_TRANSFER_OK,self.onWashTransferOk,self)end
function removeNote(self)removeNotification(g.noteConst_TM.BAG_DATA_CHANGE,self)removeNotification(g.noteConst_TM.HERO_WASH_TRANSFER_OK,self)
end function onBagChange(self)self:updateUseRes()end
function onWashTransferOk(self)self.attr_item1:setData(self.heroInfo,self.isProWash and 3 or 1)self.attr_item2:setData(self.heroInfo,self.isProWash and 4 or 2)
end function loadRes(self)g.assetManager:loadRes("common/zhuangbeixilianTX")g.assetManager:loadRes("common/zhuangbeixilianTX_tihuan")
end function removeRes(self)g.assetManager:removeRes("common/zhuangbeixilianTX")g.assetManager:removeRes("common/zhuangbeixilianTX_tihuan")
end function initAttrItem(self)self.attr_item1=HeroWashNowAttrItem:new()self.attr_item2=HeroWashNowAttrItem:new()
self.panel_attr1:addChild(self.attr_item1)self.panel_attr2:addChild(self.attr_item2)self.attr_item1 .callback=function()
self:onSelectAttrItem(1)end self.attr_item2 .callback=function()self:onSelectAttrItem(2)end self.attr_item_wash=HeroWashAttrItem:new()
self.panel_attr3:addChild(self.attr_item_wash)end
function onSelectAttrItem(self,index)index=self:weighProWash(index)if(self.heroInfo:isWashAttrOpen(index)==false)then
return end local last_wash_id=self.heroInfo:getLastWashId(self.select_attr_index)local isInOnePage=self.select_attr_index>2==self.isProWash
if(last_wash_id and isInOnePage)then g.alertSuspend:showAlert(lang("translate_860"))return end self:selectAttrItem(index)
end function selectAttrItem(self,index)local t={self.attr_item1,self.attr_item2}for i,item in ipairs(t)do
item:setSelect(i==index or i==index-2)end self.select_attr_index=index self.label_desc1:setText(string.format(lang("translate_861"),self.proxy.heroWashConfig["wash_max_star"][index]))
self:updateOneKeyIndex()self:updateUseRes()self:updateBox()end
function onButtonSelectWashCost(self,index)local img_array={self.img_cost_on1,self.img_cost_on2}for _,img in pairs(img_array)do
img:setVisible(false)end self._select_cost_type=index img_array[index]:setVisible(true)if self._select_cost_type==COST_ITEM then
self.useType=self._first_cost_type else self.useType="money"end end
function createEventTable(self)local t={}t["Button_wash"]=function()self:onButtonWash()end t["Button_cancel"]=function()self:onButtonCancel()end
t["Button_replace"]=function()self:onButtonReplace()end t["Button_herochange"]=function()self:onButtonHeroChange()end
t["Button_lock"]=function()self:onButtonLock()end t["Button_attrshow"]=function()self:onButtonAttrShow()end
t["Image_autowash_bg1"]=function()self:onAutoWashBg(1)end t["Image_autowash_bg2"]=function()self:onAutoWashBg(2)end
t["Panel_choose1"]=function()self:onButtonSelectWashCost(1)end t["Panel_choose2"]=function()self:onButtonSelectWashCost(2)end
t["Button_luckyReward1"]=function()self:onBox(1)end t["Button_luckyReward2"]=function()self:onBox(2)end t["Button_introduction"]=function()g.moduleManager.open(g.panelNameConst_TM.introductionPanel,80)end
return t end function onAutoWashBg(self,index)local index_old=self.select_oneKeyIndex_map[self.select_attr_index]
if(index_old and index_old==index)then self.select_oneKeyIndex_map[self.select_attr_index]=nil else self.select_oneKeyIndex_map[self.select_attr_index]=index
end self:updateOneKeyIndex()end
function createTabSound(self)local tab={}return tab end
function onButtonAttrShow(self)g.moduleManager.open(g.panelNameConst_TM.heroWashNotePanel)end
function onButtonLock(self)local callback=function()self:updateLockButton()end if not self.heroInfo:getIsLock()then
self.proxy:sendLock(self.heroInfo,callback)else self.proxy:sendUnLock(self.heroInfo,callback)end end
function onButtonHeroChange(self)if(self.proxy:isCanTransferWash(self.heroInfo,true)==false)then return
end g.moduleManager.open(g.panelNameConst_TM.heroAttrTranslatePanel,self.heroInfo)end
function onButtonReplace(self)local last_wash_id=nil local index=nil for i=1,2 do last_wash_id=self.heroInfo:getLastWashId(self:weighProWash(i))
if(last_wash_id)then index=self:weighProWash(i)break end end if(last_wash_id)then self.proxy:sendWashSave(self.heroInfo,index,function()self:onWashSaveFinish()end)
end end function onButtonCancel(self)if(self.is_ban_button)then return end local last_wash_id=nil local index=nil
for i=1,2 do last_wash_id=self.heroInfo:getLastWashId(self:weighProWash(i))if(last_wash_id)then index=self:weighProWash(i)
break end end if(last_wash_id)then self.proxy:sendWashCancel(self.heroInfo,index,function()self:onWashFinish()end)
end end function onButtonWash(self)if(self.is_ban_button)then return end local can_wash=true if can_wash then
local callback=nil local select_oneKeyIndex=self.select_oneKeyIndex_map[self.select_attr_index]if(select_oneKeyIndex)then
local quality=self.oneKeyIndex_quality_map[self.select_attr_index][select_oneKeyIndex]callback=function()
local fun=function()self.proxy:sendOneKeyWash(self.heroInfo,self.select_attr_index,quality,self._select_cost_type,
function(ret)self:onWashFinish()g.moduleManager.open(g.panelNameConst_TM.heroWashAutoResultPanel,ret)end)
end if(self.proxy.is_close_heroWashAutoAlert)then fun()else local data={}data["callback"]=fun data["cost_type"]=self._select_cost_type
g.moduleManager.open(g.panelNameConst_TM.heroWashAutoAlertPanel,data)end end else callback=function()self.proxy:sendDoWash(self.heroInfo,self.select_attr_index,self._select_cost_type,function()self:onWashFinish()end)
end end self:checkLastWashId(self.select_attr_index,callback)end end
function onBox(self,boxId)local index=self.select_attr_index local need=self.proxy.heroWashConfig["lucky_reward_limit"..index]
local star=self.proxy.heroWashConfig["lucky_reward_threshold_value"..index]local flag=self.proxy:isLuckyEnough(self.select_attr_index,boxId)
g.moduleManager.open(g.panelNameConst_TM.heroWashLuckyRewardTipsPanel,{available=flag,lucky=need[boxId],star=star[boxId],cb=function()
self.proxy:heroWashGetBox(self.heroInfo,self.select_attr_index,boxId,function()self:onGetBox()end)end})
end function onGetBox(self)self.is_ban_button=true self:updateAttrItem()g.uiEffectUtil:playArmature("zhuangbeixilianTX","zhuangbeixilianTX",ccp(0,0),1,self.image_bg_attrwash)
AudioEngine.playEffectByID(496)self.is_ban_button=nil end
function checkLastWashId(self,index,callback)local lastWashId=self.heroInfo:getLastWashId(self.select_attr_index)
if lastWashId then local record=g.databaseManager.heroWashReader:getRowById(lastWashId)local wash_mind_level=nil
if(index==1)then wash_mind_level=self.proxy.heroWashConfig["wash_mind_level"]else wash_mind_level=self.proxy.heroWashConfig["wash_mind_level"..index]
end if record["star"]>=wash_mind_level then local data={cancelCb=nil,sureCb=callback,tip1=string.format(lang("zyl_11"),record["star"]),
tip2=nil,spendNum=0,title=lang("zyl_12"),cancelBtnText=lang("zyl_13"),sureBtnText=lang("zyl_14")}g.moduleManager.open(g.panelNameConst_TM.spendGoldPanel,data)
else callback()end else callback()end end
function onWashSaveFinish(self)self.is_ban_button=true local finish_callback=function()self:updateAttrItem()
self.is_ban_button=nil end g.uiEffectUtil:playArmature("zhuangbeixilianTX_tihuan",nil,ccp(0,0),1,self.image_bg_attrwash,nil,finish_callback)
g.uiEffectUtil:delayDoCallback(self.panel,1,function()AudioEngine.playEffectByID(497)end)g.uiEffectUtil:delayDoCallback(self.panel,40,function()AudioEngine.playEffectByID(498)end)
g.uiEffectUtil:delayDoCallback(self.panel,70,function()AudioEngine.playEffectByID(499)end)end
function onWashFinish(self)self.is_ban_button=true if(g.openTest==false)then g.alertSuspend:showAlert(string.format(lang("shen_63"),self.heroInfo:getWashCount(self.select_attr_index)))
end self:updateAttrItem()g.uiEffectUtil:playArmature("zhuangbeixilianTX","zhuangbeixilianTX",ccp(0,0),1,self.image_bg_attrwash)
AudioEngine.playEffectByID(496)self.is_ban_button=nil end
function updateUseRes(self)local wash_use=nil local use_item=nil local use_gold=nil if(self.select_attr_index==1)then
wash_use=self.proxy.heroWashConfig["wash_use"][1]use_item=self.proxy.heroWashConfig["use_item"][1]
use_gold=self.proxy.heroWashConfig["use_gold"][1]else wash_use=self.proxy.heroWashConfig["wash_use".. 2][1]
use_item=self.proxy.heroWashConfig["use_item"..self.select_attr_index][1]use_gold=self.proxy.heroWashConfig["use_gold"..self.select_attr_index][1]
end local has_num=g.mainData_TM.bagData:getNumByTempId(use_item[2])local path=require("game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(use_item[2])
if has_num>=use_item[3]or self.select_attr_index>2 then if path then self.image_cost:loadTexture(path)end
self.label_cost:setText(use_item[3])self._first_cost_type="item"else self.image_cost:loadTexture(g.priceIconFactory_TM:getPriceIconPath(wash_use[1]))
self.label_cost:setText(wash_use[3])self._first_cost_type="money"end self.img_cost2:loadTexture(g.priceIconFactory_TM:getPriceIconPath(use_gold[1]))
self.label_cost2:setText(use_gold[3])if self._select_cost_type==COST_ITEM then self.useType=self._first_cost_type
else self.useType="money"end end
function updateAttrItem(self)local last_wash_id=nil local index=nil for i=1,2 do last_wash_id=self.heroInfo:getLastWashId(self:weighProWash(i))
if(last_wash_id)then index=self:weighProWash(i)break end end index=index or self.select_attr_index self:selectAttrItem(index)
self.attr_item1:setData(self.heroInfo,self:weighProWash(1))self.attr_item2:setData(self.heroInfo,self:weighProWash(2))
self:updateLastWashAttr(last_wash_id)self:updateBox()end
function updateBox(self)if not self.isProWash then return end local index=self.select_attr_index local need=self.proxy.heroWashConfig["lucky_reward_limit"..index]
local current=g.mainData.heroWashData:getHeroWashLuckyNum(index)local boxStatus=g.mainData.heroWashData:getHeroWashBoxStatus(index)
for i=1,2 do self["box"..i]:setTouchEnabled(not boxStatus[i])self["lb_box"..i]:setText(need[i])if current<need[i]then
self["box"..i]:setBright(true)self["boxEffect"..i]:setVisible(false)else self["box"..i]:setBright(false)
if boxStatus[i]then self["box"..i]:loadTextureDisabled(string.format("%spublic_box_%s_open.png",g.resPathConst.PublicSourceBox,i+2))
self["boxEffect"..i]:setVisible(false)else self["box"..i]:loadTextureDisabled(string.format("%spublic_box_%s_full.png",g.resPathConst.PublicSourceBox,i+2))
self["boxEffect"..i]:setVisible(true)end end end self.label_lucky:setText(current)local progress=current/need[2]
self.bar:setPercent(progress*100)local time=g.mainData.heroWashData:getHeroWashWashTime(index)local currentVipLevel=tonumber(g.mainData_TM.userdata.vip or 0)
local limit=g.databaseManager.vipReader:getHeroHighWashGoldTimes(currentVipLevel)self.label_goldTip:setText(string.format(lang("translate_2814"),limit[index-2]-time))
end function updateLastWashAttr(self,last_wash_id)if(last_wash_id)then self.attr_item_wash:setVisible(true)
self.attr_item_wash:setWashId(last_wash_id)self.label_explain:setVisible(false)else self.attr_item_wash:setVisible(false)
self.label_explain:setVisible(true)end if(last_wash_id)then self.button_cancel:setVisible(true)self.button_replace:setVisible(true)
else self.button_cancel:setVisible(false)self.button_replace:setVisible(false)end end
function updateLockButton(self)if(self.heroInfo["isProtagonist"])then self.button_lock:setVisible(false)
return else self.button_lock:setVisible(true)end if not self.heroInfo:getIsLock()then self.button_lock:loadTextures("jsonUI/publicSource/button/public_button_heroxilian_lock1.png",nil,nil)
else self.button_lock:loadTextures("jsonUI/publicSource/button/public_button_heroxilian_lock2.png",nil,nil)
end end function update(self,heroInfo)self:setHeroInfo(heroInfo)end
function setHeroInfo(self,heroInfo)self.heroInfo=heroInfo if not self.heroInfo:isWashAttrOpen(3)then self.tabButtons:setDefaultSelect(self.btnWashNormal)
self:onBtnNormal()self.tabButtons:setDefaultBan({[self.btnWashPro]=function()g.alertSuspend:showAlert(lang("translate_2815"))
end})else if self.isProWash then self.tabButtons:setDefaultSelect(self.btnWashPro)self:onBtnPro()else
self.tabButtons:setDefaultSelect(self.btnWashNormal)self:onBtnNormal()end self.tabButtons:setDefaultBan({})
end if not self._select_cost_type then self._select_cost_type=COST_ITEM end self:updateAttrItem()self:updateLockButton()
end function checkHeroAvailable(self,heroInfo)return HeroProxy:ins():checkOpenWash(heroInfo)end
function onBtnNormal(self)self.isProWash=false self.proWashItems:setVisible(false)self.image_attr1:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_heroxilian_attr1"))
self.image_attr2:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_heroxilian_attr2"))
self.select_attr_index=1 self:updateAttrItem()end
function onBtnPro(self)self.isProWash=true self.proWashItems:setVisible(true)self.image_attr1:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_heroxilian_attr3"))
self.image_attr2:loadTexture(string.format("%s%s.png",g.resPathConst.PublicWordSource,"public_word_heroxilian_attr4"))
self.select_attr_index=3 self:updateAttrItem()end
function weighProWash(self,index)return index+(self.isProWash and 2 or 0)end
end end,true)
_R("game/game_TM/modules_TM/heroFormation/component/HeroYanWuSlotGroup",function(...) module(...,seeall("lib.Class"),_PS)
SLOT_NUM=4
HeroConst=_RC"HeroConst"
FormationUtil=_RT"heroFormation.FormationUtil"
UIEffectUtil=_RU"UIEffectUtil"
HeroYanWuSlot=_RT"heroFormation.component.HeroYanWuSlot"
currentPosition=nil
jsonUI=nil
updateCallback=nil
_BT(_M,"regNote",6593,"removeNote",5731)
_B(_M,"onToRedOk",5074,"onAdvanceOk",824,"onBagChange",3747,"onHeroOnOK",4561,"update",804,"updateSlot",3312,"onAddYanWu",6170,"onRemoveSpirit",2497)
function onTransferSpirit(a,b)a:onAddYanWu(b)end
_BT(_M,"ctor",3021)
_B(_M,"dispose",1288,"regSlot",7189,"createEventTable",4709,"createTabSound",3942)
_BT(_M,"checkSlots",3603,"checkSlot",5470,"setCurrentPosition",7155)
_B(_M,"slotClear",3067,"getSlot",1522,"slotAddItem",2326,"slotRemoveItem",1853)
_BT(_M,"onTouchSlot",8004)
_B(_M,"setHeroInfo",5336) end)
_R("game/game_TM/modules_TM/heroFormation/component/attr/AttrItemAttr",function(...) module(...,_SU"BaseUI",_PS)
AttrCalculateUtil=_RT"heroFormation.AttrCalculateUtil"
_B(_M,"ctor",152,"initLayout",3889)
function setHtid(a,b)
local c=g.databaseManager_TM.heroReader:getRowById(b)
for d,e in ipairs(c.show_base_attr)do
local f=g.databaseManager.affixReader:getName(e)
local h=c.base_attrs_map[e]
a:setLabel(d,f,h)
end
local i=g.databaseManager.heroInterfaceReader:getRowById(1)["tri_attr_base"]
for j=1,3 do
local k=i[j]
local l=g.databaseManager.affixReader:getName(k)
local m=c.base_attrs_map[k]or 0
a:setLabel(j+4,l,m)
end
end
_B(_M,"setLabel",5490,"update",2,"createInstance",239) _BT(_M,"setHeroInfo",7384) end)
_R("game/game_TM/modules_TM/heroFormation/component/attr/AttrItemGift",function(...) module(...,_SU"BaseUI",_PS)_titleLbl=nil
function ctor(a)a:initLayout()end
function ctor(a)a:initLayout()end
_B(_M,"initLayout",6798)
_BT(_M,"setHtid",2875)
_B(_M,"setHeroInfo",1598,"_getColor",4515,"_getGiftNum",713,"_creatLabelName",4894,"_creatLabelDes",6129)
_BT(_M,"_initGift",8377)
_B(_M,"update",2,"createInstance",239) end)
_R("game/game_TM/modules_TM/heroFormation/component/attr/AttrItemMoraleGift",function(...) module(...,seeall("game.game_TM.modules_TM.heroFormation.component.attr.AttrItemGift"),_PS)
moraleCalculateData=g.mainData_TM.heroFormationData:getMoraleCalculateData()
_B(_M,"initLayout",2419,"setHeroInfo",696) _BT(_M,"_initGift",8372) end)
_R("game/game_TM/modules_TM/heroFormation/component/attr/AttrItemSkill",function()return function(...)
module(...,seeall("ui.BaseUI"),package.seeall)_titlelabel=nil lastY_init=0 gapY_titlePanel=10
function ctor(self)self:initLayout()end
function initLayout(self)self.panel=g.baseJsonUI:new("UI_heroDetail_skill")self:addChild(self.panel)self.titlePanel=self.panel:getUIByName("Panel_4")
self._titlelabel=self.panel:getUIByName("Label_title")self._container=self.panel:getUIByName("Panel_container")
end function setHtid(self,htid)local record=g.databaseManager_TM.heroReader:getRowById(htid)self:_initSkill(record)
end function setHeroInfo(self,heroInfo)self.heroInfo=heroInfo self:_initSkill(heroInfo["record"])end
local function _getMainData(self)local gTbl=rawget(_G,"g")if type(gTbl)~="table"then return nil end
return gTbl.mainData_TM end local function _isOtherHero(heroInfo)if not heroInfo then return false end if type(heroInfo._NAME)=="string"and string.find(heroInfo._NAME,"heroOther",1,true)then
return true end return heroInfo.userInfo~=nil end local function _isOwnHero(self,mainData)if not self or not self.heroInfo or _isOtherHero(self.heroInfo)then
return false end local herosData=mainData and mainData.herosData if not(herosData and type(herosData.getHeroInfo)=="function")then
return false end local ownHero=herosData:getHeroInfo(self.heroInfo.hid)if ownHero==nil then return false
end if ownHero~=self.heroInfo and type(ownHero)=="table"and ownHero.hid~=nil then return false end return true
end function getHeroDressStoryValue(self,record)local mainData=_getMainData(self)if not _isOwnHero(self,mainData)then
return 0 end local gTbl=rawget(_G,"g")local dressStoryMgr=gTbl and gTbl.heroDressStoryManager_TM or nil
local dressId=self.heroInfo.record and self.heroInfo.record.heroStory_dress_id if not(dressStoryMgr and dressId and record)then
return 0 end if record.type==1 then return dressStoryMgr:getDressAngerBuff(dressId)end if record.type==2 then
return dressStoryMgr:getDressAttackBuff(dressId)end return 0 end
function getBrightBookValue(self,record)local mainData=_getMainData(self)local brightBookData=mainData and mainData.fashionBrightBookData
if not brightBookData or not _isOwnHero(self,mainData)or not self.heroInfo.isProtagonist or not record then
return 0 end if record.type==1 then return brightBookData:getBrightBookAngerBuff()end if record.type==2 then
return brightBookData:getBrightBookAttackBuff()end return 0 end
function getSkillValue(self,str,skill_id)local s="function fun(level,hero_level,hero_progress_level) local data %s return data end return fun"
s=string.format(s,str)local fun=loadstring(s)()if(self.heroInfo)then return fun(self.heroInfo:getSkillLevel(skill_id),self.heroInfo["level"],self.heroInfo["evolve_level"])
else return fun(1,1,0)end end
function getSkillDes(self,record)local lenth=#record["des_replace"]local des=record["desc"]for index,str in ipairs(record["des_replace"])do
local value=self:getSkillValue(str,record["id"])if index==1 then value=value+self:getHeroDressStoryValue(record)+self:getBrightBookValue(record)
end local pattern="%[data"..index.."%]"des=string.gsub(des,pattern,value)end return des end
function getDarkGoldHeroJointSkillDes(self,record)local mainData=_getMainData(self)local jointSkillData=_isOwnHero(self,mainData)and mainData and mainData.jointSkillData or nil
local jointSkillItem=jointSkillData and self.heroInfo and jointSkillData:getJointSkillItem2(self.heroInfo.htid)or nil
if jointSkillItem and jointSkillItem.isActivate and jointSkillItem.progress_rank then local increment,type=jointSkillItem:getAngryAtkUp()
local angryAtks=record.attribute_init local angryAtk for _,v in ipairs(angryAtks)do if v[1]==type then angryAtk=v[2]break end
end if not angryAtk then Logger.showFatal(string.format("未找到伤害类型%s",type))end angryAtk=angryAtk+increment
local des=record["desc"]des=string.gsub(des,"%[data1%]",angryAtk/100+self:getHeroDressStoryValue(record)+self:getBrightBookValue(record))
local perUp=jointSkillItem:getPercentageUp()local perStr=record["des_replace2"][1]local s="local data2;%s;return data2"
if perStr then s=string.format(s,perStr)local per=loadstring(s)()if perUp and perUp>0 then per=per+perUp/100
end des=string.gsub(des,"%[data2%]",per)end for index,str in ipairs(record["des_replace"])do local value=self:getSkillValue(str,record["id"])
local pattern="%[data"..index.."%]"des=string.gsub(des,pattern,value)end return des else return self:getSkillDes(record)
end end function _initSkill(self,data)self._container:removeAllChildrenWithCleanup(true)local lastY=self.lastY_init
local DESCX=105 local NAMEX=50 local FONT_SIZE=22 local gap_right=15 local common_skill=data["com_atk"]
local angry_skill=data["angry_atk"]if(self.heroInfo)then common_skill=self.heroInfo:getCommonSkill()
angry_skill=self.heroInfo:getAngrySkill()end local img=ImageView:create()img:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_nu"))
self._container:addChild(img)img:setAnchorPoint(ccp(0,0.5))local record=g.databaseManager.skillReader:getRowById(angry_skill)
local name=string.format("[%s]",record.name)local desc if self.heroInfo and self.heroInfo:isDarkGoldMax()then
desc=self:getDarkGoldHeroJointSkillDes(record)else desc=self:getSkillDes(record)end local str1=string.format("<tp=1,c=bfa275,fs=22,><>%s %s@|",name,desc)
local tRich,defProp=g.richTextUtil:hypertextToTable(str1)self._desclabel=g.richTextUtil:createRichTextFromTable(tRich,CCSize(self._container:getSize().width-NAMEX-gap_right,0),defProp)
self._desclabel:setAnchorPoint(ccp(0,0))self._container:addChild(self._desclabel)lastY=lastY+self._desclabel:getTextHeight()+10
self._desclabel:setPosition(ccp(NAMEX,lastY))img:setPositionY(lastY-FONT_SIZE/2)img=ImageView:create()img:loadTexture(string.format("%s%s.png",g.resPathConst.PublicSourceIcon,"public_icon_pu"))
self._container:addChild(img)img:setAnchorPoint(ccp(0,0.5))lastY=lastY+5 if lastY<50 then lastY=50 end
record=g.databaseManager.skillReader:getRowById(common_skill)desc=self:getSkillDes(record)str1=string.format("<tp=1,c=bfa275,fs=22,><>[%s] %s@|",record["name"],desc)
tRich,defProp=g.richTextUtil:hypertextToTable(str1)self._desclabel=g.richTextUtil:createRichTextFromTable(tRich,CCSize(self._container:getSize().width-NAMEX-gap_right,0),defProp)
self._desclabel:setAnchorPoint(ccp(0,0))self._container:addChild(self._desclabel)lastY=lastY+self._desclabel:getTextHeight()+5
self._desclabel:setPosition(ccp(NAMEX,lastY))img:setPositionY(lastY-FONT_SIZE/2)lastY=lastY+self.gapY_titlePanel
self.titlePanel:setPositionY(lastY)local dis=10 self:setSize(CCSize(self.panel:getSize().width,lastY+self.titlePanel:getSize().height+dis))
end function update(self)end function createInstance(options)return Layout:create()end
end end,true)
_R("game/game_TM/modules_TM/heroFormation/component/attr/HeroAngrySkill",function(...) module(...,_SU"BaseUI",_PS)
_titlelabel=nil
BaseSkillIcon=_RS"icon.BaseSkillIcon"
_B(_M,"ctor",152,"initLayout",5536)
_BT(_M,"setHtid",2684)
_B(_M,"setHeroInfo",1834,"getSkillValue",6263,"getSkillDes",6081,"update",2,"createInstance",239) _BT(_M,"_initSkill",8306) end)
_R("game/game_TM/modules_TM/heroFormation/component/attr/HeroAttrUIAdapter",function(...) module(...,seeall("lib.Class"),_PS)
AttrItemExp=_RT"heroFormation.component.attr.AttrItemExp"
AttrItemAttr=_RT"heroFormation.component.attr.AttrItemAttr"
AttrItemSkill=_RT"heroFormation.component.attr.AttrItemSkill"
AttrItemGift=_RT"heroFormation.component.attr.AttrItemGift"
AttrItemDes=_RT"heroFormation.component.attr.AttrItemDes"
AttrItemUnion=_RT"heroFormation.component.attr.AttrItemUnion"
AttrItemAura=_RT"heroFormation.component.attr.AttrItemAura"
AttrItemAwake=_RT"heroFormation.component.attr.AttrItemAwake"
AttrItemDestinyGift=_RT"heroFormation.component.attr.AttrItemDestinyGift"
AttrItemDestinyDes=_RT"heroFormation.component.attr.AttrItemDestinyDes"
AttrItemAwakeGift=_RT"heroFormation.component.attr.AttrItemAwakeGift"
AttrItemUpgradeGift=_RT"heroFormation.component.attr.AttrItemUpgradeGift"
AttrItemGoldGift=_RT"heroFormation.component.attr.AttrItemGoldGift"
AttrItemDarkGoldGift=_RT"heroFormation.component.attr.AttrItemDarkGoldGift"
AttrItemPurpleGoldGift=_RT"heroFormation.component.attr.AttrItemPurpleGoldGift"
HeroColorGoldAttrItemGift=_RT"heroColorGold.component.HeroColorGoldAttrItemGift"
HeroTrayGoldAttrItemGift=_RT"heroTrayGold.component.HeroTrayGoldAttrItemGift"
HeroGildGoldAttrItemGift=_RT"heroGildGold.component.HeroGildGoldAttrItemGift"
AttrItemMoraleGift=_RT"heroFormation.component.attr.AttrItemMoraleGift"
UIEffectUtil=_RU"UIEffectUtil"
shouzhizhiyinTX="heroDetail/shouzhizhiyinTX"
HeroProxy=_RT"hero.HeroProxy"
height=nil
height_union=nil
item_list=nil
_B(_M,"ctor",152,"initLayout",5844)
_BT(_M,"parseEffectConfig",6968)
_B(_M,"playEffect",5788)
function getClassList(a)
local b={}
if a.heroInfo:isCanUpGildGold()and a.heroInfo:isTrayGoldMax()then
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift,AttrItemAwakeGift,AttrItemGoldGift,AttrItemDarkGoldGift,AttrItemPurpleGoldGift,HeroColorGoldAttrItemGift,HeroTrayGoldAttrItemGift,HeroGildGoldAttrItemGift}
elseif a.heroInfo:isCanUpTrayGold()and a.heroInfo:isColorGoldMax()then
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift,AttrItemAwakeGift,AttrItemGoldGift,AttrItemDarkGoldGift,AttrItemPurpleGoldGift,HeroColorGoldAttrItemGift,HeroTrayGoldAttrItemGift}
elseif a.heroInfo:isCanUpColorGold()and a.heroInfo:isPurpleGoldMax()and a.heroInfo.record.hero_colorGold_open2~=1 then
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift,AttrItemAwakeGift,AttrItemGoldGift,AttrItemDarkGoldGift,AttrItemPurpleGoldGift,HeroColorGoldAttrItemGift}
elseif a.heroInfo:isCanUpPurpleGold()then
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift,AttrItemAwakeGift,AttrItemGoldGift,AttrItemDarkGoldGift,AttrItemPurpleGoldGift}
elseif a.heroInfo:isCanUpDarkGold()then
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift,AttrItemAwakeGift,AttrItemGoldGift,AttrItemDarkGoldGift}
elseif a.heroInfo:isCanUpGold()then
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift,AttrItemAwakeGift,AttrItemGoldGift}
elseif(g.mainData_TM.userdata:isOpenHeroAwake()and a.heroInfo["record"]["hero_awake_open"]==1)then
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift,AttrItemAwakeGift}
else
b={AttrItemAttr,AttrItemSkill,AttrItemAwake,AttrItemUnion,AttrItemGift}
end
if#a.heroInfo["record"]["aura_id"]>0 then
table.insert(b,AttrItemAura)
end
if(#a.heroInfo.record["upgrade_gift"]>0)then
table.insert(b,AttrItemUpgradeGift)
end
local c={AttrItemDestinyDes,AttrItemDes}
for d,e in ipairs(c)do
table.insert(b,e)
end
return b
end
_B(_M,"setHeroInfo",4293,"pushBackItem",3503)
function setHtid(a,b,c)
local d=g.databaseManager_TM.heroReader:getRowById(b)
local e=AttrItemAttr:new()
e:setHtid(b)
a.listView:pushBackCustomItem(e)
local f=AttrItemSkill:new()
f:setHtid(b)
a.listView:pushBackCustomItem(f)
if(d["awake_arm"][1])then
local h=AttrItemAwake:new()
h:setRecord(d)
a.listView:pushBackCustomItem(h)
a.height=a.height+h:getSize().height
end
local i=#d["union_hero_id"]
+#d["union_arm_id"]
if(i>0)then
local j=AttrItemUnion:new()
j:setRecord(d)
a.listView:pushBackCustomItem(j)
end
if#d["aura_id"]>0 then
local k=AttrItemAura:new()
k:setRecord(d)
a.listView:pushBackCustomItem(k)
end
if(a:isHaveGift(d))then
local l=AttrItemGift:new()
l:setHtid(b)
a.listView:pushBackCustomItem(l)
end
if(g.mainData_TM.userdata:isOpenHeroAwake()and d["hero_awake_open"]==1)then
local m=AttrItemAwakeGift:new()
m:setHtid(b)
a.listView:pushBackCustomItem(m)
end
if(g.mainData_TM.userdata:isOpenHeroGold()and d["hero_gold_open"]==1)then
local n=AttrItemGoldGift:new()
n:setHtid(b)
a.listView:pushBackCustomItem(n)
end
if(g.mainData_TM.userdata:isOpenHeroGold()and d["hero_darkGold_open"]==1 and c and c>=8)then
local o=AttrItemDarkGoldGift:new()
o:setHtid(b)
a.listView:pushBackCustomItem(o)
end
if(g.mainData_TM.userdata:isOpenHeroGold()and d["hero_purpleGold_open"]==1 and c and c>=9)then
local p=AttrItemPurpleGoldGift:new()
p:setHtid(b)
a.listView:pushBackCustomItem(p)
end
if(g.mainData_TM.userdata:isOpenHeroGold()and d["hero_colorGold_open"]==1 and c and c>=10)then
local q=HeroColorGoldAttrItemGift:new()
q:setHeroInfo({record=d,colorGoldGifts={}})
a.listView:pushBackCustomItem(q)
end
if(g.mainData_TM.userdata:isOpenHeroGold()and d["hero_trayGold_open"]==1 and c and c>=11)then
local r=HeroTrayGoldAttrItemGift:new()
r:setHeroInfo({record=d,trayGoldGifts={}})
a.listView:pushBackCustomItem(r)
end
if(g.mainData_TM.userdata:isOpenHeroGold()and d["hero_gildGold_open"]==1 and c and c>=12)then
local s=HeroGildGoldAttrItemGift:new()
s:setHeroInfo({record=d,gildGoldGifts={}})
a.listView:pushBackCustomItem(s)
end
local t=AttrItemDes:new()
t:setHtid(b)
a.listView:pushBackCustomItem(t)
end
_B(_M,"isHaveGift",3509,"update",4644,"checkHeroAvailable",102,"dispose",2517)
function getGuideBtn(a)return a.listView end end)
_R("game/game_TM/modules_TM/heroFormation/component/attr/HeroStarGift",function(...) module(...,seeall("lib.Class"),_PS)
_B(_M,"dispose",224,"ctor",1015,"initLayout",6051)
_BT(_M,"setHtid",2876)
_B(_M,"setHeroInfo",2769,"createInstance",239) _BT(_M,"initGift",8312) end)
_R("game/game_TM/modules_TM/heroFormation/HeroEvaluateInputPanel",function()return function(...)
module(...,seeall("ui.BasePanel"),package.seeall)HeroProxy=require("game.game_TM.modules_TM.hero.HeroProxy")
EditBox=require("ui.EditBox")maxLength=40
function ctor(self,options,args)super.ctor(self)self.htid=args["htid"]self.callback=args["callback"]self.proxy=HeroProxy:ins()
self:initLayout()self:setOutSideClose(true)end
function initLayout(self)self.panel=g.baseJsonUI:new("UI_heroDetail_shuru")self:addWidget(self.panel)self.panel:getUIByName("Image_bg"):setTouchEnabled(true)
self.panel:getUIByName("Label_content"):setVisible(false)self.panel:getUIByName("Button_send"):enableTitleStroke(ccc3(0x82,0x3d,0x0f),1,true)
self.panel:getUIByName("Button_send"):setTitleOffsetPosition(ccp(0,2))self.panel:addEvent(self:createEventTable())
self.panel:addTouchBeginSoundMap(self:createTabSound())self.image_head=self.panel:getUIByName("Image_head")
local dress_id=tonumber(g.mainData_TM.userdata.dress_id)local record=(dress_id and dress_id>0)and g.databaseManager_TM.fashionReader:getRowById(dress_id)or nil
if record and record["barrage_head"]and record["barrage_head"][g.mainData_TM.userdata.sex]then local path=string.format("%sbarrage/%s.png",g.resPathConst.Icon,record["barrage_head"][g.mainData_TM.userdata.sex])
self.image_head:loadTexture(path)end self:createInputBox()end
function createInputBox(self)local inputBoxBg=string.format("%sbg/public_bg_inputBg.png",g.resPathConst.PublicSource)
self.inputBox=EditBox:new(CCSizeMake(330,120),nil,true)self.inputBox:setPosition(ccp(4,-1))self.inputBox:setAnchorPoint(ccp(0.5,0.5))
self.inputBox:setPlaceHolder(lang("heroFormation_25"))self.inputBox:setText("")self.inputBox:setFont("FZY4JW--GB1-0.ttf",24)
self.inputBox:setFontColor(ccc3(0xff,0xc8,0x5c))self.inputBox:setMaxLength(20)self.inputBox:setInputMode(kEditBoxInputModeSingleLine)
self.inputBox:setReturnType(kKeyboardReturnTypeSend)self.inputBox:setTouchPriority(self:getTouchPriority())
self.panel:getUIByName("Image_contentBg"):addNode(self.inputBox)end
function createEventTable(self)local t={}t["Button_send"]=function()self:onButtonSend()end return t end
function createTabSound(self)local tab={}tab["Button_send"]=2 return tab end
function onButtonSend(self)local str=self.inputBox:getText()if(str=="")then g.alertSuspend:showAlert(lang("heroFormation_26"))
return end if not g.stringUtil.utfStrCheck(str)then g.alertSuspend:showAlert(lang("heroFormation_27"))
return end self.proxy:sendDoEvaluate(self.htid,str,self.callback)AudioEngine.playEffectByID(479)self:close()
end function setTouchPriorityForSelf(self,priority)super.setTouchPriorityForSelf(self,priority)if self.inputBox then
self.inputBox:setTouchPriority(self:getTouchPriority()-1)end end
function getName(self)return g.panelNameConst_TM.heroEvaluateInput end
end end,true)
_R("game/game_TM/modules_TM/heroFormation/component/HeroWashAutoResultPanel",function()return function(...)
module(...,seeall("ui.BasePanel"),package.seeall)
function ctor(self,options,args)super.ctor(self)self.ret=args self:initLayout()self:setOutSideClose(true)
end function initLayout(self)self.panel=g.baseJsonUI:new("UI_heroDetail_autowash_result")self:addWidget(self.panel)
self.panel:getUIByName("Label_desc4"):setText(string.format(lang("translate_1025"),self.ret["washNum"]))
self.panel:getUIByName("Label_name"):setText(string.format(lang("translate_1025"),self.ret["washNum"]))
local record=g.databaseManager.heroWashReader:getRowById(self.ret["lastWashId"])self.panel:getUIByName("Label_star"):setText(record["star"])
self.panel:getUIByName("Label_name"):setText(string.format("%s+%s",record["name"],self:getAttrValue(record)))
local color=ccc3(g.qualityColourConst.getColourByQualityId(record["quality"]))self.panel:getUIByName("Label_star"):setColor(color)
self.panel:getUIByName("Label_name"):setColor(color)for i=1,2 do self["panel_cost"..i]=self.panel:getUIByName("Panel_cost"..i)
self["label_cost"..i]=self.panel:getUIByName("Label_cost"..i)self["Image_cost"..i]=self.panel:getUIByName("Image_cost"..i)
end self.panel_cost1:setVisible(false)self.panel_cost2:setVisible(false)for index,info in pairs(self.ret["cost"])do
self["panel_cost"..index]:setVisible(true)local type,id,num=info[1],info[2],info[3]if(type==4)then local path=require("game.struct.itemIcon.BaseItemIcon").resolveSmallIconPath(id)
if path then self["Image_cost"..index]:loadTexture(path)end self["label_cost"..index]:setText(num)else
self["Image_cost"..index]:loadTexture(g.priceIconFactory_TM:getPriceIconPath(type))self["label_cost"..index]:setText(num)
end end end function getAttrValue(self,washData)if#washData["attr"]>0 then return g.databaseManager.affixReader:getShowValue(washData["attr"][1][1],washData["attr"][1][2])
end if#washData["per_attr"]>0 then return string.format("%s%%",washData["per_attr"][1][2]/100)end end
function getName(self)return g.panelNameConst_TM.heroWashAutoResultPanel end
end end,true)
