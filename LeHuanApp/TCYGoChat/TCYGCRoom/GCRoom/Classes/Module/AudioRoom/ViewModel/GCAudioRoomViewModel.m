//
//  GCAudioRoomViewModel.m
//  GCRoom
//
//  Created by alfie on 2022/3/27.
//

#import "GCAudioRoomViewModel.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import "QX9_GCAudioPlayRoomInfoModel_MY7.h"

@implementation GCAudioRoomViewModel


#pragma mark - 🌺🌺Getter
/// 消息数据
- (NSMutableArray<GCMessage *> *)msgs {
    if (!_msgs) {
        _msgs = NSMutableArray.array;
    }
    return _msgs;
}

/// 房间设置Item数据源
- (NSArray <QX9_GCRoomSettingItemModel_MY7 *> *)settingItems {
    NSMutableArray *items = NSMutableArray.array;
    if (self.mode == GCRoomModeFamily) {
        // 家族语聊房
        if (self.localMember.isOwner) {
            [items addObject:[QX9_GCRoomSettingItemModel_MY7 modelWithType:(GCRoomSettingItemTypeInfo) image:[GCRoomModuleService imageNamed:@"room_setting_info"] title:@"房间信息"]];
        }
        [items addObject:[QX9_GCRoomSettingItemModel_MY7 modelWithType:(GCRoomSettingItemTypeInviteFriend) image:[GCRoomModuleService imageNamed:@"room_setting_inviteFriend"] title:@"邀请好友"]];
        [items addObject:[QX9_GCRoomSettingItemModel_MY7 modelWithType:(GCRoomSettingItemTypeCloseSpecialEffects) image:[GCRoomModuleService imageNamed:@"room_setting_closeSpecialEffects"] title:MWCache.audioRoomEffectEnable ? @"关闭特效" : @"打开特效"]];
        //            [GCRoomSettingItemModel modelWithType:(GCRoomSettingItemTypeInfo) image:[GCRoomModuleService imageNamed:@"room_setting_closeEffects"] title:@"关闭效果"],
        if (self.localMember.isOwner) {
            [items addObject:[QX9_GCRoomSettingItemModel_MY7 modelWithType:(GCRoomSettingItemTypeClearHot) image:[GCRoomModuleService imageNamed:@"room_setting_clearHot"] title:@"清空热度"]];
        }
    } else {
        // 娱乐语聊房
        if (self.localMember.isOwnerOrAdmin) {
            [items addObject:[QX9_GCRoomSettingItemModel_MY7 modelWithType:(GCRoomSettingItemTypeInfo) image:[GCRoomModuleService imageNamed:@"room_setting_info"] title:@"房间设置"]];
        }
        [items addObject:[QX9_GCRoomSettingItemModel_MY7 modelWithType:(GCRoomSettingItemTypeInviteFriend) image:[GCRoomModuleService imageNamed:@"room_setting_inviteFriend"] title:@"邀请好友"]];
        [items addObject:[QX9_GCRoomSettingItemModel_MY7 modelWithType:(GCRoomSettingItemTypeCloseSpecialEffects) image:[GCRoomModuleService imageNamed:@"room_setting_closeSpecialEffects"] title:MWCache.audioRoomEffectEnable ? @"关闭特效" : @"打开特效"]];
        if (self.localMember.isOwnerOrAdmin) {
            [items addObject:[QX9_GCRoomSettingItemModel_MY7 modelWithType:(GCRoomSettingItemTypeClearHot) image:[GCRoomModuleService imageNamed:@"room_setting_clearHot"] title:@"清空热度"]];
        }
    }
    return items;
}

/// ChatBar数据
- (QX9_GCAudioRoomChatBarViewModel_MY7 *)chatBarVm {
    if (!_chatBarVm) {
        // 返回默认数据
        _chatBarVm = QX9_GCAudioRoomChatBarViewModel_MY7.new;
        [self updateChatBarItems];
    }
    return _chatBarVm;
}

