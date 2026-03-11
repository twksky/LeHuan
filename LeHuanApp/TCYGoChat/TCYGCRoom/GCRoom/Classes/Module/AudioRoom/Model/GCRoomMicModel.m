//
//  GCRoomMicModel.m
//  GCRoom
//
//  Created by alfie on 2022/4/20.
//

#import "GCRoomMicModel.h"

@interface GCRoomMicModel ()

/** 麦上成员是否房主，用于首次转化服务端数据，麦位数据发生变化后，该属性不可靠 */
@property (nonatomic, assign) BOOL      isOwnerRole;

@end

@implementation GCRoomMicModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"micId" : @"id",
        @"isLock" : @"lock",
        @"memberId" : @"userId",
        @"isOwnerRole" : @"role",
    };
}

/// 构造默认麦位数据
+ (instancetype)modelWithMicId:(int64_t)micId {
    GCRoomMicModel *mic = GCRoomMicModel.new;
    mic.micId = micId;
    return mic;
}

///// 更新麦位数据
//- (void)updateFromMic:(GCRoomMicModel *)mic {
//    if (_micId != mic.micId) return;
//    // 更新麦位状态
//    switch (mic.status) {
//        case GCMicStatusOff:
//            [self reset];
//            break;
//        case GCMicStatusUnmute:
//            _isMute = NO;
//            _status = GCMicStatusUnmute;
//            break;
//        case GCMicStatusMute:
//            _isMute = YES;
//            _status = GCMicStatusMute;
//            break;
//        default:
//            break;
//    }
//    // 更新锁
//    _isLock = mic.isLock;
//    _memberId = mic.memberId;
//    _member = mic.member;
//    _isLock = mic.isLock;
//
//}


#pragma mark - Getter
- (QX9_GCRoomMember_MY7 *)member {
    if (!_member && _memberId > 0) {
        _member = QX9_GCRoomMember_MY7.new;
        _member.memberId = _memberId;
        _member.familyRoomRole = _isOwnerRole ? GCFamilyRoomRoleOwner : GCFamilyRoomRoleBroadcaster;
        _member.mic = self;
    }
    return _member;
}

/// memberId没有实时更新，在getter方法做个兼容
- (int64_t)memberId {
    return _member.memberId ?: _memberId;
}


#pragma mark - Set
/// 设置是否在说话状态（这里修改的是成员变量，不触发KVO）
- (void)setSpeaking:(BOOL)speaking {
    _isSpeaking = speaking;
}

/// 用户下麦，重置麦位数据
- (void)resetOffMic {
    _memberId = 0;
    _status = GCMicStatusOff;
    self.isSpeaking = NO;
    self.isMute = NO;
    self.member = nil;
}


@end
