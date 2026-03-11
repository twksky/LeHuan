//
//  GCEditInfoDataTool.m
//  AFBrowser
//
//  Created by pst on 2022/1/28.
//

#import "QX9_GCEditInfoDataTool_MY7.h"
#import "GCPublic.h"


#import <YYModel/YYModel.h>


static NSString const * kEditInfoUnFinish = @"待完善";

@implementation QX9_GCEditInfoDataTool_MY7



+(NSMutableArray *)getEditInfoListArrWithUserInfoModel:(GCUserInfoModel *)userInfoModel{
    NSMutableArray *dataArr = [NSMutableArray new];
    
    // 用户信息
    TAUserModel *userModel = userInfoModel.user;
    NSString *coinOrRMBString = userModel.gender == GCGenderTypeMale ? @"金币" : @"元";
    int64_t rewardRate = userModel.gender == GCGenderTypeMale ? 100 : 1000;
    /**
     *  section1
     */
    NSMutableArray *secOneArr = [NSMutableArray new];
    // 头像
    QX9_GCEditInfoItemModel_MY7 *headerModel = [QX9_GCEditInfoItemModel_MY7 new];
    headerModel.itemType = GCEditInfoItemTypeHeaderImage;
    headerModel.mainTitle = @"头像";
    headerModel.avatar = userModel.avatar;
    if (!userInfoModel.avatar.finished) {
        if (userModel.gender == GCGenderTypeFemale) {
            headerModel.award = [NSString stringWithFormat:@"上传本人头像+%.2lf%@",userInfoModel.avatar.reward/(rewardRate * 1.00),coinOrRMBString];// 现金
        }
        else{
            headerModel.award = [NSString stringWithFormat:@"上传本人头像+%lld%@",userInfoModel.avatar.reward/rewardRate,coinOrRMBString];// 金币
        }
        
    }
    // 审核中
    if (userInfoModel.avatarStatus == GCEditAvatarStatusTypeTypeReview) {
        headerModel.subTitle = @"审核中";
        headerModel.isReview = YES;
    }
    headerModel.isUnFinish = !userInfoModel.avatar.finished;
    [secOneArr addObject:headerModel];
    
   
    // 基本信息
    NSMutableArray *secTwoArr = [NSMutableArray new];
    
    QX9_GCEditInfoItemModel_MY7 *baseInfoOneModel = [QX9_GCEditInfoItemModel_MY7 new];
    baseInfoOneModel.itemType = GCEditInfoItemTypeBaseInfo;
    baseInfoOneModel.isHideLine = YES;
    baseInfoOneModel.isHideArrow = YES;
    baseInfoOneModel.mainTitle = @"基本信息";
    [secTwoArr addObject:baseInfoOneModel];
    

    // 昵称
    QX9_GCEditInfoItemModel_MY7 *nicknameModel = [QX9_GCEditInfoItemModel_MY7 new];
    nicknameModel.itemType = GCEditInfoItemTypeNickname;
    nicknameModel.mainTitle = @"昵称";
    nicknameModel.subTitle = userModel.disPlayName;
    nicknameModel.cornerType = 1;
    [secTwoArr addObject:nicknameModel];
    // 性别
    QX9_GCEditInfoItemModel_MY7 *sexModel = [QX9_GCEditInfoItemModel_MY7 new];
    sexModel.itemType = GCEditInfoItemTypeSex;
    sexModel.mainTitle = @"性别";
    sexModel.subTitle = [userModel getGenderStr];
    sexModel.isHideArrow = YES;
    [secTwoArr addObject:sexModel];
    // 二维码
    /*
    QX9_GCEditInfoItemModel_MY7 *qrcodeModel = [QX9_GCEditInfoItemModel_MY7 new];
    qrcodeModel.itemType = GCEditInfoItemTypeQRCode;
    qrcodeModel.mainTitle = @"二维码名片";
    [secTwoArr addObject:qrcodeModel];*/
    
    // 生日
    QX9_GCEditInfoItemModel_MY7 *birthdayModel = [QX9_GCEditInfoItemModel_MY7 new];
    birthdayModel.itemType = GCEditInfoItemTypeBirthday;
    birthdayModel.mainTitle = @"生日";
    birthdayModel.subTitle = [NSDate stringYMDFromTimeInterval:userModel.birthDay];
    if (userModel.isFemale/*userModel.ut == GCUserTypeMember || userModel.ut == GCUserTypeAnchor*/) {
        birthdayModel.isHideArrow = NO;
    }
    else{
        birthdayModel.isHideArrow = YES;
    }
    [secTwoArr addObject:birthdayModel];
    // 所在地
    BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Location];
    GCSettingModel *model = MWCache.userSetting;
    BOOL needShow = YES;
    if (model.privacy) {
        needShow = !model.privacy.hideDistance;
    }
    NSString *exStr = needShow ? @"" : @"（已隐藏）";
    if (permission && MWCache.province.length > 0 && MWCache.city.length > 0) {
        QX9_GCEditInfoItemModel_MY7 *locationModel = [QX9_GCEditInfoItemModel_MY7 new];
        locationModel.itemType = GCEditInfoItemTypeLocation;
        locationModel.mainTitle = @"所在地";
        NSString *province = [NSString gc_subStringWithFullString:MWCache.province LastString:@"省"];
        NSString *city = [NSString gc_subStringWithFullString:MWCache.city LastString:@"市"];
        // 直辖市
        if ([province isEqualToString:city]) {
            locationModel.subTitle = [NSString stringWithFormat:@"%@%@",city,exStr];
        }
        else{
            locationModel.subTitle = [NSString stringWithFormat:@"%@%@%@",province,city,exStr];
        }
        
        locationModel.isHideArrow = YES;
        locationModel.cornerType = 2;
        [secTwoArr addObject:locationModel];
    }
    else{
        QX9_GCEditInfoItemModel_MY7 *locationModel = [QX9_GCEditInfoItemModel_MY7 new];
        locationModel.itemType = GCEditInfoItemTypeLocation;
        locationModel.mainTitle = @"所在地";
        NSString *province = MWCache.user.loc.province ?: @"";
        NSString *city = MWCache.user.loc.city ?: @"";
        // 直辖市
        if ([province isEqualToString:city]) {
            locationModel.subTitle =  [NSString stringWithFormat:@"%@%@",city,exStr];
        }
        else{
            locationModel.subTitle = [NSString stringWithFormat:@"%@%@%@",province,city,exStr];
        }
        
        locationModel.isHideArrow = YES;
        locationModel.cornerType = 2;
        [secTwoArr addObject:locationModel];
    }
    
   
    

    
    
    NSMutableArray *secThreeArr = [NSMutableArray new];
    
    // 语音签名
    QX9_GCEditInfoItemModel_MY7 *voiceSignModel = [QX9_GCEditInfoItemModel_MY7 new];
    voiceSignModel.itemType = GCEditInfoItemTypeVoiceSign;
    voiceSignModel.mainTitle = @"语音签名";
    // (审核中)
    if (userInfoModel.voiceStatus == GCEditVoiceSignStatusTypeReview) {
        // 审核中;
        voiceSignModel.subTitle = @"审核中";
        voiceSignModel.isReview = YES;
    }
    else{
        // 没有录音数据
        if (userModel.voiceSignature.length <= 0) {
            voiceSignModel.subTitle = userModel.voiceSignature.length ? @"" : @"去录制";
        }
    }
    voiceSignModel.isUnFinish = !userInfoModel.voice.finished;
    voiceSignModel.voiceSignature = userModel.voiceSignature;
    voiceSignModel.voiceLen = userModel.voiceLen;
    voiceSignModel.isHideLine = YES;
    if (!userInfoModel.voice.finished) {
        if (userModel.gender == GCGenderTypeFemale) {
            voiceSignModel.award = [NSString stringWithFormat:@"录制语音签名+%.2lf%@",userInfoModel.voice.reward/(rewardRate * 1.0),coinOrRMBString];
        }
        else{
            voiceSignModel.award = [NSString stringWithFormat:@"录制语音签名+%lld%@",userInfoModel.voice.reward/rewardRate,coinOrRMBString];
        }
    }
    [secThreeArr addObject:voiceSignModel];
    
    
    // addData
    [dataArr addObject:secOneArr];
    [dataArr addObject:secTwoArr];
    [dataArr addObject:secThreeArr];
    
    
    
    // 个性签名
    NSMutableArray *secFourArr = [NSMutableArray new];
    QX9_GCEditInfoItemModel_MY7 *signModel = [QX9_GCEditInfoItemModel_MY7 new];
    signModel.itemType = GCEditInfoItemTypeSign;
    signModel.mainTitle = @"个性签名";
    signModel.isUnFinish = userModel.signature.length ? NO : YES;
    signModel.subTitle = userModel.signature.length ? @"" : kEditInfoUnFinish;
    signModel.desc = userModel.signature.length ? userModel.signature : @"添加个性签名，交友成功率提高2倍";
    [secFourArr addObject:signModel];
    
    [dataArr addObject:secFourArr];
    

    
    NSMutableArray *secFiveArr = [NSMutableArray new];
    // 我的标签
    QX9_GCEditInfoItemModel_MY7 *labelModel = [QX9_GCEditInfoItemModel_MY7 new];
    labelModel.itemType = GCEditInfoItemTypeLabel;
    labelModel.mainTitle = @"我的标签";
    BOOL isLabelValid = NO;
    if (![NSString isJsonString:userModel.label] && userModel.label.length > 0) {
        isLabelValid = YES;
    }
    labelModel.isUnFinish = !isLabelValid;
    labelModel.subTitle = isLabelValid == YES ? @"" : kEditInfoUnFinish;
    labelModel.desc = isLabelValid == YES ? userModel.label : @"我的个性标签";
    labelModel.isHideLine = YES;
    [secFiveArr addObject:labelModel];
    // addData
    [dataArr addObject:secFiveArr];
    
    
    NSMutableArray *secSixArr = [NSMutableArray new];
    // 自我介绍
    QX9_GCEditInfoItemModel_MY7 *introduceModel = [QX9_GCEditInfoItemModel_MY7 new];
    introduceModel.itemType = GCEditInfoItemTypeIntroduce;
    introduceModel.isHideLine = YES;
    introduceModel.mainTitle = @"自我介绍";
    introduceModel.desc = userModel.introduction;
    introduceModel.introduceDefString = @"添加自我介绍可以让更多人了解并关注你哦~";
    if (!userInfoModel.intro.finished) {
        if (userModel.gender == GCGenderTypeFemale) {
            introduceModel.award = [NSString stringWithFormat:@"完善自我介绍+%.2lf%@",userInfoModel.intro.reward/(rewardRate * 1.0),coinOrRMBString];
        }
        else{
            introduceModel.award = [NSString stringWithFormat:@"完善自我介绍+%lld%@",userInfoModel.intro.reward/rewardRate,coinOrRMBString];
        }
        
    }
    // 审核状态
    if (userInfoModel.introStatus == GCEditIntroduceStatusTypeReview) {
        introduceModel.subTitle = @"审核中";
        introduceModel.isReview = YES;
        
    }
    else if (!userInfoModel.intro.finished){
        introduceModel.subTitle = kEditInfoUnFinish;
    }
    introduceModel.isUnFinish = !userInfoModel.intro.finished;
    [secSixArr addObject:introduceModel];
    // addData
    [dataArr addObject:secSixArr];
    
    
    /**
     *  section2
     */
    NSMutableArray *secSevenArr = [NSMutableArray new];
    // 基本资料
    QX9_GCEditInfoItemModel_MY7 *baseInfoModel = [QX9_GCEditInfoItemModel_MY7 new];
    baseInfoModel.itemType = GCEditInfoItemTypeBaseInfo;
    baseInfoModel.isHideLine = YES;
    baseInfoModel.isHideArrow = YES;
    baseInfoModel.mainTitle = @"基本资料";
    if (!userInfoModel.complete.finished) {
        if (userModel.gender == GCGenderTypeFemale) {
            baseInfoModel.award = [NSString stringWithFormat:@"完善资料+%.2lf%@",userInfoModel.complete.reward/(rewardRate * 1.0),coinOrRMBString];
        }
        else{
            baseInfoModel.award = [NSString stringWithFormat:@"完善资料+%lld%@",userInfoModel.complete.reward/rewardRate,coinOrRMBString];
        }
        
    }
    [secSevenArr addObject:baseInfoModel];
    
    
    // 身高
    QX9_GCEditInfoItemModel_MY7 *heightModel = [QX9_GCEditInfoItemModel_MY7 new];
    heightModel.itemType = GCEditInfoItemTypeHeight;
    heightModel.mainTitle = @"身高";
    heightModel.isUnFinish = userModel.height > 0 ? NO : YES;
    heightModel.subTitle = userModel.height > 0 ? [NSString stringWithFormat:@"%dcm",userModel.height] : kEditInfoUnFinish;;
    [secSevenArr addObject:heightModel];
    // 情感状态
    QX9_GCEditInfoItemModel_MY7 *emotionalModel = [QX9_GCEditInfoItemModel_MY7 new];
    emotionalModel.itemType = GCEditInfoItemTypeEmotionalStatus;
    emotionalModel.mainTitle = @"情感状态";
    emotionalModel.isUnFinish = userModel.emotionStatus == GCEmotionStatusNone ? YES : NO;
    emotionalModel.subTitle = userModel.emotionStatus == GCEmotionStatusNone ? kEditInfoUnFinish : [userModel getEmotionStr];
    [secSevenArr addObject:emotionalModel];
    // 学历
    QX9_GCEditInfoItemModel_MY7 *educationModel = [QX9_GCEditInfoItemModel_MY7 new];
    educationModel.itemType = GCEditInfoItemTypeEducation;
    educationModel.mainTitle = @"学历";
    educationModel.isUnFinish = userModel.educationType == GCEducationTypeNone ? YES : NO;
    educationModel.subTitle = userModel.educationType == GCEducationTypeNone ? kEditInfoUnFinish : [userModel getEduStr];
    [secSevenArr addObject:educationModel];
    // 年收入
    QX9_GCEditInfoItemModel_MY7 *incomeModel = [QX9_GCEditInfoItemModel_MY7 new];
    incomeModel.itemType = GCEditInfoItemTypeIncome;
    incomeModel.mainTitle = @"年收入";
    incomeModel.isUnFinish = userModel.incomeLevel == GCIncomeLevel_None ? YES : NO;
    incomeModel.subTitle = userModel.incomeLevel == GCIncomeLevel_None ? kEditInfoUnFinish : [userModel getIncomeStr];
    [secSevenArr addObject:incomeModel];
    
    
    // 职业
    QX9_GCEditInfoItemModel_MY7 *professionModel = [QX9_GCEditInfoItemModel_MY7 new];
    professionModel.itemType = GCEditInfoItemTypeProfession;
    professionModel.mainTitle = @"职业";
    // 规则为：优先取表格中岗位的值，若岗位为不限，则取职业类型的值。
    NSArray *professionArr = [userModel.profession componentsSeparatedByString:@"-"];
    NSString *showProfessionStr = @"";
    NSString *professionStr1 = @"";// 职业类型
    NSString *professionStr2 = @"";// 岗位
    if (professionArr.count > 0) {
        professionStr1 = professionArr[0];
    }
    if (professionArr.count > 1) {
        professionStr2 = professionArr[1];
    }
    if ([professionStr2 isEqualToString:@"不限"]) {
        showProfessionStr = professionStr1;// 取职业类型
    }
    else{
        showProfessionStr = professionStr2;// 取岗位
    }
    professionModel.isUnFinish = showProfessionStr.length ? NO : YES;
    professionModel.subTitle = showProfessionStr.length ? showProfessionStr : kEditInfoUnFinish;
    professionModel.cornerType = 2;
    [secSevenArr addObject:professionModel];
    [dataArr addObject:secSevenArr];
    
    /**
     *  section3
     */
    NSMutableArray *secEightArr = [NSMutableArray new];
    // 更多资料
    QX9_GCEditInfoItemModel_MY7 *moreInfoModel = [QX9_GCEditInfoItemModel_MY7 new];
    moreInfoModel.itemType = GCEditInfoItemTypeMoreInfo;
    moreInfoModel.isHideLine = YES;
    moreInfoModel.isHideArrow = YES;
    moreInfoModel.mainTitle = @"更多资料";
    
    [secEightArr addObject:moreInfoModel];
    // 毕业院校
    QX9_GCEditInfoItemModel_MY7 *schoolModel = [QX9_GCEditInfoItemModel_MY7 new];
    schoolModel.itemType = GCEditInfoItemTypeSchool;
    schoolModel.mainTitle = @"毕业院校";
    schoolModel.isUnFinish = userModel.school.length ? NO : YES;
    schoolModel.subTitle = userModel.school.length ? userModel.school : kEditInfoUnFinish;
    schoolModel.cornerType = 1;
    [secEightArr addObject:schoolModel];
    // 体重
    QX9_GCEditInfoItemModel_MY7 *weightModel = [QX9_GCEditInfoItemModel_MY7 new];
    weightModel.itemType = GCEditInfoItemTypeWeight;
    weightModel.mainTitle = @"体重";
    weightModel.isUnFinish = userModel.weight > 0 ? NO : YES;
    NSString *weightStr =  [NSString stringWithFormat:@"%dkg",userModel.weight];
    if (userModel.weight < 30) {
        weightStr = @"30kg以下";
    }
    if (userModel.weight > 100) {
        weightStr = @"100kg以上";
    }
    weightModel.subTitle = userModel.weight > 0 ? weightStr : kEditInfoUnFinish;
    [secEightArr addObject:weightModel];
    // 家乡
    QX9_GCEditInfoItemModel_MY7 *hometowmModel = [QX9_GCEditInfoItemModel_MY7 new];
    hometowmModel.itemType = GCEditInfoItemTypeHometown;
    hometowmModel.mainTitle = @"家乡";
    NSString *hometownStr = userModel.hometown;
    NSArray *hometownArr = [hometownStr componentsSeparatedByString:@"-"];
    if (hometownArr.count == 2) {
        NSString *hometownProvice = hometownArr[0];
        NSString *hometownCity = hometownArr[1];
        if ([hometownProvice isEqualToString:hometownCity]) {
            hometownStr = hometownCity;
        }
        else{
            hometownStr = [hometownStr stringByReplacingOccurrencesOfString:@"-" withString:@""];
        }
    }
    else{
        hometownStr = [hometownStr stringByReplacingOccurrencesOfString:@"-" withString:@""];
    }
    
    hometowmModel.isUnFinish = hometownStr.length ? NO : YES;
    hometowmModel.subTitle = hometownStr.length ? hometownStr : kEditInfoUnFinish;
    [secEightArr addObject:hometowmModel];
    // 居住情况
    QX9_GCEditInfoItemModel_MY7 *liveModel = [QX9_GCEditInfoItemModel_MY7 new];
    liveModel.itemType = GCEditInfoItemTypeHousingStatus;
    liveModel.mainTitle = @"居住情况";
    liveModel.isUnFinish = userModel.housingType == GCHousingType_None ? YES : NO;
    liveModel.subTitle = userModel.housingType == GCHousingType_None ? kEditInfoUnFinish : [userModel getHousingStr];
    [secEightArr addObject:liveModel];
    // 是否购房
    QX9_GCEditInfoItemModel_MY7 *buyHouseModel = [QX9_GCEditInfoItemModel_MY7 new];
    buyHouseModel.itemType = GCEditInfoItemTypeBuyHouse;
    buyHouseModel.mainTitle = @"是否购房";
    buyHouseModel.isUnFinish = userModel.houseType == GCOwnHouseType_None ? YES : NO;
    buyHouseModel.subTitle = userModel.houseType == GCOwnHouseType_None ? kEditInfoUnFinish : [userModel getHouseStr];
    [secEightArr addObject:buyHouseModel];
    // 是否购车
    QX9_GCEditInfoItemModel_MY7 *buyCarModel = [QX9_GCEditInfoItemModel_MY7 new];
    buyCarModel.itemType = GCEditInfoItemTypeBuyCar;
    buyCarModel.mainTitle = @"是否购车";
    buyCarModel.isHideLine = YES;
    buyCarModel.isUnFinish = userModel.carType == GCPersonCarType_None ? YES : NO;
    buyCarModel.subTitle = userModel.carType == GCPersonCarType_None ? kEditInfoUnFinish : [userModel getCarStr];
    buyCarModel.cornerType = 2;
    
    [secEightArr addObject:buyCarModel];
    // addData
    [dataArr addObject:secEightArr];
    
    
    
    
