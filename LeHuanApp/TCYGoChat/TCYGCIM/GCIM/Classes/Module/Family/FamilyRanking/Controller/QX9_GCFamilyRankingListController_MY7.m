//
//  GCFamilyRankingListController.m
//  Pods
//
//  Created by HuanZheng on 2022/3/3.
//

#import "QX9_GCFamilyRankingListController_MY7.h"
#import "QX9_GCFamilyRankingAffectionateCell_MY7.h"
#import "QX9_GCFamilyRankingPersonalCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <YYCategories/YYCategoriesMacro.h>
#import <GCPublic/GCApi+IM.h>
#import "QX9_GCFamilyRankListModel_MY7.h"

@interface QX9_GCFamilyRankingListController_MY7 ()
//展示数据源
@property (nonatomic, strong) NSMutableArray *dataSource;
//请求参数
@property (nonatomic, strong) QX9_GCReqFamilyRankListModel_MY7 *reqModel;
@end

@implementation QX9_GCFamilyRankingListController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    [self setupViews];
    [self bindData];
}

/// subview 初始化
- (void)setupViews {
    self.view.backgroundColor = UIColor.clearColor;
    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.makePageState(MWPageStateEmptyData).font(GCFont_Regular(14)).titleColor(GCColor_Text4).title(@"还没人上榜哦\n快来霸占榜单上的NO.1吧~").image([GCIMModuleService imageNamed:@"family_ranking_icon_empty"]).backgroundColor(UIColor.clearColor);
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.allowsSelection = YES;
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.bounces = NO;
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 70)];
    [self.tableView registerClass:[QX9_GCFamilyRankingPersonalCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCFamilyRankingPersonalCell_MY7.class)];
    [self.tableView registerClass:[QX9_GCFamilyRankingAffectionateCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCFamilyRankingAffectionateCell_MY7.class)];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(0);
        make.left.right.bottom.mas_equalTo(0);
    }];
}

//数据相关初始化
- (void)bindData {
    self.reqModel.familyId = self.familyId;
    if (self.rankType == GCFamilyRankingTypeCharm) {
        self.reqModel.rt = GCFamilyRankListTypeCharm;
    } else if (self.rankType == GCFamilyRankingTypeWealth) {
        self.reqModel.rt = GCFamilyRankListTypeWealth;
    }
    [self getNetData:NO];
}

