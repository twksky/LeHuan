//
//  GCSendRedPacketView.m
//  GCIM
//
//  Created by xqh on 2022/1/30.
//
// 消息-会话-发送红包界面
//
#import "QX9_GCSendRedPacketView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCDataBase.h>
#import <AFModule/AFTextModule.h>
#import "QX9_GCRedPacket_MY7.h"
#import <IQKeyboardManager/IQKeyboardManager.h>

@interface QX9_GCSendRedPacketView_MY7 ()<UIGestureRecognizerDelegate>
@property (nonatomic, strong) UIView *containView;

///输入金币
@property (nonatomic, strong) UITextField *goldTF;

///红包个数TF
@property (nonatomic, strong) UITextField *countTF;

///红包标题TF
@property (nonatomic, strong) UITextField *contentTF;
///发送红包
@property (nonatomic, strong) UIButton *sendBtn;

@property (nonatomic, assign) GCConversationType conversationType;

@property (nonatomic, assign) int64_t conversationId;

@property (nonatomic, copy) void(^sendRedPacketHandle)(BOOL isSuccess);

@property (nonatomic, assign) CGFloat defaltKeyboardDistance;

@end

@implementation QX9_GCSendRedPacketView_MY7


- (instancetype)initWithFrame:(CGRect)frame withType:(GCConversationType)type conversationId:(int64_t)conversationId
{
    self = [super initWithFrame:frame];
    if (self) {
        self.conversationType = type;
        self.conversationId = conversationId;
        [self configSubviewsWithType:type];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(hide)];
        tap.delegate = self;
        [self addGestureRecognizer:tap];
    }
    return self;
}

- (void)configSubviewsWithType:(GCConversationType)type {
    self.containView = [[UIView alloc] init];
    self.containView.backgroundColor = GCColorFromString(@"#DF3932");
    [self.containView roundCornerRadius:16 borderWidth:0 borderColor:nil];
    [self addSubview:self.containView];
    [self.containView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(116+SafeArea_H);
        make.centerX.offset(0);
        make.width.mas_equalTo(241);
        make.height.mas_equalTo(350);
    }];

    UIImageView *topImgV = [UIImageView new];
    topImgV.image = [GCIMModuleService imageNamed:@"im_chat_redpacket_top"];
    [self.containView addSubview:topImgV];
    [topImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.right.equalTo(self.containView);
        make.height.mas_equalTo(90);
    }];
    
    UIImageView *goldImgV = [UIImageView new];
    goldImgV.image = [GCIMModuleService imageNamed:@"im_chat_redpacket_gold"];
    [self.containView addSubview:goldImgV];
    [goldImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.centerY.equalTo(topImgV.mas_bottom).offset(-25);///有阴影
        make.height.width.mas_equalTo(32);
    }];
    
    UIView *inputGoldBg = [UIView new];
    inputGoldBg.backgroundColor = [UIColor whiteColor];
    [inputGoldBg roundCornerRadius:10 borderWidth:0 borderColor:nil];
    [self.containView addSubview:inputGoldBg];
    [inputGoldBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.top.equalTo(goldImgV.mas_bottom).offset(28);
        make.height.mas_equalTo(44);
    }];
    
    UILabel *labToal = [UILabel new];
    labToal.font = GCFont_Regular(14);
    labToal.textColor = GCColor_Text1;
    labToal.text = @"总金币数";
    [inputGoldBg addSubview:labToal];
    
    self.goldTF = [UITextField new];
    self.goldTF.placeholder = type == GCConversationTypeChat ? @"200金币起" : @"50金币起";
    self.goldTF.textAlignment = NSTextAlignmentRight;
    self.goldTF.font = GCFont_Regular(14);
    self.goldTF.textColor = GCColor_Text1;
    self.goldTF.keyboardType = UIKeyboardTypeNumberPad;
    self.goldTF.module.restrictOption = AFInputRestrictionOptionOnlyNumber;
    self.goldTF.module.maxLenght = 9;
    [inputGoldBg addSubview:self.goldTF];
    
    [labToal mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.centerY.offset(0);
        make.width.mas_equalTo(100);
    }];
    
    [self.goldTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.centerY.offset(0);
        make.left.equalTo(labToal.mas_right);
    }];
    
    if (type == GCConversationTypeGroupChat) {
        UIView *countBg = [UIView new];
        countBg.backgroundColor = [UIColor whiteColor];
        [countBg roundCornerRadius:10 borderWidth:0 borderColor:nil];
        [self.containView addSubview:countBg];
        [countBg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(inputGoldBg.mas_bottom).offset(10);
            make.left.equalTo(inputGoldBg.mas_left);
            make.right.equalTo(inputGoldBg.mas_right);
            make.height.mas_equalTo(44);
        }];
        
        UILabel *labCount = [UILabel new];
        labCount.font = GCFont_Regular(14);
        labCount.textColor = GCColor_Text1;
        labCount.text = @"红包个数";
        [countBg addSubview:labCount];
        [labCount mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(16);
            make.centerY.offset(0);
            make.width.mas_equalTo(100);
        }];
        
        [countBg addSubview:self.countTF];
        [self.countTF mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.offset(-16);
            make.centerY.offset(0);
            make.left.equalTo(labCount.mas_right);
        }];
    }
    
    
    UIView *inputContentBg = [UIView new];
    inputContentBg.backgroundColor = [UIColor whiteColor];
    [inputContentBg roundCornerRadius:10 borderWidth:0 borderColor:nil];
    [self.containView addSubview:inputContentBg];
    [inputContentBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(inputGoldBg.mas_bottom).offset(type == GCConversationTypeGroupChat ? 64 : 16);
        make.left.equalTo(inputGoldBg.mas_left);
        make.right.equalTo(inputGoldBg.mas_right);
        make.height.mas_equalTo(44);
    }];
    
    self.contentTF = [UITextField new];
    self.contentTF.font = GCFont_Regular(14);
    self.contentTF.textColor = GCColor_Text1;
    self.contentTF.placeholder = @"恭喜发财，大吉大利";
    self.contentTF.module.maxLenght = 20;
    [inputContentBg addSubview:self.contentTF];
    self.contentTF.module.beyondRestrictionHandle = ^(AFInputRestrictionOptions restriction) {
        MWToast.show(@"红包附言不能超过20字哦~");
    };

    [self.contentTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.left.offset(16);
        make.right.offset(-10);
    }];
    
    
    self.sendBtn = [UIButton new];
    [self.sendBtn setTitle:@"发红包" forState:UIControlStateNormal];
    self.sendBtn.titleLabel.font = GCFont_Medium(16);
    self.sendBtn.backgroundColor = GCColorFromString(@"#FFA547");
    [self.sendBtn roundCornerRadius:10 borderWidth:0 borderColor:nil];
    [self.sendBtn addTarget:self action:@selector(sendRedPacketAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.containView addSubview:self.sendBtn];
    [self.sendBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.bottom.offset(-30);
        make.height.mas_equalTo(50);
    }];
    
}


