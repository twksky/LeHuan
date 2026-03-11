//
//  GCChatRoomDetailHeaderView.m
//  AFBrowser
//
//  Created by Yufei on 2022/2/10.
//

#import "QX9_GCChatRoomDetailHeaderView_MY7.h"
#import "QX9_GCExpSliderView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCFamilyLevelView_MY7.h"
#import "NSString+YYAdd.h"

@interface QX9_GCChatRoomDetailHeaderView_MY7 ()

/// 背景
@property (nonatomic, strong) UIImageView * bgImgV;

/// 头像
@property (nonatomic, strong) UIImageView * headerV;
/// 等级标识
@property (nonatomic, strong) QX9_GCFamilyLevelView_MY7 * levelSignV;


/// 公告
@property (nonatomic, strong) UILabel * desLab;

/// 查看更多
@property (nonatomic, strong) UIButton * moreDesBtn;

/// 经验进度
@property (nonatomic, strong) QX9_GCExpSliderView_MY7 * expSliderV;

/// 周威望
@property (nonatomic, strong) UIButton * weekRankBtn;

/// 总威望
@property (nonatomic, strong) UIButton * totalRankBtn;

/// 周排名文字
@property (nonatomic, strong) UILabel * weekRankLab;
/// 总排名文字
@property (nonatomic, strong) UILabel * totalRankLab;


/// 家族详情信息
@property (nonatomic, strong) GCFamilyDetailModel * detailInfo;

@end

@implementation QX9_GCChatRoomDetailHeaderView_MY7


/// 设置数据
/// @param data 数据
- (void)setData:(GCFamilyDetailModel *)data {
    
    self.detailInfo = data;
    
    [self.headerV sd_setImageWithURL:[NSURL URLWithString:[data.info.avatar gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_Default];
    
    self.levelSignV.level = data.info.level.level;
    
    self.desLab.text = data.info.manifesto;
    
    int64_t currLevelExp = data.info.level.exp;
    int64_t nextLevelExp = data.info.level.nextLevelExp; //当前
//    int64_t nextExpTotal = (data.info.level.exp + nextLevelExp); //下一级总经验
    int64_t nextExpTotal = nextLevelExp; //下一级总经验
    CGFloat levelProgress = (currLevelExp*1.0/nextExpTotal)?:0;
    
    [self.expSliderV setLeftText: [NSString stringWithFormat:@"lv%d",data.info.level.level] rightText:[NSString stringWithFormat:@"lv%d",data.info.level.level + 1] centerText: [NSString stringWithFormat:@"%lld/%lld",currLevelExp,nextExpTotal]];
    [self.expSliderV setValue:levelProgress];
    
    self.weekRankLab.text =  [NSString stringWithFormat:@"第%d名",data.weekRank];
    self.totalRankLab.text =  [NSString stringWithFormat:@"第%d名",data.totalRank];
    
    if (!self.desLab.text.length) {
        self.moreDesBtn.hidden = YES;
    } else {
        self.moreDesBtn.hidden = NO;
    }
    CGFloat height = [self.desLab.text heightForFont:GCFont_Regular(11) width:Screen_W-52];
    
    if (height > 20) {
        self.height = 209 + 70 + NaviBar_H;
    } else {
        self.height = 209 + 70 + NaviBar_H - 16;
    }
    
 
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
    [self addSubview:self.bgImgV];
    [self.bgImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.offset(0);
//        make.height.mas_equalTo(Screen_W*293.0/375);
    }];
    
    [self.bgImgV addSubview:self.headerV];
    [self.headerV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H + 10);
        make.centerX.offset(0);
        make.width.height.mas_equalTo(100);
    }];
    self.headerV.layer.cornerRadius = 50;
    self.headerV.layer.borderColor = [UIColor whiteColor].CGColor;
    self.headerV.layer.borderWidth = 3;
    self.headerV.clipsToBounds = YES;
    
    [self.bgImgV addSubview:self.levelSignV];
    [self.levelSignV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.headerV);
        make.width.height.mas_equalTo(26);
        make.bottom.equalTo(self.headerV).offset(8);
    }];
    
    [self.bgImgV addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(26);
        make.right.offset(-26);
//        make.height.greaterThanOrEqualTo(@20);
        make.top.equalTo(self.headerV.mas_bottom).offset(17);
    }];
    
    [self.bgImgV addSubview:self.moreDesBtn];
    [self.moreDesBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.top.equalTo(self.desLab.mas_bottom).offset(12);
        make.bottom.offset(-(12 + 9));
    }];
    
    [self.bgImgV addSubview:self.expSliderV];
    [self.expSliderV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.offset(0);
        make.height.mas_equalTo(9);
        make.top.equalTo(self.moreDesBtn.mas_bottom).offset(12);
    }];
    
    //威望
    UIView * expBg = [UIView new];
    expBg.backgroundColor = [UIColor whiteColor];
    [self addSubview:expBg];
    [expBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.bgImgV.mas_bottom);
        make.left.right.offset(0);
        make.height.mas_equalTo(70);
        make.bottom.offset(0);
    }];
    
    CGFloat height = [self systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = Screen_W;
    CGRect frame = self.frame;
    frame.size.height = height;
    frame.size.width = width;
    self.frame = frame;
    
    UILabel * labWeekDes = [UILabel new];
    labWeekDes.text = @"周威望";
    labWeekDes.textColor = GCColor_Text1;
    labWeekDes.font = GCFont_Regular(16);
    [expBg addSubview:labWeekDes];
    [labWeekDes mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(10);
        make.centerX.equalTo(expBg.mas_centerX).multipliedBy(0.5);
    }];
    
    UILabel * labTotalDes = [UILabel new];
    labTotalDes.text = @"总威望";
    labTotalDes.textColor = GCColor_Text1;
    labTotalDes.font = GCFont_Regular(16);
    [expBg addSubview:labTotalDes];
    [labTotalDes mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(10);
        make.centerX.equalTo(expBg.mas_centerX).multipliedBy(1.5);
    }];
    
    self.weekRankLab = [UILabel new];
    self.weekRankBtn = [self createBtnWithLeftIcon:@"im_room_exp_week" rightIcon:@"setting_icon_next_gray" text:@"第0名" valueLab:self.weekRankLab];
    [self.weekRankBtn addTarget:self action:@selector(weekRankAction) forControlEvents:UIControlEventTouchUpInside];
    [expBg addSubview:self.weekRankBtn];
    [self.weekRankBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.offset(-12);
//        make.width.mas_equalTo(113);
        make.height.mas_equalTo(22);
        make.centerX.equalTo(labWeekDes.mas_centerX);
    }];
    self.weekRankBtn.layer.cornerRadius = 11;
    self.weekRankBtn.clipsToBounds = YES;
    
    self.totalRankLab = [UILabel new];
    self.totalRankBtn = [self createBtnWithLeftIcon:@"im_room_exp_total" rightIcon:@"setting_icon_next_gray" text:@"第0名" valueLab:self.totalRankLab];
    [self.totalRankBtn addTarget:self action:@selector(totalRankAction) forControlEvents:UIControlEventTouchUpInside];
    [expBg addSubview:self.totalRankBtn];
    [self.totalRankBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.offset(-12);
//        make.width.mas_equalTo(113);
        make.height.mas_equalTo(22);
        make.centerX.equalTo(labTotalDes.mas_centerX);
    }];
    self.totalRankBtn.layer.cornerRadius = 11;
    self.totalRankBtn.clipsToBounds = YES;
    
}

