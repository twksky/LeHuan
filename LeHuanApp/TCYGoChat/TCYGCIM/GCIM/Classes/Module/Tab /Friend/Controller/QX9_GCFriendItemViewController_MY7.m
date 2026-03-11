//
//  GCFriendItemViewController.m
//  GCIM
//
//  Created by 桓征 on 2022/1/12.
//

#import "QX9_GCFriendItemViewController_MY7.h"
#import <MWPageState/MWPageState.h>
#import "QX9_GCFriendInfoCell_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
#import <GCPublic/GCMineModuleService.h>
#import <MWAlerter/MWAlerter.h>
#import "QX9_GCFriendListModel_MY7.h"
#import <GCPublic/GCApi+IM.h>
#import <YYModel/YYModel.h>
#import <GCPublic/NSDate+Extension.h>
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import "TCYGCGlobalConfigModel.h"

@interface QX9_GCFriendItemViewController_MY7 ()
//展示数据源
@property (nonatomic, strong) NSMutableArray *dataSource;
//请求参数Model
@property (nonatomic, strong) QX9_GCReqFriendListModel_MY7 *reqModel;
@end

@implementation QX9_GCFriendItemViewController_MY7


- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

/// subview 初始化
- (void)setupViews {
    self.view.backgroundColor = UIColor.clearColor;
    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.makePageState(MWPageStateEmptyData).font(GCFont_Regular(14)).titleColor(GCColor_Text4).title(@"暂无好友，快去发现TA吧～").image([GCIMModuleService imageNamed:@"friend_empty"]).backgroundColor(UIColor.clearColor).offset(CGPointMake(0, -100));
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.allowsSelection = NO;
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 130)];
    [self.tableView registerClass:[QX9_GCFriendInfoCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCFriendInfoCell_MY7.class)];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(5);
        make.left.right.bottom.mas_equalTo(0);
    }];
    @weakify(self);
    [self.tableView attachRefreshHeaderBlock:^{
        @strongify(self);
        [self getNetData:NO];
    }];
}

//数据相关初始化
- (void)bindData {
    self.reqModel = [QX9_GCReqFriendListModel_MY7 new];
    self.reqModel.pos = 0;
    self.reqModel.size = 20;
    if (self.itemType == GCFriendItemTypeClose) {
        self.reqModel.orderBy = GCReqFriendListOrderTypeIntimacy;
    } else {
        self.reqModel.orderBy = GCReqFriendListOrderTypeNone;
    }
    [self getNetData:NO];
}

