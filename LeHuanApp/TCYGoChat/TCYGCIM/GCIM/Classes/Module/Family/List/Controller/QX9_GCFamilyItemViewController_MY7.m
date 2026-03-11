//
//  GCFamilyItemViewController.m
//  GCIM
//
//  Created by 与非 on 2022/1/12.
//

#import "QX9_GCFamilyItemViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/GCDataSource.h>
#import <AFPageClient/AFPageTableView.h>

#import "QX9_GCFamilyItemCell_MY7.h"
#import "QX9_GCChatSquareModel_MY7.h"
#import "QX9_GCChatRoomDetaillViewController_MY7.h"
#import "QX9_GCCreateFamilyPermissionModel_MY7.h"
#import "MWAlerter+IM.h"
#import "GCFamilyJoinRedPackAlertViewModel.h"
#import <GCPublic/GCFamilyDetailModel.h>

@interface QX9_GCFamilyItemViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource,UITextViewDelegate>

///// 列表
@property (nonatomic, strong) AFPageTableView * tableView;

/// 数据源
@property (nonatomic, strong) NSMutableArray * dataArr;

/// 显示的类型
@property (nonatomic, assign) GCSubFamilyType type;

@property (nonatomic, assign) BOOL firstLoadData;

@property (nonatomic, weak) MWAlerter *redPackAlerter;
@end

@implementation QX9_GCFamilyItemViewController_MY7

- (instancetype)initWithType:(GCSubFamilyType)type {
    if (self = [super init]) {
        self.type = type;
        self.firstLoadData = YES;
    }
    return self;
}

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupView];
    
    
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
#pragma mark- Data

/// 加载数据
- (void)loadData {
    if (self.firstLoadData) {
        [self setupDataIsNext:NO];
    }
   
}

/// 设置数据
- (void)setupDataIsNext:(BOOL)isNext {
    
    if (!isNext) {
        self.tableView.nextPosition = 0;
    }
    WeakSelf(self);
    [[[self.api makeDataClass:[QX9_GCChatSquareModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            QX9_GCChatSquareModel_MY7 * model = response.data;
            [self.tableView refreshSuccessWithHasNextPage:model.hasNext];
            self.tableView.nextPosition = model.nextPos;
            if (isNext) {
                [self.dataArr addObjectsFromArray:model.items];
            } else {
                self.dataArr = [NSMutableArray arrayWithArray:model.items];
            }
            
            [self.tableView reloadData];
            self.firstLoadData = NO;
            [self showRandFamilyJoinRedPack];
        } else {
            [self.tableView refreshFailure];
        }
        
    }] getFamilyListWithPos:self.tableView.nextPosition size:self.type == GCSubFamilyTypeAll ? 100 : 50 t:(GCFamilyListType)self.type];

    
}

/// 随机弹入群红包
- (void)showRandFamilyJoinRedPack {
    if (self.type != GCSubFamilyTypeAll || !self.isViewLoaded || MWCache.user.family.familyId > 0 || self.redPackAlerter) {
        return;
    }
    NSPredicate *p = [NSPredicate predicateWithFormat:@"reward.status==1"];
    NSArray *items = [self.dataArr filteredArrayUsingPredicate:p];
    if (items.count > 0) {
        int32_t randIndex = arc4random_uniform((int32_t)items.count);
        GCChatSquareItem *item = items[randIndex];
        [self showJoinRedPackAlerter:item cell:nil];
    }
}

/// 显示加入红包弹窗
- (void)showJoinRedPackAlerter:(GCChatSquareItem *)item cell:(QX9_GCFamilyItemCell_MY7 *)cell {
    GCFamilyJoinRedPackAlertViewModel *alertModel = [[GCFamilyJoinRedPackAlertViewModel alloc] init];
    alertModel.familyIcon = item.family.avatar;
    alertModel.familyName = item.family.name;
    alertModel.familySlogan = item.reward.attach;
    alertModel.joinNum = item.reward.receiveNum;
    alertModel.familyId = item.family.familyId;
    MWAlerter *alerter = [MWAlerter alertFamilyJoinRedPackViewWithViewModel:alertModel];
    __weak typeof(alerter) weakAlerter = alerter;
    WeakSelf(self)
    alertModel.closeHandler = ^{
        [weakAlerter hide];
    };
    alertModel.joinHandler = ^(BOOL canGetRedPackAfterJoin, NSString * _Nullable error) {
        [weakAlerter hide];
        if (error) {
            MWToast.show(error);
            return;
        }
        if (canGetRedPackAfterJoin) {
            [weakself joinFamilyWithCell:cell item:item reason:[NSString stringWithFormat:@"我是%@，希望能够加入你们的家族",MWCache.user.nickname]];
        } else {
            [MWAlerter alertTitle:@"提示" msg:@"当前红包暂时不可用，是否继续加入家族？" leftTitle:@"取消" leftAction:^(MWAlerter *alerter) {
                
            } rightTitle:@"继续申请加入" rightAction:^(MWAlerter *alerter) {
                [weakself joinFamilyWithCell:cell item:item reason:[NSString stringWithFormat:@"我是%@，希望能够加入你们的家族",MWCache.user.nickname]];
            } hideWhenTouchOutside:YES];
        }
    };
    self.redPackAlerter = alerter;
}

