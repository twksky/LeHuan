//
//  GCSettingFamilyApplySubVC.m
//  GCIM
//
//  Created by xqh on 2022/2/23.
//

#import "QX9_GCSettingFamilyApplySubVC_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/UIScrollView+GCRefresh.h>

#import "QX9_GCFamilyJoinRedPackModel_MY7.h"
#import "QX9_GCChatSettingFamilyApplyCell_MY7.h"

@interface QX9_GCSettingFamilyApplySubVC_MY7 ()<MWPageStateDelegate>

@property (nonatomic, strong) NSMutableArray *dataSource;
///选中apply id
@property (nonatomic, strong) NSMutableArray *selectData;

///全选按钮
@property (nonatomic, strong) UIButton *selectAllBtn;
///忽略按钮
@property (nonatomic, strong) UIButton *ignoreBtn;
///接受按钮
@property (nonatomic, strong) UIButton *acceptBtn;

@property (nonatomic, assign) int64_t joinBadge;

@end

@implementation QX9_GCSettingFamilyApplySubVC_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.view.backgroundColor = UIColor.whiteColor;
    
    float bottomH = 0;
    if (self.type == GCSettingFamilyApplyType_join) {
        bottomH = 56 + SafeArea_H;
        [self configBttomView];
    }
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view).insets(UIEdgeInsetsMake(0, 10, bottomH, 0));
    }];
    self.tableView.estimatedRowHeight = 70;
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.backgroundColor = UIColor.whiteColor;
    self.tableView.contentInset = UIEdgeInsetsMake(0, 0, 0, 0);
    [self.tableView registerClass:QX9_GCChatSettingFamilyApplyCell_MY7.class forCellReuseIdentifier:@"GCChatSettingFamilyApplyCell"];

    NSString *emptyTip = @"暂时还没人申请加入家族";
    if (self.type == GCSettingFamilyApplyType_exit) {
        emptyTip = @"暂时还没人退出家族";
    }
    self.tableView.makePageState(MWPageStateEmptyData).image([GCModuleService imageNamed:@"pagestate_emptyGray"]).title(emptyTip).titleColor(GCColor_Text4).font(GCFont_Regular(14));
    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.pageStateDelegate = self;
    
    WeakSelf(self);
    [self.tableView attachRefreshFooterBlock:^{
        [weakself requestData];
    }];
    
    [self.tableView attachRefreshHeaderBlock:^{
        weakself.tableView.nextPosition = 0;
        [weakself.dataSource removeAllObjects];
        [weakself.selectData removeAllObjects];
        [weakself requestData];
    }];
    
    self.tableView.hidesFooterWhenNoMoreData = YES;
    self.tableView.hidesFooterWhenHasNoData = YES;
    self.dataSource = [NSMutableArray new];
    self.selectData = [NSMutableArray new];

    [self requestData];
}

- (void)configBttomView {
    UIView *bottomBg = [UIView new];
    bottomBg.tag = 10000001;
    [self.view addSubview:bottomBg];
    
    [bottomBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.offset(-SafeArea_H);
        make.left.right.offset(0);
        make.height.mas_equalTo(56);
    }];
    
    
    self.selectAllBtn = [UIButton new];
    [self.selectAllBtn setTitle:@"全选" forState:UIControlStateNormal];
    [self.selectAllBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
    self.selectAllBtn.titleLabel.font = GCFont_Regular(16);
    [self.selectAllBtn setImage:[GCModuleService imageNamed:@"icon_unselect_gray_22"] forState:UIControlStateNormal];
    [self.selectAllBtn setImage:[GCModuleService imageNamed:@"icon_select_red_22"] forState:UIControlStateSelected];
    self.selectAllBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    [self.selectAllBtn setImageEdgeInsets:UIEdgeInsetsMake(0, 0, 0, 0)];
    [self.selectAllBtn setTitleEdgeInsets:UIEdgeInsetsMake(0, 6, 0, 0)];
    [self.selectAllBtn addTarget:self action:@selector(selectAllAction:) forControlEvents:UIControlEventTouchUpInside];
    [bottomBg addSubview:self.selectAllBtn];
    
    self.ignoreBtn = [UIButton new];
    [self.ignoreBtn setTitle:@"忽略" forState:UIControlStateNormal];
    [self.ignoreBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
    self.ignoreBtn.titleLabel.font = GCFont_Regular(16);
    [self.ignoreBtn roundCornerRadius:10 borderWidth:0 borderColor:nil];
    self.ignoreBtn.backgroundColor = GCColorFromString(@"#F7F7F8");
    [self.ignoreBtn addTarget:self action:@selector(ignoreAction:) forControlEvents:UIControlEventTouchUpInside];
    [bottomBg addSubview:self.ignoreBtn];
    
    self.acceptBtn = [UIButton new];
    [self.acceptBtn setTitle:@"接受" forState:UIControlStateNormal];
    [self.acceptBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    self.acceptBtn.titleLabel.font = GCFont_Regular(16);
    [self.acceptBtn roundCornerRadius:10 borderWidth:0 borderColor:nil];
    self.acceptBtn.backgroundColor = GCColor_Red;
    [self.acceptBtn addTarget:self action:@selector(acceptAllAction:) forControlEvents:UIControlEventTouchUpInside];
    [bottomBg addSubview:self.acceptBtn];

    
    [self.acceptBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.height.mas_equalTo(44);
        make.width.mas_equalTo(116);
        make.centerY.offset(0);
    }];
    
    [self.ignoreBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.acceptBtn.mas_left).offset(-10);
        make.height.mas_equalTo(44);
        make.width.mas_equalTo(116);
        make.centerY.offset(0);
    }];

    [self.selectAllBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.width.mas_greaterThanOrEqualTo(70);
        make.centerY.offset(0);
    }];
    
}

