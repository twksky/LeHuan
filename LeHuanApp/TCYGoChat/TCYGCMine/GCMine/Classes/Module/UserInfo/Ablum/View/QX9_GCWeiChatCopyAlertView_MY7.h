//
//  QX9_WeiChatCopyAlertView_MY7.h
//  GCMine
//
//  Created by Apple on 2023/5/10.
//

#import <UIKit/UIKit.h>
#import "QX9_GCWeChatModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCWeiChatCopyAlertView_MY7 : UIView
@property (nonatomic, copy) void(^cancelHandler)(void);
//- (void)updateView:(NSString *)account;

@property (nonatomic, strong)QX9_GCWeChatModel_MY7 *model;
@end

NS_ASSUME_NONNULL_END
