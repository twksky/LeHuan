//
//  QX9_GCWithdrawalRecordListViewController_MY7.m
//  GCMine
//
//  Created by Apple on 2023/6/8.
//

#import "QX9_GCWithdrawalRecordListViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCWithdrawRecordCell_MY7.h"
#import <GCPublic/GCDataSource.h>

@interface QX9_GCWithdrawalRecordListViewController_MY7 ()

@property (nonatomic, strong) NSMutableArray <QX9_GCWithdrawRecordModel_MY7 *> * dataArr;

@property (nonatomic, strong) UILabel *noticeLabel;
@end

@implementation QX9_GCWithdrawalRecordListViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self setupUI];
    [self setDataIsNext:NO];
    
    
}

#pragma mark- initUI
//初始化UI
- (void)setupUI {
    
    self.title = @"提现记录";
    self.view.backgroundColor = [UIColor whiteColor];
    [self initNavigationItemWithTitle:@"提现记录" backgroundColor:[UIColor whiteColor] showLine:NO];
    
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - NaviBar_H - SafeArea_H-25);
    }];
    [self.view addSubview:self.noticeLabel];
    
    [self.noticeLabel  mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.view);
        make.top.equalTo(_tableView.mas_bottom);
        make.height.equalTo(@(25));
    }];
    
   // _tableView.estimatedRowHeight = 60;
    _tableView.rowHeight = 65;
    [_tableView registerClass:QX9_GCWithdrawRecordCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCWithdrawRecordCell_MY7.class)];
    
    WeakSelf(self);
//    [self.tableView attachRefreshFooterBlock:^{
//       // StrongSelf(self);
//       // [self setDataIsNext:YES];
//    }];

    [self.tableView attachRefreshHeaderBlock:^{
        StrongSelf(self);
        self.tableView.nextPosition = 0;
        //[self setDataIsNext:NO];
        [self setDataIsNext:NO];
    }];

    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.makePageState(MWPageStateEmptyData).image([GCModuleService imageNamed:@"pagestate_emptyGray"]).offset(CGPointMake(0, -80))
        .btnAction(^(MWPageState state) {
            
        });
    // 设置无网络界面
    self.tableView.makePageState(MWPageStateNetworkUnreachable)
        .btnAction(^(MWPageState state) {
           // StrongSelf(self);
            [self setDataIsNext:NO];
        });
    
}

#pragma mark- data

/// 获取数据
/// @param isNext 是否下一页
- (void)setDataIsNext:(BOOL)isNext {
    
    if (!isNext) {
        self.tableView.nextPosition = 0;
    }
    
    
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        [self.tableView refreshSuccessWithHasNextPage:NO];
        if(!response.isSuccess) return;
        
        if(![response.data isKindOfClass:[NSArray class]]) return;
        
        NSArray *list = [NSArray yy_modelArrayWithClass:QX9_GCWithdrawRecordModel_MY7.class json:response.data];
        
        [self.dataArr removeAllObjects];
        [self.dataArr addObjectsFromArray:list];
        [self.tableView reloadData];
        
        
    }]getWithDrawRecordList:self.tableView.nextPosition limit:10000];
    
   
   
}

#pragma mark - UITableViewDelegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {

    
    QX9_GCWithdrawRecordCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCWithdrawRecordCell_MY7.class) forIndexPath:indexPath];
    QX9_GCWithdrawRecordModel_MY7 * item = self.dataArr[indexPath.row];
    [cell updateItem:item];
    
    return cell;
    
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSString *msg = [self statusMessage:self.dataArr[indexPath.row]];
    [MWAlerter alertTitle:@"提示" msg:msg leftTitle:nil leftAction:^(MWAlerter *alerter) {
        
    } rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
        
    } hideWhenTouchOutside:YES];
}

- (NSString *)statusMessage:(QX9_GCWithdrawRecordModel_MY7 *)item
{
    NSString *msg = [NSString stringWithFormat: @"提现方式: %@\n",item.costWay];
    
    msg = [NSString stringWithFormat:@"%@提现账户: %@\n",msg,item.account];
    msg = [NSString stringWithFormat:@"%@提现状态: %@\n",msg,[item recordStatus]];
    if(item.message && item.message.length){
        msg = [NSString stringWithFormat:@"%@原因: %@",msg,item.message];
    }
    
    return msg;
}

#pragma mark- tableV headView Custom

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0.00001f;
}
- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 0.00001f;
}


#pragma mark- Setting Getting
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

- (UILabel *)noticeLabel
{
    if(!_noticeLabel){
        _noticeLabel = UILabel.new;
        _noticeLabel.textColor = GCColor_Text4;
        _noticeLabel.textAlignment = NSTextAlignmentCenter;
        _noticeLabel.font = GCFont_Regular(14);
        _noticeLabel.text = @"仅展示最近15天的提现记录";
    }
    return _noticeLabel;
}

@end
