//
//  GCCreateFamilyAuthViewController.m
//  GCIM
//
//  Created by Yufei on 2022/3/2.
//

#import "QX9_GCCreateFamilyAuthViewController_MY7.h"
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



@interface QX9_GCCreateFamilyAuthViewController_MY7 ()


/// 数据源
@property (nonatomic, strong) NSArray * dataArr;

@end

@implementation QX9_GCCreateFamilyAuthViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupView];
   
    NSString *frontSource = @"";
    switch (self.createAuthType) {
        case GCCreateAuthTypeFamily:
        {
            frontSource = @"创建家族";
        }
            break;
        case GCCreateAuthTypeChat:
        {
            frontSource = @"创建聊天室";
        }
            break;
        case GCCreateAuthTypeAudioRoom:
        {
            frontSource = @"创建房间";
        }
            break;
        default:
            break;
    }
    if (frontSource.length) {
    }
    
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
                @{@"icon":@"AuthReal",@"title":@"真人认证",@"isAuth":@(model.face.status),@"desc": NoneNullString(model.face.desc) ,@"type":@(GCAuthTypeReal)},
                @{@"icon":@"AuthName",@"title":@"实名认证",@"isAuth":@(model.idCard.status),@"desc":NoneNullString(model.idCard.desc) ,@"type":@(GCAuthTypeName)},
                
//                @{@"icon":@"AuthPhone",@"title":@"手机认证",@"isAuth":@(model.phone.status),@"desc":NoneNullString(model.idCard.desc),@"type":@(GCAuthTypePhone)},
            ];
            
            GCUserModel * user = MWCache.user;
            user.realAuth = (model.face.status == GCAuthStatusSuccess)?YES:NO;
            user.idAuth = (model.idCard.status == GCAuthStatusSuccess)?YES:NO;
            user.phone = (model.phone.status == GCAuthStatusSuccess)?YES:NO;
            MWCache.user = user;
            
  
            
            [self.tableView reloadData];
            
        } else {
            MWToast.showMsg(response.msg);
        }
    }] getAuthList];
    
  
}


#pragma mark- initUI
//ui设置
- (void)setupView {

    NSString * titleStr;
    NSString * desStr;
    switch (self.createAuthType) {
        case GCCreateAuthTypeFamily:
        {
            titleStr = @"创建家族认证";
            desStr = @"为了保证你创建的家族的安全合规，我们需要您在进行以下认证后才可进行创建家族。";
        }
            break;
        case GCCreateAuthTypeChat:
        {
            titleStr = @"创建聊天室认证";
            desStr = @"为了保证你创建的聊天室的安全合规，我们需要您在进行以下认证后才可进行创建聊天室。";
        }
            break;
        case GCCreateAuthTypeAudioRoom:
        {
            titleStr = @"创建语聊房认证";
            desStr = @"为了保证你创建的语聊房的安全合规，我们需要您进行以下认证后才可创建语聊房。";
        }
            break;
        case GCCreateAuthTypeVideoRecommend:
        {
            titleStr = @"上推荐位认证";
            desStr = @"为了保证平台的安全合规，我们需要您在进行以下认证后才可发起上推荐位的申请";
        }
            break;
        default:
            break;
    }
    
    [self initNavigationItemWithTitle:titleStr backgroundColor:[UIColor whiteColor] showLine:NO];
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
  
        desLab.text =  [NSString stringWithFormat:@"%@", desStr];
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

    NSDictionary * item = self.dataArr[indexPath.row];
    WeakSelf(self);
    UITableViewCell *cell = [GCMineModuleService getAuthCellWithIconName:item[@"icon"] title:item[@"title"] desc:item[@"desc"] isAuth:[item[@"isAuth"] intValue] type:[item[@"type"] intValue] identifier:CellIdentifier authBlk:^(GCAuthType type) {
        
        
        switch (type) {
            case GCAuthTypeReal:
            {
                //真人
                UIViewController * vc = [GCMineModuleService getRealAuthViewController];
                [weakself.navigationController pushViewController:vc animated:YES];
                
            }
                break;
            case GCAuthTypeName:
            {
                [GCMineModuleService idAuthPush];
               
            }
                break;
            case GCAuthTypePhone:
            {
                //手机
//                GCPhoneAuthViewController * vc = [[GCPhoneAuthViewController alloc] init];
//                [self.navigationController pushViewController:vc animated:YES];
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
