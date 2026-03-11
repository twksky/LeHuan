//
//  GCAuthCell.m
//  AFBrowser
//
//  Created by Yufei on 2022/2/17.
//

#import "QX9_GCAuthCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>


@interface QX9_GCAuthCell_MY7 ()

//数据
@property (nonatomic, strong) id  data;

/// 背景
@property (nonatomic, strong) UIView * bgV;

/// 图标
@property (nonatomic, strong) UIImageView * iconV;
//标题
@property (nonatomic, strong) UILabel * titleLab;
//描述
@property (nonatomic, strong) UILabel * desLab;

/// 认证 按钮
@property (nonatomic, strong) UIButton * authBtn;
     

/// 显示类型
@property (nonatomic, assign) GCAuthType type;

@end


@implementation QX9_GCAuthCell_MY7

- (void)setIconName:(NSString *)iconName title:(NSString *)title desc:(NSString *)desc isAuth:(GCAuthStatus)isAuth type:(GCAuthType)type {
    self.iconV.image = [GCMineModuleService imageNamed:iconName];
    self.titleLab.text = title;
    self.desLab.text = desc;
    
    self.type = type;
    
   
    
    if (isAuth == GCAuthStatusNone || isAuth == GCAuthStatusNo || isAuth == GCAuthStatusFail) {
        self.authBtn.enabled = YES;
        [self updateLayoutForLabWithDes:desc isAuth:NO];
        
        
    } else {
        if (isAuth == GCAuthStatusProcess) {
            [_authBtn setTitle:@"审核中" forState:UIControlStateDisabled];
    
            [self updateLayoutForLabWithDes:desc isAuth:NO];
        } else {
            [_authBtn setTitle:@"已认证" forState:UIControlStateDisabled];
            
            [self updateLayoutForLabWithDes:desc isAuth:YES];
            
        }
        self.authBtn.enabled = NO;
    }
    
    if (type == GCAuthTypeVoice) {
        [_authBtn setTitle:@"去录制" forState:UIControlStateNormal];
    } else {
        [_authBtn setTitle:@"去认证" forState:UIControlStateNormal];
    }
}

/// 更新布局
- (void)updateLayoutForLabWithDes:(NSString *)desc isAuth:(BOOL)isAuth {
    if (isAuth) {
        self.desLab.hidden = YES;
        [self.titleLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.iconV.mas_right).offset(8);
            make.centerY.offset(0);
        }];
    } else {
        if (!desc.length) {
            self.desLab.hidden = YES;
            [self.titleLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.iconV.mas_right).offset(8);
                make.centerY.offset(0);
            }];
        } else {
            self.desLab.hidden = NO;
            [self.titleLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.iconV.mas_right).offset(8);
                make.bottom.equalTo(self.iconV.mas_centerY);
            }];
            
            [self.bgV addSubview:self.desLab];
            [self.desLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.iconV.mas_right).offset(8);
                make.top.equalTo(self.iconV.mas_centerY);
            }];
        }
    }
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self setupView];
    }
    return self;
}

//布局
- (void)setupView {
    self.contentView.backgroundColor = [UIColor clearColor];
    self.backgroundColor = [UIColor clearColor];
    
    [self.contentView addSubview:self.bgV];
    [self.bgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.left.offset(16);
        make.right.offset(-16);
        make.bottom.offset(-16);
        make.height.mas_equalTo(88);
    }];
    self.bgV.layer.cornerRadius = 10;
    self.bgV.clipsToBounds = YES;
    
    
    [self.bgV addSubview:self.iconV];
    [self.iconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.height.width.mas_equalTo(48);
        make.centerY.offset(0);
    }];
    
    [self.bgV addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.iconV.mas_right).offset(8);
        make.bottom.equalTo(self.iconV.mas_centerY);
    }];
    
    [self.bgV addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.iconV.mas_right).offset(8);
        make.top.equalTo(self.iconV.mas_centerY);
    }];
    
    [self.bgV addSubview:self.authBtn];
    [self.authBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.centerY.offset(0);
        make.width.mas_equalTo(70);
        make.height.mas_equalTo(26);
    }];
}
#pragma mark- Event
- (void)authAcion {
    !self.authBlk?:self.authBlk(self.type);
}

#pragma mark- Getting
- (UIView *)bgV {
    if (!_bgV) {
        _bgV = [[UIView alloc] init];
        _bgV.backgroundColor = [UIColor whiteColor];
    }
    return _bgV;
}
        
 
- (UIImageView *)iconV {
    if (!_iconV) {
        _iconV = [[UIImageView alloc] init];
    }
    return _iconV;
}
        
 
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = GCColor_Text1;
        _titleLab.font = GCFont_Semibold(16);
    }
    return _titleLab;
}

- (UILabel *)desLab {
    if (!_desLab) {
        _desLab = [[UILabel alloc] init];
        _desLab.textColor = GCColor_Text4;
        _desLab.font = GCFont_Semibold(11);
    }
    return _desLab;
}
        
 
- (UIButton *)authBtn {
    if (!_authBtn) {
        _authBtn = [UIButton new];
        [_authBtn addTarget:self action:@selector(authAcion)  forControlEvents:UIControlEventTouchUpInside];
        [_authBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_authBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
        _authBtn.titleLabel.font = GCFont_Regular(12);
        
        [_authBtn setTitle:@"去认证" forState:UIControlStateNormal];
        
        
        [_authBtn setTitleColor:GCColor_Text3 forState:UIControlStateDisabled];
        [_authBtn setBackgroundImage:[UIImage imageWithColor:[UIColor whiteColor]] forState:UIControlStateDisabled];
        [_authBtn setTitle:@"已认证" forState:UIControlStateDisabled];
        
        _authBtn.layer.cornerRadius = 6;
        _authBtn.clipsToBounds = YES;
       
    }
    return _authBtn;
}


@end
