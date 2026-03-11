//
//  GCLoginOtherPhoneLoginView.h
//  GCLogin
//
//  Created by pst on 2022/1/18.
//
//  其他手机号登录（网易易盾授权失败 或 设备没有手机卡）
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/** 操作类型 */
typedef NS_ENUM(NSUInteger, GCLoginOtherPhoneLoginViewType) {
    GCLoginOtherPhoneLoginViewTypeNone = 0,// 未曾处理过
    GCLoginOtherPhoneLoginViewTypeOtherPhone,// 手机登录
    GCLoginOtherPhoneLoginViewTypeWechat,// 微信登录
    GCLoginOtherPhoneLoginViewTypeQQ,// qq登录
    GCLoginOtherPhoneLoginViewTypeApple,// 苹果登录
    GCLoginOtherPhoneLoginViewTypeAgree,// 同意协议
    GCLoginOtherPhoneLoginViewTypeDisagree,// 同意协议
    GCLoginOtherPhoneLoginViewTypeUserProtocal,// 用户协议
    GCLoginOtherPhoneLoginViewTypePrivacyPolicy,// 隐私政策
};

@interface QX9_GCLoginOtherPhoneLoginView_MY7 : UIView

/** 点击回调 */
@property (nonatomic, copy) void(^didLoginOtherPhoneLoginViewActionHandle)(GCLoginOtherPhoneLoginViewType opType);

// 更新同意按钮选中状态
-(void)setAgreeBtnWithisSelected:(BOOL)isSelected;
@end

NS_ASSUME_NONNULL_END
