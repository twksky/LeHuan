//
//  GCFamilyItemCell.m
//  AFBrowser
//
//  Created by Yufei on 2022/2/11.
//

#import "QX9_GCFamilyItemCell_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
#import <GCPublic/UIButton+Extension.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCFamilyLevelView_MY7.h"

@interface QX9_GCFamilyItemCell_MY7 ()


/// 头像
@property (nonatomic, strong) UIImageView * headerV;

/// 名称
@property (nonatomic, strong) UILabel * nameLab;

/// 等级
@property (nonatomic, strong) QX9_GCFamilyLevelView_MY7 * levelImgV;


/// 威望
@property (nonatomic, strong) UILabel * expLab;

/// 在线人数
@property (nonatomic, strong) UIButton * lineNumLab;

/// 描述
@property (nonatomic, strong) UILabel * desLab;

/// 去聊天按钮
@property (nonatomic, strong) UIButton * goChatBtn;


/// 数据
@property (nonatomic, strong) GCChatSquareItem * itemData;
     
@end


@implementation QX9_GCFamilyItemCell_MY7


- (void)setCellData:(GCChatSquareItem *)item {
    
    self.itemData = item;
    
    [self.headerV sd_setImageWithURL:[NSURL URLWithString:[item.family.avatar gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_Default];

    
    self.nameLab.text = item.family.name;
    
    NSString * expTitleStr = @"日威望值:";
    NSString * str = [NSString stringWithFormat:@"%@%lld",expTitleStr,item.dailyExp];
    NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:str];
    [attStr addAttributes:@{NSForegroundColorAttributeName:GCColor_Text1, NSFontAttributeName:GCFont_Regular(11)} range:NSMakeRange(0, expTitleStr.length)];
    [attStr addAttributes:@{NSForegroundColorAttributeName:GCColor_Text3, NSFontAttributeName:GCFont_Regular(11)} range:NSMakeRange(expTitleStr.length, str.length - expTitleStr.length)];
    self.expLab.attributedText = attStr;
    
    self.desLab.text = item.family.manifesto;

    self.levelImgV.level = item.family.level.level;
    
    [self setNumBtnValue:item.family.memberNum];
    
    if (MWCache.user.family.familyId == item.family.familyId) {

        self.goChatBtn.hidden = YES;
    }
    else{
        self.goChatBtn.hidden = NO;
    }
    BOOL hasRedPack = item.reward && item.reward.status == GCFamilyJoinRewardStatusOpen;
    UIImage *img = hasRedPack ? [GCIMModuleService imageNamed:@"im_family_join_redpack_red"] : nil;
    [self.goChatBtn setImage:img forState:UIControlStateNormal];
    [self.goChatBtn setTitle:hasRedPack ? @"领红包" : @"加入" forState:UIControlStateNormal];
}

/// 申请状态更新
/// @param status 申请状态
- (void)setCellApplyStatus:(GCFamilyApplyStatus)status {
    if (status == GCFamilyApplyStatusApply) {
//        [self.goChatBtn setTitle:@"申请中" forState:UIControlStateNormal];
    } else if (status == GCFamilyApplyStatusAccept) {
        self.goChatBtn.hidden = YES;
//        [self.goChatBtn setTitle:@"已加入" forState:UIControlStateNormal];
        !self.joinFamilySuccess?:self.joinFamilySuccess();
    } else if (status == GCFamilyApplyStatusNone) {
//        //自己的家族
////        self.goChatBtn.hidden = YES;
//
////        //跳转到 聊天详情
//        UIViewController * chatVc = [GCIMModuleService getChatViewControllerWithConversationId:self.itemData.family.familyId type:GCConversationTypeGroupChat];
//        [[GoChat currentVc].navigationController pushViewController:chatVc animated:YES];
        

    }
}

/// 在线人数
/// @param value 人数
- (void)setNumBtnValue:(int64_t)value {
    
    [_lineNumLab setImage:[GCIMModuleService imageNamed:@"im_room_person"] forState:UIControlStateNormal];
    _lineNumLab.titleLabel.font = GCFont_Regular(10);
    _lineNumLab.titleLabel.textColor = GCColor_Text4;
    [_lineNumLab setTitle: [NSString stringWithFormat:@"%lld",value] forState:UIControlStateNormal];
    [_lineNumLab layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:0];
  
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self setupView];
    }
    return self;
}