/// 获取数据
- (void)getNetData:(BOOL)isLoadMore {
    if (!isLoadMore) {
        self.reqModel.pos = 0;
        self.tableView.mj_footer = nil;
    }
    @weakify(self);
    GCApi *api = [[[self.api makeDataClass:QX9_GCFriendListModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        QX9_GCFriendListModel_MY7 *listModel = (QX9_GCFriendListModel_MY7 *)response.data;
        self.reqModel.pos = listModel.nextPos;
        NSArray *items = [self itemsFromModels:listModel.items];
        if (!isLoadMore) {
            [self.dataSource removeAllObjects];
            if (listModel.hasNext) {
                [self addRefreshFooter];
            }
        }
        [self.dataSource addObjectsFromArray:items];
        [self.tableView refreshSuccessWithHasNextPage:listModel.hasNext];
        [self queryAllUserOnline];
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        MWToast.show(response.msg);
        [self.tableView refreshFailure];
    }];
    NSDictionary *param = [self.reqModel yy_modelToJSONObject];
    if (self.itemType == GCFriendItemTypeClose) {
        [api getCloseRelationListWithParam:param];
    } else if (self.itemType == GCFriendItemTypeAttention) {
        [api getAttentionListWithParam:param];
    } else if (self.itemType == GCFriendItemTypeFans) {
        [api getFansListWithParam:param];
    }
}

/// 数据转化为cellItem
- (NSArray *)itemsFromModels:(NSArray<QX9_GCFriendModel_MY7 *> *)models {
    NSMutableArray *items = [NSMutableArray array];
    NSMutableDictionary *unshowInIntimacyDict = [NSMutableDictionary dictionary];
    if (self.itemType == GCFriendItemTypeClose) {
        [MWCache.unshowInIntimacy enumerateObjectsUsingBlock:^(NSNumber*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            [unshowInIntimacyDict setObject:@(YES) forKey:obj];
        }];
    }
    [models enumerateObjectsUsingBlock:^(QX9_GCFriendModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (self.itemType == GCFriendItemTypeClose) {
            NSNumber *isUnshow = [unshowInIntimacyDict objectForKey:@(obj.user.userId)];
            if (isUnshow.boolValue) {
                return;
            }
            if (obj.user.userId == MWCache.user.userId) {
                return;
            }
        }
        QX9_GCFriendInfoCellItem_MY7 *item = [QX9_GCFriendInfoCellItem_MY7 new];
        item.itemId = obj.user.userId;
        item.iconUrl = [obj.user.avatar gc_imageUrlWithQuality:20];
        item.name = obj.user.disPlayName;
        item.showRedName = [obj.user getRedNameRights];
        item.isMan = obj.user.gender == GCGenderTypeMale;
        item.age = [NSDate getAgeWithTimeStap:obj.user.birthDay];
        item.closeValue = [NSString stringWithFormat:@"%.1f", obj.intimacy / 100.0];
        item.closeLevel = obj.level;
        
        item.showCloseValue = self.itemType == GCFriendItemTypeClose;
        item.showCloseIcon = self.itemType == GCFriendItemTypeClose && obj.intimacy >= MWCache.globalConfig.showIntimacy;
        item.showAttentionBtn = self.itemType == GCFriendItemTypeFans && !obj.isFriend && !self.isSelectMode;
        item.isFriend = obj.isFriend;
        [item setupAudioItemWithUrl:obj.user.voiceSignature duration:obj.user.voiceLen];
        @weakify(self);
        @weakify(item);
        item.didSelectHandler = ^(id  _Nonnull cItem) {
            @strongify(self);
            [MWAudioPlayer stop];
            if (self.isSelectMode) {
                !self.didSelectedHandler ?: self.didSelectedHandler(obj);
                return;
            }
            UIViewController *ctl = [GCIMModuleService getChatViewControllerWithConversationId:obj.user.userId type:GCConversationTypeChat];
            [self.navigationController pushViewController:ctl animated:YES];
        };
        item.attentionHanlder = ^(id  _Nonnull cItem) {
            @strongify(self);
            @strongify(item);
            [self payAttentionActionWithItem:item model:obj];
        };
        item.longPressHanlder = ^(id  _Nonnull cItem) {
            @strongify(self);
            @strongify(item);
            if (self.isSelectMode) {
                return;
            }
            [self longPressActionWithItem:item model:obj];
        };
        [items addObject:item];
    }];
    return items;
}

/// 新增tableview refreshFooter
- (void)addRefreshFooter {
    @weakify(self);
    [self.tableView attachRefreshFooterBlock:^{
        @strongify(self);
        [self getNetData:YES];
    }];
}

/// 长按事件
- (void)longPressActionWithItem:(QX9_GCFriendInfoCellItem_MY7 *)item model:(QX9_GCFriendModel_MY7 *)model {
    @weakify(self);
    void(^removeSuccessBlock)(void) = ^ {
        @strongify(self);
        [self.dataSource removeObject:item];
        [self.tableView reloadData];
    };
    
    switch (self.itemType) {
        case GCFriendItemTypeClose: {
            [MWAlerter alertSheetTitle:@"更多" items:@[@"把TA移出最亲密的人"] itemAction:^(MWAlerter *alerter, NSInteger index) {
                
                NSMutableArray *array = [NSMutableArray arrayWithArray:MWCache.unshowInIntimacy];
                if (![array containsObject:@(model.user.userId)]) {
                    [array addObject:@(model.user.userId)];
                    MWCache.unshowInIntimacy = array.mutableCopy;
                    removeSuccessBlock();
                }
            }];
        }
            break;
        case GCFriendItemTypeAttention: {
            [MWAlerter alertSheetTitle:@"更多" items:@[@"取消关注"] itemAction:^(MWAlerter *alerter, NSInteger index) {
                @weakify(self);
                [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
                    @strongify(self);
                    [self.superController friendDataInteractType:GCFriendInteractTypeCancelAttention model:model];
                    MWToast.showMsg(@"取消关注成功");
                    removeSuccessBlock();
                }] makeFailureHandler:^(MWResponseModel *response) {
                    MWToast.showMsg(@"当前网络异常，请检查网络后重试");
                }] cancelAttentionUserWithUserId:item.itemId];
            }];
        }
            break;
        case GCFriendItemTypeFans: {
            [MWAlerter alertSheetTitle:@"更多" items:@[@"移除粉丝"] itemAction:^(MWAlerter *alerter, NSInteger index) {
                @weakify(self);
                [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
                    @strongify(self);
                    [self.superController friendDataInteractType:GCFriendInteractTypeRemoveFans model:model];
                    MWToast.showMsg(@"移除粉丝成功");
                    removeSuccessBlock();
                }] makeFailureHandler:^(MWResponseModel *response) {
                    MWToast.showMsg(@"当前网络异常，请检查网络后重试");
                }] removeFansWithUserId:item.itemId];
            }];
        }
            break;
            
        default:
            break;
    }
}

