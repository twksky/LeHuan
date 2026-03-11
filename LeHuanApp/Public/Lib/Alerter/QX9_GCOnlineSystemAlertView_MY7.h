//
//  GCOnlineSystemAlertView.h
//  AFBrowser
//
//  Created by Apple on 2023/4/12.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCOnlineSystemAlertView_MY7 : UIView

- (instancetype)initWithTitle:(NSString *)title
                   msg:(NSString *)msg
                     duration:(int32_t)duration;

@property (nonatomic, copy) void(^closeAction)(void);




@end

NS_ASSUME_NONNULL_END
