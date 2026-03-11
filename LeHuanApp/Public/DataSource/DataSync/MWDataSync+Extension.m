//
//  MWDataSync+Extension.m
//  GCPublic
//
//  Created by apple on 2022/2/9.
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
    if ([obj isKindOfClass:TAUserModel.class]) {
        return [NSString stringWithFormat:@"%lld", [(TAUserModel *)obj userId]];
    } else if ([obj isKindOfClass:GCConversation.class]) {
        return [NSString stringWithFormat:@"%ld_%lld", [(GCConversation *)obj type], [(GCConversation *)obj conversationId]];
    } else if ([obj isKindOfClass:GCMessage.class]) {
        return [NSString stringWithFormat:@"%lld", [(GCMessage *)obj msgId]];
    }
    return nil;
}

/// 即将同步数据
+ (void)willSyncObj:(id)obj properties:(NSArray <NSString *> *)properties option:(MWDataSyncOption)option {
    
    if ([obj isKindOfClass:TAUserModel.class]) {
        // 同步用户数据
        [GCDatabase updateUser:obj properties:properties option:option];
    } else if ([obj isKindOfClass:GCConversation.class]) {
        // 同步会话数据
        [GCDatabase updateConversation:obj properties:properties option:option];
    }
    // 消息数据暂时不做更新，只做通知
}
 
#pragma mark - 属性实现 TAUserModel

MWDS_IMPLEMENTATION(TAUserModel, account);
MWDS_IMPLEMENTATION(TAUserModel, phone);
MWDS_IMPLEMENTATION(TAUserModel, nickname);
MWDS_IMPLEMENTATION(TAUserModel, avatar);
MWDS_IMPLEMENTATION(TAUserModel, gender);
MWDS_IMPLEMENTATION(TAUserModel, birthDay);
MWDS_IMPLEMENTATION(TAUserModel, height);
MWDS_IMPLEMENTATION(TAUserModel, weight);
MWDS_IMPLEMENTATION(TAUserModel, school);
MWDS_IMPLEMENTATION(TAUserModel, loc);
MWDS_IMPLEMENTATION(TAUserModel, label);
MWDS_IMPLEMENTATION(TAUserModel, introduction);
MWDS_IMPLEMENTATION(TAUserModel, signature);
MWDS_IMPLEMENTATION(TAUserModel, voiceSignature);
MWDS_IMPLEMENTATION(TAUserModel, profession);
MWDS_IMPLEMENTATION(TAUserModel, hometown);
MWDS_IMPLEMENTATION(TAUserModel, status);
MWDS_IMPLEMENTATION(TAUserModel, ristStatus);
MWDS_IMPLEMENTATION(TAUserModel, muteStatus);
MWDS_IMPLEMENTATION(TAUserModel, emotionStatus);
MWDS_IMPLEMENTATION(TAUserModel, educationType);
MWDS_IMPLEMENTATION(TAUserModel, incomeLevel);
MWDS_IMPLEMENTATION(TAUserModel, housingType);
MWDS_IMPLEMENTATION(TAUserModel, carType);

MWDS_IMPLEMENTATION(TAUserModel, noNew);
MWDS_IMPLEMENTATION(TAUserModel, isPerfectInfo);
MWDS_IMPLEMENTATION(TAUserModel, remarkName);
MWDS_IMPLEMENTATION(TAUserModel, beLikeNum);
MWDS_IMPLEMENTATION(TAUserModel, setPwd);
MWDS_IMPLEMENTATION(TAUserModel, houseType);
MWDS_IMPLEMENTATION(TAUserModel, beThumbsUp);
MWDS_IMPLEMENTATION(TAUserModel, realAuth);
MWDS_IMPLEMENTATION(TAUserModel, phoneAuth);
MWDS_IMPLEMENTATION(TAUserModel, idAuth);
MWDS_IMPLEMENTATION(TAUserModel, voiceLen);
MWDS_IMPLEMENTATION(TAUserModel, wealth);
MWDS_IMPLEMENTATION(TAUserModel, charm);

MWDS_IMPLEMENTATION(TAUserModel, liked);
MWDS_IMPLEMENTATION(TAUserModel, isAttention)
MWDS_IMPLEMENTATION(TAUserModel, isFans)
MWDS_IMPLEMENTATION(TAUserModel, intimacy)
MWDS_IMPLEMENTATION(TAUserModel, intiLevel)
MWDS_IMPLEMENTATION(TAUserModel, distance)
MWDS_IMPLEMENTATION(TAUserModel, privacy)
MWDS_IMPLEMENTATION(TAUserModel, revoked)
MWDS_IMPLEMENTATION(TAUserModel, videoLink)
MWDS_IMPLEMENTATION(TAUserModel, videoPhoto)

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

@end
//#pragma clang diagnostic pop