/// 房间页面高度
- (CGFloat)room_H {
    if (_room_H == 0) {
        _room_H = UIScreen.mainScreen.bounds.size.height;
    }
    return _room_H;
}

/// 房间页面导航栏高度
- (CGFloat)room_navi_H {
    if (_room_navi_H == 0) {
        _room_navi_H = NaviBar_H;
    }
    return _room_navi_H;
}

/// 获取当前语聊房会话类型
- (GCConversationType)conversationType {
    return self.mode == GCRoomModeFamily ? GCConversationTypeAudioRoom : GCConversationTypePlayAudioRoom;
}


#pragma mark - Get房间信息
/// 房间模式
- (GCRoomMode)mode {
    if (_room) return _room.mode;
    return _mode;
}

/// 获取房间封面
- (NSString *)coverUrl {
    return self.room.coverUrl.length ? self.room.coverUrl : self.owner.user.avatar;
}

/// 获取房间背景图
- (UIImage *)backgroundImage {
    switch (self.mode) {
        case GCRoomModeAuction:
            return [GCRoomModuleService imageNamed:@"room_bg_0"];
            
        case GCRoomModeMatchMaking:
            return [GCRoomModuleService imageNamed:@"room_bg_matchMaking"];
            
        default: {
            UIImage *image = [GCRoomModuleService imageNamed:[NSString stringWithFormat:@"room_bg_%lld", self.room.backgroundImageId]];
            return image ?: [GCRoomModuleService imageNamed:@"room_bg_0"];
        }
            break;
    }
}


#pragma mark - Get成员
/// 房间成员
- (NSMutableArray<QX9_GCRoomMember_MY7 *> *)members {
    if (!_members) {
        _members = NSMutableArray.array;
    }
    return _members;
}

/// 说话中的成员
- (NSMutableDictionary *)speakingMembers {
    if (!_speakingMembers) {
        _speakingMembers = NSMutableDictionary.dictionary;
    }
    return _speakingMembers;
}

/// 自己对于的成员信息
- (QX9_GCRoomMember_MY7 *)localMember {
    if (!_localMember && _room) {
        GCUserModel *user = MWCache.user;
        for (GCRoomMicModel *mic in self.mics) {
            if (mic.member.memberId == user.userId) {
                _localMember = mic.member;
                break;
            }
        }
        if (!_localMember && _owner.memberId == user.userId) _localMember = _owner;
        if (!_localMember) _localMember = [QX9_GCRoomMember_MY7 memberWithUser:user];
    }
    return _localMember;
}

/// 房主
- (QX9_GCRoomMember_MY7 *)owner {
    if (!_owner && _room.ownerId > 0) {
        for (GCRoomMicModel *mic in self.mics) {
            if (mic.member.memberId == _room.ownerId) {
                _owner = mic.member;
                return _owner;
            }
        }
    }
    return _owner;
}

/// 主持人
- (QX9_GCRoomMember_MY7 *)host {
    if (!_host) {
        for (GCRoomMicModel *mic in self.mics) {
            if (mic.micId == GCId_HostMic) {
                if (mic.member.memberId) self.host = mic.member;
                break;
            }
        }
    }
    return _host;
}

/// 嘉宾
- (QX9_GCRoomMember_MY7 *)guest {
    if (!_guest) {
        for (GCRoomMicModel *mic in self.mics) {
            if (mic.micId == GCId_GuestMic) {
                if (mic.member.memberId) self.guest = mic.member;
                break;
            }
        }
    }
    return _guest;
}

/// 获取所有上麦的家族成员，不包含自己
- (NSMutableArray <QX9_GCRoomMember_MY7 *> *)onMicFamilyMembersExclusiveMe {
    NSMutableArray *members = NSMutableArray.array;
    int64_t userId = self.localMember.user.userId;
    for (GCRoomMicModel *mic in self.mics) {
        if (mic.member.familyRole != GCFamilyRoleVisitor && mic.member.user.userId != userId) [members addObject:mic.member];
    }
    return members;
}


