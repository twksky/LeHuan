//
//  GCAudioRoomRankDetailViewController.m
//  GCRoom
//
//  Created by HuanZheng on 2022/4/6.
//

#import "QX9_GCAudioRoomRankDetailViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <YYCategories/YYCategoriesMacro.h>
#import "QX9_GCAudioRommOnlineTableViewCell_MY7.h"
#import "QX9_GCAudioRoomRankTableViewCell_MY7.h"
#import "QX9_GCAudioRoomRankBottomView_MY7.h"
#import "MWCache+MemoryAndDisk.h"
#import "QX9_GCAudioRoomRankModel_MY7.h"
#import "TCYGCApi+Room.h"
#import "TCYGCGlobalConfigModel.h"

@interface QX9_GCAudioRoomRankDetailViewController_MY7 ()
//展示数据源
@property (nonatomic, strong) NSMutableArray *dataSource;
//底部个人信息栏
@property (nonatomic, strong) QX9_GCAudioRoomRankBottomView_MY7 *bottomView;
//数据请求model
@property (nonatomic, strong) QX9_GCReqAuidoRoomRankModel_MY7 *reqModel;
@end

@implementation QX9_GCAudioRoomRankDetailViewController_MY7

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (self.parentViewController) {
        self.hidesNavigationBar = YES;
    }
}

/// subview 初始化
- (void)setupViews {
    self.view.backgroundColor = UIColor.clearColor;
    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.allowsSelection = NO;
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.bounces = NO;
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 70+SafeArea_H)];
    [self.tableView registerClass:[QX9_GCAudioRommOnlineTableViewCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCAudioRommOnlineTableViewCell_MY7.class)];
    [self.tableView registerClass:[QX9_GCAudioRoomRankTableViewCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCAudioRoomRankTableViewCell_MY7.class)];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(0);
        make.left.right.bottom.mas_equalTo(0);
    }];
    if (self.rankType != GCAudioRoomRankTypeOnline) {
        [self.view addSubview:self.bottomView];
        [self.bottomView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.mas_equalTo(0);
            make.height.mas_equalTo(60+SafeArea_H);
            make.bottom.mas_equalTo(-10);
        }];
    }
}

//数据相关初始化
- (void)bindData {
    if (self.rankType == GCAudioRoomRankTypeSend) {
        self.reqModel.type = GCReqAudioRoomRankTypeSend;
    } else if (self.rankType == GCAudioRoomRankTypeRecieve) {
        self.reqModel.type = GCReqAudioRoomRankTypeRecieve;
    } else if (self.rankType == GCAudioRoomRankTypeOnline) {
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didMememberKickOut:) name:GCNotification_DidKickOutAudioRoomMember object:nil];
    }
    [self getNetData:NO];
}

/// 获取数据
- (void)getNetData:(BOOL)isLoadMore {
    if (!isLoadMore) {
        self.tableView.mj_footer = nil;
        self.reqModel.pos = 0;
        self.tableView.nextPosition = 0;
    }
    if (self.rankType == GCAudioRoomRankTypeSend || self.rankType == GCAudioRoomRankTypeRecieve) {
        @weakify(self);
        [[[[self.api makeDataClass:GCAudioRoomRankListModel.class] makeSuccessHandler:^(MWResponseModel *response) {
            @strongify(self);
            GCAudioRoomRankListModel *model = (GCAudioRoomRankListModel *)response.data;
            self.reqModel.pos = model.nextPos;
            if (!isLoadMore) {
                [self.dataSource removeAllObjects];
                if (model.hasNext) {
                    [self addRreshFooter];
                }
            }
            NSArray *items = [self itemsFromModels:model.rankList];
            [self.dataSource addObjectsFromArray:items];
            [self.tableView refreshSuccessWithHasNextPage:model.hasNext];
            [self.tableView setPageStateWithResponseCode:response.code hasData:self.dataSource.count userInfo:nil];
            [self refreshMineInfo:model.mine inRank:model.inRank];
        }] makeFailureHandler:^(MWResponseModel *response) {
            @strongify(self);
            [self.tableView  setPageStateWithResponseCode:response.code hasData:isLoadMore userInfo:nil];
        }] getRoomMemberRankList:[self.reqModel yy_modelToJSONObject] mode:self.roomMode];
    } else {
        @weakify(self);
        [[[[self.api makeDataClass:GCAudioRoomOnlineListModel.class] makeSuccessHandler:^(MWResponseModel *response) {
            @strongify(self);
            GCAudioRoomOnlineListModel *model = (GCAudioRoomOnlineListModel *)response.data;
            if (!isLoadMore) {
                [self.dataSource removeAllObjects];
            }
            NSArray *items = [self itemsFromModels:model.users];
            [self.dataSource addObjectsFromArray:items];
            [self.tableView refreshSuccessWithHasNextPage:NO];
            [self.tableView setPageStateWithResponseCode:response.code hasData:self.dataSource.count userInfo:nil];
        }] makeFailureHandler:^(MWResponseModel *response) {
            @strongify(self);
            [self.tableView  setPageStateWithResponseCode:response.code hasData:isLoadMore userInfo:nil];
        }] getRoomMemberList:self.roomId mode:self.roomMode];
    }
}

