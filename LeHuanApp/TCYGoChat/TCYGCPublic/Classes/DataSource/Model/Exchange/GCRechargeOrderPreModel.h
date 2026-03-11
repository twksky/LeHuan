//
//  GCRechargeOrderPreModel.h
//  GCMine
//
//  Created by Yufei on 2022/2/8.
//
// 充值预下单模型

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>

@class GCRCWechatResult;

NS_ASSUME_NONNULL_BEGIN

@interface GCRechargeOrderPreModel : NSObject

///  购买方式
@property (nonatomic, assign) GCRechargeMethodType method;

/// wx购买参数
@property (nonatomic, strong) GCRCWechatResult * wechatParam;

/// 支付宝购买api所需参数
@property (nonatomic, copy) NSString * alipayResult;

/// iap购买需要的订单号
@property (nonatomic, copy) NSString * orderNo;

/// 支付成功提示
@property (nonatomic, copy) NSString *successTip;


@end


/// 微信所需要的购买参数
@interface GCRCWechatResult : NSObject

@property (nonatomic, copy) NSString * appID;
@property (nonatomic, copy) NSString * nonce;
@property (nonatomic, copy) NSString * outTradeNO;
@property (nonatomic, copy) NSString * package;

@property (nonatomic, copy) NSString * partnerID;
@property (nonatomic, copy) NSString * prepayID;
@property (nonatomic, copy) NSString * sign;

@property (nonatomic, copy) NSString * timestamp;


@end

NS_ASSUME_NONNULL_END
