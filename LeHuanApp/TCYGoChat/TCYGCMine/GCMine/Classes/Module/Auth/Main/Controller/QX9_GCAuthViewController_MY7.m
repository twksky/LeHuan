//
//  GCAuthViewController.m
//  GCMine
//
//  Created by 与非 on 2022/1/12.
//

#import "QX9_GCAuthViewController_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/GCDataSource.h>

#import "QX9_GCAuthCell_MY7.h"

#import "QX9_GCNameAuthViewController_MY7.h"
#import "QX9_GCRealAuthDesViewController_MY7.h"
#import "QX9_GCPhoneAuthViewController_MY7.h"

#import <GCPublic/GCAuthListModel.h>

#import "QX9_GCVoiceSignatureViewController_MY7.h"

#import "TCYGCUserInfoModel.h"

@interface QX9_GCAuthViewController_MY7 ()


/// 数据源
@property (nonatomic, strong) NSArray * dataArr;


@end

@implementation QX9_GCAuthViewController_MY7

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
    
//    self.dataArr = @[
//        @{@"icon":@"AuthReal",@"title":@"真人认证",@"isAuth":@(GCAuthStatusNo),@"type":@(GCAuthTypeReal)},
//        @{@"icon":@"AuthName",@"title":@"实名认证",@"isAuth":@(GCAuthStatusNo),@"type":@(GCAuthTypeName)},
//        
//        @{@"icon":@"AuthPhone",@"title":@"手机认证",@"isAuth":@(GCAuthStatusNo),@"type":@(GCAuthTypePhone)},
////        @{@"icon":@"AuthVoice",@"title":@"语音签名",@"isAuth":@(user.realAuth),@"type":@(GCAuthTypeReal)},
//    ];
//    [self.tableView reloadData];
//    return;

    
    WeakSelf(self);
    
    [[[self.api makeDataClass:[GCAuthListModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            GCAuthListModel * model = response.data;
            
            GCUserModel * user = MWCache.user;
            user.realAuth = (model.face.status == GCAuthStatusSuccess)?YES:NO;
            user.idAuth = (model.idCard.status == GCAuthStatusSuccess)?YES:NO;
            user.phone = (model.phone.status == GCAuthStatusSuccess)?YES:NO;
            BOOL voiceSigAuth = (model.voice.status == GCAuthStatusSuccess)?YES:NO;
            MWCache.user = user;
            
            self.dataArr = @[
                @{@"icon":@"AuthReal",@"title":@"真人认证",@"isAuth":@(model.face.status),@"desc": NoneNullString(model.face.desc) ,@"type":@(GCAuthTypeReal),@"authSort":@(user.realAuth)},
                
                @{@"icon":@"AuthName",@"title":@"实名认证",@"isAuth":@(model.idCard.status),@"desc":NoneNullString(model.idCard.desc) ,@"type":@(GCAuthTypeName),@"authSort":@(user.idAuth)},
                
                @{@"icon":@"AuthPhone",@"title":@"手机认证",@"isAuth":@(model.phone.status),@"desc":NoneNullString(model.phone.desc),@"type":@(GCAuthTypePhone),@"authSort":@(user.phone)},
                
                @{@"icon":@"AuthVoice",@"title":@"语音签名",@"isAuth":@(model.voice.status),@"desc":NoneNullString(model.voice.desc), @"type":@(GCAuthTypeVoice),@"authSort":@(voiceSigAuth)},
            ];
           
            
            
            //排序 未认证>已认证  真人 实名 手机
            NSSortDescriptor * sortAuth = [[NSSortDescriptor alloc] initWithKey:@"authSort" ascending:YES];
            NSSortDescriptor * sortType = [[NSSortDescriptor alloc] initWithKey:@"type" ascending:YES];
            
            self.dataArr = [self.dataArr sortedArrayUsingDescriptors:@[sortAuth,sortType]];
            
            [self.tableView reloadData];
            
        } else {
            MWToast.showMsg(response.msg);
        }
    }] getAuthList];
    
  
}


#pragma mark- initUI
//ui设置
- (void)setupView {

    [self initNavigationItemWithTitle:@"我的认证" backgroundColor:[UIColor whiteColor] showLine:NO];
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
        NSDictionary* infoDict =[[NSBundle mainBundle] infoDictionary];
        NSString*appName =[infoDict objectForKey:@"CFBundleDisplayName"];
        
        desLab.text =  [NSString stringWithFormat:@"小贴士： %@，致力于打造安全、真实、优质的交友环境，通过认证的用户会得到优先匹配和更多的曝光机会：",appName];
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
    WeakSelf(self);
    [cell setAuthBlk:^(GCAuthType authType) {

        
        
        switch (authType) {
            case GCAuthTypeReal:
            {
                //真人
               // GCRealAuthDesViewController * vc = [[GCRealAuthDesViewController alloc] init];
               // [weakself.navigationController pushViewController:vc animated:YES];
                [weakself canRealPersonAuth];
                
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
                [weakself.navigationController pushViewController:vc animated:YES];
            }
                break;
            case GCAuthTypeVoice:
            {
                [GCMineModuleService voiceSignatureIsWaitForReview:^(BOOL isReview) {
                   
                    if (!isReview) {
                        //语音
                        QX9_GCVoiceSignatureViewController_MY7 * vc = [[QX9_GCVoiceSignatureViewController_MY7 alloc] init];
                        [weakself.navigationController pushViewController:vc animated:YES];
                    }
                    
                }];
                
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


#pragma mark - 真人认证提示

- (void)canRealPersonAuth
{
    WeakSelf(self);
    [[[[self.api makeHudOption:MWProgressHudOptionAll] makeDataClass:GCUserInfoModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self)
        if (response.isSuccess) {
            GCUserInfoModel *model = response.data;
            
            if(model.avatarStatus == GCEditAvatarStatusTypeTypeSuccess){
                
                QX9_GCRealAuthDesViewController_MY7 * vc = [[QX9_GCRealAuthDesViewController_MY7 alloc] init];
                [self.navigationController pushViewController:vc animated:YES];
                return;
            }
            
            NSString *msg = nil;
            if(model.avatarStatus == GCEditAvatarStatusTypeTypeReview){
                msg = @"您的头像目前正在审核中，请耐心等待审核结果，一般5~10分钟后请刷新，头像审核通过后，再进行真人认证哦";
            }else if(model.avatarStatus == GCEditAvatarStatusTypeTypeReject){
                msg = @"您的头像审核失败，请重新上传新的头像，头像审核通过后，再进行真人认证哦";
            }else{
                msg = @"需要上传头像并且审核通过后，才能进行真人认证哦";
            }
            [MWAlerter alertTitle:@"温馨提示" msg:msg leftTitle:nil leftAction:^(MWAlerter *alerter) {
                
            } rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
                
            } hideWhenTouchOutside:YES];
           
            
        }
    }] getUserInfo:MWCache.user.userId];
}




@end
