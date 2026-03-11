//
//  QX9_GCCommonUserGuidanceView_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/5/13.
//

#import <UIKit/UIKit.h>
#import "QX9_GCAngelCircleView_MY7.h"
NS_ASSUME_NONNULL_BEGIN

typedef void(^UGCompletion)(void);

@interface QX9_GCCommonUserGuidanceView_MY7 : UIView

//@property (nonatomic, copy)void(^completion)(void);

+ (void)showInviteWeChatGuidance:(UIView *)hlView completion:(UGCompletion)completion;


+ (void)showGuardAngelGuidance:(UIView *)hlView;
+ (void)showBurGuardAngelGuidance:(QX9_GCAngelCircleView_MY7 *)hlView;

+ (void)showEditWeChatGuidance:(UIView *)hlView;

+ (void)showSwitchVideoGuidance;


@end

NS_ASSUME_NONNULL_END
