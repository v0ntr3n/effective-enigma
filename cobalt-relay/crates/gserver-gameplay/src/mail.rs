use std::collections::{BTreeMap, BTreeSet, VecDeque};

use crate::player::PlayerState;
use crate::protocol::{push, DtoValue, PushPacket};

pub use crate::mail_types::{
    grant_rewards_to_player, MailType, RewardEntry, PUSH_TM_MAIL_NEW, PUSH_TM_REWARD_NEW,
};

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct MailMessage {
    pub mid: u64,
    pub template_id: u32,
    pub mail_type: MailType,
    pub sender_uid: u64,
    pub sender_uname: String,
    pub subject: String,
    pub content: String,
    pub recv_time: u64,
    pub is_read: bool,
    pub va_extra: BTreeMap<String, String>,
}

impl MailMessage {
    pub fn to_dto(&self) -> DtoValue {
        let wire_mail_type = self.mail_type.wire_code();
        let resolved_tpl = self.template_id;
        let read_time = if self.is_read {
            self.recv_time.max(1)
        } else {
            0
        };
        let kv_map: BTreeMap<String, DtoValue> = self
            .va_extra
            .iter()
            .map(|(k, v)| (k.clone(), DtoValue::from(v.as_str())))
            .collect();
        let data_arr = if kv_map.is_empty() {
            DtoValue::Array(Vec::new())
        } else {
            DtoValue::array([DtoValue::Map(kv_map)])
        };
        let va_extra_dto =
            DtoValue::map([("data", data_arr), ("color", DtoValue::Array(Vec::new()))]);
        DtoValue::map([
            ("mid", DtoValue::from(self.mid)),
            ("template_id", DtoValue::from(resolved_tpl)),
            ("mail_type", DtoValue::from(wire_mail_type)),
            ("sender_uid", DtoValue::from(self.sender_uid)),
            ("sender_uname", DtoValue::from(self.sender_uname.as_str())),
            ("subject", DtoValue::from(self.subject.as_str())),
            ("content", DtoValue::from(self.content.as_str())),
            ("recv_time", DtoValue::from(self.recv_time)),
            ("read_time", DtoValue::from(read_time)),
            ("readTime", DtoValue::from(read_time)),
            ("status", DtoValue::from(u32::from(self.is_read))),
            ("vip", DtoValue::from(0u32)),
            ("va_extra", va_extra_dto.clone()),
            ("va_mail", va_extra_dto),
        ])
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RewardBundle {
    pub rid: u64,
    pub source: u32,
    pub title: String,
    pub send_time: u64,
    pub expire_time: u64,
    pub items: Vec<RewardEntry>,
    pub meta_pos: u32,
    pub meta_time: u64,
}

impl RewardBundle {
    pub fn is_expired(&self, now_ts: u64) -> bool {
        self.expire_time > 0 && now_ts >= self.expire_time
    }

    pub fn to_dto(&self) -> DtoValue {
        let triplets = DtoValue::Array(
            self.items
                .iter()
                .copied()
                .map(RewardEntry::to_triplet_dto)
                .collect(),
        );
        let pos_val = self.meta_pos.max(1);
        let time_val = if self.meta_time > 0 {
            self.meta_time
        } else {
            self.send_time
        };
        let meta = DtoValue::map([
            ("description", DtoValue::from(self.title.as_str())),
            ("msg", DtoValue::from(self.title.as_str())),
            ("pos", DtoValue::from(pos_val)),
            ("rank", DtoValue::from(pos_val)),
            ("day", DtoValue::from(1u32)),
            ("num", DtoValue::from(1u32)),
            ("layer", DtoValue::from(1u32)),
            ("time", DtoValue::from(time_val)),
            ("cityName", DtoValue::from("")),
        ]);
        DtoValue::map([
            ("rid", DtoValue::from(self.rid)),
            ("source", DtoValue::from(self.source)),
            ("title", DtoValue::from(self.title.as_str())),
            ("send_time", DtoValue::from(self.send_time)),
            ("expire_time", DtoValue::from(self.expire_time)),
            ("va_reward", DtoValue::array([triplets, meta])),
        ])
    }
}

#[derive(Debug, Clone, Default)]
struct RealmMailbox {
    mails: BTreeMap<u64, VecDeque<MailMessage>>,
    attachments: BTreeMap<(u64, u64), Vec<RewardEntry>>,
    drawn_mids: BTreeMap<u64, BTreeSet<u64>>,
    rewards: BTreeMap<u64, VecDeque<RewardBundle>>,
    claimed_rids: BTreeMap<u64, BTreeSet<u64>>,
    linked_rid_by_mid: BTreeMap<(u64, u64), u64>,
    linked_mid_by_rid: BTreeMap<(u64, u64), u64>,
}

impl RealmMailbox {
    fn has_any(&self, uid: u64) -> bool {
        self.mails.contains_key(&uid)
            || self.rewards.contains_key(&uid)
            || self.drawn_mids.get(&uid).is_some_and(|s| !s.is_empty())
            || self.claimed_rids.get(&uid).is_some_and(|s| !s.is_empty())
            || self
                .attachments
                .range((uid, 0)..=(uid, u64::MAX))
                .next()
                .is_some()
    }

    #[allow(clippy::too_many_arguments)]
    fn send_system(
        &mut self,
        next_mid: &mut u64,
        next_rid: &mut u64,
        target_uid: u64,
        template_id: u32,
        source: u32,
        subject: String,
        content: String,
        attachments: Vec<RewardEntry>,
        meta_pos: u32,
        meta_time: u64,
        now_ts: u64,
        mail_topic: &str,
        reward_topic: &str,
    ) -> (MailMessage, Option<RewardBundle>, Vec<PushPacket>) {
        let mid = *next_mid;
        *next_mid += 1;
        let mail = MailMessage {
            mid,
            template_id,
            mail_type: MailType::System,
            sender_uid: 0,
            sender_uname: "System".into(),
            subject: subject.clone(),
            content,
            recv_time: now_ts,
            is_read: false,
            va_extra: BTreeMap::new(),
        };
        self.mails
            .entry(target_uid)
            .or_default()
            .push_front(mail.clone());
        let mut pushes = vec![PushPacket::new(mail_topic, mail.to_dto(), now_ts)];
        let bundle = if !attachments.is_empty() {
            self.attachments
                .insert((target_uid, mid), attachments.clone());
            let rid = *next_rid;
            *next_rid += 1;
            let rb = RewardBundle {
                rid,
                source,
                title: subject,
                send_time: now_ts,
                expire_time: now_ts + MailAndRewardCenter::DEFAULT_TTL_SECS,
                items: attachments,
                meta_pos,
                meta_time,
            };
            self.rewards
                .entry(target_uid)
                .or_default()
                .push_front(rb.clone());
            self.linked_rid_by_mid.insert((target_uid, mid), rid);
            self.linked_mid_by_rid.insert((target_uid, rid), mid);
            pushes.push(PushPacket::new(
                reward_topic,
                DtoValue::array([rb.to_dto()]),
                now_ts,
            ));
            Some(rb)
        } else {
            None
        };
        (mail, bundle, pushes)
    }

    fn send_player(
        &mut self,
        next_mid: &mut u64,
        sender: &PlayerState,
        target_uid: u64,
        subject: String,
        content: String,
        now_ts: u64,
        mail_topic: &str,
    ) -> (DtoValue, PushPacket) {
        let mid = *next_mid;
        *next_mid += 1;
        let mail = MailMessage {
            mid,
            template_id: 0,
            mail_type: MailType::Player,
            sender_uid: sender.uid,
            sender_uname: sender.uname.clone(),
            subject,
            content,
            recv_time: now_ts,
            is_read: false,
            va_extra: BTreeMap::new(),
        };
        self.mails
            .entry(target_uid)
            .or_default()
            .push_front(mail.clone());
        (
            DtoValue::map([("ret", DtoValue::from("ok")), ("mid", DtoValue::from(mid))]),
            PushPacket::new(mail_topic, mail.to_dto(), now_ts),
        )
    }

    fn get_mail_list(&self, uid: u64) -> DtoValue {
        DtoValue::Array(
            self.mails
                .get(&uid)
                .map(|v| v.iter().map(MailMessage::to_dto).collect())
                .unwrap_or_default(),
        )
    }

    fn read_mail_detail(&mut self, uid: u64, mid: u64) -> Option<DtoValue> {
        let list = self.mails.get_mut(&uid)?;
        let mail = list.iter_mut().find(|m| m.mid == mid)?;
        mail.is_read = true;
        Some(mail.to_dto())
    }

    fn read_all(&mut self, uid: u64) -> DtoValue {
        let mut marked = 0u32;
        if let Some(list) = self.mails.get_mut(&uid) {
            for m in list.iter_mut().filter(|m| !m.is_read) {
                m.is_read = true;
                marked += 1;
            }
        }
        DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("read_count", DtoValue::from(marked)),
        ])
    }

