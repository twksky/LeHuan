//
//  GCHomeFilterDataTool.h
//  AFBrowser
//
//  Created by pst on 2022/2/10.
//
//  首页过滤数据工具类
#import <Foundation/Foundation.h>
#import <GCPublic/GCHomeFilterModel.h>
#import "QX9_GCHomeFilterPickerviewModel_MY7.h"
#import "QX9_GCHomeFilterItemModel_MY7.h"
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHomeFilterDataTool_MY7 : NSObject
/**
 *  获取数据
 */
/// 获取过滤列表数据
+(NSMutableArray *)getHomeFilterListArrWithFilterModel:(GCHomeFilterModel *)filterModel;

/// 获取性别
+(QX9_GCHomeFilterPickerviewModel_MY7 *)getSexModelWithFilterModel:(GCHomeFilterModel *)filterModel;

/// 认证状态
+(QX9_GCHomeFilterPickerviewModel_MY7 *)getCertifyModelWithFilterModel:(GCHomeFilterModel *)filterModel;
/// 年龄
+(QX9_GCHomeFilterPickerviewModel_MY7 *)getAgeModelWithFilterModel:(GCHomeFilterModel *)filterModel;
/// 学历
+(QX9_GCHomeFilterPickerviewModel_MY7 *)getEducationModelWithFilterModel:(GCHomeFilterModel *)filterModel;

/// 年收入
+(QX9_GCHomeFilterPickerviewModel_MY7 *)getIncomeModelWithFilterModel:(GCHomeFilterModel *)filterModel;

/// 车辆
+(QX9_GCHomeFilterPickerviewModel_MY7 *)getCarModelWithFilterModel:(GCHomeFilterModel *)filterModel;

/// 房产
+(QX9_GCHomeFilterPickerviewModel_MY7 *)getHousingModelWithFilterModel:(GCHomeFilterModel *)filterModel;

/**
 *  更新数据
 *  itemType：cell类型
 *  filterModel：数据
 *  selectString: 选中的字符串
 */
+(GCHomeFilterModel *)updateFilterModelWithItemType:(GCHomeFilterItemType)itemType filterModel:(GCHomeFilterModel *)filterModel selectString:(NSString *)selectString;

/**
 *  重置数据
 *  filterModel：数据
 */
+(GCHomeFilterModel *)resetFilterModelWithFilterModel:(GCHomeFilterModel *)filterModel;
@end

NS_ASSUME_NONNULL_END
