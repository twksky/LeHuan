//
//  GCRoomAddAdminView.h
//  AFBrowser-AFBrowser
//
//  Created by pst on 2022/6/24.
//
//  添加管理员弹窗
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRoomAddAdminView_MY7 : UIView

/// 取消回调
@property (nonatomic, copy) void(^cancelHandler)(void);

/// 确定回调
@property (nonatomic, copy) void(^doneHandler)(NSString *text);

@end

NS_ASSUME_NONNULL_END
