//
//  GCDebugUserInfoViewController.m
//  GCPublic
//
//  Created by pst on 2022/3/3.
//

#import "QX9_GCDebugUserInfoViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCPlistInfo_MY7.h"
@interface QX9_GCDebugUserInfoViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>
/// 数据源
@property (nonatomic, strong) NSMutableArray * dataArr;
@end

@implementation QX9_GCDebugUserInfoViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self configSubview];
}

#pragma mark - UI

-(void)configSubview{
    [self setupTableview];
    [self.tableView reloadData];
}
// 配置tableview
-(void)setupTableview{
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.equalTo(self.view);
        make.top.mas_equalTo(NaviBar_H);
    }];
}
#pragma mark- lazy
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
        // 用户id
        [_dataArr addObject:[NSString stringWithFormat:@"userId：%lld",MWCache.user.userId]];
        // build
        NSString *build = [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleVersion"];
        [_dataArr addObject:[NSString stringWithFormat:@"build：%@",build]];
        // app号
        [_dataArr addObject:[NSString stringWithFormat:@"%@号：%@",MWCache.user.account,kAppName]];
    }
    return _dataArr;
}
#pragma mark -TableView DataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *CellIdentifier = @"UITableViewCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
    }
    cell.textLabel.text = self.dataArr[indexPath.row];
    return cell;
}
#pragma mark TableView Delegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    UIPasteboard *pab = [UIPasteboard generalPasteboard];
    pab.string = self.dataArr[indexPath.row];
    MWToast.showMsg(@"复制成功");
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 44;
}
@end
