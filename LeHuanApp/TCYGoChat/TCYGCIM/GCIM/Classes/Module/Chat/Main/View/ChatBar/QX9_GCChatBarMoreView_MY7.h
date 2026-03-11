//
//  GCChatBarMoreView.h
//  GCIM
//
//  Created by alfie on 2022/3/23.
//
//  ChatBar 更多视图

#import <UIKit/UIKit.h>
#import <GCPublic/GCChatViewModel.h>

@class QX9_GCChatBarMoreView_MY7;


@protocol GCChatBarMoreViewDelegate <NSObject>

/// 选中Item的回调
- (void)moreView:(QX9_GCChatBarMoreView_MY7 *)moreView didSelectedItemAtIndex:(NSInteger)index;

@end


@interface QX9_GCChatBarMoreView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <GCChatBarMoreViewDelegate>  delegate;

/// 绑定数据
- (void)attachData:(GCChatViewModel *)data;

@end

