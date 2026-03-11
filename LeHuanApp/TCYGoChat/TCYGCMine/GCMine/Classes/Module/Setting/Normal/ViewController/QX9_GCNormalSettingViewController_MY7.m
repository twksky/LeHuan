//
//  GCNormalSettingViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/20.
//

#import "QX9_GCNormalSettingViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

#import "QX9_GCSettingCellItemModel_MY7.h"
#import "QX9_GCAutoHeightSettingCell_MY7.h"
#import "QX9_GCSettingSwitchCell_MY7.h"

#import <GCPublic/GCSettingModel.h>
#import <GCPublic/GCDataSource.h>
#import "MWAlerter+Mine.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "TCYGCApi+Interaction.h"
#import "TCYGCVideoRecommendModel.h"

@interface QX9_GCNormalSettingViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>

/// 列表数据
@property (nonatomic, strong) NSMutableArray <NSArray *> * dataArr;

@end

@implementation QX9_GCNormalSettingViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupUI];
    [self setupData];
}

#pragma mark- setupData

/// 载入数据
- (void)setupData {
    dispatch_group_t group = dispatch_group_create();
    /// 获取当前设置
    dispatch_group_enter(group);
    [[[self.api makeDataClass:[GCSettingModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        dispatch_group_leave(group);
    }] getUserSetting];
    if (MWCache.user.ut == GCUserTypeMember || MWCache.user.ut == GCUserTypeLeader) {
        dispatch_group_enter(group);
        [[[self.api makeDataClass:GCRecommendApplyModel.class] makeCompletionHandler:^(MWResponseModel *response) {
            dispatch_group_leave(group);
        }] getVideoRecommendInfoWithUserId:MWCache.user.userId useCache:NO];
    }
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        [self setCellDataWithSetting:MWCache.userSetting];
    });
}


- (void)setCellDataWithSetting:(GCSettingModel *)setting {
    NSMutableArray *items = [NSMutableArray array];
    
    __weak typeof(self) weakSelf = self;
    
    GCCommonSettingModel * commont = setting.common;
    if (!GoChat.isAppReviewing) {
        QX9_GCSettingCellSwitchItemModel_MY7 *  linkItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
        linkItem.title = @"爱神牵线";
        NSString * appName = [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleDisplayName"];
        linkItem.des =  [NSString stringWithFormat:@"开启后，%@将用大数据为您匹配有缘人，牵线成功由女生发消息给男生确认缘分，男生回复代表同意缘分，私聊由男生支付金币。",appName];
        linkItem.desIsInBottom = YES;
        linkItem.isOn = commont.cupid;
        [linkItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
            QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
            
            [weakSelf setSwitchReqWithType:GCSettingCommonTypeCupid isOpen:isOn switchV:openView];
        }];
        [items addObject:linkItem];
    }
    
//    GCSettingCellSwitchItemModel *  playInNetItem = [[GCSettingCellSwitchItemModel alloc] init];
//    playInNetItem.title = @"移动网络下视频自动播放";
//    [playInNetItem setSwitchChangeHandler:^(BOOL isOn, UISwitch * _Nonnull switchV) {
//        [weakSelf setSwitchReqWithType:GCSettingCommonTypeAutoPlay isOpen:isOn switchV:switchV];
//    }];
//    [items addObject:playInNetItem];
    
    QX9_GCSettingCellSwitchItemModel_MY7 *  showRelationLevelItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    showRelationLevelItem.title = @"私聊界面顶部显示亲密度红心";
    showRelationLevelItem.isOn = commont.showIntimacy;
    [showRelationLevelItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        
        [weakSelf setSwitchReqWithType:GCSettingCommonTypeShowIntimacy isOpen:isOn switchV:openView];
    }];
    [items addObject:showRelationLevelItem];
    
    QX9_GCSettingCellSwitchItemModel_MY7 *  showItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    showItem.title = @"私聊界面显示积分收益";
    showItem.isOn = commont.showPoint;
    [showItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        [weakSelf setSwitchReqWithType:GCSettingCommonTypeShowPoint isOpen:isOn switchV:openView];
    }];
    [items addObject:showItem];

    QX9_GCSettingCellSwitchItemModel_MY7 *  individuationItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    individuationItem.title = @"个性化推荐";
    [individuationItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        MWCache.individuationSetting = isOn;
    }];
    individuationItem.isOn = MWCache.individuationSetting;
    [items addObject:individuationItem];
    
    if ((MWCache.user.ut == GCUserTypeMember || MWCache.user.ut == GCUserTypeLeader) && MWCache.videoRecommendApplyInfo.passVideo.url.length) {
        QX9_GCSettingCellSwitchItemModel_MY7 *recommendVideoItem = QX9_GCSettingCellSwitchItemModel_MY7.new;
        recommendVideoItem.title = @"视频推荐";
        recommendVideoItem.isOn = commont.videoRecommend;
        [recommendVideoItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
            QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
            [weakSelf setSwitchReqWithType:GCSettingCommonTypeVideoRecommend isOpen:isOn switchV:openView];
        }];
        [items addObject:recommendVideoItem];
    }

    // 未填邀请码，且在注册三天内
    /*
    int64_t sTime = ServerTimestamp - MWCache.user.registerTime;
    BOOL expire = (sTime > 3600 * 24 * 3 * 1000) ? YES : NO;
    if (!expire && !MWCache.user.setInviteCode) {
        QX9_GCSettingCellItemModel_MY7 *inviteCodeItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
        inviteCodeItem.title = @"补填邀请码";
        inviteCodeItem.tagStr = @"限时";
        inviteCodeItem.didSelectHandler = ^(QX9_GCSettingCellItemModel_MY7 * _Nonnull item) {
            [weakSelf fillInInviteCode];
        };
        [items addObject:inviteCodeItem];
    }*/

    [self.dataArr addObject:[items copy]];
    [self.tableView reloadData];
}