#pragma mark - Get麦位
/// 主持人对应的麦位信息
- (GCRoomMicModel *)hostMic {
    if (!_hostMic) {
        for (GCRoomMicModel *mic in self.mics) {
            if (mic.micId == GCId_HostMic) {
                _hostMic = mic;
                break;
            }
        }
    }
    return _hostMic;
}

/// 嘉宾对应的麦位信息
- (GCRoomMicModel *)guestMic {
    if (!_guestMic) {
        for (GCRoomMicModel *mic in self.mics) {
            if (mic.micId == GCId_GuestMic) {
                _guestMic = mic;
                break;
            }
        }
    }
    return _guestMic;
}

/// 所有麦位数据
- (NSMutableArray <GCRoomMicModel *> *)mics {
    if (!_mics) {
        int maxCount = self.maxMicsCount;
        _mics = [NSMutableArray arrayWithCapacity:maxCount];
        for (int i = 1; i <= maxCount; i++) {
            [_mics addObject:[GCRoomMicModel modelWithMicId:i]];
        }
    }
    return _mics;
}

/// 所有普通麦位数据
- (NSMutableArray<GCRoomMicModel *> *)memberMics {
    if (!_memberMics && _mics) {
        _memberMics = _mics.mutableCopy;
        // 移除主持人和嘉宾麦位数据（id < 0）
        for (GCRoomMicModel *mic in _mics) {
            if (mic.micId > 0) break;
            [_memberMics removeObject:mic];
        }
    }
    return _memberMics;
}

/// 相亲房配对麦位数据
- (NSMutableArray<QX9_GCMatchMakingMicModel_MY7 *> *)matchMakingMics {
    if (!_matchMakingMics) {
        _matchMakingMics = NSMutableArray.array;
    }
    return _matchMakingMics;
}

/// 未成功配对麦位数据
- (NSMutableArray<GCRoomMicModel *> *)unmatchedMics {
    if (!_unmatchedMics) {
        _unmatchedMics = NSMutableArray.array;
    }
    return _unmatchedMics;
}

/// 获取所有已上麦的成员麦位
- (NSMutableArray <GCRoomMicModel *> *)onMemberMics {
    NSMutableArray *mics = NSMutableArray.array;
    for (GCRoomMicModel *mic in self.mics) {
        if (mic.member.memberId > 0) [mics addObject:mic];
    }
    return mics;
}

/// 获取所有家族成员上麦的麦位，包含自己
- (NSMutableArray <GCRoomMicModel *> *)onFamilyMics {
    NSMutableArray *mics = NSMutableArray.array;
    for (GCRoomMicModel *mic in self.mics) {
        if (mic.member.familyRole != GCFamilyRoleVisitor) [mics addObject:mic];
    }
    return mics;
}

/// 根据用户Id获取对应麦位，如果不存在，返回nil
- (GCRoomMicModel *)getMicWithUserId:(int64_t)userId {
    for (GCRoomMicModel *mic in self.mics) {
        if (mic.member.memberId == userId) return mic;
    }
    return nil;
}

/// 根据micId获取对应麦位，如果不存在，返回nil
- (GCRoomMicModel *)getMicWithMicId:(int64_t)micId {
    switch (micId) {
        case GCId_HostMic: return self.hostMic;
        case GCId_GuestMic: return self.guestMic;
        case 0: return nil;
        default: {
            return self.memberMics[micId-1];
        }
            return nil;
    }
}

/// 最大麦位数量
- (int)maxMicsCount {
    switch (self.mode) {
        case GCRoomModeAuction: return 10;
        case GCRoomModeMatchMaking: return 9;
        default: return 8;
    }
}

/// 返回自己是否为暂离的已配对嘉宾
- (BOOL)isOfflineMatchedMember {
    return self.room.mode == GCRoomModeMatchMaking && self.room.isMatched && self.localMember.mic.datingMicModel && self.localMember.status == GCRoomMemberStatusOffline;
}


