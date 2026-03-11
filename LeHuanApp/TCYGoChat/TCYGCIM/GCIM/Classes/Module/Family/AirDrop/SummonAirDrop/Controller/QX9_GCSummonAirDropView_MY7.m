//
//  GCSummonAirDropView.m
//  GCIM
//
//  Created by 与非 on 2022/3/22.
//

#import "QX9_GCSummonAirDropView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/UIButton+Extension.h>
#import <GCPublic/QX9_GCCustomPopView_MY7.h>

#import "QX9_GCAirDropCell_MY7.h"

#import <GCPublic/GCDataSource.h>
#import "QX9_GCAirdropDataManager_MY7.h"
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>

@interface QX9_GCSummonAirDropView_MY7 () <UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, weak) QX9_GCCustomPopView_MY7 * popView;

@property (nonatomic, strong) UITableView * tableView;
@property (nonatomic, strong) NSArray <GCAirdropItem *> * dataArr;

/// 群组id
@property (nonatomic, assign) int64_t groupId;
/// 选中的空投项
@property (nonatomic, strong) GCAirdropItem * selItem;

/// 是否延迟5分钟后才可领取 default YES
@property (nonatomic, assign) BOOL delay;

@end

@implementation QX9_GCSummonAirDropView_MY7
#pragma mark-

/// 获取空投数据
+ (void)getAirdropList:(void(^)(NSArray <GCAirdropItem *> * list))complete {
    
    [[[[GCApi new] makeDataClass:[GCAirdropModel class]] makeCompletionHandler:^(MWResponseModel *response) {
                
        if (response.isSuccess) {
            
            GCAirdropModel * model = response.data;
            [QX9_GCAirdropDataManager_MY7 updateWithArr:model.items];
            !complete?:complete([QX9_GCAirdropDataManager_MY7 getAirdropList]);
            
            MWCache.lastAirdropSyncTime = model.LastSyncTime;
        } else {
            
            !complete?:complete([QX9_GCAirdropDataManager_MY7 getAirdropList]);
        }
    
    }] getAirdropListWithLastTime:MWCache.lastAirdropSyncTime];
    
}
+ (void)showInVC:(UIViewController *)vc groupId:(int64_t)groupId {
    
    [self getAirdropList:^(NSArray <GCAirdropItem *> *list) {
        
        
        QX9_GCSummonAirDropView_MY7 * showView = [[QX9_GCSummonAirDropView_MY7 alloc] initUniqueInstance];
        showView.groupId = groupId;
        QX9_GCCustomPopView_MY7 *popView = [QX9_GCCustomPopView_MY7 popViewWithContainer:showView];
        popView.backgroundColor = [UIColor clearColor];
        popView.canDrag = YES;
    //    __weak typeof(showView) weakShowView = showView;
        
        [popView dismissCompleteWithBlk:^{
            
         
        }];
        if (!vc) {
            UIWindow * window = [UIApplication sharedApplication].delegate.window;
            [popView showToView:window];
        } else {
            
            [popView showToView:vc.view];
            
        }
        showView.popView = popView;
        [showView reloadDataWithArr:list];
        
    }];
    
}


#pragma mark-
-(instancetype)initUniqueInstance {
    self = [super init];
    self.frame = CGRectMake(0, 0, Screen_W,Screen_W);
    self.backgroundColor = [UIColor whiteColor];
    self.layer.cornerRadius = 16;
    self.clipsToBounds = YES;
    
    self.selItem = nil;
    self.delay = YES;
   
    [self configSubViews];

    
    return self;
}

#pragma mark - 配置UI
- (void)configSubViews {
    
    CAGradientLayer *gradientLayer = [CAGradientLayer layer];
    gradientLayer.startPoint = CGPointMake(0.5, 0);
    gradientLayer.endPoint = CGPointMake(0.5, 1);
    gradientLayer.frame = self.bounds;
    gradientLayer.colors = [NSArray arrayWithObjects: (id)GCColorFromString(@"#E2F0FF").CGColor,(id)GCColorFromString(@"#F2F8FA").CGColor, nil];
    [self.layer insertSublayer:gradientLayer atIndex:0];
    
    UIImageView * headIconV = [UIImageView new];
    headIconV.image = [GCIMModuleService imageNamed:@"im_chat_airdrop_image"];
    [self addSubview:headIconV];
    [headIconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-0);
        make.top.offset(-2);
    }];
    
    UILabel * desLab = [UILabel new];
    desLab.textColor = GCColor_Text1;
    desLab.font = GCFont_Semibold(14);
    desLab.text = @"召唤空投";
    [self addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(20);
        make.top.offset(16);
    }];
    
    //按钮
    UIButton * helpBtn = [UIButton new];
    [helpBtn setImage:[GCIMModuleService imageNamed:@"im_chat_airdrop_help"] forState:UIControlStateNormal];
    [self addSubview:helpBtn];
    [helpBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(16);
        make.centerY.equalTo(desLab);
        make.left.equalTo(desLab.mas_right).offset(4);
    }];
    [helpBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        //帮助
        [self helpAction];
    }];
    
    //按钮
    UIButton * timeBtn = [UIButton new];
    [timeBtn setBackgroundImage:[UIImage imageWithColor:[UIColor colorWithWhite:1 alpha:0.7]] forState:UIControlStateNormal];
    [timeBtn setTitle:@"5分钟后可抢" forState:UIControlStateNormal];
    [timeBtn setImage:[GCIMModuleService imageNamed:@"im_chat_rightArrow"] forState:UIControlStateNormal];
    timeBtn.titleLabel.font = GCFont_Regular(12);
    [timeBtn setTitleColor:GCColor_Text4 forState:UIControlStateNormal];
    [timeBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleRight imageTitleSpace:0];
    
    __weak typeof(timeBtn) weakTimeBtn = timeBtn;
    [timeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
       //时间选择
        [self timeSelActionWithBtn:weakTimeBtn];
        
    }];
    [self addSubview:timeBtn];
    [timeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-20);
        make.centerY.equalTo(desLab);
        make.height.mas_equalTo(18);
    }];
    timeBtn.layer.cornerRadius = 9;
    timeBtn.clipsToBounds = YES;
    timeBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 8, 0, 8);
    
    // 召唤空投按钮
    UIButton * submitBtn = [UIButton new];
    [submitBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
  
    NSArray *colors = @[GCColorFromStringA(@"#2C7AEF", 1.0),GCColorFromStringA(@"#992CEF", 1.0)];
    [submitBtn setBackgroundImage:[UIImage mwui_imageWithGradientColors:colors type:MWUIImageGradientTypeHorizontal locations:nil size:CGSizeMake(Screen_W, 50) cornerRadiusArray:@[@10,@10,@10,@10]] forState:UIControlStateNormal];
    submitBtn.titleLabel.font = GCFont_Regular(16);
    
    [submitBtn setTitle:@"召唤空投" forState:UIControlStateNormal];
    
    submitBtn.layer.cornerRadius = 10;
    submitBtn.clipsToBounds = YES;
    
    [self addSubview:submitBtn];
    [submitBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.height.mas_equalTo(50);
        make.bottom.offset(-10 - SafeArea_H);
    }];
    
    [submitBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
       //发空投
        [self sendAirdropAction];
    }];
    
    [self addSubview:self.tableView];
    self.tableView.rowHeight = 70;
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(48);
        make.bottom.equalTo(submitBtn.mas_top).offset(-10);
        make.left.right.offset(0);
    }];
    
    
}