    fn draw_one(
        &mut self,
        player: &mut PlayerState,
        mid: u64,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let uid = player.uid;
        if self.drawn_mids.get(&uid).is_some_and(|s| s.contains(&mid)) {
            return Err("mail_items_already_drawn");
        }
        if let Some(&rid) = self.linked_rid_by_mid.get(&(uid, mid)) {
            if self
                .rewards
                .get(&uid)
                .and_then(|l| l.iter().find(|b| b.rid == rid))
                .is_some_and(|b| b.is_expired(now_ts))
            {
                return Err("mail_items_expired");
            }
        }
        let items = self
            .attachments
            .get(&(uid, mid))
            .cloned()
            .ok_or("mail_items_not_found")?;
        let pushes = grant_rewards_to_player(player, &items, now_ts)?;
        self.drawn_mids.entry(uid).or_default().insert(mid);
        if let Some(&rid) = self.linked_rid_by_mid.get(&(uid, mid)) {
            self.claimed_rids.entry(uid).or_default().insert(rid);
            if let Some(rlist) = self.rewards.get_mut(&uid) {
                rlist.retain(|b| b.rid != rid);
            }
        }
        if let Some(m) = self
            .mails
            .get_mut(&uid)
            .and_then(|l| l.iter_mut().find(|m| m.mid == mid))
        {
            m.is_read = true;
        }
        let reward_arr =
            DtoValue::Array(items.into_iter().map(RewardEntry::to_triplet_dto).collect());
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("mid", DtoValue::from(mid)),
                ("reward", reward_arr),
            ]),
            pushes,
        ))
    }

    fn draw_all(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let uid = player.uid;
        let drawn = self.drawn_mids.get(&uid);
        let (mut mids, mut all_items) = (Vec::new(), Vec::new());
        for (&(_, mid), items) in self.attachments.range((uid, 0)..=(uid, u64::MAX)) {
            if drawn.is_some_and(|d| d.contains(&mid)) {
                continue;
            }
            if let Some(&rid) = self.linked_rid_by_mid.get(&(uid, mid)) {
                if self
                    .rewards
                    .get(&uid)
                    .and_then(|l| l.iter().find(|b| b.rid == rid))
                    .is_some_and(|b| b.is_expired(now_ts))
                {
                    continue;
                }
            }
            mids.push(mid);
            all_items.extend_from_slice(items);
        }
        if mids.is_empty() {
            return Ok((
                DtoValue::map([
                    ("ret", DtoValue::from("ok")),
                    ("drawn_mids", DtoValue::Array(Vec::new())),
                    ("reward", DtoValue::Array(Vec::new())),
                ]),
                Vec::new(),
            ));
        }
        let pushes = grant_rewards_to_player(player, &all_items, now_ts)?;
        self.drawn_mids
            .entry(uid)
            .or_default()
            .extend(mids.iter().copied());
        let mut newly_claimed = BTreeSet::new();
        for &mid in &mids {
            if let Some(&rid) = self.linked_rid_by_mid.get(&(uid, mid)) {
                self.claimed_rids.entry(uid).or_default().insert(rid);
                newly_claimed.insert(rid);
            }
        }
        if !newly_claimed.is_empty() {
            if let Some(rlist) = self.rewards.get_mut(&uid) {
                rlist.retain(|b| !newly_claimed.contains(&b.rid));
            }
        }
        let mid_set: BTreeSet<u64> = mids.iter().copied().collect();
        if let Some(list) = self.mails.get_mut(&uid) {
            for m in list.iter_mut().filter(|m| mid_set.contains(&m.mid)) {
                m.is_read = true;
            }
        }
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                (
                    "drawn_mids",
                    DtoValue::Array(mids.into_iter().map(DtoValue::from).collect()),
                ),
                (
                    "reward",
                    DtoValue::Array(
                        all_items
                            .into_iter()
                            .map(RewardEntry::to_triplet_dto)
                            .collect(),
                    ),
                ),
            ]),
            pushes,
        ))
    }

    fn get_rewards(&self, uid: u64, offset: usize, limit: usize, now_ts: u64) -> DtoValue {
        let Some(list) = self.rewards.get(&uid) else {
            return DtoValue::Array(Vec::new());
        };
        let cap = if limit == 0 { 100 } else { limit };
        DtoValue::Array(
            list.iter()
                .filter(|r| !r.is_expired(now_ts))
                .skip(offset)
                .take(cap)
                .map(RewardBundle::to_dto)
                .collect(),
        )
    }

    fn receive_rids(
        &mut self,
        player: &mut PlayerState,
        rids: &[u64],
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let uid = player.uid;
        let claimed_set = self.claimed_rids.entry(uid).or_default();
        let list = self.rewards.entry(uid).or_default();
        list.retain(|r| !r.is_expired(now_ts));

        let (mut to_grant, mut matched_rids, mut seen) = (Vec::new(), Vec::new(), BTreeSet::new());
        for &rid in rids {
            if !claimed_set.contains(&rid) && seen.insert(rid) {
                if let Some(bundle) = list.iter().find(|r| r.rid == rid) {
                    to_grant.extend_from_slice(&bundle.items);
                    matched_rids.push(rid);
                }
            }
        }
        if matched_rids.is_empty() {
            return Err("reward_not_found_or_claimed");
        }
        let pushes = grant_rewards_to_player(player, &to_grant, now_ts)?;
        let matched_set: BTreeSet<u64> = matched_rids.iter().copied().collect();
        claimed_set.extend(matched_set.iter().copied());
        list.retain(|r| !matched_set.contains(&r.rid));
        for &rid in &matched_rids {
            if let Some(&mid) = self.linked_mid_by_rid.get(&(uid, rid)) {
                self.drawn_mids.entry(uid).or_default().insert(mid);
            }
        }
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                (
                    "claimed_rids",
                    DtoValue::Array(matched_rids.into_iter().map(DtoValue::from).collect()),
                ),
            ]),
            pushes,
        ))
    }

    fn export_into(&self, uid: u64, prefix: &str, out: &mut BTreeMap<String, DtoValue>) {
        let k = |name: &str| {
            if prefix.is_empty() {
                name.to_owned()
            } else {
                format!("{prefix}_{name}")
            }
        };
        let hk = |name: &str| {
            if prefix.is_empty() {
                format!("has_{name}")
            } else {
                format!("has_{prefix}_{name}")
            }
        };
        let att_map: BTreeMap<String, DtoValue> = self
            .attachments
            .range((uid, 0)..=(uid, u64::MAX))
            .map(|(&(_, mid), entries)| {
                (
                    mid.to_string(),
                    DtoValue::Array(
                        entries
                            .iter()
                            .copied()
                            .map(RewardEntry::to_triplet_dto)
                            .collect(),
                    ),
                )
            })
            .collect();
        out.insert(hk("mails"), DtoValue::Bool(self.mails.contains_key(&uid)));
        out.insert(
            k("mails"),
            DtoValue::Array(
                self.mails
                    .get(&uid)
                    .map(|v| v.iter().map(mail_to_persist_dto).collect())
                    .unwrap_or_default(),
            ),
        );
        out.insert(k("attachments"), DtoValue::Map(att_map));
        out.insert(
            k("drawn_mids"),
            DtoValue::Array(
                self.drawn_mids
                    .get(&uid)
                    .map(|s| s.iter().copied().map(DtoValue::from).collect())
                    .unwrap_or_default(),
            ),
        );
        out.insert(
            hk("rewards"),
            DtoValue::Bool(self.rewards.contains_key(&uid)),
        );
        out.insert(
            k("rewards"),
            DtoValue::Array(
                self.rewards
                    .get(&uid)
                    .map(|v| v.iter().map(bundle_to_persist_dto).collect())
                    .unwrap_or_default(),
            ),
        );
        out.insert(
            k("claimed_rids"),
            DtoValue::Array(
                self.claimed_rids
                    .get(&uid)
                    .map(|s| s.iter().copied().map(DtoValue::from).collect())
                    .unwrap_or_default(),
            ),
        );
        out.insert(
            k("linked_mid_rid"),
            DtoValue::Array(
                self.linked_rid_by_mid
                    .range((uid, 0)..=(uid, u64::MAX))
                    .map(|(&(_, mid), &rid)| {
                        DtoValue::array([DtoValue::from(mid), DtoValue::from(rid)])
                    })
                    .collect(),
            ),
        );
    }

    fn import_from(
        &mut self,
        uid: u64,
        prefix: &str,
        m: &BTreeMap<String, DtoValue>,
        next_mid: &mut u64,
        next_rid: &mut u64,
        infer_legacy_links: bool,
    ) {
        let k = |name: &str| {
            if prefix.is_empty() {
                name.to_owned()
            } else {
                format!("{prefix}_{name}")
            }
        };
        let hk = |name: &str| {
            if prefix.is_empty() {
                format!("has_{name}")
            } else {
                format!("has_{prefix}_{name}")
            }
        };

        if m.get(&hk("mails")).and_then(DtoValue::as_bool) == Some(true) {
            let list: VecDeque<MailMessage> = m
                .get(&k("mails"))
                .and_then(DtoValue::as_array)
                .map(|a| a.iter().filter_map(mail_from_persist_dto).collect())
                .unwrap_or_default();
            for mail in &list {
                *next_mid = (*next_mid).max(mail.mid + 1);
            }
            self.mails.insert(uid, list);
        }
        if let Some(att_map) = m.get(&k("attachments")).and_then(DtoValue::as_map) {
            for (mid_s, v) in att_map {
                if let (Ok(mid), Some(arr)) = (mid_s.parse::<u64>(), v.as_array()) {
                    let entries: Vec<RewardEntry> = arr
                        .iter()
                        .filter_map(RewardEntry::from_triplet_dto)
                        .collect();
                    if !entries.is_empty() {
                        self.attachments.insert((uid, mid), entries);
                    }
                    *next_mid = (*next_mid).max(mid + 1);
                }
            }
        }
        if let Some(arr) = m.get(&k("drawn_mids")).and_then(DtoValue::as_array) {
            let set: BTreeSet<u64> = arr.iter().filter_map(DtoValue::as_u64).collect();
            if !set.is_empty() {
                self.drawn_mids.insert(uid, set);
            }
        }
        if m.get(&hk("rewards")).and_then(DtoValue::as_bool) == Some(true) {
            let list: VecDeque<RewardBundle> = m
                .get(&k("rewards"))
                .and_then(DtoValue::as_array)
                .map(|a| a.iter().filter_map(bundle_from_persist_dto).collect())
                .unwrap_or_default();
            for b in &list {
                *next_rid = (*next_rid).max(b.rid + 1);
            }
            self.rewards.insert(uid, list);
        }
        if let Some(arr) = m.get(&k("claimed_rids")).and_then(DtoValue::as_array) {
            let set: BTreeSet<u64> = arr.iter().filter_map(DtoValue::as_u64).collect();
            if !set.is_empty() {
                self.claimed_rids.insert(uid, set);
            }
        }
        if let Some(arr) = m.get(&k("linked_mid_rid")).and_then(DtoValue::as_array) {
            for pair in arr {
                if let Some(items) = pair.as_array() {
                    if let (Some(mid), Some(rid)) = (
                        items.first().and_then(DtoValue::as_u64),
                        items.get(1).and_then(DtoValue::as_u64),
                    ) {
                        self.linked_rid_by_mid.insert((uid, mid), rid);
                        self.linked_mid_by_rid.insert((uid, rid), mid);
                        *next_mid = (*next_mid).max(mid + 1);
                        *next_rid = (*next_rid).max(rid + 1);
                    }
                }
            }
        } else if infer_legacy_links {
            if let (Some(mlist), Some(rlist)) = (self.mails.get(&uid), self.rewards.get(&uid)) {
                for mail in mlist {
                    if let Some(att) = self.attachments.get(&(uid, mail.mid)) {
                        if let Some(rb) = rlist.iter().find(|rb| {
                            rb.send_time == mail.recv_time
                                && rb.items == *att
                                && !self.linked_mid_by_rid.contains_key(&(uid, rb.rid))
                        }) {
                            self.linked_rid_by_mid.insert((uid, mail.mid), rb.rid);
                            self.linked_mid_by_rid.insert((uid, rb.rid), mail.mid);
                        }
                    }
                }
            }
        }

        let sync_rids: BTreeSet<u64> = self
            .drawn_mids
            .get(&uid)
            .map(|d| {
                d.iter()
                    .filter_map(|&mid| self.linked_rid_by_mid.get(&(uid, mid)).copied())
                    .collect()
            })
            .unwrap_or_default();
        if !sync_rids.is_empty() {
            self.claimed_rids
                .entry(uid)
                .or_default()
                .extend(sync_rids.iter().copied());
            if let Some(rlist) = self.rewards.get_mut(&uid) {
                rlist.retain(|b| !sync_rids.contains(&b.rid));
            }
        }
        let sync_mids: Vec<u64> = self
            .claimed_rids
            .get(&uid)
            .map(|c| {
                c.iter()
                    .filter_map(|&rid| self.linked_mid_by_rid.get(&(uid, rid)).copied())
                    .collect()
            })
            .unwrap_or_default();
        if !sync_mids.is_empty() {
            self.drawn_mids.entry(uid).or_default().extend(sync_mids);
        }
    }
}

