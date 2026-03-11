//
//  GCMomentPraiseListView.m
//  Pods
//
//  Created by HuanZheng on 2022/2/15.
//

#import "QX9_GCMomentPraiseListView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCMomentPraiseCell_MY7.h"
#import <GCPublic/GCApi+Moment.h>
#import "QX9_GCMomentPraiseListModel_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "NSDate+Extension.h"
#import "MWCache+MemoryAndDisk.h"

@interface QX9_GCMomentPraiseListView_MY7 ()<UITableViewDelegate, UITableViewDataSource>
//表
@property (nonatomic, strong) UITableView *tableView;
//没有更多数据了
@property (nonatomic, assign) BOOL hasNoMoreData;
@end

@implementation QX9_GCMomentPraiseListView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.tableView];
        [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
        self.tableView.updatePageStateWhenReload = YES;
        self.tableView.makePageState(MWPageStateEmptyData).imageSize(CGSizeMake(129, 129))
            .image([GCMomentModuleService imageNamed:@"moment_icon_praise_empty"])
            .offset(CGPointMake(0, -170))
            .title(@"还没有点赞哦，来当一个吃螃蟹的人吧")
            .titleColor([UIColor colorWithHexString:@"#DBDBDD"])
            .font(GCFont_Regular(14));
    }
    return self;
}

#pragma mark - Public

/// 刷新数据
- (void)refreshData {
    [self getNetData:NO];
}

#pragma mark - Private

- (void)getNetData:(BOOL)isLoadNext {
    if (!isLoadNext) {
        self.tableView.nextPosition = 0;
    }
    @weakify(self);
    [[[[self.api makeDataClass:QX9_GCMomentPraiseListModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        QX9_GCMomentPraiseListModel_MY7 *listModel = (QX9_GCMomentPraiseListModel_MY7 *)response.data;
        if (!isLoadNext) {
            [self.dataSource removeAllObjects];
        }
        self.hasNoMoreData = !listModel.hasNext;
        [self.dataSource addObjectsFromArray:listModel.items];
        [self.tableView refreshSuccessWithNextPosition:listModel.nextPos];
        if (listModel.hasNext) {
            [self addTableViewRefreshFooter];
        }
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        [self.tableView refreshFailure];
    }] getMomentPraiseListWithPos:self.tableView.nextPosition size:20 momentId:self.momentId];
}

/// 新增加载更多控件
- (void)addTableViewRefreshFooter {
    @weakify(self);
    [self.tableView attachRefreshFooterBlock:^{
        @strongify(self);
        [self getNetData:YES];
    }];
}

#pragma mark - UITableViewDelegate && UITableViewDataSource

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.dataSource.count) {
        return UITableViewCell.new;
    }
    QX9_GCMomentPraiseModel_MY7 *model = [self.dataSource objectAtIndex:indexPath.row];
    QX9_GCMomentPraiseCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCMomentPraiseCell_MY7.class)];
    NSString *timeStr = [NSDate stringFromTimeInterval:model.timestamp dateFormat:GCDateFormatMomentList];
    BOOL showSofaIcon = NO;
    if (self.hasNoMoreData && indexPath.row == self.dataSource.count-1) {
        showSofaIcon = YES;
    }
    BOOL isSelf = self.userId == model.user.userId;
    BOOL redName = [model.user getRedNameRights];
    [cell reloadCellWithAvatarUrl:model.user.avatar name:model.user.disPlayName timeStr:timeStr showSofaIcon:showSofaIcon isSelf:isSelf showRedName:redName];
    return cell;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 63;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [tableView deselectRowAtIndexPath:indexPath animated:YES];
    });
    if (indexPath.row >= self.dataSource.count) {
        return;
    }
    QX9_GCMomentPraiseModel_MY7 *model = [self.dataSource objectAtIndex:indexPath.row];
    if(model.user.gender == MWCache.user.gender &&
       model.user.userId != MWCache.user.userId){
        MWToast.showMsg(@"不允许查看同性别用户");
        return;
    }
    !self.didSelecRowHandler ?: self.didSelecRowHandler(model.user.userId);
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    if (!self.canScroll) {
        scrollView.contentOffset = CGPointMake(0, 0);
    } else {
        if (scrollView.contentOffset.y <= -5) {
            self.canScroll = NO;
            !self.alreadyScrollTopHandler ?: self.alreadyScrollTopHandler();
        }
    }
}

#pragma mark - Getter

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.sectionHeaderHeight = 0.001;
        _tableView.sectionFooterHeight = 0.001;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 60 + SafeArea_H)];
        if (@available(iOS 11.0, *)) {
            _tableView.estimatedRowHeight = 0;
            _tableView.estimatedSectionHeaderHeight = 0;
            _tableView.estimatedSectionFooterHeight = 0;
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
            if (@available(iOS 15.0, *)) {
                _tableView.sectionHeaderTopPadding = 0;
            }
        }
        [_tableView registerClass:[QX9_GCMomentPraiseCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCMomentPraiseCell_MY7.class)];
    }
    return _tableView;
}

- (NSMutableArray *)dataSource {
    if (!_dataSource) {
        _dataSource = [NSMutableArray array];
    }
    return _dataSource;
}

- (void)setCanScroll:(BOOL)canScroll {
    _canScroll = canScroll;
    if (!self.isHidden && self.tableView.contentSize.height <= self.bounds.size.height) {
        !self.alreadyScrollTopHandler ?: self.alreadyScrollTopHandler();
    }
}

@end
