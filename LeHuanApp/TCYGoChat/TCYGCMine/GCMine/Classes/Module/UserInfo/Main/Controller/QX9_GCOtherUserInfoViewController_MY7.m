//
//  GCOtherUserInfoViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/15.
//

#import "QX9_GCOtherUserInfoViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCUserDetailModel.h>
#import <GCPublic/GCGiftModel.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/GCMomentModuleService.h>
#import <GCPublic/MWDataSync+Extension.h>
#import <GCPublic/UIButton+Extension.h>
#import <GCPublic/GCReportModuleService.h>
#import <GCPublic/GCGiftAlertViewModel.h>
#import <GCPublic/GCCommonDatabase.h>
#import <GCPublic/MWAlerter+GCExtension.h>
#import <GCPublic/NSDate+Extension.h>
#import <GCPublic/GCRtcInfo.h>

#import <YYCategories/YYCategoriesMacro.h>

#import "QX9_GCUserInfoHeaderView_MY7.h"
#import "QX9_GCUserInfoPhotoCell_MY7.h"
#import "QX9_GCUserInfoAblumViewController_MY7.h"
#import "QX9_GCUserInfoTagCell_MY7.h"
#import "QX9_GCUserInfoBaseInfoCell_MY7.h"
#import "QX9_GCUserInfoAuthCell_MY7.h"
#import "QX9_GCUserInfoIntroduceCell_MY7.h"
#import "QX9_GCUserInfoFamilyCell_MY7.h"
#import "QX9_GCUserInfoSignatureCell_MY7.h"
#import "QX9_GCUserInfoGiftCell_MY7.h"


#import "QX9_GCBrowserViewController_MY7.h"

#import "QX9_GCAuthViewController_MY7.h"

#import "QX9_GCUserGiftCellItem_MY7.h"
#import "QX9_GCUserMomentItemModel_MY7.h"


#import "QX9_GCSignAlertView_MY7.h"

#import "MWAlerter+Mine.h"
#import "QX9_GCPhotoWallModel_MY7.h"
#import "TCYGCApi+Interaction.h"
#import "TCYGCVideoRecommendModel.h"
#import "QX9_GCPlistInfo_MY7.h"
#import "QX9_GCOpenVIPViewController_MY7.h"
#import "QX9_GCPhotoListModel_MY7.h"

typedef enum : NSUInteger {
    GCOtherUserInfoTypeMoment, //动态
    GCOtherUserInfoTypeMyPhoto, //照片
    GCOtherUserInfoTypeBaseInfo, //基础资料
    GCOtherUserInfoTypeAuth, //认证
    GCOtherUserInfoTypeIntroduce, //自我介绍
    GCOtherUserInfoTypeFamily, //家族
    GCOtherUserInfoTypeTag,  //标签
    GCOtherUserInfoTypeSignature, //个性签名
    GCOtherUserInfoTypeGift,  //礼物
} GCOtherUserInfoType;


typedef enum : NSUInteger {
    GCOtherMoreItemTypeRemark, //设置备注名
    GCOtherMoreItemTypeRecommand, //推荐给好友
    GCOtherMoreItemTypeCancelFocus , //取消关注
    GCOtherMoreItemTypeRemoveFans, //移除粉丝
    GCOtherMoreItemTypeReport, //举报
    GCOtherMoreItemTypeBlack, //拉黑
    
} GCOtherMoreItemType; //更多操作类型

@interface QX9_GCOtherUserInfoViewController_MY7 ()<UIScrollViewDelegate>

/// tableV头部滚动视图
@property (nonatomic, strong) QX9_GCUserInfoHeaderView_MY7 * headerView;
/// 数据源
@property (nonatomic, strong) NSMutableArray * dataArr;

/// 导航标题
@property (nonatomic, strong) UILabel * navTitleLab;
/// 导航 更多按钮
@property (nonatomic, strong) UIButton * navMoreBtn;
/// 底部视图 心动 私信
@property (nonatomic, strong) UIView * bottomView;

/// 底部视图 移除黑名单
@property (nonatomic, strong) UIView * bottomRemoveBlackView;

// 用户id
@property (nonatomic, assign) int64_t userId;

/// 用户信息
@property (nonatomic, strong) GCUserDetailModel * userDetail;

/// 收到的礼物列表
@property (nonatomic, strong) NSArray <QX9_GCUserGiftCellItem_MY7 *> * giftArr;

/// 最新动态
@property (nonatomic, strong) NSMutableArray <GCUserMomentItem *> * momentArr;
// 动态 模型
@property (nonatomic, strong) QX9_GCUserMomentItemModel_MY7 * momentModel;

/// 照片
@property (nonatomic, strong) NSMutableArray <QX9_GCAlbumPhotoModel_MY7 *> * photoArr;
// 照片 模型
@property (nonatomic, strong) QX9_GCPhotoListModel_MY7 * photoModel;

/// 是否上报过了，详情
@property (nonatomic, assign) BOOL isUploadTraceForVisit;

/// 接口全部完成后统一刷新控制
@property (nonatomic, strong) dispatch_group_t group;

/// 注销毛玻璃
@property(nonatomic, strong) UIVisualEffectView *effectView;
/// 视频推荐信息
@property (nonatomic, strong) GCRecommendApplyModel *videoRecommendInfo;

/// 真人照片
@property (nonatomic, strong) NSMutableArray<QX9_GCAlbumPhotoModel_MY7 *> *realPhotoArray;


@end

@implementation QX9_GCOtherUserInfoViewController_MY7

/// 他人用户详情
/// @param userId 用户id
- (instancetype)initWithUserId:(int64_t)userId {
    if (self = [super init]) {
        self.userId = userId;
        
    }
    return self;
}

#pragma mark- cycle life

- (void)dealloc {
    GCLog(@"dealloc success");
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    self.group = dispatch_group_create();
    [self setupNavBar];
    [self setupUI];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if(![self hasWeChatAlertView]){
        [self setData];
        [self.headerView startPlayVideoIfNeed];
    }
    
}
- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    [MWAudioPlayer stop];
    [AFPlayerView stopPlayer:GCPlayerId_UserInfoVideoReocommend];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    
}

- (BOOL)hasWeChatAlertView
{
    UIView *applyWeChatView = (UIView *)[self.view viewWithTag:979797];
    
    return  applyWeChatView != nil;
}

