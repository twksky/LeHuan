//
//  GCBlackListSubViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/27.
//

#import "QX9_GCBlackListSubViewController_MY7.h"
#import "GCPublic.h"
#import "QX9_GCBlackCell_MY7.h"
#import "QX9_GCBlackUserListModel_MY7.h"

#import "QX9_GCOtherPersonPageViewController_MY7.h"

@interface QX9_GCBlackListSubViewController_MY7 ()

@property (nonatomic, strong) NSMutableArray <GCBlackUserItem *> * dataArr;


@end

@implementation QX9_GCBlackListSubViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    
    [self setupUI];
    [self setDataIsNext:NO];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    
}
#pragma mark- SetData
- (void)setDataIsNext:(BOOL)isNext {
    
    if (!isNext) {
        self.tableView.nextPosition = 0;
        MWCache.blockUserIds = [[NSMutableArray alloc] init];
    }
    
    __weak typeof(self) weakSelf = self;
    [[[self.api makeDataClass:[QX9_GCBlackUserListModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            QX9_GCBlackUserListModel_MY7 * listModel = [QX9_GCBlackUserListModel_MY7 yy_modelWithJSON:response.responseObject];
            
            [weakSelf.tableView refreshSuccessWithHasNextPage:listModel.hasNext];
            weakSelf.tableView.nextPosition = listModel.nextPos;
            
            if (isNext) {
                [weakSelf.dataArr addObjectsFromArray:listModel.items];
            } else {
                
                [weakSelf.dataArr removeAllObjects];
                [weakSelf.dataArr addObjectsFromArray:listModel.items];
            }
            
            [listModel.items enumerateObjectsUsingBlock:^(GCBlackUserItem * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                if (![MWCache.blockUserIds containsObject:@(obj.user.userId)]) {
                    [MWCache.blockUserIds addObject:@(obj.user.userId)];
                }
            }];
            
            [weakSelf.tableView reloadData];
        } else {
            [weakSelf.tableView refreshFailure];
        }
        
    }] getBlockListWithPos:self.tableView.nextPosition size:30];
}
#pragma mark- initUI
//初始化UI
- (void)setupUI {

    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - NaviBar_H);
    }];
    _tableView.estimatedRowHeight = 45;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    [self setExtraCellLineHidden:_tableView];
    
    __weak typeof(self) weakSelf = self;
    [_tableView attachRefreshHeaderBlock:^{
        [weakSelf setDataIsNext:NO];
    }];
    [_tableView attachRefreshFooterBlock:^{
        [weakSelf setDataIsNext:YES];
    }];
    
    self.tableView.updatePageStateWhenReload = YES;
      self.tableView.makePageState(MWPageStateEmptyData).image([UIImage imageNamed:@"pagestate_emptyGray"]).offset(CGPointMake(0, -80))
          .btnAction(^(MWPageState state) {
              
          });
      // 设置无网络界面
      self.tableView.makePageState(MWPageStateNetworkUnreachable)
          .btnAction(^(MWPageState state) {
              [weakSelf setDataIsNext:NO];
          });

}

#pragma mark -TableView DataSource
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *CellIdentifierGCBlackCell = @"GCBlackCell";
    
    QX9_GCBlackCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierGCBlackCell];
    if (cell == nil) {
        
        cell = [[QX9_GCBlackCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierGCBlackCell];
    }
    
    GCBlackUserItem * item = self.dataArr[indexPath.row];
    [cell setCellData:item];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryType = UITableViewCellAccessoryNone;
    return cell;
    
}

#pragma mark TableView Delegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    //点击cell操作
    GCBlackUserItem * item = self.dataArr[indexPath.row];
    QX9_GCOtherPersonPageViewController_MY7 * vc = [[QX9_GCOtherPersonPageViewController_MY7 alloc] initWithUserId:item.user.userId];
    [vc setRemoveBlockBlk:^{
       //移除黑名单 刷新页面
        [self setDataIsNext:NO];
    }];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)setExtraCellLineHidden: (UITableView *)tableView{
    //隐藏多余的cell分割线
    UIView *view =[ [UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
    //    [tableView setTableHeaderView:view];
    
}

#pragma mark- Event

#pragma mark- Setting Getting
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

@end
