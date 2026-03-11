//
//  GCIncomeAuthViewController.m
//  GCMine
//
//  Created by Yufei on 2022/2/24.
//

#import "QX9_GCIncomeAuthViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/GCDataSource.h>

#import "QX9_GCAuthCell_MY7.h"

#import "QX9_GCNameAuthViewController_MY7.h"
#import "QX9_GCRealAuthDesViewController_MY7.h"
#import "QX9_GCPhoneAuthViewController_MY7.h"

#import <GCPublic/GCAuthListModel.h>

#import "QX9_GCVoiceSignatureViewController_MY7.h"
#import <GCPublic/UIButton+Extension.h>



@interface QX9_GCIncomeAuthViewController_MY7 ()


/// 数据源
@property (nonatomic, strong) NSArray * dataArr;

@end

@implementation QX9_GCIncomeAuthViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupView];
   
    
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    [self setupData];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
#pragma mark- Data

/// 设置数据
- (void)setupData {
    
    WeakSelf(self);
    
    [[[self.api makeDataClass:[GCAuthListModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            GCAuthListModel * model = response.data;
            self.dataArr = @[
                @{@"icon":@"AuthPhone",@"title":@"手机认证",@"isAuth":@(model.phone.status),@"desc":NoneNullString(model.idCard.desc),@"type":@(GCAuthTypePhone)},
                
                @{@"icon":@"AuthReal",@"title":@"真人认证",@"isAuth":@(model.face.status),@"desc": NoneNullString(model.face.desc) ,@"type":@(GCAuthTypeReal)},
                @{@"icon":@"AuthName",@"title":@"实名认证",@"isAuth":@(model.idCard.status),@"desc":NoneNullString(model.idCard.desc) ,@"type":@(GCAuthTypeName)},
            ];
           
            GCUserModel * user = MWCache.user;
            user.realAuth = (model.face.status == GCAuthStatusSuccess)?YES:NO;
            user.idAuth = (model.idCard.status == GCAuthStatusSuccess)?YES:NO;
            user.phone = (model.phone.status == GCAuthStatusSuccess)?YES:NO;
            MWCache.user = user;
            
            
            if (model.face.status == GCAuthStatusSuccess && model.idCard.status == GCAuthStatusSuccess && model.phone.status == GCAuthStatusSuccess) {
                //显示底部去认证按钮
                self.tableView.tableFooterView = ({
                    UIView * footerV = [UIView new];
                    
                    UIButton * btn = [UIButton new];
                   
                    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
                    [btn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
                    btn.titleLabel.font = GCFont_Regular(16);
                    
                    [btn setTitle:@"认证完成，马上提现" forState:UIControlStateNormal];
                    
                    btn.layer.cornerRadius = 10;
                    btn.clipsToBounds = YES;
                    
                    [footerV addSubview:btn];
                    [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                        make.top.offset(10);
                        make.left.offset(26);
                        make.right.offset(-26);
                        make.height.mas_equalTo(50);
                        make.bottom.offset(-10);
                    }];
                    
                    [btn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
                        
                        [self.navigationController popViewControllerAnimated:NO];
                        !self.goExchangeBlk?:self.goExchangeBlk();
                        
                    }];
                    
                    CGFloat height = [footerV systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
                    CGFloat width = Screen_W;
                    CGRect frame = footerV.frame;
                    frame.size.height = height;
                    frame.size.width = width;
                    footerV.frame = frame;
                    
                    footerV;
                    
                });
            }
            
            [self.tableView reloadData];
            
        } else {
            MWToast.showMsg(response.msg);
        }
    }] getAuthList];
    
  
}


#pragma mark- initUI
//ui设置
- (void)setupView {

    [self initNavigationItemWithTitle:@"提现认证" backgroundColor:[UIColor whiteColor] showLine:NO];
    _tableView.backgroundColor = GCColor_Background;
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - NaviBar_H - SafeArea_H);
    }];
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _tableView.estimatedRowHeight = 60;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    [self setExtraCellLineHidden:_tableView];
    
    _tableView.tableHeaderView = ({
        UIView * headerV = [UIView new];
        YYLabel * desLab = [YYLabel new];
  
        desLab.text =  [NSString stringWithFormat:@"为了保证您的收益及财产安全，我们需要您在进行以下认证后才可以进行提现"];
        desLab.font = GCFont_Regular(12);
        desLab.textColor = GCColor_Text4;
        desLab.textContainerInset = UIEdgeInsetsMake(20, 16, 20, 16);
        desLab.preferredMaxLayoutWidth = Screen_W;
        desLab.numberOfLines = 0;
       
        [headerV addSubview:desLab];
        [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(headerV);
        }];
        [headerV layoutIfNeeded];
        CGFloat height = [headerV systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
        CGFloat width = Screen_W;
        CGRect frame = headerV.frame;
        frame.size.height = height;
        frame.size.width = width;
        headerV.frame = frame;
        
        headerV;
    });
}

#pragma mark -TableView DataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *CellIdentifier = @"GCAuthCell";
    
    QX9_GCAuthCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        
        cell = [[QX9_GCAuthCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
    }
    
    NSDictionary * item = self.dataArr[indexPath.row];
    [cell setIconName:item[@"icon"] title:item[@"title"] desc:item[@"desc"] isAuth:[item[@"isAuth"] intValue] type:[item[@"type"] intValue]];
    
    [cell setAuthBlk:^(GCAuthType authType) {

        
        switch (authType) {
            case GCAuthTypeReal:
            {
                //真人
                QX9_GCRealAuthDesViewController_MY7 * vc = [[QX9_GCRealAuthDesViewController_MY7 alloc] init];
                [self.navigationController pushViewController:vc animated:YES];
                
            }
                break;
            case GCAuthTypeName:
            {
                //实名
                [GCMineModuleService idAuthPush];
            }
                break;
            case GCAuthTypePhone:
            {
                //手机
                QX9_GCPhoneAuthViewController_MY7 * vc = [[QX9_GCPhoneAuthViewController_MY7 alloc] init];
                [self.navigationController pushViewController:vc animated:YES];
            }
                break;
                
            default:
                break;
        }
    }];
    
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
}

#pragma mark- Event

#pragma mark- Setting Getting
- (NSArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSArray alloc] init];
    }
    return _dataArr;
}

@end
