//
//  GCShareAlertView.m
//  AFBrowser
//
//  Created by Yufei on 2022/3/1.
//

#import "QX9_GCShareAlertView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>
#import <GCPublic/UIButton+Extension.h>
#import <GCPublic/UIImage+Extension.h>
#import "QX9_GCShareItem_MY7.h"
#import "QX9_GCPlistInfo_MY7.h"
@interface QX9_GCShareAlertView_MY7 ()

/// 背景
@property (nonatomic, strong) UIImageView * bgV;

/// 标题
@property (nonatomic, strong) UILabel * titleLab;

/// 描述
@property (nonatomic, strong) UILabel * desLab;

/// 关闭按钮
@property (nonatomic, strong) UIButton * closeBtn;

/// 取消按钮
@property (nonatomic, strong) UIButton * cancelBtn;


/// 分享海报视图
/// 分享海报主视图
@property (nonatomic, strong) UIView       *coverView;
/// 海报背景
@property (nonatomic, strong) UIImageView  *coverBg;
/// 分享海报标题
@property (nonatomic, strong) UILabel      *coverTitleLb;
/// 分享海报副标题
@property (nonatomic, strong) UILabel      *coverDesLb;
@property (nonatomic, strong) UIButton      *fzBtn;
/// 分享海报二维码
@property (nonatomic, strong) UIImageView  *qrCodeView;

@end

@implementation QX9_GCShareAlertView_MY7

#pragma mark- init
- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupView];
    }
    return self;
}

- (instancetype)init {
    if (self = [super init]) {
        [self setupView];
    }
    return self;
}

#pragma mark- UI
//初始化视图
- (void)setupView {
    //view add
    self.userInteractionEnabled = YES;
    
    self.backgroundColor = UIColor.clearColor;
    //view add
    [self addSubview:self.bgV];
    
    [self addSubview:self.coverView];
    
//    [self.coverView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.mas_offset(0);
//        make.left.mas_offset(45.5);
//        make.right.mas_offset(-45);
//        make.height.mas_offset(GCScaleFloat(291.0)+78.4);
//    }];
    
    [self.bgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    
    [self addSubview:self.coverView];
    
//    [self.bgV addSubview:self.closeBtn];
//    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.offset(20);
//        make.right.offset(-20);
//        make.width.height.mas_equalTo(26);
//    }];
    
    [self.bgV addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(24);
        make.top.offset(20);
        make.right.offset(-10);
    }];
    
    [self.bgV addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.titleLab);
        make.top.equalTo(self.titleLab.mas_bottom).offset(8);
        make.right.lessThanOrEqualTo(self).offset(-20);
    }];
    
    [self.bgV addSubview:self.cancelBtn];
    [self.cancelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(59);
        make.right.mas_equalTo(-59);
        make.height.mas_equalTo(37);
        make.bottom.offset(-(SafeArea_H+10));
    }];
    
    self.titleLab.text = @"分享给好友";
    self.desLab.text = [NSString stringWithFormat:@"分享并邀请好友一起来%@认识更多的朋友吧~",kAppName];
    
    [self layoutIfNeeded];
    
    NSArray * shareItemArr = @[
        @{@"name":@"微信朋友圈",@"icon":@"alertShareCycle",@"type":@(GCShareActionTypeCycle)},
        @{@"name":@"微信好友",@"icon":@"alertShareWechat",@"type":@(GCShareActionTypeWechatFriend)},];

    NSMutableArray *itemArr = [[NSMutableArray alloc]init];
    for (NSDictionary * dic in shareItemArr) {
        UIButton * itemBtn = [UIButton new];
        
        [itemBtn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
//        [itemBtn setBackgroundImage:[UIImage imageWithColor:[UIColor whiteColor]] forState:UIControlStateNormal];
        [itemBtn setTitle:dic[@"name"] forState:UIControlStateNormal];
        [itemBtn setImage:[UIImage resizedImage:[GCModuleService imageNamed:dic[@"icon"]] size:CGSizeMake(59, 59)] forState:UIControlStateNormal];
        
        itemBtn.titleLabel.font = GCFont_Regular(13);
        
        [self.bgV addSubview:itemBtn];
//        [itemBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.top.equalTo(self.desLab.mas_bottom).offset(50);
//            if (!previousBtn) {
//                make.left.offset(20);
//            } else {
//                make.left.equalTo(previousBtn.mas_right).offset(25);
//            }
//            make.height.mas_equalTo(65);
//            make.width.mas_equalTo(60);
//        }];
        
        [itemBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.desLab.mas_bottom).offset(37 - (StatusBar_H > 20?0:20));
            make.height.mas_equalTo(84);
            make.bottom.equalTo(self.cancelBtn.mas_top).offset(-(31 - (StatusBar_H > 20?0:20)));
        }];
        
        [itemBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:10];
        
        [itemBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
            !self.shareBlk?:self.shareBlk([dic[@"type"] intValue]);
        }];
        
