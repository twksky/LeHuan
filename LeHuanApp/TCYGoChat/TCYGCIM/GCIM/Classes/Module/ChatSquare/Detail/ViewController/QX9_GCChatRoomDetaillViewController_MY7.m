//
//  GCChatRoomDetaillViewController.m
//  AFBrowser
//
//  Created by Yufei on 2022/2/10.
//

#import "QX9_GCChatRoomDetaillViewController_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/GCIMModuleService.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCFamilyDetailModel.h>

#import "QX9_GCChatRoomDetailHeaderView_MY7.h"
#import "QX9_GCFamilyDetailBossCell_MY7.h"
#import "QX9_GCFamilyDetailMemCell_MY7.h"
#import "QX9_GCFamilyDetailAudioRoomCell_MY7.h"

#import "QX9_GCMemberListViewController_MY7.h"
#import "QX9_GCChatSettingViewController_MY7.h"
#import "MWAlerter+IM.h"
#import "GCFamilyJoinRedPackAlertViewModel.h"

#import <GCPublic/UIButton+Extension.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import "QX9_GCPlistInfo_MY7.h"


@interface QX9_GCChatRoomDetaillViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource,UITextViewDelegate>

/// 聊天室id
@property (nonatomic, assign) int64_t roomId;
/// 导航标题
@property (nonatomic, strong) UILabel * navTitleLab;
///导航栏右边按钮
@property (nonatomic, strong) UIButton * rightBtn;

/// tableV
@property (nonatomic, strong) UITableView * tableView;

/// 头部视图
@property (nonatomic, strong) QX9_GCChatRoomDetailHeaderView_MY7 * headerV;


/// 数据
@property (nonatomic, strong) GCFamilyDetailModel * infoModel;
///语聊房
@property (nonatomic, strong) NSArray *roomDatas;
///语聊房总数
@property (nonatomic, assign) int32_t roomTotal;

/// 底部工具条
@property (nonatomic, strong) UIView * bottomV;

/// 红包动画
@property (nonatomic, strong) MWAnimationView *redPackAnimationView;

@end

@implementation QX9_GCChatRoomDetaillViewController_MY7

/// 初始化
/// @param roomId 聊天室id
- (instancetype)initWithChatRoomId:(int64_t)roomId {
    if (self = [super init]) {
        self.roomId = roomId;
    }
    return self;
}

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupView];

    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedMessageBeOutFamily:) name:GCNotification_DidReceivedMessageBeOutFamily object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(reloadAudioRoomList:) name:GCNotification_ReceiveAudioRoomListFirstPage object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(reqFamilyAudioRoomList) name:GCNotification_RequestAudioRoomListFirstPage object:nil];

    
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];

    self.statusBarStyle = MWStatusBarStyleLightContent;
    
    [self setupData];
}
- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - notification

- (void)didReceivedMessageBeOutFamily:(NSNotification *)noti {
    GCMessage *msg = noti.object;
    if (!msg) {
        return;
    }
    WeakSelf(self);
    switch (msg.contentType) {
        case GCSystemContentType_FamilyDiss: {
            [[UIApplication sharedApplication].keyWindow endEditing:YES];
            if (self.roomId == MWCache.user.family.familyId) {
                MWAlerterMaker *alertMaker = [MWAlerterMaker alertTitle:@"该家族已解散" msg:nil leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
                    [weakself.navigationController popToRootViewControllerAnimated:YES];
                } hideWhenTouchOutside:NO];
                alertMaker.alerterId = GCAlerterId_OutFamily;
                [MWAlerter alertMaker:alertMaker];

            }
        }
            break;

        case GCSystemContentType_FamilyOut:
        case GCSystemContentType_VisitorOutFamily:{
            GCSystemMessageContent *content = msg.content;
            
            int64_t outFamilyId = [[content.payload valueForKey:@"familyId"] longLongValue];
            if (self.roomId == outFamilyId) {
                [[UIApplication sharedApplication].keyWindow endEditing:YES];
                MWAlerterMaker *alertMaker = [MWAlerterMaker alertTitle:@"你已经被踢出群聊" msg:nil leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
                    [weakself.navigationController popToRootViewControllerAnimated:YES];
                } hideWhenTouchOutside:NO];
                alertMaker.alerterId = GCAlerterId_OutFamily;
                [MWAlerter alertMaker:alertMaker];
            }
        }
        default:
            break;
    }
}

