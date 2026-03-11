//
//  GCMomentDetailViewController.m
//  GCMoment
//
//  Created by 桓征 on 2022/1/12.
//

#import "QX9_GCMomentDetailViewController_MY7.h"
#import "UIViewController+MWNavigation.h"
#import "QX9_GCMomentDetailListContainer_MY7.h"
#import "YYCategoriesMacro.h"
#import "GCPublic.h"
#import "QX9_GCMomentPhotosCell_MY7.h"
#import "QX9_GCMomentSignatureCell_MY7.h"
#import "QX9_GCMomentVideoCell_MY7.h"
#import "GCMomentModuleService.h"
#import "QX9_GCMomentListItemHelper_MY7.h"
#import "GCApi+Moment.h"
#import <YYCategories/NSObject+YYAddForKVO.h>

#import "QX9_GCMomentCommentBar_MY7.h"


#import "GCMineModuleService.h"
#import "NSString+Ext.h"
#import "GCMomentSyncCenter.h"

#import "QX9_GCMomentDetailContentView_MY7.h"
#import "GCReportModuleService.h"

@interface QX9_GCMomentDetailViewController_MY7 ()<GCMomentListItemHelperProtocol, UITableViewDelegate, UITableViewDataSource>
//数据转化
@property (nonatomic, strong) QX9_GCMomentListItemHelper_MY7 *itemHelper;
//动态内容
@property (nonatomic, strong) NSMutableArray *dataSource;
//table
@property (nonatomic, strong) QX9_GCMomentDetailContentView_MY7 *tableView;
//@property (nonatomic, strong) UITableView *tableView;
//底部列表
@property (nonatomic, strong) QX9_GCMomentDetailListContainer_MY7 *listContainer;
//评论入口
@property (nonatomic, strong) QX9_GCMomentCommentBar_MY7 *commentBar;
//是否是自己的动态
@property (nonatomic, assign) BOOL isSelfMoment;
//是否已经关注
@property (nonatomic, assign) BOOL isFollowed;
//是否已经屏蔽
@property (nonatomic, assign) BOOL isBlocked;
@end

@implementation QX9_GCMomentDetailViewController_MY7

- (void)dealloc {
   
    [self.tableView removeObserverBlocks];
    
    [[GCMomentSyncCenter shareInstance] removeObserver:self];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (self.activeCommentBar) {
        self.commentBar.isNeedTrack = NO;
        [self.commentBar startInputWithRelationComment:nil];
        self.activeCommentBar = NO;
    } else {
        [self.commentBar stopInputComment];
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self fmakeTfunc:@"动态详情"];
    [self setupViews];
    [self bindData];
}

/// view布局相关初始化
- (void)setupViews {
    self.view.backgroundColor = UIColor.whiteColor;
    [self.view addSubview:self.tableView];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.allowsSelection = NO;
    [self.tableView registerClass:[QX9_GCMomentPhotosCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCMomentPhotosCell_MY7.class)];
    [self.tableView registerClass:[QX9_GCMomentSignatureCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCMomentSignatureCell_MY7.class)];
    [self.tableView registerClass:[QX9_GCMomentVideoCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCMomentVideoCell_MY7.class)];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(NaviBar_H);
        make.left.right.bottom.mas_equalTo(0);
    }];
    @weakify(self);
    [self.tableView attachRefreshHeaderBlock:^{
        @strongify(self);
        [self getNetData];
    }];
    self.tableView.tableFooterView = self.listContainer;
    [self.view addSubview:self.commentBar];
    UIButton *rightBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [rightBtn setImage:[UIImage imageNamed:@"icon_more_black_22"] forState:UIControlStateNormal];
    rightBtn.frame = CGRectMake(0, 0, 30, 30);
    [rightBtn addTarget:self action:@selector(rightAcion) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc] initWithCustomView:rightBtn];
    self.navigationItem.rightBarButtonItem = rightItem;
    self.popGestureRecognizerOption = MWPopGestureRecognizerOptionaEdge;
    if (SafeArea_H > 0) {
        UIView *bottomView = [[UIView alloc] initWithFrame:CGRectMake(0, Screen_H-SafeArea_H, Screen_W, SafeArea_H)];
        bottomView.backgroundColor = UIColor.whiteColor;
        [self.view addSubview:bottomView];
    }
}

