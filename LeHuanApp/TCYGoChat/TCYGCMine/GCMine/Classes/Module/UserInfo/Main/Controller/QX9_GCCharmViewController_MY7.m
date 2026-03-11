//
//  GCCharmViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/26.
//

#import "QX9_GCCharmViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import "QX9_GCLevelSlider_MY7.h"
#import <GCPublic/QX9_GCSignView_MY7.h>
#import <GCPublic/UIButton+Extension.h>
 

@interface QX9_GCCharmViewController_MY7 ()

/// 头像
@property (nonatomic, strong) UIImageView * headerImgV;

/// 等级名称
@property (nonatomic, strong) QX9_GCSignView_MY7 * signV;

/// 经验
@property (nonatomic, strong) UILabel * valueLab;

/// 等级
@property (nonatomic, strong) UILabel * levelLab;

/// 距离升级差多少经验
@property (nonatomic, strong) UILabel * levelLeaveLab;


/// 等级左侧
@property (nonatomic, strong) QX9_GCSignView_MY7 * leftSignV;
/// 等级右侧
@property (nonatomic, strong) QX9_GCSignView_MY7 * rightSignV;
/// 等级进度
@property (nonatomic, strong) QX9_GCLevelSlider_MY7 * slider;


@property (nonatomic, strong) GCUserDetailModel * user;

@end

@implementation QX9_GCCharmViewController_MY7

/// 用户详情数据
/// @param user 用户
- (void)setUserInfo:(GCUserDetailModel *)user {
    _user = user;
}

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupView];
    [self setData];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
