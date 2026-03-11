//
//  GCMineItemCell.m
//  AFBrowser
//
//  Created by Yufei on 2022/1/14.
//

#import "QX9_GCMineItemCell_MY7.h"
#import "GYRollingNoticeView.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

#import "QX9_GCMineTaskScrCell_MY7.h"

@interface QX9_GCMineItemCell_MY7 ()<GYRollingNoticeViewDataSource, GYRollingNoticeViewDelegate>

@property (nonatomic, strong) UIView * bgV;


        
/// 图标
@property (nonatomic, strong) UIImageView * iconV;
/// 标题
@property (nonatomic, strong) UILabel * titleLab;
/// 右侧 arrow
@property (nonatomic, strong) UIImageView * rightArrowIcon;

/// 滚动lab 任务
@property (nonatomic, strong) GYRollingNoticeView * scrLab;
/// 任务红包
@property (nonatomic, strong) UIImageView * redPackImgV;
  

/// 新增的文字
@property (nonatomic, strong) UILabel * upNumLab;

/// 滚动视图数据
@property (nonatomic, strong) NSArray * scrLabArr;


/// cell 分隔线
@property (nonatomic, strong) UIView * bottomLine;


        

@end

@implementation QX9_GCMineItemCell_MY7


- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        //view
      
        //masmake
        [self masMake];
    }
    return self;
}

- (void)masMake {
    self.contentView.backgroundColor = [UIColor clearColor];
    self.backgroundColor = [UIColor clearColor];
    //mas布局
    [self.contentView addSubview:self.bgV];
    [self.bgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.leading.offset(16);
        make.width.mas_equalTo(Screen_W - 16*2);
        make.bottom.offset(0);
    }];
    
    [self.bgV addSubview:self.iconV];
    [self.bgV addSubview:self.titleLab];
    [self.bgV addSubview:self.rightArrowIcon];
    [self.bgV addSubview:self.redPackImgV];
    [self.bgV addSubview:self.scrLab];
    [self.bgV addSubview:self.upNumLab];
    
    [self.iconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(16);
        make.leading.offset(16);
        make.width.height.mas_equalTo(22);
        make.bottom.offset(-16);
    }];
    
    [self.rightArrowIcon mas_makeConstraints:^(MASConstraintMaker *make) {
        make.trailing.offset(-16);
        make.centerY.offset(0);
        make.width.height.mas_equalTo(16);
    }];
    
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(self.iconV.mas_trailing).offset(10);
        make.centerY.offset(0);
    }];
    
   
    
    [self.redPackImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.trailing.equalTo(self.rightArrowIcon.mas_leading).offset(0);
        make.centerY.offset(0);
        make.width.height.mas_equalTo(16);
    }];
    [self.scrLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.trailing.equalTo(self.redPackImgV.mas_leading).offset(0);
        make.top.offset(8);
        make.bottom.offset(-8);
        make.width.mas_equalTo(Screen_W/3);
    }];
    
    [self.upNumLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.trailing.equalTo(self.rightArrowIcon.mas_leading).offset(-2);
        make.centerY.offset(0);
    }];
    
    //输入框 顶部底部边缘线
    UIView * bottomLine = [[UIView alloc] init];
    bottomLine.backgroundColor = GCColor_Background;
    [self.bgV addSubview:bottomLine];
    [bottomLine mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.offset(16);
        make.trailing.offset(-16);
        make.height.mas_equalTo(0.5);
        make.bottom.offset(-0.5);
    }];
    self.bottomLine = bottomLine;
    self.bottomLine.hidden = NO;

}

#pragma mark- Data
/// 普通显示
/// @param iconImg 图片
/// @param title 文字
- (void)setIconImg:(UIImage *)iconImg title:(NSString *)title {
    self.iconV.image = iconImg;
    self.titleLab.text = title;
    
    self.redPackImgV.hidden = YES;
    self.scrLab.hidden = YES;
    self.upNumLab.hidden = YES;
}

/// 右侧带滚动的显示
/// @param iconImg 图片
/// @param title 文字
/// @param scrArr 滚动内容数据
- (void)setIconImg:(UIImage *)iconImg title:(NSString *)title scrArr:(NSArray <NSString *> *)scrArr {
    self.iconV.image = iconImg;
    self.titleLab.text = title;
    if (![self.scrLabArr isEqualToArray:scrArr]) {
        self.scrLabArr = scrArr;
        [self.scrLab reloadDataAndStartRoll];
    }
    
    self.redPackImgV.hidden = NO;
    self.scrLab.hidden = NO;
    self.upNumLab.hidden = YES;
}


/// 新增数据的显示
/// @param iconImg 图片
/// @param title 文字
/// @param num 新增数据
- (void)setIconImg:(UIImage *)iconImg title:(NSString *)title num:(int)num {
    
    self.iconV.image = iconImg;
    self.titleLab.text = title;
    
    self.upNumLab.text =  [NSString stringWithFormat:@"+%d",num];
    self.upNumLab.hidden = (num > 0)?NO:YES;
    
    self.scrLab.hidden = YES;
    self.redPackImgV.hidden = YES;
    
}

/// 新增数
- (void)setUpNum:(int64_t)upNum {
    NSString * valueStr =  [NSString getNumWithNum:upNum];
    self.upNumLab.text =  [NSString stringWithFormat:@"+%@",valueStr];
    self.upNumLab.hidden = (upNum > 0)?NO:YES;
}


/// 任务 滚动显示开始滚动
- (void)reloadDataAndStartRoll {
//    [_scrLab reloadDataAndStartRoll];
    [_scrLab resume];
}
/// 任务 滚动显示结束显示
- (void)stopScrView {
//    [_scrLab stopRoll];
    [_scrLab pause];
}