/// 数据相关初始化
- (void)bindData {
    if (self.moment) {
        [self reloadData];
    }
    @weakify(self);
    
    [self.tableView addObserverBlockForKeyPath:GCKeyPath(self.tableView, contentOffset) block:^(id  _Nonnull obj, id  _Nonnull oldVal, id  _Nonnull newVal) {
        @strongify(self);
        NSValue *value = (NSValue *)newVal;
        CGPoint offset = [value CGPointValue];
        if (offset.y > 10) {
            self.tableView.bounces = NO;
        } else {
            self.tableView.bounces = YES;
        }
    }];
    
    [self getNetData];
    [[GCMomentSyncCenter shareInstance] registerObserver:self changeHandler:^(GCMomentSyncEvent event, int64_t uid, NSUInteger num, BOOL state) {
        @strongify(self);
        if (uid != self.moment.momentId || event == GCMomentSyncEventComment) {
            return;
        }
        if (event == GCMomentSyncEventPraise) {
            [self.listContainer.praiseListView refreshData];
            self.moment.praiseNum = num;
            self.moment.praised = state;
            [self reloadCommentNum:self.moment.commentNum praiseNum:self.moment.praiseNum];
        }
    }];
    self.tableView.canScroll = YES;
}

/// 拉取网络数据
- (void)getNetData {
    [self.listContainer refreshData];
    @weakify(self);
    [[[[self.api makeDataClass:QX9_GCMomentDetailModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        QX9_GCMomentDetailModel_MY7 *model = [QX9_GCMomentDetailModel_MY7 yy_modelWithJSON:response.responseObject];
        self.moment = model.moment;
        self.isFollowed = model.followed;
        self.isBlocked = model.blocked;
        [self reloadData];
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        [self.tableView refreshFailure];
    }] getMomentDetailWithMomentId:self.moment.momentId];
}

/// 添加评论
- (void)commitCommentWithText:(NSString *)text targetUserId:(int64_t)targetUserId targetCommentId:(int64_t)targetCommentId {
    
    GCMomentAddCommentModel *reqModel = [[GCMomentAddCommentModel alloc] init];
    reqModel.targetUserId = targetUserId;
    reqModel.targetCommentId = targetCommentId;
    reqModel.content = text;
    reqModel.contentType = GCMomentCommentTypeText;
    reqModel.momentId = self.moment.momentId;
    @weakify(self);
    [[[[self.api makeDataClass:QX9_GCMomentCommentModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        QX9_GCMomentCommentModel_MY7 *model = [QX9_GCMomentCommentModel_MY7 yy_modelWithJSON:response.responseObject];
        if (model) {
            [self.listContainer.commentListView refreshData];
            [self.listContainer setSelectIndex:0];
            self.tableView.canScroll = YES;
        }
        [Global_lh_Current_VC.view showmsg:@"评论发布成功"];
        self.moment.commentNum += 1;
        [self reloadCommentNum:self.moment.commentNum praiseNum:self.moment.praiseNum];
        [[GCMomentSyncCenter shareInstance] notifyChangeWithEvent:GCMomentSyncEventComment uid:self.moment.momentId num:self.moment.commentNum state:NO];
    }] makeFailureHandler:^(MWResponseModel *response) {
        [Global_lh_Current_VC.view showmsg:response.msg];
    }] addMomentCommentWithParam:[reqModel yy_modelToJSONObject]];
}

/// 删除评论
- (void)deleteCommentWithCommentId:(QX9_GCMomentCommentModel_MY7 *)comment {
    

    
    @weakify(self);
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        [Global_lh_Current_VC.view showmsg:@"删除成功"];
        if(self.DeleteComnet){
            self.DeleteComnet();
        }
        [self.listContainer.commentListView deleteComentWithModel:comment];
        self.moment.commentNum -= 1;
        [self reloadCommentNum:self.moment.commentNum praiseNum:self.moment.praiseNum];
        [[GCMomentSyncCenter shareInstance] notifyChangeWithEvent:GCMomentSyncEventComment uid:self.moment.momentId num:self.moment.commentNum state:NO];
    }] makeFailureHandler:^(MWResponseModel *response) {
        [Global_lh_Current_VC.view showmsg:response.msg];
    }] deleteMomentCommentWithCommentId:comment.commentId];
}

/// 刷新数据
- (void)reloadData {
    NSArray *items = [self.itemHelper itemsTransformFromModels:@[self.moment]];
    [self.dataSource removeAllObjects];
    [self.dataSource addObjectsFromArray:items];
    [self.tableView refreshSuccessWithHasNextPage:NO];
    [self.tableView layoutIfNeeded];
    GCMomentBaseCellItem *item = items.firstObject;
    self.tableView.criticalOffset = [item calculateCellHeight]-1;
    self.listContainer.momentId = self.moment.momentId;
    self.listContainer.userId = self.moment.userId;
    [self reloadCommentNum:self.moment.commentNum praiseNum:self.moment.praiseNum];
    if (self.moment.owner.userId == MWCache.user.userId) {
        self.isSelfMoment = YES;
    }
}

