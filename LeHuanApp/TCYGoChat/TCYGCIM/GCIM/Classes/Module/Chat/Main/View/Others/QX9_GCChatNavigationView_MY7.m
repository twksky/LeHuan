//
//  GCChatNavigationView.m
//  GCIM
//
//  Created by alfie on 2022/1/12.
//

#import "QX9_GCChatNavigationView_MY7.h"
#import <GCPublic/GCModuleService.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/MWDataSync+Extension.h>
#import <YYCategories/UIGestureRecognizer+YYAdd.h>
#import "QX9_GCFamilyRankListModel_MY7.h"
#import "QX9_GCPushTipView_MY7.h"
#import "QX9_GCOnlineLabelView_MY7.h"


@interface QX9_GCChatNavigationView_MY7 ()
@property (nonatomic, strong) UIButton *backBtn;
@property (nonatomic, strong) UIButton *moreBtn;
@property (nonatomic, strong) UIButton *audioRoomBtn;
@property (nonatomic, strong) UIButton *groupNameBtn;

@property (nonatomic, strong) UIView *centerView;
@property (nonatomic, strong) UILabel *labIntymacy;
@property (nonatomic, strong) UIImageView *rankImageView;

@property (nonatomic, strong) GCChatViewModel *chatVm;
@property (nonatomic, strong) QX9_GCPushTipView_MY7 *pushTipView;

@property (nonatomic, strong) GCMessage *refreshMsg;

@property (nonatomic, strong) QX9_GCOnlineLabelView_MY7* onlineLablelView;


/* 上一次的亲密度是否达到显示的条件,默认NO */
@property(nonatomic,assign)BOOL lastShowIntimacy;

@property (nonatomic, assign) int style;
@end

@implementation QX9_GCChatNavigationView_MY7

- (instancetype)initWithFrame:(CGRect)frame style:(int)style
{
    self = [super initWithFrame:frame];
    if (self) {
        _style = style;
        [self configBack];
        [self configCenterView];
//        [self addSubview:self.pushTipView];
        self.clipsToBounds = YES;
    }
    return self;
}

- (void)configBack {
    self.backBtn = [[UIButton alloc] initWithFrame:CGRectMake(20, StatusBar_H, 44, 44)];
    if (self.style == 1) {
        [self.backBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] forState:UIControlStateNormal];
    } else {
        [self.backBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_white"] forState:UIControlStateNormal];
    }
    [self.backBtn addTarget:self action:@selector(back:) forControlEvents:UIControlEventTouchUpInside];
    // 让按钮内部的所有内容左对齐
    self.backBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    [self addSubview:self.backBtn];
}


- (void)configCenterView {
    self.centerView = [UIView new];
    [self addSubview:self.centerView];
    [self.centerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(70);
        make.right.offset(-100);
        make.top.offset(0);
        make.height.mas_equalTo(NaviBar_H);
    }];
}

