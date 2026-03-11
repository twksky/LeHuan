//
//  GCCreateAudioRoomProvacyView.m
//  AFBrowser
//
//  Created by pst on 2022/4/21.
//

#import "QX9_GCCreateAudioRoomProvacyView_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCLinkLabel_MY7.h>
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCCreateAudioRoomProvacyView_MY7()
/** 同意/不同意 */
@property (nonatomic, strong) UIButton *agreeBtn;
/* 协议 */
@property(nonatomic,strong)QX9_GCLinkLabel_MY7 *linkLab;
/* 是否是娱乐房 */
@property(nonatomic,assign)BOOL isPlayRoom;
@end

@implementation QX9_GCCreateAudioRoomProvacyView_MY7

// 初始化 isPlayRoom：是否是娱乐房
- (instancetype)initWithIsPlayRoom:(BOOL)isPlayRoom{
    self = [super init];
    if (self) {
        self.isPlayRoom = isPlayRoom;
        [self configSubview];
    }
    return self;
}
#pragma mark - UI

-(void)configSubview{
    // 按钮
    [self addSubview:self.agreeBtn];
    [self.agreeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.equalTo(self);
        make.width.height.mas_equalTo(18);
    }];
    // 协议
    [self addSubview:self.linkLab];
    [self.linkLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.agreeBtn.mas_right).mas_offset(6);
        make.centerY.equalTo(self.agreeBtn);
        make.right.equalTo(self.mas_right);
        make.height.mas_equalTo(18);
    }];
    
    
    // 默认选中
    self.agreeBtn.selected = YES;
}

#pragma mark -- lazy

- (UIButton *)agreeBtn {
    if (!_agreeBtn) {
        _agreeBtn = [UIButton new];
        UIImage *iconNormalImage = [GCRoomModuleService imageNamed:@"room_provacy_unselect_icon"];
        UIImage *iconSelectedImage = [GCRoomModuleService imageNamed:@"room_provacy_select_icon"];
        [_agreeBtn mwui_setEnlargeEdgeWithLen:10];
        [_agreeBtn addTarget:self action:@selector(btnClicked:) forControlEvents:UIControlEventTouchUpInside];
        [_agreeBtn setImage:iconNormalImage forState:UIControlStateNormal];
        [_agreeBtn setImage:iconSelectedImage forState:UIControlStateSelected];
        
    }
    return _agreeBtn;
}
-(QX9_GCLinkLabel_MY7 *)linkLab{
    if (!_linkLab) {
        if (self.isPlayRoom) {
            _linkLab = [QX9_GCLinkLabel_MY7 shareInstanceWithFont:GCFont_Regular(12) linkFont:GCFont_Regular(12) textColor:GCColorFromStringA(@"FFFFFF", 0.7) textLinkColor:GCColorFromStringA(@"FFFFFF", 1.0)];
        }
        else{
            _linkLab = [QX9_GCLinkLabel_MY7 shareInstanceWithFont:GCFont_Regular(12) linkFont:GCFont_Regular(12) textColor:GCColor_Text4 textLinkColor:GCColor_Text1];
        }
        
        NSString * linkStr =  @"语聊房使用协议";
        NSString * desStr =  [NSString stringWithFormat:@"我已经同意%@的 %@",kAppName,linkStr];
        
        WeakSelf(self);
        [_linkLab setText:desStr linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
            //协议点击
            StrongSelf(self);
            !self.clickProvacyActionHandler ?: self.clickProvacyActionHandler();
        }];
        
    }
    return _linkLab;
}

#pragma mark - action

// 同意/不同意
-(void)btnClicked:(UIButton *)button{
    button.selected = !button.isSelected;
    !self.clickAgreeActionHandler ?: self.clickAgreeActionHandler(button.isSelected);
}
@end
