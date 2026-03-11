//
//  QX9_GCDailySignAlertView_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/10/31.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class QX9_GCSignInTaskListModel_MY7;
@class GCSignInTaskItem;
@class MWAlerter;


typedef void(^SignInResultHandler)(BOOL success, GCSignInTaskItem * item);

typedef void(^SignInActionHandler)(GCSignInTaskItem * item,UIButton * signInBtn,SignInResultHandler resultHandler);


@interface QX9_GCDailySignAlertView_MY7 : UIView
@property (nonatomic, copy)void(^dismissHandler)(void);

+ (void)showAlertView;

+ (MWAlerter *)showSignAlertWithTitle:(NSString *)title
                      withData:(QX9_GCSignInTaskListModel_MY7 *)dataModel
                         signInAction:(SignInActionHandler)signInHandler;






@end

NS_ASSUME_NONNULL_END
