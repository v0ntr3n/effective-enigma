module(..., seeall("lib.Class"), package.seeall)
AttrConst = require("game.consts.AttrConst")
key_list = {
  1,
  2,
  3,
  4,
  5,
  9,
  32,
  33,
  55,
  56,
  94,
  95,
  96,
  97,
  98,
  99,
  100,
  101,
  170,
  171,
  175,
  176,
  177,
  178,
  179
}
function getAttr(a, b, c)
  local d
  local e
  local f
  local h
  local i
  local j
  local k
  local l
  local m
  if b.formationPos then
    d = g.mainData.heroFormationData:getArmInfo(b.formationPos)
    e = g.mainData.heroFormationData:getSpiritInfo(b.formationPos)
    f = g.mainData.heroFormationData:getYanWuInfo(b.formationPos)
    h = g.mainData.heroFormationData:getSoulStoneInfo(b.formationPos)
    i = g.mainData.heroFormationData:getBrochureInfo(b.formationPos)
    j = g.mainData.heroFormationData:getBingFuInfo(b.formationPos)
    k = g.mainData.heroFormationData:getSoulSkillInfo(b.formationPos)
    bingShuInfo = g.mainData.heroFormationData:getBingShuInfo(b.formationPos)
    soulJadeInfo = g.mainData.heroFormationData:getSoulJadeInfo(b.formationPos)
    skinInfo = g.mainData.heroFormationData:getSkinInfo(b.formationPos)
    l = g.mainData.jointSkillData:getJointSkillItem(b.htid)
    m = g.mainData.heroFormationData:getMoraleCalculateData()
    beautyData = g.mainData.beautyData
  end
  local n = AttrConst.per_add_map[c]
  local o = b:getAttr(c)
  o = o + g.mainData.heroTitleData:getEquipAttr(b.record.prototype, c)
  if d then
    o = o + d:getAttr(c) + a:getGiftAddAllAttr(c, b.record)
    o = o + e:getAttr(c)
    o = o + f:getAttr(c)
    o = o + h:getAttr(c)
    o = o + i:getAttr(c)
    o = o + j:getAttr(c)
    o = o + bingShuInfo:getAttr(c)
    o = o + k:getAttr(c)
    o = o + soulJadeInfo:getAttr(c)
    o = o + skinInfo:getAttr(c)
    if l then
      o = o + l:getAttr(c) * (g.mainData.halidomData:getSystemAttr(17) / 10000 + 1)
    end
    local p = a._teamAttrCache and a._teamAttrCache.base[c]
    if p == nil then
      p = m:getAttr(c) + g.mainData.astrolabeData:getAttr(c)
      p = p + a:getFashionBookAttr(c)
      p = p + a:getPetBookAttr(c)
      p = p + a:getGodArmBookAttr(c)
      p = p + a:getBuddyAddAllAttr(c)
      p = p + g.mainData.heroFormationData:getEncourageAttr(c)
      p = p + a:getGodArmWashGroupAttr(c)
      p = p + a:getMasterGongMingAttr(c)
      p = p + g.mainData.heroFormationData:getCounsellorInfoAddAttr(c)
      p = p + g.mainData.heroFormationData:getGodAnimalAddAttr(c)
      p = p + g.mainData.heroFormationData:getTopAnimalAddAttr(c)
      p = p + g.mainData.heroFormationData:getAttrSoulSkillGiftAddAll(c)
      p = p + a:getGodAnimalBookAttr(c)
      p = p + a:getHeroDressBookAttr(c, b)
      p = p + a:getStoryHeroDressBookAttr(c, b)
      p = p + a:getFamousHeroBookAttr(c, b)
      p = p + a:getCollectionUnlockAttr(c, b)
      p = p + a:getQuarterAttr(c, b)
      p = p + g.mainData.starSoulData:getHeroAttr(c)
      p = p + g.mainData.playerTitleData:getAttr(c)
      p = p + g.mainData.spiritBookData:getAttr(c)
      p = p + a:getHeroLegendBookAttr(c)
      p = p + a:getBrochureUpgradeAttr(c)
      p = p + g.mainData.heroFormationData:getAttrPetGiftAddAll(c)
      p = p + a:getHalidomAttr(c)
      p = p + a:getStatueAttr(c)
      p = p + g.mainData.heroFormationData:getHeroGoldAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getHeroDarkGoldAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getHeroPurpleGoldAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getHeroColorGoldAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getHeroTrayGoldAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getHeroGildGoldAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getHeroIronGoldAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getBingShuProgressAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getArmGoldAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getArmDarkGoldAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getArmPurpleGoldAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getArmColorGoldAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getArmTrayGoldAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getArmGildGoldAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getArmIronGoldAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getArmPurpleGoldSuitAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getHeroAuraAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getFurnaceAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getSoulStoneAttrAddAll(c)
      p = p + g.mainData.heroFormationData:getSoulJadeAttrAddAll(c)
      p = p + a:getHeroTitleAttr(b, c)
      p = p + g.mainData.bingFuData:getAttr(c) * (g.mainData.halidomData:getSystemAttr(13) / 10000 + 1)
      p = p + a:getBingFuBookAttr(c)
      p = p + a:getAttrBrochureGiftAddAll(c)
      p = p + a:getJobAttr(c)
      p = p + beautyData:getAttr(c)
      p = p + g.mainData.beautyTokenData:getAttr(c)
      p = p + a:getHunshiTechAttr(c)
      p = p + a:getEquipmentStoreAttr(c)
      p = p + g.mainData.fashionBrightBookData:getAttr(c)
      p = p + g.mainData.generalBookData:getAttr(c)
      p = p + g.mainData.ployData:getAttr(c)
      p = p + a:getSkinStarAllAttr(c)
      p = p + g.mainData.greatSealData:getAttr(c)
      p = p + g.mainData.jointSkillData:getAttr(c)
      if a._teamAttrCache then
        a._teamAttrCache.base[c] = p
      end
    end
    o = o + p
  end
  if b.isProtagonist then
    o = o + g.mainData.astrolabeData:getMajorAttr(c) + a:getFashionAttr(c) + g.mainData.starSoulData:getMajorAttr(c) + g.mainData.playerTitleData:getMainHeroAttr(c)
  end
  local q = 1
  if n then
    q = b:getAttr(n) / 10000 + 1
    q = q + g.mainData.heroTitleData:getEquipAttr(b.record.prototype, n) / 10000
    if d then
      q = q + d:getAttr(n) / 10000 + a:getGiftAddAllAttr(n, b.record) / 10000
      q = q + e:getAttr(n) / 10000
      q = q + f:getAttr(n) / 10000
      q = q + h:getAttr(n) / 10000
      q = q + i:getAttr(n) / 10000
      q = q + j:getAttr(n) / 10000
      q = q + bingShuInfo:getAttr(n) / 10000
      q = q + k:getAttr(n) / 10000
      q = q + soulJadeInfo:getAttr(n) / 10000
      q = q + skinInfo:getAttr(n) / 10000
      if l then
        q = q + l:getAttr(n) / 10000
      end
      local r = a._teamAttrCache and a._teamAttrCache.per[n]
      if r == nil then
        r = m:getAttr(n) / 10000 + g.mainData.astrolabeData:getAttr(n) / 10000
        r = r + a:getFashionBookAttr(n) / 10000
        r = r + a:getPetBookAttr(n) / 10000
        r = r + a:getGodArmBookAttr(n) / 10000
        r = r + g.mainData.heroFormationData:getEncourageAttr(n) / 10000
        r = r + a:getGodArmWashGroupAttr(n) / 10000
        r = r + a:getMasterGongMingAttr(n) / 10000
        r = r + g.mainData.heroFormationData:getCounsellorInfoAddAttr(n) / 10000
        r = r + g.mainData.heroFormationData:getGodAnimalAddAttr(n) / 10000
        r = r + g.mainData.heroFormationData:getTopAnimalAddAttr(n) / 10000
        r = r + g.mainData.heroFormationData:getAttrSoulSkillGiftAddAll(n) / 10000
        r = r + a:getGodAnimalBookAttr(n) / 10000
        r = r + a:getHeroDressBookAttr(n, b) / 10000
        r = r + a:getStoryHeroDressBookAttr(n, b) / 10000
        r = r + a:getFamousHeroBookAttr(n, b) / 10000
        r = r + a:getCollectionUnlockAttr(n, b) / 10000
        r = r + a:getQuarterAttr(n, b) / 10000
        r = r + g.mainData.starSoulData:getHeroAttr(n) / 10000
        r = r + g.mainData.playerTitleData:getAttr(n) / 10000
        r = r + g.mainData.spiritBookData:getAttr(n) / 10000
        r = r + a:getBrochureUpgradeAttr(n) / 10000
        r = r + g.mainData.heroFormationData:getAttrPetGiftAddAll(n) / 10000
        r = r + a:getHalidomAttr(n) / 10000
        r = r + a:getStatueAttr(n) / 10000
        r = r + g.mainData.heroFormationData:getHeroGoldAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getHeroDarkGoldAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getHeroPurpleGoldAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getHeroColorGoldAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getHeroTrayGoldAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getHeroGildGoldAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getHeroIronGoldAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getBingShuProgressAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getArmGoldAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getArmDarkGoldAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getArmPurpleGoldAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getArmColorGoldAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getArmTrayGoldAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getArmGildGoldAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getArmIronGoldAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getArmPurpleGoldSuitAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getHeroAuraAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getFurnaceAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getSoulStoneAttrAddAll(n) / 10000
        r = r + g.mainData.heroFormationData:getSoulJadeAttrAddAll(n) / 10000
        r = r + a:getHeroTitleAttr(b, n) / 10000
        r = r + g.mainData.bingFuData:getAttr(n) / 10000
        r = r + a:getBingFuBookAttr(n) / 10000
        r = r + a:getAttrBrochureGiftAddAll(n) / 10000
        r = r + a:getJobAttr(n) / 10000
        r = r + beautyData:getAttr(n) / 10000
        r = r + g.mainData.beautyTokenData:getAttr(n) / 10000
        r = r + a:getHunshiTechAttr(n) / 10000
        r = r + a:getEquipmentStoreAttr(n) / 10000
        r = r + g.mainData.fashionBrightBookData:getAttr(n) / 10000
        r = r + g.mainData.generalBookData:getAttr(n) / 10000
        r = r + g.mainData.ployData:getAttr(n) / 10000
        r = r + a:getSkinStarAllAttr(n) / 10000
        r = r + g.mainData.greatSealData:getAttr(n) / 10000
        r = r + g.mainData.jointSkillData:getAttr(n) / 10000
        if a._teamAttrCache then
          a._teamAttrCache.per[n] = r
        end
      end
      q = q + r
    end
    if b.isProtagonist then
      q = q + g.mainData.astrolabeData:getMajorAttr(n) / 10000 + a:getFashionAttr(n) / 10000 + g.mainData.starSoulData:getMajorAttr(n) / 10000 + g.mainData.playerTitleData:getMainHeroAttr(n) / 10000
    end
  end
  local s = 0
  local t = AttrConst.per_final_map[c]
  if t then
    s = b:getAttr(t)
    s = s + g.mainData.heroTitleData:getEquipAttr(b.record.prototype, t)
    if d then
      s = s + d:getAttr(t) + a:getGiftAddAllAttr(t, b.record)
      s = s + i:getAttr(t)
      s = s + j:getAttr(t)
      s = s + f:getAttr(t)
      s = s + h:getAttr(t)
      s = s + bingShuInfo:getAttr(t)
      s = s + k:getAttr(t)
      s = s + soulJadeInfo:getAttr(t)
      s = s + skinInfo:getAttr(t)
      s = s + g.mainData.heroFormationData.formationBookInfo:getAttr(b.hid, t)
      if l then
        s = s + l:getAttr(t) * (g.mainData.halidomData:getSystemAttr(17) / 10000 + 1)
      end
      local u = a._teamAttrCache and a._teamAttrCache.final[t]
      if u == nil then
        u = m:getAttr(t)
        u = u + g.mainData.heroFormationData:getCounsellorInfoAddAttr(t)
        u = u + g.mainData.heroFormationData:getGodAnimalAddAttr(t)
        u = u + g.mainData.heroFormationData:getTopAnimalAddAttr(t)
        u = u + g.mainData.heroFormationData:getAttrSoulSkillGiftAddAll(t)
        u = u + a:getGodAnimalBookAttr(t)
        u = u + a:getHeroDressBookAttr(t, b)
        u = u + a:getStoryHeroDressBookAttr(t, b)
        u = u + a:getFamousHeroBookAttr(t, b)
        u = u + a:getCollectionUnlockAttr(t, b)
        u = u + a:getQuarterAttr(t, b)
        u = u + g.mainData.starSoulData:getHeroAttr(t)
        u = u + g.mainData.heroFormationData:getAttrProtectionAddall(t)
        u = u + g.mainData.playerTitleData:getAttr(t)
        u = u + g.mainData.spiritBookData:getAttr(t)
        u = u + a:getHeroLegendBookAttr(t)
        u = u + a:getMasterGongMingAttr(t)
        u = u + a:getBrochureUpgradeAttr(t)
        u = u + g.mainData.heroFormationData:getAttrPetGiftAddAll(t)
        u = u + a:getGodArmBookAttr(t)
        u = u + a:getHalidomAttr(t)
        u = u + a:getStatueAttr(t)
        u = u + g.mainData.heroFormationData:getHeroGoldAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getHeroDarkGoldAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getHeroPurpleGoldAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getHeroColorGoldAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getHeroTrayGoldAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getHeroGildGoldAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getHeroIronGoldAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getBingShuProgressAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getArmGoldAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getArmDarkGoldAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getArmPurpleGoldAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getArmColorGoldAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getArmTrayGoldAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getArmGildGoldAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getArmIronGoldAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getArmPurpleGoldSuitAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getHeroAuraAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getFurnaceAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getSoulStoneAttrAddAll(t)
        u = u + g.mainData.heroFormationData:getSoulJadeAttrAddAll(t)
        u = u + a:getHeroTitleAttr(b, t)
        u = u + a:getBuddyAddAllAttr(t)
        u = u + g.mainData.bingFuData:getAttr(t) * (g.mainData.halidomData:getSystemAttr(13) / 10000 + 1)
        u = u + a:getAttrBrochureGiftAddAll(t)
        u = u + a:getJobAttr(t)
        u = u + beautyData:getAttr(t)
        u = u + g.mainData.beautyTokenData:getAttr(t)
        u = u + a:getHunshiTechAttr(t)
        u = u + a:getEquipmentStoreAttr(t)
        u = u + g.mainData.fashionBrightBookData:getAttr(t)
        u = u + g.mainData.generalBookData:getAttr(t)
        u = u + g.mainData.ployData:getAttr(t)
        u = u + a:getSkinStarAllAttr(t)
        u = u + g.mainData.greatSealData:getAttr(t)
        u = u + g.mainData.jointSkillData:getAttr(t)
        if a._teamAttrCache then
          a._teamAttrCache.final[t] = u
        end
      end
      s = s + u
    end
    if b.isProtagonist then
      s = s + g.mainData.starSoulData:getMajorAttr(t) + g.mainData.playerTitleData:getMainHeroAttr(t)
    end
  end
  local v = 1
  local w = AttrConst.percent_final_map[c]
  if w then
    v = b:getAttr(w) / 10000 + 1
    v = v + g.mainData.heroTitleData:getEquipAttr(b.record.prototype, w) / 10000
    if d then
      v = v + d:getAttr(w) / 10000 + a:getGiftAddAllAttr(w, b.record) / 10000
      v = v + e:getAttr(w) / 10000
      v = v + f:getAttr(w) / 10000
      v = v + h:getAttr(w) / 10000
      v = v + i:getAttr(w) / 10000
      v = v + j:getAttr(w) / 10000
      v = v + bingShuInfo:getAttr(w) / 10000
      v = v + k:getAttr(w) / 10000
      v = v + soulJadeInfo:getAttr(w) / 10000
      v = v + skinInfo:getAttr(w) / 10000
      if l then
        v = v + l:getAttr(w) / 10000
      end
      local x = a._teamAttrCache and a._teamAttrCache.per_final[w]
      if x == nil then
        x = m:getAttr(w) / 10000 + g.mainData.astrolabeData:getAttr(w) / 10000
        x = x + a:getFashionBookAttr(w) / 10000
        x = x + a:getPetBookAttr(w) / 10000
        x = x + a:getGodArmBookAttr(w) / 10000
        x = x + g.mainData.heroFormationData:getEncourageAttr(w) / 10000
        x = x + a:getGodArmWashGroupAttr(w) / 10000
        x = x + a:getMasterGongMingAttr(w) / 10000
        x = x + g.mainData.heroFormationData:getCounsellorInfoAddAttr(w) / 10000
        x = x + g.mainData.heroFormationData:getGodAnimalAddAttr(w) / 10000
        x = x + g.mainData.heroFormationData:getTopAnimalAddAttr(w) / 10000
        x = x + g.mainData.heroFormationData:getAttrSoulSkillGiftAddAll(w) / 10000
        x = x + a:getGodAnimalBookAttr(w) / 10000
        x = x + a:getHeroDressBookAttr(w, b) / 10000
        x = x + a:getStoryHeroDressBookAttr(w, b) / 10000
        x = x + a:getFamousHeroBookAttr(w, b) / 10000
        x = x + a:getCollectionUnlockAttr(w, b) / 10000
        x = x + a:getQuarterAttr(w, b) / 10000
        x = x + g.mainData.starSoulData:getHeroAttr(w) / 10000
        x = x + g.mainData.playerTitleData:getAttr(w) / 10000
        x = x + g.mainData.spiritBookData:getAttr(w) / 10000
        x = x + a:getBrochureUpgradeAttr(w) / 10000
        x = x + g.mainData.heroFormationData:getAttrPetGiftAddAll(w) / 10000
        x = x + a:getHalidomAttr(w) / 10000
        x = x + a:getStatueAttr(w) / 10000
        x = x + g.mainData.heroFormationData:getHeroGoldAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getHeroDarkGoldAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getHeroPurpleGoldAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getHeroColorGoldAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getHeroTrayGoldAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getHeroGildGoldAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getHeroIronGoldAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getBingShuProgressAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getArmGoldAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getArmDarkGoldAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getArmPurpleGoldAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getArmColorGoldAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getArmTrayGoldAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getArmGildGoldAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getArmIronGoldAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getArmPurpleGoldSuitAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getHeroAuraAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getFurnaceAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getSoulStoneAttrAddAll(w) / 10000
        x = x + g.mainData.heroFormationData:getSoulJadeAttrAddAll(w) / 10000
        x = x + a:getHeroTitleAttr(b, w) / 10000
        x = x + g.mainData.bingFuData:getAttr(w) / 10000
        x = x + a:getBingFuBookAttr(w) / 10000
        x = x + a:getAttrBrochureGiftAddAll(w) / 10000
        x = x + a:getJobAttr(w) / 10000
        x = x + beautyData:getAttr(w) / 10000
        x = x + g.mainData.beautyTokenData:getAttr(w) / 10000
        x = x + a:getHunshiTechAttr(w) / 10000
        x = x + a:getEquipmentStoreAttr(w) / 10000
        x = x + g.mainData.fashionBrightBookData:getAttr(w) / 10000
        x = x + g.mainData.generalBookData:getAttr(w) / 10000
        x = x + g.mainData.ployData:getAttr(w) / 10000
        x = x + a:getSkinStarAllAttr(w) / 10000
        x = x + g.mainData.greatSealData:getAttr(w) / 10000
        x = x + g.mainData.jointSkillData:getAttr(w) / 10000
        if a._teamAttrCache then
          a._teamAttrCache.per_final[w] = x
        end
      end
      v = v + x
    end
    if b.isProtagonist then
      v = v + g.mainData.astrolabeData:getMajorAttr(w) / 10000 + a:getFashionAttr(w) / 10000 + g.mainData.starSoulData:getMajorAttr(w) / 10000 + g.mainData.playerTitleData:getMainHeroAttr(w) / 10000
    end
  end
  local y = (o * q + s) * v
  return math.floor(y), y, o, q
