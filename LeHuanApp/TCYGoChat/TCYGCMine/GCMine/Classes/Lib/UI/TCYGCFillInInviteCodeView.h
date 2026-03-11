//
//  GCFillInInviteCodeView.h
//  GCMine
//
//  Created by HuanZheng on 2022/6/9.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface TCYGCFillInInviteCodeView : UIView

/// 取消回调
@property (nonatomic, copy) void(^cancelHandler)(void);

/// 确定回调
@property (nonatomic, copy) void(^doneHandler)(NSString *text);

@end

NS_ASSUME_NONNULL_END