- (void)requestData {
    
    WeakSelf(self);
    if (self.type == GCSettingFamilyApplyType_join) {
        [[[self.api makeDataClass:GCChatSettingFamilyApplyList.class] makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                GCChatSettingFamilyApplyList *listData = (GCChatSettingFamilyApplyList *)response.data;
                if (weakself.tableView.nextPosition == 0) {
                    weakself.joinBadge = listData.unread;
                    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_FamilyApplyBadge object:@(listData.unread)];
                    
                    UIView *view = [weakself.view viewWithTag:10000001];
                    view.hidden = listData.records.count == 0;
                }

                [weakself.dataSource addObjectsFromArray:listData.records];
                [weakself.tableView refreshSuccessWithHasNextPage:listData.hasNext];
                if (weakself.tableView.nextPosition == 0) {
                    [weakself checkSelectAll];
                }
                weakself.tableView.nextPosition = listData.nextPos;
            } else {
                [weakself.tableView refreshFailure];
            }
            [weakself.tableView setPageStateWithResponseCode:response.code hasData:weakself.dataSource.count userInfo:nil];
        }] getFamilyApplyRecordWithFamilyId:self.familyId pos:weakself.tableView.nextPosition size:20];
        
    } else if (self.type == GCSettingFamilyApplyType_exit) {
        [[[self.api makeDataClass:GCChatSettingFamilyApplyList.class] makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                GCChatSettingFamilyApplyList *listData = (GCChatSettingFamilyApplyList *)response.data;
                [weakself.dataSource addObjectsFromArray:listData.records];
                [weakself.tableView refreshSuccessWithHasNextPage:listData.hasNext];
                weakself.tableView.nextPosition = listData.nextPos;
            } else {
                [weakself.tableView refreshFailure];
            }
            [weakself.tableView setPageStateWithResponseCode:response.code hasData:weakself.dataSource.count userInfo:nil];
        }] getFamilyExitRecordWithFamilyId:self.familyId pos:weakself.tableView.nextPosition size:20];
    }
}


#pragma mark - MWPageStateDelegate

- (void)pageView:(UIView *)pageView btnActionForPageState:(MWPageState)state {
    [self requestData];
}

#pragma mark - table view

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.dataSource.count) {
        return UITableViewCell.new;
    }
    QX9_GCChatSettingFamilyApplyCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:@"GCChatSettingFamilyApplyCell"];
    if (cell == nil) {
        cell = [[QX9_GCChatSettingFamilyApplyCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"GCChatSettingFamilyApplyCell"];
    }
    [cell updateCellWithModel:self.dataSource[indexPath.row]];
    WeakSelf(self);
    cell.statusBtnClickAction = ^(QX9_GCChatSettingFamilyApplyModel_MY7 *model) {
        [weakself acceptWithModel:model];
    };
    cell.goToUserDetail = ^(QX9_GCChatSettingFamilyApplyModel_MY7 *model) {
        [weakself gotoUserDetail:model.user];
    };
    
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.row >= self.dataSource.count) {
        return;
    }
    QX9_GCChatSettingFamilyApplyModel_MY7 *model = self.dataSource[indexPath.row];
    model.isSelect = !model.isSelect;
    
    if (model.isSelect) {
        if (![self.selectData containsObject:@(model.applyId)]) {
            [self.selectData addObject:@(model.applyId)];
        }
    } else {
        [self.selectData removeObject:@(model.applyId)];
    }
        
    [self checkSelectAll];
}

