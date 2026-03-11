//
//  GCApi+Gift.m
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//

#import "GCApi+Gift.h"
#import "GCGiftModel.h"
#import "MWCache+Disk.h"
#import "NSDate+Extension.h"
#import <YYModel/YYModel.h>
#import "GCCommonDatabase.h"
#import <GCPublic/GCDefines_Notification.h>
#import <GCPublic/GCMessage.h>
#import <GCPublic/GCDataBase.h>
#import <GCPublic/GCDataBase.h>
#import <GCPublic/GCDataSource.h>

#import <MWToast/MWToast.h>
#import <AudioToolbox/AudioToolbox.h>



@implementation TCYGCApi (Gift)

/// 同步礼物数据
- (void)syncGiftConfig {
    NSNumber *lastSyncTime = MWCache.giftSyncTime;
    if (!lastSyncTime) {
        lastSyncTime = @(0);
    }else{
        NSArray *allGift = [GCCommonDatabase getAllGiftList];
        if(allGift.count == 0){
            lastSyncTime = @(0);
        }
    }
    lastSyncTime = @(0);
    [[[[[self makeParameters:@{@"lastSyncTime": lastSyncTime}] makeReqOp:GCReqOp_GiftSync] makeSuccessHandler:^(MWResponseModel *response) {
        NSLog(@"礼物---%@",response.data);
        GCGiftListModel *giftList = [GCGiftListModel yy_modelWithJSON:response.data];
        if(giftList  == nil || giftList.giftList.count == 0){
            MWCache.giftSyncTime = @(0);
        }else{
            MWCache.giftSyncTime = @(giftList.lastSyncTime);
        }

        MWCache.giftSendCountList = giftList.sendConfig;
        [GCCommonDatabase insertOrReplaceGiftList:giftList.giftList];
        [self dealGiftGroupList:giftList.groupList];
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_SyncGiftConfigEnd object:giftList.giftList];
    }] makeFailureHandler:^(MWResponseModel *response) {
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_SyncGiftConfigFail object:nil];
    }] SOCKET];
}

/// 礼物分组数据缓存处理
- (void)dealGiftGroupList:(NSArray<GCGiftGroupModel *> *)groupList {
    if (groupList.count == 0) {
        return;
    }
    NSMutableArray *groupArray = [NSMutableArray array];
    if (MWCache.giftGroupList) {
        groupArray = [NSMutableArray arrayWithArray:groupList];
        NSMutableDictionary *dict = [NSMutableDictionary dictionary];
        [groupArray enumerateObjectsUsingBlock:^(GCGiftGroupModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            [dict setObject:obj forKey:@(obj.gId)];
        }];
        [groupList enumerateObjectsUsingBlock:^(GCGiftGroupModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if ([dict objectForKey:@(obj.gId)]) {
                [groupArray removeObject:[dict objectForKey:@(obj.gId)]];
            }
            [groupArray addObject:obj];
        }];
    } else {
        [groupArray addObjectsFromArray:groupList];
    }
    MWCache.giftGroupList = [groupArray copy];
}

/// 获取用户礼物墙信息
/// @param userId 用户id
/// @param pos 位置
/// @param size 数量
- (void)getGiftWallWithUseId:(int64_t)userId pos:(int64_t)pos size:(int64_t)size {
    NSDictionary *param = @{
        @"userId": @(userId),
        @"pos": @(pos),
        @"size": @(size),
    };
    [[[self makeParameters:param] makeReqOp:GCReqOp_GiftWall] SOCKET];                 
}

