//
//  Moodel+WCDB.m
//  GCPublic
//
//  Created by alfie on 2022/2/9.
//"

#import "Model+WCDB.h"
#import <YYModel/YYModel.h>
#import "MWDataSync+Extension.h"


#pragma mark - 会话
@implementation TCYGCConversation (WCDB)

+ (WCTPropertyList)propertyListWithProperties:(NSArray <NSString *>*)properties option:(MWDataSyncOption)option {
    
    switch (option) {
            // 白名单
        case MWDataSyncOption_Whitelist: {
            WCTPropertyList propertyList;
            for (int i = 0; i < properties.count; i++) {
                NSString *property = properties[i];
                if ([property isEqualToString:@"unreadMessagesCount"]) {
                    propertyList.push_back(GCConversation.unreadMessagesCount);
                } else if ([property isEqualToString:@"timestamp"]) {
                    propertyList.push_back(GCConversation.timestamp);
                } else if ([property isEqualToString:@"fetchOfflineTime"]) {
                    propertyList.push_back(GCConversation.fetchOfflineTime);
                } else if ([property isEqualToString:@"highLMsgId"]) {
                    propertyList.push_back(GCConversation.highLMsgId);
                } else if ([property isEqualToString:@"isTop"]) {
                    propertyList.push_back(GCConversation.isTop);
                }else if ([property isEqualToString:@"manualCancelTop"]) {
                    propertyList.push_back(GCConversation.manualCancelTop);
                }else if ([property isEqualToString:@"autoTop"]) {
                    propertyList.push_back(GCConversation.autoTop);
                }else if ([property isEqualToString:@"chatRound"]) {
                    propertyList.push_back(GCConversation.chatRound);
                }else if ([property isEqualToString:@"showRtcAlert"]) {
                    propertyList.push_back(GCConversation.showRtcAlert);
                }
                    
            }
            return propertyList;
        }
            
            // 黑名单
        case MWDataSyncOption_Blacklist: {
            WCTPropertyList propertyList = GCUserModel.AllProperties;
            if (![properties containsObject:@"unreadMessagesCount"]) propertyList.push_back(GCConversation.unreadMessagesCount);
            if (![properties containsObject:@"timestamp"]) propertyList.push_back(GCConversation.timestamp);
            if (![properties containsObject:@"fetchOfflineTime"]) propertyList.push_back(GCConversation.fetchOfflineTime);
            return propertyList;
        }

        default:
            return GCConversation.AllProperties;
    }
}
@end


#pragma mark - 用户信息
@implementation GCUserModel (WCDB)

