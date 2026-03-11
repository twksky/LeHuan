//
//  GCHomeFilterDataTool.m
//  AFBrowser
//
//  Created by pst on 2022/2/10.
//

#import "QX9_GCHomeFilterDataTool_MY7.h"
#import <GCPublic/QX9_GCPermission_MY7.h>
#import <GCPublic/GCDataSource.h>

@implementation QX9_GCHomeFilterDataTool_MY7
/// 获取过滤列表数据
+(NSMutableArray *)getHomeFilterListArrWithFilterModel:(GCHomeFilterModel *)filterModel{
    NSMutableArray *dataArr = [NSMutableArray new];
    // 性别 要求注释
//    GCHomeFilterItemModel *sexModel = [GCHomeFilterItemModel new];
//    sexModel.mainTitle = @"性别";
//    sexModel.subTitle = filterModel.gender == GCGenderTypeMale ? @"男" : @"女";
//    sexModel.itemType = GCHomeFilterItemTypeSex;
//    [dataArr addObject:sexModel];
    // 认证状态
    QX9_GCHomeFilterItemModel_MY7 *certifyModel = [QX9_GCHomeFilterItemModel_MY7 new];
    certifyModel.mainTitle = @"认证状态";
    certifyModel.subTitle = filterModel.realAuth == 0 ? @"全部" : @"真人认证";
    certifyModel.itemType = GCHomeFilterItemTypeCertify;
    //[dataArr addObject:certifyModel];
    // 所在地
    QX9_GCHomeFilterItemModel_MY7 *locationModel = [QX9_GCHomeFilterItemModel_MY7 new];
    locationModel.mainTitle = @"所在地";
    locationModel.subTitle = [self getLocationWithFilterModel:filterModel];
    locationModel.itemType = GCHomeFilterItemTypeLocation;
    //[dataArr addObject:locationModel];
    // 年龄
    QX9_GCHomeFilterItemModel_MY7 *ageModel = [QX9_GCHomeFilterItemModel_MY7 new];
    ageModel.mainTitle = @"年龄";
    ageModel.subTitle = [self getAgeWithFilterModel:filterModel];
    ageModel.itemType = GCHomeFilterItemTypeAge;
    [dataArr addObject:ageModel];
    // 身高
    QX9_GCHomeFilterItemModel_MY7 *heightModel = [QX9_GCHomeFilterItemModel_MY7 new];
    heightModel.mainTitle = @"身高";
    heightModel.subTitle = [self getHeightWithFilterModel:filterModel];
    heightModel.itemType = GCHomeFilterItemTypeHeight;
    [dataArr addObject:heightModel];
    // 学历
    QX9_GCHomeFilterItemModel_MY7 *eduModel = [QX9_GCHomeFilterItemModel_MY7 new];
    eduModel.mainTitle = @"学历";
    eduModel.subTitle = [self getEducationWithType:filterModel.education];
    eduModel.itemType = GCHomeFilterItemTypeEducation;
   // [dataArr addObject:eduModel];
    // 年收入
    QX9_GCHomeFilterItemModel_MY7 *incomeModel = [QX9_GCHomeFilterItemModel_MY7 new];
    incomeModel.mainTitle = @"年收入";
    incomeModel.subTitle = [self getIncomeWithType:filterModel.income];
    incomeModel.itemType = GCHomeFilterItemTypeIncome;
   // [dataArr addObject:incomeModel];
   
   
    // 家乡
    QX9_GCHomeFilterItemModel_MY7 *hometownModel = [QX9_GCHomeFilterItemModel_MY7 new];
    hometownModel.mainTitle = @"家乡";
    hometownModel.subTitle = [self getHometownWithFilterModel:filterModel];
    hometownModel.itemType = GCHomeFilterItemTypeHometown;
    if([MWCache.user isFemale]){
        [dataArr addObject:hometownModel];
    }
    
    // 车辆
    QX9_GCHomeFilterItemModel_MY7 *carModel = [QX9_GCHomeFilterItemModel_MY7 new];
    carModel.mainTitle = @"车辆";
    carModel.subTitle = [self getCarWithType:filterModel.car];
    carModel.itemType = GCHomeFilterItemTypeCar;
   // [dataArr addObject:carModel];
    // 房产
    QX9_GCHomeFilterItemModel_MY7 *housingModel = [QX9_GCHomeFilterItemModel_MY7 new];
    housingModel.mainTitle = @"房产";
    housingModel.subTitle = [self getHousingWithType:filterModel.house];
    housingModel.itemType = GCHomeFilterItemTypeHousing;
   // [dataArr addObject:housingModel];
    
    return dataArr;
    
}
/// 获取性别
+(QX9_GCHomeFilterPickerviewModel_MY7 *)getSexModelWithFilterModel:(GCHomeFilterModel *)filterModel{
    QX9_GCHomeFilterPickerviewModel_MY7 *model = [QX9_GCHomeFilterPickerviewModel_MY7 new];
    NSMutableArray *dataSourceArr = [NSMutableArray arrayWithArray:@[@"男",@"女"]];
    model.dataSourceArr = dataSourceArr;
    model.selectString = filterModel.gender == GCGenderTypeMale ? @"男" : @"女";
    return model;
}

