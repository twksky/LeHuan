//
//  QX9_GCSubPersonInfoViewController_MY7.m
//  GCMine
//
//  Created by Apple on 2024/3/26.
//

#import "QX9_GCSubPersonInfoViewController_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import <AFPageClient/AFPageTableView.h>
#import "GCPublic.h"
#import "GCUserDetailModel.h"
#import "QX9_UserDetailEnum_MY7.h"
#import "MWCache+MemoryAndDisk.h"


#import "QX9_GCUserGiftCellItem_MY7.h"
#import "GCApi+Gift.h"

#import "GCApi+Mine.h"
#import "QX9_GCUserInfoBaseInfoCell_MY7.h"
#import "QX9_GCUserInfoPhotoCell_MY7.h"
#import "QX9_GCUserInfoAblumViewController_MY7.h"
#import "QX9_GCUserInfoTagCell_MY7.h"
#import "QX9_GCUserInfoBaseInfoCell_MY7.h"
#import "GCUserInfoAuthCell.h"
#import "QX9_GCUserInfoIntroduceCell_MY7.h"

#import "QX9_GCUserInfoSignatureCell_MY7.h"
#import "QX9_GCUserInfoGiftCell_MY7.h"
#import "QX9_GCBrowserViewController_MY7.h"

#import <YYCategories/YYCategoriesMacro.h>



@interface QX9_GCSubPersonInfoViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource,AFPageClientChildViewControllerDelegate>

@property (nonatomic, strong)  UITableView * tableView;
@property (nonatomic, copy) void(^scrollCallback)(UIScrollView *scrollView);

/// 数据源
@property (nonatomic, strong) NSMutableArray * dataArr;

@property (nonatomic, strong) GCUserDetailModel * userDetail;

/// 收到的礼物列表
@property (nonatomic, strong) NSArray <QX9_GCUserGiftCellItem_MY7 *> * giftArr;

@property (nonatomic, strong) NSMutableArray <QX9_GCAlbumPhotoModel_MY7 *> * photoArr;

@property (nonatomic, strong) QX9_GCPhotoListModel_MY7 * photoModel;

@end

@implementation QX9_GCSubPersonInfoViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self setupView];
    self.view.backgroundColor = Color(@"#F6F7FA");
   // self.navigationController.interactivePopGestureRecognizer.enabled = NO;
}

- (void)setupView
{
    [self tableView];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];

    self.tableView.frame = self.view.bounds;
}
#pragma mark - getter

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
        CGFloat bottomH = 56 + SafeArea_H;
        _tableView.contentInset = UIEdgeInsetsMake(0, 0, bottomH, 0);
        
        [self.view addSubview:_tableView];
    }
    return _tableView;
}





- (NSMutableArray <QX9_GCAlbumPhotoModel_MY7 *> *)photoArr {
    if (!_photoArr) {
        _photoArr = [[NSMutableArray alloc] init];
    }
    return _photoArr;
}