#pragma mark -

- (void)checkSelectAll {
    __block BOOL allSelect = YES;
    [self.dataSource enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(QX9_GCChatSettingFamilyApplyModel_MY7 * obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.applyStatus == GCFamilyApplyStatusApply && !obj.isSelect) {
            *stop = YES;
            allSelect = NO;
        }
    }];
    __block BOOL hasStatusApplyData = NO;
    [self.dataSource enumerateObjectsUsingBlock:^(QX9_GCChatSettingFamilyApplyModel_MY7 * obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.applyStatus == GCFamilyApplyStatusApply) {
            *stop = YES;
            hasStatusApplyData = YES;
        }
    }];
    
    if (!allSelect) {
        self.selectAllBtn.selected = NO;
    } else {
        self.selectAllBtn.selected = hasStatusApplyData;
    }
}

#pragma mark -

- (void)selectAllAction:(UIButton *)sender {
    [self.selectData removeAllObjects];
    sender.selected = !sender.isSelected;
    [self.dataSource enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(QX9_GCChatSettingFamilyApplyModel_MY7 * obj, NSUInteger idx, BOOL * _Nonnull stop) {
        obj.isSelect = sender.isSelected;
        if (obj.isSelect) {
            [self.selectData addObject:@(obj.applyId)];
        }
    }];
}

- (void)ignoreAction:(UIButton *)sender {
    NSMutableArray *array = [NSMutableArray new];
    [self.dataSource enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(QX9_GCChatSettingFamilyApplyModel_MY7 * obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.applyStatus == GCFamilyApplyStatusApply && obj.isSelect) {
            [array addObject:obj];
        }
    }];
    [self statusChangeActionWithModel:array.copy status:GCFamilyApplyStatusRefuse];
}

- (void)acceptAllAction:(UIButton *)sender {
    
    NSMutableArray *array = [NSMutableArray new];

    if (self.selectData.count > 0) {
        for (NSNumber *idNum in self.selectData) {
            for (QX9_GCChatSettingFamilyApplyModel_MY7 * obj in self.dataSource) {
                if (obj.applyId == idNum.longLongValue && obj.applyStatus == GCFamilyApplyStatusApply) {
                    [array addObject:obj];
                    break;
                }
            }
            
        }
    }
    
//    [self.dataSource enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(GCChatSettingFamilyApplyModel * obj, NSUInteger idx, BOOL * _Nonnull stop) {
//        if (obj.applyStatus == GCFamilyApplyStatusApply && obj.isSelect) {
//            [array addObject:obj];
//        }
//    }];
    [self statusChangeActionWithModel:array.copy status:GCFamilyApplyStatusAccept];
}

- (void)acceptWithModel:(QX9_GCChatSettingFamilyApplyModel_MY7 *)model {
    
    [self statusChangeActionWithModel:@[model] status:GCFamilyApplyStatusAccept];
}

- (void)statusChangeActionWithModel:(NSArray<QX9_GCChatSettingFamilyApplyModel_MY7 *> *)models status:(GCFamilyApplyStatus)status {
    if (!models.count) {
        MWToast.showMsg(@"你还没有选择用户哦");
        return;
    }
    if (status == GCFamilyApplyStatusAccept) {
        BOOL needCheckReward = NO;///是否需要看红包池
        for (QX9_GCChatSettingFamilyApplyModel_MY7 *model in models) {
            if (model.rewardCoinNum > 0) {
                needCheckReward = YES;
                break;
            }
        }
        if (needCheckReward) {
            [self checkFamilyRewardCanPayWithModels:models];
        } else {
            [self requestSetApplyWithModel:models status:status];
        }
    } else {
        [self requestSetApplyWithModel:models status:status];
    }
}