/// 真人认证
+(QX9_GCHomeFilterPickerviewModel_MY7 *)getCertifyModelWithFilterModel:(GCHomeFilterModel *)filterModel{
    QX9_GCHomeFilterPickerviewModel_MY7 *model = [QX9_GCHomeFilterPickerviewModel_MY7 new];
    NSMutableArray *dataSourceArr = [NSMutableArray arrayWithArray:@[@"全部",@"真人认证"]];
    model.dataSourceArr = dataSourceArr;
    model.selectString = filterModel.realAuth == 0 ? @"全部" : @"真人认证";
    return model;
}

/// 学历
+(QX9_GCHomeFilterPickerviewModel_MY7 *)getEducationModelWithFilterModel:(GCHomeFilterModel *)filterModel{
    QX9_GCHomeFilterPickerviewModel_MY7 *model = [QX9_GCHomeFilterPickerviewModel_MY7 new];
    NSMutableArray *dataSourceArr = [NSMutableArray arrayWithArray:@[@"不限",@"初中及以上",@"中专及以上",@"高中及以上",@"大专及以上",@"本科及以上",@"双学士及以上",@"硕士及以上",@"博士",]];
    model.dataSourceArr = dataSourceArr;
    model.selectString = [self getEducationWithType:filterModel.education];
    return model;
}

/// 年收入
+(QX9_GCHomeFilterPickerviewModel_MY7 *)getIncomeModelWithFilterModel:(GCHomeFilterModel *)filterModel{
    QX9_GCHomeFilterPickerviewModel_MY7 *model = [QX9_GCHomeFilterPickerviewModel_MY7 new];
    NSMutableArray *dataSourceArr = [NSMutableArray arrayWithArray:@[@"不限",@"5万以上",@"10万以上",@"20万以上",@"30万以上",@"50万以上",@"100万以上",]];
    model.dataSourceArr = dataSourceArr;
    model.selectString = [self getIncomeWithType:filterModel.income];
    return model;
}

/// 车辆
+(QX9_GCHomeFilterPickerviewModel_MY7 *)getCarModelWithFilterModel:(GCHomeFilterModel *)filterModel{
    QX9_GCHomeFilterPickerviewModel_MY7 *model = [QX9_GCHomeFilterPickerviewModel_MY7 new];
    NSMutableArray *dataSourceArr = [NSMutableArray arrayWithArray:@[@"不限",@"已购车"]];
    model.dataSourceArr = dataSourceArr;
    model.selectString = [self getCarWithType:filterModel.car];
    return model;
}
/// 房产
+(QX9_GCHomeFilterPickerviewModel_MY7 *)getHousingModelWithFilterModel:(GCHomeFilterModel *)filterModel{
    QX9_GCHomeFilterPickerviewModel_MY7 *model = [QX9_GCHomeFilterPickerviewModel_MY7 new];
    NSMutableArray *dataSourceArr = [NSMutableArray arrayWithArray:@[@"不限",@"已购房"]];
    model.dataSourceArr = dataSourceArr;
    model.selectString = [self getHousingWithType:filterModel.house];
    return model;
}