fn mail_to_persist_dto(m: &MailMessage) -> DtoValue {
    DtoValue::map([
        ("mid", DtoValue::from(m.mid)),
        ("template_id", DtoValue::from(m.template_id)),
        ("mail_type", DtoValue::from(m.mail_type as u32)),
        ("sender_uid", DtoValue::from(m.sender_uid)),
        ("sender_uname", DtoValue::from(m.sender_uname.as_str())),
        ("subject", DtoValue::from(m.subject.as_str())),
        ("content", DtoValue::from(m.content.as_str())),
        ("recv_time", DtoValue::from(m.recv_time)),
        ("is_read", DtoValue::Bool(m.is_read)),
        (
            "va_extra",
            DtoValue::Map(
                m.va_extra
                    .iter()
                    .map(|(k, v)| (k.clone(), DtoValue::from(v.as_str())))
                    .collect(),
            ),
        ),
    ])
}

fn mail_from_persist_dto(val: &DtoValue) -> Option<MailMessage> {
    let m = val.as_map()?;
    let mid = m.get("mid").and_then(DtoValue::as_u64)?;
    let mail_type = match m.get("mail_type").and_then(DtoValue::as_u32).unwrap_or(2) {
        1 => MailType::Player,
        3 => MailType::Battle,
        _ => MailType::System,
    };
    let va_extra = m
        .get("va_extra")
        .and_then(DtoValue::as_map)
        .map(|em| {
            em.iter()
                .filter_map(|(k, v)| Some((k.clone(), v.as_str()?.to_owned())))
                .collect()
        })
        .unwrap_or_default();
    let str_f = |k| m.get(k).and_then(DtoValue::as_str).unwrap_or("").to_owned();
    Some(MailMessage {
        mid,
        template_id: m.get("template_id").and_then(DtoValue::as_u32).unwrap_or(0),
        mail_type,
        sender_uid: m.get("sender_uid").and_then(DtoValue::as_u64).unwrap_or(0),
        sender_uname: str_f("sender_uname"),
        subject: str_f("subject"),
        content: str_f("content"),
        recv_time: m.get("recv_time").and_then(DtoValue::as_u64).unwrap_or(0),
        is_read: m
            .get("is_read")
            .and_then(DtoValue::as_bool)
            .unwrap_or(false),
        va_extra,
    })
}

