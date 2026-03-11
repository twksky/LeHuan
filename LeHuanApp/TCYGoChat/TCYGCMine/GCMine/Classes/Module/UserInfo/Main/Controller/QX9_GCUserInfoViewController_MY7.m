//
//  GCUserInfoViewController.m
//  GCMine
//
//  Created by 与非 on 2022/1/12.
//
// 用户信息 详情【自身的】，可编辑

#import "QX9_GCUserInfoViewController_MY7.h"
#import <GCPublic/GCPublic.h>

#import "QX9_GCUserInfoHeaderView_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/GCMomentModuleService.h>

#import "QX9_GCUserInfoPhotoCell_MY7.h"
#import "QX9_GCUserInfoAblumViewController_MY7.h"
#import "QX9_GCUserInfoTagCell_MY7.h"
#import "QX9_GCUserInfoBaseInfoCell_MY7.h"
#import "QX9_GCUserInfoAuthCell_MY7.h"
#import "QX9_GCUserInfoIntroduceCell_MY7.h"
#import "QX9_GCUserInfoFamilyCell_MY7.h"
#import "QX9_GCUserInfoSignatureCell_MY7.h"
#import "QX9_GCUserInfoGiftCell_MY7.h"

#import <GCPublic/GCDataSource.h>
#import "QX9_GCEditInfoViewController_MY7.h"
#import "QX9_GCAuthViewController_MY7.h"
#import "QX9_GCIntroduceEditViewController_MY7.h"
#import "QX9_GCTagEditViewController_MY7.h"
#import <GCPublic/GCGiftModuleService.h>
#import "QX9_GCSignatureEditViewController_MY7.h"


#import "QX9_GCBrowserViewController_MY7.h"


#import <GCPublic/GCUserDetailModel.h>
#import <GCPublic/GCGiftModel.h>
#import "QX9_GCUserGiftCellItem_MY7.h"
#import "QX9_GCUserMomentItemModel_MY7.h"

#import "QX9_GCCharmViewController_MY7.h"
#import "QX9_GCWealthViewController_MY7.h"

#import "QX9_GCVoiceSignatureViewController_MY7.h"

#import "QX9_GCPhotoListModel_MY7.h"

#import "QX9_GCPhotoWallModel_MY7.h"
#import <GCPublic/QX9_GCLocationManager_MY7.h>
#import <GCPublic/QX9_GCPermission_MY7.h>

#import "MWAlerter+Mine.h"
#import "QX9_GCRealAuthDesViewController_MY7.h"
#import "TCYGCUserInfoModel.h"
#import <GCPublic/GCGiftAlertViewModel.h>
#import <GCPublic/GCCommonDatabase.h>
#import <YYCategories/YYCategoriesMacro.h>
#import "TCYGCApi+Interaction.h"
#import "TCYGCVideoRecommendModel.h"
#import "QX9_GCPlistInfo_MY7.h"
#import "QX9_GCOpenVIPViewController_MY7.h"


typedef enum : NSUInteger {
    GCUserInfoTypeMoment, //动态
    GCUserInfoTypeMyPhoto, //照片
    GCUserInfoTypeBaseInfo, //基础资料
    GCUserInfoTypeAuth, //认证
    GCUserInfoTypeIntroduce, //自我介绍
    GCUserInfoTypeFamily, //家族
    GCUserInfoTypeTag,  //标签
    GCUserInfoTypeSignature, //个性签名
    GCUserInfoTypeGift,  //礼物
    GCUserInfoTypeNoble,  //贵族 未开通显示
} GCUserInfoType;

@interface QX9_GCUserInfoViewController_MY7 ()<UIScrollViewDelegate>

/// tableV头部滚动视图
@property (nonatomic, strong) QX9_GCUserInfoHeaderView_MY7 * headerView;
/// 数据源
@property (nonatomic, strong) NSMutableArray * dataArr;


/// 导航编辑按钮
@property (nonatomic, strong) UIButton * navMoreBtn;
/// 导航标题
@property (nonatomic, strong) UILabel * navTitleLab;
/// 红包待领取 悬浮
@property (nonatomic, strong) UIImageView * popTipView;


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