/**
 *  更新数据
 *  itemType：cell类型
 *  filterModel：数据
 *  selectString: 选中的字符串
 */
+(GCHomeFilterModel *)updateFilterModelWithItemType:(GCHomeFilterItemType)itemType filterModel:(GCHomeFilterModel *)filterModel selectString:(NSString *)selectString{
    switch (itemType) {
            // 性别
        case GCHomeFilterItemTypeSex:
        {
            filterModel.gender = [selectString isEqualToString:@"男"] ? GCGenderTypeMale : GCGenderTypeFemale;
            return filterModel;
        }
            break;
            // 认证状态
        case GCHomeFilterItemTypeCertify:
        {
            filterModel.realAuth = [selectString isEqualToString:@"全部"] ? 0 : 1;
            return filterModel;
        }
            break;
            // 所在地
        case GCHomeFilterItemTypeLocation:
        {
            return filterModel;
        }
            break;
            // 年龄
        case GCHomeFilterItemTypeAge:
        {
            
            return filterModel;
        }
            break;
            // 身高
        case GCHomeFilterItemTypeHeight:
        {
            return filterModel;
        }
            break;
            // 学历
        case GCHomeFilterItemTypeEducation:
        {
            if ([selectString isEqualToString:@"不限"]) {
                filterModel.education = GCEducationTypeNone;
            }
            else if ([selectString isEqualToString:@"初中及以上"]){
                filterModel.education = GCEducationTypeJunior;
            }
            else if ([selectString isEqualToString:@"中专及以上"]){
                filterModel.education = GCEducationTypeTechnical;
            }
            else if ([selectString isEqualToString:@"高中及以上"]){
                filterModel.education = GCEducationTypeHigh;
            }
            else if ([selectString isEqualToString:@"大专及以上"]){
                filterModel.education = GCEducationTypeCollege;
            }
            else if ([selectString isEqualToString:@"本科及以上"]){
                filterModel.education = GCEducationTypeUndergraduate;
            }
            else if ([selectString isEqualToString:@"双学士及以上"]){
                filterModel.education = GCEducationTypeDoubleMaster;
            }
            else if ([selectString isEqualToString:@"硕士及以上"]){
                filterModel.education = GCEducationTypeMaster;
            }
            else if ([selectString isEqualToString:@"博士"]){
                filterModel.education = GCEducationTypeDoctor;
            }
            return filterModel;
        }
            break;
            // 年收入
        case GCHomeFilterItemTypeIncome:
        {
            if ([selectString isEqualToString:@"不限"]) {
                filterModel.income = GCIncomeLevel_None;
            }
            else if ([selectString isEqualToString:@"5万以上"]){
                filterModel.income = GCIncomeLevel_Five;
            }
            else if ([selectString isEqualToString:@"10万以上"]){
                filterModel.income = GCIncomeLevel_Ten;
            }
            else if ([selectString isEqualToString:@"20万以上"]){
                filterModel.income = GCIncomeLevel_Twenty;
            }
            else if ([selectString isEqualToString:@"30万以上"]){
                filterModel.income = GCIncomeLevel_Thirty;
            }
            else if ([selectString isEqualToString:@"50万以上"]){
                filterModel.income = GCIncomeLevel_Fifty;
            }
            else if ([selectString isEqualToString:@"100万以上"]){
                filterModel.income = GCIncomeLevel_Hundred;
            }
            
            return filterModel;
        }
            break;
            // 家乡
        case GCHomeFilterItemTypeHometown:
        {
            return filterModel;
        }
            break;
            // 车辆
        case GCHomeFilterItemTypeCar:
        {
            if ([selectString isEqualToString:@"不限"]) {
                filterModel.car = GCPersonCarType_None;
            }
            else if ([selectString isEqualToString:@"已购车"]){
                filterModel.car = GCPersonCarType_PurchasedLuxury;
            }
            return filterModel;
        }
            break;
            // 房产
        case GCHomeFilterItemTypeHousing:
        {
            if ([selectString isEqualToString:@"不限"]) {
                filterModel.house = GCOwnHouseType_None;
            }
            else if ([selectString isEqualToString:@"已购房"]){
                filterModel.house = GCOwnHouseType_Purchased;
            }
            return filterModel;
        }
            break;
        default:
        {
            return filterModel;
        }
            break;
    }
    return filterModel;
}

