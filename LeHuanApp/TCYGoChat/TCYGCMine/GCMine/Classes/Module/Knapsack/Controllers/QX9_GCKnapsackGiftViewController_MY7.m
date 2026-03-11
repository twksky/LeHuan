//
//  QX9_GCKnapsackGiftViewController_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/7/11.
//

#import "QX9_GCKnapsackGiftViewController_MY7.h"
#import "QX9_GCKnapsackItemCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "TCYGCApi+Mine.h"
#import "QX9_GCKnapsackCommonModel_MY7.h"
#import "QX9_GCKnapsackCell_MY7.h"

@interface QX9_GCKnapsackGiftViewController_MY7 ()

@property (nonatomic, strong) NSMutableArray *datas;
@end

@implementation QX9_GCKnapsackGiftViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self setUpUI];
    
    [self requestData];
    self.view.backgroundColor = UIColor.whiteColor;
}

- (void)setUpUI
{
    UIView *headerView = UIView.new;
    headerView.backgroundColor = UIColor.clearColor;
    headerView.frame = CGRectMake(0, 0, Screen_W, 16);
    self.tableView.tableHeaderView = headerView;
    
    //self.tableView.frame = CGRectMake(0, 0, Screen_W, Screen_H-NaviBar_H-90);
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
        NSArray *list = [NSArray yy_modelArrayWithClass:QX9_GCKnapsackGiftModel_MY7.class json:response.data];
        [self.datas removeAllObjects];
        
        if(list.count){
            [self.datas addObjectsFromArray:list];
        }
        
        [self.tableView reloadData];
    
    }]getMyAllGiftDatas];

}



#pragma mark - Getter

- (NSMutableArray *)datas
{
    if(!_datas){
        _datas = [[NSMutableArray alloc] init];
    }
    return _datas;
}



#pragma mark - UICollectionViewDelegate && UICollectionViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.datas.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    QX9_GCKnapsackGiftModel_MY7 *item = self.datas[indexPath.row];
    if (!item) {
        return UITableViewCell.new;
    }
    QX9_GCKnapsackCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCKnapsackCell_MY7.class) forIndexPath:indexPath];
    
    [cell updateGiftItem:item];
  
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 86 +6;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

}


@end