- (void)reloadAudioRoomList:(NSNotification *)noti {
    MWResponseModel *response = noti.object;
    if (response.data) {
        NSDictionary *dic = [response.data yy_modelToJSONObject];

        if ([dic isKindOfClass:NSDictionary.class] && [dic.allKeys containsObject:@"total"] && [dic.allKeys containsObject:@"roomList"]) {
            self.roomTotal = [[response.data valueForKey:@"total"] intValue];
            self.roomDatas = [response.data valueForKey:@"roomList"];
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.tableView reloadSections:[NSIndexSet indexSetWithIndex:2] withRowAnimation:UITableViewRowAnimationNone];
            });
        } else {
            self.roomTotal = 0;
            self.roomDatas = @[];
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.tableView reloadSections:[NSIndexSet indexSetWithIndex:2] withRowAnimation:UITableViewRowAnimationNone];
            });
        }
    }
}

#pragma mark- initUI
//ui设置
- (void)setupView {
    
    _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleGrouped];
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _tableView.dataSource = self;
    _tableView.delegate = self;
    if (@available(iOS 11.0, *)) {
        _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    }else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    [self.view addSubview:_tableView];
    _tableView.backgroundColor = GCColor_Background;
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - [self bottomVH]);
    }];
    _tableView.estimatedRowHeight = 60;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    [self setExtraCellLineHidden:_tableView];
    
    [self headerV];
    [self.headerV layoutIfNeeded];
    WeakSelf(self);
    
    self.tableView.tableHeaderView = ({
        StrongSelf(self);
        self.headerV;
        
    });
    
    
    [self initNavigationItemWithTitle:nil backgroundColor:nil showLine:NO];
    
    [self.navigationView addSubview:self.navTitleLab];
    [self.navTitleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.top.offset(StatusBar_H);
        make.bottom.offset(0);
    }];
    
    self.navigationItem.leftBarButtonItem.tintColor = [UIColor whiteColor];
   
    self.rightBtn = [UIButton new];
    [self.rightBtn setTitle:self.infoModel.inFamily?@"设置":@"操作" forState:UIControlStateNormal];
    [self.rightBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [self.rightBtn addTarget:self action:@selector(settingAction) forControlEvents:UIControlEventTouchUpInside];
    self.rightBtn.titleLabel.font = GCFont_Regular(16);
    [self.rightBtn sizeToFit];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:self.rightBtn];
}

/// 设置导航栏标题内容
/// @param title 标题
/// @param des 副标题
- (void)setNavTitle:(NSString *)title des:(NSString *)des {
    NSString * str = [NSString stringWithFormat:@"%@\n家族ID:%@",title,des];
    NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:str];
    [attStr addAttributes:@{NSForegroundColorAttributeName:[UIColor whiteColor],NSFontAttributeName:GCFont_Semibold(16)} range:NSMakeRange(0, title.length)];
    [attStr addAttributes:@{NSForegroundColorAttributeName:[UIColor colorWithWhite:1 alpha:0.6],NSFontAttributeName:GCFont_Regular(10)} range:NSMakeRange(title.length,str.length - title.length)];
    
    self.navTitleLab.attributedText = attStr;
}


#pragma mark - request

/// 设置数据
- (void)setupData {
    WeakSelf(self);
   
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.code == GCResponseCodeFailed_FamilyDiss) {
            MWToast.showMsg(@"家族已解散");
            [weakself.navigationController popViewControllerAnimated:YES];
            return;
        }
        
        if (response.isSuccess) {
            GCFamilyDetailModel * model = response.data;
            self.infoModel = model;
            [self setNavTitle:model.info.name des: [NSString stringWithFormat:@"%@",model.info.account]];
            
            [self.rightBtn setTitle:self.infoModel.inFamily?@"设置":@"操作" forState:UIControlStateNormal];
            
            [self.headerV setData:model];
            [self.headerV layoutIfNeeded];
            WeakSelf(self);
            self.tableView.tableHeaderView = nil;
            self.tableView.tableHeaderView = ({
                StrongSelf(self);
                self.headerV;
                
            });
            
            [self.tableView reloadData];
            [self setupBottomView];
            [self reqFamilyAudioRoomList];
        } else {
            
        }
        
    }] getFamilyInfoWithFamilyId:self.roomId];
    
}


