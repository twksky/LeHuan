//
//  GCExchangeRecordViewController.m
//  GCMine
//
//  Created by Yufei on 2022/2/23.
//

#import "QX9_GCExchangeRecordViewController_MY7.h"

#import <GCPublic/GCPublic.h>

#import "QX9_GCExchangeRecordCell_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>
#import "TCYGCWithdrawCashRecordView.h"
#import <YYCategories/YYCategoriesMacro.h>

@interface QX9_GCExchangeRecordViewController_MY7 ()
{
    
}
@property (nonatomic, strong) NSMutableArray <NSArray *> * dataArr;

/** 缓存每次接口返回的每一页未排序的数组数据 */
@property (nonatomic, strong) NSMutableArray *tempArr;
/** 缓存每次接口返回的每一页排好序的数组数据 */
@property (nonatomic, strong) NSMutableArray * tempHasOrderArr;



@end

@implementation QX9_GCExchangeRecordViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self setupUI];
    [self setDataIsNext:NO];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];

}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    
}
#pragma mark- data

/// 获取数据
/// @param isNext 是否下一页
- (void)setDataIsNext:(BOOL)isNext {
    
    if (!isNext) {
        self.tableView.nextPosition = 0;
    }
    
    WeakSelf(self);
    [[[self.api makeDataClass:[QX9_GCPointRecordModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            QX9_GCPointRecordModel_MY7 * model = response.data;
            [self.tableView refreshSuccessWithHasNextPage:model.hasNext];
            self.tableView.nextPosition = model.nextPos;
            
            if (!isNext) {
                [self.tempArr removeAllObjects];
                [self.dataArr removeAllObjects];
            }
            [self assembleDataWithArr:model.records];
            [self.tableView reloadData];
        } else {
            MWToast.show(response.msg);
            [self.tableView refreshFailure];
        }
    }] getPointHisWithPos:self.tableView.nextPosition size:20];
   
}

/// 数据日期分组
- (void)assembleDataWithArr:(NSArray *)arr {

    [self.tempArr addObjectsFromArray:arr];
    
    // 2、排序
    self.tempHasOrderArr = [self descTimeWithModelArr:self.tempArr];
    // 3、按照日期分组并排序
    self.dataArr = [self groupAndOrderWithArrs:self.tempHasOrderArr];

    
}
// 数组按照时间降序
-(NSMutableArray *)descTimeWithModelArr:(NSMutableArray *)modelArr{
    NSMutableArray *resultArr = [NSMutableArray new];
    [resultArr addObjectsFromArray: [modelArr sortedArrayUsingComparator:^NSComparisonResult(id obj1, id obj2) {
                  
        QX9_GCPointRecordItem_MY7 *pModel1 = obj1;
        QX9_GCPointRecordItem_MY7 *pModel2 = obj2;

          if (pModel1.time < pModel2.time) {
              return NSOrderedDescending;//降序
          }else if (pModel1.time > pModel2.time) {
              return NSOrderedAscending;//升序
          }else{
              return NSOrderedSame;//相等
          }
      }]];
    return resultArr;
}

// 按日期分组并排序(分组的排序)，分组中的数据已有序
-(NSMutableArray *)groupAndOrderWithArrs:(NSMutableArray *)orderArr{
    
    __block NSMutableArray *groupArr = [NSMutableArray new];
    __block NSMutableArray *resultArr = [NSMutableArray new];
    // 2、添加自定义日期字段
    for (QX9_GCPointRecordItem_MY7 *model in orderArr) {
    
        model.dateString = [NSDate  timeWithTimestamp:model.time/1000 formate:@"yyyy-MM-dd"];
        
    }
    // 3、分组（注：set为无序，要先分组，在排序）
    NSMutableSet *set = [NSMutableSet set];
    //利用set不重复的特性,得到有多少组,根据model中的dateString字段
    [orderArr enumerateObjectsUsingBlock:^(QX9_GCPointRecordItem_MY7 * _Nonnull model, NSUInteger idx, BOOL * _Nonnull stop) {
        [set addObject:model.dateString];
    }];
    //接下来需要用到NSPredicate语法进行筛选
    [set enumerateObjectsUsingBlock:^(NSString * _Nonnull dateString, BOOL * _Nonnull stop) {
        NSPredicate *predicate = [NSPredicate predicateWithFormat:@"dateString = %@", dateString];
        NSMutableArray *tempArr = [NSMutableArray arrayWithArray:[orderArr filteredArrayUsingPredicate:predicate]];
        [groupArr addObject:tempArr];
    }];
    // 4、在排序
    [resultArr addObjectsFromArray: [groupArr sortedArrayUsingComparator:^NSComparisonResult(id obj1, id obj2) {
        NSMutableArray *arr1 = obj1;
        NSMutableArray *arr2 = obj2;
        QX9_GCPointRecordItem_MY7 *pModel1 = [arr1 firstObject];
        QX9_GCPointRecordItem_MY7 *pModel2 = [arr2 firstObject];

          if (pModel1.time < pModel2.time) {
              return NSOrderedDescending;//降序
          }else if (pModel1.time > pModel2.time) {
              return NSOrderedAscending;//升序
          }else{
              return NSOrderedSame;//相等
          }
      }]];

    return resultArr;
}

