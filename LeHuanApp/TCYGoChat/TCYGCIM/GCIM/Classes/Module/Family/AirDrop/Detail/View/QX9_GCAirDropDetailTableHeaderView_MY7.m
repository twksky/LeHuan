//
//  GCAirDropDetailTableHeaderView.m
//  AFBrowser
//
//  Created by pst on 2022/3/23.
//

#import "QX9_GCAirDropDetailTableHeaderView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCAriDropDetailGiftView_MY7.h"
@interface QX9_GCAirDropDetailTableHeaderView_MY7()
/* 背景图 */
@property(nonatomic,strong)UIImageView *bgImg;
/* headerImg */
@property(nonatomic,strong)UIImageView *headerImg;
/* 昵称  */
@property(nonatomic,strong)UILabel *nicknameLab;
/* TA召唤了空投 */
@property(nonatomic,strong)UILabel *descLab;
/* 礼物 */
@property(nonatomic,strong)QX9_GCAriDropDetailGiftView_MY7 *giftView;

/* 已领取的背景 */
@property(nonatomic,strong)UIView *giveBgView;
/* 已领取情况 */
@property(nonatomic,strong)UILabel *giveLab;
@end

@implementation QX9_GCAirDropDetailTableHeaderView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}

#pragma mark - UI

-(void)configSubview{
    [self bgImg];
    [self headerImg];
    [self nicknameLab];
    [self descLab];
    [self giftView];
    [self giveBgView];
    [self giveLab];
}

#pragma mark - data
-(void)setModel:(QX9_GCAirdropDetailModel_MY7 *)model{
    _model = model;
    // 头像
    [self.headerImg sd_setImageWithURL:[NSURL URLWithString:[model.record.sender.avatar gc_imageUrlWithQuality:40]]];
    // 昵称贵族红名
    self.nicknameLab.text = model.record.sender.disPlayName;
    if ([model.record.sender getRedNameRights]) {
        self.nicknameLab.textColor = GCColor_Main;
    }
    else{
        self.nicknameLab.textColor = GCColor_Text1;
    }
    // 副标题
    self.descLab.text = model.record.sender.gender == GCGenderTypeMale ? @"他召唤了空投" : @"她召唤了空投";
    
    // 礼物列表
    self.giftView.model = model;
    
    // 总金币数
    self.giveLab.text = [NSString stringWithFormat:@"已领取 %d/%d，共%lld/%lld金币",model.record.totalNum - model.record.leftNum,model.record.totalNum,model.record.totalCoinNum/100 - model.record.leftCoinNum/100,model.record.totalCoinNum/100];
}

#pragma mark - lazy
-(UIImageView *)bgImg{
    if (!_bgImg) {
        _bgImg = [UIImageView new];
        _bgImg.image = [GCIMModuleService imageNamed:@"airdrop_detail_bg"];
        [self addSubview:_bgImg];
        [_bgImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return _bgImg;
}
// 用户头像
-(UIImageView *)headerImg{
    if (!_headerImg) {
        _headerImg = [UIImageView new];
        _headerImg.contentMode = UIViewContentModeScaleAspectFill;
        GCViewBorderRadius(_headerImg, 40, 1.5, UIColor.whiteColor);
        [self addSubview:_headerImg];
        [_headerImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(80, 80));
            make.centerX.equalTo(self.mas_centerX);
            make.top.mas_equalTo(20 + NaviBar_H);
        }];
        // 跳转用户详情点击事件
        _headerImg.userInteractionEnabled = YES;
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(didTapToUserDetail)];
        [_headerImg addGestureRecognizer:singleTap];

    }
    return _headerImg;
}
-(UILabel *)nicknameLab{
    if (!_nicknameLab) {
        _nicknameLab = [UILabel new];
        _nicknameLab.textAlignment = 1;
        _nicknameLab.userInteractionEnabled = NO;
        _nicknameLab.textColor = GCColor_Text1;
        _nicknameLab.font = GCFont_Regular(16);
        [self addSubview:_nicknameLab];
        // 跳转用户详情点击事件
        _nicknameLab.userInteractionEnabled = YES;
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(didTapToUserDetail)];
        [_nicknameLab addGestureRecognizer:singleTap];
        [_nicknameLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.headerImg.mas_bottom).mas_offset(8);
            make.height.mas_equalTo(22);
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
        }];
    }
    return _nicknameLab;
}
-(UILabel *)descLab{
    if (!_descLab) {
        _descLab = [UILabel new];
        _descLab.textColor = GCColor_Text4;
        _descLab.font = GCFont_Regular(12);
        _descLab.textAlignment = 1;
//        _descLab.text = @"TA召唤了空投";
        [self addSubview:_descLab];
        [_descLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.nicknameLab.mas_bottom).mas_offset(2);
            make.height.mas_equalTo(16);
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
        }];
    }
    return _descLab;
}
-(QX9_GCAriDropDetailGiftView_MY7 *)giftView{
    if (!_giftView) {
        _giftView = [QX9_GCAriDropDetailGiftView_MY7 new];
        [self addSubview:_giftView];
        [_giftView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self);
            make.top.equalTo(self.descLab.mas_bottom).mas_offset(10);
            make.height.mas_equalTo(28);
        }];
    }
    return _giftView;
}
-(UIView *)giveBgView{
    if (!_giveBgView) {
        _giveBgView = [[UIView alloc] initWithFrame:CGRectMake(0, 332 - 88 + NaviBar_H - 46, Screen_W, 46)];
        _giveBgView.backgroundColor = [UIColor whiteColor];
        [self addSubview:_giveBgView];
        //单边圆角：
        UIBezierPath * maskPath = [UIBezierPath bezierPathWithRoundedRect:_giveBgView.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight cornerRadii:CGSizeMake(24, 24)];
        CAShapeLayer *maskLayer = [[CAShapeLayer alloc]init];
        maskLayer.frame = _giveBgView.bounds;
        maskLayer.path = maskPath.CGPath;
        _giveBgView.layer.mask = maskLayer;
        [_giveBgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.left.right.equalTo(self);
            make.height.mas_equalTo(46);
            
        }];
    }
    return _giveBgView;
}
-(UILabel *)giveLab{
    if (!_giveLab) {
        _giveLab = [UILabel new];
        _giveLab.textColor = GCColor_Text4;
        _giveLab.font = GCFont_Regular(12);
        [self.giveBgView addSubview:_giveLab];
        [_giveLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(22);
            make.left.mas_equalTo(20);
            make.height.mas_equalTo(18);
            make.right.mas_equalTo(0);
        }];
    }
    return _giveLab;
}
#pragma mark - aciton
// 跳转用户详情
-(void)didTapToUserDetail{
    !self.clickUserDetailActionHandler ?: self.clickUserDetailActionHandler(self.model.record.sender);
}
@end