- (void)reqFamilyAudioRoomList {
    [self.api getFamilyRoomList:self.infoModel.info.familyId withPos:0 size:5];
}

/// 申请加入家族
- (void)joinFamilyWithApplyBtn:(UIButton *)joinApplyBtn applyText:(NSString *)applyText {
    WeakSelf(self)
    [[[self.api makeDataClass:[GCFamilyPermission class]] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            GCFamilyPermission * model = response.data;
            [weakself joinPermissionCheck:model familyItem:weakself.infoModel joinBtn:joinApplyBtn reason:applyText];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] getFamilyPermissionWithFamilyId:weakself.infoModel.info.familyId];
}

/// cell加入家族按钮 操作， 验证权限 提交申请
/// @param model 权限
/// @param familyItem 家族信息
- (void)joinPermissionCheck:(GCFamilyPermission *)model familyItem:(GCFamilyDetailModel *)familyItem joinBtn:(UIButton *)joinBtn reason:(NSString *)reason {
  
    if (model.anyone) {
          if (model.audit) { //需要条件
              if (reason.length) {
                  [self joinRq:familyItem.info.familyId reason:reason joinBtn:joinBtn];
              } else {
                  [self showApplyWithFamilyItem:familyItem joinBtn:joinBtn];
              }
          } else {
              //不需要条件 直接加入
              [self joinRq:familyItem.info.familyId reason:nil joinBtn:joinBtn];
          }
      } else {
          //判断权限
          BOOL isMan = (MWCache.user.gender == GCGenderTypeMale)?YES:NO;
        
          BOOL enablePermission = isMan?(MWCache.user.wealth.level >= model.joinCondition.maleLevel):(MWCache.user.charm.level >= model.joinCondition.femaleLevel);
          if (enablePermission) {
              if (model.audit) {
                  if (reason.length) {
                      [self joinRq:familyItem.info.familyId reason:reason joinBtn:joinBtn];
                  } else {
                      [self showApplyWithFamilyItem:familyItem joinBtn:joinBtn];
                  }
              } else {
                  //不需要条件 直接加入
                  [self joinRq:familyItem.info.familyId reason:nil joinBtn:joinBtn];
              }
          } else {

              [self showCheckAddition:model familyItem:familyItem joinBtn:joinBtn];
          }
      }
}

/// 申请弹窗
- (void)showApplyWithFamilyItem:(GCFamilyDetailModel *)familyItem joinBtn:(UIButton *)joinBtn {
    //有权限提交申请
    UITextView * applyTf = [UITextView new];
    applyTf.showsHorizontalScrollIndicator = NO;
    applyTf.delegate = self;
    applyTf.text =  [NSString stringWithFormat:@"我是%@，希望能够加入你们的家族",MWCache.user.nickname];
    applyTf.backgroundColor = GCColor_Background;
    applyTf.frame = CGRectMake(0, 0, Screen_W, 100);
    applyTf.layer.cornerRadius = 5;
    applyTf.clipsToBounds = YES;
    
    [MWAlerter alertFamilyWithTitle:@"申请理由" des:nil cusCenterView:applyTf sureBtnText:@"申请加入" closeAction:^(UIView *cusCenterView) {
        
        UITextView * tf = (UITextView *)cusCenterView;
        [self joinRq:familyItem.info.familyId reason:tf.text joinBtn:joinBtn];
    }];
}

/// 权限判断 推荐
- (void)showCheckAddition:(GCFamilyPermission *)model familyItem:(GCFamilyDetailModel *)familyItem joinBtn:(UIButton *)joinBtn {
    
    BOOL isMan = (MWCache.user.gender == GCGenderTypeMale)?YES:NO;
    NSString *msg = @"";
    if(isMan) {
        msg =  [NSString stringWithFormat:@"该家族设置了土豪等级%lld级以上才可加入，再看看其他家族吧", model.joinCondition.maleLevel];
    } else {
        msg =  [NSString stringWithFormat:@"该家族设置了魅力等级%lld级以上才可加入，再看看其他家族吧", model.joinCondition.femaleLevel];
    }
    
    // 申请失败获取推荐的数据
    [GCIMModuleService alertFamilyRecommendNoDataBlk:^{
        [MWAlerter alertTitle:@"温馨提示" msg:msg leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
            
        } hideWhenTouchOutside:YES];
        
    } title:@"提示" des:msg];
}

