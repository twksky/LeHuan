//
//  QX9_GCPayAlertView_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/12/20.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
typedef void(^PayResultHandler)(NSInteger payWay);


@interface QX9_GCPayAlertView_MY7 : UIView

+ (void)showPayView:(PayResultHandler)payHandler;

@end

NS_ASSUME_NONNULL_END
