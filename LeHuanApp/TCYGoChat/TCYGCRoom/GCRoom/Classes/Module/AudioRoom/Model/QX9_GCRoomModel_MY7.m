//
//  GCRoomModel.m
//  GCRoom
//
//  Created by alfie on 2022/4/20.
//

#import "QX9_GCRoomModel_MY7.h"

@implementation QX9_GCRoomListModel_MY7

- (NSMutableArray<QX9_GCRoomModel_MY7 *> *)roomList {
    if (!_roomList) {
        _roomList = NSMutableArray.array;
    }
    return _roomList;
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"roomList" : [QX9_GCRoomModel_MY7 class],
    };
}

@end


@implementation QX9_GCRoomModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"onMicMembers" : [QX9_GCRoomMember_MY7 class],
    };
}

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"roomId" : @"id",
        @"permission" : @[@"perm", @"joinPerm"],
        @"micPermission" : @"micPerm",
        @"backgroundImageId" : @"bgPos",
        @"coverUrl" : @"icon",
        @"onMicAvatars" : @"userIcon",
        @"onMicMembers" : @"micList",
        @"channel" : @"agoraToken",
        @"mode" : @"type",
        @"auctionStatus": @"progress",
        @"matchMakingStatus":@"progress",
    };
}

/// 是否已配对成功环节（心动公布或心动约会)
- (BOOL)isMatched {
    return self.matchMakingStatus >= GCRoomMatchMakingStatusMatched;
}

@end

@implementation GCRoomChannelModel


@end


@implementation GCCurrentRoomInfo

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"micId" : @"micPos",
    };
}


- (BOOL)isSameRoomMode:(GCRoomMode)roomMode {
    if (self.type == GCRoomType_FamilyRoom && roomMode == GCRoomModeFamily) {
        return YES;
    }
    if (self.type == GCRoomType_PlayRoom && roomMode != GCRoomModeFamily) {
        return YES;
    }
    return NO;
}

@end

