//
//  GCHotChatEnergyRecordView.m
//  GCIM
//
//  Created by pst on 2022/4/13.
//

#import "QX9_GCHotChatEnergyRecordView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCHotChatEnergyRecordTableViewCell_MY7.h"
#import "QX9_GCHotChatEnergyRecordModel_MY7.h"
#import <GCPublic/GCDataSource.h>

@interface QX9_GCHotChatEnergyRecordView_MY7()<UITableViewDelegate,UITableViewDataSource>
/* 背景图 */
@property(nonatomic,strong)UIImageView *bgImg;
/* 标题 */
@property(nonatomic,strong)UILabel *titLab;
/* 列表 */
@property(nonatomic,strong)UITableView *tableView;
/* 关闭按钮 */
@property(nonatomic,strong)UIButton *closeBtn;
/* 空数据 */
@property(nonatomic,strong)UIButton *emptyBtn;
/// 数据源
@property (nonatomic, strong) NSMutableArray * dataArr;


@end
@implementation QX9_GCHotChatEnergyRecordView_MY7


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}
#pragma mark - UI

-(void)configSubview{
    // 请求接口数据
    [self getNetDataWithIsLoadNext:NO];
    // 背景图 315 * 368
    CGFloat width = Screen_W - 30 * 2;
    [self addSubview:self.bgImg];
    [self.bgImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(width);
        make.height.mas_equalTo(width * (368.0/315.0));
        make.centerX.offset(0);
        make.top.offset(0);
    }];
    // 关闭按钮
    [self addSubview:self.closeBtn];
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(36);
        make.top.equalTo(self.bgImg.mas_bottom).mas_offset(9);
        make.centerX.offset(0);
    }];
    // 标题
    [self.bgImg addSubview:self.titLab];
    [self.titLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(26);
        make.top.mas_equalTo(14);
        make.height.mas_equalTo(30);
        make.right.mas_equalTo(-26);
    }];
    // 列表
    [self.bgImg addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.equalTo(self.bgImg);
        make.top.mas_equalTo(50);
    }];
    // 空页面
    [self.bgImg addSubview:self.emptyBtn];
    [self.emptyBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(116, 116));
        make.center.equalTo(self.bgImg);
    }];
    [self.emptyBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:0];
}

#pragma mark - lazy
-(UIImageView *)bgImg{
    if (!_bgImg) {
        _bgImg = [[UIImageView alloc] init];
        _bgImg.userInteractionEnabled = YES;
        _bgImg.contentMode = UIViewContentModeScaleAspectFill;
        _bgImg.image = [GCIMModuleService imageNamed:@"hotchat_energy_list_bg"];
    }
    return _bgImg;
}
-(UIButton *)closeBtn{
    if (!_closeBtn) {
        _closeBtn = [UIButton new];
        [_closeBtn setImage:[GCIMModuleService imageNamed:@"hotchat_energy_close"] forState:0];
        [_closeBtn addTarget:self action:@selector(closeClicked:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _closeBtn;
}
-(UILabel *)titLab{
    if (!_titLab) {
        _titLab = [UILabel new];
        _titLab.textColor = UIColor.whiteColor;
        _titLab.font = GCFont_Semibold(20);
        _titLab.text = @"能量记录";
    }
    return _titLab;
}
- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.backgroundColor = UIColor.clearColor;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.sectionHeaderHeight = 0.001;
        _tableView.sectionFooterHeight = 0.001;
        _tableView.showsVerticalScrollIndicator = NO;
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
        _tableView.contentInset = UIEdgeInsetsMake(0, 0, 36, 0);
        WeakSelf(self);
        [self.tableView attachRefreshHeaderBlock:^{
            StrongSelf(self);
            [self getNetDataWithIsLoadNext:NO];
        }];
        [self.tableView attachRefreshFooterBlock:^{
            StrongSelf(self);
            [self getNetDataWithIsLoadNext:YES];
        }];
    }
    return _tableView;
}
-(UIButton *)emptyBtn{
    if (!_emptyBtn) {
        _emptyBtn = [UIButton new];
        [_emptyBtn setTitle:@"暂无能量记录" forState:UIControlStateNormal];
        [_emptyBtn setTitleColor:GCColorFromString(@"DBDBDD") forState:UIControlStateNormal];
        _emptyBtn.titleLabel.font = GCFont_Regular(14);
        _emptyBtn.enabled = NO;
        _emptyBtn.hidden = YES;
        [_emptyBtn setImage:[GCIMModuleService imageNamed:@"hotchat_energy_list_empty"] forState:0];
    }
    return _emptyBtn;
}
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}
#pragma mark -TableView DataSource Delegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *CellIdentifier = @"GCHotChatEnergyRecordTableViewCell";
    QX9_GCHotChatEnergyRecordTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[QX9_GCHotChatEnergyRecordTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryType = UITableViewCellAccessoryNone;
    QX9_GCHotChatEnergyRecordModel_MY7 *model = self.dataArr[indexPath.row];
    [cell setDataWithModel:model];
    return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 70;
}
#pragma mark - event

// 关闭
-(void)closeClicked:(UIButton *)button{
    !self.closeActionHandler ?: self.closeActionHandler();
}
#pragma mark - 接口

/// 请求能量记录接口
/// @param isLoadNext 是否为加载更多
- (void)getNetDataWithIsLoadNext:(BOOL)isLoadNext{
    WeakSelf(self);
    [[[[[GCApi new] makeHudOption:MWProgressHudOptionNone]makeDataClass:GCHotChatEnergyRecordListModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            StrongSelf(self);
            GCHotChatEnergyRecordListModel *model = response.data;
            if (!isLoadNext) {
                [self.dataArr removeAllObjects];
            }
            [self.dataArr addObjectsFromArray:model.energyRecord];
            [self.tableView refreshSuccessWithHasNextPage:model.hasNext];
            
            if (model.hasNext) {
                [self.tableView refreshSuccessWithNextPosition:model.nextPos];
            }
            else{
                [self.tableView refreshSuccessWithNextPosition:0];
            }
            
            [self.tableView reloadData];
            
        }
        else{
            [self.tableView refreshFailure];
        }
        // 空页面
        self.emptyBtn.hidden = self.dataArr.count;
            
    }]getEnergyRecordWithPos:self.tableView.nextPosition size:20] ;
}

@end
