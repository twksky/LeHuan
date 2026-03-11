//
//  GCChatBarHeadView.h
//  GCIM
//
//  Created by xqh on 2022/1/29.
//

#import <UIKit/UIKit.h>
#import <GCPublic/GCChatViewModel.h>
#import <YYImage/YYAnimatedImageView.h>

extern NSMutableDictionary *Global_609;

NS_ASSUME_NONNULL_BEGIN

static CGFloat NomalAnimationDuration = 0.15;
static CGFloat TextView_Inset = 9.f;            //textview 上下insert
static CGFloat TextView_MinH  = (20.f + 9*2);   //textview 最小高度
static CGFloat TextView_MaxH  = 100.f;          //textview 最大高度
static CGFloat top_inset      = 8;              //text contain 距离顶部
static CGFloat Emoji_Supplement_H  = 190;       //emoji高度
static CGFloat stackView_H    = 46;             //输入框下面按钮高度
static CGFloat sendBtn_W      = 44;             // 输入框右边发送按钮宽度
static CGFloat textContainViewPaddingDef = (60 + 10); //text contain左+右边边距和 default
static CGFloat commonExpressionBtn_W = 46;      //常用语宽度
static CGFloat shitiBtn_W = 32;      //实物
static CGFloat headViewDef_H         = 52+46;   // 52 + stackView_H


typedef NS_ENUM(NSUInteger, GCChatBarHeadViewButtonTag) {
    GCChatBarHeadViewButtonTag_ContainImage = 1000,    ///<底部图片按钮
    GCChatBarHeadViewButtonTag_ContainQuestion,     ///<底部问答按钮
    GCChatBarHeadViewButtonTag_ContainRtc,           ///<底部音视频按钮
    GCChatBarHeadViewButtonTag_ContainAirDrop,   ///< 底部空投按钮-群聊
    GCChatBarHeadViewButtonTag_ContainRedPacket,   ///<底部红包按钮-群聊
    GCChatBarHeadViewButtonTag_ContainGift,          ///<底部礼物按钮
    GCChatBarHeadViewButtonTag_ContainEmoji,        ///<底部表情按钮
    GCChatBarHeadViewButtonTag_ContainMore,        ///<底部更多按钮
    GCChatBarHeadViewButtonTag_Voice,               ///<点击语音键盘切换
    GCChatBarHeadViewButtonTag_Common,              ///<点击常用语
    GCChatBarHeadViewButtonTag_Send,                ///<点击发送按钮
    GCChatBarHeadViewButtonTag_ContainWish,     ///<底部wish按钮
    GCChatBarHeadViewButtonTag_Shiwu,     ///<实物按钮
};


@class GCChatBarHeadView;
@protocol GCChatBarHeadViewDelegate <NSObject>

@optional

///高度变化
- (void)chatBarHeadView:(GCChatBarHeadView *)view willChangeHeight:(float)height;
- (void)chatBarHeadView:(GCChatBarHeadView *)view didChangeHeight:(float)height;



//textview
- (void)chatBarHeadView:(GCChatBarHeadView *)view textViewDidChange:(UITextView *)textView;
- (BOOL)chatBarHeadView:(GCChatBarHeadView *)view textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text;
- (void)chatBarHeadView:(GCChatBarHeadView *)view textViewShouldReturn:(UITextView *)textView;


//recordBtn
- (void)chatBarHeadView:(GCChatBarHeadView *)view recordBtnStatusChange:(UIGestureRecognizerState)state touchPoint:(CGPoint)point;

//底部按钮事件
- (void)chatBarHeadView:(GCChatBarHeadView *)view bottomActionTag:(GCChatBarHeadViewButtonTag)tag;

@end


@interface GCChatBarHeadView : UIView

@property (nonatomic, weak) id<GCChatBarHeadViewDelegate> delegate;

/** 输入框容器 */
@property (nonatomic, strong) UIView       *textContainView;
@property (nonatomic, strong) UIView       *textContainBg;

/** 输入框 */
@property (nonatomic, strong) UITextView   *textView;

/** 语音键盘切换按钮 */
@property (nonatomic, strong) UIButton     *voiceSwitchKeyboardBtn;

/** 按住说话按钮*/
@property (nonatomic, strong) UIButton     *talkBtn;

/** 常用语按钮 */
@property (nonatomic, strong) UIButton     *commonExpressionBtn;
/** 实物按钮 */
@property (nonatomic, strong) UIButton     *shitiBtn;

/** 发送按钮 */
@property (nonatomic, strong) UIButton     *sendBtn;

/** 按钮容器 */
@property (nonatomic, strong) UIStackView  *btnView;
//@property (nonatomic, strong) UIView  *btnView;

/** 图片/视频按钮  */
@property (nonatomic, strong) UIButton     *imageBtn;
@property (nonatomic, strong) UIImageView     *imageBtnfen;

/** 心愿单  */
@property (nonatomic, strong) UIButton     *questionAnswerBtn;
@property (nonatomic, strong) UIImageView     *questionAnswerBtnf;

/** 音视频按钮  */
@property (nonatomic, strong) UIButton     *rtcBtn;

/** 礼物按钮  */
@property (nonatomic, strong) UIButton     *giftBtn;

//@property (nonatomic, strong) YYAnimatedImageView     *giftAniView;

/** 表情按钮 */
@property (nonatomic, strong) UIButton     *emojiBtn;

/** 更多按钮 */
@property (nonatomic, strong) UIButton     *moreBtn;

///textview的text
@property (nonatomic, copy)  NSString * _Nullable text;

///回复内容
@property (nonatomic, copy) NSString * _Nullable replyString;

@property (nonatomic, assign) BOOL realGiftBot;//做动画

- (instancetype)initWithFrame:(CGRect)frame withChatViewModel:(GCChatViewModel *)chatVm;


- (void)addAtMemberWithUser:(GCUserModel *)user;

@end

NS_ASSUME_NONNULL_END