#pragma mark- initUI
// ui布局初始化
- (void)setupView {
    [self initNavigationItemWithTitle:@"我的魅力等级" backgroundColor:nil showLine:NO];
    UIImageView * bgV = [UIImageView new];
    bgV.image = [GCMineModuleService imageNamed:@"charmDetailBg"];
    [self.view addSubview:bgV];
    [bgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    //头像
    [self.view addSubview:self.headerImgV];
    [self.headerImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(100);
        make.centerX.offset(0);
        make.top.offset(45 + NaviBar_H);
    }];
    self.headerImgV.layer.cornerRadius = 100/2;
    self.headerImgV.clipsToBounds = YES;
    
    //头像底下的 等级标签
    [self.view addSubview:self.signV];
    [self.signV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.headerImgV.mas_bottom).offset(30);
        make.centerX.offset(0);
        make.bottom.equalTo(self.headerImgV.mas_bottom).offset(5);
    }];
    [_signV setDataWithType:GCSignViewTypeFavoriteBig level:@"" iconUrl:@""];
    
    //经验
    [self.view addSubview:self.valueLab];
    [self.valueLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.headerImgV);
        make.centerX.equalTo(self.view).multipliedBy(0.5).offset(-30);
    }];
    //等级
    [self.view addSubview:self.levelLab];
    [self.levelLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.headerImgV);
        make.centerX.equalTo(self.view).multipliedBy(1.5).offset(30);
    }];

    
    //进度
    [self.view addSubview:self.slider];
    [self.slider mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(20);
        make.right.offset(-20);
        make.top.equalTo(self.headerImgV.mas_bottom).offset(33);
        make.height.mas_equalTo(30);
    }];
    
    QX9_GCSignView_MY7 * leftSignV = [QX9_GCSignView_MY7 new];
    [leftSignV setDataWithType:GCSignViewTypeFavorite level:@"1" iconUrl:@""];
    
    QX9_GCSignView_MY7 * rightSignV = [QX9_GCSignView_MY7 new];
    [rightSignV setDataWithType:GCSignViewTypeFavorite level:@"1" iconUrl:@""];
    [self.slider setLeftV:leftSignV rightV:rightSignV];
    self.leftSignV = leftSignV;
    self.rightSignV = rightSignV;
    
    [self.slider setValueColorArr:@[GCColorFromString(@"#FFDEE9"),GCColorFromString(@"#FF70D3")] localArr:@[@0.3,@1]];
    
    
    [self.view addSubview:self.levelLeaveLab];
    [self.levelLeaveLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.bottom.equalTo(self.slider.mas_bottom).offset(-12);
    }];
    
    UILabel * levelUpTitleLab = [UILabel new];
    levelUpTitleLab.font = GCFont_Semibold(12);
    levelUpTitleLab.text  = @"如何升级";
    levelUpTitleLab.textColor = GCColorFromString(@"#FFAABE");
    [self.view addSubview:levelUpTitleLab];
    [levelUpTitleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.top.equalTo(self.slider.mas_bottom).offset(56);
    }];
    
    UIImageView * leftLineV = [UIImageView new];
    leftLineV.image = [GCMineModuleService imageNamed:@"lineLeft"];
    [self.view addSubview:leftLineV];
    [leftLineV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(levelUpTitleLab);
        make.right.equalTo(levelUpTitleLab.mas_left).offset(-10);
    }];
    
    UIImageView * rightLineV = [UIImageView new];
    rightLineV.image = [GCMineModuleService imageNamed:@"lineLeft"];
    [self.view addSubview:rightLineV];
    [rightLineV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(levelUpTitleLab);
        make.left.equalTo(levelUpTitleLab.mas_right).offset(10);
    }];
    
    [self.view layoutIfNeeded];
    
    NSArray * itemArrDic = @[@{@"icon":@"wealthRecGitf",@"title":@"收礼物"},
                             @{@"icon":@"wealthCallMeet",@"title":@"语音视频呼叫"},
                             @{@"icon":@"wealthVoiceMach",@"title":@"语音速配"},
                             
                             @{@"icon":@"wealthPrivateChat",@"title":@"私信聊天"},
                             @{@"icon":@"wealthMomentPraise",@"title":@"动态被赞或评论"},
                             @{@"icon":@"wealthVoiceSignaturePraise",@"title":@"语音签名被赞"},
    
                             @{@"icon":@"wealthPhotoPraise",@"title":@"照片被赞"},];
    
    NSInteger numOfLine = 3; //一行多少个
    CGFloat leftSpace = 16;
    CGFloat btnW = (Screen_W - leftSpace*2)/numOfLine;
    CGFloat btnH = 76;
    CGFloat betweenXSpace = (Screen_W - btnW*numOfLine - 2*leftSpace)/(numOfLine - 1);
    CGFloat betweenYSpace = 16;
    
    NSArray * dataArr = itemArrDic;
    
    UIButton * lastBtn = nil;
    
    for (int i = 0 ;i < dataArr.count; i ++) {
        //行
        int rowNum = i/numOfLine;
        //列
        int lineNum = i%numOfLine;
        
        NSDictionary * item = dataArr[i];
        
        UIButton * itemBtn = [UIButton new];
        itemBtn.tag = i;
        [itemBtn setTitle:item[@"title"] forState:UIControlStateNormal];
        [itemBtn setImage:[GCMineModuleService imageNamed:item[@"icon"]] forState:UIControlStateNormal];
        [itemBtn setTitleColor:GCColorFromString(@"#87656B") forState:UIControlStateNormal];
        itemBtn.titleLabel.font = GCFont_Regular(12);
//        [itemBtn addTarget:self action:@selector(itemBtnAction:) forControlEvents:UIControlEventTouchUpInside];
        [itemBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:5];
        itemBtn.userInteractionEnabled = NO;
        [self.view addSubview:itemBtn];
        
        [itemBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            //x
            make.left.offset((btnW + betweenXSpace)*lineNum + leftSpace);
            
            //y
            make.top.offset((btnH + betweenYSpace)*rowNum + levelUpTitleLab.bottom + 10);
            
            make.height.mas_equalTo(btnH);
            make.width.mas_equalTo(btnW);
            //bottom
//            if (i == dataArr.count - 1) {
//                make.bottom.offset(-SPACE_EDGE);
//            }
        }];
        
        if (i == dataArr.count - 1) {
            lastBtn = itemBtn;
        }
        
    }
    
   
}

