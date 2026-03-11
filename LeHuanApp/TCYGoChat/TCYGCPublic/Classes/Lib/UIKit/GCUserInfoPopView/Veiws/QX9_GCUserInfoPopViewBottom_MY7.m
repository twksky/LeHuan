//
//  GCUserInfoPopViewBottom.m
//  GCRoom
//
//  Created by xqh on 2022/4/13.
//

#import "QX9_GCUserInfoPopViewBottom_MY7.h"
#import <GCPublic/GCPublic.h>


static int beginBtnTag = 123000;


@interface QX9_GCUserInfoPopViewBottom_MY7 ()
@property (nonatomic, strong) UIButton *sendGiftbtn;
///@ta 需要重新设置标题
@property (nonatomic, strong) UIButton *atBtn;

///第一行按钮容器
@property (nonatomic, strong) UIStackView *stackLine1;
///第二行按钮容器
@property (nonatomic, strong) UIStackView *stackLine2;


@end

@implementation QX9_GCUserInfoPopViewBottom_MY7


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    
    
    self.sendGiftbtn = [UIButton new];
    [self.sendGiftbtn setTitle:@"送礼" forState:UIControlStateNormal];
    [self.sendGiftbtn setImage:[GCModuleService imageNamed:@"icon_gift_22"] forState:UIControlStateNormal];
    [self.sendGiftbtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
    [self.sendGiftbtn roundCornerRadius:8 borderWidth:0 borderColor:nil];
    self.sendGiftbtn.backgroundColor = GCColorFromString(@"#FFEDF1");
    self.sendGiftbtn.tag = beginBtnTag + GCUserInfoFuncType_SendGift;
    self.sendGiftbtn.titleLabel.font = GCFont_Regular(14);
    [self.sendGiftbtn addTarget:self action:@selector(funcAction:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:self.sendGiftbtn];
    [self.sendGiftbtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.top.offset(0);
        make.height.mas_equalTo(34);
        make.width.mas_equalTo((Screen_W-32-6)/2);
    }];
    
}

- (void)setFuncTypeArrayLine1:(NSArray *)typeArray line2Array:(NSArray *)typeArray2 gender:(GCGenderType)gender {

    if (typeArray.count <= 1 && !typeArray2.count) {
        [self.sendGiftbtn mas_remakeConstraints:^(MASConstraintMaker *make) {

            make.top.bottom.offset(0);
            make.height.mas_equalTo(34);
            make.left.offset(16);
            make.right.offset(-16);
        }];
        return;
    }
    
    if (typeArray.count) {
        [self.stackLine1 mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(16);
            make.right.equalTo(self.sendGiftbtn.mas_left).offset(-6);
            make.top.offset(0);
            make.height.mas_equalTo(34);
            if (!typeArray2.count) {
                make.bottom.offset(0);
            }
        }];

        for (UIView *subV in self.stackLine1.arrangedSubviews) {
            [self.stackLine1 removeArrangedSubview:subV];
            [subV removeFromSuperview];
        }
        [self addBtnWithTypes:typeArray inStackView:self.stackLine1];
        
        if (typeArray2.count) {
            for (UIView *subV in self.stackLine2.arrangedSubviews) {
                [self.stackLine2 removeArrangedSubview:subV];
                [subV removeFromSuperview];
            }
            [self addBtnWithTypes:typeArray2 inStackView:self.stackLine2];
        } else {
            if (_stackLine2) {
                [_stackLine2 removeFromSuperview];
                _stackLine2 = nil;
            }
        }
    }
    if (self.atBtn) {
        [self.atBtn setTitle:gender == GCGenderTypeFemale ? @"@她" : @"@他" forState:UIControlStateNormal];
    }
}

- (void)loadFuncTypeArrayData:(NSArray *)funcTypeArray gender:(GCGenderType)gender {
    if ([_funcTypeArray isEqualToArray:funcTypeArray]) {
        GCLog(@" funcTypeArray same ");
        return;
    }
    _funcTypeArray = funcTypeArray;
    NSMutableArray *funcLine1 = [NSMutableArray new];
    NSMutableArray *funcLine2 = [NSMutableArray new];
    
    [funcTypeArray enumerateObjectsUsingBlock:^(NSNumber *obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if ([QX9_GCUserInfoPopViewBottom_MY7 inLine1WithType:obj.integerValue]) {
            [funcLine1 addObject:obj];
        } else {
            [funcLine2 addObject:obj];
        }
    }];
    
    [self setFuncTypeArrayLine1:funcLine1 line2Array:funcLine2 gender:gender];
}

