//
//  GCTaskCell.m
//  GCMine
//
//  Created by Yufei on 2022/2/22.
//

#import "QX9_GCTaskCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/GCDataSource.h>

@interface QX9_GCTaskCell_MY7 ()

//数据
@property (nonatomic, strong) QX9_GCTaskItemModel_MY7 *  data;

/// 背景点击按钮
@property (nonatomic, strong) UIButton * bgBtn;



/// 图标
@property (nonatomic, strong) UIImageView * iconV;

/// 标题
@property (nonatomic, strong) UILabel * titleLab;
//描述
@property (nonatomic, strong) UILabel * desLab;

/// 金币数
@property (nonatomic, strong) UILabel * coinLab;

/// 前往完成按钮
@property (nonatomic, strong) UIButton * goComTask;


/// 底部线
@property (nonatomic, strong) UIView * bottomLine;

   

@end


@implementation QX9_GCTaskCell_MY7

/// 设置数据
/// @param model 数据
- (void)setCellData:(QX9_GCTaskItemModel_MY7 *)model {
    self.data = model;
    
    [self.iconV sd_setImageWithURL:[NSURL URLWithString:[model.icon gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_Default];
    self.titleLab.text = model.name;
    self.desLab.text = model.desc;
    
//    BOOL isMan = MWCache.user.gender == GCGenderTypeMale;
//    if (isMan) {
//        self.coinLab.text =  [NSString stringWithFormat:@"+%lld金币",model.coin/100];
//    } else {
//        self.coinLab.text =  [NSString stringWithFormat:@"+%@元",model.showPoint.length?model.showPoint:@"0.00"];
//    }
    if (model.rewardType == GCRewardTypeCoin) {
        self.coinLab.text =  [NSString stringWithFormat:@"+%lld金币",model.coin/100];
    }
    else if (model.rewardType == GCRewardTypePoint) {
        self.coinLab.text =  [NSString stringWithFormat:@"+%@元",model.showPoint.length?model.showPoint:@"0.00"];
    }else if(model.rewardType == GCRewardTypeGift){
        self.coinLab.text =  [NSString stringWithFormat:@"+%@个礼物",@(model.rewardNum)];
    }else if(model.rewardType == GCRewardTypeVip){
        self.coinLab.text =  [NSString stringWithFormat:@"+%@天会员",@(model.rewardNum)];
    }else if(model.rewardType == GCRewardTypeTreasureBox){
        self.coinLab.text =  [NSString stringWithFormat:@"+%@个宝箱",@(model.rewardNum)];
    }
    
    [self goComIsComplete:model.finished];
}

/// 是否需要切底部圆角
- (void)setCornerCellIsCorner:(BOOL)isCorner{
    self.bottomLine.hidden = isCorner;
    [self.contentView layoutIfNeeded];
    UIView * cornerRadioView = self.contentView;
    UIBezierPath * maskPath;
    if (isCorner) {
        //背景特定圆角
        maskPath = [UIBezierPath bezierPathWithRoundedRect:cornerRadioView.bounds byRoundingCorners:UIRectCornerBottomLeft | UIRectCornerBottomRight cornerRadii:CGSizeMake(8, 8)];
    }
    else{
        maskPath = [UIBezierPath bezierPathWithRoundedRect:cornerRadioView.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight | UIRectCornerBottomLeft | UIRectCornerBottomRight cornerRadii:CGSizeZero];
    }
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc]init];
    maskLayer.frame = cornerRadioView.bounds;
    maskLayer.path = maskPath.CGPath;
    cornerRadioView.layer.mask = maskLayer;
}


- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        self.backgroundColor = [UIColor clearColor];
        self.contentView.backgroundColor = [UIColor whiteColor];
        [self setupView];
        self.bottomLine.hidden = NO;
    }
    return self;
}

