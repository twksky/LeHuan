//
//  QX9_GCAccostImageView.m
//  GCMine
//
//  Created by twksky on 2025/3/21.
//

#import "QX9_GCAccostImageView.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "TCYGCAccostListModel.h"
#import "QX9_GCAccostImageEditViewController_MY7.h"

@interface QX9_GCAccostImageView ()
/* 图片view */
@property (nonatomic,strong)UIImageView *iconImgView;

@property (nonatomic, strong)UILabel *statusLb;

@property (nonatomic, strong)GCAccostItemModel *model;

@property (nonatomic, strong)UIImageView *selectIcon;

@end

@implementation QX9_GCAccostImageView

/*
 // Only override drawRect: if you perform custom drawing.
 // An empty implementation adversely affects performance during animation.
 - (void)drawRect:(CGRect)rect {
 // Drawing code
 }
 */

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
    
    [self addSubview:self.iconImgView];
    [self.iconImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.equalTo(self).offset(10);
        make.width.height.equalTo(@(80));
    }];
    
    
    GCViewRadius(_iconImgView, 12);
    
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
            
        }]choiceUserPickupAccostType:GCAccostTypePicture rid:self.model.rId];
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
                QX9_GCAccostImageEditViewController_MY7 *vc = QX9_GCAccostImageEditViewController_MY7.new;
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

- (void)updateCellWithModel:(GCAccostItemModel *)model{
    _model = model;

    [self updateStatus];
    [self setupUI];
    [self.iconImgView sd_setImageWithURL:[NSURL URLWithString:model.content]];
    
    if (model.choiceStatus) {
        _selectIcon.image = [GCModuleService imageNamed:@"icon_select_red_22"];
    }else{
        _selectIcon.image = [GCModuleService imageNamed:@"icon_unselect_gray_22"];
    }
}

#pragma mark - getter

- (UILabel *)statusLb
{
    if (!_statusLb) {
        _statusLb = UILabel.new;
        _statusLb.font = GCFont(14);
        _statusLb.textAlignment = NSTextAlignmentRight;
        
    }
    return _statusLb;
}

-(UIImageView *)iconImgView{
    if (!_iconImgView) {
        _iconImgView = [[UIImageView alloc] init];
        _iconImgView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _iconImgView;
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