#pragma mark- Event

/// 查看更多
- (void)moreAction {
    !self.moreDesBlk?:self.moreDesBlk(self.detailInfo.info.announcement);
}

/// 周
- (void)weekRankAction {
    !self.weekRankBlk?:self.weekRankBlk(self.detailInfo.info.familyId);
}

/// 总
- (void)totalRankAction {
    !self.totalRankBlk?:self.totalRankBlk(self.detailInfo.info.familyId);
}

#pragma mark- Getting


- (UIImageView *)bgImgV {
    if (!_bgImgV) {
        _bgImgV = [[UIImageView alloc] init];
        _bgImgV.image = [GCIMModuleService imageNamed:@"im_family_detail_headerBg"];
        _bgImgV.contentMode = UIViewContentModeScaleAspectFill;
        _bgImgV.userInteractionEnabled = YES;
    }
    return _bgImgV;
}
        
 
- (UIImageView *)headerV {
    if (!_headerV) {
        _headerV = [[UIImageView alloc] init];
    }
    return _headerV;
}



- (QX9_GCFamilyLevelView_MY7 *)levelSignV {
    if (!_levelSignV) {
        _levelSignV = [[QX9_GCFamilyLevelView_MY7 alloc] init];
    }
    return _levelSignV;
}
        
 
- (UILabel *)desLab {
    if (!_desLab) {
        _desLab = [[UILabel alloc] init];
        _desLab.textColor = [UIColor colorWithWhite:1 alpha:0.6];
        _desLab.font = GCFont_Regular(11);
        _desLab.numberOfLines = 2;
        _desLab.lineBreakMode = NSLineBreakByTruncatingTail;
        _desLab.textAlignment = NSTextAlignmentCenter;
    }
    return _desLab;
}
        
 
- (UIButton *)moreDesBtn {
    if (!_moreDesBtn) {
        _moreDesBtn = [UIButton new];
        [_moreDesBtn setTitle:@"查看全文" forState:UIControlStateNormal];
        [_moreDesBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_moreDesBtn addTarget:self action:@selector(moreAction)  forControlEvents:UIControlEventTouchUpInside];
        _moreDesBtn.titleLabel.font = GCFont_Regular(11);
    }
    return _moreDesBtn;
}
        
 
- (QX9_GCExpSliderView_MY7 *)expSliderV {
    if (!_expSliderV) {
        _expSliderV = [[QX9_GCExpSliderView_MY7 alloc] init];
        [_expSliderV setValueColorArr:@[GCColor_Red] localArr:@[@1]];
    }
    return _expSliderV;
}
        

        
- (UIButton *)createBtnWithLeftIcon:(NSString *)leftIcon rightIcon:(NSString *)rightIcon text:(NSString *)text valueLab:(UILabel *)valueLab {
    UIButton * btn = [UIButton new];
    btn.backgroundColor = GCColor_Background;
   
    UIImageView * leftImgV = [UIImageView new];
    leftImgV.image = [GCIMModuleService imageNamed:leftIcon];
    [btn addSubview:leftImgV];
    [leftImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(18);
        make.centerY.offset(0);
        make.left.offset(14);
    }];
    
    UIImageView * rightImgV = [UIImageView new];
    rightImgV.image = [GCIMModuleService imageNamed:rightIcon];
    [btn addSubview:rightImgV];
    [rightImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(12);
        make.centerY.offset(0);
        make.right.offset(-10);
    }];
    
    valueLab.font = GCFont_Regular(11);
    valueLab.textColor = GCColor_Text3;
    valueLab.text = text;
    [btn addSubview:valueLab];
    [valueLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.left.equalTo(leftImgV.mas_right).offset(4);
        make.right.lessThanOrEqualTo(rightImgV.mas_left).offset(-4);
    }];
    valueLab.numberOfLines = 1;
    
    return btn;
}


@end
