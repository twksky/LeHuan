//
//  GCFriendViewController.h
//  GCIM
//
//  Created by 桓征 on 2022/1/12.
//
//  消息-好友 控制器

#import "GCBaseViewController.h"
#import "GCFriendDataInteractPotocol.h"

@interface QX9_GCFriendViewController_MY7 : GCBaseViewController<GCFriendDataInteractPotocol>
/// 显示导航栏
@property (nonatomic, assign) BOOL needShowNavBar;

@property (nonatomic, assign) NSInteger defaultIndex;
/// 初始化到指定的索引
/// @param index 指定索引
- (instancetype)initWithDefaultIndex:(NSInteger)index;

@end


