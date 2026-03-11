//
//  GCSubChatSquareViewController.m
//  GCIM
//
//  Created by Yufei on 2022/2/9.
//

#import "QX9_GCSubChatSquareViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/GCDataSource.h>
#import <AFPageClient/AFPageTableView.h>

#import "QX9_GCChatRoomCell_MY7.h"
#import "QX9_GCChatSquareModel_MY7.h"
#import "QX9_GCChatRoomDetaillViewController_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCFamilyDetailModel.h>

@interface QX9_GCSubChatSquareViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>

///// 列表
//@property (nonatomic, strong) AFPageTableView * tableView;
/// 列表
@property (nonatomic, strong) UITableView * tableView;
/// 数据源
@property (nonatomic, strong) NSMutableArray * dataArr;

/// 显示的类型
@property (nonatomic, assign) GCSubChatSquareType type;

@property (nonatomic, assign) BOOL firstLoadData;

@end

@implementation QX9_GCSubChatSquareViewController_MY7

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (instancetype)initWithType:(GCSubChatSquareType)type {
    if (self = [super init]) {
        self.type = type;
        self.firstLoadData = YES;
    }
    return self;
}

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupView];
    if (self.type == GCSubChatSquareTypeFocusOn) {
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(dataDidChanged) name:GCNotification_DidPayOrCancelAttentionFamily object:nil];
    }
    
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];

}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
#pragma mark- Data

- (void)dataDidChanged {
    [self setupDataIsNext:NO];
}

- (void)loadData {
    if (self.firstLoadData) {
        [self setupDataIsNext:NO];
        self.firstLoadData = NO;
    }
}

