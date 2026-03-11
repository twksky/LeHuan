//
//  GCConversationListViewController.h
//  GCIM
//
//  Created by HuanZheng on 2022/2/24.
//

#import "GCBaseTableViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCConversationListViewController_MY7 : GCBaseTableViewController
//选择回调
@property (nonatomic, copy) void(^didSelectedHandler)(id model, BOOL isGroupChat);

///只有单聊
@property (nonatomic, assign) BOOL onlySingle;

/// 置顶家族
@property (nonatomic, assign) BOOL topFamily;
@end

NS_ASSUME_NONNULL_END
