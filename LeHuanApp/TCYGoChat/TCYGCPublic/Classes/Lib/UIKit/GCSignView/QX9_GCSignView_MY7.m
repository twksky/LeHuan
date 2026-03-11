//
//  GCSignView.m
//  GCMine
//
//  Created by Yufei on 2022/1/15.
//

#import "QX9_GCSignView_MY7.h"
#import <GCPublic/GCPublic.h>
 

@interface QX9_GCSignView_MY7 ()

/// 图标
@property (nonatomic, strong) UIImageView * iconV;
/// 图标背景
@property (nonatomic, strong) UIImageView * iconBgV;
/// 等级
@property (nonatomic, strong) UILabel * levelLab;


@property (nonatomic, assign) GCSignViewType type ;
@property (nonatomic, copy) NSString *level;
@property (nonatomic, copy) NSString *iconUrl;


@end

@implementation QX9_GCSignView_MY7

#pragma mark- Data
- (void)setShowText:(NSString *)showText {
    _showText = showText;
    self.levelLab.text = showText;
}

- (void)setDataWithType:(GCSignViewType)type level:(NSString *)level iconUrl:(NSString *)iconUrl {
    
    if (_type == type && [_level isEqualToString:level] && [_iconUrl isEqualToString:iconUrl]) {
        return;
    }
    
    _type = type;
    _level = level;
    _iconUrl = iconUrl;
    switch (type) {
        case GCSignViewTypeAgeMale:
        case GCSignViewTypeAgeFemale:
        {
            _iconV.contentMode = UIViewContentModeScaleToFill;
            [self.iconV mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.offset(0);
                make.top.offset(2);
                make.bottom.offset(-2);
                make.height.mas_equalTo(10);
                make.right.offset(0);
            }];
            [self.iconBgV removeFromSuperview];
            [self.levelLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.offset(10);
                make.top.offset(2);
                make.bottom.equalTo(self.iconV);
                make.right.equalTo(self.iconV.mas_right).offset(-5);
            }];
            [self.levelLab setContentHuggingPriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisHorizontal];
            
            self.iconV.image = [QX9_GCSignView_MY7 getSignImgWithType:type level:level];
            self.levelLab.text = level;
        }
            break;
        case GCSignViewTypeRich:
        case GCSignViewTypeFavorite:
        {
            _iconV.contentMode = UIViewContentModeScaleToFill;
            [self.iconV mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.top.bottom.offset(0);
                make.height.mas_equalTo(14);
                make.right.offset(0);
            }];
            [self.iconBgV removeFromSuperview];
            [self.levelLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.offset(14);
                make.top.offset(0);
                make.bottom.equalTo(self.iconV);
                make.right.equalTo(self.iconV.mas_right).offset(-5);
            }];
            [self.levelLab setContentHuggingPriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisHorizontal];
            
            self.iconV.image = [QX9_GCSignView_MY7 getSignImgWithType:type level:level];
            self.levelLab.text = level;
            
        }
            break;
        case GCSignViewTypeNoble:
        {
            self.iconV.contentMode = UIViewContentModeScaleAspectFit;
            [self.iconV mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.offset(0);
                make.top.offset(0);
                make.bottom.offset(0);
                make.height.width.mas_equalTo(14);
                make.right.offset(0);
            }];
            [self.iconBgV removeFromSuperview];
            [self.levelLab removeFromSuperview];
           
        }
            break;
            
        case GCSignViewTypeRichGray:
        case GCSignViewTypeFavoriteGray:
        {
            self.iconV.image = [GCModuleService imageNamed:@"charmGray"];
            self.iconBgV.image = [[GCModuleService imageNamed:@"charmGrayBg"] resizableImageWithCapInsets:UIEdgeInsetsMake(5, 10, 5, 5) resizingMode:UIImageResizingModeStretch];
            self.levelLab.text = level;
        }
            break;
        case GCSignViewTypeRichBig:
        case GCSignViewTypeFavoriteBig:
        {
            _iconV.contentMode = UIViewContentModeScaleToFill;
            [self.iconV mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.offset(0);
                make.top.offset(0);
                make.bottom.offset(0);
                make.height.mas_equalTo(28);
                make.width.mas_equalTo(82);
                make.right.offset(0);
            }];
            [self.iconBgV removeFromSuperview];
            [self.levelLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.offset(28);
                make.top.offset(0);
                make.bottom.equalTo(self.iconV);
                make.right.equalTo(self.iconV.mas_right).offset(-5);
            }];
            self.levelLab.font = GCFont_Semibold(11);
            
            self.iconV.image = [QX9_GCSignView_MY7 getSignImgWithType:type level:level];
            self.levelLab.text = level;
            
            
            
        }
            break;
            
        default:
            break;
           
            
    }
    if (iconUrl.length) {

        [self.iconV sd_setImageWithURL:[NSURL URLWithString:iconUrl] placeholderImage:PlaceholderImage_Default];
    }
}


