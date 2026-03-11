//
//  GCChatTopMsgView.m
//  GCIM
//
//  Created by xqh on 2022/3/3.
//

#import "QX9_GCChatTopMsgView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCUserSignView_MY7.h>

@interface QX9_GCChatTopMsgView_MY7 ()

@property (nonatomic, strong) UIImageView *avatarImgV;

@property (nonatomic, strong) UILabel *nameLab;

@property (nonatomic, strong) UILabel *timeLab;

@property (nonatomic, strong) UILabel *contentLab;

@property (nonatomic, strong) GCMessage *msg;

@property (nonatomic, strong) UIButton *familySign;
@property (nonatomic, strong) QX9_GCUserSignView_MY7 *signView;

@end

@implementation QX9_GCChatTopMsgView_MY7

- (QX9_GCUserSignView_MY7 *)signView {
    if (!_signView) {
        _signView = [QX9_GCUserSignView_MY7 new];
    }
    return _signView;
}

- (UIButton *)familySign {
    if (!_familySign) {
        _familySign = [UIButton new];
        _familySign.contentEdgeInsets = UIEdgeInsetsMake(0, 3, 0, 3);
        [_familySign setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
        _familySign.titleLabel.font = GCFont_Regular(9);
        _familySign.layer.cornerRadius = 3;
        _familySign.backgroundColor = [UIColor colorWithHexString:@"#EEEEEF"];
        _familySign.layer.masksToBounds = true;
    }
    return _familySign;
}


+ (instancetype)sharedInstance
{
    static QX9_GCChatTopMsgView_MY7* _instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _instance = [[QX9_GCChatTopMsgView_MY7 alloc] init];
    });
    
    return _instance;
}


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
        self.backgroundColor = [UIColor whiteColor];
        [self roundCornerRadius:8 borderWidth:0 borderColor:nil];
    }
    return self;
}


- (void)configSubviews {
    
    UIImageView *topImgV = [UIImageView new];
    topImgV.image = [GCIMModuleService imageNamed:@"im_chat_msg_topmsg"];
    [self addSubview:topImgV];
    
    [topImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.bottom.offset(0);
        make.width.mas_equalTo(115/2.0);
        make.height.mas_equalTo(93/2.0);
    }];
    
    self.avatarImgV  = [UIImageView new];
    [self.avatarImgV roundCornerRadius:7 borderWidth:0 borderColor:nil];
    self.avatarImgV.userInteractionEnabled = YES;
    [self addSubview:self.avatarImgV];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(toUserDetail:)];
    [self.avatarImgV addGestureRecognizer:tap];
    
    
    self.nameLab = [UILabel new];
    self.nameLab.textColor = GCColor_Text3;
    self.nameLab.font = GCFont_Regular(10);
    [self addSubview:self.nameLab];
    self.nameLab.userInteractionEnabled = YES;

    [self.nameLab addGestureRecognizer:tap];
    
    [self addSubview:self.familySign];
    [self.familySign mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLab.mas_right).offset(4);
        make.centerY.equalTo(self.nameLab.mas_centerY);
        make.width.mas_equalTo(0);
        make.height.mas_equalTo(14);
    }];
    
    [self addSubview:self.signView];
    [self.signView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.familySign.mas_right).offset(2);
        make.centerY.equalTo(self.nameLab.mas_centerY);
    }];

    UIView *v = [UIView new];
    UITapGestureRecognizer *tap1 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(toUserDetail:)];
    [v addGestureRecognizer:tap1];
    [self addSubview:v];
    [v mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.signView);
    }];
    
    self.timeLab = [UILabel new];
    self.timeLab.textColor = GCColor_Text3;
    self.timeLab.font = GCFont_Regular(10);
    [self addSubview:self.timeLab];
    
    
    self.contentLab = [UILabel new];
    self.contentLab.textColor = [GCColor_Text1 colorWithAlphaComponent:.9];
    self.contentLab.font = GCFont_Regular(12);
    self.contentLab.numberOfLines = 2;
    [self addSubview:self.contentLab];

    [self.avatarImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(12);
        make.top.offset(8);
        make.width.height.mas_equalTo(14);
    }];
    
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.avatarImgV.mas_right).offset(4);
        make.centerY.equalTo(self.avatarImgV.mas_centerY);
    }];
    [self.nameLab setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    
    [self.timeLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-12);
        make.top.offset(8);
    }];
    
    [self.contentLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.avatarImgV.mas_bottom).offset(4);
        make.left.equalTo(self.avatarImgV);
        make.right.offset(-12);
        make.height.mas_greaterThanOrEqualTo(34);
    }];
    
    
}

