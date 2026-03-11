//
//  GCEditInfoDataTool.h
//  AFBrowser
//
//  Created by pst on 2022/1/28.
//
//  编辑资料数据管理
#import <Foundation/Foundation.h>
#import "QX9_GCEditInfoPickerviewModel_MY7.h"
#import <GCPublic/GCUserInfoModel.h>
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCEditInfoDataTool_MY7 : NSObject

/**
 *  获取编辑资料列表数据
 *  userInfoModel:用户基础资料model
 */
+(NSMutableArray *)getEditInfoListArrWithUserInfoModel:(GCUserInfoModel *)userInfoModel;

/// 是否完善所有资料
+(BOOL)isAllFinishInfoWithUserInfoModel:(GCUserInfoModel *)userInfoModel;

/// 获取身高选择器列表数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getHeigthDataWithUser:(GCUserModel *)userModel;

/// 获取情感状态列表数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getEmotionDataWithUser:(GCUserModel *)userModel;

/// 获取学历列表数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getEducationDataWithUser:(GCUserModel *)userModel;

/// 获取年收入列表数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getIncomeDataWithUser:(GCUserModel *)userModel;

/// 获取体重列表数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getWeightDataWithUser:(GCUserModel *)userModel;

/// 居住情况列表数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getHousingDataWithUser:(GCUserModel *)userModel;

/// 是否购房列表数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getBuyHouseDataWithUser:(GCUserModel *)userModel;

/// 是否购车列表数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getBuyCardDataWithUser:(GCUserModel *)userModel;

/// 职业列表数据
+(QX9_GCEditInfoPickerviewModel_MY7 *)getProfessionDataWithUser:(GCUserModel *)userModel;

@end

NS_ASSUME_NONNULL_END
