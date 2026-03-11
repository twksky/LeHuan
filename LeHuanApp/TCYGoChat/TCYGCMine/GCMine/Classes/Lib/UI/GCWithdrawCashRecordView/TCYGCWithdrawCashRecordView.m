//
//  GCWithdrawCashRecordView.m
//  GCMine
//
//  Created by HuanZheng on 2022/6/10.
//

#import "TCYGCWithdrawCashRecordView.h"
#import "TCYGCWithdrawCashRecordCell.h"
#import <GCPublic/GCPublic.h>
#import "TCYGCWithdrawCashRecordHeader.h"

@interface TCYGCWithdrawCashRecordView()<UITableViewDelegate, UITableViewDataSource>
//背景图
@property (nonatomic, strong) UIImageView *bgView;
//头部部分
@property (nonatomic, strong) UIView *headerView;
//标题
@property (nonatomic, strong) UILabel *titleLabel;
//副标题
@property (nonatomic, strong) UILabel *subLabel;
//关闭按钮
@property (nonatomic, strong) UIButton *closeBtn;
//表
@property (nonatomic, strong) UITableView *tableView;
@end

@implementation TCYGCWithdrawCashRecordView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
        self.layer.masksToBounds = YES;
        self.layer.cornerRadius = 18.f;
        [self addSubview:self.bgView];
        [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
        [self addSubview:self.tableView];
        [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.left.right.mas_equalTo(0);
            make.bottom.mas_equalTo(-16);
        }];
        
        [self addSubview:self.closeBtn];
        [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(30, 30));
            make.top.mas_equalTo(16);
            make.right.mas_equalTo(-14);
        }];
    }
    return self;
}

- (void)setViewModel:(GCWithdrawCashRecordViewModel *)viewModel {
    _viewModel = viewModel;
    self.titleLabel.text = viewModel.title;
    self.subLabel.text = viewModel.subTitle;
    [self.tableView reloadData];
}

- (void)closeAction {
    !self.viewModel.closeHandler ?: self.viewModel.closeHandler();
}

#pragma mark - UITableViewDelegate && UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (self.viewModel.successDataSource.count && self.viewModel.failDataSource.count) {
        return 2;
    }
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0 && self.viewModel.successDataSource.count) {
        return self.viewModel.successDataSource.count;
    } else {
        return self.viewModel.failDataSource.count;
    }
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    GCWithdrawCashRecordHeader *header = [self.tableView dequeueReusableHeaderFooterViewWithIdentifier:NSStringFromClass(GCWithdrawCashRecordHeader.class)];
    [header reloadWithType:(section == 0 && self.viewModel.successDataSource.count) ? GCWithdrawCashHeaderTypeSuccess : GCWithdrawCashHeaderTypeFail];
    return header;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    GCWithdrawCashRecordCellItem *item;
    if (indexPath.section == 0 && self.viewModel.successDataSource.count) {
        item = self.viewModel.successDataSource[indexPath.row];
    } else {
        item = self.viewModel.failDataSource[indexPath.row];
    }
    GCWithdrawCashRecordCell *cell = [self.tableView dequeueReusableCellWithIdentifier:NSStringFromClass(GCWithdrawCashRecordCell.class)];
    [cell reloadCellWithOrderNum:item.orderNum value:item.value time:item.time isLast:item.isLast];
    return cell;
}

- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath {
    cell.backgroundColor = UIColor.clearColor;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 70.f;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 56.f;
}

#pragma mark - Getter

- (UIImageView *)bgView {
    if (!_bgView) {
        _bgView = [[UIImageView alloc] init];
        _bgView.image = [GCMineModuleService imageNamed:@"income_withdraw_bg"];
        _bgView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _bgView;
}

- (UIView *)headerView {
    if (!_headerView) {
        _headerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 315, 68)];
        _headerView.backgroundColor = UIColor.clearColor;
        [_headerView addSubview:self.titleLabel];
        [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.top.mas_equalTo(16);
            make.right.mas_equalTo(-40);
            make.height.mas_equalTo(30);
        }];
        [_headerView addSubview:self.subLabel];
        [self.subLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(46);
            make.right.mas_equalTo(-40);
            make.bottom.mas_equalTo(0);
        }];
    }
    return _headerView;
}

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = GCFont_Medium(24);
        _titleLabel.textColor = GCColor_Text1;
        _titleLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _titleLabel;
}

- (UILabel *)subLabel {
    if (!_subLabel) {
        _subLabel = [[UILabel alloc] init];
        _subLabel.font = GCFont_Regular(14);
        _subLabel.textColor = GCColor_Text2;
        _subLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _subLabel;
}

- (UIButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_closeBtn setImage:[GCMineModuleService imageNamed:@"alertClose"] forState:UIControlStateNormal];
        [_closeBtn setImageEdgeInsets:UIEdgeInsetsMake(2, 2, 2, 2)];
        [_closeBtn addTarget:self action:@selector(closeAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _closeBtn;
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:(CGRectMake(0, 0, 315, 200)) style:UITableViewStyleGrouped];
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.allowsSelection = NO;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.bounces = NO;
        _tableView.sectionHeaderHeight =70;
        _tableView.sectionFooterHeight = 0.001;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 315, 0.001)];
        if (@available(iOS 11.0, *)) {
            _tableView.estimatedRowHeight = 56;
            _tableView.estimatedSectionHeaderHeight = 70;
            _tableView.estimatedSectionFooterHeight = 0;
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
            if (@available(iOS 15.0, *)) {
                _tableView.sectionHeaderTopPadding = 0;
            }
        }
        _tableView.backgroundColor = UIColor.clearColor;
        _tableView.tableHeaderView = self.headerView;
        [_tableView registerClass:GCWithdrawCashRecordCell.class forCellReuseIdentifier:NSStringFromClass(GCWithdrawCashRecordCell.class)];
        [_tableView registerClass:GCWithdrawCashRecordHeader.class forHeaderFooterViewReuseIdentifier:NSStringFromClass(GCWithdrawCashRecordHeader.class)];
    }
    return _tableView;
}

@end