#pragma mark- Data
/// 设置数据
- (void)setData {
    dispatch_group_enter(self.group);
    
    // 获取用户信息数据
    @weakify(self);
    [[[self.api makeDataClass:[GCUserDetailModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        @strongify(self);
        if (response.isSuccess) {
            
            GCUserDetailModel * userDetail = response.data;
            self.userDetail = userDetail;
            
            //有就添加 没有不添加
            NSMutableArray * tmpInfoArr = [NSMutableArray array];
            if ([QX9_GCUserInfoBaseInfoCell_MY7 getBaseInfoArrWithUserInfo:userDetail.user].count) {
                [tmpInfoArr addObject:@{@"title":@"基本资料",@"tag":@(GCOtherUserInfoTypeBaseInfo)}];
            }
            if (userDetail) {
                [tmpInfoArr addObject:@{@"title":@"认证信息",@"tag":@(GCOtherUserInfoTypeAuth)}];
            }
            if (userDetail.user.introduction.length) {
                [tmpInfoArr addObject:@{@"title":@"自我介绍",@"tag":@(GCOtherUserInfoTypeIntroduce)}];
            }
            
            if ([userDetail.user.label componentsSeparatedByString:@","].count && ![NSString isJsonString:userDetail.user.label]) {
                
                [tmpInfoArr addObject:@{@"title":@"我的标签",@"tag":@(GCOtherUserInfoTypeTag)}];
            }
            if (userDetail.user.signature.length) {
                [tmpInfoArr addObject:@{@"title":@"个性签名",@"tag":@(GCOtherUserInfoTypeSignature)}];
            }
            
            if (!userDetail.privacy.hideGift) { //是否隐藏
                dispatch_group_enter(self.group);
                //获取收到的礼物
                @weakify(self);
                [[[self.api makeDataClass:GCGiftWallListModel.class] makeSuccessHandler:^(MWResponseModel *response) {
                    @strongify(self);
                    GCGiftWallListModel *resData = (GCGiftWallListModel *)response.data;
                    //数据转换
                    self.giftArr = [QX9_GCUserGiftCellItem_MY7 getGiftCellItemFrom:resData.gifts];
                    if (self.giftArr.count) { //是否隐藏
                        NSPredicate * pre = [NSPredicate predicateWithFormat:@"tag=%@",@(GCOtherUserInfoTypeGift)];
                        BOOL hasAddGift = [self.dataArr filteredArrayUsingPredicate:pre].count;
                        if (!hasAddGift) {
                            [self.dataArr addObject:@{@"title":@"收到礼物",@"tag":@(GCOtherUserInfoTypeGift)}];
                        }
                    }
//                    [weakSelf.tableView reloadData];
                    dispatch_group_leave(self.group);
                    
                    
                }]  getGiftWallWithUseId:self.userId pos:0 size:12];
            }
            
            if (self.momentArr.count) {
               // [tmpInfoArr insertObject:@{@"title":@"最新动态",@"tag":@(GCOtherUserInfoTypeMoment)} atIndex:0];
            }
 
            self.dataArr = tmpInfoArr;
            
            [self.headerView setData:userDetail];
            self.tableView.tableHeaderView = self.headerView;
            
            self.navTitleLab.text = userDetail.user.disPlayName;
            GCSetRedUserName(userDetail.user,self.navTitleLab);
            
//            [weakSelf.tableView reloadData];
            
    //是否被拉黑名单
            [self setupUIIsInBlackList:userDetail.block];
            
            // 用户已注销
            if (self.userDetail.user.revoked == GCAccountRevokedStatusRevoked) {
                // 注销弹窗
                [self showRevokedView];
            }
            else{
                self.effectView.hidden = YES;
            }
            
        }
        dispatch_group_leave(self.group);
    }] getUserInfoDetailWithUserId:self.userId access:YES];
    
    //获取动态
    [self getMomentRequestIsRefresh:YES];
    
    // 获取相册数据
    [self getAlbumRequestIsRefresh:YES];
    

    
    dispatch_group_notify(self.group, dispatch_get_main_queue(), ^{


        NSPredicate * preMoment = [NSPredicate predicateWithFormat:@"tag=%@",@(GCOtherUserInfoTypeMoment)];
        BOOL hasAddMomentCell = [self.dataArr filteredArrayUsingPredicate:preMoment].count;
        if (!hasAddMomentCell && self.momentArr.count) {
            // NSInteger index = (self.momentArr.count <= 0) ? 0 :1;
            [self.dataArr insertObject:@{@"title":@"最新动态",@"tag":@(GCOtherUserInfoTypeMoment)} atIndex:0];
        }
        
        NSPredicate * prePhoto = [NSPredicate predicateWithFormat:@"tag=%@",@(GCOtherUserInfoTypeMyPhoto)];
        BOOL hasAddAlbum = [self.dataArr filteredArrayUsingPredicate:prePhoto].count;
        if (!hasAddAlbum &&  self.photoArr.count) {
           // NSInteger index = (self.momentArr.count <= 0) ? 0 :1;
            [self.dataArr insertObject:@{@"title":@"个人相册",@"tag":@(GCOtherUserInfoTypeMyPhoto)} atIndex:0];
        }
        
        [self.headerView setPhotoArr:nil];

        [self.tableView reloadData];
    });
}



/// 获取最新动态
/// @param refresh 数据刷新
- (void)getMomentRequestIsRefresh:(BOOL)refresh {
    
    if (refresh) {
        self.momentModel = nil;
    }
    dispatch_group_enter(self.group);
    //动态获取
    @weakify(self);
    [[[self.api makeDataClass:[QX9_GCUserMomentItemModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        @strongify(self);
        if (response.isSuccess) {
            QX9_GCUserMomentItemModel_MY7 * momentModel = (QX9_GCUserMomentItemModel_MY7 *)response.data;
            
            if (refresh) {
                [self.momentArr removeAllObjects];
            }
            self.momentModel = momentModel;
            [self.momentArr addObjectsFromArray:momentModel.items];
            
           
      
//            [weakSelf.tableView reloadData];
            dispatch_group_leave(self.group);
        }
    }] getUserInfoNewestMomentWithUserId:self.userId pos:self.momentModel.nextPos size:20];
   
}

/// 获取相册
/// @param refresh 数据刷新
- (void)getAlbumRequestIsRefresh:(BOOL)refresh {
    
    if (refresh) {
        self.photoModel = nil;
    }
    dispatch_group_enter(self.group);
    @weakify(self);
    [[[self.api makeDataClass:[QX9_GCPhotoListModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        @strongify(self);
        if (response.isSuccess) {
            QX9_GCPhotoListModel_MY7 * model = (QX9_GCPhotoListModel_MY7 *)response.data;
            if (refresh) {
                [self.photoArr removeAllObjects];
            }
            self.photoModel = model;
            [self.photoArr addObjectsFromArray:model.list];
            
        }
        dispatch_group_leave(self.group);
    }] getPhotoListWithPos:0 size:20 userId:self.userId];
}


#pragma mark- initUI

/// 配置导航栏按钮
- (void)setupNavBar {

    [self initNavigationItemWithTitle:@"" backgroundColor:[UIColor whiteColor] showLine:NO];
    self.navigationView.backgroundColor = [UIColor clearColor];
 
    UIButton * navLeftBtn = [UIButton new];
    [navLeftBtn setImage:[GCMineModuleService imageNamed:@"userInfo_nav_left"] forState:UIControlStateNormal];
    [navLeftBtn addTarget:self action:@selector(backAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:navLeftBtn];
    [navLeftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.width.height.mas_equalTo(30);
        make.centerY.offset(StatusBar_H/2);
    }];
    
    UILabel * titleLab = [UILabel new];
    titleLab.textColor = GCColor_Text1;
    titleLab.font = GCFont_Regular(16);
    titleLab.textAlignment = NSTextAlignmentCenter;
    [self.navigationView addSubview:titleLab];
    [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.width.lessThanOrEqualTo(@(Screen_W - 80*2));
        make.centerY.offset(StatusBar_H/2);
    }];
    titleLab.alpha = 0;
    self.navTitleLab = titleLab;
    
    UIButton * navMoreBtn = [UIButton new];
    [navMoreBtn setImage:[GCMineModuleService imageNamed:@"userInfo_nav_right"] forState:UIControlStateNormal];
    [navMoreBtn addTarget:self action:@selector(moreAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:navMoreBtn];
    [navMoreBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.width.height.mas_equalTo(30);
        make.centerY.offset(StatusBar_H/2);
    }];
    self.navMoreBtn = navMoreBtn;

}
// 毛玻璃
-(UIVisualEffectView *)effectView{
    if (!_effectView) {
        _effectView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect mwui_effectWithBlurRadius:20]];
        _effectView.frame = self.view.bounds;
        [self.view addSubview:_effectView];
    }
    return _effectView;
}
//初始化UI
- (void)setupUI {

    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.offset(0);
        make.height.mas_equalTo(Screen_H);
    }];
    _tableView.estimatedRowHeight = 60;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _tableView.bounces = NO;
}


