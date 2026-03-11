//
//  QX9_GCAccostVoiceCell_MY7.m
//  GCMine
//
//  Created by Apple on 2024/2/19.
//

#import "QX9_GCAccostVoiceCell_MY7.h"
#import "GCPublic.h"
#import "TCYGCAccostListModel.h"
#import "MWCache+MemoryAndDisk.h"
#import "AttributedStringCommon.h"
//#import "TCYGCAccostPlayVoiceView.h"
#import "UIView+Gradient.h"
#import "QX9_GCNewAccostPlayVoiceView_MY7.h"
#import "QX9_GCAccostVoiceEditViewController_MY7.h"

@interface QX9_GCAccostVoiceCell_MY7 ()

@property (nonatomic, strong)UIView *cornerView;

@property (nonatomic, strong)UILabel *titleLabel;

@property (nonatomic, strong)UIButton *actionBtn;

@property (nonatomic, strong)UIImageView *arrowImgV;

@property (nonatomic, strong)UIView *shadowView;

@property (nonatomic, strong)NSMutableArray<GCAccostItemModel *> *modelarr;
@property (nonatomic, strong) NSMutableArray<QX9_GCNewAccostPlayVoiceView_MY7 *> *views;

@end

@implementation QX9_GCAccostVoiceCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.accessoryType = UITableViewCellAccessoryNone;
        self.contentView.backgroundColor = UIColor.clearColor;
        self.backgroundColor = UIColor.clearColor;
        //[self configSubviews];
        [self setupUI];
    }
    return self;
}



- (void)setupUI{
    
    self.views = [NSMutableArray array];
    
    CGFloat topY = 10;
    CGFloat titleH = 20;
    
    CGFloat title_cor_Y = 10;
    CGFloat offsetX = 16;
    
    [self.contentView addSubview:self.cornerView];
    [self.cornerView mas_makeConstraints:^(MASConstraintMaker *make) {
       // make.top.equalTo(self.titleLabel.mas_bottom).offset(title_cor_Y);
        make.top.offset(topY);
        make.left.offset(offsetX);
        make.right.offset(-offsetX);
        make.bottom.offset(-10);
    }];
    
    
    UIView *cornerView = self.cornerView;
    
    
    [cornerView addSubview:self.titleLabel];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(10);
        make.left.offset(10);
        make.height.equalTo(@(titleH));
    }];
    
    
    [cornerView addSubview:self.arrowImgV];
    [self.arrowImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-10);
        make.centerY.equalTo(self.titleLabel.mas_centerY);
        make.width.equalTo(@(18));
        make.height.equalTo(@(18));
    }];
    
    [cornerView addSubview:self.actionBtn];
    [self.actionBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(@(-20));
        make.centerY.equalTo(self.titleLabel.mas_centerY);
        make.height.equalTo(@(30));
        make.width.equalTo(@(50));
    }];
    
    
    UILabel *recordTitleLabel = UILabel.new;
    recordTitleLabel.textColor = [UIColor colorWithHexString:@"#333333"];
    recordTitleLabel.font = GCFont(14);
    recordTitleLabel.textAlignment = NSTextAlignmentCenter;
    recordTitleLabel.text = @"录制语音搭讪语，让你更受关注";
    [self.cornerView addSubview:recordTitleLabel];
    
    [recordTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(10);
        make.centerX.offset(0);
    }];
}

- (void)updateCellWithModelArr:(NSMutableArray<GCAccostItemModel *> *)modelarr
{
    
    [self.actionBtn setTitle:@"添加" forState:UIControlStateNormal];
//    [self updateVoiceStatus];
    _modelarr = modelarr;
    
    for (QX9_GCNewAccostPlayVoiceView_MY7 *v in self.views) {
        [v removeFromSuperview];
    }
    NSInteger iii = 0;
    NSInteger topGap = 30+20+30;
    for (GCAccostItemModel *model in modelarr) {
        if (model.content.length > 0) {
            QX9_GCNewAccostPlayVoiceView_MY7 *vvv = [QX9_GCNewAccostPlayVoiceView_MY7 new];
            [self addSubview:vvv];
            [vvv mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(@(16));
                make.top.equalTo(@(topGap));
                make.width.equalTo(@(Screen_W-32));
                make.height.equalTo(@(40));
            }];
            [vvv updateVoiceModel:modelarr[iii]];
            topGap += 40+5;
            iii += 1;
            [self.views addObject:vvv];
        }
    }
}


#pragma mark - getter

//-(GCAccostPlayVoiceView *)voiceView{
//    if (!_voiceView) {
//        _voiceView = [[GCAccostPlayVoiceView alloc] initWithFrame:CGRectZero viewType:GCAccostPlayVoiceViewTypeList];
//        _voiceView.userInteractionEnabled = YES;
//    }
//    return _voiceView;
//}

- (UIView *)cornerView
{
    if (!_cornerView) {
        _cornerView = UIView.new;
        _cornerView.backgroundColor = [UIColor whiteColor];
        _cornerView.layer.borderColor = [UIColor colorWithRed:191/255.0 green:174/255.0 blue:208/255.0 alpha:1.0].CGColor;
        _cornerView.layer.borderWidth = 0.3;
        GCViewRadius(_cornerView, 10);
    }
    return _cornerView;
}

- (UIView *)shadowView
{
    if (!_shadowView) {
        _shadowView = UIView.new;
        _shadowView.backgroundColor = [UIColor whiteColor];
       
        
    }
    return _shadowView;
}



- (UILabel *)titleLabel
{
    if (!_titleLabel) {
        _titleLabel = UILabel.new;
        _titleLabel.font = GCFont_Regular(16);
        _titleLabel.textColor = [UIColor colorWithHexString:@"#03081B"];
        _titleLabel.text = @"语音搭讪语";
    }
    return _titleLabel;
}


- (UIButton *)actionBtn
{
    if (!_actionBtn) {
        _actionBtn = UIButton.new;
        _actionBtn.titleLabel.font = GCFont(12);
        [_actionBtn setTitleColor:[UIColor colorWithHexString:@"#FF679A"] forState:UIControlStateNormal];
        [_actionBtn addTarget:self action:@selector(didCellActionWithModel:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _actionBtn;
}

// 点击cell数据判断
-(void)didCellActionWithModel:(UIButton *)btn{
    QX9_GCAccostVoiceEditViewController_MY7 *vc = QX9_GCAccostVoiceEditViewController_MY7.new;
//    vc.model = model;
    [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
}

- (UIImageView *)arrowImgV
{
    if(!_arrowImgV){
        _arrowImgV = UIImageView.new;
        _arrowImgV.image = [GCMineModuleService imageNamed:@"incomeBlackArrow"];
    }
    return _arrowImgV;
}


@end