- (void)addBtnWithTypes:(NSArray *)array inStackView:(UIStackView *)stackView {
    for (NSNumber *typeNum in array) {
        GCUserInfoFuncType type = typeNum.integerValue;
        if (type == GCUserInfoFuncType_SendGift) {
            continue;
        }
        UIButton *btn = [UIButton new];
        btn.tag = beginBtnTag + type;
        btn.backgroundColor = GCColorFromString(@"#F7F7F8");
        [btn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        btn.titleLabel.font = GCFont_Regular(14);
        [btn addTarget:self action:@selector(funcAction:) forControlEvents:UIControlEventTouchUpInside];
        [btn roundCornerRadius:8 borderWidth:0 borderColor:nil];
        switch (type) {
            case GCUserInfoFuncType_At:
                [btn setTitle:@"@TA" forState:UIControlStateNormal];
                self.atBtn = btn;
                break;
                
            case GCUserInfoFuncType_Accost:
                [btn setTitle:@"搭讪" forState:UIControlStateNormal];
                break;
                
            case GCUserInfoFuncType_Attention:
                [btn setTitle:@"关注" forState:UIControlStateNormal];
                break;

            case GCUserInfoFuncType_Chat:
                [btn setTitle:@"私信" forState:UIControlStateNormal];
                break;

            case GCUserInfoFuncType_InviteUpMic:
                [btn setTitle:@"邀请上麦" forState:UIControlStateNormal];
                break;

            case GCUserInfoFuncType_DnMic:
                [btn setTitle:@"请下麦" forState:UIControlStateNormal];
                break;

            case GCUserInfoFuncType_CloseMic:
                [btn setTitle:@"闭麦" forState:UIControlStateNormal];
                break;

            case GCUserInfoFuncType_KickoutAudioRoom:
                [btn setTitle:@"踢出房间" forState:UIControlStateNormal];
                break;

            case GCUserInfoFuncType_Mute:
                [btn setTitle:@"禁言" forState:UIControlStateNormal];
                break;
            case GCUserInfoFuncType_unMute:
                [btn setTitle:@"取消禁言" forState:UIControlStateNormal];
                break;
            case GCUserInfoFuncType_KickoutFamily:
                [btn setTitle:@"踢出家族" forState:UIControlStateNormal];
                break;
            case GCUserInfoFuncType_InviteSpecialGuest:
                [btn setTitle:@"抱上嘉宾位" forState:UIControlStateNormal];
                break;
            case GCUserInfoFuncType_DnSpecialGuest:
                [btn setTitle:@"抱下嘉宾位" forState:UIControlStateNormal];
                break;
                
            default:
                break;
        }
        [stackView addArrangedSubview:btn];
    }
}

#pragma mark -

- (void)funcAction:(UIButton *)sender {
    GCUserInfoFuncType funcType = sender.tag - beginBtnTag;
    if ([self.delegate respondsToSelector:@selector(didClickFunctionType:)]) {
        [self.delegate didClickFunctionType:funcType];
    }
}

#pragma mark - lazy

- (UIStackView *)stackLine1 {
    if (!_stackLine1) {
        _stackLine1 = [[UIStackView alloc] init];
        _stackLine1.spacing = 6;
        _stackLine1.distribution = UIStackViewDistributionFillEqually;
        _stackLine1.alignment = UIStackViewAlignmentCenter;
        [self addSubview:_stackLine1];
    }
    return _stackLine1;
}
- (UIStackView *)stackLine2 {
    if (!_stackLine2) {
        _stackLine2 = [[UIStackView alloc] init];
        _stackLine2.spacing = 6;
        _stackLine2.distribution = UIStackViewDistributionFillEqually;
        _stackLine2.alignment = UIStackViewAlignmentCenter;
        [self addSubview:_stackLine2];
        [self.stackLine2 mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(16);
            make.right.offset(-16);
            make.top.equalTo(self.stackLine1.mas_bottom).offset(6);
            make.height.mas_equalTo(34);
            make.bottom.offset(0);
        }];
    }
    return _stackLine2;
}


+ (BOOL)inLine1WithType:(GCUserInfoFuncType)type {
    NSArray *array = @[@(GCUserInfoFuncType_At),@(GCUserInfoFuncType_Accost),@(GCUserInfoFuncType_Attention),@(GCUserInfoFuncType_Chat),@(GCUserInfoFuncType_SendGift)];
    if ([array containsObject:@(type)]) {
        return YES;
    }
    return NO;
}

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

@end
