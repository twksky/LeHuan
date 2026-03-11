//
//  GCIntimacyLevelTableViewCell.m
//  GCIM
//
//  Created by 无涯 on 2022/8/3.
//

#import "QX9_GCIntimacyLevelTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
#import "QX9_GCIntimacyModel_MY7.h"
#import "AttributedStringCommon.h"

@interface QX9_GCIntimacyLevelTableViewCell_MY7 ()
///容器视图
@property (strong, nonatomic) UIView        *containerView;

/** icon */
@property (nonatomic, strong) UIImageView   *iconImgView;

/** 背景图片 */
@property (nonatomic, strong) UIImageView   *itemBgImgView;

/** 等级特权 */
@property (nonatomic, strong) UILabel       *levelLb;

/** 等级角标 */
@property (nonatomic, strong) UILabel       *cornerMarkLb;

/** 背景颜色图 */
@property (nonatomic, strong) NSArray<UIImage *> *itemBgImageAry;

@property (nonatomic, strong)UIImageView *awardIconImgView;
@property (nonatomic, strong)UILabel *awardLabel;




@end

@implementation QX9_GCIntimacyLevelTableViewCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupSubViews];
    }
    return self;
}

#pragma mark - 配置UI
- (void)setupSubViews {
    self.selectionStyle = UITableViewCellSelectionStyleNone;
    self.backgroundColor = UIColor.clearColor;
//    self.contentView.backgroundColor = UIColor.clearColor;
    [self.contentView   addSubview:self.containerView];
   
    
    [self.containerView addSubview:self.iconImgView];
    [self.containerView addSubview:self.itemBgImgView];
    [self.itemBgImgView addSubview:self.levelLb];
    [self.itemBgImgView addSubview:self.cornerMarkLb];
    
    [self.itemBgImgView addSubview:self.awardIconImgView];
    [self.itemBgImgView addSubview:self.awardLabel];
    
   
    
    [self setupLayout];
    
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self.cornerMarkLb roundCornerRadius:@[@(0.0),@(8.5),@(0.0),@(8.5)]];
    });
    
    
}

#pragma mark - UI布局
- (void)setupLayout {
    [self.containerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView).insets(UIEdgeInsetsMake(0, 0, 0, 0));
    }];
    [self.iconImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.centerY.offset(0);
        make.width.height.offset(28);
    }];
    
    [self.itemBgImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.iconImgView.mas_right).offset(10);
        make.right.offset(-30);
        make.centerY.offset(0);
        make.height.offset(46);
    }];
    
    [self.levelLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(15);
        make.centerY.offset(0);
    }];
    
    [self.cornerMarkLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.top.offset(0);
        make.size.mas_equalTo(CGSizeMake(45, 17));
    }];
    
    [self.awardIconImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(2);
        make.right.offset(-24);
        make.size.mas_equalTo(CGSizeMake(30, 30));
    }];
    
    [self.awardLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.awardIconImgView.mas_bottom).offset(4);
        make.centerX.equalTo(self.awardIconImgView.mas_centerX);
        make.height.equalTo(@(8));
    }];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    
}

#pragma mark - 绑定数据
- (void)attachData:(QX9_GCIntimacyItemModel_MY7 *)data level:(NSInteger)level  atIndexPath:(NSIndexPath *)indexPath {
    
    if (data.level > level) {
        self.iconImgView.image = [GCIMModuleService imageNamed:@"intimacy_lock"];
        self.itemBgImgView.image = nil;
        //self.itemBgImgView.backgroundColor = [UIColor colorWithHexString:@"FFF1FF"];
        self.itemBgImgView.backgroundColor = [UIColor whiteColor];
        self.cornerMarkLb.hidden = YES;
        
    }else {
        [self.iconImgView sd_setImageWithURL:[NSURL URLWithString:data.icon?:@""]  placeholderImage:PlaceholderImage_Default];
        self.cornerMarkLb.hidden = NO;
        self.cornerMarkLb.text = @"已达成";
      //  self.itemBgImgView.image = self.itemBgImageAry[indexPath.row%5];
        //self.itemBgImgView.backgroundColor = [UIColor colorWithHexString:@"FFF1FF"];
        self.itemBgImgView.backgroundColor = [UIColor whiteColor];
        self.cornerMarkLb.hidden = YES;
    }
    self.awardLabel.text = data.text;
    [self.awardIconImgView sd_setImageWithURL:[NSURL URLWithString:data.rewardIcon?data.rewardIcon:@""]  placeholderImage:nil];
    
    
    NSString *value1 = [[NSString alloc] initWithFormat:@"Lv.%ld",data.level];
   // NSString *value2 = [[NSString alloc] initWithFormat:@"%@",data.title?:@""];
    NSString *value2 = [[NSString alloc] initWithFormat:@"%@",data.desc?:@""];
    NSString *value3 = [NSString stringWithFormat:@"  亲密度%@℃",data.intimacy];
    
   
    
    UIColor *color = [UIColor colorWithHexString:@"FF428D"] ;
    
    UIColor *color2 = [UIColor colorWithHexString:@"F4425B"] ;
    
    
    NSMutableAttributedString *as = [AttributedStringCommon textAttributedString:value1 font:GCFont_Bold(14) textColor:color scale:NO];
    
    NSMutableAttributedString *as1 = [AttributedStringCommon textAttributedString:value2 font:GCFont_Bold(14) textColor:color scale:NO];
    
    NSMutableAttributedString *as2 = [AttributedStringCommon textAttributedString:value3 font:GCFont(12) textColor:color2 scale:NO];
    
    [as appendAttributedString:as1];
    [as appendAttributedString:as2];

    self.levelLb.attributedText = as;
    
}


