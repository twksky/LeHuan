//
//  GCBaseTableViewController.m
//  Pods
//
//  Created by alfie on 2022/1/11.
//

#import "GCBaseTableViewController.h"
#import "GCDefines_UI.h"

@interface GCBaseTableViewController ()

/** style */
@property (nonatomic, assign) UITableViewStyle  style;

@end

@implementation GCBaseTableViewController

- (instancetype)initWithStyle:(UITableViewStyle)style {
    self = [super init];
    if (self) {
        self.style = style;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = GCColor_Background;
    if (!_tableView) [self tableView];
    if (@available(iOS 15.0, *)) {
        ///plain类型的UITableView增加默认的section高度，重置为0
        self.tableView.sectionHeaderTopPadding = 0;
    }
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:(CGRectMake(0, NaviBar_H, UIScreen.mainScreen.bounds.size.width, UIScreen.mainScreen.bounds.size.height - NaviBar_H)) style:_style];
        _tableView.separatorColor = GCColor_Line;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.sectionHeaderHeight = 0.001;
        _tableView.sectionFooterHeight = 0.001;
        _tableView.showsVerticalScrollIndicator = NO;
        [self.view addSubview:_tableView];
        _tableView.tableFooterView = [UIView new];

        if (@available(iOS 11.0, *)) {
            _tableView.estimatedRowHeight = 0;
            _tableView.estimatedSectionHeaderHeight = 0;
            _tableView.estimatedSectionFooterHeight = 0;
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
            if (@available(iOS 15.0, *)) {
                _tableView.sectionHeaderTopPadding = 0;
            }
        }
        
      
    }
    return _tableView;
}


- (void)setTableView:(UITableView *)tableView {
    if (_tableView) {
        [_tableView removeFromSuperview];
        _tableView = nil;
    }
    _tableView = tableView;
}


#pragma mark - UITableViewDelegate
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewCell.new;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *headerView = UIView.new;
    headerView.backgroundColor = self.sectionHeaderColor ?: GCColor_Background;
    return headerView;
}

- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    UIView *footerView = UIView.new;
    footerView.backgroundColor = self.sectionFooterColor ?: GCColor_Background;
    return footerView;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return self.tableView.sectionHeaderHeight;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return self.tableView.sectionFooterHeight;
}

@end