- (void)requestSetApplyWithModel:(NSArray<QX9_GCChatSettingFamilyApplyModel_MY7 *> *)models status:(GCFamilyApplyStatus)status {
    NSMutableArray *ids = [NSMutableArray new];
    for (QX9_GCChatSettingFamilyApplyModel_MY7 *model in models) {
        [ids addObject:@(model.applyId)];
    }
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            for (QX9_GCChatSettingFamilyApplyModel_MY7 *model in models) {
                model.applyStatus = status;
            }
            [weakself checkSelectAll];
            weakself.joinBadge -= ids.count;
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_FamilyApplyBadge object:@(MAX(0, weakself.joinBadge))];
        } else {
            if (response.code == GCResponseCodeFailed_FamilyApplyLose) {
                for (QX9_GCChatSettingFamilyApplyModel_MY7 *model in models) {
                    model.applyStatus = GCFamilyApplyStatusRefuse;
                }
                [weakself checkSelectAll];
                weakself.joinBadge -= ids.count;
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_FamilyApplyBadge object:@(MAX(0, weakself.joinBadge))];
                MWToast.showMsg(response.msg);

            } else
            if (response.code == GCResponseCodeFailedSendMsg_FamilyFreed) {

                if (MWCache.user.family.familyId == weakself.familyId && MWCache.user.family.role == GCFamilyMemberRoleTypeLeader) {
                    [GCReportModuleService requestFamilyFreedStatus:MWCache.user.family.account familyId:MWCache.user.family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {

                    }];
                } else {
                    MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
                }
            } else {
                MWToast.showMsg(response.msg);
            }

        }
    }] applyJoinFamilyOpWithApplyIds:ids handleStatus:status];

}


- (void)checkFamilyRewardCanPayWithModels:(NSArray<QX9_GCChatSettingFamilyApplyModel_MY7 *> *)models {
    
    int64_t totalPay = 0;
    for (QX9_GCChatSettingFamilyApplyModel_MY7 *model in models) {
        totalPay += model.rewardCoinNum;
    }

    WeakSelf(self);
    [[[[[self.api makeDataClass:QX9_GCFamilyJoinRedPackModel_MY7.class] makeHudOption:MWProgressHudOptionAll] makeSuccessHandler:^(MWResponseModel *response) {
        QX9_GCFamilyJoinRedPackModel_MY7 *model = (QX9_GCFamilyJoinRedPackModel_MY7 *)response.data;
        if (totalPay > model.info.totalCoinNum) {
            int64_t totalPay = model.info.totalCoinNum;
//
            NSMutableArray *countModels = models.reverseObjectEnumerator.allObjects.mutableCopy;
            
            for (QX9_GCChatSettingFamilyApplyModel_MY7 *sapplyModel in countModels.reverseObjectEnumerator) {
                if (sapplyModel.rewardCoinNum == 0) {//先去除不需要红包的
                    [countModels removeObject:sapplyModel];
                }
            }
            
            for (QX9_GCChatSettingFamilyApplyModel_MY7 *sapplyModel in countModels.reverseObjectEnumerator) {
                totalPay -= sapplyModel.rewardCoinNum;
                if (totalPay > 0) {
                    [countModels removeObject:sapplyModel];
                } else {
                    break;
                }
            }
            NSString *displayStr = @"";
            QX9_GCChatSettingFamilyApplyModel_MY7 *applyModel = countModels.reverseObjectEnumerator.allObjects.firstObject;
            NSString *showName = applyModel.user.disPlayName.length > 3 ? [NSString stringWithFormat:@"%@...",[applyModel.user.disPlayName substringToIndex:3]] : applyModel.user.disPlayName;
            if (countModels.count > 1) {
                displayStr = [NSString stringWithFormat:@"当前红包不足，若同意，则“%@”等%ld人加入家族但无法获得红包",showName,countModels.count];
            } else {
                displayStr = [NSString stringWithFormat:@"当前红包不足，若同意，则“%@”加入家族但无法获得红包",showName];
            }
            [MWAlerter alertTitle:@"红包数量不足" msg:displayStr leftTitle:@"我再想想" leftAction:nil rightTitle:@"同意加入" rightAction:^(MWAlerter *alerter) {
                [weakself requestSetApplyWithModel:models status:GCFamilyApplyStatusAccept];
            } hideWhenTouchOutside:YES];
        } else {
            [weakself requestSetApplyWithModel:models status:GCFamilyApplyStatusAccept];
        }
    }] makeFailureHandler:^(MWResponseModel *response) {
        
    }] getFamilyJoinRedPackInfo:self.familyId];

}


- (void)gotoUserDetail:(GCUserModel *)user {
    UIViewController *vc = [GCMineModuleService getUserInfoViewController:user.userId withFromType:GCUserDetailFromTypeNone];
    [self.navigationController pushViewController:vc animated:YES];
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
