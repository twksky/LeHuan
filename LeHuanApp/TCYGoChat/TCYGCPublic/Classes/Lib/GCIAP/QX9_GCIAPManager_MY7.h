//
//  GCIAPManager.h
//  GCPublic
//
//  Created by xqh on 2022/1/22.
//

#import <Foundation/Foundation.h>
#import <StoreKit/StoreKit.h>


@class GCIAPManagerModel;

static NSString *GCIAPGold1 = @"com.mostone.GCGold.1";

typedef NS_ENUM(NSUInteger, GCIAPErrorCode) {
    
    GCIAPErrorCodeCommon = 0,        /**<通用错误>*/
    GCIAPErrorCodeAuthDeny,          /**<授权失败>*/
    GCIAPErrorCodeUserCancel,        /**<用户取消>*/
    GCIAPErrorCodeFailOrderExist,    /**<存在未完成订单>*/
    GCIAPErrorCodeFail,              /**<请求失败>*/
};

typedef NS_ENUM(NSUInteger, GCIAPProductType) {
    GCIAPProductType_Gold, // 金币充值
    GCIAPProductType_Nobility, // vip 或者贵族
};

/**
 验证服务器成功或者失败
 */
typedef void(^GCCheckServiceCallBack)(BOOL isSuccess);

/**
 block

 @param isSuccess 是否支付成功
 @param respModel model
 @param error 错误信息
 */
typedef void(^GCIAPResponseBlock)(BOOL isSuccess,GCIAPManagerModel *respModel,NSError *error,GCCheckServiceCallBack callback);


@protocol QX9_GCIAPManagerDelegate_MY7 <NSObject>

/// 漏单情况重新请求后端
/// @param model model
/// @param callback 服务端验证后 cellback(yes)会调用finishTransaction：
+ (void)paySuccessToCheckFromService:(GCIAPManagerModel *)model checkServiceCallBack:(GCCheckServiceCallBack)callback;

@end


@interface QX9_GCIAPManager_MY7 : NSObject

/** 代理 */
@property (class) Class <QX9_GCIAPManagerDelegate_MY7>      delegate;


+ (instancetype)defaultManager;

+ (void)addTransactionObserver;
+ (void)removeTransactionObserver;



/// 购买商品
/// @param type 商品类型
/// @param orderId 服务端返回订单ID
/// @param productId AppStoreConnect 上配置的商品ID
/// @param block isSuccess：是否成功，respModel：当前订单信息，error：错误信息，callback：服务端验证后yes会调用finishTransaction：否则不调用
- (void)buyWithType:(GCIAPProductType)type orderID:(NSString *)orderId productID:(NSString *)productId respone:(GCIAPResponseBlock)block;


@end


@interface GCIAPManagerModel : NSObject

@property (nonatomic, assign) GCIAPProductType type;
@property (nonatomic, copy) NSString *productId;//当前购买的商品ID
@property (nonatomic, copy) NSString *orderId; //后端给的订单ID，
@property (nonatomic, assign) int64_t userId;///当前订单用户ID

@property (nonatomic, copy) NSString *transactionID;//苹果订单id
@property (nonatomic, copy) NSString *receiptString;//支付成功得到的凭证（用于在自己服务器验证）

@end