end
function getHunshiTechAttr(a, b)
  if not g.mainData.legionCrossServerData:getGuildID() then
    return 0
  end
  return g.mainData.hunshiTechData:getAttr(b)
end
function getHeroLegendBookAttr(a, b)
  local c = g.mainData.heroLegendBookData:getAttr(b)
  local d = g.mainData.heroLegendBookData:getPercentAttr(b) + g.mainData.heroLegendBookData:getMasterAttr(b) + g.mainData.heroLegendBookData:getHalidomAddPer(b)
  return c * (1 + d / 10000)
end
function getMasterGongMingAttr(a, b)
  return g.mainData.heroFormationData.masterInfo:getAttr(b) or 0
end
function getGodAnimalBookAttr(a, b)
  if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_102) == false then
    return 0
  end
  return g.mainData.godAnimalBookData:getAttr(b)
end
function getFashionAttr(a, b)
  if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_67) == false then
    return 0
  end
  return g.mainData.userdata.dress_attrMap[b] or 0
end
function getHeroDressBookAttr(a, b, c)
  return g.mainData.heroDressData:getAttr(b, c)
end
function getSkinStarAllAttr(a, b, c)
  return g.mainData.heroSkinData:getStarAttr(b, c)
end
function getStoryHeroDressBookAttr(a, b, c)
  return g.mainData.heroDressData:getAttrStory(b, c)
