//
//  GCInputView.h
//  GCPublic
//
//  Created by alfie on 2022/4/13.
//

#import <UIKit/UIKit.h>
#import <GCPublic/QX9_GCEmojiView_MY7.h>

@class QX9_GCInputView_MY7;

@protocol QX9_GCInputViewDelegate_MY7 <NSObject>

/// 输入框变化回调
- (void)inputView:(QX9_GCInputView_MY7 *)inputView didChangeFrame:(CGRect)frame;

/// 发送文本消息
- (void)inputView:(QX9_GCInputView_MY7 *)inputView sendTextMessage:(NSString *)text;

/// 点击表情按钮
- (void)emojiActionOnInputView:(QX9_GCInputView_MY7 *)inputView;

@end


@interface QX9_GCInputView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <QX9_GCInputViewDelegate_MY7> delegate;

/** 输入框 */
@property (nonatomic, strong) UITextView        *textView;

/** 表情按钮 */
@property (nonatomic, strong) UIButton          *emojiBtn;

/** 发送按钮 */
@property (nonatomic, strong) UIButton          *sendBtn;

/** 表情视图 */
@property (nonatomic, strong) QX9_GCEmojiView_MY7       *emojiView;

@end



