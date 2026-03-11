//
//  QX9_GCKnapsackAllViewController_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/7/11.
//

#import "QX9_GCKnapsackAllViewController_MY7.h"
#import "QX9_GCKnapsackItemCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "TCYGCApi+Mine.h"
#import "QX9_GCKnapsackCommonModel_MY7.h"
#import "QX9_GCOpenTreasureBoxView_MY7.h"
#import "AttributedStringCommon.h"
#import "QX9_GCKnapsackCell_MY7.h"


@interface QX9_GCKnapsackAllViewController_MY7 ()


@property (nonatomic, strong) NSMutableArray *datas;

@end

@implementation QX9_GCKnapsackAllViewController_MY7

- (void)dealloc
{
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self setUpUI];
    [self requestData];
    [self addNotification];
    self.view.backgroundColor = UIColor.whiteColor;
}

- (void)setUpUI
{
    UIView *headerView = UIView.new;
    headerView.backgroundColor = UIColor.clearColor;
    
    headerView.frame = CGRectMake(0, 0, Screen_W, 16);
    self.tableView.tableHeaderView = headerView;
    
   // self.tableView.frame = CGRectMake(0, 0, Screen_W, Screen_H-NaviBar_H-90);
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    [self.tableView registerClass:QX9_GCKnapsackCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCKnapsackCell_MY7.class)];
    
    self.tableView.backgroundColor = [UIColor clearColor];
    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.makePageState(MWPageStateEmptyData).image([GCModuleService imageNamed:@"pagestate_emptyGray"]).title(@"空空如也").titleColor(GCColorFromString(@"#DBDBDD")).font(GCFont_Regular(14)).backgroundColor([UIColor clearColor]);
    
    WeakSelf(self)
    self.tableView.makePageState(MWPageStateNetworkUnreachable)
            .btnAction(^(MWPageState state) {
                StrongSelf(self);
                [self requestData];
        });
    
    [self.tableView attachRefreshHeaderBlock:^{
        StrongSelf(self);
        [self requestData];
    }];


}

#pragma mark -获取数据

- (void)requestData
{
    WeakSelf(self)
    [[[self.api makeDataClass:QX9_GCKnapsackResponseData_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self)
        [self.tableView.mj_header endRefreshing];
        if(!response.isSuccess){
            return;
        }
        
        [self.datas removeAllObjects];
        
        QX9_GCKnapsackResponseData_MY7 *data = (QX9_GCKnapsackResponseData_MY7*) response.data;
        if(data.item.count){
            [self.datas addObjectsFromArray:data.item];
        }
        [self.tableView reloadData];
    
    }]getMyAllKnapsackDatas];
}

#pragma mark - notification

- (void)addNotification
{
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(openTreasureNotification) name:GCNotification_OpenTreasureBoxSuccess object:nil];
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(useDecorationSuccess) name:GCNotification_UseDecorationSuccess object:nil];
}

- (void)openTreasureNotification
{
    [self requestData];
}

- (void)useDecorationSuccess
{
    [self requestData];
}

#pragma mark - Getter


- (NSMutableArray *)datas
{
    if(!_datas){
        _datas = [[NSMutableArray alloc] init];
    }
    return _datas;
}

#pragma mark - UITableViewDelegate


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.datas.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    QX9_GCKnapsackCommonModel_MY7 *item = self.datas[indexPath.row];
    if (!item) {
        return UITableViewCell.new;
    }
    QX9_GCKnapsackCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCKnapsackCell_MY7.class) forIndexPath:indexPath];
    [cell updateCommonItem:item];
   
    WeakSelf(self);
    cell.helpHandler = ^(id  _Nonnull model) {
        
        [weakself helpActions:model];
    };
    
    cell.rightBtnHandler = ^(id  _Nonnull model) {
        [weakself rightBtnCommonActions:model];
    };
    
  //  [cell updateItem:item];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 86 +6;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}




- (void)rightBtnCommonActions:(id)model
{
    if ([model isKindOfClass:QX9_GCKnapsackPropModel_MY7.class]) {
        //[self openTreasureBox:model];
        
        QX9_GCKnapsackPropModel_MY7 *prop = (QX9_GCKnapsackPropModel_MY7 *)model;
        
        if (prop.kind == GCKnapsackPropType_Box) {
            [self openTreasureBox:model];
        }else{
            [self handlerFreeCard:model];
        }
    }else if ([model isKindOfClass:QX9_GCKnapsackDecorationModel_MY7.class]){
        [self requestUseDecoration:model];
    }
}


#pragma mark - 装扮

- (void)requestUseDecoration:(QX9_GCKnapsackDecorationModel_MY7 *)model
{
   // WeakSelf(self);
    [[[self.api makeHudOption:MWProgressHudOptionOnlyMessage] makeCompletionHandler:^(MWResponseModel *response) {
        
        if(!response.isSuccess){
            return;
        }
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_UseDecorationSuccess object:nil];
        
    }]useDecoration:model.decorationId kind:model.kind];
}