/// 数据装载
- (void)setData {
    
    [self.headerImgV sd_setImageWithURL:[NSURL URLWithString:_user.user.avatar] placeholderImage:PlaceholderImage_Default];
    
    [self.signV setDataWithType:GCSignViewTypeFavoriteBig level:[NSString stringWithFormat:@"%d",_user.user.charm.level] iconUrl:@""];
    self.signV.showText = _user.user.charm.name;
    
   self.valueLab.attributedText = [self setLabTitle:@"魅力值" value:[NSString stringWithFormat:@"%.2f",_user.user.charm.exp/100.0]];
   self.levelLab.attributedText = [self setLabTitle:@"等级" value: [NSString stringWithFormat:@"%d",_user.user.charm.level]];

    CGFloat nextLevelExp = _user.user.charm.nextLevelExp/100.0; //当前
    self.levelLeaveLab.text =  [NSString stringWithFormat:@"距离升级还差：%.2f",(nextLevelExp - _user.user.charm.exp/100.0 > 0)?(nextLevelExp - _user.user.charm.exp/100.0):0];
    
    CGFloat levelProgress = _user.user.charm.exp/100*1.0/nextLevelExp;
    [self.slider setValue:levelProgress];
    
    [self.leftSignV setDataWithType:GCSignViewTypeFavorite level:[NSString stringWithFormat:@"%d",_user.user.charm.level] iconUrl:@""];
    [self.rightSignV setDataWithType:GCSignViewTypeFavorite level:[NSString stringWithFormat:@"%d",_user.user.charm.level + 1] iconUrl:@""];
}

- (NSAttributedString *)setLabTitle:(NSString *)title value:(NSString *)value {
    NSString * str = [NSString stringWithFormat:@"%@\n%@",value,title];
    NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:str];
    [attStr addAttributes:@{NSForegroundColorAttributeName:GCColor_Text1,NSFontAttributeName:GCFont_GilroyBold(26)} range:NSMakeRange(0, value.length)];
    [attStr addAttributes:@{NSForegroundColorAttributeName:GCColor_Text4,NSFontAttributeName:GCFont_Regular(12)} range:NSMakeRange(value.length,str.length - value.length)];
    
    return attStr;
}

#pragma mark- Event

#pragma mark- Getting
- (UIImageView *)headerImgV {
    if (!_headerImgV) {
        _headerImgV = [[UIImageView alloc] init];
        _headerImgV.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _headerImgV;
}
        
 
- (QX9_GCSignView_MY7 *)signV {
    if (!_signV) {
        _signV = [[QX9_GCSignView_MY7 alloc] init];
        
    }
    return _signV;
}
        
 
- (UILabel *)valueLab {
    if (!_valueLab) {
        _valueLab = [[UILabel alloc] init];
        _valueLab.textColor = GCColor_Text1;
        _valueLab.font = GCFont_GilroyBold(26);
        _valueLab.textAlignment = NSTextAlignmentCenter;
        _valueLab.numberOfLines = 0;
    }
    return _valueLab;
}
        
 
- (UILabel *)levelLab {
    if (!_levelLab) {
        _levelLab = [[UILabel alloc] init];
        _levelLab.textColor = GCColor_Text1;
        _levelLab.font = GCFont_GilroyBold(26);
        _levelLab.textAlignment = NSTextAlignmentCenter;
        _levelLab.numberOfLines = 0;
    }
    return _levelLab;
}

- (UILabel *)levelLeaveLab {
    if (!_levelLeaveLab) {
        _levelLeaveLab = [[UILabel alloc] init];
        _levelLeaveLab.textColor = GCColor_Text4;
        _levelLeaveLab.font = GCFont_Regular(9);
    }
    return _levelLeaveLab;
}
   

 
- (QX9_GCLevelSlider_MY7 *)slider {
    if (!_slider) {
        _slider = [[QX9_GCLevelSlider_MY7 alloc] init];
    }
    return _slider;
}

@end