/// 刷新评论数和点赞数
- (void)reloadCommentNum:(int32_t)commentNum praiseNum:(int32_t)praiseNum {
    [self.listContainer.topBar setTitle1:[NSString stringWithFormat:@" 评论 %@ ", [NSString gc_momentCountStrWithCount:commentNum]] title2:[NSString stringWithFormat:@" 赞 %@ ", [NSString gc_momentCountStrWithCount:praiseNum]]];
}

/// 更多菜单
- (void)rightAcion {
    

    
    [self.commentBar stopInputComment];
    if (self.isSelfMoment) {
        [MWAlerter alertSheetTitle:@"更多操作" items:@[@"删除"] itemAction:^(MWAlerter *alerter, NSInteger index) {
            [self deleteMomentAction];
        }];
    } else {
        NSString *attentionTitle = self.isFollowed ? @"取消关注" : @"关注";
        NSString *blockTitle = self.isBlocked ? @"取消屏蔽" : @"屏蔽";
        [MWAlerter alertSheetTitle:@"更多操作" items:@[attentionTitle, blockTitle,@"举报"] itemAction:^(MWAlerter *alerter, NSInteger index) {
            switch (index) {
                case 0: {
                    [self attentionAction:!self.isFollowed];
                }
                    break;
                case 1: {
                    [self blockAction:!self.isBlocked];
                }
                    break;
                case 2: {
                    LHLog(@"动态举报");
                }
                    break;
                    
                default:
                    break;
            }
        }];
    }
}

/// 删除动态
- (void)deleteMomentAction {
    [MWAlerter alertTitle:@"是否确认删除此动态？" msg:@"" leftTitle:@"取消" leftAction:^(MWAlerter *alerter) {
            
    } rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
        @weakify(self);
        [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
            @strongify(self);
            [Global_lh_Current_VC.view showmsg:@"删除成功"];
            if(self.DeleteComnet){
                self.DeleteComnet();
            }
            [[GCMomentSyncCenter shareInstance] notifyChangeWithEvent:GCMomentSyncEventDelete uid:self.moment.momentId num:0 state:NO];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self.navigationController popViewControllerAnimated:YES];
            });
        }] makeFailureHandler:^(MWResponseModel *response) {
            [Global_lh_Current_VC.view showmsg:response.msg];
        }] deleteMomentWithMomentId:self.moment.momentId];
    } hideWhenTouchOutside:NO];
}

/// 关注/取消关注
- (void)attentionAction:(BOOL)attention {
    @weakify(self);
    if (attention) {
        [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
            @strongify(self);
            [Global_lh_Current_VC.view showmsg:@"关注成功"];
            self.isFollowed = YES;
        }] makeFailureHandler:^(MWResponseModel *response) {
            [Global_lh_Current_VC.view showmsg:response.msg];
        }] payAttentionUserWithUserId:self.moment.userId];
    } else {
        [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
            @strongify(self);
            [Global_lh_Current_VC.view showmsg:@"取消关注成功"];
            self.isFollowed = NO;
        }] makeFailureHandler:^(MWResponseModel *response) {
            [Global_lh_Current_VC.view showmsg:response.msg];
        }] cancelAttentionUserWithUserId:self.moment.userId];
    }
}

/// 屏蔽/取消屏蔽
- (void)blockAction:(BOOL)block {
    @weakify(self);
    if (block) {
        [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
            @strongify(self);
            [Global_lh_Current_VC.view showmsg:@"屏蔽成功"];
            self.isBlocked = YES;
            if(self.DeleteComnet){
                self.DeleteComnet();
            }
            [[GCMomentSyncCenter shareInstance] notifyChangeWithEvent:GCMomentSyncEventBlock uid:self.moment.momentId num:0 state:NO];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self.navigationController popViewControllerAnimated:YES];
            });
        }] makeFailureHandler:^(MWResponseModel *response) {
            [Global_lh_Current_VC.view showmsg:response.msg];
        }] beBlockWithIsUnBlock:NO targetType:GCBlockMoment targetId:self.moment.momentId];
    } else {
        [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
            @strongify(self);
            [Global_lh_Current_VC.view showmsg:@"取消屏蔽成功"];
            self.isBlocked = NO;
        }] makeFailureHandler:^(MWResponseModel *response) {
            [Global_lh_Current_VC.view showmsg:response.msg];
        }] beBlockWithIsUnBlock:YES targetType:GCBlockMoment targetId:self.moment.momentId];
    }
}