#pragma mark - lazy
- (UIView *)containerView {
    if (!_containerView) {
        _containerView = [[UIView alloc]init];
    }
    return _containerView;
}

- (UIImageView *)iconImgView {
    if (!_iconImgView) {
        _iconImgView = UIImageView.new;
        _iconImgView.contentMode = UIViewContentModeScaleAspectFill;
        GCViewRadius(_iconImgView, 14.0f);
    }
    return _iconImgView;
}

- (UIImageView *)itemBgImgView {
    if (!_itemBgImgView) {
        _itemBgImgView = UIImageView.new;
        GCViewRadius(_itemBgImgView, 10.0f);
    }
    return _itemBgImgView;
}

- (UILabel *)levelLb {
    if (!_levelLb) {
        _levelLb = [[UILabel.new makeTextColor:UIColor.whiteColor] makeFont:GCFont_Regular(15)];
    }
    return _levelLb;
}

- (UILabel *)cornerMarkLb {
    if (!_cornerMarkLb) {
        _cornerMarkLb = [[[[UILabel.new makeTextColor:UIColor.whiteColor] makeFont:GCFont_Regular(12)] makeBackgroundColor:[UIColor colorWithHexString:@"FFFFFF" alpha:0.2]] makeAlignment:NSTextAlignmentCenter];
        _cornerMarkLb.hidden = YES;
    }
    return _cornerMarkLb;
}

- (UIImageView *)awardIconImgView
{
    if(!_awardIconImgView){
        _awardIconImgView = UIImageView.new;
        _awardIconImgView.contentMode = UIViewContentModeScaleAspectFill;
        
    }
    return _awardIconImgView;
}

- (UILabel *)awardLabel
{
    if(!_awardLabel){
        _awardLabel = UILabel.new;
        _awardLabel.textColor = [UIColor colorWithHexString:@"#F34289"];
        _awardLabel.textAlignment = NSTextAlignmentCenter;
        _awardLabel.font = GCFont(7);
    }
    return _awardLabel;
}

- (NSArray *)itemBgImageAry {
    if (!_itemBgImageAry) {
        _itemBgImageAry = @[
            [UIImage mwui_imageWithGradientColors:@[[UIColor colorWithHexString:@"FF99E2"],[UIColor colorWithHexString:@"D889FF"]] type:(MWUIImageGradientTypeVertical) locations:@[@(0.0),@(1.0)] size:CGSizeMake(Screen_W-83, 36) cornerRadiusArray:nil],
            
            [UIImage mwui_imageWithGradientColors:@[[UIColor colorWithHexString:@"0BBAFB"],[UIColor colorWithHexString:@"5C98F6"]] type:(MWUIImageGradientTypeVertical) locations:@[@(0.0),@(1.0)] size:CGSizeMake(Screen_W-83, 36) cornerRadiusArray:nil],
            
            [UIImage mwui_imageWithGradientColors:@[[UIColor colorWithHexString:@"FD5392"],[UIColor colorWithHexString:@"F86F64"]] type:(MWUIImageGradientTypeVertical) locations:@[@(0.0),@(1.0)] size:CGSizeMake(Screen_W-83, 36) cornerRadiusArray:nil],
            
            [UIImage mwui_imageWithGradientColors:@[[UIColor colorWithHexString:@"E853CA"],[UIColor colorWithHexString:@"F63687"]] type:(MWUIImageGradientTypeVertical) locations:@[@(0.0),@(1.0)] size:CGSizeMake(Screen_W-83, 36) cornerRadiusArray:nil],
            
            [UIImage mwui_imageWithGradientColors:@[[UIColor colorWithHexString:@"B465ED"],[UIColor colorWithHexString:@"8291EB"]] type:(MWUIImageGradientTypeVertical) locations:@[@(0.0),@(1.0)] size:CGSizeMake(Screen_W-83, 36) cornerRadiusArray:nil],
        ];
    }
    return _itemBgImageAry;
}




- (void)dealloc {
    NSLog(@"♻️♻️ %@",NSStringFromClass([self class]));
}

@end