#pragma mark - Get富文本
/// 热度icon富文本-红色
+ (NSAttributedString *)hotAttribute {
    static NSAttributedString *hotAttribute;
    if (!hotAttribute) {
        UIImage *image = [GCRoomModuleService imageNamed:@"room_mic_hot"];
        NSTextAttachment *attachment = NSTextAttachment.new;
        attachment.image = image;
        attachment.bounds = CGRectMake(0, -1.5, 8, 8);
        hotAttribute = [NSAttributedString attributedStringWithAttachment:attachment];
    }
    return hotAttribute;
}

/// 无热度icon富文本-灰色
+ (NSAttributedString *)noHotAttribute {
    static NSAttributedString *hotAttribute;
    if (!hotAttribute) {
        UIImage *image = [GCRoomModuleService imageNamed:@"room_mic_hot_gray"];
        NSTextAttachment *attachment = NSTextAttachment.new;
        attachment.image = image;
        attachment.bounds = CGRectMake(0, -1.5, 8, 8);
        hotAttribute = [NSAttributedString attributedStringWithAttachment:attachment];
    }
    return hotAttribute;
}


#pragma mark - Get流程名称
/// 拍拍房
- (NSString *)auctionStatusName {
    switch (self.room.auctionStatus) {
        case GCRoomAuctionStatusPrepare:
            return @"准备中";
            break;
        case GCRoomAuctionStatusStart:
            return @"拍拍中";
            break;
        case GCRoomAuctionStatusDone:
            return @"关系见证";
            break;

        default:
            break;
    }
    return @"初始化";
}

/// 相亲房
- (NSString *)matchMarkingStatusName {
    switch (self.room.matchMakingStatus) {
        case GCRoomMatchMakingStatusPrepare:
            return @"初始化";
        case GCRoomMatchMakingStatusIntroduction:
            return @"自我介绍";
            break;
        case GCRoomMatchMakingStatusMatching:
            return @"心动选择";
            break;
        case GCRoomMatchMakingStatusMatched:
            return @"心动公布";
            break;
        case GCRoomMatchMakingStatusDating:
            return @"心动约会";
            break;
        default:
            break;
    }
    return @"";
}


#pragma mark - 🌺🌺Update
#pragma mark - 更新ChatBarItem
/// 更新ChatBar的按钮Item
- (void)updateChatBarItems {
    [_chatBarVm.items removeAllObjects];
    switch (self.mode) {
        case GCRoomModeAuction:
            [self addAuctionChatBarItems];
            break;
        case GCRoomModeMatchMaking:
            [self addMatchMakingChatBarItems];
            break;
        default:
            [self addFamilyChatBarItems];
            break;
    }
}

/// 添加家族语聊房ChatBar
- (void)addFamilyChatBarItems {
    // 礼物按钮
    [_chatBarVm.items addObject:[GCAudioRoomChatBarItemModel modelWithType:(GCAudioRoomChatBarItemTypeGift) image:[GCRoomModuleService imageNamed:@"room_chatBar_gift"] selectedImage:nil]];
    // 在麦上展示静音按钮
    if (self.localMember.mic) {
        [_chatBarVm.items addObject:[GCAudioRoomChatBarItemModel modelWithType:(GCAudioRoomChatBarItemTypeMute) image:[GCRoomModuleService imageNamed:@"room_chatBar_unmute"] selectedImage:[GCRoomModuleService imageNamed:@"room_chatBar_mute"]]];
    }
    // 房主不展示上下麦
    if (!self.localMember.isOwner) {
        [_chatBarVm.items addObject:[GCAudioRoomChatBarItemModel modelWithType:(GCAudioRoomChatBarItemTypeMic) image:[GCRoomModuleService imageNamed:@"room_chatBar_onMic"] selectedImage:[GCRoomModuleService imageNamed:@"room_chatBar_offMic"]]];
    }
    // 更多按钮
    [_chatBarVm.items addObject:[GCAudioRoomChatBarItemModel modelWithType:(GCAudioRoomChatBarItemTypeMore) image:[GCRoomModuleService imageNamed:@"room_chatBar_more"] selectedImage:nil]];
}