/// 加入请求
/// @param familyId 家族id
/// @param reason 理由
- (void)joinRq:(int64_t)familyId reason:(NSString *)reason joinBtn:(UIButton *)joinBtn {
    WeakSelf(self);
   
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            //已加入
            GCFamilyApplyStatus status = (GCFamilyApplyStatus)[response.data[@"status"] intValue];
            if (status == GCFamilyApplyStatusAccept) {
                //刷新页面
                self.infoModel.applyStatus = GCFamilyApplyStatusAccept;
                [self setupBottomView];
                
                //进入聊天
                [GCIMModuleService enterFamilyChatWithFamilyId:self.roomId];
                return;
            }
            
            MWToast.showMsg(@"申请已提交");
            if (status == GCFamilyApplyStatusApply) {
                self.infoModel.applyStatus = GCFamilyApplyStatusApply;
                joinBtn.enabled = NO;
                [joinBtn setTitle:@"申请等待审核" forState:UIControlStateNormal];
                [joinBtn setTitleEdgeInsets:UIEdgeInsetsZero];
                [self.redPackAnimationView stop];
                self.redPackAnimationView.hidden = YES;
                [self.redPackAnimationView removeFromSuperview];
                self.redPackAnimationView = nil;
            }
        } else {
             MWToast.showMsg(response.msg);
        }
    }] applyJoinFamilyWithFamilyId:familyId reason:reason];
}

#pragma mark - bottom View about

- (CGFloat)bottomVH {
    return 50 + 8*2 + SafeArea_H;
}

- (UIView *)bottomV {
    if (!_bottomV) {
        _bottomV = [UIView new];
        [self.view addSubview:_bottomV];
        [_bottomV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.tableView.mas_bottom);
            make.left.right.offset(0);
            make.height.mas_equalTo([self bottomVH]);
        }];
    }
    return _bottomV;
}

- (void)setupInfamilyBottomSubviews {
    WeakSelf(self);
    //加入
    UIButton * signInBtn = [UIButton new];
    [signInBtn setTitle:@"签到" forState:UIControlStateNormal];
    [signInBtn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
    [signInBtn setImage:[GCIMModuleService imageNamed:@"im_family_signIn"] forState:UIControlStateNormal];
    signInBtn.titleLabel.font = GCFont_Regular(11);
    [signInBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
       //签到
        [[weakself.api makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                MWToast.showMsg(@"签到成功");
            } else {
                if (response.code == GCResponseCodeFailedSendMsg_FamilyFreed) {
                    if (MWCache.user.family.familyId == weakself.roomId && MWCache.user.family.role == GCFamilyMemberRoleTypeLeader) {
                        [GCReportModuleService requestFamilyFreedStatus:MWCache.user.family.account familyId:MWCache.user.family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {

                        }];
                    } else {
                        MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
                    }
                } else {
                    MWToast.showMsg(response.msg);
                }
            }
        }] familySignInWithId:weakself.roomId];
        
    }];
    [self.bottomV addSubview:signInBtn];
    [signInBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(14);
        make.left.offset(36);
        make.width.mas_equalTo(30);
        make.height.mas_equalTo(40);
    }];
    [signInBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:2];
    
    UIButton * shareBtn = [UIButton new];
    [shareBtn setTitle:@"邀请" forState:UIControlStateNormal];
    [shareBtn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
    [shareBtn setImage:[GCIMModuleService imageNamed:@"im_family_share"] forState:UIControlStateNormal];
    
    shareBtn.titleLabel.font = GCFont_Regular(11);
    [shareBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
       //分享
        QX9_GCShareItem_MY7 * shareItem = [QX9_GCShareItem_MY7 new];
        shareItem.title = [NSString stringWithFormat:@"邀请你加入%@家族 %@ （ID：%@)；",kAppName,weakself.infoModel.info.name,weakself.infoModel.info.account];
        shareItem.des = @"家族派对，更好玩！";
        shareItem.contentId = weakself.roomId;
        shareItem.iconUrl = weakself.infoModel.info.avatar;
        shareItem.shareType = GCShareContentTypeFamily;
        shareItem.contentUrl = @"";
        
        [MWAlerter alertShareWithItem:shareItem];
        
    }];
    [self.bottomV addSubview:shareBtn];
    [shareBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(14);
        make.left.equalTo(signInBtn.mas_right).offset(36);
        make.width.mas_equalTo(30);
        make.height.mas_equalTo(40);
    }];
    [shareBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:2];
    
    
    UIButton * goChatBtn = [UIButton new];
    [goChatBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
    [goChatBtn setTitle:@"进入聊天" forState:UIControlStateNormal];
    [goChatBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];

    goChatBtn.titleLabel.font = GCFont_Regular(16);
    goChatBtn.layer.cornerRadius = 10;
    goChatBtn.clipsToBounds = YES;
    [goChatBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        //进入聊天
        [GCIMModuleService enterFamilyChatWithFamilyId:weakself.roomId];
    }];
    [self.bottomV addSubview:goChatBtn];
    [goChatBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(8);
        make.left.equalTo(shareBtn.mas_right).offset(50);
        make.right.offset(-16);
        make.height.mas_equalTo(50);
    }];
}

