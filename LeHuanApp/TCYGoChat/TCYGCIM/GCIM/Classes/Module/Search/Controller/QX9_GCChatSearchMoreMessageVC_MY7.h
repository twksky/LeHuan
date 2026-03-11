//
//  GCChatSearchMoreMessageVC.h
//  GCIM
//
//  Created by xqh on 2022/2/16.
//
// 搜索 -  x条相关记录

#import "GCBaseTableViewController.h"
#import <GCPublic/GCDataSource.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatSearchMoreMessageVC_MY7 : GCBaseTableViewController

@property (nonatomic, strong) GCUserModel *user;

@property (nonatomic, copy) NSString *keyword;

@end

NS_ASSUME_NONNULL_END