/// 设置数据
- (void)setupDataIsNext:(BOOL)isNext {
    
    if (!isNext) {
        self.tableView.nextPosition = 0;
    }
    
    switch (self.type) {
        case GCSubChatSquareTypeSameCity:
        {
            //全部
            WeakSelf(self);
            [[[self.api makeDataClass:[QX9_GCChatSquareModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
                StrongSelf(self);
                if (response.isSuccess) {
                    QX9_GCChatSquareModel_MY7 * model = response.data;
                    [self.tableView refreshSuccessWithHasNextPage:model.hasNext];
                    self.tableView.nextPosition = model.nextPos;
                    if (isNext) {
                        [self.dataArr addObjectsFromArray:model.items];
                    } else {
                        self.dataArr = [NSMutableArray arrayWithArray:model.items];
                    }
                    [self.tableView reloadData];
                } else {
                    [self.tableView refreshFailure];
                }

            }] getAllChatSqualListWithPos:self.tableView.nextPosition size:100];

            
        }
            break;
            
        case GCSubChatSquareTypeRecent:
        {
            //最近访问
            WeakSelf(self);
            [[[self.api makeDataClass:[QX9_GCChatSquareModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
                StrongSelf(self);
                if (response.isSuccess) {
                    QX9_GCChatSquareModel_MY7 * model = response.data;
                    [self.tableView refreshSuccessWithHasNextPage:model.hasNext];
                    self.tableView.nextPosition = model.nextPos;
                    if (isNext) {
                        [self.dataArr addObjectsFromArray:model.items];
                    } else {
                        self.dataArr = [NSMutableArray arrayWithArray:model.items];
                    }
                    [self.tableView reloadData];
                } else {
                    [self.tableView refreshFailure];
                }
                
            }] getCharRoomRecentVisitListWithPos:self.tableView.nextPosition size:20];
        }
            break;
            
        case GCSubChatSquareTypeFocusOn:
        {
            //关注
            WeakSelf(self);
            [[[self.api makeDataClass:[QX9_GCChatSquareModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
                StrongSelf(self);
                if (response.isSuccess) {
                    QX9_GCChatSquareModel_MY7 * model = response.data;
                    [self.tableView refreshSuccessWithHasNextPage:model.hasNext];
                    self.tableView.nextPosition = model.nextPos;
                    if (isNext) {
                        [self.dataArr addObjectsFromArray:model.items];
                    } else {
                        self.dataArr = [NSMutableArray arrayWithArray:model.items];
                    }
                    [self.tableView reloadData];
                } else {
                    [self.tableView refreshFailure];
                }
                
            }] getCharRoomFocusOnListWithPos:self.tableView.nextPosition size:20];
        }
            break;
            
        default:
            break;
    }
    
    
}


#pragma mark- initUI
//ui设置
- (void)setupView {

    //有头部的
//    _tableView = [[AFPageTableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    _tableView.backgroundColor = GCColor_Background;
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _tableView.delegate = self;
    _tableView.dataSource = self;
    [self.view addSubview:_tableView];
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.offset(0);
//        make.height.mas_equalTo(Screen_H);
        make.bottom.offset(0);
    }];
    _tableView.estimatedRowHeight = 60;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    [self setExtraCellLineHidden:_tableView];
    
    WeakSelf(self);
    [self.tableView attachRefreshHeaderBlock:^{
        StrongSelf(self);
        [self setupDataIsNext:NO];
    }];
    if (self.type != GCSubChatSquareTypeSameCity) {
        [self.tableView attachRefreshFooterBlock:^{
            StrongSelf(self);
            [self setupDataIsNext:YES];
        }];
    }
    
    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.makePageState(MWPageStateEmptyData).image([GCModuleService imageNamed:@"pagestate_emptyGray"]).offset(CGPointMake(0, -80))
        .btnAction(^(MWPageState state) {
            
        });
    // 设置无网络界面
    self.tableView.makePageState(MWPageStateNetworkUnreachable)
        .btnAction(^(MWPageState state) {
            StrongSelf(self);
            [self setupDataIsNext:NO];
        });

    
}

#pragma mark -TableView DataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *CellIdentifier = @"GCChatRoomCell";
    
    QX9_GCChatRoomCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        
        cell = [[QX9_GCChatRoomCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
    }
    
    [cell setCellData:self.dataArr[indexPath.row]];
    
//    [cell setGoChatBlk:^(GCChatSquareItem * _Nonnull item) {
//       //去聊天
//        GCChatRoomDetaillViewController * vc = [[GCChatRoomDetaillViewController alloc] initWithChatRoomId:item.family.id];
//        [self.navigationController pushViewController:vc animated:YES];
//    }];
    
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryType = UITableViewCellAccessoryNone;
    return cell;
    
}

#pragma mark TableView Delegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {

    NSString * tabItemName = @"";
    switch (self.type) {
        case GCSubChatSquareTypeSameCity:{
            tabItemName = @"全部";
        }
            break;
        case GCSubChatSquareTypeRecent:{
            tabItemName = @"最近访问";
        }
            break;
        case GCSubChatSquareTypeFocusOn:{
            tabItemName = @"关注";
        }
            break;
            
        default:
            break;
    }
    
    //聊天室详情
    GCChatSquareItem * item = self.dataArr[indexPath.row];
   //判断家族权限信息
    WeakSelf(self);
  
    [[[self.api makeDataClass:[GCFamilyPermission class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            
            GCFamilyPermission * model = response.data;
            if (model.isPublic) {
                //公开 直接聊天
                [GCIMModuleService enterFamilyChatWithFamilyId:item.family.familyId];

            } else {
                //详情 非公开
                QX9_GCChatRoomDetaillViewController_MY7 * vc = [[QX9_GCChatRoomDetaillViewController_MY7 alloc] initWithChatRoomId:item.family.familyId];
                [self.navigationController pushViewController:vc animated:YES];
                
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    MWToast.showMsg(@"该家族已关闭游客聊天室功能，可申请加入");
                });
            }
            
            
          
        } else {
            MWToast.showMsg(response.msg);
        }
        
    }] getFamilyPermissionWithFamilyId:item.family.familyId];
    
    
}

- (void)setExtraCellLineHidden: (UITableView *)tableView{
    //隐藏多余的cell分割线
    UIView *view =[ [UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
}



- (__kindof UIScrollView *)childScrollViewForPageClient:(AFPageClient *)pageClient {
    return self.tableView;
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

