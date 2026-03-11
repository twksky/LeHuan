//
//  GCChatNavigationView.h
//  GCIM
//
//  Created by alfie on 2022/1/12.
//
//  聊天页面自定义导航栏

#import <UIKit/UIKit.h>
#import <GCPublic/GCChatViewModel.h>

@protocol GCChatNavigationViewDelegate <NSObject>

/// 返回
- (void)backAction;

/// 更多
- (void)moreAction;

/// 排行榜
- (void)rankAction;

/// 语聊房列表
- (void)audioRoomListAction;

/// 跳转好友详情页
- (void)showUserDetaiView:(GCUserModel *)user;

/// 亲密度弹窗
- (void)showIntymacyViewWithUser:(GCUserModel *)user;

/// 亲密tip
/// isShow:显示隐藏；
/// isMustShow:必须显示
- (void)showIntymacyTipViewWithIsShow:(BOOL)isShow isMustShow:(BOOL)isMustShow;

@end


@interface QX9_GCChatNavigationView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <GCChatNavigationViewDelegate>  delegate;

- (instancetype)initWithFrame:(CGRect)frame style:(int)style;

/// 绑定会话
- (void)attachViewModel:(GCChatViewModel *)model;

@end



