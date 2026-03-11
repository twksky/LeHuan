//
//  QX9_GCNewAccostPlayVoiceView_MY7.h
//  GCMine
//
//  Created by Apple on 2024/5/13.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class GCAccostItemModel;
@interface QX9_GCNewAccostPlayVoiceView_MY7 : UIView
/**
 *  更新语音数据
 *  voiceUrl：语音签名地址
 *  voiceLen：语音时长
 */
-(void)updateVoiceModel:(GCAccostItemModel *)model;
@end

NS_ASSUME_NONNULL_END