- (void)sendRedPacketAction:(UIButton *)sender {
    
    if (!self.goldTF.text.length) {
        MWToast.showMsg(@"请填写红包金额");
        return;
    }
    
    NSString * limitStr = self.conversationType == GCConversationTypeChat ? @"红包至少200金币" : @"红包必须大于50金币";
    int limit = self.conversationType == GCConversationTypeChat ? 200 : 50;
    if (self.goldTF.text.integerValue < limit) {
        MWToast.showMsg(limitStr);
        return;
    }
    
    if (self.conversationType == GCConversationTypeGroupChat && (self.countTF.text.intValue <3 || self.countTF.text.intValue >10)) {
        MWToast.showMsg(@"红包个数必须3-10之内");
        return;
    }
    
    
    sender.userInteractionEnabled = NO;


    NSString *title = self.contentTF.text.length ? self.contentTF.text : @"恭喜发财，大吉大利";
    int64_t num = [self.goldTF.text longLongValue] * 100;//后端需*100
    int count = self.countTF.text.length ? self.countTF.text.intValue : 1;
    [self sendRedPacketWithTitle:title goldNum:num count:count];
}


- (void)sendRedPacketWithTitle:(NSString *)title goldNum:(int64_t)goldNum count:(int)count {
    if (self.conversationType == GCConversationTypeGroupChat && self.conversationId == MWCache.user.family.familyId &&  MWCache.user.family.muteStatus == GCFamilyMemberMuteTypeMute && MWCache.user.family.rmMuteTime > ServerTimestamp) {
        MWToast.showMsg(@"你已被禁言，暂不可发红包");
        self.sendBtn.userInteractionEnabled = YES;
        return;
    }

    if (!title.length) title = @"恭喜发财，大吉大利";
    GCRedPacketType packetType = GCRedPacketType_None;
    if (self.conversationType == GCConversationTypeGroupChat) {
        packetType = GCRedPacketType_Family;
    } else if (self.conversationType == GCConversationTypeChat) {
        packetType = GCRedPacketType_Single;
    } else {
        self.sendBtn.userInteractionEnabled = YES;
        return;
    }
    WeakSelf(self);
    [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
        weakself.sendBtn.userInteractionEnabled = YES;
        if (response.isSuccess) {

            int64_t msgId = [[response.data valueForKey:@"msgId"] longLongValue];
            if (msgId > 0) {
                QX9_GCRedPacket_MY7 *packet = [QX9_GCRedPacket_MY7 yy_modelWithJSON:[response.data valueForKey:@"envelope"]];
                GCMessageContent *content = [GCMessageContent contentWithRedPacketID:packet.rId status:packet.status coin:packet.totalCoinNum comment:title];
                GCMessage *message = [GCMessage sendMessageWithConversationType:weakself.conversationType conversationId:weakself.conversationId content:content];
                message.status = GCMessageStatusSuccess;
                if (msgId > 0) {
                    message.msgId = msgId;
                }
                [GCDatabase insertMessage:message updateConversation:YES];

                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:message];
                if (weakself.conversationType == GCConversationTypeChat) {
                    GCMessageContent *contentSys = [GCSystemMessageContent contentWithTipText:@"未领取的红包，将于24小时后退还至您的账户" contentType:GCSystemContentType_Default relationMsgId:0];
                    GCMessage *messageSys = [GCMessage sendMessageWithConversationType:weakself.conversationType conversationId:weakself.conversationId content:contentSys];
                    messageSys.msgId = msgId+1;
                    messageSys.timestamp = message.timestamp + 10;
                    messageSys.status = GCMessageStatusSuccess;
                    [GCDatabase insertMessage:messageSys updateConversation:YES];
                    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:messageSys];
                }

            }
            
            [weakself hide];

        } else {
            if (response.code == GCResponseCodeFailedLackCoin ||
                response.code == GCResponseCodeFailedLackCoinTotal) {
                NSString *frontSource = self.conversationType == GCConversationTypeGroupChat ? @"群聊发红包":@"单聊发红包";

                [MWAlerter alertBalanceNotEnoughWithFrontPage:frontSource isFake:response.code == GCResponseCodeFailedLackCoinTotal];
            } else if (response.code == GCResponseCodeFailedSendMsg_FamilyFreed) {
                if (MWCache.user.family.familyId == self.conversationId && MWCache.user.family.role == GCFamilyMemberRoleTypeLeader) {
                    [GCReportModuleService requestFamilyFreedStatus:MWCache.user.family.account familyId:MWCache.user.family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {

                    }];
                } else {
                    MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
                }
            } else {
                MWToast.showMsg(response.msg);
            }
        }
        if (weakself.sendRedPacketHandle) {
            weakself.sendRedPacketHandle(response.isSuccess);
        }
        
    }] sendRedPacketWithType:packetType
     targetId:self.conversationId
     totalCoinNum:goldNum
     count:count
     attach:title];

}

