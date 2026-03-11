//
//  QX9_GCAccostTextCell_MY7.m
//  GCMine
//
//  Created by Apple on 2024/2/19.
//

#import "QX9_GCAccostTextCell_MY7.h"
#import "GCPublic.h"
#import "TCYGCAccostListModel.h"
#import "MWCache+MemoryAndDisk.h"
#import "AttributedStringCommon.h"
#import "UIView+Gradient.h"
#import "UIView+SDCorner.h"
#import "QX9_GCAccostTextView.h"
#import "QX9_GCAccostWordEditViewController_MY7.h"

@interface QX9_GCAccostTextCell_MY7 ()

@property (nonatomic, strong)NSMutableArray<GCAccostItemModel *> *modelarr;
@property (nonatomic, strong) NSMutableArray<QX9_GCAccostTextView *> *views;

@property (nonatomic, strong)UIImageView *iconImgV;
@property (nonatomic, strong)UILabel *titleLabel;

@property (nonatomic, strong)UIView *cornerView;
@property (nonatomic, strong)UIView *shadowView;
@property (nonatomic, strong)UIButton *actionBtn;
@property (nonatomic, strong)UIImageView *arrowImgV;

@end

@implementation QX9_GCAccostTextCell_MY7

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
        //make.top.equalTo(self.titleLabel.mas_bottom).offset(title_cor_Y);
        make.top.offset(topY);
        make.left.offset(offsetX);
        make.right.offset(-offsetX);
        make.bottom.offset(-10);
    }];
    
    UIView *cornerView = self.cornerView;
    
    CGFloat titleOffsetx = 10;
    [cornerView addSubview:self.titleLabel];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(10);
        make.left.offset(titleOffsetx);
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

}

- (void)updateCellWithModelArr:(NSMutableArray<GCAccostItemModel *> *)modelarr;
{
    [self.actionBtn setTitle:@"添加" forState:UIControlStateNormal];
    
    _modelarr = modelarr;

    for (QX9_GCAccostTextView *v in self.views) {
        [v removeFromSuperview];
    }
    NSInteger iii = 0;
    NSInteger topGap = 45;
    for (GCAccostItemModel *model in modelarr) {
        QX9_GCAccostTextView *vvv = [QX9_GCAccostTextView new];
        [self addSubview:vvv];
        [vvv mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(@(16));
            make.top.equalTo(@(topGap));
            make.width.equalTo(@(Screen_W-32));
            make.height.equalTo(@(model.wordSize.height+10));
        }];
        [vvv updateCellWithModel:modelarr[iii]];
        topGap += model.wordSize.height+5;
        iii += 1;
        [self.views addObject:vvv];
    }
    
   // [self.wordMaskView viewAnyCorner:UIRectCornerTopLeft| UIRectCornerBottomLeft |  UIRectCornerTopRight | UIRectCornerBottomRight  Radius:15 borderColor:nil];
}



#pragma mark - getter

- (UIView *)cornerView
{
    if (!_cornerView) {
        _cornerView = UIView.new;
        _cornerView.backgroundColor = [UIColor whiteColor];
        _cornerView.layer.borderColor = [UIColor colorWithHexString:@"#FF679A''"].CGColor;
        _cornerView.layer.borderWidth = 0.3;
        GCViewRadius(_cornerView, 6);
        
    }
    return _cornerView;
}

- (UILabel *)titleLabel
{
    if (!_titleLabel) {
        _titleLabel = UILabel.new;
        _titleLabel.font = GCFont_Regular(16);
        _titleLabel.textColor = [UIColor colorWithHexString:@"#333333"];
        _titleLabel.text = @"文字搭讪语";
        
        
        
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
    QX9_GCAccostWordEditViewController_MY7 *vc = QX9_GCAccostWordEditViewController_MY7.new;
//    vc.accostWord = @"";
    [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
}

- (UIView *)shadowView
{
    if (!_shadowView) {
        _shadowView = UIView.new;
        _shadowView.backgroundColor = [UIColor whiteColor];
       
        
    }
    return _shadowView;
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
