//
//  GCRoomOnMicRequestListViewController.m
//  GCRoom
//
//  Created by 桓征 on 2022/6/21.
//

#import "QX9_GCRoomOnMicRequestListViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCRoomOnMicRequestTableViewCell_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "QX9_GCRoomOnMicRequestListModel_MY7.h"
#import "TCYGCApi+Room.h"
#import "MWCache+MemoryAndDisk.h"
#import "GCSocketClient.h"

@interface QX9_GCRoomOnMicRequestListViewController_MY7 ()
//标题
@property (nonatomic, strong) UILabel *titleLabel;
//展示数据源
@property (nonatomic, strong) NSMutableArray *dataSource;
@end

@implementation QX9_GCRoomOnMicRequestListViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

/// subview 初始化
- (void)setupViews {
    self.view.backgroundColor = UIColor.whiteColor;
    [self.view addSubview:self.titleLabel];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(14);
        make.height.mas_equalTo(22);
        make.right.mas_equalTo(-16);
    }];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.allowsSelection = NO;
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.bounces = NO;
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 20+SafeArea_H)];
    [self.tableView registerClass:[QX9_GCRoomOnMicRequestTableViewCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCRoomOnMicRequestTableViewCell_MY7.class)];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(50);
        make.left.right.bottom.mas_equalTo(0);
    }];
    self.tableView.makePageState(MWPageStateEmptyData).font(GCFont_Regular(14)).offset(CGPointMake(0, -60)).titleColor(GCColor_Text5).title(@"暂无申请上麦用户").image([GCRoomModuleService imageNamed:@"room_list_empty"]).backgroundColor(UIColor.clearColor);
}

//数据相关初始化
- (void)bindData {
    [self getNetData:NO];
}

/// 获取数据
- (void)getNetData:(BOOL)isLoadMore {
    if (!isLoadMore) {
        self.tableView.mj_footer = nil;
        self.tableView.nextPosition = 0;
    }
    @weakify(self);
    [[[[self.api makeDataClass:QX9_GCRoomOnMicRequestListModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        QX9_GCRoomOnMicRequestListModel_MY7 *model = (QX9_GCRoomOnMicRequestListModel_MY7 *)response.data;
        if (!isLoadMore) {
            [self.dataSource removeAllObjects];
            if (model.hasNext) {
                [self addRreshFooter];
            }
        }
        NSArray *userList = [model.items valueForKey:@"user"];
        !self.getRefreshDataSuccessHandler ?: self.getRefreshDataSuccessHandler(userList);
        NSArray *items = [self itemsFromModels:model.items];
        [self.dataSource addObjectsFromArray:items];
        [self.tableView refreshSuccessWithNextPosition:model.nextPos];
        [self.tableView setPageStateWithResponseCode:response.code hasData:self.dataSource.count userInfo:nil];
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        [self.tableView  setPageStateWithResponseCode:response.code hasData:isLoadMore userInfo:nil];
    }] getOnMicApplyList:self.roomId pos:self.tableView.nextPosition size:5000];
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
- (NSArray *)itemsFromModels:(NSArray<QX9_GCRoomOnMicRequestUserModel_MY7 *> *)models {
    NSMutableArray *items = [NSMutableArray array];
    int64_t myUserId = MWCache.user.userId;
    [models enumerateObjectsUsingBlock:^(QX9_GCRoomOnMicRequestUserModel_MY7*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        QX9_GCRoomOnMicRequestTableViewCellItem_MY7 *item = [QX9_GCRoomOnMicRequestTableViewCellItem_MY7 new];
        item.avatarUrl = [obj.user.avatar gc_imageUrlWithQuality:20];
        item.nickName = obj.user.disPlayName;
        item.userId = obj.user.userId;
        item.isMan = obj.user.gender == GCGenderTypeMale;
        item.nobleIconUrl = obj.user.noble.icon;
        item.age = [NSDate getAgeWithTimeStap:obj.user.birthDay];
        if (self.isAdminMode) {
            item.mode = GCRoomOnMicRequestTableViewCellModeAdmin;
        } else {
            item.mode = GCRoomOnMicRequestTableViewCellModeNormal;
            item.showCancelBtn = myUserId == obj.user.userId;
        }
        item.level = @(obj.user.gender == GCGenderTypeMale ? obj.user.wealth.level : obj.user.charm.level).stringValue;
        @weakify(self);
        item.avatarClickHandler = ^(QX9_GCRoomOnMicRequestTableViewCellItem_MY7 *item) {
            @strongify(self);
            !self.jump2UserDetailHandler ?: self.jump2UserDetailHandler(item.userId);
        };
        item.cancelClickHandler = ^(QX9_GCRoomOnMicRequestTableViewCellItem_MY7 *item) {
            @strongify(self);
            [self dealApplyUser:GCRoomOnMicApplyOpCancel item:item];
        };
        item.acceptClickHandler = ^(QX9_GCRoomOnMicRequestTableViewCellItem_MY7 *item) {
            @strongify(self);
            [self dealApplyUser:GCRoomOnMicApplyOpAgree item:item];
        };
        item.refuseClickHandler = ^(QX9_GCRoomOnMicRequestTableViewCellItem_MY7 *item) {
            @strongify(self);
            [self dealApplyUser:GCRoomOnMicApplyOpReject item:item];
        };
        [items addObject:item];
    }];
    return items;
}

/// 处理申请
- (void)dealApplyUser:(GCRoomOnMicApplyOp)op item:(QX9_GCRoomOnMicRequestTableViewCellItem_MY7 *)item {
    @weakify(self);
    void(^deleteBlock)(void) = ^{
        @strongify(self);
        [self.dataSource removeObject:item];
        [self.tableView reloadData];
        !self.processApplyCompleteHandler ?: self.processApplyCompleteHandler(item.userId);
        if (self.dataSource.count == 0) {
            [self.tableView reloadPageState:MWPageStateEmptyData];
        }
    };
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        deleteBlock();
    }] makeFailureHandler:^(MWResponseModel *response) {
        MWToast.show(response.msg);
        if (response.code == 600) {
            deleteBlock();
        }
    }] dealOnMicApply:self.roomId userId:item.userId op:op];
}

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.dataSource.count) {
        return UITableViewCell.new;
    }
    QX9_GCRoomOnMicRequestTableViewCellItem_MY7 *item = [self.dataSource objectAtIndex:indexPath.row];
    QX9_GCRoomOnMicRequestTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCRoomOnMicRequestTableViewCell_MY7.class) forIndexPath:indexPath];
    [cell reloadCellWithItem:item];
    return cell;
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

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = GCFont_Regular(11);
        _titleLabel.textColor = GCColor_Text4;
        _titleLabel.textAlignment = NSTextAlignmentLeft;
        _titleLabel.text = @"申请上麦列表";
    }
    return _titleLabel;
}

@end