//        previousBtn = itemBtn;
//        i ++;
//        if (i == shareItemArr.count - 1) {
//            [itemBtn mas_updateConstraints:^(MASConstraintMaker *make) {
//                make.bottom.offset(- 34 - SafeArea_H);
//            }];
//        }
        
        [itemArr addObject:itemBtn];
    }
    [itemArr mas_distributeViewsAlongAxis:MASAxisTypeHorizontal withFixedSpacing:0 leadSpacing:59 tailSpacing:59];
    
    CGFloat height = [self systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = Screen_W;
    CGRect frame = self.frame;
    frame.size.height = height;
    frame.size.width = width;
    self.frame = frame;
    
    
    [self.bgV roundCornerRadius:@[@16,@0,@0,@16]];
}

- (void)setupCoverViewLayout{
    
    [self.coverView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_offset(0);
//        make.left.mas_offset(45.5);
//        make.right.mas_offset(-45);
        make.left.mas_offset(85);
        make.right.mas_offset(-85);
        make.height.mas_offset(GCScaleFloat(291.0)+76);
    }];
    
    [self.bgV mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.coverView.mas_bottom).offset(25+SafeArea_H);
        make.left.right.bottom.mas_offset(0);
    }];
    
    [self.coverView addSubview:self.coverBg];
    [self.coverView addSubview:self.coverTitleLb];
    [self.coverView addSubview:self.coverDesLb];
    [self.coverView addSubview:self.fzBtn];
    [self.coverView addSubview:self.qrCodeView];
    
    [self.coverBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.right.mas_offset(0);
//        make.height.mas_offset(GCScaleFloat(291.0));
        make.bottom.mas_offset(0);
    }];
    
    [self.coverTitleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.mas_offset(-35);
//        make.right.equalTo(self.qrCodeView.mas_left).offset(-13);
        make.bottom.equalTo(self.coverBg).offset(-20);
    }];
    
    [self.coverDesLb mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.mas_offset(19);
//        make.width.mas_offset(68);
        make.centerX.mas_offset(0);
        make.bottom.equalTo(self.coverBg).offset(-20);
    }];
    [self.fzBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.coverDesLb.mas_right).mas_offset(10);
        make.width.mas_offset(54);
        make.height.mas_offset(16);
//        make.height.mas_offset(24);
        make.bottom.equalTo(self.coverBg).offset(-20);
    }];
    
    [self.qrCodeView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.coverBg.mas_bottom).offset(10);
//        make.right.mas_offset(-10);
//        make.bottom.mas_offset(-10.5);
        make.centerX.mas_offset(0);
        make.width.mas_offset(145);
        make.height.mas_offset(145);
        make.bottom.equalTo(self.coverBg).offset(-60);
    }];
    
    [self layoutIfNeeded];
    
    CGFloat height = [self systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = Screen_W;
    CGRect frame = self.frame;
    frame.size.height = height;
    frame.size.width = width;
    self.frame = frame;
}

#pragma mark - 绑定数据
- (void)attachData:(QX9_GCShareItem_MY7 *)item {
    [self setupCoverViewLayout];
    self.coverView.alpha = 0.0f;
    self.coverView.hidden = NO;
    [UIView animateWithDuration:0.15 delay:0.15 options:(UIViewAnimationOptionCurveEaseInOut) animations:^{
        self.coverView.alpha = 1.0f;
    } completion:^(BOOL finished) {}];
    self.coverTitleLb.text = item.title;
    self.coverDesLb.text   = item.des;
    self.qrCodeView.image = [UIImage generateWithLogoQRCodeData:item.contentUrl];
}

///获取分享海报图片
- (UIImage *)getShareImageForCover {
    return [UIImage captureScreenWithView:self.coverView];
}
#pragma mark- Event

