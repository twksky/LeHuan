//
//  GCConversationListViewController.m
//  GCIM
//
//  Created by HuanZheng on 2022/2/24.
//

#import "QX9_GCConversationListViewController_MY7.h"
#import <MWPageState/MWPageState.h>
#import "QX9_GCFriendInfoCell_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
#import <GCPublic/GCApi+IM.h>
#import <YYModel/YYModel.h>
#import <GCPublic/NSDate+Extension.h>
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import <GCPublic/GCDatabase.h>
#import <GCPublic/GCGlobalConfigModel.h>
#import "GCApplicationProxy.h"

@interface QX9_GCConversationListViewController_MY7 ()
//展示数据源
@property (nonatomic, strong) NSMutableArray *dataSource;
@end

@implementation QX9_GCConversationListViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    [self setupViews];
    [self bindData];
}

/// subview 初始化
- (void)setupViews {
    self.view.backgroundColor = UIColor.whiteColor;
    self.tableView.makePageState(MWPageStateEmptyData).font(GCFont_Regular(14)).titleColor(GCColor_Text4).title(@"没有最近聊天的好友哦~").image([GCIMModuleService imageNamed:@"friend_empty"]).offset(CGPointMake(0, -100));
    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.allowsSelection = NO;
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 130)];
    [self.tableView registerClass:[QX9_GCFriendInfoCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCFriendInfoCell_MY7.class)];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(5);
        make.left.right.bottom.mas_equalTo(0);
    }];
}

//数据相关初始化
- (void)bindData {
    [self getData];
}

- (void)getData {
    @weakify(self);
    Global_F_alreadyTopNum = 0;
    [GCDatabase getAllConversations:^(MWResponseModel *response) {
        @strongify(self);
        NSArray *items = [self itemsFromModels:response.data];
        for (GCConversation *conversation in response.data) {
            if (conversation.isTop>0) {
                Global_F_alreadyTopNum ++;
            }
        }
        [self.dataSource addObjectsFromArray:items];
        [self.tableView refreshSuccessWithHasNextPage:NO];
    }];
}

/// 数据转化为cellItem
- (NSArray *)itemsFromModels:(NSArray<GCConversation *> *)models {
    NSMutableArray *items = [NSMutableArray array];
    __block QX9_GCFriendInfoCellItem_MY7 *familyItem = nil;
    [models enumerateObjectsUsingBlock:^(GCConversation * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.conversationId == MWCache.globalConfig.helper.userId ||
            obj.conversationId == MWCache.globalConfig.secretary.userId) {
            return;
        }
        if (MWCache.globalConfig.hideFamily && obj.type == GCConversationTypeGroupChat) {
            return;
        }
        if (self.onlySingle && obj.type != GCConversationTypeChat) {
            return;
        }
        QX9_GCFriendInfoCellItem_MY7 *item = [QX9_GCFriendInfoCellItem_MY7 new];
        if (obj.type == GCConversationTypeChat) {
            item.itemId = obj.user.userId;
            item.iconUrl = [obj.user.avatar gc_imageUrlWithQuality:20];
            item.name = obj.user.disPlayName;
            item.showRedName = [obj.user getRedNameRights];
            item.isMan = obj.user.gender == GCGenderTypeMale;
            item.age = [NSDate getAgeWithTimeStap:obj.user.birthDay];
            item.isFriend = obj.user.isFriend;
            [item setupAudioItemWithUrl:obj.user.voiceSignature duration:obj.user.voiceLen];
        } else if (obj.type == GCConversationTypeGroupChat) {
            item.itemId = obj.family.familyId;
            item.iconUrl = [obj.family.avatar gc_imageUrlWithQuality:20];
            item.name = obj.family.name;
            item.hideSexAgeView = YES;
            item.isMyFamily = YES;
        }
        @weakify(self);
        item.didSelectHandler = ^(id  _Nonnull cItem) {
            @strongify(self);
            [MWAudioPlayer stop];
            id selectModel = obj.user;
            BOOL isGroupChat = NO;
            if (obj.type == GCConversationTypeGroupChat) {
                selectModel = obj.family;
                isGroupChat = YES;
            }
            !self.didSelectedHandler ?: self.didSelectedHandler(selectModel, isGroupChat);
        };
        if (self.topFamily && obj.type == GCConversationTypeGroupChat) {
            familyItem = item;
            return;
        }
        [items addObject:item];
    }];
    if (self.topFamily && familyItem) {
        [items insertObject:familyItem atIndex:0];
    }
    return items;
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

#pragma mark -Getter

- (NSMutableArray *)dataSource {
    if (!_dataSource) {
        _dataSource = [NSMutableArray array];
    }
    return _dataSource;
}


@end