/// 黑名单 和 非黑名单底部显示
/// @param inBlack 是否黑名单
- (void)setupUIIsInBlackList:(BOOL)inBlack {
    
    CGFloat bottomH = 56 + SafeArea_H;
    
    _tableView.contentInset = UIEdgeInsetsMake(0, 0, bottomH, 0);
    
    if (!inBlack) {
        self.navMoreBtn.hidden = NO;
        
        if (self.bottomRemoveBlackView.superview) {
            [self.bottomRemoveBlackView removeFromSuperview];
        }
        
        self.bottomView = [self createBottomView];
        [self.view addSubview:self.bottomView];
        [self.bottomView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.bottom.offset(0);
            make.height.mas_equalTo(bottomH);
        }];
        
    }
    else
    {
        self.navMoreBtn.hidden = YES;
        
        if (self.bottomView.superview) {
            [self.bottomView removeFromSuperview];
        }
        
        self.bottomRemoveBlackView = [self createBottomBlackListView];
        [self.view addSubview:self.bottomRemoveBlackView];
        [self.bottomRemoveBlackView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.bottom.offset(0);
            make.height.mas_equalTo(bottomH);
        }];
        
    }
    
    
    
}

//底部 view 心动私信
- (UIView *)createBottomView {
    UIView * bottomView = [UIView new];
    bottomView.frame = CGRectMake(0, 0, Screen_W, 56 + SafeArea_H);
    bottomView.backgroundColor = [UIColor clearColor];
    CAGradientLayer *gradientLayer = [CAGradientLayer layer];
    gradientLayer.startPoint = CGPointMake(0.5, 1);
    gradientLayer.endPoint = CGPointMake(0.5, 0);
    gradientLayer.locations = @[@0.9];
    gradientLayer.frame = bottomView.bounds;
    
    gradientLayer.colors = [NSArray arrayWithObjects: (id)[UIColor whiteColor].CGColor,(id)[UIColor colorWithWhite:1 alpha:0.2].CGColor, nil];
    [bottomView.layer insertSublayer:gradientLayer atIndex:0];
    
    CGFloat btnW = (Screen_W - 16*2 - 9)/2.0;
    CGFloat btnH = 44;
    
    BOOL videoRtcSwitch = MWCache.globalConfig.videoRtcSwitch;
    UIButton *videoBtn;
    // 视频
    if (videoRtcSwitch) {
        btnW = (Screen_W - 16*2 - 18)/3.0;
        videoBtn = [UIButton new];
        videoBtn.backgroundColor = GCColor_Purple;
        [videoBtn setImage:[GCMineModuleService imageNamed:@"mine_userInfo_video"] forState:UIControlStateNormal];
        [videoBtn setTitle:@"视频" forState:UIControlStateNormal];
        [videoBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [videoBtn addTarget:self action:@selector(videoAction) forControlEvents:UIControlEventTouchUpInside];
        videoBtn.titleLabel.font = GCFont_Regular(16);
        [videoBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:6];
        videoBtn.layer.cornerRadius = 10;
        videoBtn.clipsToBounds = YES;
        [bottomView addSubview:videoBtn];
        [videoBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(16);
            make.top.offset(6);
            make.width.mas_equalTo(btnW);
            make.height.mas_equalTo(btnH);
        }];
    }
    
    //心动
    UIButton * shotHeartBtn = [UIButton new];
    [shotHeartBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
    [shotHeartBtn setImage:[GCMineModuleService imageNamed:@"shotHeart"] forState:UIControlStateNormal];
    [shotHeartBtn setTitle:@"搭讪" forState:UIControlStateNormal];
    [shotHeartBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [shotHeartBtn addTarget:self action:@selector(shotHeartAction) forControlEvents:UIControlEventTouchUpInside];
    shotHeartBtn.titleLabel.font = GCFont_Regular(16);
    [shotHeartBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:6];
    shotHeartBtn.layer.cornerRadius = 10;
    shotHeartBtn.clipsToBounds = YES;
    [bottomView addSubview:shotHeartBtn];
    [shotHeartBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        if (videoBtn) {
            make.left.equalTo(videoBtn.mas_right).offset(9);
        } else {
            make.left.offset(16);
        }
        make.top.offset(6);
        make.width.mas_equalTo(btnW);
        make.height.mas_equalTo(btnH);
    }];
    
    //私信
    UIButton * privateMsgBtn = [UIButton new];
    [privateMsgBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Background] forState:UIControlStateNormal];
    [privateMsgBtn setImage:[GCMineModuleService imageNamed:@"comment"] forState:UIControlStateNormal];
    [privateMsgBtn setTitle:@"私信" forState:UIControlStateNormal];
    [privateMsgBtn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
    [privateMsgBtn addTarget:self action:@selector(privateMsgAction) forControlEvents:UIControlEventTouchUpInside];
    privateMsgBtn.titleLabel.font = GCFont_Regular(16);
    [privateMsgBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:6];
    privateMsgBtn.layer.cornerRadius = 10;
    privateMsgBtn.clipsToBounds = YES;
    [bottomView addSubview:privateMsgBtn];
    [privateMsgBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.top.offset(6);
        make.width.mas_equalTo(btnW);
        make.height.mas_equalTo(btnH);
    }];
    
    return bottomView;
}


