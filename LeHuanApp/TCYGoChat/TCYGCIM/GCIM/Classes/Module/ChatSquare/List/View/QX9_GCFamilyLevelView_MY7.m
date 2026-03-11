//
//  GCFamilyLevelView.m
//  GCIM
//
//  Created by Yufei on 2022/3/8.
//

#import "QX9_GCFamilyLevelView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>

@interface QX9_GCFamilyLevelView_MY7 ()
@property (nonatomic, strong) UIImageView * bgIconV;
@property (nonatomic, strong) UILabel * levelLab;


        

@end

@implementation QX9_GCFamilyLevelView_MY7

- (void)setLevel:(int)level {
//    self.levelLab.text =  [NSString stringWithFormat:@"%d",level];
    self.bgIconV.image = [GCIMModuleService imageNamed:[NSString stringWithFormat:@"level%d",level]];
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
    //view add
    [self addSubview:self.bgIconV];
    [self.bgIconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
        make.width.height.mas_equalTo(12);
    }];
    
    [self addSubview:self.levelLab];
    [self.levelLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.bgIconV);
    }];
    
}

#pragma mark- Event

#pragma mark- Getting

- (UIImageView *)bgIconV {
   if (!_bgIconV) {
       _bgIconV = [[UIImageView alloc] init];
       _bgIconV.image = [GCIMModuleService imageNamed:@"im_family_levelBg"];
   }
   return _bgIconV;
}
       

- (UILabel *)levelLab {
   if (!_levelLab) {
       _levelLab = [[UILabel alloc] init];
       _levelLab.textColor = GCColorFromString(@"3E58B2");
       _levelLab.font = GCFont_GilroyMedium(6.5);
       _levelLab.textAlignment = NSTextAlignmentCenter;
   }
   return _levelLab;
}


@end
