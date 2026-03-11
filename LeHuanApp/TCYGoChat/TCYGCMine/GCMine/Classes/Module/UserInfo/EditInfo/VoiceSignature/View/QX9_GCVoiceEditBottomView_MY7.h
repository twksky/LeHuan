//
//  GCVoiceEditBottomView.h
//  AFBrowser
//
//  Created by Yufei on 2022/1/28.
//
// 音频录制 底部view (语音签名、自定义搭讪语 共用)

#import <UIKit/UIKit.h>
#import "QX9_GCVoiceControlView_MY7.h"

NS_ASSUME_NONNULL_BEGIN

typedef enum : NSUInteger {
    GCVoiceEditTypeDefault, //初始状态
    GCVoiceEditTypeRecording, //录制中
    GCVoiceEditTypePlay, //播放
    GCVoiceEditTypePause, //暂停
} GCVoiceEditType;

@interface QX9_GCVoiceEditBottomView_MY7 : UIView

/* 是否隐藏录制时间（语音签名 NO、自定义搭讪语 YES） */
@property(nonatomic,assign)BOOL isHideTime;
/// 最小录制时间
@property (nonatomic, assign) CGFloat minRecordTime;

@property (nonatomic, assign,readonly) GCVoiceEditType status;
/// 开始录制
@property (nonatomic, copy) void(^beginRecordBlk)(BOOL beginRecord);
/// 完成
@property (nonatomic, copy) void(^completeBlk)(CGFloat time);

/// 播放暂停响应
@property (nonatomic, copy) void(^playBlk)(BOOL isPlay);

/// 提交响应
@property (nonatomic, copy) void(^submitBlk)(UIButton *button);

/// 重新录制
@property (nonatomic, copy) void(^reRecordBlk)(void);

/// 状态变化
@property (nonatomic, copy) void(^statusChangeBlk)(GCVoiceEditType status);

/// 是否显示录制UI
/// @param showRecordUI 是否
- (void)showRecordUI:(BOOL)showRecordUI;

#pragma mark- 录制
/// 播放动画
- (void)beginAnimation;
/// 停止动画
- (void)stopAnimation;


#pragma mark- 播放

/// 停止播放
- (void)stopPlay;


/// 更新时间
/// @param time 秒数
- (void)updateTime:(NSString *)time;


@end

NS_ASSUME_NONNULL_END