fn bundle_to_persist_dto(b: &RewardBundle) -> DtoValue {
    DtoValue::map([
        ("rid", DtoValue::from(b.rid)),
        ("source", DtoValue::from(b.source)),
        ("title", DtoValue::from(b.title.as_str())),
        ("send_time", DtoValue::from(b.send_time)),
        ("expire_time", DtoValue::from(b.expire_time)),
        ("meta_pos", DtoValue::from(b.meta_pos)),
        ("meta_time", DtoValue::from(b.meta_time)),
        (
            "items",
            DtoValue::Array(
                b.items
                    .iter()
                    .copied()
                    .map(RewardEntry::to_triplet_dto)
                    .collect(),
            ),
        ),
    ])
}

fn bundle_from_persist_dto(val: &DtoValue) -> Option<RewardBundle> {
    let m = val.as_map()?;
    Some(RewardBundle {
        rid: m.get("rid").and_then(DtoValue::as_u64)?,
        source: m.get("source").and_then(DtoValue::as_u32).unwrap_or(1),
        title: m
            .get("title")
            .and_then(DtoValue::as_str)
            .unwrap_or("")
            .to_owned(),
        send_time: m.get("send_time").and_then(DtoValue::as_u64).unwrap_or(0),
        expire_time: m.get("expire_time").and_then(DtoValue::as_u64).unwrap_or(0),
        items: m
            .get("items")
            .and_then(DtoValue::as_array)
            .map(|a| a.iter().filter_map(RewardEntry::from_triplet_dto).collect())
            .unwrap_or_default(),
        meta_pos: m.get("meta_pos").and_then(DtoValue::as_u32).unwrap_or(0),
        meta_time: m.get("meta_time").and_then(DtoValue::as_u64).unwrap_or(0),
    })
}