/// 用户信息
@property (nonatomic, strong) GCUserInfoModel * userInfo;

@property (nonatomic, strong) dispatch_group_t group;
/// 视频推荐信息
@property (nonatomic, strong) GCRecommendApplyModel *videoRecommendInfo;

/// 真人照片
@property (nonatomic, strong) NSMutableArray<QX9_GCAlbumPhotoModel_MY7 *> *realPhotoArray;
/// 图片视频浏览器
@property (nonatomic, weak) QX9_GCBrowserViewController_MY7 *browser;
@end

@implementation QX9_GCUserInfoViewController_MY7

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
    [self updateLocation];// 更新定位
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self setData];
    [self.headerView startPlayVideoIfNeed];
}
- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    [MWAudioPlayer stop];
    [AFPlayerView stopPlayer:GCPlayerId_UserInfoVideoReocommend];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    
}
#pragma mark- Data
/// 设置数据
- (void)setData {
    dispatch_group_enter(self.group);
    @weakify(self);
    [[[self.api makeDataClass:[GCUserDetailModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        @strongify(self);
        if (response.isSuccess) {
            
            GCUserDetailModel * userDetail = response.data;
            self.userDetail = userDetail;
                   
            //有就添加 没有不添加
            NSMutableArray * tmpInfoArr = [NSMutableArray array];
            if (userDetail) {
                [tmpInfoArr addObject:@{@"title":@"个人相册",@"tag":@(GCUserInfoTypeMyPhoto)}];
            }
            if (userDetail) {
                [tmpInfoArr addObject:@{@"title":@"最新动态",@"tag":@(GCUserInfoTypeMoment)}];
            }
            
            
            if ([QX9_GCUserInfoBaseInfoCell_MY7 getBaseInfoArrWithUserInfo:userDetail.user].count) {
                [tmpInfoArr addObject:@{@"title":@"基本资料",@"tag":@(GCUserInfoTypeBaseInfo)}];
            }
            if (userDetail) {
                [tmpInfoArr addObject:@{@"title":@"认证信息",@"tag":@(GCUserInfoTypeAuth)}];
            }
            if (userDetail) {
                [tmpInfoArr addObject:@{@"title":@"自我介绍",@"tag":@(GCUserInfoTypeIntroduce)}];
            }
           
            
            if (userDetail) {
                if (![NSString isJsonString:userDetail.user.label]) {
                    BOOL hasSetTag = [userDetail.user.label componentsSeparatedByString:@","].count;
                    [tmpInfoArr addObject:@{@"title":@"我的标签",@"tag":@(GCUserInfoTypeTag),@"unSet":@(!hasSetTag), @"unSetStr":@"去设置"}];
                }
                else{
                    [tmpInfoArr addObject:@{@"title":@"我的标签",@"tag":@(GCUserInfoTypeTag),@"unSet":@(YES), @"unSetStr":@"去设置"}];
                }
                
            }
           
            
            if (userDetail.user) {
                if (userDetail.user.signature.length) {
                    [tmpInfoArr addObject:@{@"title":@"个性签名",@"tag":@(GCUserInfoTypeSignature)}];
                }
                else{
                    [tmpInfoArr addObject:@{@"title":@"个性签名",@"tag":@(GCUserInfoTypeSignature),@"unSet":@(NO), @"unSetStr":@"去填写"}];
                }
                
            }
            
            self.dataArr = tmpInfoArr;
            
            [self.headerView setData:userDetail];
            
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                if(self.fromType == GCUserDetailFromTypeLinkInviteSetAccount){
                    [self.headerView showEditWeChatView];
                }
            });
           
            
            self.tableView.tableHeaderView = self.headerView;
            
            //是否显示红包tip
            /*
             若①上传头像；②完善资料任务；③录音签名任务；④真人认证任务；⑤完善自我介绍任务；若以上任务未全部完成，则气泡展示。若均已完成，则气泡隐藏。
             */
            @weakify(self);
            [[[[self.api makeHudOption:MWProgressHudOptionNone] makeDataClass:GCUserInfoModel.class] makeCompletionHandler:^(MWResponseModel *response) {
                @strongify(self);
                if (response.isSuccess) {
                    
                    GCUserInfoModel *model = response.data;
                    self.userInfo = model;
                    BOOL isPrefectInfo = (self.userInfo.complete.finished && self.userInfo.intro.finished && self.userInfo.avatar.finished && self.userInfo.voice.finished);
                    [self showRedPackgeTip:!isPrefectInfo];
                    
                }
            }] getUserInfo:MWCache.user.userId];
           
            
            self.navTitleLab.text = userDetail.user.disPlayName;
            GCSetRedUserName(userDetail.user, self.navTitleLab);
            
//            [weakSelf.tableView reloadData];
        }
        dispatch_group_leave(self.group);
    }] getUserInfoDetailWithUserId:MWCache.user.userId access:YES];
    
    //获取动态
    [self getMomentRequestIsRefresh:YES];
    [self refreshAlbumAndPhotoWall];
    
    dispatch_group_enter(self.group);
    //获取收到的礼物
    [[[self.api makeDataClass:GCGiftWallListModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        @strongify(self);
        if (!response.isSuccess) {
            dispatch_group_leave(self.group);
            return;
        }
        GCGiftWallListModel *resData = (GCGiftWallListModel *)response.data;
        //数据转换
        self.giftArr = [QX9_GCUserGiftCellItem_MY7 getGiftCellItemFrom:resData.gifts];
        if (self.giftArr.count) { //是否隐藏
            NSPredicate * pre = [NSPredicate predicateWithFormat:@"tag=%@",@(GCUserInfoTypeGift)];
            BOOL hasAddGift = [self.dataArr filteredArrayUsingPredicate:pre].count;
            if (!hasAddGift) {
                [self.dataArr addObject:@{@"title":@"收到礼物",@"tag":@(GCUserInfoTypeGift)}];
            }
           
        }
//        [weakSelf.tableView reloadData];
        dispatch_group_leave(self.group);
    }]  getGiftWallWithUseId:MWCache.user.userId pos:0 size:12];
    
    /*
    dispatch_group_enter(self.group);
    [[[self.api makeDataClass:GCRecommendApplyModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        @strongify(self);
        if (response.isSuccess) {
            self.videoRecommendInfo = response.data;
        }
        dispatch_group_leave(self.group);
    }] getVideoRecommendInfoWithUserId:MWCache.user.userId useCache:NO];
    */
    
    dispatch_group_notify(self.group, dispatch_get_main_queue(), ^{
        /*
        if (MWCache.videoRecommendApplyInfo.passVideo.url) {
            //处理个人推荐视频信息插入
            QX9_GCAlbumPhotoModel_MY7 *videoInfo = [QX9_GCAlbumPhotoModel_MY7 new];
            videoInfo.src = MWCache.videoRecommendApplyInfo.passVideo.cover;
            videoInfo.isVideo = YES;
            videoInfo.videoInfo = self.videoRecommendInfo.passVideo;
            [self.realPhotoArray insertObject:videoInfo atIndex:0];
            
            [self.photoArr insertObject:videoInfo atIndex:0];
        }*/
        
        [self.headerView setPhotoArr:self.realPhotoArray];
        [self.tableView reloadData];
    });
    
   
    
}


