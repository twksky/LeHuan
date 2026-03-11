//
//  GCReportCenterItemViewController.m
//  GCReport
//
//  Created by alfie on 2022/8/2.
//

#import "QX9_GCReportCenterItemViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCReportDetailViewController_MY7.h"
#import "QX9_GCReportCenterTableViewCell_MY7.h"
#import "QX9_GCReportModel_MY7.h"

@interface QX9_GCReportCenterItemViewController_MY7 () <MWPageStateDelegate>

/** 数据源 */
@property (nonatomic, strong) NSMutableArray <QX9_GCReportModel_MY7 *>  *data;

@end

@implementation QX9_GCReportCenterItemViewController_MY7

#pragma mark - 生命周期
- (void)viewDidLoad {
    [super viewDidLoad];

    [self configSubViews];
    [self getReportData];
}


#pragma mark - 配置UI
- (void)configSubViews {
    
    self.tableView.frame = CGRectMake(0, 0, Screen_W, Screen_H - NaviBar_H - 44);
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.tableFooterView = [UIView.new makeFrame:(CGRectMake(0, 0, Screen_W, 50))];
    
    self.tableView.makePageState(MWPageStateEmptyData).title(@"").image([GCReportModuleService imageNamed:@"report_defaultPage_empty"]).offset(CGPointMake(0, -20));
    self.tableView.pageStateDelegate = self;
    __weak typeof(self) weakSelf = self;
    [self.tableView attachRefreshHeaderBlock:^{
        [weakSelf getReportData];
    }];
    [self.tableView attachRefreshFooterBlock:^{
        [weakSelf getReportData];
    }];
}


#pragma mark - Getter
- (NSMutableArray<QX9_GCReportModel_MY7 *> *)data {
    if (!_data) {
        _data = NSMutableArray.array;
    }
    return _data;
}


#pragma mark - 数据
- (void)getReportData {
    __weak typeof(self) weakSelf = self;

    [[[[[self.parentViewController.api makeHudOption:(MWProgressHudOptionAll)] makeDataClass:QX9_GCReportListModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        
        QX9_GCReportListModel_MY7 *data = response.data;
        if (!weakSelf.tableView.nextPosition) {
            [weakSelf.data removeAllObjects];
        }
        if (data.reportRecordItem.count) [weakSelf.data addObjectsFromArray:data.reportRecordItem];
        [weakSelf.tableView setPageStateWithResponseCode:response.code hasData:weakSelf.data.count userInfo:nil];
        [weakSelf.tableView refreshSuccessWithNextPosition:data.nextPos];
        
    }] makeFailureHandler:^(MWResponseModel *response) {
        [weakSelf.tableView setPageStateWithResponseCode:response.code hasData:weakSelf.data.count userInfo:nil];
        [weakSelf.tableView refreshFailure];
    }] getReportListWithPotion:self.tableView.nextPosition type:self.type];
}


#pragma mark - UITableViewDelegate
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.data.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCReportCenterTableViewCell_MY7 *cell = [self.tableView dequeueReusableCellWithIdentifier:@"GCReportCenterTableViewCell"];
    if (!cell) {
        cell = [[QX9_GCReportCenterTableViewCell_MY7 alloc] initWithStyle:(UITableViewCellStyleDefault) reuseIdentifier:@"GCReportCenterTableViewCell"];
    }
    [cell attachData:self.data[indexPath.row] atIndexPath:indexPath];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 225;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    QX9_GCReportDetailViewController_MY7 *detailVc = QX9_GCReportDetailViewController_MY7.new;
    detailVc.data = self.data[indexPath.row];
    [self.navigationController pushViewController:detailVc animated:YES];
}


#pragma mark - MWPageStateDelegate
/// Pagestate按钮点击事件回调
- (void)pageView:(UIView *)pageView btnActionForPageState:(MWPageState)state {
    [self getReportData];
}

@end