#[derive(Debug, Clone)]
pub struct MailAndRewardCenter {
    next_mid: u64,
    next_rid: u64,
    main: RealmMailbox,
    tm: RealmMailbox,
    redeemed_codes: BTreeMap<u64, BTreeSet<String>>,
    gift_codes: BTreeMap<String, Vec<RewardEntry>>,
}

impl Default for MailAndRewardCenter {
    fn default() -> Self {
        Self::new()
    }
}

impl MailAndRewardCenter {
    pub const DEFAULT_TTL_SECS: u64 = 14 * 86_400;

    pub fn new() -> Self {
        let gift_codes = BTreeMap::from([
            (
                "GSERVERVIP888".into(),
                vec![
                    RewardEntry::Gold(888),
                    RewardEntry::Copper(500_000),
                    RewardEntry::Item { tid: 16012, qty: 5 },
                ],
            ),
            (
                "TANTHU2026".into(),
                vec![
                    RewardEntry::Gold(500),
                    RewardEntry::Item {
                        tid: 16011,
                        qty: 10,
                    },
                ],
            ),
        ]);
        Self {
            next_mid: 50_001,
            next_rid: 80_001,
            main: RealmMailbox::default(),
            tm: RealmMailbox::default(),
            redeemed_codes: BTreeMap::new(),
            gift_codes,
        }
    }

    pub fn send_system_mail(
        &mut self,
        target_uid: u64,
        template_id: u32,
        subject: impl Into<String>,
        content: impl Into<String>,
        attachments: Vec<RewardEntry>,
        now_ts: u64,
    ) -> (MailMessage, Option<RewardBundle>, Vec<PushPacket>) {
        self.main.send_system(
            &mut self.next_mid,
            &mut self.next_rid,
            target_uid,
            template_id,
            2,
            subject.into(),
            content.into(),
            attachments,
            0,
            0,
            now_ts,
            push::MAIL_NEW,
            push::REWARD_NEW,
        )
    }

    pub fn send_tm_system_mail(
        &mut self,
        target_uid: u64,
        template_id: u32,
        subject: impl Into<String>,
        content: impl Into<String>,
        attachments: Vec<RewardEntry>,
        now_ts: u64,
    ) -> (MailMessage, Option<RewardBundle>, Vec<PushPacket>) {
        self.tm.send_system(
            &mut self.next_mid,
            &mut self.next_rid,
            target_uid,
            template_id,
            2,
            subject.into(),
            content.into(),
            attachments,
            0,
            0,
            now_ts,
            PUSH_TM_MAIL_NEW,
            PUSH_TM_REWARD_NEW,
        )
    }

    /// Delivers a typed Reward Center (`reward.getRewardList`) + linked System Mail bundle
    /// using the official `reward_center` `source` ID (`3` = Arena daily rank, `40` = Mine
    /// settlement, `225` = WorldMine settlement, `2` = General) and metadata (`pos`, `time`).
    #[allow(clippy::too_many_arguments)]
    pub fn send_reward_bundle(
        &mut self,
        target_uid: u64,
        is_tm: bool,
        source: u32,
        title: impl Into<String>,
        content: impl Into<String>,
        attachments: Vec<RewardEntry>,
        meta_pos: u32,
        meta_time: u64,
        now_ts: u64,
    ) -> Vec<PushPacket> {
        let (mailbox, mail_topic, reward_topic) = if is_tm {
            (&mut self.tm, PUSH_TM_MAIL_NEW, PUSH_TM_REWARD_NEW)
        } else {
            (&mut self.main, push::MAIL_NEW, push::REWARD_NEW)
        };
        let (_, _, pushes) = mailbox.send_system(
            &mut self.next_mid,
            &mut self.next_rid,
            target_uid,
            0,
            source,
            title.into(),
            content.into(),
            attachments,
            meta_pos,
            meta_time,
            now_ts,
            mail_topic,
            reward_topic,
        );
        pushes
    }

    pub fn send_player_mail(
        &mut self,
        sender: &PlayerState,
        target_uid: u64,
        subject: impl Into<String>,
        content: impl Into<String>,
        now_ts: u64,
    ) -> (DtoValue, PushPacket) {
        self.main.send_player(
            &mut self.next_mid,
            sender,
            target_uid,
            subject.into(),
            content.into(),
            now_ts,
            push::MAIL_NEW,
        )
    }

