//
//  GCEmojiView.h
//  GCPublic
//
//  Created by alfie on 2022/1/18.
//
// emoji表情视图

#import <UIKit/UIKit.h>

@class QX9_GCEmojiView_MY7;

@protocol QX9_GCEmojiViewDelegate_MY7 <NSObject>

// 删除
- (void)deleteActionWithEmojiView:(QX9_GCEmojiView_MY7 *)emojiView;

// 发送
- (void)sendActionWithEmojiView:(QX9_GCEmojiView_MY7 *)emojiView;

// 选中表情
- (void)emojiView:(QX9_GCEmojiView_MY7 *)emojiView didSelectEmojiString:(NSString *)emojiString;

@end


@interface QX9_GCEmojiView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <QX9_GCEmojiViewDelegate_MY7>            delegate;

@property (nonatomic, strong) UIColor *bgColor;

/// 更新按钮状态
- (void)update:(NSString *)text;

/// 设置发送按钮标题
- (void)sendBtnTitle:(NSString *)text;


@end

