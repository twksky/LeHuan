//
//  QX9_WeiChatLoveAlertView_MY7.h
//  GCMine
//
//  Created by Apple on 2023/5/10.
//

#import <UIKit/UIKit.h>
#import "QX9_GCWeChatModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCWeiChatLoveAlertView_MY7 : UIView
/// 取消回调
@property (nonatomic, copy) void(^cancelHandler)(void);

// 是否已经做手机认证
@property (nonatomic, copy) void(^enterHandler)(BOOL phoneAuth);

@property (nonatomic, strong)QX9_GCWeChatModel_MY7 *model;

@end

NS_ASSUME_NONNULL_END