    pub fn send_tm_player_mail(
        &mut self,
        sender: &PlayerState,
        target_uid: u64,
        subject: impl Into<String>,
        content: impl Into<String>,
        now_ts: u64,
    ) -> (DtoValue, PushPacket) {
        self.tm.send_player(
            &mut self.next_mid,
            sender,
            target_uid,
            subject.into(),
            content.into(),
            now_ts,
            PUSH_TM_MAIL_NEW,
        )
    }

    pub fn get_mail_list(&self, uid: u64) -> DtoValue {
        self.main.get_mail_list(uid)
    }
    pub fn get_tm_mail_list(&self, uid: u64) -> DtoValue {
        self.tm.get_mail_list(uid)
    }
    pub fn read_mail_detail(&mut self, uid: u64, mid: u64, is_tm: bool) -> Option<DtoValue> {
        if is_tm {
            self.tm.read_mail_detail(uid, mid)
        } else {
            self.main.read_mail_detail(uid, mid)
        }
    }
    pub fn read_all_mail(&mut self, uid: u64) -> DtoValue {
        self.main.read_all(uid)
    }
    pub fn read_all_tm_mail(&mut self, uid: u64) -> DtoValue {
        self.tm.read_all(uid)
    }

    pub fn draw_mail_items(
        &mut self,
        player: &mut PlayerState,
        mid: u64,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.main.draw_one(player, mid, now_ts)
    }
    pub fn draw_tm_mail_items(
        &mut self,
        player: &mut PlayerState,
        mid: u64,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.tm.draw_one(player, mid, now_ts)
    }
    pub fn draw_all_mail_items(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.main.draw_all(player, now_ts)
    }
    pub fn draw_tm_all_mail_items(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.tm.draw_all(player, now_ts)
    }

    pub fn get_reward_list(&self, uid: u64, offset: usize, limit: usize, now_ts: u64) -> DtoValue {
        self.main.get_rewards(uid, offset, limit, now_ts)
    }
    pub fn get_tm_reward_list(
        &self,
        uid: u64,
        offset: usize,
        limit: usize,
        now_ts: u64,
    ) -> DtoValue {
        self.tm.get_rewards(uid, offset, limit, now_ts)
    }

    pub fn receive_reward(
        &mut self,
        player: &mut PlayerState,
        rid: u64,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.receive_by_rid_arr(player, &[rid], now_ts)
    }
    pub fn receive_by_rid_arr(
        &mut self,
        player: &mut PlayerState,
        rids: &[u64],
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.main.receive_rids(player, rids, now_ts)
    }
    pub fn receive_tm_by_rid_arr(
        &mut self,
        player: &mut PlayerState,
        rids: &[u64],
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.tm.receive_rids(player, rids, now_ts)
    }