- (void)setupNormalBottomSubviews {
    WeakSelf(self);
    //未加入
    UIButton * goChatInGuessBtn = [UIButton new];
    [goChatInGuessBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Background] forState:UIControlStateNormal];
    [goChatInGuessBtn setTitle:@"进入聊天室(游客)" forState:UIControlStateNormal];
    [goChatInGuessBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
    
    goChatInGuessBtn.titleLabel.font = GCFont_Regular(16);
    goChatInGuessBtn.layer.cornerRadius = 10;
    goChatInGuessBtn.clipsToBounds = YES;
    [goChatInGuessBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        
        //进入聊天
        [GCIMModuleService enterFamilyChatWithFamilyId:weakself.roomId];
    }];
    [self.bottomV addSubview:goChatInGuessBtn];
    [goChatInGuessBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(8);
        make.left.offset(16);
        make.right.equalTo(self.bottomV.mas_centerX).offset(-5);
        make.height.mas_equalTo(50);
    }];
    
    UIButton * joinApplyBtn = [UIButton new];
    [joinApplyBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
    [joinApplyBtn setBackgroundImage:[UIImage imageWithColor:[GCColor_Red colorWithAlphaComponent:.3]] forState:UIControlStateDisabled];
    BOOL hasRedPack = self.infoModel.joinReward && self.infoModel.joinReward.status == GCFamilyJoinRewardStatusOpen;
    if (hasRedPack && self.infoModel.applyStatus != GCFamilyApplyStatusApply) {
        [joinApplyBtn setTitle:@"加入领红包" forState:UIControlStateNormal];
        [joinApplyBtn setTitleEdgeInsets:UIEdgeInsetsMake(0, 26, 0, 0)];
        [joinApplyBtn addSubview:self.redPackAnimationView];
        [self.redPackAnimationView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(22, 22));
            make.centerY.mas_equalTo(0);
            make.centerX.mas_equalTo(-38);
        }];
        [self.redPackAnimationView playWithCompletion:nil];
    } else {
        [joinApplyBtn setTitle:@"申请加入" forState:UIControlStateNormal];
        [joinApplyBtn setTitle:@"申请等待审核" forState:UIControlStateDisabled];
    }
    
    [joinApplyBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    joinApplyBtn.enabled = !(self.infoModel.applyStatus == GCFamilyApplyStatusApply);
    
    joinApplyBtn.titleLabel.font = GCFont_Regular(16);
    joinApplyBtn.layer.cornerRadius = 10;
    joinApplyBtn.clipsToBounds = YES;
    WeakSelf(joinApplyBtn);
    [joinApplyBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        //权限判断
        
        //不为审核中 可再点击申请
        if (weakself.infoModel.applyStatus != GCFamilyApplyStatusApply) {
            
            if (hasRedPack) {
                GCFamilyJoinRedPackAlertViewModel *alertModel = [[GCFamilyJoinRedPackAlertViewModel alloc] init];
                alertModel.familyIcon = weakself.infoModel.info.avatar;
                alertModel.familyName = weakself.infoModel.info.name;
                alertModel.familySlogan = weakself.infoModel.joinReward.attach;
                alertModel.joinNum = weakself.infoModel.joinReward.receiveNum;
                alertModel.familyId = weakself.infoModel.info.familyId;
                MWAlerter *alerter = [MWAlerter alertFamilyJoinRedPackViewWithViewModel:alertModel];
                __weak typeof(alerter) weakAlerter = alerter;
                alertModel.closeHandler = ^{
                    [weakAlerter hide];
                };
                alertModel.joinHandler = ^(BOOL canGetRedPackAfterJoin, NSString * _Nullable error) {
                    [weakAlerter hide];
                    if (error) {
                        MWToast.show(error);
                        return;
                    }
                    if (canGetRedPackAfterJoin) {
                        [weakself joinFamilyWithApplyBtn:weakjoinApplyBtn applyText:[NSString stringWithFormat:@"我是%@，希望能够加入你们的家族",MWCache.user.nickname]];
                    } else {
                        [MWAlerter alertTitle:@"提示" msg:@"当前红包暂时不可用，是否继续加入家族？" leftTitle:@"取消" leftAction:^(MWAlerter *alerter) {
                            
                        } rightTitle:@"继续申请加入" rightAction:^(MWAlerter *alerter) {
                            [weakself joinFamilyWithApplyBtn:weakjoinApplyBtn applyText:[NSString stringWithFormat:@"我是%@，希望能够加入你们的家族",MWCache.user.nickname]];
                        } hideWhenTouchOutside:YES];
                    }
                };
                return;
            }
            if (MWCache.user.family.familyId > 0) {
                MWToast.showMsg(@"你已有家族");
                return;
            }
            [weakself joinFamilyWithApplyBtn:weakjoinApplyBtn applyText:nil];
        }
    }];
    
    [self.bottomV addSubview:joinApplyBtn];
    [joinApplyBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(8);
        make.right.offset(-16);
        make.left.equalTo(self.bottomV.mas_centerX).offset(5);
        make.height.mas_equalTo(50);
    }];
    
    //公开显示 游客可进入按钮
    BOOL isPublic = self.infoModel.permission.isPublic;
    
    if (!isPublic) {
        goChatInGuessBtn.hidden = YES;
        [joinApplyBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(8);
            make.right.offset(-16);
            make.left.offset(16);
            make.height.mas_equalTo(50);
        }];
    }
}

