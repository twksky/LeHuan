//
//  GCTaskRedPackageView.m
//  AFBrowser
//
//  Created by Yufei on 2022/3/24.
//

#import "QX9_GCTaskRedPackageView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>
#import <GCPublic/UIButton+Extension.h>

#import <GCPublic/GCDataSource.h>

@interface QX9_GCTaskRedPackageView_MY7 ()


@property (nonatomic, strong) UIImageView * topImgV;

        

@property (nonatomic, strong) UIButton * closeBtn;
@property (nonatomic, strong) UILabel * titleLab;
@property (nonatomic, strong) UIButton * openBtn;
@property (nonatomic, strong) UIImageView * gainIcon;
@property (nonatomic, strong) UILabel * gainLab;
@property (nonatomic, strong) UILabel * desLab;

@property (nonatomic, copy) NSString * reward;

@end

@implementation QX9_GCTaskRedPackageView_MY7

/// 显示数据
/// @param taskName 任务名
/// @param reward 收益
- (void)setTaskName:(NSString *)taskName reward:(NSString *)reward {
    self.titleLab.text = taskName;

    self.reward = reward;
}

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
    
    self.frame = [UIScreen mainScreen].bounds;
    self.backgroundColor = [UIColor clearColor];
    self.userInteractionEnabled = YES;
    
    UIImageView * bgV = [UIImageView new];
    bgV.userInteractionEnabled = YES;
    bgV.image = [GCModuleService imageNamed:@"alertRedBg"];
    bgV.contentMode = UIViewContentModeScaleToFill;
    bgV.frame = CGRectMake(0, 0, 241, 350);
    bgV.backgroundColor = GCColorFromString(@"DF3932");
    bgV.layer.cornerRadius = 20;
    bgV.clipsToBounds = YES;
    [self addSubview:bgV];
    [bgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self);
        make.width.mas_equalTo(241);
        make.height.mas_equalTo(350);
    }];
    UITapGestureRecognizer * ges = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(closeAction)];
    [self addGestureRecognizer:ges];
    
    
    [bgV addSubview:self.topImgV];
    [self.topImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.left.offset(0);
        make.top.offset(0);
        make.bottom.offset(-90);
    }];
    
    [bgV addSubview:self.closeBtn];
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.top.offset(16);
        make.width.height.mas_equalTo(14);
    }];
    
    [bgV addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
       
        make.top.offset(88);
        make.left.offset(16);
        make.right.offset(-16);
    }];
    
    [bgV addSubview:self.openBtn];
    [self.openBtn mas_makeConstraints:^(MASConstraintMaker *make) {
       
        make.width.height.mas_equalTo(72);
        make.centerX.offset(0);
        make.centerY.equalTo(self.topImgV.mas_bottom).offset(-30);
    }];
    
    [bgV addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.bottom.offset(-27);
    }];
    
  
    
    [bgV addSubview:self.gainLab];
    [self.gainLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.greaterThanOrEqualTo(@16);
        make.right.lessThanOrEqualTo(@(-16));
        make.bottom.equalTo(self.desLab.mas_top).offset(-51);
        make.centerX.offset(-3);
    }];
    
    [bgV addSubview:self.gainIcon];
    [self.gainIcon mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.gainLab.mas_left).offset(-2);
        make.width.height.mas_equalTo(13);
        make.bottom.equalTo(self.gainLab).offset(-11);
    }];
    
    self.openBtn.hidden = YES;
    self.gainLab.hidden = YES;
    self.gainIcon.hidden = YES;
    self.desLab.hidden = YES;
    
    [self showPackageIsOpen:NO];
  
}


/// 是否显示
/// @param isOpen 显示
- (void)showPackageIsOpen:(BOOL)isOpen  {
    if (!isOpen) {
        
        self.openBtn.hidden = NO;
        self.gainLab.hidden = YES;
        self.gainIcon.hidden = YES;
        self.desLab.hidden = YES;
        
    } else {
        
        self.openBtn.hidden = YES;
    
        self.desLab.hidden = NO;
        
        [self.topImgV mas_updateConstraints:^(MASConstraintMaker *make) {
            make.bottom.offset(-160);
        }];
        
        if (MWCache.user.gender == GCGenderTypeMale) {
            self.desLab.text = @"已存入账户，可以去搭讪美女啦~";
            
            self.gainLab.hidden = NO;
            self.gainIcon.hidden = NO;
            self.gainLab.text = self.reward;
            
        } else {
            self.desLab.text = @"已存入账户，可提现哦~";
            
            self.gainLab.hidden = NO;
            self.gainIcon.hidden = YES;
            
            [self.gainLab mas_updateConstraints:^(MASConstraintMaker *make) {
                make.centerX.offset(0);
            }];
            
            NSString * str = [NSString stringWithFormat:@"%@积分",self.reward];
            NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:str];
            [attStr addAttributes:@{NSFontAttributeName:GCFont_Regular(14)} range:NSMakeRange(self.reward.length, str.length - self.reward.length)];
            self.gainLab.attributedText = attStr;
        }
        
    }
}

#pragma mark- Event

/// 关闭
- (void)closeAction {
    !self.closeBlk?:self.closeBlk();
}

/// 打开
- (void)openAction {
    [self showPackageIsOpen:YES];
}

#pragma mark- Getting

- (UIImageView *)topImgV {
    if (!_topImgV) {
        _topImgV = [[UIImageView alloc] init];
        _topImgV.image = [[GCModuleService imageNamed:@"alertRedTop"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 0, 30, 0) resizingMode:UIImageResizingModeStretch];
    }
    return _topImgV;
}
        
 
- (UIButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn = [UIButton new];
        [_closeBtn setImage:[GCModuleService imageNamed:@"alertCloseWhite"] forState:UIControlStateNormal];
        [_closeBtn addTarget:self action:@selector(closeAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _closeBtn;
}
        
 
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = GCColorFromString(@"FFDF6F");
        _titleLab.font = GCFont_Regular(18);
        _titleLab.textAlignment = NSTextAlignmentCenter;
        _titleLab.numberOfLines = 0;
    }
    return _titleLab;
}
        
 
- (UIButton *)openBtn {
    if (!_openBtn) {
        _openBtn = [UIButton new];
        [_openBtn setImage:[GCModuleService imageNamed:@"alertOpen"] forState:UIControlStateNormal];
        [_openBtn addTarget:self action:@selector(openAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _openBtn;
}
        
 
- (UIImageView *)gainIcon {
    if (!_gainIcon) {
        _gainIcon = [[UIImageView alloc] init];
        _gainIcon.image = [GCModuleService imageNamed:@"AlertCoin"];
    }
    return _gainIcon;
}
        
 
- (UILabel *)gainLab {
    if (!_gainLab) {
        _gainLab = [[UILabel alloc] init];
        _gainLab.textColor = [UIColor whiteColor];
        _gainLab.font = GCFont_GilroyBold(40);
    }
    return _gainLab;
}
        
 
- (UILabel *)desLab {
    if (!_desLab) {
        _desLab = [[UILabel alloc] init];
        _desLab.textColor = [UIColor colorWithWhite:1 alpha:0.5];
        _desLab.font = GCFont_Regular(12);
        _desLab.textAlignment = NSTextAlignmentCenter;
    }
    return _desLab;
}
   

@end