/// 关注事件
- (void)payAttentionActionWithItem:(QX9_GCFriendInfoCellItem_MY7 *)item model:(QX9_GCFriendModel_MY7 *)model {
    @weakify(self);
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        MWToast.showMsg(@"关注成功");
        item.showAttentionBtn = NO;
        item.isFriend = YES;
        [self.superController friendDataInteractType:GCFriendInteractTypeAttention model:model];
    }] makeFailureHandler:^(MWResponseModel *response) {
        MWToast.showMsg(response.msg);
    }] payAttentionUserWithUserId:item.itemId];
}

/// 通过itemid 查找对应的item
- (QX9_GCFriendInfoCellItem_MY7 *)findItemWithItemId:(int64_t)itemId {
    __block QX9_GCFriendInfoCellItem_MY7 *item = nil;
    [self.dataSource enumerateObjectsUsingBlock:^(QX9_GCFriendInfoCellItem_MY7*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.itemId == itemId) {
            item = obj;
            *stop = YES;
        }
    }];
    return item;
}

/// 改变排序方式，只有亲密列表支持
- (void)changeOrderType {
    if (self.itemType != GCFriendItemTypeClose) {
        return;
    }
    if (self.reqModel.orderBy == GCReqFriendListOrderTypeIntimacy) {
        self.reqModel.orderBy = GCReqFriendListOrderTypeChatTime;
    } else {
        self.reqModel.orderBy = GCReqFriendListOrderTypeIntimacy;
    }
    [self getNetData:NO];
}

#pragma mark - GCFriendDataInteractPotocol

- (void)friendDataInteractType:(GCFriendInteractType)type model:(id)model {
    if (![model isKindOfClass:QX9_GCFriendModel_MY7.class] || !self.isViewLoaded) {
        return;
    }
    QX9_GCFriendModel_MY7 *friendModel = (QX9_GCFriendModel_MY7 *)model;
    switch (type) {
        case GCFriendInteractTypeAttention:
            if (self.itemType == GCFriendItemTypeFans) {
                return;
            } else if (self.itemType == GCFriendItemTypeClose) {
                QX9_GCFriendInfoCellItem_MY7 *item = [self findItemWithItemId:friendModel.user.userId];
                item.isFriend = YES;
            } else {
                friendModel.isFriend = YES;
                NSArray *items = [self itemsFromModels:@[friendModel]];
                [self.dataSource insertObject:items.firstObject atIndex:0];
                [self.tableView reloadData];
                //新增加
                [self queryNewMessageUserOnline:items.firstObject];
            }
            break;
          
        case GCFriendInteractTypeCancelAttention:
            if (self.itemType == GCFriendItemTypeClose) {
                QX9_GCFriendInfoCellItem_MY7 *item = [self findItemWithItemId:friendModel.user.userId];
                item.isFriend = NO;
            } else if (self.itemType == GCFriendItemTypeFans) {
                QX9_GCFriendInfoCellItem_MY7 *item = [self findItemWithItemId:friendModel.user.userId];
                item.isFriend = NO;
                item.showAttentionBtn = YES;
            } else if (self.itemType == GCFriendItemTypeAttention) {
                QX9_GCFriendInfoCellItem_MY7 *item = [self findItemWithItemId:friendModel.user.userId];
                [self.dataSource removeObject:item];
                [self.tableView reloadData];
            }
            break;
            
        case GCFriendInteractTypeRemoveFans:
            if (self.itemType == GCFriendItemTypeFans) {
                return;
            } else if (self.itemType == GCFriendItemTypeAttention || self.itemType == GCFriendItemTypeClose) {
                QX9_GCFriendInfoCellItem_MY7 *item = [self findItemWithItemId:friendModel.user.userId];
                item.isFriend = NO;
            }
            break;
        default:
            break;
    }
}