#pragma mark -- 通过枚举获取字符串
// 获取学历
+(NSString *)getEducationWithType:(GCEducationType)type{
    NSString *result = @"不限";
    switch (type) {
        case GCEducationTypeNone:
        {
            result = @"不限";
        }
            break;
        case GCEducationTypeJunior:
        {
            result = @"初中及以上";
        }
            break;
        case GCEducationTypeTechnical:
        {
            result = @"中专及以上";
        }
            break;
        case GCEducationTypeHigh:
        {
            result = @"高中及以上";
        }
            break;
        case GCEducationTypeCollege:
        {
            result = @"大专及以上";
        }
            break;
        case GCEducationTypeUndergraduate:
        {
            result = @"本科及以上";
        }
            break;
        case GCEducationTypeDoubleMaster:
        {
            result = @"双学士及以上";
        }
            break;
        case GCEducationTypeMaster:
        {
            result = @"硕士及以上";
        }
            break;
        case GCEducationTypeDoctor:
        {
            result = @"博士";
        }
            break;
        default:
        {
            result = @"不限";
        }
            break;
    }
    return result;
}
// 获取年收入
+(NSString *)getIncomeWithType:(GCIncomeLevel)type{
    NSString *result = @"不限";
    switch (type) {

        case GCIncomeLevel_Five:
        {
            result = @"5万以上";
        }
            break;
        case GCIncomeLevel_Ten:
        {
            result = @"10万以上";
        }
            break;
        case GCIncomeLevel_Twenty:
        {
            result = @"20万以上";
        }
            break;
        case GCIncomeLevel_Thirty:
        {
            result = @"30万以上";
        }
            break;
        case GCIncomeLevel_Fifty:
        {
            result = @"50万以上";
        }
            break;
        case GCIncomeLevel_Hundred:
        {
            result = @"100万以上";
        }
            break;
        default:
        {
            result = @"不限";
        }
            break;
    }
    return result;
}
// 获取车辆
+(NSString *)getCarWithType:(GCPersonCarType)type{
    NSString *result = @"不限";
    switch (type) {
        case GCPersonCarType_None:
        case GCPersonCarType_NoPurchased:
        {
            result = @"不限";
        }
            break;
        case GCPersonCarType_PurchasedLuxury:
        case GCPersonCarType_PurchasedMiddle:
        case GCPersonCarType_PurchasedEconomical:
        {
            result = @"已购车";
        }
            break;
        default:
        {
            result = @"不限";
        }
            break;
    }
    
    return result;
}
// 获取房产
+(NSString *)getHousingWithType:(GCOwnHouseType)type{
    NSString *result = @"不限";
    switch (type) {
        case GCOwnHouseType_Purchased:
        {
            result = @"已购房";
        }
            break;
        case GCOwnHouseType_None:
        case GCOwnHouseType_NoPurchased:
        case GCOwnHouseType_Plan:
        {
            result = @"不限";
        }
            break;
        default:
        {
            result = @"不限";
        }
            break;
    }
    return result;
}
// 获取年龄
+(NSString *)getAgeWithFilterModel:(GCHomeFilterModel *)filterModel{
    NSString *result = @"不限";
    
    if (filterModel.minAge == 0 && filterModel.maxAge == 0) {
//        result = @"18岁-36岁";
        result = @"不限";
    }
//    else if ((filterModel.minAge == 18 && filterModel.maxAge == 80)){
//        result = @"不限";
//    }
    else{
        if (filterModel.minAge == filterModel.maxAge) {
            result = [NSString stringWithFormat:@"%d岁",filterModel.minAge];
        }
        else{
            result = [NSString stringWithFormat:@"%d岁-%d岁",filterModel.minAge,filterModel.maxAge];
        }
    }
    return result;
}
// 获取身高
+(NSString *)getHeightWithFilterModel:(GCHomeFilterModel *)filterModel{
    NSString *result = @"不限";
    
    if ((filterModel.minHeight == 0 && filterModel.maxHeight == 0) ||(filterModel.minHeight == 150 && filterModel.maxHeight == 200)) {
        result = @"不限";
    }
    else{
        if (filterModel.minHeight == filterModel.maxHeight) {
            result = [NSString stringWithFormat:@"%dcm",filterModel.minHeight];
        }
        else{
            result = [NSString stringWithFormat:@"%dcm-%dcm",filterModel.minHeight,filterModel.maxHeight];
        }
    }
    return result;
}
// 获取家乡
+(NSString *)getHometownWithFilterModel:(GCHomeFilterModel *)filterModel{
    NSString *result = @"不限";
    
    if ([filterModel.hometownCity isEqualToString:@"不限"] || filterModel.hometownCity.length <= 0) {
        if ([filterModel.hometownProvince isEqualToString:@"不限"] || filterModel.hometownProvince.length <= 0) {
            result = @"不限";
        }
        else{
            result = filterModel.hometownProvince;
        }
    }
    else{
        
        result = filterModel.hometownCity;
    }
    
    return result;
}
// 获取所在地（规则：优先取接口数据，在取定位数据，在拿用户loc字段）
//（规则：优先取接口数据，否则不限，V1.0.2需求）
+(NSString *)getLocationWithFilterModel:(GCHomeFilterModel *)filterModel{
    /*
    NSString *result = @"";
    BOOL permission = [GCPermission authorizedWithType:GCPermissionType_Location];
    // 没有城市
    if ([filterModel.city isEqualToString:@"不限"] || filterModel.city.length <= 0) {
        // 取省份
        if ([filterModel.province isEqualToString:@"不限"] || filterModel.province.length <= 0) {
            // 有开启定位
            if (permission && (MWCache.city.length || MWCache.province.length)) {
                
                if (MWCache.city.length) {
                    result = [NSString gc_subStringWithFullString:MWCache.city LastString:@"市"];
                }
                else{
                    result = [NSString gc_subStringWithFullString:MWCache.province LastString:@"省"];
                }
            }
            // 取user中的定位
            else{
                if (MWCache.user.loc.city.length) {
                    result = MWCache.user.loc.city;
                }
                else{
                    result = MWCache.user.loc.province;
                }
            }
        }
        else{
            result = filterModel.province;
        }
    }
    else{
        
        result = filterModel.city;
    }
     */
    
    NSString *result = @"不限";
    if (filterModel.city.length > 0) {
        result = [NSString gc_subStringWithFullString:filterModel.city LastString:@"市"];;
    }
    else if (filterModel.province.length > 0){
        result = [NSString gc_subStringWithFullString:filterModel.province LastString:@"省"];;
    }
    
    return result;
}
/**
 *  重置数据
 *  filterModel：数据
 */
+(GCHomeFilterModel *)resetFilterModelWithFilterModel:(GCHomeFilterModel *)filterModel{
    GCHomeFilterModel *resultModel = filterModel;
    // 性别
    GCUserModel *userModel = MWCache.user;
    if ([[userModel getGenderStr] isEqualToString:@"男"]) {
        resultModel.gender = GCGenderTypeFemale;
    }
    else{
        resultModel.gender = GCGenderTypeMale;
    }
    // 认证状态
    resultModel.realAuth = 1;
    // 所在地
    resultModel.province = @"";
    resultModel.city = @"";
    // 年龄
    resultModel.minAge = 0;
    resultModel.maxAge = 0;
    // 身高
    resultModel.minHeight = 0;
    resultModel.maxHeight = 0;
    // 学历
    resultModel.education = GCEducationTypeNone;
    // 年收入
    resultModel.income = GCIncomeLevel_None;
    // 家乡
    resultModel.hometownProvince = @"";
    resultModel.hometownCity = @"";
    // 车辆
    resultModel.car = GCPersonCarType_None;
    // 房产
    resultModel.house = GCOwnHouseType_None;
    return resultModel;
}
@end