// 添加footer
- (void)addRreshFooter {
    @weakify(self);
    [self.tableView attachRefreshFooterBlock:^{
        @strongify(self);
        [self getNetData:YES];
    }];
}

/// 数据转换
/// @param models 接口返回数据
- (NSArray *)itemsFromModels:(NSArray *)models {
    NSMutableArray *items = [NSMutableArray array];
    if (self.rankType == GCAudioRoomRankTypeSend || self.rankType == GCAudioRoomRankTypeRecieve) {
        [models enumerateObjectsUsingBlock:^(QX9_GCAudioRoomRankModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            QX9_GCAudioRoomRankTableViewCellItem_MY7 *item = [QX9_GCAudioRoomRankTableViewCellItem_MY7 new];
            item.avatarUrl = [obj.avatar gc_imageUrlWithQuality:20];
            item.nickName = obj.nickname;
            item.userId = obj.userId;
            item.rank = obj.rank;
            [item setupValue:obj.coin/100];
            item.isMan = obj.gender == GCGenderTypeMale;
            GCNobleModel *noble = [MWCache.globalConfig.nobleCfg getNobleWtihId:obj.nobleId];
            item.nobleIconUrl = noble.icon;
            item.age = @(obj.age).stringValue;
            item.level = @(obj.gender == GCGenderTypeMale ? obj.wealthLevel : obj.charmLevel).stringValue;
            @weakify(self);
            item.didSelectHandler = ^(int64_t userId) {
                @strongify(self);
                !self.didSelectHandler ?: self.didSelectHandler(userId);
            };
            [items addObject:item];
        }];
    } else {
        [models enumerateObjectsUsingBlock:^(GCUserModel*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            QX9_GCAudioRoomOnlineTableViewCellItem_MY7 *item = [QX9_GCAudioRoomOnlineTableViewCellItem_MY7 new];
            item.avatarUrl = [obj.avatar gc_imageUrlWithQuality:20];
            item.nickName = obj.disPlayName;
            item.userId = obj.userId;
            item.isMan = obj.gender == GCGenderTypeMale;
            item.nobleIconUrl = obj.noble.icon;
            item.age = [NSDate getAgeWithTimeStap:obj.birthDay];
            item.level = @(obj.gender == GCGenderTypeMale ? obj.wealth.level : obj.charm.level).stringValue;
            @weakify(self);
            item.didSelectHandler = ^(int64_t userId) {
                @strongify(self);
                !self.didSelectHandler ?: self.didSelectHandler(userId);
            };
            [items addObject:item];
        }];
    }
    return items;
}

/// 刷新个人信息
/// @param mineRankInfo 个人排行信息
- (void)refreshMineInfo:(QX9_GCAudioRoomRankModel_MY7 *)mineRankInfo inRank:(BOOL)inRank {
    [self.bottomView refreshWithRank:inRank ? mineRankInfo.rank : 0 coin:mineRankInfo.coin/100];
}

