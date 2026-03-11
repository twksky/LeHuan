//
//  Model+WCDB.h
//  GCPublic
//
//  Created by alfie on 2022/1/18.
//
//  数据库 WCDB的字段声明

#import <WCDB/WCDB.h>
#import "GCConversation.h"
#import "GCUserModel.h"
#import "GCGiftModel.h"
#import "MWDataSync+Extension.h"


#pragma mark - 消息

@interface TCYGCMessage ()
/// 主键
@property (nonatomic, assign) int64_t    primaryKeyId;
/// 消息是否已删除
@property (nonatomic, assign) BOOL       isDelete;
/// json字符串，用于存储
@property (nonatomic, strong) GCMessageContent *content;

@end

@interface TCYGCMessage (WCDB) <WCTTableCoding, WCTColumnCoding>

WCDB_PROPERTY(primaryKeyId);
WCDB_PROPERTY(msgId);
WCDB_PROPERTY(contentId);
WCDB_PROPERTY(timestamp);
WCDB_PROPERTY(msgType);
WCDB_PROPERTY(fromId);
WCDB_PROPERTY(toId);
WCDB_PROPERTY(conversationId);
WCDB_PROPERTY(conversationType);
WCDB_PROPERTY(badge);
WCDB_PROPERTY(isRead);
WCDB_PROPERTY(status);
WCDB_PROPERTY(reviewStatus);
WCDB_PROPERTY(coinNum);
WCDB_PROPERTY(pointNum);
WCDB_PROPERTY(pointNum2);
WCDB_PROPERTY(realPoint);
WCDB_PROPERTY(pointExpireTime);
WCDB_PROPERTY(expireTime);
WCDB_PROPERTY(coinStatus);
WCDB_PROPERTY(isSender);
WCDB_PROPERTY(latestMsgEnable);
WCDB_PROPERTY(displayMsgEnable);
WCDB_PROPERTY(isDelete);
WCDB_PROPERTY(content);
WCDB_PROPERTY(contentType);
WCDB_PROPERTY(displayContent);
WCDB_PROPERTY(isBrowsed);
WCDB_PROPERTY(atIds);
WCDB_PROPERTY(source);

@end


#pragma mark - 会话

@interface GCConversation ()

/** 主键 */
@property (nonatomic, assign) int64_t    primaryKeyId;

@end

@interface GCConversation (WCDB) <WCTTableCoding> 

WCDB_PROPERTY(primaryKeyId);
WCDB_PROPERTY(conversationId);
WCDB_PROPERTY(type);
WCDB_PROPERTY(unreadMessagesCount);
WCDB_PROPERTY(timestamp);
WCDB_PROPERTY(fetchOfflineTime);
WCDB_PROPERTY(isTop);
WCDB_PROPERTY(highLMsgId);
WCDB_PROPERTY(manualCancelTop);
WCDB_PROPERTY(autoTop);
WCDB_PROPERTY(chatRound);
WCDB_PROPERTY(showRtcAlert);



/// 更新会话
+ (WCTPropertyList)propertyListWithProperties:(NSArray <NSString *>*)properties option:(MWDataSyncOption)option;

@end



#pragma mark - 用户
@interface GCUserModel (WCDB) <WCTTableCoding>

WCDB_PROPERTY(userId);
WCDB_PROPERTY(account);
WCDB_PROPERTY(phone);
WCDB_PROPERTY(nickname);
WCDB_PROPERTY(avatar);
WCDB_PROPERTY(gender);
WCDB_PROPERTY(birthDay);
WCDB_PROPERTY(height);
WCDB_PROPERTY(weight);
WCDB_PROPERTY(school);
WCDB_PROPERTY(loc);
WCDB_PROPERTY(label);
WCDB_PROPERTY(introduction);
WCDB_PROPERTY(signature);
WCDB_PROPERTY(voiceSignature);
WCDB_PROPERTY(profession);
WCDB_PROPERTY(hometown);
WCDB_PROPERTY(status);
WCDB_PROPERTY(ristStatus);
WCDB_PROPERTY(muteStatus);
WCDB_PROPERTY(emotionStatus);
WCDB_PROPERTY(educationType);
WCDB_PROPERTY(incomeLevel);
WCDB_PROPERTY(housingType);
WCDB_PROPERTY(carType);
WCDB_PROPERTY(noNew);
WCDB_PROPERTY(isPerfectInfo);
WCDB_PROPERTY(remarkName);
WCDB_PROPERTY(beLikeNum);
WCDB_PROPERTY(setPwd);
WCDB_PROPERTY(houseType);
WCDB_PROPERTY(beThumbsUp);
WCDB_PROPERTY(realAuth);
WCDB_PROPERTY(phoneAuth);
WCDB_PROPERTY(idAuth);
WCDB_PROPERTY(voiceLen);
WCDB_PROPERTY(wealth);
WCDB_PROPERTY(charm);
WCDB_PROPERTY(noble);
WCDB_PROPERTY(isAttention);
WCDB_PROPERTY(isFans);
WCDB_PROPERTY(intimacy);
WCDB_PROPERTY(distance);
WCDB_PROPERTY(intiLevel);
WCDB_PROPERTY(privacy);
WCDB_PROPERTY(revoked);
WCDB_PROPERTY(ut);
WCDB_PROPERTY(videoLink);
WCDB_PROPERTY(videoPhoto);
WCDB_PROPERTY(vip);
WCDB_PROPERTY(avatarFrame);
WCDB_PROPERTY(bubbleFrame);

/// 更新用户信息
+ (WCTPropertyList)propertyListWithProperties:(NSArray <NSString *>*)properties option:(MWDataSyncOption)option;

@end


#pragma mark - 礼物表
@interface GCGiftModel (WCDB) <WCTTableCoding>

WCDB_PROPERTY(type);
WCDB_PROPERTY(bagType);
WCDB_PROPERTY(gId);
WCDB_PROPERTY(name);
WCDB_PROPERTY(staticSrc);
WCDB_PROPERTY(dynamicSrc);
WCDB_PROPERTY(coin);
WCDB_PROPERTY(point);
WCDB_PROPERTY(updateTime);
WCDB_PROPERTY(intimacyProportion);
WCDB_PROPERTY(rank);
WCDB_PROPERTY(format);
WCDB_PROPERTY(category);
WCDB_PROPERTY(exParam);
WCDB_PROPERTY(status);
WCDB_PROPERTY(bagNum);

@end