/// 获取数据
- (void)getNetData:(BOOL)isLoadMore {
    if (!isLoadMore) {
        self.tableView.mj_footer = nil;
        self.reqModel.pos = 0;
    }
    @weakify(self);
    [[[[self.api makeDataClass:QX9_GCFamilyRankListModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        QX9_GCFamilyRankListModel_MY7 *model = (QX9_GCFamilyRankListModel_MY7 *)response.data;
        self.reqModel.pos = model.nextPos;
        if (!isLoadMore) {
            [self.dataSource removeAllObjects];
            if (model.hasNext) {
                [self addRreshFooter];
            }
        }
        NSArray *items = [self itemsFromModels:model.items];
        [self.dataSource addObjectsFromArray:items];
        [self.tableView refreshSuccessWithHasNextPage:model.hasNext];
        [self.tableView setPageStateWithResponseCode:response.code hasData:self.dataSource.count userInfo:nil];
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        [self.tableView  setPageStateWithResponseCode:response.code hasData:isLoadMore userInfo:nil];
    }] getFamilyRankListWithParam:[self.reqModel yy_modelToJSONObject]];
}

// 添加footer
- (void)addRreshFooter {
    @weakify(self);
    [self.tableView attachRefreshFooterBlock:^{
        @strongify(self);
        [self getNetData:YES];
    }];
}

- (NSArray *)itemsFromModels:(NSArray<QX9_GCFamilyRankModel_MY7 *> *)models {
    NSMutableArray *items = [NSMutableArray array];
    if (self.rankType == GCFamilyRankingTypeCharm || self.rankType == GCFamilyRankingTypeWealth) {
        [models enumerateObjectsUsingBlock:^(QX9_GCFamilyRankModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            QX9_GCFamilyRankingPersonalCellItem_MY7 *item = [QX9_GCFamilyRankingPersonalCellItem_MY7 new];
            item.userId = obj.user.userId;
            item.avatarUrl = [obj.user.avatar gc_imageUrlWithQuality:20];
            item.nickName = obj.user.nickname;
            item.isMan = obj.user.gender == GCGenderTypeMale;
            item.age = [NSDate getAgeWithTimeStap:obj.user.birthDay];
            item.nobleIconUrl = obj.user.noble.icon;
            item.value = @(obj.indicators/100).stringValue;
            item.isCharmType = self.rankType == GCFamilyRankingTypeCharm;
            item.level = self.rankType == GCFamilyRankingTypeCharm ? @(obj.user.charm.level).stringValue : @(obj.user.wealth.level).stringValue;
            [items addObject:item];
        }];
    } else {
        for (int i = 1; i < 20; i++) {
            QX9_GCFamilyRankingAffectionateCellItem_MY7 *item = [QX9_GCFamilyRankingAffectionateCellItem_MY7 new];
            item.rank = i;
            item.avatarUrl = @"";
            item.avatarUrl2 = @"";
            item.nickName = @"y哟想得开";
            item.nickName2 = @"我饿打开";
            item.value = @"645455";
            item.userId = 0;
            [items addObject:item];
        }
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
    if (self.rankType == GCFamilyRankingTypeCharm || self.rankType == GCFamilyRankingTypeWealth) {
        QX9_GCFamilyRankingPersonalCellItem_MY7 *item = [self.dataSource objectAtIndex:indexPath.row];
        item.rank = indexPath.row + 1;
        QX9_GCFamilyRankingPersonalCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCFamilyRankingPersonalCell_MY7.class) forIndexPath:indexPath];
        [cell reloadCellWithItem:item];
        return cell;
    } else {
        QX9_GCFamilyRankingAffectionateCellItem_MY7 *item = [self.dataSource objectAtIndex:indexPath.row];
        item.rank = indexPath.row + 1;
        QX9_GCFamilyRankingAffectionateCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCFamilyRankingAffectionateCell_MY7.class) forIndexPath:indexPath];
        [cell reloadCellWithItem:item];
        return cell;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 60;
}

- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath {
    cell.backgroundColor = UIColor.clearColor;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [tableView deselectRowAtIndexPath:indexPath animated:YES];
    });
    if (indexPath.row >= self.dataSource.count) {
        return;
    }
    if (self.rankType == GCFamilyRankingTypeCharm || self.rankType == GCFamilyRankingTypeWealth) {
        QX9_GCFamilyRankingPersonalCellItem_MY7 *item = [self.dataSource objectAtIndex:indexPath.row];
        UIViewController *ctl = [GCMineModuleService getUserInfoViewController:item.userId withFromType:GCUserDetailFromTypeNone];
        !self.jump2ViewControllerHandler ?: self.jump2ViewControllerHandler(ctl);
    } else if (self.rankType == GCFamilyRankingTypeLove) {
        QX9_GCFamilyRankingAffectionateCellItem_MY7 *item = [self.dataSource objectAtIndex:indexPath.row];
        UIViewController *ctl = [GCMineModuleService getUserInfoViewController:item.userId withFromType:GCUserDetailFromTypeNone];
        !self.jump2ViewControllerHandler ?: self.jump2ViewControllerHandler(ctl);
    }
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

- (QX9_GCReqFamilyRankListModel_MY7 *)reqModel {
    if (!_reqModel) {
        _reqModel = [QX9_GCReqFamilyRankListModel_MY7 new];
        _reqModel.size = 20;
    }
    return _reqModel;
}

@end