#pragma mark- initUI
//ui设置
- (void)setupView {

    //有头部的
    _tableView = [[AFPageTableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    _tableView.backgroundColor = GCColor_Background;
    _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _tableView.delegate = self;
    _tableView.dataSource = self;
    [self.view addSubview:_tableView];
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.offset(0);
        make.bottom.offset(0);
    }];
    _tableView.estimatedRowHeight = 60;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    [self setExtraCellLineHidden:_tableView];
    
    WeakSelf(self);
    [self.tableView attachRefreshHeaderBlock:^{
        StrongSelf(self);
        [self setupDataIsNext:NO];
    }];
    
//    [self.tableView attachRefreshFooterBlock:^{
//        StrongSelf(self);
//        [self setupDataIsNext:YES];
//    }];
    
    self.tableView.updatePageStateWhenReload = YES;
       self.tableView.makePageState(MWPageStateEmptyData).image([GCModuleService imageNamed:@"pagestate_emptyGray"]).offset(CGPointMake(0, -80))
           .btnAction(^(MWPageState state) {
               
           });
       // 设置无网络界面
       self.tableView.makePageState(MWPageStateNetworkUnreachable)
           .btnAction(^(MWPageState state) {
               StrongSelf(self);
               [self setupDataIsNext:NO];
           });
    
}

#pragma mark -TableView DataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *CellIdentifier = @"GCChatRoomCell";
    
    QX9_GCFamilyItemCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        
        cell = [[QX9_GCFamilyItemCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
    }
    
    [cell setCellData:self.dataArr[indexPath.row]];
    
    WeakSelf(self);
    WeakSelf(cell);
   
    [cell setGoJoinBlk:^(GCChatSquareItem * _Nonnull item) {
        BOOL hasRedPack = item.reward && item.reward.status == GCFamilyJoinRewardStatusOpen;
        if (hasRedPack) {
            [weakself showJoinRedPackAlerter:item cell:weakcell];
            return;
        }
        
        if (MWCache.user.family.familyId > 0) {
            MWToast.show(@"你已有家族");
            return;
        }
        
        [weakself joinFamilyWithCell:weakcell item:item reason:nil];
    }];
    
    [cell setJoinFamilySuccess:^{
        !weakself.joinFamilySuccess ?: weakself.joinFamilySuccess();
    }];
    
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryType = UITableViewCellAccessoryNone;
    return cell;
    
}


/// 加入家族
- (void)joinFamilyWithCell:(QX9_GCFamilyItemCell_MY7 *)cell item:(GCChatSquareItem *)item reason:(NSString *)reason {
    WeakSelf(self)
    [[[self.api makeDataClass:[GCFamilyPermission class]] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            GCFamilyPermission *model = response.data;
            [weakself joinPermissionCheck:model familyItem:item cell:cell reason:reason];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] getFamilyPermissionWithFamilyId:item.family.familyId];
}

/// cell加入家族按钮 操作， 验证权限 提交申请
/// @param model 权限
/// @param familyItem 家族信息
- (void)joinPermissionCheck:(GCFamilyPermission *)model familyItem:(GCChatSquareItem *)familyItem cell:(QX9_GCFamilyItemCell_MY7 *)cell reason:(NSString *)reason {
    
    if (model.anyone) {
        
        if (model.audit) { //需要条件
            if (reason.length) {
                [self joinRq:familyItem.family.familyId reason:reason cell:cell];
            } else {
                [self showApplyWithFamilyItem:familyItem cell:cell];
            }
            
        } else {
            //不需要条件 直接加入
            [self joinRq:familyItem.family.familyId reason:nil cell:cell];
        }
        
    } else {
        
        
        //判断权限
        BOOL isMan = (MWCache.user.gender == GCGenderTypeMale)?YES:NO;
      
        BOOL enablePermission = isMan?(MWCache.user.wealth.level >= model.joinCondition.maleLevel):(MWCache.user.charm.level >= model.joinCondition.femaleLevel);
        if (enablePermission) {
            
            if (model.audit) {
                if (reason.length) {
                    [self joinRq:familyItem.family.familyId reason:reason cell:cell];
                } else {
                    [self showApplyWithFamilyItem:familyItem cell:cell];
                }
            } else {
                
                //不需要条件 直接加入
                [self joinRq:familyItem.family.familyId reason:nil cell:cell];
            }
           
            
        } else {

            [self showCheckAddition:model familyItem:familyItem cell:cell];

        }
        
        
        
    }
}

