//
//  GCSubChatSquareViewController.h
//  GCIM
//
//  Created by Yufei on 2022/2/9.
//
// 聊天广场 分段子页面

#import "GCBaseViewController.h"
#import <AFPageClient/AFPageClient.h>

NS_ASSUME_NONNULL_BEGIN

//聊天室类型
typedef NS_ENUM(NSInteger,GCSubChatSquareType)
{
    GCSubChatSquareTypeSameCity, //同城
    GCSubChatSquareTypeRecent,   //最近访问
    GCSubChatSquareTypeFocusOn, // 关注
};

@interface QX9_GCSubChatSquareViewController_MY7 : GCBaseViewController <AFPageClientChildViewControllerDelegate>

- (id)init __attribute__((unavailable("init not available, call shareInstance instead")));
- (id)new __attribute__((unavailable("new not available, call shareInstance instead")));
- (instancetype)initWithType:(GCSubChatSquareType)type;

- (void)loadData;

@end

NS_ASSUME_NONNULL_END
