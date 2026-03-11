//
//  GCRoomMember.m
//  GCRoom
//
//  Created by alfie on 2022/4/20.
//

#import "QX9_GCRoomMember_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCDatabase.h>
#import "GCRoomMicModel.h"

@implementation QX9_GCRoomMember_MY7

+ (NSArray<NSString *> *)modelPropertyBlacklist {
    return @[@"mic"];
}

/// 构造方法
+ (instancetype)memberWithUser:(GCUserModel *)user {
    QX9_GCRoomMember_MY7 *member = QX9_GCRoomMember_MY7.new;
    member.memberId = user.userId;
    member.user = user;
    member.familyRoomRole = GCFamilyRoomRoleAudience;
    return member;
}

/// 构造方法
+ (instancetype)memberWithId:(int64_t)memberId {
    QX9_GCRoomMember_MY7 *member = QX9_GCRoomMember_MY7.new;
    member.memberId = memberId;
    [member user];
    return member;
}


#pragma mark - Getter
/// 成员Id
- (int64_t)memberId {
    if (_memberId == 0) _memberId = _user.userId;
    return _memberId;
}

/// 获取用户
- (GCUserModel *)user {
    if (!_user) {
        GCUserModel *user = MWCache.user;
        if (_memberId == user.userId) {
            _user = user;
        } else {
            _user = [GCDatabase getUserWithId:_memberId];
            if (!_user) {
                // 如果本地数据库也没有，则新建一个模型，然后发起请求，请求结束后通过 MWDS 进行自动更新
                _user = [GCUserModel new];
                _user.userId = _memberId; 
                [[GCApi new] getUserInfoDetailWithUserId:_memberId access:NO];
            }
        }
    }
    return _user;
}

/// 判断member是否可以发流，在麦上 && 非静音 && 非暂离
- (BOOL)isBroadcast {
    return self.mic.micId && !self.mic.isMute && !self.isLeave;
}

/// 判断member是否房主
- (BOOL)isOwner {
    return self.role == GCRoomRoleOwner || self.familyRoomRole == GCFamilyRoomRoleOwner;
}

/// 判断member是否管理员，如果是房主会返回false
- (BOOL)isAdmin {
    return self.role == GCRoomRoleAdmin;
}

/// 判断member是否有管理权限（房主或管理员）
- (BOOL)isOwnerOrAdmin {
    return self.isOwner || self.isAdmin;
}

/// 判断member是否族长
- (BOOL)isLeader {
    return self.familyRole == GCFamilyRoleLeader;
}

/// 判断member是否主持人
- (BOOL)isHost {
    return self.mic.micId == GCId_HostMic;
}

/// 判断member是否嘉宾
- (BOOL)isGuest {
    return self.mic.micId == GCId_GuestMic;
}


#pragma mark - Set
/// 下麦，重置数据
- (void)resetOffMic { 
    self.mic = nil;
    self.familyRoomRole = GCFamilyRoomRoleAudience;
}

- (void)setMic:(GCRoomMicModel *)mic {
    if (!mic && _mic.micId == GCId_HostMic) {
        MWLog(@"-------------------------- asd --------------------------");
    }
    _mic = mic;
}

@end