- (void)configTitleView:(GCUserModel *)user defaultTitle:(NSString *)title {
    
    /*
     * 亲密度达到3度，热聊tip
     */
//    if (user && user.intiLevel.exp >= MWCache.globalConfig.showIntimacy){
//        BOOL isMustShow = NO;
//        if (self.lastShowIntimacy == NO) {
//            isMustShow = YES;
//        }
//        if ([self.delegate respondsToSelector:@selector(showIntymacyTipViewWithIsShow:isMustShow:)]) {
//            [self.delegate showIntymacyTipViewWithIsShow:YES isMustShow:isMustShow];
//        }
//        self.lastShowIntimacy = YES;
//    }
//    else{
//        if ([self.delegate respondsToSelector:@selector(showIntymacyTipViewWithIsShow:isMustShow:)]) {
//            [self.delegate showIntymacyTipViewWithIsShow:NO isMustShow:NO];
//        }
//        self.lastShowIntimacy = NO;
//    }
    
    /*
     * 亲密度 红心
     */
    for (UIView *v in self.centerView.subviews) {
        if (v.tag >= 20000 && v.tag < 20200) {
            [v removeFromSuperview];
        }
    }
//    if (user && user.intiLevel.exp >= MWCache.globalConfig.showIntimacy &&  MWCache.userSetting.common.showIntimacy) {
    if (user && floorf(user.intiLevel.exp/100.0) >= 1 &&
        MWCache.userSetting.common.showIntimacy) {
        UIButton *leftHeadBtn = [UIButton new];
        leftHeadBtn.tag = 20000;
        leftHeadBtn.backgroundColor = UIColor.grayColor;
        [leftHeadBtn roundCornerRadius:16 borderWidth:0 borderColor:nil];
        [leftHeadBtn sd_setImageWithURL:[NSURL URLWithString:user.avatar] forState:UIControlStateNormal placeholderImage:PlaceholderImage_UserAvatar];
        leftHeadBtn.imageView.contentMode = UIViewContentModeScaleAspectFill;
        [self.centerView addSubview:leftHeadBtn];
        WeakSelf(self);
        [leftHeadBtn addBlockForControlEvents:UIControlEventTouchUpInside block:^(id  _Nonnull sender) {
            if ([weakself.delegate respondsToSelector:@selector(showUserDetaiView:)]) {
                [weakself.delegate showUserDetaiView:user];
            }
        }];
        
        UIButton *centerHeart = [UIButton new];
        centerHeart.tag = 20001;
        [centerHeart setImage:[GCIMModuleService imageNamed:@"im_chat_nav_heart1"] forState:UIControlStateNormal];
        [self.centerView addSubview:centerHeart];
        [centerHeart addBlockForControlEvents:UIControlEventTouchUpInside block:^(id  _Nonnull sender) {
            if ([weakself.delegate respondsToSelector:@selector(showIntymacyViewWithUser:)]) {
                [weakself.delegate showIntymacyViewWithUser:user];
            }
        }];
        
        UIButton *rightHeadBtn = [UIButton new];
        rightHeadBtn.backgroundColor = UIColor.grayColor;
        [rightHeadBtn sd_setImageWithURL:[NSURL URLWithString:MWCache.user.avatar] forState:UIControlStateNormal placeholderImage:PlaceholderImage_UserAvatar];
        rightHeadBtn.imageView.contentMode = UIViewContentModeScaleAspectFill;
        [rightHeadBtn roundCornerRadius:16 borderWidth:0 borderColor:nil];
        rightHeadBtn.tag = 20002;
        [self.centerView addSubview:rightHeadBtn];
        [rightHeadBtn addBlockForControlEvents:UIControlEventTouchUpInside block:^(id  _Nonnull sender) {
            if ([weakself.delegate respondsToSelector:@selector(showUserDetaiView:)]) {
                [weakself.delegate showUserDetaiView:MWCache.user];
            }
        }];
        
        //self.labIntymacy.text = [NSString stringWithFormat:@"亲密度：%.f",floorf(user.intiLevel.exp/100.0)];
        self.labIntymacy.text = [NSString stringWithFormat:@"亲密度:Lv.%@",@(user.intiLevel.level)];
        [self.labIntymacy mas_updateConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.mas_centerX).offset(-15);
            make.bottom.equalTo(self.centerView.mas_bottom).offset(-2);
        }];

        [centerHeart mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.mas_centerX);
            make.bottom.equalTo(self.centerView.mas_bottom).offset(-15);
            make.width.mas_equalTo(67);
            make.height.mas_equalTo(34);
        }];
        
        [leftHeadBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(centerHeart.mas_left).offset(-0);
            make.centerY.equalTo(centerHeart.mas_centerY).offset(-2);
            make.width.height.mas_equalTo(32);
        }];
        
        [rightHeadBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(centerHeart.mas_right).offset(0);
            make.centerY.equalTo(centerHeart.mas_centerY).offset(-2);
            make.width.height.mas_equalTo(32);
        }];
        
        CGFloat labelH = [self.onlineLablelView height];
        
        [self.onlineLablelView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.labIntymacy.mas_centerY);
            make.left.equalTo(self.labIntymacy.mas_right).offset(5);
            make.height.equalTo(@(labelH));
         
        }];
        
    } else {
        UILabel *labName = [[UILabel alloc] init];
//        labName.textColor = UIColor.whiteColor;
        labName.font = GCFont_Semibold(16);
        labName.textAlignment = NSTextAlignmentCenter;
        labName.text = user.disPlayName.length ? user.disPlayName : title;
        labName.textColor = user.getRedNameRights ? GCColor_Red : UIColor.whiteColor;
        if (self.style == 1) {
            labName.textColor = GCColor_Text1;
        }
        labName.tag = 20003;
        [self.centerView addSubview:labName];
        if (user) {
            labName.userInteractionEnabled = YES;
            WeakSelf(self);
            UITapGestureRecognizer *tapUserName = [[UITapGestureRecognizer alloc] initWithActionBlock:^(id  _Nonnull sender) {
                if ([weakself.delegate respondsToSelector:@selector(showUserDetaiView:)]) {
                    [weakself.delegate showUserDetaiView:user];
                }
            }];
            [labName addGestureRecognizer:tapUserName];
        }
        CGFloat centetY = 0;
        centetY = -6;
        if (user && floorf(user.intiLevel.exp/100.0) >= 1) {
            centetY = -6;
           // self.labIntymacy.text = [NSString stringWithFormat:@"亲密度：%.f",floorf(user.intiLevel.exp/100.0)];
            self.labIntymacy.text = [NSString stringWithFormat:@"亲密度:Lv.%@",@(user.intiLevel.level)];
        } else {
            self.labIntymacy.text = nil;
        }
        [labName mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.mas_centerX);
            //make.centerY.equalTo(self.backBtn.mas_centerY).offset(centetY);
            make.centerY.equalTo(self.backBtn.mas_centerY).offset(centetY);
            make.left.greaterThanOrEqualTo(self.backBtn.mas_right).offset(5);
            make.right.lessThanOrEqualTo(self.centerView.mas_right).offset(-5);
            make.height.mas_equalTo(22);
        }];
        
        CGFloat labelH = [self.onlineLablelView height];
        
        
        CGFloat labIntymacyCenterX = 0;
        if(self.labIntymacy.text == nil){
            
            [self.onlineLablelView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.centerX.equalTo(self.mas_centerX);
                make.bottom.equalTo(self.centerView.mas_bottom).offset(-2);
                make.height.equalTo(@(labelH));
            }];
        }else{
            labIntymacyCenterX = 15;
        }
        
        [self.labIntymacy mas_updateConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.mas_centerX).offset(-labIntymacyCenterX);
            make.bottom.equalTo(self.centerView.mas_bottom).offset(-5);
        }];
        
        if(labIntymacyCenterX > 0){
            [self.onlineLablelView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.labIntymacy.mas_right).offset(5);
                make.bottom.equalTo(self.centerView.mas_bottom).offset(-2);
                make.height.equalTo(@(labelH));
            }];
        }
        
    }
    if([self.chatVm.conversation isSystemConversation] ){
        self.onlineLablelView.hidden = YES;
       
    }else{
        [self queryUserOnline];
        self.onlineLablelView.hidden = NO;
    }
    
    
}