/// 底部展示
- (void)setupBottomView {
    if (_bottomV) {
        [_bottomV.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    }
    if (self.infoModel.inFamily) {
        [self setupInfamilyBottomSubviews];
    } else {
        [self setupNormalBottomSubviews];
    }
}


#pragma mark- TableView DataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 3;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    switch (indexPath.section) {
        case 0: {
            static NSString *CellIdentifierBoss = @"GCFamilyDetailBossCell";
            
            QX9_GCFamilyDetailBossCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierBoss];
            if (cell == nil) {
                
                cell = [[QX9_GCFamilyDetailBossCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierBoss];
            }
            
            [cell setCellData:self.infoModel.leader];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.accessoryType = UITableViewCellAccessoryNone;
            return cell;

        }
            break;
        case 1 : {
            //成员
            
            static NSString *CellIdentifierMem = @"GCFamilyDetailMemCell";
            
            QX9_GCFamilyDetailMemCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierMem];
            if (cell == nil) {
                
                cell = [[QX9_GCFamilyDetailMemCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierMem];
            }
            
            [cell setCellData:self.infoModel];
            
            WeakSelf(self);
            [cell setItemClickBlk:^(GCFamilyMemberModel * _Nonnull mem) {
               //点击跳转到用户详情
                UIViewController *userVc = [GCMineModuleService getUserInfoViewController:mem.info.userId withFromType:GCUserDetailFromTypeFamilyDetail];
                [weakself.navigationController pushViewController:userVc animated:YES];
            }];
            
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.accessoryType = UITableViewCellAccessoryNone;
            return cell;
        }
            break;
        case 2 : {
            //语聊房
            QX9_GCFamilyDetailAudioRoomCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCFamilyDetailAudioRoomCell_MY7.class)];
            if (cell == nil) {
                cell = [[QX9_GCFamilyDetailAudioRoomCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:NSStringFromClass(QX9_GCFamilyDetailAudioRoomCell_MY7.class)];
            }
            [cell attachData:self.roomDatas];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.accessoryType = UITableViewCellAccessoryNone;
            
            return cell;
        }
            break;
            
        default:
            break;
    }

    return UITableViewCell.new;
}