/// 设置接口
- (void)setSwitchReqWithType:(GCSettingCommonType)type isOpen:(BOOL)isOpen switchV:(QX9_GCCommonSwitchView_MY7 *)switchV {
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
           // switchV.on = isOpen;
            [switchV setSwithOpen:isOpen];
        } else {
            //switchV.on = !isOpen;
            [switchV setSwithOpen:!isOpen];
            MWToast.showMsg(response.msg);
        }
    }] setCommontWithType:type value:isOpen];
}

/// 填写邀请码
- (void)fillInInviteCode {
    [MWAlerter alertFillInInviteCode:^(BOOL isCancel, NSString * _Nullable inviteCode, dispatch_block_t hideHandler) {
        GCLog(@"cancel = %d, code = %@", isCancel, inviteCode);
        if (isCancel) return;
        if (inviteCode.length == 0) {
            MWToast.show(@"输入内容不能为空");
            return;
        }
        //发起请求
        @weakify(self);
        [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
            @strongify(self);
            MWToast.show(@"邀请码绑定成功");
            //成功后刷新数据
            MWCache.user.setInviteCode = YES;
            [self.dataArr removeAllObjects];
            [self setupData];
            !hideHandler ?: hideHandler();
        }] makeFailureHandler:^(MWResponseModel *response) {
            MWToast.show(response.msg);
        }] setInviteCode:inviteCode];
    }];
}

#pragma mark- initUI
/// 载入UI
- (void)setupUI {
    
    [self initNavigationItemWithTitle:@"通用设置" backgroundColor:[UIColor whiteColor] showLine:NO];
    
    _tableView.backgroundColor = GCColor_Background;
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - NaviBar_H);
    }];
    [self setExtraCellLineHidden:_tableView];
    _tableView.estimatedRowHeight = 60;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    _tableView.contentInset = UIEdgeInsetsMake(0, 0, NaviBar_H, 0);
}

#pragma mark -TableView DataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.dataArr.count;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr[section].count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
//    GCSettingCellSwitchItemModel
//    GCSettingCellItemModel
    QX9_GCSettingCellItemModel_MY7 * item = self.dataArr[indexPath.section][indexPath.row];
    
    if ([item isMemberOfClass:[QX9_GCSettingCellItemModel_MY7 class]]) {
        //文字显示
        static NSString *CellIdentifierSetting = @"GCSettingCell";
        QX9_GCAutoHeightSettingCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierSetting];
        if (cell == nil) {
            
            cell = [[QX9_GCAutoHeightSettingCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierSetting];
        }
        
        [cell loadCellDate:item];
        item.autoHeightCell = cell;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
    } else {
        //开关
        QX9_GCSettingCellSwitchItemModel_MY7 * switchItem = (QX9_GCSettingCellSwitchItemModel_MY7 *)item;
        static NSString *CellIdentifierSettingSwitch = @"GCSettingCellSwitch";
        QX9_GCSettingSwitchCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierSettingSwitch];
        if (cell == nil) {
            
            cell = [[QX9_GCSettingSwitchCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierSettingSwitch];
        }
        
        [cell loadCellDate:switchItem];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
    }
}

#pragma mark TableView Delegate
-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 10;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return CGFLOAT_MIN;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    return [[UIView alloc] init];
}

- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    return [[UIView alloc] init];
}


- (void)setExtraCellLineHidden: (UITableView *)tableView{
    //隐藏多余的cell分割线
    UIView *view =[ [UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
    //    [tableView setTableHeaderView:view];
    
}

#pragma mark- Event

#pragma mark-  Getting
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

@end