#pragma mark - lazy
- (UILabel *)labIntymacy {
    if (!_labIntymacy) {
        _labIntymacy = [[UILabel alloc] init];
        _labIntymacy.textColor = UIColor.whiteColor;
        _labIntymacy.font = GCFont_Regular(10);
        _labIntymacy.textAlignment = NSTextAlignmentCenter;
        [self.centerView addSubview:_labIntymacy];
        //通常不会太长，不设置左右边距
        [_labIntymacy mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.mas_centerX);
            make.bottom.equalTo(self.centerView.mas_bottom).offset(-5);
            make.height.mas_equalTo(12);
        }];

    }
    return _labIntymacy;
}

- (UIButton *)moreBtn {
    if (!_moreBtn) {
        _moreBtn = [[UIButton alloc] initWithFrame:CGRectMake(Screen_W - 44 - 10, StatusBar_H, 44, 44)];
        if (self.style == 1) {
            [_moreBtn setImage:[GCModuleService imageNamed:@"icon_more_black_22"] forState:UIControlStateNormal];
        } else {
            [_moreBtn setImage:[GCModuleService imageNamed:@"icon_more_white"] forState:UIControlStateNormal];
        }
        [_moreBtn addTarget:self action:@selector(more:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_moreBtn];
    }
    return _moreBtn;
}

- (void)configRankingButton {
    if (!_rankImageView) {
        UIButton *rankBtn = [[UIButton alloc] initWithFrame:CGRectMake(Screen_W - 50, StatusBar_H, 44, 44)];
        [rankBtn setImage:[GCIMModuleService imageNamed:@"im_chat_nav_rank"] forState:UIControlStateNormal];
        [rankBtn addTarget:self action:@selector(rankAction:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:rankBtn];
        self.rankImageView = [[UIImageView alloc] initWithFrame:CGRectMake(9, 11, 24, 24)];//切图不准
        [self.rankImageView roundCornerRadius:12 borderWidth:0 borderColor:nil];
        self.rankImageView.contentMode = UIViewContentModeScaleAspectFill;
        [rankBtn addSubview:self.rankImageView];
    }
}

- (UIButton *)audioRoomBtn {
    if (!_audioRoomBtn) {
        _audioRoomBtn = [[UIButton alloc] initWithFrame:CGRectMake(Screen_W - 90, StatusBar_H, 44, 44)];
        MOAnimationView *aniView = [[MOAnimationView alloc] initWithFrame:CGRectMake(11, 11, 22, 22)];
        aniView.renderEngine = MWLottieRenderEngineCoreAnimation;
        [aniView makebackgroundBehavior:MOLottieBehaviorTypePauseAndRestore];
        [aniView makeContentModel:UIViewContentModeScaleAspectFit];
        [aniView makeAnimationWithName:@"im_chat_nav_room" subdirectory:@"Json" bundle:[GCIMModuleService assetsBundle]];
        [aniView playWithPlayTimes:0 completeBlock:^(BOOL complete) {
            
        }];
        aniView.userInteractionEnabled = NO;
        [_audioRoomBtn addTarget:self action:@selector(goAudioList:) forControlEvents:UIControlEventTouchUpInside];
        [_audioRoomBtn addSubview:aniView];
        
        [self addSubview:_audioRoomBtn];
    }
    return _audioRoomBtn;
}

- (UIButton *)groupNameBtn {
    if (!_groupNameBtn) {
        _groupNameBtn = [UIButton new];
        _groupNameBtn.titleLabel.font = GCFont_Semibold(16);
        [_groupNameBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_groupNameBtn setContentHorizontalAlignment:UIControlContentHorizontalAlignmentLeft];
        _groupNameBtn.titleLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        [_groupNameBtn addTarget:self action:@selector(more:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_groupNameBtn];
        [_groupNameBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.backBtn.mas_right).offset(1);
            make.centerY.equalTo(self.backBtn.mas_centerY);
            make.width.mas_lessThanOrEqualTo(170);
        }];
        
        UIButton *btnAppend = [UIButton new];
        [btnAppend setImage:[GCIMModuleService imageNamed:@"im_chat_nav_arrow"] forState:UIControlStateNormal];
        [btnAppend addTarget:self action:@selector(more:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:btnAppend];
        
        [btnAppend mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(_groupNameBtn.mas_right).offset(3);
            make.centerY.equalTo(_groupNameBtn.mas_centerY);
            make.width.height.mas_equalTo(18);
        }];
    }
    return _groupNameBtn;
}

- (QX9_GCOnlineLabelView_MY7 *)onlineLablelView
{
    if(!_onlineLablelView){
        _onlineLablelView = [[QX9_GCOnlineLabelView_MY7 alloc] initWithFontSize:10 style:GCOnlineLabelViewStyle_None];
        [self.centerView addSubview:_onlineLablelView];
    }
    return _onlineLablelView;
}

#pragma mark - action
///返回
- (void)back:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(backAction)]) {
        [self.delegate backAction];
    }
}
///更多
- (void)more:(UIButton *)sender {
    if (self.delegate && [self.delegate respondsToSelector:@selector(moreAction)]) {
        [self.delegate moreAction];
    }
}
///排行榜
- (void)rankAction:(UIButton *)sender {
    [[UIApplication sharedApplication].keyWindow endEditing:YES];
    if (self.delegate && [self.delegate respondsToSelector:@selector(rankAction)]) {
        [self.delegate rankAction];
    }
}
/// 语聊房
- (void)goAudioList:(UIButton *)sender {
    [[UIApplication sharedApplication].keyWindow endEditing:YES];
    if ([self.delegate respondsToSelector:@selector(audioRoomListAction)]) {
        [self.delegate audioRoomListAction];
    }
}