#pragma mark- Getting
- (UIImageView *)bgV {
    if (!_bgV) {
        _bgV = [[UIImageView alloc] init];
//        _bgV.image = [GCModuleService imageNamed:@"AlertBg"];
        _bgV.contentMode = UIViewContentModeScaleToFill;
        _bgV.userInteractionEnabled = YES;
        _bgV.backgroundColor = GCColor_White;
    }
    return _bgV;
}
        
 
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = GCColor_Text1;
        _titleLab.font = GCFont_Semibold(22);
    }
    return _titleLab;
}
        
 
- (UILabel *)desLab {
    if (!_desLab) {
        _desLab = [[UILabel alloc] init];
        _desLab.textColor = GCColor_Text4;
        _desLab.font = GCFont_Regular(14);
        _desLab.lineBreakMode = NSLineBreakByCharWrapping;
    }
    return _desLab;
}
        
 
- (UIButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn = [UIButton new];
        [_closeBtn setImage:[GCModuleService imageNamed:@"alertRightCloseGray"] forState:UIControlStateNormal];
        WeakSelf(self);
        [_closeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
            StrongSelf(self);
            !self.closeBlk?:self.closeBlk();
        }];
    }
    return _closeBtn;
}

- (UIButton *)cancelBtn {
    if (!_cancelBtn) {
        _cancelBtn = [[[[[UIButton buttonWithType:(UIButtonTypeCustom)] makeBackgroundColor:GCColor_Text7] makeTitle:@"取消分享"] makeTitleColor:GCColor_Text1] makeTitleFont:GCFont_Regular(15.0f)];
        WeakSelf(self);
        [_cancelBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
            StrongSelf(self);
            !self.closeBlk?:self.closeBlk();
        }];
        GCViewRadius(_cancelBtn, 8);
    }
    return _cancelBtn;
}

- (UIView *)coverView {
    if (!_coverView) {
        _coverView = [[UIView alloc] init];
        _coverView.backgroundColor = GCColor_White;
        GCViewRadius(_coverView, 15.0f);
        _coverView.hidden = YES;
    }
    return _coverView;
}

- (UIImageView *)coverBg {
    if (!_coverBg) {
        _coverBg = [[UIImageView alloc] initWithImage:[GCModuleService imageNamed:@"alertCoverBg"]];
        _coverBg.contentMode = UIViewContentModeScaleAspectFit;
    }
    return _coverBg;
}

- (UILabel *)coverTitleLb {
    if (!_coverTitleLb) {
        _coverTitleLb = [[UILabel alloc] init];
        _coverTitleLb.textColor = [UIColor whiteColor];
        _coverTitleLb.font = GCFont_Medium(10);
    }
    return _coverTitleLb;
}

- (UILabel *)coverDesLb {
    if (!_coverDesLb) {
        _coverDesLb = [[UILabel alloc] init];
        _coverDesLb.textColor = GCColorFromString(@"#F6CD55");
        _coverDesLb.font = GCFont_Medium(10);
    }
    return _coverDesLb;
}

- (UIButton *)fzBtn
{
    if(!_fzBtn){
        _fzBtn = UIButton.new;
        _fzBtn.titleLabel.font =  GCFont(10);
        [_fzBtn setTitle:@"点击复制" forState:UIControlStateNormal];
        [_fzBtn addTarget:self action:@selector(fzActions:) forControlEvents:UIControlEventTouchUpInside];
        [_fzBtn setTitleColor:[UIColor colorWithHexString:@"#F6CD55"] forState:UIControlStateNormal];
        GCViewBorderRadius(_fzBtn, 8, 1, [UIColor colorWithHexString:@"#F6CD55"]);
        _fzBtn.backgroundColor = [UIColor clearColor];
        [_fzBtn mwui_setEnlargeEdgeWithLen:5];
        
    }
    return _fzBtn;
}

- (void)fzActions:(UIButton *)button
{
    UIPasteboard.generalPasteboard.string = self.coverDesLb.text ?: @"";
    MWToast.showMsg(@"复制成功");
}


- (UIImageView *)qrCodeView {
    if (!_qrCodeView) {
        _qrCodeView = [[UIImageView alloc]init];
        _qrCodeView.backgroundColor = [UIColor colorWithHexString:@"888888"];
        GCViewRadius(_qrCodeView, 3);
    }
    return _qrCodeView;
}


@end