/// 操作某条评论
- (void)operationCommentWithModel:(QX9_GCMomentCommentModel_MY7 *)model {
    

    
    [self.commentBar stopInputComment];
    BOOL canDelete = NO;
    if (self.moment.userId == MWCache.user.userId || model.userId == MWCache.user.userId) {
        canDelete = YES;
    }
    if (canDelete) {
        [MWAlerter alertSheetTitle:@"更多操作" items:@[@"回复",@"删除",@"举报"] itemAction:^(MWAlerter *alerter, NSInteger index) {
            if (index == 0) {
                self.commentBar.isNeedTrack = YES;
                [self.commentBar startInputWithRelationComment:model];
            } else if (index == 1) {
                [self deleteCommentWithCommentId:model];
            } else if (index == 2) {
                // 动态评论
                [GCReportModuleService showReportReasonListWithCurrentVC:self targetType:GCReportTargetTypeComment targetId:model.commentId beReportedUserId:model.owner.userId message:nil reportResulltBlock:^(BOOL isSuccess) {
                    if (isSuccess) {
                        LHLog(@"动态评论举报成功");
                        if(self.DeleteComnet){
                            self.DeleteComnet();
                        }
                    }
                    else{
                        LHLog(@"动态评论举报失败");
                    }
                }];
            }
        }];
    } else {
        [MWAlerter alertSheetTitle:@"更多操作" items:@[@"回复",@"举报"] itemAction:^(MWAlerter *alerter, NSInteger index) {
            if (index == 0) {
                self.commentBar.isNeedTrack = YES;
                [self.commentBar startInputWithRelationComment:model];
            } else if (index == 1) {

                [GCReportModuleService showReportReasonListWithCurrentVC:self targetType:GCReportTargetTypeComment targetId:model.commentId beReportedUserId:model.owner.userId message:nil reportResulltBlock:^(BOOL isSuccess) {
                    if (isSuccess) {
                        LHLog(@"动态评论举报成功");
                        if(self.DeleteComnet){
                            self.DeleteComnet();
                        }
                    }
                    else{
                        LHLog(@"动态评论举报失败");
                    }
                }];
            }
        }];
    }
}

/// 跳转到用户详情
- (void)jump2UserInfoControllerWithUserId:(int64_t)userId isPraise:(BOOL)isPraise {
    

    if([MWCache.user isKai]){
        UIViewController *ctl = [GCMineModuleService getUserInfoViewController:userId withFromType:isPraise?GCUserDetailFromTypeMomentPraise:GCUserDetailFromTypeMomentComment];
        [self.navigationController pushViewController:ctl animated:YES];
    }

}

#pragma mark - GCMomentListItemHelperProtocol
- (void)commentClickEvent:(QX9_GCMomentModel_MY7 *)momentModel item:(GCMomentBaseCellItem *)item {
    //调起评论
    self.commentBar.isNeedTrack = NO;
    [self.commentBar startInputWithRelationComment:nil];
}

- (void)shareClickEvent:(QX9_GCMomentModel_MY7 *)momentModel item:(GCMomentBaseCellItem *)item {
    [self.commentBar stopInputComment];
}

#pragma mark - UITableViewDataSource && UITableViewDelegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    GCMomentBaseCellItem *item = [self.dataSource objectAtIndex:indexPath.row];
    item.cellLocation = GCMomentListCellLocation_Detail;
    if (!item) {
        return UITableViewCell.new;
    }
    QX9_GCMomentBaseCell_MY7 *cell = nil;
    switch (item.type) {
        case GCMomentListCellTypePhoto:
            cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCMomentPhotosCell_MY7.class) forIndexPath:indexPath];
            break;
        case GCMomentListCellTypeVideo:
            cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCMomentVideoCell_MY7.class) forIndexPath:indexPath];
            break;
        case GCMomentListCellTypeSignature:
            cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCMomentSignatureCell_MY7.class) forIndexPath:indexPath];
            break;
        default:
            cell = QX9_GCMomentBaseCell_MY7.new;
            break;
    }
    [cell reloadWithItem:item];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewAutomaticDimension;
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 240.f;
}

