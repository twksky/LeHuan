//
//  LHBaseTableViewController.h
//  LeHuanApp
//
//  Created by twksky on 2025/2/20.
//

#import "LHOCBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface LHBaseTableViewController : LHOCBaseViewController <UITableViewDelegate, UITableViewDataSource> {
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
