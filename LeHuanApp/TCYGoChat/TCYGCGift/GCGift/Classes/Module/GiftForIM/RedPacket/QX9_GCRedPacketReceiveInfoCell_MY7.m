//
//  GCRedPacketReceiveInfoCell.m
//  GCGift
//
//  Created by xqh on 2022/3/2.
//

#import "QX9_GCRedPacketReceiveInfoCell_MY7.h"

@implementation QX9_GCRedPacketReceiveInfoCell_MY7


#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
        self.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    return self;
}



- (void)configSubviews {
    
    UITapGestureRecognizer *tap1 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(gotoUserDetail)];
    
    self.avatar = [UIImageView new];
    [self.avatar roundCornerRadius:32.0/2.0 borderWidth:0 borderColor:nil];
    self.avatar.contentMode = UIViewContentModeScaleAspectFill;
    self.avatar.userInteractionEnabled = YES;
    [self.contentView addSubview:self.avatar];
    [self.avatar addGestureRecognizer:tap1];
    
    self.nameLab = [UILabel new];
    self.nameLab.textColor = GCColor_Text1;
    self.nameLab.font = GCFont_Regular(16);
    self.nameLab.userInteractionEnabled = YES;
    [self.contentView addSubview:self.nameLab];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(gotoUserDetail)];
    [self.nameLab addGestureRecognizer:tap];
    
    self.goldLab = [UILabel new];
    self.goldLab.textColor = GCColor_Text1;
    self.goldLab.font = GCFont_Regular(16);
    [self.contentView addSubview:self.goldLab];
    
    [self.avatar mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.centerY.offset(0);
        make.width.height.mas_equalTo(32);
    }];
    
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.avatar.mas_right).offset(8);
        make.centerY.offset(0);
    }];
    
    [self.goldLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.centerY.offset(0);
    }];
    [self.goldLab setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [self.nameLab setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
}

- (void)attachData:(GCRedPacketReciver *)reciver {
    self.reciver = reciver;
    [self.avatar sd_setImageWithURL:[NSURL URLWithString:reciver.user.avatar]];
    self.nameLab.text = reciver.user.disPlayName;
//    if (reciver.user.getRedNameRights) self.nameLab.textColor = GCColor_Red;

    self.goldLab.text = [NSString stringWithFormat:@"%lld金币",reciver.coinNum/100];
    self.luckBtn.hidden = !reciver.luck;
}


- (void)gotoUserDetail {
    UIViewController *vc = [GCMineModuleService getUserInfoViewController:self.reciver.user.userId withFromType:GCUserDetailFromTypeNone];
    [self.viewController.navigationController pushViewController:vc animated:YES];
}

- (UIButton *)luckBtn {
    if (!_luckBtn) {
        _luckBtn = [UIButton new];
        [_luckBtn setTitle:@"最佳手气" forState:UIControlStateNormal];
        [_luckBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
        _luckBtn.titleLabel.font = GCFont_Regular(10);
        [_luckBtn setImage:[GCGiftModuleService imageNamed:@"redpacket_luck"] forState:UIControlStateNormal];
        [self.contentView addSubview:_luckBtn];
        [_luckBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nameLab.mas_right);
            make.centerY.offset(0);
        }];
    }
    return _luckBtn;
}

@end