end
function getFamousHeroBookAttr(a, b, c)
  return g.famousHeroBookManager:getFamousHeroAttr(b, c)
end
function getCollectionUnlockAttr(a, b, c)
  if not g.mainData or not g.mainData.openSwitchData or g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_235) == false then
    return 0
  end
  local d = g.mainData.collectionData
  if not d or not d.getCollectionAttr then
    return 0
  end
  local e, f = pcall(d.getCollectionAttr, d, b, c)
  return (e and type(f) == "number" and f) or 0
end
function getQuarterAttr(a, b, c)
  return g.mainData.actQuarterData:getQuarterAttr(b, c)
end
function getFashionBookAttr(a, b)
  if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_67) == false then
    return 0
  end
  return g.mainData.fashionData:getAttr(b)
end
function getPetBookAttr(a, b)
  if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_74) == false then
    return 0
  end
  return g.mainData.petBookData:getAttr(b)
end
function getGodArmBookAttr(a, b)
  if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_94) == false then
    return 0
  end
  return g.mainData.godArmBookData:getAttr(b)
end
function getBingFuBookAttr(a, b)
  if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_128) == false then
    return 0
  end
  return g.mainData.bingFuBookData:getAttr(b)
end
function getBuddyAddAllAttr(a, b)
  local c = g.mainData.heroFormationData:getAttrBuddyAddAll()
  return c[b] or 0