/// 获取相册 和 照片墙数据
- (void)refreshAlbumAndPhotoWall {
    //获取相册
    [self getAlbumRequestIsRefresh:YES];
    
    //获取照片墙数据
    dispatch_group_enter(self.group);
    @weakify(self);
    [[[self.api makeDataClass:[QX9_GCPhotoWallModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        @strongify(self);
        if (response.isSuccess) {
            QX9_GCPhotoWallModel_MY7 * model = (QX9_GCPhotoWallModel_MY7 *)response.data;
            QX9_GCAlbumPhotoModel_MY7 * userHeader = [QX9_GCAlbumPhotoModel_MY7 new];
            userHeader.src = MWCache.user.avatar;
            
            NSMutableArray * arr = [NSMutableArray array];
            [arr addObject:userHeader];
            [arr addObjectsFromArray:model.list];
            
            self.realPhotoArray = arr;
        } else {
            MWToast.showMsg(response.msg);
        }
        dispatch_group_leave(self.group);
    }] getRealPhotoListWithUserId:MWCache.user.userId];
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
      
//            [self.tableView reloadData];
        }
        dispatch_group_leave(self.group);
    }] getUserInfoNewestMomentWithUserId:MWCache.user.userId pos:self.momentModel.nextPos size:20];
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
            