- (void)sendGiftWithReqModel:(GCGiftSendReqModel *)reqModel {
    int64_t groupId = reqModel.conversationId;
    GCGiveGiftType giveType = GCGiveGiftTypeGroup;
    if (reqModel.conversationType == GCConversationTypeChat) {
        groupId = 0;
        giveType = GCGiveGiftTypeSingle;
    }
    if (reqModel.conversationType == GCConversationTypePlayAudioRoom) {
        groupId = 0;
    }
    
    if (!reqModel.giftModel) {
        MWToast.showMsg(@"请先选择礼物哦~");
        return;
    }
    
    BOOL isSendVip = (reqModel.bagType == GCGiftBagTypeNobleSingle || reqModel.bagType == GCGiftBagTypeNoble);
    
    
    if (MWCache.user.isMale && isSendVip && !MWCache.user.vip.isVip) {
        
        MWToast.showMsg(@"请先开通VIP");
        
        return;
    }
    if (reqModel.giftModel.type == GCGiftTypeBindBox && reqModel.count > 1) {
        MWToast.showMsg(@"盲盒礼物单次只能送一个哦~");
        return;
    }

    AudioServicesPlaySystemSound(1520);
    NSMutableDictionary *param = @{
        @"giveType": @(giveType),
        @"gift": reqModel.giftModel.yy_modelToJSONObject,
        @"num": @(reqModel.count),
        @"ids": reqModel.userIds,
        @"groupId": @(groupId),
        @"comment": reqModel.comment ?: @"",
        @"combo": @(reqModel.combo),
        @"rank":@(reqModel.rank),
        @"bagType":@(reqModel.bagType),
    }.mutableCopy;

    if (reqModel.micUsers) {
        [param setValue:reqModel.micUsers.yy_modelToJSONObject forKey:@"micUsers"];
    }
    if (reqModel.roomType > 0) {
        [param setValue:@(reqModel.roomType) forKey:@"roomType"];
    }
    if (reqModel.roomModel > 0) {
        [param setValue:@(reqModel.roomModel) forKey:@"voiceRoomType"];
    }
    if (reqModel.roomId > 0) {
        [param setValue:@(reqModel.roomId) forKey:@"roomId"];
    }
    
    GCReqOp reqOp = GCReqOp_GiveGiftNew;
    if (reqModel.conversationType == GCConversationTypeAudioRoom ||
        reqModel.conversationType == GCConversationTypePlayAudioRoom) {
        reqOp = GCReqOp_GiveGiftInAudioRoom;
    }
    if (reqModel.giftModel.type == GCGiftTypeShiti) {
        [param setValue:reqModel.giftModel.greeting forKey:@"greeting"];
    }
    
    [[[[[self makeParameters:param] makeReqOp:reqOp] makeWillSuccessHandler:^(MWResponseModel *response) {
//            int64_t msgId = [[response.data valueForKey:@"msgId"] longLongValue];
        NSDictionary *successDict = [response.data valueForKey:@"userGift"];
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_WillSuccessSendGift object:reqModel.giftModel userInfo:@{@"conversationType": @(reqModel.conversationType), @"giftCount": @(reqModel.micUsers.count), @"roomId":@(reqModel.roomId)}];
        if (reqModel.conversationType == GCConversationTypeChat) {
            for (NSNumber * key in successDict.allKeys) {
                NSString *giftStr = [successDict objectForKey:key];
                GCGiftModel *newGift = [GCGiftModel yy_modelWithJSON:giftStr];
                GCMessageContent *content = [GCMessageContent contentWithGiftModel:newGift count:reqModel.count rank:reqModel.rank userId:key.longLongValue comment:reqModel.comment combo:reqModel.combo];
                GCMessage *message = [GCMessage sendMessageWithConversationType:reqModel.conversationType conversationId:reqModel.conversationId content:content];
    //            message.msgId = msgId;
                message.status = GCMessageStatusSuccess;
                [GCDatabase insertMessage:message updateConversation:YES];
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:message];
            }
        }
        
    }] makeWillFailureHandler:^(MWResponseModel *response) {
        switch (response.code) {
            case GCResponseCodeFailedLackCoinNoRecharged:
            case GCResponseCodeFailedLackCoin:
            case GCResponseCodeFailedLackCoinTotal :
            {
                NSString * frontSource = @"";
                switch (reqModel.conversationType) {
                    case GCConversationTypeChat:
                    {
                        frontSource = @"单聊发礼物";
                    } break;
                    case GCConversationTypeGroupChat:
                    {
                        frontSource = @"群聊发礼物";
                    } break;
                    default:
                        break;
                }
                switch (reqModel.roomModel) {
                    case GCRoomModeAuction:
                        frontSource = @"拍拍房礼物赠送";
                        break;
                    case GCRoomModeMatchMaking:
                        frontSource = @"相亲交友房礼物赠送";
                        break;
                    default:
                        break;
                }

                [MWAlerter alertBalanceNotEnoughWithFrontPage:frontSource isFake:response.code == GCResponseCodeFailedLackCoinTotal];
            }
                break;
            case GCResponseCodeFailedGiftNoble: {
                
                MWToast.showMsg(@"请先开通vip");

            }
                break;
            case GCResponseCodeFailedSendMsg_FamilyFreed: {
                if (MWCache.user.family.familyId == reqModel.conversationId && MWCache.user.family.role == GCFamilyMemberRoleTypeLeader) {
                    [GCReportModuleService requestFamilyFreedStatus:MWCache.user.family.account familyId:MWCache.user.family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {

                    }];
                } else {
                    MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
                }
            }
                break;

            case GCResponseCodeFailedKnapsackGift:
                MWToast.showMsg(response.msg);
                break;
            default:
                MWToast.showMsg(response.msg);
                break;
        }
    }] SOCKET];
}

- (void)getGiftListWithType:(GCGiftBagType)bagType {
    NSNumber *lastSyncTime = MWCache.giftSyncTime;
    if (!lastSyncTime) {
        lastSyncTime = @0;
    }else{
        NSArray *allGift = [GCCommonDatabase getAllGiftList];
        if(allGift.count == 0){
            lastSyncTime = @(0);
        }
    }
    NSDictionary *param = @{
        @"t": @(bagType),
        @"lastSyncTime" :lastSyncTime,
        @"allType" :@(1)
    };
//只返回id rank
    WeakSelf(self);
    [[[[[self makeParameters:param] makeUrl:[NSString stringWithFormat:@"/gift/bag?userId=%lld",MWCache.user.userId]]  makeWillSuccessHandler:^(MWResponseModel *response) {

        id syncReply = [response.data valueForKey:@"syncReply"];
        if (syncReply) {
            GCGiftListModel *giftList = [GCGiftListModel yy_modelWithJSON:syncReply];
            if(giftList  == nil || giftList.giftList.count == 0){
                MWCache.giftSyncTime = @(0);
            }else{
                MWCache.giftSyncTime = @(giftList.lastSyncTime);
            }
            MWCache.giftSendCountList = giftList.sendConfig;
            [GCCommonDatabase insertOrReplaceGiftList:giftList.giftList];
            [weakself dealGiftGroupList:giftList.groupList];
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_SyncGiftConfigEnd object:giftList.giftList];
        }

    }] makeHudOption:MWProgressHudOptionOnlyMessage] GET];

    
}

@end
