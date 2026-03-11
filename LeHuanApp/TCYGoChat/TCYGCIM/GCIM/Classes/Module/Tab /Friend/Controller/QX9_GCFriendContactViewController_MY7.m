//
//  GCFriendContactViewController.m
//  GCIM
//
//  Created by 桓征 on 2022/1/12.
//

#import "QX9_GCFriendContactViewController_MY7.h"
#import <MWPageState/MWPageState.h>
#import "QX9_GCFriendInfoCell_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import <GCPublic/GCIMModuleService.h>
#import <GCPublic/GCPublic.h>
#import "QX9_GCLetterIndexView_MY7.h"
#import "QX9_GCFriendInfoSectionHeader_MY7.h"
#import <MWAlerter/MWAlerter.h>
#import "QX9_GCFriendListModel_MY7.h"
#import <GCPublic/GCApi+IM.h>
#import <YYModel/YYModel.h>
#import <GCPublic/NSDate+Extension.h>
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import "TCYGCGlobalConfigModel.h"
#import "MWDataSync+Extension.h"

@interface QX9_GCFriendContactViewController_MY7 ()<GCLetterIndexViewDelegate, GCLetterIndexViewDataSource>
//好友数据
@property (nonatomic, strong) NSMutableArray *dataSource;
//分组title
@property (nonatomic, strong) NSMutableArray *titleArray;
//索引
@property (nonatomic, strong) QX9_GCLetterIndexView_MY7 *letterIndexView;
//请求参数Model
@property (nonatomic, strong) QX9_GCReqFriendListModel_MY7 *reqModel;
//key值为首字母，objc为item数组
@property (nonatomic, strong) NSMutableDictionary *letterGroupDict;
//置顶的内容
@property (nonatomic, strong) NSMutableArray *topItems;
@end

@implementation QX9_GCFriendContactViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

/// 初始化view相关
- (void)setupViews {
    self.view.backgroundColor = UIColor.clearColor;
    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.makePageState(MWPageStateEmptyData).font(GCFont_Regular(14)).titleColor(GCColor_Text4).title(@"暂无好友，快去发现TA吧～").image([GCIMModuleService imageNamed:@"friend_empty"]).backgroundColor(UIColor.clearColor).offset(CGPointMake(0, -100));
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.allowsSelection = NO;
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 130)];
    [self.tableView registerClass:[QX9_GCFriendInfoCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCFriendInfoCell_MY7.class)];
    [self.tableView registerClass:QX9_GCFriendInfoSectionHeader_MY7.class forHeaderFooterViewReuseIdentifier:NSStringFromClass(QX9_GCFriendInfoSectionHeader_MY7.class)];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    @weakify(self);
    [self.tableView attachRefreshHeaderBlock:^{
        @strongify(self);
        [self getNetData:NO];
    }];
    
    [self.view addSubview:self.letterIndexView];
    [self.letterIndexView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(0);
        make.bottom.mas_equalTo(-110);
        make.right.mas_equalTo(-2);
        make.width.mas_equalTo(30);
    }];
}

- (void)bindData {
    self.reqModel = [QX9_GCReqFriendListModel_MY7 new];
    self.reqModel.pos = 0;
    self.reqModel.size = 1000;
    [self transformTopModelToItems];
    [self getNetData:NO];
}

