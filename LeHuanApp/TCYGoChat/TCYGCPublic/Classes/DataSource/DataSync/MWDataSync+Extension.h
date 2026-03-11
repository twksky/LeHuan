//
//  MWDataSync+Extension.h
//  GCPublic
//
//  Created by alfie on 2022/2/9.
//
//  数据同步管理类

#import <MWDataSync/MWDataSync.h>

@interface MWDataSync (Extension) <MWDataSyncDelegate>

#pragma mark - 用户信息 GCUserModel

MWDS_PROPERTY(account);
MWDS_PROPERTY(phone);
MWDS_PROPERTY(nickname);
MWDS_PROPERTY(avatar);
MWDS_PROPERTY(highQuality);
MWDS_PROPERTY(gender);
MWDS_PROPERTY(birthDay);
MWDS_PROPERTY(height);
MWDS_PROPERTY(weight);
MWDS_PROPERTY(school);
MWDS_PROPERTY(loc);
MWDS_PROPERTY(label);
MWDS_PROPERTY(introduction);
MWDS_PROPERTY(signature);
MWDS_PROPERTY(voiceSignature);
MWDS_PROPERTY(profession);
MWDS_PROPERTY(hometown);
MWDS_PROPERTY(status);
MWDS_PROPERTY(ristStatus);
MWDS_PROPERTY(muteStatus);
MWDS_PROPERTY(emotionStatus);
MWDS_PROPERTY(educationType);
MWDS_PROPERTY(incomeLevel);
MWDS_PROPERTY(housingType);
MWDS_PROPERTY(carType);
//MWDS_PROPERTY(isNew);
MWDS_PROPERTY(noNew);
MWDS_PROPERTY(isPerfectInfo);
MWDS_PROPERTY(remarkName);
MWDS_PROPERTY(beLikeNum);
MWDS_PROPERTY(setPwd);
MWDS_PROPERTY(houseType);
MWDS_PROPERTY(beThumbsUp);
MWDS_PROPERTY(realAuth);
MWDS_PROPERTY(phoneAuth);
MWDS_PROPERTY(idAuth);
MWDS_PROPERTY(voiceLen);
MWDS_PROPERTY(wealth);
MWDS_PROPERTY(charm);
MWDS_PROPERTY(noble);
MWDS_PROPERTY(liked);
MWDS_PROPERTY(isAttention)
MWDS_PROPERTY(isFans)
MWDS_PROPERTY(intimacy)
MWDS_PROPERTY(intiLevel)
MWDS_PROPERTY(distance)
MWDS_PROPERTY(privacy)
MWDS_PROPERTY(revoked);
MWDS_PROPERTY(videoLink);
MWDS_PROPERTY(videoPhoto);
MWDS_PROPERTY(vip);
MWDS_PROPERTY(avatarFrame);
MWDS_PROPERTY(bubbleFrame);


#pragma mark - 会话 GCConversation

MWDS_PROPERTY(latestMessage);
MWDS_PROPERTY(hightMessage);
MWDS_PROPERTY(unreadMessagesCount);
MWDS_PROPERTY(timestamp);
MWDS_PROPERTY(fetchOfflineTime);
MWDS_PROPERTY(isTop)
MWDS_PROPERTY(manualCancelTop)
MWDS_PROPERTY(autoTop)
MWDS_PROPERTY(chatRound)
MWDS_PROPERTY(showRtcAlert)


#pragma mark - 消息 GCMessage & GCMessageContent
MWDS_PROPERTY(editEnable);
MWDS_PROPERTY(reviewStatus);
MWDS_PROPERTY(reciveCoin);
MWDS_PROPERTY(realPoint);
MWDS_PROPERTY(expireTime);

@end