end
function getAttrBrochureGiftAddAll(a, b)
  if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_117) == false then
    return 0
  end
  local c = g.mainData.heroFormationData:getAttrBrochureGiftAddAll()
  return c[b] or 0
end
function isGiftAddAllAttrValid(a, b, c)
  if b == 1 then
    return true
  elseif b == 2 then
    if c.country == 1 then
      return true
    end
  elseif b == 3 then
    if c.country == 2 then
      return true
    end
  elseif b == 4 then
    if c.country == 3 then
      return true
    end
  elseif b == 5 then
    if c.country == 4 then
      return true
    end
  elseif b == 6 then
    if c.sex == 2 then
      return true
    end
  elseif b == 7 then
    if c.sex == 1 then
      return true
    end
  end
  return false
end
function getEquipmentStoreAttr(a, b)
  local c = g.mainData.equipmentStoreData:getAttr(b)
  return c
end
function getGodArmWashGroupAttr(a, b)
  if a._teamAttrCache then
    local c = a._teamAttrCache.wash[b]
    if c ~= nil then
      return c
    end
    local d = 0
    for e, f in ipairs(g.mainData.heroFormationData.arming) do
      local h = f:getArm(9)
      if h then
        d = d + (h.wash_group_attrMap[b] or 0)
      end
    end
    a._teamAttrCache.wash[b] = d
    return d
  end
  local i = 0
  for j, k in ipairs(g.mainData.heroFormationData.arming) do
    local l = k:getArm(9)
    if l then
      i = i + (l.wash_group_attrMap[b] or 0)
    end
  end
  return i
