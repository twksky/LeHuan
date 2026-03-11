//
//  GCEditInfoUpdateLocalUserInfoTool.m
//  GCMine
//
//  Created by pst on 2022/2/7.
//

#import "QX9_GCEditInfoUpdateLocalUserInfoTool_MY7.h"

@implementation QX9_GCEditInfoUpdateLocalUserInfoTool_MY7
/**
 *  更新本地用户信息
 */
+(void)updateLocalUserInfoWithType:(GCUpdateUserInfoType)type content:(id)content{
    switch (type) {
            // 用户头像
        case GCUpdateUserInfoType_Avatar:
        {
            if ([content isKindOfClass:[NSString class]]) {
                NSString *avatar = content;
                TAUserModel *userModel = MWCache.user;
                userModel.avatar = avatar;
                MWCache.user = userModel;
            }
        }
            break;
            // 用户昵称
        case GCUpdateUserInfoType_Nickname:
        {
            if ([content isKindOfClass:[NSString class]]) {
                NSString *nickname = content;
                TAUserModel *userModel = MWCache.user;
                userModel.nickname = nickname;
                MWCache.user = userModel;
            }
        }
            break;
            // 毕业学校
        case GCUpdateUserInfoType_School:
        {
            if ([content isKindOfClass:[NSString class]]) {
                NSString *school = content;
                TAUserModel *userModel = MWCache.user;
                userModel.school = school;
                MWCache.user = userModel;
            }
        }
            break;
            // 个性签名
        case GCUpdateUserInfoType_Signature:
        {
            if ([content isKindOfClass:[NSString class]]) {
                NSString *sign = content;
                TAUserModel *userModel = MWCache.user;
                userModel.signature = sign;
                MWCache.user = userModel;
            }
        }
            break;
            // 家乡
        case GCUpdateUserInfoType_Hometown:
        {
            if ([content isKindOfClass:[NSString class]]) {
                NSString *hometown = content;
                TAUserModel *userModel = MWCache.user;
                userModel.hometown = hometown;
                MWCache.user = userModel;
            }
        }
            break;
            // 职业
        case GCUpdateUserInfoType_Profession:
        {
            if ([content isKindOfClass:[NSString class]]) {
                NSString *profession = content;
                TAUserModel *userModel = MWCache.user;
                userModel.profession = profession;
                MWCache.user = userModel;
            }
        }
            break;
            
            // 生日
        case GCUpdateUserInfoType_Birthday:
        {
            
        }
            break;
            // 身高
        case GCUpdateUserInfoType_Height:
        {
            if ([content isKindOfClass:[NSString class]]) {
                NSString *heightStr = content;
                TAUserModel *userModel = MWCache.user;
                userModel.height = [heightStr intValue];
                MWCache.user = userModel;
            }

        }
            break;
            // 情感状态
        case GCUpdateUserInfoType_Emotion:
        {
            if ([content isKindOfClass:[NSString class]]) {
                NSString *emotionStatus = content;
                TAUserModel *userModel = MWCache.user;
                userModel.emotionStatus = [emotionStatus integerValue];
                MWCache.user = userModel;
            }

        }
            break;
            // 学历
        case GCUpdateUserInfoType_Education:
        {
            if ([content isKindOfClass:[NSString class]]) {
                NSString *eduStatus = content;
                TAUserModel *userModel = MWCache.user;
                userModel.educationType = [eduStatus integerValue];
                MWCache.user = userModel;
            }

        }
            break;
            // 年收入
        case GCUpdateUserInfoType_Income:
        {
            if ([content isKindOfClass:[NSString class]]) {
                NSString *incomeStatus = content;
                TAUserModel *userModel = MWCache.user;
                userModel.incomeLevel = [incomeStatus integerValue];
                MWCache.user = userModel;
            }

        }
            break;
            // 体重
        case GCUpdateUserInfoType_Weight:
        {
            if ([content isKindOfClass:[NSString class]]) {
                NSString *weightStatus = content;
                TAUserModel *userModel = MWCache.user;
                userModel.weight = [weightStatus intValue];
                MWCache.user = userModel;
            }

        }
            break;
            // 居住情况
        case GCUpdateUserInfoType_Housing:
        {
            if ([content isKindOfClass:[NSString class]]) {
                NSString *housingStatus = content;
                TAUserModel *userModel = MWCache.user;
                userModel.housingType = [housingStatus integerValue];
                MWCache.user = userModel;
            }

        }
            break;
            // 是否购房
        case GCUpdateUserInfoType_House:
        {
            if ([content isKindOfClass:[NSString class]]) {
                NSString *houseStatus = content;
                TAUserModel *userModel = MWCache.user;
                userModel.houseType = [houseStatus integerValue];
                MWCache.user = userModel;
            }

        }
            break;
            // 是否购车
        case GCUpdateUserInfoType_Car:
        {
            if ([content isKindOfClass:[NSString class]]) {
                NSString *carStatus = content;
                TAUserModel *userModel = MWCache.user;
                userModel.carType = [carStatus integerValue];
                MWCache.user = userModel;
            }

        }
            break;
            // 自我介绍
        case GCUpdateUserInfoType_Introduction:
        {
            if ([content isKindOfClass:[NSString class]]) {
                NSString *introduction = content;
                TAUserModel *userModel = MWCache.user;
                userModel.introduction = introduction;
                MWCache.user = userModel;
            }

        }
            break;
            // 我的标签
        case GCUpdateUserInfoType_Label:
        {
            if ([content isKindOfClass:[NSString class]]) {
                NSString *label = content;
                TAUserModel *userModel = MWCache.user;
                userModel.label = label;
                MWCache.user = userModel;
            }

        }
            break;
        default:
            break;
    }
}
@end
