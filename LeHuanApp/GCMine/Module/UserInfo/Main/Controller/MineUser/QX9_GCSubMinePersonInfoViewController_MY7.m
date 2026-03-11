//
//  QX9_GCSubMinePersonInfoViewController_MY7.m
//  GCMine
//
//  Created by Apple on 2024/3/26.
//

#import "QX9_GCSubMinePersonInfoViewController_MY7.h"
#import "GCUserDetailModel.h"
#import "GCUserInfoModel.h"
#import "QX9_UserDetailEnum_MY7.h"


#import "QX9_GCUserInfoPhotoCell_MY7.h"
#import "QX9_GCUserInfoAblumViewController_MY7.h"
#import "QX9_GCUserInfoTagCell_MY7.h"
#import "QX9_GCUserInfoBaseInfoCell_MY7.h"
#import "GCUserInfoAuthCell.h"
#import "QX9_GCUserInfoIntroduceCell_MY7.h"

#import "QX9_GCUserInfoSignatureCell_MY7.h"
#import "QX9_GCUserInfoGiftCell_MY7.h"

#import "GCApi+Mine.h"

#import "QX9_GCUserGiftCellItem_MY7.h"


#import <YYCategories/YYCategoriesMacro.h>
#import "GCApi+Gift.h"
#import "QX9_GCEditInfoViewController_MY7.h"
#import "MWCache+MemoryAndDisk.h"
#import "QX9_GCIntroduceEditViewController_MY7.h"




#import "QX9_GCSignatureEditViewController_MY7.h"
#import "QX9_GCPhotoWallModel_MY7.h"

@interface QX9_GCSubMinePersonInfoViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>
@property (nonatomic, strong)  UITableView * tableView;

@property (nonatomic, copy) void(^scrollCallback)(UIScrollView *scrollView);
@property (nonatomic, strong) GCUserDetailModel * userDetail;
@property (nonatomic, strong) GCUserInfoModel *userInfo;
/// 数据源
@property (nonatomic, strong) NSMutableArray * dataArr;

/// 照片
@property (nonatomic, strong) NSMutableArray <QX9_GCAlbumPhotoModel_MY7 *> * photoArr;
// 照片 模型
@property (nonatomic, strong) QX9_GCPhotoListModel_MY7 * photoModel;

/// 收到的礼物列表
@property (nonatomic, strong) NSArray <QX9_GCUserGiftCellItem_MY7 *> * giftArr;

/// 真人照片
@property (nonatomic, strong) NSMutableArray<QX9_GCAlbumPhotoModel_MY7 *> *realPhotoArray;

@end

@implementation QX9_GCSubMinePersonInfoViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.view.backgroundColor = Color(@"#F6F7FA");
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];

    self.tableView.frame = self.view.bounds;
}


#pragma mark - getter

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

- (NSMutableArray <QX9_GCAlbumPhotoModel_MY7 *> *)realPhotoArray {
    if (!_realPhotoArray) {
        _realPhotoArray = [[NSMutableArray alloc] init];
    }
    return _realPhotoArray;
}

- (NSMutableArray <QX9_GCAlbumPhotoModel_MY7 *> *)photoArr {
    if (!_photoArr) {
        _photoArr = [[NSMutableArray alloc] init];
    }
    return _photoArr;
}

- (UITableView *)tableView
{
    if(!_tableView){
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.backgroundColor = UIColor.whiteColor;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.estimatedRowHeight = 60;
        _tableView.rowHeight = UITableViewAutomaticDimension;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.bounces = NO;
        //CGFloat bottomH = 56 + SafeArea_H;
       // _tableView.contentInset = UIEdgeInsetsMake(0, 0, bottomH, 0);
        
        [self.view addSubview:_tableView];
    }
    return _tableView;
}


- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    !self.scrollCallback ?: self.scrollCallback(scrollView);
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
    
     if (cellInfoType == GCUserInfoTypeMyPhoto) { //我的相册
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
        GCUserInfoAuthCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierAuth];
        if (cell == nil) {
            
            cell = [[GCUserInfoAuthCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierAuth];
        }
        [cell setCellData:self.userDetail title:itemDic[@"title"]];
        __weak typeof(self) weakSelf = self;
        [cell setItemClickBlk:^(GCUserInfoAuthType type, BOOL isAuth) {
            //认证点击 处理未认证的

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
       
        baseCell = cell;
        
    }
    
    if (baseCell) {
        
        baseCell.selectionStyle = UITableViewCellSelectionStyleNone;
        baseCell.accessoryType = UITableViewCellAccessoryNone;
        if(cellInfoType != GCUserInfoTypeSignature){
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

        }
            break;
        case GCUserInfoTypeIntroduce: {
        
        }
            break;
        case GCUserInfoTypeTag: {
            
        }
            break;
        case GCUserInfoTypeSignature: {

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



#pragma mark - actions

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


#pragma mark - 获取网络请求

/// 获取相册
/// @param refresh 数据刷新
- (void)getAlbumRequestIsRefresh:(BOOL)refresh {
    
    if (refresh) {
        self.photoModel = nil;
    }
   
    @weakify(self);
    [[[self.api makeDataClass:[QX9_GCPhotoListModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        @strongify(self);
        if (response.isSuccess) {
            QX9_GCPhotoListModel_MY7 * model = [QX9_GCPhotoListModel_MY7 yy_modelWithJSON:response.responseObject];
            if (refresh) {
                [self.photoArr removeAllObjects];
            }
            self.photoModel = model;
            [self.photoArr addObjectsFromArray:model.list];
            [self.tableView reloadData];
            
        }
     
    }] getPhotoListWithPos:self.photoModel.nextPos size:20 userId:MWCache.user.userId];
}

/// 获取相册 和 照片墙数据
- (void)refreshAlbumAndPhotoWall {
    //获取相册
    [self getAlbumRequestIsRefresh:YES];
    
    //获取照片墙数据
   
    @weakify(self);
    [[[self.api makeDataClass:[QX9_GCPhotoWallModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        @strongify(self);
        if (response.isSuccess) {
            QX9_GCPhotoWallModel_MY7 * model = [QX9_GCPhotoWallModel_MY7 yy_modelWithJSON:response.responseObject];
            QX9_GCAlbumPhotoModel_MY7 * userHeader = [QX9_GCAlbumPhotoModel_MY7 new];
            userHeader.src = MWCache.user.avatar;
            
            NSMutableArray * arr = [NSMutableArray array];
            [arr addObject:userHeader];
            [arr addObjectsFromArray:model.list];
            
            self.realPhotoArray = arr;
        } else {
            [Global_lh_Current_VC.view showmsg:(response.msg)];
        }
       
    }] getRealPhotoListWithUserId:MWCache.user.userId];
}


/// 送礼物请求
- (void)sendGiftWithModel:(GCGiftModel *)giftModel count:(NSUInteger)count {
    GCGiftSendReqModel *reqModel = [GCGiftSendReqModel modelWithGift:giftModel count:(int32_t)count conversationId:MWCache.user.userId conversationType:GCConversationTypeChat userIds:@[@(MWCache.user.userId)]];

    @weakify(self);
    [[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        [Global_lh_Current_VC.view showmsg:([NSString stringWithFormat:@"成功送出%lu个%@", count, giftModel.name])];
        //[self setData];
    }] sendGiftWithReqModel:reqModel];
}

- (void)requestGiftData
{
    @weakify(self);
    [[[self.api makeDataClass:GCGiftWallListModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        @strongify(self);
        if (!response.isSuccess) {
         
            return;
        }
        GCGiftWallListModel *resData = [GCGiftWallListModel yy_modelWithJSON:response.responseObject];
        //数据转换
        self.giftArr = [QX9_GCUserGiftCellItem_MY7 getGiftCellItemFrom:resData.gifts];
        if (self.giftArr.count) { //是否隐藏
           
            [self.tableView reloadData];
           
        }
        
    }]  getGiftWallWithUseId:MWCache.user.userId pos:0 size:12];
}

#pragma mark - JXPagingViewListViewDelegate

- (UIView *)listView {
    return self.view;
}

- (UIScrollView *)listScrollView {
    return self.tableView;
}

- (void)listViewDidScrollCallback:(void (^)(UIScrollView *))callback {
    self.scrollCallback = callback;
}

- (void)listWillAppear {
    LHLog(@"%@:%@", self.title, NSStringFromSelector(_cmd));
}

- (void)listDidAppear {
    LHLog(@"%@:%@", self.title, NSStringFromSelector(_cmd));
}

- (void)listWillDisappear {
    LHLog(@"%@:%@", self.title, NSStringFromSelector(_cmd));
}

- (void)listDidDisappear {
    LHLog(@"%@:%@", self.title, NSStringFromSelector(_cmd));
}




#pragma mark - public

- (void)startLoadDataWithUser:(GCUserDetailModel *)userDetail
{
    _userDetail = userDetail;
    [self configDataSource];
}

- (void)reloadWithUserInfo:(GCUserInfoModel *)userInfo
{
    _userInfo = userInfo;
    [self getAlbumRequestIsRefresh:YES];
    [self.tableView reloadData];
    
}


- (void)configDataSource
{
    //有就添加 没有不添加
    NSMutableArray * tmpInfoArr = [NSMutableArray array];
    
    if (_userDetail) {
        //[tmpInfoArr addObject:@{@"title":@"认证信息",@"tag":@(GCUserInfoTypeAuth)}];
    }
    
    if ([QX9_GCUserInfoBaseInfoCell_MY7 getBaseInfoArrWithUserInfo:_userDetail.user].count) {
        [tmpInfoArr addObject:@{@"title":@"基本资料",@"tag":@(GCUserInfoTypeBaseInfo)}];
    }
    
    
    if (_userDetail.user) {
        if (_userDetail.user.signature.length) {
            [tmpInfoArr addObject:@{@"title":@"个性签名",@"tag":@(GCUserInfoTypeSignature)}];
        }
        else{
            [tmpInfoArr addObject:@{@"title":@"个性签名",@"tag":@(GCUserInfoTypeSignature),@"unSet":@(NO), @"unSetStr":@"去填写"}];
        }
    }
    
    
    if (_userDetail) {
        [tmpInfoArr addObject:@{@"title":@"个人相册",@"tag":@(GCUserInfoTypeMyPhoto)}];
    }
    
    
    if (_userDetail) {
        [tmpInfoArr addObject:@{@"title":@"自我介绍",@"tag":@(GCUserInfoTypeIntroduce)}];
    }
    
    if (_userDetail) {
        if (![NSString isJsonString:_userDetail.user.label]) {
            BOOL hasSetTag = [_userDetail.user.label componentsSeparatedByString:@","].count;
            [tmpInfoArr addObject:@{@"title":@"我的标签",@"tag":@(GCUserInfoTypeTag),@"unSet":@(!hasSetTag), @"unSetStr":@"去设置"}];
        }
        else{
            [tmpInfoArr addObject:@{@"title":@"我的标签",@"tag":@(GCUserInfoTypeTag),@"unSet":@(YES), @"unSetStr":@"去设置"}];
        }
        
    }
    
    [tmpInfoArr addObject:@{@"title":@"收到礼物",@"tag":@(GCUserInfoTypeGift)}];
    
    self.dataArr = tmpInfoArr;
    
    
    [self requestGiftData];
    [self.tableView reloadData];
}

@end
