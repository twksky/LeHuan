//
//  GCHistoryListTableViewCell.m
//  AFBrowser
//
//  Created by pst on 2022/2/23.
//

#import "QX9_GCHistoryListTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCHistoryListTableViewCell_MY7 ()
/** 头像 */
@property (nonatomic, strong) UIImageView *headerImg;
//新人标识
@property (nonatomic, strong) UIButton *ntypeBtn;
/** 昵称 */
@property (nonatomic, strong) UILabel *nicknameLab;
/** 基础信息lab */
@property (nonatomic, strong) UILabel *baseInfoLab;
/** 私信/心动 */
@property (nonatomic, strong) UIImageView *likeOrChatImg;
/** 访问时间 */
@property (nonatomic, strong) UILabel *visitTimeLab;

//标签父视图布局
@property (nonatomic, strong) UIView *infosView;
//真人认证标识
@property (nonatomic, strong) UIImageView *realPersonView;
//实名认证标识
@property (nonatomic, strong) UIImageView *realNameView;
//贵族标识
@property (nonatomic, strong) UIImageView *nobleView;
@end

@implementation QX9_GCHistoryListTableViewCell_MY7

///新人标识背景图片
+(UIImage *)newSignImage {
    static UIImage *_newSignImg;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSArray *colors = @[GCColorFromStringA(@"#F53A67", 1.0),GCColorFromStringA(@"#FF82A0", 0.9)];
        _newSignImg = [UIImage mwui_imageWithGradientColors:colors type:MWUIImageGradientTypeHorizontal locations:nil size:CGSizeMake(25, 12) cornerRadiusArray:@[@0,@0,@6,@6]];
    });

    return _newSignImg;
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
    }
    return self;
}
#pragma mark -- data
- (void)setModel:(QX9_GCHistoryListItemModel_MY7 *)model{
    _model = model;
    // 头像
    [self.headerImg sd_setImageWithURL:[NSURL URLWithString:[model.user.avatar gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_UserAvatar];
    // 新人标识
    if(MWCache.user.isFemale){
        self.ntypeBtn.hidden = YES;
    }else{
        self.ntypeBtn.hidden = !model.user.isNew;
    }
   
    // 昵称贵族红名
    self.nicknameLab.text = model.user.disPlayName;
    if ([model.user getRedNameRights]) {
        self.nicknameLab.textColor = GCColor_Main;
    }
    else{
        self.nicknameLab.textColor = GCColor_Text1;
    }
    // 顺序：真人认证、实名认证、用户贵族、
    [self updateLabelUI];
    // 心动私信
    self.likeOrChatImg.image = model.user.liked ? [GCMineModuleService imageNamed:@"history_icon_gochat"] : [GCMineModuleService imageNamed:@"histroy_icon_like"];
    // 访问时间
    self.visitTimeLab.text = [NSDate timeYDWithTimestamp:model.createTime];
    // 顺序：所在地、年龄、职业、收入
    NSString *baseInfoString = @"";
    if (model.user.loc.city.length) {
        baseInfoString = model.user.loc.city;
    }
    if (model.user.birthDay > 0) {
        NSString *age = [NSDate getAgeWithTimeStap:model.user.birthDay];
        if (baseInfoString.length) {
            baseInfoString = [NSString stringWithFormat:@"%@｜%@岁",baseInfoString,age];
        }
        else{
            baseInfoString = [NSString stringWithFormat:@"%@岁",age];
        }
        
    }
    if (model.user.profession.length) {
        // 职业
        NSString *profession = model.user.profession;
        if ([profession containsString:@"-"]) {
            NSArray *tempArr = [model.user.profession componentsSeparatedByString:@"-"];
            if (tempArr.count == 2) {
                profession = tempArr[1];
                if ([profession isEqualToString:@"不限"]) {
                    profession = tempArr[0];
                }
            }
        }
        if (baseInfoString.length) {
            baseInfoString = [NSString stringWithFormat:@"%@｜%@",baseInfoString,profession];
        }
        else{
            baseInfoString = profession;
        }
    }
    NSString *incomeString = [model.user getIncomeStr];
    if (![incomeString isEqualToString:@"无"] && incomeString.length) {
        if (baseInfoString.length) {
            baseInfoString = [NSString stringWithFormat:@"%@｜%@",baseInfoString,incomeString];
        }
        else{
            baseInfoString = incomeString;
        }
    }
    self.baseInfoLab.text = baseInfoString;
}

#pragma mark -- UI

-(void)configSubviews{
    [self headerImg];
    [self nicknameLab];
    [self baseInfoLab];
    [self likeOrChatImg];
    [self visitTimeLab];
}
/** headerImg */
-(UIImageView *)headerImg{
    if (!_headerImg) {
        _headerImg = [UIImageView new];
        GCViewRadius(_headerImg, 6);
        _headerImg.contentMode = UIViewContentModeScaleAspectFill;
        [self.contentView addSubview:_headerImg];
        [_headerImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(10);
            make.width.height.mas_equalTo(80);
            make.bottom.mas_equalTo(-10);
        }];
    }
    return _headerImg;
}
- (UIButton *)ntypeBtn {
    if (!_ntypeBtn) {
        _ntypeBtn = [UIButton new];
        [_ntypeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_ntypeBtn setTitle:@"新人" forState:UIControlStateNormal];
        _ntypeBtn.titleLabel.font = GCFont_Semibold(9);
        _ntypeBtn.hidden = YES;
        [_ntypeBtn setBackgroundImage:[QX9_GCHistoryListTableViewCell_MY7 newSignImage] forState:UIControlStateNormal];
        [self.headerImg addSubview:_ntypeBtn];
        [_ntypeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.headerImg);
            make.top.mas_equalTo(5);
            make.height.mas_equalTo(12);
            make.width.mas_equalTo(25);
        }];
    }
    return _ntypeBtn;
}
/** nicknameLab */
-(UILabel *)nicknameLab{
    if (!_nicknameLab) {
        _nicknameLab = [UILabel new];
        _nicknameLab.textColor = GCColor_Text1;
        _nicknameLab.font = GCFont_Regular(16);
        [self.contentView addSubview:_nicknameLab];
        [_nicknameLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.headerImg.mas_top);
            make.left.equalTo(self.headerImg.mas_right).mas_offset(10);
            make.height.mas_equalTo(26);
            make.width.mas_lessThanOrEqualTo(160);
        }];
    }
    return _nicknameLab;
}
/** baseInfoLab */
-(UILabel *)baseInfoLab{
    if (!_baseInfoLab) {
        _baseInfoLab = [UILabel new];
        _baseInfoLab.textColor = GCColor_Text3;
        _baseInfoLab.font = GCFont_Regular(11);
        [self.contentView addSubview:_baseInfoLab];
        [_baseInfoLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.nicknameLab.mas_bottom).mas_offset(2);
            make.left.equalTo(self.nicknameLab.mas_left);
            make.height.mas_equalTo(18);
            make.width.mas_lessThanOrEqualTo((Screen_W - 80 - 16 * 2 - 54 - 10));
        }];
    }
    return _baseInfoLab;
}
/** likeOrChatImg */
-(UIImageView *)likeOrChatImg{
    if (!_likeOrChatImg) {
        _likeOrChatImg = [UIImageView new];
        _likeOrChatImg.userInteractionEnabled = YES;
        _likeOrChatImg.contentMode = UIViewContentModeScaleAspectFill;
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(likeOrChatTapAction)];
        [_likeOrChatImg addGestureRecognizer:singleTap];
        [self.contentView addSubview:_likeOrChatImg];
        [_likeOrChatImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.centerY.equalTo(self.headerImg.mas_centerY);
            make.width.mas_equalTo(54);
            make.height.mas_equalTo(24);
        }];
    }
    return _likeOrChatImg;
}
/** visitTimeLab */
-(UILabel *)visitTimeLab{
    if (!_visitTimeLab) {
        _visitTimeLab = [UILabel new];
        _visitTimeLab.textColor = GCColor_Text3;
        _visitTimeLab.font = GCFont_Regular(12);
        [self.contentView addSubview:_visitTimeLab];
        [_visitTimeLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nicknameLab.mas_left);
            make.height.mas_equalTo(22);
            make.bottom.equalTo(self.headerImg.mas_bottom);
        }];
    }
    return _visitTimeLab;
}
// 标签父视图
- (UIView *)infosView {
    if (!_infosView) {
        _infosView = [[UIView alloc] init];
        _infosView.layer.masksToBounds = YES;
        [self.contentView addSubview:_infosView];
        [_infosView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nicknameLab.mas_right).mas_offset(3);
            make.centerY.equalTo(self.nicknameLab.mas_centerY);
            make.height.mas_equalTo(22);
            make.right.mas_equalTo(-16);
        }];
    }
    return _infosView;
}
// 真人认证
- (UIImageView *)realPersonView {
    if (!_realPersonView) {
//        _realPersonView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 4, 35, 14)];
        _realPersonView = [UIImageView new];
        _realPersonView.image = [GCModuleService imageNamed:@"icon_label_real"];
//        _realPersonView.contentMode = UIViewContentModeCenter;
    }
    return _realPersonView;
}
// 实名认证
- (UIImageView *)realNameView {
    if (!_realNameView) {
//        _realNameView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 22, 22)];
        _realNameView = [UIImageView new];
        _realNameView.image = [GCModuleService imageNamed:@"icon_label_realname"];
//        _realNameView.contentMode = UIViewContentModeCenter;
        _realNameView.layer.masksToBounds = YES;
    }
    return _realNameView;
}
// 贵族
- (UIImageView *)nobleView {
    if (!_nobleView) {
//        _nobleView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 14, 14)];
        _nobleView = [UIImageView new];
        _nobleView.contentMode = UIViewContentModeScaleAspectFit;
    }
    return _nobleView;
}
#pragma mark -- action
// 点击搭讪/私信
-(void)likeOrChatTapAction{
    if ([self.delegate respondsToSelector:@selector(didLikeOrChatWithModel:)]) {
        [self.delegate didLikeOrChatWithModel:self.model];
    }
}
// 更新标签UI
-(void)updateLabelUI{
    //顺序：真人认证、实名认证、用户贵族、
    for (UIView *view in self.infosView.subviews) {
        [view removeFromSuperview];
    }
    NSMutableArray *infosViewArray = [NSMutableArray array];
    if (self.model.user.realAuth) {
        // 真人认证
        [infosViewArray addObject:self.realPersonView];
    }
    if (self.model.user.idAuth) {
        // 实名认证
        [infosViewArray addObject:self.realNameView];
    }
    if (self.model.user.noble.icon.length) {
        // 贵族
        [infosViewArray addObject:self.nobleView];
    }
    for (UIView *subView in infosViewArray) {
        [self.infosView addSubview:subView];
        // 真人认证
        if ([subView isEqual:self.realPersonView]) {
            [subView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.width.mas_equalTo(34);
                make.height.mas_equalTo(14);
                make.centerY.left.equalTo(self.infosView);
            }];
        }
        // 实名认证
        if ([subView isEqual:self.realNameView]) {
            [subView mas_makeConstraints:^(MASConstraintMaker *make) {
                if (infosViewArray.count > 1) {
                    UIView *tempView = [infosViewArray firstObject];
                    make.left.mas_equalTo(tempView.mas_right).mas_offset(3);
                }
                else{
                    make.left.mas_equalTo(self.infosView);
                }
                make.width.mas_equalTo(22);
                make.height.mas_equalTo(22);
                make.centerY.equalTo(self.infosView);
            }];
        }
        // 贵族
        if ([subView isEqual:self.nobleView]) {
            [subView mas_makeConstraints:^(MASConstraintMaker *make) {
                if (infosViewArray.count > 1) {
                    if (infosViewArray.count == 2) {
                        UIView *tempView = [infosViewArray firstObject];
                        make.left.mas_equalTo(tempView.mas_right).mas_offset(3);
                    }
                    else{
                        UIView *tempView = infosViewArray[1];
                        make.left.mas_equalTo(tempView.mas_right).mas_offset(3);
                    }
                }
                else{
                    make.left.mas_equalTo(self.infosView);
                }
                make.width.mas_equalTo(14);
                make.height.mas_equalTo(14);
                make.centerY.equalTo(self.infosView);
            }];
            [self.nobleView sd_setImageWithURL:[NSURL URLWithString:self.model.user.noble.icon] placeholderImage:PlaceholderImage_Default];
        }
    }
}
@end
