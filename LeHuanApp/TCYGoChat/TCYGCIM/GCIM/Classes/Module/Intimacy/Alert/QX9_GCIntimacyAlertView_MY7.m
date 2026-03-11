//
//  QX9_GCIntimacyAlertView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/11/30.
//

#import "QX9_GCIntimacyAlertView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCApi+IM.h>
#import "QX9_GCIntimacyLevelTableViewCell_MY7.h"
#import "QX9_GCIntimacyHeaderView_MY7.h"
#import "QX9_GCIntimacyModel_MY7.h"
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>

@interface QX9_GCIntimacyAlertView_MY7 ()<UITableViewDelegate,UITableViewDataSource>

/** 头部 */
@property (nonatomic, strong) QX9_GCIntimacyHeaderView_MY7       *headerView;

/** 数据源 */
@property (nonatomic, strong) QX9_GCIntimacyModel_MY7 *data;

/** 返回按钮 */
@property (nonatomic, strong) UIButton *backBtn;

@property (nonatomic, strong) UITableView *tableView;

@property (nonatomic ,assign)int64_t targetId;


@end

@implementation QX9_GCIntimacyAlertView_MY7


- (instancetype)initWithTargetId:(int64_t)targetId
{
    self = [super init];
    if(self){
        _targetId = targetId;
        self.backgroundColor = [UIColor whiteColor];
        self.frame = CGRectMake(0, 0,Screen_W, Screen_H/2.0f + NaviBar_H);
        [self configSubViews];
        [self getIntimacyData];
    }
    return self;
}


#pragma mark - getter
- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:(CGRectMake(0, NaviBar_H, Screen_W, self.bounds.size.height - NaviBar_H)) style:UITableViewStylePlain];
        _tableView.separatorColor = GCColor_Line;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.sectionHeaderHeight = 0.001;
        _tableView.sectionFooterHeight = 0.001;
        _tableView.showsVerticalScrollIndicator = NO;
        [self addSubview:_tableView];
        _tableView.tableFooterView = [UIView new];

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

#pragma mark - 配置UI
- (void)configSubViews {
   
    UIImageView *bgImgView = [[UIImageView alloc] initWithImage:[GCIMModuleService imageNamed:@"intimacy_bg"]];
    bgImgView.frame = self.bounds;
    [self insertSubview:bgImgView atIndex:0];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.frame = CGRectMake(0, 0, UIScreen.mainScreen.bounds.size.width, self.bounds.size.height - (4+SafeArea_H+30));
    self.tableView.contentInset = UIEdgeInsetsMake(StatusBar_H+20, 0, 0, 0);
    self.tableView.scrollIndicatorInsets = self.tableView.contentInset;
    [self addSubview:self.backBtn];
    [self.backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.offset(-(4+SafeArea_H));
        make.centerX.offset(0);
        make.width.equalTo(@(100));
    }];
}

- (void)help:(UIButton *)sender {
    NSString *url = [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeIntimacyDesc];
    UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:url?:self.data.intimacyInstructionUrl];
    [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
    [self hiddenAlert];
}

#pragma mark - 数据
- (void)getIntimacyData {
    WeakSelf(self)
    [[[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
        NSLog(@"model = %@",response.data);
        weakself.data = [QX9_GCIntimacyModel_MY7 yy_modelWithJSON:response.data];
        [weakself.tableView reloadData];
        weakself.tableView.tableHeaderView = weakself.headerView;
        [weakself.headerView attachData:weakself.data];
    }] makeFailureHandler:^(MWResponseModel *response) {
        MWToast.showMsg(response.msg);
    }] getIntimacyInfoListWithTargetId:self.targetId];
}


#pragma mark - UITableViewDelegate
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.data.intimacyLevelConfigs.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCIntimacyLevelTableViewCell_MY7 *cell = [self.tableView dequeueReusableCellWithIdentifier:@"GCIntimacyLevelTableViewCell"];
    if (!cell) {
        cell = [[QX9_GCIntimacyLevelTableViewCell_MY7 alloc] initWithStyle:(UITableViewCellStyleDefault) reuseIdentifier:@"GCIntimacyLevelTableViewCell"];
    }
    [cell attachData:self.data.intimacyLevelConfigs[indexPath.row] level:self.data.intimacyLevel atIndexPath:indexPath];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
   // return 36+9;
    
    return 46+9;
}

#pragma mark - Getter
/// 头部
- (QX9_GCIntimacyHeaderView_MY7 *)headerView {
    if (!_headerView) {
        _headerView = [[QX9_GCIntimacyHeaderView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 89)];
        [_headerView.helpBtn addTarget:self action:@selector(help:) forControlEvents:(UIControlEventTouchUpInside)];
    }
    return _headerView;
}

- (UIButton *)backBtn {
    if (!_backBtn) {
        _backBtn = [[[[[UIButton buttonWithType:(UIButtonTypeCustom)] makeImage:[GCIMModuleService imageNamed:@"intimacy_triangle"]] makeTitle:@" 收起"] makeTitleFont:GCFont_Medium(13)] makeTitleColor:[UIColor colorWithHexString:@"68244A"]];
        WeakSelf(self);
        [_backBtn handleControlEvent:(UIControlEventTouchUpInside) withBlock:^{
           // [GoChat.currentVc.navigationController popViewControllerAnimated:YES];
            [weakself hiddenAlert];
        }];
    }
    return _backBtn;
}

- (void)hiddenAlert
{
    [MWAlerter hideAlerterId:GCAlerterId_IntimacyLevelAlert];
}

+ (void)showAlertViewWithTargetId:(int64_t)targetId
{
    QX9_GCIntimacyAlertView_MY7 *alertView =  [[QX9_GCIntimacyAlertView_MY7 alloc] initWithTargetId:targetId];
    alertView.y = - Screen_H;
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertView alertOption:(MWAlerterOptionTop) hideWhenTouchOutside:YES];
    maker.alerterId = GCAlerterId_IntimacyLevelAlert;
    [MWAlerter alertMaker:maker];

    /*
     QX9_GCChatActivityAwardFloatView_MY7 *awardView = QX9_GCChatActivityAwardFloatView_MY7.new;
    awardView.frame = CGRectMake((Screen_W - 267)/2.0, NaviBar_H - 24, 267, 31);
    [awardView setAwardTextWithModel:self.chatVm.globalNotices.firstObject];
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:awardView alertOption:(MWAlerterOptionTop) hideWhenTouchOutside:NO];
    maker.style.offset = CGPointMake(0, NaviBar_H);
    maker.style.backgroundColor = nil;
    maker.style.animationDuration = 0.2;
    maker.responseTouchOutside = NO;
    GCMessage *msg = self.chatVm.globalNotices.firstObject;
    maker.alerterId = msg.msgId;
    maker.superView = self.viewController.view;
    [MWAlerter alertMaker:maker];
     */
}

@end
