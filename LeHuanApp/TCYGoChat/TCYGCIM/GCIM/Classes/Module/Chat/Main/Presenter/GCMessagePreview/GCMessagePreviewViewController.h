//
//  GCMessagePreviewViewController.h
//  GCIM
//
//  Created on 2024.
//
//  消息预览界面 - 点击屏幕可查看，5s后销毁

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class GCMessage;
@class ScreenShieldView; // 前向声明 RyukieSwifty 的 ScreenShieldView

@interface GCMessagePreviewViewController : UIViewController

@property (nonatomic, strong) GCMessage *model;


@end

NS_ASSUME_NONNULL_END

