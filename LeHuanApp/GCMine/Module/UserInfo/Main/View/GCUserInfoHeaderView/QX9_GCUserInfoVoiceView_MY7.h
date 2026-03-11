//
//  GCUserInfoVoiceView.h
//  GCMine
//
//  Created by Yufei on 2022/1/19.
//
//  用户信息 音频录制播放

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCUserInfoVoiceView_MY7 : UIView


/// 录制状态
@property (nonatomic, assign) BOOL isRecord;

/// 去录制
@property (nonatomic, copy) void(^goRecordBlk)(void);

/// 点赞
@property (nonatomic, copy) void(^praiseBlk)(void);
/// 去 播放
@property (nonatomic, copy) void(^playBlk)(BOOL isPlay);

//音频播放状态改变
@property (nonatomic, copy) void(^audioStateChangeHandler)(BOOL isPlaying);


/// 创建audioItem
/// @param audioUrl 音频地址
/// @param duration 时长
/// @param praiseNum 点赞数
/// @param isPraise 是否点赞
- (void)setupAudioItemWithUrl:(NSString *)audioUrl
                     duration:(int)duration
                    praiseNum:(int)praiseNum
                     isPraise:(BOOL)isPraise;


/// 更新点赞状态 数量
/// @param praiseNum 点赞数
/// @param praised 是否点赞
- (void)updatePraiseNum:(int)praiseNum praised:(BOOL)praised;


///// 开始播放动画
//- (void)playAudioAnimation;
//
///// 停止播放动画
//- (void)stopAudioAnimation;

/// 手动播放音频
- (void)autoPlayVoice;
@end

NS_ASSUME_NONNULL_END
