//
//  GCHotChatGiftView.h
//  Pods
//
//  Created by HuanZheng on 2022/4/13.
//
// 热聊合成能量，礼物UI

#import <UIKit/UIKit.h>
#import "QX9_GCHotChatGiftViewModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHotChatGiftView_MY7 : UIView
//礼物icon
@property (nonatomic, strong) UIImageView *giftView;
//viewModel
@property (nonatomic, strong) QX9_GCHotChatGiftViewModel_MY7 *viewModel;
@end

NS_ASSUME_NONNULL_END