/// 移除黑名单view
- (UIView *)createBottomBlackListView {
    UIView * bottomView = [UIView new];
    bottomView.frame = CGRectMake(0, 0, Screen_W, 56 + SafeArea_H);
    bottomView.backgroundColor = [UIColor clearColor];
    CAGradientLayer *gradientLayer = [CAGradientLayer layer];
    gradientLayer.startPoint = CGPointMake(0.5, 1);
    gradientLayer.endPoint = CGPointMake(0.5, 0);
    gradientLayer.locations = @[@0.9];
    gradientLayer.frame = bottomView.bounds;

    gradientLayer.colors = [NSArray arrayWithObjects: (id)[UIColor whiteColor].CGColor,(id)[UIColor colorWithWhite:1 alpha:0.2].CGColor, nil];
    [bottomView.layer insertSublayer:gradientLayer atIndex:0];
    
  
    UIButton * btn = [UIButton new];
    [btn setBackgroundImage:[UIImage imageWithColor:GCColor_Background] forState:UIControlStateNormal];
    [btn setTitle:@"移除黑名单" forState:UIControlStateNormal];
    [btn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
    [btn addTarget:self action:@selector(removeBlackListAction) forControlEvents:UIControlEventTouchUpInside];
    btn.titleLabel.font = GCFont_Regular(16);
    [btn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:6];
    btn.layer.cornerRadius = 10;
    btn.clipsToBounds = YES;
    [bottomView addSubview:btn];
    [btn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.top.offset(6);
        make.height.mas_equalTo(44);
    }];

    return bottomView;
}



