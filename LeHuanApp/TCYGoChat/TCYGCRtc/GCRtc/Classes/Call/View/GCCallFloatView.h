//
//  GCCallFloatView.h
//  GCRtc
//
//  Created by alfie on 2022/2/3.
//

#import <UIKit/UIKit.h>
#import "QX9_GCRtcViewModel_MY7.h"

@class GCCallFloatView;

@protocol QX9_GCCallFloatViewDelegate_MY7 <NSObject>

- (void)tapActionWithFloatView:(GCCallFloatView *)floatView;

@end


@interface GCCallFloatView : UIView

- (instancetype)initWithType:(GCCallType)type;

/** contentView */
@property (nonatomic, strong) UIView             *contentView;

/** 关闭摄像头时展示的画面 */
@property (nonatomic, strong) UIView             *closeCameraCoverView;

/** 对方关闭摄像头时展示的头像 */
@property (nonatomic, strong) UIImageView        *removeAvatarView;

/** 代理 */
@property (nonatomic, weak) id <QX9_GCCallFloatViewDelegate_MY7>            delegate;

/// 更新状态
- (void)updateStatusWithViewModel:(QX9_GCRtcViewModel_MY7 *)vm;

/// 关闭/打开摄像头
- (void)enableCamera:(BOOL)enable;

/// 更新关闭摄像头的提示
- (void)updateCloseCameraTip;

@end



