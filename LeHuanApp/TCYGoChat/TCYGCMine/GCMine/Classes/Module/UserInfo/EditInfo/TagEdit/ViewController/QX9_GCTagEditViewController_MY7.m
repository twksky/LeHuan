//
//  GCTagEditViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/24.
//

#import "QX9_GCTagEditViewController_MY7.h"
#import "TagListView.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCMineUserLabelModel_MY7.h"
#import <GCPublic/GCDataSource.h>
#import "QX9_GCEditInfoUpdateLocalUserInfoTool_MY7.h"

@interface QX9_GCTagEditViewController_MY7 ()

/// 容器
@property (nonatomic, strong) UIScrollView * scrV;

/// 标签视图
@property (nonatomic, strong) TagListView * tagV;

/** model */
@property (nonatomic, strong) QX9_GCMineUserLabelModel_MY7 *labelModel;

/** 选中的标签 */
@property (nonatomic, strong) NSMutableArray *selectTagArr;

/// 导航编辑按钮
@property (nonatomic, strong) UIButton * navLeftBtn;
/// 导航标题
@property (nonatomic, strong) UILabel * navTitleLab;
@end

@implementation QX9_GCTagEditViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    [self configSubviews];
}


#pragma mark -- UI

-(void)configSubviews{
    [self setupView];
    [self tagV];
    [self requestUserLabel];// 接口
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
#pragma mark- reloadListData
- (void)reloadListData {
    // 列表数据
    NSMutableArray * showArr = [NSMutableArray array];
    for (QX9_GCMineUserLabelItemModel_MY7 *model in self.labelModel.labels) {
        TagItemModel * item = [[TagItemModel alloc] initWithStr:model.name];
        [showArr addObject:item];
    }
    [self.tagV setTagWithTagArray:showArr];
    
    // 选中的数据
    GCUserModel *userModel = MWCache.user;
    NSString * labsSelStr = userModel.label;
    NSMutableArray * tagsSelArr = [NSMutableArray arrayWithArray:[labsSelStr componentsSeparatedByString:@","]];
    self.selectTagArr = tagsSelArr;
    NSMutableArray * showSelArr = [NSMutableArray array];
    for (NSString * str in tagsSelArr) {
        TagItemModel * item = [[TagItemModel alloc] initWithStr:str];
        [showSelArr addObject:item];
    }
    [self.tagV setTagSelArr:showSelArr];
    
    // 最多只能选10个
    self.navTitleLab.text = [NSString stringWithFormat:@"我的标签(%lu/%d)",showSelArr.count,10];
    
    
    
}

#pragma mark- initUI
// ui布局初始化
- (void)setupView {
    //    [self initNavigationItemWithTitle:@"" backgroundColor:[UIColor whiteColor] showLine:NO];
//    self.title = @"我的标签";
    
    [self.view addSubview:self.scrV];
    [self.scrV  mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.offset(0);
        make.top.offset(NaviBar_H);
        make.width.mas_equalTo(Screen_W);
        make.height.mas_equalTo(Screen_H - NaviBar_H - SafeArea_H);
    }];
    
    [self.scrV addSubview:self.tagV];
    [self.tagV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(20);
        make.left.offset(0);
        make.width.mas_equalTo(Screen_W);
        make.bottom.offset(0);
    }];
    [self setupNavBar];
}
/// 配置导航栏按钮
- (void)setupNavBar {

    [self initNavigationItemWithTitle:@"" backgroundColor:[UIColor whiteColor] showLine:NO];
    self.navigationView.backgroundColor = [UIColor clearColor];
    // 返回按钮
    UIButton * navLeftBtn = [UIButton new];
    [navLeftBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] forState:UIControlStateNormal];
    [navLeftBtn addTarget:self action:@selector(backAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:navLeftBtn];
    [navLeftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.width.height.mas_equalTo(30);
        make.centerY.offset(StatusBar_H/2);
    }];
    self.navLeftBtn = navLeftBtn;
    // 标题
    UILabel * titleLab = [UILabel new];
    titleLab.textColor = GCColor_Text1;
    titleLab.font = GCFont_Semibold(16);
    titleLab.textAlignment = NSTextAlignmentCenter;
    [self.navigationView addSubview:titleLab];
    [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.width.lessThanOrEqualTo(@(Screen_W - 80*2));
        make.centerY.offset(StatusBar_H/2);
    }];
    self.navTitleLab = titleLab;
    
}
#pragma mark- Event


#pragma mark- Getting
- (TagListView *)tagV {
    if (!_tagV) {
        _tagV = [[TagListView alloc]initWithFrame:CGRectMake(0, 80, Screen_W, 0)];
        //        _tagV.backgroundColor = [UIColor lightGrayColor];
        _tagV.canTouch = YES;
        _tagV.isMutiSel = YES;
        _tagV.signalTagColor=[UIColor whiteColor];
        
        _tagV.limitNum = 0;
        _tagV.edgeInset = UIEdgeInsetsMake(0, 16, 0, 16);
        
        _tagV.labHorMargin = 6;
        _tagV.labVerMargin = 6;
        
        _tagV.horPadding = 14;
        _tagV.verPadding = 8;
        
        _tagV.itemCornerRadio = 6;
        _tagV.itemFont = GCFont_Regular(11);
        
        _tagV.fontColor = GCColor_Text1;
        _tagV.fontSelColor = [UIColor whiteColor];
        
        _tagV.bgColor = GCColor_Background;
        _tagV.bgSelColor = GCColor_Red;
        WeakSelf(self);
        [_tagV setDidSelectItemBlock:^(NSArray *arr) {
            //tag选择  实时更新
            StrongSelf(self);
            [self.selectTagArr removeAllObjects];
            for (TagItemModel *model in arr) {
                [self.selectTagArr addObject:model.str];
            }
            self.navTitleLab.text = [NSString stringWithFormat:@"我的标签(%lu/%d)",self.selectTagArr.count,10];
        }];
        
        [_tagV setDidSelectHasMaxBlock:^{
            //已选择了最多了
            MWToast.showMsg(@"不能再选了");
        }];
    }
    return _tagV;
}


- (UIScrollView *)scrV {
    if (!_scrV) {
        _scrV = [[UIScrollView alloc] init];
    }
    return _scrV;
}
// 返回
-(void)backAction:(UIButton *)button{
    [self requestUpdateUserInfoTag];
    
}
#pragma mark -- 接口
// 获取用户标签列表
-(void)requestUserLabel{
    WeakSelf(self);
    [[[[self.api makeHudOption:MWProgressHudOptionAll] makeDataClass:QX9_GCMineUserLabelModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            QX9_GCMineUserLabelModel_MY7 *model = response.data;
            self.labelModel = model;
            [self reloadListData];
            GCLog(@"%@",model);
        }
    }]getUserLabelList];
}
// 请求更新标签
-(void)requestUpdateUserInfoTag{
    WeakSelf(self);
    NSString *labelStr = @"";
    for (NSString *tagStr in self.selectTagArr) {
        labelStr = [NSString stringWithFormat:@"%@%@,",labelStr,tagStr];
    }
    if (labelStr.length) {
        labelStr = [labelStr substringToIndex:[labelStr length] - 1];
    }
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            StrongSelf(self);
            // 1、更新本地用户数据
            [QX9_GCEditInfoUpdateLocalUserInfoTool_MY7 updateLocalUserInfoWithType:GCUpdateUserInfoType_Label content:labelStr];
        }
        [self.navigationController popViewControllerAnimated:YES];
    }]setUpdateUserInfoWithType:GCUpdateUserInfoType_Label content:labelStr];
}

@end
