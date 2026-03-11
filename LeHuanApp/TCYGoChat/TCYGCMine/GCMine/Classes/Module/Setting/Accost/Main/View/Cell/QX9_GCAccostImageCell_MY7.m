//
//  QX9_GCAccostImageCell_MY7.m
//  GCMine
//
//  Created by Apple on 2024/2/19.
//

#import "QX9_GCAccostImageCell_MY7.h"
#import "GCPublic.h"
#import "TCYGCAccostListModel.h"
#import "MWCache+MemoryAndDisk.h"
#import "AttributedStringCommon.h"
#import "QX9_GCAccostImageView.h"
#import "QX9_GCAccostImageEditViewController_MY7.h"

@interface QX9_GCAccostImageCell_MY7 ()

@property (nonatomic, strong)NSMutableArray<GCAccostItemModel *> *modelarr;
@property (nonatomic, strong) NSMutableArray<QX9_GCAccostImageView *> *views;

@property (nonatomic, strong)UILabel *titleLabel;
@property (nonatomic, strong)UIButton *actionBtn;
@property (nonatomic, strong)UIImageView *arrowImgV;
@property (nonatomic, strong)UIView *cornerView;


@end

@implementation QX9_GCAccostImageCell_MY7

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





- (void)setupUI
{
    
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
        make.top.offset(topY);
        make.left.offset(offsetX);
        make.height.equalTo(@(titleH));
    }];
    
    
    [cornerView addSubview:self.actionBtn];
    [self.actionBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(@(-20));
        make.centerY.equalTo(self.titleLabel.mas_centerY);
        make.height.equalTo(@(30));
        make.width.equalTo(@(50));
    }];
    
    [self addSubview:self.arrowImgV];
    [self.arrowImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-26);
        make.centerY.equalTo(self.titleLabel.mas_centerY);
        make.width.equalTo(@(18));
        make.height.equalTo(@(18));
    }];
    
    /*
    [self.contentView addSubview:self.shadowView];
    
    self.shadowView.layer.shadowColor = [UIColor colorWithRed:142/255.0 green:24/255.0 blue:234/255.0 alpha:0.14].CGColor;
    self.shadowView.layer.shadowOffset = CGSizeMake(0,0);
    self.shadowView.layer.shadowOpacity = 1;
    self.shadowView.layer.shadowRadius = 15;
   */
    
}

- (void)updateCellWithModelArr:(NSMutableArray<GCAccostItemModel *> *)modelarr
{
    
    [self.actionBtn setTitle:@"添加" forState:UIControlStateNormal];
    
    _modelarr = modelarr;

    for (QX9_GCAccostImageView *v in self.views) {
        [v removeFromSuperview];
    }
    NSInteger iii = 0;
    NSInteger topGap = 45+10;
    for (GCAccostItemModel *model in modelarr) {
        if (model.content.length <= 0) {
            continue;
        }
        QX9_GCAccostImageView *vvv = [QX9_GCAccostImageView new];
        [self addSubview:vvv];
        [vvv mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(@(16));
            make.top.equalTo(@(topGap));
            make.width.equalTo(@(Screen_W-32));
            make.height.equalTo(@(80+10));
        }];
        [vvv updateCellWithModel:modelarr[iii]];
        topGap += 80+10;
        iii += 1;
        [self.views addObject:vvv];
    }
    
//    _model = model;
//    [self updateStatus];
//    
//    if(model.content || model.contentImage){
//        self.iconImgView.hidden  = NO;
//        self.addImgV.hidden = YES;
//        if (model.contentImage) {
//            self.iconImgView.image = model.contentImage;
//        }else if(model.content){
//            [self.iconImgView sd_setImageWithURL:[NSURL URLWithString:model.content] placeholderImage:PlaceholderImage_Default];
//        }
//    }else{
//        self.iconImgView.hidden  = YES;
//        self.addImgV.hidden = NO;
//    }
//    
//    if (model.status == GCAccostStatuTypeIng) {
//        self.changeLb.hidden = YES;
//    }else{
//        self.changeLb.hidden = self.iconImgView.hidden;
//    }
}





#pragma mark - getter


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


- (UIImageView *)arrowImgV
{
    if(!_arrowImgV){
        _arrowImgV = UIImageView.new;
        _arrowImgV.image = [GCMineModuleService imageNamed:@"incomeBlackArrow"];
    }
    return _arrowImgV;
}

- (UILabel *)titleLabel
{
    if (!_titleLabel) {
        _titleLabel = UILabel.new;
        _titleLabel.font = GCFont_Regular(16);
        _titleLabel.textColor = [UIColor colorWithHexString:@"#03081B"];
        _titleLabel.text = @"图片搭讪语";
        
    }
    return _titleLabel;
}

- (UIButton *)actionBtn
{
    if (!_actionBtn) {
        _actionBtn = UIButton.new;
        _actionBtn.titleLabel.font = GCFont(12);
        _actionBtn.userInteractionEnabled = YES;
        [_actionBtn setTitleColor:[UIColor colorWithHexString:@"#FF679A"] forState:UIControlStateNormal];
        [_actionBtn addTarget:self action:@selector(didCellActionWithModel:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _actionBtn;
}

// 点击cell数据判断
-(void)didCellActionWithModel:(UIButton *)btn{
    QX9_GCAccostImageEditViewController_MY7 *vc = QX9_GCAccostImageEditViewController_MY7.new;
//    vc.model = model;
    [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
}

@end
