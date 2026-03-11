//
//  QX9_GCNewEditInfoVoiceSignView_MY7.h
//  GCMine
//
//  Created by Apple on 2024/4/12.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCNewEditInfoVoiceSignView_MY7 : UIView
/**
 *  更新语音数据
 *  voiceUrl：语音签名地址
 *  voiceLen：语音时长
 */
-(void)updateVoiceUrl:(NSString *)voiceUrl voiceLen:(int32_t)voiceLen;
@end

NS_ASSUME_NONNULL_END