#pragma mark -
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
    if ([touch.view isEqual:self.containView] || [self.containView.subviews containsObject:touch.view]) {
        return NO;
    }
    return YES;
}

#pragma mark - lazy

- (UITextField *)countTF {
    if (!_countTF) {
        _countTF = [UITextField new];
        _countTF.placeholder = @"3-10个";
        _countTF.textAlignment = NSTextAlignmentRight;
        _countTF.font = GCFont_Regular(14);
        _countTF.textColor = GCColor_Text1;
        _countTF.keyboardType = UIKeyboardTypeNumberPad;
        _countTF.module.restrictOption = AFInputRestrictionOptionOnlyNumber;
    }
    return _countTF;
}

#pragma mark -


- (void)hide {
    [[UIApplication sharedApplication].keyWindow endEditing:YES];
    [IQKeyboardManager sharedManager].keyboardDistanceFromTextField = self.defaltKeyboardDistance;
    [IQKeyboardManager sharedManager].enable = NO;
    [UIView animateWithDuration:0.15
                          delay:0.0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
//        self.containView.y = Screen_H;
    } completion:^(BOOL finished) {
        self.contentTF.text = nil;
        self.goldTF.text = nil;
        self.countTF.text = nil;
        self.sendBtn.userInteractionEnabled = YES;
        self.hidden = YES;
    }];
}

- (void)showInView:(UIView *)view {
    if (self.isHidden) {
        self.hidden = NO;
        [view bringSubviewToFront:self];
    } else {
        [view addSubview:self];
        [view bringSubviewToFront:self];
    }
    [IQKeyboardManager sharedManager].enable = YES;
    self.defaltKeyboardDistance = [IQKeyboardManager sharedManager].keyboardDistanceFromTextField;
    [IQKeyboardManager sharedManager].keyboardDistanceFromTextField = 150;
    self.containView.alpha = 0;
//    float h = self.containView.height;
    [self.goldTF becomeFirstResponder];
    [UIView animateWithDuration:0.15
                          delay:0.0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
        self.containView.alpha = 1.0;
    } completion:^(BOOL finished) {
    }];
}


+ (instancetype)showWithType:(GCConversationType)type conversationId:(int64_t)conversationId inView:(UIView *)view complete:(void (^ _Nullable)(BOOL))complete {
    QX9_GCSendRedPacketView_MY7 *sendView = [[QX9_GCSendRedPacketView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, Screen_H) withType:type conversationId:conversationId];
    sendView.tag = GCChatViewLevel_OpenRedPacket;
    [sendView showInView:view];
    sendView.sendRedPacketHandle = complete;
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!sendView.goldTF.isFirstResponder) {
            [sendView.goldTF becomeFirstResponder];
        }
    });

    return sendView;
}

@end