/// 申请弹窗
- (void)showApplyWithFamilyItem:(GCChatSquareItem *)familyItem cell:(QX9_GCFamilyItemCell_MY7 *)cell {
    //有权限提交申请
    UITextView * applyTf = [UITextView new];
    applyTf.showsHorizontalScrollIndicator = NO;
    applyTf.delegate = self;
    applyTf.text =  [NSString stringWithFormat:@"我是%@，希望能够加入你们的家族",MWCache.user.nickname];
    applyTf.backgroundColor = GCColor_Background;
    applyTf.frame = CGRectMake(0, 0, Screen_W, 100);
    applyTf.layer.cornerRadius = 5;
    applyTf.clipsToBounds = YES;
    
    [MWAlerter alertFamilyWithTitle:@"申请理由" des:nil cusCenterView:applyTf sureBtnText:@"申请加入" closeAction:^(UIView *cusCenterView) {
        
        UITextView * tf = (UITextView *)cusCenterView;
        [self joinRq:familyItem.family.familyId reason:tf.text cell:cell];
    }];
}


/// 权限判断 推荐
- (void)showCheckAddition:(GCFamilyPermission *)model familyItem:(GCChatSquareItem *)familyItem cell:(QX9_GCFamilyItemCell_MY7 *)cell {
    
    BOOL isMan = (MWCache.user.gender == GCGenderTypeMale)?YES:NO;
    NSString *msg = @"";
    if(isMan) {
        msg =  [NSString stringWithFormat:@"该家族设置了土豪等级%lld级以上才可加入，再看看其他家族吧", model.joinCondition.maleLevel];
    } else {
        msg =  [NSString stringWithFormat:@"该家族设置了魅力等级%lld级以上才可加入，再看看其他家族吧", model.joinCondition.femaleLevel];
    }
    
    // 申请失败获取推荐的数据
    [GCIMModuleService alertFamilyRecommendNoDataBlk:^{
        
        //获取推荐 无数据
        [MWAlerter alertTitle:@"温馨提示" msg:msg leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
            
            
        } hideWhenTouchOutside:YES];
        
    } title:@"提示" des:msg];
}

/// 加入请求
/// @param familyId 家族id
/// @param reason 理由
- (void)joinRq:(int64_t)familyId reason:(NSString *)reason cell:(QX9_GCFamilyItemCell_MY7 *)cell {
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            
            MWToast.showMsg(@"申请已提交");
            
            //已加入
            GCFamilyApplyStatus status = (GCFamilyApplyStatus)[response.data[@"status"] intValue];
            if (cell) {
                [cell setCellApplyStatus:status];
            } else {
                if (status == GCFamilyApplyStatusAccept) {
                    !weakself.joinFamilySuccess ?: weakself.joinFamilySuccess();
                }
            }
        } else {
            MWToast.showMsg(response.msg);
        }
    }] applyJoinFamilyWithFamilyId:familyId reason:reason];
}

#pragma mark TableView Delegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    NSString * tabItemName = @"";
    switch (self.type) {
        case GCSubFamilyTypeSameCity:{
            tabItemName = @"同城";
        }
            break;
        case GCSubFamilyTypeNearby:{
            tabItemName = @"附近";
        }
            break;
        case GCSubFamilyTypeDayRank:{
            tabItemName = @"日榜";
        }
            break;
        case GCSubFamilyTypeWeekRank:{
            tabItemName = @"周榜";
        }
            break;
        case GCSubFamilyTypeAll : {
            tabItemName = @"全部";
        }
            break;
        default:
            break;
    }
    
    //聊天室详情
    GCChatSquareItem * item = self.dataArr[indexPath.row];
    QX9_GCChatRoomDetaillViewController_MY7 * vc = [[QX9_GCChatRoomDetaillViewController_MY7 alloc] initWithChatRoomId:item.family.familyId];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)setExtraCellLineHidden: (UITableView *)tableView{
    //隐藏多余的cell分割线
    UIView *view =[ [UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
}



- (__kindof UIScrollView *)childScrollViewForPageClient:(AFPageClient *)pageClient {
    return self.tableView;
}
#pragma mark- UITextViewDelegate
- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)string {
 
    //敲删除键
    if ([string length]==0) {
        return YES;
    }
    

    //字数限制
    int limitNum = 100;
    
    if ([NSString getStringLengthWithString:textView.text]>=limitNum) {
        MWToast.showMsg(@"最多只能输入100个字");
        return NO;
    }
        
    
    //获得当前输入框内的字符串
    NSMutableString *fieldText=[NSMutableString stringWithString:textView.text];
    [fieldText replaceCharactersInRange:range withString:string];
     //黏贴 截图内容
    NSString *finalText=[fieldText copy];
    if ([NSString getStringLengthWithString:finalText]>=limitNum) {
        
        textView.text = [NSString subStringWithEmoji:finalText limitLength:limitNum];
        return NO;
    }
    return YES;
}

#pragma mark- Event

#pragma mark- Setting Getting
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

@end

