//
//  GCVipProductModel.h
//  GCMine
//
//  Created by Apple on 2023/4/7.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCVipProductModel_MY7 : NSObject

// vip id
@property (nonatomic, assign)int64_t aId;

// 名称
@property (nonatomic, copy)NSString *name;

// 类型 1:推荐 2:超值优惠
@property (nonatomic, assign)int32_t  type;

// 天数
@property (nonatomic, assign)int32_t days;

// 原价 单位:分
@property (nonatomic, assign)int64_t originPrice;

// 原价 单位:分
@property (nonatomic, assign)int64_t targetPrice;

// 苹果商品ID
@property (nonatomic, copy)NSString* iapId;

//赠送金币
@property (nonatomic, assign)int64_t giveCoin;

// 排序的值
@property (nonatomic, assign)int64_t rank;

@property (nonatomic, assign)int32_t hasSelect;

@property (nonatomic, assign)CGFloat tagWidth;

@property (nonatomic, copy)NSString *tagText;

@end

@interface GCVipProductListModel : NSObject

@end

NS_ASSUME_NONNULL_END