- (void)attachData:(GCMessage *)msg memberRole:(GCFamilyMemberRoleType)role {
    _msg = msg;
    [self.avatarImgV sd_setImageWithURL:[NSURL URLWithString:msg.sender.avatar]];
    self.nameLab.text = msg.sender.disPlayName;
    self.nameLab.textColor = msg.sender.getRedNameRights ? GCColor_Red : GCColor_Text3;

    self.timeLab.text = [NSDate stringFromTimeInterval:msg.timestamp dateFormat:GCDateFormatConversation];
    
    self.contentLab.text = msg.displayContent;
    
    [self.signView attachData:msg.sender];
    
    self.familySign.layer.borderWidth = 0;
    switch (role) {
        case GCFamilyMemberRoleTypeLeader: {
            [self.familySign setTitle:@"族长" forState:UIControlStateNormal];
            [self.familySign setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            self.familySign.backgroundColor = GCColor_Red;
        }
            break;
        case GCFamilyMemberRoleTypeDeputyLeader: {
            [self.familySign setTitle:@"副族长" forState:UIControlStateNormal];
            [self.familySign setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            self.familySign.backgroundColor = GCColorFromString(@"2C7AEF");
        }
            break;
        case GCFamilyMemberRoleTypeElder: {
            [self.familySign setTitle:@"长老" forState:UIControlStateNormal];
            [self.familySign setTitleColor:GCColorFromString(@"2C7AEF") forState:UIControlStateNormal];
            self.familySign.backgroundColor = UIColor.whiteColor;
            self.familySign.layer.borderColor = [GCColorFromString(@"2C7AEF") CGColor];
            self.familySign.layer.borderWidth = 1;
        }
            break;
        default: {
            [self.familySign setTitle:@"" forState:UIControlStateNormal];
        }
            break;
    }
    
    [self remakeLayoutFamilySign:(role == GCFamilyMemberRoleTypeLeader || role == GCFamilyMemberRoleTypeDeputyLeader || role == GCFamilyMemberRoleTypeElder)];
}

- (void)remakeLayoutFamilySign:(BOOL)show {

    [self.familySign mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLab.mas_right).offset(4);
        make.centerY.equalTo(self.nameLab.mas_centerY);
        if (!show) {
            make.width.mas_equalTo(0);
        }
        make.height.mas_equalTo(14);
    }];
}

- (void)toUserDetail:(UITapGestureRecognizer *)tap {
    UIViewController *vc = [GCMineModuleService getUserInfoViewController:self.msg.sender.userId withFromType:GCUserDetailFromTypeNone];
    [self.viewController.navigationController pushViewController:vc animated:YES];
}


+ (void)showWithMsg:(GCMessage *)msg memberRole:(NSInteger)role inView:(nonnull UIView *)view {
    QX9_GCChatTopMsgView_MY7 *topMsgView = [QX9_GCChatTopMsgView_MY7 sharedInstance];
    if ([topMsgView.superview isEqual:view]) {
        [topMsgView attachData:msg memberRole:role];
    } else {
        if (topMsgView.superview) {
            [topMsgView removeFromSuperview];
        }
        [view addSubview:topMsgView];
        [topMsgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(NaviBar_H);
            make.left.offset(16);
            make.right.offset(-16);
            make.height.mas_equalTo(68);
        }];
        [topMsgView attachData:msg memberRole:role];
    }
}

@end