#pragma mark - 开宝箱

- (void)requestOpenTreasure
{
    WeakSelf(self)
    [[[self.api makeDataClass:QX9_GCKnapsackGiftModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self)
        if(!response.isSuccess){
            return;
        }
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_OpenTreasureBoxSuccess object:nil];
        
        QX9_GCKnapsackGiftModel_MY7 *latest = (QX9_GCKnapsackGiftModel_MY7 *)response.data;
        [self showAgainOpenTreasureBox:latest];
    }]openTreasureBox];
    

}

- (void)showAgainOpenTreasureBox:(QX9_GCKnapsackGiftModel_MY7 *)latest
{
    NSMutableAttributedString *as = [AttributedStringCommon textAttributedString:@"恭喜获得" font:GCFont_Regular(14) textColor:GCColor_Text3 scale:NO];
    NSMutableAttributedString *as1 = [AttributedStringCommon textAttributedString:latest.name ?: @"" font:GCFont_Regular(14) textColor:UIColor.redColor scale:NO];
    NSString *as2String = [NSString stringWithFormat:@"礼物%@件\n快去背包礼物栏查看吧",@(latest.num)];
    NSMutableAttributedString *as2 = [AttributedStringCommon textAttributedString:as2String font:GCFont_Regular(14) textColor:GCColor_Text3 scale:NO];
    [as appendAttributedString:as1];
    [as appendAttributedString:as2];
    
    NSString *title = (latest.unOpen > 0) ? @"继续开箱" : @"我知道了";
    
    UIImage *dismissImage = [GCModuleService imageNamed:@"icon_x_black"];

    [MWAlerter alertTitle:@"温馨提示" msg:as leftTitle:nil leftAction:nil rightTitle:title dismissImage:dismissImage dismissBtnStyle:1 rightAction:^(MWAlerter *alerter) {
        
        if(latest.unOpen > 0){
            [self requestOpenTreasure];
        }
    } hideWhenTouchOutside:NO];
}

- (void)openTreasureBox:(QX9_GCKnapsackPropModel_MY7 *)model
{
    QX9_GCOpenTreasureBoxView_MY7 * alertV = [[QX9_GCOpenTreasureBoxView_MY7 alloc] init];
    [alertV updateData:model.icon];
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:NO];
    MWAlerter *alert = [MWAlerter alertMaker:maker];
    WeakSelf(self)
    alertV.bottomHandler = ^(NSInteger index) {
        if(index == 1){
            [weakself requestOpenTreasure];
        }
        [alert hide];
    };

}

- (void)handlerFreeCard:(QX9_GCKnapsackPropModel_MY7 *)model
{
    switch (model.kind) {
        case GCKnapsackPropType_ChatCard:
        {
            [GCIMModuleService selectIMHomeVc];
        }
            break;
        case GCKnapsackPropType_VideoCard:
        {
            [GCRtcModuleService startVideoMatch];
        }
            break;
        case GCKnapsackPropType_VoiceCard:{
            [GCRtcModuleService startAudioMatch];
        }
            break;
            
        default:
            break;
    }
}


- (void)helpActions:(QX9_GCKnapsackPropModel_MY7 *)model
{
    
    NSString *msg = nil;
    
    if(model.kind == GCKnapsackPropType_VideoCard){
        msg = @"1、一次视频通话只能使用一张视频卡，一张视频卡可免费视频一分钟\n\n2、视频卡一天只能对同一位女神使用不超过3张，使用3张后，就不可对该位女神再次使用，但仍可以对其它女神使用视频卡\n\n3、背包内有视频卡，视频通话优先消耗视频卡";
    }else if(model.kind == GCKnapsackPropType_ChatCard){
        msg = @"1、一条消息消耗一张聊天卡\n\n2、聊天卡一天只能对同一位女神使用不超过5张，使用5张后，发送消息正常消耗金币，但仍可以可以使用聊天卡给其它女神发送信息\n\n3、背包内有聊天卡优先消耗聊天卡";
    }else if(model.kind == GCKnapsackPropType_VoiceCard){
        msg = @"1、一次语音通话只能使用一张语音卡，一张语音卡可免费语音一分钟\n\n2、语音卡一天只能对同一位女神使用不超过3张，使用3张后，就不可对该位女神再次使用，但仍可以对其它女神使用语音卡\n\n3、背包内有语音卡，语音通话优先消耗语音卡";
    }
    
    if(!msg) return;
    
    NSMutableAttributedString *as = [AttributedStringCommon textAttributedString:msg font:GCFont(14) textColor:GCColor_Text4 alignment:NSTextAlignmentLeft lineSpace:4];
    
    [MWAlerter alertTitle:@"使用说明" msg:as leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
       
    } hideWhenTouchOutside:NO];
}

@end
