//
//  QX9_GCAccostTextView.m
//  GCMine
//
//  Created by twksky on 2025/3/21.
//

#import "QX9_GCAccostTextView.h"
#import "TCYGCAccostListModel.h"
#import "QX9_GCAccostWordEditViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

@interface QX9_GCAccostTextView ()
@property (nonatomic, strong)GCAccostItemModel *model;


@property (nonatomic, strong)UIImageView *iconImgV;

@property (nonatomic, strong)UILabel *statusLb;

@property (nonatomic, strong)UIImageView *arrowImgV;

@property (nonatomic ,strong)UILabel *wordLab;

@property (nonatomic, strong)UIView *wordMaskView;

@property (nonatomic, strong)UIView *shadowView;
@property (nonatomic, strong)UIImageView *selectIcon;
@end

@implementation QX9_GCAccostTextView

- (void)setupUI
{
    [self addSubview:self.selectIcon];
    [self.selectIcon mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self).offset(-26);
        make.centerY.equalTo(self.mas_centerY);
        make.width.height.equalTo(@(20));
    }];
    
    [self addSubview:self.statusLb];
    [self.statusLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self).offset(-62);
        make.centerY.equalTo(self.mas_centerY);
    }];
    
    [self addSubview:self.wordMaskView];
    [self.wordMaskView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(@(6));
        make.top.equalTo(@(5));
        make.width.equalTo(@(_model.wordSize.width+10));
        make.height.equalTo(@(_model.wordSize.height));
    }];
    self.wordLab.clipsToBounds = YES;
   
    [self addSubview:self.wordLab];
    [self.wordLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(@(6));
        make.top.equalTo(@(5));
        make.width.equalTo(@(_model.wordSize.width+10));
        make.height.equalTo(@(_model.wordSize.height));
    }];
    
    GCViewRadius(_wordMaskView, 15);
    
    // boxView添加长按手势
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPressAction:)];
    [longPress setMinimumPressDuration:0.3f];
    [self addGestureRecognizer:longPress];
    
    UITapGestureRecognizer *tapPress = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapPressAction:)];
    [self addGestureRecognizer:tapPress];
}

- (void)tapPressAction:(UITapGestureRecognizer *)sender {
    if (_model.status == GCAccostStatuTypeSuccess) {
        [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
            
            [[NSNotificationCenter defaultCenter] postNotificationName:@"GCAccostViewController_requestAccostList" object:nil];
            
        }]choiceUserPickupAccostType:GCAccostTypeWord rid:self.model.rId];
    }
}

/// 长按事件
- (void)longPressAction:(UILongPressGestureRecognizer *)sender {
    if (self.model.rId <= 0) {
        return;
    }
    if (self.model.status != GCAccostStatuTypeSuccess){
        return;
    }
    if (sender.state == UIGestureRecognizerStateBegan) {
        [MWAlerter alertSheetTitle:@"" items:@[@"修改", @"删除"] itemAction:^(MWAlerter *alerter, NSInteger index) {
            if (index == 0) {
                QX9_GCAccostWordEditViewController_MY7 *vc = QX9_GCAccostWordEditViewController_MY7.new;
                vc.model = self.model;
                [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
            } else if (index == 1) {
                [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
                    if (response.isSuccess) {
                        // 请求列表数据，刷新
//                        [self requestAccostList];
                        [[NSNotificationCenter defaultCenter] postNotificationName:@"GCAccostViewController_requestAccostList" object:nil];
                    }
                }]updateAccostWithOperateType:GCOperateTypeDelete accostType:self.model.type content:self.model.content rid:self.model.rId duration:self.model.duration];
            } else {
                
            }
        }];
    }
}

- (void)updateStatus
{
    [self.selectIcon setHidden:YES];
    switch (_model.status) {
        case GCAccostStatuTypeNone:
        {
            
            self.statusLb.hidden = YES;
            [self.selectIcon setHidden:YES];
            
        }
            break;
            
        case GCAccostStatuTypeIng:
        {
            self.statusLb.text = @"审核中";
            self.statusLb.textColor = [UIColor colorWithHexString:@"#333333"] ;
            self.statusLb.hidden = NO;
            [self.selectIcon setHidden:YES];
        }
            break;
        case GCAccostStatuTypeSuccess:
        {
            self.statusLb.text = @"审核通过";
            self.statusLb.textColor = [UIColor colorWithHexString:@"#00ff00"] ;
            self.statusLb.hidden = NO;
            [self.selectIcon setHidden:NO];
        }
            break;
        case GCAccostStatuTypeFail:
        {
           // [self.statusBtn setTitle:@"不通过" forState:UIControlStateNormal];
            self.statusLb.text = @"审核失败";
            self.statusLb.textColor = [UIColor colorWithHexString:@"#FF4747"] ;
            self.statusLb.hidden = NO;
            [self.selectIcon setHidden:YES];
        }
            break;
        default:
        {
            self.statusLb.hidden = YES;
            [self.selectIcon setHidden:YES];
        }
            break;
    }
    
   
}


- (void)updateCellWithModel:(GCAccostItemModel *)model
{
    _model = model;

    [self updateStatus];
    [self setupUI];
    
    if (model.content.length>0) {
        self.wordLab.text = model.content;
        self.wordLab.hidden = NO;
        self.wordMaskView.hidden = NO;
    }else{
        self.wordLab.hidden = YES;
        self.wordMaskView.hidden = YES;
    }
    
    if (model.choiceStatus) {
        _selectIcon.image = [GCModuleService imageNamed:@"icon_select_red_22"];
    }else{
        _selectIcon.image = [GCModuleService imageNamed:@"icon_unselect_gray_22"];
    }
}



#pragma mark - getter

- (UIView *)wordMaskView
{
    if (!_wordMaskView) {
        _wordMaskView = UIView.new;
        _wordMaskView.layer.borderColor = [UIColor colorWithHexString:@"#FF679A"].CGColor;
        _wordMaskView.layer.borderWidth = 1.0f;
        
    }
    return _wordMaskView;
}

- (UILabel *)wordLab
{
    if (!_wordLab) {
        _wordLab = UILabel.new;
        _wordLab.textColor = [UIColor colorWithHexString:@"#FF679A"];
        _wordLab.textAlignment = NSTextAlignmentCenter;
        _wordLab.font = GCFont(12);
      //  _wordLab.backgroundColor= [UIColor colorWithHexString:@"#FE53E0"];
       // GCViewRadius(_wordLab, 15);
        _wordLab.numberOfLines = 0;
        
    }
    return _wordLab;
}


- (UILabel *)statusLb
{
    if (!_statusLb) {
        _statusLb = UILabel.new;
        _statusLb.font = GCFont(14);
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
-(UIImageView *)selectIcon{
    if (!_selectIcon) {
        _selectIcon = [[UIImageView alloc] init];
        _selectIcon.contentMode = UIViewContentModeScaleToFill;
        _selectIcon.image = [GCModuleService imageNamed:@"icon_unselect_gray_22"];
    }
    return _selectIcon;
}

@end

