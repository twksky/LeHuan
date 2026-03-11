//
//  Moodel+WCDB.m
//  GCPublic
//
//  Created by apple on 2022/2/9.
//"

#import "Model+WCDB.h"
#import <YYModel/YYModel.h>
#import "MWDataSync+Extension.h"


#pragma mark - 会话
@implementation GCConversation (WCDB)

+ (WCTPropertyList)propertyListWithProperties:(NSArray <NSString *>*)properties option:(MWDataSyncOption)option {
    return GCConversation.AllProperties;
}
@end


#pragma mark - 用户信息
@implementation TAUserModel (WCDB)

+ (WCTPropertyList)propertyListWithProperties:(NSArray <NSString *>*)properties option:(MWDataSyncOption)option {
    
    switch (option) {
            // 白名单
        case MWDataSyncOption_Whitelist: {
            WCTPropertyList propertyList;
            for (int i = 0; i < properties.count; i++) {
                NSString *property = properties[i];
                if ([property isEqualToString:@"account"]) {
                    propertyList.push_back(TAUserModel.account);
                } else if ([property isEqualToString:@"phone"]) {
                    propertyList.push_back(TAUserModel.phone);
                } else if ([property isEqualToString:@"nickname"]) {
                    propertyList.push_back(TAUserModel.nickname);
                } else if ([property isEqualToString:@"avatar"]) {
                    propertyList.push_back(TAUserModel.avatar);
                } else if ([property isEqualToString:@"gender"]) {
                    propertyList.push_back(TAUserModel.gender);
                } else if ([property isEqualToString:@"birthDay"]) {
                    propertyList.push_back(TAUserModel.birthDay);
                } else if ([property isEqualToString:@"height"]) {
                    propertyList.push_back(TAUserModel.height);
                } else if ([property isEqualToString:@"weight"]) {
                    propertyList.push_back(TAUserModel.weight);
                } else if ([property isEqualToString:@"school"]) {
                    propertyList.push_back(TAUserModel.school);
                } else if ([property isEqualToString:@"loc"]) {
                    propertyList.push_back(TAUserModel.loc);
                } else if ([property isEqualToString:@"label"]) {
                    propertyList.push_back(TAUserModel.label);
                } else if ([property isEqualToString:@"introduction"]) {
                    propertyList.push_back(TAUserModel.introduction);
                } else if ([property isEqualToString:@"signature"]) {
                    propertyList.push_back(TAUserModel.signature);
                } else if ([property isEqualToString:@"voiceSignature"]) {
                    propertyList.push_back(TAUserModel.voiceSignature);
                } else if ([property isEqualToString:@"profession"]) {
                    propertyList.push_back(TAUserModel.profession);
                } else if ([property isEqualToString:@"hometown"]) {
                    propertyList.push_back(TAUserModel.hometown);
                } else if ([property isEqualToString:@"status"]) {
                    propertyList.push_back(TAUserModel.status);
                } else if ([property isEqualToString:@"ristStatus"]) {
                    propertyList.push_back(TAUserModel.ristStatus);
                } else if ([property isEqualToString:@"muteStatus"]) {
                    propertyList.push_back(TAUserModel.muteStatus);
                } else if ([property isEqualToString:@"emotionStatus"]) {
                    propertyList.push_back(TAUserModel.emotionStatus);
                } else if ([property isEqualToString:@"educationType"]) {
                    propertyList.push_back(TAUserModel.educationType);
                } else if ([property isEqualToString:@"incomeLevel"]) {
                    propertyList.push_back(TAUserModel.incomeLevel);
                } else if ([property isEqualToString:@"housingType"]) {
                    propertyList.push_back(TAUserModel.housingType);
                } else if ([property isEqualToString:@"carType"]) {
                    propertyList.push_back(TAUserModel.carType);
                } else if ([property isEqualToString:@"noNew"]) {
                    propertyList.push_back(TAUserModel.noNew);
                } else if ([property isEqualToString:@"isPerfectInfo"]) {
                    propertyList.push_back(TAUserModel.isPerfectInfo);
                } else if ([property isEqualToString:@"remarkName"]) {
                    propertyList.push_back(TAUserModel.remarkName);
                } else if ([property isEqualToString:@"beLikeNum"]) {
                    propertyList.push_back(TAUserModel.beLikeNum);
                } else if ([property isEqualToString:@"setPwd"]) {
                    propertyList.push_back(TAUserModel.setPwd);
                } else if ([property isEqualToString:@"houseType"]) {
                    propertyList.push_back(TAUserModel.houseType);
                } else if ([property isEqualToString:@"beThumbsUp"]) {
                    propertyList.push_back(TAUserModel.beThumbsUp);
                } else if ([property isEqualToString:@"realAuth"]) {
                    propertyList.push_back(TAUserModel.realAuth);
                } else if ([property isEqualToString:@"phoneAuth"]) {
                    propertyList.push_back(TAUserModel.phoneAuth);
                } else if ([property isEqualToString:@"idAuth"]) {
                    propertyList.push_back(TAUserModel.idAuth);
                } else if ([property isEqualToString:@"voiceLen"]) {
                    propertyList.push_back(TAUserModel.voiceLen);
                } else if ([property isEqualToString:@"wealth"]) {
                    propertyList.push_back(TAUserModel.wealth);
                } else if ([property isEqualToString:@"charm"]) {
                    propertyList.push_back(TAUserModel.charm);
                }
                
                else if ([property isEqualToString:@"liked"]) {
                    propertyList.push_back(TAUserModel.liked);
                }else if ([property isEqualToString:@"isAttention"]) {
                    propertyList.push_back(TAUserModel.isAttention);
                } else if ([property isEqualToString:@"isFans"]) {
                    propertyList.push_back(TAUserModel.isFans);
                } else if ([property isEqualToString:@"intimacy"]) {
                    propertyList.push_back(TAUserModel.intimacy);
                } else if ([property isEqualToString:@"distance"]) {
                    propertyList.push_back(TAUserModel.distance);
                } else if ([property isEqualToString:@"intiLevel"]) {
                    propertyList.push_back(TAUserModel.intiLevel);
                } else if ([property isEqualToString:@"privacy"]) {
                    propertyList.push_back(TAUserModel.privacy);
                } else if ([property isEqualToString:@"revoked"]) {
                    propertyList.push_back(TAUserModel.revoked);
                } else if ([property isEqualToString:@"videoLink"]) {
                    propertyList.push_back(TAUserModel.videoLink);
                } else if ([property isEqualToString:@"videoPhoto"]) {
                    propertyList.push_back(TAUserModel.videoPhoto);
                }
                    
            }
            return propertyList;
        }

        default:
            return TAUserModel.AllProperties;
    }
}

