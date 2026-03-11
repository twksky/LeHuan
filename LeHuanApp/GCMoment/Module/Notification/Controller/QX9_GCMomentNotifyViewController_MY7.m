//
//  GCMomentNotifyViewController.m
//  Pods
//
//  Created by HuanZheng on 2022/2/22.
//

#import "QX9_GCMomentNotifyViewController_MY7.h"
#import "GCPublic.h"
#import "YYCategoriesMacro.h"
#import "QX9_GCMomentPublishManager_MY7.h"
#import "QX9_GCMomentNotificationCell_MY7.h"
#import "GCApi+Moment.h"

#import "QX9_GCMomentDetailViewController_MY7.h"
#import "GCMomentSyncCenter.h"

@interface QX9_GCMomentNotifyViewController_MY7 ()<MWPageStateDelegate>
//数据源
@property (nonatomic, strong) NSMutableArray *dataSource;
@end

@implementation QX9_GCMomentNotifyViewController_MY7

- (void)dealloc {
    [[GCMomentSyncCenter shareInstance] removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

/// view布局相关初始化
- (void)setupViews {
    self.view.backgroundColor = UIColor.whiteColor;
    UIImage *bcImage = [UIImage mwui_imageWithGradientColors:@[KMainColor,KMainColor] type:MWUIImageGradientTypeVertical locations:nil size:CGSizeMake(220, 40) cornerRadiusArray:@[@20,@20,@20,@20]];
    @weakify(self);
    self.tableView.makePageState(MWPageStateEmptyData).font(Fnt(14))
        .titleColor(GCColor_Text4).title(@"暂无通知，快去发一条动态吧")
        .image([UIImage imageNamed:@"moment_icon_list_empty_1"])
        .btnSize(CGSizeMake(157, 40))
        .btnTitle(@"发布动态")
        .btnBackgroundImage(bcImage)
        .btnTitleFont(Fnt(16))
        .btnTitleColor(UIColor.whiteColor)
        .btnCornerRadius(20);
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 50)];
    [self.tableView registerClass:[QX9_GCMomentNotificationCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCMomentNotificationCell_MY7.class)];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(NaviBar_H);
        make.left.right.bottom.mas_equalTo(0);
    }];
    [self.tableView attachRefreshHeaderBlock:^{
        @strongify(self);
        [self getNetData:NO];
    }];
    [self fmakeTfunc:@"动态通知"];
}

/// 数据相关初始化
- (void)bindData {
    [self getNetData:NO];
    @weakify(self);
    [[GCMomentSyncCenter shareInstance] registerObserver:self changeHandler:^(GCMomentSyncEvent event, int64_t uid, NSUInteger num, BOOL state) {
        @strongify(self);
        if (event != GCMomentSyncEventDelete) {
            return;
        }
        [self.dataSource enumerateObjectsUsingBlock:^(QX9_GCMomentNotificationModel_MY7*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if (obj.moment.momentId == uid) {
                obj.moment.status = GCMomentStatusDelete;
            }
        }];
    }];
}

/// 获取接口数据
- (void)getNetData:(BOOL)isLoadNext {
    if (!isLoadNext) {
        self.tableView.nextPosition = 0;
    }
    @weakify(self);
    [[[[self.api makeDataClass:GCMomentNotificationListModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        GCMomentNotificationListModel *model = [GCMomentNotificationListModel yy_modelWithJSON:response.responseObject];
        if (!isLoadNext) {
            [self.dataSource removeAllObjects];
        }
        [self.dataSource addObjectsFromArray:model.items];
        if (model.hasNext) {
            [self addTableViewRefreshFooter];
        }
        [self.tableView refreshSuccessWithNextPosition:model.nextPos];
        [self.tableView setPageStateWithResponseCode:response.code hasData:self.dataSource.count userInfo:nil];
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        [self.tableView refreshFailure];
        [self.tableView setPageStateWithResponseCode:response.code hasData:self.dataSource.count userInfo:nil];
    }] getMomentNotifyListWithPos:self.tableView.nextPosition size:20];
}

/// 添加加载更多
- (void)addTableViewRefreshFooter {
    @weakify(self);
    [self.tableView attachRefreshFooterBlock:^{
        @strongify(self);
        [self getNetData:YES];
    }];
}

#pragma mark - MWPageStateDelegate

- (void)pageView:(UIView *)pageView btnActionForPageState:(MWPageState)state {
    if (state == MWPageStateEmptyData) {
        [[QX9_GCMomentPublishManager_MY7 shareInstance] startByPickImagesFromVC:self];
    } else {
        [self getNetData:NO];
    }
}

#pragma mark - UITableViewDataSource && UITableViewDelegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.dataSource.count <= indexPath.row) {
        return UITableViewCell.new;
    }
    QX9_GCMomentNotificationModel_MY7 *model = [self.dataSource objectAtIndex:indexPath.row];
    QX9_GCMomentNotificationCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCMomentNotificationCell_MY7.class) forIndexPath:indexPath];
    [cell reloadCellWithModel:model];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewAutomaticDimension;
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 73.f;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.15 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [tableView deselectRowAtIndexPath:indexPath animated:YES];
    });
    if (self.dataSource.count <= indexPath.row) {
        return;
    }
    QX9_GCMomentNotificationModel_MY7 *model = [self.dataSource objectAtIndex:indexPath.row];
    if (model.moment.status == GCMomentStatusDelete) {
        [Global_lh_Current_VC.view showmsg:@"该动态已删除"];
        return;
    }
    QX9_GCMomentDetailViewController_MY7 *ctl = [[QX9_GCMomentDetailViewController_MY7 alloc] init];
    ctl.moment = model.moment;
    [self.navigationController pushViewController:ctl animated:YES];
}

#pragma mark - Getter

- (NSMutableArray *)dataSource {
    if (!_dataSource) {
        _dataSource = [NSMutableArray array];
    }
    return _dataSource;
}

@end