#pragma mark TableView Delegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    //点击cell操作
    if (indexPath.section == 0) {
        //点击跳转到用户详情
         UIViewController *userVc = [GCMineModuleService getUserInfoViewController:self.infoModel.leader.info.userId withFromType:GCUserDetailFromTypeFamilyDetail];
         [self.navigationController pushViewController:userVc animated:YES];
    }
}

- (void)setExtraCellLineHidden: (UITableView *)tableView{
    //隐藏多余的cell分割线
    UIView *view =[ [UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
}

#pragma mark- tableV headView Custom
- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    
    switch (section) {
        case 1:case 2: {
            UIButton * headView = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 38)];
            UILabel * desLab = [[UILabel alloc] initWithFrame:CGRectMake(10, 0, Screen_W - 20, 25)];
            if (section == 1) {
                [headView addTarget:self action:@selector(memberListAction) forControlEvents:UIControlEventTouchUpInside];
                desLab.text = [NSString stringWithFormat:@"家族成员:(%lld)",self.infoModel.info.memberNum];
            } else {
                [headView addTarget:self action:@selector(audioRoomListAction) forControlEvents:UIControlEventTouchUpInside];
                desLab.text = [NSString stringWithFormat:@"语聊房 (%d)",self.roomTotal];
            }
            
            desLab.textColor = GCColor_Text4;
            desLab.font = GCFont_Regular(14);
            [headView addSubview:desLab];
            [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
                make.centerY.offset(0);
                make.left.offset(16);
            }];
            
            UIImageView * arrowImgV = [UIImageView new];
            arrowImgV.image = [GCIMModuleService imageNamed:@"setting_icon_next_gray"];
            [headView addSubview:arrowImgV];
            [arrowImgV mas_makeConstraints:^(MASConstraintMaker *make) {
                make.centerY.offset(0);
                make.right.offset(-16);
                make.width.height.mas_equalTo(22);
            }];
            
            headView.backgroundColor = [UIColor clearColor];
            return headView;
        }
            break;
        default:
            break;
    }
    return nil;
}
- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    return [UIView new];
}
- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    if (section == 0) {
        return 10;
    }
    return 38;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return CGFLOAT_MIN ;
}

#pragma mark- UITextViewDelegate
- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)string {
 
    //敲删除键
    if ([string length]==0) {
        return YES;
    }
    

    //字数限制
    int limitNum = 100;
    
    if ([NSString getStringLengthWithString:textView.text]>=limitNum) {
        MWToast.showMsg(@"最多只能输入100个字");
        return NO;
    }
        
    
    //获得当前输入框内的字符串
    NSMutableString *fieldText=[NSMutableString stringWithString:textView.text];
    [fieldText replaceCharactersInRange:range withString:string];
     //黏贴 截图内容
    NSString *finalText=[fieldText copy];
    if ([NSString getStringLengthWithString:finalText]>=limitNum) {
        
        textView.text = [NSString subStringWithEmoji:finalText limitLength:limitNum];
        return NO;
    }
    return YES;
}

#pragma mark- Event

/// 设置响应
- (void)settingAction {
    if (!self.infoModel) {
        return;
    }
    if (self.infoModel.inFamily) {
        //已加入 跳转到设置
        QX9_GCChatSettingViewController_MY7 * vc = [[QX9_GCChatSettingViewController_MY7 alloc] initWithFamilyId:self.roomId];
        [self.navigationController pushViewController:vc animated:YES];
//        MWToast.showMsg(@"跳转设置");
        
    } else {
        //未加入
        BOOL isFollowFamily = self.infoModel.follow;
        WeakSelf(self);
        [MWAlerter alertSheetTitle:@"操作" items:@[isFollowFamily?@"取消关注":@"关注",@"举报"] itemAction:^(MWAlerter *alerter, NSInteger index) {
            if (index == 0) {
                //关注/取消关注
                [[weakself.api makeCompletionHandler:^(MWResponseModel *response) {
                    if (response.isSuccess) {
                        weakself.infoModel.follow = !isFollowFamily;
                        MWToast.showMsg(@"操作成功");
                    } else {
                        MWToast.showMsg(response.msg);
                    }
                    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidPayOrCancelAttentionFamily object:nil];
                }] focusOnFamilyWithFamilyId:weakself.roomId follow:!isFollowFamily];
                
            } else if (index == 1) {
                // 家族举报
                [GCReportModuleService showReportReasonListWithCurrentVC:weakself targetType:GCReportTargetTypeFamily targetId:weakself.roomId beReportedUserId:weakself.infoModel.info.owner message:nil reportResulltBlock:^(BOOL isSuccess) {
                    if (isSuccess) {
                        GCLog(@"家族举报成功");
                    }
                    else{
                        GCLog(@"家族举报失败");
                    }
                }];
            }
            
        }];
        
    }
    
    
}

