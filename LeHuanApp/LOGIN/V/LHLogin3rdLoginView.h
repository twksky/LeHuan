//
//  LeHuanAppThirdLoginView.h
//  LeHuanApp
//
//  Created by twksky on 2025/1/18.
//
//  第三方登录View
#import <UIKit/UIKit.h>

/** 操作类型 */
typedef NS_ENUM(NSUInteger, GCLoginThirdLoginViewType) {
    GCLoginThirdLoginViewTypeNone = 0,// 未曾处理过
    GCLoginThirdLoginViewTypeApple,//
};

NS_ASSUME_NONNULL_BEGIN
@interface GCLoginThirdLoginBtnModel : NSObject

/* opType */
@property(nonatomic,assign)GCLoginThirdLoginViewType type;
/* 按钮图片 */
@property(nonatomic,strong)NSString *imageString;

@end

@interface LHLogin3rdLoginView : UIView

/** 点击回调 */
@property (nonatomic, copy) void(^didLoginThirdLoginViewActionHandle)(GCLoginThirdLoginViewType opType);
@end

NS_ASSUME_NONNULL_END
