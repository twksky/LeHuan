//
//  GCSignAlertView.h
//  AFBrowser
//
//  Created by Yufei on 2022/1/26.
//
// 财富 魅力等级弹窗

#import <Foundation/Foundation.h>
#import <GCPublic/GCUserDetailModel.h>

typedef enum : NSUInteger {
    GCSignAlertViewTypeRich, //财富
    GCSignAlertViewTypeFavorite, //魅力
} GCSignAlertViewType;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCSignAlertView_MY7 : UIView
/// 显示 魅力 财富的弹窗
/// @param user 用户信息
/// @param type 类型
+ (void)showWithUserInfo:(GCUserDetailModel *)user type:(GCSignAlertViewType)type;


@end

NS_ASSUME_NONNULL_END