#pragma mark- TableView DataSource
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.dataArr.count) {
        return UITableViewCell.new;
    }
    NSDictionary * itemDic = self.dataArr[indexPath.row];
    GCOtherUserInfoType cellInfoType = [itemDic[@"tag"] intValue];
    
    QX9_GCUserInfoBaseCell_MY7 * baseCell = nil;
    if (cellInfoType == GCOtherUserInfoTypeMoment) { //动态
        static NSString * CellIdentifierPhoto = @"GCUserInfoPhotoCell";
        QX9_GCUserInfoPhotoCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierPhoto];
        if (cell == nil) {
            cell = [[QX9_GCUserInfoPhotoCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierPhoto withType:GCUserInfoPhotoCellTypeOtherDynamic];
        }
        __weak typeof(self) weakSelf = self;
        [cell setFooterBlk:^{
            [weakSelf getMomentRequestIsRefresh:NO];
        }];
        [cell setCellData:self.momentArr imgKey:@"url" total:self.momentModel.total title:itemDic[@"title"]];
        [cell setPhotoItemClickBlk:^(GCUserInfoPhotoCellType type, int index) {
            //去动态
            UIViewController * commentVc =  [GCMomentModuleService getUserMomentListWithUserInfo:weakSelf.userDetail.user];
            [weakSelf.navigationController pushViewController:commentVc animated:YES];
        }];
        
        [cell.collectionV.sideRefreshFooter endLoading];
        if (!weakSelf.momentModel.hasNext) {
            [cell.collectionV showEmptyFooterWithMessage:@""];
        }
       
        baseCell = cell;

        
    } else if (cellInfoType == GCOtherUserInfoTypeMyPhoto) { //我的相册
        static NSString * CellIdentifierPhoto = @"GCUserInfoPhotoCell";
        QX9_GCUserInfoPhotoCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierPhoto];
        if (cell == nil) {

            cell = [[QX9_GCUserInfoPhotoCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierPhoto withType:GCUserInfoPhotoCellTypeOtherDynamic];
        }
        //[cell setCellData:nil title:itemDic[@"title"]];
        [cell setCellData:self.photoArr imgKey:@"src" total:self.photoModel.num title:itemDic[@"title"]];
        [cell hiddenFooterView];
        
        __weak typeof(self) weakSelf = self;
        
        __weak typeof(cell) weakCell = cell;
        [cell setPhotoItemClickBlk:^(GCUserInfoPhotoCellType type, int index) {
            //去个人相册
           // QX9_GCUserInfoAblumViewController_MY7 * vc = [[QX9_GCUserInfoAblumViewController_MY7 alloc] init];
           // [weakSelf.navigationController pushViewController:vc animated:YES];
            NSMutableArray *items = [NSMutableArray array];
            [weakSelf.photoArr enumerateObjectsUsingBlock:^(QX9_GCAlbumPhotoModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                QX9_GCBrowserItemModel_MY7 *item = QX9_GCBrowserItemModel_MY7.new;
                item.type = GCBrowserTypePhoto;
                item.imgUrl = obj.src;
                [items addObject:item];
            }];
            QX9_GCBrowserViewController_MY7 *ctl = [QX9_GCBrowserViewController_MY7 browseImageAndVideoModels:items index:index type:AFBrowserTypeDefault];
            
            
            ctl.getTransitionViewBlock = ^UIView * _Nonnull(NSInteger index) {
                return [weakCell getBrowerIndexView:index];
            };
            
            /*
            NSMutableArray *items = [NSMutableArray array];
            [images enumerateObjectsUsingBlock:^(NSString * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                AFBrowserItem *item = [AFBrowserItem itemWithImage:obj coverImage:[obj gc_imageUrlWithQuality:20] width:0 height:0 size:0];
                item.userInfo = @"isFromCard";
                [items addObject:item];
            }];
            self.chatVm.browserItems = items;
            AFBrowserConfiguration *configuration = AFBrowserConfiguration.new.makeSelectedIndex(index).makeDelegate(self).makePageControlType(AFPageControlTypeText);
            [AFBrowserViewController.new.makeConfiguration(configuration) browse];*/
            
        }];
    
        baseCell = cell;

    }
    else if (cellInfoType == GCOtherUserInfoTypeBaseInfo) { //基本资料
        static NSString * CellIdentifierBaseInfo = @"GCUserInfoBaseInfoCell";
        QX9_GCUserInfoBaseInfoCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierBaseInfo];
        if (cell == nil) {

            cell = [[QX9_GCUserInfoBaseInfoCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierBaseInfo];
        }
        [cell setCellData:self.userDetail.user title:itemDic[@"title"]];
        
        baseCell = cell;

    }
    else if (cellInfoType == GCOtherUserInfoTypeAuth) { //信息认证
        static NSString * CellIdentifierAuth = @"GCUserInfoAuthCell";
        QX9_GCUserInfoAuthCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierAuth];
        if (cell == nil) {

            cell = [[QX9_GCUserInfoAuthCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierAuth];
        }
        [cell setCellData:self.userDetail title:itemDic[@"title"]];
        __weak typeof(self) weakSelf = self;
        [cell setItemClickBlk:^(GCUserInfoAuthType type, BOOL isAuth) {
             //认证点击 处理未认证的 当前用户做判断
            NSArray * dicArr = @[
                
                @{@"tag":@(GCUserInfoAuthTypeReal),@"msg":@"您还没完成真人认证,认证后交友成功率提升300%",@"typeName":@"真人认证",@"isAuth":@(MWCache.user.realAuth)},
                @{@"tag":@(GCUserInfoAuthTypeNameReal),@"msg":@"您还没完成实名认证,认证后交友成功率提升300%",@"typeName":@"实名认证",@"isAuth":@(MWCache.user.idAuth)},
                @{@"tag":@(GCUserInfoAuthTypePhoneBand),@"msg":@"您还没完成手机认证,认证后交友成功率提升300%",@"typeName":@"手机认证",@"isAuth":@(MWCache.user.phoneAuth)},
                
                @{@"tag":@(GCUserInfoAuthTypeEdu),@"msg":@"您还没完成学历认证,认证后交友成功率提升300%",@"typeName":@"学历认证",@"isAuth":@(NO)},
                @{@"tag":@(GCUserInfoAuthTypeCar),@"msg":@"您还没完成车辆认证,认证后交友成功率提升300%",@"typeName":@"车辆认证",@"isAuth":@(NO)},
                @{@"tag":@(GCUserInfoAuthTypeHouse),@"msg":@"您还没完成房产认证,认证后交友成功率提升300%",@"typeName":@"房产认证",@"isAuth":@(NO)},
                
            ];
            NSPredicate * pre = [NSPredicate predicateWithFormat:@"tag = %@",@(type)];
           NSArray * resultArr = [dicArr filteredArrayUsingPredicate:pre];
            if (resultArr.count) {
                NSDictionary * dic = [resultArr firstObject];
                //当前用户
                BOOL isAuthUser = [dic[@"isAuth"] boolValue];
                if (isAuthUser) {
                    //自己已认证 对方也认证过
                    if (isAuth) {
                        MWToast.showMsg( [NSString stringWithFormat:@"对方已通过%@，可放心交友。",dic[@"typeName"]]);
                    } else {
                        //自己已认证 对方未认证过
                    }
                    
                } else {
                    
                    //对方 真人 实名都已认证，点击实名,当前用户未实名、真人
                    if (!MWCache.user.idAuth && !MWCache.user.realAuth && type == GCUserInfoAuthTypeNameReal && isAuth) {
                        
                        [MWAlerter alertTitle:@"温馨提示" msg:@"对方已通过人脸识别和身份证双重校验,用户信息100%真实,加速曝光中~" leftTitle:@"暂不" leftAction:nil rightTitle:@"我也要认证" rightAction:^(MWAlerter *alerter) {
                            //判断真人判断
                            if (!MWCache.user.realAuth) {
                                [MWAlerter alertTitle:@"温馨提示" msg:@"通过真人认证后才能进行实名认证" leftTitle:@"暂不" leftAction:nil rightTitle:@"去认证" rightAction:^(MWAlerter *alerter) {
                                    
                                    UIViewController * vc = [GCMineModuleService getRealAuthViewController];
                                    [weakSelf.navigationController pushViewController:vc animated:YES];
                                    
                                } hideWhenTouchOutside:YES];
                                return;
                            }
                            
                            UIViewController * vc = [GCMineModuleService getIdAuthViewController];
                            [weakSelf.navigationController pushViewController:vc animated:YES];
                            
                        } hideWhenTouchOutside:YES];
                        return;
                    }
                    
                    [MWAlerter alertTitle:@"温馨提示" msg:dic[@"msg"] leftTitle:@"暂不" leftAction:nil rightTitle:@"我也要认证" rightAction:^(MWAlerter *alerter) {
                        
                        QX9_GCAuthViewController_MY7 * vc = [[QX9_GCAuthViewController_MY7 alloc] init];
                        [weakSelf.navigationController pushViewController:vc animated:YES];
                        
                    } hideWhenTouchOutside:YES];
                }
            }

        }];
        
        baseCell = cell;

    }
    else if (cellInfoType == GCOtherUserInfoTypeIntroduce) { //自我介绍
        static NSString * CellIdentifierIntroduce = @"GCUserInfoIntroduceCell";
        QX9_GCUserInfoIntroduceCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierIntroduce];
        if (cell == nil) {

            cell = [[QX9_GCUserInfoIntroduceCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierIntroduce];
        }
        [cell setCellData:self.userDetail.user title:itemDic[@"title"] statusTitle:@""];
        
        
        __weak typeof(cell) weakCell = cell;
        [cell setItemImgClickBlk:^(NSString * imgUrl, int index) {
           //图片点击回调
            //[GCBrowserViewController browseImageUrls:@[imgUrl] index:index];
            QX9_GCBrowserItemModel_MY7 *item = QX9_GCBrowserItemModel_MY7.new;
            
            item.type = GCBrowserTypePhoto;
            item.imgUrl = imgUrl;
            
            QX9_GCBrowserViewController_MY7 *ctl = [QX9_GCBrowserViewController_MY7 browseImageAndVideoModels:@[item] index:index type:AFBrowserTypeDefault];
        
            ctl.getTransitionViewBlock = ^UIView * _Nonnull(NSInteger index) {
                return [weakCell getBrowerIndex:index];
            };
        }];
    
        baseCell = cell;
   
    }
    else if (cellInfoType == GCOtherUserInfoTypeFamily) { //家族
        static NSString * CellIdentifierFamily = @"GCUserInfoFamilyCell";
        QX9_GCUserInfoFamilyCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierFamily];
        if (cell == nil) {

            cell = [[QX9_GCUserInfoFamilyCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierFamily];
        }
        [cell setCellData:self.userDetail.family title:itemDic[@"title"]];
        baseCell = cell;

    }
    else if (cellInfoType == GCOtherUserInfoTypeTag) { //我的标签
        static NSString * CellIdentifierTag = @"GCUserInfoTagCell";
        QX9_GCUserInfoTagCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierTag];
        if (cell == nil) {

            cell = [[QX9_GCUserInfoTagCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierTag];
        }
        [cell setCellData:self.userDetail.user title:itemDic[@"title"]];
        baseCell = cell;

    }
    else if (cellInfoType == GCOtherUserInfoTypeSignature) { //个性签名
        static NSString * CellIdentifierSignature = @"GCUserInfoSignatureCell";
        QX9_GCUserInfoSignatureCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierSignature];
        if (cell == nil) {

            cell = [[QX9_GCUserInfoSignatureCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierSignature];
        }
        [cell setCellText:self.userDetail.user.signature title:itemDic[@"title"] hasRealText:self.userDetail.user.signature.length > 0 ? YES : NO];
        baseCell = cell;

    }
    else if (cellInfoType == GCOtherUserInfoTypeGift) { //收到礼物
        static NSString * CellIdentifierGift = @"GCUserInfoGiftCell";
        QX9_GCUserInfoGiftCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierGift];
        if (cell == nil) {

            cell = [[QX9_GCUserInfoGiftCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierGift];
        }
        [cell setCellData:self.giftArr title:itemDic[@"title"]];
        
  
        @weakify(cell);
        __weak typeof(self) weakSelf = self;
        [cell setItemClickBlk:^(QX9_GCUserGiftCellItem_MY7 * _Nonnull item) {
           //礼物
            @strongify(cell);
            GCGiftModel *giftModel = [GCCommonDatabase getGiftWithGid:item.giftId];
            
            GCGiftAlertViewModel *viewModel = [[GCGiftAlertViewModel alloc] init];
            viewModel.iconUrl = item.iconUrl;
            viewModel.giftName = item.name;
            viewModel.uintCoinCount = giftModel.coin;
            viewModel.intimacyProportion = giftModel.intimacyProportion;
            viewModel.count = 1;
            viewModel.sendType = GCGiftAlertViewSendType_FollowSend;
            
            MWAlerter *alert = [MWAlerter alertGiftViewWithViewModel:viewModel];
            @weakify(alert);
            @weakify(viewModel);
            viewModel.didClickEnsureHandler = ^{
                @strongify(alert);
                @strongify(viewModel);
                [alert hide];
                [weakSelf sendGiftWithModel:giftModel count:viewModel.count];
            };
            viewModel.closeClickHanlder = ^{
                @strongify(alert);
                [alert hide];
            };
           
        }];
        baseCell = cell;

    }
    
    if (baseCell) {
        
        baseCell.selectionStyle = UITableViewCellSelectionStyleNone;
        baseCell.accessoryType = UITableViewCellAccessoryNone;
        baseCell.canEdit = NO;
        if (cellInfoType == GCOtherUserInfoTypeGift || cellInfoType == GCOtherUserInfoTypeFamily) {
            baseCell.canEdit = YES;
        }
        return baseCell;
    } else {
        //其他
        static NSString *CellIdentifier = @"XXX";

        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        if (cell == nil) {

            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
        }

        NSString * item = self.dataArr[indexPath.row];
        cell.textLabel.text = item;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
    }
    
    
}