//            [self.tableView reloadData];
        }
        dispatch_group_leave(self.group);
    }] getPhotoListWithPos:self.photoModel.nextPos size:20 userId:MWCache.user.userId];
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
    [navMoreBtn setTitle:@"编辑" forState:UIControlStateNormal];
    navMoreBtn.titleLabel.font = GCFont_Regular(14);
    [navMoreBtn addTarget:self action:@selector(moreAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:navMoreBtn];
    [navMoreBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.width.mas_equalTo(50);
        make.height.mas_equalTo(30);
        make.centerY.offset(StatusBar_H/2);
    }];
    navMoreBtn.layer.cornerRadius = 8;
    navMoreBtn.clipsToBounds = YES;
    navMoreBtn.backgroundColor = GCColor_Red;
    self.navMoreBtn = navMoreBtn;
    
    
    [self.navigationView addSubview:self.popTipView];
    [self.popTipView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(navMoreBtn.mas_left).offset(-6);
        make.centerY.equalTo(navMoreBtn).offset(-3);
    }];
    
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

/// 是否显示 红包待领取的tip 初始化时调用
/// @param isShow 是否显示
- (void)showRedPackgeTip:(BOOL)isShow {
    
    if (isShow) {
        self.popTipView.hidden = NO;
        //        self.navMoreBtn.backgroundColor = GCColor_Red;
    }
    else {
        self.popTipView.hidden = YES;
        //        self.navMoreBtn.backgroundColor = [UIColor clearColor];
    }
}

/// 滚动tableV 变化处理
/// @param alpha 透明度
- (void)scrChangeNavAlpha:(CGFloat)alpha {
    
    CGFloat useAlpha = ((1 - alpha) > 0)?(1 - alpha):0;
    self.popTipView.alpha = useAlpha;
    self.navTitleLab.alpha = alpha;
    
    //    if (self.navMoreBtn.backgroundColor != [UIColor clearColor]) {
    //        self.navMoreBtn.backgroundColor = [self.navMoreBtn.backgroundColor colorWithAlphaComponent:useAlpha];
    //    }
    //    if (useAlpha == 0) {
    //        [self.navMoreBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
    //    } else {
    //        [self.navMoreBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    //    }
}



