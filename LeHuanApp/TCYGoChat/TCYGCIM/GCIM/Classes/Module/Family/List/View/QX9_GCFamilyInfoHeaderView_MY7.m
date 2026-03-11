//
//  GCFamilyInfoHeaderView.m
//  GCIM
//
//  Created by Yufei on 2022/2/11.
//

#import "QX9_GCFamilyInfoHeaderView_MY7.h"
#import "QX9_GCFamilyDetailMemItemView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
#import "QX9_GCFamilyLevelView_MY7.h"

@interface QX9_GCFamilyInfoHeaderView_MY7 ()

//数据
@property (nonatomic, strong) GCFamilyDetailModel * data;

/// 头部触发按钮
@property (nonatomic, strong) UIButton * headerBtn;

/// 标题
@property (nonatomic, strong) UILabel * titleLab;

/// 方向图标
@property (nonatomic, strong) UIImageView * rightArrowImgV;

/// 族长头像
@property (nonatomic, strong) UIImageView * leaderHeaderV;

/// 家族名称
@property (nonatomic, strong) UILabel * familyNameLab;

/// 家族等级
@property (nonatomic, strong) QX9_GCFamilyLevelView_MY7 * familySignV;

/// 成员数
@property (nonatomic, strong) UILabel * memberNumLab;

/// 族长名称
@property (nonatomic, strong) UILabel * leaderNameLab;

/// 日威望
@property (nonatomic, strong) UILabel * expLab;

/// 公告
@property (nonatomic, strong) UILabel * desLab;

        

@end

@implementation QX9_GCFamilyInfoHeaderView_MY7

- (void)setInfoData:(GCFamilyDetailModel *)data {
    
    self.data = data;
    
    [self.leaderHeaderV sd_setImageWithURL:[NSURL URLWithString:[data.info.avatar gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_Default];

    self.memberNumLab.text =  [NSString stringWithFormat:@"(%lld)",data.info.memberNum];
    self.familyNameLab.text = data.info.name;
    self.leaderNameLab.attributedText = [self setAttrTitle:@"族长：" value:data.leader.info.disPlayName user:data.leader.info];
    
    
    self.expLab.attributedText = [self setAttrTitle:@"日威望值：" value: [NSString stringWithFormat:@"%lld",data.dayExp] user:nil];
    self.desLab.text = data.info.manifesto;
    
    self.familySignV.level = data.info.level.level;
    //成员
    CGFloat horItemNum = 5;
    CGFloat itemW = [QX9_GCFamilyDetailMemItemView_MY7 itemViewWidth];
    CGFloat edgeSpace = 16;
    CGFloat itemSpace = floor(Screen_W - 2*edgeSpace - itemW*horItemNum)/(horItemNum - 1);
    
    for (UIView * subV in  self.subviews) {
        if ([subV isKindOfClass:[QX9_GCFamilyDetailMemItemView_MY7 class]]) {
            [subV removeFromSuperview];
        }
    }
    if (data.members.count) {
        
        QX9_GCFamilyDetailMemItemView_MY7 * previousItemV = nil;
        
        NSInteger i = 0;
        for (GCFamilyMemberModel * member in data.members) {
            QX9_GCFamilyDetailMemItemView_MY7 * itemV = [[QX9_GCFamilyDetailMemItemView_MY7 alloc] init];
            itemV.tag = i;
            [itemV addTarget:self action:@selector(itemClickAction:) forControlEvents:UIControlEventTouchUpInside];
            [itemV setMemberInfo:member];
            [self addSubview:itemV];
            [itemV mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.leaderHeaderV.mas_bottom).offset(12);
                if (!previousItemV) {
                    make.left.offset(edgeSpace);
                } else {
                    make.left.equalTo(previousItemV.mas_right).offset(itemSpace);
                }
                make.bottom.offset(-10);
            }];
            previousItemV = itemV;
            
            i ++;
        }
        if (previousItemV) {
            //底部线
            UIView * bottomLine = [[UIView alloc] init];
            bottomLine.backgroundColor = GCColorFromString(@"FBFBFC");
            [self addSubview:bottomLine];
            [bottomLine mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.offset(16);
                make.right.offset(-16);
                make.height.mas_equalTo(3);
                make.bottom.offset(10);
            }];
            bottomLine.layer.cornerRadius = 1.5;
            bottomLine.clipsToBounds = YES;


        }
    }
    
}

/// 多属性文本
/// @param title 标题
/// @param value 内容
- (NSMutableAttributedString *)setAttrTitle:(NSString *)title value:(NSString *)value user:(GCUserModel *)user {
    NSString * str = [NSString stringWithFormat:@"%@%@",title,value.length?value:@""];
    NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:str];
    [attStr addAttributes:@{NSForegroundColorAttributeName:GCColor_Text1,NSFontAttributeName:GCFont_Regular(11)} range:NSMakeRange(0, title.length)];
    
    BOOL showRedName = [user getRedNameRights];
    [attStr addAttributes:@{NSForegroundColorAttributeName:showRedName?GCColor_Red :GCColor_Text3,NSFontAttributeName:GCFont_Regular(11)} range:NSMakeRange(title.length, str.length - title.length)];
    
    return attStr;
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
    self.backgroundColor = [UIColor whiteColor];
    
  
    
    //view add
    [self addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.top.offset(16);
    }];
    self.titleLab.text = @"我的家族";
    
    [self addSubview:self.rightArrowImgV];
    [self.rightArrowImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.width.height.mas_equalTo(16);
        make.centerY.equalTo(self.titleLab);
    }];
    
    
    [self addSubview:self.leaderHeaderV];
    [self.leaderHeaderV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.titleLab);
        make.width.height.mas_equalTo(80);
        make.top.equalTo(self.titleLab.mas_bottom).offset(13);
    }];
    self.leaderHeaderV.layer.cornerRadius = 15;
    self.leaderHeaderV.clipsToBounds = YES;
    
    [self addSubview:self.leaderNameLab];
    [self.leaderNameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.leaderHeaderV.mas_right).offset(15);
        make.right.equalTo(self.mas_centerX).offset(20);
        make.centerY.equalTo(self.leaderHeaderV);
    }];
    
    _leaderNameLab.userInteractionEnabled = NO;
