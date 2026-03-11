//
//  GCHomeFilterItemModel.h
//  AFBrowser
//
//  Created by pst on 2022/2/10.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/** 操作类型 */
typedef NS_ENUM(NSUInteger, GCHomeFilterItemType) {
    GCHomeFilterItemTypeNone = 0,// 未曾处理过
    GCHomeFilterItemTypeSex,// 性别
    GCHomeFilterItemTypeCertify,// 认证状态
    GCHomeFilterItemTypeLocation,// 所在地
    GCHomeFilterItemTypeAge,// 年龄
    GCHomeFilterItemTypeHeight,// 身高
    GCHomeFilterItemTypeEducation,// 学历
    GCHomeFilterItemTypeIncome,// 年收入
    GCHomeFilterItemTypeHometown,// 家乡
    GCHomeFilterItemTypeCar,// 车辆
    GCHomeFilterItemTypeHousing,// 房产
};

@interface QX9_GCHomeFilterItemModel_MY7 : NSObject
/** 数据类型 */
@property (nonatomic, assign) GCHomeFilterItemType itemType;
/** 主标题 */
@property (nonatomic, strong) NSString *mainTitle;
/** 副标题 */
@property (nonatomic, strong) NSString *subTitle;
@end

NS_ASSUME_NONNULL_END
