//
//  GCHomeFilterModel.h
//  AFBrowser
//
//  Created by pst on 2022/2/10.
//

#import <Foundation/Foundation.h>
#import "TAUserModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface GCHomeFilterModel : NSObject
/** 性别 */
@property(nonatomic, assign) GCGenderType   gender;
/** 真人认证 (0:全部，1:真人认证) */
@property (nonatomic, assign) int32_t       realAuth;
/** 最小年龄 */
@property (nonatomic, assign) int32_t       minAge;
/** 最大年龄 */
@property (nonatomic, assign) int32_t       maxAge;
/** 省份 */
@property(nonatomic, copy) NSString         *province;
/** 城市 */
@property(nonatomic, copy) NSString         *city;
//附件的人才使用经纬度
/** 纬度 */
@property (nonatomic, assign) CGFloat       latitude;
/** 经度 */
@property (nonatomic, assign) CGFloat       longitude;
/** 学历 */
@property (nonatomic, assign) GCEducationType     education;
/** 年收入 */
@property (nonatomic, assign) GCIncomeLevel       income;
/** 购房情况 */
@property (nonatomic, assign) GCOwnHouseType      house;
/** 购车情况 */
@property (nonatomic, assign) GCPersonCarType     car;
/** 家乡省份 */
@property(nonatomic, copy) NSString         *hometownProvince;
/** 家乡城市 */
@property(nonatomic, copy) NSString         *hometownCity;

/** 身高范围 */
@property (nonatomic, assign) int32_t       minHeight;
/** 身高范围 */
@property (nonatomic, assign) int32_t       maxHeight;

/** 体重范围 */
@property (nonatomic, assign) int32_t       minWeight;
/** 体重范围 */
@property (nonatomic, assign) int32_t       maxWeight;
@end

NS_ASSUME_NONNULL_END