/// 添加拍拍房ChatBar
- (void)addAuctionChatBarItems {
    // 礼物按钮
    [_chatBarVm.items addObject:[GCAudioRoomChatBarItemModel modelWithType:(GCAudioRoomChatBarItemTypeGift) image:[GCRoomModuleService imageNamed:@"room_chatBar_gift"] selectedImage:nil]];
    // 在麦上展示静音按钮
    if (self.localMember.mic) {
        [_chatBarVm.items addObject:[GCAudioRoomChatBarItemModel modelWithType:(GCAudioRoomChatBarItemTypeMute) image:[GCRoomModuleService imageNamed:@"room_chatBar_unmute"] selectedImage:[GCRoomModuleService imageNamed:@"room_chatBar_mute"]]];
    }
    // 上麦申请列表按钮
    if (self.localMember.isOwnerOrAdmin) {
        // 房主或管理员 && 存在上麦申请的情况，展示申请列表按钮
        if (self.onMicRequestsNum) {
            [_chatBarVm.items addObject:[GCAudioRoomChatBarItemModel modelWithType:(GCAudioRoomChatBarItemTypeOnMicRequests) image:[GCRoomModuleService imageNamed:@"room_chatBar_requestList"] selectedImage:nil]];
        }
    } else {
        // 非房主或管理员，自己在上麦申请中，展示按钮
        if (self.localMember.isOnMicRequest) {
            [_chatBarVm.items addObject:[GCAudioRoomChatBarItemModel modelWithType:(GCAudioRoomChatBarItemTypeOnMicRequests) image:[GCRoomModuleService imageNamed:@"room_chatBar_requestList"] selectedImage:nil]];
        }
    }
    // 非主持人 && 非嘉宾 && 自己不在上麦申请中，展示上下麦按钮
    if (!self.localMember.isHost && !self.localMember.isGuest && !self.localMember.isOnMicRequest) {
        [_chatBarVm.items addObject:[GCAudioRoomChatBarItemModel modelWithType:(GCAudioRoomChatBarItemTypeMic) image:[GCRoomModuleService imageNamed:@"room_chatBar_onMic"] selectedImage:[GCRoomModuleService imageNamed:@"room_chatBar_offMic"]]];
    }
    // 更多按钮
    [_chatBarVm.items addObject:[GCAudioRoomChatBarItemModel modelWithType:(GCAudioRoomChatBarItemTypeMore) image:[GCRoomModuleService imageNamed:@"room_chatBar_more"] selectedImage:nil]];
}

/// 添加相亲房ChatBar
- (void)addMatchMakingChatBarItems {
    // 礼物按钮
    [_chatBarVm.items addObject:[GCAudioRoomChatBarItemModel modelWithType:(GCAudioRoomChatBarItemTypeGift) image:[GCRoomModuleService imageNamed:@"room_chatBar_gift"] selectedImage:nil]];
    // 在麦上 && 非暂离状态，展示静音按钮
    if (self.localMember.mic && !self.localMember.isLeave) {
        [_chatBarVm.items addObject:[GCAudioRoomChatBarItemModel modelWithType:(GCAudioRoomChatBarItemTypeMute) image:[GCRoomModuleService imageNamed:@"room_chatBar_unmute"] selectedImage:[GCRoomModuleService imageNamed:@"room_chatBar_mute"]]];
    }
    // 上麦申请列表按钮
    if (self.localMember.isOwnerOrAdmin) {
        // 房主或管理员 && 存在上麦申请的情况，展示申请列表按钮
        if (self.onMicRequestsNum) {
            [_chatBarVm.items addObject:[GCAudioRoomChatBarItemModel modelWithType:(GCAudioRoomChatBarItemTypeOnMicRequests) image:[GCRoomModuleService imageNamed:@"room_chatBar_requestList"] selectedImage:nil]];
        }
    } else {
        // 非房主或管理员，自己在上麦申请中，展示按钮
        if (self.localMember.isOnMicRequest) {
            [_chatBarVm.items addObject:[GCAudioRoomChatBarItemModel modelWithType:(GCAudioRoomChatBarItemTypeOnMicRequests) image:[GCRoomModuleService imageNamed:@"room_chatBar_requestList"] selectedImage:nil]];
        }
    }
    // 非主持人 && 自己不在上麦申请中，展示上下麦按钮
    if (!self.localMember.isHost && !self.localMember.isOnMicRequest) {
        [_chatBarVm.items addObject:[GCAudioRoomChatBarItemModel modelWithType:(GCAudioRoomChatBarItemTypeMic) image:[GCRoomModuleService imageNamed:@"room_chatBar_onMic"] selectedImage:[GCRoomModuleService imageNamed:@"room_chatBar_offMic"]]];
    }
    // 更多按钮
    [_chatBarVm.items addObject:[GCAudioRoomChatBarItemModel modelWithType:(GCAudioRoomChatBarItemTypeMore) image:[GCRoomModuleService imageNamed:@"room_chatBar_more"] selectedImage:nil]];
}


