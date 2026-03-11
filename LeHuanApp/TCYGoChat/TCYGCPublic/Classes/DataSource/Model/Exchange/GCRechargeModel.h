//
//  GCRechargeModel.h
//  GCMine
//
//  Created by Yufei on 2022/2/8.
//
// 充值数据

#import <Foundation/Foundation.h>
#import "GCDefines_Enum.h"
@class GCRechargeItemModel;

NS_ASSUME_NONNULL_BEGIN

@interface GCRechargeModel : NSObject

// 是否第一次充值
@property (nonatomic, assign)BOOL isFirst;

@property (nonatomic, assign)BOOL isFirstRecharge;

///  金币余额
@property (nonatomic, assign) int64_t coin;
///  金币余额 (new)
@property (nonatomic, assign) int64_t coinBl;
/// 非氪金币余额
@property (nonatomic, assign) int64_t fakeCoinBl;

/// 金币购买列表
@property (nonatomic, strong) NSArray <GCRechargeItemModel *> * products;

@end



/// 充值项
@interface GCRechargeItemModel : NSObject

/// 商品id
@property (nonatomic, assign) int64_t productId;

/// 苹果商品id
@property (nonatomic, copy) NSString * iapProductId;

/// 人民币
@property (nonatomic, assign) int64_t price;

/// 金币
@property (nonatomic, assign) int64_t coin;

/// 赠送金币
@property (nonatomic, assign) int64_t extCoin;

/// 首充额外赠送金币
@property (nonatomic, assign) int64_t firstExtCoin;

/// 首充特惠提示
@property (nonatomic, strong) NSArray <NSString *> * firstExtGive;

/// 对当前账号是否为首充
@property (nonatomic, assign) BOOL isFirst;

///  额外标识(最受欢迎)
@property (nonatomic, copy) NSString * extFlag;

///  购买次数限制
@property (nonatomic, assign) int32_t payLimit;

/// 排序
@property (nonatomic, assign) int32_t rank;

/// 自定义 是否选中
@property (nonatomic, assign) BOOL isSelected;

// 卡片数量
@property (nonatomic ,assign) int32_t cardNum;

// 道具类型
@property (nonatomic ,assign) GCKnapsackPropType cardType;

- (NSString *)getSuccessMsg;


@end

NS_ASSUME_NONNULL_END
