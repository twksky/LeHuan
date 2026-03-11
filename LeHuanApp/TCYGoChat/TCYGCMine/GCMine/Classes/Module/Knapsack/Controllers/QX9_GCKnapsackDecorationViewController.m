//
//  QX9_GCKnapsackDecorationViewController.m
//  GCMine
//
//  Created by Apple on 2024/3/14.
//

#import "QX9_GCKnapsackDecorationViewController.h"
#import <GCPublic/GCPublic.h>
//#import "QX9_GCKnapsackPropCell_MY7.h"
#import "TCYGCApi+Mine.h"

#import "AttributedStringCommon.h"

#import "QX9_GCKnapsackCell_MY7.h"
@interface QX9_GCKnapsackDecorationViewController ()
@property (nonatomic, strong) NSMutableArray *datas;
@end

@implementation QX9_GCKnapsackDecorationViewController

- (void)dealloc
{
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self configSubViews];
    [self requestData];
    
    [self addNotification];
    self.view.backgroundColor = UIColor.whiteColor;
}



- (void)configSubViews
{
    
    UIView *headerView = UIView.new;
    headerView.backgroundColor = UIColor.clearColor;
    
    headerView.frame = CGRectMake(0, 0, Screen_W, 16);
    self.tableView.tableHeaderView = headerView;
    
   // self.tableView.frame = CGRectMake(0, 0, Screen_W, Screen_H-NaviBar_H-90);
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    [self.tableView registerClass:QX9_GCKnapsackCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCKnapsackCell_MY7.class)];
    
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.makePageState(MWPageStateEmptyData).image([GCModuleService imageNamed:@"pagestate_emptyGray"]).title(@"空空如也").titleColor(GCColorFromString(@"#DBDBDD")).font(GCFont_Regular(14)).backgroundColor(UIColor.clearColor);
    
    WeakSelf(self)
    self.tableView.makePageState(MWPageStateNetworkUnreachable)
            .btnAction(^(MWPageState state) {
                StrongSelf(self);
                [self requestData];
        });
    
    [self.tableView attachRefreshHeaderBlock:^{
        StrongSelf(self);
        [self requestData];
    }];
}



#pragma mark - notification

- (void)addNotification
{
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(useDecorationSuccess) name:GCNotification_UseDecorationSuccess object:nil];
}



- (void)useDecorationSuccess
{
    [self requestData];
}


- (NSMutableArray *)datas
{
    if (!_datas) {
        _datas = [[NSMutableArray alloc] init];
    }
    return _datas;
}
#pragma mark -获取数据

- (void)requestData
{
    WeakSelf(self)
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        [self.tableView.mj_header endRefreshing];
        if(!response.isSuccess){
            return;
        }
        //if(![response.data isKindOfClass:[NSArray class]]) return;
        [self.datas removeAllObjects];
        NSArray *list = [NSArray yy_modelArrayWithClass:QX9_GCKnapsackDecorationModel_MY7.class json:response.data];
       
        if(list.count){
            [self.datas addObjectsFromArray:list];
        }
        [self.tableView reloadData];
    
    }]getMyAllDecorationDatas];
    
}


#pragma mark - UITableViewDelegate


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.datas.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    QX9_GCKnapsackDecorationModel_MY7 *item = self.datas[indexPath.row];
    if (!item) {
        return UITableViewCell.new;
    }
    QX9_GCKnapsackCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCKnapsackCell_MY7.class) forIndexPath:indexPath];
    
    [cell updateDecorationItem:item];
   
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 86+ 6;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}



#pragma mark - 装扮

- (void)requestUseDecoration:(QX9_GCKnapsackDecorationModel_MY7 *)model
{
    //WeakSelf(self);
    [[[self.api makeHudOption:MWProgressHudOptionOnlyMessage] makeCompletionHandler:^(MWResponseModel *response) {
        
        if(!response.isSuccess){
            return;
        }
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_UseDecorationSuccess object:nil];
        
    }]useDecoration:model.decorationId kind:model.kind];
}


@end
