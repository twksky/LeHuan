//
//  TAUserModel.m
//  GCPublic
//
//  Created by apple on 2022/1/12.
//

#import "TAUserModel.h"
#import "Model+WCDB.h"
#import <YYModel/YYModel.h>


#import "GCPublic.h"
#import "YYModel.h"


@implementation GCLoginReplyModel
+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"isRegister" : @"register",
    };
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{@"user" : [TAUserModel class],
    };
}

- (id)archivedWCTValue {

    return [self yy_modelToJSONString];
}

+ (WCTColumnType)columnTypeForWCDB {

    return WCTColumnTypeString;    // 类型为String
}

+ (instancetype)unarchiveWithWCTValue:(WCTValue *)value {

    return value ? [GCLoginReplyModel yy_modelWithJSON:value] : nil;
}

@end

@implementation GCUserLocationModel

- (id)archivedWCTValue {

    return [self yy_modelToJSONString];
}

+ (WCTColumnType)columnTypeForWCDB {

    return WCTColumnTypeString;    // 类型为String
}

+ (instancetype)unarchiveWithWCTValue:(WCTValue *)value {

    return value ? [GCUserLocationModel yy_modelWithJSON:value] : nil;
}



@end


@implementation TAUserModel

+ (TAUserModel *)currentModel{
    NSDictionary *dataDic = [[NSUserDefaults standardUserDefaults] valueForKey:@"USERNEWDATALOCAL"];
    if(dataDic){
        TAUserModel *model = [TAUserModel yy_modelWithDictionary:dataDic];
        return model;
    }else{
        return nil;
    }
}

