//
//  GCHistoryListViewController.h
//  GCMine
//
//  Created by pst on 2022/2/23.
//
//  浏览记录（谁看过我，我看过谁）控制器
#import "GCBaseTableViewController.h"

typedef NS_ENUM(NSUInteger, GCHistoryListType) {
    GCHistoryListTypeNone,
    GCHistoryListTypeLookedMy,  //谁看过我
    GCHistoryListTypeMyLooked,  //我看过谁
};

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHistoryListViewController_MY7 : GCBaseTableViewController
//展示数据类型
@property (nonatomic, assign) GCHistoryListType type;
@end

NS_ASSUME_NONNULL_END
