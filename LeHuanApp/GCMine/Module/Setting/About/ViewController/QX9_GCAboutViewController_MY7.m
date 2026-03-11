 //
//  GCAboutViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/20.
//

#import "QX9_GCAboutViewController_MY7.h"
#import "GCPublic.h"


#import "QX9_GCSettingCellItemModel_MY7.h"




#import "MWCache+MemoryAndDisk.h"
#import "MWCache+Disk.h"
#import "QX9_GCAboutusCell_MY7.h"

@interface QX9_GCAboutViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>

/// 列表数据
@property (nonatomic, strong) NSMutableArray <NSArray *> * dataArr;



@end

@implementation QX9_GCAboutViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    self.view.backgroundColor = GCColor_Background;
    [self setupUI];
    [self setupData];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark- setupData

/// 载入数据
- (void)setupData {
    
    __weak typeof(self) weakSelf = self;
    
    NSDictionary* infoDict =[[NSBundle mainBundle] infoDictionary];
    NSString*appName =[infoDict objectForKey:@"CFBundleDisplayName"];

    /*
    QX9_GCSettingCellItemModel_MY7 * appraiseItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    appraiseItem.title = [NSString stringWithFormat:@"给%@评价",appName];
    [appraiseItem setDidSelectHandler:^(QX9_GCSettingCellItemModel_MY7 * _Nonnull item) {
        

        [MWAlerter alertMineWithType:GCMineAlertTypeComment title:@"给个好评吧~" des:@"您的鼓励是对我们最大的支持" actionBlk:^(NSInteger index) {
            
            NSURL *appReviewUrl = [NSURL URLWithString:[NSString stringWithFormat: @"itms-apps://itunes.apple.com/app/id%@?action=write-review",[QX9_GCPlistInfo_MY7 iOSAppStoreId]]];//换成你应用的 APPID
                 if (@available(iOS 10.0, *)) {
                     [[UIApplication sharedApplication] openURL:appReviewUrl options:@{} completionHandler:nil];
                 } else {
                     // Fallback on earlier versions
                     [[UIApplication sharedApplication] openURL:appReviewUrl];
                 }

            
        }];
        
    }];*/
    
    
    QX9_GCSettingCellItemModel_MY7 * policyItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    policyItem.title = @"用户协议";
    [policyItem setDidSelectHandler:^(QX9_GCSettingCellItemModel_MY7 * _Nonnull item) {

        
    }];
    
    QX9_GCSettingCellItemModel_MY7 * secretItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    secretItem.title = @"隐私权政策";
    [secretItem setDidSelectHandler:^(QX9_GCSettingCellItemModel_MY7 * _Nonnull item) {

        
    }];
    
    QX9_GCSettingCellItemModel_MY7 * checkVersionItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    checkVersionItem.title = @"检查新版本";
    [checkVersionItem setDidSelectHandler:^(QX9_GCSettingCellItemModel_MY7 * _Nonnull item) {
        [weakSelf requestVersion];
        
    }];
    
    QX9_GCSettingCellItemModel_MY7 * uploadLogItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    uploadLogItem.title = @"上传错误报告";
    [uploadLogItem setDidSelectHandler:^(QX9_GCSettingCellItemModel_MY7 * _Nonnull item) {
       
    }];

    [self.dataArr addObject:@[policyItem,secretItem,checkVersionItem,uploadLogItem]];
    
}

#pragma mark- initUI
/// 载入UI
- (void)setupUI {
    
    NSDictionary* infoDict =[[NSBundle mainBundle] infoDictionary];
//    NSString* appDevVersion =[infoDict objectForKey:@"CFBundleVersion"];
    NSString*appName =[infoDict objectForKey:@"CFBundleDisplayName"];
    NSString*appVersion =[infoDict objectForKey:@"CFBundleShortVersionString"];

    NSString * titleStr =  [NSString stringWithFormat:@"关于%@",appName];
    [self fmakeTfunc:titleStr];
    
    _tableView.backgroundColor = [UIColor clearColor];
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - NaviBar_H);
    }];
    [self setExtraCellLineHidden:_tableView];
    _tableView.estimatedRowHeight = 60;
    _tableView.estimatedSectionFooterHeight = 60;
    _tableView.sectionFooterHeight = UITableViewAutomaticDimension;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    _tableView.contentInset = UIEdgeInsetsMake(0, 0, NaviBar_H, 0);
    [_tableView registerClass:QX9_GCAboutusCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCAboutusCell_MY7.class)];
    
    _tableView.tableHeaderView = ({
        UIView * view = [UIView new];
        UIImageView * appIcon = [UIImageView new];
        appIcon.userInteractionEnabled = YES;
        
        appIcon.image = [UIImage imageNamed:@"AppIcon"];
        [view addSubview:appIcon];
        [appIcon mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(70);
            make.centerX.offset(0);
            make.top.offset(26);
        }];
        appIcon.layer.cornerRadius = 13;
        appIcon.clipsToBounds = YES;
        
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(switchEnv)];
        tap.numberOfTapsRequired = 11;
        [appIcon addGestureRecognizer:tap];
        
        
        
        UILabel * labName = [UILabel new];
        labName.text = appName;
        labName.font = Fnt(16);
        labName.textColor = GCColor_Text1;
        labName.numberOfLines = 0;
        [view addSubview:labName];
        [labName mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(appIcon.mas_bottom).offset(13);
            make.centerX.offset(0);
        }];
        
        UILabel * labVersion = [UILabel new];
        labVersion.text =  [NSString stringWithFormat:@"v%@",appVersion];;
        labVersion.font = Fnt(14);
        labVersion.textColor = GCColor_Text4;
        labVersion.numberOfLines = 0;
        [view addSubview:labVersion];
        [labVersion mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(labName.mas_bottom).offset(2);
            make.centerX.offset(0);
            make.bottom.offset(-25);
        }];
        
        CGFloat height = [view systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
        CGFloat width = Screen_W;
        CGRect frame = view.frame;
        frame.size.height = height;
        frame.size.width = width;
        view.frame = frame;
        
        view.backgroundColor = [UIColor clearColor];
        view;
    });
}

#pragma mark -TableView DataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.dataArr.count;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr[section].count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    QX9_GCSettingCellItemModel_MY7 * item = self.dataArr[indexPath.section][indexPath.row];
    
    QX9_GCAboutusCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCAboutusCell_MY7.class) forIndexPath:indexPath];
    
    [cell updateCell:item];
    
    
    
    return cell;
}

#pragma mark TableView Delegate
-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return CGFLOAT_MIN;
}
-(CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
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


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    QX9_GCSettingCellItemModel_MY7 * item = self.dataArr[indexPath.section][indexPath.row];
    
    if (item.didSelectHandler) {
        item.didSelectHandler(item);
    }
}

#pragma mark- Event

#pragma mark-  Getting
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

#pragma mark - 接口

// 检查版本
-(void)requestVersion{
   
}


// 切换环境
- (void)switchEnv
{
    
}

@end
