//
//  GCNormalSettingViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/20.
//

#import "QX9_GCNormalSettingViewController_MY7.h"
#import "GCPublic.h"


#import "QX9_GCSettingCellItemModel_MY7.h"
#import "QX9_GCAutoHeightSettingCell_MY7.h"
#import "QX9_GCSettingSwitchCell_MY7.h"




#import <YYCategories/YYCategoriesMacro.h>



@interface QX9_GCNormalSettingViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>

/// 列表数据
@property (nonatomic, strong) NSMutableArray <NSArray *> * dataArr;

@end

@implementation QX9_GCNormalSettingViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupUI];
    [self setupData];
}

#pragma mark- setupData

/// 载入数据
- (void)setupData {
    
}


- (void)setCellDataWithSetting:(GCSettingModel *)setting {
    
}

/// 设置接口
- (void)setSwitchReqWithType:(GCSettingCommonType)type isOpen:(BOOL)isOpen switchV:(QX9_GCCommonSwitchView_MY7 *)switchV {
    
}

/// 填写邀请码
- (void)fillInInviteCode {

}

#pragma mark- initUI
/// 载入UI
- (void)setupUI {
    
    [self fmakeTfunc:@"通用设置"];
    
    _tableView.backgroundColor = GCColor_Background;
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - NaviBar_H);
    }];
    [self setExtraCellLineHidden:_tableView];
    _tableView.estimatedRowHeight = 60;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    _tableView.contentInset = UIEdgeInsetsMake(0, 0, NaviBar_H, 0);
}

#pragma mark -TableView DataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.dataArr.count;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr[section].count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
//    GCSettingCellSwitchItemModel
//    GCSettingCellItemModel
    QX9_GCSettingCellItemModel_MY7 * item = self.dataArr[indexPath.section][indexPath.row];
    
    if ([item isMemberOfClass:[QX9_GCSettingCellItemModel_MY7 class]]) {
        //文字显示
        static NSString *CellIdentifierSetting = @"GCSettingCell";
        QX9_GCAutoHeightSettingCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierSetting];
        if (cell == nil) {
            
            cell = [[QX9_GCAutoHeightSettingCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierSetting];
        }
        
        [cell loadCellDate:item];
        item.autoHeightCell = cell;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
    } else {
        //开关
        QX9_GCSettingCellSwitchItemModel_MY7 * switchItem = (QX9_GCSettingCellSwitchItemModel_MY7 *)item;
        static NSString *CellIdentifierSettingSwitch = @"GCSettingCellSwitch";
        QX9_GCSettingSwitchCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierSettingSwitch];
        if (cell == nil) {
            
            cell = [[QX9_GCSettingSwitchCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierSettingSwitch];
        }
        
        [cell loadCellDate:switchItem];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
    }
}

#pragma mark TableView Delegate
-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 10;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return CGFLOAT_MIN;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    return [[UIView alloc] init];
}

- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    return [[UIView alloc] init];
}


- (void)setExtraCellLineHidden: (UITableView *)tableView{
    //隐藏多余的cell分割线
    UIView *view =[ [UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
    //    [tableView setTableHeaderView:view];
    
}

#pragma mark- Event

#pragma mark-  Getting
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

@end