//    [self.leaderNameLab addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(leaderNameClickAction)]];
    
    [self addSubview:self.expLab];
    [self.expLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.mas_centerX).offset(30);
        make.centerY.equalTo(self.leaderHeaderV);
    }];
    
    [self addSubview:self.familyNameLab];
    [self.familyNameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.leaderNameLab);
        make.bottom.equalTo(self.leaderNameLab.mas_top).offset(-8);
    }];
//    [self.familyNameLab setContentCompressionResistancePriority:UILayoutConstraintAxisHorizontal forAxis:UILayoutPriorityDefaultLow];
    
    [self addSubview:self.familySignV];
    [self.familySignV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.familyNameLab.mas_right);
        make.centerY.equalTo(self.familyNameLab);
        make.height.width.mas_equalTo(14);
    }];
    
    [self addSubview:self.memberNumLab];
    [self.memberNumLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.familySignV.mas_right).offset(10);
        make.centerY.equalTo(self.familyNameLab);
        make.right.lessThanOrEqualTo(@(-16));
    }];
    
    [self addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.leaderNameLab);
        make.right.offset(-16);
        make.top.equalTo(self.leaderNameLab.mas_bottom).offset(8);
    }];
    
    [self addSubview:self.headerBtn];
    [self.headerBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.top.offset(0);
//        make.bottom.equalTo(self.leaderHeaderV.mas_top).offset(-10);
        make.bottom.offset(0);
    }];
    [self sendSubviewToBack:self.headerBtn];
    
    
}

#pragma mark- Event
- (void)itemClickAction:(QX9_GCFamilyDetailMemItemView_MY7 *)sender {
    NSInteger index = sender.tag;
    !self.itemClickBlk?:self.itemClickBlk(self.data.members[index]);
}
- (void)leaderNameClickAction {
    !self.itemClickBlk?:self.itemClickBlk(self.data.leader);
}

/// 头部点击 跳转到家族详情
- (void)goDetailAction {
    !self.goDetailBlk?:self.goDetailBlk(self.data.info.familyId);
}

#pragma mark- Getting
- (UIButton *)headerBtn {
    if (!_headerBtn) {
        _headerBtn = [UIButton new];
        [_headerBtn addTarget:self action:@selector(goDetailAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _headerBtn;
}

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = GCColor_Text1;
        _titleLab.font = GCFont_Semibold(18);
    }
    return _titleLab;
}


- (UIImageView *)rightArrowImgV {
    if (!_rightArrowImgV) {
        _rightArrowImgV = [[UIImageView alloc] init];
        _rightArrowImgV.image = [GCIMModuleService imageNamed:@"setting_icon_next_gray"];
        _rightArrowImgV.userInteractionEnabled = NO;
    }
    return _rightArrowImgV;
}


- (UIImageView *)leaderHeaderV {
    if (!_leaderHeaderV) {
        _leaderHeaderV = [[UIImageView alloc] init];
        _leaderHeaderV.contentMode = UIViewContentModeScaleAspectFill;
        _leaderHeaderV.userInteractionEnabled = NO;
    }
    return _leaderHeaderV;
}


- (UILabel *)familyNameLab {
    if (!_familyNameLab) {
        _familyNameLab = [[UILabel alloc] init];
        _familyNameLab.textColor = GCColor_Text1;
        _familyNameLab.font = GCFont_Regular(14);
    }
    return _familyNameLab;
}


- (QX9_GCFamilyLevelView_MY7 *)familySignV {
    if (!_familySignV) {
        _familySignV = [[QX9_GCFamilyLevelView_MY7 alloc] init];
    }
    return _familySignV;
}


- (UILabel *)memberNumLab {
    if (!_memberNumLab) {
        _memberNumLab = [[UILabel alloc] init];
        _memberNumLab.textColor = GCColor_Text1;
        _memberNumLab.font = GCFont_Regular(14);
    }
    return _memberNumLab;
}


- (UILabel *)leaderNameLab {
    if (!_leaderNameLab) {
        _leaderNameLab = [[UILabel alloc] init];
        _leaderNameLab.textColor = GCColor_Text1;
        _leaderNameLab.font = GCFont_Regular(11);
        _leaderNameLab.userInteractionEnabled = YES;
    }
    return _leaderNameLab;
}


- (UILabel *)expLab {
    if (!_expLab) {
        _expLab = [[UILabel alloc] init];
        _expLab.textColor = GCColor_Text1;
        _expLab.font = GCFont_Regular(11);
    }
    return _expLab;
}


- (UILabel *)desLab {
    if (!_desLab) {
        _desLab = [[UILabel alloc] init];
        _desLab.textColor = GCColor_Text4;
        _desLab.font = GCFont_Regular(11);
        _desLab.numberOfLines = 2;
    }
    return _desLab;
}

@end
