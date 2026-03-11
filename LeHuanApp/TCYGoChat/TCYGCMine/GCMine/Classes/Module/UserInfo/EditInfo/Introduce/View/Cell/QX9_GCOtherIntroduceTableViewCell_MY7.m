//
//  GCOtherIntroduceTableViewCell.m
//  GCMine
//
//  Created by pst on 2022/2/9.
//

#import "QX9_GCOtherIntroduceTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCOtherIntroduceTableViewCell_MY7 ()
/** 文本内容背景 */
@property (nonatomic, strong) UIView *textBgView;
/* 头像 */
@property(nonatomic,strong)UIImageView *headerImg;
/* 昵称 */
@property(nonatomic,strong)UILabel *nicknameLab;
/** 自我介绍 */
@property (nonatomic, strong) UILabel *contentLab;
/** 图片1（最多两张） */
@property (nonatomic, strong) UIImageView *picImg1;
/** 图片2（最多两张） */
@property (nonatomic, strong) UIImageView *picImg2;
@end

@implementation QX9_GCOtherIntroduceTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
    }
    return self;
}

#pragma mark -- data
-(void)setSexType:(GCGenderType)sexType{
    _sexType = sexType;
    if (sexType == GCGenderTypeMale) {
        self.headerImg.image = [GCMineModuleService imageNamed:@"mine_introduce_male_00"];
        self.nicknameLab.text = @"内敛的鸿志";
        self.contentLab.text = @"来自湖北，为人老实，性格沉稳。\n现在是北京普通公司的一名普通员工。\n喜欢旅游，想实现一些自我价值。\n望找一个兴趣相投的妹子谈一场永不分手的恋爱。\n年龄，外在都不是问题，人好就行。";
        self.picImg1.image = [GCMineModuleService imageNamed:@"mine_introduce_male_00"];
        self.picImg2.image = [GCMineModuleService imageNamed:@"mine_introduce_male_01"];
    }
    // 女
    else{
        self.headerImg.image = [GCMineModuleService imageNamed:@"mine_introduce_female_00"];
        self.nicknameLab.text = @"南瓜不睡觉";
        self.contentLab.text = @"自我描述：\n我是来自江苏的姑娘，待人真诚但是有些慢热，需要一定的沟通才会慢慢放开自己。虽然很爱吃，但也很重视身材管理，毕竟嘴不能停，腿也不能胖！我非常喜欢旅游，特别是去有海的地方，我觉得那样的地方都很浪漫。没事的时候就看看电影，逛逛街。\n另一半的要求：\n是个身高控，对身高的要求会比较严格~\n希望对方有一个有趣的灵魂，因为这样聊起天来不会冷场\n爱干净的男生在我这里非常加分哦！\n最重要的是要有上进心，懂礼貌，成熟稳重\n会尊重我和理解我";
        self.picImg1.image = [GCMineModuleService imageNamed:@"mine_introduce_female_00"];
        self.picImg2.image = [GCMineModuleService imageNamed:@"mine_introduce_female_01"];
    }
}

#pragma mark -- UI

-(void)configSubviews{
    [self textBgView];
    [self headerImg];
    [self nicknameLab];
    [self contentLab];
    [self picImg1];
    [self picImg2];
}
/** textBgView */
- (UIView *)textBgView{
    if (!_textBgView) {
        _textBgView = [UIView new];
        _textBgView.backgroundColor = GCColorFromString(@"F7F7F8");
        GCViewRadius(_textBgView, 16);
        [self.contentView addSubview:_textBgView];
        [_textBgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(26);
            make.right.mas_equalTo(-26);
            make.top.mas_equalTo(10);
//            make.bottom.mas_equalTo(-16);
        }];
    }
    return _textBgView;
}
-(UIImageView *)headerImg{
    if (!_headerImg) {
        _headerImg = [UIImageView new];
        _headerImg.contentMode = UIViewContentModeScaleAspectFill;
        _headerImg.image = [GCMineModuleService imageNamed:@"mine_introduce_temp"];
        GCViewRadius(_headerImg, 6);
        [self.textBgView addSubview:_headerImg];
        [_headerImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(30, 30));
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(16);
        }];
    }
    return _headerImg;
}
-(UILabel *)nicknameLab{
    if (!_nicknameLab) {
        _nicknameLab = [UILabel new];
        _nicknameLab.textColor = GCColor_Text1;
        _nicknameLab.text = @"现在都是假数据，产品还未给本地数据";
        _nicknameLab.font = GCFont_Semibold(14);
        [self.textBgView addSubview:_nicknameLab];
        [_nicknameLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.headerImg.mas_right).mas_offset(6);
            make.centerY.mas_equalTo(self.headerImg);
            make.height.mas_equalTo(26);
            make.right.mas_equalTo(-10);
        }];
    }
    return _nicknameLab;
}
/** contentLab */
-(UILabel *)contentLab{
    if (!_contentLab) {
        _contentLab = [UILabel new];
        _contentLab.textColor = GCColor_Text1;
        _contentLab.font = GCFont_Regular(14);
        _contentLab.text = @"做个自我介绍吧，可以讲讲你的兴趣爱好、性格、成长经历、家庭背景等。请如实填写，不真实不走心的资料审核时会被拒绝，请勿填写联系方式哦~";
        _contentLab.numberOfLines = 0;
        [self.textBgView addSubview:_contentLab];
        [_contentLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.headerImg.mas_bottom).mas_offset(10);
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.bottom.mas_equalTo(-16);
        }];
    }
    return _contentLab;
}
/** picImg1 */
-(UIImageView *)picImg1{
    if (!_picImg1) {
        _picImg1 = [UIImageView new];
        _picImg1.contentMode = UIViewContentModeScaleAspectFill;
        GCViewRadius(_picImg1, 8);
        _picImg1.image = [GCMineModuleService imageNamed:@"mine_introduce_temp"];
        CGFloat h = ((Screen_W - 62* 2) * (299/251.0));
        [self.contentView addSubview:_picImg1];
        [_picImg1 mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(62);
            make.right.mas_equalTo(-62);
            make.top.mas_equalTo(self.textBgView.mas_bottom).mas_offset(16);
            make.height.mas_equalTo(h);
            make.width.mas_equalTo((Screen_W - 62* 2));
        }];
    }
    return _picImg1;
}
/** picImg2 */
-(UIImageView *)picImg2{
    if (!_picImg2) {
        _picImg2 = [UIImageView new];
        _picImg2.contentMode = UIViewContentModeScaleAspectFill;
        GCViewRadius(_picImg2, 8);
        _picImg2.image = [GCMineModuleService imageNamed:@"mine_introduce_temp"];
        CGFloat h = ((Screen_W - 62* 2) * (299/251.0));
        [self.contentView addSubview:_picImg2];
        [_picImg2 mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(62);
            make.right.mas_equalTo(-62);
            make.top.mas_equalTo(self.picImg1.mas_bottom).mas_offset(16);
            make.height.mas_equalTo(h);
            make.bottom.mas_equalTo(-16);
            make.width.mas_equalTo((Screen_W - 62* 2));
        }];
    }
    return _picImg2;
}
@end
