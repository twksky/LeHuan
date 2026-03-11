//
//  GCEditInfoHeaderView.h
//  GCMine
//
//  Created by pst on 2022/2/7.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCEditInfoHeaderView_MY7 : UIView

@property (nonatomic, copy)void(^bottomHandler)(void);
@property (nonatomic, copy)void(^privaHandler)(void);
+ (void)showAlertWithHandler:(void (^)(void))handler;

@end

NS_ASSUME_NONNULL_END