- (void)reloadAllData {
    if (!self.isViewLoaded) {
        return;
    }
    [self getNetData:NO];
}

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.dataSource.count) {
        return UITableViewCell.new;
    }
    QX9_GCFriendInfoCellItem_MY7 *item = [self.dataSource objectAtIndex:indexPath.row];
    QX9_GCFriendInfoCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCFriendInfoCell_MY7.class) forIndexPath:indexPath];
    [cell reloadCellWithItem:item];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 68;
}

- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath {
    cell.backgroundColor = UIColor.clearColor;
}

#pragma mark -Getter

- (NSMutableArray *)dataSource {
    if (!_dataSource) {
        _dataSource = [NSMutableArray array];
    }
    return _dataSource;
}

#pragma mark - 获取在线状态

//查询新增加的单条消息
- (void)queryNewMessageUserOnline:(QX9_GCFriendInfoCellItem_MY7 *)item
{
    if(item.itemId <= 0){
        return;
    }
    
    NSArray *allIds = @[@(item.itemId)];
    
    [self pageQueryUserOnlineStatus:allIds];
    
}

/// 查询一页的
/// - Parameter item: 用户id数组
- (void)pageQueryUserOnlineStatus:(NSArray *)item
{
    if(item.count == 0){
        return;
    }
    [[GCApi.api makeCompletionHandler:^(MWResponseModel *response) {
       
        if(!response.isSuccess){
            return;
        }
        if(![response.data isKindOfClass:[NSDictionary class]]){
            return;
        }
        NSDictionary *online = response.data[@"online"];
        if(![online isKindOfClass:[NSDictionary class]]){
            return;
        }
        
        int64_t stimestamp = [response.data[@"timestamp"] longLongValue];
        
        //WeakSelf(self)
        [self.dataSource enumerateObjectsUsingBlock:^(QX9_GCFriendInfoCellItem_MY7*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            //StrongSelf(self)
            /*
            if(online[@(obj.itemId).stringValue]){
                GCUserOnlineItem *onlineItem = [[GCUserOnlineItem alloc]init];
                onlineItem.userId = obj.itemId;
                onlineItem.timestamp = timestamp;
                onlineItem.onlineTime = [online[@(obj.itemId).stringValue] longLongValue];
                obj.onlineItem = onlineItem;
            }*/
            
            NSDictionary *obDict = online[@(obj.itemId).stringValue];
            GCUserOnlineItem *onlineItem = [GCUserOnlineItem generateOnlineItem:obj.itemId map:obDict stimestamp:stimestamp];
            if(onlineItem){
                obj.onlineItem = onlineItem;
            }
        }];
        [self.tableView reloadData];
        
    }]queryUserOnline:item] ;
    NSLog(@"在线状态--%@-%@",self,item);
}

- (void)queryAllUserOnline
{
    // 每次只能查询20条数据
    __block  NSMutableDictionary *users =  [NSMutableDictionary dictionary];
    [self.dataSource enumerateObjectsUsingBlock:^(QX9_GCFriendInfoCellItem_MY7*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if(obj.itemId >0){
            users[@(obj.itemId)] = @"1";
        }
    }];

    NSInteger page = 20;
    NSArray *allIds = users.allKeys;
    if(allIds.count == 0){
        return;
    }
    NSInteger count = allIds.count/page + 1;
    NSInteger lastIndexCount = allIds.count - (count-1)*page;
    for (NSInteger i = 0; i < count; i++) {
        NSArray *indexIds = nil;
        if(i == count-1){
            // 如果是最后
            indexIds = [allIds subarrayWithRange:NSMakeRange(i*page, lastIndexCount)];
        }else{
            indexIds = [allIds subarrayWithRange:NSMakeRange(i*page, page)];
        }
        [self pageQueryUserOnlineStatus:indexIds];
    }
   // self.lastRequestTime = ServerTimestamp;

}

@end
