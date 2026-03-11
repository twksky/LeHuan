//
//  GCGiftAlertViewModel.h
//  GCPublic
//
//  Created by HuanZheng on 2022/1/24.
//
// 发送礼物弹窗ViewModel

#import <Foundation/Foundation.h>

typedef NS_ENUM(NSUInteger, GCGiftAlertViewSendType) {
    GCGiftAlertViewSendType_Normal = 0,     ///< 送出
    GCGiftAlertViewSendType_Continue,       ///<继续赠送
    GCGiftAlertViewSendType_Return,         ///<回赠
    GCGiftAlertViewSendType_FollowSend,     ///<我也要送
};

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGiftAlertCountSelectItem_MY7 : NSObject
///个数
@property (nonatomic, assign) NSUInteger count;
///描述
@property (nonatomic, copy) NSString *title;

@end

@interface GCGiftAlertViewModel : NSObject
///图标地址
@property (nonatomic, copy) NSString *iconUrl;
///礼物名称
@property (nonatomic, copy) NSString *giftName;
///金币数
@property (nonatomic, copy, readonly) NSString *coinCount;
///效果
@property (nonatomic, copy, readonly) NSString *effect;
///礼物个数 必填
@property (nonatomic, assign) NSUInteger count;
///礼物单价
@property (nonatomic, assign) NSUInteger uintCoinCount;
///亲密度换算关键数
@property (nonatomic, assign) int32_t intimacyProportion;
///个数选项
@property (nonatomic, copy) NSArray<QX9_GCGiftAlertCountSelectItem_MY7 *> *items;
///是否盲盒
@property (nonatomic, assign) BOOL isBlind;
///盲盒价格
@property (nonatomic, assign) int64_t blindCoin;
///赠送类型
@property (nonatomic, assign) GCGiftAlertViewSendType sendType;


///点击确认回调
@property (nonatomic, copy) void(^didClickEnsureHandler)(void);
///点击关闭回调
@property (nonatomic, copy) void(^closeClickHanlder)(void);


@end

NS_ASSUME_NONNULL_END