+ (WCTPropertyList)propertyListWithProperties:(NSArray <NSString *>*)properties option:(MWDataSyncOption)option {
    
    switch (option) {
            // 白名单
        case MWDataSyncOption_Whitelist: {
            WCTPropertyList propertyList;
            for (int i = 0; i < properties.count; i++) {
                NSString *property = properties[i];
                if ([property isEqualToString:@"account"]) {
                    propertyList.push_back(GCUserModel.account);
                } else if ([property isEqualToString:@"phone"]) {
                    propertyList.push_back(GCUserModel.phone);
                } else if ([property isEqualToString:@"nickname"]) {
                    propertyList.push_back(GCUserModel.nickname);
                } else if ([property isEqualToString:@"avatar"]) {
                    propertyList.push_back(GCUserModel.avatar);
                } else if ([property isEqualToString:@"gender"]) {
                    propertyList.push_back(GCUserModel.gender);
                } else if ([property isEqualToString:@"birthDay"]) {
                    propertyList.push_back(GCUserModel.birthDay);
                } else if ([property isEqualToString:@"height"]) {
                    propertyList.push_back(GCUserModel.height);
                } else if ([property isEqualToString:@"weight"]) {
                    propertyList.push_back(GCUserModel.weight);
                } else if ([property isEqualToString:@"school"]) {
                    propertyList.push_back(GCUserModel.school);
                } else if ([property isEqualToString:@"loc"]) {
                    propertyList.push_back(GCUserModel.loc);
                } else if ([property isEqualToString:@"label"]) {
                    propertyList.push_back(GCUserModel.label);
                } else if ([property isEqualToString:@"introduction"]) {
                    propertyList.push_back(GCUserModel.introduction);
                } else if ([property isEqualToString:@"signature"]) {
                    propertyList.push_back(GCUserModel.signature);
                } else if ([property isEqualToString:@"voiceSignature"]) {
                    propertyList.push_back(GCUserModel.voiceSignature);
                } else if ([property isEqualToString:@"profession"]) {
                    propertyList.push_back(GCUserModel.profession);
                } else if ([property isEqualToString:@"hometown"]) {
                    propertyList.push_back(GCUserModel.hometown);
                } else if ([property isEqualToString:@"status"]) {
                    propertyList.push_back(GCUserModel.status);
                } else if ([property isEqualToString:@"ristStatus"]) {
                    propertyList.push_back(GCUserModel.ristStatus);
                } else if ([property isEqualToString:@"muteStatus"]) {
                    propertyList.push_back(GCUserModel.muteStatus);
                } else if ([property isEqualToString:@"emotionStatus"]) {
                    propertyList.push_back(GCUserModel.emotionStatus);
                } else if ([property isEqualToString:@"educationType"]) {
                    propertyList.push_back(GCUserModel.educationType);
                } else if ([property isEqualToString:@"incomeLevel"]) {
                    propertyList.push_back(GCUserModel.incomeLevel);
                } else if ([property isEqualToString:@"housingType"]) {
                    propertyList.push_back(GCUserModel.housingType);
                } else if ([property isEqualToString:@"carType"]) {
                    propertyList.push_back(GCUserModel.carType);
                } else if ([property isEqualToString:@"noNew"]) {
                    propertyList.push_back(GCUserModel.noNew);
                } else if ([property isEqualToString:@"isPerfectInfo"]) {
                    propertyList.push_back(GCUserModel.isPerfectInfo);
                } else if ([property isEqualToString:@"remarkName"]) {
                    propertyList.push_back(GCUserModel.remarkName);
                } else if ([property isEqualToString:@"beLikeNum"]) {
                    propertyList.push_back(GCUserModel.beLikeNum);
                } else if ([property isEqualToString:@"setPwd"]) {
                    propertyList.push_back(GCUserModel.setPwd);
                } else if ([property isEqualToString:@"houseType"]) {
                    propertyList.push_back(GCUserModel.houseType);
                } else if ([property isEqualToString:@"beThumbsUp"]) {
                    propertyList.push_back(GCUserModel.beThumbsUp);
                } else if ([property isEqualToString:@"realAuth"]) {
                    propertyList.push_back(GCUserModel.realAuth);
                } else if ([property isEqualToString:@"phoneAuth"]) {
                    propertyList.push_back(GCUserModel.phoneAuth);
                } else if ([property isEqualToString:@"idAuth"]) {
                    propertyList.push_back(GCUserModel.idAuth);
                } else if ([property isEqualToString:@"voiceLen"]) {
                    propertyList.push_back(GCUserModel.voiceLen);
                } else if ([property isEqualToString:@"wealth"]) {
                    propertyList.push_back(GCUserModel.wealth);
                } else if ([property isEqualToString:@"charm"]) {
                    propertyList.push_back(GCUserModel.charm);
                } else if ([property isEqualToString:@"noble"]) {
                    propertyList.push_back(GCUserModel.noble);
                } else if ([property isEqualToString:@"isAttention"]) {
                    propertyList.push_back(GCUserModel.isAttention);
                } else if ([property isEqualToString:@"isFans"]) {
                    propertyList.push_back(GCUserModel.isFans);
                } else if ([property isEqualToString:@"intimacy"]) {
                    propertyList.push_back(GCUserModel.intimacy);
                } else if ([property isEqualToString:@"distance"]) {
                    propertyList.push_back(GCUserModel.distance);
                } else if ([property isEqualToString:@"intiLevel"]) {
                    propertyList.push_back(GCUserModel.intiLevel);
                } else if ([property isEqualToString:@"privacy"]) {
                    propertyList.push_back(GCUserModel.privacy);
                } else if ([property isEqualToString:@"revoked"]) {
                    propertyList.push_back(GCUserModel.revoked);
                } else if ([property isEqualToString:@"ut"]) {
                    propertyList.push_back(GCUserModel.ut);
                }else if ([property isEqualToString:@"videoLink"]) {
                    propertyList.push_back(GCUserModel.videoLink);
                }else if ([property isEqualToString:@"videoPhoto"]) {
                    propertyList.push_back(GCUserModel.videoPhoto);
                }else if ([property isEqualToString:@"vip"]) {
                    propertyList.push_back(GCUserModel.vip);
                }else if ([property isEqualToString:@"avatarFrame"]) {
                    propertyList.push_back(GCUserModel.avatarFrame);
                }else if ([property isEqualToString:@"bubbleFrame"]) {
                    propertyList.push_back(GCUserModel.bubbleFrame);
                }
                    
            }
            return propertyList;
        }
            
            // 黑名单
        case MWDataSyncOption_Blacklist: {
            WCTPropertyList propertyList = GCUserModel.AllProperties;
            if (![properties containsObject:@"account"]) propertyList.push_back(GCUserModel.account);
            if (![properties containsObject:@"phone"]) propertyList.push_back(GCUserModel.phone);
            if (![properties containsObject:@"nickname"]) propertyList.push_back(GCUserModel.nickname);
            if (![properties containsObject:@"avatar"]) propertyList.push_back(GCUserModel.avatar);
            if (![properties containsObject:@"gender"]) propertyList.push_back(GCUserModel.gender);
            if (![properties containsObject:@"birthDay"]) propertyList.push_back(GCUserModel.birthDay);
            if (![properties containsObject:@"height"]) propertyList.push_back(GCUserModel.height);
            if (![properties containsObject:@"weight"]) propertyList.push_back(GCUserModel.weight);
            if (![properties containsObject:@"school"]) propertyList.push_back(GCUserModel.school);
            if (![properties containsObject:@"loc"]) propertyList.push_back(GCUserModel.loc);
            if (![properties containsObject:@"label"]) propertyList.push_back(GCUserModel.label);
            if (![properties containsObject:@"introduction"]) propertyList.push_back(GCUserModel.introduction);
            if (![properties containsObject:@"signature"]) propertyList.push_back(GCUserModel.signature);
            if (![properties containsObject:@"voiceSignature"]) propertyList.push_back(GCUserModel.voiceSignature);
            if (![properties containsObject:@"profession"]) propertyList.push_back(GCUserModel.profession);
            if (![properties containsObject:@"hometown"]) propertyList.push_back(GCUserModel.hometown);
            if (![properties containsObject:@"status"]) propertyList.push_back(GCUserModel.status);
            if (![properties containsObject:@"ristStatus"]) propertyList.push_back(GCUserModel.ristStatus);
            if (![properties containsObject:@"muteStatus"]) propertyList.push_back(GCUserModel.muteStatus);
            if (![properties containsObject:@"emotionStatus"]) propertyList.push_back(GCUserModel.emotionStatus);
            if (![properties containsObject:@"educationType"]) propertyList.push_back(GCUserModel.educationType);
            if (![properties containsObject:@"incomeLevel"]) propertyList.push_back(GCUserModel.incomeLevel);
            if (![properties containsObject:@"housingType"]) propertyList.push_back(GCUserModel.housingType);
            if (![properties containsObject:@"carType"]) propertyList.push_back(GCUserModel.carType);
            if (![properties containsObject:@"noNew"]) propertyList.push_back(GCUserModel.noNew);
            if (![properties containsObject:@"isPerfectInfo"]) propertyList.push_back(GCUserModel.isPerfectInfo);
            if (![properties containsObject:@"remarkName"]) propertyList.push_back(GCUserModel.remarkName);
            if (![properties containsObject:@"beLikeNum"]) propertyList.push_back(GCUserModel.beLikeNum);
            if (![properties containsObject:@"setPwd"]) propertyList.push_back(GCUserModel.setPwd);
            if (![properties containsObject:@"houseType"]) propertyList.push_back(GCUserModel.houseType);
            if (![properties containsObject:@"beThumbsUp"]) propertyList.push_back(GCUserModel.beThumbsUp);
            if (![properties containsObject:@"realAuth"]) propertyList.push_back(GCUserModel.realAuth);
            if (![properties containsObject:@"phoneAuth"]) propertyList.push_back(GCUserModel.phoneAuth);
            if (![properties containsObject:@"idAuth"]) propertyList.push_back(GCUserModel.idAuth);
            if (![properties containsObject:@"voiceLen"]) propertyList.push_back(GCUserModel.voiceLen);
            if (![properties containsObject:@"wealth"]) propertyList.push_back(GCUserModel.wealth);
            if (![properties containsObject:@"charm"]) propertyList.push_back(GCUserModel.charm);
            if (![properties containsObject:@"noble"]) propertyList.push_back(GCUserModel.noble);
            if (![properties containsObject:@"isAttention"]) propertyList.push_back(GCUserModel.isAttention);
            if (![properties containsObject:@"isFans"]) propertyList.push_back(GCUserModel.isFans);
            if (![properties containsObject:@"intimacy"]) propertyList.push_back(GCUserModel.intimacy);
            if (![properties containsObject:@"distance"]) propertyList.push_back(GCUserModel.distance);
            if (![properties containsObject:@"intiLevel"]) propertyList.push_back(GCUserModel.intiLevel);
            if (![properties containsObject:@"privacy"]) propertyList.push_back(GCUserModel.privacy);
            if (![properties containsObject:@"revoked"]) propertyList.push_back(GCUserModel.revoked);
            if (![properties containsObject:@"ut"]) propertyList.push_back(GCUserModel.ut);
            if (![properties containsObject:@"videoLink"]) propertyList.push_back(GCUserModel.videoLink);
            if (![properties containsObject:@"videoPhoto"]) propertyList.push_back(GCUserModel.videoPhoto);
            if (![properties containsObject:@"vip"]) propertyList.push_back(GCUserModel.vip);
            if (![properties containsObject:@"avatarFrame"]) propertyList.push_back(GCUserModel.avatarFrame);
            if (![properties containsObject:@"bubbleFrame"]) propertyList.push_back(GCUserModel.bubbleFrame);

//            for (int i = 0; i < properties.count; i++) {
//                NSString *property = properties[i];
//                if ([property isEqualToString:@"account"]) {
//                    propertyList.remove(GCUserModel.account);
//                } else if ([property isEqualToString:@"phone"]) {
//                    propertyList.remove(GCUserModel.phone);
//                } else if ([property isEqualToString:@"nickname"]) {
//                    propertyList.remove(GCUserModel.nickname);
//                } else if ([property isEqualToString:@"avatar"]) {
//                    propertyList.remove(GCUserModel.avatar);
//                } else if ([property isEqualToString:@"gender"]) {
//                    propertyList.remove(GCUserModel.gender);
//                } else if ([property isEqualToString:@"birthDay"]) {
//                    propertyList.remove(GCUserModel.birthDay);
//                } else if ([property isEqualToString:@"height"]) {
//                    propertyList.remove(GCUserModel.height);
//                } else if ([property isEqualToString:@"weight"]) {
//                    propertyList.remove(GCUserModel.weight);
//                } else if ([property isEqualToString:@"school"]) {
//                    propertyList.remove(GCUserModel.school);
//                } else if ([property isEqualToString:@"loc"]) {
//                    propertyList.remove(GCUserModel.location);
//                } else if ([property isEqualToString:@"label"]) {
//                    propertyList.remove(GCUserModel.label);
//                } else if ([property isEqualToString:@"introduction"]) {
//                    propertyList.remove(GCUserModel.introduction);
//                } else if ([property isEqualToString:@"signature"]) {
//                    propertyList.remove(GCUserModel.signature);
//                } else if ([property isEqualToString:@"voiceSignature"]) {
//                    propertyList.remove(GCUserModel.voiceSignature);
//                } else if ([property isEqualToString:@"profession"]) {
//                    propertyList.remove(GCUserModel.profession);
//                } else if ([property isEqualToString:@"hometown"]) {
//                    propertyList.remove(GCUserModel.hometown);
//                } else if ([property isEqualToString:@"status"]) {
//                    propertyList.remove(GCUserModel.status);
//                } else if ([property isEqualToString:@"ristStatus"]) {
//                    propertyList.remove(GCUserModel.ristStatus);
//                } else if ([property isEqualToString:@"muteStatus"]) {
//                    propertyList.remove(GCUserModel.muteStatus);
//                } else if ([property isEqualToString:@"emotionStatus"]) {
//                    propertyList.remove(GCUserModel.emotionStatus);
//                } else if ([property isEqualToString:@"educationType"]) {
//                    propertyList.remove(GCUserModel.educationType);
//                } else if ([property isEqualToString:@"incomeLevel"]) {
//                    propertyList.remove(GCUserModel.incomeLevel);
//                } else if ([property isEqualToString:@"housingType"]) {
//                    propertyList.remove(GCUserModel.housingType);
//                } else if ([property isEqualToString:@"carType"]) {
//                    propertyList.remove(GCUserModel.carType);
//                } else if ([property isEqualToString:@"isNew"]) {
//                    propertyList.remove(GCUserModel.isNew);
//                } else if ([property isEqualToString:@"isPerfectInfo"]) {
//                    propertyList.remove(GCUserModel.isPerfectInfo);
//                } else if ([property isEqualToString:@"remarkName"]) {
//                    propertyList.remove(GCUserModel.remarkName);
//                } else if ([property isEqualToString:@"beLikeNum"]) {
//                    propertyList.remove(GCUserModel.beLikeNum);
//                } else if ([property isEqualToString:@"setPwd"]) {
//                    propertyList.remove(GCUserModel.setPwd);
//                } else if ([property isEqualToString:@"houseType"]) {
//                    propertyList.remove(GCUserModel.houseType);
//                } else if ([property isEqualToString:@"beThumbsUp"]) {
//                    propertyList.remove(GCUserModel.beThumbsUp);
//                } else if ([property isEqualToString:@"realAuth"]) {
//                    propertyList.remove(GCUserModel.realAuth);
//                } else if ([property isEqualToString:@"phoneAuth"]) {
//                    propertyList.remove(GCUserModel.phoneAuth);
//                } else if ([property isEqualToString:@"idAuth"]) {
//                    propertyList.remove(GCUserModel.idAuth);
//                } else if ([property isEqualToString:@"voiceLen"]) {
//                    propertyList.remove(GCUserModel.voiceLen);
//                } else if ([property isEqualToString:@"wealth"]) {
//                    propertyList.remove(GCUserModel.wealth);
//                } else if ([property isEqualToString:@"charm"]) {
//                    propertyList.remove(GCUserModel.charm);
//                } else if ([property isEqualToString:@"noble"]) {
//                    propertyList.remove(GCUserModel.noble);
//                }
//            }
            return propertyList;
        }

        default:
            return GCUserModel.AllProperties;
    }
}