#pragma mark - 更新数据
/// 更新房间模式
- (void)updateRoomMode:(GCRoomMode)mode {
    // 清空申请数量
    self.onMicRequestsNum = 0;
    self.localMember.isOnMicRequest = NO;
    [self updateMicsWhenRoomModeChange:mode];
    self.mode = self.room.mode = mode;
}

/// 房间模式更新时，更新麦位数据
- (void)updateMicsWhenRoomModeChange:(GCRoomMode)mode {
    if (mode == GCRoomModeMatchMaking) {
        // 相亲房，需要删除嘉宾麦位
        if (self.guestMic && [self.mics containsObject:self.guestMic]) {
            [self.mics removeObject:self.guestMic];
            _guestMic = nil;
            _guest = nil;
        }
    } else {
        // 拍拍房，需要添加嘉宾麦位
        GCRoomMicModel *guestMic;
        for (GCRoomMicModel *mic in self.mics) {
            if (mic.micId == GCId_GuestMic) {
                guestMic = mic;
                break;
            }
        }
        if (!guestMic) {
            guestMic = [GCRoomMicModel modelWithMicId:GCId_GuestMic];
            guestMic.roomId = self.roomId;
            [self.mics insertObject:guestMic atIndex:1];
            _guestMic = guestMic;
        }
    }
}