/// 踢出成员
- (void)didMememberKickOut:(NSNotification *)noti {
    if (self.rankType != GCAudioRoomRankTypeOnline) {
        return;
    }
    NSDictionary *info = noti.object;
    int64_t roomId = [[info objectForKey:@"roomId"] longLongValue];
    GCRoomMode mode = [[info objectForKey:@"roomMode"] longValue];
    int64_t userId = [[info objectForKey:@"memberId"] longLongValue];
    if (roomId != self.roomId || mode != self.roomMode) {
        return;
    }
    QX9_GCAudioRoomOnlineTableViewCellItem_MY7 *targetItem = nil;
    for (QX9_GCAudioRoomOnlineTableViewCellItem_MY7 *item in self.dataSource) {
        if (item.userId == userId) {
            targetItem = item;
            break;
        }
    }
    if (targetItem) {
        [self.dataSource removeObject:targetItem];
        [self.tableView reloadData];
    }
}

#pragma mark - MWPageStateDelegate
/// 配置状态样式
- (void)pageStateMaker:(MWPageStateMaker *)make willSetPageState:(MWPageState)state {
    switch (state) {
        case MWPageStateFailed:
        case MWPageStateNetworkUnreachable:
        case MWPageStateServiceUnreachable:
            make.backgroundColor(UIColor.clearColor).btnTitle(nil);
        break;
        case MWPageStateEmptyData:
            make.font(GCFont_Regular(14)).titleColor(GCColor_Text4).offset(CGPointMake(0, -30)).title(@"还没人上榜哦\n快来霸占榜单上的NO.1吧~").image([GCRoomModuleService imageNamed:@"room_rank_icon_empty"]).backgroundColor(UIColor.clearColor);
            break;
            
        default:
            break;
    }
}

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.dataSource.count) {
        return UITableViewCell.new;
    }
    if (self.rankType == GCAudioRoomRankTypeSend || self.rankType == GCAudioRoomRankTypeRecieve) {
        QX9_GCAudioRoomRankTableViewCellItem_MY7 *item = [self.dataSource objectAtIndex:indexPath.row];
        item.rank = indexPath.row + 1;
        QX9_GCAudioRoomRankTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCAudioRoomRankTableViewCell_MY7.class) forIndexPath:indexPath];
        [cell reloadCellWithItem:item];
        return cell;
    } else {
        QX9_GCAudioRoomOnlineTableViewCellItem_MY7 *item = [self.dataSource objectAtIndex:indexPath.row];
        QX9_GCAudioRommOnlineTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCAudioRommOnlineTableViewCell_MY7.class) forIndexPath:indexPath];
        [cell reloadCellWithItem:item];
        return cell;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 44;
}

- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath {
    cell.backgroundColor = UIColor.clearColor;
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    if (scrollView.contentOffset.y > 5) {
        self.tableView.bounces = YES;
    } else {
        self.tableView.bounces = NO;
    }
}

#pragma mark -Getter

- (NSMutableArray *)dataSource {
    if (!_dataSource) {
        _dataSource = [NSMutableArray array];
    }
    return _dataSource;
}

- (QX9_GCAudioRoomRankBottomView_MY7 *)bottomView {
    if (!_bottomView) {
        _bottomView = [[QX9_GCAudioRoomRankBottomView_MY7 alloc] init];
        GCUserModel *user = MWCache.user;
        QX9_GCAudioRoomRankTableViewCellItem_MY7 *viewModel = [[QX9_GCAudioRoomRankTableViewCellItem_MY7 alloc] init];
        viewModel.avatarUrl = [user.avatar gc_imageUrlWithQuality:20];
        viewModel.nickName = user.nickname;
        viewModel.userId = user.userId;
        viewModel.isMan = user.gender == GCGenderTypeMale;
        viewModel.nobleIconUrl = user.noble.icon;
        viewModel.age = [NSDate getAgeWithTimeStap:user.birthDay];
        viewModel.level =  @(user.gender == GCGenderTypeMale ? user.wealth.level : user.charm.level).stringValue;
        @weakify(self);
        viewModel.didSelectHandler = ^(int64_t userId) {
            @strongify(self);
            !self.didSelectHandler ?: self.didSelectHandler(userId);
        };
        [_bottomView refreshWtihViewModel:viewModel];
    }
    return _bottomView;
}

- (QX9_GCReqAuidoRoomRankModel_MY7 *)reqModel {
    if (!_reqModel) {
        _reqModel = QX9_GCReqAuidoRoomRankModel_MY7.new;
        _reqModel.roomId = self.roomId;
    }
    return _reqModel;
}

@end