end
function getBrochureUpgradeAttr(a, b)
  if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_117) == false then
    return 0
  end
  return g.mainData.brochureUpgradeData:getAttr(b) or 0
end
function getHalidomAttr(a, b)
  if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_120) == false then
    return 0
  end
  return g.mainData.halidomData:getAttr(b) or 0
end
function getStatueAttr(a, b)
  if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_154) == false then
    return 0
  end
  if not g.mainData.statueData.isok then
    g.mainData.statueData:parseData({})
    g.mainData.statueData.isok = true
  end
  return g.mainData.statueData:getAttr(b) or 0
end
function getHeroTitleAttr(a, b, c)
  return g.mainData.heroTitleData:getAttr(c)
end
function getJobAttr(a, b)
  if g.mainData.openSwitchData:isAlreadyOpen(g.openSwitchConst.NODE_163) == false then
    return 0
  end
  if not g.mainData.jobData.isok then
    g.mainData.jobData:init1()
  end
  return g.mainData.jobData:getAttr(b)
end
function getPureAttr(a, b, c)
  local d
  local e
  local f
  local h
  local i
  local j
  local k
  local l
  local m
  if b.formationPos then
    d = g.mainData.heroFormationData:getArmInfo(b.formationPos)
    e = g.mainData.heroFormationData:getSpiritInfo(b.formationPos)
    f = g.mainData.heroFormationData:getYanWuInfo(b.formationPos)
    h = g.mainData.heroFormationData:getSoulStoneInfo(b.formationPos)
    i = g.mainData.heroFormationData:getBrochureInfo(b.formationPos)
    j = g.mainData.heroFormationData:getBingFuInfo(b.formationPos)
    k = g.mainData.heroFormationData:getSoulSkillInfo(b.formationPos)
    bingShuInfo = g.mainData.heroFormationData:getBingShuInfo(b.formationPos)
    soulJadeInfo = g.mainData.heroFormationData:getSoulJadeInfo(b.formationPos)
    l = g.mainData.jointSkillData:getJointSkillItem(b.htid)
    m = g.mainData.heroFormationData:getMoraleCalculateData()
  end
  local n = b:getAttr(c)
  n = n + g.mainData.heroTitleData:getEquipAttr(b.record.prototype, c)
  if d then
    n = n + m:getAttr(c)
    n = n + d:getAttr(c) + g.mainData.astrolabeData:getAttr(c) + a:getGiftAddAllAttr(c, b.record)
    n = n + e:getAttr(c)
    n = n + f:getAttr(c)
    n = n + h:getAttr(c)
    n = n + i:getAttr(c)
    n = n + j:getAttr(c)
    n = n + bingShuInfo:getAttr(c)
    n = n + k:getAttr(c)
    n = n + soulJadeInfo:getAttr(c)
    n = n + a:getFashionBookAttr(c)
    n = n + a:getPetBookAttr(c)
    n = n + a:getGodArmBookAttr(c)
    n = n + a:getBuddyAddAllAttr(c)
    n = n + g.mainData.heroFormationData:getEncourageAttr(c)
    n = n + a:getGodArmWashGroupAttr(c)
    n = n + a:getMasterGongMingAttr(c)
    n = n + g.mainData.heroFormationData:getCounsellorInfoAddAttr(c)
    n = n + g.mainData.heroFormationData:getGodAnimalAddAttr(c)
    n = n + g.mainData.heroFormationData:getTopAnimalAddAttr(c)
    n = n + g.mainData.heroFormationData:getAttrSoulSkillGiftAddAll(c)
    n = n + a:getGodAnimalBookAttr(c)
    n = n + a:getHeroDressBookAttr(c, b)
    n = n + a:getStoryHeroDressBookAttr(c, b)
    n = n + a:getFamousHeroBookAttr(c, b)
    n = n + a:getCollectionUnlockAttr(c, b)
    n = n + a:getQuarterAttr(c, b)
    n = n + g.mainData.starSoulData:getHeroAttr(c)
    n = n + g.mainData.heroFormationData.formationBookInfo:getAttr(b.hid, c)
    n = n + g.mainData.heroFormationData:getAttrProtectionAddall(c)
    n = n + g.mainData.playerTitleData:getAttr(c)
    n = n + g.mainData.spiritBookData:getAttr(c)
    n = n + a:getHeroLegendBookAttr(c)
    n = n + a:getBrochureUpgradeAttr(c)
    n = n + g.mainData.heroFormationData:getAttrPetGiftAddAll(c)
    n = n + a:getHalidomAttr(c)
    n = n + a:getStatueAttr(c)
    n = n + g.mainData.heroFormationData:getHeroGoldAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getHeroDarkGoldAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getHeroPurpleGoldAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getHeroColorGoldAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getHeroTrayGoldAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getHeroGildGoldAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getHeroIronGoldAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getBingShuProgressAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getArmGoldAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getArmDarkGoldAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getArmPurpleGoldAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getArmColorGoldAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getArmTrayGoldAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getArmGildGoldAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getArmIronGoldAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getArmPurpleGoldSuitAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getHeroAuraAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getFurnaceAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getSoulStoneAttrAddAll(c)
    n = n + g.mainData.heroFormationData:getSoulJadeAttrAddAll(c)
    n = n + a:getHeroTitleAttr(b, c)
    n = n + g.mainData.bingFuData:getAttr(c) * (g.mainData.halidomData:getSystemAttr(13) / 10000 + 1)
    n = n + a:getBingFuBookAttr(c)
    n = n + a:getAttrBrochureGiftAddAll(c)
    n = n + a:getJobAttr(c)
    n = n + beautyData:getAttr(c)
    n = n + g.mainData.beautyTokenData:getAttr(c)
    n = n + a:getHunshiTechAttr(c)
    n = n + a:getEquipmentStoreAttr(c)
    n = n + g.mainData.fashionBrightBookData:getAttr(c)
    n = n + g.mainData.generalBookData:getAttr(c)
    n = n + g.mainData.ployData:getAttr(c)
    n = n + a:getSkinStarAllAttr(c)
    n = n + g.mainData.greatSealData:getAttr(c)
    if l then
      n = n + l:getAttr(c) * (g.mainData.halidomData:getSystemAttr(17) / 10000 + 1)
    end
    n = n + g.mainData.jointSkillData:getAttr(c)
  end
  if b.isProtagonist then
    n = n + g.mainData.astrolabeData:getMajorAttr(c) + a:getFashionAttr(c) + g.mainData.starSoulData:getMajorAttr(c) + g.mainData.playerTitleData:getMainHeroAttr(c)
  end
  if c == 49 then
    return n + a:getPureAttr(b, 138)
  elseif c == 50 then
    return n + a:getPureAttr(b, 139)
  elseif c == 47 then
    return n + a:getPureAttr(b, 140)
  elseif c == 48 then
    return n + a:getPureAttr(b, 141)
  end
  return n