#pragma mark- initUI
//初始化UI
- (void)setupUI {
    
    self.title = @"积分清单";
    self.view.backgroundColor = [UIColor whiteColor];
    [self initNavigationItemWithTitle:@"积分清单" backgroundColor:[UIColor whiteColor] showLine:NO];
    
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - NaviBar_H - SafeArea_H);
    }];
    _tableView.estimatedRowHeight = 60;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    
    WeakSelf(self);
    [self.tableView attachRefreshFooterBlock:^{
        StrongSelf(self);
        [self setDataIsNext:YES];
    }];

    [self.tableView attachRefreshHeaderBlock:^{
        StrongSelf(self);
        self.tableView.nextPosition = 0;
        [self setDataIsNext:NO];
    }];

    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.makePageState(MWPageStateEmptyData).image([GCModuleService imageNamed:@"pagestate_emptyGray"]).offset(CGPointMake(0, -80))
        .btnAction(^(MWPageState state) {
            
        });
    // 设置无网络界面
    self.tableView.makePageState(MWPageStateNetworkUnreachable)
        .btnAction(^(MWPageState state) {
            StrongSelf(self);
            [self setDataIsNext:NO];
        });
    
}

/// 显示提现详情
- (void)showRecordDetail:(NSString *)recordId {
    @weakify(self);
    [[[[[self.api makeDataClass:QX9_GCWithdrawalModel_MY7.class] makeHudOption:MWProgressHudOptionOnlyHud] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        QX9_GCWithdrawalModel_MY7 *model = (QX9_GCWithdrawalModel_MY7 *)response.data;
        GCWithdrawCashRecordViewModel *viewModel = [[GCWithdrawCashRecordViewModel alloc] init];
        [viewModel setupDataWithModel:model];
        GCWithdrawCashRecordView *view = [[GCWithdrawCashRecordView alloc] initWithFrame:CGRectMake(0, 0, 315, [viewModel contentHeight])];
        view.viewModel = viewModel;
        MWAlerter *alerter = [MWAlerter alertCustomView:view alertOption:MWAlerterOptionCenter hideWhenTouchOutside:YES];
        @weakify(alerter);
        viewModel.closeHandler = ^{
            @strongify(alerter);
            [alerter hide];
        };
    }] makeFailureHandler:^(MWResponseModel *response) {
        MWToast.show(response.msg);
    }] getWithdrawDetailWithRecordId:recordId.longLongValue];
}

#pragma mark -TableView DataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.dataArr.count;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr[section].count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *CellIdentifier = @"GCExchangeRecordCell";
    
    QX9_GCExchangeRecordCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        
        cell = [[QX9_GCExchangeRecordCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
    }
    [cell setCellData:self.dataArr[indexPath.section][indexPath.row]];
    WeakSelf(self);
    [cell setGoUserInfoBlk:^(int64_t userId) {
        //去用户详情
        UIViewController * userInfoVc = [GCMineModuleService getUserInfoViewController:userId withFromType:GCUserDetailFromTypeNone];
        [weakself.navigationController pushViewController:userInfoVc animated:YES];
    }];
    
    cell.showRecordDetailHandler = ^(NSString * _Nonnull recordId) {
        [weakself showRecordDetail:recordId];
    };
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryType = UITableViewCellAccessoryNone;
    return cell;
    
}

#pragma mark TableView Delegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    //点击cell操作
}

- (void)setExtraCellLineHidden: (UITableView *)tableView{
    //隐藏多余的cell分割线
    UIView *view =[ [UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
    //    [tableView setTableHeaderView:view];
    
}

#pragma mark- tableV headView Custom
- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    
    UIView * headView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 30)];
    headView.backgroundColor = GCColor_Background;
    UILabel * desLab = [[UILabel alloc] initWithFrame:CGRectMake(16, 0, Screen_W - 16, 30)];
    
    QX9_GCPointRecordItem_MY7 * item = [self.dataArr[section] firstObject];
    desLab.text = item.dateString;
    desLab.textColor = GCColor_Text4;
    desLab.font = GCFont_Regular(12);
    [headView addSubview:desLab];
    

    return headView;
    
    
}
- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 30;
}
- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 0.00001f;
}


#pragma mark- Event

#pragma mark- Setting Getting
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

// 接口返回的未排序数组
-(NSMutableArray *)tempArr{
    if (!_tempArr) {
        _tempArr = [NSMutableArray new];
    }
    return _tempArr;
}

// 接口返回的排好序的数组
-(NSMutableArray *)tempHasOrderArr{
    if (!_tempHasOrderArr) {
        _tempHasOrderArr = [NSMutableArray new];
    }
    return _tempHasOrderArr;
}


@end