- (id)archivedWCTValue {
    return [self yy_modelToJSONString];
}

+ (WCTColumnType)columnTypeForWCDB {
    return WCTColumnTypeString;    // 类型为String
}

+ (instancetype)unarchiveWithWCTValue:(WCTValue *)value {
    return value ? [GCUserModel yy_modelWithJSON:value] : nil;
}

WCDB_IMPLEMENTATION(GCUserModel)
WCDB_PRIMARY(GCUserModel, userId)

WCDB_SYNTHESIZE(GCUserModel, userId);
WCDB_SYNTHESIZE(GCUserModel, account);
WCDB_SYNTHESIZE(GCUserModel, phone);
WCDB_SYNTHESIZE(GCUserModel, nickname);
WCDB_SYNTHESIZE(GCUserModel, avatar);
WCDB_SYNTHESIZE(GCUserModel, gender);
WCDB_SYNTHESIZE(GCUserModel, birthDay);
WCDB_SYNTHESIZE(GCUserModel, height);
WCDB_SYNTHESIZE(GCUserModel, weight);
WCDB_SYNTHESIZE(GCUserModel, school);
WCDB_SYNTHESIZE(GCUserModel, loc);
WCDB_SYNTHESIZE(GCUserModel, label);
WCDB_SYNTHESIZE(GCUserModel, introduction);
WCDB_SYNTHESIZE(GCUserModel, signature);
WCDB_SYNTHESIZE(GCUserModel, voiceSignature);
WCDB_SYNTHESIZE(GCUserModel, profession);
WCDB_SYNTHESIZE(GCUserModel, hometown);
WCDB_SYNTHESIZE(GCUserModel, status);
WCDB_SYNTHESIZE(GCUserModel, ristStatus);
WCDB_SYNTHESIZE(GCUserModel, muteStatus);
WCDB_SYNTHESIZE(GCUserModel, emotionStatus);
WCDB_SYNTHESIZE(GCUserModel, educationType);
WCDB_SYNTHESIZE(GCUserModel, incomeLevel);
WCDB_SYNTHESIZE(GCUserModel, housingType);
WCDB_SYNTHESIZE(GCUserModel, carType);
WCDB_SYNTHESIZE(GCUserModel, noNew);
WCDB_SYNTHESIZE(GCUserModel, isPerfectInfo);
WCDB_SYNTHESIZE(GCUserModel, remarkName);
WCDB_SYNTHESIZE(GCUserModel, beLikeNum);
WCDB_SYNTHESIZE(GCUserModel, setPwd);
WCDB_SYNTHESIZE(GCUserModel, houseType);
WCDB_SYNTHESIZE(GCUserModel, beThumbsUp);
WCDB_SYNTHESIZE(GCUserModel, realAuth);
WCDB_SYNTHESIZE(GCUserModel, phoneAuth);
WCDB_SYNTHESIZE(GCUserModel, idAuth);
WCDB_SYNTHESIZE(GCUserModel, voiceLen);
WCDB_SYNTHESIZE(GCUserModel, wealth);
WCDB_SYNTHESIZE(GCUserModel, charm);
WCDB_SYNTHESIZE(GCUserModel, noble);
WCDB_SYNTHESIZE(GCUserModel, isAttention);
WCDB_SYNTHESIZE(GCUserModel, isFans);
WCDB_SYNTHESIZE(GCUserModel, intimacy);
WCDB_SYNTHESIZE(GCUserModel, intiLevel);
WCDB_SYNTHESIZE(GCUserModel, distance);
WCDB_SYNTHESIZE(GCUserModel, privacy);
WCDB_SYNTHESIZE(GCUserModel, revoked);
WCDB_SYNTHESIZE(GCUserModel, ut);
WCDB_SYNTHESIZE(GCUserModel, videoLink);
WCDB_SYNTHESIZE(GCUserModel, videoPhoto);
WCDB_SYNTHESIZE(GCUserModel, vip);
WCDB_SYNTHESIZE(GCUserModel, avatarFrame);
WCDB_SYNTHESIZE(GCUserModel, bubbleFrame);


WCDB_INDEX(GCUserModel, "_index", userId);
WCDB_INDEX(GCUserModel, "_indexNickname", nickname);
//WCDB_INDEX(GCUserModel, "_indexLocation", loc);
WCDB_INDEX(GCUserModel, "_indexStatus", status);
WCDB_INDEX(GCUserModel, "_indexRistStatus", ristStatus);
WCDB_INDEX(GCUserModel, "_indexMuteStatus", muteStatus);
WCDB_INDEX(GCUserModel, "_indexEmotionStatus", emotionStatus);
WCDB_INDEX(GCUserModel, "_indexIncomeLevel", incomeLevel);
WCDB_INDEX(GCUserModel, "_indexComplete", isPerfectInfo);

///好友： isAttention && isFans
WCDB_INDEX(GCUserModel, "_indexIsFriend", isAttention);
WCDB_INDEX(GCUserModel, "_indexIsFriend", isFans);



@end
