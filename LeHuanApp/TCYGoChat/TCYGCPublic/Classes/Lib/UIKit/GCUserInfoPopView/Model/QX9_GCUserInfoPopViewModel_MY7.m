//
//  GCUserInfoPopViewModel.m
//  GCRoom
//
//  Created by xqh on 2022/4/13.
//

#import "QX9_GCUserInfoPopViewModel_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCPermission_MY7.h>
#import <GCPublic/MWDataSync+Extension.h>
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCUserInfoPopViewModel_MY7 ()

@property (nonatomic, assign) BOOL requestedFansCount;
@end

@implementation QX9_GCUserInfoPopViewModel_MY7

- (instancetype)initWithRoomMode:(GCRoomMode)roomMode roomId:(int64_t)roomId {
    self = [super init];
    if (self) {
        _roomMode = roomMode;
        _roomId = roomId;
    }
    return self;
}

- (void)setUser:(GCUserModel *)user {
    _user = user;
    if (!self.requestedFansCount) {
        if (_roomMode == GCRoomModeFamily) {
            //获取 好友数等
            WeakSelf(self);
            [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                if (response.isSuccess) {
                    weakself.follow = [[response.data valueForKey:@"follow"] longLongValue];
                    weakself.fans = [[response.data valueForKey:@"fans"] longLongValue];
                    weakself.liked = [[response.data valueForKey:@"liked"] boolValue];
                    user.liked = weakself.liked;
                    MWDS_Sync(user, liked);
                    weakself.requestedFansCount = YES;
                } else {

                }
            }] getAudioRoomExtUserInfoWithUserId:user.userId];
        } else if (_roomMode == GCRoomModeAuction || _roomMode == GCRoomModeMatchMaking) {
            //获取 好友数等
            WeakSelf(self);
            [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                if (response.isSuccess) {
                    weakself.follow = [[response.data valueForKey:@"follow"] longLongValue];
                    weakself.fans = [[response.data valueForKey:@"fans"] longLongValue];
                    weakself.liked = [[response.data valueForKey:@"liked"] boolValue];
                    user.liked = weakself.liked;
                    if (weakself.hasAdminAuth) {
                        BOOL isManager = [[response.data valueForKey:@"isManager"] boolValue];
                        weakself.adminBtnStyle = isManager ? GCRoomUserInfoAdminBtnStyleCancel : GCRoomUserInfoAdminBtnStyleAdd;
                    } else {
                        weakself.adminBtnStyle = GCRoomUserInfoAdminBtnStyleNone;
                    }
                    if (weakself.roomMode == GCRoomModeAuction) {
                        weakself.showAuctionHistoryBtn = [[response.data valueForKey:@"haveAuctionRecord"] boolValue];
                    }
                    MWDS_Sync(user, liked);
                    weakself.requestedFansCount = YES;
                } else {

                }
            }] getPlayRoomExtUserInfoWithUserId:user.userId roomId:_roomId];
        }
    }
}