    pub fn redeem_gift_code(
        &mut self,
        player: &mut PlayerState,
        code: &str,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let norm = code.trim().to_ascii_uppercase();
        let entries = self.gift_codes.get(&norm).cloned().ok_or("invalid_code")?;
        let used = self.redeemed_codes.entry(player.uid).or_default();
        if used.contains(&norm) {
            return Err("already_redeemed");
        }
        let pushes = grant_rewards_to_player(player, &entries, now_ts)?;
        used.insert(norm);
        let items_dto = DtoValue::Array(
            entries
                .into_iter()
                .map(RewardEntry::to_triplet_dto)
                .collect(),
        );
        Ok((
            DtoValue::map([("ret", DtoValue::from("ok")), ("reward", items_dto)]),
            pushes,
        ))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let has_codes = self.redeemed_codes.get(&uid).is_some_and(|s| !s.is_empty());
        if !self.main.has_any(uid) && !self.tm.has_any(uid) && !has_codes {
            return None;
        }
        let mut out = BTreeMap::new();
        self.main.export_into(uid, "", &mut out);
        self.tm.export_into(uid, "tm", &mut out);
        out.insert(
            "redeemed_codes".into(),
            DtoValue::Array(
                self.redeemed_codes
                    .get(&uid)
                    .map(|s| s.iter().map(|c| DtoValue::from(c.as_str())).collect())
                    .unwrap_or_default(),
            ),
        );
        Some(DtoValue::Map(out))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else {
            return;
        };
        self.main
            .import_from(uid, "", m, &mut self.next_mid, &mut self.next_rid, true);
        self.tm
            .import_from(uid, "tm", m, &mut self.next_mid, &mut self.next_rid, false);
        if let Some(arr) = m.get("redeemed_codes").and_then(DtoValue::as_array) {
            let set: BTreeSet<String> = arr
                .iter()
                .filter_map(DtoValue::as_str)
                .map(str::to_owned)
                .collect();
            if !set.is_empty() {
                self.redeemed_codes.insert(uid, set);
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::player::BagCategory;

    #[test]
    fn mail_list_is_top_level_array_and_new_mail_push_is_map() {
        let (mut center, mut p) = (
            MailAndRewardCenter::new(),
            PlayerState::new(1001, "ChuaCong", 1),
        );
        let (mail, bundle, pushes) = center.send_system_mail(
            1001,
            0,
            "Quà Hệ Thống",
            "Thưởng đăng nhập",
            vec![RewardEntry::Gold(200)],
            1_700_000_000,
        );

        let mail_push = pushes
            .iter()
            .find(|pk| pk.callback_name == push::MAIL_NEW)
            .unwrap();
        assert!(mail_push.ret.as_map().is_some());
        assert_eq!(
            mail_push.ret.get("mail_type").and_then(DtoValue::as_u32),
            Some(2)
        );
        assert_eq!(
            mail_push.ret.get("template_id").and_then(DtoValue::as_u32),
            Some(0)
        );
        assert_eq!(
            mail_push.ret.get("read_time").and_then(DtoValue::as_u64),
            Some(0)
        );
        let va_extra = mail_push.ret.get("va_extra").unwrap();
        assert!(va_extra.get("data").and_then(DtoValue::as_array).is_some());
        assert!(va_extra.get("color").and_then(DtoValue::as_array).is_some());

        let inbox = center.get_mail_list(1001);
        assert_eq!(
            inbox.as_array().unwrap()[0]
                .get("mid")
                .and_then(DtoValue::as_u64),
            Some(mail.mid)
        );

        center.read_all_mail(1001);
        assert!(
            center.get_mail_list(1001).as_array().unwrap()[0]
                .get("read_time")
                .and_then(DtoValue::as_u64)
                .unwrap()
                > 0
        );

        let (_, p_push) = center.send_player_mail(&p, 1001, "Hi", "Xin chao", 1_700_000_010);
        assert_eq!(
            p_push.ret.get("mail_type").and_then(DtoValue::as_u32),
            Some(1)
        );

        let rb = bundle.unwrap();
        let va_reward = rb
            .to_dto()
            .get("va_reward")
            .and_then(DtoValue::as_array)
            .unwrap()
            .to_vec();
        assert_eq!(
            (
                va_reward.len(),
                va_reward[1].get("description").and_then(DtoValue::as_str)
            ),
            (2, Some("Quà Hệ Thống"))
        );
        let gold_before = p.gold;
        let (claim_ret, _) = center
            .receive_reward(&mut p, rb.rid, 1_700_000_020)
            .unwrap();
        assert_eq!(
            (claim_ret.get("ret").and_then(DtoValue::as_str), p.gold),
            (Some("ok"), gold_before + 200)
        );
    }

    #[test]
    fn draw_mail_items_and_tm_mail_reward_work_idempotently() {
        let (mut center, mut p) = (
            MailAndRewardCenter::new(),
            PlayerState::new(1002, "Tester", 2),
        );
        let (m1, _, _) = center.send_system_mail(
            1002,
            1,
            "Gift 1",
            "Body",
            vec![RewardEntry::Gold(150)],
            1_700_000_100,
        );
        let gold0 = p.gold;
        assert_eq!(
            center
                .draw_mail_items(&mut p, m1.mid, 1_700_000_101)
                .unwrap()
                .0
                .get("ret")
                .and_then(DtoValue::as_str),
            Some("ok")
        );
        assert_eq!(p.gold, gold0 + 150);
        assert_eq!(
            center
                .draw_mail_items(&mut p, m1.mid, 1_700_000_102)
                .unwrap_err(),
            "mail_items_already_drawn"
        );

        let (_, tm_rb, tm_pushes) = center.send_tm_system_mail(
            1002,
            1,
            "TM Gift",
            "TM Body",
            vec![RewardEntry::Gold(300)],
            1_700_000_200,
        );
        assert_eq!(tm_pushes[0].callback_name, PUSH_TM_MAIL_NEW);
        assert_eq!(center.get_tm_mail_list(1002).as_array().unwrap().len(), 1);
        assert_eq!(
            center
                .receive_tm_by_rid_arr(&mut p, &[tm_rb.unwrap().rid], 1_700_000_205)
                .unwrap()
                .0
                .get("ret")
                .and_then(DtoValue::as_str),
            Some("ok")
        );
        assert_eq!(p.gold, gold0 + 450);
    }

    #[test]
    fn mail_and_reward_center_are_mutually_exclusive_in_both_directions_and_across_persist() {
        let (mut center, mut p1) = (
            MailAndRewardCenter::new(),
            PlayerState::new(2001, "MailFirst", 1),
        );
        let gold0 = p1.gold;
        let (m1, rb1, _) = center.send_system_mail(
            2001,
            1,
            "Welcome",
            "Body",
            vec![
                RewardEntry::Gold(10_000),
                RewardEntry::Item {
                    tid: 16012,
                    qty: 10,
                },
            ],
            1_700_001_000,
        );
        let (m2, rb2, _) = center.send_system_mail(
            2001,
            1,
            "GM Gift",
            "Body",
            vec![
                RewardEntry::Gold(500),
                RewardEntry::Item { tid: 16012, qty: 3 },
            ],
            1_700_001_001,
        );
        let (rid1, rid2) = (rb1.unwrap().rid, rb2.unwrap().rid);

        let (draw_ret, _) = center.draw_all_mail_items(&mut p1, 1_700_001_010).unwrap();
        assert_eq!(
            draw_ret
                .get("drawn_mids")
                .and_then(DtoValue::as_array)
                .map(<[_]>::len),
            Some(2)
        );
        assert_eq!((p1.gold, p1.bag.count_by_tid(16012)), (gold0 + 10_500, 13));
        assert!(center
            .get_reward_list(2001, 0, 50, 1_700_001_011)
            .as_array()
            .unwrap()
            .is_empty());
        assert_eq!(
            center
                .receive_by_rid_arr(&mut p1, &[rid1, rid2], 1_700_001_012)
                .unwrap_err(),
            "reward_not_found_or_claimed"
        );
        assert_eq!(
            center
                .receive_reward(&mut p1, rid1, 1_700_001_013)
                .unwrap_err(),
            "reward_not_found_or_claimed"
        );

        let snap1 = center.export_player_state(2001).unwrap();
        let mut reopened = MailAndRewardCenter::new();
        reopened.import_player_state(2001, &snap1);
        assert!(reopened
            .get_reward_list(2001, 0, 50, 1_700_001_020)
            .as_array()
            .unwrap()
            .is_empty());
        assert_eq!(
            reopened
                .receive_by_rid_arr(&mut p1, &[rid1], 1_700_001_021)
                .unwrap_err(),
            "reward_not_found_or_claimed"
        );
        assert_eq!(
            reopened
                .draw_mail_items(&mut p1, m1.mid, 1_700_001_022)
                .unwrap_err(),
            "mail_items_already_drawn"
        );
        assert_eq!(
            reopened
                .draw_mail_items(&mut p1, m2.mid, 1_700_001_023)
                .unwrap_err(),
            "mail_items_already_drawn"
        );

        let mut p2 = PlayerState::new(2002, "RewardFirst", 1);
        let gold2 = p2.gold;
        let (m3, rb3, _) = center.send_system_mail(
            2002,
            1,
            "Welcome 2",
            "Body",
            vec![RewardEntry::Gold(10_000)],
            1_700_002_000,
        );
        let (tm_m, tm_rb, _) = center.send_tm_system_mail(
            2002,
            1,
            "TM Welcome",
            "TM Body",
            vec![RewardEntry::Gold(400)],
            1_700_002_001,
        );
        assert!(center
            .receive_by_rid_arr(&mut p2, &[rb3.unwrap().rid], 1_700_002_010)
            .is_ok());
        assert!(center
            .receive_tm_by_rid_arr(&mut p2, &[tm_rb.unwrap().rid], 1_700_002_011)
            .is_ok());
        assert_eq!(p2.gold, gold2 + 10_400);
        assert_eq!(
            center
                .draw_mail_items(&mut p2, m3.mid, 1_700_002_012)
                .unwrap_err(),
            "mail_items_already_drawn"
        );
        assert!(center
            .draw_all_mail_items(&mut p2, 1_700_002_013)
            .unwrap()
            .0
            .get("drawn_mids")
            .and_then(DtoValue::as_array)
            .unwrap()
            .is_empty());
        assert_eq!(
            center
                .draw_tm_mail_items(&mut p2, tm_m.mid, 1_700_002_014)
                .unwrap_err(),
            "mail_items_already_drawn"
        );
        assert!(center
            .draw_tm_all_mail_items(&mut p2, 1_700_002_015)
            .unwrap()
            .0
            .get("drawn_mids")
            .and_then(DtoValue::as_array)
            .unwrap()
            .is_empty());

        let snap2 = center.export_player_state(2002).unwrap();
        reopened.import_player_state(2002, &snap2);
        assert_eq!(
            reopened
                .draw_mail_items(&mut p2, m3.mid, 1_700_002_020)
                .unwrap_err(),
            "mail_items_already_drawn"
        );
        assert_eq!(
            reopened
                .draw_tm_mail_items(&mut p2, tm_m.mid, 1_700_002_021)
                .unwrap_err(),
            "mail_items_already_drawn"
        );
    }

    #[test]
    fn receive_by_rid_arr_and_tm_deduplicate_intra_batch_rids() {
        let (mut center, mut p) = (
            MailAndRewardCenter::new(),
            PlayerState::new(3001, "DupGuard", 1),
        );
        let gold0 = p.gold;
        let (m1, rb1, _) = center.send_system_mail(
            3001,
            1,
            "Welcome",
            "Body",
            vec![
                RewardEntry::Gold(10_000),
                RewardEntry::Item {
                    tid: 16012,
                    qty: 10,
                },
            ],
            1_700_003_000,
        );
        let rid1 = rb1.unwrap().rid;

        let (claim_ret, _) = center
            .receive_by_rid_arr(&mut p, &[rid1, rid1, rid1], 1_700_003_010)
            .unwrap();
        assert_eq!(
            claim_ret
                .get("claimed_rids")
                .and_then(DtoValue::as_array)
                .unwrap(),
            &[DtoValue::from(rid1)]
        );
        assert_eq!((p.gold, p.bag.count_by_tid(16012)), (gold0 + 10_000, 10));
        assert!(center
            .get_reward_list(3001, 0, 50, 1_700_003_011)
            .as_array()
            .unwrap()
            .is_empty());
        assert_eq!(
            center
                .receive_by_rid_arr(&mut p, &[rid1, rid1], 1_700_003_012)
                .unwrap_err(),
            "reward_not_found_or_claimed"
        );
        assert_eq!(
            center
                .draw_mail_items(&mut p, m1.mid, 1_700_003_013)
                .unwrap_err(),
            "mail_items_already_drawn"
        );

        let (tm_m, tm_rb, _) = center.send_tm_system_mail(
            3001,
            1,
            "TM Gift",
            "TM Body",
            vec![
                RewardEntry::Gold(500),
                RewardEntry::Item { tid: 16012, qty: 3 },
            ],
            1_700_003_020,
        );
        let tm_rid = tm_rb.unwrap().rid;
        let (tm_claim_ret, _) = center
            .receive_tm_by_rid_arr(&mut p, &[tm_rid, tm_rid, tm_rid, tm_rid], 1_700_003_030)
            .unwrap();
        assert_eq!(
            tm_claim_ret
                .get("claimed_rids")
                .and_then(DtoValue::as_array)
                .unwrap(),
            &[DtoValue::from(tm_rid)]
        );
        assert_eq!((p.gold, p.bag.count_by_tid(16012)), (gold0 + 10_500, 13));
        assert!(center
            .get_tm_reward_list(3001, 0, 50, 1_700_003_031)
            .as_array()
            .unwrap()
            .is_empty());
        assert_eq!(
            center
                .receive_tm_by_rid_arr(&mut p, &[tm_rid, tm_rid], 1_700_003_032)
                .unwrap_err(),
            "reward_not_found_or_claimed"
        );
        assert_eq!(
            center
                .draw_tm_mail_items(&mut p, tm_m.mid, 1_700_003_033)
                .unwrap_err(),
            "mail_items_already_drawn"
        );
    }

    #[test]
    fn grant_rewards_atomic_in_place_on_multi_item_bag_full_and_range_isolation() {
        let mut p = PlayerState::new(4001, "AtomicBag", 1);
        p.bag.grid_max.insert(BagCategory::Item, 1);
        let snap = p.clone();
        assert_eq!(
            grant_rewards_to_player(
                &mut p,
                &[
                    RewardEntry::Gold(999),
                    RewardEntry::Item { tid: 16011, qty: 1 },
                    RewardEntry::Item { tid: 16012, qty: 1 },
                ],
                1_700_004_000,
            )
            .unwrap_err(),
            "bag_full"
        );
        assert_eq!(
            p, snap,
            "multi-item bag_full must leave PlayerState untouched without cloning"
        );

        assert!(grant_rewards_to_player(
            &mut p,
            &[
                RewardEntry::Gold(100),
                RewardEntry::Item { tid: 16011, qty: 2 },
                RewardEntry::Item { tid: 16011, qty: 3 },
            ],
            1_700_004_001,
        )
        .is_ok());
        assert_eq!(p.bag.count_by_tid(16011), 5);
    }
}
