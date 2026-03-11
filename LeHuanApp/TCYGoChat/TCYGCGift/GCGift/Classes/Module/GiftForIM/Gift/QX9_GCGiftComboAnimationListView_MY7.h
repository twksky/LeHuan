//
//  GCGiftComboAnimationListView.h
//  GCGift
//
//  Created by xqh on 2022/3/30.
//

#import <UIKit/UIKit.h>
#import <GCPublic/GCPublic.h>


@interface QX9_GCGiftComboAnimationListView_MY7 : UIView

- (id)init __attribute__((unavailable("init not available, call initWithFrame:itemMaxCount instead")));
- (id)new __attribute__((unavailable("new not available, call initWithFrame:itemMaxCount instead")));

- (instancetype)initWithPositionY:(float)y itemMaxCount:(int)count conversationId:(int64_t)conversationId conversationType:(GCConversationType)type;


- (void)showWithGiftMessage:(GCMessage *)msg;


@end


@interface GCGiftComboAnimationItemView : UIView

///发送者
@property (nonatomic, strong) GCMessage *msg;

@property (nonatomic, assign) NSInteger idx;
///item 刷新时间，取消息时间
@property (nonatomic, assign) NSInteger updateTime;

- (instancetype)initWithFrame:(CGRect)frame msg:(GCMessage *)msg;

- (void)updateWithMsg:(GCMessage *)msg;

- (void)showInView:(UIView *)view complete:(void(^)(BOOL isSuccess,GCGiftComboAnimationItemView *itemView))complete;

- (void)hide;

@end
