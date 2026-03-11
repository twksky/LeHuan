//
//  GCChatCardView.h
//  GCIM
//
//  Created by 轻风 on 2022/1/18.
//
//  聊天页面 头部用户信息卡片视图

#import <UIKit/UIKit.h>

@class GCUserModel, QX9_GCChatCardView_MY7;

@protocol GCChatCardViewDelegate <NSObject>

// 点击卡片
- (void)didSelectedCardView:(QX9_GCChatCardView_MY7 *)cardView;

/// 点击图片
- (void)didSelectedImageIndex:(NSUInteger)index srcArray:(NSArray *)srcArry cardView:(QX9_GCChatCardView_MY7 *)cardView;

- (void)didUpdate;
@end


@interface QX9_GCChatCardView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <GCChatCardViewDelegate>            delegate;

/// 绑定数据
- (void)attachData:(GCUserModel *)data;

/// 获取转场动画view
- (UIView *)getImageTransitionViewWithIndex:(NSUInteger)index;

- (void)updateAlbum:(NSArray *)pictures;

@end