#pragma mark TableView Delegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary * itemDic = self.dataArr[indexPath.row];
    GCOtherUserInfoType cellInfoType = [itemDic[@"tag"] intValue];

    switch (cellInfoType) {
        case GCOtherUserInfoTypeMoment: {
            //去动态
            UIViewController * commentVc = [GCMomentModuleService getUserMomentListWithUserInfo:self.userDetail.user];
            [self.navigationController pushViewController:commentVc animated:YES];
        }
            break;
        case GCOtherUserInfoTypeFamily: {
            
            //家族详情
            UIViewController * vc = [GCIMModuleService getFamilyDetailViewControllerWithFamilyId:self.userDetail.family.familyId];
            vc.hidesBottomBarWhenPushed = YES;
            [self.navigationController pushViewController:vc animated:YES];
        }
        case GCOtherUserInfoTypeGift: {
            UIViewController * vc = [GCGiftModuleService getGiftWallViewControllerWithUserId:self.userId avatarUrl:self.userDetail.user.avatar nickName:self.userDetail.user.disPlayName];
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;

        default:
            break;
    }
}

- (void)setExtraCellLineHidden: (UITableView *)tableView{
    //隐藏多余的cell分割线
    UIView *view =[ [UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
    //    [tableView setTableHeaderView:view];
    
}

#pragma mark- ScrollViewDelegate
//导航栏滚动渐变
- (void)scrollViewDidScroll:(UIScrollView *)scrollView {

    CGFloat minAlphaOffset = 10;
    CGFloat maxAlphaOffset = 30;
    CGFloat offset = scrollView.contentOffset.y;
    CGFloat alpha = (offset - minAlphaOffset) / (maxAlphaOffset - minAlphaOffset);

    self.navigationView.backgroundColor = [UIColor colorWithWhite:1 alpha:alpha];
    self.navTitleLab.alpha = alpha;
}


#pragma mark- 事件
/// 注销用户弹窗
-(void)showRevokedView{
    self.effectView.hidden = NO;
    [self.view bringSubviewToFront:self.effectView];
    [MWAlerter alertTitle:@"用户已注销" msg:@"人海茫茫，有缘再见！" leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
        [self.navigationController popViewControllerAnimated:YES];
    } hideWhenTouchOutside:NO];
}

/// 返回上一级
- (void)backAction:(UIButton *)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

/// 更多按钮 【推荐给好友，拉黑，举报】
- (void)moreAction:(UIButton *)sender {

    NSMutableArray * moreItemDicArr = [NSMutableArray array];
    if (self.userDetail.user.isAttention) {
        [moreItemDicArr addObject:@{@"title":@"设置备注名",@"tag":@(GCOtherMoreItemTypeRemark)}];
    }
    
    if(GCHasShareOperation == 1){
        [moreItemDicArr addObject:@{@"title":@"推荐给好友",@"tag":@(GCOtherMoreItemTypeRecommand)}];
    }
    
    
    if (self.userDetail.user.isAttention) {
        [moreItemDicArr addObject:@{@"title":@"取消关注",@"tag":@(GCOtherMoreItemTypeCancelFocus)}];
    }
    if (self.userDetail.user.isFans) { //目标用户 关注了我
        [moreItemDicArr addObject:@{@"title":@"移除粉丝",@"tag":@(GCOtherMoreItemTypeRemoveFans)}];
    }
    [moreItemDicArr addObject:@{@"title":@"举报",@"tag":@(GCOtherMoreItemTypeReport)}];
    [moreItemDicArr addObject:@{@"title":@"拉黑",@"tag":@(GCOtherMoreItemTypeBlack)}];
    
    NSArray * titlesArr = [moreItemDicArr valueForKeyPath:@"title"];
    
    WeakSelf(self);
    [MWAlerter alertSheetTitle:@"更多操作" items:titlesArr itemAction:^(MWAlerter *alerter, NSInteger index) {
        
        NSDictionary * itemDic = moreItemDicArr[index];
        GCOtherMoreItemType currType = [itemDic[@"tag"] intValue];

        switch (currType) {
            case GCOtherMoreItemTypeRemark: {
                //用户备注名设置
                UIViewController * vc = [GCIMModuleService getRemarkNameViewControllerWithUser:weakself.userDetail.user];
                [weakself.navigationController pushViewController:vc animated:YES];
            }
                break;
            case GCOtherMoreItemTypeRecommand: {
                
                
                
                //推荐给好友
                QX9_GCShareItem_MY7 * shareItem = [QX9_GCShareItem_MY7 new];
                shareItem.title = [NSString stringWithFormat:@"介绍 %@ 给你，互相认识一下吧~；",self.userDetail.user.nickname];
                shareItem.des = [NSString stringWithFormat:@"%@，一款能快速脱单的交友APP；",kAppName];
                shareItem.contentId = self.userId;
                shareItem.iconUrl = self.userDetail.user.avatar;
                shareItem.shareType = GCShareContentTypeUser;
                shareItem.contentUrl = @"";
                
                [MWAlerter alertShareWithItem:shareItem];
           
            }
                break;

            case GCOtherMoreItemTypeCancelFocus: {
                //取消关注
                [[[weakself.api makeSuccessHandler:^(MWResponseModel *response) {
                    weakself.userDetail.user.isAttention = NO;
                    [weakself.headerView setData:weakself.userDetail];
                    weakself.tableView.tableHeaderView = weakself.headerView;
                    MWDS_Sync(weakself.userDetail.user, isAttention);
                }] makeHudOption:MWProgressHudOptionOnlyMessage] cancelAttentionUserWithUserId:weakself.userId];
                
            }
                break;
            case GCOtherMoreItemTypeRemoveFans: {
                //移除粉丝
                [[[weakself.api makeSuccessHandler:^(MWResponseModel *response) {
                    weakself.userDetail.user.isFans = NO;
                    MWDS_Sync(weakself.userDetail.user, isFans);
                    MWToast.showMsg(@"移除粉丝成功");
                    
                }] makeHudOption:MWProgressHudOptionOnlyMessage] removeFansWithUserId:weakself.userId];
            }
                break;
            case GCOtherMoreItemTypeReport: {
                // 用户举报
                [GCReportModuleService showReportReasonListWithCurrentVC:weakself targetType:GCReportTargetTypeUser targetId:weakself.userId beReportedUserId:weakself.userId message:nil reportResulltBlock:^(BOOL isSuccess) {
                    if (isSuccess) {
                        GCLog(@"举报成功");
                    }
                    else{
                        GCLog(@"举报失败");
                    }
                }];
//                UIViewController *ctl = [GCReportModuleService getReportViewController];
//                [self.navigationController pushViewController:ctl animated:YES];
            }
                break;
            case GCOtherMoreItemTypeBlack: {
                //拉黑用户
                [MWAlerter alertTitle:@"温馨提示" msg: [NSString stringWithFormat:@"您确定要拉黑%@",weakself.userDetail.user.disPlayName] leftTitle:@"取消" leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
                                    
                    [[[weakself.api makeHudOption:MWProgressHudOptionOnlyHud] makeCompletionHandler:^(MWResponseModel *response) {
                        if (response.isSuccess) {
                            MWToast.showMsg(@"拉黑成功");
                            [weakself.navigationController popViewControllerAnimated:YES];
                        } else {
                            MWToast.showMsg(response.msg);
                        }
                    
                    }] beBlockWithIsUnBlock:NO targetType:GCBlockUser targetId:weakself.userId];
                    
                } hideWhenTouchOutside:NO];
               
                
            }
                break;
                
            default:
                break;
        }
        
    }];
}

