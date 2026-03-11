//
//  QX9_GCFirstChargeAlertView_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/6/26.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// 充值页面隐藏类型
typedef NS_ENUM(NSUInteger, GCFirstReChargeHideType) {
    GCFirstReChargeHideTypeByClickOutSide,     /// 点击外面
    GCFirstReChargeHideTypeByPaySuceess,      /// 支付成功
    GCFirstReChargeHideTypeByOpenVip, /// 打开Vip页面
    
};


@class GCRechargeModel;

@interface QX9_GCFirstChargeAlertView_MY7 : UIView

- (void)reloadAlertView:( GCRechargeModel *_Nullable)model;

// 如果在外面传入，表示自己实现vip跳转
@property (nonatomic, copy) void(^openVipHandler)(void);


@property (nonatomic, copy) void(^hideBlock)(GCFirstReChargeHideType type);



@end

NS_ASSUME_NONNULL_END