/// 到成员列表
- (void)memberListAction {
    QX9_GCMemberListViewController_MY7 * vc = [[QX9_GCMemberListViewController_MY7 alloc] init];
    vc.familyId = self.roomId;
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)audioRoomListAction {
    GCLog(@"pst家族首页-点击打开语聊房列表");
    GCLog(@"pst当前是否有语聊房列表弹窗：%@",[MWAlerter getAlerterId:GCAlerterId_RoomListVC]);
    WeakSelf(self);
    UIViewController *roomListVC = [GCRoomModuleService getAudioRoomListViewControllerWithFamilyId:self.infoModel.info.familyId createRoomHandler:^{
        StrongSelf(self);
        // 关闭弹窗
        [MWAlerter hideAlerterId:GCAlerterId_RoomListVC];
        // 创建房间
        UIViewController *createRoomVC = [GCRoomModuleService getCreateAudioRoomViewControllerWithFamilyId:self.infoModel.info.familyId];
        [self.navigationController pushViewController:createRoomVC animated:YES];
    } enterRoomHandler:^(int64_t roomId) {
        // 进入语聊房
        [GCRoomModuleService enterAudioRoom:roomId mode:GCRoomModeFamily completion:^(MWResponseModel *response) {
            if (response.isSuccess) {
                // 关闭弹窗
                [MWAlerter hideAlerterId:GCAlerterId_RoomListVC];
            }
        }];
    }];
    MWAlerterMaker *maker = [MWAlerterMaker alertChildVc:roomListVC cornerRadius:24 height:428 - 34 + SafeArea_H toParentVc:self];
    maker.alerterId = GCAlerterId_RoomListVC;
    [MWAlerter alertMaker:maker];
}


#pragma mark- Setting Getting
- (UILabel *)navTitleLab {
    if (!_navTitleLab) {
        _navTitleLab = [[UILabel alloc] init];
        _navTitleLab.textColor = [UIColor whiteColor];
        _navTitleLab.textAlignment = NSTextAlignmentCenter;
        _navTitleLab.numberOfLines = 2;
    }
    return _navTitleLab;
}



- (QX9_GCChatRoomDetailHeaderView_MY7 *)headerV {
    if (!_headerV) {
        _headerV = [[QX9_GCChatRoomDetailHeaderView_MY7 alloc] init];
        WeakSelf(self);
        
        [_headerV setMoreDesBlk:^(NSString * _Nonnull infoStr) {
           //公告更多
            StrongSelf(self);
            [MWAlerter alertFamilyWithTitle:@"家族宣言" des:self.infoModel.info.manifesto cusCenterView:nil sureBtnText:nil closeAction:^(UIView *cusCenterView) {
                    
            }];
        }];
        [_headerV setWeekRankBlk:^(int64_t familyId) {
            // 1.0.8 需求暂时屏蔽
            return;
           //周排行
            StrongSelf(self);
            UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getRankWebUrlWithType:GCRankingTypeFamily secondIndex:GCRankingSecTabTypeWeek]];
            
            [self.navigationController pushViewController:vc animated:YES];
        }];
        [_headerV setTotalRankBlk:^(int64_t familyId) {
            // 1.0.8 需求暂时屏蔽
            return;
            //总排行
            StrongSelf(self);
            UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getRankWebUrlWithType:GCRankingTypeFamily secondIndex:GCRankingSecTabTypeTotal]];
            
            [self.navigationController pushViewController:vc animated:YES];
        }];
        
    }
    return _headerV;
}

- (MWAnimationView *)redPackAnimationView {
    if (!_redPackAnimationView) {
        _redPackAnimationView = [[MWAnimationView alloc] init];
        _redPackAnimationView.loopAnimationCount = -1;
        _redPackAnimationView.backgroundBehavior = MWLottieBackgroundBehaviorPauseAndRestore;
        [_redPackAnimationView attachFileName:@"im_chat_join_redpack" bundle:GCIMModuleService.assetsBundle];
    }
    return _redPackAnimationView;
}
        

@end