end
function getFc(a, b)
  local c = 0
  local d = {}
  for e, f in ipairs(key_list) do
    local h, i = a:getAttr(b, f)
    local j = i * (g.databaseManager.heroInterfaceReader:getCombatMultiValue(f) or 0)
    c = c + j
    d[f] = h
  end
  return c, d
end
function getGodAnimalFc(a)
  local b = 0
  local c = g.mainData and g.mainData.heroFormationData and g.mainData.heroFormationData.godAnimalData
  if type(c) ~= "table" then
    return 0
  end
  for d, e in pairs(c) do
    for f, h in ipairs(key_list) do
      local i = e:getAttr(h)
      local j = 1
      local k = 0
      local l = AttrConst.per_add_map[h]
      local m = AttrConst.per_final_map[h]
      if l then
        j = j + e:getAttr(l) / 10000
      end
      if m then
        k = k + e:getAttr(m)
      end
      local n = i * j + k
      local o = n * (g.databaseManager.heroInterfaceReader:getCombatMultiValue(h) or 0)
      b = b + o
    end
  end
  return b
end
function getShowAttrMap(a, b)
  local c = {}
  local d = { 1, 4, 5, 9, 32, 33, 55, 56, 94, 95, 96, 97, 2, 3 }
  for e, f in ipairs(d) do
    c[f] = a:getAttr(b, f)
  end
  return c