#pragma mark -
/// 绑定会话
- (void)attachViewModel:(GCChatViewModel *)model {
    self.chatVm = model;
    if (model.conversation.type == GCConversationTypeChat) {
        [self moreBtn];
        [self configTitleView:model.conversation.user defaultTitle:@""];
        [self addUserChangeObserverWithUser:model.conversation.user];
    } else if (model.conversation.type == GCConversationTypeGroupChat) {
        [self configRankingButton];
        [self audioRoomBtn];
        [self.groupNameBtn setTitle:model.conversation.family.name forState:UIControlStateNormal];
        [self requestFirstRankUserWithFamilyId:model.conversation.family.familyId];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refreshFirstRank:) name:GCNotification_FamilyRankChange object:nil];
    }
}

//- (GCPushTipView *)pushTipView {
//    if (!_pushTipView) {
//        _pushTipView = [[GCPushTipView alloc] initWithFrame:CGRectMake(0, NaviBar_H, Screen_W, 60)];
//        _pushTipView.containView.backgroundColor = [GCColor_Text1 colorWithAlphaComponent:.3];
//        _pushTipView.labTip.textColor = UIColor.whiteColor;
//        [_pushTipView.btn setBackgroundImage:[GCIMModuleService imageNamed:@"im_pushtip_switch2"] forState:UIControlStateNormal];
//    }
//    return _pushTipView;
//}


- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


- (void)refreshFirstRank:(NSNotification *)noti {
    GCMessage *msg = noti.object;
    if (msg && msg.conversationId == self.chatVm.conversation.conversationId) {
        self.refreshMsg = msg;
        [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(delayRefreshRank) object:nil];
        [self performSelector:@selector(delayRefreshRank) withObject:nil afterDelay:.4];
    }
}

- (void)delayRefreshRank{
    GCSystemMessageContent *content = self.refreshMsg.content;
    GCUserModel *user = [GCUserModel yy_modelWithJSON:content.payload];
    [self.rankImageView sd_setImageWithURL:[NSURL URLWithString:user.avatar]];
}

///获取魅力榜第一
- (void)requestFirstRankUserWithFamilyId:(int64_t)familyId {
//    [self.rankImageView sd_setImageWithURL:[NSURL URLWithString:MWCache.user.avatar]];

    QX9_GCReqFamilyRankListModel_MY7 *reqModel = QX9_GCReqFamilyRankListModel_MY7.new;
    reqModel.familyId = familyId;
    reqModel.rt = GCFamilyRankListTypeCharm;
    reqModel.size = 1;
    __weak typeof(self) weakSelf = self;
    [[[self.api makeDataClass:QX9_GCFamilyRankListModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        QX9_GCFamilyRankListModel_MY7 *model = (QX9_GCFamilyRankListModel_MY7 *)response.data;
        if (model.items.count > 0) {
            QX9_GCFamilyRankModel_MY7 *rankModel = model.items[0];
            [weakSelf.rankImageView sd_setImageWithURL:[NSURL URLWithString:rankModel.user.avatar]];
        }
    }] getFamilyRankListWithParam:reqModel.yy_modelToJSONObject];
}

///监听user变化
- (void)addUserChangeObserverWithUser:(GCUserModel *)user {
    WeakSelf(self);
    [MWDataSync removeObserver:self object:user];
    [MWDataSync addObserver:self object:user syncBlock:^(GCUserModel * object, NSArray<NSString *> *properties, MWDataSyncOption option) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (user.userId == object.userId) {
                [weakself configTitleView:object defaultTitle:@""];
            }
        });
    }];
}


#pragma mark - 获取在线状态

- (void)queryUserOnline
{
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
       
        if(!response.isSuccess){
            return;
        }
        if(![response.data isKindOfClass:[NSDictionary class]]){
            return;
        }
        NSDictionary *online = response.data[@"online"];
        if(![online isKindOfClass:[NSDictionary class]]){
            return;
        }
        
        
        NSDictionary *obDict = online[@(self.chatVm.conversation.user.userId).stringValue];
        int64_t stimestamp=  [response.data[@"timestamp"] longLongValue];
        
        GCUserOnlineItem *onlineItem = [GCUserOnlineItem generateOnlineItem:self.chatVm.conversation.user.userId map:obDict stimestamp:stimestamp];
        if(onlineItem){
           // obj.onlineItem = onlineItem;
           // [self.onlineLablelView reloadWithOnlineTime:onlineItem.timestamp serverTime:onlineItem.serverTimestamp];
            [self.onlineLablelView reloadWithOnlineItem:onlineItem];
        }
        
    }] queryUserOnline:@[@(self.chatVm.conversation.user.userId)]];
    NSLog(@"在线状态--%@-%@",self,@[@(self.chatVm.conversation.user.userId)]);
}

@end
