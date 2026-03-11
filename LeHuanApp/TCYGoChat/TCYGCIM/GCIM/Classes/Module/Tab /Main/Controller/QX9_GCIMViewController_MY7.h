//
//  GCIMViewController.h
//  GCIM
//
//  Created by alfie on 2022/1/12.
//
//  消息主页面

#import "GCBaseViewController.h"
@class QX9_GCFriendViewController_MY7;

@interface QX9_GCIMViewController_MY7 : GCBaseViewController

/// 切换到索引
@property (nonatomic, assign) NSInteger selectIndex;

/// 获取好友vc
- (QX9_GCFriendViewController_MY7 *)getFriendVc;

- (NSInteger)currentIndex;

@end



