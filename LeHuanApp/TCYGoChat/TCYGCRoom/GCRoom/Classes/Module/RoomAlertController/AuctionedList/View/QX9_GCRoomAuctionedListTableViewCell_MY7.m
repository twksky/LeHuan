//
//  GCRoomAuctionedListTableViewCell.m
//  GCRoom
//
//  Created by pst on 2022/6/23.
//

#import "QX9_GCRoomAuctionedListTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCRoomAuctionedRecordModel_MY7.h"
#import <GCPublic/GCCommonDatabase.h>

@interface QX9_GCRoomAuctionedListTableViewCell_MY7()
/** 头像 */
@property (nonatomic, strong) UIImageView *headerImg;
/** 昵称 */
@property (nonatomic, strong) UILabel *nicknameLab;
/** 基础信息lab */
@property (nonatomic, strong) UILabel *baseInfoLab;
/** 成交价格 */
@property (nonatomic, strong) UILabel *priceLab;
/* 剩余天数 */
@property(nonatomic,strong)UILabel *dayLab;
/** 关系 */
@property (nonatomic, strong) YYLabel *relationLab;

//标签父视图布局
@property (nonatomic, strong) UIView *infosView;
//真人认证标识
@property (nonatomic, strong) UIImageView *realPersonView;
//实名认证标识
@property (nonatomic, strong) UIImageView *realNameView;
//贵族标识
@property (nonatomic, strong) UIImageView *nobleView;
@end

@implementation QX9_GCRoomAuctionedListTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubview];
    }
    return self;
}
// 测试数据
-(QX9_GCRoomAuctionedRecordListModel_MY7 *)testData{
    QX9_GCRoomAuctionedRecordListModel_MY7 *testModel = QX9_GCRoomAuctionedRecordListModel_MY7.new;
    GCUserModel *userModel = MWCache.user;
    testModel.user = userModel;
    testModel.relation = @"兄弟姐妹关系";
    testModel.day = 1000;
    testModel.num = 1000;
    testModel.giftId = 6;
    return testModel;
    
}
#pragma mark -- data
-(void)setModel:(QX9_GCRoomAuctionedRecordListModel_MY7 *)model{
    _model = model;

    // 头像
    [self.headerImg sd_setImageWithURL:[NSURL URLWithString:[model.user.avatar gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_UserAvatar];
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
    /*
     * 获取礼物信息(本地)
     */
    GCGiftModel *giftModel = [GCCommonDatabase getGiftWithGid:model.giftId];
    // 成交价格
    self.priceLab.text = [NSString stringWithFormat:@"成交价：%d个%@",model.num,giftModel.name];
    // 剩余天数
    self.dayLab.text = model.day <= 0 ? @"已过期" : [NSString stringWithFormat:@"剩余%d天",model.day];
    // 关系
    self.relationLab.hidden = model.relation.length > 0 ? NO : YES;
    self.relationLab.text = model.relation;
    // 抗压缩
    [self.dayLab setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
}

#pragma mark -- UI

-(void)configSubview{
    [self headerImg];
    [self nicknameLab];
    [self baseInfoLab];
    [self priceLab];
    [self dayLab];
    [self relationLab];
}
/** headerImg */
-(UIImageView *)headerImg{
    if (!_headerImg) {
        _headerImg = [UIImageView new];
        GCViewRadius(_headerImg, 25);
        _headerImg.contentMode = UIViewContentModeScaleAspectFill;
        [self.contentView addSubview:_headerImg];
        [_headerImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.centerY.offset(0);
            make.width.height.mas_equalTo(50);
        }];
    }
    return _headerImg;
}
/** nicknameLab */
-(UILabel *)nicknameLab{
    if (!_nicknameLab) {
        _nicknameLab = [UILabel new];
        _nicknameLab.textColor = GCColor_Text1;
        _nicknameLab.font = GCFont_Regular(16);
        [self.contentView addSubview:_nicknameLab];
        [_nicknameLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(7);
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
        _baseInfoLab.textColor = GCColor_Text4;
        _baseInfoLab.font = GCFont_Regular(11);
        [self.contentView addSubview:_baseInfoLab];
        [_baseInfoLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(33);
            make.left.equalTo(self.nicknameLab.mas_left);
            make.height.mas_equalTo(18);
            make.width.mas_lessThanOrEqualTo((Screen_W - 80));
        }];
    }
    return _baseInfoLab;
}
/** priceLab */
-(UILabel *)priceLab{
    if (!_priceLab) {
        _priceLab = [UILabel new];
        _priceLab.textColor = GCColor_Text3;
        _priceLab.font = GCFont_Regular(11);
        [self.contentView addSubview:_priceLab];
        [_priceLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nicknameLab.mas_left);
            make.height.mas_equalTo(18);
            make.bottom.mas_equalTo(-7);
        }];
    }
    return _priceLab;
}
-(UILabel *)dayLab{
    if (!_dayLab) {
        _dayLab = [UILabel new];
        _dayLab.textColor = GCColor_Text4;
        _dayLab.font = GCFont_Regular(11);
        [self.contentView addSubview:_dayLab];
        [_dayLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.centerY.equalTo(self.nicknameLab);
            make.height.mas_equalTo(26);
        }];
    }
    return _dayLab;
}
/** relationLab */
-(YYLabel *)relationLab{
    if (!_relationLab) {
        _relationLab = [YYLabel new];
        _relationLab.textColor = GCColor_Text3;
        _relationLab.font = GCFont_Regular(11);
        _relationLab.textContainerInset = UIEdgeInsetsMake(2, 6, 2, 6);
        GCViewRadius(_relationLab, 6);
        _relationLab.backgroundColor = GCColor_Text7;
        [self.contentView addSubview:_relationLab];
        [_relationLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.centerY.equalTo(self.priceLab);
            make.height.mas_equalTo(22);
        }];
        
    }
    return _relationLab;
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
//            make.right.mas_equalTo(-16);
            make.right.lessThanOrEqualTo(self.dayLab.mas_left).mas_offset(-4);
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
// 更新标签UI
-(void)updateLabelUI{
    //顺序：真人认证、实名认证、用户贵族、
    for (UIView *view in self.infosView.subviews) {
        [view removeFromSuperview];
    }
    self.realPersonView = nil;
    self.realNameView = nil;
    self.nobleView = nil;
    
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
    if (infosViewArray.count) {
        UIView *tempView = infosViewArray[infosViewArray.count - 1];
        [tempView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.infosView);
        }];
    }
}
@end