/// 视频
- (void)videoAction {
    [self.view endEditing:YES];
    int64_t remoteId = GCRtcModuleService.remoteId;
    // 如果当前用户就是正在通话的对象&&通话类型为视频，直接弹出
    if (remoteId == self.userId && !GCRtcModuleService.isAudioCallType) {
        [GCRtcModuleService startCallWithType:GCRtcModuleService.callType remoteUserId:remoteId entrance:(GCRtcEntranceUserInfoVideo) rtcInfo:nil completion:nil];
        return;
    }
    // 如果当前会话不是正在通话的对象 || 类型不同，则提示
    if ([GCRtcModuleService tipRtcIfHasCall:YES]) return;
    GCUserModel *user = MWCache.user;
    // 被封禁提示
    if (user.isBanned) {
        MWToast.showMsg(GCKey_BannedTip);
        return;
    }
    // 请求通话信息
    __weak typeof(self) weakSelf = self;
    [[[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        // 展示音视频的弹窗
        GCRtcInfo *data = response.data;
        MWAlerterMaker *maker = [MWAlerterMaker alertSheetTitle:@"更多" items:@[data.videoAlertTitle] itemAction:^(MWAlerter *alerter, NSInteger index) {
            // 已经注销toast
            if (self.userDetail.user.revoked == GCAccountRevokedStatusRevoked) {
                MWToast.showMsg(GCKey_AccountRevokedTip);
                return;
            }
            
            // 邀请音视频通话
            if (user.ut == GCUserTypeMember) {
                GCRtcInviteMessageContent *content = [GCRtcInviteMessageContent new];
                content.callType = GCCallTypeVideo;
                GCMessage *msg = [GCMessage sendMessageWithConversationType:GCConversationTypeChat conversationId:self.userId content:content];
                [weakSelf.api sendMessage:msg progress:nil completion:^(MWResponseModel *response) {
                    if (!response.isSuccess) {
                        MWToast.showMsg(response.msg);
                    }
                }];
                UIViewController *chatVc = [GCIMModuleService getChatViewControllerWithConversationId:self.userId type:(GCConversationTypeChat)];
                [self.navigationController pushViewController:chatVc animated:YES];
                return;
            }
            // 发起音视频通话
            [GCRtcModuleService startCallWithType:GCCallTypeVideo remoteUserId:self.userId entrance:(GCRtcEntranceUserInfoVideo) rtcInfo:data completion:nil];
        }];
        maker.superView = weakSelf.view;
        [MWAlerter alertMaker:maker];
    }] makeHudOption:(MWProgressHudOptionAll)] makeDataClass:GCRtcInfo.class] getRtcInfo:self.userId];
}

/// 心动/搭讪
- (void)shotHeartAction {
    // 埋点
    // 搭讪接口
    WeakSelf(self);
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        MWToast.showMsg(@"搭讪成功");
    }] makeFailureHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        // 注销用户
        if (response.code == GCResponseCodeAccountRevoked) {
            // 注销弹窗
            [self showRevokedView];
            return;
        }
        else if (response.code == GCResponseCodeFailedLackCoin ||
            response.code == GCResponseCodeFailedLackCoinTotal) {
            //余额不足
            [MWAlerter alertBalanceNotEnoughWithFrontPage: @"搭讪" isFake:response.code == GCResponseCodeFailedLackCoinTotal];
        }
        MWToast.showMsg(response.msg);
        
    }] setHomeListLikeUserWithUserId:self.userDetail.user.userId];
}

/// 私信
- (void)privateMsgAction {
    [self.navigationController pushViewController:[GCIMModuleService  getChatViewControllerWithUser:self.userDetail.user] animated:YES];
}

