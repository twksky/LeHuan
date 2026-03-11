//
//  GCFriendInfoAudioView.h
//  GCIM
//
//  Created by HuanZheng on 2022/1/14.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFriendInfoAudioView_MY7 : UIView

@property (nonatomic, copy) void(^tapActionHandler)(void);

/// 设置显示状态
/// @param isPlaying 是否处于播放状态
/// @param duration 音频时长
- (void)setPlayState:(BOOL)isPlaying duration:(NSString *)duration;

@end

NS_ASSUME_NONNULL_END