//布局
- (void)setupView {
    
    [self.contentView addSubview:self.bgBtn];
    [self.bgBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView);
    }];
    
    [self.contentView addSubview:self.iconV];
    [self.iconV mas_makeConstraints:^(MASConstraintMaker * make) {
        make.top.offset(15);
        make.left.offset(13);
        make.width.height.mas_equalTo(50);
        make.bottom.offset(-15);
    }];
    self.iconV.layer.cornerRadius = 25;
    self.iconV.clipsToBounds = YES;
    
    [self.contentView addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker * make) {
        make.top.equalTo(self.iconV);
        make.left.equalTo(self.iconV.mas_right).offset(13);
    }];
    
    [self.contentView addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker * make) {
        make.bottom.equalTo(self.iconV);
        make.left.equalTo(self.titleLab);
    }];
   
    
    [self.contentView addSubview:self.goComTask];
    [self.goComTask mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.centerY.offset(0);
    }];
    
    [self.contentView addSubview:self.coinLab];
    [self.coinLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.goComTask.mas_left).offset(-10);
        make.centerY.offset(0);
    }];
    
    //输入框 顶部底部边缘线
    UIView * bottomLine = [[UIView alloc] init];
    bottomLine.backgroundColor = GCColor_Background;
    [self.contentView addSubview:bottomLine];
    [bottomLine mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.desLab.mas_left).offset(-8);
        make.right.offset(-8);
        make.height.mas_equalTo(0.5);
        make.top.equalTo(self.contentView.mas_bottom).offset(-0.5);
    }];
    self.bottomLine = bottomLine;

}

/// 按钮是否完成
/// @param isComplete 完成
- (void)goComIsComplete:(BOOL)isComplete {
    
    if (isComplete) {
        self.goComTask.enabled = NO;
        self.goComTask.layer.borderWidth = 1;
        self.goComTask.layer.borderColor = GCColor_Text4.CGColor;
        
        self.coinLab.hidden = YES;
        
    } else {
        self.goComTask.enabled = YES;
        self.goComTask.layer.borderWidth = 1;
        self.goComTask.layer.borderColor = GCColor_Red.CGColor;
        
        self.coinLab.hidden = NO;
    }
    
}

#pragma mark- Event

/// 去完成任务
- (void)goAction {
    !self.goCompleteTaskBlk?:self.goCompleteTaskBlk(self.data.taskId,self.data);
}

#pragma mark- Getting

- (UIImageView *)iconV {
   if (!_iconV) {
       _iconV = [[UIImageView alloc] init];
   }
   return _iconV;
}
       

- (UILabel *)titleLab {
   if (!_titleLab) {
       _titleLab = [[UILabel alloc] init];
       _titleLab.textColor = GCColor_Text1;
       _titleLab.font = GCFont_Regular(16);
   }
   return _titleLab;
}
       

- (UILabel *)desLab {
   if (!_desLab) {
       _desLab = [[UILabel alloc] init];
       _desLab.textColor = GCColor_Text4;
       _desLab.font = GCFont_Regular(12);
   }
   return _desLab;
}
       

- (UILabel *)coinLab {
   if (!_coinLab) {
       _coinLab = [[UILabel alloc] init];
       _coinLab.textColor = GCColor_Red;
       _coinLab.font = GCFont_Regular(12);
   }
   return _coinLab;
}
       

- (UIButton *)goComTask {
   if (!_goComTask) {
       _goComTask = [UIButton new];

       [_goComTask addTarget:self action:@selector(goAction)  forControlEvents:UIControlEventTouchUpInside];
       [_goComTask setTitleColor:GCColor_Red forState:UIControlStateNormal];
       [_goComTask setTitleColor:GCColor_Text4 forState:UIControlStateDisabled];
       
       [_goComTask setBackgroundImage:[UIImage imageWithColor:[UIColor whiteColor]] forState:UIControlStateNormal];
       
       _goComTask.titleLabel.font = GCFont_Medium(12);
       
       [_goComTask setTitle:@"前往" forState:UIControlStateNormal];
       [_goComTask setTitle:@"已完成" forState:UIControlStateDisabled];
       
       
       _goComTask.layer.cornerRadius = 14;
       _goComTask.clipsToBounds = YES;
    
       _goComTask.contentEdgeInsets = UIEdgeInsetsMake(5, 10, 5, 10);
   }
   return _goComTask;
}
    

- (UIButton *)bgBtn {
   if (!_bgBtn) {
       _bgBtn = [UIButton new];
       _bgBtn.backgroundColor = [UIColor clearColor];
       [_bgBtn addTarget:self action:@selector(goAction)  forControlEvents:UIControlEventTouchUpInside];

   }
   return _bgBtn;
}
       


@end
