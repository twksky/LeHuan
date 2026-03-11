//
//  QX9_GCWeChatIntimacyAlertView_MY7.h
//  AFBrowser
//
//  Created by Apple on 2024/4/19.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCWeChatIntimacyAlertView_MY7 : UIView
@property (nonatomic, copy) void(^closeHandler)(void);

+ (void)showWeChatIntimacyAlert:(id)model;

@end

NS_ASSUME_NONNULL_END