/// 组装基础资料展示数据
/// @param userInfo 用户信息
+ (NSMutableArray *)getBaseInfoArrWithUserInfo:(GCUserModel *)userInfo {
    
    BOOL isSelf = (MWCache.user.userId == userInfo.userId)?YES:NO;
    
    NSMutableArray * itemArr = [NSMutableArray array];
    if (userInfo.emotionStatus) {
//        [itemArr addObject:@{@"title":@"婚姻",@"value":[userInfo getEmotionStr]}];
        [itemArr addObject:[userInfo getEmotionStr]];
//
    }
    if (userInfo.height > 0) {
        [itemArr addObject:[NSString stringWithFormat:@"%dcm",userInfo.height]];
//        [itemArr addObject:@{@"title":@"身高",@"value": [NSString stringWithFormat:@"%dcm",userInfo.height]}];
    }
    if (userInfo.weight > 0) {
        [itemArr addObject:[NSString stringWithFormat:@"%dkg",userInfo.weight]];
//        [itemArr addObject:@{@"title":@"体重",@"value": [NSString stringWithFormat:@"%dkg",userInfo.weight]}];
    }
    if (userInfo.loc.city.length && !isSelf) {
        [itemArr addObject:[NSString stringWithFormat:@"所在地：%@",userInfo.loc.city]];
//        [itemArr addObject:@{@"title":@"所在地",@"value":userInfo.loc.city}];
    }
    
   
    if (isSelf) { //所在地

       BOOL localOpen = [QX9_GCPermission_MY7 authorizationStatusWithType:GCPermissionType_Location];

//        NSString *province = [NSString gc_subStringWithFullString:MWCache.province LastString:@"省"];
        NSString *city = [NSString gc_subStringWithFullString:MWCache.city LastString:@"市"];

        if (localOpen && city.length) {
            //只要显示城市
//            [itemArr addObject:@{@"title":@"所在地",@"value":city}];
            [itemArr addObject:[NSString stringWithFormat:@"所在地：%@",city]];

        } else {

            if (userInfo.loc.city.length) {
                [itemArr addObject:[NSString stringWithFormat:@"所在地：%@",userInfo.loc.city]];
//
//                [itemArr addObject:@{@"title":@"所在地",@"value":userInfo.loc.city}];
            }
        }

    }

    if (userInfo.educationType != GCEducationTypeNone) {
        [itemArr addObject:[userInfo getEduStr]];
//        [itemArr addObject:@{@"title":@"学历",@"value":[userInfo getEduStr]}];
    }
    if (userInfo.incomeLevel != GCIncomeLevel_None) {
        [itemArr addObject:[userInfo getIncomeStr]];
//        [itemArr addObject:@{@"title":@"年收入",@"value":[userInfo getIncomeStr]}];
    }
    if (userInfo.profession.length) {
        NSString *profession = userInfo.profession;
        if ([profession containsString:@"-"]) {
            NSArray *tempArr = [userInfo.profession componentsSeparatedByString:@"-"];
            if (tempArr.count == 2) {
                profession = tempArr[1];
                if ([profession isEqualToString:@"不限"]) {
                    profession = tempArr[0];
                }
            }
        }
        [itemArr addObject:profession];
//        [itemArr addObject:@{@"title":@"职业",@"value":profession}];
    }
    if (userInfo.school.length) {
        [itemArr addObject:userInfo.school];
//        [itemArr addObject:@{@"title":@"学校",@"value":userInfo.school}];
    }

    if (userInfo.hometown.length) {
        NSString * showCityStr = userInfo.hometown;
        NSArray <NSString *> * citys = [userInfo.hometown componentsSeparatedByString:@"-"];
        if (citys.count == 2) {
            if ([citys[0] isEqualToString:citys[1]]) {
                showCityStr = citys[0];
            }
        }
        [itemArr addObject:[NSString stringWithFormat:@"家乡：%@",showCityStr]];
//        [itemArr addObject:@{@"title":@"家乡",@"value":showCityStr}];
    }
    [itemArr addObject:[NSString stringWithFormat:@"%@号：%@",kAppName,userInfo.account]];

    return itemArr;
}

/// 设置管理员角色
/// @param isRevoke 是否为取消管理员
- (void)changeAdminRole:(BOOL)isRevoke {
    GCOperateAdminType op = isRevoke ? GCOperateAdminTypeDelete : GCOperateAdminTypeAdd;
    NSString *successTip = isRevoke ? @"已取消" : @"设置成功";
    WeakSelf(self);
    [[[[GCApi new] makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            self.adminBtnStyle = isRevoke ? GCRoomUserInfoAdminBtnStyleAdd : GCRoomUserInfoAdminBtnStyleCancel;
            MWToast.show(successTip);
        } else {
            MWToast.show(response.msg);
        }
    }] setPlayRoomAdminWithRoomId:self.roomId op:op account:self.user.account];
}

@end
