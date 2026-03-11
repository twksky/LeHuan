//
//  GCCallBottomBar.h
//  GCRtc
//
//  Created by alfie on 2022/2/1.
//
//  音视频通话  底部操作按钮

#import <UIKit/UIKit.h>
#import "QX9_GCRtcViewModel_MY7.h"

@class QX9_GCCallBottomBar_MY7,QX9_GCStrokeLabel_MY7;

@protocol QX9_GCCallBottomBarDelegate_MY7 <NSObject>

/// 拒绝/挂断/取消
- (void)hangupActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar;

/// 接听
- (void)answerActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar;

/// 静音
- (void)muteActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar;

/// 扬声器
- (void)speakerActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar;

/// 关闭/开启摄像头
- (void)enableCameraActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar;

/// 切换摄像头
- (void)switchCameraActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar;

/// 收起
- (void)scaleActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar;

/// 礼物
- (void)giftActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar;

// 不看对方
- (void)lookOtherActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar;

// 美颜开关
- (void)beautyActionWithBottomBar:(QX9_GCCallBottomBar_MY7 *)bottomBar;

@end



@interface QX9_GCCallBottomBar_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <QX9_GCCallBottomBarDelegate_MY7> delegate;

/** 拒绝、挂断、取消按钮 */
@property (nonatomic, strong) UIButton          *hangupBtn;

/** 接听按钮 */
@property (nonatomic, strong) UIButton          *answerBtn;

/** 静音按钮 */
@property (nonatomic, strong) UIButton          *muteBtn;

/** 扬声器按钮 */
@property (nonatomic, strong) UIButton          *speakerBtn;

/** 收起按钮 */
@property (nonatomic, strong) UIButton          *scaleBtn;

/** 关闭/开启摄像头按钮 */
@property (nonatomic, strong) UIButton          *cameraEnableBtn;

/** 切换摄像头按钮 */
@property (nonatomic, strong) UIButton          *switchCameraBtn;


/** 是否看对方 */
@property (nonatomic, strong) UIButton          *lookOtherBtn;

/** 美颜按钮 */
@property (nonatomic, strong) UIButton          *beautyBtn;

// 开启摄像头提示 15s 后消失
@property (nonatomic, strong)QX9_GCStrokeLabel_MY7 *openCameraTips;

@property (nonatomic, strong) UIButton  *guaduanBtn;


- (void)updateWithViewModel:(QX9_GCRtcViewModel_MY7 *)vm;

// 闪烁15s
- (void)showCameraTips:(BOOL)show;

- (void)flickerCameraTips;

// 移除闪烁
- (void)removeCameraTips;


@end



