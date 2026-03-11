//
//  GCChatAtTipView.h
//  GCIM
//
//  Created by xqh on 2022/3/28.
//
// 聊天界面 @提示

#import <UIKit/UIKit.h>
#import <GCPublic/GCPublic.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatAtTipView_MY7 : UIView

@property (nonatomic, strong) GCMessage *nowAtMsg;

+ (instancetype)showWithAtMessage:(GCMessage *)msg inView:(UIView *)view complete:(void (^ _Nullable)(GCMessage *atMsg))complete;

@end

NS_ASSUME_NONNULL_END