/// 获取源数据
- (void)getNetData:(BOOL)isLoadMore {
    if (!isLoadMore) {
        self.reqModel.pos = 0;
        [self.dataSource removeAllObjects];
        [self.letterGroupDict removeAllObjects];
        [self.titleArray removeAllObjects];
    }
    @weakify(self);
    [[[[self.api makeDataClass:QX9_GCFriendListModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        QX9_GCFriendListModel_MY7 *listModel = (QX9_GCFriendListModel_MY7 *)response.data;
        self.reqModel.pos = listModel.nextPos;
        [self transformModelToItems:listModel.items];
        if (listModel.hasNext) {
            [self getNetData:YES];
        } else {
            [self orderItems];
            [self.tableView refreshSuccessWithHasNextPage:NO];
            [self.letterIndexView setSelectionIndex:0];
            [self.letterIndexView reload];
            //查询状态
            [self queryOnlineStatus];
        }
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        MWToast.show(response.msg);
        [self.tableView refreshFailure];
    }] getFriendListWithParam:[self.reqModel yy_modelToJSONObject]];
}


/// 数据转化为cellItem
- (NSArray *)transformModelToItems:(NSArray<QX9_GCFriendModel_MY7 *> *)models {
    NSMutableArray *items = [NSMutableArray array];
    [models enumerateObjectsUsingBlock:^(QX9_GCFriendModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        QX9_GCFriendInfoCellItem_MY7 *item = [QX9_GCFriendInfoCellItem_MY7 new];
        item.itemId = obj.user.userId;
        item.iconUrl = obj.user.avatar;
        item.name = obj.user.disPlayName;
        item.showRedName = [obj.user getRedNameRights];
        item.isMan = obj.user.gender == GCGenderTypeMale;
        item.age = [NSDate getAgeWithTimeStap:obj.user.birthDay];
        item.isFriend = NO;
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
        item.longPressHanlder = ^(id  _Nonnull cItem) {
            @strongify(self);
            @strongify(item);
            if (self.isSelectMode) {
                return;
            }
            [MWAlerter alertSheetTitle:@"更多" items:@[@"删除好友"] itemAction:^(MWAlerter *alerter, NSInteger index) {
                [MWAlerter alertTitle:@"删除好友" msg:@"确定要删除该好友吗" leftTitle:@"取消" leftAction:^(MWAlerter *alerter) {
                } rightTitle:@"确认" rightAction:^(MWAlerter *alerter) {
                    @weakify(self);
                    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
                        @strongify(self);
                        MWToast.showMsg(@"删除好友成功");
                        [self.superController friendDataInteractType:GCFriendInteractTypeCancelAttention model:obj];
                    }] makeFailureHandler:^(MWResponseModel *response) {
                        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
                    }] cancelAttentionUserWithUserId:item.itemId];

                } hideWhenTouchOutside:NO];
            }];
        };
        NSString *firstLetter = [item.name gc_getFirstLetter];
        if (firstLetter.length) {
            item.firstLetter = firstLetter;
            NSMutableArray *array = [self.letterGroupDict objectForKey:firstLetter];
            if (!array) {
                array = [NSMutableArray array];
            }
            [array addObject:item];
            [self.letterGroupDict setObject:array forKey:firstLetter];
            
            [items addObject:item];
        }
    }];
    return items;
}

/// 转换需要置顶的内容（客服、小秘书）
- (void)transformTopModelToItems {
    NSMutableArray *items = [NSMutableArray array];
    NSMutableArray *models = [NSMutableArray array];
    if (!MWCache.globalConfig || self.filterOfficialFriend) {
        return;
    }
    if (MWCache.globalConfig.helper) {
        [models addObject:MWCache.globalConfig.helper];
    }
    if (MWCache.globalConfig.secretary) {
        [models addObject:MWCache.globalConfig.secretary];
    }
    [models enumerateObjectsUsingBlock:^(GCUserModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        QX9_GCFriendInfoCellItem_MY7 *item = [QX9_GCFriendInfoCellItem_MY7 new];
        item.itemId = obj.userId;
        item.iconUrl = [obj.avatar gc_imageUrlWithQuality:20];
        item.name = obj.disPlayName;
        item.isMan = obj.gender == GCGenderTypeMale;
        item.age = [NSDate getAgeWithTimeStap:obj.birthDay];
        item.isFriend = NO;
        [item setupAudioItemWithUrl:obj.voiceSignature duration:obj.voiceLen];
        @weakify(self);
        item.didSelectHandler = ^(id  _Nonnull cItem) {
            @strongify(self);
            UIViewController *ctl = [GCIMModuleService getChatViewControllerWithConversationId:obj.userId type:GCConversationTypeChat];
            [self.navigationController pushViewController:ctl animated:YES];
        };
        [items addObject:item];
    }];
    self.topItems = items;
}
/// 排序
- (void)orderItems {
    [self.dataSource removeAllObjects];
    [self.titleArray removeAllObjects];
    for (int i = 'A'; i <= 'Z'; i++) {
        NSString *firstLetter = [NSString stringWithUTF8String:(const char *)&i];
        [self orderDataWithDict:self.letterGroupDict firstLetter:firstLetter];
    }
    [self orderDataWithDict:self.letterGroupDict firstLetter:@"#"];
    if (!self.filterOfficialFriend && self.topItems) {
        [self.dataSource insertObject:self.topItems atIndex:0];
        [self.titleArray insertObject:@" " atIndex:0];
    }
}