/// 移除黑名单
- (void)removeBlackListAction {
    WeakSelf(self);
    
    [[[self.api  makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
       // StrongSelf(self);
        if (response.isSuccess) {
            !weakself.removeBlockBlk?:weakself.removeBlockBlk();
            [weakself.navigationController popViewControllerAnimated:YES];
        }
        
    }] beBlockWithIsUnBlock:YES targetType:GCBlockUser targetId:self.userId];
}


/// 关注
- (void)followAction:(UIButton *)followBtn {
    __weak typeof(self) weakSelf = self;
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            //关注成功
            weakSelf.userDetail.user.isAttention = YES;
            MWDS_Sync(weakSelf.userDetail.user, isAttention);
            followBtn.hidden = YES;
        } else {
            MWToast.showMsg(response.msg);
        }
    }]  payAttentionUserWithUserId:self.userId];

}

/// 送礼物请求
- (void)sendGiftWithModel:(GCGiftModel *)giftModel count:(NSUInteger)count {
    GCGiftSendReqModel *reqModel = [GCGiftSendReqModel modelWithGift:giftModel count:(int32_t)count conversationId:self.userId conversationType:GCConversationTypeChat userIds:@[@(self.userId)]];

    @weakify(self);
    [[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        MWToast.showMsg([NSString stringWithFormat:@"成功送出%lu个%@", count, giftModel.name]);
        [self setData];
    }] sendGiftWithReqModel:reqModel];
}

#pragma mark- Setting Getting
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}
- (NSMutableArray <GCUserMomentItem *> *)momentArr {
    if (!_momentArr) {
        _momentArr = [[NSMutableArray alloc] init];
    }
    return _momentArr;
}

- (NSMutableArray <QX9_GCAlbumPhotoModel_MY7 *> *)photoArr {
    if (!_photoArr) {
        _photoArr = [[NSMutableArray alloc] init];
    }
    return _photoArr;
}

- (NSMutableArray <QX9_GCAlbumPhotoModel_MY7 *> *)realPhotoArray {
    if (!_realPhotoArray) {
        _realPhotoArray = [[NSMutableArray alloc] init];
    }
    return _realPhotoArray;
}

- (QX9_GCUserInfoHeaderView_MY7 *)headerView {
    __weak typeof(self) weakSelf = self;
    if (!_headerView) {
        _headerView = [[QX9_GCUserInfoHeaderView_MY7 alloc] init];
        WeakSelf(self);
        
        [_headerView setImgScanBlk:^(NSInteger index,  NSArray<QX9_GCAlbumPhotoModel_MY7 *> *photoArr) {
            //图片浏览
            NSMutableArray *items = [NSMutableArray array];
            [photoArr enumerateObjectsUsingBlock:^(QX9_GCAlbumPhotoModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                QX9_GCBrowserItemModel_MY7 *item = QX9_GCBrowserItemModel_MY7.new;
                if (obj.isVideo) {
                    item.type = GCBrowserTypeVideo;
                    item.src = weakSelf.userDetail.videoLink;
                    item.coverUrl = weakSelf.userDetail.videoPhoto;
                    item.width = 0;
                    item.height = 0;
                    item.duration = 0;
                    [AFPlayerView stopPlayer:GCPlayerId_UserInfoVideoReocommend];
                } else {
                    item.type = GCBrowserTypePhoto;
                    item.imgUrl = obj.src;
                }
                [items addObject:item];
            }];
            [MWAudioPlayer stop];
            QX9_GCBrowserViewController_MY7 *ctl = [QX9_GCBrowserViewController_MY7 browseImageAndVideoModels:items index:index type:AFBrowserTypeDefault];
            ctl.didDismissHandler = ^{
                [weakself.headerView startPlayVideoIfNeed];
            };
            ctl.getTransitionViewBlock = ^UIView * _Nonnull(NSInteger index) {
                return weakSelf.headerView.scrImgV;
            };
        }];
        
        [_headerView setShotHeartBlk:^{
            //跳转到心动界面
        }];
        [_headerView setSignBlk:^(GCUserDetailModel * info, GCSignViewType type) {
            //标签点击 土豪 魅力 贵族
            if (type == GCSignViewTypeRich) {
                //土豪
                [QX9_GCSignAlertView_MY7 showWithUserInfo:weakSelf.userDetail type:GCSignAlertViewTypeRich];
                return;
            }
            if (type == GCSignViewTypeFavorite) {
                //魅力
                [QX9_GCSignAlertView_MY7 showWithUserInfo:weakSelf.userDetail type:GCSignAlertViewTypeFavorite];
                return;
            }
            if (type == GCSignViewTypeNoble) {
                //贵族
                QX9_GCOpenVIPViewController_MY7 *vc = [[QX9_GCOpenVIPViewController_MY7 alloc] init];
                [weakSelf.navigationController pushViewController:vc animated:YES];
                return;
            }
        }];
        
        [_headerView setFollowBlk:^(UIButton * _Nonnull followBtn) {
            
            //关注
            [weakSelf followAction:followBtn];
        }];
    }
    return _headerView;
}

#pragma mark - 接口
// 请求成为守护天使的条件
-(void)requestBecomeGuardianConditionWithUserId:(int64_t)userId{
    WeakSelf(self);
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            StrongSelf(self);
            GCLog(@"成为守护天使条件返回金币数");
            NSDictionary *resultDic = response.data;
            if (resultDic[@"coin"]) {
                NSString *coinStr = [NSString stringWithFormat:@"%@",resultDic[@"coin"]];
                //守护弹窗
                BOOL isMan = (self.userDetail.user.gender==GCGenderTypeMale);
                NSString * titleStr = isMan?@"守护他":@"守护她";
                NSString * desStr =  [NSString stringWithFormat:@"赠送%lld金币以上的礼物，就能成为%@的守护天使",[coinStr longLongValue]/100,isMan?@"他":@"她"];
                WeakSelf(self);
                [MWAlerter alertGuardListWithTitle:titleStr des:desStr desColor:GCColor_Main headerUrl:self.userDetail.user.avatar itemArr:@[@"立即守护",@"默默离开"] closeAction:^(NSInteger index) {
                    StrongSelf(self);
                    switch (index) {
                            // 立即守护
                        case 0:
                        {
                            //守护
                            UIViewController * vc = [GCGiftModuleService getGiftStoreViewControllerWithUserId:self.userDetail.user.userId sendCompletion:^(GCGiftModel *model, NSUInteger count) {
                                
                            }];
                            [self.navigationController pushViewController:vc animated:YES];
                        }
                            break;
                        default:
                            break;
                    }
                } isFirstBtnRed:YES guardianModel:self.userDetail.guardian isRedName:NO isShowWing:YES];
            }
        }
    }] getGuardianBecomeConditionWithUserId:userId];
}




@end