- (void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate {
    [self.commentBar stopInputComment];
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    if (scrollView == self.tableView) {
        if (!self.tableView.canScroll) {
            [self.listContainer setSubViewCanScroll:YES];
            self.tableView.contentOffset = CGPointMake(0, self.tableView.criticalOffset);
        } else {
            if (scrollView.contentOffset.y >= self.tableView.criticalOffset) {
                scrollView.contentOffset = CGPointMake(0, self.tableView.criticalOffset);
                if (self.tableView.canScroll) {
                    self.tableView.canScroll = NO;
                    [self.listContainer setSubViewCanScroll:YES];
                }
            }
        }
    }
}

#pragma mark - Getter

- (QX9_GCMomentListItemHelper_MY7 *)itemHelper {
    if (!_itemHelper) {
        _itemHelper = [[QX9_GCMomentListItemHelper_MY7 alloc] init];
        _itemHelper.target = self;
        _itemHelper.businessType = GCMomentItemHelperBusinessTypeDetail;
    }
    return _itemHelper;
}

- (NSMutableArray *)dataSource {
    if (!_dataSource) {
        _dataSource = [NSMutableArray array];
    }
    return _dataSource;
}

- (QX9_GCMomentDetailListContainer_MY7 *)listContainer {
    if (!_listContainer) {
        _listContainer = [[QX9_GCMomentDetailListContainer_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, Screen_H-NaviBar_H)];
        @weakify(self);
        _listContainer.praiseListView.didSelecRowHandler = ^(int64_t userId) {
            @strongify(self);
            [self jump2UserInfoControllerWithUserId:userId isPraise:YES];
        };
        _listContainer.praiseListView.alreadyScrollTopHandler = ^{
            @strongify(self);
            self.tableView.canScroll = YES;
        };
        _listContainer.commentListView.didSelectRowHandler = ^(QX9_GCMomentCommentModel_MY7 * _Nonnull model) {
            @strongify(self);
            self.commentBar.isNeedTrack = YES;
            [self.commentBar startInputWithRelationComment:model];
        };
        _listContainer.commentListView.longPressRowHandler = ^(QX9_GCMomentCommentModel_MY7 * _Nonnull model) {
            @strongify(self);
            [self operationCommentWithModel:model];
        };
        _listContainer.commentListView.avatarClickHandler = ^(QX9_GCMomentCommentModel_MY7 * _Nonnull model) {
            @strongify(self);
            //不允许查看同性别用户 ,自己除外
            if(model.owner.gender == MWCache.user.gender &&
               model.owner.userId != MWCache.user.userId){
                [Global_lh_Current_VC.view showmsg:@"不允许查看同性别用户"];
                return;
            }
            [self jump2UserInfoControllerWithUserId:model.userId isPraise:NO];
        };
        _listContainer.commentListView.replyNameClickHandler = ^(QX9_GCMomentCommentModel_MY7 * _Nonnull model) {
            @strongify(self);
            [self jump2UserInfoControllerWithUserId:model.targetUserInfo.userId isPraise:NO];
        };
        _listContainer.commentListView.alreadyScrollTopHandler = ^{
            @strongify(self);
            self.tableView.canScroll = YES;
        };
    }
    return _listContainer;
}

- (QX9_GCMomentCommentBar_MY7 *)commentBar {
    if (!_commentBar) {
        CGFloat y = Screen_H - 49 - SafeArea_H;
        _commentBar = [[QX9_GCMomentCommentBar_MY7 alloc] initWithFrame:CGRectMake(0, y, Screen_W, 49)];
        @weakify(self);
        _commentBar.addCommentHandler = ^(NSString *content, QX9_GCMomentCommentModel_MY7 *relationComment) {
            @strongify(self);
            [self commitCommentWithText:content targetUserId:relationComment.userId targetCommentId:relationComment.commentId];
            [self.commentBar completeComment];
        };
    }
    return _commentBar;
}

- (QX9_GCMomentDetailContentView_MY7 *)tableView {
    if (!_tableView) {
        _tableView = [[QX9_GCMomentDetailContentView_MY7 alloc] initWithFrame:(CGRectMake(0, NaviBar_H, UIScreen.mainScreen.bounds.size.width, UIScreen.mainScreen.bounds.size.height - NaviBar_H)) style:UITableViewStylePlain];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.sectionHeaderHeight = 0.001;
        _tableView.sectionFooterHeight = 0.001;
        _tableView.showsVerticalScrollIndicator = NO;
        if (@available(iOS 11.0, *)) {
            _tableView.estimatedRowHeight = 0;
            _tableView.estimatedSectionHeaderHeight = 0;
            _tableView.estimatedSectionFooterHeight = 0;
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
            if (@available(iOS 15.0, *)) {
                _tableView.sectionHeaderTopPadding = 0;
            }
        }
    }
    return _tableView;
}

@end
