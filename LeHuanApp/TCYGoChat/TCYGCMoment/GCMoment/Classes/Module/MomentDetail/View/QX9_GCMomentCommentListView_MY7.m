//
//  GCMomentCommentListView.m
//  Pods
//
//  Created by HuanZheng on 2022/2/15.
//

#import "QX9_GCMomentCommentListView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCApi+Moment.h>
#import <YYCategories/YYCategoriesMacro.h>
#import "TCYGCMomentCommentListModel.h"
#import "QX9_GCMomentCommentCell_MY7.h"

@interface QX9_GCMomentCommentListView_MY7 ()<UITableViewDelegate, UITableViewDataSource>
//数据表
@property (nonatomic, strong) UITableView *tableView;
//没有更多数据了
@property (nonatomic, assign) BOOL hasNoMoreData;
@end

@implementation QX9_GCMomentCommentListView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.tableView];
        [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
        self.tableView.updatePageStateWhenReload = YES;
        self.tableView.makePageState(MWPageStateEmptyData).imageSize(CGSizeMake(129, 129))
            .image([GCMomentModuleService imageNamed:@"moment_icon_comment_empty"])
            .offset(CGPointMake(0, -170))
            .title(@"还没有评论哦，来当一个吃螃蟹的人吧")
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

/// 删除评论
- (void)deleteComentWithModel:(QX9_GCMomentCommentModel_MY7 *)model {
    [self.dataSource removeObject:model];
    [self.tableView reloadData];
}

#pragma mark - Private

- (void)getNetData:(BOOL)isLoadNext {
    if (!isLoadNext) {
        self.tableView.nextPosition = 0;
    }
    @weakify(self);
    [[[[self.api makeDataClass:GCMomentCommentListModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        GCMomentCommentListModel *listModel = (GCMomentCommentListModel *)response.data;
        if (!isLoadNext) {
            [self.dataSource removeAllObjects];
        }
        [self.dataSource addObjectsFromArray:listModel.items];
        [self.tableView refreshSuccessWithNextPosition:listModel.nextPos];
        if (listModel.hasNext) {
            [self addTableViewRefreshFooter];
        }
        if (!isLoadNext) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                if (self.dataSource.count == 0) {
                    return;
                }
                NSIndexPath *indexPath = [NSIndexPath indexPathForRow:0 inSection:0];
                [self.tableView scrollToRowAtIndexPath:indexPath atScrollPosition:UITableViewScrollPositionTop animated:YES];
            });
        }
        self.hasNoMoreData = !listModel.hasNext;
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        [self.tableView refreshFailure];
    }] getMomentCommentListWithPos:self.tableView.nextPosition size:20 momentId:self.momentId];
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
    QX9_GCMomentCommentModel_MY7 *model = [self.dataSource objectAtIndex:indexPath.row];
    if (self.hasNoMoreData && indexPath.row == self.dataSource.count-1) {
        model.isSofa = YES;
    }
    if (model.userId == self.userId) {
        model.isSelf = YES;
    }
    QX9_GCMomentCommentCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCMomentCommentCell_MY7.class)];
    [cell reloadCellWithModel:model];
    @weakify(self);
    cell.longPressHandler = ^{
        @strongify(self);
        !self.longPressRowHandler ?: self.longPressRowHandler(model);
    };
    cell.avatarClickHandler = ^{
        @strongify(self);
        !self.avatarClickHandler ?: self.avatarClickHandler(model);
    };
    cell.highlightTextClickHandler = ^{
        @strongify(self);
        !self.replyNameClickHandler ?: self.replyNameClickHandler(model);
    };
    return cell;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 63.f;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [tableView deselectRowAtIndexPath:indexPath animated:YES];
    });
    if (indexPath.row >= self.dataSource.count) {
        return;
    }
    QX9_GCMomentCommentModel_MY7 *model = [self.dataSource objectAtIndex:indexPath.row];
    !self.didSelectRowHandler ?: self.didSelectRowHandler(model);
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
        [_tableView registerClass:[QX9_GCMomentCommentCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCMomentCommentCell_MY7.class)];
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