//    /**
//     *  section5
//     */
//
//    // 手机号
//    NSString *phone = [NSString stringWithFormat:@"%lld",userModel.phone];
//    if (phone.length == 11) {
//        /**
//         *  section6
//         */
//        QX9_GCEditInfoItemModel_MY7 *phoneModel = [QX9_GCEditInfoItemModel_MY7 new];
//        phoneModel.itemType = GCEditInfoItemTypePhone;
//        phoneModel.mainTitle = @"手机号";
//        phoneModel.subTitle = [phone stringByReplacingCharactersInRange:NSMakeRange(3, 4) withString:@"****"];
//        phoneModel.isHideArrow = YES;
//        NSMutableArray *secSixArr = [NSMutableArray new];
//        [secSixArr addObject:phoneModel];
//        // addData
//        [dataArr addObject:secSixArr];
//    }
    
    return dataArr;
}


+(BOOL)isAllFinishInfoWithUserInfoModel:(GCUserInfoModel *)userInfoModel{
    BOOL result = NO;
    if (userInfoModel.complete.finished && userInfoModel.intro.finished && userInfoModel.avatar.finished && userInfoModel.voice.finished) {
        result = YES;
    }
    return result;
}

/// 获取身高选择器数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getHeigthDataWithUser:(TAUserModel *)userModel{
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoPickerviewModel_MY7 new];
    NSMutableArray *dataSourceArr = [NSMutableArray new];
    for (int i = 150; i <= 200; i ++) {
        [dataSourceArr addObject:[NSString stringWithFormat:@"%dcm",i]];
    }
    model.dataSourceArr = dataSourceArr;
    if (userModel.height > 0) {
        model.selectString = [NSString stringWithFormat:@"%dcm",userModel.height];
    }
    return model;
}