/// 获取到最新的房间数据，更新VM内部数据
- (void)updateFromRoomData:(NSDictionary *)data {
    
    _room = [QX9_GCRoomModel_MY7 yy_modelWithJSON:[data valueForKey:@"roomInfo"]];
    _channel = [GCRoomChannelModel yy_modelWithJSON:[data valueForKey:@"agoraToken"]];
    _room.systemTip = [data valueForKey:@"officialAnnouncement"];
    NSArray *micsJson = [data valueForKey:@"micList"];
    _mics = nil;
    // 更新麦位数据
    int maxIndex = self.maxMicsCount - 1;
    for (int i = 0; i < micsJson.count; i++) {
        NSDictionary *dic = micsJson[i];
        NSDictionary *micDic = [dic valueForKey:@"posInfo"];
        GCRoomMicModel *mic = [GCRoomMicModel yy_modelWithJSON:micDic];
        if (mic) {
            // 更新麦位静音状态
            if (mic.status == GCMicStatusMute) mic.isMute = YES;
            [self.mics replaceObjectAtIndex:i withObject:mic];
            QX9_GCRoomMember_MY7 *member = [QX9_GCRoomMember_MY7 yy_modelWithJSON:dic];
            mic.memberId = member.user.userId;
            mic.member = member;
            member.mic = mic;
            member.familyRole = (GCFamilyRole)[[micDic valueForKey:@"familyRole"] intValue];
            member.status = [[micDic valueForKey:@"offline"] intValue];
            member.offlineTimestamp = [[micDic valueForKey:@"offlineCountdownEndTime"] longLongValue];
            member.isLeave = [[micDic valueForKey:@"leave"] boolValue];
            member.familyRoomRole = mic.memberId == _room.ownerId ? GCFamilyRoomRoleOwner : GCFamilyRoomRoleBroadcaster;
        }
        if (i == maxIndex) break;
    }
    [self resetLocalMember];
    self.localMember.isOnMicRequest = [[data valueForKey:@"hasAppliedMic"] boolValue];
    self.localMember.role = [[data valueForKey:@"role"] intValue];
    if (self.mode == GCRoomModeFamily) {
        // 家族语聊房，房主从麦上遍历获取
        [self resetOwner];
    } else {
        // 娱乐语聊房，会返回房主信息
        GCUserModel *ownerUser = [GCUserModel yy_modelWithJSON:[data valueForKeyPath:@"roomInfo.owner"]];
        _owner = [QX9_GCRoomMember_MY7 memberWithUser:ownerUser];
        _owner.role = GCRoomRoleOwner;
        self.onMicRequestsNum = [[data valueForKey:@"micApplyNum"] longLongValue];
        // 将相亲房数据更新到member
        QX9_GCMatchMakingModel_MY7 *matchMaking = [QX9_GCMatchMakingModel_MY7 yy_modelWithJSON:[data valueForKey:@"blindDateInfo"]];
        [self updateMatchMaking:matchMaking];
    }
    
    //在麦位配置后面
    
    if (_mode != _room.mode) {
        self.mode = _room.mode;
        if (_mics) {
            [self updateMicsWhenRoomModeChange:_room.mode];
        }
    }
    if (_roomId == MWCache.myAudioRoomInfo.roomId && _mode != MWCache.myAudioRoomInfo.type) {
        MWCache.myAudioRoomInfo.type = _mode;
    }
    // 另一个房间的状态重置为准备中
    if (_mode == GCRoomModeMatchMaking) {
        _room.auctionStatus = GCRoomAuctionStatusPrepare;
    } else {
        _room.matchMakingStatus = GCRoomMatchMakingStatusPrepare;
    }
//放最后
    _auction = [QX9_GCAuctionModel_MY7 yy_modelWithJSON:[data valueForKey:@"auctionInfo"]];

}

/// 将相亲房数据更新到member
- (void)updateMatchMaking:(QX9_GCMatchMakingModel_MY7 *)matchMaking {
    self.matchedAnimationExpireTime = matchMaking.animationTime;
    // 更新member的配对数据
    for (GCMatchMakingInfoModel *info in matchMaking.infos) {
        GCRoomMicModel *mic = [self getMicWithUserId:info.userId];
        GCRoomMicModel *matchMic = [self getMicWithUserId:info.targetId];
        // 如果有一个不在麦上，则选择数据无效
        if (!mic || !matchMic) {
            mic.matchMic = nil;
            continue;
        }
        mic.matchMic = matchMic;
    }
    // 心动约会环节，需要使用另一种组合配对模型
    if (self.room.isMatched) {
        [self updateMatchMakingDatingMics];
    }
}

/// 更新心动约会环节的配对模型
- (void)updateMatchMakingDatingMics {
    [self.matchMakingMics removeAllObjects];
    [self.unmatchedMics removeAllObjects];
    // 将麦位数据组合成 GCMatchMakingMicModel
    for (GCRoomMicModel *mic in self.memberMics) {
        if (!mic.member.memberId) continue;
        // 没有匹配麦位，添加到未配对数组
        if (!mic.matchMic) {
            [self.unmatchedMics addObject:mic];
            continue;
        }
        // 如果不是互相心动，则匹配失败，添加到未配对数组
        if (mic.matchMic.matchMic != mic) {
            [self.unmatchedMics addObject:mic];
            continue;
        }
        // 如果麦位Id大于配对的麦位Id，说明是重复配对
        if (mic.micId > mic.matchMic.micId) continue;
        QX9_GCMatchMakingMicModel_MY7 *model = QX9_GCMatchMakingMicModel_MY7.new;
        model.leftMic = mic;
        model.rightMic = mic.matchMic;
        model.leftMic.datingMicModel = model.rightMic.datingMicModel = model;
        // 如果数组中存在元素，则进行链表绑定
        QX9_GCMatchMakingMicModel_MY7 *pre = self.matchMakingMics.lastObject;
        if (pre) {
            pre.next = model;
            model.pre = pre;
        }
        [self.matchMakingMics addObject:model];
    }
    // 按照心动值，重新排序
    self.matchMakingMics = [self.matchMakingMics sortedArrayUsingComparator:^NSComparisonResult(QX9_GCMatchMakingMicModel_MY7 *obj1, QX9_GCMatchMakingMicModel_MY7 *obj2) {
        int64_t heartValue1 = obj1.heartValue;
        int64_t heartValue2 = obj2.heartValue;
        if (heartValue1 == heartValue2) {
            return obj1.leftMic.micId > obj2.leftMic.micId ? NSOrderedDescending : NSOrderedAscending;
        }
        return heartValue1 > heartValue2 ? NSOrderedAscending : NSOrderedDescending;
    }].mutableCopy;
    // 排序后，将排名记录到麦位上
    for (int i = 0; i < self.matchMakingMics.count; i++) {
        QX9_GCMatchMakingMicModel_MY7 *model = self.matchMakingMics[i];
        model.leftMic.heartRank = model.rightMic.heartRank = i;
    }
}

