//
//  QX9_GCAccostTextCell_MY7.m
//  GCMine
//
//  Created by Apple on 2024/2/19.
//

#import "QX9_GCAccostTextCell_MY7.h"
#import "GCPublic.h"
#import "GCAccostListModel.h"
#import "MWCache+MemoryAndDisk.h"
#import "AttributedStringCommon.h"
#import "UIView+Gradient.h"


@interface QX9_GCAccostTextCell_MY7 ()

@property (nonatomic, strong)GCAccostItemModel *model;


@property (nonatomic, strong)UIImageView *iconImgV;
@property (nonatomic, strong)UILabel *titleLabel;

//@property (nonatomic, strong)UILabel *statusLb;

@property (nonatomic, strong)UILabel *statusLb;

@property (nonatomic, strong)UIButton *actionBtn;

@property (nonatomic, strong)UIImageView *arrowImgV;




@property (nonatomic ,strong)UILabel *wordLab;

@property (nonatomic, strong)UIView *wordMaskView;

@property (nonatomic, strong)UIView *cornerView;
@property (nonatomic, strong)UIView *shadowView;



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
    CGFloat topY = 10;
    CGFloat titleH = 20;
    
    CGFloat title_cor_Y = 10;
    CGFloat offsetX = 16;
    [self.contentView addSubview:self.titleLabel];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(topY);
        make.left.offset(offsetX);
        make.height.equalTo(@(titleH));
    }];
    
    
    [self.contentView addSubview:self.arrowImgV];
    [self.arrowImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-10);
        make.centerY.equalTo(self.titleLabel.mas_centerY);
        make.width.equalTo(@(18));
        make.height.equalTo(@(18));
    }];
    
    [self.contentView addSubview:self.actionBtn];
    [self.actionBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.arrowImgV.mas_left).offset(-10);
        make.centerY.equalTo(self.titleLabel.mas_centerY);
        make.height.equalTo(@(30));
        make.width.equalTo(@(50));
    }];
    
    [self.contentView addSubview:self.statusLb];
    [self.statusLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.arrowImgV.mas_left).offset(-10);
        make.centerY.equalTo(self.titleLabel.mas_centerY);
    }];
    
    [self.contentView addSubview:self.shadowView];
    
    self.shadowView.layer.shadowColor = [UIColor colorWithRed:142/255.0 green:24/255.0 blue:234/255.0 alpha:0.14].CGColor;
    self.shadowView.layer.shadowOffset = CGSizeMake(0,0);
    self.shadowView.layer.shadowOpacity = 1;
    self.shadowView.layer.shadowRadius = 15;
   
    [self.contentView addSubview:self.cornerView];
    [self.cornerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(title_cor_Y);
        make.left.offset(offsetX);
        make.right.offset(-offsetX);
        make.bottom.offset(-10);
    }];
    
    [self.shadowView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.cornerView).insets(UIEdgeInsetsMake(5, 5, 5, 5));
    }];
    
    [self.cornerView addSubview:self.wordMaskView];
    self.wordLab.clipsToBounds = YES;
   
    
    [self.cornerView addSubview:self.wordLab];
    
    GCViewRadius(_wordMaskView, 15);
    //UIColor *color1 = Color(@"#FF5649"];
   // UIColor *color2 = Color(@"#FE53EC");
   // [self.wordLab setupGradientViewLeftRightWithColors:@[color1,color2]];
}

- (void)updateStatus
{
    switch (_model.status) {
        case GCAccostStatuTypeNone:
        {
            [self.actionBtn setTitle:@"添加" forState:UIControlStateNormal];
            self.statusLb.hidden = YES;
            self.actionBtn.hidden = NO;
        }
            break;
            
        case GCAccostStatuTypeIng:
        {
            self.statusLb.text = @"审核中";
            self.statusLb.textColor = Color(@"#333333");
            self.statusLb.hidden = NO;
            self.actionBtn.hidden = YES;
        }
            break;
        case GCAccostStatuTypeSuccess:
        {
            [self.actionBtn setTitle:@"修改" forState:UIControlStateNormal];
            self.statusLb.hidden = YES;
            self.actionBtn.hidden = NO;
        }
            break;
        case GCAccostStatuTypeFail:
        {
           // [self.statusBtn setTitle:@"不通过" forState:UIControlStateNormal];
            self.statusLb.text = @"审核失败";
            self.statusLb.textColor = Color(@"#FF4747");
            self.statusLb.hidden = NO;
            self.actionBtn.hidden = YES;
        }
            break;
        default:
        {
            //[self.actionBtn setTitle:@"添加" forState:UIControlStateNormal];
            [self.actionBtn setTitle:@"添加" forState:UIControlStateNormal];
            self.statusLb.hidden = YES;
            self.actionBtn.hidden = NO;
        }
            break;
    }
    
   
}


- (void)updateCellWithModel:(GCAccostItemModel *)model
{
    _model = model;
    [self updateStatus];
    
    if (model.content.length>0) {
        self.wordLab.text = model.content;
        self.wordLab.hidden = NO;
        self.wordMaskView.hidden = NO;
    }else{
        self.wordLab.hidden = YES;
        self.wordMaskView.hidden = YES;
    }
    self.wordLab.frame = CGRectMake(16, 10, model.wordSize.width+10, model.wordSize.height);
    self.wordMaskView.frame = self.wordLab.frame;
    
   // [self.wordMaskView viewAnyCorner:UIRectCornerTopLeft| UIRectCornerBottomLeft |  UIRectCornerTopRight | UIRectCornerBottomRight  Radius:15 borderColor:nil];
    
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
        _arrowImgV.image = [UIImage imageNamed:@"incomeBlackArrow"];
    }
    return _arrowImgV;
}


- (UIView *)wordMaskView
{
    if (!_wordMaskView) {
        _wordMaskView = UIView.new;
        _wordMaskView.layer.borderColor = Color(@"#9A32FF").CGColor;
        _wordMaskView.layer.borderWidth = 1.0f;
        
    }
    return _wordMaskView;
}

- (UILabel *)wordLab
{
    if (!_wordLab) {
        _wordLab = UILabel.new;
        _wordLab.textColor = Color(@"#9A32FF");
        _wordLab.textAlignment = NSTextAlignmentCenter;
        _wordLab.font = Fnt(12);
      //  _wordLab.backgroundColor= Color(@"#FE53E0"];
       // GCViewRadius(_wordLab, 15);
        _wordLab.numberOfLines = 0;
        
    }
    return _wordLab;
}


- (UILabel *)titleLabel
{
    if (!_titleLabel) {
        _titleLabel = UILabel.new;
        _titleLabel.font = Fnt(16);
        _titleLabel.textColor = Color(@"#03081B");
        _titleLabel.text = @"文字搭讪语";
        
        
        
    }
    return _titleLabel;
}

- (UIButton *)actionBtn
{
    if (!_actionBtn) {
        _actionBtn = UIButton.new;
        _actionBtn.titleLabel.font = Fnt(12);
        _actionBtn.userInteractionEnabled = NO;
        [_actionBtn setTitleColor:Color(@"#9A32FF") forState:UIControlStateNormal];
    }
    return _actionBtn;
}

- (UILabel *)statusLb
{
    if (!_statusLb) {
        _statusLb = UILabel.new;
        _statusLb.font = Fnt(14);
        _statusLb.textAlignment = NSTextAlignmentRight;
        
    }
    return _statusLb;
}

- (UIView *)shadowView
{
    if (!_shadowView) {
        _shadowView = UIView.new;
        _shadowView.backgroundColor = [UIColor whiteColor];
       
        
    }
    return _shadowView;
}
@end
