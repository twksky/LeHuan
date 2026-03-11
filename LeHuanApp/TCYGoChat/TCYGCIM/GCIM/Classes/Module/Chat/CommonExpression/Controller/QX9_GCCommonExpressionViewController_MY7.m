//
//  GCCommonExpressionViewController.m
//  GCIM
//
//  Created by 轻风 on 2022/1/19.
//
// 消息 - 常用语


#import "QX9_GCCommonExpressionViewController_MY7.h"
#import "QX9_GCCommonExpressionEditVC_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCCommonExpressionCell_MY7.h"
#import "TCYGCAccostListModel.h"

@interface QX9_GCCommonExpressionViewController_MY7 ()<GCCommonExpressionCellDelegate>

@property (nonatomic, strong) NSMutableArray<GCAccostItemModel *> *dataSource;
@end

@implementation QX9_GCCommonExpressionViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;

    self.title = @"常用语";
    self.tableView.backgroundColor = GCColor_Background;
    
    [self initNavigationItemWithTitle:@"常用语" backgroundColor:UIColor.whiteColor showLine:NO];
    
    
    UILabel *title = [UILabel new];
    title.font = GCFont_Semibold(16);
    title.textColor = GCColor_Text1;
    title.text = @"常用语";
    [self.navigationView addSubview:title];
    
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.centerX.offset(0);
    }];
        
    UIButton *rightBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [rightBtn setTitle:@"添加" forState:UIControlStateNormal];
    [rightBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
    rightBtn.titleLabel.font = GCFont_Regular(16);
    [rightBtn addTarget:self action:@selector(addCommon:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:rightBtn];
    [rightBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.right.offset(-20);
    }];

    UIButton *backBtn = [UIButton new];
    [backBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] forState:UIControlStateNormal];
    [backBtn addTarget:self action:@selector(backAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:backBtn];
    [backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.left.offset(0);
        make.width.mas_equalTo(62);
        make.height.mas_equalTo(22);
    }];
    
//    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc] initWithCustomView:rightBtn];
//    self.navigationItem.rightBarButtonItem = rightItem;
    
    self.tableView.estimatedRowHeight = 54;
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.backgroundColor = GCColor_Background;
    self.tableView.contentInset = UIEdgeInsetsMake(10, 0, SafeArea_H, 0);
    [self.tableView registerClass:QX9_GCCommonExpressionCell_MY7.class forCellReuseIdentifier:@"GCCommonExpressionCell"];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self configData];
}

- (void)configData {
    
//    self.dataSource = [NSMutableArray arrayWithArray:MWCache.usefulExpressions];
//    [self.tableView reloadData];
    
    NSDictionary * param = @{

    };
    [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            NSArray *arr = response.data[@"items"];
            self.dataSource = [NSMutableArray array];
            if (![arr isEqual:[NSNull null]]) {
                if (arr.count > 0) {
                    for (NSDictionary *dic in arr) {
                        [self.dataSource addObject:[GCAccostItemModel yy_modelWithDictionary:dic]];
                    }
                }
            }
            [self.tableView reloadData];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] makeParameters:param] makeReqOp:(GCReqOp_CustomWordList)] SOCKET];

}


#pragma mark - action

- (void)addCommon:(UIButton *)sender {
    [self.navigationController pushViewController:QX9_GCCommonExpressionEditVC_MY7.new animated:YES];
}

- (void)backAction:(UIButton *)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - table view

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
 
    QX9_GCCommonExpressionCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:@"GCCommonExpressionCell"];
    if (cell == nil) {
        cell = [[QX9_GCCommonExpressionCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"GCCommonExpressionCell"];
    }
    cell.delegate = self;
    [cell updateWithContent:self.dataSource[indexPath.row].content indexPath:indexPath isReview:self.dataSource[indexPath.row].status == GCAccostStatuTypeIng ? YES : NO];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.row >= self.dataSource.count) {
        return;
    }
    
    if ([self.delegate respondsToSelector:@selector(commonExpressionVc:didSelectedCommonExpression:)]) {
        [self.delegate commonExpressionVc:self didSelectedCommonExpression:self.dataSource[indexPath.row].content];
        [self.navigationController popViewControllerAnimated:YES];
    }
}

#pragma mark - commonExpressionCellDelegate

- (void)commonExpressionCell:(QX9_GCCommonExpressionCell_MY7 *)cell deleteActionAtIndexPath:(NSIndexPath *)indexPath {
    
    if (self.dataSource[indexPath.row].status == GCAccostStatuTypeIng) {
        MWToast.showMsg(@"审核中不允许删除");
        [self.tableView reloadData];
        return;
    }
    
    NSDictionary * param = @{
        @"operate":@(2),
        @"id":@(self.dataSource[indexPath.row].rId)
    };
    [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_CommonExpressionDidChange object:nil];
            [self.dataSource removeObjectAtIndex:indexPath.row];
            [self.tableView reloadData];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] makeParameters:param] makeReqOp:(GCReqOp_CustomWord)] SOCKET];

}


/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
