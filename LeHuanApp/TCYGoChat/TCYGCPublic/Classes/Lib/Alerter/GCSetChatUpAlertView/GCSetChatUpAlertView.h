//
//  GCSetChatUpAlertView.h
//  AFBrowser
//
//  Created by Apple on 2023/10/23.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GCSetChatUpAlertView : UIView
@property (nonatomic, copy)void(^dismissHandler)(void);
+ (void)showAlertView;
@end

NS_ASSUME_NONNULL_END