/// 获取情感状态数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getEmotionDataWithUser:(TAUserModel *)userModel{
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoPickerviewModel_MY7 new];
    NSMutableArray *dataSourceArr = [NSMutableArray arrayWithArray:@[@"单身",@"恋爱中",@"离异",@"丧偶",@"已婚",@"保密"]];
    model.dataSourceArr = dataSourceArr;
    NSString *selectString = [userModel getEmotionStr];
    if ([dataSourceArr containsObject:selectString]) {
        model.selectString = selectString;
    }
    return model;
}
/// 获取学历数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getEducationDataWithUser:(TAUserModel *)userModel{
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoPickerviewModel_MY7 new];
    NSMutableArray *dataSourceArr = [NSMutableArray arrayWithArray:@[@"初中",@"中专",@"高中",@"大专",@"本科",@"双学士",@"硕士",@"博士"]];
    model.dataSourceArr = dataSourceArr;
    NSString *selectString = [userModel getEduStr];
    if ([dataSourceArr containsObject:selectString]) {
        model.selectString = selectString;
    }
    return model;
}

/// 获取年收入数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getIncomeDataWithUser:(TAUserModel *)userModel{
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoPickerviewModel_MY7 new];
    NSMutableArray *dataSourceArr = [NSMutableArray arrayWithArray:@[@"5万以下",@"5万~10万",@"10万~20万",@"20万~30万",@"30万~50万",@"50万~100万",@"100万以上"]];
    model.dataSourceArr = dataSourceArr;
    NSString *selectString = [userModel getIncomeStr];
    if ([dataSourceArr containsObject:selectString]) {
        model.selectString = selectString;
    }
    
    return model;
}
/// 获取体重列表数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getWeightDataWithUser:(TAUserModel *)userModel{
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoPickerviewModel_MY7 new];
    NSMutableArray *dataSourceArr = [NSMutableArray new];
    
    for (int i = 29; i <= 101; i ++) {
        NSString *tempStr = [NSString stringWithFormat:@"%dkg",i];
        if (i == 29) {
            tempStr = @"30kg以下";
        }
        else if (i == 101){
            tempStr = @"100kg以上";
        }
        [dataSourceArr addObject:tempStr];
    }
    model.dataSourceArr = dataSourceArr;
    NSString *selectString = [NSString stringWithFormat:@"%dkg",userModel.weight];
    if (userModel.weight < 30) {
        selectString = @"30kg以下";
    }
    else if (userModel.weight > 100){
        selectString = @"100kg以上";
    }
    
    model.selectString = selectString;
    return model;
}
/// 居住情况列表数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getHousingDataWithUser:(TAUserModel *)userModel{
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoPickerviewModel_MY7 new];
    NSMutableArray *dataSourceArr = [NSMutableArray arrayWithArray:@[@"住自己的房",@"租房自住",@"与人合租",@"住宿舍",@"与父母同住"]];
    model.dataSourceArr = dataSourceArr;
    NSString *selectString = [userModel getHousingStr];
    if ([dataSourceArr containsObject:selectString]) {
        model.selectString = selectString;
    }
    return model;
}
/// 是否购房列表数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getBuyHouseDataWithUser:(TAUserModel *)userModel{
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoPickerviewModel_MY7 new];
    NSMutableArray *dataSourceArr = [NSMutableArray arrayWithArray:@[@"已购房",@"暂未购房",@"计划购房中"]];
    model.dataSourceArr = dataSourceArr;
    NSString *selectString = [userModel getHouseStr];
    if ([dataSourceArr containsObject:selectString]) {
        model.selectString = selectString;
    }
    return model;
}