end
function getAttrMapDis(a, b, c, d)
  local e = {}
  for f, g in ipairs(d) do
    local h = b[g] or 0
    local i = c[g] or 0
    local j = i - h
    if j ~= 0 then
      table.insert(e, { g, j })
    end
  end
  return e
end
local function _accumFormationFc(a, c)
  local total = 0
  local d = g.mainData and g.mainData.heroFormationData
  if d and type(d.position) == "table" then
    for e in pairs(d.position) do
      local h = d:getHeroInfo(e)
      if h then
        local i, j = a:getFc(h)
        total = total + i
        a:_saveAttr(c, j)
      end
    end
  end
  return total
end
function getTotalFc(a)
  a._teamAttrCache = { base = {}, per = {}, final = {}, per_final = {}, wash = {}, gift = {} }
  local b = 0
  local c = {}
  local d, e = pcall(_accumFormationFc, a, c)
  a._teamAttrCache = nil
  if d and type(e) == "number" then
    b = e
  elseif not d and Logger and Logger.showError then
    pcall(Logger.showError, tostring(e))
  end
  local f, h = pcall(a.getGodAnimalFc, a)
  if f and type(h) == "number" then
    b = b + h
  end
  local f2, h2 = pcall(a.getTopAnimalFc, a)
  if f2 and type(h2) == "number" then
    b = b + h2
  end
  return math.floor(b / 10000), c
end
function _saveAttr(a, b, c)
  for d = 1, 9 do
    local e = b[d] or 0
    local f = c[d] or 0
    b[d] = e + f
  end
