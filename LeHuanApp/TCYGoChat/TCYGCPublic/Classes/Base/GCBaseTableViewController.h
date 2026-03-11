//
//  GCBaseTableViewController.h
//  Pods
//
//  Created by alfie on 2022/1/11.
//
//  列表控制器基类

#import "GCBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface GCBaseTableViewController : GCBaseViewController <UITableViewDelegate, UITableViewDataSource> {
    UITableView *_tableView;
}

- (instancetype)initWithStyle:(UITableViewStyle)style;

/** tableView */
@property (nonatomic, strong) UITableView            *tableView;

/** sectionHeader的背景色 */
@property (nonatomic, strong) UIColor                *sectionHeaderColor;

/** sectionFooter的背景色 */
@property (nonatomic, strong) UIColor                *sectionFooterColor;

@end

NS_ASSUME_NONNULL_END