/// 是否购车列表数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getBuyCardDataWithUser:(TAUserModel *)userModel{
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoPickerviewModel_MY7 new];
    NSMutableArray *dataSourceArr = [NSMutableArray arrayWithArray:@[@"已购车（豪华型）",@"已购车（中档）",@"已购车（经济型）",@"暂未购车"]];
    model.dataSourceArr = dataSourceArr;
    NSString *selectString = [userModel getCarStr];
    if ([dataSourceArr containsObject:selectString]) {
        model.selectString = selectString;
    }
    return model;
}
/// 职业列表数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getProfessionDataWithUser:(TAUserModel *)userModel{
    QX9_GCEditInfoPickerviewModel_MY7 *model = [QX9_GCEditInfoPickerviewModel_MY7 new];
    
    NSArray *resultArr = [NSArray new];
    NSBundle *bundle = nil; //[NSBundle mainBundle]
    NSString *path = [bundle pathForResource:@"profession_all" ofType:@"json"]; //两级
    NSURL *url=[NSURL fileURLWithPath:path];
    NSData *data = [[NSData alloc] initWithContentsOfURL:url];
    if (data) {
        resultArr = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingAllowFragments error:nil];
    }
    // 数据源
    NSMutableArray *dataSourceArr = [NSMutableArray arrayWithArray:resultArr];
    model.dataSourceArr = dataSourceArr;
    // 选中的数据
    model.selectString = userModel.profession;// 例如：不限-不限
    return model;
}
@end
