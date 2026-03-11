//
//  GCEditInfoVoiceSignView.h
//  GCMine
//
//  Created by pst on 2022/1/28.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCEditInfoVoiceSignView_MY7 : UIView

/**
 *  更新语音数据
 *  voiceUrl：语音签名地址
 *  voiceLen：语音时长
 */
-(void)updateVoiceUrl:(NSString *)voiceUrl voiceLen:(int32_t)voiceLen;

@end

NS_ASSUME_NONNULL_END