+ (void)setEmpty{
    [[NSUserDefaults standardUserDefaults]setValue:nil forKey:@"USERNEWDATALOCAL"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

///数据本地化
- (void)sysncData{
    NSDictionary *dataDic = [self yy_modelToJSONObject];
    [[NSUserDefaults standardUserDefaults]setValue:dataDic forKey:@"USERNEWDATALOCAL"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (int32_t)getTargetLevel:(int32_t)useKind
{
    if ([self isMale]) {
        return _maleGrade;
    }
    
    if (useKind == 1) {
        return _girlGradeNew;
    }
    return _girlGradeOld;
}

- (BOOL)isKai{
    
//    if (!self.review) {
//        printf("YYYYYYYYYYYYYYYYYYYYYYY");
//        return YES;
//    }else{
        BOOL NonOrganicIndex = [[NSUserDefaults standardUserDefaults]boolForKey:@"tNonOrganic"];
        if(NonOrganicIndex){
            printf("YYYYYYYYYYYYYYYYYYYYYYY--");
            return YES;
        }else{
            BOOL NonOrganicIndex = [[NSUserDefaults standardUserDefaults]boolForKey:@"tNonOrganic---review"];
            if(NonOrganicIndex){
                //非审
                printf("YYYYYYYYYYYYYYYYYYYYYYY--");
                printf("isKai");
                return YES;
            }else{
                if (self.review) {
                    //非s
                    printf("YYYYYYYYYYYYYYYYYYYYYYY--1111");
                    return NO;
                }else{
                    //审
                    printf("YYYYYYYYYYYYYYYYYYYYYYY--22222");
                    return YES;
                }
            }
        }
}

+ (BOOL)isKai_chushihua{
    BOOL NonOrganicIndex = [[NSUserDefaults standardUserDefaults]boolForKey:@"tNonOrganic"];
    if(NonOrganicIndex){
        return YES;
    }else{
        BOOL NonOrganicIndex = [[NSUserDefaults standardUserDefaults]boolForKey:@"tNonOrganic---review"];
        if(NonOrganicIndex){
            //非审
            printf("isKai");
            return YES;
        }else{
            //审
            printf("isKai----NO");
            return NO;
        }
    }
}

-(void)setReview:(int)review{
//    printf("YYYYYYYYYYYYYYYYYYYYYYY--sssss%zd",review);
    BOOL NonOrganicIndex = [[NSUserDefaults standardUserDefaults]boolForKey:@"tNonOrganic---review"];
    if(NonOrganicIndex){
        _review = 1;
    }else{
        _review = review;
        if (review == 1) {
            [[NSUserDefaults standardUserDefaults]setBool:NO forKey:@"tNonOrganic---review"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }else{
            [[NSUserDefaults standardUserDefaults]setBool:YES forKey:@"tNonOrganic---review"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
    }
}

///// 添加数据同步
//- (void)setUserId:(int64_t)userId {
//    if (_userId != userId) {
//        [MWDataSync removeSyncObject:self];
//        _userId = userId;
//        [MWDataSync addSyncObject:self];
//    }
//}

- (BOOL)hasVideoShow
{
    return (_videoLink.length && _videoPhoto.length);
}


#pragma mark - Getter

- (BOOL)isMale{
    return _gender == GCGenderTypeMale;
}

- (BOOL)isFemale
{
    return _gender == GCGenderTypeFemale;
}


- (BOOL)isOfficeAccount {

    if (self.userId == MWCache.globalConfig.helper.userId ||
        self.userId == MWCache.globalConfig.secretary.userId) {
        return YES;
    }
    
    if (self.userId == GCConversationId_HelperId ||
        self.userId == GCConversationId_SecretaryId) {
        return YES;
    }
    return NO;
}

//#ifdef DEBUG
//// 临时测试，修改UT
//- (GCUserType)ut {
//    if (self.userId == 5944) {
//        return GCUserTypeMember;
//    }
//    return _ut;
//}
//#endif

/// 视频推荐弹窗里判断是否新用户，一天内
- (BOOL)isOldForRecommend {
    return NSDate.date.timeIntervalSince1970 * 1000 - self.registerTime > 24*3600000;
}

/*
- (BOOL)isNew {
    if (NSDate.date.timeIntervalSince1970 * 1000 - self.noNew < 0) {
        return YES;
    }
    return NO;
}*/

- (BOOL)isFriend {
    return self.isFans && self.isAttention;
}

- (NSString *)disPlayName {
    return self.remarkName.length ? self.remarkName : NoneNullString(self.nickname);
}

/// 获取职业描述
- (NSString *)displayProfession {
    if (!self.profession.length) return @"";
    if (![self.profession containsString:@"-"]) return self.profession;
    NSArray *tempArr = [self.profession componentsSeparatedByString:@"-"];
    for (NSInteger i = tempArr.count - 1; i >= 0; i--) {
        NSString *profession = tempArr[i];
        if (profession.length && ![profession isEqualToString:@"不限"]) return profession;
    }
    return @"不限";
}

+ (nullable NSDictionary<NSString *, id> *)modelContainerPropertyGenericClass {
    return @{
        @"wealth":[GCUserLevelModel class],
        @"charm":[GCUserLevelModel class],
        
        @"intiLevel" : [GCUserLevelModel class],
        @"loc" : [GCUserLocationModel class],
        @"privacy" : [GCPrivacySetting class],
    };
}


+ (NSArray<NSString *> *)modelPropertyBlacklist {
    return @[@"isUpdateSuccess"];
}

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"userId" : @"id",
        @"muteStatus" : @"mute",
        @"emotionStatus" : @"emotion",
        @"educationType" : @"education",
        @"incomeLevel" : @"income",
        @"housingType" : @"housing",
        @"carType" : @"car",
        @"isPerfectInfo" : @"complete",
        @"houseType" : @"house",
    };
}

/// 是否被封禁
- (BOOL)isBanned {
    return self.status > GCAccountStatusActive;
}

/// 亲密度是否达到发送图片
- (BOOL)intimacyEnableImageMsg {
    return YES;
}

/// 亲密度是否达到发送视频
- (BOOL)intimacyEnableVideoMsg {
    return YES;
}

/// 亲密度是否达到音视频聊天
- (BOOL)intimacyEnableRtcMsg {
    return YES;
}

/// 通过类型获取字符串 性别
- (NSString *)getGenderStr {
    switch (self.gender) {
        case GCGenderTypeUnknown:
            return @"未知";
            break;
        case GCGenderTypeMale:
            return @"男";
            break;
        case GCGenderTypeFemale:
            return @"女";
            break;
        default:
            return @"";
            break;
    }
}


/// 通过类型获取字符串 情感状态
- (NSString *)getEmotionStr {
    
    switch (self.emotionStatus) {
        case GCEmotionStatusNone:
            return @"未知";
            break;
        case GCEmotionStatusSingle:
            return @"单身";
            break;
        case GCEmotionStatusInLove:
            return @"恋爱中";
            break;
        case GCEmotionStatusDivorce:
            return @"离异";
            break;
        case GCEmotionStatusWidowed:
            return @"丧偶";
            break;
        case GCEmotionStatusMarried:
            return @"已婚";
            break;
        case GCEmotionStatusSecret:
            return @"保密";
            break;
        default:
            return @"保密";
            break;
    }
}


/// 通过类型获取字符串 学历
- (NSString *)getEduStr {
    switch (self.educationType) {
        case GCEducationTypeNone:
            return @"无";
            break;
        case GCEducationTypeJunior:
            return @"初中";
            break;
        case GCEducationTypeTechnical:
            return @"中专";
            break;
        case GCEducationTypeHigh:
            return @"高中";
            break;
        case GCEducationTypeCollege:
            return @"大专";
            break;
        case GCEducationTypeUndergraduate:
            return @"本科";
            break;
        case GCEducationTypeDoubleMaster:
            return @"双学士";
            break;
        case GCEducationTypeMaster:
            return @"硕士";
            break;
        case GCEducationTypeDoctor:
            return @"博士";
            break;
        default:
            return @"无";
            break;
    }
}

/// 通过类型获取字符串 收入等级
- (NSString *)getIncomeStr {
    switch (self.incomeLevel) {
        case GCIncomeLevel_None:
            return @"无";
            break;
        case GCIncomeLevel_Five:
            return @"5万以下";
            break;
        case GCIncomeLevel_Ten:
            return @"5万~10万";
            break;
        case GCIncomeLevel_Twenty:
            return @"10万~20万";
            break;
        case GCIncomeLevel_Thirty:
            return @"20万~30万";
            break;
        case GCIncomeLevel_Fifty:
            return @"30万~50万";
            break;
        case GCIncomeLevel_Hundred:
            return @"50万~100万";
            break;
        case GCIncomeLevel_HundredAbove:
            return @"100万以上";
            break;
        default:
            return @"无";
            break;
    }
}

/// 通过类型获取字符串 住房情况
- (NSString *)getHousingStr {
    switch (self.housingType) {
        case GCHousingType_None:
            return @"无";
            break;
        case GCHousingType_SelfMine:
            return @"住自己的房";
            break;
        case GCHousingType_SelfRent:
            return @"租房自住";
            break;
        case GCHousingType_CoRent:
            return @"与人合租";
            break;
        case GCHousingType_Dormitory:
            return @"住宿舍";
            break;
        case GCHousingType_WithParents:
            return @"与父母同住";
            break;
        default:
            return @"无";
            break;
    }
}

/// 通过类型获取字符串 是否购房
- (NSString *)getHouseStr {
    switch (self.houseType) {
        case GCOwnHouseType_NoPurchased:
            return @"暂未购房";
            break;
        case GCOwnHouseType_Purchased:
            return @"已购房";
            break;
        case GCOwnHouseType_Plan:
            return @"计划购房中";
            break;
        default:
            return @"无";
            break;
    }
}

/// 通过类型获取字符串 购车情况
- (NSString *)getCarStr {
    switch (self.carType) {
        case GCPersonCarType_PurchasedLuxury:
            return @"已购车（豪华型）";
            break;
        case GCPersonCarType_PurchasedMiddle:
            return @"已购车（中档）";
            break;
        case GCPersonCarType_PurchasedEconomical:
            return @"已购车（经济型）";
            break;
        case GCPersonCarType_NoPurchased:
            return @"暂未购车";
            break;
        default:
            return @"无";
            break;
    }
}

- (NSString *)avatar
{
    return _avatar.replaceAvatar;
}

#pragma mark -- 获取对应类型的枚举值
/// 通过字符串获取 情感状态
- (GCEmotionStatus)getEmotionTypeWithString:(NSString *)string{
    // 单身
    if ([string isEqualToString:@"单身"]) {
        return GCEmotionStatusSingle;
    }
    // 恋爱中
    if ([string isEqualToString:@"恋爱中"]) {
        return GCEmotionStatusInLove;
    }
    // 离异
    if ([string isEqualToString:@"离异"]) {
        return GCEmotionStatusDivorce;
    }
    // 丧偶
    if ([string isEqualToString:@"丧偶"]) {
        return GCEmotionStatusWidowed;
    }
    // 已婚
    if ([string isEqualToString:@"已婚"]) {
        return GCEmotionStatusMarried;
    }
    // 保密
    if ([string isEqualToString:@"保密"]) {
        return GCEmotionStatusSecret;
    }
    return GCEmotionStatusNone;
}
/// 通过字符串获取 学历
- (GCEducationType)getEduTypeWithString:(NSString *)string{
    // 初中
    if ([string isEqualToString:@"初中"]) {
        return GCEducationTypeJunior;
    }
    // 中专
    if ([string isEqualToString:@"中专"]) {
        return GCEducationTypeTechnical;
    }
    // 高中
    if ([string isEqualToString:@"高中"]) {
        return GCEducationTypeHigh;
    }
    // 大专
    if ([string isEqualToString:@"大专"]) {
        return GCEducationTypeCollege;
    }
    // 本科
    if ([string isEqualToString:@"本科"]) {
        return GCEducationTypeUndergraduate;
    }
    // 双学士
    if ([string isEqualToString:@"双学士"]) {
        return GCEducationTypeDoubleMaster;
    }
    // 硕士
    if ([string isEqualToString:@"硕士"]) {
        return GCEducationTypeMaster;
    }
    // 博士
    if ([string isEqualToString:@"博士"]) {
        return GCEducationTypeDoctor;
    }
    return GCEducationTypeNone;
}
/// 通过字符串获取 年收入
- (GCIncomeLevel)getIncomeTypeWithString:(NSString *)string{
    // 5万以下
    if ([string isEqualToString:@"5万以下"]) {
        return GCIncomeLevel_Five;
    }
    // 5万~10万
    if ([string isEqualToString:@"5万~10万"]) {
        return GCIncomeLevel_Ten;
    }
    // 10万~20万
    if ([string isEqualToString:@"10万~20万"]) {
        return GCIncomeLevel_Twenty;
    }
    // 20万~30万
    if ([string isEqualToString:@"20万~30万"]) {
        return GCIncomeLevel_Thirty;
    }
    // 30万~50万
    if ([string isEqualToString:@"30万~50万"]) {
        return GCIncomeLevel_Fifty;
    }
    // 50万~100万
    if ([string isEqualToString:@"50万~100万"]) {
        return GCIncomeLevel_Hundred;
    }
    // 100万以上
    if ([string isEqualToString:@"100万以上"]) {
        return GCIncomeLevel_HundredAbove;
    }
    return GCIncomeLevel_None;
}
/// 通过字符串获取 住房情况
- (GCHousingType)getHousingTypeWithString:(NSString *)string{
    // 住自己的房
    if ([string isEqualToString:@"住自己的房"]) {
        return GCHousingType_SelfMine;
    }
    // 租房自住
    if ([string isEqualToString:@"租房自住"]) {
        return GCHousingType_SelfRent;
    }
    // 与人合租
    if ([string isEqualToString:@"与人合租"]) {
        return GCHousingType_CoRent;
    }
    // 住宿舍
    if ([string isEqualToString:@"住宿舍"]) {
        return GCHousingType_Dormitory;
    }
    // 与父母同住
    if ([string isEqualToString:@"与父母同住"]) {
        return GCHousingType_WithParents;
    }
    return GCHousingType_None;
}
/// 通过字符串获取 是否购房
- (GCOwnHouseType)getHouseTypeWithString:(NSString *)string{
    // 暂未购房
    if ([string isEqualToString:@"暂未购房"]) {
        return GCOwnHouseType_NoPurchased;
    }
    // 已购房
    if ([string isEqualToString:@"已购房"]) {
        return GCOwnHouseType_Purchased;
    }
    // 计划购房中
    if ([string isEqualToString:@"计划购房中"]) {
        return GCOwnHouseType_Plan;
    }
    return GCOwnHouseType_None;
}
/// 通过字符串获取 购车情况
- (GCPersonCarType)getCarTypeWithString:(NSString *)string{
    
    // 已购车（豪华型）
    if ([string isEqualToString:@"已购车（豪华型）"]) {
        return GCPersonCarType_PurchasedLuxury;
    }
    // 已购车（中档）
    if ([string isEqualToString:@"已购车（中档）"]) {
        return GCPersonCarType_PurchasedMiddle;
    }
    // 已购车（经济型）
    if ([string isEqualToString:@"已购车（经济型）"]) {
        return GCPersonCarType_PurchasedEconomical;
    }
    // 暂未购车
    if ([string isEqualToString:@"暂未购车"]) {
        return GCPersonCarType_NoPurchased;
    }
    return GCPersonCarType_None;
}


- (void)updateUseLevelTime
{
    // 更新updateUserLevelTime
    self.intiLevel.clientUpdateTime = [NSDate timeInterval];
}


@end


@implementation GCPrivacySetting

- (id)archivedWCTValue {

    return [self yy_modelToJSONString];
}

+ (WCTColumnType)columnTypeForWCDB {

    return WCTColumnTypeString;    // 类型为String
}

+ (instancetype)unarchiveWithWCTValue:(WCTValue *)value {

    return value ? [GCPrivacySetting yy_modelWithJSON:value] : nil;
}
@end


// 视频推荐用户
@implementation GCVideoRecUserModel


@end

#pragma mark -- 滚动聊天信息

@implementation GCUserRollChatItem



@end

#pragma mark -- 用户在线信息
@implementation GCUserOnlineItem


- (BOOL)isOnline
{
    if(_onlineInvisibility == 2) return NO;
   // if(_timestamp <= 0) return NO;
    int interval = (int)(_serverTimestamp - _timestamp);
    
    
    return (interval < 60);
}



+ (GCUserOnlineItem *)generateOnlineItem:(int64_t)userId
                                     map:(NSDictionary *)map
                              stimestamp:(int64_t)stimestamp
{
    if(map == nil) return nil;
    if(![map isKindOfClass:[NSDictionary class]]) return nil;
    
    GCUserOnlineItem *item = [GCUserOnlineItem yy_modelWithJSON:map];
    item.userId = userId;
    item.serverTimestamp = stimestamp;
    return item;
    
}

@end