//布局
- (void)setupView {
    
    
    [self.contentView addSubview:self.headerV];
    [self.headerV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(50);
        make.left.top.offset(16);
    }];
    self.headerV.layer.cornerRadius = 6;
    self.headerV.clipsToBounds = YES;
    
    [self.contentView addSubview:self.goChatBtn];
    [self.goChatBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.headerV);
        make.right.offset(-16);
        make.height.mas_equalTo(26);
        make.width.mas_equalTo(68);
    }];
    
    [self.contentView addSubview:self.nameLab];
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(16);
        make.left.equalTo(self.headerV.mas_right).offset(9);
    }];
    
    [self.contentView addSubview:self.levelImgV];
    [self.levelImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLab.mas_right).offset(4);
        make.width.height.mas_equalTo(14);
        make.centerY.equalTo(self.nameLab);
        make.right.lessThanOrEqualTo(self.goChatBtn.mas_left).offset(-20);
    }];
    
    [self.contentView addSubview:self.expLab];
    [self.expLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.headerV.mas_centerY);
        make.left.equalTo(self.nameLab);
    }];
    
    [self.contentView addSubview:self.lineNumLab];
    [self.lineNumLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.expLab);
        make.left.equalTo(self.expLab.mas_right).offset(12);
    }];
    
    [self.contentView addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.expLab.mas_bottom).offset(2);
        make.left.equalTo(self.nameLab);
        make.right.equalTo(self.goChatBtn.mas_left).offset(-9);
        make.height.greaterThanOrEqualTo(@33);
        make.bottom.offset(-10);
    }];
}

#pragma mark- Event

/// 进入聊天室
- (void)goChatAction {
    !self.goJoinBlk?:self.goJoinBlk(self.itemData);
}

#pragma mark- Getting


- (UIImageView *)headerV {
    if (!_headerV) {
        _headerV = [[UIImageView alloc] init];
        _headerV.backgroundColor = GCColor_Background;
        _headerV.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _headerV;
}
        
 
- (UILabel *)nameLab {
    if (!_nameLab) {
        _nameLab = [[UILabel alloc] init];
        _nameLab.textColor = GCColor_Text1;
        _nameLab.font = GCFont_Regular(14);
    }
    return _nameLab;
}



- (QX9_GCFamilyLevelView_MY7 *)levelImgV {
    if (!_levelImgV) {
        _levelImgV = [[QX9_GCFamilyLevelView_MY7 alloc] init];
    }
    return _levelImgV;
}
        
        
 
- (UILabel *)expLab {
    if (!_expLab) {
        _expLab = [[UILabel alloc] init];
        _expLab.textColor = GCColor_Text1;
        _expLab.font = GCFont_Regular(11);
    }
    return _expLab;
}
        
 
- (UIButton *)lineNumLab {
    if (!_lineNumLab) {
        _lineNumLab = [UIButton new];
        [_lineNumLab setImage:[GCIMModuleService imageNamed:@"im_room_person"] forState:UIControlStateNormal];
        _lineNumLab.titleLabel.font = GCFont_Regular(11);
        [_lineNumLab setTitleColor:GCColor_Text4 forState:UIControlStateNormal];
        [_lineNumLab layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:0];
    }
    return _lineNumLab;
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
        
 
- (UIButton *)goChatBtn {
    if (!_goChatBtn) {
        _goChatBtn = [UIButton new];
        [_goChatBtn addTarget:self action:@selector(goChatAction)  forControlEvents:UIControlEventTouchUpInside];
        _goChatBtn.backgroundColor = [UIColor colorWithHexString:@"#F53A67" alpha:0.05];
        _goChatBtn.titleLabel.font = GCFont_Regular(12);
        [_goChatBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
        _goChatBtn.layer.cornerRadius = 6;
        _goChatBtn.clipsToBounds = YES;
        [_goChatBtn setTitle:@"加入" forState:UIControlStateNormal];
    }
    return _goChatBtn;
}
   

@end

