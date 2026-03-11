//
//  GCLoginThirdLoginView.h
//  GCLogin
//
//  Created by pst on 2022/1/18.
//
//  第三方登录View
#import <UIKit/UIKit.h>

/** 操作类型 */
typedef NS_ENUM(NSUInteger, GCLoginThirdLoginViewType) {
    GCLoginThirdLoginViewTypeNone = 0,// 未曾处理过
    GCLoginThirdLoginViewTypeWechat,//
    GCLoginThirdLoginViewTypeQQ,//
    GCLoginThirdLoginViewTypeApple,//
};

NS_ASSUME_NONNULL_BEGIN
@interface TCYGCLoginThirdLoginBtnModel : NSObject

/* opType */
@property(nonatomic,assign)GCLoginThirdLoginViewType type;
/* 按钮图片 */
@property(nonatomic,strong)NSString *imageString;

@end

@interface QX9_GCLoginThirdLoginView_MY7 : UIView

/** 点击回调 */
@property (nonatomic, copy) void(^didLoginThirdLoginViewActionHandle)(GCLoginThirdLoginViewType opType);
@end

NS_ASSUME_NONNULL_END