end
function getAttrMapFc(a, b)
  local c = 0
  for d, e in ipairs(key_list) do
    local f = b[e] or 0
    local h = AttrConst.per_final_map[e]
    if h then
      f = f + (b[h] or 0)
    end
    local i = f * (g.databaseManager.heroInterfaceReader:getCombatMultiValue(e) or 0)
    c = c + i
  end
  return c / 10000
end
do
  function getGiftAddAllAttr(a, b, c)
    if type(c) ~= "table" then
      return 0
    end
    local d = 0
    local e = g.mainData
    if not e then
      return 0
    end
    local f = e.heroFormationData
    local h = {
      f and f.attrList_giftAddAll,
      e.userdata and e.userdata.dress_attrList_giftAddAll,
      e.starSoulData and e.starSoulData.attrList_giftAddAll,
      f and f.arm_attrList_giftAddAll,
      f and f.spirit_attrList_giftAddAll,
      f and f.yanWu_attrList_giftAddAll,
      e.heroDressData and e.heroDressData.attrList_giftAddAll,
      e.fashionData and e.fashionData.attrList_giftAddAll,
      f and f.skin_attrList_giftAddAll
    }
    for i = 1, 9 do
      local j = h[i]
      if type(j) == "table" then
        for k, l in ipairs(j) do
          if type(l) == "table" and type(l.attrs) == "table" and a:isGiftAddAllAttrValid(l.type, c) then
            d = (l.attrs[b] or 0) + d
          end
        end
      end
    end
    return d
  end
  local f = getHalidomAttr
  function getHalidomAttr(a, b)
    if not f then
      return 0
    end
    local c, d = pcall(f, a, b)
    return (c and type(d) == "number" and d) or 0
  end
  local h = getStatueAttr
  function getStatueAttr(a, b)
    if not h then
      return 0
    end
    local c, d = pcall(h, a, b)
    return (c and type(d) == "number" and d) or 0
  end
  local r = getJobAttr
  function getJobAttr(a, b)
    local c = g.mainData
    if not c or not c.openSwitchData or c.openSwitchData:isAlreadyOpen((g.openSwitchConst_TM and "g.mainData" == "g.mainData_TM" and g.openSwitchConst_TM.NODE_163) or g.openSwitchConst.NODE_163) == false then
      return 0
    end
    local d = c.jobData
    if not d then
      return 0
    end
    if not d.isok then
      if d.init1 then
        pcall(d.init1, d)
      end
      d.attrMap = d.attrMap or {}
      d.isok = true
    end
    d.attrMap = d.attrMap or {}
    if d.getAttr then
      local e, f = pcall(d.getAttr, d, b)
      return (e and type(f) == "number" and f) or 0
    end
    return 0
  end
  local m = getAttr
  function getAttr(a, b, c)
    if type(b) ~= "table" and type(b) ~= "userdata" then
      return 0, 0, 0, 1
    end
    local d, e, f, g, h = pcall(m, a, b, c)
    if d and type(e) == "number" then
      return e, f or e, g or e, h or 1
    end
    local i = (b.getAttr and select(2, pcall(b.getAttr, b, c))) or 0
    i = tonumber(i) or 0
    return math.floor(i), i, i, 1
  end
  local n = getPureAttr
  function getPureAttr(a, b, c)
    if type(b) ~= "table" and type(b) ~= "userdata" then
      return 0
    end
    local d, e = pcall(n, a, b, c)
    if d and type(e) == "number" then
      return e
    end
    local f = (b.getAttr and select(2, pcall(b.getAttr, b, c))) or 0
    return tonumber(f) or 0
  end
  local o = getFc
  function getFc(a, b)
    if type(b) ~= "table" and type(b) ~= "userdata" then
      return 0, {}
    end
    local c, d, e = pcall(o, a, b)
    if c and type(d) == "number" then
      return d, type(e) == "table" and e or {}
    end
    return 0, {}
  end
  local i = getShowAttrMap
  function getShowAttrMap(a, b)
    if not i then
      return {}
    end
    local c, d = pcall(i, a, b)
    if c and type(d) == "table" then
      return d
    end
    return {}
  end
  function getTopAnimalFc(a)
    local b = 0
    local c = g.mainData and g.mainData.heroFormationData and g.mainData.heroFormationData.topAnimalData
    if type(c) ~= "table" then
      return 0
    end
    for d, e in pairs(c) do
      if e and e.getAttr then
        for f, h in ipairs(key_list) do
          local i = e:getAttr(h) or 0
          local j = 1
          local k = 0
          local l = AttrConst.per_add_map[h]
          local m = AttrConst.per_final_map[h]
          if l then
            j = j + (e:getAttr(l) or 0) / 10000
          end
          if m then
            k = k + (e:getAttr(m) or 0)
          end
          local n = i * j + k
          b = b + n * ((g.databaseManager and g.databaseManager.heroInterfaceReader and g.databaseManager.heroInterfaceReader:getCombatMultiValue(h)) or 0)
        end
      end
    end
    return b
  end
end