/// 显示图片
/// @param type 类型
/// @param level 等级
+ (UIImage *)getSignImgWithType:(GCSignViewType)type level:(NSString *)level {
    
    
    if (type == GCSignViewTypeAgeMale || type == GCSignViewTypeAgeFemale) {

        UIImage * img = [GCModuleService imageNamed:(type == GCSignViewTypeAgeMale)?@"signMaleAge":@"signFemaleAge"];
        return [img resizableImageWithCapInsets:UIEdgeInsetsMake(img.size.height/2, 10, img.size.height/2, img.size.width/2) resizingMode:UIImageResizingModeStretch];
    }
    
    int levelNum = [level intValue];
    NSString * levelIconStr = nil;
    NSString * imgStr = nil;
    
    if (levelNum >= 1 && levelNum <=3) {
        levelIconStr  = @"1";
    }
    else if (levelNum >= 4 && levelNum <=9) {
        levelIconStr  = @"2";
    }
    else if (levelNum >= 10 && levelNum <=15) {
        levelIconStr  = @"3";
    }
    else if (levelNum >= 16 && levelNum <=21) {
        levelIconStr  = @"4";
    }
    else if (levelNum >= 22 && levelNum <=27) {
        levelIconStr  = @"5";
    }
    else if (levelNum >= 28 && levelNum <=36) {
        levelIconStr  = @"6";
    }
    else if (levelNum >= 37 && levelNum <=45) {
        levelIconStr  = @"7";
    }
    else if (levelNum >= 46 && levelNum <=50) {
        levelIconStr  = @"8";
        
    } else {
        //默认 1
        levelIconStr  = @"1";
    }
    
    
    if (type == GCSignViewTypeRich) {
        //财富
        imgStr =  [NSString stringWithFormat:@"wealthLevel%@",levelIconStr];
    } else if (type == GCSignViewTypeFavorite) {
        //魅力
        imgStr =  [NSString stringWithFormat:@"charmLevel%@",levelIconStr];
    }
    
    else if (type == GCSignViewTypeRichBig) {
        //财富详情大图标
        imgStr =  [NSString stringWithFormat:@"wealthBigLevel%@",levelIconStr];
    }
    else if (type == GCSignViewTypeFavoriteBig) {
        //魅力详情大图标
        imgStr =  [NSString stringWithFormat:@"charmBigLevel%@",levelIconStr];
    }

    UIImage * img = [GCModuleService imageNamed:imgStr];
    return [img resizableImageWithCapInsets:UIEdgeInsetsMake(img.size.height/2, 15, img.size.height/2, img.size.width/2) resizingMode:UIImageResizingModeStretch];
}

/// 显示魅力、富豪等级 44*44图片
/// @param type 类型
/// @param level 等级
+ (UIImage *)getWealthOrCharmWithType:(GCSignViewType)type level:(NSString *)level {

    
    int levelNum = [level intValue];
    NSString * levelIconStr = nil;
    
    if (levelNum >= 1 && levelNum <=3) {
        levelIconStr  = @"1";
    }
    else if (levelNum >= 4 && levelNum <=9) {
        levelIconStr  = @"2";
    }
    else if (levelNum >= 10 && levelNum <=15) {
        levelIconStr  = @"3";
    }
    else if (levelNum >= 16 && levelNum <=21) {
        levelIconStr  = @"4";
    }
    else if (levelNum >= 22 && levelNum <=27) {
        levelIconStr  = @"5";
    }
    else if (levelNum >= 28 && levelNum <=36) {
        levelIconStr  = @"6";
    }
    else if (levelNum >= 37 && levelNum <=45) {
        levelIconStr  = @"7";
    }
    else if (levelNum >= 46 && levelNum <=50) {
        levelIconStr  = @"8";
        
    } else {
        //默认 1
        levelIconStr  = @"1";
    }

    UIImage * img = [GCModuleService imageNamed:[NSString stringWithFormat:@"%@_icon_44_lev%@",(type == GCSignViewTypeFavorite) ? @"charm" : @"wealth",levelIconStr]];
    return img;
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

// 配置界面
- (void)setupView {
    
    [self addSubview:self.iconBgV];
    [self.iconBgV mas_makeConstraints:^(MASConstraintMaker *make) {

        make.right.offset(0);
    }];
    
    [self addSubview:self.iconV];
    [self.iconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(0);
        make.top.offset(0);
        make.bottom.offset(0);
        
        make.width.height.mas_equalTo(14);
    }];
    
    [self.iconBgV mas_updateConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.iconV.mas_centerX);
        make.bottom.equalTo(self.iconV).offset(0);
    }];
    
   
    [self addSubview:self.levelLab];
    [self.levelLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.iconV.mas_right).offset(2);
        make.right.equalTo(self.iconBgV).offset(-4);
        make.top.offset(0);
        make.bottom.equalTo(self.iconBgV);
    }];
    
    [self addTarget:self action:@selector(clickAction) forControlEvents:UIControlEventTouchUpInside];
    
}

#pragma mark- Event

/// 点击响应
- (void)clickAction {
    !self.clickBlk?:self.clickBlk(self.type);
}

#pragma mark- Getting

- (UIImageView *)iconV {
   if (!_iconV) {
       _iconV = [[UIImageView alloc] init];
       _iconV.contentMode = UIViewContentModeBottom;

   }
   return _iconV;
}
       

- (UIImageView *)iconBgV {
   if (!_iconBgV) {
       _iconBgV = [[UIImageView alloc] init];
   }
   return _iconBgV;
}
       

- (UILabel *)levelLab {
   if (!_levelLab) {
       _levelLab = [[UILabel alloc] init];
       _levelLab.textColor = [UIColor whiteColor];
       _levelLab.font = GCFont_GilroyExtraBoldItalic(7);
   }
   return _levelLab;
}
  


@end