#pragma mark- TableView DataSource
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    NSDictionary * itemDic = self.dataArr[indexPath.row];
    GCUserInfoType cellInfoType = [itemDic[@"tag"] intValue];
    BOOL isUnSet = [itemDic[@"unSet"] boolValue];
    
    QX9_GCUserInfoBaseCell_MY7 * baseCell = nil;
    //未设置的
    if (isUnSet) {
        static NSString * CellIdentifierUnSet = @"CellIdentifierUnSet";
        QX9_GCUserInfoBaseCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierUnSet];
        if (cell == nil) {
            
            cell = [[QX9_GCUserInfoBaseCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierUnSet];
        }
        [cell setDesText:itemDic[@"unSetStr"] title:itemDic[@"title"]];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        cell.canEdit = YES;
        return cell;
    }
    
    if (cellInfoType == GCUserInfoTypeMoment) { //动态
        static NSString * CellIdentifierPhoto = @"GCUserInfoPhotoCell";
        QX9_GCUserInfoPhotoCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierPhoto];
        if (cell == nil) {
            
            cell = [[QX9_GCUserInfoPhotoCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierPhoto withType:GCUserInfoPhotoCellTypeMineDynamic];
            
        }

        __weak typeof(self) weakSelf = self;
        [cell setFooterBlk:^{
            [weakSelf getMomentRequestIsRefresh:NO];
        }];
        [cell setCellData:self.momentArr imgKey:@"url" total:self.momentModel.total title:itemDic[@"title"]];
        [cell setPhotoItemClickBlk:^(GCUserInfoPhotoCellType type, int index) {
            
                //去动态
            [weakSelf goMoment];
          
        }];
        
        [cell.collectionV.sideRefreshFooter endLoading];
        if (!self.momentModel.hasNext) {
            [cell.collectionV showEmptyFooterWithMessage:@""];
        }
        
        
        baseCell = cell;
        
        
    } else if (cellInfoType == GCUserInfoTypeMyPhoto) { //我的相册
        static NSString * CellIdentifierPhoto = @"GCUserInfoPhotoCell";
        QX9_GCUserInfoPhotoCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierPhoto];
        if (cell == nil) {
            
            cell = [[QX9_GCUserInfoPhotoCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierPhoto withType:GCUserInfoPhotoCellTypeMineAlbum];
        }

        __weak typeof(self) weakSelf = self;
        [cell setFooterBlk:^{
            [weakSelf getAlbumRequestIsRefresh:NO];
        }];
        
        [cell setCellData:self.photoArr imgKey:@"src" total:self.photoModel.num title:itemDic[@"title"]];
        [cell setPhotoItemClickBlk:^(GCUserInfoPhotoCellType type, int index) {
            
            //去个人相册
            [weakSelf goEditPhoto];
        }];
        [cell.collectionV.sideRefreshFooter endLoading];
        if (!self.photoModel.hasNext) {
            [cell.collectionV showEmptyFooterWithMessage:@""];
        }
        
        baseCell = cell;
        
    }
    else if (cellInfoType == GCUserInfoTypeBaseInfo) { //基本资料
        static NSString * CellIdentifierBaseInfo = @"GCUserInfoBaseInfoCell";
        QX9_GCUserInfoBaseInfoCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierBaseInfo];
        if (cell == nil) {
            
            cell = [[QX9_GCUserInfoBaseInfoCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierBaseInfo];
        }
        [cell setCellData:self.userDetail.user title:itemDic[@"title"]];
        
        baseCell = cell;
        
    }
    else if (cellInfoType == GCUserInfoTypeAuth) { //信息认证
        static NSString * CellIdentifierAuth = @"GCUserInfoAuthCell";
        QX9_GCUserInfoAuthCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierAuth];
        if (cell == nil) {
            
            cell = [[QX9_GCUserInfoAuthCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierAuth];
        }
        [cell setCellData:self.userDetail title:itemDic[@"title"]];
        __weak typeof(self) weakSelf = self;
        [cell setItemClickBlk:^(GCUserInfoAuthType type, BOOL isAuth) {
            //认证点击 处理未认证的
            QX9_GCAuthViewController_MY7 * vc = [[QX9_GCAuthViewController_MY7 alloc] init];
            [weakSelf.navigationController pushViewController:vc animated:YES];
        }];
        
        baseCell = cell;
        
    }
    else if (cellInfoType == GCUserInfoTypeIntroduce) { //自我介绍 文字图片
        static NSString * CellIdentifierIntroduce = @"GCUserInfoIntroduceCell";
        QX9_GCUserInfoIntroduceCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierIntroduce];
        if (cell == nil) {
            
            cell = [[QX9_GCUserInfoIntroduceCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierIntroduce];
        }
        NSString *statusTitle = @"";
        if (self.userInfo.introStatus == GCEditIntroduceStatusTypeReview) {
            statusTitle = @"审核中";
        }
        [cell setCellData:self.userDetail.user title:itemDic[@"title"] statusTitle:statusTitle];
        
        [cell setItemImgClickBlk:^(id  _Nonnull data, int index) {
            //图片点击回调
        }];
        
        baseCell = cell;
        
    }
    else if (cellInfoType == GCUserInfoTypeFamily) { //家族
        static NSString * CellIdentifierFamily = @"GCUserInfoFamilyCell";
        QX9_GCUserInfoFamilyCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierFamily];
        if (cell == nil) {
            
            cell = [[QX9_GCUserInfoFamilyCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierFamily];
        }
        [cell setCellData:self.userDetail.family title:itemDic[@"title"]];
        baseCell = cell;
        
    }
    else if (cellInfoType == GCUserInfoTypeTag) { //我的标签
        static NSString * CellIdentifierTag = @"GCUserInfoTagCell";
        QX9_GCUserInfoTagCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierTag];
        if (cell == nil) {
            
            cell = [[QX9_GCUserInfoTagCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierTag];
        }
        [cell setCellData:self.userDetail.user title:itemDic[@"title"]];
        baseCell = cell;
        
    }
    else if (cellInfoType == GCUserInfoTypeSignature) { //个性签名 纯文字
        static NSString * CellIdentifierSignature = @"GCUserInfoSignatureCell";
        QX9_GCUserInfoSignatureCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierSignature];
        if (cell == nil) {
            
            cell = [[QX9_GCUserInfoSignatureCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierSignature];
        }
        [cell setCellText:self.userDetail.user.signature title:itemDic[@"title"] hasRealText:self.userDetail.user.signature.length > 0 ? YES : NO];
        baseCell = cell;
        
    }
    else if (cellInfoType == GCUserInfoTypeGift) { //收到礼物
        static NSString * CellIdentifierGift = @"GCUserInfoGiftCell";
        QX9_GCUserInfoGiftCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierGift];
        if (cell == nil) {
            
            cell = [[QX9_GCUserInfoGiftCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierGift];
        }
        [cell setCellData:self.giftArr title:itemDic[@"title"]];
        __weak typeof(self) weakSelf = self;
        [cell setItemClickBlk:^(QX9_GCUserGiftCellItem_MY7 * _Nonnull item) {
            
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
        baseCell.canEdit = YES;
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

#pragma mark- TableView Delegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary * itemDic = self.dataArr[indexPath.row];
    GCUserInfoType cellInfoType = [itemDic[@"tag"] intValue];
    
    switch (cellInfoType) {
        case GCUserInfoTypeMoment: {
            //去动态
            [self goMoment];
        }
            break;
        case GCUserInfoTypeMyPhoto: {
            [self goEditPhoto];
          
        }
            break;
        case GCUserInfoTypeBaseInfo: {
            QX9_GCEditInfoViewController_MY7 * vc = [[QX9_GCEditInfoViewController_MY7 alloc] init];
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
        case GCUserInfoTypeAuth: {
            QX9_GCAuthViewController_MY7 * vc = [[QX9_GCAuthViewController_MY7 alloc] init];
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
        case GCUserInfoTypeIntroduce: {
            
            if (MWCache.user.realAuth) {
                
                if (self.userInfo.introStatus == GCEditIntroduceStatusTypeReview) {
                    MWToast.showMsg(@"自我介绍审核中，暂无法编辑");
                } else {
                    
                    QX9_GCIntroduceEditViewController_MY7 * vc = [[QX9_GCIntroduceEditViewController_MY7 alloc] init];
                    [self.navigationController pushViewController:vc animated:YES];
                }
               
                
            } else {
                
                NSString *msg = [NSString stringWithFormat:@"%@提倡真实社交，自我介绍需完成真人认证后才可填写哦~",kAppName];
                
                [MWAlerter alertCommonTitle:@"温馨提示" msg:msg leftTitle:@"取消" leftAction:^{
                    GCLog(@"取消");
                } rightTitle:@"确认" rightAction:^{
                    GCLog(@"确认");
                    QX9_GCRealAuthDesViewController_MY7 * vc = [[QX9_GCRealAuthDesViewController_MY7 alloc] init];
                    [self.navigationController pushViewController:vc animated:YES];
                } hideWhenTouchOutside:YES];
        
            }
        
        }
            break;
        case GCUserInfoTypeFamily: {
            
            
            //若未加入家族，则跳转至家族列表界面；若已加入家族，则跳转至我的家族详情。
            BOOL isUnSet = [itemDic[@"unSet"] boolValue];
            if (isUnSet) {
                //去家族列表
                UIViewController * vc = [GCIMModuleService getFamilyController];
                vc.hidesBottomBarWhenPushed = YES;
                [self.navigationController pushViewController:vc animated:YES];
                
            } else {
                //家族详情
                UIViewController * vc = [GCIMModuleService getFamilyDetailViewControllerWithFamilyId:self.userDetail.family.familyId];
                vc.hidesBottomBarWhenPushed = YES;
                [self.navigationController pushViewController:vc animated:YES];
            }
        }
            break;
        case GCUserInfoTypeNoble: {
            //开通贵族
            QX9_GCOpenVIPViewController_MY7 *vc = [[QX9_GCOpenVIPViewController_MY7 alloc] init];
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
        case GCUserInfoTypeTag: {
            QX9_GCTagEditViewController_MY7 * vc = [[QX9_GCTagEditViewController_MY7 alloc] init];
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
        case GCUserInfoTypeSignature: {
            if (MWCache.user.realAuth) {
                QX9_GCSignatureEditViewController_MY7 * vc = [[QX9_GCSignatureEditViewController_MY7 alloc] init];
                [self.navigationController pushViewController:vc animated:YES];
            }
            else{
                NSString *msg = [NSString stringWithFormat:@"%@提倡真实社交，个性签名需完成真人认证后才可填写哦~" ,kAppName];
                [MWAlerter alertCommonTitle:@"温馨提示" msg:msg leftTitle:@"取消" leftAction:^{
                    GCLog(@"取消");
                } rightTitle:@"确认" rightAction:^{
                    GCLog(@"确认");
                    QX9_GCRealAuthDesViewController_MY7 * vc = [[QX9_GCRealAuthDesViewController_MY7 alloc] init];
                    [self.navigationController pushViewController:vc animated:YES];
                } hideWhenTouchOutside:YES];
            }
            
        }
            break;
        case GCUserInfoTypeGift: {
            UIViewController * vc = [GCGiftModuleService getGiftWallViewControllerWithUserId:MWCache.user.userId avatarUrl:MWCache.user.avatar nickName:MWCache.user.disPlayName];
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
    
    CGFloat minAlphaOffset = 30;
    CGFloat maxAlphaOffset = self.headerView.height/2;
    CGFloat offset = scrollView.contentOffset.y;
    CGFloat alpha = (offset - minAlphaOffset) / (maxAlphaOffset - minAlphaOffset);
    
    self.navigationView.backgroundColor = [UIColor colorWithWhite:1 alpha:alpha];
    [self scrChangeNavAlpha:alpha];
}


#pragma mark- Event

/// 返回上一级
/// @param sender 按钮
- (void)backAction:(UIButton *)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

/// 更多 到编辑页面
/// @param sender 按钮
- (void)moreAction:(UIButton *)sender {
    QX9_GCEditInfoViewController_MY7 * vc = [[QX9_GCEditInfoViewController_MY7 alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}


/// 去我的相册编辑
- (void)goEditPhoto {
    QX9_GCUserInfoAblumViewController_MY7 * vc = [[QX9_GCUserInfoAblumViewController_MY7 alloc] init];
    [vc setUpdateBlk:^{
       //相册编辑过了，重新获取数据
        [self refreshAlbumAndPhotoWall];
    }];
    [self.navigationController pushViewController:vc animated:YES];
}

/// 去动态
- (void)goMoment {
    UIViewController * commentVc =  [GCMomentModuleService getUserMomentListWithUserInfo:self.userDetail.user];
    [self.navigationController pushViewController:commentVc animated:YES];
}

/// 更新定位
-(void)updateLocation{
    // 更新定位信息
    BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Location];
    if (permission) {
        [[QX9_GCLocationManager_MY7 shareInstance] startSingleLocationWithIsUpdateServer:YES completionBlock:nil];
    }
    
}

#pragma mark- Setting Getting
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

- (NSArray *)giftArr {
    if (!_giftArr) {
        _giftArr = [[NSArray alloc] init];
    }
    return _giftArr;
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
        
        [_headerView setImgScanBlk:^(NSInteger index, NSArray<QX9_GCAlbumPhotoModel_MY7 *> *photoArr) {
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
                } else {
                    item.type = GCBrowserTypePhoto;
                    item.imgUrl = obj.src;
                }
                [items addObject:item];
            }];
            [MWAudioPlayer stop];
            weakSelf.browser = [QX9_GCBrowserViewController_MY7 browseImageAndVideoModels:items index:index type:AFBrowserTypeDefault];
            weakSelf.browser.didDismissHandler = ^{
                [weakSelf.headerView startPlayVideoIfNeed];
            };
            weakSelf.browser.getTransitionViewBlock = ^UIView * _Nonnull(NSInteger index) {
                return weakSelf.headerView.scrImgV;
            };
        }];
       
        [_headerView setShotHeartBlk:^{
            //不做响应
            //跳转到心动界面
//            GCShotHeartViewController * vc = [[GCShotHeartViewController alloc] init];
//            [weakSelf.navigationController pushViewController:vc animated:YES];
        }];
        [_headerView setSignBlk:^(GCUserDetailModel * info, GCSignViewType type) {
            //标签点击 土豪 魅力 贵族
            if (type == GCSignViewTypeRich) {
                //土豪
                QX9_GCWealthViewController_MY7 * vc = [[QX9_GCWealthViewController_MY7 alloc] init];
                [vc setUserInfo:weakSelf.userDetail];
                [weakSelf.navigationController pushViewController:vc animated:YES];
                return;
            }
            if (type == GCSignViewTypeFavorite) {
                //魅力
                QX9_GCCharmViewController_MY7 * vc = [[QX9_GCCharmViewController_MY7 alloc] init];
                [vc setUserInfo:weakSelf.userDetail];
                [weakSelf.navigationController pushViewController:vc animated:YES];
                return;
            }
            if (type == GCSignViewTypeNoble) {
                //贵族
                QX9_GCOpenVIPViewController_MY7 * vc = [[QX9_GCOpenVIPViewController_MY7 alloc] init];
                [weakSelf.navigationController pushViewController:vc animated:YES];
                return;
            }
        }];
        
        [_headerView setRecordVoiceBlk:^{
           //去录音
            if (![GCRtcModuleService tipRtcIfHasCall:YES])  {
                //录音
              
                [GCMineModuleService voiceSignatureIsWaitForReview:^(BOOL isReview) {
                   
                    if (!isReview) {
                        //语音
                        QX9_GCVoiceSignatureViewController_MY7 * vc = [[QX9_GCVoiceSignatureViewController_MY7 alloc] init];
                        [weakSelf.navigationController pushViewController:vc animated:YES];
                    }
                    
                }];
            }
     
        }];
        
    }
    return _headerView;
}

- (UIImageView *)popTipView {
    if (!_popTipView) {
        _popTipView = [UIImageView new];
        _popTipView.image = [GCMineModuleService imageNamed:@"redPackageTip"];
        _popTipView.hidden = YES;
    }
    return _popTipView;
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
                            UIViewController * vc = [GCGiftModuleService getGiftStoreViewControllerWithUserId:MWCache.user.userId sendCompletion:^(GCGiftModel *model, NSUInteger count) {
                                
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

/// 送礼物请求
- (void)sendGiftWithModel:(GCGiftModel *)giftModel count:(NSUInteger)count {
    GCGiftSendReqModel *reqModel = [GCGiftSendReqModel modelWithGift:giftModel count:(int32_t)count conversationId:MWCache.user.userId conversationType:GCConversationTypeChat userIds:@[@(MWCache.user.userId)]];

    @weakify(self);
    [[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        MWToast.showMsg([NSString stringWithFormat:@"成功送出%lu个%@", count, giftModel.name]);
        [self setData];
    }] sendGiftWithReqModel:reqModel];
}

@end