#pragma mark - UITableViewDelegate && UITableViewDataSource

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
    if (cellInfoType == GCOtherUserInfoTypeMyPhoto) { //我的相册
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
        GCUserInfoAuthCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierAuth];
        if (cell == nil) {

            cell = [[GCUserInfoAuthCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierAuth];
        }
        [cell setCellData:self.userDetail title:itemDic[@"title"]];
        __weak typeof(self) weakSelf = self;
        [cell setItemClickBlk:^(GCUserInfoAuthType type, BOOL isAuth) {
           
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
           
        }];
        baseCell = cell;

    }
    
    if (baseCell) {
        
        baseCell.selectionStyle = UITableViewCellSelectionStyleNone;
        baseCell.accessoryType = UITableViewCellAccessoryNone;
        baseCell.canEdit = NO;
        if (cellInfoType == GCOtherUserInfoTypeGift) {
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
        case GCOtherUserInfoTypeGift: {
            UIViewController * vc = [GCGiftModuleService getGiftWallViewControllerWithUserId:self.userDetail.user.userId avatarUrl:self.userDetail.user.avatar nickName:self.userDetail.user.disPlayName];
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;

        default:
            break;
    }
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    !self.scrollCallback ?: self.scrollCallback(scrollView);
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


#pragma mark 数据请求

- (void)startLoadDataWithUser:(GCUserDetailModel *)userDetail
{
    _userDetail = userDetail;
   // [self configDataSource];
    
    // 不隐藏礼物
    if (!_userDetail.privacy.hideGift) {
        
        [self requestGiftData];
    }else{
        [self requestAlbumData];
    }
}


- (void)requestGiftData
{
    WeakSelf(self);
    [[[self.api makeDataClass:GCGiftWallListModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        
        GCGiftWallListModel *resData = [GCGiftWallListModel yy_modelWithJSON:response.responseObject];
        //数据转换
        self.giftArr = [QX9_GCUserGiftCellItem_MY7 getGiftCellItemFrom:resData.gifts];
        
       
        [self requestAlbumData];
        
        
    }]  getGiftWallWithUseId:self.userDetail.user.userId pos:0 size:12];
}


- (void)requestAlbumData
{
    WeakSelf(self);
    [[[self.api makeDataClass:[QX9_GCPhotoListModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            [self.photoArr removeAllObjects];
            QX9_GCPhotoListModel_MY7 * model = [QX9_GCPhotoListModel_MY7 yy_modelWithJSON:response.responseObject];
            
            self.photoModel = model;
            [self.photoArr addObjectsFromArray:model.list];
            
        }
      
        
        [self configDataSource];
    }] getPhotoListWithPos:0 size:20 userId:self.userDetail.user.userId];
}



- (void)configDataSource
{
    //有就添加 没有不添加
    NSMutableArray * tmpInfoArr = [NSMutableArray array];
    
    if (_userDetail) {
       // [tmpInfoArr addObject:@{@"title":@"认证信息",@"tag":@(GCOtherUserInfoTypeAuth)}];
    }
    
    if ([QX9_GCUserInfoBaseInfoCell_MY7 getBaseInfoArrWithUserInfo:self.userDetail.user].count) {
        [tmpInfoArr addObject:@{@"title":@"基本资料",@"tag":@(GCOtherUserInfoTypeBaseInfo)}];
    }
    
    
    if (_userDetail.user.signature.length) {
        [tmpInfoArr addObject:@{@"title":@"个性签名",@"tag":@(GCOtherUserInfoTypeSignature)}];
    }
    
    // NSPredicate * prePhoto = [NSPredicate predicateWithFormat:@"tag=%@",@(GCOtherUserInfoTypeMyPhoto)];
    // BOOL hasAddAlbum = [self.dataArr filteredArrayUsingPredicate:prePhoto].count;
    if (self.photoArr.count) {
        [tmpInfoArr addObject:@{@"title":@"个人相册",@"tag":@(GCOtherUserInfoTypeMyPhoto)}];
    }
    
    
    if (_userDetail.user.introduction.length) {
        [tmpInfoArr addObject:@{@"title":@"自我介绍",@"tag":@(GCOtherUserInfoTypeIntroduce)}];
    }
    
    if ([_userDetail.user.label componentsSeparatedByString:@","].count && ![NSString isJsonString:_userDetail.user.label]) {
        [tmpInfoArr addObject:@{@"title":@"我的标签",@"tag":@(GCOtherUserInfoTypeTag)}];
    }
    
    //NSPredicate * pre = [NSPredicate predicateWithFormat:@"tag=%@",@(GCOtherUserInfoTypeGift)];
   // BOOL hasAddGift = [self.dataArr filteredArrayUsingPredicate:pre].count;
    
    [tmpInfoArr addObject:@{@"title":@"收到礼物",@"tag":@(GCOtherUserInfoTypeGift)}];
   
    
    self.dataArr = tmpInfoArr;
    
    [self.tableView reloadData];
    
}


/// 送礼物请求
- (void)sendGiftWithModel:(GCGiftModel *)giftModel count:(NSUInteger)count {
    GCGiftSendReqModel *reqModel = [GCGiftSendReqModel modelWithGift:giftModel count:(int32_t)count conversationId:self.userDetail.user.userId conversationType:GCConversationTypeChat userIds:@[@(self.userDetail.user.userId)]];

    @weakify(self);
    [[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        [Global_lh_Current_VC.view showmsg:([NSString stringWithFormat:@"成功送出%lu个%@", count, giftModel.name])];
       // [self setData];
    }] sendGiftWithReqModel:reqModel];
}
@end