/// 对指定首字母数据内容进行处理
- (void)orderDataWithDict:(NSMutableDictionary *)dict firstLetter:(NSString *)firstLetter {
    if (firstLetter.length == 0) {
        return;
    }
    NSMutableArray *array = [dict objectForKey:firstLetter];
    if ([array count]) {
        [array sortUsingComparator:^NSComparisonResult(QX9_GCFriendInfoCellItem_MY7* obj1, QX9_GCFriendInfoCellItem_MY7* obj2) {
            NSString *word1 = obj1.name;
            NSString *word2 = obj2.name;
            return [word1 localizedCompare:word2];
        }];
        [self.titleArray addObject:firstLetter];
        [self.dataSource addObject:array];
    }
}

/// 查找并删除指定cellItem
- (void)findAndRemoveItemWithItemId:(int64_t)itemId firstLetter:(NSString *)firstLetter {
    __block QX9_GCFriendInfoCellItem_MY7 *item = nil;
    NSMutableArray *array = [self.letterGroupDict objectForKey:firstLetter];
    if (array) {
        [array enumerateObjectsUsingBlock:^(QX9_GCFriendInfoCellItem_MY7*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if (obj.itemId == itemId) {
                item = obj;
                *stop = YES;
            }
        }];
        if (item) {
            [array removeObject:item];
            if (array.count == 0) {
                [self.titleArray removeObject:firstLetter];
                [self.dataSource removeObject:array];
            }
            [self.tableView reloadData];
            [self.letterIndexView reload];
        }
    }
}

/// 插入新数据
- (void)insertItemWithModel:(QX9_GCFriendModel_MY7 *)model {
    [self transformModelToItems:@[model]];
    [self orderItems];
    [self.tableView reloadData];
    [self.letterIndexView reload];
    
    //查询一次状态
    [self queryOnlineStatus];
}

#pragma mark - GCFriendDataInteractPotocol

- (void)friendDataInteractType:(GCFriendInteractType)type model:(id)model {
    if (![model isKindOfClass:QX9_GCFriendModel_MY7.class] || !self.isViewLoaded) {
        return;
    }
    QX9_GCFriendModel_MY7 *friendModel = (QX9_GCFriendModel_MY7 *)model;
    if (type == GCFriendInteractTypeRemoveFans || type == GCFriendInteractTypeCancelAttention) {
        NSString *firstLetter = [friendModel.user.disPlayName gc_getFirstLetter];
        [self findAndRemoveItemWithItemId:friendModel.user.userId firstLetter:firstLetter];
    } else if (type == GCFriendInteractTypeAttention) {
        friendModel.isFriend = YES;
        [self insertItemWithModel:friendModel];
        [self.tableView reloadData];
        [self.letterIndexView reload];
    }
}

- (void)reloadAllData {
    if (!self.isViewLoaded) {
        return;
    }
    [self getNetData:NO];
}

#pragma mark - UITableViewDataSource  && UITableViewDelegate

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.titleArray.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    NSArray *items = [self.dataSource objectAtIndex:section];
    return items.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.dataSource.count <= indexPath.section) {
        return UITableViewCell.new;
    }
    NSArray *items = [self.dataSource objectAtIndex:indexPath.section];
    QX9_GCFriendInfoCellItem_MY7 *item = [items objectAtIndex:indexPath.row];
    QX9_GCFriendInfoCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCFriendInfoCell_MY7.class) forIndexPath:indexPath];
    [cell reloadCellWithItem:item];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 68;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    QX9_GCFriendInfoSectionHeader_MY7 *header = [tableView dequeueReusableHeaderFooterViewWithIdentifier:NSStringFromClass(QX9_GCFriendInfoSectionHeader_MY7.class)];
    NSString *title = self.titleArray.count > section ? [self.titleArray objectAtIndex:section] : @"";
    [header reloadHeaderWithTitle:title];
    return header;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 16.f;
}

- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section {
    [self.letterIndexView tableView:tableView willDisplayHeaderView:view forSection:section];
    QX9_GCFriendInfoSectionHeader_MY7 *header = (QX9_GCFriendInfoSectionHeader_MY7 *)view;
    header.backgroundView.backgroundColor = UIColor.clearColor;
    header.backgroundColor = UIColor.clearColor;
}

- (void)tableView:(UITableView *)tableView didEndDisplayingHeaderView:(UIView *)view forSection:(NSInteger)section {
    [self.letterIndexView tableView:tableView didEndDisplayingHeaderView:view forSection:section];
}

- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath {
    cell.backgroundColor = UIColor.clearColor;
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    [self.letterIndexView scrollViewDidScroll:scrollView];
}

#pragma mark - GCLetterIndexViewDataSource && GCLetterIndexViewDelegate

- (NSArray<NSString *> *)sectionIndexTitles {
    NSMutableArray *resultArray = [NSMutableArray arrayWithArray:self.titleArray];
    return resultArray;
}

//当前选中组
- (void)selectedSectionIndexTitle:(NSString *)title atIndex:(NSInteger)index {
    [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:index] atScrollPosition:UITableViewScrollPositionTop animated:NO];
}

//将指示器视图添加到当前视图上
- (void)addIndicatorView:(UIView *)view {
    [self.view addSubview:view];
}

#pragma mark - Getter

- (NSMutableArray *)dataSource {
    if (!_dataSource) {
        _dataSource = [NSMutableArray array];
    }
    return _dataSource;
}

- (QX9_GCLetterIndexView_MY7 *)letterIndexView {
    if (!_letterIndexView) {
        _letterIndexView = [[QX9_GCLetterIndexView_MY7 alloc] initWithFrame:CGRectMake(0, 0, 30, Screen_H - NaviBar_H * 2 - TabBar_H)];
        _letterIndexView.dataSource = self;
        _letterIndexView.delegate = self;
        _letterIndexView.vibrationOn = YES;
        _letterIndexView.searchOn = NO;
        _letterIndexView.titleColor = GCColor_Text3;
        _letterIndexView.titleFontSize = 10;
    }
    return _letterIndexView;
}

- (NSMutableArray *)titleArray {
    if (!_titleArray) {
        _titleArray = [NSMutableArray array];
    }
    return _titleArray;
}

- (NSMutableDictionary *)letterGroupDict {
    if (!_letterGroupDict) {
        _letterGroupDict = [NSMutableDictionary dictionary];
    }
    return _letterGroupDict;
}

#pragma mark - 在线状态展示

- (void)assembleAllFriendData:(void(^)(NSMutableArray *array))completion
{
    MWToast *toast = MWToast.showHud();
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        NSMutableArray *allFriend = [NSMutableArray array];
        for (NSInteger i = 0; i<self.dataSource.count; i++) {
            NSArray *items = self.dataSource[i];
            if(![items isKindOfClass:[NSArray class]]){
                continue;
            }
            //WeakSelf(self)
            [items enumerateObjectsUsingBlock:^(QX9_GCFriendInfoCellItem_MY7*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                //StrongSelf(self)
                if(obj.itemId > 0){
                    [allFriend addObject:obj];
                }
            }];
            
            dispatch_async(dispatch_get_main_queue(), ^{
                [toast hide];
                completion(allFriend);
            });
          
        }
    });
}


- (void)queryAllUserOnline:(NSMutableArray *)allFriend
{
    // 每次只能查询20条数据
    __block  NSMutableDictionary *users =  [NSMutableDictionary dictionary];
    [allFriend enumerateObjectsUsingBlock:^(QX9_GCFriendInfoCellItem_MY7*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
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
        [self pageQueryUserOnlineStatus:indexIds all:allFriend];
    }

}

- (void)queryOnlineStatus
{
   WeakSelf(self)
    [self assembleAllFriendData:^(NSMutableArray *array) {
        StrongSelf(self)
        [weakself queryAllUserOnline:array];
    }];
}


- (void)pageQueryUserOnlineStatus:(NSArray *)item all:(NSMutableArray *)allFriend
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
        [allFriend enumerateObjectsUsingBlock:^(QX9_GCFriendInfoCellItem_MY7*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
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



@end