- (id)archivedWCTValue {
    return [self yy_modelToJSONString];
}

+ (WCTColumnType)columnTypeForWCDB {
    return WCTColumnTypeString;    // 类型为String
}

+ (instancetype)unarchiveWithWCTValue:(WCTValue *)value {
    return value ? [TAUserModel yy_modelWithJSON:value] : nil;
}

WCDB_IMPLEMENTATION(TAUserModel)
WCDB_PRIMARY(TAUserModel, userId)

WCDB_SYNTHESIZE(TAUserModel, userId);
WCDB_SYNTHESIZE(TAUserModel, account);
WCDB_SYNTHESIZE(TAUserModel, phone);
WCDB_SYNTHESIZE(TAUserModel, nickname);
WCDB_SYNTHESIZE(TAUserModel, avatar);
WCDB_SYNTHESIZE(TAUserModel, gender);
WCDB_SYNTHESIZE(TAUserModel, birthDay);
WCDB_SYNTHESIZE(TAUserModel, height);
WCDB_SYNTHESIZE(TAUserModel, weight);
WCDB_SYNTHESIZE(TAUserModel, school);
WCDB_SYNTHESIZE(TAUserModel, loc);
WCDB_SYNTHESIZE(TAUserModel, label);
WCDB_SYNTHESIZE(TAUserModel, introduction);
WCDB_SYNTHESIZE(TAUserModel, signature);
WCDB_SYNTHESIZE(TAUserModel, voiceSignature);
WCDB_SYNTHESIZE(TAUserModel, profession);
WCDB_SYNTHESIZE(TAUserModel, hometown);
WCDB_SYNTHESIZE(TAUserModel, status);
WCDB_SYNTHESIZE(TAUserModel, ristStatus);
WCDB_SYNTHESIZE(TAUserModel, muteStatus);
WCDB_SYNTHESIZE(TAUserModel, emotionStatus);
WCDB_SYNTHESIZE(TAUserModel, educationType);
WCDB_SYNTHESIZE(TAUserModel, incomeLevel);
WCDB_SYNTHESIZE(TAUserModel, housingType);
WCDB_SYNTHESIZE(TAUserModel, carType);

WCDB_SYNTHESIZE(TAUserModel, noNew);
WCDB_SYNTHESIZE(TAUserModel, isPerfectInfo);
WCDB_SYNTHESIZE(TAUserModel, remarkName);
WCDB_SYNTHESIZE(TAUserModel, beLikeNum);
WCDB_SYNTHESIZE(TAUserModel, setPwd);
WCDB_SYNTHESIZE(TAUserModel, houseType);
WCDB_SYNTHESIZE(TAUserModel, beThumbsUp);
WCDB_SYNTHESIZE(TAUserModel, realAuth);
WCDB_SYNTHESIZE(TAUserModel, phoneAuth);
WCDB_SYNTHESIZE(TAUserModel, idAuth);
WCDB_SYNTHESIZE(TAUserModel, voiceLen);
WCDB_SYNTHESIZE(TAUserModel, wealth);
WCDB_SYNTHESIZE(TAUserModel, charm);

WCDB_SYNTHESIZE(TAUserModel, liked);
WCDB_SYNTHESIZE(TAUserModel, isAttention);
WCDB_SYNTHESIZE(TAUserModel, isFans);
WCDB_SYNTHESIZE(TAUserModel, intimacy);
WCDB_SYNTHESIZE(TAUserModel, intiLevel);
WCDB_SYNTHESIZE(TAUserModel, distance);
WCDB_SYNTHESIZE(TAUserModel, privacy);
WCDB_SYNTHESIZE(TAUserModel, revoked);

WCDB_SYNTHESIZE(TAUserModel, videoLink);
WCDB_SYNTHESIZE(TAUserModel, videoPhoto);


WCDB_INDEX(TAUserModel, "_index", userId);
WCDB_INDEX(TAUserModel, "_indexNickname", nickname);
//WCDB_INDEX(TAUserModel, "_indexLocation", loc);
WCDB_INDEX(TAUserModel, "_indexStatus", status);
WCDB_INDEX(TAUserModel, "_indexRistStatus", ristStatus);
WCDB_INDEX(TAUserModel, "_indexMuteStatus", muteStatus);
WCDB_INDEX(TAUserModel, "_indexEmotionStatus", emotionStatus);
WCDB_INDEX(TAUserModel, "_indexIncomeLevel", incomeLevel);
WCDB_INDEX(TAUserModel, "_indexComplete", isPerfectInfo);

///好友： isAttention && isFans
WCDB_INDEX(TAUserModel, "_indexIsFriend", isAttention);
WCDB_INDEX(TAUserModel, "_indexIsFriend", isFans);



@end
