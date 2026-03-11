//
//  MWDataSync+Extension.m
//  GCPublic
//
//  Created by alfie on 2022/2/9.
//

#import "MWDataSync+Extension.h"
#import "GCDatabase.h"

//#pragma clang diagnostic push
//#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@implementation MWDataSync (Extension)


#pragma mark - MWDataSyncDelegate
+ (void)initialize {
    MWDataSync.delegate = (Class<MWDataSyncDelegate>)self;
}

/// 返回数据同步对应的事件名，一个数据可以绑定多个事件，如果不需要跨数据类型进行同步，则直接使用类名作为事件名即可
+ (NSArray <NSString *> *)registerEventsForObject:(id)obj {
    if (!obj) return nil;
    return @[NSStringFromClass([obj class])];
}

/// 返回数据唯一标识的一个Key，一般是id
+ (NSString *)registerUniqueIdForObject:(id)obj {
    if ([obj isKindOfClass:GCUserModel.class]) {
        return [NSString stringWithFormat:@"%lld", [(GCUserModel *)obj userId]];
    } else if ([obj isKindOfClass:GCConversation.class]) {
        return [NSString stringWithFormat:@"%ld_%lld", [(GCConversation *)obj type], [(GCConversation *)obj conversationId]];
    } else if ([obj isKindOfClass:GCMessage.class]) {
        return [NSString stringWithFormat:@"%lld", [(GCMessage *)obj msgId]];
    } else if ([obj isKindOfClass:GCAirDropMessageContent.class]) {
        return [(GCAirDropMessageContent *)obj contentId];
    } else if ([obj isKindOfClass:GCRedPacketMessageContent.class]) {
        return @([(GCRedPacketMessageContent *)obj rId]).stringValue;
    }
    return nil;
}

/// 即将同步数据
+ (void)willSyncObj:(id)obj properties:(NSArray <NSString *> *)properties option:(MWDataSyncOption)option {
    
    if ([obj isKindOfClass:GCUserModel.class]) {
        // 同步用户数据
        [GCDatabase updateUser:obj properties:properties option:option];
    } else if ([obj isKindOfClass:GCConversation.class]) {
        // 同步会话数据
        [GCDatabase updateConversation:obj properties:properties option:option];
    }
    // 消息数据暂时不做更新，只做通知
}
 
#pragma mark - 属性实现 GCUserModel

MWDS_IMPLEMENTATION(GCUserModel, account);
MWDS_IMPLEMENTATION(GCUserModel, phone);
MWDS_IMPLEMENTATION(GCUserModel, nickname);
MWDS_IMPLEMENTATION(GCUserModel, avatar);
MWDS_IMPLEMENTATION(GCUserModel, highQuality);
MWDS_IMPLEMENTATION(GCUserModel, gender);
MWDS_IMPLEMENTATION(GCUserModel, birthDay);
MWDS_IMPLEMENTATION(GCUserModel, height);
MWDS_IMPLEMENTATION(GCUserModel, weight);
MWDS_IMPLEMENTATION(GCUserModel, school);
MWDS_IMPLEMENTATION(GCUserModel, loc);
MWDS_IMPLEMENTATION(GCUserModel, label);
MWDS_IMPLEMENTATION(GCUserModel, introduction);
MWDS_IMPLEMENTATION(GCUserModel, signature);
MWDS_IMPLEMENTATION(GCUserModel, voiceSignature);
MWDS_IMPLEMENTATION(GCUserModel, profession);
MWDS_IMPLEMENTATION(GCUserModel, hometown);
MWDS_IMPLEMENTATION(GCUserModel, status);
MWDS_IMPLEMENTATION(GCUserModel, ristStatus);
MWDS_IMPLEMENTATION(GCUserModel, muteStatus);
MWDS_IMPLEMENTATION(GCUserModel, emotionStatus);
MWDS_IMPLEMENTATION(GCUserModel, educationType);
MWDS_IMPLEMENTATION(GCUserModel, incomeLevel);
MWDS_IMPLEMENTATION(GCUserModel, housingType);
MWDS_IMPLEMENTATION(GCUserModel, carType);
MWDS_IMPLEMENTATION(GCUserModel, noNew);
MWDS_IMPLEMENTATION(GCUserModel, isPerfectInfo);
MWDS_IMPLEMENTATION(GCUserModel, remarkName);
MWDS_IMPLEMENTATION(GCUserModel, beLikeNum);
MWDS_IMPLEMENTATION(GCUserModel, setPwd);
MWDS_IMPLEMENTATION(GCUserModel, houseType);
MWDS_IMPLEMENTATION(GCUserModel, beThumbsUp);
MWDS_IMPLEMENTATION(GCUserModel, realAuth);
MWDS_IMPLEMENTATION(GCUserModel, phoneAuth);
MWDS_IMPLEMENTATION(GCUserModel, idAuth);
MWDS_IMPLEMENTATION(GCUserModel, voiceLen);
MWDS_IMPLEMENTATION(GCUserModel, wealth);
MWDS_IMPLEMENTATION(GCUserModel, charm);
MWDS_IMPLEMENTATION(GCUserModel, noble);
MWDS_IMPLEMENTATION(GCUserModel, liked);
MWDS_IMPLEMENTATION(GCUserModel, isAttention)
MWDS_IMPLEMENTATION(GCUserModel, isFans)
MWDS_IMPLEMENTATION(GCUserModel, intimacy)
MWDS_IMPLEMENTATION(GCUserModel, intiLevel)
MWDS_IMPLEMENTATION(GCUserModel, distance)
MWDS_IMPLEMENTATION(GCUserModel, privacy)
MWDS_IMPLEMENTATION(GCUserModel, revoked)
MWDS_IMPLEMENTATION(GCUserModel, videoLink)
MWDS_IMPLEMENTATION(GCUserModel, videoPhoto)
MWDS_IMPLEMENTATION(GCUserModel, vip)
MWDS_IMPLEMENTATION(GCUserModel, avatarFrame)
MWDS_IMPLEMENTATION(GCUserModel, bubbleFrame)

#pragma mark - 属性实现 GCConversation

MWDS_IMPLEMENTATION(GCConversation, unreadMessagesCount);
MWDS_IMPLEMENTATION(GCConversation, hightMessage)
MWDS_IMPLEMENTATION(GCConversation, timestamp);
MWDS_IMPLEMENTATION(GCConversation, fetchOfflineTime)
MWDS_IMPLEMENTATION(GCConversation, latestMessage)
MWDS_IMPLEMENTATION(GCConversation, isTop)
MWDS_IMPLEMENTATION(GCConversation, manualCancelTop)
MWDS_IMPLEMENTATION(GCConversation, autoTop)
MWDS_IMPLEMENTATION(GCConversation, chatRound)
MWDS_IMPLEMENTATION(GCConversation, showRtcAlert)

#pragma mark - 属性实现 GCMessage & GCMessageContent
MWDS_IMPLEMENTATION(GCMessage, status);
MWDS_IMPLEMENTATION(GCMessage, reviewStatus);
MWDS_IMPLEMENTATION(GCMessage, realPoint);
MWDS_IMPLEMENTATION(GCRecallMessageContent, editEnable);
MWDS_IMPLEMENTATION(GCAirDropMessageContent, status);
MWDS_IMPLEMENTATION(GCRedPacketMessageContent, status);
MWDS_IMPLEMENTATION(GCRedPacketMessageContent, reciveCoin);


@end
//#pragma clang diagnostic pop