/// 第一个cell
- (void)isTop {
    [self.contentView layoutIfNeeded];
    UIView * cornerRadioView = self.bgV;
    //背景特定圆角
    UIBezierPath * maskPath = [UIBezierPath bezierPathWithRoundedRect:cornerRadioView.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight cornerRadii:CGSizeMake(10, 10)];
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc]init];
    maskLayer.frame = cornerRadioView.bounds;
    maskLayer.path = maskPath.CGPath;
    cornerRadioView.layer.mask = maskLayer;
    self.bottomLine.hidden = NO;
}
/// 中间cell
- (void)isCenter{
    [self.contentView layoutIfNeeded];
    UIView * cornerRadioView = self.bgV;
    //背景特定圆角
    UIBezierPath * maskPath = [UIBezierPath bezierPathWithRoundedRect:cornerRadioView.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight | UIRectCornerBottomLeft | UIRectCornerBottomRight cornerRadii:CGSizeZero];
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc]init];
    maskLayer.frame = cornerRadioView.bounds;
    maskLayer.path = maskPath.CGPath;
    cornerRadioView.layer.mask = maskLayer;
    self.bottomLine.hidden = NO;
}

/// 是第一个cel也是最后一个cell
- (void)isTopAndBottom{
    [self.contentView layoutIfNeeded];
    UIView * cornerRadioView = self.bgV;
    //背景特定圆角
    UIBezierPath * maskPath = [UIBezierPath bezierPathWithRoundedRect:cornerRadioView.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight | UIRectCornerBottomLeft | UIRectCornerBottomRight cornerRadii:CGSizeMake(10, 10)];
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc]init];
    maskLayer.frame = cornerRadioView.bounds;
    maskLayer.path = maskPath.CGPath;
    cornerRadioView.layer.mask = maskLayer;
    self.bottomLine.hidden = YES;
}

/// 最后一个cell
- (void)isBottom {
    [self.contentView layoutIfNeeded];
    UIView * cornerRadioView = self.bgV;
    //背景特定圆角
    UIBezierPath * maskPath = [UIBezierPath bezierPathWithRoundedRect:cornerRadioView.bounds byRoundingCorners:UIRectCornerBottomLeft | UIRectCornerBottomRight cornerRadii:CGSizeMake(10, 10)];
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc]init];
    maskLayer.frame = cornerRadioView.bounds;
    maskLayer.path = maskPath.CGPath;
    cornerRadioView.layer.mask = maskLayer;
    
    self.bottomLine.hidden = YES;
}

#pragma mark- GYRollingNoticeViewDataSource
- (NSInteger)numberOfRowsForRollingNoticeView:(GYRollingNoticeView *)rollingView
{
    return self.scrLabArr.count;
}
- (__kindof GYNoticeViewCell *)rollingNoticeView:(GYRollingNoticeView *)rollingView cellAtIndex:(NSUInteger)index
{
    QX9_GCMineTaskScrCell_MY7 *cell = [rollingView dequeueReusableCellWithIdentifier:@"GCMineTaskScrCell"];
    cell.content = self.scrLabArr[index];
    return cell;
}
#pragma mark- GYRollingNoticeViewDelegate
- (void)didClickRollingNoticeView:(GYRollingNoticeView *)rollingView forIndex:(NSUInteger)index
{
//    NSLog(@"点击的index: %lu", (unsigned long)index);
}

#pragma mark- Getting
- (UIImageView *)iconV {
    if (!_iconV) {
        _iconV = [[UIImageView alloc] init];
        _iconV.image = [GCMineModuleService imageNamed:@"mine_task"];
        _iconV.contentMode = UIViewContentModeScaleAspectFit;
    }
    return _iconV;
}
        
 
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.font = GCFont_Regular(14);
        _titleLab.textColor = GCColor_Text2;
    }
    return _titleLab;
}
        
 
- (UIImageView *)rightArrowIcon {
    if (!_rightArrowIcon) {
        _rightArrowIcon = [[UIImageView alloc] init];
        _rightArrowIcon.image = [GCMineModuleService imageNamed:@"userInfoRightArrow"];
        _rightArrowIcon.contentMode = UIViewContentModeScaleAspectFit;
    }
    return _rightArrowIcon;
}
        
 
- (GYRollingNoticeView *)scrLab {
    if (!_scrLab) {
        _scrLab = [[GYRollingNoticeView alloc] init];
        
        _scrLab.dataSource = self;
        _scrLab.delegate = self;
        _scrLab.stayInterval = 3;
        _scrLab.animationInterval = 1;
        _scrLab.userInteractionEnabled = NO;
        [_scrLab registerClass:[QX9_GCMineTaskScrCell_MY7 class] forCellReuseIdentifier:@"GCMineTaskScrCell"];
    }
    return _scrLab;
}



- (UIImageView *)redPackImgV {
    if (!_redPackImgV) {
        _redPackImgV = [[UIImageView alloc] init];
        _redPackImgV.image = [GCMineModuleService imageNamed:@"redPack"];
    }
    return _redPackImgV;
}
      
        
 
- (UILabel *)upNumLab {
    if (!_upNumLab) {
        _upNumLab = [[UILabel alloc] init];
        _upNumLab.textColor = GCColor_Red;
        _upNumLab.font = GCFont_Regular(12);
    }
    return _upNumLab;
}


- (NSArray *)scrLabArr {
   if (!_scrLabArr) {
       _scrLabArr = [[NSArray alloc] init];
   }
   return _scrLabArr;
}


- (UIView *)bgV {
   if (!_bgV) {
       _bgV = [[UIView alloc] init];
       _bgV.backgroundColor = [UIColor whiteColor];
   }
   return _bgV;
}


@end

