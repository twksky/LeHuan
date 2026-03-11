//
//  GCAccostPlayVoiceView.h
//  AFBrowser
//
//  Created by pst on 2022/5/13.
//
//  自定义搭讪语 - 语音播放
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

// 页面类型
typedef NS_ENUM(NSUInteger, GCAccostPlayVoiceViewType) {
    GCAccostPlayVoiceViewTypeNone,
    GCAccostPlayVoiceViewTypeList,///<搭讪语列表
    GCAccostPlayVoiceViewTypeEdit,///<搭讪语编辑页
};

@interface TCYGCAccostPlayVoiceView : UIView

- (instancetype)initWithFrame:(CGRect)frame viewType:(GCAccostPlayVoiceViewType)viewType;


/**
 *  更新语音数据(GCAccostPlayVoiceViewTypeList 使用)
 *  voiceUrl：语音签名地址
 *  voiceLen：语音时长
 */
-(void)updateVoiceUrl:(NSString *)voiceUrl voiceLen:(int32_t)voiceLen;

/**
 *  更新语音时长(GCAccostPlayVoiceViewTypeEdit 使用)
 *  showTime：显示的当前时长
 *  isPlayAnimation：是否播放json动画
 */
-(void)updateShowTime:(int32_t)showTime isPlayAnimation:(BOOL)isPlayAnimation;
@end

NS_ASSUME_NONNULL_END
