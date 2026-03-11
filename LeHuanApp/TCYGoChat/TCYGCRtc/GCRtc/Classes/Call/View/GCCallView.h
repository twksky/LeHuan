//
//  GCCallView.h
//  GCRtc
//
//  Created by alfie on 2022/2/1.
//

#import <UIKit/UIKit.h>

@class GCCallView, GCCallFloatView, QX9_GCRtcViewModel_MY7;

@protocol QX9_GCCallViewDelegate_MY7 <NSObject>

/// 拒绝/挂断/取消
- (void)hangupActionOnCallView:(GCCallView *)callView;

/// 接听
- (void)answerActionOnCallView:(GCCallView *)callView;


/// 静音
- (void)muteActionOnCallView:(GCCallView *)callView;

/// 扬声器
- (void)speakerActionOnCallView:(GCCallView *)callView;

/// 缩放
- (void)scaleActionOnCallView:(GCCallView *)callView;

/// 切换摄像头
- (void)switchCameraActionOnCallView:(GCCallView *)callView;

/// 关闭摄像头
- (void)enableCameraActionOnCallView:(GCCallView *)callView;

/// 礼物
- (void)giftActionOnCallView:(GCCallView *)callView;

/// 不看对方
- (void)lookOtherActionOnCallView:(GCCallView *)callView;

/// 美颜开关
- (void)beautyActionOnCallView:(GCCallView *)callView;

@end


@interface GCCallView : UIView

/** 代理 */
@property (nonatomic, weak) id <QX9_GCCallViewDelegate_MY7>  delegate;

/** 缩小后的悬浮窗口 */
@property (nonatomic, strong) GCCallFloatView   *floatView;

/// 绑定 vm
- (void)attachViewModel:(QX9_GCRtcViewModel_MY7 *)vm;

/** 全屏渲染视图 */
//@property (nonatomic, strong) UIView            *fullScreenView;

/** 远端渲染视图 */
@property (nonatomic, strong) UIView            *remoteView;

/** 本地渲染视图 */
@property (nonatomic, strong) UIView            *localView;

@end