#pragma mark- Event

/// 发空投
- (void)sendAirdropAction {
    
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        
        if (response.isSuccess) {
            
            [weakself.popView dismiss];
            
        } else {
            if (response.code == GCResponseCodeFailedLackCoin ||
                response.code == GCResponseCodeFailedLackCoinTotal) {
                NSString *frontSource = @"发空投";
                
                [MWAlerter alertBalanceNotEnoughWithFrontPage:frontSource isFake:response.code == GCResponseCodeFailedLackCoinTotal];
                
                return;
            } else if (response.code == GCResponseCodeFailedAirdropOff) {
                //空投已下架
                [self.class getAirdropList:^(NSArray <GCAirdropItem *> *list) {
                    
                    weakself.selItem.status = GCAirdropStatusOff;
                    [QX9_GCAirdropDataManager_MY7 updateWithArr:@[self.selItem]];
                    [QX9_GCAirdropDataManager_MY7 updateWithArr:list];
                    [weakself reloadDataWithArr:list];
                    
                }];
                
                dispatch_async(dispatch_get_main_queue() , ^{
                    MWToast.showMsg(response.msg);
                });
                
                return;
            }
            MWToast.showMsg(response.msg);
        }
            
    }] sendAirdropWithId:self.selItem.airdropId targetId:self.groupId delay:self.delay];
}

/// 帮助
- (void)helpAction {
    UIViewController * vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getHelpUrlWithType:GCMineHelpTypeMore questionId:47]];
    [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
}

/// 空投发送时间 选择
/// @param btn 按钮
- (void)timeSelActionWithBtn:(UIButton *)btn {
    
    MWAlerterMaker * maker = [MWAlerterMaker alertSheetTitle:@"空投发放" items:@[@"5分钟后可抢",@"立即可抢"] itemAction:^(MWAlerter *alerter, NSInteger index) {
        
        if (index == 0) {
            [btn setTitle:@"5分钟后可抢" forState:UIControlStateNormal];
            self.delay = YES;
        }
        else if (index == 1) {
            [btn setTitle:@"立即可抢" forState:UIControlStateNormal];
            self.delay = NO;
        }
        [btn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleRight imageTitleSpace:0];

    }];
    maker.style.bottomTitle = @"";
    maker.style.backgroundColor = [UIColor colorWithWhite:0 alpha:0.1];
    [MWAlerter alertMaker:maker];
}

#pragma mark - UITableViewDelegate
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCAirDropCell_MY7 *cell = [self.tableView dequeueReusableCellWithIdentifier:@"GCAirDropCell"];
    if (!cell) {
        cell = [[QX9_GCAirDropCell_MY7 alloc] initWithStyle:(UITableViewCellStyleDefault) reuseIdentifier:@"GCAirDropCell"];
    }
    [cell setCellData:self.dataArr[indexPath.row]];
    
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    self.selItem = self.dataArr[indexPath.row];
    
}

#pragma make- Data

/// 装载数据
/// @param arr 数据
- (void)reloadDataWithArr:(NSArray *)arr {
    self.dataArr = [NSArray arrayWithArray:arr];
    [self.tableView reloadData];
    
    //默认选中第一个
    if (self.dataArr.count) {
        NSIndexPath * defaultIndex = [NSIndexPath indexPathForRow:0 inSection:0];
        [self.tableView selectRowAtIndexPath:defaultIndex animated:YES scrollPosition:UITableViewScrollPositionNone];
        [self tableView:self.tableView didSelectRowAtIndexPath:defaultIndex];
    }
}

#pragma mark- Getting
- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.delegate = self;
        _tableView.dataSource  = self;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.backgroundColor = [UIColor clearColor];
        
        self.tableView.estimatedRowHeight = 70;
        self.tableView.rowHeight = UITableViewAutomaticDimension;
    }
    return _tableView;
}
    

- (NSArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSArray alloc] init];
    }
    return _dataArr;
}

@end
