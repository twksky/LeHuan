//
//  GCOtherIntroduceViewController.m
//  GCMine
//
//  Created by pst on 2022/2/9.
//

#import "QX9_GCOtherIntroduceViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCOtherIntroduceTableViewCell_MY7.h"
@interface QX9_GCOtherIntroduceViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>

@end

@implementation QX9_GCOtherIntroduceViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self configSubviews];
}
#pragma mark -TableView DataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIdentifier = @"GCOtherIntroduceTableViewCell";
    QX9_GCOtherIntroduceTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (!cell) {
        cell = [[QX9_GCOtherIntroduceTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
    }
    GCUserModel *userModel = MWCache.user;
    cell.sexType = userModel.gender;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryType = UITableViewCellAccessoryNone;
    return cell;
}
#pragma mark TableView Delegate
-(CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 54;
}
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewAutomaticDimension;
}

#pragma mark -- UI

-(void)configSubviews{
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [self setupNavBar];
    [self.tableView reloadData];
}
/// 配置导航栏按钮
- (void)setupNavBar {
    [self initNavigationItemWithTitle:@"看看别人怎么写" backgroundColor:[UIColor whiteColor] showLine:NO];
    
//    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
//    [btn setTitle:@"换一个" forState:UIControlStateNormal];
//    [btn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
//    btn.titleLabel.font = GCFont_Regular(16);
//    [btn addTarget:self action:@selector(rightClicked) forControlEvents:UIControlEventTouchUpInside];
//    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc]initWithCustomView:btn];
//    self.navigationItem.rightBarButtonItem = rightItem;
}

#pragma mark -- action
// 换一个
-(void)rightClicked{
    [self.tableView reloadData];
}

@end