/// 麦位热度更新后，重新统计心动值排名
- (void)updateMicHeartRank:(GCRoomMicModel *)mic {
    if (self.mode != GCRoomModeMatchMaking) return;
    if (!self.room.isMatched) return;
    // 不是成功匹配的麦位，过滤
    if (!mic.matchMic) return;
    // 按照心动值，重新排序
    self.matchMakingMics = [self.matchMakingMics sortedArrayUsingComparator:^NSComparisonResult(QX9_GCMatchMakingMicModel_MY7 *obj1, QX9_GCMatchMakingMicModel_MY7 *obj2) {
        int64_t heartValue1 = obj1.heartValue;
        int64_t heartValue2 = obj2.heartValue;
        if (heartValue1 == heartValue2) {
            return obj1.leftMic.micId > obj2.leftMic.micId ? NSOrderedDescending : NSOrderedAscending;
        }
        return heartValue1 > heartValue2 ? NSOrderedAscending : NSOrderedDescending;
    }].mutableCopy;
    // 记录旧的排名
    int rankIndex = mic.heartRank;
    // 排序后，将排名记录到麦位上
    for (int i = 0; i < self.matchMakingMics.count; i++) {
        QX9_GCMatchMakingMicModel_MY7 *model = self.matchMakingMics[i];
        model.leftMic.heartRank = model.rightMic.heartRank = i;
    }
    // 如果排名发生变化，刷新列表
    if (rankIndex != mic.heartRank) {
        self.updateMatchMakingDatingMic = YES;
    }
}

/// 用户离开房间（主动离开、掉线离开、被踢出），更新数据
- (void)updateLeaveRoomMember:(int64_t)memberId {
//    GCRoomMicModel *mic = [self getMicWithUserId:memberId];
//    if (mic) [self member:mic.member offMicSuccess:mic];
}


#pragma mark - 重置
/// 重置房主的成员
- (void)resetOwner {
    _owner = nil;
    self.owner.familyRoomRole = GCFamilyRoomRoleOwner;
}

/// 重置主持人的成员（主持人变化或掉线重连时调用）
- (void)resetHost {
    _host = nil;
//    self.host = self.host;
}

/// 重置嘉宾的成员（嘉宾变化或掉线重连时调用）
- (void)resetGuest {
    _guest = nil;
//    self.guest = self.guest;
}

/// 重置自己的成员
- (void)resetLocalMember {
    _localMember = nil;
}

/// 游戏结束，重置拍拍房数据
- (void)resetAuction {
    [self resetGuest];
    self.auction = nil;
}

/// 游戏结束，重置相亲房数据
- (void)resetMatchMaking {
    self.matchedAnimationExpireTime = 0;
    self.didPlayMatchedAnimation = NO;
    [self.matchMakingMics removeAllObjects];
    [self.unmatchedMics removeAllObjects];
    for (GCRoomMicModel *mic in self.memberMics) {
        mic.matchMic = nil;
    }
}


@end
